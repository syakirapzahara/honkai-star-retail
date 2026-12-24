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

async function register({ name, email, password, phone } = {}) {
  const cleanName = typeof name === 'string' ? name.trim() : '';
  const cleanEmail = typeof email === 'string' ? email.trim().toLowerCase() : '';
  if (!cleanName || !cleanEmail || !password) {
    throw ApiError.badRequest('Name, email and password are required');
  }
  const existing = await userRepo.findByEmail(cleanEmail);
  if (existing) throw ApiError.conflict('Email is already registered');

  const hash = await bcrypt.hash(password, config.bcryptRounds);
  const id = await userRepo.createLocal({
    name: cleanName,
    email: cleanEmail,
    password: hash,
    phone: typeof phone === 'string' ? phone.trim() : '',
  });
  return { id };
}

async function login({ email, password } = {}) {
  const cleanEmail = typeof email === 'string' ? email.trim().toLowerCase() : '';
  if (!cleanEmail || !password) {
    throw ApiError.badRequest('Email and password are required');
  }

  const user = await userRepo.findByEmail(cleanEmail);
  if (!user || !user.password) {
    throw ApiError.unauthorized('Invalid email or password');
  }

  const match = await bcrypt.compare(password, user.password);
  if (!match) throw ApiError.unauthorized('Invalid email or password');

  return { token: token.sign(user), user: publicUser(user) };
}

async function loginWithGoogle({ email, name } = {}) {
  const cleanEmail = typeof email === 'string' ? email.trim().toLowerCase() : '';
  if (!cleanEmail) throw ApiError.badRequest('Google email is required');
  let user = await userRepo.findByEmail(cleanEmail);
  if (!user) {
    const id = await userRepo.createGoogle({
      name: (typeof name === 'string' && name.trim()) || 'Trailblazer',
      email: cleanEmail,
    });
    user = await userRepo.findById(id);
    user.auth_type = 'google';
  }
  return { token: token.sign(user), user: publicUser(user) };
}

async function updateProfile(id, { name, email } = {}) {
  const cleanName = typeof name === 'string' ? name.trim() : '';
  const cleanEmail = typeof email === 'string' ? email.trim().toLowerCase() : '';
  if (!cleanName || !cleanEmail) {
    throw ApiError.badRequest('Name and email are required');
  }

  const existing = await userRepo.findByEmail(cleanEmail);
  if (existing && existing.id !== id) {
    throw ApiError.conflict('Email is already in use by another account');
  }

  const ok = await userRepo.updateProfile(id, { name: cleanName, email: cleanEmail });
  if (!ok) throw ApiError.notFound('User not found');
  return userRepo.findById(id);
}

module.exports = { register, login, loginWithGoogle, updateProfile };
