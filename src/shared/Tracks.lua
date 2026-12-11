-- Original proving grounds, not replicas of licensed real circuits.
local Tracks = {
    {id="harbor", name="Harbor Test Circuit", width=45, laps=10, recharge=8500,
     nodes={{0,0},{0,-580},{180,-790},{560,-790},{770,-600},{770,-320},{610,-170},{480,-240},{310,-100},{310,210},{130,340},{-100,280},{-150,110}},
     aero={{0.01,0.18},{0.29,0.39}}},
    {id="summit", name="Summit GP Test", width=44, laps=12, recharge=7000,
     nodes={{0,0},{0,-620},{240,-850},{640,-790},{880,-490},{740,-230},{440,-330},{320,-120},{520,110},{390,400},{30,510},{-230,320},{-210,100}},
     aero={{0.01,0.18},{0.27,0.39}}},
    {id="speedway", name="Velocity Speedway Test", width=50, laps=15, recharge=8500,
     nodes={{0,0},{0,-880},{160,-1150},{570,-1200},{850,-940},{850,-170},{680,90},{270,150},{60,100}},
     aero={{0.01,0.24},{0.49,0.70}}},
}
local function catmull(a,b,c,d,t)
    return (b*2+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(-a+b*3-c*3+d)*t*t*t)*0.5
end
function Tracks.build(def, vectorFactory)
    local newVector=vectorFactory or Vector3.new
    local nodes={}
    for _,p in ipairs(def.nodes) do table.insert(nodes,newVector(p[1],0,p[2])) end
    local points={}
    for i=1,#nodes do
        local a,b,c,d=nodes[(i-2)%#nodes+1],nodes[i],nodes[i%#nodes+1],nodes[(i+1)%#nodes+1]
        local count=math.max(8,math.ceil((c-b).Magnitude/18))
        for k=0,count-1 do table.insert(points,catmull(a,b,c,d,k/count)) end
    end
    local lengths={0}; local total=0
    for i,p in ipairs(points) do
        total+=(points[i%#points+1]-p).Magnitude
        lengths[i+1]=total
    end
    return {def=def,points=points,lengths=lengths,total=total,newVector=newVector}
end
function Tracks.at(track,distance)
    distance=distance%track.total
    local i=1
    while i<#track.points and track.lengths[i+1]<=distance do i+=1 end
    local a,b=track.points[i],track.points[i%#track.points+1]
    local t=(distance-track.lengths[i])/(track.lengths[i+1]-track.lengths[i])
    return a:Lerp(b,t),(b-a).Unit,i
end
function Tracks.project(track,position)
    local best=math.huge; local progress=0; local segment=1
    local pos=track.newVector(position.X,0,position.Z)
    for i,a in ipairs(track.points) do
        local b=track.points[i%#track.points+1]; local delta=b-a
        local t=math.clamp((pos-a):Dot(delta)/delta:Dot(delta),0,1)
        local dist=(pos-(a+delta*t)).Magnitude
        if dist<best then best=dist; progress=track.lengths[i]+delta.Magnitude*t; segment=i end
    end
    return progress,best,segment
end
function Tracks.get(id)
    for _,def in ipairs(Tracks) do if def.id==id then return def end end
end
return Tracks
