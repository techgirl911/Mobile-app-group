const jwt = require("jsonwebtoken");
const pool = require("../db");

// Blocks anyone who isn't signed in
function requireAuth(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: "Please sign in" });

  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET); // { id, role }
  } catch {
    return res.status(401).json({ error: "Session expired. Sign in again" });
  }
  next();
}

// Example: requireRole("admin")
const requireRole = (...roles) => (req, res, next) => {
  if (!roles.includes(req.user.role)) {
    return res.status(403).json({ error: "You are not allowed to do this" });
  }
  next();
};

// Publishing and investing need approved KYC
async function requireKyc(req, res, next) {
  const { rows } = await pool.query(
    "select 1 from kyc_submissions where user_id = $1 and status = 'approved'",
    [req.user.id]
  );
  if (!rows.length) {
    return res.status(403).json({ error: "KYC approval required" });
  }
  next();
}

module.exports = { requireAuth, requireRole, requireKyc };