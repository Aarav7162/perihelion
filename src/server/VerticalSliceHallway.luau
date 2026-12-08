--!strict
-- Builds the Phase 2 ("TTK" Vertical Slice) dark industrial observation hallway
-- oriented directly toward Acheron so golden-white accretion light slices through
-- reinforced viewport mullions onto high-contrast wet/matte metal surfaces.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))

local VerticalSliceHallway = {}

VerticalSliceHallway.ENABLED = false -- Superseded by CampaignBuilder 5-chapter world

local HALLWAY_LENGTH = 84
local HALLWAY_WIDTH = 22
local HALLWAY_HEIGHT = 14
local ORIGIN = Vector3.new(0, 60, 0) -- Elevated clear of Baseplate / XSF_TestMap

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material,
	reflectance: number?,
	transparency: number?,
	castShadow: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Reflectance = reflectance or 0
	part.Transparency = transparency or 0
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CastShadow = if castShadow ~= nil then castShadow else true
	part.Parent = parent
	return part
end

function VerticalSliceHallway.GetSpawnCFrame(): CFrame
	-- Face directly toward Acheron's direction from the rear airlock end of the hallway.
	local dir = VisualConfig.BlackHole.Direction
	local flatForward = Vector3.new(dir.X, 0, dir.Z).Unit
	local center = ORIGIN + Vector3.new(0, 3.5, 0) - flatForward * (HALLWAY_LENGTH * 0.36)
	return CFrame.lookAt(center, center + flatForward)
end

function VerticalSliceHallway.Build(): Model?
	if not VerticalSliceHallway.ENABLED then
		return nil
	end

	local existing = Workspace:FindFirstChild("PERIHELION_VerticalSlice")
	if existing then
		existing:Destroy()
	end

	local dir = VisualConfig.BlackHole.Direction
	local flatForward = Vector3.new(dir.X, 0, dir.Z).Unit
	local rootCF = CFrame.lookAt(ORIGIN, ORIGIN + flatForward)

	local model = Instance.new("Model")
	model.Name = "PERIHELION_VerticalSlice"

	-- 1. Main matte dark titanium floor + wet reflective metal walkway & condensation puddles
	makePart(
		model,
		"FloorBase",
		Vector3.new(HALLWAY_WIDTH, 1, HALLWAY_LENGTH),
		rootCF * CFrame.new(0, -0.5, 0),
		Color3.fromRGB(22, 24, 28),
		Enum.Material.Metal,
		0.05
	)

	-- Center industrial grate strip (roughness contrast)
	makePart(
		model,
		"CenterGrate",
		Vector3.new(8, 0.12, HALLWAY_LENGTH - 6),
		rootCF * CFrame.new(0, 0.06, 0),
		Color3.fromRGB(36, 40, 46),
		Enum.Material.DiamondPlate,
		0.18
	)

	-- Wet/oily reflective floor puddles catching accretion & emergency lights
	local puddleOffsets = {
		Vector3.new(-3.2, 0.03, -8),
		Vector3.new(2.8, 0.03, -20),
		Vector3.new(-1.5, 0.03, -28),
		Vector3.new(4.1, 0.03, 6),
	}
	for i, offset in ipairs(puddleOffsets) do
		makePart(
			model,
			"WetPuddle_" .. tostring(i),
			Vector3.new(4.5 + (i % 2) * 2, 0.04, 6.5),
			rootCF * CFrame.new(offset) * CFrame.Angles(0, math.rad(i * 18), 0),
			Color3.fromRGB(12, 14, 18),
			Enum.Material.Glass,
			0.65,
			0.25,
			false
		)
	end

	-- 2. Side bulkheads & ceiling (enclosed so interior stays near-black except key shafts)
	makePart(
		model,
		"WallLeft",
		Vector3.new(1.2, HALLWAY_HEIGHT, HALLWAY_LENGTH),
		rootCF * CFrame.new(-HALLWAY_WIDTH * 0.5 - 0.6, HALLWAY_HEIGHT * 0.5, 0),
		Color3.fromRGB(26, 28, 33),
		Enum.Material.Metal,
		0.08
	)
	makePart(
		model,
		"WallRight",
		Vector3.new(1.2, HALLWAY_HEIGHT, HALLWAY_LENGTH),
		rootCF * CFrame.new(HALLWAY_WIDTH * 0.5 + 0.6, HALLWAY_HEIGHT * 0.5, 0),
		Color3.fromRGB(26, 28, 33),
		Enum.Material.Metal,
		0.08
	)
	makePart(
		model,
		"Ceiling",
		Vector3.new(HALLWAY_WIDTH + 2.4, 1.2, HALLWAY_LENGTH),
		rootCF * CFrame.new(0, HALLWAY_HEIGHT + 0.6, 0),
		Color3.fromRGB(18, 20, 24),
		Enum.Material.Metal,
		0.05
	)
	makePart(
		model,
		"RearBulkhead",
		Vector3.new(HALLWAY_WIDTH + 2.4, HALLWAY_HEIGHT + 1.2, 1.2),
		rootCF * CFrame.new(0, HALLWAY_HEIGHT * 0.5, HALLWAY_LENGTH * 0.5 + 0.6),
		Color3.fromRGB(24, 26, 30),
		Enum.Material.Metal,
		0.08
	)

	-- 3. Structural ribs & overhead cable conduits for deep shadow casting
	for z = -30, 30, 12 do
		-- Left & right vertical ribs
		makePart(
			model,
			"RibL_" .. tostring(z),
			Vector3.new(1.1, HALLWAY_HEIGHT, 1.4),
			rootCF * CFrame.new(-HALLWAY_WIDTH * 0.5 + 0.55, HALLWAY_HEIGHT * 0.5, z),
			Color3.fromRGB(34, 38, 44),
			Enum.Material.CorrodedMetal,
			0.1
		)
		makePart(
			model,
			"RibR_" .. tostring(z),
			Vector3.new(1.1, HALLWAY_HEIGHT, 1.4),
			rootCF * CFrame.new(HALLWAY_WIDTH * 0.5 - 0.55, HALLWAY_HEIGHT * 0.5, z),
			Color3.fromRGB(34, 38, 44),
			Enum.Material.CorrodedMetal,
			0.1
		)
		-- Overhead beam
		makePart(
			model,
			"BeamTop_" .. tostring(z),
			Vector3.new(HALLWAY_WIDTH, 1.1, 1.4),
			rootCF * CFrame.new(0, HALLWAY_HEIGHT - 0.55, z),
			Color3.fromRGB(28, 31, 36),
			Enum.Material.Metal,
			0.12
		)
	end

	-- 4. Reinforced Observation Viewport at the front (-Z in lookAt space) framing Acheron
	local frontZ = -HALLWAY_LENGTH * 0.5
	-- Lower sill
	makePart(
		model,
		"ViewportSill",
		Vector3.new(HALLWAY_WIDTH, 2.6, 1.4),
		rootCF * CFrame.new(0, 1.3, frontZ),
		Color3.fromRGB(25, 28, 32),
		Enum.Material.Metal,
		0.1
	)
	-- Upper header
	makePart(
		model,
		"ViewportHeader",
		Vector3.new(HALLWAY_WIDTH, 2.2, 1.4),
		rootCF * CFrame.new(0, HALLWAY_HEIGHT - 1.1, frontZ),
		Color3.fromRGB(25, 28, 32),
		Enum.Material.Metal,
		0.1
	)
	-- Heavy vertical blast mullions (cast dramatic shadow bars across the floor)
	for _, xOffset in ipairs({ -5.5, 5.5 }) do
		makePart(
			model,
			"ViewportMullion_" .. tostring(xOffset),
			Vector3.new(0.9, HALLWAY_HEIGHT - 4.8, 1.6),
			rootCF * CFrame.new(xOffset, HALLWAY_HEIGHT * 0.5 + 0.2, frontZ),
			Color3.fromRGB(20, 22, 26),
			Enum.Material.Metal,
			0.15
		)
	end
	-- Armored viewport glass
	makePart(
		model,
		"ViewportGlass",
		Vector3.new(HALLWAY_WIDTH - 1, HALLWAY_HEIGHT - 4.8, 0.2),
		rootCF * CFrame.new(0, HALLWAY_HEIGHT * 0.5 + 0.2, frontZ),
		Color3.fromRGB(180, 200, 215),
		Enum.Material.Glass,
		0.2,
		0.82,
		false
	)

	-- 5. Accretion Disk Key Light Shaft (shining from Acheron inward through the viewport)
	local keyEmitter = makePart(
		model,
		"AccretionKeyEmitter",
		Vector3.new(1, 1, 1),
		rootCF * CFrame.new(0, HALLWAY_HEIGHT * 0.68, frontZ - 14),
		Color3.new(0, 0, 0),
		Enum.Material.SmoothPlastic,
		0,
		1,
		false
	)
	local keySpot = Instance.new("SpotLight")
	keySpot.Name = "AccretionShaft"
	keySpot.Color = Color3.fromRGB(255, 222, 175)
	keySpot.Brightness = 7.5
	keySpot.Range = 110
	keySpot.Angle = 72
	keySpot.Face = Enum.NormalId.Back -- Points along +Z in rootCF (inward down the hallway)
	keySpot.Shadows = true
	keySpot.Parent = keyEmitter

	-- 6. Cold Cyan & Red Emergency Accent Lights (capped shadow-casters)
	local accents = {
		{ pos = Vector3.new(-9.8, 10.5, 20), color = Color3.fromRGB(70, 200, 255), shadows = true, brightness = 1.6 },
		{ pos = Vector3.new(9.8, 10.5, -4), color = Color3.fromRGB(255, 55, 45), shadows = true, brightness = 1.8 },
		{ pos = Vector3.new(-9.8, 10.5, -22), color = Color3.fromRGB(70, 200, 255), shadows = false, brightness = 1.1 },
	}
	for i, acc in ipairs(accents) do
		local strip = makePart(
			model,
			"EmergencyStrip_" .. tostring(i),
			Vector3.new(0.18, 0.22, 3.2),
			rootCF * CFrame.new(acc.pos),
			acc.color,
			Enum.Material.Neon,
			0,
			0,
			false
		)
		local pl = Instance.new("PointLight")
		pl.Color = acc.color
		pl.Brightness = acc.brightness
		pl.Range = 24
		pl.Shadows = acc.shadows
		pl.Parent = strip
	end

	-- 7. Tactical cover crates & shootable glass divider for ballistics testing
	makePart(
		model,
		"TacticalCrate_L",
		Vector3.new(3.2, 3.4, 2.4),
		rootCF * CFrame.new(-4.8, 1.7, -8) * CFrame.Angles(0, math.rad(12), 0),
		Color3.fromRGB(48, 52, 56),
		Enum.Material.Metal,
		0.08
	)
	makePart(
		model,
		"TacticalCrate_R",
		Vector3.new(2.6, 2.2, 2.6),
		rootCF * CFrame.new(5.2, 1.1, -18) * CFrame.Angles(0, math.rad(-18), 0),
		Color3.fromRGB(65, 58, 46),
		Enum.Material.CorrodedMetal,
		0.05
	)

	model.Parent = Workspace
	return model
end

return VerticalSliceHallway
