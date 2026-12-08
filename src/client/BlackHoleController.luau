--!strict
-- Renders and animates Acheron (Event Horizon, Accretion Disk, Gravitational Lensing Halo)
-- as a distant skybox-locked rig behind all station geometry.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))

local BlackHoleController = {}

local rigModel: Model? = nil
local horizonPart: Part? = nil
local innerDisk: Part? = nil
local outerDisk: Part? = nil
local lensingHalo: Part? = nil

local currentScale = 1.0
local spinAngle = 0
local renderConnection: RBXScriptConnection? = nil

local DISK_TILT = CFrame.Angles(math.rad(14), 0, math.rad(-10))
local HALO_TILT = CFrame.Angles(math.rad(14), 0, math.rad(-10)) * CFrame.Angles(math.rad(90), 0, 0)

local function makeSkyboxPart(name: string, shape: Enum.PartType, color: Color3, material: Enum.Material, transparency: number): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Color = color
	part.Material = material
	part.Transparency = transparency
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
	part.Archivable = false
	return part
end

local function applyScale(scale: number): ()
	local base = VisualConfig.BlackHole.BaseRadius * scale

	if horizonPart then
		horizonPart.Size = Vector3.new(base * 2, base * 2, base * 2)
	end
	if innerDisk then
		innerDisk.Size = Vector3.new(base * 0.04, base * 4.4, base * 4.4)
	end
	if outerDisk then
		outerDisk.Size = Vector3.new(base * 0.02, base * 7.2, base * 7.2)
	end
	if lensingHalo then
		lensingHalo.Size = Vector3.new(base * 0.03, base * 2.55, base * 2.55)
	end
end

function BlackHoleController.SetChapterScale(chapterIndex: number): ()
	local scale = VisualConfig.BlackHole.ChapterScale[chapterIndex] or 1.0
	currentScale = scale
	applyScale(scale)
end

function BlackHoleController.Start(): ()
	if rigModel then
		return
	end

	local model = Instance.new("Model")
	model.Name = "PERIHELION_AcheronSkybox"
	model.Archivable = false

	-- 1. Pure black Event Horizon (absorbs all light, zero shading)
	local horizon = makeSkyboxPart("EventHorizon", Enum.PartType.Ball, Color3.new(0, 0, 0), Enum.Material.Neon, 0)
	horizon.Parent = model

	-- 2. White-gold inner photon ring / accretion disk
	local inner = makeSkyboxPart("InnerAccretionDisk", Enum.PartType.Cylinder, Color3.fromRGB(255, 226, 170), Enum.Material.Neon, 0.08)
	inner.Parent = model

	-- 3. Deep amber outer accretion disk
	local outer = makeSkyboxPart("OuterAccretionDisk", Enum.PartType.Cylinder, Color3.fromRGB(215, 118, 35), Enum.Material.ForceField, 0.25)
	outer.Parent = model

	-- 4. Vertical gravitational lensing halo
	local halo = makeSkyboxPart("GravitationalLensingHalo", Enum.PartType.Cylinder, Color3.fromRGB(255, 195, 115), Enum.Material.Neon, 0.22)
	halo.Parent = model

	model.Parent = Workspace

	rigModel = model
	horizonPart = horizon
	innerDisk = inner
	outerDisk = outer
	lensingHalo = halo

	applyScale(currentScale)

	local offset = VisualConfig.BlackHole.Direction * VisualConfig.BlackHole.Distance
	local cylinderAlign = CFrame.Angles(0, 0, math.rad(90))

	renderConnection = RunService.RenderStepped:Connect(function(dt: number)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end

		spinAngle = (spinAngle + dt * 0.045) % (math.pi * 2)
		local center = camera.CFrame.Position + offset
		local centerCF = CFrame.new(center)

		if horizonPart then
			horizonPart.CFrame = centerCF
		end
		if innerDisk then
			innerDisk.CFrame = centerCF * DISK_TILT * CFrame.Angles(0, spinAngle, 0) * cylinderAlign
		end
		if outerDisk then
			outerDisk.CFrame = centerCF * DISK_TILT * CFrame.Angles(0, -spinAngle * 0.6, 0) * cylinderAlign
		end
		if lensingHalo then
			lensingHalo.CFrame = centerCF * HALO_TILT * CFrame.Angles(0, spinAngle * 0.3, 0) * cylinderAlign
		end
	end)
end

function BlackHoleController.Stop(): ()
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if rigModel then
		rigModel:Destroy()
		rigModel = nil
	end
	horizonPart = nil
	innerDisk = nil
	outerDisk = nil
	lensingHalo = nil
end

return BlackHoleController
