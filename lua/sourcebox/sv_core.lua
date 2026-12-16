if not SERVER then return end
local CLASS=SB.EntityClass

CreateConVar("sb_enabled","1",FCVAR_ARCHIVE,"Enable SourceBox.")
CreateConVar("sb_allow_spawn","1",FCVAR_ARCHIVE,"Allow spawning SourceBox.")
CreateConVar("sb_allow_remove","1",FCVAR_ARCHIVE,"Allow removing owned SourceBox.")
CreateConVar("sb_admin_only","0",FCVAR_ARCHIVE,"Restrict SourceBox to admins.")
CreateConVar("sb_use_distance","500",FCVAR_ARCHIVE,"Interaction range.",100,1200)
CreateConVar("sb_action_cooldown","0.45",FCVAR_ARCHIVE,"Action cooldown.",0.1,3)
CreateConVar("sb_possession_illusion","1",FCVAR_ARCHIVE,"Enable short non-lethal single-player control illusion.")

util.AddNetworkString(SB.Network.Action)
util.AddNetworkString(SB.Network.Result)
util.AddNetworkString(SB.Network.PulseFX)
util.AddNetworkString("sb_horror_impact")
util.AddNetworkString("sb_fps_drop_illusion")
util.AddNetworkString("sb_adaptation_event")

local nextAction,nextPulse={},{}
local adaptation=setmetatable({},{__mode="k"})
local phases={{0,"DORMANT","SIGNAL DETECTED"},{3,"OBSERVATION","IT KNOWS YOU ARE HERE"},{7,"INTERFERENCE","YOUR MOVEMENT IS BEING RECORDED"},{12,"CRITICAL","THE SIGNAL IS LEARNING"}}

local function SendAdaptation(ply,score,force)
    if not IsValid(ply) then return end
    local st=adaptation[ply] or {score=0,phase=1}
    adaptation[ply]=st
    local phase=1
    for i,p in ipairs(phases) do if score>=p[1] then phase=i end end
    st.score=math.max(st.score or 0,score)
    if force or phase~=st.phase then
        st.phase=phase
        net.Start("sb_adaptation_event")
        net.WriteUInt(phase,3) net.WriteString(ply:Nick()) net.WriteString(phases[phase][3])
        net.Send(ply)
    end
end

local function CanUse(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false,"INVALID PLAYER" end
    if not GetConVar("sb_enabled"):GetBool() then return false,"SOURCEBOX IS DISABLED" end
    if GetConVar("sb_admin_only"):GetBool() and not ply:IsAdmin() then return false,"ADMIN ONLY" end
    return true
end
local function Result(ply,ok,msg,ent)
    if not IsValid(ply) then return end
    net.Start(SB.Network.Result)
    net.WriteBool(ok==true) net.WriteString(string.sub(tostring(msg or ""),1,180))
    net.WriteUInt(IsValid(ent) and math.min(ent:EntIndex(),65535) or 0,16)
    net.WriteBool(IsValid(ent) and ent:GetPullMode() or false)
    net.Send(ply)
end
local function FindTarget(ply)
    local range=GetConVar("sb_use_distance"):GetFloat()
    local tr=ply:GetEyeTrace()
    if tr and IsValid(tr.Entity) and tr.Entity:GetClass()==CLASS and ply:GetPos():DistToSqr(tr.Entity:GetPos())<=range^2 then return tr.Entity end
    local nearest,dist
    for _,ent in ipairs(ents.FindInSphere(ply:GetPos(),range)) do
        if IsValid(ent) and ent:GetClass()==CLASS then
            local d=ply:GetPos():DistToSqr(ent:GetPos())
            if not dist or d<dist then nearest,dist=ent,d end
        end
    end
    return nearest
end

local function SpawnBox(ply)
    local ok,why=CanUse(ply) if not ok then return false,why end
    if not GetConVar("sb_allow_spawn"):GetBool() then return false,"SPAWNING DISABLED" end
    if ply.CheckLimit and not ply:CheckLimit("sents") then return false,"SOURCEBOX LIMIT REACHED" end
    if hook.Run("PlayerSpawnSENT",ply,CLASS)==false then return false,"SPAWNING BLOCKED" end
    local tr=ply:GetEyeTrace()
    local pos=tr and tr.Hit and not tr.HitSky and tr.HitPos+tr.HitNormal*34 or ply:GetPos()+Vector(0,0,40)+ply:GetAimVector()*110
    if not util.IsInWorld(pos) then return false,"INVALID SPAWN POSITION" end
    local ent=ents.Create(CLASS) if not IsValid(ent) then return false,"COULD NOT CREATE SOURCEBOX" end
    ent:SetPos(pos) ent:SetAngles(Angle(0,ply:EyeAngles().y,0)) ent:SetCreator(ply) ent:SetOwner(ply)
    ent:Spawn() ent:Activate()
    if not IsValid(ent) then return false,"INITIALIZATION FAILED" end
    if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
    if ply.AddCount then ply:AddCount("sents",ent) end
    if ply.AddCleanup then ply:AddCleanup("sents",ent) end
    undo.Create("SourceBox") undo.AddEntity(ent) undo.SetPlayer(ply) undo.Finish()
    return true,"SOURCEBOX CREATED",ent
end
local function TogglePull(ply)
    local ok,why=CanUse(ply) if not ok then return false,why end
    local ent=FindTarget(ply) if not IsValid(ent) then return false,"NO SOURCEBOX IN RANGE" end
    local state=not ent:GetPullMode()
    if state then ent:SetPullPhase(math.max(0,CurTime()-ent:GetSpawnTime()))
    else ent:SetSpawnTime(CurTime()-ent:GetPullPhase()) end
    ent:SetPullMode(state) ent:EmitSound("buttons/button17.wav",65,state and 92 or 112,.55)
    return true,state and "PULL MODE ENGAGED" or "PULL MODE RELEASED",ent
end
local function Pulse(ply)
    local ok,why=CanUse(ply) if not ok then return false,why end
    local ent=FindTarget(ply) if not IsValid(ent) then return false,"NO SOURCEBOX IN RANGE" end
    if (nextPulse[ply] or 0)>CurTime() then return false,"RESONANCE CORE RECHARGING" end
    nextPulse[ply]=CurTime()+5
    local origin,radius=ent:GetPos(),260
    for _,target in ipairs(ents.FindInSphere(origin,radius)) do
        if IsValid(target) and target~=ent and target:GetClass()~=CLASS and not target:IsPlayer() and not target:IsNPC() then
            local phys=target:GetPhysicsObject()
            if IsValid(phys) and phys:IsMotionEnabled() then
                local off=target:WorldSpaceCenter()-origin local d=math.max(off:Length(),1)
                if d<=radius then local f=1-d/radius local impulse=off:GetNormalized()*math.min(42000*f,18000) impulse.z=impulse.z+6500*f phys:ApplyForceCenter(impulse) end
            end
        end
    end
    net.Start(SB.Network.PulseFX) net.WriteVector(origin) net.Broadcast()
    ent:EmitSound("ambient/machines/teleport3.wav",72,105,.65)
    return true,"RESONANCE PULSE RELEASED",ent
end
local function RemoveOwned(ply)
    local ok,why=CanUse(ply) if not ok then return false,why end
    if not GetConVar("sb_allow_remove"):GetBool() then return false,"REMOVAL DISABLED" end
    local ent=FindTarget(ply) if not IsValid(ent) then return false,"NO SOURCEBOX IN RANGE" end
    local owner=ent:GetCreator()
    if ent.CPPIGetOwner then local cp=ent:CPPIGetOwner() if IsValid(cp) then owner=cp end end
    if owner~=ply and not ply:IsAdmin() then return false,"YOU CAN ONLY REMOVE YOUR OWN SOURCEBOX" end
    ent:Remove() return true,"SOURCEBOX REMOVED"
end

local function FindSafePosition(ply)
    local mins,maxs=ply:GetHull()
    local classes={"info_player_start","info_player_deathmatch","info_player_counterterrorist","info_player_terrorist","info_player_combine","info_player_rebel"}
    local candidates={}
    for _,class in ipairs(classes) do
        for _,spawn in ipairs(ents.FindByClass(class)) do
            if IsValid(spawn) and util.IsInWorld(spawn:GetPos()) then
                local base=spawn:GetPos() candidates[#candidates+1]=base
                for i=1,5 do local a=math.rad(math.random(0,359)) local r=math.random(72,220) candidates[#candidates+1]=base+Vector(math.cos(a)*r,math.sin(a)*r,0) end
            end
        end
    end
    if #candidates==0 then
        local base=ply:GetPos()
        for i=1,24 do local a=math.rad(math.random(0,359)) local r=math.random(256,900) candidates[#candidates+1]=base+Vector(math.cos(a)*r,math.sin(a)*r,0) end
    end
    for i=#candidates,2,-1 do local j=math.random(i) candidates[i],candidates[j]=candidates[j],candidates[i] end
    for _,candidate in ipairs(candidates) do
        local ground=util.TraceLine({start=candidate+Vector(0,0,48),endpos=candidate-Vector(0,0,160),filter=ply,mask=MASK_PLAYERSOLID})
        if ground.Hit and not ground.HitSky and not ground.StartSolid then
            local dest=ground.HitPos-Vector(0,0,mins.z)+Vector(0,0,2)
            if util.IsInWorld(dest) then
                local hull=util.TraceHull({start=dest,endpos=dest,mins=mins,maxs=maxs,filter=ply,mask=MASK_PLAYERSOLID})
                if not hull.Hit and not hull.StartSolid and not hull.AllSolid then return dest end
            end
        end
    end
end

local possession=setmetatable({},{__mode="k"})
local function StartPossession(ply)
    if not GetConVar("sb_possession_illusion"):GetBool() or not game.SinglePlayer() or not IsValid(ply) or not ply:Alive() or possession[ply] then return end
    local id="SourceBox_Possession_"..ply:UserID() possession[ply]=id
    ply:ChatPrint("[SourceBox] SIGNAL OVERRIDE: "..ply:Nick().." — temporary control interference.")
    local step=0
    timer.Create(id,.8,7,function()
        if not IsValid(ply) or not ply:Alive() then timer.Remove(id) possession[ply]=nil return end
        step=step+1
        local yaw=ply:EyeAngles().y+math.random(-55,55)
        ply:SetEyeAngles(Angle(math.Clamp(ply:EyeAngles().p+math.random(-8,8),-35,35),yaw,0))
        if ply:OnGround() and (step==2 or step==5) then ply:SetVelocity(Vector(0,0,145))
        else local a=Angle(0,yaw,0) local v=a:Forward()*math.random(35,75)+a:Right()*math.random(-45,45) v.z=0 ply:SetVelocity(v) end
        if step==7 then ply:ChatPrint("[SourceBox] SIGNAL RESTORED: control returned to "..ply:Nick()..".") possession[ply]=nil end
    end)
end

local nextImpact=setmetatable({},{__mode="k"})
hook.Add("EntityTakeDamage","SourceBox_HorrorBulletImpact",function(target,dmg)
    if not IsValid(target) or target:GetClass()~=CLASS or not dmg:IsDamageType(DMG_BULLET) then return end
    local attacker=dmg:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then
        local inf=dmg:GetInflictor() if IsValid(inf) and inf.GetOwner then attacker=inf:GetOwner() end
    end
    if not IsValid(attacker) or not attacker:IsPlayer() or not attacker:Alive() then return end
    if (nextImpact[attacker] or 0)>CurTime() then return end
    nextImpact[attacker]=CurTime()+5
    local st=adaptation[attacker] or {score=0,phase=1} adaptation[attacker]=st
    st.score=math.min(15,(st.score or 0)+3) SendAdaptation(attacker,st.score,true)
    StartPossession(attacker)
    local destination=FindSafePosition(attacker)
    if destination then
        attacker:SetVelocity(-attacker:GetVelocity()) attacker:SetPos(destination)
        attacker:ScreenFade(SCREENFADE.IN,Color(120,210,235,190),.18,.45)
        attacker:EmitSound("ambient/machines/teleport3.wav",78,105,.8)
    else attacker:ChatPrint("[SourceBox] Не удалось найти безопасную точку телепортации.") end
    net.Start("sb_fps_drop_illusion") net.WriteFloat(3.5) net.Send(attacker)
    net.Start("sb_horror_impact") net.Send(attacker)
end)

local scanAt=0
hook.Add("Think","SourceBox_AdaptiveObservation",function()
    if CurTime()<scanAt then return end scanAt=CurTime()+.6
    local boxes=ents.FindByClass(CLASS) if #boxes==0 then return end
    for _,ply in ipairs(player.GetAll()) do
        if ply:Alive() then
            local nearest,dist
            for _,box in ipairs(boxes) do if IsValid(box) then local d=ply:GetPos():DistToSqr(box:GetPos()) if not dist or d<dist then nearest,dist=box,d end end end
            if IsValid(nearest) and dist<=1100^2 then
                local st=adaptation[ply] or {score=0,phase=1,nextObserve=0} adaptation[ply]=st
                if CurTime()>=(st.nextObserve or 0) then
                    local tr=ply:GetEyeTrace()
                    if tr and tr.Entity==nearest then st.score=math.min(15,st.score+1)
                    elseif dist<300^2 then st.score=math.min(15,st.score+.5) end
                    st.nextObserve=CurTime()+3 SendAdaptation(ply,st.score,false)
                end
            end
        end
    end
end)

net.Receive(SB.Network.Action,function(_,ply)
    local action=net.ReadUInt(3) local now=CurTime()
    if (nextAction[ply] or 0)>now then Result(ply,false,"PLEASE WAIT BEFORE USING SOURCEBOX AGAIN") return end
    nextAction[ply]=now+GetConVar("sb_action_cooldown"):GetFloat()
    local ok,msg,ent
    if action==SB.Actions.Spawn then ok,msg,ent=SpawnBox(ply)
    elseif action==SB.Actions.TogglePull then ok,msg,ent=TogglePull(ply)
    elseif action==SB.Actions.RemoveOwned then ok,msg,ent=RemoveOwned(ply)
    elseif action==SB.Actions.Pulse then ok,msg,ent=Pulse(ply)
    else ok,msg=false,"UNKNOWN SOURCEBOX ACTION" end
    Result(ply,ok,msg,ent)
end)

hook.Add("PlayerSpawnSENT","SourceBox_ServerSpawnPolicy",function(ply,class)
    if class~=CLASS then return end
    if not GetConVar("sb_enabled"):GetBool() or not GetConVar("sb_allow_spawn"):GetBool() then return false end
    if GetConVar("sb_admin_only"):GetBool() and not ply:IsAdmin() then return false end
end)
hook.Add("PlayerSpawnedSENT","SourceBox_RecordOwner",function(ply,class,ent)
    if class~=CLASS or not IsValid(ent) then return end
    ent:SetCreator(ply) ent:SetOwner(ply) if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
end)
hook.Add("PlayerDisconnected","SourceBox_ClearCooldown",function(ply)
    nextAction[ply]=nil nextPulse[ply]=nil adaptation[ply]=nil
    if possession[ply] then timer.Remove(possession[ply]) end possession[ply]=nil
end)
print("[SOURCEBOX] Server core loaded. Version "..tostring(SB.Version))
