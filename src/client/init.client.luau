--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))
local Net = require(Shared:WaitForChild("Net"))

local LightingController = require(script:WaitForChild("LightingController"))
local BlackHoleController = require(script:WaitForChild("BlackHoleController"))
local BodycamController = require(script:WaitForChild("BodycamController"))
local DiegeticOverride = require(script:WaitForChild("DiegeticOverride"))
local RadioController = require(script:WaitForChild("RadioController"))
local SuppressionController = require(script:WaitForChild("SuppressionController"))
local EndingController = require(script:WaitForChild("EndingController"))

LightingController.ApplyBaseline()
BlackHoleController.SetChapterScale(1)
BlackHoleController.Start()
BodycamController.Start()
DiegeticOverride.Start()
RadioController.Start()
SuppressionController.Start()
EndingController.Start()

Net.GetEvent("ChapterChanged").OnClientEvent:Connect(function(info: any)
	BlackHoleController.SetChapterScale(info.Index)
	BodycamController.SetChapterTag(info.Code, info.UpperRingElapsedLabel)
end)

-- Notify server AI when player fires
local noiseEvent = Net.GetEvent("PlayerFiredNoise")
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		noiseEvent:FireServer(false)
	end
end)

print(string.format("[%s Client] Initialized (%s) — All Phase 2-5 systems active", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
