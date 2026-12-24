const { body, param, query, validationResult } = require("express-validator");

/**
 * Handle validation errors from express-validator
 */
function handleValidationErrors(req, res, next) {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({
      success: false,
      error: "validation_error",
      message: "ورودی نامعتبر است",
      errors: errors.array().map((e) => ({
        field: e.param,
        message: e.msg,
      })),
    });
  }
  next();
}

/**
 * Validation rules for team code
 */
const validateTeamCode = [
  body("code")
    .trim()
    .notEmpty()
    .withMessage("کد تیم را وارد کنید")
    .isLength({ min: 3, max: 20 })
    .withMessage("کد تیم باید بین ۳ تا ۲۰ کاراکتر باشد")
    .isAlphanumeric()
    .withMessage("کد 팀 فقط می‌تواند حاوی حروف و اعداد باشد"),
  handleValidationErrors,
];

/**
 * Validation rules for user profile
 */
const validateUserProfile = [
  body("displayName")
    .trim()
    .notEmpty()
    .withMessage("نام نمایشی را وارد کنید")
    .isLength({ min: 2, max: 50 })
    .withMessage("نام نمایشی باید بین ۲ تا ۵۰ کاراکتر باشد"),
  body("username")
    .trim()
    .notEmpty()
    .withMessage("یوزرنیم را وارد کنید")
    .isLength({ min: 3, max: 30 })
    .withMessage("یوزرنیم باید بین ۳ تا ۳۰ کاراکتر باشد")
    .matches(/^[a-zA-Z0-9_]+$/)
    .withMessage("یوزرنیم فقط می‌تواند حاوی حروف، اعداد و خط پایین باشد"),
  body("bio")
    .optional()
    .isLength({ max: 500 })
    .withMessage("بیو نمی‌تواند بیش از ۵۰۰ کاراکتر باشد"),
  handleValidationErrors,
];

/**
 * Validation rules for login
 */
const validateLogin = [
  body("username")
    .trim()
    .notEmpty()
    .withMessage("یوزرنیم را وارد کنید"),
  body("password")
    .notEmpty()
    .withMessage("رمز عبور را وارد کنید")
    .isLength({ min: 6 })
    .withMessage("رمز عبور باید حداقل ۶ کاراکتر باشد"),
  handleValidationErrors,
];

/**
 * Validation rules for rank
 */
const validateRank = [
  body("title")
    .trim()
    .notEmpty()
    .withMessage("عنوان رتبه را وارد کنید")
    .isLength({ min: 1, max: 30 })
    .withMessage("رتبه باید بین ۱ تا ۳۰ کاراکتر باشد"),
  body("colorHex")
    .optional()
    .matches(/^#[0-9A-Fa-f]{6}$/)
    .withMessage("رنگ باید در فرمت هگزadecimal باشد (مثلاً #FF3B30)"),
  handleValidationErrors,
];

/**
 * Validation rules for announcement
 */
const validateAnnouncement = [
  body("title")
    .trim()
    .notEmpty()
    .withMessage("عنوان اعلان را وارد کنید")
    .isLength({ max: 100 }),
  body("message")
    .trim()
    .notEmpty()
    .withMessage("متن اعلان را وارد کنید")
    .isLength({ max: 1000 }),
  handleValidationErrors,
];

/**
 * Validation rules for chat message
 */
const validateChatMessage = [
  body("text")
    .trim()
    .notEmpty()
    .withMessage("متن پیام را وارد کنید")
    .isLength({ max: 1000 }),
  handleValidationErrors,
];

module.exports = {
  validateTeamCode,
  validateUserProfile,
  validateLogin,
  validateRank,
  validateAnnouncement,
  validateChatMessage,
};
