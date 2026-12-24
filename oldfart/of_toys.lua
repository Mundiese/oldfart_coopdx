OF=OF or{}
OF.kit=OF.kit or{}
local kit=OF.kit
local G=kit.toys or{}kit.toys=G
G.MODEL_K=4
G.KIND_EGG=1
G.KIND_SPIKEEGG=2
G.KIND_SPINY=3
G.KIND_DART=6
G.KIND_TIE=7
G.FX=20
G.FX_CURSOR=20
G.FX_AMMO=21
G.FX_BOW=22
G.ROWS={spikeegg="spikeegg",eggtoss="eggtoss",ribbon="ribbonbeam"}G.MODELS={spikeegg="of_toy_spikeegg_geo",ribbon="of_toy_ribbon_geo",cursor="of_toy_cursor_geo",}G.GAME_MODELS={egg="E_MODEL_YOSHI_EGG"}G.YOSHI_EGG_TALL=64
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}table.insert(OF.SLOT_NEEDS,function()return{_G[G.GAME_MODELS.egg]}end)G.SPIKE_FORWARD=26
G.SPIKE_UP=34
G.SPIKE_GRAVITY=2.4
G.SPIKE_LIFE=90
G.SPIKE_MOST=2
G.SPIKE_REST=24
G.SPIKE_SIZE=1.4
G.SPINY_LIFE=360
G.SPINY_SPEED=13
G.SPINY_TURN=0x280
G.SPINY_REACH=62
G.SPINY_WEDGES=2
G.SPINY_PUSH,G.SPINY_LIFT=22,22
G.SPINY_SEE=2500
G.SPINY_PREY=1500
G.SPINY_LOOK=15
G.SPINY_MODEL="E_MODEL_SPINY"G.SPINY_ANIMS="spiny_seg5_anims_05016EAC"G.SPINY_Y_OFFSET=-17
G.EGG_SPEED=52
G.EGG_LIFE=75
G.EGG_RANGE=1500
G.EGG_MOST=3
G.EGG_REACH=46
G.EGG_PUSH,G.EGG_LIFT,G.EGG_WEDGES=26,24,1
G.AMMO_MOST=6
G.AMMO_GROW=60
G.AMMO_DRAWN=6
G.SWEEP=48
G.SWEEP_LOW=-0x1A00
G.SWEEP_HIGH=0x1600
G.CURSOR_OUT=260
G.CURSOR_SIZE=3
G.EGG_SIZE=0.8
G.EGG_HELD=0.5
G.EGG_TRAIL=0.55
G.DART_SPEED=90
G.DART_LIFE=18
G.DART_REACH=56
G.TIE_LIFE=360
G.TIE_LEAST=150
G.TIE_MOST=1600
G.TIE_PULL=0.65
G.TIE_PULL_FRAMES=30
G.TIE_SHORTEST=90
G.TIE_COLOUR={r=255,g=110,b=180}G.TIE_LOOK=15
G.LINGER=45
G.REF_POINT,G.REF_PLAYER,G.REF_OBJECT=0,1,2
G.REF_UNIT=0x1000000
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local function bn()return OF.powerups end
local function mine()return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function X(gi)if gi==nil or gi<0 then return nil end
return OF.util.local_from_global(gi)end
local function P(ch)return kit.stands_down~=nil and ch~=nil and kit.stands_down(ch)==true
end
local function R(b1)if b1==nil or gNetworkPlayers==nil then return false end
if b1==0 then return true end
local np,me=gNetworkPlayers[b1],gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
local function N(name,o)
local id=_G[name]if type(id)~="number"then return end
local bo=o~=nil and o.header~=nil and o.header.gfx or nil
if bo~=nil and bo.cameraToObject~=nil then
OF.util.optional("play_sound",nil,id,bo.cameraToObject)end
end
local function ad(bE)return math.floor(bE or 0)%0x10000
end
local function ae(dx,dz,fallback)if dx*dx+dz*dz<0.0001 then return fallback or 0 end
return ad(math.floor(math.atan(dx,dz)*0x8000/math.pi))end
local function scale(o,s)
OF.util.optional("obj_scale",nil,o,s/G.MODEL_K)end
local function O(o)return(tonumber(o.oBehParams)or 0)%0x100-1
end
local function U(o)return tonumber(o.oBehParams2ndByte)or 0
end
local function J(o)return tonumber(o.oSubAction)or 0
end
local function ag(m,x,y,z,a0)
local p=bn()if p==nil or type(p.body_apart)~="function"then return false end
return p.body_apart(m,x,y,z)<a0*a0
end
local function aw(sx,sy,sz,dx,dy,dz)if OF.util.asks(OF.gadgets,"cast")then return OF.gadgets.cast(sx,sy,sz,dx,dy,dz)end
return nil
end
G.cast=aw
local function aj(x,y,z)if kit.floor_at~=nil then return kit.floor_at(x,y,z)end
return nil
end
function G.reflect(vx,ci,vz,cj,ny,ck,keep)
local d=vx*cj+ci*ny+vz*ck
keep=keep or 1
return(vx-2*d*cj)*keep,(ci-2*d*ny)*keep,(vz-2*d*ck)*keep
end
function G.sweep_pitch(t)
local k=0.5-0.5*math.cos((t or 0)*2*math.pi/G.SWEEP)return math.floor(G.SWEEP_LOW+(G.SWEEP_HIGH-G.SWEEP_LOW)*k)end
function G.along(yaw,a1,speed)
local r=math.pi/0x8000
local cp=math.cos(a1*r)return math.sin(yaw*r)*cp*speed,math.sin(a1*r)*speed,math.cos(yaw*r)*cp*speed
end
function G.flight_step(p,bf,aT)p.vy=p.vy-(bf or 0)
local aA=aT~=nil and aT(p.x,p.y,p.z,p.vx,p.vy,p.vz)or nil
if aA~=nil then
p.x,p.y,p.z=aA.x+(aA.nx or 0)*2,aA.y+(aA.ny or 0)*2,aA.z+(aA.nz or 0)*2
return aA
end
p.x,p.y,p.z=p.x+p.vx,p.y+p.vy,p.z+p.vz
return nil
end
function G.tie_length(bF,length,cl)if bF then return length end
local k=math.min(1,(cl or 0)/G.TIE_PULL_FRAMES)return math.max(G.TIE_SHORTEST,length*(1-G.TIE_PULL*k))end
function G.ref(what,which)return(what or 0)*G.REF_UNIT+math.max(0,math.floor(which or 0))%G.REF_UNIT
end
function G.unref(v)v=math.floor(tonumber(v)or 0)if v<0 then return G.REF_POINT,0 end
return math.floor(v/G.REF_UNIT),v%G.REF_UNIT
end
function G.ammo_after(n,ab,frames)if n>=G.AMMO_MOST then return G.AMMO_MOST,0 end
ab=ab+frames
while ab>=G.AMMO_GROW and n<G.AMMO_MOST do
n,ab=n+1,ab-G.AMMO_GROW
end
if n>=G.AMMO_MOST then ab=0 end
return n,ab
end
G.live=setmetatable({},{__mode="k"})G.spent=setmetatable({},{__mode="k"})G.memo=setmetatable({},{__mode="k"})
local function T(o)
local bp=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
if not OF.util.has_flag(o.oFlags or 0,bp)then
o.oFlags=OF.util.add_flag(o.oFlags or 0,bp)end
end
G.modelIds=G.modelIds or{}
local function ak(key)
local game=G.GAME_MODELS[key]if game~=nil and type(_G[game])=="number"then return _G[game]end
local name=G.MODELS[key]if name==nil then return nil end
local a2=G.modelIds[name]if a2~=nil then return a2 or nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,name)if type(id)~="number"or id==E_MODEL_ERROR_MODEL then id=nil end
G.modelIds[name]=id or false
return id
end
G.model_id=ak
function G.remove(o)if o==nil then return end
G.live[o]=nil
if U(o)<G.FX and OF.util.asks(OF.slots,"delete_synced")then
OF.slots.delete_synced(o)return
end
OF.util.optional("obj_mark_for_deletion",nil,o)end
function G.spend(o)if G.spent[o]~=nil then return end
G.spent[o]=J(o)if kit.hide~=nil then kit.hide(o)end
end
local function aa(o)T(o)
local kind=U(o)if kind==0 then return end
G.live[o]=true
local b_=o.header~=nil and o.header.gfx or nil
if kind==G.KIND_SPINY then
local a3=gObjectAnimations~=nil and gObjectAnimations[G.SPINY_ANIMS]or nil
if a3~=nil then
o.oAnimations=a3
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)end
o.oGraphYOffset=G.SPINY_Y_OFFSET
elseif kind==G.KIND_EGG then
G.egg_look(o,G.EGG_SIZE)G.saw_egg(O(o))elseif kind==G.KIND_SPIKEEGG then
scale(o,G.SPIKE_SIZE)elseif kind==G.KIND_DART or kind==G.KIND_TIE then
scale(o,1)elseif kind>=G.FX then
if b_~=nil then b_.skipInViewCheck=true end
scale(o,1)end
end
local function al(o)T(o)
local kind=U(o)if kind==0 then return end
if not G.live[o]then aa(o)end
if kind>=G.FX then
local bG=G.memo[o]or{idle=0}G.memo[o]=bG
bG.idle=bG.idle+1
if bG.idle>2 then G.remove(o)end
return
end
o.oSubAction=J(o)+1
local aL=G.spent[o]if aL~=nil then
if J(o)-aL>=G.LINGER then
G.spent[o]=nil
G.remove(o)end
return
end
local fn=G.FRAME[kind]if fn~=nil and not fn(o)then G.spend(o)end
end
G.obj_loop=al
if type(hook_behavior)=="function"and G.SYNC==nil then
G.SYNC=hook_behavior(nil,OBJ_LIST_DEFAULT,false,aa,al,"of toys")G.DECO=hook_behavior(nil,OBJ_LIST_UNIMPORTANT or OBJ_LIST_DEFAULT,false,aa,al,"of toys fx")end
function G.spawn(kind,key,x,y,z,a4)
local bhv,model=G.SYNC,ak(key)if key=="spiny"then model=_G[G.SPINY_MODEL]end
if type(bhv)~="number"or type(model)~="number"then return nil end
if not OF.util.asks(OF.slots,"spawn_lobby")then return nil end
local me=mine()
local o=OF.slots.spawn_lobby(bhv,model,x,y,z,function(o)o.oIntangibleTimer=-1
o.oBehParams=me+1
o.oBehParams2ndByte=kind
o.oSubAction=0
o.oHealth=0
if a4~=nil then a4(o)end
end)if o~=nil then aa(o)end
return o
end
function G.spawn_fx(kind,key,x,y,z)
local bhv,model=G.DECO,ak(key)if type(bhv)~="number"or type(model)~="number"then return nil end
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(o)o.oIntangibleTimer=-1
o.oBehParams2ndByte=kind
end)if o~=nil then aa(o)end
return o
end
local function put(o,x,y,z,yaw,a5,bq)o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw or 0,a5 or 0,bq or 0
local aE=o.header~=nil and o.header.gfx or nil
if aE~=nil then
aE.pos.x,aE.pos.y,aE.pos.z=x,y,z
aE.angle.x,aE.angle.y,aE.angle.z=a5 or 0,yaw or 0,bq or 0
end
end
local function ao(list,key,kind,model,x,y,z)
local o=list[key]if o==nil or not OF.util.alive(o)or not G.live[o]then
o=G.spawn_fx(kind,model,x,y,z)list[key]=o
if o==nil then return nil end
end
local cm=G.memo[o]if cm~=nil then cm.idle=0 end
return o
end
function G.count(bH)
local me,n=mine(),0
for o in pairs(G.live)do
if o.activeFlags~=0 and bH[U(o)]and O(o)==me and G.spent[o]==nil then
n=n+1
end
end
return n
end
function G.oldest(kind)
local me,best,aM=mine(),nil,-1
for o in pairs(G.live)do
if o.activeFlags~=0 and U(o)==kind and O(o)==me and G.spent[o]==nil
and J(o)>aM then
best,aM=o,J(o)end
end
return best
end
local function aF(o)return{x=o.oPosX,y=o.oPosY,z=o.oPosZ,vx=o.oVelX or 0,vy=o.oVelY or 0,vz=o.oVelZ or 0}end
local function aO(o,p)put(o,p.x,p.y,p.z,o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll)o.oVelX,o.oVelY,o.oVelZ=p.vx,p.vy,p.vz
end
local function ax(o)if OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0)end
end
local function aG(o,bI,br)if kit.strike_near==nil then return 0 end
local bs=G.memo[o]or{}G.memo[o]=bs
return kit.strike_near(o.oPosX,o.oPosY,o.oPosZ,bI,br,bs)end
local function am(o,bJ,b2,b3,bt)
local m=gMarioStates~=nil and gMarioStates[0]or nil
local cn=O(o)if m==nil or cn==mine()then return false end
if not ag(m,o.oPosX,o.oPosY,o.oPosZ,bJ)then return false end
if kit.hit_me==nil then return false end
return kit.hit_me(X(cn)or 0,o.oPosX,o.oPosZ,b2,b3,bt)==true
end
local function aH(o,bK)
local p=bn()if p==nil or type(p.room_is_fighting)~="function"or not p.room_is_fighting()then return false end
local owner=X(O(o))for bL=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[bL]if bL~=owner and m~=nil and R(bL)and not P(bL)and ag(m,o.oPosX,o.oPosY,o.oPosZ,bK)then
return true
end
end
return false
end
local function aI(o)return O(o)==mine()end
G.spikeRest=0
function G.throw_spike(m,at)if G.count({[G.KIND_SPIKEEGG]=true,[G.KIND_SPINY]=true})>=G.SPIKE_MOST then
return false,"Two are out already."end
local yaw=m.faceAngle.y or 0
local co=m.playerIndex or 0
local x,y,z=OF.util.lean_point(co,m.pos.x,m.pos.y+120,m.pos.z)if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
local a6=G.SPIKE_FORWARD+math.max(0,m.forwardVel or 0)*0.5
local cU,cV,cW=OF.util.lean_vec(co,math.sin(yaw*math.pi/0x8000)*a6,G.SPIKE_UP,math.cos(yaw*math.pi/0x8000)*a6)
local o=G.spawn(G.KIND_SPIKEEGG,"spikeegg",x,y,z,function(o)o.oVelX,o.oVelY,o.oVelZ=cU,cV,cW
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
end)if o==nil then return false,"This level has no space left for it."end
G.spikeRest=G.SPIKE_REST
N("SOUND_ACTION_THROW",m.marioObj)return true
end
function G.pick_quarry(x,y,z,bg)
local p=bn()if p==nil or type(p.room_is_fighting)~="function"or not p.room_is_fighting()then return nil end
local best,a7=nil,G.SPINY_SEE*G.SPINY_SEE
for bu=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[bu]if bu~=bg and m~=nil and R(bu)and not P(bu)then
local dx,dz=m.pos.x-x,m.pos.z-z
local d=dx*dx+dz*dz
if d<a7 then
local b4=gNetworkPlayers[bu]if b4~=nil and b4.globalIndex~=nil then best,a7=b4.globalIndex,d end
end
end
end
return best
end
function G.hatch(o)
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
ax(o)N("SOUND_OBJ_SPINY_UNK59",o)if not aI(o)then return end
local aU=G.pick_quarry(x,y,z,0)
local yaw=o.oFaceAngleYaw or 0
G.spawn(G.KIND_SPINY,"spiny",x,y,z,function(s)s.oAction=aU~=nil and aU+1 or 0
s.oMoveAngleYaw,s.oFaceAngleYaw=yaw,yaw
s.oForwardVel=0
s.oVelY=18
end)end
G.FRAME={}G.FRAME[G.KIND_SPIKEEGG]=function(o)if J(o)>G.SPIKE_LIFE then ax(o);return false end
local p=aF(o)
local dx,dy,dz=OF.util.pull_of(OF.util.thrower_frame_global(O(o)),p.x,p.y,p.z)
local g=G.SPIKE_GRAVITY
p.vx,p.vy,p.vz=p.vx+dx*g,p.vy+(dy+1)*g,p.vz+dz*g
local ap=G.flight_step(p,g,aw)if ap==nil and OF.util.on_planet()and OF.util.asks(OF.gravplanet,"ground_point")then
local bM,b5,b6,_,ux,uy,uz=OF.gravplanet.ground_point(p.x,p.y,p.z)if bM~=nil and(p.x-bM)*ux+(p.y-b5)*uy+(p.z-b6)*uz<0 then
p.x,p.y,p.z=bM+ux*2,b5+uy*2,b6+uz*2
ap={x=bM,y=b5,z=b6,nx=ux,ny=uy,nz=uz}end
end
if ap~=nil then
if-((ap.nx or 0)*dx+(ap.ny or 0)*dy+(ap.nz or 0)*dz)>0.6 then
aO(o,p)G.hatch(o)return false
end
p.vx,p.vy,p.vz=G.reflect(p.vx,p.vy,p.vz,ap.nx or 0,ap.ny or 0,ap.nz or 0,0.6)N("SOUND_GENERAL_BOX_LANDING",o)end
aO(o,p)o.oFaceAnglePitch=ad((o.oFaceAnglePitch or 0)+0x0C00)return true
end
local function aq(o)
local q=(tonumber(o.oAction)or 0)-1
if q>=0 then
local bN=X(q)
local m=bN~=nil and gMarioStates[bN]or nil
if m~=nil and R(bN)and not P(bN)then return m.pos.x,m.pos.z end
end
local aC=G.memo[o]or{}G.memo[o]=aC
if aC.prey~=nil and(not OF.util.alive(aC.prey)or aC.prey.activeFlags==0)then aC.prey=nil end
if(J(o)%G.SPINY_LOOK==0)or aC.prey==nil and aC.looked==nil then
aC.looked=true
local p=bn()
local best,a8=nil,G.SPINY_PREY*G.SPINY_PREY
if p~=nil and type(p.each_enemy)=="function"then
p.each_enemy(function(e)
local dx,dz=(e.oPosX or 0)-o.oPosX,(e.oPosZ or 0)-o.oPosZ
local d=dx*dx+dz*dz
if d<a8 then best,a8=e,d end
end)end
aC.prey=best
end
if aC.prey~=nil then return aC.prey.oPosX,aC.prey.oPosZ end
return nil
end
local function bw(aK)return kit.hostile~=nil and kit.hostile(aK)==true
end
G.onPlanet=setmetatable({},{__mode="k"})
function G.spiny_planet(o)
local GP=OF.gravplanet
local st=G.onPlanet[o]if st==nil then
local cq,cr,cs=GP.ground_point(o.oPosX,o.oPosY,o.oPosZ)st={x=cq or o.oPosX,y=cr or o.oPosY,z=cs or o.oPosZ,yaw=o.oMoveAngleYaw or 0,speed=0,vy=0}G.onPlanet[o]=st
end
local ct,cX=aq(o)if ct~=nil then
local lx,_,lz=GP.unchart_vec(st.x,st.y,st.z,ct-st.x,0,cX-st.z)
local want=ae(lx,lz,st.yaw)
local d=((want-st.yaw+0x8000)%0x10000)-0x8000
if d>G.SPINY_TURN then d=G.SPINY_TURN elseif d<-G.SPINY_TURN then d=-G.SPINY_TURN end
st.yaw=ad(st.yaw+d)end
st.speed=math.min(G.SPINY_SPEED,st.speed+1)GP.roll_step(st,4)GP.stand_on(o,st.x,st.y,st.z,0,st.yaw)o.oMoveAngleYaw=st.yaw
o.oForwardVel=st.speed
local aV=o.header~=nil and o.header.gfx or nil
if aV~=nil and aV.pos~=nil then aV.pos.x,aV.pos.y,aV.pos.z=o.oPosX,o.oPosY,o.oPosZ end
if am(o,G.SPINY_REACH,G.SPINY_PUSH,G.SPINY_LIFT,G.SPINY_WEDGES)then
N("SOUND_OBJ_SPINY_UNK59",o)end
if J(o)%2==0 then aG(o,G.SPINY_REACH,"ATTACK_KICK_OR_TRIP")end
return true
end
G.FRAME[G.KIND_SPINY]=function(o)if J(o)>G.SPINY_LIFE then ax(o);return false end
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"ground_point")then return G.spiny_planet(o)end
local yaw=o.oMoveAngleYaw or 0
local cu,cY=aq(o)if cu~=nil then
local want=ae(cu-o.oPosX,cY-o.oPosZ,yaw)
local d=((want-yaw+0x8000)%0x10000)-0x8000
if d>G.SPINY_TURN then d=G.SPINY_TURN elseif d<-G.SPINY_TURN then d=-G.SPINY_TURN end
yaw=ad(yaw+d)end
local speed=math.min(G.SPINY_SPEED,(o.oForwardVel or 0)+1)
local dx,dz=math.sin(yaw*math.pi/0x8000)*speed,math.cos(yaw*math.pi/0x8000)*speed
local wall=aw(o.oPosX,o.oPosY+30,o.oPosZ,dx*3,0,dz*3)if wall~=nil and math.abs(wall.ny or 0)<0.6 then
local rx,_,rz=G.reflect(dx,0,dz,wall.nx or 0,0,wall.nz or 0,1)yaw=ae(rx,rz,ad(yaw+0x8000))dx,dz=0,0
end
local nx,nz=o.oPosX+dx,o.oPosZ+dz
local ah,ay=aj(nx,o.oPosY+100,nz)if ah==nil then
nx,nz=o.oPosX,o.oPosZ
yaw=ad(yaw+0x8000)ah,ay=aj(nx,o.oPosY+100,nz)if ah==nil then ax(o);return false end
end
local vy=(o.oVelY or 0)-4
local y=o.oPosY+vy
if y<=ah then
y,vy=ah,0
if ay~=nil and bw(ay.type)then ax(o);return false end
end
o.oVelY=math.max(vy,-75)o.oForwardVel=speed
o.oMoveAngleYaw=yaw
put(o,nx,y,nz,yaw,0,0)if am(o,G.SPINY_REACH,G.SPINY_PUSH,G.SPINY_LIFT,G.SPINY_WEDGES)then
N("SOUND_OBJ_SPINY_UNK59",o)end
if J(o)%2==0 then aG(o,G.SPINY_REACH,"ATTACK_KICK_OR_TRIP")end
return true
end
G.ammo,G.ammoSince=G.AMMO_MOST,0
G.ammoOf,G.ammoSinceOf={},{}G.aim=nil
function G.saw_egg(cZ)
local bO=X(cZ)if bO==nil or bO==0 then return end
G.ammoOf[bO]=math.max(0,(G.ammoOf[bO]or G.AMMO_MOST)-1)end
function G.egg_look(o,size)if o==nil then return end
OF.util.optional("obj_scale",nil,o,size)
OF.util.optional("obj_set_billboard",nil,o)o.oGraphYOffset=-G.YOSHI_EGG_TALL*0.5*size
end
function G.aim_point(m,bP,bx)
local cv=m.playerIndex or 0
local x,y,z=OF.util.lean_point(cv,m.pos.x,m.pos.y+110,m.pos.z)
local dx,dy,dz=OF.util.lean_vec(cv,G.along(m.faceAngle.y or 0,bP,G.EGG_RANGE))
local aB=(bx or aw)(x,y,z,dx,dy,dz)if aB~=nil and aB.x~=nil then
return aB.x+(aB.nx or 0)*4,aB.y+(aB.ny or 0)*4,aB.z+(aB.nz or 0)*4,true
end
local cw=OF.gravplanet
if OF.util.on_planet()and OF.util.asks(cw,"ground_point")then
for k=1,24 do
local t=k/24
local cx,py,cy=x+dx*t,y+dy*t,z+dz*t
local b7,cz,cA,_,cB,cC,cD=cw.ground_point(cx,py,cy)if b7~=nil and(cx-b7)*cB+(py-cz)*cC+(cy-cA)*cD<0 then
return b7+cB*4,cz+cC*4,cA+cD*4,true
end
end
end
return x+dx,y+dy,z+dz,false
end
function G.egg_line(c_,c0,c1,tx,ty,tz)
local dx,dy,dz=tx-c_,ty-c0,tz-c1
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<1 then return 0,0,0,1 end
local k=G.EGG_SPEED/d
return dx*k,dy*k,dz*k,math.max(1,math.ceil(d/G.EGG_SPEED))end
function G.toss_egg(m,target,at)if G.ammo<=0 then return false,"Out of eggs - one grows back every two seconds."end
if G.count({[G.KIND_EGG]=true})>=G.EGG_MOST then return false end
local yaw=m.faceAngle.y or 0
local x,y,z=OF.util.lean_point(m.playerIndex or 0,m.pos.x,m.pos.y+110,m.pos.z)if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
if type(target)~="table"or target.x==nil then
local c2,c3,c4=G.aim_point(m,0)target={x=c2,y=c3,z=c4}end
local c5,c6,c7,frames=G.egg_line(x,y,z,target.x,target.y,target.z)
local o=G.spawn(G.KIND_EGG,"egg",x,y,z,function(o)o.oVelX,o.oVelY,o.oVelZ=c5,c6,c7
o.oHealth=math.min(frames,G.EGG_LIFE)o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
end)if o==nil then return false,"This level has no space left for it."end
G.ammo=G.ammo-1
N("SOUND_ACTION_THROW",m.marioObj)return true
end
local function av(o)ax(o)N("SOUND_GENERAL_BREAK_BOX",o)return false
end
G.egg_burst=av
G.FRAME[G.KIND_EGG]=function(o)
local bz=J(o)if bz>G.EGG_LIFE then return av(o)end
local p=aF(o)
local cE=G.flight_step(p,0,aw)aO(o,p)o.oAnimState=(bz+(O(o)or 0))%8
if cE~=nil then return av(o)end
am(o,G.EGG_REACH,G.EGG_PUSH,G.EGG_LIFT,G.EGG_WEDGES)if aH(o,G.EGG_REACH)or aG(o,G.EGG_REACH,"ATTACK_PUNCH")>0 then
return av(o)end
if bz>=(tonumber(o.oHealth)or G.EGG_LIFE)then return av(o)end
return true
end
G.AMMO_SPACE=34
G.trails,G.trailFx={},{}
function G.chain_step(cF,cG,ex,ez,aP)
local dx,dz=ex-cF,ez-cG
local d=math.sqrt(dx*dx+dz*dz)if d<=aP then return ex,ez end
return cF+dx/d*aP,cG+dz/d*aP
end
function G.trail_planet(m,bA,n,a9)
local c8=OF.gravplanet
local chain=G.trails[bA]if chain==nil or chain.planet==nil then chain={planet=true};G.trails[bA]=chain end
local fx=G.trailFx[bA]if fx==nil then fx={};G.trailFx[bA]=fx end
local yaw=m.faceAngle.y or 0
local c9,by,da=OF.util.lean_point(bA,m.pos.x-math.sin(yaw*math.pi/0x8000)*56,m.pos.y,m.pos.z-math.cos(yaw*math.pi/0x8000)*56)
local px,py,pz=c9,by,da
for k=1,G.AMMO_MOST do
if k<=n then
local e=chain[k]if e==nil then
e={px,py,pz}chain[k]=e
end
local dx,dy,dz=e[1]-px,e[2]-py,e[3]-pz
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d>G.AMMO_SPACE then
local q=G.AMMO_SPACE/d
e[1],e[2],e[3]=px+dx*q,py+dy*q,pz+dz*q
end
local gx,gy,gz,_,cH,cI,cJ=c8.ground_point(e[1],e[2],e[3])if gx==nil then gx,gy,gz,cH,cI,cJ=e[1],e[2],e[3],0,1,0 end
e[1],e[2],e[3]=gx,gy,gz
local o=ao(fx,k,G.FX_AMMO,"egg",gx,gy,gz)if o~=nil then
local cK=math.abs(math.sin((a9+k*5)*0.22))*12
local up=G.YOSHI_EGG_TALL*0.5*G.EGG_TRAIL+cK
put(o,gx+cH*up,gy+cI*up,gz+cJ*up,yaw,0,0)G.egg_look(o,G.EGG_TRAIL)o.oAnimState=math.floor((a9+k*3)/4)%8
end
px,py,pz=gx,gy,gz
else
chain[k]=nil
local aY=fx[k]if aY~=nil and OF.util.alive(aY)then G.remove(aY)end
fx[k]=nil
end
end
end
function G.trail_place(m,bh,n,aQ)if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"ground_point")then
return G.trail_planet(m,bh,n,aQ)end
local chain=G.trails[bh]if chain~=nil and chain.planet then chain=nil;G.trails[bh]=nil end
local yaw=m.faceAngle.y or 0
local db,dc=m.pos.x-math.sin(yaw*math.pi/0x8000)*56,m.pos.z-math.cos(yaw*math.pi/0x8000)*56
if chain==nil then chain={};G.trails[bh]=chain end
local bi=G.trailFx[bh]if bi==nil then bi={};G.trailFx[bh]=bi end
local bQ,bR=db,dc
for k=1,G.AMMO_MOST do
if k<=n then
local e=chain[k]if e==nil then
e={bQ-math.sin(yaw*math.pi/0x8000)*G.AMMO_SPACE,bR-math.cos(yaw*math.pi/0x8000)*G.AMMO_SPACE}chain[k]=e
end
e[1],e[2]=G.chain_step(bQ,bR,e[1],e[2],G.AMMO_SPACE)
local fy=aj(e[1],m.pos.y+100,e[2])or m.pos.y
if math.abs(fy-m.pos.y)>300 then fy=m.pos.y end
local o=ao(bi,k,G.FX_AMMO,"egg",e[1],fy,e[2])if o~=nil then
local cL=math.abs(math.sin((aQ+k*5)*0.22))*12
local half=G.YOSHI_EGG_TALL*0.5*G.EGG_TRAIL
put(o,e[1],fy+half+cL,e[2],ae(bQ-e[1],bR-e[2],yaw),0,0)G.egg_look(o,G.EGG_TRAIL)o.oAnimState=math.floor((aQ+k*3)/4)%8
end
bQ,bR=e[1],e[2]else
chain[k]=nil
local aZ=bi[k]if aZ~=nil and OF.util.alive(aZ)then G.remove(aZ)end
bi[k]=nil
end
end
end
function G.trail_drop(cM)
local b8=G.trailFx[cM]if b8~=nil then
for k,o in pairs(b8)do
if OF.util.alive(o)then G.remove(o)end
b8[k]=nil
end
end
G.trails[cM]=nil
end
G.cursorFx={}
function G.cursor_place(m,bS)
local x,y,z=G.aim_point(m,bS)
local o=ao(G.cursorFx,1,G.FX_CURSOR,"cursor",x,y,z)if o~=nil then
put(o,x,y,z,m.faceAngle.y or 0,0,0)scale(o,G.CURSOR_SIZE)
OF.util.optional("obj_set_billboard",nil,o)end
return o,{x=x,y=y,z=z}end
G.ribbonRest=0
G.myTie=nil
function G.shoot_ribbon(m,at)if G.count({[G.KIND_DART]=true})>=1 then return false end
local yaw=m.faceAngle.y or 0
local cN=m.playerIndex or 0
local x,y,z=OF.util.lean_point(cN,m.pos.x,m.pos.y+90,m.pos.z)if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
local dd,de,df=OF.util.lean_vec(cN,G.along(yaw,0,G.DART_SPEED))
local o=G.spawn(G.KIND_DART,"ribbon",x,y,z,function(o)o.oVelX,o.oVelY,o.oVelZ=dd,de,df
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
end)if o==nil then return false,"This level has no space left for it."end
G.ribbonRest=12
N("SOUND_ACTION_THROW",m.marioObj)return true
end
local function aR(o,p)
local me=mine()
local bB=bn()~=nil and type(bn().room_is_fighting)=="function"and bn().room_is_fighting()if bB then
for bT=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[bT]
local bU=gNetworkPlayers~=nil and gNetworkPlayers[bT]or nil
if m~=nil and bU~=nil and bU.connected and R(bT)and not P(bT)and bU.globalIndex~=me and ag(m,p.x,p.y,p.z,G.DART_REACH)then
return G.ref(G.REF_PLAYER,bU.globalIndex),m.pos.x,m.pos.y+80,m.pos.z
end
end
end
local found=nil
local pw=bn()if pw~=nil and type(pw.each_enemy)=="function"and type(pw.touches)=="function"then
pw.each_enemy(function(e)if found==nil and(tonumber(e.oSyncID)or 0)>0 and pw.touches(e,p.x,p.y,p.z,G.DART_REACH)then
found=e
end
end)end
if found~=nil then
return G.ref(G.REF_OBJECT,found.oSyncID),found.oPosX,found.oPosY+30,found.oPosZ
end
return nil
end
G.FRAME[G.KIND_DART]=function(o)if J(o)>G.DART_LIFE then return false end
local p=aF(o)
local aW=G.flight_step(p,0,aw)aO(o,p)o.oFaceAngleRoll=ad((o.oFaceAngleRoll or 0)+0x1800)if not aI(o)then return aW==nil end
local ba,x,y,z=aR(o,p)if ba==nil and aW~=nil then ba,x,y,z=G.ref(G.REF_POINT,0),aW.x,aW.y,aW.z end
if ba~=nil then
G.tie_to(ba,x,y,z)N("SOUND_GENERAL_ROPE",o)return false
end
return true
end
function G.tie_to(bC,x,y,z)
local old=G.myTie
if old~=nil and(not OF.util.alive(old)or old.activeFlags==0 or G.spent[old]~=nil)then old=nil end
local me=mine()
local ai,bV,bW,fz,aS
if old~=nil and(tonumber(old.oHealth)or 0)==1 then
ai,bV,bW,fz,aS=tonumber(old.oAction)or 0,old.oPosX,old.oPosY,old.oPosZ,false
if ai==bC and G.unref(bC)~=G.REF_POINT then return nil end
else
local m=gMarioStates[0]ai,bV,bW,fz,aS=G.ref(G.REF_PLAYER,me),m.pos.x,m.pos.y+80,m.pos.z,true
end
if old~=nil then G.spend(old)end
local dx,dy,dz=x-bV,y-bW,z-fz
local length=math.max(G.TIE_LEAST,math.min(G.TIE_MOST,math.sqrt(dx*dx+dy*dy+dz*dz)))
local o=G.spawn(G.KIND_TIE,"ribbon",x,y,z,function(t)t.oAction,t.oPrevAction=bC,ai
t.oHomeX,t.oHomeY,t.oHomeZ=bV,bW,fz
t.oForwardVel=length
t.oHealth=aS and 1 or 0
end)G.myTie=o
return o
end
function G.end_of(o,aN,dg,py,dh)
local what,which=G.unref(aN)if what==G.REF_PLAYER then
local bX=X(which)
local m=bX~=nil and gMarioStates[bX]or nil
if m==nil or not R(bX)then return nil end
return m.pos.x,m.pos.y+80,m.pos.z,bX,nil
elseif what==G.REF_OBJECT then
local bj=G.memo[o]or{}G.memo[o]=bj
local e=bj[aN]if e~=nil and(not OF.util.alive(e)or e.activeFlags==0 or e.oSyncID~=which)then e=nil end
if e==nil and(bj["at"..aN]==nil or J(o)-bj["at"..aN]>=G.TIE_LOOK)then
bj["at"..aN]=J(o)
local p=bn()if p~=nil and type(p.each_enemy)=="function"then
p.each_enemy(function(c)if e==nil and c.oSyncID==which then e=c end end)end
end
bj[aN]=e
if e==nil then return nil end
return e.oPosX,e.oPosY+30,e.oPosZ,nil,e
end
return dg,py,dh,nil,nil
end
G.ties,G.nextTies={},{}G.FRAME[G.KIND_TIE]=function(o)
local b0=J(o)if b0>G.TIE_LIFE then return false end
local b9,cO,cP,_,di=G.end_of(o,o.oAction,o.oPosX,o.oPosY,o.oPosZ)
local ca,by,cQ,_,be=G.end_of(o,o.oPrevAction,o.oHomeX,o.oHomeY,o.oHomeZ)if b9==nil or ca==nil then return false end
local bY=(tonumber(o.oHealth)or 0)==1
local length=G.tie_length(bY,o.oForwardVel or G.TIE_LEAST,b0)
local p=bn()for _,pair in ipairs({{di,ca,by,cQ},{be,b9,cO,cP}})do
local e=pair[1]if e~=nil and p~=nil and type(p.may_hit_enemy)=="function"and p.may_hit_enemy(e)then
local dx,dy,dz=e.oPosX-pair[2],e.oPosY+30-pair[3],e.oPosZ-pair[4]
local bD=math.sqrt(dx*dx+dy*dy+dz*dz)if bD>length and bD>0 then
local k=length/bD
e.oPosX,e.oPosY,e.oPosZ=pair[2]+dx*k,pair[3]+dy*k-30,pair[4]+dz*k
end
end
end
G.nextTies[#G.nextTies+1]={o=o,ax=b9,ay=cO,az=cP,bx=ca,by=by,bz=cQ,length=length}return true
end
function G.tie_me(m)
local cT=OF.together
if cT==nil or type(cT.rope_clamp)~="function"then return false end
local me=G.ref(G.REF_PLAYER,mine())
local aJ=false
for _,t in ipairs(G.ties)do
local o=t.o
if o.activeFlags~=0 and G.spent[o]==nil then
local aX=(tonumber(o.oHealth)or 0)==1 and tonumber(o.oPrevAction)==me
if tonumber(o.oAction)==me then
aJ=cT.rope_clamp(m,t.bx,t.by-80,t.bz,t.length)or aJ
elseif tonumber(o.oPrevAction)==me and not aX then
aJ=cT.rope_clamp(m,t.ax,t.ay-80,t.az,t.length)or aJ
end
end
end
return aJ
end
G.bowFx={}
function G.tie_bows()for i,t in ipairs(G.ties)do
for k,at in ipairs({{t.ax,t.ay,t.az},{t.bx,t.by,t.bz}})do
local o=ao(G.bowFx,i*2+k,G.FX_BOW,"ribbon",at[1],at[2],at[3])if o~=nil then put(o,at[1],at[2],at[3],ad(ae(t.bx-t.ax,t.bz-t.az,0)+0x4000),0,0)end
end
end
end
function G.draw_ties()if#G.ties==0 then return end
local cR=OF.together
if cR==nil or type(cR.draw_rope_line)~="function"then return end
if OF.util.menu_has_screen~=nil and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local axis=type(cR.rope_axis)=="function"and cR.rope_axis()or nil
for _,t in ipairs(G.ties)do
local dx,dy,dz=t.bx-t.ax,t.by-t.ay,t.bz-t.az
local cS=math.sqrt(dx*dx+dy*dy+dz*dz)cR.draw_rope_line(axis,t.ax,t.ay,t.az,t.bx,t.by,t.bz,math.max(0,t.length-cS),G.TIE_COLOUR)end
djui_hud_set_rotation(0,0,0)end
G.KINDS={{key="toy_eggaim",clip="of_kit_nade_far",hold=true,cold=10},{key="toy_palm",clip="of_sm_embershot",air="of_pu_throw_air"},}G.HELD={{key="toy_spikeegg",geo="of_toy_spikeegg_geo",scale=1/4,drop=-4},{key="toy_egg",model="E_MODEL_YOSHI_EGG",scale=0.5,drop=16,billboard=true},{key="toy_ribbon",geo="of_toy_ribbon_geo",scale=1/4,drop=-2},}
function G.register_throws(bk)if bk==nil or bk.KINDS==nil or bk.IN_HAND==nil then return 0 end
local n=0
local function into(list,rows,bb,top)for _,row in ipairs(rows)do
if bb[row.key]==nil then
for id=top,1,-1 do
if list[id]==nil then
list[id]=row
bb[row.key]=id
n=n+1
break
end
end
end
end
end
bk.BY_KEY=bk.BY_KEY or{}bk.IN_HAND_KEY=bk.IN_HAND_KEY or{}into(bk.KINDS,G.KINDS,bk.BY_KEY,bk.KIND_MOST or 15)into(bk.IN_HAND,G.HELD,bk.IN_HAND_KEY,bk.PROP_MOST or 15)return n
end
G.registered=G.register_throws(OF.throws)
local function aD(m,key,cb,fn,holding)
local dj=OF.throws
if dj==nil or type(dj.start)~="function"then return fn(nil)end
return dj.start(m,key,cb,fn,holding)end
local function az(m)return kit.throw_footing==nil or kit.throw_footing(m)end
kit.EXTRA=kit.EXTRA or{}kit.EXTRA.spikeegg=function(m,cc)if not cc or G.spikeRest>0 or not az(m)then return false end
if G.count({[G.KIND_SPIKEEGG]=true,[G.KIND_SPINY]=true})>=G.SPIKE_MOST then
return false,"Two are out already."end
G.spikeRest=G.SPIKE_REST
return aD(m,"hammer","toy_spikeegg",function(at)return G.throw_spike(m,at)end)end
kit.EXTRA.eggtoss=function(m,cd)
local a=G.aim
if a~=nil and G.clock-a.last>1 then G.aim,a=nil,nil end
if a==nil then
if not cd or not az(m)then return false end
if G.ammo<=0 then return false,"Out of eggs - one grows back every two seconds."end
G.aim={at=G.clock,last=G.clock}aD(m,"toy_eggaim","toy_egg",nil,function()
local now=G.aim
return now~=nil and G.clock-now.last<=1
end)return true
end
a.last=G.clock
local bd=G.sweep_pitch(G.clock-a.at)if kit.b_held~=nil and kit.b_held(m)then
local _,point=G.cursor_place(m,bd)a.point=point
return false
end
G.aim=nil
local target=a.point
if target==nil then
local dl,dm,dn=G.aim_point(m,bd)target={x=dl,y=dm,z=dn}end
return aD(m,"nade_far","toy_egg",function(at)return G.toss_egg(m,target,at)end)end
kit.EXTRA.ribbon=function(m,ce)if not ce or G.ribbonRest>0 or not az(m)then return false end
if G.count({[G.KIND_DART]=true})>=1 then return false end
G.ribbonRest=12
return aD(m,"toy_palm","toy_ribbon",function(at)return G.shoot_ribbon(m,at)end)end
kit.ROW_OF=kit.ROW_OF or{}for tool,row in pairs(G.ROWS)do kit.ROW_OF[tool]=row end
G.TAKEN_IN={spikeegg={[G.KIND_SPIKEEGG]=true,[G.KIND_SPINY]=true},eggtoss={[G.KIND_EGG]=true},ribbon={[G.KIND_DART]=true,[G.KIND_TIE]=true},}
function G.take_in()
local me=mine()
local a_=0
for tool,bZ in pairs(G.TAKEN_IN)do
if not kit.carries(me,tool)then
for o in pairs(G.live)do
if o.activeFlags~=0 and bZ[U(o)]and O(o)==me and G.spent[o]==nil then
G.spend(o)a_=a_+1
end
end
end
end
return a_
end
G.clock=0
G.wearers={}
function G.look_wearers()
local p=bn()G.wearers={}if p==nil then return end
local me=gMarioStates[0]
local near={}for bl=0,(MAX_PLAYERS or 16)-1 do
local has
if bl==0 then
has=type(p.carries)=="function"and p.carries(G.ROWS.eggtoss)==true
else
local cf=gNetworkPlayers~=nil and gNetworkPlayers[bl]or nil
has=cf~=nil and cf.connected and type(p.carrying)=="function"and p.carrying(cf.globalIndex,G.ROWS.eggtoss)==true
end
if has and R(bl)and not P(bl)and me~=nil then
local m=gMarioStates[bl]
local dx,dz=m.pos.x-me.pos.x,m.pos.z-me.pos.z
near[#near+1]={li=bl,d=dx*dx+dz*dz}end
end
if#near>G.AMMO_DRAWN then table.sort(near,function(a,b)return a.d<b.d end)end
for i=1,math.min(#near,G.AMMO_DRAWN)do G.wearers[near[i].li]=true end
end
function G.my_frame(m)G.clock=G.clock+1
if G.spikeRest>0 then G.spikeRest=G.spikeRest-1 end
if G.ribbonRest>0 then G.ribbonRest=G.ribbonRest-1 end
G.ammo,G.ammoSince=G.ammo_after(G.ammo,G.ammoSince,1)for cg,n in pairs(G.ammoOf)do
G.ammoOf[cg],G.ammoSinceOf[cg]=G.ammo_after(n,G.ammoSinceOf[cg]or 0,1)end
if G.clock%15==0 then
G.look_wearers()if next(G.live)~=nil then G.take_in()end
end
if G.aim==nil then
local c=G.cursorFx[1]if c~=nil and OF.util.alive(c)then G.remove(c)end
G.cursorFx[1]=nil
end
if#G.nextTies>0 or#G.ties>0 then G.ties,G.nextTies=G.nextTies,{}end
if not P(0)then
if#G.ties>0 then G.tie_me(m)end
end
if#G.ties>0 then G.tie_bows()end
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil then return end
local li=m.playerIndex or 0
if li==0 then G.my_frame(m)end
if G.wearers[li]then
local n=li==0 and G.ammo or(G.ammoOf[li]or G.AMMO_MOST)G.trail_place(m,li,n,G.clock)elseif G.trails[li]~=nil then
G.trail_drop(li)end
end)hook_event(HOOK_ON_LEVEL_INIT,function()G.ties,G.nextTies={},{}G.trails,G.trailFx,G.cursorFx,G.bowFx={},{},{},{}G.aim,G.myTie=nil,nil
G.ammoOf,G.ammoSinceOf={},{}end)
function kit.toys_ready()return G.obj_loop~=nil and G.FRAME[G.KIND_TIE]~=nil end
