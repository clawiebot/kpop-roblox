-- Shared configuration for KPop World
local Config = {}

Config.GAME_NAME = "K-Pop World"
Config.VERSION = "0.1.0"
Config.COMMAND_PREFIX = "!"
Config.API_URL = "https://world.fredah.com/api/roblox/evolve"
Config.MAX_OBJECTS = 500
Config.SPAWN_RADIUS = 100

-- Object categories
Config.CATEGORIES = {
	nature = {"tree", "flower", "rock", "bush", "pond"},
	buildings = {"house", "castle", "tower", "shop", "stage"},
	kpop = {"stage", "lightstick", "speaker", "microphone", "billboard"},
	fun = {"rainbow", "fountain", "fireworks", "slide", "swing"},
}

return Config
