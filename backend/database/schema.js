// Schema bootstrap. Creates the database and tables if they do not exist.
// Run once on server start (idempotent — safe to run every boot).
//
// Tables:
//   users      - accounts (local + google), with role for admin/user.
//   products   - the catalogue (was only in the Flutter app before).
//   orders     - one checkout = one order row.
//   order_items- line items for each order (snapshot of price at purchase).

const mysql = require('mysql2/promise');
const bcrypt = require('bcrypt');
const config = require('../config/env');

async function initSchema() {
  // Connect WITHOUT a database unless DB_SKIP_CREATE=true (for managed cloud DBs).
  const root = await mysql.createConnection({
    host: config.db.host,
    port: config.db.port,
    user: config.db.user,
    password: config.db.password,
    database: config.db.skipCreateDatabase ? config.db.database : undefined,
    ssl: config.db.ssl,
    multipleStatements: false,
  });

  try {
    if (!config.db.skipCreateDatabase) {
      await root.query(
        `CREATE DATABASE IF NOT EXISTS \`${config.db.database}\``
      );
      await root.query(`USE \`${config.db.database}\``);
    }

    await root.query(`
      CREATE TABLE IF NOT EXISTS users (
        id         INT AUTO_INCREMENT PRIMARY KEY,
        name       VARCHAR(255) NOT NULL,
        email      VARCHAR(255) NOT NULL UNIQUE,
        password   VARCHAR(255) NULL,
        phone      VARCHAR(15)  NULL,
        role       VARCHAR(50)  NOT NULL DEFAULT 'user',
        auth_type  ENUM('local','google') NOT NULL DEFAULT 'local',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    await root.query(`
      CREATE TABLE IF NOT EXISTS products (
        id          INT AUTO_INCREMENT PRIMARY KEY,
        name        VARCHAR(255) NOT NULL,
        type        VARCHAR(50)  NOT NULL,
        label       VARCHAR(20)  NOT NULL DEFAULT '',
        description TEXT         NOT NULL,
        stock       INT          NOT NULL DEFAULT 0,
        price       INT          NOT NULL DEFAULT 0,
        emoji       VARCHAR(16)  NOT NULL DEFAULT '',
        image_path  VARCHAR(255) NULL,
        rarity      VARCHAR(20)  NOT NULL DEFAULT '3-star',
        category    VARCHAR(50)  NOT NULL,
        event_tag   VARCHAR(50)  NULL,
        created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_category (category),
        INDEX idx_event_tag (event_tag)
      )
    `);

    await root.query(`
      CREATE TABLE IF NOT EXISTS orders (
        id          INT AUTO_INCREMENT PRIMARY KEY,
        order_code  VARCHAR(32)  NOT NULL UNIQUE,
        user_id     INT          NULL,
        total_price INT          NOT NULL DEFAULT 0,
        payment     VARCHAR(20)  NOT NULL DEFAULT 'qris',
        status      VARCHAR(20)  NOT NULL DEFAULT 'paid',
        created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
          REFERENCES users(id) ON DELETE SET NULL,
        INDEX idx_user (user_id)
      )
    `);

    await root.query(`
      CREATE TABLE IF NOT EXISTS order_items (
        id         INT AUTO_INCREMENT PRIMARY KEY,
        order_id   INT NOT NULL,
        product_id INT NULL,
        name       VARCHAR(255) NOT NULL,
        unit_price INT NOT NULL,
        quantity   INT NOT NULL,
        CONSTRAINT fk_items_order FOREIGN KEY (order_id)
          REFERENCES orders(id) ON DELETE CASCADE,
        CONSTRAINT fk_items_product FOREIGN KEY (product_id)
          REFERENCES products(id) ON DELETE SET NULL
      )
    `);

    // Seed the default admin account once.
    const [admins] = await root.query(
      'SELECT id FROM users WHERE email = ? LIMIT 1',
      [config.admin.email]
    );
    if (admins.length === 0) {
      const hash = await bcrypt.hash(config.admin.password, config.bcryptRounds);
      await root.query(
        `INSERT INTO users (name, email, password, phone, role, auth_type)
         VALUES (?, ?, ?, ?, 'admin', 'local')`,
        [config.admin.name, config.admin.email, hash, config.admin.phone]
      );
      console.log('[schema] default admin created:', config.admin.email);
    }

    // Seed the demo user account once (shown on the login screen for reviewers).
    const { name: demoName, email: demoEmail, password: demoPassword } = config.demoUser;
    const [demoRows] = await root.query(
      'SELECT id FROM users WHERE email = ? LIMIT 1',
      [demoEmail]
    );
    if (demoRows.length === 0) {
      const hash = await bcrypt.hash(demoPassword, config.bcryptRounds);
      await root.query(
        `INSERT INTO users (name, email, password, phone, role, auth_type)
         VALUES (?, ?, ?, ?, 'user', 'local')`,
        [demoName, demoEmail, hash, '']
      );
      console.log('[schema] demo user created:', demoEmail);
    }

    console.log('[schema] ready');
  } finally {
    await root.end();
  }
}

module.exports = { initSchema };
