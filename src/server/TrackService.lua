local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Tracks=require(ReplicatedStorage.FWS.Tracks)
local TrackService={}
local function part(parent,name,size,cf,color,material,collide)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=material
    p.Anchored=true; p.CanCollide=collide~=false; p.CanTouch=false; p.CastShadow=false
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
    return p
end
function TrackService.load(id)
    local def=Tracks.get(id) or Tracks[1]
    local old=workspace:FindFirstChild("FWSTrack"); if old then old:Destroy() end
    local folder=Instance.new("Folder"); folder.Name="FWSTrack"; folder.Parent=workspace
    -- Leave any Studio objects untouched; generated test tracks rise above the default baseplate.
    local track=Tracks.build(def)
    part(folder,"Grass",Vector3.new(3300,1,3300),CFrame.new(300,-0.85,-350),Color3.fromRGB(62,91,58),Enum.Material.Grass)
    local road=Instance.new("Folder"); road.Name="Road"; road.Parent=folder
    local sides=Instance.new("Folder"); sides.Name="Kerbs"; sides.Parent=folder
    for i,a in ipairs(track.points) do
        local b=track.points[i%#track.points+1]; local mid=(a+b)/2
        local direction=(b-a).Unit; local side=direction:Cross(Vector3.yAxis)
        local distance=(b-a).Magnitude
        local cf=CFrame.lookAt(mid+Vector3.new(0,0.1,0),mid+Vector3.new(0,0.1,0)+direction)
        part(road,"Asphalt",Vector3.new(def.width,0.5,distance+3),cf,Color3.fromRGB(45,49,53),Enum.Material.Asphalt)
        for _,sign in ipairs({-1,1}) do
            local edge=mid+side*(def.width/2-0.7)*sign+Vector3.new(0,0.39,0)
            local edgeCF=CFrame.lookAt(edge,edge+direction)
            part(sides,"Edge",Vector3.new(0.5,0.08,distance+2),edgeCF,Color3.fromRGB(235,235,238),Enum.Material.SmoothPlastic,false)
            local kerb=edge+side*sign*1.7
            part(sides,"Kerb",Vector3.new(2.2,0.15,distance+1),CFrame.lookAt(kerb,kerb+direction),i%2==0 and Color3.fromRGB(217,52,61) or Color3.fromRGB(225,225,225),Enum.Material.SmoothPlastic,false)
        end
    end
    local start,forward=Tracks.at(track,0); local right=forward:Cross(Vector3.yAxis)
    for i=0,15 do
        local pos=start+right*((i-7.5)*def.width/16)+Vector3.new(0,0.42,0)
        part(folder,"FinishLine",Vector3.new(def.width/16,0.09,3),CFrame.lookAt(pos,pos+forward),i%2==0 and Color3.new(1,1,1) or Color3.fromRGB(25,25,25),Enum.Material.SmoothPlastic,false)
    end
    for slot=1,22 do
        local p,d=Tracks.at(track,track.total-35-math.floor((slot-1)/2)*27)
        p+=d:Cross(Vector3.yAxis)*(slot%2==0 and 10 or -10)+Vector3.new(0,0.43,0)
        part(folder,"Grid_"..slot,Vector3.new(8,0.07,15),CFrame.lookAt(p,p+d),Color3.fromRGB(155,160,165),Enum.Material.SmoothPlastic,false).Transparency=0.65
    end
    local deck=start+right*(def.width/2+25)+Vector3.new(0,0.1,0)
    part(folder,"PitWall",Vector3.new(9,1,155),CFrame.lookAt(deck,deck+forward),Color3.fromRGB(90,99,108),Enum.Material.Concrete)
    local spawn=Instance.new("SpawnLocation"); spawn.Name="PaddockSpawn"; spawn.Size=Vector3.new(12,1,12); spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.CFrame=CFrame.new(deck+Vector3.new(0,2,0)); spawn.Parent=folder
    track.spawn=spawn.Position+Vector3.new(0,4,0)
    -- overhead start lights
    local gantry=start+Vector3.new(0,22,0)
    part(folder,"Gantry",Vector3.new(def.width+8,2,2),CFrame.lookAt(gantry,gantry+forward),Color3.fromRGB(30,35,40),Enum.Material.Metal)
    track.lights={}
    for i=1,5 do
        local p=gantry+right*((i-3)*5)+Vector3.new(0,-1.9,0)
        local light=part(folder,"Light_"..i,Vector3.new(2.4,2.4,1.5),CFrame.lookAt(p,p+forward),Color3.fromRGB(43,49,54),Enum.Material.SmoothPlastic,false)
        track.lights[i]=light
    end
    return track
end
function TrackService.lights(track,count)
    for i,p in ipairs(track.lights) do p.Color=i<=count and Color3.fromRGB(255,28,42) or Color3.fromRGB(38,43,49); p.Material=i<=count and Enum.Material.Neon or Enum.Material.SmoothPlastic end
end
return TrackService
