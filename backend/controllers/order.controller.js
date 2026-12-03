const service = require('../services/order.service');
const asyncHandler = require('../utils/asyncHandler');

const checkout = asyncHandler(async (req, res) => {
  const result = await service.checkout({
    userId: req.user.id,
    items: req.body.items,
    payment: req.body.payment,
  });
  res.status(201).json({ data: result });
});

const history = asyncHandler(async (req, res) => {
  const data = await service.history(req.user.id);
  res.json({ data });
});

module.exports = { checkout, history };
