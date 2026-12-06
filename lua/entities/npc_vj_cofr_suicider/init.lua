AddCSLuaFile("shared.lua")
include("shared.lua")
/*-----------------------------------------------
    *** Copyright (c) 2012-2026 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
ENT.Model = "models/vj_cofr/cof/suicider.mdl"
ENT.HullType = HULL_HUMAN
ENT.VJ_NPC_Class = {"CLASS_CRY_OF_FEAR"}
ENT.CanTurnWhileMoving = false
ENT.BloodColor = VJ.BLOOD_COLOR_RED
ENT.BloodParticle = "vj_cofr_blood_red"
ENT.BloodDecal = "VJ_COFR_Blood_Red"
ENT.HasMeleeAttack = false
ENT.HasRangeAttack = true
ENT.AnimTbl_RangeAttack = false
ENT.RangeAttackAnimationFaceEnemy = false
ENT.RangeAttackMaxDistance = 2000
ENT.RangeAttackMinDistance = 0
ENT.TimeUntilRangeAttackProjectileRelease = 0.1
ENT.LimitChaseDistance = true
ENT.LimitChaseDistance_Max = 250
ENT.LimitChaseDistance_Min = 200
ENT.DamageResponse = "OnlySearch"
ENT.GibOnDeathFilter = false
ENT.HasDeathAnimation = true
ENT.DeathAnimationDecreaseLengthAmount = -1
ENT.AnimTbl_Death = ACT_DIE_HEADSHOT
ENT.DeathCorpseEntityClass = "prop_vj_animatable"
ENT.DisableFootStepSoundTimer = true
ENT.MainSoundPitch = 100
    -- ====== Controller Data ====== --
ENT.ControllerParams = {
    CameraMode = 1,
    ThirdP_Offset = Vector(30, 25, -50),
    FirstP_Bone = "Bip01 Head",
    FirstP_Offset = Vector(0, 0, 5),
}
    -- ====== Sound File Paths ====== --
ENT.SoundTbl_FootStep =
    "vj_cofr/fx/npc_step1.wav"

ENT.SoundTbl_Glock = "VJ.CoFR_Glock_Suicider.Single"
ENT.SoundTbl_P345 = "VJ.CoFR_P345.Single"

ENT.SoundTbl_Impact = {
    "vj_cofr/fx/flesh1.wav",
    "vj_cofr/fx/flesh2.wav",
    "vj_cofr/fx/flesh3.wav",
    "vj_cofr/fx/flesh5.wav",
    "vj_cofr/fx/flesh6.wav",
    "vj_cofr/fx/flesh7.wav"
}
-- Custom
ENT.Suicider_Glock = false
ENT.Suicider_P345 = false
ENT.Suicider_Suicide = false
ENT.Suicider_Ammo = 0
ENT.Suicider_Skin = 0

local math_random = math.random
local math_rand = math.Rand
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:PreInit()
    if GetConVar("VJ_COFR_Difficulty"):GetInt() == 1 then // Easy
        self.StartHealth = 25
        self.SuiciderDamage = 2
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 2 then // Medium
        self.StartHealth = 40
        self.SuiciderDamage = 5
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 3 then // Difficult
        self.StartHealth = 50
        self.SuiciderDamage = 10
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 4 then // Nightmare
        self.StartHealth = 70
        self.SuiciderDamage = 20
    end
    if GetConVar("VJ_COFR_Suicider_ExtraPistol"):GetInt() == 0 then self.Suicider_Glock = true self.Suicider_Ammo = 15 return end
    local Suicider_Type = math_random(1,2)
    if Suicider_Type == 1 then
        self.Suicider_Glock = true
        self.Suicider_Ammo = 15
    elseif Suicider_Type == 2 then
        self.Suicider_P345 = true
        self.Suicider_Ammo = 8
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Suicider_Init()
    self.SoundTbl_Alert = {
        "vj_cofr/cof/slower/slower_alert10.wav",
        "vj_cofr/cof/slower/slower_alert20.wav",
        "vj_cofr/cof/slower/slower_alert30.wav"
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
    if self.Suicider_Glock then
        if GetConVar("VJ_COFR_Suicider_NewSound"):GetInt() == 1 && GetConVar("VJ_COFR_OldWepSounds"):GetInt() == 0 then
            self.SoundTbl_Glock = "VJ.CoFR_Glock.Single"
        elseif GetConVar("VJ_COFR_Suicider_NewSound"):GetInt() == 0 && GetConVar("VJ_COFR_OldWepSounds"):GetInt() == 1 then
            self.SoundTbl_Glock = "VJ.CoFR_Glock_Old.Single"
        end
    end
    if GetConVar("VJ_COFR_OldWepSounds"):GetInt() == 1 && self.Suicider_P345 then
        self.SoundTbl_P345 = "VJ.CoFR_P345_Old.Single"
    end
    if math_random(1,2) == 1 then
        self.LimitChaseDistance = false
    end
    self:Suicider_Init()
    self:SetCollisionBounds(Vector(13, 13, 75), Vector(-13, -13, 0))
    self:SetSurroundingBounds(Vector(60, 60, 90), Vector(-60, -60, 0))
end
---------------------------------------------------------------------------------------------------------------------------------------------
local colorRed = VJ.Color2Byte(Color(130, 19, 10))
local vecZ50 = Vector(0, 0, -50)
--
function ENT:OnInput(key, activator, caller, data)
    if key == "step" then
        self:PlayFootstepSound()
    elseif key == "suicide" then
        if self.Suicider_Glock then
            VJ.EmitSound(self, self.SoundTbl_Glock)
        elseif self.Suicider_P345 then
            VJ.EmitSound(self, self.SoundTbl_P345)
        end
        self.Bleeds = true
        self:RemoveAllDecals()
        self:FireFX()
        self:DropGlock()
        local att = self:GetAttachment(self:LookupAttachment("head"))
        ParticleEffect("vj_cofr_blood_red_large", att.Pos, att.Ang)
        VJ.EmitSound(self, "vj_cofr/cof/baby/b_attack" .. math_random(1,2) .. ".wav", 75, 100)
        if self.Suicider_Skin == 0 then self:SetBodygroup(0,1)
        elseif self.Suicider_Skin == 1 then self:SetBodygroup(0,3)
        elseif self.Suicider_Skin == 2 then self:SetBodygroup(0,5) end
        local myCenterPos = self:GetPos() + self:OBBCenter()
        local tr = util.TraceLine({start = myCenterPos, endpos = myCenterPos + vecZ50, filter = self})
        util.Decal("VJ_COFR_Blood_Red", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal, self)
        if self.HasGibOnDeathEffects && self.Suicider_Skin != 3 && self.Suicider_Skin != 4 then
            local effectData = EffectData()
            effectData:SetOrigin(att.Pos)
            effectData:SetColor(colorRed)
            effectData:SetScale(25)
            util.Effect("VJ_Blood1", effectData)
            effectData:SetScale(5)
            effectData:SetFlags(3)
            effectData:SetColor(0)
            util.Effect("bloodspray", effectData)
            util.Effect("bloodspray", effectData)
        end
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
function ENT:FireFX()
    local attShell = self:GetAttachment(self:LookupAttachment("shell"))

    local effectData = EffectData()
    effectData:SetEntity(self)
    effectData:SetOrigin(attShell.Pos)
    effectData:SetAngles(attShell.Ang)
    util.Effect("ShellEject", effectData, true, true)

    local muz = ents.Create("env_sprite")
    muz:SetKeyValue("model", "vj_cofr/sprites/muzzleflash.vmt")
    muz:SetKeyValue("scale", "" .. math_rand(0.15,0.25))
    muz:SetKeyValue("GlowProxySize", "2.0")
    muz:SetKeyValue("HDRColorScale", "1.0")
    muz:SetKeyValue("renderfx", "14")
    muz:SetKeyValue("rendermode", "3")
    muz:SetKeyValue("renderamt", "255")
    muz:SetKeyValue("disablereceiveshadows", "0")
    muz:SetKeyValue("framerate", "15.0")
    muz:SetKeyValue("spawnflags", "0")
    muz:SetParent(self)
    muz:Fire("SetParentAttachment", "muzzle")
    muz:SetAngles(Angle(math_random(-100,100), math_random(-100,100), math_random(-100,100)))
    muz:Spawn()
    muz:Activate()
    muz:Fire("Kill", nil, 0.08)

    local muzLight = ents.Create("light_dynamic")
    muzLight:SetKeyValue("brightness", "4")
    muzLight:SetKeyValue("distance", "120")
    muzLight:Fire("Color", "255 150 60")
    muzLight:SetParent(self)
    muzLight:Fire("SetParentAttachment", "muzzle")
    muzLight:Spawn()
    muzLight:Activate()
    muzLight:Fire("TurnOn")
    muzLight:Fire("Kill", nil, 0.07)
    self:DeleteOnRemove(muzLight)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:DoImpactEffect(tr, damageType)
    return VJ.COFR_Effect_Impact(tr)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Controller_Initialize(ply, controlEnt)
    ply:ChatPrint("JUMP: Suicide")
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnThinkActive()
    local eneData = self.EnemyData
    local ene = eneData.Target
    if self.Suicider_Ammo <= 1 or self.Dead then return end
    local controlled = self.VJ_Controlled
    if IsValid(ene) && eneData.Distance < 100 && eneData.Visible && !self.Suicider_Suicide && !controlled or (controlled && self.VJ_Controller:GetPlayer():KeyDown(IN_JUMP)) then
        self:Suicide()
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnRangeAttack(status, enemy)
    if status == "Init" then
        self.NextRangeAttackTime = math_rand(0.1,1)
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnRangeAttackExecute(status, enemy, projectile)
    if status == "Init" then
        local attPos = self:GetAttachment(self:LookupAttachment("muzzle")).Pos
        local aimPos = (self:GetAimPosition(enemy, attPos, 0) - attPos):Angle():Forward()
        local spread = self.GetAimSpread(self, enemy, aimPos, 1)
        if self.Suicider_Glock then
            VJ.EmitSound(self, self.SoundTbl_Glock)
        elseif self.Suicider_P345 then
            VJ.EmitSound(self, self.SoundTbl_P345)
        end
        if GetConVar("VJ_COFR_Suicider_Ammo"):GetInt() == 1 then
            self.Suicider_Ammo = self.Suicider_Ammo - 1
            if self.Suicider_Ammo <= 1 && !self.Suicider_Suicide then self:Suicide() end
        end
        self:FireBullets({
            Src = attPos,
            Dir = aimPos,
            Spread = Vector(spread, spread, 0),
            TracerName = "VJ_COFR_Tracer",
            Damage = self:ScaleByDifficulty(self.SuiciderDamage),
            Force = 5,
            AmmoType = "Pistol"
        })
        self:FireFX()
        return true
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDamaged(dmginfo, hitgroup, status)
    if GetConVar("VJ_COFR_Suicider_Headshot"):GetInt() == 0 then return end
    if status == "PreDamage" && hitgroup == HITGROUP_HEAD then
        dmginfo:SetDamage(self:Health())
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Suicide()
    self.Suicider_Suicide = true
    self.Bleeds = false
    self.HasDeathSounds = false
    self:TakeDamage(self:Health(), self, self)
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnDeath(dmginfo, hitgroup, status)
    if status == "Init" then
        VJ_COFR_DeathCode(self)
        VJ_COFR_StaticCorpseCheck(self)
    elseif status == "DeathAnim" then
        if self:IsMoving() then
            self.AnimTbl_Death = ACT_DIESIMPLE
        else
            self.AnimTbl_Death = ACT_DIE_HEADSHOT
        end
        if !self.Suicider_Suicide then
            self:DropGlock()
        else
            self.AnimTbl_Death = ACT_DIE_GUTSHOT
        end
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:HandleGibOnDeath(dmginfo, hitgroup)
    if self.Suicider_Skin == 3 or self.Suicider_Skin == 4 then return end
    if !self.Suicider_Suicide && hitgroup == HITGROUP_HEAD && dmginfo:GetDamageForce():Length() > 600 then
        self.HasDeathSounds = false
        self:RemoveAllDecals()
        if self.Suicider_Skin == 0 then self:SetBodygroup(0,1)
        elseif self.Suicider_Skin == 1 then self:SetBodygroup(0,3)
        elseif self.Suicider_Skin == 2 then self:SetBodygroup(0,5) end

        local att = self:GetAttachment(self:LookupAttachment("head"))
        if self.HasGibOnDeathEffects then
            local effectData = EffectData()
            effectData:SetOrigin(att.Pos)
            effectData:SetColor(colorRed)
            effectData:SetScale(25)
            util.Effect("VJ_Blood1", effectData)
            effectData:SetScale(5)
            effectData:SetFlags(3)
            effectData:SetColor(0)
            util.Effect("bloodspray", effectData)
            util.Effect("bloodspray", effectData)
        end
        ParticleEffect("vj_cofr_blood_red_large", att.Pos, att.Ang)
        VJ.EmitSound(self, "vj_cofr/cof/baby/b_attack" .. math_random(1,2) .. ".wav", 75, 100)
    end
    return true, {AllowAnim = true, AllowCorpse = true, AllowSound = false}
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:DropGlock()
    if GetConVar("VJ_COFR_Suicider_DropGlock"):GetInt() == 0 or !file.Exists("lua/weapons/weapon_cof_glock.lua", "GAME") then return end
    self:SetBodygroup(1,1)
    local pistol = NULL
    if self.Suicider_Glock then
        pistol = ents.Create("weapon_cof_glock")
    elseif self.Suicider_P345 then
        pistol = ents.Create("weapon_cof_p345")
    end
    pistol:SetPos(self:GetAttachment(self:LookupAttachment("muzzle")).Pos)
    pistol:SetAngles(self:GetAngles())
    pistol:Spawn()
    pistol:Activate()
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