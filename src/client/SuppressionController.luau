--!strict
-- Visceral incoming-fire suppression & hit feedback (edge vignette pulse + camera flinch).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

local SuppressionController = {}

local suppressionLevel = 0
local stroke: UIStroke? = nil

local function ensureGui(): ()
	local player = Players.LocalPlayer
	if not player then
		return
	end
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("PERIHELION_SuppressionGui") then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PERIHELION_SuppressionGui"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -4

	local frame = Instance.new("Frame")
	frame.Name = "SuppressionVignette"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(165, 22, 18)
	s.Thickness = 48
	s.Transparency = 1
	s.Parent = frame

	gui.Parent = playerGui
	stroke = s
end

function SuppressionController.Start(): ()
	ensureGui()

	Net.GetEvent("SuppressPlayer").OnClientEvent:Connect(function(intensity: number)
		suppressionLevel = math.min(1, suppressionLevel + (intensity or 0.4))
		local camera = Workspace.CurrentCamera
		if camera then
			local flinch = math.rad(1.8 * (intensity or 0.5))
			camera.CFrame = camera.CFrame * CFrame.Angles(flinch, (math.random() - 0.5) * flinch, 0)
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		if suppressionLevel > 0 then
			suppressionLevel = math.max(0, suppressionLevel - dt * 1.4)
		end
		if stroke then
			stroke.Transparency = 1 - suppressionLevel * 0.65
		end
	end)
end

return SuppressionController
