OF=OF or{}
OF.forgetravel=OF.forgetravel or{}
local G=OF.forgetravel
G.io={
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
alive=function(o)return OF.util.alive(o)end,
id_of=function(o)return math.floor(tonumber(o.oSyncID)or 0)end,
spawn_local=function(bhv,model,x,y,z)
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,nil)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
return o
end,
set_model=function(o,id)
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)else obj_set_model_extended(o,id)end
end,
soc_build=function()return OF.spawner.soc_build(G.io.engine("load_static_object_collision"))end,
props=function(o,dv,cC)
local d4=OF.forgeprops
if d4==nil or type(d4.watch)~="function"then return nil end
return d4.watch(o,dv,cC)
end,
held=function(o)return OF.forge~=nil and OF.forge.held==o end,
menu_open=function()return OF.forge~=nil and OF.forge.open and true or false end,
onoff=function()return OF.forgeix.onoff(0)end,
ix=function()return OF.forgeix end,
pipes=function()return OF.forgeplay end,
warp_pipes=function()return OF.forge end,
gravity=function()return OF.gravity,OF.gravaxes end,
take_button=function(m,bit)
if not OF.util.asks(OF.input,"take")then return false end
OF.input.take(m,bit)
return true
end,
screen_busy=function()return OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()end,
world_screen=function(at,out)return OF.util.world_screen(at,out)end,
chip=function(x,y,word,cS)
local F=OF.forgeplay
if F==nil or type(F.draw_chip_plate)~="function"then return false end
return F.draw_chip_plate(x,y,word,cS)
end,
}
local floor,aY,ad=math.floor,math.sqrt,math.abs
local function at_load(name,...)
local fn=G.io.engine(name)
if fn==nil then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function ab(name,fallback,...)
local fn=G.io.engine(name)
if fn==nil then return fallback end
local ok,result=pcall(fn,...)
if not ok then return fallback end
return result
end
local function U(value,cc)
if value==nil or cc==nil or cc==0 then return false end
return floor(value/cc)%2==1
end
local function aB(value,bJ)
if bJ==nil or bJ==0 then return value end
value=value or 0
if U(value,bJ)then return value end
return value+bJ
end
G.CELL=200
G.PORT=150
G.SIDE_AXIS=154
G.PAD_H=24
G.BELT_H=200
G.BELT_REPEAT=100
G.RING_R=150
G.BOX_H=270
G.BOX_IN=70
G.FAN_H=64
G.FAN_AXIS=130
G.FAN_R=92
G.JOIN=170
G.CAP_REACH=160
G.HUB_IN,G.HUB_OUT=6,6
G.SINK=16
G.PULL_RANGE=900
G.PULL_CONE=35
G.PULL_FROM,G.PULL_TOP,G.PULL_GAIN=12,58,1.4
G.PULL_FLOAT=60
G.BODY=70
G.GRAV_REACH=170
G.BOOST=90
G.BOOST_FRAMES=30
G.BELT_SPEED={[0]=5,9,14}
G.BELT_LOOK=10
G.THING_MOST=48
G.WARP_FRAMES=10
G.RING_DASH,G.RING_LIFT=80,72
G.WIND_LONG=1400
G.WIND_WIDE=150
G.WIND_PUSH=14
G.PIPE_COLOURS={[0]="clear","green","blue","red","gold"}
G.BOX_COLOURS={[0]="cyan","magenta","lime","amber","violet","white"}
G.GRAV_KEYS={[0]="up","n","e","s","w","down"}
G.GRAV_NAMES={[0]="up","north","east","south","west","back down"}
G.SOUNDS={
grav="sound/of_ft_grav.ogg",click="sound/of_ft_click.ogg",
}
G.MODELS={
junction="of_ft_junction_geo",junctionarr="of_ft_junctionarr_geo",cap="of_ft_pipecap_geo",
pullstar="of_ft_pullstar_geo",boost="of_ft_boost_geo",beltend="of_ft_beltend_geo",
ring="of_ft_ring_geo",ringup="of_ft_ringup_geo",fan="of_ft_fan_geo",fanside="of_ft_fanside_geo",
fanblade="of_ft_fanblade_geo",wind="of_ft_wind_geo",
}
G.COLS={
pad="of_ft_pad_col",boost="of_ft_boost_col",belt="of_ft_belt_col",
warpbox="of_ft_warpbox_col",fan="of_ft_fan_col",fanside="of_ft_fanside_col",
junction="of_ft_junction_col",
}
local dw={
cpipe="of_ft_cpipe_",mouth="of_ft_cpipe_mouth_",whole="of_ft_cpipe_whole_",
grav="of_ft_grav",gravarr="of_ft_gravarr",belt="of_ft_belt_",
warpbox="of_ft_warpbox_",swirl="of_ft_warpswirl_",
}
function G.name(dA,part)return dw[dA]..part.."_geo"end
local a9={}
local function J(name)
if type(name)~="string"then return nil end
local id=a9[name]
if id~=nil then return id end
local got=at_load("smlua_model_util_get_id",name)
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then return nil end
a9[name]=got
return got
end
G.model_named=J
function G.model(key)return J(G.MODELS[key])end
local bt={}
function G.col(key)
local c=bt[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",G.COLS[key])or false
bt[key]=c
return c or nil
end
G.VANILLA={warp="SOUND_MENU_ENTER_PIPE",pull=false,boost=false,ring=false}
function G.sound(key,x,y,z,volume)
local v=G.VANILLA[key]
if v~=nil then
if v==false then return false end
return G.io.world_sound(v,x,y,z)
end
if G.SOUNDS[key]==nil then return false end
local m=gMarioStates[0]
if x==nil and m~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
return G.io.play_file(G.SOUNDS[key],{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
function G.pipe_models(colour)
local c=G.PIPE_COLOURS[floor(tonumber(colour)or 0)]
if c==nil or c=="clear"then return nil end
return J(G.name("cpipe",c)),J(G.name("mouth",c)),J(G.name("whole",c))
end
local aC={}
G.recs=aC
G.BHV={}
local a4={}
G.frame=0
G.stats={hubs=0,caps=0,sinks=0,pulls=0,floats=0,gravs=0,
boosts=0,belts=0,beltThings=0,warps=0,rings=0,fans=0,windThings=0}
local function cy(o)
return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100
end
local function N(o)
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
return s~=nil and(s.x or 1)or 1,s~=nil and(s.y or 1)or 1
end
local function ai(o)return o~=nil and G.io.alive(o)and(o.activeFlags or 0)~=0 end
local function O(o,cY,id,key)
if id==nil or cY.modelKey==key then return end
G.io.set_model(o,id)
cY.modelKey=key
end
local function bu(o)return(tonumber(o.oFaceAngleYaw)or 0)*math.pi/0x8000 end
local function X(o,x,y,z)
local yaw=bu(o)
local dx,dz=x-o.oPosX,z-o.oPosZ
local s,c=math.sin(yaw),math.cos(yaw)
return dx*c-dz*s,y-o.oPosY,dx*s+dz*c
end
G.to_local=X
local function P(o,lx,dB)
local yaw=bu(o)
local s,c=math.sin(yaw),math.cos(yaw)
return lx*c+dB*s,-lx*s+dB*c
end
local function ap(bX)
if bX.soc~=nil and G.io.alive(bX.soc)then at_load("remove_static_object_collision",bX.soc)end
bX.soc,bX.socOn=nil,nil
end
local function ag(o,ae,ba)
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local dC,dD=N(o)
if ae.soc~=nil and(not G.io.alive(ae.soc)or ae.sx~=x or ae.sy~=y or ae.sz~=z
or ae.syaw~=yaw or ae.sscale~=dC or ae.sscaleY~=dD or ae.scol~=ba)then
ap(ae)
end
if ae.soc==nil then
local col=G.col(ba)
if col==nil then return end
o.collisionData=col
ae.soc=G.io.soc_build()
ae.sx,ae.sy,ae.sz,ae.syaw,ae.sscale,ae.sscaleY,ae.scol=x,y,z,yaw,dC,dD,ba
end
end
local function aa(o,kind)
local id=G.io.id_of(o)
if id==0 then return nil end
local aR=aC[id]
if aR==nil or aR.kind~=kind then
if aR~=nil then ap(aR)end
aR={kind=kind,id=id,parts={},t=0}
aC[id]=aR
end
aR.o=o
aR.byte=cy(o)
aR.seen=G.frame
return aR
end
G.SCHEMA={
pullstar={
{id="rng",name="Reach",def=9,help="how far away B still grabs it",
steps={{6,"6 blocks"},{9,"9 blocks"},{12,"12 blocks"}}},
{id="flt",name="Float",def=4,help="how long you float at it before you drop",
steps={{2,"1 s"},{4,"2 s"},{6,"3 s"}}},
},
boost={
{id="pow",name="Speed",def=90,help="how fast it throws you",
steps={{60,"Gentle"},{90,"Fast"},{120,"Very fast"}}},
},
ring={
{id="pow",name="Speed",def=80,help="how fast it sends you on",
steps={{60,"Gentle"},{80,"Fast"},{110,"Very fast"}}},
},
fan={
{id="rch",name="Reach",def=7,help="how far the wind blows",
steps={{4,"4 blocks"},{7,"7 blocks"},{10,"10 blocks"},{14,"14 blocks"}}},
{id="pow",name="Strength",def=2,help="how hard it lifts or pushes",
steps={{1,"Soft"},{2,"Normal"},{3,"Strong"}}},
},
}
local function aD(bw,id)
local bb=G.SCHEMA[bw.kind]
if bb==nil then return nil end
if ai(bw.o)then G.io.props(bw.o,bw,bb)end
local v=bw.props~=nil and bw.props[id]or nil
if v~=nil then return v end
for _,st in ipairs(bb)do if st.id==id then return st.def end end
return nil
end
G.prop=aD
function G.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(a4)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
local function R(kind,fn)
for _,bY in pairs(aC)do
if bY.kind==kind and G.frame-(bY.seen or-9)<=2 and ai(bY.o)then
if fn(bY)then return bY end
end
end
return nil
end
G.each_rec=R
local function ay(o)return G.io.held(o)end
local function aq(m)
return U(m.action or 0,ACT_FLAG_AIR or 0x800)
end
local function ah()
return G.io.onoff()
end
G.onoff_on=ah
local function aH()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function cT(o,on)
local aZ=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aZ==nil then return end
local has=U(aZ.flags or 0,aH())
if on and not has then aZ.flags=(aZ.flags or 0)+aH()end
if not on and has then aZ.flags=aZ.flags-aH()end
end
local function bZ(o)
o.oFlags=aB(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oDrawingDistance=20000
end
local function b_(o)
local cm=aC[floor(tonumber(o.oBehParams)or 0)]
local c8=o.oBehParams2ndByte
if cm==nil or not ai(cm.o)or cm.parts[c8]~=o or G.frame-(cm.seen or 0)>2 then
obj_mark_for_deletion(o)
end
end
G.PART_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,bZ,b_,"of ft part")
local function aI(dE,c9,p)
return ai(p)and p.oBehParams==dE.id and p.oBehParams2ndByte==c9
and G.PART_BHV~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(p,G.PART_BHV)~=0
end
G.part_ours=aI
local function part(aA,aE,ao)
local p=aA.parts[aE]
if p~=nil and not aI(aA,aE,p)then p=nil;aA.parts[aE]=nil end
if ao==nil then
if p~=nil then obj_mark_for_deletion(p);aA.parts[aE]=nil end
return nil
end
if p==nil then
if G.PART_BHV==nil then return nil end
local o=aA.o
p=G.io.spawn_local(G.PART_BHV,ao,o.oPosX,o.oPosY,o.oPosZ)
if p==nil then return nil end
p.oBehParams,p.oBehParams2ndByte=aA.id,aE
aA.parts[aE]=p
aA.partModel=aA.partModel or{}
aA.partModel[aE]=ao
elseif aA.partModel~=nil and aA.partModel[aE]~=ao then
G.io.set_model(p,ao)
aA.partModel[aE]=ao
end
return p
end
local function place(p,x,y,z,cU,yaw,da,scale)
if p==nil then return end
p.oPosX,p.oPosY,p.oPosZ=x,y,z
p.oFaceAnglePitch,p.oFaceAngleYaw,p.oFaceAngleRoll=floor(cU or 0),floor(yaw or 0),floor(da or 0)
p.oMoveAnglePitch,p.oMoveAngleYaw,p.oMoveAngleRoll=p.oFaceAnglePitch,p.oFaceAngleYaw,p.oFaceAngleRoll
ab("obj_scale",nil,p,scale or 1)
end
local function a_(o,cV,yaw,db)
local bd=o.header~=nil and o.header.gfx or nil
if bd==nil then return end
bd.pos.x,bd.pos.y,bd.pos.z=o.oPosX,o.oPosY,o.oPosZ
bd.angle.x,bd.angle.y,bd.angle.z=floor(cV or 0),floor(yaw or 0),floor(db or 0)
end
G.SCROLL_PERIOD=128
G.SCROLL_SIZE=124
local al,aF={},{}
local function bK(name)
local cn=al[name]
if cn~=nil then return cn or nil end
local get,at,op=rawget(_G,"gfx_get_from_name"),rawget(_G,"gfx_get_command"),rawget(_G,"gfx_get_op")
local cmd=false
if get~=nil and at~=nil and op~=nil then
local ok,list=pcall(get,name)
if ok and list~=nil then
local dF,c=pcall(at,list,0)
if dF and c~=nil and op(c)==0xF2 then cmd=c end
end
end
al[name]=cmd
return cmd or nil
end
local function b0(name,rate)
local cZ=rawget(_G,"gfx_set_command")
local cmd=bK(name)
if cZ==nil or cmd==nil then return false end
local t=(-floor(G.frame*rate))%G.SCROLL_PERIOD
if aF[name]==t then return true end
aF[name]=t
cZ(cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,0,t,G.SCROLL_SIZE,t+G.SCROLL_SIZE)
return true
end
G.scroll=b0
local am={}
local function fp()return G.io.pipes()end
G.PORTS={{0,-1},{-1,0},{1,0}}
local function aG(o)
local out={}
local dG=N(o)
for i,p in ipairs(G.PORTS)do
local dx,dz=P(o,p[1],p[2])
out[i]={x=o.oPosX+dx*G.PORT*dG,y=o.oPosY,z=o.oPosZ+dz*G.PORT*dG,dx=dx,dz=dz}
end
return out
end
G.ports_of=aG
local function aN(d5,d6,d7,d8,by,d9)
return aY((d5-d8)^2+(d6-by)^2+(d7-d9)^2)
end
function G.junction_exit(c_,b1,m)
local o=c_.o
local aO=aG(o)
local av={}
for i=1,#aO do if i~=b1 then av[#av+1]=i end end
if c_.byte%2==1 then
return ah()and av[1]or av[2]
end
if m~=nil and(tonumber(m.intendedMag)or 0)>12 then
local yaw=(tonumber(m.intendedYaw)or 0)*math.pi/0x8000
local wx,wz=math.sin(yaw),math.cos(yaw)
local best,bx=nil,-2
for _,i in ipairs(av)do
local d=aO[i].dx*wx+aO[i].dz*wz
if d>bx then best,bx=i,d end
end
return best
end
local p=aO[b1]
local best,bz=av[1],-2
for _,i in ipairs(av)do
local d=-(aO[i].dx*p.dx+aO[i].dz*p.dz)
if d>bz then best,bz=i,d end
end
return best
end
local function bf(cd,cz,cD)
local F=fp()
if F==nil or F.PIPE_BHV==nil then return nil end
local o=obj_get_first_with_behavior_id(F.PIPE_BHV)
local guard=0
while o~=nil and guard<200 do
guard=guard+1
if(o.activeFlags or 0)~=0 and not ay(o)then
local p=F.pipe_path(o)
if p~=nil then
for _,cE in ipairs({false,true})do
if not(o==cz and cE==cD)then
local ea,eb,ec=F.pipe_end(p,cE)
if aN(ea,eb,ec,cd.x,cd.y,cd.z)<G.JOIN then return o,cE end
end
end
end
end
o=obj_get_next_with_same_behavior_id(o)
end
return nil
end
G.hub=nil
G.capRun=0
function G.pipe_end(m,pipe,co,ex,ey,ez)
local F=fp()
if F==nil or m==nil then return false end
local cap=R("cap",function(cp)
return not ay(cp.o)and aN(cp.o.oPosX,cp.o.oPosY,cp.o.oPosZ,ex,ey,ez)<G.CAP_REACH
end)
if cap~=nil and G.capRun<3 then
G.capRun=G.capRun+1
G.stats.caps=G.stats.caps+1
cap.bump=8
G.sound("click",ex,ey,ez,1.0)
return F.pipe_take(m,pipe,co,true)
end
G.capRun=0
local hub,b2=nil,nil
R("junction",function(cF)
if ay(cF.o)then return false end
for i,ce in ipairs(aG(cF.o))do
if aN(ce.x,ce.y,ce.z,ex,ey,ez)<G.JOIN then
hub,b2=cF,i
return true
end
end
return false
end)
if hub==nil then return false end
G.hub={rec=hub,inPort=b2,t=0,x=ex,y=ey,z=ez,pipe=pipe,pend=co}
G.stats.hubs=G.stats.hubs+1
m.actionState=2
return true
end
local function a5(m,x,y,z,dx,dy,dz)
local F=fp()
m.pos.x,m.pos.y,m.pos.z=x+dx*60,y+dy*60-G.BODY,z+dz*60
if F~=nil and type(F.pipe_leave)=="function"then return F.pipe_leave(m,dx,dy,dz)end
set_mario_action(m,ACT_FREEFALL,0)
return true
end
function G.hub_frame(m)
local h=G.hub
if h==nil then return end
local F=fp()
if F==nil or m.action~=F.ACT_PIPE then G.hub=nil;return end
local bA=h.rec
if not ai(bA.o)or bA.kind~="junction"then
G.hub=nil
return a5(m,m.pos.x,m.pos.y+G.BODY,m.pos.z,0,1,0)
end
local o=bA.o
h.t=h.t+1
local x,y,z
if h.t<=G.HUB_IN then
local e=h.t/G.HUB_IN
x,y,z=h.x+(o.oPosX-h.x)*e,h.y+(o.oPosY-h.y)*e,h.z+(o.oPosZ-h.z)*e
if h.t==G.HUB_IN then
h.out=G.junction_exit(bA,h.inPort,m)
bA.spin=10
G.sound("click",o.oPosX,o.oPosY,o.oPosZ,0.8)
end
else
local aj=aG(o)[h.out or 1]
local e=math.min(1,(h.t-G.HUB_IN)/G.HUB_OUT)
x,y,z=o.oPosX+(aj.x-o.oPosX)*e,o.oPosY,o.oPosZ+(aj.z-o.oPosZ)*e
if e>=1 then
G.hub=nil
G.last={hub=bA.id,inPort=h.inPort,out=h.out}
m.pos.x,m.pos.y,m.pos.z=x,y-G.BODY,z
local bg,cA=bf(aj,h.pipe,h.pend)
if bg~=nil then return F.pipe_take(m,bg,cA,true)end
return a5(m,aj.x,aj.y,aj.z,aj.dx,0,aj.dz)
end
if(aj.dx~=0 or aj.dz~=0)then m.faceAngle.y=floor(math.atan(aj.dx,aj.dz)*0x8000/math.pi)end
end
m.pos.x,m.pos.y,m.pos.z=x,y-G.BODY,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=m.pos.y
m.actionState=2
end
local function a0(o)
local aU=aa(o,"junction")
if aU==nil then return end
O(o,aU,G.model("junction"),"junction")
ag(o,aU,"junction")
local yaw=tonumber(o.oFaceAngleYaw)or 0
a_(o,0,yaw,0)
local want
if aU.byte%2==1 then
want=ah()and(yaw+0x8000)or yaw
else
want=(aU.arrowYaw or yaw)+0x180
end
aU.arrowYaw=want
local spin=aU.spin or 0
if spin>0 then aU.spin=spin-1 end
local ed=N(o)
place(part(aU,1,G.model("junctionarr")),o.oPosX,o.oPosY,o.oPosZ,0,want,0,ed*(1+spin*0.03))
end
local function b3(o)
local aJ=aa(o,"cap")
if aJ==nil then return end
O(o,aJ,G.model("cap"),"cap")
local F=fp()
if F~=nil and F.PIPE_BHV~=nil and(aJ.lookAt==nil or(G.frame+aJ.id)%15==0)then
aJ.seat=nil
local best=G.CAP_REACH
local p=obj_get_first_with_behavior_id(F.PIPE_BHV)
local guard=0
while p~=nil and guard<200 do
guard=guard+1
local path=F.pipe_path(p)
if path~=nil then
for _,dH in ipairs({false,true})do
local dI,dJ,dK,dx,dy,dz=F.pipe_end(path,dH)
local d=aN(dI,dJ,dK,o.oPosX,o.oPosY,o.oPosZ)
if d<best then best,aJ.seat=d,{dI,dJ,dK,dx,dy,dz}end
end
end
p=obj_get_next_with_same_behavior_id(p)
end
aJ.lookAt=G.frame
end
local bB=o.header.gfx
local bh=aJ.bump or 0
if bh>0 then aJ.bump=bh-1 end
if aJ.seat~=nil then
local s=aJ.seat
local yaw,cW=F.pipe_aim(-s[4],-s[5],-s[6])
bB.pos.x,bB.pos.y,bB.pos.z=s[1]-s[4]*bh,s[2]-s[5]*bh,s[3]-s[6]*bh
bB.angle.x,bB.angle.y,bB.angle.z=cW,yaw,0
else
a_(o,0,o.oFaceAngleYaw,0)
end
end
G.ACT_PIPE_IN=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_INVULNERABLE or 0x20000)|(ACT_FLAG_INTANGIBLE or 0x1000))
G.enter=nil
function G.pipe_sink(m,o)
if m==nil or o==nil or G.ACT_PIPE_IN==nil or G.enter~=nil then return false end
local F=G.io.warp_pipes()
if F==nil or type(F.pipe_read)~="function"then return false end
local cG=F.pipe_read(o)
if cG==nil or cG.kind==F.PIPE_NONE then return false end
if type(F.pipe_may_enter)=="function"and not F.pipe_may_enter()then return false end
G.enter={o=o,top=true,t=0,x0=m.pos.x,y0=m.pos.y,z0=m.pos.z,
x1=o.oPosX,y1=m.pos.y-190,z1=o.oPosZ}
set_mario_action(m,G.ACT_PIPE_IN,0)
ab("play_sound",nil,SOUND_MENU_ENTER_PIPE or 0,m.marioObj.header.gfx.cameraToObject)
G.stats.sinks=G.stats.sinks+1
return true
end
local function bn(m)
local e=G.enter
if e==nil then return end
if m.action~=G.ACT_PIPE_IN then G.enter=nil;return end
e.t=e.t+1
local k=math.min(1,e.t/G.SINK)
local kk=e.top and k or(k*k*(3-2*k))
m.pos.x=e.x0+(e.x1-e.x0)*(e.top and math.min(1,k*3)or kk)
m.pos.z=e.z0+(e.z1-e.z0)*(e.top and math.min(1,k*3)or kk)
m.pos.y=e.y0+(e.y1-e.y0)*(e.top and k*k or kk)
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=m.pos.y
if e.t>=G.SINK then
G.enter=nil
local F=G.io.warp_pipes()
local o=e.o
if not ai(o)or F==nil or not F.pipe_enter(m,o)then
m.pos.x,m.pos.y,m.pos.z=e.x0,e.y0,e.z0
if m.action==G.ACT_PIPE_IN then set_mario_action(m,ACT_FREEFALL,0)end
end
end
end
local function cX(m)
local bL=m.marioObj~=nil and m.marioObj.header.gfx.node or nil
local cH=GRAPH_RENDER_ACTIVE or 0x1
if bL~=nil and not U(bL.flags or 0,cH)then bL.flags=(bL.flags or 0)+cH end
end
G.shown=cX
local function cR(m)
if m==nil then return 0 end
if m.actionArg==1 then
ab("set_mario_anim_with_accel",nil,m,CHAR_ANIM_WALKING or 0,0x10000)
else
ab("set_mario_animation",nil,m,CHAR_ANIM_IDLE_HEAD_CENTER or 0)
end
local bC=m.marioObj.header.gfx
bC.pos.x,bC.pos.y,bC.pos.z=m.pos.x,m.pos.y,m.pos.z
bC.angle.x,bC.angle.y,bC.angle.z=0,m.faceAngle.y,0
return 0
end
G.ACT_PULL=at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_AIR or 0x800))
G.pull=nil
G.aim=nil
local function a1(o)
local bi=aa(o,"pullstar")
if bi==nil then return end
O(o,bi,G.model("pullstar"),"pullstar")
bi.turn=((bi.turn or 0)+0x280)%0x10000
local cI=bi.glow or 0
if cI>0 then bi.glow=cI-1 end
local bD=o.header.gfx
bD.pos.x,bD.pos.y,bD.pos.z=o.oPosX,o.oPosY+math.sin(G.frame*0.08)*6,o.oPosZ
bD.angle.x,bD.angle.y,bD.angle.z=0,bi.turn,0
end
local function az(m,cJ)
local L=gLakituState
if L==nil then return nil end
local dL,dM,dN=L.pos.x,L.pos.y,L.pos.z
local fx,fy,fz=L.focus.x-dL,L.focus.y-dM,L.focus.z-dN
local fl=aY(fx*fx+fy*fy+fz*fz)
if fl<1 then return nil end
fx,fy,fz=fx/fl,fy/fl,fz/fl
local cB=math.cos(math.rad(G.PULL_CONE))
local mx,my,mz=m.pos.x,m.pos.y+G.BODY,m.pos.z
local best,bE=nil,cB
R("pullstar",function(cK)
local o=cK.o
if o==cJ or ay(o)then return false end
local dx,dy,dz=o.oPosX-mx,o.oPosY-my,o.oPosZ-mz
local cq=(aD(cK,"rng")or 9)*100
if dx*dx+dy*dy+dz*dz>cq*cq then return false end
local dc,vy,dd=o.oPosX-dL,o.oPosY-dM,o.oPosZ-dN
local vl=aY(dc*dc+vy*vy+dd*dd)
if vl<1 then return false end
local c=(dc*fx+vy*fy+dd*fz)/vl
if c>bE then best,bE=cK,c end
return false
end)
return best
end
G.pull_target=az
local function aV(m,bF)
G.pull={rec=bF,t=0,speed=G.PULL_FROM,state=0}
set_mario_action(m,G.ACT_PULL,bF.id%0x8000)
m.actionState=0
bF.glow=12
G.sound("pull",bF.o.oPosX,bF.o.oPosY,bF.o.oPosZ,1.0)
G.stats.pulls=G.stats.pulls+1
end
local function aw(m,keep)
local p=G.pull
G.pull=nil
if m.action~=G.ACT_PULL then return end
local vx,dO,vz=0,0,0
if keep and p~=nil and p.vx~=nil then vx,dO,vz=p.vx,p.vy,p.vz end
set_mario_action(m,ACT_FREEFALL,0)
local h=aY(vx*vx+vz*vz)
if h>1 then m.faceAngle.y=floor(math.atan(vx,vz)*0x8000/math.pi)end
m.forwardVel=h
m.vel.y=dO
m.peakHeight=m.pos.y
end
local function cL(m)return U(m.controller~=nil and m.controller.buttonDown or 0,B_BUTTON or 0x4000)end
local function b4(m)return U(m.controller~=nil and m.controller.buttonPressed or 0,B_BUTTON or 0x4000)end
local function cM(m)return U(m.controller~=nil and m.controller.buttonDown or 0,Z_TRIG or 0x2000)end
local function aK(m)return b4(m)and cM(m)end
local function bj(m)
if G.io.take_button(m,B_BUTTON)then return end
local c=m.controller
if c~=nil and U(c.buttonPressed or 0,B_BUTTON)then c.buttonPressed=c.buttonPressed-B_BUTTON end
end
local function bM(m)
local p=G.pull
if p==nil then
if G.ACT_PULL==nil or G.io.menu_open()then G.aim=nil return end
if m.action==G.ACT_PIPE_IN or m.action==G.ACT_WARP then G.aim=nil return end
if U(m.action or 0,ACT_FLAG_RIDING_SHELL or 0)or m.riddenObj~=nil then G.aim=nil return end
G.aim=az(m)
if G.aim~=nil and aK(m)then
bj(m)
aV(m,G.aim)
end
return
end
if m.action~=G.ACT_PULL then G.pull=nil return end
local cr=p.rec
if not ai(cr.o)then return aw(m,true)end
local o=cr.o
p.t=p.t+1
local tx,ty,tz=o.oPosX,o.oPosY-G.BODY,o.oPosZ
if p.state==0 then
if not cL(m)then return aw(m,true)end
bj(m)
p.speed=math.min(G.PULL_TOP,p.speed+G.PULL_GAIN)
local dx,dy,dz=tx-m.pos.x,ty-m.pos.y,tz-m.pos.z
local d=aY(dx*dx+dy*dy+dz*dz)
if d<=p.speed then
m.pos.x,m.pos.y,m.pos.z=tx,ty,tz
p.state,p.float=1,(aD(cr,"flt")or 4)*15
p.vx,p.vy,p.vz=0,0,0
G.stats.floats=G.stats.floats+1
G.last={pulled=cr.id}
else
p.vx,p.vy,p.vz=dx/d*p.speed,dy/d*p.speed,dz/d*p.speed
m.pos.x,m.pos.y,m.pos.z=m.pos.x+p.vx,m.pos.y+p.vy,m.pos.z+p.vz
local h=aY(dx*dx+dz*dz)
m.faceAngle.y=floor(math.atan(dx,dz)*0x8000/math.pi)
m.faceAngle.x=floor(math.atan(dy,math.max(1,h))*0x8000/math.pi)
end
else
p.float=p.float-1
m.pos.x,m.pos.z=tx,tz
m.pos.y=ty+math.sin(p.t*0.15)*5
m.faceAngle.x=0
local other=az(m,o)
G.aim=other
if other~=nil and aK(m)then
bj(m)
return aV(m,other)
end
if U(m.controller~=nil and m.controller.buttonPressed or 0,A_BUTTON or 0x8000)then
G.pull=nil
set_mario_action(m,ACT_DOUBLE_JUMP,0)
m.peakHeight=m.pos.y
return
end
if p.float<=0 then return aw(m,false)end
end
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=m.pos.y
m.actionState=p.state
end
local function cf(m)
if m==nil then return 0 end
local bk=m.marioObj.header.gfx
if m.actionState==0 then
ab("set_mario_animation",nil,m,CHAR_ANIM_FLY_FROM_CANNON or CHAR_ANIM_DIVE or 0)
bk.angle.x=-(m.faceAngle.x or 0)
m.particleFlags=aB(m.particleFlags or 0,PARTICLE_SPARKLES or 0)
else
ab("set_mario_animation",nil,m,CHAR_ANIM_WATER_IDLE or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
bk.angle.x=0
end
bk.pos.x,bk.pos.y,bk.pos.z=m.pos.x,m.pos.y,m.pos.z
bk.angle.y,bk.angle.z=m.faceAngle.y,0
return 0
end
if G.ACT_PULL~=nil then at_load("hook_mario_action",G.ACT_PULL,{every_frame=cf})end
local aP,aS={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_hud()
local b5=G.aim
if b5==nil or not ai(b5.o)then return false end
if G.io.screen_busy()then return false end
aP.x,aP.y,aP.z=b5.o.oPosX,b5.o.oPosY+130,b5.o.oPosZ
djui_hud_set_resolution(RESOLUTION_DJUI)
if not G.io.world_screen(aP,aS)then return false end
return G.io.chip(aS.x,aS.y,"+ B to pull","Z")
end
G.gravMine=false
local aW={}
local function cg(byte)
local _,M=G.io.gravity()
if M==nil then return nil end
local list={[0]=M.UP,M.NORTH,M.EAST,M.SOUTH,M.WEST,M.DOWN}
return list[byte%6]
end
local ch={[1]=0x8000,[2]=0x4000,[3]=0,[4]=0xC000}
local function bN(o)
local a6=aa(o,"grav")
if a6==nil then return end
local d=a6.byte%6
local key=G.GRAV_KEYS[d]
O(o,a6,J(G.name("grav",key)),key)
ag(o,a6,"pad")
local yaw=ch[d]or(tonumber(o.oFaceAngleYaw)or 0)
a_(o,0,yaw,0)
local ee,ef=N(o)
local bob=math.sin((G.frame+a6.id*7)*0.09)*8
local ci=a6.glow or 0
if ci>0 then a6.glow=ci-1 end
place(part(a6,1,J(G.name("gravarr",key))),o.oPosX,o.oPosY+(G.PAD_H+34+bob)*ef,o.oPosZ,
0,yaw,0,ee*(1+ci*0.03))
end
local function bO(m)
local dt,M=G.io.gravity()
if dt==nil or M==nil or type(dt.choose_dir)~="function"then return end
local turn=type(dt.pad_turn)=="function"and dt.pad_turn or dt.choose_dir
local eg=m.pos.y+G.BODY*0.5
R("grav",function(b6)
local o=b6.o
local _,dP=N(o)
local inside=aN(m.pos.x,eg,m.pos.z,o.oPosX,o.oPosY+60*dP,o.oPosZ)<G.GRAV_REACH*dP
if inside and not aW[b6.id]and not ay(o)then
local dir=cg(b6.byte)
if dir~=nil and dir~=dt.dir then
local ok=turn(dir)
if ok~=false then
G.gravMine=dir~=M.DOWN
b6.glow=12
G.sound("grav",o.oPosX,o.oPosY,o.oPosZ,1.0)
G.stats.gravs=G.stats.gravs+1
G.last={grav=dir}
end
end
end
aW[b6.id]=inside
return false
end)
end
G.boost=nil
local aQ={}
local function bo(o)
local cN=aa(o,"boost")
if cN==nil then return end
O(o,cN,G.model("boost"),"boost")
ag(o,cN,"boost")
am["of_ft_boost_shape_chev"]=4.5
end
local function bp(m)
R("boost",function(b7)
local o=b7.o
local dQ,eh=N(o)
local ei,ej,ek=X(o,m.pos.x,m.pos.y,m.pos.z)
local on=not aq(m)and ad(ei)<100*dQ and ad(ek)<100*dQ and ad(ej-16*eh)<10
if on and not aQ[b7.id]and not ay(o)then
local yaw=tonumber(o.oFaceAngleYaw)or 0
local speed=aD(b7,"pow")or G.BOOST
m.faceAngle.y=yaw
m.forwardVel=speed
set_mario_action(m,ACT_LONG_JUMP,0)
m.forwardVel=speed
m.vel.y=24
m.peakHeight=m.pos.y
G.boost={t=G.BOOST_FRAMES,yaw=yaw,speed=speed}
G.sound("boost",o.oPosX,o.oPosY,o.oPosZ,1.0)
G.stats.boosts=G.stats.boosts+1
G.last={boost=b7.id}
end
aQ[b7.id]=on
return false
end)
local b=G.boost
if b~=nil then
b.t=b.t-1
if aq(m)and(tonumber(m.forwardVel)or 0)<b.speed then m.forwardVel=b.speed end
if b.t<=0 or not aq(m)then G.boost=nil end
end
end
local function ax(c0)
local speed=c0.byte%3
local follows=floor(c0.byte/3)%2==1
local de=(follows and not ah())and-1 or 1
return speed,de
end
G.belt_look=ax
local function a7(cO,way)
local o=cO.o
local el=N(o)
local dx,dz=P(o,0,way*G.CELL*el)
local x,z=o.oPosX+dx,o.oPosZ+dz
return R("belt",function(r)
local p=r.o
if r==cO or r.byte~=cO.byte then return false end
local c1=((tonumber(p.oFaceAngleYaw)or 0)-(tonumber(o.oFaceAngleYaw)or 0))%0x10000
if c1>0x400 and c1<0xFC00 then return false end
return ad(p.oPosX-x)<30 and ad(p.oPosZ-z)<30 and ad(p.oPosY-o.oPosY)<30
end)
end
local function bP(o)
local aL=aa(o,"belt")
if aL==nil then return end
local speed,df=ax(aL)
local key=tostring(speed+1)..(df>0 and"f"or"b")
O(o,aL,J(G.name("belt",key)),key)
ag(o,aL,"belt")
am[G.name("belt",key):gsub("_geo$","_shape_belt")]=G.BELT_SPEED[speed]/G.BELT_REPEAT*G.SCROLL_PERIOD
if aL.ends==nil or(G.frame+aL.id)%30==0 then
aL.ends={a7(aL,1)==nil,a7(aL,-1)==nil}
end
local dR,eT=N(o)
local yaw=tonumber(o.oFaceAngleYaw)or 0
for i,way in ipairs({1,-1})do
local open=aL.ends[i]
local p=part(aL,i,open and G.model("beltend")or nil)
if p~=nil then
local dx,dz=P(o,0,way*G.CELL/2*dR)
place(p,o.oPosX+dx,o.oPosY,o.oPosZ+dz,0,way>0 and yaw or yaw+0x8000,0,dR)
end
end
end
local function bQ(m)
if aq(m)then return end
R("belt",function(c2)
local o=c2.o
local dS,eo=N(o)
local ep,eq,er=X(o,m.pos.x,m.pos.y,m.pos.z)
if ad(ep)>100*dS or ad(er)>100*dS or ad(eq-G.BELT_H*eo)>8 then return false end
local speed,dg=ax(c2)
local v=G.BELT_SPEED[speed]*dg
local dx,dz=P(o,0,v)
m.pos.x,m.pos.z=m.pos.x+dx,m.pos.z+dz
G.stats.belts=G.stats.belts+1
return true
end)
end
local T={}
local function bq()
for i=#T,1,-1 do T[i]=nil end
local ix=G.io.ix()
local bR={}
R("belt",function(c3)
local o=c3.o
local dh,dT=N(o)
local top=o.oPosY+G.BELT_H*dT
ix.near("belt",o.oPosX,top,o.oPosZ,142*dh,function(x,xr)
if#T>=G.THING_MOST then return true end
if bR[x]then return end
local es,et,eu=X(o,x.oPosX,x.oPosY,x.oPosZ)
if ad(es)<100*dh and ad(eu)<100*dh and ad(et-G.BELT_H*dT)<24 then
bR[x]=true
T[#T+1]={o=x,rec=c3,kind="belt",ixrec=xr}
end
end,{dy=30})
return false
end)
R("fan",function(cs)
local o=cs.o
local ev,ew=N(o)
local ct=(aD(cs,"rch")or 7)*G.CELL*ew+G.WIND_WIDE*ev
ix.near("wind",o.oPosX,o.oPosY,o.oPosZ,ct,function(x,eA)
if#T>=G.THING_MOST then return true end
if bR[x]then return end
if G.wind_at(cs,x.oPosX,x.oPosY,x.oPosZ)~=nil then
bR[x]=true
T[#T+1]={o=x,rec=cs,kind="wind",ixrec=eA}
end
end,{dy=ct+200})
return false
end)
end
local function br()
for _,c in ipairs(T)do
local x,cu=c.o,c.rec
if(x.activeFlags or 0)~=0 and ai(cu.o)then
if c.kind=="belt"then
local o=cu.o
local dU,eB=N(o)
local eC,eD,eE=X(o,x.oPosX,x.oPosY,x.oPosZ)
if ad(eC)<100*dU and ad(eE)<100*dU and ad(eD-G.BELT_H*eB)<24 then
local speed,di=ax(cu)
local dx,dz=P(o,0,G.BELT_SPEED[speed]*di)
if G.io.ix().contact("belt",x,c.ixrec,dx,dz)then
G.stats.beltThings=G.stats.beltThings+1
end
end
else
local w=G.wind_at(cu,x.oPosX,x.oPosY,x.oPosZ)
if w~=nil then
local ok
if w.up then
ok=G.io.ix().contact("wind",x,c.ixrec,nil,nil,6+10*w.k)
else
ok=G.io.ix().contact("wind",x,c.ixrec,w.dx*w.push,w.dz*w.push)
end
if ok then G.stats.windThings=G.stats.windThings+1 end
end
end
end
end
end
G.ACT_WARP=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_INVULNERABLE or 0x20000)|(ACT_FLAG_INTANGIBLE or 0x1000))
G.warp=nil
G.warpBlock=nil
local function bS(o,x,y,z)
local dV,eF=N(o)
local eG,dW,eH=X(o,x,y,z)
return ad(eG)<G.BOX_IN*dV and ad(eH)<G.BOX_IN*dV and dW>-10 and dW<200*eF
end
local function a8(o)
local aM=aa(o,"warpbox")
if aM==nil then return end
local c=G.BOX_COLOURS[aM.byte%6]or"cyan"
O(o,aM,J(G.name("warpbox",c)),c)
ag(o,aM,"warpbox")
local eI,eJ=N(o)
aM.turn=((aM.turn or 0)-0x300-(aM.glow or 0)*0x200)%0x10000
local cj=aM.glow or 0
if cj>0 then aM.glow=cj-1 end
place(part(aM,1,J(G.name("swirl",c))),o.oPosX,o.oPosY+12*eJ,o.oPosZ,0,aM.turn,0,
eI*(1+cj*0.04))
end
function G.warp_partner(c4)
local list={}
R("warpbox",function(r)
if r.byte%6==c4.byte%6 and not ay(r.o)then list[#list+1]=r end
return false
end)
if#list<2 then return nil end
table.sort(list,function(a,b)return a.id<b.id end)
for i,r in ipairs(list)do
if r==c4 then return list[i%#list+1]end
end
return nil
end
local function bT(m)
local w=G.warp
if w==nil then
if G.ACT_WARP==nil or aq(m)or m.action==G.ACT_PIPE_IN then return end
local inside=R("warpbox",function(c5)
return not ay(c5.o)and bS(c5.o,m.pos.x,m.pos.y,m.pos.z)
end)
if inside==nil then G.warpBlock=nil return end
if G.warpBlock==inside.id then return end
local to=G.warp_partner(inside)
if to==nil then return end
G.warp={from=inside,to=to,t=0}
set_mario_action(m,G.ACT_WARP,to.id%0x8000)
inside.glow=12
G.sound("warp",inside.o.oPosX,inside.o.oPosY,inside.o.oPosZ,1.0)
if type(play_transition)=="function"then
play_transition(WARP_TRANSITION_FADE_INTO_CIRCLE or 0x0A,G.WARP_FRAMES,0,0,0)
end
return
end
if m.action~=G.ACT_WARP then G.warp=nil return end
w.t=w.t+1
m.actionTimer=w.t
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if w.t==G.WARP_FRAMES then
local o=w.to.o
if not ai(o)then G.warp=nil set_mario_action(m,ACT_IDLE,0)return end
m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY+10*select(2,N(o)),o.oPosZ
m.faceAngle.y=tonumber(o.oFaceAngleYaw)or m.faceAngle.y
G.warpBlock=w.to.id
w.to.glow=12
G.stats.warps=G.stats.warps+1
G.last={warp=w.from.id,to=w.to.id}
G.sound("warp",o.oPosX,o.oPosY,o.oPosZ,1.0)
if type(play_transition)=="function"then
play_transition(WARP_TRANSITION_FADE_FROM_CIRCLE or 0x0B,G.WARP_FRAMES,0,0,0)
end
end
m.peakHeight=m.pos.y
if w.t>=G.WARP_FRAMES*2 then
G.warp=nil
set_mario_action(m,ACT_IDLE,0)
end
end
local function ck(m)
if m==nil then return 0 end
ab("set_mario_animation",nil,m,CHAR_ANIM_TWIRL or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
local t=tonumber(m.actionTimer)or 0
local bG=m.marioObj.header.gfx
bG.pos.x,bG.pos.y,bG.pos.z=m.pos.x,m.pos.y,m.pos.z
bG.angle.x,bG.angle.y,bG.angle.z=0,(m.faceAngle.y+t*t*0x180)%0x10000,0
m.particleFlags=aB(m.particleFlags or 0,PARTICLE_SPARKLES or 0)
return 0
end
if G.ACT_WARP~=nil then at_load("hook_mario_action",G.ACT_WARP,{every_frame=ck})end
local a2=nil
local function bU(o)
local bH=aa(o,"ring")
if bH==nil then return end
O(o,bH,G.model(bH.byte%2==1 and"ringup"or"ring"),bH.byte%2)
local bV=bH.flash or 0
if bV>0 then bH.flash=bV-1 end
local bI=o.header.gfx
bI.pos.x,bI.pos.y,bI.pos.z=o.oPosX,o.oPosY,o.oPosZ
bI.angle.x,bI.angle.y=0,tonumber(o.oFaceAngleYaw)or 0
bI.angle.z=(G.frame*0x100+bV*0x900)%0x10000
end
local function b8(m)
local x,y,z=m.pos.x,m.pos.y+G.BODY,m.pos.z
local was=a2
a2={x,y,z}
if was==nil then return end
R("ring",function(b9)
local o=b9.o
local eK=N(o)
local dX=(G.RING_R-10)*eK
if ad(o.oPosX-x)>dX+200 or ad(o.oPosY-y)>dX+200 or ad(o.oPosZ-z)>dX+200 then return false end
local dY,dZ,dj=X(o,was[1],was[2],was[3])
local eM,by,dl=X(o,x,y,z)
if(dj<0)==(dl<0)or ay(o)then return false end
local k=dj/(dj-dl)
local d_,d0=dY+(eM-dY)*k,dZ+(by-dZ)*k
if d_*d_+d0*d0>dX*dX then return false end
local way=dl>0 and 0 or 0x8000
local yaw=((tonumber(o.oFaceAngleYaw)or 0)+way)%0x10000
m.faceAngle.y=yaw
local cP=aD(b9,"pow")or G.RING_DASH
if b9.byte%2==1 then
set_mario_action(m,ACT_TRIPLE_JUMP,0)
m.forwardVel=cP*0.7
m.vel.y=G.RING_LIFT
else
if not aq(m)then set_mario_action(m,ACT_LONG_JUMP,0);m.vel.y=18 end
m.forwardVel=math.max(tonumber(m.forwardVel)or 0,cP)
end
m.peakHeight=m.pos.y
b9.flash=14
G.sound("ring",o.oPosX,o.oPosY,o.oPosZ,1.0)
G.stats.rings=G.stats.rings+1
G.last={ring=b9.id}
return true
end)
end
local function aT(c6)
local dm=c6.byte%2==1
local mode=floor(c6.byte/2)%3
local on=mode==0 or(mode==1 and ah())or(mode==2 and not ah())
return dm,on
end
G.fan_look=aT
function G.wind_at(cv,x,y,z)
local o=cv.o
local dn,on=aT(cv)
if not on or ay(o)then return nil end
local eN,dp=N(o)
local aX,wide=(aD(cv,"rch")or 7)*G.CELL*dp,G.WIND_WIDE*eN
local power=({0.6,1.0,1.5})[aD(cv,"pow")or 2]or 1.0
if dn then
local d1,ly,lz=X(o,x,y,z)
ly=ly-G.FAN_AXIS*dp
if lz<0 or lz>aX or d1*d1+ly*ly>wide*wide then return nil end
local dx,dz=P(o,0,1)
local k=1-lz/aX
return{up=false,k=k,dx=dx,dz=dz,push=(2+G.WIND_PUSH*k)*power,power=power}
end
local h=y-(o.oPosY+G.FAN_H*dp)
if h<-40 or h>aX then return nil end
local dx,dz=x-o.oPosX,z-o.oPosZ
if dx*dx+dz*dz>wide*wide then return nil end
return{up=true,k=math.max(0,1-h/aX),power=power,reach=aX}
end
local function ca(o)
local ak=aa(o,"fan")
if ak==nil then return end
local bl,on=aT(ak)
O(o,ak,G.model(bl and"fanside"or"fan"),bl and"side"or"up")
ag(o,ak,bl and"fanside"or"fan")
local sx,sy=N(o)
local yaw=tonumber(o.oFaceAngleYaw)or 0
ak.speed=(ak.speed or 0)+((on and 0x1400 or 0)-(ak.speed or 0))*0.06
ak.turn=((ak.turn or 0)+floor(ak.speed))%0x10000
local cw=part(ak,1,G.model("fanblade"))
if bl then
local dx,dz=P(o,0,G.FAN_H/2-20)
place(cw,o.oPosX+dx*sx,o.oPosY+G.FAN_AXIS*sy,o.oPosZ+dz*sx,ak.turn,yaw+0x4000,
0x4000,sx)
else
place(cw,o.oPosX,o.oPosY+(G.FAN_H-22)*sy,o.oPosZ,0,ak.turn,0,sx)
end
local L=gLakituState
local near=L~=nil and aN(L.pos.x,L.pos.y,L.pos.z,o.oPosX,o.oPosY,o.oPosZ)<4000
for i=1,3 do
local g=part(ak,1+i,(on and near)and G.model("wind")or nil)
if g~=nil then
local phase=((G.frame*0.012+i/3+ak.id*0.13)%1)
local cx=phase*(aD(ak,"rch")or 7)*G.CELL*0.8*sy
local off=((i-2)*50)*sx
local scale=sx*(0.8+0.4*math.sin(phase*math.pi))
if bl then
local eO,eP=P(o,off,cx+40)
place(g,o.oPosX+eO,o.oPosY+(G.FAN_AXIS+(i-2)*30)*sy,o.oPosZ+eP,0x4000,yaw,0,scale)
else
local eQ,eR=P(o,off,(i-2)*30)
place(g,o.oPosX+eQ,o.oPosY+(G.FAN_H+10)*sy+cx,o.oPosZ+eR,0,G.frame*0x200+i*0x5000,0,
scale)
end
end
end
end
local function cl(m)
R("fan",function(d2)
local w=G.wind_at(d2,m.pos.x,m.pos.y+G.BODY,m.pos.z)
if w==nil then return false end
if w.up then
if not aq(m)then
set_mario_action(m,ACT_FREEFALL,0)
m.vel.y=14
end
m.vel.y=math.min(30,(tonumber(m.vel.y)or 0)+4+3.4*w.k*w.power)
else
m.pos.x,m.pos.z=m.pos.x+w.dx*w.push,m.pos.z+w.dz*w.push
end
m.peakHeight=m.pos.y
G.stats.fans=G.stats.fans+1
return true
end)
end
local function bW(o)
o.oFlags=aB(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oCollisionDistance=1600
o.oDrawingDistance=20000
o.oInteractType=0
o.oIntangibleTimer=-1
end
local cQ={junction=a0,cap=b3,pullstar=a1,
grav=bN,boost=bo,belt=bP,warpbox=a8,ring=bU,
fan=ca}
G.KINDS={"junction","cap","pullstar","grav","boost","belt","warpbox","ring","fan"}
for _,kind in ipairs(G.KINDS)do
local frame=cQ[kind]
local bhv=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,bW,function(o)frame(o)end,
"of ft "..kind)
G.BHV[kind]=bhv
if bhv~=nil then a4[bhv]=kind end
end
function G.update()
G.frame=G.frame+1
for name,rate in pairs(am)do
b0(name,rate)
am[name]=nil
end
if G.frame%G.BELT_LOOK==0 then bq()end
if#T>0 then br()end
end
function G.before_mario(m)
if m==nil or m.playerIndex~=0 then return end
G.hub_frame(m)
bn(m)
bM(m)
bT(m)
if m.action==G.ACT_PULL or m.action==G.ACT_WARP or m.action==G.ACT_PIPE_IN then
return
end
local F=fp()
if F~=nil and m.action==F.ACT_PIPE then return end
bO(m)
bp(m)
bQ(m)
cl(m)
b8(m)
end
function G.revert_grav(any)
local du,M=G.io.gravity()
if du==nil or type(du.choose_dir)~="function"or M==nil then return false end
if not any and not G.gravMine then return false end
G.gravMine=false
if type(du.pad_revert)=="function"and du.pad_revert()then return true end
if du.dir==M.DOWN and not any then return true end
return du.choose_dir(M.DOWN)~=false
end
function G.died(m)
if m~=nil and m.playerIndex==0 then G.revert_grav(false)end
end
function G.forget()
G.revert_grav(false)
for id,d3 in pairs(aC)do ap(d3);aC[id]=nil end
G.hub,G.pull,G.warp,G.enter,G.boost,G.aim=nil,nil,nil,nil,nil,nil
G.warpBlock,a2=nil,nil
for k in pairs(aW)do aW[k]=nil end
for k in pairs(aQ)do aQ[k]=nil end
for i=#T,1,-1 do T[i]=nil end
for k in pairs(al)do al[k]=nil end
for k in pairs(aF)do aF[k]=nil end
end
function G.unload(o)
if o==nil then return end
local id=G.io.id_of(o)
local cb=id~=0 and aC[id]or nil
if cb~=nil and cb.o==o then
ap(cb)
for dq,p in pairs(cb.parts)do if aI(cb,dq,p)then obj_mark_for_deletion(p)end end
aC[id]=nil
end
end
G.soc_drop=ap
local function V(name,value,model)return{name,value,model}end
G.ROWS={
{key="ftjunction",name="Pipe Junction",kind="junction",model=G.MODELS.junction,foot=100,
family="retired",tags="pipe junction branch switch tube onoff",src="pipe",
help="put clear pipe openings on its ports; a rider goes out where the stick points, or where ON/OFF says",
variants={V("free: the stick picks the way",0),V("ON goes left, OFF goes right",1)}},
{key="ftpipecap",name="Pipe Cap",kind="cap",model=G.MODELS.cap,foot=100,family="retired",
tags="pipe cap end close stop tube",help="put it on a clear pipe opening: riders come back the way they went"},
{key="ftpullstar",name="Pull Star",kind="pullstar",model=G.MODELS.pullstar,foot=120,
tags="pull star grab fly launch",help="look at it, hold Z and press B (keep B held): it pulls you to it, you float there and drop"},
{key="ftgravpad",name="Gravity Pad",kind="grav",model=G.name("grav","up"),square=true,snap=G.CELL,
tags="gravity flip pad arrow wall ceiling",help="touch it and your gravity turns its way; the white one puts it back down",
variants={V("up",0,G.name("grav","up")),V("north",1,G.name("grav","n")),V("east",2,G.name("grav","e")),
V("south",3,G.name("grav","s")),V("west",4,G.name("grav","w")),V("back down",5,G.name("grav","down"))}},
{key="ftboost",name="Boost Pad",kind="boost",model=G.MODELS.boost,square=true,snap=G.CELL,
tags="boost speed dash pad arrow",help="run over it and it throws you along its arrows"},
{key="ftbelt",name="Conveyor",kind="belt",model=G.name("belt","1f"),square=true,snap=G.CELL,
tags="conveyor belt move carry onoff",src="belt",
help="carries whoever stands on it; put them in a row for a long belt",
variants={V("slow",0,G.name("belt","1f")),V("medium",1,G.name("belt","2f")),V("fast",2,G.name("belt","3f")),
V("slow, ON ahead / OFF back",3,G.name("belt","1f")),V("medium, ON ahead / OFF back",4,G.name("belt","2f")),
V("fast, ON ahead / OFF back",5,G.name("belt","3f"))}},
{key="ftwarpbox",name="Warp Box",kind="warpbox",model=G.name("warpbox","cyan"),square=true,snap=G.CELL,
tags="warp teleport box pair travel",src="warp",
help="step in and come out of the other box of its colour",
variants={V("cyan",0,G.name("warpbox","cyan")),V("magenta",1,G.name("warpbox","magenta")),
V("lime",2,G.name("warpbox","lime")),V("amber",3,G.name("warpbox","amber")),
V("violet",4,G.name("warpbox","violet")),V("white",5,G.name("warpbox","white"))}},
{key="ftring",name="Dash Ring",kind="ring",model=G.MODELS.ring,foot=166,
tags="ring dash boost fly hoop",help="go through it and it speeds you on",
variants={V("dash",0,G.MODELS.ring),V("launch: throws you up",1,G.MODELS.ringup)}},
{key="ftfan",name="Fan",kind="fan",model=G.MODELS.fan,tags="fan wind updraft blow onoff",src="wind",
help="blows players and light things up or along",
variants={V("updraft",0,G.MODELS.fan),V("side wind",1,G.MODELS.fanside),
V("updraft, on with ON",2,G.MODELS.fan),V("side wind, on with ON",3,G.MODELS.fanside),
V("updraft, on with OFF",4,G.MODELS.fan),V("side wind, on with OFF",5,G.MODELS.fanside)}},
}
function G.pipe_variants()
return 0
end
hook_event(HOOK_UPDATE,G.update,{group="FREE",lend="of_forgetravel.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.before_mario,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgetravel.lua"})
hook_event(HOOK_ON_HUD_RENDER,function()G.draw_hud()end,{group="FREE",lend="of_forgetravel.lua"})
hook_event(HOOK_ON_DEATH,G.died,{group="FREE",lend="of_forgetravel.lua"})
hook_event(HOOK_ON_LEVEL_INIT,G.forget,{group="FREE",lend="of_forgetravel.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,G.unload,{group="FREE",lend="of_forgetravel.lua"})
do
local a3=0
local bs=function(c7)for dr,p in pairs(c7.parts or{})do if G.part_ours(c7,dr,p)then obj_mark_for_deletion(p)end end end
hook_event(HOOK_UPDATE,function()
a3=a3+1
if a3%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(G.recs,bs)end
end,{group="FREE",lend="of_forgetravel.lua"})
end
function G.ghost_look(entry)
local kind=entry~=nil and G.KIND_OF~=nil and G.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local S=OF.spawner
local v=S~=nil and type(S.chosen)=="function"and S.chosen(entry)or nil
local byte=math.floor(tonumber(v~=nil and v.value or 0)or 0)
local parts={}
local function by(name)return function()return J(name)end end
if kind=="junction"then
parts[1]={model=function()return G.model("junctionarr")end}
elseif kind=="grav"then
parts[1]={model=by(G.name("gravarr",G.GRAV_KEYS[byte%6])),y=G.PAD_H+34}
elseif kind=="belt"then
parts[1]={model=function()return G.model("beltend")end,z=G.CELL/2}
parts[2]={model=function()return G.model("beltend")end,z=-G.CELL/2,yaw=0x8000}
elseif kind=="warpbox"then
parts[1]={model=by(G.name("swirl",G.BOX_COLOURS[byte%6]or"cyan")),y=12}
elseif kind=="fan"then
if byte%2==1 then
parts[1]={model=function()return G.model("fanblade")end,y=G.FAN_AXIS,z=G.FAN_H/2-20,
yaw=0x4000,roll=0x4000}
else
parts[1]={model=function()return G.model("fanblade")end,y=G.FAN_H-22}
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
local model=J(r.model)
if bhv~=nil and model~=nil then
local variants=nil
if r.variants~=nil then
variants={}
for _,v in ipairs(r.variants)do
variants[#variants+1]={name=v[1],value=v[2],model=J(v[3])or model}
end
end
local row={key=r.key,name=r.name,bhv=bhv,model=model,square=r.square,snap=r.snap,
foot=r.foot,pipe=r.pipe,family=r.family or"travel",tags=r.tags,body="TH",src=r.src,
help=r.help,variants=variants,props=G.SCHEMA[r.kind],ghost_look=G.ghost_look}
G.KIND_OF=G.KIND_OF or{}
G.KIND_OF[r.key]=r.kind
if S.add_row(row)then
n=n+1
local eS=OF.forgeprops
if row.props~=nil and eS~=nil and type(eS.register)=="function"then eS.register(r.key,row.props)end
end
if S.SIZELESS~=nil and(r.kind=="cap"or r.kind=="junction")then S.SIZELESS[r.key]=true end
end
end
G.pipe_variants()
G.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if G.rowsAdded==nil then G.add_rows()end
end,{group="FREE",lend="of_forgetravel.lua"})
function G.ready()
return G.BHV.junction~=nil and type(G.pipe_end)=="function"
end
