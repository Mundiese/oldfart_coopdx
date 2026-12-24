OF=OF or{}
OF.gravstep=OF.gravstep or{}
local ST=OF.gravstep
local M=OF.gravaxes
local C=OF.gravcollide
local aV=math.abs
local function ae(m)
local o=m.marioObj
local h=o and o.hitboxHeight or 160
if h==nil or h<=0 then h=160 end
return h
end
local function walls(x,y,z,offset,aw)
local aM,aN,list=C.walls(x,y,z,offset,aw)return aM,aN,list[#list],#list
end
local function U(s)
local d=C.surf(C.W,s)return M.yaw_of(d.nx,d.nz)or 0,d
end
local function X(m,s)m.wall=s
if s~=nil then
C.localize(s)
local d=C.surf(C.W,s)
local wn=m.wallNormal
if wn~=nil then wn.x,wn.y,wn.z=d.nx,d.ny,d.nz end
end
end
local function J(m,x,y,z)
local W=C.W
local aB,aD=C.floor_at(x,y,z)
local ax=false
if aD==nil then
aB=y-C.VOID_DEPTH
ax=true
end
local aE,aF=C.ceil_at(x,aB+80.0,z)if aF==nil then aE=y+C.NO_CEIL end
return aB,aD,aE,aF,ax
end
local function ag(m)
local o=m.marioObj
if o==nil then return end
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=m.pos.x,m.pos.y,m.pos.z
g.angle.x,g.angle.y,g.angle.z=0,m.faceAngle.y,0
end
local function ab(m,x,y,z)
local W=C.W
x,z=walls(x,y,z,30.0,24.0)
local O
x,z,O=walls(x,y,z,60.0,50.0)
local ay,fs,aG,aW=J(m,x,y,z)X(m,O)
local hb=ae(m)if y>ay+100.0 then
if y+hb>=aG then return GROUND_STEP_HIT_WALL_STOP_QSTEPS end
m.pos.x,m.pos.y,m.pos.z=x,y,z
C.set_floor(m,fs,ay)W.void=fs==nil
return GROUND_STEP_LEFT_GROUND
end
if ay+hb>=aG then return GROUND_STEP_HIT_WALL_STOP_QSTEPS end
m.pos.x,m.pos.y,m.pos.z=x,ay,z
C.set_floor(m,fs,ay)W.void=false
if O~=nil then
local wy=U(O)
local aj=M.s16(wy-m.faceAngle.y)if not((aj>=0x2AAA and aj<=0x5555)or(aj<=-0x2AAA and aj>=-0x5555))then
return GROUND_STEP_HIT_WALL_CONTINUE_QSTEPS
end
end
return GROUND_STEP_NONE
end
function ST.ground(m)
local W=C.W
local result=GROUND_STEP_NONE
for _=1,4 do
local ny=W.fny or 1
local x=m.pos.x+ny*(m.vel.x/4.0)
local z=m.pos.z+ny*(m.vel.z/4.0)result=ab(m,x,m.pos.y,z)if result==GROUND_STEP_LEFT_GROUND or result==GROUND_STEP_HIT_WALL_STOP_QSTEPS then
break
end
end
m.terrainSoundAddend=mario_get_terrain_sound_addend(m)ag(m)if result==GROUND_STEP_HIT_WALL_CONTINUE_QSTEPS then result=GROUND_STEP_HIT_WALL end
return result
end
local function ak(m,wall,aO,aP,nx,aH,nz)if m.vel.y>0 then return false end
if(nx-aO)*m.vel.x+(nz-aP)*m.vel.z>0 then return false end
local _,d=U(wall)
local lx=nx-d.nx*60.0
local lz=nz-d.nz*60.0
local lh,lf=C.floor_at(lx,aH+ae(m),lz)if lf==nil then return false end
if lh-aH<=100.0 then return false end
m.pos.x,m.pos.y,m.pos.z=lx,lh,lz
C.set_floor(m,lf,lh)
local W=C.W
m.floorAngle=M.yaw_of(W.fnx,W.fnz)or 0
m.faceAngle.x=0
m.faceAngle.y=M.s16((M.yaw_of(d.nx,d.nz)or 0)+0x8000)return true
end
local function ah(m,ix,iy,iz,ai)
local W=C.W
local x,y,z=ix,iy,iz
local ad,al,R,am
x,z,ad,al=walls(x,y,z,150.0,50.0)x,z,R,am=walls(x,y,z,30.0,50.0)
local fh,aC,aI,aX,ap=J(m,x,y,z)m.wall=nil
local aJ=ae(m)if y<=fh then
if aI-fh>aJ then
m.pos.x,m.pos.z=x,z
C.set_floor(m,aC,fh)W.void=ap
end
m.pos.y=fh
return AIR_STEP_LANDED
end
if y+aJ>aI then
if m.vel.y>=0.0 then
m.vel.y=0.0
if(ai&AIR_STEP_CHECK_HANG)~=0 and m.ceil~=nil
and m.ceil.type==SURFACE_HANGABLE then
return AIR_STEP_GRABBED_CEILING
end
return AIR_STEP_NONE
end
if y<=m.floorHeight then
m.pos.y=m.floorHeight
return AIR_STEP_LANDED
end
m.pos.y=y
return AIR_STEP_HIT_WALL
end
if(ai&AIR_STEP_CHECK_LEDGE_GRAB)~=0 and al==0 and am>0 then
if ak(m,R,ix,iz,x,y,z)then
return AIR_STEP_GRABBED_LEDGE
end
m.pos.x,m.pos.y,m.pos.z=x,y,z
C.set_floor(m,aC,fh)W.void=ap
return AIR_STEP_NONE
end
m.pos.x,m.pos.y,m.pos.z=x,y,z
C.set_floor(m,aC,fh)W.void=ap
local wall=ad or R
if wall~=nil then
X(m,wall)if wall.type==SURFACE_BURNING then
return AIR_STEP_HIT_LAVA_WALL
end
local aQ=U(wall)
local az=M.s16(aQ-m.faceAngle.y)if az<-0x6000 or az>0x6000 then
m.flags=m.flags|MARIO_UNKNOWN_30
return AIR_STEP_HIT_WALL
end
end
return AIR_STEP_NONE
end
local function P(m)
local a=m.action
local v=m.vel
if a==ACT_TWIRLING and v.y<0 then
local T=1.0
local aK=m.angleVel.y
if aK>1024 then T=1024.0/aK end
v.y=math.max(v.y-4.0*T,-75.0*T)elseif a==ACT_SHOT_FROM_CANNON then
v.y=math.max(v.y-1.0,-75.0)elseif a==ACT_LONG_JUMP or a==ACT_SLIDE_KICK or a==ACT_BBH_ENTER_SPIN then
v.y=math.max(v.y-2.0,-75.0)elseif a==ACT_LAVA_BOOST or a==ACT_FALL_AFTER_STAR_GRAB then
v.y=math.max(v.y-3.2,-65.0)elseif a==ACT_GETTING_BLOWN then
v.y=math.max(v.y-m.unkC4,-75.0)elseif(m.flags&MARIO_UNKNOWN_08)~=0
and(a&(ACT_FLAG_INTANGIBLE|ACT_FLAG_INVULNERABLE))==0
and(m.input&INPUT_A_DOWN)==0 and v.y>20.0
and(a&ACT_FLAG_CONTROL_JUMP_HEIGHT)~=0 then
v.y=v.y/4.0
elseif(a&ACT_FLAG_METAL_WATER)~=0 then
v.y=math.max(v.y-1.6,-16.0)elseif(m.flags&MARIO_WING_CAP)~=0 and v.y<0.0 and(m.input&INPUT_A_DOWN)~=0 then
m.marioBodyState.wingFlutter=1
v.y=v.y-2.0
if v.y<-37.5 then
v.y=v.y+4.0
if v.y>-37.5 then v.y=-37.5 end
end
else
v.y=math.max(v.y-4.0,-75.0)end
end
ST.apply_gravity=P
function ST.air(m,aq)
local result=AIR_STEP_NONE
m.wall=nil
for _=1,4 do
local aR=m.pos.x+m.vel.x/4.0
local aS=m.pos.y+m.vel.y/4.0
local aT=m.pos.z+m.vel.z/4.0
local q=ah(m,aR,aS,aT,aq)if q~=AIR_STEP_NONE then result=q end
if q==AIR_STEP_LANDED or q==AIR_STEP_GRABBED_LEDGE
or q==AIR_STEP_GRABBED_CEILING or q==AIR_STEP_HIT_LAVA_WALL then
break
end
end
if m.vel.y>=0.0 then m.peakHeight=m.pos.y end
m.terrainSoundAddend=mario_get_terrain_sound_addend(m)if m.action~=ACT_FLYING and m.action~=ACT_BUBBLED then P(m)end
ag(m)return result
end
local ao,G,N=0,1,2
function ST.hang(m)
local W=C.W
local aA=-1
if m.ceil~=nil and not C.is_pseudo(m.ceil)then aA=C.surf(W,m.ceil).ny end
local x=m.pos.x-aA*m.vel.x
local z=m.pos.z-aA*m.vel.z
local y=m.pos.y
local wall
x,z,wall=walls(x,y,z,50.0,50.0)X(m,wall)
local aL,aU,ch,cs=J(m,x,y,z)if cs==nil then return N end
if ch-aL<=160.0 then return G end
if cs.type~=SURFACE_HANGABLE then return N end
local off=ch-(y+160.0)if off<-30.0 then return G end
if off>30.0 then return N end
m.pos.x,m.pos.y,m.pos.z=x,ch-160.0,z
C.set_floor(m,aU,aL)C.localize(cs)m.ceil=cs
m.ceilHeight=ch
return ao
end
hook_event(HOOK_BEFORE_PHYS_STEP,function(m,aa,av)if not C.active_for(m)then return end
if aa==STEP_TYPE_GROUND then return ST.ground(m)end
if aa==STEP_TYPE_AIR then return ST.air(m,av or 0)end
if aa==STEP_TYPE_HANG then return ST.hang(m)end
end)
function ST.ready()return type(ST.air)=="function"end
