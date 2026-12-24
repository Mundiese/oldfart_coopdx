local X=OF.bind("get_global_timer")
OF=OF or{}
local K={}
K.ROLE_RACE="racing"
K.ROLE_HOME="home"
K.FINISH_RADIUS=400
K.SEED_KEY="ofM_RcSeed"
K.GRID_KEY="ofM_RcGrid"
K.ORDER_KEY="ofM_RcOrder"
K.KO_KEY="ofM_RcKo"
K.ROW_KEY="ofRcState"
K.PACKET_FIRE="ofRcFire"
K.PACKET_HIT="ofRcHit"
K.PACKET_ZAP="ofRcZap"
K.PACKET_STEAL="ofRcSteal"
K.PACKET_ORBIT="ofRcOrbit"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
function K.ride()return OF.shellride or{}end
K.HIT_SPIN,K.HIT_TUMBLE,K.HIT_LAUNCH=1,2,3
OF.gm_shellrace=OF.gm_shellrace or{}
local racer=OF.gm_shellrace
racer.HIT_SPIN,racer.HIT_TUMBLE,racer.HIT_LAUNCH=K.HIT_SPIN,K.HIT_TUMBLE,K.HIT_LAUNCH
K.PUSH_OFF=30.0
K.TOP_SPEED=64.0
K.BOOST_SPEED=96.0
K.BASE_MULT=1.2
OF.gm_shellrace_K_BASE=function()return K.BASE_MULT end
K.BOOST_MULT=22
K.PANEL_MULT,K.PANEL_FRAMES=18,60
K.MUSHROOM_MULT,K.MUSHROOM_FRAMES=22,45
K.STAR_MULT,K.STAR_FRAMES=8,300
K.STAR_FLICKER=3
K.GOLDEN_FRAMES=40
K.SND={
pickup="SOUND_MENU_COLLECT_SECRET",
boost="SOUND_GENERAL_BOING2",
bounce="SOUND_ACTION_BONK",
explode="SOUND_GENERAL2_BOBOMB_EXPLOSION",
hit="SOUND_MARIO_ATTACKED",
smash="SOUND_GENERAL_BREAK_BOX",
lay="SOUND_ACTION_THROW",
}
local function bW(key,hj)
local sound=_G[K.SND[key]or""]
if sound==nil or OF.gamemodes==nil then return false end
if hj~=nil then
return OF.gamemodes.round_sound_throttled("rc"..key,3,sound,hj)~=nil
end
return OF.gamemodes.round_sound(sound)~=nil
end
racer.sfx=bW
K.SHRUNK_SPEED=40.0
K.SPEED_CEILING=140.0
racer.SPEED_CEILING=K.SPEED_CEILING
K.COIN_BONUS=0.008
K.COIN_MOST=10
K.COINS_PER_HIT,K.COINS_LIGHT,K.COINS_FALL=3,1,3
K.COIN_NUDGE_FRAMES,K.COIN_NUDGE=8,3
K.COIN_LOST_SHOWN=45
local J={
boost=0,
invul=0,
bill=0,
pow=0,
fire=0,
swerve=0,
squash=0,
horn=0,
starred=0,
golden=0,
shrunk=0,
boo=0,
shield=0,
carried=0,
spin=0,
}
racer.fx=J
local coins=0
K.CLASSES={["50"]=1.0,["100"]=1.12,["150"]=1.25}
racer.CLASSES=K.CLASSES
function racer.class_factor()
local hA=OF.util.asks(OF.gamemodes,"option_now")
and OF.gamemodes.option_now("class")or nil
return K.CLASSES[tostring(hA or"50")]or 1.0
end
local aK=K.BOOST_MULT
racer.boostSrc=nil
function racer.give_boost(frames,dh,src)
dh=dh or K.BOOST_MULT
if J.boost>0 and dh<aK then return false end
if J.boost>0 and dh==aK then
if frames<=J.boost then return false end
end
aK=dh
racer.boostSrc=src
J.boost=frames
return true
end
function racer.boost_source()return J.boost>0 and racer.boostSrc or nil end
K.SPINY_DODGE={mushroom=true,golden=true,pad=true}
function racer.spiny_dodges()
return J.boost>0 and K.SPINY_DODGE[racer.boostSrc or""]==true
end
function racer.boost_power()return J.boost>0 and aK or 0 end
function racer.class_top()
return K.TOP_SPEED*K.BASE_MULT*racer.class_factor()
end
function racer.coin_factor()
return 1+K.COIN_BONUS*math.min(coins,K.COIN_MOST)
end
function racer.top_speed()
return K.TOP_SPEED*K.BASE_MULT*racer.class_factor()*racer.coin_factor()
end
local function ch(m)
local v=m.forwardVel or 0
local top=racer.top_speed()
local fV=(m.intendedMag or 0)>=28
if fV and v>=K.TOP_SPEED-1 and v<top then
v=math.min(top,v+1.5)
end
if J.boost>0 then
v=math.max(v,math.min(K.SPEED_CEILING,top+aK*racer.coin_factor()))
end
if J.shrunk>0 then v=math.min(v,K.SHRUNK_SPEED)end
if v>K.SPEED_CEILING then v=K.SPEED_CEILING end
m.forwardVel=v
end
racer.shape_speed=ch
K.DRIFT_MIN_SPEED=40
K.DRIFT_TURN=0x100
K.DRIFT_TIERS={{at=30,boost=25,add=14},{at=75,boost=45,add=18},
{at=125,boost=62,add=22}}
local aQ={charge=0,held=false,lastYaw=nil,tier=0,dir=nil,sum=0,peak=0}
racer.BUTTONS={hop=A_BUTTON or 0x8000,item=B_BUTTON or 0x4000}
racer.drift=aQ
function racer.drift_reset()
aQ.held,aQ.charge,aQ.tier,aQ.lastYaw=false,0,0,nil
aQ.dir,aQ.sum,aQ.peak=nil,0,0
end
function racer.drift_step(st,z,speed,yaw)
local delta=0
if st.lastYaw~=nil then
delta=((yaw-st.lastYaw+0x8000)%0x10000)-0x8000
end
st.lastYaw=yaw
if z and speed>=K.DRIFT_MIN_SPEED then
if not st.held then st.dir,st.sum,st.peak=nil,0,0 end
st.held=true
if st.dir==nil and math.abs(delta)>=K.DRIFT_TURN then st.dir=delta>0 and 1 or-1 end
if st.dir~=nil then
local along=delta*st.dir
st.sum=st.sum+along
if along>=K.DRIFT_TURN and st.sum>st.peak then st.charge=st.charge+1 end
if st.sum>st.peak then st.peak=st.sum end
end
local tier=0
for i,t in ipairs(K.DRIFT_TIERS)do
if st.charge>=t.at then tier=i end
end
local f3=tier>st.tier
if f3 then st.tier=tier end
return tier,0,f3
end
local ik=(st.held and st.tier>0 and not z)and st.tier or 0
st.held,st.charge,st.tier=false,0,0
st.dir,st.sum,st.peak=nil,0,0
return 0,ik,false
end
function racer.drift_buttons(pad,m)
if pad==nil then return false end
local d0=K.ride()
if m~=nil and m.playerIndex==0 and type(d0.slide)=="table"then
return d0.slide.on==true
end
local gP=type(d0.buttons)=="function"and d0.buttons().brake or X_BUTTON or 0x0040
return OF.util.has_flag(pad.buttonDown or 0,gP)
end
function racer.drift_frame(m)
local z=racer.drift_buttons(m.controller,m)
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local tier,fy,hB=racer.drift_step(aQ,z,m.forwardVel or 0,yaw)
if hB then
OF.gamemodes.round_sound(tier==1 and SOUND_GENERAL_SWISH_AIR or SOUND_GENERAL_SWISH_AIR_2)
OF.util.optional("queue_rumble_data_mario",nil,m,3,20+20*tier)
end
if aQ.held then return 0 end
local d1=0
if fy>0 then
d1=K.DRIFT_TIERS[fy].boost
racer.give_boost(d1,K.DRIFT_TIERS[fy].add or K.BOOST_MULT)
OF.gamemodes.round_sound(SOUND_ACTION_FLYING_FAST)
racer.turbo_go(aQ,fy,true)
end
return d1
end
K.DRIFT_FX={every=3,back=44,side=36,up=14,life=9,
looks={{model="E_MODEL_SPARKLES",scale=0.45},{model="of_drift_blue_geo",scale=1.1},
{model="of_drift_orange_geo",scale=1.25},{model="of_drift_pink_geo",scale=1.45}},
turbo={back=70,up=22,every=2,scale=1.25,life=7},
fov={0x500,0x50,0x400},rumble={4,60}}
racer.driftOf={}
function racer.drift_look(gQ)
if gQ==nil or not gQ.held or gQ.dir==nil then return nil end
return math.min(#K.DRIFT_FX.looks,(gQ.tier or 0)+1)
end
function racer.turbo_go(il,hk,mine)
il.turbo,il.turboTier=K.DRIFT_TIERS[hk].boost,hk
if mine then
local F=K.DRIFT_FX
OF.util.optional("set_fov_shake",nil,F.fov[1],F.fov[2],F.fov[3])
local m=gMarioStates[0]
if m~=nil then OF.util.optional("queue_rumble_data_mario",nil,m,F.rumble[1],F.rumble[2])end
end
end
local function cq(name)
local game=rawget(_G,name)
if type(game)=="number"then return game end
if OF.util.asks(OF.kit,"model_id")then return OF.kit.model_id(name)end
return nil
end
racer.model_of=cq
local function eB(m,back,side,up)
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)/32768*math.pi
local s,c=math.sin(yaw),math.cos(yaw)
return m.pos.x-s*back+c*side,m.pos.y+up,m.pos.z-c*back-s*side
end
racer.fxTick=0
function racer.drift_fx_frame()
local F=K.DRIFT_FX
racer.fxTick=racer.fxTick+1
local f4=K.ride()
local ground=f4~=nil and f4.RIDE_GROUND or nil
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local cB=nil
if i==0 then
cB=aQ
elseif racer.riding~=nil and racer.riding(i)and m~=nil and m.pos~=nil then
cB=racer.driftOf[i]
if cB==nil then
cB={charge=0,held=false,lastYaw=nil,tier=0,dir=nil,sum=0,peak=0}
racer.driftOf[i]=cB
end
if ground~=nil and m.action==ground then
local _,hl=racer.drift_step(cB,racer.drift_buttons(m.controller,m),m.forwardVel or 0,
m.faceAngle~=nil and m.faceAngle.y or 0)
if hl>0 then racer.turbo_go(cB,hl,false)end
end
else
racer.driftOf[i]=nil
end
if cB~=nil and m~=nil and m.pos~=nil then
local look=racer.drift_look(cB)
if look~=nil and(racer.fxTick+i)%F.every==0 then
local L=F.looks[look]
local side=((racer.fxTick//F.every)%2==0)and F.side or-F.side
local x,y,z=eB(m,F.back,side,F.up)
if OF.util.puff(cq(L.model),x,y,z,L.scale,F.life,2.5,0.4)~=nil then n=n+1 end
end
if(cB.turbo or 0)>0 then
cB.turbo=cB.turbo-1
local im=F.turbo
if cB.turbo%im.every==0 then
local L=F.looks[math.min(#F.looks,(cB.turboTier or 1)+1)]
local x,y,z=eB(m,im.back,0,im.up)
if OF.util.puff(cq(L.model),x,y,z,im.scale,im.life,0.5,0.3)~=nil then n=n+1 end
end
end
end
end
return n
end
function racer.shape_ride(m,io)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.is_over()then return end
if not io then
racer.drift_frame(m)
ch(m)
elseif J.boost>0 then
local f5=math.min(K.SPEED_CEILING,racer.top_speed()+aK*racer.coin_factor())
if(m.forwardVel or 0)<f5 then m.forwardVel=f5 end
end
end
bhvOfTrackMarker=at_load("hook_behavior",nil,OBJ_LIST_LEVEL,false,nil,nil,
"bhvOfTrackMarker")
racer.MARKER=bhvOfTrackMarker
K.KIND={
START=1,SLOT=2,INFO=3,
GATE=16,ALT=17,RESPAWN=18,
BOX=32,COIN=33,
BOOST=64,OUT=80,BATTLE=96,
}
racer.KIND=K.KIND
K.GATE_NO_RESPAWN,K.GATE_OWN_YAW,K.GATE_TALL=1,2,4
K.INFO_BATTLE,K.INFO_WATER_DEADLY,K.INFO_LAVA_DEADLY=1,2,4
K.METRE=100
K.PAD_LIFT_MOST=120
K.GATES_FEWEST=8
K.GATE_BELOW,K.GATE_ABOVE,K.GATE_ABOVE_TALL=300,1500,4000
local function decode(params)
local p=math.floor(tonumber(params)or 0)&0xFFFFFFFF
return(p>>24)&0xFF,(p>>16)&0xFF,(p>>8)&0xFF,p&0xFF
end
racer.decode=decode
local function has(flags,bit)
return math.floor((flags or 0)/bit)%2==1
end
local function aX()
local list={}
if bhvOfTrackMarker==nil or obj_get_first_with_behavior_id==nil then
return list
end
local o=obj_get_first_with_behavior_id(bhvOfTrackMarker)
local guard=0
while o~=nil and guard<2000 do
guard=guard+1
local kind,num,a,b=decode(o.oBehParams)
table.insert(list,{kind=kind,num=num,a=a,b=b,
x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0,
yaw=o.oFaceAngleYaw or 0})
o=obj_get_next_with_same_behavior_id(o)
end
return list
end
racer.read_markers=aX
local function aR(dx,dz)
local f6=math.sqrt(dx*dx+dz*dz)
if f6<1 then return 0,1 end
return dx/f6,dz/f6
end
local function bd(nx,nz)
return math.floor(atan2s(nz,nx)or 0)
end
K.GATE_FEEL_STEP=100
K.GATE_FEEL_MOST=4000
K.GATE_EDGE=150
function racer.gate_edge(g,side)
local sx,sz=g.nz*side,-g.nx*side
local ip,py,iq=g.x,g.y,g.z
local reach=0
for d=K.GATE_FEEL_STEP,K.GATE_FEEL_MOST,K.GATE_FEEL_STEP do
local x,z=g.x+sx*d,g.z+sz*d
local y=K.road_floor(x,g.y,z)
if y==nil or math.abs(y-g.y)>K.GATE_BELOW then break end
if K.road_wall(ip,py,iq,x,y,z)then break end
ip,py,iq=x,y,z
reach=d
end
return reach
end
K.GATE_SHIFT_MOST=300
K.GATE_WIDEN_MOST=2.5
function racer.fit_gate(g)
if g==nil or K.road_floor(g.x,g.y,g.z)==nil then return g end
local right,left=racer.gate_edge(g,1),racer.gate_edge(g,-1)
local f7=right+left+2*K.GATE_EDGE
if f7<=g.w then return g end
local c4=(right-left)/2
c4=math.max(-K.GATE_SHIFT_MOST,math.min(K.GATE_SHIFT_MOST,c4))
g.x,g.z=g.x+g.nz*c4,g.z-g.nx*c4
g.w=math.min(f7,g.w*K.GATE_WIDEN_MOST)
return g
end
local function aG(list)
local eC=K.GATES_FEWEST
local starts,c5,gates,f8,di={},{},{},{},{}
local cC,boxes,dO,boosts,f9,battle={},{},{},{},{},{}
for _,mk in ipairs(list)do
if mk.kind==K.KIND.START then table.insert(starts,mk)
elseif mk.kind==K.KIND.INFO then table.insert(c5,mk)
elseif mk.kind==K.KIND.GATE then table.insert(gates,mk)
elseif mk.kind==K.KIND.ALT then table.insert(f8,mk)
elseif mk.kind==K.KIND.RESPAWN then di[mk.num]=mk
elseif mk.kind==K.KIND.SLOT then cC[mk.num]=mk
elseif mk.kind==K.KIND.BOX then table.insert(boxes,mk)
elseif mk.kind==K.KIND.COIN then table.insert(dO,mk)
elseif mk.kind==K.KIND.BOOST then table.insert(boosts,mk)
elseif mk.kind==K.KIND.OUT then table.insert(f9,mk)
elseif mk.kind==K.KIND.BATTLE then table.insert(battle,mk)
end
end
if#c5~=1 then
return nil,#c5==0 and"This track has no INFO marker."
or"This track has more than one INFO marker."
end
local info=c5[1]
if has(info.b,K.INFO_BATTLE)then
return nil,"This is a battle arena; Battle is not built yet."
end
if#starts~=1 then
return nil,#starts==0 and"This track has no START marker."
or"This track has more than one START marker."
end
if#gates<eC then
return nil,OF.lang.fill("This track has @ gates; it needs @.",
#gates,eC)
end
local cc={}
for _,g in ipairs(gates)do
if cc[g.num]~=nil then
return nil,OF.lang.fill("Gate @ is on this track twice.",g.num)
end
cc[g.num]=g
end
for n=0,#gates-1 do
if cc[n]==nil then
return nil,OF.lang.fill("Gate @ is missing from this track.",n)
end
end
local count=#gates
local track={
kind="lap",
gates={},
laps=info.num>0 and info.num or 3,
par=info.a>0 and info.a or 45,
waterDeadly=has(info.b,K.INFO_WATER_DEADLY),
lavaDeadly=has(info.b,K.INFO_LAVA_DEADLY),
boxes={},coins={},boosts={},outs={},slots={},
}
for n=0,count-1 do
local g=cc[n]
local before=cc[(n-1)%count]
local after=cc[(n+1)%count]
local nx,nz=aR(after.x-before.x,after.z-before.z)
if has(g.b,K.GATE_OWN_YAW)or(g.yaw or 0)%0x10000~=0 then
local ox=math.sin(g.yaw*math.pi/0x8000)
local oz=math.cos(g.yaw*math.pi/0x8000)
if ox*nx+oz*nz<0 and not has(g.b,K.GATE_OWN_YAW)then ox,oz=-ox,-oz end
nx,nz=ox,oz
end
local back=di[n]
table.insert(track.gates,{
num=n,x=g.x,y=g.y,z=g.z,
w=(g.a>0 and g.a or 16)*K.METRE,
nx=nx,nz=nz,
above=has(g.b,K.GATE_TALL)and K.GATE_ABOVE_TALL or K.GATE_ABOVE,
noRespawn=has(g.b,K.GATE_NO_RESPAWN),
respawn=back~=nil and{x=back.x,y=back.y,z=back.z}or nil,
alts={},
})
end
for _,a in ipairs(f8)do
local main=track.gates[a.num+1]
if main~=nil then
table.insert(main.alts,{x=a.x,y=a.y,z=a.z,
w=(a.a>0 and a.a or 16)*K.METRE,nx=main.nx,nz=main.nz,
above=has(a.b,K.GATE_TALL)and K.GATE_ABOVE_TALL or K.GATE_ABOVE})
end
end
for _,g in ipairs(track.gates)do
racer.fit_gate(g)
for _,ir in ipairs(g.alts)do racer.fit_gate(ir)end
end
local s=starts[1]
local iu=track.gates[1]
track.start={x=s.x,y=s.y,z=s.z,nx=iu.nx,nz=iu.nz,
width=(s.a>0 and s.a or 12)*K.METRE,
row=(s.b>0 and s.b or 4)*K.METRE}
for n=1,16 do
if cC[n]~=nil then
track.slots[n]={x=cC[n].x,y=cC[n].y,z=cC[n].z}
end
end
for _,b in ipairs(boxes)do
table.insert(track.boxes,{x=b.x,y=b.y,z=b.z,extra=has(b.b,1)})
end
for _,c in ipairs(dO)do
table.insert(track.coins,{x=c.x,y=c.y,z=c.z})
end
for _,b in ipairs(boosts)do
local nx,nz,best=0,1,math.huge
for _,g in ipairs(track.gates)do
local d=(g.x-b.x)^2+(g.z-b.z)^2
if d<best then best,nx,nz=d,g.nx,g.nz end
end
local by=b.y
local top=find_floor_height~=nil and find_floor_height(b.x,b.y+K.PAD_LIFT_MOST,b.z)or nil
if type(top)=="number"and top>by and top-by<=K.PAD_LIFT_MOST then by=top end
table.insert(track.boosts,{x=b.x,y=by,z=b.z,
r=math.max(b.a,b.b,2)*K.METRE*0.5,nx=nx,nz=nz})
end
for _,o in ipairs(f9)do
table.insert(track.outs,{x=o.x,y=o.y,z=o.z,
r=math.max(o.a,1)*K.METRE,h=math.max(o.b,1)*K.METRE})
end
return track,nil
end
racer.track_from_markers=aG
K.LINE_BOX_ROWS={0.3,0.6,0.85}
K.LINE_COIN_LINES={0.15,0.45,0.72}
K.LINE_BOX_GAP=300
K.LINE_COIN_GAP=200
K.LINE_FLOOR_REACH=1500
K.LINE_BOOSTS={0.22,0.52,0.78}
K.LINE_BOOST_R=300
local function ad(x,y,z)
if find_floor_height==nil then return y end
local h=find_floor_height(x,y+400,z)
if h==nil or h<-10000 then return nil end
if math.abs(h-y)>K.LINE_FLOOR_REACH then return nil end
return h
end
local function bu(from,to)
if from==nil or to==nil then return nil,"This level has no flagpole in it."end
local dx,dy,dz=to.x-from.x,to.y-from.y,to.z-from.z
local length=math.sqrt(dx*dx+dy*dy+dz*dz)
if length<1 then return nil,"This level has no flagpole in it."end
local nx,nz=aR(dx,dz)
local track={
kind="line",laps=1,gates={},length=length,
par=math.max(30,math.floor(length/400)),
goal={x=to.x,y=to.y,z=to.z},
from={x=from.x,y=from.y,z=from.z},
start={x=from.x,y=from.y,z=from.z,nx=nx,nz=nz,
width=12*K.METRE,row=4*K.METRE},
boxes={},coins={},boosts={},outs={},slots={},
}
for _,share in ipairs(K.LINE_BOX_ROWS)do
for k=-2.5,2.5,1 do
local x=from.x+dx*share+nz*k*K.LINE_BOX_GAP
local z=from.z+dz*share-nx*k*K.LINE_BOX_GAP
local y=ad(x,from.y+dy*share,z)
if y~=nil then
table.insert(track.boxes,{x=x,y=y+100,z=z,
extra=math.abs(k)>1.5})
end
end
end
for _,share in ipairs(K.LINE_COIN_LINES)do
for k=0,5 do
local along=share+k*K.LINE_COIN_GAP/length
local x=from.x+dx*along
local z=from.z+dz*along
local y=ad(x,from.y+dy*along,z)
if y~=nil then table.insert(track.coins,{x=x,y=y+50,z=z})end
end
end
for _,share in ipairs(K.LINE_BOOSTS)do
local x,z=from.x+dx*share,from.z+dz*share
local y=ad(x,from.y+dy*share,z)
if y~=nil then
table.insert(track.boosts,{x=x,y=y,z=z,r=K.LINE_BOOST_R,nx=nx,nz=nz})
end
end
return track,nil
end
racer.track_from_line=bu
K.SLIDE_ROOMS={
{level="LEVEL_PSS",area=1},
{level="LEVEL_CCM",area=2},
{level="LEVEL_TTM",area=2},
{level="LEVEL_TTM",area=3},
{level="LEVEL_TTM",area=4},
}
racer.SLIDE_ROOMS=K.SLIDE_ROOMS
K.GATE_ROADS={
{level="LEVEL_PSS",area=1,points={
{-6381,-4587,4726},{-6381,-4587,4126},{-6381,-4507,3226},
{-6381,-4422,2326},{-6381,-4337,1426},{-6381,-4252,526},
{-6381,-4167,-374},{-6381,-4082,-1274},{-6081,-3984,-2174},
{-5781,-3867,-3074},{-4881,-3665,-3974},{-3981,-3549,-3974},
{-3081,-3412,-3974},{-2181,-3191,-3974},{-1281,-2951,-4574},
{-381,-2741,-5474},{519,-2392,-5774},{1419,-2259,-5174},
{1719,-2130,-4274},{1719,-2016,-3374},{1719,-1911,-2474},
{1719,-1822,-1574},{2019,-1483,-674},{2019,-1476,226},
{2019,-1227,1126},{2019,-1200,2026},{2019,-971,2926},
{2019,-961,3826},{2019,-906,4726},{2319,-772,5626},
{3219,-613,6226},{4119,-484,6226},{5019,-315,5626},
{5619,-155,4726},{5319,-38,3826},{4719,133,2926},
{3819,283,2626},{2919,506,2626},{2019,949,2326},
{1119,1522,1726},{219,2070,1726},{-681,2618,1726},
{-1581,2784,1726},{-2481,2809,1726},{-3381,2922,1726},
{-4281,3070,1726},{-5181,3257,1426},{-5781,3484,526},
{-5781,3627,-374},{-5781,3750,-1274},{-5781,3873,-2174},
{-5781,3997,-3074},{-5781,4136,-3974},{-5181,4327,-4874},
{-4281,4486,-5174},{-3381,4650,-5174},{-2481,4860,-5474},
{-1581,5067,-5474},{-681,5275,-5474},{219,5484,-5474},
{1119,5692,-5474},{2019,5901,-5474},{2919,6109,-5474},
{3819,6144,-5474},{4629,6144,-5637},
}},
}
racer.GATE_ROADS=K.GATE_ROADS
function K.room_is(entry,level,area)
return entry~=nil and _G[entry.level]~=nil and _G[entry.level]==level
and(entry.area or 1)==(area or 1)
end
function racer.is_slide(level,area)
for _,entry in ipairs(K.SLIDE_ROOMS)do
if K.room_is(entry,level,area)then return true end
end
return false
end
function K.landed(x,y,z)
local e3={x=x,y=y,z=z}
if OF.util.asks(OF.warp,"land_spot")then
e3=OF.warp.land_spot(e3)
end
return e3
end
function racer.route_between(level,area,from,to,list)
if from==nil or to==nil or list==nil then return nil end
local found=nil
for _,entry in ipairs(list)do
if K.room_is(entry,level,area)then found=entry end
end
if found==nil then return nil end
local aY={}
for _,p in ipairs(found.points)do table.insert(aY,K.landed(p[1],p[2],p[3]))end
if#aY<2 then return nil end
local function gap(a,b)
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
if gap(aY[1],from)+gap(aY[#aY],to)>gap(aY[#aY],from)+gap(aY[1],to)then
local eD={}
for i=#aY,1,-1 do table.insert(eD,aY[i])end
aY=eD
end
table.insert(aY,1,{x=from.x,y=from.y,z=from.z})
table.insert(aY,{x=to.x,y=to.y,z=to.z})
local s=0
aY[1].s=0
for i=2,#aY do
s=s+gap(aY[i-1],aY[i])
aY[i].s=s
end
return{points=aY,length=s}
end
K.ROAD_CELL=300
K.ROAD_HOP=380
K.ROAD_DROP=2500
K.ROAD_BUDGET=120
K.ROAD_MOST=24000
K.ROAD_EVERY=3
function K.road_floor(x,y,z)
if find_floor_height==nil then return nil end
local h=find_floor_height(x,y+K.ROAD_HOP,z)
if type(h)~="number"or h<-10000 then return nil end
if y-h>K.ROAD_DROP then return nil end
return h
end
function K.road_wall(iv,jm,iw,jn,by,jo)
if collision_find_surface_on_ray==nil then return false end
local y=math.max(jm,by)+60
local info=collision_find_surface_on_ray(iv,y,iw,jn-iv,0,jo-iw)
local e4=info~=nil and info.surface or nil
if e4==nil or e4.normal==nil then return false end
return math.abs(e4.normal.y or 0)<0.3
end
function racer.walk_road(from,to,fz)
local S=K.ROAD_CELL
local function key(i,j,y)return i..":"..j..":"..math.floor(y/400)end
local function fB(x,y,z)
local dx,dy,dz=to.x-x,to.y-y,to.z-z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
local dj=K.road_floor(from.x,from.y+50,from.z)or from.y
local open={}
local function ga(c)
open[#open+1]=c
local n=#open
while n>1 do
local up=n//2
if open[up].f<=open[n].f then break end
open[up],open[n]=open[n],open[up]
n=up
end
end
local function hm()
local top=open[1]
local last=table.remove(open)
if#open>0 then
open[1]=last
local n=1
while true do
local l,r,m=n*2,n*2+1,n
if l<=#open and open[l].f<open[m].f then m=l end
if r<=#open and open[r].f<open[m].f then m=r end
if m==n then break end
open[m],open[n]=open[n],open[m]
n=m
end
end
return top
end
ga({i=0,j=0,y=dj,g=0,f=fB(from.x,dj,from.z)})
local dl,best={},{}
best[key(0,0,dj)]=0
local e5,c6=0,0
local cS=nil
while#open>0 do
local a1=hm()
while a1~=nil and a1.g>(best[key(a1.i,a1.j,a1.y)]or math.huge)do
a1=hm()
end
if a1==nil then break end
local iy,iz=from.x+a1.i*S,from.z+a1.j*S
if math.abs(iy-to.x)<=S and math.abs(iz-to.z)<=S
and math.abs(a1.y-to.y)<=600 then
cS=a1
break
end
e5=e5+1
if e5>K.ROAD_MOST then return nil end
c6=c6+1
if fz~=nil and c6>=K.ROAD_BUDGET then
c6=0
fz()
end
for hC=-1,1 do
for hD=-1,1 do
if hC~=0 or hD~=0 then
local ni,nj=a1.i+hC,a1.j+hD
local nx,nz=from.x+ni*S,from.z+nj*S
local h=K.road_floor(nx,a1.y,nz)
if h~=nil and not K.road_wall(iy,a1.y,iz,nx,h,nz)then
local step=math.sqrt((hC*S)^2+(hD*S)^2+(h-a1.y)^2)
local g=a1.g+step
local k=key(ni,nj,h)
if best[k]==nil or g<best[k]then
best[k]=g
dl[k]=a1
ga({i=ni,j=nj,y=h,g=g,
f=g+fB(nx,h,nz)})
end
end
end
end
end
end
if cS==nil then return nil end
local cells={}
local cT=cS
while cT~=nil do
table.insert(cells,1,cT)
cT=dl[key(cT.i,cT.j,cT.y)]
end
local cY={{x=from.x,y=from.y,z=from.z}}
for n=2,#cells-1 do
if n%K.ROAD_EVERY==0 then
local c=cells[n]
table.insert(cY,{x=from.x+c.i*S,y=c.y,z=from.z+c.j*S})
end
end
table.insert(cY,{x=to.x,y=to.y,z=to.z})
local s=0
cY[1].s=0
for n=2,#cY do
local a,b=cY[n-1],cY[n]
s=s+math.sqrt((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)
cY[n].s=s
end
return{points=cY,length=s,walked=true}
end
function racer.walk_step(t)
if t==nil or t.walk==nil then return false end
local ok,done=coroutine.resume(t.walk)
if not ok or coroutine.status(t.walk)=="dead"then
t.walk=nil
if ok and type(done)=="table"then
t.route=done
K.routeSeen={}
end
return true
end
return false
end
K.ROUTE_BACK,K.ROUTE_AHEAD=1500,3000
K.ROUTE_JUMP=900
K.ROUTE_UP=2.0
function racer.along_route(route,x,y,z,e6)
if route==nil or route.points==nil then return 0,math.huge end
local gc=route.points
local fC,c7=0,math.huge
local d2,c8=nil,math.huge
for i=2,#gc do
local a,b=gc[i-1],gc[i]
local gR,gS,gT=b.x-a.x,b.y-a.y,b.z-a.z
local gd=gR*gR+gS*gS+gT*gT
local t=0
if gd>0 then
t=((x-a.x)*gR+(y-a.y)*gS+(z-a.z)*gT)/gd
if t<0 then t=0 elseif t>1 then t=1 end
end
local jp,py,jq=a.x+gR*t,a.y+gS*t,a.z+gT*t
local dx,dy,dz=x-jp,(y-py)*K.ROUTE_UP,z-jq
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
local s=a.s+(b.s-a.s)*t
if d<c7 then fC,c7=s,d end
if e6~=nil and s>=e6-K.ROUTE_BACK and s<=e6+K.ROUTE_AHEAD
and d<c8 then
d2,c8=s,d
end
end
if d2~=nil and c8<=c7+K.ROUTE_JUMP then return d2,c8 end
return fC,c7
end
K.routeSeen={}
function racer.line_progress(t,x,y,z,who)
if t.route~=nil then
local s=racer.along_route(t.route,x,y,z,
who~=nil and K.routeSeen[who]or nil)
if who~=nil then K.routeSeen[who]=s end
if t.route.length<=0 then return 0 end
return math.max(0,math.min(1,s/t.route.length))
end
if t.slide and t.from~=nil and math.abs(t.goal.y-t.from.y)>1 then
return math.max(0,math.min(1,(y-t.from.y)/(t.goal.y-t.from.y)))
end
local dx,dy,dz=t.goal.x-x,t.goal.y-y,t.goal.z-z
local away=math.sqrt(dx*dx+dy*dy+dz*dz)
return math.max(0,1-away/t.length)
end
K.TRACK_KINDS={lap=true,line=true,ring=false}
racer.TRACK_KINDS=K.TRACK_KINDS
local track=nil
local bX=nil
local cr=nil
local function dm(level,area)
return tostring(level)..":"..tostring(area)
end
local function a8(level,area)
local t,why=racer.build_track_raw(level,area)
if t~=nil then racer.finish_track(t)end
return t,why
end
function racer.build_track_raw(level,area)
local list=aX()
if#list>0 then
local t,why=aG(list)
if t~=nil then t.studio=true end
return t,why
end
if racer.venue_only()then return nil,OF.lang.t(racer.venue_only())end
local here={level=level,area=area}
local from=OF.gamemodes.surveyed(here,"floodStart")
local to=OF.gamemodes.surveyed(here,"floodGoal",true)
local t,why=bu(from,to)
if t~=nil then
t.slide=racer.is_slide(level,area)
t.level,t.area=level,area
t.gateRoad=racer.route_between(level,area,from,to,K.GATE_ROADS)
if t.route==nil and not t.slide and coroutine~=nil then
t.walk=coroutine.create(function()
return racer.walk_road(t.from,t.goal,coroutine.yield)
end)
end
end
return t,why
end
racer.build_track=a8
K.ROW_GAP=700
function racer.finish_track(t)
t.feathers=false
for _,g in ipairs(t.gates or{})do
if g.alts~=nil and#g.alts>0 then t.feathers=true end
end
local boxes=t.boxes or{}
local keyed={}
for i,b in ipairs(boxes)do
b.double=nil
local key,side
if t.kind=="lap"and t.gates~=nil and#t.gates>0 then
local best,d3=1,nil
for k,g in ipairs(t.gates)do
local d=(b.x-g.x)^2+(b.z-g.z)^2
if d3==nil or d<d3 then best,d3=k,d end
end
local g=t.gates[best]
key=best*100000+(b.x-g.x)*(g.nx or 0)+(b.z-g.z)*(g.nz or 0)
side=math.abs((b.x-g.x)*(g.nz or 0)-(b.z-g.z)*(g.nx or 0))
elseif t.start~=nil then
local nx,nz=t.start.nx or 0,t.start.nz or 1
key=(b.x-t.start.x)*nx+(b.z-t.start.z)*nz
side=math.abs((b.x-t.start.x)*nz-(b.z-t.start.z)*nx)
end
if key~=nil and not b.extra then keyed[#keyed+1]={i=i,key=key,side=side}end
end
table.sort(keyed,function(a,b)return a.key<b.key end)
local rows={}
for _,e in ipairs(keyed)do
local row=rows[#rows]
if row==nil or e.key-row.from>K.ROW_GAP then
row={from=e.key}
rows[#rows+1]=row
end
row[#row+1]=e
end
t.boxRows=#rows
local pick={}
if#rows>=3 then pick={math.ceil(#rows*0.5),#rows}
elseif#rows==2 then pick={2}end
local ge={}
for _,r in ipairs(pick)do
local row=rows[r]
if row~=nil and r>1 and not ge[r]then
ge[r]=true
local best=row[1]
for _,e in ipairs(row)do if(e.side or 0)>(best.side or 0)then best=e end end
boxes[best.i].double=true
end
end
return t
end
local function O()
local at=OF.gamemodes.round_place()
if at==nil then return nil end
local hE=gNetworkPlayers[0]
if hE==nil or hE.currLevelNum~=at.level or hE.currAreaIndex~=at.area then
return nil
end
local key=dm(at.level,at.area)
if bX~=key then
track,cr=a8(at.level,at.area)
bX=key
end
return track,cr
end
racer.current_track=O
local function bp()
track,bX,cr=nil,nil,nil
K.routeSeen={}
end
racer.forget_track=bp
local function a2(t)
if t==nil or t.kind~="lap"then return 1 end
local e7=tonumber(OF.gamemodes.option_now("laps")or"")
local laps=t.laps or 3
if e7~=nil and e7>0 then laps=math.floor(e7)end
if racer.ko_on~=nil and racer.ko_on()and t.gates~=nil then
laps=OF.kartitems.ko_laps(laps,#t.gates,OF.kartitems.ko_checkpoints(racer.ko_field()))
end
return laps
end
racer.laps_of=a2
K.GATE_BAND=600
local function cU(g,px,py,pz,x,y,z,forwards)
local before=(px-g.x)*g.nx+(pz-g.z)*g.nz
local after=(x-g.x)*g.nx+(z-g.z)*g.nz
if math.abs(before)>K.GATE_BAND or math.abs(after)>K.GATE_BAND then return false end
if forwards then
if not(before<0 and after>=0)then return false end
else
if not(before>=0 and after<0)then return false end
end
local share=0
if before~=after then share=before/(before-after)end
local jr=px+(x-px)*share
local js=py+(y-py)*share
local jt=pz+(z-pz)*share
local side=(jr-g.x)*g.nz-(jt-g.z)*g.nx
if math.abs(side)>g.w*0.5 then return false end
local up=js-g.y
return up>=-K.GATE_BELOW and up<=g.above
end
racer.crossed=cU
local function a9(g,iA,py,iB,x,y,z,forwards)
if cU(g,iA,py,iB,x,y,z,forwards)then return true end
for _,iC in ipairs(g.alts or{})do
if cU(iC,iA,py,iB,x,y,z,forwards)then return true end
end
return false
end
local function cD(done,count)
if done<=0 then return 0 end
return math.floor((done-1)/count)+1
end
racer.lap_of=cD
local function e8(t,done,x,z)
local count=#t.gates
local bw=t.gates[(done%count)+1]
if done<=0 then
local into=(x-bw.x)*bw.nx+(z-bw.z)*bw.nz
return math.max(0,math.min(0.999,1+into/1500))
end
local last=t.gates[((done-1)%count)+1]
local past=(x-last.x)*last.nx+(z-last.z)*last.nz
local c9=(bw.x-x)*bw.nx+(bw.z-z)*bw.nz
if past<0 then past=0 end
if c9<0 then c9=0 end
if past+c9<=0 then return 0 end
return math.min(0.999,past/(past+c9))
end
local function ci(t,done,x,y,z,who)
if t==nil then return 0 end
if t.kind=="line"then return racer.line_progress(t,x,y,z,who)end
return done+e8(t,done,x,z)
end
racer.progress_of=ci
K.LINE_GATE_EVERY=3000
K.LINE_GATE_WIDTH=16*K.METRE
K.LINE_GATE_END=800
K.LINE_MISS_PAST=1500
K.LINE_SAY_EVERY=90
K.LINE_FACE_SPAN=300
K.LINE_GATE_CAL={
{level="LEVEL_PSS",area=1,every=3000,width=1600},
}
racer.LINE_GATE_CAL=K.LINE_GATE_CAL
K.line={next=1,saidAt=-999,missed=false,seen=nil,said=0}
function racer.line_gate_cal(level,area)
for _,c in ipairs(K.LINE_GATE_CAL)do
if K.room_is(c,level,area)then
return c.every or K.LINE_GATE_EVERY,c.width or K.LINE_GATE_WIDTH,c.fair
end
end
return K.LINE_GATE_EVERY,K.LINE_GATE_WIDTH,nil
end
function racer.road_at(route,s)
local dn=route.points
local function at(d)
d=math.max(0,math.min(route.length,d))
for i=2,#dn do
local a,b=dn[i-1],dn[i]
if d<=b.s or i==#dn then
local hn=b.s-a.s
local k=hn>0 and(d-a.s)/hn or 0
k=math.max(0,math.min(1,k))
return a.x+(b.x-a.x)*k,a.y+(b.y-a.y)*k,a.z+(b.z-a.z)*k
end
end
return dn[1].x,dn[1].y,dn[1].z
end
local x,y,z=at(s)
local ju,_,jv=at(s-K.LINE_FACE_SPAN)
local jw,_,jx=at(s+K.LINE_FACE_SPAN)
local nx,nz=aR(jw-ju,jx-jv)
return x,y,z,nx,nz
end
local function eE(x,y,z,nx,nz,width,s)
return{x=x,y=y,z=z,nx=nx,nz=nz,w=width,s=s,
above=K.GATE_ABOVE,alts={}}
end
function racer.line_gates(route,every,width,iD,fair)
local gates={}
if route==nil or route.points==nil or#route.points<2 then return gates end
local d4=route.length-2*K.LINE_GATE_END
every=every or K.LINE_GATE_EVERY
if d4<=0 or every<=0 then return gates end
local n=math.max(1,math.floor(d4/every+0.5))
local step=d4/n
for k=1,n do
local s=K.LINE_GATE_END+(k-0.5)*step
if fair==nil or s<fair.from or s>fair.to then
local x,y,z,nx,nz=racer.road_at(route,s)
local g=eE(x,y,z,nx,nz,width or K.LINE_GATE_WIDTH,s)
if iD~=false then racer.fit_gate(g)end
table.insert(gates,g)
end
end
return gates
end
function racer.gate_road(t)
if t==nil then return nil end
if t.gateRoad~=nil then return t.gateRoad end
if t.route~=nil and not t.route.walked then return t.route end
return nil
end
function racer.line_gates_of(t)
if t==nil or t.kind~="line"then return nil end
if t.lineGates~=nil then return t.lineGates end
local road=racer.gate_road(t)
if road==nil then return nil end
local every,width,fair=racer.line_gate_cal(t.level,t.area)
t.lineGates=racer.line_gates(road,every,width,nil,fair)
return t.lineGates
end
function racer.line_clear(t)
local gates=t~=nil and t.lineGates or nil
return gates==nil or K.line.next>#gates
end
function racer.line_forget()
K.line.next,K.line.saidAt,K.line.missed,K.line.seen,K.line.said=1,-999,false,nil,0
end
function racer.say_missed(now)
K.line.missed=true
if now-K.line.saidAt<K.LINE_SAY_EVERY then return false end
K.line.saidAt=now
K.line.said=K.line.said+1
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("MISSED GATE"),nil,{tone="bad"})
end
return true
end
function racer.line_step(t,jy,py,jz,x,y,z,now)
local gates=t.lineGates
if gates==nil or K.line.next>#gates then return true end
local g=gates[K.line.next]
if a9(g,jy,py,jz,x,y,z,true)then
K.line.next=K.line.next+1
K.line.missed=false
return K.line.next>#gates
end
local road=racer.gate_road(t)
if road~=nil and now%15==0 then
local s=racer.along_route(road,x,y,z,K.line.seen)
K.line.seen=s
if s>g.s+K.LINE_MISS_PAST then racer.say_missed(now)end
end
return false
end
local function cZ(text)
local out={done=0,coins=0,item="",fx="",rolls=0,item2=""}
if type(text)~="string"then return out end
local parts={}
for piece in(text.."|"):gmatch("([^|]*)|")do table.insert(parts,piece)end
out.done=tonumber(parts[1])or 0
out.coins=tonumber(parts[2])or 0
out.item=parts[3]or""
out.fx=parts[4]or""
out.rolls=tonumber(parts[5])or 0
out.item2=parts[6]or""
out.ko=parts[7]or""
return out
end
racer.parse_row=cZ
function racer.item_key(text)
if type(text)~="string"or text==""then return nil,0 end
local key,n=text:match("^([%a%d]+)%*(%d+)$")
if key~=nil then return key,tonumber(n)or 1 end
return text,1
end
racer.rowSeen={}
local function ag(bN)
local row=gPlayerSyncTable[bN]
local text=row~=nil and row[K.ROW_KEY]or nil
local e9=racer.rowSeen[bN]
if e9~=nil and e9.text==text then return e9.row end
local eF=cZ(text)
racer.rowSeen[bN]={text=text,row=eF}
return eF
end
racer.row_of=ag
local mine={done=0,item="",count=0,rolls=0,item2="",count2=0}
local written=nil
local function ak()
local s=""
if J.starred>0 then s=s.."s"end
if J.boo>0 then s=s.."b"end
if J.shield>0 then s=s.."h"end
if J.shrunk>0 then s=s.."k"end
if J.carried>0 then s=s.."l"end
if mine.orbit and K.ORBITS[mine.item]and mine.count>0 then s=s.."o"end
if J.bill>0 then s=s.."u"end
if J.pow>0 then s=s.."p"end
if J.invul>0 then s=s.."v"end
if J.squash>0 then s=s.."q"end
if J.horn>0 then s=s.."n"end
if racer.feather_air~=nil and racer.feather_air>0 then s=s.."f"end
if(mine.hold or 0)>=K.DRAG_AFTER then s=s.."d"end
return s
end
racer.fx_letters=ak
function racer.spin_state()return K.spin end
local function N()
local item=mine.item
if item~=""and mine.count>1 then item=item.."*"..mine.count end
local da=mine.item2 or""
if da~=""and(mine.count2 or 1)>1 then da=da .."*"..mine.count2 end
local text=table.concat({tostring(mine.done),tostring(coins),item,
ak(),tostring(mine.rolls),da},"|")
if(mine.ko or"")~=""then text=text.."|"..mine.ko end
if text==written then return false end
written=text
OF.util.publish_row(0,"ofRcState",text)
return true
end
racer.write_row=N
local function aN()
mine={done=0,item="",count=0,rolls=0,orbit=false,item2="",count2=0,hold=0}
written=nil
coins=0
for k in pairs(J)do J[k]=0 end
end
racer.forget_mine=aN
function racer.mine()return mine end
function racer.coins()return coins end
function racer.set_coins(n)coins=n end
K.DIGITS="0123456789abcdefghijklmnopqrstuv"
local function ba(fW)
local s={}
for _,g in ipairs(fW)do
local d=(g%32)+1
table.insert(s,K.DIGITS:sub(d,d))
end
return table.concat(s)
end
local function aO(text)
local out={}
if type(text)~="string"then return out end
for i=1,#text do
local at=K.DIGITS:find(text:sub(i,i),1,true)
if at~=nil then table.insert(out,at-1)end
end
return out
end
racer.encode_list,racer.decode_list=ba,aO
local function P(d5)
local iE=gNetworkPlayers[d5]
return iE~=nil and iE.globalIndex or nil
end
local function aS(dH)
if network_local_index_from_global==nil then return nil end
local gU=network_local_index_from_global(dH)
if gU==nil or gU<0 or gU>=MAX_PLAYERS then return nil end
return gU
end
function racer.friends(a,b)
local G=racer.guest
if G==nil or G.friend==nil or a==nil or b==nil or a==b then return false end
return G.friend(a,b)==true
end
function racer.friend_global(g)
if g==nil then return false end
local hF=aS(g)
return hF~=nil and hF~=0 and racer.friends(0,hF)
end
local aA={frame=nil,conn=nil,list=nil,roles={},ride={},rideRole={}}
racer.seatMemo=aA
local function cE()
local now=X()
if now==nil then return nil end
local gf=OF.util.connected_players()
if aA.frame~=now or aA.conn~=gf then
aA.frame,aA.list,aA.conn=now,nil,gf
for i=0,(MAX_PLAYERS or 16)-1 do aA.ride[i]=nil end
end
return now
end
local function ay()
if racer.guest~=nil then return racer.guest.riders()end
local now=cE()
local M=aA
local gh=M.conn
if now~=nil and M.list~=nil then
local same=true
for _,entry in ipairs(gh)do
if M.roles[entry.localIndex]~=OF.gamemodes.role(entry.localIndex)then same=false break end
end
if same then return M.list end
end
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_RACE))do table.insert(list,entry)end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_HOME))do table.insert(list,entry)end
if now~=nil then
M.list=list
for _,entry in ipairs(gh)do M.roles[entry.localIndex]=OF.gamemodes.role(entry.localIndex)end
end
return list
end
racer.riders=ay
local function cj(d6)
local row=gPlayerSyncTable[d6]
local t=row~=nil and row.ofGmTime or nil
if type(t)=="number"and t>0 then return t end
return nil
end
local function aU()
local t=O()
local at=OF.gamemodes.round_place()
local list={}
for _,entry in ipairs(ay())do
local li=entry.localIndex
local m=gMarioStates[li]
local row=ag(li)
local done=row.done
if li==0 then done=mine.done end
local p=0
local hG=gNetworkPlayers[li]
local gi=at~=nil and hG~=nil and hG.currLevelNum==at.level
and hG.currAreaIndex==at.area
if gi and m~=nil and m.pos~=nil then
p=ci(t,done,m.pos.x,m.pos.y,m.pos.z,li)
end
list[#list+1]={
localIndex=li,
name=entry.np~=nil and entry.np.name or"",
time=cj(li),
progress=p,
done=done,
}
end
table.sort(list,function(a,b)
if(a.time~=nil)~=(b.time~=nil)then return a.time~=nil end
if a.time~=nil and a.time~=b.time then return a.time<b.time end
if a.time==nil and a.progress~=b.progress then return a.progress>b.progress end
return a.name<b.name
end)
return list
end
racer.standings=aU
local function ae()
if racer.guest~=nil then return racer.guest.order()end
local out={}
for _,g in ipairs(aO(gGlobalSyncTable[K.ORDER_KEY]))do
local iF=aS(g)
if iF~=nil then table.insert(out,iF)end
end
return out
end
racer.published_order=ae
function racer.lead_for(ck)
local order=ae()
local owner=ck~=nil and aS(ck)or nil
for _,iG in ipairs(order)do
if owner==nil or not racer.friends(owner,iG)then return iG end
end
return nil
end
local function ao(d7)
local order=ae()
for place,jA in ipairs(order)do
if jA==d7 then return place,#order end
end
return#order+1,math.max(1,#order+1)
end
racer.agreed_place=ao
local bh=nil
local function c_(t,d8)
if t.slots~=nil and t.slots[d8]~=nil then
local s=t.slots[d8]
return s.x,s.y,s.z
end
local s=t.start
local col=(d8-1)%4
local row=math.floor((d8-1)/4)
local across=(col-1.5)*(s.width/4)
local back=row*s.row+col*s.row*0.25
local x=s.x-s.nx*back+s.nz*across
local z=s.z-s.nz*back-s.nx*across
local y=ad(x,s.y,z)or s.y
return x,y,z
end
racer.slot_spot=c_
local function dP()
local me=P(0)
for hH,g in ipairs(aO(gGlobalSyncTable[K.GRID_KEY]))do
if g==me then return hH end
end
return nil
end
racer.my_slot=dP
K.ITEMS={
goomba={name="Goomba",model="E_MODEL_GOOMBA"},
koopa={name="Koopa Shell",model="E_MODEL_KOOPA_SHELL"},
three={name="Three Koopa Shells",model="E_MODEL_KOOPA_SHELL",count=3},
red={name="Red Shell",model="E_MODEL_KOOPA_SHELL"},
red3={name="Three Red Shells",model="E_MODEL_KOOPA_SHELL",count=3},
bullet={name="Bullet Bill",model="E_MODEL_BULLET_BILL"},
spiny={name="Spiny",model="E_MODEL_SPINY"},
mushroom={name="Mushroom",model="E_MODEL_1UP"},
golden={name="Golden Mushroom",model="E_MODEL_1UP"},
star={name="Power Star",model="E_MODEL_STAR"},
boo={name="Boo",model="E_MODEL_BOO"},
lightning={name="Lightning",model=nil},
fakebox={name="Fake ! Box",model="E_MODEL_EXCLAMATION_BOX"},
bobomb={name="Bob-omb",model="E_MODEL_BLACK_BOBOMB"},
shield={name="Shield",model=nil},
triple={name="Triple Mushroom",model="E_MODEL_1UP",count=3},
feather={name="Wing Feather",model=nil},
coinbag={name="Coin Purse",model="E_MODEL_YELLOW_COIN"},
pow={name="POW Block",model=nil},
horn={name="Blast Horn",model=nil},
fire={name="Fire Flower",model="E_MODEL_RED_FLAME",count=8},
}
racer.ITEMS=K.ITEMS
K.BANDS={
{goomba=30,koopa=25,three=5,red=5,fakebox=10,boo=5,mushroom=5,
coinbag=5,shield=5,bobomb=5},
{goomba=5,koopa=5,three=10,red=15,red3=15,lightning=5,fakebox=5,star=5,boo=5,
mushroom=5,triple=10,golden=5,horn=5,bobomb=5},
{three=10,red=15,red3=20,lightning=5,star=5,mushroom=5,triple=15,golden=10,
horn=5,fire=5,feather=5},
{red=15,red3=20,spiny=5,lightning=5,star=10,mushroom=5,triple=15,golden=10,
pow=5,fire=5,feather=5},
{red=10,red3=20,spiny=5,lightning=10,star=15,mushroom=5,triple=20,golden=10,pow=5},
{red3=20,spiny=10,lightning=10,star=20,triple=20,golden=10,pow=5,bullet=5},
{red3=15,spiny=10,lightning=15,star=25,triple=10,golden=10,bullet=15},
{red3=15,spiny=15,lightning=15,star=25,triple=5,golden=10,bullet=15},
}
racer.BANDS=K.BANDS
K.VERSUS={
[2]={
{goomba=35,koopa=30,three=5,red=5,fakebox=10,boo=5,mushroom=10},
{goomba=5,three=5,red=5,red3=15,spiny=5,lightning=15,star=15,triple=10,
golden=20,bullet=5},
},
[3]={
{goomba=35,koopa=30,red=5,fakebox=10,boo=5,mushroom=10,coinbag=5},
{goomba=10,three=10,red=15,red3=15,lightning=5,fakebox=5,star=5,boo=5,
mushroom=5,triple=15,golden=5,horn=5},
{red=10,red3=20,spiny=10,lightning=15,star=15,triple=15,golden=10,bullet=5},
},
[4]={
{goomba=35,koopa=30,red=5,fakebox=10,boo=5,mushroom=10,coinbag=5},
{goomba=10,koopa=5,three=10,red=15,red3=15,fakebox=5,star=5,boo=5,
mushroom=5,triple=20,horn=5},
{goomba=5,three=5,red=10,red3=15,spiny=5,lightning=10,fakebox=5,star=10,
mushroom=5,triple=15,golden=5,fire=5,feather=5},
{red3=20,spiny=10,lightning=15,star=20,triple=15,golden=10,bullet=5,pow=5},
},
}
racer.VERSUS=K.VERSUS
K.ITEM_ORDER={"goomba","koopa","three","fakebox","bobomb","shield",
"red","boo","mushroom","golden","star","lightning","spiny",
"coinbag","feather","triple","red3","bullet","pow","horn","fire"}
racer.ITEM_ORDER=K.ITEM_ORDER
K.FEATHER_MORE=10
function racer.feather_weights(aD,band,fa)
if not fa then
aD.mushroom=(aD.mushroom or 0)+(aD.feather or 0)
aD.feather=0
elseif band>=2 and band<=6 and(aD.triple or 0)>=K.FEATHER_MORE then
aD.triple=aD.triple-K.FEATHER_MORE
aD.feather=(aD.feather or 0)+K.FEATHER_MORE
end
return aD
end
K.DEFENCE={goomba=true,koopa=true,three=true,fakebox=true,shield=true,red3=true,bobomb=true}
K.STRONG={star=true,golden=true,bullet=true,lightning=true,spiny=true,pow=true}
racer.DEFENCE,racer.STRONG=K.DEFENCE,K.STRONG
local function dQ(place,bG)
bG=math.max(1,bG or 1)
place=math.max(1,math.min(place or 1,bG))
if place==bG and bG>=2 then return 8 end
return math.floor((place-1)*8/bG)+1
end
racer.band_of=dQ
K.GAP_CAPS={{under=60,most=4},{under=120,most=6}}
function racer.gap_cap(band,gap)
if type(gap)~="number"then return band end
for _,c in ipairs(K.GAP_CAPS)do
if gap<c.under then return math.min(band,c.most)end
end
return band
end
local function mix(a,b,c)
local h=((a or 0)%1000003)*7919+((b or 0)%1009)*104729+((c or 0)%4099)*31
h=(h*1103515245+12345)%2147483648
h=(h*1103515245+12345)%2147483648
return h
end
local function roll(seed,dI,gV,place,eG,dR,fc,eH,gap,opt)
opt=opt or{}
local band=racer.gap_cap(dQ(place,eG),gap)
if dR and(place or 1)>1 then band=math.min(8,band+2)end
local row=K.BANDS[band]
local vs=K.VERSUS[eG or 0]
if vs~=nil and not dR then
row=vs[math.max(1,math.min(#vs,place or 1))]
band=math.floor(((math.max(1,math.min(#vs,place or 1)))-1)*7/math.max(1,#vs-1))+1
end
local ap={}
for k,v in pairs(row)do ap[k]=v end
racer.feather_weights(ap,band,opt.feathers~=false)
if fc and(ap.spiny or 0)>0 then
ap.red3=(ap.red3 or 0)+ap.spiny
ap.spiny=0
end
local total=0
for key,w in pairs(ap)do
if(eH~=nil and eH[key])or(opt["not"]~=nil and opt["not"][key])then ap[key]=0 end
if opt.only~=nil and not opt.only[key]then ap[key]=0 end
total=total+ap[key]
end
if total<=0 then return"mushroom"end
local pick=mix(seed,(dI or 0)+1,gV)%total
for _,key in ipairs(K.ITEM_ORDER)do
local w=ap[key]or 0
if pick<w then return key end
pick=pick-w
end
return"mushroom"
end
racer.roll=roll
local frame=0
local bl={}
local bH={}
local cs={}
K.BOX_RESPAWN=40
K.BOX_RISE,K.BOX_RISE_FROM=20,60
K.DOUBLE_RESPAWN,K.DOUBLE_R,K.DOUBLE_TURN,K.DOUBLE_SCALE=90,70,0x300,0.75
K.COIN_RESPAWN=240
K.TOUCH_BOX=160
K.TOUCH_DOUBLE=200
K.TOUCH_COIN=130
K.ROULETTE=60
K.SPIN_EARLY=25
K.SPIN_SECOND=10
K.spin={0,0}
local R={}
local aV=0
K.SHOTS_MOST=48
K.FIRE_GAP=10
local ai=99
local ct=0
K.SHOT_HIT=140
K.SHOT_SAFE_OWN=20
local function aZ(id)return"rcShot"..tostring(id)end
local function ab(id)
if R[id]==nil then return end
OF.gamemodes.hide_token(aZ(id))
R[id]=nil
aV=math.max(0,aV-1)
end
racer.drop_shot=ab
local bY,bI={},0
K.DOWNED_MOST=128
function racer.mark_downed(id)
if bY[id]then return end
if bI>=K.DOWNED_MOST then bY,bI={},0 end
bY[id],bI=true,bI+1
end
local function aL()
for id in pairs(R)do OF.gamemodes.hide_token(aZ(id))end
R={}
aV=0
bY,bI={},0
end
function racer.shots()return R end
K.USE_SOUND={
mushroom="SOUND_GENERAL_BOING1",triple="SOUND_GENERAL_BOING1",
golden="SOUND_GENERAL_BOING2",star="SOUND_GENERAL_HEART_SPIN",
shield="SOUND_GENERAL_SWISH_AIR",boo="SOUND_OBJ_BOO_BOUNCE_TOP",
lightning="SOUND_GENERAL_BOWSER_BOMB_EXPLOSION",feather="SOUND_ACTION_FLYING_FAST",
coinbag="SOUND_GENERAL_COIN_SPURT",koopa="SOUND_ACTION_THROW",
three="SOUND_ACTION_THROW",red="SOUND_ACTION_THROW",red3="SOUND_ACTION_THROW",
bullet="SOUND_OBJ_CANNON1",pow="SOUND_GENERAL_BIG_POUND",horn="SOUND_OBJ2_BOWSER_ROAR",
fire="SOUND_OBJ_FLAME_BLOWN",
spiny="SOUND_OBJ_EVIL_LAKITU_THROW",goomba="SOUND_ACTION_THROW",
fakebox="SOUND_ACTION_THROW",bobomb="SOUND_ACTION_THROW",
}
K.FEATHER_HOP=37
K.FEATHER_TURN=0x10000/39
K.PURSE_COINS=3
K.COOLDOWN={star=900,spiny=900,lightning=900,golden=600,red3=300,bullet=600,
boo=300,triple=300,pow=600,horn=300,fire=300}
K.BOX_HEIGHT=100
K.BOMB_FUSE=90
K.BOMB_ARM=30
K.BOMB_AHEAD=1500
K.BOMB_FLIGHT=24
K.BOMB_THROW_SPEED=K.BOMB_AHEAD/K.BOMB_FLIGHT
K.BOMB_GRAVITY=3
K.BOMB_REST=40
K.BULLET_SCALE=0.5
K.BANG_FRAMES=9
local cF=setmetatable({},{__mode="k"})
K.SHOT_LOOK={
goomba={anims="goomba_seg8_anims_0801DA4C"},
bobomb={anims="bobomb_seg8_anims_0802396C"},
spiny={anims="spiny_seg5_anims_05016EAC",lift=-17},
koopa={spin=0x800},
red={spin=0x800,paint="redshell"},
fire={scale=1.5,billboard=true},
fakebox={spin=-0x180},
}
function racer.dress_shot(token,s)
local look=K.SHOT_LOOK[s.kind]or{}
if look.scale~=nil and not cF[token]then
OF.util.optional("obj_scale",nil,token,look.scale)
cF[token]=true
end
if look.paint~=nil and OF.kartitems~=nil then OF.kartitems.paint(token,look.paint)end
if look.billboard then
OF.util.optional("obj_set_billboard",nil,token)
token.oAnimState=(token.oAnimState or 0)+1
return look
end
if look.spin~=nil then return look end
local want=look.anims~=nil and gObjectAnimations~=nil
and gObjectAnimations[look.anims]or nil
if want~=nil and token.oAnimations~=want then
token.oAnimations=want
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,token,0,1.0)
end
if s.vx~=0 or s.vz~=0 then
token.oFaceAngleYaw=math.floor(atan2s(s.vz,s.vx)or 0)
elseif s.yaw~=nil then
token.oFaceAngleYaw=s.yaw
end
token.oGraphYOffset=look.lift or 0
return look
end
K.BULLET_CLIMB=400
K.SHOT={
koopa={speed=72,life=600,bounces=5,hit=K.HIT_TUMBLE,ground=true},
red={speed=80,life=600,straight=15,homes=true,hit=K.HIT_TUMBLE,hover=40},
fire={speed=75,life=90,hit=K.HIT_SPIN,light=true,bounce=true},
spiny={speed=96,life=900,homes=true,leader=true,blast=400,hit=K.HIT_LAUNCH,fly=true},
goomba={speed=0,life=1800,hit=K.HIT_SPIN,ground=true},
fakebox={speed=0,life=1800,hit=K.HIT_LAUNCH,ground=true,rise=K.BOX_HEIGHT},
bobomb={speed=0,life=K.BOMB_FUSE,arm=K.BOMB_ARM,blast=300,hit=K.HIT_TUMBLE,
ground=true,fuse=true},
}
racer.SHOT=K.SHOT
K.SHOT_K={koopa=1.5,red=1.4,spiny=1.6,fire=1.3}
K.SHOT_FROM_THROWER=24
K.BULLET_CATCH,K.BULLET_CATCH_FROM=1.25,1500
function racer.shot_speed(kind,iH)
local k=K.SHOT_K[kind]
if k==nil then return K.SHOT[kind]~=nil and K.SHOT[kind].speed or 0 end
local v=k*racer.class_top()
if kind=="koopa"or kind=="fire"then v=math.max(v,(tonumber(iH)or 0)+K.SHOT_FROM_THROWER)end
return v
end
local function dp(kind,id,owner,x,y,z,yaw,speed,target)
if R[id]~=nil then return R[id]end
if bY[id]then return nil end
if aV>=K.SHOTS_MOST then
local cG,bZ=nil,-1
for other,os in pairs(R)do
if os.age>bZ or(os.age==bZ and other<cG)then cG,bZ=other,os.age end
end
if cG~=nil then ab(cG)end
end
local spec=K.SHOT[kind]
if spec==nil then return nil end
local s={
id=id,kind=kind,owner=owner,age=0,bounces=0,
x=x,y=y,z=z,
vx=math.sin(yaw*math.pi/0x8000)*speed,
vz=math.cos(yaw*math.pi/0x8000)*speed,
vy=0,target=target,yaw=yaw,speed=speed,
}
if spec.fuse and speed>0 then
s.lob=true
s.vy=0.5*K.BOMB_GRAVITY*K.BOMB_FLIGHT
end
if spec.bounce then s.vy=OF.powerups~=nil and OF.powerups.BALL_HOP or 16 end
R[id]=s
aV=aV+1
return s
end
racer.launch=dp
local function eI(kind,id,x,y,z,yaw,speed,target,flags)
OF.groups.send("MODE",{ofp=K.PACKET_FIRE,k=kind,id=id,
x=math.floor(x),y=math.floor(y),z=math.floor(z),
yaw=math.floor(yaw),spd=math.floor(speed),t=target,f=flags})
end
function racer.fire_flags(s,flags)
flags=math.floor(tonumber(flags)or 0)
if s==nil then return end
if flags%2==1 and not s.lob then s.lob=true;s.vy=0.5*K.BOMB_GRAVITY*K.BOMB_FLIGHT*0.6 end
if(flags//2)%2==1 and s.kind=="red"then s.noHome=true end
end
local function d9(kind,bO)
local order=ae()
if kind=="spiny"then
local gj=racer.lead_for(P(bO))
return gj~=nil and P(gj)or nil
end
for place,jB in ipairs(order)do
if jB==bO then
for up=place-1,1,-1 do
if not racer.friends(bO,order[up])then return P(order[up])end
end
return nil
end
end
return nil
end
local function c0()
for _,s in pairs(R)do
if s.kind=="spiny"then return true end
end
return false
end
local aH=0
local a3=false
local aj=nil
local aW={home=nil}
local aP=nil
local aI=0
local av=0
local U=nil
local al=0
K.BACK_FRAMES,K.BACK_DEPTH=20,250
local a4=nil
local ij=0
local T={count1At=nil,pressedAt=nil,judged=false,early=false}
function racer.rocket_state()return T end
local bP=0
local b_=nil
local bi=nil
local b0=nil
local bJ=0
K.REMOUNT_STOPS={beat=15,none=0,moment=45}
K.REMOUNT_DEFAULT="beat"
local function bK()
local gk=K.REMOUNT_STOPS[OF.gamemodes.option_now("knock")or K.REMOUNT_DEFAULT]
if gk==nil then return K.REMOUNT_STOPS[K.REMOUNT_DEFAULT]end
return gk
end
OF.gm_shellrace_remount_frames=bK
local function b1()
return OF.gamemodes.contending(K.ROLE_RACE)
end
OF.gm_shellrace_still_out=b1
local function c1(hI,out)
if out<=0 then return true end
return hI>0 and out<=1
end
racer.race_done=c1
local function fd()
return OF.gamemodes.option_now("items")~="off"
end
local function cu()
return OF.gamemodes.option_now("coins")~="off"
end
local function aa()
if racer.guest~=nil then return racer.guest.riding_me()end
if OF.gamemodes.role(0)~=K.ROLE_RACE then return false end
return OF.util.can_play(0)
end
local function az()
return#ay()
end
K.LAKITU_MANUAL=30
K.FALL_BELOW=1200
local function bq(t)
if t==nil then return nil end
if t.kind=="lap"and mine.done>0 then
local count=#t.gates
local back=mine.done-1
local tries=0
while tries<count do
local g=t.gates[(back%count)+1]
if not g.noRespawn then
local fD=t.gates[((back+1)%count)+1]
local at=g.respawn or g
local nx,nz=aR(fD.x-at.x,fD.z-at.z)
return{x=at.x,y=at.y+50,z=at.z,yaw=bd(nx,nz)}
end
back=back-1
tries=tries+1
end
end
if t.kind=="line"and a4~=nil then return a4 end
local s=t.start
return{x=s.x,y=s.y+50,z=s.z,yaw=bd(s.nx,s.nz)}
end
racer.respawn_spot=bq
K.MUSIC=SEQ_LEVEL_SLIDE
K.LAKITU_UP,K.LAKITU_FLY_MIN,K.LAKITU_FLY_MAX,K.LAKITU_DOWN=22,20,40,40
K.LAKITU_RISE,K.LAKITU_HIGH,K.LAKITU_ARC=240,380,320
K.LAND_REACH=220
K.carrying=nil
function racer.road_floor(x,y,z)
if find_floor_height==nil then return y end
local h=find_floor_height(x,y+K.LAND_REACH,z)
if h==nil or h<-10000 or math.abs(h-y)>K.LAND_REACH then return nil end
if find_water_level~=nil then
local w=find_water_level(x,z)
if w~=nil and w>h then return nil end
end
if collision_find_floor~=nil then
local fE=collision_find_floor(x,h+40,z)
if fE~=nil and fE.type~=nil and(fE.type==SURFACE_BURNING or fE.type==SURFACE_DEATH_PLANE)then return nil end
end
return h
end
function racer.landing(t)
local at=bq(t)
if at==nil then return nil end
local h=racer.road_floor(at.x,at.y-50,at.z)
if h~=nil then at.y=h return at end
if t.kind=="lap"and#t.gates>0 then
for k=1,#t.gates do
local g=t.gates[((mine.done-1-k)%#t.gates)+1]
local fF=t.gates[((mine.done-k)%#t.gates)+1]
local p=g.respawn or g
local iI=racer.road_floor(p.x,p.y,p.z)
if iI~=nil then
local nx,nz=aR(fF.x-p.x,fF.z-p.z)
return{x=p.x,y=iI,z=p.z,yaw=bd(nx,nz)}
end
end
end
local eJ=t.start
local jC=racer.road_floor(eJ.x,eJ.y,eJ.z)
return{x=eJ.x,y=jC or eJ.y,z=eJ.z,yaw=bd(eJ.nx,eJ.nz)}
end
local function am(ea)
if J.carried>0 then return false end
local t=O()
local m=gMarioStates[0]
if t==nil or m==nil or m.pos==nil then return false end
local to=racer.landing(t)
if to==nil then return false end
local dx,dz=to.x-m.pos.x,to.z-m.pos.z
local ho=math.floor(math.max(K.LAKITU_FLY_MIN,math.min(K.LAKITU_FLY_MAX,math.sqrt(dx*dx+dz*dz)/140)))
K.carrying={f=0,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y,to=to,fly=ho,
wait=ea or 0}
if(ea or 0)==0 then racer.lose_coins(K.COINS_FALL)end
J.pow,J.swerve=0,0
J.carried=K.LAKITU_UP+ho+(ea or 0)+K.LAKITU_DOWN+30
J.boost=0
racer.drift_reset()
N()
return true
end
racer.call_lakitu=am
function racer.carry_state()return K.carrying end
function K.ease(u)return u*u*(3-2*u)end
function K.turn_toward(a,b,u)
local d=((b-a+0x8000)%0x10000)-0x8000
return math.floor(a+d*u)%0x10000
end
local function fG(m,now)
local L=K.carrying
if L==nil then J.carried=0 return end
L.f=L.f+1
local to=L.to
local up,dS,wait,down=K.LAKITU_UP,L.fly,L.wait,K.LAKITU_DOWN
local x,y,z,yaw
local f=L.f
if now then f=up+dS+wait+down end
if f<=up then
local u=K.ease(f/up)
x,y,z,yaw=L.x,L.y+K.LAKITU_RISE*u,L.z,L.yaw
elseif f<=up+dS then
local u=K.ease((f-up)/dS)
local jD=to.y+K.LAKITU_HIGH
x=L.x+(to.x-L.x)*u
z=L.z+(to.z-L.z)*u
y=(L.y+K.LAKITU_RISE)+(jD-L.y-K.LAKITU_RISE)*u+K.LAKITU_ARC*math.sin(math.pi*u)
yaw=K.turn_toward(L.yaw,to.yaw or 0,u)
elseif f<=up+dS+wait then
x,y,z,yaw=to.x,to.y+K.LAKITU_HIGH,to.z,to.yaw or 0
else
local u=math.min(1,(f-up-dS-wait)/down)
local k=1-(1-u)*(1-u)
x,y,z,yaw=to.x,to.y+K.LAKITU_HIGH*(1-k),to.z,to.yaw or 0
end
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=yaw
if m.marioObj~=nil then
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=x,y,z
end
if f>up+dS+wait and y<=to.y+0.5 then
m.pos.y=to.y
K.carrying=nil
J.carried=0
racer.landedAt=frame
if K.ride().RIDE_GROUND~=nil then
mario_set_forward_vel(m,0)
set_mario_action(m,K.ride().RIDE_GROUND,0)
end
N()
return
end
OF.input.freeze(m)
if K.ride().RIDE_AIR~=nil and m.action~=K.ride().RIDE_AIR then set_mario_action(m,K.ride().RIDE_AIR,0)end
if J.carried<2 then J.carried=2 end
end
OF.gamemodes.hook("shellrace",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
local hp=OF.gamemodes.current()
if hp==nil or hp.key~="shellrace"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not aa()then return end
am(0)
return false
end)
local function aB(eb)return"shell"..eb end
local function cl()
OF.gamemodes.every_seat(function(index)
OF.gamemodes.hide_token(aB(index))
OF.gamemodes.hide_token("rcAbove"..index)
if racer.hide_cloud~=nil then racer.hide_cloud(index)end
if OF.util.asks(OF.shellride,"hide_car")then OF.shellride.hide_car(index)end
if OF.util.asks(OF.shellcart,"hide")then OF.shellcart.hide(index)end
end)
end
function racer.riding_now(index)
local iJ=gNetworkPlayers[index]
if iJ==nil or not iJ.connected then return false end
local role=OF.gamemodes.role(index)
if role~=K.ROLE_RACE and role~=K.ROLE_HOME then return false end
if not OF.util.can_play(index)then return false end
return OF.gamemodes.in_my_room(index)
end
local function aq(index)
if type(index)~="number"or cE()==nil then return racer.riding_now(index)end
local iK=gNetworkPlayers[index]
if iK==nil or not iK.connected then return false end
local M,role=aA,OF.gamemodes.role(index)
local kept=M.ride[index]
if kept~=nil and M.rideRole[index]==role then return kept end
kept=racer.riding_now(index)
M.ride[index],M.rideRole[index]=kept,role
return kept
end
racer.riding=aq
local function dJ(index,m)
local letters=index==0 and ak()or ag(index).fx
if letters:find("u",1,true)then
if OF.util.asks(OF.shellride,"hide_car")then OF.shellride.hide_car(index)end
if OF.util.asks(OF.shellcart,"hide")then OF.shellcart.hide(index)end
OF.gamemodes.hide_token(aB(index))
return nil
end
if OF.util.asks(OF.shellcart,"draw")and OF.shellcart.draw(index,m,false)then
OF.gamemodes.hide_token(aB(index))
return nil
end
if OF.util.asks(OF.shellride,"draw_car")and OF.shellride.draw_car(index,m)then
OF.gamemodes.hide_token(aB(index))
return nil
end
if m==nil or m.pos==nil then
OF.gamemodes.hide_token(aB(index))
return nil
end
local token=OF.gamemodes.show_token(aB(index),E_MODEL_KOOPA_SHELL,
{x=m.pos.x,y=m.pos.y,z=m.pos.z})
if token==nil then return nil end
if OF.util.asks(OF.shellride,"place_shell")then
OF.shellride.place_shell(token,m)
else
local o=m.marioObj
if o~=nil and o.oMoveAngleYaw~=nil then token.oFaceAngleYaw=o.oMoveAngleYaw end
end
return token
end
K.LAKITU_ANIMS="lakitu_enemy_seg5_anims_050144D4"
K.CLOUD_HEIGHTS={11,8,12,8,9}
K.CLOUD_SIZE=2
K.LAKITU_LIFT=190
local cd={x=0,y=0,z=0}
local function cH(index,k)return"rcCloud"..index.."p"..k end
local function bQ(index)
for k=1,#K.CLOUD_HEIGHTS do OF.gamemodes.hide_token(cH(index,k))end
end
racer.hide_cloud=bQ
local function dq(index,token,m)
local want=gObjectAnimations~=nil and gObjectAnimations[K.LAKITU_ANIMS]or nil
if want~=nil and token.oAnimations~=want then
token.oAnimations=want
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,token,0,1.0)
end
token.oOpacity=255
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
token.oFaceAngleYaw=yaw
local jE=yaw/0x8000*math.pi
local r=25*K.CLOUD_SIZE
for k=1,#K.CLOUD_HEIGHTS do
local a=jE+2*math.pi/#K.CLOUD_HEIGHTS*k
cd.x=token.oPosX+math.sin(a)*r
cd.y=token.oPosY-40+K.CLOUD_HEIGHTS[k]*K.CLOUD_SIZE
cd.z=token.oPosZ+math.cos(a)*r
local part=OF.gamemodes.show_token(cH(index,k),E_MODEL_MIST,cd,nil)
if part~=nil then
OF.util.optional("obj_set_billboard",nil,part)
OF.util.optional("obj_scale",nil,part,K.CLOUD_SIZE)
part.oOpacity=240
end
end
end
K.ORBIT_R,K.ORBIT_TURN,K.ORBIT_LIFT,K.ORBIT_SCALE=170,1.0,6,0.7
K.ORBITS={three=true,red3=true}
K.orbitAt={x=0,y=0,z=0}
function racer.orbit_name(index,k)return"rcOrbit"..index.."s"..k end
function racer.hide_orbit(index)
for k=1,3 do OF.gamemodes.hide_token(racer.orbit_name(index,k))end
end
function racer.orbit_count(index)
if index==0 then
return(mine.orbit and K.ORBITS[mine.item])and math.max(0,math.min(3,mine.count))or 0
end
local row=ag(index)
if not row.fx:find("o",1,true)then return 0 end
local key,n=racer.item_key(row.item)
if not K.ORBITS[key or""]then return 0 end
return math.max(1,math.min(3,tonumber(n)or 1))
end
function racer.orbit_item(index)
if index==0 then return(mine.orbit and K.ORBITS[mine.item])and mine.item or nil end
local row=ag(index)
local key=racer.item_key(row.item)
return(row.fx:find("o",1,true)and K.ORBITS[key or""])and key or nil
end
function racer.place_orbit(index,m)
local n=(m~=nil and m.pos~=nil)and racer.orbit_count(index)or 0
local turn=frame*K.ORBIT_TURN*2*math.pi/30
for k=1,3 do
if k<=n then
local a=turn+(k-1)*2*math.pi/3
K.orbitAt.x=m.pos.x+math.sin(a)*K.ORBIT_R
K.orbitAt.y=m.pos.y+K.ORBIT_LIFT
K.orbitAt.z=m.pos.z+math.cos(a)*K.ORBIT_R
local o=OF.gamemodes.show_token(racer.orbit_name(index,k),E_MODEL_KOOPA_SHELL,K.orbitAt,0x1000)
if o~=nil then OF.util.optional("obj_scale",nil,o,K.ORBIT_SCALE)end
if o~=nil and racer.orbit_item(index)=="red3"and OF.kartitems~=nil then OF.kartitems.paint(o,"redshell")end
else
OF.gamemodes.hide_token(racer.orbit_name(index,k))
end
end
return n
end
local function cm(index,m)
local name="rcAbove"..index
local letters=index==0 and ak()or ag(index).fx
local model=nil
local lakitu=letters:find("l",1,true)~=nil
if lakitu then model=E_MODEL_ENEMY_LAKITU
elseif letters:find("s",1,true)then model=E_MODEL_STAR end
if not lakitu then bQ(index)end
if model==nil or m==nil or m.pos==nil then
OF.gamemodes.hide_token(name)
return
end
local token=OF.gamemodes.show_token(name,model,
{x=m.pos.x,y=m.pos.y+K.LAKITU_LIFT,z=m.pos.z},not lakitu and 0x400 or nil)
if lakitu and token~=nil then dq(index,token,m)end
end
racer.place_above=cm
function racer.showing()
local modes=OF.gamemodes
if modes.sceneryGone then return false end
local ec=modes.state()
return ec==modes.ACTIVE or ec==modes.MOMENT or ec==modes.RESULTS
end
OF.gamemodes.hook("shellrace",HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
local hq=OF.gamemodes.current()
if hq==nil or hq.key~="shellrace"then return end
if not racer.showing()then return end
local index=m.playerIndex
if type(index)~="number"then return end
if not aq(index)then return end
dJ(index,m)
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
cm(index,m)
racer.place_orbit(index,m)
racer.place_drag(index,m)
racer.place_extras(index,m)
end
end)
local function dK()
OF.gamemodes.every_seat(function(index)
if not aq(index)then
OF.gamemodes.hide_token(aB(index))
OF.gamemodes.hide_token("rcAbove"..index)
racer.hide_orbit(index)
racer.hide_extras(index)
bQ(index)
if OF.util.asks(OF.shellride,"hide_car")then OF.shellride.hide_car(index)end
if OF.util.asks(OF.shellcart,"hide")then OF.shellcart.hide(index)end
end
end)
end
local a5,bj,bx
do
local function b2(gl,gm)
return setmetatable({},{__index=function(names,i)
local name=gl..i..gm
names[i]=name
return name
end})
end
local boxes,gn,coins=b2("rcBox",""),b2("rcBox","b"),b2("rcCoin","")
a5=function(i)return boxes[i]end
bj=function(i)return gn[i]end
bx=function(i)return coins[i]end
end
local function a6()
for i=1,200 do
OF.gamemodes.hide_token(a5(i))
OF.gamemodes.hide_token(bj(i))
OF.gamemodes.hide_token(bx(i))
end
OF.gamemodes.hide_token("finish")
end
local function cI(x,y,z,reach,list)
for _,entry in ipairs(list or ay())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if dx*dx+dz*dz<=reach*reach and math.abs(dy)<=reach*1.5 then
return entry.localIndex
end
end
end
return nil
end
K.BOX_SCALE=1.5
K.BOX_ALPHA=95
K.BOX_LOOK,K.FAKE_LOOK=2,2
K.BOX_BOB=20
K.boxAt={x=0,y=0,z=0}
K.coinAt={x=0,y=0,z=0}
K.pctMemo={}
racer.see={objs={},hooked={},wrappers={},stash={},n=0}
function racer.see_nodes(root,out,fH)
local F=OF.forge
if root==nil or fH>24 or F==nil or F.GN_HAS_DISPLAY_LIST==nil then return out end
if F.GN_HAS_DISPLAY_LIST[root.type or-1]then out[#out+1]=root end
local first,child,guard=root.children,root.children,0
while child~=nil and guard<64 do
racer.see_nodes(child,out,fH+1)
child=child.next
guard=guard+1
if child==first then break end
end
return out
end
function racer.see_wrapper(gW,kind)
local S,F=racer.see,OF.forge
local key=kind..":"..tostring(gW)
local w=S.wrappers[key]
if w~=nil then return w or nil end
if F==nil or F.ghost_pass==nil or gfx_create==nil or gfx_set_command==nil then return nil end
local RM,list=F.GHOST_RENDER,{}
if kind=="solid"then F.ghost_pass(list,gW,0,RM.depth1,RM.depth2,false)end
if kind=="decal"then
F.ghost_pass(list,gW,K.BOX_ALPHA,RM.decal1,RM.decal2,false)
else
F.ghost_pass(list,gW,K.BOX_ALPHA,RM.xlu1,RM.xlu2,false)
end
list[#list+1]={"gsSPClearGeometryMode(G_FRESNEL_ALPHA_EXT)"}
list[#list+1]={"gsSPEndDisplayList()"}
S.n=S.n+1
local ok,g=pcall(gfx_create,"of_rc_box_"..S.n,#list)
if not ok or g==nil then
S.wrappers[key]=false
return nil
end
for i,c in ipairs(list)do
local gp=gfx_get_command(g,i-1)
if gp==nil or not pcall(gfx_set_command,gp,table.unpack(c))then
if gfx_delete~=nil then pcall(gfx_delete,g)end
S.wrappers[key]=false
return nil
end
end
S.wrappers[key]=g
return g
end
function racer.ghost_box(token,scale)
OF.util.optional("obj_scale",nil,token,scale or K.BOX_SCALE)
local S=racer.see
S.objs[token._pointer or token]=true
S.at=frame
local root=token.header~=nil and token.header.gfx.sharedChild or nil
if root==nil then return false end
if S.root~=root or S.nodes==nil then
S.root,S.nodes=root,racer.see_nodes(root,{},0)
end
for _,gq in ipairs(S.nodes)do
if gq.hookProcess~=1 then gq.hookProcess=1 end
end
return true
end
if HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
OF.gamemodes.hook("shellrace",HOOK_BEFORE_GEO_PROCESS,function(bR)
local S,F=racer.see,OF.forge
if bR==nil or next(S.objs)==nil or F==nil or geo_get_current_object==nil then return end
local dT=geo_get_current_object()
if S.at==nil or frame-S.at>2 then return end
if dT==nil or not S.objs[dT._pointer or dT]or S.stash[bR]~=nil then return end
if dT.activeFlags==0 then
S.objs[dT._pointer or dT]=nil
return
end
if not F.GN_HAS_DISPLAY_LIST[bR.type or-1]then return end
local ed=cast_graph_node(bR)
local hJ=ed~=nil and ed.displayList or nil
local kind=F.GHOST_CLASS[(bR.flags>>8)&0xFF]or"solid"
local w=hJ~=nil and racer.see_wrapper(hJ,kind)or nil
if w==nil then return end
S.stash[bR]={ed,hJ,bR.flags}
ed.displayList=w
bR.flags=(bR.flags&0xFF)|(F.GHOST_LAYER[kind]<<8)
end,nil,{busyOf={racer.see,"objs"}})
OF.gamemodes.hook("shellrace",HOOK_ON_GEO_PROCESS,function(ee)
local S=racer.see
local s=ee~=nil and S.stash[ee]or nil
if s==nil then return end
s[1].displayList=s[2]
ee.flags=s[3]
S.stash[ee]=nil
end,nil,{busyOf={racer.see,"stash"}})
end
local function br(t,hK,gX)
if not fd()then return end
for o in pairs(racer.see.objs)do racer.see.objs[o]=nil end
local list
for i,b in ipairs(t.boxes)do
local back=bH[i]or 0
local ef=(not b.extra or hK)and back<=frame
local reach=b.double and K.TOUCH_DOUBLE or K.TOUCH_BOX
if ef and not gX then
if list==nil then list=ay()end
local who=cI(b.x,b.y,b.z,reach,list)
if who~=nil then
bH[i]=frame+(b.double and K.DOUBLE_RESPAWN or K.BOX_RESPAWN)
ef=false
if who==0 and aa()then
if racer.guest~=nil and racer.guest.on_box~=nil then
racer.guest.on_box(b)
else
racer.box_taken(b.double)
end
end
end
end
if ef then
local rise=math.min(1,(frame-back)/K.BOX_RISE)
if back<=0 then rise=1 end
local bob=K.BOX_BOB*math.sin((frame+i*7)*0.09)-K.BOX_RISE_FROM*(1-rise)
if b.double then
local turn=frame*K.DOUBLE_TURN*math.pi/0x8000
for k=0,1 do
local a=turn+k*math.pi
K.boxAt.x,K.boxAt.z=b.x+math.sin(a)*K.DOUBLE_R,b.z+math.cos(a)*K.DOUBLE_R
K.boxAt.y=b.y+bob
local token=OF.gamemodes.show_token(k==1 and bj(i)or a5(i),E_MODEL_EXCLAMATION_BOX,K.boxAt,0x180)
if token~=nil then
token.oAnimState=K.BOX_LOOK
racer.ghost_box(token,K.BOX_SCALE*K.DOUBLE_SCALE)
end
end
else
K.boxAt.x,K.boxAt.z=b.x,b.z
K.boxAt.y=b.y+bob
local token=OF.gamemodes.show_token(a5(i),E_MODEL_EXCLAMATION_BOX,K.boxAt,0x180)
if token~=nil then
token.oAnimState=K.BOX_LOOK
racer.ghost_box(token)
end
end
else
OF.gamemodes.hide_token(a5(i))
OF.gamemodes.hide_token(bj(i))
end
end
end
function racer.box_taken(gs)
OF.gamemodes.round_sound(SOUND_GENERAL_BREAK_BOX)
if J.carried>0 or J.bill>0 then return false end
local sp=K.spin
local free={}
for eg=1,2 do
local empty=(eg==1 and mine.item=="")or(eg==2 and(mine.item2 or"")=="")
if empty and sp[eg]<=0 then free[#free+1]=eg end
end
if#free==0 then return false end
if not gs then free={free[1]}end
for n,hL in ipairs(free)do sp[hL]=K.ROULETTE+(n-1)*K.SPIN_SECOND end
sp.pair=#free==2
return true
end
function racer.spinning()return K.spin[1]>0 or K.spin[2]>0 end
local function b3(t,gY)
if not cu()then return end
local list
local at=K.coinAt
for i,c in ipairs(t.coins)do
local eh=(cs[i]or 0)<=frame
if eh and not gY then
if list==nil then list=ay()end
local who=cI(c.x,c.y,c.z,K.TOUCH_COIN,list)
if who~=nil then
cs[i]=frame+K.COIN_RESPAWN
eh=false
if who==0 and aa()then
racer.coin_taken(c.x,c.y,c.z)
end
end
end
if eh then
at.x,at.y,at.z=c.x,c.y,c.z
OF.gamemodes.show_token(bx(i),E_MODEL_YELLOW_COIN,at,nil,nil,true)
else
OF.gamemodes.hide_token(bx(i))
end
end
end
local function aT(m,fe,aC,light,ff)
local kind=aC~=nil and R[aC]~=nil and R[aC].kind or nil
if kind~=nil and K.SHOT[kind]~=nil and K.SHOT[kind].light then light=true end
if m==nil then return false end
local ei,dU=ff,nil
if aC~=nil and R[aC]~=nil then
ei,dU=R[aC].owner,R[aC].kind
end
if racer.friend_global(ei)then return false end
if aC~=nil then
local s=R[aC]
local b4={ofp=K.PACKET_HIT,id=aC}
if s~=nil and s.bursting then
b4.bx,b4.by,b4.bz=math.floor(s.x),math.floor(s.y),math.floor(s.z)
elseif s~=nil and J.starred<=0 and J.boo<=0 then
b4.hit=1
if racer.bang~=nil then racer.bang(s.x,s.y,s.z)end
end
ab(aC)
OF.groups.send("MODE",b4)
end
if racer.guest~=nil and racer.guest.can_hit~=nil and not racer.guest.can_hit()then return false end
if J.starred>0 or J.boo>0 or J.bill>0 then return false end
if J.invul>0 or J.swerve>0 then return false end
if kind=="spiny"and racer.spiny_dodges()then
racer.spinyDodged=(racer.spinyDodged or 0)+1
return false
end
if J.shield>0 then
J.shield=0
N()
return false
end
if kind~="spiny"and K.ORBITS[mine.item]and mine.orbit and mine.count>0 then
mine.count=mine.count-1
if mine.count<=0 then racer.spend_slot()end
N()
return false
end
if aC~=nil and kind~="spiny"and(mine.hold or 0)>=K.DRAG_AFTER and K.DRAG[mine.item]then
mine.hold=0
racer.spend_slot()
if racer.bang~=nil then racer.bang(m.pos.x,m.pos.y+40,m.pos.z)end
N()
return false
end
if kind=="goomba"and racer.can_swerve(m)then
J.swerve=K.SWERVE_FRAMES
bW("hit")
OF.util.optional("queue_rumble_data_mario",nil,m,6,60)
return true
end
racer.hit_now(m,fe,light)
if racer.guest~=nil and racer.guest.hit~=nil then racer.guest.hit(ei,dU or"star")end
return true
end
function racer.hit_now(m,bS,light)
bS=bS or K.HIT_SPIN
if K.ride().RIDE_HIT~=nil then set_mario_action(m,K.ride().RIDE_HIT,bS)end
if racer.guest==nil then racer.drop_my_coins(m,light and K.COINS_LIGHT or K.COINS_PER_HIT)end
J.boost=0
J.swerve=0
local hr=K.ride().HIT~=nil and K.ride().HIT[bS]or nil
J.invul=(hr~=nil and hr.frames or 30)+K.INVUL_FRAMES
racer.drift_reset()
N()
bW("hit")
OF.gamemodes.cue("bad")
end
racer.take_hit=aT
local function eK(m)
return m.faceAngle.y or 0
end
function racer.may_use(m)
if J.carried>0 or J.shrunk>0 or J.bill>0 or J.squash>0 or J.swerve>0 then return false end
if m.action==K.ride().RIDE_HIT then return false end
if m.action==K.ride().RIDE_AIR then return false end
return true
end
function racer.spend_slot()
local iL=OF.kartitems
if iL~=nil then
if iL.slot_spend(mine)then racer.slideAt=frame end
else
mine.item,mine.count="",0
end
mine.orbit=false
end
local function cv(m,fI)
local item=mine.item
if item==""or ai<K.FIRE_GAP then return false end
if not racer.may_use(m)then return false end
local eM=m.controller~=nil and(m.controller.stickY or 0)or 0
local back=fI=="back"or(fI==nil and eM<-40)
local iM=fI=="fwd"or(fI==nil and eM>40)
local yaw=eK(m)
if back then yaw=yaw+0x8000 end
if yaw>0x7FFF then yaw=yaw-0x10000 end
local me=P(0)or 0
local fJ=true
if K.ORBITS[item]and not mine.orbit then
mine.orbit=true
ai=0
OF.gamemodes.round_sound(SOUND_GENERAL_SWISH_AIR)
N()
return true
end
local ej=K.USE_SOUND[item]
if ej~=nil and _G[ej]~=nil then OF.gamemodes.round_sound(_G[ej])end
if item=="mushroom"or item=="triple"then
racer.give_boost(K.MUSHROOM_FRAMES,K.MUSHROOM_MULT,"mushroom")
elseif item=="feather"then
if m.action==K.ride().RIDE_GROUND and K.ride().RIDE_AIR~=nil then
m.vel.y=K.FEATHER_HOP
set_mario_action(m,K.ride().RIDE_AIR,0)
racer.feather_air=K.FEATHER_FRAMES
else
return false
end
elseif item=="coinbag"then
coins=math.min(K.COIN_MOST,coins+K.PURSE_COINS)
elseif item=="golden"then
if J.golden<=0 then J.golden=300 end
racer.give_boost(K.GOLDEN_FRAMES,K.MUSHROOM_MULT,"golden")
fJ=false
elseif item=="star"then
J.starred=K.STAR_FRAMES
racer.give_boost(K.STAR_FRAMES,K.STAR_MULT)
elseif item=="shield"then
J.shield=180
elseif item=="boo"then
J.boo=K.BOO_FRAMES
racer.boo_steal(me)
elseif item=="lightning"then
racer.heard_use("lightning")
OF.groups.send("MODE",{ofp=K.PACKET_ZAP,by=me})
elseif item=="bullet"then
if not racer.bill_start(m)then return false end
elseif item=="pow"then
racer.heard_use("pow")
OF.groups.send("MODE",{ofp=K.PACKET_POW,by=me,p=ao(0)})
elseif item=="horn"then
racer.horn_blast(m,me)
elseif item=="fire"then
if J.fire<=0 then J.fire=K.FIRE_FRAMES end
if racer.fire_alive(me)>=K.FIRE_MOST then return false end
racer.throw_shot(m,"fire",back,false,me,yaw)
else
local kind=(item=="three"and"koopa")or(item=="red3"and"red")or item
if K.SHOT[kind]==nil then return false end
racer.throw_shot(m,kind,back,iM,me,yaw)
end
ai=0
if item=="three"or item=="triple"or item=="red3"or item=="fire"then
mine.count=mine.count-1
if mine.count<=0 then racer.spend_slot()end
elseif fJ then
racer.spend_slot()
end
N()
return true
end
function racer.throw_shot(m,kind,back,iN,me,yaw)
local spec=K.SHOT[kind]
ct=ct+1
local id=me*10000+(ct%10000)
local bn=spec.speed==0
local b5=spec.fuse and not back
local bf=iN and bn and not spec.fuse
if b5 or bf then bn=false end
local d=bn and-180 or 160
if b5 or bf then d=100 end
local cJ=eK(m)
local x=m.pos.x+math.sin(cJ*math.pi/0x8000)*d
local z=m.pos.z+math.cos(cJ*math.pi/0x8000)*d
local speed=racer.shot_speed(kind,m.forwardVel or 0)
if b5 or bf then speed=K.BOMB_THROW_SPEED*(bf and 0.6 or 1)+math.max(0,m.forwardVel or 0)end
if back and not bn and not b5 then speed=math.max(speed*0.5,speed-math.max(0,m.forwardVel or 0)*0.5)end
local db=m.pos.y+40
if spec.rise~=nil and not bf then
db=(ad(x,m.pos.y,z)or m.pos.y)+spec.rise
elseif b5 or bf then
db=m.pos.y+80
end
if bn and spec.speed==0 then bW("lay")end
if back and not bn then
x=m.pos.x-math.sin(cJ*math.pi/0x8000)*160
z=m.pos.z-math.cos(cJ*math.pi/0x8000)*160
end
local target=(spec.homes and not back)and d9(kind,0)or nil
if kind=="spiny"then racer.heard_use("spiny")end
local s=dp(kind,id,me,x,db,z,yaw,speed,target)
if s~=nil and bf then s.lob=true;s.vy=0.5*K.BOMB_GRAVITY*K.BOMB_FLIGHT*0.6 end
if s~=nil and back and kind=="red"then s.noHome=true end
eI(kind,id,x,db,z,yaw,speed,target,(bf and 1 or 0)+(back and 2 or 0))
return id
end
racer.use_item=cv
K.INVUL_FRAMES=45
K.BOO_FRAMES=210
K.SHRINK_FRAMES=230
K.SQUASH_FRAMES,K.SQUASH_REACH=55,120
K.SWERVE_FRAMES=24
K.SWERVE_STEER,K.SWERVE_SPEED=0.35,30
K.FEATHER_FRAMES=39
K.FEATHER_HIGH=150
K.DRAG={goomba=true,koopa=true,red=true,bobomb=true,spiny=true,fakebox=true}
K.DRAG_AFTER=8
K.DRAG_BACK=120
K.SWAP_GAP=8
K.FIRE_FRAMES,K.FIRE_MOST,K.FIRE_GRAVITY_K,K.FIRE_HOP=240,3,1.0,12
K.POW_FRAMES,K.POW_BEATS=80,{79,53,26}
K.HORN_R=600
K.BILL_FRAMES,K.BILL_WIND,K.BILL_HOVER,K.BILL_TURN=240,90,70,0x700
K.BILL_HIT,K.BILL_AGAIN=230,30
K.BILL_SCALE_SIDE,K.BILL_SCALE_LONG,K.BILL_LIFT=0.2,0.28,60
K.PACKET_POW,K.PACKET_HORN,K.PACKET_BILL="ofRcPow","ofRcHorn","ofRcBill"
K.LAND_BOOST_FRAMES,K.LAND_WINDOW=15,2
K.FINAL_TEMPO=1.25
racer.coinSerial=0
function racer.can_swerve(m)
if m.action~=K.ride().RIDE_GROUND then return false end
if(m.forwardVel or 0)<K.SWERVE_SPEED then return false end
local jF=m.controller~=nil and(m.controller.stickX or 0)/64 or 0
return math.abs(jF)<K.SWERVE_STEER
end
function racer.swerve_frame(m)
if J.swerve<=0 then return end
local gZ=K.ride().buttons~=nil and K.ride().buttons().brake or X_BUTTON or 0x40
local c=m.controller
if c~=nil and((c.buttonDown or 0)&gZ)~=0 then
J.swerve=0
J.invul=math.max(J.invul,20)
m.forwardVel=(m.forwardVel or 0)*0.8
if SOUND_ACTION_TWIRL~=nil then OF.gamemodes.round_sound(SOUND_ACTION_TWIRL)end
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("medal",OF.lang.t("SAVED"),nil)end
racer.saves=(racer.saves or 0)+1
return
end
if J.swerve==1 then
J.swerve=0
racer.hit_now(m,K.HIT_SPIN,false)
end
end
function racer.drop_my_coins(m,n)
local hM=OF.kartitems
local k=math.min(coins,n or 0)
if k<=0 then return 0 end
coins=coins-k
racer.coinLost={n=k,at=frame}
if hM==nil or m==nil or m.pos==nil or not cu()then return k end
racer.coinSerial=racer.coinSerial+1
local me=P(0)or 0
local id=tostring(me)..":"..racer.coinSerial
local seed=math.random(1,2000000000)
hM.drop_coins(id,m.pos.x,m.pos.y,m.pos.z,k,seed,me)
OF.groups.send("MODE",hM.coin_packet(id,m.pos.x,m.pos.y,m.pos.z,k,seed,me))
if SOUND_GENERAL_COIN_SPURT~=nil then OF.gamemodes.round_sound(SOUND_GENERAL_COIN_SPURT)end
return k
end
function racer.lose_coins(n)
local k=math.min(coins,n or 0)
if k>0 then
coins=coins-k
racer.coinLost={n=k,at=frame}
end
return k
end
function racer.coin_taken(x,y,z)
OF.sounds.coin(OF.sounds.COIN_WORTH.yellow)
if x~=nil and id_bhvGoldenCoinSparkles~=nil then
OF.slots.spawn_non_sync(id_bhvGoldenCoinSparkles,E_MODEL_SPARKLES or 0,x,y,z,nil)
end
racer.give_boost(K.COIN_NUDGE_FRAMES,K.COIN_NUDGE)
if coins<K.COIN_MOST then
coins=coins+1
racer.coinGot=frame
N()
end
end
function racer.drops_frame()
local iO=OF.kartitems
if iO==nil then return 0 end
local list={}
for _,entry in ipairs(ay())do
local m=gMarioStates[entry.localIndex]
if m~=nil and aq(entry.localIndex)and not(entry.localIndex==0 and(J.carried>0 or not aa()))then
list[#list+1]={localIndex=entry.localIndex,global=P(entry.localIndex)}
end
end
return iO.drops_frame(list,function(_,x,y,z)racer.coin_taken(x,y,z)end)
end
function racer.boo_steal(me)
local bL={}
for _,entry in ipairs(ay())do
local g_=entry.localIndex
if g_~=0 and not racer.friends(0,g_)then
local row=ag(g_)
if row.item~=""or row.item2~=""then bL[#bL+1]={li=g_,row=row}end
end
end
if#bL>0 then
local pick=bL[(mix(frame,me,mine.rolls)%#bL)+1]
local text=pick.row.item~=""and pick.row.item or pick.row.item2
local key,n=racer.item_key(text)
local eN=P(pick.li)
if eN~=nil then OF.groups.send("MODE",{ofp=K.PACKET_STEAL,to=eN,by=me})end
racer.stolen={key=key,n=n}
return key
end
if mix(frame,me,mine.rolls+7)%100<81 then
racer.stolen={roll=true}
return"roll"
end
racer.stolen=nil
if SOUND_MENU_REVERSE_PAUSE~=nil then OF.gamemodes.round_sound(SOUND_MENU_REVERSE_PAUSE)end
return nil
end
function racer.boo_payout()
local got=racer.stolen
racer.stolen=nil
if got==nil then return end
if got.roll then
local gt=OF.util.asks(OF.kartitems,"slot_free")and OF.kartitems.slot_free(mine)or 1
if gt~=nil then K.spin[gt]=1 end
return
end
if K.ITEMS[got.key]==nil then return end
local gu=OF.util.asks(OF.kartitems,"slot_free")and OF.kartitems.slot_free(mine)or 1
if gu==nil then return end
if gu==1 then mine.item,mine.count,mine.orbit=got.key,got.n or 1,false
else mine.item2,mine.count2=got.key,got.n or 1 end
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("medal",OF.lang.t("ITEM TAKEN"),nil)end
N()
end
function racer.fire_alive(me)
local n=0
for _,iP in pairs(R)do if iP.kind=="fire"and iP.owner==me then n=n+1 end end
return n
end
K.HORN_LIFT,K.HORN_WAVE_LIFE,K.HORN_WAVE_FROM=200,18,60
K.HORN_SCALE,K.HORN_HELD=0.16,150
K.HORN_RINGS={{0,0},{0x4000,0},{0x4000,0x2AAA},{0x4000,0x5555}}
function racer.horn_blast(m,me)
J.horn=24
local x,y,z=m.pos.x,m.pos.y,m.pos.z
racer.horn_clear(x,y,z)
racer.horn_waves(x,y,z)
OF.groups.send("MODE",{ofp=K.PACKET_HORN,by=me,x=math.floor(x),y=math.floor(y),z=math.floor(z)})
if racer.bang~=nil then racer.bang(x,y+K.HORN_LIFT,z)end
end
function racer.horn_waves(x,y,z)
local F=OF.foes
if F==nil or F.fx==nil or F.FX_MODEL==nil or F.FX_MODEL.wave==nil then return 0 end
local speed=(K.HORN_R-K.HORN_WAVE_FROM)/K.HORN_WAVE_LIFE
local n=0
for _,rg in ipairs(K.HORN_RINGS)do
local f=F.fx(F.FX_WAVE,F.FX_MODEL.wave,x,y+K.HORN_LIFT,z,K.HORN_WAVE_LIFE,0.6,2,function(o)
o.oVelY,o.oForwardVel=K.HORN_WAVE_FROM,speed
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=rg[1],rg[2],0
end)
if f~=nil then n=n+1 end
end
racer.hornWaves=(racer.hornWaves or 0)+n
return n
end
function racer.horn_clear(x,y,z)
local ek=0
for id,sh in pairs(R)do
local dx,dy,dz=sh.x-x,sh.y-y,sh.z-z
if dx*dx+dz*dz<=K.HORN_R*K.HORN_R and math.abs(dy)<=K.HORN_R then
ab(id)
ek=ek+1
end
end
racer.hornCleared=(racer.hornCleared or 0)+ek
racer.horn_foes(x,y,z)
return ek
end
function racer.horn_foes(x,y,z)
local ix=OF.forgeix
if ix==nil or ix.near==nil then return 0 end
local n=0
ix.near("hit",x,y,z,K.HORN_R,function(o)
if ix.hit(o,"blast","horn")then n=n+1 end
end,{bodies=ix.ENEMY,dy=K.HORN_R})
racer.hornFoes=(racer.hornFoes or 0)+n
return n
end
function racer.hear_horn(data)
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)
if x==nil or y==nil or z==nil then return end
racer.horn_clear(x,y,z)
racer.horn_waves(x,y,z)
if racer.bang~=nil then racer.bang(x,y+K.HORN_LIFT,z)end
local m=gMarioStates[0]
if not aa()or m==nil or m.pos==nil or data.by==P(0)then return end
if racer.friend_global(data.by)then return end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if dx*dx+dz*dz<=K.HORN_R*K.HORN_R and math.abs(dy)<=K.HORN_R then
if aT(m,K.HIT_SPIN,nil,false)then racer.hornHits=(racer.hornHits or 0)+1 end
end
end
function racer.hear_pow(data)
racer.heard_use("pow")
if not aa()or data.by==P(0)then return end
if racer.friend_global(data.by)then return end
local p=tonumber(data.p)or 99
if ao(0)>=p then return end
if J.bill>0 then return end
J.pow=K.POW_FRAMES
N()
end
function racer.pow_frame(m)
if J.pow<=0 then return end
for _,b in ipairs(K.POW_BEATS)do
if J.pow==b and SOUND_GENERAL_POUND_WOOD_POST~=nil then
OF.gamemodes.round_sound(SOUND_GENERAL_POUND_WOOD_POST)
OF.util.optional("queue_rumble_data_mario",nil,m,4,30)
end
end
if J.pow==1 then
if SOUND_GENERAL_BIG_POUND~=nil then OF.gamemodes.round_sound(SOUND_GENERAL_BIG_POUND)end
if m.action==K.ride().RIDE_GROUND and J.starred<=0 and J.boo<=0 and J.bill<=0 and J.invul<=0 then
racer.spend_slot()
racer.hit_now(m,K.HIT_SPIN,false)
racer.powHits=(racer.powHits or 0)+1
else
racer.powDodged=(racer.powDodged or 0)+1
end
end
end
function racer.bill_route(t)
if t==nil then return nil end
if t.kind=="lap"and t.gates~=nil and#t.gates>=2 then return{gates=t.gates}end
local lg=racer.line_gates_of(t)
if lg~=nil and#lg>=2 then return{gates=lg}end
return nil
end
function racer.bill_start(m)
if J.bill>0 then return false end
local route=racer.bill_route(O())
if route==nil then return false end
local place,field=ao(0)
racer.billRide={route=route,x=m.pos.x,z=m.pos.z,y=m.pos.y,yaw=m.faceAngle.y or 0,age=0,
start=place,field=math.max(field,az()),wind=nil,gate=nil,hitAt={}}
J.bill=K.BILL_FRAMES+K.BILL_WIND+90
J.boost=0
racer.drift_reset()
racer.heard_use("bullet")
N()
return true
end
function racer.bill_speed()
return math.min(K.SPEED_CEILING,1.2*(racer.class_top()+K.MUSHROOM_MULT)*racer.coin_factor())
end
function racer.bill_frame(m)
local B=racer.billRide
if B==nil then J.bill=0 return end
B.age=B.age+1
local before=B.gate
local g=racer.bullet_gate(B,B.route,nil)
local v=racer.bill_speed()
if g~=nil then
local want=atan2s(g.z-B.z,g.x-B.x)or B.yaw
local d=((want-B.yaw+0x8000)%0x10000)-0x8000
if d>K.BILL_TURN then d=K.BILL_TURN elseif d<-K.BILL_TURN then d=-K.BILL_TURN end
B.yaw=(B.yaw+d)%0x10000
end
B.x=B.x+math.sin(B.yaw*math.pi/0x8000)*v
B.z=B.z+math.cos(B.yaw*math.pi/0x8000)*v
local h=ad(B.x,B.y+400,B.z)
if h~=nil then B.y=B.y+((h+K.BILL_HOVER)-B.y)*0.5 end
m.pos.x,m.pos.y,m.pos.z=B.x,B.y,B.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=B.yaw>0x7FFF and B.yaw-0x10000 or B.yaw
if m.marioObj~=nil then m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=B.x,B.y,B.z end
OF.input.freeze(m)
if K.ride().RIDE_AIR~=nil and m.action~=K.ride().RIDE_AIR then set_mario_action(m,K.ride().RIDE_AIR,0)end
racer.bill_hits(m)
av=0
local place=ao(0)
if place<=1 and B.firstAt==nil then B.firstAt=B.age end
local need=math.max(1,math.min(5,math.floor((B.field-1)/2)))
if B.wind==nil and(B.age>=K.BILL_FRAMES or B.start-place>=need
or(B.firstAt~=nil and B.age-B.firstAt>=30))then
B.wind=0
end
if B.wind~=nil then
B.wind=B.wind+1
if B.wind%15==1 and SOUND_GENERAL_FLAME_OUT~=nil then OF.gamemodes.round_sound(SOUND_GENERAL_FLAME_OUT)end
if B.wind>=K.BILL_WIND and(before~=B.gate or B.wind>=K.BILL_WIND+60)then
racer.bill_end(m)
return
end
end
if J.bill<2 then J.bill=2 end
end
K.BILL_CAM_BACK,K.BILL_CAM_UP,K.BILL_CAM_AHEAD,K.BILL_CAM_EASE=950,420,800,0.35
K.BILL_CAM_HOLDER="turboracer-bill"
function racer.bill_camera(m,on)
if not on then
if racer.billCam then
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.BILL_CAM_HOLDER)end
racer.billCam,racer.billCamAt=false,nil
end
return false
end
if m==nil or m.pos==nil then return false end
if not racer.billCam then
racer.billCam=OF.util.asks(OF.util,"lend_free_cam_on")and OF.util.lend_free_cam_on(K.BILL_CAM_HOLDER)==true
end
local a=(m.faceAngle.y or 0)*math.pi/0x8000
local iQ,iR=math.sin(a),math.cos(a)
local iS,py,iT=m.pos.x-iQ*K.BILL_CAM_BACK,m.pos.y+K.BILL_CAM_UP,m.pos.z-iR*K.BILL_CAM_BACK
local hN,iU,hO=m.pos.x+iQ*K.BILL_CAM_AHEAD,m.pos.y+80,m.pos.z+iR*K.BILL_CAM_AHEAD
local c=racer.billCamAt
if c==nil then c={x=iS,y=py,z=iT}racer.billCamAt=c end
c.x,c.y,c.z=c.x+(iS-c.x)*K.BILL_CAM_EASE,c.y+(py-c.y)*K.BILL_CAM_EASE,c.z+(iT-c.z)*K.BILL_CAM_EASE
local yaw=math.floor(math.atan(hN-c.x,hO-c.z)*32768/math.pi)
yaw=((yaw+0x8000)%0x10000)-0x8000
local s=gLakituState
if s~=nil then
for _,v in ipairs({s.pos,s.curPos,s.goalPos})do v.x,v.y,v.z=c.x,c.y,c.z end
for _,v in ipairs({s.focus,s.curFocus,s.goalFocus})do v.x,v.y,v.z=hN,iU,hO end
s.yaw,s.roll=yaw,0
end
local c2=m.area~=nil and m.area.camera or nil
if c2~=nil then
c2.pos.x,c2.pos.y,c2.pos.z=c.x,c.y,c.z
c2.focus.x,c2.focus.y,c2.focus.z=hN,iU,hO
c2.yaw=yaw
end
return true
end
function racer.bill_end(m)
racer.billRide=nil
J.bill=0
J.invul=math.max(J.invul,30)
if K.ride().RIDE_GROUND~=nil then
set_mario_action(m,K.ride().RIDE_GROUND,0)
mario_set_forward_vel(m,racer.top_speed())
end
racer.give_boost(K.LAND_BOOST_FRAMES,K.BOOST_MULT)
racer.billRides=(racer.billRides or 0)+1
N()
end
function racer.bill_hits(m)
local B=racer.billRide
for _,entry in ipairs(ay())do
local fg=entry.localIndex
local o=(fg~=0 and not racer.friends(0,fg))and gMarioStates[fg]or nil
if o~=nil and o.pos~=nil and aq(fg)and(frame-(B.hitAt[fg]or-999))>K.BILL_AGAIN then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
if dx*dx+dz*dz<=K.BILL_HIT*K.BILL_HIT and math.abs(dy)<=250 then
B.hitAt[fg]=frame
OF.groups.send("MODE",{ofp=K.PACKET_BILL,to=P(fg),by=P(0)})
racer.billHits=(racer.billHits or 0)+1
end
end
end
end
function racer.hear_bill(data)
if data.to~=P(0)or not aa()then return end
if J.starred>0 or J.boo>0 or J.bill>0 then return end
if racer.friend_global(data.by)then return end
local m=gMarioStates[0]
if m==nil then return end
if aT(m,K.HIT_TUMBLE,nil)then
if mine.item~=""then racer.spend_slot()end
N()
end
end
function racer.squash_check(m)
if J.shrunk<=0 or m.action==K.ride().RIDE_HIT then return false end
for _,entry in ipairs(ay())do
local gv=entry.localIndex
local o=gv~=0 and gMarioStates[gv]or nil
if o~=nil and o.pos~=nil and aq(gv)and not ag(gv).fx:find("k",1,true)
and not racer.friends(0,gv)then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
if dx*dx+dz*dz<=K.SQUASH_REACH*K.SQUASH_REACH and math.abs(dy)<=150 then
J.shrunk=0
J.squash=K.SQUASH_FRAMES
if SOUND_OBJ_STOMPED~=nil then OF.gamemodes.round_sound(SOUND_OBJ_STOMPED)end
racer.hit_now(m,K.HIT_SPIN,true)
J.invul=math.max(J.invul,K.SQUASH_FRAMES)
racer.squashes=(racer.squashes or 0)+1
return true
end
end
end
return false
end
racer.swapAt=-99
function racer.swap(m)
if(mine.item2 or"")==""or mine.item==""then return false end
if racer.spinning()or mine.orbit or J.golden>0 or J.fire>0 or(mine.hold or 0)>0 then return false end
if frame-racer.swapAt<K.SWAP_GAP or not racer.may_use(m)then return false end
if not OF.kartitems.slot_swap(mine)then return false end
racer.swapAt=frame
if SOUND_MENU_MESSAGE_NEXT_PAGE~=nil then OF.gamemodes.round_sound(SOUND_MENU_MESSAGE_NEXT_PAGE)end
N()
return true
end
racer.BUTTONS.swap=L_TRIG or 0x0020
function racer.spin_frame(m)
for dr=1,2 do
if K.spin[dr]>0 then
K.spin[dr]=K.spin[dr]-1
if K.spin[dr]==0 then
racer.finish_roulette(dr)
if K.spin[1]<=0 and K.spin[2]<=0 then K.spin.pair=false end
end
end
end
end
function racer.item_input(m)
local c=m.controller
if c==nil then return end
local hs=racer.BUTTONS.item
local ce=((c.buttonPressed or 0)&hs)~=0
local down=((c.buttonDown or 0)&hs)~=0
if racer.wantSwap or((c.buttonPressed or 0)&racer.BUTTONS.swap)~=0 then racer.swap(m)end
racer.wantSwap=false
if ce and K.spin[1]>0 and K.ROULETTE-K.spin[1]>=K.SPIN_EARLY then
K.spin[1]=1
if K.spin[2]>1 then K.spin[2]=1+K.SPIN_SECOND end
ai=0
return
end
if mine.item=="golden"and J.golden>0 then
if ce then racer.give_boost(K.GOLDEN_FRAMES,K.MUSHROOM_MULT,"golden")end
return
end
if K.DRAG[mine.item]then
if ce and(mine.hold or 0)==0 and racer.may_use(m)and ai>=K.FIRE_GAP then
mine.hold=1
elseif(mine.hold or 0)>0 and down then
mine.hold=mine.hold+1
if mine.hold==K.DRAG_AFTER then N()end
elseif(mine.hold or 0)>0 then
local was=mine.hold
mine.hold=0
cv(m)
if was>=K.DRAG_AFTER then N()end
end
return
end
mine.hold=0
if ce then
local item=mine.item
if cv(m)and item=="boo"then racer.boo_payout()end
end
end
function racer.place_drag(index,m)
local name="rcDrag"..index
local letters=index==0 and ak()or ag(index).fx
local key=index==0 and mine.item or racer.item_key(ag(index).item)
if m==nil or m.pos==nil or not letters:find("d",1,true)or K.ITEMS[key or""]==nil then
OF.gamemodes.hide_token(name)
return nil
end
local yaw=m.faceAngle.y or 0
local at={x=m.pos.x-math.sin(yaw*math.pi/0x8000)*K.DRAG_BACK,y=m.pos.y+30,
z=m.pos.z-math.cos(yaw*math.pi/0x8000)*K.DRAG_BACK}
local h=ad(at.x,m.pos.y+100,at.z)
if h~=nil then at.y=h+((key=="fakebox")and K.BOX_HEIGHT or 30)end
local model=_G[K.ITEMS[key].model or""]
if model==nil then OF.gamemodes.hide_token(name)return nil end
local o=OF.gamemodes.show_token(name,model,at,(key=="koopa"or key=="red")and 0x800 or nil)
if o~=nil then
racer.dress_shot(o,{kind=key,vx=0,vz=0,yaw=yaw})
if key=="fakebox"then
o.oAnimState=K.FAKE_LOOK
o.oFaceAngleRoll=0x8000
racer.ghost_box(o)
end
end
return o
end
function racer.place_extras(index,m)
local letters=index==0 and ak()or ag(index).fx
local gw="rcBill"..index
if m~=nil and m.pos~=nil and letters:find("u",1,true)and E_MODEL_BULLET_BILL~=nil then
local yaw=m.faceAngle.y or 0
local o=OF.gamemodes.show_token(gw,E_MODEL_BULLET_BILL,{x=m.pos.x,y=m.pos.y+K.BILL_LIFT,z=m.pos.z},nil)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,K.BILL_SCALE_SIDE,K.BILL_SCALE_SIDE,K.BILL_SCALE_LONG)
o.oFaceAngleYaw=yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
end
else
OF.gamemodes.hide_token(gw)
end
local ht="rcPow"..index
local dt=OF.util.asks(OF.forgemaker,"model")and OF.forgemaker.model("pow")or nil
if m~=nil and m.pos~=nil and letters:find("p",1,true)and dt~=nil then
local g0=math.sin(frame*1.7)*12
local o=OF.gamemodes.show_token(ht,dt,{x=m.pos.x+g0,y=m.pos.y+260,z=m.pos.z},nil)
if o~=nil then OF.util.optional("obj_scale",nil,o,0.6)end
else
OF.gamemodes.hide_token(ht)
end
local fh="rcHorn"..index
if m~=nil and m.pos~=nil and letters:find("n",1,true)and E_MODEL_CANNON_BASE~=nil then
local at={x=m.pos.x,y=m.pos.y+K.HORN_HELD,z=m.pos.z}
local yaw=m.faceAngle.y or 0
for k,model in ipairs({E_MODEL_CANNON_BASE,E_MODEL_CANNON_BARREL})do
local o=model~=nil and OF.gamemodes.show_token(fh..(k==2 and"b"or""),model,at,nil)or nil
if o~=nil then
OF.util.optional("obj_scale",nil,o,K.HORN_SCALE)
o.oFaceAngleYaw=yaw
end
end
else
OF.gamemodes.hide_token(fh)
OF.gamemodes.hide_token(fh.."b")
end
end
function racer.hide_extras(index)
for _,n in ipairs({"rcBill","rcPow","rcHorn","rcHornb","rcDrag"})do OF.gamemodes.hide_token(n..index)end
end
racer.finalLap=false
function racer.final_lap_start()
racer.finalLap=true
if SOUND_MENU_STAR_SOUND~=nil then OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND)end
end
function racer.final_lap_frame(m)
if not racer.finalLap or not OF.util.asks(OF.modifiers,"studio_pace")then return end
OF.modifiers.studio_pace(K.FINAL_TEMPO,m)
end
function racer.landing_frame(m)
if racer.landedAt==nil then return end
if frame-racer.landedAt>2*K.LAND_WINDOW then racer.landedAt=nil return end
local iV=K.ride().buttons~=nil and K.ride().buttons().gas or Z_TRIG or 0x2000
if m.controller~=nil and((m.controller.buttonPressed or 0)&iV)~=0 then
racer.landedAt=nil
racer.give_boost(K.LAND_BOOST_FRAMES,K.BOOST_MULT)
bW("boost")
racer.landBoosts=(racer.landBoosts or 0)+1
end
end
function racer.final_lap_stop()
if racer.finalLap and OF.util.asks(OF.modifiers,"studio_pace")then OF.modifiers.studio_pace(nil)end
racer.finalLap=false
end
local function eO(key)
mine.item=key
mine.orbit=false
mine.count=(K.ITEMS[key]and K.ITEMS[key].count)or 1
N()
end
racer.give_item=eO
function racer.forget_items()
K.spin={0,0}
racer.heardUse={}
racer.billRide=nil
racer.bill_camera(nil,false)
racer.landedAt=nil
racer.coinLost,racer.coinGot=nil,nil
racer.feather_air=0
racer.swapAt=-99
racer.stolen=nil
racer.final_lap_stop()
if OF.kartitems~=nil then OF.kartitems.drops_clear()end
end
local function cK(cw)
cw=cw or 1
local seed=tonumber(gGlobalSyncTable[K.SEED_KEY])or 0
local place,field=ao(0)
local eP=racer.room_locks()
for key,gap in pairs(K.COOLDOWN)do
if bl[key]~=nil and frame-bl[key]<gap then eP[key]=true end
end
local gx=math.max(field,az())
local t=O()
local opt={feathers=t~=nil and t.feathers==true}
local other=cw==2 and mine.item or mine.item2
if K.spin.pair and other~=nil and other~=""then
if K.STRONG[other]then opt["not"]=K.STRONG end
if place<=1 and not K.DEFENCE[other]then opt.only=K.DEFENCE end
end
local key=(racer.guest~=nil and racer.guest.roll~=nil)and racer.guest.roll(mine.rolls,frame)or roll(seed,P(0),mine.rolls,place,gx,
OF.gamemodes.option_now("items")=="frantic",c0(),eP,racer.gap_frames(frame),opt)
bl[key]=frame
mine.rolls=mine.rolls+1
local count=(K.ITEMS[key]and K.ITEMS[key].count)or 1
if cw==2 and mine.item==""then cw=1 end
OF.kartitems.slot_fill(mine,cw,key,count)
if cw==1 then mine.orbit=false end
N()
OF.gamemodes.round_sound(OF.sounds.TICK)
bW("pickup")
return key
end
racer.finish_roulette=cK
racer.heardUse={}
function racer.room_locks()
local hP=OF.kartitems
local out={}
if hP==nil then return out end
local g1=frame
local cL={spiny=c0(),bullet=J.bill>0,pow=J.pow>0,lightning=false}
for _,entry in ipairs(ay())do
local hQ=entry.localIndex~=0 and ag(entry.localIndex).fx or""
if hQ:find("u",1,true)then cL.bullet=true end
if hQ:find("p",1,true)then cL.pow=true end
if hQ:find("k",1,true)or J.shrunk>0 then cL.lightning=true end
end
for key in pairs(hP.ROOM_LOCKS)do
if hP.locked(key,g1,racer.heardUse[key],cL[key],frame)then out[key]=true end
end
return out
end
function racer.heard_use(key)racer.heardUse[key]=frame end
local function fi(x,y,z,dx,dz)
if collision_find_surface_on_ray==nil then return nil end
local info=collision_find_surface_on_ray(x,y+60,z,dx,0,dz)
if info==nil or info.surface==nil then return nil end
return info.surface
end
local function bz(cn)
if cn==nil then return nil end
local iW=aS(cn)
if iW==nil then return nil end
local m=gMarioStates[iW]
if m==nil or m.pos==nil then return nil end
return m.pos
end
function racer.bullet_gate(s,t,hR)
local gates=t~=nil and t.gates or nil
if gates==nil or#gates<2 then return nil end
local count=#gates
if s.gate==nil then
local best,el=nil,nil
for k,g in ipairs(gates)do
local g2=(g.x-s.x)*(g.nx or 0)+(g.z-s.z)*(g.nz or 0)
if g2>0 then
local dx,dz=g.x-s.x,g.z-s.z
local d=dx*dx+dz*dz
if el==nil or d<el then best,el=k,d end
end
end
s.gate=best or 1
end
for _=1,count do
local g=gates[s.gate]
local past=(s.x-g.x)*(g.nx or 0)+(s.z-g.z)*(g.nz or 0)
if past<-60 then break end
s.gate=(s.gate%count)+1
end
local g=gates[s.gate]
if hR~=nil then
local iX,iY=g.x-s.x,g.z-s.z
local rx,rz=hR.x-s.x,hR.z-s.z
if rx*rx+rz*rz<iX*iX+iY*iY then return nil end
end
return g
end
function racer.flight_speed(s,spec)
local v=tonumber(s.speed)or spec.speed
if s.kind=="red"then
local hS=bz(s.target)
if hS~=nil then
local dx,dz=hS.x-s.x,hS.z-s.z
if dx*dx+dz*dz>K.BULLET_CATCH_FROM*K.BULLET_CATCH_FROM then v=v*K.BULLET_CATCH end
end
end
return v
end
function racer.red_missed(s,spec)
if s.noHome then return false end
local hT=bz(s.target)
if hT==nil then return false end
local g3=(hT.x-s.x)*s.vx+(hT.z-s.z)*s.vz
if g3>0 then
s.seen=true
return false
end
if not s.seen then return false end
s.noHome,s.missed=true,true
return true
end
local function fK(s,jG,tz,speed)
local want=atan2s(tz-s.z,jG-s.x)or 0
local have=atan2s(s.vz,s.vx)or 0
local diff=((want-have+0x8000)%0x10000)-0x8000
if diff>0x800 then diff=0x800 elseif diff<-0x800 then diff=-0x800 end
local yaw=have+diff
s.vx=math.sin(yaw*math.pi/0x8000)*speed
s.vz=math.cos(yaw*math.pi/0x8000)*speed
end
local dc,bT={},0
local function eo(x,y,z)
bT=bT+1
local name="rcBang"..bT
local o=OF.gamemodes.show_token(name,E_MODEL_EXPLOSION,{x=x,y=y,z=z},nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=0
OF.util.optional("obj_scale",nil,o,1.5)
end
table.insert(dc,{name=name,age=0})
bW("explode",o)
end
racer.bang=eo
local function ep()
for at=#dc,1,-1 do
local b=dc[at]
b.age=b.age+1
if b.age>=K.BANG_FRAMES then
OF.gamemodes.hide_token(b.name)
table.remove(dc,at)
else
local o=OF.gamemodes.tokens[b.name]
if o~=nil then
o.oAnimState=b.age
OF.util.optional("obj_scale",nil,o,1.5+b.age/6)
end
end
end
end
local function bo(s)
s.bursting=true
eo(s.x,s.y,s.z)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and aa()and J.carried==0 then
local dx,dz=m.pos.x-s.x,m.pos.z-s.z
local spec=K.SHOT[s.kind]
if dx*dx+dz*dz<=spec.blast*spec.blast
and math.abs(m.pos.y-s.y)<=spec.blast and not racer.friend_global(s.owner)then
aT(m,spec.hit,s.id)
return
end
end
ab(s.id)
end
function racer.hear_the_shot(s,spec,me)
if s.warned or s.owner==me or not aa()then return false end
local fj=false
if spec.leader then
fj=racer.lead_for(s.owner)==0
elseif spec.homes then
fj=s.target==me
end
if not fj then return false end
s.warned=true
OF.gamemodes.cue("hazard")
return true
end
K.SHOT_MOVING={koopa=true,red=true,fire=true}
K.SHOT_MEETS={koopa=true,red=true,fire=true,goomba=true,bobomb=true}
function racer.shot_gone(s)
if s==nil or R[s.id]==nil then return end
local spec=K.SHOT[s.kind]
if spec~=nil and spec.blast~=nil then
OF.groups.send("MODE",{ofp=K.PACKET_HIT,id=s.id,
bx=math.floor(s.x),by=math.floor(s.y),bz=math.floor(s.z)})
bo(s)
return
end
eo(s.x,s.y,s.z)
ab(s.id)
OF.groups.send("MODE",{ofp=K.PACKET_HIT,id=s.id,hit=1})
end
function racer.spiny_clears()
local n,r2=0,K.SHOT_HIT*K.SHOT_HIT
for _,a in pairs(R)do
if R[a.id]~=nil and a.kind=="spiny"then
for _,b in pairs(R)do
if b~=a and R[b.id]~=nil and b.kind~="spiny"then
local dx,dz=b.x-a.x,b.z-a.z
if dx*dx+dz*dz<=r2 and math.abs(b.y-a.y)<=200 then
racer.shot_gone(b)
n=n+1
end
end
end
end
end
racer.spinyCleared=(racer.spinyCleared or 0)+n
return n
end
function racer.shots_meet()
if not OF.gamemodes.room_hand()then return 0 end
local n,r2=racer.spiny_clears(),K.SHOT_HIT*K.SHOT_HIT
for _,a in pairs(R)do
if R[a.id]~=nil and K.SHOT_MOVING[a.kind]and(a.vx~=0 or a.vz~=0)then
for _,b in pairs(R)do
if b~=a and R[b.id]~=nil and K.SHOT_MEETS[b.kind]then
local dx,dz=b.x-a.x,b.z-a.z
if dx*dx+dz*dz<=r2 and math.abs(b.y-a.y)<=200 then
racer.shot_gone(a)
racer.shot_gone(b)
n=n+1
break
end
end
end
end
end
racer.shotsMet=(racer.shotsMet or 0)+n
return n
end
function racer.shot_foe(s)
local gy=OF.forgeix
if gy==nil or gy.near==nil or not K.SHOT_MOVING[s.kind]or(s.vx==0 and s.vz==0)then return false end
local hu=false
gy.near("hit",s.x,s.y,s.z,K.SHOT_HIT,function(o)
if gy.hit(o,"shell","shell")then
hu=true
return true
end
end,{bodies=gy.ENEMY,dy=200})
if not hu then return false end
racer.shotFoes=(racer.shotFoes or 0)+1
eo(s.x,s.y,s.z)
ab(s.id)
OF.groups.send("MODE",{ofp=K.PACKET_HIT,id=s.id,hit=1})
return true
end
function racer.smash_reach()
if J.bill>0 then return math.max(K.BILL_HIT,K.SHOT_HIT),250 end
return K.SHOT_HIT,200
end
local function bs()
local m=gMarioStates[0]
local me=P(0)
ep()
racer.shots_meet()
for id,s in pairs(R)do
local spec=K.SHOT[s.kind]
s.age=s.age+1
racer.hear_the_shot(s,spec,me)
if s.age>spec.life then
if spec.fuse then bo(s)else ab(id)end
else
if s.lob then
s.vy=s.vy-K.BOMB_GRAVITY
s.y=s.y+s.vy
local h=ad(s.x,s.y,s.z)
if h==nil and s.age>K.BOMB_FLIGHT*3 then
ab(id)
elseif h~=nil and s.vy<0 and s.y<=h+(spec.fuse and K.BOMB_REST or(spec.rise or 40))then
s.lob=false
s.vx,s.vz=0,0
if spec.fuse then
s.y=h+K.BOMB_REST
bo(s)
else
s.y=h+(spec.rise or 40)
end
end
end
if spec.bounce and R[id]~=nil then
local PU=OF.powerups or{}
s.vy=(s.vy or 0)+(PU.BALL_GRAVITY or-2.0)*K.FIRE_GRAVITY_K
s.y=s.y+s.vy
local h=ad(s.x,s.y+100,s.z)
if h==nil then
ab(id)
elseif s.y<=h+20 then
s.y=h+20
s.vy=math.max(K.FIRE_HOP,-(s.vy or 0)*-(PU.BALL_BOUNCE or-0.9))
end
end
local cx=false
if s.kind=="red"and not s.noHome then
local g=racer.guest==nil and racer.bullet_gate(s,O(),bz(s.target))or nil
if g~=nil then
fK(s,g.x,g.z,racer.flight_speed(s,spec))
cx=true
end
end
if s.kind=="red"and not cx then racer.red_missed(s,spec)end
if spec.homes and not cx and not s.noHome and s.age>(spec.straight or 0)then
local tp=bz(s.target)
if spec.leader then
local fk=racer.lead_for(s.owner)
tp=fk~=nil and gMarioStates[fk]~=nil
and gMarioStates[fk].pos or nil
end
if tp~=nil then
fK(s,tp.x,tp.z,racer.flight_speed(s,spec))
if spec.fly then s.y=s.y+((tp.y+150)-s.y)*0.1 end
if spec.blast~=nil then
local dx,dz=tp.x-s.x,tp.z-s.z
if dx*dx+dz*dz<=300*300 then bo(s)end
end
end
end
if spec.hover~=nil and R[id]~=nil then
local h=ad(s.x,s.y+K.BULLET_CLIMB,s.z)
if h~=nil then s.y=s.y+((h+spec.hover)-s.y)*0.5 end
end
if R[id]~=nil and(s.vx~=0 or s.vz~=0)then
if not spec.fly then
local wall=fi(s.x,s.y,s.z,s.vx,s.vz)
if wall~=nil then
if spec.bounces~=nil and s.bounces<spec.bounces
and wall.normal~=nil then
local wx,wz=aR(wall.normal.x,wall.normal.z)
local hv=s.vx*wx+s.vz*wz
s.vx=s.vx-2*hv*wx
s.vz=s.vz-2*hv*wz
s.bounces=s.bounces+1
bW("bounce",OF.gamemodes.tokens[aZ(id)])
elseif s.lob then
s.vx,s.vz=0,0
else
bW("bounce",OF.gamemodes.tokens[aZ(id)])
ab(id)
end
end
end
if R[id]~=nil then
s.x=s.x+s.vx
s.z=s.z+s.vz
if spec.ground and not s.lob then
local h=ad(s.x,s.y,s.z)
if h==nil then ab(id)else s.y=h+(spec.rise or 40)end
end
end
end
if R[id]~=nil then racer.shot_foe(s)end
if R[id]~=nil and m~=nil and m.pos~=nil and aa()
and J.carried==0 and not(s.owner==me and s.age<K.SHOT_SAFE_OWN)
and(m.action~=K.ride().RIDE_HIT)and not racer.friend_global(s.owner)then
local fL=spec.arm==nil or s.age>=spec.arm or s.lob
local dx,dy,dz=m.pos.x-s.x,m.pos.y-s.y,m.pos.z-s.z
local reach,gz=racer.smash_reach()
if fL and(J.starred>0 or J.bill>0)and s.owner~=me
and dx*dx+dz*dz<=reach*reach and math.abs(dy)<=gz then
bW("smash")
ab(id)
OF.groups.send("MODE",{ofp=K.PACKET_HIT,id=id})
elseif fL and spec.leader==nil
and dx*dx+dz*dz<=K.SHOT_HIT*K.SHOT_HIT and math.abs(dy)<=200 then
if spec.blast~=nil then bo(s)else aT(m,spec.hit,id)end
end
end
if R[id]~=nil then
local model=_G[K.ITEMS[s.kind=="koopa"and"koopa"or s.kind].model]
local look=K.SHOT_LOOK[s.kind]or{}
local token=OF.gamemodes.show_token(aZ(id),model,
{x=s.x,y=s.y,z=s.z},look.spin)
if token~=nil then racer.dress_shot(token,s)end
if token~=nil and s.kind=="fakebox"then
token.oAnimState=K.FAKE_LOOK
token.oFaceAngleRoll=0x8000
racer.ghost_box(token)
end
end
end
end
end
racer.update_shots=bs
K.BURST_TRUST=1500
function racer.hear_hit(data)
if type(data.id)~="number"then return false end
local s=R[data.id]
if s==nil then
racer.mark_downed(data.id)
return false
end
local spec=K.SHOT[s.kind]
local g4,by,g5=tonumber(data.bx),tonumber(data.by),tonumber(data.bz)
if spec~=nil and spec.blast~=nil and g4~=nil and by~=nil and g5~=nil
and OF.finite(g4)and OF.finite(by)and OF.finite(g5)
and(g4-s.x)^2+(g5-s.z)^2<=K.BURST_TRUST*K.BURST_TRUST then
s.x,s.y,s.z=g4,by,g5
bo(s)
return true
end
if data.hit==1 and racer.bang~=nil then racer.bang(s.x,s.y,s.z)end
ab(data.id)
return true
end
function racer.hear_packet(data)
if data.ofp==K.PACKET_FIRE then
if type(data.id)~="number"or K.SHOT[data.k]==nil then return end
local hU=dp(data.k,data.id,math.floor(data.id/10000),tonumber(data.x)or 0,
tonumber(data.y)or 0,tonumber(data.z)or 0,tonumber(data.yaw)or 0,
tonumber(data.spd)or 0,tonumber(data.t))
racer.fire_flags(hU,data.f)
if data.k=="spiny"then racer.heard_use("spiny")end
elseif data.ofp==K.PACKET_HIT then
racer.hear_hit(data)
elseif data.ofp==K.PACKET_ZAP then
if not aa()then return end
if data.by==P(0)or J.starred>0 or J.boo>0 then return end
racer.heard_use("lightning")
if racer.friend_global(data.by)then return end
if J.bill>0 then return end
if J.shield>0 then J.shield=0 N()return end
J.shrunk=K.SHRINK_FRAMES
J.boost=0
local m=gMarioStates[0]
if m~=nil and K.ride().RIDE_HIT~=nil then set_mario_action(m,K.ride().RIDE_HIT,K.HIT_SPIN)end
racer.drift_reset()
N()
elseif data.ofp==K.PACKET_ORBIT then
racer.hear_orbit(data)
elseif data.ofp==K.PACKET_POW then
racer.hear_pow(data)
elseif data.ofp==K.PACKET_HORN then
racer.hear_horn(data)
elseif data.ofp==K.PACKET_BILL then
racer.hear_bill(data)
elseif OF.kartitems~=nil and data.ofp==OF.kartitems.PACKET_COINS then
OF.kartitems.hear_coins(data)
elseif data.ofp==K.PACKET_STEAL then
if data.to~=P(0)then return end
if racer.friend_global(data.by)then return end
if mine.item~=""or(mine.item2 or"")~=""then
if mine.item~=""then racer.spend_slot()else mine.item2,mine.count2="",0 end
mine.hold=0
N()
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("ITEM STOLEN"),nil,{tone="bad"})
end
end
end
end
OF.gamemodes.hook("shellrace",HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or type(data.ofp)~="string"then return end
local hw=OF.gamemodes.current()
if hw==nil or hw.key~="shellrace"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
racer.hear_packet(data)
end)
local aw={}
K.BUBBLE_SCALE,K.BUBBLE_LIFT=5.0,70
K.bubbleAt={x=0,y=0,z=0}
function racer.place_bubble(index,m,on)
local name="rcBubble"..index
if not on or m==nil or m.pos==nil or E_MODEL_BUBBLE==nil then
OF.gamemodes.hide_token(name)
return nil
end
K.bubbleAt.x,K.bubbleAt.y,K.bubbleAt.z=m.pos.x,m.pos.y+K.BUBBLE_LIFT,m.pos.z
local o=OF.gamemodes.show_token(name,E_MODEL_BUBBLE,K.bubbleAt,nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
OF.util.optional("obj_scale",nil,o,K.BUBBLE_SCALE)
end
return o
end
OF.gamemodes.hook("shellrace",HOOK_MARIO_UPDATE,function(m)
if m==nil or m.marioObj==nil then return end
local hx=OF.gamemodes.current()
if hx==nil or hx.key~="shellrace"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local index=m.playerIndex
if type(index)~="number"or not aq(index)then return end
racer.rider_fx(m,index)
end)
function racer.rider_fx(m,index)
local letters=index==0 and ak()or ag(index).fx
if letters:find("s",1,true)and(m.invincTimer or 0)<K.STAR_FLICKER then
m.invincTimer=K.STAR_FLICKER
end
if letters:find("s",1,true)and PARTICLE_SPARKLES~=nil then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES)
end
if letters:find("h",1,true)and PARTICLE_SPARKLES~=nil then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES)
end
racer.place_bubble(index,m,letters:find("h",1,true)~=nil)
if letters:find("v",1,true)and(m.invincTimer or 0)<K.STAR_FLICKER then m.invincTimer=K.STAR_FLICKER end
local bg=m.marioObj.header~=nil and m.marioObj.header.gfx or nil
if bg==nil or bg.scale==nil then return end
racer.spinPhase=racer.spinPhase or{}
if letters:find("f",1,true)then
racer.spinPhase[index]=((racer.spinPhase[index]or 0)+K.FEATHER_TURN)%0x10000
local yaw=math.floor((m.faceAngle.y or 0)+racer.spinPhase[index])%0x10000
if bg.angle~=nil then bg.angle.y=yaw>0x7FFF and yaw-0x10000 or yaw end
else
racer.spinPhase[index]=nil
end
if letters:find("u",1,true)then
bg.scale.x,bg.scale.y,bg.scale.z=0,0,0
aw[index]=true
elseif letters:find("q",1,true)then
bg.scale.x,bg.scale.y,bg.scale.z=1.2,0.3,1.2
aw[index]=true
elseif letters:find("k",1,true)then
bg.scale.x,bg.scale.y,bg.scale.z=0.6,0.6,0.6
aw[index]=true
elseif aw[index]then
bg.scale.x,bg.scale.y,bg.scale.z=1,1,1
aw[index]=nil
end
end
local mode={
key="shellrace",
contract={
syncKeys={"ofM_RcGrid","ofM_RcOrder","ofM_RcSeed","ofM_RcKo"},
late="watch",
death="fake",
respawn="own",
leaves=function(_,_)
end,
endStats={"Place","Time"},
controls={},
rules="Race your car round the track - items from the boxes, drift and slipstream for boosts. First home wins.",
},
kartSteer=true,
gasButtons=true,
carRide=true,
kartFeel=true,
wallSlide=true,
name="Turbo Racer",
blurb="laps in a car or a shopping cart - items, coins, drift boosts and a Lakitu",
how="Everybody races a car round the track.\n"
.."Laps on the race tracks built for it, never a game level.\n"
.."Z is the gas, X the brake; the stick steers.\n"
.."Boxes give items: B uses one, back on the stick drops it.\n"
.."Hold X and steer through a bend to drift; let go to boost.\n"
.."Stay right behind a rider to charge a slipstream boost.\n"
.."Fall off and a Lakitu fishes you back onto the road.\n"
.."It ends when all but the last are home - first home wins.",
minPlayers=2,
maps="surveyed",
surveyKeys={"floodStart","floodGoal"},
studioTracksOnly="Turbo Racer runs only on the race tracks built for it.",
contentActs={[LEVEL_BBH or-2]=2},
room={sweep={"cannons","pickups","enemies","bosses","projectiles",
"spawners"}},
music=K.MUSIC,
defaultLimit=300,
countsUp=true,
roamOnCountdown=true,
centreCount=3,
teams=false,
resultsBy="splits",
placesOnBoard=true,
options={
{key="format",name="Race type",
help="a normal race, or the last places out at checkpoints",
choices={
{key="race",name="race",
help="everybody to the finish line, nobody out on the way"},
{key="knockout",name="knockout",
help="the last places go out at each checkpoint; the rest race the final"},
}},
{key="vehicle",name="Vehicle",
help="what everybody races in",
choices={
{key="car",name="car",
help="gas, brake and a powerslide - the usual race"},
{key="cart",name="shopping cart",
help="pushed off on the beat; it flutters fast - R holds it"},
}},
{key="laps",name="Laps",
help="how many laps a race on a host-built track is",
choices={
{key="track",name="what the track says",
help="the track's own number, three if it says none"},
{key="1",name="one",help="one lap"},
{key="2",name="two",help="two laps"},
{key="3",name="three",help="three laps"},
{key="5",name="five",help="five laps"},
}},
{key="class",name="Speed class",
help="how fast every ride in the race goes",
choices={
{key="50",name="50cc",
help="the ride's own speed - the usual race"},
{key="100",name="100cc",
help="every ride an eighth faster"},
{key="150",name="150cc",
help="every ride a quarter faster"},
}},
{key="items",name="Items",
help="what the item boxes hand out",
choices={
{key="normal",name="normal",
help="defence at the front, speed at the back"},
{key="off",name="off",
help="no boxes on the track at all"},
{key="frantic",name="frantic",
help="everybody rolls as if two places further back"},
}},
{key="coins",name="Coins",
help="whether coins on the track make a ride faster",
choices={
{key="speed",name="on",
help="each held is a little top speed, ten at most"},
{key="off",name="off",
help="nothing to pick up but boxes"},
}},
{key="rocket",name="Rocket start",
help="press Z just before GO for a boost",
choices={
{key="on",name="on",help="half a second's window before GO"},
{key="off",name="off",help="everybody leaves the line alike"},
}},
{key="knock",name="Time off the ride after a hit",
help="how long anything that takes the ride costs you",
choices={
{key="beat",name="half a second",
help="on your feet long enough to see it"},
{key="none",name="none",
help="the ride is back under you the same frame"},
{key="moment",name="a second and a half",
help="a moment on your feet before the ride comes back"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
mode.outWord="Eliminated"
function mode.out_cause()
return racer.ko~=nil and racer.ko.cause or nil
end
function racer.venue_only()
return type(mode.studioTracksOnly)=="string"and mode.studioTracksOnly or nil
end
mode.PREVIEW_FRAMES=100
function mode.openingShot()
local t=O()
local D=OF.director
if D==nil or t==nil or type(t.gates)~="table"or#t.gates<2 then return nil end
local dV={}
for _,g in ipairs(t.gates)do dV[#dV+1]={x=g.x,y=g.y+100,z=g.z}end
dV[#dV+1]=dV[1]
return{frames=mode.PREVIEW_FRAMES,pose=D.ride(dV,300,0.05),caption=OF.lang.t("The track")}
end
mode.presets={
{key="classic",name="Classic",help="the usual race",sets={}},
{key="gp",name="Grand Prix",help="three laps at 100cc",
sets={laps="3",class="100"}},
{key="trial",name="Time trial",help="no items, coins are speed",
sets={items="off",coins="speed"}},
{key="frantic",name="Frantic",help="150cc and frantic items",
sets={class="150",items="frantic"}},
{key="knockout",name="Knockout",help="the last places go out at checkpoints",
sets={format="knockout"}},
}
mode.boardTitle="Race"
mode.forgePreviews=true
mode.kartItems=true
function mode.countdown_plate_room()
if OF.util.asks(OF.shellcart,"plate_room")then return OF.shellcart.plate_room()end
return nil
end
function mode.countdown_plate(x,y,w,k)
if OF.util.asks(OF.shellcart,"plate")then OF.shellcart.plate(x,y,w,k)end
end
racer.mode=mode
mode.seat={
take=function(cM)
local B=racer.billRide
if B~=nil and B.hitAt~=nil then B.hitAt[cM]=nil end
local H=racer.koHost
local g=OF.gamemodes.global_of(cM)
if H==nil or H.out==nil or g==nil then return nil end
local kept=H.out[g]
H.out[g]=nil
return kept
end,
give=function(eq,kept,hV)
local H=racer.koHost
if hV~="back"or kept==nil or H==nil or H.out==nil then return end
local g=OF.gamemodes.global_of(eq)
if g~=nil then H.out[g]=kept end
end,
}
mode.shape_ride=racer.shape_ride
function mode.ride_jump(m)
local pad=m~=nil and m.controller or nil
if pad~=nil and((pad.buttonPressed or 0)&racer.BUTTONS.hop)~=0 then return 0 end
return false
end
function mode.terms()
if OF.gamemodes.option_showing("shellrace","format")=="knockout"then
return OF.lang.t("the last places go out at each checkpoint")
end
return OF.lang.t("all but the last home")
end
K.FINISH_SECONDS=30
local aM,ah,ax=false,false,false
function racer.backstop_for(t)
if t==nil then return nil end
return 2*(t.par or 45)*a2(t)+60
end
function racer.spin_heading(t,done,x,y,z,before)
if t~=nil and t.kind=="lap"and t.gates~=nil and#t.gates>0 then
local jH,jI=racer.road_dir(t,done or 0,x,z)
return bd(jH,jI)%0x10000
end
if t~=nil and t.route~=nil and t.route.points~=nil and#t.route.points>=2 then
local s=racer.along_route(t.route,x,y,z,nil)
local _,_,_,nx,nz=racer.road_at(t.route,s)
return bd(nx,nz)%0x10000
end
return before
end
function mode.spin_heading(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return nil end
return racer.spin_heading(O(),mine.done,m.pos.x,m.pos.y,m.pos.z,K.ride().spinFrom)
end
function mode.setup(players,dW)
aM=dW~=nil and tonumber(dW.limit)~=nil
ah,ax=false,false
local cf={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_RACE)
local g=P(entry.localIndex)
if g~=nil then table.insert(cf,g)end
end
local seed=math.random(1,1000000)
local fl={}
if type(bh)=="table"then
for place,g in ipairs(bh)do fl[g]=place end
end
table.sort(cf,function(a,b)
local ra,rb=fl[a],fl[b]
if ra~=nil and rb~=nil then return ra>rb end
if(ra~=nil)~=(rb~=nil)then return ra~=nil end
return mix(seed,a,0)<mix(seed,b,0)
end)
OF.util.publish("ofM_RcSeed",seed)
OF.util.publish("ofM_RcGrid",ba(cf))
OF.util.publish("ofM_RcOrder",ba(cf))
end
function mode.side_place(side)
if side~=nil then return nil end
local np=gNetworkPlayers[0]
if np==nil then return nil end
local list=aX()
if#list>0 then
local t=aG(list)
if t~=nil then
return{x=t.start.x,y=t.start.y,z=t.start.z,
level=np.currLevelNum,area=np.currAreaIndex}
end
end
if racer.venue_only()then return nil end
local here={level=np.currLevelNum,area=np.currAreaIndex}
local at=OF.gamemodes.surveyed(here,"floodStart")
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,level=np.currLevelNum,area=np.currAreaIndex}
end
function mode.death_place()
local at=OF.gamemodes.round_place()
if at==nil then return nil end
local t=O()
local cV=bq(t)
if cV==nil then
if racer.venue_only()then return nil end
cV=OF.gamemodes.surveyed(at,"floodStart")
if cV==nil then return nil end
end
return{x=cV.x,y=cV.y,z=cV.z,level=at.level,area=at.area}
end
function mode.pin()
local hW=gNetworkPlayers[0]
if hW==nil then return end
local _,why=a8(hW.currLevelNum,hW.currAreaIndex)
if why~=nil then aP=why end
end
function mode.on_start()
racer.drift_reset()
racer.gap_reset()
racer.slip_reset()
aH=0
a3=false
aj=nil
aW.home=nil
frame=0
bH,cs,bl={},{},{}
racer.forget_items()
ai=99
av=0
U=nil
al=0
racer.line_forget()
a4=nil
K.carrying=nil
mode.music=K.MUSIC
bP=0
b_=nil
bi,b0,bJ=nil,nil,0
T.judged=false
racer.overrev=false
aL()
aN()
bp()
K.forget_grid()
racer.ko_forget()
end
function mode.cleanup()
racer.ram_forget()
racer.drift_reset()
racer.gap_reset()
racer.slip_reset()
if K.ride().open_the_ways~=nil then K.ride().open_the_ways()end
if K.ride().car_cleanup~=nil then K.ride().car_cleanup()end
if OF.util.asks(OF.shellcart,"cleanup")then OF.shellcart.cleanup()end
aH=0
a3=false
aj=nil
for index in pairs(aw)do
local m=gMarioStates[index]
local eQ=m~=nil and m.marioObj~=nil and m.marioObj.header~=nil
and m.marioObj.header.gfx or nil
if eQ~=nil and eQ.scale~=nil then
eQ.scale.x,eQ.scale.y,eQ.scale.z=1,1,1
end
end
aw={}
cl()
a6()
aL()
racer.forget_items()
OF.gamemodes.every_seat(function(index)racer.hide_extras(index)end)
T={count1At=nil,pressedAt=nil,judged=false,early=false}
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and OF.util.asks(OF.shellride,"on_the_ride")and OF.shellride.on_the_ride(m)then
mario_set_forward_vel(m,0)
set_mario_action(m,ACT_IDLE,0)
end
aP=nil
K.carrying=nil
mode.music=K.MUSIC
aN()
OF.util.publish_row(0,"ofRcState",nil)
bp()
K.forget_grid()
racer.ko_forget()
if OF.util.is_host()then
OF.util.publish("ofM_RcSeed",nil)
OF.util.publish("ofM_RcGrid",nil)
OF.util.publish("ofM_RcOrder",nil)
OF.util.publish("ofM_RcKo",nil)
end
end
K.RIDE_GROUPS=nil
local function fm(m)
if m==nil or m.action==nil then return false end
if(m.health or 0)<0x100 then return false end
if K.RIDE_GROUPS==nil then
K.RIDE_GROUPS={
[ACT_GROUP_STATIONARY]=true,
[ACT_GROUP_MOVING]=true,
[ACT_GROUP_AIRBORNE]=true,
}
end
return K.RIDE_GROUPS[m.action&ACT_GROUP_MASK]==true
end
local function aE(m)
return OF.util.asks(OF.shellride,"on_the_ride")and OF.shellride.on_the_ride(m)
end
racer.on_the_ride=aE
K.ROCKET_WINDOW=15
K.ROCKET_BEST=7
local function b6(a_)
if a_==nil or a_<1 or a_>K.ROCKET_WINDOW then return 0 end
return math.max(8,24-math.abs(a_-K.ROCKET_BEST)*2)
end
racer.rocket_boost=b6
local bA,cy=nil,nil
function K.countdown_track()
local gA=gNetworkPlayers[0]
if gA==nil then return nil end
local key=dm(gA.currLevelNum,gA.currAreaIndex)
if cy==key then return bA end
if#aX()==0 then return nil end
bA=a8(gA.currLevelNum,gA.currAreaIndex)
cy=key
return bA
end
function K.forget_grid()bA,cy=nil,nil end
racer.countdown_track=K.countdown_track
local function du(m,t)
t=t or O()
if t==nil then return end
local gB=dP()
if gB==nil then return end
local x,y,z=c_(t,gB)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=bd(t.start.nx,t.start.nz)
if m.marioObj~=nil then
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=x,y,z
m.marioObj.oMoveAngleYaw=m.faceAngle.y
end
end
local function cN(m)
if not OF.util.can_play(0)then return end
local count=gGlobalSyncTable.ofGmCount or 99
local gC=K.ride()
local eR=type(gC.buttons)=="function"and gC.buttons().gas or Z_TRIG or 0x2000
local fX=m.controller~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,eR)
local t=O()or K.countdown_track()
if count<=3 or(t~=nil and t.studio)then du(m,t)end
T.tick=(T.tick or 0)+1
if count==1 and T.count1At==nil then T.count1At=T.tick end
if OF.util.asks(OF.shellcart,"on")and OF.shellcart.on()then
OF.shellcart.push_frame(m,count,OF.gamemodes.option_now("rocket")~="off")
OF.input.freeze(m)
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
local hX=m.controller~=nil and OF.util.has_flag(m.controller.buttonDown or 0,eR)
if hX then
if T.holdFrom==nil then T.holdFrom=T.tick end
else
T.holdFrom=nil
end
if fX and OF.gamemodes.option_now("rocket")~="off"then
if count>=2 then
T.early=true
elseif T.pressedAt==nil then
T.pressedAt=T.tick
end
end
OF.input.freeze(m)
m.vel.x,m.vel.z,m.forwardVel=0,0,0
end
local function dv()
if T.judged then return end
T.judged=true
if OF.util.asks(OF.shellcart,"on")and OF.shellcart.on()then
OF.shellcart.judge_push()
return
end
if OF.gamemodes.option_now("rocket")~="off"and T.holdFrom~=nil and T.count1At~=nil
and T.holdFrom<=T.count1At then
racer.overrev=true
return
end
if T.early or T.pressedAt==nil or T.count1At==nil then return end
local before=(T.count1At+30)-T.pressedAt
local boost=b6(before)
if boost>0 then
racer.give_boost(boost,K.BOOST_MULT)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("ROCKET START"),nil)
end
end
end
K.RAM_COOL=12
K.ramCool={}
function racer.ram_forget()
K.ramCool={}
if K.ride().shove~=nil then K.ride().shove.x,K.ride().shove.z=0,0 end
end
function racer.bump_skip(i)
local hy=OF.gamemodes.current()
if hy==nil or hy.key~="shellrace"or not aq(i)then return false end
return(J.starred>0)~=(ag(i).fx:find("s",1,true)~=nil)
end
function racer.bump_scale(i)
local hz=OF.gamemodes.current()
if hz==nil or hz.key~="shellrace"then return nil end
if J.starred>0 or J.bill>0 then return 0 end
local hY=OF.kartitems
if hY==nil then return nil end
local mi,m0=tonumber(hY.mass_of(i)),tonumber(hY.mass_of(0))
if mi==nil or m0==nil then return nil end
local k=mi/math.max(0.1,m0)
return math.max(0.35,math.min(2.5,k))
end
function racer.ram_frame(m)
local fo=K.ride()
if fo.bump_skip~=racer.bump_skip then fo.bump_skip=racer.bump_skip end
if fo.bump_scale~=racer.bump_scale then fo.bump_scale=racer.bump_scale end
if fo.ram_kick==nil or fo.car_mode==nil then return end
local now=(X()or 0)
if not fo.car_mode()then
for i=1,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[i]
local jJ=(o~=nil and aq(i))and ag(i).fx or""
local fp=(J.starred>0)~=(jJ:find("s",1,true)~=nil)
if(K.ramCool[i]or-1)<=now and o~=nil and aq(i)and aE(o)and not fp
and math.abs((o.pos.y or 0)-m.pos.y)<fo.RAM_HIGH then
local dX,gD=fo.ram_kick(m.pos.x,m.pos.z,m.vel.x or 0,m.vel.z or 0,
o.pos.x,o.pos.z,o.vel.x or 0,o.vel.z or 0)
if dX~=nil then racer.bumped=(racer.bumped or 0)+1 end
local er=dX~=nil and racer.bump_scale(i)or nil
if er~=nil then dX,gD=dX*er,gD*er end
if dX~=nil then
K.ramCool[i]=now+K.RAM_COOL
local iZ,jK,jL=fo.ram_split(m.forwardVel or 0,m.faceAngle.y or 0,dX,gD)
m.forwardVel=iZ
fo.shove.x,fo.shove.z=fo.shove.x+jK,fo.shove.z+jL
OF.util.optional("queue_rumble_data_mario",nil,m,4,40)
if SOUND_ACTION_METAL_BONK~=nil then OF.gamemodes.round_sound(SOUND_ACTION_METAL_BONK)end
end
end
end
end
fo.shove_step(m)
end
OF.gamemodes.hook("shellrace",HOOK_ALLOW_PVP_ATTACK,function(dw,eS)
if dw==nil or eS==nil then return nil end
if aq(dw.playerIndex)or aq(eS.playerIndex)then return false end
return nil
end)
K.BOUNCED=nil
OF.gamemodes.hook("shellrace",HOOK_BEFORE_SET_MARIO_ACTION,function(m,gE)
if m==nil or m.playerIndex~=0 or not aE(m)then return nil end
if K.BOUNCED==nil then
K.BOUNCED={}
for _,a in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,ACT_SPECIAL_TRIPLE_JUMP,
ACT_FLYING_TRIPLE_JUMP,ACT_TWIRLING,ACT_HOLD_JUMP})do
if a~=nil then K.BOUNCED[a]=true end
end
end
if K.BOUNCED[gE]then return K.ride().RIDE_AIR end
return nil
end)
function racer.end_frame(m)
if J.carried>0 then
fG(m,true)
return
end
if K.ride().end_rest~=nil then K.ride().end_rest(m)end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if m.controller~=nil and((m.controller.buttonPressed or 0)&racer.BUTTONS.swap)~=0 then racer.wantSwap=true end
local dd=OF.gamemodes.state()
if(dd==OF.gamemodes.ACTIVE or dd==OF.gamemodes.COUNTDOWN)
and OF.util.round_screen()and K.ride().shut_the_ways~=nil then
K.ride().shut_the_ways(false)
end
if dd==OF.gamemodes.COUNTDOWN then
if OF.gamemodes.role(0)==K.ROLE_RACE then cN(m)end
K.fromGrid=true
return
end
if dd~=OF.gamemodes.ACTIVE then
if OF.gamemodes.is_over()and aq(0)then racer.end_frame(m)end
return
end
if not aa()then return end
if K.ride().RIDE_GROUND==nil then return end
if J.carried>0 then
fG(m)
return
end
if J.bill>0 then
racer.bill_frame(m)
return
end
if aE(m)then
aH=0
racer.ram_frame(m)
return
end
aH=aH+1
if aH<bK()then return end
if not fm(m)then return end
aH=0
if K.fromGrid then
K.fromGrid=false
local t=O()
if t~=nil and t.start~=nil and t.start.nx~=nil then
m.faceAngle.y=bd(t.start.nx,t.start.nz)
if m.marioObj~=nil then m.marioObj.oMoveAngleYaw=m.faceAngle.y end
end
end
if(m.forwardVel or 0)<K.PUSH_OFF then mario_set_forward_vel(m,K.PUSH_OFF)end
set_mario_action(m,K.ride().RIDE_GROUND,0)
end
K.STAR_MUSIC=SEQ_EVENT_POWERUP
function racer.star_music()
local want=(J.starred>0 and K.STAR_MUSIC~=nil)and K.STAR_MUSIC or K.MUSIC
if mode.music~=want then mode.music=want end
end
local function dY()
local before=ak()
local eT=J.golden>0
local fY=J.fire>0
for k,v in pairs(J)do
if v>0 then J[k]=v-1 end
end
if eT and J.golden==0 and mine.item=="golden"then
racer.spend_slot()
N()
end
if fY and J.fire==0 and mine.item=="fire"then
racer.spend_slot()
N()
end
if racer.feather_air~=nil and racer.feather_air>0 then racer.feather_air=racer.feather_air-1 end
if before~=ak()then N()end
racer.star_music()
end
K.OFF_COURSE={marigoldbay=700,ochremesa=800,afterhours=650,whitecrown=800,cometcrown=600}
K.OFF_FRAMES,K.OFF_STEPS=54,8
racer.offFor=0
function racer.off_line(t)
if t.offLine~=nil then return t.offLine end
local g,n,out=t.gates,#t.gates,{}
for i=1,n do
local p0,p1,p2,p3=g[((i-2)%n)+1],g[i],g[(i%n)+1],g[((i+1)%n)+1]
for k=0,K.OFF_STEPS-1 do
local u=k/K.OFF_STEPS
local u2,u3=u*u,u*u*u
local function i_(a,b,c,d)return 0.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u2+(3*b-a-3*c+d)*u3)end
out[#out+1]={i_(p0.x,p1.x,p2.x,p3.x),i_(p0.z,p1.z,p2.z,p3.z),((p1.w or 0)+((p2.w or 0)-(p1.w or 0))*u)*0.5}
end
end
t.offLine=out
return out
end
function racer.off_road(t,x,z)
local L=racer.off_line(t)
local best=1e18
for i=1,#L do
local a,b=L[i],L[(i%#L)+1]
local g6,g7=b[1]-a[1],b[2]-a[2]
local gF=g6*g6+g7*g7
local u=gF>0 and math.max(0,math.min(1,((x-a[1])*g6+(z-a[2])*g7)/gF))or 0
local jM,jN=a[1]+g6*u,a[2]+g7*u
local d=math.sqrt((x-jM)^2+(z-jN)^2)-(a[3]+(b[3]-a[3])*u)
if d<best then best=d end
end
return best
end
function racer.off_course(m,t)
local key=OF.venues~=nil and OF.venues.built or nil
local eU=key~=nil and K.OFF_COURSE[key]or nil
if eU==nil or t.kind~="lap"or#t.gates<4 or m.action~=K.ride().RIDE_GROUND then
racer.offFor=0
return false
end
if racer.off_road(t,m.pos.x,m.pos.z)>eU then racer.offFor=racer.offFor+1 else racer.offFor=0 end
if racer.offFor<K.OFF_FRAMES then return false end
racer.offFor=0
return true
end
local function dL(m,t)
if J.carried>0 then return end
local manual=m.controller~=nil
and((m.controller.buttonPressed or 0)&D_JPAD)~=0
if manual then am(K.LAKITU_MANUAL)return end
local b7=nil
if t.kind=="lap"and mine.done>0 then
b7=t.gates[((mine.done-1)%#t.gates)+1].y
elseif t.kind=="lap"and t.start~=nil then
b7=t.start.y
elseif t.kind=="line"then
b7=a4~=nil and a4.y or t.start.y
end
if b7~=nil and m.pos.y<b7-K.FALL_BELOW and(m.vel.y or 0)<0 then
am(0)
return
end
for _,o in ipairs(t.outs)do
local dx,dz=m.pos.x-o.x,m.pos.z-o.z
if dx*dx+dz*dz<=o.r*o.r and m.pos.y>=o.y and m.pos.y<=o.y+o.h then
am(0)
return
end
end
if t.waterDeadly and m.waterLevel~=nil and m.pos.y<m.waterLevel-40 then
am(0)
return
end
if t.lavaDeadly and m.floor~=nil and m.floor.type==SURFACE_BURNING
and m.pos.y<=(m.floorHeight or m.pos.y)+10 then
am(0)
return
end
if racer.off_course(m,t)then
am(0)
return
end
if t.kind=="line"and m.action==K.ride().RIDE_GROUND and frame%30==0
and m.floor~=nil and m.floor.type~=SURFACE_BURNING
and m.floor.type~=SURFACE_DEATH_PLANE then
a4={x=m.pos.x,y=m.pos.y+50,z=m.pos.z,yaw=m.faceAngle.y or 0}
end
end
local function b8(m,t)
for _,b in ipairs(t.boosts)do
local dx,dz=m.pos.x-b.x,m.pos.z-b.z
if dx*dx+dz*dz<=b.r*b.r and math.abs(m.pos.y-b.y)<=200 then
local g8=J.boost<=0
if racer.give_boost(K.PANEL_FRAMES,K.PANEL_MULT,"pad")and g8 then
bW("boost")
end
end
end
end
racer.check_boosts=b8
racer.gaps={lead={},me={},leadDone=0,myDone=0}
function racer.gap_reset()
racer.gaps={lead={},me={},leadDone=0,myDone=0}
end
function racer.log_gates(now)
local G=racer.gaps
local hZ=ae()[1]
local d=mine.done
if hZ~=nil and hZ~=0 then d=math.max(d,ag(hZ).done)end
if d>G.leadDone then
for k=G.leadDone+1,d do
if G.lead[k]==nil then G.lead[k]=now end
end
G.leadDone=d
end
if mine.done>G.myDone then
for k=G.myDone+1,mine.done do G.me[k]=now end
end
G.myDone=mine.done
end
function racer.gap_frames(now)
local G=racer.gaps
local d=mine.done
if d<=0 or G.lead[d]==nil or G.me[d]==nil then return nil end
local gap=math.max(0,G.me[d]-G.lead[d])
local fM=G.lead[d+1]
if fM~=nil then gap=math.max(gap,now-fM)end
return gap
end
K.SLIP_REACH=700
K.SLIP_NEAR=100
K.SLIP_CONE=0.906
K.SLIP_MIN_SPEED=40
K.SLIP_CHARGE=75
K.SLIP_FRAMES,K.SLIP_MULT=20,10
racer.slip={charge=0,who=nil}
function racer.slip_reset()racer.slip.charge,racer.slip.who=0,nil end
function racer.draft_of(m)
if(m.forwardVel or 0)<K.SLIP_MIN_SPEED then return nil end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local i0,i1=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local best,es=nil,nil
for g9=1,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[g9]
if o~=nil and o.pos~=nil and OF.gamemodes.role(g9)==K.ROLE_RACE and aq(g9)
and(o.forwardVel or 0)>=K.SLIP_MIN_SPEED then
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>=K.SLIP_NEAR and d<=K.SLIP_REACH and math.abs(o.pos.y-m.pos.y)<200
and(dx*i0+dz*i1)/d>=K.SLIP_CONE then
local oy=o.faceAngle~=nil and o.faceAngle.y or 0
oy=oy*math.pi/0x8000
if math.sin(oy)*i0+math.cos(oy)*i1>=K.SLIP_CONE and(es==nil or d<es)then
best,es=g9,d
end
end
end
end
return best
end
function racer.slip_frame(m)
local S=racer.slip
local who=racer.draft_of(m)
S.who=who
if who==nil then
S.charge=math.max(0,S.charge-2)
return false
end
S.charge=S.charge+1
if S.charge<K.SLIP_CHARGE then return false end
S.charge=0
if racer.give_boost(K.SLIP_FRAMES,K.SLIP_MULT)then
OF.gamemodes.round_sound(SOUND_GENERAL_SWISH_AIR_2)
return true
end
return false
end
racer.PANEL_FRAMES,racer.PANEL_MULT=K.PANEL_FRAMES,K.PANEL_MULT
racer.K=K
K.PAD_SEEN=9000
K.GOAL_RING=400
K.PANEL_ARROWS=4
K.PANEL_SPAN=120
K.PANEL_FLAT=0.02
K.PANEL_LIFT=1
K.PANEL_YAW=0
K.PANEL_TONES={{255,176,0},{255,246,96}}
K.PANEL_FLOW=24
local b9=setmetatable({},{__mode="k"})
local ca,bt={},{}
local function dM()
local id=OF.util.optional("smlua_model_util_get_id",nil,"of_panel_arrows_geo")
if id==E_MODEL_ERROR_MODEL then id=nil end
return id
end
function racer.panel_clock()
local t=OF.util.optional("get_network_area_timer",nil)
if type(t)~="number"then t=OF.util.optional("get_global_timer",0)end
return t or 0
end
function racer.panel_tone(i,now)
local phase=now/K.PANEL_FLOW-(i-1)/K.PANEL_ARROWS
local k=math.max(0,math.min(1,0.5+0.75*math.cos(phase*2*math.pi)))
local a,b=K.PANEL_TONES[1],K.PANEL_TONES[2]
return math.floor(a[1]+(b[1]-a[1])*k+0.5),math.floor(a[2]+(b[2]-a[2])*k+0.5),
math.floor(a[3]+(b[3]-a[3])*k+0.5)
end
function racer.paint_panels(now)
if gfx_get_from_name==nil or gfx_get_command==nil or gfx_set_command==nil then return end
for i=1,K.PANEL_ARROWS do
local eV=ca[i]
if eV==nil then
local ok,i2=pcall(gfx_get_from_name,"of_panel_arrows_mat_"..tostring(i-1))
if ok and i2~=nil then eV=gfx_get_command(i2,3)end
ca[i]=eV
end
if eV~=nil then
local r,g,b=racer.panel_tone(i,now)
local key=r*65536+g*256+b
if bt[i]~=key then
bt[i]=key
pcall(gfx_set_command,eV,"gsDPSetEnvColor(%i, %i, %i, %i)",r,g,b,255)
end
end
end
end
local function cO(i)return"rcPanel"..tostring(i)end
function racer.show_panels(t,m)
if t==nil or m==nil or m.pos==nil then return 0 end
local model=dM()
local de=0
for i,pad in ipairs(t.boosts)do
local dx,dz=pad.x-m.pos.x,pad.z-m.pos.z
local token=nil
if model~=nil and dx*dx+dz*dz<=K.PAD_SEEN*K.PAD_SEEN then
token=OF.gamemodes.show_token(cO(i),model,
{x=pad.x,y=pad.y+K.PANEL_LIFT,z=pad.z},nil)
end
if token~=nil then
de=de+1
token.oFaceAngleYaw=(math.floor(atan2s(pad.nz or 1,pad.nx or 0)or 0)+K.PANEL_YAW)%0x10000
if not b9[token]then
local wide=pad.r/K.PANEL_SPAN
OF.util.optional("obj_scale_xyz",nil,token,wide,wide*K.PANEL_FLAT,wide)
b9[token]=true
end
else
OF.gamemodes.hide_token(cO(i))
end
end
if de>0 then
racer.paint_panels(racer.panel_clock())
else
ca,bt={},{}
end
return de
end
local function aJ(m)
if J.starred>0 or J.boo>0 or m.action==K.ride().RIDE_HIT then return end
for _,entry in ipairs(ay())do
local gG=entry.localIndex
if gG~=0 and ag(gG).fx:find("s",1,true)and not racer.friends(0,gG)then
local o=gMarioStates[gG]
if o~=nil and o.pos~=nil then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
if dx*dx+dz*dz<=150*150 and math.abs(dy)<=200 then
if aT(m,K.HIT_TUMBLE,nil,nil,P(gG))~=false and racer.bang~=nil then
racer.bang(m.pos.x,m.pos.y+60,m.pos.z)
racer.starRammed=(racer.starRammed or 0)+1
end
return
end
end
end
end
end
racer.check_star_contact=aJ
K.ORBIT_HIT,K.ORBIT_AGAIN=95,30
racer.orbitHitAt=-999
function racer.check_orbit_contact(m)
if J.carried>0 or m.action==K.ride().RIDE_HIT or frame-racer.orbitHitAt<K.ORBIT_AGAIN then return false end
local turn=frame*K.ORBIT_TURN*2*math.pi/30
for _,entry in ipairs(ay())do
local fZ=entry.localIndex
local n=(fZ~=0 and not racer.friends(0,fZ))and racer.orbit_count(fZ)or 0
local o=n>0 and gMarioStates[fZ]or nil
if o~=nil and o.pos~=nil then
for k=1,n do
local a=turn+(k-1)*2*math.pi/3
local x,y,z=o.pos.x+math.sin(a)*K.ORBIT_R,o.pos.y+K.ORBIT_LIFT,o.pos.z+math.cos(a)*K.ORBIT_R
local dx,dz=x-m.pos.x,z-m.pos.z
if dx*dx+dz*dz<=K.ORBIT_HIT*K.ORBIT_HIT and math.abs(y-m.pos.y)<=150 then
racer.orbitHitAt=frame
if racer.bang~=nil then racer.bang(x,y+20,z)end
aT(m,K.SHOT.koopa.hit,nil,nil,P(fZ))
OF.groups.send("MODE",{ofp=K.PACKET_ORBIT,to=P(fZ),by=P(0),
bx=math.floor(x),by_=math.floor(y),bz=math.floor(z)})
racer.orbitHits=(racer.orbitHits or 0)+1
return true
end
end
end
end
return false
end
function racer.hear_orbit(data)
if data.to~=P(0)or not(mine.orbit and K.ORBITS[mine.item]and mine.count>0)then return end
mine.count=mine.count-1
if mine.count<=0 then mine.item,mine.count,mine.orbit="",0,false end
N()
if racer.bang~=nil and data.bx~=nil then racer.bang(tonumber(data.bx)or 0,(tonumber(data.by_)or 0)+20,tonumber(data.bz)or 0)end
racer.orbitSpent=(racer.orbitSpent or 0)+1
end
K.FINISH_SETTLE=20
local function cP()
return(X()or 0)
end
function racer.finish_banner_frame()
if aj==nil then return nil end
if cP()<aj.at and not OF.gamemodes.finalPass then return nil end
local i3=aj
aj=nil
local place=i3.fallback
local order=ae()
for at,jO in ipairs(order)do
if jO==0 then place=at end
end
OF.util.publish_row(0,"ofScore",math.max(1,racer.ko_scored_field(az())-place+1))
if OF.util.asks(OF.hud,"banner")then
local h_=OF.util.asks(OF.hud,"ordinal")and OF.hud.ordinal(place)or nil
OF.hud.banner("objective",OF.lang.t("FINISHED"),h_,{quiet=true})
end
return place
end
function racer.forget_finish_banner()
aj=nil
end
local function a7()
a3=true
racer.final_lap_stop()
local place=#OF.gamemodes.with_role(K.ROLE_HOME)+1
OF.util.publish_row(0,"ofScore",math.max(1,racer.ko_scored_field(az())-place+1))
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.set_role(0,K.ROLE_HOME)
OF.gamemodes.cue("good")
local h0=OF.util.asks(OF.arms,"my_ping")and tonumber(OF.arms.my_ping())or 0
aj={at=cP()+K.FINISH_SETTLE+math.ceil((h0 or 0)*2/1000*30),
fallback=place}
end
racer.cross_the_line=a7
local function co(m,t)
if t.kind=="line"then
racer.line_gates_of(t)
K.line.frame=(K.line.frame or 0)+1
local now=K.line.frame
if U~=nil then
racer.line_step(t,U.x,U.y,U.z,m.pos.x,m.pos.y,m.pos.z,now)
end
U={x=m.pos.x,y=m.pos.y,z=m.pos.z}
local dx,dy,dz=t.goal.x-m.pos.x,t.goal.y-m.pos.y,t.goal.z-m.pos.z
if dx*dx+dy*dy+dz*dz<=K.FINISH_RADIUS*K.FINISH_RADIUS then
if not racer.line_clear(t)then
racer.say_missed(now)
return
end
mine.done=1
N()
a7()
end
return
end
if U==nil then
U={x=m.pos.x,y=m.pos.y,z=m.pos.z}
return
end
local count=#t.gates
local ha=t.gates[(mine.done%count)+1]
local eW=count>=3 and t.gates[((mine.done+1)%count)+1]or nil
local steps=0
if a9(ha,U.x,U.y,U.z,m.pos.x,m.pos.y,m.pos.z,true)then
steps=1
elseif eW~=nil and mine.done>0
and a9(eW,U.x,U.y,U.z,m.pos.x,m.pos.y,m.pos.z,true)then
steps=2
end
for _=1,steps do
al=0
mine.done=mine.done+1
local laps=a2(t)
if mine.done%count==1 then
local lap=cD(mine.done,count)
local now=OF.gamemodes.since_start()
if lap>=2 then
b_=now-bP
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.fill("LAP @  @",lap-1,
OF.gamemodes.clock(b_)),nil)
end
end
bP=now
if mine.done>=laps*count+1 then
N()
a7()
return
end
if lap==laps and laps>1 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("FINAL LAP"),nil)
end
if lap==laps and laps>1 and not racer.finalLap then racer.final_lap_start()end
end
N()
end
if steps==0 and mine.done>0 then
local bb=t.gates[((mine.done-1)%count)+1]
if al==0 then
if a9(bb,U.x,U.y,U.z,m.pos.x,m.pos.y,m.pos.z,false)then
al=1
end
else
local et=(m.pos.x-bb.x)*bb.nx+(m.pos.z-bb.z)*bb.nz
local side=(m.pos.x-bb.x)*bb.nz-(m.pos.z-bb.z)*bb.nx
if et>=0 or math.abs(side)>bb.w*0.5 or et<-K.GATE_BAND then
al=0
else
al=al+1
if al>=K.BACK_FRAMES and et<=-K.BACK_DEPTH then
al=0
mine.done=mine.done-1
N()
end
end
end
end
U.x,U.y,U.z=m.pos.x,m.pos.y,m.pos.z
end
racer.check_gates=co
K.WRONG_AFTER=60
K.WRONG_OFF=0x5555
function racer.road_dir(t,done,x,z)
local count=#t.gates
local bB=t.gates[(done%count)+1]
if done<=0 then return bB.nx,bB.nz end
local cg=t.gates[((done-1)%count)+1]
local past=(x-cg.x)*cg.nx+(z-cg.z)*cg.nz
local fN=(bB.x-x)*bB.nx+(bB.z-z)*bB.nz
local k=0.5
if past+fN>1 then k=math.max(0,math.min(1,past/(past+fN)))end
return aR(1000*(cg.nx*(1-k)+bB.nx*k),1000*(cg.nz*(1-k)+bB.nz*k))
end
local function bC(m,t)
if t.kind~="lap"then av=0 return end
local vx,vz=(m.vel~=nil and m.vel.x or 0),(m.vel~=nil and m.vel.z or 0)
if vx*vx+vz*vz<=64 and(m.forwardVel or 0)>8 then
local yaw=(m.faceAngle.y or 0)*math.pi/0x8000
vx,vz=math.sin(yaw)*m.forwardVel,math.cos(yaw)*m.forwardVel
end
local moving=vx*vx+vz*vz>64
if not moving then
av=math.max(0,av-2)
return
end
local jP,jQ=racer.road_dir(t,mine.done,m.pos.x,m.pos.z)
local want=atan2s(jQ,jP)or 0
local hb=atan2s(vz,vx)or 0
local diff=math.abs(((hb-want+0x8000)%0x10000)-0x8000)
if diff>K.WRONG_OFF then
av=av+1
else
av=math.max(0,av-2)
end
end
racer.check_wrong_way=bC
function racer.wrong_way()return av>=K.WRONG_AFTER end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
ai=ai+1
local t=O()
if t==nil then return end
racer.walk_step(t)
racer.drift_fx_frame()
racer.finish_banner_frame()
racer.ko_frame()
if not aa()or a3 then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
racer.log_gates(frame)
racer.bill_camera(m,J.bill>0)
dv()
if racer.overrev and aE(m)and K.ride().RIDE_HIT~=nil then
racer.overrev=false
set_mario_action(m,K.ride().RIDE_HIT,K.HIT_SPIN)
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("medal",OF.lang.t("OVER-REVVED"),nil,{tone="bad"})end
racer.overrevs=(racer.overrevs or 0)+1
end
dY()
racer.spin_frame(m)
if J.bill<=0 then dL(m,t)end
if J.carried>0 then return end
racer.landing_frame(m)
co(m,t)
racer.ko_note(t)
if a3 then return end
racer.final_lap_frame(m)
if J.bill<=0 then
b8(m,t)
racer.slip_frame(m)
aJ(m)
racer.check_orbit_contact(m)
racer.squash_check(m)
end
racer.swerve_frame(m)
racer.pow_frame(m)
bC(m,t)
racer.item_input(m)
if written==nil then N()end
end
function mode.board()
local t=O()
local rows={}
for place,s in ipairs(aU())do
local right
if s.time~=nil then
right=OF.gamemodes.clock(s.time)
elseif t~=nil and t.kind=="lap"then
right=OF.lang.fill("lap @ of @",math.max(1,cD(s.done,#t.gates)),a2(t))
else
local dZ=s.progress*100
local bU=K.pctMemo[s.localIndex]
if bU==nil then
bU={}
K.pctMemo[s.localIndex]=bU
end
if bU[1]~=dZ or(dZ==0 and 1/dZ~=bU[3])then
bU[1],bU[2],bU[3]=dZ,string.format("%.0f%%",dZ),1/dZ
end
right=bU[2]
end
rows[#rows+1]={localIndex=s.localIndex,name=s.name,right=right,place=place}
end
if racer.ko_on()then rows=racer.ko_board(rows)end
return rows
end
local function bM()
local list=aU()
local order={}
for _,s in ipairs(list)do
local g=P(s.localIndex)
if g~=nil then table.insert(order,g)end
end
local h1=racer.ko_on()and racer.ko.st or nil
if h1~=nil then
local kept={}
for _,g in ipairs(order)do if h1.out[g]==nil then kept[#kept+1]=g end end
local eu={}
for g,o in pairs(h1.out)do eu[#eu+1]={g=g,place=o.place}end
table.sort(eu,function(a,b)return a.place<b.place end)
for _,o in ipairs(eu)do kept[#kept+1]=o.g end
order=kept
end
bh=order
return list
end
racer.score_and_name=bM
local function bV()
local list=bM()
local first=list[1]
if first==nil then
OF.gamemodes.finish("Nobody was left racing.")
return
end
if first.time~=nil then
local names={}
for _,s in ipairs(list)do
if s.time==first.time then table.insert(names,s.name)end
end
if#names>1 then
OF.gamemodes.finish("@ won.",{names=names},OF.util.list_of(names))
else
OF.gamemodes.finish("@ won.",first.name,first.name)
end
return
end
if first.progress<=0 then
OF.gamemodes.finish("Nobody got anywhere.")
return
end
local t=O()
if t~=nil and t.kind=="line"then
OF.gamemodes.finish("@ won - closest to the flagpole.",first.name,first.name)
else
OF.gamemodes.finish("@ won - furthest round the track.",first.name,first.name)
end
end
racer.ko={cp=0,r=0,lastAt=0,prevAt=0,tick=0}
racer.koHost=nil
function racer.ko_on()
if racer.guest~=nil then return false end
return OF.gamemodes.option_now("format")=="knockout"
end
function racer.ko_field()
return math.min(OF.kartitems.KO_SEATS,#aO(gGlobalSyncTable[K.GRID_KEY]))
end
function racer.ko_scored_field(n)
if racer.ko_on()then return math.max(n,racer.ko_field())end
return n
end
function racer.ko_now()
return math.floor((OF.gamemodes.since_start()or 0)*30+0.5)
end
function racer.ko_marks_of(t)
if t==nil then return{},0 end
local field=racer.ko_field()
local from,finish
if t.kind=="lap"and t.gates~=nil then
from,finish=1,a2(t)*#t.gates+1
else
local gates=racer.line_gates_of(t)or{}
from,finish=0,#gates+1
end
local c=racer.koMarks
if c==nil or c.t~=t or c.field~=field or c.finish~=finish then
c={t=t,field=field,finish=finish,
marks=OF.kartitems.ko_marks(from,finish,OF.kartitems.ko_checkpoints(field))}
racer.koMarks=c
end
return c.marks,finish
end
function racer.ko_reached(t)
if t.kind=="lap"then return mine.done end
local gates=t.lineGates or{}
if a3 then return#gates+1 end
return K.line.next-1
end
function racer.ko_cut_at(dN,h2)
if dN==nil then return 0 end
local bD=dN.field
for _ in pairs(dN.out)do bD=bD-1 end
if h2<=dN.at+1 then return dN.next end
local fO=OF.kartitems.ko_final(dN.field)
bD=bD-dN.next
for k=dN.at+2,h2-1 do bD=bD-OF.kartitems.ko_cut(bD,fO,dN.count-k+1)end
return OF.kartitems.ko_cut(bD,fO,dN.count-h2+1)
end
function racer.ko_note(t)
if not racer.ko_on()or t==nil then return end
local cW=racer.ko
local r=racer.ko_reached(t)
if r<cW.r then cW.r=r end
if r>cW.r then
local now=racer.ko_now()
cW.prevAt=r==cW.r+1 and cW.lastAt or now
cW.lastAt,cW.r=now,r
end
local marks=racer.ko_marks_of(t)
local fq=cW.cp
while marks[fq+1]~=nil and r>=marks[fq+1]do fq=fq+1 end
if fq>cW.cp then
cW.cp=fq
mine.ko=OF.kartitems.ko_crossing(fq,cW.lastAt,cW.prevAt)
N()
end
end
function racer.ko_host(t)
local field=racer.ko_field()
if t==nil or field<2 then return false end
local KI=OF.kartitems
local H=racer.koHost
if H==nil then
H={at=0,out={},closeAt=nil,tick=0}
local fs=KI.ko_decode(gGlobalSyncTable[K.KO_KEY])
if fs~=nil then H.at,H.out=fs.at,fs.out end
racer.koHost=H
end
H.tick=H.tick+1
local marks=racer.ko_marks_of(t)
local count,fP=#marks,KI.ko_final(field)
local bE={}
for _,s in ipairs(aU())do
local g=P(s.localIndex)
if g~=nil and H.out[g]==nil then
local text=s.localIndex==0 and mine.ko or ag(s.localIndex).ko
bE[#bE+1]={g=g,li=s.localIndex,cross=KI.ko_read_crossing(text),
home=OF.gamemodes.role(s.localIndex)==K.ROLE_HOME,time=s.time,progress=s.progress}
end
end
if H.at<count then
local cut=KI.ko_cut(#bE,fP,count-H.at)
if cut<=0 then
H.at,H.closeAt=count,nil
else
local keep,out=KI.ko_judge(bE,H.at+1,cut)
if keep==nil then
H.closeAt=nil
else
H.closeAt=H.closeAt or H.tick
if H.tick-H.closeAt>=KI.KO_SETTLE then
for i,r in ipairs(out)do
H.out[r.g]={cp=H.at+1,place=#keep+i}
end
H.at,H.closeAt,bE=H.at+1,nil,keep
end
end
end
end
local f_=H.at<count and KI.ko_cut(#bE,fP,count-H.at)or 0
local text=KI.ko_encode({at=H.at,count=count,field=field,next=f_,out=H.out})
if text~=gGlobalSyncTable[K.KO_KEY]then OF.util.publish("ofM_RcKo",text)end
return#bE==1 and bE[1].home~=true
end
function racer.ko_still_in(list)
local i4=racer.ko.st
local n=0
for _,entry in ipairs(list)do
local g=P(entry.localIndex)
if i4==nil or g==nil or i4.out[g]==nil then n=n+1 end
end
return n
end
function racer.ko_is_out(ev)
local i5=racer.ko.st
local g=P(ev)
return i5~=nil and g~=nil and i5.out[g]~=nil
end
function racer.ko_watch()
local SP=OF.spectate
if not OF.util.asks(SP,"start")then return false end
for _,gH in ipairs(ae())do
local i6=gNetworkPlayers[gH]
if gH~=0 and i6~=nil and i6.connected and not racer.ko_is_out(gH)
and OF.gamemodes.role(gH)==K.ROLE_RACE then
local g=P(gH)
if g~=nil and SP.start(g)==true then
racer.ko.watching=true
return true
end
end
end
return false
end
function racer.ko_go_out(i7,me)
local i8=racer.ko
i8.gone=true
local o=i7.out[me]
i8.cause=OF.lang.fill("@ - out at checkpoint @",racer.ordinal(o.place),o.cp)
OF.util.publish_row(0,"ofScore",math.max(1,i7.field-o.place+1))
OF.gamemodes.set_role(0,"out")
local m=gMarioStates[0]
if m~=nil and aE(m)then
mario_set_forward_vel(m,0)
set_mario_action(m,ACT_IDLE,0)
end
racer.forget_items()
mine.item,mine.count,mine.item2,mine.count2="",0,"",0
N()
racer.ko_watch()
end
function racer.ko_names(h3,jR,me)
local names={}
for g=0,OF.kartitems.KO_SEATS-1 do
if jR.out[g]~=nil and h3.out[g]==nil and g~=me then
local i9=aS(g)
local ja=i9~=nil and gNetworkPlayers[i9]or nil
if ja~=nil then names[#names+1]=OF.util.display_name(ja.name,14)end
end
end
return names
end
function racer.ko_frame()
if not racer.ko_on()then return end
local ko=racer.ko
ko.tick=ko.tick+1
local text=gGlobalSyncTable[K.KO_KEY]
local me=P(0)
if text~=ko.seen then
local dA=OF.kartitems.ko_decode(text)
if dA~=nil then
local dB=ko.st
ko.seen,ko.st=text,dA
if dB~=nil and OF.util.asks(OF.hud,"feed_push")then
for g=0,OF.kartitems.KO_SEATS-1 do
local h4=dA.out[g]~=nil and dB.out[g]==nil and aS(g)or nil
local jb=h4~=nil and gNetworkPlayers[h4]or nil
if jb~=nil then
OF.hud.feed_push({left=OF.lang.fill("@ knocked out",OF.util.name_safe(jb.name)),
icon="flag",mine=h4==0})
end
end
end
if dB~=nil and dA.at>dB.at and me~=nil and dA.out[me]==nil
and OF.util.asks(OF.hud,"banner")then
local names=racer.ko_names(dB,dA,me)
local h5=#names>0 and OF.lang.fill("Out: @",OF.util.list_of(names))or OF.lang.t("Nobody out")
OF.hud.banner("eliminated",OF.lang.fill("CHECKPOINT @",dA.at),h5)
if dA.at>=dA.count then
local left=dA.field
for _ in pairs(dA.out)do left=left-1 end
OF.hud.banner("eliminated",OF.lang.t("FINAL"),OF.lang.fill("@ left, first home wins",left))
end
end
end
end
local h6=ko.st
if h6~=nil and me~=nil and h6.out[me]~=nil and not ko.gone then
racer.ko_go_out(h6,me)
end
if not ko.lateWatch and(ko.lateTries or 0)<3 and ko.tick%60==1
and OF.gamemodes.role(0)==OF.gamemodes.WAITING then
ko.lateTries=(ko.lateTries or 0)+1
ko.lateWatch=racer.ko_watch()
end
if ko.watching and ko.tick%15==0 then
local jc=OF.spectate
local on=jc~=nil and jc.target or nil
local hc=on~=nil and OF.util.local_from_global(on)or nil
local jd=hc~=nil and gNetworkPlayers[hc]or nil
if jd==nil or not jd.connected or racer.ko_is_out(hc)or OF.gamemodes.role(hc)~=K.ROLE_RACE then
if not racer.ko_watch()then ko.watching=false end
end
end
end
function racer.ko_forget()
local je=racer.ko
if je~=nil and je.watching and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
racer.ko={cp=0,r=0,lastAt=0,prevAt=0,tick=0}
racer.koHost,racer.koMarks=nil,nil
mine.ko=nil
end
function racer.ko_board(rows)
local eX=racer.ko.st
if eX==nil then return rows,nil end
local kept={}
for _,row in ipairs(rows)do
if not racer.ko_is_out(row.localIndex)then
row.place=#kept+1
kept[#kept+1]=row
end
end
local ew={}
for g,o in pairs(eX.out)do
local h7=aS(g)
local h8=h7~=nil and gNetworkPlayers[h7]or nil
if h8~=nil and h8.connected then
ew[#ew+1]={localIndex=h7,name=h8.name,place=o.place,out=true,
right=OF.lang.fill("out at @",o.cp)}
end
end
table.sort(ew,function(a,b)return a.place<b.place end)
for _,row in ipairs(ew)do kept[#kept+1]=row end
local eY=nil
if eX.at<eX.count and eX.next>0 then
local df=eX.field
for _ in pairs(eX.out)do df=df-1 end
local h9=df-eX.next
local r,g,b=OF.util.round_tone("bad")
eY=function(place)
if place>h9 and place<=df then return r,g,b end
return nil
end
end
return kept,eY
end
function racer.ko_icons(items,t)
local dC=racer.ko.st
if dC==nil or dC.count<=0 or t==nil then return end
local gI=racer.ko
local marks=racer.ko_marks_of(t)
if dC.at>=dC.count then
items[#items+1]={icon="tag",tone="target",text=OF.lang.t("Final")}
return
end
local place=ao(0)
local ex=dC.field
for _ in pairs(dC.out)do ex=ex-1 end
local dD=gI.cp<=dC.at and place>ex-dC.next
local eZ=marks[gI.cp+1]
local near=eZ~=nil and gI.r>=eZ-1
items[#items+1]={icon="tag",tone=dD and"bad"or"warn",countTone=dD and"bad"or nil,
blink=dD and near,text=OF.lang.fill("CP @/@",math.min(dC.count,gI.cp+1),dC.count)}
if near then
local cut=racer.ko_cut_at(dC,gI.cp+1)
if cut>0 then
items[#items+1]={icon="pip",tone="bad",countTone="bad",
text=OF.lang.fill("@ out",cut)}
end
end
end
function mode.host_update()
if aP~=nil then
local why=aP
aP=nil
OF.gamemodes.abandon(why)
return
end
aI=aI+1
if aI>=10 then
aI=0
local d_={}
for _,s in ipairs(aU())do
local g=P(s.localIndex)
if g~=nil then table.insert(d_,g)end
end
local text=ba(d_)
if text~=gGlobalSyncTable[K.ORDER_KEY]then OF.util.publish("ofM_RcOrder",text)end
end
if not ah and not aM then
local want=racer.backstop_for(O())
if want~=nil then
ah=true
OF.gamemodes.set_round_clock(want)
end
end
local gJ=#OF.gamemodes.with_role(K.ROLE_HOME)
local out=#b1()
if racer.ko_on()then
if racer.ko_host(O())then
bV()
return
end
out=racer.ko_still_in(b1())
end
if not ax and gJ>0 then
ax=true
local want=math.floor((OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed)or 0)+K.FINISH_SECONDS
local fQ=gGlobalSyncTable.ofGmLimit or 0
if fQ<=0 or want<fQ then OF.gamemodes.set_round_clock(want)end
end
if c1(gJ,out)then bV()end
end
function mode.on_timeout()
if OF.gamemodes.room_by_lead()and OF.gamemodes.hand_to_room("timeout",{})then return end
bV()
end
mode.leadPin={
hand=true,
backup=600,
keys=function()return{K.ORDER_KEY,"ofGmLimit",K.KO_KEY}end,
give=function()return{asked=aM and 1 or nil}end,
given=function(c)
aM=c.asked~=nil
ah,ax,aI=false,false,0
racer.koHost=nil
end,
save=function()
return{tick=aI,asked=aM,fromTrack=ah,timer=ax}
end,
load=function(hd)
aI=tonumber(hd.tick)or 0
aM,ah,ax=hd.asked==true,hd.fromTrack==true,hd.timer==true
racer.koHost=nil
end,
adopt=function()
ah,ax=true,#OF.gamemodes.with_role(K.ROLE_HOME)>0
end,
handed=function(tag)
if tag=="timeout"then bV()end
end,
}
function mode.host_keep()
if not OF.gamemodes.room_by_lead()then return end
local order=aO(gGlobalSyncTable[K.ORDER_KEY])
if#order>0 then bh=order end
end
local function c3()
local ey=0
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_HOME))do
if entry.localIndex~=0 then ey=ey+1 end
end
if aW.home~=nil and ey>aW.home then OF.gamemodes.cue("chime")end
aW.home=ey
end
function mode.scenery()
if OF.gamemodes.sceneryGone then
cl()
a6()
aW.home=nil
return
end
dK()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
if OF.gamemodes.role(0)==K.ROLE_RACE then racer.warm_countdown()end
local t=racer.showing()and O()or nil
if t~=nil then
br(t,az()>=9,true)
b3(t,true)
racer.show_panels(t,gMarioStates[0])
else
a6()
end
aW.home=nil
return
end
c3()
frame=frame+1
local t=O()
if t~=nil then
br(t,az()>=9)
b3(t)
racer.drops_frame()
racer.show_panels(t,gMarioStates[0])
bs()
end
end
local function dE()
local list=aU()
local now=nil
for place,s in ipairs(list)do
if s.localIndex==0 then now=place end
end
if now==nil then return nil,#list end
if now~=b0 then
b0=now
bJ=0
else
bJ=bJ+1
end
if bi==nil or bJ>=3 then bi=now end
return bi,#list
end
racer.damped_place=dE
local function f0(n)
local last=n%10
local ft=math.floor(n/10)%10==1
if not ft and last==1 then return n.."st"end
if not ft and last==2 then return n.."nd"end
if not ft and last==3 then return n.."rd"end
return n.."th"
end
racer.ordinal=f0
local bF=0.8
K.SLOT_SIDE=0.15
racer.slotTick=-1
K.ITEM_ART={
mushroom={rom={"mushroom_1up_seg3_texture_03029628"},made="red",shape=1},
triple={rom={"mushroom_1up_seg3_texture_03029628"},copies=3,made="red",shape=1},
golden={rom={"mushroom_1up_seg3_texture_03029628"},made="gold",tint={255,212,70},shape=1},
star={hud="star"},
coinbag={hud="coin"},
bobomb={reels="bomb"},
fakebox={rom={"exclamation_box_seg8_texture_08012E28"},turn=true,grow=0.86},
shield={rom={"bubble_seg4_texture_0401CD60"},layers=3,tint={170,225,255},grow=1.15},
feather={rom={"mario_cap_seg3_texture_0301E750"},grow=0.9},
fire={rom={"flame_seg3_texture_03017320"},made="flame",sharp=true},
lightning={rom={"of_itm_lightning"}},
}
function racer.made_texture(look)
return OF.util.asks(OF.kartitems,"texture")and OF.kartitems.texture(look)or nil
end
function racer.item_picture(key)
if key==nil or key==""or OF.hud==nil or OF.hud.art==nil then return nil end
local a0=K.ITEM_ART[key]
if a0~=nil then
if a0.reels~=nil then
local RL=OF.reels
if RL~=nil and RL.draw_sym~=nil and RL.sym_tex~=nil and RL.SPRITES~=nil and RL.SPRITES[a0.reels]~=nil
and RL.sym_tex(RL.SPRITES[a0.reels][1][1])~=nil then
return{true},a0
end
else
local got={}
if a0.hud~=nil and OF.hud.icon_texture~=nil then got[1]=OF.hud.icon_texture(a0.hud)end
for i,name in ipairs(a0.rom or{})do got[i]=OF.hud.art(name)end
local made=a0.made~=nil and got[1]~=nil and racer.made_texture(a0.made)or nil
if made~=nil then
K.MADE_ART=K.MADE_ART or{}
K.MADE_ART[key]=K.MADE_ART[key]or{rom=a0.rom,copies=a0.copies,grow=a0.grow,turn=a0.turn,
sharp=a0.sharp,shape=a0.shape}
return{made},K.MADE_ART[key]
end
local whole=#got>0
for i=1,#(a0.rom or{a0.hud})do if got[i]==nil then whole=false end end
if whole then return got,a0 end
end
end
return nil
end
function racer.draw_picture(info,x,y,w,h,turn,sharp)
if turn then djui_hud_set_rotation(0x8000,0.5,0.5)end
if sharp then OF.util.optional("djui_hud_set_filter",nil,FILTER_NEAREST or 0)end
OF.hud.texture(info,x,y,w/(info.width or 64),h/(info.height or 64))
if sharp then OF.util.optional("djui_hud_set_filter",nil,FILTER_LINEAR or 1)end
if turn then djui_hud_set_rotation(0,0,0)end
end
K.ITEM_MODEL={goomba="goomba",koopa="shell",three="shell",bullet="bulletbill",
spiny="spiny",boo="boo",red="shell",red3="shell",pow="fbpow",horn="cannon"}
racer.ITEM_MODEL=K.ITEM_MODEL
K.ITEM_TURN={goomba=0x1800,koopa=0x1000,three=0x1000,bullet=0x2C00,spiny=0x1800,boo=0x1800,
red=0x1000,red3=0x1000,pow=0x1800,horn=0x2C00}
K.ITEM_PAINT={red="redshellhud",red3="redshellhud",spiny="bluespinyhud"}
K.ITEM_PAINT_PLAIN="itemhud"
K.ITEM_TILT=0x0C00
K.ITEM_FRAME={goomba={0.84,-0.06},horn={0.8,-0.06}}
K.ITEM_MODEL_COPIES={three=true,red3=true}
K.ITEM_SPOTS={
{{0.0,0.0,1.0}},
{{0.0,0.2,0.6},{0.4,0.2,0.6}},
{{0.2,0.0,0.6},{0.0,0.4,0.6},{0.4,0.4,0.6}},
}
function K.spots_for(n)return K.ITEM_SPOTS[math.max(1,math.min(3,n or 1))]end
racer.slotScreen={1280,720}
racer.slotAskedAt=-10
K.warmArgs={}
function racer.model_ids(ia,key)
local base="kart:s"..ia..":"..key
if not K.ITEM_MODEL_COPIES[key]then return{base}end
return{base..":card",base..":1",base..":2",base..":3"}
end
function racer.slot_box(ib)
local jS,jf=racer.slotScreen[1],racer.slotScreen[2]
local side=math.floor(jf*K.SLOT_SIDE)
local x,y=jS-side-24,math.floor(jf*0.05)
local cQ=math.floor(side*K.SLOT2_SHARE)
local x2,y2=x-cQ-14,y+side-cQ
if ib==2 then return x2,y2,cQ end
if racer.slideAt~=nil and frame-racer.slideAt<K.SLIDE_FRAMES then
local u=K.ease((frame-racer.slideAt)/K.SLIDE_FRAMES)
return x2+(x-x2)*u,y2+(y-y2)*u,math.floor(cQ+(side-cQ)*u)
end
return x,y,side
end
function racer.box_inner(x,y,side)
local rim=math.max(2,math.floor(side*0.05))
return x+rim,y+rim,side-2*rim
end
function racer.model_spot(a)
local now=(X()or 0)
if now-racer.slotAskedAt>1 then return nil end
local key,count=racer.slot_key(a.slot)
local F=OF.forge
if key==a.key then
local x,y,side=racer.box_inner(racer.slot_box(a.slot))
if a.k==nil then
racer.paint_spot(F,a)
return x,y,side
end
local o=K.spots_for(count)[a.k]
if o==nil then return nil end
racer.paint_spot(F,a)
return x+side*o[1],y+side*o[2],side*o[3]
end
if F~=nil and F.preview_ready~=nil and F.preview_ready(a.id)then return nil end
racer.paint_spot(F,a)
local side=math.floor(racer.slotScreen[2]*K.SLOT_SIDE)
return-4*side,0,side
end
function racer.paint_spot(F,a)
local he=K.ITEM_PAINT[a.key]or K.ITEM_PAINT_PLAIN
if a.card or F==nil or F.preview_object==nil or OF.kartitems==nil then return end
local o=F.preview_object(a.id)
if o~=nil then OF.kartitems.paint(o,he)end
for _,p in ipairs(F.preview_parts~=nil and F.preview_parts(a.id)or{})do
if p.activeFlags~=0 then OF.kartitems.paint(p,K.ITEM_PAINT_PLAIN)end
end
end
K.WARM_SETTLE=10
racer.roomAt={level=-1,area=-1,since=0}
function racer.room_settled()
local gK=gNetworkPlayers[0]
if gK==nil then return false end
local at,now=racer.roomAt,(X()or 0)
if at.level~=gK.currLevelNum or at.area~=gK.currAreaIndex then
at.level,at.area,at.since=gK.currLevelNum,gK.currAreaIndex,now
end
return now-at.since>=K.WARM_SETTLE
end
function racer.warm_models()
local F=OF.forge
if F==nil or type(F.preview_want)~="function"then return 0 end
if not racer.room_settled()then return 0 end
racer.slotAskedAt=(X()or 0)
local n=0
for fu=1,2 do
local x,y,side=racer.box_inner(racer.slot_box(fu))
for key,row in pairs(K.ITEM_MODEL)do
local turn=K.ITEM_TURN[key]or 0x1800
for i,id in ipairs(racer.model_ids(fu,key))do
local a=K.warmArgs[id]
if a==nil then
local e_=K.ITEM_MODEL_COPIES[key]
a={id=id,slot=fu,key=key,k=e_ and i>1 and i-1 or nil,
card=e_ and i==1}
K.warmArgs[id]=a
end
if F.preview_want(id,row,x,y,side,a.k==nil,racer.model_spot,a,turn,a.card)then
n=n+1
local fix=K.ITEM_FRAME[key]
if F.preview_straight~=nil then
F.preview_straight(id,K.ITEM_TILT,fix~=nil and fix[1]or nil,fix~=nil and fix[2]or nil)
end
end
end
end
end
return n
end
function racer.warm_countdown()
if OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN then return 0 end
return racer.warm_models()
end
function racer.item_model(ic,key)
local F=OF.forge
if key==nil or K.ITEM_MODEL[key]==nil or F==nil or type(F.preview_ready)~="function"then return false end
for _,id in ipairs(racer.model_ids(ic,key))do
if not F.preview_ready(id)then return false end
end
return true
end
function racer.draw_card(x,y,w,h)
local F=OF.forge
local mid,edge={150,152,165},{40,40,52}
if F~=nil and type(F.card_colours)=="function"then
local ok,a,b=pcall(F.card_colours,false)
if ok and a~=nil and b~=nil then mid,edge=a,b end
end
local steps=16
for k=0,steps-1 do
local u=k/steps*0.75
local r=math.floor(edge[1]+(mid[1]-edge[1])*u)
local g=math.floor(edge[2]+(mid[2]-edge[2])*u)
local b=math.floor(edge[3]+(mid[3]-edge[3])*u)
local jg,jh=w*0.5*u*0.85,h*0.5*u*0.85
OF.util.rect(x+jg,y+jh,w-2*jg,h-2*jh,r,g,b,255)
end
end
function racer.draw_item_box(x,y,side,key,count,ie)
local gr,gg,gb=OF.util.round_tone("gold")
local c=math.max(2,math.floor(side*0.08))
local rim=math.max(2,math.floor(side*0.05))
local live=key~=nil and racer.item_model(ie or 1,key)
if not live then racer.draw_card(x+rim,y+rim,side-2*rim,side-2*rim)end
OF.util.rect(x+c,y,side-2*c,rim,gr,gg,gb,235)
OF.util.rect(x+c,y+side-rim,side-2*c,rim,gr,gg,gb,235)
OF.util.rect(x,y+c,rim,side-2*c,gr,gg,gb,235)
OF.util.rect(x+side-rim,y+c,rim,side-2*c,gr,gg,gb,235)
OF.util.rect(x+rim,y+rim,c,c,gr,gg,gb,235)
OF.util.rect(x+side-rim-c,y+rim,c,c,gr,gg,gb,235)
OF.util.rect(x+rim,y+side-rim-c,c,c,gr,gg,gb,235)
OF.util.rect(x+side-rim-c,y+side-rim-c,c,c,gr,gg,gb,235)
if key==nil then return false end
local cX,aF=nil,nil
if not live and K.ITEM_MODEL[key]==nil then cX,aF=racer.item_picture(key)end
local pad=math.floor(side*0.15)
local cR=side-2*pad
if cX~=nil then
djui_hud_set_color(255,255,255,255)
local fv=aF~=nil and aF.grow or 1
local spots=(aF~=nil and aF.copies~=nil)and K.spots_for(math.min(aF.copies,count or 1))or K.spots_for(1)
for _,o in ipairs(spots)do
local cell=cR*o[3]*fv
local ig=x+pad+cR*o[1]+cR*o[3]*(1-fv)*0.5
local ih=y+pad+cR*o[2]+cR*o[3]*(1-fv)*0.5
if aF~=nil and aF.reels~=nil then
OF.reels.draw_sym(OF.reels.H,aF.reels,ig,ih,cell,0,1,255)
djui_hud_set_color(255,255,255,255)
else
local w=cell/#cX
for _=1,(aF~=nil and aF.layers or 1)do
if aF~=nil and aF.tint~=nil then djui_hud_set_color(aF.tint[1],aF.tint[2],aF.tint[3],255)end
for i,info in ipairs(cX)do
local ji,py,pw,ph=ig+(i-1)*w,ih,w,cell
if#cX==1 and OF.kartitems~=nil then
ji,py,pw,ph=OF.kartitems.fit(OF.kartitems.visible_box(info),ig,ih,cell,aF~=nil and aF.turn,
aF~=nil and aF.shape or(info.width or 1)/math.max(1,info.height or 1))
end
racer.draw_picture(info,ji,py,pw,ph,aF~=nil and aF.turn,aF~=nil and aF.sharp)
end
end
djui_hud_set_color(255,255,255,255)
end
end
end
return live or cX~=nil
end
function racer.slot_key(ez)
local left=K.spin[ez]or 0
if left>0 then
local step=math.floor(left/3)+(ez==2 and 5 or 0)
local key=K.SPIN_SHOWS[(step%#K.SPIN_SHOWS)+1]
return key,math.min(3,(K.ITEMS[key]or{}).count or 1),true,step
end
local key=ez==1 and mine.item or mine.item2
local count=ez==1 and mine.count or mine.count2
if key~=nil and key~=""and K.ITEMS[key]~=nil then return key,count,false end
return nil,1,false
end
function racer.slot_shows(gL)
local key,count,dF,step=racer.slot_key(gL)
if dF and gL==1 and step~=racer.slotTick then
racer.slotTick=step
OF.gamemodes.round_sound(SOUND_MENU_CHANGE_SELECT)
end
return key,count,dF
end
K.SLOT2_SHARE,K.SLIDE_FRAMES=0.6,8
K.SPIN_SHOWS={"mushroom","koopa","star","goomba","lightning","triple","boo","bobomb","golden",
"fire","three","fakebox","spiny","coinbag","feather","bullet","shield"}
function racer.draw_item_slot(sw,ii)
racer.slotScreen[1],racer.slotScreen[2]=sw,ii
racer.warm_models()
local side=math.floor(ii*K.SLOT_SIDE)
local x,y=sw-side-24,math.floor(ii*0.05)
local jj,jk,fR=racer.slot_box(2)
local key,count,dG=racer.slot_shows(1)
local gM,gN,e0=racer.slot_shows(2)
local jT,by,jU=racer.slot_box(1)
local hf=racer.draw_item_box(jT,by,jU,key,count,1)
racer.draw_item_box(jj,jk,fR,gM,gN,2)
if OF.hud.glyph~=nil then
if key~=nil and not dG then OF.hud.glyph("B",x-6,y+side-14,20,255)end
if key~=nil and gM~=nil and not dG and not e0 then
OF.hud.glyph("L",jj-6,jk+fR-14,18,255)
end
end
if key==nil then return false end
local jV,jW,jX=OF.util.round_tone("gold")
local name=K.ITEMS[key].name
local w=OF.util.round_title_size(name,bF)
OF.util.round_title(name,sw-w-24,y+side+4,bF,jV,jW,jX,255)
return hf
end
K.SPEED_LINES=16
K.SPEED_LINE_RUN=14
function racer.speed_lines_on()
return J.boost>0 and aa()
end
function racer.draw_speed_lines(now)
if not racer.speed_lines_on()or OF.hud==nil or OF.hud.line==nil then return 0 end
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local hg,hh=w*0.5,h*0.5
local reach=math.sqrt(hg*hg+hh*hh)
local drawn=0
for i=1,K.SPEED_LINES do
local fS=(i*2.399963)%(2*math.pi)
local t=((now+i*7)%K.SPEED_LINE_RUN)/K.SPEED_LINE_RUN
local from=reach*(0.18+0.7*t)
local to=from+reach*(0.10+0.12*t)
local jl,sa=math.cos(fS),math.sin(fS)
OF.hud.line(hg+jl*from,hh+sa*from,hg+jl*to,hh+sa*to,
1.5+2*t,{255,255,255},math.floor(60+150*t))
drawn=drawn+1
end
return drawn
end
K.SLIP_STREAKS=7
racer.slipAt={x=0,y=0,z=0}
racer.slipFrom={x=0,y=0,z=0}
function racer.draw_slipstream(now)
local S=racer.slip
if S.who==nil or S.charge<8 or not aa()or OF.hud==nil or OF.hud.line==nil then return 0 end
local o=gMarioStates[S.who]
if o==nil or o.pos==nil or OF.util.world_screen==nil then return 0 end
racer.slipFrom.x,racer.slipFrom.y,racer.slipFrom.z=o.pos.x,o.pos.y+50,o.pos.z
if not OF.util.world_screen(racer.slipFrom,racer.slipAt)then return 0 end
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local f1,f2=racer.slipAt.x,racer.slipAt.y
if f1<0 or f1>w or f2<0 or f2>h then return 0 end
local share=math.min(1,S.charge/K.SLIP_CHARGE)
local drawn=0
for i=1,K.SLIP_STREAKS do
local side=(i-(K.SLIP_STREAKS+1)*0.5)/K.SLIP_STREAKS
local tx,ty=w*(0.5+side*0.9),h*1.02
local t=((now+i*5)%16)/16
local a,b=0.12+0.6*t,0.22+0.6*t
OF.hud.line(f1+(tx-f1)*a,f2+(ty-f2)*a,f1+(tx-f1)*b,f2+(ty-f2)*b,
1+2*share,{190,235,255},math.floor((40+140*share)*(1-t*0.6)))
drawn=drawn+1
end
return drawn
end
function mode.hud()
local cp=djui_hud_get_screen_width()
local cb=djui_hud_get_screen_height()
local role=OF.gamemodes.role(0)
racer.draw_speed_lines((X()or 0))
racer.draw_slipstream((X()or 0))
local t=O()
local dg=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if role==K.ROLE_HOME then
dg("home",OF.lang.t("Home"),{prio=50,tone="good",
figure=OF.gamemodes.clock(cj(0)or 0)})
elseif role==K.ROLE_RACE and t~=nil then
if J.carried>0 then
dg("lakitu",OF.lang.t("Lakitu has you"),{prio=60,tone="mute"})
elseif racer.wrong_way()then
dg("wrong",OF.lang.t("Wrong way"),{prio=85,tone="bad",urgent=true})
end
local fT=mode.race_icons(t)
if fT~=nil then dg("race",nil,{prio=20,icons=fT})end
elseif not(role=="out"and racer.ko_on())then
return
end
if role==K.ROLE_RACE then racer.draw_item_slot(cp,cb)end
local rows=mode.board()
if#rows>0 then
if OF.util.asks(OF.gamemodes,"board_cap")then
rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
local e1=nil
if racer.ko_on()then e1=select(2,racer.ko_board({}))end
OF.util.board(cp*0.03,cb*0.24,
OF.lang.t("Race"),rows,{column=130,colour=e1})
end
if t~=nil and t.kind=="line"and t.goal~=nil then
local jY,jZ,j_=OF.util.round_tone("gold")
OF.util.zone_ring(t.goal,K.GOAL_RING,40,4,jY,jZ,j_,200)
end
end
function mode.race_icons(t)
local items={}
if t~=nil and t.kind=="lap"then
local lap=math.max(1,cD(mine.done,#t.gates))
items[1]={icon="flag",tone="ink",
text=tostring(math.min(lap,a2(t))).."/"..tostring(a2(t))}
end
if racer.ko_on()then racer.ko_icons(items,t)end
if cu()then
items[#items+1]={icon="coin",count=coins,tone="target",
countTone=coins>=K.COIN_MOST and"best"or nil}
local fw=racer.coinLost
if fw~=nil and frame-fw.at<K.COIN_LOST_SHOWN then
items[#items+1]={icon="coin",text="-"..tostring(fw.n),tone="bad",countTone="bad",
dim=true,blink=true}
end
end
if#items==0 then return nil end
return items
end
local function e2()
local t=O()
local at=OF.gamemodes.round_place()
if t==nil or at==nil then return nil end
local cz
if t.kind=="line"and K.line.missed and not racer.line_clear(t)then
local g=t.lineGates[K.line.next]
cz={x=g.x,y=g.y,z=g.z,level=at.level,area=at.area,
label="the gate you missed"}
elseif t.kind=="line"then
cz={x=t.goal.x,y=t.goal.y,z=t.goal.z,level=at.level,
area=at.area,label="the flagpole"}
else
return nil
end
if not OF.gamemodes.in_place_room(cz)then return nil end
cz.r,cz.g,cz.b=120,255,140
return cz
end
local fU={["the gate you missed"]="Missed gate",["the flagpole"]="Flagpole",
["the next gate"]="Next gate"}
local bk={id="race",tone={120,255,140},priority=90,
compass="offscreen"}
local fx={bk}
function mode.targets(gO)
local _=gO
local cA=e2()
if cA==nil then return nil end
bk.pos=cA
bk.label=fU[cA.label]or cA.label
bk.id="race:"..tostring(fU[cA.label]or"")..":"
..tostring(math.floor(cA.x))..":"..tostring(math.floor(cA.z))
return fx
end
function mode.controls_lines()
if OF.util.asks(OF.shellcart,"on")and OF.shellcart.on()then
return{
OF.lang.t("Z on each beat of 3, 2, 1 - the push start"),
OF.lang.t("Z - push on, X - brake, stick - steer from the back"),
OF.lang.t("R - hold it steady when the wheels flutter"),
OF.lang.t("X with the stick over - drift; let go for a boost"),
OF.lang.t("B - use your item (stick back: behind you)"),
OF.lang.t("L - swap your two items"),
OF.lang.t("A - hop"),
OF.lang.t("D-pad down - call the Lakitu"),
}
end
return{
OF.lang.t("Z - gas, stick - steer"),
OF.lang.t("X - brake, held from a stop - reverse"),
OF.lang.t("X with the stick over - drift; let go for a boost"),
OF.lang.t("B - use your item (a Bob-omb flies ahead)"),
OF.lang.t("B - drop or throw it behind you (stick held back)"),
OF.lang.t("B held - drag it behind you; it stops one hit"),
OF.lang.t("L - swap your two items"),
OF.lang.t("A - hop"),
OF.lang.t("D-pad down - call the Lakitu"),
}
end
function racer.guest_start(hi)
racer.guest=hi
aN()
racer.forget_items()
aL()
ai,frame=99,0
for k in pairs(bH)do bH[k]=nil end
for k in pairs(bl)do bl[k]=nil end
end
function racer.guest_stop()
if racer.guest==nil then return end
aL()
racer.forget_items()
for i=1,200 do OF.gamemodes.hide_token(a5(i))end
OF.gamemodes.every_seat(function(index)
racer.hide_orbit(index)
racer.place_bubble(index,nil,false)
end)
aN()
OF.util.publish_row(0,K.ROW_KEY,nil)
racer.guest=nil
end
K.guestTrack={boxes={}}
function racer.guest_scenery(boxes,eA)
if racer.guest==nil then return end
if not eA then frame=frame+1 end
K.guestTrack.boxes=boxes or{}
br(K.guestTrack,true,eA)
if not eA then bs()end
end
function racer.guest_frame(m,free)
if racer.guest==nil or m==nil or m.pos==nil then return end
ai=ai+1
dY()
racer.spin_frame(m)
if J.carried>0 then return end
aJ(m)
racer.check_orbit_contact(m)
racer.swerve_frame(m)
racer.pow_frame(m)
if free~=false then racer.item_input(m)end
if written==nil then N()end
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
