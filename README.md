# K-Pop World — Roblox Edition 🎮🐾

A Roblox game where kids describe what they want and AI builds it. Built autonomously by Clawie.

## What's Here

```
kpop-roblox/
├── default.project.json     # Rojo project — defines the world structure
├── kpop-world.rbxl          # Built place file (ready to open in Roblox Studio)
├── src/
│   ├── server/              # Server scripts (runs on Roblox servers)
│   │   └── init.server.luau # Chat commands, world building, AI API integration
│   ├── client/              # Client scripts (runs on players' devices)
│   │   └── init.client.luau # UI, notifications, build bar
│   └── shared/              # Shared config
│       └── Config.luau
└── scripts/
    ├── evolve-server.js     # External AI API server (Node.js)
    ├── publish.js           # Publish to Roblox via Open Cloud API
    └── build-and-publish.sh # Build + publish in one step
```

## Architecture

```
Kid types "!castle" in Roblox chat
    → Client sends RemoteEvent to server
    → Server calls external API (evolve-server.js) via HttpService
    → API generates object definitions (parts, colors, materials)
    → Server creates Parts/Models in workspace
    → All players see the new castle appear ✨
```

Fallback: If the external API is unreachable, the server has built-in generators for common objects (tree, house, castle, flower).

## The World

- **Green island** (200x200 cylinder) floating on water
- **K-Pop stage** with lights, speakers, and a neon backdrop
- **Spawn pad** (hot pink, of course)
- **Atmospheric lighting** with bloom and sky
- Players can build anywhere on the island using `!commands` or the build bar (press B)

## Built-in Objects

| Command | Object | Swedish |
|---------|--------|---------|
| `!tree` | Tree (trunk + leaves) | `!träd` |
| `!house` | House (walls + roof + door + windows) | `!hus` |
| `!castle` | Castle (walls + 4 towers + gate) | `!slott` |
| `!flower` | 5 random flowers | `!blomma` |
| `!stage` | Concert stage (platform + lights + speakers) | `!scen` |
| `!rainbow` | Rainbow arc (7 neon rings) | `!regnbåge` |
| `!fountain` | Fountain (basin + pillar + water) | `!fontän` |

## Status: What Works

- [x] Rojo installed on VM (v7.6.1)
- [x] Project structure with server/client/shared scripts
- [x] .rbxl place file builds successfully
- [x] Server script: chat commands (!tree, !house, !castle, etc.)
- [x] Server script: HttpService integration for external AI API
- [x] Server script: Model creation from part definitions (like our blueprint system!)
- [x] Client script: Build bar UI (press B to toggle)
- [x] Client script: Notification system
- [x] External evolve API server (Node.js, port 3002)
- [x] Publish script for Roblox Open Cloud API
- [x] World design: island, stage, lighting, atmosphere

## What's Needed (Fredrik's Help)

### 1. Roblox Account + Experience Setup
You need to:
1. Log into Roblox Creator Hub: https://create.roblox.com
2. Create a new Experience (it's free)
3. Note the **Universe ID** and **Place ID**
4. Generate an **Open Cloud API Key** with "Place Publishing" > "Write" permission
5. Send me the API key, Universe ID, and Place ID

### 2. Initial Upload
Either:
- **Open `kpop-world.rbxl` in Roblox Studio** on your MacBook → Publish
- **Or** give me the API credentials and I'll publish via the script

### 3. HttpService Configuration
In Roblox Studio (one-time):
- Game Settings → Security → "Allow HTTP Requests" → ON
- This lets the game call our evolve API

### 4. Evolve API Endpoint
I need to expose `evolve-server.js` (port 3002) via Caddy at a subdomain, e.g.:
- `roblox-api.fredah.com` → `localhost:3002`
- Then update the API_URL in the server script

## Future: Full AI Integration

Once the basics work, we add:
1. **Clawie as the AI backend** — instead of keyword matching, the evolve API calls Claude to generate complex multi-part objects from any description
2. **WhatsApp/Telegram bridge** — kids can message Clawie directly and changes appear in-game
3. **Roblox Cube integration** — use Roblox's new AI 3D model generation for proper meshes
4. **DataStore persistence** — save world state so objects persist between sessions
5. **Per-player worlds** — each kid gets their own island

## Development

### Build .rbxl
```bash
source ~/.cargo/env
cd ~/Projects/kpop-roblox
rojo build -o kpop-world.rbxl
```

### Start evolve API
```bash
node scripts/evolve-server.js
```

### Publish to Roblox
```bash
export ROBLOX_API_KEY="your-key"
export ROBLOX_UNIVERSE_ID="12345"
export ROBLOX_PLACE_ID="67890"
bash scripts/build-and-publish.sh
```

### Live sync with Rojo (requires Roblox Studio + Rojo plugin)
```bash
rojo serve
# Then in Studio: Rojo plugin → Connect → localhost:34872
```
