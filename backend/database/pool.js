// A single shared connection POOL (not one raw connection).
// A pool reuses connections across requests and survives dropped sockets,
// which is the standard way production Node services talk to MySQL.
//
// We export the promise-based API so every query can use async/await
// instead of nested callbacks.

const mysql = require('mysql2');
const config = require('../config/env');

// Pool is created WITHOUT a database selected first, so the very first boot
// can create the schema if it does not exist yet (see schema.js).
const pool = mysql.createPool({
  host: config.db.host,
  port: config.db.port,
  user: config.db.user,
  password: config.db.password,
  database: config.db.database,
  ssl: config.db.ssl,
  waitForConnections: true,
  connectionLimit: config.db.connectionLimit,
  queueLimit: 0,
  namedPlaceholders: true,
});

// Promise wrapper: lets us write `await db.query(sql, params)` everywhere.
const db = pool.promise();

module.exports = { pool, db };
