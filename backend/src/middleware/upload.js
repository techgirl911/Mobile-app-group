const multer = require("multer");
const path = require("path");
const fs = require("fs");
const crypto = require("crypto");

const root = path.join(__dirname, "../../uploads");

function makeUpload(folder, extensions, maxMb) {
  const dir = path.join(root, folder);
  fs.mkdirSync(dir, { recursive: true });

  return multer({
    storage: multer.diskStorage({
      destination: dir,
      filename: (req, file, cb) =>
        cb(null, crypto.randomUUID() + path.extname(file.originalname).toLowerCase()),
    }),
    limits: { fileSize: maxMb * 1024 * 1024 },
    fileFilter: (req, file, cb) => {
      const ext = path.extname(file.originalname).toLowerCase();
      if (extensions.includes(ext)) return cb(null, true);
      const err = new Error(`Only ${extensions.join(", ")} files are allowed`);
      err.status = 400;
      cb(err);
    },
  });
}

// ID cards and selfies: private
const uploadKyc = makeUpload("kyc", [".jpg", ".jpeg", ".png"], 5);

// Farm photos and short videos
const uploadMedia = makeUpload("media", [".jpg", ".jpeg", ".png", ".mp4"], 20);

module.exports = { uploadKyc, uploadMedia };