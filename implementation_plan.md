# PERIHELION — Implementation Plan

## 1. Executive Summary

**PERIHELION** is a single-player, hard sci-fi tactical horror FPS built in Roblox Studio using Luau. Set in 2148 aboard **Project Lazarus**—an orbital exotic-matter harvesting station anchored outside the supermassive rotating black hole **Acheron**—the game combines *TTK Testing* / *Ready or Not* photorealistic tactical gunplay with *Interstellar* relativistic time dilation and *Metro Exodus* / *Titanfall 2* wide-linear level design.

### Core Framework Decision: XSF 3.0.0 (No ACS Runtime Needed)
After inspecting both `XSF-3.0.0.rbxmx` and `acs2.0.1.rbxl` in `Downloads`:
- **XSF 3.0.0 already includes full gun customization** (`Shared.Attachments`, `Shared.Skins`, `Client.Customize` with Sight, Muzzle/Barrel, UnderBarrel, Light/Laser, Ammo types, Skins, and 3 presets per weapon), **alongside** grounded movement, stance/vaulting, procedural recoil/sway, ballistics/penetration, glass shattering, and stress FX.
- **ACS 2.0.1 is NOT needed as a runtime.** Running two FPS frameworks simultaneously would cause viewmodel, camera, input, and humanoid conflicts.
- **Optional Asset Bridge**: XSF 3.0.0 includes `ServerStorage.XSF_Tools.ImportACS`, which can convert any specific gun model/animation from `acs2.0.1.rbxl` into XSF format if needed later.

---

## 2. Live Codebase ↔ Roblox Studio Sync Architecture

- **Sync Engine**: **Rojo** (managed via **Rokit**).
- **Workflow**:
  1. XSF 3.0.0 (`XSF-3.0.0.rbxmx`) is imported once into the base `PERIHELION.rbxl` Studio place file (`ReplicatedStorage.XSF`, `ServerScriptService.XSF`, `StarterPlayerScripts.XSF_Boot`).
  2. All PERIHELION-specific Luau code lives in `src/` on disk and is synced into Studio via `default.project.json`:
     - `src/shared/` → `ReplicatedStorage.PERIHELION_Shared`
     - `src/server/` → `ServerScriptService.PERIHELION_Server`
     - `src/client/` → `StarterPlayer.StarterPlayerScripts.PERIHELION_Client`
     - `src/character/` → `StarterPlayer.StarterCharacterScripts.PERIHELION_Character`
  3. Running `rojo serve` (`localhost:34872`) + connecting the **Rojo Studio Plugin** pushes every saved file edit into Studio in real time.

---

## 3. GitHub Version Control

- **Repository**: [`https://github.com/Aarav7162/perihelion`](https://github.com/Aarav7162/perihelion)
- **Branching**: `main` for verified milestones; `phase/<n>-<slug>` for active development.
- **Repo Hygiene**: `.gitignore` excludes `*.rbxl.lock`, `*.tmp`, and large binary place files (`*.rbxl`, `*.rbxlx`, `*.rbxmx` unless LFS is explicitly enabled) so Git stays fast and clean with Luau source, Rojo manifests, and documentation.

---

## 4. Planned Repository Structure

```text
PERIHELION/
├── context/
│   ├── general.md            # Toolchain, XSF boundary, Rojo sync, agent rules
│   ├── in_game.md            # Lore, factions, 5 chapters, lighting & diegetic UI
│   └── mechanics.md          # XSF integration, AI, black hole skybox, gravity
├── src/
│   ├── shared/               # TimeDilationMath, ChapterConfig, GravityZones, Net
│   ├── server/               # init.server.luau, AIService, ChapterService, RadioService, BlackBoxService
│   ├── client/               # init.client.luau, BlackHoleController, DiegeticOverride, AudioController
│   └── character/            # ZeroGController, CurvedGravityController
├── default.project.json      # Rojo mapping manifest
├── rokit.toml                # Toolchain versions (rojo, selene, stylua)
├── selene.toml               # Luau static analysis config
├── stylua.toml               # Luau code formatting config
├── .gitignore
├── implementation_plan.md    # This overview
└── phase_1.md .. phase_5.md  # Detailed phase-by-phase execution plans
```

---

## 5. Phase-by-Phase Roadmap

| Phase | File | Milestone | Core Deliverable |
| :--- | :--- | :--- | :--- |
| **Phase 1** | [`phase_1.md`](file:///c:/Users/aarav.SOMEGUYWITHPRET/PERIHELION/phase_1.md) | **Toolchain, XSF Import, Rojo Sync & GitHub** | Connect `Aarav7162/perihelion`, install Rokit/Rojo, import `XSF-3.0.0.rbxmx` into Studio, verify `rojo serve` live sync. |
| **Phase 2** | [`phase_2.md`](file:///c:/Users/aarav.SOMEGUYWITHPRET/PERIHELION/phase_2.md) | **The "TTK" Vertical Slice** | Dark industrial hallway, `Future` lighting + PBR materials, XSF weapon/attachment tuning with diegetic HUD override, Acheron black hole skybox. |
| **Phase 3** | [`phase_3.md`](file:///c:/Users/aarav.SOMEGUYWITHPRET/PERIHELION/phase_3.md) | **Tactical Enemy AI & Combat Loop** | Server-side PvE squad AI (cover, suppression, flanking, tactical lasers) wired into XSF ballistics/penetration & damage. |
| **Phase 4** | [`phase_4.md`](file:///c:/Users/aarav.SOMEGUYWITHPRET/PERIHELION/phase_4.md) | **Greybox All 5 Chapters** | Full playable greybox of Chapters I–V, 3-route encounters, Zero-G/curved gravity, `StreamingEnabled` airlocks, time-dilation radio & Black Box attachment unlocks. |
| **Phase 5** | [`phase_5.md`](file:///c:/Users/aarav.SOMEGUYWITHPRET/PERIHELION/phase_5.md) | **Art Pass, Voice Logs & Optimization** | PBR modular kits replacing greybox, voice-acted radio logs, optional ACS weapon/anim imports via `ImportACS`, 60 FPS shadow/draw-call optimization. |
