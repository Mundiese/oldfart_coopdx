OF=OF or{}
OF.kit=OF.kit or{}
local kit=OF.kit
local more=kit.more or{}
kit.more=more
more.OWL_SWOOP=14
more.OWL_HOP=38
more.OWL_ASCENT=36
more.OWL_ASCENT_SPEED=30
more.OWL_ASCENT_PITCH=0x3000
more.OWL_CARRY=180
more.OWL_SPEED=20
more.OWL_SINK_PITCH=0x71C
more.OWL_TIRED=60
more.OWL_TURN=5
more.OWL_HANG=92.5
more.OWL_FLOOR=125
more.OWL_CEIL=60
more.OWL_WALL_R=50
more.OWL_FROM_BACK=520
more.OWL_FROM_UP=420
more.OWL_PASSENGER_SINK=1.5
more.OWL_FEET=150
more.OWL_GRAB_R=110
more.OWL_GRAB_UP=120
more.OWL_LET_GO=10
more.OWL_ANIMS="hoot_seg5_anims_05005768"
more.BULLET_SPEED=62
more.BULLET_MOST=150
more.BULLET_YAW=0x500
more.BULLET_PITCH=0x280
more.BULLET_PITCH_MAX=0x2800
more.BULLET_LIFT=60
more.BULLET_BODY=130
more.BULLET_RADIUS=420
more.BULLET_PUSH=45
more.BULLET_UP=38
more.BULLET_WEDGES=2
more.BULLET_BACK=26
more.BULLET_BACK_UP=34
more.BULLET_MIN=4
more.BULLET_SCALE=0.6
more.BULLET_MODEL="E_MODEL_BULLET_BILL"
more.BULLET_MIDDLE=70
more.BREATH_CLIP="of_kit_flame_breath"
more.BREATH_FRAMES=58
more.BREATH_FROM=12
more.BREATH_TO=44
more.BREATH_EVERY=1
more.BREATH_MOST=20
more.BREATH_SPEED=46
more.BREATH_LIFE=16
more.BREATH_SIZE0=0.7
more.BREATH_REACH=560
more.BREATH_WIDE=70
more.BREATH_OPEN=0.28
more.BREATH_MOUTH={[0]=76,[1]=85,[2]=29,[3]=131,[4]=88}
more.BREATH_AHEAD_CT={[0]=56,[1]=52,[2]=38,[3]=56,[4]=58}
more.BREATH_AHEAD=56
more.BREATH_TURN=0x180
more.BREATH_SHARE=0.25
more.BREATH_MODEL="E_MODEL_RED_FLAME"
more.BUNNY_RUN=1.45
more.BUNNY_JUMP=1.3
more.BUNNY_LOOK=15
more.BUNNY_MODEL="of_kit_ears_geo"
more.BUNNY_KEY="of_bunnyears"
more.BUNNY_LIFT={[0]=52,[1]=52,[2]=56,[3]=50,[4]=68}
more.SWING_KEY="swing"
more.SWING_CLIP="of_pu_hammer_swing"
more.SWING_HIT=17
more.SWING_AHEAD=120
more.SWING_REACH=170
more.SWING_HIGH=200
more.SWING_WEDGES=3
more.SWING_FLAT=45
more.SWING_SHARE=1
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function bits(...)
local aO=0
for _,b in ipairs({...})do aO=aO+(b or 0)end
return aO
end
local function X(aW)
return math.floor(aW or 0)%0x10000
end
local function aP(aX)
local a=X(aX)
if a>=0x8000 then a=a-0x10000 end
return a
end
local function ah(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function mine()
return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function bC()return OF.powerups end
local function J(m)
return m~=nil and m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
end
local function G(m)
local ay=J(m)
if ay~=nil and ay.pos~=nil then return ay.pos.x,ay.pos.y,ay.pos.z end
return m.pos.x,m.pos.y,m.pos.z
end
local function ag(m)
local a3=J(m)
local aF=a3~=nil and a3.node or nil
if aF~=nil and GRAPH_RENDER_INVISIBLE~=nil then
aF.flags=OF.util.add_flag(tonumber(aF.flags)or 0,GRAPH_RENDER_INVISIBLE)
end
end
local function sound(name,m)
local id=_G[name]
if type(id)~="number"then return end
local o=m~=nil and m.marioObj or nil
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject~=nil then
OF.util.optional("play_sound",nil,id,o.header.gfx.cameraToObject)
end
end
local function ab(m,name)
local id=_G[name]
if m~=nil and type(id)=="number"then
OF.util.optional("play_character_sound",nil,m,id)
end
end
local function O(bf)
if bf==nil or gNetworkPlayers==nil then return false end
local np,me=gNetworkPlayers[bf],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
local function T(bD)
local bg=gNetworkPlayers~=nil and gNetworkPlayers[bD]or nil
return bg~=nil and bg.globalIndex or nil
end
local function aG(aY,tool)
if aY==nil or not O(aY)then return false end
if kit.stands_down~=nil and kit.stands_down(aY)then return false end
local gi=T(aY)
return gi~=nil and kit.carries~=nil and kit.carries(gi,tool)
end
local function ae(m,id)
if type(id)=="number"then OF.util.optional("set_character_animation",nil,m,id)end
end
local function P(yaw)
return sins(yaw),coss(yaw)
end
local function R(az)
local m=gMarioStates[0]
if m==nil or az==0 then return nil end
if kit.stands_down~=nil and kit.stands_down(az)then return nil end
local p=bC()
if p==nil or type(p.ball_may_touch)~="function"or not p.ball_may_touch(m)then return nil end
return m
end
kit.ACT_OWL=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_OWL_FEET=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_BULLET=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_BULLET_OFF=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_BREATH=at_load("allocate_mario_action",bits(ACT_GROUP_STATIONARY or 0,
ACT_FLAG_STATIONARY or 0x200))
kit.ACT_FLATTENED=at_load("allocate_mario_action",bits(ACT_GROUP_STATIONARY or 0,
ACT_FLAG_STATIONARY or 0x200,ACT_FLAG_INVULNERABLE or 0x20000))
more.OURS={}
for _,a in ipairs({kit.ACT_OWL,kit.ACT_OWL_FEET,kit.ACT_BULLET,kit.ACT_BULLET_OFF,
kit.ACT_BREATH,kit.ACT_FLATTENED})do
if a~=nil then more.OURS[a]=true end
end
function more.free(m,ground)
if m==nil then return false end
local a=OF.act.of(m)or 0
if more.OURS[a]or(kit.is_drill~=nil and kit.is_drill(a))or a==kit.ACT_HOVER then return false end
if a==(ACT_BUBBLED or-1)or(m.health or 0x880)<0x100 then return false end
if OF.util.has_flag(a,ACT_FLAG_SWIMMING_OR_FLYING or 0)
or OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)
or OF.util.has_flag(a,ACT_FLAG_ON_POLE or 0)
or OF.util.has_flag(a,ACT_FLAG_HANGING or 0)
or OF.util.has_flag(a,ACT_FLAG_INTANGIBLE or 0)then
return false
end
if m.heldObj~=nil or m.riddenObj~=nil then return false end
if ground and OF.util.has_flag(a,ACT_FLAG_AIR or 0)then return false end
return true
end
more.owl=nil
function more.owl_phase(t)
if t<more.OWL_SWOOP then return"swoop"end
t=t-more.OWL_SWOOP
if t<more.OWL_ASCENT then return"climb"end
t=t-more.OWL_ASCENT
if t<more.OWL_CARRY then return"glide"end
t=t-more.OWL_CARRY
if t<more.OWL_TIRED then return"tired"end
return"done"
end
function more.passenger_of(bh)
local bi=T(bh)
if bi==nil or kit.ACT_OWL_FEET==nil then return nil end
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and i~=bh and OF.act.of(m)==kit.ACT_OWL_FEET and(m.actionArg or 0)==bi+1 then
return i
end
end
return nil
end
function more.start_owl(m)
if kit.ACT_OWL==nil or not more.free(m,false)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0)then return false,"Not under water."end
set_mario_action(m,kit.ACT_OWL,0)
return true
end
function more.owl_let_go(m)
more.owl=nil
ab(m,"CHAR_SOUND_UH")
m.peakHeight=m.pos.y
m.vel.y=0
set_mario_action(m,ACT_FREEFALL,0)
return true
end
function more.act_owl(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local phase=more.owl_phase(t)
local aA=m.playerIndex==0
if phase=="swoop"then
if t==0 then
m.vel.y=math.max(m.vel.y or 0,more.OWL_HOP)
m.forwardVel=(m.forwardVel or 0)*0.5
ab(m,"CHAR_SOUND_HOOHOO")
sound("SOUND_GENERAL_SWISH_WATER",m)
end
ae(m,t<6 and CHAR_ANIM_SINGLE_JUMP or CHAR_ANIM_HANG_ON_CEILING)
if not aA then
OF.util.optional("perform_air_step",nil,m,0)
return false
end
m.peakHeight=m.pos.y
local step=OF.util.optional("perform_air_step",nil,m,0)
if t==more.OWL_SWOOP-1 then
more.owl={x=m.pos.x,y=m.pos.y+more.OWL_HANG,z=m.pos.z,yaw=m.faceAngle.y,
bob=0}
sound("SOUND_GENERAL_SWISH_WATER",m)
elseif step==AIR_STEP_HIT_WALL then
m.forwardVel=0
end
return false
end
ae(m,t<more.OWL_SWOOP+10 and CHAR_ANIM_HANG_ON_CEILING or CHAR_ANIM_HANG_ON_OWL)
m.vel.x,m.vel.y,m.vel.z=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
if not aA then
m.pos.x,m.pos.y,m.pos.z=m.pos.x+m.vel.x,m.pos.y+m.vel.y,m.pos.z+m.vel.z
kit.draw_at(m,m.faceAngle.y)
local aQ=J(m)
if aQ~=nil then aQ.angle.x,aQ.angle.z=0,0 end
return false
end
local o=more.owl
if o==nil then
o={x=m.pos.x,y=m.pos.y+more.OWL_HANG,z=m.pos.z,yaw=m.faceAngle.y,bob=0}
more.owl=o
end
if phase=="done"or not kit.carries(mine(),"owl")
or(t>more.OWL_SWOOP+more.OWL_LET_GO and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x2))then
return more.owl_let_go(m)
end
local ad=m.controller~=nil and(m.controller.rawStickX or 0)or 0
if ad<10 and ad>=-9 then ad=0 end
o.yaw=X(o.yaw-more.OWL_TURN*ad)
local speed,ai=more.OWL_SPEED,more.OWL_SINK_PITCH
if phase=="climb"then
speed,ai=more.OWL_ASCENT_SPEED,-more.OWL_ASCENT_PITCH
if t==more.OWL_SWOOP then sound("SOUND_ENV_WIND2",m)end
elseif phase=="tired"then
ai=0
end
local vy=sins(ai)*speed
local h=coss(ai)*speed
local bE,bF=P(o.yaw)
local nx,nz=o.x+bE*h,o.z+bF*h
local ny=o.y-vy
if more.passenger_of(0)~=nil then ny=ny-more.OWL_PASSENGER_SINK end
local beat=(t%10)
ny=ny-coss(X(beat*6553.6))*12.5*0.5
if beat==0 then sound("SOUND_GENERAL_SWISH_WATER",m)end
local aj={x=nx,y=ny,z=nz}
local wall=OF.util.optional("resolve_and_return_wall_collisions",nil,aj,10,more.OWL_WALL_R)
if wall~=nil and t>more.OWL_SWOOP+2 then
o.x,o.y,o.z=aj.x,aj.y,aj.z
return more.owl_let_go(m)
end
local U=OF.util.optional("find_floor_height",nil,nx,ny+100,nz)
if U==nil or U<=-11000 then
nx,nz=o.x,o.z
U=OF.util.optional("find_floor_height",-11000,nx,ny+100,nz)or-11000
end
if U+more.OWL_FLOOR>ny then ny=U+more.OWL_FLOOR end
local ak=OF.util.optional("find_ceil_height",nil,nx,ny-80,nz)
if type(ak)=="number"and ak<20000 and ny>ak-more.OWL_CEIL then
ny=math.max(ak-more.OWL_CEIL,U+more.OWL_FLOOR)
end
if type(m.waterLevel)=="number"and ny-more.OWL_HANG-80<m.waterLevel-100 then
return more.owl_let_go(m)
end
m.vel.x,m.vel.y,m.vel.z=nx-o.x,ny-o.y,nz-o.z
o.x,o.y,o.z=nx,ny,nz
m.pos.x,m.pos.y,m.pos.z=o.x,o.y-more.OWL_HANG,o.z
m.faceAngle.y=o.yaw
m.forwardVel=h
m.peakHeight=m.pos.y
local am=J(m)
if am~=nil then
am.pos.x,am.pos.y,am.pos.z=m.pos.x,m.pos.y,m.pos.z
am.angle.x,am.angle.y,am.angle.z=0,o.yaw,0
end
return false
end
function more.try_feet(m)
if kit.ACT_OWL_FEET==nil or m.playerIndex~=0 then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)or not more.free(m,false)then return false end
if(m.vel.y or 0)>20 then return false end
for aZ=1,(MAX_PLAYERS or 16)-1 do
local r=gMarioStates[aZ]
if r~=nil and OF.act.of(r)==kit.ACT_OWL and(r.actionTimer or 0)>more.OWL_SWOOP
and O(aZ)and more.passenger_of(aZ)==nil then
local bG,bH,bI=G(r)
local dx,dz=m.pos.x-bG,m.pos.z-bI
local a_=m.pos.y+more.OWL_FEET
if dx*dx+dz*dz<more.OWL_GRAB_R*more.OWL_GRAB_R
and math.abs(a_-bH)<more.OWL_GRAB_UP then
local bj=T(aZ)
if bj~=nil then
set_mario_action(m,kit.ACT_OWL_FEET,bj+1)
ab(m,"CHAR_SOUND_WHOA")
return true
end
end
end
end
return false
end
function more.act_owl_feet(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
ae(m,t<10 and CHAR_ANIM_HANG_ON_CEILING or CHAR_ANIM_HANG_ON_OWL)
local bk=OF.util.local_from_global((m.actionArg or 1)-1)
local r=bk~=nil and gMarioStates[bk]or nil
local aB=r~=nil and OF.act.of(r)==kit.ACT_OWL
if m.playerIndex~=0 then
if aB then
local bl,ry,bn=G(r)
m.pos.x,m.pos.y,m.pos.z=bl,ry-more.OWL_FEET,bn
local ao=J(m)
if ao~=nil then
ao.pos.x,ao.pos.y,ao.pos.z=bl,ry-more.OWL_FEET,bn
ao.angle.x,ao.angle.y,ao.angle.z=0,r.faceAngle.y,0
end
end
return false
end
if not aB or(t>6 and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x2))then
m.peakHeight=m.pos.y
m.vel.y=0
ab(m,"CHAR_SOUND_UH")
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local rx,bJ,rz=G(r)
local y=bJ-more.OWL_FEET
local aR=OF.util.optional("find_floor_height",-11000,rx,y+100,rz)or-11000
if y<aR then
m.peakHeight=m.pos.y
set_mario_action(m,ACT_FREEFALL,0)
return false
end
m.vel.x,m.vel.y,m.vel.z=rx-m.pos.x,y-m.pos.y,rz-m.pos.z
m.pos.x,m.pos.y,m.pos.z=rx,y,rz
m.faceAngle.y=r.faceAngle.y
m.forwardVel=0
m.peakHeight=m.pos.y
local ap=J(m)
if ap~=nil then
ap.pos.x,ap.pos.y,ap.pos.z=rx,y,rz
ap.angle.x,ap.angle.y,ap.angle.z=0,r.faceAngle.y,0
end
return false
end
more.owls={}
kit.KIND_OWL=20
function more.owl_place(m,bo)
local t=m.actionTimer or 0
local o=more.owls[bo]
if not kit.fx_kept(o,kit.KIND_OWL)then
local x,y,z=G(m)
o=kit.spawn_fx(kit.KIND_OWL,"E_MODEL_HOOT",x,y+more.OWL_HANG,z)
if o==nil then return end
if gObjectAnimations~=nil and gObjectAnimations[more.OWL_ANIMS]~=nil then
o.oAnimations=gObjectAnimations[more.OWL_ANIMS]
OF.util.optional("obj_init_animation",nil,o,0)
end
o.oOpacity=255
more.owls[bo]=o
end
local bp=kit.live[o]
if bp~=nil then bp.idle=0 end
local x,y,z=G(m)
local yaw=m.faceAngle.y or 0
local ox,oy,oz=x,y+more.OWL_HANG,z
local turn=yaw
if t<more.OWL_SWOOP then
local k=t/more.OWL_SWOOP
local e=1-(1-k)*(1-k)
local bK,bL=P(yaw)
local bM,bN=-bK*more.OWL_FROM_BACK,-bL*more.OWL_FROM_BACK
ox=x+bM*(1-e)
oz=z+bN*(1-e)
oy=y+more.OWL_HANG+more.OWL_FROM_UP*(1-e)*(1-e)
end
if(o.oAction or 0)~=(t<more.OWL_SWOOP and 1 or 2)then
o.oAction=t<more.OWL_SWOOP and 1 or 2
OF.util.optional("obj_init_animation",nil,o,t<more.OWL_SWOOP and 0 or 1)
end
o.oPosX,o.oPosY,o.oPosZ=ox,oy,oz
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=turn,0,0
local aq=o.header.gfx
aq.pos.x,aq.pos.y,aq.pos.z=ox,oy,oz
aq.angle.x,aq.angle.y,aq.angle.z=0,turn,0
end
more.bullet=nil
function more.start_bullet(m)
if kit.ACT_BULLET==nil or not more.free(m,false)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0)then return false,"Not under water."end
if not kit.b_held(m)then return false end
if more.bulletAir and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then
m.pos.y=m.pos.y+more.BULLET_LIFT
end
more.bullet={pitch=0,yaw=m.faceAngle.y or 0,cam={}}
m.faceAngle.x=0
set_mario_action(m,kit.ACT_BULLET,0)
return true
end
more.BULLET_HOP_RUN=32
more.bulletAir=false
function more.bullet_ray(m,up,dx,dy,dz)
local bq=OF.gravplayer
if bq~=nil and type(bq.frame_ray)=="function"and type(bq.frame_of)=="function"
and bq.frame_of(m.playerIndex or 0)~=0 then
local s,_,_,_,bO,hy,bP=bq.frame_ray(m,up,dx,dy,dz)
if s==nil then return nil end
return bO,hy,bP
end
local av=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+up,m.pos.z,dx,dy,dz)
if av==nil or av.surface==nil or av.hitPos==nil then return nil end
return av.hitPos.x,av.hitPos.y,av.hitPos.z
end
function more.bullet_seen(m,x,y,z)
local bQ,C=OF.gravplayer,OF.gravcollide
if bQ==nil or C==nil or type(bQ.frame_of)~="function"or not C.active_for(m)then return x,y,z end
local f=bQ.frame_of(m.playerIndex or 0)
if f==nil or f==0 then return x,y,z end
return OF.gravaxes.to_local(f,x,y,z)
end
function more.bullet_hop(m)
more.bullet=nil
more.bulletAir=true
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_MIST_CIRCLE or 0)
sound("SOUND_GENERAL_FLAME_OUT",m)
m.faceAngle.x=0
m.peakHeight=m.pos.y
m.forwardVel=more.BULLET_HOP_RUN
set_mario_action(m,ACT_JUMP or kit.ACT_BULLET_OFF,0)
m.forwardVel=more.BULLET_HOP_RUN
if(m.vel.y or 0)<30 then m.vel.y=42+more.BULLET_HOP_RUN*0.25 end
return true
end
function more.bullet_blast(m,x,y,z)
more.bullet=nil
more.bulletAir=true
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.x=0
m.faceAngle.y=X((m.faceAngle.y or 0))
set_mario_action(m,kit.ACT_BULLET_OFF,1)
m.forwardVel=-more.BULLET_BACK
m.vel.y=more.BULLET_BACK_UP
m.peakHeight=m.pos.y
return true
end
function more.act_bullet(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
ag(m)
if m.playerIndex~=0 then
local aI,yaw=m.faceAngle.x or 0,m.faceAngle.y or 0
local c=coss(aI)*more.BULLET_SPEED
m.pos.x=m.pos.x+sins(yaw)*c*0.5
m.pos.y=m.pos.y+sins(aI)*more.BULLET_SPEED*0.5
m.pos.z=m.pos.z+coss(yaw)*c*0.5
kit.draw_at(m,yaw)
return false
end
local b=more.bullet
if b==nil then
b={pitch=m.faceAngle.x or 0,yaw=m.faceAngle.y or 0,cam={}}
more.bullet=b
end
if t==0 then
sound("SOUND_OBJ_POUNDING_CANNON",m)
sound("SOUND_GENERAL_CANNON_UP",m)
end
if(t>=more.BULLET_MIN and not kit.b_held(m))or t>=more.BULLET_MOST
or not kit.carries(mine(),"bullet")then
return more.bullet_hop(m)
end
local sx=m.controller~=nil and(m.controller.rawStickX or 0)or 0
local sy=m.controller~=nil and(m.controller.rawStickY or 0)or 0
if math.abs(sx)<8 then sx=0 end
if math.abs(sy)<8 then sy=0 end
b.yaw=X(b.yaw-more.BULLET_YAW*ah(sx/64,-1,1))
b.pitch=ah(b.pitch-more.BULLET_PITCH*ah(sy/64,-1,1),
-more.BULLET_PITCH_MAX,more.BULLET_PITCH_MAX)
local speed=more.BULLET_SPEED
local cp=coss(X(b.pitch))
local dx,dy,dz=sins(b.yaw)*cp*speed,sins(X(b.pitch))*speed,coss(b.yaw)*cp*speed
local aS=more.BULLET_MIDDLE
local br,bR,bS=more.bullet_ray(m,aS,dx*1.6,dy*1.6,dz*1.6)
if br~=nil then
return more.bullet_blast(m,br-dx*0.4,bR-aS-dy*0.4,bS-dz*0.4)
end
for bs=1,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[bs]
if o~=nil and O(bs)and OF.util.optional("is_player_active",0,o)~=0 then
local bT,bU,bV=more.bullet_seen(m,o.pos.x,o.pos.y,o.pos.z)
local ex,ey,ez=bT-(m.pos.x+dx),(bU+80)-(m.pos.y+aS+dy),
bV-(m.pos.z+dz)
if ex*ex+ey*ey+ez*ez<more.BULLET_BODY*more.BULLET_BODY then
return more.bullet_blast(m,m.pos.x+dx,m.pos.y+dy,m.pos.z+dz)
end
end
end
m.pos.x,m.pos.y,m.pos.z=m.pos.x+dx,m.pos.y+dy,m.pos.z+dz
m.vel.x,m.vel.y,m.vel.z=dx,dy,dz
m.forwardVel=speed
m.faceAngle.x,m.faceAngle.y=aP(b.pitch),b.yaw
m.peakHeight=m.pos.y
local aJ=J(m)
if aJ~=nil then aJ.pos.x,aJ.pos.y,aJ.pos.z=m.pos.x,m.pos.y,m.pos.z end
if t%3==0 then m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_DUST or 0)end
return false
end
function more.act_bullet_off(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local al=(m.actionArg or 0)==1
ae(m,al and CHAR_ANIM_BACKWARD_AIR_KB or(t<8 and CHAR_ANIM_DOUBLE_JUMP_RISE or CHAR_ANIM_GENERAL_FALL))
if al then
m.vel.x=sins(m.faceAngle.y)*(m.forwardVel or 0)
m.vel.z=coss(m.faceAngle.y)*(m.forwardVel or 0)
end
local step=OF.util.optional("perform_air_step",nil,m,0)
if m.playerIndex~=0 then return false end
if step==AIR_STEP_LANDED then
if al then
set_mario_action(m,ACT_BACKWARD_GROUND_KB or ACT_FREEFALL_LAND,0)
else
set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)
end
elseif step==AIR_STEP_HIT_WALL then
m.forwardVel=0
elseif t>more.BULLET_BLOWN_FREE or(not al and t>8)then
set_mario_action(m,ACT_FREEFALL,0)
end
return false
end
more.BULLET_BLOWN_FREE=14
function more.bullet_bang(m,a4)
local x,y,z=m.pos.x,m.pos.y+more.BULLET_MIDDLE,m.pos.z
if OF.util.asks(kit,"boom")then kit.boom(x,y,z)end
if OF.util.asks(kit,"deafen")then kit.deafen({},x,y,z)end
sound("SOUND_GENERAL2_BOBOMB_EXPLOSION",m)
if not aG(a4,"bullet")then return false end
local me=R(a4)
if me~=nil then
local dx,dy,dz=me.pos.x-x,me.pos.y+80-y,me.pos.z-z
if dx*dx+dy*dy+dz*dz<more.BULLET_RADIUS*more.BULLET_RADIUS then
kit.hit_me(a4,x,z,more.BULLET_PUSH,more.BULLET_UP,more.BULLET_WEDGES)
end
end
kit.strike_near(x,y,z,more.BULLET_RADIUS,"ATTACK_FAST_ATTACK",{})
kit.hit_bowser(x,y,z,1)
return true
end
more.bullets={}
kit.KIND_BULLET=21
function more.bullet_place(m,bt)
local o=more.bullets[bt]
local x,y,z=G(m)
y=y+more.BULLET_MIDDLE
if not kit.fx_kept(o,kit.KIND_BULLET)then
o=kit.spawn_fx(kit.KIND_BULLET,more.BULLET_MODEL,x,y,z)
if o==nil then return end
OF.util.optional("obj_scale",nil,o,more.BULLET_SCALE)
more.bullets[bt]=o
end
local bu=kit.live[o]
if bu~=nil then bu.idle=0 end
local aK,yaw=X(-(m.faceAngle.x or 0)),m.faceAngle.y or 0
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,aK,0
local aw=o.header.gfx
aw.pos.x,aw.pos.y,aw.pos.z=x,y,z
aw.angle.x,aw.angle.y,aw.angle.z=aK,yaw,0
end
function more.bullet_camera(m)
local b=more.bullet
if b==nil or m==nil or OF.act.of(m)~=kit.ACT_BULLET then return false end
local sky=OF.sky
if sky==nil or type(sky.chase)~="function"or type(sky.put_camera)~="function"then return false end
local by=m.pos.y+more.BULLET_MIDDLE
local px,py,pz,bW,fy,bX=sky.chase(b.cam,m.pos.x,by,m.pos.z,aP(b.pitch),b.yaw,more.BULLET_SPEED)
if type(sky.clear_eye)=="function"then
px,py,pz=sky.clear_eye(b.cam,m.pos.x,by,m.pos.z,px,py,pz)
end
return sky.put_camera(m,px,py,pz,bW,fy,bX,nil)
end
function more.start_breath(m)
if kit.ACT_BREATH==nil or not more.free(m,true)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0)then return false,"Not under water."end
set_mario_action(m,kit.ACT_BREATH,0)
return true
end
function more.act_breath(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local A=OF.anim
local worn=A~=nil and type(A.wear)=="function"
and A.wear(m,(type(A.cut_for)=="function"and A.cut_for(m,more.BREATH_CLIP))or more.BREATH_CLIP,
math.min(t,more.BREATH_FRAMES-1))==true
if not worn then ae(m,CHAR_ANIM_FIRST_PUNCH)end
if t==more.BREATH_FROM then sound("SOUND_AIR_BLOW_FIRE",m)end
if t==math.floor((more.BREATH_FROM+more.BREATH_TO)/2)then sound("SOUND_AIR_BLOW_FIRE",m)end
if m.playerIndex~=0 then return false end
if(m.intendedMag or 0)>8 then
local bw=aP((m.intendedYaw or m.faceAngle.y)-m.faceAngle.y)
m.faceAngle.y=X(m.faceAngle.y+ah(bw,-more.BREATH_TURN,more.BREATH_TURN))
end
m.forwardVel=0
m.vel.x,m.vel.z=0,0
OF.util.optional("stationary_ground_step",nil,m)
if not OF.util.has_flag(m.action or 0,ACT_FLAG_STATIONARY or 0x200)then return false end
if t>=more.BREATH_FRAMES then
set_mario_action(m,ACT_IDLE,0)
elseif t>more.BREATH_TO+4 and OF.util.has_flag(m.input or 0,INPUT_NONZERO_ANALOG or 0x1)then
set_mario_action(m,ACT_WALKING,0)
elseif t>more.BREATH_TO and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x2)then
OF.util.optional("set_jumping_action",0,m,ACT_JUMP,0)
end
return false
end
function more.mouth(m,bY)
local x,y,z=G(m)
local aT=J(m)
local k=(aT~=nil and aT.scale~=nil and aT.scale.y)or 1
local a5=gNetworkPlayers~=nil and gNetworkPlayers[bY]or nil
local ct=a5~=nil and(a5.overrideModelIndex or a5.modelIndex)or 0
local up=(more.BREATH_MOUTH[ct]or more.BREATH_MOUTH[0])*k
local aL=(more.BREATH_AHEAD_CT[ct]or more.BREATH_AHEAD)*k
local bx,bz=P(m.faceAngle.y or 0)
return x+bx*aL,y+up,z+bz*aL,bx,bz
end
more.breaths={}
kit.KIND_FLAME=22
function more.breath_frame(m,aU)
local t=(m.actionTimer or 0)-1
if t<more.BREATH_FROM or t>more.BREATH_TO then return end
local b=more.breaths[aU]
if b==nil then
b={seen={},me=false,bowser=false}
more.breaths[aU]=b
end
local mx,my,mz,fx,fz=more.mouth(m,aU)
if t%more.BREATH_EVERY==0 then
local o=kit.spawn_fx(kit.KIND_FLAME,more.BREATH_MODEL,mx,my,mz)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=math.random(0,7)
local aC=(math.random()-0.5)*0.18
local a0=kit.live[o]
if a0~=nil then
a0.fx,a0.fz=fx+fz*aC,fz-fx*aC
a0.rise=(math.random()-0.3)*1.2
end
end
if OF.util.asks(OF.arms,"muzzle_light")and t%6==0 then
OF.arms.muzzle_light(mx+fx*150,my,mz+fz*150)
end
end
if not aG(aU,"breath")then return end
local aM=math.min(more.BREATH_REACH,(t-more.BREATH_FROM+1)*more.BREATH_SPEED)
if not b.me then
local me=R(aU)
if me~=nil then
local dx,dy,dz=me.pos.x-mx,me.pos.y+70-my,me.pos.z-mz
local ax=dx*fx+dz*fz
if ax>0 and ax<aM then
local side=math.abs(dx*fz-dz*fx)
local r=more.BREATH_WIDE+ax*more.BREATH_OPEN
if side<r and math.abs(dy)<r+60 then
b.me=true
local p=bC()
if p.duck_shell~=nil and p.duck_shell(me)then
if p.sound_at~=nil then p.sound_at(me,"SOUND_GENERAL_METAL_POUND")end
elseif p.iced~=nil and p.iced[0]~=nil and p.iced[0].on
and(tonumber(me.freeze)or 0)>0 then
me.freeze=0
elseif p.set_alight~=nil then
p.set_alight(me)
end
end
end
end
end
if t%4==0 then
for i=1,3 do
local d=aM*i/3
local r=more.BREATH_WIDE+d*more.BREATH_OPEN
kit.strike_near(mx+fx*d,my-40,mz+fz*d,r,"ATTACK_FROM_ABOVE",b.seen)
if not b.bowser and kit.hit_bowser(mx+fx*d,my,mz+fz*d,more.BREATH_SHARE)then
b.bowser=true
end
end
end
end
function more.flame_frame(o,st)
if st.age>more.BREATH_LIFE or st.fx==nil then return false end
local k=st.age/more.BREATH_LIFE
local speed=more.BREATH_SPEED*(1-0.35*k)
o.oPosX=o.oPosX+st.fx*speed
o.oPosZ=o.oPosZ+st.fz*speed
o.oPosY=o.oPosY+(st.rise or 0)+k*2
local size=more.BREATH_SIZE0+st.age*(more.BREATH_SPEED-20)/100
OF.util.optional("obj_scale",nil,o,size)
o.oAnimState=((o.oAnimState or 0)+1)%8
o.oOpacity=math.floor(255*(1-k*k))
local aV=o.header.gfx
aV.pos.x,aV.pos.y,aV.pos.z=o.oPosX,o.oPosY,o.oPosZ
return true
end
more.bunnyOn0=false
more.bunnyOn={}
more.lastAction=nil
function kit.bunny_frame(m)
if m==nil then return false end
if not more.bunnyOn0 then
more.bunnyOn0=true
sound("SOUND_GENERAL_COIN_SPURT",m)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES or 0)
end
local a=OF.act.of(m)or 0
if a~=more.lastAction and more.JUMPS[a]and(m.vel.y or 0)>0 then
m.vel.y=m.vel.y*more.BUNNY_JUMP
end
more.lastAction=a
if a==ACT_WALKING and(m.intendedMag or 0)>20 then
local top=32*more.BUNNY_RUN*math.min(1,(m.intendedMag or 0)/32)
if(m.forwardVel or 0)>16 and m.forwardVel<top then
m.forwardVel=math.min(top,m.forwardVel+1.6)
end
end
if OF.util.has_flag(a,ACT_FLAG_AIR or 0)then m.peakHeight=m.pos.y end
return true
end
function kit.bunny_off(bZ)
more.bunnyOn0=false
return true
end
more.JUMPS={}
for _,name in ipairs({"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_SIDE_FLIP",
"ACT_BACKFLIP","ACT_LONG_JUMP","ACT_WALL_KICK_AIR","ACT_STEEP_JUMP"})do
if type(_G[name])=="number"then more.JUMPS[_G[name]]=true end
end
function more.bunny_look()
local p=bC()
if p==nil or type(p.carrying)~="function"then return end
for a6=0,(MAX_PLAYERS or 16)-1 do
local bA=T(a6)
local on=bA~=nil and gNetworkPlayers[a6].connected and p.carrying(bA,"bunnyears")==true
more.bunnyOn[a6]=on or nil
end
if not more.granting then
if more.earsModel==nil and OF.util.optional("mod_file_exists",false,"actors/"..more.BUNNY_MODEL..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,more.BUNNY_MODEL)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then more.earsModel=id end
end
more.register_ears(more.earsModel)
end
end
more.earsModel=nil
if OF.util~=nil and type(OF.util.optional)=="function"and OF.util.optional("mod_file_exists",false,"actors/"..more.BUNNY_MODEL..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,more.BUNNY_MODEL)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then more.earsModel=id end
end
function more.register_ears(model)
local H=OF.hats
if H==nil or H.GRANT_ITEMS==nil or type(model)~="number"then return false end
H.GRANT_ITEMS[more.BUNNY_KEY]={key=more.BUNNY_KEY,name="Bunny ears",
model=model,lift=more.BUNNY_LIFT[0],liftOf=more.BUNNY_LIFT,scale=1.0}
if not more.granting then
more.granting=true
table.insert(H.GRANTERS,function(b_)
if more.bunnyOn[b_]then return more.BUNNY_KEY end
return nil
end)
end
return true
end
more.register_ears(more.earsModel)
function more.start_swing(m)
local bB=OF.throws
if bB==nil or type(bB.start)~="function"then return false end
if bB.where(m)~="ground"then return false end
return bB.start(m,more.SWING_KEY,"bighammer",function()return true end)==true
end
function more.swing_at(m)
local bd=OF.throws
if bd==nil or bd.ACT_GROUND==nil or OF.act.of(m)~=bd.ACT_GROUND then return nil end
local kind=bd.unpack(m.actionArg)
local spec=bd.KINDS[kind]
if spec==nil or spec.key~=more.SWING_KEY then return nil end
return bd.frame(m,spec,nil)
end
more.swings={}
function more.swing_frame(m,aN)
local f=more.swing_at(m)
local s=more.swings[aN]
if f==nil then
more.swings[aN]=nil
return
end
if s==nil or f<s.f then
s={f=f,done=false}
more.swings[aN]=s
end
s.f=f
if s.done or f<more.SWING_HIT then return end
s.done=true
local x,y,z=G(m)
local b0,b1=P(m.faceAngle.y or 0)
local hx,hz=x+b0*more.SWING_AHEAD,z+b1*more.SWING_AHEAD
sound("SOUND_GENERAL_POUND_ROCK",m)
if aN==0 then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_HORIZONTAL_STAR or 0)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_GROUND_POUND or 0)
end
if OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(hx,y+20,hz)end
if not aG(aN,"swing")then return end
local me=R(aN)
if me~=nil and OF.act.of(me)~=kit.ACT_FLATTENED then
local dx,dz=me.pos.x-hx,me.pos.z-hz
local dy=me.pos.y-y
if dx*dx+dz*dz<more.SWING_REACH*more.SWING_REACH and dy>-80 and dy<more.SWING_HIGH then
more.flatten(me)
end
end
kit.strike_near(hx,y+60,hz,more.SWING_REACH,"ATTACK_GROUND_POUND_OR_TWIRL",{})
kit.hit_bowser(hx,y+60,hz,more.SWING_SHARE)
end
function more.flatten(m)
if kit.ACT_FLATTENED==nil then return false end
if m.heldObj~=nil then OF.util.optional("mario_drop_held_object",nil,m)end
local a1=OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD or 0)
m.hurtCounter=(m.hurtCounter or 0)+(a1 and 4*more.SWING_WEDGES or 6*more.SWING_WEDGES)
ab(m,"CHAR_SOUND_ATTACKED")
set_mario_action(m,kit.ACT_FLATTENED,0)
return true
end
function more.act_flattened(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
m.squishTimer=0xFF
local aD=J(m)
if aD~=nil and aD.scale~=nil then aD.scale.x,aD.scale.y,aD.scale.z=1.8,0.05,1.8 end
ae(m,CHAR_ANIM_A_POSE or CHAR_ANIM_IDLE_HEAD_LEFT)
m.forwardVel=0
m.vel.x,m.vel.z=0,0
if m.playerIndex~=0 then return false end
OF.util.optional("stationary_ground_step",nil,m)
if t>=more.SWING_FLAT and(m.hurtCounter or 0)==0 then
m.squishTimer=30
set_mario_action(m,ACT_IDLE,0)
end
return false
end
kit.EXTRA=kit.EXTRA or{}
kit.EXTRA.owl=function(m,a7)
if not a7 then return false end
return more.start_owl(m)
end
kit.EXTRA.bullet=function(m,a8)
if not a8 then return false end
return more.start_bullet(m)
end
kit.EXTRA.breath=function(m,a9)
if not a9 then return false end
return more.start_breath(m)
end
kit.EXTRA.swing=function(m,ba)
if not ba then return false end
return more.start_swing(m)
end
if kit.ACT_OWL~=nil then at_load("hook_mario_action",kit.ACT_OWL,{every_frame=more.act_owl})end
if kit.ACT_OWL_FEET~=nil then
at_load("hook_mario_action",kit.ACT_OWL_FEET,{every_frame=more.act_owl_feet})
end
if kit.ACT_BULLET~=nil then at_load("hook_mario_action",kit.ACT_BULLET,{every_frame=more.act_bullet})end
if kit.ACT_BULLET_OFF~=nil then
at_load("hook_mario_action",kit.ACT_BULLET_OFF,{every_frame=more.act_bullet_off})
end
if kit.ACT_BREATH~=nil then at_load("hook_mario_action",kit.ACT_BREATH,{every_frame=more.act_breath})end
if kit.ACT_FLATTENED~=nil then
at_load("hook_mario_action",kit.ACT_FLATTENED,{every_frame=more.act_flattened})
end
kit.FX_EXTRA=kit.FX_EXTRA or{}
local function aE(o,bb)
bb.idle=(bb.idle or 0)+1
return bb.idle<=2
end
kit.FX_EXTRA[kit.KIND_OWL]=aE
kit.FX_EXTRA[kit.KIND_BULLET]=aE
kit.FX_EXTRA[kit.KIND_FLAME]=more.flame_frame
more.seen={}
function more.entered(m,a2,aa,was)
if aa==kit.ACT_BULLET_OFF and(m.actionArg or 0)==1 then
more.bullet_bang(m,a2)
elseif aa==kit.ACT_BULLET then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_MIST_CIRCLE or 0)
sound("SOUND_OBJ_POUNDING_CANNON",m)
elseif aa==kit.ACT_BREATH then
more.breaths[a2]={seen={},me=false,bowser=false}
elseif aa==kit.ACT_OWL then
more.riderAt=more.clock
end
if was==kit.ACT_BREATH then more.breaths[a2]=nil end
if was==kit.ACT_FLATTENED and aa~=kit.ACT_FLATTENED and a2~=0 then
m.squishTimer=30
end
end
function more.watch(m)
local li=m.playerIndex or 0
local N=OF.act.of(m)
local was=more.seen[li]
local b2=OF.throws
local aH=b2~=nil and b2.ACT_GROUND~=nil and N==b2.ACT_GROUND
if not more.OURS[N]and not more.OURS[was or 0]and not aH and more.swings[li]==nil then
more.seen[li]=N
return
end
if N~=was then
more.seen[li]=N
more.entered(m,li,N,was)
end
if N==kit.ACT_OWL then
if li~=0 then more.riderAt=more.clock end
if O(li)then more.owl_place(m,li)end
elseif N==kit.ACT_BULLET then
ag(m)
if O(li)then more.bullet_place(m,li)end
elseif N==kit.ACT_BREATH then
more.breath_frame(m,li)
end
more.swing_frame(m,li)
end
more.clock=0
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
if(m.playerIndex or 0)==0 then
more.clock=more.clock+1
if more.bulletAir and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then more.bulletAir=false end
if more.clock%more.BUNNY_LOOK==0 then more.bunny_look()end
if OF.act.of(m)~=kit.ACT_OWL_FEET and more.clock-(more.riderAt or-99)<3 then more.try_feet(m)end
end
more.watch(m)
end)
hook_event(HOOK_UPDATE,function()
if more.bullet~=nil then more.bullet_camera(gMarioStates[0])end
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
more.owl,more.bullet=nil,nil
more.owls,more.bullets,more.breaths,more.swings,more.seen={},{},{},{},{}
end)
function kit.more_ready()return more.watch~=nil end
