const express = require("express");
const router = express.Router();

const {
  getTeam,
  getMembers,
  getAnnouncements,
  createAnnouncement,
  getRanks,
  setRank,
  banUser,
  unbanUser,
  togglePremium,
  makeAdmin,
  removeAdmin,
} = require("../controllers/teamController");
const {
  validateRank,
  validateAnnouncement,
} = require("../middleware/validation");

// GET /api/teams/:id
router.get("/:id", getTeam);

// GET /api/teams/:id/members
router.get("/:id/members", getMembers);

// GET /api/teams/:id/announcements
router.get("/:id/announcements", getAnnouncements);

// POST /api/teams/:id/announcements (admin only)
router.post("/:id/announcements", validateAnnouncement, createAnnouncement);

// GET /api/teams/:id/ranks
router.get("/:id/ranks", getRanks);

// POST /api/teams/:id/ranks (admin only)
router.post("/:id/ranks", validateRank, setRank);

// POST /api/teams/:id/ban (admin only)
router.post("/:id/ban", banUser);

// POST /api/teams/:id/unban (admin only)
router.post("/:id/unban", unbanUser);

// POST /api/teams/:id/premium (super admin only)
router.post("/:id/premium", togglePremium);

// POST /api/teams/:id/make-admin (super admin only)
router.post("/:id/make-admin", makeAdmin);

// POST /api/teams/:id/remove-admin (super admin only)
router.post("/:id/remove-admin", removeAdmin);

module.exports = router;
