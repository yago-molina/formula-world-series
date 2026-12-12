local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local TextChatService=game:GetService("TextChatService")
local Config=require(RS.FWS.Config)
local Tracks=require(RS.FWS.Tracks)
local V=require(script.Parent.VehicleService)
local TrackService=require(script.Parent.TrackService)
local Admin=require(script.Parent.AdminConfig)
local remotes=Instance.new("Folder"); remotes.Name="Remotes"; remotes.Parent=RS.FWS
local function remote(name)
    local r=Instance.new("RemoteEvent"); r.Name=name; r.Parent=remotes; return r
end
local Input,Command,Snapshot,Notice,Flight,Build=remote("Input"),remote("Command"),remote("Snapshot"),remote("Notice"),remote("Flight"),remote("Build")
local session={kind="PRACTICE",phase="RUNNING",flag="GREEN",laps=Config.DefaultLaps,lights=0,message="Practice open",started=workspace:GetServerTimeNow()}
local track=TrackService.load("harbor"); session.laps=track.def.laps
local studioHost=nil; local groupOwners={}; local engineers={}; local flight={}; local btools={}; local frozen={}; local lastCommand={}; local lastBuild={}
local audit={}
local buildFolder=Instance.new("Folder"); buildFolder.Name="FWSBuild"; buildFolder.Parent=workspace
local function uid(player) return player.UserId end
local function owner(player)
    if game.CreatorType==Enum.CreatorType.User and game.CreatorId~=0 and game.CreatorId==uid(player) then return true end
    if game.CreatorType==Enum.CreatorType.Group and groupOwners[uid(player)] then return true end
    return RunService:IsStudio() and game.CreatorId==0 and Admin.AllowStudioHost and studioHost==uid(player)
end
local function role(player)
    if owner(player) then return "OWNER" end
    if Admin.Admins[uid(player)] then return "ADMIN" end
    if Admin.RaceDirectors[uid(player)] then return "DIRECTOR" end
    if Admin.Stewards[uid(player)] then return "STEWARD" end
    if engineers[uid(player)] then return "ENGINEER" end
    return "DRIVER"
end
local function isAdmin(player) local r=role(player); return r=="OWNER" or r=="ADMIN" end
local function isDirector(player) local r=role(player); return r=="OWNER" or r=="ADMIN" or r=="DIRECTOR" end
local function canSteward(player) return isDirector(player) or role(player)=="STEWARD" end
local function notify(p,msg) Notice:FireClient(p,msg) end
local function log(p,cmd)
    table.insert(audit,1,{by=p and p.Name or "SYSTEM",action=cmd,time=os.date("!%H:%M:%S")})
    if #audit>30 then table.remove(audit) end
end
local function playerBy(s)
    if not s then return nil end
    if s=="me" then return nil end
    local lower=string.lower(s)
    for _,p in ipairs(Players:GetPlayers()) do if string.lower(p.Name)==lower or tostring(p.UserId)==s then return p end end
    local hit=nil
    for _,p in ipairs(Players:GetPlayers()) do
        if string.sub(string.lower(p.Name),1,#lower)==lower then if hit then return nil end; hit=p end
    end
    return hit
end
local function root(p) return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function stopFly(p)
    local f=flight[uid(p)]; flight[uid(p)]=nil
    if f and f.root and f.root.Parent then f.root.Anchored=f.original end
end
local function addPlayer(p)
    if studioHost==nil then studioHost=uid(p) end
    if game.CreatorType==Enum.CreatorType.Group and game.CreatorId~=0 then
        task.spawn(function()
            local ok,rank=pcall(p.GetRankInGroup,p,game.CreatorId)
            if ok and rank==255 then groupOwners[uid(p)]=true end
        end)
    end
    p.CharacterAdded:Connect(function(char)
        V.remove(p); stopFly(p); frozen[uid(p)]=nil
        local hrp=char:WaitForChild("HumanoidRootPart",8)
        if hrp and not V.cars[uid(p)] then hrp.CFrame=CFrame.new(track.spawn) end
    end)
end
Players.PlayerAdded:Connect(addPlayer)
for _,p in ipairs(Players:GetPlayers()) do addPlayer(p) end
Players.PlayerRemoving:Connect(function(p)
    V.remove(p); stopFly(p); engineers[uid(p)]=nil; btools[uid(p)]=nil; frozen[uid(p)]=nil; groupOwners[uid(p)]=nil; lastCommand[uid(p)]=nil; lastBuild[uid(p)]=nil
    for id,target in pairs(engineers) do if target==uid(p) then engineers[id]=nil end end
end)
local function setFlag(flag)
    session.flag=flag
    session.message=({GREEN="Green flag",YELLOW="Yellow flag — slow down",RED="Red flag — stop",SC="Safety car speed restriction",VSC="Virtual safety car — slow down",CHEQUERED="Session complete"})[flag]
end
local function resetSession(kind,laps)
    session.kind=kind; session.laps=laps or track.def.laps; session.phase=kind=="RACE" and "GRID" or "RUNNING"
    session.started=workspace:GetServerTimeNow(); session.lights=0; session.goAt=nil; session.countAt=nil
    session.flag="GREEN"; session.message=kind=="RACE" and "Grid formation" or kind.." open"
    TrackService.lights(track,0)
    local list=V.rank({kind="QUALIFY"},track)
    for i,c in ipairs(list) do c.slot=i; c.model:SetAttribute("Slot",i); c.disqualified=false; V.place(c,track,i,true) end
end
local function allowTarget(actor,target)
    return target==actor or owner(actor) or not (owner(target) or isAdmin(target))
end
local function command(p,raw)
    if type(raw)~="string" or #raw>160 then return end
    local now=workspace:GetServerTimeNow()
    if now-(lastCommand[uid(p)] or 0)<0.16 then return end
    lastCommand[uid(p)]=now
    local words=string.split(raw," "); local args={}
    for _,w in ipairs(words) do if w~="" then table.insert(args,w) end end
    if string.lower(args[1] or "")=="/fws" then table.remove(args,1) end
    local cmd=string.lower(args[1] or "")
    local c=V.cars[uid(p)]
    local function target(at)
        local v=args[at or 2]
        return v=="me" and p or playerBy(v)
    end
    local function result(ok,msg)
        notify(p,msg or (ok and "OK" or "Not permitted")); return ok
    end
    if cmd=="help" then
        return result(true,"spawn [1-11], delete, reset, autogear on/off, assist on/off, camera. Admin: session, start, flag, track, penalty, dq, engineer, grid, fly, btools, tp, bring, freeze, unfreeze, kick, respawn")
    elseif cmd=="spawn" then
        if role(p)=="ENGINEER" then return result(false,"Engineers cannot drive until reassigned") end
        if session.kind=="RACE" and session.phase~="GRID" then return result(false,"Race entry closed") end
        if frozen[uid(p)] then return result(false,"Driver frozen") end
        stopFly(p)
        local team=tonumber(args[2]); if args[2] and (not team or team%1~=0 or team<1 or team>11) then return result(false,"Team 1–11") end
        local ok,msg=V.spawn(p,track,team,args[3]=="sim"); return result(ok,msg)
    elseif cmd=="delete" then
        if args[2] and isDirector(p) then
            local t=target(); if not t then return result(false,"Player not found") end
            V.remove(t); log(p,"delete "..t.Name); return result(true,"Car removed")
        end
        return result(V.remove(p),"Car removed")
    elseif cmd=="reset" then
        if not c then return result(false,"No car") end
        if session.kind=="RACE" and session.phase=="RUNNING" then return result(false,"Reset disabled in race; contact Race Control") end
        V.place(c,track,c.slot,true); return result(true,"Car reset")
    elseif cmd=="ers" then
        if not c then return result(false,"Spawn a car first") end
        local mode=args[2]
        if mode~="save" and mode~="balanced" and mode~="attack" then return result(false,"ERS: save / balanced / attack") end
        c.energy.mode=mode
        return
    elseif cmd=="autogear" or cmd=="assist" then
        if not c then return result(false,"Spawn a car first") end
        if args[2]~="on" and args[2]~="off" then return result(false,"Choose on/off") end
        if cmd=="autogear" then c.autoGear=args[2]=="on" else c.assist=args[2]=="on" end
        return result(true,cmd.." "..args[2])
    elseif cmd=="gear" then
        V.shift(p,tonumber(args[2])); return
    elseif cmd=="role" then return result(true,role(p))
    end
    if cmd=="penalty" or cmd=="dq" or cmd=="invalidate" or cmd=="clearpenalty" then
        if not canSteward(p) then return result(false,"Race Control only") end
        local t=target(); local tc=t and V.cars[uid(t)]
        if not tc then return result(false,"Driver not found") end
        if cmd=="penalty" then
            local seconds=tonumber(args[3]); if seconds~=5 and seconds~=10 then return result(false,"Penalty must be 5 or 10 seconds") end
            tc.penalty+=seconds; session.message=("Car %02d: +%ds penalty"):format(tc.slot,seconds)
        elseif cmd=="dq" then tc.disqualified=true; session.message=("Car %02d: disqualified"):format(tc.slot)
        elseif cmd=="invalidate" then tc.valid=false; session.message=("Car %02d: lap invalidated"):format(tc.slot)
        else tc.penalty=0; tc.disqualified=false; session.message=("Car %02d: penalty cleared"):format(tc.slot) end
        log(p,cmd.." "..t.Name); return result(true,session.message)
    end
    if cmd=="session" or cmd=="start" or cmd=="flag" or cmd=="track" or cmd=="grid" or cmd=="engineer" or cmd=="spawnfor" or cmd=="end" then
        if not isDirector(p) then return result(false,"Race Director only") end
        if cmd=="session" then
            local kind=string.upper(args[2] or "")
            if kind~="PRACTICE" and kind~="QUALIFY" and kind~="RACE" then return result(false,"practice / qualify / race") end
            local laps=tonumber(args[3]) or track.def.laps
            if laps%1~=0 or laps<1 or laps>100 then return result(false,"Laps 1–100") end
            resetSession(kind,laps)
        elseif cmd=="start" then
            if session.kind~="RACE" or session.phase~="GRID" then return result(false,"Create race session first") end
            session.phase="COUNTDOWN"; session.countAt=now; session.goAt=now+5+math.random(1,3); session.lights=0; session.message="Start procedure"
        elseif cmd=="flag" then
            local flag=string.upper(args[2] or "")
            if not ({GREEN=true,YELLOW=true,RED=true,SC=true,VSC=true})[flag] then return result(false,"green/yellow/red/sc/vsc") end
            if session.phase=="COUNTDOWN" and flag=="RED" then session.phase="GRID"; session.countAt=nil; session.goAt=nil; session.lights=0; TrackService.lights(track,0) end
            setFlag(flag)
        elseif cmd=="track" then
            local id=string.lower(args[2] or "")
            if not Tracks.get(id) then return result(false,"harbor / summit / speedway") end
            V.clear(); track=TrackService.load(id); resetSession("PRACTICE")
            for _,player in ipairs(Players:GetPlayers()) do local r=root(player); if r then r.CFrame=CFrame.new(track.spawn) end end
        elseif cmd=="grid" then
            if session.kind~="RACE" or session.phase~="GRID" then return result(false,"Grid phase only") end
            local t=target(); local slot=tonumber(args[3]); local tc=t and V.cars[uid(t)]
            if not tc or not slot or slot%1~=0 or slot<1 or slot>22 then return result(false,"grid player 1–22") end
            local old=tc.slot
            for _,other in pairs(V.cars) do if other~=tc and other.slot==slot then other.slot=old; other.model:SetAttribute("Slot",old); V.place(other,track,old,true) end end
            tc.slot=slot; tc.model:SetAttribute("Slot",slot); V.place(tc,track,slot,true)
        elseif cmd=="engineer" then
            local t=target(); local pilot=playerBy(args[3])
            if not t or (not pilot and args[3]~="off") then return result(false,"engineer player pilot|off") end
            if pilot then V.remove(t); engineers[uid(t)]=uid(pilot) else engineers[uid(t)]=nil end
            notify(t,pilot and ("Assigned engineer for "..pilot.Name) or "Engineer assignment removed")
        elseif cmd=="spawnfor" then
            local t=target(); if not t then return result(false,"Player not found") end
            if session.kind=="RACE" and session.phase~="GRID" then return result(false,"Race entry closed") end
            if frozen[uid(t)] or role(t)=="ENGINEER" then return result(false,"Driver unavailable") end
            local index=tonumber(args[3]); if index and (index%1~=0 or index<1 or index>11) then return result(false,"Team 1–11") end
            stopFly(t); local ok,msg=V.spawn(t,track,index); if not ok then return result(false,msg) end
        else
            session.phase="ENDED"; session.countAt=nil; session.goAt=nil; session.lights=0; TrackService.lights(track,0); setFlag("CHEQUERED")
        end
        log(p,cmd.." "..(args[2] or "")); return result(true,session.message)
    end
    if not isAdmin(p) then return result(false,"Unknown command or restricted") end
    if cmd=="fly" then
        if flight[uid(p)] then stopFly(p); return result(true,"Fly disabled") end
        V.remove(p); local r=root(p); if not r then return result(false,"Character unavailable") end
        if frozen[uid(p)] then return result(false,"Unfreeze first") end
        flight[uid(p)]={root=r,original=r.Anchored,dir=Vector3.zero,last=now}; r.Anchored=true; log(p,"fly"); return result(true,"Fly: WASD + Space/Ctrl")
    elseif cmd=="btools" then
        if not Admin.EnableBtools or not owner(p) then return result(false,"Owner only") end
        btools[uid(p)]=not btools[uid(p)]; log(p,"btools"); return result(true,btools[uid(p)] and "Btools enabled" or "Btools disabled")
    elseif cmd=="kick" or cmd=="bring" or cmd=="tp" or cmd=="freeze" or cmd=="unfreeze" or cmd=="respawn" then
        local t=target(); if not t or not allowTarget(p,t) then return result(false,"Target unavailable / protected") end
        if cmd=="kick" then if t==p then return result(false,"Cannot kick yourself") end; t:Kick("Removed by Formula World Series administration")
        elseif cmd=="respawn" then V.remove(t); stopFly(t); t:LoadCharacter()
        elseif cmd=="freeze" then
            V.remove(t); stopFly(t); local r=root(t); if r then r.Anchored=true; frozen[uid(t)]=true end
        elseif cmd=="unfreeze" then local r=root(t); if r then r.Anchored=false end; frozen[uid(t)]=nil
        else
            local moving=cmd=="bring" and t or p; local destination=cmd=="bring" and p or t
            V.remove(moving); stopFly(moving); local r,d=root(moving),root(destination)
            local dc=V.cars[uid(destination)]
            if r and (d or dc) then r.CFrame=CFrame.new((dc and dc.position or d.Position)+Vector3.new(0,5,4)) end
        end
        log(p,cmd.." "..t.Name); return result(true,cmd.." OK")
    end
    return result(false,"Unknown command. Use /fws help")
end
Command.OnServerEvent:Connect(command)
Input.OnServerEvent:Connect(V.input)
local textCommand=Instance.new("TextChatCommand"); textCommand.Name="FWSCommand"; textCommand.PrimaryAlias="/fws"; textCommand.Parent=TextChatService
textCommand.Triggered:Connect(function(source,raw)
    local p=source and Players:GetPlayerByUserId(source.UserId)
    if p then command(p,raw) end
end)
Flight.OnServerEvent:Connect(function(p,dir)
    local f=flight[uid(p)]
    if not f or not isAdmin(p) or typeof(dir)~="Vector3" then return end
    local m=dir.Magnitude; if m~=m or m==math.huge then return end
    f.dir=m>1 and dir.Unit or dir; f.last=workspace:GetServerTimeNow()
end)
Build.OnServerEvent:Connect(function(p,action,position,selected)
    if not owner(p) or not Admin.EnableBtools or not btools[uid(p)] then return end
    local now=workspace:GetServerTimeNow(); if now-(lastBuild[uid(p)] or 0)<0.2 then return end
    lastBuild[uid(p)]=now
    local r=root(p); if not r or typeof(position)~="Vector3" then return end
    local d=(position-r.Position).Magnitude; if d~=d or d>300 or math.abs(position.Y)>500 then return end
    if action=="add" and #buildFolder:GetChildren()<150 then
        local part=Instance.new("Part"); part.Name="AdminBlock"; part.Anchored=true; part.Size=Vector3.new(8,4,8); part.CFrame=CFrame.new(position+Vector3.new(0,2,0)); part.Color=Color3.fromRGB(98,111,128); part.Parent=buildFolder
        log(p,"btools add")
    elseif typeof(selected)=="Instance" and selected:IsA("BasePart") and selected.Parent==buildFolder and (selected.Position-r.Position).Magnitude<=300 then
        if action=="delete" then selected:Destroy(); log(p,"btools delete")
        elseif action=="move" then selected.Position=position+Vector3.new(0,2,0); log(p,"btools move") end
    end
end)
local stepAccumulator,snapshotAccumulator=0,0
local function sendSnapshots()
    local ranked=V.rank(session,track)
    local ranking={}
    local leader=ranked[1]
    for i,c in ipairs(ranked) do
        local gap=0
        if leader and c~=leader then
            if session.kind=="RACE" then
                if c.finished and leader.finished then gap=(c.finishTime+c.penalty)-(leader.finishTime+leader.penalty)
                else gap=math.max(0,((leader.laps-c.laps)*track.total+leader.progress-c.progress)/math.max(leader.speed*Config.StudsPerMeter/3.6,10)) end
            elseif c.best>0 and leader.best>0 then gap=c.best-leader.best end
        end
        ranking[i]={id=uid(c.player),name=c.player.Name,slot=c.slot,team=c.team.short,speed=math.round(c.speed),gear=c.gear,color=c.team.color,laps=c.laps,best=c.best,gap=gap,compound=c.compound,penalty=c.penalty,dq=c.disqualified==true,finished=c.finished,progress=c.progress/track.total}
    end
    local points={}
    for i=1,#track.points,math.max(1,math.floor(#track.points/75)) do table.insert(points,track.points[i]) end
    for _,p in ipairs(Players:GetPlayers()) do
        local private=V.cars[uid(p)]
        local assigned=engineers[uid(p)]
        Snapshot:FireClient(p,{version=Config.Version,session=session,track=track.def.id,trackName=track.def.name,role=role(p),ranking=ranking,map=points,
            me=V.telemetry(private),engineer=assigned and V.telemetry(V.cars[assigned]) or nil,fly=flight[uid(p)]~=nil,btools=btools[uid(p)]==true,
            audit=canSteward(p) and audit or nil})
    end
end
RunService.Heartbeat:Connect(function(dt)
    local now=workspace:GetServerTimeNow()
    if session.phase=="COUNTDOWN" then
        local count=math.clamp(math.floor(now-session.countAt)+1,1,5)
        if count~=session.lights then session.lights=count; TrackService.lights(track,count) end
        if now>=session.goAt then
            session.phase="RUNNING"; session.started=now; session.lights=0; session.goAt=nil; session.countAt=nil; TrackService.lights(track,0); setFlag("GREEN")
        end
    end
    for id,f in pairs(flight) do
        if not f.root.Parent then flight[id]=nil
        elseif now-f.last<0.35 then
            local nextPos=f.root.Position+f.dir*80*math.min(dt,0.05)
            if nextPos.Y>-100 and nextPos.Y<1000 and math.abs(nextPos.X)<10000 and math.abs(nextPos.Z)<10000 then f.root.CFrame=CFrame.new(nextPos)*f.root.CFrame.Rotation end
        end
    end
    stepAccumulator=math.min(stepAccumulator+dt,0.15)
    while stepAccumulator>=1/Config.StepHz do
        V.step(track,session,1/Config.StepHz); stepAccumulator-=1/Config.StepHz
    end
    if session.kind=="RACE" and session.phase=="RUNNING" then
        local any=false; local all=true
        for _,c in pairs(V.cars) do any=true; if not c.finished and not c.disqualified then all=false end end
        if any and all then session.phase="ENDED"; setFlag("CHEQUERED") end
    end
    snapshotAccumulator+=dt
    if snapshotAccumulator>=1/Config.SnapshotHz then snapshotAccumulator=0; sendSnapshots() end
end)
print("[FWS] v"..Config.Version.." ready. Test circuits loaded; /fws help")
