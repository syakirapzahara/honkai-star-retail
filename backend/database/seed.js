// Seed the products table from seed_items.json.
// Idempotent: uses INSERT ... ON DUPLICATE KEY UPDATE so re-running refreshes
// rows instead of erroring. Run after initSchema().
//
// Usage: node database/seed.js   (also called from bin/www on first boot)

const fs = require('fs');
const path = require('path');
const { db } = require('./pool');
const { initSchema } = require('./schema');

async function seedProducts() {
  const file = path.resolve(__dirname, 'seed_items.json');
  const items = JSON.parse(fs.readFileSync(file, 'utf8'));

  const sql = `
    INSERT INTO products
      (id, name, type, label, description, stock, price, emoji, image_path, rarity, category, event_tag)
    VALUES ?
    ON DUPLICATE KEY UPDATE
      name = VALUES(name),
      type = VALUES(type),
      label = VALUES(label),
      description = VALUES(description),
      price = VALUES(price),
      emoji = VALUES(emoji),
      image_path = VALUES(image_path),
      rarity = VALUES(rarity),
      category = VALUES(category),
      event_tag = VALUES(event_tag)
  `;

  const rows = items.map((i) => [
    i.id, i.name, i.type, i.label, i.description, i.stock, i.price,
    i.emoji, i.image_path, i.rarity, i.category, i.event_tag,
  ]);

  // mysql2 needs the raw (non-promise) query for bulk VALUES ? syntax.
  const { pool } = require('./pool');
  await new Promise((resolve, reject) => {
    pool.query(sql, [rows], (err) => (err ? reject(err) : resolve()));
  });

  console.log(`[seed] upserted ${rows.length} products`);
}

// Allow `node database/seed.js` to run schema + seed standalone.
if (require.main === module) {
  (async () => {
    try {
      await initSchema();
      await seedProducts();
      process.exit(0);
    } catch (e) {
      console.error('[seed] failed:', e.message);
      process.exit(1);
    }
  })();
}

module.exports = { seedProducts };
