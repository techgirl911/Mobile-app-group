require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require("path");

if (!process.env.JWT_SECRET) {
  throw new Error("JWT_SECRET is missing. Add it to backend/.env");
}

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Farm photos and videos only. Never share uploads/kyc (ID cards).
app.use("/uploads/media", express.static(path.join(__dirname, "../uploads/media")));

app.get("/health", (req, res) => {
  res.json({ status: "ok", message: "Backend is running" });
});

app.use("/api/auth", require("./routes/auth"));
app.use("/api/profile", require("./routes/profile"));
app.use("/api/kyc", require("./routes/kyc"));
app.use("/api/admin", require("./routes/admin"));
app.use("/api/projects", require("./routes/projects"));
app.use("/api/updates", require("./routes/updates"));
app.use("/api/investments", require("./routes/investments"));
app.use("/api/wallet", require("./routes/wallet"));

// Catches errors from all routes
app.use((err, req, res, next) => {
  const status = err.status || (err.name === "MulterError" ? 400 : 500);
  if (status === 500) console.error(err);
  res.status(status).json({
    error: status === 500 ? "Something went wrong" : err.message,
  });
});

app.listen(PORT, () => {
  console.log(`Server listening on http://localhost:${PORT}`);
});
