--!strict
-- Builds the 5 Seamless Wide-Linear Chapters of PERIHELION in Workspace.PERIHELION_Campaign,
-- complete with 3-route combat arenas, playable airlock/tram transitions, Black Boxes,
-- AI squads, Chapter III nonlinear objectives, and Chapter V ending choices.

local Workspace = game:GetService("Workspace")

local AIService = require(script.Parent:WaitForChild("AI"):WaitForChild("AIService"))
local BlackBoxService = require(script.Parent:WaitForChild("BlackBoxService"))
local ChapterService = require(script.Parent:WaitForChild("ChapterService"))

local CampaignBuilder = {}

CampaignBuilder.ENABLED = true

local BASE_ORIGIN = Vector3.new(0, 60, 0)

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	transparency: number?,
	reflectance: number?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Transparency = transparency or 0
	p.Reflectance = reflectance or 0
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function makeAirlockGate(
	parent: Instance,
	name: string,
	cf: CFrame,
	targetChapter: number,
	requireCh3Done: boolean?
): ()
	local gateModel = Instance.new("Model")
	gateModel.Name = name
	gateModel.Parent = parent

	-- Frame
	makePart(gateModel, "FrameL", Vector3.new(1.5, 12, 6), cf * CFrame.new(-6, 6, 0), Color3.fromRGB(30, 34, 40), Enum.Material.Metal)
	makePart(gateModel, "FrameR", Vector3.new(1.5, 12, 6), cf * CFrame.new(6, 6, 0), Color3.fromRGB(30, 34, 40), Enum.Material.Metal)
	makePart(gateModel, "FrameTop", Vector3.new(13.5, 2, 6), cf * CFrame.new(0, 12.5, 0), Color3.fromRGB(26, 30, 34), Enum.Material.Metal)

	local door = makePart(gateModel, "BlastDoor", Vector3.new(10.5, 11.5, 0.8), cf * CFrame.new(0, 5.75, 0), Color3.fromRGB(52, 58, 66), Enum.Material.DiamondPlate)

	local statusStrip = makePart(gateModel, "StatusLight", Vector3.new(3, 0.35, 0.35), cf * CFrame.new(0, 11.2, 0.7), Color3.fromRGB(255, 140, 40), Enum.Material.Neon)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Cycle Airlock -> CH-0" .. tostring(targetChapter)
	prompt.ObjectText = "Pressurized Sector Gate"
	prompt.HoldDuration = 0.75
	prompt.MaxActivationDistance = 11
	prompt.Parent = door

	local cycling = false
	prompt.Triggered:Connect(function(player)
		if cycling then
			return
		end
		if requireCh3Done and not ChapterService.AreChapter3ObjectivesComplete() then
			prompt.ObjectText = "LOCKED: Stabilize all 3 Ergosphere Relays first"
			return
		end
		cycling = true
		prompt.Enabled = false
		statusStrip.Color = Color3.fromRGB(70, 210, 255)
		ChapterService.SetChapter(targetChapter, player)
		task.wait(1.0)
		door.CanCollide = false
		door.Transparency = 0.75
		statusStrip.Color = Color3.fromRGB(80, 255, 140)
	end)
end

function CampaignBuilder.GetStartSpawnCFrame(): CFrame
	return CFrame.new(BASE_ORIGIN + Vector3.new(0, 4, 24), BASE_ORIGIN + Vector3.new(0, 4, -20))
end

function CampaignBuilder.Build(): Model?
	if not CampaignBuilder.ENABLED then
		return nil
	end

	local old = Workspace:FindFirstChild("PERIHELION_Campaign")
	if old then
		old:Destroy()
	end
	AIService.ClearAll()

	local root = Instance.new("Model")
	root.Name = "PERIHELION_Campaign"

	-- =========================================================================
	-- CHAPTER I: THE OUTER TETHER (Zero-G Industrial Drydock) [Z: +30 to -70]
	-- =========================================================================
	local ch1 = Instance.new("Model")
	ch1.Name = "Chapter1_OuterTether"
	ch1.Parent = root

	makePart(ch1, "DrydockDeck", Vector3.new(38, 1.5, 100), CFrame.new(BASE_ORIGIN + Vector3.new(0, -0.75, -20)), Color3.fromRGB(26, 28, 32), Enum.Material.DiamondPlate, 0, 0.12)
	-- Cargo containers (3 breach routes: center, left gantry, right vent)
	makePart(ch1, "CargoA", Vector3.new(6, 5, 14), CFrame.new(BASE_ORIGIN + Vector3.new(-8, 2.5, -10)), Color3.fromRGB(72, 54, 38), Enum.Material.CorrodedMetal)
	makePart(ch1, "CargoB", Vector3.new(6, 5, 14), CFrame.new(BASE_ORIGIN + Vector3.new(8, 2.5, -18)), Color3.fromRGB(40, 48, 56), Enum.Material.Metal)
	-- Elevated scaffolding catwalk
	makePart(ch1, "CatwalkL", Vector3.new(5, 0.6, 54), CFrame.new(BASE_ORIGIN + Vector3.new(-15, 8.5, -26)), Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
	makePart(ch1, "CatwalkRamp", Vector3.new(5, 0.6, 18), CFrame.new(BASE_ORIGIN + Vector3.new(-15, 4.2, 6)) * CFrame.Angles(math.rad(-26), 0, 0), Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
	-- Side maintenance crawlspace (right)
	makePart(ch1, "VentRoofR", Vector3.new(6, 0.6, 46), CFrame.new(BASE_ORIGIN + Vector3.new(15, 5, -24)), Color3.fromRGB(24, 26, 30), Enum.Material.Metal)
	-- Side Black Box alcove
	BlackBoxService.CreatePickup(ch1, CFrame.new(BASE_ORIGIN + Vector3.new(16, 1.2, -6)), {
		Id = "BB_CH1_01",
		Title = "Tether Stabilization Log #04",
		AttachmentId = "Suppressor_Tactical",
		LoreNote = "Tethers sheared 72 hours ago. Ergosphere drag is pulling Lazarus inward.",
	})

	makeAirlockGate(ch1, "Airlock_1_to_2", CFrame.new(BASE_ORIGIN + Vector3.new(0, 0, -70)), 2)

	-- =========================================================================
	-- CHAPTER II: THE ARBORETUM (Shattered Bio-Dome) [Z: -75 to -185]
	-- =========================================================================
	local ch2 = Instance.new("Model")
	ch2.Name = "Chapter2_Arboretum"
	ch2.Parent = root

	makePart(ch2, "BioDomeFloor", Vector3.new(56, 1.5, 110), CFrame.new(BASE_ORIGIN + Vector3.new(0, -0.75, -130)), Color3.fromRGB(24, 30, 26), Enum.Material.Concrete, 0, 0.08)
	-- Overgrown planters (cover)
	for _, zOff in ipairs({ -105, -130, -155 }) do
		makePart(ch2, "PlanterL_" .. tostring(zOff), Vector3.new(8, 3.2, 5), CFrame.new(BASE_ORIGIN + Vector3.new(-10, 1.6, zOff)), Color3.fromRGB(32, 48, 30), Enum.Material.Grass)
		makePart(ch2, "PlanterR_" .. tostring(zOff), Vector3.new(8, 3.2, 5), CFrame.new(BASE_ORIGIN + Vector3.new(10, 1.6, zOff)), Color3.fromRGB(32, 48, 30), Enum.Material.Grass)
	end
	-- Upper observation catwalk + lower vent route
	makePart(ch2, "BioCatwalk", Vector3.new(6, 0.6, 80), CFrame.new(BASE_ORIGIN + Vector3.new(-22, 9, -130)), Color3.fromRGB(38, 42, 46), Enum.Material.Metal)
	makePart(ch2, "BioRamp", Vector3.new(6, 0.6, 20), CFrame.new(BASE_ORIGIN + Vector3.new(-22, 4.5, -82)) * CFrame.Angles(math.rad(-26), 0, 0), Color3.fromRGB(38, 42, 46), Enum.Material.Metal)

	-- Amber accretion glow inside Bio-Dome
	local domeLightPart = makePart(ch2, "AmberLightNode", Vector3.new(1, 1, 1), CFrame.new(BASE_ORIGIN + Vector3.new(0, 16, -130)), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic, 1)
	local amberPL = Instance.new("PointLight")
	amberPL.Color = Color3.fromRGB(255, 165, 75)
	amberPL.Brightness = 2.6
	amberPL.Range = 75
	amberPL.Shadows = true
	amberPL.Parent = domeLightPart

	BlackBoxService.CreatePickup(ch2, CFrame.new(BASE_ORIGIN + Vector3.new(23, 1.2, -145)), {
		Id = "BB_CH2_01",
		Title = "Botanist Evacuation Memo",
		AttachmentId = "HoloSight_XR",
		LoreNote = "Sunlight died when the outer mirrors sheared. Only Acheron's amber glow remains.",
	})

	AIService.SpawnSquad("CH2_PMC", "Detachment", {
		CFrame.new(BASE_ORIGIN + Vector3.new(-8, 3, -138)),
		CFrame.new(BASE_ORIGIN + Vector3.new(8, 3, -142)),
		CFrame.new(BASE_ORIGIN + Vector3.new(0, 3, -158)),
	}, {
		BASE_ORIGIN + Vector3.new(-10, 2, -135),
		BASE_ORIGIN + Vector3.new(10, 2, -135),
	}, {
		BASE_ORIGIN + Vector3.new(-22, 10, -120),
	})

	makeAirlockGate(ch2, "Airlock_2_to_3", CFrame.new(BASE_ORIGIN + Vector3.new(0, 0, -185)), 3)

	-- =========================================================================
	-- CHAPTER III: THE ERGOSPHERE RING (3 Nonlinear Sub-Objectives) [Z: -190 to -300]
	-- =========================================================================
	local ch3 = Instance.new("Model")
	ch3.Name = "Chapter3_ErgosphereRing"
	ch3.Parent = root

	-- Curved-feel tilted deck wings
	makePart(ch3, "RingCenter", Vector3.new(34, 1.5, 110), CFrame.new(BASE_ORIGIN + Vector3.new(0, -0.75, -245)), Color3.fromRGB(28, 32, 38), Enum.Material.Metal)
	makePart(ch3, "CurvedWingL", Vector3.new(18, 1.2, 95), CFrame.new(BASE_ORIGIN + Vector3.new(-24, 3.2, -245)) * CFrame.Angles(0, 0, math.rad(-22)), Color3.fromRGB(34, 38, 46), Enum.Material.Metal)
	makePart(ch3, "CurvedWingR", Vector3.new(18, 1.2, 95), CFrame.new(BASE_ORIGIN + Vector3.new(24, 3.2, -245)) * CFrame.Angles(0, 0, math.rad(22)), Color3.fromRGB(34, 38, 46), Enum.Material.Metal)

	local relays = {
		{ key = "RelayAlpha", label = "Relay Alpha", pos = Vector3.new(-22, 5.5, -225) },
		{ key = "CoolantValve", label = "Coolant Valve", pos = Vector3.new(22, 5.5, -245) },
		{ key = "DataCore", label = "Quantum Data Core", pos = Vector3.new(0, 2.0, -270) },
	}
	for _, r in ipairs(relays) do
		local node = makePart(ch3, r.key, Vector3.new(2.4, 3.6, 2.4), CFrame.new(BASE_ORIGIN + r.pos), Color3.fromRGB(60, 190, 255), Enum.Material.Neon)
		local p = Instance.new("ProximityPrompt")
		p.ActionText = "Stabilize " .. r.label
		p.ObjectText = "Ergosphere Sub-Objective"
		p.HoldDuration = 0.8
		p.MaxActivationDistance = 10
		p.Parent = node
		p.Triggered:Connect(function(player)
			p.Enabled = false
			node.Color = Color3.fromRGB(70, 255, 130)
			ChapterService.CompleteChapter3Objective(r.key, player)
		end)
	end

	BlackBoxService.CreatePickup(ch3, CFrame.new(BASE_ORIGIN + Vector3.new(24, 5, -275)), {
		Id = "BB_CH3_01",
		Title = "Ergosphere Telemetry",
		AttachmentId = "AP_556_Rounds",
		LoreNote = "Time dilation factor crossed 180x. Upper ring comms are desyncing by days.",
	})

	AIService.SpawnSquad("CH3_ARCH", "Archivist", {
		CFrame.new(BASE_ORIGIN + Vector3.new(-10, 3, -240)),
		CFrame.new(BASE_ORIGIN + Vector3.new(10, 3, -255)),
	}, {
		BASE_ORIGIN + Vector3.new(0, 2, -250),
	}, {})

	makeAirlockGate(ch3, "Tram_3_to_4", CFrame.new(BASE_ORIGIN + Vector3.new(0, 0, -300)), 4, true)

	-- =========================================================================
	-- CHAPTER IV: THE ABYSSAL SPINE (Vertical Descent) [Z: -305 to -365, Y drops 60 -> 0]
	-- =========================================================================
	local ch4 = Instance.new("Model")
	ch4.Name = "Chapter4_AbyssalSpine"
	ch4.Parent = root

	-- Stepped vertical elevator descent platforms
	local steps = {
		{ y = 0, z = -315 },
		{ y = -15, z = -327 },
		{ y = -30, z = -339 },
		{ y = -45, z = -351 },
		{ y = -60, z = -363 },
	}
	for idx, st in ipairs(steps) do
		makePart(ch4, "SpineDeck_" .. tostring(idx), Vector3.new(30, 1.4, 16), CFrame.new(BASE_ORIGIN + Vector3.new(0, st.y, st.z)), Color3.fromRGB(28, 30, 35), Enum.Material.DiamondPlate)
		if idx < #steps then
			makePart(ch4, "SpineRamp_" .. tostring(idx), Vector3.new(8, 0.8, 22), CFrame.new(BASE_ORIGIN + Vector3.new(if idx % 2 == 0 then -8 else 8, st.y - 7.5, st.z - 6)) * CFrame.Angles(math.rad(-42), 0, 0), Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
		end
	end

	BlackBoxService.CreatePickup(ch4, CFrame.new(BASE_ORIGIN + Vector3.new(-12, -28.5, -339)), {
		Id = "BB_CH4_01",
		Title = "Upper Ring Distress Fragment",
		AttachmentId = "Laser_IR_Combo",
		LoreNote = "Four weeks have passed for Oversight-01. They fractured into warring factions.",
	})

	AIService.SpawnSquad("CH4_PMC", "Detachment", {
		CFrame.new(BASE_ORIGIN + Vector3.new(6, -27, -339)),
		CFrame.new(BASE_ORIGIN + Vector3.new(-6, -42, -351)),
	}, {
		BASE_ORIGIN + Vector3.new(0, -43, -351),
	}, {})

	makeAirlockGate(ch4, "Airlock_4_to_5", CFrame.new(BASE_ORIGIN + Vector3.new(0, -60, -372)), 5)

	-- =========================================================================
	-- CHAPTER V: THE PHOTON SPHERE (The Core & Climax Choice) [Z: -378 to -460, Y = -60]
	-- =========================================================================
	local ch5 = Instance.new("Model")
	ch5.Name = "Chapter5_PhotonSphere"
	ch5.Parent = root

	-- Floating spaghettifying debris stepping stones
	for i = 0, 5 do
		local zPos = -384 - i * 12
		local xOff = if i % 2 == 0 then -3 else 3
		makePart(
			ch5,
			"DebrisBridge_" .. tostring(i),
			Vector3.new(12, 1.2, 10),
			CFrame.new(BASE_ORIGIN + Vector3.new(xOff, -60 + (i % 3) * 1.2, zPos)) * CFrame.Angles(0, math.rad(i * 8), math.rad((i - 2) * 3)),
			Color3.fromRGB(34, 36, 42),
			Enum.Material.CorrodedMetal
		)
	end

	-- Core Climax Platform
	local coreY = -60
	local coreZ = -456
	makePart(ch5, "CorePlatform", Vector3.new(36, 1.5, 28), CFrame.new(BASE_ORIGIN + Vector3.new(0, coreY, coreZ)), Color3.fromRGB(22, 24, 30), Enum.Material.Metal)

	-- Choice A: Align Main Transmitter Array (Save Earth)
	local dishConsole = makePart(ch5, "TransmitterConsole", Vector3.new(3, 3.8, 2.2), CFrame.new(BASE_ORIGIN + Vector3.new(-9, coreY + 2.4, coreZ - 4)), Color3.fromRGB(70, 210, 255), Enum.Material.Neon)
	local alignPrompt = Instance.new("ProximityPrompt")
	alignPrompt.ActionText = "Align Transmitter Dish (Save Earth)"
	alignPrompt.ObjectText = "SACRIFICE: No time to reach escape pod"
	alignPrompt.HoldDuration = 1.2
	alignPrompt.MaxActivationDistance = 11
	alignPrompt.Parent = dishConsole
	alignPrompt.Triggered:Connect(function(player)
		ChapterService.TriggerEnding("AlignTransmitter", player)
	end)

	-- Choice B: Hijack Final Slingshot Capsule (Escape to Earth +40 Years)
	local podConsole = makePart(ch5, "SlingshotCapsule", Vector3.new(4.2, 4.6, 4.2), CFrame.new(BASE_ORIGIN + Vector3.new(9, coreY + 2.8, coreZ - 4)), Color3.fromRGB(255, 165, 55), Enum.Material.Neon)
	local escapePrompt = Instance.new("ProximityPrompt")
	escapePrompt.ActionText = "Hijack Slingshot Capsule (Escape)"
	escapePrompt.ObjectText = "SURVIVE: Return 40 years in Earth's future"
	escapePrompt.HoldDuration = 1.2
	escapePrompt.MaxActivationDistance = 11
	escapePrompt.Parent = podConsole
	escapePrompt.Triggered:Connect(function(player)
		ChapterService.TriggerEnding("HijackCapsule", player)
	end)

	root.Parent = Workspace
	return root
end

return CampaignBuilder
