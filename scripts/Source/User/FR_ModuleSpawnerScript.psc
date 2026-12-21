ScriptName FR_ModuleSpawnerScript Extends Quest
{Spawns and despawns pre-furnished multi-piece Module Bundles relative to the player's position and facing using Starfield meter offsets.}

Group BundleFurniture
    Form Property FR_Mod_IndustrialBench Auto Const
    Form Property FR_Mod_WeaponBench Auto Const
    Form Property FR_Mod_SpacesuitBench Auto Const
    Form Property FR_Mod_ResearchLab Auto Const
    Form Property FR_Mod_PharmaLab Auto Const
    Form Property FR_Mod_TradeKiosk Auto Const
    Form Property FR_Mod_YieldLocker Auto Const
    Form Property FR_Mod_SupplyCrate Auto Const
    Form Property FR_Mod_MedCrate Auto Const
    Form Property FR_Mod_Bed Auto Const
    Form Property FR_Mod_Table Auto Const
    Form Property FR_Mod_Chair Auto Const
    Form Property FR_Mod_Footlocker Auto Const
    Form Property FR_Mod_WorkLight Auto Const
EndGroup

Group FarmingFurniture
    Form Property FR_Mod_HydroTower Auto Const
    Form Property FR_Mod_HydroPlanter Auto Const
    Form Property FR_Mod_CookingStation Auto Const
    Form Property FR_Mod_FoodCooler Auto Const
    Form Property FR_Mod_HydroBin Auto Const
    Form Property FR_Mod_GreenhouseDome Auto Const
    Form Property FR_Mod_GreenhousePod Auto Const
    Form Property FR_Mod_CropPlanter Auto Const
    Form Property FR_Mod_WaterTank Auto Const
    Form Property FR_Mod_IrrigationDrone Auto Const
EndGroup

Group GrowthAndBeaconProps
    Form Property FR_Mod_Barricade Auto Const
    ActorBase Property FR_Mod_AlliedTurret Auto Const
EndGroup

; ============================================================================
; Relative Metric Placement Helper
; Starfield Papyrus units are meters. Yaw 0 = +Y (North), Yaw 90 = +X (East).
; ============================================================================

ObjectReference Function SpawnRelative(ObjectReference akAnchor, Form akForm, Float afRight, Float afForward, Float afZ, Float afYawDelta, FR_ManagerQuestScript akMgr)
    If akAnchor == None || akForm == None
        Return None
    EndIf

    ObjectReference spawned = akAnchor.PlaceAtMe(akForm, 1, true, false, false)
    If spawned == None
        Return None
    EndIf

    Float yaw = akAnchor.GetAngleZ()
    Float fwdX = Math.Sin(yaw)
    Float fwdY = Math.Cos(yaw)
    Float rightX = Math.Cos(yaw)
    Float rightY = -Math.Sin(yaw)

    Float offsetX = (afRight * rightX) + (afForward * fwdX)
    Float offsetY = (afRight * rightY) + (afForward * fwdY)

    spawned.MoveTo(akAnchor, offsetX, offsetY, afZ, false)
    spawned.SetAngle(0.0, 0.0, yaw + afYawDelta)

    If akMgr != None && akMgr.FR_Alias_Modules != None
        akMgr.FR_Alias_Modules.AddRef(spawned)
    EndIf

    Return spawned
EndFunction

Function AppendIfValid(ObjectReference[] akList, ObjectReference akRef)
    If akList != None && akRef != None
        akList.Add(akRef)
    EndIf
EndFunction

; ============================================================================
; Bundle Spawners (1=Workshop, 2=Trade Hub, 3=Crew Quarters, 4=Research/Med,
;                  5=Hydroponics Bay Indoor, 6=Outdoor Farm Plots & Greenhouse)
; ============================================================================

ObjectReference[] Function SpawnBundle(Int aiBundleType, ObjectReference akAnchor, FR_ManagerQuestScript akMgr)
    ObjectReference[] refs = new ObjectReference[0]
    If akAnchor == None
        Return refs
    EndIf

    If aiBundleType == 1
        ; Workshop Bay
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_IndustrialBench, -1.6, 2.5, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WeaponBench,      0.0, 2.7, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SpacesuitBench,   1.6, 2.5, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate,      2.7, 2.0, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,        0.0, 2.1, 0.0, 0.0, akMgr))

    ElseIf aiBundleType == 2
        ; Trade & Yield Hub
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_TradeKiosk,  -0.9, 2.6, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_YieldLocker,  0.9, 2.6, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate,  2.1, 2.1, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,    0.0, 2.0, 0.0, 0.0, akMgr))

    ElseIf aiBundleType == 3
        ; Crew Quarters
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Bed,        -1.8, 2.8, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Bed,         1.8, 2.8, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Table,       0.0, 2.4, 0.0, 0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,      -0.8, 2.0, 0.0, 45.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,       0.8, 2.0, 0.0, -45.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Footlocker, -1.8, 1.7, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,   0.0, 1.8, 0.0, 0.0, akMgr))

    ElseIf aiBundleType == 4
        ; Research & Med Bay
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_ResearchLab, -1.0, 2.6, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_PharmaLab,    1.0, 2.6, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_MedCrate,     2.2, 2.1, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,    0.0, 2.0, 0.0, 0.0, akMgr))

    ElseIf aiBundleType == 5
        ; Hydroponics Bay (Indoor)
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroTower,     -1.6, 2.7, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroTower,      1.6, 2.7, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroPlanter,    0.0, 2.8, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CookingStation, -2.7, 2.0, 0.0, 135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_FoodCooler,      2.6, 2.0, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroBin,        0.0, 1.9, 0.0, 0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,       0.0, 2.2, 0.0, 0.0, akMgr))

    ElseIf aiBundleType == 6
        ; Outdoor Farm Plots & Greenhouse
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_GreenhouseDome,  -2.2, 4.0, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_GreenhousePod,    2.2, 4.0, 0.0, 180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CropPlanter,      0.0, 2.8, 0.0, 0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CropPlanter,      0.0, 4.6, 0.0, 0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WaterTank,        3.5, 2.5, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_IrrigationDrone, -3.2, 2.5, 0.0, 135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_FoodCooler,      -1.6, 2.0, 0.0, 180.0, akMgr))
    EndIf

    Return refs
EndFunction

Function DespawnBundle(ObjectReference[] akRefs, FR_ManagerQuestScript akMgr)
    If akRefs == None
        Return
    EndIf

    Int i = 0
    While i < akRefs.Length
        ObjectReference refObj = akRefs[i]
        If refObj != None
            If akMgr != None
                If akMgr.FR_Alias_Modules != None
                    akMgr.FR_Alias_Modules.RemoveRef(refObj)
                EndIf
                If (refObj as Actor) != None && akMgr.FR_Alias_Staff != None
                    akMgr.FR_Alias_Staff.RemoveRef(refObj)
                EndIf
            EndIf
            refObj.DisableNoWait(false)
            refObj.Delete()
        EndIf
        i += 1
    EndWhile

    akRefs.Clear()
EndFunction

; ============================================================================
; v1.5 Autonomous Growth & Construction Beacon Spawners
; ============================================================================

Actor Function SpawnAlliedTurretRelative(ObjectReference akAnchor, Float afRight, Float afForward, Float afZ, Float afYawDelta, FR_ManagerQuestScript akMgr)
    If akAnchor == None || FR_Mod_AlliedTurret == None
        Return None
    EndIf

    Actor turret = SpawnRelative(akAnchor, FR_Mod_AlliedTurret, afRight, afForward, afZ, afYawDelta, akMgr) as Actor
    If turret != None
        turret.StopCombat()
        turret.RemoveFromAllFactions()
        If akMgr != None
            If akMgr.FR_AllyFaction != None
                turret.AddToFaction(akMgr.FR_AllyFaction)
            EndIf
            If akMgr.FR_Alias_Staff != None
                akMgr.FR_Alias_Staff.AddRef(turret)
            EndIf
        EndIf
        turret.EvaluatePackage()
    EndIf

    Return turret
EndFunction

ObjectReference[] Function SpawnConstructionScaffold(ObjectReference akAnchor, FR_ManagerQuestScript akMgr)
    ObjectReference[] refs = new ObjectReference[0]
    If akAnchor == None
        Return refs
    EndIf

    AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,   0.0, 2.2, 0.0,    0.0, akMgr))
    AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate, -0.9, 2.3, 0.0,  150.0, akMgr))
    AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate,  0.9, 2.3, 0.0, -150.0, akMgr))

    Return refs
EndFunction

ObjectReference[] Function SpawnBeaconProject(Int aiProjectType, ObjectReference akAnchor, FR_ManagerQuestScript akMgr)
    ObjectReference[] refs = new ObjectReference[0]
    If akAnchor == None
        Return refs
    EndIf

    If aiProjectType == 1
        ; Defense Turret Post
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Barricade, -1.0, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Barricade,  1.0, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnAlliedTurretRelative(akAnchor,        0.0, 2.9, 0.0,    0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate, 1.8, 2.0, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,  -1.7, 2.0, 0.0,  135.0, akMgr))

    ElseIf aiProjectType == 2
        ; Greenhouse & Crop Plot
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroTower,  -1.3, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroPlanter, 0.0, 2.7, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CropPlanter,  1.4, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WaterTank,    2.4, 2.0, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_FoodCooler,  -2.2, 2.0, 0.0,  135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,    0.0, 1.9, 0.0,    0.0, akMgr))

    ElseIf aiProjectType == 3
        ; Settler Lounge & Diner
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Table,           0.0, 2.4, 0.0,    0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,          -0.9, 2.4, 0.0,   90.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,           0.9, 2.4, 0.0,  -90.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,           0.0, 1.6, 0.0,    0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,           0.0, 3.2, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CookingStation, -2.0, 2.2, 0.0,  135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_FoodCooler,      2.0, 2.2, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,       0.0, 2.4, 0.0,    0.0, akMgr))

    ElseIf aiProjectType == 4
        ; Field Workshop & Depot
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_IndustrialBench, -1.2, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WeaponBench,      1.2, 2.6, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate,     -2.2, 2.0, 0.0,  135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_MedCrate,         2.2, 2.0, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,        0.0, 2.0, 0.0,    0.0, akMgr))
    EndIf

    Return refs
EndFunction

ObjectReference[] Function SpawnGrowthTierProps(Int aiGrowthLevel, ObjectReference akAnchor, Bool abIncludeTradeKiosk, FR_ManagerQuestScript akMgr)
    ObjectReference[] refs = new ObjectReference[0]
    If akAnchor == None
        Return refs
    EndIf

    If aiGrowthLevel == 1
        ; Expanded Camp (compact props tightly near console)
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_WorkLight,   -1.3,  0.8, 0.0,   0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_SupplyCrate, -1.6, -0.5, 0.0, 135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Table,        0.0, -1.8, 0.0,   0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,       -0.9, -1.8, 0.0,  90.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Chair,        0.9, -1.8, 0.0, -90.0, akMgr))

    ElseIf aiGrowthLevel == 2
        ; Fortified Outpost
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_Barricade,  -2.3, 1.8, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnAlliedTurretRelative(akAnchor,        -2.3, 2.5, 0.0,    0.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_MedCrate,    2.2, 0.8, 0.0, -135.0, akMgr))

    ElseIf aiGrowthLevel == 3
        ; Thriving Settlement
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_FoodCooler,   2.3, -0.9, 0.0, -135.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_HydroPlanter, 1.9,  1.9, 0.0,  180.0, akMgr))
        AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_CropPlanter, -1.8, -1.8, 0.0,    0.0, akMgr))
        If abIncludeTradeKiosk
            AppendIfValid(refs, SpawnRelative(akAnchor, FR_Mod_TradeKiosk, 2.7, 0.4, 0.0, -90.0, akMgr))
        EndIf
    EndIf

    Return refs
EndFunction
