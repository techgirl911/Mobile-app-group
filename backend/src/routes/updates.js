const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

router.post("/", requireAuth, requireRole("farmer"), requireKyc, async (req, res) => {
  const farmerId = req.user.id;
  // ...rest of his code
});

const crypto = require("crypto");
const express = require("express");
const pool = require("../db");

const router = express.Router();

const VALID_STAGES = ["planting", "growth", "harvest"];

// GET /api/updates?projectId=... - list farm progress updates
router.get("/", async (req, res, next) => {
  try {
    const { projectId } = req.query;

    if (projectId) {
      const pid = Number(projectId);
      if (!Number.isInteger(pid) || pid <= 0) {
        return res.status(400).json({ error: "Invalid projectId" });
      }

      const result = await pool.query(
        `SELECT pu.*, p.title AS project_title, p.location
         FROM public.progress_updates pu
         JOIN public.projects p ON p.id = pu.project_id
         WHERE pu.project_id = $1
         ORDER BY pu.created_at DESC`,
        [pid]
      );
      return res.json({ updates: result.rows });
    }

    const result = await pool.query(
      `SELECT pu.*, p.title AS project_title, p.location
       FROM public.progress_updates pu
       JOIN public.projects p ON p.id = pu.project_id
       ORDER BY pu.created_at DESC`
    );
    return res.json({ updates: result.rows });
  } catch (err) {
    return next(err);
  }
});

// POST /api/updates - create a farm progress update (idempotent via client_uuid)
router.post("/", async (req, res, next) => {
  try {
    const { project_id, stage, caption, photo_url = null, client_uuid } = req.body;
    const pid = Number(project_id);

    if (!Number.isInteger(pid) || pid <= 0 || !stage || !caption) {
      return res.status(400).json({
        error: "project_id, stage ('planting' | 'growth' | 'harvest'), and caption are required",
      });
    }

    if (!VALID_STAGES.includes(stage)) {
      return res.status(400).json({
        error: `Invalid stage. Allowed values: ${VALID_STAGES.join(", ")}`,
      });
    }

    const uuidToUse = client_uuid || crypto.randomUUID();

    // Check if client_uuid was already submitted (offline retry safety)
    const existing = await pool.query(
      "SELECT * FROM public.progress_updates WHERE client_uuid = $1",
      [uuidToUse]
    );
    if (existing.rows.length > 0) {
      return res.status(200).json({ update: existing.rows[0], deduplicated: true });
    }

    const result = await pool.query(
      `INSERT INTO public.progress_updates (project_id, client_uuid, stage, caption, photo_url)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [pid, uuidToUse, stage, caption, photo_url]
    );

    return res.status(201).json({ update: result.rows[0] });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
