// Centralized, validated configuration.
// Everything that reads process.env goes through here so the rest of the
// codebase never touches process.env directly (easier to test + audit).

require('dotenv').config();

function required(name, fallback) {
  const value = process.env[name] ?? fallback;
  if (value === undefined || value === null || value === '') {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

const config = {
  env: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT || '3000', 10),

  jwt: {
    secret: required('SECRET_KEY'),
    expiresIn: process.env.JWT_EXPIRES_IN || '1h',
  },

  db: {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '3306', 10),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'Honkai_Star_Retail',
    connectionLimit: parseInt(process.env.DB_POOL_LIMIT || '10', 10),
  },

  bcryptRounds: parseInt(process.env.BCRYPT_ROUNDS || '10', 10),

  admin: {
    name: process.env.ADMIN_NAME || 'Admin',
    email: process.env.ADMIN_EMAIL || 'admin@honkai.com',
    password: process.env.ADMIN_PASSWORD || 'admin123',
    phone: process.env.ADMIN_PHONE || '08123456789',
  },

  demoUser: {
    name: process.env.DEMO_USER_NAME || 'Trailblazer',
    email: process.env.DEMO_USER_EMAIL || 'user@honkai.com',
    password: process.env.DEMO_USER_PASSWORD || 'user123',
  },
};

module.exports = config;
