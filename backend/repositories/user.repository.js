// Data access for users. Only SQL for users lives here.

const { db } = require('../database/pool');

async function findByEmail(email) {
  const [rows] = await db.query(
    `SELECT * FROM users WHERE email = :email LIMIT 1`,
    { email }
  );
  return rows[0] || null;
}

async function findById(id) {
  const [rows] = await db.query(
    `SELECT id, name, email, phone, role, auth_type FROM users WHERE id = :id`,
    { id }
  );
  return rows[0] || null;
}

async function createLocal({ name, email, password, phone }) {
  const [res] = await db.query(
    `INSERT INTO users (name, email, password, phone, auth_type)
     VALUES (:name, :email, :password, :phone, 'local')`,
    { name, email, password, phone }
  );
  return res.insertId;
}

async function createGoogle({ name, email }) {
  const [res] = await db.query(
    `INSERT INTO users (name, email, password, phone, auth_type, role)
     VALUES (:name, :email, '', '', 'google', 'user')`,
    { name, email }
  );
  return res.insertId;
}

async function updateProfile(id, { name, email }) {
  const [res] = await db.query(
    `UPDATE users SET name = :name, email = :email WHERE id = :id`,
    { id, name, email }
  );
  return res.affectedRows > 0;
}

module.exports = {
  findByEmail, findById, createLocal, createGoogle, updateProfile,
};
