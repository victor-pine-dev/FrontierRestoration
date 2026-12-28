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

Group TerminalUI
    Form Property FR_Term_Slate_Constellation Auto Const
    Form Property FR_Term_Slate_UC Auto Const
    Form Property FR_Term_Slate_Ryujin Auto Const
    Form Property FR_Term_Slate_Freestar Auto Const
    Form Property FR_Term_Slate_NASA Auto Const
    Form Property FR_Term_Site_Constellation Auto Const
    Form Property FR_Term_Site_UC Auto Const
    Form Property FR_Term_Site_Ryujin Auto Const
    Form Property FR_Term_Site_Freestar Auto Const
    Form Property FR_Term_Site_NASA Auto Const
EndGroup

Group StatusTokens
    Message Property FR_Tok_ThemeConst Auto Const
    Message Property FR_Tok_ThemeUC Auto Const
    Message Property FR_Tok_ThemeRyujin Auto Const
    Message Property FR_Tok_ThemeFS Auto Const
    Message Property FR_Tok_ThemeNASA Auto Const
    Message Property FR_Tok_On Auto Const
    Message Property FR_Tok_Off Auto Const
    Message Property FR_Tok_None Auto Const
    Message Property FR_Tok_EmptySlot Auto Const
    Message Property FR_Tok_Yes Auto Const
    Message Property FR_Tok_Stage0 Auto Const
    Message Property FR_Tok_Stage1 Auto Const
    Message Property FR_Tok_Stage2 Auto Const
    Message Property FR_Tok_Stage3 Auto Const
    Message Property FR_Tok_RoleNone Auto Const
    Message Property FR_Tok_RoleMining Auto Const
    Message Property FR_Tok_RoleTrade Auto Const
    Message Property FR_Tok_RoleResearch Auto Const
    Message Property FR_Tok_RoleFarm Auto Const
    Message Property FR_Tok_FacIndep Auto Const
    Message Property FR_Tok_FacUC Auto Const
    Message Property FR_Tok_FacFS Auto Const
    Message Property FR_Tok_FacFarm Auto Const
    Message Property FR_Tok_SecSafe Auto Const
    Message Property FR_Tok_SecRaids Auto Const
    Message Property FR_Tok_Hint0 Auto Const
    Message Property FR_Tok_Hint1 Auto Const
    Message Property FR_Tok_Hint2 Auto Const
    Message Property FR_Tok_Hint3 Auto Const
    Message Property FR_Tok_ModDeployed Auto Const
    Message Property FR_Tok_ModPacked Auto Const
    Message Property FR_Tok_ModUnowned Auto Const
    Message Property FR_Tok_ProjIdle Auto Const
    Message Property FR_Tok_ProjTurret Auto Const
    Message Property FR_Tok_ProjGreenhouse Auto Const
    Message Property FR_Tok_ProjLounge Auto Const
    Message Property FR_Tok_ProjWorkshop Auto Const
    Message Property FR_Tok_ItemStep1 Auto Const
    Message Property FR_Tok_ItemRole1 Auto Const
    Message Property FR_Tok_ItemRole2 Auto Const
    Message Property FR_Tok_ItemRole3 Auto Const
    Message Property FR_Tok_ItemRole4 Auto Const
    Message Property FR_Tok_ItemFac1 Auto Const
    Message Property FR_Tok_ItemFac2 Auto Const
    Message Property FR_Tok_ItemFac3 Auto Const
    Message Property FR_Tok_ItemFac4 Auto Const
    Message Property FR_Tok_ItemMod1 Auto Const
    Message Property FR_Tok_ItemMod2 Auto Const
    Message Property FR_Tok_ItemMod3 Auto Const
    Message Property FR_Tok_ItemMod4 Auto Const
    Message Property FR_Tok_ItemMod5 Auto Const
    Message Property FR_Tok_ItemMod6 Auto Const
    Message Property FR_Tok_ItemBcn1 Auto Const
    Message Property FR_Tok_ItemBcn2 Auto Const
    Message Property FR_Tok_ItemBcn3 Auto Const
    Message Property FR_Tok_ItemBcn4 Auto Const
    Message Property FR_Tok_ChkReady Auto Const
    Message Property FR_Tok_ChkFreePlace Auto Const
    Message Property FR_Tok_ChkFreePack Auto Const
    Message Property FR_Tok_ChkLocked Auto Const
    Message Property FR_Tok_ChkAlreadyDone Auto Const
    Message Property FR_Tok_ChkBusyBeacon Auto Const
    Message Property FR_Tok_ChkNoSite Auto Const
    Message Property FR_Tok_ChkSuccess Auto Const
    Message Property FR_Tok_ChkNoCreds Auto Const
    Message Property FR_Tok_ChkNoMats Auto Const
    Message Property FR_Tok_ChkDismantled Auto Const
    Message Property FR_Tok_ChkWaiting Auto Const
EndGroup

Bool bStarterKitGranted = false
Bool bMapTrackingHidden = false
Int NextSiteNumber = 0
FR_SiteConsoleScript[] ActiveSites
FR_SiteConsoleScript LastActiveSite
Actor[] NamedStaffRefs
Message[] UsedStaffNames

; Frontier OS (v1.8) state
Int SlateThemeIndex = 0
Bool bAutoMatchSiteTheme = true
Bool bUseClassicPopup = false
ObjectReference HiddenTerminalRef
Int HiddenTerminalMode = 0
Int HiddenTerminalTheme = -1
FR_SiteConsoleScript ActiveTerminalSite
FR_SiteConsoleScript PendingMoveConsoleSite
Int PendingMoveTicks = 0
Int PendingBuyKind = 0
Int PendingBuySub = 0
Int ChkFullCr = 0
Int ChkDiscCr = 0
Int ChkIron = 0
Int ChkAlum = 0
Int ChkWire = 0
; v1.8.1 dual cached refs so Slate and Site Console stay warm without recreating
ObjectReference HiddenSlateTermRef
Int HiddenSlateTheme = -1
ObjectReference HiddenSiteTermRef
Int HiddenSiteTheme = -1

Bool Function IsClassicPopupMode()
    Return bUseClassicPopup
EndFunction

Int Function GetSiteNumber(FR_SiteConsoleScript akSite)
    EnsureInitialized()
    If akSite == None
        Return 0
    EndIf
    Int idx = ActiveSites.Find(akSite)
    If idx >= 0
        Return idx + 1
    EndIf
    Return 1
EndFunction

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
    If HiddenTerminalRef != None
        UnregisterForRemoteEvent(HiddenTerminalRef, "OnTerminalMenuItemRun")
        HiddenTerminalRef.DisableNoWait(false)
        HiddenTerminalRef.Delete()
        HiddenTerminalRef = None
    EndIf
    If HiddenSlateTermRef != None
        RegisterForRemoteEvent(HiddenSlateTermRef, "OnTerminalMenuItemRun")
    EndIf
    If HiddenSiteTermRef != None
        RegisterForRemoteEvent(HiddenSiteTermRef, "OnTerminalMenuItemRun")
    EndIf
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
        ElseIf choice == 8
            bUseClassicPopup = false
            Debug.Notification("Switched back to Frontier OS Terminal mode! Reopen the slate or any console.")
            keepOpen = false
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

; ============================================================================
; Frontier OS (v1.8): Native Full-Screen Terminal UI & Checkout Engine
; ============================================================================

Function RequestOpenCommandSlate(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None
        Return
    EndIf

    If bUseClassicPopup || GetSlateTerminalForm(SlateThemeIndex) == None
        OpenCommandSlateMenu(akPlayer)
        Return
    EndIf

    If !Utility.IsGameMenuPaused()
        OpenSlateTerminalOS(akPlayer)
        Return
    EndIf

    Debug.Notification("Frontier Command OS ready - close Inventory to open! (Tip: Favorite the slate for 1-key open.)")
    StartTimer(0.01, 1)
EndFunction

Event OnTimer(Int aiTimerID)
    If aiTimerID == 1
        OpenSlateTerminalOS(Game.GetPlayer())
    ElseIf aiTimerID == 2
        ; Keep cached terminals warm & 3D-loaded at 0.001 scale for instant reopen
    ElseIf aiTimerID == 3
        If PendingMoveConsoleSite == None
            PendingMoveTicks = 0
            Return
        EndIf
        If Utility.IsGameMenuPaused() && PendingMoveTicks < 120
            PendingMoveTicks += 1
            StartTimer(0.25, 3)
            Return
        EndIf
        FR_SiteConsoleScript moveTarget = PendingMoveConsoleSite
        PendingMoveConsoleSite = None
        PendingMoveTicks = 0
        moveTarget.OpenMoveConsoleMenu(Game.GetPlayer())
    EndIf
EndEvent

Int Function ResolveSiteThemeIndex(FR_SiteConsoleScript akSite)
    If bAutoMatchSiteTheme && akSite != None && akSite.GetStage() >= 3
        Int fac = akSite.GetFactionFlavor()
        If fac == 1
            Return 0 ; Constellation (Independent)
        ElseIf fac == 2
            Return 1 ; United Colonies
        ElseIf fac == 3
            Return 3 ; Freestar Collective
        ElseIf fac == 4
            Return 4 ; NASA (Homestead Farmers)
        EndIf
    EndIf
    Return SlateThemeIndex
EndFunction

Form Function GetSlateTerminalForm(Int aiTheme)
    If aiTheme == 1 && FR_Term_Slate_UC != None
        Return FR_Term_Slate_UC
    ElseIf aiTheme == 2 && FR_Term_Slate_Ryujin != None
        Return FR_Term_Slate_Ryujin
    ElseIf aiTheme == 3 && FR_Term_Slate_Freestar != None
        Return FR_Term_Slate_Freestar
    ElseIf aiTheme == 4 && FR_Term_Slate_NASA != None
        Return FR_Term_Slate_NASA
    EndIf
    Return FR_Term_Slate_Constellation
EndFunction

Form Function GetSiteTerminalForm(Int aiTheme)
    If aiTheme == 1 && FR_Term_Site_UC != None
        Return FR_Term_Site_UC
    ElseIf aiTheme == 2 && FR_Term_Site_Ryujin != None
        Return FR_Term_Site_Ryujin
    ElseIf aiTheme == 3 && FR_Term_Site_Freestar != None
        Return FR_Term_Site_Freestar
    ElseIf aiTheme == 4 && FR_Term_Site_NASA != None
        Return FR_Term_Site_NASA
    EndIf
    Return FR_Term_Site_Constellation
EndFunction

Message Function GetThemeToken(Int aiTheme)
    If aiTheme == 1 && FR_Tok_ThemeUC != None
        Return FR_Tok_ThemeUC
    ElseIf aiTheme == 2 && FR_Tok_ThemeRyujin != None
        Return FR_Tok_ThemeRyujin
    ElseIf aiTheme == 3 && FR_Tok_ThemeFS != None
        Return FR_Tok_ThemeFS
    ElseIf aiTheme == 4 && FR_Tok_ThemeNASA != None
        Return FR_Tok_ThemeNASA
    EndIf
    Return FR_Tok_ThemeConst
EndFunction

Message Function GetStageToken(Int aiStage)
    If aiStage == 1 && FR_Tok_Stage1 != None
        Return FR_Tok_Stage1
    ElseIf aiStage == 2 && FR_Tok_Stage2 != None
        Return FR_Tok_Stage2
    ElseIf aiStage >= 3 && FR_Tok_Stage3 != None
        Return FR_Tok_Stage3
    EndIf
    Return FR_Tok_Stage0
EndFunction

Message Function GetRoleToken(Int aiRole)
    If aiRole == 1 && FR_Tok_RoleMining != None
        Return FR_Tok_RoleMining
    ElseIf aiRole == 2 && FR_Tok_RoleTrade != None
        Return FR_Tok_RoleTrade
    ElseIf aiRole == 3 && FR_Tok_RoleResearch != None
        Return FR_Tok_RoleResearch
    ElseIf aiRole == 4 && FR_Tok_RoleFarm != None
        Return FR_Tok_RoleFarm
    EndIf
    Return FR_Tok_RoleNone
EndFunction

Message Function GetFactionToken(Int aiStage, Int aiFac)
    If aiStage < 3
        Return FR_Tok_None
    EndIf
    If aiFac == 2 && FR_Tok_FacUC != None
        Return FR_Tok_FacUC
    ElseIf aiFac == 3 && FR_Tok_FacFS != None
        Return FR_Tok_FacFS
    ElseIf aiFac == 4 && FR_Tok_FacFarm != None
        Return FR_Tok_FacFarm
    EndIf
    Return FR_Tok_FacIndep
EndFunction

Message Function GetHintToken(Int aiStage)
    If aiStage == 1 && FR_Tok_Hint1 != None
        Return FR_Tok_Hint1
    ElseIf aiStage == 2 && FR_Tok_Hint2 != None
        Return FR_Tok_Hint2
    ElseIf aiStage >= 3 && FR_Tok_Hint3 != None
        Return FR_Tok_Hint3
    EndIf
    Return FR_Tok_Hint0
EndFunction

Message Function GetProjectToken(Int aiProj)
    If aiProj == 1 && FR_Tok_ProjTurret != None
        Return FR_Tok_ProjTurret
    ElseIf aiProj == 2 && FR_Tok_ProjGreenhouse != None
        Return FR_Tok_ProjGreenhouse
    ElseIf aiProj == 3 && FR_Tok_ProjLounge != None
        Return FR_Tok_ProjLounge
    ElseIf aiProj == 4 && FR_Tok_ProjWorkshop != None
        Return FR_Tok_ProjWorkshop
    EndIf
    Return FR_Tok_ProjIdle
EndFunction

Function OpenSlateTerminalOS(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None
        Return
    EndIf
    ActiveTerminalSite = FindNearestSite(akPlayer, 100.0)
    If ActiveTerminalSite == None
        ActiveTerminalSite = LastActiveSite
    EndIf
    If ActiveTerminalSite == None && ActiveSites.Length == 1
        ActiveTerminalSite = ActiveSites[0]
    EndIf
    LaunchHiddenTerminal(akPlayer, 1, SlateThemeIndex, GetSlateTerminalForm(SlateThemeIndex))
EndFunction

Function OpenSiteTerminalOS(FR_SiteConsoleScript akSite, Actor akPlayer)
    EnsureInitialized()
    If akSite == None || akPlayer == None
        Return
    EndIf
    ActiveTerminalSite = akSite
    LastActiveSite = akSite
    Int themeIdx = ResolveSiteThemeIndex(akSite)
    LaunchHiddenTerminal(akPlayer, 2, themeIdx, GetSiteTerminalForm(themeIdx))
EndFunction

Function LaunchHiddenTerminal(Actor akPlayer, Int aiMode, Int aiTheme, Form akTermForm)
    If akPlayer == None || akTermForm == None
        OpenCommandSlateMenu(akPlayer)
        Return
    EndIf

    ObjectReference termRef = None
    Bool needsWarmup = false

    If aiMode == 1
        If HiddenSlateTermRef != None && HiddenSlateTheme != aiTheme
            UnregisterForRemoteEvent(HiddenSlateTermRef, "OnTerminalMenuItemRun")
            HiddenSlateTermRef.DisableNoWait(false)
            HiddenSlateTermRef.Delete()
            HiddenSlateTermRef = None
        EndIf
        If HiddenSlateTermRef == None
            HiddenSlateTermRef = akPlayer.PlaceAtMe(akTermForm, 1, true, false, false)
            HiddenSlateTheme = aiTheme
            needsWarmup = true
            If HiddenSlateTermRef != None
                RegisterForRemoteEvent(HiddenSlateTermRef, "OnTerminalMenuItemRun")
            EndIf
        EndIf
        termRef = HiddenSlateTermRef
    Else
        If HiddenSiteTermRef != None && HiddenSiteTheme != aiTheme
            UnregisterForRemoteEvent(HiddenSiteTermRef, "OnTerminalMenuItemRun")
            HiddenSiteTermRef.DisableNoWait(false)
            HiddenSiteTermRef.Delete()
            HiddenSiteTermRef = None
        EndIf
        If HiddenSiteTermRef == None
            HiddenSiteTermRef = akPlayer.PlaceAtMe(akTermForm, 1, true, false, false)
            HiddenSiteTheme = aiTheme
            needsWarmup = true
            If HiddenSiteTermRef != None
                RegisterForRemoteEvent(HiddenSiteTermRef, "OnTerminalMenuItemRun")
            EndIf
        EndIf
        termRef = HiddenSiteTermRef
    EndIf

    If termRef == None
        Debug.Notification("Could not open Frontier OS Terminal - opening Classic menu.")
        OpenCommandSlateMenu(akPlayer)
        Return
    EndIf

    If needsWarmup || termRef.IsDisabled() || !termRef.Is3DLoaded() || termRef.GetDistance(akPlayer) > 40.0
        termRef.MoveTo(akPlayer, 0.0, 0.0, -0.4, false)
        termRef.SetScale(0.001)
        termRef.EnableNoWait(false)
        termRef.WaitFor3DLoad()
    EndIf

    PopulateDesktopTokens(termRef, akPlayer, aiMode)
    SetTokenDataSafe(termRef, "ChkMsgTok", FR_Tok_ChkWaiting)

    Bool ok = termRef.Activate(akPlayer, true)

    If !ok
        Debug.Notification("Terminal OS blocked here (seated/menu) - opening Classic menu.")
        OpenCommandSlateMenu(akPlayer)
    Else
        Utility.WaitMenuPause(0.05)
        PopulateSubpageTokens(termRef, akPlayer)
    EndIf
EndFunction

Function SetTokenDataSafe(ObjectReference t, String asKey, Message akMsg)
    If t != None && akMsg != None
        t.AddTextReplacementData(asKey, akMsg)
    EndIf
EndFunction

Function PopulateWalletTokens(ObjectReference t, Actor p)
    If t == None || p == None
        Return
    EndIf
    Int cr = 0
    Int fe = 0
    Int al = 0
    Int zw = 0
    If Credits001 != None
        cr = p.GetItemCount(Credits001)
    EndIf
    If MatIron != None
        fe = p.GetItemCount(MatIron)
    EndIf
    If MatAluminum != None
        al = p.GetItemCount(MatAluminum)
    EndIf
    If MatZeroWire != None
        zw = p.GetItemCount(MatZeroWire)
    EndIf
    t.AddTextReplacementValue("PlayCr", cr)
    t.AddTextReplacementValue("PlayFe", fe)
    t.AddTextReplacementValue("PlayAl", al)
    t.AddTextReplacementValue("PlayZW", zw)
EndFunction

Function PopulateDesktopTokens(ObjectReference t, Actor p, Int aiMode)
    EnsureInitialized()
    If t == None || p == None
        Return
    EndIf

    PopulateWalletTokens(t, p)

    If aiMode == 1
        Int totalPend = 0
        Int i = 0
        While i < ActiveSites.Length
            If ActiveSites[i] != None
                totalPend += ActiveSites[i].GetPendingCredits()
            EndIf
            i += 1
        EndWhile
        t.AddTextReplacementValue("TotalSites", ActiveSites.Length)
        t.AddTextReplacementValue("TotalPendCr", totalPend)

        FR_SiteConsoleScript nearSite = FindNearestSite(p, 100.0)
        If nearSite == None
            nearSite = ActiveTerminalSite
        EndIf
        If nearSite != None
            t.AddTextReplacementValue("NearSiteNum", nearSite.GetSiteNumber())
            SetTokenDataSafe(t, "NearRoleTok", GetRoleToken(nearSite.GetSiteRole()))
        Else
            t.AddTextReplacementValue("NearSiteNum", 0)
            SetTokenDataSafe(t, "NearRoleTok", FR_Tok_None)
        EndIf
    Else
        FR_SiteConsoleScript actSite = ActiveTerminalSite
        If actSite != None
            Int stg = actSite.GetStage()
            t.AddTextReplacementValue("SiteNum", actSite.GetSiteNumber())
            SetTokenDataSafe(t, "SiteStageTok", GetStageToken(stg))
            SetTokenDataSafe(t, "SiteRoleTok", GetRoleToken(actSite.GetSiteRole()))
            SetTokenDataSafe(t, "SiteFacTok", GetFactionToken(stg, actSite.GetFactionFlavor()))
            t.AddTextReplacementValue("SiteStaff", actSite.GetStaffCount())
            t.AddTextReplacementValue("SiteGrowth", actSite.GetGrowthLevel())
            t.AddTextReplacementValue("SiteGrowthDays", actSite.GetCyclesSinceGrowth())
            t.AddTextReplacementValue("SiteGrowthReq", actSite.GetCyclesRequiredForNextGrowth())
            If stg >= 3
                t.AddTextReplacementValue("SiteDailyCr", actSite.GetDailyCreditsEstimate())
            Else
                t.AddTextReplacementValue("SiteDailyCr", 0)
            EndIf
            t.AddTextReplacementValue("SitePendCr", actSite.GetPendingCredits())
            t.AddTextReplacementValue("SitePendSup", actSite.GetPendingSupplyCycles())
            If actSite.GetAllowRaids()
                SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecRaids)
            Else
                SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecSafe)
            EndIf
            SetTokenDataSafe(t, "NextHintTok", GetHintToken(stg))
        Else
            t.AddTextReplacementValue("SiteNum", 0)
            SetTokenDataSafe(t, "SiteStageTok", FR_Tok_None)
            SetTokenDataSafe(t, "SiteRoleTok", FR_Tok_None)
            SetTokenDataSafe(t, "SiteFacTok", FR_Tok_None)
            t.AddTextReplacementValue("SiteStaff", 0)
            t.AddTextReplacementValue("SiteGrowth", 0)
            t.AddTextReplacementValue("SiteGrowthDays", 0)
            t.AddTextReplacementValue("SiteGrowthReq", 5)
            t.AddTextReplacementValue("SiteDailyCr", 0)
            t.AddTextReplacementValue("SitePendCr", 0)
            t.AddTextReplacementValue("SitePendSup", 0)
            SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecSafe)
            SetTokenDataSafe(t, "NextHintTok", FR_Tok_ChkNoSite)
        EndIf
    EndIf
EndFunction

Function PopulateSubpageTokens(ObjectReference t, Actor p)
    EnsureInitialized()
    If t == None || p == None
        Return
    EndIf

    ; Settings & Map markers
    SetTokenDataSafe(t, "ThemeTok", GetThemeToken(SlateThemeIndex))
    If bAutoMatchSiteTheme
        SetTokenDataSafe(t, "AutoMatchTok", FR_Tok_On)
    Else
        SetTokenDataSafe(t, "AutoMatchTok", FR_Tok_Off)
    EndIf
    If bMapTrackingHidden
        SetTokenDataSafe(t, "MapTrackTok", FR_Tok_Off)
    Else
        SetTokenDataSafe(t, "MapTrackTok", FR_Tok_On)
    EndIf

    ; Global site ledger (Slots 0..5)
    Int totalPend = 0
    Int slot = 0
    While slot < 6
        If slot < ActiveSites.Length && ActiveSites[slot] != None
            FR_SiteConsoleScript s = ActiveSites[slot]
            Int pend = s.GetPendingCredits()
            totalPend += pend
            SetTokenDataSafe(t, "S" + slot + "Role", GetRoleToken(s.GetSiteRole()))
            SetTokenDataSafe(t, "S" + slot + "Stage", GetStageToken(s.GetStage()))
            t.AddTextReplacementValue("S" + slot + "Growth", s.GetGrowthLevel())
            t.AddTextReplacementValue("S" + slot + "Staff", s.GetStaffCount())
            t.AddTextReplacementValue("S" + slot + "PendCr", pend)
        Else
            SetTokenDataSafe(t, "S" + slot + "Role", FR_Tok_EmptySlot)
            SetTokenDataSafe(t, "S" + slot + "Stage", FR_Tok_None)
            t.AddTextReplacementValue("S" + slot + "Growth", 0)
            t.AddTextReplacementValue("S" + slot + "Staff", 0)
            t.AddTextReplacementValue("S" + slot + "PendCr", 0)
        EndIf
        slot += 1
    EndWhile
    Int extra = 6
    While extra < ActiveSites.Length
        If ActiveSites[extra] != None
            totalPend += ActiveSites[extra].GetPendingCredits()
        EndIf
        extra += 1
    EndWhile
    t.AddTextReplacementValue("TotalSites", ActiveSites.Length)
    t.AddTextReplacementValue("TotalPendCr", totalPend)

    ; Nearest site info (for subpages opened from Slate)
    FR_SiteConsoleScript nearSite = FindNearestSite(p, 100.0)
    If nearSite == None
        nearSite = ActiveTerminalSite
    EndIf
    If nearSite != None
        t.AddTextReplacementValue("NearSiteNum", nearSite.GetSiteNumber())
        SetTokenDataSafe(t, "NearRoleTok", GetRoleToken(nearSite.GetSiteRole()))
    Else
        t.AddTextReplacementValue("NearSiteNum", 0)
        SetTokenDataSafe(t, "NearRoleTok", FR_Tok_None)
    EndIf

    ; Active site subpage tokens (Crew Growth & Module Badges)
    FR_SiteConsoleScript actSite = ActiveTerminalSite
    If actSite != None
        Int stg = actSite.GetStage()
        t.AddTextReplacementValue("SiteNum", actSite.GetSiteNumber())
        SetTokenDataSafe(t, "SiteStageTok", GetStageToken(stg))
        SetTokenDataSafe(t, "SiteRoleTok", GetRoleToken(actSite.GetSiteRole()))
        SetTokenDataSafe(t, "SiteFacTok", GetFactionToken(stg, actSite.GetFactionFlavor()))
        t.AddTextReplacementValue("SiteStaff", actSite.GetStaffCount())
        t.AddTextReplacementValue("SiteGrowth", actSite.GetGrowthLevel())
        t.AddTextReplacementValue("SiteGrowthDays", actSite.GetCyclesSinceGrowth())
        t.AddTextReplacementValue("SiteGrowthReq", actSite.GetCyclesRequiredForNextGrowth())
        If stg >= 3
            t.AddTextReplacementValue("SiteDailyCr", actSite.GetDailyCreditsEstimate())
        Else
            t.AddTextReplacementValue("SiteDailyCr", 0)
        EndIf
        t.AddTextReplacementValue("SitePendCr", actSite.GetPendingCredits())
        t.AddTextReplacementValue("SitePendSup", actSite.GetPendingSupplyCycles())
        If actSite.GetAllowRaids()
            SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecRaids)
        Else
            SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecSafe)
        EndIf
        If actSite.GetAutoExpand()
            SetTokenDataSafe(t, "SiteAutoTok", FR_Tok_On)
        Else
            SetTokenDataSafe(t, "SiteAutoTok", FR_Tok_Off)
        EndIf
        SetTokenDataSafe(t, "SiteProjTok", GetProjectToken(actSite.GetActiveProjectType()))
        t.AddTextReplacementValue("SiteDoneBcn", actSite.GetCompletedBeaconCount())
        SetTokenDataSafe(t, "NextHintTok", GetHintToken(stg))

        Int m = 1
        While m <= 6
            If actSite.IsModuleDeployed(m)
                SetTokenDataSafe(t, "Mod" + m + "Tok", FR_Tok_ModDeployed)
            ElseIf actSite.IsModuleBought(m)
                SetTokenDataSafe(t, "Mod" + m + "Tok", FR_Tok_ModPacked)
            Else
                SetTokenDataSafe(t, "Mod" + m + "Tok", FR_Tok_ModUnowned)
            EndIf
            m += 1
        EndWhile
    Else
        t.AddTextReplacementValue("SiteNum", 0)
        SetTokenDataSafe(t, "SiteStageTok", FR_Tok_None)
        SetTokenDataSafe(t, "SiteRoleTok", FR_Tok_None)
        SetTokenDataSafe(t, "SiteFacTok", FR_Tok_None)
        t.AddTextReplacementValue("SiteStaff", 0)
        t.AddTextReplacementValue("SiteGrowth", 0)
        t.AddTextReplacementValue("SiteGrowthDays", 0)
        t.AddTextReplacementValue("SiteGrowthReq", 5)
        t.AddTextReplacementValue("SiteDailyCr", 0)
        t.AddTextReplacementValue("SitePendCr", 0)
        t.AddTextReplacementValue("SitePendSup", 0)
        SetTokenDataSafe(t, "SiteSecTok", FR_Tok_SecSafe)
        SetTokenDataSafe(t, "SiteAutoTok", FR_Tok_On)
        SetTokenDataSafe(t, "SiteProjTok", FR_Tok_ProjIdle)
        t.AddTextReplacementValue("SiteDoneBcn", 0)
        SetTokenDataSafe(t, "NextHintTok", FR_Tok_ChkNoSite)
        Int mm = 1
        While mm <= 6
            SetTokenDataSafe(t, "Mod" + mm + "Tok", FR_Tok_ModUnowned)
            mm += 1
        EndWhile
    EndIf
EndFunction

Function PopulateAllTerminalTokens(ObjectReference t, Actor p)
    PopulateWalletTokens(t, p)
    PopulateSubpageTokens(t, p)
EndFunction

Function PrepareCheckout(ObjectReference t, Actor p, Int aiKind, Int aiSub)
    PendingBuyKind = aiKind
    PendingBuySub = aiSub
    ChkFullCr = 0
    ChkDiscCr = 0
    ChkIron = 0
    ChkAlum = 0
    ChkWire = 0

    Message itemTok = FR_Tok_None
    Message statusTok = FR_Tok_ChkReady
    FR_SiteConsoleScript s = ActiveTerminalSite

    If aiKind == 1
        itemTok = FR_Tok_ItemStep1
        ChkFullCr = 2500
        ChkDiscCr = 1000
        ChkIron = 10
        ChkAlum = 10
        ChkWire = 4
        If s == None
            statusTok = FR_Tok_ChkNoSite
        ElseIf s.GetStage() > 0
            statusTok = FR_Tok_ChkAlreadyDone
        EndIf
    ElseIf aiKind == 2
        ChkFullCr = 5000
        ChkDiscCr = 2000
        ChkIron = 15
        ChkAlum = 15
        ChkWire = 8
        If aiSub == 1
            itemTok = FR_Tok_ItemRole1
        ElseIf aiSub == 2
            itemTok = FR_Tok_ItemRole2
        ElseIf aiSub == 3
            itemTok = FR_Tok_ItemRole3
        Else
            itemTok = FR_Tok_ItemRole4
        EndIf
        If s == None
            statusTok = FR_Tok_ChkNoSite
        ElseIf s.GetStage() < 1
            statusTok = FR_Tok_ChkLocked
        ElseIf s.GetStage() > 1
            statusTok = FR_Tok_ChkAlreadyDone
        EndIf
    ElseIf aiKind == 3
        ChkFullCr = 7500
        ChkDiscCr = 3000
        ChkIron = 20
        ChkAlum = 20
        ChkWire = 10
        If aiSub == 1
            itemTok = FR_Tok_ItemFac1
        ElseIf aiSub == 2
            itemTok = FR_Tok_ItemFac2
        ElseIf aiSub == 3
            itemTok = FR_Tok_ItemFac3
        Else
            itemTok = FR_Tok_ItemFac4
        EndIf
        If s == None
            statusTok = FR_Tok_ChkNoSite
        ElseIf s.GetStage() < 2
            statusTok = FR_Tok_ChkLocked
        ElseIf s.GetStage() > 2
            statusTok = FR_Tok_ChkAlreadyDone
        EndIf
    ElseIf aiKind == 4
        If aiSub == 1
            itemTok = FR_Tok_ItemMod1
            ChkFullCr = 3500
            ChkDiscCr = 1500
            ChkIron = 12
            ChkAlum = 12
            ChkWire = 6
        ElseIf aiSub == 2
            itemTok = FR_Tok_ItemMod2
            ChkFullCr = 3000
            ChkDiscCr = 1200
            ChkIron = 10
            ChkAlum = 10
            ChkWire = 6
        ElseIf aiSub == 3
            itemTok = FR_Tok_ItemMod3
            ChkFullCr = 2500
            ChkDiscCr = 1000
            ChkIron = 10
            ChkAlum = 8
            ChkWire = 2
        ElseIf aiSub == 4
            itemTok = FR_Tok_ItemMod4
            ChkFullCr = 3500
            ChkDiscCr = 1500
            ChkIron = 10
            ChkAlum = 12
            ChkWire = 8
        ElseIf aiSub == 5
            itemTok = FR_Tok_ItemMod5
            ChkFullCr = 3000
            ChkDiscCr = 1200
            ChkIron = 10
            ChkAlum = 12
            ChkWire = 4
        Else
            itemTok = FR_Tok_ItemMod6
            ChkFullCr = 3500
            ChkDiscCr = 1500
            ChkIron = 12
            ChkAlum = 14
            ChkWire = 4
        EndIf
        If s == None
            statusTok = FR_Tok_ChkNoSite
        ElseIf s.GetStage() < 2
            statusTok = FR_Tok_ChkLocked
        ElseIf s.IsModuleDeployed(aiSub)
            statusTok = FR_Tok_ChkFreePack
            ChkFullCr = 0
            ChkDiscCr = 0
            ChkIron = 0
            ChkAlum = 0
            ChkWire = 0
        ElseIf s.IsModuleBought(aiSub)
            statusTok = FR_Tok_ChkFreePlace
            ChkFullCr = 0
            ChkDiscCr = 0
            ChkIron = 0
            ChkAlum = 0
            ChkWire = 0
        EndIf
    ElseIf aiKind == 5
        If aiSub == 1
            itemTok = FR_Tok_ItemBcn1
            ChkFullCr = 1500
            ChkDiscCr = 600
            ChkIron = 6
            ChkAlum = 6
            ChkWire = 3
        ElseIf aiSub == 2
            itemTok = FR_Tok_ItemBcn2
            ChkFullCr = 2000
            ChkDiscCr = 800
            ChkIron = 8
            ChkAlum = 10
            ChkWire = 3
        ElseIf aiSub == 3
            itemTok = FR_Tok_ItemBcn3
            ChkFullCr = 1800
            ChkDiscCr = 750
            ChkIron = 8
            ChkAlum = 6
            ChkWire = 2
        Else
            itemTok = FR_Tok_ItemBcn4
            ChkFullCr = 2200
            ChkDiscCr = 900
            ChkIron = 10
            ChkAlum = 10
            ChkWire = 4
        EndIf
        If s == None
            statusTok = FR_Tok_ChkNoSite
        ElseIf s.GetStage() < 3
            statusTok = FR_Tok_ChkLocked
        ElseIf s.GetActiveProjectType() > 0
            statusTok = FR_Tok_ChkBusyBeacon
        EndIf
    EndIf

    SetTokenDataSafe(t, "ChkItemTok", itemTok)
    SetTokenDataSafe(t, "ChkStatusTok", statusTok)
    SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkWaiting)
    t.AddTextReplacementValue("ChkFullCr", ChkFullCr)
    t.AddTextReplacementValue("ChkDiscCr", ChkDiscCr)
    t.AddTextReplacementValue("ChkIron", ChkIron)
    t.AddTextReplacementValue("ChkAlum", ChkAlum)
    t.AddTextReplacementValue("ChkWire", ChkWire)
    PopulateWalletTokens(t, p)
EndFunction

Int Function TryDeductPayment(Actor p, Bool abUseDiscount, Int aiFullCr, Int aiDiscCr, Int aiIron, Int aiAlum, Int aiWire)
    If p == None || Credits001 == None
        Return 1
    EndIf
    If !abUseDiscount
        If p.GetItemCount(Credits001) < aiFullCr
            Return 1
        EndIf
        If aiFullCr > 0
            p.RemoveItem(Credits001, aiFullCr, false)
        EndIf
        Return 0
    EndIf

    Int curCr = p.GetItemCount(Credits001)
    Int curFe = 0
    Int curAl = 0
    Int curZW = 0
    If MatIron != None
        curFe = p.GetItemCount(MatIron)
    EndIf
    If MatAluminum != None
        curAl = p.GetItemCount(MatAluminum)
    EndIf
    If MatZeroWire != None
        curZW = p.GetItemCount(MatZeroWire)
    EndIf
    If curCr < aiDiscCr || curFe < aiIron || curAl < aiAlum || curZW < aiWire
        Return 2
    EndIf
    If aiDiscCr > 0
        p.RemoveItem(Credits001, aiDiscCr, false)
    EndIf
    If aiIron > 0 && MatIron != None
        p.RemoveItem(MatIron, aiIron, false)
    EndIf
    If aiAlum > 0 && MatAluminum != None
        p.RemoveItem(MatAluminum, aiAlum, false)
    EndIf
    If aiWire > 0 && MatZeroWire != None
        p.RemoveItem(MatZeroWire, aiWire, false)
    EndIf
    Return 0
EndFunction

Function ExecutePendingCheckout(ObjectReference t, Actor p, Bool abUseDiscount)
    FR_SiteConsoleScript s = ActiveTerminalSite
    If s == None
        SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkNoSite)
        Return
    EndIf

    If PendingBuyKind == 1
        If s.GetStage() != 0
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkAlreadyDone)
            Return
        EndIf
    ElseIf PendingBuyKind == 2
        If s.GetStage() < 1
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkLocked)
            Return
        ElseIf s.GetStage() > 1
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkAlreadyDone)
            Return
        EndIf
    ElseIf PendingBuyKind == 3
        If s.GetStage() < 2
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkLocked)
            Return
        ElseIf s.GetStage() > 2
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkAlreadyDone)
            Return
        EndIf
    ElseIf PendingBuyKind == 4
        If s.GetStage() < 2
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkLocked)
            Return
        EndIf
        If s.IsModuleBought(PendingBuySub)
            s.MarkModuleBoughtAndDeployDirect(PendingBuySub, p)
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkSuccess)
            PopulateAllTerminalTokens(t, p)
            If s.IsModuleDeployed(PendingBuySub)
                SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkFreePack)
            Else
                SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkFreePlace)
            EndIf
            Return
        EndIf
    ElseIf PendingBuyKind == 5
        If s.GetStage() < 3
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkLocked)
            Return
        ElseIf s.GetActiveProjectType() > 0
            SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkBusyBeacon)
            Return
        EndIf
    Else
        Return
    EndIf

    Int payRes = TryDeductPayment(p, abUseDiscount, ChkFullCr, ChkDiscCr, ChkIron, ChkAlum, ChkWire)
    If payRes == 1
        SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkNoCreds)
        Debug.Notification("Not enough Credits. Need " + ChkFullCr + " cr.")
        Return
    ElseIf payRes == 2
        SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkNoMats)
        Debug.Notification("Missing Credits or Materials for Discounted Build.")
        Return
    EndIf

    If PendingBuyKind == 1
        s.CompleteStep1Direct()
        SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkAlreadyDone)
    ElseIf PendingBuyKind == 2
        s.CompleteStep2Direct(PendingBuySub)
        SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkAlreadyDone)
    ElseIf PendingBuyKind == 3
        s.CompleteStep3Direct(PendingBuySub)
        SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkAlreadyDone)
    ElseIf PendingBuyKind == 4
        s.MarkModuleBoughtAndDeployDirect(PendingBuySub, p)
        SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkFreePack)
        ChkFullCr = 0
        ChkDiscCr = 0
        ChkIron = 0
        ChkAlum = 0
        ChkWire = 0
        t.AddTextReplacementValue("ChkFullCr", 0)
        t.AddTextReplacementValue("ChkDiscCr", 0)
        t.AddTextReplacementValue("ChkIron", 0)
        t.AddTextReplacementValue("ChkAlum", 0)
        t.AddTextReplacementValue("ChkWire", 0)
    ElseIf PendingBuyKind == 5
        s.StartBeaconProjectDirect(PendingBuySub, p)
        SetTokenDataSafe(t, "ChkStatusTok", FR_Tok_ChkBusyBeacon)
    EndIf

    SetTokenDataSafe(t, "ChkMsgTok", FR_Tok_ChkSuccess)
    PopulateAllTerminalTokens(t, p)
EndFunction

Event ObjectReference.OnTerminalMenuItemRun(ObjectReference akSender, int auiMenuItemID, TerminalMenu akTerminalBase, ObjectReference akTerminalRef)
    Bool fromSlate = (HiddenSlateTermRef != None && (akSender == HiddenSlateTermRef || akTerminalRef == HiddenSlateTermRef))
    Bool fromSite = (HiddenSiteTermRef != None && (akSender == HiddenSiteTermRef || akTerminalRef == HiddenSiteTermRef))
    If !fromSlate && !fromSite
        Return
    EndIf

    ObjectReference tRef = akTerminalRef
    If tRef == None
        tRef = akSender
    EndIf
    Actor p = Game.GetPlayer()
    If tRef == None || p == None
        Return
    EndIf

    ; --- Command Slate: All Sites ---
    If auiMenuItemID == 101
        WireAllPendingCredits(p)
        PopulateAllTerminalTokens(tRef, p)

    ; --- Command Slate: Travel & Map ---
    ElseIf auiMenuItemID == 200
        FR_SiteConsoleScript recent = LastActiveSite
        If recent == None && ActiveSites.Length > 0
            recent = ActiveSites[ActiveSites.Length - 1]
        EndIf
        TryFastTravelToSite(recent)
    ElseIf auiMenuItemID >= 201 && auiMenuItemID <= 206
        Int sIdx = auiMenuItemID - 201
        If sIdx < ActiveSites.Length && ActiveSites[sIdx] != None
            TryFastTravelToSite(ActiveSites[sIdx])
        Else
            Debug.Notification("Slot #" + (sIdx + 1) + " is empty. Claim more sites with Restoration Relays.")
        EndIf
    ElseIf auiMenuItemID == 210
        bMapTrackingHidden = !bMapTrackingHidden
        SyncMapTracking()
        If bMapTrackingHidden
            Debug.Notification("Galaxy & Planet Mission Markers OFF.")
        Else
            Debug.Notification("Galaxy & Planet Mission Markers ON! Track 'Frontier Restoration - Restored Sites' in Missions.")
        EndIf
        PopulateAllTerminalTokens(tRef, p)
    ElseIf auiMenuItemID == 211
        FR_SiteConsoleScript nearMap = FindNearestSite(p, 150.0)
        If nearMap != None
            nearMap.RefreshSiteMapMarker(true)
        Else
            Debug.Notification("Stand within 150m of a restored site to refresh its Planet POI map marker.")
        EndIf

    ; --- Command Slate: Field Build target binding ---
    ElseIf auiMenuItemID == 301
        ActiveTerminalSite = FindNearestSite(p, FR_RemoteModuleRadius)
        PopulateAllTerminalTokens(tRef, p)
    ElseIf auiMenuItemID == 302
        ActiveTerminalSite = FindNearestSite(p, 100.0)
        If ActiveTerminalSite == None
            ActiveTerminalSite = LastActiveSite
        EndIf
        If ActiveTerminalSite == None && ActiveSites.Length == 1
            ActiveTerminalSite = ActiveSites[0]
        EndIf
        PopulateAllTerminalTokens(tRef, p)

    ; --- Command Slate: Field Tools ---
    ElseIf auiMenuItemID == 401
        MoveNearestConsoleHere(p)
        PopulateAllTerminalTokens(tRef, p)
    ElseIf auiMenuItemID == 402 || auiMenuItemID == 403 || auiMenuItemID == 404
        FR_SiteConsoleScript zSite = FindNearestSite(p, 100.0)
        If zSite == None
            zSite = LastActiveSite
        EndIf
        If zSite == None && ActiveSites.Length == 1
            zSite = ActiveSites[0]
        EndIf
        If zSite == None
            Debug.Notification("Stand near a restored site (or activate its console first).")
        ElseIf zSite.GetStage() < 3
            Debug.Notification(zSite.GetSiteName() + " has no crew yet. Complete Step 3 first.")
        ElseIf auiMenuItemID == 402
            zSite.AssignStaffZone(p, false)
        ElseIf auiMenuItemID == 403
            zSite.AssignStaffZone(p, true)
        Else
            zSite.ResetStaffToConsole()
        EndIf
    ElseIf auiMenuItemID == 405
        If FR_RestorationRelay != None && Credits001 != None
            If p.GetItemCount(Credits001) < FR_RelayCreditCost
                Debug.Notification("Not enough Credits. Need " + FR_RelayCreditCost + " cr for a Restoration Relay.")
            Else
                p.RemoveItem(Credits001, FR_RelayCreditCost, false)
                p.AddItem(FR_RestorationRelay, 1, false)
                Debug.Notification("Restoration Relay delivered to your Aid inventory!")
            EndIf
        EndIf
        PopulateWalletTokens(tRef, p)

    ; --- Site Console: Setup & Income ---
    ElseIf auiMenuItemID == 501
        If ActiveTerminalSite != None
            ActiveTerminalSite.CollectLocalYields(p)
            PopulateAllTerminalTokens(tRef, p)
        EndIf
    ElseIf auiMenuItemID == 502
        PrepareCheckout(tRef, p, 1, 1)

    ; --- Site Console: Crew & Growth ---
    ElseIf auiMenuItemID == 512
        If ActiveTerminalSite != None
            ActiveTerminalSite.RushOvertimeProjectOrGrowth(p)
            PopulateAllTerminalTokens(tRef, p)
        EndIf
    ElseIf auiMenuItemID == 513
        If ActiveTerminalSite != None
            ActiveTerminalSite.ToggleAutoExpandDirect()
            PopulateAllTerminalTokens(tRef, p)
        EndIf
    ElseIf auiMenuItemID == 514
        If ActiveTerminalSite != None
            ActiveTerminalSite.RecallStaffToConsole()
        EndIf
    ElseIf auiMenuItemID == 515
        If ActiveTerminalSite != None
            ActiveTerminalSite.PackUpBeaconProjects()
            PopulateAllTerminalTokens(tRef, p)
        EndIf

    ; --- Site Console: Security ---
    ElseIf auiMenuItemID == 521
        If ActiveTerminalSite != None
            ActiveTerminalSite.EnforceSiteSecurity(true)
        EndIf
    ElseIf auiMenuItemID == 522
        If ActiveTerminalSite != None
            ActiveTerminalSite.ToggleAllowRaidsDirect()
            PopulateAllTerminalTokens(tRef, p)
        EndIf

    ; --- Site Console: Positioning & Dismantle ---
    ElseIf auiMenuItemID == 531
        If ActiveTerminalSite != None
            ActiveTerminalSite.RelocateConsoleToPlayer(p)
        EndIf
    ElseIf auiMenuItemID == 532
        If ActiveTerminalSite != None
            ActiveTerminalSite.SnapConsoleToGroundDirect()
        EndIf
    ElseIf auiMenuItemID == 533
        If ActiveTerminalSite != None
            PendingMoveConsoleSite = ActiveTerminalSite
            PendingMoveTicks = 0
            StartTimer(0.15, 3)
            Debug.Notification("3D Height Controls armed! Press TAB to exit the terminal and fine-tune.")
        EndIf
    ElseIf auiMenuItemID == 534
        If ActiveTerminalSite != None
            ActiveTerminalSite.RefreshSiteMapMarker(true)
        EndIf
    ElseIf auiMenuItemID == 535
        SetTokenDataSafe(tRef, "ChkMsgTok", FR_Tok_ChkWaiting)
    ElseIf auiMenuItemID == 541
        If ActiveTerminalSite != None
            ActiveTerminalSite.DismantleSiteDirect(p)
            ActiveTerminalSite = None
            SetTokenDataSafe(tRef, "ChkMsgTok", FR_Tok_ChkDismantled)
            PopulateAllTerminalTokens(tRef, p)
        EndIf

    ; --- Checkout Preparation (Modules / Roles / Factions / Beacons) ---
    ElseIf auiMenuItemID >= 601 && auiMenuItemID <= 606
        PrepareCheckout(tRef, p, 4, auiMenuItemID - 600)
    ElseIf auiMenuItemID >= 611 && auiMenuItemID <= 614
        PrepareCheckout(tRef, p, 2, auiMenuItemID - 610)
    ElseIf auiMenuItemID >= 621 && auiMenuItemID <= 624
        PrepareCheckout(tRef, p, 3, auiMenuItemID - 620)
    ElseIf auiMenuItemID >= 631 && auiMenuItemID <= 634
        PrepareCheckout(tRef, p, 5, auiMenuItemID - 630)

    ; --- Checkout Confirm ---
    ElseIf auiMenuItemID == 701
        ExecutePendingCheckout(tRef, p, false)
    ElseIf auiMenuItemID == 702
        ExecutePendingCheckout(tRef, p, true)

    ; --- Shared OS Settings ---
    ElseIf auiMenuItemID == 901
        bAutoMatchSiteTheme = !bAutoMatchSiteTheme
        If bAutoMatchSiteTheme
            Debug.Notification("Auto-Match Site Console Theme: ON. Reopen consoles to apply.")
        Else
            Debug.Notification("Auto-Match Site Console Theme: OFF (using your selected global theme).")
        EndIf
        PopulateAllTerminalTokens(tRef, p)
    ElseIf auiMenuItemID >= 911 && auiMenuItemID <= 915
        SlateThemeIndex = auiMenuItemID - 911
        SetTokenDataSafe(tRef, "ThemeTok", GetThemeToken(SlateThemeIndex))
        Debug.Notification("Theme updated! Reopen the slate or console to apply.")
    ElseIf auiMenuItemID == 920
        bUseClassicPopup = true
        Debug.Notification("Switched to Classic MessageBox Mode. Reopen anytime (switch back inside the slate menu).")
    EndIf
EndEvent
