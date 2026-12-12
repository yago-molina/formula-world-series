local Tracks=require("../src/shared/Tracks")
local mt={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
function mt.__add(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function mt.__sub(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function mt.__unm(a) return vec(-a.X,-a.Y,-a.Z) end
function mt.__mul(a,b) if type(a)=="number" then a,b=b,a end return vec(a.X*b,a.Y*b,a.Z*b) end
local function dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
function mt.__index(a,k)
 if k=="Magnitude" then return math.sqrt(dot(a,a))
 elseif k=="Unit" then return a*(1/a.Magnitude)
 elseif k=="Dot" then return dot
 elseif k=="Lerp" then return function(a,b,t) return a+(b-a)*t end end
end
for _,def in ipairs(Tracks) do
 local track=Tracks.build(def,vec)
 assert(track.total>2000 and #track.points>50)
 for i=1,99 do
  local d=track.total*i/100
  local point,direction=Tracks.at(track,d)
  local progress,dist=Tracks.project(track,point)
  assert(dist<1e-5,def.id.." projection")
  local delta=(progress-d+track.total/2)%track.total-track.total/2
  assert(math.abs(delta)<1e-4,def.id.." progress "..delta)
  assert(math.abs(direction.Magnitude-1)<1e-8)
 end
 local a=Tracks.at(track,0);local b=Tracks.at(track,track.total);assert((a-b).Magnitude<1e-6)
 print("PASS",def.id,"length",math.floor(track.total),"studs",#track.points,"samples")
end
for _,def in ipairs(Tracks) do
 local t=Tracks.build(def,vec)
 local left,right=Tracks.ribbon(t,-def.width/2),Tracks.ribbon(t,def.width/2)
 assert(#left==#t.points and #right==#t.points)
 for i,p in ipairs(t.points) do
  local width=(left[i]-right[i]).Magnitude
  assert(width>=def.width-1e-5 and width<def.width*1.4,def.id.." miter width")
  assert(((left[i]+right[i])*0.5-p).Magnitude<1e-6)
  local _,_,seg=Tracks.project(t,p,i)
  assert(seg>=1 and seg<=#t.points)
 end
 local _,start=Tracks.at(t,0)
 for i=1,22 do
  local _,d=Tracks.at(t,t.total-35-math.floor((i-1)/2)*27)
  assert(dot(start,d)>0.95,def.id.." grid not straight")
 end
 print("PASS",def.id,"shared ribbon boundaries and straight 22-slot grid")
end
for _,def in ipairs(Tracks) do
 local t=Tracks.build(def,vec)
 local boards=Tracks.brakingBoards(t,3.57142857)
 assert(#boards==3*#def.braking)
 for _,b in ipairs(boards) do
  assert(math.abs((b.anchor-b.distance)%t.total/3.57142857-b.meters)<1e-5)
  assert(math.abs(b.side)==1)
 end
 print("PASS",def.id,#boards,"braking boards")
end
