const { prisma } = require("../config/db");
const { AppError } = require("../middleware/error");

/**
 * GET /api/teams/:id
 * Get team details
 */
async function getTeam(req, res, next) {
  try {
    const { id } = req.params;

    const team = await prisma.team.findUnique({
      where: { id },
      include: {
        owner: {
          select: {
            id: true,
            username: true,
            displayName: true,
            profileImageUrl: true,
          },
        },
        members: {
          select: {
            id: true,
            username: true,
            displayName: true,
            bio: true,
            profileImageUrl: true,
            rank: true,
            rankColorHex: true,
            role: true,
            isPremium: true,
            isBanned: true,
            isVerified: true,
            createdAt: true,
          },
        },
        announcements: {
          orderBy: { createdAt: "desc" },
          take: 50,
        },
      },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    res.json({
      success: true,
      data: { team },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/teams/:id/members
 * Get team members
 */
async function getMembers(req, res, next) {
  try {
    const { id } = req.params;

    const members = await prisma.user.findMany({
      where: { teamId: id },
      select: {
        id: true,
        username: true,
        displayName: true,
        bio: true,
        profileImageUrl: true,
        rank: true,
        rankColorHex: true,
        role: true,
        isPremium: true,
        isVerified: true,
        isBanned: true,
        createdAt: true,
      },
      orderBy: [{ role: "asc" }, { displayName: "asc" }],
    });

    res.json({
      success: true,
      data: {
        members,
        count: members.length,
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/teams/:id/announcements
 * Get team announcements
 */
async function getAnnouncements(req, res, next) {
  try {
    const { id } = req.params;

    const announcements = await prisma.announcement.findMany({
      where: { teamId: id },
      orderBy: { createdAt: "desc" },
    });

    res.json({
      success: true,
      data: { announcements },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/announcements
 * Create team announcement (admin only)
 */
async function createAnnouncement(req, res, next) {
  try {
    const { id } = req.params;
    const { title, message } = req.body;

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    // Check admin access
    const isAdmin =
      req.user.role === "SUPER_ADMIN" ||
      team.adminIds.includes(req.user.id) ||
      team.ownerId === req.user.id;

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند اعلان ایجاد کنند",
      });
    }

    const announcement = await prisma.announcement.create({
      data: {
        teamId: id,
        title,
        message,
        postedBy: req.user.id,
      },
    });

    res.status(201).json({
      success: true,
      data: { announcement },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/teams/:id/ranks
 * Get team ranks
 */
async function getRanks(req, res, next) {
  try {
    const { id } = req.params;

    const membersWithRanks = await prisma.user.findMany({
      where: {
        teamId: id,
        rank: { not: null },
      },
      select: {
        id: true,
        displayName: true,
        rank: true,
        rankColorHex: true,
        isPremium: true,
      },
    });

    res.json({
      success: true,
      data: { ranks: membersWithRanks },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/ranks
 * Set user rank (admin only)
 */
async function setRank(req, res, next) {
  try {
    const { id } = req.params;
    const { userId, title, colorHex } = req.body;

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    // Check admin access
    const isAdmin =
      req.user.role === "SUPER_ADMIN" ||
      team.adminIds.includes(req.user.id) ||
      team.ownerId === req.user.id;

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند رتبه تعیین کنند",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId, teamId: id },
      data: {
        rank: title || null,
        rankColorHex: colorHex || null,
      },
      select: {
        id: true,
        displayName: true,
        rank: true,
        rankColorHex: true,
      },
    });

    if (!user) {
      return res.status(404).json({
        success: false,
        error: "user_not_found",
        message: "کاربر در این تیم یافت نشد",
      });
    }

    res.json({
      success: true,
      data: { rank: user },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/ban
 * Ban user (admin only)
 */
async function banUser(req, res, next) {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    const isAdmin =
      req.user.role === "SUPER_ADMIN" ||
      team.adminIds.includes(req.user.id) ||
      team.ownerId === req.user.id;

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند کاربر را بن کنند",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId, teamId: id },
      data: { isBanned: true },
      select: { id: true, displayName: true, isBanned: true },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/unban
 * Unban user (admin only)
 */
async function unbanUser(req, res, next) {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    const isAdmin =
      req.user.role === "SUPER_ADMIN" ||
      team.adminIds.includes(req.user.id) ||
      team.ownerId === req.user.id;

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند بن را بردارند",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId, teamId: id },
      data: { isBanned: false },
      select: { id: true, displayName: true, isBanned: true },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/premium
 * Toggle premium status (super admin only)
 */
async function togglePremium(req, res, next) {
  try {
    const { id } = req.params;
    const { userId, isPremium } = req.body;

    if (req.user.role !== "SUPER_ADMIN") {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مالک اصلی می‌تواند پریمیوم فعال/غیرفعال کند",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId },
      data: { isPremium },
      select: { id: true, displayName: true, isPremium: true },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/make-admin
 * Make user admin (super admin only)
 */
async function makeAdmin(req, res, next) {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    if (req.user.role !== "SUPER_ADMIN") {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مالک اصلی می‌تواند مدیرстановиد",
      });
    }

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId, teamId: id },
      data: { role: "ADMIN" },
      select: { id: true, displayName: true, role: true },
    });

    // Add to adminIds
    await prisma.team.update({
      where: { id },
      data: {
        adminIds: {
          push: userId,
        },
      },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/teams/:id/remove-admin
 * Remove admin (super admin only)
 */
async function removeAdmin(req, res, next) {
  try {
    const { id } = req.params;
    const { userId } = req.body;

    if (req.user.role !== "SUPER_ADMIN") {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مالک اصلی می‌تواند مدیر را عزل کند",
      });
    }

    const team = await prisma.team.findUnique({
      where: { id },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    const user = await prisma.user.update({
      where: { id: userId, teamId: id },
      data: { role: "MEMBER" },
      select: { id: true, displayName: true, role: true },
    });

    // Remove from adminIds
    await prisma.team.update({
      where: { id },
      data: {
        adminIds: {
          set: team.adminIds.filter((existingId) => existingId !== userId),
        },
      },
    });

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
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
};
