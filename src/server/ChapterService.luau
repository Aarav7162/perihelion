--!strict
-- Manages 5-chapter progression, StreamingEnabled, playable airlock transitions,
-- Chapter III nonlinear sub-objectives, and Chapter V dual endings.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local ChapterConfig = require(Shared:WaitForChild("ChapterConfig"))
local Net = require(Shared:WaitForChild("Net"))

local RadioService = require(script.Parent:WaitForChild("RadioService"))

local ChapterService = {}

local currentChapter = 1
local chapter3Objectives: { [string]: boolean } = {
	RelayAlpha = false,
	CoolantValve = false,
	DataCore = false,
}
local endingTriggered = false

function ChapterService.ConfigureStreaming(): ()
	Workspace.StreamingEnabled = true
	pcall(function()
		Workspace.StreamingMinRadius = 128
		Workspace.StreamingTargetRadius = 384
	end)
end

function ChapterService.GetCurrentChapter(): number
	return currentChapter
end

function ChapterService.SetChapter(index: number, player: Player?): ()
	local clamped = math.clamp(index, 1, 5)
	currentChapter = clamped
	local info = ChapterConfig.Get(clamped)

	Net.GetEvent("ChapterChanged"):FireAllClients(info)
	Net.GetEvent("GravityZoneChanged"):FireAllClients(info.GravityMode)
	RadioService.PlayChapterLog(clamped, player)
end

function ChapterService.CompleteChapter3Objective(key: string, player: Player): boolean
	if chapter3Objectives[key] == nil then
		return false
	end
	chapter3Objectives[key] = true

	local doneCount = 0
	for _, done in pairs(chapter3Objectives) do
		if done then
			doneCount += 1
		end
	end

	Net.GetEvent("ObjectiveUpdated"):FireAllClients({
		Chapter = 3,
		Completed = doneCount,
		Total = 3,
		Label = string.format("ERGOSPHERE RELAYS (%d/3)", doneCount),
	})

	return doneCount == 3
end

function ChapterService.AreChapter3ObjectivesComplete(): boolean
	for _, done in pairs(chapter3Objectives) do
		if not done then
			return false
		end
	end
	return true
end

function ChapterService.TriggerEnding(choice: "AlignTransmitter" | "HijackCapsule", player: Player): ()
	if endingTriggered then
		return
	end
	endingTriggered = true
	Net.GetEvent("EndingChoice"):FireClient(player, choice)
end

function ChapterService.BindPlayer(player: Player): ()
	player.CharacterAdded:Connect(function()
		local info = ChapterConfig.Get(currentChapter)
		Net.GetEvent("ChapterChanged"):FireClient(player, info)
		Net.GetEvent("GravityZoneChanged"):FireClient(player, info.GravityMode)
	end)
end

function ChapterService.Start(): ()
	ChapterService.ConfigureStreaming()
	Players.PlayerAdded:Connect(ChapterService.BindPlayer)
	for _, p in ipairs(Players:GetPlayers()) do
		ChapterService.BindPlayer(p)
	end
end

return ChapterService
