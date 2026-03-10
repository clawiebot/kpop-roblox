-- KPop World Roblox - Server Script
-- Handles chat commands, world evolution via external AI API

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Configuration
local API_URL = "https://world.fredah.com/api/roblox/evolve" -- Our external API
local COMMAND_PREFIX = "!"

-- Remote events for client-server communication
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local ChatCommandEvent = Instance.new("RemoteEvent")
ChatCommandEvent.Name = "ChatCommand"
ChatCommandEvent.Parent = Remotes

local WorldUpdateEvent = Instance.new("RemoteEvent")
WorldUpdateEvent.Name = "WorldUpdate"
WorldUpdateEvent.Parent = Remotes

local NotifyEvent = Instance.new("RemoteEvent")
NotifyEvent.Name = "Notify"
NotifyEvent.Parent = Remotes

-- World state
local WorldObjects = {}

-- Helper: Create a part from description
local function createPart(config)
	local part = Instance.new("Part")
	part.Name = config.name or "WorldObject"
	part.Anchored = true
	part.Position = Vector3.new(config.x or 0, config.y or 0, config.z or 0)
	part.Size = Vector3.new(config.sx or 4, config.sy or 4, config.sz or 4)
	
	if config.shape == "sphere" then
		part.Shape = Enum.PartType.Ball
	elseif config.shape == "cylinder" then
		part.Shape = Enum.PartType.Cylinder
	end
	
	if config.color then
		part.Color = Color3.fromHex(config.color)
	end
	
	if config.material then
		local materialMap = {
			grass = Enum.Material.Grass,
			wood = Enum.Material.Wood,
			stone = Enum.Material.Slate,
			metal = Enum.Material.Metal,
			neon = Enum.Material.Neon,
			glass = Enum.Material.Glass,
			ice = Enum.Material.Ice,
			sand = Enum.Material.Sand,
			water = Enum.Material.Water,
		}
		part.Material = materialMap[config.material] or Enum.Material.Plastic
	end
	
	if config.transparency then
		part.Transparency = config.transparency
	end
	
	part.Parent = workspace
	
	local id = HttpService:GenerateGUID(false)
	WorldObjects[id] = part
	
	return id, part
end

-- Helper: Create a model from multiple parts (like our blueprint system)
local function createModel(config)
	local model = Instance.new("Model")
	model.Name = config.name or "WorldModel"
	
	local parts = config.parts or {}
	for _, partConfig in ipairs(parts) do
		local part = Instance.new("Part")
		part.Name = partConfig.name or "Part"
		part.Anchored = true
		part.Position = Vector3.new(
			(config.x or 0) + (partConfig.px or 0),
			(config.y or 0) + (partConfig.py or 0),
			(config.z or 0) + (partConfig.pz or 0)
		)
		part.Size = Vector3.new(partConfig.sx or 2, partConfig.sy or 2, partConfig.sz or 2)
		
		if partConfig.color then
			part.Color = Color3.fromHex(partConfig.color)
		end
		
		if partConfig.shape == "sphere" then
			part.Shape = Enum.PartType.Ball
		elseif partConfig.shape == "cylinder" then
			part.Shape = Enum.PartType.Cylinder
		end
		
		if partConfig.material then
			local materialMap = {
				grass = Enum.Material.Grass,
				wood = Enum.Material.Wood,
				stone = Enum.Material.Slate,
				metal = Enum.Material.Metal,
				neon = Enum.Material.Neon,
				glass = Enum.Material.Glass,
			}
			part.Material = materialMap[partConfig.material] or Enum.Material.Plastic
		end
		
		part.Parent = model
	end
	
	if #model:GetChildren() > 0 then
		model.PrimaryPart = model:GetChildren()[1]
	end
	
	model.Parent = workspace
	
	local id = HttpService:GenerateGUID(false)
	WorldObjects[id] = model
	
	return id, model
end

-- Process AI response and apply to world
local function applyEvolveResponse(response, player)
	local success, data = pcall(function()
		return HttpService:JSONDecode(response)
	end)
	
	if not success then
		NotifyEvent:FireClient(player, "Hmm, I couldn't understand the AI response 🤔")
		return
	end
	
	local operations = data.operations or {}
	local applied = 0
	
	for _, op in ipairs(operations) do
		if op.action == "add" then
			if op.parts then
				-- Multi-part model (like blueprint system)
				createModel({
					name = op.name or "Object",
					x = op.x or 0,
					y = op.y or 0,
					z = op.z or 0,
					parts = op.parts,
				})
			else
				-- Single part
				createPart({
					name = op.name or "Object",
					x = op.x or 0,
					y = op.y or 0,
					z = op.z or 0,
					sx = op.sx or 4,
					sy = op.sy or 4,
					sz = op.sz or 4,
					shape = op.shape,
					color = op.color,
					material = op.material,
					transparency = op.transparency,
				})
			end
			applied += 1
		elseif op.action == "remove" and op.id then
			local obj = WorldObjects[op.id]
			if obj then
				obj:Destroy()
				WorldObjects[op.id] = nil
				applied += 1
			end
		end
	end
	
	-- Notify all players
	local message = data.message or string.format("✨ Added %d new things to the world!", applied)
	for _, p in ipairs(Players:GetPlayers()) do
		NotifyEvent:FireClient(p, message)
	end
end

-- Handle chat commands
local function onChatCommand(player, message)
	if not message or message == "" then return end
	
	-- Rate limiting (simple)
	if player:GetAttribute("LastCommand") then
		local lastTime = player:GetAttribute("LastCommand")
		if tick() - lastTime < 5 then
			NotifyEvent:FireClient(player, "⏳ Wait a few seconds between commands!")
			return
		end
	end
	player:SetAttribute("LastCommand", tick())
	
	-- Notify player we're working on it
	NotifyEvent:FireClient(player, "🐾 Working on it...")
	
	-- Call external AI API
	local success, response = pcall(function()
		return HttpService:RequestAsync({
			Url = API_URL,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = HttpService:JSONEncode({
				player = player.Name,
				message = message,
				worldObjects = #WorldObjects,
			}),
		})
	end)
	
	if success and response.Success then
		applyEvolveResponse(response.Body, player)
	else
		-- Fallback: local object creation for common requests
		local lowerMsg = string.lower(message)
		local playerPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local spawnX = playerPos and playerPos.Position.X or math.random(-50, 50)
		local spawnZ = playerPos and playerPos.Position.Z or math.random(-50, 50)
		
		if string.find(lowerMsg, "tree") then
			createModel({
				name = "Tree",
				x = spawnX + 10, y = 0, z = spawnZ + 10,
				parts = {
					{name = "Trunk", px = 0, py = 4, pz = 0, sx = 2, sy = 8, sz = 2, color = "#8B4513", material = "wood"},
					{name = "Leaves", px = 0, py = 10, pz = 0, sx = 8, sy = 6, sz = 8, color = "#228B22", shape = "sphere"},
				}
			})
			NotifyEvent:FireClient(player, "🌳 Added a tree!")
		elseif string.find(lowerMsg, "house") or string.find(lowerMsg, "hus") then
			createModel({
				name = "House",
				x = spawnX + 10, y = 0, z = spawnZ + 10,
				parts = {
					{name = "Walls", px = 0, py = 5, pz = 0, sx = 12, sy = 10, sz = 10, color = "#F5DEB3", material = "wood"},
					{name = "Roof", px = 0, py = 11, pz = 0, sx = 14, sy = 2, sz = 12, color = "#8B0000"},
					{name = "Door", px = 0, py = 3, pz = 5.1, sx = 3, sy = 6, sz = 0.5, color = "#654321", material = "wood"},
				}
			})
			NotifyEvent:FireClient(player, "🏠 Added a house!")
		elseif string.find(lowerMsg, "castle") or string.find(lowerMsg, "slott") then
			createModel({
				name = "Castle",
				x = spawnX + 15, y = 0, z = spawnZ + 15,
				parts = {
					{name = "MainWall", px = 0, py = 8, pz = 0, sx = 20, sy = 16, sz = 20, color = "#808080", material = "stone"},
					{name = "Tower1", px = -10, py = 12, pz = -10, sx = 6, sy = 24, sz = 6, color = "#696969", material = "stone"},
					{name = "Tower2", px = 10, py = 12, pz = -10, sx = 6, sy = 24, sz = 6, color = "#696969", material = "stone"},
					{name = "Tower3", px = -10, py = 12, pz = 10, sx = 6, sy = 24, sz = 6, color = "#696969", material = "stone"},
					{name = "Tower4", px = 10, py = 12, pz = 10, sx = 6, sy = 24, sz = 6, color = "#696969", material = "stone"},
					{name = "Gate", px = 0, py = 4, pz = 10.5, sx = 6, sy = 8, sz = 1, color = "#4B3621", material = "wood"},
				}
			})
			NotifyEvent:FireClient(player, "🏰 Added a castle!")
		elseif string.find(lowerMsg, "flower") or string.find(lowerMsg, "blomma") then
			local colors = {"#FF69B4", "#FF1493", "#FF6347", "#FFD700", "#DA70D6", "#FF4500"}
			createModel({
				name = "Flower",
				x = spawnX + 5, y = 0, z = spawnZ + 5,
				parts = {
					{name = "Stem", px = 0, py = 1.5, pz = 0, sx = 0.3, sy = 3, sz = 0.3, color = "#228B22"},
					{name = "Petal", px = 0, py = 3.5, pz = 0, sx = 2, sy = 2, sz = 2, color = colors[math.random(#colors)], shape = "sphere"},
				}
			})
			NotifyEvent:FireClient(player, "🌸 Added a flower!")
		else
			NotifyEvent:FireClient(player, "🤔 I don't know how to make that yet! Try: tree, house, castle, flower")
		end
	end
end

-- Listen for chat commands via RemoteEvent
ChatCommandEvent.OnServerEvent:Connect(onChatCommand)

-- Also listen for legacy chat (fallback)
Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		if string.sub(message, 1, 1) == COMMAND_PREFIX then
			local command = string.sub(message, 2)
			onChatCommand(player, command)
		end
	end)
	
	-- Welcome message
	task.delay(3, function()
		NotifyEvent:FireClient(player, "🐾 Welcome to K-Pop World! Type !tree, !house, !castle, or !flower to build things!")
	end)
end)

print("KPop World Server loaded! 🐾")
