#!/bin/bash
set -euo pipefail

# Build and publish KPop World to Roblox
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "🔨 Building place file..."
cd "$PROJECT_DIR"
source ~/.cargo/env
rojo build -o kpop-world.rbxl

echo "📦 Place file built: $(ls -lh kpop-world.rbxl | awk '{print $5}')"

echo "🚀 Publishing to Roblox..."
node scripts/publish.js

echo "✅ Done! The game should be live in ~30 seconds."
