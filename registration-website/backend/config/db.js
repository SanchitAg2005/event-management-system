const fs = require('fs');
const path = require('path');
const mongoose = require('mongoose');

let mongoServer = null;

// Load events dynamically from events.config.json (or events.config.example.json)
// Organizers can add as many events as they want; teams are optional (individualAllowed: true).
function loadInitialEvents() {
  const candidates = [
    path.resolve(__dirname, '../../../database-schemas/events.config.json'),
    path.resolve(__dirname, '../../../database-schemas/events.config.example.json')
  ];
  for (const file of candidates) {
    if (fs.existsSync(file)) {
      try {
        const parsed = JSON.parse(fs.readFileSync(file, 'utf-8'));
        if (Array.isArray(parsed.events) && parsed.events.length > 0) {
          return parsed.events.map((ev, idx) => ({
            eventId: ev.id || `EVT_${idx + 1}`,
            name: ev.name,
            category: ev.category || 'General',
            description: ev.description || `${ev.name} competition.`,
            individualAllowed: ev.individualAllowed !== undefined ? ev.individualAllowed : true,
            teamAllowed: ev.teamAllowed !== undefined ? ev.teamAllowed : (ev.type === 'team'),
            minMembers: ev.min_team_size || 1,
            maxMembers: ev.max_team_size || 4,
            displayOrder: idx + 1
          }));
        }
      } catch (e) {
        console.warn('Could not parse events config, using fallback:', e.message);
      }
    }
  }
  return [
    { eventId: 'EVT_1', name: '24-Hour Hackathon', category: 'Technical', description: 'Build and pitch a working prototype.', individualAllowed: true, teamAllowed: true, minMembers: 1, maxMembers: 4, displayOrder: 1 },
    { eventId: 'EVT_2', name: 'Competitive Coding', category: 'Technical', description: 'Algorithmic problem solving.', individualAllowed: true, teamAllowed: false, minMembers: 1, maxMembers: 1, displayOrder: 2 },
    { eventId: 'EVT_3', name: 'Robo Race', category: 'Robotics', description: 'Navigate the obstacle track.', individualAllowed: true, teamAllowed: true, minMembers: 1, maxMembers: 4, displayOrder: 3 }
  ];
}

const initialEvents = loadInitialEvents();

const connectDB = async () => {
  const uri = process.env.MONGODB_URI;
  
  try {
    console.log(`Connecting to configured MongoDB database...`);
    const conn = await mongoose.connect(uri, {
      serverSelectionTimeoutMS: 4000 // 4 seconds timeout
    });
    console.log(`MongoDB Connected (Cloud/Host): ${conn.connection.host}`);
    
    // Seed Events on Cloud/Host if not already populated
    const Event = require('../models/Event');
    const count = await Event.countDocuments();
    if (count === 0) {
      console.log('Seeding cloud/host database with default events...');
      await Event.insertMany(initialEvents);
      console.log('Successfully seeded cloud/host database with 45 events!');
    }
  } catch (error) {
    console.warn(`\n[DB WARNING] Failed to connect to MongoDB Atlas/Host: ${error.message}`);
    
    // Disable in-memory fallback on Vercel or in Production
    if (process.env.VERCEL || process.env.NODE_ENV === 'production') {
      console.error('CRITICAL: In-memory MongoDB fallback is disabled on Vercel/Production. A real MongoDB Atlas connection is required!');
      throw error;
    }

    console.warn(`This is likely due to your current IP address not being whitelisted in MongoDB Atlas.`);
    console.log(`Attempting to launch an in-memory MongoDB database for testing...\n`);

    try {
      const { MongoMemoryServer } = require('mongodb-memory-server');
      mongoServer = await MongoMemoryServer.create();
      const mongoUri = mongoServer.getUri();
      
      const conn = await mongoose.connect(mongoUri);
      console.log(`MongoDB Connected (In-Memory Fallback): ${conn.connection.host}`);
      console.log(`In-Memory URI: ${mongoUri}\n`);
      
      // Auto-seed in-memory database with events
      const Event = require('../models/Event');
      const count = await Event.countDocuments();
      if (count === 0) {
        console.log('Seeding in-memory database with default events...');
        await Event.insertMany(initialEvents);
        console.log('Successfully seeded in-memory database with 45 events!\n');
      }
      
      // Store reference on global so we can close it during shutdown
      global.mongoServerInstance = mongoServer;
    } catch (innerError) {
      console.error('Failed to start in-memory MongoDB database:', innerError.message);
      process.exit(1);
    }
  }
};

module.exports = connectDB;
