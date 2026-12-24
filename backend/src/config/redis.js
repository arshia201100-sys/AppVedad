const { createClient } = require("redis");

const redisClient = createClient({
  url: process.env.REDIS_URL || "redis://localhost:6379",
});

redisClient.on("error", (err) => {
  console.error("❌ Redis error:", err.message);
});

redisClient.on("connect", () => {
  console.log("✅ Redis connected");
});

async function connectRedis() {
  try {
    await redisClient.connect();
  } catch (error) {
    console.error("❌ Redis connection error:", error.message);
  }
}

module.exports = { redisClient, connectRedis };
