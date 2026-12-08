--!strict
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))

local VerticalSliceHallway = require(script:WaitForChild("VerticalSliceHallway"))

-- Ensure server-level Lighting Technology is Future on boot.
Lighting.Technology = Enum.Technology.Future
Lighting.Ambient = VisualConfig.Lighting.Ambient
Lighting.OutdoorAmbient = VisualConfig.Lighting.OutdoorAmbient
Lighting.Brightness = VisualConfig.Lighting.Brightness

local hallway = VerticalSliceHallway.Build()
if hallway then
	Players.PlayerAdded:Connect(function(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			local root = character:WaitForChild("HumanoidRootPart", 5) :: BasePart?
			if root then
				-- Wait one physics step so default SpawnLocation placement finishes first.
				task.defer(function()
					character:PivotTo(VerticalSliceHallway.GetSpawnCFrame())
				end)
			end
		end)
	end)
end

print(string.format("[%s Server] Initialized (%s)", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
