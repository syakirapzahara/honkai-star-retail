// Thin HTTP layer: parse request, call the service, shape the response.

const service = require('../services/product.service');
const asyncHandler = require('../utils/asyncHandler');

const list = asyncHandler(async (req, res) => {
  const { event, all } = req.query;
  const data = all === 'true'
    ? await service.listAll()
    : await service.list({ event });
  res.json({ data });
});

const getOne = asyncHandler(async (req, res) => {
  const product = await service.getById(req.params.id);
  res.json({ data: product });
});

const create = asyncHandler(async (req, res) => {
  const product = await service.create(req.body);
  res.status(201).json({ data: product });
});

const update = asyncHandler(async (req, res) => {
  const product = await service.update(req.params.id, req.body);
  res.json({ data: product });
});

const remove = asyncHandler(async (req, res) => {
  await service.remove(req.params.id);
  res.json({ message: 'Product deleted' });
});

module.exports = { list, getOne, create, update, remove };
