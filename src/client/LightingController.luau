--!strict
-- Applies TTK Testing x Interstellar lighting, post-processing, and dynamic ADS DoF.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local VisualConfig = require(Shared:WaitForChild("VisualConfig"))

local LightingController = {}

local dofEffect: DepthOfFieldEffect? = nil
local currentAdsState = false

local function getOrCreateEffect<T>(className: string, name: string): T
	local existing = Lighting:FindFirstChild(name)
	if existing and existing:IsA(className) then
		return (existing :: any) :: T
	end
	local created = Instance.new(className)
	created.Name = name
	created.Parent = Lighting
	return (created :: any) :: T
end

function LightingController.ApplyBaseline(): ()
	local cfg = VisualConfig.Lighting
	Lighting.Technology = Enum.Technology.Future
	Lighting.Ambient = cfg.Ambient
	Lighting.OutdoorAmbient = cfg.OutdoorAmbient
	Lighting.Brightness = cfg.Brightness
	Lighting.ColorShift_Top = cfg.ColorShift_Top
	Lighting.EnvironmentDiffuseScale = cfg.EnvironmentDiffuseScale
	Lighting.EnvironmentSpecularScale = cfg.EnvironmentSpecularScale
	Lighting.GlobalShadows = cfg.GlobalShadows
	Lighting.ShadowSoftness = cfg.ShadowSoftness
	Lighting.ClockTime = cfg.ClockTime
	Lighting.GeographicLatitude = cfg.GeographicLatitude

	local cc: ColorCorrectionEffect = getOrCreateEffect("ColorCorrectionEffect", "PERIHELION_ColorCorrection")
	cc.Enabled = true
	cc.Saturation = VisualConfig.ColorCorrection.Saturation
	cc.Contrast = VisualConfig.ColorCorrection.Contrast
	cc.Brightness = VisualConfig.ColorCorrection.Brightness
	cc.TintColor = VisualConfig.ColorCorrection.TintColor

	local bloom: BloomEffect = getOrCreateEffect("BloomEffect", "PERIHELION_Bloom")
	bloom.Enabled = true
	bloom.Intensity = VisualConfig.Bloom.Intensity
	bloom.Size = VisualConfig.Bloom.Size
	bloom.Threshold = VisualConfig.Bloom.Threshold

	local dof: DepthOfFieldEffect = getOrCreateEffect("DepthOfFieldEffect", "PERIHELION_DepthOfField")
	dof.Enabled = true
	dof.FarIntensity = VisualConfig.DepthOfField.FarIntensity
	dof.FocusDistance = VisualConfig.DepthOfField.FocusDistance
	dof.InFocusRadius = VisualConfig.DepthOfField.InFocusRadius
	dof.NearIntensity = VisualConfig.DepthOfField.NearIntensity
	dofEffect = dof

	local atmosphere: Atmosphere = getOrCreateEffect("Atmosphere", "PERIHELION_Atmosphere")
	atmosphere.Density = VisualConfig.Atmosphere.Density
	atmosphere.Offset = VisualConfig.Atmosphere.Offset
	atmosphere.Color = VisualConfig.Atmosphere.Color
	atmosphere.Decay = VisualConfig.Atmosphere.Decay
	atmosphere.Glare = VisualConfig.Atmosphere.Glare
	atmosphere.Haze = VisualConfig.Atmosphere.Haze
end

function LightingController.SetAdsFocus(isAiming: boolean): ()
	if currentAdsState == isAiming then
		return
	end
	currentAdsState = isAiming

	local dof = dofEffect
	if not dof then
		return
	end

	local cfg = VisualConfig.DepthOfField
	local goal = if isAiming
		then {
			FarIntensity = cfg.AdsFarIntensity,
			FocusDistance = cfg.AdsFocusDistance,
			InFocusRadius = cfg.AdsInFocusRadius,
		}
		else {
			FarIntensity = cfg.FarIntensity,
			FocusDistance = cfg.FocusDistance,
			InFocusRadius = cfg.InFocusRadius,
		}

	TweenService:Create(dof, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

return LightingController
