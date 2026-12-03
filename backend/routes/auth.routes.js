// /auth  — authentication + profile.

const express = require('express');
const ctrl = require('../controllers/auth.controller');
const { authenticate } = require('../middleware/authenticate');

const router = express.Router();

router.post('/register', ctrl.register);
router.post('/login', ctrl.login);
router.post('/google', ctrl.google);
router.put('/profile', authenticate, ctrl.updateProfile);

module.exports = router;
