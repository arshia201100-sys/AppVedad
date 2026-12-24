const express = require("express");
const router = express.Router();

const { deleteAnnouncement } = require("../controllers/announcementController");
const { authenticateToken } = require("../middleware/auth");

// DELETE /api/announcements/:id (admin only)
router.delete("/:id", authenticateToken, deleteAnnouncement);

module.exports = router;
