# Phase 3 — Milestone 2: Tactical Enemy AI & Combat Loop

**Goal**: Build server-side PvE tactical enemy AI (Archivists & Detachment PMCs) that integrates cleanly with XSF 3.0.0's ballistics, penetration, and damage systems.

---

## 1. Prerequisites

- Phase 2 complete (vertical slice hallway, lighting, XSF tuning, and diegetic override verified).

---

## 2. Deliverables

### Tactical Enemy AI (`src/server/AI/`)
- `AIService.luau`: Spawning, squad coordination, and perception (vision cone + XSF gunfire/footstep audio awareness, respecting `Quiet` suppressed/subsonic attachments).
- `AIBehavior.luau`: State machine (`Hold/Patrol` → `Alert` → `Engage` → `Suppress` → `Flank` → `TakeCover` → `Pinned`).
- **Tactical Capabilities**:
  - Cover-node & raycast LOS evaluation (AI ducks behind cover when suppressed).
  - Squad flanking (one AI lays suppressive fire while another routes via side catwalks/vents).
  - Visible red/IR tactical lasers on Detachment PMC units for fair visual telegraphing in dark corridors.
- **XSF Ballistics & Damage Bridge**:
  - Standard Roblox `Humanoid` + R15/R6 hitbox parts on AI rigs so XSF's `Ballistics`, `Damage`, material penetration, and `Ragdoll` work natively against AI targets.
  - Near-miss AI shots trigger XSF `StressFX` / suppression feedback on the player.

---

## 3. Execution Steps

1. Build a reusable tactical AI character rig compatible with XSF's hitbox/ballistics raycasts (Head, Torso/Armor, Limbs).
2. Implement `AIService.luau` and `AIBehavior.luau` with cover evaluation, squad roles (Suppressor vs. Flanker), and laser telegraphing.
3. Hook player gunfire/suppression events so unsuppressed XSF shots alert AI at longer range than suppressed (`Quiet = true`) shots.
4. Expand the Phase 2 hallway into a multi-route combat test arena (frontal breach, elevated catwalk, dark maintenance crawlspace) to stress-test flanking, penetration through thin grates/glass, and lethality.

---

## 4. Acceptance Criteria

- [ ] XSF shots penetrate thin metal grates/glass and deal anatomical damage to AI rigs.
- [ ] AI enemies take cover when suppressed, telegraph peeks with tactical lasers, and flank when a squadmate pins the player.
- [ ] Suppressed/subsonic XSF attachments meaningfully reduce AI detection radius.
- [ ] Player incoming-fire suppression triggers visceral audio/camera stress without arcade HUD indicators.
