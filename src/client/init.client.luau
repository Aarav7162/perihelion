--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Bootstrap = require(Shared:WaitForChild("Bootstrap"))

local LightingController = require(script:WaitForChild("LightingController"))
local BlackHoleController = require(script:WaitForChild("BlackHoleController"))
local DiegeticOverride = require(script:WaitForChild("DiegeticOverride"))

LightingController.ApplyBaseline()
BlackHoleController.SetChapterScale(1)
BlackHoleController.Start()
DiegeticOverride.Start()

print(string.format("[%s Client] Initialized (%s) — TTK Lighting, Acheron Skybox & Diegetic Override active", Bootstrap.PROJECT_NAME, Bootstrap.VERSION))
