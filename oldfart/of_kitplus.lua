OF=OF or{}
OF.kit=OF.kit or{}
local kit=OF.kit
local G=kit.plus or{}
kit.plus=G
G.REWIND_KEEP=90
G.REWIND_RATE=4
G.REWIND_LEAST=12
G.REWIND_CHARGES=2
G.REWIND_RECHARGE=300
G.REWIND_JUMP=900
G.REWIND_SAFE=30
G.REWIND_DIAL=26
G.REWIND_MODEL="of_kit_rewind_geo"
G.VINE_RANGE=1500
G.VINE_NEAR=200
G.VINE_ABOVE=140
G.VINE_SHOOT=5
G.VINE_REEL=0.92
G.VINE_CLEAR=190
G.VINE_SHORTEST=0.55
G.VINE_REEL_SPEED=26
G.VINE_GRAVITY=2.2
G.VINE_PUMP=1.15
G.VINE_GAIN=1.012
G.VINE_FAST=96
G.VINE_CATCH=0.7
G.VINE_DRAG=0.998
G.VINE_LIFT=40
G.VINE_BACK=0.35
G.VINE_FLING=1.1
G.VINE_SWEET=0.3
G.VINE_SWEET_RISE=0.55
G.VINE_FLING_UP=16
G.VINE_JUMP_UP=40
G.VINE_HAND=128
G.VINE_UNIT=100
G.VINE_CLIP="of_kit_vine_hang"
G.VINE_MODEL="of_kit_vine_geo"
G.KNOT_MODEL="of_kit_knot_geo"
G.VINE_FEELERS={
{60,0},{48,0},{72,0},{60,22},{60,-22},{36,0},{84,0},
{46,30},{46,-30},
}
G.Y_BIAS=0x10000
G.ROCK_R=80
G.ROCK_PUSH=1.25
G.ROCK_ROLL=0.988
G.ROCK_SLOPE=5.0
G.ROCK_FAST=74
G.ROCK_JUMP=50
G.ROCK_BOUNCE=0.55
G.ROCK_LAND=0.32
G.ROCK_BURST=26
G.ROCK_BURST_EVERY=36
G.ROCK_HIT=24
G.ROCK_REACH=150
G.ROCK_BUMP=40
G.ROCK_BUMP_UP=30
G.ROCK_MODEL="of_kit_rock_geo"
G.CAT_CLIMB=60
G.CAT_CLIMB_SPEED=13
G.CAT_SLIDE=-7
G.CAT_WALL=70
G.CAT_HUG=4
G.CAT_CLIP="of_mv_wall_climb"
G.CAT_TOP_UP=38
G.CAT_POUNCE=44
G.CAT_POUNCE_UP=10
G.CAT_POUNCE_HOP=3
G.CAT_POUNCE_TILT=0x2000
G.CAT_RUN=36
G.CAT_RUN_TURN=0x900
G.CAT_LOOK=15
G.CAT_EARS="of_kit_catears_geo"
G.CAT_TAIL="of_kit_cattail_geo"
G.CAT_KEY="of_catears"
G.CAT_LIFT={[0]=48,[1]=48,[2]=64,[3]=46,[4]=64}
G.TAIL_DOWN=26
G.TAIL_DROP={[2]=22}
kit.KIND_DIAL=30
kit.KIND_VINE=31
kit.KIND_KNOT=32
kit.KIND_ROCKBALL=33
kit.KIND_TAIL=34
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function bits(...)
local a3=0
for _,b in ipairs({...})do a3=a3+(b or 0)end
return a3
end
local function ae(bo)
return math.floor(bo or 0)%0x10000
end
local function aR(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function ag(x,y,z)
local l=math.sqrt(x*x+y*y+z*z)
if l<0.0001 then return 0,1,0,0 end
return x/l,y/l,z/l,l
end
local function mine()
return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function cd()return OF.powerups end
local function R(m)
return m~=nil and m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
end
local function aq(m)
local bD=R(m)
local aN=bD~=nil and bD.node or nil
if aN~=nil and GRAPH_RENDER_INVISIBLE~=nil then
aN.flags=OF.util.add_flag(tonumber(aN.flags)or 0,GRAPH_RENDER_INVISIBLE)
end
end
local function sound(name,m)
local id=_G[name]
if type(id)~="number"then return end
local o=m~=nil and m.marioObj or nil
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject~=nil then
OF.util.optional("play_sound",nil,id,o.header.gfx.cameraToObject)
end
end
local function aE(m,name)
local id=_G[name]
if m~=nil and type(id)=="number"then
OF.util.optional("play_character_sound",nil,m,id)
end
end
local function N(bH)
if bH==nil or gNetworkPlayers==nil then return false end
if bH==0 then return true end
local np,me=gNetworkPlayers[bH],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
local function aJ(cU)
local ce=gNetworkPlayers~=nil and gNetworkPlayers[cU]or nil
return ce~=nil and ce.globalIndex or nil
end
local function bI(m,id)
if type(id)=="number"then OF.util.optional("set_character_animation",nil,m,id)end
end
local function J(m,bJ)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,bJ or 0)
end
local function av(aK)
local m=gMarioStates[0]
if m==nil or aK==0 then return nil end
if kit.stands_down~=nil and kit.stands_down(aK)then return nil end
local p=cd()
if p==nil or type(p.ball_may_touch)~="function"or not p.ball_may_touch(m)then return nil end
return m
end
local function bE(x,y,z,dx,dy,dz)
local aL=OF.util.optional("collision_find_surface_on_ray",nil,x,y,z,dx,dy,dz)
if aL==nil or aL.surface==nil or aL.hitPos==nil then return nil end
return aL.hitPos,aL.surface
end
kit.ACT_REWIND=at_load("allocate_mario_action",bits(ACT_GROUP_AUTOMATIC or 0x140,
ACT_FLAG_INTANGIBLE or 0x1000,ACT_FLAG_INVULNERABLE or 0x20000))
kit.ACT_VINE=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_VINE_FLING=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,
ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or 0x1000000))
kit.ACT_ROCK=at_load("allocate_mario_action",bits(ACT_GROUP_MOVING or 0x040,ACT_FLAG_MOVING or 0x400,
ACT_FLAG_ATTACKING or 0x800000))
kit.ACT_CAT_CLIMB=at_load("allocate_mario_action",bits(ACT_GROUP_AUTOMATIC or 0x140))
kit.ACT_CAT_POUNCE=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,
ACT_FLAG_ATTACKING or 0x800000,ACT_FLAG_DIVING or 0x80000))
kit.ACT_CAT_RUN=at_load("allocate_mario_action",bits(ACT_GROUP_MOVING or 0x040,ACT_FLAG_MOVING or 0x400,
ACT_FLAG_SHORT_HITBOX or 0x8000))
G.OURS={}
for _,a in ipairs({kit.ACT_REWIND,kit.ACT_VINE,kit.ACT_VINE_FLING,kit.ACT_ROCK,kit.ACT_CAT_CLIMB,
kit.ACT_CAT_POUNCE,kit.ACT_CAT_RUN})do
if a~=nil then G.OURS[a]=true end
end
function G.free(m,ground)
if m==nil then return false end
local a=OF.act.of(m)or 0
if a==kit.ACT_REWIND or a==kit.ACT_ROCK then return false end
if a==(ACT_BUBBLED or-1)or(m.health or 0x880)<0x100 then return false end
if kit.more~=nil and kit.more.OURS~=nil and kit.more.OURS[a]then return false end
if kit.move~=nil and kit.move.OURS~=nil and kit.move.OURS[a]then return false end
if OF.grips~=nil and OF.grips.OURS~=nil and OF.grips.OURS[a]then return false end
if(kit.is_drill~=nil and kit.is_drill(a))or a==kit.ACT_HOVER then return false end
if OF.util.has_flag(a,ACT_FLAG_SWIMMING_OR_FLYING or 0)
or OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)
or OF.util.has_flag(a,ACT_FLAG_ON_POLE or 0)
or OF.util.has_flag(a,ACT_FLAG_HANGING or 0)
or OF.util.has_flag(a,ACT_FLAG_INTANGIBLE or 0)then
return false
end
local group=OF.util.action_group(a)
if group==OF.util.action_group(ACT_GROUP_CUTSCENE or 0x100)then return false end
if m.riddenObj~=nil then return false end
if ground and OF.util.has_flag(a,ACT_FLAG_AIR or 0)then return false end
return true
end
G.track={n=0,head=0}
do
local t=G.track
for _,name in ipairs({"x","y","z","vx","vy","vz","fwd","yaw","hp","where","id","frame"})do
t[name]={}
for i=1,G.REWIND_KEEP do t[name][i]=0 end
end
end
G.charges=G.REWIND_CHARGES
G.recharge=0
G.rewind=nil
function G.track_reset()
G.track.n,G.track.head=0,0
end
function G.record(m)
local t=G.track
local a=OF.act.of(m)or 0
if a==kit.ACT_REWIND then return end
local bK=gNetworkPlayers[0]
local room=bK~=nil and((bK.currLevelNum or 0)*100+(bK.currAreaIndex or 0))or 0
if t.room~=room then t.n,t.room=0,room end
if a==(ACT_BUBBLED or-1)or(m.health or 0x880)<0x100 then
t.n=0
return
end
local i=t.head%G.REWIND_KEEP+1
if t.n>0 then
local cV,py,cW=t.x[t.head],t.y[t.head],t.z[t.head]
local dx,dy,dz=m.pos.x-cV,m.pos.y-py,m.pos.z-cW
if dx*dx+dy*dy+dz*dz>G.REWIND_JUMP*G.REWIND_JUMP then
t.n=0
end
end
t.head=i
t.x[i],t.y[i],t.z[i]=m.pos.x,m.pos.y,m.pos.z
t.vx[i],t.vy[i],t.vz[i]=m.vel.x,m.vel.y,m.vel.z
t.fwd[i],t.yaw[i],t.hp[i]=m.forwardVel or 0,m.faceAngle.y or 0,m.health or 0x880
local where=0
if OF.util.has_flag(a,ACT_FLAG_SWIMMING or 0)then
where=2
elseif OF.util.has_flag(a,ACT_FLAG_AIR or 0)then
where=1
end
t.where[i]=where
local bF=R(m)
local aF=bF~=nil and bF.animInfo or nil
t.id[i]=aF~=nil and(aF.animID or-1)or-1
t.frame[i]=aF~=nil and(aF.animFrame or 0)or 0
if t.n<G.REWIND_KEEP then t.n=t.n+1 end
end
function G.slot(back)
local t=G.track
return(t.head-1-back)%G.REWIND_KEEP+1
end
function G.start_rewind(m)
if kit.ACT_REWIND==nil or not G.free(m,false)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0)then return false,"Not under water."end
if G.charges<=0 then
sound("SOUND_MENU_CAMERA_BUZZ",m)
return false
end
if G.track.n<G.REWIND_LEAST then return false end
if m.heldObj~=nil then OF.util.optional("mario_drop_held_object",nil,m)end
G.charges=G.charges-1
if G.recharge<=0 then G.recharge=G.REWIND_RECHARGE end
G.rewind={at=0,from=G.track.n-1}
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,kit.ACT_REWIND,0)
return true
end
function G.rewind_arrive(m,i)
local t=G.track
m.pos.x,m.pos.y,m.pos.z=t.x[i],t.y[i],t.z[i]
m.faceAngle.y=t.yaw[i]
m.health=math.max(m.health or 0,t.hp[i])
m.hurtCounter=0
m.invincTimer=G.REWIND_SAFE
m.peakHeight=m.pos.y
m.vel.x,m.vel.y,m.vel.z=t.vx[i],t.vy[i],t.vz[i]
m.forwardVel=t.fwd[i]
G.rewind=nil
t.head=i
t.n=1
local where=t.where[i]
if where==1 then
set_mario_action(m,ACT_FREEFALL,0)
elseif where==2 and ACT_WATER_IDLE~=nil then
set_mario_action(m,ACT_WATER_IDLE,0)
elseif math.abs(m.forwardVel)>6 then
set_mario_action(m,ACT_WALKING,0)
else
set_mario_action(m,ACT_IDLE,0)
end
m.vel.x,m.vel.y,m.vel.z=t.vx[i],t.vy[i],t.vz[i]
m.forwardVel=t.fwd[i]
return true
end
function G.act_rewind(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
local r=G.rewind
local track=G.track
if r==nil or track.n==0 then
G.rewind=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
r.at=math.min(r.from,r.at+G.REWIND_RATE)
local i=G.slot(r.at)
m.pos.x,m.pos.y,m.pos.z=track.x[i],track.y[i],track.z[i]
m.faceAngle.y=track.yaw[i]
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.peakHeight=m.pos.y
local ad=R(m)
if ad~=nil then
ad.pos.x,ad.pos.y,ad.pos.z=m.pos.x,m.pos.y,m.pos.z
ad.angle.x,ad.angle.y,ad.angle.z=0,m.faceAngle.y,0
local id=track.id[i]
if id~=nil and id>=0 and id<0x100 then
OF.util.optional("set_mario_animation",nil,m,id)
if ad.animInfo~=nil then
ad.animInfo.animAccel=0
ad.animInfo.animFrame=track.frame[i]
end
end
end
if t%3==0 then sound("SOUND_GENERAL2_SWITCH_TICK_FAST",m)end
if r.at>=r.from then return G.rewind_arrive(m,i)end
return false
end
function G.watch_frame(m)
if G.carries_watch then
G.record(m)
if G.charges<G.REWIND_CHARGES then
G.recharge=G.recharge-1
if G.recharge<=0 then
G.charges=G.charges+1
sound("SOUND_GENERAL2_SWITCH_TICK_SLOW",m)
G.recharge=G.charges<G.REWIND_CHARGES and G.REWIND_RECHARGE or 0
end
end
elseif G.track.n>0 then
G.track_reset()
G.charges,G.recharge=G.REWIND_CHARGES,0
end
end
function G.dial(x,y,z,aA)
local o=kit.spawn_fx(kit.KIND_DIAL,G.REWIND_MODEL,x,y+4,z)
if o==nil then return nil end
local cf=kit.live[o]
if cf~=nil then cf.closing=aA end
OF.util.optional("obj_scale",nil,o,aA and 1.6 or 0.4)
return o
end
function G.dial_frame(o,st)
local a4=G.REWIND_DIAL
local k=math.min(1,st.age/a4)
local s
if st.closing then
s=1.6-1.2*k
o.oFaceAngleYaw=ae((o.oFaceAngleYaw or 0)+0x700)
else
s=0.4+1.4*math.sqrt(k)
o.oFaceAngleYaw=ae((o.oFaceAngleYaw or 0)-0x900)
end
OF.util.optional("obj_scale",nil,o,math.max(0.05,s))
local cg=o.header.gfx
cg.angle.y=o.oFaceAngleYaw
return st.age<a4
end
function G.rewind_hud()
local m=gMarioStates[0]
if m==nil or OF.act.of(m)~=kit.ACT_REWIND or djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local t=m.actionTimer or 0
djui_hud_set_color(70,170,255,64)
djui_hud_render_rect(0,0,w,h)
for i=0,5 do
local y=(h-((t*37+i*h/6)%h))
djui_hud_set_color(200,240,255,56)
djui_hud_render_rect(0,y,w,3)
end
djui_hud_set_color(255,255,255,255)
return true
end
function G.rewind_bar()
local p=cd()
if p==nil or type(p.wearing)~="function"or not p.wearing(kit.ROW_OF.rewind)then return false end
if G.charges>=G.REWIND_CHARGES then return false end
if OF.util.menu_has_screen()or djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local width,height=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local w,h=120,8
local x,y=width*0.5-w*0.5,height*0.88
local share=(G.charges+1-G.recharge/G.REWIND_RECHARGE)/G.REWIND_CHARGES
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,w,aR(share,0,1),{120,220,255},OF.lang.t("Rewind"),{h=h})
return true
end
OF.util.plate(x-5,y-5,w+10,h+10)
OF.util.meter(x,y,w,h,aR(share,0,1),{r=120,g=220,b=255},{r=40,g=40,b=40})
return true
end
G.vine=nil
function G.anchor_of(m)
return m.slideVelX or 0,(m.actionArg or 0)-G.Y_BIAS,m.slideVelZ or 0
end
function G.find_hold(m)
local yaw=m.faceAngle.y or 0
if(m.intendedMag or 0)>8 then yaw=m.intendedYaw or yaw end
local x,y,z=m.pos.x,m.pos.y+120,m.pos.z
for _,f in ipairs(G.VINE_FEELERS)do
local up=math.rad(f[1])
local turn=ae(yaw+f[2]*0x10000/360)
local h=math.cos(up)*G.VINE_RANGE
local dx,dy,dz=sins(turn)*h,math.sin(up)*G.VINE_RANGE,coss(turn)*h
local at=bE(x,y,z,dx,dy,dz)
if at~=nil then
local ex,ey,ez=at.x-m.pos.x,at.y-m.pos.y,at.z-m.pos.z
local d=math.sqrt(ex*ex+ey*ey+ez*ez)
if d>=G.VINE_NEAR and at.y-m.pos.y>=G.VINE_ABOVE then
return at.x,at.y,at.z,d
end
end
end
return nil
end
G.VINE_SKY=760
G.VINE_SKY_MOST=99
G.skyLeft=G.VINE_SKY_MOST
function G.sky_hold(m)
if G.skyLeft<=0 then return nil end
local yaw=m.faceAngle.y or 0
if(m.intendedMag or 0)>8 then yaw=m.intendedYaw or yaw end
local f=G.VINE_FEELERS[1]
local up=math.rad(f[1])
local h=math.cos(up)*G.VINE_SKY
local x=m.pos.x+sins(yaw)*h
local y=m.pos.y+120+math.sin(up)*G.VINE_SKY
local z=m.pos.z+coss(yaw)*h
G.skyLeft=G.skyLeft-1
local ch,ci,cj=x-m.pos.x,y-m.pos.y,z-m.pos.z
return x,y,z,math.sqrt(ch*ch+ci*ci+cj*cj)
end
local function U(m)
local GP=OF.gravplanet
if GP==nil or not GP.on or type(GP.flat)~="function"or GP.flat()then return nil end
if type(GP.in_window)=="function"and GP.in_window(m)then
return{to_world=function(x,y,z)return GP.window_to_world(m,x,y,z)end,
to_here=function(x,y,z)return GP.window_point(m,x,y,z)end}
end
local k,cX,ck,cY,r=GP.planet_of(m.pos.x,m.pos.y,m.pos.z)
if r==nil or r<1 or ck>0.99999 then return nil end
local q={GP.chart(cX,ck,cY)}
return{to_world=function(x,y,z)return GP.to_world(q,x,y,z,k)end,
to_here=function(x,y,z)return GP.to_local(q,x,y,z,k)end,outside=true}
end
G.planet_frame=U
function G.anchor_here(m)
local cl,cm,cn=G.anchor_of(m)
local bL=OF.gravplanet
if bL~=nil and type(bL.window_point)=="function"then return bL.window_point(m,cl,cm,cn)end
return cl,cm,cn
end
function G.start_vine(m)
if kit.ACT_VINE==nil then return false end
local pf=U(m)
if pf~=nil and pf.outside then
local wx,wy,wz=m.pos.x,m.pos.y,m.pos.z
local lx,ly,lz=pf.to_here(wx,wy,wz)
m.pos.x,m.pos.y,m.pos.z=lx,ly,lz
local ok,a,b=pcall(G.start_vine_here,m,pf)
if m.pos.x==lx and m.pos.y==ly and m.pos.z==lz then
m.pos.x,m.pos.y,m.pos.z=wx,wy,wz
else
m.pos.x,m.pos.y,m.pos.z=pf.to_world(m.pos.x,m.pos.y,m.pos.z)
end
if not ok then return false end
return a,b
end
return G.start_vine_here(m,pf)
end
function G.start_vine_here(m,a5)
local a=OF.act.of(m)or 0
if a~=kit.ACT_VINE_FLING and not G.free(m,false)then return false end
if a==kit.ACT_VINE then return false end
if OF.util.has_flag(a,ACT_FLAG_SWIMMING or 0)then return false,"Not under water."end
if m.heldObj~=nil then return false end
local x,y,z,d=G.find_hold(m)
if x==nil then x,y,z,d=G.sky_hold(m)end
if x==nil then
sound("SOUND_ACTION_KEY_SWISH",m)
return false,"Nothing to hold on to up there."
end
local want=d*G.VINE_REEL
local hx,hz=m.pos.x-x,m.pos.z-z
local hl=math.max(1,math.sqrt(hx*hx+hz*hz))
local under=nil
if a5~=nil then
local cZ=OF.gravplanet
local gx,gy,gz=cZ.ground_point(a5.to_world(x+hx/hl*90,y,z+hz/hl*90))
if gx~=nil then
local _
_,under=a5.to_here(gx,gy,gz)
end
else
under=OF.util.optional("find_floor_height",nil,x+hx/hl*90,y-10,z+hz/hl*90)
end
if type(under)=="number"and under>-10000 then
want=math.min(want,y-under-G.VINE_CLEAR)
end
G.vine={len=d,want=math.max(G.VINE_NEAR,d*G.VINE_SHORTEST,want)}
local aO=not OF.util.has_flag(a,ACT_FLAG_AIR or 0)
if a5~=nil then
x,y,z=a5.to_world(x,y,z)
local bM=OF.gravplanet
bM.KEEP_SLIDE=bM.KEEP_SLIDE or{}
bM.KEEP_SLIDE[kit.ACT_VINE]=true
G.vinePlanet=(G.vinePlanet or 0)+1
end
set_mario_action(m,kit.ACT_VINE,math.floor(y+0.5)+G.Y_BIAS)
m.slideVelX,m.slideVelZ=x,z
if aO then
m.vel.y=34
m.pos.y=m.pos.y+4
end
return true
end
function G.vine_sweet(co,vy,cp)
local sp=math.sqrt(co*co+vy*vy+cp*cp)
if sp<4 or vy<=0 then return 0 end
local bN=vy/sp
local w=G.VINE_SWEET_RISE
local cq=math.abs(bN-w)/math.max(w,1-w)
return math.max(0,1-cq)
end
function G.vine_let_go(m,jump)
G.vine=nil
local vx,bp,vz=m.vel.x,m.vel.y,m.vel.z
local speed=math.sqrt(vx*vx+vz*vz)
local aS=G.VINE_FLING*(1+G.VINE_SWEET*G.vine_sweet(vx,bp,vz))
if speed>1 then m.faceAngle.y=OF.util.optional("atan2s",m.faceAngle.y,vz,vx)end
m.forwardVel=math.min(G.VINE_FAST,speed*aS)
local up=bp>0 and bp*aS or bp
up=up+(jump and G.VINE_JUMP_UP or G.VINE_FLING_UP)
m.peakHeight=m.pos.y
set_mario_action(m,kit.ACT_VINE_FLING,jump and 1 or 0)
m.vel.y=up
return true
end
function G.act_vine(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
G.wear_vine_pose(m,t)
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
local v=G.vine
local a6,a0,a7=G.anchor_here(m)
if v==nil then
local cr,cs,ct=m.pos.x-a6,m.pos.y-a0,m.pos.z-a7
v={len=math.max(G.VINE_NEAR,math.sqrt(cr*cr+cs*cs+ct*ct))}
G.vine=v
end
if t==0 then sound("SOUND_ACTION_KEY_SWISH",m)end
if t==G.VINE_SHOOT then sound("SOUND_ACTION_HIT_2",m)end
if t>=G.VINE_SHOOT then
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0)then return G.vine_let_go(m,true)end
if not kit.b_held(m)or not kit.carries(mine(),"vine")then
return G.vine_let_go(m,false)
end
end
local aw=t>=G.VINE_SHOOT
if aw then
m.vel.y=m.vel.y-G.VINE_GRAVITY
local a8=math.min(1,(m.intendedMag or 0)/32)
local X=false
if a8>0.1 then
local sx,sz=sins(m.intendedYaw or 0)*a8,coss(m.intendedYaw or 0)*a8
local cu,c_,cv=ag(m.pos.x-a6,m.pos.y-a0,m.pos.z-a7)
local d=sx*cu+sz*cv
X=sx*m.vel.x+sz*m.vel.z>0
local aP=G.VINE_PUMP*(X and 1 or G.VINE_BACK)
m.vel.x=m.vel.x+(sx-cu*d)*aP
m.vel.y=m.vel.y+(-c_*d)*aP
m.vel.z=m.vel.z+(sz-cv*d)*aP
end
if X and m.pos.y<a0 then
m.vel.x,m.vel.z=m.vel.x*G.VINE_GAIN,m.vel.z*G.VINE_GAIN
elseif not X then
m.vel.x,m.vel.z=m.vel.x*G.VINE_DRAG,m.vel.z*G.VINE_DRAG
end
end
local step=OF.util.optional("perform_air_step",nil,m,0)
if aw then
local c0,c1,c2=m.pos.x-a6,m.pos.y-a0,m.pos.z-a7
local a9,ny,ba,d=ag(c0,c1,c2)
if v.want~=nil and v.len>v.want then v.len=math.max(v.want,v.len-G.VINE_REEL_SPEED)end
if d>v.len then
m.pos.x,m.pos.y,m.pos.z=a6+a9*v.len,a0+ny*v.len,a7+ba*v.len
local out=m.vel.x*a9+m.vel.y*ny+m.vel.z*ba
if out>0 then
local tx,ty,tz=m.vel.x-a9*out,m.vel.y-ny*out,m.vel.z-ba*out
if not v.caught then
v.caught=true
local tl=math.sqrt(tx*tx+ty*ty+tz*tz)
local keep=math.sqrt(tl*tl+G.VINE_CATCH*out*out)
if tl>0.5 then
local k=keep/tl
tx,ty,tz=tx*k,ty*k,tz*k
else
local fx,fz=sins(m.faceAngle.y or 0),coss(m.faceAngle.y or 0)
local dd=fx*a9+fz*ba
local c3,c4,c5=ag(fx-a9*dd,-ny*dd,fz-ba*dd)
tx,ty,tz=c3*keep,c4*keep,c5*keep
end
end
m.vel.x,m.vel.y,m.vel.z=tx,ty,tz
elseif not v.caught then
v.caught=true
end
end
local cw=math.sqrt(m.vel.x*m.vel.x+m.vel.y*m.vel.y+m.vel.z*m.vel.z)
if cw>G.VINE_FAST then
local k=G.VINE_FAST/cw
m.vel.x,m.vel.y,m.vel.z=m.vel.x*k,m.vel.y*k,m.vel.z*k
end
end
local bO=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
if bO>4 then
local want=OF.util.optional("atan2s",m.faceAngle.y,m.vel.z,m.vel.x)
m.faceAngle.y=OF.util.optional("approach_s16_symmetric",want,m.faceAngle.y,want,0x800)
end
m.forwardVel=bO
m.peakHeight=m.pos.y
if step==AIR_STEP_LANDED and kit.b_held(m)then
local cx,cy,cz=m.pos.x-a6,m.pos.y-a0,m.pos.z-a7
local d=math.sqrt(cx*cx+cy*cy+cz*cz)
v.want=math.max(G.VINE_NEAR*0.5,math.min(v.want or v.len,d-G.VINE_LIFT))
m.vel.y=math.max(m.vel.y,0)
m.vel.x,m.vel.z=m.vel.x*0.9,m.vel.z*0.9
elseif step==AIR_STEP_LANDED then
G.vine=nil
set_mario_action(m,bO>12 and ACT_JUMP_LAND or ACT_FREEFALL_LAND,0)
elseif step==AIR_STEP_HIT_WALL then
m.vel.x,m.vel.z=m.vel.x*0.5,m.vel.z*0.5
end
return false
end
G.VINE_SWING_CLIP="of_kit_vine_swing"
G.VINE_SWING_FRAMES=24
G.VINE_POSE_REACH=0.75
G.VINE_POSE_RATE=3
G.poseAt=G.poseAt or{}
function G.vine_phase(dx,dz,yaw,cA)
local bq=dx*sins(yaw)+dz*coss(yaw)
local k=math.max(-1,math.min(1,bq/math.max(1,(cA or 1)*G.VINE_POSE_REACH)))
return(G.VINE_SWING_FRAMES-1)*0.5*(1+k)
end
function G.wear_vine_pose(m,t)
local A=OF.anim
if A==nil or type(A.wear)~="function"then return end
local bP=m.playerIndex or 0
if t<G.VINE_SHOOT then
G.poseAt[bP]=nil
A.wear(m,G.VINE_CLIP,t)
return
end
local c6,c7,c8=G.anchor_of(m)
local dx,dy,dz=m.pos.x-c6,m.pos.y-c7,m.pos.z-c8
local cB=math.sqrt(dx*dx+dy*dy+dz*dz)
local want=G.vine_phase(dx,dz,m.faceAngle.y or 0,cB)
local at=G.poseAt[bP]or want
if want>at then at=math.min(want,at+G.VINE_POSE_RATE)else at=math.max(want,at-G.VINE_POSE_RATE)end
G.poseAt[bP]=at
A.wear(m,G.VINE_SWING_CLIP,math.floor(at+0.5))
end
function G.tilt_to_rope(m)
local ax=R(m)
if ax==nil then return end
local c9,da,db=G.anchor_of(m)
local rx,ry,rz=ag(c9-ax.pos.x,da-ax.pos.y,db-ax.pos.z)
local yaw=m.faceAngle.y or 0
local cC,cD=sins(yaw),coss(yaw)
local bb=rx*cC+rz*cD
local left=rx*cD-rz*cC
local br=OF.util.optional("atan2s",0,ry,bb)or 0
local bs=math.sqrt(ry*ry+bb*bb)
local bQ=OF.util.optional("atan2s",0,bs,-left)or 0
local bd=math.min(1,((m.actionTimer or 0)+1)/G.VINE_SHOOT)
ax.angle.x=ae(br*bd)
ax.angle.y=yaw
ax.angle.z=ae(bQ*bd)
end
function G.act_vine_fling(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
m.peakHeight=m.pos.y
local bR=t<18 and CHAR_ANIM_FORWARD_SPINNING or CHAR_ANIM_GENERAL_FALL
if t==0 then
aE(m,(m.actionArg or 0)==1 and"CHAR_SOUND_YAHOO"or"CHAR_SOUND_HOOHOO")
sound("SOUND_ACTION_SIDE_FLIP_UNK",m)
end
OF.util.optional("common_air_action_step",nil,m,ACT_JUMP_LAND or ACT_FREEFALL_LAND,bR,
AIR_STEP_CHECK_LEDGE_GRAB or 1)
return false
end
G.vines,G.knots,G.handSeen={},{},{}
local aa={x=0,y=0,z=0}
function G.hand_of(m,cE)
local aB=R(m)
local px,py,pz=aB~=nil and aB.pos.x or m.pos.x,aB~=nil and aB.pos.y or m.pos.y,
aB~=nil and aB.pos.z or m.pos.z
local T=G.handSeen[cE]
local bt,hy,bS
if T~=nil and type(get_mario_anim_part_pos)=="function"and MARIO_ANIM_PART_RIGHT_HAND~=nil
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_RIGHT_HAND,aa)then
local ox,oy,oz=aa.x-T[1],aa.y-T[2],aa.z-T[3]
if ox*ox+oy*oy+oz*oz<300*300 then bt,hy,bS=px+ox,py+oy,pz+oz end
end
T=T or{}
T[1],T[2],T[3]=px,py,pz
G.handSeen[cE]=T
if bt==nil then
local dc,de,df=G.anchor_of(m)
local dg,dh,di=ag(dc-px,de-py,df-pz)
bt,hy,bS=px+dg*G.VINE_HAND,py+dh*G.VINE_HAND,pz+di*G.VINE_HAND
end
return bt,hy,bS
end
local function P(list,cF,kind,model,x,y,z)
local o=list[cF]
if not kit.fx_kept(o,kind)then
o=kit.spawn_fx(kind,model,x,y,z)
list[cF]=o
if o==nil then return nil end
end
local cG=kit.live[o]
if cG~=nil then cG.idle=0 end
return o
end
local function put(o,x,y,z,yaw,aT,bf)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,aT,bf
local aC=o.header.gfx
aC.pos.x,aC.pos.y,aC.pos.z=x,y,z
aC.angle.x,aC.angle.y,aC.angle.z=aT,yaw,bf
end
function G.vine_place(m,bT)
local bU,bV,bW=G.hand_of(m,bT)
local bX,bY,bZ=G.anchor_of(m)
local ux,uy,uz,cH=ag(bU-bX,bV-bY,bW-bZ)
local bg=math.min(1,((m.actionTimer or 0)+1)/G.VINE_SHOOT)
if OF.act.of(m)==kit.ACT_VINE_FLING then return end
local b_,sy,b0=ag(uy*0-uz*1,uz*0-ux*0,ux*1-uy*0)
if math.abs(uy)>0.98 then b_,sy,b0=1,0,0 end
local cI,fy,cJ=sy*uz-b0*uy,b0*ux-b_*uz,b_*uy-sy*ux
local yaw,bu,b1=kit.frame_angles(cI,fy,cJ,ux,uy,uz)
local o=P(G.vines,bT,kit.KIND_VINE,G.VINE_MODEL,bU,bV,bW)
if o~=nil then
put(o,bU,bV,bW,yaw,bu,b1)
OF.util.optional("obj_scale_xyz",nil,o,1,math.max(0.05,cH*bg/G.VINE_UNIT),1)
end
if bg>=1 then
local k=P(G.knots,bT,kit.KIND_KNOT,G.KNOT_MODEL,bX,bY,bZ)
if k~=nil then
local y2,p2,r2=kit.frame_angles(cI,fy,cJ,ux,uy,uz)
put(k,bX,bY,bZ,y2,p2,r2)
end
end
end
G.rolls={}
G.rocks={}
G.bumped={}
G.rockSeen={}
G.rockWorn=nil
G.rockUp=false
G.rockFlipAt=nil
local function aM()
return OF.util.optional("get_global_timer",nil)or G.clock or 0
end
function G.rock_flip(m)
if not kit.use_pressed(m)then return false end
local now=aM()
if G.rockFlipAt==now then return false end
G.rockFlipAt=now
G.rockUp=not G.rockUp
return true
end
function kit.rock_body_frame(m)
if m==nil then return false end
if G.rockWorn==nil then
G.rockWorn,G.rockUp=true,false
end
if OF.act.of(m)==kit.ACT_ROCK then return true end
local p=cd()
local bw=p~=nil and p.worn~=nil and p.SLOT_FLOWER~=nil and p.worn[p.SLOT_FLOWER]or nil
if bw==nil and not G.rockUp then G.rock_flip(m)end
if G.rockUp and kit.ACT_ROCK~=nil and G.free(m,false)
and not OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0)and m.heldObj==nil then
G.rock_in(m)
end
return true
end
function G.rock_in(m)
local cK=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)
local dj=sins(m.faceAngle.y or 0)*(m.forwardVel or 0)
local dl=coss(m.faceAngle.y or 0)*(m.forwardVel or 0)
local dm=cK and m.vel.y or 0
set_mario_action(m,kit.ACT_ROCK,0)
m.vel.x,m.vel.y,m.vel.z=dj,dm,dl
sound("SOUND_GENERAL_BIG_POUND",m)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_MIST_CIRCLE or 0)
end
function G.rock_out(m)
if m==nil or OF.act.of(m)~=kit.ACT_ROCK then return false end
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_MIST_CIRCLE or 0)
sound("SOUND_GENERAL_BREAK_BOX",m)
m.vel.y=32
m.forwardVel=math.min(24,math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z))
m.peakHeight=m.pos.y
set_mario_action(m,ACT_FREEFALL,0)
m.vel.y=32
return true
end
function kit.rock_off()
G.rockWorn,G.rockUp=nil,false
G.rock_out(gMarioStates[0])
return true
end
local function ai(m,wall)
if wall==nil or wall.normal==nil then
m.vel.x,m.vel.z=-m.vel.x*G.ROCK_BOUNCE,-m.vel.z*G.ROCK_BOUNCE
return
end
local nx,nz=wall.normal.x,wall.normal.z
local ln=math.sqrt(nx*nx+nz*nz)
if ln<0.01 then return end
nx,nz=nx/ln,nz/ln
local d=m.vel.x*nx+m.vel.z*nz
if d>=0 then return end
m.vel.x=(m.vel.x-2*d*nx)*G.ROCK_BOUNCE
m.vel.z=(m.vel.z-2*d*nz)*G.ROCK_BOUNCE
if-d>18 then
sound("SOUND_GENERAL_BIG_POUND",m)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_HORIZONTAL_STAR or 0)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_SMALL_DAMAGE or 1)
end
end
function G.act_rock(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
aq(m)
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
m.peakHeight=m.pos.y
if G.rockUp and G.rock_flip(m)then
G.rock_out(m)
return true
end
if not G.rockUp then
G.rock_out(m)
return true
end
local bh=m.floorHeight or-11000
local ah=m.pos.y<=bh+4 and m.vel.y<=0
local bG=math.min(1,(m.intendedMag or 0)/32)
if bG>0.1 then
local bi=G.ROCK_PUSH*bG*(ah and 1 or 0.35)
m.vel.x=m.vel.x+sins(m.intendedYaw or 0)*bi
m.vel.z=m.vel.z+coss(m.intendedYaw or 0)*bi
end
local hs=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
if hs>2 then m.faceAngle.y=OF.util.optional("atan2s",m.faceAngle.y,m.vel.z,m.vel.x)end
local now=G.clock or 0
G.burstAt=G.burstAt or-99
if G.burstAt>now then G.burstAt=-99 end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED or 0)and now-G.burstAt>=G.ROCK_BURST_EVERY then
G.burstAt=now
m.vel.x=m.vel.x+sins(m.faceAngle.y)*G.ROCK_BURST
m.vel.z=m.vel.z+coss(m.faceAngle.y)*G.ROCK_BURST
sound("SOUND_ACTION_SPIN",m)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_MIST_CIRCLE or 0)
end
if ah then
local floor=m.floor
if floor~=nil and floor.normal~=nil then
m.vel.x=m.vel.x+floor.normal.x*G.ROCK_SLOPE
m.vel.z=m.vel.z+floor.normal.z*G.ROCK_SLOPE
end
m.vel.x,m.vel.z=m.vel.x*G.ROCK_ROLL,m.vel.z*G.ROCK_ROLL
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0)then
m.vel.y=G.ROCK_JUMP
aE(m,"CHAR_SOUND_HOOHOO")
sound("SOUND_ACTION_TERRAIN_JUMP",m)
end
end
hs=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
if hs>G.ROCK_FAST then
m.vel.x,m.vel.z=m.vel.x*G.ROCK_FAST/hs,m.vel.z*G.ROCK_FAST/hs
hs=G.ROCK_FAST
end
m.forwardVel=hs
if ah and m.vel.y<=0 then
m.vel.y=0
local step=OF.util.optional("perform_ground_step",nil,m)
if step==GROUND_STEP_HIT_WALL or step==GROUND_STEP_HIT_WALL_STOP_QSTEPS then
ai(m,m.wall)
elseif step==GROUND_STEP_LEFT_GROUND then
m.vel.y=0
end
if hs>8 and t%9==0 then sound("SOUND_ENV_BOAT_ROCKING1",m)end
if hs>30 and t%2==0 then J(m,PARTICLE_DUST)end
else
local aU=m.vel.y
local step=OF.util.optional("perform_air_step",nil,m,0)
if step==AIR_STEP_LANDED then
if aU<-24 then
m.vel.y=-aU*G.ROCK_LAND
sound("SOUND_GENERAL_BIG_POUND",m)
J(m,PARTICLE_MIST_CIRCLE)
else
m.vel.y=0
end
elseif step==AIR_STEP_HIT_WALL then
ai(m,m.wall)
end
end
local ay=R(m)
if ay~=nil then
ay.pos.x,ay.pos.y,ay.pos.z=m.pos.x,m.pos.y,m.pos.z
ay.angle.x,ay.angle.y,ay.angle.z=0,m.faceAngle.y,0
end
if hs>=G.ROCK_HIT and t%3==0 then
G.rockSeen[0]=(t%30==0)and{}or(G.rockSeen[0]or{})
kit.strike_near(m.pos.x,m.pos.y+G.ROCK_R,m.pos.z,G.ROCK_REACH,"ATTACK_FAST_ATTACK",
G.rockSeen[0])
if t%15==0 then kit.hit_bowser(m.pos.x,m.pos.y+G.ROCK_R,m.pos.z,0.25)end
end
return false
end
function G.rock_meets_me(m,a1)
if a1==0 then return end
local me=av(a1)
if me==nil or not N(a1)then return end
local speed=m.forwardVel or 0
if speed<G.ROCK_HIT*0.75 then return end
local dx,dy,dz=me.pos.x-m.pos.x,me.pos.y-m.pos.y,me.pos.z-m.pos.z
local aV=G.ROCK_R+50
if dx*dx+dz*dz>aV*aV or dy<-60 or dy>G.ROCK_R*2 then return end
if G.clock-(G.bumped[a1]or-99)<30 then return end
G.bumped[a1]=G.clock
kit.hit_me(a1,m.pos.x,m.pos.z,G.ROCK_BUMP,G.ROCK_BUMP_UP,1)
end
function G.rock_place(m,aQ)
local o=P(G.rocks,aQ,kit.KIND_ROCKBALL,G.ROCK_MODEL,m.pos.x,m.pos.y,m.pos.z)
if o==nil then return end
local aW=R(m)
local x,y,z=m.pos.x,m.pos.y,m.pos.z
if aW~=nil then x,y,z=aW.pos.x,aW.pos.y,aW.pos.z end
local speed=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
if aQ~=0 then speed=m.forwardVel or speed end
local b2=(G.rolls[aQ]or 0)+speed/G.ROCK_R*0x10000/(2*math.pi)
G.rolls[aQ]=ae(b2)
local dn,dp,dq=OF.util.lean_vec(aQ,0,G.ROCK_R-6,0)
local dr,dt,du=OF.util.lean_angles(aQ,G.rolls[aQ],m.faceAngle.y or 0,0)
put(o,x+dn,y+dp,z+dq,dt,dr,du)
end
G.catWorn=nil
G.catOn={}
G.tails={}
G.climbLeft=G.CAT_CLIMB
G.pounced=false
G.wallN=nil
function G.wall_ahead(m,yaw,aX)
local dx,dz=sins(yaw)*aX,coss(yaw)*aX
local at,aG=bE(m.pos.x,m.pos.y+70,m.pos.z,dx,0,dz)
if at==nil or aG.normal==nil then return nil end
local dv=aG.normal.y or 0
if math.abs(dv)>0.35 then return nil end
local b3,b4=aG.normal.x,aG.normal.z
local b5=math.sqrt(b3*b3+b4*b4)
if b5<0.01 then return nil end
return b3/b5,b4/b5,at
end
function kit.cat_body_frame(m)
if m==nil then return false end
if G.catWorn==nil then
G.catWorn=true
sound("SOUND_GENERAL_COIN_SPURT",m)
J(m,PARTICLE_SPARKLES)
end
local a=OF.act.of(m)or 0
local bj=OF.util.has_flag(a,ACT_FLAG_AIR or 0)
if not bj and a~=kit.ACT_CAT_CLIMB then
G.climbLeft=G.CAT_CLIMB
G.pounced=false
end
if G.OURS[a]then return true end
if bj and G.climbLeft>0 and kit.ACT_CAT_CLIMB~=nil and(m.intendedMag or 0)>20
and G.free(m,false)and m.heldObj==nil and(m.vel.y or 0)<40 then
local b6,cL=G.wall_ahead(m,m.intendedYaw or 0,G.CAT_WALL)
if b6~=nil then
local into=-(sins(m.intendedYaw)*b6+coss(m.intendedYaw)*cL)
if into>0.5 then
G.wallN={b6,cL}
set_mario_action(m,kit.ACT_CAT_CLIMB,0)
return true
end
end
end
local p=cd()
local bx=p~=nil and p.worn~=nil and p.SLOT_FLOWER~=nil and p.worn[p.SLOT_FLOWER]or nil
if bj and bx==nil and not G.pounced and kit.ACT_CAT_POUNCE~=nil
and kit.use_pressed(m)
and G.free(m,false)and m.heldObj==nil then
G.start_pounce(m)
return true
end
if(a==ACT_CRAWLING or a==ACT_START_CRAWLING)and kit.ACT_CAT_RUN~=nil and(m.intendedMag or 0)>8 then
set_mario_action(m,kit.ACT_CAT_RUN,0)
return true
end
return true
end
function G.start_pounce(m)
G.pounced=true
local yaw=(m.intendedMag or 0)>8 and(m.intendedYaw or m.faceAngle.y)or m.faceAngle.y
m.faceAngle.y=yaw
m.forwardVel=math.max(m.forwardVel or 0,G.CAT_POUNCE)
m.vel.y=math.max(m.vel.y or 0,0)*0.3+G.CAT_POUNCE_UP
set_mario_action(m,kit.ACT_CAT_POUNCE,0)
m.vel.y=math.max(m.vel.y or 0,G.CAT_POUNCE_UP)
aE(m,"CHAR_SOUND_HOOHOO")
sound("SOUND_ACTION_TWIRL",m)
end
function G.pounce_tilt(t)
local k=math.max(0,math.min(1,(t-G.CAT_POUNCE_HOP+1)/4))
return math.floor(G.CAT_POUNCE_TILT*k)
end
function G.act_cat_pounce(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local aY=m.marioObj~=nil and m.marioObj.header.gfx or nil
if m.playerIndex~=0 then
kit.draw_at(m,m.faceAngle.y)
if aY~=nil then aY.angle.x=G.pounce_tilt(t)end
return false
end
m.peakHeight=math.max(m.peakHeight or m.pos.y,m.pos.y)
if t%2==0 then J(m,PARTICLE_DUST)end
if t>=G.CAT_POUNCE_HOP then
m.forwardVel=math.max(m.forwardVel or 0,G.CAT_POUNCE)
m.vel.y=-m.forwardVel
end
OF.util.optional("common_air_action_step",nil,m,ACT_DIVE_SLIDE or ACT_FREEFALL_LAND,CHAR_ANIM_DIVE,
AIR_STEP_CHECK_LEDGE_GRAB or 1)
if OF.act.of(m)==kit.ACT_CAT_POUNCE and aY~=nil then aY.angle.x=G.pounce_tilt(t)end
return false
end
function G.act_cat_climb(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
bI(m,CHAR_ANIM_RUNNING)
local A=OF.anim
local bk=(m.vel.y or 0)>0
G.climbFrame=G.climbFrame or{}
local bz=m.playerIndex or 0
if bk or G.climbFrame[bz]==nil then G.climbFrame[bz]=t end
if A~=nil and type(A.wear)=="function"then A.wear(m,G.CAT_CLIP,G.climbFrame[bz])end
if bz~=0 then
OF.util.optional("perform_air_step",nil,m,0)
return false
end
local w=G.wallN
if w==nil then
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local yaw=OF.util.optional("atan2s",m.faceAngle.y,-w[2],-w[1])
m.faceAngle.y=yaw
m.peakHeight=m.pos.y
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0)then
G.wallN=nil
m.faceAngle.y=ae(yaw+0x8000)
m.forwardVel=24
set_mario_action(m,ACT_WALL_KICK_AIR,0)
return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED or 0)then
G.wallN=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local b7,cM=G.wall_ahead(m,yaw,G.CAT_WALL+20)
if b7==nil then
G.wallN=nil
set_mario_action(m,ACT_FREEFALL,0)
m.vel.y=G.CAT_TOP_UP
OF.util.optional("mario_set_forward_vel",nil,m,14)
return false
end
w[1],w[2]=b7,cM
local up=(m.intendedMag or 0)>12
if up and G.climbLeft>0 then
G.climbLeft=G.climbLeft-1
m.vel.y=G.CAT_CLIMB_SPEED*(0.55+0.45*math.min(1,G.climbLeft/G.CAT_CLIMB*1.6))
if t%6==2 then sound("SOUND_ACTION_TERRAIN_STEP",m)end
else
m.vel.y=G.climbLeft>0 and-2 or G.CAT_SLIDE
if t%3==0 then J(m,PARTICLE_DUST)end
end
m.forwardVel=0
m.vel.x=-b7*G.CAT_HUG
m.vel.z=-cM*G.CAT_HUG
local step=OF.util.optional("perform_air_step",nil,m,0)
if step==AIR_STEP_LANDED then
G.wallN=nil
set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)
end
return false
end
function G.act_cat_run(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
local z=OF.util.has_flag(m.input or 0,INPUT_Z_DOWN or 0)
local aZ=math.min(1,(m.intendedMag or 0)/32)
if G.catWorn==nil then
set_mario_action(m,aZ>0.1 and ACT_WALKING or ACT_IDLE,0)
return false
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0)then
do
m.vel.y=30
G.start_pounce(m)
m.vel.y=30
return false
end
end
if not z then
set_mario_action(m,aZ>0.1 and ACT_WALKING or ACT_IDLE,0)
return false
end
if aZ<=0.1 and(m.forwardVel or 0)<4 then
set_mario_action(m,ACT_STOP_CRAWLING or ACT_CROUCHING,0)
return false
end
m.faceAngle.y=OF.util.optional("approach_s16_symmetric",m.intendedYaw,m.faceAngle.y,m.intendedYaw,
G.CAT_RUN_TURN)
m.forwardVel=OF.util.optional("approach_f32",m.forwardVel,m.forwardVel or 0,G.CAT_RUN*aZ,2.2,3.0)
m.vel.x=sins(m.faceAngle.y)*m.forwardVel
m.vel.z=coss(m.faceAngle.y)*m.forwardVel
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=OF.util.optional("perform_ground_step",nil,m)
if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)
return false
elseif step==GROUND_STEP_HIT_WALL then
m.forwardVel=0
end
OF.util.optional("set_character_anim_with_accel",nil,m,CHAR_ANIM_CRAWLING,
math.floor(math.max(0x10000,(m.forwardVel or 0)*0.16*0x10000)))
if t%7==0 and(m.forwardVel or 0)>10 then J(m,PARTICLE_DUST)end
return false
end
function kit.cat_off(dw)
G.catWorn=nil
return true
end
function G.cat_look()
local p=cd()
if p==nil or type(p.carrying)~="function"then return end
for bA=0,(MAX_PLAYERS or 16)-1 do
local gi=aJ(bA)
local on=gi~=nil and gNetworkPlayers[bA].connected and p.carrying(gi,"bellsuit")==true
and not(kit.stands_down~=nil and kit.stands_down(bA))
G.catOn[bA]=on or nil
end
if not G.granting then G.register_ears(G.ears_model())end
G.carries_watch=p.carrying(mine(),"rewindwatch")==true
end
G.TAIL_BACK={[0]=17,[1]=17,[2]=12,[3]=17,[4]=26}
G.TAIL_ROOT_UP=26+5
G.TAIL_ROOT_IN=6.5
G.SEAT_BACK={[0]=19,[1]=19,[2]=14,[3]=19,[4]=28}
G.SEAT_UP={[0]=6,[1]=6,[2]=4,[3]=6,[4]=6}
local aj,ab={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.seat_point(m,dA,az,yaw,scale)
if az==nil or az[1]==nil or m==nil or type(get_mario_anim_part_pos)~="function"
or MARIO_ANIM_PART_BUTT==nil or MARIO_ANIM_PART_TORSO==nil then
return nil
end
if not get_mario_anim_part_pos(m,MARIO_ANIM_PART_BUTT,aj)
or not get_mario_anim_part_pos(m,MARIO_ANIM_PART_TORSO,ab)then
return nil
end
local dx,dy,dz=aj.x-ab.x,aj.y-ab.y,aj.z-ab.z
if dx*dx+dy*dy+dz*dz>(120*scale)^2 then return nil end
local cN=kit.char_of(dA)or 0
local cO,cP=sins(yaw or 0),coss(yaw or 0)
local back=(G.SEAT_BACK[cN]or G.SEAT_BACK[0])*scale
local up=(G.SEAT_UP[cN]or G.SEAT_UP[0])*scale
local dB,dC,dD=az[1]+dx-cO*back,az[2]+dy+up,az[3]+dz-cP*back
return dB+cO*G.TAIL_ROOT_IN*scale,dC+G.TAIL_ROOT_UP*scale,dD+cP*G.TAIL_ROOT_IN*scale
end
function G.tail_point(m,cQ)
local x,y,z,yaw,a_,bl,scale,f,u,_,ap=kit.pack_frame(m)
scale=scale or 1
local cR=kit.char_of(cQ)or 0
local aD=(m.marioObj~=nil and m.marioObj.header.gfx.angle.y)or m.faceAngle.y or 0
local b8,cS,cT=nil,nil,nil
if not OF.util.on_planet()then b8,cS,cT=G.seat_point(m,cQ,ap,aD,scale)end
if b8~=nil then
return b8,cS,cT,aD,0,0,scale
end
if ap~=nil and ap[1]~=nil and f~=nil and u~=nil then
local back=(G.TAIL_BACK[cR]or G.TAIL_BACK[0])*scale
local up,bn=G.TAIL_ROOT_UP*scale,G.TAIL_ROOT_IN*scale
x=ap[1]-f[1]*back+u[1]*up+f[1]*bn
y=ap[2]-f[2]*back+u[2]*up+f[2]*bn
z=ap[3]-f[3]*back+u[3]*up+f[3]*bn
return x,y,z,yaw,a_,bl,scale
end
local aH=G.TAIL_DROP[cR]or 0
if aH~=0 and u~=nil then
x,y,z=x-u[1]*aH*scale,y-u[2]*aH*scale,z-u[3]*aH*scale
end
return x,y,z,yaw,a_,bl,scale
end
function G.tail_place(m,a2)
if not G.catOn[a2]or OF.act.of(m)==kit.ACT_ROCK or not N(a2)then
local aI=G.tails[a2]
if aI~=nil and OF.util.alive(aI)and kit.live[aI]~=nil then kit.remove(aI)end
G.tails[a2]=nil
return
end
if type(kit.pack_frame)~="function"then return end
local x,y,z,yaw,bB,b9,scale=G.tail_point(m,a2)
local o=P(G.tails,a2,kit.KIND_TAIL,G.CAT_TAIL,x,y,z)
if o==nil then return end
put(o,x,y,z,yaw,bB,b9)
OF.util.optional("obj_scale",nil,o,scale or 1)
end
G.earsModel=nil
function G.ears_model()
if G.earsModel~=nil then return G.earsModel end
if OF.util.optional("mod_file_exists",false,"actors/"..G.CAT_EARS..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.CAT_EARS)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then G.earsModel=id end
end
G.earsModel=G.earsModel or false
return G.earsModel
end
function G.register_ears(model)
local H=OF.hats
if H==nil or H.GRANT_ITEMS==nil or type(model)~="number"then return false end
H.GRANT_ITEMS[G.CAT_KEY]={key=G.CAT_KEY,name="Cat ears",
model=model,lift=G.CAT_LIFT[0],liftOf=G.CAT_LIFT,scale=1.0}
if not G.granting then
G.granting=true
table.insert(H.GRANTERS,function(dE)
if G.catOn[dE]then return G.CAT_KEY end
return nil
end)
end
return true
end
kit.EXTRA=kit.EXTRA or{}
kit.EXTRA.rewind=function(m,ca)
if not ca then return false end
return G.start_rewind(m)
end
kit.EXTRA.vine=function(m,cb)
if not cb then return false end
return G.start_vine(m)
end
if kit.ACT_REWIND~=nil then at_load("hook_mario_action",kit.ACT_REWIND,{every_frame=G.act_rewind})end
if kit.ACT_VINE~=nil then at_load("hook_mario_action",kit.ACT_VINE,{every_frame=G.act_vine})end
if kit.ACT_VINE_FLING~=nil then
at_load("hook_mario_action",kit.ACT_VINE_FLING,{every_frame=G.act_vine_fling})
end
if kit.ACT_ROCK~=nil then at_load("hook_mario_action",kit.ACT_ROCK,{every_frame=G.act_rock})end
if kit.ACT_CAT_CLIMB~=nil then
at_load("hook_mario_action",kit.ACT_CAT_CLIMB,{every_frame=G.act_cat_climb})
end
if kit.ACT_CAT_POUNCE~=nil then
at_load("hook_mario_action",kit.ACT_CAT_POUNCE,{every_frame=G.act_cat_pounce})
end
if kit.ACT_CAT_RUN~=nil then at_load("hook_mario_action",kit.ACT_CAT_RUN,{every_frame=G.act_cat_run})end
kit.FX_EXTRA=kit.FX_EXTRA or{}
local function ak(o,cc)
cc.idle=(cc.idle or 0)+1
return cc.idle<=2
end
kit.FX_EXTRA[kit.KIND_DIAL]=G.dial_frame
kit.FX_EXTRA[kit.KIND_VINE]=ak
kit.FX_EXTRA[kit.KIND_KNOT]=ak
kit.FX_EXTRA[kit.KIND_ROCKBALL]=ak
kit.FX_EXTRA[kit.KIND_TAIL]=ak
G.seen={}
function G.entered(m,bC,al,was)
if al==kit.ACT_REWIND and N(bC)then
G.dial(m.pos.x,m.pos.y,m.pos.z,false)
sound("SOUND_MENU_REVERSE_PAUSE",m)
elseif was==kit.ACT_REWIND and N(bC)then
G.dial(m.pos.x,m.pos.y,m.pos.z,true)
sound("SOUND_GENERAL_VANISH_SFX",m)
J(m,PARTICLE_SPARKLES)
end
if al==kit.ACT_VINE and bC~=0 then G.handSeen[bC]=nil end
if(was==kit.ACT_VINE or was==kit.ACT_CAT_CLIMB)and al~=was then
local A=OF.anim
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
if was==kit.ACT_VINE then J(m,PARTICLE_LEAF)end
end
if al==kit.ACT_VINE then J(m,PARTICLE_LEAF)end
end
function G.watch(m)
local li=m.playerIndex or 0
local O=OF.act.of(m)
local was=G.seen[li]
if G.catOn[li]or G.tails[li]~=nil then G.tail_place(m,li)end
if not G.OURS[O]and not G.OURS[was or 0]then
G.seen[li]=O
return
end
if O~=was then
G.seen[li]=O
G.entered(m,li,O,was)
end
if O==kit.ACT_REWIND then
local body=m.marioBodyState
if body~=nil then
body.modelState=(MODEL_STATE_ALPHA or 0x100)+((m.actionTimer or 0)%4<2 and 0x60 or 0x90)
end
if(m.actionTimer or 0)%2==0 then J(m,PARTICLE_SPARKLES)end
elseif O==kit.ACT_VINE then
G.tilt_to_rope(m)
if N(li)then G.vine_place(m,li)end
elseif O==kit.ACT_ROCK then
aq(m)
if N(li)then
G.rock_place(m,li)
G.rock_meets_me(m,li)
end
end
end
G.clock=0
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
if(m.playerIndex or 0)==0 then
G.clock=G.clock+1
if G.clock%G.CAT_LOOK==0 then G.cat_look()end
if G.skyLeft<G.VINE_SKY_MOST and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then
G.skyLeft=G.VINE_SKY_MOST
end
G.watch_frame(m)
end
G.watch(m)
end)
function G.allow_water(m,am)
if m==nil or m.playerIndex~=0 or am then return nil end
if kit.ACT_REWIND~=nil and OF.act.of(m)==kit.ACT_REWIND then return false end
return nil
end
hook_event(HOOK_ALLOW_FORCE_WATER_ACTION,function(m,ao)
if G.allow_water(m,ao)==false then return false end
end)
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()
G.rewind_hud()
end,{group="FREE"})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.vine,G.rewind,G.wallN=nil,nil,nil
G.track_reset()
G.vines,G.knots,G.rocks,G.tails,G.seen,G.handSeen={},{},{},{},{},{}
end)
function kit.plus_ready()return G.watch~=nil end
