local ao=OF.bind("get_global_timer",0)
OF=OF or{}
OF.machines=OF.machines or{}
local G=OF.machines
local floor,cE,min,ck,aZ,b7,b8,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.pi
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.at_load=at_load
local function bR(v,lo,hi)if v<lo then return lo elseif v>hi then return hi end return v end
G.clamp=bR
G.K=4
G.REACH=120
G.IDLE=0
G.NEAR=1500
G.DETAIL_ON,G.DETAIL_OFF=1600,1900
G.DETAIL_MOST=8
G.LIGHT_ON=4200
G.PACKET_STREAM,G.PACKET_ASK,G.PACKET_TELL="mcS","mcAsk","mcTell"
local function J()return ao()or 0 end
G.now=J
G.SHOT_CLOCK=10*30
G.SHOT_WARN=5*30
function G.shot_due(me,aD)if me==nil or aD==nil then return false end
local a_=J()-aD
if a_>=G.SHOT_CLOCK-G.SHOT_WARN and me.shotWarned~=aD then
me.shotWarned=aD
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Five seconds - then the shot is made for you","info",3)end
end
return a_>=G.SHOT_CLOCK
end
local function N()
local cF=gNetworkPlayers[0]return cF~=nil and cF.globalIndex or 0
end
G.my_global=N
G.SPOTS={}
local function aa(kind,k,cl,dx,dz,yaw)
local n=#G.SPOTS+1
G.SPOTS[n]={n=n,key=kind..k,kind=kind,zone=cl,dx=dx,dz=dz,yaw=yaw}end
for k=1,4 do aa("rollball",k,"north",(k-2.5)*135,0,0)end
for k=1,4 do aa("claw",k,"south",-2620+(k-1)*175,-95,180)end
for k=1,4 do aa("puck",k,"south",-700+(k-1)*440,-390,0)end
for k=1,4 do aa("billiards",k,"hall",0,0,0)end
for k=1,4 do aa("bowling",k,"hall",0,0,0)end
aa("prizes",1,"hall",0,0,0)for k=1,4 do aa("darts",k,"hall",0,0,0)end
for k=1,4 do aa("hoops",k,"hall",0,0,0)end
for k=1,4 do aa("kicker",k,"hall",0,0,0)end
G.PLATE={claw={{-1900,-1200,0},{-1725,-1200,0},{-1550,-1200,0},{-1375,-1200,0}},rollball={{1500,700,90},{1500,835,90},{1500,970,90},{1500,1105,90}},puck={{1500,-1000,0},{1500,-50,0}},}G.KINDS=G.KINDS or{}G.KIND_LIST=G.KIND_LIST or{}
function G.register_kind(T)if type(T)~="table"or type(T.key)~="string"then return false end
if G.KINDS[T.key]==nil then G.KIND_LIST[#G.KIND_LIST+1]=T.key end
G.KINDS[T.key]=T
local C=OF.cabinet
T.act=(type(C)=="table"and type(C.new_action)=="function")and C.new_action()or at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0))if T.act~=nil and type(C)=="table"and type(C.register)=="function"then
C.register({key="machine_"..T.key,act=T.act,name=T.name})end
if T.act~=nil then
G.ACTS=G.ACTS or{}G.ACTS[T.act]=T
at_load("hook_mario_action",T.act,{every_frame=G.act_frame})end
return true
end
function G.arg_of(n,cn)return n*4+(cn-1)end
function G.from_arg(arg)arg=floor(tonumber(arg)or 0)return floor(arg/4),arg%4+1
end
local Z={zones={},places={},hall=nil,spots={},at=-100,level=nil,}G.Z=Z
local function O()return gNetworkPlayers[0]end
local function aq(p)
local co=O()if co==nil or type(p)~="table"or p.level==nil then return false end
return p.level==co.currLevelNum and(p.area==nil or p.area==co.currAreaIndex)end
local U=nil
local function aF()
local cG=O()if cG==nil then return nil end
if OF.util.asks(OF.gamemodes,"state")and OF.gamemodes.state()~=OF.gamemodes.OFF then return nil end
local A=OF.arena
if not OF.util.asks(A,"find")then return nil end
local plate=A.find("the_plate")if plate==nil or plate.level==nil or plate.level~=cG.currLevelNum then return nil end
if U==nil then
local y=OF.util.optional("find_floor_height",nil,0,20000,0)if type(y)~="number"or y<-20000 then return nil end
U={level=plate.level,area=1,x=0,y=y,z=0,yaw=0,plate=true}end
return U
end
function G.zone(name)
local cH=OF.coinpalace
if OF.util.asks(cH,"machine_zone")then
local ok,z=pcall(cH.machine_zone,name)if ok and type(z)=="table"and aq(z)then return z end
end
return nil
end
local function aU(row)
local dd=OF.palace
if Z.hall==nil then
Z.hall=OF.util.asks(dd,"places")and OF.util.asks(dd,"here")and dd.here()or false
end
if not Z.hall then return nil end
local list=Z.places[row.kind]if list==nil then
list=dd.places(row.kind)Z.places[row.kind]=list
end
local k=row.k
if k==nil then
k=tonumber(string.match(row.key,"%d+"))or 0
row.k=k
end
return list[k]end
local function X(cI)return floor(cI/360*0x10000+0.5)%0x10000 end
G.s16yaw=X
function G.spot(n)
local kept=Z.spots[n]if kept~=nil then return kept or nil end
local row=G.SPOTS[n]
local a0=row~=nil and G.KINDS[row.kind]or nil
if a0==nil then Z.spots[n]=false return nil end
local aG=aU(row)if aG~=nil then
local out={n=n,x=aG.x,y=aG.y,z=aG.z,yaw=X(aG.yaw or 0),def=a0,row=row}Z.spots[n]=out
return out
end
local cJ=OF.coinpalace
if OF.util.asks(cJ,"machine_spot")then
local ok,s=pcall(cJ.machine_spot,row.key)if ok and type(s)=="table"then
if not aq(s)then Z.spots[n]=false return nil end
local out={n=n,x=s.x,y=s.y,z=s.z,yaw=X(s.yaw or 0),def=a0,row=row}Z.spots[n]=out
return out
end
end
local ab=Z.zones[row.zone]if ab==nil then
ab=G.zone(row.zone)or false
Z.zones[row.zone]=ab
end
if ab then
local a=(ab.yaw or 0)*pi/180
local c,s=b8(a),b7(a)
local out={n=n,x=ab.x+row.dx*c+row.dz*s,y=ab.y,z=ab.z-row.dx*s+row.dz*c,yaw=X((ab.yaw or 0)+(row.yaw or 0)),def=a0,row=row}Z.spots[n]=out
return out
end
local o=aF()
local k=tonumber(string.match(row.key,"%d+"))
local t=o~=nil and G.PLATE[row.kind]~=nil and G.PLATE[row.kind][k]or nil
if t==nil then Z.spots[n]=false return nil end
local out={n=n,x=o.x+t[1],y=o.y,z=o.z+t[2],yaw=X(t[3]),def=a0,row=row,plate=true}Z.spots[n]=out
return out
end
function G.forget_places()Z.zones,Z.spots,Z.places,Z.hall={},{},{},nil
U=nil
end
function G.to_world(bS,lx,ly,lz)
local a=bS.yaw*pi/0x8000
local c,s=b8(a),b7(a)return bS.x+lx*c+lz*s,bS.y+ly,bS.z-lx*s+lz*c
end
function G.seat_front(cp,cq)
local st=cp.def.seats[cq]if st==nil then return nil end
local x,y,z=G.to_world(cp,st[1],0,st[2])return x,y,z,(cp.yaw+X(st[3]or 180))%0x10000
end
local ag,aV={},-1
function G.occupancy()
local f=J()if f==aV then return ag end
aV=f
ag={}if G.ACTS==nil then return ag end
local me=O()for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and G.ACTS[OF.act.of(m)or 0]~=nil then
if(i==0 or(me~=nil and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex))and G.dropped[np.globalIndex or-1]~="m"..tostring(floor(m.actionArg or 0))then
local n,br=G.from_arg(m.actionArg)ag[n]=ag[n]or{}
local was=ag[n][br]if was==nil or(gNetworkPlayers[was].globalIndex or 99)>(np.globalIndex or 99)then
ag[n][br]=i
end
end
end
end
if OF.util.is_host()then
for i=1,(MAX_PLAYERS or 16)-1 do
local bs=gNetworkPlayers[i]if bs~=nil and bs.connected and me~=nil
and(bs.currLevelNum~=me.currLevelNum or bs.currAreaIndex~=me.currAreaIndex)then
local n,bt=G.station_of(i)if n~=nil then
ag[n]=ag[n]or{}
local was=ag[n][bt]if was==nil or(gNetworkPlayers[was].globalIndex or 99)>(bs.globalIndex or 99)then ag[n][bt]=i end
end
end
end
end
return ag
end
function G.player_at(n,cr)
local o=G.occupancy()[n]return o~=nil and o[cr]or nil
end
G.MODEL={}
function G.model(geo)if geo==nil then return nil end
if G.MODEL[geo]==nil then G.MODEL[geo]=at_load("smlua_model_util_get_id",geo)or false end
return G.MODEL[geo]or nil
end
local function ad(o)return o==nil or o.activeFlags==0 end
G.gone=ad
function G.drop(o)if o~=nil then OF.util.drop_own(o)end end
G.SOLID_NEAR=1000
local function a1(o)if o==nil then return end
OF.util.optional("obj_scale",nil,o,1/G.K)o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=9000
o.oCollisionDistance=900
end
G.BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,a1,nil,"of coin machine")
function G.body_col(o)
local row=o~=nil and G.SPOTS[o.oBehParams or 0]or nil
local b9=row~=nil and G.KINDS[row.kind]or nil
return b9~=nil and b9.col or nil
end
if G.BHV~=nil and type(OF.cabinet)=="table"and type(OF.cabinet.solid_kind)=="function"then
OF.cabinet.solid_kind(G.BHV,G.SOLID_NEAR,G.body_col,nil,1/G.K)end
function G.piece(geo,x,y,z,k)
local id=type(geo)=="number"and geo or G.model(geo)if id==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,id,x,y,z,nil)if o~=nil then
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=0,0,0
o.oDrawingDistance=6000
OF.util.optional("obj_scale",nil,o,(k or 1)/G.K)end
return o
end
function G.place(o,cK,di,dj,dl,yaw,bT,cs)if ad(o)then return end
o.oPosX,o.oPosY,o.oPosZ=G.to_world(cK,di,dj,dl)o.oFaceAngleYaw=floor(cK.yaw+(yaw or 0))%0x10000
o.oFaceAnglePitch=floor(bT or 0)%0x10000
o.oFaceAngleRoll=floor(cs or 0)%0x10000
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,o.header.gfx.angle,o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll)end
end
function G.show(o,k)if ad(o)then return end
OF.util.optional("obj_scale",nil,o,(k or 1)/G.K)end
function G.hide(o)if ad(o)then return end
OF.util.optional("obj_scale",nil,o,0.0001)end
local W={m={},detailed=0}G.W=W
local function aN()
local s=gLakituState
if s~=nil and s.pos~=nil then return s.pos.x,s.pos.y,s.pos.z end
local m=gMarioStates[0]if m~=nil then return m.pos.x,m.pos.y,m.pos.z end
return 0,0,0
end
G.cam_pos=aN
local function ba(sp)
local bu=sp.def
local id=G.model(bu.body)if id==nil or G.BHV==nil then return nil end
local o=OF.util.optional("spawn_non_sync_object",nil,G.BHV,id,sp.x,sp.y,sp.z,nil)if o==nil then return nil end
OF.util.own(o,G.BHV)o.oFaceAngleYaw,o.oMoveAngleYaw=sp.yaw,sp.yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
o.oBehParams=sp.n
OF.util.optional("obj_scale",nil,o,1/G.K)if bu.col~=nil then o.collisionData=at_load("smlua_collision_util_get",bu.col)end
if OF.util.asks(OF.cabinet,"solid_dirty")then OF.cabinet.solid_dirty()end
return o
end
local av=false
local function aH()if av then return end
local dT=OF.palace
if not OF.util.asks(dT,"placer")then return end
av=true
for _,key in ipairs(G.KIND_LIST)do pcall(dT.placer,key,function(row)return nil end)end
end
G.LOOK_EVERY=10
W.lit,W.keep,W.lookAt,W.litBy,W.litBusy={},{},-100,{},{}
function G.look_round(f)
local dm,dn,dp=aN()
local want,bj,bw={},{},nil
local kept=Z.spots
for n=1,#G.SPOTS do
local P=kept[n]if P==nil then P=G.spot(n)elseif P==false then P=nil end
local w=W.m[n]if P==nil then
if w~=nil then G.clear_machine(n)end
else
if w==nil then
w={sp=P}W.m[n]=w
end
local moved=w.sp~=P
w.sp=P
if ad(w.body)then
w.body=ba(P)elseif moved and OF.util.owns(w.body)and(w.body.oPosX~=P.x or w.body.oPosZ~=P.z)then
w.body.oPosX,w.body.oPosY,w.body.oPosZ=P.x,P.y,P.z
w.body.oFaceAngleYaw=P.yaw
if OF.util.asks(OF.cabinet,"solid_dirty")then OF.cabinet.solid_dirty()end
end
local dx,dy,dz=P.x-dm,P.y-dn,P.z-dp
local d=ck(dx*dx+dy*dy+dz*dz)w.dist=d
if d<(w.parts~=nil and G.DETAIL_OFF or G.DETAIL_ON)then want[#want+1]=w end
if P.def.sounds~=nil and OF.util.asks(OF.cabinet,"prefetch")then
OF.cabinet.prefetch(P.def.sounds)end
local ca=P.def
if ca.lights~=nil and d<G.LIGHT_ON then
if ad(w.lights)then
w.lights=G.piece(ca.lights[1],P.x,P.y,P.z)G.place(w.lights,P,0,0,0)w.phase=nil
end
bj[#bj+1]=w
bw=bw or G.occupancy()w.busy=bw[n]~=nil
elseif not ad(w.lights)then
G.drop(w.lights)w.lights=nil
end
end
end
table.sort(want,function(a,b)return a.dist<b.dist end)
local keep={}for k=1,min(#want,G.DETAIL_MOST)do keep[want[k].sp.n]=want[k]end
for n,w in pairs(W.m)do
if keep[n]==nil and w.parts~=nil then
local bx=w.sp~=nil and w.sp.def or nil
if bx~=nil and type(bx.unparts)=="function"then bx.unparts(w.parts)end
w.parts,w.idleDrawn=nil,nil
end
end
local by,bb={},{}for _,w in ipairs(bj)do
if w.busy then
G.bulbs(w,f,5)bb[#bb+1]=w
else
G.bulbs_still(w)end
end
W.lit,W.keep,W.litBy,W.litBusy=bj,keep,by,bb
end
function G.bulbs_still(w)if w.phase~=1 and not ad(w.lights)then
w.phase=1
local id=G.model(w.sp.def.lights[1])if id~=nil then OF.util.optional("obj_set_model_extended",nil,w.lights,id)end
end
end
function G.bulbs(w,f,every)
local phase=floor((f+w.sp.n*3)/every)%2+1
if phase~=w.phase and not ad(w.lights)then
w.phase=phase
local id=G.model(w.sp.def.lights[phase])if id~=nil then OF.util.optional("obj_set_model_extended",nil,w.lights,id)end
end
end
function G.world_frame()aH()
local f=J()if(f-Z.at>=60 or f<Z.at)and Z.hall~=true then
Z.at=f
G.forget_places()end
local a2=false
if f-W.lookAt>=G.LOOK_EVERY or f<W.lookAt then
W.lookAt=f
G.look_round(f)a2=true
end
local a3=W.litBy[(-f)%12]if a3~=nil then
for _,w in ipairs(a3)do G.bulbs(w,f,12)end
end
for _,w in ipairs(W.litBusy)do
if(f+w.sp.n*3)%5==0 then G.bulbs(w,f,5)end
end
local bz=nil
for n,w in pairs(W.keep)do
local aB=w.sp~=nil and w.sp.def or nil
local aW=false
if aB~=nil and aB.still_at_rest then
bz=bz or G.occupancy()aW=bz[n]==nil
end
if aB~=nil and W.m[n]==w and not(aW and w.idleDrawn and not a2 and w.parts~=nil)then
w.idleDrawn=aW
if w.parts==nil and type(aB.parts)=="function"then w.parts=aB.parts(w.sp)or{}end
if w.parts~=nil and type(aB.draw)=="function"then
local ok,cL=pcall(aB.draw,w.sp,w.parts,f)if not ok and OF.record_fault~=nil then OF.record_fault("machines draw "..aB.key,tostring(cL))end
end
end
end
end
function G.clear_machine(n)
local w=W.m[n]if w==nil then return end
G.drop(w.body)G.drop(w.lights)if w.parts~=nil and w.sp~=nil and type(w.sp.def.unparts)=="function"then w.sp.def.unparts(w.parts)end
W.m[n]=nil
end
function G.forget_world()for n in pairs(W.m)do G.clear_machine(n)end
W.m,W.lit,W.keep,W.lookAt,W.litBy,W.litBusy={},{},{},-100,{},{}end
function G.parts_of(n)
local w=W.m[n]return w~=nil and w.parts or nil
end
function G.sound(ct,name,dq,dr,dt)
local bA=ct~=nil and ct.def or nil
local row=bA~=nil and bA.sounds~=nil and bA.sounds[name]or nil
if row==nil or not OF.util.asks(OF.cabinet,"play_at")then return false end
local x,y,z=G.to_world(ct,dq or 0,dr or 100,dt or 0)return OF.cabinet.play_at(row,x,y,z)end
local me=nil
G.me=function()return me end
function G.audit_me(t)me=t
G.auditing=t~=nil
end
local function bd()
local de=OF.groups
return de~=nil and type(de.mine)=="function"and de.mine()~=de.FREE
end
function G.station_in_reach(m)if m==nil or me~=nil or bd()then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if OF.util.action_group(m.action or 0)==OF.util.action_group(ACT_GROUP_AUTOMATIC or 0)then return nil end
if m.heldObj~=nil then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
local best,aI,cM=nil,nil,G.REACH*G.REACH
for n,w in pairs(W.m)do
local bp=w.sp
if bp~=nil and aZ(bp.x-m.pos.x)<700 and aZ(bp.z-m.pos.z)<700 then
for bf=1,#bp.def.seats do
local cN,du,dv=G.seat_front(bp,bf)if cN~=nil and aZ(m.pos.y-du)<120 and G.player_at(n,bf)==nil then
local d=(m.pos.x-cN)^2+(m.pos.z-dv)^2
if d<cM then best,aI,cM=bp,bf,d end
end
end
end
end
return best,aI
end
G.protected=false
function G.protect(on)if on==G.protected then return end
G.protected=on
local C=OF.cabinet
if on and OF.util.asks(C,"hold")then
pcall(C.hold,0,"machine")elseif not on and OF.util.asks(C,"release")then
pcall(C.release,0,"machine")end
end
function G.start(m,bU,bB)
local a4=bU.def
if a4.act==nil then return false end
me={n=bU.n,seat=bB,sp=bU,def=a4,from={x=m.pos.x,z=m.pos.z},ease=0,lastPress=J(),startAt=J(),stick={x=0,y=0}}set_mario_action(m,a4.act,G.arg_of(bU.n,bB))G.protect(true)if type(a4.start)=="function"then a4.start(me)end
return true
end
function G.stop(m,why)if me==nil then return false end
local was=me
me=nil
if type(was.def.stop)=="function"then pcall(was.def.stop,was,why)end
G.cam_release()G.protect(false)if m~=nil and OF.act.of(m)==was.def.act then
local x,y,z,face=G.seat_front(was.sp,was.seat)if x~=nil then m.pos.x,m.pos.z=x,z end
local C=OF.cabinet
if OF.util.asks(C,"let")then
C.let(set_mario_action,m,ACT_IDLE or 0x0C400201,0)else
set_mario_action(m,ACT_IDLE or 0x0C400201,0)end
end
if why=="idle"and OF.util.asks(OF.notify,"show")then
OF.notify.show("A minute without a press - you stepped off the machine","info")end
return true
end
local bV={"A_BUTTON","B_BUTTON","L_TRIG","R_TRIG","Z_TRIG","X_BUTTON","U_CBUTTONS","D_CBUTTONS","L_CBUTTONS","R_CBUTTONS"}
function G.playing()return me~=nil end
function G.leave(why)if me==nil then return false end
return G.stop(gMarioStates[0],why or"unstick")end
function G.mario_frame(m)if m==nil or m.playerIndex~=0 or G.auditing then return false end
local c=m.controller
if c==nil then return false end
local aX=Y_BUTTON or 0x0080
if me==nil then
if not OF.util.has_flag(c.buttonPressed or 0,aX)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local cO,cu=G.station_in_reach(m)if cO==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,aX)end
return G.start(m,cO,cu)end
if OF.act.of(m)~=me.def.act then
local was=me
me=nil
if type(was.def.stop)=="function"then pcall(was.def.stop,was,"taken")end
G.cam_release()G.protect(false)return false
end
local bW=G.spot(me.n)if bW==nil then return G.stop(m,"gone")end
me.sp=bW
local a5=G.player_at(me.n,me.seat)if a5~=nil and a5~=0 then return G.stop(m,"taken")end
local ay=c.buttonPressed or 0
if OF.util.has_flag(ay,aX)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aX)end
return G.stop(m,"y")end
local f=J()if ay~=0 or aZ((c.stickX or 0)-me.stick.x)>12 or aZ((c.stickY or 0)-me.stick.y)>12 then
me.lastPress=f
end
if G.IDLE>0 and f-me.lastPress>G.IDLE then return G.stop(m,"idle")end
local bk={stickX=c.stickX or 0,stickY=c.stickY or 0,pressed=ay,down=c.buttonDown or 0}me.stick.x,me.stick.y=bk.stickX,bk.stickY
me.inp=bk
if type(me.def.frame)=="function"then
local ok,cP=pcall(me.def.frame,m,me,bk)if not ok and OF.record_fault~=nil then OF.record_fault("machines play "..me.def.key,tostring(cP))end
end
if me==nil then return true end
local cQ,dw,fz,face=G.seat_front(bW,me.seat)if type(me.def.stand)=="function"then
local ok,sx,sz,bX=pcall(me.def.stand,m,bW,me.seat)if ok and sx~=nil then cQ,fz,face=sx,sz,bX end
end
me.ease=min(1,me.ease+0.2)m.pos.x=me.from.x+(cQ-me.from.x)*me.ease
m.pos.z=me.from.z+(fz-me.from.z)*me.ease
m.pos.y=dw
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
m.actionArg=G.arg_of(me.n,me.seat)if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"take")then
for _,name in ipairs(bV)do
local b=_G[name]if b~=nil then OF.input.take(m,b)end
end
end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
c.stickX,c.stickY,c.stickMag=0,0,0
return true
end
function G.act_frame(m)if m==nil then return 0 end
local ak=G.ACTS~=nil and G.ACTS[OF.act.of(m)or 0]or nil
local n,bg=G.from_arg(m.actionArg)
local bC=G.spot(n)if m.playerIndex~=0 and bC~=nil then
local fx,dA,cR,face=G.seat_front(bC,bg)if fx~=nil and ak~=nil and type(ak.stand)=="function"then
local ok,cS,dB,bY=pcall(ak.stand,m,bC,bg)if ok and cS~=nil then fx,cR,face=cS,dB,bY end
end
if fx~=nil then
m.pos.x,m.pos.y,m.pos.z=fx,dA,cR
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
local bD=nil
if ak~=nil and type(ak.pose)=="function"and bC~=nil then bD=ak.pose(m,bC,bg)end
OF.util.optional("set_mario_animation",nil,m,bD or CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local aC=o.header.gfx
aC.pos.x,aC.pos.y,aC.pos.z=m.pos.x,m.pos.y,m.pos.z
aC.angle.x,aC.angle.y,aC.angle.z=0,m.faceAngle.y,0
if m.playerIndex==0 and me~=nil and ak~=nil and me.def==ak and type(ak.hide_self)=="function"then
local ok,hide=pcall(ak.hide_self,me)if ok and hide then aC.node.flags=OF.util.add_flag(aC.node.flags or 0,GRAPH_RENDER_INVISIBLE or 16)end
end
end
return 0
end
function G.geometry_allowed(m)if m==nil or G.ACTS==nil then return nil end
if G.ACTS[OF.act.of(m)or 0]~=nil then return false end
return nil
end
at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)
local aw={lent=false,at=nil}G.CAM=aw
local function az(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function G.cam_release()if aw.lent then
aw.lent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam("machines")end
end
if aw.at~=nil then
aw.at=nil
OF.util.optional("skip_camera_interpolation",nil)end
end
function G.cam_hold(px,py,pz,cT,fy,cU,k)
local s=gLakituState
if s==nil or s.pos==nil then return false end
if not aw.lent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam("machines")aw.lent=true
end
local at=aw.at
if at==nil then
at={px=px,py=py,pz=pz,fx=cT,fy=fy,fz=cU}aw.at=at
OF.util.optional("skip_camera_interpolation",nil)else
k=k or 0.18
at.px,at.py,at.pz=at.px+(px-at.px)*k,at.py+(py-at.py)*k,at.pz+(pz-at.pz)*k
at.fx,at.fy,at.fz=at.fx+(cT-at.fx)*k,at.fy+(fy-at.fy)*k,at.fz+(cU-at.fz)*k
end
az(s.pos,at.px,at.py,at.pz);az(s.curPos,at.px,at.py,at.pz);az(s.goalPos,at.px,at.py,at.pz)az(s.focus,at.fx,at.fy,at.fz);az(s.curFocus,at.fx,at.fy,at.fz);az(s.goalFocus,at.fx,at.fy,at.fz)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
return true
end
function G.camera_frame()if me==nil or type(me.def.camera)~="function"then return false end
local ok,cV,py,dC,dD,dE,dF,k=pcall(me.def.camera,me)if not ok or cV==nil then return false end
return G.cam_hold(cV,py,dC,dD,dE,dF,k)end
function G.anyone_near(cW)
local bE=O()for i=1,(MAX_PLAYERS or 16)-1 do
local bZ,m=gNetworkPlayers[i],gMarioStates[i]if bZ~=nil and bZ.connected and m~=nil and bE~=nil and bZ.currLevelNum==bE.currLevelNum
and bZ.currAreaIndex==bE.currAreaIndex then
if(m.pos.x-cW.x)^2+(m.pos.z-cW.z)^2<G.NEAR*G.NEAR then return true end
end
end
return false
end
function G.stream(d,sn,force)if me==nil then return false end
if not force and not G.anyone_near(me.sp)then return false end
local data={ofp=G.PACKET_STREAM,n=me.n,s=me.seat,from=N(),d=d or"-",sn=sn,t=J()%1000000}data.c=floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)%10000
if J()%G.CLOCK.every==0 then data.k=G.clock_report()end
if OF.util.asks(OF.util,"send_area_unreliable")then return OF.util.send_area_unreliable(data)end
return false
end
G.views={}
function G.hear_stream(data)
local li=OF.util.local_from_global(data.from)if li==nil or li==0 then return end
local m=gMarioStates[li]
local n,bh=floor(data.n),floor(data.s)if m==nil or G.ACTS==nil or G.ACTS[OF.act.of(m)or 0]==nil then return end
local an,b_=G.from_arg(m.actionArg)if an~=n or b_~=bh then return end
if G.dropped[floor(tonumber(data.from)or-1)]~=nil then return end
local b0=G.spot(n)if b0==nil then return end
G.views[n]=G.views[n]or{}G.views[n][bh]={d=data.d,at=J(),who=li,t=data.t}G.clock_heard(li,data.c,data.k)if type(b0.def.hear)=="function"then pcall(b0.def.hear,b0,bh,li,data.d,data.sn,data.t)end
end
G.TRACK={delayMin=2,delayMax=5,reach=6,ease=0.7,snap=1e9}G.tracks={}
function G.track_put(key,t,x,y,z,yaw)
local cD=OF.rides
if cD==nil or type(cD.smooth_take)~="function"then
G.tracks[key]={raw={x,y,z,yaw or 0}}return
end
if cD.SMOOTH~=nil and cD.SMOOTH.machine==nil then cD.SMOOTH.machine=G.TRACK end
local now=J()
local S=G.tracks[key]if S==nil or S.snaps==nil then
S={cls="machine",snaps={},offs={},gaps={},ex=0,ey=0,ez=0}G.tracks[key]=S
end
S.heardAt=now
S.raw={x,y,z,yaw or 0}
local tt=floor(tonumber(t)or now)
local aJ=S.snaps[#S.snaps]if cD.smooth_take(S,now,tt,x,y,z,0,floor(yaw or 0),0,true)and(aJ==nil or tt>aJ.t)then
local A=S.arr or{}if aJ==nil then A={}end
A[#A+1]={t=tt,at=now}while#A>G.TRACK_ARRIVALS do table.remove(A,1)end
S.arr=A
end
end
G.TRACK_ARRIVALS=16
function G.track_clock(S,now)
local min,a6,cX,floor=math.min,math.max,math.abs,math.floor
local A=S.arr
if A==nil or#A==0 then return nil end
local b1,an=A[1],A[#A]
local rate=S.rate or 1
if#A>=4 and an.at-b1.at>=12 and an.t>b1.t then
local cb=min(4,a6(0.25,(an.t-b1.t)/(an.at-b1.at)))rate=S.rate==nil and cb or rate+(cb-rate)*0.1
S.rate=rate
end
local ah=-math.huge
local aA={}for i,a in ipairs(A)do
local p=a.t+(now-a.at)*rate
if p>ah then ah=p end
if i>1 then aA[#aA+1]=a.t-A[i-1].t end
end
table.sort(aA)
local cc=#aA>0 and aA[a6(1,floor(#aA*0.9+0.5))]or 3
local late=0
for _,a in ipairs(A)do
local p=a.t+(now-a.at)*rate
if ah-p>late then late=ah-p end
end
local bl=a6(G.TRACK.delayMin,min(G.TRACK.delayMax+3,cc+min(late,4)))S.delayS=S.delayS==nil and bl or S.delayS+(bl-S.delayS)*0.05
local want=ah-S.delayS
if S.rt==nil or cX(want-S.rt)>4*a6(cc,3)then
S.rt=want
else
local d=(want-S.rt)*0.06
local cd=0.15*rate
S.rt=S.rt+rate+a6(-cd,min(cd,d))end
return S.rt
end
function G.track_at(key)
local S=G.tracks[key]if S==nil then return nil end
local dU=OF.rides
if S.snaps==nil or dU==nil then return S.raw[1],S.raw[2],S.raw[3],S.raw[4]end
local now=J()if S.drawnAt~=now then
S.drawnAt=now
local rt=G.track_clock(S,now)
local x,y,z,_,yaw=dU.smooth_out(S,rt)if x~=nil then S.out={x,y,z,yaw}end
end
local o=S.out or S.raw
return o[1],o[2],o[3],o[4]end
function G.track_drop(key)G.tracks[key]=nil end
G.AREA_LEAST={n=16,keep=900}G.areaLeast={}
function G.area_sent(cY,from)
local c=tonumber(cY)if c==nil then return nil end
local area=floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
local bF=(area-c+5000)%10000-5000
local L=G.areaLeast
if L.area~=nil and(area<L.area or area-L.area>1800)then
L={}G.areaLeast=L
end
L.area=area
local now=J()
local who=from or"?"
local list=L[who]or{}L[who]=list
list[#list+1]={age=bF,at=now}while#list>G.AREA_LEAST.n or now-list[1].at>G.AREA_LEAST.keep do table.remove(list,1)end
local least=bF
for _,e in ipairs(list)do if e.age<least then least=e.age end end
return area-(bF-least)end
G.CLOCK={n=24,keep=900,every=10}G.clocks={peers={}}
local function ax(area,c)return(area-c+5000)%10000-5000 end
function G.clock_heard(cv,c,k)
local cZ=tonumber(c)if cv==nil then return end
local area=floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
local C=G.clocks
if C.area~=nil and(area<C.area or area-C.area>1800)then C={peers={}}G.clocks=C end
C.area=area
local now=J()
local df=C.peers[cv]or{ages={}}C.peers[cv]=df
if cZ~=nil then
local A=df.ages
A[#A+1]={age=ax(area,floor(cZ)),at=now}while#A>G.CLOCK.n or now-A[1].at>G.CLOCK.keep do table.remove(A,1)end
end
if type(k)=="string"then
local mine=N()for g,a in string.gmatch(k,"(%d+):(%-?%d+)")do
if tonumber(g)==mine then df.theirs,df.theirsAt=tonumber(a),now end
end
end
end
function G.clock_least(dG)
local dH=G.clocks.peers[dG]if dH==nil or#dH.ages==0 then return nil end
local least=math.huge
for _,e in ipairs(dH.ages)do if e.age<least then least=e.age end end
return least
end
function G.clock_offset(c_)
local dg=G.clocks.peers[c_]
local a=G.clock_least(c_)if dg==nil or a==nil or dg.theirs==nil or J()-(dg.theirsAt or 0)>G.CLOCK.keep then return nil end
return(a-dg.theirs)/2
end
function G.clock_report()
local parts={}for c0,_ in pairs(G.clocks.peers)do
local a=G.clock_least(c0)
local cw=gNetworkPlayers[c0]if a~=nil and cw~=nil and cw.connected then parts[#parts+1]=string.format("%d:%d",cw.globalIndex,a)end
end
table.sort(parts)return#parts>0 and table.concat(parts,",")or nil
end
function G.area_lag(c1,from)
local c=tonumber(c1)if c==nil then return 0 end
local area=floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
local off=G.clock_offset(from)if off==nil then return(area-c)%10000 end
return floor(ax(area,c)-off+0.5)end
function G.gauss(name)
local dI=OF.rng
local function u()if dI~=nil and type(dI.int)=="function"then return(dI.int(name,1,100000)-0.5)/100000 end
return math.random()end
return math.sqrt(-2*math.log(u()))*math.cos(2*math.pi*u())end
function G.track_tidy()
local now=J()for key,S in pairs(G.tracks)do
if S.heardAt~=nil and now-S.heardAt>1800 then G.tracks[key]=nil end
end
end
function G.view(n,bG)
local v=G.views[n]~=nil and G.views[n][bG]or nil
if v==nil or J()-v.at>45 then return nil end
if G.player_at(n,bG)~=v.who then return nil end
return v
end
G.LIVE_EVERY=0.5
G.LIVE_QUIET=5
G.LIVE_STALL=0.5
G.LIVE_SCAN=0.1
G.PACKET_LIVE,G.PACKET_DROP="mcL","mcD"G.live={}G.dropped={}
local function ai()return OF.util.wall_s()end
G.wall=ai
local function a7(cx)
local bH=O()return cx~=nil and bH~=nil and cx.currLevelNum==bH.currLevelNum and cx.currAreaIndex==bH.currAreaIndex
end
function G.where()
local Pl=OF.palace
if not(OF.util.asks(Pl,"here")and Pl.here())then return"-"end
if me~=nil then return"m"..G.arg_of(me.n,me.seat)end
local C=OF.cabinet
local cm=OF.util.asks(C,"me")and C.me()or nil
if cm~=nil and cm.def~=nil and cm.id~=nil then return"c"..tostring(cm.def.key)..":"..tostring(cm.id)end
local PB=OF.pinball
local pm=OF.util.asks(PB,"me")and PB.me()or nil
if pm~=nil and pm.id~=nil then return"p"..tostring(pm.id)end
local RL=OF.reels
local rm=OF.util.asks(RL,"me")and RL.me()or nil
if rm~=nil and rm.n~=nil then return"r"..tostring(rm.n)end
local c2=OF.ttcore
local tn=c2~=nil and c2.S~=nil and c2.S.seated or nil
if tn~=nil and OF.util.asks(c2,"venue_of")then
local v=c2.venue_of(tn)if v~=nil and v.key=="palace"then return"t"..tostring(tn)end
end
return"-"end
function G.station_of(i)
local m,b2=gMarioStates[i],gNetworkPlayers[i]if m==nil or b2==nil or not b2.connected then return nil end
local gi=b2.globalIndex or-1
if i~=0 and OF.util.is_host()and not a7(b2)then
local L=G.live[gi]if L==nil or L.dropped~=nil or ai()-L.at>G.LIVE_QUIET or string.sub(L.w,1,1)~="m"then return nil end
local arg=tonumber(string.sub(L.w,2))if arg==nil then return nil end
return G.from_arg(arg)end
if G.ACTS==nil or G.ACTS[OF.act.of(m)or 0]==nil then return nil end
if G.dropped[gi]=="m"..tostring(floor(m.actionArg or 0))then return nil end
return G.from_arg(m.actionArg)end
function G.is_dropped(i,w)
local c3=gNetworkPlayers[i]return c3~=nil and w~=nil and G.dropped[c3.globalIndex or-1]==w
end
local R={q=0,w="-",at=-100}G.LIVE=R
function G.live_frame()if OF.util.is_host()then return G.host_live_frame()end
local t=ai()
local ce=t-R.at>=G.LIVE_EVERY
if J()%5~=0 and not ce then return end
local w=G.where()if w==R.w and(w=="-"or not ce)then return end
local changed=w~=R.w
R.q,R.w,R.at=R.q+1,w,t
OF.util.send_to_host({ofp=G.PACKET_LIVE,w=w,q=R.q},not changed)end
function G.host_live(g,w,q)if g==nil or w==nil then return end
local L=G.live[g]if L~=nil and q~=nil and L.q~=nil and q<=L.q then return end
if L==nil then L={}G.live[g]=L end
local t=ai()L.q,L.at=q,t
if L.dropped~=nil then
if w==L.dropped then
if t-(L.toldAt or-100)>1 then
L.toldAt=t
G.send_drop(g,L.dropped,true)end
L.w=w
return
end
L.dropped=nil
G.send_drop(g,"-")end
L.w=w
end
local aj={at=nil,last=nil}G.LIVE_SCAN_AT=aj
function G.host_live_frame()
local t=ai()
local cf=aj.last~=nil and t-aj.last-G.LIVE_STALL or 0
aj.last=t
if cf>0 then
for _,L in pairs(G.live)do
if L.at~=nil then L.at=L.at+cf end
end
end
if aj.at~=nil and t>=aj.at and t-aj.at<G.LIVE_SCAN then return end
aj.at=t
for g,L in pairs(G.live)do
local cy=OF.util.local_from_global(g)if cy==nil or cy==0 or not gNetworkPlayers[cy].connected then
G.live[g]=nil
elseif L.dropped==nil and L.w~="-"and t-L.at>G.LIVE_QUIET then
L.dropped=L.w
G.send_drop(g,L.w)end
end
end
function G.send_drop(g,w,only)if not OF.util.is_host()then return false end
local data={ofp=G.PACKET_DROP,g=g,w=w}if only then
local cz=OF.util.local_from_global(g)if cz~=nil and cz>0 then OF.util.send_to_player(cz,data)end
return true
end
if OF.util.asks(OF.util,"send_all_stamped")then OF.util.send_all_stamped(data)end
G.hear_drop(data)return true
end
function G.hear_drop(data)
local g,w=floor(tonumber(data.g)or-1),tostring(data.w or"-")if g<0 then return end
if w=="-"then
G.dropped[g]=nil
if g==N()then R.told=nil end
return
end
G.dropped[g]=w
if OF.util.is_host()then
local p,rest=string.sub(w,1,1),tonumber(string.sub(w,2))if p=="r"and OF.util.asks(OF.reels,"host_drop")then pcall(OF.reels.host_drop,g,rest)end
if p=="t"and OF.util.asks(OF.ttcore,"host_drop")then pcall(OF.ttcore.host_drop,g,rest)end
end
if g==N()and g~=0 then G.drop_me(w)end
end
function G.drop_me(w)if G.where()~=w then return false end
local m=gMarioStates[0]
local p=string.sub(w,1,1)if p=="m"then G.stop(m,"dropped")elseif p=="c"and OF.util.asks(OF.cabinet,"stop")then OF.cabinet.stop(m,"dropped")elseif p=="p"and OF.util.asks(OF.pinball,"stop")then OF.pinball.stop(m,"dropped")elseif p=="r"and OF.util.asks(OF.reels,"stop")then OF.reels.stop(m,"dropped")end
if R.told~=w and OF.util.asks(OF.notify,"show")then
R.told=w
OF.notify.show("No word from you for five seconds - your seat was freed","info",5)end
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_LIVE,{fields={w="str",q="int"}},function(data)if not OF.util.is_host()then return end
local _,aK=OF.util.asked_by(data)if aK==nil or aK==0 then return end
G.host_live(aK,string.sub(tostring(data.w or"-"),1,40),floor(tonumber(data.q)or 0))end)
OF.packet_kind(G.PACKET_DROP,{fields={g="gi",w="str"}},function(data)if not OF.util.from_host(data)then return end
G.hear_drop(data)end)end
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
local c4=m~=nil and gNetworkPlayers[m.playerIndex]or nil
local g=c4~=nil and c4.globalIndex or nil
if g~=nil then G.dropped[g],G.live[g]=nil,nil end
end)if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_STREAM,{fields={n="int",s="int",from="gi",d="str",sn="int?",t="int?",c="int?",k="str?"}},G.hear_stream)end
function G.ask(bI,a,b)if me==nil then return false end
local g=N()if OF.util.is_host()then
OF.util.report(G.host_ask(g,me.n,me.seat,bI,a,b))return true
end
OF.util.send_to_host({ofp=G.PACKET_ASK,g=g,n=me.n,s=me.seat,v=bI,a=a,b=b})return true
end
function G.host_ask(g,n,bJ,cA,a,b)if not OF.util.is_host()then return false end
local b3=OF.util.local_from_global(g)
local m=b3~=nil and gMarioStates[b3]or nil
local row=G.SPOTS[n]
local bn=row~=nil and G.KINDS[row.kind]or nil
if m==nil or bn==nil then return false end
local an,b4=G.station_of(b3)if an~=n or b4~=bJ then return false end
if type(bn.host_ask)~="function"then return false end
local ok,bK=pcall(bn.host_ask,g,b3,n,bJ,cA,tonumber(a)or 0,tonumber(b)or 0)if not ok and OF.record_fault~=nil then OF.record_fault("machines host "..bn.key,tostring(bK))end
return ok and bK
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_ASK,{fields={g="gi",n="int",s="int",v="str",a="int?",b="int?"}},
function(data)if not OF.util.is_host()then return end
local _,aL=OF.util.asked_by(data)if aL==nil or aL~=data.g then return end
if data.n<1 or data.n>#G.SPOTS or data.s<1 or data.s>4 then return end
G.host_ask(aL,data.n,data.s,data.v,data.a,data.b)end)end
function G.tell(g,n,cB,a,b,c)if not OF.util.is_host()then return false end
local data={ofp=G.PACKET_TELL,n=n,v=cB,a=a,b=b,c=c}if g==N()then
G.hear_tell(data)return true
end
local c5=OF.util.local_from_global(g)if c5==nil or not OF.util.asks(OF.util,"send_to_player")then return false end
return OF.util.send_to_player(c5,data)end
function G.hear_tell(data)
local row=G.SPOTS[data.n or 0]
local bL=row~=nil and G.KINDS[row.kind]or nil
if bL==nil or type(bL.tell)~="function"then return end
pcall(bL.tell,data.n,data.v,data.a or 0,data.b or 0,data.c)end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_TELL,{fields={n="int",v="str",a="int?",b="int?",c="str?"}},
function(data)if not OF.util.from_host(data)then return end
G.hear_tell(data)end)end
function G.pay(c6,n)if not OF.util.is_host()or c6==nil or(n or 0)<=0 then return 0 end
local CP=OF.coinpurse
if OF.util.asks(CP,"grant")then
local ok,b5=pcall(CP.grant,c6,floor(n),"arcade")return ok and(tonumber(b5)or 0)or 0
end
return 0
end
G.BEST_MOST=5
G.BEST_KEY={rollball="ofMcBr"}
local bM={loaded={}}
local function aE()
local t=OF.util.optional("get_date_and_time",nil)if t==nil or type(t.year)~="number"then return 0 end
return floor(t.year)*372+floor(t.month or 0)*31+floor(t.day or 1)end
G.today=aE
local function ae(text)
local out={}for score,name in string.gmatch(text or"","(%d+):([^|]*)")do
out[#out+1]={score=tonumber(score),name=name}end
return out
end
local function al(list)
local parts={}for k=1,min(#list,G.BEST_MOST)do
parts[#parts+1]=string.format("%.0f:%s",list[k].score,list[k].name)end
return table.concat(parts,"|")end
G.parse_best=ae
function G.best(kind)
local key=G.BEST_KEY[kind]if key==nil then return{},{}end
local all=ae(gGlobalSyncTable[key])
local aO=gGlobalSyncTable[key.."D"]
local cg={}if type(aO)=="string"then
local d,rest=string.match(aO,"^(%d+)#(.*)$")if d~=nil and tonumber(d)==aE()then cg=ae(rest)end
end
return all,cg
end
function G.publish_best(key,aP,aQ)if key~="ofMcBr"then return false end
if aP~=nil then OF.util.publish("ofMcBr",aP)end
if aQ~=nil then OF.util.publish("ofMcBrD",aQ)end
return true
end
local function am(list,score,name)list[#list+1]={score=score,name=name}table.sort(list,function(a,b)return a.score>b.score end)while#list>G.BEST_MOST do table.remove(list)end
end
function G.tidy_today()
local list={}if not OF.util.is_host()then return list end
local now=aE()for _,key in pairs(G.BEST_KEY)do
local text=OF.util.stored(key.."D")
local ch=type(text)=="string"and tonumber(string.match(text,"^(%d+)#"))or nil
if ch~=nil and now>0 and ch~=now then
list[#list+1]={keys={key.."D"},at=0}end
end
return list
end
function G.best_submit(kind,c7,score)if not OF.util.is_host()then return false end
local C=OF.cabinet
if OF.util.asks(C,"best_submit")then
local ok=pcall(C.best_submit,"machine_"..kind,c7,score)if ok then return true end
end
local key=G.BEST_KEY[kind]
local c8=gNetworkPlayers[c7]if key==nil or c8==nil or score<=0 then return false end
if not bM.loaded[key]then
bM.loaded[key]=true
if gGlobalSyncTable[key]==nil and OF.util.asks(OF.util,"stored")then
local all=OF.util.stored(key)if type(all)=="string"and all~=""then G.publish_best(key,all,nil)end
local bN=OF.util.stored(key.."D")if type(bN)=="string"and bN~=""then G.publish_best(key,nil,bN)end
end
end
local name=(c8.name or"?"):gsub("[|:#;]",""):sub(1,16)
local all,ci=G.best(kind)am(all,score,name)am(ci,score,name)
local aR=al(all)
local aS=string.format("%.0f#%s",aE(),al(ci))G.publish_best(key,aR,aS)if OF.util.asks(OF.util,"store_soon")then
OF.util.store_soon(key,aR)
OF.util.store_soon(key.."D",aS)end
return true
end
function G.use_label(m)if me~=nil then return nil end
local bq,bO=G.station_in_reach(m)if bq==nil then return nil end
local dJ,dK=bq.def.seats[bO][1],bq.def.seats[bO][2]
local tx,ty,tz=G.to_world(bq,dJ*0.7,(bq.def.labelUp or 200)-150,dK*0.7)return{x=tx,y=ty,z=tz,word=bq.def.word or"Play"}end
function G.hud_begin()if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return nil end
local H=OF.hud
if H==nil or not OF.util.asks(H,"plate")or not OF.util.asks(H,"text_mid")then return nil end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=H.screen()return H,sw,sh
end
function G.top(H,you,best,b6,a8)if not OF.util.asks(H,"top_cluster")then return H.MARGIN end
local dL={you=you,leader=best,clockText=b6,clockTone=a8 or"gold"}
local ok,bottom=pcall(H.top_cluster,dL)return(ok and type(bottom)=="number"and bottom>0)and bottom or H.MARGIN+40
end
function G.line(H,dM,y,aY,strip,cC)if aY==nil or aY==""then return y end
local w=H.ink_width(aY,"body")+32
local x=floor((dM-w)/2)H.plate(x,y,w,34,{strip=strip or"accent"})H.text_mid(aY,x+16,y+17,"body",cC or"ink",255,"left")return y+34
end
function G.card(H,dN,dO,title,lines,y)
local w=H.ink_width(title,"body")for _,l in ipairs(lines)do w=cE(w,H.ink_width(l[1],"body"))end
w=w+32
local x=floor(dN-H.MARGIN-w)y=floor(y or dO*0.26)
local h=34+#lines*26+8
H.plate(x,y,w,h,{strip="gold",lit=true})H.text_mid(title,x+16,y+17,"body","gold",255,"left")for k,l in ipairs(lines)do
H.text_mid(l[1],x+16,y+17+k*26,"body",l[2]or"ink",255,"left")end
return y+h
end
function G.best_board(H,dP,dQ,kind,title)
local all,c9=G.best(kind)
local list,bP=c9,OF.lang.fill("@ - today",title)if#list==0 then list,bP=all,OF.lang.fill("@ - all time",title)end
if#list==0 or not OF.util.asks(OF.util,"board")then return end
local rows={}
local a9=O()~=nil and O().name or nil
for _,e in ipairs(list)do
rows[#rows+1]={name=e.name,right=tostring(e.score),dim=false,localIndex=(a9~=nil and e.name==a9)and 0 or nil}end
pcall(OF.util.board,dP*0.03,dQ*0.24,bP,rows,{width=200,column=150})end
function G.watch_plate(H,dR,dS,who,aM)
local bi=who
if aM~=nil and aM~=""then bi=OF.lang.fill("@ - @",who,aM)end
local w=H.ink_width(bi,"body")+32
local x,y=floor(dR-H.MARGIN-w),floor(dS*0.62)H.plate(x,y,w,34,{strip="info"})H.text_mid(bi,x+16,y+17,"body","ink",255,"left")end
function G.hud_frame()if me~=nil then
if type(me.def.hud)=="function"then
local ok,da=pcall(me.def.hud,me)if not ok and OF.record_fault~=nil then OF.record_fault("machines hud "..me.def.key,tostring(da))end
end
return true
end
local m=gMarioStates[0]if m==nil then return false end
local best,db=nil,600*600
for n,dh in pairs(G.occupancy())do
local bQ=G.spot(n)if bQ~=nil and type(bQ.def.watch)=="function"then
local d=(bQ.x-m.pos.x)^2+(bQ.z-m.pos.z)^2
if d<db then best,db=bQ,d end
end
end
if best==nil then return false end
local ok=pcall(best.def.watch,best,G.occupancy()[best.n]or{})return ok
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.mario_frame(m)end,OF.LOCAL_MARIO)
local ap={}for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER"})do
if type(_G[name])=="number"then ap[#ap+1]=_G[name]end
end
local aT=false
function G.hold_hud(on)if on==aT then return end
aT=on
if not OF.util.asks(OF.util,"hud_hide")then return end
for _,bit in ipairs(ap)do OF.util.hud_hide(bit,"machines",on)end
end
hook_event(HOOK_UPDATE,function()G.hold_hud(me~=nil)G.world_frame()G.camera_frame()if J()%300==0 then G.track_tidy()end
G.live_frame()for _,key in ipairs(G.KIND_LIST)do
local bo=G.KINDS[key]if OF.util.is_host()and type(bo.host_frame)=="function"then pcall(bo.host_frame)end
if type(bo.tick)=="function"then
local ok,dc=pcall(bo.tick)if not ok and OF.record_fault~=nil then OF.record_fault("machines tick "..key,tostring(dc))end
end
end
end)if type(OF.cabinet)=="table"and type(OF.cabinet.hud_share)=="function"then OF.cabinet.hud_share(function()G.hud_frame()end)end
function G.forget()
local m=gMarioStates[0]if me~=nil then G.stop(m,"level")end
G.forget_world()G.forget_places()G.views={}aV=-1
for _,key in ipairs(G.KIND_LIST)do
local cj=G.KINDS[key]if type(cj.forget)=="function"then pcall(cj.forget)end
end
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end)
function G.ready()return true
end
