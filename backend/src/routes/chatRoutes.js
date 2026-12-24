const express = require("express");
const router = express.Router();

const {
  getMessages,
  sendMessage,
} = require("../controllers/chatController");
const { validateChatMessage } = require("../middleware/validation");
const { authenticateToken } = require("../middleware/auth");

// GET /api/chat/teams/:teamId/messages
router.get("/teams/:teamId/messages", authenticateToken, getMessages);

// POST /api/chat/teams/:teamId/messages (admin only)
router.post(
  "/teams/:teamId/messages",
  authenticateToken,
  validateChatMessage,
  sendMessage
);

module.exports = router;
