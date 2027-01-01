const express = require("express");
const path = require("path");
const pool = require("../db");
const { requireAuth, requireRole } = require("../middleware/auth");

const router = express.Router();
router.use(requireAuth, requireRole("admin"));

const uploads = path.join(__dirname, "../../uploads");
const toId = (value) => Number(value) || 0;

// Runs several queries as one: all succeed or none do
async function transaction(work) {
  const client = await pool.connect();
  try {
    await client.query("begin");
    const result = await work(client);
    await client.query("commit");
    return result;
  } catch (err) {
    await client.query("rollback");
    throw err;
  } finally {
    client.release();
  }
}

const fail = (status, message) => Object.assign(new Error(message), { status });

/* ---------- KYC ---------- */
router.get("/kyc", async (req, res) => {
  const { rows } = await pool.query(
    `select k.id, k.document_type, k.status, k.created_at,
            u.full_name, u.phone, u.role
     from kyc_submissions k join users u on u.id = k.user_id
     order by k.created_at desc`
  );
  res.json(rows);
});

router.get("/kyc/:id/file/:side", async (req, res) => {
  const column = { front: "front_url", back: "back_url", selfie: "selfie_url" }[
    req.params.side
  ];
  if (!column) return res.status(404).json({ error: "Not found" });
  const { rows } = await pool.query(
    `select ${column} as file from kyc_submissions where id = $1`,
    [toId(req.params.id)]
  );
  if (!rows[0]?.file) return res.status(404).json({ error: "Not found" });
  res.sendFile(rows[0].file, { root: uploads });
});

router.patch("/kyc/:id", async (req, res) => {
  const { decision, note } = req.body || {};
  if (!["approved", "rejected"].includes(decision)) {
    return res.status(400).json({ error: "Decision must be approved or rejected" });
  }
  const { rowCount } = await pool.query(
    `update kyc_submissions
     set status = $1, reviewer_note = $2, reviewed_by = $3, reviewed_at = now()
     where id = $4 and status in ('pending','flagged')`,
    [decision, note || null, req.user.id, toId(req.params.id)]
  );
  if (!rowCount) return res.status(404).json({ error: "No pending submission" });
  res.json({ message: `KYC ${decision}` });
});

/* ---------- Project approval ---------- */
router.get("/projects", async (req, res) => {
  const { rows } = await pool.query(
    `select p.*, u.full_name as farmer_name
     from projects p join users u on u.id = p.farmer_id
     where p.status <> 'draft' order by p.created_at desc`
  );
  res.json(rows);
});

router.patch("/projects/:id", async (req, res) => {
  const { decision, note } = req.body || {};
  if (!["approved", "rejected"].includes(decision)) {
    return res.status(400).json({ error: "Decision must be approved or rejected" });
  }
  const { rowCount } = await pool.query(
    `update projects
     set status = $1, reviewer_note = $2, reviewed_by = $3, reviewed_at = now()
     where id = $4 and status = 'pending_review'`,
    [
      decision === "approved" ? "funding" : "rejected",
      note || null,
      req.user.id,
      toId(req.params.id),
    ]
  );
  if (!rowCount) return res.status(404).json({ error: "No pending project" });
  res.json({ message: `Project ${decision}` });
});

/* ---------- Harvest settlement ---------- */
router.post("/settlements", async (req, res) => {
  const projectId = toId(req.body?.projectId);
  const revenue = Math.round(Number(req.body?.netRevenue) * 100); // cents
  if (!Number.isFinite(revenue) || revenue <= 0) {
    return res.status(400).json({ error: "Valid net revenue required" });
  }

  const summary = await transaction(async (db) => {
    const project = await db.query(
      "select status from projects where id = $1 for update",
      [projectId]
    );
    if (!["funded", "harvested"].includes(project.rows[0]?.status)) {
      throw fail(409, "Project is not ready for settlement");
    }

    const { rows: investments } = await db.query(
      `select id, amount, payment_method from investments
       where project_id = $1 and status = 'escrowed' order by id`,
      [projectId]
    );
    const principal = investments.reduce(
      (sum, i) => sum + Math.round(Number(i.amount) * 100),
      0
    );
    if (!principal) throw fail(409, "No escrowed investments");
    // The team hasn't decided who covers losses
    if (revenue < principal) throw fail(409, "Revenue is below the amount invested");

    const profit = revenue - principal;
    const platformFee = Math.round(profit * 0.1);
    const farmerBonus = Math.round(profit * 0.1);
    const investorProfit = profit - platformFee - farmerBonus;

    const { rows } = await db.query(
      `insert into settlements (batch_no, project_id, net_revenue, principal,
         platform_fee, farmer_bonus, investor_profit, confirmed_by)
       values ($1, $2, $3, $4, $5, $6, $7, $8) returning id, batch_no`,
      [
        `STL-${new Date().getFullYear()}-${projectId}`,
        projectId,
        revenue / 100,
        principal / 100,
        platformFee / 100,
        farmerBonus / 100,
        investorProfit / 100,
        req.user.id,
      ]
    );
    const settlement = rows[0];

    let remaining = investorProfit;
    for (const [index, inv] of investments.entries()) {
      const amount = Math.round(Number(inv.amount) * 100);
      const share =
        index === investments.length - 1
          ? remaining
          : Math.floor((investorProfit * amount) / principal);
      remaining -= share;
      await db.query(
        `insert into payouts (settlement_id, investment_id, principal, profit,
           channel, receipt_no)
         values ($1, $2, $3, $4, $5, $6)`,
        [
          settlement.id,
          inv.id,
          amount / 100,
          share / 100,
          inv.payment_method,
          `RCP-${settlement.id}-${inv.id}`,
        ]
      );
    }

    await db.query("update projects set status = 'settled' where id = $1", [projectId]);
    return settlement;
  });

  res.status(201).json(summary);
});

router.get("/settlements/:id/payouts", async (req, res) => {
  const { rows } = await pool.query(
    `select p.*, u.full_name
     from payouts p
     join investments i on i.id = p.investment_id
     join users u on u.id = i.investor_id
     where p.settlement_id = $1 order by p.id`,
    [toId(req.params.id)]
  );
  res.json(rows);
});

// Simulated payment: no real MoMo money is sent
router.post("/settlements/:id/execute", async (req, res) => {
  const id = toId(req.params.id);

  const count = await transaction(async (db) => {
    const { rows } = await db.query(
      `select p.id, p.principal, p.profit, p.channel, p.receipt_no,
              p.investment_id, i.investor_id
       from payouts p join investments i on i.id = p.investment_id
       where p.settlement_id = $1 and p.status = 'pending'
       for update of p`,
      [id]
    );
    if (!rows.length) throw fail(409, "No pending payouts");

    for (const p of rows) {
      await db.query(
        "update payouts set status = 'credited', credited_at = now() where id = $1",
        [p.id]
      );
      await db.query("update investments set status = 'settled' where id = $1", [
        p.investment_id,
      ]);
      if (p.channel === "wallet") {
        await db.query(
          `insert into wallet_transactions
             (user_id, type, amount, channel, external_ref, status)
           values ($1, 'payout', $2::numeric + $3::numeric, 'wallet', $4, 'completed')`,
          [p.investor_id, p.principal, p.profit, p.receipt_no]
        );
      }
    }

    // Farmer's 10% bonus goes to their wallet
    await db.query(
      `insert into wallet_transactions
         (user_id, type, amount, channel, external_ref, status)
       select pr.farmer_id, 'payout', s.farmer_bonus, 'wallet',
              'BONUS-' || s.id, 'completed'
       from settlements s join projects pr on pr.id = s.project_id
       where s.id = $1 and s.farmer_bonus > 0
       on conflict (external_ref) do nothing`,
      [id]
    );
    return rows.length;
  });

  res.json({ message: `${count} payouts credited` });
});

/* ---------- Lists for the admin screens ---------- */
router.get("/projects/:id/investments", async (req, res) => {
  const { rows } = await pool.query(
    `select i.id, i.amount, i.payment_method, u.full_name
     from investments i join users u on u.id = i.investor_id
     where i.project_id = $1 and i.status = 'escrowed' order by i.id`,
    [toId(req.params.id)]
  );
  res.json(rows);
});

router.get("/settlements", async (req, res) => {
  const { rows } = await pool.query(
    `select s.*, p.title from settlements s
     join projects p on p.id = s.project_id order by s.id desc`
  );
  res.json(rows);
});

module.exports = router;