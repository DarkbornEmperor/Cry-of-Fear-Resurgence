AddCSLuaFile("shared.lua")
include("shared.lua")
/*-----------------------------------------------
    *** Copyright (c) 2012-2026 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
ENT.Model = "models/vj_cofr/cof/simon_wheelchair.mdl"
ENT.StartHealth = 100
ENT.HealthRegenParams = {
    Enabled = false,
    Amount = 2,
    Delay = VJ.SET(0.5,0.5),
}
ENT.HullType = HULL_HUMAN
ENT.VJ_NPC_Class = {"CLASS_PLAYER_ALLY"}
ENT.AlliedWithPlayerAllies = true
ENT.CanTurnWhileMoving = false
ENT.BloodColor = VJ.BLOOD_COLOR_RED
ENT.BloodParticle = "vj_cofr_blood_red"
ENT.BloodDecal = "VJ_COFR_Blood_Red"
ENT.HasMeleeAttack = false
ENT.AnimTbl_CallForHelp = false
ENT.Weapon_CanMoveFire = false
ENT.Weapon_Strafe = false
ENT.Weapon_FindCoverOnReload = false
ENT.Weapon_OcclusionDelayTime = VJ.SET(0,0.2)
ENT.AnimTbl_WeaponAttackGesture = false
ENT.DisableWeaponReloadAnimation = true
ENT.Weapon_IgnoreSpawnMenu = true
ENT.DamageResponse = "OnlySearch"
ENT.HasDeathAnimation = true
ENT.DeathAnimationDecreaseLengthAmount = -1
ENT.DeathCorpseEntityClass = "prop_vj_animatable"
ENT.AnimTbl_Death = ACT_DIESIMPLE
ENT.DropDeathLoot = false
ENT.HasSoundTrack = true
ENT.DisableFootStepSoundTimer = true
ENT.MainSoundPitch = 100
    -- ====== Controller Data ====== --
ENT.ControllerParams = {
    CameraMode = 1,
    ThirdP_Offset = Vector(30, 25, -60),
    FirstP_Bone = "Bip01 Head",
    FirstP_Offset = Vector(5, 0, 5)
}
    -- ====== Sound File Paths ====== --
ENT.SoundTbl_FootStep = {
    "vj_cofr/cof/sicksimon/wheelchair_move1.wav",
    "vj_cofr/cof/sicksimon/wheelchair_move2.wav",
    "vj_cofr/cof/sicksimon/wheelchair_move3.wav"
}
ENT.SoundTbl_Impact = {
    "vj_cofr/fx/flesh1.wav",
    "vj_cofr/fx/flesh2.wav",
    "vj_cofr/fx/flesh3.wav",
    "vj_cofr/fx/flesh5.wav",
    "vj_cofr/fx/flesh6.wav",
    "vj_cofr/fx/flesh7.wav"
}
-- Custom
ENT.Simon_NextLowHPSoundT = 0

local CurTime = CurTime
local math_random = math.random
local math_rand = math.Rand
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Simon_Init()
    self.SoundTbl_Breath =
        "vj_cofr/cof/simon/breathing.wav"

    self.SoundTbl_BeforeMeleeAttack = {
        "vj_cofr/cof/simon/Swing1.wav",
        "vj_cofr/cof/simon/Swing2.wav",
        "vj_cofr/cof/simon/Swing3.wav",
        "vj_cofr/cof/simon/Swing4.wav",
        "vj_cofr/cof/simon/Swing5.wav",
        "vj_cofr/cof/simon/Swing6.wav",
        "vj_cofr/cof/simon/Swing7.wav",
        "vj_cofr/cof/simon/Swing8.wav",
        "vj_cofr/cof/simon/Swing9.wav",
        "vj_cofr/cof/simon/Swing10.wav"
    }
    self.SoundTbl_Pain = {
        "vj_cofr/cof/simon/Pain1.wav",
        "vj_cofr/cof/simon/Pain2.wav",
        "vj_cofr/cof/simon/Pain3.wav",
        "vj_cofr/cof/simon/Pain4.wav",
        "vj_cofr/cof/simon/Pain5.wav",
        "vj_cofr/cof/simon/Pain6.wav",
        "vj_cofr/cof/simon/Pain7.wav",
        "vj_cofr/cof/simon/Pain8.wav",
        "vj_cofr/cof/simon/Pain9.wav",
        "vj_cofr/cof/simon/Pain10.wav",
        "vj_cofr/cof/simon/Pain11.wav",
        "vj_cofr/cof/simon/Pain12.wav",
        "vj_cofr/cof/simon/Pain13.wav",
        "vj_cofr/cof/simon/Pain14.wav",
        "vj_cofr/cof/simon/Pain15.wav",
        "vj_cofr/cof/simon/Pain16.wav"
    }
    self.SoundTbl_LowHealth = {
        "vj_cofr/cof/simon/lhealth1.wav",
        "vj_cofr/cof/simon/lhealth2.wav",
        "vj_cofr/cof/simon/lhealth3.wav",
        "vj_cofr/cof/simon/lhealth4.wav",
        "vj_cofr/cof/simon/lhealth5.wav"
    }
    self.SoundTbl_MedicReceiveHeal = {
        "vj_cofr/cof/simon/morphine1.wav",
        "vj_cofr/cof/simon/morphine2.wav",
        "vj_cofr/cof/simon/morphine3.wav",
        "vj_cofr/cof/simon/morphine4.wav",
        "vj_cofr/cof/simon/morphine5.wav",
        "vj_cofr/cof/simon/morphine6.wav",
        "vj_cofr/cof/simon/morphine7.wav",
        "vj_cofr/cof/simon/morphine8.wav"
    }
    self.SoundTbl_SuicidePanic = {
        "vj_cofr/cof/simon/suicide_panic1.wav",
        "vj_cofr/cof/simon/suicide_panic2.wav",
        "vj_cofr/cof/simon/suicide_panic3.wav"
    }
    self.SoundTbl_Death = {
        "vj_cofr/cof/simon/death1.wav",
        "vj_cofr/cof/simon/death2.wav",
        "vj_cofr/cof/simon/death3.wav",
        "vj_cofr/cof/simon/death4.wav",
        "vj_cofr/cof/simon/death5.wav",
        "vj_cofr/cof/simon/death6.wav",
        "vj_cofr/cof/simon/death7.wav"
    }
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Init()
    if GetConVar("VJ_COFR_Human_ReloadCover"):GetInt() == 1 then
        self.Weapon_FindCoverOnReload = true
    end
    if GetConVar("VJ_COFR_Human_Regen"):GetInt() == 1 then
        self.HealthRegenParams.Enabled = true
    end
    self:Give("weapon_vj_cofr_browning")
    self:Simon_Init()
    self:SetCollisionBounds(Vector(13, 13, 75), Vector(-13, -13, 0))
    self:SetSurroundingBounds(Vector(60, 60, 90), Vector(-60, -60, 0))
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnInput(key, activator, caller, data)
    if key == "step" then
        self:PlayFootstepSound()
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Controller_Initialize(ply, controlEnt)
    controlEnt.VJC_Player_DrawHUD = false
    function controlEnt:OnThink()
        self:GetNPC():SetArrivalSpeed(9999)
        self.VJC_NPC_CanTurn = self:GetCameraMode() == 2
        self.VJC_BullseyeTracking = (self:GetNPC():IsMoving() && self:GetCameraMode() == 1) or self:GetCameraMode() == 2
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:TranslateActivity(act)
    local npcState = self:GetNPCState()
    if act == ACT_IDLE && (npcState == NPC_STATE_ALERT or npcState == NPC_STATE_COMBAT) then
        return self:TranslateActivity(act == ACT_IDLE and ACT_IDLE_ANGRY)
    end
    return self.BaseClass.TranslateActivity(self, act)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnThinkActive()
    local curTime = CurTime()
    if self.HasSounds && !self.Dead then
        if math_random(1,2) == 1 && self:Health() <= (self:GetMaxHealth() / 4) && self.Simon_NextLowHPSoundT < curTime then
            self:PlaySoundSystem("Speech", self.SoundTbl_LowHealth)
            self.Simon_NextLowHPSoundT = curTime + math_random(10,20)
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:SetAnimationTranslations(wepHoldType)
    if wepHoldType == "pistol" then
        self.AnimationTranslations[ACT_IDLE] = ACT_IDLE
        self.AnimationTranslations[ACT_IDLE_ANGRY] = ACT_IDLE_ANGRY
        self.AnimationTranslations[ACT_WALK] = ACT_WALK
        self.AnimationTranslations[ACT_RUN] = ACT_WALK
        self.AnimationTranslations[ACT_WALK_CROUCH] = ACT_WALK
        self.AnimationTranslations[ACT_RUN_CROUCH] = ACT_WALK
        self.AnimationTranslations[ACT_WALK_AIM] = ACT_WALK
        self.AnimationTranslations[ACT_RUN_AIM] = ACT_WALK
        self.AnimationTranslations[ACT_RANGE_ATTACK1] = ACT_IDLE
        self.AnimationTranslations[ACT_RANGE_ATTACK1_LOW] = ACT_IDLE
        self.AnimationTranslations[ACT_RELOAD] = ACT_IDLE
        self.AnimationTranslations[ACT_RELOAD_LOW] = ACT_IDLE
        self.AnimationTranslations[ACT_COVER_LOW] = ACT_IDLE
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeath(dmginfo, hitgroup, status)
    if status == "Init" then
        VJ_COFR_DeathCode(self)
        VJ_COFR_StaticCorpseCheck(self)
    elseif status == "DeathAnim" then
        self:DeathWeaponDrop(dmginfo, hitgroup)
        local activeWep = self:GetActiveWeapon()
        if IsValid(activeWep) then activeWep:Remove() end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnCreateDeathCorpse(dmginfo, hitgroup, corpse)
    VJ_COFR_ApplyCorpse(self, corpse)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeathWeaponDrop(dmginfo, hitgroup, wepEnt)
    wepEnt:SetModelScale(1)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnFootstepSound(moveType, sdFile)
    if !self:OnGround() then return end
    local watLevel = self:WaterLevel()
    if watLevel > 0 && watLevel < 3 then
        VJ.EmitSound(self, "vj_cofr/fx/wade" .. math_random(1,4) .. ".wav", self.FootstepSoundLevel, self:GetSoundPitch(self.FootstepSoundPitch))
    end
end