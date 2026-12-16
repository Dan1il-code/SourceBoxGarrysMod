-- SourceBox for Garry's Mod
-- Independent fan-made implementation inspired by the SourceBox cube from INTERLOPER.

if SERVER then
    AddCSLuaFile("sourcebox/sh_config.lua")
    AddCSLuaFile("sourcebox/cl_visuals.lua")
    AddCSLuaFile("sourcebox/cl_menu.lua")
end

include("sourcebox/sh_config.lua")

if SERVER then
    include("sourcebox/sv_core.lua")
else
    include("sourcebox/cl_visuals.lua")
    include("sourcebox/cl_menu.lua")
end
