--!strict
-- Renders the Chapter V climax epilogue overlay (AlignTransmitter vs HijackCapsule).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

local EndingController = {}

local function showEpilogue(choice: string): ()
	local player = Players.LocalPlayer
	if not player then
		return
	end
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "PERIHELION_EndingGui"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(4, 5, 8)
	bg.BackgroundTransparency = 0.08
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0.8, 0, 0, 56)
	title.Position = UDim2.new(0.1, 0, 0.34, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 36
	title.TextColor3 = Color3.fromRGB(255, 215, 150)

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(0.7, 0, 0, 120)
	body.Position = UDim2.new(0.15, 0, 0.44, 0)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.Code
	body.TextSize = 18
	body.TextWrapped = true
	body.TextColor3 = Color3.fromRGB(210, 216, 224)

	if choice == "AlignTransmitter" then
		title.Text = "PERIHELION // ENDING A: SIGNAL TRANSMITTED"
		body.Text = "You held the transmitter array aligned as Project Lazarus crossed the photon sphere.\nThe quantum-gravity equation reached Earth. Billions will survive.\n\nVanguard-1: Signal Lost."
	else
		title.Text = "PERIHELION // ENDING B: SLINGSHOT ESCAPE"
		body.Text = "You hijacked the final slingshot capsule and broke free of Acheron's ergosphere.\nYour mission lasted 6 hours.\n\nOutside, 40 years have passed on Earth."
	end

	title.Parent = bg
	body.Parent = bg
	gui.Parent = playerGui
end

function EndingController.Start(): ()
	Net.GetEvent("EndingChoice").OnClientEvent:Connect(function(choice: string)
		showEpilogue(choice)
	end)
end

return EndingController
