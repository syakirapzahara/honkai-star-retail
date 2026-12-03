// JWT helpers in one place so signing options never drift between routes.

const jwt = require('jsonwebtoken');
const config = require('../config/env');

function sign(user) {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role },
    config.jwt.secret,
    { expiresIn: config.jwt.expiresIn }
  );
}

function verify(token) {
  return jwt.verify(token, config.jwt.secret);
}

module.exports = { sign, verify };
