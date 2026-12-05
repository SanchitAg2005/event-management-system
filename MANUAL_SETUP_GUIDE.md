# Manual Setup Guide

Follow these steps in order to avoid common database and build errors.

---

## Step 1: Supabase Setup (Do This First)
1. Create a free project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** → paste the entire contents of `database-schemas/supabase_schema.sql` → click **Run**.
   - *Why first?* Running the sync engine or mobile app before creating these tables will throw `relation does not exist` errors.
3. Update the sample passwords in the `volunteers` table (`GATE-01`, `GATE-02`, `ADMIN-01`).
4. Copy your **Project URL**, **anon key**, and **service_role key** from **Project Settings → API**.

---

## Step 2: MongoDB Atlas Setup
1. Create a free cluster at [mongodb.com](https://www.mongodb.com).
2. Create a database (e.g., `event_db`) with these **exact** 4 collection names:
   - `participants`
   - `registrations`
   - `teams`
   - `teammembers` *(no underscore!)*
3. See `database-schemas/mongodb_schema.json` for the exact field names.

---

## Step 3: Choose Your Registration Method
### Option A: Full Next.js Registration Website (`registration-website/`)
1. Copy `database-schemas/events.config.example.json` and replace the events with your own.
2. Add your `MONGODB_URI` to `registration-website/.env.local`.
3. Run `npm install && npm run dev` (or deploy to Vercel).

### Option B: Lightweight Google Form (No Website Needed)
If you don't want to host a website, create a Google Form collecting:
- `fullName`, `email`, `phone`, `collegeName`, `course`, `semester`, `gender`, `eventName`
Export responses as CSV and import them into MongoDB (`participants` + `registrations`) or directly into Supabase.

---

## Step 4: Configure & Run the Sync Engine (`sync-engine/`)
1. `cd sync-engine && npm install`
2. Create `.env` with `MONGODB_URI`, `SUPABASE_URL`, and `SUPABASE_SERVICE_ROLE_KEY`.
3. Run the sync script to push registrations from MongoDB to Supabase.

---

## Step 5: Desktop QR Generator (`desktop-qr-generator/`)
1. `cd desktop-qr-generator && flutter pub get`
2. Configure your MongoDB URI and SMTP credentials (e.g., Gmail App Password) in the app settings/config.
3. **Rotate the QR AES Key:** Change the AES encryption key in **both** `desktop-qr-generator/config/encryption.json` and `mobile-scanner/assets/config/security_config.json` (they must match!) before generating production passes.
4. Run `flutter run -d windows` to batch-generate QR passes and email them to participants.

---

## Step 6: Mobile Gate Scanner (`mobile-scanner/`)
1. `cd mobile-scanner && flutter pub get`
2. Add your `SUPABASE_URL` and `SUPABASE_ANON_KEY` in the app's Supabase config.
3. Build APK: `flutter build apk --release`
4. Log in with your volunteer credentials from Step 1 (`GATE-01`).
