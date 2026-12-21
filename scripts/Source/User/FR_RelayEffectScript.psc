ScriptName FR_RelayEffectScript Extends ActiveMagicEffect
{Fired when using FR_RestorationRelay from Aid inventory. Checks spacing and hostile clearance within 60m, then deploys a new FR_SiteConsole facing the player.}

Group RequiredForms
    FR_ManagerQuestScript Property FR_ManagerQuest Auto Const
    Activator Property FR_SiteConsole Auto Const
    Potion Property FR_RestorationRelay Auto Const
EndGroup

Group ScanKeywords
    Keyword Property ActorTypeNPC Auto Const
    Keyword Property ActorTypeHuman Auto Const
    Keyword Property ActorTypeCreature Auto Const
    Keyword Property ActorTypeRobot Auto Const
    Keyword Property ActorTypeTurret Auto Const
EndGroup

Group Tuning
    Float Property ClearCheckRadius = 60.0 Auto Const
    Float Property MinSiteSpacing = 40.0 Auto Const
EndGroup

Event OnEffectStart(ObjectReference akTarget, Actor akCaster, MagicEffect akBaseEffect, float afMagnitude, float afDuration)
    Actor player = Game.GetPlayer()
    If akTarget != player || FR_ManagerQuest == None || FR_SiteConsole == None
        Return
    EndIf

    ; 1. Prevent overlapping consoles within MinSiteSpacing meters
    FR_SiteConsoleScript existing = FR_ManagerQuest.FindNearestSite(player, MinSiteSpacing)
    If existing != None
        RefundRelay(player)
        Debug.Notification("Too close to an existing restored site (" + existing.GetSiteName() + ").")
        Return
    EndIf

    ; 2. Scan 60m radius for any living hostile NPCs, creatures, robots, or turrets
    Int liveHostiles = 0
    liveHostiles += CountLivingHostiles(player, ActorTypeNPC)
    liveHostiles += CountLivingHostiles(player, ActorTypeHuman)
    liveHostiles += CountLivingHostiles(player, ActorTypeCreature)
    liveHostiles += CountLivingHostiles(player, ActorTypeRobot)
    liveHostiles += CountLivingHostiles(player, ActorTypeTurret)

    If liveHostiles > 0
        RefundRelay(player)
        Debug.Notification("Area not clear! " + liveHostiles + " hostile(s) remain within " + (ClearCheckRadius as Int) + "m.")
        Return
    EndIf

    ; 3. Spawn console 1.2m ahead of the player, facing them
    ObjectReference consoleRef = player.PlaceAtMe(FR_SiteConsole, 1, true, false, false)
    If consoleRef == None
        RefundRelay(player)
        Debug.Notification("Failed to deploy Restoration Console.")
        Return
    EndIf

    Float yaw = player.GetAngleZ()
    Float offsetX = 1.2 * Math.Sin(yaw)
    Float offsetY = 1.2 * Math.Cos(yaw)

    consoleRef.MoveTo(player, offsetX, offsetY, 0.0, false)
    consoleRef.SetAngle(0.0, 0.0, yaw + 180.0)

    String siteTitle = "Frontier Site #" + FR_ManagerQuest.AllocateSiteNumber()

    FR_SiteConsoleScript siteScript = consoleRef as FR_SiteConsoleScript
    If siteScript != None
        siteScript.InitializeSite(siteTitle)
    EndIf

    Debug.Notification("Restoration Console deployed at " + siteTitle + ". Activate it to begin restoration!")
EndEvent

Int Function CountLivingHostiles(Actor akPlayer, Keyword akKeyword)
    If akKeyword == None
        Return 0
    EndIf

    ObjectReference[] refs = akPlayer.FindAllReferencesWithKeyword(akKeyword, ClearCheckRadius)
    If refs == None
        Return 0
    EndIf

    Int count = 0
    Int i = 0
    While i < refs.Length
        Actor act = refs[i] as Actor
        If act != None && act != akPlayer && !act.IsDead() && act.IsHostileToActor(akPlayer)
            count += 1
        EndIf
        i += 1
    EndWhile

    Return count
EndFunction

Function RefundRelay(Actor akPlayer)
    If FR_RestorationRelay != None
        akPlayer.AddItem(FR_RestorationRelay, 1, true)
    EndIf
EndFunction
