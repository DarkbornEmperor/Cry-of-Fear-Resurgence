AddCSLuaFile("shared.lua")
include("shared.lua")
/*-----------------------------------------------
    *** Copyright (c) 2012-2027 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
ENT.Model = "models/vj_cofr/cof/sewmo.mdl"
ENT.StartHealth = 140
ENT.HullType = HULL_HUMAN
ENT.VJ_NPC_Class = {"CLASS_CRY_OF_FEAR"}
ENT.CanTurnWhileMoving = false
ENT.BloodColor = VJ.BLOOD_COLOR_RED
ENT.BloodParticle = "vj_cofr_blood_red"
ENT.BloodDecal = "VJ_CoFR_Blood_Red"
ENT.HasMeleeAttack = true
ENT.TimeUntilMeleeAttackDamage = false
ENT.DamageResponse = "OnlySearch"
ENT.CanFlinch = true
ENT.AnimTbl_Flinch = ACT_SMALL_FLINCH
ENT.FlinchHitGroupMap = {
    {HitGroup = HITGROUP_LEFTARM, Animation = ACT_FLINCH_LEFTARM},
    {HitGroup = HITGROUP_RIGHTARM, Animation = ACT_FLINCH_RIGHTARM},
    {HitGroup = HITGROUP_LEFTLEG, Animation = ACT_FLINCH_LEFTLEG},
    {HitGroup = HITGROUP_RIGHTLEG, Animation = ACT_FLINCH_RIGHTLEG}
}
ENT.HasDeathAnimation = true
ENT.DeathAnimationDecreaseLengthAmount = -1
ENT.DeathCorpseEntityClass = "prop_vj_animatable"
ENT.HasExtraMeleeAttackSounds = true
ENT.DisableFootStepSoundTimer = true
ENT.MainSoundPitch = 100

ENT.ControllerParams = {
    CameraMode = 1,
    ThirdP_Offset = Vector(30, 25, -50),
    FirstP_Bone = "Bip01 Head",
    FirstP_Offset = Vector(0, 0, 5),
}

ENT.SoundTbl_FootStep =
    "vj_cofr/fx/npc_step1.wav"

ENT.SoundTbl_Impact = {
    "vj_cofr/fx/flesh1.wav",
    "vj_cofr/fx/flesh2.wav",
    "vj_cofr/fx/flesh3.wav",
    "vj_cofr/fx/flesh5.wav",
    "vj_cofr/fx/flesh6.wav",
    "vj_cofr/fx/flesh7.wav"
}
-- Custom
//ENT.Sewmo_Sleep = false
ENT.Sewmo_BarbBroken = false
ENT.Sewmo_Skin = 0

local sdAttTongue = {
    "vj_cofr/cof/sewmo/tunga_strike1.wav",
    "vj_cofr/cof/sewmo/tunga_strike2.wav"
}
local sdAttFist =  {
    "vj_cofr/cof/sewmo/claw_strike1.wav",
    "vj_cofr/cof/sewmo/claw_strike2.wav",
    "vj_cofr/cof/sewmo/claw_strike3.wav"
}
local sdAttFistMiss = {
    "vj_cofr/cof/sewmo/claw_miss1.wav",
    "vj_cofr/cof/sewmo/claw_miss2.wav",
    "vj_cofr/cof/sewmo/claw_miss3.wav"
}
local math_abs = math.abs
local math_random = math.random
local math_rand = math.Rand
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:PreInit()
    if GetConVar("VJ_CoFR_Difficulty"):GetInt() == 1 then // Easy
        self.StartHealth = 40
        self.MeleeAttackDamage_Tongue = 4
        self.MeleeAttackDamage_Fists = 5
    elseif GetConVar("VJ_CoFR_Difficulty"):GetInt() == 2 then // Medium
        self.StartHealth = 60
        self.MeleeAttackDamage_Tongue = 6
        self.MeleeAttackDamage_Fists = 8
    elseif GetConVar("VJ_CoFR_Difficulty"):GetInt() == 3 then // Difficult
        self.StartHealth = 90
        self.MeleeAttackDamage_Tongue = 9
        self.MeleeAttackDamage_Fists = 12
    elseif GetConVar("VJ_CoFR_Difficulty"):GetInt() == 4 then // Nightmare
        self.StartHealth = 140
        self.MeleeAttackDamage_Tongue = 16
        self.MeleeAttackDamage_Fists = 23
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Sewmo_Init()
    self.SoundTbl_Alert = {
        "vj_cofr/cof/sewmo/sewmo_alert10.wav",
        "vj_cofr/cof/sewmo/sewmo_alert20.wav",
        "vj_cofr/cof/sewmo/sewmo_alert30.wav"
    }
    self.SoundTbl_BeforeMeleeAttack = {
        "vj_cofr/cof/sewmo/sewmo_attack1.wav",
        "vj_cofr/cof/sewmo/sewmo_attack2.wav"
    }
    self.SoundTbl_Pain = {
        "vj_cofr/cof/sewmo/sewmo_pain1.wav",
        "vj_cofr/cof/sewmo/sewmo_pain2.wav"
    }
    self.SoundTbl_Death = {
        "vj_cofr/cof/sewmo/sewmo_pain1.wav",
        "vj_cofr/cof/sewmo/sewmo_pain2.wav"
    }
    /*if self.Sewmo_Sleep then
        self.MovementType = VJ_MOVETYPE_STATIONARY
        self.CanTurnWhileStationary = false
        self.HasMeleeAttack = false
        self.CallForHelp = false
        self:AddFlags(FL_NOTARGET)
    end*/
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Init()
    self:Sewmo_Init()
    self:SetCollisionBounds(Vector(13, 13, 74), Vector(-13, -13, 0))
    self:SetSurroundingBounds(Vector(60, 60, 90), Vector(-60, -60, 0))
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnInput(key, activator, caller, data)
    if key == "step" then
        self:PlayFootstepSound()
    elseif key == "melee" then
        self:ExecuteMeleeAttack()
    elseif key == "barbedwire_break" then
        VJ.EmitSound(self, "vj_cofr/cof/sewmo/break_free.wav", 75, 100)
        self:RemoveAllDecals()
        if self.Sewmo_Skin == 0 then self:SetBodygroup(0,1)
        elseif self.Sewmo_Skin == 1 then self:SetBodygroup(0,3) end
    elseif key == "death" then
        VJ.EmitSound(self, "vj_cofr/fx/bodydrop" .. math_random(3,4) .. ".wav", 75, 100)
        local watLevel = self:WaterLevel()
        if watLevel > 0 && watLevel < 3 then
            ParticleEffect("water_splash_01", self:GetPos(), Angle())
            VJ.EmitSound(self, "vj_cofr/fx/water_splash.wav", 75, 100)
            /*local effectdata = EffectData()
            effectdata:SetOrigin(self:GetPos())
            effectdata:SetScale(10)
            util.Effect("watersplash", effectdata)*/
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Controller_Initialize(ply, controlEnt)
    controlEnt.VJC_Player_DrawHUD = false
    function controlEnt:OnThink()
        local myNPC = self:GetNPC()
        local myCamMode = self:GetCameraMode()
        myNPC:SetArrivalSpeed(9999)
        self.VJC_NPC_CanTurn = myCamMode == 2
        self.VJC_BullseyeTracking = (myNPC:IsMoving() && myCamMode == 1) or myCamMode == 2
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
/*function ENT:OnThinkActive()
    local eneData = self.EnemyData
    local ene = eneData.Target
    if !IsValid(ene) or !eneData.Visible or self.Dead then return end
    if self.Sewmo_Sleep && eneData.Distance < 100 && !self.VJ_Controlled or (self.VJ_Controlled && self.VJ_Controller:GetPlayer():KeyDown(IN_JUMP)) then
        self.Sewmo_Sleep = false
        self:PlayAnim(ACT_SIGNAL2, true, false, false)
        self:DoChangeMovementType(VJ_MOVETYPE_GROUND)
        self.HasMeleeAttack = true
        self.CallForHelp = true
        self:RemoveFlags(FL_NOTARGET)
    end
end*/
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnMeleeAttack(status, enemy)
    if status == "Init" then
        local collisionMax = self:GetCollisionBounds()
        local myBG = self:GetBodygroup(0)
        if myBG == 0 then
            self.AnimTbl_MeleeAttack = "vjseq_attack1"
            self.MeleeAttackDamage = self.MeleeAttackDamage_Tongue
            self.MeleeAttackDistance = 50
            self.MeleeAttackDamageDistance = 75
            self.SoundTbl_MeleeAttackExtra = sdTongueAtt
            self.SoundTbl_MeleeAttackMiss =
                "vj_cofr/cof/sewmo/tunga_miss.wav"

        elseif myBG == 1 or myBG == 3 then
            self.AnimTbl_MeleeAttack = "vjseq_attack2"
            self.MeleeAttackDamage = self.MeleeAttackDamage_Fists
            self.MeleeAttackDistance = math_abs(collisionMax.x) + 30
            self.MeleeAttackDamageDistance = math_abs(collisionMax.x) + 60
            self.SoundTbl_MeleeAttackExtra = sdAttFist
            self.SoundTbl_MeleeAttackMiss = sdAttFistMiss
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:MeleeAttackTraceDirection()
    return self:GetForward()
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDamaged(dmginfo, hitgroup, status)
    if self.Sewmo_BarbBroken or self.Dead then return end
    local myHP = self:Health()
    local myBG = self:GetBodygroup(0)
    if status == "PreDamage" && myHP > 0 && (myBG == 0 or myBG == 2) then
        if !self.Sewmo_BarbBroken && myHP <= (self:GetMaxHealth() / 2) && math_random(1,5) == 1 then
            self.Sewmo_BarbBroken = true
            self:PlayAnim(ACT_SIGNAL1, true, false, false)
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDamaged(dmginfo, hitgroup, status)
    if status == "PreDamage" then
        local hvyDmg = dmginfo:GetDamage() > 30
        self.FlinchChance = (hvyDmg && 6) or 14
        self.AnimTbl_Flinch = (hvyDmg && ACT_BIG_FLINCH) or ACT_SMALL_FLINCH
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnFlinch(dmginfo, hitgroup, status)
    if status == "Init" then
        -- Make sure the barbed wire breaking animation doesn't get interrupted from flinching
        return self:GetSequenceActivity(self:GetIdealSequence()) == ACT_SIGNAL1
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeath(dmginfo, hitgroup, status)
    if status == "Init" then
        VJ_CoFR_DeathCode(self)
        VJ_CoFR_StaticCorpseCheck(self)
    elseif status == "DeathAnim" then
        if hitgroup == HITGROUP_HEAD then
            self.AnimTbl_Death = ACT_DIE_HEADSHOT
        else
            self.AnimTbl_Death = {ACT_DIEBACKWARD, ACT_DIEFORWARD, ACT_DIESIMPLE, ACT_DIE_GUTSHOT}
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnCreateDeathCorpse(dmginfo, hitgroup, corpse)
    VJ_CoFR_ApplyCorpse(self, corpse)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnFootstepSound(moveType, sdFile)
    if !self:OnGround() then return end
    local watLevel = self:WaterLevel()
    if watLevel > 0 && watLevel < 3 then
        VJ.EmitSound(self, "vj_cofr/fx/wade" .. math_random(1,4) .. ".wav", self.FootstepSoundLevel, self:GetSoundPitch(self.FootstepSoundPitch))
    end
end