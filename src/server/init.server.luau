--!strict
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))

-- Ensure server-level Lighting Technology is Future on boot.
Lighting.Technology = Enum.Technology.Future
Lighting.Ambient = VisualConfig.Lighting.Ambient
Lighting.OutdoorAmbient = VisualConfig.Lighting.OutdoorAmbient
Lighting.Brightness = VisualConfig.Lighting.Brightness

print(string.format("[%s Server] Initialized (%s)", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
