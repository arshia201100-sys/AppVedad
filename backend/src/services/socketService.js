const jwt = require("jsonwebtoken");

/**
 * Socket.io service for real-time chat
 * @param {Server} io - Socket.io server instance
 * @param {PrismaClient} prisma - Prisma client
 * @param {RedisClient} redisClient - Redis client (presence)
 */
module.exports = function socketService(io, prisma, redisClient) {
  const ioRedis = redisClient;

  // Middleware: authenticate socket connections via JWT
  io.use((socket, next) => {
    try {
      const token =
        socket.handshake.auth.token ||
        socket.handshake.query.token ||
        socket.handshake.headers["authorization"];

      if (!token) {
        return next(new Error("Authentication required"));
      }

      const cleanToken = token.startsWith("Bearer ")
        ? token.slice(7)
        : token;

      const decoded = jwt.verify(cleanToken, process.env.JWT_SECRET);
      socket.userId = decoded.userId;
      next();
    } catch (error) {
      next(new Error("Invalid or expired token"));
    }
  });

  io.on("connection", (socket) => {
    const userId = socket.userId;

    // Join a team room
    socket.on("join-team", (teamId) => {
      if (!teamId) return;
      socket.join(`team:${teamId}`);
      socket.currentTeam = teamId;

      // Mark user online in Redis
      if (ioRedis) {
        ioRedis
          .set(`user:${userId}:online`, "1", "EX", 300)
          .catch(() => {});
      }

      socket.emit("joined", { teamId });
    });

    // Leave a team room
    socket.on("leave-team", (teamId) => {
      if (!teamId) return;
      socket.leave(`team:${teamId}`);
      socket.currentTeam = null;
    });

    // Send a chat message (admin-only rooms enforced in REST too)
    socket.on("send-message", async ({ teamId, text }) => {
      if (!teamId || !text) {
        socket.emit("error", { message: "팀Id و متن پیام الزامی است" });
        return;
      }

      try {
        const user = await prisma.user.findUnique({
          where: { id: userId },
          select: {
            id: true,
            displayName: true,
            teamId: true,
            role: true,
          },
        });

        if (!user || user.teamId !== teamId) {
          socket.emit("error", { message: "دسترسی به این تیم وجود ندارد" });
          return;
        }

        const isAdmin =
          user.role === "SUPER_ADMIN" ||
          user.role === "ADMIN";

        if (!isAdmin) {
          socket.emit("error", { message: "فقط مدیران می‌توانند پیام بفرستند" });
          return;
        }

        const message = await prisma.chatMessage.create({
          data: {
            teamId,
            senderId: userId,
            senderName: user.displayName,
            text,
          },
        });

        // Broadcast to everyone in the team room
        io.to(`team:${teamId}`).emit("new-message", {
          id: message.id,
          teamId,
          senderId: userId,
          senderName: user.displayName,
          text: message.text,
          createdAt: message.createdAt,
        });
      } catch (error) {
        socket.emit("error", { message: "خطا در ارسال پیام" });
      }
    });

    // Typing indicator
    socket.on("typing", ({ teamId, isTyping }) => {
      if (!teamId || socket.currentTeam !== teamId) return;
      socket.to(`team:${teamId}`).emit("user-typing", {
        userId,
        isTyping,
      });
    });

    socket.on("disconnect", () => {
      if (ioRedis) {
        ioRedis.del(`user:${userId}:online`).catch(() => {});
      }
    });
  });
};
