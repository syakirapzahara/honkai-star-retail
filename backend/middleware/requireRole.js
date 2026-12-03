// Gate a route to specific roles, e.g. requireRole('admin').
// Must run AFTER authenticate (needs req.user).

const ApiError = require('../utils/ApiError');

function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user) return next(ApiError.unauthorized());
    if (!roles.includes(req.user.role)) {
      return next(ApiError.forbidden('Admin access required'));
    }
    next();
  };
}

module.exports = { requireRole };
