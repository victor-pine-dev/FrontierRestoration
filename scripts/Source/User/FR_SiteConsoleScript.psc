ScriptName FR_SiteConsoleScript Extends ObjectReference
{Attached to each deployed FR_SiteConsole. Manages restoration stages, security/cleanup, staff spawning, game-time yields, module bundles, and dismantling.}

Group CoreLinks
    FR_ManagerQuestScript Property FR_ManagerQuest Auto Const
    Form Property FR_DefaultYieldLocker Auto Const
    Form Property FR_WorkZoneMarkerForm Auto Const
    Form Property MapMarkerForm Auto Const
    Message Property FR_Msg_MapMarkerName Auto Const
EndGroup

Group Menus
    Message Property FR_Msg_ConsoleMain Auto Const
    Message Property FR_Msg_ConsoleStage0 Auto Const
    Message Property FR_Msg_ConsoleStage1 Auto Const
    Message Property FR_Msg_ConsoleStage2 Auto Const
    Message Property FR_Msg_MoveConsole Auto Const
    Message Property FR_Msg_ChooseRole Auto Const
    Message Property FR_Msg_ChooseFaction Auto Const
    Message Property FR_Msg_Security Auto Const
    Message Property FR_Msg_ConfirmDismantle Auto Const
    Message Property FR_Msg_CrewGrowth Auto Const
    Message Property FR_Msg_ChooseBeacon Auto Const
EndGroup

Group ScanKeywords
    Keyword Property ActorTypeNPC Auto Const
    Keyword Property ActorTypeHuman Auto Const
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
    Float Property ScanRadiusMeters = 80.0 Auto Const
    Float Property YieldIntervalHours = 24.0 Auto Const
EndGroup

String SiteName = "Frontier Outpost"
Int SiteNumber = 0
Int SiteStage = 0
Int SiteRole = 0
Int FactionFlavor = 1
Bool AllowRaids = false
Bool MenuBusy = false

Int PendingCredits = 0
Int PendingSupplyCycles = 0

ObjectReference YieldLockerRef
ObjectReference WorkZoneMarkerRef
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

Bool AutoExpand = true
Int GrowthLevel = 0
Int CyclesSinceGrowth = 0
ObjectReference[] GrowthRefs
Int ActiveProjectType = 0
ObjectReference ActiveBeaconAnchor
ObjectReference[] ActiveScaffoldRefs
ObjectReference[] BuiltProjectRefs
Int CompletedBeaconCount = 0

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
        SiteNumber = FR_ManagerQuest.GetSiteNumber(Self)
    EndIf
    RefreshSiteMapMarker(false)
EndFunction

Bool Function RefreshSiteMapMarker(Bool abNotify = false)
    If MapMarkerForm == None
        Return false
    EndIf

    ObjectReference poiMarker = Game.FindClosestReferenceOfTypeFromRef(MapMarkerForm, Self, 150.0)
    If poiMarker != None
        poiMarker.AddToMapScanned(true)
        poiMarker.EnableFastTravel(true)
        poiMarker.SetMarkerVisibleOnStarMap(true)
        If FR_Msg_MapMarkerName != None
            poiMarker.SetOverrideName(FR_Msg_MapMarkerName)
        EndIf
        If abNotify
            Debug.Notification(SiteName + ": Nearby POI map marker updated for Planet/Surface map & fast travel!")
        EndIf
        Return true
    EndIf

    If abNotify
        Debug.Notification(SiteName + ": No vanilla POI map marker within 150m. Use Quest Map Markers or Command Slate Fast Travel.")
    EndIf
    Return false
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
    If GrowthRefs == None
        GrowthRefs = new ObjectReference[0]
    EndIf
    If ActiveScaffoldRefs == None
        ActiveScaffoldRefs = new ObjectReference[0]
    EndIf
    If BuiltProjectRefs == None
        BuiltProjectRefs = new ObjectReference[0]
    EndIf
EndFunction

Int Function GetStage()
    Return SiteStage
EndFunction

String Function GetSiteName()
    Return SiteName
EndFunction

Int Function GetSiteNumber()
    If SiteNumber > 0
        Return SiteNumber
    EndIf
    If FR_ManagerQuest != None
        Return FR_ManagerQuest.GetSiteNumber(Self)
    EndIf
    Return 1
EndFunction

Int Function GetSiteRole()
    Return SiteRole
EndFunction

Int Function GetFactionFlavor()
    Return FactionFlavor
EndFunction

Bool Function GetAllowRaids()
    Return AllowRaids
EndFunction

Int Function GetPendingCredits()
    Return PendingCredits
EndFunction

Int Function GetPendingSupplyCycles()
    Return PendingSupplyCycles
EndFunction

Int Function GetStaffCount()
    If StaffRefs != None
        Return StaffRefs.Length
    EndIf
    Return 0
EndFunction

Int Function GetGrowthLevel()
    Return GrowthLevel
EndFunction

Int Function GetCyclesSinceGrowth()
    Return CyclesSinceGrowth
EndFunction

Bool Function GetAutoExpand()
    Return AutoExpand
EndFunction

Int Function GetActiveProjectType()
    Return ActiveProjectType
EndFunction

Int Function GetCompletedBeaconCount()
    Return CompletedBeaconCount
EndFunction

Int Function GetDailyCreditsEstimate()
    Int cycleCredits = 1200
    If SiteRole == 2
        cycleCredits = 1800
    ElseIf SiteRole == 3
        cycleCredits = 1400
    ElseIf SiteRole == 4
        cycleCredits = 1300
    EndIf

    If GrowthLevel == 1
        cycleCredits = (cycleCredits * 5) / 4
    ElseIf GrowthLevel == 2
        cycleCredits = (cycleCredits * 3) / 2
    ElseIf GrowthLevel >= 3
        cycleCredits = (cycleCredits * 7) / 4
    EndIf
    Return cycleCredits
EndFunction

Bool Function IsModuleBought(Int aiBundleType)
    If aiBundleType == 1
        Return bBoughtWorkshop
    ElseIf aiBundleType == 2
        Return bBoughtTradeHub
    ElseIf aiBundleType == 3
        Return bBoughtCrew
    ElseIf aiBundleType == 4
        Return bBoughtResearch
    ElseIf aiBundleType == 5
        Return bBoughtHydroponics
    ElseIf aiBundleType == 6
        Return bBoughtOutdoorFarm
    EndIf
    Return false
EndFunction

Bool Function IsModuleDeployed(Int aiBundleType)
    EnsureArrays()
    If aiBundleType == 1
        Return WorkshopRefs.Length > 0
    ElseIf aiBundleType == 2
        Return TradeHubRefs.Length > 0
    ElseIf aiBundleType == 3
        Return CrewRefs.Length > 0
    ElseIf aiBundleType == 4
        Return ResearchRefs.Length > 0
    ElseIf aiBundleType == 5
        Return HydroponicsRefs.Length > 0
    ElseIf aiBundleType == 6
        Return OutdoorFarmRefs.Length > 0
    EndIf
    Return false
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
    String growthTag = "Growth Lv " + GrowthLevel + "/3"
    If SiteStage >= 3 && GrowthLevel < 3
        growthTag += " (" + CyclesSinceGrowth + "/" + GetCyclesRequiredForNextGrowth() + "d)"
    EndIf
    String buildTag = ""
    If ActiveProjectType > 0
        buildTag = " | Building..."
    EndIf
    Return "- " + SiteName + " | Stage " + SiteStage + " (" + GetRoleLabel() + ") | " + growthTag + " | " + secMode + " | Staff: " + staffCount + " | Pending: " + PendingCredits + " cr" + buildTag
EndFunction

Int Function GetCyclesRequiredForNextGrowth()
    If GrowthLevel == 0
        Return 5
    ElseIf GrowthLevel == 1
        Return 10
    EndIf
    Return 14
EndFunction

String Function GetProjectLabel(Int aiType)
    If aiType == 1
        Return "Defense Turret Post"
    ElseIf aiType == 2
        Return "Greenhouse & Crop Plot"
    ElseIf aiType == 3
        Return "Settler Lounge & Diner"
    ElseIf aiType == 4
        Return "Field Workshop & Depot"
    EndIf
    Return "Project"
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
        RefreshSiteMapMarker(false)
    EndIf
    If SiteStage >= 3
        EnsureAllStaffNamed()
    EndIf
EndEvent

Event OnTimerGameTime(Int aiTimerID)
    EnsureArrays()
    If aiTimerID == 1 && SiteStage >= 3
        Int cycleCredits = 1200
        If SiteRole == 2
            cycleCredits = 1800
        ElseIf SiteRole == 3
            cycleCredits = 1400
        ElseIf SiteRole == 4
            cycleCredits = 1300
        EndIf

        If GrowthLevel == 1
            cycleCredits = (cycleCredits * 5) / 4
        ElseIf GrowthLevel == 2
            cycleCredits = (cycleCredits * 3) / 2
        ElseIf GrowthLevel >= 3
            cycleCredits = (cycleCredits * 7) / 4
        EndIf

        PendingCredits += cycleCredits
        PendingSupplyCycles += 1
        If GrowthLevel >= 3
            PendingSupplyCycles += 1
        EndIf

        If AutoExpand && GrowthLevel < 3
            CyclesSinceGrowth += 1
            Int reqCycles = GetCyclesRequiredForNextGrowth()
            If CyclesSinceGrowth >= reqCycles
                AdvanceSiteGrowth(true)
            EndIf
        EndIf

        StartTimerGameTime(YieldIntervalHours, 1)
    ElseIf aiTimerID == 2 && ActiveProjectType > 0
        CompleteActiveProject(true)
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
    If SiteStage >= 3
        EnsureAllStaffNamed()
    EndIf
    If FR_ManagerQuest != None
        FR_ManagerQuest.SetLastActiveSite(Self)
    EndIf

    ; Sneak + Activate shortcut jumps straight to transparent 3D height controls
    If player.IsSneaking()
        MenuBusy = true
        OpenMoveConsoleMenu(player)
        MenuBusy = false
        Return
    EndIf

    ; Default: open native full-screen Terminal OS unless Classic Mode is enabled
    If FR_ManagerQuest != None && !FR_ManagerQuest.IsClassicPopupMode()
        FR_ManagerQuest.OpenSiteTerminalOS(Self, player)
        Return
    EndIf

    MenuBusy = true

    Bool keepOpen = true
    While keepOpen
        If SiteStage == 0 && FR_Msg_ConsoleStage0 != None
            Int c0 = FR_Msg_ConsoleStage0.Show()
            If c0 == 0
                HandleAdvanceStage(player)
            ElseIf c0 == 1
                If OpenMoveConsoleMenu(player)
                    keepOpen = false
                EndIf
            ElseIf c0 == 2
                OpenSecurityMenu()
            ElseIf c0 == 3
                If ConfirmAndDismantle(player)
                    keepOpen = false
                EndIf
            Else
                keepOpen = false
            EndIf

        ElseIf SiteStage == 1 && FR_Msg_ConsoleStage1 != None
            Int c1 = FR_Msg_ConsoleStage1.Show()
            If c1 == 0
                HandleAdvanceStage(player)
            ElseIf c1 == 1
                If OpenMoveConsoleMenu(player)
                    keepOpen = false
                EndIf
            ElseIf c1 == 2
                OpenSecurityMenu()
            ElseIf c1 == 3
                If ConfirmAndDismantle(player)
                    keepOpen = false
                EndIf
            Else
                keepOpen = false
            EndIf

        ElseIf SiteStage == 2 && FR_Msg_ConsoleStage2 != None
            Int c2 = FR_Msg_ConsoleStage2.Show()
            If c2 == 0
                HandleAdvanceStage(player)
            ElseIf c2 == 1
                If FR_ManagerQuest != None
                    FR_ManagerQuest.OpenModuleDeployPrompt(player, Self)
                EndIf
            ElseIf c2 == 2
                If OpenMoveConsoleMenu(player)
                    keepOpen = false
                EndIf
            ElseIf c2 == 3
                OpenSecurityMenu()
            ElseIf c2 == 4
                If ConfirmAndDismantle(player)
                    keepOpen = false
                EndIf
            Else
                keepOpen = false
            EndIf

        ElseIf FR_Msg_ConsoleMain != None
            Int staffCount = StaffRefs.Length
            Int choice = FR_Msg_ConsoleMain.Show(staffCount as Float, PendingCredits as Float)

            If choice == 0
                CollectLocalYields(player)
            ElseIf choice == 1
                OpenCrewGrowthMenu(player)
            ElseIf choice == 2
                If FR_ManagerQuest != None
                    FR_ManagerQuest.OpenModuleDeployPrompt(player, Self)
                EndIf
            ElseIf choice == 3
                If OpenMoveConsoleMenu(player)
                    keepOpen = false
                EndIf
            ElseIf choice == 4
                OpenSecurityMenu()
            ElseIf choice == 5
                RecallStaffToConsole()
            ElseIf choice == 6
                If ConfirmAndDismantle(player)
                    keepOpen = false
                EndIf
            Else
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
            RefreshSiteMapMarker(false)
            Debug.Notification(SiteName + ": Step 1 done! Area secured & cleaned. Open console for Step 2: Choose Facility Type.")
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
            Debug.Notification(SiteName + ": " + GetRoleLabel() + " set & Yield Locker spawned! Next: click Step 3 on console to hire Workers & Guards.")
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
            Debug.Notification(SiteName + ": 2 Workers & 2 Guards hired! Credits & supplies now generate every 24h in-game.")
        EndIf

    Else
        Debug.Notification(SiteName + " is fully operational (Stage 3). Use the Command Slate to build Modules or wire Credits.")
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

ActorBase Function GetFactionWorkerBase()
    If FactionFlavor == 2
        Return FR_NPC_UCWorker
    ElseIf FactionFlavor == 3
        Return FR_NPC_FSWorker
    ElseIf FactionFlavor == 4
        Return FR_NPC_Farmer
    EndIf
    Return FR_NPC_IndepWorker
EndFunction

ActorBase Function GetFactionGuardBase()
    If FactionFlavor == 2
        Return FR_NPC_UCGuard
    ElseIf FactionFlavor == 3
        Return FR_NPC_FSGuard
    ElseIf FactionFlavor == 4
        Return FR_NPC_FarmGuard
    EndIf
    Return FR_NPC_IndepGuard
EndFunction

Function SpawnInitialStaff()
    ActorBase workerBase = GetFactionWorkerBase()
    ActorBase guardBase = GetFactionGuardBase()

    SpawnStaffMember(workerBase, -1.5, 1.5)
    SpawnStaffMember(workerBase,  1.5, 1.5)
    SpawnStaffMember(guardBase,  -2.2, -1.2)
    SpawnStaffMember(guardBase,   2.2, -1.2)
EndFunction

Function SpawnStaffMember(ActorBase akBase, Float afOffsetX, Float afOffsetY)
    SpawnAndLinkStaffMember(akBase, afOffsetX, afOffsetY, None)
EndFunction

Actor Function SpawnAndLinkStaffMember(ActorBase akBase, Float afOffsetX, Float afOffsetY, ObjectReference akZoneOverride)
    If akBase == None || FR_ManagerQuest == None
        Return None
    EndIf

    ObjectReference anchor = akZoneOverride
    If anchor == None
        anchor = Self
    EndIf

    Actor staff = anchor.PlaceAtMe(akBase, 1, true, false, false) as Actor
    If staff == None
        Return None
    EndIf

    staff.MoveTo(anchor, afOffsetX, afOffsetY, 0.1, false)
    If FR_ManagerQuest.FR_Alias_Staff != None
        FR_ManagerQuest.FR_Alias_Staff.AddRef(staff)
    EndIf
    If FR_ManagerQuest.FR_LinkSiteHome != None
        staff.SetLinkedRef(anchor, FR_ManagerQuest.FR_LinkSiteHome)
    EndIf
    If FR_ManagerQuest.FR_AllyFaction != None
        staff.AddToFaction(FR_ManagerQuest.FR_AllyFaction)
    EndIf

    FR_ManagerQuest.EnsureStaffNamed(staff, IsGuardActor(staff))
    staff.EvaluatePackage()
    StaffRefs.Add(staff)
    Return staff
EndFunction

Bool Function IsGuardActor(Actor akStaff)
    If akStaff == None
        Return false
    EndIf
    ActorBase b = akStaff.GetBaseObject() as ActorBase
    Return (b == FR_NPC_IndepGuard || b == FR_NPC_UCGuard || b == FR_NPC_FSGuard || b == FR_NPC_FarmGuard)
EndFunction

Function EnsureAllStaffNamed()
    EnsureArrays()
    If FR_ManagerQuest == None
        Return
    EndIf

    Int i = 0
    While i < StaffRefs.Length
        Actor staff = StaffRefs[i] as Actor
        If staff != None
            FR_ManagerQuest.EnsureStaffNamed(staff, IsGuardActor(staff))
        EndIf
        i += 1
    EndWhile
EndFunction

; ============================================================================
; v1.5 Autonomous Crew Growth & Construction Beacons
; ============================================================================

Function OpenCrewGrowthMenu(Actor akPlayer)
    EnsureArrays()
    If FR_Msg_CrewGrowth == None
        Return
    EndIf

    While true
        Int gChoice = FR_Msg_CrewGrowth.Show(GrowthLevel as Float, CompletedBeaconCount as Float)
        If gChoice == 0
            Int beforeType = ActiveProjectType
            OpenChooseBeaconPrompt(akPlayer)
            If beforeType == 0 && ActiveProjectType > 0
                Return
            EndIf
        ElseIf gChoice == 1
            RushOvertimeProjectOrGrowth(akPlayer)
        ElseIf gChoice == 2
            AutoExpand = !AutoExpand
            If AutoExpand
                Debug.Notification(SiteName + ": Auto-Expand ENABLED (workers expand every 5-14 in-game days).")
            Else
                Debug.Notification(SiteName + ": Auto-Expand PAUSED.")
            EndIf
        ElseIf gChoice == 3
            PackUpBeaconProjects()
        Else
            Return
        EndIf
    EndWhile
EndFunction

Function OpenChooseBeaconPrompt(Actor akPlayer)
    EnsureArrays()
    If SiteStage < 3
        Debug.Notification("Complete Step 3 (hire Workers & Guards) before placing Construction Beacons.")
        Return
    EndIf

    If ActiveProjectType > 0
        Debug.Notification("Workers are already building " + GetProjectLabel(ActiveProjectType) + "! Wait 48h or Rush Overtime (1,500 cr) on the console.")
        Return
    EndIf

    If FR_Msg_ChooseBeacon == None
        Return
    EndIf

    Int choice = FR_Msg_ChooseBeacon.Show()
    If choice >= 0 && choice <= 3
        StartConstructionProject(choice + 1, akPlayer)
    EndIf
EndFunction

Function StartConstructionProject(Int aiType, Actor akPlayer)
    EnsureArrays()
    If akPlayer == None || FR_ManagerQuest == None
        Return
    EndIf

    FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
    If spawner == None
        Return
    EndIf

    Int fullCr = 1500
    Int discCr = 600
    Int iron = 6
    Int alum = 6
    Int wire = 3

    If aiType == 2
        fullCr = 2000
        discCr = 800
        iron = 8
        alum = 10
        wire = 3
    ElseIf aiType == 3
        fullCr = 1800
        discCr = 750
        iron = 8
        alum = 6
        wire = 2
    ElseIf aiType == 4
        fullCr = 2200
        discCr = 900
        iron = 10
        alum = 10
        wire = 4
    EndIf

    If !FR_ManagerQuest.TryPayHybridCost(fullCr, discCr, iron, alum, wire)
        Return
    EndIf

    If ActiveBeaconAnchor != None
        If FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(ActiveBeaconAnchor)
        EndIf
        ActiveBeaconAnchor.DisableNoWait(false)
        ActiveBeaconAnchor.Delete()
        ActiveBeaconAnchor = None
    EndIf

    If FR_WorkZoneMarkerForm != None
        ActiveBeaconAnchor = akPlayer.PlaceAtMe(FR_WorkZoneMarkerForm, 1, true, false, false)
        If ActiveBeaconAnchor != None
            ActiveBeaconAnchor.MoveTo(akPlayer, 0.0, 0.0, 0.0, false)
            ActiveBeaconAnchor.SetAngle(0.0, 0.0, akPlayer.GetAngleZ())
            If FR_ManagerQuest.FR_Alias_Modules != None
                FR_ManagerQuest.FR_Alias_Modules.AddRef(ActiveBeaconAnchor)
            EndIf
        EndIf
    EndIf

    ObjectReference anchorRef = ActiveBeaconAnchor
    If anchorRef == None
        anchorRef = akPlayer
    EndIf

    ActiveScaffoldRefs = spawner.SpawnConstructionScaffold(anchorRef, FR_ManagerQuest)
    ActiveProjectType = aiType

    ; Send up to 2 Workers to visibly work on the Construction Beacon
    Int w = 0
    While w < 2 && w < StaffRefs.Length
        Actor worker = StaffRefs[w] as Actor
        If worker != None && FR_ManagerQuest.FR_LinkSiteHome != None
            worker.SetLinkedRef(anchorRef, FR_ManagerQuest.FR_LinkSiteHome)
            worker.EvaluatePackage()
        EndIf
        w += 1
    EndWhile

    StartTimerGameTime(48.0, 2)
    Debug.Notification(SiteName + ": Work Order placed (" + GetProjectLabel(aiType) + ")! Workers are heading over (48h in-game, or Rush Overtime at console).")
EndFunction

Function RushOvertimeProjectOrGrowth(Actor akPlayer)
    If FR_ManagerQuest == None || FR_ManagerQuest.Credits001 == None || akPlayer == None
        Return
    EndIf

    If ActiveProjectType <= 0 && GrowthLevel >= 3
        Debug.Notification("No active build and site is already at max Growth Level 3!")
        Return
    EndIf

    Int playerCredits = akPlayer.GetItemCount(FR_ManagerQuest.Credits001)
    If playerCredits < 1500
        Debug.Notification("Not enough Credits for Overtime Rush (need 1,500 cr, have " + playerCredits + ").")
        Return
    EndIf

    akPlayer.RemoveItem(FR_ManagerQuest.Credits001, 1500, false)

    If ActiveProjectType > 0
        CancelTimerGameTime(2)
        CompleteActiveProject(true)
    Else
        AdvanceSiteGrowth(true)
    EndIf
EndFunction

Function CompleteActiveProject(Bool abNotify)
    EnsureArrays()
    If ActiveProjectType <= 0
        Return
    EndIf

    Int finishedType = ActiveProjectType
    CancelTimerGameTime(2)

    FR_ModuleSpawnerScript spawner = None
    If FR_ManagerQuest != None
        spawner = FR_ManagerQuest.GetModuleSpawner()
    EndIf

    If spawner != None
        spawner.DespawnBundle(ActiveScaffoldRefs, FR_ManagerQuest)
        If ActiveBeaconAnchor != None
            ObjectReference[] built = spawner.SpawnBeaconProject(finishedType, ActiveBeaconAnchor, FR_ManagerQuest)
            Int b = 0
            While b < built.Length && BuiltProjectRefs.Length < 120
                If built[b] != None
                    BuiltProjectRefs.Add(built[b])
                EndIf
                b += 1
            EndWhile
        EndIf
    EndIf

    If ActiveBeaconAnchor != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(ActiveBeaconAnchor)
        EndIf
        ActiveBeaconAnchor.DisableNoWait(false)
        ActiveBeaconAnchor.Delete()
        ActiveBeaconAnchor = None
    EndIf

    ActiveProjectType = 0
    CompletedBeaconCount += 1

    RestoreWorkersHomeLink()

    If abNotify
        Debug.Notification(SiteName + ": Workers finished building " + GetProjectLabel(finishedType) + "!")
    EndIf
EndFunction

Function RestoreWorkersHomeLink()
    If FR_ManagerQuest == None || FR_ManagerQuest.FR_LinkSiteHome == None
        Return
    EndIf

    ObjectReference homeRef = WorkZoneMarkerRef
    If homeRef == None
        homeRef = Self
    EndIf

    Int w = 0
    While w < 2 && w < StaffRefs.Length
        Actor worker = StaffRefs[w] as Actor
        If worker != None
            worker.SetLinkedRef(homeRef, FR_ManagerQuest.FR_LinkSiteHome)
            worker.EvaluatePackage()
        EndIf
        w += 1
    EndWhile
EndFunction

Function PackUpBeaconProjects()
    EnsureArrays()
    CancelTimerGameTime(2)

    If FR_ManagerQuest != None
        FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
        If spawner != None
            spawner.DespawnBundle(ActiveScaffoldRefs, FR_ManagerQuest)
            spawner.DespawnBundle(BuiltProjectRefs, FR_ManagerQuest)
        EndIf
    EndIf

    If ActiveBeaconAnchor != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(ActiveBeaconAnchor)
        EndIf
        ActiveBeaconAnchor.DisableNoWait(false)
        ActiveBeaconAnchor.Delete()
        ActiveBeaconAnchor = None
    EndIf

    ActiveProjectType = 0
    CompletedBeaconCount = 0
    RestoreWorkersHomeLink()
    Debug.Notification(SiteName + ": All Construction Beacon projects packed up.")
EndFunction

Function AdvanceSiteGrowth(Bool abNotify)
    EnsureArrays()
    If GrowthLevel >= 3
        Return
    EndIf

    GrowthLevel += 1
    CyclesSinceGrowth = 0

    If FR_ManagerQuest != None
        FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
        If spawner != None
            ObjectReference[] tierProps = spawner.SpawnGrowthTierProps(GrowthLevel, Self, TradeHubRefs.Length == 0, FR_ManagerQuest)
            Int p = 0
            While p < tierProps.Length && GrowthRefs.Length < 120
                If tierProps[p] != None
                    GrowthRefs.Add(tierProps[p])
                EndIf
                p += 1
            EndWhile
        EndIf
    EndIf

    If GrowthLevel == 1
        SpawnAndLinkStaffMember(GetFactionWorkerBase(), -1.2, 1.8, WorkZoneMarkerRef)
        If abNotify
            Debug.Notification(SiteName + ": Expanded to Growth Lv 1! Added camp gear, +1 Worker & +25% income.")
        EndIf
    ElseIf GrowthLevel == 2
        SpawnAndLinkStaffMember(GetFactionGuardBase(), -2.4, -1.6, None)
        If abNotify
            Debug.Notification(SiteName + ": Expanded to Growth Lv 2! Built turret defense, +1 Guard & +50% income.")
        EndIf
    ElseIf GrowthLevel == 3
        SpawnAndLinkStaffMember(GetFactionWorkerBase(), 1.2, 1.8, WorkZoneMarkerRef)
        SpawnAndLinkStaffMember(GetFactionGuardBase(), 2.4, -1.6, None)
        If abNotify
            Debug.Notification(SiteName + ": Reached max Growth Lv 3! Settlement thriving (+75% income, 2x supplies, +1 Worker & +1 Guard).")
        EndIf
    EndIf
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
; Move / Level Console & Staff Recall
; ============================================================================

Bool Function OpenMoveConsoleMenu(Actor akPlayer)
    If FR_Msg_MoveConsole == None
        Return false
    EndIf

    While true
        Int mv = FR_Msg_MoveConsole.Show()
        If mv == 0
            Self.MoveToNearestNavmeshLocation()
            Self.SetAngle(0.0, 0.0, Self.GetAngleZ())
            Debug.Notification("Console snapped to nearest ground/navmesh. Use Lower/Raise to fine-tune.")
        ElseIf mv == 1
            Self.MoveTo(Self, 0.0, 0.0, -0.25, true)
        ElseIf mv == 2
            Self.MoveTo(Self, 0.0, 0.0, -0.05, true)
        ElseIf mv == 3
            Self.MoveTo(Self, 0.0, 0.0, 0.25, true)
        ElseIf mv == 4
            Self.SetAngle(0.0, 0.0, akPlayer.GetAngleZ() + 180.0)
        ElseIf mv == 5
            RelocateConsoleToPlayer(akPlayer)
            Return true
        Else
            Return false
        EndIf
    EndWhile

    Return false
EndFunction

Function RelocateConsoleToPlayer(Actor akPlayer)
    If akPlayer == None
        Return
    EndIf

    Float yaw = akPlayer.GetAngleZ()
    Float offsetX = 1.1 * Math.Sin(yaw)
    Float offsetY = 1.1 * Math.Cos(yaw)

    Self.MoveTo(akPlayer, offsetX, offsetY, 0.0, false)
    Self.SetAngle(0.0, 0.0, yaw + 180.0)

    If YieldLockerRef != None
        Float consoleYaw = Self.GetAngleZ()
        Float rightX = Math.Cos(consoleYaw)
        Float rightY = -Math.Sin(consoleYaw)
        YieldLockerRef.MoveTo(Self, 1.3 * rightX, 1.3 * rightY, 0.0, false)
        YieldLockerRef.SetAngle(0.0, 0.0, consoleYaw)
    EndIf

    Debug.Notification(SiteName + " console moved to your location! Use Move / Level Console to fine-tune height.")
EndFunction

Function AssignStaffZone(Actor akAnchor, Bool abIncludeGuards)
    EnsureArrays()
    If akAnchor == None || StaffRefs.Length == 0
        Debug.Notification("No staff hired yet at " + SiteName + ".")
        Return
    EndIf

    If WorkZoneMarkerRef == None && FR_WorkZoneMarkerForm != None
        WorkZoneMarkerRef = akAnchor.PlaceAtMe(FR_WorkZoneMarkerForm, 1, true, false, false)
        If WorkZoneMarkerRef != None && FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.AddRef(WorkZoneMarkerRef)
        EndIf
    EndIf

    If WorkZoneMarkerRef != None
        WorkZoneMarkerRef.MoveTo(akAnchor, 0.0, 0.0, 0.0, false)
        WorkZoneMarkerRef.SetAngle(0.0, 0.0, akAnchor.GetAngleZ())
    EndIf

    ObjectReference zoneAnchor = WorkZoneMarkerRef
    If zoneAnchor == None
        zoneAnchor = akAnchor
    EndIf

    Int i = 0
    While i < StaffRefs.Length
        Actor staff = StaffRefs[i] as Actor
        If staff != None
            If abIncludeGuards || i < 2
                If FR_ManagerQuest != None && FR_ManagerQuest.FR_LinkSiteHome != None
                    staff.SetLinkedRef(zoneAnchor, FR_ManagerQuest.FR_LinkSiteHome)
                EndIf
                Float ox = -0.9
                Float oy = 0.9
                If i == 1
                    ox = 0.9
                    oy = 0.9
                ElseIf i == 2
                    ox = -1.1
                    oy = -0.9
                ElseIf i == 3
                    ox = 1.1
                    oy = -0.9
                ElseIf i > 3
                    ox = ((i - 3) as Float) * 0.8
                    oy = -1.2
                EndIf
                staff.MoveTo(zoneAnchor, ox, oy, 0.1, false)
                staff.EvaluatePackage()
            Else
                If FR_ManagerQuest != None && FR_ManagerQuest.FR_LinkSiteHome != None
                    staff.SetLinkedRef(Self, FR_ManagerQuest.FR_LinkSiteHome)
                EndIf
                staff.EvaluatePackage()
            EndIf
        EndIf
        i += 1
    EndWhile

    If abIncludeGuards
        Debug.Notification(SiteName + ": All staff moved into this building/zone!")
    Else
        Debug.Notification(SiteName + ": Workers moved into this building/zone! Guards remain at the console.")
    EndIf
EndFunction

Function ResetStaffToConsole()
    If WorkZoneMarkerRef != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(WorkZoneMarkerRef)
        EndIf
        WorkZoneMarkerRef.DisableNoWait(false)
        WorkZoneMarkerRef.Delete()
        WorkZoneMarkerRef = None
    EndIf

    RecallStaffToConsole()
EndFunction

Function RecallStaffToConsole()
    EnsureArrays()
    EnsureAllStaffNamed()
    Int i = 0
    Int moved = 0
    While i < StaffRefs.Length
        Actor staff = StaffRefs[i] as Actor
        If staff != None
            If FR_ManagerQuest != None && FR_ManagerQuest.FR_LinkSiteHome != None
                staff.SetLinkedRef(Self, FR_ManagerQuest.FR_LinkSiteHome)
            EndIf
            Float ox = -1.5
            Float oy = 1.5
            If i == 1
                ox = 1.5
                oy = 1.5
            ElseIf i == 2
                ox = -2.2
                oy = -1.2
            ElseIf i == 3
                ox = 2.2
                oy = -1.2
            ElseIf i > 3
                ox = ((i - 3) as Float) * 1.0
                oy = -2.0
            EndIf
            staff.MoveTo(Self, ox, oy, 0.2, false)
            staff.EvaluatePackage()
            moved += 1
        EndIf
        i += 1
    EndWhile

    If moved > 0
        Debug.Notification("Recalled " + moved + " staff member(s) to " + SiteName + " console.")
    Else
        Debug.Notification("No staff hired yet at " + SiteName + ". Complete Step 3 first.")
    EndIf
EndFunction

; ============================================================================
; Security, Cleanup & Turret/Robot Conversion
; ============================================================================

Function OpenSecurityMenu()
    If FR_Msg_Security == None
        Return
    EndIf

    Int secChoice = FR_Msg_Security.Show()
    If secChoice == 0
        EnforceSiteSecurity(true)
    ElseIf secChoice == 1
        AllowRaids = !AllowRaids
        If AllowRaids
            Debug.Notification(SiteName + ": Allow Raids ENABLED. Your guards will defend against returning hostiles.")
        Else
            Debug.Notification(SiteName + ": Auto-Secure ENABLED. Returning hostiles will be removed.")
            EnforceSiteSecurity(true)
        EndIf
    EndIf
EndFunction

Function EnforceSiteSecurity(Bool abNotify)
    EnsureArrays()
    Actor player = Game.GetPlayer()
    ObjectReference[] visited = new ObjectReference[0]
    Int[] counts = new Int[2]
    counts[0] = 0 ; cleaned bodies / suppressed hostiles
    counts[1] = 0 ; flipped tech (robots / turrets)

    SweepOriginByKeywords(Self, visited, counts, player)
    If player != None && player.GetDistance(Self) > 3.0
        SweepOriginByKeywords(player, visited, counts, player)
    EndIf

    SweepRandomActors(Self, visited, counts, player)
    If player != None && player.GetDistance(Self) > 3.0
        SweepRandomActors(player, visited, counts, player)
    EndIf

    If abNotify
        Debug.Notification("Cleanup complete: " + counts[0] + " corpse(s)/hostile(s) removed, " + counts[1] + " turret(s)/bot(s) allied.")
    EndIf
EndFunction

Function SweepOriginByKeywords(ObjectReference akOrigin, ObjectReference[] akVisited, Int[] aiCounts, Actor akPlayer)
    ProcessKeywordSweep(akOrigin, ActorTypeNPC, false, akVisited, aiCounts, akPlayer)
    ProcessKeywordSweep(akOrigin, ActorTypeHuman, false, akVisited, aiCounts, akPlayer)
    ProcessKeywordSweep(akOrigin, ActorTypeCreature, false, akVisited, aiCounts, akPlayer)
    ProcessKeywordSweep(akOrigin, ActorTypeRobot, true, akVisited, aiCounts, akPlayer)
    ProcessKeywordSweep(akOrigin, ActorTypeTurret, true, akVisited, aiCounts, akPlayer)
EndFunction

Function ProcessKeywordSweep(ObjectReference akOrigin, Keyword akKeyword, Bool abIsTech, ObjectReference[] akVisited, Int[] aiCounts, Actor akPlayer)
    If akOrigin == None || akKeyword == None
        Return
    EndIf

    ObjectReference[] found = akOrigin.FindAllReferencesWithKeyword(akKeyword, ScanRadiusMeters)
    If found == None
        Return
    EndIf

    Int i = 0
    While i < found.Length
        Actor act = found[i] as Actor
        If act != None && akVisited.Find(act) < 0
            If akVisited.Length < 120
                akVisited.Add(act)
            EndIf
            Int res = CleanSingleActor(act, abIsTech, akPlayer)
            If res == 1
                aiCounts[0] = aiCounts[0] + 1
            ElseIf res == 2
                aiCounts[1] = aiCounts[1] + 1
            EndIf
        EndIf
        i += 1
    EndWhile
EndFunction

Function SweepRandomActors(ObjectReference akOrigin, ObjectReference[] akVisited, Int[] aiCounts, Actor akPlayer)
    If akOrigin == None
        Return
    EndIf

    Float ox = akOrigin.X
    Float oy = akOrigin.Y
    Float oz = akOrigin.Z

    Int probe = 0
    While probe < 60
        Actor act = Game.FindRandomActor(ox, oy, oz, ScanRadiusMeters)
        If act == None
            Return
        EndIf

        If akVisited.Find(act) < 0
            If akVisited.Length < 120
                akVisited.Add(act)
            EndIf
            Bool isTech = false
            If (ActorTypeRobot != None && act.HasKeyword(ActorTypeRobot)) || (ActorTypeTurret != None && act.HasKeyword(ActorTypeTurret))
                isTech = true
            EndIf
            Int res = CleanSingleActor(act, isTech, akPlayer)
            If res == 1
                aiCounts[0] = aiCounts[0] + 1
            ElseIf res == 2
                aiCounts[1] = aiCounts[1] + 1
            EndIf
        EndIf
        probe += 1
    EndWhile
EndFunction

Int Function CleanSingleActor(Actor act, Bool abIsTech, Actor player)
    If act == None || act == player || act.IsDisabled() || StaffRefs.Find(act) >= 0
        Return 0
    EndIf

    If act.Z < (Self.Z - 100.0)
        Return 0
    EndIf

    If act.IsDead()
        RemoveCorpseSafely(act)
        Return 1
    ElseIf abIsTech
        If act.IsHostileToActor(player)
            act.StopCombat()
            act.RemoveFromAllFactions()
            If FR_ManagerQuest != None && FR_ManagerQuest.FR_AllyFaction != None
                act.AddToFaction(FR_ManagerQuest.FR_AllyFaction)
            EndIf
            act.EvaluatePackage()
            Return 2
        EndIf
    ElseIf !AllowRaids && act.IsHostileToActor(player)
        act.StopCombat()
        RemoveCorpseSafely(act)
        Return 1
    EndIf

    Return 0
EndFunction

Function RemoveCorpseSafely(Actor akActor)
    If akActor == None
        Return
    EndIf

    akActor.Disable(false)
    If !akActor.IsDisabled()
        ; EnableParented POI actor where Disable() is ignored by CE2
        akActor.SetAlpha(0.0, false)
        akActor.SetScale(0.01)
        akActor.MoveTo(Self, 0.0, 0.0, -250.0, false)
    EndIf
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
; Direct Executors for Frontier OS Terminal Checkout (Zero Extra Popups)
; ============================================================================

Function CompleteStep1Direct()
    If SiteStage != 0
        Return
    EndIf
    SiteStage = 1
    EnforceSiteSecurity(true)
    RefreshSiteMapMarker(false)
    Debug.Notification(SiteName + ": Step 1 done! Area secured. Next: Step 2 (Choose Role).")
EndFunction

Function CompleteStep2Direct(Int aiRole)
    If SiteStage != 1 || aiRole < 1 || aiRole > 4
        Return
    EndIf
    SiteRole = aiRole
    SiteStage = 2
    SpawnYieldLockerNearConsole()
    Debug.Notification(SiteName + ": " + GetRoleLabel() + " set & Yield Locker spawned! Next: Step 3 (Hire Crew).")
EndFunction

Function CompleteStep3Direct(Int aiFaction)
    If SiteStage != 2 || aiFaction < 1 || aiFaction > 4
        Return
    EndIf
    FactionFlavor = aiFaction
    SiteStage = 3
    SpawnInitialStaff()
    StartTimerGameTime(YieldIntervalHours, 1)
    Debug.Notification(SiteName + ": 2 Workers & 2 Guards hired! Credits & supplies generate every 24h in-game.")
EndFunction

Function ToggleAutoExpandDirect()
    AutoExpand = !AutoExpand
    If AutoExpand
        Debug.Notification(SiteName + ": Autonomous Crew Expansion ON (5 / 10 / 14 in-game days).")
    Else
        Debug.Notification(SiteName + ": Autonomous Crew Expansion PAUSED.")
    EndIf
EndFunction

Function ToggleAllowRaidsDirect()
    AllowRaids = !AllowRaids
    If AllowRaids
        Debug.Notification(SiteName + ": Allow Raids ON. Guards & turrets will defend against returning hostiles.")
    Else
        Debug.Notification(SiteName + ": Auto-Secure ON. Returning hostiles will be removed automatically.")
        EnforceSiteSecurity(true)
    EndIf
EndFunction

Function MarkModuleBoughtAndDeployDirect(Int aiBundleType, ObjectReference akAnchor)
    EnsureArrays()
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
            Debug.Notification("Workshop Bay packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtWorkshop = true
        WorkshopRefs = spawner.SpawnBundle(1, akAnchor, FR_ManagerQuest)
        Debug.Notification("Workshop Bay deployed!")
    ElseIf aiBundleType == 2
        If TradeHubRefs.Length > 0
            spawner.DespawnBundle(TradeHubRefs, FR_ManagerQuest)
            Debug.Notification("Trade & Yield Hub packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtTradeHub = true
        TradeHubRefs = spawner.SpawnBundle(2, akAnchor, FR_ManagerQuest)
        Debug.Notification("Trade & Yield Hub deployed!")
    ElseIf aiBundleType == 3
        If CrewRefs.Length > 0
            spawner.DespawnBundle(CrewRefs, FR_ManagerQuest)
            Debug.Notification("Crew Quarters packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtCrew = true
        CrewRefs = spawner.SpawnBundle(3, akAnchor, FR_ManagerQuest)
        Debug.Notification("Crew Quarters deployed!")
    ElseIf aiBundleType == 4
        If ResearchRefs.Length > 0
            spawner.DespawnBundle(ResearchRefs, FR_ManagerQuest)
            Debug.Notification("Research & Med Bay packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtResearch = true
        ResearchRefs = spawner.SpawnBundle(4, akAnchor, FR_ManagerQuest)
        Debug.Notification("Research & Med Bay deployed!")
    ElseIf aiBundleType == 5
        If HydroponicsRefs.Length > 0
            spawner.DespawnBundle(HydroponicsRefs, FR_ManagerQuest)
            Debug.Notification("Hydroponics Bay (Indoor) packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtHydroponics = true
        HydroponicsRefs = spawner.SpawnBundle(5, akAnchor, FR_ManagerQuest)
        Debug.Notification("Hydroponics Bay (Indoor) deployed!")
    ElseIf aiBundleType == 6
        If OutdoorFarmRefs.Length > 0
            spawner.DespawnBundle(OutdoorFarmRefs, FR_ManagerQuest)
            Debug.Notification("Outdoor Farm Plots packed up (free to deploy again anytime).")
            Return
        EndIf
        bBoughtOutdoorFarm = true
        OutdoorFarmRefs = spawner.SpawnBundle(6, akAnchor, FR_ManagerQuest)
        Debug.Notification("Outdoor Farm Plots & Greenhouse deployed!")
    EndIf
EndFunction

Function StartBeaconProjectDirect(Int aiType, Actor akPlayer)
    EnsureArrays()
    If akPlayer == None || FR_ManagerQuest == None
        Return
    EndIf
    FR_ModuleSpawnerScript spawner = FR_ManagerQuest.GetModuleSpawner()
    If spawner == None
        Return
    EndIf

    If ActiveBeaconAnchor != None
        If FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(ActiveBeaconAnchor)
        EndIf
        ActiveBeaconAnchor.DisableNoWait(false)
        ActiveBeaconAnchor.Delete()
        ActiveBeaconAnchor = None
    EndIf

    If FR_WorkZoneMarkerForm != None
        ActiveBeaconAnchor = akPlayer.PlaceAtMe(FR_WorkZoneMarkerForm, 1, true, false, false)
        If ActiveBeaconAnchor != None
            ActiveBeaconAnchor.MoveTo(akPlayer, 0.0, 0.0, 0.0, false)
            ActiveBeaconAnchor.SetAngle(0.0, 0.0, akPlayer.GetAngleZ())
            If FR_ManagerQuest.FR_Alias_Modules != None
                FR_ManagerQuest.FR_Alias_Modules.AddRef(ActiveBeaconAnchor)
            EndIf
        EndIf
    EndIf

    ObjectReference anchorRef = ActiveBeaconAnchor
    If anchorRef == None
        anchorRef = akPlayer
    EndIf

    ActiveScaffoldRefs = spawner.SpawnConstructionScaffold(anchorRef, FR_ManagerQuest)
    ActiveProjectType = aiType

    Int w = 0
    While w < 2 && w < StaffRefs.Length
        Actor worker = StaffRefs[w] as Actor
        If worker != None && FR_ManagerQuest.FR_LinkSiteHome != None
            worker.SetLinkedRef(anchorRef, FR_ManagerQuest.FR_LinkSiteHome)
            worker.EvaluatePackage()
        EndIf
        w += 1
    EndWhile

    StartTimerGameTime(48.0, 2)
    Debug.Notification(SiteName + ": Work Order placed (" + GetProjectLabel(aiType) + ")! Ready in 48h in-game (or Overtime Rush).")
EndFunction

Function DismantleSiteDirect(Actor akPlayer)
    CancelTimerGameTime(1)
    CancelTimerGameTime(2)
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
            spawner.DespawnBundle(GrowthRefs, FR_ManagerQuest)
            spawner.DespawnBundle(ActiveScaffoldRefs, FR_ManagerQuest)
            spawner.DespawnBundle(BuiltProjectRefs, FR_ManagerQuest)
        EndIf
    EndIf

    If ActiveBeaconAnchor != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(ActiveBeaconAnchor)
        EndIf
        ActiveBeaconAnchor.DisableNoWait(false)
        ActiveBeaconAnchor.Delete()
        ActiveBeaconAnchor = None
    EndIf

    If YieldLockerRef != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(YieldLockerRef)
        EndIf
        YieldLockerRef.DisableNoWait(false)
        YieldLockerRef.Delete()
        YieldLockerRef = None
    EndIf

    If WorkZoneMarkerRef != None
        If FR_ManagerQuest != None && FR_ManagerQuest.FR_Alias_Modules != None
            FR_ManagerQuest.FR_Alias_Modules.RemoveRef(WorkZoneMarkerRef)
        EndIf
        WorkZoneMarkerRef.DisableNoWait(false)
        WorkZoneMarkerRef.Delete()
        WorkZoneMarkerRef = None
    EndIf

    Int i = 0
    While i < StaffRefs.Length
        ObjectReference staffRef = StaffRefs[i]
        If staffRef != None
            If FR_ManagerQuest != None
                If (staffRef as Actor) != None
                    FR_ManagerQuest.ReleaseStaffName(staffRef as Actor)
                EndIf
                If FR_ManagerQuest.FR_Alias_Staff != None
                    FR_ManagerQuest.FR_Alias_Staff.RemoveRef(staffRef)
                EndIf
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

    Debug.Notification(SiteName + " dismantled. Restoration Relay refunded to Aid inventory.")
    Self.DisableNoWait(false)
    Self.Delete()
EndFunction

Function SnapConsoleToGroundDirect()
    Self.MoveToNearestNavmeshLocation()
    Self.SetAngle(0.0, 0.0, Self.GetAngleZ())
    Debug.Notification("Console snapped to ground! Tip: Sneak + Activate console anytime for 3D height controls.")
EndFunction

; ============================================================================
; Dismantle & Full Cleanup (Classic MessageBox path)
; ============================================================================

Bool Function ConfirmAndDismantle(Actor akPlayer)
    If FR_Msg_ConfirmDismantle == None
        Return false
    EndIf

    Int confirm = FR_Msg_ConfirmDismantle.Show()
    If confirm != 0
        Return false
    EndIf

    DismantleSiteDirect(akPlayer)
    Return true
EndFunction
