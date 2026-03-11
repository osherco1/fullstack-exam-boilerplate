const { Server } = require('socket.io');

let io = null;

function initSocket(server) {
  io = new Server(server, { cors: { origin: '*' } });
  return io;
}

function getIO() {
  if (!io) throw new Error('Socket not initialized');
  return io;
}

module.exports = { initSocket, getIO };
