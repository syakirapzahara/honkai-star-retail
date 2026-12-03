// Business rules for products. Validation lives here, not in the route.

const productRepo = require('../repositories/product.repository');
const ApiError = require('../utils/ApiError');

function validate(p) {
  if (!p.name || !p.name.trim()) throw ApiError.badRequest('Name is required');
  if (!p.category) throw ApiError.badRequest('Category is required');
  if (p.price == null || p.price < 0) throw ApiError.badRequest('Price must be >= 0');
  if (p.stock == null || p.stock < 0) throw ApiError.badRequest('Stock must be >= 0');
}

async function list({ event } = {}) {
  if (event) return productRepo.findByEvent(event);
  return productRepo.findMain();
}

async function listAll() {
  return productRepo.findAll();
}

async function getById(id) {
  const product = await productRepo.findById(id);
  if (!product) throw ApiError.notFound('Product not found');
  return product;
}

async function create(data) {
  validate(data);
  return productRepo.create(data);
}

async function update(id, data) {
  validate(data);
  const ok = await productRepo.update(id, data);
  if (!ok) throw ApiError.notFound('Product not found');
  return productRepo.findById(id);
}

async function remove(id) {
  const ok = await productRepo.remove(id);
  if (!ok) throw ApiError.notFound('Product not found');
}

module.exports = { list, listAll, getById, create, update, remove };
