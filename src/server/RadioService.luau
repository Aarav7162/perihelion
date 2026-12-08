--!strict
-- Triggers relativistic time-dilation radio transmissions across Chapters I -> V.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local ChapterConfig = require(Shared:WaitForChild("ChapterConfig"))
local Net = require(Shared:WaitForChild("Net"))

export type RadioMessage = {
	Sender: string,
	Faction: string,
	SubjectiveLabel: string,
	UpperRingLabel: string,
	Text: string,
	Distortion: number,
	Duration: number,
}

local RadioService = {}

local CHAPTER_LOGS: { [number]: { RadioMessage } } = {
	[1] = {
		{
			Sender = "OVERSIGHT-01 (UPPER RING)",
			Faction = "STRANDED SQUAD",
			SubjectiveLabel = "SUBJ 00:04",
			UpperRingLabel = "RING T+00h 04m",
			Text = "Vanguard-1, we read you loud and clear! Hold the outer drydock—we've sealed the observation ring and we're waiting on your signal.",
			Distortion = 0.08,
			Duration = 7,
		},
	},
	[2] = {
		{
			Sender = "OVERSIGHT-01 (UPPER RING)",
			Faction = "STRANDED SQUAD",
			SubjectiveLabel = "SUBJ 00:11",
			UpperRingLabel = "RING T+02h 18m",
			Text = "Vanguard, where are you? Power just died on Ring-1. Two hours up here and the Detachment is cutting through the bulkhead.",
			Distortion = 0.22,
			Duration = 7,
		},
	},
	[3] = {
		{
			Sender = "DR. VANCE (ARCHIVISTS)",
			Faction = "THE ARCHIVISTS",
			SubjectiveLabel = "SUBJ 00:24",
			UpperRingLabel = "RING T+3d 14h",
			Text = "Do not let the Detachment blow the docking clamps. Stabilize all three ergosphere relays—Earth needs the quantum-gravity telemetry!",
			Distortion = 0.35,
			Duration = 8,
		},
	},
	[4] = {
		{
			Sender = "OVERSIGHT-01 (UPPER RING)",
			Faction = "FRACTURED SURVIVORS",
			SubjectiveLabel = "SUBJ 00:34",
			UpperRingLabel = "RING T+28d 06h (4 WEEKS)",
			Text = "...ten minutes for you? It's been FOUR WEEKS up here! Food ran out ten days ago. Half the squad joined the Detachment. You left us to die—",
			Distortion = 0.68,
			Duration = 9,
		},
	},
	[5] = {
		{
			Sender = "LAZARUS CORE AI // ACH-09",
			Faction = "STATION TELEMETRY",
			SubjectiveLabel = "SUBJ 05:54",
			UpperRingLabel = "EARTH T+40y 112d",
			Text = "Photon sphere breach imminent. Align the main transmitter array to beam the equation—or take the final slingshot capsule. Forty years await outside.",
			Distortion = 0.85,
			Duration = 9,
		},
	},
}

function RadioService.PlayChapterLog(chapterIndex: number, targetPlayer: Player?): ()
	local logs = CHAPTER_LOGS[chapterIndex]
	if not logs then
		return
	end
	local ev = Net.GetEvent("RadioTransmission")
	local info = ChapterConfig.Get(chapterIndex)

	task.spawn(function()
		for _, msg in ipairs(logs) do
			local payload = {
				Sender = msg.Sender,
				Faction = msg.Faction,
				SubjectiveLabel = msg.SubjectiveLabel,
				UpperRingLabel = info.UpperRingElapsedLabel,
				Text = msg.Text,
				Distortion = msg.Distortion,
				Duration = msg.Duration,
			}
			if targetPlayer then
				ev:FireClient(targetPlayer, payload)
			else
				ev:FireAllClients(payload)
			end
			task.wait(msg.Duration + 0.5)
		end
	end)
end

return RadioService
