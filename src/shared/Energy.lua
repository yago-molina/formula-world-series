-- Energy kJ, power kW, time s. FIA 2026-inspired configurable model.
local Energy={}
function Energy.new(limit)
    return {mode="balanced",stored=4000, harvested=0, limit=limit or 8500, deployment=0, recovery=0, eligible=false, nextEligible=false}
end
function Energy.cap(speed,overtake,limited)
    local p
    if overtake then p=7100-20*speed
    elseif speed<340 then p=1800-5*speed
    else p=6900-20*speed end
    if speed>=(overtake and 355 or 345) then p=0 end
    if limited then p=math.min(p,250) end
    return math.clamp(p,0,350)
end
function Energy.step(e,dt,speed,throttle,brake,boost,overtake,limited,neutral)
    local extra= e.eligible and 500 or 0
    local cap=Energy.cap(speed,overtake and e.eligible,limited)
    local basePower=200
    if e.mode=="save" then basePower=75 elseif e.mode=="attack" then basePower=300 end
    local base=math.min(cap,basePower*throttle)
    local requested=boost and cap*throttle or base
    if overtake and e.eligible then requested=cap*throttle end
    if neutral or brake>0.05 or throttle<0.15 then requested=0 end
    e.deployment=math.min(requested,e.stored/math.max(dt,0.001))
    local regen=0
    if speed>15 then
        regen=math.min(350,brake*300+(1-throttle)*65)
        if e.stored<650 and throttle>0.8 and not boost and not neutral then regen=80; e.deployment=0 end
    end
    if e.deployment>0.01 then regen=0 end
    e.recovery=math.max(0,math.min(regen,(4000-e.stored)/math.max(dt,0.001),(e.limit+extra-e.harvested)/math.max(dt,0.001)))
    e.stored=math.clamp(e.stored+(e.recovery-e.deployment)*dt,0,4000)
    e.harvested+=e.recovery*dt
    return e.deployment
end
function Energy.newLap(e)
    e.harvested=0
    e.eligible=e.nextEligible
    e.nextEligible=false
end
return Energy
