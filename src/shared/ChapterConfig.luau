--!strict
-- Definitions for all 5 Seamless Wide-Linear Chapters of PERIHELION.

export type ChapterInfo = {
	Index: number,
	Code: string,
	Name: string,
	Subtitle: string,
	GravityMode: "Normal" | "ZeroG" | "Curved",
	BlackHoleScale: number,
	UpperRingElapsedLabel: string,
}

local ChapterConfig = {}

ChapterConfig.Chapters = {
	[1] = {
		Index = 1,
		Code = "CH-01",
		Name = "The Outer Tether",
		Subtitle = "Zero-G Industrial Drydock",
		GravityMode = "ZeroG",
		BlackHoleScale = 1.0,
		UpperRingElapsedLabel = "T+00h 04m",
	},
	[2] = {
		Index = 2,
		Code = "CH-02",
		Name = "The Arboretum",
		Subtitle = "Shattered Bio-Dome",
		GravityMode = "Normal",
		BlackHoleScale = 1.25,
		UpperRingElapsedLabel = "T+02h 18m",
	},
	[3] = {
		Index = 3,
		Code = "CH-03",
		Name = "The Ergosphere Ring",
		Subtitle = "Tidal-Locked Research Hub",
		GravityMode = "Curved",
		BlackHoleScale = 1.55,
		UpperRingElapsedLabel = "T+3d 14h",
	},
	[4] = {
		Index = 4,
		Code = "CH-04",
		Name = "The Abyssal Spine",
		Subtitle = "Central Elevator Vertical Descent",
		GravityMode = "Normal",
		BlackHoleScale = 1.95,
		UpperRingElapsedLabel = "T+28d 06h (4 WEEKS)",
	},
	[5] = {
		Index = 5,
		Code = "CH-05",
		Name = "The Photon Sphere",
		Subtitle = "The Core — Event Horizon Edge",
		GravityMode = "ZeroG",
		BlackHoleScale = 2.6,
		UpperRingElapsedLabel = "T+40y 112d (EARTH)",
	},
} :: { [number]: ChapterInfo }

function ChapterConfig.Get(index: number): ChapterInfo
	return ChapterConfig.Chapters[index] or ChapterConfig.Chapters[1]
end

return ChapterConfig
