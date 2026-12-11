local RS=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local Tracks=require(RS.FWS.Tracks)
local S={}
local palette={asphalt=Color3.fromRGB(54,57,61),grass=Color3.fromRGB(71,100,59),white=Color3.fromRGB(226,229,229),red=Color3.fromRGB(189,43,51),steel=Color3.fromRGB(133,143,153),dark=Color3.fromRGB(26,32,40),lime=Color3.fromRGB(179,243,61)}
local function part(parent,name,size,cf,color,material,collide,shape)
 local p=Instance.new(shape or "Part"); p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true
 p.Color=color;p.Material=material;p.CanCollide=collide~=false;p.CanTouch=false;p.CanQuery=collide~=false;p.CastShadow=false
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function section(parent,name,a,b,width,height,y,color,material,collide)
 local delta=b-a;local mid=(a+b)/2+Vector3.new(0,y,0)
 if delta.Magnitude<0.01 then return end
 return part(parent,name,Vector3.new(width,height,delta.Magnitude),CFrame.lookAt(mid,mid+delta),color,material,collide)
end
-- Each arbitrary triangle is decomposed into two exact right triangular prisms.
-- World Y is perpendicular to the road surface; the wedge's X is the thickness.
local function triangle(parent,name,a,b,c,thickness,color,material,collision)
 local ab,ac,bc=b-a,c-a,c-b
 local ab2,ac2,bc2=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
 if ab2>ac2 and ab2>bc2 then c,a=a,c elseif ac2>bc2 and ac2>ab2 then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 if bc.Magnitude<0.01 then return end
 local cross=ac:Cross(ab); if cross.Magnitude<0.01 then return end
 local right=cross.Unit;local up=bc:Cross(right).Unit;local back=bc.Unit
 local height=math.abs(ab:Dot(up)); if height<0.01 then return end
 local z1,z2=math.abs(ab:Dot(back)),math.abs(ac:Dot(back))
 if z1>0.01 then part(parent,name,Vector3.new(thickness,height,z1),CFrame.fromMatrix((a+b)/2,right,up,back),color,material,collision,"WedgePart") end
 if z2>0.01 then part(parent,name,Vector3.new(thickness,height,z2),CFrame.fromMatrix((a+c)/2,-right,up,-back),color,material,collision,"WedgePart") end
end
local function ribbon(folder,track,left,right,thick,y,col,mat,collision)
 local height=Vector3.new(0,y,0)
 for i=1,#left do
  local j=i%#left+1
  local a,b,c,d=left[i]+height,right[i]+height,right[j]+height,left[j]+height
  triangle(folder,"Ribbon",a,b,c,thick,col,mat,collision)
  triangle(folder,"Ribbon",a,c,d,thick,col,mat,collision)
 end
end
local function offsetLine(parent,track,offset,width,height,y,color,mat,collision)
 local p=Tracks.ribbon(track,offset)
 for i=1,#p do section(parent,"Line",p[i],p[i%#p+1],width,height,y,color,mat,collision) end
end
local function signage(parent,partObj,text)
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=12;gui.Parent=partObj
 local l=Instance.new("TextLabel");l.Size=UDim2.fromScale(1,1);l.BackgroundTransparency=1;l.Text=text;l.TextScaled=true;l.TextColor3=palette.white;l.Font=Enum.Font.GothamBold;l.Parent=gui
end
local function environment()
 Lighting.ClockTime=14.2;Lighting.Brightness=2;Lighting.Ambient=Color3.fromRGB(105,110,120);Lighting.OutdoorAmbient=Color3.fromRGB(165,171,181)
 local a=Lighting:FindFirstChild("FWSAtmosphere") or Instance.new("Atmosphere");a.Name="FWSAtmosphere";a.Density=0.18;a.Offset=0.1;a.Color=Color3.fromRGB(220,230,242);a.Decay=Color3.fromRGB(142,151,162);a.Parent=Lighting
 local base=workspace:FindFirstChild("Baseplate")
 if base and base:IsA("BasePart") and base.Size.X>=300 and base.Size.Z>=300 and base.Size.Y<=32 then base.Transparency=1;base.CanCollide=false;base.CanQuery=false end
end
function S.load(id)
 local def=Tracks.get(id) or Tracks[1]
 local old=workspace:FindFirstChild("FWSTrack");if old then old:Destroy() end
 environment()
 local folder=Instance.new("Folder");folder.Name="FWSTrack";folder.Parent=workspace
 local ground=Instance.new("Folder");ground.Name="Terrain";ground.Parent=folder
 local track=Tracks.build(def);local minX,maxX,minZ,maxZ=math.huge,-math.huge,math.huge,-math.huge
 for _,p in ipairs(track.points) do minX=math.min(minX,p.X);maxX=math.max(maxX,p.X);minZ=math.min(minZ,p.Z);maxZ=math.max(maxZ,p.Z) end
 -- Small tiles avoid oversized Roblox Parts and cover the complete circuit.
 for x=math.floor((minX-500)/768),math.ceil((maxX+500)/768)-1 do
  for z=math.floor((minZ-500)/768),math.ceil((maxZ+500)/768)-1 do
   part(ground,"Grass",Vector3.new(768,2,768),CFrame.new(x*768+384,-1.12,z*768+384),palette.grass,Enum.Material.Grass)
  end
 end
 local surface=Instance.new("Folder");surface.Name="ContinuousAsphalt";surface.Parent=folder
 local edges=Instance.new("Folder");edges.Name="KerbsAndBoundaries";edges.Parent=folder
 local half=def.width/2;local left,right=Tracks.ribbon(track,-half),Tracks.ribbon(track,half)
 ribbon(surface,track,left,right,0.5,0.1,palette.asphalt,Enum.Material.Asphalt,true)
 for _,sign in ipairs({-1,1}) do
  offsetLine(edges,track,sign*(half-0.65),0.5,0.045,0.375,palette.white,Enum.Material.SmoothPlastic,false)
  local kerb=Tracks.ribbon(track,sign*(half+1.3))
  for i,p in ipairs(kerb) do
   local q=kerb[i%#kerb+1]
   -- Taller kerbs and alternating colors, without asphalt overlap.
   section(edges,"Kerb",p,q,2.9,0.18,0.06,i%2==0 and palette.red or palette.white,Enum.Material.SmoothPlastic,false)
  end
  local rail=Tracks.ribbon(track,sign*(half+32))
  for i=1,#rail,2 do
   local j=(i+1)%#rail+1
   section(edges,"Barrier",rail[i],rail[j],0.8,3.2,1.48,palette.steel,Enum.Material.Metal,true)
  end
 end
 local start,forward=Tracks.at(track,0);local side=forward:Cross(Vector3.yAxis)
 local flat=CFrame.lookAt(start,start+forward)
 -- 22 grid bays sit on the genuinely straight approach to the line.
 for i=0,15 do
  local x=(i-7.5)*def.width/16
  part(folder,"FinishLine",Vector3.new(def.width/16,0.045,3),flat*CFrame.new(x,0.39,0),i%2==0 and palette.white or palette.dark,Enum.Material.SmoothPlastic,false)
 end
 for slot=1,22 do
  local p,d=Tracks.at(track,track.total-35-math.floor((slot-1)/2)*27)
  p+=d:Cross(Vector3.yAxis)*(slot%2==0 and 9 or -9)
  local cf=CFrame.lookAt(p,p+d)
  for _,x in ipairs({-4,4}) do part(folder,"GridSide",Vector3.new(0.35,0.045,8),cf*CFrame.new(x,0.4,0),palette.white,Enum.Material.SmoothPlastic,false) end
  part(folder,"GridBack",Vector3.new(8.3,0.045,0.35),cf*CFrame.new(0,0.4,4),palette.white,Enum.Material.SmoothPlastic,false)
 end
 -- Pit lane / garages make the start area visually recognizable.
 local paddock=Instance.new("Folder");paddock.Name="PitComplex";paddock.Parent=folder
 local pitCenter=start+side*(half+55)+forward*65
 local pitCF=CFrame.lookAt(pitCenter,pitCenter+forward)
 part(paddock,"PitLane",Vector3.new(34,0.4,480),pitCF*CFrame.new(0,0.08,0),Color3.fromRGB(75,80,85),Enum.Material.Asphalt)
 part(paddock,"PitWall",Vector3.new(2.2,3,480),pitCF*CFrame.new(-18,1.5,0),palette.steel,Enum.Material.Concrete)
 part(paddock,"PitStripe",Vector3.new(0.6,0.06,470),pitCF*CFrame.new(9,0.32,0),palette.white,Enum.Material.SmoothPlastic,false)
 for i=1,11 do
  local z=(i-6)*40
  local baseCF=pitCF*CFrame.new(35,0,z)
  part(paddock,"GarageFloor",Vector3.new(32,0.5,36),baseCF*CFrame.new(0,0.1,0),palette.steel,Enum.Material.Concrete)
  part(paddock,"GarageBack",Vector3.new(2,11,36),baseCF*CFrame.new(15,5.5,0),palette.dark,Enum.Material.Concrete)
  for _,dz in ipairs({-17.5,17.5}) do part(paddock,"GarageDivider",Vector3.new(32,11,1),baseCF*CFrame.new(0,5.5,dz),palette.dark,Enum.Material.Concrete) end
  part(paddock,"GarageRoof",Vector3.new(34,1,36),baseCF*CFrame.new(0,11.5,0),palette.steel,Enum.Material.Metal)
  local sign=part(paddock,"GarageSign",Vector3.new(31,2,0.5),baseCF*CFrame.new(0,10.1,-18.1),palette.dark,Enum.Material.SmoothPlastic,false)
  signage(paddock,sign,("FWS  /  %02d"):format(i))
 end
 local spawn=Instance.new("SpawnLocation");spawn.Name="PaddockSpawn";spawn.Size=Vector3.new(12,1,12);spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.CFrame=pitCF*CFrame.new(6,1,190);spawn.Parent=paddock
 track.spawn=spawn.Position+Vector3.new(0,4,0)
 local grand=Instance.new("Folder");grand.Name="Grandstand";grand.Parent=folder
 local grandCF=CFrame.lookAt(start-side*(half+60)+forward*65,start-side*(half+60)+forward*65+forward)
 for step=1,8 do
  part(grand,"StandStep",Vector3.new(5,step*1.6,190),grandCF*CFrame.new(-step*4.7,step*0.8,0),step%2==0 and palette.steel or Color3.fromRGB(77,92,106),Enum.Material.Concrete)
 end
 part(grand,"Roof",Vector3.new(44,1.5,200),grandCF*CFrame.new(-23,19,0),palette.dark,Enum.Material.Metal)
 local gantry=flat*CFrame.new(0,22,0)
 local gan=part(folder,"Gantry",Vector3.new(def.width+10,4,2.2),gantry,palette.dark,Enum.Material.Metal)
 signage(folder,gan,"FORMULA WORLD SERIES")
 for _,x in ipairs({-half-3,half+3}) do part(folder,"GantryPost",Vector3.new(2,23,2),flat*CFrame.new(x,11.5,0),palette.dark,Enum.Material.Metal) end
 track.lights={}
 for i=1,5 do
  local light=part(folder,"Light_"..i,Vector3.new(2.4,2.4,1.5),gantry*CFrame.new((i-3)*5,-3,-1),palette.dark,Enum.Material.SmoothPlastic,false)
  track.lights[i]=light
 end
 return track
end
function S.lights(track,count)
 for i,p in ipairs(track.lights) do p.Color=i<=count and Color3.fromRGB(255,28,42) or palette.dark;p.Material=i<=count and Enum.Material.Neon or Enum.Material.SmoothPlastic end
end
return S
