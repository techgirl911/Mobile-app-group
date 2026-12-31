const express = require("express");
const pool = require("../db");
const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

const router = express.Router();

const ALLOWED_METHODS = ["wallet", "mtn_momo", "orange_money"];

// GET /api/investments/portfolio - investor portfolio with project details
router.get("/portfolio", requireAuth, async (req, res, next) => {
  try {
    const investorId = req.user.id;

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
router.post("/", requireAuth, requireRole("investor"), requireKyc, async (req, res, next) => {
  const client = await pool.connect();
  try {
    const investorId = req.user.id;
    const projectId = Number(req.body?.project_id);
    const shares = Number(req.body?.shares);
    const paymentMethod = req.body?.payment_method || "wallet";

    if (!Number.isInteger(projectId) || projectId <= 0) {
      return res.status(400).json({ error: "Valid project_id is required" });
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

    // Prevent overfunding past the project's funding_goal
    const raisedRes = await client.query(
      `SELECT COALESCE(SUM(amount), 0) AS raised
       FROM public.investments
       WHERE project_id = $1 AND status IN ('escrowed', 'settled')`,
      [projectId]
    );
    const currentRaised = Number(raisedRes.rows[0].raised);
    const fundingGoal = Number(project.funding_goal);

    if (currentRaised + amount > fundingGoal) {
      await client.query("ROLLBACK");
      return res.status(400).json({
        error: "Investment exceeds project funding goal",
        funding_goal: fundingGoal,
        current_raised: currentRaised,
        remaining: Math.max(0, fundingGoal - currentRaised),
        requested: amount,
      });
    }

    // Simulated MoMo/Orange escrow so funds are escrowed immediately
    const status = "escrowed";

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

    // Automatically mark project as funded once the goal is reached
    const newRaised = currentRaised + amount;
    let updatedProjectStatus = project.status;
    if (newRaised >= fundingGoal) {
      await client.query(
        "UPDATE public.projects SET status = 'funded' WHERE id = $1",
        [projectId]
      );
      updatedProjectStatus = "funded";
    }

    await client.query("COMMIT");

    return res.status(201).json({
      investment: invRes.rows[0],
      project_status: updatedProjectStatus,
    });
  } catch (err) {
    await client.query("ROLLBACK");
    return next(err);
  } finally {
    client.release();
  }
});

module.exports = router;
