const express = require("express");
const pool = require("../db");
const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");
const { uploadMedia } = require("../middleware/upload");

const router = express.Router();

function runUploadMiddleware(req, res) {
  return new Promise((resolve, reject) => {
    if (typeof uploadMedia === "function") {
      return uploadMedia(req, res, (err) => (err ? reject(err) : resolve()));
    }
    if (uploadMedia && typeof uploadMedia.any === "function") {
      return uploadMedia.any()(req, res, (err) => (err ? reject(err) : resolve()));
    }
    return resolve();
  });
}

function extractUploadedFiles(req) {
  const files = [];
  if (req.file) files.push(req.file);
  if (Array.isArray(req.files)) {
    files.push(...req.files);
  } else if (req.files && typeof req.files === "object") {
    for (const group of Object.values(req.files)) {
      if (Array.isArray(group)) files.push(...group);
    }
  }
  return files;
}

function buildMediaUrl(file) {
  if (file?.filename) {
    return `/uploads/media/${file.filename}`;
  }
  return file?.url || file?.secure_url || null;
}

// GET /api/projects - public list (hides 'draft' and 'rejected' projects)
router.get("/", async (req, res, next) => {
  try {
    const { status, category } = req.query;
    const conditions = ["p.status NOT IN ('draft', 'rejected')"];
    const params = [];

    if (status && !["draft", "rejected"].includes(String(status))) {
      params.push(status);
      conditions.push(`p.status = $${params.length}`);
    }
    if (category) {
      params.push(category);
      conditions.push(`p.category = $${params.length}`);
    }

    const whereClause = `WHERE ${conditions.join(" AND ")}`;

    const query = `
      SELECT
        p.*,
        u.full_name AS farmer_name,
        u.city AS farmer_city,
        COALESCE(SUM(i.amount) FILTER (WHERE i.status IN ('escrowed', 'settled')), 0) AS raised_amount,
        COUNT(i.id) FILTER (WHERE i.status IN ('escrowed', 'settled')) AS investor_count
      FROM public.projects p
      LEFT JOIN public.users u ON u.id = p.farmer_id
      LEFT JOIN public.investments i ON i.project_id = p.id
      ${whereClause}
      GROUP BY p.id, u.full_name, u.city
      ORDER BY p.created_at DESC
    `;

    const result = await pool.query(query, params);
    return res.json({ projects: result.rows });
  } catch (err) {
    return next(err);
  }
});

// GET /api/projects/:id - view project details + media + updates (hides 'draft' and 'rejected')
router.get("/:id", async (req, res, next) => {
  try {
    const projectId = Number(req.params.id);
    if (!Number.isInteger(projectId) || projectId <= 0) {
      return res.status(400).json({ error: "Invalid project id" });
    }

    const projectRes = await pool.query(
      `SELECT
         p.*,
         u.full_name AS farmer_name,
         u.city AS farmer_city,
         COALESCE(SUM(i.amount) FILTER (WHERE i.status IN ('escrowed', 'settled')), 0) AS raised_amount,
         COUNT(i.id) FILTER (WHERE i.status IN ('escrowed', 'settled')) AS investor_count
       FROM public.projects p
       LEFT JOIN public.users u ON u.id = p.farmer_id
       LEFT JOIN public.investments i ON i.project_id = p.id
       WHERE p.id = $1 AND p.status NOT IN ('draft', 'rejected')
       GROUP BY p.id, u.full_name, u.city`,
      [projectId]
    );

    if (projectRes.rows.length === 0) {
      return res.status(404).json({ error: "Project not found" });
    }

    const mediaRes = await pool.query(
      "SELECT id, media_type, url FROM public.project_media WHERE project_id = $1 ORDER BY id ASC",
      [projectId]
    );

    const updatesRes = await pool.query(
      "SELECT id, client_uuid, stage, caption, photo_url, created_at FROM public.progress_updates WHERE project_id = $1 ORDER BY created_at DESC",
      [projectId]
    );

    return res.json({
      project: projectRes.rows[0],
      media: mediaRes.rows,
      updates: updatesRes.rows,
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/projects - create a project (farmer + approved KYC + media upload support)
router.post(
  "/",
  requireAuth,
  requireRole("farmer"),
  requireKyc,
  async (req, res, next) => {
    try {
      await runUploadMiddleware(req, res);

      const farmerId = req.user.id;
      const {
        title,
        category,
        location,
        funding_goal,
        share_price = 50,
        cycle_months,
        estimated_yield = null,
        projected_roi = null,
        payout_date = null,
        status = "draft",
      } = req.body;

      let media = req.body.media || [];
      if (typeof media === "string") {
        try {
          media = JSON.parse(media);
        } catch {
          media = [];
        }
      }

      if (!title || !category || !location || !funding_goal || !cycle_months) {
        return res.status(400).json({
          error: "title, category, location, funding_goal, and cycle_months are required",
        });
      }

      const allowedInitialStatuses = ["draft", "pending_review"];
      const safeStatus = allowedInitialStatuses.includes(status) ? status : "draft";

      const result = await pool.query(
        `INSERT INTO public.projects (
           farmer_id, title, category, location, funding_goal, share_price,
           cycle_months, estimated_yield, projected_roi, payout_date, status
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
         RETURNING *`,
        [
          farmerId,
          title,
          category,
          location,
          Number(funding_goal),
          Number(share_price),
          Number(cycle_months),
          estimated_yield,
          projected_roi !== null && projected_roi !== "" ? Number(projected_roi) : null,
          payout_date,
          safeStatus,
        ]
      );

      const createdProject = result.rows[0];
      const insertedMedia = [];

      const uploadedFiles = extractUploadedFiles(req);
      for (const file of uploadedFiles) {
        const fileUrl = buildMediaUrl(file);
        if (!fileUrl) continue;
        const mediaType = file.mimetype && file.mimetype.startsWith("video/") ? "video" : "photo";
        const mediaRow = await pool.query(
          "INSERT INTO public.project_media (project_id, media_type, url) VALUES ($1, $2, $3) RETURNING *",
          [createdProject.id, mediaType, fileUrl]
        );
        insertedMedia.push(mediaRow.rows[0]);
      }

      if (Array.isArray(media) && media.length > 0) {
        for (const item of media) {
          if (item?.url && ["photo", "video"].includes(item?.media_type)) {
            const mediaRow = await pool.query(
              "INSERT INTO public.project_media (project_id, media_type, url) VALUES ($1, $2, $3) RETURNING *",
              [createdProject.id, item.media_type, item.url]
            );
            insertedMedia.push(mediaRow.rows[0]);
          }
        }
      }

      return res.status(201).json({ project: createdProject, media: insertedMedia });
    } catch (err) {
      return next(err);
    }
  }
);

module.exports = router;
