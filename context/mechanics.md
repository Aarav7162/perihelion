# PERIHELION — Core Mechanics & Technical Specifications

> **Audience**: AI agents implementing gameplay systems, XSF integration, AI, skybox rendering, gravity zones, and chapter streaming.

---

## 1. FPS Core, Movement & Gun Customization (Powered by XSF 3.0.0)

Instead of mixing ACS 2.0.1 and XSF 3.0.0 runtimes, PERIHELION uses **XSF 3.0.0** as its unified FPS backbone:
- **Movement & Camera**: XSF's `CameraController`, `Motion`, `Stance`, `Vault`, `Footsteps`, `EmptyHands`, and `StressFX` handle bodycam inertia, leaning/stances, vaulting, and suppression/stress visuals.
- **Gunplay & Ballistics**: XSF's `Viewmodel`, `Recoil`, `WeaponController`, `Ballistics`, `Projectile`, `Glass`, `LagComp`, and `Damage` handle physical recoil, projectile/penetration physics, glass shattering, and anatomical damage.
- **Gun Customization**:
  - XSF's `Shared.Attachments`, `Shared.Skins`, and `Client.Customize` already provide:
    - **Slots**: `Sight`, `Muzzle/Barrel`, `UnderBarrel` (grips, bipod), `Other` (laser, light, combo), `Ammo` (FMJ, Hollow Point, AP, Subsonic), and `Skin`.
    - **Stat Modifiers**: Vertical/Horizontal recoil, Kick, Velocity, Damage, AimTime, AimFov, Penetration, ArmorPierce, Quiet/Suppressed.
    - **Presets**: Up to 3 saved presets per weapon.
  - **PERIHELION Integration**: Lock/unlock attachments via **Black Box / Side Lab pickups** (`BlackBoxService`) rather than giving players everything upfront in a multiplayer menu.
  - **Optional ACS Asset Import**: If any specific gun model/animation from `acs2.0.1.rbxl` is desired, convert it once using `ServerStorage.XSF_Tools.ImportACS` in Studio—never run ACS scripts alongside XSF.
- **Diegetic UI Override**:
  - Configure `XSF.GameConfig` and `PERIHELION_Client` to disable/hide XSF's arcade crosshair, killfeed, hitmarkers, and team pings.
  - Keep ammo inspection physical (magazine check / weapon rail counter).

---

## 2. Tactical Enemy AI (Custom PERIHELION System)

XSF 3.0.0 is a PvP framework and does **not** include PvE campaign AI. PERIHELION builds a dedicated server-side tactical AI (`src/server/AI/`):
- **State Machine / Utility Behavior**:
  - `Patrol / Hold` → `Alert / Investigate` → `Engage` → `Suppress` → `Flank` → `TakeCover` → `Pinned`.
- **Tactical Behaviors**:
  - **Cover Evaluation**: Raycasts/cover nodes to find line-of-sight-blocking geometry.
  - **Squad Flanking**: One AI suppresses while another routes via side catwalks or maintenance vents.
  - **Laser & Flashlight Telegraphing**: Detachment PMC operators project visible IR/red tactical lasers in dark corridors.
  - **Audio Awareness**: Unsuppressed gunfire (vs. XSF `Quiet` subsonic/suppressed rounds), sprinting footsteps, and breaching charges alert nearby AI.
  - **Damage Integration**: AI humanoids receive damage through XSF-compatible hitboxes/damage hooks (headshot lethality, armor mitigation, ragdoll on death).

---

## 3. The Black Hole Skybox (Acheron)

- **Placement**: Massive multi-layered rig far outside playable map bounds, OR inside a synced `ViewportFrame` background layer whose camera rotation mirrors `Workspace.CurrentCamera.CFrame.Rotation`.
- **Layers**:
  1. **Event Horizon**: Pure black sphere (`Material = Enum.Material.Neon`, `Color3.new(0, 0, 0)`)—absorbs all light with zero shading.
  2. **Accretion Disk**: Wide horizontal ring of swirling, glowing plasma textures (custom curved meshes with animated UV offsets or rotating `Beam` arcs) in blinding white-gold and deep amber.
  3. **Gravitational Lensing Halo**: Vertical halo ring above and below the sphere mimicking the bent light of *Interstellar*'s Gargantua.
- **Scale Progression**:
  - `BlackHoleController` scales Acheron's apparent angular size per chapter (Chapters I → V), filling nearly the entire skybox by Chapter V.

---

## 4. Gravity, Zero-G & Time-Dilation Systems

- **Gravity Zones** (Chapters I, III, V):
  - Zone-based gravity overrides (`ZeroGController` / `CurvedGravityController`) layered cleanly over character movement for:
    - Zero-G exterior drydock / collapsing array (6-DOF thruster drift or mag-boot clamping).
    - Curved-floor tidal-locked gravity in Chapter III (The Ergosphere Ring).
- **Time-Dilation Narrative & Radio System**:
  - `TimeDilationMath` + `RadioService` track `subjectiveTime` (player) vs. `upperRingTime` / `earthTime` via chapter-indexed dilation multipliers.
  - Descending deeper advances `upperRingTime` dramatically (e.g., 10 minutes → 4 weeks), unlocking distorted radio transmissions and shifting faction states on upper decks.

---

## 5. Seamless Streaming & Transitions

- **Zero Loading Screens**:
  - `Workspace.StreamingEnabled = true` with tuned `StreamingMinRadius` and `StreamingTargetRadius`.
  - Playable transitions (pressurized airlocks, cargo elevators, transit trams) lock, run depressurization/transit sequences while the next chapter sector streams in, then open.
