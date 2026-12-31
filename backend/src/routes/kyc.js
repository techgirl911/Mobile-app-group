const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

router.post("/", requireAuth, requireRole("farmer"), requireKyc, async (req, res) => {
  const farmerId = req.user.id;
  // ...rest of his code
});

const express = require("express");
const fs = require("fs/promises");
const pool = require("../db");
const { requireAuth } = require("../middleware/auth");
const { uploadKyc } = require("../middleware/upload");

const router = express.Router();
router.use(requireAuth);

const fields = uploadKyc.fields([
  { name: "front", maxCount: 1 },
  { name: "back", maxCount: 1 },
  { name: "selfie", maxCount: 1 },
]);

// Delete uploaded files when a request is refused
const removeFiles = (files = {}) =>
  Promise.all(
    Object.values(files)
      .flat()
      .map((f) => fs.unlink(f.path).catch(() => {}))
  );

router.post("/", fields, async (req, res) => {
  const type = req.body?.documentType || "national_id";
  const front = req.files?.front?.[0];
  const back = req.files?.back?.[0];
  const selfie = req.files?.selfie?.[0];

  const refuse = async (status, error) => {
    await removeFiles(req.files);
    res.status(status).json({ error });
  };

  if (!["national_id", "passport", "voter_card"].includes(type)) {
    return refuse(400, "Unknown document type");
  }
  if (!front || !selfie || (type === "national_id" && !back)) {
    return refuse(400, "ID front, ID back (national ID) and selfie are required");
  }

  const existing = await pool.query(
    `select 1 from kyc_submissions
     where user_id = $1 and status in ('pending','flagged','approved')`,
    [req.user.id]
  );
  if (existing.rows.length) {
    return refuse(409, "You already have a submission under review or approved");
  }

  const { rows } = await pool.query(
    `insert into kyc_submissions
       (user_id, document_type, front_url, back_url, selfie_url)
     values ($1, $2, $3, $4, $5)
     returning id, status, created_at`,
    [
      req.user.id,
      type,
      `kyc/${front.filename}`,
      back ? `kyc/${back.filename}` : null,
      `kyc/${selfie.filename}`,
    ]
  );
  res.status(201).json(rows[0]);
});

router.get("/status", async (req, res) => {
  const { rows } = await pool.query(
    `select id, status, reviewer_note, created_at, reviewed_at
     from kyc_submissions where user_id = $1 order by id desc limit 1`,
    [req.user.id]
  );
  res.json(rows[0] || { status: "not_submitted" });
});

module.exports = router;