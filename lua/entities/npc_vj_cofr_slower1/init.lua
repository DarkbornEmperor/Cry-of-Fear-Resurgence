AddCSLuaFile("shared.lua")
include("shared.lua")
/*-----------------------------------------------
    *** Copyright (c) 2012-2026 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
ENT.Model = "models/vj_cofr/cof/slower1.mdl"
ENT.HullType = HULL_HUMAN
ENT.VJ_NPC_Class = {"CLASS_CRY_OF_FEAR"}
ENT.CanTurnWhileMoving = false
ENT.BloodColor = VJ.BLOOD_COLOR_RED
ENT.BloodParticle = "vj_cofr_blood_red"
ENT.BloodDecal = "VJ_COFR_Blood_Red"
ENT.HasMeleeAttack = true
ENT.TimeUntilMeleeAttackDamage = false
ENT.MeleeAttackDamageType = DMG_CLUB
ENT.DamageResponse = "OnlySearch"
ENT.CanFlinch = true
ENT.AnimTbl_Flinch = ACT_SMALL_FLINCH
ENT.FlinchHitGroupMap = {
    {HitGroup = HITGROUP_LEFTARM, Animation = ACT_FLINCH_LEFTARM},
    {HitGroup = HITGROUP_RIGHTARM, Animation = ACT_FLINCH_RIGHTARM},
    {HitGroup = HITGROUP_LEFTLEG, Animation = ACT_FLINCH_LEFTLEG},
    {HitGroup = HITGROUP_RIGHTLEG, Animation = ACT_FLINCH_RIGHTLEG}
}
ENT.GibOnDeathFilter = false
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

ENT.SoundTbl_MeleeAttackDef = {
    "vj_cofr/cof/slower/hammer_strike1.wav",
    "vj_cofr/cof/slower/hammer_strike2.wav",
    "vj_cofr/cof/slower/hammer_strike3.wav"
}
ENT.SoundTbl_MeleeAttackWall = {
    "vj_cofr/cof/slower/hammer_strike_wall1.wav",
    "vj_cofr/cof/slower/hammer_strike_wall2.wav",
    "vj_cofr/cof/slower/hammer_strike_wall3.wav"
}
ENT.SoundTbl_MeleeAttackMiss = {
    "vj_cofr/cof/slower/hammer_miss1.wav",
    "vj_cofr/cof/slower/hammer_miss2.wav"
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
ENT.Slower_Skin = 0
ENT.Slower_Type = 0
    -- 0 = Slower 1
    -- 1 = Crawler/Krypandenej aka Slower 2
    -- 2 = Croucher
    -- 3 = Slower 3
    -- 4 = Slower No
    -- 5 = Slower Ten
    -- 6 = Slower Ten-2
    -- 7 = Upper
    -- 8 = Custom Slower 1
    -- 9 = Custom Slower Ten
    -- 10 = Misc Custom

local math_random = math.random
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:PreInit()
    if GetConVar("VJ_COFR_Difficulty"):GetInt() == 1 then // Easy
        self.StartHealth = 20
        self.MeleeAttackDamage = 5
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 2 then // Medium
        self.StartHealth = 40
        self.MeleeAttackDamage = 7
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 3 then // Difficult
        self.StartHealth = 70
        self.MeleeAttackDamage = 10
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 4 then // Nightmare
        self.StartHealth = 110
        self.MeleeAttackDamage = 20
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Slower_Init()
    local slowerBody = math_random(1,3)
    if slowerBody == 1 then
        self.Slower_Skin = 0
        self:SetBodygroup(0,0)
    elseif slowerBody == 2 then
        self.Slower_Skin = 1
        self:SetBodygroup(0,1)
    elseif slowerBody == 3 then
        self.Slower_Skin = 2
        self:SetBodygroup(0,2)
    end
    self.SoundTbl_Alert = {
        "vj_cofr/cof/slower/slower_alert10.wav",
        "vj_cofr/cof/slower/slower_alert20.wav",
        "vj_cofr/cof/slower/slower_alert30.wav"
    }
    self.SoundTbl_BeforeMeleeAttack = {
        "vj_cofr/cof/slower/slower_attack1.wav",
        "vj_cofr/cof/slower/slower_attack2.wav"
    }
    self.SoundTbl_Pain = {
        "vj_cofr/cof/slower/slower_pain1.wav",
        "vj_cofr/cof/slower/slower_pain2.wav"
    }
    self.SoundTbl_Death = {
        "vj_cofr/cof/slower/slower_pain1.wav",
        "vj_cofr/cof/slower/slower_pain2.wav"
    }
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Init()
    local myMDL = self:GetModel()
    if myMDL == "models/vj_cofr/cof/slower1.mdl" or myMDL == "models/vj_cofr/cof/slower1_beta.mdl" or myMDL == "models/vj_cofr/cofcc/slower1_pedo_hc.mdl" then // Already the default
        self.Slower_Type = 0
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3", "vjseq_attack4", "vjseq_attack5"}
    elseif myMDL == "models/vj_cofr/cof/crawler.mdl" or myMDL == "models/vj_cofr/cof/krypandenej.mdl" or myMDL == "models/vj_cofr/cofce/crawler.mdl" or myMDL == "models/vj_cofr/cofce/crawler2.mdl" or myMDL == "models/vj_cofr/cofce/krypandenej.mdl" or myMDL == "models/vj_cofr/cofce/hh/krypandenej.mdl" then
        self.Slower_Type = 1
        self.AnimTbl_MeleeAttack = "vjseq_attack"
    elseif myMDL == "models/vj_cofr/cof/croucher.mdl" or myMDL == "models/vj_cofr/cofce/croucher.mdl" then
        self.Slower_Type = 2
        self.AnimTbl_MeleeAttack = "vjseq_attack1"
    elseif myMDL == "models/vj_cofr/cof/slower3.mdl" or myMDL == "models/vj_cofr/cof/slower3_beta.mdl" or myMDL == "models/vj_cofr/cofcc/slower3_ooi.mdl" or myMDL == "models/vj_cofr/cofce/slower3.mdl" or myMDL == "models/vj_cofr/cofce/blacker.mdl" or myMDL == "models/vj_cofr/cofce/hh/slower3.mdl" then
        self.Slower_Type = 3
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3", "vjseq_attack5"}
    elseif myMDL == "models/vj_cofr/cof/slowerno.mdl" or myMDL == "models/vj_cofr/cofcc/slowerno_th.mdl" or myMDL == "models/vj_cofr/cofce/slowerno.mdl" then
        self.Slower_Type = 4
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3", "vjseq_attack5"}
    elseif myMDL == "models/vj_cofr/cof/slowerten.mdl" then
        self.Slower_Type = 5
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3"}
    elseif myMDL == "models/vj_cofr/cof/slowerten2.mdl" or myMDL == "models/vj_cofr/cofce/slowerten2.mdl" then
        self.Slower_Type = 6
        self.AnimTbl_MeleeAttack = "vjseq_attack"
    elseif myMDL == "models/vj_cofr/cof/upper.mdl" then
        self.Slower_Type = 7
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack3", "vjseq_attack4", "vjseq_attack5"}
    elseif myMDL == "models/vj_cofr/cofcc/slower1_cutter_hc.mdl" or myMDL == "models/vj_cofr/cofcc/slower1_tsos.mdl" or myMDL == "models/vj_cofr/cofcc/slower1_memo.mdl" or myMDL == "models/vj_cofr/cofce/slower1.mdl" then
        self.Slower_Type = 8
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3", "vjseq_attack4", "vjseq_attack5"}
    elseif myMDL == "models/vj_cofr/cofce/slowerten.mdl" then
        self.Slower_Type = 9
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2", "vjseq_attack3"}
    elseif myMDL == "models/vj_cofr/cofcc/sicksophie.mdl" then
        self.Slower_Type = 10
        self.AnimTbl_MeleeAttack = "vjseq_attack"
    elseif myMDL == "models/vj_cofr/cofcc/skeleton.mdl" then
        self.Slower_Type = 10
        self.AnimTbl_MeleeAttack = {"vjseq_attack1", "vjseq_attack2"}
    end
    self:Slower_Init()
    self:SetSurroundingBounds(Vector(60, 60, 90), Vector(-60, -60, 0))
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnInput(key, activator, caller, data)
    if key == "step" then
        self:PlayFootstepSound()
    elseif key == "melee" then
        self:ExecuteMeleeAttack()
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
        self:GetNPC():SetArrivalSpeed(9999)
        self.VJC_NPC_CanTurn = self:GetCameraMode() == 2
        self.VJC_BullseyeTracking = (self:GetNPC():IsMoving() && self:GetCameraMode() == 1) or self:GetCameraMode() == 2
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnAlert(ent)
    if self.Slower_Type == 3 then return end
    if math_random(1,3) == 1 then
        self:PlaySoundSystem("Alert", "vj_cofr/cof/slower/scream1.wav")
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnMeleeAttackExecute(status, ent, isProp)
    if status == "PreDamage" then
        if self.MeleeAttack_IsPropAttack && (ent.VJ_ID_Prop or VJ.IsProp(ent)) then
            self.SoundTbl_MeleeAttackExtra = self.SoundTbl_MeleeAttackWall
        else
            self.SoundTbl_MeleeAttackExtra = self.SoundTbl_MeleeAttackDef
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:MeleeAttackTraceDirection()
    return self:GetForward()
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnFlinch(dmginfo, hitgroup, status)
    if status == "Init" then
        if dmginfo:GetDamage() > 30 && VJ.AnimExists(self, ACT_BIG_FLINCH) then
            self.FlinchChance = 6
            self.AnimTbl_Flinch = ACT_BIG_FLINCH
        else
            self.FlinchChance = 14
            self.AnimTbl_Flinch = ACT_SMALL_FLINCH
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeath(dmginfo, hitgroup, status)
    if status == "Init" then
        VJ_COFR_DeathCode(self)
        VJ_COFR_StaticCorpseCheck(self)
    elseif status == "DeathAnim" then
        if (self.Slower_Type == 0 or self.Slower_Type == 2 or self.Slower_Type == 3 or self.Slower_Type == 4 or self.Slower_Type == 5 or self.Slower_Type == 7 or self.Slower_Type == 8 or self.Slower_Type == 9 or self.Slower_Type == 10) then
            if hitgroup == HITGROUP_HEAD then
                self.AnimTbl_Death = ACT_DIE_HEADSHOT
            else
                self.AnimTbl_Death = {ACT_DIEBACKWARD, ACT_DIEFORWARD, ACT_DIESIMPLE, ACT_DIE_GUTSHOT}
            end
        end
        if math_random(1,3) == 1 && hitgroup == HITGROUP_HEAD && VJ.AnimExists(self, ACT_DIEVIOLENT) then
            self.AnimTbl_Death = ACT_DIEVIOLENT
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
local colorRed = VJ.Color2Byte(Color(130, 19, 10))
--
function ENT:HandleGibOnDeath(dmginfo, hitgroup)
    if GetConVar("VJ_COFR_Slower_HeadGib"):GetInt() == 0 or self.Slower_Type == 1 or self.Slower_Type == 2 or (self.Slower_Type == 3 && self:GetModel() != "models/vj_cofr/cof/slower3_beta.mdl") or self.Slower_Type == 4 or self.Slower_Type == 6 or self.Slower_Type == 7 or self.Slower_Type == 8 or self.Slower_Type == 9 or self.Slower_Type == 10 then return end
    if hitgroup == HITGROUP_HEAD && dmginfo:GetDamageForce():Length() > 800 then
        self.HasDeathSounds = false
        self:RemoveAllDecals()
        if self.Slower_Skin == 0 then self:SetBodygroup(0,3)
        elseif self.Slower_Skin == 1 then self:SetBodygroup(0,4)
        elseif self.Slower_Skin == 2 then self:SetBodygroup(0,5) end

        if self.HasGibOnDeathEffects then
            local effectData = EffectData()
            effectData:SetOrigin(self:GetAttachment(self:LookupAttachment("head")).Pos)
            effectData:SetColor(colorRed)
            effectData:SetScale(25)
            util.Effect("VJ_Blood1", effectData)
            effectData:SetScale(5)
            effectData:SetFlags(3)
            effectData:SetColor(0)
            util.Effect("bloodspray", effectData)
            util.Effect("bloodspray", effectData)
        end
        local att = self:GetAttachment(self:LookupAttachment("head"))
        ParticleEffect("vj_cofr_blood_red_large", att.Pos, att.Ang)
        VJ.EmitSound(self, "vj_cofr/cof/baby/b_attack" .. math_random(1,2) .. ".wav", 75, 100)
    end
    return true, {AllowAnim = true, AllowCorpse = true, AllowSound = false}
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnCreateDeathCorpse(dmginfo, hitgroup, corpse)
    VJ_COFR_ApplyCorpse(self, corpse)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnFootstepSound(moveType, sdFile)
    if !self:OnGround() then return end
    local watLevel = self:WaterLevel()
    if watLevel > 0 && watLevel < 3 then
        VJ.EmitSound(self, "vj_cofr/fx/wade" .. math_random(1,4) .. ".wav", self.FootstepSoundLevel, self:GetSoundPitch(self.FootstepSoundPitch))
    end
end