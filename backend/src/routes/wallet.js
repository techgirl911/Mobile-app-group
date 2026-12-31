const crypto = require("crypto");
const express = require("express");
const pool = require("../db");
const { requireAuth } = require("../middleware/auth");

const router = express.Router();

const DEPOSIT_CHANNELS = ["mtn_momo", "orange_money", "bank", "card"];
const WITHDRAW_CHANNELS = ["mtn_momo", "orange_money", "bank"];

async function getCompletedBalance(userId) {
  const res = await pool.query(
    `SELECT COALESCE(SUM(
       CASE
         WHEN type IN ('deposit', 'refund', 'payout') THEN amount
         WHEN type IN ('withdrawal', 'investment') THEN -amount
         ELSE 0
       END
     ), 0) AS balance
     FROM public.wallet_transactions
     WHERE user_id = $1 AND status = 'completed'`,
    [userId]
  );
  return Number(res.rows[0].balance);
}

function verifyPinValue(providedPin, storedPin) {
  if (!providedPin || !storedPin) return false;
  const a = String(providedPin);
  const b = String(storedPin);
  const shaOfProvided = crypto.createHash("sha256").update(a).digest("hex");
  return a === b || shaOfProvided === b;
}

// GET /api/wallet/history - balance + transaction history
router.get("/history", requireAuth, async (req, res, next) => {
  try {
    const userId = req.user.id;
    const balance = await getCompletedBalance(userId);
    const txRes = await pool.query(
      "SELECT * FROM public.wallet_transactions WHERE user_id = $1 ORDER BY created_at DESC",
      [userId]
    );

    return res.json({
      balance,
      transactions: txRes.rows,
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/wallet/deposit - record a deposit
router.post("/deposit", requireAuth, async (req, res, next) => {
  try {
    const userId = req.user.id;
    const amount = Number(req.body?.amount);
    const channel = req.body?.channel || "mtn_momo";
    const externalRef = req.body?.external_ref || null;
    const status = req.body?.status === "pending" ? "pending" : "completed";

    if (!Number.isFinite(amount) || amount <= 0) {
      return res.status(400).json({ error: "Positive amount is required" });
    }

    if (!DEPOSIT_CHANNELS.includes(channel)) {
      return res.status(400).json({
        error: `Invalid channel. Allowed: ${DEPOSIT_CHANNELS.join(", ")}`,
      });
    }

    const result = await pool.query(
      `INSERT INTO public.wallet_transactions (user_id, type, amount, channel, external_ref, status)
       VALUES ($1, 'deposit', $2, $3, $4, $5)
       RETURNING *`,
      [userId, amount, channel, externalRef, status]
    );

    const balance = await getCompletedBalance(userId);

    return res.status(201).json({
      transaction: result.rows[0],
      balance,
    });
  } catch (err) {
    if (err.code === "23505") {
      return res.status(409).json({ error: "Duplicate external_ref" });
    }
    return next(err);
  }
});

// POST /api/wallet/withdraw - withdraw from wallet (checks PIN + available balance)
router.post("/withdraw", requireAuth, async (req, res, next) => {
  const client = await pool.connect();
  try {
    const userId = req.user.id;
    const amount = Number(req.body?.amount);
    const channel = req.body?.channel || "mtn_momo";
    const externalRef = req.body?.external_ref || null;
    const pin = req.body?.pin;

    if (!Number.isFinite(amount) || amount <= 0) {
      return res.status(400).json({ error: "Positive amount is required" });
    }

    if (!WITHDRAW_CHANNELS.includes(channel)) {
      return res.status(400).json({
        error: `Invalid channel. Allowed: ${WITHDRAW_CHANNELS.join(", ")}`,
      });
    }

    if (!pin) {
      return res.status(400).json({ error: "Wallet PIN is required" });
    }

    await client.query("BEGIN");

    // Lock user row to prevent race conditions during concurrent withdrawals
    const userRes = await client.query(
      "SELECT * FROM public.users WHERE id = $1 FOR UPDATE",
      [userId]
    );

    if (userRes.rows.length === 0) {
      await client.query("ROLLBACK");
      return res.status(404).json({ error: "User not found" });
    }

    const userRow = userRes.rows[0];
    const storedPin = userRow.wallet_pin ?? userRow.pin_hash ?? userRow.pin ?? null;

    if (!verifyPinValue(pin, storedPin)) {
      await client.query("ROLLBACK");
      return res.status(401).json({ error: "Invalid wallet PIN" });
    }

    const balRes = await client.query(
      `SELECT COALESCE(SUM(
         CASE
           WHEN type IN ('deposit', 'refund', 'payout') THEN amount
           WHEN type IN ('withdrawal', 'investment') THEN -amount
           ELSE 0
         END
       ), 0) AS balance
       FROM public.wallet_transactions
       WHERE user_id = $1 AND status = 'completed'`,
      [userId]
    );

    const currentBalance = Number(balRes.rows[0].balance);
    if (currentBalance < amount) {
      await client.query("ROLLBACK");
      return res.status(400).json({
        error: "Insufficient wallet balance",
        required: amount,
        available: currentBalance,
      });
    }

    const txRes = await client.query(
      `INSERT INTO public.wallet_transactions (user_id, type, amount, channel, external_ref, status)
       VALUES ($1, 'withdrawal', $2, $3, $4, 'completed')
       RETURNING *`,
      [userId, amount, channel, externalRef]
    );

    await client.query("COMMIT");

    const updatedBalance = await getCompletedBalance(userId);

    return res.status(201).json({
      transaction: txRes.rows[0],
      balance: updatedBalance,
    });
  } catch (err) {
    await client.query("ROLLBACK");
    if (err.code === "23505") {
      return res.status(409).json({ error: "Duplicate external_ref" });
    }
    return next(err);
  } finally {
    client.release();
  }
});

module.exports = router;
