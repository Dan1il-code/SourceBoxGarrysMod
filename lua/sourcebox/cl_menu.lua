if not CLIENT then return end
SB=SB or {}
SB.ClientLog=SB.ClientLog or {}
SB.Frame=nil
local C=SB.Palette

surface.CreateFont("SB_MenuTitle",{font="Consolas",size=25,weight=800,antialias=true})
surface.CreateFont("SB_MenuHeading",{font="Consolas",size=17,weight=700,antialias=true})
surface.CreateFont("SB_MenuBody",{font="Consolas",size=14,weight=500,antialias=true})
surface.CreateFont("SB_MenuSmall",{font="Consolas",size=11,weight=500,antialias=true})
if not GetConVar("sb_cl_ui_sounds") then CreateClientConVar("sb_cl_ui_sounds","1",true,false,"Enable SourceBox menu sounds.") end

local function AddLog(msg,kind)
    table.insert(SB.ClientLog,1,{time=os.date("%H:%M:%S"),message=tostring(msg or ""),kind=kind or "INFO"})
    while #SB.ClientLog>80 do table.remove(SB.ClientLog) end
end
local function PlayUI()
    local cv=GetConVar("sb_cl_ui_sounds")
    if cv and cv:GetBool() then surface.PlaySound("buttons/button15.wav") end
end
function SB.SendAction(action)
    if not isnumber(action) or action<1 or action>4 then return end
    net.Start(SB.Network.Action) net.WriteUInt(action,3) net.SendToServer()
    AddLog("ACTION SENT // "..action,"REQUEST")
end
net.Receive(SB.Network.Result,function()
    local ok,msg,index,pull=net.ReadBool(),net.ReadString(),net.ReadUInt(16),net.ReadBool()
    AddLog(msg,ok and "OK" or "ERROR")
    notification.AddLegacy("SOURCEBOX // "..msg,ok and NOTIFY_GENERIC or NOTIFY_ERROR,ok and 3 or 4)
    if index>0 then SB.LastEntityIndex=index SB.LastPullState=pull end
end)

local function Label(parent,text,x,y,w,h,font,color)
    local l=vgui.Create("DLabel",parent) l:SetPos(x,y) l:SetSize(w,h) l:SetText(text or "")
    l:SetFont(font or "SB_MenuBody") l:SetTextColor(color or C.Text) l:SetWrap(true) return l
end
local function Button(parent,text,x,y,w,h,fn,accent)
    local b=vgui.Create("DButton",parent) b:SetPos(x,y) b:SetSize(w,h) b:SetText("") b:SetCursor("hand")
    b.Paint=function(self,pw,ph)
        draw.RoundedBox(3,0,0,pw,ph,self:IsHovered() and Color(25,50,62) or C.PanelAlt)
        surface.SetDrawColor(accent and C.Accent or C.Line) surface.DrawOutlinedRect(0,0,pw,ph,1)
        if accent then draw.RoundedBox(1,0,0,3,ph,C.Accent) end
        draw.SimpleText(text,"SB_MenuBody",13,ph/2,accent and C.Accent or C.Text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    b.DoClick=function() PlayUI() if fn then fn() end end
    return b
end
local function Toggle(parent,title,convar,x,y)
    local cv=GetConVar(convar)
    local b=Button(parent,title.." : "..((cv and cv:GetBool()) and "ON" or "OFF"),x,y,300,30,function()
        local c=GetConVar(convar) if not c then return end
        RunConsoleCommand(convar,c:GetBool() and "0" or "1")
        timer.Simple(.05,function() if IsValid(b) then local n=GetConVar(convar) b:SetText("") b.SBState=n and n:GetBool() end end)
        AddLog("SETTING TOGGLED // "..convar,"SETTING")
    end,false)
    b.Paint=function(self,w,h)
        local c=GetConVar(convar) local on=c and c:GetBool()
        draw.RoundedBox(3,0,0,w,h,self:IsHovered() and Color(25,50,62) or C.PanelAlt)
        surface.SetDrawColor(C.Line) surface.DrawOutlinedRect(0,0,w,h,1)
        draw.SimpleText(title.." : "..(on and "ON" or "OFF"),"SB_MenuBody",12,h/2,on and C.Green or C.Muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
end

function SB.OpenMenu()
    if IsValid(SB.Frame) then SB.Frame:Remove() end
    local frame=vgui.Create("DFrame") SB.Frame=frame
    frame:SetSize(900,590) frame:Center() frame:SetTitle("") frame:MakePopup() frame:SetSizable(false)
    frame.Paint=function(self,w,h)
        draw.RoundedBox(5,0,0,w,h,C.Background)
        surface.SetDrawColor(C.Line) surface.DrawOutlinedRect(0,0,w,h,1)
        draw.SimpleText("SOURCEBOX","SB_MenuTitle",22,18,C.Accent)
        draw.SimpleText("CONTROL INTERFACE // VERSION "..SB.Version,"SB_MenuSmall",24,49,C.Muted)
        surface.SetDrawColor(C.Line) surface.DrawLine(190,75,190,h-18)
    end
    local close=vgui.Create("DButton",frame) close:SetPos(858,12) close:SetSize(28,26) close:SetText("×")
    close:SetFont("SB_MenuHeading") close:SetTextColor(C.Text) close.Paint=function() end close.DoClick=function() frame:Close() end

    local nav=vgui.Create("DPanel",frame) nav:SetPos(12,82) nav:SetSize(166,490) nav.Paint=function(_,w,h) draw.RoundedBox(3,0,0,w,h,C.Panel) end
    local body=vgui.Create("DPanel",frame) body:SetPos(205,82) body:SetSize(680,490) body.Paint=function(_,w,h) draw.RoundedBox(3,0,0,w,h,C.Panel) end
    local function Clear() for _,child in ipairs(body:GetChildren()) do child:Remove() end end
    local function Page(name)
        Clear()
        if name=="OVERVIEW" then
            Label(body,"LOCAL INSTANCE / READY",22,18,620,28,"SB_MenuHeading",C.Green)
            Label(body,"Fan-made SourceBox entity controller inspired by INTERLOPER.",22,48,630,28,"SB_MenuBody",C.Muted)
            local count=0 for _,e in ipairs(ents.FindByClass(SB.EntityClass)) do if IsValid(e) then count=count+1 end end
            Label(body,"WORLD ENTITIES: "..count,22,92,600,26,"SB_MenuHeading",C.Accent)
            Button(body,"CREATE SOURCEBOX",22,136,198,42,function() SB.SendAction(SB.Actions.Spawn) end,true)
            Button(body,"TOGGLE PULL",232,136,198,42,function() SB.SendAction(SB.Actions.TogglePull) end)
            Button(body,"REMOVE MY SOURCEBOX",442,136,218,42,function() SB.SendAction(SB.Actions.RemoveOwned) end)
            Button(body,"RESONANCE PULSE",22,188,198,38,function() SB.SendAction(SB.Actions.Pulse) end)
            Label(body,"Aim at the cube and press E to toggle PULL.",22,254,620,24,"SB_MenuBody",C.Muted)
            Label(body,"Glitch visuals intensify as you approach or interact with SourceBox.",22,292,620,44,"SB_MenuBody",C.Muted)
        elseif name=="CONTROL" then
            Label(body,"ENTITY CONTROL",22,18,620,28,"SB_MenuHeading",C.Accent)
            Button(body,"SPAWN SOURCEBOX",22,62,260,38,function() SB.SendAction(SB.Actions.Spawn) end,true)
            Button(body,"TOGGLE PULL ON TARGET",22,108,260,38,function() SB.SendAction(SB.Actions.TogglePull) end)
            Button(body,"REMOVE OWNED ENTITY",22,154,260,38,function() SB.SendAction(SB.Actions.RemoveOwned) end)
            Button(body,"RESONANCE PULSE",22,200,260,38,function() SB.SendAction(SB.Actions.Pulse) end)
            Button(body,"TOGGLE VOID OVERLAY",22,246,260,38,function()
                local cv=GetConVar("sb_cl_void_overlay") RunConsoleCommand("sb_cl_void_overlay",cv and cv:GetBool() and "0" or "1")
            end)
            Label(body,"Server permissions and cooldowns are enforced by the addon.",22,310,620,36,"SB_MenuBody",C.Muted)
        elseif name=="VISUALS" then
            Label(body,"CLIENT VISUAL SETTINGS",22,18,620,28,"SB_MenuHeading",C.Accent)
            Toggle(body,"Dynamic glow","sb_cl_glow",22,60)
            Toggle(body,"Orbit markers","sb_cl_orbit_markers",22,100)
            Toggle(body,"Fake crash visuals","sb_cl_fake_crash",22,140)
            Toggle(body,"Proximity fps_max adjustment","sb_cl_proximity_fps",22,180)
            Toggle(body,"Void overlay","sb_cl_void_overlay",22,220)
            Toggle(body,"UI sounds","sb_cl_ui_sounds",22,260)
            Label(body,"Glitch intensity (0.25–1.5)",22,316,300,24,"SB_MenuBody",C.Text)
            local slider=vgui.Create("DNumSlider",body) slider:SetPos(22,340) slider:SetSize(560,42)
            slider:SetText("") slider:SetMin(0.25) slider:SetMax(1.5) slider:SetDecimals(2)
            slider:SetConVar("sb_cl_glitch_intensity")
        elseif name=="EVENT LOG" then
            Label(body,"LOCAL EVENT LOG",22,18,620,28,"SB_MenuHeading",C.Accent)
            local list=vgui.Create("DListView",body) list:SetPos(22,54) list:SetSize(638,410)
            list:AddColumn("TIME"):SetFixedWidth(85) list:AddColumn("TYPE"):SetFixedWidth(90) list:AddColumn("EVENT")
            for _,entry in ipairs(SB.ClientLog) do list:AddLine(entry.time,entry.kind,entry.message) end
        end
    end
    local pages={"OVERVIEW","CONTROL","VISUALS","EVENT LOG"}
    for i,name in ipairs(pages) do
        Button(nav,name,8,10+(i-1)*42,150,34,function() Page(name) end,i==1)
    end
    Label(nav,"STATUS: ONLINE",12,410,145,20,"SB_MenuSmall",C.Green)
    Label(nav,"MODE: SANDBOX ENTITY",12,432,145,20,"SB_MenuSmall",C.Muted)
    Page("OVERVIEW")
    AddLog("CONTROL INTERFACE OPENED","INFO")
end

concommand.Add("sourcebox",function() SB.OpenMenu() end)
concommand.Add("sourcebox_spawn",function() SB.SendAction(SB.Actions.Spawn) end)
concommand.Add("sourcebox_pull",function() SB.SendAction(SB.Actions.TogglePull) end)
concommand.Add("sourcebox_remove",function() SB.SendAction(SB.Actions.RemoveOwned) end)
concommand.Add("sourcebox_pulse",function() SB.SendAction(SB.Actions.Pulse) end)
concommand.Add("sourcebox_void",function()
    local cv=GetConVar("sb_cl_void_overlay") if cv then RunConsoleCommand("sb_cl_void_overlay",cv:GetBool() and "0" or "1") end
end)
hook.Add("PopulateToolMenu","SourceBox_UtilitiesMenu",function()
    spawnmenu.AddToolMenuOption("Utilities","User","SourceBoxControl","SourceBox","","",function(panel)
        panel:ClearControls() panel:Help("SOURCEBOX // ENTITY CONTROL")
        panel:Button("Open control interface","sourcebox")
        panel:Button("Spawn SourceBox","sourcebox_spawn")
        panel:Button("Toggle PULL","sourcebox_pull")
        panel:Button("Remove my SourceBox","sourcebox_remove")
        panel:Button("Resonance pulse","sourcebox_pulse")
        panel:Button("Toggle Void overlay","sourcebox_void")
    end)
end)
AddLog("CLIENT CORE INITIALIZED","OK")
print("[SOURCEBOX] Client interface loaded. Type sourcebox to open.")
