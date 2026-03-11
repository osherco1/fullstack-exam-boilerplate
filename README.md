# Compie Backend Exam - Full Stack Solution

## Architecture Overview
This solution implements a robust Full-Stack architecture:
- **Backend:** Node.js, Express, MongoDB (Mongoose), Socket.io, Node-Cron.
- **Frontend:** Flutter Web with GetX state management.
- **Resilience:** The Balldontlie API integration includes fallback mechanisms to prevent crashes during rate-limits or missing API keys.

## Prerequisites & Installation
Ensure you have Node.js and Flutter installed on your machine.

### Backend Setup
1. Navigate to the `backend` directory.
2. Run `npm install` to install 3rd party libraries (express, mongoose, socket.io, node-cron, csv-parser).
3. Ensure MongoDB is running locally (or provide a connection string).
4. Run `npm start` or `node server.js` to start the server on port 3000.

### Frontend Setup
1. Navigate to the `frontend` directory.
2. Run `flutter pub get` to install dependencies (get, socket_io_client, http).
3. Run `flutter run -d chrome` to launch the web client.

## Features Implemented
- **CSV Parser & API Enrichment:** `GET /player` parses the CSV and fetches missing data.
- **Persistent Caching:** Data is upserted to MongoDB based on player ID.
- **Cron Job:** Runs every 15 minutes to sync data and emit socket events if changes occur.
- **WebSockets:** Real-time UI updates when player data is modified.