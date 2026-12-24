const { prisma } = require("../config/db");
const { AppError } = require("../middleware/error");

/**
 * GET /api/chat/teams/:teamId/messages
 * Get chat messages for a team
 */
async function getMessages(req, res, next) {
  try {
    const { teamId } = req.params;
    const { limit = 50, before } = req.query;

    const messages = await prisma.chatMessage.findMany({
      where: {
        teamId,
        ...(before && { createdAt: { lt: new Date(before) } }),
      },
      orderBy: { createdAt: "desc" },
      take: parseInt(limit),
    });

    res.json({
      success: true,
      data: {
        messages: messages.reverse(),
        count: messages.length,
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/chat/teams/:teamId/messages
 * Send chat message (admin only)
 */
async function sendMessage(req, res, next) {
  try {
    const { teamId } = req.params;
    const { text } = req.body;

    const user = await prisma.user.findUnique({
      where: { id: req.user.id },
    });

    if (!user) {
      return res.status(404).json({
        success: false,
        error: "user_not_found",
        message: "کاربر یافت نشد",
      });
    }

    const isAdmin =
      user.role === "SUPER_ADMIN" || user.role === "ADMIN";

    if (!isAdmin) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "فقط مدیران می‌توانند پیام بفرستند",
      });
    }

    const message = await prisma.chatMessage.create({
      data: {
        teamId,
        senderId: user.id,
        senderName: user.displayName,
        text,
      },
    });

    res.status(201).json({
      success: true,
      data: { message },
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getMessages,
  sendMessage,
};
