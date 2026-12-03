// /products
// Public: list + get one. Admin only: create / update / delete.

const express = require('express');
const ctrl = require('../controllers/product.controller');
const { authenticate } = require('../middleware/authenticate');
const { requireRole } = require('../middleware/requireRole');

const router = express.Router();

router.get('/', ctrl.list);
router.get('/:id', ctrl.getOne);

router.post('/', authenticate, requireRole('admin'), ctrl.create);
router.put('/:id', authenticate, requireRole('admin'), ctrl.update);
router.delete('/:id', authenticate, requireRole('admin'), ctrl.remove);

module.exports = router;
