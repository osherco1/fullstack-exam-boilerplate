# System Architecture & Contract

## 1. Domain Model (MongoDB / Mongoose)
**Collection**: `players`
**Purpose**: Persistent cache for player data based on external API.
* `id` (Number, Unique, Index) - The Balldontlie player ID.
* `firstName` (String)
* `lastName` (String)
* `team` (String) - Derived from API.
* `position` (String) - Derived from API.
* `lastUpdated` (Date) - Used to track when the cache was last refreshed.

## 2. REST API Contract
### `GET /player`
* **Description**: Parses local `players.csv`, fetches missing data from Balldontlie API, updates DB cache, and returns a compiled CSV.
* **Response**: `Content-Type: text/csv`
* **Payload Shape (CSV Columns)**: `id,first name,last name,team,position`

### `GET /api/players` (Added for UI support)
* **Description**: Returns the currently cached players from MongoDB.
* **Response**: `Content-Type: application/json`
* **Payload**: `[{ id: 14, firstName: "Ike", lastName: "Anigbogu", team: "Pacers", position: "C" }, ...]`

## 3. WebSocket Contract (Socket.io)
* **Event**: `player_updated`
* **Direction**: Server -> Client
* **Trigger**: Emitted during the `GET /player` call or the 15-minute cron job IF a player's data in MongoDB actually changes.
* **Payload**: `{ message: "Player updated", player: { id, firstName, lastName, team, position } }`

## 4. Background Job (Node-Cron)
* **Schedule**: `*/15 * * * *` (Every 15 minutes)
* **Logic**: Fetch all `id`s from the `players` collection -> Query Balldontlie API -> Compare with DB -> If different, update DB and emit `player_updated` via WebSockets.

## 5. Frontend UI Structure (Flutter + GetX)
* **State Management**: `PlayerController` (GetxController) holding `RxList<Player> players`.
* **Services**: 
    * `ApiService`: Handles `GET /api/players` and triggers `GET /player` (download).
    * `WebSocketService`: Connects to backend, listens to `player_updated`, updates `PlayerController`.
* **Screen**: A single `DashboardScreen` containing:
    * A FAB/Button to "Sync & Download CSV".
    * A `ListView.builder` displaying cached players.
    * A `GetSnackbar` trigger when WebSocket receives an update.