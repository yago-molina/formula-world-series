local Handling = {}
local limits = {65,105,145,185,225,265,305,355}

function Handling.shiftFraction(speed,gear)
    return math.clamp(speed/limits[gear],0,1)
end

function Handling.automatic(speed,gear)
    -- Different up/down thresholds prevent hunting near a shift point.
    while gear<8 and speed>=limits[gear]-3 do gear+=1 end
    while gear>1 and speed<limits[gear-1]-12 do gear-=1 end
    return gear
end

function Handling.steer(current,target,speed,assisted,dt)
    local rate=4
    if assisted then
        target=target*(0.55+0.45*math.abs(target))
        rate=5-2.6*math.clamp(speed/300,0,1)
        if target==0 or target*current<0 then rate=6 end
    end
    return current+math.clamp(target-current,-dt*rate,dt*rate)
end

function Handling.grip(assisted,brake,throttle,speed)
    -- Approximate combined tyre load in manual simulation.
    if assisted then return 0.85 end
    local demand=math.max(brake*0.87,throttle*0.56*math.clamp(1-speed/240,0,1))
    return math.sqrt(1-demand*demand)
end
return Handling
