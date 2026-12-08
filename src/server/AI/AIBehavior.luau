--!strict
-- Tactical AI state machine: Hold -> Alert -> Engage / Suppress / Flank / TakeCover / Pinned.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))
local AIConfig = require(script.Parent:WaitForChild("AIConfig"))

export type AIState = "Hold" | "Alert" | "Engage" | "Suppress" | "Flank" | "TakeCover" | "Pinned"
export type SquadRole = "Suppressor" | "Flanker"

export type UnitHandle = {
	Model: Model,
	Humanoid: Humanoid,
	Root: BasePart,
	Head: BasePart,
	MuzzleAttachment: Attachment?,
	LaserEndAttachment: Attachment?,
	LaserBeam: Beam?,
	Faction: AIConfig.FactionType,
	Profile: AIConfig.FactionProfile,
	Role: SquadRole,
	State: AIState,
	HomePos: Vector3,
	CoverNodes: { Vector3 },
	FlankNodes: { Vector3 },
	LastKnownTargetPos: Vector3?,
	SuppressionLevel: number,
	LastShotTime: number,
	BurstRemaining: number,
	LastHealth: number,
	Alive: boolean,
}

local AIBehavior = {}

local suppressEvent: RemoteEvent? = nil
local function getSuppressEvent(): RemoteEvent
	if not suppressEvent then
		suppressEvent = Net.GetEvent("SuppressPlayer")
	end
	return suppressEvent :: RemoteEvent
end

local function makeRayParams(ignoreModel: Model): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ignoreModel }
	params.IgnoreWater = true
	return params
end

local function getNearestLivingPlayer(): (Player?, BasePart?, Humanoid?)
	local bestPlayer: Player? = nil
	local bestRoot: BasePart? = nil
	local bestHum: Humanoid? = nil
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hum and root and hum.Health > 0 then
				bestPlayer = p
				bestRoot = root
				bestHum = hum
				break
			end
		end
	end
	return bestPlayer, bestRoot, bestHum
end

local function hasLineOfSight(unit: UnitHandle, targetPos: Vector3, targetChar: Model): boolean
	local origin = unit.Head.Position
	local delta = targetPos - origin
	local params = makeRayParams(unit.Model)
	local result = Workspace:Raycast(origin, delta, params)
	if not result then
		return true
	end
	return result.Instance:IsDescendantOf(targetChar)
end

local function pickBestCover(unit: UnitHandle, threatPos: Vector3): Vector3?
	local bestPos: Vector3? = nil
	local bestDist = math.huge
	for _, node in ipairs(unit.CoverNodes) do
		local distToUnit = (node - unit.Root.Position).Magnitude
		-- Prefer cover slightly away from threat
		local awayDot = (node - threatPos).Unit:Dot((unit.Root.Position - threatPos).Unit)
		if awayDot > 0.1 and distToUnit < bestDist then
			bestDist = distToUnit
			bestPos = node
		end
	end
	return bestPos
end

local function updateLaser(unit: UnitHandle, aimPos: Vector3?): ()
	if not unit.LaserBeam or not unit.MuzzleAttachment or not unit.LaserEndAttachment then
		return
	end
	if not unit.Alive or not aimPos then
		unit.LaserBeam.Enabled = false
		return
	end

	local startPos = unit.MuzzleAttachment.WorldPosition
	local dir = (aimPos - startPos)
	if dir.Magnitude < 0.1 then
		unit.LaserBeam.Enabled = false
		return
	end
	local params = makeRayParams(unit.Model)
	local res = Workspace:Raycast(startPos, dir.Unit * 110, params)
	local endPos = if res then res.Position else (startPos + dir.Unit * 110)
	unit.LaserEndAttachment.WorldPosition = endPos
	unit.LaserBeam.Enabled = true
end

local function fireAtTarget(unit: UnitHandle, targetPlayer: Player, targetRoot: BasePart, targetHum: Humanoid): ()
	local origin = if unit.MuzzleAttachment then unit.MuzzleAttachment.WorldPosition else unit.Head.Position
	local aimDir = (targetRoot.Position + Vector3.new(0, 1.2, 0) - origin).Unit

	local spreadRad = math.rad(unit.Profile.AccuracySpreadDeg)
	local spreadCF = CFrame.Angles(
		(math.random() - 0.5) * 2 * spreadRad,
		(math.random() - 0.5) * 2 * spreadRad,
		0
	)
	local finalDir = (CFrame.lookAt(Vector3.zero, aimDir) * spreadCF).LookVector

	local params = makeRayParams(unit.Model)
	local result = Workspace:Raycast(origin, finalDir * 180, params)

	if result and targetPlayer.Character and result.Instance:IsDescendantOf(targetPlayer.Character) then
		targetHum:TakeDamage(unit.Profile.DamagePerHit)
		getSuppressEvent():FireClient(targetPlayer, 0.85, origin)
	else
		-- Check near-miss suppression cylinder around player
		local toPlayer = targetRoot.Position - origin
		local proj = toPlayer:Dot(finalDir)
		if proj > 0 and proj < 180 then
			local closest = origin + finalDir * proj
			local missDist = (targetRoot.Position - closest).Magnitude
			if missDist <= 7.5 then
				getSuppressEvent():FireClient(targetPlayer, math.clamp(1 - (missDist / 7.5), 0.25, 0.75), origin)
			end
		end
	end
end

function AIBehavior.NotifyNoise(unit: UnitHandle, noisePos: Vector3, isSuppressed: boolean): ()
	if not unit.Alive then
		return
	end
	local range = if isSuppressed then unit.Profile.HearSuppressedRange else unit.Profile.HearUnsuppressedRange
	if (noisePos - unit.Root.Position).Magnitude <= range then
		unit.LastKnownTargetPos = noisePos
		if unit.State == "Hold" then
			unit.State = "Alert"
		end
	end
end

function AIBehavior.Step(unit: UnitHandle, dt: number, now: number): ()
	if not unit.Alive or unit.Humanoid.Health <= 0 then
		unit.Alive = false
		updateLaser(unit, nil)
		return
	end

	-- Detect incoming damage -> increase suppression
	if unit.Humanoid.Health < unit.LastHealth then
		unit.SuppressionLevel = math.min(1.0, unit.SuppressionLevel + 0.55)
		unit.LastHealth = unit.Humanoid.Health
	else
		unit.SuppressionLevel = math.max(0, unit.SuppressionLevel - dt * 0.22)
	end

	local targetPlayer, targetRoot, targetHum = getNearestLivingPlayer()
	if not targetPlayer or not targetRoot or not targetHum or not targetPlayer.Character then
		unit.State = "Hold"
		updateLaser(unit, nil)
		return
	end

	local toTarget = targetRoot.Position - unit.Root.Position
	local dist = toTarget.Magnitude
	local forward = unit.Root.CFrame.LookVector
	local angleDeg = math.deg(math.acos(math.clamp(forward:Dot(toTarget.Unit), -1, 1)))

	local canSee = dist <= unit.Profile.SightRange
		and (angleDeg <= unit.Profile.SightAngleDeg * 0.5 or unit.State ~= "Hold")
		and hasLineOfSight(unit, targetRoot.Position + Vector3.new(0, 1.3, 0), targetPlayer.Character)

	if canSee then
		unit.LastKnownTargetPos = targetRoot.Position
	end

	-- State transitions
	if unit.SuppressionLevel >= 0.7 then
		unit.State = "Pinned"
	elseif unit.SuppressionLevel >= 0.35 and canSee then
		unit.State = "TakeCover"
	elseif canSee then
		if unit.Role == "Flanker" and #unit.FlankNodes > 0 and dist > 20 then
			unit.State = "Flank"
		elseif unit.Role == "Suppressor" then
			unit.State = "Suppress"
		else
			unit.State = "Engage"
		end
	elseif unit.LastKnownTargetPos then
		unit.State = "Alert"
	else
		unit.State = "Hold"
	end

	-- Execute state behavior
	if unit.State == "Pinned" or unit.State == "TakeCover" then
		local coverPos = pickBestCover(unit, targetRoot.Position)
		if coverPos then
			unit.Humanoid:MoveTo(coverPos)
		end
		updateLaser(unit, nil)
		return
	end

	if unit.State == "Flank" then
		local flankTarget = unit.FlankNodes[1]
		unit.Humanoid:MoveTo(flankTarget)
		if (flankTarget - unit.Root.Position).Magnitude < 4 then
			unit.State = "Engage"
		end
	elseif unit.State == "Alert" and unit.LastKnownTargetPos then
		unit.Humanoid:MoveTo(unit.LastKnownTargetPos)
	elseif canSee then
		-- Face target while engaging/suppressing
		unit.Root.CFrame = CFrame.lookAt(
			unit.Root.Position,
			Vector3.new(targetRoot.Position.X, unit.Root.Position.Y, targetRoot.Position.Z)
		)
	end

	if canSee and (unit.State == "Engage" or unit.State == "Suppress" or unit.State == "Flank") then
		updateLaser(unit, targetRoot.Position + Vector3.new(0, 1.2, 0))
		if now - unit.LastShotTime >= unit.Profile.FireInterval then
			unit.LastShotTime = now
			fireAtTarget(unit, targetPlayer, targetRoot, targetHum)
		end
	else
		updateLaser(unit, nil)
	end
end

return AIBehavior
