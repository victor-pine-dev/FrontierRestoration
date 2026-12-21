ScriptName FR_SiteConsoleScript Extends ObjectReference
{Attached to each deployed FR_SiteConsole. Manages restoration stages, security/cleanup, staff spawning, game-time yields, module bundles, and dismantling.}

Group CoreLinks
    FR_ManagerQuestScript Property FR_ManagerQuest Auto Const
    Form Property FR_DefaultYieldLocker Auto Const
    Form Property FR_WorkZoneMarkerForm Auto Const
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
    If FR_ManagerQuest != None
        FR_ManagerQuest.SetLastActiveSite(Self)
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
                If FR_ManagerQuest != None
                    FR_ManagerQuest.OpenModuleDeployPrompt(player, Self)
                EndIf
            ElseIf choice == 2
                If OpenMoveConsoleMenu(player)
                    keepOpen = false
                EndIf
            ElseIf choice == 3
                OpenSecurityMenu()
            ElseIf choice == 4
                RecallStaffToConsole()
            ElseIf choice == 5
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
