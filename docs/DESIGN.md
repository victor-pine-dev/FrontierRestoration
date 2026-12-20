# Frontier Restoration — Architecture & Design

## 1. Design Philosophy

**Frontier Restoration** avoids fragile C++ / SFSE memory hooks by keeping 100% of gameplay logic inside official **Creation Kit records + Papyrus scripts**.

Instead of hijacking Starfield's restricted vanilla Outpost Build Mode inside procedural Points of Interest (POIs), players deploy a self-contained **Restoration Console** anywhere—including interior mines and space stations—and expand it via **staged contractor upgrades** and **walk-and-place pre-furnished module bundles**.

---

## 2. Creation Engine 2 (Starfield) Technical Rules

1. **Metric Units:** Starfield Papyrus uses **meters** for `FindAllReferencesWithKeyword` radii and `MoveTo` coordinate offsets (unlike Skyrim/Fallout 4 game units).
   - Hostile/cleanup scan radius: `60.0` meters.
   - Minimum distance between restored consoles: `40.0` meters.
   - AI Sandbox radius around site console: `25.0` meters.
2. **Trig & Rotation Math:** `Math.Sin` and `Math.Cos` take **degrees**. In Creation Engine world space, Z-yaw `0°` faces `+Y` (North) and `90°` faces `+X` (East):
   - `forward = (Sin(yaw), Cos(yaw))`
   - `right = (Cos(yaw), -Sin(yaw))`
   - `worldOffset = rightOffset * right + forwardOffset * forward`
   - Module pieces are placed with `PlaceAtMe(form, 1, abForcePersist=true, abInitiallyDisabled=false, abDeleteWhenAble=false)` so Starfield never prematurely unloads or garbage-collects placed furniture.
3. **Persistence & Staff AI:**
   - All spawned consoles, module pieces, and hired staff are added to dedicated `RefCollectionAlias`es on `FR_ManagerQuest`.
   - Staff NPCs are linked to their site console via `SetLinkedRef(consoleRef, FR_LinkSiteHome)` and run `FR_Pkg_SiteSandbox` (Sandbox near linked ref).
4. **Safe Cleanup:**
   - Mod-spawned objects (modules, staff, dismantled console) use `DisableNoWait(false)` followed by `Delete()`.
   - Vanilla world references (corpses and respawned enemies) only use `DisableNoWait(false)`—never `Delete()`—to avoid dangling engine references.

---

## 3. Script Architecture

```text
[Aid: FR_CommandSlate] ──▶ FR_CommandSlateEffectScript ──┐
                                                         ▼
[Aid: FR_RestorationRelay] ──▶ FR_RelayEffectScript ──▶ FR_ManagerQuest (FR_ManagerQuestScript + FR_ModuleSpawnerScript)
                                                         ▲
                                                         │ registers / queries / wires credits
                                                         ▼
                                               FR_SiteConsoleScript (per restored site)
```

- **`FR_ManagerQuestScript`** (`Quest`): Grants starter slate & relay on first load, tracks all `FR_SiteConsoleScript` instances in `ActiveSites`, shows the pocket Command Slate menu, handles Hybrid Contractor payments, wires remote credits, and orders new Relays.
- **`FR_ModuleSpawnerScript`** (`Quest`, attached to the same `FR_ManagerQuest`): Spawns and despawns multi-piece pre-furnished bundles using local `(right, forward, z, yawDelta)` meter offsets relative to the player's position and facing.
- **`FR_SiteConsoleScript`** (`ObjectReference`): Attached to each deployed `FR_SiteConsole`. Owns site name, restoration stage (`0..3`), role (`1..3`), faction flavor (`1..3`), `AllowRaids` toggle, `OnCellLoad` auto-security/cleanup, 24h game-time yield timer, staff spawning, and full site dismantle.
- **`FR_RelayEffectScript`** (`ActiveMagicEffect`): Validates spacing (`40 m`) and clear radius (`60 m` for live hostiles across NPCs, Creatures, Robots, Turrets), then deploys `FR_SiteConsole` 1.8 m in front of the player (or refunds the Relay with a count of remaining hostiles).
- **`FR_CommandSlateEffectScript`** (`ActiveMagicEffect`): Re-adds the slate silently so it acts as a reusable pocket device, then opens the Command Slate menu.

---

## 4. Progression, Hybrid Costs & Yields

### Restoration Stages

| Stage | Name | Contractor Drop (Credits Only) | Scavenger Discount (Credits + Materials) | Effect |
| :---: | :--- | :--- | :--- | :--- |
| **0 → 1** | Secure & Clean Up | `2,500 cr` | `1,000 cr` + 10 Iron, 10 Aluminum, 4 Zero Wire | Clears corpses, flips turrets/robots friendly, enables Auto-Secure on cell load |
| **1 → 2** | Role & Modules | `5,000 cr` | `2,000 cr` + 15 Iron, 15 Aluminum, 8 Zero Wire | Choose Site Role, spawns Yield Locker, unlocks Walk-and-Place Module Bundles |
| **2 → 3** | Staff & Operations | `7,500 cr` | `3,000 cr` + 20 Iron, 20 Aluminum, 10 Zero Wire | Choose Faction Flavor, spawns 2 Workers + 2 Guards, starts 24h yield timer |

### Site Roles (24 in-game hour cycle once Stage 3)

| Role ID | Name | Credits / Cycle | Physical Yield Reward |
| :---: | :--- | :---: | :--- |
| `1` | Mining Operation | `1,200 cr` | `FR_Yield_Mining` (Ores / minerals leveled list) |
| `2` | Salvage / Trade Depot | `1,800 cr` | `FR_Yield_Salvage` (Ammo / meds / salvage leveled list) |
| `3` | Research Outpost | `1,400 cr` | `FR_Yield_Research` (Rare components / manufactured parts leveled list) |
| `4` | Agricultural / Hydroponics Farm | `1,300 cr` | `FR_Yield_Farming` (Nutrient, Fiber, Structural, Membrane, Water, Bread & Chunks food) |

### Staff Faction Flavors (Stage 3)

| Flavor ID | Name | Worker / Guard NPCs |
| :---: | :--- | :--- |
| `1` | Independent Colonists | `FR_NPC_IndepWorker` / `FR_NPC_IndepGuard` |
| `2` | UC Security | `FR_NPC_UCWorker` / `FR_NPC_UCGuard` |
| `3` | Freestar Deputies | `FR_NPC_FSWorker` / `FR_NPC_FSGuard` |
| `4` | Homestead Farmers (L.I.S.T.) | `FR_NPC_Farmer` / `FR_NPC_FarmGuard` |

---

## 5. Module Bundle Layouts (Meter Offsets Relative to Player)

Every bundle spawns facing the player (`anchor`) starting ~2.2 m ahead:

| Bundle | Contractor Cost | Discount Cost | Spawned Pieces `(right, forward, z, yawDelta)` |
| :--- | :--- | :--- | :--- |
| **1: Workshop Bay** | `3,500 cr` | `1,500 cr` + 12 Fe / 12 Al / 6 ZW | Industrial Bench `(-1.6, 2.5, 0, 180)`, Weapon Bench `(0.0, 2.7, 0, 180)`, Spacesuit Bench `(1.6, 2.5, 0, 180)`, Supply Crate `(2.7, 2.0, 0, -135)`, Work Light `(0.0, 2.1, 0, 0)` |
| **2: Trade & Yield Hub** | `3,000 cr` | `1,200 cr` + 10 Fe / 10 Al / 6 ZW | Trade Kiosk `(-0.9, 2.6, 0, 180)`, Yield/Cargo Crate `(0.9, 2.6, 0, 180)`, Supply Crate `(2.1, 2.1, 0, -135)`, Work Light `(0.0, 2.0, 0, 0)` |
| **3: Crew Quarters** | `2,500 cr` | `1,000 cr` + 10 Fe / 8 Al / 2 ZW | Bed 1 `(-1.8, 2.8, 0, 180)`, Bed 2 `(1.8, 2.8, 0, 180)`, Table `(0.0, 2.4, 0, 0)`, Chair 1 `(-0.8, 2.0, 0, 45)`, Chair 2 `(0.8, 2.0, 0, -45)`, Footlocker `(-1.8, 1.7, 0, 180)`, Work Light `(0.0, 1.8, 0, 0)` |
| **4: Research & Med Bay** | `3,500 cr` | `1,500 cr` + 10 Fe / 12 Al / 8 ZW | Research Lab `(-1.0, 2.6, 0, 180)`, Pharmaceutical Lab `(1.0, 2.6, 0, 180)`, Med Crate `(2.2, 2.1, 0, -135)`, Work Light `(0.0, 2.0, 0, 0)` |
| **5: Hydroponics Bay (Indoor)** | `3,000 cr` | `1,200 cr` + 10 Fe / 12 Al / 4 ZW | Hydro Tower `(-1.6, 2.7, 0, 180)`, Hydro Tower `(1.6, 2.7, 0, 180)`, Hydro Planter `(0.0, 2.8, 0, 180)`, Cooking Station `(-2.7, 2.0, 0, 135)`, Food Cooler `(2.6, 2.0, 0, -135)`, Hydro Bin `(0.0, 1.9, 0, 0)`, Work Light `(0.0, 2.2, 0, 0)` |
| **6: Outdoor Farm Plots & Greenhouse** | `3,500 cr` | `1,500 cr` + 12 Fe / 14 Al / 4 ZW | Greenhouse Dome `(-2.2, 4.0, 0, 180)`, Greenhouse Pod `(2.2, 4.0, 0, 180)`, Crop Planter `(0.0, 2.8, 0, 0)`, Crop Planter `(0.0, 4.6, 0, 0)`, Water Tank `(3.5, 2.5, 0, -135)`, Irrigation Drone `(-3.2, 2.5, 0, 135)`, Food Cooler `(-1.6, 2.0, 0, 180)` |
