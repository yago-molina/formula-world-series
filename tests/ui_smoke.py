"""Run actual UI functions with a minimal Luau instance double. No rendering."""
import pathlib, subprocess, sys
root = pathlib.Path(__file__).resolve().parents[1]
ui = (root/'src/client/Interface.lua').read_text()
handling = (root/'src/shared/Handling.lua').read_text()
code = """
local function noop() end
local signal={Connect=function(self,f) self.callback=f end}
local stub=setmetatable({},{__index=function(_,k) return k end})
local Enum=setmetatable({},{__index=function() return stub end})
local UDim2={fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end,new=noop,fromScale=noop}
local UDim={new=noop}
local Vector2={new=noop}
local Color3={fromRGB=noop}
local Instance={new=function()
 return setmetatable({
  GetPropertyChangedSignal=function()return signal end,ClearAllChildren=noop,
  AbsoluteSize={X=1366,Y=720},Activated=table.clone(signal),InputBegan=signal,FocusLost=signal
 },{__newindex=function(o,k,v)
  rawset(o,k,v)
  if k=="Parent" and v and o.Name then v[o.Name]=o end
 end})
end}
local input={TouchEnabled=false,InputEnded=signal,WindowFocusReleased=signal}
local game={GetService=function()return input end}
local Players={LocalPlayer={UserId=1,WaitForChild=noop}}
local Config={Teams={{name="Apex"}}}
local Handling=(function()
""" + handling + """
end)()
local UI=(function()
""" + ui[ui.index('local UI={}'):] + """
end)()
local cmd
local u=UI.new(function(c)cmd=c end,{view=noop,select=noop,cycle=noop,camera=noop})
local d={role="OWNER",session={kind="RACE",phase="RUNNING",flag="GREEN",message="",lights=0,laps=10},
track="harbor",trackName="Harbor",map={},ranking={}}
u.update(d)
assert(u.menu.Visible and not u.hud.Visible)
u.menu.Preset.Activated.callback()
u.spawn.Activated.callback()
assert(cmd=="spawn 1 sim")
d.me={id=1,team="Apex",autoGear=false,assist=false,speed=210,gear=5,energy=55,ersMode="balanced",
sectors={30,0,0},harvested=2000,limit=8500,deploy=200,recharge=0,valid=true,lapTime=33,best=80,
laps=2,throttle=1,brake=0,compound="M",tyre=80,fuel=40,tyreTemp=90,name="Yago",slot=1}
d.ranking={d.me}
u.update(d)
assert(u.hud.Visible and u.speed.Text=="210" and u.gear.Text=="5")
u.page(1)
assert(u.mini.Page2.Visible)
u.page(1)
u.mini.Page3.Gearbox.Activated.callback()
assert(cmd=="autogear on")
u.changeMode()
assert(cmd=="ers attack")
input.TouchEnabled=true
u.update(d)
u.toggle("broadcast")
assert(u.tv.Visible and not u.hud.Visible)
u.toggle("director")
assert(u.control.Visible)
u.toggle("engineer")
d.engineer=d.me
u.update(d)
assert(u.eng.Visible)
print("PASS paddock, presets, instruments, ERS, gearbox, TV, director, engineer")
"""
import tempfile
with tempfile.TemporaryDirectory() as directory:
    path=pathlib.Path(directory)/"mock.luau"
    path.write_text(code)
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',str(path)],check=True)
