#!/usr/bin/env node
/**
 * Evolve API Server for KPop World Roblox
 * 
 * Receives build requests from the Roblox game via HttpService,
 * generates objects using AI, and returns Roblox-compatible responses.
 * 
 * This is the bridge between "kid types a request in Roblox"
 * and "AI generates world changes"
 * 
 * Start: node scripts/evolve-server.js
 * Endpoint: POST /api/roblox/evolve
 */

const http = require('http');

const PORT = 3002; // Different from kpop-world (3001)

// Simple object generation based on keywords
// In production, this would call Claude/GPT to generate complex objects
function generateObjects(message, playerName) {
  const lower = message.toLowerCase();
  const objects = [];
  
  // Spawn position (random near center)
  const baseX = (Math.random() - 0.5) * 80;
  const baseZ = (Math.random() - 0.5) * 80;
  
  // Color palettes
  const kpopColors = ['#FF69B4', '#FF1493', '#DA70D6', '#BA55D3', '#9370DB', '#FFD700'];
  const natureColors = ['#228B22', '#32CD32', '#90EE90', '#006400'];
  
  const randomColor = (arr) => arr[Math.floor(Math.random() * arr.length)];
  
  if (/tree|träd/.test(lower)) {
    objects.push({
      action: 'add', name: 'Tree',
      x: baseX, y: 0, z: baseZ,
      parts: [
        { name: 'Trunk', px: 0, py: 4, pz: 0, sx: 2, sy: 8, sz: 2, color: '#8B4513', material: 'wood' },
        { name: 'Leaves', px: 0, py: 10, pz: 0, sx: 8, sy: 6, sz: 8, color: randomColor(natureColors), shape: 'sphere' },
      ]
    });
  }
  
  if (/house|hus/.test(lower)) {
    objects.push({
      action: 'add', name: 'House',
      x: baseX, y: 0, z: baseZ,
      parts: [
        { name: 'Walls', px: 0, py: 5, pz: 0, sx: 12, sy: 10, sz: 10, color: '#F5DEB3', material: 'wood' },
        { name: 'Roof', px: 0, py: 11, pz: 0, sx: 14, sy: 2, sz: 12, color: '#8B0000' },
        { name: 'Door', px: 0, py: 3, pz: 5.1, sx: 3, sy: 6, sz: 0.5, color: '#654321', material: 'wood' },
        { name: 'Window1', px: -3, py: 6, pz: 5.1, sx: 2, sy: 2, sz: 0.3, color: '#87CEEB', material: 'glass' },
        { name: 'Window2', px: 3, py: 6, pz: 5.1, sx: 2, sy: 2, sz: 0.3, color: '#87CEEB', material: 'glass' },
      ]
    });
  }
  
  if (/castle|slott|borg/.test(lower)) {
    objects.push({
      action: 'add', name: 'Castle',
      x: baseX, y: 0, z: baseZ,
      parts: [
        { name: 'MainWall', px: 0, py: 8, pz: 0, sx: 20, sy: 16, sz: 20, color: '#808080', material: 'stone' },
        { name: 'Tower1', px: -10, py: 12, pz: -10, sx: 6, sy: 24, sz: 6, color: '#696969', material: 'stone' },
        { name: 'Tower2', px: 10, py: 12, pz: -10, sx: 6, sy: 24, sz: 6, color: '#696969', material: 'stone' },
        { name: 'Tower3', px: -10, py: 12, pz: 10, sx: 6, sy: 24, sz: 6, color: '#696969', material: 'stone' },
        { name: 'Tower4', px: 10, py: 12, pz: 10, sx: 6, sy: 24, sz: 6, color: '#696969', material: 'stone' },
        { name: 'Flag', px: -10, py: 25, pz: -10, sx: 4, sy: 2, sz: 0.1, color: randomColor(kpopColors), material: 'neon' },
      ]
    });
  }
  
  if (/stage|scen|concert/.test(lower)) {
    objects.push({
      action: 'add', name: 'ConcertStage',
      x: baseX, y: 0, z: baseZ,
      parts: [
        { name: 'Platform', px: 0, py: 1, pz: 0, sx: 24, sy: 2, sz: 16, color: '#2C2C2C' },
        { name: 'BackWall', px: 0, py: 8, pz: -7, sx: 24, sy: 14, sz: 1, color: '#1a1a2e', material: 'neon' },
        { name: 'Light1', px: -8, py: 15, pz: -4, sx: 2, sy: 2, sz: 2, color: '#FF69B4', shape: 'sphere', material: 'neon' },
        { name: 'Light2', px: 0, py: 15, pz: -4, sx: 2, sy: 2, sz: 2, color: '#DA70D6', shape: 'sphere', material: 'neon' },
        { name: 'Light3', px: 8, py: 15, pz: -4, sx: 2, sy: 2, sz: 2, color: '#FFD700', shape: 'sphere', material: 'neon' },
        { name: 'Speaker1', px: -12, py: 4, pz: 0, sx: 3, sy: 5, sz: 3, color: '#333333' },
        { name: 'Speaker2', px: 12, py: 4, pz: 0, sx: 3, sy: 5, sz: 3, color: '#333333' },
      ]
    });
  }
  
  if (/flower|blomma/.test(lower)) {
    for (let i = 0; i < 5; i++) {
      objects.push({
        action: 'add', name: 'Flower',
        x: baseX + (Math.random() - 0.5) * 10,
        y: 0,
        z: baseZ + (Math.random() - 0.5) * 10,
        parts: [
          { name: 'Stem', px: 0, py: 1.5, pz: 0, sx: 0.3, sy: 3, sz: 0.3, color: '#228B22' },
          { name: 'Petal', px: 0, py: 3.5, pz: 0, sx: 2, sy: 2, sz: 2, color: randomColor(kpopColors), shape: 'sphere' },
        ]
      });
    }
  }
  
  if (/rainbow|regnbåge/.test(lower)) {
    const rainbowColors = ['#FF0000', '#FF7F00', '#FFFF00', '#00FF00', '#0000FF', '#4B0082', '#9400D3'];
    rainbowColors.forEach((color, i) => {
      objects.push({
        action: 'add', name: `Rainbow${i}`,
        x: baseX, y: 0, z: baseZ,
        parts: [
          { name: 'Arc', px: 0, py: 15 + i * 2, pz: 0, sx: 30 - i * 2, sy: 1, sz: 30 - i * 2, color, shape: 'cylinder', material: 'neon' },
        ]
      });
    });
  }
  
  if (/fountain|fontän/.test(lower)) {
    objects.push({
      action: 'add', name: 'Fountain',
      x: baseX, y: 0, z: baseZ,
      parts: [
        { name: 'Basin', px: 0, py: 1, pz: 0, sx: 8, sy: 2, sz: 8, color: '#D3D3D3', shape: 'cylinder', material: 'stone' },
        { name: 'Pillar', px: 0, py: 4, pz: 0, sx: 2, sy: 6, sz: 2, color: '#C0C0C0', material: 'stone' },
        { name: 'Water', px: 0, py: 2, pz: 0, sx: 7, sy: 1, sz: 7, color: '#4169E1', shape: 'cylinder', material: 'glass' },
        { name: 'Spray', px: 0, py: 8, pz: 0, sx: 3, sy: 3, sz: 3, color: '#ADD8E6', shape: 'sphere', material: 'glass' },
      ]
    });
  }
  
  const responseMessage = objects.length > 0
    ? `✨ ${playerName} built: ${objects.map(o => o.name).join(', ')}!`
    : `🤔 I'm not sure how to build "${message}" yet. Try: tree, house, castle, stage, flower, rainbow, fountain!`;
  
  return {
    operations: objects,
    message: responseMessage,
  };
}

const server = http.createServer((req, res) => {
  // CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  
  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }
  
  if (req.method === 'POST' && req.url === '/api/roblox/evolve') {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', () => {
      try {
        const data = JSON.parse(body);
        console.log(`[${new Date().toISOString()}] ${data.player}: "${data.message}"`);
        
        const result = generateObjects(data.message, data.player);
        
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(result));
      } catch (err) {
        console.error('Error:', err);
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Invalid request' }));
      }
    });
  } else if (req.method === 'GET' && req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok', game: 'KPop World Roblox' }));
  } else {
    res.writeHead(404);
    res.end('Not found');
  }
});

server.listen(PORT, () => {
  console.log(`🐾 KPop World Roblox Evolve API running on port ${PORT}`);
  console.log(`   POST http://localhost:${PORT}/api/roblox/evolve`);
  console.log(`   GET  http://localhost:${PORT}/health`);
});
