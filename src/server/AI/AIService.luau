--!strict
-- Manages AI squad spawning, role assignment, noise propagation, and cleanup.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

local AIConfig = require(script.Parent:WaitForChild("AIConfig"))
local AIBehavior = require(script.Parent:WaitForChild("AIBehavior"))

local AIService = {}

local activeUnits: { AIBehavior.UnitHandle } = {}
local started = false

local function buildUnitRig(
	name: string,
	spawnCF: CFrame,
	faction: AIConfig.FactionType,
	profile: AIConfig.FactionProfile
): (Model, Humanoid, BasePart, BasePart, Attachment?, Attachment?, Beam?)
	local model = Instance.new("Model")
	model.Name = name

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Transparency = 1
	root.CanCollide = false
	root.CFrame = spawnCF
	root.Parent = model

	local torso = Instance.new("Part")
	torso.Name = "Torso"
	torso.Size = Vector3.new(2, 2.2, 1.1)
	torso.Color = profile.ArmorColor
	torso.Material = Enum.Material.Metal
	torso.CFrame = spawnCF
	torso.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.2, 1.2, 1.2)
	head.Color = Color3.fromRGB(28, 30, 34)
	head.Material = Enum.Material.SmoothPlastic
	head.CFrame = spawnCF * CFrame.new(0, 1.7, 0)
	head.Parent = model

	-- Glowing tactical visor slit
	local visor = Instance.new("Part")
	visor.Name = "Visor"
	visor.Size = Vector3.new(0.85, 0.22, 0.15)
	visor.Color = profile.VisorColor
	visor.Material = Enum.Material.Neon
	visor.CanCollide = false
	visor.CFrame = head.CFrame * CFrame.new(0, 0.05, -0.58)
	visor.Parent = model

	-- Rifle + tactical laser muzzle
	local rifle = Instance.new("Part")
	rifle.Name = "Weapon"
	rifle.Size = Vector3.new(0.22, 0.3, 2.6)
	rifle.Color = Color3.fromRGB(20, 22, 24)
	rifle.Material = Enum.Material.Metal
	rifle.CanCollide = false
	rifle.CFrame = torso.CFrame * CFrame.new(0.85, 0.25, -1.2)
	rifle.Parent = model

	local function weld(a: BasePart, b: BasePart)
		local wc = Instance.new("WeldConstraint")
		wc.Part0 = a
		wc.Part1 = b
		wc.Parent = a
	end

	weld(root, torso)
	weld(torso, head)
	weld(head, visor)
	weld(torso, rifle)

	local muzzleAtt: Attachment? = nil
	local endAtt: Attachment? = nil
	local beam: Beam? = nil

	if profile.HasLaser then
		local mAtt = Instance.new("Attachment")
		mAtt.Name = "MuzzleLaser"
		mAtt.Position = Vector3.new(0, 0.05, -1.35)
		mAtt.Parent = rifle

		local eAtt = Instance.new("Attachment")
		eAtt.Name = "LaserEnd"
		eAtt.Parent = Workspace.Terrain

		local b = Instance.new("Beam")
		b.Name = "TacticalLaser"
		b.Attachment0 = mAtt
		b.Attachment1 = eAtt
		b.Color = ColorSequence.new(profile.LaserColor)
		b.Width0 = 0.04
		b.Width1 = 0.04
		b.LightEmission = 1
		b.Transparency = NumberSequence.new(0.2)
		b.Enabled = false
		b.Parent = rifle

		muzzleAtt = mAtt
		endAtt = eAtt
		beam = b
	end

	local hum = Instance.new("Humanoid")
	hum.MaxHealth = profile.MaxHealth
	hum.Health = profile.MaxHealth
	hum.WalkSpeed = profile.WalkSpeed
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.Parent = model

	model.PrimaryPart = root
	model.Parent = Workspace

	return model, hum, root, head, muzzleAtt, endAtt, beam
end

function AIService.SpawnSquad(
	squadId: string,
	faction: AIConfig.FactionType,
	spawnPoints: { CFrame },
	coverNodes: { Vector3 },
	flankNodes: { Vector3 }
): { AIBehavior.UnitHandle }
	local profile = AIConfig.Factions[faction]
	local spawned: { AIBehavior.UnitHandle } = {}

	for i, cf in ipairs(spawnPoints) do
		local role: AIBehavior.SquadRole = if i % 2 == 0 then "Flanker" else "Suppressor"
		local model, hum, root, head, muzzleAtt, endAtt, beam =
			buildUnitRig(string.format("%s_%s_%d", faction, squadId, i), cf, faction, profile)

		local unit: AIBehavior.UnitHandle = {
			Model = model,
			Humanoid = hum,
			Root = root,
			Head = head,
			MuzzleAttachment = muzzleAtt,
			LaserEndAttachment = endAtt,
			LaserBeam = beam,
			Faction = faction,
			Profile = profile,
			Role = role,
			State = "Hold",
			HomePos = cf.Position,
			CoverNodes = coverNodes,
			FlankNodes = flankNodes,
			LastKnownTargetPos = nil,
			SuppressionLevel = 0,
			LastShotTime = 0,
			BurstRemaining = 0,
			LastHealth = profile.MaxHealth,
			Alive = true,
		}

		hum.Died:Connect(function()
			unit.Alive = false
			if beam then
				beam.Enabled = false
			end
			if endAtt then
				endAtt:Destroy()
			end
			Debris:AddItem(model, 8)
		end)

		table.insert(activeUnits, unit)
		table.insert(spawned, unit)
	end

	return spawned
end

function AIService.ClearAll(): ()
	for _, unit in ipairs(activeUnits) do
		if unit.LaserEndAttachment then
			unit.LaserEndAttachment:Destroy()
		end
		if unit.Model.Parent then
			unit.Model:Destroy()
		end
	end
	table.clear(activeUnits)
end

function AIService.Start(): ()
	if started then
		return
	end
	started = true

	local noiseEvent = Net.GetEvent("PlayerFiredNoise")
	noiseEvent.OnServerEvent:Connect(function(player: Player, isSuppressed: boolean)
		local char = player.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if not root then
			return
		end
		for _, unit in ipairs(activeUnits) do
			AIBehavior.NotifyNoise(unit, root.Position, isSuppressed == true)
		end
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for i = #activeUnits, 1, -1 do
			local unit = activeUnits[i]
			if not unit.Model.Parent then
				table.remove(activeUnits, i)
			else
				AIBehavior.Step(unit, dt, now)
			end
		end
	end)
end

return AIService
