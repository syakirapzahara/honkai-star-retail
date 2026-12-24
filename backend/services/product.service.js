// Business rules for products. Validation lives here, not in the route.

const productRepo = require('../repositories/product.repository');
const ApiError = require('../utils/ApiError');

function parseId(raw) {
  const id = Number(raw);
  if (!Number.isInteger(id) || id <= 0) {
    throw ApiError.badRequest('Invalid product id');
  }
  return id;
}

function validate(p) {
  if (!p || typeof p !== 'object') throw ApiError.badRequest('Invalid product payload');
  if (!p.name || !String(p.name).trim()) throw ApiError.badRequest('Name is required');
  if (!p.category || !String(p.category).trim()) throw ApiError.badRequest('Category is required');
  if (p.price == null || !Number.isFinite(Number(p.price)) || Number(p.price) < 0) {
    throw ApiError.badRequest('Price must be >= 0');
  }
  if (p.stock == null || !Number.isInteger(Number(p.stock)) || Number(p.stock) < 0) {
    throw ApiError.badRequest('Stock must be >= 0');
  }
}

async function list({ event } = {}) {
  if (event) return productRepo.findByEvent(event);
  return productRepo.findMain();
}

async function listAll() {
  return productRepo.findAll();
}

async function getById(id) {
  const product = await productRepo.findById(parseId(id));
  if (!product) throw ApiError.notFound('Product not found');
  return product;
}

async function create(data) {
  validate(data);
  return productRepo.create(data);
}

async function update(id, data) {
  const productId = parseId(id);
  validate(data);
  const ok = await productRepo.update(productId, data);
  if (!ok) throw ApiError.notFound('Product not found');
  return productRepo.findById(productId);
}

async function remove(id) {
  const ok = await productRepo.remove(parseId(id));
  if (!ok) throw ApiError.notFound('Product not found');
}

module.exports = { list, listAll, getById, create, update, remove };
