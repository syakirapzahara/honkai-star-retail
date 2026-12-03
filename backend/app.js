// Express app wiring. No view engine — this is a JSON API only.

const express = require('express');
const cors = require('cors');
const logger = require('morgan');
const config = require('./config/env');

const apiRouter = require('./routes');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const app = express();

app.use(cors()); // Flutter app runs on a different origin.
app.use(logger(config.env === 'development' ? 'dev' : 'combined'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

// All endpoints live under /api so the base path is explicit and versionable.
app.use('/api', apiRouter);

app.use(notFound);
app.use(errorHandler);

module.exports = app;
