-- Original broadcast-inspired interface. No licensed graphics or fonts.
local Players=game:GetService("Players")
local Config=require(game:GetService("ReplicatedStorage").FWS.Config)
local UI={}
local C={bg=Color3.fromRGB(12,15,21),panel=Color3.fromRGB(21,27,35),row=Color3.fromRGB(32,39,49),line=Color3.fromRGB(50,61,73),white=Color3.fromRGB(242,246,249),muted=Color3.fromRGB(158,172,188),lime=Color3.fromRGB(167,235,65),red=Color3.fromRGB(250,73,88),amber=Color3.fromRGB(255,192,57),blue=Color3.fromRGB(74,160,247)}
local function frame(parent,name,size,pos,color,alpha)
 local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos or UDim2.new();f.BackgroundColor3=color or C.panel;f.BackgroundTransparency=alpha or 0;f.BorderSizePixel=0;f.Parent=parent;return f
end
local function round(o,r)local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,r or 5);u.Parent=o;return o end
local function panel(p,n,s,pos)
 local f=round(frame(p,n,s,pos,C.bg,0.06),6);local border=Instance.new("UIStroke");border.Color=C.line;border.Transparency=0.4;border.Thickness=1;border.Parent=f;return f
end
local function txt(p,n,t,s,pos,size,color,bold,align)
 local l=Instance.new("TextLabel");l.Name=n;l.Text=t;l.Size=s;l.Position=pos or UDim2.new();l.BackgroundTransparency=1;l.TextColor3=color or C.white;l.TextSize=size or 14;l.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium;l.TextXAlignment=align or Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.AtEnd;l.Parent=p;return l
end
local function btn(p,n,t,s,pos,fn,accent)
 local b=Instance.new("TextButton");b.Name=n;b.Text=t;b.Size=s;b.Position=pos or UDim2.new();b.BackgroundColor3=accent and C.lime or C.row;b.TextColor3=accent and C.bg or C.white;b.TextSize=12;b.Font=Enum.Font.GothamBold;b.BorderSizePixel=0;b.Parent=p;round(b,4);b.Activated:Connect(fn);return b
end
local function scroll(p,n,s,pos)
 local f=Instance.new("ScrollingFrame");f.Name=n;f.Size=s;f.Position=pos;f.BackgroundTransparency=1;f.BorderSizePixel=0;f.ScrollBarThickness=3;f.ScrollBarImageColor3=C.muted;f.CanvasSize=UDim2.new();f.AutomaticCanvasSize=Enum.AutomaticSize.Y;f.Parent=p
 local l=Instance.new("UIListLayout");l.SortOrder=Enum.SortOrder.LayoutOrder;l.Padding=UDim.new(0,2);l.Parent=f;return f
end
local function fmt(v)
 if not v or v<=0 then return "–:––.–––" end
 return ("%d:%06.3f"):format(math.floor(v/60),v%60)
end
local function bar(p,n,x,y,w,h,col)
 local back=round(frame(p,n,UDim2.fromOffset(w,h),UDim2.fromOffset(x,y),C.line),3)
 return round(frame(back,"Value",UDim2.fromScale(0,1),nil,col),3)
end
local lang="pt"
local strings={pt={practice="TREINO LIVRE",qualify="CLASSIFICAÇÃO",race="CORRIDA",paddock="PADDOCK",select="ESCOLHER EQUIPE",spawn="ENTRAR NO CARRO",delete="SAIR DO CARRO",control="RACE CONTROL",engineer="ENGENHEIRO",lap="VOLTA",gear="MARCHA",speed="KM/H",fuel="COMBUSTÍVEL",tyre="PNEUS",best="MELHOR",loading="Carregando carro e textura…",ready="Modelo otimizado carregado",failed="Malha indisponível • veja Output",help="P · menu     V · câmera     F3 · TV     F4 · engenheiro",notAssigned="Nenhum piloto atribuído"},en={practice="PRACTICE",qualify="QUALIFYING",race="RACE",paddock="PADDOCK",select="SELECT TEAM",spawn="ENTER CAR",delete="LEAVE CAR",control="RACE CONTROL",engineer="ENGINEER",lap="LAP",gear="GEAR",speed="KM/H",fuel="FUEL",tyre="TYRES",best="BEST",loading="Loading car and texture…",ready="Optimized model loaded",failed="Mesh unavailable • see Output",help="P · menu     V · camera     F3 · TV     F4 · engineer",notAssigned="No assigned driver"}}
local function tr(k)return strings[lang][k] or k end
function UI.new(send,actions)
 local self={data=nil,team=1,view="driver",selected=nil,history={},buildMode="add",mapKey=nil,dots={},rows={},paddockOpen=false}
 local gui=Instance.new("ScreenGui");gui.Name="FWSInterface";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.DisplayOrder=20;gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
 local root=frame(gui,"Root",UDim2.fromScale(1,1),nil,C.bg,1)
 local scale=Instance.new("UIScale");scale.Parent=root
 local camera=workspace.CurrentCamera
 local function resize()
  camera=workspace.CurrentCamera;if not camera then return end
  local v=camera.ViewportSize
  scale.Scale=math.clamp(math.min(v.X/1440,v.Y/810),0.45,1.35)
  root.Size=UDim2.fromOffset(v.X/scale.Scale,(v.Y-36)/scale.Scale)
 end
 resize();if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
 -- Upper-left brand and compact timing tower.
 local brand=panel(root,"Brand",UDim2.fromOffset(260,42),UDim2.fromOffset(16,12))
 frame(brand,"Accent",UDim2.fromOffset(4,42),nil,C.lime)
 txt(brand,"Logo","FWS",UDim2.fromOffset(69,42),UDim2.fromOffset(13,0),24,C.lime,true)
 txt(brand,"BrandName","FORMULA WORLD\nSERIES",UDim2.fromOffset(165,42),UDim2.fromOffset(83,0),11,C.white,true).TextWrapped=true
 local timing=panel(root,"Timing",UDim2.fromOffset(260,560),UDim2.fromOffset(16,62))
 self.timing=timing
 self.timingTitle=txt(timing,"Title","TIMING",UDim2.fromOffset(182,30),UDim2.fromOffset(12,0),13,C.white,true)
 self.timingCount=txt(timing,"Count","0 / 22",UDim2.fromOffset(63,30),UDim2.fromOffset(184,0),11,C.muted,true,Enum.TextXAlignment.Right)
 local column=round(frame(timing,"Columns",UDim2.new(1,-16,0,22),UDim2.fromOffset(8,31),C.panel),3)
 txt(column,"Position","POS",UDim2.fromOffset(34,22),UDim2.fromOffset(4,0),9,C.muted,true)
 txt(column,"Driver","DRIVER",UDim2.fromOffset(100,22),UDim2.fromOffset(45,0),9,C.muted,true)
 txt(column,"Gap","GAP / TIME",UDim2.fromOffset(81,22),UDim2.fromOffset(137,0),9,C.muted,true,Enum.TextXAlignment.Right)
 local list=scroll(timing,"Drivers",UDim2.new(1,-16,1,-63),UDim2.fromOffset(8,57))
 for i=1,22 do
  local row=round(frame(list,"Driver"..i,UDim2.new(1,-2,0,23),nil,i%2==0 and C.panel or C.row,0.08),3);row.LayoutOrder=i;row.Visible=false
  local stripe=frame(row,"Team",UDim2.fromOffset(4,23),nil,C.lime)
  local pos=txt(row,"Pos",("%02d"):format(i),UDim2.fromOffset(30,23),UDim2.fromOffset(9,0),12,C.white,true)
  local name=txt(row,"Name","—",UDim2.fromOffset(117,23),UDim2.fromOffset(40,0),12,C.white,true)
  local gap=txt(row,"Gap","—",UDim2.fromOffset(70,23),UDim2.fromOffset(159,0),11,C.muted,false,Enum.TextXAlignment.Right)
  local click=Instance.new("TextButton");click.BackgroundTransparency=1;click.Text="";click.Size=UDim2.fromScale(1,1);click.Parent=row
  click.Activated:Connect(function()local r=self.data and self.data.ranking[i];if r then self.selected=r.id;actions.select(r.id);if not self.data.me and self.view=="driver" then self.toggle("broadcast") end end end)
  self.rows[i]={row=row,stripe=stripe,pos=pos,name=name,gap=gap}
 end
 -- Session banner, independent of menu and scoreboard.
 local race=panel(root,"RaceBanner",UDim2.fromOffset(448,54),UDim2.new(0.5,-224,0,12))
 self.flag=frame(race,"Flag",UDim2.fromOffset(5,54),nil,C.lime)
 self.session=txt(race,"Session","PRACTICE",UDim2.fromOffset(424,23),UDim2.fromOffset(14,3),15,C.white,true)
 self.message=txt(race,"Message","Waiting for server",UDim2.fromOffset(422,23),UDim2.fromOffset(14,27),12,C.muted)
 self.lights=round(frame(root,"Lights",UDim2.fromOffset(228,40),UDim2.new(0.5,-114,0,78),C.bg,0.1),6);self.lights.Visible=false;self.lightDots={}
 for i=1,5 do local d=round(frame(self.lights,"Light",UDim2.fromOffset(27,27),UDim2.fromOffset(13+(i-1)*43,6),C.line),20);self.lightDots[i]=d end
 -- Compact navigation, leaving the center of the screen unobstructed.
 local nav=panel(root,"Navigation",UDim2.fromOffset(323,42),UDim2.new(1,-339,0,12))
 self.nav=nav
 self.menuBtn=btn(nav,"Menu","MENU",UDim2.fromOffset(44,30),UDim2.fromOffset(6,6),function()self.togglePaddock()end)
 self.directorBtn=btn(nav,"Control","CONTROL",UDim2.fromOffset(82,30),UDim2.fromOffset(55,6),function()self.toggle("director")end);self.directorBtn.Visible=false
 btn(nav,"TV","TV",UDim2.fromOffset(47,30),UDim2.fromOffset(142,6),function()self.toggle("broadcast")end)
 btn(nav,"Engineer","ENG",UDim2.fromOffset(47,30),UDim2.fromOffset(194,6),function()self.toggle("engineer")end)
 btn(nav,"Language","PT / EN",UDim2.fromOffset(65,30),UDim2.fromOffset(246,6),function()lang=lang=="pt" and "en" or "pt";self.refresh()end)
 -- Small map with dedicated lower-left position.
 local map=panel(root,"Minimap",UDim2.fromOffset(260,143),UDim2.new(0,16,1,-158))
 self.mapTitle=txt(map,"Track","CIRCUIT",UDim2.fromOffset(236,26),UDim2.fromOffset(12,0),11,C.muted,true)
 self.mapArea=frame(map,"MapArea",UDim2.fromOffset(236,108),UDim2.fromOffset(12,29),nil,1)
 local function drawMap(d)
  if self.mapKey~=d.track then
   self.mapKey=d.track;self.mapArea:ClearAllChildren();self.dots={};self.mapPoints={}
   local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
   for _,p in ipairs(d.map) do x0=math.min(x0,p.X);x1=math.max(x1,p.X);z0=math.min(z0,p.Z);z1=math.max(z1,p.Z) end
   local sc=math.min(214/math.max(x1-x0,1),94/math.max(z1-z0,1))
   for i,p in ipairs(d.map) do self.mapPoints[i]=Vector2.new(118+(p.X-(x0+x1)/2)*sc,54+(p.Z-(z0+z1)/2)*sc) end
   for i,p in ipairs(self.mapPoints) do local q=self.mapPoints[i%#self.mapPoints+1];local dl=q-p;local mid=(p+q)/2
    local line=round(frame(self.mapArea,"Route",UDim2.fromOffset(dl.Magnitude+1,3),UDim2.fromOffset(mid.X,mid.Y),C.muted),3)
    line.AnchorPoint=Vector2.new(0.5,0.5);line.Rotation=math.deg(math.atan2(dl.Y,dl.X))
   end
  end
  local seen={}
  for _,r in ipairs(d.ranking) do
   local n=#self.mapPoints;if n==0 then continue end
   local v=self.mapPoints[math.clamp(math.floor(r.progress*n)+1,1,n)]
   local dot=self.dots[r.id]
   if not dot then dot=round(frame(self.mapArea,"Car",UDim2.fromOffset(7,7),nil,r.color),5);dot.AnchorPoint=Vector2.new(0.5,0.5);self.dots[r.id]=dot end
   dot.Position=UDim2.fromOffset(v.X,v.Y);dot.BackgroundColor3=r.color;seen[r.id]=true
  end
  for id,dot in pairs(self.dots) do if not seen[id] then dot:Destroy();self.dots[id]=nil end end
 end
 -- Driver dashboard inspired by the first design concept.
 local hud=panel(root,"DriverHUD",UDim2.fromOffset(550,158),UDim2.new(0.5,-275,1,-173));hud.Visible=false;self.hud=hud
 self.lap=txt(hud,"Lap","LAP 1",UDim2.fromOffset(170,22),UDim2.fromOffset(14,5),12,C.white,true)
 self.best=txt(hud,"Best","BEST –:––.–––",UDim2.fromOffset(230,22),UDim2.fromOffset(306,5),11,C.lime,true,Enum.TextXAlignment.Right)
 frame(hud,"Divider",UDim2.new(1,-28,0,1),UDim2.fromOffset(14,29),C.line)
 self.speed=txt(hud,"Speed","000",UDim2.fromOffset(133,63),UDim2.fromOffset(14,33),50,C.white,true)
 txt(hud,"Unit","KM/H",UDim2.fromOffset(130,16),UDim2.fromOffset(17,91),10,C.muted,true)
 self.gear=txt(hud,"Gear","1",UDim2.fromOffset(66,63),UDim2.fromOffset(146,32),49,C.lime,true,Enum.TextXAlignment.Center)
 self.gearTitle=txt(hud,"GearTitle","GEAR",UDim2.fromOffset(66,16),UDim2.fromOffset(146,91),10,C.muted,true,Enum.TextXAlignment.Center)
 self.energy=txt(hud,"Energy","ERS 100%",UDim2.fromOffset(304,22),UDim2.fromOffset(232,34),15,C.lime,true)
 self.energyBar=bar(hud,"ERSBar",232,58,304,10,C.lime)
 self.deploy=txt(hud,"Deploy","DEPLOY 0 kW  /  RECHARGE 0 kW",UDim2.fromOffset(304,18),UDim2.fromOffset(232,71),10,C.muted)
 self.aero=txt(hud,"Aero","AERO CLOSED",UDim2.fromOffset(133,20),UDim2.fromOffset(232,88),11,C.muted,true)
 self.overtake=txt(hud,"Overtake","OVERTAKE —",UDim2.fromOffset(152,20),UDim2.fromOffset(384,88),11,C.muted,true,Enum.TextXAlignment.Right)
 frame(hud,"Divider2",UDim2.new(1,-28,0,1),UDim2.fromOffset(14,113),C.line)
 self.lapTime=txt(hud,"LapTime","–:––.–––",UDim2.fromOffset(146,26),UDim2.fromOffset(14,119),16,C.white,true)
 self.sectors=txt(hud,"Sectors","S1 — / S2 — / S3 —",UDim2.fromOffset(240,26),UDim2.fromOffset(158,119),10,C.muted)
 self.throttle=bar(hud,"Throttle",407,125,60,6,C.lime)
 self.brake=bar(hud,"Brake",476,125,60,6,C.red)
 self.valid=txt(hud,"Valid","VALID",UDim2.fromOffset(128,20),UDim2.fromOffset(408,134),9,C.lime,true,Enum.TextXAlignment.Right)
 -- Side telemetry card (does not overlap the steering view).
 local mini=panel(root,"DriverStats",UDim2.fromOffset(177,86),UDim2.new(1,-193,1,-101));self.mini=mini;mini.Visible=false
 self.tyre=txt(mini,"Tyres","MEDIUM · 100%",UDim2.fromOffset(153,22),UDim2.fromOffset(12,6),12,C.amber,true)
 self.fuel=txt(mini,"Fuel","FUEL 100%",UDim2.fromOffset(153,19),UDim2.fromOffset(12,28),11,C.muted)
 self.fuelBar=bar(mini,"FuelBar",12,50,153,6,C.blue)
 self.temperature=txt(mini,"Temp","85°C",UDim2.fromOffset(153,22),UDim2.fromOffset(12,58),11,C.white,true)
 -- Paddock opens only on entry or manually using P.
 local menu=panel(root,"Paddock",UDim2.fromOffset(414,250),UDim2.new(0.5,-207,0.5,-125));self.menu=menu
 frame(menu,"Accent",UDim2.fromOffset(414,4),nil,C.lime)
 self.menuTitle=txt(menu,"Title","PADDOCK",UDim2.fromOffset(372,38),UDim2.fromOffset(20,10),21,C.white,true)
 self.modelStatus=txt(menu,"ModelStatus","Loading car…",UDim2.fromOffset(374,24),UDim2.fromOffset(20,50),12,C.muted)
 self.teamTitle=txt(menu,"TeamTitle","SELECT TEAM",UDim2.fromOffset(374,22),UDim2.fromOffset(20,79),11,C.muted,true)
 self.teamColor=round(frame(menu,"TeamColor",UDim2.fromOffset(5,41),UDim2.fromOffset(20,105),Config.Teams[1].color),2)
 self.teamName=txt(menu,"TeamName",Config.Teams[1].name,UDim2.fromOffset(264,41),UDim2.fromOffset(34,105),17,C.white,true)
 local function choose(dir)self.team=(self.team-1+dir)%#Config.Teams+1;self.teamName.Text=Config.Teams[self.team].name;self.teamColor.BackgroundColor3=Config.Teams[self.team].color end
 btn(menu,"Prev","‹",UDim2.fromOffset(39,36),UDim2.fromOffset(310,107),function()choose(-1)end)
 btn(menu,"Next","›",UDim2.fromOffset(39,36),UDim2.fromOffset(355,107),function()choose(1)end)
 self.spawn=btn(menu,"Spawn","ENTER CAR",UDim2.fromOffset(374,39),UDim2.fromOffset(20,153),function()
  if self.data and self.data.me then send("delete") else send("spawn "..self.team);self.paddockOpen=false;actions.view("driver") end
 end,true)
 self.auto=btn(menu,"Auto","AUTO",UDim2.fromOffset(119,30),UDim2.fromOffset(20,203),function()local m=self.data and self.data.me;if m then send("autogear "..(m.autoGear and "off" or "on"))end end)
 self.assist=btn(menu,"Assist","ASSIST",UDim2.fromOffset(119,30),UDim2.fromOffset(147,203),function()local m=self.data and self.data.me;if m then send("assist "..(m.assist and "off" or "on"))end end)
 btn(menu,"Reset","RESET",UDim2.fromOffset(120,30),UDim2.fromOffset(274,203),function()send("reset")end)
 self.help=txt(root,"Help","",UDim2.fromOffset(600,22),UDim2.new(0.5,-300,1,-196),10,C.muted,false,Enum.TextXAlignment.Center)
 -- Race Director, with separated command groups and action history.
 local control=panel(root,"RaceControl",UDim2.fromOffset(336,520),UDim2.new(1,-352,0,62));control.Visible=false;self.control=control
 self.controlTitle=txt(control,"Title","RACE CONTROL",UDim2.fromOffset(275,39),UDim2.fromOffset(12,0),16,C.white,true)
 btn(control,"Close","×",UDim2.fromOffset(29,27),UDim2.fromOffset(296,6),function()self.toggle("driver")end)
 local sc=scroll(control,"Contents",UDim2.fromOffset(312,470),UDim2.fromOffset(12,43))
 local function group(title,buttons)
  local f=frame(sc,title,UDim2.new(1,-5,0,22+math.ceil(#buttons/3)*34),nil,C.panel,1)
  txt(f,"Title",title,UDim2.new(1,0,0,20),nil,10,C.muted,true)
  for i,b in ipairs(buttons) do btn(f,b[1],b[1],UDim2.fromOffset(98,28),UDim2.fromOffset(((i-1)%3)*102,21+math.floor((i-1)/3)*34),function()send(b[2])end,b[3])end
 end
 group("SESSION",{{"PRACTICE","session practice"},{"QUALIFY","session qualify"},{"RACE","session race 10"},{"START","start",true},{"END","end"},{"GRID","session race 10"}})
 group("TRACK STATUS",{{"GREEN","flag green",true},{"YELLOW","flag yellow"},{"RED","flag red"},{"SC","flag sc"},{"VSC","flag vsc"},{"FINISH","end"}})
 group("CIRCUITS",{{"HARBOR","track harbor"},{"SUMMIT","track summit"},{"VELOCITY","track speedway"}})
 group("ADMIN",{{"FLY","fly"},{"BTOOLS","btools"},{"HELP","help"}})
 local command=Instance.new("TextBox");command.PlaceholderText="penalty Player 5 / engineer A B";command.Text="";command.ClearTextOnFocus=false;command.Size=UDim2.new(1,-5,0,35);command.BackgroundColor3=C.row;command.TextColor3=C.white;command.PlaceholderColor3=C.muted;command.Font=Enum.Font.Gotham;command.TextSize=12;command.BorderSizePixel=0;command.Parent=sc;round(command,4)
 local function submit()if command.Text~="" then send(command.Text);command.Text=""end end
 command.FocusLost:Connect(function(enter)if enter then submit()end end)
 btn(sc,"Execute","EXECUTE COMMAND",UDim2.new(1,-5,0,31),nil,submit,true)
 self.audit=txt(sc,"Audit","AUDIT LOG",UDim2.new(1,-5,0,115),nil,10,C.muted);self.audit.TextWrapped=true;self.audit.TextTruncate=Enum.TextTruncate.None;self.audit.TextYAlignment=Enum.TextYAlignment.Top
 -- Engineer pit wall.
 local eng=panel(root,"Engineer",UDim2.fromOffset(348,350),UDim2.new(1,-364,0,62));self.eng=eng;eng.Visible=false
 self.engTitle=txt(eng,"Title","ENGINEER",UDim2.fromOffset(290,40),UDim2.fromOffset(12,0),16,C.white,true)
 btn(eng,"Close","×",UDim2.fromOffset(29,27),UDim2.fromOffset(308,6),function()self.toggle("driver")end)
 self.engDriver=txt(eng,"Driver","No assigned driver",UDim2.fromOffset(324,30),UDim2.fromOffset(12,40),14,C.lime,true)
 self.engStats=txt(eng,"Stats","—",UDim2.fromOffset(324,68),UDim2.fromOffset(12,71),12,C.white);self.engStats.TextWrapped=true;self.engStats.TextTruncate=Enum.TextTruncate.None
 local graph=round(frame(eng,"Graph",UDim2.fromOffset(324,112),UDim2.fromOffset(12,145),C.panel),5)
 self.graphBars={}
 for i=1,54 do
  local speed=frame(graph,"Speed",UDim2.fromOffset(3,0),UDim2.fromOffset((i-1)*6,112),C.blue);speed.AnchorPoint=Vector2.new(0,1)
  local throttle=frame(graph,"Throttle",UDim2.fromOffset(2,0),UDim2.fromOffset((i-1)*6+3,112),C.lime);throttle.AnchorPoint=Vector2.new(0,1)
  local brake=frame(graph,"Brake",UDim2.fromOffset(2,0),UDim2.fromOffset((i-1)*6+3,0),C.red);self.graphBars[i]={speed,throttle,brake}
 end
 txt(eng,"Legend","SPEED / THROTTLE / BRAKE",UDim2.fromOffset(324,20),UDim2.fromOffset(12,260),10,C.muted,true)
 self.engLaps=txt(eng,"Laps","",UDim2.fromOffset(324,60),UDim2.fromOffset(12,282),12,C.white);self.engLaps.TextWrapped=true;self.engLaps.TextTruncate=Enum.TextTruncate.None
 -- Broadcast lower-third. No paddock or giant HUD in TV mode.
 local tv=panel(root,"Broadcast",UDim2.fromOffset(448,85),UDim2.new(0.5,-224,1,-100));self.tv=tv;tv.Visible=false
 self.tvStripe=frame(tv,"Stripe",UDim2.fromOffset(5,85),nil,C.lime)
 self.tvName=txt(tv,"Driver","SELECT DRIVER",UDim2.fromOffset(421,30),UDim2.fromOffset(14,3),18,C.white,true)
 self.tvInfo=txt(tv,"Info","LIVE",UDim2.fromOffset(421,20),UDim2.fromOffset(14,33),11,C.muted)
 btn(tv,"Previous","‹ DRIVER",UDim2.fromOffset(128,24),UDim2.fromOffset(14,57),function()actions.cycle(-1)end)
 btn(tv,"Camera","CAMERA",UDim2.fromOffset(128,24),UDim2.fromOffset(160,57),function()actions.camera()end)
 btn(tv,"Next","DRIVER ›",UDim2.fromOffset(128,24),UDim2.fromOffset(306,57),function()actions.cycle(1)end)
 self.build=panel(root,"Build",UDim2.fromOffset(308,42),UDim2.new(0.5,-154,0,123));self.build.Visible=false
 for i,mode in ipairs({"add","move","delete"}) do btn(self.build,mode,string.upper(mode),UDim2.fromOffset(94,28),UDim2.fromOffset(7+(i-1)*101,7),function()self.buildMode=mode;self.notice("BTOOLS: "..string.upper(mode))end)end
 local toast=panel(root,"Toast",UDim2.fromOffset(440,37),UDim2.new(0.5,-220,0,126));toast.Visible=false
 local toastText=txt(toast,"Text","",UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),12,C.white,true,Enum.TextXAlignment.Center)
 local token=0
 function self.notice(message)
  token+=1;local n=token;toastText.Text=message;toast.Visible=true
  task.delay(4,function()if token==n then toast.Visible=false end end)
 end
 function self.syncVisibility()
  local m=self.data and self.data.me
  local isDriver=self.view=="driver"
  menu.Visible=isDriver and (not m or self.paddockOpen)
  hud.Visible=isDriver and m~=nil and not self.paddockOpen
  mini.Visible=hud.Visible
  control.Visible=self.view=="director";eng.Visible=self.view=="engineer";tv.Visible=self.view=="broadcast"
  self.help.Visible=isDriver and not menu.Visible
 end
 function self.togglePaddock()
  if self.view~="driver" then self.view="driver";actions.view("driver")end
  self.paddockOpen=not self.paddockOpen;self.syncVisibility()
 end
 function self.toggle(view)
  if view==self.view then view="driver" end
  if view=="director" and not self.directorBtn.Visible then return end
  self.view=view;self.paddockOpen=false;actions.view(view);self.syncVisibility()
 end
 function self.refresh()
  self.menuTitle.Text=tr("paddock");self.teamTitle.Text=tr("select");self.gearTitle.Text=tr("gear");self.controlTitle.Text=tr("control");self.engTitle.Text=tr("engineer");self.help.Text=tr("help")
  if self.data then self.update(self.data) end
 end
 function self.update(d)
  self.data=d;local s=d.session;local m=d.me
  self.directorBtn.Visible=table.find({"OWNER","ADMIN","DIRECTOR","STEWARD"},d.role)~=nil
  if d.role=="ENGINEER" and self.view=="driver" and not m then self.view="engineer";actions.view("engineer")end
  self.session.Text=string.upper(tr(string.lower(s.kind))).."   /   "..string.upper(d.trackName)
  self.message.Text=s.flag.."   •   "..s.message
  self.flag.BackgroundColor3=({GREEN=C.lime,YELLOW=C.amber,RED=C.red,SC=C.amber,VSC=C.amber,CHEQUERED=C.white})[s.flag] or C.muted
  self.lights.Visible=s.phase=="COUNTDOWN";for i,x in ipairs(self.lightDots)do x.BackgroundColor3=i<=s.lights and C.red or C.line end
  self.timingCount.Text=#d.ranking.." / 22"
  local maxTiming=math.max(110,root.Size.Y.Offset-62-158-10)
  timing.Size=UDim2.fromOffset(260,math.max(110,math.min(maxTiming,63+math.max(2,#d.ranking)*25)))
  for i,r in ipairs(self.rows)do local info=d.ranking[i];r.row.Visible=info~=nil
   if info then
    r.stripe.BackgroundColor3=info.color;r.name.Text=string.upper(string.sub(info.name,1,9)).."  "..info.team
    r.pos.TextColor3=info.id==Players.LocalPlayer.UserId and C.lime or C.white
    r.gap.Text=info.dq and "DSQ" or (info.finished and "FIN" or (s.kind=="RACE" and (i==1 and "LEADER" or ("+%.2f"):format(info.gap)) or fmt(info.best)))
    r.row.BackgroundColor3=info.id==self.selected and Color3.fromRGB(47,62,54) or (i%2==0 and C.panel or C.row)
   end
  end
  self.mapTitle.Text=string.upper(d.trackName);drawMap(d)
  self.spawn.Text=m and tr("delete") or tr("spawn");self.auto.Text=m and (m.autoGear and "AUTO ✓" or "MANUAL") or "AUTO";self.assist.Text=m and (m.assist and "ASSIST ✓" or "ASSIST OFF") or "ASSIST"
  local status=m and m.imported and "ready" or d.visualStatus or "loading"
  self.modelStatus.Text=tr(status);self.modelStatus.TextColor3=status=="ready" and C.lime or (status=="failed" and C.amber or C.muted)
  if m then
   self.speed.Text=("%03d"):format(math.floor(m.speed+0.5));self.gear.Text=tostring(m.gear)
   self.energy.Text=("ERS  %02d%%"):format(math.floor(m.energy));self.energyBar.Size=UDim2.fromScale(math.clamp(m.energy/100,0,1),1)
   self.deploy.Text=("DEPLOY %d kW  /  RECHARGE %d kW"):format(m.deploy,m.recharge)
   self.aero.Text=m.aero and "AERO OPEN" or "AERO CLOSED";self.aero.TextColor3=m.aero and C.lime or C.muted
   self.overtake.Text=m.eligible and "OVERTAKE READY" or "OVERTAKE —";self.overtake.TextColor3=m.eligible and C.lime or C.muted
   self.lap.Text=tr("lap").." "..(m.laps+1)..(s.kind=="RACE" and (" / "..s.laps) or "")
   self.best.Text=tr("best").."  "..fmt(m.best);self.lapTime.Text=fmt(m.lapTime)
   self.sectors.Text=("S1 %.2f  /  S2 %.2f  /  S3 %.2f"):format(m.sectors[1],m.sectors[2],m.sectors[3])
   self.throttle.Size=UDim2.fromScale(math.clamp(m.throttle,0,1),1);self.brake.Size=UDim2.fromScale(math.clamp(m.brake,0,1),1)
   self.valid.Text=m.offTrack and "TRACK LIMITS" or (m.valid and "VALID" or "INVALID");self.valid.TextColor3=m.valid and not m.offTrack and C.lime or C.red
   self.tyre.Text=tr("tyre").." "..m.compound.."  "..math.floor(m.tyre).."%";self.fuel.Text=tr("fuel").." "..math.floor(m.fuel).."%";self.fuelBar.Size=UDim2.fromScale(math.clamp(m.fuel/100,0,1),1);self.temperature.Text=math.floor(m.tyreTemp).."°C"
  end
  self.build.Visible=d.btools==true
  if d.audit then local lines={"AUDIT LOG"};for i=1,math.min(6,#d.audit)do local a=d.audit[i];table.insert(lines,a.time.."  "..a.by.."  "..a.action)end;self.audit.Text=table.concat(lines,"\n")end
  local tele=d.engineer
  if tele then
   if self.lastEngineer~=tele.id then self.history={};self.lastEngineer=tele.id end
   table.insert(self.history,{tele.speed/355,tele.throttle,tele.brake});if #self.history>54 then table.remove(self.history,1)end
   self.engDriver.Text=tele.name.."  •  "..tele.team
   self.engStats.Text=("%d km/h  •  GEAR %d  •  ERS %d%%\nTHROTTLE %d%%   BRAKE %d%%\nTYRE %d°C / %d%%   FUEL %d%%"):format(tele.speed,tele.gear,tele.energy,tele.throttle*100,tele.brake*100,tele.tyreTemp,tele.tyre,tele.fuel)
   self.engLaps.Text=("LAP %d  LAST %s\nBEST %s  •  %s"):format(tele.laps+1,fmt(tele.last),fmt(tele.best),tele.valid and "VALID" or "INVALID")
  else self.engDriver.Text=tr("notAssigned");self.engStats.Text="—";self.engLaps.Text="";self.history={}end
  for i,bars in ipairs(self.graphBars)do local sample=self.history[i-(54-#self.history)];for j,b in ipairs(bars)do b.Size=UDim2.fromOffset(j==1 and 3 or 2,sample and 112*math.clamp(sample[j],0,1) or 0)end end
  local chosen;for _,r in ipairs(d.ranking)do if r.id==self.selected then chosen=r;break end end;chosen=chosen or d.ranking[1]
  self.tvName.Text=chosen and (("%02d  %s  /  %s"):format(chosen.slot,chosen.name,chosen.team)) or "WAITING FOR DRIVERS"
  self.tvInfo.Text=chosen and ("BEST "..fmt(chosen.best).."    •    LAP "..(chosen.laps+1).."    •    TYRE "..chosen.compound) or "LIVE"
  self.tvStripe.BackgroundColor3=chosen and chosen.color or C.lime
  self.syncVisibility()
 end
 self.refresh();self.syncVisibility();return self
end
return UI
