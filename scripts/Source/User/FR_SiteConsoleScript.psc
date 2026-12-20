ScriptName FR_SiteConsoleScript Extends ObjectReference
{Attached to each deployed FR_SiteConsole. Manages restoration stages, security/cleanup, staff spawning, game-time yields, module bundles, and dismantling.}

Group CoreLinks
    FR_ManagerQuestScript Property FR_ManagerQuest Auto Const
    Form Property FR_DefaultYieldLocker Auto Const
EndGroup

Group Menus
    Message Property FR_Msg_ConsoleMain Auto Const
    Message Property FR_Msg_ChooseRole Auto Const
    Message Property FR_Msg_ChooseFaction Auto Const
    Message Property FR_Msg_Security Auto Const
    Message Property FR_Msg_ConfirmDismantle Auto Const
EndGroup

Group ScanKeywords
    Keyword Property ActorTypeNPC Auto Const
    Keyword Property ActorTypeCreature Auto Const
    Keyword Property ActorTypeRobot Auto Const
    Keyword Property ActorTypeTurret Auto Const
EndGroup

Group StaffTemplates
    ActorBase Property FR_NPC_IndepWorker Auto Const
    ActorBase Property FR_NPC_IndepGuard Auto Const
    ActorBase Property FR_NPC_UCWorker Auto Const
    ActorBase Property FR_NPC_UCGuard Auto Const
    ActorBase Property FR_NPC_FSWorker Auto Const
    ActorBase Property FR_NPC_FSGuard Auto Const
    ActorBase Property FR_NPC_Farmer Auto Const
    ActorBase Property FR_NPC_FarmGuard Auto Const
EndGroup

Group YieldLists
    Form Property FR_Yield_Mining Auto Const
    Form Property FR_Yield_Salvage Auto Const
    Form Property FR_Yield_Research Auto Const
    Form Property FR_Yield_Farming Auto Const
EndGroup

Group Tuning
    Float Property ScanRadiusMeters = 60.0 Auto Const
    Float Property YieldIntervalHours = 24.0 Auto Const
EndGroup

String SiteName = "Frontier Outpost"
Int SiteStage = 0
Int SiteRole = 0
Int FactionFlavor = 1
Bool AllowRaids = false
Bool MenuBusy = false

Int PendingCredits = 0
Int PendingSupplyCycles = 0

ObjectReference YieldLockerRef
ObjectReference[] StaffRefs

Bool bBoughtWorkshop = false
Bool bBoughtTradeHub = false
Bool bBoughtCrew = false
Bool bBoughtResearch = false
Bool bBoughtHydroponics = false
Bool bBoughtOutdoorFarm = false

ObjectReference[] WorkshopRefs
ObjectReference[] TradeHubRefs
ObjectReference[] CrewRefs
ObjectReference[] ResearchRefs
ObjectReference[] HydroponicsRefs
ObjectReference[] OutdoorFarmRefs

; ============================================================================
; Lifecycle & Getters
; ============================================================================

Function InitializeSite(String asSiteName)
    If asSiteName != ""
        SiteName = asSiteName
    EndIf

    EnsureArrays()
    If FR_ManagerQuest != None
        FR_ManagerQuest.RegisterSite(Self)
    EndIf
EndFunction

Function EnsureArrays()
    If StaffRefs == None
        StaffRefs = new ObjectReference[0]
    EndIf
    If WorkshopRefs == None
        WorkshopRefs = new ObjectReference[0]
    EndIf
    If TradeHubRefs == None
        TradeHubRefs = new ObjectReference[0]
    EndIf
    If CrewRefs == None
        CrewRefs = new ObjectReference[0]
    EndIf
    If ResearchRefs == None
        ResearchRefs = new ObjectReference[0]
    EndIf
    If HydroponicsRefs == None
        HydroponicsRefs = new ObjectReference[0]
    EndIf
    If OutdoorFarmRefs == None
        OutdoorFarmRefs = new ObjectReference[0]
    EndIf
EndFunction

Int Function GetStage()
    Return SiteStage
EndFunction

String Function GetSiteName()
    Return SiteName
EndFunction

String Function GetRoleLabel()
    If SiteRole == 1
        Return "Mining"
    ElseIf SiteRole == 2
        Return "Salvage/Trade"
    ElseIf SiteRole == 3
        Return "Research"
    ElseIf SiteRole == 4
        Return "Agri-Farm"
    EndIf
    Return "Unassigned"
EndFunction

String Function GetStatusSummaryLine()
    String secMode = "Auto-Secure"
    If AllowRaids
        secMode = "Raids On"
    EndIf
    Int staffCount = 0
    If StaffRefs != None
        staffCount = StaffRefs.Length
    EndIf
    Return "- " + SiteName + " | Stage " + SiteStage + " (" + GetRoleLabel() + ") | " + secMode + " | Staff: " + staffCount + " | Pending: " + PendingCredits + " cr"
EndFunction

Int Function CollectCreditsRemote()
    Int amt = PendingCredits
    PendingCredits = 0
    Return amt
EndFunction

; ============================================================================
; Cell Load Auto-Security & Yield Timer
; ============================================================================

Event OnCellLoad()
    EnsureArrays()
    If SiteStage >= 1
        EnforceSiteSecurity(false)
    EndIf
EndEvent

Event OnTimerGameTime(Int aiTimerID)
    If aiTimerID == 1 && SiteStage >= 3
        Int cycleCredits = 1200
        If SiteRole == 2
            cycleCredits = 1800
        ElseIf SiteRole == 3
            cycleCredits = 1400
        ElseIf SiteRole == 4
            cycleCredits = 1300
        EndIf

        PendingCredits += cycleCredits
        PendingSupplyCycles += 1
        StartTimerGameTime(YieldIntervalHours, 1)
    EndIf
EndEvent

; ============================================================================
; Console Activation & Menu Loop
; ============================================================================

Event OnActivate(ObjectReference akActionRef)
    Actor player = Game.GetPlayer()
    If akActionRef != player || MenuBusy
        Return
    EndIf

    EnsureArrays()
    MenuBusy = true

    Bool keepOpen = true
    While keepOpen && FR_Msg_ConsoleMain != None
        Int staffCount = StaffRefs.Length
        Int choice = FR_Msg_ConsoleMain.Show(SiteStage as Float, SiteRole as Float, PendingCredits as Float, staffCount as Float)

        If choice == 0
            HandleAdvanceStage(player)
        ElseIf choice == 1
            CollectLocalYields(player)
        ElseIf choice == 2
            OpenSecurityMenu()
        ElseIf choice == 3
            If FR_ManagerQuest != None
                FR_ManagerQuest.OpenModuleDeployPrompt(player, Self)
            EndIf
        ElseIf choice == 4
            If ConfirmAndDismantle(player)
                keepOpen = false
            EndIf
        Else
            keepOpen = false
        EndIf
    EndWhile

    MenuBusy = false
EndEvent

; ============================================================================
; Stage Progression (0 -> 1 -> 2 -> 3)
; ============================================================================

Function HandleAdvanceStage(Actor akPlayer)
    If FR_ManagerQuest == None
        Return
    EndIf

    If SiteStage == 0
        ; Stage 0 -> 1: Secure & Clean Up
        If FR_ManagerQuest.TryPayHybridCost(2500, 1000, 10, 10, 4)
            SiteStage = 1
            EnforceSiteSecurity(true)
            Debug.Notification(SiteName + ": Stage 1 complete! Site secured and cleaned.")
        EndIf

    ElseIf SiteStage == 1
        ; Stage 1 -> 2: Choose Site Role + Spawn Yield Locker
        If FR_Msg_ChooseRole == None
            Return
        EndIf
        Int roleChoice = FR_Msg_ChooseRole.Show()
        If roleChoice < 0 || roleChoice > 3
            Return
        EndIf

        If FR_ManagerQuest.TryPayHybridCost(5000, 2000, 15, 15, 8)
            SiteRole = roleChoice + 1
            SiteStage = 2
            SpawnYieldLockerNearConsole()
            Debug.Notification(SiteName + ": Stage 2 complete (" + GetRoleLabel() + ")! Module Bundles unlocked via Command Slate.")
        EndIf

    ElseIf SiteStage == 2
        ; Stage 2 -> 3: Choose Faction Flavor + Hire Staff + Start Yield Timer
        If FR_Msg_ChooseFaction == None
            Return
        EndIf
        Int facChoice = FR_Msg_ChooseFaction.Show()
        If facChoice < 0 || facChoice > 3
            Return
        EndIf

        If FR_ManagerQuest.TryPayHybridCost(7500, 3000, 20, 20, 10)
            FactionFlavor = facChoice + 1
            SiteStage = 3
            SpawnInitialStaff()
            StartTimerGameTime(YieldIntervalHours, 1)
            Debug.Notification(SiteName + ": Stage 3 complete! Staff deployed and operations started.")
        EndIf

    Else
        Debug.Notification(SiteName + " is fully restored (Stage 3). Use the Command Slate to deploy Module Bundles.")
    EndIf
EndFunction

Function SpawnYieldLockerNearConsole()
    If YieldLockerRef != None || FR_DefaultYieldLocker == None
        Return
    EndIf

    FR_ModuleSpawnerScript spawner = None
    If FR_ManagerQuest != None
        spawner = FR_ManagerQuest.GetModuleSpawner()
    EndIf
    If spawner != None
        YieldLockerRef = spawner.SpawnRelative(Self, FR_DefaultYieldLocker, 1.3, 0.0, 0.0, 0.0, FR_ManagerQuest)
    Else
        YieldLockerRef = Self.PlaceAtMe(FR_DefaultYieldLocker, 1, true, false, false)
        YieldLockerRef.MoveTo(Self, 1.3, 0.0, 0.0, true)
    EndIf
EndFunction

; ============================================================================
; Staff Recruitment & AI Linking
; ============================================================================

Function SpawnInitialStaff()
    ActorBase workerBase = FR_NPC_IndepWorker
    ActorBase guardBase = FR_NPC_IndepGuard

    If FactionFlavor == 2
        workerBase = FR_NPC_UCWorker
        guardBase = FR_NPC_UCGuard
    ElseIf FactionFlavor == 3
        workerBase = FR_NPC_FSWorker
        guardBase = FR_NPC_FSGuard
    ElseIf FactionFlavor == 4
        workerBase = FR_NPC_Farmer
        guardBase = FR_NPC_FarmGuard
    EndIf

    SpawnStaffMember(workerBase, -1.5, 1.5)
    SpawnStaffMember(workerBase,  1.5, 1.5)
    SpawnStaffMember(guardBase,  -2.2, -1.2)
    SpawnStaffMember(guardBase,   2.2, -1.2)
EndFunction

Function SpawnStaffMember(ActorBase akBase, Float afOffsetX, Float afOffsetY)
    If akBase == None || FR_ManagerQuest == None
        Return
    EndIf

    Actor staff = Self.PlaceAtMe(akBase, 1, true, false, false) as Actor
    If staff == None
        Return
    EndIf

    staff.MoveTo(Self, afOffsetX, afOffsetY, 0.1, false)
    If FR_ManagerQuest.FR_Alias_Staff != None
        FR_ManagerQuest.FR_Alias_Staff.AddRef(staff)
    EndIf
    If FR_ManagerQuest.FR_LinkSiteHome != None
        staff.SetLinkedRef(Self, FR_ManagerQuest.FR_LinkSiteHome)
    EndIf
    If FR_ManagerQuest.FR_AllyFaction != None
        staff.AddToFaction(FR_ManagerQuest.FR_AllyFaction)
    EndIf

    staff.EvaluatePackage()
    StaffRefs.Add(staff)
EndFunction

; ============================================================================
; Yields Collection
; ============================================================================

Function CollectLocalYields(Actor akPlayer)
    If PendingCredits <= 0 && PendingSupplyCycles <= 0
        Debug.Notification("No pending yields yet. Check back after 24 in-game hours at Stage 3.")
        Return
    EndIf

    If PendingCredits > 0 && FR_ManagerQuest != None && FR_ManagerQuest.Credits001 != None
        akPlayer.AddItem(FR_ManagerQuest.Credits001, PendingCredits, false)
        Debug.Notification("Collected " + PendingCredits + " Credits from " + SiteName + ".")
        PendingCredits = 0
    EndIf

    If PendingSupplyCycles > 0
        Form yieldForm = FR_Yield_Mining
        If SiteRole == 2
            yieldForm = FR_Yield_Salvage
        ElseIf SiteRole == 3
            yieldForm = FR_Yield_Research
        ElseIf SiteRole == 4
            yieldForm = FR_Yield_Farming
        EndIf

        If yieldForm != None
            If YieldLockerRef != None
                YieldLockerRef.AddItem(yieldForm, PendingSupplyCycles, false)
                Debug.Notification("Deposited " + PendingSupplyCycles + " supply shipment(s) into the Yield Locker.")
            Else
                akPlayer.AddItem(yieldForm, PendingSupplyCycles, false)
            EndIf
        EndIf
        PendingSupplyCycles = 0
    EndIf
EndFunction

; ============================================================================
; Security, Cleanup & Turret/Robot Conversion
; ============================================================================

Function OpenSecurityMenu()
    If FR_Msg_Security == None
        Return
    EndIf

    Float modeNum = 0.0
    If AllowRaids
        modeNum = 1.0
    EndIf

    Int secChoice = FR_Msg_Security.Show(modeNum)
    If secChoice == 0
        AllowRaids = !AllowRaids
        If AllowRaids
            Debug.Notification(SiteName + ": Raids ENABLED. Your guards will defend against returning hostiles.")
        Else
            Debug.Notification(SiteName + ": Auto-Secure ENABLED. Returning hostiles will be suppressed.")
            EnforceSiteSecurity(true)
        EndIf
    ElseIf secChoice == 1
        EnforceSiteSecurity(true)
    EndIf
EndFunction

Function EnforceSiteSecurity(Bool abNotify)
    Int cleanedBodies = 0
    Int flippedTech = 0
    Int suppressedHostiles = 0

    cleanedBodies += ProcessKeywordSweep(ActorTypeNPC, false, abNotify)
    cleanedBodies += ProcessKeywordSweep(ActorTypeCreature, false, abNotify)
    flippedTech += ProcessKeywordSweep(ActorTypeRobot, true, abNotify)
    flippedTech += ProcessKeywordSweep(ActorTypeTurret, true, abNotify)

    ; Note: ProcessKeywordSweep handles dead bodies & tech conversion;
    ; suppressed hostiles are counted inside when !AllowRaids.
    If abNotify
        Debug.Notification("Security sweep complete (bodies/hostiles cleared: " + cleanedBodies + ", tech allied: " + flippedTech + ").")
    EndIf
EndFunction

Int Function ProcessKeywordSweep(Keyword akKeyword, Bool abIsTech, Bool abNotify)
    If akKeyword == None
        Return 0
    EndIf

    Actor player = Game.GetPlayer()
    ObjectReference[] found = Self.FindAllReferencesWithKeyword(akKeyword, ScanRadiusMeters)
    If found == None
        Return 0
    EndIf

    Int affected = 0
    Int i = 0
    While i < found.Length
        Actor act = found[i] as Actor
        If act != None && act != player && StaffRefs.Find(act) < 0
            If act.IsDead()
                act.DisableNoWait(false)
                affected += 1
            ElseIf abIsTech
                If act.IsHostileToActor(player)
                    act.StopCombat()
                    act.RemoveFromAllFactions()
                    If FR_ManagerQuest != None && FR_ManagerQuest.FR_AllyFaction != None
                        act.AddToFaction(FR_ManagerQuest.FR_AllyFaction)
                    EndIf
                    act.EvaluatePackage()
                    affected += 1
                EndIf
            ElseIf !AllowRaids && act.IsHostileToActor(player)
                act.StopCombat()
                act.DisableNoWait(false)
                affected += 1
            EndIf
        EndIf
        i += 1
    EndWhile

    Return affected
EndFunction

; ============================================================================
; Walk-and-Place Module Bundle Integration
; ============================================================================

Function DeployOrToggleModule(Int aiBundleType, ObjectReference akAnchor)
    EnsureArrays()
    If SiteStage < 2
        Debug.Notification("Reach Stage 2 first before deploying modules.")
        Return
    EndIf

    If FR_ManagerQuest == None
        Return
    EndIf

    FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
    If spawner == None
        Return
    EndIf

    If aiBundleType == 1
        If WorkshopRefs.Length > 0
            spawner.DespawnBundle(WorkshopRefs, FR_ManagerQuest)
            Debug.Notification("Workshop Bay packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtWorkshop
            If !FR_ManagerQuest.TryPayHybridCost(3500, 1500, 12, 12, 6)
                Return
            EndIf
            bBoughtWorkshop = true
        EndIf
        WorkshopRefs = spawner.SpawnBundle(1, akAnchor, FR_ManagerQuest)
        Debug.Notification("Workshop Bay deployed!")

    ElseIf aiBundleType == 2
        If TradeHubRefs.Length > 0
            spawner.DespawnBundle(TradeHubRefs, FR_ManagerQuest)
            Debug.Notification("Trade & Yield Hub packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtTradeHub
            If !FR_ManagerQuest.TryPayHybridCost(3000, 1200, 10, 10, 6)
                Return
            EndIf
            bBoughtTradeHub = true
        EndIf
        TradeHubRefs = spawner.SpawnBundle(2, akAnchor, FR_ManagerQuest)
        Debug.Notification("Trade & Yield Hub deployed!")

    ElseIf aiBundleType == 3
        If CrewRefs.Length > 0
            spawner.DespawnBundle(CrewRefs, FR_ManagerQuest)
            Debug.Notification("Crew Quarters packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtCrew
            If !FR_ManagerQuest.TryPayHybridCost(2500, 1000, 10, 8, 2)
                Return
            EndIf
            bBoughtCrew = true
        EndIf
        CrewRefs = spawner.SpawnBundle(3, akAnchor, FR_ManagerQuest)
        Debug.Notification("Crew Quarters deployed!")

    ElseIf aiBundleType == 4
        If ResearchRefs.Length > 0
            spawner.DespawnBundle(ResearchRefs, FR_ManagerQuest)
            spawner.DespawnBundle(HydroponicsRefs, FR_ManagerQuest)
            spawner.DespawnBundle(OutdoorFarmRefs, FR_ManagerQuest)
            Debug.Notification("Research & Med Bay packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtResearch
            If !FR_ManagerQuest.TryPayHybridCost(3500, 1500, 10, 12, 8)
                Return
            EndIf
            bBoughtResearch = true
        EndIf
        ResearchRefs = spawner.SpawnBundle(4, akAnchor, FR_ManagerQuest)
        Debug.Notification("Research & Med Bay deployed!")

    ElseIf aiBundleType == 5
        If HydroponicsRefs.Length > 0
            spawner.DespawnBundle(HydroponicsRefs, FR_ManagerQuest)
            Debug.Notification("Hydroponics Bay packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtHydroponics
            If !FR_ManagerQuest.TryPayHybridCost(3000, 1200, 10, 12, 4)
                Return
            EndIf
            bBoughtHydroponics = true
        EndIf
        HydroponicsRefs = spawner.SpawnBundle(5, akAnchor, FR_ManagerQuest)
        Debug.Notification("Hydroponics Bay (Indoor) deployed!")

    ElseIf aiBundleType == 6
        If OutdoorFarmRefs.Length > 0
            spawner.DespawnBundle(OutdoorFarmRefs, FR_ManagerQuest)
            Debug.Notification("Outdoor Farm Plots & Greenhouse packed up. Deploy again anywhere within 60m to reposition.")
            Return
        EndIf
        If !bBoughtOutdoorFarm
            If !FR_ManagerQuest.TryPayHybridCost(3500, 1500, 12, 14, 4)
                Return
            EndIf
            bBoughtOutdoorFarm = true
        EndIf
        OutdoorFarmRefs = spawner.SpawnBundle(6, akAnchor, FR_ManagerQuest)
        Debug.Notification("Outdoor Farm Plots & Greenhouse deployed!")
    EndIf
EndFunction

; ============================================================================
; Dismantle & Full Cleanup
; ============================================================================

Bool Function ConfirmAndDismantle(Actor akPlayer)
    If FR_Msg_ConfirmDismantle == None
        Return false
    EndIf

    Int confirm = FR_Msg_ConfirmDismantle.Show()
    If confirm != 0
        Return false
    EndIf

    CancelTimerGameTime(1)
    CollectLocalYields(akPlayer)

    If FR_ManagerQuest != None
        FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
        If spawner != None
            spawner.DespawnBundle(WorkshopRefs, FR_ManagerQuest)
            spawner.DespawnBundle(TradeHubRefs, FR_ManagerQuest)
            spawner.DespawnBundle(CrewRefs, FR_ManagerQuest)
            spawner.DespawnBundle(ResearchRefs, FR_ManagerQuest)
            spawner.DespawnBundle(HydroponicsRefs, FR_ManagerQuest)
            spawner.DespawnBundle(OutdoorFarmRefs, FR_ManagerQuest)
        EndIf
    EndIf

    If YieldLockerRef != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(YieldLockerRef)
        EndIf
        YieldLockerRef.DisableNoWait(false)
        YieldLockerRef.Delete()
        YieldLockerRef = None
    EndIf

    Int i = 0
    While i < StaffRefs.Length
        ObjectReference staffRef = StaffRefs[i]
        If staffRef != None
            If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Staff != None
                FR_ManagerQuest.FR_Alias_Staff.RemoveRef(staffRef)
            EndIf
            staffRef.DisableNoWait(false)
            staffRef.Delete()
        EndIf
        i += 1
    EndWhile
    StaffRefs.Clear()

    If FR_ManagerQuest != None
        FR_ManagerQuest.UnregisterSite(Self)
        If FR_ManagerQuest.FR_RestorationRelay != None
            akPlayer.AddItem(FR_ManagerQuest.FR_RestorationRelay, 1, false)
        EndIf
    EndIf

    Debug.Notification(SiteName + " dismantled. Restoration Relay refunded.")
    Self.DisableNoWait(false)
    Self.Delete()
    Return true
EndFunction
