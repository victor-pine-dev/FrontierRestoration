ScriptName FR_ManagerQuestScript Extends Quest
{Central manager quest for Frontier Restoration: grants starter items, tracks all restored sites, handles Hybrid Contractor payments, and drives the pocket Command Slate.}

Group RequiredForms
    Potion Property FR_CommandSlate Auto Const
    Potion Property FR_RestorationRelay Auto Const
    MiscObject Property Credits001 Auto Const
    MiscObject Property MatIron Auto Const
    MiscObject Property MatAluminum Auto Const
    MiscObject Property MatZeroWire Auto Const
    Keyword Property FR_LinkSiteHome Auto Const
    Faction Property FR_AllyFaction Auto Const
    RefCollectionAlias Property FR_Alias_Consoles Auto Const
    RefCollectionAlias Property FR_Alias_Modules Auto Const
    RefCollectionAlias Property FR_Alias_Staff Auto Const
EndGroup

Group Messages
    Message Property FR_Msg_SlateMain Auto Const
    Message Property FR_Msg_TravelAndMap Auto Const
    Message Property FR_Msg_HybridPay Auto Const
    Message Property FR_Msg_DeployModule Auto Const
    Message Property FR_Msg_ChooseBeacon Auto Const
    Message Property FR_Msg_AssignStaff Auto Const
    Message Property FR_Msg_OrderRelay Auto Const
EndGroup

Group Tuning
    Int Property FR_RelayCreditCost = 1500 Auto Const
    Float Property FR_RemoteModuleRadius = 60.0 Auto Const
EndGroup

Group StaffNames
    Message[] Property MaleNames Auto Const
    Message[] Property FemaleNames Auto Const
EndGroup

Bool bStarterKitGranted = false
Bool bMapTrackingHidden = false
Int NextSiteNumber = 0
FR_SiteConsoleScript[] ActiveSites
FR_SiteConsoleScript LastActiveSite
Actor[] NamedStaffRefs
Message[] UsedStaffNames

Function SetLastActiveSite(FR_SiteConsoleScript akSite)
    If akSite != None
        LastActiveSite = akSite
    EndIf
EndFunction

Int Function AllocateSiteNumber()
    NextSiteNumber += 1
    Return NextSiteNumber
EndFunction

FR_ModuleSpawnerScript Function GetModuleSpawner()
    Return (Self as Quest) as FR_ModuleSpawnerScript
EndFunction

; ============================================================================
; Initialization & Save Load Recovery
; ============================================================================

Event OnQuestInit()
    EnsureInitialized()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    EnsureStarterKit()
    SyncMapTracking()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    EnsureInitialized()
    EnsureStarterKit()
    SyncMapTracking()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
EndEvent

Function SyncMapTracking()
    EnsureInitialized()
    Bool shouldShow = (!bMapTrackingHidden) && (ActiveSites.Length > 0)
    SetObjectiveDisplayed(10, shouldShow, false)

    Int i = 0
    While i < ActiveSites.Length
        FR_SiteConsoleScript site = ActiveSites[i]
        If site != None && site.Is3DLoaded()
            site.RefreshSiteMapMarker(false)
            site.EnsureAllStaffNamed()
        EndIf
        i += 1
    EndWhile
EndFunction

Function EnsureInitialized()
    If ActiveSites == None
        ActiveSites = new FR_SiteConsoleScript[0]
    EndIf
    If NamedStaffRefs == None
        NamedStaffRefs = new Actor[0]
    EndIf
    If UsedStaffNames == None
        UsedStaffNames = new Message[0]
    EndIf
EndFunction

Function EnsureStaffNamed(Actor akStaff, Bool abIsGuard = false)
    EnsureInitialized()
    If akStaff == None
        Return
    EndIf

    If NamedStaffRefs.Find(akStaff) >= 0
        Return
    EndIf

    ActorBase ab = akStaff.GetLeveledActorBase()
    Int sex = -1
    If ab != None
        sex = ab.GetSex()
    EndIf
    If sex != 0 && sex != 1
        sex = Utility.RandomInt(0, 1)
    EndIf

    Message[] pool = MaleNames
    If sex == 1
        pool = FemaleNames
    EndIf
    If pool == None || pool.Length == 0
        Return
    EndIf

    Int half = pool.Length / 2
    Int startIdx = 0
    Int endIdx = half - 1
    If abIsGuard
        startIdx = half
        endIdx = pool.Length - 1
    EndIf
    If endIdx < startIdx
        startIdx = 0
        endIdx = pool.Length - 1
    EndIf

    Message chosen = None
    Int attempt = 0
    While attempt < 20 && chosen == None
        Message candidate = pool[Utility.RandomInt(startIdx, endIdx)]
        If candidate != None && UsedStaffNames.Find(candidate) < 0
            chosen = candidate
        EndIf
        attempt += 1
    EndWhile

    If chosen == None
        Int idx = startIdx
        While idx <= endIdx && chosen == None
            Message scan = pool[idx]
            If scan != None && UsedStaffNames.Find(scan) < 0
                chosen = scan
            EndIf
            idx += 1
        EndWhile
    EndIf

    If chosen == None
        chosen = pool[Utility.RandomInt(startIdx, endIdx)]
    EndIf

    If chosen != None
        akStaff.SetOverrideName(chosen)
        If NamedStaffRefs.Length < 120
            NamedStaffRefs.Add(akStaff)
        EndIf
        If UsedStaffNames.Length < 120 && UsedStaffNames.Find(chosen) < 0
            UsedStaffNames.Add(chosen)
        EndIf
    EndIf
EndFunction

Function ReleaseStaffName(Actor akStaff)
    EnsureInitialized()
    If akStaff == None
        Return
    EndIf

    Int idx = NamedStaffRefs.Find(akStaff)
    If idx >= 0
        NamedStaffRefs.Remove(idx)
    EndIf
EndFunction

Function EnsureStarterKit()
    If bStarterKitGranted
        Return
    EndIf

    Actor player = Game.GetPlayer()
    If player == None
        Return
    EndIf

    If FR_CommandSlate != None
        player.AddItem(FR_CommandSlate, 1, true)
    EndIf
    If FR_RestorationRelay != None
        player.AddItem(FR_RestorationRelay, 1, true)
    EndIf

    bStarterKitGranted = true
    Debug.Notification("Frontier Restoration: Command Slate & Starter Relay added to Aid inventory.")
EndFunction

; ============================================================================
; Site Registry
; ============================================================================

Function RegisterSite(FR_SiteConsoleScript akSite)
    EnsureInitialized()
    If akSite == None
        Return
    EndIf

    If ActiveSites.Find(akSite) < 0
        ActiveSites.Add(akSite)
    EndIf

    If FR_Alias_Consoles != None
        FR_Alias_Consoles.AddRef(akSite)
    EndIf

    LastActiveSite = akSite
    SyncMapTracking()
EndFunction

Function UnregisterSite(FR_SiteConsoleScript akSite)
    EnsureInitialized()
    If akSite == None
        Return
    EndIf

    Int idx = ActiveSites.Find(akSite)
    If idx >= 0
        ActiveSites.Remove(idx)
    EndIf

    If FR_Alias_Consoles != None
        FR_Alias_Consoles.RemoveRef(akSite)
    EndIf

    SyncMapTracking()
EndFunction

FR_SiteConsoleScript Function FindNearestSite(ObjectReference akOrigin, Float afMaxRadius = 60.0)
    EnsureInitialized()
    If akOrigin == None
        Return None
    EndIf

    FR_SiteConsoleScript bestSite = None
    Float bestDist = afMaxRadius
    Int i = 0

    While i < ActiveSites.Length
        FR_SiteConsoleScript candidate = ActiveSites[i]
        If candidate != None && candidate.Is3DLoaded()
            Float dist = akOrigin.GetDistance(candidate)
            If dist <= bestDist
                bestDist = dist
                bestSite = candidate
            EndIf
        EndIf
        i += 1
    EndWhile

    Return bestSite
EndFunction

; ============================================================================
; Hybrid Contractor Payment Helper
; ============================================================================

Bool Function TryPayHybridCost(Int aiFullCredits, Int aiDiscountCredits, Int aiIron, Int aiAluminum, Int aiZeroWire)
    Actor player = Game.GetPlayer()
    If player == None || Credits001 == None || FR_Msg_HybridPay == None
        Return false
    EndIf

    Int choice = FR_Msg_HybridPay.Show(aiFullCredits as Float, aiDiscountCredits as Float, aiIron as Float, aiAluminum as Float, aiZeroWire as Float)

    If choice == 0
        ; Full Credits (Contractor Supply Drop)
        Int playerCredits = player.GetItemCount(Credits001)
        If playerCredits < aiFullCredits
            Debug.Notification("Not enough Credits. Need " + aiFullCredits + " Credits (have " + playerCredits + ").")
            Return false
        EndIf
        player.RemoveItem(Credits001, aiFullCredits, false)
        Return true

    ElseIf choice == 1
        ; Discounted Credits + Scavenged Materials
        Int curCredits = player.GetItemCount(Credits001)
        Int curIron = 0
        Int curAlum = 0
        Int curWire = 0

        If MatIron != None
            curIron = player.GetItemCount(MatIron)
        EndIf
        If MatAluminum != None
            curAlum = player.GetItemCount(MatAluminum)
        EndIf
        If MatZeroWire != None
            curWire = player.GetItemCount(MatZeroWire)
        EndIf

        If curCredits < aiDiscountCredits || curIron < aiIron || curAlum < aiAluminum || curWire < aiZeroWire
            Debug.Notification("Missing resources! Need " + aiDiscountCredits + " cr, " + aiIron + " Iron, " + aiAlumString(aiAluminum) + ", " + aiZeroWire + " Zero Wire.")
            Return false
        EndIf

        If aiDiscountCredits > 0
            player.RemoveItem(Credits001, aiDiscountCredits, false)
        EndIf
        If aiIron > 0 && MatIron != None
            player.RemoveItem(MatIron, aiIron, false)
        EndIf
        If aiAluminum > 0 && MatAluminum != None
            player.RemoveItem(MatAluminum, aiAluminum, false)
        EndIf
        If aiZeroWire > 0 && MatZeroWire != None
            player.RemoveItem(MatZeroWire, aiZeroWire, false)
        EndIf

        Return true
    EndIf

    Return false
EndFunction

String Function aiAlumString(Int aiCount)
    Return aiCount + " Aluminum"
EndFunction

; ============================================================================
; Pocket Command Slate Menu
; ============================================================================

Function OpenCommandSlateMenu(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None || FR_Msg_SlateMain == None
        Return
    EndIf

    Bool keepOpen = true
    While keepOpen
        Int choice = FR_Msg_SlateMain.Show(ActiveSites.Length as Float)

        If choice == 0
            ShowGlobalReport()
        ElseIf choice == 1
            If OpenTravelAndMapMenu(akPlayer)
                keepOpen = false
            EndIf
        ElseIf choice == 2
            WireAllPendingCredits(akPlayer)
        ElseIf choice == 3
            OpenModuleDeployPrompt(akPlayer)
        ElseIf choice == 4
            OpenConstructionBeaconPrompt(akPlayer)
            keepOpen = false
        ElseIf choice == 5
            MoveNearestConsoleHere(akPlayer)
            keepOpen = false
        ElseIf choice == 6
            AssignStaffWorkZonePrompt(akPlayer)
            keepOpen = false
        ElseIf choice == 7
            OrderRelayPrompt(akPlayer)
        Else
            keepOpen = false
        EndIf
    EndWhile
EndFunction

Bool Function OpenTravelAndMapMenu(Actor akPlayer)
    EnsureInitialized()
    If FR_Msg_TravelAndMap == None
        Return false
    EndIf

    While true
        Int choice = FR_Msg_TravelAndMap.Show(ActiveSites.Length as Float)
        If choice == 0
            FR_SiteConsoleScript recent = LastActiveSite
            If recent == None && ActiveSites.Length > 0
                recent = ActiveSites[ActiveSites.Length - 1]
            EndIf
            If TryFastTravelToSite(recent)
                Return true
            EndIf
        ElseIf choice >= 1 && choice <= 4
            Int idx = choice - 1
            If idx < ActiveSites.Length && ActiveSites[idx] != None
                If TryFastTravelToSite(ActiveSites[idx])
                    Return true
                EndIf
            Else
                Debug.Notification("You only have " + ActiveSites.Length + " restored site(s).")
            EndIf
        ElseIf choice == 5
            bMapTrackingHidden = !bMapTrackingHidden
            SyncMapTracking()
            If bMapTrackingHidden
                Debug.Notification("Galaxy & Planet Map Markers HIDDEN.")
            Else
                Debug.Notification("Galaxy & Planet Map Markers ENABLED! Track 'Frontier Restoration - Restored Sites' in Missions.")
            EndIf
        ElseIf choice == 6
            FR_SiteConsoleScript nearSite = FindNearestSite(akPlayer, 150.0)
            If nearSite != None
                nearSite.RefreshSiteMapMarker(true)
            Else
                Debug.Notification("Stand within 150m of a restored site to refresh its POI map marker.")
            EndIf
        Else
            Return false
        EndIf
    EndWhile

    Return false
EndFunction

Bool Function TryFastTravelToSite(FR_SiteConsoleScript akSite)
    If akSite == None
        Debug.Notification("No restored sites yet.")
        Return false
    EndIf

    Debug.Notification("Fast traveling to " + akSite.GetSiteName() + "...")
    Game.FastTravel(akSite)
    Return true
EndFunction

Function ShowGlobalReport()
    If ActiveSites.Length == 0
        Debug.MessageBox("Frontier Command Slate\n\nNo sites restored yet. Clear any abandoned mine, outpost, or space station and activate a Restoration Relay from your Aid inventory.")
        Return
    EndIf

    String report = "Frontier Command Slate (" + ActiveSites.Length + " Sites)\n\n"
    Int i = 0
    While i < ActiveSites.Length
        FR_SiteConsoleScript site = ActiveSites[i]
        If site != None
            report += site.GetStatusSummaryLine() + "\n"
        EndIf
        i += 1
    EndWhile

    Debug.MessageBox(report)
EndFunction

Function WireAllPendingCredits(Actor akPlayer)
    Int totalWired = 0
    Int i = 0

    While i < ActiveSites.Length
        FR_SiteConsoleScript site = ActiveSites[i]
        If site != None
            totalWired += site.CollectCreditsRemote()
        EndIf
        i += 1
    EndWhile

    If totalWired > 0 && Credits001 != None
        akPlayer.AddItem(Credits001, totalWired, false)
        Debug.Notification("Wired " + totalWired + " Credits from restored facilities.")
    Else
        Debug.Notification("No pending Credits available across restored sites.")
    EndIf
EndFunction

Function OpenModuleDeployPrompt(Actor akPlayer, FR_SiteConsoleScript akExplicitSite = None)
    FR_SiteConsoleScript targetSite = akExplicitSite
    If targetSite == None
        targetSite = FindNearestSite(akPlayer, FR_RemoteModuleRadius)
    EndIf

    If targetSite == None
        Debug.Notification("Stand within " + (FR_RemoteModuleRadius as Int) + "m of one of your restored sites to deploy a module.")
        Return
    EndIf

    If targetSite.GetStage() < 2
        Debug.Notification(targetSite.GetSiteName() + " must reach Stage 2 before deploying Module Bundles.")
        Return
    EndIf

    If FR_Msg_DeployModule == None
        Return
    EndIf

    Int bundleChoice = FR_Msg_DeployModule.Show()
    If bundleChoice >= 0 && bundleChoice <= 5
        ; Buttons 0..5 map to Bundle IDs 1..6
        targetSite.DeployOrToggleModule(bundleChoice + 1, akPlayer)
    EndIf
EndFunction

Function OpenConstructionBeaconPrompt(Actor akPlayer)
    EnsureInitialized()
    FR_SiteConsoleScript targetSite = FindNearestSite(akPlayer, 100.0)
    If targetSite == None
        targetSite = LastActiveSite
    EndIf
    If targetSite == None && ActiveSites.Length == 1
        targetSite = ActiveSites[0]
    EndIf

    If targetSite == None
        Debug.Notification("Stand near a restored site (or activate its console first) to place a Construction Beacon.")
        Return
    EndIf

    targetSite.OpenChooseBeaconPrompt(akPlayer)
EndFunction

Function MoveNearestConsoleHere(Actor akPlayer)
    FR_SiteConsoleScript targetSite = FindNearestSite(akPlayer, 100.0)
    If targetSite == None
        Debug.Notification("Stand within 100m of one of your restored sites to move its console.")
        Return
    EndIf
    targetSite.RelocateConsoleToPlayer(akPlayer)
EndFunction

Function AssignStaffWorkZonePrompt(Actor akPlayer)
    EnsureInitialized()
    FR_SiteConsoleScript targetSite = FindNearestSite(akPlayer, 100.0)
    If targetSite == None
        targetSite = LastActiveSite
    EndIf
    If targetSite == None && ActiveSites.Length == 1
        targetSite = ActiveSites[0]
    EndIf

    If targetSite == None
        Debug.Notification("No restored site found. Activate your site console first.")
        Return
    EndIf

    If targetSite.GetStage() < 3
        Debug.Notification(targetSite.GetSiteName() + " has no staff yet. Complete Step 3 on the console to hire Workers & Guards first.")
        Return
    EndIf

    If FR_Msg_AssignStaff == None
        Return
    EndIf

    Int c = FR_Msg_AssignStaff.Show()
    If c == 0
        targetSite.AssignStaffZone(akPlayer, false)
    ElseIf c == 1
        targetSite.AssignStaffZone(akPlayer, true)
    ElseIf c == 2
        targetSite.ResetStaffToConsole()
    EndIf
EndFunction

Function OrderRelayPrompt(Actor akPlayer)
    If FR_Msg_OrderRelay == None || FR_RestorationRelay == None || Credits001 == None
        Return
    EndIf

    Int confirm = FR_Msg_OrderRelay.Show(FR_RelayCreditCost as Float)
    If confirm == 0
        Int playerCredits = akPlayer.GetItemCount(Credits001)
        If playerCredits < FR_RelayCreditCost
            Debug.Notification("Not enough Credits. Need " + FR_RelayCreditCost + " Credits.")
            Return
        EndIf
        akPlayer.RemoveItem(Credits001, FR_RelayCreditCost, false)
        akPlayer.AddItem(FR_RestorationRelay, 1, false)
        Debug.Notification("Restoration Relay delivered to Aid inventory.")
    EndIf
EndFunction
