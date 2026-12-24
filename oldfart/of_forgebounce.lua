OF=OF or{}
OF.forgebounce=OF.forgebounce or{}
local fj=OF.forgebounce
fj.io={
engine=function(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
return type(fn)=="function"and fn or nil
end,
world_sound=function(name,x,y,z)return OF.util.world_sound(name,x,y,z)end,
play_file=function(file,at,volume)
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"then return false end
return MP.play(file,at,volume)
end,
play_note=function(o,n)
local C=OF.logic~=nil and OF.logic.circuit or nil
if C==nil or type(C.play_note)~="function"then return false end
return C.play_note(o,n)
end,
spawn_local=function(bhv,model,x,y,z)
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,nil)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
return o
end,
set_model=function(o,id)
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)else obj_set_model_extended(o,id)end
end,
alive=function(o)return OF.util.alive(o)end,
id_of=function(o)return OF.spawner.ident(o)end,
soc_build=function()return OF.spawner.soc_build(fj.io.engine("load_static_object_collision"))end,
editing=function()return OF.forge~=nil and OF.forge.open==true end,
ix=function()return OF.forgeix end,
below=function(o,top)
if OF.util.asks(OF.forgewithin,"below")then OF.forgewithin.below(o,top)end
end,
move_thing=function(o,x,y,z,key)
if OF.util.asks(OF.forge,"move_thing")then OF.forge.move_thing(o,x,y,z,nil,key)end
end,
}
local floor=math.floor
local function at_load(name,...)
local fn=fj.io.engine(name)
if fn==nil then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function G(value,flag)
if value==nil or flag==nil or flag==0 then return false end
return floor(value/flag)%2==1
end
local function ao(value,flag)
if flag==nil or flag==0 then return value end
value=value or 0
if G(value,flag)then return value end
return value+flag
end
local function a8(list,bj,loop,name)
if fj.io.hook~=nil then return fj.io.hook(list,bj,loop,name)end
return at_load("hook_behavior",nil,list,false,bj,loop,name)
end
local function bq()
return at_load("get_global_timer")or 0
end
fj.CELL=200
fj.SPRING_H=118
fj.SIDE_AXIS=70
fj.SEMI_TOP=200
fj.NOTE_LOW,fj.NOTE_HIGH,fj.NOTE_SUPER=1.5,4,8
fj.SPRING_LOW,fj.SPRING_HIGH=3,7
fj.SPRING_SQUEEZE=6
fj.SIDE_PUSH,fj.SIDE_LIFT=56,30
fj.BEAT=20
fj.SWAP_BEATS=4
fj.CRUMBLE_SHAKE=36
fj.CRUMBLE_BACK={[0]=150,[1]=360}
fj.HANG_CLIP,fj.HANG_MOVE_CLIP="of_fj_hang","of_fj_hang_move"
fj.HANG_FIT={
[0]={up=115.3,stride=12.6},
[1]={up=123.2,stride=13.0},
[2]={up=29.6,stride=14.7},
[3]={up=218.2,stride=27.3},
[4]={up=102.0,stride=24.9},
}
fj.THING_EVERY=4
fj.THING_MOST=48
function fj.speed_for(blocks)
local h=blocks*fj.CELL
return(-4+math.sqrt(16+32*h))/2
end
fj.MODELS={
note="of_fj_note_geo",notesup="of_fj_notesup_geo",
spring="of_fj_spring_geo",springc="of_fj_springc_geo",springs="of_fj_springs_geo",
oneway="of_fj_oneway_geo",onewayarr="of_fj_onewayarr_geo",
onewayfl="of_fj_onewayfl_geo",onewayfla="of_fj_onewayfla_geo",
semi3="of_fj_semi3_geo",semi5="of_fj_semi5_geo",semi7="of_fj_semi7_geo",
semicloud="of_fj_semicloud_geo",semigird="of_fj_semigird_geo",semileaf="of_fj_semileaf_geo",
beata="of_fj_beata_geo",beatb="of_fj_beatb_geo",beatag="of_fj_beatag_geo",beatbg="of_fj_beatbg_geo",
crumble="of_fj_crumble_geo",crumble1="of_fj_crumble1_geo",chunk="of_fj_chunk_geo",
}
fj.COLS={
block="of_fj_block_col",spring="of_fj_spring_col",springs="of_fj_springs_col",
oneway="of_fj_oneway_col",onewayfl="of_fj_onewayfl_col",
semi3="of_fj_semi3_col",semi5="of_fj_semi5_col",semi7="of_fj_semi7_col",
}
fj.SOUNDS={
spring="sound/of_fj_spring.ogg",
crack="sound/of_fj_crack.ogg",crumble="sound/of_fj_crumble.ogg",regrow="sound/of_fj_regrow.ogg",
}
local aJ={}
function fj.model(key)
local id=aJ[key]
if id~=nil then return id or nil end
local name=fj.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
aJ[key]=got
return got or nil
end
local aU={}
function fj.col(key)
local c=aU[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",fj.COLS[key])or false
aU[key]=c
return c or nil
end
fj.VANILLA={swap="SOUND_GENERAL_MOVING_PLATFORM_SWITCH",tick="SOUND_GENERAL2_SWITCH_TICK_FAST"}
function fj.sound(key,x,y,z,volume)
if fj.VANILLA[key]~=nil then return fj.io.world_sound(fj.VANILLA[key],x,y,z)end
if fj.SOUNDS[key]==nil then return false end
local m=gMarioStates[0]
if x==nil and m~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
return fj.io.play_file(fj.SOUNDS[key],{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
function fj.play_note(o,n)
return fj.io.play_note(o,n)
end
local ae={}
fj.recs=ae
fj.BHV={}
local aE={}
fj.frame=0
fj.stats={bounces=0,springs=0,crumbles=0,things=0,drops=0}
local function aV(o)
return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100
end
local function J(o)
local aF=ae[fj.io.id_of(o)]
if aF~=nil and aF.scaled and aF.bsx~=nil then return aF.bsx,aF.bsy end
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
local bH,sy=s~=nil and(s.x or 1)or 1,s~=nil and(s.y or 1)or 1
if aF~=nil then aF.bsx,aF.bsy=bH,sy end
return bH,sy
end
local function T(o,bk,kx,ky,kz)
local br,bI=J(o)
local s=o.header.gfx.scale
if kx==1 and ky==1 and kz==1 then
if bk.scaled then s.x,s.y,s.z=br,bI,br end
bk.scaled=false
return
end
bk.scaled=true
s.x,s.y,s.z=br*kx,bI*ky,br*kz
end
local function av()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function aX(o,on)
local aB=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aB==nil then return end
local has=G(aB.flags or 0,av())
if on and not has then aB.flags=(aB.flags or 0)+av()end
if not on and has then aB.flags=aB.flags-av()end
end
local function aa(o,bz,key)
if bz.modelKey==key then return end
local id=fj.model(key)
if id==nil then return end
fj.io.set_model(o,id)
bz.modelKey=key
end
local function ab(o,x,y,z)
local yaw=(tonumber(o.oFaceAngleYaw)or 0)*math.pi/0x8000
local dx,dz=x-o.oPosX,z-o.oPosZ
local s,c=math.sin(yaw),math.cos(yaw)
return dx*c-dz*s,y-o.oPosY,dx*s+dz*c
end
fj.to_local=ab
local function ay(a5)
if a5.soc~=nil and fj.io.alive(a5.soc)then at_load("remove_static_object_collision",a5.soc)end
a5.soc,a5.socOn=nil,nil
end
local function ad(o,R,aK,on)
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local bJ,bK=J(o)
if R.soc~=nil and(not fj.io.alive(R.soc)or R.sx~=x or R.sy~=y or R.sz~=z
or R.syaw~=yaw or R.sscale~=bJ or R.sscaleY~=bK or R.scol~=aK)then
ay(R)
end
if R.soc==nil then
local col=fj.col(aK)
if col==nil then return end
o.collisionData=col
R.soc=fj.io.soc_build()
R.socOn=true
R.sx,R.sy,R.sz,R.syaw,R.sscale,R.sscaleY,R.scol=x,y,z,yaw,bJ,bK,aK
end
if R.soc~=nil and R.socOn~=on then
at_load("toggle_static_object_collision",R.soc,on)
R.socOn=on
end
end
local function aj(o,kind)
local id=fj.io.id_of(o)
if id==0 then return nil end
local aG=ae[id]
if aG==nil or aG.kind~=kind then
aG={kind=kind,id=id,squash=0,bump=0,state=0}
ae[id]=aG
end
aG.o=o
aG.byte=aV(o)
aG.seen=fj.frame
return aG
end
function fj.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(aE)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
local function ag(o)
if o==nil then return nil end
local id=fj.io.id_of(o)
local bd=id~=0 and ae[id]or nil
if bd~=nil and bd.o~=nil and fj.io.alive(bd.o)then return bd end
return nil
end
fj.rec_of_obj=ag
local function bs()
return fj.io.editing()
end
local function ak(m)
return G(m.action or 0,ACT_FLAG_AIR or 0x800)
end
local function U(fn)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers[i]
if m~=nil and np~=nil and np.connected and m.marioObj~=nil then
if fn(m,i)then return end
end
end
end
local function aH(o)
o.oFlags=ao(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
end
local function ah(bl)
local a=bl~=nil and bl.arrow or nil
return a~=nil and a.activeFlags~=nil and a.activeFlags~=0 and a.oBehParams==bl.id
and fj.ARROW_BHV~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(a,fj.ARROW_BHV)~=0
end
fj.arrow_ours=ah
local function aY(o)
local aL=ae[floor(tonumber(o.oBehParams)or 0)]
if aL==nil or aL.o==nil or not fj.io.alive(aL.o)or aL.arrow~=o or fj.frame-(aL.seen or 0)>2 then
obj_mark_for_deletion(o)
return
end
local p=aL.o
local bt=J(p)
local aZ=((fj.frame%40)/40)*30-15
local yaw=(tonumber(p.oFaceAngleYaw)or 0)*math.pi/0x8000
if aL.byte==1 then
o.oPosX,o.oPosY,o.oPosZ=p.oPosX,p.oPosY-aZ*bt,p.oPosZ
else
o.oPosX=p.oPosX+math.sin(yaw)*aZ*bt
o.oPosY=p.oPosY
o.oPosZ=p.oPosZ+math.cos(yaw)*aZ*bt
end
o.oFaceAngleYaw=p.oFaceAngleYaw
at_load("obj_scale",o,bt)
o.oOpacity=255
end
fj.ARROW_BHV=a8(OBJ_LIST_UNIMPORTANT or 8,aH,aY,"of fj arrow")
local function a_(o)
o.oTimer=(o.oTimer or 0)
o.oVelY=(o.oVelY or 0)-3
o.oPosY=o.oPosY+o.oVelY
o.oPosX=o.oPosX+(o.oVelX or 0)
o.oPosZ=o.oPosZ+(o.oVelZ or 0)
o.oFaceAnglePitch=(o.oFaceAnglePitch+0x900)%0x10000
o.oFaceAngleRoll=(o.oFaceAngleRoll+0x600)%0x10000
if o.oTimer>40 then obj_mark_for_deletion(o)end
end
fj.CHUNK_BHV=a8(OBJ_LIST_UNIMPORTANT or 8,aH,a_,"of fj chunk")
local function aM(o,bu)
local model=fj.model("chunk")
if model==nil or fj.CHUNK_BHV==nil then return end
for i=0,5 do
local bL,bM=(i%3-1)*60*bu,(floor(i/3)-0.5)*80*bu
local c=fj.io.spawn_local(fj.CHUNK_BHV,model,o.oPosX+bL,o.oPosY+(100+(i%2)*40)*bu,
o.oPosZ+bM)
if c~=nil then
c.oVelX,c.oVelZ,c.oVelY=bL*0.05,bM*0.05,8+(i%3)*3
c.oFaceAngleYaw=i*0x2800
at_load("obj_scale",c,bu*(0.8+(i%3)*0.15))
end
end
end
fj.air=nil
local function aw(m,vy,action)
action=action or ACT_DOUBLE_JUMP
set_mario_action(m,action,0)
m.vel.y=vy
local flag=MARIO_UNKNOWN_08 or 0x100
if G(m.flags or 0,flag)then m.flags=m.flags-flag end
m.peakHeight=m.pos.y
fj.air={from=m.pos.y,top=m.pos.y,vy=vy,at=fj.frame}
end
fj.launch=aw
local function X(o,top,half,bS)
local ix=fj.io.ix()
local n=0
ix.near("bounce",o.oPosX,top,o.oPosZ,half*1.42,function(x,bN)
if n>=fj.THING_MOST then return true end
if math.abs(x.oPosX-o.oPosX)<half and math.abs(x.oPosZ-o.oPosZ)<half
and(tonumber(x.oVelY)or 0)<=2 and ix.contact("bounce",x,bN,bS,nil,nil,top)then
n=n+1
end
end,{dy=14})
fj.stats.things=fj.stats.things+n
return n
end
fj.bounce_things=X
local function a0(o)
local O=aj(o,"note")
if O==nil then return end
aa(o,O,O.byte==1 and"notesup"or"note")
ad(o,O,"block",true)
local bT,bU=J(o)
local top=o.oPosY+fj.CELL*bU
local bottom=o.oPosY
local half=fj.CELL/2*bT+30
U(function(m,i)
local lx,b9,bV=ab(o,m.pos.x,m.pos.y,m.pos.z)
if math.abs(lx)<half and math.abs(bV)<half then
local bn=ak(m)
local bw=math.abs(m.pos.y-top)<10
O.on=O.on or{}
if bw and not bn then
if not O.on[i]then O.squash=8 end
O.on[i]=true
else
O.on[i]=nil
end
local a9=m.pos.y+160
local bA=bn and a9>bottom-24 and a9<bottom+8 and(tonumber(m.vel.y)or 0)>-16
if i==0 and bn and m.ceil~=nil and m.ceil.object==o and m.ceilHeight-a9<12 then bA=true end
if bA and(O.bumpAt==nil or fj.frame-O.bumpAt>15)then
O.bumpAt,O.bump=fj.frame,10
fj.play_note(o,floor(o.oPosY/fj.CELL)%16+1)
if i==0 then fj.io.below(o,top)end
end
end
return false
end)
if O.bump==10 then
local m=gMarioStates[0]
if m~=nil and m.floor~=nil and m.floor.object==o and not ak(m)then
aw(m,fj.speed_for(fj.NOTE_LOW))
end
X(o,top,half,36)
end
local b7=o.header.gfx
if O.squash>0 then
O.squash=O.squash-1
local k=math.sin(math.pi*(8-O.squash)/8)
T(o,O,1+0.08*k,1-0.22*k,1+0.08*k)
elseif O.bump>0 then
O.bump=O.bump-1
o.oGraphYOffset=30*math.sin(math.pi*(10-O.bump)/10)
else
o.oGraphYOffset=0
T(o,O,1,1,1)
end
if(fj.frame+O.id)%fj.THING_EVERY==0 then X(o,top,half,O.byte==1 and 60 or 40)end
end
fj.ACT_SPRING=at_load("allocate_mario_action",
(ACT_GROUP_STATIONARY or 0x000)|(ACT_FLAG_STATIONARY or 0x200)|(ACT_FLAG_INVULNERABLE or 0x20000))
local ai=nil
local function az(o)
local _,bW=J(o)
return o.oPosY+fj.SPRING_H*bW
end
local function aA(m)
if m==nil then return 0 end
at_load("set_mario_animation",m,CHAR_ANIM_CROUCHING or CHAR_ANIM_START_CROUCHING or 0)
local t=m.actionTimer or 0
m.actionTimer=t+1
if m.playerIndex~=0 then return 0 end
local ride=ai
if ride==nil or ride.o==nil or not fj.io.alive(ride.o)then
set_mario_action(m,ACT_FREEFALL,0)
return 0
end
local o=ride.o
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
local k=math.min(1,t/fj.SPRING_SQUEEZE)
local _,bO=J(o)
m.pos.y=o.oPosY+fj.SPRING_H*bO*(1-0.45*k)
m.pos.x=m.pos.x+(o.oPosX-m.pos.x)*0.25
m.pos.z=m.pos.z+(o.oPosZ-m.pos.z)*0.25
if G(m.controller~=nil and m.controller.buttonPressed or 0,A_BUTTON or 0x8000)then ride.high=true end
if t>=fj.SPRING_SQUEEZE then
ai=nil
fj.sound("spring",o.oPosX,o.oPosY,o.oPosZ,ride.high and 1.0 or 0.8)
fj.stats.springs=fj.stats.springs+1
m.pos.y=o.oPosY+fj.SPRING_H*bO+2
aw(m,fj.speed_for(ride.high and fj.SPRING_HIGH or fj.SPRING_LOW),
ride.high and ACT_TRIPLE_JUMP or ACT_DOUBLE_JUMP)
local bB=ag(o)
if bB~=nil then bB.rebound=10 end
end
m.marioObj.header.gfx.pos.y=m.pos.y
return 0
end
fj.act_spring=aA
if fj.ACT_SPRING~=nil then at_load("hook_mario_action",fj.ACT_SPRING,{every_frame=aA})end
local function aS(o)
o.oFlags=ao(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oCollisionDistance=2000
if aV(o)==1 then
o.oFlags=ao(o.oFlags,OBJ_FLAG_HOLDABLE or 0x400)
o.oInteractType=INTERACT_GRABBABLE or 0x2
o.hitboxRadius,o.hitboxHeight=90,120
o.oIntangibleTimer=0
o.oGravity,o.oFriction,o.oBuoyancy=-3,0.9,1.0
end
end
local function aN(o)
local N=aj(o,"spring")
if N==nil then return end
local aO=N.byte==2
aa(o,N,N.byte==1 and"springc"or(aO and"springs"or"spring"))
local sx,bX=J(o)
local b8=o.header.gfx
if N.byte==1 then
local aC=tonumber(o.oHeldState)or 0
if aC==(HELD_HELD or 1)then
local aP=false
U(function(m)
if m.heldObj~=nil and m.heldObj==o then aP=true end
return aP
end)
if not aP then
o.oHeldState=0
aC=0
end
end
if aC==(HELD_HELD or 1)then
at_load("cur_obj_disable_rendering")
at_load("cur_obj_become_intangible")
N.carried=true
return
elseif aC==(HELD_THROWN or 2)then
at_load("cur_obj_get_thrown_or_placed",30,24,1)
N.flying,N.mine=true,true
elseif aC==(HELD_DROPPED or 3)then
at_load("cur_obj_get_dropped")
N.flying,N.mine=true,true
end
if N.carried and aC==0 then
N.carried=false
at_load("cur_obj_enable_rendering")
at_load("cur_obj_become_tangible")
end
if N.flying then
at_load("cur_obj_update_floor_and_walls")
at_load("cur_obj_move_standard",78)
local f=tonumber(o.oMoveFlags)or 0
if G(f,OBJ_MOVE_ON_GROUND or 0x1)or G(f,OBJ_MOVE_LANDED or 0x2)then
o.oForwardVel,o.oVelY=0,0
N.flying=false
if N.mine then fj.io.move_thing(o,o.oPosX,o.oPosY,o.oPosZ,"fjspring")end
N.mine=false
end
end
end
local al=0
if not aO and fj.ACT_SPRING~=nil then
U(function(m)
if m.action==fj.ACT_SPRING and math.abs(m.pos.x-o.oPosX)<80*sx and math.abs(m.pos.z-o.oPosZ)<80*sx then
al=math.max(al,math.min(1,(m.actionTimer or 0)/fj.SPRING_SQUEEZE))
end
return false
end)
end
if(N.rebound or 0)>0 then
N.rebound=N.rebound-1
al=-0.18*math.sin(math.pi*(10-N.rebound)/10)
end
if aO then
T(o,N,1,1,1-0.45*al)
else
T(o,N,1,1-0.45*al,1)
end
local col=fj.col(aO and"springs"or"spring")
if col~=nil and o.collisionData~=col then o.collisionData=col end
if not N.carried and type(load_object_collision_model)=="function"then load_object_collision_model()end
local m=gMarioStates[0]
if m==nil or m.action==fj.ACT_SPRING then return end
if aO then
local bY,ly,lz=ab(o,m.pos.x,m.pos.y,m.pos.z)
if math.abs(bY)<75*sx and lz>0 and lz<(fj.SPRING_H+64)*sx and ly>-80 and ly<150*bX
and(N.pushAt==nil or fj.frame-N.pushAt>12)then
N.pushAt,N.rebound=fj.frame,10
m.faceAngle.y=o.oFaceAngleYaw
aw(m,fj.SIDE_LIFT,ACT_LONG_JUMP)
at_load("mario_set_forward_vel",m,fj.SIDE_PUSH)
fj.air={from=m.pos.y,top=m.pos.y,vy=fj.SIDE_LIFT,at=fj.frame,side=true,x=m.pos.x,z=m.pos.z}
fj.sound("spring",o.oPosX,o.oPosY,o.oPosZ,0.8)
fj.stats.springs=fj.stats.springs+1
end
return
end
if m.floor~=nil and m.floor.object==o and not ak(m)and m.pos.y-az(o)>-6
and fj.ACT_SPRING~=nil then
ai={o=o,high=false}
set_mario_action(m,fj.ACT_SPRING,0)
end
if(fj.frame+N.id)%fj.THING_EVERY==0 then X(o,az(o),70*sx,55)end
end
local function aQ(o)
local aq=aj(o,"oneway")
if aq==nil then return end
local ba=aq.byte==1
aa(o,aq,ba and"onewayfl"or"oneway")
ad(o,aq,ba and"onewayfl"or"oneway",true)
if not ah(aq)and fj.ARROW_BHV~=nil
and(aq.arrowTried==nil or fj.frame-aq.arrowTried>30)then
aq.arrowTried=fj.frame
local model=fj.model(ba and"onewayfla"or"onewayarr")
if model~=nil then
aq.arrow=fj.io.spawn_local(fj.ARROW_BHV,model,o.oPosX,o.oPosY,o.oPosZ)
if aq.arrow~=nil then aq.arrow.oBehParams=aq.id end
end
end
end
local am={"semigird","semi3",3}
fj.SEMI_LOOKS={[0]=am,[1]=am,[2]=am,[3]=am,[4]=am,[5]=am}
fj.dropUntil=0
local function a1(o)
local bf=aj(o,"semi")
if bf==nil then return end
local bb=fj.SEMI_LOOKS[bf.byte]or fj.SEMI_LOOKS[0]
aa(o,bf,bb[1])
local on=true
local m=gMarioStates[0]
local bP,bZ=J(o)
if m~=nil then
local b_,b0,b1=ab(o,m.pos.x,m.pos.y,m.pos.z)
local near=math.abs(b_)<bb[3]*fj.CELL/2*bP+80 and math.abs(b1)<fj.CELL/2*bP+80
if near and(b0<fj.SEMI_TOP*bZ-2 or fj.frame<fj.dropUntil)then on=false end
end
ad(o,bf,bb[2],on)
end
local function ax(m)
if m==nil or m.playerIndex~=0 then return end
local f=m.floor
local o=f~=nil and f.object or nil
if o==nil or ak(m)then return end
local bg=ag(o)
if bg==nil or bg.kind~="semi"then return end
local c=m.controller
if c==nil then return end
if G(c.buttonPressed or 0,A_BUTTON or 0x8000)and G(c.buttonDown or 0,Z_TRIG or 0x2000)then
fj.dropUntil=fj.frame+12
ad(o,bg,(fj.SEMI_LOOKS[bg.byte]or fj.SEMI_LOOKS[0])[2],false)
m.pos.y=m.pos.y-4
set_mario_action(m,ACT_FREEFALL,0)
m.input=0
fj.stats.drops=fj.stats.drops+1
end
end
fj.before_mario=ax
function fj.beat_side(t)
t=t or at_load("get_network_area_timer")or 0
local beat=floor(t/fj.BEAT)
return floor(beat/fj.SWAP_BEATS)%2,beat%fj.SWAP_BEATS,beat
end
local ap=nil
local function a2(o)
local a6=aj(o,"beat")
if a6==nil then return end
local mine=a6.byte%2
local bE,bo=fj.beat_side()
local solid=bE==mine
local t=at_load("get_network_area_timer")or 0
local warn=bo>=fj.SWAP_BEATS-3 and not solid and(t%fj.BEAT)<6
local key=(mine==0 and"beata"or"beatb")..((solid or warn)and""or"g")
aa(o,a6,key)
ad(o,a6,"block",solid)
a6.solid=solid
end
local function a3()
local _,aR,beat=fj.beat_side()
if ap==beat then return end
local was=ap
ap=beat
if was==nil then return end
local near=false
local bh=gLakituState~=nil and gLakituState.pos or nil
for _,a7 in pairs(ae)do
if a7.kind=="beat"and a7.o~=nil and fj.io.alive(a7.o)and bh~=nil and fj.frame-(a7.seen or 0)<3 then
local o=a7.o
if(o.oPosX-bh.x)^2+(o.oPosY-bh.y)^2+(o.oPosZ-bh.z)^2<3500*3500 then
near=true
break
end
end
end
if not near then return end
if aR==0 then
fj.sound("swap",nil,nil,nil,0.9)
elseif aR>=fj.SWAP_BEATS-3 then
fj.sound("tick",nil,nil,nil,0.4+0.2*(aR-(fj.SWAP_BEATS-3)))
end
end
fj.COMEBACK_FRAMES=12
function fj.comeback_sound(x,y,z)
return fj.sound("regrow",x,y,z,0.7)
end
function fj.comeback_k(t)
return 0.6+0.4*math.max(0,math.min(1,(tonumber(t)or fj.COMEBACK_FRAMES)/fj.COMEBACK_FRAMES))
end
local function aI(o)
local P=aj(o,"crumble")
if P==nil then return end
local bx,bQ=J(o)
local top=o.oPosY+fj.CELL*bQ
local half=fj.CELL/2*bx+30
local now=fj.frame
if P.state==0 then
U(function(m)
if not ak(m)and math.abs(m.pos.y-top)<8 then
local b2,_,b3=ab(o,m.pos.x,m.pos.y,m.pos.z)
if math.abs(b2)<half and math.abs(b3)<half then
P.state,P.at=1,now
fj.sound("crack",o.oPosX,top,o.oPosZ,0.9)
return true
end
end
return false
end)
elseif P.state==1 and now-P.at>=fj.CRUMBLE_SHAKE then
P.state,P.at=2,now
aM(o,bx)
fj.sound("crumble",o.oPosX,top,o.oPosZ,1.0)
fj.stats.crumbles=fj.stats.crumbles+1
elseif P.state==2 and now-P.at>=(fj.CRUMBLE_BACK[P.byte]or fj.CRUMBLE_BACK[0])then
local inside=false
U(function(m)
local b4,bR,b5=ab(o,m.pos.x,m.pos.y,m.pos.z)
if math.abs(b4)<half and math.abs(b5)<half and bR>-150 and bR<fj.CELL*bQ then
inside=true
return true
end
return false
end)
if not inside then
P.state,P.at=3,now
fj.comeback_sound(o.oPosX,top,o.oPosZ)
end
elseif P.state==3 and now-P.at>=fj.COMEBACK_FRAMES then
P.state=0
end
local bC=o.header.gfx
aa(o,P,P.state==1 and"crumble1"or"crumble")
aX(o,P.state==2)
ad(o,P,"block",P.state~=2)
if P.state==1 then
local k=(now-P.at)/fj.CRUMBLE_SHAKE
bC.pos.x=o.oPosX+math.sin(now*2.3)*4*k*bx
bC.pos.z=o.oPosZ+math.cos(now*2.9)*4*k*bx
elseif P.state==3 then
local k=fj.comeback_k(now-P.at)
T(o,P,k,k,k)
else
T(o,P,1,1,1)
end
end
local function a4(o)
o.oFlags=ao(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oCollisionDistance=1200
o.oDrawingDistance=20000
end
local bp={note=a0,spring=aN,oneway=aQ,semi=a1,
beat=a2,crumble=aI}
for _,kind in ipairs({"note","spring","oneway","semi","beat","crumble"})do
local frame=bp[kind]
local bhv=a8(kind=="spring"and(OBJ_LIST_SURFACE or 9)or(OBJ_LIST_SURFACE or 9),
kind=="spring"and aS or a4,function(o)frame(o)end,"of fj "..kind)
fj.BHV[kind]=bhv
if bhv~=nil then aE[bhv]=kind end
end
function fj.update()
fj.frame=fj.frame+1
a3()
local m=gMarioStates[0]
local a=fj.air
if a~=nil and m~=nil then
if m.pos.y>a.top then a.top=m.pos.y end
if ak(m)or m.action==fj.ACT_SPRING then
if(tonumber(m.vel.y)or 0)<=0 then m.peakHeight=m.pos.y end
elseif fj.frame-a.at>3 then
fj.last={rise=a.top-a.from,vy=a.vy,side=a.side,run=a.x~=nil
and math.sqrt((m.pos.x-a.x)^2+(m.pos.z-a.z)^2)or nil}
fj.air=nil
end
end
end
function fj.mario_update(m)
if m==nil then return end
if m.playerIndex~=0 then return end
local f=m.floor
local o=f~=nil and f.object or nil
if o==nil or ak(m)or m.action==fj.ACT_SPRING then return end
local aW=ag(o)
if aW==nil or aW.kind~="note"then return end
local _,b6=J(o)
if math.abs(m.pos.y-(o.oPosY+fj.CELL*b6))>6 then return end
local c=m.controller
local bF=c~=nil and G(c.buttonDown or 0,A_BUTTON or 0x8000)
local blocks=aW.byte==1 and fj.NOTE_SUPER or(bF and fj.NOTE_HIGH or fj.NOTE_LOW)
aW.squash=8
fj.play_note(o,floor(o.oPosY/fj.CELL)%16+1+(aW.byte==1 and 7 or 0))
fj.stats.bounces=fj.stats.bounces+1
aw(m,fj.speed_for(blocks),aW.byte==1 and ACT_TRIPLE_JUMP or ACT_DOUBLE_JUMP)
end
function fj.forget()
for id in pairs(ae)do ae[id]=nil end
ai,fj.air,ap=nil,nil,nil
end
fj.soc_drop=ay
fj.ROWS={
{key="fjnote",name="Note Block",kind="note",model="note",tags="note music bounce jump",
src="bounce",help="land on it to bounce - hold A as you land for a high one; a head from below bounces whoever stands on it",
variants={{"bounces 1.5 blocks (A: 4)",0,"note"},{"super: bounces 8 blocks",1,"notesup"}}},
{key="fjspring",name="Spring",kind="spring",model="spring",tags="spring trampoline bounce jump carry",
src="bounce",help="land on it and it throws you 3 blocks up - press A while it squeezes for 7",
variants={{"standing",0,"spring"},{"carry with B, throw it",1,"springc"},
{"sideways: throws you away from its cap",2,"springs"}}},
{key="fjoneway",name="One-Way Wall",kind="oneway",model="oneway",tags="oneway gate arrow pass wall",
help="pass it the way its arrows point, never back",
variants={{"a wall",0,"oneway"},{"a drop gate: fall through, solid from below",1,"onewayfl"}}},
{key="fjsemi",name="Semisolid Platform",kind="semi",model="semigird",tags="semisolid platform girder jump",
help="jump up through it from below and land on top; Z and A on it drops you through",
variants={{"girder",0,"semigird"}}},
{key="fjbeat",name="Beat Block",kind="beat",model="beata",tags="beat rhythm timing blink platform",
help="violet and amber take turns every four beats; the last three tick",
variants={{"violet",0,"beata"},{"amber",1,"beatb"}}},
{key="fjcrumble",name="Crumble Block",kind="crumble",model="crumble",tags="crumble fall break timing platform",
help="it shakes when stood on, falls apart a second later and grows back",
variants={{"back after 5 s",0,"crumble"},{"back after 12 s",1,"crumble"}}},
}
hook_event(HOOK_UPDATE,fj.update,{group="FREE",lend="of_forgebounce.lua"})
hook_event(HOOK_MARIO_UPDATE,fj.mario_update,{group="FREE",lend="of_forgebounce.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,ax,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgebounce.lua"})
do
local aD=0
local aT=function(bD)if ah(bD)then obj_mark_for_deletion(bD.arrow)end end
hook_event(HOOK_UPDATE,function()
aD=aD+1
if aD%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(ae,aT)end
end,{group="FREE",lend="of_forgebounce.lua"})
end
hook_event(HOOK_ON_LEVEL_INIT,function()fj.forget()end,{group="FREE",lend="of_forgebounce.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
local id=floor(tonumber(o.oSyncID)or 0)
local bi=id~=0 and ae[id]or nil
if bi~=nil and fj.kind_of(o)~=nil then
ay(bi)
if ah(bi)then obj_mark_for_deletion(bi.arrow)end
ae[id]=nil
end
end,{group="FREE",lend="of_forgebounce.lua"})
function fj.ghost_look(entry)
local kind=entry~=nil and fj.KIND_OF~=nil and fj.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local parts={}
if kind=="oneway"then
local S=OF.spawner
local v=S~=nil and type(S.chosen)=="function"and S.chosen(entry)or nil
local bG=v~=nil and v.value==1
parts[1]={model=function()return fj.model(bG and"onewayfla"or"onewayarr")end}
end
return{parts=parts}
end
function fj.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(fj.ROWS)do
local bhv=fj.BHV[r.kind]
local model=fj.model(r.model)
if bhv~=nil and model~=nil then
local variants={}
for _,v in ipairs(r.variants)do
variants[#variants+1]={name=v[1],value=v[2],model=fj.model(v[3])or model}
end
local row={key=r.key,name=r.name,bhv=bhv,model=model,square=true,snap=fj.CELL,
family="maker",tags=r.tags,body=r.kind=="spring"and"CA"or"BL",src=r.src,
help=r.help,variants=variants,ghost_look=fj.ghost_look}
fj.KIND_OF=fj.KIND_OF or{}
fj.KIND_OF[r.key]=r.kind
if S.add_row(row)then n=n+1 end
end
end
fj.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if fj.rowsAdded==nil then fj.add_rows()end
local cat=OF.forgecat
if cat~=nil and type(cat.adopt)=="function"then
for _,r in ipairs(fj.ROWS)do
local row=OF.spawner.find(r.key)
if row~=nil and row.family~=nil then cat.adopt(row)end
end
end
end,{group="FREE",lend="of_forgebounce.lua"})
function fj.ready()
return fj.BHV.note~=nil and type(fj.beat_side)=="function"
end
