> **Moved:** Active development has moved to the unified monorepo: https://github.com/victor-pine-dev/StarfieldMods (`FrontierRestoration/`). This repository is archived as a historical mirror.

# Frontier Restoration (Starfield Mod)

**Frontier Restoration** is a pure **Creation Kit + Papyrus** mod for *Starfield* (PC / Steam) that lets you reclaim abandoned mines, surface outposts, and space stations—restoring order, flipping turrets/robots to your side, installing pre-furnished facility modules without tedious item-by-item placing, and staffing operations that generate credits and supplies.

Zero SFSE / C++ dependencies—meaning it survives Starfield game updates cleanly and is easy to build and tweak inside the official Steam Creation Kit.

---

## Core Features (v1)

- **Works Anywhere (Mines, Outposts & Space Stations):** Clear out hostiles within 60 m and deploy a **Restoration Relay** from your Aid inventory (both interiors and exteriors).
- **Multi-Site Command Slate:** Automatically granted on load alongside 1 starter Relay. Check all restored sites across the galaxy, wire all pending credits remotely, order additional Relays, or deploy module bundles right at your feet.
- **3-Stage Restoration Loop:**
  1. **Stage 1 — Claim & Clean Up:** Clears corpses, flips surviving turrets/robots to friendly, and locks in site security.
  2. **Stage 2 — Facility Role & Yield Locker:** Specialize the site as a **Mining Operation** (Credits + Ore), **Salvage / Trade Depot** (Higher Credits + Meds/Ammo), **Research Outpost** (Credits + Rare Components), or **Agricultural / Hydroponics Farm** (Credits + Organics/Water/Food), and unlock pre-furnished module bundles.
  3. **Stage 3 — Staff & Passive Operations:** Pick a faction flavor (**Independent Colonists**, **UC Security**, **Freestar Deputies**, or **Homestead Farmers (L.I.S.T.)**), spawn Essential allied workers and guards who sandbox around your site, and start a 24-hour game-time production cycle.
- **Hybrid Contractor Costs:** Pay full **Credits** (*Contractor Supply Drop*, zero material hauling) *or* discounted **Credits + Basic Materials** (Iron, Aluminum, Zero Wire) on every stage and module.
- **Walk-and-Place Module Bundles:** Walk to any clear spot inside your reclaimed mine or station (within 60 m of the console), open the Command Slate, and spawn a neatly arranged, pre-furnished **Workshop Bay**, **Trade & Yield Hub**, **Crew Quarters**, **Research / Med Bay**, **Hydroponics Bay (Indoor)**, or **Outdoor Farm Plots & Greenhouse** facing you—with free 1-click Pack Up & Reposition.
- **Toggleable Respawn Control:** Each site defaults to **Auto-Secure** (quietly suppresses cell-reset hostiles on arrival so your base stays peaceful) or can be switched to **Allow Raids** if you want defense fights alongside your hired guards.

---

## Repository Structure

```text
FrontierRestoration/
├── docs/
│   ├── DESIGN.md                 # Architecture, cost tables, module layouts, CE2 rules
│   └── CREATION_KIT_GUIDE.md     # Step-by-step Windows Creation Kit wiring & testing guide
├── plugin/
│   └── FrontierRestoration.esm/  # Spriggit YAML source for every Form, Menu, NPC, Quest & Property
├── scripts/
│   ├── spriggit.sh               # One-command YAML <-> .esm serialize / build / deploy helper
│   ├── compile_scripts.ps1       # Windows PowerShell helper to deploy & compile all .psc -> .pex
│   ├── deploy_to_starfield.ps1   # Copies .psc files into Starfield\Data\Scripts\Source\
│   └── Source/User/
│       ├── FR_ManagerQuestScript.psc
│       ├── FR_ModuleSpawnerScript.psc
│       ├── FR_SiteConsoleScript.psc
│       ├── FR_RelayEffectScript.psc
│       └── FR_CommandSlateEffectScript.psc
├── .gitignore
├── LICENSE
└── README.md
```

---

## Spriggit Workflow (Edit Plugin as YAML — No CK Clicking!)

All records inside `FrontierRestoration.esm` are tracked as human-readable YAML under `plugin/FrontierRestoration.esm/` via **Spriggit** (`0.41.0` + `Spriggit.Yaml.Starfield`).

```powershell
# Windows PowerShell — 1-command YAML -> .esm + Papyrus compile + deploy
.\scripts\spriggit.ps1 deploy

# Rebuild & deploy .esm only (add -Compile to also recompile .psc -> .pex)
.\scripts\spriggit.ps1 build

# After making visual/3D edits in Creation Kit -> sync binary .esm back to YAML
.\scripts\spriggit.ps1 serialize
```

```bash
# WSL / Linux — After editing YAML files under plugin/FrontierRestoration.esm/ -> rebuild & deploy .esm
./scripts/spriggit.sh build

# After making visual/3D edits in Creation Kit -> sync binary .esm back to YAML
./scripts/spriggit.sh serialize
```

*(Override `STARFIELD_DATA` if your Starfield `Data/` folder is elsewhere. `.tools/` holds the local Spriggit CLI and backups and is gitignored.)*

---

## Quick Start (Windows PC / Steam)

1. Install **Starfield** and **Starfield Creation Kit** from Steam.
2. Clone this repo on your Windows PC.
3. Run PowerShell in the repo root to copy all `.psc` scripts into your game folder:
   ```powershell
   .\scripts\deploy_to_starfield.ps1
   ```
4. Follow [`docs/CREATION_KIT_GUIDE.md`](docs/CREATION_KIT_GUIDE.md) to create `FrontierRestoration.esm`, wire the forms, click **Auto-Fill All** on the script properties, compile, and test in-game.

---

## Roadmap (v2 Ideas)

- **Room-by-Room Home Contractor:** Pay credits in-game to furnish whole rooms at once inside the Nesoi Dream Home and player outpost habs (via `EnableParent` markers).
- **Flagship Handcrafted Restoration Site:** A dedicated multi-room abandoned mine/station with physical visual repairs (lights, cleared rubble, restored doors) tied to each restoration stage.
