#!/usr/bin/env node
/**
 * Publish KPop World to Roblox via Open Cloud API
 * 
 * Prerequisites:
 * 1. Create a Roblox account (or use existing)
 * 2. Create an Experience in Roblox Creator Hub (https://create.roblox.com)
 * 3. Generate an Open Cloud API key with "Place Publishing" permission
 * 4. Set environment variables: ROBLOX_API_KEY, ROBLOX_UNIVERSE_ID, ROBLOX_PLACE_ID
 * 
 * Usage: node scripts/publish.js
 */

const fs = require('fs');
const path = require('path');

const API_KEY = process.env.ROBLOX_API_KEY;
const UNIVERSE_ID = process.env.ROBLOX_UNIVERSE_ID;
const PLACE_ID = process.env.ROBLOX_PLACE_ID;
const PLACE_FILE = path.join(__dirname, '..', 'kpop-world.rbxl');

if (!API_KEY || !UNIVERSE_ID || !PLACE_ID) {
  console.error('Missing environment variables!');
  console.error('Required: ROBLOX_API_KEY, ROBLOX_UNIVERSE_ID, ROBLOX_PLACE_ID');
  console.error('');
  console.error('Setup steps:');
  console.error('1. Go to https://create.roblox.com/dashboard/creations');
  console.error('2. Create a new Experience (or use existing)');
  console.error('3. Note the Universe ID and Place ID from the URL');
  console.error('4. Go to https://create.roblox.com/dashboard/credentials');
  console.error('5. Create an API key with "Place Publishing" > "Write" permission');
  console.error('6. Add your Experience to the API key permissions');
  process.exit(1);
}

async function publish() {
  console.log('Reading place file...');
  const placeData = fs.readFileSync(PLACE_FILE);
  console.log(`Place file size: ${placeData.length} bytes`);

  console.log('Publishing to Roblox Open Cloud...');
  const url = `https://apis.roblox.com/universes/v1/${UNIVERSE_ID}/places/${PLACE_ID}/versions?versionType=Published`;

  const response = await fetch(url, {
    method: 'POST',
    headers: {
      'x-api-key': API_KEY,
      'Content-Type': 'application/octet-stream',
    },
    body: placeData,
  });

  if (!response.ok) {
    const body = await response.text();
    console.error(`Failed to publish: ${response.status} ${response.statusText}`);
    console.error(body);
    process.exit(1);
  }

  const result = await response.json();
  console.log('✅ Published successfully!');
  console.log(`Version: ${result.versionNumber}`);
}

publish().catch(err => {
  console.error('Error:', err.message);
  process.exit(1);
});
