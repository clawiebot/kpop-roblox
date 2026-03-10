-- KPop World Roblox - Client Script
-- Handles UI, notifications, and chat command input

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ChatCommandEvent = Remotes:WaitForChild("ChatCommand")
local NotifyEvent = Remotes:WaitForChild("Notify")

-- Create notification UI
local function createNotificationUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "KPopWorldUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player.PlayerGui
	
	-- Notification container (top center)
	local notifContainer = Instance.new("Frame")
	notifContainer.Name = "NotificationContainer"
	notifContainer.Size = UDim2.new(0, 400, 0, 50)
	notifContainer.Position = UDim2.new(0.5, -200, 0, 20)
	notifContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	notifContainer.BackgroundTransparency = 0.2
	notifContainer.Visible = false
	notifContainer.Parent = screenGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = notifContainer
	
	local notifText = Instance.new("TextLabel")
	notifText.Name = "NotifText"
	notifText.Size = UDim2.new(1, -20, 1, 0)
	notifText.Position = UDim2.new(0, 10, 0, 0)
	notifText.BackgroundTransparency = 1
	notifText.Text = ""
	notifText.TextColor3 = Color3.new(1, 1, 1)
	notifText.TextScaled = true
	notifText.Font = Enum.Font.GothamBold
	notifText.Parent = notifContainer
	
	-- Build command input (bottom center)
	local inputContainer = Instance.new("Frame")
	inputContainer.Name = "InputContainer"
	inputContainer.Size = UDim2.new(0, 500, 0, 45)
	inputContainer.Position = UDim2.new(0.5, -250, 1, -70)
	inputContainer.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	inputContainer.BackgroundTransparency = 0.1
	inputContainer.Parent = screenGui
	
	local inputCorner = Instance.new("UICorner")
	inputCorner.CornerRadius = UDim.new(0, 10)
	inputCorner.Parent = inputContainer
	
	local buildIcon = Instance.new("TextLabel")
	buildIcon.Size = UDim2.new(0, 40, 1, 0)
	buildIcon.Position = UDim2.new(0, 5, 0, 0)
	buildIcon.BackgroundTransparency = 1
	buildIcon.Text = "🐾"
	buildIcon.TextScaled = true
	buildIcon.Parent = inputContainer
	
	local textBox = Instance.new("TextBox")
	textBox.Name = "CommandInput"
	textBox.Size = UDim2.new(1, -100, 1, -10)
	textBox.Position = UDim2.new(0, 45, 0, 5)
	textBox.BackgroundTransparency = 1
	textBox.Text = ""
	textBox.PlaceholderText = "What do you want to build? (tree, house, castle...)"
	textBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
	textBox.TextColor3 = Color3.new(1, 1, 1)
	textBox.TextScaled = true
	textBox.Font = Enum.Font.Gotham
	textBox.ClearTextOnFocus = true
	textBox.Parent = inputContainer
	
	local sendButton = Instance.new("TextButton")
	sendButton.Name = "SendButton"
	sendButton.Size = UDim2.new(0, 45, 0, 35)
	sendButton.Position = UDim2.new(1, -50, 0, 5)
	sendButton.BackgroundColor3 = Color3.fromRGB(255, 105, 180) -- Hot pink (K-Pop!)
	sendButton.Text = "✨"
	sendButton.TextScaled = true
	sendButton.Font = Enum.Font.GothamBold
	sendButton.Parent = inputContainer
	
	local sendCorner = Instance.new("UICorner")
	sendCorner.CornerRadius = UDim.new(0, 8)
	sendCorner.Parent = sendButton
	
	-- Help text
	local helpText = Instance.new("TextLabel")
	helpText.Size = UDim2.new(0, 500, 0, 20)
	helpText.Position = UDim2.new(0.5, -250, 1, -25)
	helpText.BackgroundTransparency = 1
	helpText.Text = "Or type !command in chat  •  Press B to toggle build bar"
	helpText.TextColor3 = Color3.fromRGB(150, 150, 150)
	helpText.TextScaled = true
	helpText.Font = Enum.Font.Gotham
	helpText.Parent = screenGui
	
	return {
		screenGui = screenGui,
		notifContainer = notifContainer,
		notifText = notifText,
		inputContainer = inputContainer,
		textBox = textBox,
		sendButton = sendButton,
	}
end

local UI = createNotificationUI()

-- Show notification
local function showNotification(message)
	UI.notifText.Text = message
	UI.notifContainer.Visible = true
	UI.notifContainer.BackgroundTransparency = 0.2
	
	-- Auto-hide after 4 seconds
	task.delay(4, function()
		local tween = TweenService:Create(
			UI.notifContainer,
			TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{BackgroundTransparency = 1}
		)
		tween:Play()
		tween.Completed:Connect(function()
			UI.notifContainer.Visible = false
			UI.notifContainer.BackgroundTransparency = 0.2
		end)
	end)
end

-- Send command
local function sendCommand()
	local text = UI.textBox.Text
	if text and text ~= "" then
		ChatCommandEvent:FireServer(text)
		UI.textBox.Text = ""
	end
end

-- Connect UI events
UI.sendButton.MouseButton1Click:Connect(sendCommand)
UI.textBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		sendCommand()
	end
end)

-- Toggle build bar with B key
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.B then
		UI.inputContainer.Visible = not UI.inputContainer.Visible
	end
end)

-- Listen for notifications from server
NotifyEvent.OnClientEvent:Connect(showNotification)

print("KPop World Client loaded! 🐾")
