--!strict
-- Adds Unrecord / TTK Testing bodycam helmet physics on top of XSF's CameraController:
-- wide-angle lens FOV, turn-inertia roll, figure-8 footstep bob, landing dip, and lens vignette.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local BodycamController = {}

local BASE_FOV = 84
local SPRINT_FOV_BOOST = 4
local ADS_FOV_DELTA = -14

local bobPhase = 0
local smoothedRoll = 0
local smoothedPitch = 0
local smoothedSpeed = 0
local landingDip = 0
local landingVel = 0
local wasAirborne = false
local isAiming = false
local isSprinting = false
local currentFovOffset = 0

local mouseDeltaAccum = Vector2.zero

local tagLabel: TextLabel? = nil

function BodycamController.SetChapterTag(code: string, upperRingLabel: string): ()
	if tagLabel then
		tagLabel.Text = string.format("REC ●  VANGUARD-1 // %s  [%s]", code, upperRingLabel)
	end
end

local function createVignetteGui(): ()
	local player = Players.LocalPlayer
	if not player then
		return
	end
	local playerGui = player:WaitForChild("PlayerGui")
	if playerGui:FindFirstChild("PERIHELION_BodycamOverlay") then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PERIHELION_BodycamOverlay"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -5

	-- Subtle helmet-cam edge frame
	local frame = Instance.new("Frame")
	frame.Name = "LensFrame"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(0, 0, 0)
	stroke.Thickness = 26
	stroke.Transparency = 0.55
	stroke.Parent = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.05, 0)
	corner.Parent = frame

	-- Minimal diegetic helmet tag
	local tag = Instance.new("TextLabel")
	tag.Name = "CamTag"
	tag.Size = UDim2.fromOffset(220, 22)
	tag.Position = UDim2.new(0, 22, 0, 18)
	tag.BackgroundTransparency = 1
	tag.Font = Enum.Font.Code
	tag.TextSize = 12
	tag.TextXAlignment = Enum.TextXAlignment.Left
	tag.TextColor3 = Color3.fromRGB(220, 225, 230)
	tag.TextTransparency = 0.35
	tag.Text = "REC ●  VANGUARD-1 // CH-01  [RING T+00h 04m]"
	tag.Parent = gui
	tagLabel = tag

	gui.Parent = playerGui
end

function BodycamController.Start(): ()
	createVignetteGui()

	UserInputService.InputChanged:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			mouseDeltaAccum += Vector2.new(input.Delta.X, input.Delta.Y)
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			isAiming = true
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			isSprinting = true
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			isAiming = false
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			isSprinting = false
		end
	end)

	RunService:BindToRenderStep("PERIHELION_Bodycam", Enum.RenderPriority.Camera.Value + 5, function(dt: number)
		local camera = Workspace.CurrentCamera
		local player = Players.LocalPlayer
		if not camera or not player then
			return
		end

		local clampedDt = math.min(dt, 0.05)
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local root = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil

		-- 1. Turn-inertia helmet roll & pitch lag
		local targetRoll = math.clamp(-mouseDeltaAccum.X * 0.0022, -math.rad(2.6), math.rad(2.6))
		local targetPitch = math.clamp(-mouseDeltaAccum.Y * 0.0012, -math.rad(1.4), math.rad(1.4))
		mouseDeltaAccum = Vector2.zero

		local alpha = 1 - math.exp(-12 * clampedDt)
		smoothedRoll += (targetRoll - smoothedRoll) * alpha
		smoothedPitch += (targetPitch - smoothedPitch) * alpha

		-- 2. Ground speed & landing impact detection
		local speed = 0
		if root and humanoid and humanoid.Health > 0 then
			local vel = root.AssemblyLinearVelocity
			speed = Vector3.new(vel.X, 0, vel.Z).Magnitude

			local state = humanoid:GetState()
			local airborne = state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping
			if wasAirborne and not airborne and vel.Y < -14 then
				landingVel = math.clamp(vel.Y * 0.018, -0.55, -0.1)
			end
			wasAirborne = airborne
		end

		smoothedSpeed += (speed - smoothedSpeed) * (1 - math.exp(-10 * clampedDt))

		-- Spring back landing dip
		landingVel += (-landingDip * 140 - landingVel * 14) * clampedDt
		landingDip += landingVel * clampedDt

		-- 3. Breathing + figure-8 footstep bob
		local bobScale = if isAiming then 0.25 else 1.0
		local stepFreq = if smoothedSpeed > 1.5 then math.clamp(smoothedSpeed * 0.62, 6, 13) else 1.6
		bobPhase += clampedDt * stepFreq

		local moveFactor = math.clamp(smoothedSpeed / 14, 0, 1.35)
		local bobX = math.sin(bobPhase * 0.5) * 0.045 * moveFactor * bobScale
		local bobY = (math.abs(math.cos(bobPhase)) * 0.055 * moveFactor + math.sin(bobPhase) * 0.008) * bobScale
		local stepRoll = math.sin(bobPhase * 0.5) * math.rad(0.55) * moveFactor * bobScale

		-- 4. Wide-angle bodycam FOV adjustment
		local targetFovOffset = 0
		if isAiming then
			targetFovOffset = ADS_FOV_DELTA
		elseif isSprinting and smoothedSpeed > 10 then
			targetFovOffset = SPRINT_FOV_BOOST
		end
		currentFovOffset += (targetFovOffset - currentFovOffset) * (1 - math.exp(-10 * clampedDt))
		if not isAiming then
			camera.FieldOfView = BASE_FOV + currentFovOffset
		end

		-- Layer bodycam micro-offset onto XSF's camera CFrame
		local offsetCF = CFrame.new(bobX, bobY + landingDip, 0) * CFrame.Angles(smoothedPitch, 0, smoothedRoll + stepRoll)
		camera.CFrame = camera.CFrame * offsetCF
	end)
end

return BodycamController
