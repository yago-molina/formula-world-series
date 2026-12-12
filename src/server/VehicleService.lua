local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Config=require(RS.FWS.Config)
local Tracks=require(RS.FWS.Tracks)
local Energy=require(RS.FWS.Energy)
local Handling=require(RS.FWS.Handling)
local Visual=require(script.Parent.VehicleVisual)
local V={}
V.cars={}
local folder=Instance.new("Folder"); folder.Name="FWSCars"; folder.Parent=workspace
local function now() return workspace:GetServerTimeNow() end
local function heading(d) return math.atan2(-d.X,-d.Z) end
local function forward(yaw) return Vector3.new(-math.sin(yaw),0,-math.cos(yaw)) end
local function restore(c)
    if c.hidden then
        for part,value in pairs(c.hidden) do if part.Parent then part.Transparency=value end end
    end
    if c.avatarRoot and c.avatarRoot.Parent then
        c.avatarRoot.Anchored=c.wasAnchored
        c.avatarRoot.CFrame=CFrame.new(c.exitPos or Vector3.new(0,8,0))
    end
end
function V.remove(player)
    local c=V.cars[player.UserId]
    if not c then return false end
    V.cars[player.UserId]=nil
    restore(c); c.model:Destroy()
    return true
end
function V.clear()
    local list={}
    for _,c in pairs(V.cars) do table.insert(list,c.player) end
    for _,p in ipairs(list) do V.remove(p) end
end
function V.place(c,track,slot,reset)
    local pos,d=Tracks.at(track,track.total-35-math.floor((slot-1)/2)*27)
    local right=d:Cross(Vector3.yAxis)
    c.position=pos+right*(slot%2==0 and 9 or -9)+Vector3.new(0,2.1,0)
    c.yaw=heading(d); c.speed=0; c.steer=0
    c.input={throttle=0,brake=0,steer=0}; c.lastInput=0
    c.progress,c.distance,c.trackSegment=Tracks.project(track,c.position); c.exitPos=track.spawn
    c.model:PivotTo(CFrame.new(c.position)*CFrame.Angles(0,c.yaw,0))
    local number=c.model:FindFirstChild("DriverNumber",true)
    local text=number and number:FindFirstChildWhichIsA("TextLabel")
    if text then text.Text=("%02d  %s"):format(slot,c.player.Name) end
    if reset then
        c.laps=0; c.best=0; c.last=0; c.sectors={0,0,0}; c.bestSectors={0,0,0}
        c.lapStart=nil; c.valid=true; c.verifiedDistance=0; c.sector=3; c.sectorStart=nil
        c.penalty=0; c.disqualified=false; c.finished=false; c.finishTime=nil; c.energy=Energy.new(track.def.recharge)
        c.tyre=100; c.fuel=100; c.gear=1; c.detectionTime=nil
        c.tyreTemp=85; c.compound="M"; c.offTrack=false
    end
end
function V.spawn(player,track,teamIndex,simulation)
    if V.cars[player.UserId] then return false,"Car already spawned" end
    local occupied={}
    for _,c in pairs(V.cars) do occupied[c.slot]=true end
    local slot
    for i=1,Config.GridSize do if not occupied[i] then slot=i; break end end
    if not slot then return false,"Grid full" end
    local char=player.Character; local avatar=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not avatar or not hum or hum.Health<=0 then return false,"Character not ready" end
    local team=Config.Teams[teamIndex or math.ceil(slot/2)]
    if not teamIndex then
        local counts={}
        for _,other in pairs(V.cars) do counts[other.team]=(counts[other.team] or 0)+1 end
        if (counts[team] or 0)>=2 then
            for _,candidate in ipairs(Config.Teams) do if (counts[candidate] or 0)<2 then team=candidate; break end end
        end
    end
    if not team then return false,"Invalid team" end
    local teamUsed=0
    for _,other in pairs(V.cars) do if other.team==team then teamUsed+=1 end end
    if teamUsed>=2 then return false,"Team already has two drivers" end
    local c={player=player,slot=slot,team=team,model=Visual.create(folder,player,team,slot),avatarRoot=avatar,wasAnchored=avatar.Anchored,hidden={},autoGear=not simulation,assist=not simulation,gear=1}
    for _,o in ipairs(char:GetDescendants()) do
        if o:IsA("BasePart") or o:IsA("Decal") then c.hidden[o]=o.Transparency; o.Transparency=1 end
    end
    avatar.Anchored=true; avatar.CFrame=CFrame.new(track.spawn+Vector3.new(0,-25,0))
    V.cars[player.UserId]=c; V.place(c,track,slot,true)
    return true,c.model:GetAttribute("ImportedVisual") and "Car ready" or "Test chassis ready — import FWSCarVisual for full model"
end
function V.input(player,data)
    local c=V.cars[player.UserId]
    if not c or type(data)~="table" then return end
    local t=now(); if t-c.lastInput<0.025 then return end
    local function number(x,min,max)
        if type(x)~="number" or x~=x or math.abs(x)==math.huge then return 0 end
        return math.clamp(x,min,max)
    end
    c.lastInput=t
    c.input={throttle=number(data.throttle,0,1),brake=number(data.brake,0,1),steer=number(data.steer,-1,1),
        boost=data.boost==true,overtake=data.overtake==true,aero=data.aero==true}
end
function V.shift(player,dir)
    local c=V.cars[player.UserId]
    if c and not c.autoGear and (dir==1 or dir==-1) then c.gear=math.clamp(c.gear+dir,1,8) end
end
local function aeroZone(track,progress)
    local f=progress/track.total
    for _,z in ipairs(track.def.aero) do if f>=z[1] and f<=z[2] then return true end end
    return false
end
local function recordSector(c,sector,t)
    if not c.sectorStart then return end
    local value=t-c.sectorStart
    c.sectors[sector]=value
    if c.valid and (c.bestSectors[sector]==0 or value<c.bestSectors[sector]) then c.bestSectors[sector]=value end
    c.sectorStart=t
end
local function timing(c,track,old,new,dist,t,session)
    local total=track.total
    local delta=(new-old+total/2)%total-total/2
    local maxDelta=math.max(18,c.speed*Config.StudsPerMeter/3.6/Config.StepHz*3)
    if math.abs(delta)>maxDelta then c.valid=false; return end
    if dist>track.def.width/2+1.3 then c.valid=false end
    if not c.lapStart then
        if old>total*0.8 and new<total*0.2 and delta>0 then
            c.lapStart=t; c.sectorStart=t; c.valid=dist<=track.def.width/2+1.3; c.verifiedDistance=0; c.sector=1
            Energy.newLap(c.energy)
        end
        return
    end
    c.verifiedDistance=math.max(0,c.verifiedDistance+delta)
    local s=math.min(3,math.floor(new/total*3)+1)
    if c.sector==1 and s==2 and delta>0 then recordSector(c,1,t); c.sector=2
    elseif c.sector==2 and s==3 and delta>0 then
        recordSector(c,2,t); c.sector=3; c.detectionTime=t
        local ahead
        for _,other in pairs(V.cars) do
            if other~=c and other.detectionTime and t-other.detectionTime>=0 and (not ahead or other.detectionTime>ahead) then ahead=other.detectionTime end
        end
        c.energy.nextEligible=ahead~=nil and t-ahead<=1.0
    end
    if old>total*0.8 and new<total*0.2 and delta>0 and c.sector==3 and c.verifiedDistance>=total*0.82 then
        recordSector(c,3,t)
        c.last=t-c.lapStart; c.lastValid=c.valid
        if c.valid and (c.best==0 or c.last<c.best) then c.best=c.last end
        c.laps+=1 -- race distance counts even if a lap time was invalidated
        if session.kind=="RACE" and c.laps>=session.laps then c.finished=true; c.finishTime=t end
        c.lapStart=t; c.sectorStart=t; c.valid=true; c.verifiedDistance=0; c.sector=1
        Energy.newLap(c.energy)
    end
end
function V.step(track,session,dt)
    local t=now()
    for _,c in pairs(V.cars) do
        if c.avatarRoot.Parent==nil or not c.player.Character or c.avatarRoot.Parent~=c.player.Character then V.remove(c.player); continue end
        local input=c.input
        if t-c.lastInput>0.5 then input={throttle=0,brake=0,steer=0} end
        local pos=c.position; local progress,distance=c.progress,c.distance or 0
        local off=distance>track.def.width/2
        local neutral=session.flag=="RED" or session.phase=="GRID" or session.phase=="COUNTDOWN" or session.phase=="ENDED" or c.finished or c.disqualified
        local cap=session.flag=="SC" and 110 or session.flag=="VSC" and 150 or session.flag=="YELLOW" and 180 or Config.MaxSpeed
        if off then cap=math.min(cap,85) end
        local throttle=neutral and 0 or input.throttle
        local brake=neutral and 1 or input.brake
        c.throttle=throttle; c.brake=brake
        c.steer=Handling.steer(c.steer,input.steer,c.speed,c.assist,dt)
        local zone=aeroZone(track,progress)
        c.aero=zone and (input.aero or c.assist) and brake<0.2 and math.abs(c.steer)<0.35 and not neutral and session.flag=="GREEN"
        local deployment=Energy.step(c.energy,dt,c.speed,throttle,brake,input.boost,input.overtake,not zone and session.kind=="RACE",neutral or session.flag~="GREEN")
        -- Longitudinal power model: combined combustion and electrical power, speed-dependent drag.
        local ms=c.speed/3.6
        local availablePower=400+deployment
        local traction=(off and 4.5 or 11.8)*(0.85+c.tyre/100*0.15)
        local accel=math.min(traction,availablePower*1000/(780*math.max(ms,8)))*throttle
        if not c.autoGear then
            local ranges={65,105,145,185,225,265,305,355}
            local target=ranges[c.gear]
            if c.speed>target then accel*=0.05 elseif c.speed<target-90 then accel*=0.6 end
        end
        local drag=(0.00042*ms*ms*(c.aero and 0.67 or 1))+0.22
        local decel=(off and 10 or 17)*brake
        if c.speed>cap then decel+=math.min(15,(c.speed-cap)/8) end
        c.speed=math.clamp(c.speed+(accel-drag-decel)*3.6*dt,0,Config.MaxSpeed)
        if neutral and c.speed<2 then c.speed=0 end
        if c.autoGear then c.gear=Handling.automatic(c.speed,c.gear) end
        -- Bicycle kinematics; yaw rate is constrained by lateral grip.
        local mps=c.speed/3.6; local lateralG=(off and 0.7 or 1.7+math.min(mps/70,2.2))*(c.tyre/100*0.25+0.75)
        local yawRate=math.min(mps/3.6*0.43,lateralG*9.81/math.max(mps,1))
        yawRate*=Handling.grip(c.assist,brake,throttle,c.speed)
        c.yaw-=c.steer*yawRate*dt
        local nextPos=pos+forward(c.yaw)*mps*Config.StudsPerMeter*dt
        local nextProgress,nextDistance,nextSegment=Tracks.project(track,nextPos,c.trackSegment)
        if nextDistance>track.def.width/2+29 then
            -- Return to the nearest track point, never award distance for recovery.
            local p,d=Tracks.at(track,nextProgress); nextPos=p+Vector3.new(0,2.1,0)
            c.yaw=heading(d); c.speed=0; c.valid=false; c.lapStart=nil; c.sectorStart=nil
        end
        -- Server-side proximity collision. No mechanical damage.
        for _,other in pairs(V.cars) do
            if other~=c then
                local separation=nextPos-other.position
                if separation.Magnitude<6.2 and separation.Magnitude>0.01 then
                    nextPos=other.position+separation.Unit*6.2
                    c.speed*=0.55; other.speed*=0.75
                end
            end
        end
        nextProgress,nextDistance,nextSegment=Tracks.project(track,nextPos,nextSegment)
        if session.phase=="RUNNING" and not c.finished and not c.disqualified and session.flag~="RED" then timing(c,track,c.progress,nextProgress,nextDistance,t,session) end
        c.progress=nextProgress; c.distance=nextDistance; c.trackSegment=nextSegment; c.position=nextPos; c.offTrack=nextDistance>track.def.width/2
        c.tyre=math.max(40,c.tyre-(math.abs(c.steer)*c.speed/6000+brake/120+throttle/200)*dt)
        c.fuel=math.max(0,c.fuel-throttle*dt/90)
        if c.fuel==0 then c.speed=math.max(0,c.speed-8*dt) end
        c.tyreTemp+=((75+math.abs(c.steer)*23+brake*17+throttle*8)-c.tyreTemp)*dt*0.12
        c.model:PivotTo(CFrame.new(c.position)*CFrame.Angles(0,c.yaw,0))
        if not c.lastVisualUpdate or t-c.lastVisualUpdate>0.1 then
            c.lastVisualUpdate=t
            c.model:SetAttribute("Steer",c.steer)
            c.model:SetAttribute("Aero",c.aero==true)
        end
    end
end
function V.rank(session,track)
    local list={}
    for _,c in pairs(V.cars) do table.insert(list,c) end
    table.sort(list,function(a,b)
        if a.disqualified~=b.disqualified then return not a.disqualified end
        if session.kind~="RACE" then
            if a.best==b.best then return a.slot<b.slot end
            if a.best==0 then return false elseif b.best==0 then return true end
            return a.best<b.best
        end
        if a.finished and b.finished then return a.finishTime+a.penalty<b.finishTime+b.penalty end
        if a.finished~=b.finished then return a.finished end
        local ap=a.laps*track.total+(a.lapStart and a.progress or a.progress-track.total)
        local bp=b.laps*track.total+(b.lapStart and b.progress or b.progress-track.total)
        if ap==bp then return a.slot<b.slot end
        return ap>bp
    end)
    return list
end
function V.telemetry(c)
    if not c then return nil end
    return {id=c.player.UserId,name=c.player.Name,slot=c.slot,team=c.team.name,color=c.team.color,speed=c.speed,gear=c.gear,energy=c.energy.stored/40,
        ersMode=c.energy.mode,deploy=c.energy.deployment,recharge=c.energy.recovery,harvested=c.energy.harvested,limit=c.energy.limit+(c.energy.eligible and 500 or 0),eligible=c.energy.eligible,aero=c.aero,
        laps=c.laps,best=c.best,last=c.last,lastValid=c.lastValid,lapTime=c.lapStart and now()-c.lapStart or 0,sector=c.sector,sectors=c.sectors,
        tyre=c.tyre,tyreTemp=c.tyreTemp,fuel=c.fuel,compound=c.compound,throttle=c.throttle or 0,brake=c.brake or 0,steer=c.steer,
        offTrack=c.offTrack,valid=c.valid,penalty=c.penalty,finished=c.finished,dq=c.disqualified==true,autoGear=c.autoGear,assist=c.assist,
        imported=c.model:GetAttribute("ImportedVisual")}
end
return V
