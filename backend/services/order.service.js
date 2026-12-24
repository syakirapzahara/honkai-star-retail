// Checkout logic. Runs inside a DB TRANSACTION so stock + order rows either
// all commit together or all roll back — no half-finished orders.

const crypto = require('crypto');
const { pool } = require('../database/pool');
const productRepo = require('../repositories/product.repository');
const orderRepo = require('../repositories/order.repository');
const ApiError = require('../utils/ApiError');

const ALLOWED_PAYMENTS = new Set(['qris', 'va']);

function makeCode() {
  const ts = Date.now().toString(36).toUpperCase().slice(-4);
  const rand = crypto.randomBytes(2).toString('hex').toUpperCase();
  return `HSR-${ts}-${rand}`;
}

// items: [{ productId, quantity }], payment: 'qris' | 'va'
async function checkout({ userId, items, payment = 'qris' }) {
  if (!Array.isArray(items) || items.length === 0) {
    throw ApiError.badRequest('Cart is empty');
  }
  if (!ALLOWED_PAYMENTS.has(payment)) {
    throw ApiError.badRequest('Unsupported payment method');
  }

  const conn = await pool.promise().getConnection();
  try {
    await conn.beginTransaction();

    let total = 0;
    const lines = [];

    for (const line of items) {
      const [rows] = await conn.query(
        `SELECT id, name, price, stock FROM products WHERE id = :id FOR UPDATE`,
        { id: line.productId }
      );
      const product = rows[0];
      if (!product) throw ApiError.badRequest(`Product ${line.productId} not found`);

      const qty = parseInt(line.quantity, 10) || 0;
      if (qty < 1) throw ApiError.badRequest('Quantity must be >= 1');
      if (product.stock < qty) {
        throw ApiError.conflict(`Not enough stock for ${product.name}`);
      }

      const ok = await productRepo.reduceStock(product.id, qty, conn);
      if (!ok) throw ApiError.conflict(`Not enough stock for ${product.name}`);

      total += product.price * qty;
      lines.push({ productId: product.id, name: product.name, unitPrice: product.price, quantity: qty });
    }

    const orderCode = makeCode();
    const orderId = await orderRepo.createOrder(conn, {
      orderCode, userId, totalPrice: total, payment, status: 'paid',
    });

    for (const l of lines) {
      await orderRepo.addOrderItem(conn, { orderId, ...l });
    }

    await conn.commit();
    return { orderId, orderCode, totalPrice: total, payment, status: 'paid', items: lines };
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
}

async function history(userId) {
  return orderRepo.findByUser(userId);
}

module.exports = { checkout, history };
