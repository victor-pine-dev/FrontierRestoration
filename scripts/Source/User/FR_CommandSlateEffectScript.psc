ScriptName FR_CommandSlateEffectScript Extends ActiveMagicEffect
{Fired when activating FR_CommandSlate from Aid inventory. Re-adds the slate silently so it is reusable and opens the Command Slate menu.}

Group RequiredForms
    FR_ManagerQuestScript Property FR_ManagerQuest Auto Const
    Potion Property FR_CommandSlate Auto Const
EndGroup

Event OnEffectStart(ObjectReference akTarget, Actor akCaster, MagicEffect akBaseEffect, float afMagnitude, float afDuration)
    Actor player = Game.GetPlayer()
    If akTarget != player
        Return
    EndIf

    ; Keep the slate reusable in Aid inventory
    If FR_CommandSlate != None
        player.AddItem(FR_CommandSlate, 1, true)
    ElseIf FR_ManagerQuest != None && FR_ManagerQuest.FR_CommandSlate != None
        player.AddItem(FR_ManagerQuest.FR_CommandSlate, 1, true)
    EndIf

    If FR_ManagerQuest != None
        FR_ManagerQuest.RequestOpenCommandSlate(player)
    EndIf
EndEvent
