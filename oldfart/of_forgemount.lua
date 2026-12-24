OF=OF or{}
OF.forgemount=OF.forgemount or{}
local G=OF.forgemount
local floor,aU,aB,aC,bf=math.floor,math.sqrt,math.sin,math.cos,math.atan
local pi=math.pi
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local R=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function aK()return OF.rides end
local function aa(o)return floor(tonumber(o.oSyncID)or 0)end
local function bs(o,x,y,z,yaw,key)
if o==nil or not OF.util.alive(o)then return end
local F=OF.forge
if F~=nil and type(F.move_thing)=="function"then
F.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=x,y,z,yaw
end
end
local function a_(path,x,y,z,volume)
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"or path==nil then return false end
return MP.play(path,{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
local function wear(m,bT,frame)
local A=OF.anim
if A~=nil and type(A.mode_wear)=="function"then A.mode_wear(m,bT,frame)end
end
local function aM(m)
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
G.TONGUE_PIECE=100.0
G.BUS_L=900.0
G.BUS_W=320.0
G.BUS_H=360.0
G.BUS_FLOOR=70.0
G.BUS_SEAT_H=34.0
G.BUS_WHEEL_R=52.0
G.BUS_WHEEL_Z=300.0
G.BUS_WHEEL_X=142.0
G.BUS_BENCH_Z=-360.0
G.BUS_BENCH_UP=20.0
G.BUS_DOOR_FRONT=380.0
G.BUS_DOOR_MID=-215.0
G.BUS_DOOR_W=90.0
G.YOSHI_SCALE=1.4
G.SEAT_Y=158.71
G.SEAT_Z=-11.2
G.SADDLE_T=6.0
G.YOSHI_BACK={
[0]={0,-0,-0.7,-1.4,-2.5,-3.5,-4.6,-6,-7,-7.7,-8.8,-9.1,-9.5,-9.1,-8.8,-8.1,-7.4,-6.3,-5.3,-4.2,-3.2,-2.1,-1.1,-0.4,-0,0,-0,-0.7,-1.4,-2.5,-3.5,-4.6,-6,-7,-7.7,-8.8,-9.1,-9.5,-9.1,-8.8,-8.1,-7,-6,-4.9,-3.5,-2.5,-1.4,-0.7,-0,0},
[1]={10.2,8.5,4.3,-1.3,-7.2,-13.1,-16.9,-18.7,-17.7,-14.2,-9.7,-4.5,1.1,5.6,8.8,10.1,8.7,5.3,0.4,-5.2,-10.1,-13.6,-15,-13.6,-10.1,-5.2,0.4,5.3,8.8},
[2]={-8.1,-3.4,7.9,22.4,35.6,42.5},
}
G.STIRRUP_FIT={
[0]={x=40.3,y=137.5,z=-12.4},
[1]={x=41.9,y=134.1,z=-12.3},
[2]={x=18.5,y=162.7,z=-7.6},
[3]={x=46.7,y=105.2,z=-11.6},
[4]={x=39.3,y=147.3,z=-11.2},
}
G.BUS_SEATS={{x=100.0,z=355.0,up=0}}
for _,z in ipairs({230.0,120.0,10.0})do
for _,x in ipairs({122.0,62.0,-62.0,-122.0})do
G.BUS_SEATS[#G.BUS_SEATS+1]={x=x,z=z,up=0}
end
end
for _,x in ipairs({95.0,0.0,-95.0})do
G.BUS_SEATS[#G.BUS_SEATS+1]={x=x,z=G.BUS_BENCH_Z,up=G.BUS_BENCH_UP}
end
G.YOSHI_TOP=36
G.YOSHI_JUMP=52
G.YOSHI_GRAV=4.0
G.FLUTTER_FRAMES=40
G.FLUTTER_RISE=16
G.BOLT=320
G.BUS_TOP=80
G.MODELS={
saddle="of_fm_yoshi_saddle_geo",
stirrup="of_fm_yoshi_stirrup_geo",strap="of_fm_yoshi_strap_geo",
bus="of_fm_bus_geo",wheel="of_fm_bus_wheel_geo",door="of_fm_bus_door_geo",hazard="of_fm_bus_hazard_geo",
}
G.COLS={bus="of_fm_bus_col"}
G.SOUNDS={
pop="sound/of_fm_pop.ogg",flutter="sound/of_fm_flutter.ogg",horn="sound/of_fm_horn.ogg",
diesel="sound/of_fm_diesel.ogg",
}
local aN={}
function G.model(key)
if key=="yoshi"then return E_MODEL_YOSHI end
local id=aN[key]
if id~=nil then return id or nil end
local name=G.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
aN[key]=got
return got or nil
end
local aT={}
function G.col(key)
local c=aT[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",G.COLS[key])or false
aT[key]=c
return c or nil
end
G.VANILLA={chirp=false}
function G.sound(key,x,y,z,volume)
if G.VANILLA[key]==false then return false end
return a_(G.SOUNDS[key],x,y,z,volume)
end
G.frame=0
G.stats={boards=0,flutters=0,bolts=0,drives=0,seats=0,horns=0,launches=0,seen={}}
local function aI(a)return((floor(a)+0x8000)%0x10000)-0x8000 end
local function aO(a)return(tonumber(a)or 0)*pi/0x8000 end
local function a0(dx,dz)return floor(bf(dx,dz)*0x8000/pi)end
local function b7(m)return m.action~=nil and R.has_flag(m.action,ACT_FLAG_AIR or 0x800)end
local function aj(fn)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and np~=nil and np.connected and m.marioObj~=nil then
if fn(m,i)then return end
end
end
end
local function bp(m)
local b8=gNetworkPlayers[m.playerIndex or 0]
return b8~=nil and floor(tonumber(b8.overrideModelIndex)or 0)or 0
end
local function X(o)
local cG=aK()
return cG~=nil and cG.tag_of(aa(o))or 0
end
local function P(arg)
local cH=aK()
return cH~=nil and cH.tag_of_arg(arg)or 0
end
local function ae(arg,tag)
local cI=aK()
return cI~=nil and cI.with_tag(arg,tag)or arg
end
local function aD(arg)return floor(tonumber(arg)or 0)%0x4000000 end
local function bits(v,at,n)return floor(v/2^at)%2^n end
local function av()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function ab(o,on)
local aG=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aG==nil then return end
local has=R.has_flag(aG.flags or 0,av())
if on and not has then aG.flags=(aG.flags or 0)+av()end
if not on and has then aG.flags=aG.flags-av()end
end
G.set_hidden=ab
local function b6(o)return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100 end
local function bG(m)
local c=m.controller
if c==nil then return 0,0 end
return(tonumber(c.stickX)or 0)/64,(tonumber(c.stickY)or 0)/64
end
local function aP(m,b)return m.controller~=nil and R.has_flag(m.controller.buttonDown or 0,b)end
local function ay(m,b)return m.controller~=nil and R.has_flag(m.controller.buttonPressed or 0,b)end
local function bg(m)
local co=aK()
if co==nil or not co.y_now(m)then return false end
co.y_take(m)
return true
end
G.BHV={}
local aJ={}
function G.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(aJ)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
local aE,lists={},{}
function G.each(kind)
local at=aE[kind]
if at~=nil and G.frame-at<10 and lists[kind]~=nil then
local keep={}
for _,o in ipairs(lists[kind])do
if o.activeFlags~=0 then keep[#keep+1]=o end
end
lists[kind]=keep
return keep
end
local out={}
local bhv=G.BHV[kind]
if bhv~=nil and type(obj_get_first_with_behavior_id)=="function"then
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
if o.activeFlags~=0 then out[#out+1]=o end
o=obj_get_next_with_same_behavior_id(o)
end
end
lists[kind],aE[kind]=out,G.frame
return out
end
local function aQ()for k in pairs(aE)do aE[k]=nil end end
local function aw(kind,tag)
if tag==0 then return nil end
for _,o in ipairs(G.each(kind))do
if X(o)==tag then return o end
end
return nil
end
G.by_tag=aw
local function a1(o)
o.oFlags=R.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oDrawingDistance=20000
o.oIntangibleTimer=-1
end
G.PART=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,a1,function(o)end,"of fm part")
local function bH(o,model)
if o==nil or model==nil then return end
obj_set_model_extended(o,model)
end
local function part(key,x,y,z)
local model=G.model(key)
if model==nil or G.PART==nil then return nil end
return at_load("spawn_non_sync_object",G.PART,model,x or 0,y or 0,z or 0,nil)
end
G.part=part
local function bh(o)return o~=nil and R.alive(o)and o.activeFlags~=0 end
local function ah(o)
return bh(o)and G.PART~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(o,G.PART)~=0
end
local function ad(o,kind)
local bhv=G.BHV~=nil and G.BHV[kind]or nil
return bh(o)and(bhv==nil or obj_has_behavior_id==nil or obj_has_behavior_id(o,bhv)~=0)
end
G.part_ours=ah
local function bU(o)if ah(o)then obj_mark_for_deletion(o)end end
local function put(o,x,y,z,bI,yaw,bV,sx,cp,cq)
if o==nil then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=floor(bI or 0),floor(yaw or 0),floor(bV or 0)
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
g.scale.x,g.scale.y,g.scale.z=sx or 1,cp or sx or 1,cq or sx or 1
end
G.put=put
local function J(ox,oy,oz,yaw,x,y,z)
local a=aO(yaw)
local s,c=aB(a),aC(a)
return ox+x*c+z*s,oy+y,oz-x*s+z*c
end
G.world_of=J
local T={}
G.recs=T
local function a2(o)
local id=aa(o)
if id==0 then return nil end
local r=T[id]
if r~=nil and r.o~=o then
G.rec_drop(r)
r=nil
end
if r==nil then
r={o=o,id=id,parts={}}
T[id]=r
end
return r
end
local function az(r,name,key)
local p=r.parts[name]
if not ah(p)then
p=part(key,r.o.oPosX,r.o.oPosY,r.o.oPosZ)
r.parts[name]=p
end
return p
end
function G.rec_drop(r)
if r==nil then return end
for _,p in pairs(r.parts or{})do bU(p)end
r.parts={}
end
G.mine=nil
local function ag(x,y,z)
local bW=R.optional("find_floor_height",nil,x,y+150,z)
if type(bW)=="number"and bW>-10000 then return bW end
return nil
end
local function aF(o)
o.oFlags=R.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=1200
end
function G.recs_sweep()
for id,r in pairs(T)do
local o=r.o
if o==nil or not R.alive(o)or o.activeFlags==0 or(tonumber(o.oPosY)or 0)<-15000
or aa(o)~=id or G.kind_of(o)==nil then
G.rec_drop(r)
T[id]=nil
end
end
end
G.ACT_YOSHI=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
G.ACT_BUS=at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_STATIONARY or 0x200))
G.ARG={flutter={0,1},air={1,1}}
function G.arg_pack(t)
local v=0
for k,f in pairs(G.ARG)do
local x=floor(tonumber(t[k])or 0)%(2^f[2])
v=v+x*2^f[1]
end
return v
end
function G.arg_read(arg)
local low=aD(arg)
local t={}
for k,f in pairs(G.ARG)do t[k]=bits(low,f[1],f[2])end
return t
end
local function ax(kind,o)
local bP=kind=="yoshi"and G.ACT_YOSHI or nil
if bP==nil then return nil end
local tag=X(o)
local who=nil
aj(function(m)
if m.action==bP and P(m.actionArg)==tag then
who=m
return true
end
return false
end)
return who
end
G.riding_of=ax
function G.pitched(y,z,bJ)
local p=aO(bJ)
local c,s_=aC(p),aB(p)
return y*c-z*s_,y*s_+z*c
end
function G.yoshi_look(o,r,a9,aV)
if not r.looked then
local model=E_MODEL_YOSHI
if model~=nil then obj_set_model_extended(o,model)end
if gObjectAnimations~=nil and gObjectAnimations.yoshi_seg5_anims_05024100~=nil then
o.oAnimations=gObjectAnimations.yoshi_seg5_anims_05024100
end
r.looked,r.animNow,r.accelNow=true,nil,nil
end
if r.animNow~=a9 or r.accelNow==nil or math.abs(r.accelNow-aV)>0.15 then
R.optional("obj_init_animation_with_accel_and_sound",nil,o,a9,aV)
r.animNow,r.accelNow=a9,aV
end
end
local function aS(o)
local r=a2(o)
if r==nil then return end
local m=ax("yoshi",o)
local t=G.frame+(r.id%41)*3
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local st=nil
local speed,bQ=0,false
if m~=nil then
x,y,z,yaw=m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y
st=G.arg_read(m.actionArg)
speed=math.abs(m.forwardVel or 0)
bQ=st.air==1
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=x,y,z,yaw
r.dx,r.dy,r.dz=nil,nil,nil
else
if r.dx==nil then r.dx,r.dy,r.dz,r.dyaw=x,y,z,yaw end
local bi,bj=x-r.dx,z-r.dz
local d=aU(bi*bi+bj*bj)
if d>2500 then r.dx,r.dy,r.dz,d=x,y,z,0 end
if d>4 then
local step=math.min(d,22)
r.dx,r.dz=r.dx+bi/d*step,r.dz+bj/d*step
r.dyaw=a0(bi,bj)
speed=22
else
r.dx,r.dz=x,z
r.dyaw=aI(r.dyaw+aI(yaw-r.dyaw)*0.2)
end
r.dy=r.dy+(y-r.dy)*0.3
x,y,z,yaw=r.dx,r.dy,r.dz,r.dyaw
end
local bq=st~=nil and st.flutter==1
local aH,aL=0,1.0
if bq then
aH,aL=1,3.4
elseif bQ then
aH,aL=2,1.0
elseif speed>2 then
aH,aL=1,math.max(0.6,math.min(3.0,speed/13))
end
G.yoshi_look(o,r,aH,aL)
local frame=floor(tonumber(o.header.gfx.animInfo.animFrame)or 0)
local bk=G.YOSHI_BACK~=nil and G.YOSHI_BACK[aH]or nil
local dy=bk~=nil and(bk[frame+1]or 0)or 0
local al=0
put(o,x,y,z,al,yaw,0,G.YOSHI_SCALE)
r.back,r.pitch,r.anim=dy,al,aH
local b9,ca=G.pitched(G.SEAT_Y+dy,G.SEAT_Z,al)
local cr,ct,cu=J(x,y,z,yaw,0,b9,ca)
put(az(r,"saddle","saddle"),cr,ct,cu,al,yaw,0)
if m~=nil and G.STIRRUP_FIT~=nil then
local fit=G.STIRRUP_FIT[bp(m)]or G.STIRRUP_FIT[0]
for k,bt in ipairs({1,-1})do
local cv,fz=G.pitched(fit.y+dy,fit.z,al)
local cb,sy,sz=J(x,y,z,yaw,bt*fit.x,cv,fz)
put(az(r,k==1 and"stirl"or"stirr","stirrup"),cb,sy,sz,al,yaw,0)
local ey,ez=G.pitched(G.SEAT_Y+dy-25,G.SEAT_Z,al)
local cc,cd,ce=J(x,y,z,yaw,bt*33,ey,ez)
local dx,dy,dz=cb-cc,sy+13-cd,sz-ce
local bR=aU(dx*dx+dy*dy+dz*dz)
local bl=az(r,k==1 and"strapl"or"strapr","strap")
if bR>2 then
local hd=aU(dx*dx+dz*dz)
local bX=hd>0.5 and a0(dx,dz)or yaw
put(bl,cc,cd,ce,-floor(bf(dy,hd)*0x8000/pi),bX,0,1,1,bR/100)
end
ab(bl,false)
end
else
for _,n in ipairs({"stirl","stirr","strapl","strapr"})do
if ah(r.parts[n])then ab(r.parts[n],true)end
end
end
r.state=st
r.rider=m
end
local function ai(m,why)
local me=G.mine
if me==nil or me.kind~="yoshi"then return false end
G.mine=nil
local o=me.o
local yaw=m.faceAngle.y
if ad(o,"yoshi")then
local x,z=m.pos.x,m.pos.z
if why=="hit"then
local a=aO(yaw)
local tx,tz=x+aB(a)*G.BOLT,z+aC(a)*G.BOLT
local cf=ag(tx,m.pos.y,tz)
if cf~=nil and math.abs(cf-m.pos.y)<300 then x,z=tx,tz end
G.stats.bolts=G.stats.bolts+1
G.sound("chirp",m.pos.x,m.pos.y,m.pos.z,0.9)
end
local cw=ag(x,m.pos.y,z)or m.pos.y
bs(o,x,cw,z,yaw,"fmyoshi")
end
aM(m)
if m.action==G.ACT_YOSHI then
local a=aO(yaw+0x4000)
if why~="lost"then m.pos.x,m.pos.z=m.pos.x+aB(a)*80,m.pos.z+aC(a)*80 end
m.pos.y=m.pos.y+20
m.vel.y=20
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL,0)
end
return true
end
G.yoshi_off=ai
local function a3(m)
if m.playerIndex~=0 then return false end
local me=G.mine
if me==nil or me.kind~="yoshi"or not ad(me.o,"yoshi")then
G.mine=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
if bg(m)then
ai(m,"y")
return true
end
local r=T[aa(me.o)]
local bu=math.min(1,(tonumber(m.intendedMag)or 0)/32)
local want=bu*G.YOSHI_TOP
local v=me.speed or 0
if not me.air then
v=v+(want-v)*(want>v and 0.12 or 0.2)
if bu>0.05 then
local turn=aI((m.intendedYaw or m.faceAngle.y)-m.faceAngle.y)
local most=0x0900-math.min(0x0600,v*0x28)
if turn>most then turn=most elseif turn<-most then turn=-most end
m.faceAngle.y=aI(m.faceAngle.y+turn)
end
if ay(m,A_BUTTON)then
me.air,m.vel.y,me.flutterUsed,me.flutterAt,me.jumpAt=true,G.YOSHI_JUMP,false,nil,G.frame
G.sound("chirp",m.pos.x,m.pos.y,m.pos.z,0.35)
end
else
if bu>0.05 then
local turn=aI((m.intendedYaw or m.faceAngle.y)-m.faceAngle.y)
m.faceAngle.y=aI(m.faceAngle.y+math.max(-0x300,math.min(0x300,turn)))
v=v+(want-v)*0.04
end
end
me.speed=v
local am=false
if me.air then
local f=me.flutterAt
if f==nil and not me.flutterUsed and((ay(m,A_BUTTON)and G.frame>(me.jumpAt or-1))or(aP(m,A_BUTTON)and(m.vel.y or 0)<6))then
me.flutterAt,me.flutterUsed=G.frame,true
f=G.frame
G.stats.flutters=G.stats.flutters+1
G.sound("flutter",m.pos.x,m.pos.y,m.pos.z,0.8)
end
if f~=nil then
if aP(m,A_BUTTON)and G.frame-f<G.FLUTTER_FRAMES then
am=true
local k=G.frame-f
local want=k<G.FLUTTER_RISE and(26-k*1.2)or-5
m.vel.y=(m.vel.y or 0)+(want-(m.vel.y or 0))*(k<G.FLUTTER_RISE and 0.4 or 0.2)
if k%15==14 then G.sound("flutter",m.pos.x,m.pos.y,m.pos.z,0.6)end
else
me.flutterAt=-1000
end
end
if not am then m.vel.y=math.max(-75,(m.vel.y or 0)-G.YOSHI_GRAV)end
end
local a=aO(m.faceAngle.y)
m.forwardVel=v
m.vel.x,m.vel.z=aB(a)*v,aC(a)*v
if not me.air then
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
me.air,m.vel.y,me.flutterUsed,me.flutterAt=true,0,false,nil
elseif step==(GROUND_STEP_HIT_WALL or 2)then
me.speed=v*0.4
end
else
local step=perform_air_step(m,0)
if step==(AIR_STEP_LANDED or 1)then
me.air,m.vel.y,me.flutterAt=false,0,nil
elseif step==(AIR_STEP_HIT_WALL or 2)then
me.speed=v*0.5
end
end
m.peakHeight=m.pos.y
local arg=G.arg_pack({flutter=am and 1 or 0,air=me.air and 1 or 0})
m.actionArg=ae(arg,X(me.o))
return false
end
function G.yoshi_door(m)
if G.mine~=nil then return nil end
local best,cg=nil,190*190
for _,o in ipairs(G.each("yoshi"))do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
local up=m.pos.y-o.oPosY
if d<cg and up>-80 and up<200 and ax("yoshi",o)==nil then best,cg=o,d end
end
return best~=nil and{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ}or nil
end
function G.yoshi_on(m,bw)
local o=bw~=nil and bw.o or nil
if o==nil or G.ACT_YOSHI==nil then return false end
G.mine={kind="yoshi",o=o,speed=0,air=false}
m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY,o.oPosZ
m.faceAngle.y=o.oFaceAngleYaw
m.vel.y=0
set_mario_action(m,G.ACT_YOSHI,ae(0,X(o)))
G.stats.boards=G.stats.boards+1
G.lastBoard={kind="yoshi",at=G.frame}
G.sound("chirp",o.oPosX,o.oPosY,o.oPosZ,1.0)
return true
end
local function N(o,bY,yaw)
local s=G.BUS_SEATS[bY+1]
if s==nil then return nil end
return J(o.oPosX,o.oPosY,o.oPosZ,yaw or o.oFaceAngleYaw,s.x,G.BUS_FLOOR+s.up,s.z)
end
G.bus_seat_world=N
local function ao(o)
local tag=X(o)
local out,a4={},nil
aj(function(m)
if m.action==G.ACT_BUS and P(m.actionArg)==tag then
local bx=bits(aD(m.actionArg),0,5)
out[bx]=m
if bx==0 then a4=m end
end
return false
end)
return out,a4
end
G.bus_people=ao
local aW=nil
local function aX()
if aW==nil then
aW={{x=-G.BUS_W/2-70,z=G.BUS_DOOR_FRONT,front=true},
{x=-G.BUS_W/2-70,z=G.BUS_DOOR_MID,front=false}}
end
return aW
end
local function a5(o)
local r=a2(o)
if r==nil then return end
local model=G.model("bus")
if model~=nil and r.model~=model then
obj_set_model_extended(o,model)
r.model=model
end
local a6,U=ao(o)
local n=0
for _ in pairs(a6)do n=n+1 end
r.people,r.driver,r.count=a6,U,n
if U~=nil then
local s=G.BUS_SEATS[1]
local yaw=U.faceAngle.y
local a=aO(yaw)
local sn,cs=aB(a),aC(a)
o.oPosX=U.pos.x-(s.x*cs+s.z*sn)
o.oPosZ=U.pos.z-(-s.x*sn+s.z*cs)
o.oPosY=U.pos.y-G.BUS_FLOOR
o.oFaceAngleYaw=yaw
r.speed=U.forwardVel or 0
else
r.speed=0
end
put(o,o.oPosX,o.oPosY,o.oPosZ,0,o.oFaceAngleYaw,0)
local col=G.col("bus")
if col~=nil then
if U==nil and n==0 then
o.collisionData=col
R.optional("load_object_collision_model",nil)
end
end
local d=r.lx~=nil and aU((o.oPosX-r.lx)^2+(o.oPosZ-r.lz)^2)or 0
if d>300 then d=0 end
r.lx,r.lz=o.oPosX,o.oPosZ
r.spin=((r.spin or 0)+((r.speed or 0)<0 and-1 or 1)*d/G.BUS_WHEEL_R*0x8000/pi)%0x10000
local bZ=r.lyaw~=nil and aI(o.oFaceAngleYaw-r.lyaw)or 0
r.lyaw=o.oFaceAngleYaw
local sp=math.abs(r.speed or 0)
local want=0
if sp>0.6 then
local g=math.max(0.25,math.min(1,sp/14))
want=math.max(-0x1400,math.min(0x1400,bZ*((r.speed or 0)<0 and-1 or 1)/g*12))
end
r.steer=(r.steer or 0)+(want-(r.steer or 0))*0.2
local k=0
for _,ch in ipairs({1,-1})do
for _,cy in ipairs({1,-1})do
k=k+1
local wx,wy,wz=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,cy*G.BUS_WHEEL_X,
G.BUS_WHEEL_R,ch*G.BUS_WHEEL_Z)
local bK=ch>0 and floor(r.steer)or 0
put(az(r,"wheel"..k,"wheel"),wx,wy,wz,r.spin,o.oFaceAngleYaw+bK,0)
end
end
local b_=math.abs(r.speed or 0)<3
for i,dr in ipairs(aX())do
local ci,_,cj=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,dr.x,0,dr.z)
local near=false
if b_ then
aj(function(m)
if m.action~=G.ACT_BUS and(m.pos.x-ci)^2+(m.pos.z-cj)^2<260*260 then
near=true
return true
end
return false
end)
if(r.boardAt or-99)>G.frame-45 then near=true end
end
r.open=r.open or{}
r.open[i]=(r.open[i]or 0)+((near and 1 or 0)-(r.open[i]or 0))*0.15
local u=r.open[i]
for j,b0 in ipairs({1,-1})do
local bL=b0>0 and dr.z+u*(G.BUS_DOOR_W/2-6)or dr.z-(G.BUS_DOOR_W/2-2)-u*(G.BUS_DOOR_W/2-6)
local lx,ly,ck=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,-G.BUS_W/2-3-u*6,G.BUS_FLOOR-36,
bL)
put(az(r,"door"..i..j,"door"),lx,ly,ck,0,o.oFaceAngleYaw,0)
end
end
local bn=U==nil and n>0 and(G.frame%30)<15
k=0
for _,cA in ipairs({1,-1})do
for _,cB in ipairs({1,-1})do
k=k+1
local hx,hy,hz=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,cB*(G.BUS_W/2-10),150,
cA*(G.BUS_L/2+4))
local h=az(r,"haz"..k,"hazard")
put(h,hx,hy,hz,0,o.oFaceAngleYaw,0)
ab(h,not bn)
end
end
r.blink=bn
end
local function O(m,why,bz)
local me=G.mine
if me==nil or me.kind~="bus"then return false end
G.mine=nil
local o=me.o
aM(m)
if ad(o,"bus")then
if me.seat==0 then
local cC=ag(o.oPosX,o.oPosY,o.oPosZ)or o.oPosY
bs(o,o.oPosX,cC,o.oPosZ,o.oFaceAngleYaw,"fmbus")
end
local best,cl=nil,math.huge
for _,b1 in ipairs(aX())do
local s=G.BUS_SEATS[(me.seat or 0)+1]
local d=(b1.z-s.z)^2
if bz~=nil then d=b1.front==bz.front and 0 or 1 end
if d<cl then best,cl=b1,d end
end
local x,_,z=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,best.x-30,0,best.z)
if why~="lost"then
m.pos.x,m.pos.z=x,z
m.pos.y=(ag(x,o.oPosY+100,z)or o.oPosY)+2
end
local r=T[aa(o)]
if r~=nil then r.boardAt=G.frame end
end
if m.action==G.ACT_BUS then
m.vel.y,m.forwardVel=0,0
set_mario_action(m,why=="jump"and ACT_FREEFALL or ACT_IDLE,0)
end
return true
end
G.bus_off=O
local function br(m)
if m.playerIndex~=0 then return false end
local me=G.mine
if me==nil or me.kind~="bus"or not ad(me.o,"bus")then
G.mine=nil
set_mario_action(m,ACT_IDLE,0)
return false
end
if bg(m)then
O(m,"y")
return true
end
local o=me.o
local ba=me.seat or 1
if ba~=0 then
if ay(m,A_BUTTON)then
O(m,"jump")
return true
end
local x,y,z=N(o,ba)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=o.oFaceAngleYaw
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=m.pos.y
m.actionArg=ae(ba,X(o))
return false
end
local cm=bG(m)
local v=me.speed or 0
local aY=aP(m,X_BUTTON)and math.abs(cm)>=0.35 and v>=G.BUS_TOP*0.4
if aP(m,Z_TRIG)then
v=math.min(G.BUS_TOP,v+1.1*(1-v/(G.BUS_TOP*1.2)))
elseif aY then
v=v*0.996
elseif aP(m,X_BUTTON)then
v=v>0 and math.max(0,v-2.4)or math.max(-18,v-0.6)
else
v=v*0.988
if math.abs(v)<0.3 then v=0 end
end
me.drift=aY
if ay(m,L_TRIG)then
G.stats.horns=G.stats.horns+1
G.sound("horn",m.pos.x,m.pos.y,m.pos.z,1.0)
end
local b2=math.min(1,math.abs(v)/14)*(aY and 1.7 or 1)
local yaw=aI(o.oFaceAngleYaw-cm*0x170*b2*(v<0 and-1 or 1))
local a=aO(yaw)
local cx,cz=o.oPosX+aB(a)*v,o.oPosZ+aC(a)*v
local a7=G.BUS_L/2+10
local bA=v>=0 and 1 or-1
local bo=R.optional("collision_find_surface_on_ray",nil,cx,o.oPosY+140,cz,
aB(a)*a7*bA,0,aC(a)*a7*bA)
local wall=bo~=nil and bo.surface~=nil and bo.surface.normal~=nil and math.abs(bo.surface.normal.y)<0.4
if wall and math.abs(v)>0.5 then
cx,cz=o.oPosX,o.oPosZ
v=0
end
local fy=ag(cx,o.oPosY,cz)
if fy==nil or fy<o.oPosY-400 or fy>o.oPosY+120 then
cx,cz,v=o.oPosX,o.oPosZ,0
fy=o.oPosY
end
me.speed=v
o.oPosX,o.oPosZ,o.oFaceAngleYaw=cx,cz,yaw
o.oPosY=o.oPosY+(fy-o.oPosY)*0.5
local x,y,z=N(o,0,yaw)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=yaw
m.forwardVel=v
m.vel.x,m.vel.y,m.vel.z=aB(a)*v,0,aC(a)*v
m.peakHeight=m.pos.y
m.actionArg=ae(0,X(o))
if G.frame%30==0 then G.sound("diesel",m.pos.x,m.pos.y,m.pos.z,0.3+0.4*math.abs(v)/G.BUS_TOP)end
return false
end
function G.bus_door(m)
if G.mine~=nil then return nil end
local best,cn=nil,170*170
for _,o in ipairs(G.each("bus"))do
for _,b3 in ipairs(aX())do
local x,y,z=J(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,b3.x,0,b3.z)
local d=(m.pos.x-x)^2+(m.pos.z-z)^2
local up=m.pos.y-y
if d<cn and up>-100 and up<200 then
best,cn={o=o,x=x,y=y,z=z,front=b3.front},d
end
end
end
if best==nil then return nil end
local a8=ao(best.o)
local aR=nil
if best.front and a8[0]==nil then
aR=0
else
local dz=best.front and G.BUS_DOOR_FRONT or G.BUS_DOOR_MID
local sd=math.huge
for i=2,#G.BUS_SEATS do
local s=G.BUS_SEATS[i]
if a8[i-1]==nil and math.abs(s.z-dz)<sd then aR,sd=i-1,math.abs(s.z-dz)end
end
end
if aR==nil then return nil end
best.seat=aR
best.word=aR==0 and"Drive"or"Get in"
return best
end
function G.bus_on(m,ap)
local o=ap~=nil and ap.o or nil
if o==nil or G.ACT_BUS==nil or ap.seat==nil then return false end
G.mine={kind="bus",o=o,seat=ap.seat,speed=0}
local x,y,z=N(o,ap.seat)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=o.oFaceAngleYaw
set_mario_action(m,G.ACT_BUS,ae(ap.seat,X(o)))
if ap.seat==0 then G.stats.drives=G.stats.drives+1 else G.stats.seats=G.stats.seats+1 end
G.lastBoard={kind="bus",at=G.frame,seat=ap.seat}
local r=T[aa(o)]
if r~=nil then r.boardAt=G.frame end
G.sound(ap.seat==0 and"diesel"or"pop",x,y,z,0.6)
return true
end
G.wornBy={}
local function aA(m)
local i=m.playerIndex or 0
local ak=m.marioObj~=nil and m.marioObj.header.gfx or nil
if ak==nil then return end
local bS=m.action
if bS==G.ACT_YOSHI then
wear(m,"of_fg_yoshi_sit",(G.frame+i*5)%40)
local o=aw("yoshi",P(m.actionArg))
local r=o~=nil and T[aa(o)]or nil
local bM=o~=nil and o.header.gfx.pos.y or m.pos.y
local back=r~=nil and r.back or 0
ak.pos.x,ak.pos.y,ak.pos.z=m.pos.x,bM+back,m.pos.z
ak.angle.x,ak.angle.y,ak.angle.z=(o~=nil and o.oFaceAnglePitch or 0),m.faceAngle.y,0
G.wornBy[i]=true
elseif bS==G.ACT_BUS then
local bB=bits(aD(m.actionArg),0,5)
wear(m,bB==0 and"of_fg_bus_drive"or"of_fg_bus_sit",(G.frame+i*11)%60)
local o=aw("bus",P(m.actionArg))
if o~=nil then
local x,y,z=N(o,bB)
if x~=nil then ak.pos.x,ak.pos.y,ak.pos.z=x,y,z end
ak.angle.x,ak.angle.y,ak.angle.z=0,o.oFaceAngleYaw,0
end
G.wornBy[i]=true
elseif G.wornBy[i]then
G.wornBy[i]=nil
aM(m)
end
end
G.riders_look=aA
function G.render_rider(o)
if o==nil or(G.ACT_BUS==nil and G.ACT_YOSHI==nil)then return false end
local bC=(o.oBehParams or 0)-1
if bC<0 or bC>=(MAX_PLAYERS or 16)then return false end
local m=gMarioStates[bC]
if m==nil then return false end
local bD=m.action
if bD~=G.ACT_BUS and bD~=G.ACT_YOSHI then return false end
if id_bhvMario==nil or R.optional("obj_has_behavior_id",0,o,id_bhvMario)==0 then return false end
local aq=o.header.gfx
if bD==G.ACT_BUS then
local b=aw("bus",P(m.actionArg))
if b==nil then return false end
local aZ=G.BUS_SEATS[bits(aD(m.actionArg),0,5)+1]
if aZ==nil then return false end
local bE=b.header.gfx
local x,y,z=J(bE.pos.x,bE.pos.y,bE.pos.z,bE.angle.y,aZ.x,G.BUS_FLOOR+aZ.up,aZ.z)
aq.pos.x,aq.pos.y,aq.pos.z=x,y,z
aq.angle.x,aq.angle.y,aq.angle.z=0,bE.angle.y,0
else
local y=aw("yoshi",P(m.actionArg))
if y==nil then return false end
local r=T[aa(y)]
local yg=y.header.gfx
aq.pos.x,aq.pos.y,aq.pos.z=yg.pos.x,yg.pos.y+(r~=nil and r.back or 0),yg.pos.z
aq.angle.x,aq.angle.y,aq.angle.z=yg.angle.x,yg.angle.y,0
end
return true
end
function G.mount_lost(m)
local me=G.mine
if me==nil then return end
if me.kind=="yoshi"and m.action~=G.ACT_YOSHI then
local b4=(tonumber(m.hurtCounter)or 0)>0 or R.has_flag(m.action or 0,ACT_FLAG_INVULNERABLE or 0x20000)
ai(m,b4 and"hit"or"lost")
elseif me.kind=="bus"and m.action~=G.ACT_BUS then
O(m,"lost")
end
end
function G.mounts_fresh()
for id,r in pairs(T)do
G.rec_drop(r)
T[id]=nil
end
aQ()
G.mine=nil
end
function G.mount_rows(add)
add({key="fmyoshi",word="Ride",up=210,
riding=function(m)return G.mine~=nil and G.mine.kind=="yoshi"and m.action==G.ACT_YOSHI end,
exit=function(m,why)return ai(m,why)end,
door=function(m)return G.yoshi_door(m)end,
enter=function(m,d)return G.yoshi_on(m,d)end,
ride_label=function(m)return{word="Get off",glyph="use"}end})
add({key="fmbus",up=260,
word=function(a)return a.word or"Get in"end,
riding=function(m)return G.mine~=nil and G.mine.kind=="bus"and m.action==G.ACT_BUS end,
exit=function(m,why)return O(m,why)end,
door=function(m)return G.bus_door(m)end,
enter=function(m,d)return G.bus_on(m,d)end,
ride_label=function(m)return{word="Get out",glyph="use"}end})
end
local function bb(o)
aF(o)
o.oCollisionDistance=1400
o.oDrawingDistance=20000
end
local bF={yoshi=aS,bus=a5}
local bN={bus=bb}
for _,kind in ipairs({"yoshi","bus"})do
local frame=bF[kind]
local bhv=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,bN[kind]or aF,
function(o)frame(o)end,"of fm "..kind)
G.BHV[kind]=bhv
if bhv~=nil then aJ[bhv]=kind end
end
if G.ACT_YOSHI~=nil then at_load("hook_mario_action",G.ACT_YOSHI,{every_frame=a3})end
if G.ACT_BUS~=nil then at_load("hook_mario_action",G.ACT_BUS,{every_frame=br})end
hook_event(HOOK_UPDATE,function()
G.frame=G.frame+1
if G.frame%15==0 then G.recs_sweep()end
end,{group="FREE",lend="of_forgemount.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
G.mount_lost(m)
end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgemount.lua"})
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
aA(m)
end,{group="FREE",lend="of_forgemount.lua"})
hook_event(HOOK_ON_OBJECT_RENDER,function(o)G.render_rider(o)end,{group="FREE",lend="of_forgemount.lua",route="mario"})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.mounts_fresh()
end,{group="FREE",lend="of_forgemount.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
local id=aa(o)
local r=id~=0 and T[id]or nil
if r~=nil and(r.o==o or r.o==nil or r.o.activeFlags==0)then
G.rec_drop(r)
T[id]=nil
end
end,{group="FREE",lend="of_forgemount.lua"})
G.ROWS={
{key="fmyoshi",name="Rideable Yoshi",kind="yoshi",model="yoshi",family="rides",
tags="yoshi dinosaur ride mount saddle flutter",body="RI",
help="Y to get on: the stick runs him, A jumps, hold A in the air to flutter, Y gets off"},
{key="fmbus",name="Bus",kind="bus",model="bus",family="rides",
tags="bus coach vehicle drive passengers seats",body="RI",
help="Y at the front door drives it (Z gas, X brake and reverse, X + stick drifts, L horn); fifteen more ride along"},
}
function G.look_of(kind)
local function m(key)return function()return G.model(key)end end
if kind=="yoshi"then
return{anims="yoshi_seg5_anims_05024100",idle=0,
parts={{model=m("saddle"),y=G.SEAT_Y+(G.YOSHI_BACK[0][1]or 0),z=G.SEAT_Z}}}
end
if kind~="bus"then return nil end
local parts={}
for _,cD in ipairs({1,-1})do
for _,cE in ipairs({1,-1})do
parts[#parts+1]={model=m("wheel"),x=cE*G.BUS_WHEEL_X,y=G.BUS_WHEEL_R,z=cD*G.BUS_WHEEL_Z}
end
end
for _,dz in ipairs({G.BUS_DOOR_FRONT,G.BUS_DOOR_MID})do
for _,b5 in ipairs({1,-1})do
local bO=b5>0 and dz or dz-(G.BUS_DOOR_W/2-2)
parts[#parts+1]={model=m("door"),x=-G.BUS_W/2-3,y=G.BUS_FLOOR-36,z=bO}
end
end
return{parts=parts}
end
function G.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(G.ROWS)do
local bhv=G.BHV[r.kind]
local model=G.model(r.model)
if bhv~=nil and model~=nil then
local row={key=r.key,name=r.name,bhv=bhv,model=model,family=r.family,tags=r.tags,
body=r.body,help=r.help}
if S.add_row(row)then
n=n+1
if S.SIZELESS~=nil then S.SIZELESS[r.key]=true end
local F=OF.forge
if F~=nil and F.PREVIEW_LOOK~=nil then F.PREVIEW_LOOK[r.key]=G.look_of(r.kind)end
if r.kind=="yoshi"then
if S.LOOP_SCALE~=nil then S.LOOP_SCALE[r.key]=G.YOSHI_SCALE end
local F=OF.forge
if F~=nil and F.PREVIEW_FIT_AS~=nil then F.PREVIEW_FIT_AS[r.key]={"yoshi",G.YOSHI_SCALE}end
end
end
end
end
G.rowsAdded=n
return n
end
local function bd(row)
local cF=OF.rides
if cF~=nil and type(cF.register)=="function"then
cF.register(row)
else
OF.rides=OF.rides or{}
OF.rides.queue=OF.rides.queue or{}
table.insert(OF.rides.queue,row)
end
end
G.mount_rows(bd)
hook_event(HOOK_ON_MODS_LOADED,function()
if G.rowsAdded==nil then G.add_rows()end
end,{group="FREE",lend="of_forgemount.lua"})
function G.ready()
return G.BHV.yoshi~=nil and type(G.riders_look)=="function"and type(G.yoshi_look)=="function"
end
