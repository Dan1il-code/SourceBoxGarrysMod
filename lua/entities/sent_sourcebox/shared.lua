ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "SourceBox"
ENT.Category = "SourceBox"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "PullMode")
    self:NetworkVar("Float", 0, "SpawnTime")
    self:NetworkVar("Float", 1, "PullPhase")
end

list.Set("SpawnableEntities", "sent_sourcebox", {
    PrintName = "SourceBox",
    ClassName = "sent_sourcebox",
    Category = "SourceBox",
    Author = "SourceBox Community",
    AdminOnly = false
})
