OF=OF or{}
OF.grips=OF.grips or{}
local G=OF.grips
local P=OF.bind("obj_scale_xyz")G.HANG_REACH=14
G.HANG_STEEP=-0.5
G.HANG_ROOM=200
G.HANG_SPEED=4
G.HANG_BODY=160
G.HANG_SLACK=30
G.GLIDE_SINK=-4
G.GLIDE_DIVE_SINK=-14
G.GLIDE_FLOAT_SINK=-2.5
G.GLIDE_SPEED=34
G.GLIDE_DIVE_SPEED=50
G.GLIDE_FLOAT_SPEED=20
G.GLIDE_ACCEL=1.2
G.GLIDE_TURN=0x300
G.GLIDE_BANK=0x1400
G.GLIDE_OPEN=12
G.GLIDE_LOOP=60
G.GLIDE_UP=150
G.GLIDE_MODEL="of_grip_glider_geo"G.GLIDE_CLIP="of_grip_glide"G.GLIDE_OPEN_CLIP="of_grip_glide_open"G.GLIDE_LOOK=15
G.RISER_MODEL="of_grip_riser_geo"G.RISER_UNIT=62
G.RISER_TOP=70
G.RISER_OUT=27.6
G.KIND_GLIDER=44
G.KIND_RISER=48
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local function bits(...)
local aO=0
for _,b in ipairs({...})do aO=aO+(b or 0)end
return aO
end
local function ao(aV)return math.floor(aV or 0)%0x10000 end
local function ax(aW)return((math.floor(aW or 0)+0x8000)%0x10000)-0x8000 end
local function ap(v,lo,hi)if v<lo then return lo end
if v>hi then return hi end
return v
end
local function N(v,target,step)if v<target then return math.min(v+step,target)end
if v>target then return math.max(v-step,target)end
return v
end
local function R(m)return m~=nil and m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
end
local function sound(name,m)
local id=_G[name]if type(id)~="number"then return end
local o=m~=nil and m.marioObj or nil
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject~=nil then
OF.util.optional("play_sound",nil,id,o.header.gfx.cameraToObject)end
end
local function aq(m,name)
local id=_G[name]if type(id)=="number"then OF.util.optional("set_character_animation",nil,m,id)end
end
local function aP(m,name,frame)
local A=OF.anim
if A~=nil and type(A.wear)=="function"then return A.wear(m,name,frame)==true end
return false
end
local function aQ(m)
local A=OF.anim
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
end
local function O(m)if OF.util.asks(OF.kit,"draw_at")then OF.kit.draw_at(m,m.faceAngle.y)end
return false
end
local function U(key)return OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on(key)==true
end
local function ay(a3)if a3==nil or gNetworkPlayers==nil then return false end
if a3==0 then return true end
local np,me=gNetworkPlayers[a3],gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
and np.currActNum==me.currActNum
end
G.ACT_CEIL_HANG=at_load("allocate_mario_action",bits(ACT_GROUP_AUTOMATIC or 0x1C0,ACT_FLAG_STATIONARY or 0x200,ACT_FLAG_HANGING or 0x200000,ACT_FLAG_PAUSE_EXIT or 0x08000000))G.ACT_CEIL_MOVE=at_load("allocate_mario_action",bits(ACT_GROUP_AUTOMATIC or 0x1C0,ACT_FLAG_MOVING or 0x400,ACT_FLAG_HANGING or 0x200000))G.ACT_GLIDE=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or 0))G.OURS={}for _,a in ipairs({G.ACT_CEIL_HANG,G.ACT_CEIL_MOVE,G.ACT_GLIDE})do
if a~=nil then G.OURS[a]=true end
end
function G.hangable(aD,aa,T)if aD==nil or aD.normal==nil then return false end
if(aD.normal.y or 0)>G.HANG_STEEP then return false end
if type(aa)~="number"or type(T)~="number"then return false end
return aa-T>G.HANG_ROOM
end
function G.may_grab(m)if m==nil or m.playerIndex~=0 or G.ACT_CEIL_HANG==nil then return false end
local a=m.action or 0
if not OF.util.has_flag(a,ACT_FLAG_AIR or 0x800)or G.OURS[a]then return false end
if a==ACT_GROUND_POUND or OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)then return false end
if not OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)then return false end
if m.heldObj~=nil or(m.vel~=nil and(m.vel.y or 0)<-4)then return false end
local aE=m.ceil
if aE==nil or aE.type==SURFACE_HANGABLE then return false end
if(m.ceilHeight or 20000)-(m.pos.y+G.HANG_BODY)>G.HANG_REACH then return false end
return G.hangable(aE,m.ceilHeight,m.floorHeight)end
function G.grab(m)set_mario_action(m,G.ACT_CEIL_HANG,0)m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
OF.util.optional("queue_rumble_data_mario",nil,m,5,80)return true
end
local function ae(x,y,z)if type(find_ceil)~="function"then return nil,nil end
local h,a4=find_ceil(x,y+80,z)return a4,h
end
function G.act_ceil_hang(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
if t<=1 then aq(m,"CHAR_ANIM_HANG_ON_CEILING")end
if t>30 then aq(m,(m.actionArg or 0)%2==1 and"CHAR_ANIM_HANDSTAND_LEFT"or"CHAR_ANIM_HANDSTAND_RIGHT")else aq(m,"CHAR_ANIM_HANG_ON_CEILING")end
if m.playerIndex~=0 then return O(m)end
if t==1 then sound("SOUND_ACTION_HANGING_STEP",m)end
if not OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)or not U("ceilgrip")then
return set_mario_action(m,ACT_FREEFALL,0)end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED or 0x2000)then
return set_mario_action(m,ACT_GROUND_POUND,0)end
local a5,h=ae(m.pos.x,m.pos.y,m.pos.z)if not G.hangable(a5,h,m.floorHeight)then return set_mario_action(m,ACT_FREEFALL,0)end
if OF.util.has_flag(m.input or 0,INPUT_NONZERO_ANALOG or 0x0001)and t>=6 then
return set_mario_action(m,G.ACT_CEIL_MOVE,m.actionArg or 0)end
m.forwardVel,m.slideVelX,m.slideVelZ=0,0,0
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.pos.y=h-G.HANG_BODY
local aj=R(m)if aj~=nil then
aj.pos.x,aj.pos.y,aj.pos.z=m.pos.x,m.pos.y,m.pos.z
aj.angle.x,aj.angle.y,aj.angle.z=0,m.faceAngle.y or 0,0
end
return false
end
function G.hang_next(x,y,z,yaw,speed,aF,aN)
local nx,nz=x+sins(yaw)*speed,z+coss(yaw)*speed
local fh=aF(nx,y,nz)
local a6,ch=aN(nx,y,nz)if fh==nil or not G.hangable(a6,ch,fh)then return nil end
local off=ch-(y+G.HANG_BODY)if math.abs(off)>G.HANG_SLACK then return nil end
return nx,ch-G.HANG_BODY,nz
end
local function aG(x,y,z)if type(find_floor_height)~="function"then return nil end
local h=find_floor_height(x,y+40,z)if h==nil or h<-10000 then return nil end
return h
end
function G.act_ceil_move(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
aq(m,(m.actionArg or 0)%2==1 and"CHAR_ANIM_MOVE_ON_WIRE_NET_RIGHT"or"CHAR_ANIM_MOVE_ON_WIRE_NET_LEFT")
local ab=R(m)if m.playerIndex~=0 then return O(m)end
if not OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)or not U("ceilgrip")then
return set_mario_action(m,ACT_FREEFALL,0)end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED or 0x2000)then
return set_mario_action(m,ACT_GROUND_POUND,0)end
local ak=ab~=nil and ab.animInfo or nil
if ak~=nil and ak.animFrame==12 then
sound("SOUND_ACTION_HANGING_STEP",m)
OF.util.optional("queue_rumble_data_mario",nil,m,5,30)end
if OF.util.optional("is_anim_past_end",0,m)~=0 then
m.actionArg=((m.actionArg or 0)+1)%2
if OF.util.has_flag(m.input or 0,INPUT_ZERO_MOVEMENT or 0x0004)then
return set_mario_action(m,G.ACT_CEIL_HANG,m.actionArg)end
end
m.forwardVel=math.min((m.forwardVel or 0)+1,G.HANG_SPEED)
local bh=ax((m.intendedYaw or 0)-(m.faceAngle.y or 0))m.faceAngle.y=ao((m.intendedYaw or 0)-N(bh,0,0x800))
local bi,ny,bx=G.hang_next(m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y,m.forwardVel,aG,ae)if bi==nil then return set_mario_action(m,ACT_FREEFALL,0)end
m.pos.x,m.pos.y,m.pos.z=bi,ny,bx
m.vel.x,m.vel.y,m.vel.z=sins(m.faceAngle.y)*m.forwardVel,0,coss(m.faceAngle.y)*m.forwardVel
if OF.util.binding("resolve_and_return_wall_collisions")~=nil then
resolve_and_return_wall_collisions(m.pos,50,50)end
if ab~=nil then
ab.pos.x,ab.pos.y,ab.pos.z=m.pos.x,m.pos.y,m.pos.z
ab.angle.x,ab.angle.y,ab.angle.z=0,m.faceAngle.y or 0,0
end
return false
end
G.gliderOn={}G.gliders={}G.risersL={}G.risersR={}G.handSeen={}
function G.glide_target(aJ)if aJ>0.3 then return G.GLIDE_DIVE_SPEED,G.GLIDE_DIVE_SINK end
if aJ<-0.3 then return G.GLIDE_FLOAT_SPEED,G.GLIDE_FLOAT_SINK end
return G.GLIDE_SPEED,G.GLIDE_SINK
end
function G.glide_open(m)if G.ACT_GLIDE==nil then return false end
set_mario_action(m,G.ACT_GLIDE,0)m.forwardVel=math.max(m.forwardVel or 0,G.GLIDE_FLOAT_SPEED)sound("SOUND_ACTION_FLYING_FAST",m)return true
end
function G.act_glide(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
if t<=G.GLIDE_OPEN then aP(m,G.GLIDE_OPEN_CLIP,t-1)else aP(m,G.GLIDE_CLIP,(t-G.GLIDE_OPEN-1)%G.GLIDE_LOOP)end
local aK=R(m)if m.playerIndex~=0 then
O(m)if aK~=nil then aK.angle.z=ax(m.faceAngle.z or 0)end
return false
end
local input=m.input or 0
if t>4 and(OF.util.has_flag(input,INPUT_A_PRESSED or 0x0002)or OF.util.has_flag(input,INPUT_Z_PRESSED or 0x2000))then
m.faceAngle.z=0
return set_mario_action(m,ACT_FREEFALL,0)end
local aZ=ap((m.intendedMag or 0)/32,0,1)
local a_=ax((m.intendedYaw or 0)-(m.faceAngle.y or 0))
local aX,aR=aZ*coss(a_),aZ*sins(a_)
local az,aH=G.glide_target(aX)m.forwardVel=N(m.forwardVel or 0,az,G.GLIDE_ACCEL)
local turn=ap(aR*G.GLIDE_TURN*1.3,-G.GLIDE_TURN,G.GLIDE_TURN)m.faceAngle.y=ao((m.faceAngle.y or 0)+turn)m.faceAngle.z=N(ax(m.faceAngle.z or 0),-aR*G.GLIDE_BANK,0x180)
local av=aH
if(m.vel.y or 0)<av then av=math.min(av,(m.vel.y or 0)+6)end
m.vel.y=N(m.vel.y or 0,av,3)m.vel.x=m.forwardVel*sins(m.faceAngle.y)m.vel.z=m.forwardVel*coss(m.faceAngle.y)
local step=perform_air_step(m,0)if aK~=nil then aK.angle.z=ax(m.faceAngle.z or 0)end
if t%30==0 then sound("SOUND_ENV_WIND2",m)end
if step==AIR_STEP_LANDED then
m.faceAngle.z=0
return set_mario_action(m,(m.forwardVel or 0)>16 and ACT_WALKING or ACT_FREEFALL_LAND,0)elseif step==AIR_STEP_HIT_WALL then
m.faceAngle.z=0
m.forwardVel=-8
return set_mario_action(m,ACT_BACKWARD_AIR_KB,0)elseif step==AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall~=nil then
m.faceAngle.z=0
lava_boost_on_wall(m)end
return false
end
function G.glide_gravity(m)end
G.wasAction=nil
function G.glider_body_frame(m)if m==nil then return false end
local a=m.action or 0
local was=G.wasAction
G.wasAction=a
if G.OURS[a]then return true end
if not OF.util.has_flag(a,ACT_FLAG_AIR or 0x800)then return true end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x0002)and was==a
and m.heldObj==nil and(m.health or 0x880)>=0x100
and not OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)and not OF.util.has_flag(a,ACT_FLAG_SWIMMING_OR_FLYING or 0)then
return G.glide_open(m)end
return true
end
function G.glider_off()
local m=gMarioStates[0]if m~=nil and m.action==G.ACT_GLIDE then
m.faceAngle.z=0
set_mario_action(m,ACT_FREEFALL,0)end
return true
end
function G.glider_look()
local p=OF.powerups
if p==nil or type(p.carrying)~="function"then return end
for aY=0,(MAX_PLAYERS or 16)-1 do
local a7=gNetworkPlayers~=nil and gNetworkPlayers[aY]or nil
local has
if aY==0 then
has=type(p.carries)=="function"and p.carries("glider")==true
else
has=a7~=nil and a7.connected and p.carrying(a7.globalIndex,"glider")==true
end
local K=OF.kit
local a8=K~=nil and type(K.stands_down)=="function"and K.stands_down(aY)==true
G.gliderOn[aY]=(has and not a8)or nil
end
end
local function ad(list,bj,kind,model,x,y,z)
local K=OF.kit
local o=list[bj]if not K.fx_kept(o,kind)then
o=K.spawn_fx(kind,model,x,y,z)list[bj]=o
if o==nil then return nil end
end
local bk=K.live[o]if bk~=nil then bk.idle=0 end
return o
end
local function put(o,x,y,z,yaw,aL,aS)o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,aL,aS
local am=o.header.gfx
am.pos.x,am.pos.y,am.pos.z=x,y,z
am.angle.x,am.angle.y,am.angle.z=aL,yaw,aS
end
local function al(list,bl)
local K=OF.kit
local aw=list[bl]if aw~=nil and OF.util.alive(aw)and K~=nil and K.live[aw]~=nil then K.remove(aw)end
list[bl]=nil
end
local ag,ah={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.hands_of(m,bn)
local aM=R(m)if aM==nil or type(get_mario_anim_part_pos)~="function"or MARIO_ANIM_PART_LEFT_HAND==nil
or MARIO_ANIM_PART_RIGHT_HAND==nil then
return nil
end
local px,py,pz=aM.pos.x,aM.pos.y,aM.pos.z
local J=G.handSeen[bn]
local ok=J~=nil and get_mario_anim_part_pos(m,MARIO_ANIM_PART_LEFT_HAND,ag)and get_mario_anim_part_pos(m,MARIO_ANIM_PART_RIGHT_HAND,ah)
local a9,ly,lz,rx,ry,rz
if ok then
local dx,dy,dz=px-J[1],py-J[2],pz-J[3]a9,ly,lz=ag.x+dx,ag.y+dy,ag.z+dz
rx,ry,rz=ah.x+dx,ah.y+dy,ah.z+dz
local a0=400*400
if(a9-px)^2+(ly-py)^2+(lz-pz)^2>a0 or(rx-px)^2+(ry-py)^2+(rz-pz)^2>a0 then
ok=false
end
end
J=J or{}J[1],J[2],J[3]=px,py,pz
G.handSeen[bn]=J
if not ok then return nil end
return a9,ly,lz,rx,ry,rz
end
function G.riser_frame(bz,bA,bB,bC,bD,bE,yaw,ai)
local ux,uy,uz=bz-bC,bA-bD,bB-bE
local aA=math.sqrt(ux*ux+uy*uy+uz*uz)if aA<0.01 then return 0,0,0,0.01 end
ux,uy,uz=ux/aA,uy/aA,uz/aA
local ba,bb,bd=sins(yaw or 0),0,coss(yaw or 0)if ai~=nil then ba,bb,bd=ai[1],ai[2],ai[3]end
local d=ba*ux+bb*uy+bd*uz
local wx,wy,wz=ba-d*ux,bb-d*uy,bd-d*uz
local wl=math.sqrt(wx*wx+wy*wy+wz*wz)if wl<0.01 then wx,wy,wz,wl=0,0,1,1 end
local K=OF.kit
local y2,p2,r2=0,0,0
if K~=nil and type(K.frame_angles)=="function"then
y2,p2,r2=K.frame_angles(wx/wl,wy/wl,wz/wl,ux,uy,uz)end
return y2,p2,r2,aA/G.RISER_UNIT
end
function G.riser_top(x,y,z,yaw,aT,bF,bG,bf)
local bg,py=bf*G.RISER_OUT*bF,G.RISER_TOP*bG
local cy,a1,cz,sz=coss(yaw),sins(yaw),coss(aT),sins(aT)return x+bg*cy*cz-py*cy*sz,y+bg*sz+py*cz,z-bg*a1*cz+py*a1*sz
end
function G.lean_top(bH,x,y,z,bI,bJ,bK)
local dx,dy,dz=OF.util.lean_vec(bH,bI-x,bJ-y,bK-z)return x+dx,y+dy,z+dz
end
function G.glider_place(m,X)
local K=OF.kit
if m.action~=G.ACT_GLIDE or not ay(X)or K==nil or type(K.spawn_fx)~="function"then
al(G.gliders,X)al(G.risersL,X)al(G.risersR,X)G.handSeen[X]=nil
return
end
local x,y,z=OF.util.lean_point(X,m.pos.x,m.pos.y+G.GLIDE_UP,m.pos.z)
local lx,bo,bp,bq,br,bs=G.hands_of(m,X)if lx~=nil then
x,y,z=(lx+bq)*0.5,(bo+br)*0.5,(bp+bs)*0.5
elseif K.move~=nil and type(K.move.fists_of)=="function"then
x,y,z=K.move.fists_of(m,X)end
local o=ad(G.gliders,X,G.KIND_GLIDER,G.GLIDE_MODEL,x,y,z)if o==nil then return end
local t=m.actionTimer or 0
local open=ap(t/G.GLIDE_OPEN,0.15,1)
local yaw,aU=ao(m.faceAngle.y or 0),ao(m.faceAngle.z or 0)
local sx,sy=open,0.4+0.6*open
local wp,bL,wr=OF.util.lean_angles(X,0,yaw,aU)put(o,x,y,z,bL,wp,wr)P(o,sx,sy,1)if lx==nil then
al(G.risersL,X)al(G.risersR,X)return
end
for aI=-1,1,2 do
local list=aI>0 and G.risersL or G.risersR
local fx,fy,fz=lx,bo,bp
if aI<0 then fx,fy,fz=bq,br,bs end
local tx,ty,tz=G.riser_top(x,y,z,yaw,aU,sx,sy,aI)tx,ty,tz=G.lean_top(X,x,y,z,tx,ty,tz)
local r=ad(list,X,G.KIND_RISER,G.RISER_MODEL,tx,ty,tz)if r~=nil then
local bt,bu,bw,scale=G.riser_frame(tx,ty,tz,fx,fy,fz,yaw,{OF.util.lean_vec(X,sins(yaw),0,coss(yaw))})put(r,tx,ty,tz,bt,bu,bw)P(r,1,scale,1)end
end
end
G.clock=0
G.seen={}
function G.watch(m)
local li=m.playerIndex or 0
local aB,was=m.action,G.seen[li]if aB~=was then
G.seen[li]=aB
if was==G.ACT_GLIDE then
aQ(m)
local a2=R(m)if a2~=nil then a2.angle.z=0 end
end
end
if G.gliderOn[li]or G.gliders[li]~=nil then G.glider_place(m,li)end
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil then return end
if(m.playerIndex or 0)==0 then
G.clock=G.clock+1
if G.clock%G.GLIDE_LOOK==0 then G.glider_look()end
if U("ceilgrip")and G.may_grab(m)then G.grab(m)end
end
G.watch(m)end)hook_event(HOOK_ON_LEVEL_INIT,function()G.gliders,G.seen={},{}G.risersL,G.risersR,G.handSeen={},{},{}end)if G.ACT_CEIL_HANG~=nil then
at_load("hook_mario_action",G.ACT_CEIL_HANG,{every_frame=G.act_ceil_hang})end
if G.ACT_CEIL_MOVE~=nil then
at_load("hook_mario_action",G.ACT_CEIL_MOVE,{every_frame=G.act_ceil_move})end
if G.ACT_GLIDE~=nil then
at_load("hook_mario_action",G.ACT_GLIDE,{every_frame=G.act_glide,gravity=G.glide_gravity})end
OF.kit=OF.kit or{}
OF.kit.FX_EXTRA=OF.kit.FX_EXTRA or{}
local function aC(o,st)st.idle=(st.idle or 0)+1
return st.idle<=2
end
OF.kit.FX_EXTRA[G.KIND_GLIDER]=aC
OF.kit.FX_EXTRA[G.KIND_RISER]=aC
function G.ready()return G.watch~=nil end
