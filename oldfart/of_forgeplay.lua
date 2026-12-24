OF=OF or{}
OF.forgeplay=OF.forgeplay or{}
local G=OF.forgeplay
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local J=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function bP()return OF.arms end
local function hits()return OF.hits end
local function bs()return OF.anim end
local function c5()return OF.rides end
local function input()return OF.input end
local function aG()return OF.camfeel end
local function hud()return OF.hud end
local function dI()return OF.camset end
local function dJ()return OF.cheats end
local function cu()return OF.notify end
local function aY()return OF.slots end
local function spawner()return OF.spawner end
local function cv()return OF.replay end
local function gamemodes()return OF.gamemodes end
local function bd()return OF.forge~=nil and OF.forge.open==true end
local function cf(o)return OF.forge~=nil and OF.forge.held==o end
local function dv()return OF.forgeix end
local function ei(o)return tonumber(o.oSyncID)or 0 end
local function O(index)
return not OF.groups.affects(index)
end
local function bQ(what,data)
OF.util.send_to_player(what,OF.packet_stamp(data))
end
G.GRIP_OUT=7.0
G.GRIP_UP=0.0
G.GRIP_BACK=20.0
G.POST_UNIT=10.0
G.SLEEVE_TOP=18.0
G.MUZZLE_Z=84.0
G.FLIP_THICK=16.0
G.PIVOT_REST=64.0
G.K=4
local function now()return get_global_timer~=nil and get_global_timer()or 0 end
local iO=setmetatable({},{__mode="k"})
local function xo(o)
local t=iO[o]
if t==nil then
t={}
iO[o]=t
end
return t
end
G.xo=xo
local function bf(a)return math.floor(a)%65536 end
local function am(a)
a=bf(a)
return a>=0x8000 and a-0x10000 or a
end
local function bg(from,to)
local d=(to-from)%0x10000
if d>=0x8000 then d=d-0x10000 end
return d
end
local function ad(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function aH(fW)return fW*math.pi/0x8000 end
local ay={}
function G.model(geo)
if ay[geo]~=nil then return ay[geo]or nil end
ay[geo]=false
local id=at_load("smlua_model_util_get_id",geo)
if type(id)~="number"or(E_MODEL_ERROR_MODEL~=nil and id==E_MODEL_ERROR_MODEL)then return nil end
ay[geo]=id
return id
end
function G.forget_model(geo)ay[geo]=nil end
G.in_round=O
local function aA(ej)
local here=gNetworkPlayers[0]
return ej~=nil and here~=nil and ej.currLevelNum==here.currLevelNum
and ej.currAreaIndex==here.currAreaIndex and ej.currActNum==here.currActNum
end
G.SCAN=10
G.SCAN_EMPTY=30
local bK={}
local cQ={}
local function T(bhv)
if bhv==nil then return cQ end
local s=bK[bhv]
local t=now()
local fX=(s~=nil and#s.list==0)and G.SCAN_EMPTY or G.SCAN
if s==nil or t-s.at>=fX or t<s.at then
local list={}
local o=J.optional("obj_get_first_with_behavior_id",nil,bhv)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
list[#list+1]=o
o=J.optional("obj_get_next_with_same_behavior_id",nil,o)
end
s={at=t,list=list}
bK[bhv]=s
end
local out=nil
for _,o in ipairs(s.list)do
if(o.activeFlags or 0)~=0 then
out=out or{}
out[#out+1]=o
end
end
return out or cQ
end
G.each_of=T
function G.forget_scans()
for k in pairs(bK)do bK[k]=nil end
end
G.drawn={}
G.drawRun=0
local bh={x=0,y=0,z=0}
local function show(name,model,x,y,z,c6,yaw,dK,fi,hj,hk)
local hl=gamemodes()
if model==nil or hl==nil or type(hl.show_token)~="function"then return nil end
bh.x,bh.y,bh.z=x,y,z
local token=hl.show_token(name,model,bh)
if token==nil then return nil end
G.drawn[name]=G.drawRun
token.oPosX,token.oPosY,token.oPosZ=x,y,z
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=am(c6 or 0),am(yaw or 0),am(dK or 0)
J.optional("obj_scale_xyz",nil,token,fi or 1,hj or fi or 1,hk or fi or 1)
if token.oDrawingDistance~=nil then token.oDrawingDistance=20000 end
local bA=token.header~=nil and token.header.gfx or nil
if bA~=nil and bA.pos~=nil then
bA.pos.x,bA.pos.y,bA.pos.z=x,y,z
bA.angle.x,bA.angle.y,bA.angle.z=am(c6 or 0),am(yaw or 0),am(dK or 0)
end
return token
end
G.show=show
local function sweep()
local run=G.drawRun
for name,at in pairs(G.drawn)do
if at~=run then
if gamemodes()~=nil and type(gamemodes().hide_token)=="function"then
gamemodes().hide_token(name)
end
G.drawn[name]=nil
end
end
end
G.sweep=sweep
G.puffs={}
G.PUFFS_MAX=48
function G.puff(model,x,y,z,scale,frames)
if model==nil or not J.asks(aY(),"spawn_non_sync")or id_bhvStaticObject==nil then return nil end
local bL=G.puffs
if#bL>=G.PUFFS_MAX then
local old=table.remove(bL,1)
if old.o~=nil then J.optional("obj_mark_for_deletion",nil,old.o)end
end
local o=aY().spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
if o==nil then return nil end
J.optional("obj_scale",nil,o,scale or 1)
if J.asks(cv(),"track")then cv().track(o,model)end
bL[#bL+1]={o=o,left=frames or 4}
return o
end
function G.puffs_frame()
local bM=G.puffs
for i=#bM,1,-1 do
local p=bM[i]
p.left=p.left-1
if p.left<=0 then
if p.o~=nil then J.optional("obj_mark_for_deletion",nil,p.o)end
table.remove(bM,i)
end
end
return#bM
end
G.GUN_YAW=0x3600
G.GUN_PITCH={-20,30}
G.GUN_REACH=150
G.GUN_TURN=0x1C0
G.GUN_LIFT=1.6
G.GUN_GAP=4
G.GUN_RANGE=9000
G.GUN_HURT=2
G.GUN_WEAPON="hmg"
G.GUN_BLOCK_REACH=40
function G.gun_units()
local A=bP()
local w=A~=nil and A.WEAPONS~=nil and A.WEAPONS[G.GUN_WEAPON]or nil
if w~=nil and J.asks(A,"wheel_units")then
return math.max(G.GUN_HURT,A.wheel_units(w.near))
end
return G.GUN_HURT
end
G.GUN_HIT_GAP=8
G.GUN_RATE=12
G.GUN_CLIP="of_fp_gun_hold"
G.GUN_PHASES=6
G.GUN_BREATH=14
G.GUN_KICK={[4]=2.5,[5]=1.0}
G.GUN_CAM={back=250,up=30,side=88,aim=2600}
G.PACKET_GUN_HIT="fpgunhit"
local function cR(o)
if o==nil then return end
J.optional("obj_scale",nil,o,1/G.K)
o.oInteractType=0
o.oIntangibleTimer=-1
o.oFlags=J.asks(J,"add_flag")and J.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
or o.oFlags
o.oDrawingDistance=20000
end
local function cS(o)
if o==nil then return end
local base=G.model("of_fp_gun_base_geo")
if base~=nil and o.header~=nil and o.header.gfx~=nil and xo(o).wore~=base then
if J.asks(aY(),"set_model")then aY().set_model(o,base)end
xo(o).wore=base
end
J.optional("obj_scale",nil,o,1/G.K)
end
G.GUN_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,cR,cS,"of fp gun")
G.ACT_GUN=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0))
local ax,aq=1<<17,1<<6
function G.gun_pack(id,ek,dL)
local p=ad(math.floor(ek-G.GUN_PITCH[1]+0.5),0,aq-1)
return(math.floor(id)%ax)+p*ax+(dL and ax*aq or 0)
end
function G.gun_unpack(arg)
arg=math.floor(tonumber(arg)or 0)
local id=arg%ax
local p=(arg//ax)%aq
local dM=(arg//(ax*aq))%2==1
return id,p+G.GUN_PITCH[1],dM
end
function G.guns()
local out=nil
for _,o in ipairs(T(G.GUN_BHV))do
out=out or{}
out[#out+1]={o=o,id=ei(o),x=o.oPosX,y=o.oPosY,z=o.oPosZ,
yaw=o.oFaceAngleYaw or 0}
end
return out or cQ
end
local function aB(id)
for _,g in ipairs(G.guns())do
if g.id==id then return g end
end
return nil
end
local me=nil
function G.gunner()return me end
function G.gunner_of(id)
if id==nil or id==0 then return nil end
if me~=nil and me.id==id then return 0 end
for i=1,(MAX_PLAYERS or 16)-1 do
local m,fj=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and fj~=nil and fj.connected and G.ACT_GUN~=nil and m.action==G.ACT_GUN
and aA(fj)and G.gun_unpack(m.actionArg)==id then
return i
end
end
return nil
end
local bR={0,G.PIVOT_REST,45}
function G.gun_row(m)
local A=bs()
if A==nil or A.CLIPS==nil then return bR end
local name=type(A.cut_for)=="function"and A.cut_for(m,G.GUN_CLIP)or G.GUN_CLIP
local row=A.CLIPS[name]
local g=row~=nil and row.grips~=nil and row.grips[1]or nil
return g or bR
end
function G.gun_feet(g,row,yaw)
local s,c=math.sin(aH(yaw)),math.cos(aH(yaw))
local x,z=row[1]*c+row[3]*s,-row[1]*s+row[3]*c
return g.x-x,g.y,g.z-z
end
function G.gun_muzzle(hm,py,hn,yaw,c7)
local fk,sp=math.cos(math.rad(c7)),math.sin(math.rad(c7))
local fY,fZ=math.sin(aH(yaw)),math.cos(aH(yaw))
local dx,dy,dz=fY*fk,sp,fZ*fk
local ho,hp,hq=-fY*sp,fk,-fZ*sp
local cg=G.MUZZLE_Z
return hm+dx*cg+ho*1.5,py+dy*cg+hp*1.5,hn+dz*cg+hq*1.5,dx,dy,dz
end
function G.automatic(m)
return J.action_group(m.action or 0)==J.action_group(ACT_GROUP_AUTOMATIC or 0)
end
function G.gun_try_mount(m)
local d=G.gun_door(m)
if d==nil then return false end
return G.gun_mount(m,d.g)
end
function G.gun_door(m)
if me~=nil or m==nil or m.playerIndex~=0 or G.ACT_GUN==nil or G.GUN_BHV==nil then return nil end
if O(0)then return nil end
if J.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if J.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if G.automatic(m)or m.heldObj~=nil then return nil end
local row=G.gun_row(m)
local best,f_=nil,G.GUN_REACH*G.GUN_REACH
for _,g in ipairs(G.guns())do
if math.abs(m.pos.y-g.y)<120 and G.gunner_of(g.id)==nil then
local d=(m.pos.x-g.x)^2+(m.pos.z-g.z)^2
local el,_,eo=G.gun_feet(g,row,g.yaw)
local ds=(m.pos.x-el)^2+(m.pos.z-eo)^2
d=math.min(d,ds)
if d<f_ then best,f_=g,d end
end
end
if best==nil then return nil end
return{g=best,x=best.x,y=best.y,z=best.z}
end
function G.gun_mount(m,g)
local dN=math.floor(math.atan(g.x-m.pos.x,g.z-m.pos.z)*0x8000/math.pi)%0x10000
local f0=ad(bg(g.yaw,dN),-G.GUN_YAW,G.GUN_YAW)
me={id=g.id,o=g.o,home=g.yaw,yaw=bf(g.yaw+f0),pitch=0,fireAt=0,
firing=false,firedAt=-99,shots=0,ease=0,tick=0,from={x=m.pos.x,z=m.pos.z}}
set_mario_action(m,G.ACT_GUN,G.gun_pack(g.id,0,false))
J.optional("play_sound",nil,SOUND_GENERAL_OPEN_CHEST or SOUND_ACTION_METAL_STEP or 0,
m.marioObj.header.gfx.cameraToObject)
if J.asks(cu(),"show")then
cu().show("Stick aims, B fires - Y steps off","info",4)
end
return true
end
function G.gun_dismount(m,why)
if me==nil then return false end
local was=me
me=nil
if m~=nil and G.ACT_GUN~=nil and m.action==G.ACT_GUN then
local yaw=was.yaw
m.pos.x=m.pos.x-math.sin(aH(yaw))*30
m.pos.z=m.pos.z-math.cos(aH(yaw))*30
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=am(yaw)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)
if bs()~=nil and type(bs().let_go)=="function"then bs().let_go(m)end
if J.camera_behind_soon~=nil then J.camera_behind_soon()end
end
return true
end
function G.gun_fire(m,hr,py,hs)
local ex,ey,ez,dx,dy,dz=G.gun_muzzle(hr,py,hs,me.yaw,me.pitch)
me.shots=(me.shots or 0)+1
local k=me.shots
local dO=0.006
dx=dx+math.sin(k*2.399)*dO
dy=dy+math.cos(k*1.711)*dO
dz=dz+math.sin(k*0.913)*dO
local l=math.sqrt(dx*dx+dy*dy+dz*dz)
dx,dy,dz=dx/l,dy/l,dz/l
local aZ=G.GUN_RANGE
local wall=J.optional("collision_find_surface_on_ray",nil,ex,ey,ez,
dx*aZ,dy*aZ,dz*aZ)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local hx,hy,hz=wall.hitPos.x-ex,wall.hitPos.y-ey,wall.hitPos.z-ez
aZ=math.sqrt(hx*hx+hy*hy+hz*hz)
end
local A=bP()
local kind,what,best=nil,nil,aZ
local H=hits()
local b3=H~=nil and type(H.ray)=="function"and H.ray(ex,ey,ez,dx,dy,dz,aZ,{pad=30})or nil
if b3~=nil then kind,what,best=b3.kind,b3.o or b3.seat or b3.a,b3.t end
if J.asks(A,"trace")then
local dP,ch=A.trace(ex,ey,ez,dx,dy,dz,best,14)
if dP~=nil and dP.localIndex~=nil and ch~=nil and ch<best then
kind,what,best="player",dP.localIndex,ch
end
end
local fm,fo,fp=ex+dx*best,ey+dy*best,ez+dz*best
if kind~=nil then me.hitAt=me.tick end
G.round_fire(ex,ey,ez,dx,dy,dz,best,false)
if J.asks(A,"play")then A.play("hmg")end
if J.asks(A,"muzzle_light")then A.muzzle_light(ex,ey,ez)end
if kind=="enemy"and H~=nil then
H.enemy(what,fm,fo,fp,1)
elseif kind=="parked"and H~=nil then
H.parked(what)
elseif kind=="player"then
if J.asks(A,"lobby_harm_ok")and A.lobby_harm_ok()and not O(what)then
local f1=gNetworkPlayers[what]
if f1~=nil then
bQ(what,{ofp=G.PACKET_GUN_HIT,
k=network_global_index_from_local(0),v=f1.globalIndex,
x=math.floor(ex),y=math.floor(ey),z=math.floor(ez)})
end
elseif J.asks(A,"fx_impact")then
local v=gMarioStates[what]
if v~=nil and v.pos~=nil then A.fx_impact(v.pos.x,v.pos.y+90,v.pos.z)end
end
elseif kind==nil and wall~=nil and wall.surface~=nil and J.asks(A,"fx_impact")then
A.fx_impact(fm,fo,fp)
end
if kind==nil and wall~=nil and wall.surface~=nil then
local I=dv()
if I~=nil and type(I.hit_blocks)=="function"then I.hit_blocks(fm,fo,fp,G.GUN_BLOCK_REACH,"blast")end
end
return true,kind,what
end
G.CROSS={arm=14,gap=5,thick=3,hitFrames=12,tick=9}
function G.gun_aim()
if me==nil or G.ACT_GUN==nil then return nil end
local m=gMarioStates[0]
if m==nil or m.action~=G.ACT_GUN then return nil end
local g=aB(me.id)
if g==nil then return nil end
local row=G.gun_row(m)
local dQ,dR,dS,dx,dy,dz=G.gun_muzzle(g.x,g.y+row[2],g.z,me.yaw,me.pitch)
local a_=G.GUN_RANGE
local wall=J.optional("collision_find_surface_on_ray",nil,dQ,dR,dS,
dx*a_,dy*a_,dz*a_)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local f2,f3,f4=wall.hitPos.x-dQ,wall.hitPos.y-dR,wall.hitPos.z-dS
a_=math.sqrt(f2*f2+f3*f3+f4*f4)
end
local kind,what,best=nil,nil,a_
local H,A=hits(),bP()
local b4=H~=nil and type(H.ray)=="function"and H.ray(dQ,dR,dS,dx,dy,dz,a_,{pad=30})or nil
if b4~=nil then kind,what,best=b4.kind,b4.o or b4.seat or b4.a,b4.t end
if J.asks(A,"trace")then
local dT,ci=A.trace(dQ,dR,dS,dx,dy,dz,best,14)
if dT~=nil and dT.localIndex~=nil and ci~=nil and ci<best then
kind,what,best="player",dT.localIndex,ci
end
end
local c8=kind=="enemy"or kind=="parked"
if kind=="player"then
c8=J.asks(A,"lobby_harm_ok")and A.lobby_harm_ok()and not O(what)
end
return dQ+dx*best,dR+dy*best,dS+dz*best,kind,c8
end
local a0,a5={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_gun_cross()
local x,y,z,kind,ep=G.gun_aim()
G.crossShown=nil
if x==nil then return false end
local H=hud()
if H==nil or type(H.rect)~="function"then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
a0.x,a0.y,a0.z=x,y,z
if not J.world_screen(a0,a5)then return false end
local CS=dI()
local k=CS~=nil and type(CS.value)=="function"and tonumber(CS.value("f_crosssize"))or 1
local C=G.CROSS
local b5,cw,t=math.floor(C.arm*k+0.5),math.floor(C.gap*k+0.5),math.max(2,math.floor(C.thick*k))
local fq=(me.tick or 0)<(me.fireAt or 0)and not me.firing
local col={255,255,255}
local state="ink"
if fq then col,state={150,150,150},"cold"end
if ep then col,state={235,70,60},"target"end
local cT,cU=math.floor(a5.x),math.floor(a5.y)
local function c9(f5,by,f6,f7)
H.rect(f5-1,by-1,f6+2,f7+2,"outline",150)
H.rect(f5,by,f6,f7,col,235)
end
c9(cT-cw-b5,cU-t/2,b5,t)
c9(cT+cw,cU-t/2,b5,t)
c9(cT-t/2,cU-cw-b5,t,b5)
c9(cT-t/2,cU+cw,t,b5)
H.rect(cT-1,cU-1,2,2,col,235)
local cj=(me.tick or 0)-(me.hitAt or-999)
if cj>=0 and cj<C.hitFrames then
local a=math.floor(255*(1-cj/C.hitFrames))
local r0,d=cw+2,C.tick*k
for _,ht in ipairs({-1,1})do
for _,hu in ipairs({-1,1})do
for step=0,math.floor(d)do
H.rect(cT+ht*(r0+step)-1,cU+hu*(r0+step)-1,2,2,{255,255,255},a)
end
end
end
state=state.."+hit"
end
G.crossShown={x=cT,y=cU,state=state,kind=kind,at=J.optional("get_global_timer",0)}
return true
end
function G.gun_frame(m)
if m==nil or m.playerIndex~=0 then return false end
local c=m.controller
if c==nil then return false end
local cV=Y_BUTTON or 0x0080
if me==nil then
if G.GUN_BHV==nil or not J.has_flag(c.buttonPressed or 0,cV)then return false end
return J.asks(c5(),"frame")and c5().frame(m)or false
end
if G.ACT_GUN==nil or m.action~=G.ACT_GUN then
me=nil
return false
end
local g=aB(me.id)
if g==nil or O(0)then return G.gun_dismount(m,"gone")end
local other=nil
for i=1,(MAX_PLAYERS or 16)-1 do
local o,eq=gMarioStates[i],gNetworkPlayers[i]
if o~=nil and eq~=nil and eq.connected and o.action==G.ACT_GUN and aA(eq)
and G.gun_unpack(o.actionArg)==me.id then
other=eq
end
end
local mine=gNetworkPlayers[0]
if other~=nil and mine~=nil and other.globalIndex<mine.globalIndex then
return G.gun_dismount(m,"taken")
end
local dw,dU=c.buttonPressed or 0,c.buttonDown or 0
if J.has_flag(dw,cV)then
if J.asks(input(),"take")then input().take(m,cV)end
return G.gun_dismount(m,"y")
end
local fs=ad((c.stickX or 0)/64,-1,1)
local sy=ad((c.stickY or 0)/64,-1,1)
if math.abs(fs)<0.12 then fs=0 end
if math.abs(sy)<0.12 then sy=0 end
local eZ,e_=1,1
if J.asks(aG(),"sign_x")then eZ,e_=aG().sign_x(),aG().sign_y()end
local turn=-fs*G.GUN_TURN*eZ
local cW=sy*G.GUN_LIFT*e_
if J.asks(aG(),"look_input")then
local lt,ll,hv,hw=aG().look_input(c)
turn=turn-lt*G.GUN_TURN-hv*12
cW=cW+ll*G.GUN_LIFT+hw*0.12
end
local f8=ad(bg(me.home,me.yaw)+turn,-G.GUN_YAW,G.GUN_YAW)
me.yaw=bf(me.home+f8)
me.pitch=ad(me.pitch+cW,G.GUN_PITCH[1],G.GUN_PITCH[2])
local er=math.floor(tonumber(J.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local cX=J.has_flag(dU,B_BUTTON or 0x4000)or J.has_flag(dU,R_TRIG or 0x10)
or J.has_flag(er,L_MOUSE_BUTTON or 1)
me.tick=(me.tick or 0)+1
local t=me.tick
me.firing=cX
local row=G.gun_row(m)
local hA,hB,hC=G.gun_feet(g,row,me.yaw)
me.ease=math.min(1,(me.ease or 0)+0.2)
local e=me.ease
m.pos.x=me.from.x+(hA-me.from.x)*e
m.pos.z=me.from.z+(hC-me.from.z)*e
m.pos.y=hB
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=am(me.yaw)
if cX and e>=1 and t>=(me.fireAt or 0)then
me.fireAt=t+G.GUN_GAP
me.firedAt=t
G.gun_fire(m,g.x,g.y+row[2],g.z)
end
m.actionArg=G.gun_pack(me.id,me.pitch,cX and t-(me.firedAt or-99)<=G.GUN_GAP)
if J.asks(input(),"claim_camera")then input().claim_camera(m)end
if J.asks(input(),"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,R_TRIG,Z_TRIG,X_BUTTON})do
if b~=nil then input().take(m,b)end
end
end
if J.asks(input(),"lock_movement")then input().lock_movement(m)end
return true
end
local function b6(m)
if m==nil then return 0 end
local id,es,dV=G.gun_unpack(m.actionArg)
if m.playerIndex~=0 then
local g=aB(id)
if g~=nil then
local hD,hE,hF=G.gun_feet(g,G.gun_row(m),m.faceAngle.y or 0)
m.pos.x,m.pos.y,m.pos.z=hD,hE,hF
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
local pi=ad(math.floor((es-G.GUN_PITCH[1])/5+0.5),0,10)
local phase=0
if dV then phase=4+(math.floor(now()/2)%2)end
local ft=J.asks(bs(),"wear")and bs().wear(m,G.GUN_CLIP,pi*G.GUN_PHASES+phase)
if not ft then
J.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_LEFT or 0)
end
local dW=m.marioBodyState
if dW~=nil then dW.handState=MARIO_HAND_FISTS or 0 end
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local b7=o.header.gfx
b7.pos.x,b7.pos.y,b7.pos.z=m.pos.x,m.pos.y,m.pos.z
b7.angle.x,b7.angle.y,b7.angle.z=0,m.faceAngle.y,0
end
return 0
end
G.act_gun=b6
if G.ACT_GUN~=nil then at_load("hook_mario_action",G.ACT_GUN,{every_frame=b6})end
function G.geometry_allowed(m)
if m==nil or G.ACT_GUN==nil then return nil end
if m.action==G.ACT_GUN then return false end
return nil
end
at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)
local ao={}
local function cx(id)
local n=ao[id]
if n==nil then
n={"fpgunP"..id,"fpgunG"..id}
ao[id]=n
end
return n
end
G.gunDrawn={}
function G.draw_guns()
local dX,gun=G.model("of_fp_gun_post_geo"),G.model("of_fp_gun_geo")
if dX==nil or gun==nil then return 0 end
local n=0
local k=1/G.K
for _,g in ipairs(G.guns())do
local who=G.gunner_of(g.id)
local yaw,aJ,h,ck,aR=g.yaw,0,G.PIVOT_REST,0,false
if who~=nil then
local m=gMarioStates[who]
local row=G.gun_row(m)
h=row[2]
if who==0 and me~=nil then
yaw,aJ,aR=me.yaw,me.pitch,me.firing and(me.tick or 0)-(me.firedAt or-99)<=G.GUN_GAP
else
local _,p,f=G.gun_unpack(m.actionArg)
yaw,aJ,aR=m.faceAngle.y or g.yaw,p,f
end
if aR then ck=G.GUN_KICK[4+(math.floor(now()/2)%2)]or 0 end
end
local d=G.gunDrawn[g.id]
if d==nil then
d={y=h}
G.gunDrawn[g.id]=d
end
d.y=d.y+(h-d.y)*0.35
if math.abs(h-d.y)<0.2 then d.y=h end
local names=cx(g.id)
local fu=math.max(1,d.y-10-10)
show(names[1],dX,g.x,g.y+10,g.z,0,g.yaw,0,k,k*fu/G.POST_UNIT,k)
local hG,hH=math.sin(aH(yaw)),math.cos(aH(yaw))
local f9,hI=math.cos(math.rad(aJ)),math.sin(math.rad(aJ))
local px,py,pz=g.x-hG*f9*ck,g.y+d.y-hI*ck,g.z-hH*f9*ck
show(names[2],gun,px,py,pz,-math.floor(aJ*0x8000/180),yaw,0,k)
if aR and now()%2==0 then
local hJ,hK,hL,hM,hN,hO=G.gun_muzzle(px,py,pz,yaw,aJ)
G.puff(E_MODEL_RED_FLAME or E_MODEL_SPARKLES,hJ+hM*G.FLASH_OUT,hK+hN*G.FLASH_OUT,
hL+hO*G.FLASH_OUT,0.6,2)
end
if aR and who~=0 then
if now()>=(d.nextShot or 0)or now()<(d.nextShot or 0)-G.GUN_GAP then
d.nextShot=now()+G.GUN_GAP
local mx,my,mz,ux,uy,uz=G.gun_muzzle(px,py,pz,yaw,aJ)
local bi=G.GUN_RANGE
local wall=J.optional("collision_find_surface_on_ray",nil,mx,my,mz,
ux*bi,uy*bi,uz*bi)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local ga,gb,gc=wall.hitPos.x-mx,wall.hitPos.y-my,wall.hitPos.z-mz
bi=math.sqrt(ga*ga+gb*gb+gc*gc)
end
G.round_fire(mx,my,mz,ux,uy,uz,bi,wall~=nil and wall.surface~=nil)
end
end
n=n+1
end
return n
end
G.ROUND_SPEED=320
G.ROUNDS_MAX=48
G.ROUND_SCALE=0.9
G.FLASH_OUT=4
G.rounds={}
local aK={}
for i=1,G.ROUNDS_MAX do aK[i]="fpround"..i end
function G.round_fire(x,y,z,dx,dy,dz,et,eu)
local rounds=G.rounds
if#rounds>=G.ROUNDS_MAX then table.remove(rounds,1)end
rounds[#rounds+1]={x=x,y=y,z=z,dx=dx,dy=dy,dz=dz,left=math.max(0,et or 0),
spark=eu==true}
return rounds[#rounds]
end
function G.rounds_frame()
local rounds=G.rounds
if#rounds==0 then return 0 end
local C=dJ()
local model=C~=nil and type(C.tracer_model)=="function"and C.tracer_model()or nil
local n=0
for i=#rounds,1,-1 do
local r=rounds[i]
if r.left<=0 then
if r.spark and J.asks(bP(),"fx_impact")then bP().fx_impact(r.x,r.y,r.z)end
table.remove(rounds,i)
else
n=n+1
if model~=nil and aK[n]~=nil then
local h=math.sqrt(r.dx*r.dx+r.dz*r.dz)
show(aK[n],model,r.x,r.y,r.z,
math.floor(-math.atan(r.dy,math.max(h,0.001))*0x8000/math.pi),
math.floor(math.atan(r.dx,r.dz)*0x8000/math.pi),0,G.ROUND_SCALE)
end
local step=math.min(G.ROUND_SPEED,r.left)
r.x,r.y,r.z=r.x+r.dx*step,r.y+r.dy*step,r.z+r.dz*step
r.left=r.left-step
end
end
return n
end
G.LABEL_REACH=240
G.LABEL_UP=150
function G.use_label_gun(m)
if me~=nil or m==nil or G.ACT_GUN==nil or G.GUN_BHV==nil then return nil end
if O(0)or J.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if J.action_group(m.action or 0)==J.action_group(ACT_GROUP_AUTOMATIC or 0)then return nil end
if bd()then return nil end
local best,gd=nil,G.LABEL_REACH*G.LABEL_REACH
for _,g in ipairs(G.guns())do
if math.abs(m.pos.y-g.y)<120 and G.gunner_of(g.id)==nil then
local d=(m.pos.x-g.x)^2+(m.pos.z-g.z)^2
if d<gd then best,gd=g,d end
end
end
return best
end
local function bt(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function G.gun_camera()
if me==nil then return false end
local m=gMarioStates[0]
local g=aB(me.id)
if m==nil or g==nil then return false end
local C=G.GUN_CAM
local row=G.gun_row(m)
local py=g.y+row[2]
local ge,gf=math.sin(aH(me.yaw)),math.cos(aH(me.yaw))
local up=math.sin(math.rad(me.pitch))
local gg,e0,gh=g.x-ge*C.back-gf*C.side,py+C.up-up*80,g.z-gf*C.back+ge*C.side
local hP,hQ,hR,dx,dy,dz=G.gun_muzzle(g.x,py,g.z,me.yaw,me.pitch)
local gi,gj,gk=hP+dx*C.aim,hQ+dy*C.aim,hR+dz*C.aim
me.cam=me.cam or{p={x=gg,y=e0,z=gh},f={x=gi,y=gj,z=gk}}
local P0,F0=me.cam.p,me.cam.f
P0.x,P0.y,P0.z=gg,e0,gh
F0.x,F0.y,F0.z=gi,gj,gk
local s=gLakituState
if s~=nil then
bt(s.pos,P0.x,P0.y,P0.z);bt(s.curPos,P0.x,P0.y,P0.z);bt(s.goalPos,P0.x,P0.y,P0.z)
bt(s.focus,F0.x,F0.y,F0.z);bt(s.curFocus,F0.x,F0.y,F0.z);bt(s.goalFocus,F0.x,F0.y,F0.z)
s.yaw=am(math.floor(math.atan(F0.x-P0.x,F0.z-P0.z)*0x8000/math.pi))
end
return true
end
function G.gun_forget()
for i=#G.rounds,1,-1 do G.rounds[i]=nil end
for k in pairs(G.gunDrawn)do G.gunDrawn[k]=nil end
for k in pairs(ao)do ao[k]=nil end
me=nil
end
local bj={}
function G.hear_gun_hit(data)
local e1=gNetworkPlayers[0]
if type(data)~="table"or e1==nil or data.v~=e1.globalIndex then return false end
local m=gMarioStates[0]
if m==nil or O(0)then return false end
local A=OF.arms
if not(OF.util.asks(A,"lobby_harm_ok")and A.lobby_harm_ok())then return false end
local from=OF.util.local_from_global(data.k)
if from==nil or from==0 then return false end
local s=gMarioStates[from]
if s==nil or G.ACT_GUN==nil or s.action~=G.ACT_GUN or not aA(gNetworkPlayers[from])then
return false
end
local hS=(s.pos.x-m.pos.x)^2+(s.pos.y-m.pos.y)^2+(s.pos.z-m.pos.z)^2
if hS>(G.GUN_RANGE+600)^2 then return false end
local t=now()
local list=bj[data.k]or{}
local keep={}
for _,at in ipairs(list)do
if t-at<30 and t>=at then keep[#keep+1]=at end
end
if#keep>=G.GUN_RATE then
bj[data.k]=keep
return false
end
keep[#keep+1]=t
bj[data.k]=keep
if OF.hits~=nil and type(OF.hits.ride_kind_of)=="function"and OF.hits.ride_kind_of(0)~=nil then
return OF.hits.take(m,G.gun_units(),s.pos.x,s.pos.y,s.pos.z,false)~=false
end
if(tonumber(m.invincTimer)or 0)>0 then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
m.hurtCounter=math.min((m.hurtCounter or 0)+G.gun_units(),0x7F)
m.invincTimer=G.GUN_HIT_GAP
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if G.ACT_GUN~=nil and m.action==G.ACT_GUN and(m.health or 0)<=0x180 then
G.gun_dismount(m,"hit")
end
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_GUN_HIT,{fields={k="gi",v="gi",x="int?",y="int?",z="int?"}},
G.hear_gun_hit)
end
function G.y_now(m)
return OF.util.asks(OF.rides,"y_now")and OF.rides.y_now(m)or false
end
function G.y_take(m)
if OF.util.asks(OF.rides,"y_take")then OF.rides.y_take(m)end
end
function G.ride_door(m,list,ev,hT,hU,free)
if not OF.util.asks(OF.rides,"door_in")then return nil end
return OF.rides.door_in(m,list,ev,hT,hU,free)
end
function G.label_ok(m)
if m==nil or m.playerIndex~=0 or O(0)then return false end
if OF.forge~=nil and OF.forge.open==true then return false end
if OF.util.asks(OF.spawner,"ride_of")and OF.spawner.ride_of(m)~=nil then return false end
if G.ACT_GUN~=nil and m.action==G.ACT_GUN then return false end
return not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
end
function G.chip_plate_w(word)
local H=OF.hud
word=OF.lang.t(word or"Use")
local ew=H~=nil and type(H.measure)=="function"and H.measure(word,"body")or OF.util.width(word,0.6)
return 7*2+22+8+ew
end
function G.draw_chip_plate(hV,eA,word,da)
local H=OF.hud
if H==nil or type(H.glyph)~="function"or type(H.plate)~="function"then return false end
local bS,pad,e2=22,7,8
word=OF.lang.t(word or"Use")
local eB=type(H.measure)=="function"and H.measure(word,"body")or OF.util.width(word,0.6)
local w=pad*2+bS+e2+eB
local h=pad*2+bS
local x,y=math.floor(hV-w/2),math.floor(eA-h)
H.plate(x,y,w,h,{alpha=1})
H.glyph(da or"use",x+pad,y+pad,bS,255)
if type(H.text_mid)=="function"then
H.text_mid(word,x+pad+bS+e2,y+pad+bS/2,"body","ink",255,"left")
end
G.labelShown={word=word,glyph=da or"use",at=OF.util.optional("get_global_timer",0)}
return true
end
function G.ride_label(m)
return OF.util.asks(OF.rides,"ride_label")and OF.rides.ride_label(m)or nil
end
function G.vehicle_use_label(m)
if not G.label_ok(m)then return nil end
return OF.util.asks(OF.rides,"use_label")and OF.rides.use_label(m)or nil
end
local a1,a6={x=0,y=0,z=0},{x=0,y=0,z=0}
G.RIDE_LABEL_FOOT=0.86
local pick={at=nil,pass=nil,inside=nil,drop=false,g=nil}
G.usePick=pick
function G.use_pick(m)
local t=now()
local pass=OF.hudPass or 0
if pick.at==t and pick.pass~=pass then return pick end
pick.at,pick.pass=t,pass
pick.drop,pick.g=false,nil
pick.inside=G.ride_label(m)
if pick.inside~=nil then return pick end
pick.drop=OF.util.asks(OF.arms,"drop_ready")and OF.arms.drop_ready(m)~=nil
local g=G.use_label_gun(m)or G.use_label_juke(m)
if g==nil and OF.pinball~=nil and type(OF.pinball.use_label)=="function"then
g=OF.pinball.use_label(m)
end
if g==nil and OF.util.asks(OF.cabinet,"use_label")then g=OF.cabinet.use_label(m)end
if g==nil and OF.reels~=nil and type(OF.reels.use_label)=="function"then g=OF.reels.use_label(m)end
if g==nil then g=G.vehicle_use_label(m)end
if g==nil and OF.util.asks(OF.tables,"use_label")then g=OF.tables.use_label(m)end
if g==nil and OF.util.asks(OF.ttcore,"use_label")then g=OF.ttcore.use_label(m)end
if g==nil and OF.util.asks(OF.machines,"use_label")then g=OF.machines.use_label(m)end
pick.g=g
return pick
end
function G.draw_use_label()
local m=gMarioStates[0]
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return false end
local p=G.use_pick(m)
local inside=p.inside
if inside~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if inside.also==nil then
return G.draw_chip_plate(sw/2,sh*G.RIDE_LABEL_FOOT,inside.word,inside.glyph)
end
local e3=16
local wa,wb=G.chip_plate_w(inside.word),G.chip_plate_w(inside.also.word)
local gl=sw/2-(wa+e3+wb)/2
G.draw_chip_plate(gl+wa/2,sh*G.RIDE_LABEL_FOOT,inside.word,inside.glyph)
local eC=G.labelShown
G.draw_chip_plate(gl+wa+e3+wb/2,sh*G.RIDE_LABEL_FOOT,inside.also.word,inside.also.glyph)
G.labelAlso,G.labelShown=G.labelShown,eC
return true
end
if p.drop then
djui_hud_set_resolution(RESOLUTION_DJUI)
local hW,hX=djui_hud_get_screen_width(),djui_hud_get_screen_height()
G.draw_chip_plate(hW/2,hX*G.RIDE_LABEL_FOOT,"Drop","dpadleft")
G.dropShown=G.labelShown
end
local g=p.g
if g==nil then return false end
a1.x,a1.y,a1.z=g.x,g.y+(g.up or G.LABEL_UP),g.z
djui_hud_set_resolution(RESOLUTION_DJUI)
if not OF.util.world_screen(a1,a6)then return false end
return G.draw_chip_plate(a6.x,a6.y,g.word or"Use",g.glyph)
end
G.SLING_REACH=110
G.SLING_CHARGE=14
G.SLING_SPEED=52
G.SLING_FRAMES={22,110}
G.SLING_ARCS={300,600,1000,1600,2400}
G.SLING_DEFAULT={dist=1600,arc=600}
G.SLING_AGAIN=30
G.SLING_SHOW=3000
G.SLING_DASHES=16
G.PACKET_SLING="fpsling"
local SF=0x51
local a3=0x5A51
local function aa(o,i)
if type(obj_get_field_s32)~="function"then return 0 end
return math.floor(tonumber(obj_get_field_s32(o,SF+i))or 0)
end
local function U(o,i,v)
if type(obj_set_field_s32)~="function"then return end
obj_set_field_s32(o,SF+i,math.floor(v))
end
function G.sling_read(o)
if o==nil then return nil end
if G.is_pipe(o)then return G.pipe_read(o)end
if G.is_pool(o)then return G.pool_read(o)end
if aa(o,0)~=a3 then
local yaw=o.oFaceAngleYaw or 0
return{dx=math.floor(math.sin(aH(yaw))*G.SLING_DEFAULT.dist),dy=0,
dz=math.floor(math.cos(aH(yaw))*G.SLING_DEFAULT.dist),arc=G.SLING_DEFAULT.arc}
end
return{dx=aa(o,1),dy=aa(o,2),dz=aa(o,3),arc=aa(o,4)}
end
function G.sling_normal(t)
t=type(t)=="table"and t or{}
local b8=20000
local best=G.SLING_ARCS[2]
for _,a in ipairs(G.SLING_ARCS)do
if math.abs(a-(tonumber(t.arc)or 0))<math.abs(best-(tonumber(t.arc)or 0))then best=a end
end
local out={dx=math.floor(ad(tonumber(t.dx)or 0,-b8,b8)),
dy=math.floor(ad(tonumber(t.dy)or 0,-b8,b8)),
dz=math.floor(ad(tonumber(t.dz)or 0,-b8,b8)),arc=best}
if out.dx*out.dx+out.dz*out.dz<200*200 and math.abs(out.dy)<200 then
out.dz=G.SLING_DEFAULT.dist
end
return out
end
function G.sling_write(o,t)
if o==nil then return nil end
if G.is_pipe(o)then return G.pipe_write(o,t)end
if G.is_pool(o)then return G.pool_write(o,t)end
t=G.sling_normal(t)
U(o,0,a3)
U(o,1,t.dx)
U(o,2,t.dy)
U(o,3,t.dz)
U(o,4,t.arc)
return t
end
G.nextSling=nil
function G.sling_setup(o)
if o==nil then return end
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
if G.nextSling~=nil then
G.sling_write(o,G.nextSling)
else
G.sling_write(o,G.sling_read(o))
end
end
local function cl(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
end
local function cm(o)
if o==nil then return end
local dY=(xo(o).busy or 0)>now()
local spin=dY and 0x1400 or 0x0300
xo(o).spin=bf((xo(o).spin or 0)+spin)
local t=G.sling_read(o)
local face=math.floor(math.atan(t.dx,t.dz)*0x8000/math.pi)
local k=(1+0.06*math.sin(now()*0.12))/G.K
if dY then k=k*1.18 end
J.optional("obj_scale",nil,o,k)
local db=o.header~=nil and o.header.gfx or nil
if db~=nil then
db.angle.x,db.angle.y,db.angle.z=0,am(face),am(xo(o).spin)
end
end
G.SLING_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,cl,cm,"of fp sling")
G.ACT_SLING=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_INVULNERABLE or 0x20000))
function G.sling_path(o)
local t=G.sling_read(o)
local gm,gn,sz=o.oPosX,o.oPosY,o.oPosZ
local hY,hZ,h_=gm+t.dx,gn+t.dy,sz+t.dz
local eD=math.sqrt(t.dx*t.dx+t.dy*t.dy+t.dz*t.dz)
local frames=math.floor(ad(eD/G.SLING_SPEED+t.arc/60,G.SLING_FRAMES[1],G.SLING_FRAMES[2]))
return{sx=gm,sy=gn,sz=sz,ex=hY,ey=hZ,ez=h_,arc=t.arc,frames=frames}
end
function G.sling_at(p,u)
local fv=4*p.arc*u*(1-u)
return p.sx+(p.ex-p.sx)*u,p.sy+(p.ey-p.sy)*u+fv,p.sz+(p.ez-p.sz)*u
end
local aS=nil
G.slingLeftAt=-999
function G.sling_try(m)
if aS~=nil or m==nil or m.playerIndex~=0 or G.ACT_SLING==nil or G.SLING_BHV==nil then return false end
if O(0)or now()-G.slingLeftAt<G.SLING_AGAIN then return false end
if m.action==G.ACT_SLING or(G.ACT_GUN~=nil and m.action==G.ACT_GUN)then return false end
if G.automatic(m)then return false end
local r2=G.SLING_REACH*G.SLING_REACH
for _,o in ipairs(T(G.SLING_BHV))do
if not cf(o)then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y+70-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz<=r2 then return G.sling_catch(m,o)end
end
end
return false
end
function G.sling_catch(m,o)
local p=G.sling_path(o)
aS={o=o,id=tonumber(o.oSyncID)or 0,p=p,t=0,from={x=m.pos.x,y=m.pos.y,z=m.pos.z}}
xo(o).busy=now()+G.SLING_CHARGE+p.frames
set_mario_action(m,G.ACT_SLING,aS.id%0x10000)
J.optional("play_sound",nil,SOUND_GENERAL_STAR_APPEARS or SOUND_MENU_STAR_SOUND or 0,
m.marioObj.header.gfx.cameraToObject)
return true
end
local function aL(m,why)
local f=aS
aS=nil
G.slingLeftAt=now()
if m==nil or m.action~=G.ACT_SLING then return false end
if f~=nil and why=="done"then
local p=f.p
local yaw=math.floor(math.atan(p.ex-p.sx,p.ez-p.sz)*0x8000/math.pi)
m.faceAngle.y=am(yaw)
m.faceAngle.x,m.faceAngle.z=0,0
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
m.forwardVel=14
m.vel.y=-8
m.peakHeight=m.pos.y
else
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
m.peakHeight=m.pos.y
end
return true
end
G.sling_land=aL
function G.sling_frame(m)
if m==nil or m.playerIndex~=0 then return false end
if aS==nil then return G.sling_try(m)end
if m.action~=G.ACT_SLING then
aS=nil
G.slingLeftAt=now()
return false
end
if O(0)then return aL(m,"round")end
local f,p=aS,aS.p
f.t=f.t+1
if f.t<=G.SLING_CHARGE then
local e=f.t/G.SLING_CHARGE
e=e*e*(3-2*e)
m.pos.x=f.from.x+(p.sx-f.from.x)*e
m.pos.y=f.from.y+(p.sy-70-f.from.y)*e
m.pos.z=f.from.z+(p.sz-f.from.z)*e
else
local u=math.min(1,(f.t-G.SLING_CHARGE)/p.frames)
local x,y,z=G.sling_at(p,u)
m.pos.x,m.pos.y,m.pos.z=x,y-70,z
if f.t%2==0 then m.particleFlags=J.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES or 0)end
if u>=1 then return aL(m,"done")end
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=am(math.floor(math.atan(p.ex-p.sx,p.ez-p.sz)*0x8000/math.pi))
m.peakHeight=m.pos.y
local I=input()
if J.asks(I,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG})do
if b~=nil then I.take(m,b)end
end
end
return true
end
local function bB(m)
if m==nil then return 0 end
J.optional("set_mario_animation",nil,m,CHAR_ANIM_FORWARD_SPINNING or CHAR_ANIM_TWIRL or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local b9=o.header.gfx
b9.pos.x,b9.pos.y,b9.pos.z=m.pos.x,m.pos.y,m.pos.z
b9.angle.x,b9.angle.y,b9.angle.z=0,m.faceAngle.y,0
end
if m.playerIndex~=0 and G.SLING_BHV~=nil then
local id=math.floor(tonumber(m.actionArg)or 0)
for _,s in ipairs(T(G.SLING_BHV))do
if(tonumber(s.oSyncID)or 0)%0x10000==id then xo(s).busy=now()+20 end
end
end
return 0
end
G.act_sling=bB
if G.ACT_SLING~=nil then at_load("hook_mario_action",G.ACT_SLING,{every_frame=bB})end
local av={}
function G.draw_slings()
local dZ=G.model("of_fp_star_glow_geo")
local n=0
for _,o in ipairs(T(G.SLING_BHV))do
local id=tonumber(o.oSyncID)or 0
local name=av[id]
if name==nil then
name="fpstarG"..id
av[id]=name
end
local e4=o.header~=nil and o.header.gfx or nil
local yaw=e4~=nil and e4.angle.y or 0
local k=(1.1+0.12*math.sin(now()*0.2+id))/G.K
if dZ~=nil then show(name,dZ,o.oPosX,o.oPosY,o.oPosZ,0,yaw,am(-now()*0x180),k)end
n=n+1
end
return n
end
local a2,aC={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_arcs()
if G.SLING_BHV==nil then return 0 end
local list=T(G.SLING_BHV)
if#list==0 then return 0 end
local s=gLakituState
local gp,gq,gr=0,0,0
if s~=nil and s.pos~=nil then gp,gq,gr=s.pos.x,s.pos.y,s.pos.z end
local cy=bd()
local drawn=0
local dc=0.5+0.5*math.sin(now()*0.15)
for _,o in ipairs(list)do
local h0=(o.oPosX-gp)^2+(o.oPosY-gq)^2+(o.oPosZ-gr)^2
if cy or h0<=G.SLING_SHOW*G.SLING_SHOW then
local p=G.sling_path(o)
local bT=G.SLING_DASHES
local eE=(now()%20)/20
for i=0,bT-1 do
local u0=(i+eE)/bT
local u1=math.min(1,u0+0.45/bT)
a2.x,a2.y,a2.z=G.sling_at(p,u0)
aC.x,aC.y,aC.z=G.sling_at(p,u1)
J.world_line(a2,aC,3,255,214,96,math.floor(150+80*dc))
end
aC.x,aC.y,aC.z=p.ex,p.ey,p.ez
J.world_ring(aC,70+10*dc,16,2,255,196,80,200)
drawn=drawn+1
if drawn>=6 then break end
end
end
return drawn
end
function G.sling_set(o,t)
if o==nil then return false end
t=G.sling_write(o,t)
local data={ofp=G.PACKET_SLING,id=tonumber(o.oSyncID)or 0,
dx=t.dx,dy=t.dy,dz=t.dz,arc=t.arc}
if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)
return true
end
function G.hear_sling(data)
if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
for _,bhv in ipairs({G.SLING_BHV,G.PIPE_BHV,G.POOL_BHV})do
for _,o in ipairs(T(bhv))do
if(tonumber(o.oSyncID)or 0)==data.id then
G.sling_write(o,data)
return true
end
end
end
return false
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_SLING,{fields={id="int",dx="int",dy="int",dz="int",arc="int",
lv="int?",ar="int?",ac="int?"}},G.hear_sling)
end
G.pipeio={
engine=function(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
return type(fn)=="function"and fn or nil
end,
id_of=function(o)return math.floor(tonumber(o.oSyncID)or 0)end,
travel=function()return OF.forgetravel end,
set_model=function(o,id)
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)end
end,
spawn_local=function(bhv,model,x,y,z,eF)
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,eF)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
return o
end,
held=function(o)return OF.forge~=nil and OF.forge.held==o end,
take_button=function(m,bit)
if OF.util.asks(OF.input,"take")then OF.input.take(m,bit)end
end,
stamp=function(data)
if OF.util.asks(OF.spawner,"mover_stamp_room")then return OF.spawner.mover_stamp_room(data)end
return data
end,
send=function(data)OF.util.send_all(data)end,
in_room=function(data)
return not(OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data))
end,
movers=function()
local C=OF.logic~=nil and OF.logic.circuit or nil
if C==nil or type(C.movers)~="function"then return nil end
return C.movers()
end,
}
do
local function at_load(name,...)
local fn=G.pipeio.engine(name)
if fn==nil then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function P(name,fallback,...)
local fn=G.pipeio.engine(name)
if fn==nil then return fallback end
local ok,result=pcall(fn,...)
if not ok then return fallback end
return result
end
local function cY(value,cn)
if cn==nil or cn==0 then return value end
value=value or 0
if math.floor(value/cn)%2==1 then return value end
return value+cn
end
local function now()local g=G.pipeio.engine("get_global_timer")return g~=nil and g()or 0 end
local function bU(a)
a=math.floor(a)%65536
return a>=0x8000 and a-0x10000 or a
end
local function aM(v,gs,gt)
if v<gs then return gs end
if v>gt then return gt end
return v
end
local function bV(gu)return gu*math.pi/0x8000 end
local aT,a7,ab=G.xo,G.in_round,G.each_of
local function X(o)return G.pipeio.id_of(o)end
local gv=0x51
local function aU(o,i)return math.floor(tonumber(at_load("obj_get_field_s32",o,gv+i))or 0)end
local function aV(o,i,v)at_load("obj_set_field_s32",o,gv+i,math.floor(v))end
G.PIPE_R=90.0
G.PIPE_SEG=100.0
G.PIPE_CATCH=100
G.PIPE_MOUTH={-30,150}
G.PIPE_PULL=7
G.PIPE_SPEED=58
G.PIPE_SHOOT=46
G.PIPE_AGAIN=20
G.PIPE_DEFAULT=1000
G.PIPE_MIN=250
G.PIPE_STEP=150
G.PIPE_PIECES=40
G.PIPE_BODY=60
G.PIPE_ENDS={0,1,2}
G.PIPE_SHOW=9000
G.PACKET_PIPE_BOX="fppipebox"
local bk=0x5A52
function G.is_pipe(o)
return o~=nil and G.PIPE_BHV~=nil and P("obj_has_behavior_id",0,o,G.PIPE_BHV)==1
end
function G.pipe_byte(o)return math.floor(tonumber(o.oBehParams2ndByte)or 1)%0x100 end
function G.pipe_look(o)return G.pipe_byte(o)%4 end
function G.pipe_colour(o)return math.floor(G.pipe_byte(o)/4)end
function G.pipe_models(o)
local h1=G.pipeio.travel()
if h1~=nil and type(h1.pipe_models)=="function"then
local dd,cz,whole=h1.pipe_models(G.pipe_colour(o))
if dd~=nil and cz~=nil then return dd,cz,whole end
end
return G.model("of_fp_cpipe_geo"),G.model("of_fp_cpipe_mouth_geo"),G.model("of_fp_cpipe_straight_geo")
end
function G.pipe_read(o)
if o==nil then return nil end
if aU(o,0)~=bk then
local yaw=o.oFaceAngleYaw or 0
return{dx=math.floor(math.sin(bV(yaw))*G.PIPE_DEFAULT),dy=0,
dz=math.floor(math.cos(bV(yaw))*G.PIPE_DEFAULT),arc=0}
end
return{dx=aU(o,1),dy=aU(o,2),dz=aU(o,3),arc=aU(o,4)}
end
function G.pipe_normal(t)
t=type(t)=="table"and t or{}
local ca=12000
local out={dx=math.floor(aM(tonumber(t.dx)or 0,-ca,ca)),
dy=math.floor(aM(tonumber(t.dy)or 0,-ca,ca)),
dz=math.floor(aM(tonumber(t.dz)or 0,-ca,ca)),
arc=math.floor(aM(tonumber(t.arc)or 0,0,#G.PIPE_ENDS-1))}
if out.dx*out.dx+out.dy*out.dy+out.dz*out.dz<G.PIPE_MIN*G.PIPE_MIN then
out.dx,out.dy,out.dz=0,0,G.PIPE_DEFAULT
end
return out
end
function G.pipe_write(o,t)
if o==nil then return nil end
t=G.pipe_normal(t)
aV(o,0,bk)
aV(o,1,t.dx)
aV(o,2,t.dy)
aV(o,3,t.dz)
aV(o,4,t.arc)
return t
end
function G.pipe_setup(o)
if o==nil then return end
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
G.pipe_write(o,G.nextSling~=nil and G.nextSling or G.pipe_read(o))
end
function G.pipe_ways(o,t)
local yaw=bV(o.oFaceAngleYaw or 0)
local d_=G.pipe_look(o)
local fw,fx,fy=-math.sin(yaw),0,-math.cos(yaw)
if d_==2 then fw,fx,fy=0,1,0 elseif d_==3 then fw,fx,fy=0,-1,0 end
local d0,by,d1
if t.arc==1 then
d0,by,d1=0,1,0
elseif t.arc==2 then
d0,by,d1=0,-1,0
else
local h=math.sqrt(t.dx*t.dx+t.dz*t.dz)
if h<1 then d0,by,d1=math.sin(yaw),0,math.cos(yaw)else d0,by,d1=t.dx/h,0,t.dz/h end
end
return fw,fx,fy,d0,by,d1
end
G.PIPE_CELL=200
G.PIPE_KINDS={[0x40]="straight",[0x41]="upright",[0x42]="bend"}
do
local h=G.PIPE_CELL/2
local bend={}
for i=0,6 do
local t=i/6*math.pi/2
bend[#bend+1]={h-h*math.cos(t),h,-h+h*math.sin(t)}
end
G.PIPE_SHAPES={
straight={pts={{0,h,-h},{0,h,0},{0,h,h}},a={0,0,-1},b={0,0,1}},
upright={pts={{0,0,0},{0,h,0},{0,2*h,0}},a={0,-1,0},b={0,1,0}},
bend={pts=bend,a={0,0,-1},b={1,0,0}},
}
end
function G.pipe_kind(o)
if o==nil then return nil end
return G.PIPE_KINDS[G.pipe_byte(o)]
end
local function aF(o,v,dir)
local p,y=bV(o.oFaceAnglePitch or 0),bV(o.oFaceAngleYaw or 0)
local gw=dir and 0 or G.PIPE_CELL/2
local lx,ly,lz=v[1],v[2]-gw,v[3]
local e5=ly*math.cos(p)-lz*math.sin(p)
local e6=ly*math.sin(p)+lz*math.cos(p)
local wx=lx*math.cos(y)+e6*math.sin(y)
local wz=-lx*math.sin(y)+e6*math.cos(y)
if dir then return wx,e5,wz end
return o.oPosX+wx,o.oPosY+e5+gw,o.oPosZ+wz
end
local function bu(v,yaw,eG)
local p,y=bV(eG),bV(yaw)
local gx=v[2]*math.cos(p)-v[3]*math.sin(p)
local e7=v[2]*math.sin(p)+v[3]*math.cos(p)
return v[1]*math.cos(y)+e7*math.sin(y),gx,-v[1]*math.sin(y)+e7*math.cos(y)
end
G.pipe_rot_dir=bu
G.PIPE_JOIN_TILTS={0,0x4000,0xC000,0x8000}
function G.pipe_wants(x,y,z,skip)
local h=G.PIPE_CELL/2
local h2,h3,h4=x,y+h,z
local wants={}
for _,o in ipairs(ab(G.PIPE_BHV))do
if o~=skip and G.pipe_kind(o)~=nil and not G.pipeio.held(o)then
local p=G.pipe_path(o)
for _,gy in ipairs({false,true})do
local h5,h6,h7,dx,dy,dz=G.pipe_end(p,gy)
if math.abs(h5+dx*h-h2)<25 and math.abs(h6+dy*h-h3)<25 and math.abs(h7+dz*h-h4)<25 then
wants[#wants+1]={-dx,-dy,-dz}
end
end
end
end
return wants
end
function G.pipe_join(kind,x,y,z,yaw,aN,skip)
local shape=G.PIPE_SHAPES[kind]
yaw,aN=math.floor(yaw or 0)%0x10000,math.floor(aN or 0)%0x10000
if shape==nil or G.PIPE_BHV==nil then return yaw,aN,false end
local wants=G.pipe_wants(x,y,z,skip)
if#wants==0 then return yaw,aN,false end
local function off(a,b)local d=math.abs(a-b)%0x10000 return math.min(d,0x10000-d)end
local best,by,gz,de=-1,yaw,aN,nil
for q=0,3 do
local eH=(math.floor(yaw/0x4000+0.5)+q)%4*0x4000
for _,co in ipairs(G.PIPE_JOIN_TILTS)do
local h8,h9,ia=bu(shape.a,eH,co)
local ib,gA,ic=bu(shape.b,eH,co)
local cA=0
for _,w in ipairs(wants)do
if h8*w[1]+h9*w[2]+ia*w[3]>0.9 or ib*w[1]+gA*w[2]+ic*w[3]>0.9 then cA=cA+1 end
end
local d2=off(eH,yaw)+off(co,aN)*2
if cA>best or(cA==best and d2<de)then best,by,gz,de=cA,eH,co,d2 end
end
end
if best<=0 then return yaw,aN,false end
return by,gz,true
end
G.PIPE_MAGNET=320
function G.pipe_taken(x,y,z,skip)
for _,o in ipairs(ab(G.PIPE_BHV))do
if o~=skip and G.pipe_kind(o)~=nil and not G.pipeio.held(o)
and math.abs(o.oPosX-x)<25 and math.abs(o.oPosY-y)<25 and math.abs(o.oPosZ-z)<25 then
return o
end
end
return nil
end
function G.pipe_next_cell(x,y,z,bN,skip)
if G.PIPE_BHV==nil or x==nil then return nil end
bN=bN or G.PIPE_MAGNET
local h=G.PIPE_CELL/2
local best,gB=nil,bN*bN
for _,o in ipairs(ab(G.PIPE_BHV))do
if o~=skip and G.pipe_kind(o)~=nil and not G.pipeio.held(o)then
local p=G.pipe_path(o)
for _,gC in ipairs({false,true})do
local ie,ig,ih,dx,dy,dz=G.pipe_end(p,gC)
local fz,fB,fC=ie+dx*h,ig+dy*h-h,ih+dz*h
local d=(fz-x)^2+(fB-y)^2+(fC-z)^2
if d<gB and G.pipe_taken(fz,fB,fC,skip)==nil then
best,gB={math.floor(fz+0.5),math.floor(fB+0.5),math.floor(fC+0.5)},d
end
end
end
end
if best==nil then return nil end
return best[1],best[2],best[3]
end
function G.pipe_join_byte(byte,x,y,z,yaw)
local kind=G.PIPE_KINDS[math.floor(tonumber(byte)or 0)]
if kind==nil then return nil,nil end
local jy,jp=G.pipe_join(kind,x,y,z,yaw,0)
return jy,jp
end
local function cp(o,kind)
local x=aT(o)
local p=x.pipe
local gD,gE,gF=math.floor(o.oPosX),math.floor(o.oPosY),math.floor(o.oPosZ)
local yaw,df=o.oFaceAngleYaw or 0,o.oFaceAnglePitch or 0
if p~=nil and p.kind==kind and p.ox==gD and p.oy==gE and p.oz==gF and p.yaw==yaw and p.pitch==df then
return p
end
local shape=G.PIPE_SHAPES[kind]
p={kind=kind,ox=gD,oy=gE,oz=gF,yaw=yaw,pitch=df,px={},py={},pz={},cum={}}
p.ax,p.ay,p.az=aF(o,shape.a,true)
p.bx,p.by,p.bz=aF(o,shape.b,true)
local total=0
for i,v in ipairs(shape.pts)do
local k=i-1
p.px[k],p.py[k],p.pz[k]=aF(o,v)
if k>0 then
total=total+math.sqrt((p.px[k]-p.px[k-1])^2+(p.py[k]-p.py[k-1])^2
+(p.pz[k]-p.pz[k-1])^2)
end
p.cum[k]=total
end
p.n,p.len=#shape.pts-1,total
p.rev=(x.pipe~=nil and x.pipe.rev or 0)+1
x.pipe=p
return p
end
G.PIPE_SHUT_REACH=110
function G.pipe_blocked(x,y,z,dx,dy,dz)
if type(collision_find_surface_on_ray)~="function"then return false end
local r=G.PIPE_SHUT_REACH
local ok,d3=pcall(collision_find_surface_on_ray,x,y,z,dx*r,dy*r,dz*r)
return ok and d3~=nil and d3.surface~=nil
end
function G.pipe_path(o)
if o==nil then return nil end
local kind=G.pipe_kind(o)
if kind~=nil then return cp(o,kind)end
local t=G.sling_read(o)
local x=aT(o)
local p=x.pipe
local ox,oy,oz=math.floor(o.oPosX),math.floor(o.oPosY),math.floor(o.oPosZ)
local yaw,d4=o.oFaceAngleYaw or 0,G.pipe_byte(o)
if p~=nil and p.ox==ox and p.oy==oy and p.oz==oz and p.yaw==yaw and p.look==d4
and p.dx==t.dx and p.dy==t.dy and p.dz==t.dz and p.arc==t.arc then
return p
end
p={ox=ox,oy=oy,oz=oz,yaw=yaw,look=d4,dx=t.dx,dy=t.dy,dz=t.dz,arc=t.arc,
px={},py={},pz={},cum={}}
local gG,gH,gI,gJ,by,gK=G.pipe_ways(o,t)
p.ax,p.ay,p.az,p.bx,p.by,p.bz=gG,gH,gI,gJ,by,gK
local dg=math.sqrt(t.dx*t.dx+t.dy*t.dy+t.dz*t.dz)
local c=aM(dg*0.42,120,1400)
local gL,y0,z0=ox,oy,oz
local x3,y3,z3=ox+t.dx,oy+t.dy,oz+t.dz
local ii,y1,ij=gL-gG*c,y0-gH*c,z0-gI*c
local x2,y2,z2=x3-gJ*c,y3-by*c,z3-gK*c
local n=math.floor(aM(math.ceil(dg*1.25/G.PIPE_STEP),3,G.PIPE_PIECES))
local total=0
for i=0,n do
local u=i/n
local v=1-u
local k0,k1,k2,k3=v*v*v,3*v*v*u,3*v*u*u,u*u*u
p.px[i]=k0*gL+k1*ii+k2*x2+k3*x3
p.py[i]=k0*y0+k1*y1+k2*y2+k3*y3
p.pz[i]=k0*z0+k1*ij+k2*z2+k3*z3
if i>0 then
total=total+math.sqrt((p.px[i]-p.px[i-1])^2+(p.py[i]-p.py[i-1])^2
+(p.pz[i]-p.pz[i-1])^2)
end
p.cum[i]=total
end
p.n,p.len=n,total
p.rev=(x.pipe~=nil and x.pipe.rev or 0)+1
x.pipe=p
return p
end
function G.pipe_point(p,s)
s=aM(s,0,p.len)
local i=1
while i<p.n and p.cum[i]<s do i=i+1 end
local e8=p.cum[i]-p.cum[i-1]
local u=e8>0 and(s-p.cum[i-1])/e8 or 0
local gM,gN,gO=p.px[i]-p.px[i-1],p.py[i]-p.py[i-1],p.pz[i]-p.pz[i-1]
return p.px[i-1]+gM*u,p.py[i-1]+gN*u,p.pz[i-1]+gO*u,gM,gN,gO
end
function G.pipe_end(p,gP)
if gP then return p.px[p.n],p.py[p.n],p.pz[p.n],p.bx,p.by,p.bz end
return p.px[0],p.py[0],p.pz[0],p.ax,p.ay,p.az
end
function G.pipe_mouth_has(p,gQ,x,y,z)
local ik,il,im,dx,dy,dz=G.pipe_end(p,gQ)
local vx,vy,vz=x-ik,y-il,z-im
local bO=vx*dx+vy*dy+vz*dz
if bO<G.PIPE_MOUTH[1]or bO>G.PIPE_MOUTH[2]then return false end
local fD=vx*vx+vy*vy+vz*vz-bO*bO
return fD<=G.PIPE_CATCH*G.PIPE_CATCH
end
local function bl(fE,io,fF)
local h=math.sqrt(fE*fE+fF*fF)
return bU(math.floor(math.atan(fE,fF)*0x8000/math.pi)),bU(math.floor(math.atan(-io,h)*0x8000/math.pi))
end
G.pipe_aim=bl
local function cB(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
local _,dh=G.pipe_models(o)
if dh~=nil then G.pipeio.set_model(o,dh)end
aT(o).glassOf=G.pipe_colour(o)
end
G.PIPE_OPEN_EVERY=30
function G.pipe_joined(o,p,gR)
local ip,iq,ir,dx,dy,dz=G.pipe_end(p,gR)
for _,q in ipairs(ab(G.PIPE_BHV))do
if q~=o and not G.pipeio.held(q)then
local qp=G.pipe_path(q)
if qp~=nil then
for _,qf in ipairs({false,true})do
local qx,qy,qz,gS,gT,gU=G.pipe_end(qp,qf)
if math.abs(qx-ip)<25 and math.abs(qy-iq)<25 and math.abs(qz-ir)<25
and dx*gS+dy*gT+dz*gU<-0.9 then
return true
end
end
end
end
end
return false
end
local function aI(o,p)
local x=aT(o)
if p.kind==nil then x.nearOpen,x.farOpen=true,true return end
local t=now()
if x.openRev==p.rev and(t+(X(o)%G.PIPE_OPEN_EVERY))%G.PIPE_OPEN_EVERY~=0 then return end
x.openRev=p.rev
x.nearOpen=not G.pipe_joined(o,p,false)
x.farOpen=not G.pipe_joined(o,p,true)
end
G.pipe_open_read=aI
local function cC(o)
if o==nil then return end
local p=G.pipe_path(o)
if p==nil then return end
aI(o,p)
local bw=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if bw~=nil then
local d5=GRAPH_RENDER_INVISIBLE or 16
local di=math.floor((bw.flags or 0)/d5)%2==1
local want=aT(o).nearOpen==false
if want and not di then bw.flags=(bw.flags or 0)+d5
elseif di and not want then bw.flags=(bw.flags or 0)-d5 end
end
local x=aT(o)
if x.glassOf~=G.pipe_colour(o)then
x.glassOf=G.pipe_colour(o)
local _,dj=G.pipe_models(o)
if dj~=nil then G.pipeio.set_model(o,dj)end
end
local yaw,eI=bl(-p.ax,-p.ay,-p.az)
P("obj_scale",nil,o,1)
local aP=o.header~=nil and o.header.gfx or nil
if aP~=nil then
if aP.pos~=nil then aP.pos.x,aP.pos.y,aP.pos.z=o.oPosX,o.oPosY,o.oPosZ end
if p.kind~=nil and aP.pos~=nil then aP.pos.x,aP.pos.y,aP.pos.z=p.px[0],p.py[0],p.pz[0]end
aP.angle.x,aP.angle.y,aP.angle.z=eI,yaw,0
end
end
G.PIPE_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,cB,cC,"of fp pipe")
local ak={}
local function cD(o)
if o==nil then return end
o.oCollisionDistance=1200
o.oDrawingDistance=20000
o.oFlags=cY(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
end
function G.pipe_piece(p,k)
if k>p.n then
local x,y,z,dx,dy,dz=G.pipe_end(p,true)
local yaw,eJ=bl(-dx,-dy,-dz)
return x,y,z,yaw,eJ,1
end
local gV,gW,z0=p.px[k-1],p.py[k-1],p.pz[k-1]
local fG,fH,fI=p.px[k]-gV,p.py[k]-gW,p.pz[k]-z0
local gX=math.sqrt(fG*fG+fH*fH+fI*fI)
local yaw,eK=bl(fG,fH,fI)
return gV,gW,z0,yaw,eK,(gX+8)/G.PIPE_SEG
end
local function cE(o)
if o==nil then return end
local x=aT(o)
local aW=x.parent
local dl=aW~=nil and ak[aW]or nil
if aW==nil or(aW.activeFlags or 0)==0 or dl==nil or dl.id~=x.parentId
or dl.rev~=x.rev or dl.list[x.index]~=o or G.pipeio.held(aW)then
P("obj_mark_for_deletion",nil,o)
return
end
if x.collar then return end
if o.collisionData==nil then o.collisionData=at_load("smlua_collision_util_get","of_fp_cpipe_col")end
P("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 6,O_FACE_ANGLE_INDEX or 18)
if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
G.PIPE_SEG_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,cD,cE,"of fp pipe body")
function G.pipe_body(o)
if o==nil or G.PIPE_SEG_BHV==nil then return 0 end
local p=G.pipe_path(o)
if p==nil then return 0 end
local id=X(o)
local bn=ak[o]
local bx=p.kind==nil or aT(o).farOpen~=false
if bn==nil or bn.id~=id or bn.rev~=p.rev or bn.farOpen~=bx then
bn={id=id,rev=p.rev,list={},farOpen=bx}
ak[o]=bn
end
local eM,d6=G.pipe_models(o)
local made=0
for k=1,bx and p.n+1 or p.n do
local bC=bn.list[k]
if bC==nil or(bC.activeFlags or 0)==0 or aT(bC).parent~=o then
bC=nil
local x,y,z,yaw,eN,dA=G.pipe_piece(p,k)
bC=G.pipeio.spawn_local(G.PIPE_SEG_BHV,k>p.n and d6 or eM,x,y,z,function(s)
local sx=aT(s)
sx.parent,sx.parentId,sx.index,sx.rev,sx.collar=o,id,k,bn.rev,k>p.n
s.oFaceAngleYaw,s.oMoveAngleYaw,s.oFaceAnglePitch,s.oFaceAngleRoll=yaw,yaw,eN,0
end)
if bC~=nil then
P("obj_scale_xyz",nil,bC,1,1,dA)
made=made+1
end
bn.list[k]=bC
end
end
return made
end
function G.pipes_frame()
if G.PIPE_BHV==nil then return 0 end
local m=gMarioStates[0]
if m==nil then return 0 end
local eO=G.PIPE_SHOW*G.PIPE_SHOW
for _,o in ipairs(ab(G.PIPE_BHV))do
if(o.oPosX-m.pos.x)^2+(o.oPosY-m.pos.y)^2+(o.oPosZ-m.pos.z)^2<=eO
and not G.pipeio.held(o)then
local made=G.pipe_body(o)
if made>0 then return made end
end
end
return 0
end
G.ACT_PIPE=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_INVULNERABLE or 0x20000)
|(ACT_FLAG_INTANGIBLE or 0x1000))
local ride=nil
G.pipeLeftAt=-999
function G.pipe_try(m)
if ride~=nil or m==nil or m.playerIndex~=0 or G.ACT_PIPE==nil or G.PIPE_BHV==nil then return false end
if a7(0)or now()-G.pipeLeftAt<G.PIPE_AGAIN then return false end
if m.action==G.ACT_PIPE or m.action==G.ACT_SLING or(G.ACT_GUN~=nil and m.action==G.ACT_GUN)then
return false
end
if G.automatic(m)then return false end
local gY,by,gZ=m.pos.x,m.pos.y+G.PIPE_BODY,m.pos.z
for _,o in ipairs(ab(G.PIPE_BHV))do
if not G.pipeio.held(o)then
local p=G.pipe_path(o)
if p~=nil then
if G.pipe_mouth_has(p,false,gY,by,gZ)then return G.pipe_catch(m,o,false)end
if G.pipe_mouth_has(p,true,gY,by,gZ)then return G.pipe_catch(m,o,true)end
end
end
end
return false
end
function G.pipe_catch(m,o,e9)
if m.heldObj~=nil then P("mario_drop_held_object",nil,m)end
local id=X(o)
ride={o=o,id=id,far=e9==true,t=0,s=0,from={x=m.pos.x,y=m.pos.y,z=m.pos.z}}
set_mario_action(m,G.ACT_PIPE,(id%0x8000)*2+(e9 and 1 or 0))
P("play_sound",nil,SOUND_MENU_ENTER_PIPE or 0,m.marioObj.header.gfx.cameraToObject)
return true
end
function G.pipe_take(m,o,fa,d7)
if m==nil or o==nil or G.ACT_PIPE==nil then return false end
local id=X(o)
ride={o=o,id=id,far=fa==true,t=d7 and G.PIPE_PULL-2 or 0,s=0,
from={x=m.pos.x,y=m.pos.y,z=m.pos.z}}
local arg=(id%0x8000)*2+(fa and 1 or 0)
if m.action~=G.ACT_PIPE then set_mario_action(m,G.ACT_PIPE,arg)end
m.actionArg=arg
return true
end
function G.pipe_leave(m,dx,dy,dz)
set_mario_action(m,ACT_FORWARD_ROLLOUT or ACT_FREEFALL or ACT_JUMP,0)
m.actionState=1
local h=math.sqrt(dx*dx+dz*dz)
if h>0.01 then m.faceAngle.y=bU(math.floor(math.atan(dx,dz)*0x8000/math.pi))end
m.faceAngle.x,m.faceAngle.z=0,0
m.forwardVel=h*G.PIPE_SHOOT
m.vel.y=dy*G.PIPE_SHOOT*1.4+(h>0.5 and 12 or 0)
m.peakHeight=m.pos.y
P("play_sound",nil,SOUND_GENERAL_SWISH_AIR_2 or SOUND_ACTION_SPIN or 0,
m.marioObj.header.gfx.cameraToObject)
return true
end
local function a8(m,why)
local r=ride
ride=nil
G.pipeLeftAt=now()
if m==nil or m.action~=G.ACT_PIPE then return false end
if r~=nil and why=="done"then
local p=G.pipe_path(r.o)
local dB,dC,dD,dx,dy,dz=G.pipe_end(p,not r.far)
local iu=G.pipeio.travel()
if iu~=nil and type(iu.pipe_end)=="function"and iu.pipe_end(m,r.o,not r.far,dB,dC,dD)then
return true
end
local a9,cb=G.pipe_next(r.o,not r.far,dB+dx*60,dC+dy*60,dD+dz*60)
if a9~=nil and m.action==G.ACT_PIPE then
m.pos.x,m.pos.y,m.pos.z=dB,dC-G.PIPE_BODY,dD
local id=X(a9)
ride={o=a9,id=id,far=cb==true,t=G.PIPE_PULL-2,s=0,
from={x=m.pos.x,y=m.pos.y,z=m.pos.z},backs=r.backs}
m.actionArg=(id%0x8000)*2+(cb and 1 or 0)
return true
end
if(r.backs or 0)<2 and m.action==G.ACT_PIPE and G.pipe_blocked(dB,dC,dD,dx,dy,dz)then
ride={o=r.o,id=r.id,far=not r.far,t=G.PIPE_PULL-2,s=0,
from={x=dB,y=dC-G.PIPE_BODY,z=dD},backs=(r.backs or 0)+1}
m.actionArg=(r.id%0x8000)*2+(ride.far and 1 or 0)
G.pipeBacks=(G.pipeBacks or 0)+1
return true
end
m.pos.x,m.pos.y,m.pos.z=dB+dx*60,dC+dy*60-G.PIPE_BODY,dD+dz*60
G.pipe_leave(m,dx,dy,dz)
else
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
m.peakHeight=m.pos.y
end
return true
end
G.pipe_out=a8
function G.pipe_frame(m)
if m==nil or m.playerIndex~=0 then return false end
if ride==nil then return G.pipe_try(m)end
if m.action~=G.ACT_PIPE then
ride=nil
G.pipeLeftAt=now()
return false
end
local r=ride
if a7(0)or(r.o.activeFlags or 0)==0 or X(r.o)~=r.id then
return a8(m,"gone")
end
local p=G.pipe_path(r.o)
r.t=r.t+1
local x,y,z,tx,ty,tz
if r.t<=G.PIPE_PULL then
local e=r.t/G.PIPE_PULL
e=e*e*(3-2*e)
local iv,iw,ix,dx,dy,dz=G.pipe_end(p,r.far)
x=r.from.x+(iv-r.from.x)*e
y=r.from.y+G.PIPE_BODY+(iw-r.from.y-G.PIPE_BODY)*e
z=r.from.z+(ix-r.from.z)*e
tx,ty,tz=-dx,-dy,-dz
else
r.s=r.s+G.PIPE_SPEED
local s=r.far and(p.len-r.s)or r.s
x,y,z,tx,ty,tz=G.pipe_point(p,s)
if r.far then tx,ty,tz=-tx,-ty,-tz end
if r.t%6==0 then
P("play_sound",nil,SOUND_GENERAL_SWISH_AIR or 0,m.marioObj.header.gfx.cameraToObject)
end
if r.s>=p.len then return a8(m,"done")end
end
m.pos.x,m.pos.y,m.pos.z=x,y-G.PIPE_BODY,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if tx*tx+tz*tz>0.01 then m.faceAngle.y=bU(math.floor(math.atan(tx,tz)*0x8000/math.pi))end
local h=math.sqrt(tx*tx+tz*tz)
m.actionState=r.t<=G.PIPE_PULL and 0 or 1
m.faceAngle.x=r.t<=G.PIPE_PULL and bU(math.floor(math.atan(-ty,math.max(0.01,h))*0x8000/math.pi))or 0
m.peakHeight=m.pos.y
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG})do
if b~=nil then G.pipeio.take_button(m,b)end
end
return true
end
local function bW(m)
if m==nil then return 0 end
local bX=m.actionState==0
P("set_mario_animation",nil,m,bX and(CHAR_ANIM_DIVE or 0)
or(CHAR_ANIM_FORWARD_SPINNING or CHAR_ANIM_TWIRL or 0))
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local cc=o.header.gfx
cc.pos.x,cc.pos.y,cc.pos.z=m.pos.x,m.pos.y+(bX and G.PIPE_BODY*0.4 or 0),m.pos.z
cc.angle.x,cc.angle.y,cc.angle.z=bX and(m.faceAngle.x or 0)or 0,m.faceAngle.y,0
end
return 0
end
G.act_pipe=bW
if G.ACT_PIPE~=nil then at_load("hook_mario_action",G.ACT_PIPE,{every_frame=bW})end
G.PIPE_BOX_BHV=id_bhvBreakableBoxSmall
G.PIPE_BOX_MIDDLE=40
local ag=setmetatable({},{__mode="k"})
G.boxRides=ag
local function bo(id)
for _,o in ipairs(ab(G.PIPE_BHV))do
if X(o)==id then return o end
end
return nil
end
function G.box_ride_at(r,tick)
local p=G.pipe_path(r.pipe)
local t=tick-r.at
if t<=G.PIPE_PULL then
local iy,iz,iA=G.pipe_end(p,r.far)
return iy,iz,iA,false
end
local s=(t-G.PIPE_PULL)*G.PIPE_SPEED
if s>=p.len then
local iB,iC,iD=G.pipe_end(p,not r.far)
return iB,iC,iD,true
end
local x,y,z=G.pipe_point(p,r.far and(p.len-s)or s)
return x,y,z,false
end
function G.boxes_try()
if G.PIPE_BHV==nil or G.PIPE_BOX_BHV==nil then return 0 end
local dm=ab(G.PIPE_BHV)
if#dm==0 then return 0 end
local caught=0
for _,b in ipairs(ab(G.PIPE_BOX_BHV))do
local id=tonumber(b.oSyncID)or 0
if ag[b]==nil and id~=0 and(b.oHeldState or 0)==(HELD_FREE or 0)
and(aT(b).pipeAgain or-999)<=now()
and P("sync_object_is_owned_locally",false,id)==true then
local g_,by,g0=b.oPosX,b.oPosY+G.PIPE_BOX_MIDDLE,b.oPosZ
for _,o in ipairs(dm)do
local p=G.pipe_path(o)
local dn=nil
if G.pipe_mouth_has(p,false,g_,by,g0)then dn=false
elseif G.pipe_mouth_has(p,true,g_,by,g0)then dn=true end
if dn~=nil then
local data={ofp=G.PACKET_PIPE_BOX,id=id,p=X(o),
far=dn and 1 or 0,at=math.floor(tonumber(at_load("get_network_area_timer"))or 0)}
data=G.pipeio.stamp(data)
G.hear_pipe_box(data)
G.pipeio.send(data)
caught=caught+1
break
end
end
end
end
return caught
end
function G.hear_pipe_box(data)
if type(data)~="table"then return false end
if not G.pipeio.in_room(data)then return false end
local pipe=bo(math.floor(tonumber(data.p)or 0))
if pipe==nil then return false end
for _,b in ipairs(ab(G.PIPE_BOX_BHV))do
if(tonumber(b.oSyncID)or 0)==data.id then
ag[b]={pipe=pipe,id=data.p,far=data.far==1,at=math.floor(tonumber(data.at)or 0)}
return true
end
end
return false
end
function G.box_ride_frame(b)
local r=ag[b]
if r==nil then return false end
if(r.pipe.activeFlags or 0)==0 or X(r.pipe)~=r.id then
ag[b]=nil
return false
end
local tick=math.floor(tonumber(at_load("get_network_area_timer"))or 0)
local x,y,z,out=G.box_ride_at(r,tick)
b.oPosX,b.oPosY,b.oPosZ=x,y-G.PIPE_BOX_MIDDLE,z
b.oVelX,b.oVelY,b.oVelZ,b.oForwardVel=0,0,0,0
b.oIntangibleTimer=2
if out then
ag[b]=nil
local p=G.pipe_path(r.pipe)
local _,_,_,dx,dy,dz=G.pipe_end(p,not r.far)
local bY,dE=G.pipe_next(r.pipe,not r.far,x+dx*70,y+dy*70,z+dz*70)
if bY~=nil then
local id=tonumber(b.oSyncID)or 0
if P("sync_object_is_owned_locally",false,id)==true then
local data={ofp=G.PACKET_PIPE_BOX,id=id,p=X(bY),
far=dE and 1 or 0,at=math.floor(tonumber(at_load("get_network_area_timer"))or 0)}
data=G.pipeio.stamp(data)
G.hear_pipe_box(data)
G.pipeio.send(data)
end
return true
end
aT(b).pipeAgain=now()+G.PIPE_AGAIN
b.oPosX,b.oPosY,b.oPosZ=x+dx*70,y+dy*70-G.PIPE_BOX_MIDDLE,z+dz*70
local h=math.sqrt(dx*dx+dz*dz)
if h>0.01 then b.oMoveAngleYaw=bU(math.floor(math.atan(dx,dz)*0x8000/math.pi))end
b.oForwardVel=h*G.PIPE_SHOOT*0.8
b.oVelY=dy*G.PIPE_SHOOT+(h>0.5 and 10 or 0)
end
return true
end
if G.PIPE_BOX_BHV~=nil then
at_load("hook_behavior",G.PIPE_BOX_BHV,OBJ_LIST_DESTRUCTIVE or 2,false,nil,G.box_ride_frame)
end
G.PACKET_PIPE_THING="fppipething"
G.PIPE_THING_MIDDLE=40
local R=setmetatable({},{__mode="k"})
G.thingRides=R
function G.in_pipe(t)
return t~=nil and(R[t]~=nil or ag[t]~=nil)
end
function G.pipe_next(from,dF,x,y,z)
for _,o in ipairs(ab(G.PIPE_BHV))do
local p=G.pipe_path(o)
if p~=nil then
for _,d8 in ipairs({false,true})do
if not(o==from and d8==dF)and G.pipe_mouth_has(p,d8,x,y,z)then return o,d8 end
end
end
end
return nil,nil
end
local function ap()return math.floor(tonumber(at_load("get_network_area_timer"))or 0)end
G.area_tick=ap
function G.thing_ride_start(t,pipe,g1,at)
if t==nil or pipe==nil then return false end
R[t]={pipe=pipe,id=X(pipe),far=g1==true,at=at or ap()}
t.hookRender=1
return true
end
local function aD(t,pipe,fc)
local id=tonumber(t.oSyncID)or 0
local at=ap()
if id==0 then return G.thing_ride_start(t,pipe,fc,at)end
local data={ofp=G.PACKET_PIPE_THING,id=id,p=X(pipe),far=fc and 1 or 0,at=at}
data=G.pipeio.stamp(data)
G.hear_pipe_thing(data)
G.pipeio.send(data)
return true
end
function G.hear_pipe_thing(data)
if type(data)~="table"then return false end
if not G.pipeio.in_room(data)then return false end
local pipe=bo(math.floor(tonumber(data.p)or 0))
if pipe==nil then return false end
local t=P("sync_object_get_object",nil,math.floor(tonumber(data.id)or 0))
if t==nil or(t.activeFlags or 0)==0 then return false end
return G.thing_ride_start(t,pipe,data.far==1,math.floor(tonumber(data.at)or 0))
end
G.THING_EVERY=2
function G.things_try()
if G.PIPE_BHV==nil or a7(0)or now()%G.THING_EVERY~=0 then return 0 end
local eP=ab(G.PIPE_BHV)
if#eP==0 then return 0 end
local movers=G.pipeio.movers()
if movers==nil then return 0 end
local caught=0
for _,t in ipairs(movers)do
if R[t]==nil and ag[t]==nil and(G.PIPE_BOX_BHV==nil
or P("obj_has_behavior_id",0,t,G.PIPE_BOX_BHV)~=1)
and(aT(t).pipeAgain or-999)<=now()then
local pipe,fd=G.pipe_next(nil,nil,t.oPosX,t.oPosY+G.PIPE_THING_MIDDLE,t.oPosZ)
local left=aT(t).pipeOut
if left~=nil then
if pipe==left.pipe and fd==left.far then pipe=nil else aT(t).pipeOut=nil end
end
if pipe~=nil and not G.pipeio.held(pipe)then
if aD(t,pipe,fd)then caught=caught+1 end
end
end
end
return caught
end
local function bD(t,x,y,z)
t.oPosX,t.oPosY,t.oPosZ=x,y-G.PIPE_THING_MIDDLE,z
t.oVelX,t.oVelY,t.oVelZ,t.oForwardVel=0,0,0,0
t.oIntangibleTimer=2
local dp=t.header~=nil and t.header.gfx or nil
if dp~=nil then dp.pos.x,dp.pos.y,dp.pos.z=t.oPosX,t.oPosY,t.oPosZ end
end
function G.thing_ride_frame(t)
local r=R[t]
if r==nil then return false end
if(t.activeFlags or 0)==0 or(r.pipe.activeFlags or 0)==0 or X(r.pipe)~=r.id then
R[t]=nil
return false
end
local x,y,z,out=G.box_ride_at(r,ap())
bD(t,x,y,z)
if not out then return true end
R[t]=nil
local p=G.pipe_path(r.pipe)
local _,_,_,dx,dy,dz=G.pipe_end(p,not r.far)
local fJ,fK,fL=x+dx*70,y+dy*70,z+dz*70
local mine=(tonumber(t.oSyncID)or 0)==0
or P("sync_object_is_owned_locally",false,tonumber(t.oSyncID)or 0)==true
local bZ,dG=G.pipe_next(r.pipe,not r.far,fJ,fK,fL)
if bZ~=nil then
if mine then aD(t,bZ,dG)end
return true
end
aT(t).pipeAgain=now()+G.PIPE_AGAIN
aT(t).pipeOut={pipe=r.pipe,far=not r.far}
t.oPosX,t.oPosY,t.oPosZ=fJ,fK-G.PIPE_THING_MIDDLE,fL
local fl=P("find_floor_height",nil,fJ,fK+100,fL)
if type(fl)=="number"and fl>-10000 and t.oPosY<fl and fl-t.oPosY<200 then t.oPosY=fl end
local h=math.sqrt(dx*dx+dz*dz)
if h>0.01 then
t.oMoveAngleYaw=bU(math.floor(math.atan(dx,dz)*0x8000/math.pi))
t.oFaceAngleYaw=t.oMoveAngleYaw
end
t.oForwardVel=h*G.PIPE_SHOOT*0.7
t.oVelY=dy*G.PIPE_SHOOT+(h>0.5 and 10 or 0)
t.hookRender=0
return true
end
function G.things_frame()
local n=0
for t in pairs(R)do
if G.thing_ride_frame(t)then n=n+1 end
end
return n
end
function G.thing_render(o)
if o~=nil and R[o]~=nil then
local r=R[o]
if(r.pipe.activeFlags or 0)~=0 then
local x,y,z,out=G.box_ride_at(r,ap())
if not out then bD(o,x,y,z)end
end
end
end
function G.pipe_riding()return ride~=nil end
function G.pipe_forget()
ride=nil
for k in pairs(ak)do ak[k]=nil end
for k in pairs(ag)do ag[k]=nil end
end
function G.pipe_ghost_look(entry)
local S=OF.spawner
local v=S~=nil and type(S.chosen)=="function"and S.chosen(entry)or nil
local byte=math.floor(tonumber(v~=nil and v.value or 0x40)or 0x40)%0x100
local shape=G.PIPE_SHAPES~=nil and G.PIPE_SHAPES[G.PIPE_KINDS[byte]or"straight"]or nil
if shape==nil then return nil end
local cZ=shape.pts[#shape.pts]
local yaw,eQ=G.pipe_aim(-shape.b[1],-shape.b[2],-shape.b[3])
local function d9()
local iE=G.pipeio.travel()
local _,c=nil,nil
if iE~=nil and type(iE.pipe_models)=="function"then _,c=iE.pipe_models(math.floor(byte/4))end
return c or G.model("of_fp_cpipe_mouth_geo")
end
return{parts={{model=d9,x=cZ[1],y=cZ[2],z=cZ[3],yaw=yaw%0x10000,pitch=eQ}}}
end
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_PIPE_BOX,{fields={id="int",p="int",far="int",at="int",
lv="int?",ar="int?",ac="int?"}},G.hear_pipe_box)
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_PIPE_THING,{fields={id="int",p="int",far="int",at="int",
lv="int?",ar="int?",ac="int?"}},G.hear_pipe_thing)
end
hook_event(HOOK_ON_OBJECT_RENDER,function(o)G.thing_render(o)end,{group="FREE",lend="of_forgeplay.lua",route="other",busy=thingRides})
G.POOL_DEPTHS={200,400,600,800,1200,1600,2400}
G.POOL_DEFAULT={side=1000,depth=400}
G.POOL_MIN=200
G.POOL_MAX=6400
G.POOL_LOW=0.25
G.POOL_CELL=200
local bp=0x5A53
function G.is_pool(o)
return o~=nil and G.POOL_BHV~=nil and OF.util.optional("obj_has_behavior_id",0,o,G.POOL_BHV)==1
end
function G.pool_read(o)
if o==nil then return nil end
if aa(o,0)~=bp then
return{dx=G.POOL_DEFAULT.side,dy=0,dz=G.POOL_DEFAULT.side,arc=G.POOL_DEFAULT.depth}
end
return{dx=aa(o,1),dy=0,dz=aa(o,3),arc=aa(o,4)}
end
function G.pool_normal(t)
t=type(t)=="table"and t or{}
local function ea(v)
v=math.floor(ad(tonumber(v)or 0,-G.POOL_MAX,G.POOL_MAX))
if math.abs(v)<G.POOL_MIN then v=v<0 and-G.POOL_MIN or G.POOL_MIN end
return v
end
local best=G.POOL_DEPTHS[2]
for _,d in ipairs(G.POOL_DEPTHS)do
if math.abs(d-(tonumber(t.arc)or 0))<math.abs(best-(tonumber(t.arc)or 0))then best=d end
end
return{dx=ea(t.dx),dy=0,dz=ea(t.dz),arc=best}
end
function G.pool_write(o,t)
if o==nil then return nil end
t=G.pool_normal(t)
U(o,0,bp)
U(o,1,t.dx)
U(o,2,0)
U(o,3,t.dz)
U(o,4,t.arc)
return t
end
function G.pool_setup(o)
if o==nil then return end
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
G.pool_write(o,G.nextSling~=nil and G.nextSling or G.pool_read(o))
end
function G.pool_level(dq,eR,t)
if not eR then return dq end
local zw=OF.zoneworld
local full=(OF.spawner~=nil and OF.spawner.ZONE_HEIGHT)or 700
local u=(zw~=nil and type(zw.water_level)=="function")and zw.water_level(t)/full or 1
return dq*(G.POOL_LOW+(1-G.POOL_LOW)*u)
end
function G.pool_box(o,tick)
local t=G.pool_read(o)
local g2,g3=math.min(o.oPosX,o.oPosX+t.dx),math.max(o.oPosX,o.oPosX+t.dx)
local z0,g4=math.min(o.oPosZ,o.oPosZ+t.dz),math.max(o.oPosZ,o.oPosZ+t.dz)
local c_=math.floor(tonumber(o.oBehParams2ndByte)or 1)
if c_>=3 and OF.forgephys~=nil and type(OF.forgephys.pool_share)=="function"then
return g2,z0,g3,g4,o.oPosY,o.oPosY+t.arc*OF.forgephys.pool_share(o,c_)
end
return g2,z0,g3,g4,o.oPosY,o.oPosY+G.pool_level(t.arc,c_==2,tick)
end
local ai={}
G.poolsWet=ai
local function cF(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
local water=G.model("of_blk_watersurface_geo")
if water~=nil and OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,water)end
end
function G.pool_frame(o)
if o==nil then return false end
local tick=math.floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
local x0,z0,x1,z1,bottom,top=G.pool_box(o,tick)
local was=ai[o]
local moved=was==nil or was[1]~=x0 or was[2]~=z0 or was[3]~=x1 or was[4]~=z1
or was[5]~=bottom or math.abs(was[6]-top)>=1
if moved and OF.util.asks(OF.venues,"water_add")then
OF.venues.water_add(o,x0,z0,x1,z1,top,bottom)
ai[o]={x0,z0,x1,z1,bottom,top,id=tonumber(o.oSyncID)or 0}
end
local bE=o.header~=nil and o.header.gfx or nil
if bE~=nil and bE.pos~=nil then
bE.pos.x,bE.pos.y,bE.pos.z=(x0+x1)/2,bottom,(z0+z1)/2
bE.angle.x,bE.angle.y,bE.angle.z=0,0,0
end
OF.util.optional("obj_scale_xyz",nil,o,(x1-x0)/G.POOL_CELL,math.max(1,top-bottom)/G.POOL_CELL,
(z1-z0)/G.POOL_CELL)
return moved
end
local function cG(o)G.pool_frame(o)end
G.POOL_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,cF,cG,"of fp pool")
function G.pools_sweep()
local n=0
for o,box in pairs(ai)do
if(o.activeFlags or 0)==0 or(tonumber(o.oSyncID)or 0)~=box.id or not G.is_pool(o)then
ai[o]=nil
if OF.util.asks(OF.venues,"water_remove")then OF.venues.water_remove(o)end
n=n+1
end
end
return n
end
G.JUKE_NEAR=450
G.JUKE_FAR=2600
G.JUKE_HOLD=200
G.JUKE_FADE=1400
G.JUKE_REACH=230
G.JUKE_PULSE=15
G.PACKET_JUKE="fpjuke"
local bq=0x5A54
G.jukeNext=nil
function G.juke_default()
local M=OF.music
if M~=nil and type(M.IMPORTED)=="table"then
for i,entry in ipairs(M.IMPORTED)do
if entry.file=="of_rising"then return(M.JUKE_IMPORTED or 1000)+i end
end
end
return SEQ_LEVEL_GRASS or 3
end
function G.juke_read(o)
if o==nil then return nil end
if aa(o,0)~=bq then
return{code=G.juke_default(),on=0,t0=0,v=0,by=0}
end
return{code=aa(o,1),on=aa(o,2),t0=aa(o,3),v=aa(o,4),by=aa(o,5)}
end
function G.juke_write(o,j)
if o==nil or j==nil then return nil end
U(o,0,bq)
U(o,1,math.max(0,math.floor(tonumber(j.code)or 0)))
U(o,2,(tonumber(j.on)or 0)~=0 and 1 or 0)
U(o,3,math.floor(tonumber(j.t0)or 0))
U(o,4,math.max(0,math.floor(tonumber(j.v)or 0)))
U(o,5,math.max(0,math.floor(tonumber(j.by)or 0)))
return j
end
function G.juke_setup(o)
if o==nil then return end
local code=G.jukeNext or G.juke_default()
if G.nextSling~=nil and(tonumber(G.nextSling.dy)or 0)>0 then code=math.floor(G.nextSling.dy)end
local g5=gNetworkPlayers[0]
G.juke_write(o,{code=code,on=1,t0=G.area_tick(),v=1,by=g5~=nil and g5.globalIndex or 0})
end
function G.juke_as_target(o)
local j=G.juke_read(o)
return{dx=0,dy=j.code,dz=0,arc=0}
end
local function cH(o)
if o==nil then return end
o.collisionData=at_load("smlua_collision_util_get","of_fp_juke_col")
o.oCollisionDistance=1000
o.oDrawingDistance=20000
o.oFlags=OF.util.asks(OF.util,"add_flag")and OF.util.add_flag(tonumber(o.oFlags)or 0,
OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)or o.oFlags
local fe=G.model("of_fp_juke_geo")
if fe~=nil and OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,fe)end
end
local function cI(o)
if o==nil then return end
if o.collisionData==nil then o.collisionData=at_load("smlua_collision_util_get","of_fp_juke_col")end
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 6,O_FACE_ANGLE_INDEX or 18)
if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
G.JUKE_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,cH,cI,"of fp jukebox")
function G.juke_at_hand(m)
if m==nil or G.JUKE_BHV==nil then return nil end
if O(m.playerIndex or 0)then return nil end
local best,g6=nil,G.JUKE_REACH*G.JUKE_REACH
for _,o in ipairs(T(G.JUKE_BHV))do
if math.abs(m.pos.y-o.oPosY)<160 then
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
if d<g6 then best,g6=o,d end
end
end
return best
end
function G.juke_switch(o)
local g7=gNetworkPlayers[0]
if o==nil or g7==nil then return false end
local j=G.juke_read(o)
j.on=j.on==1 and 0 or 1
j.t0=G.area_tick()
j.v=j.v+1
j.by=g7.globalIndex or 0
G.juke_write(o,j)
local data={ofp=G.PACKET_JUKE,id=tonumber(o.oSyncID)or 0,code=j.code,on=j.on,t0=j.t0,
v=j.v,by=j.by}
if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)
OF.util.optional("play_sound",nil,j.on==1 and(SOUND_MENU_CLICK_FILE_SELECT or 0)or(SOUND_MENU_CHANGE_SELECT or 0),
gMarioStates[0].marioObj.header.gfx.cameraToObject)
return true
end
function G.juke_frame(m)
if m==nil or m.playerIndex~=0 or G.JUKE_BHV==nil then return false end
local c=m.controller
if c==nil or not OF.util.has_flag(c.buttonPressed or 0,Y_BUTTON or 0x0080)then return false end
if me~=nil or G.pipe_riding()or aS~=nil then return false end
if OF.forge~=nil and OF.forge.open==true then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or G.automatic(m)then return false end
local o=G.juke_at_hand(m)
if o==nil then return false end
G.juke_switch(o)
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
return true
end
function G.hear_juke(data)
if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
local li=OF.util.optional("network_local_index_from_global",nil,math.floor(tonumber(data.by)or-1))
local fM=li~=nil and gNetworkPlayers[li]or nil
local who=li~=nil and gMarioStates[li]or nil
if fM==nil or who==nil or not fM.connected or not aA(fM)or O(li)then return false end
for _,o in ipairs(T(G.JUKE_BHV))do
if(tonumber(o.oSyncID)or 0)==data.id then
local dr=G.JUKE_REACH+400
if(who.pos.x-o.oPosX)^2+(who.pos.z-o.oPosZ)^2>dr*dr then return false end
local j=G.juke_read(o)
if data.v<j.v or(data.v==j.v and data.by<=j.by)then return false end
G.juke_write(o,{code=j.code,on=data.on,t0=data.t0,v=data.v,by=data.by})
return true
end
end
return false
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_JUKE,{fields={id="int",code="int",on="int",t0="int",v="int",
by="gi"}},G.hear_juke)
end
G.jukeHeard=nil
function G.juke_gain(d)
local u=ad((d-G.JUKE_NEAR)/(G.JUKE_FAR-G.JUKE_NEAR),0,1)
return(1-u)*(1-u)
end
function G.jukes_frame()
local M=OF.music
if M==nil or type(M.set_jukebox)~="function"then return nil end
local m=gMarioStates[0]
if m==nil or G.JUKE_BHV==nil or O(0)then
G.jukeHeard=nil
M.set_jukebox(nil)
return nil
end
local best,eS,fN=nil,nil,nil
local outside=nil
for _,o in ipairs(T(G.JUKE_BHV))do
local j=G.juke_read(o)
if j.on==1 then
local eT=G.JUKE_FAR+(o==G.jukeHeard and G.JUKE_HOLD or 0)
local d=math.sqrt((m.pos.x-o.oPosX)^2+(m.pos.y-o.oPosY)^2+(m.pos.z-o.oPosZ)^2)
if d<=eT and(eS==nil or d<eS)then best,eS,fN=o,d,j end
if outside==nil or d<outside then outside=d end
end
end
G.jukeHeard=best
if best==nil then
local world=nil
if outside~=nil and outside<G.JUKE_FAR+G.JUKE_FADE then
world=ad((outside-G.JUKE_FAR)/G.JUKE_FADE,0,1)
end
M.set_jukebox(nil,nil,nil,world)
return nil
end
M.set_jukebox(fN.code,G.juke_gain(eS),(G.area_tick()-fN.t0)/30)
return best
end
local aE={}
function G.draw_jukes()
local eb=G.model("of_fp_juke_glow_geo")
if eb==nil then return 0 end
local n=0
local tick=G.area_tick()
for _,o in ipairs(T(G.JUKE_BHV))do
local j=G.juke_read(o)
if j.on==1 then
local id=tonumber(o.oSyncID)or 0
local name=aE[id]
if name==nil then
name="fpjukeG"..id
aE[id]=name
end
local beat=((tick-j.t0)%G.JUKE_PULSE)/G.JUKE_PULSE
local k=1.0+0.025*math.cos(beat*2*math.pi)
show(name,eb,o.oPosX,o.oPosY,o.oPosZ,0,o.oFaceAngleYaw or 0,0,k,1.0,k)
n=n+1
end
end
return n
end
function G.use_label_juke(m)
if m==nil or OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or G.automatic(m)then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
if me~=nil or G.pipe_riding()then return nil end
local o=G.juke_at_hand(m)
if o==nil then return nil end
local j=G.juke_read(o)
return{x=o.oPosX,y=o.oPosY+40,z=o.oPosZ,word=j.on==1 and"Stop"or"Play"}
end
G.PURPLE_PRESSED={[1]=true,[2]=true,[4]=true}
G.PURPLE_ACTION="purpleall"
G.PURPLE_GAP=90
G.purplesAll=false
G.purpleFlippedAt=-999
function G.purples_frame()
local bhv=id_bhvFloorSwitchHardcodedModel
if bhv==nil then return false end
local list=T(bhv)
if#list==0 then
G.purplesAll=false
return false
end
local all,ec,cq=true,nil,nil
for _,o in ipairs(list)do
if not G.PURPLE_PRESSED[o.oAction or 0]then
all=false
break
end
if cq==nil or(o.oTimer or 0)<cq then ec,cq=o,o.oTimer or 0 end
end
local edge=all and not G.purplesAll
G.purplesAll=all
if not edge then return false end
local m=gMarioStates[0]
if m==nil or m.marioObj==nil or m.marioObj.platform~=ec or O(0)then return false end
if OF.util.is_host()then return G.host_purples()end
if OF.util.asks(OF.net,"host_does")then return OF.net.host_does(G.PURPLE_ACTION,0)end
return false
end
function G.host_purples()
if not OF.util.is_host()then return false,"Only the host."end
if now()-G.purpleFlippedAt<G.PURPLE_GAP and now()>=G.purpleFlippedAt then return false end
if not OF.util.asks(OF.spawner,"host_onoff")then return false end
local ok=OF.spawner.host_onoff(0)
if ok then G.purpleFlippedAt=now()end
return ok
end
hook_event(HOOK_ON_MODS_LOADED,function()
if G.rowsAdded==nil then G.add_rows()end
if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(G.PURPLE_ACTION,"round_move",function(cJ)
if not OF.util.is_host()then return false,"Only the host."end
if O(tonumber(cJ)or 0)then return false,"Not inside a round"end
return G.host_purples()
end)
end
end)
G.FLIP_FRAMES=7
G.FLIP_GAP=10
G.PACKET_FLIP="fpflip"
G.PACKET_FLIP_ASK="fpflipask"
G.FLIP_ACTIONS={}
for _,name in ipairs({"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP",
"ACT_BACKFLIP","ACT_SIDE_FLIP","ACT_WALL_KICK_AIR","ACT_STEEP_JUMP","ACT_WATER_JUMP",
"ACT_SPECIAL_TRIPLE_JUMP","ACT_FLYING_TRIPLE_JUMP","ACT_TOP_OF_POLE_JUMP","ACT_HOLD_JUMP",
"ACT_RIDING_SHELL_JUMP","ACT_BURNING_JUMP"})do
local v=_G[name]
if type(v)=="number"then G.FLIP_ACTIONS[v]=true end
end
G.flips={}
local function ba()
local eU=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if eU==nil then return"0"end
return tostring(eU.currLevelNum)..":"..tostring(eU.currAreaIndex)..":"..tostring(eU.currActNum)
end
function G.flip_count()
return G.flips[ba()]or 0
end
G.FLIP_SOUNDS={"SOUND_GENERAL2_SWITCH_TICK_FAST","SOUND_GENERAL_BUTTON_PRESS_2","SOUND_MENU_CLICK_FILE_SELECT"}
function G.flip_click()
for _,name in ipairs(G.FLIP_SOUNDS)do
local v=_G[name]
if type(v)=="number"then
local m=gMarioStates~=nil and gMarioStates[0]or nil
local src=m~=nil and m.marioObj~=nil and m.marioObj.header.gfx.cameraToObject or gGlobalSoundSource
OF.util.optional("play_sound",nil,v,src)
return true
end
end
return false
end
function G.flip_take(n)
n=math.floor(tonumber(n)or 0)
local key=ba()
if n>(G.flips[key]or 0)then
G.flips[key]=n
G.flipAt=now()
if G.FLIP_BHV~=nil and#G.panels()>0 then G.flip_click()end
return true
end
return false
end
G.FLIP_KINDS={
[1]={colour="red",cells=1},[2]={colour="blue",cells=1},
[3]={colour="red",cells=2},[4]={colour="blue",cells=2},
[5]={colour="red",cells=1,onlyOn=true},[6]={colour="blue",cells=1,onlyOn=true},
[7]={colour="red",cells=2,onlyOn=true},[8]={colour="blue",cells=2,onlyOn=true},
}
G.FLIP_ON_ABOVE,G.FLIP_ON_EDGE=300,40
local function aj(o)
return G.FLIP_KINDS[math.floor(tonumber(o.oBehParams2ndByte)or 1)]or G.FLIP_KINDS[1]
end
G.flip_kind=aj
local function b_(kind)
return at_load("smlua_collision_util_get",kind.cells==2 and"of_fp_flip2_col"or"of_fp_flip_col")
end
local function cK(o)
if o==nil then return end
o.collisionData=b_(aj(o))
o.oCollisionDistance=1000
o.oDrawingDistance=20000
o.oFlags=OF.util.asks(OF.util,"add_flag")and OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
or o.oFlags
xo(o).shown=nil
end
function G.flip_solid(colour,n)
return(math.floor(n)%2==0)==(colour=="red")
end
function G.flip_setup(o)
if o==nil then return end
local cr=(OF.spawner~=nil and OF.spawner.BUILD_CELL)or 200
local yaw=(math.floor(((tonumber(o.oFaceAngleYaw)or 0)%0x10000)/0x4000+0.5)%4)*0x4000
o.oFaceAngleYaw,o.oMoveAngleYaw=am(yaw),am(yaw)
local kind=aj(o)
local function ed(v,half)return math.floor((v-half)/cr+0.5)*cr+half end
local cL=(yaw==0 or yaw==0x8000)
local iF=(kind.cells==2 and cL)and cr/2 or 0
local iG=(kind.cells==2 and not cL)and cr/2 or 0
o.oPosX,o.oPosZ=ed(o.oPosX,iF),ed(o.oPosZ,iG)
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
end
function G.flip_ease(u)
u=ad(u,0,1)
local v=1-u
return 1-v*v*v
end
function G.flip_pose(kind,dt)
local whole=math.floor(dt)
local part=dt-whole
local before=G.flip_solid(kind.colour,whole)
local after=G.flip_solid(kind.colour,whole+1)
local e=G.flip_ease(part)
local solid=before
if part>0 and e>=0.5 then solid=after end
local ee=kind.cells==2 and"2"or""
local name="of_fp_flip_"..kind.colour..ee..(solid and"_geo"or"_ghost_geo")
local eV=part==0 and 0 or math.floor(e*0x8000)
return name,eV,part==0 and before
end
local function cM(o)
if o==nil then return end
local kind=aj(o)
if o.collisionData==nil then o.collisionData=b_(kind)end
local n=G.flip_count()
local aw=xo(o).shown or n
if n-aw>1 then aw=n-1 end
if aw<n then aw=math.min(n,aw+1/G.FLIP_FRAMES)end
if aw>n then aw=n end
xo(o).shown=aw
local name,eW,floor=G.flip_pose(kind,aw)
o.oFaceAnglePitch,o.oFaceAngleRoll=am(eW),0
local want=G.model(name)
if want~=nil and xo(o).wore~=want then
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,want)end
xo(o).wore=want
end
if floor and o.collisionData~=nil then
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 6,O_FACE_ANGLE_INDEX or 18)
if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
end
G.FLIP_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,cK,cM,"of fp flip")
function G.panels()
return T(G.FLIP_BHV)
end
function G.flip_jumped(m)
if m==nil or m.playerIndex~=0 or G.FLIP_BHV==nil then return false end
if not G.FLIP_ACTIONS[m.action or-1]then return false end
if#G.panels()==0 then return false end
if not G.flip_counts_jump(m,G.panels())then return false end
if now()-(G.flipAt or-999)<G.FLIP_GAP and now()>=(G.flipAt or-999)then return false end
local n=G.flip_count()+1
G.flip_take(n)
local data={ofp=G.PACKET_FLIP,n=n}
if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)
return true
end
function G.flip_counts_jump(m,cN)
local cO=true
for _,o in ipairs(cN)do
if not aj(o).onlyOn then cO=false break end
end
if not cO then return true end
for _,o in ipairs(cN)do
local kind=aj(o)
local dy=m.pos.y-o.oPosY
if dy>=-G.FLIP_THICK and dy<=G.FLIP_ON_ABOVE then
local yaw=aH(o.oFaceAngleYaw or 0)
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local iH=dx*math.cos(yaw)-dz*math.sin(yaw)
local iI=dx*math.sin(yaw)+dz*math.cos(yaw)
if math.abs(iH)<=100*kind.cells+G.FLIP_ON_EDGE and math.abs(iI)<=100+G.FLIP_ON_EDGE then
return true
end
end
end
return false
end
function G.hear_flip(data)
if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
return G.flip_take(data.n)
end
function G.hear_flip_ask(data)
if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
local n=G.flip_count()
if n<=0 then return false end
local from=OF.util.local_from_global(data.k)
if from==nil or from==0 then return false end
local cs={ofp=G.PACKET_FLIP,n=n}
if OF.util.asks(OF.spawner,"mover_stamp_room")then cs=OF.spawner.mover_stamp_room(cs)end
OF.util.send_to_player(from,cs)
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_FLIP,{fields={n="int",lv="int?",ar="int?",ac="int?"}},G.hear_flip)
OF.packet_kind(G.PACKET_FLIP_ASK,{fields={k="gi",lv="int?",ar="int?",ac="int?"}},
G.hear_flip_ask)
end
G.flipAsked=nil
function G.flip_ask()
local key=ba()
if G.flipAsked==key or G.FLIP_BHV==nil then return false end
if#G.panels()==0 then return false end
G.flipAsked=key
local data={ofp=G.PACKET_FLIP_ASK,k=network_global_index_from_local(0)}
if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)
return true
end
G.SNAKE_SEG=200
G.SNAKE_LEN={[102]=5,[103]=9}
local br=setmetatable({},{__mode="k"})
function G.snake_track(aO)
local t=br[aO]
if t~=nil then return t end
local ff=aO.spec.points
local c0,total={},0
for _,cP in ipairs(aO.legs)do
if not cP.wait then
local a,b=ff[cP.a],ff[cP.b]
local fg=math.sqrt((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)
c0[#c0+1]={a=a,b=b,start=cP.start,frames=cP.frames,from=total,len=fg}
total=total+fg
end
end
t={legs=c0,total=math.max(1,total)}
br[aO]=t
return t
end
function G.snake_along(track,t)
local c1=0
for _,a4 in ipairs(track.legs)do
if t<a4.start then return c1 end
if t<a4.start+a4.frames then
local f=a4.frames>0 and(t-a4.start)/a4.frames or 1
return a4.from+a4.len*ad(f,0,1)
end
c1=a4.from+a4.len
end
return c1
end
function G.snake_point(track,s)
s=s%track.total
for _,bF in ipairs(track.legs)do
if s<=bF.from+bF.len or bF==track.legs[#track.legs]then
local f=bF.len>0 and(s-bF.from)/bF.len or 0
f=ad(f,0,1)
local a,b=bF.a,bF.b
local yaw=(b.x~=a.x or b.z~=a.z)and math.atan(b.x-a.x,b.z-a.z)or nil
return a.x+(b.x-a.x)*f,a.y+(b.y-a.y)*f,a.z+(b.z-a.z)*f,yaw
end
end
return 0,0,0,nil
end
function G.snake_frame(o)
local S=spawner()
if S==nil or type(S.mover_state)~="function"then return nil end
local state=S.mover_state(o)
if state==nil then return nil end
local t=S.mover_phase(o,state,S.mover_now(),type(S.tempo_rate)=="function"and S.tempo_rate()or 1)
return t,state
end
local segs={}
local function c2(o)
if o==nil then return end
o.collisionData=at_load("smlua_collision_util_get","of_fp_snake_col")
o.oCollisionDistance=1200
o.oDrawingDistance=20000
o.oFlags=J.asks(J,"add_flag")and J.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
or o.oFlags
end
function G.snake_place(ah,iJ)
local al,k=xo(ah).parent,xo(ah).index
if al==nil or k==nil or(al.activeFlags or 0)==0
or(tonumber(al.oSyncID)or 0)~=(xo(ah).parentId or-1)then
return false
end
local t,state=G.snake_frame(al)
if t==nil then return false end
local tl=state.timeline
local track=G.snake_track(tl)
local n=G.SNAKE_LEN[math.floor(tonumber(al.oBehParams2ndByte)or 0)]or 5
local step=math.min(G.SNAKE_SEG,track.total/n)
local s=G.snake_along(track,t%tl.period)+k*step
local x,y,z,yaw=G.snake_point(track,s)
local nx=(tonumber(al.oHomeX)or 0)+x
local ny=(tonumber(al.oHomeY)or 0)+y
local nz=(tonumber(al.oHomeZ)or 0)+z
local fO,fP,fQ=nx-ah.oPosX,ny-ah.oPosY,nz-ah.oPosZ
ah.oVelX,ah.oVelY,ah.oVelZ=0,0,0
local du=(spawner()or{}).MOVER_CARRY or 150
if fO*fO+fP*fP+fQ*fQ<=du*du then ah.oVelX,ah.oVelY,ah.oVelZ=fO,fP,fQ end
ah.oPosX,ah.oPosY,ah.oPosZ=nx,ny,nz
if k==n-1 and yaw~=nil then
local q=(math.floor(yaw/(math.pi/2)+0.5)%4)*0x4000
ah.oFaceAngleYaw=am(q)
ah.oMoveAngleYaw=ah.oFaceAngleYaw
else
ah.oFaceAngleYaw=al.oFaceAngleYaw or 0
end
ah.oFaceAnglePitch,ah.oFaceAngleRoll=0,0
return true
end
local function c3(o)
if o==nil then return end
if not G.snake_place(o)then
J.optional("obj_mark_for_deletion",nil,o)
return
end
if o.collisionData==nil then o.collisionData=at_load("smlua_collision_util_get","of_fp_snake_col")end
J.optional("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 6,O_FACE_ANGLE_INDEX or 18)
if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
G.SNAKE_SEG_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,c2,c3,"of fp snake")
function G.snake_body(o)
if o==nil or G.SNAKE_SEG_BHV==nil then return 0 end
local n=G.SNAKE_LEN[math.floor(tonumber(o.oBehParams2ndByte)or 0)]or 5
local id=tonumber(o.oSyncID)or 0
local cd=segs[o]
if cd==nil or cd.id~=id then
cd={id=id,list={}}
segs[o]=cd
end
local fR,fS=G.model("of_fp_snake_geo"),G.model("of_fp_snake_head_geo")
for k=1,n-1 do
local bG=cd.list[k]
if bG==nil or(bG.activeFlags or 0)==0 or xo(bG).parent~=o then
bG=nil
if J.asks(aY(),"spawn_non_sync")then
bG=aY().spawn_non_sync(G.SNAKE_SEG_BHV,k==n-1 and fS or fR,
o.oPosX,o.oPosY,o.oPosZ,function(s)
xo(s).parent,xo(s).parentId,xo(s).index=o,id,k
end)
end
cd.list[k]=bG
if bG~=nil then G.snake_place(bG)end
end
end
return n
end
function G.snake_ridden(o,bb)
if bb==nil or o==nil then return false end
if bb==o then return true end
local fh=segs[o]
if fh==nil then return false end
for _,g8 in pairs(fh.list)do
if g8==bb then return true end
end
return false
end
function G.snake_forget()
for k in pairs(segs)do segs[k]=nil end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
G.gun_frame(m)
G.sling_frame(m)
G.pipe_frame(m)
G.juke_frame(m)
if OF.util.asks(OF.catapult,"frame")then OF.catapult.frame(m)end
if OF.logic~=nil and OF.util.asks(OF.logic.circuit,"use_frame")then
OF.logic.circuit.use_frame(m)
end
end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgeplay.lua"})
hook_event(HOOK_ON_SET_MARIO_ACTION,function(m)
G.flip_jumped(m)
end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgeplay.lua"})
hook_event(HOOK_UPDATE,function()
G.drawRun=G.drawRun%1000000+1
G.draw_guns()
G.rounds_frame()
G.draw_slings()
G.pipes_frame()
G.boxes_try()
G.things_try()
G.things_frame()
G.pools_sweep()
G.jukes_frame()
G.draw_jukes()
G.purples_frame()
if OF.util.asks(OF.catapult,"update")then OF.catapult.update()end
sweep()
G.puffs_frame()
G.gun_camera()
if OF.util.asks(OF.catapult,"camera")then OF.catapult.camera()end
G.flip_ask()
G.crystal_frame()
end,{group="FREE",lend="of_forgeplay.lua"})
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()
G.draw_arcs()
if OF.util.asks(OF.catapult,"draw_aim")then OF.catapult.draw_aim()end
G.draw_gun_cross()
G.draw_use_label()
if OF.util.asks(OF.catapult,"draw_meter")then OF.catapult.draw_meter()end
end,{group="FREE",lend="of_forgeplay.lua"})
G.CRYSTAL_KEY="ofCrys"
G.CRYSTAL_HIT_R=70
G.CRYSTAL_HIT_H=30
G.CRYSTAL_MARIO_R=37
G.CRYSTAL_MARIO_H=160
G.CRYSTAL_SAME=2
G.CRYSTAL_MET=24
G.CRYSTAL_SPEED=10
G.CRYSTAL_SPIN=0x800
G.CRYSTAL_TILE=4000
G.CRYSTAL_TILES=5
G.CRYSTAL_PLATE=200
G.CRYSTAL_PLATE_HIGH=20
G.CRYSTAL_WIDE=32000
G.CRYSTAL_SEQ_MAX=999999999
function G.crystal_encode(level,area,y,seq)
return string.format("%.0f:%.0f:%.0f:%.0f",math.floor(level),math.floor(area),math.floor(y+0.5),
math.floor(seq))
end
function G.crystal_parse(text)
if type(text)~="string"then return nil end
local l,a,y,s=string.match(text,"^(-?%d+):(-?%d+):(-?%d+):(%d+)$")
if l==nil then return nil end
return{level=tonumber(l),area=tonumber(a),y=tonumber(y),seq=tonumber(s)}
end
function G.crystal_winner(rows,level,area)
local best=nil
for g9,text in pairs(rows)do
local e=G.crystal_parse(text)
if e~=nil and e.level==level and e.area==area
and(best==nil or e.seq>best.seq or(e.seq==best.seq and g9>best.gi))then
e.gi=g9
best=e
end
end
return best
end
function G.crystal_next_seq(rows,level,area)
local w=G.crystal_winner(rows,level,area)
local n=(w~=nil and w.seq or 0)+1
if n>G.CRYSTAL_SEQ_MAX then n=1 end
return n
end
function G.crystal_approach(now,target,speed)
speed=math.abs(tonumber(speed)or G.CRYSTAL_SPEED)
if now<target then return math.min(target,now+speed)end
return math.max(target,now-speed)
end
function G.crystal_touches(iK,ha,iL,iM,hb,iN,scale)
scale=tonumber(scale)or 1
local r=G.CRYSTAL_HIT_R*scale+G.CRYSTAL_MARIO_R
local dx,dz=iK-iM,iL-iN
if dx*dx+dz*dz>=r*r then return false end
if ha>hb+G.CRYSTAL_HIT_H*scale then return false end
if hb>ha+G.CRYSTAL_MARIO_H then return false end
return true
end
function G.crystal_standing(dH,y)
if y==nil then return false end
for _,h in ipairs(dH)do
if math.abs(h-y)<=G.CRYSTAL_SAME then return true end
end
return false
end
function G.crystal_tiles(x,z)
local hg,n=G.CRYSTAL_TILE,G.CRYSTAL_TILES
local hc,hd=math.floor(x/hg+0.5),math.floor(z/hg+0.5)
local half=math.floor((n-1)/2)
local out={}
for i=-half,n-1-half do
for j=-half,n-1-half do
out[#out+1]={(hc+i)*hg,(hd+j)*hg}
end
end
return out,hc..":"..hd
end
function G.crystal_spun(yaw,moving)
yaw=math.floor(tonumber(yaw)or 0)
if not moving and yaw%0x10000==0 then return 0 end
local out=(yaw+G.CRYSTAL_SPIN)%0x10000
if out>=0x8000 then out=out-0x10000 end
return out
end
do
local N={place=nil,seen=nil,mode=nil,level=nil,target=nil,from=nil,
moving=false,first=false,arrived=true,plates={},plateKey=nil,
told=nil,factor=1,inside=nil}
G.crystalState=N
local function b0(o)
o.oFlags=OF.util.add_flag(o.oFlags,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
o.oFaceAngleYaw=0
o.oInteractType=0
o.oIntangibleTimer=-1
o.hitboxRadius=G.CRYSTAL_HIT_R
o.hitboxHeight=G.CRYSTAL_HIT_H
end
G.CRYSTAL_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,b0,nil,"of fp crystal")
local function az()
local rows={}
for _,entry in ipairs(OF.util.connected_players())do
local he=entry.localIndex
local hf=gNetworkPlayers[he]
local row=gPlayerSyncTable[he]
local text=row~=nil and row[G.CRYSTAL_KEY]or nil
if hf~=nil and type(text)=="string"and text~=""then rows[hf.globalIndex]=text end
end
return rows
end
G.crystal_rows=az
function G.water_plates_drop(eX)
for i=#eX.plates,1,-1 do
OF.util.drop_own(eX.plates[i])
eX.plates[i]=nil
end
eX.plateKey=nil
end
local function b2()G.water_plates_drop(N)end
local function ct(p)p.oFaceAngleYaw,p.oFaceAnglePitch,p.oFaceAngleRoll=0,0,0 end
function G.water_plates(st,h)
local m=gMarioStates[0]
local model=G.model("of_slp_plate_watersurface_geo")
if m==nil or m.pos==nil or model==nil or h==nil then return end
local hh,n=G.CRYSTAL_TILE,G.CRYSTAL_TILES
local fT,fU=math.floor(m.pos.x/hh+0.5),math.floor(m.pos.z/hh+0.5)
local half=math.floor((n-1)/2)
local k=G.CRYSTAL_TILE/G.CRYSTAL_PLATE
local y=h-G.CRYSTAL_PLATE_HIGH
local moved=st.plateKey==nil or st.cellX~=fT or st.cellZ~=fU
local i=0
for a=-half,n-1-half do
for b=-half,n-1-half do
i=i+1
local x,z=(fT+a)*hh,(fU+b)*hh
local o=st.plates[i]
if o~=nil and not OF.util.owns(o)then o=nil end
if o==nil and OF.util.asks(OF.slots,"spawn_non_sync")then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,ct)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,k,1,k)
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
end
st.plates[i]=o
moved=true
end
if o~=nil and(moved or o.oPosY~=y)then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
end
end
end
st.plateKey,st.cellX,st.cellZ=true,fT,fU
end
local function aX(h)G.water_plates(N,h)end
local function aQ(h)
if N.mode=="box"then
if not OF.util.asks(OF.modifiers,"water_to")then return false end
local ok=OF.modifiers.water_to(h/N.factor)
local manager=id_bhvInitializeChangingWaterLevel~=nil
and OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvInitializeChangingWaterLevel)or nil
if ok and manager~=nil and manager.oAction~=0 then manager.oTimer=0 end
return ok
end
local V=OF.venues
if V==nil or not OF.util.asks(V,"water_add")then return false end
if V.water[G.CRYSTAL_KEY]==nil then
local W=G.CRYSTAL_WIDE
local bottom=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
V.water_add(G.CRYSTAL_KEY,-W,-W,W,W,h,bottom)
else
V.water_lift(G.CRYSTAL_KEY,h)
end
aX(h)
return true
end
local function ae(ef)
if N.mode=="box"and not ef and OF.util.asks(OF.modifiers,"water_to")then
OF.modifiers.water_to(nil)
end
if OF.util.asks(OF.venues,"water_remove")then OF.venues.water_remove(G.CRYSTAL_KEY)end
if ef then
for i=#N.plates,1,-1 do N.plates[i]=nil end
N.plateKey=nil
else
b2()
end
N.mode,N.level,N.target,N.from,N.moving,N.first,N.seen=nil,nil,nil,nil,false,false,nil
end
G.crystal_release=ae
local function bH()
if N.mode=="box"or(N.mode==nil and OF.util.asks(OF.modifiers,"water_here")
and OF.modifiers.water_here())then
return(tonumber(OF.util.optional("get_water_level",nil,0))or 0)*N.factor
end
return N.level
end
local function bI(y,o,fV)
if N.mode==nil then
N.mode=(OF.util.asks(OF.modifiers,"water_here")and OF.modifiers.water_here())and"box"or"sheet"
end
N.target,N.from=y,o
if N.mode=="box"then
N.level=bH()
elseif N.level==nil then
local eg=o~=nil and tonumber(OF.util.optional("find_floor_height",nil,o.oPosX,o.oPosY+50,o.oPosZ))
or nil
local eh=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
if eg==nil or eg<=eh+100 or eg>y then eg=y-400 end
N.level=eg
end
if fV then
N.level,N.moving,N.first=y,false,false
aQ(y)
return
end
N.moving,N.first=true,true
if N.mode=="sheet"and not N.told and OF.util.asks(OF.venues,"water_swimmable")
and not OF.venues.water_swimmable()then
N.told=true
if OF.util.asks(OF.notify,"show")then
OF.notify.show("This level has no water: the crystal's water is only a picture.","info",4)
end
end
end
local function b1()
if not N.moving or N.target==nil then return end
local speed=gLevelValues~=nil and tonumber(gLevelValues.wdwWaterLevelSpeed)or nil
if OF.util.asks(OF.sounds,"play_from")then
if N.first then
OF.sounds.play_from(N.from,SOUND_GENERAL_WATER_LEVEL_TRIG)
else
OF.sounds.play_from(N.from,SOUND_ENV_WATER_DRAIN)
end
end
N.first=false
N.level=G.crystal_approach(N.level or N.target,N.target,speed or G.CRYSTAL_SPEED)
if not aQ(N.level)or N.level==N.target then N.moving=false end
end
local function bJ(list,eY)
local m=gMarioStates[0]
if m==nil or m.pos==nil or OF.util.optional("is_player_active",0,m)==0 then
N.inside=nil
return
end
local ce=nil
for _,o in ipairs(list)do
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
if G.crystal_touches(m.pos.x,m.pos.y,m.pos.z,o.oPosX,o.oPosY,o.oPosZ,s~=nil and s.y or 1)then
ce=o
break
end
end
local was=N.inside
N.inside=ce
if ce==nil or ce==was or N.moving then return end
local now=bH()
if now~=nil and math.abs(ce.oPosY-now)<=G.CRYSTAL_MET then return end
local seq=G.crystal_next_seq(az(),eY.currLevelNum,eY.currAreaIndex)
OF.util.publish_row(0,G.CRYSTAL_KEY,G.crystal_encode(eY.currLevelNum,eY.currAreaIndex,ce.oPosY,seq))
end
function G.crystal_frame()
local np=gNetworkPlayers[0]
if np==nil or G.CRYSTAL_BHV==nil then return end
local place=np.currLevelNum..":"..np.currAreaIndex
if N.place~=place then
ae(true)
N.place,N.arrived,N.told=place,true,nil
end
local list,bz={},{}
for _,o in ipairs(T(G.CRYSTAL_BHV))do
if o.activeFlags~=0 then
list[#list+1]=o
bz[#bz+1]=o.oPosY
end
end
if#list==0 then
if N.mode~=nil then ae(false)end
return
end
N.factor=OF.util.asks(OF.warp,"land_height_factor")and OF.warp.land_height_factor()or 1
local free=not O(0)
local w=free and G.crystal_winner(az(),np.currLevelNum,np.currAreaIndex)or nil
if w~=nil and not G.crystal_standing(bz,w.y)then w=nil end
if w==nil then
if N.mode~=nil then ae(false)end
else
local stamp=w.seq..":"..w.gi
if stamp~=N.seen then
N.seen=stamp
local from=nil
for _,o in ipairs(list)do
if math.abs(o.oPosY-w.y)<=G.CRYSTAL_SAME then from=o break end
end
bI(w.y,from,N.arrived)
end
end
N.arrived=false
b1()
if N.mode=="sheet"and not N.moving then aX(N.level)end
if free then bJ(list,np)else N.inside=nil end
for _,o in ipairs(list)do
local turning=o==N.from and N.moving
if turning or o.oFaceAngleYaw~=0 then o.oFaceAngleYaw=G.crystal_spun(o.oFaceAngleYaw,turning)end
end
end
function G.crystal_forget()
ae(true)
N.place=nil
return true
end
end
G.ROWS={
{key="wlcrystal",name="Water-level crystal",family="switches",
tags="water crystal diamond level rise flood wet dry",
help="touch it and the water rises - or drains - to its height; several at different heights, as in Wet-Dry World"},
}
function G.ghost_look()return{parts={}}end
function G.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")or G.CRYSTAL_BHV==nil
or E_MODEL_WDW_WATER_LEVEL_DIAMOND==nil then
return 0
end
local n=0
for _,r in ipairs(G.ROWS)do
local row={key=r.key,name=r.name,bhv=G.CRYSTAL_BHV,model=E_MODEL_WDW_WATER_LEVEL_DIAMOND,
family=r.family,tags=r.tags,body="TH",help=r.help,ghost_look=G.ghost_look}
if S.add_row(row)then n=n+1 end
end
G.rowsAdded=n
return n
end
function G.forget()
for i=#G.puffs,1,-1 do G.puffs[i]=nil end
for i=#G.rounds,1,-1 do G.rounds[i]=nil end
G.snake_forget()
for k in pairs(G.gunDrawn)do G.gunDrawn[k]=nil end
for k in pairs(ao)do ao[k]=nil end
for k in pairs(av)do av[k]=nil end
for k in pairs(aE)do aE[k]=nil end
G.jukeHeard=nil
G.purplesAll=false
for k in pairs(bj)do bj[k]=nil end
G.forget_scans()
G.flipAsked=nil
for k in pairs(G.flips)do G.flips[k]=nil end
me=nil
aS=nil
G.pipe_forget()
for k in pairs(ai)do
ai[k]=nil
if OF.util.asks(OF.venues,"water_remove")then OF.venues.water_remove(k)end
end
if OF.util.asks(OF.catapult,"forget")then OF.catapult.forget()end
G.crystal_forget()
return true
end
G.SAME_AREA_WARP=WARP_TYPE_SAME_AREA or 3
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end,{group="FREE",lend="of_forgeplay.lua"})
hook_event(HOOK_ON_WARP,function(c4)
if c4~=G.SAME_AREA_WARP then G.forget()end
end,{group="FREE",lend="of_forgeplay.lua"})
function G.ready()
return true
end
