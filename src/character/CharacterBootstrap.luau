--!strict
-- Connects CharacterBootstrap to ZeroGController for Chapter I/III/V gravity zones.

local ZeroGController = require(script.Parent:WaitForChild("ZeroGController"))

local CharacterBootstrap = {}

local character = script.Parent.Parent
if character and character:IsA("Model") then
	ZeroGController.Start(character)
end

return CharacterBootstrap
