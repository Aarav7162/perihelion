--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))
local Net = require(Shared:WaitForChild("Net"))

local AIService = require(script:WaitForChild("AI"):WaitForChild("AIService"))
local ChapterService = require(script:WaitForChild("ChapterService"))
local CampaignBuilder = require(script:WaitForChild("CampaignBuilder"))
local VerticalSliceHallway = require(script:WaitForChild("VerticalSliceHallway"))

-- Ensure Net folder & RemoteEvents exist before clients connect
Net.GetEvent("ChapterChanged")

-- Ensure server-level Lighting Technology is Future on boot
Lighting.Technology = Enum.Technology.Future
Lighting.Ambient = VisualConfig.Lighting.Ambient
Lighting.OutdoorAmbient = VisualConfig.Lighting.OutdoorAmbient
Lighting.Brightness = VisualConfig.Lighting.Brightness

ChapterService.Start()
AIService.Start()

local campaign = CampaignBuilder.Build()
local hallway = if not campaign then VerticalSliceHallway.Build() else nil

Players.PlayerAdded:Connect(function(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 5) :: BasePart?
		if root then
			task.defer(function()
				if campaign then
					character:PivotTo(CampaignBuilder.GetStartSpawnCFrame())
				elseif hallway then
					character:PivotTo(VerticalSliceHallway.GetSpawnCFrame())
				end
			end)
		end
	end)
end)

print(string.format("[%s Server] Initialized (%s) — 5-Chapter Campaign, AI & Time-Dilation active", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
