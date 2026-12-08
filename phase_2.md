# Phase 2 — Milestone 1: The "TTK" Vertical Slice

**Goal**: Nail the *TTK Testing* photorealistic look, grounded XSF gunplay + attachment customization feel, and *Interstellar* black hole visual identity in a single dark industrial hallway.

---

## 1. Prerequisites

- Phase 1 complete (`rojo serve` syncing `src/` alongside XSF 3.0.0, `Aarav7162/perihelion` active).

---

## 2. Deliverables

### Lighting & PBR Environment (Studio)
- Dark industrial observation hallway with a reinforced viewport window looking out at Acheron.
- `Lighting` stack:
  - `Technology = Future`
  - `Ambient = (8, 10, 14)`, `OutdoorAmbient = (8, 10, 14)`
  - Key `Sun` light (`Brightness = 4.5`, `Color = (255, 225, 180)`) slicing through the window.
  - Cold cyan/red interior emergency lights (strictly capped shadow-casters).
  - `ColorCorrectionEffect` (`Saturation = -0.15`, `Contrast = 0.15`, warm tint).
  - `BloomEffect` (`Threshold = 1.8–2.2`).
  - `DepthOfFieldEffect` (`FarIntensity = 0.15`, dynamic ADS tightening).
  - `Atmosphere` (`Density = 0.15`, dark bronze `Haze = 1.5`).
- Custom PBR `MaterialVariant`s / `SurfaceAppearance` (scratched titanium, damp concrete, brushed steel, carbon fiber) with high roughness contrast.

### Acheron Black Hole Skybox (`src/client/`)
- `BlackHoleController.luau`:
  - Pure black `Neon` Event Horizon sphere (`0, 0, 0`).
  - Horizontal glowing plasma Accretion Disk (white-gold / deep amber).
  - Vertical Gravitational Lensing halo above and below the sphere.

### XSF Tuning & Diegetic Override (`src/client/`, `XSF.GameConfig`)
- Configure `XSF.GameConfig` for single-player tactical pacing (select 1 primary rifle, e.g., `HK416` or `MCX`, with XSF `Attachments` + `Customize` enabled).
- `DiegeticOverride.luau`:
  - Suppress XSF's arcade UI elements (floating crosshair, killfeed, hitmarkers, team pings) while keeping XSF's physical recoil, `Motion`, `Stance`, `Vault`, `StressFX`, and weapon customization intact.
  - Ensure `DepthOfFieldEffect` tightens dynamically when XSF enters ADS.

---

## 3. Execution Steps

1. Tune `XSF.GameConfig` for tactical movement speed, lethal damage scale, and single-player loadout rules.
2. Implement `DiegeticOverride.luau` to hide arcade XSF HUD/crosshair clutter and bind ADS state to `DepthOfFieldEffect`.
3. Build the dark industrial observation hallway in Studio with PBR materials and the `Future` lighting/post-processing stack.
4. Build the Acheron black hole rig + `BlackHoleController.luau` visible through the observation window.
5. Playtest in Studio: verify XSF gun customization (sights, suppressors, lasers, ammo types) and movement/recoil feel against the *TTK Testing* benchmark.

---

## 4. Acceptance Criteria

- [ ] Zero arcade HUD clutter on screen (no crosshair, health bar, or minimap).
- [ ] XSF weapon customization (optics, muzzle, grip, laser/light, ammo) works cleanly on the test rifle.
- [ ] Acheron black hole renders cleanly outside the observation window at 60 FPS with no Z-fighting.
- [ ] All `src/` modules pass `selene` and `stylua` and are committed to GitHub.
