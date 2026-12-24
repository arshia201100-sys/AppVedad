const express = require("express");
const router = express.Router();

const {
  validateTeamCode,
  setupProfile,
  login,
  me,
} = require("../controllers/authController");
const {
  validateTeamCode: vTeamCode,
  validateUserProfile,
  validateLogin,
} = require("../middleware/validation");
const { authenticateToken } = require("../middleware/auth");

// POST /api/auth/team-code/validate
router.post("/team-code/validate", vTeamCode, validateTeamCode);

// POST /api/auth/profile-setup
router.post("/profile-setup", validateUserProfile, setupProfile);

// POST /api/auth/login
router.post("/login", validateLogin, login);

// GET /api/auth/me (authenticated)
router.get("/me", authenticateToken, me);

module.exports = router;
