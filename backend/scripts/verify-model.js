/**
 * Verifies the Player Mongoose model compiles without errors.
 * Run from backend/: node scripts/verify-model.js
 */
const mongoose = require('mongoose');
const Player = require('../models/Player');

console.log('Player model loaded successfully.');
console.log('Schema keys:', Object.keys(Player.schema.paths));
console.log('Unique indexes:', Player.schema.indexes());
process.exit(0);
