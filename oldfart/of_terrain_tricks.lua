OF=OF or{}
OF.terrain=OF.terrain or{}
local G=OF.terrain
G._=G._ or{}
local aE=G._
aE.tricks=aE.tricks or{}
local S=aE.tricks
local ag,J,ah,U,X=math.floor,math.abs,math.sqrt,math.min,math.max
local function N(key)
local a6=aE.fx
local mods=a6~=nil and a6.mod_level~=nil and a6.mod_level(key)or 0
return X(mods,G.mode_level(key))end
S.level_of=N
S.GRAVITY=4
S.TRAMPOLINE={{name="bouncy",keep=0.80,least=40,most=76,boost=8,pound=84},{name="trampoline",keep=1.00,least=58,most=118,boost=16,pound=130},{name="moon bounce",keep=1.18,least=80,most=165,boost=26,pound=190},}S.RUBBER={{name="soft rubber",keep=1.05,least=30,most=46,lift=26},{name="rubber",keep=1.75,least=48,most=78,lift=44},{name="superball",keep=2.6,least=80,most=120,lift=66},}
local T={}
local aU={}for _,name in ipairs({"ACT_JUMP_LAND","ACT_DOUBLE_JUMP_LAND","ACT_TRIPLE_JUMP_LAND","ACT_FREEFALL_LAND","ACT_LONG_JUMP_LAND","ACT_BACKFLIP_LAND","ACT_SIDE_FLIP_LAND","ACT_HOLD_JUMP_LAND","ACT_HOLD_FREEFALL_LAND","ACT_QUICKSAND_JUMP_LAND","ACT_AIR_THROW_LAND","ACT_TWIRL_LAND","ACT_GROUND_POUND_LAND","ACT_HARD_BACKWARD_GROUND_KB","ACT_HARD_FORWARD_GROUND_KB","ACT_JUMP_LAND_STOP","ACT_DOUBLE_JUMP_LAND_STOP","ACT_FREEFALL_LAND_STOP","ACT_TRIPLE_JUMP_LAND_STOP","ACT_SIDE_FLIP_LAND_STOP","ACT_BACKFLIP_LAND_STOP","ACT_LONG_JUMP_LAND_STOP"})do
local v=rawget(_G,name)if type(v)=="number"then T[v]=name end
end
for _,name in ipairs({"ACT_GROUND_POUND_LAND","ACT_HARD_BACKWARD_GROUND_KB","ACT_HARD_FORWARD_GROUND_KB"})do
local v=rawget(_G,name)if type(v)=="number"then aU[v]=true end
end
S.LANDINGS=T
local ak={}for _,name in ipairs({"ACT_AIR_HIT_WALL","ACT_GROUND_BONK","ACT_SOFT_BONK"})do
local v=rawget(_G,name)if type(v)=="number"then ak[v]=name end
end
S.BONKS=ak
local av={}
local O={}S.speedWas=O
local function ai(m)
local f=m.floor
if f==nil then return false end
local t=f.type or 0
for _,name in ipairs({"SURFACE_BURNING","SURFACE_DEATH_PLANE","SURFACE_INSTANT_QUICKSAND","SURFACE_DEEP_QUICKSAND","SURFACE_SHALLOW_QUICKSAND","SURFACE_QUICKSAND","SURFACE_DEEP_MOVING_QUICKSAND","SURFACE_SHALLOW_MOVING_QUICKSAND","SURFACE_MOVING_QUICKSAND","SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_VERTICAL_WIND","SURFACE_WARP"})do
local v=rawget(_G,name)if v~=nil and t==v then return false end
end
return true
end
local function ao(m,a3)if a3~=nil and type(play_sound)=="function"and m.marioObj~=nil then
pcall(play_sound,a3,m.marioObj.header.gfx.cameraToObject)end
end
S.fallPeak=S.fallPeak or{}
function S.no_fall_damage(m)if N("trampoline")<=0 or m.vel.y>=0 then return false end
if(m.input or 0)&(INPUT_Z_DOWN or 0x4000)~=0 then return false end
return ai(m)end
function S.trampoline(m,aV,level)
local a4=S.TRAMPOLINE[U(level,#S.TRAMPOLINE)]if a4==nil or not T[aV]then return false end
if(m.input or 0)&(INPUT_Z_DOWN or 0x4000)~=0 then return false end
if not ai(m)then return false end
local i=m.playerIndex or 0
local here=m.pos.y
local aW=OF.gravplayer
if aW~=nil and type(aW.local_pos)=="function"then
local _,ly=aW.local_pos(m)here=ly
end
local aX=S.fallPeak[i]~=nil and X(0,S.fallPeak[i]-here)or nil
S.fallPeak[i]=nil
local a7=aX~=nil and ah(2*S.GRAVITY*aX)or-(av[i]or 0)
local up=aE.clamp(a7*a4.keep,a4.least,a4.most)if(m.input or 0)&(INPUT_A_DOWN or 0x0080)~=0 then up=U(a4.most,up+(a4.boost or 0))end
local big=aU[aV]==true and aV==ACT_GROUND_POUND_LAND
if big then up=X(up,a4.pound or a4.most)end
local ap=big and(ACT_TRIPLE_JUMP or ACT_DOUBLE_JUMP)or(ACT_DOUBLE_JUMP or ACT_JUMP)if m.heldObj~=nil then ap=ACT_HOLD_JUMP or ap end
if type(set_mario_action)=="function"then set_mario_action(m,ap,0)end
m.vel.y=up
if type(m.flags)=="number"then m.flags=m.flags&~(MARIO_UNKNOWN_08 or 0x00000100)end
ao(m,big and SOUND_GENERAL_BOING2 or SOUND_GENERAL_BOING1)return true
end
local function ad(m,w)
local bl=OF.gravplayer
if bl~=nil and type(bl.normal_local)=="function"then return bl.normal_local(m,w)end
return w.normal.x,w.normal.y,w.normal.z
end
S.wall_normal=ad
function S.rubber(m,bd,level,running)
local bf=S.RUBBER[U(level,#S.RUBBER)]if bf==nil or(not ak[bd]and not running)then return false end
local w=m.wall
if w==nil or w.normal==nil then return false end
local nx,_,nz=ad(m,w)
local l=ah(nx*nx+nz*nz)if l<0.3 then return false end
nx,nz=nx/l,nz/l
local yaw=O[m.playerIndex]~=nil and O[m.playerIndex].yaw or m.faceAngle.y
local speed=O[m.playerIndex]~=nil and O[m.playerIndex].v or J(m.forwardVel)
local dx,dz=(sins~=nil and sins(yaw)or math.sin(yaw*math.pi/32768)),(coss~=nil and coss(yaw)or math.cos(yaw*math.pi/32768))
local aY=dx*nx+dz*nz
if aY>-0.1 then return false end
local rx,rz=dx-2*aY*nx,dz-2*aY*nz
local aZ=atan2s~=nil and atan2s(rz,rx)or ag(math.atan(rx,rz)*32768/math.pi)if type(set_mario_action)=="function"then set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)end
m.faceAngle.y=aZ
m.forwardVel=aE.clamp(J(speed)*bf.keep,bf.least,bf.most)m.vel.y=bf.lift
ao(m,SOUND_GENERAL_BOING1)return true
end
local function aD(key,field,fallback,read)if read~=nil and read~=false then return read end
return fallback
end
S.LAUNCH_UP={42,64,92}
function S.wall_launch(m,a5,level,running)if level<=0 or(not ak[a5]and not running)then return false end
local w=m.wall
if w==nil or w.normal==nil then return false end
local aR,ny,aS=ad(m,w)if J(ny or 0)>0.5 then return false end
local l=ah(aR*aR+aS*aS)if l<0.3 then return false end
aR,aS=aR/l,aS/l
if(a5&(ACT_FLAG_AIR or 0x00000800))~=0 and m.vel.y>20 then return false end
local up=aD("wallboost","up",S.LAUNCH_UP[U(level,#S.LAUNCH_UP)],OF.util.asks(OF.modifiers,"setting")and OF.modifiers.setting("wallboost","up",nil))
local big=level>=#S.LAUNCH_UP
local aq=big and(ACT_TRIPLE_JUMP or ACT_DOUBLE_JUMP)or(ACT_DOUBLE_JUMP or ACT_JUMP)if m.heldObj~=nil then aq=ACT_HOLD_JUMP or aq end
if type(set_mario_action)=="function"then set_mario_action(m,aq,0)end
m.faceAngle.y=atan2s~=nil and atan2s(-aS,-aR)or ag(math.atan(-aR,-aS)*32768/math.pi)m.forwardVel=4
m.vel.y=up
ao(m,big and SOUND_GENERAL_BOING2 or SOUND_GENERAL_BOING1)return true
end
S.TRICK_KEYS={blkbounce="bounce",blkrubber="rubber",blkjelly="jelly",blkglassbreak="glass",blkcrumble="crumble",blklightswitch="switch"}S.CRUMBLE_SHAKE,S.CRUMBLE_OUT,S.GLASS_OUT=30,180,240
S.trickModels=nil
S.trickOf=setmetatable({},{__mode="k"})S.trickState={}S.lightsOff=false
local function aa()if S.trickModels~=nil then return S.trickModels end
local sp=OF.spawner
if sp==nil or type(sp.build_find)~="function"then return{}end
local t,any={},false
for key,kind in pairs(S.TRICK_KEYS)do
local e=sp.build_find(key)if e~=nil and type(e.model)=="number"then t[e.model]=kind;any=true end
end
if any then S.trickModels=t end
return t
end
function S.trick_of(o)if o==nil or type(obj_get_model_id_extended)~="function"then return nil end
local id=obj_get_model_id_extended(o)if id==nil or id==(E_MODEL_NONE or 0)then return nil end
local k=S.trickOf[o]if k~=nil and k.id==id then return k.kind or nil end
local kind=aa()[id]or false
S.trickOf[o]={id=id,kind=kind}return kind or nil
end
local function ab(o,kind)
local a1=S.trickState[o]if a1==nil then
local g=o.header.gfx
a1={kind=kind,t=0,flags=g.node.flags,base={g.scale.x,g.scale.y,g.scale.z}}S.trickState[o]=a1
if kind=="glass"and aE.fx~=nil and type(aE.fx.glass_ahead)=="function"then aE.fx.glass_ahead()end
end
return a1
end
local function aj(o,out)if OF.util.asks(OF.spawner,"block_out")then OF.spawner.block_out(o,out)end
local g=o.header.gfx
if out then
g.node.flags=g.node.flags|(GRAPH_RENDER_INVISIBLE or 0x10)else
g.node.flags=g.node.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)g.pos.x,g.pos.y,g.pos.z=o.oPosX,o.oPosY,o.oPosZ
end
end
function S.trick_break(o,kind)
local a8=ab(o,kind)if a8.phase=="out"then return false end
a8.phase,a8.t="out",0
aj(o,true)
local a9=aE.fx
if a9~=nil and a9.shatter_glass~=nil then
pcall(a9.shatter_glass,o.oPosX,o.oPosY+100,o.oPosZ,200,200,kind=="glass"and(E_MODEL_WHITE_PARTICLE_SMALL or nil)or nil)end
if type(play_sound)=="function"and o.header~=nil then
pcall(play_sound,kind=="glass"and(SOUND_GENERAL_BREAK_BOX or 0)or(SOUND_GENERAL_WALL_EXPLOSION or 0),o.header.gfx.cameraToObject)end
return true
end
function S.lights(off)
local mods=OF.modifiers
if mods==nil or mods.set_dark==nil then return false end
if off==S.lightsOff then return true end
if off then
if mods.lighting_held_by~=nil and mods.lighting_held_by()~=nil then return false end
if not mods.set_dark(40)then return false end
S.lightsOff=true
else
S.lightsOff=false
if mods.level==nil or mods.level("dark")<=0 then
if mods.clear_dark~=nil then mods.clear_dark()end
end
end
return true
end
local aB={}for _,name in ipairs({"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_DIVE"})do
local v=rawget(_G,name)if v~=nil then aB[v]=true end
end
local function aF(m)
local f=m.floor
if f==nil or f.object==nil then return nil end
if(m.action&(ACT_FLAG_AIR or 0x00000800))~=0 then return nil end
if m.pos.y-(m.floorHeight or m.pos.y)>8 then return nil end
return f.object
end
local function a_(m)if m.wall~=nil and m.wall.object~=nil then return m.wall.object end
return nil
end
function S.trick_tick()if next(aa())==nil then return end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and np~=nil and np.connected and(i==0 or(me~=nil and np.currAreaSyncValid
and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex))then
local o=aF(m)
local kind=o~=nil and S.trick_of(o)or nil
if kind=="crumble"then
local ba=ab(o,kind)if ba.phase==nil then ba.phase,ba.t="shake",0 end
elseif kind=="glass"and m.action==(ACT_GROUND_POUND_LAND or-1)then
S.trick_break(o,"glass")elseif kind=="switch"and m.action==(ACT_GROUND_POUND_LAND or-1)then
local bg=ab(o,kind)if(bg.cool or 0)<=0 then S.lights(not S.lightsOff);bg.cool=30 end
elseif kind=="jelly"and(S.trickLanded[i]or false)==false and m.prevAction~=nil
and(m.prevAction&(ACT_FLAG_AIR or 0x00000800))~=0 then
local bh=ab(o,kind)bh.phase,bh.t="wobble",0
end
S.trickLanded[i]=o~=nil
if aB[m.action]then
local w=a_(m)
local wk=w~=nil and S.trick_of(w)or nil
if wk=="glass"then S.trick_break(w,"glass")elseif wk=="switch"then
local bi=ab(w,wk)if(bi.cool or 0)<=0 then S.lights(not S.lightsOff);bi.cool=30 end
end
end
end
end
for o,R in pairs(S.trickState)do
if o.activeFlags==0 then
S.trickState[o]=nil
else
R.t=R.t+1
if R.cool~=nil then R.cool=R.cool-1 end
local g=o.header.gfx
if R.phase=="shake"then
local j=(R.t%4<2)and 1 or-1
g.pos.x=o.oPosX+j*(2+R.t/10)g.pos.z=o.oPosZ-j*(1+R.t/15)if R.t>=S.CRUMBLE_SHAKE then S.trick_break(o,"crumble")end
elseif R.phase=="out"then
if R.t>=(R.kind=="glass"and S.GLASS_OUT or S.CRUMBLE_OUT)then
aj(o,false)R.phase,R.t=nil,0
end
elseif R.phase=="wobble"then
local f=math.sin(R.t*0.9)*0.14*(1-R.t/24)g.scale.y=R.base[2]*(1-f)g.scale.x=R.base[1]*(1+f*0.5)g.scale.z=R.base[3]*(1+f*0.5)if R.t>=24 then
g.scale.x,g.scale.y,g.scale.z=R.base[1],R.base[2],R.base[3]R.phase=nil
end
end
if R.phase==nil and(R.cool or 0)<=0 then S.trickState[o]=nil end
end
end
end
S.trickLanded={}
function S.trick_mario(m,aC,changed)if next(aa())==nil then return false end
if changed and T[aC]and m.floor~=nil and m.floor.object~=nil then
local kind=S.trick_of(m.floor.object)if kind=="bounce"then return S.trampoline(m,aC,2)end
if kind=="jelly"then return S.trampoline(m,aC,1)end
end
if m.wall~=nil and m.wall.object~=nil and S.trick_of(m.wall.object)=="rubber"then
local running=not changed and aC==ACT_WALKING and m.forwardVel>24
if(changed and ak[aC])or running then return S.rubber(m,aC,2,running)end
end
return false
end
function S.trick_reset()for o,a0 in pairs(S.trickState)do
if o.activeFlags~=0 then
pcall(function()if a0.phase=="out"or a0.phase=="shake"then aj(o,false)end
local g=o.header.gfx
g.scale.x,g.scale.y,g.scale.z=a0.base[1],a0.base[2],a0.base[3]end)end
end
S.trickState={}S.trickLanded={}if S.lightsOff then S.lights(false)end
end
local P=nil
function S.mario_update(m)if m==nil or m.playerIndex~=0 then return end
local ae=m.action
local changed=ae~=P
P=ae
if(ae&(ACT_FLAG_AIR or 0x00000800))~=0 then
av[0]=m.vel.y
local here=m.pos.y
local bn=OF.gravplayer
if bn~=nil and type(bn.local_pos)=="function"then
local _,bo=bn.local_pos(m)here=bo
end
if S.fallPeak[0]==nil or here>S.fallPeak[0]then S.fallPeak[0]=here end
if S.no_fall_damage(m)then m.peakHeight=here end
elseif not T[ae]then
S.fallPeak[0]=nil
end
if S.trick_mario(m,ae,changed)then P=m.action;return end
if not changed then
local aG=N("wallboost")if aG>0 and ae==ACT_WALKING and m.wall~=nil and m.forwardVel>24 then
if S.wall_launch(m,ae,aG,true)then P=m.action;return end
end
local aH=N("rubberwalls")if aH>0 and ae==ACT_WALKING and m.wall~=nil and m.forwardVel>24 then
if S.rubber(m,ae,aH,true)then P=m.action;return end
end
if(ae&(ACT_FLAG_AIR or 0x00000800))~=0 or J(m.forwardVel)>8 then
local sw=O[0]if sw==nil then sw={};O[0]=sw end
sw.v,sw.yaw=m.forwardVel,m.faceAngle.y
end
return
end
local aM=N("trampoline")if aM>0 and S.trampoline(m,ae,aM)then P=m.action;return end
local aI=N("wallboost")if aI>0 and S.wall_launch(m,ae,aI)then P=m.action;return end
local aJ=N("rubberwalls")if aJ>0 and S.rubber(m,ae,aJ)then P=m.action;return end
end
S.HEAVY={LAND_FALL=90,LAND_R={46,82},LAND_FULL=1400,POUND_R={84,108},PUNCH_R=44,KICK_R=52,BONK_R=54,BONK_SPEED=24,REACH=110,PER_SECOND=2,SAME_SPOT=36,SAME_FRAMES=15,RUN=24,RUN_SHED=1.4,POUND_FALL=-72,BREAK_R=140,POUND_BREAK_R=240,SHAKE_FALL=700,}S.heavy=S.heavy or{air=false,fist=false,sent={},last=nil,vel=0,yaw=0}
local function am(m,name)
local id=rawget(_G,name)
local o=m.marioObj
if type(id)~="number"or play_sound==nil or o==nil or o.header==nil then return end
pcall(play_sound,id,o.header.gfx.cameraToObject)end
function G.heavy_dent(x,y,z,r,axis)
local H,a2=S.HEAVY,S.heavy
local now=aE.frame or 0
local keep={}for _,f in ipairs(a2.sent)do if now-f<30 then keep[#keep+1]=f end end
a2.sent=keep
if#keep>=H.PER_SECOND then return false,"thinned"end
local ax=a2.last
if ax~=nil and now-ax.at<H.SAME_FRAMES and(ax.x-x)^2+(ax.y-y)^2+(ax.z-z)^2<H.SAME_SPOT*H.SAME_SPOT then
return false,"thinned"end
local ay=0
local fx=aE.fx
if aE.dl~=nil and aE.dl.material_at~=nil and fx~=nil and fx.MATERIAL_ID~=nil then
local ok,name=pcall(aE.dl.material_at,x,y,z,30)if ok then ay=fx.MATERIAL_ID[name]or 0 end
end
local kind=(fx~=nil and fx.HEAVY_KIND or 3)+8*(ay%16)+128*((axis or 2)%4)
local ok=G.on_blast(x,y,z,r,1,{kind=kind})if ok~=true then return false,aE.lastRefusal end
keep[#keep+1]=now
a2.last={x=x,y=y,z=z,at=now}return true
end
function S.heavy_break(m,aN)
local bj=OF.powerups
if bj==nil or type(bj.strike)~="function"or INTERACT_BREAKABLE==nil then return 0 end
if type(bj.flowers_stand_down)=="function"and bj.flowers_stand_down()then return 0 end
local n=0
for _,list in ipairs({OBJ_LIST_SURFACE,OBJ_LIST_DESTRUCTIVE})do
local o=type(list)=="number"and OF.util.optional("obj_get_first",nil,list)or nil
local aL=0
while o~=nil and aL<96 do
aL=aL+1
if o.activeFlags~=0 and((o.oInteractType or 0)&INTERACT_BREAKABLE)~=0 then
local dx,dy,dz=(o.oPosX or 0)-m.pos.x,(o.oPosY or 0)-m.pos.y,(o.oPosZ or 0)-m.pos.z
if dx*dx+dz*dz<aN*aN and dy>-80 and dy<120 then
if bj.strike(o,ATTACK_GROUND_POUND_OR_TWIRL)then n=n+1 end
end
end
o=OF.util.optional("obj_get_next",nil,o)end
end
return n
end
function S.heavy_wall(m,yaw,aO)if collision_find_surface_on_ray==nil then return nil end
local dx,dz=sins(yaw)*aO,coss(yaw)*aO
local az=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+60,m.pos.z,dx,0,dz)if az==nil or az.surface==nil or az.hitPos==nil or az.surface.normal==nil then return nil end
local n=az.surface.normal
if J(n.y or 0)>0.5 or az.surface.object~=nil then return nil end
return az.hitPos,(J(n.x)>=J(n.z))and 1 or 3
end
local function aK(pair,t)t=X(0,U(1,t))return ag(pair[1]+(pair[2]-pair[1])*t+0.5)end
function G.heavy_frame(m)if m==nil or m.playerIndex~=0 then return false end
local H,st=S.HEAVY,S.heavy
if MARIO_METAL_CAP~=nil then m.flags=(m.flags or 0)|MARIO_METAL_CAP end
local aw=m.action or 0
local bk=(aw&(ACT_FLAG_AIR or 0x00000800))~=0
local did=false
if aw==ACT_WALKING and m.forwardVel>H.RUN then
m.forwardVel=X(H.RUN,m.forwardVel-H.RUN_SHED)end
if aw==ACT_GROUND_POUND and(m.actionState or 0)==1 and m.vel.y>H.POUND_FALL then
m.vel.y=H.POUND_FALL
end
if bk then
st.air=true
elseif st.air then
st.air=false
if T[aw]and m.floor~=nil and m.floor.object==nil then
local aA=(m.peakHeight or m.pos.y)-m.pos.y
local al=aw==ACT_GROUND_POUND_LAND
if al or aA>=H.LAND_FALL then
local t=(aA-H.LAND_FALL)/(H.LAND_FULL-H.LAND_FALL)
local r=al and aK(H.POUND_R,aA/H.LAND_FULL)or aK(H.LAND_R,t)G.heavy_dent(m.pos.x,m.floorHeight or m.pos.y,m.pos.z,r,2)am(m,al and"SOUND_OBJ_POUNDING_LOUD"or"SOUND_OBJ_POUNDING1")m.particleFlags=(m.particleFlags or 0)|(PARTICLE_MIST_CIRCLE or 0)
local aP=al and SHAKE_POS_MEDIUM or(aA>=H.SHAKE_FALL and SHAKE_POS_SMALL or nil)if aP~=nil then
OF.util.optional("set_camera_shake_from_point",nil,aP,m.pos.x,m.pos.y,m.pos.z)end
if al or aA>=H.SHAKE_FALL then S.heavy_break(m,al and H.POUND_BREAK_R or H.BREAK_R)end
did=true
end
end
end
local aQ=((m.flags or 0)&((MARIO_PUNCHING or 0x100000)|(MARIO_KICKING or 0x200000)))~=0
if aQ and not st.fist then
local at,axis=S.heavy_wall(m,m.faceAngle.y,H.REACH)if at~=nil then
local bb=((m.flags or 0)&(MARIO_KICKING or 0x200000))~=0
G.heavy_dent(at.x,at.y,at.z,bb and H.KICK_R or H.PUNCH_R,axis)am(m,"SOUND_GENERAL_POUND_ROCK")did=true
end
end
st.fist=aQ
if ak[aw]and aw~=st.act and st.vel>=H.BONK_SPEED then
local at,axis=S.heavy_wall(m,st.yaw,H.REACH+30)if at~=nil then
G.heavy_dent(at.x,at.y,at.z,H.BONK_R,axis)did=true
end
end
st.act,st.vel,st.yaw=aw,J(m.forwardVel or 0),m.faceAngle.y
return did
end
function G.heavy_off(aT)
local m=gMarioStates~=nil and gMarioStates[0]or nil
S.heavy={air=false,fist=false,sent=S.heavy~=nil and S.heavy.sent or{},last=nil,vel=0,yaw=0}if m~=nil and MARIO_METAL_CAP~=nil and not aT then
m.flags=(m.flags or 0)&~MARIO_METAL_CAP
end
return true
end
aE.add_ticker("tricks",function()S.trick_tick()end)aE.add_restorer("tricks",function()S.trick_reset()return 0
end)if hook_event~=nil then
if HOOK_MARIO_UPDATE~=nil then hook_event(HOOK_MARIO_UPDATE,S.mario_update,OF.LOCAL_MARIO)end
end
function G.tricks_ready()return true
end
