--!strict
-- Faction stats and tactical AI tuning for PERIHELION.

export type FactionType = "Archivist" | "Detachment"

export type FactionProfile = {
	Name: string,
	MaxHealth: number,
	WalkSpeed: number,
	SightRange: number,
	SightAngleDeg: number,
	HearUnsuppressedRange: number,
	HearSuppressedRange: number,
	FireInterval: number,
	BurstCount: number,
	DamagePerHit: number,
	AccuracySpreadDeg: number,
	HasLaser: boolean,
	LaserColor: Color3,
	ArmorColor: Color3,
	VisorColor: Color3,
}

local AIConfig = {}

AIConfig.Factions = {
	Archivist = {
		Name = "Archivist Defender",
		MaxHealth = 85,
		WalkSpeed = 11,
		SightRange = 75,
		SightAngleDeg = 100,
		HearUnsuppressedRange = 120,
		HearSuppressedRange = 28,
		FireInterval = 0.22,
		BurstCount = 3,
		DamagePerHit = 11,
		AccuracySpreadDeg = 4.5,
		HasLaser = false,
		LaserColor = Color3.fromRGB(0, 220, 255),
		ArmorColor = Color3.fromRGB(205, 210, 215),
		VisorColor = Color3.fromRGB(70, 200, 255),
	},
	Detachment = {
		Name = "Detachment PMC",
		MaxHealth = 110,
		WalkSpeed = 13.5,
		SightRange = 95,
		SightAngleDeg = 115,
		HearUnsuppressedRange = 140,
		HearSuppressedRange = 34,
		FireInterval = 0.13,
		BurstCount = 4,
		DamagePerHit = 14,
		AccuracySpreadDeg = 2.8,
		HasLaser = true,
		LaserColor = Color3.fromRGB(255, 35, 35),
		ArmorColor = Color3.fromRGB(32, 35, 40),
		VisorColor = Color3.fromRGB(255, 55, 40),
	},
} :: { [FactionType]: FactionProfile }

return AIConfig
