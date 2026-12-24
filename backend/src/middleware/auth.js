const jwt = require("jsonwebtoken");
const { prisma } = require("../config/db");

/**
 * Verify JWT token and attach user to req.user
 */
async function authenticateToken(req, res, next) {
  try {
    const authHeader = req.headers["authorization"];
    const token = authHeader && authHeader.split(" ")[1]; // Bearer TOKEN

    if (!token) {
      return res.status(401).json({
        success: false,
        error: "unauthorized",
        message: "توکن ارائه نشده است",
      });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await prisma.user.findUnique({
      where: { id: decoded.userId },
      select: {
        id: true,
        username: true,
        displayName: true,
        bio: true,
        profileImageUrl: true,
        teamId: true,
        rank: true,
        rankColorHex: true,
        role: true,
        isBanned: true,
        isPremium: true,
        createdAt: true,
      },
    });

    if (!user) {
      return res.status(401).json({
        success: false,
        error: "unauthorized",
        message: "کاربر یافت نشد",
      });
    }

    if (user.isBanned) {
      return res.status(403).json({
        success: false,
        error: "banned",
        message: "کاربر بن شده است",
      });
    }

    req.user = user;
    next();
  } catch (error) {
    if (error.name === "TokenExpiredError") {
      return res.status(401).json({
        success: false,
        error: "token_expired",
        message: "توکن منقضی شده است",
      });
    }
    if (error.name === "JsonWebTokenError") {
      return res.status(401).json({
        success: false,
        error: "invalid_token",
        message: "توکن نامعتبر است",
      });
    }
    next(error);
  }
}

/**
 * Optional authentication - attaches user if token is valid, otherwise continues
 */
async function optionalAuth(req, res, next) {
  try {
    const authHeader = req.headers["authorization"];
    const token = authHeader && authHeader.split(" ")[1];

    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const user = await prisma.user.findUnique({
        where: { id: decoded.userId },
        select: {
          id: true,
          username: true,
          displayName: true,
          role: true,
          isBanned: true,
        },
      });
      if (user && !user.isBanned) {
        req.user = user;
      }
    }
    next();
  } catch (error) {
    next(); // Continue without auth
  }
}

/**
 * Role-based access control middleware
 */
function requireRole(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        success: false,
        error: "unauthorized",
        message: "احراز هویت ضروری است",
      });
    }
    if (!allowedRoles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        error: "forbidden",
        message: "دسترسی مجاز نیست",
      });
    }
    next();
  };
}

/**
 * Check if user is admin or super admin of the team
 */
function requireTeamAdmin(req, res, next) {
  if (!req.user) {
    return res.status(401).json({
      success: false,
      error: "unauthorized",
      message: "احراز هویت ضروری است",
    });
  }

  const isAdmin =
    req.user.role === "SUPER_ADMIN" ||
    (req.user.teamId &&
      req.user.adminIds &&
      req.user.adminIds.includes(req.user.id));

  if (!isAdmin) {
    return res.status(403).json({
      success: false,
      error: "forbidden",
      message: "فقط مدیران می‌توانند این عملیات را انجام دهند",
    });
  }
  next();
}

/**
 * Check if user is super admin
 */
function requireSuperAdmin(req, res, next) {
  if (!req.user || req.user.role !== "SUPER_ADMIN") {
    return res.status(403).json({
      success: false,
      error: "forbidden",
      message: "فقط مالک اصلی می‌تواند این عملیات را انجام دهد",
    });
  }
  next();
}

module.exports = {
  authenticateToken,
  optionalAuth,
  requireRole,
  requireTeamAdmin,
  requireSuperAdmin,
};
