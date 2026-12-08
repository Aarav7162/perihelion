--!strict
-- Manages optional side-airlock Black Box pickups (lore logs + XSF attachment unlocks).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

export type BlackBoxReward = {
	Id: string,
	Title: string,
	AttachmentId: string,
	LoreNote: string,
}

local BlackBoxService = {}

local collectedByPlayer: { [Player]: { [string]: boolean } } = {}

function BlackBoxService.CreatePickup(parent: Instance, cframe: CFrame, reward: BlackBoxReward): Part
	local box = Instance.new("Part")
	box.Name = "BlackBox_" .. reward.Id
	box.Size = Vector3.new(1.4, 0.9, 1.0)
	box.CFrame = cframe
	box.Color = Color3.fromRGB(210, 130, 25)
	box.Material = Enum.Material.Metal
	box.Anchored = true
	box.Parent = parent

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 165, 40)
	light.Brightness = 1.4
	light.Range = 10
	light.Shadows = false
	light.Parent = box

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Recover Black Box"
	prompt.ObjectText = reward.Title .. " [" .. reward.AttachmentId .. "]"
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = 9
	prompt.Parent = box

	prompt.Triggered:Connect(function(player: Player)
		local map = collectedByPlayer[player]
		if not map then
			map = {}
			collectedByPlayer[player] = map
		end
		if map[reward.Id] then
			return
		end
		map[reward.Id] = true

		-- Tag player attribute for XSF / loadout integration
		player:SetAttribute("Unlocked_" .. reward.AttachmentId, true)

		Net.GetEvent("BlackBoxCollected"):FireClient(player, {
			Id = reward.Id,
			Title = reward.Title,
			AttachmentId = reward.AttachmentId,
			LoreNote = reward.LoreNote,
		})

		box.Color = Color3.fromRGB(45, 55, 50)
		light.Enabled = false
		prompt.Enabled = false
	end)

	return box
end

return BlackBoxService
