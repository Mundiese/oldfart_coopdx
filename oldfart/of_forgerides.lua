OF=OF or{}
OF.forgerides=OF.forgerides or{}
local fr=OF.forgerides
local floor,ap,G,T,aH=math.floor,math.sqrt,math.sin,math.cos,math.atan
local pi=math.pi
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local U=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function bt()return OF.rides end
local function ab(o)return floor(tonumber(o.oSyncID)or 0)end
local function bW(o,x,y,z,yaw,key)
if o==nil or not OF.util.alive(o)then return end
local F=OF.forge
if F~=nil and type(F.move_thing)=="function"then
F.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=x,y,z,yaw
end
end
local function b9(path,x,y,z,volume)
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"or path==nil then return false end
return MP.play(path,{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
local function wear(m,dD,frame)
local A=OF.anim
if A~=nil and type(A.mode_wear)=="function"then A.mode_wear(m,dD,frame)end
end
local function aE(m)
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
local function bL(x,y,z)
return OF.util.asks(OF.spawner,"floor_under")and OF.spawner.floor_under(x,y,z)or nil
end
local function aV()return OF.forgeix end
local function cH()OF.sounds.ui("select",OF.sounds.PICK)end
local function aY(m,bit)
if OF.util.asks(OF.input,"take")then OF.input.take(m,bit)end
end
local function a5()return OF.forge~=nil and OF.forge.open==true end
local function bM(o,dZ,cK)
local et=OF.forgeprops
if et~=nil and type(et.watch)=="function"then et.watch(o,dZ,cK)end
end
local function owned(o)
return OF.util.optional("sync_object_is_owned_locally",false,o.oSyncID)==true
end
local function aZ()return OF.forgebounce end
fr.WHEEL_R=30.0
fr.WHEEL_F=70.0
fr.WHEEL_B=-62.0
fr.RAIL_R=5.0
fr.RAIL_PIECE=100.0
fr.POST_DROP=100.0
fr.CABLE_PIECE=100.0
fr.ZIP_TOP=300.0
fr.ZIP_DROP=44.0
fr.CBOX_H=90.0
fr.CBALL_R=15.0
fr.BIKE_SEAT_Y=50.0
fr.GRIND_FIT={
[0]={heel=18.9},
[1]={heel=17.6},
[2]={heel=17.1},
[3]={heel=16.2},
[4]={heel=24.0},
}
fr.PEG_FIT={
[0]={x=16.0,y=30.0,z=2.0},
[1]={x=16.0,y=30.0,z=2.0},
[2]={x=15.8,y=51.7,z=9.5},
[3]={x=16.0,y=30.0,z=2.0},
[4]={x=16.0,y=30.0,z=2.0},
}
fr.RAIL_UP=60
fr.RAIL_MAX=24
fr.RAIL_REACH=1200
fr.RAIL_SNAP=50
fr.ZIP_REACH=6000
fr.BIKE_TOP=110
fr.CARPET_TOP=60
fr.GRIND_MIN=50
fr.GRIND_TOP=150
fr.ZIP_TOP_SPEED=95
fr.SPARK_MOST=64
fr.BALL_MOST=6
fr.FIRE_EVERY=12
fr.MODELS={
bike0="of_fr_bike0_geo",bike1="of_fr_bike1_geo",bike2="of_fr_bike2_geo",wheel="of_fr_wheel_geo",
carpet0="of_fr_carpet0_geo",carpet1="of_fr_carpet1_geo",
cbox="of_fr_cbox_geo",cball="of_fr_cball_geo",
rail="of_fr_rail_geo",railjoint="of_fr_railjoint_geo",railpost="of_fr_railpost_geo",
railcap="of_fr_railcap_geo",
cable="of_fr_cable_geo",zipanchor="of_fr_zipanchor_geo",ziptrolley="of_fr_ziptrolley_geo",
wcchair="of_wc_chair_geo",wcwheel="of_wc_wheel_geo",
spark="of_fr_spark_geo",flare="of_fr_flare_geo",peg="of_fr_peg_geo",
}
fr.COLS={}
fr.SOUNDS={
engine="sound/of_fr_engine.ogg",grind="sound/of_fr_grind.ogg",boom="sound/of_fr_boom.ogg",
whirr="sound/of_fr_whirr.ogg",
}
local bA={}
function fr.model(key)
local id=bA[key]
if id~=nil then return id or nil end
local name=fr.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
bA[key]=got
return got or nil
end
local bS={}
function fr.col(key)
local c=bS[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",fr.COLS[key])or false
bS[key]=c
return c or nil
end
function fr.sound(key,x,y,z,volume)
return b9(fr.SOUNDS[key],x,y,z,volume)
end
local function c5()return fr.frame or 0 end
fr.frame=0
fr.stats={boards=0,grinds=0,turns=0,jumps=0,launches=0,zips=0,shots=0,hits=0,
sparks=0,extends=0}
local function N(dx,dz)return floor(aH(dx,dz)*0x8000/pi)end
local function aL(a)return((floor(a)+0x8000)%0x10000)-0x8000 end
local function O(a)return(tonumber(a)or 0)*pi/0x8000 end
local function a6(m)
return m.action~=nil and U.has_flag(m.action,ACT_FLAG_AIR or 0x800)
end
local function ad(fn)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and np~=nil and np.connected and m.marioObj~=nil then
if fn(m,i)then return end
end
end
end
local function aW(m)
local d_=gNetworkPlayers[m.playerIndex or 0]
return d_~=nil and floor(tonumber(d_.overrideModelIndex)or 0)or 0
end
local function aa(o)
local fa=bt()
return fa~=nil and fa.tag_of(ab(o))or 0
end
local function J(arg)
local fc=bt()
return fc~=nil and fc.tag_of_arg(arg)or 0
end
local function ak(arg,tag)
local fd=bt()
return fd~=nil and fd.with_tag(arg,tag)or arg
end
local function aM()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function aq(o,on)
local bh=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if bh==nil then return end
local has=U.has_flag(bh.flags or 0,aM())
if on and not has then bh.flags=(bh.flags or 0)+aM()end
if not on and has then bh.flags=bh.flags-aM()end
end
fr.set_hidden=aq
local function bi(o)return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100 end
fr.BHV={}
local bl={}
function fr.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(bl)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
local aN,lists={},{}
function fr.each(kind)
local at=aN[kind]
if at~=nil and fr.frame-at<10 and lists[kind]~=nil then
local keep={}
for _,o in ipairs(lists[kind])do
if o.activeFlags~=0 then keep[#keep+1]=o end
end
lists[kind]=keep
return keep
end
local out={}
local bhv=fr.BHV[kind]
if bhv~=nil and type(obj_get_first_with_behavior_id)=="function"then
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
if o.activeFlags~=0 then out[#out+1]=o end
o=obj_get_next_with_same_behavior_id(o)
end
end
lists[kind],aN[kind]=out,fr.frame
return out
end
local function bB()for k in pairs(aN)do aN[k]=nil end end
function fr.by_id(kind,id)
id=tonumber(id)or 0
if id==0 then return nil end
for _,o in ipairs(fr.each(kind))do
if ab(o)==id then return o end
end
return nil
end
local function a7(kind,tag)
if tag==0 then return nil end
for _,o in ipairs(fr.each(kind))do
if aa(o)==tag then return o end
end
return nil
end
local function ca(o)
o.oFlags=U.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oDrawingDistance=20000
o.oIntangibleTimer=-1
end
fr.PART=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,ca,function(o)end,"of fr part")
local function part(key,x,y,z)
local model=fr.model(key)
if model==nil or fr.PART==nil then return nil end
local o=at_load("spawn_non_sync_object",fr.PART,model,x,y,z,nil)
return o
end
fr.part=part
local function aA(o)
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0 and fr.PART~=nil
and obj_has_behavior_id~=nil and obj_has_behavior_id(o,fr.PART)~=0
end
fr.ours=aA
local function R(o,kind)
if o==nil or not U.alive(o)or o.activeFlags==0 then return false end
local bhv=fr.BHV~=nil and fr.BHV[kind]or nil
return bhv==nil or obj_has_behavior_id==nil or obj_has_behavior_id(o,bhv)~=0
end
local function aB(o)
if aA(o)then obj_mark_for_deletion(o)end
end
local function put(o,x,y,z,c6,yaw,dE,eu,ev,sz)
if o==nil then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=floor(c6 or 0),floor(yaw or 0),floor(dE or 0)
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
g.scale.x,g.scale.y,g.scale.z=eu or 1,ev or 1,sz or 1
end
fr.put=put
local ag={}
fr.recs=ag
local function aF(o)
local id=ab(o)
if id==0 then return nil end
local r=ag[id]
if r~=nil and r.o~=o then
fr.rec_drop(r)
r=nil
end
if r==nil then
r={o=o,id=id}
ag[id]=r
end
return r
end
fr.mine=nil
local function ah(m,x,y,z)
local fy=U.optional("find_floor_height",nil,x,y+120,z)
if type(fy)=="number"and fy>-10000 then return fy end
return nil
end
fr.REC_PARTS={"wf","wb","wcl","wcr","trolley","holo","pegl","pegr"}
function fr.rec_drop(r)
if r==nil then return end
for _,p in ipairs(r.parts or{})do
if aA(p)then obj_mark_for_deletion(p)end
end
r.parts=nil
for _,k in ipairs(fr.REC_PARTS)do
if aA(r[k])then obj_mark_for_deletion(r[k])end
r[k]=nil
end
if r.soc~=nil and U.alive(r.soc)then at_load("remove_static_object_collision",r.soc)end
r.soc=nil
end
function fr.recs_sweep()
for id,r in pairs(ag)do
local o=r.o
if o==nil or not U.alive(o)or o.activeFlags==0 or(tonumber(o.oPosY)or 0)<-15000
or ab(o)~=id or fr.kind_of(o)==nil then
fr.rec_drop(r)
ag[id]=nil
end
end
end
fr.ACT_BIKE=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
fr.ACT_CARPET=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800))
fr.ACT_GRIND=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
fr.ACT_ZIP=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800))
fr.ACT_WC=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
local function am(kind,o)
local dg=kind=="bike"and fr.ACT_BIKE or kind=="carpet"and fr.ACT_CARPET
or kind=="wheelchair"and fr.ACT_WC or nil
if dg==nil then return nil end
local tag=aa(o)
local who=nil
ad(function(m)
if m.action==dg and J(m.actionArg)==tag
and not(kind=="carpet"and floor(tonumber(m.actionArg)or 0)%2==1)then
who=m
return true
end
return false
end)
return who
end
fr.riding_of=am
local function a8(o)
o.oFlags=U.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=600
end
local function cv(b)local c,s_=T(b),G(b)return{{1,0,0},{0,c,-s_},{0,s_,c}}end
local function cw(a)local c,s_=T(a),G(a)return{{c,0,s_},{0,1,0},{-s_,0,c}}end
local function c7(a)local c,s_=T(a),G(a)return{{c,-s_,0},{s_,c,0},{0,0,1}}end
local function bX(a,b)
local o={}
for i=1,3 do
o[i]={}
for j=1,3 do o[i][j]=a[i][1]*b[1][j]+a[i][2]*b[2][j]+a[i][3]*b[3][j]end
end
return o
end
local function bC(d0)
local sb=math.max(-1,math.min(1,-d0[2][3]))
local k=0x8000/pi
return floor(math.asin(sb)*k),floor(aH(d0[1][3],d0[3][3])*k),floor(aH(d0[2][1],d0[2][2])*k)
end
fr.euler_of=bC
local function bN(o,r,x,y,z,yaw,c8,dF,c9)
if not aA(r.wf)then r.wf=part("wheel",x,y,z)end
if not aA(r.wb)then r.wb=part("wheel",x,y,z)end
local d=r.lx~=nil and ap((x-r.lx)^2+(z-r.lz)^2)or 0
if d>200 then d=0 end
r.lx,r.lz=x,z
r.spin=((r.spin or 0)+(r.back and-1 or 1)*d/fr.WHEEL_R*0x8000/pi)%0x10000
local a1=bX(bX(cw(O(yaw)),cv(O(c8))),c7(O(dF)))
for _,w in ipairs({{r.wf,fr.WHEEL_F,c9},{r.wb,fr.WHEEL_B,0}})do
local ff=bX(bX(a1,cw(O(w[3]))),cv(O(r.spin)))
local ew=a1[1][2]*fr.WHEEL_R+a1[1][3]*w[2]
local ex=a1[2][2]*fr.WHEEL_R+a1[2][3]*w[2]
local ey=a1[3][2]*fr.WHEEL_R+a1[3][3]*w[2]
local p,ya,ro=bC(ff)
put(w[1],x+ew,y+ex,z+ey,p,ya,ro)
end
end
local function bY(o)
local r=aF(o)
if r==nil then return end
local m=am("bike",o)
local model=fr.model("bike"..(bi(o)%3))
if model~=nil and r.model~=model then
obj_set_model_extended(o,model)
r.model=model
end
local x,y,z,yaw,aX,bZ=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,0,0
if m~=nil then
x,y,z,yaw=m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y
aX,bZ=-(m.faceAngle.x or 0),m.faceAngle.z or 0
local dG=math.max(0,-fr.WHEEL_B*G(O(-aX)))
y=y+dG
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=x,m.pos.y,z,yaw
r.back=(m.forwardVel or 0)<0
end
put(o,x,y,z,aX,yaw,bZ)
local dH=r.lyaw~=nil and aL(yaw-r.lyaw)or 0
r.lyaw=yaw
local sp=m~=nil and math.abs(m.forwardVel or 0)or 0
local want=0
if sp>1 then
want=math.max(-0x1600,math.min(0x1600,dH*((m.forwardVel or 0)<0 and-1 or 1)
/math.max(0.3,math.min(1,sp/20))*6))
end
r.steer=(r.steer or 0)+(want-(r.steer or 0))*0.3
bN(o,r,x,y,z,yaw,aX,bZ,r.steer)
local fit=fr.PEG_FIT~=nil and(fr.PEG_FIT[m~=nil and aW(m)or 0]or fr.PEG_FIT[0])or nil
if fit~=nil then
local a,p=O(yaw),O(aX)
local ez,eA,lx,lz=G(a),T(a),G(a+pi/2),T(a+pi/2)
for k,b_ in ipairs({1,-1})do
local key=k==1 and"pegl"or"pegr"
if not aA(r[key])then r[key]=part("peg",x,y,z)end
local up=fit.y*T(p)+fit.z*G(p)
local dh=fit.z*T(p)-fit.y*G(p)
put(r[key],x+ez*dh+lx*b_*fit.x,y+up,z+eA*dh+lz*b_*fit.x,aX,
b_==1 and yaw or yaw+0x8000,bZ*b_)
end
end
end
fr.BIKE={accel=2.4,brake=3.6,reverse=22,drag=0.985,roll=0.35,grav=3.2,hop=30,
crash=72,turn=0x2C0}
local function bu(m)
local c=m.controller
if c==nil then return 0,0 end
return(tonumber(c.stickX)or 0)/64,(tonumber(c.stickY)or 0)/64
end
local function aC(m,b)return m.controller~=nil and U.has_flag(m.controller.buttonDown or 0,b)end
local function aG(m,b)return m.controller~=nil and U.has_flag(m.controller.buttonPressed or 0,b)end
local function a9(m)
local eB=bt()
if eB==nil or not eB.y_now(m)then return false end
eB.y_take(m)
return true
end
local function aw(m,why)
local me=fr.mine
if me==nil or me.kind~="bike"then return false end
fr.mine=nil
local o=me.o
local yaw=m.faceAngle.y
if R(o,"bike")then
local eC=ah(m,m.pos.x,m.pos.y,m.pos.z)or m.pos.y
bW(o,m.pos.x,eC,m.pos.z,yaw,"fgbike")
end
m.faceAngle.x,m.faceAngle.z=0,0
aE(m)
if m.action==fr.ACT_BIKE then
local a=O(yaw+0x4000)
if why~="lost"then
m.pos.x,m.pos.z=m.pos.x+G(a)*70,m.pos.z+T(a)*70
end
if why=="crash"then
m.forwardVel=-24
m.vel.y=30
set_mario_action(m,ACT_BACKWARD_AIR_KB or ACT_FREEFALL,0)
elseif a6(m)or(m.pos.y-(m.floorHeight or m.pos.y))>20 then
set_mario_action(m,ACT_FREEFALL,0)
else
set_mario_action(m,ACT_IDLE,0)
end
end
return true
end
fr.bike_off=aw
local function ch(m)
if m.playerIndex~=0 then return false end
local me=fr.mine
if me==nil or me.kind~="bike"or not R(me.o,"bike")then
fr.mine=nil
set_mario_action(m,ACT_IDLE,0)
return false
end
if a9(m)then
aw(m,"y")
return true
end
local B=fr.BIKE
local dI,fg=bu(m)
local v=me.speed or 0
local a2=not me.air
local bw=a2 and aC(m,X_BUTTON)and math.abs(dI)>=0.35 and v>=fr.BIKE_TOP*0.45
me.drift=bw
if a2 then
if aC(m,Z_TRIG)then
v=math.min(fr.BIKE_TOP,v+B.accel*(1-v/(fr.BIKE_TOP*1.15)))
elseif bw then
v=v*0.994
elseif aC(m,X_BUTTON)then
v=v>0 and math.max(0,v-B.brake)or math.max(-B.reverse,v-0.8)
else
v=v*B.drag
if math.abs(v)<B.roll then v=0 elseif v>0 then v=v-B.roll else v=v+B.roll end
end
if aG(m,A_BUTTON)and v>8 then
me.air,m.vel.y=true,B.hop
fr.sound("engine",m.pos.x,m.pos.y,m.pos.z,0.6)
end
end
local dJ=math.min(1,math.abs(v)/20)*(1-0.45*math.min(1,math.abs(v)/fr.BIKE_TOP))*(bw and 1.7 or 1)
local turn=-dI*B.turn*dJ*(v<0 and-1 or 1)
m.faceAngle.y=aL(m.faceAngle.y+turn)
local ci=dI*math.min(1,math.abs(v)/40)*0x1A00*(bw and 1.5 or 1)*(v<0 and-1 or 1)
m.faceAngle.z=aL((m.faceAngle.z or 0)+(ci-(m.faceAngle.z or 0))*0.2)
local cb=(aC(m,B_BUTTON)and v>12 and a2)and 0x1300 or 0
m.faceAngle.x=aL((m.faceAngle.x or 0)+(cb-(m.faceAngle.x or 0))*0.18)
me.speed=v
local a=O(m.faceAngle.y)
m.forwardVel=v
m.vel.x,m.vel.z=G(a)*v,T(a)*v
if not me.air then
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
me.air=true
m.vel.y=0
elseif step==(GROUND_STEP_HIT_WALL or 2)then
if math.abs(v)>=B.crash then
fr.stats.crashes=(fr.stats.crashes or 0)+1
aw(m,"crash")
return true
end
me.speed=v*0.25
end
else
m.vel.y=math.max(-75,(m.vel.y or 0)-B.grav)
local step=perform_air_step(m,0)
if step==(AIR_STEP_LANDED or 1)then
me.air=false
m.vel.y=0
m.faceAngle.x=0
elseif step==(AIR_STEP_HIT_WALL or 2)then
me.speed=v*0.3
end
end
m.peakHeight=m.pos.y
if fr.frame%30==0 then
fr.sound("engine",m.pos.x,m.pos.y,m.pos.z,0.35+0.5*math.min(1,math.abs(v)/fr.BIKE_TOP))
end
return false
end
function fr.bike_door(m)
if fr.mine~=nil or m.action==fr.ACT_BIKE then return nil end
local best,d1=nil,170*170
for _,o in ipairs(fr.each("bike"))do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
local up=m.pos.y-o.oPosY
if d<d1 and up>-80 and up<160 and am("bike",o)==nil then best,d1=o,d end
end
return best~=nil and{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ}or nil
end
function fr.bike_on(m,cL)
local o=cL~=nil and cL.o or nil
if o==nil or fr.ACT_BIKE==nil then return false end
fr.mine={kind="bike",o=o,speed=0,air=false}
m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY,o.oPosZ
m.faceAngle.y=o.oFaceAngleYaw
m.faceAngle.x,m.faceAngle.z=0,0
set_mario_action(m,fr.ACT_BIKE,ak(0,aa(o)))
fr.stats.boards=fr.stats.boards+1
fr.lastBoard={kind="bike",at=fr.frame}
fr.sound("engine",o.oPosX,o.oPosY,o.oPosZ,0.8)
return true
end
fr.WC={top=44,creep=13,accel=3.0,brake=3.8,reverse=16,drag=0.97,side=5.0,grav=3.2,
size=1.25,wheelR=17,wheelX=22,wheelZ=-6,crash=70,k=0.25}
fr.WC.k=0.25*fr.WC.size
fr.WC.wheelR,fr.WC.wheelX,fr.WC.wheelZ=17*fr.WC.size,22*fr.WC.size,-6*fr.WC.size
fr.wcLook={}
fr.WC_WIDE={[2]=0.65}
local function cI(o,r,x,y,z,yaw,wide)
local K=fr.WC.k
wide=wide or 1
put(o,x,y,z,0,yaw,0,K*wide,K,K)
local spin=r.spin or{0,0}
local a=O(yaw)
local eD,eE,eF,eG=G(a),T(a),G(a+pi/2),T(a+pi/2)
for k,b0 in ipairs({1,-1})do
local key=k==1 and"wcl"or"wcr"
if not aA(r[key])then r[key]=part("wcwheel",x,y,z)end
local wx=x+eD*fr.WC.wheelZ+eF*b0*fr.WC.wheelX*wide
local wz=z+eE*fr.WC.wheelZ+eG*b0*fr.WC.wheelX*wide
put(r[key],wx,y+fr.WC.wheelR,wz,b0==1 and spin[k]or-spin[k],b0==1 and yaw or yaw+0x8000,0,K,K,K)
end
end
local function cj(o)
local r=aF(o)
if r==nil then return end
local m=am("wheelchair",o)
local model=fr.model("wcchair")
if model~=nil and r.model~=model then
obj_set_model_extended(o,model)
r.model=model
end
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
if m~=nil then
x,y,z,yaw=m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=x,y,z,yaw
local ck=fr.wcLook[m.playerIndex or 0]
if ck~=nil then
local s=r.spin or{0,0}
r.spin={(s[1]+ck.vl/fr.WC.wheelR*0x8000/pi)%0x10000,
(s[2]+ck.vr/fr.WC.wheelR*0x8000/pi)%0x10000}
end
end
cI(o,r,x,y,z,yaw,m~=nil and fr.WC_WIDE[aW(m)]or 1)
end
local function aO(m,why)
local me=fr.mine
if me==nil or me.kind~="wheelchair"then return false end
fr.mine=nil
local o=me.o
local yaw=m.faceAngle.y
if R(o,"wheelchair")then
local eH=ah(m,m.pos.x,m.pos.y,m.pos.z)or m.pos.y
bW(o,m.pos.x,eH,m.pos.z,yaw,"fgwheelchair")
end
aE(m)
if m.action==fr.ACT_WC then
local a=O(yaw+0x4000)
if why~="lost"then
m.pos.x,m.pos.z=m.pos.x+G(a)*70,m.pos.z+T(a)*70
end
if why=="crash"then
m.forwardVel=-16
m.vel.y=24
set_mario_action(m,ACT_BACKWARD_AIR_KB or ACT_FREEFALL,0)
elseif a6(m)or(m.pos.y-(m.floorHeight or m.pos.y))>20 then
set_mario_action(m,ACT_FREEFALL,0)
else
set_mario_action(m,ACT_IDLE,0)
end
end
return true
end
fr.wc_off=aO
local function cM(m)
if m.playerIndex~=0 then return false end
local me=fr.mine
if me==nil or me.kind~="wheelchair"or not R(me.o,"wheelchair")then
fr.mine=nil
set_mario_action(m,ACT_IDLE,0)
return false
end
if a9(m)then
aO(m,"y")
return true
end
local W=fr.WC
local eI,sy=bu(m)
local vl,vr=me.vl or 0,me.vr or 0
local cl=not me.air
if cl then
local bx=sy*W.creep
if aC(m,Z_TRIG)then bx=math.max(bx,W.top*math.max(0.4,sy))end
local b1=eI*W.side
local cx,cy=bx+b1,bx-b1
if aC(m,X_BUTTON)then
local v=(vl+vr)/2
if v>1 then
cx,cy=0,0
else
cx,cy=-W.reverse+b1,-W.reverse-b1
end
end
local function cc(v,cm)
local d=cm-v
local rate=(aC(m,X_BUTTON)and W.brake)or W.accel
if cm==0 then rate=rate+0.6 end
if d>rate then return v+rate elseif d<-rate then return v-rate end
return cm
end
vl,vr=cc(vl,cx),cc(vr,cy)
if math.abs(cx)<0.5 and math.abs(cy)<0.5 then vl,vr=vl*W.drag,vr*W.drag end
end
me.vl,me.vr=vl,vr
local v=(vl+vr)/2
local turn=(vr-vl)/64*0x8000/pi
m.faceAngle.y=aL(m.faceAngle.y+turn)
local a=O(m.faceAngle.y)
m.forwardVel=v
m.vel.x,m.vel.z=G(a)*v,T(a)*v
if not me.air then
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
me.air=true
m.vel.y=0
elseif step==(GROUND_STEP_HIT_WALL or 2)then
if math.abs(v)>=W.crash then
aO(m,"crash")
return true
end
me.vl,me.vr=vl*0.3,vr*0.3
end
else
m.vel.y=math.max(-75,(m.vel.y or 0)-W.grav)
local step=perform_air_step(m,0)
if step==(AIR_STEP_LANDED or 1)then
me.air=false
m.vel.y=0
end
end
m.peakHeight=m.pos.y
return false
end
function fr.wc_door(m)
if fr.mine~=nil or m.action==fr.ACT_WC then return nil end
local best,d2=nil,170*170
for _,o in ipairs(fr.each("wheelchair"))do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
local up=m.pos.y-o.oPosY
if d<d2 and up>-80 and up<160 and am("wheelchair",o)==nil then best,d2=o,d end
end
return best~=nil and{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ}or nil
end
function fr.wc_on(m,cN)
local o=cN~=nil and cN.o or nil
if o==nil or fr.ACT_WC==nil then return false end
fr.mine={kind="wheelchair",o=o,vl=0,vr=0,air=false}
m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY,o.oPosZ
m.faceAngle.y=o.oFaceAngleYaw
set_mario_action(m,fr.ACT_WC,ak(0,aa(o)))
fr.stats.boards=fr.stats.boards+1
fr.lastBoard={kind="wheelchair",at=fr.frame}
return true
end
function fr.wc_clip(m,i)
local a3=fr.wcLook[i]
local yaw=m.faceAngle.y
if a3==nil then a3={yaw=yaw,vl=0,vr=0};fr.wcLook[i]=a3 end
local turn=((yaw-a3.yaw+0x8000)%0x10000)-0x8000
a3.yaw=yaw
local v=tonumber(m.forwardVel)or 0
local w=turn/0x8000*pi*32
a3.vl,a3.vr=v-w,v+w
if math.abs(v)<1.5 and math.abs(w)<1.2 then return"of_wc_sit",60 end
if math.abs(w)>math.abs(v)*0.8+1.2 then
return(w>0 and"of_wc_turn_l"or"of_wc_turn_r"),24
end
return(v>=0 and"of_wc_fwd"or"of_wc_back"),24
end
fr.CARPET_HOVER=70
fr.CARPET={accel=2.0,brake=3.0,reverse=24,drag=0.975,roll=0.3,turn=0x380,pitch=0x340,
level=0.08,levelBand=0x2000,lift=40,liftEase=0.2,bank=0xE00,dead=0.12,back=52,
floorGap=20}
local bn=1
local function ae(m)return m~=nil and floor(tonumber(m.actionArg)or 0)%2==bn end
fr.carpet_back=ae
local function a4(o)
local tag=aa(o)
local who=nil
ad(function(m)
if m.action==fr.ACT_CARPET and J(m.actionArg)==tag and not ae(m)then
who=m
return true
end
return false
end)
return who
end
local function bD(o)
local tag=aa(o)
local who=nil
ad(function(m)
if m.action==fr.ACT_CARPET and J(m.actionArg)==tag and ae(m)then
who=m
return true
end
return false
end)
return who
end
local function ax(x,y,z,yaw,da)
local a,p=O(yaw),O(-(da or 0))
local d=fr.CARPET.back
return x-G(a)*T(p)*d,y-G(p)*d,z-T(a)*T(p)*d
end
local function bE(o)
local r=aF(o)
if r==nil then return end
local model=fr.model("carpet"..(bi(o)%2))
if model~=nil and r.model~=model then
obj_set_model_extended(o,model)
r.model=model
end
local m=a4(o)
local t=fr.frame+(r.id%37)*3
if m~=nil then
o.oGraphYOffset=0
local bank=(m.faceAngle.z or 0)
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y
put(o,m.pos.x,m.pos.y+G(t*0.11)*1.5,m.pos.z,G(t*0.07)*0x180-(m.faceAngle.x or 0),
m.faceAngle.y,bank+G(t*0.09)*0x120)
else
o.oGraphYOffset=7+G(t*0.06)*3
put(o,o.oPosX,o.oPosY,o.oPosZ,G(t*0.05)*0x140,o.oFaceAngleYaw,G(t*0.04)*0x100)
o.header.gfx.pos.y=o.oPosY+o.oGraphYOffset
end
end
local function av(m,why)
local me=fr.mine
if me==nil or me.kind~="carpet"then return false end
fr.mine=nil
local o=me.o
if not me.back and R(o,"carpet")then bW(o,m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y,"fgcarpet")end
m.faceAngle.x,m.faceAngle.z=0,0
aE(m)
if m.action==fr.ACT_CARPET then
m.vel.y=0
m.forwardVel=0
local a=O(m.faceAngle.y+0x4000)
if why~="lost"then m.pos.x,m.pos.z=m.pos.x+G(a)*90,m.pos.z+T(a)*90 end
set_mario_action(m,ACT_FREEFALL,0)
end
return true
end
fr.carpet_off=av
function fr.carpet_fly(b,sx,d3,d4,db,cO)
local C,top=fr.CARPET,fr.CARPET_TOP
local v=b.speed or 0
if d4 then
v=math.min(top,v+C.accel*(1-v/(top*1.15)))
elseif db then
v=v>0 and math.max(0,v-C.brake)or math.max(-C.reverse,v-0.8)
else
v=v*C.drag
if math.abs(v)<C.roll then v=0 elseif v>0 then v=v-C.roll else v=v+C.roll end
end
b.speed=v
local al=aL(b.pitch or 0)
if math.abs(d3)>C.dead then
al=aL(al-d3*C.pitch)
elseif math.abs(al)<C.levelBand then
al=aL(al-al*C.level)
if math.abs(al)<0x20 then al=0 end
end
b.pitch=al
local p=al*math.pi/0x8000
local cJ=math.cos(p)>=0 and 1 or-1
local turn=0
if math.abs(sx)>C.dead then turn=-sx*C.turn*cJ end
b.yaw=aL((b.yaw or 0)+turn)
local cn=sx*C.bank*(math.abs(sx)>C.dead and 1 or 0)
b.roll=aL((b.roll or 0)+(cn-(b.roll or 0))*0.12)
b.lift=(b.lift or 0)+((cO and C.lift or 0)-(b.lift or 0))*C.liftEase
if not cO and math.abs(b.lift)<0.2 then b.lift=0 end
local y=b.yaw*math.pi/0x8000
local cP=math.cos(p)*v
b.vx,b.vy,b.vz=math.sin(y)*cP,math.sin(p)*v+b.lift,math.cos(y)*cP
return b
end
local function b2(m)
if m.playerIndex~=0 then return false end
local me=fr.mine
if me==nil or me.kind~="carpet"or not R(me.o,"carpet")then
fr.mine=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
if a9(m)then
av(m,"y")
return true
end
if me.back then
local o=me.o
m.pos.x,m.pos.y,m.pos.z=ax(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oFaceAnglePitch)
m.faceAngle.y=o.oFaceAngleYaw
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=m.pos.y
return false
end
local eJ,eK=bu(m)
local b={yaw=m.faceAngle.y or 0,pitch=m.faceAngle.x or 0,roll=m.faceAngle.z or 0,
speed=me.speed or 0,lift=me.lift or 0}
fr.carpet_fly(b,eJ,eK,aC(m,Z_TRIG or 0x2000),aC(m,X_BUTTON or 0x0040),aC(m,A_BUTTON or 0x8000))
me.speed,me.lift=b.speed,b.lift
m.faceAngle.y,m.faceAngle.z,m.faceAngle.x=b.yaw,b.roll,b.pitch
m.forwardVel=b.speed
m.vel.x,m.vel.y,m.vel.z=b.vx,b.vy,b.vz
local step=perform_air_step(m,0)
if step==(AIR_STEP_HIT_WALL or 2)then me.speed=me.speed*0.5 end
local d5=m.floorHeight or-11000
if m.pos.y<d5+fr.CARPET.floorGap then
m.pos.y=d5+fr.CARPET.floorGap
if m.vel.y<0 then m.vel.y=0 end
end
m.peakHeight=m.pos.y
return false
end
function fr.carpet_door(m)
if fr.mine~=nil or m.action==fr.ACT_CARPET then return nil end
local best,dK,back=nil,180*180,false
for _,o in ipairs(fr.each("carpet"))do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
local up=m.pos.y-o.oPosY
if d<dK and up>-200 and up<120 then
if a4(o)==nil then best,dK,back=o,d,false
elseif bD(o)==nil then best,dK,back=o,d,true end
end
end
return best~=nil and{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ,back=back}or nil
end
function fr.carpet_on(m,co)
local o=co~=nil and co.o or nil
if o==nil or fr.ACT_CARPET==nil then return false end
local back=co.back==true and a4(o)~=nil
fr.mine={kind="carpet",o=o,speed=0,back=back}
m.faceAngle.y=o.oFaceAngleYaw
if back then
m.pos.x,m.pos.y,m.pos.z=ax(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oFaceAnglePitch)
else
m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY,o.oPosZ
end
m.vel.y=0
set_mario_action(m,fr.ACT_CARPET,ak(back and bn or 0,aa(o)))
fr.stats.boards=fr.stats.boards+1
fr.lastBoard={kind="carpet",at=fr.frame}
return true
end
local function bO(o)
a8(o)
local dL=bL(o.oPosX,o.oPosY,o.oPosZ)
if dL~=nil and o.oPosY<dL+fr.CARPET_HOVER then o.oPosY=dL+fr.CARPET_HOVER end
end
fr.BOX_KEY="ofFrBox"
local function bj(i)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[i]or nil
local v=row~=nil and row[fr.BOX_KEY]or nil
if type(v)~="string"or v==""then return 0,0 end
local id,n=v:match("^(%d+):(%d+)$")
return tonumber(id)or 0,tonumber(n)or 0
end
fr.box_row=bj
local function ao(id,n)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
if row==nil then return end
local v=(id~=nil and id~=0)and(tostring(floor(id))..":"..tostring(floor(n or 0)%1000))or""
if U.asks(U,"publish_row")then U.publish_row(0,fr.BOX_KEY,v)else row[fr.BOX_KEY]=v end
end
local function aP(o)
local who=nil
ad(function(m,i)
if select(1,bj(i))==ab(o)then
who=m
return true
end
return false
end)
return who
end
fr.wearer_of=aP
local balls={}
fr.balls=balls
fr.boxAt={}
local function cQ(m)
local a=O(m.faceAngle.y)
local di=fr.CBOX_H/2+34+10
local b=fr.boxAt[m.playerIndex or 0]
local d6,by,d7=m.pos.x,m.pos.y+70,m.pos.z
if b~=nil then d6,by,d7=b.x,b.y,b.z end
return d6+G(a)*di,by+fr.CBOX_H*0.52,d7+T(a)*di,a
end
fr.BALL_SPEED=112
fr.BALL_GRAV=0.12
fr.BALL_LIFE=70
local function cR(m,shooter)
local box=0
for _,b in ipairs(balls)do if b.shooter==shooter then box=box+1 end end
if box>=fr.BALL_MOST then return end
local x,y,z,a=cQ(m)
local o=part("cball",x,y,z)
balls[#balls+1]={o=o,x=x,y=y,z=z,vx=G(a)*fr.BALL_SPEED,vy=0,vz=T(a)*fr.BALL_SPEED,
life=fr.BALL_LIFE,bounced=false,shooter=shooter}
U.world_sound("SOUND_OBJ_POUNDING_CANNON",x,y,z)
if m.playerIndex==0 and(m.forwardVel or 0)<20 and not a6(m)then m.forwardVel=-8 end
fr.stats.shots=fr.stats.shots+1
end
fr.CBALL_BLAST_BODIES={CA=true,BL=true}
local function bo(b)
local ix=aV()
ix.near("hit",b.x,b.y-40,b.z,90+60,function(o)
if b.life<=0 then return true end
if(o.oPosX-b.x)^2+(o.oPosY+40-b.y)^2+(o.oPosZ-b.z)^2<90*90 and ix.hit(o,"cannon")then
b.life=0
fr.stats.hits=fr.stats.hits+1
return true
end
end,{bodies=ix.ENEMY,dy=200})
if b.life>0 and b.shooter==0 and ix.hit_blocks(b.x,b.y-fr.CBALL_R,b.z,fr.CBALL_R+70,"blast")>0 then
b.life=0
fr.stats.breaks=(fr.stats.breaks or 0)+1
end
if b.life>0 then
ix.near("blast",b.x,b.y-50,b.z,95+60,function(o)
local h=math.max(100,tonumber(o.hitboxHeight)or 100)
local cz=95+math.min(60,math.max(0,(tonumber(o.hitboxRadius)or 0)-60))
if(o.oPosX-b.x)^2+(o.oPosZ-b.z)^2<cz*cz and b.y>o.oPosY-fr.CBALL_R
and b.y<o.oPosY+h+fr.CBALL_R and ix.hit(o,"cannon")then
b.life=0
fr.stats.breaks=(fr.stats.breaks or 0)+1
return true
end
end,{bodies=fr.CBALL_BLAST_BODIES,dy=220})
end
local m=gMarioStates[0]
if b.life>0 and m~=nil and b.shooter~=0 and m.action~=fr.ACT_BIKE then
local d=(m.pos.x-b.x)^2+(m.pos.y+60-b.y)^2+(m.pos.z-b.z)^2
if d<70*70 then
m.forwardVel=-28
m.faceAngle.y=N(b.vx,b.vz)+0x8000
set_mario_action(m,ACT_BACKWARD_AIR_KB or ACT_FREEFALL,0)
b.life=0
end
end
end
function fr.blast_targets()
local out={}
for _,t in ipairs(aV().receivers("blast",fr.CBALL_BLAST_BODIES))do out[#out+1]=t.bhv end
return out
end
local function bP()
for i=#balls,1,-1 do
local b=balls[i]
b.life=b.life-1
b.vy=b.vy-fr.BALL_GRAV
local nx,ny,nz=b.x+b.vx,b.y+b.vy,b.z+b.vz
local bT=at_load("collision_find_surface_on_ray",b.x,b.y,b.z,b.vx,0,b.vz)
if bT~=nil and bT.surface~=nil and bT.surface.normal~=nil and math.abs(bT.surface.normal.y)<0.5 then
local wo=bT.surface.object
if wo~=nil and aV().receives_obj(wo,"blast",fr.CBALL_BLAST_BODIES)and aV().hit(wo,"cannon")then
b.life=0
fr.stats.breaks=(fr.stats.breaks or 0)+1
elseif b.bounced then
b.life=0
else
local n=bT.surface.normal
local dj=b.vx*n.x+b.vz*n.z
b.vx,b.vz=(b.vx-2*dj*n.x)*0.6,(b.vz-2*dj*n.z)*0.6
b.bounced=true
nx,nz=b.x+b.vx,b.z+b.vz
end
end
local dM=U.optional("find_floor_height",-11000,nx,ny+60,nz)or-11000
if ny-fr.CBALL_R<dM then
ny=dM+fr.CBALL_R
b.vy=math.abs(b.vy)>6 and-b.vy*0.35 or 0
b.vx,b.vz=b.vx*0.9,b.vz*0.9
end
if b.life>0 then
b.x,b.y,b.z=(b.x+nx)/2,(b.y+ny)/2,(b.z+nz)/2
bo(b)
end
b.x,b.y,b.z=nx,ny,nz
if b.life>0 then bo(b)end
if b.life<=0 or dM<-10000 then
aB(b.o)
table.remove(balls,i)
elseif b.o~=nil then
b.spin=(b.spin or 0)+0x900
put(b.o,b.x,b.y,b.z,b.spin,N(b.vx,b.vz),0)
end
end
end
fr.shotsSeen={}
local function b3(o)
local r=aF(o)
if r==nil then return end
local m=aP(o)
if m~=nil then
local yaw=m.faceAngle.y
local d8=m.playerIndex
local bk=m.marioBodyState
local dx,dy,dz=0,95,0
local stamp=bk~=nil and bk.updateHeadPosTime or nil
if type(stamp)=="number"and bk.headPos~=nil and r.px~=nil
and(get_global_timer()or 0)-stamp<=3 then
dx,dy,dz=bk.headPos.x-r.px,bk.headPos.y-r.py,bk.headPos.z-r.pz
if math.abs(dx)>200 or math.abs(dy)>250 or math.abs(dz)>200 then dx,dy,dz=0,95,0 end
end
r.px,r.py,r.pz=m.pos.x,m.pos.y,m.pos.z
local a=O(yaw)
local d9=m.pos.x+dx+G(a)*16
local ea=m.pos.z+dz+T(a)*16
local by=m.pos.y+math.max(0,dy-22)
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw=m.pos.x,m.pos.y,m.pos.z,yaw
put(o,d9,by,ea,0,yaw,0)
fr.boxAt[d8]={x=d9,y=by,z=ea}
local _,n=bj(m.playerIndex)
local key=m.playerIndex==0 and 0 or(gNetworkPlayers[m.playerIndex].globalIndex or m.playerIndex)+1
local cS=fr.shotsSeen[key]
if cS~=nil and n~=cS and m.playerIndex~=0 then cR(m,key)end
fr.shotsSeen[key]=n
else
put(o,o.oPosX,o.oPosY,o.oPosZ,0,o.oFaceAngleYaw,0)
end
end
local function aI(m,why)
local me=fr.mine
if me==nil or me.kind~="cbox"then return false end
fr.mine=nil
ao(0)
local o=me.o
if R(o,"cbox")then
local a=O(m.faceAngle.y)
local x,z=m.pos.x+G(a)*90,m.pos.z+T(a)*90
local eb=ah(m,x,m.pos.y,z)or m.pos.y
if why=="lost"then x,z,eb=m.pos.x,m.pos.z,m.pos.y end
bW(o,x,eb,z,m.faceAngle.y,"fgcbox")
end
return true
end
fr.cbox_off=aI
local function cd(m)
local me=fr.mine
if me==nil or me.kind~="cbox"then return end
if not R(me.o,"cbox")then
fr.mine=nil
ao(0)
return
end
if(m.health or 0x880)<0x100 or U.has_flag(m.action or 0,ACT_FLAG_INTANGIBLE or 0x80000)then
aI(m,"lost")
return
end
if a9(m)then
aI(m,"y")
return
end
if aG(m,B_BUTTON)then
aY(m,B_BUTTON)
if fr.frame-(me.shotAt or-99)>=fr.FIRE_EVERY then
me.shotAt,me.shots=fr.frame,((me.shots or 0)+1)%1000
ao(ab(me.o),me.shots)
cR(m,0)
end
end
end
function fr.cbox_door(m)
if fr.mine~=nil then return nil end
local best,ec=nil,150*150
for _,o in ipairs(fr.each("cbox"))do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
local up=m.pos.y-o.oPosY
if d<ec and up>-60 and up<120 and aP(o)==nil then best,ec=o,d end
end
return best~=nil and{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ}or nil
end
function fr.cbox_on(m,cT)
local o=cT~=nil and cT.o or nil
if o==nil then return false end
fr.mine={kind="cbox",o=o,shots=0}
ao(ab(o),0)
fr.stats.boards=fr.stats.boards+1
fr.lastBoard={kind="cbox",at=fr.frame}
cH()
return true
end
function fr.seat_look(m,i,X)
local cU=m.action
if cU==fr.ACT_BIKE then
wear(m,"of_fg_bike_sit",(fr.frame+i*5)%30)
local cA=-(m.faceAngle.x or 0)
X.pos.x,X.pos.y,X.pos.z=m.pos.x,m.pos.y+math.max(0,-fr.WHEEL_B*G(O(-cA))),m.pos.z
X.angle.x,X.angle.y,X.angle.z=cA,m.faceAngle.y,m.faceAngle.z or 0
elseif cU==fr.ACT_CARPET then
wear(m,"of_fg_carpet_sit",(fr.frame+i*9)%60)
local t=fr.frame
local o=ae(m)and a7("carpet",J(m.actionArg))or nil
if o~=nil then
local g=o.header.gfx
X.pos.x,X.pos.y,X.pos.z=ax(g.pos.x,g.pos.y,g.pos.z,g.angle.y,g.angle.x)
X.angle.x,X.angle.y,X.angle.z=g.angle.x,g.angle.y,g.angle.z
else
X.pos.x,X.pos.y,X.pos.z=m.pos.x,m.pos.y+G(t*0.11)*1.5,m.pos.z
X.angle.x,X.angle.y,X.angle.z=-(m.faceAngle.x or 0),m.faceAngle.y,m.faceAngle.z or 0
end
elseif cU==fr.ACT_WC then
local dN,n=fr.wc_clip(m,i)
wear(m,dN,(fr.frame+i*5)%n)
X.pos.x,X.pos.y,X.pos.z=m.pos.x,m.pos.y,m.pos.z
X.angle.x,X.angle.y,X.angle.z=0,m.faceAngle.y,0
else
return false
end
return true
end
function fr.seat_lost(m)
local me=fr.mine
if me==nil then return false end
if me.kind=="bike"and m.action~=fr.ACT_BIKE then aw(m,"lost")
elseif me.kind=="wheelchair"and m.action~=fr.ACT_WC then aO(m,"lost")
elseif me.kind=="carpet"and m.action~=fr.ACT_CARPET then av(m,"lost")
else return false end
return true
end
function fr.seats_fresh()
for i=#balls,1,-1 do table.remove(balls,i)end
if fr.mine~=nil and fr.mine.kind=="cbox"then ao(0)end
fr.shotsSeen={}
end
function fr.render_rider(o)
if o==nil or(fr.ACT_BIKE==nil and fr.ACT_CARPET==nil)then return false end
local cV=(o.oBehParams or 0)-1
if cV<0 or cV>=(MAX_PLAYERS or 16)then return false end
local m=gMarioStates[cV]
if m==nil then return false end
local cB=m.action
if cB~=fr.ACT_BIKE and cB~=fr.ACT_CARPET then return false end
if id_bhvMario==nil or U.optional("obj_has_behavior_id",0,o,id_bhvMario)==0 then return false end
local v=a7(cB==fr.ACT_BIKE and"bike"or"carpet",J(m.actionArg))
if v==nil then return false end
local aQ,ba=v.header.gfx,o.header.gfx
ba.pos.x,ba.pos.y,ba.pos.z=aQ.pos.x,aQ.pos.y,aQ.pos.z
if cB==fr.ACT_CARPET and ae(m)then
ba.pos.x,ba.pos.y,ba.pos.z=ax(aQ.pos.x,aQ.pos.y,aQ.pos.z,aQ.angle.y,aQ.angle.x)
end
ba.angle.x,ba.angle.y,ba.angle.z=aQ.angle.x,aQ.angle.y,aQ.angle.z
return true
end
function fr.seat_rows(add)
add({key="fgbike",word="Ride",up=170,
riding=function(m)return fr.mine~=nil and fr.mine.kind=="bike"and m.action==fr.ACT_BIKE end,
exit=function(m,why)return aw(m,why)end,
door=function(m)return fr.bike_door(m)end,
enter=function(m,d)return fr.bike_on(m,d)end,
ride_label=function(m)return{word="Get off",glyph="use"}end})
add({key="fgwheelchair",word="Sit",up=140,
riding=function(m)return fr.mine~=nil and fr.mine.kind=="wheelchair"and m.action==fr.ACT_WC end,
exit=function(m,why)return aO(m,why)end,
door=function(m)return fr.wc_door(m)end,
enter=function(m,d)return fr.wc_on(m,d)end,
ride_label=function(m)return{word="Get up",glyph="use"}end})
add({key="fgcarpet",word="Sit",up=120,
riding=function(m)return fr.mine~=nil and fr.mine.kind=="carpet"and m.action==fr.ACT_CARPET end,
exit=function(m,why)return av(m,why)end,
door=function(m)return fr.carpet_door(m)end,
enter=function(m,d)return fr.carpet_on(m,d)end,
ride_label=function(m)
if fr.mine~=nil and fr.mine.back then return{word="Get off",glyph="use"}end
return{word="Get off",glyph="use",also={word="Gas (X brake, A lift)",glyph="crouch"}}
end})
add({key="fgcbox",word="Put on",up=140,
riding=function(m)return fr.mine~=nil and fr.mine.kind=="cbox"end,
exit=function(m,why)return aI(m,why)end,
door=function(m)return fr.cbox_door(m)end,
enter=function(m,d)return fr.cbox_on(m,d)end,
ride_label=function(m)return{word="Take off",glyph="use"}end})
end
fr.RAIL_PROPS={
{id="sup",name="Supports",help="posts from the rail down to the floor, or a rail that floats",
def=0,steps={{0,"none"},{1,"posts"}}},
}
local PF=0x51
local bF,bG,bH,bp=0,1,2,3
local bb=0x5247
fr.PATH_UNIT=50
local function bd(o,i)return floor(tonumber(at_load("obj_get_field_s32",o,PF+i))or 0)end
local function bf(o,i,v)at_load("obj_set_field_s32",o,PF+i,floor(v))end
fr.PATH_WIDE=200
local function aJ(p,cp)
cp=cp or fr.PATH_UNIT
local function q(v)return math.max(0,math.min(511,floor(v/cp+0.5)+256))end
return q(p.x)+q(p.y)*512+q(p.z)*262144+(p.corner and 134217728 or 0)
end
local function aR(w,bI)
bI=bI or fr.PATH_UNIT
local x=w%512
local y=floor(w/512)%512
local z=floor(w/262144)%512
local c=floor(w/134217728)%2
return{x=(x-256)*bI,y=(y-256)*bI,z=(z-256)*bI,corner=c==1}
end
function fr.path_read(o)
if o==nil or bd(o,bF)~=bb then return nil end
local n=bd(o,bG)
if n<2 or n>fr.RAIL_MAX then return nil end
local flags=bd(o,bH)
local out={points={},open=flags%2==1,wide=floor(flags/2)%2==1}
local dO=out.wide and fr.PATH_WIDE or fr.PATH_UNIT
for i=1,n do out.points[i]=aR(bd(o,bp+i-1),dO)end
return out
end
local function fits(p,dP)
local cW=255*(dP or fr.PATH_UNIT)
return math.abs(p.x)<=cW and math.abs(p.y)<=cW and math.abs(p.z)<=cW
end
function fr.path_write(o,spec)
local n=math.min(#spec.points,fr.RAIL_MAX)
local wide=spec.wide==true
for i=1,n do if not fits(spec.points[i])then wide=true end end
local dQ=wide and fr.PATH_WIDE or fr.PATH_UNIT
bf(o,bF,bb)
bf(o,bG,n)
bf(o,bH,(spec.open and 1 or 0)+(wide and 2 or 0))
for i=1,n do bf(o,bp+i-1,aJ(spec.points[i],dQ))end
end
local function cq(v,s)return floor(v/s+0.5)*s end
local function ai(o,spec)
local out={}
for i,p in ipairs(spec.points)do
out[i]={x=o.oPosX+p.x,y=o.oPosY+p.y,z=o.oPosZ+p.z,corner=p.corner}
end
return out
end
function fr.rail_line(aS)
local line={}
local n=#aS
local function fe(i)return aS[math.max(1,math.min(n,i))]end
local total=0
for i=1,n-1 do
total=total+ap((aS[i+1].x-aS[i].x)^2+(aS[i+1].y-aS[i].y)^2+(aS[i+1].z-aS[i].z)^2)
end
local step=math.max(60,total/96)
for i=1,n-1 do
local a,b=aS[i],aS[i+1]
local p0=(a.corner or i==1)and a or fe(i-1)
local p3=(b.corner or i+1==n)and b or fe(i+2)
local ed=ap((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)
local k=math.max(1,math.min(10,math.ceil(ed/step)))
local cr=a.corner and b.corner
for s=0,k-1 do
local t=s/k
local q
if cr then
q={x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t,z=a.z+(b.z-a.z)*t}
else
local t2,t3=t*t,t*t*t
local function dR(v0,v1,v2,v3)
return 0.5*((2*v1)+(-v0+v2)*t+(2*v0-5*v1+4*v2-v3)*t2+(-v0+3*v1-3*v2+v3)*t3)
end
q={x=dR(p0.x,a.x,b.x,p3.x),y=dR(p0.y,a.y,b.y,p3.y),z=dR(p0.z,a.z,b.z,p3.z)}
end
q.ctrl=s==0
line[#line+1]=q
end
end
local cs=aS[n]
line[#line+1]={x=cs.x,y=cs.y,z=cs.z,ctrl=true}
local cC=0
line[1].s=0
for i=2,#line do
local a,b=line[i-1],line[i]
cC=cC+ap((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)
b.s=cC
end
line.length=cC
return line
end
function fr.line_at(line,s)
local n=#line
if s<=0 then s=0 end
if s>=line.length then s=line.length end
local lo,hi=1,n
while hi-lo>1 do
local cX=floor((lo+hi)/2)
if line[cX].s<=s then lo=cX else hi=cX end
end
local a,b=line[lo],line[hi]
local cD=math.max(1e-6,b.s-a.s)
local t=(s-a.s)/cD
local dx,dy,dz=(b.x-a.x)/cD,(b.y-a.y)/cD,(b.z-a.z)/cD
return a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t,a.z+(b.z-a.z)*t,dx,dy,dz
end
function fr.line_nearest(line,x,z)
local best,dS=0,math.huge
for i=1,#line-1 do
local a,c=line[i],line[i+1]
local dx,dz=c.x-a.x,c.z-a.z
local hh=dx*dx+dz*dz
local t=hh>1e-6 and math.max(0,math.min(1,((x-a.x)*dx+(z-a.z)*dz)/hh))or 0
local d=(x-a.x-dx*t)^2+(z-a.z-dz*t)^2
if d<dS then best,dS=a.s+(c.s-a.s)*t,d end
end
return best,dS
end
function fr.cable_line(a,b)
local line={}
local dT=ap((b.x-a.x)^2+(b.z-a.z)^2)
local ee=dT*0.03
for i=0,16 do
local t=i/16
line[#line+1]={x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t-ee*4*t*(1-t),
z=a.z+(b.z-a.z)*t,ctrl=i==0 or i==16}
end
local cE=0
line[1].s=0
for i=2,#line do
local p,q=line[i-1],line[i]
cE=cE+ap((q.x-p.x)^2+(q.y-p.y)^2+(q.z-p.z)^2)
q.s=cE
end
line.length=cE
return line
end
local function aj(r)
for _,p in ipairs(r.parts or{})do aB(p)end
r.parts=nil
end
local function bJ(o,spec)
local k={floor(o.oPosX),floor(o.oPosY),floor(o.oPosZ),(spec.open and 1 or 0)+(spec.wide and 2 or 0)}
for _,p in ipairs(spec.points)do k[#k+1]=aJ(p)end
return table.concat(k,",")
end
local function bq(r,line,model,piece,cF,every)
for i=1,#line-1 do
local a,b=line[i],line[i+1]
local dx,dy,dz=b.x-a.x,b.y-a.y,b.z-a.z
local h=ap(dx*dx+dz*dz)
local ef=ap(dx*dx+dy*dy+dz*dz)
local p=part(model,a.x,a.y,a.z)
if p~=nil then
put(p,a.x,a.y,a.z,-floor(aH(dy,h)*0x8000/pi),N(dx,dz),0,1,1,ef/piece)
r.parts[#r.parts+1]=p
end
if cF~=nil and i>1 and(every or a.ctrl)then
local j=part(cF,a.x,a.y,a.z)
if j~=nil then
put(j,a.x,a.y,a.z,-floor(aH(dy,h)*0x8000/pi),N(dx,dz),0)
r.parts[#r.parts+1]=j
end
end
end
end
local function b4(o,r,spec)
aj(r)
r.parts={}
local cY=ai(o,spec)
for _,p in ipairs(cY)do p.y=p.y+fr.RAIL_UP end
local line=fr.rail_line(cY)
r.line=line
bq(r,line,"rail",fr.RAIL_PIECE,"railjoint",false)
for _,p in ipairs(r.posts and cY or{})do
local eg=U.optional("find_floor_height",-11000,p.x,p.y-2*fr.RAIL_R,p.z)or-11000
local b5=p.y-2*fr.RAIL_R-eg
if eg>-10000 and b5>4 and b5<3000 then
local q=part("railpost",p.x,p.y,p.z)
if q~=nil then
put(q,p.x,p.y,p.z,0,0,0,1,(b5+2*fr.RAIL_R)/(fr.POST_DROP+2*fr.RAIL_R),1)
r.parts[#r.parts+1]=q
end
end
end
local x0,x1,y0,y1,z0,z1=math.huge,-math.huge,math.huge,-math.huge,math.huge,-math.huge
for _,p in ipairs(line)do
x0,x1,y0,y1=math.min(x0,p.x),math.max(x1,p.x),math.min(y0,p.y),math.max(y1,p.y)
z0,z1=math.min(z0,p.z),math.max(z1,p.z)
end
r.box={x0-80,x1+80,y0-200,y1+200,z0-80,z1+80}
end
local function bg(o)
local r=aF(o)
if r==nil then return end
local spec=fr.path_read(o)
if spec==nil then return end
bM(o,r,fr.RAIL_PROPS)
if fr.frame%15==(r.id%15)then
local p1=spec.points[1]
local eM,eN,eO=o.oPosX+p1.x,o.oPosY+p1.y,o.oPosZ+p1.z
r.grown=false
for _,q in ipairs(fr.each("rail"))do
local qs=q~=o and q.oPosY>-15000 and fr.path_read(q)or nil
if qs~=nil and#qs.points>#spec.points then
local q1=qs.points[1]
if math.abs(q.oPosX+q1.x-eM)<30 and math.abs(q.oPosY+q1.y-eN)<30
and math.abs(q.oPosZ+q1.z-eO)<30 then
r.grown=true
break
end
end
end
if r.grown and not r.takenGrown and owned(o)then
r.takenGrown=true
fr.pendingTake[#fr.pendingTake+1]={o=o,key="fgrail",at=fr.frame-1}
end
end
if r.grown then
aj(r)
r.key,r.box,r.line=nil,nil,nil
aq(o,true)
return
end
local posts=r.props~=nil and r.props.sup==1
local key=bJ(o,spec)..(posts and"p"or"")
if r.key~=key or r.parts==nil then
r.key=key
r.posts=posts
b4(o,r,spec)
end
aq(o,not a5())
end
function fr.rail_hit(m)
if fr.ACT_GRIND==nil then return nil end
local best,eh,ei,ej=nil,nil,nil,math.huge
local px,py,pz=m.pos.x,m.pos.y,m.pos.z
local vy=tonumber(m.vel.y)or 0
for _,o in ipairs(fr.each("rail"))do
local r=ag[ab(o)]
local b=r~=nil and r.box or nil
if b~=nil and px>b[1]and px<b[2]and py>b[3]and py<b[4]and pz>b[5]and pz<b[6]then
local line=r.line
for i=1,#line-1 do
local a,c=line[i],line[i+1]
local dx,dz=c.x-a.x,c.z-a.z
local ek=dx*dx+dz*dz
local t=ek>1e-6 and((px-a.x)*dx+(pz-a.z)*dz)/ek or 0
if t>=0 and t<=1 then
local qx,qz=a.x+dx*t,a.z+dz*t
local qy=a.y+(c.y-a.y)*t
local across=(px-qx)^2+(pz-qz)^2
local over=py-qy
if across<30*30 and over<=40 and over>=math.min(-4,vy-6)and across<ej then
best,ej,ei=o,across,line
eh=a.s+(c.s-a.s)*t
end
end
end
end
end
return best,eh,ei
end
local function ce(m)
local o=a7("rail",J(m.actionArg))
if o==nil then return nil,nil end
return o,ag[ab(o)]
end
function fr.grind_start(m,o,s,line)
local _,_,_,dx,dy,dz=fr.line_at(line,s)
local b6=(m.vel.x or 0)*dx+(m.vel.y or 0)*dy+(m.vel.z or 0)*dz
local dir=b6>=0 and 1 or-1
if math.abs(b6)<4 then
local eP,eQ=G(O(m.faceAngle.y)),T(O(m.faceAngle.y))
dir=(eP*dx+eQ*dz)>=0 and 1 or-1
end
fr.mine={kind="grind",o=o,s=s,dir=dir,speed=math.min(fr.GRIND_TOP,math.max(fr.GRIND_MIN,math.abs(b6))),
turnAt=-99}
set_mario_action(m,fr.ACT_GRIND,ak(dir>0 and 1 or 0,aa(o)))
fr.stats.grinds=fr.stats.grinds+1
fr.lastBoard={kind="grind",at=fr.frame}
fr.sound("grind",m.pos.x,m.pos.y,m.pos.z,0.8)
return true
end
local function aD(m,el,vx,eR,vz)
fr.mine=nil
aE(m)
local h=ap(vx*vx+vz*vz)
if h>1 then m.faceAngle.y=N(vx,vz)end
set_mario_action(m,el=="fall"and ACT_FREEFALL or ACT_JUMP,0)
m.forwardVel=h
m.vel.x,m.vel.y,m.vel.z=vx,eR,vz
m.faceAngle.x,m.faceAngle.z=0,0
end
local function br(m)
if m.playerIndex~=0 then return false end
local me=fr.mine
local o,r=ce(m)
if me==nil or me.kind~="grind"or o==nil or r==nil or r.line==nil then
fr.mine=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local line=r.line
local _,_,_,dx,dy,dz=fr.line_at(line,me.s)
local v=me.speed+(-dy*me.dir)*2.6
v=v*0.997
if v<0 then
me.dir,v=-me.dir,-v
end
v=math.min(fr.GRIND_TOP,v)
me.speed=v
local tx,ty,tz=dx*me.dir,dy*me.dir,dz*me.dir
if aG(m,A_BUTTON)then
fr.stats.jumps=fr.stats.jumps+1
aD(m,"jump",tx*v,math.max(ty*v,0)+46,tz*v)
return true
end
local fh,fi=bu(m)
if aG(m,B_BUTTON)and(m.intendedMag or 0)>12 and fr.frame-me.turnAt>8 then
local want=m.intendedYaw or m.faceAngle.y
local travel=N(tx,tz)
if math.abs(aL(want-travel))>0x5000 then
me.dir,me.turnAt=-me.dir,fr.frame
fr.stats.turns=fr.stats.turns+1
fr.sound("grind",m.pos.x,m.pos.y,m.pos.z,1.0)
tx,ty,tz=-tx,-ty,-tz
end
aY(m,B_BUTTON)
end
local s=me.s+v*me.dir
if s<=0 or s>=line.length then
local eS,eT,eU=fr.line_at(line,s)
m.pos.x,m.pos.y,m.pos.z=eS,eT,eU
fr.stats.launches=fr.stats.launches+1
aD(m,"jump",tx*v,ty*v+24,tz*v)
return true
end
me.s=s
local x,y,z=fr.line_at(line,s)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=N(tx,tz)
m.forwardVel=v
m.vel.x,m.vel.y,m.vel.z=tx*v,ty*v,tz*v
m.peakHeight=y
m.actionArg=ak(me.dir>0 and 1 or 0,aa(o))
if fr.frame%12==0 then fr.sound("grind",x,y,z,0.35+0.4*math.min(1,v/100))end
return false
end
local function cf(o,r,spec)
aj(r)
r.parts={}
local dl=ai(o,spec)
local a,b=dl[1],dl[2]
if spec.open then
local q=part("zipanchor",a.x,a.y-fr.ZIP_TOP,a.z)
if q~=nil then
put(q,a.x,a.y-fr.ZIP_TOP,a.z,0,N(b.x-a.x,b.z-a.z),0)
r.parts[#r.parts+1]=q
end
r.line,r.box,r.restS=nil,nil,nil
return
end
r.line=fr.cable_line(a,b)
bq(r,r.line,"cable",fr.CABLE_PIECE,nil)
for i,p in ipairs({a,b})do
local cZ=p.y-fr.ZIP_TOP
local q=part("zipanchor",p.x,cZ,p.z)
if q~=nil then
local other=i==1 and b or a
put(q,p.x,cZ,p.z,0,N(other.x-p.x,other.z-p.z),0)
r.parts[#r.parts+1]=q
end
end
local eV=a.y>=b.y and 0.04 or 0.96
r.restS=r.line.length*eV
local eW,eX,eY,eZ,z0,e_=math.min(a.x,b.x),math.max(a.x,b.x),math.min(a.y,b.y),math.max(a.y,b.y),
math.min(a.z,b.z),math.max(a.z,b.z)
r.box={eW-200,eX+200,eY-400,eZ+100,z0-200,e_+200}
end
local function bs(o)
local r=aF(o)
if r==nil then return end
local spec=fr.path_read(o)
if spec==nil or#spec.points<2 then return end
local key=bJ(o,spec)
if r.key~=key or r.parts==nil then
r.key=key
cf(o,r,spec)
end
aq(o,not a5())
if r.line==nil then
if r.trolley~=nil then aB(r.trolley)r.trolley=nil end
return
end
local bz=nil
local tag=aa(o)
ad(function(m)
if m.action==fr.ACT_ZIP and J(m.actionArg)==tag then
bz=m
return true
end
return false
end)
if not aA(r.trolley)then r.trolley=part("ziptrolley",o.oPosX,o.oPosY,o.oPosZ)end
local s=r.restS or 0
local x,y,z,dx,_,dz=fr.line_at(r.line,s)
if bz~=nil then
local best=fr.line_nearest(r.line,bz.pos.x,bz.pos.z)
r.riderS=best
x,y,z,dx,_,dz=fr.line_at(r.line,best)
end
put(r.trolley,x,y,z,0,N(dx,dz),0)
end
local function bQ(m)
local o=a7("zip",J(m.actionArg))
if o==nil then return nil,nil end
return o,ag[ab(o)]
end
local function ay(m,e0)
local me=fr.mine
fr.mine=nil
aE(m)
local v=me~=nil and me.speed or 0
set_mario_action(m,ACT_FREEFALL,0)
m.forwardVel=v*0.7
m.vel.y=e0 or 0
m.faceAngle.x,m.faceAngle.z=0,0
end
local function bU(m)
if m.playerIndex~=0 then return false end
local me=fr.mine
local o,r=bQ(m)
if me==nil or me.kind~="zip"or o==nil or r==nil or r.line==nil then
fr.mine=nil
set_mario_action(m,ACT_FREEFALL,0)
return false
end
if a9(m)then
ay(m,0)
return true
end
if aG(m,A_BUTTON)then
fr.stats.jumps=fr.stats.jumps+1
ay(m,32)
return true
end
local line=r.line
local _,_,_,dx,dy,dz=fr.line_at(line,me.s)
local v=me.speed+(-dy*me.dir)*2.2
v=math.max(4,math.min(fr.ZIP_TOP_SPEED,v*0.995))
me.speed=v
local s=me.s+v*me.dir
if(me.dir>0 and s>=line.length-30)or(me.dir<0 and s<=30)then
ay(m,18)
return true
end
me.s=s
local x,y,z=fr.line_at(line,s)
local e1=aW(m)
local fj=aZ()
local fit=fj~=nil and fj.HANG_FIT~=nil and(fj.HANG_FIT[e1]or fj.HANG_FIT[0])or{up=115}
m.pos.x,m.pos.y,m.pos.z=x,y-fr.ZIP_DROP-fit.up,z
m.faceAngle.y=N(dx*me.dir,dz*me.dir)
m.forwardVel=v
m.vel.x,m.vel.y,m.vel.z=dx*me.dir*v,0,dz*me.dir*v
m.peakHeight=m.pos.y
if fr.frame%18==0 then fr.sound("whirr",x,y,z,0.3+0.4*v/fr.ZIP_TOP_SPEED)end
return false
end
function fr.zip_door(m)
if fr.mine~=nil or fr.ACT_ZIP==nil then return nil end
local best,eo,dU=nil,140*140,nil
for _,o in ipairs(fr.each("zip"))do
local r=ag[ab(o)]
if r~=nil and r.line~=nil then
for i=2,#r.line-1 do
local p=r.line[i]
local d=(p.x-m.pos.x)^2+(p.z-m.pos.z)^2
local under=p.y-m.pos.y
if d<eo and under>60 and under<300 then best,eo,dU=o,d,p.s end
end
end
end
if best==nil then return nil end
local r=ag[ab(best)]
local x,y,z=fr.line_at(r.line,dU)
return{o=best,s=dU,x=x,y=y-140,z=z}
end
function fr.zip_on(m,ct)
local o=ct~=nil and ct.o or nil
if o==nil or fr.ACT_ZIP==nil then return false end
local r=ag[ab(o)]
if r==nil or r.line==nil then return false end
local a,b=r.line[1],r.line[#r.line]
local dir=b.y<a.y-1 and 1 or a.y<b.y-1 and-1 or nil
if dir==nil then
local e2,e3=G(O(m.faceAngle.y)),T(O(m.faceAngle.y))
dir=((b.x-a.x)*e2+(b.z-a.z)*e3)>=0 and 1 or-1
end
fr.mine={kind="zip",o=o,s=ct.s,dir=dir,speed=10}
set_mario_action(m,fr.ACT_ZIP,ak(dir>0 and 1 or 0,aa(o)))
fr.stats.zips=fr.stats.zips+1
fr.lastBoard={kind="zip",at=fr.frame}
fr.sound("whirr",m.pos.x,m.pos.y,m.pos.z,0.7)
return true
end
local P={}
fr.sparks=P
local function cu(x,y,z,e4,e5,e6,speed)
if#P>=fr.SPARK_MOST then
local old=table.remove(P,1)
aB(old.o)
end
local o=part("spark",x,y,z)
if o==nil then return end
P[#P+1]={o=o,x=x,y=y,z=z,vx=e4,vy=e5,vz=e6,life=9+(fr.frame%4),
long=1+math.min(2.5,(speed or 40)/50)}
fr.stats.sparks=fr.stats.sparks+1
end
local function aT()
for i=#P,1,-1 do
local s=P[i]
s.life=s.life-1
s.vy=s.vy-2.2
s.x,s.y,s.z=s.x+s.vx,s.y+s.vy,s.z+s.vz
if s.life<=0 or not aA(s.o)then
aB(s.o)
table.remove(P,i)
else
local h=ap(s.vx*s.vx+s.vz*s.vz)
local k=1.2+s.life/8
put(s.o,s.x,s.y,s.z,floor(-aH(s.vy,h)*0x8000/pi),N(s.vx,s.vz),0,k,k,
(1.0+h/14)*(s.long or 1))
end
end
end
fr.flares={}
local function a_(m,on,dm,dn,dp,dq,y,v)
local i=m.playerIndex or 0
local f=fr.flares[i]
if not on then
if f~=nil then
aB(f[1])
aB(f[2])
fr.flares[i]=nil
end
return
end
if f==nil then
f={part("flare",dm,y,dn),part("flare",dp,y,dq)}
fr.flares[i]=f
end
local k=(0.8+math.min(1.2,v/80))*(0.85+0.3*math.abs(G(fr.frame*1.7+i)))
put(f[1],dm,y+1,dn,0,fr.frame*0x1800,0,k,k,k)
put(f[2],dp,y+1,dq,0,fr.frame*0x1800+0x4000,0,k,k,k)
end
local function bR(m)
local fit=fr.GRIND_FIT~=nil and(fr.GRIND_FIT[aW(m)]or fr.GRIND_FIT[0])or{heel=18}
local t=O(m.faceAngle.y)
local dc,dd=G(t),T(t)
local v=math.max(20,tonumber(m.forwardVel)or 40)
local seed=fr.frame*7+(m.playerIndex or 0)*13
local dV,dW=-dd*6,dc*6
local dr,dt=m.pos.x+dc*fit.heel-dV,m.pos.z+dd*fit.heel-dW
local du,dv=m.pos.x-dc*fit.heel-dV,m.pos.z-dd*fit.heel-dW
a_(m,true,dr,dt,du,dv,m.pos.y,v)
local per=1+floor(v/45)
for k,h in ipairs({{dr,dt},{du,dv}})do
for n=1,per do
local dw=((seed*(k+3)+n*29)%17-8)/8
local up=8+((seed+n*11)%7)*1.6
cu(h[1],m.pos.y+1,h[2],-dc*v*0.32+dw*4-dV*0.5,up,
-dd*v*0.32-dw*4-dW*0.5,v)
end
end
end
function fr.path_look(m,i,az)
local dA=m.action
if dA==fr.ACT_GRIND then
wear(m,"of_fg_grind",(fr.frame+i*4)%24)
az.pos.x,az.pos.y,az.pos.z=m.pos.x,m.pos.y,m.pos.z
local dB=0
local me=fr.mine
if i==0 and me~=nil and me.kind=="grind"and fr.frame-(me.turnAt or-99)<8 then
dB=G((fr.frame-me.turnAt)/8*pi)*26
end
az.pos.y=az.pos.y+dB
az.angle.x,az.angle.y,az.angle.z=0,aL(m.faceAngle.y-0x4000),0
bR(m)
return true
elseif dA==fr.ACT_ZIP then
local ep=aZ()
local dX=ep~=nil and ep.HANG_CLIP or"of_fj_hang"
wear(m,dX,(fr.frame+i*7)%48)
az.pos.x,az.pos.y,az.pos.z=m.pos.x,m.pos.y,m.pos.z
az.angle.x,az.angle.y,az.angle.z=floor(G(fr.frame*0.13)*0x200),m.faceAngle.y,0
return true
end
return false
end
function fr.path_flares(m)
local i=m.playerIndex or 0
if m.action~=fr.ACT_GRIND and fr.flares[i]~=nil then a_(m,false)end
end
function fr.path_lost(m)
local me=fr.mine
if me==nil then return end
if(me.kind=="grind"and m.action~=fr.ACT_GRIND)or(me.kind=="zip"and m.action~=fr.ACT_ZIP)then
fr.mine=nil
end
end
function fr.rail_land(m)
if fr.mine==nil and a6(m)and(tonumber(m.vel.y)or 0)<=8 and m.action~=fr.ACT_ZIP
and m.action~=fr.ACT_CARPET and m.heldObj==nil then
local o,s,line=fr.rail_hit(m)
if o~=nil then fr.grind_start(m,o,s,line)end
end
end
function fr.path_default(kind,yaw,corner)
local fx,fz=floor(G(O(yaw))+0.5),floor(T(O(yaw))+0.5)
if kind=="rail"then
return{open=true,points={{x=0,y=0,z=0,corner=corner},
{x=fx*600,y=0,z=fz*600,corner=corner}}}
end
return{open=true,points={{x=0,y=fr.ZIP_TOP,z=0},
{x=fx*1600,y=fr.ZIP_TOP-400,z=fz*1600}}}
end
function fr.paths_fresh()
for i=#P,1,-1 do
aB(P[i].o)
table.remove(P,i)
end
for i,f in pairs(fr.flares)do
aB(f[1])
aB(f[2])
fr.flares[i]=nil
end
end
fr.sparks_frame=aT
function fr.path_rows(add)
add({key="fgzip",word="Grab",up=40,
riding=function(m)return fr.mine~=nil and fr.mine.kind=="zip"and m.action==fr.ACT_ZIP end,
exit=function(m,why)
if fr.mine~=nil and fr.mine.kind=="zip"then ay(m,0)end
return true
end,
door=function(m)return fr.zip_door(m)end,
enter=function(m,d)return fr.zip_on(m,d)end,
ride_label=function(m)return{word="Let go",glyph="use"}end})
add({key="fgrail",
riding=function(m)return fr.mine~=nil and fr.mine.kind=="grind"and m.action==fr.ACT_GRIND end,
exit=function(m,why)
if fr.mine~=nil and fr.mine.kind=="grind"then aD(m,"fall",m.vel.x,0,m.vel.z)end
return true
end,
ride_label=function(m)return{word="Jump off",glyph="jump"}end})
end
fr.act_grind,fr.act_zip,fr.rail_frame,fr.zip_frame=br,bU,bg,bs
fr.pendingTake={}
fr.lastPath={}
fr.lastPathObj={}
function fr.rail_near_end(x,z)
aN.rail=nil
fr.nearFull=false
local best,de,first=nil,fr.RAIL_REACH*fr.RAIL_REACH,false
for _,o in ipairs(fr.each("rail"))do
local cG=false
for _,t in ipairs(fr.pendingTake)do if t.o==o and t.at~=fr.frame then cG=true end end
local spec=(not cG and o.oPosY>-15000)and fr.path_read(o)or nil
if spec~=nil and#spec.points>=fr.RAIL_MAX then
local p=spec.points[#spec.points]
if(o.oPosX+p.x-x)^2+(o.oPosZ+p.z-z)^2<=fr.RAIL_REACH*fr.RAIL_REACH then fr.nearFull=true end
end
if spec~=nil and#spec.points<fr.RAIL_MAX then
local p=spec.open and spec.points[1]or spec.points[#spec.points]
local d=(o.oPosX+p.x-x)^2+(o.oPosZ+p.z-z)^2
if spec.open and spec.points[2]~=nil then
local q=spec.points[2]
d=math.min(d,(o.oPosX+q.x-x)^2+(o.oPosZ+q.z-z)^2)
end
if d<=de then best,de,first=o,d,false end
if not spec.open then
local q=spec.points[1]
local eq=(o.oPosX+q.x-x)^2+(o.oPosZ+q.z-z)^2
if eq<de then best,de,first=o,eq,true end
end
end
end
return best,first
end
local er="0123456789abcdefghijklmnopqrstuvwxyz"
local function es(n)
n=floor(n)
if n==0 then return"0"end
local out=""
while n>0 do
local d=n%36
out=er:sub(d+1,d+1)..out
n=floor(n/36)
end
return out
end
function fr.path_text(o)
local spec=fr.path_read(o)
if spec==nil then return nil end
local t={"P"..((spec.open and 1 or 0)+(spec.wide and 2 or 0))}
local dY=spec.wide and fr.PATH_WIDE or fr.PATH_UNIT
for _,p in ipairs(spec.points)do t[#t+1]=es(aJ(p,dY))end
return table.concat(t,":")
end
function fr.path_of_text(text)
if type(text)~="string"or text:sub(1,1)~="P"then return nil end
local spec={points={}}
local first=true
local c_=fr.PATH_UNIT
for w in text:gmatch("[^:]+")do
if first then
local f=tonumber(w:sub(2))or 0
spec.open,spec.wide=f%2==1,floor(f/2)%2==1
if spec.wide then c_=fr.PATH_WIDE end
first=false
else
local v=tonumber(w,36)
if v==nil then return nil end
spec.points[#spec.points+1]=aR(v,c_)
end
end
if#spec.points<2 or#spec.points>fr.RAIL_MAX then return nil end
return spec
end
function fr.rail_say(text)
local e7=OF.notify
if e7~=nil and type(e7.show)=="function"then e7.show(text,"info",4)end
end
local function aK(kind)
return function(o)
local kept=OF.forge~=nil and fr.path_of_text(OF.forge.nextExtra)or nil
if kept~=nil then
fr.path_write(o,kept)
fr.stats.keptBack=(fr.stats.keptBack or 0)+1
return
end
if kind=="rail"then
o.oPosX,o.oPosZ=cq(o.oPosX,fr.RAIL_SNAP),cq(o.oPosZ,fr.RAIL_SNAP)
end
local new={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
local corner=bi(o)==1
local aU=fr.by_id(kind,fr.lastPath[kind])
local bV=false
if kind=="rail"then aU,bV=fr.rail_near_end(new.x,new.z)end
local old=aU~=nil and fr.path_read(aU)or nil
local spec
if kind=="rail"and old~=nil and#old.points<fr.RAIL_MAX then
local ends=ai(aU,old)
if bV and not old.open then
local c0={}
for i=#ends,1,-1 do c0[#c0+1]=ends[i]end
ends=c0
end
local e=old.open and ends[1]or ends[#ends]
local near=(e.x-new.x)^2+(e.z-new.z)^2
if old.open and ends[2]~=nil then
near=math.min(near,(ends[2].x-new.x)^2+(ends[2].z-new.z)^2)
end
if near<=fr.RAIL_REACH*fr.RAIL_REACH then
spec={points={}}
local ok=true
if old.open then ends[#ends]=nil end
for i,p in ipairs(ends)do
local q={x=p.x-new.x,y=p.y-new.y,z=p.z-new.z,corner=p.corner}
if not fits(q,fr.PATH_WIDE)then ok=false end
spec.points[i]=q
end
local yn=cq(o.oPosY,50)-o.oPosY
spec.points[#spec.points+1]={x=0,y=yn,z=0,corner=corner}
if not ok then
spec=nil
fr.rail_say("Too far to join - a new rail starts here")
end
end
elseif kind=="zip"and old~=nil and old.open then
local ends=ai(aU,old)
local a=ends[1]
local q={x=a.x-new.x,y=a.y-new.y,z=a.z-new.z}
if fits(q,fr.PATH_WIDE)then spec={open=false,points={q,{x=0,y=fr.ZIP_TOP,z=0}}}end
end
if spec~=nil then
local cg=false
for _,t in ipairs(fr.pendingTake)do if t.o==aU then cg=true end end
if not cg then
fr.pendingTake[#fr.pendingTake+1]={o=aU,key=kind=="rail"and"fgrail"or"fgzip",at=fr.frame}
fr.stats.extends=fr.stats.extends+1
end
else
if kind=="rail"and aU==nil and fr.nearFull then
fr.rail_say("That rail is full ("..fr.RAIL_MAX.." points) - a new rail starts here")
end
local yaw=OF.util.asks(OF.spawner,"quarter_yaw")
and OF.spawner.quarter_yaw(o.oFaceAngleYaw or 0)or(o.oFaceAngleYaw or 0)
spec=fr.path_default(kind,yaw,corner)
end
fr.path_write(o,spec)
fr.lastPathObj[kind]=o
end
end
fr.path_setup=aK
local function b7()
for kind,o in pairs(fr.lastPathObj)do
if OF.util.alive(o)and(tonumber(o.oSyncID)or 0)~=0 then
fr.lastPath[kind]=o.oSyncID
fr.lastPathObj[kind]=nil
elseif not OF.util.alive(o)then
fr.lastPathObj[kind]=nil
end
end
for i=#fr.pendingTake,1,-1 do
local t=fr.pendingTake[i]
if fr.frame-t.at>=1 then
local o=t.o
if o~=nil and OF.util.alive(o)and OF.spawner~=nil then
local F=OF.forge
if F~=nil and type(F.placed)=="table"then
for k,row in ipairs(F.placed)do
if row.object==o then table.remove(F.placed,k)break end
end
end
OF.spawner.take_down(o,t.key)
end
table.remove(fr.pendingTake,i)
end
end
end
fr.wornBy={}
local function a0(m)
local i=m.playerIndex or 0
local c1=m.marioObj~=nil and m.marioObj.header.gfx or nil
if c1==nil then return end
if fr.seat_look(m,i,c1)or fr.path_look(m,i,c1)then
fr.wornBy[i]=true
elseif fr.wornBy[i]then
fr.wornBy[i]=nil
aE(m)
end
fr.path_flares(m)
end
fr.riders_look=a0
hook_event(HOOK_ON_OBJECT_RENDER,function(o)fr.render_rider(o)end,{group="FREE",lend="of_forgerides.lua",route="mario"})
local c2={bike=bY,wheelchair=cj,carpet=bE,cbox=b3,rail=bg,zip=bs}
local df={carpet=bO}
for _,kind in ipairs({"bike","wheelchair","carpet","cbox","rail","zip"})do
local frame=c2[kind]
local bhv=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,df[kind]or a8,
function(o)frame(o)end,"of fr "..kind)
fr.BHV[kind]=bhv
if bhv~=nil then bl[bhv]=kind end
end
if fr.ACT_BIKE~=nil then at_load("hook_mario_action",fr.ACT_BIKE,{every_frame=ch})end
if fr.ACT_CARPET~=nil then at_load("hook_mario_action",fr.ACT_CARPET,{every_frame=b2})end
if fr.ACT_WC~=nil then at_load("hook_mario_action",fr.ACT_WC,{every_frame=cM})end
if fr.ACT_GRIND~=nil then at_load("hook_mario_action",fr.ACT_GRIND,{every_frame=br})end
if fr.ACT_ZIP~=nil then at_load("hook_mario_action",fr.ACT_ZIP,{every_frame=bU})end
local function b8(m)
local me=fr.mine
if me==nil or fr.seat_lost(m)then return end
fr.path_lost(m)
end
hook_event(HOOK_UPDATE,function()
fr.frame=fr.frame+1
if fr.frame%15==0 then fr.recs_sweep()end
bP()
aT()
b7()
end,{group="FREE",lend="of_forgerides.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
b8(m)
cd(m)
fr.rail_land(m)
end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgerides.lua"})
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
a0(m)
end,{group="FREE",lend="of_forgerides.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
for id,r in pairs(ag)do
aj(r)
ag[id]=nil
end
for i=#P,1,-1 do table.remove(P,i)end
bB()
fr.pendingTake={}
fr.lastPath={}
fr.lastPathObj={}
fr.seats_fresh()
fr.mine=nil
fr.flares={}
end,{group="FREE",lend="of_forgerides.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
local id=floor(tonumber(o.oSyncID)or 0)
local r=id~=0 and ag[id]or nil
if r~=nil and(r.o==o or r.o==nil or r.o.activeFlags==0)then
aj(r)
fr.rec_drop(r)
ag[id]=nil
end
end,{group="FREE",lend="of_forgerides.lua"})
fr.ROWS={
{key="fgbike",name="Motorbike",kind="bike",model="bike0",family="rides",
tags="motorbike bike motorcycle ride vehicle drive",body="RI",
help="Y to get on: Z gas, X brake and reverse, stick steers, X + stick drifts, A hop, B wheelie",
variants={{"racing red",0,"bike0"},{"ocean blue",1,"bike1"},{"midnight gold",2,"bike2"}}},
{key="fgwheelchair",name="Wheelchair",kind="wheelchair",model="wcchair",family="rides",
tags="wheelchair chair wheel ride vehicle roll seat",body="RI",
help="Y to sit in it: Z gas, X brake and reverse, the stick steers (left back and right forward turns left)"},
{key="fgcarpet",name="Flying Carpet",kind="carpet",model="carpet0",family="rides",
tags="carpet rug fly flying ride magic",body="RI",
help="Y to sit on it: Z gas, X brake and reverse, the stick turns and tips the nose (loops too), A lifts; a second player sits behind; Y gets off and it hovers there",
variants={{"crimson and gold",0,"carpet0"},{"indigo and saffron",1,"carpet1"}}},
{key="fgcbox",name="Cannon Box",kind="cbox",model="cbox",family="rides",
tags="cannon box wear shoot cannonball",body="RI",
help="Y to put it on, B fires a cannonball, Y takes it off"},
{key="fgrail",name="Grind Rail",kind="rail",model="rail",family="travel",
tags="grind rail path slide sparks",body="TH",fpsetup=aK("rail"),props=fr.RAIL_PROPS,
help="place pieces one after another to lay its path; fall onto it to grind, A jumps off, back + B turns",
},
{key="fgzip",name="Zipline",kind="zip",model="zipanchor",family="travel",
tags="zipline zip cable slide hang",body="TH",fpsetup=aK("zip"),
help="place its start, then its end; Y under the cable to ride it down, A or Y lets go"},
}
function fr.ghost_look(entry)
local kind=entry~=nil and fr.KIND_OF~=nil and fr.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local function m(key)return function()return fr.model(key)end end
local parts={}
if kind=="bike"then
for _,e8 in ipairs({fr.WHEEL_F,fr.WHEEL_B})do
parts[#parts+1]={model=m("wheel"),y=fr.WHEEL_R,z=e8}
end
local fit=fr.PEG_FIT~=nil and fr.PEG_FIT[0]or nil
for _,c3 in ipairs(fit~=nil and{1,-1}or{})do
parts[#parts+1]={model=m("peg"),x=c3*fit.x,y=fit.y,z=fit.z,yaw=c3==1 and 0 or 0x8000}
end
return{parts=parts}
elseif kind=="wheelchair"then
local K=fr.WC.k
for _,c4 in ipairs({1,-1})do
parts[#parts+1]={model=m("wcwheel"),x=c4*fr.WC.wheelX,y=fr.WC.wheelR,z=fr.WC.wheelZ,
yaw=c4==1 and 0 or 0x8000,scale=K}
end
return{scale=K,parts=parts}
elseif kind=="rail"then
local spec=fr.path_default("rail",0,nil)
local dC={}
for i,p in ipairs(spec.points)do dC[i]={x=p.x,y=p.y+fr.RAIL_UP,z=p.z,corner=p.corner}end
local line=fr.rail_line(dC)
for i=1,#line-1 do
local a,b=line[i],line[i+1]
local dx,dy,dz=b.x-a.x,b.y-a.y,b.z-a.z
local h=ap(dx*dx+dz*dz)
parts[#parts+1]={model=m("rail"),x=a.x,y=a.y,z=a.z,pitch=-floor(aH(dy,h)*0x8000/pi),
yaw=N(dx,dz),scaleZ=ap(dx*dx+dy*dy+dz*dz)/fr.RAIL_PIECE}
end
return{parts=parts}
elseif kind=="zip"then
parts[1]={model=m("zipanchor")}
return{parts=parts}
end
return{parts=parts}
end
function fr.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(fr.ROWS)do
local bhv=fr.BHV[r.kind]
local model=fr.model(r.model)
if bhv~=nil and model~=nil then
local variants=nil
if r.variants~=nil then
variants={}
for _,v in ipairs(r.variants)do
variants[#variants+1]={name=v[1],value=v[2],model=fr.model(v[3])or model}
end
end
local row={key=r.key,name=r.name,bhv=bhv,model=model,family=r.family,tags=r.tags,
body=r.body,help=r.help,variants=variants,fpsetup=r.fpsetup,props=r.props,
keep_text=r.fpsetup~=nil and fr.path_text or nil,ghost_look=fr.ghost_look}
fr.KIND_OF=fr.KIND_OF or{}
fr.KIND_OF[r.key]=r.kind
if S.add_row(row)then
n=n+1
if r.props~=nil and OF.util.asks(OF.forgeprops,"register")then OF.forgeprops.register(r.key,r.props)end
if S.SIZELESS~=nil then S.SIZELESS[r.key]=true end
end
end
end
fr.rowsAdded=n
return n
end
local function bK(row)
local e9=OF.rides
if e9~=nil and type(e9.register)=="function"then
e9.register(row)
else
OF.rides=OF.rides or{}
OF.rides.queue=OF.rides.queue or{}
table.insert(OF.rides.queue,row)
end
end
fr.seat_rows(bK)
fr.path_rows(bK)
hook_event(HOOK_ON_MODS_LOADED,function()
if fr.rowsAdded==nil then fr.add_rows()end
end,{group="FREE",lend="of_forgerides.lua"})
function fr.ready()
return fr.BHV.bike~=nil and type(fr.rail_line)=="function"and type(fr.riders_look)=="function"
end
