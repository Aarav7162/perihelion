# Phase 5 — Milestone 4: Art Pass, Voice Logs & Optimization

**Goal**: Replace all greybox geometry with high-detail PBR modular kits, integrate voice-acted radio logs and spatial audio, optionally import any desired custom ACS weapon models/anims via XSF's `ImportACS`, and optimize to hold a steady 60 FPS.

---

## 1. Prerequisites

- Phase 4 complete (full 5-chapter greybox campaign playable start-to-finish with verified pacing).

---

## 2. Deliverables

- **Modular PBR Environment Kits**: Scratched titanium bulkheads, wet industrial grates, shattered bio-dome glass/foliage, spaghettifying core debris—all using `SurfaceAppearance` / `MaterialVariant` with high roughness contrast.
- **Audio & Voice Acting**:
  - Voice-acted radio transmissions for Vanguard-1, the stranded upper-ring squad, The Archivists, and The Detachment.
  - Spatialized industrial creaks, hull groans, depressurization hisses, and Acheron's low-frequency gravitational hum.
- **Optional ACS Asset Import**:
  - If specific weapon models/animations from `acs2.0.1.rbxl` are desired over XSF's built-in 100+ weapons, convert them once via `ServerStorage.XSF_Tools.ImportACS` into `ReplicatedStorage.XSF.Weapons`.
- **Performance & Optimization Pass**:
  - Texture atlas reuse across modular kits.
  - Strict shadow-casting light audit (`Shadows = true` only on key directional and critical accent lights).
  - `StreamingEnabled` radius tuning and client-side debris/decal pooling.

---

## 3. Execution Steps

1. Build reusable PBR modular wall, floor, catwalk, and airlock kits in Studio; replace greybox blocks chapter by chapter (I → V).
2. Integrate voice-acted radio logs and black-box audio files into `RadioService.luau` and `AudioController.luau` with radio static/time-dilation distortion filters.
3. Optionally import/curate final weapon & attachment visuals via XSF `ImportACS` or `XSF.Weapons`.
4. Run Roblox Studio MicroProfiler & Render Stats across all 5 chapters to lock 60 FPS across heavy combat and Chapter V debris scenes.
5. Conduct final end-to-end QA playthrough (both Chapter V endings) and tag `v1.0` release on `Aarav7162/perihelion`.

---

## 4. Acceptance Criteria

- [ ] All 5 chapters use final PBR materials and `Future` lighting with zero remaining greybox placeholders.
- [ ] Full voice-acted radio narrative and spatial horror soundscape play cleanly without clipping.
- [ ] Game holds a steady 60 FPS across heavy combat and Chapter V debris scenes with `StreamingEnabled` active.
- [ ] Release build tagged and pushed to `https://github.com/Aarav7162/perihelion`.
