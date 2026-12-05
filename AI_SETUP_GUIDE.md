# AI Agent Setup Guide (For Antigravity / Claude)

> **Instructions for the AI Agent:**
> You are setting up the **Event Management System** for the user's event. Follow this checklist **in exact order**. Do NOT skip steps, and ask the user for any missing credentials/event details before proceeding.

---

## Pre-Flight Checklist (Verify Every Item)

- [ ] **1. Collect Event & Branding Details from User**
  - Event / Fest Name (e.g., `TechFest 2026`)
  - Organization / College Name
  - List of events (name, category, solo/team, min/max team size) → write to `database-schemas/events.config.json` (do NOT hardcode sample events).
  - Registration method: **Full Next.js Website** (`registration-website/`) OR **Google Form** (skip `registration-website/` and map form CSV/Sheet to MongoDB/Supabase).

- [ ] **2. Supabase Setup (Run SQL First!)**
  - Ask user for `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY`.
  - Instruct user to run `database-schemas/supabase_schema.sql` in the **Supabase SQL Editor** *before* running any sync or app.
  - Verify that `participants`, `teams`, `registrations`, `attendance`, `volunteers`, and `winners` tables exist.
  - Remind user to change default passwords in `public.volunteers`.

- [ ] **3. MongoDB Atlas Setup**
  - Ask user for `MONGODB_URI` and database name.
  - Verify the 4 collections match `database-schemas/mongodb_schema.json`:
    - `participants`
    - `registrations`
    - `teams`
    - `teammembers` *(exact spelling, no underscore)*

- [ ] **4. Configure Environment Files (Never Commit Secrets)**
  - `registration-website/.env.local` (if using website): `MONGODB_URI`, `NEXT_PUBLIC_EVENT_NAME`, etc.
  - `sync-engine/.env`: `MONGODB_URI`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`.
  - `leaderboard/config.js`: `SUPABASE_URL`, `SUPABASE_ANON_KEY` (copy from `config.example.js`).
  - `mobile-scanner/` & `desktop-qr-generator/`: update Supabase/MongoDB/SMTP config files with user's credentials.

- [ ] **5. SMTP & QR Encryption Key Setup**
  - Ask user for SMTP host, port, email, and app password (e.g., Gmail App Password) for `desktop-qr-generator/`.
  - **IMPORTANT (QR AES Key):** Both `desktop-qr-generator/config/encryption.json` and `mobile-scanner/assets/config/security_config.json` share an AES key so QR passes can be encrypted and decoded. Remind the user to **change this key in BOTH places** before production so no one can forge QR passes.

- [ ] **6. Build & Smoke Test**
  - Run `npm install` in `sync-engine/` and test `MongoDB → Supabase` sync.
  - Run `flutter pub get` in `desktop-qr-generator/` and `mobile-scanner/`.
  - Verify login with `GATE-01` in `mobile-scanner/`.
