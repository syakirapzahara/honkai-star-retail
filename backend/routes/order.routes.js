// /orders  — all routes require a logged-in user.

const express = require('express');
const ctrl = require('../controllers/order.controller');
const { authenticate } = require('../middleware/authenticate');

const router = express.Router();

router.post('/checkout', authenticate, ctrl.checkout);
router.get('/', authenticate, ctrl.history);

module.exports = router;
