require('dotenv').config();
const http = require('http');
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const { initSocket, getIO } = require('./socket');
const playerRoutes = require('./routes/playerRoutes');
const { startSyncJob } = require('./cron/syncJob');

const app = express();
const server = http.createServer(app);

// Socket.io
initSocket(server);

// Middleware
app.use(express.json());
app.use(cors());

// MongoDB connection
const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/app';

async function connectMongo() {
  try {
    await mongoose.connect(MONGO_URI);
    console.log('MongoDB connected');
  } catch (err) {
    console.error('MongoDB connection error:', err.message);
    process.exit(1);
  }
}

connectMongo();

// Routes
app.use('/', playerRoutes);

// Global Error Handling Middleware (must be last)
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

// Cron
startSyncJob();

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = { app, server, getIO };
