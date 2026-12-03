// Business rules for auth. No req/res here — pure logic, easy to test.

const bcrypt = require('bcrypt');
const config = require('../config/env');
const userRepo = require('../repositories/user.repository');
const token = require('../utils/token');
const ApiError = require('../utils/ApiError');

function publicUser(u) {
  return {
    id: u.id, name: u.name, email: u.email,
    phone: u.phone || '', role: u.role, auth_type: u.auth_type,
  };
}

async function register({ name, email, password, phone }) {
  if (!name || !email || !password) {
    throw ApiError.badRequest('Name, email and password are required');
  }
  const existing = await userRepo.findByEmail(email);
  if (existing) throw ApiError.conflict('Email is already registered');

  const hash = await bcrypt.hash(password, config.bcryptRounds);
  const id = await userRepo.createLocal({ name, email, password: hash, phone });
  return { id };
}

async function login({ email, password }) {
  const user = await userRepo.findByEmail(email);
  if (!user) throw ApiError.unauthorized('Invalid email or password');

  const match = await bcrypt.compare(password, user.password || '');
  if (!match) throw ApiError.unauthorized('Invalid email or password');

  return { token: token.sign(user), user: publicUser(user) };
}

async function loginWithGoogle({ email, name }) {
  if (!email) throw ApiError.badRequest('Google email is required');
  let user = await userRepo.findByEmail(email);
  if (!user) {
    const id = await userRepo.createGoogle({ name: name || 'Trailblazer', email });
    user = await userRepo.findById(id);
    user.auth_type = 'google';
  }
  return { token: token.sign(user), user: publicUser(user) };
}

async function updateProfile(id, { name, email }) {
  if (!name || !email) throw ApiError.badRequest('Name and email are required');
  const ok = await userRepo.updateProfile(id, { name, email });
  if (!ok) throw ApiError.notFound('User not found');
  return userRepo.findById(id);
}

module.exports = { register, login, loginWithGoogle, updateProfile };
