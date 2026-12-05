# Simple Synchronizer

A lightweight, one-way synchronizer that pulls participant data from MongoDB and upserts it into Supabase `participants` table.

## Features
- **One-Way Sync**: MongoDB $\rightarrow$ Supabase only.
- **Standalone**: Easily deployable on any host (like Render, Vercel, Railway, etc.).
- **Scheduled**: Runs periodically via `node-cron`.

## Setup

1. `npm install`
2. Create `.env` based on `.env.example`:
   ```bash
   cp .env.example .env
   ```
3. Fill in `MONGO_URI`, `SUPABASE_URL`, and `SUPABASE_SERVICE_ROLE_KEY`.

## Usage

**Start the scheduled sync daemon:**
```bash
npm start
```

**Run a one-off sync manually:**
```bash
node index.js --run-once
```
