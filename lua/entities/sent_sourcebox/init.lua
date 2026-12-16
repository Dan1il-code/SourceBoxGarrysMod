AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Initialize()
    local model = (SB and SB.EntityModel) or "models/hunter/blocks/cube025x025x025.mdl"
    local fallback = (SB and SB.FallbackModel) or "models/props_junk/wood_crate001a.mdl"
    if not util.IsValidModel(model) then model = fallback end
    self:SetModel(model)
    self:SetModelScale((SB and SB.EntityScale) or 2, 0)
    self:SetMaterial("models/shiny")
    self:SetColor(Color(130, 220, 238))
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(true)
        phys:EnableGravity(false)
        phys:SetMass(35)
        phys:Wake()
    end
    self:SetPullMode(false)
    self:SetSpawnTime(CurTime())
    self:SetPullPhase(0)
    self.SB_NextUse = 0
end

function ENT:Use(activator)
    if not IsValid(activator) or not activator:IsPlayer() then return end
    if not GetConVar("sb_enabled"):GetBool() then return end
    if GetConVar("sb_admin_only"):GetBool() and not activator:IsAdmin() then return end
    if (self.SB_NextUse or 0) > CurTime() then return end
    self.SB_NextUse = CurTime() + 0.65
    if self:GetPullMode() then
        self:SetSpawnTime(CurTime() - self:GetPullPhase())
        self:SetPullMode(false)
        self:EmitSound("buttons/button17.wav", 65, 112, 0.55)
    else
        self:SetPullPhase(math.max(0, CurTime() - self:GetSpawnTime()))
        self:SetPullMode(true)
        self:EmitSound("buttons/button17.wav", 65, 92, 0.55)
    end
end

function ENT:SpawnFunction(ply, trace)
    if not trace.Hit or trace.HitSky then return end
    local ent = ents.Create("sent_sourcebox")
    if not IsValid(ent) then return end
    ent:SetPos(trace.HitPos + trace.HitNormal * 34)
    ent:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    ent:SetCreator(ply)
    ent:SetOwner(ply)
    ent:Spawn()
    ent:Activate()
    return ent
end

hook.Add("PhysgunPickup", "SourceBox_AllowPhysgunPickup", function(ply, ent)
    if not IsValid(ent) or ent:GetClass() ~= "sent_sourcebox" then return end
    local phys = ent:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(true) phys:Wake() end
    return true
end)

hook.Add("GravGunPickupAllowed", "SourceBox_AllowGravGunPickup", function(ply, ent)
    if IsValid(ent) and ent:GetClass() == "sent_sourcebox" then
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(true) phys:Wake() end
        return true
    end
end)
