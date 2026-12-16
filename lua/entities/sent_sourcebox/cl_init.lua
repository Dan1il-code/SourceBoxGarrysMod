include("shared.lua")

local function GetPhase(ent)
    if ent:GetPullMode() then return ent:GetPullPhase() end
    return math.max(0, CurTime() - ent:GetSpawnTime())
end

function ENT:Draw()
    self:DrawModel()
    local origin, angles = self:GetPos(), self:GetAngles()
    local mins, maxs = self:OBBMins(), self:OBBMaxs()
    local phase, pull = GetPhase(self), self:GetPullMode()
    render.SetColorMaterial()
    render.DrawWireframeBox(origin, angles, mins - Vector(4, 4, 4), maxs + Vector(4, 4, 4), Color(72, 207, 235, 190), false)

    local orbitConVar = GetConVar("sb_cl_orbit_markers")
    if not orbitConVar or orbitConVar:GetBool() then
        local pulse = pull and 1 or (0.78 + math.sin(phase * 2.2) * 0.12)
        local cyan, bright = Color(74, 213, 237, 230), Color(155, 242, 255, 245)
        local radius = math.max(maxs.x - mins.x, maxs.y - mins.y) * 0.76
        local height, previous, segments = (maxs.z - mins.z) * 0.68, nil, 36
        for i = 0, segments do
            local a = (i / segments) * math.pi * 2 + phase * (pull and 0 or 0.42)
            local point = self:LocalToWorld(Vector(math.cos(a) * radius, math.sin(a) * radius, height))
            if previous then render.DrawLine(previous, point, cyan, false) end
            previous = point
        end
        local markerAngles = {0, 2.094, 4.188}
        for i = 1, #markerAngles do
            local a = markerAngles[i] + phase * (pull and 0 or (i % 2 == 0 and -0.75 or 0.65))
            local marker = self:LocalToWorld(Vector(math.cos(a) * radius, math.sin(a) * radius, height + math.sin(a * 1.8) * 8))
            local half = Vector(2.2, 2.2, 2.2) * pulse
            render.DrawWireframeBox(marker, Angle(phase * 15, phase * 25, 0), -half, half, bright, false)
            render.DrawLine(self:WorldSpaceCenter(), marker, Color(65, 178, 205, 115), false)
        end
    end

    local glowConVar = GetConVar("sb_cl_glow")
    if glowConVar and glowConVar:GetBool() then
        local dlight = DynamicLight(self:EntIndex())
        if dlight then
            local strengthConVar = GetConVar("sb_cl_glow_strength")
            dlight.pos, dlight.r, dlight.g, dlight.b = origin, 58, 198, 235
            dlight.brightness = math.Clamp(strengthConVar and strengthConVar:GetFloat() or 1.2, 0.1, 3)
            dlight.decay, dlight.size, dlight.dietime = 520, 145, CurTime() + 0.8
        end
    end
end
