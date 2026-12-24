const jwt = require("jsonwebtoken");
const bcrypt = require("bcryptjs");
const { prisma } = require("../config/db");
const { AppError } = require("../middleware/error");

/**
 * Generate JWT token
 */
function generateToken(userId) {
  return jwt.sign({ userId }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || "7d",
  });
}

/**
 * POST /api/auth/team-code/validate
 * Validate team invite code
 */
async function validateTeamCode(req, res, next) {
  try {
    const { code } = req.body;

    const team = await prisma.team.findUnique({
      where: { inviteCode: code.toUpperCase() },
      select: {
        id: true,
        name: true,
        bio: true,
        inviteCode: true,
        memberIds: true,
        adminIds: true,
        ownerId: true,
      },
    });

    if (!team) {
      return res.status(404).json({
        success: false,
        error: "invalid_code",
        message: "کد دعوت نادرست است",
      });
    }

    res.json({
      success: true,
      data: {
        teamId: team.id,
        teamName: team.name,
        teamBio: team.bio,
        inviteCode: team.inviteCode,
        memberCount: team.memberIds.length,
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/auth/profile-setup
 * Create user profile after team code validation
 */
async function setupProfile(req, res, next) {
  try {
    const { displayName, username, bio, teamId, password } = req.body;

    // Check if username already exists
    const existingUser = await prisma.user.findUnique({
      where: { username },
    });
    if (existingUser) {
      return res.status(409).json({
        success: false,
        error: "username_exists",
        message: "این یوزرنیم قبلاً استفاده شده است",
      });
    }

    // Verify team exists
    const team = await prisma.team.findUnique({
      where: { id: teamId },
    });
    if (!team) {
      return res.status(404).json({
        success: false,
        error: "team_not_found",
        message: "تیم یافت نشد",
      });
    }

    // Hash password
    const passwordHash = await bcrypt.hash(password, 12);

    // Create user
    const user = await prisma.user.create({
      data: {
        username,
        displayName,
        bio: bio || "",
        teamId,
        role: "MEMBER",
        passwordHash,
      },
      select: {
        id: true,
        username: true,
        displayName: true,
        bio: true,
        teamId: true,
        role: true,
        isBanned: true,
        isPremium: true,
        isVerified: true,
        createdAt: true,
      },
    });

    // Add user to team member list
    await prisma.team.update({
      where: { id: teamId },
      data: {
        memberIds: {
          push: user.id,
        },
      },
    });

    const token = generateToken(user.id);

    res.status(201).json({
      success: true,
      data: {
        user,
        token,
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/auth/login
 * Login with username and password
 */
async function login(req, res, next) {
  try {
    const { username, password } = req.body;

    const user = await prisma.user.findUnique({
      where: { username },
    });

    if (!user) {
      return res.status(401).json({
        success: false,
        error: "invalid_credentials",
        message: "یوزرنیم یا رمز عبور نامعتبر است",
      });
    }

    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        error: "invalid_credentials",
        message: "یوزرنیم یا رمز عبور نامعتبر است",
      });
    }

    if (user.isBanned) {
      return res.status(403).json({
        success: false,
        error: "banned",
        message: "کاربر بن شده است",
      });
    }

    const token = generateToken(user.id);

    res.json({
      success: true,
      data: {
        user: {
          id: user.id,
          username: user.username,
          displayName: user.displayName,
          bio: user.bio,
          profileImageUrl: user.profileImageUrl,
          teamId: user.teamId,
          rank: user.rank,
          rankColorHex: user.rankColorHex,
          role: user.role,
          isBanned: user.isBanned,
          isPremium: user.isPremium,
          isVerified: user.isVerified,
          createdAt: user.createdAt,
        },
        token,
      },
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/auth/me
 * Get current user profile
 */
async function me(req, res, next) {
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
        isBanned: true,
        isPremium: true,
        isVerified: true,
        createdAt: true,
      },
    });

    if (!user) {
      return res.status(404).json({
        success: false,
        error: "user_not_found",
        message: "کاربر یافت نشد",
      });
    }

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  validateTeamCode,
  setupProfile,
  login,
  me,
};
