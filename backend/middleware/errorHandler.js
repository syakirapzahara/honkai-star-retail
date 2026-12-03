// Central error + 404 handling. Every thrown ApiError lands here and becomes
// a clean JSON response. Unknown errors become 500 and are logged.

const ApiError = require('../utils/ApiError');
const config = require('../config/env');

function notFound(req, res, next) {
  next(ApiError.notFound(`Route not found: ${req.method} ${req.originalUrl}`));
}

// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  const status = err.isApiError ? err.status : 500;
  if (status >= 500) console.error('[error]', err);

  res.status(status).json({
    message: err.message || 'Internal server error',
    ...(config.env === 'development' && status >= 500 ? { stack: err.stack } : {}),
  });
}

module.exports = { notFound, errorHandler };
