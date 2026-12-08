# Phase 4 — Milestone 3: Greybox All 5 Chapters

**Goal**: Build and connect the entire 5-chapter wide-linear campaign using untextured greybox geometry so pacing, 3-route combat encounters, gravity/zero-G mechanics, seamless streaming, Black Box attachment unlocks, and time-dilation radio triggers can be tested end-to-end.

---

## 1. Prerequisites

- Phase 3 complete (combat loop, XSF ballistics integration, and tactical AI verified).

---

## 2. Deliverables

### Campaign, Gravity & Narrative Systems (`src/`)
- `src/shared/TimeDilationMath.luau`: Chapter-indexed gravitational time-dilation curves (`subjectiveTime` vs. `upperRingTime` / `earthTime`).
- `src/server/ChapterService.luau`: Tracks active chapter (I–V), sector unlock states, and playable airlock/tram transitions.
- `src/server/RadioService.luau`: Triggers narrative radio logs (upper-ring squad deteriorating from 10 minutes to 4 weeks as you descend).
- `src/server/BlackBoxService.luau`: Optional side airlocks, lore audio logs, and **XSF attachment unlocks** (optics, suppressors, AP/subsonic ammo, lasers) hidden in side labs.
- `src/character/ZeroGController.luau` & `CurvedGravityController.luau`:
  - Zero-G thruster/mag-boot movement for Chapters I & V.
  - Curved-floor dynamic gravity shifting for Chapter III (The Ergosphere Ring).

### 5 Seamless Greybox Chapters (in `PERIHELION.rbxl`)
1. **Chapter I — The Outer Tether**: Zero-G industrial drydock, scaffolding, multiple airlock breach points.
2. **Chapter II — The Arboretum**: Shattered circular bio-dome, amber accretion lighting, open sightlines, side labs with attachments.
3. **Chapter III — The Ergosphere Ring**: Multi-level tidal-locked atrium with curved-floor gravity and **3 nonlinear sub-objectives**.
4. **Chapter IV — The Abyssal Spine**: Vertical descent down the central elevator shaft with tearing hull plates.
5. **Chapter V — The Photon Sphere**: Spaghettifying core debris field, main transmitter alignment vs. slingshot capsule ending choice.

---

## 3. Execution Steps

1. Enable `Workspace.StreamingEnabled = true` and tune `StreamingMinRadius` / `StreamingTargetRadius`.
2. Build playable pressurized airlock and transit tram prefabs that lock, stream the next chapter sector, and open seamlessly (zero loading screens).
3. Greybox Chapters I–V, enforcing the **3-Route Combat Rule** (frontal breach, elevated catwalk, dark maintenance crawlspace) and placing optional side airlocks/black boxes.
4. Implement `ZeroGController.luau` and `CurvedGravityController.luau` for Chapters I, III, and V.
5. Implement `ChapterService`, `TimeDilationMath`, `RadioService`, and `BlackBoxService` (tying pickups to XSF `Attachments` unlocks), plus `BlackHoleController` scale progression across Chapters I → V.
6. Playtest the entire campaign from Chapter I insertion to Chapter V ending choice.

---

## 4. Acceptance Criteria

- [ ] Player can traverse Chapters I through V seamlessly with zero loading screens.
- [ ] Every major combat encounter has 3 distinct tactical approaches.
- [ ] Chapter III supports completing its 3 sub-objectives in any order.
- [ ] Time-dilation radio logs fire accurately per deck depth, Black Box pickups unlock XSF attachments, and both Chapter V endings are playable.
