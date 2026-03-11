/**
 * Fetches player details from the Balldontlie API.
 * Uses https://api.balldontlie.io/nba/v1/players/{id} (current API).
 * Optional: Set BALLDONTLIE_API_KEY in .env for authenticated requests.
 * On any failure (401, 429, network error, etc.), returns a fallback mock to avoid crashing CSV processing.
 */
async function fetchPlayerDetails(id) {
  const fallback = { lastName: 'Unknown', team: 'N/A', position: 'N/A' };

  try {
    const url = `https://api.balldontlie.io/nba/v1/players/${id}`;
    const headers = { 'Content-Type': 'application/json' };

    if (process.env.BALLDONTLIE_API_KEY) {
      headers['Authorization'] = process.env.BALLDONTLIE_API_KEY;
    }

    const response = await fetch(url, { headers });

    if (!response.ok) {
      console.warn(
        `[balldontlieService] API error for player ${id}: ${response.status} ${response.statusText}. Using fallback.`
      );
      return fallback;
    }

    const json = await response.json();
    const data = json?.data ?? json;
    if (!data) return fallback;
    return {
      lastName: data.last_name ?? fallback.lastName,
      team: data.team?.name ?? data.team ?? fallback.team,
      position: data.position ?? fallback.position,
    };
  } catch (err) {
    console.warn(`[balldontlieService] Fetch failed for player ${id}:`, err.message, '- Using fallback.');
    return fallback;
  }
}

module.exports = { fetchPlayerDetails };
