// Data access for orders + order_items.

const { db } = require('../database/pool');

async function createOrder(conn, { orderCode, userId, totalPrice, payment, status }) {
  const [res] = await conn.query(
    `INSERT INTO orders (order_code, user_id, total_price, payment, status)
     VALUES (:orderCode, :userId, :totalPrice, :payment, :status)`,
    { orderCode, userId: userId || null, totalPrice, payment, status }
  );
  return res.insertId;
}

async function addOrderItem(conn, { orderId, productId, name, unitPrice, quantity }) {
  await conn.query(
    `INSERT INTO order_items (order_id, product_id, name, unit_price, quantity)
     VALUES (:orderId, :productId, :name, :unitPrice, :quantity)`,
    { orderId, productId: productId || null, name, unitPrice, quantity }
  );
}

async function findByUser(userId) {
  const [rows] = await db.query(
    `SELECT id, order_code AS orderCode, total_price AS totalPrice,
            payment, status, created_at AS createdAt
     FROM orders WHERE user_id = :userId ORDER BY id DESC`,
    { userId }
  );
  return rows;
}

module.exports = { createOrder, addOrderItem, findByUser };
