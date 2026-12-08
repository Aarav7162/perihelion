--!strict
-- Visual and atmospheric constants for PERIHELION (TTK Testing x Interstellar).

local VisualConfig = {}

VisualConfig.Lighting = {
	Ambient = Color3.fromRGB(8, 10, 14),
	OutdoorAmbient = Color3.fromRGB(8, 10, 14),
	Brightness = 4.5,
	ColorShift_Top = Color3.fromRGB(255, 225, 180),
	EnvironmentDiffuseScale = 0.25,
	EnvironmentSpecularScale = 1.0,
	GlobalShadows = true,
	ShadowSoftness = 0.15,
	ClockTime = 14.5,
	GeographicLatitude = 18,
}

VisualConfig.ColorCorrection = {
	Saturation = -0.15,
	Contrast = 0.15,
	Brightness = -0.02,
	TintColor = Color3.fromRGB(255, 246, 235),
}

VisualConfig.Bloom = {
	Intensity = 0.85,
	Size = 24,
	Threshold = 2.0,
}

VisualConfig.DepthOfField = {
	FarIntensity = 0.15,
	FocusDistance = 45,
	InFocusRadius = 35,
	NearIntensity = 0.0,
	AdsFarIntensity = 0.32,
	AdsFocusDistance = 20,
	AdsInFocusRadius = 15,
}

VisualConfig.Atmosphere = {
	Density = 0.15,
	Offset = 0.0,
	Color = Color3.fromRGB(38, 28, 20),
	Decay = Color3.fromRGB(16, 12, 10),
	Glare = 0.35,
	Haze = 1.5,
}

-- Apparent angular scale multipliers for Acheron across Chapters I -> V.
VisualConfig.BlackHole = {
	Distance = 16000,
	Direction = Vector3.new(0.65, 0.24, -0.72).Unit,
	BaseRadius = 1100,
	ChapterScale = {
		[1] = 1.0,
		[2] = 1.25,
		[3] = 1.55,
		[4] = 1.95,
		[5] = 2.6,
	},
}

return VisualConfig
