/*-----------------------------------------------
    *** Copyright (c) 2012-2026 by DrVrej, All rights reserved. ***
    No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
    without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
-----------------------------------------------*/
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "obj_vj_projectile_base"
ENT.PrintName = "Eyeball"
ENT.Author = "Darkborn"
ENT.Contact = "http://steamcommunity.com/groups/vrejgaming"
ENT.Category = "Cry of Fear Resurgence"

ENT.VJ_ID_Danger = true

if CLIENT then
    VJ.AddKillIcon("obj_vj_cofraom_eyeball", ENT.PrintName, VJ.KILLICON_PROJECTILE)
end
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if !SERVER then return end

ENT.Model = "models/vj_cofr/aom/eyeball.mdl"
ENT.CollisionBehavior = VJ.PROJ_COLLISION_PERSIST
ENT.DoesDirectDamage = true
ENT.DirectDamageType = DMG_SLASH
ENT.SoundTbl_Idle = {
    "vj_cofr/aom/eyeball/ag_buzz1.wav",
    "vj_cofr/aom/eyeball/ag_buzz2.wav",
    "vj_cofr/aom/eyeball/ag_buzz3.wav"
}
ENT.SoundTbl_OnCollide = {
    "vj_cofr/aom/eyeball/ag_hornethit1.wav",
    "vj_cofr/aom/eyeball/ag_hornethit2.wav",
    "vj_cofr/aom/eyeball/ag_hornethit3.wav"
}
ENT.IdleSoundPitch = VJ.SET(100,100)
-- Custom
local defVec = Vector()

ENT.Track_Ent = NULL
ENT.Track_Position = defVec
ENT.Eyeball_ChaseSpeed = 600
ENT.Eyeball_Classic = false
ENT.Eyeball_NextThink = 0

local math_max = math.max
local math_random = math.random
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:PreInit()
    if GetConVar("VJ_COFR_Difficulty"):GetInt() == 1 then // Easy
        self.DirectDamage = 2
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 2 then // Medium
        self.DirectDamage = 4
    elseif GetConVar("VJ_COFR_Difficulty"):GetInt() == 3 or GetConVar("VJ_COFR_Difficulty"):GetInt() == 4 then // Difficult & Nightmare
        self.DirectDamage = 6
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:Init()
    timer.Simple(5, function()
        if IsValid(self) then
            if !self.Eyeball_Classic then VJ.EmitSound(self, "vj_cofr/fx/pl_wade1.wav", 75, 100)
            elseif self.Eyeball_Classic then VJ.EmitSound(self, "vj_cofr/fx/pl_wade2.wav", 75, 100) end
            self:Remove()
        end
    end)
    if self.Eyeball_Classic then
        self.SoundTbl_OnCollide = {
            "vj_cofr/aom/eyeball/classic/ag_hornethit1.wav",
            "vj_cofr/aom/eyeball/classic/ag_hornethit2.wav",
            "vj_cofr/aom/eyeball/classic/ag_hornethit3.wav"
        }
        self:SetNoDraw(true)

        local dumModel = ents.Create("prop_vj_animatable")
        dumModel:SetModel(self.Model)
        dumModel:SetPos(self:GetPos())
        dumModel:SetAngles(self:GetAngles())
        dumModel:SetParent(self)
        dumModel:Spawn()
        dumModel:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        dumModel:ResetSequence("idle")
    end
    if math_random(1,3) == 1 then
        self:SetNoDraw(true)
        local eyeballSpr = ents.Create("env_sprite")
        eyeballSpr:SetKeyValue("model", "vj_cofr/sprites/eyeball.vmt")
        eyeballSpr:SetKeyValue("rendercolor", "255 255 255")
        eyeballSpr:SetKeyValue("GlowProxySize", "1.0")
        eyeballSpr:SetKeyValue("HDRColorScale", "1.0")
        eyeballSpr:SetKeyValue("renderfx", "14")
        eyeballSpr:SetKeyValue("rendermode", "5")
        eyeballSpr:SetKeyValue("renderamt", "255")
        eyeballSpr:SetKeyValue("disablereceiveshadows", "0")
        eyeballSpr:SetKeyValue("mindxlevel", "0")
        eyeballSpr:SetKeyValue("maxdxlevel", "0")
        eyeballSpr:SetKeyValue("framerate", "15.0")
        eyeballSpr:SetKeyValue("spawnflags", "0")
        eyeballSpr:SetKeyValue("scale", "0.2")
        eyeballSpr:SetPos(self:GetPos())
        eyeballSpr:Spawn()
        eyeballSpr:SetParent(self)
        self:DeleteOnRemove(eyeballSpr)
    end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnThink()
    local curTime = CurTime()
    if curTime < self.Eyeball_NextThink then return end
    local phys = self:GetPhysicsObject()
    local trackedEnt = self.Track_Ent
    -- Homing Behavior
    if IsValid(trackedEnt) && trackedEnt:Alive() then
        local pos = trackedEnt:GetPos() + trackedEnt:OBBCenter()
        if self:VisibleVec(pos) or self.Track_Position == defVec then
            self.Track_Position = pos
        end
        if IsValid(phys) then
            phys:SetVelocity(VJ.CalculateTrajectory(self, trackedEnt, "Line", self:GetPos(), self.Track_Position + VectorRand(-50,50), self.Eyeball_ChaseSpeed))
            self:SetAngles(self:GetVelocity():Angle())
        end
    -- Not tracking, go in straight line
    else
        if IsValid(phys) then
            phys:SetVelocity(VJ.CalculateTrajectory(self, NULL, "Line", self:GetPos(), self.Track_Position + VectorRand(-80,80), self.Eyeball_ChaseSpeed / 2))
            self:SetAngles(self:GetVelocity():Angle())
        end
    end
    self.Eyeball_NextThink = curTime + 0.1
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:OnCollision(data, phys)
    local lastVel = math_max(data.OurOldVelocity:Length(), data.Speed) -- Get the last velocity and speed
    local newVel = phys:GetVelocity():GetNormalized()
    lastVel = math_max(newVel:Length(), lastVel)
    phys:SetVelocity(newVel * lastVel * 0.3)
    self:SetAngles(self:GetVelocity():Angle())

    -- Remove if it's a living being
    if data.HitEntity.VJ_ID_Living then
        self.CollisionBehavior = VJ.PROJ_COLLISION_REMOVE
    end
end