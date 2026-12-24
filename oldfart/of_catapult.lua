OF=OF or{}
OF.catapult=OF.catapult or{}
local cat=OF.catapult
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local G=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function fp()return OF.forgeplay end
local function ball()return OF.ball end
local function a_()return OF.notify end
local function bi()return OF.rides end
local function spawner()return OF.spawner end
local function hits()return OF.hits end
local function bw()return OF.arms end
local function al()return OF.camfeel end
local function input()return OF.input end
local function aS()return OF.forgeprops end
local function tank()return OF.tank end
local function hud()return OF.hud end
local function bj()return OF.slots end
local function ag(index)
return not OF.groups.affects(index)
end
local function aE(data)OF.util.send_all(data)end
local function aK(o)return OF.forge~=nil and OF.forge.held==o end
local function bx(word)return OF.lang.t(word)end
local function bL(o)return tonumber(o.oSyncID)or 0 end
cat.K=4
cat.AXLE=100.0
cat.ARM=150.0
cat.BOWL=10.0
cat.COCK=-16.0
cat.STOP=104.0
cat.CRANK_X=104.0
cat.CRANK_Z=-80.0
cat.RELEASE=70
cat.SWING=6
cat.AFTER=3
cat.HOLD=10
cat.BACK=26
cat.GAP=45
cat.YAW=0x3200
cat.PITCH={20,80}
cat.PITCH_REST=45
cat.TURN=0x180
cat.LIFT=1.0
cat.V={45,165}
cat.POWER_STEPS={110,140,165}
cat.SCHEMA={
{id="pw",name="Power",def=3,help="how far a full charge throws",
steps={{1,"Short"},{2,"Normal"},{3,"Far"}}},
}
cat.BOUND=30000
cat.HEAVY={metalbox=0.8,koopa=0.9,penguin=0.9}
cat.LIGHT=1.1
cat.CHARGE=50
cat.GRAVITY=4
cat.STEP=100
cat.SPOON_REACH=150
cat.CRANK_REACH=120
cat.SNAP={reach=120,speed=15,ride=12,up=90}
cat.SNAP_AGAIN=60
cat.REFRESH=90
cat.FORGET=240
cat.FLY_FREE=20
cat.FLY_MOST=360
cat.BALL_FLY=150
cat.HURT={player=4,ball=8,light=8,heavy=12}
cat.POWER={player=1,ball=2,light=2,heavy=3}
cat.BLAST={r=380,units=12,power=3}
cat.PREVIEW={marks={0.25,0.5,0.75,1.0},steps=220,dot=3,quant=0.02}
cat.CAM={back=980,up=620,side=460,ahead=1300,look=180,backFull=1500,upFull=900}
cat.SHOW=4000
cat.PACKET_LOAD="catload"
cat.PACKET_FIRE="catfire"
cat.SEAT_SPOON,cat.SEAT_CRANK=1,2
cat.KIND={player=1,ball=2,rider=3,thing=4}
local function now()return get_global_timer~=nil and get_global_timer()or 0 end
local function av(a)return math.floor(a)%65536 end
local function aw(a)
a=av(a)
return a>=0x8000 and a-0x10000 or a
end
local function aT(from,to)
local d=(to-from)%0x10000
if d>=0x8000 then d=d-0x10000 end
return d
end
local function aa(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function aM(cA)return cA*math.pi/0x8000 end
local function aB(np)
local here=gNetworkPlayers[0]
return np~=nil and here~=nil and np.currLevelNum==here.currLevelNum
and np.currAreaIndex==here.currAreaIndex and np.currActNum==here.currActNum
end
local function ah()
local cB=gNetworkPlayers[0]
return cB~=nil and cB.globalIndex or 0
end
local function play(sound,m)
m=m or gMarioStates[0]
if sound==nil or sound==0 or m==nil or m.marioObj==nil then return end
G.optional("play_sound",nil,sound,m.marioObj.header.gfx.cameraToObject)
end
local function a7(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oFlags=G.asks(G,"add_flag")and G.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
or o.oFlags
o.oDrawingDistance=20000
end
local function a8(o)
if o==nil then return end
local F=fp()
local base=F~=nil and F.model("of_fp_cat_base_geo")or nil
if base~=nil and o.header~=nil and o.header.gfx~=nil and F.xo(o).wore~=base then
if G.asks(bj(),"set_model")then bj().set_model(o,base)end
F.xo(o).wore=base
end
local bz=o.header~=nil and o.header.gfx or nil
if bz~=nil and bz.scale~=nil and math.abs((bz.scale.x or 1)-1)<0.0001 then
G.optional("obj_scale",nil,o,1/cat.K)
end
end
cat.BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,a7,a8,"of fp catapult")
cat.ACT_SEAT=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0))
cat.ACT_FLY=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_INVULNERABLE or 0x20000))
local O=1<<17
function cat.pack(id,b8,bM,power,bA)
local p=aa(math.floor(bM-cat.PITCH[1]+0.5),0,63)
local c=aa(math.floor((power or 0)*63+0.5),0,63)
return(math.floor(id)%O)+(b8==cat.SEAT_CRANK and O or 0)+p*O*2
+c*O*128+(bA and O*8192 or 0)
end
function cat.unpack(arg)
arg=math.floor(tonumber(arg)or 0)
local id=arg%O
local b9=(arg//O)%2==1 and cat.SEAT_CRANK or cat.SEAT_SPOON
local p=(arg//(O*2))%64
local c=(arg//(O*128))%64
local bB=(arg//(O*8192))%2==1
return id,b9,p+cat.PITCH[1],c/63,bB
end
local bC={}
function cat.list()
local F=fp()
if F==nil or cat.BHV==nil then return bC end
local out=nil
for _,o in ipairs(F.each_of(cat.BHV))do
local bD=o.header~=nil and o.header.gfx or nil
local sc=bD~=nil and bD.scale~=nil and tonumber(bD.scale.x)or(1/cat.K)
local size=aa(sc*cat.K,0.2,4)
if math.abs(sc-1)<0.0001 then size=1 end
out=out or{}
out[#out+1]={o=o,id=bL(o)%O,x=o.oPosX,y=o.oPosY,z=o.oPosZ,
yaw=o.oFaceAngleYaw or 0,size=size}
end
return out or bC
end
function cat.by_id(id)
for _,c in ipairs(cat.list())do
if c.id==id then return c end
end
return nil
end
cat.state={}
local function J(c)
local bN=cat.state[c.id]
if bN==nil then
bN={yaw=c.yaw,pitch=cat.PITCH_REST,power=0,firedAt=-999,load=nil,shot=nil}
cat.state[c.id]=bN
end
return bN
end
cat.st_of=J
function cat.world(c,yaw,lx,ly,lz)
local s=c.size or 1
local cC,cD=math.sin(aM(yaw)),math.cos(aM(yaw))
lx,ly,lz=lx*s,ly*s,lz*s
return c.x+lx*cD+lz*cC,c.y+ly,c.z-lx*cC+lz*cD
end
function cat.spoon(c,yaw,cE)
local a=math.rad(cE)
local c3=cat.AXLE+cat.ARM*math.sin(a)+cat.BOWL*math.cos(a)
local c4=-cat.ARM*math.cos(a)+cat.BOWL*math.sin(a)
return cat.world(c,yaw,0,c3,c4)
end
function cat.crank_spot(c,yaw)
return cat.world(c,yaw,cat.CRANK_X,0,cat.CRANK_Z)
end
function cat.arm_at(t)
if t==nil or t<0 or t>=cat.SWING+cat.AFTER+cat.HOLD+cat.BACK then return cat.COCK end
if t<=cat.SWING then
local u=t/cat.SWING
return cat.COCK+(cat.RELEASE-cat.COCK)*u*u
end
t=t-cat.SWING
if t<=cat.AFTER then return cat.RELEASE+(cat.STOP-cat.RELEASE)*(t/cat.AFTER)end
t=t-cat.AFTER
if t<=cat.HOLD then return cat.STOP end
local u=(t-cat.HOLD)/cat.BACK
u=u*u*(3-2*u)
return cat.STOP+(cat.COCK-cat.STOP)*u
end
function cat.ready_to_throw(c5)
local t=now()-(c5.firedAt or-999)
return t<0 or t>=cat.GAP
end
function cat.seats(id)
local ax,aU,bk=nil,nil,false
local B=ball()
for i=0,(MAX_PLAYERS or 16)-1 do
local m,ca=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and ca~=nil and ca.connected and(i==0 or aB(ca))and(m.actionArg or 0)~=0 then
local a=m.action
if cat.ACT_SEAT~=nil and a==cat.ACT_SEAT then
local cF,cb=cat.unpack(m.actionArg)
if cF==id then
if cb==cat.SEAT_CRANK then aU=aU or i else ax=ax or i end
end
elseif B~=nil and B.RIDE_GROUND~=nil and(a==B.RIDE_GROUND or a==B.RIDE_AIR)then
local cG=cat.unpack(m.actionArg)
if cG==id and ax==nil then ax,bk=i,true end
end
end
end
return ax,aU,bk
end
function cat.aimer(id)
local bO,bP=cat.seats(id)
return bP or bO
end
function cat.loaded(c,cH)
local bl,_,bQ=cat.seats(c.id)
if bl~=nil then return bQ and"rider"or"player",bl end
local L=cH~=nil and cH.load or nil
if L~=nil and now()-(L.heard or 0)<=cat.FORGET then
if L.k==cat.KIND.ball then return"ball",L.ref end
if L.k==cat.KIND.thing then return"thing",L.key end
end
return nil
end
local me=nil
local R=nil
local U=0
local T=nil
function cat.holds_rider(m)
if m==nil then return false end
if m.playerIndex==0 then return me~=nil and me.rider==true end
return(m.actionArg or 0)~=0 and cat.unpack(m.actionArg)~=0
end
function cat.seated(m)
return me~=nil
end
function cat.sit(m,c,aF,bn)
local cI=J(c)
me={id=c.id,seat=aF,rider=bn==true,home=c.yaw,yaw=av(cI.yaw or c.yaw),
pitch=cI.pitch or cat.PITCH_REST,charge=nil,power=0,ease=0,
from={x=m.pos.x,y=m.pos.y,z=m.pos.z}}
if bn then
m.actionArg=cat.pack(c.id,aF,me.pitch,0,false)
else
set_mario_action(m,cat.ACT_SEAT,cat.pack(c.id,aF,me.pitch,0,false))
end
play(aF==cat.SEAT_CRANK and SOUND_GENERAL_OPEN_CHEST or SOUND_ACTION_TERRAIN_HEAVY_LANDING,m)
if G.asks(a_(),"show")then
a_().show(aF==cat.SEAT_CRANK and"Stick aims, hold A to fling - Y steps off"
or"In the spoon - Y climbs out","info",4)
end
return true
end
function cat.leave(m,why)
if me==nil then return false end
local was=me
me=nil
U=cat.SNAP_AGAIN
m=m or gMarioStates[0]
if m==nil then return true end
local c=cat.by_id(was.id)
if was.rider then
m.actionArg=0
local B=ball()
if why=="y"and B~=nil and G.asks(B,"ride_id")and B.riding(m)then
local id=B.ride_id()
B.get_off(m,false,0,0)
if c~=nil and id~=nil then cat.load(c,cat.KIND.ball,id,nil)end
end
return true
end
if cat.ACT_SEAT==nil or m.action~=cat.ACT_SEAT then return true end
m.faceAngle.x,m.faceAngle.z=0,0
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if was.seat==cat.SEAT_SPOON and c~=nil then
local x,y,z=cat.world(c,was.yaw,80,0,-150)
m.pos.x,m.pos.z=x,z
m.pos.y=math.max(m.pos.y,y+20)
m.faceAngle.y=aw(was.yaw-0x4000)
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)
m.vel.y=30
m.forwardVel=8
else
m.faceAngle.y=aw(was.yaw)
m.pos.x=m.pos.x+math.sin(aM(was.yaw-0x4000))*30
m.pos.z=m.pos.z+math.cos(aM(was.yaw-0x4000))*30
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)
end
m.peakHeight=m.pos.y
return true
end
function cat.held_key(m)
local o=m~=nil and m.heldObj or nil
local S=spawner()
if o==nil or S==nil or type(S.LIST)~="table"or S.HOLDABLE==nil or obj_has_behavior_id==nil then
return nil
end
for _,row in ipairs(S.LIST)do
if row.bhv~=nil and S.HOLDABLE[row.key]and obj_has_behavior_id(o,row.bhv)~=0 then
return row.key
end
end
return nil
end
function cat.door(m)
if m==nil or m.pos==nil then return nil end
local best,bs,which=nil,nil,nil
for _,c in ipairs(cat.list())do
local cJ=J(c)
local s=c.size or 1
local c6,cK,c7=cat.spoon(c,cJ.yaw,cat.COCK)
local d=(m.pos.x-c6)^2+(m.pos.z-c7)^2
local r=cat.SPOON_REACH*math.max(1,s)
if d<=r*r and m.pos.y>cK-160*s and m.pos.y<cK+120 and(bs==nil or d<bs)then
best,bs,which=c,d,cat.SEAT_SPOON
end
local kx,ky,kz=cat.crank_spot(c,cJ.yaw)
d=(m.pos.x-kx)^2+(m.pos.z-kz)^2
r=cat.CRANK_REACH*math.max(1,s)
if d<=r*r and math.abs(m.pos.y-ky)<120 and(bs==nil or d<bs)then
best,bs,which=c,d,cat.SEAT_CRANK
end
end
return best,which
end
function cat.may_sit(m,c,which)
if c==nil or ag(0)then return false end
local cL=J(c)
local bR,bS=cat.seats(c.id)
if which==cat.SEAT_CRANK then return bS==nil end
if bR~=nil or cat.loaded(c,cL)~=nil then return false end
return cat.ready_to_throw(cL)
end
function cat.try_door(m)
return G.asks(bi(),"frame")and bi().frame(m)or false
end
function cat.board_door(m)
local F=fp()
if me~=nil or F==nil or cat.ACT_SEAT==nil or m==nil then return nil end
if G.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or F.automatic(m)then return nil end
local l=cat.use_label(m)
if l==nil then return nil end
l.c,l.which=cat.door(m)
if l.c==nil then return nil end
if m.heldObj~=nil and not cat.ready_to_throw(J(l.c))then return nil end
return l
end
function cat.board(m,a)
local c,which=a~=nil and a.c or nil,a~=nil and a.which or nil
if c==nil then return false end
if m.heldObj~=nil then
if which~=cat.SEAT_SPOON then return false end
local key=cat.held_key(m)
local cM=J(c)
if key==nil or cat.loaded(c,cM)~=nil or not cat.ready_to_throw(cM)then return false end
local o=m.heldObj
G.optional("mario_drop_held_object",nil,m)
if G.asks(spawner(),"take_down")then spawner().take_down(o,key)end
cat.load(c,cat.KIND.thing,0,key)
play(SOUND_GENERAL_BOX_LANDING,m)
return true
end
if not cat.may_sit(m,c,which)then return false end
return cat.sit(m,c,which,false)
end
cat.loadSeq=0
function cat.load(c,kind,cN,key)
local cO=J(c)
cat.loadSeq=cat.loadSeq%30000+1
cO.load={k=kind,ref=cN or 0,key=key,g=ah(),heard=now(),mine=true,said=now(),n=cat.loadSeq}
cat.send_load(c.id,cO.load)
return true
end
function cat.send_load(id,L)
local b5=0
if L.key~=nil and spawner()~=nil and type(spawner().LIST)=="table"then
for i,row in ipairs(spawner().LIST)do
if row.key==L.key then b5=i end
end
end
local data={ofp=cat.PACKET_LOAD,c=id,k=L.k,b=L.ref or 0,t=b5,g=L.g or ah(),n=L.n or 0}
if G.asks(spawner(),"mover_stamp_room")then data=spawner().mover_stamp_room(data)end
aE(data)
L.said=now()
end
function cat.hear_load(data)
if type(data)~="table"then return false end
if G.asks(spawner(),"mover_in_my_room")and not spawner().mover_in_my_room(data)then return false end
local c=cat.by_id(data.c)
if c==nil then return false end
local cc=J(c)
local key=nil
if data.k==cat.KIND.thing then
local row=spawner()~=nil and type(spawner().LIST)=="table"and spawner().LIST[data.t]or nil
if row==nil then return false end
key=row.key
elseif data.k~=cat.KIND.ball then
return false
end
local a9=cc.consumed
if a9~=nil and a9.g==data.g and a9.n==data.n then return false end
local L=cc.load
if L~=nil and L.g~=data.g and now()-(L.heard or 0)<=cat.FORGET and(L.g or 0)<data.g then
return false
end
cc.load={k=data.k,ref=data.b,key=key,g=data.g,heard=now(),mine=data.g==ah(),n=data.n}
return true
end
function cat.ball_hold(entry)
if entry==nil or entry.b==nil then return nil end
for _,c in ipairs(cat.list())do
local cd=J(c)
local ab=cd.shot
local r=entry.b.radius or 100
if ab~=nil and ab.k==cat.KIND.ball and ab.ref==entry.id and not ab.released then
local t=now()-ab.at
if t<cat.SWING then
local x,y,z=cat.spoon(c,ab.yaw,cat.arm_at(t))
return x,y+r,z
end
ab.released=true
local x,y,z=cat.spoon(c,ab.yaw,cat.RELEASE)
local b=entry.b
b.x,b.y,b.z=x,y+r,z
if G.asks(ball(),"kick")then ball().kick(b,ab.vx,ab.vy,ab.vz,0,0,nil)end
entry.catFlight={left=cat.BALL_FLY,hit={}}
return nil
end
local L=cd.load
if L~=nil and L.k==cat.KIND.ball and L.ref==entry.id and now()-(L.heard or 0)<=cat.FORGET then
local x,y,z=cat.spoon(c,cd.yaw,cat.COCK)
return x,y+r,z
end
end
return nil
end
function cat.ball_flew(entry,cP,cQ,cR,ev)
local f=entry~=nil and entry.catFlight or nil
if f==nil then return false end
local b=entry.b
if(b.x-cP)^2+(b.y-cQ)^2+(b.z-cR)^2<400*400 then
cat.strike_line(cP,cQ,cR,b.x,b.y,b.z,f,"ball",b.radius or 100)
end
if(ev~=nil and(ev.landed~=nil or ev.out~=nil))or b.grounded or f.left<=0 then
entry.catFlight=nil
cat.ballLanded={x=b.x,y=b.y-(b.radius or 100),z=b.z,at=now()}
end
return true
end
function cat.snaps(m)
local B=ball()
if B==nil or not G.asks(B,"ride_id")or ag(0)then return false end
if U>0 then
U=U-1
return false
end
for _,c in ipairs(cat.list())do
local ce=J(c)
if cat.ready_to_throw(ce)and cat.loaded(c,ce)==nil then
local cS,cT,sz=cat.spoon(c,ce.yaw,cat.COCK)
local aC=cat.SNAP.reach*math.max(1,c.size or 1)
if me==nil and B.riding(m)and not B.ride_flung()then
local d=(m.pos.x-cS)^2+(m.pos.z-sz)^2
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
if d<=aC*aC and math.abs(m.pos.y-cT)<=cat.SNAP.up and speed<=cat.SNAP.ride then
return cat.sit(m,c,cat.SEAT_SPOON,true)
end
end
for _,entry in ipairs(B.list())do
local b=entry.b
if B.owns(entry.o)and B.ridden_by_other(entry.id)==nil and B.ride_id()~=entry.id
and entry.catFlight==nil and not aK(entry.o)then
local d=(b.x-cS)^2+(b.z-sz)^2
local speed=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if d<=aC*aC and math.abs(b.y-(b.radius or 100)-cT)<=cat.SNAP.up
and speed<=cat.SNAP.speed then
cat.load(c,cat.KIND.ball,entry.id,nil)
play(SOUND_GENERAL_BOX_LANDING,m)
return true
end
end
end
end
end
return false
end
function cat.top_speed(c)
local dp=aS()
local o=c~=nil and c.o or nil
if dp==nil or o==nil or o.activeFlags==0 then return cat.V[2]end
local pw=dp.read_with(o,cat.SCHEMA).pw
return cat.POWER_STEPS[pw]or cat.V[2]
end
function cat.throw_speed(c,power,kind,key)
local top=cat.top_speed(c)
local v=(cat.V[1]+(top-cat.V[1])*aa(power,0,1))*math.sqrt(c.size or 1)
if kind=="thing"then v=v*(cat.HEAVY[key or""]or cat.LIGHT)end
return v
end
function cat.launch(c,yaw,bT,power,kind,key)
local x,y,z=cat.spoon(c,yaw,cat.RELEASE)
local v=cat.throw_speed(c,power,kind,key)
local p=math.rad(bT)
local h=math.cos(p)*v
return x,y,z,math.sin(aM(yaw))*h,math.sin(p)*v,math.cos(aM(yaw))*h
end
function cat.fire(c,yaw,bU,power)
local bt=J(c)
if not cat.ready_to_throw(bt)then return false end
local kind,bE=cat.loaded(c,bt)
if kind==nil then return false end
local key=kind=="thing"and bE or nil
local _,_,_,c8,c9,da=cat.launch(c,yaw,bU,power,kind,key)
local target,b=0,0
if kind=="player"or kind=="rider"then
local cU=gNetworkPlayers[bE]
target=cU~=nil and cU.globalIndex or 0
elseif kind=="ball"then
b=bE
end
local data={ofp=cat.PACKET_FIRE,c=c.id,k=cat.KIND[kind],g=ah(),v=target,b=b,
y=av(yaw),vx=math.floor(c8*100),vy=math.floor(c9*100),vz=math.floor(da*100),
tg=bt.load~=nil and bt.load.g or nil,ln=bt.load~=nil and bt.load.n or nil}
if G.asks(spawner(),"mover_stamp_room")then data=spawner().mover_stamp_room(data)end
aE(data)
cat.hear_fire(data,true)
cat.thrown=(cat.thrown or 0)+1
return true
end
function cat.hear_fire(data,mine)
if type(data)~="table"then return false end
if not mine and G.asks(spawner(),"mover_in_my_room")and not spawner().mover_in_my_room(data)then
return false
end
local c=cat.by_id(data.c)
if c==nil then return false end
local a0=J(c)
if not mine then
if not cat.ready_to_throw(a0)then return false end
local from=G.local_from_global(data.g)
local s=from~=nil and gMarioStates[from]or nil
if s==nil or s.pos==nil or(s.pos.x-c.x)^2+(s.pos.z-c.z)^2>(700*(c.size or 1))^2 then
return false
end
end
local ao=nil
for name,k in pairs(cat.KIND)do
if k==data.k then ao=name end
end
if ao==nil then return false end
local load=a0.load
a0.firedAt=now()
a0.yaw=data.y
a0.shot={k=data.k,kind=ao,at=now(),yaw=data.y,ref=data.b,
vx=data.vx/100,vy=data.vy/100,vz=data.vz/100,g=data.g,released=false,
key=load~=nil and load.key or nil,loader=load~=nil and load.g or data.tg}
if data.tg~=nil and data.ln~=nil then a0.consumed={g=data.tg,n=data.ln}end
a0.load=nil
if(data.k==cat.KIND.player or data.k==cat.KIND.rider)and data.v==ah()then
cat.start_flight(c,a0.shot)
end
play(SOUND_GENERAL_CANNON_UP)
return true
end
function cat.start_flight(c,aV)
local m=gMarioStates[0]
if m==nil then return false end
local bo=me~=nil and me.rider==true
R={id=c.id,t=0,vx=aV.vx,vy=aV.vy,vz=aV.vz,yaw=aV.yaw,rider=bo,
released=false,hit={}}
if not bo then
me=nil
if cat.ACT_FLY~=nil then set_mario_action(m,cat.ACT_FLY,c.id)end
end
return true
end
function cat.strike_line(cf,cg,ch,db,by,dc,f,who,bF)
local H=hits()
if H==nil or type(H.ray)~="function"or type(H.land)~="function"then return nil end
local dx,dy,dz=db-cf,by-cg,dc-ch
local a1=math.sqrt(dx*dx+dy*dy+dz*dz)
if a1<1 then return nil end
dx,dy,dz=dx/a1,dy/a1,dz/a1
local pad=bF or 40
local ae=H.ray(cf,cg,ch,dx,dy,dz,a1+pad,{pad=pad,body=45+pad*0.6})
if ae==nil then return nil end
local tag=ae.kind..":"..tostring(ae.seat or(ae.o~=nil and ae.o.oSyncID)or(ae.a~=nil and ae.a.id)or"")
if f.hit[tag]then return nil end
f.hit[tag]=true
local bV=cat.HURT[who]or cat.HURT.light
local power=cat.POWER[who]or 2
H.land(ae,power,bV,cf,cg,ch,(H.SHOOTER~=nil and H.SHOOTER.catapult)or 0,true)
if G.asks(bw(),"fx_impact")then bw().fx_impact(ae.x,ae.y,ae.z)end
cat.hits=(cat.hits or 0)+1
cat.lastHit={kind=ae.kind,who=who,at=now()}
return ae
end
local function a2(m,n)
if n<=1 then return perform_air_step(m,0)end
local wx,wy,wz=m.vel.x,m.vel.y,m.vel.z
local result=0
for _=1,n do
m.vel.x,m.vel.y,m.vel.z=wx/n,wy/n,wz/n
result=perform_air_step(m,0)
if result~=0 then break end
end
local bu=wy>0 and m.vel.y==0
m.vel.x,m.vel.y,m.vel.z=wx,bu and 0 or wy,wz
return result
end
local function ap(m,why)
local f=R
R=nil
if m==nil then return false end
m.peakHeight=m.pos.y
local h=f~=nil and math.sqrt(f.vx*f.vx+f.vz*f.vz)or 0
if why=="wall"then
set_mario_action(m,ACT_BACKWARD_AIR_KB or ACT_FREEFALL,0)
m.forwardVel=-16
elseif why=="landed"and h>40 then
set_mario_action(m,ACT_DIVE_SLIDE or ACT_FREEFALL_LAND,0)
m.forwardVel=math.min(h*0.6,48)
elseif why=="landed"then
set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)
elseif why=="dive"then
set_mario_action(m,ACT_DIVE or ACT_FREEFALL,0)
m.forwardVel=math.min(h,48)
else
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
end
cat.landed={x=m.pos.x,y=m.pos.y,z=m.pos.z,why=why,at=now()}
return 1
end
cat.land=ap
local function a3(m)
local f=R
local c=cat.by_id(f.id)
f.t=f.t+1
if not f.released then
if c~=nil and f.t<cat.SWING then
m.pos.x,m.pos.y,m.pos.z=cat.spoon(c,f.yaw,cat.arm_at(f.t))
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.y=aw(f.yaw)
return 0
end
f.released=true
if c~=nil then m.pos.x,m.pos.y,m.pos.z=cat.spoon(c,f.yaw,cat.RELEASE)end
if type(CHAR_SOUND_YAHOO)=="number"then G.optional("play_character_sound",nil,m,CHAR_SOUND_YAHOO)end
f.t=0
end
if ag(0)then return ap(m,"round")end
if f.t>cat.FLY_FREE and m.controller~=nil
and G.has_flag(m.controller.buttonPressed or 0,B_BUTTON or 0x4000)then
return ap(m,"dive")
end
f.vy=math.max(f.vy-cat.GRAVITY,-150)
m.vel.x,m.vel.y,m.vel.z=f.vx,f.vy,f.vz
local dd,de,df=m.pos.x,m.pos.y,m.pos.z
local ci=math.max(math.abs(f.vx),math.abs(f.vy),math.abs(f.vz))
local result=a2(m,math.ceil(ci/cat.STEP))
if m.vel.y==0 and f.vy>0 then f.vy=0 end
m.faceAngle.y=aw(math.floor(math.atan(f.vx,f.vz)*0x8000/math.pi))
m.peakHeight=m.pos.y
cat.strike_line(dd,de+60,df,m.pos.x+f.vx,m.pos.y+f.vy-cat.GRAVITY+60,m.pos.z+f.vz,f,"player",40)
if f.t%3==0 then m.particleFlags=G.add_flag(m.particleFlags or 0,PARTICLE_DUST or 0)end
if result==AIR_STEP_LANDED then return ap(m,"landed")end
if result==AIR_STEP_HIT_WALL then return ap(m,"wall")end
if f.t>=cat.FLY_MOST then return ap(m,"long")end
if math.abs(m.pos.x+f.vx)>cat.BOUND or math.abs(m.pos.z+f.vz)>cat.BOUND then
f.vx,f.vz=0,0
return ap(m,"wall")
end
return 0
end
local function aN(m)
if m==nil then return 0 end
if m.playerIndex==0 then
if R==nil or R.rider then
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
return 1
end
if a3(m)==1 then return 1 end
end
local aG=m.playerIndex~=0 or(R~=nil and R.released)
G.optional("set_mario_animation",nil,m,aG and(CHAR_ANIM_FLY_FROM_CANNON or CHAR_ANIM_FORWARD_SPINNING)
or(CHAR_ANIM_CROUCHING or CHAR_ANIM_IDLE_HEAD_CENTER))
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local aO=o.header.gfx
local cj,cV,ck=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
if m.playerIndex==0 and R~=nil then cj,cV,ck=R.vx,R.vy,R.vz end
local h=math.sqrt(cj*cj+ck*ck)
aO.pos.x,aO.pos.y,aO.pos.z=m.pos.x,m.pos.y,m.pos.z
aO.angle.x=aG and aw(-math.floor(math.atan(cV,math.max(h,1))*0x8000/math.pi))or 0
aO.angle.y,aO.angle.z=m.faceAngle.y,0
end
return 0
end
cat.act_fly=aN
if cat.ACT_FLY~=nil then at_load("hook_mario_action",cat.ACT_FLY,{every_frame=aN})end
local function aL(m)
local f=R
local c=cat.by_id(f.id)
local B=ball()
f.t=f.t+1
if c~=nil and f.t<cat.SWING then
m.pos.x,m.pos.y,m.pos.z=cat.spoon(c,f.yaw,cat.arm_at(f.t))
m.actionArg=cat.pack(f.id,cat.SEAT_SPOON,cat.PITCH_REST,0,false)
return true
end
me,R=nil,nil
m.actionArg=0
if c~=nil then m.pos.x,m.pos.y,m.pos.z=cat.spoon(c,f.yaw,cat.RELEASE)end
if B~=nil and G.asks(B,"fling")then B.fling(m,f.vx,f.vy,f.vz)end
if type(CHAR_SOUND_YAHOO)=="number"then G.optional("play_character_sound",nil,m,CHAR_SOUND_YAHOO)end
T={left=cat.FLY_MOST,hit={},x=m.pos.x,y=m.pos.y,z=m.pos.z}
U=cat.SNAP_AGAIN
return true
end
function cat.rider_flight_frame(m)
local f=T
if f==nil then return false end
local B=ball()
if B==nil or not B.riding(m)or not B.ride_flung()or f.left<=0 then
T=nil
return false
end
f.left=f.left-1
local r=B.PROP_RADIUS or 100
local dg,dh,di=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
cat.strike_line(f.x,f.y+r,f.z,m.pos.x+dg,m.pos.y+dh+r,m.pos.z+di,f,"player",r)
f.x,f.y,f.z=m.pos.x,m.pos.y,m.pos.z
if m.action==B.RIDE_GROUND then T=nil end
return true
end
local function a4(m,c,cW)
local bp=m.controller
local sx=aa((bp.stickX or 0)/64,-1,1)
local sy=aa((bp.stickY or 0)/64,-1,1)
if math.abs(sx)<0.12 then sx=0 end
if math.abs(sy)<0.12 then sy=0 end
local turn=-sx*cat.TURN
local ba=sy*cat.LIFT*(G.asks(al(),"sign_y")and al().sign_y()or 1)
if G.asks(al(),"look_input")then
local lt,ll,mx,my=al().look_input(bp)
turn=turn-lt*cat.TURN-mx*10
ba=ba+ll*cat.LIFT+my*0.08
end
local cX=aa(aT(me.home,me.yaw)+turn,-cat.YAW,cat.YAW)
me.yaw=av(me.home+cX)
me.pitch=aa(me.pitch+ba,cat.PITCH[1],cat.PITCH[2])
local bW=math.floor(tonumber(G.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local bb=G.has_flag(bp.buttonDown or 0,A_BUTTON or 0x8000)or G.has_flag(bW,L_MOUSE_BUTTON or 1)
local kind=cat.loaded(c,cW)
if bb and kind~=nil and cat.ready_to_throw(cW)then
if me.charge==nil then
me.charge=0
play(SOUND_MENU_CHANGE_SELECT,m)
end
me.charge=me.charge+1
local u=(me.charge/cat.CHARGE)%2
me.power=u<=1 and u or 2-u
elseif me.charge~=nil then
me.charge=nil
if not bb and kind~=nil and me.power>0.01 then
local power=me.power
me.power=0
me.shownPower,me.shownAt=power,now()
cat.fire(c,me.yaw,me.pitch,power)
end
end
return bb
end
function cat.frame(m)
if m==nil or m.playerIndex~=0 or cat.BHV==nil then return false end
if R~=nil and R.rider then return aL(m)end
if R~=nil and(cat.ACT_FLY==nil or m.action~=cat.ACT_FLY)then R=nil end
cat.rider_flight_frame(m)
if R==nil then cat.snaps(m)end
if me==nil then
if R~=nil then return false end
if cat.try_door(m)then return true end
return false
end
local B=ball()
if me.rider then
if B==nil or not B.riding(m)then
me=nil
m.actionArg=0
return false
end
elseif cat.ACT_SEAT==nil or m.action~=cat.ACT_SEAT then
me=nil
return false
end
local c=cat.by_id(me.id)
if c==nil or ag(0)then return cat.leave(m,"gone")end
local aH=J(c)
local mine=gNetworkPlayers[0]
for i=1,(MAX_PLAYERS or 16)-1 do
local o,bX=gMarioStates[i],gNetworkPlayers[i]
if o~=nil and bX~=nil and bX.connected and aB(bX)and mine~=nil
and bX.globalIndex<mine.globalIndex and(o.actionArg or 0)~=0 then
local cY,cl=cat.unpack(o.actionArg)
local cm=(cat.ACT_SEAT~=nil and o.action==cat.ACT_SEAT)
or(B~=nil and(o.action==B.RIDE_GROUND or o.action==B.RIDE_AIR))
if cm and cY==me.id and cl==me.seat then return cat.leave(m,"taken")end
end
end
if me.seat==cat.SEAT_SPOON and not me.rider and aH.load~=nil and now()-(aH.load.heard or 0)<=cat.FORGET then
return cat.leave(m,"taken")
end
local F=fp()
if F~=nil and F.y_now(m)then
F.y_take(m)
return cat.leave(m,"y")
end
local _,bY=cat.seats(c.id)
local a5=me.seat==cat.SEAT_CRANK or bY==nil
if a5 then
local yaw,bZ=me.yaw,me.pitch
a4(m,c,aH)
if me==nil then
aH.yaw,aH.pitch,aH.power=yaw,bZ,0
return true
end
aH.yaw,aH.pitch,aH.power=me.yaw,me.pitch,me.power
else
me.charge,me.power=nil,0
me.yaw=aH.yaw
me.pitch=aH.pitch
end
me.ease=math.min(1,(me.ease or 0)+0.25)
local cn,fy,co
if me.seat==cat.SEAT_CRANK then
cn,fy,co=cat.crank_spot(c,me.yaw)
else
cn,fy,co=cat.spoon(c,me.yaw,cat.COCK)
end
local e=me.ease
m.pos.x=me.from.x+(cn-me.from.x)*e
m.pos.y=me.from.y+(fy-me.from.y)*e
m.pos.z=me.from.z+(co-me.from.z)*e
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=aw(me.yaw)
m.peakHeight=m.pos.y
m.actionArg=cat.pack(me.id,me.seat,me.pitch,me.power,a5 and me.charge~=nil)
if G.asks(input(),"claim_camera")then input().claim_camera(m)end
if G.asks(input(),"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,R_TRIG,Z_TRIG,X_BUTTON})do
if b~=nil then input().take(m,b)end
end
end
if G.asks(input(),"lock_movement")then input().lock_movement(m)end
return true
end
local function aI(m)
if m==nil then return 0 end
local id,bG,_,power,bd=cat.unpack(m.actionArg)
local c=cat.by_id(id)
local b_=c~=nil and J(c)or nil
if m.playerIndex~=0 and c~=nil then
local yaw=m.faceAngle.y or b_.yaw
if bG==cat.SEAT_CRANK then
m.pos.x,m.pos.y,m.pos.z=cat.crank_spot(c,yaw)
else
m.pos.x,m.pos.y,m.pos.z=cat.spoon(c,b_.yaw,cat.COCK)
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
if bG==cat.SEAT_SPOON then
G.optional("set_mario_animation",nil,m,CHAR_ANIM_CROUCHING or CHAR_ANIM_IDLE_HEAD_CENTER)
elseif b_~=nil and now()-(b_.firedAt or-999)<14 then
G.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PUNCH or CHAR_ANIM_PUSHING)
elseif bd and set_character_anim_with_accel~=nil and CHAR_ANIM_PUSHING~=nil then
set_character_anim_with_accel(m,CHAR_ANIM_PUSHING,math.floor((0.4+power)*0x10000))
else
G.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER)
end
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local aP=o.header.gfx
aP.pos.x,aP.pos.y,aP.pos.z=m.pos.x,m.pos.y,m.pos.z
aP.angle.x,aP.angle.y,aP.angle.z=0,m.faceAngle.y,0
end
return 0
end
cat.act_seat=aI
if cat.ACT_SEAT~=nil then at_load("hook_mario_action",cat.ACT_SEAT,{every_frame=aI})end
function cat.refuses_pvp(bf,bH)
for _,m in ipairs({bf,bH})do
if m~=nil and((cat.ACT_FLY~=nil and m.action==cat.ACT_FLY)or(cat.ACT_SEAT~=nil and m.action==cat.ACT_SEAT))then
return true
end
end
return false
end
function cat.geometry_allowed(m)
if m==nil or cat.ACT_SEAT==nil then return nil end
if m.action==cat.ACT_SEAT then return false end
return nil
end
at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,cat.geometry_allowed)
cat.flying={}
local ai={}
for i=1,16 do ai[i]="fpcatT"..i end
local function ay(key)
local S=spawner()
local row=S~=nil and type(S.find)=="function"and S.find(key)or nil
if row==nil then return nil,1 end
local bI=G.asks(S,"native_scale_of")and S.native_scale_of(row.bhv)or 1
return row.model,bI
end
function cat.thing_away(c,ak)
local model,scale=ay(ak.key)
local x,y,z=cat.spoon(c,ak.yaw,cat.RELEASE)
local list=cat.flying
if#list>=16 then table.remove(list,1)end
list[#list+1]={model=model,scale=scale,key=ak.key,x=x,y=y+30,z=z,
vx=ak.vx,vy=ak.vy,vz=ak.vz,t=0,mine=ak.g==ah(),
loader=ak.loader,hit={}}
end
local function aQ(key)return key=="bobomb"or key=="waterbomb"end
local function aW(f)
if aQ(f.key)then
local H=hits()
if f.key=="bobomb"and G.asks(tank(),"bang")then
tank().bang(f.x,f.y,f.z,1)
else
play(SOUND_OBJ_DIVING_IN_WATER or SOUND_GENERAL_BOX_LANDING)
end
if H~=nil and type(H.blast_me)=="function"then H.blast_me(f.x,f.y,f.z,cat.BLAST.r,cat.BLAST.units)end
if f.mine and H~=nil and type(H.blast)=="function"then H.blast(f.x,f.y,f.z,cat.BLAST.r,cat.BLAST.power)end
return true
end
if f.loader==ah()and G.asks(spawner(),"spawn_at")then
local floor=G.optional("find_floor_height",nil,f.x,f.y+200,f.z)
local y=(type(floor)=="number"and floor>-10000)and floor or f.y
spawner().spawn_at(f.key,f.x,y,f.z,math.floor(math.atan(f.vx,f.vz)*0x8000/math.pi))
end
play(SOUND_GENERAL_BOX_LANDING)
return true
end
function cat.things_frame()
local list=cat.flying
if#list==0 then return 0 end
for i=#list,1,-1 do
local f=list[i]
f.t=f.t+1
f.vy=math.max(f.vy-cat.GRAVITY,-150)
local cp,cq,cr=f.x,f.y,f.z
local b0,by,b1=f.x+f.vx,f.y+f.vy,f.z+f.vz
local wall=G.optional("collision_find_surface_on_ray",nil,cp,cq,cr,b0-cp,by-cq,b1-cr)
local bg=false
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
b0,by,b1=wall.hitPos.x,wall.hitPos.y,wall.hitPos.z
bg=true
end
if f.mine then
local who=cat.HEAVY[f.key or""]~=nil and"heavy"or"light"
if cat.strike_line(cp,cq,cr,b0,by,b1,f,who,50)~=nil and aQ(f.key)then bg=true end
end
f.x,f.y,f.z=b0,by,b1
if bg or f.t>cat.FLY_MOST then
aW(f)
table.remove(list,i)
end
end
local F=fp()
if F~=nil then
for i,f in ipairs(list)do
if f.model~=nil and ai[i]~=nil then
F.show(ai[i],f.model,f.x,f.y,f.z,aw(f.t*0x900),
aw(math.floor(math.atan(f.vx,f.vz)*0x8000/math.pi)),0,f.scale)
end
end
end
return#list
end
local ad={}
local function aX(id)
local n=ad[id]
if n==nil then
n={"fpcatF"..id,"fpcatA"..id,"fpcatL"..id}
ad[id]=n
end
return n
end
function cat.update()
local F=fp()
if F==nil or cat.BHV==nil then return 0 end
local a6,bJ=F.model("of_fp_cat_frame_geo"),F.model("of_fp_cat_arm_geo")
local n=0
for _,c in ipairs(cat.list())do
local st=J(c)
st.seen=now()
local aD=cat.aimer(c.id)
if aD~=nil and aD~=0 then
local m=gMarioStates[aD]
local _,_,p,power=cat.unpack(m.actionArg)
st.yaw,st.pitch,st.power=m.faceAngle.y or st.yaw,p,power
elseif aD==nil then
st.power=0
end
local L=st.load
if L~=nil then
if L.mine and now()-(L.said or 0)>=cat.REFRESH then
L.heard=now()
cat.send_load(c.id,L)
elseif now()-(L.heard or 0)>cat.FORGET then
st.load=nil
L=nil
end
end
local P=st.shot
if P~=nil and P.kind=="ball"and not P.released and now()-P.at>cat.SWING then
P.released=true
local e=G.asks(ball(),"entry_by_id")and ball().entry_by_id(P.ref)or nil
if e~=nil then e.catFlight={left=cat.BALL_FLY,hit={}}end
end
if P~=nil and P.kind=="ball"and P.released then
local e=G.asks(ball(),"entry_by_id")and ball().entry_by_id(P.ref)or nil
local f=e~=nil and e.catFlight or nil
if f~=nil then
f.left=f.left-1
if f.left<=0 then e.catFlight=nil end
if e.o~=nil and not ball().owns(e.o)then
e.o.oPosX,e.o.oPosY,e.o.oPosZ=e.b.x,e.b.y,e.b.z
end
end
end
if P~=nil and P.kind=="thing"and not P.released and now()-P.at>=cat.SWING then
P.released=true
cat.thing_away(c,P)
end
local t=now()-(st.firedAt or-999)
local b6=cat.arm_at(t)
if t==cat.SWING+cat.AFTER then
play(SOUND_GENERAL_BIG_POUND or SOUND_OBJ_THWOMP)
if F.puff~=nil and E_MODEL_SMOKE~=nil then
local x,y,z=cat.world(c,st.yaw,0,172,24)
F.puff(E_MODEL_SMOKE,x,y,z,0.8*(c.size or 1),8)
end
end
local names=aX(c.id)
local k=(c.size or 1)/cat.K
if a6~=nil then F.show(names[1],a6,c.x,c.y,c.z,0,st.yaw,0,k)end
if bJ~=nil then
local dj,dl,dm=cat.world(c,st.yaw,0,cat.AXLE,0)
F.show(names[2],bJ,dj,dl,dm,math.floor(b6*0x8000/180),st.yaw,0,k)
end
local key=nil
if L~=nil and L.k==cat.KIND.thing then key=L.key end
if P~=nil and P.kind=="thing"and not P.released then key=P.key end
if key~=nil then
local model,scale=ay(key)
if model~=nil then
local x,y,z=cat.spoon(c,st.yaw,b6)
F.show(names[3],model,x,y+6,z,0,st.yaw,0,scale)
end
end
n=n+1
end
for id,dn in pairs(cat.state)do
if now()-(dn.seen or 0)>300 then cat.state[id]=nil end
end
cat.things_frame()
return n
end
local N={key=nil,runs={}}
function cat.preview(c,yaw,bq,power,kind,key)
local q=cat.PREVIEW.quant
local p=math.max(q,math.floor(power/q+0.5)*q)
local tag=string.format("%.0f %.0f %.0f %.0f %.0f %.0f %s %s %.2f %.0f",c.id,math.floor(yaw/0x40),math.floor(bq*2),
c.x,c.y,c.z,tostring(kind),tostring(key),c.size or 1,cat.top_speed(c))
if N.key~=tag then N.key,N.runs=tag,{}end
local run=N.runs[p]
if run~=nil then return run end
local x,y,z,vx,vy,vz=cat.launch(c,yaw,bq,p,kind,key)
local am,aJ={{x=x,y=y,z=z}},nil
local B=ball()
if kind=="ball"and B~=nil and G.asks(B,"step")then
local b=B.new(x,y+B.PROP_RADIUS,z,B.PROP_RADIUS)
b.vx,b.vy,b.vz=vx,vy,vz
am[1].y=b.y
for k=1,cat.PREVIEW.steps do
local cZ=B.step(b,{material=B.PROP_MATERIAL})
if k%cat.PREVIEW.dot==0 then am[#am+1]={x=b.x,y=b.y,z=b.z}end
if cZ.landed~=nil or b.grounded or cZ.out~=nil then break end
end
am[#am+1]={x=b.x,y=b.y,z=b.z}
aJ={x=b.x,y=b.y-B.PROP_RADIUS,z=b.z}
else
local aY=kind=="rider"
local c2=B~=nil and B.RIDE or nil
local keep=(aY and c2~=nil)and c2.airKeep or 1
local bh=(aY and c2~=nil)and(c2.flungTerminal or 110)or 150
for k=1,cat.PREVIEW.steps do
if aY and k>1 then vx,vz=vx*keep,vz*keep end
vy=math.max(vy-cat.GRAVITY,-bh)
local aR=G.optional("collision_find_surface_on_ray",nil,x,y,z,vx,vy,vz)
if aR~=nil and aR.surface~=nil and aR.hitPos~=nil then
x,y,z=aR.hitPos.x,aR.hitPos.y,aR.hitPos.z
break
end
x,y,z=x+vx,y+vy,z+vz
if k%cat.PREVIEW.dot==0 then am[#am+1]={x=x,y=y,z=z}end
end
am[#am+1]={x=x,y=y,z=z}
aJ={x=x,y=y,z=z}
end
run={pts=am,land=aJ}
N.runs[p]=run
return run
end
function cat.forget_preview()N.key,N.runs=nil,{}end
local aj,az={x=0,y=0,z=0},{x=0,y=0,z=0}
local X={x=0,y=0,z=0}
function cat.draw_aim()
local b7=G
if not b7.asks(b7,"world_line")or not b7.asks(b7,"zone_ring")then return 0 end
local drawn=0
local s=gLakituState
local c_,c0=0,0
if s~=nil and s.pos~=nil then c_,c0=s.pos.x,s.pos.z end
for _,c in ipairs(cat.list())do
local cs=J(c)
local br=cat.aimer(c.id)
local kind,c1=cat.loaded(c,cs)
local key=kind=="thing"and c1 or nil
if br==0 and me~=nil and me.id==c.id then
local aq=me.charge~=nil
local run=cat.preview(c,me.yaw,me.pitch,aq and me.power or 1,kind or"player",key)
for _,mk in ipairs(cat.PREVIEW.marks)do
local r=cat.preview(c,me.yaw,me.pitch,mk,kind or"player",key)
X.x,X.y,X.z=r.land.x,r.land.y+2,r.land.z
b7.zone_ring(X,22*math.sqrt(c.size or 1),16,2,255,255,255,130)
end
local ct,cu,cv=255,222,90
if kind==nil then ct,cu,cv=170,170,170 end
local bK=run.pts
for k=1,#bK-1,2 do
b7.world_line(bK[k],bK[k+1],3,ct,cu,cv,aq and 235 or 140)
end
X.x,X.y,X.z=run.land.x,run.land.y+2,run.land.z
b7.zone_ring(X,60+20*(c.size or 1),24,3,ct,cu,cv,aq and 235 or 160)
drawn=drawn+1
elseif br~=nil and(c.x-c_)^2+(c.z-c0)^2<=cat.SHOW*cat.SHOW then
local x,y,z,cw,cx,cy=cat.launch(c,cs.yaw,cs.pitch,1,kind or"player",key)
local v=math.max(1,math.sqrt(cw*cw+cx*cx+cy*cy))
aj.x,aj.y,aj.z=x,y,z
az.x,az.y,az.z=x+cw/v*420,y+cx/v*420,z+cy/v*420
b7.world_line(aj,az,2,255,222,90,120)
drawn=drawn+1
end
end
return drawn
end
cat.METER={w=180,h=8,x=0.60,y=0.80}
function cat.draw_meter()
local H=hud()
if me==nil or H==nil or not G.asks(H,"labelled_bar")or not G.asks(H,"screen")then return false end
if G.asks(G,"menu_has_screen")and G.menu_has_screen()then return false end
local c=cat.by_id(me.id)
if c==nil then return false end
local _,b2=cat.seats(c.id)
if not(me.seat==cat.SEAT_CRANK or b2==nil)then return false end
local v,aZ=me.power or 0,255
if me.charge==nil and me.shownAt~=nil and now()-me.shownAt<30 then
v=me.shownPower or 0
aZ=math.floor(255*(1-(now()-me.shownAt)/30))
end
local kind=cat.loaded(c,J(c))
local sw,sh=H.screen()
local M=cat.METER
local word=(kind==nil and me.charge==nil and aZ==255)and"Nothing loaded"or"Fling"
H.labelled_bar(math.floor(sw*M.x),math.floor(sh*M.y),M.w,v,"target",bx(word),
{h=M.h,alpha=aZ,figure=string.format("%.0f%%",math.floor(v*100+0.5)),marks=cat.PREVIEW.marks})
return true
end
function cat.use_label(m)
if me~=nil or R~=nil or m==nil then return nil end
local c,which=cat.door(m)
if c==nil then return nil end
local b3=J(c)
if m.heldObj~=nil then
if which~=cat.SEAT_SPOON or cat.held_key(m)==nil or cat.loaded(c,b3)~=nil then return nil end
local x,y,z=cat.spoon(c,b3.yaw,cat.COCK)
return{x=x,y=y,z=z,up=120,word="Load",glyph="use"}
end
if not cat.may_sit(m,c,which)then return nil end
if which==cat.SEAT_CRANK then
local x,y,z=cat.world(c,b3.yaw,68,48,cat.CRANK_Z)
return{x=x,y=y,z=z,up=90,word="Crank",glyph="use"}
end
local x,y,z=cat.spoon(c,b3.yaw,cat.COCK)
return{x=x,y=y,z=z,up=110,word="Get in",glyph="use"}
end
function cat.ride_label(m)
if me==nil or m==nil or m.playerIndex~=0 then return nil end
local c=cat.by_id(me.id)
local out={word="Get out",glyph="use"}
if c==nil then return out end
local _,b4=cat.seats(c.id)
if(me.seat==cat.SEAT_CRANK or b4==nil)and cat.loaded(c,J(c))~=nil then
out.also={word="Hold to fling",glyph="jump"}
end
return out
end
local function aA(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function cat.camera()
if me==nil or R~=nil then return false end
local c=cat.by_id(me.id)
if c==nil then return false end
local s=math.sqrt(c.size or 1)
local C=cat.CAM
local k=aa(me.power or 0,0,1)*(cat.top_speed(c)-cat.V[1])/(cat.V[2]-cat.V[1])
local back,up=C.back+(C.backFull-C.back)*k,C.up+(C.upFull-C.up)*k
local px,py,pz=cat.world(c,me.yaw,-C.side*s/(c.size or 1),up*s/(c.size or 1),-back*s/(c.size or 1))
local p=math.rad(me.pitch or cat.PITCH_REST)
local fx,cz,fz=cat.world(c,me.yaw,0,(C.look+math.sin(p)*300)*s/(c.size or 1),C.ahead*s/(c.size or 1))
local L=gLakituState
if L~=nil then
aA(L.pos,px,py,pz);aA(L.curPos,px,py,pz);aA(L.goalPos,px,py,pz)
aA(L.focus,fx,cz,fz);aA(L.curFocus,fx,cz,fz);aA(L.goalFocus,fx,cz,fz)
L.yaw=aw(math.floor(math.atan(fx-px,fz-pz)*0x8000/math.pi))
end
return true
end
function cat.forget()
for k in pairs(cat.state)do cat.state[k]=nil end
for k in pairs(ad)do ad[k]=nil end
for i=#cat.flying,1,-1 do cat.flying[i]=nil end
me,R,T=nil,nil,nil
cat.forget_preview()
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(cat.PACKET_LOAD,{fields={c="int",k="int",b="int",t="int",g="gi",n="int",
lv="int?",ar="int?",ac="int?"}},cat.hear_load)
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(cat.PACKET_FIRE,{fields={c="int",k="int",g="gi",v="gi",b="int",y="int",
vx="int",vy="int",vz="int",tg="gi?",ln="int?",lv="int?",ar="int?",ac="int?"}},
function(data)return cat.hear_fire(data,false)end)
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.forgeprops,"register")then OF.forgeprops.register("catapult",cat.SCHEMA)end
end,{group="FREE"})
function cat.ready()
return true
end
