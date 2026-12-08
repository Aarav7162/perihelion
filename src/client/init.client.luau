--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))

print(string.format("[%s Client] Initialized (%s)", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
