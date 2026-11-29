require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { pool, initDb } = require('./db');
const ticketsRouter = require('./routes/tickets');

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/tickets', ticketsRouter);

// Real health check: verifies the database connection, not just that the
// process is alive. Wire this into your load balancer/health probe and
// into your monitoring alert.
app.get('/api/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', db: 'connected' });
  } catch (err) {
    console.error('Health check failed:', err.message);
    res.status(503).json({ status: 'error', db: 'disconnected' });
  }
});

const PORT = process.env.PORT || 3000;

initDb()
  .then(() => {
    app.listen(PORT, () => {
      console.log(`PayNaija Support Desk API listening on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error('Failed to initialize database:', err);
    process.exit(1);
  });

module.exports = app;
