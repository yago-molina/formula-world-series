local Players=game:GetService("Players")
local Config=require(game:GetService("ReplicatedStorage").FWS.Config)
local UI={}
local C={bg=Color3.fromRGB(13,18,25),panel=Color3.fromRGB(22,29,39),line=Color3.fromRGB(49,61,74),white=Color3.fromRGB(237,243,248),muted=Color3.fromRGB(147,164,181),lime=Color3.fromRGB(179,243,61),red=Color3.fromRGB(248,79,90),amber=Color3.fromRGB(255,194,66),blue=Color3.fromRGB(84,169,255)}
local function frame(parent,name,size,pos,color,transparency)
    local f=Instance.new("Frame"); f.Name=name; f.Size=size; f.Position=pos or UDim2.new(); f.BackgroundColor3=color or C.panel; f.BackgroundTransparency=transparency or 0; f.BorderSizePixel=0; f.Parent=parent; return f
end
local function corner(obj,r)
    local u=Instance.new("UICorner"); u.CornerRadius=UDim.new(0,r or 8); u.Parent=obj
end
local function label(parent,name,txt,size,pos,fontSize,color,bold,align)
    local l=Instance.new("TextLabel"); l.Name=name; l.Text=txt; l.Size=size; l.Position=pos or UDim2.new(); l.BackgroundTransparency=1; l.TextColor3=color or C.white; l.TextSize=fontSize or 14; l.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; l.TextXAlignment=align or Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd; l.Parent=parent; return l
end
local function panel(parent,name,size,pos)
    local f=frame(parent,name,size,pos,C.bg,0.09); corner(f,9)
    local stroke=Instance.new("UIStroke"); stroke.Color=C.line; stroke.Transparency=0.3; stroke.Thickness=1; stroke.Parent=f
    return f
end
local function button(parent,name,txt,size,pos,callback,accent)
    local b=Instance.new("TextButton"); b.Name=name; b.Text=txt; b.Size=size; b.Position=pos or UDim2.new(); b.BackgroundColor3=accent and C.lime or C.panel; b.TextColor3=accent and C.bg or C.white; b.Font=Enum.Font.GothamBold; b.TextSize=12; b.BorderSizePixel=0; b.AutoButtonColor=true; b.Parent=parent; corner(b,6)
    b.Activated:Connect(callback); return b
end
local function scrolling(parent,name,size,pos)
    local s=Instance.new("ScrollingFrame"); s.Name=name; s.Size=size; s.Position=pos; s.BackgroundTransparency=1; s.BorderSizePixel=0; s.ScrollBarThickness=4; s.ScrollBarImageColor3=C.muted; s.CanvasSize=UDim2.new(); s.AutomaticCanvasSize=Enum.AutomaticSize.Y; s.Parent=parent
    local layout=Instance.new("UIListLayout"); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,3); layout.Parent=s
    return s
end
local function time(v)
    if not v or v<=0 then return "--:--.---" end
    return ("%d:%06.3f"):format(math.floor(v/60),v%60)
end
local function frac(v) return math.clamp(v or 0,0,1) end
local lang="pt"
local words={
    pt={menu="PADDOCK",spawn="ENTRAR NO CARRO",delete="SAIR DO CARRO",reset="RESET",team="EQUIPE",control="DIREÇÃO DE PROVA",engineer="ENGENHEIRO",broadcast="TRANSMISSÃO",speed="VELOCIDADE",energy="ENERGIA",lap="VOLTA",fuel="COMBUSTÍVEL",tyre="PNEUS",practice="TREINO",qualify="CLASSIFICAÇÃO",race="CORRIDA",noCar="Escolha uma equipe ou fique como espectador.",help="WASD • E Boost • Q Overtake • R Aero • Z/X marcha • V câmera",target="Piloto",noAssigned="Nenhum piloto atribuído",settings="ASSISTÊNCIAS"},
    en={menu="PADDOCK",spawn="ENTER CAR",delete="LEAVE CAR",reset="RESET",team="TEAM",control="RACE CONTROL",engineer="ENGINEER",broadcast="BROADCAST",speed="SPEED",energy="ENERGY",lap="LAP",fuel="FUEL",tyre="TYRES",practice="PRACTICE",qualify="QUALIFYING",race="RACE",noCar="Choose a team or watch as spectator.",help="WASD • E Boost • Q Overtake • R Aero • Z/X shift • V camera",target="Driver",noAssigned="No assigned driver",settings="ASSISTS"}
}
local function tr(key) return words[lang][key] or key end
function UI.new(send,actions)
    local self={data=nil,team=1,view="driver",selected=nil,history={},buildMode="add",mapKey=nil,dots={},rows={}}
    local pg=Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui=Instance.new("ScreenGui"); gui.Name="FWSInterface"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=20; gui.Parent=pg
    local root=frame(gui,"Root",UDim2.fromScale(1,1),nil,C.bg,1); self.root=root
    local scale=Instance.new("UIScale"); scale.Parent=root
    local function resize()
        local camera=workspace.CurrentCamera; if not camera then return end
        scale.Scale=math.clamp(math.min(camera.ViewportSize.X/1280,camera.ViewportSize.Y/720),0.65,1.25)
        root.Size=UDim2.fromOffset(camera.ViewportSize.X/scale.Scale,camera.ViewportSize.Y/scale.Scale-36/scale.Scale)
    end
    resize(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
    local head=panel(root,"Header",UDim2.new(1,-28,0,48),UDim2.fromOffset(14,8))
    label(head,"Brand","FWS",UDim2.fromOffset(70,46),UDim2.fromOffset(12,0),25,C.lime,true)
    label(head,"Subtitle","FORMULA WORLD SERIES",UDim2.fromOffset(220,46),UDim2.fromOffset(83,0),12,C.white,true)
    self.status=label(head,"Status","CONNECTING",UDim2.new(1,-620,1,0),UDim2.fromOffset(310,0),13,C.white,true,Enum.TextXAlignment.Center)
    local topButtons=frame(head,"TopButtons",UDim2.fromOffset(304,34),UDim2.new(1,-314,0,7),nil,1)
    self.langBtn=button(topButtons,"Language","PT / EN",UDim2.fromOffset(62,34),UDim2.fromOffset(242,0),function() lang=lang=="pt" and "en" or "pt"; self.refreshLanguage() end)
    self.roleLabel=label(topButtons,"Role","DRIVER",UDim2.fromOffset(93,34),UDim2.fromOffset(0,0),11,C.muted,true,Enum.TextXAlignment.Center)
    self.directorButton=button(topButtons,"Control","CONTROL",UDim2.fromOffset(80,34),UDim2.fromOffset(94,0),function() self.toggle("director") end)
    self.directorButton.Visible=false
    self.broadcastButton=button(topButtons,"Broadcast","TV",UDim2.fromOffset(60,34),UDim2.fromOffset(178,0),function() self.toggle("broadcast"); actions.view(self.view) end)
    local race=panel(root,"RaceMessage",UDim2.fromOffset(470,54),UDim2.new(0.5,-235,0,65))
    self.flag=frame(race,"Flag",UDim2.fromOffset(6,54),nil,C.lime); corner(self.flag,3)
    self.msg=label(race,"Message","Waiting for session",UDim2.new(1,-24,0,30),UDim2.fromOffset(16,2),15,C.white,true)
    self.session=label(race,"Session","",UDim2.new(1,-24,0,18),UDim2.fromOffset(16,31),11,C.muted)
    self.lights=frame(root,"Lights",UDim2.fromOffset(236,42),UDim2.new(0.5,-118,0,130),C.bg,0.12); corner(self.lights,9); self.lights.Visible=false
    self.lightDots={}
    for i=1,5 do local d=frame(self.lights,"Light",UDim2.fromOffset(28,28),UDim2.fromOffset(12+(i-1)*45,7),C.line); corner(d,20); self.lightDots[i]=d end
    -- timing tower
    local tower=panel(root,"TimingTower",UDim2.fromOffset(254,482),UDim2.fromOffset(14,66))
    label(tower,"Title","LIVE TIMING",UDim2.fromOffset(160,34),UDim2.fromOffset(12,0),13,C.lime,true)
    self.towerCount=label(tower,"Count","0 / 22",UDim2.fromOffset(80,34),UDim2.fromOffset(162,0),11,C.muted,true,Enum.TextXAlignment.Right)
    local h=frame(tower,"Columns",UDim2.new(1,-16,0,21),UDim2.fromOffset(8,34),C.panel); corner(h,3)
    label(h,"Col","POS     DRIVER / TEAM          GAP",UDim2.new(1,-8,1,0),UDim2.fromOffset(6,0),10,C.muted,true)
    local list=scrolling(tower,"Drivers",UDim2.new(1,-16,1,-65),UDim2.fromOffset(8,57))
    self.rows={}
    for i=1,22 do
        local row=frame(list,"Driver"..i,UDim2.new(1,-4,0,27),nil,C.panel,0.2); row.LayoutOrder=i; corner(row,4)
        local stripe=frame(row,"Team",UDim2.fromOffset(4,27),nil,C.lime); corner(stripe,2)
        local pos=label(row,"Position",tostring(i),UDim2.fromOffset(26,27),UDim2.fromOffset(8,0),12,C.white,true)
        local name=label(row,"Driver","—",UDim2.fromOffset(111,27),UDim2.fromOffset(34,0),12,C.white,true)
        local gap=label(row,"Gap","—",UDim2.fromOffset(74,27),UDim2.fromOffset(145,0),11,C.muted,false,Enum.TextXAlignment.Right)
        local click=Instance.new("TextButton"); click.BackgroundTransparency=1; click.Text=""; click.Size=UDim2.fromScale(1,1); click.Parent=row
        click.Activated:Connect(function()
            local r=self.data and self.data.ranking[i]; if r then self.selected=r.id; actions.select(r.id); if self.view=="driver" and not self.data.me then self.toggle("broadcast") end end
        end)
        row.Visible=false; self.rows[i]={row=row,stripe=stripe,pos=pos,name=name,gap=gap}
    end
    -- minimap
    local map=panel(root,"Minimap",UDim2.fromOffset(254,136),UDim2.new(0,14,1,-147))
    label(map,"Track","CIRCUIT",UDim2.fromOffset(220,24),UDim2.fromOffset(12,0),11,C.muted,true)
    self.mapArea=frame(map,"MapArea",UDim2.fromOffset(226,100),UDim2.fromOffset(14,27),nil,1)
    local function drawMap(data)
        if self.mapKey~=data.track then
            self.mapKey=data.track; self.mapArea:ClearAllChildren(); self.dots={}
            local minX,maxX,minZ,maxZ=math.huge,-math.huge,math.huge,-math.huge
            for _,p in ipairs(data.map) do minX=math.min(minX,p.X);maxX=math.max(maxX,p.X);minZ=math.min(minZ,p.Z);maxZ=math.max(maxZ,p.Z) end
            local ratio=math.min(206/math.max(1,maxX-minX),82/math.max(1,maxZ-minZ))
            local ox=113-(minX+maxX)/2*ratio; local oz=50-(minZ+maxZ)/2*ratio
            self.mapPoints={}
            for i,p in ipairs(data.map) do self.mapPoints[i]=Vector2.new(ox+p.X*ratio,oz+p.Z*ratio) end
            for i,p in ipairs(self.mapPoints) do
                local q=self.mapPoints[i%#self.mapPoints+1]; local d=q-p; local mid=(p+q)/2
                local seg=frame(self.mapArea,"Route",UDim2.fromOffset(d.Magnitude+1,3),UDim2.fromOffset(mid.X,mid.Y),C.muted); seg.AnchorPoint=Vector2.new(0.5,0.5); seg.Rotation=math.deg(math.atan2(d.Y,d.X)); corner(seg,2)
            end
        end
        local active={}
        for _,r in ipairs(data.ranking) do
            local n=#self.mapPoints; if n==0 then continue end
            local i=math.clamp(math.floor(r.progress*n)+1,1,n); local p=self.mapPoints[i]
            local dot=self.dots[r.id]
            if not dot then dot=frame(self.mapArea,"Car",UDim2.fromOffset(8,8),nil,r.color);dot.AnchorPoint=Vector2.new(0.5,0.5);corner(dot,5);self.dots[r.id]=dot end
            dot.Position=UDim2.fromOffset(p.X,p.Y); dot.BackgroundColor3=r.color; active[r.id]=true
        end
        for id,dot in pairs(self.dots) do if not active[id] then dot:Destroy(); self.dots[id]=nil end end
    end
    -- driver telemetry HUD
    local hud=panel(root,"DriverHUD",UDim2.fromOffset(610,182),UDim2.new(0.5,-305,1,-195));hud.Visible=false
    self.hud=hud
    self.speed=label(hud,"Speed","000",UDim2.fromOffset(155,64),UDim2.fromOffset(15,13),50,C.white,true)
    self.speedUnit=label(hud,"SpeedUnit","KM/H",UDim2.fromOffset(140,18),UDim2.fromOffset(18,71),11,C.muted,true)
    self.gear=label(hud,"Gear","1",UDim2.fromOffset(60,70),UDim2.fromOffset(168,12),52,C.lime,true,Enum.TextXAlignment.Center)
    label(hud,"GearLabel","GEAR",UDim2.fromOffset(60,18),UDim2.fromOffset(168,74),10,C.muted,true,Enum.TextXAlignment.Center)
    self.energy=label(hud,"Energy","ERS 100%",UDim2.fromOffset(230,25),UDim2.fromOffset(245,12),15,C.lime,true)
    local ebar=frame(hud,"EnergyBar",UDim2.fromOffset(340,10),UDim2.fromOffset(245,40),C.line);corner(ebar,5)
    self.energyBar=frame(ebar,"Fill",UDim2.fromScale(1,1),nil,C.lime);corner(self.energyBar,5)
    self.deploy=label(hud,"Deploy","0 kW | 0 kW",UDim2.fromOffset(340,20),UDim2.fromOffset(245,51),11,C.muted)
    self.aero=label(hud,"Aero","AERO OFF",UDim2.fromOffset(108,22),UDim2.fromOffset(245,73),12,C.muted,true)
    self.overtake=label(hud,"Overtake","OVERTAKE",UDim2.fromOffset(115,22),UDim2.fromOffset(361,73),12,C.muted,true)
    self.tyre=label(hud,"Tyre","M 100% • 85°C",UDim2.fromOffset(120,22),UDim2.fromOffset(478,73),11,C.amber,true)
    local divider=frame(hud,"Divider",UDim2.new(1,-28,0,1),UDim2.fromOffset(14,100),C.line)
    self.lap=label(hud,"Lap","LAP 0",UDim2.fromOffset(120,27),UDim2.fromOffset(15,106),14,C.white,true)
    self.lapTime=label(hud,"LapTime","--:--.---",UDim2.fromOffset(156,27),UDim2.fromOffset(137,106),15,C.white,true)
    self.best=label(hud,"Best","BEST --:--.---",UDim2.fromOffset(172,27),UDim2.fromOffset(300,106),12,C.lime,true)
    self.fuel=label(hud,"Fuel","FUEL 100%",UDim2.fromOffset(120,27),UDim2.fromOffset(485,106),11,C.muted,true)
    self.sectors=label(hud,"Sectors","S1 —  S2 —  S3 —",UDim2.fromOffset(336,25),UDim2.fromOffset(15,139),11,C.muted)
    self.valid=label(hud,"Valid","VALID LAP",UDim2.fromOffset(122,25),UDim2.fromOffset(466,139),11,C.lime,true,Enum.TextXAlignment.Right)
    local function inputBar(name,x,color)
        local back=frame(hud,name,UDim2.fromOffset(48,7),UDim2.fromOffset(x,151),C.line);corner(back,4)
        return frame(back,"Fill",UDim2.fromScale(0,1),nil,color)
    end
    self.throttle=inputBar("Throttle",355,C.lime); self.brake=inputBar("Brake",409,C.red)
    -- paddock / car selection and settings
    local menu=panel(root,"Paddock",UDim2.fromOffset(310,265),UDim2.new(1,-324,1,-278))
    self.menu=menu
    self.menuTitle=label(menu,"Title","PADDOCK",UDim2.fromOffset(290,36),UDim2.fromOffset(12,0),16,C.lime,true)
    self.menuText=label(menu,"Description","",UDim2.fromOffset(286,44),UDim2.fromOffset(12,33),12,C.muted);self.menuText.TextWrapped=true;self.menuText.TextTruncate=Enum.TextTruncate.None
    self.teamTitle=label(menu,"Team","TEAM",UDim2.fromOffset(280,22),UDim2.fromOffset(12,80),11,C.muted,true)
    self.teamColor=frame(menu,"TeamColor",UDim2.fromOffset(6,38),UDim2.fromOffset(12,106),Config.Teams[1].color);corner(self.teamColor,3)
    self.teamLabel=label(menu,"TeamName",Config.Teams[1].name,UDim2.fromOffset(192,38),UDim2.fromOffset(24,106),14,C.white,true,Enum.TextXAlignment.Center)
    local function selectTeam(dir) self.team=(self.team-1+dir)%#Config.Teams+1;self.teamLabel.Text=Config.Teams[self.team].name;self.teamColor.BackgroundColor3=Config.Teams[self.team].color end
    button(menu,"PrevTeam","‹",UDim2.fromOffset(36,38),UDim2.fromOffset(219,106),function() selectTeam(-1) end)
    button(menu,"NextTeam","›",UDim2.fromOffset(36,38),UDim2.fromOffset(258,106),function() selectTeam(1) end)
    self.spawn=button(menu,"Spawn","ENTER CAR",UDim2.fromOffset(286,37),UDim2.fromOffset(12,154),function() if self.data and self.data.me then send("delete") else send("spawn "..self.team); actions.view("driver") end end,true)
    self.reset=button(menu,"Reset","RESET",UDim2.fromOffset(89,28),UDim2.fromOffset(12,202),function() send("reset") end)
    self.auto=button(menu,"AutoGear","AUTO",UDim2.fromOffset(89,28),UDim2.fromOffset(110,202),function() if self.data and self.data.me then send("autogear "..(self.data.me.autoGear and "off" or "on")) end end)
    self.assist=button(menu,"Assist","ASSIST",UDim2.fromOffset(89,28),UDim2.fromOffset(209,202),function() if self.data and self.data.me then send("assist "..(self.data.me.assist and "off" or "on")) end end)
    self.help=label(menu,"Help","",UDim2.fromOffset(286,27),UDim2.fromOffset(12,234),10,C.muted);self.help.TextWrapped=true; self.help.TextTruncate=Enum.TextTruncate.None
    -- director commands
    local director=panel(root,"RaceControl",UDim2.fromOffset(348,545),UDim2.new(1,-362,0,66)); director.Visible=false
    self.director=director
    self.controlTitle=label(director,"Title","RACE CONTROL",UDim2.fromOffset(284,38),UDim2.fromOffset(12,0),17,C.lime,true)
    button(director,"Close","×",UDim2.fromOffset(33,28),UDim2.fromOffset(303,6),function() self.toggle("driver") end)
    local sc=scrolling(director,"Content",UDim2.fromOffset(324,491),UDim2.fromOffset(12,43))
    local function group(title,buttons)
        local container=frame(sc,title,UDim2.new(1,-5,0,20+math.ceil(#buttons/3)*35),nil,nil,1)
        label(container,"Title",title,UDim2.new(1,0,0,19),nil,11,C.muted,true)
        for i,b in ipairs(buttons) do button(container,b[1],b[1],UDim2.fromOffset(101,30),UDim2.fromOffset(((i-1)%3)*105,20+math.floor((i-1)/3)*35),function() send(b[2]) end,b[3]) end
    end
    group("SESSION / SESSÃO",{{"PRACTICE","session practice"},{"QUALIFY","session qualify"},{"RACE","session race 10"},{"START","start",true},{"END","end"},{"GRID","session race 10"}})
    group("FLAGS / BANDEIRAS",{{"GREEN","flag green",true},{"YELLOW","flag yellow"},{"RED","flag red"},{"SC","flag sc"},{"VSC","flag vsc"},{"CHEQUERED","end"}})
    group("TEST CIRCUITS",{{"HARBOR","track harbor"},{"SUMMIT","track summit"},{"SPEEDWAY","track speedway"}})
    group("ADMIN",{{"FLY","fly"},{"BTOOLS","btools"},{"HELP","help"}})
    local cmdBox=Instance.new("TextBox");cmdBox.Name="Command";cmdBox.PlaceholderText="penalty Player 5 / engineer A B";cmdBox.Text="";cmdBox.ClearTextOnFocus=false;cmdBox.Size=UDim2.new(1,-5,0,34);cmdBox.BackgroundColor3=C.panel;cmdBox.TextColor3=C.white;cmdBox.PlaceholderColor3=C.muted;cmdBox.Font=Enum.Font.Gotham;cmdBox.TextSize=12;cmdBox.BorderSizePixel=0;cmdBox.Parent=sc;corner(cmdBox,5)
    local function submit() if cmdBox.Text~="" then send(cmdBox.Text);cmdBox.Text="" end end
    cmdBox.FocusLost:Connect(function(enter) if enter then submit() end end)
    button(sc,"Execute","EXECUTE COMMAND",UDim2.new(1,-5,0,32),nil,submit,true)
    self.audit=label(sc,"Audit","AUDIT LOG",UDim2.new(1,-5,0,120),nil,11,C.muted);self.audit.TextWrapped=true;self.audit.TextTruncate=Enum.TextTruncate.None;self.audit.TextYAlignment=Enum.TextYAlignment.Top
    -- engineer
    local eng=panel(root,"Engineer",UDim2.fromOffset(360,375),UDim2.new(1,-374,0,66));eng.Visible=false;self.eng=eng
    self.engTitle=label(eng,"Title","ENGINEER",UDim2.fromOffset(310,40),UDim2.fromOffset(12,0),16,C.lime,true)
    self.engDriver=label(eng,"Driver","No assigned driver",UDim2.fromOffset(336,30),UDim2.fromOffset(12,40),15,C.white,true)
    self.engStats=label(eng,"Stats","—",UDim2.fromOffset(336,78),UDim2.fromOffset(12,76),13,C.white);self.engStats.TextWrapped=true;self.engStats.TextTruncate=Enum.TextTruncate.None
    local graph=frame(eng,"Graph",UDim2.fromOffset(336,112),UDim2.fromOffset(12,162),C.panel,0.2);corner(graph,5)
    self.graphBars={}
    for i=1,56 do
        local speed=frame(graph,"Speed",UDim2.fromOffset(3,0),UDim2.fromOffset((i-1)*6,112),C.blue);speed.AnchorPoint=Vector2.new(0,1)
        local thr=frame(graph,"Throttle",UDim2.fromOffset(2,0),UDim2.fromOffset((i-1)*6+3,112),C.lime);thr.AnchorPoint=Vector2.new(0,1)
        local brk=frame(graph,"Brake",UDim2.fromOffset(2,0),UDim2.fromOffset((i-1)*6+3,0),C.red)
        self.graphBars[i]={speed,thr,brk}
    end
    label(eng,"Legend","SPEED  /  THROTTLE  /  BRAKE",UDim2.fromOffset(336,20),UDim2.fromOffset(12,276),10,C.muted,true)
    self.engLaps=label(eng,"Laps","",UDim2.fromOffset(336,65),UDim2.fromOffset(12,305),12,C.white);self.engLaps.TextWrapped=true;self.engLaps.TextTruncate=Enum.TextTruncate.None
    -- broadcast
    local tv=panel(root,"Broadcast",UDim2.fromOffset(400,91),UDim2.new(0.5,-200,1,-105));tv.Visible=false;self.tv=tv
    self.tvName=label(tv,"Driver","SELECT DRIVER",UDim2.fromOffset(376,27),UDim2.fromOffset(12,6),17,C.white,true)
    self.tvInfo=label(tv,"Info","LIVE",UDim2.fromOffset(376,21),UDim2.fromOffset(12,34),12,C.muted)
    button(tv,"Prev","‹ DRIVER",UDim2.fromOffset(110,27),UDim2.fromOffset(12,58),function() actions.cycle(-1) end)
    button(tv,"Cam","CAMERA",UDim2.fromOffset(110,27),UDim2.fromOffset(145,58),function() actions.camera() end)
    button(tv,"Next","DRIVER ›",UDim2.fromOffset(110,27),UDim2.fromOffset(278,58),function() actions.cycle(1) end)
    self.build=panel(root,"BuildTools",UDim2.fromOffset(308,44),UDim2.new(0.5,-154,0,177));self.build.Visible=false
    for i,mode in ipairs({"add","move","delete"}) do button(self.build,mode,string.upper(mode),UDim2.fromOffset(94,30),UDim2.fromOffset(7+(i-1)*101,7),function() self.buildMode=mode;self.notice("BTOOLS: "..string.upper(mode)) end) end
    local toast=panel(root,"Toast",UDim2.fromOffset(440,38),UDim2.new(0.5,-220,1,-251));toast.Visible=false
    local toastText=label(toast,"Text","",UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),12,C.white,true,Enum.TextXAlignment.Center)
    local serial=0
    function self.notice(message)
        serial+=1;local id=serial;toastText.Text=message;toast.Visible=true
        task.delay(4,function() if serial==id then toast.Visible=false end end)
    end
    function self.toggle(which)
        if self.view==which then which="driver" end
        if which=="director" and not (self.data and self.directorButton.Visible) then return end
        self.view=which;director.Visible=which=="director";eng.Visible=which=="engineer";tv.Visible=which=="broadcast"
        menu.Visible=which=="driver";hud.Visible=which=="driver" and self.data~=nil and self.data.me~=nil
        actions.view(which)
    end
    function self.refreshLanguage()
        self.menuTitle.Text=tr("menu");self.teamTitle.Text=tr("team");self.menuText.Text=tr("noCar");self.help.Text=tr("help");self.reset.Text=tr("reset")
        self.spawn.Text=self.data and self.data.me and tr("delete") or tr("spawn");self.controlTitle.Text=tr("control");self.engTitle.Text=tr("engineer")
        if self.data then self.update(self.data) end
    end
    function self.update(data)
        self.data=data
        local s=data.session; local m=data.me
        self.status.Text=string.upper(data.trackName).."  /  "..string.upper(tr(string.lower(s.kind))).."  /  "..s.phase
        self.roleLabel.Text=data.role;self.directorButton.Visible=table.find({"OWNER","ADMIN","DIRECTOR","STEWARD"},data.role)~=nil
        if data.role=="ENGINEER" and self.view=="driver" then self.toggle("engineer") end
        self.msg.Text=s.message or "";self.session.Text=s.flag.."  •  "..s.phase..(s.kind=="RACE" and ("  •  "..s.laps.." LAPS") or "")
        self.flag.BackgroundColor3=({GREEN=C.lime,YELLOW=C.amber,RED=C.red,SC=C.amber,VSC=C.amber,CHEQUERED=C.white})[s.flag] or C.muted
        self.lights.Visible=s.phase=="COUNTDOWN";for i,d in ipairs(self.lightDots) do d.BackgroundColor3=i<=s.lights and C.red or C.line end
        self.towerCount.Text=#data.ranking.." / 22"
        for i,r in ipairs(self.rows) do
            local d=data.ranking[i];r.row.Visible=d~=nil
            if d then
                r.stripe.BackgroundColor3=d.color;r.name.Text=string.upper(string.sub(d.name,1,9)).." · "..d.team
                r.pos.Text=string.format("%02d",i);r.pos.TextColor3=d.id==Players.LocalPlayer.UserId and C.lime or C.white
                r.gap.Text=d.dq and "DSQ" or (d.finished and "FIN" or (s.kind=="RACE" and (i==1 and "LEADER" or ("+%.2f"):format(d.gap)) or time(d.best)))
                r.row.BackgroundColor3=d.id==self.selected and Color3.fromRGB(39,61,70) or C.panel
            end
        end
        drawMap(data)
        hud.Visible=self.view=="driver" and m~=nil
        self.spawn.Text=m and tr("delete") or tr("spawn");self.auto.Text=m and (m.autoGear and "AUTO ✓" or "MANUAL") or "AUTO";self.assist.Text=m and (m.assist and "ASSIST ✓" or "ASSIST OFF") or "ASSIST"
        self.menuText.Text=m and (m.imported and "FWS-26 • READY" or "TEST CHASSIS • FBX not imported") or tr("noCar")
        if m then
            self.speed.Text=("%03d"):format(math.floor(m.speed+0.5));self.gear.Text=tostring(m.gear);self.energy.Text=("ERS  %02d%%"):format(math.floor(m.energy));self.energyBar.Size=UDim2.fromScale(frac(m.energy/100),1)
            self.deploy.Text=("%d kW DEPLOY  /  %d kW RECHARGE"):format(m.deploy,m.recharge)
            self.aero.Text=m.aero and "AERO OPEN" or "AERO CLOSED";self.aero.TextColor3=m.aero and C.lime or C.muted
            self.overtake.Text=m.eligible and "OVERTAKE ✓" or "OVERTAKE —";self.overtake.TextColor3=m.eligible and C.lime or C.muted
            self.tyre.Text=("%s  %d%%  %d°C"):format(m.compound,m.tyre,m.tyreTemp);self.lap.Text=tr("lap").." "..(m.laps+1)..(s.kind=="RACE" and "/"..s.laps or "")
            self.lapTime.Text=time(m.lapTime);self.best.Text="BEST "..time(m.best);self.fuel.Text=tr("fuel").." "..math.floor(m.fuel).."%"
            self.sectors.Text=("S1 %.2f   S2 %.2f   S3 %.2f"):format(m.sectors[1],m.sectors[2],m.sectors[3])
            self.valid.Text=m.offTrack and "TRACK LIMITS" or (m.valid and "VALID LAP" or "INVALID LAP");self.valid.TextColor3=m.valid and not m.offTrack and C.lime or C.red
            self.throttle.Size=UDim2.fromScale(frac(m.throttle),1);self.brake.Size=UDim2.fromScale(frac(m.brake),1)
        end
        self.build.Visible=data.btools==true
        if data.audit then
            local lines={"AUDIT LOG"};for i=1,math.min(6,#data.audit) do local a=data.audit[i];table.insert(lines,a.time.."  "..a.by.."  "..a.action) end;self.audit.Text=table.concat(lines,"\n")
        end
        local tele=data.engineer
        if tele then
            if self.lastEngineer~=tele.id then self.history={};self.lastEngineer=tele.id end
            table.insert(self.history,{tele.speed/355,tele.throttle,tele.brake});if #self.history>56 then table.remove(self.history,1) end
            self.engDriver.Text=tele.name.."  •  "..tele.team
            self.engStats.Text=("%d km/h    GEAR %d    ERS %d%%\nTHROTTLE %d%%   BRAKE %d%%\nTYRE %d°C / %d%%  •  FUEL %d%%"):format(tele.speed,tele.gear,tele.energy,tele.throttle*100,tele.brake*100,tele.tyreTemp,tele.tyre,tele.fuel)
            self.engLaps.Text=("LAP %d   LAST %s\nBEST %s   •   %s"):format(tele.laps+1,time(tele.last),time(tele.best),tele.valid and "VALID" or "INVALID")
        else self.engDriver.Text=tr("noAssigned");self.engStats.Text="—";self.engLaps.Text="";self.history={} end
        for i,bar in ipairs(self.graphBars) do
            local d=self.history[i-(56-#self.history)]
            for j,b in ipairs(bar) do b.Size=UDim2.fromOffset(j==1 and 3 or 2,d and 112*frac(d[j]) or 0) end
        end
        local chosen
        for _,d in ipairs(data.ranking) do if d.id==self.selected then chosen=d;break end end
        chosen=chosen or data.ranking[1]
        self.tvName.Text=chosen and (("%02d  %s  /  %s"):format(chosen.slot,chosen.name,chosen.team)) or "WAITING FOR DRIVERS"
        self.tvInfo.Text=chosen and ("BEST "..time(chosen.best).."   •   LAP "..(chosen.laps+1).."   •   TYRE "..chosen.compound) or "LIVE"
    end
    self.refreshLanguage()
    return self
end
return UI
