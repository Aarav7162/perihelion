# PERIHELION — General Project Context

> **Audience**: AI coding agents and developers onboarding onto the **PERIHELION** codebase. Read this file before modifying any scripts, Rojo project files, or architecture.

---

## 1. Project Identity

- **Title**: `PERIHELION`
- **Repository**: `https://github.com/Aarav7162/perihelion`
- **Genre**: Hard Sci-Fi Tactical Horror FPS (single-player / story-driven, wide-linear)
- **Platform**: Roblox (Luau)
- **Core FPS Foundation**: **XSF 3.0.0** (`XSF-3.0.0.rbxmx`) — provides grounded movement, stance/vaulting, procedural motion/recoil, ballistics/penetration, and gun customization (`Attachments`, `Skins`, `Customize`).
- **ACS 2.0.1 Status**: **Not needed as a runtime.** XSF 3.0.0 already includes full attachment customization (sights, muzzles, grips, lights/lasers, ammo types, skins, 3 presets) plus `ServerStorage.XSF_Tools.ImportACS` if any ACS gun models/animations are ever imported as assets.
- **Visual & Gameplay Benchmarks**: *TTK Testing* (Sable Digital), *Ready or Not*, *Unrecord*, *SOMA*, *Interstellar*, *Metro Exodus*, *Titanfall 2*.

---

## 2. Live Sync Workflow (Codebase ↔ Roblox Studio)

This repository is the **source of truth** for all PERIHELION-specific Luau code and configuration. Changes made in the filesystem reflect live in Roblox Studio via **Rojo**.

- **Sync Tool**: [Rojo](https://rojo.space/) (managed via **Rokit**).
- **Project Manifest**: `default.project.json` maps PERIHELION's `src/` directories alongside the imported XSF 3.0.0 framework inside the Studio place file:
  - `src/shared/` → `ReplicatedStorage.PERIHELION_Shared` (TimeDilationMath, ChapterConfigs, GravityZones, BlackHoleConfigs, Net)
  - `src/server/` → `ServerScriptService.PERIHELION_Server` (ChapterService, RadioService, BlackBoxService, AIService, Ballistics/AI hooks)
  - `src/client/` → `StarterPlayer.StarterPlayerScripts.PERIHELION_Client` (BlackHoleController, DiegeticHUD, LightingController, AudioController, XSF HUD/Crosshair suppressor)
  - `src/character/` → `StarterPlayer.StarterCharacterScripts.PERIHELION_Character` (ZeroGController, CurvedGravityController)
- **Boundary with XSF 3.0.0**:
  - XSF 3.0.0 lives in `ReplicatedStorage.XSF`, `ServerScriptService.XSF`, and `StarterPlayerScripts.XSF_Boot` inside the `.rbxl` place file (note: several core XSF modules are XOR-encoded/proprietary, so **do not** modify XSF internals directly unless configuring `GameConfig` / `Weapons` / `Client.API`).
  - PERIHELION extends and overrides XSF cleanly via `XSF.Client.API`, `XSF.GameConfig`, and external controllers in `src/`.

---

## 3. Version Control & GitHub Workflow

- **Host**: GitHub — [`Aarav7162/perihelion`](https://github.com/Aarav7162/perihelion)
- **Branching Strategy**:
  - `main`: Stable, playable milestone builds.
  - `phase/<n>-<slug>` or `feat/<topic>`: Active development branches.
- **What IS committed**:
  - `src/**/*.luau`
  - `default.project.json`, `rokit.toml`, `selene.toml`, `stylua.toml`
  - `context/*.md`, `implementation_plan.md`, `phase_*.md`
- **What is NOT committed** (`.gitignore`):
  - Temporary Studio autosaves (`*.rbxl.lock`, `*.tmp`)
  - Large binary place/model files if tracked separately, or keep `PERIHELION.rbxl` ignored until release tags unless Git LFS is configured (note: `XSF-3.0.0.rbxmx` alone is ~30.5 MB).

---

## 4. Coding Standards & Conventions (Luau)

- **Strict Typing**: Use `--!strict` at the top of every PERIHELION `.luau` file.
- **Module Architecture**:
  - Single server entry point (`init.server.luau`) and single client entry point (`init.client.luau`) bootstrapping lifecycle modules (`Init()`, `Start()`).
  - Never duplicate math or raycast filtering logic—place shared helpers in `src/shared/`.
- **Performance Discipline (60 FPS Target)**:
  - Avoid per-frame heap allocations in `RunService.RenderStepped` / `Heartbeat`.
  - Cap real-time shadow-casting lights (`Shadows = true`) strictly to key directional/accent lights.
  - Design all chapter geometry to work cleanly with `Workspace.StreamingEnabled = true`.

---

## 5. AI Agent Rules for This Repo

1. **Read Context First**: Always check `context/general.md`, `context/in_game.md`, and `context/mechanics.md` before proposing architectural changes.
2. **Don't Reinvent XSF**: Use XSF 3.0.0 for viewmodel, recoil, ballistics, penetration, stance/vaulting, footsteps, and gun customization. Only build custom systems where XSF doesn't cover PERIHELION's needs (Tactical AI, Black Hole Skybox, Zero-G/Curved Gravity, Time-Dilation Radio, Diegetic UI overrides, 5-Chapter Streaming).
3. **No Arcade Creep**: Suppress XSF's default arcade `Crosshair`, `HUD`, `Pings`, and `Wheel` where they conflict with PERIHELION's zero-clutter bodycam immersion.
4. **Keep Context Updated**: Update `context/*.md` whenever a system boundary or XSF integration point changes.
