local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local Config=require(RS.FWS.Config)
local Interface=require(script.Parent.Interface)
local CarRenderer=require(script.Parent.CarRenderer)
CarRenderer.start()
local remotes=RS.FWS:WaitForChild("Remotes")
local player=Players.LocalPlayer
local data=nil;local selected=nil;local view="driver";local cameraMode=1;local cameraCF=nil
local stick=0;local triggerR=0;local triggerL=0;local padBoost=false;local padOvertake=false;local padAero=false
local function send(cmd) remotes.Command:FireServer(cmd) end
local function focused() return UIS:GetFocusedTextBox()~=nil end
local function key(code) return UIS:IsKeyDown(code) and 1 or 0 end
local function gamepadDown(code)
    return UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1,code)
end
local ui
local function select(id) selected=id; if ui then ui.selected=id end; cameraCF=nil end
local function cycle(dir)
    if not data or #data.ranking==0 then return end
    local index=1;for i,r in ipairs(data.ranking) do if r.id==selected then index=i;break end end
    select(data.ranking[(index-1+dir)%#data.ranking+1].id)
end
local function nextCamera() cameraMode=cameraMode%3+1;cameraCF=nil end
ui=Interface.new(send,{view=function(v) view=v;cameraCF=nil end,select=select,cycle=cycle,camera=nextCamera})
remotes.Snapshot.OnClientEvent:Connect(function(d)
    d.visualStatus=CarRenderer.status
    if d.me and CarRenderer.status=="ready" then d.me.imported=true end
    if selected then
        local found=false
        for _,r in ipairs(d.ranking) do if r.id==selected then found=true;break end end
        if not found then select(nil) end
    end
    data=d;ui.update(d)
end)
remotes.Notice.OnClientEvent:Connect(ui.notice)
UIS.InputChanged:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Gamepad1 then
        if input.KeyCode==Enum.KeyCode.Thumbstick1 then stick=math.abs(input.Position.X)>0.1 and input.Position.X or 0
        elseif input.KeyCode==Enum.KeyCode.ButtonR2 then triggerR=math.clamp(input.Position.Z,0,1)
        elseif input.KeyCode==Enum.KeyCode.ButtonL2 then triggerL=math.clamp(input.Position.Z,0,1) end
    end
end)
UIS.GamepadDisconnected:Connect(function() stick=0;triggerR=0;triggerL=0 end)
local mouse=player:GetMouse();local selectedProp=nil
UIS.InputBegan:Connect(function(input,processed)
    if processed or focused() then return end
    local k=input.KeyCode
    if k==Enum.KeyCode.M or k==Enum.KeyCode.DPadRight then ui.page(1);return end
    if k==Enum.KeyCode.DPadLeft then ui.page(-1);return end
    if k==Enum.KeyCode.G or k==Enum.KeyCode.DPadUp then if data and data.me then ui.changeMode() end;return end
    if k==Enum.KeyCode.F2 then ui.toggle("director")
    elseif k==Enum.KeyCode.F3 then ui.toggle("broadcast")
    elseif k==Enum.KeyCode.F4 then ui.toggle("engineer")
    elseif k==Enum.KeyCode.P then ui.togglePaddock()
    elseif k==Enum.KeyCode.V or k==Enum.KeyCode.ButtonR3 then nextCamera()
    elseif k==Enum.KeyCode.LeftBracket then cycle(-1)
    elseif k==Enum.KeyCode.RightBracket then cycle(1)
    elseif k==Enum.KeyCode.Z or k==Enum.KeyCode.ButtonL1 then send("gear -1")
    elseif k==Enum.KeyCode.X or k==Enum.KeyCode.ButtonR1 then send("gear 1") end
    if input.UserInputType==Enum.UserInputType.MouseButton1 and data and data.btools then
        local mode=ui.buildMode; local t=mouse.Target
        if mode=="move" then
            if not selectedProp then
                if t and t.Parent and t.Parent.Name=="FWSBuild" then selectedProp=t;ui.notice("Click destination") end
            else remotes.Build:FireServer("move",mouse.Hit.Position,selectedProp);selectedProp=nil end
        else remotes.Build:FireServer(mode,mouse.Hit.Position,t) end
    end
end)
local function carModel(id)
    local folder=workspace:FindFirstChild("FWSCars")
    return folder and folder:FindFirstChild("FWS_"..tostring(id))
end
local acc=0
RunService.Heartbeat:Connect(function(dt)
    acc+=dt;if acc<1/Config.InputHz then return end;acc=0
    if not data then return end
    local block=focused() or ui.menu.Visible or view~="driver"
    local touch=ui.touch
    if data.me then
        local steer=block and 0 or math.clamp(key(Enum.KeyCode.D)-key(Enum.KeyCode.A)+stick+(touch.right or 0)-(touch.left or 0),-1,1)
        remotes.Input:FireServer({throttle=block and 0 or math.max(key(Enum.KeyCode.W),triggerR,touch.gas or 0),brake=block and 0 or math.max(key(Enum.KeyCode.S),triggerL,touch.brake or 0),
            steer=steer,boost=not block and (touch.boost==1 or key(Enum.KeyCode.E)==1 or gamepadDown(Enum.KeyCode.ButtonX)),
            overtake=not block and (touch.pass==1 or key(Enum.KeyCode.Q)==1 or gamepadDown(Enum.KeyCode.ButtonY)),
            aero=not block and (touch.wing==1 or key(Enum.KeyCode.R)==1 or gamepadDown(Enum.KeyCode.ButtonB))})
    end
    if data.fly then
        local cam=workspace.CurrentCamera
        local dir=Vector3.zero
        if not focused() and cam then
            dir=cam.CFrame.LookVector*(key(Enum.KeyCode.W)-key(Enum.KeyCode.S))+cam.CFrame.RightVector*(key(Enum.KeyCode.D)-key(Enum.KeyCode.A))+Vector3.yAxis*(key(Enum.KeyCode.Space)-key(Enum.KeyCode.LeftControl))
            if dir.Magnitude>1 then dir=dir.Unit end
        end
        remotes.Flight:FireServer(dir)
    end
end)
RunService.RenderStepped:Connect(function(dt)
    local camera=workspace.CurrentCamera
    if not camera then return end
    local id=data and data.me and player.UserId or nil
    if view=="broadcast" and data then id=selected or (data.ranking[1] and data.ranking[1].id)
    elseif view=="engineer" and data and data.engineer then id=data.engineer.id end
    local model=id and carModel(id)
    if model and model.PrimaryPart then
        local cf=CarRenderer.pose(model);local pos=cf.Position;local forward=cf.LookVector
        local desired
        if cameraMode==1 then desired=CFrame.lookAt(pos-forward*23+Vector3.new(0,9,0),pos+forward*12+Vector3.new(0,2,0))
        elseif cameraMode==2 then desired=CFrame.lookAt(pos+Vector3.new(0,3.5,0)-forward*1.2,pos+forward*70+Vector3.new(0,2,0))
        else desired=CFrame.lookAt(pos-forward*40+cf.RightVector*29+Vector3.new(0,28,0),pos+forward*8) end
        camera.CameraType=Enum.CameraType.Scriptable
        cameraCF=cameraMode==3 and cameraCF and cameraCF:Lerp(desired,1-math.exp(-dt*14)) or desired
        camera.CFrame=cameraCF;camera.Focus=CFrame.new(pos);camera.FieldOfView=70
    else
        if camera.CameraType==Enum.CameraType.Scriptable then camera.CameraType=Enum.CameraType.Custom end
        local char=player.Character;local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then camera.CameraSubject=hum end;cameraCF=nil
    end
end)
