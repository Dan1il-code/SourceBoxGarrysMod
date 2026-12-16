if not CLIENT then return end

local function EnsureClientConVar(name, default, help)
    if not GetConVar(name) then CreateClientConVar(name, default, true, false, help or "") end
end
EnsureClientConVar("sb_cl_glow", "1", "Enable SourceBox dynamic light.")
EnsureClientConVar("sb_cl_glow_strength", "1.2", "SourceBox light brightness.")
EnsureClientConVar("sb_cl_void_overlay", "0", "Show SourceBox Void overlay.")
EnsureClientConVar("sb_cl_orbit_markers", "1", "Show orbiting SourceBox markers.")
EnsureClientConVar("sb_cl_fake_crash", "1", "Enable fake-crash visual effects.")
EnsureClientConVar("sb_cl_proximity_fps", "0", "Enable reversible proximity fps_max adjustment.")
EnsureClientConVar("sb_cl_glitch_intensity", "1", "Glitch intensity, 0.25-1.5.")

surface.CreateFont("SB_VoidTitle", {font="Consolas", size=20, weight=800, antialias=true})
surface.CreateFont("SB_VoidBody", {font="Consolas", size=14, weight=600, antialias=true})
surface.CreateFont("SB_VoidSmall", {font="Consolas", size=11, weight=500, antialias=true})
surface.CreateFont("SB_WindowsToastTitle", {font="Tahoma", size=15, weight=700, antialias=true})
surface.CreateFont("SB_WindowsToastBody", {font="Tahoma", size=14, weight=500, antialias=true})

local pulseWaves = {}
net.Receive(SB.Network.PulseFX, function()
    pulseWaves[#pulseWaves+1] = {origin=net.ReadVector(), started=CurTime(), duration=1.15}
end)
hook.Add("PostDrawTranslucentRenderables", "SourceBox_ResonanceWaves", function()
    for i=#pulseWaves,1,-1 do
        local wave=pulseWaves[i]
        local f=(CurTime()-wave.started)/wave.duration
        if f>=1 then table.remove(pulseWaves,i) else
            local r,a=24+f*260,math.floor(210*(1-f))
            render.SetColorMaterial()
            render.DrawWireframeSphere(wave.origin,r,28,16,Color(75,220,245,a),true)
            render.DrawWireframeSphere(wave.origin,r*.96,28,16,Color(180,250,255,math.floor(a*.55)),true)
        end
    end
end)

local function NearestBox()
    local ply=LocalPlayer()
    if not IsValid(ply) then return end
    local best,dist
    for _,ent in ipairs(ents.FindByClass(SB.EntityClass)) do
        if IsValid(ent) then
            local d=ply:GetPos():DistToSqr(ent:GetPos())
            if not dist or d<dist then best,dist=ent,d end
        end
    end
    return best
end

hook.Add("HUDPaint","SourceBox_VoidOverlay",function()
    local cv=GetConVar("sb_cl_void_overlay")
    if not cv or not cv:GetBool() then return end
    local w,h=ScrW(),ScrH()
    local box=NearestBox()
    draw.SimpleText("SOURCEBOX // VOID VIEW","SB_VoidTitle",28,26,Color(95,220,238))
    draw.SimpleText("LOCAL VISUALIZATION / BUILD 1.4.0","SB_VoidSmall",30,53,Color(119,151,160))
    local cx,cy=w*.5,h*.49
    local size=math.min(w,h)*.105
    local pts={}
    for i=1,8 do
        local x=(i==1 or i==4 or i==5 or i==8) and -1 or 1
        local y=(i<=2 or i==5 or i==6) and -1 or 1
        local z=i<=4 and -1 or 1
        local t=CurTime()
        local rx=x*math.cos(t*.5)-z*math.sin(t*.5)
        local rz=x*math.sin(t*.5)+z*math.cos(t*.5)
        pts[i]={x=cx+rx*size,y=cy+(y*math.cos(t*.35)-rz*math.sin(t*.35))*size}
    end
    local edges={{1,2},{2,3},{3,4},{4,1},{5,6},{6,7},{7,8},{8,5},{1,5},{2,6},{3,7},{4,8}}
    surface.SetDrawColor(73,214,235,215)
    for _,e in ipairs(edges) do surface.DrawLine(pts[e[1]].x,pts[e[1]].y,pts[e[2]].x,pts[e[2]].y) end
    draw.SimpleText(IsValid(box) and ("SRCBOX // "..box:EntIndex()) or "AWAITING SOURCEBOX ENTITY","SB_VoidBody",w-28,28,Color(220,237,241),TEXT_ALIGN_RIGHT)
    if IsValid(box) then
        local p=box:GetPos()
        draw.SimpleText(string.format("XYZ %.0f / %.0f / %.0f",p.x,p.y,p.z),"SB_VoidSmall",w-28,52,Color(119,151,160),TEXT_ALIGN_RIGHT)
    end
end)

local horror={entity=nil,started=0,glitchUntil=0,scareUntil=0,nextScare=0,impactUntil=0,toastUntil=0}
local glitchBurstUntil=0
net.Receive("sb_horror_impact",function()
    glitchBurstUntil=CurTime()+2.8
    local cv=GetConVar("sb_cl_fake_crash")
    if not cv or not cv:GetBool() then return end
    horror.impactUntil=CurTime()+5.25
    horror.scareUntil=math.max(horror.scareUntil,horror.impactUntil)
    horror.toastUntil=CurTime()+8
    LocalPlayer():EmitSound("ambient/creatures/town_child_scream1.wav",90,92,.9)
end)

hook.Add("Think","SourceBox_HorrorGaze",function()
    local ply=LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then horror.entity=nil return end
    local target
    for _,ent in ipairs(ents.FindByClass(SB.EntityClass)) do
        if IsValid(ent) then
            local offset=ent:WorldSpaceCenter()-ply:EyePos()
            local d=offset:Length()
            if d>1 and d<1800 and ply:GetAimVector():Dot(offset/d)>.992 then
                local tr=util.TraceLine({start=ply:EyePos(),endpos=ent:WorldSpaceCenter(),filter=ply,mask=MASK_VISIBLE})
                if tr.Entity==ent then target=ent break end
            end
        end
    end
    if IsValid(target) then
        if horror.entity~=target then horror.entity=target horror.started=CurTime() end
        horror.glitchUntil=CurTime()+.12
        local cv=GetConVar("sb_cl_fake_crash")
        if cv and cv:GetBool() and CurTime()-horror.started>.85 and CurTime()>horror.nextScare then
            horror.scareUntil=CurTime()+4.5 horror.toastUntil=CurTime()+8 horror.nextScare=CurTime()+18
            horror.started=CurTime()+999
            ply:EmitSound("ambient/creatures/town_child_scream1.wav",90,100,.9)
        end
    else horror.entity=nil horror.started=0 end
end)

local proximityStrength,proximityFPS=0,60
local nextScan,nextFPS=0,0
local savedFPS,lastApplied
local function RestoreFPS()
    if savedFPS==nil then return end
    local cv=GetConVar("fps_max")
    if cv and lastApplied and math.abs(cv:GetFloat()-lastApplied)<.51 then RunConsoleCommand("fps_max",tostring(savedFPS)) end
    savedFPS,lastApplied=nil,nil
end
hook.Add("Think","SourceBox_ProximityInterference",function()
    local now=CurTime()
    if now<nextScan then return end
    nextScan=now+.12
    local ply=LocalPlayer()
    local nearest=math.huge
    if IsValid(ply) and ply:Alive() then
        for _,ent in ipairs(ents.FindByClass(SB.EntityClass)) do
            if IsValid(ent) then nearest=math.min(nearest,ply:GetPos():DistToSqr(ent:GetPos())) end
        end
    end
    local target=nearest==math.huge and 0 or 1-math.Clamp((math.sqrt(nearest)-140)/960,0,1)
    proximityStrength=Lerp(math.Clamp(FrameTime()*2.8,0,1),proximityStrength,target)
    proximityFPS=math.floor(Lerp(proximityStrength,60,0)+.5)
    local adjust,cv=GetConVar("sb_cl_proximity_fps"),GetConVar("fps_max")
    if not adjust or not adjust:GetBool() or not cv then RestoreFPS() return end
    if proximityStrength>.025 then
        local current=cv:GetFloat()
        if savedFPS==nil then savedFPS=current elseif lastApplied and math.abs(current-lastApplied)>.51 then savedFPS=current end
        local base=math.max(30,math.min(savedFPS,60))
        local cap=math.floor(Lerp(proximityStrength,base,30)+.5)
        if now>=nextFPS and (not lastApplied or math.abs(cap-lastApplied)>=1) then
            RunConsoleCommand("fps_max",tostring(cap)) lastApplied=cap nextFPS=now+.35
        end
    else RestoreFPS() end
end)

local fpsDropUntil=0
net.Receive("sb_fps_drop_illusion",function()
    local cv=GetConVar("sb_cl_fake_crash")
    if not cv or not cv:GetBool() then return end
    fpsDropUntil=math.max(fpsDropUntil,CurTime()+math.Clamp(net.ReadFloat(),.5,6))
end)
hook.Add("StartCommand","SourceBox_FakeZeroFPS_InputLock",function(ply,cmd)
    if ply==LocalPlayer() and CurTime()<fpsDropUntil then cmd:ClearMovement() cmd:ClearButtons() end
end)

local adaptation={untilTime=0,phase=1,nickname="PLAYER",message="SIGNAL DETECTED"}
net.Receive("sb_adaptation_event",function()
    adaptation.phase=math.Clamp(net.ReadUInt(3),1,4)
    adaptation.nickname=string.sub(net.ReadString(),1,32)
    adaptation.message=string.sub(net.ReadString(),1,80)
    adaptation.untilTime=CurTime()+5.5
    surface.PlaySound("buttons/blip1.wav")
end)

hook.Add("HUDPaint","SourceBox_AllInterferenceHUD",function()
    local now,w,h=CurTime(),ScrW(),ScrH()
    local strength=math.Clamp(math.max(proximityStrength*.72,(now<horror.glitchUntil and .42 or 0),(now<glitchBurstUntil and 1 or 0),(now<horror.scareUntil and .75 or 0)),0,1)
    local cv=GetConVar("sb_cl_glitch_intensity")
    strength=strength*math.Clamp(cv and cv:GetFloat() or 1,.25,1.5)
    if strength>.035 then
        local a=math.floor(math.min(strength,1)*92)
        surface.SetDrawColor(20,220,245,math.floor(a*.16)) surface.DrawRect(0,0,w,h)
        if strength>.28 then surface.SetDrawColor(245,35,115,math.floor(a*.11)) surface.DrawRect(math.random(-8,8),0,w,h) end
        for i=1,math.floor(2+strength*15) do
            local y=math.random(0,h-2) local sh=math.random(2,math.max(3,math.floor(5+strength*18)))
            local off=math.random(-1,1)*math.floor(4+strength*24)
            surface.SetDrawColor(i%3==0 and Color(255,45,115,math.floor(a*.85)) or Color(65,220,245,math.floor(a*.72)))
            surface.DrawRect(off,y,w,sh)
        end
        if strength>.2 then
            local msg=strength>.82 and "S1GNAL_ERR" or "SIGNAL DESYNCHRONIZED"
            local x,y=w*.5+math.random(-12,12)*strength,h*.18+math.random(-5,5)*strength
            draw.SimpleText(msg,"SB_VoidSmall",x+2,y,Color(255,55,125,175),TEXT_ALIGN_CENTER)
            draw.SimpleText(msg,"SB_VoidSmall",x-2,y,Color(70,225,245,190),TEXT_ALIGN_CENTER)
            draw.SimpleText(msg,"SB_VoidSmall",x,y,Color(225,245,248,180),TEXT_ALIGN_CENTER)
        end
    end
    if proximityStrength>.035 then
        draw.SimpleText("SOURCEBOX INTERFERENCE","SB_VoidSmall",w-24,24,Color(120,220,240,230),TEXT_ALIGN_RIGHT)
        draw.SimpleText("SIMULATED FPS: "..proximityFPS,"SB_VoidBody",w-24,44,Color(255,125,105,230),TEXT_ALIGN_RIGHT)
        if proximityStrength>.82 then draw.SimpleText("SIGNAL CRITICAL","SB_VoidSmall",w*.5,h*.84,Color(255,85,100,220),TEXT_ALIGN_CENTER) end
    end
    local rem=adaptation.untilTime-now
    if rem>0 then
        local alpha=math.floor(220*math.min(1,rem,(5.5-rem)*3+.2))
        local labels={"DORMANT","OBSERVATION","INTERFERENCE","CRITICAL"}
        draw.RoundedBox(4,w*.5-175,h*.17,350,76,Color(4,9,14,math.floor(alpha*.82)))
        surface.SetDrawColor(85,210,230,alpha) surface.DrawOutlinedRect(w*.5-175,h*.17,350,76,1)
        draw.SimpleText("SOURCEBOX // ADAPTIVE SIGNAL","DermaDefaultBold",w*.5,h*.17+12,Color(115,220,238,alpha),TEXT_ALIGN_CENTER)
        draw.SimpleText(labels[adaptation.phase].." / "..adaptation.nickname,"DermaDefaultBold",w*.5,h*.17+32,Color(235,242,245,alpha),TEXT_ALIGN_CENTER)
        draw.SimpleText(adaptation.message,"DermaDefault",w*.5,h*.17+52,Color(155,190,200,alpha),TEXT_ALIGN_CENTER)
    end
    if now<horror.scareUntil then
        surface.SetDrawColor(0,0,0,235) surface.DrawRect(0,0,w,h)
        draw.SimpleText("SOURCEBOX // CORE BREACH","SB_VoidTitle",w*.5,h*.34,Color(120,225,245),TEXT_ALIGN_CENTER)
        draw.SimpleText("FATAL EXCEPTION","SB_VoidTitle",w*.5,h*.46,Color(255,75,90),TEXT_ALIGN_CENTER)
        draw.SimpleText("THE SIGNAL IS LOOKING BACK","SB_VoidBody",w*.5,h*.54,Color(225,225,230),TEXT_ALIGN_CENTER)
        draw.SimpleText("CLIENT SESSION INTERRUPTED // RESTORING...","SB_VoidSmall",w*.5,h*.62,Color(125,170,185),TEXT_ALIGN_CENTER)
    end
    if now<horror.toastUntil then
        local x,y=w-374,h-116
        draw.RoundedBox(7,x,y,350,92,Color(28,28,30,245))
        draw.SimpleText("Windows","SB_WindowsToastTitle",x+16,y+12,Color(235,235,235))
        draw.RoundedBox(5,x+16,y+40,30,30,Color(190,35,45))
        draw.SimpleText("×","SB_VoidTitle",x+31,y+54,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        draw.SimpleText("Не удалось удалить процесс","SB_WindowsToastBody",x+58,y+42,color_white)
        draw.SimpleText("garrysmod.exe","SB_WindowsToastBody",x+58,y+63,color_white)
    end
    if now<fpsDropUntil then
        surface.SetDrawColor(0,0,0,238) surface.DrawRect(0,0,w,h)
        draw.SimpleText("SOURCEBOX // SIGNAL FAILURE","SB_VoidTitle",w*.5,h*.4,Color(120,220,240),TEXT_ALIGN_CENTER)
        draw.SimpleText("0 FPS","SB_VoidTitle",w*.5,h*.49,Color(255,75,90),TEXT_ALIGN_CENTER)
        draw.SimpleText("FRAME BUFFER NOT RESPONDING","SB_VoidBody",w*.5,h*.55,color_white,TEXT_ALIGN_CENTER)
        draw.SimpleText("RESTORING SIGNAL...","SB_VoidSmall",w*.5,h*.62,Color(120,160,175),TEXT_ALIGN_CENTER)
    end
end)
