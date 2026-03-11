const express = require('express');
const { processPlayersCSV, getCachedPlayers } = require('../controllers/playerController');

const router = express.Router();

router.get('/player', processPlayersCSV);
router.get('/api/players', getCachedPlayers);

module.exports = router;
