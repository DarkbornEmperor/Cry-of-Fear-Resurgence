AddCSLuaFile("shared.lua")
include("shared.lua")
/*-----------------------------------------------
    *** Copyright (c) 2012-2026 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
ENT.Model = "models/vj_cofr/cof/taller.mdl"
ENT.HullType = HULL_LARGE
ENT.VJ_NPC_Class = {"CLASS_CRY_OF_FEAR"}
ENT.CanTurnWhileMoving = false
ENT.BloodColor = VJ.BLOOD_COLOR_RED
ENT.BloodParticle = "vj_cofr_blood_red"
ENT.BloodDecal = "VJ_COFR_Blood_Red"
ENT.HasMeleeAttack = true
ENT.TimeUntilMeleeAttackDamage = false
ENT.MeleeAttackAnimationFaceEnemy = false
ENT.MeleeAttackDistance = 55
ENT.MeleeAttackDamageDistance = 85
ENT.MeleeAttackDamageType = DMG_CRUSH
ENT.MeleeAttackPlayerSpeed = false
ENT.MeleeAttackPlayerSpeedWalk = 0.001
ENT.MeleeAttackPlayerSpeedRun = 0.001
ENT.MeleeAttackPlayerSpeedTime = 5
ENT.HasMeleeAttackPlayerSpeedSounds = false
ENT.HasMeleeAttackKnockBack = false
ENT.DamageResponse = "OnlySearch"
ENT.CanFlinch = true
ENT.AnimTbl_Flinch = ACT_SMALL_FLINCH
ENT.HasDeathAnimation = true
ENT.DeathAnimationDecreaseLengthAmount = -1
ENT.AnimTbl_Death = ACT_DIESIMPLE
ENT.DeathCorpseEntityClass = "prop_vj_animatable"
ENT.HasExtraMeleeAttackSounds = true
ENT.DisableFootStepSoundTimer = true
ENT.MainSoundPitch = 100

ENT.ControllerParams = {
    CameraMode = 1,
    ThirdP_Offset = Vector(10, 25, -120),
    FirstP_Bone = "Bip01 Head",
    FirstP_Offset = Vector(0, 0, 5),
}

ENT.SoundTbl_FootStep =
    "vj_cofr/cof/taller/taller_step.wav"

ENT.SoundTbl_Impact = {
    "vj_cofr/fx/flesh1.wav",
    "vj_cofr/fx/flesh2.wav",
    "vj_cofr/fx/flesh3.wav",
    "vj_cofr/fx/flesh5.wav",
    "vj_cofr/fx/flesh6.wav",
    "vj_cofr/fx/flesh7.wav"
}
local math_random = math.random
local math_rand = math.Rand
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:PreInit()
    if GetConVar("VJ_COFR_Difficulty"):GetInt() == 1 then // Easy
        self.StartHealth = 200
        self.MeleeAttackDamage_Punch = 20
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 2 then // Medium
        self.StartHealth = 300
        self.MeleeAttackDamage_Punch = 30
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 3 then // Difficult
        self.StartHealth = 370
        self.MeleeAttackDamage_Punch = 40
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 4 then // Nightmare
        self.StartHealth = 500
        self.MeleeAttackDamage_Punch = 60
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Taller_Init()
    self.SoundTbl_Alert =
        "vj_cofr/cof/taller/taller_alert.wav"

    self.SoundTbl_Pain =
        "vj_cofr/cof/taller/taller_pain.wav"

    self.SoundTbl_Death =
        "vj_cofr/cof/taller/taller_die.wav"
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Init()
    self:Taller_Init()
    self:SetCollisionBounds(Vector(30, 30, 167), Vector(-30, -30, 0))
    self:SetSurroundingBounds(Vector(90, 90, 200), Vector(-90, -90, 0))
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnInput(key, activator, caller, data)
    local myPos = self:GetPos()
    if key == "step" then
        self:PlayFootstepSound()
        util.ScreenShake(myPos, 10, 100, 0.4, 300)
    elseif key == "melee" then
        self:ExecuteMeleeAttack()
        if self:GetSequence() == self:LookupSequence("stamp") then
            util.ScreenShake(myPos, 10, 100, 0.4, 300)
            local watLevel = self:WaterLevel()
            if watLevel > 0 && watLevel < 3 then
                ParticleEffect("water_splash_01", myPos, Angle())
                VJ.EmitSound(self, "vj_cofr/fx/water_splash.wav", 75, 100)
                /*local effectdata = EffectData()
                effectdata:SetOrigin(myPos)
                effectdata:SetScale(10)
                util.Effect("watersplash", effectdata)*/
            end
        end
    elseif key == "death" then
        VJ.EmitSound(self, "vj_cofr/fx/bodydrop" .. math_random(3,4) .. ".wav", 75, 100)
        util.ScreenShake(myPos, 10, 100, 0.4, 300)
        local watLevel = self:WaterLevel()
        if watLevel > 0 && watLevel < 3 then
            ParticleEffect("water_splash_01", myPos, Angle())
            VJ.EmitSound(self, "vj_cofr/fx/water_splash.wav", 75, 100)
            /*local effectdata = EffectData()
            effectdata:SetOrigin(myPos)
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
function ENT:OnMeleeAttack(status, enemy)
    if status == "Init" then
        local attack = math_random(1,2)
        if attack == 1 then
            self.AnimTbl_MeleeAttack = "vjseq_attack"
            self.MeleeAttackDamage = self.MeleeAttackDamage_Punch
            self.MeleeAttackPlayerSpeed = true
            self.HasMeleeAttackKnockBack = true
            self.SoundTbl_MeleeAttackMiss =
                "vj_cofr/cof/taller/taller_swing.wav"

            self.SoundTbl_MeleeAttackExtra =
                "vj_cofr/cof/taller/taller_player_punch.wav"

        elseif attack == 2 then
            self.AnimTbl_MeleeAttack = "vjseq_stamp"
            self.MeleeAttackPlayerSpeed = false
            self.HasMeleeAttackKnockBack = false
            self.SoundTbl_MeleeAttackMiss =
                "vj_cofr/cof/taller/taller_wall_punch.wav"

            self.SoundTbl_MeleeAttackExtra =
                "vj_cofr/cof/taller/taller_stamp.wav"
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnMeleeAttackExecute(status, ent, isProp)
    if status == "PreDamage" then
        local curSeq = self:GetSequence()
            if curSeq == self:LookupSequence("attack") then
                if ent.VJ_ID_Prop or VJ.IsProp(ent) then
                    self.SoundTbl_MeleeAttackExtra =
                        "vj_cofr/cof/taller/taller_wall_punch.wav"
                else
                    self.SoundTbl_MeleeAttackExtra =
                        "vj_cofr/cof/taller/taller_player_punch.wav"
                end
            elseif curSeq == self:LookupSequence("stamp") then
                if ent.VJ_ID_Prop or VJ.IsProp(ent) then
                    self.SoundTbl_MeleeAttackExtra =
                        "vj_cofr/cof/taller/taller_wall_punch.wav"
                else
                    self.SoundTbl_MeleeAttackExtra =
                        "vj_cofr/cof/taller/taller_stamp.wav"
                end
            end
        local entHP = ent:Health()
        if curSeq == self:LookupSequence("stamp") then
            if ent.IsVJBaseSNPC_Human then -- Make human NPCs die instantly
                self.MeleeAttackDamage = entHP + 10
            elseif ent:IsPlayer() then
                self.MeleeAttackDamage = entHP + ent:Armor() + 10
            else
                self.MeleeAttackDamage = 200
            end
        end
        if curSeq == self:LookupSequence("attack") && (ent.IsVJBaseSNPC && ent.MovementType == VJ_MOVETYPE_GROUND && !ent.VJ_ID_Boss && !ent.IsVJBaseSNPC_Tank) then
            ent:StopMoving()
            ent:SetState(VJ_STATE_ONLY_ANIMATION)
            timer.Create("VJ_COFR_Incap" .. ent:EntIndex(), 5, 1, function()
                if IsValid(ent) then
                    ent:SetState()
                end
            end)
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:MeleeAttackTraceDirection()
    return self:GetForward()
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:MeleeAttackKnockbackVelocity(ent)
    return self:GetForward() * 150 + self:GetUp() * 250
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDamaged(dmginfo, hitgroup, status)
    if status == "PreDamage" then
        dmginfo:ScaleDamage(0.5)
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeath(dmginfo, hitgroup, status)
    if status == "Init" then
        VJ_COFR_DeathCode(self)
        VJ_COFR_StaticCorpseCheck(self)
    end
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