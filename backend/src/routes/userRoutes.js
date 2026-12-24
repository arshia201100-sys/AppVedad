const express = require("express");
const router = express.Router();

const {
  getProfile,
  updateProfile,
  changePassword,
  requestVerifiedTick,
  getSettings,
  updateSettings,
} = require("../controllers/userController");
const { authenticateToken } = require("../middleware/auth");

// GET /api/users/me
router.get("/me", authenticateToken, getProfile);

// PUT /api/users/me
router.put("/me", authenticateToken, updateProfile);

// POST /api/users/change-password
router.post("/change-password", authenticateToken, changePassword);

// POST /api/users/request-verified-tick
router.post("/request-verified-tick", authenticateToken, requestVerifiedTick);

// GET /api/users/settings
router.get("/settings", authenticateToken, getSettings);

// PUT /api/users/settings
router.put("/settings", authenticateToken, updateSettings);

module.exports = router;
