# Phase 1 — Toolchain, XSF Import, Rojo Sync & GitHub Setup

**Goal**: Connect this workspace to [`https://github.com/Aarav7162/perihelion`](https://github.com/Aarav7162/perihelion), set up Rojo live sync, and import **XSF 3.0.0** (`XSF-3.0.0.rbxmx`) into the base Roblox Studio place file.

---

## 1. Prerequisites

- Git (`git`) and GitHub CLI (`gh`) installed.
- `gh auth login` completed for `Aarav7162`.
- Roblox Studio installed with the **Rojo** plugin enabled.
- `XSF-3.0.0.rbxmx` in `Downloads` (verified present).

---

## 2. Deliverables

- `rokit.toml` (pinning `rojo`, `selene`, `stylua`)
- `default.project.json` (mapping `src/` alongside XSF in Studio)
- `selene.toml` & `stylua.toml`
- `.gitignore` (excluding `*.rbxl.lock`, `*.tmp`, and heavy binary place/model files)
- Skeleton `src/` tree:
  - `src/server/init.server.luau`
  - `src/client/init.client.luau`
  - `src/shared/Bootstrap.luau`
  - `src/character/`
- Local Git repo connected to `https://github.com/Aarav7162/perihelion.git` (`main` branch pushed).
- Base `PERIHELION.rbxl` in Studio with `XSF-3.0.0.rbxmx` unpacked into `ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`, and `ServerStorage` + `Lighting.Technology = Future`.

---

## 3. Execution Steps

1. **Install Rokit & Rojo Toolchain**:
   - Install **Rokit**, create `rokit.toml`, and run `rokit install` (`rojo`, `selene`, `stylua`).
2. **Initialize Rojo Project & Git**:
   - Create `default.project.json`, `.gitignore`, `selene.toml`, `stylua.toml`, and skeleton `src/` entry points.
   - `git init -b main`, add remote `origin https://github.com/Aarav7162/perihelion.git`, and push initial docs/scaffold.
3. **Import XSF 3.0.0 into Studio**:
   - Open a new Roblox Studio place (`PERIHELION.rbxl`).
   - Drag/insert `XSF-3.0.0.rbxmx` and place its contents into their matching services (`ReplicatedStorage/XSF`, `ServerScriptService/XSF`, `StarterPlayer/StarterPlayerScripts/XSF_Boot`, `ServerStorage/XSF_Tools`).
   - Set `Lighting.Technology = Enum.Technology.Future`.
4. **Verify Live Studio Sync**:
   - Run `rojo serve`.
   - Connect the Rojo plugin in Studio (`localhost:34872`), edit a test print in `src/client/init.client.luau`, and confirm Studio updates immediately without touching XSF scripts.

---

## 4. Acceptance Criteria

- [ ] `rojo serve` runs cleanly and live-syncs `src/` into `PERIHELION_Shared`, `PERIHELION_Server`, `PERIHELION_Client`, and `PERIHELION_Character`.
- [ ] XSF 3.0.0 boots cleanly in Studio Play Solo with zero errors.
- [ ] `selene src/` and `stylua --check src/` pass.
- [ ] Initial commit is pushed to `https://github.com/Aarav7162/perihelion`.
