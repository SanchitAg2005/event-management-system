require('dotenv').config();
const mongoose = require('mongoose');
const { createClient } = require('@supabase/supabase-js');
const cron = require('node-cron');

// =============================================================================
// Environment Variables
// =============================================================================
const {
  MONGODB_URI,
  MONGODB_DB_NAME,
  MONGO_URI,
  SUPABASE_URL,
  SUPABASE_SERVICE_ROLE_KEY,
  SYNC_SCHEDULE = '*/5 * * * *'
} = process.env;

const activeMongoUri = MONGODB_URI || MONGO_URI;

if (!activeMongoUri || !SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error("❌ Missing required environment variables. Please check .env file.");
  console.error("   Required: MONGODB_URI (or MONGO_URI), SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY");
  process.exit(1);
}

// =============================================================================
// Initialize Supabase Client
// =============================================================================
const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

// Event code mapping between MongoDB event codes and Supabase slugs
const EVENT_MAP = {
  'TECH_CB': 'code-busters',
  'TECH_RT': 'red-tech',
  'TECH_RW': 'robo-wars',
  'TECH_RR': 'robo-race',
  'TECH_RP': 'robo-pick-n-place',
  'TECH_IQ': 'intelliquest',
  'TECH_BS': 'brainstorm-battle',
  'TECH_CC': 'circuit-crafter',
  'TECH_EC': 'electrofix-challenge',
  'TECH_JW': 'junkyard-wars',
  'TECH_AQ': 'ai-quizathon',
  'TECH_EA': 'ecoai-challenge',
  'TECH_PM': 'project-model-exhibition',
  'TECH_CL': 'coding-ladder',
  'TECH_WW': 'web-wizard',
  'TECH_CS': 'cyber-shield',
  'TECH_AA': 'app-attack',
  'TECH_DD': 'data-dash',
  'TECH_DS': 'design-dash',
  'TECH_LB': 'load-bridging',
  'CRE_PP': 'poster-presentation',
  'CRE_FP': 'face-painting',
  'CRE_PT': 'pot-painting',
  'CRE_PH': 'photography',
  'CRE_GE': 'greenearth-challenge',
  'CRE_CR': 'cricket',
  'CRE_NF': 'need-for-speed',
  'CRE_BG': 'bgmi',
  'CRE_FF': 'free-fire',
  'CRE_TD': 'technical-debate',
  'CUL_GW': 'group-ramp-walk',
  'CUL_SW': 'solo-ramp-walk',
  'CUL_TH': 'treasure-hunt',
  'CUL_TW': 'tug-of-war',
  'CUL_SD': 'sudoku',
  'CUL_FC': 'fire-free-cooking',
  'CUL_SS': 'solo-singing',
  'CUL_SDN': 'solo-dance',
  'CUL_GS': 'group-singing',
  'CUL_GD': 'group-dance',
  'CUL_RP': 'rap',
  'CUL_BB': 'beat-boxing',
  'CUL_PT': 'poetry',
  'CUL_ST': 'story-telling',
  'CUL_AA': 'art-attack',
};

// =============================================================================
// MongoDB Connection
// =============================================================================
async function connectToMongo() {
  if (mongoose.connection.readyState === 0) {
    console.log("🔌 Connecting to MongoDB...");
    const options = MONGODB_DB_NAME ? { dbName: MONGODB_DB_NAME } : {};
    await mongoose.connect(activeMongoUri, options);
    console.log(`✅ MongoDB Connected (Database: ${MONGODB_DB_NAME || 'default'}).`);
  }
}

// =============================================================================
// Fetch & Upsert Participants
// =============================================================================
async function syncParticipants(db) {
  const collection = db.collection('users');
  const docs = await collection.find({}, {
    projection: {
      registrationId: 1,
      name: 1,
      institution: 1,
      email: 1,
      whatsapp: 1,
      gender: 1,
      age: 1,
      course: 1,
      semester: 1,
      isRegistrationFrozen: 1,
      updatedAt: 1,
      createdAt: 1,
    },
  }).toArray();

  const mapped = docs
    .filter(d => d.registrationId && d.name)
    .map(d => ({
      registration_id: d.registrationId.trim().toUpperCase(),
      name: d.name.trim(),
      college: (d.institution || 'Unknown Institution').trim(),
      email: (d.email || '').trim().toLowerCase(),
      phone: (d.whatsapp || '').trim(),
      gender: d.gender || 'Other',
      age: Number(d.age) || 18,
      course: d.course || null,
      semester: d.semester || null,
      is_verified: true,
      is_registration_frozen: Boolean(d.isRegistrationFrozen),
      updated_at: d.updatedAt ? new Date(d.updatedAt).toISOString() : new Date().toISOString(),
      created_at: d.createdAt ? new Date(d.createdAt).toISOString() : new Date().toISOString(),
    }));

  const BATCH_SIZE = 500;
  for (let i = 0; i < mapped.length; i += BATCH_SIZE) {
    const batch = mapped.slice(i, i + BATCH_SIZE);
    const { error } = await supabase
      .from('participants')
      .upsert(batch, {
        onConflict: 'registration_id',
        ignoreDuplicates: false,
      });

    if (error) {
      console.error(`❌ Supabase participants upsert error (batch ${Math.floor(i / BATCH_SIZE) + 1}):`, error.message);
    }
  }
  console.log(`✅ Participants synced: ${mapped.length}`);
}

// =============================================================================
// Fetch & Upsert Teams
// =============================================================================
async function syncTeams(db) {
  const teams = await db.collection('teams').find({}).toArray();
  if (teams.length === 0) return new Set();

  const mappedTeams = teams.map(t => {
    const rawEvt = (t.eventId || '').trim();
    const mappedEvt = EVENT_MAP[rawEvt] || rawEvt.toLowerCase();
    return {
      team_id: String(t.teamId).trim(),
      team_name: t.name || t.teamName || `Team ${t.teamId}`,
      event_id: mappedEvt,
      leader_id: t.leaderId ? String(t.leaderId).trim().toUpperCase() : null,
      created_at: t.createdAt ? new Date(t.createdAt).toISOString() : new Date().toISOString(),
    };
  });

  const { error } = await supabase
    .from('teams')
    .upsert(mappedTeams, { onConflict: 'team_id' });

  if (error) {
    console.error('❌ Supabase teams upsert error:', error.message);
  } else {
    console.log(`✅ Teams synced: ${mappedTeams.length}`);
  }

  return new Set(mappedTeams.map(t => t.team_id));
}

// =============================================================================
// Fetch & Upsert Registrations (Event enrollments)
// =============================================================================
async function syncRegistrations(db, validTeamIds) {
  const mongoRegs = await db.collection('registrations').find({}).toArray();
  const mappedRegs = mongoRegs.map(r => {
    const regId = (r.registrationId || '').trim().toUpperCase();
    const rawEvt = (r.eventId || '').trim();
    const targetEventId = EVENT_MAP[rawEvt] || rawEvt.toLowerCase();
    const rawTeamId = r.teamId ? String(r.teamId).trim() : null;
    const finalTeamId = (rawTeamId && validTeamIds.has(rawTeamId)) ? rawTeamId : null;

    return {
      registration_id: regId,
      event_id: targetEventId,
      team_id: finalTeamId,
      registration_type: r.registrationType || 'INDIVIDUAL',
      status: r.status || 'CONFIRMED',
      registered_at: r.registeredAt ? new Date(r.registeredAt).toISOString() : new Date().toISOString(),
      updated_at: r.updatedAt ? new Date(r.updatedAt).toISOString() : new Date().toISOString(),
    };
  }).filter(r => r.registration_id && r.event_id);

  const BATCH_SIZE = 500;
  for (let i = 0; i < mappedRegs.length; i += BATCH_SIZE) {
    const batch = mappedRegs.slice(i, i + BATCH_SIZE);
    const { error } = await supabase
      .from('registrations')
      .upsert(batch, {
        onConflict: 'registration_id,event_id',
        ignoreDuplicates: false,
      });

    if (error) {
      console.error(`❌ Supabase registrations batch ${Math.floor(i / BATCH_SIZE) + 1} error:`, error.message);
    }
  }
  console.log(`✅ Registrations synced: ${mappedRegs.length}`);
}

// =============================================================================
// Main Sync Pipeline
// =============================================================================
async function runSync() {
  const startTime = Date.now();
  try {
    console.log(`\n[${new Date().toISOString()}] 🔄 Starting full sync: MongoDB → Supabase...`);
    await connectToMongo();
    const db = mongoose.connection.db;

    await syncParticipants(db);
    const validTeamIds = await syncTeams(db);
    await syncRegistrations(db, validTeamIds);

    const duration = Date.now() - startTime;
    console.log(`🏁 Sync pipeline completed in ${duration}ms.`);
  } catch (error) {
    console.error("❌ Sync failed:", error.message || error);
  }
}

// =============================================================================
// Entry Point
// =============================================================================
if (process.argv.includes('--run-once')) {
  runSync().then(async () => {
    try {
      await mongoose.disconnect();
    } catch (_) {}
    process.exit(0);
  }).catch((err) => {
    console.error("❌ Fatal Error:", err);
    process.exit(1);
  });
} else {
  console.log(`🚀 Simple Synchronizer started. Schedule: ${SYNC_SCHEDULE}`);
  console.log(`   MongoDB → Supabase (participants + teams + registrations)\n`);

  cron.schedule(SYNC_SCHEDULE, runSync);
  runSync();
}
