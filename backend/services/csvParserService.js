const fs = require('fs');
const path = require('path');
const readline = require('readline');

/**
 * Reads a local players.csv and extracts id and first name fields.
 * Returns an array of objects: [{ id, firstName }, ...]
 * @param {string} filePath - Path to the CSV file (default: players.csv in backend root)
 */
async function parsePlayersCSV(filePath = path.join(__dirname, '..', 'players.csv')) {
  const fileStream = fs.createReadStream(filePath, { encoding: 'utf8' });
  const rl = readline.createInterface({ input: fileStream, crlfDelay: Infinity });

  const rows = [];
  let headerIndex = { id: -1, firstName: -1 };

  for await (const line of rl) {
    const cols = line.split(',').map((c) => c.trim());

    if (headerIndex.id === -1) {
      const idx = cols.findIndex((c) => c.toLowerCase() === 'id');
      const fnIdx = cols.findIndex((c) => c.toLowerCase() === 'first name' || c.toLowerCase() === 'firstname');
      headerIndex.id = idx >= 0 ? idx : 0;
      headerIndex.firstName = fnIdx >= 0 ? fnIdx : 1;
      continue;
    }

    const id = parseInt(cols[headerIndex.id], 10);
    const firstName = cols[headerIndex.firstName] || '';

    if (!isNaN(id)) {
      rows.push({ id, firstName });
    }
  }

  return rows;
}

module.exports = { parsePlayersCSV };
