-- Client-only visual renderer. The server still owns car positions, timing and physics.
-- 2026 F1 CAR by Abu Saif (CC BY 4.0), adapted for FWS. See assets/LICENSE.md.
local AssetService=game:GetService("AssetService")
local EncodingService=game:GetService("EncodingService")
local RunService=game:GetService("RunService")
local Data=require(script.Parent.CarAssetData)
local lightweight=require(script.Parent.LightweightCar)
local Renderer={status="loading",error=nil}
local templates={};local retained={};local active={}
local function decode(s)
 return EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(s)),Enum.CompressionAlgorithm.Zstd)
end
local skins={}
local function texture(code)
 local bytes=decode(Data.skins[code]);local n=Data.atlasSize
 assert(buffer.len(bytes)==n*n*4,"atlas length mismatch")
 local ok,image=pcall(function()
  local i=AssetService:CreateEditableImage({Size=Vector2.new(n,n)})
  assert(i,"EditableImage memory budget unavailable");i:WritePixelsBuffer(Vector2.zero,Vector2.new(n,n),bytes);return i
 end)
 if ok then
  table.insert(retained,image)
  skins[code]=Content.fromObject(image)
  return skins[code],bytes
 end
 skins[code]=false
 warn("[FWS] EditableImage unavailable; using baked vertex colors instead: "..tostring(image))
 return nil,bytes
end
local function buildMesh(g,textureContent,pixels)
 local mesh=AssetService:CreateEditableMesh()
 assert(mesh,"EditableMesh memory budget unavailable")
 table.insert(retained,mesh)
 local vertices=decode(g.v);local faces=decode(g.f)
 assert(buffer.len(vertices)==g.vertices*13 and buffer.len(faces)==g.triangles*6,"mesh buffer mismatch")
 local ids,uvs,colors={},{},{}
 local colorCache={}
 local normals={}
 local min=Vector3.new(1000000,1000000,1000000)
 local max=Vector3.new(-1000000,-1000000,-1000000)
 for i=0,g.vertices-1 do
  local off=i*13
  local p=Vector3.new(buffer.readi16(vertices,off)/1000,buffer.readi16(vertices,off+2)/1000,buffer.readi16(vertices,off+4)/1000)
  local u=buffer.readu16(vertices,off+6)/65535;local v=buffer.readu16(vertices,off+8)/65535
  local normal=Vector3.new(buffer.readi8(vertices,off+10),buffer.readi8(vertices,off+11),buffer.readi8(vertices,off+12))
  normals[i+1]=mesh:AddNormal(normal.Unit)
  local id=mesh:AddVertex(p);ids[i+1]=id;uvs[i+1]=mesh:AddUV(Vector2.new(u,v))
  min=Vector3.new(math.min(min.X,p.X),math.min(min.Y,p.Y),math.min(min.Z,p.Z))
  max=Vector3.new(math.max(max.X,p.X),math.max(max.Y,p.Y),math.max(max.Z,p.Z))
  if not textureContent then
   local n=Data.atlasSize;local x=math.clamp(math.floor(u*n),0,n-1);local y=math.clamp(math.floor(v*n),0,n-1);local q=(y*n+x)*4
   local r,green,b=buffer.readu8(pixels,q),buffer.readu8(pixels,q+1),buffer.readu8(pixels,q+2)
   if g.name=="paint" or g.name=="front_aero" then
    local light=math.max(r,green,b)
    r,green,b=light,light,light
   end
   local key=r*65536+green*256+b
   if not colorCache[key] then colorCache[key]=mesh:AddColor(Color3.fromRGB(r,green,b),1) end
   colors[i+1]=colorCache[key]
  end
 end
 for i=0,g.triangles-1 do
  local off=i*6;local a,b,c=buffer.readu16(faces,off)+1,buffer.readu16(faces,off+2)+1,buffer.readu16(faces,off+4)+1
  local f=mesh:AddTriangle(ids[a],ids[b],ids[c])
  mesh:SetFaceNormals(f,{normals[a],normals[b],normals[c]})
  mesh:SetFaceUVs(f,{uvs[a],uvs[b],uvs[c]})
  if not textureContent then mesh:SetFaceColors(f,{colors[a],colors[b],colors[c]}) end
  if i%700==0 then task.wait() end
 end
 mesh:RemoveUnused()
 local part=AssetService:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic})
 part.Name=g.name;local size=max-min
 part.Size=Vector3.new(math.max(0.02,size.X),math.max(0.02,size.Y),math.max(0.02,size.Z))
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=true;pcall(function() part.DoubleSided=true end)
 part.Color=Color3.new(1,1,1);part.Material=Enum.Material.SmoothPlastic
 if textureContent then part.TextureContent=textureContent end
 return {part=part,center=Vector3.new(table.unpack(g.center)),name=g.name}
end
local function remove(model)
 local record=active[model]
 if record then record.connection:Disconnect();if record.spare then record.spare:Destroy() end;record.folder:Destroy();active[model]=nil end
end
local function attach(model,folder)
 if model:GetAttribute("ImportedVisual")==true or not model.PrimaryPart or active[model] then return end
 local localFolder=Instance.new("Folder");localFolder.Name="Visual_"..model.Name
 local parts={}
 local code=model:GetAttribute("TeamCode") or "APX"
 if Renderer.status=="ready" and skins.APX and skins[code]==nil and Data.skins[code] then
  texture(code)
 end
 for _,entry in ipairs(Renderer.status=="ready" and templates or {}) do
  local p=entry.part:Clone()
  p.CFrame=model.PrimaryPart.CFrame*CFrame.new(entry.center)
  if skins[code] then
   p.TextureContent=skins[code]
  elseif entry.name=="paint" or entry.name=="front_aero" then
   p.TextureContent=Content.none
   p.Color=model:GetAttribute("TeamColor") or Color3.fromRGB(235,42,60)
  end
  p.Parent=localFolder;table.insert(parts,{p=p,center=entry.center,name=entry.name})
 end
 local spare
 if #parts==0 then
  spare=lightweight(model:GetAttribute("TeamColor") or Color3.new(1,1,1))
  spare:PivotTo(model.PrimaryPart.CFrame)
  spare.Parent=localFolder
 end
 localFolder.Parent=folder
 active[model]={folder=localFolder,spare=spare,parts=parts,cf=model.PrimaryPart.CFrame,last=model.PrimaryPart.Position,spin=0,steer=0,aero=0}
 -- Only hide the fallback after every replacement mesh is actually present.
 local function hide(p)
  if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end
 end
 active[model].connection=model.DescendantAdded:Connect(hide)
 for _,p in ipairs(model:GetDescendants()) do hide(p) end
end
function Renderer.pose(model)
 local record=active[model]
 return record and record.cf or model.PrimaryPart.CFrame
end
function Renderer.start()
  task.spawn(function()
   local ok,err=pcall(function()
    local tc,pixels=texture("APX")
    for _,g in ipairs(Data.groups) do table.insert(templates,buildMesh(g,tc,pixels)) end
   end)
   if not ok then
    Renderer.status="failed";Renderer.error=tostring(err)
    for _,t in ipairs(templates) do t.part:Destroy() end
    for _,r in ipairs(retained) do pcall(function() r:Destroy() end) end
    warn("[FWS] Automatic car visual unavailable. Enable Mesh / Image APIs in Studio Security, or use assets/2026/FWS26.glb. "..tostring(err))
    table.clear(templates)
    table.clear(retained)
   else
    Renderer.status="ready"
    print("[FWS] Optimized textured car loaded locally: "..Data.triangles.." triangles.")
   end
  end)
  local folder=Instance.new("Folder");folder.Name="FWSClientVisuals";folder.Parent=workspace
  local scan=1
  RunService.RenderStepped:Connect(function(dt)
   scan+=dt
   if scan>0.2 then
    scan=0;local cars=workspace:FindFirstChild("FWSCars")
    if cars then for _,model in ipairs(cars:GetChildren()) do if model:IsA("Model") then attach(model,folder) end end end
   end
   for model,r in pairs(active) do
    if not model.Parent or not model.PrimaryPart then remove(model);continue end
    if r.spare and Renderer.status=="ready" then
     remove(model)
     attach(model,folder)
     continue
    end
    local target=model.PrimaryPart.CFrame
    local cam=workspace.CurrentCamera
    local visible=not cam or (cam.CFrame.Position-target.Position).Magnitude<1250
    if r.visible~=visible then
     r.visible=visible
     if r.spare then r.spare.Parent=visible and r.folder or nil end
     for _,part in ipairs(r.parts) do part.p.LocalTransparencyModifier=visible and 0 or 1 end
    end
    if not visible then r.last=target.Position;r.cf=target;continue end
    local distance=(target.Position-r.last).Magnitude;r.last=target.Position
    if distance>80 then r.cf=target else r.cf=r.cf:Lerp(target,1-math.exp(-dt*24)) end
    if r.spare then r.spare:PivotTo(r.cf);continue end
    if distance<80 then r.spin=(r.spin-distance/1.164)%(math.pi*2) end
    r.steer+=(math.clamp(model:GetAttribute("Steer") or 0,-1,1)-r.steer)*math.min(1,dt*12)
    r.aero+=((model:GetAttribute("Aero")==true and 1 or 0)-r.aero)*math.min(1,dt*8)
    for _,p in ipairs(r.parts) do
     local rotation=CFrame.identity
     if string.find(p.name,"wheel_",1,true) then
      local front=p.name=="wheel_FL" or p.name=="wheel_FR"
      rotation=CFrame.Angles(0,front and -r.steer*0.36 or 0,0)*CFrame.Angles(r.spin,0,0)
     elseif p.name=="front_aero" then rotation=CFrame.Angles(r.aero*0.07,0,0)
     elseif p.name=="rear_aero" then rotation=CFrame.Angles(r.aero*0.30,0,0) end
     p.p.CFrame=r.cf*CFrame.new(p.center)*rotation
    end
   end
  end)
end
return Renderer
