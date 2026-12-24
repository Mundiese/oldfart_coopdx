OF=OF or{}
OF.floorwater=OF.floorwater or{}
local G=OF.floorwater
G.KEY="floorwater"G.PROBE=3000
G.PROBE_STEP=78
G.EDGE=15000
G.UNDER=400
G.WALL_IN=150
G.CEIL_IN=90
G.POUND_VY=-50
G.SIDE_WAYS=false
G.OUT_FRAMES=2
G.HINTS={{"move","Steer"},{"jump","Swim"}}G.NO_WAY_IN={[0x0001]=true,[0x000A]=true,[0x0012]=true,[0x002C]=true,[0x0038]=true,[0x0032]=true,[0x007B]=true,[0x00FD]=true,}
function G.way_in(ai)if ai==nil then return false end
local t=tonumber(ai.type)or 0
if G.NO_WAY_IN[t]then return false end
if(t>=0x21 and t<=0x27)or t==0x2D then return false end
if t>=0x1B and t<=0x1E then return false end
if t>=0xA6 and t<=0xFC then return false end
return true
end
local function has(v,aK)return((tonumber(v)or 0)&aK)~=0 end
local function aP(a)return((math.floor(a)+0x8000)%0x10000)-0x8000 end
local U=ACT_GROUP_MASK or 0x1C0
local ao=ACT_GROUP_SUBMERGED or 0x0C0
local ah={[ACT_WATER_JUMP or 0x01000889]=true,[ACT_HOLD_WATER_JUMP or 0x010008A3]=true}
local ak=STEP_TYPE_WATER or 3
local function N(m)return((m.action or 0)&U)==ao end
function G.size()
local W=OF.warp
if W==nil or type(W.land_size_now)~="function"then return 1,1,1 end
local on,aR,aS,aT=W.land_size_now()if not on then return 1,1,1 end
return math.abs(tonumber(aR)or 1),math.abs(tonumber(aS)or 1),math.abs(tonumber(aT)or 1)end
local function O()
local aH=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
return aH+1000
end
function G.on()if not OF.util.asks(OF.modifiers,"level")then return false end
return(tonumber(OF.modifiers.level(G.KEY))or 0)>0
end
function G.surface_over(x,y,z,T)T=T or find_floor_height
if T==nil then return nil end
local _,aU=G.size()
local aI,ap=G.PROBE*aU,O()
local p=y+1-G.PROBE_STEP
while p<=y+aI do
local h=T(x,p,z)if h~=nil and h>y and h>ap then return h end
p=p+G.PROBE_STEP
end
return nil
end
function G.inside(x,y,z,aB,X)X=X or find_ceil_height
if X==nil then return false,nil end
local over=G.surface_over(x,y,z,aB)if over==nil then return false,nil end
local ay=X(x,y,z)if ay~=nil and ay>y and ay<over-5 then return false,over end
return true,over
end
local function aC()if OF.util.asks(OF.ground,"lowest")then return OF.ground.lowest()end
return nil
end
function G.keep_in(ad,low)
local aV,aQ,aW=G.size()
local ex,ez=math.min(32000,G.EDGE*aV),math.min(32000,G.EDGE*aW)ad.x=math.max(-ex,math.min(ex,ad.x))ad.z=math.max(-ez,math.min(ez,ad.z))if low~=nil and ad.y<low-G.UNDER*aQ then ad.y=low-G.UNDER*aQ end
return ad
end
local function al(x,z)if find_water_level==nil then return nil end
local ok,h=pcall(find_water_level,x,z)if ok and type(h)=="number"and h>O()then return h end
return nil
end
local asked={}
function G.water_for(m)
local i=m.playerIndex or 0
local a=asked[i]if a~=nil and a.x==m.pos.x and a.y==m.pos.y and a.z==m.pos.z then return a.level end
local aL,over=G.inside(m.pos.x,m.pos.y,m.pos.z)
local level=nil
if aL then
level=over
local real=al(m.pos.x,m.pos.z)if real~=nil and real>over then level=real end
end
asked[i]={x=m.pos.x,y=m.pos.y,z=m.pos.z,level=level}return level
end
local J={}
local R={}
function G.swims(i)return J[i or 0]~=nil and G.on()end
G.stats={dives=0,outs=0}
local aq=0
local aa=0
local function dive(m,x,y,z,over,av)if ACT_WATER_PLUNGE==nil then return false end
m.pos.x,m.pos.z=x,z
m.waterLevel=math.floor(over)J[m.playerIndex or 0]=m.waterLevel
R[m.playerIndex or 0]=0
if av and set_water_plunge_action~=nil then
m.pos.y=over
m.vel.y=G.POUND_VY
set_water_plunge_action(m)else
m.pos.y=y
m.forwardVel=(m.forwardVel or 0)/4
m.vel.y=(m.vel.y or 0)/2
set_mario_action(m,ACT_WATER_PLUNGE,0)end
G.stats.dives=G.stats.dives+1
return true
end
local function am(x,top,z)if G.inside(x,top-100,z)then return true end
if find_floor_height==nil then return false end
local h=find_floor_height(x,top-200,z)return h~=nil and h>O()end
function G.way_in_now(m)if m==nil or m.pos==nil then return nil end
local aD=m.action or 0
if m.heldObj~=nil or m.riddenObj~=nil then return nil end
local aE=has(aD,ACT_FLAG_AIR or 0x800)if aa==ACT_GROUND_POUND and aD~=ACT_GROUND_POUND and not aE and m.floor~=nil
and G.way_in(m.floor)then
local top=m.floorHeight or m.pos.y
if am(m.pos.x,top,m.pos.z)then return m.pos.x,top-100,m.pos.z,top,true end
end
if not G.SIDE_WAYS then return nil end
local moving=(aD&U)==(ACT_GROUP_MOVING or 0x040)if aE and aq>8 and m.ceil~=nil and G.way_in(m.ceil)and(tonumber(m.ceilHeight)or 20000)-m.pos.y<175 then
local y=m.ceilHeight+G.CEIL_IN
local aM,over=G.inside(m.pos.x,y,m.pos.z)if aM then return m.pos.x,y,m.pos.z,over,false end
end
local wall=m.wall
if(aE or moving)and wall~=nil and wall.normal~=nil and G.way_in(wall)and(m.intendedMag or 0)>16 then
local a=(m.intendedYaw or 0)*math.pi/0x8000
local nx,nz=wall.normal.x or 0,wall.normal.z or 0
local aA=math.sqrt(nx*nx+nz*nz)if aA>0.5 and(math.sin(a)*nx+math.cos(a)*nz)/aA<-0.7 then
local x,z,y=m.pos.x-nx/aA*G.WALL_IN,m.pos.z-nz/aA*G.WALL_IN,m.pos.y+40
local aN,over=G.inside(x,y,z)if aN then return x,y,z,over,false end
end
end
return nil
end
local function ae(m)J[m.playerIndex or 0]=nil
m.faceAngle.x,m.faceAngle.z=0,0
m.forwardVel=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)m.peakHeight=m.pos.y
set_mario_action(m,ACT_FREEFALL,0)G.stats.outs=G.stats.outs+1
end
function G.pop_out(m)if m==nil or m.pos==nil or J[m.playerIndex or 0]==nil then return false end
J[m.playerIndex or 0]=nil
if not N(m)then return false end
local aO,over=G.inside(m.pos.x,m.pos.y,m.pos.z)if aO then m.pos.y=over+20 end
m.vel.x,m.vel.y,m.vel.z=0,0,0
ae(m)return true
end
function G.ground_under(x,y,z,P)P=P or find_floor_height
if P==nil then return false end
local h=P(x,y,z)if h==nil or h<=O()then return false end
if P==find_floor_height and find_floor~=nil then
local ok,_,f=pcall(find_floor,x,y,z)if ok and f~=nil and(tonumber(f.type)or 0)==0x000A then return false end
end
return true
end
local function aF(m)if m==nil or m.pos==nil or not G.on()then return false end
if N(m)then return true end
return ah[m.action or 0]==true and J[m.playerIndex or 0]~=nil
end
local function aw(m,floor)pcall(function()m.floor=floor end)end
function G.geometry(m)if m==nil or m.pos==nil then return nil end
local i=m.playerIndex or 0
if not G.on()then
if J[i]~=nil and i==0 then G.pop_out(m)end
J[i]=nil
return nil
end
if not aF(m)then
J[i]=nil
return nil
end
local level=G.water_for(m)if level==nil then
R[i]=(R[i]or 0)+1
local ag=J[i]if ag~=nil and N(m)and(R[i]<G.OUT_FRAMES or i~=0)then
m.waterLevel=ag
m.floorHeight=math.min(m.floorHeight or ag,ag-200)return false
end
if i==0 and ag~=nil and N(m)then ae(m)end
J[i]=nil
return nil
end
R[i]=0
level=math.floor(level)J[i]=level
m.waterLevel=level
if find_floor~=nil then
local ok,_,floor=pcall(find_floor,m.pos.x,level+10,m.pos.z)if ok and floor~=nil then aw(m,floor)end
end
m.ceilHeight=20000
m.floorHeight=N(m)and level-200 or level
return false
end
function G.water_step(m,az)if az~=ak or not aF(m)or not N(m)or J[m.playerIndex or 0]==nil then
return nil
end
local aX,ny,aY=m.pos.x+(m.vel.x or 0),m.pos.y+(m.vel.y or 0),m.pos.z+(m.vel.z or 0)
local top=(m.waterLevel or ny)-80
if ny>top then
ny=top
m.vel.y=0
end
local p=G.keep_in({x=aX,y=ny,z=aY},aC())
local function ab(q)return G.inside(q.x,q.y,q.z)or G.ground_under(q.x,q.y,q.z)end
local aJ=false
if not ab(p)then
aJ=true
local aG={x=p.x,y=m.pos.y,z=p.z}
local up={x=m.pos.x,y=p.y,z=m.pos.z}if ab(aG)then p=aG
elseif ab(up)then p=up
else
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
return WATER_STEP_HIT_WALL or 4
end
end
m.pos.x,m.pos.y,m.pos.z=p.x,p.y,p.z
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
if g~=nil then
g.pos.x,g.pos.y,g.pos.z=p.x,p.y,p.z
g.angle.x,g.angle.y,g.angle.z=-(m.faceAngle.x or 0),m.faceAngle.y or 0,m.faceAngle.z or 0
end
if aJ then return WATER_STEP_HIT_WALL or 4 end
return WATER_STEP_NONE or 0
end
hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry,{group="FREE",lend="of_floorwater.lua"})hook_event(HOOK_BEFORE_PHYS_STEP,G.water_step,{group="FREE",lend="of_floorwater.lua"})
function G.mario_update(m)if m==nil or m.playerIndex~=0 then return end
local vy=m.vel~=nil and(m.vel.y or 0)or 0
if G.on()and not N(m)then
local x,y,z,over,ax=G.way_in_now(m)if x~=nil then dive(m,x,y,z,over,ax)end
end
aq=vy
aa=m.action or 0
end
hook_event(HOOK_MARIO_UPDATE,G.mario_update,{group="FREE",lend="of_floorwater.lua"})G.CAM_BACK,G.CAM_UP,G.CAM_UNDER=800,170,40
function G.own_camera()
local u=OF.util
if u~=nil and type(u.optional)=="function"and u.optional("camera_config_is_free_cam_enabled",false)==true then
return true
end
local s=gLakituState
local mode=s~=nil and s.mode or nil
return mode~=nil and(mode==(CAMERA_MODE_NEWCAM or 0x12)or mode==(CAMERA_MODE_ROM_HACK or 0x13))end
function G.cam_back()
local F=OF.camfeel
if F~=nil and type(F.distance_want)=="function"then
local ok,d=pcall(F.distance_want)if ok and type(d)=="number"and d>0 then return d end
end
return G.CAM_BACK
end
function G.camera()
local m=gMarioStates[0]if m==nil or J[0]==nil or not N(m)then return false end
if G.own_camera()then return false end
local aj=m.waterLevel or 0
if m.pos.y>aj-90 then return false end
local s=gLakituState
if s==nil or s.pos==nil then return false end
local a=(m.faceAngle.y or 0)*math.pi/0x8000
local back=G.cam_back()
local px,py,pz=m.pos.x-math.sin(a)*back,math.min(m.pos.y+G.CAM_UP,aj-G.CAM_UNDER),m.pos.z-math.cos(a)*back
local fx,fy,fz=m.pos.x,m.pos.y+60,m.pos.z
local v=s.pos
v.x,v.y,v.z=px,py,pz
v=s.curPos
v.x,v.y,v.z=px,py,pz
v=s.goalPos
v.x,v.y,v.z=px,py,pz
v=s.focus
v.x,v.y,v.z=fx,fy,fz
v=s.curFocus
v.x,v.y,v.z=fx,fy,fz
v=s.goalFocus
v.x,v.y,v.z=fx,fy,fz
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=aP((m.faceAngle.y or 0)+0x8000)return true
end
hook_event(HOOK_UPDATE,G.camera,{group="FREE",lend="of_floorwater.lua"})
function G.hud()
local m=gMarioStates[0]if m==nil or J[0]==nil or not N(m)then return end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)if OF.util.asks(OF.hud,"hints")then OF.hud.hints(G.HINTS)end
end
hook_event(HOOK_ON_HUD_RENDER,G.hud,{group="FREE",lend="of_floorwater.lua"})
function G.restore()G.pop_out(gMarioStates[0])return true
end
function G.ready()return type(G.mario_update)=="function"and type(G.restore)=="function"end
