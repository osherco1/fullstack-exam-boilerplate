const path = require('path');
const Player = require('../models/Player');
const { parsePlayersCSV } = require('../services/csvParserService');
const { fetchPlayerDetails } = require('../services/balldontlieService');
const { getIO } = require('../socket');

const CSV_PATH = path.join(__dirname, '..', 'players.csv');

/**
 * GET /player: Parse CSV, fetch from API, upsert DB, emit on changes, return CSV.
 */
async function processPlayersCSV(req, res, next) {
  try {
    const rows = await parsePlayersCSV(CSV_PATH);

    const results = [];
    for (const row of rows) {
      const apiData = await fetchPlayerDetails(row.id);
      const playerDoc = {
        id: row.id,
        firstName: row.firstName,
        lastName: apiData.lastName ?? 'Unknown',
        team: apiData.team ?? 'N/A',
        position: apiData.position ?? 'N/A',
        lastUpdated: new Date(),
      };

      const existing = await Player.findOne({ id: row.id }).lean();
      const isNew = !existing;
      const isChanged =
        isNew ||
        existing.firstName !== playerDoc.firstName ||
        existing.lastName !== playerDoc.lastName ||
        existing.team !== playerDoc.team ||
        existing.position !== playerDoc.position;

      await Player.findOneAndUpdate(
        { id: row.id },
        { $set: playerDoc },
        { upsert: true, new: true }
      );

      if (isChanged) {
        try {
          getIO().emit('player_updated', {
            message: 'Player updated',
            player: {
              id: playerDoc.id,
              firstName: playerDoc.firstName,
              lastName: playerDoc.lastName,
              team: playerDoc.team,
              position: playerDoc.position,
            },
          });
        } catch (err) {
          console.warn('[playerController] Socket emit failed:', err.message);
        }
      }

      results.push(playerDoc);
    }

    const escape = (v) => (String(v).includes(',') ? `"${String(v).replace(/"/g, '""')}"` : v);
    const csvLines = [
      'id,first name,last name,team,position',
      ...results.map((p) =>
        [p.id, p.firstName, p.lastName, p.team, p.position].map(escape).join(',')
      ),
    ];
    const csv = csvLines.join('\n');

    res.setHeader('Content-Type', 'text/csv');
    res.send(csv);
  } catch (err) {
    next(err);
  }
}

/**
 * GET /api/players: Return cached players as JSON.
 */
async function getCachedPlayers(req, res, next) {
  try {
    const players = await Player.find({}).sort({ id: 1 }).lean();
    const payload = players.map((p) => ({
      id: p.id,
      firstName: p.firstName,
      lastName: p.lastName,
      team: p.team,
      position: p.position,
    }));
    res.json(payload);
  } catch (err) {
    next(err);
  }
}

module.exports = { processPlayersCSV, getCachedPlayers };
