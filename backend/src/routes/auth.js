const { requireAuth, requireRole, requireKyc } = require("../middleware/auth");

router.post("/", requireAuth, requireRole("farmer"), requireKyc, async (req, res) => {
  const farmerId = req.user.id;
  // ...rest of his code
});

const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const crypto = require("crypto");
const pool = require("../db");

const router = express.Router();

// "6 74 28 91 04" -> "+237674289104"; emails become lowercase
function cleanLogin(value = "") {
  const text = String(value).trim();
  if (text.includes("@")) return { column: "email", value: text.toLowerCase() };
  let phone = text.replace(/\s/g, "");
  if (/^6\d{8}$/.test(phone)) phone = "+237" + phone;
  return { column: "phone", value: phone };
}

const isValidPassword = (p) =>
  /^\d{6}$/.test(p) || (p.length >= 8 && /\d/.test(p) && /[^A-Za-z0-9]/.test(p));

async function sendCode(userId) {
  const code = String(crypto.randomInt(100000, 1000000));
  await pool.query(
    `insert into otp_codes (user_id, code_hash, expires_at)
     values ($1, $2, now() + interval '5 minutes')`,
    [userId, await bcrypt.hash(code, 10)]
  );
  // Simulated SMS/email: the code appears in your terminal
  console.log(`OTP for user ${userId}: ${code}`);
}

router.post("/register", async (req, res) => {
  const { fullName, login, password, role } = req.body || {};
  const { column, value } = cleanLogin(login);

  if (!fullName || !value) {
    return res.status(400).json({ error: "Name and phone or email are required" });
  }
  if (!["farmer", "investor"].includes(role)) {
    return res.status(400).json({ error: "Role must be farmer or investor" });
  }
  if (!isValidPassword(String(password || ""))) {
    return res.status(400).json({
      error: "Use a 6-digit PIN, or 8+ characters with a number and a symbol",
    });
  }

  try {
    const { rows } = await pool.query(
      `insert into users (full_name, ${column}, password_hash, role)
       values ($1, $2, $3, $4) returning id`,
      [fullName, value, await bcrypt.hash(String(password), 10), role]
    );
    await sendCode(rows[0].id);
    res.status(201).json({ message: "Account created. Enter the code." });
  } catch (err) {
    if (err.code === "23505") {
      return res.status(409).json({ error: "Account already exists" });
    }
    throw err;
  }
});

router.post("/login", async (req, res) => {
  const { login, password } = req.body || {};
  const { column, value } = cleanLogin(login);

  const { rows } = await pool.query(
    `select id, password_hash from users where ${column} = $1`,
    [value]
  );
  const user = rows[0];
  if (!user || !(await bcrypt.compare(String(password || ""), user.password_hash))) {
    return res.status(401).json({ error: "Wrong details" });
  }

  await sendCode(user.id);
  res.json({ message: "Code sent" });
});

router.post("/verify-otp", async (req, res) => {
  const { login, code } = req.body || {};
  const { column, value } = cleanLogin(login);

  // Count the attempt on the newest valid code (max 5)
  const { rows } = await pool.query(
    `update otp_codes set attempts = attempts + 1
     where id = (
       select o.id from otp_codes o join users u on u.id = o.user_id
       where u.${column} = $1 and o.used_at is null and o.expires_at > now()
       order by o.id desc limit 1
     ) and attempts < 5
     returning id, user_id, code_hash`,
    [value]
  );
  const otp = rows[0];
  if (!otp || !(await bcrypt.compare(String(code || ""), otp.code_hash))) {
    return res.status(401).json({ error: "Invalid or expired code" });
  }

  await pool.query("update otp_codes set used_at = now() where id = $1", [otp.id]);

  const result = await pool.query(
    `update users set phone_verified_at =
       case when $2 = 'phone' then now() else phone_verified_at end
     where id = $1
     returning id, full_name, role`,
    [otp.user_id, column]
  );
  const user = result.rows[0];
  const token = jwt.sign({ id: user.id, role: user.role }, process.env.JWT_SECRET, {
    expiresIn: "7d",
  });

  res.json({ token, user });
});

module.exports = router;