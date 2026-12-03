const service = require('../services/auth.service');
const asyncHandler = require('../utils/asyncHandler');

const register = asyncHandler(async (req, res) => {
  const result = await service.register(req.body);
  res.status(201).json(result);
});

const login = asyncHandler(async (req, res) => {
  const result = await service.login(req.body);
  res.json(result);
});

const google = asyncHandler(async (req, res) => {
  const result = await service.loginWithGoogle(req.body);
  res.json(result);
});

// Uses the id from the verified token, not the body — a user can only
// update their own profile.
const updateProfile = asyncHandler(async (req, res) => {
  const user = await service.updateProfile(req.user.id, req.body);
  res.json({ user });
});

module.exports = { register, login, google, updateProfile };
