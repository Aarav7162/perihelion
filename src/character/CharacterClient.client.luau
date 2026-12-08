--!strict
-- Runs inside StarterCharacterScripts on each spawn to activate ZeroGController.

local ZeroGController = require(script.Parent:WaitForChild("ZeroGController"))

local character = script.Parent.Parent
if character and character:IsA("Model") then
	ZeroGController.Start(character)
end
