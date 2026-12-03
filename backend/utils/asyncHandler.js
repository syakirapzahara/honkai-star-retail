// Wraps an async route handler so any thrown error (or rejected promise)
// is forwarded to Express's error middleware instead of crashing the process.
// This is what lets controllers use async/await with no try/catch everywhere.

module.exports = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);
