const cron = require('node-cron');
const Player = require('../models/Player');
const { fetchPlayerDetails } = require('../services/balldontlieService');
const { getIO } = require('../socket');

async function runSync() {
  try {
    const players = await Player.find({}).lean();
    if (players.length === 0) return;

    for (const p of players) {
      const apiData = await fetchPlayerDetails(p.id);
      const updated = {
        firstName: p.firstName,
        lastName: apiData.lastName ?? 'Unknown',
        team: apiData.team ?? 'N/A',
        position: apiData.position ?? 'N/A',
        lastUpdated: new Date(),
      };

      const isChanged =
        p.firstName !== updated.firstName ||
        p.lastName !== updated.lastName ||
        p.team !== updated.team ||
        p.position !== updated.position;

      if (isChanged) {
        await Player.findOneAndUpdate({ id: p.id }, { $set: updated });
        try {
          getIO().emit('player_updated', {
            message: 'Player updated',
            player: {
              id: p.id,
              firstName: updated.firstName,
              lastName: updated.lastName,
              team: updated.team,
              position: updated.position,
            },
          });
        } catch (err) {
          console.warn('[syncJob] Socket emit failed:', err.message);
        }
      }
    }
  } catch (err) {
    console.error('[syncJob] Error:', err.message);
  }
}

function startSyncJob() {
  cron.schedule('*/15 * * * *', runSync);
  console.log('Cron sync job scheduled (every 15 minutes)');
}

module.exports = { startSyncJob, runSync };
