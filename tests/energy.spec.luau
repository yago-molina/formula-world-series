local E=require("../src/shared/Energy")
local function near(a,b,tol) assert(math.abs(a-b)<(tol or 1e-7),tostring(a).." != "..tostring(b)) end
near(E.cap(200,false,false),350)
near(E.cap(320,false,false),200)
near(E.cap(340,false,false),100)
near(E.cap(345,false,false),0)
near(E.cap(337,true,false),350)
near(E.cap(350,true,false),100)
near(E.cap(355,true,false),0)
near(E.cap(150,false,true),250)
local a=E.new(7000)
for _=1,300 do E.step(a,1/30,300,1,0,true,false,false,false) end
assert(a.stored>=0 and a.stored<=4000)
assert(a.deployment<=350)
for _=1,2000 do E.step(a,1/30,200,0,1,false,false,false,false) end
assert(a.stored<=4000 and a.harvested<=7000)
a.stored=0; a.harvested=6999
E.step(a,1,100,0,1,false,false,false,false)
near(a.harvested,7000)
a.nextEligible=true; E.newLap(a); assert(a.eligible and not a.nextEligible and a.harvested==0)
a.stored=0;a.harvested=7400; E.step(a,1,100,0,1,false,false,false,false)
near(a.harvested,7500)
E.newLap(a);assert(not a.eligible)
print("PASS energy power curves, capacity, recharge limits and overtake lifecycle")
for mode,power in pairs({save=75,balanced=200,attack=300}) do
    local e=E.new()
    e.mode=mode
    near(E.step(e,.1,200,1,0,false,false,false,false),power)
    near(E.step(e,.1,200,1,0,true,false,false,false),350)
    near(E.step(e,.1,200,1,1,true,false,false,false),0)
    near(E.step(e,.1,200,1,0,true,false,false,true),0)
end
print("PASS ERS maps, override, brake and neutral")
