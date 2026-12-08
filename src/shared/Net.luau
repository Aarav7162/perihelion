--!strict
-- Typed RemoteEvent / RemoteFunction registry for PERIHELION.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local FOLDER_NAME = "PERIHELION_Net"

local EVENT_NAMES = {
	"ChapterChanged",
	"RadioTransmission",
	"BlackBoxCollected",
	"GravityZoneChanged",
	"SuppressPlayer",
	"EndingChoice",
	"ObjectiveUpdated",
	"PlayerFiredNoise",
}

local function getOrCreateFolder(): Folder
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing and existing:IsA("Folder") then
			return existing
		end
		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
		for _, name in ipairs(EVENT_NAMES) do
			local ev = Instance.new("RemoteEvent")
			ev.Name = name
			ev.Parent = folder
		end
		return folder
	else
		return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
	end
end

function Net.GetEvent(name: string): RemoteEvent
	local folder = getOrCreateFolder()
	local ev = folder:WaitForChild(name)
	assert(ev:IsA("RemoteEvent"), "Expected RemoteEvent: " .. name)
	return ev
end

return Net
