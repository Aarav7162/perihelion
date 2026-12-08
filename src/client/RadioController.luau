--!strict
-- Minimal diegetic helmet radio transcript & Black Box notification display.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

local RadioController = {}

local textLabel: TextLabel? = nil
local headerLabel: TextLabel? = nil
local container: Frame? = nil
local hideToken = 0

local function ensureGui(): ()
	local player = Players.LocalPlayer
	if not player then
		return
	end
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("PERIHELION_RadioGui") then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PERIHELION_RadioGui"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10

	local frame = Instance.new("Frame")
	frame.Name = "CommsBar"
	frame.Size = UDim2.fromOffset(640, 88)
	frame.Position = UDim2.new(0.5, -320, 1, -124)
	frame.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	frame.BackgroundTransparency = 0.28
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 195, 110)
	stroke.Thickness = 1
	stroke.Transparency = 0.55
	stroke.Parent = frame

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.Size = UDim2.new(1, -24, 0, 22)
	header.Position = UDim2.fromOffset(12, 8)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.Code
	header.TextSize = 13
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(255, 200, 115)
	header.Parent = frame

	local body = Instance.new("TextLabel")
	body.Name = "Body"
	body.Size = UDim2.new(1, -24, 0, 50)
	body.Position = UDim2.fromOffset(12, 30)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.Gotham
	body.TextSize = 14
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextColor3 = Color3.fromRGB(228, 232, 236)
	body.Parent = frame

	gui.Parent = playerGui
	container = frame
	headerLabel = header
	textLabel = body
end

local function showMessage(headerText: string, bodyText: string, duration: number): ()
	ensureGui()
	if not container or not headerLabel or not textLabel then
		return
	end
	hideToken += 1
	local myToken = hideToken
	headerLabel.Text = headerText
	textLabel.Text = bodyText
	container.Visible = true

	task.delay(duration, function()
		if hideToken == myToken and container then
			container.Visible = false
		end
	end)
end

function RadioController.Start(): ()
	ensureGui()

	Net.GetEvent("RadioTransmission").OnClientEvent:Connect(function(payload: any)
		local header = string.format("%s  |  %s  |  %s", payload.Sender, payload.SubjectiveLabel, payload.UpperRingLabel)
		showMessage(header, payload.Text, payload.Duration or 7)
	end)

	Net.GetEvent("BlackBoxCollected").OnClientEvent:Connect(function(payload: any)
		local header = string.format("BLACK BOX RECOVERED  |  UNLOCKED: %s", payload.AttachmentId)
		showMessage(header, payload.Title .. " — " .. payload.LoreNote, 7)
	end)

	Net.GetEvent("ObjectiveUpdated").OnClientEvent:Connect(function(payload: any)
		showMessage("OBJECTIVE TELEMETRY", payload.Label, 5)
	end)
end

return RadioController
