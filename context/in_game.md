# PERIHELION — In-Game World, Narrative & Visual Context

> **Audience**: AI agents and developers working on levels, narrative triggers, radio logs, lighting, skybox, and UI/UX.

---

## 1. Premise & Setting

- **Year**: 2148. Earth is suffering from terminal ecological collapse.
- **Location**: **Project Lazarus** — a massive orbital research and exotic-matter fuel-harvesting complex anchored just outside the accretion disk of **Acheron**, a supermassive rotating (Kerr) black hole.
- **Function**: Siphons exotic matter from Acheron's ergosphere to beam clean energy back to Earth.
- **Inciting Incident**: 72 hours ago, the station's gravitational tethers destabilized and all long-range quantum comms went dark.
- **Player Character**: **Vanguard-1**, a tactical breach-and-recovery specialist inserted onto the outer ring before the station crosses the Event Horizon.

---

## 2. Core Narrative Hook: Weaponized Time Dilation

Because Acheron's gravity well bends spacetime, **every deck you descend closer to the black hole changes how fast time passes relative to the upper decks and Earth**.

- **Radio Logs from the Future**:
  - Early in the mission, Vanguard-1 makes radio contact with a stranded squad on the upper observation ring.
  - Ten minutes of gameplay later—after fighting through a lower reactor deck—Vanguard-1 radios them back, only to discover **four weeks have passed for them**. They have starved, fractured into rival factions, and believe Vanguard-1 abandoned them.
- **Implementation Implication**:
  - Narrative state is tied to **gravitational depth (chapter/deck index)** and **progression triggers**, not just real-time elapsed seconds.
  - Each chapter tracks both **Mission Elapsed Time (Player Subjective)** and **Upper-Ring / Earth Relative Time**.

---

## 3. Factions

1. **The Archivists (Lead Scientists)**
   - **Goal**: Hold the station in its suicidal low orbit just long enough to beam the completed quantum-gravity equation back to Earth.
   - **Behavior/Aesthetic**: Lab/EVA hybrids, improvised barricades, desperate defensive holds around server cores and transmitter relays.
2. **The Detachment (Rogue PMC Security)**
   - **Goal**: Blow the central docking clamps and use the upper ring as a lifeboat to slingshot back to Earth—even though doing so destroys the data and condemns billions.
   - **Behavior/Aesthetic**: Heavy tactical rigs, ballistic helmets, coordinated breaching/flanking squads, laser sights cutting through dark corridors.

---

## 4. The 5 Seamless Wide-Linear Chapters

The campaign is structured as **5 seamless wide-linear chapters** connected by playable airlocks and transit trams (zero loading screens, backed by `Workspace.StreamingEnabled`):

| Chapter | Name | Environment & Atmosphere | Core Level Design Beat |
| :--- | :--- | :--- | :--- |
| **I** | **The Outer Tether** | Zero-G industrial drydock, exterior scaffolding, cargo yard silhouetted against Acheron's blinding golden arc. | Multiple breach points into the main airlock; introduces exterior/interior lighting contrast. |
| **II** | **The Arboretum** | Overgrown, half-depressurized circular bio-dome; sunlight replaced by eerie amber accretion glow. | Open sightlines, dense foliage/planter cover, side labs hiding weapon attachments. |
| **III** | **The Ergosphere Ring** | Tidal-locked research hub; massive multi-level atrium where gravity shifts dynamically along curved floors. | Open hub with **3 nonlinear sub-objectives** tackled in any order. |
| **IV** | **The Abyssal Spine** | Claustrophobic vertical descent down the station's central elevator shaft as hull plates tear away into space. | Tight-quarters vertical combat, falling debris, escalating hull breach tension. |
| **V** | **The Photon Sphere** | The Core. Station actively spaghettifying and breaking apart in slow motion; fractured floating debris field. | Final push to the main transmitter dish; **ending choice**. |

### Climax & Ending Choice (Chapter V)
1. **Align the Transmitter**: Manually align the dish inside a collapsing zero-G array to save Earth (knowing Vanguard-1 will not reach the escape pod in time).
2. **Hijack the Slingshot Capsule**: Abandon the alignment and escape back to an Earth where **40 years have passed** during Vanguard-1's 6-hour subjective mission.

### Wide-Linear "Open-World Headroom" Rules
- **Optional Side Airlocks & Black Boxes**: Locked side rooms, ruined crew quarters, and maintenance vents off the main path rewarding exploration with lore audio logs, rare optics/suppressors, and shortcuts.
- **3-Route Combat Rule**: Every major combat encounter must offer at least **three tactical approaches**:
  1. Direct frontal breach
  2. Elevated catwalk for long-range picks
  3. Dark maintenance crawlspace for suppressed stealth

---

## 5. Visual & Audio Direction (TTK Testing × Interstellar)

### Lighting & Post-Processing
- `Lighting.Technology = Enum.Technology.Future` (mandatory).
- `Ambient` & `OutdoorAmbient`: Near pitch black (`Color3.fromRGB(8, 10, 14)`).
- **Key Light (Acheron Accretion Disk)**: Single blinding directional `Sun` light (`Brightness = 4.5`, warm gold-white `Color3.fromRGB(255, 225, 180)`) slicing through station windows, contrasted with cold cyan/red interior emergency lights.
- **Post-Processing Stack**:
  - `ColorCorrectionEffect`: `Saturation = -0.15`, `Contrast = 0.15`, subtle warm tint.
  - `BloomEffect`: High threshold (`1.8` – `2.2`) so normal walls don't bloom, while muzzle flashes, laser sights, and Acheron's photon ring burn intensely.
  - `DepthOfFieldEffect`: Subtle far-distance blur (`FarIntensity = 0.15`), dynamically tightening during ADS.
  - `Atmosphere`: Low density (`0.15`) with dark bronze haze (`Haze = 1.5`) for volumetric hangar depth.

### Materials
- **No Default SmoothPlastic/Plastic**: Every surface uses custom PBR textures (`SurfaceAppearance` with ColorMap, NormalMap, RoughnessMap, MetalnessMap) or `MaterialVariant` overrides (scratched titanium, damp concrete, brushed steel, carbon fiber).
- **Roughness Contrast**: Pair dry matte dust against oily, reflective metal puddles to sell photorealism.

### Diegetic UI & Immersion
- **Zero Arcade Clutter**: No health bars, no minimaps, no floating crosshairs, no hitmarkers.
- **Ammo Check**: Physical magazine-check animation or tiny holographic counter mounted directly on the weapon rail.
- **Camera**: Subtle procedural head-bob synced to footsteps, dynamic FOV shift on sprint/ADS, chromatic aberration + vignette on incoming fire/suppression.
