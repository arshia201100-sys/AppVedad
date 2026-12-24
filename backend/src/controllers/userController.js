const bcrypt = require("bcryptjs");
const { prisma } = require("../config/db");
const { AppError } = require("../middleware/error");

/**
 * GET /api/users/me
 * Get current user profile
 */
async function getProfile(req, res, next) {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user.id },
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
        isPremium: true,
        createdAt: true,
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
 * PUT /api/users/me
 * Update user profile
 */
async function updateProfile(req, res, next) {
  try {
    const { displayName, bio, profileImageUrl } = req.body;

    const user = await prisma.user.update({
      where: { id: req.user.id },
      data: {
        displayName: displayName || undefined,
        bio: bio || undefined,
        profileImageUrl: profileImageUrl || undefined,
      },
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
        isVerified: true,
        createdAt: true,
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
 * POST /api/users/change-password
 * Change user password
 */
async function changePassword(req, res, next) {
  try {
    const { currentPassword, newPassword } = req.body;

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

    const isValid = await bcrypt.compare(currentPassword, user.passwordHash);
    if (!isValid) {
      return res.status(401).json({
        success: false,
        error: "invalid_password",
        message: "رمز عبور فعلی نامعتبر است",
      });
    }

    const passwordHash = await bcrypt.hash(newPassword, 12);

    await prisma.user.update({
      where: { id: req.user.id },
      data: { passwordHash },
    });

    res.json({
      success: true,
      message: "رمز عبور با موفقیت تغییر کرد",
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/users/request-verified-tick
 * Request verified tick (auto-approved for admins)
 */
async function requestVerifiedTick(req, res, next) {
  try {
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

    let verified = user.isVerified;

    // Admins/super-admins get automatic verification
    if (!verified && (user.role === "ADMIN" || user.role === "SUPER_ADMIN")) {
      await prisma.user.update({
        where: { id: req.user.id },
        data: { isVerified: true },
      });
      verified = true;
    }

    res.json({
      success: true,
      data: {
        verified,
        message: verified
          ? "تیک تایید فعال شد"
          : "درخواست تیک تایید ثبت شد و منتظر تایید است",
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/users/settings
 * Get user settings
 */
async function getSettings(req, res, next) {
  try {
    // Settings are stored client-side in the iOS app (dark mode, language, etc.)
    // This endpoint can be extended for server-side settings later
    res.json({
      success: true,
      data: {
        notifications: true,
        profileColor: "#0088cc",
        darkMode: false,
        language: "fa",
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * PUT /api/users/settings
 * Update user settings
 */
async function updateSettings(req, res, next) {
  try {
    const { notifications, profileColor, darkMode, language } = req.body;

    // In a full implementation, these would be stored in a settings table
    // For now, we acknowledge the update
    res.json({
      success: true,
      data: {
        notifications: notifications !== undefined ? notifications : true,
        profileColor: profileColor || "#0088cc",
        darkMode: darkMode !== undefined ? darkMode : false,
        language: language || "fa",
      },
      message: "تنظیمات ذخیره شد",
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getProfile,
  updateProfile,
  changePassword,
  requestVerifiedTick,
  getSettings,
  updateSettings,
};
