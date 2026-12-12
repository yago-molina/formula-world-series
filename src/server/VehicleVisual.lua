local ServerStorage=game:GetService("ServerStorage")
local Config=require(game:GetService("ReplicatedStorage").FWS.Config)
local Visual={}
local assetId=require(script.Parent.CarAssetConfig).ModelAssetId
if type(assetId)=="number" and assetId>0 and not ServerStorage:FindFirstChild("FWSCarVisual") then
    task.spawn(function()
        local ok,model=pcall(function() return game:GetService("InsertService"):LoadAsset(assetId) end)
        if not ok then warn("[FWS] Native car load failed: "..tostring(model));return end
        if not model:IsA("Model") or not model:FindFirstChildWhichIsA("BasePart",true) then model:Destroy();return end
        for _,obj in ipairs(model:GetDescendants()) do
            if obj:IsA("LuaSourceContainer") or obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then obj:Destroy() end
        end
        model.Name="FWSCarVisual";model.Parent=ServerStorage
        print("[FWS] Native model imported from asset "..assetId)
    end)
end
local function piece(parent,name,size,cf,color,shape)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
    p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Material=Enum.Material.SmoothPlastic
    p.Color=color; if shape then p.Shape=shape end; p.Parent=parent
    return p
end
function Visual.create(parent,driver,team,slot)
    local car=Instance.new("Model"); car.Name="FWS_"..driver.UserId
    car:SetAttribute("DriverId",driver.UserId); car:SetAttribute("Slot",slot); car:SetAttribute("TeamColor",team.color)
    car:SetAttribute("TeamCode",team.short)
    local root=piece(car,"Chassis",Vector3.new(5,1.2,17),CFrame.new(),Color3.fromRGB(24,27,31)); root.Transparency=1
    car.PrimaryPart=root
    local source=(assetId>0 or Config.UseNativeVisual) and ServerStorage:FindFirstChild("FWSCarVisual")
    if source and source:IsA("Model") and source:FindFirstChildWhichIsA("BasePart",true) then
        local model=source:Clone()
        for _,o in ipairs(model:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("ProximityPrompt") or o:IsA("ClickDetector") then o:Destroy()
            elseif o:IsA("BasePart") then o.Anchored=true; o.CanCollide=false; o.CanTouch=false; o.CanQuery=false; o.Massless=true end
        end
        model.Parent=car
        local _,size=model:GetBoundingBox()
        if math.max(size.X,size.Z)>0 then
            local scale=Config.CarLength/math.max(size.X,size.Z)
            model:ScaleTo(model:GetScale()*scale)
        end
        local center,sz=model:GetBoundingBox()
        local offset=center:ToObjectSpace(model:GetPivot())
        -- Imported model is centered at chassis origin, with wheels resting near track.
        model:PivotTo(CFrame.new(0,sz.Y/2-1.7,0)*CFrame.Angles(0,Config.CarModelYaw,0)*offset)
        for _,p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") and (string.find(string.lower(p.Name),"paint_accent") or string.find(string.lower(p.Name),"paint_secondary")) then p.Color=team.color end
        end
        car:SetAttribute("ImportedVisual",true)
    else
        car:SetAttribute("ImportedVisual",false)
    end
    local mark=Instance.new("BillboardGui"); mark.Name="DriverNumber"; mark.Size=UDim2.fromOffset(110,24); mark.StudsOffset=Vector3.new(0,3.4,0); mark.AlwaysOnTop=false; mark.MaxDistance=300; mark.Parent=root
    local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.Text=("%02d  %s"):format(slot,driver.Name); label.TextColor3=team.color; label.TextStrokeTransparency=0.35; label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Parent=mark
    car.Parent=parent
    return car
end
return Visual
