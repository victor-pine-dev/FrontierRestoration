# Creation Kit Build Guide — Frontier Restoration

Follow these steps on your **Windows PC (Steam)** to wire `FrontierRestoration.esm` around the Papyrus scripts in this repo.

All property names in the scripts use exact `FR_...` EditorIDs so Creation Kit's **Auto-Fill All** button binds nearly everything automatically.

---

## Step 1: Prerequisites & Script Deployment

1. Install **Starfield** and **Starfield Creation Kit** from Steam.
2. Launch Starfield Creation Kit once so it extracts/initializes its folders.
   - *Tip:* If Creation Kit says base Papyrus source files are missing when compiling, extract `Scripts/Source/` from `Tools\ContentResources.zip` into your Starfield `Data\` folder (so `Data\Scripts\Source\Starfield_Papyrus_Flags.flg` and base `.psc` headers exist).
3. Clone this repository on Windows and run:
   ```powershell
   .\scripts\deploy_to_starfield.ps1
   ```
   *(Pass `-StarfieldPath "D:\SteamLibrary\steamapps\common\Starfield"` if your game is on another drive.)*
4. Open Starfield Creation Kit:
   - **File → Data...** → double-click `Starfield.esm` → click **OK**.
   - Click **File → Save** immediately and name your plugin **`FrontierRestoration.esm`** (Creation Kit defaults to `.esm` master format in Starfield; you can set it as a Small Master or standard Master).

---

## Step 2: Compile the Scripts First

Before attaching scripts to forms, verify all 5 scripts compile cleanly:
1. In Creation Kit top bar: **Gameplay → Compile Papyrus Scripts...**
2. Filter by `FR_` and select all 5 scripts:
   - `FR_ManagerQuestScript`
   - `FR_ModuleSpawnerScript`
   - `FR_SiteConsoleScript`
   - `FR_RelayEffectScript`
   - `FR_CommandSlateEffectScript`
3. Click **Compile**. All 5 should report `0 errors`.

---

## Step 3: Create Forms in Exact Order

### 3.1 Keyword
- **Miscellaneous → Keyword** → Right-click → **New**:
  - EditorID: `FR_LinkSiteHome` (Type: `LinkCustom` / default).

### 3.2 Faction
- **Character → Faction** → Right-click → **New**:
  - EditorID: `FR_AllyFaction`
  - Name: `Frontier Restoration Staff`
  - In **Interfaction Relations**, add `PlayerFaction` with reaction **`Ally`** (or **`Friend`**).

### 3.3 AI Package (Staff Sandboxing)
- **Character → Package** → Right-click → **New**:
  - EditorID: `FR_Pkg_SiteSandbox`
  - Package Template: **`Sandbox`**
  - **Location** tab / parameter: **`Near Linked Reference`** → Keyword = `FR_LinkSiteHome`, Radius = `25` (meters).
  - Flags: allow sitting/using furniture/idles (`Sandbox` defaults are fine).

### 3.4 Staff NPC Templates (6 ActorBases)
Duplicate clean vanilla NPCs so they already have outfits, voices, and combat stats:
- Search in **Actors → Actor** for a vanilla Miner/Colonist, UC Security guard/officer, and Freestar Ranger/Deputy.
- Duplicate each (`Right-click → Duplicate`), rename the **EditorID**, check **Essential**, and set Faction to `FR_AllyFaction`:
  - `FR_NPC_IndepWorker` (Name: `Frontier Miner`)
  - `FR_NPC_IndepGuard` (Name: `Frontier Guard`)
  - `FR_NPC_UCWorker` (Name: `UC Technician`)
  - `FR_NPC_UCGuard` (Name: `UC Security Officer`)
  - `FR_NPC_FSWorker` (Name: `Freestar Tech`)
  - `FR_NPC_FSGuard` (Name: `Freestar Deputy`)

### 3.5 Yield Leveled Lists (3 LeveledItems)
- **Items → LeveledItem** → Right-click → **New** for each:
  - `FR_Yield_Mining`: Add 5–10x Iron, Aluminum, Copper, Nickel, Lead (Check `Calculate for each item in count` / `Use All` as desired).
  - `FR_Yield_Salvage`: Add Med Packs, common ammo boxes, Digipicks, Zero Wire.
  - `FR_Yield_Research`: Add Adaptive Frame, Austenitic Manifold, Monopropellant, Semimetal Wafer.

### 3.6 Site Console Activator
- **WorldObjects → Activator**: Find a clean vanilla console/kiosk mesh (e.g., search `Kiosk` or `Terminal` or `Outpost` console), **Duplicate** it:
  - EditorID: `FR_SiteConsole`
  - Name: `Restoration Console`
  - Activate Text Override: `Manage Facility`
  - *(We will attach `FR_SiteConsoleScript` to it in Step 4.)*

### 3.7 Messages (Exact Button Order!)
Go to **Miscellaneous → Message** and create each with **Message Box** checked.  
**CRITICAL:** Keep buttons in exact `0, 1, 2...` order—Papyrus matches `Show()` return values by 0-based index!

1. **`FR_Msg_SlateMain`**
   - Message Text: `Frontier Command Slate — Active Sites: %.0f`
   - Buttons:
     - `0`: `Site Status Report`
     - `1`: `Wire All Pending Credits`
     - `2`: `Deploy / Move Module Bundle Here`
     - `3`: `Order Restoration Relay`
     - `4`: `Close`

2. **`FR_Msg_HybridPay`**
   - Message Text: `Contractor Cost: %.0f Credits (Supply Drop) OR %.0f Credits + %.0f Iron, %.0f Aluminum, %.0f Zero Wire.`
   - Buttons:
     - `0`: `Pay Full Credits (Contractor Drop)`
     - `1`: `Pay Discount Credits + Materials`
     - `2`: `Cancel`

3. **`FR_Msg_DeployModule`**
   - Message Text: `Select a Module Bundle to deploy facing you (or Pack Up an existing bundle).`
   - Buttons:
     - `0`: `Workshop Bay`
     - `1`: `Trade & Yield Hub`
     - `2`: `Crew Quarters`
     - `3`: `Research & Med Bay`
     - `4`: `Cancel`

4. **`FR_Msg_OrderRelay`**
   - Message Text: `Order a new Restoration Relay for %.0f Credits?`
   - Buttons:
     - `0`: `Order Relay`
     - `1`: `Cancel`

5. **`FR_Msg_ConsoleMain`**
   - Message Text: `Restoration Console — Stage: %.0f | Role: %.0f | Pending: %.0f cr | Staff: %.0f`
   - Buttons:
     - `0`: `Advance Restoration Stage`
     - `1`: `Collect Pending Yields`
     - `2`: `Security & Cleanup`
     - `3`: `Deploy / Move Module Bundle Here`
     - `4`: `Dismantle & Pack Up Site`
     - `5`: `Close`

6. **`FR_Msg_ChooseRole`**
   - Message Text: `Choose this facility's operational role:`
   - Buttons:
     - `0`: `Mining Operation (1200 cr + Ore)`
     - `1`: `Salvage / Trade Depot (1800 cr + Meds/Ammo)`
     - `2`: `Research Outpost (1400 cr + Components)`
     - `3`: `Cancel`

7. **`FR_Msg_ChooseFaction`**
   - Message Text: `Choose who will staff and guard this facility:`
   - Buttons:
     - `0`: `Independent Colonists`
     - `1`: `UC Security`
     - `2`: `Freestar Deputies`
     - `3`: `Cancel`

8. **`FR_Msg_Security`**
   - Message Text: `Security Mode (0 = Auto-Secure, 1 = Allow Raids): %.0f`
   - Buttons:
     - `0`: `Toggle Auto-Secure / Allow Raids`
     - `1`: `Run Cleanup & Hack Turrets/Bots Now`
     - `2`: `Back`

9. **`FR_Msg_ConfirmDismantle`**
   - Message Text: `Dismantle this site? All spawned modules and staff will be packed up and your Restoration Relay refunded.`
   - Buttons:
     - `0`: `Confirm Dismantle`
     - `1`: `Cancel`

### 3.8 Magic Effects, Aid Items & Workbench Recipe
Create two **Magic → Magic Effect** records (`Effect Archetype = Script`, `Casting Type = Fire and Forget`, `Delivery = Self`):
1. `FR_MGEF_CommandSlate` → attach script `FR_CommandSlateEffectScript`
2. `FR_MGEF_RestorationRelay` → attach script `FR_RelayEffectScript`

Create two **Items → Aid (Potion)** records (duplicate a simple Slate/Aid item or use a slate/beacon mesh):
1. `FR_CommandSlate` (Name: `Frontier Command Slate`, Weight: `0.1`, Value: `0`, Effects: `FR_MGEF_CommandSlate`)
2. `FR_RestorationRelay` (Name: `Restoration Relay`, Weight: `0.5`, Value: `1500`, Effects: `FR_MGEF_RestorationRelay`)

Create one **Items → Constructible Object** (`FR_COBJ_RestorationRelay`) so you can craft extra Relays at any Industrial Workbench:
- Created Object: `FR_RestorationRelay`
- Workbench Keyword: `WorkbenchIndustrialKeyword` (search `Industrial` in Workbench Keyword)
- Ingredients: e.g. `4 Iron`, `4 Aluminum`, `2 Zero Wire`

### 3.9 Central Manager Quest
- **Character → Quest** → Right-click → **New**:
  - EditorID: `FR_ManagerQuest`
  - Check **Start Game Enabled** and **Run Once**.
  - On the **Quest Aliases** tab, create 3 **`RefCollectionAlias`** entries (all marked **Optional** and **Allow Reuse in Quest**):
    1. `FR_Alias_Consoles`
    2. `FR_Alias_Modules`
    3. `FR_Alias_Staff` → Check **Essential**, and add Package **`FR_Pkg_SiteSandbox`**!

---

## Step 4: Attach Scripts & Auto-Fill Properties

1. **`FR_ManagerQuest` → Scripts tab**:
   - Add **`FR_ManagerQuestScript`** → click **Properties** → click **Auto-Fill All**.
   - Manually fill the 3 vanilla resource properties + Credits:
     - `Credits001`: `Credits001` (`0000000F`)
     - `MatIron`: vanilla `Iron` (`ResourceIron` / `Inorg_Common_Iron` — pick the actual inventory `MiscObject` ore/resource `Iron`)
     - `MatAluminum`: vanilla `Aluminum`
     - `MatZeroWire`: vanilla `ZeroWire`
   - Add **`FR_ModuleSpawnerScript`** to the **same** `FR_ManagerQuest` → click **Properties** and pick clean vanilla Furniture/Container/Light forms for each `FR_Mod_*` slot (e.g., `OutpostWorkbenchIndustrial`, `OutpostWorkbenchWeapon`, `OutpostWorkbenchSpacesuit`, `OutpostResearchLab`, `OutpostPharmaLab`, `TradeAuthorityKiosk`, `OutpostStorageCrate`, `Bed`, `Table`, `Chair`, `WorkLight`).

2. **`FR_SiteConsole` Activator → Scripts panel**:
   - Add **`FR_SiteConsoleScript`** → click **Properties** → **Auto-Fill All**.
   - Manually pick:
     - `FR_ManagerQuest`: `FR_ManagerQuest`
     - `FR_DefaultYieldLocker`: a clean vanilla Cargo/Storage crate `Form`
     - `ActorTypeNPC`, `ActorTypeCreature`, `ActorTypeRobot`, `ActorTypeTurret`: vanilla `ActorType*` Keywords.

3. **`FR_MGEF_RestorationRelay` → Script Properties**:
   - Click **Properties** → **Auto-Fill All**, then set `FR_ManagerQuest` and the 4 `ActorType*` Keywords.

4. **`FR_MGEF_CommandSlate` → Script Properties**:
   - Click **Properties** → **Auto-Fill All**, then set `FR_ManagerQuest`.

5. **Save `FrontierRestoration.esm`!**

---

## Step 5: Enable & Test In-Game

1. Enable `FrontierRestoration.esm` in Starfield's **Creations → Load Order** (or your mod manager like MO2 / Vortex).
2. *(Recommended for debugging)* Enable Papyrus logging in `Documents\My Games\Starfield\StarfieldCustom.ini`:
   ```ini
   [Papyrus]
   bEnableLogging=1
   bEnableTrace=1
   bLoadDebugInformation=1
   ```
   Logs appear at `Documents\My Games\Starfield\Logs\Script\Papyrus.0.log`.
3. Load your save:
   - Verify **Frontier Command Slate** and **Restoration Relay** appear in your **Aid** tab.
   - Fast-travel to any abandoned mine, surface POI, or derelict station, clear hostiles, and activate the **Restoration Relay**.
   - Advance Stage 0 → 1 → 2 → 3 on the console, open the Command Slate to deploy a **Workshop Bay** facing you, and verify workers/guards sandbox around the facility!
