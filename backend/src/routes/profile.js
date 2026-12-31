
const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

router.post("/", requireAuth, requireRole("farmer"), requireKyc, async (req, res) => {
  const farmerId = req.user.id;
  // ...rest of his code
});
const express = require("express");
const bcrypt = require("bcryptjs");
const pool = require("../db");
const { requireAuth } = require("../middleware/auth");

const router = express.Router();
router.use(requireAuth); // everything below needs sign-in

router.get("/", async (req, res) => {
  const { rows } = await pool.query(
    `select u.id, u.full_name, u.phone, u.email, u.role, u.city, u.created_at,
       coalesce((select k.status from kyc_submissions k
                 where k.user_id = u.id order by k.id desc limit 1),
                'not_submitted') as kyc_status
     from users u where u.id = $1`,
    [req.user.id]
  );
  if (!rows.length) return res.status(404).json({ error: "User not found" });
  res.json(rows[0]);
});

// Phone changes aren't included: they would need a new OTP check
router.patch("/", async (req, res) => {
  const { email, city } = req.body || {};
  try {
    await pool.query(
      `update users set email = coalesce($1, email), city = coalesce($2, city)
       where id = $3`,
      [email?.trim().toLowerCase() || null, city?.trim() || null, req.user.id]
    );
    res.json({ message: "Profile updated" });
  } catch (err) {
    if (err.code === "23505") {
      return res.status(409).json({ error: "Email already in use" });
    }
    throw err;
  }
});

router.get("/payout-methods", async (req, res) => {
  const { rows } = await pool.query(
    `select id, provider, account_number, is_primary
     from payout_methods where user_id = $1 order by is_primary desc, id`,
    [req.user.id]
  );
  res.json(rows);
});

router.post("/payout-methods", async (req, res) => {
  const { provider, accountNumber } = req.body || {};
  if (!["mtn_momo", "orange_money", "bank"].includes(provider) || !accountNumber) {
    return res.status(400).json({ error: "Valid provider and account number required" });
  }
  try {
    const { rows } = await pool.query(
      `insert into payout_methods (user_id, provider, account_number, is_primary)
       values ($1, $2, $3,
         not exists (select 1 from payout_methods where user_id = $1))
       returning id, provider, account_number, is_primary`,
      [req.user.id, provider, String(accountNumber).replace(/\s/g, "")]
    );
    res.status(201).json(rows[0]);
  } catch (err) {
    if (err.code === "23505") {
      return res.status(409).json({ error: "Method already added" });
    }
    throw err;
  }
});

router.patch("/payout-methods/:id/primary", async (req, res) => {
  const id = Number(req.params.id) || 0;
  const { rowCount } = await pool.query(
    `update payout_methods set is_primary = (id = $1)
     where user_id = $2
       and exists (select 1 from payout_methods where id = $1 and user_id = $2)`,
    [id, req.user.id]
  );
  if (!rowCount) return res.status(404).json({ error: "Method not found" });
  res.json({ message: "Primary method updated" });
});

// First-time setup of the 4-digit wallet PIN
router.post("/wallet-pin", async (req, res) => {
  const { pin, password } = req.body || {};
  if (!/^\d{4}$/.test(String(pin || ""))) {
    return res.status(400).json({ error: "PIN must be 4 digits" });
  }
  const { rows } = await pool.query(
    "select password_hash from users where id = $1",
    [req.user.id]
  );
  const ok =
    rows[0] && (await bcrypt.compare(String(password || ""), rows[0].password_hash));
  if (!ok) return res.status(401).json({ error: "Wrong password" });

  await pool.query("update users set wallet_pin_hash = $1 where id = $2", [
    await bcrypt.hash(String(pin), 10),
    req.user.id,
  ]);
  res.json({ message: "Wallet PIN saved" });
});

// For push notifications
router.post("/device-token", async (req, res) => {
  const { token } = req.body || {};
  if (!token) return res.status(400).json({ error: "Token required" });
  await pool.query(
    `insert into device_tokens (token, user_id) values ($1, $2)
     on conflict (token) do update set user_id = excluded.user_id`,
    [token, req.user.id]
  );
  res.json({ message: "Notifications enabled" });
});

module.exports = router;