-- Original, widened development circuits. No licensed real track data is copied.
local Tracks = {
    {id="harbor", name="Harbor International", braking={3,5,8,11,13}, width=52, laps=10, recharge=8500,
     nodes={{0,0},{0,-850},{0,-1350},{540,-1870},{1420,-1870},{2030,-1390},{2030,-690},{1670,-230},{1340,-420},{890,-80},{890,690},{390,1130},{-390,1060},{-440,810},{0,570},{0,320}},
     aero={{0.008,0.155},{0.34,0.43}}},
    {id="summit", name="Summit Grand Prix", braking={3,6,8,11,13}, width=50, laps=12, recharge=7000,
     nodes={{0,0},{0,-850},{0,-1370},{620,-1960},{1580,-1830},{2320,-1130},{1970,-540},{1320,-740},{950,-280},{1320,260},{1100,940},{350,1380},{-510,1240},{-650,850},{0,570},{0,320}},
     aero={{0.008,0.14},{0.27,0.36}}},
    {id="speedway", name="Velocity International", braking={3,5,7,9}, width=56, laps=15, recharge=8500,
     nodes={{0,0},{0,-1100},{0,-1650},{550,-2160},{1510,-2160},{2180,-1540},{2180,-220},{1690,470},{990,540},{400,870},{0,690},{0,350}},
     aero={{0.008,0.23},{0.46,0.60}}},
}
local function catmull(a,b,c,d,t)
    return (b*2+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(-a+b*3-c*3+d)*t*t*t)*0.5
end
function Tracks.build(def, vectorFactory)
    local newVector=vectorFactory or Vector3.new
    local nodes={}
    for _,p in ipairs(def.nodes) do table.insert(nodes,newVector(p[1],0,p[2])) end
    local points,anchors={},{}
    for i=1,#nodes do
        anchors[i]=#points+1
        local a,b,c,d=nodes[(i-2)%#nodes+1],nodes[i],nodes[i%#nodes+1],nodes[(i+1)%#nodes+1]
        local count=math.max(8,math.ceil((c-b).Magnitude/32))
        for k=0,count-1 do table.insert(points,catmull(a,b,c,d,k/count)) end
    end
    local lengths={0}; local total=0
    for i,p in ipairs(points) do
        total+=(points[i%#points+1]-p).Magnitude
        lengths[i+1]=total
    end
    return {anchors=anchors,def=def,points=points,lengths=lengths,total=total,newVector=newVector}
end
function Tracks.at(track,distance)
    distance=distance%track.total
    local lo,hi=1,#track.points
    while lo<hi do local mid=math.floor((lo+hi+1)/2);if track.lengths[mid]<=distance then lo=mid else hi=mid-1 end end
    local a,b=track.points[lo],track.points[lo%#track.points+1]
    local t=(distance-track.lengths[lo])/(track.lengths[lo+1]-track.lengths[lo])
    return a:Lerp(b,t),(b-a).Unit,lo
end
-- Mark distances to selected corner reference points along the racing surface.
function Tracks.brakingBoards(track,studsPerMeter)
    local boards={}
    for _,index in ipairs(track.def.braking or {}) do
        local anchor=track.lengths[track.anchors[index]]
        local _,approach=Tracks.at(track,anchor-100)
        local _,exit=Tracks.at(track,anchor+100)
        local side=approach.X*exit.Z-approach.Z*exit.X>0 and -1 or 1
        for _,meters in ipairs({150,100,50}) do
            table.insert(boards,{distance=(anchor-meters*studsPerMeter)%track.total,side=side,meters=meters,anchor=anchor})
        end
    end
    return boards
end
function Tracks.project(track,position,hint)
    local best=math.huge;local progress=0;local segment=1
    local pos=track.newVector(position.X,0,position.Z)
    local n=#track.points
    local function test(i)
        local a=track.points[i];local b=track.points[i%n+1];local delta=b-a
        local t=math.clamp((pos-a):Dot(delta)/delta:Dot(delta),0,1)
        local dist=(pos-(a+delta*t)).Magnitude
        if dist<best then best=dist;progress=track.lengths[i]+delta.Magnitude*t;segment=i end
    end
    if hint and hint>=1 and hint<=n then
        for k=-10,10 do test((hint-1+k)%n+1) end
    end
    if best>120 or not hint then for i=1,n do test(i) end end
    return progress,best,segment
end
-- Shared mitered boundaries: each ribbon segment uses the very same corner
-- positions as the adjacent segment. No overlapping rectangular asphalt.
function Tracks.ribbon(track,offset)
    local out={};local points=track.points;local n=#points;local v=track.newVector
    for i,p in ipairs(points) do
        local a=(p-points[(i-2)%n+1]).Unit
        local b=(points[i%n+1]-p).Unit
        local ra=v(-a.Z,0,a.X);local rb=v(-b.Z,0,b.X)
        local sum=ra+rb
        local m=sum.Magnitude>0.001 and sum.Unit or rb
        local factor=math.clamp(m:Dot(rb),0.65,1)
        out[i]=p+m*(offset/factor)
    end
    return out
end
function Tracks.get(id)
    for _,def in ipairs(Tracks) do if def.id==id then return def end end
end
return Tracks
