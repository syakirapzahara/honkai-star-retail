// Verifies the Bearer token and attaches req.user. Rejects cleanly via ApiError.

const token = require('../utils/token');
const ApiError = require('../utils/ApiError');

function authenticate(req, res, next) {
  const header = req.headers['authorization'];
  const raw = header && header.startsWith('Bearer ') ? header.slice(7).trim() : null;
  if (!raw) return next(ApiError.unauthorized('Access token required'));

  try {
    req.user = token.verify(raw);
    next();
  } catch (e) {
    next(ApiError.forbidden('Invalid or expired token'));
  }
}

module.exports = { authenticate };
