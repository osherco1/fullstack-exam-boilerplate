const mongoose = require('mongoose');

const playerSchema = new mongoose.Schema({
  id: { type: Number, required: true, unique: true },
  firstName: { type: String, required: true },
  lastName: { type: String, required: true },
  team: { type: String },
  position: { type: String },
  lastUpdated: { type: Date, default: Date.now },
});

module.exports = mongoose.model('Player', playerSchema, 'players');
