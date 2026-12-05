-- ============================================================================
-- EVENT MANAGEMENT SYSTEM // SUPABASE POSTGRESQL SCHEMA
-- Run this ENTIRE script in your Supabase SQL Editor BEFORE running the sync!
-- ============================================================================

-- 1. PARTICIPANTS TABLE
CREATE TABLE IF NOT EXISTS public.participants (
  id BIGSERIAL PRIMARY KEY,
  registration_id TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  college_name TEXT,
  course TEXT,
  semester TEXT,
  gender TEXT,
  qr_code TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. TEAMS TABLE
CREATE TABLE IF NOT EXISTS public.teams (
  id BIGSERIAL PRIMARY KEY,
  team_id TEXT UNIQUE NOT NULL,
  team_name TEXT NOT NULL,
  event_name TEXT NOT NULL,
  leader_reg_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. REGISTRATIONS TABLE (Participant <-> Event mapping)
CREATE TABLE IF NOT EXISTS public.registrations (
  id BIGSERIAL PRIMARY KEY,
  registration_id TEXT NOT NULL,
  event_name TEXT NOT NULL,
  team_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(registration_id, event_name)
);

-- 4. ATTENDANCE TABLE (Gate & Event Scans)
CREATE TABLE IF NOT EXISTS public.attendance (
  id BIGSERIAL PRIMARY KEY,
  registration_id TEXT NOT NULL,
  event_name TEXT NOT NULL DEFAULT 'Campus Entry Gate',
  scanned_by TEXT NOT NULL,
  scan_mode TEXT DEFAULT 'online',
  scanned_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(registration_id, event_name)
);

-- 5. VOLUNTEERS TABLE (Scanner App Login Credentials)
CREATE TABLE IF NOT EXISTS public.volunteers (
  id BIGSERIAL PRIMARY KEY,
  volunteer_id TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  assigned_event TEXT NOT NULL DEFAULT 'Campus Entry Gate',
  role TEXT NOT NULL DEFAULT 'volunteer',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. WINNERS TABLE (Live Leaderboard)
CREATE TABLE IF NOT EXISTS public.winners (
  id BIGSERIAL PRIMARY KEY,
  registration_id TEXT NOT NULL,
  event_name TEXT NOT NULL,
  position INTEGER NOT NULL CHECK (position IN (1, 2, 3)),
  points INTEGER NOT NULL DEFAULT 0,
  category TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(registration_id, event_name)
);

-- ============================================================================
-- INDEXES FOR HIGH-SPEED GATE SCANNING
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_participants_reg_id ON public.participants(registration_id);
CREATE INDEX IF NOT EXISTS idx_attendance_reg_id ON public.attendance(registration_id);
CREATE INDEX IF NOT EXISTS idx_registrations_reg_id ON public.registrations(registration_id);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) - ENABLE & ALLOW ANON/SERVICE ACCESS
-- Adjust these policies for stricter production security if needed.
-- ============================================================================
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.volunteers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.winners ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read participants" ON public.participants FOR SELECT USING (true);
CREATE POLICY "Allow public read teams" ON public.teams FOR SELECT USING (true);
CREATE POLICY "Allow public read registrations" ON public.registrations FOR SELECT USING (true);
CREATE POLICY "Allow public read attendance" ON public.attendance FOR SELECT USING (true);
CREATE POLICY "Allow public insert attendance" ON public.attendance FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public read volunteers" ON public.volunteers FOR SELECT USING (true);
CREATE POLICY "Allow public read winners" ON public.winners FOR SELECT USING (true);

-- ============================================================================
-- SAMPLE VOLUNTEER SEED (CHANGE PASSWORDS BEFORE PRODUCTION!)
-- ============================================================================
INSERT INTO public.volunteers (volunteer_id, password, assigned_event, role)
VALUES
  ('GATE-01', 'changeme123', 'Campus Entry Gate', 'volunteer'),
  ('GATE-02', 'changeme123', 'Campus Entry Gate', 'volunteer'),
  ('ADMIN-01', 'admin_changeme', 'ALL', 'admin')
ON CONFLICT (volunteer_id) DO NOTHING;
