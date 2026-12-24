/**
 * Centralized error handling middleware
 */

class AppError extends Error {
  constructor(message, statusCode) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    Error.captureStackTrace(this, this.constructor);
  }
}

function notFound(req, res, next) {
  res.status(404).json({
    success: false,
    error: "not_found",
    message: "مسیر یافت نشد",
  });
}

function errorHandler(err, req, res, next) {
  let statusCode = err.statusCode || 500;
  let message = err.message || "خطای داخلی سرور";

  // Prisma errors
  if (err.code === "P2002") {
    statusCode = 409;
    message = "این مقدار قبلاً استفاده شده است";
  }
  if (err.code === "P2025") {
    statusCode = 404;
    message = "رکورد یافت نشد";
  }

  // JWT errors
  if (err.name === "JsonWebTokenError") {
    statusCode = 401;
    message = "토큰 نامعتبر است";
  }
  if (err.name === "TokenExpiredError") {
    statusCode = 401;
    message = "토큰 منقضی شده است";
  }

  // Validation errors from express-validator
  if (err.errors && Array.isArray(err.errors)) {
    statusCode = 400;
    message = err.errors.map((e) => e.msg).join(", ");
  }

  console.error(`[${new Date().toISOString()}] Error:`, {
    message: err.message,
    stack: process.env.NODE_ENV === "development" ? err.stack : undefined,
    statusCode,
  });

  res.status(statusCode).json({
    success: false,
    error: err.errorCode || "internal_error",
    message,
    ...(process.env.NODE_ENV === "development" && { stack: err.stack }),
  });
}

module.exports = { AppError, notFound, errorHandler };
