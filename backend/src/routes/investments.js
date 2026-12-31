
const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

router.post("/", requireAuth, requireRole("farmer"), requireKyc, async (req, res) => {
  const farmerId = req.user.id;
  // ...rest of his code
});
const express = require("express");
const pool = require("../db");

const router = express.Router();

const ALLOWED_METHODS = ["wallet", "mtn_momo", "orange_money"];

function resolveInvestorId(req) {
  return req.user?.id || req.body?.investor_id || req.body?.user_id || req.query?.user_id || req.query?.investor_id || null;
}

// GET /api/investments/portfolio - investor portfolio with project details
router.get("/portfolio", async (req, res, next) => {
  try {
    const investorId = Number(resolveInvestorId(req));
    if (!Number.isInteger(investorId) || investorId <= 0) {
      return res.status(400).json({ error: "Valid investor_id / user_id or authenticated user is required" });
    }

    const result = await pool.query(
      `SELECT
         i.*,
         p.title AS project_title,
         p.category,
         p.location,
         p.share_price,
         p.projected_roi,
         p.payout_date,
         p.status AS project_status
       FROM public.investments i
       JOIN public.projects p ON p.id = i.project_id
       WHERE i.investor_id = $1
       ORDER BY i.created_at DESC`,
      [investorId]
    );

    const totalInvested = result.rows
      .filter((row) => ["escrowed", "settled"].includes(row.status))
      .reduce((sum, row) => sum + Number(row.amount), 0);

    const totalShares = result.rows
      .filter((row) => ["escrowed", "settled"].includes(row.status))
      .reduce((sum, row) => sum + Number(row.shares), 0);

    return res.json({
      summary: {
        total_invested: totalInvested,
        total_shares: totalShares,
        investment_count: result.rows.length,
      },
      portfolio: result.rows,
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/investments - invest in a project using share_price * shares
router.post("/", async (req, res, next) => {
  const client = await pool.connect();
  try {
    const investorId = Number(resolveInvestorId(req));
    const projectId = Number(req.body?.project_id);
    const shares = Number(req.body?.shares);
    const paymentMethod = req.body?.payment_method || "wallet";

    if (!Number.isInteger(investorId) || investorId <= 0 || !Number.isInteger(projectId) || projectId <= 0) {
      return res.status(400).json({ error: "Valid investor_id and project_id are required" });
    }

    if (!Number.isInteger(shares) || shares <= 0) {
      return res.status(400).json({ error: "shares must be a positive integer" });
    }

    if (!ALLOWED_METHODS.includes(paymentMethod)) {
      return res.status(400).json({
        error: `Invalid payment_method. Allowed: ${ALLOWED_METHODS.join(", ")}`,
      });
    }

    await client.query("BEGIN");

    const projectRes = await client.query(
      "SELECT id, status, share_price, funding_goal FROM public.projects WHERE id = $1 FOR UPDATE",
      [projectId]
    );

    if (projectRes.rows.length === 0) {
      await client.query("ROLLBACK");
      return res.status(404).json({ error: "Project not found" });
    }

    const project = projectRes.rows[0];
    if (project.status !== "funding") {
      await client.query("ROLLBACK");
      return res.status(400).json({
        error: `Project is not open for funding (current status: ${project.status})`,
      });
    }

    const amount = Number(project.share_price) * shares;
    const status = paymentMethod === "wallet" ? "escrowed" : "pending";

    if (paymentMethod === "wallet") {
      // Compute current wallet balance from completed transactions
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
        [investorId]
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

      await client.query(
        `INSERT INTO public.wallet_transactions (user_id, type, amount, channel, status)
         VALUES ($1, 'investment', $2, 'wallet', 'completed')`,
        [investorId, amount]
      );
    }

    const invRes = await client.query(
      `INSERT INTO public.investments (project_id, investor_id, shares, amount, payment_method, status)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING *`,
      [projectId, investorId, shares, amount, paymentMethod, status]
    );

    await client.query("COMMIT");

    return res.status(201).json({ investment: invRes.rows[0] });
  } catch (err) {
    await client.query("ROLLBACK");
    return next(err);
  } finally {
    client.release();
  }
});

module.exports = router;
