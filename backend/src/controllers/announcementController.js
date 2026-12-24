const { prisma } = require("../config/db");
const { AppError } = require("../middleware/error");

/**
 * DELETE /api/announcements/:id
 * Delete announcement (admin only)
 */
async function deleteAnnouncement(req, res, next) {
  try {
    const { id } = req.params;

    const announcement = await prisma.announcement.findUnique({
      where: { id },
      include: {
        team: {
          select: {
            adminIds: true,
            ownerId: true,
          },
        },
      },
    });

    if (!announcement) {
      return res.status(404).json({
        success: false,
        error: "announcement_not_found",
        message: "اعلان یافت نشد",
      });
    }

    const isAdmin =
      req.user.role === "SUPER_ADMIN" ||
      announcement.team.adminIds.includes(req.user.id) ||
      announcement.team.ownerId === req.user.id;

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند اعلان را حذف کنند",
      });
    }

    await prisma.announcement.delete({
      where: { id },
    });

    res.json({
      success: true,
      message: "اعلان حذف شد",
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  deleteAnnouncement,
};
