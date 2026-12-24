// Data access for products. ONLY this layer touches SQL for products.
// Returns rows as plain objects; no HTTP concerns here.

const { db } = require('../database/pool');

const SELECT = `
  SELECT id, name, type, label, description, stock, price,
         emoji, image_path AS imagePath, rarity, category, event_tag AS eventTag
  FROM products
`;

async function findAll() {
  const [rows] = await db.query(`${SELECT} ORDER BY id`);
  return rows;
}

async function findMain() {
  const [rows] = await db.query(
    `${SELECT} WHERE event_tag IS NULL ORDER BY id`
  );
  return rows;
}

async function findByEvent(eventTag) {
  const [rows] = await db.query(
    `${SELECT} WHERE event_tag = :tag ORDER BY id`,
    { tag: eventTag }
  );
  return rows;
}

async function findById(id) {
  const [rows] = await db.query(`${SELECT} WHERE id = :id`, { id });
  return rows[0] || null;
}

async function create(p) {
  const [res] = await db.query(
    `INSERT INTO products
       (name, type, label, description, stock, price, emoji, image_path, rarity, category, event_tag)
     VALUES (:name, :type, :label, :description, :stock, :price, :emoji, :imagePath, :rarity, :category, :eventTag)`,
    {
      name: p.name.trim(),
      type: p.type || 'resource',
      label: p.label || '',
      description: p.description || '',
      stock: Number(p.stock),
      price: Number(p.price),
      emoji: p.emoji || '',
      imagePath: p.imagePath || null,
      rarity: p.rarity || '3-star',
      category: p.category,
      eventTag: p.eventTag || null,
    }
  );
  return findById(res.insertId);
}

async function update(id, p) {
  const [res] = await db.query(
    `UPDATE products SET
       name = :name, type = :type, label = :label, description = :description,
       stock = :stock, price = :price, emoji = :emoji, image_path = :imagePath,
       rarity = :rarity, category = :category, event_tag = :eventTag
     WHERE id = :id`,
    {
      id,
      name: p.name.trim(),
      type: p.type || 'resource',
      label: p.label || '',
      description: p.description || '',
      stock: Number(p.stock),
      price: Number(p.price),
      emoji: p.emoji || '',
      imagePath: p.imagePath || null,
      rarity: p.rarity || '3-star',
      category: p.category,
      eventTag: p.eventTag || null,
    }
  );
  return res.affectedRows > 0;
}

async function remove(id) {
  const [res] = await db.query(`DELETE FROM products WHERE id = :id`, { id });
  return res.affectedRows > 0;
}

// Decrement stock atomically; never below 0. Returns false if not enough stock.
async function reduceStock(id, quantity, conn = db) {
  const [res] = await conn.query(
    `UPDATE products SET stock = stock - :q
     WHERE id = :id AND stock >= :q`,
    { id, q: quantity }
  );
  return res.affectedRows > 0;
}

module.exports = {
  findAll, findMain, findByEvent, findById,
  create, update, remove, reduceStock,
};
