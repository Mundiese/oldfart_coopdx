OF=OF or{}
OF.kit=OF.kit or{}
local kit=OF.kit
local move=kit.move or{}
kit.move=move
move.CAPE_TAKEOFF=32
move.CAPE_METER=28
move.CAPE_METER_RUN=30
move.CAPE_METER_DRAIN=0.5
move.CAPE_CATCH_FRAMES=14
move.CAPE_BANK=0x300
move.CAPE_ROLL=0x1800
move.CAPE_TURN=0x380
move.CAPE_QUAKE_REACH=420
move.CAPE_QUAKE_PUSH,move.CAPE_QUAKE_UP=30,34
move.CAPE_SPIN=9
move.CAPE_SPIN_STEP=0x4000
move.CAPE_SPIN_REACH=140
move.CAPE_SPIN_LOW,move.CAPE_SPIN_HIGH=-20,110
move.CAPE_REFLECT_REACH=140
move.CAPE_PUSH,move.CAPE_PUSH_UP=34,24
move.CAPE_SLAM_REACH=1500
move.CAPE_SLAM_GROUNDED=20
move.CAPE_SLAM_SHAKE=24
move.CAPE_HIT_SAFE=24
move.CAPE_EXTRA_SOUNDS=false
move.CAPE_FLY_CLIP="of_kit_cape_fly"
move.CAPE_SPIN_CLIP="of_kit_cape_spin"
move.CAPE_RISE_CLIP="of_kit_cape_rise"
move.CAPE_DIVE_CLIP="of_kit_cape_dive"
move.CAPE_CATCH_CLIP="of_kit_cape_catch"
move.CAPE_FLOAT_CLIP="of_kit_cape_float"
move.CAPE_QUAKE_CLIP="of_kit_cape_quake"
move.CAPE_QUAKE_FRAMES=20
move.CAPE_TAKEOFF_CLIP,move.CAPE_TAKEOFF_FRAMES="of_kit_cape_takeoff",16
move.CAPE_OPEN_CLIP,move.CAPE_OPEN_FRAMES="of_kit_cape_open",10
move.CAPE_CLIMB_CLIP="of_kit_cape_climb"
move.CAPE_STALL_CLIP="of_kit_cape_stall"
move.CAPE_LOOK=15
move.VAULT_RUN=12
move.VAULT_FRAMES=26
move.VAULT_REACH=400
move.VAULT_RIDE=455
move.VAULT_FROM=0x3555
move.VAULT_TO=-0x0600
move.VAULT_UP=34
move.VAULT_UP_RUN=0.75
move.VAULT_ON=0.95
move.VAULT_SWING=8
move.VAULT_LEN=520
move.VAULT_APPROACH=28
move.VAULT_SPRINT=46
move.VAULT_ACCEL=2.2
move.VAULT_RUN_TURN=0x280
move.VAULT_CARRY_FROM=0x0700
move.VAULT_CARRY_TO=-0x1C00
move.VAULT_FALL=26
move.VAULT_REST=20
move.VAULT_MODEL="of_kit_vaultpole_geo"
move.VAULT_CLIP="of_kit_vault"
move.Y_BIAS=0x10000
move.TORNADO_LEAST=15
move.TORNADO_MOST=150
move.TORNADO_REST=45
move.TORNADO_HOVER=60
move.TORNADO_DRIFT=14
move.TORNADO_SPIN=0x3800
move.TORNADO_REACH=240
move.TORNADO_COINS=700
move.TORNADO_PULL=16
move.TORNADO_LIFT=52
move.TORNADO_HEAVY=0.5
move.TORNADO_CLIP="of_kit_tornado"
kit.KIND_CAPE=40
kit.KIND_VPOLE=41
kit.KIND_VPOLE_FALL=42
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function bits(...)
local cB=0
for _,b in ipairs({...})do cB=cB+(b or 0)end
return cB
end
local function aj(dm)
return math.floor(dm or 0)%0x10000
end
local function az(dn)
return((math.floor(dn or 0)+0x8000)%0x10000)-0x8000
end
local function J(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function T(v,target,step)
if v<target then return math.min(v+step,target)end
if v>target then return math.max(v-step,target)end
return v
end
local function mine()
return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function dp()return OF.powerups end
local function al(m)
return m~=nil and m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
end
local function sound(name,m)
local id=_G[name]
if type(id)~="number"then return end
local o=m~=nil and m.marioObj or nil
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject~=nil then
OF.util.optional("play_sound",nil,id,o.header.gfx.cameraToObject)
end
end
local function aG(m,name)
local id=_G[name]
if m~=nil and type(id)=="number"then
OF.util.optional("play_character_sound",nil,m,id)
end
end
local function ag(ea)
if ea==nil or gNetworkPlayers==nil then return false end
if ea==0 then return true end
local np,me=gNetworkPlayers[ea],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
local function aU(ge)
local e4=gNetworkPlayers~=nil and gNetworkPlayers[ge]or nil
return e4~=nil and e4.globalIndex or nil
end
local function U(m,eb)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,eb or 0)
end
local function a_(m,name,frame)
local A=OF.anim
if A~=nil and type(A.wear)=="function"then return A.wear(m,name,frame)==true end
return false
end
local function aA(m)
local A=OF.anim
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
end
local function am(m,name,frame)
local A=OF.anim
if A~=nil and type(A.mode_wear)=="function"then return A.mode_wear(m,name,frame)==true end
return false
end
local function G(names)
local d_={}
for _,n in ipairs(names)do if type(_G[n])=="number"then d_[_G[n]]=true end end
return d_
end
local function P(gf)
return kit.stands_down~=nil and kit.stands_down(gf)==true
end
local function bG()
local p=dp()
return p~=nil and p.worn~=nil and p.SLOT_FLOWER~=nil and p.worn[p.SLOT_FLOWER]or nil
end
kit.ACT_CAPE_FLY=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,
ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or 0))
kit.ACT_CAPE_SPIN=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,
ACT_FLAG_ATTACKING or 0))
kit.ACT_VAULT=at_load("allocate_shared_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800))
kit.ACT_TORNADO=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x080,ACT_FLAG_AIR or 0x800,
ACT_FLAG_ATTACKING or 0))
kit.ACT_VAULT_RUN=at_load("allocate_shared_action",bits(ACT_GROUP_MOVING or 0x040,ACT_FLAG_MOVING or 0x400))
move.OURS={}
for _,a in ipairs({kit.ACT_CAPE_FLY,kit.ACT_CAPE_SPIN,kit.ACT_VAULT,kit.ACT_TORNADO,kit.ACT_VAULT_RUN})do
if a~=nil then move.OURS[a]=true end
end
function move.free(m,ground)
if m==nil then return false end
if move.OURS[OF.act.of(m)or 0]then return false end
if kit.plus~=nil and type(kit.plus.free)=="function"then return kit.plus.free(m,ground)end
return(m.health or 0x880)>=0x100
end
move.capeWorn=nil
move.capeOn={}
move.capes={}
move.capeModel={}
move.spunAir=false
move.spinSeen={}
move.bumped={}
move.capeMeter=0
move.jumpMeter=0
move.floatLatch=0
move.wasAir=false
move.fly={phase=0,ys=0,idx=2,timer=0,deep=0,clock=0,caught=false}
move.takeoffClock=nil
move.deepSeen={}
move.stageSeen,move.catchAt,move.roll,move.yawSeen={},{},{},{}
move.quakeAt0,move.floatN={},{}
move.openAt={}
move.skidAt={}
move.CAPE_SKID_FRAMES=8
move.SMW_PX=6
move.SMW_TARGET={[0]=1,6,3,1,0}
move.SMW_STEP={[0]=-1,1,1,-1,-1}
move.SMW_ACC={[0]=0,-12,1,3,4,5,6}
move.SMW_CAP={[0]=1,16,48,48,56,56,64}
move.SMW_DEEP={[0]=0,0,0,-8,-8,-8,-12,-16,-56}
move.SMW_RISE_MOST=-56
move.SMW_EVERY,move.SMW_EVERY_DEEP=8,2
move.SMW_TAKEOFF=80
move.SMW_GRAVITY_HELD,move.SMW_GRAVITY,move.SMW_FALL_MOST=3,6,64
move.SMW_FLOAT=16
move.SMW_FLY_X=48
move.SMW_STALL_X=-8
move.SMW_FLY_ACC_AHEAD,move.SMW_FLY_ACC_BRAKE=4,6
move.SMW_FLY_ACCEL=move.SMW_FLY_ACC_AHEAD*4/16*move.SMW_PX
move.CAPE_BRAKE_STEP=move.SMW_FLY_ACC_BRAKE*2/16*move.SMW_PX
move.CAPE_TAP_FRAMES=4
move.CAPE_FLOAT_LATCH=8
move.SMW_PITCH={[0]=0x2400,0x1E00,0x0700,-0x0900,-0x1A00,-0x2C00,-0x3A00}
move.CAPE_PHASE_POSE={
[1]={"of_kit_cape_climb",4},[2]={"of_kit_cape_climb",14},
[3]={"of_kit_cape_fly",0},[4]={"of_kit_cape_fly",20},
[5]={"of_kit_cape_dive",0},[6]={"of_kit_cape_dive",12},
}
move.SMW_BOUNCE,move.SMW_BOUNCE_HELD=-48,-88
move.SMW_QUAKE_PHASE=5
move.CAPE_FLY_SPEED=move.SMW_FLY_X*2/16*move.SMW_PX
move.CAPE_STALL_SPEED=move.SMW_STALL_X*2/16*move.SMW_PX
move.CAPE_FLOAT=-(move.SMW_FLOAT*2/16*move.SMW_PX)
function move.smw_vy(ys)return-ys*2/16*move.SMW_PX end
function move.smw_note_deep(F)
local gg=F.ys>0 and F.ys or 0
local stage=move.SMW_DEEP[math.min(8,math.floor(gg/8))]or 0
if stage<F.deep then F.deep=stage end
end
function move.smw_tick(F,way,e5)
if F.phase>=2 then move.smw_note_deep(F)end
local v0=F.idx
local aN=false
if F.idx~=4 then
v0=3
if F.ys>=0 then
if way==0 then
if F.phase<4 then v0=2 end
else
v0=way>0 and 1 or 0
aN=v0~=F.idx
end
end
end
if not e5 and(aN or F.timer<=0)then v0=4 end
if aN or F.timer<=0 then
if F.phase~=move.SMW_TARGET[v0]then
F.phase=F.phase+move.SMW_STEP[v0]
F.timer=F.deep==move.SMW_RISE_MOST and move.SMW_EVERY_DEEP or move.SMW_EVERY
end
end
F.timer=math.max(0,F.timer-1)
F.idx=v0
if F.phase<=0 then
F.phase=0
return false
end
local v4=F.ys
if v4>=0 then
v4=math.min(v4,move.SMW_CAP[F.phase])
elseif v4<move.SMW_RISE_MOST then
v4=move.SMW_RISE_MOST
end
local cC=F.phase
F.whoosh=false
if F.phase==1 then
if F.deep~=0 and not F.stalled and F.ys>=0 then F.whoosh=true end
if F.deep==0 or F.stalled then
cC=2
else
if F.ys<0 and F.ys<F.deep then F.deep,F.catching=0,false end
if F.ys>=0 and not F.catching then F.caught,F.catching=true,true end
end
end
F.ys=move.SMW_ACC[cC]+v4
return true
end
function move.smw_takeoff_tick(F,cD,e6)
if cD and F.clock>1 then
F.clock=F.clock-1
if F.ys>=move.SMW_RISE_MOST then F.ys=move.SMW_RISE_MOST else F.ys=F.ys+move.SMW_GRAVITY_HELD end
return
end
F.clock=math.max(1,F.clock-1)
F.ys=math.min(move.SMW_FALL_MOST,F.ys+(cD and move.SMW_GRAVITY_HELD or move.SMW_GRAVITY))
if F.ys>=0 and e6 then
F.deep,F.idx,F.timer=0,2,0
move.smw_note_deep(F)
F.phase=1
F.timer=move.SMW_EVERY
end
end
function move.cape_way(b8)
if b8>0.3 then return 1 end
if b8<-0.3 then return-1 end
return 0
end
function move.cape_stick(m)
local c=m~=nil and m.controller or nil
if c==nil then return 0,0 end
local sx,ec=c.stickX or 0,c.stickY or 0
if math.abs(sx)<6 then sx=0 end
if math.abs(ec)<6 then ec=0 end
return J(ec/64,-1,1),J(sx/64,-1,1)
end
function move.cape_takeoff(m)
set_mario_action(m,kit.ACT_CAPE_FLY,0)
m.actionState,m.actionArg=0,0
m.faceAngle.x=move.SMW_PITCH[0]
m.forwardVel=math.max(m.forwardVel or 0,move.CAPE_FLY_SPEED*0.85)
local f=move.fly
f.phase,f.idx,f.timer,f.deep,f.caught,f.whoosh=0,2,0,0,false,false
f.off,f.vySet=0,nil
f.clock=math.max(2,move.takeoffClock or move.SMW_TAKEOFF)
f.ys=math.max(move.SMW_RISE_MOST,-math.floor((m.vel.y or 0)*16/(2*move.SMW_PX)))
move.capeMeter,move.jumpMeter=0,0
if move.CAPE_EXTRA_SOUNDS then
sound("SOUND_ACTION_FLYING_FAST",m)
aG(m,"CHAR_SOUND_YAHOO")
end
return true
end
function move.cape_fly_look(m,t)
local bO=m.playerIndex or 0
local bk=m.actionState or 0
move.stageSeen[bO]=bk
if move.spin_on(bO)then
a_(m,move.CAPE_SPIN_CLIP,move.spin_age(bO))
elseif bk==0 then
a_(m,move.CAPE_TAKEOFF_CLIP,t-1)
else
local cE=move.CAPE_PHASE_POSE[bk]or move.CAPE_PHASE_POSE[3]
a_(m,cE[1],cE[2])
end
local yaw=az(m.faceAngle.y or 0)
local ed=move.yawSeen[bO]or yaw
move.yawSeen[bO]=yaw
local turn=az(yaw-ed)
if math.abs(turn)>0x2000 then turn=0 end
local want=J(-turn*8,-move.CAPE_ROLL,move.CAPE_ROLL)
move.roll[bO]=T(move.roll[bO]or 0,want,0x200)
end
function move.cape_fly_yaw(m)
local e7=m.playerIndex or 0
if move.spin_on(e7)then return move.spin_yaw(m,e7)end
return m.faceAngle.y or 0
end
function move.flying_stomp(m)
local bhv=_G.id_bhvKoopa
if type(bhv)~="number"or type(obj_get_first_with_behavior_id)~="function"then return false end
local p=dp()
local o,best,e8=obj_get_first_with_behavior_id(bhv),nil,200*200
while o~=nil do
local dx,dy,dz=o.oPosX-m.pos.x,o.oPosY-m.pos.y,o.oPosZ-m.pos.z
local e9=dx*dx+dz*dz
if o.activeFlags~=0 and dy<40 and dy>-260 and e9<e8 then best,e8=o,e9 end
o=obj_get_next_with_same_behavior_id(o)
end
if best==nil or p==nil or not p.may_hit_enemy(best)or type(p.puff_away)~="function"then return false end
p.puff_away(best)
return true
end
function move.act_cape_fly(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
move.cape_fly_look(m,t)
local fa=m.playerIndex or 0
local a0=al(m)
local b9=az(m.faceAngle.x or 0)
if m.playerIndex~=0 then
kit.draw_at(m,move.cape_fly_yaw(m))
if a0~=nil then
a0.angle.x=-b9
a0.angle.z=az(move.roll[fa]or 0)
end
return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED or 0x2000)then
m.faceAngle.x,m.actionArg=0,0
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local f=move.fly
local dq,side=move.cape_stick(m)
local way=move.cape_way(dq)
local cF=OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)
if cF then f.off=0 else f.off=(f.off or 0)+1 end
local a1=cF or f.off<=move.CAPE_TAP_FRAMES
local dr=way<0 and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x0002)
if f.vySet~=nil and(m.vel.y or 0)>f.vySet+10 and(m.vel.y or 0)>=20 then
f.ys=a1 and move.SMW_BOUNCE_HELD or move.SMW_BOUNCE
move.flying_stomp(m)
end
if(m.actionState or 0)>0 and f.phase==0 then f.phase,f.ys,f.idx,f.timer,f.deep=m.actionState,0,2,0,0 end
f.stalled=(m.forwardVel or 0)<=0
local bl,over=0,false
for _=1,2 do
if(m.actionState or 0)==0 then
move.smw_takeoff_tick(f,a1,a1)
if f.phase>0 then m.actionState=f.phase end
if not a1 and f.ys>=0 then over=true break end
elseif not move.smw_tick(f,way,a1)then
over=true
break
else
m.actionState=f.phase
end
bl=bl+f.ys
end
if over then
m.faceAngle.x,m.actionArg=0,0
set_mario_action(m,ACT_FREEFALL,0)
return false
end
f.caught=false
if f.whoosh and t%2==0 then sound("SOUND_GENERAL_SWISH_AIR",m)end
local bn=m.actionState or 0
m.faceAngle.x=T(b9,move.SMW_PITCH[bn]or 0,0x500)
local speed=m.forwardVel or 0
if way>0 then
speed=T(speed,move.CAPE_FLY_SPEED,move.SMW_FLY_ACCEL)
elseif dr then
speed=T(speed,move.CAPE_STALL_SPEED,move.CAPE_BRAKE_STEP)
end
m.forwardVel=speed
if OF.hud~=nil and type(OF.hud.prompt)=="function"then OF.hud.prompt("jump",OF.lang.t("Hold to fly"))end
local bank=move.CAPE_BANK*J(math.abs(speed)/64,0.4,1.25)
if not move.spin_on(0)then
m.faceAngle.y=aj(m.faceAngle.y-J(side*bank,-move.CAPE_TURN,move.CAPE_TURN))
end
m.vel.x=speed*sins(m.faceAngle.y)
m.vel.z=speed*coss(m.faceAngle.y)
m.vel.y=move.smw_vy(bl/2)
f.vySet=m.vel.y
local step=perform_air_step(m,0)
if a0~=nil then
a0.angle.x=-az(m.faceAngle.x)
a0.angle.y=move.cape_fly_yaw(m)
a0.angle.z=az(move.roll[fa]or 0)
end
if move.CAPE_EXTRA_SOUNDS and t%24==0 then sound("SOUND_ACTION_FLYING_FAST",m)end
if step==AIR_STEP_LANDED then
m.faceAngle.x,m.actionArg=0,0
f.vySet=nil
if bn>=move.SMW_QUAKE_PHASE then
move.quake(m)
set_mario_action(m,ACT_GROUND_POUND_LAND,0)
elseif bn>=1 and speed>20 then
set_mario_action(m,ACT_DIVE_SLIDE,0)
else
set_mario_action(m,ACT_FREEFALL_LAND,0)
end
elseif step==AIR_STEP_HIT_WALL then
m.forwardVel=0
elseif step==AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall~=nil then
m.faceAngle.x,m.actionArg=0,0
f.vySet=nil
lava_boost_on_wall(m)
end
return false
end
move.CAM_BACK,move.CAM_UP=600,150
move.CAM_EASE=0.15
move.CAM_PITCH_SHARE,move.CAM_ROLL_SHARE=0.4,0.25
move.CAM_LOOK=60
move.CAM_LOOK_TURN=0x280
move.CAM_DIVE_FOV=53
move.CAM_HOLDER="capefly"
move.cam={on=false}
function move.fly_cam_allowed(m)
if m==nil or OF.act.of(m)~=kit.ACT_CAPE_FLY or m.area==nil or m.area.camera==nil then return false end
if gLakituState==nil or gLakituState.pos==nil then return false end
if OF.util.optional("get_first_person_enabled",false)==true then return false end
if OF.util.optional("is_transition_playing",false)==true then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
local C=OF.camera
if C~=nil and(C.on or C.lent~=nil)then return false end
return true
end
function move.fly_cam_release()
local bH=move.cam
if not bH.on then return false end
bH.on,bH.eye,bH.yaw=false,nil,nil
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(move.CAM_HOLDER)end
if bH.mouse then
bH.mouse=false
OF.util.return_setting("hudMouseLock",move.CAM_HOLDER)
end
if bH.lens and OF.util.asks(OF.modifiers,"lens_fov")then OF.modifiers.lens_fov(false,nil,move.CAM_HOLDER)end
bH.lens=false
local s=gLakituState
if s~=nil then s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed,s.roll=0.3,0.3,0.8,0.3,0 end
local m=gMarioStates[0]
if m~=nil and m.area~=nil and m.area.camera~=nil then OF.util.optional("soft_reset_camera",nil,m.area.camera)end
return true
end
function move.fly_cam_look(m)
if OF.util.menu_has_screen()then return 0,0 end
local c=m.controller
local fc=OF.util.asks(OF.camfeel,"sign_x")and OF.camfeel.sign_x()or 1
local fd=OF.util.asks(OF.camfeel,"sign_y")and OF.camfeel.sign_y()or 1
local bP,bQ=0,0
local x,y=c.extStickX or 0,c.extStickY or 0
if math.abs(x)>24 then bP=-x/64 end
if math.abs(y)>24 then bQ=y/64 end
local d=c.buttonDown or 0
if bP==0 then
if(d&L_CBUTTONS)~=0 then bP=bP+1 end
if(d&R_CBUTTONS)~=0 then bP=bP-1 end
end
if bQ==0 then
if(d&U_CBUTTONS)~=0 then bQ=bQ+1 end
if(d&D_CBUTTONS)~=0 then bQ=bQ-1 end
end
local yaw,bo=bP*move.CAM_LOOK_TURN*fc,bQ*move.CAM_LOOK_TURN*0.6*fd
if move.cam.mouse then
local gh=OF.util.optional("djui_hud_get_raw_mouse_x",0)or 0
local my=OF.util.optional("djui_hud_get_raw_mouse_y",0)or 0
yaw,bo=yaw-gh*40*fc,bo-my*40*fd
end
return yaw,bo
end
function move.fly_cam(m)
local R=move.cam
if not move.fly_cam_allowed(m)then
move.fly_cam_release()
return false
end
if not R.on then
R.on=true
if OF.util.asks(OF.util,"lend_free_cam")then OF.util.lend_free_cam(move.CAM_HOLDER)end
local cG=OF.hud
if cG~=nil and type(cG.glyph_set)=="function"and cG.glyph_set()=="kbm"then
R.mouse=OF.util.lend_setting("hudMouseLock",move.CAM_HOLDER,"djui_hud_is_mouse_locked",
"djui_hud_set_mouse_locked",true)and true or false
end
R.yaw,R.pitch,R.lookYaw,R.lookPitch,R.look,R.eye=m.faceAngle.y or 0,0,0,0,0,nil
end
R.yaw=aj(R.yaw+math.floor(az((m.faceAngle.y or 0)-R.yaw)*move.CAM_EASE))
local want=-az(m.faceAngle.x or 0)*move.CAM_PITCH_SHARE
R.pitch=R.pitch+(want-R.pitch)*0.2
local ly,lp=move.fly_cam_look(m)
if ly~=0 or lp~=0 then
R.lookYaw=aj(R.lookYaw+math.floor(ly))
R.lookPitch=J(R.lookPitch+lp,-0x3000,0x3000)
R.look=move.CAM_LOOK
elseif R.look>0 then
R.look=R.look-1
else
R.lookYaw=math.floor(az(R.lookYaw)*0.88)
R.lookPitch=R.lookPitch*0.88
end
local yaw=aj(R.yaw+R.lookYaw)
local up=math.atan(move.CAM_UP,move.CAM_BACK)*0x8000/math.pi
local cH=J(up+R.pitch+R.lookPitch,-0x2C00,0x3400)
local bR=math.sqrt(move.CAM_BACK*move.CAM_BACK+move.CAM_UP*move.CAM_UP)
local fx,fy,fz=m.pos.x,m.pos.y+60,m.pos.z
local cI=bR*coss(cH)
local ex,ey,ez=fx-sins(yaw)*cI,fy+bR*sins(cH),fz-coss(yaw)*cI
if OF.util.binding("collision_find_surface_on_ray")~=nil then
local aO=collision_find_surface_on_ray(fx,fy,fz,ex-fx,ey-fy,ez-fz)
if aO~=nil and aO.surface~=nil and aO.hitPos~=nil then
local gj,gk,gl=aO.hitPos.x,aO.hitPos.y,aO.hitPos.z
local k=math.max(0.08,(math.sqrt((gj-fx)^2+(gk-fy)^2+(gl-fz)^2)-40)/bR)
ex,ey,ez=fx+(ex-fx)*k,fy+(ey-fy)*k,fz+(ez-fz)*k
end
end
local bS=R.eye==nil
if bS then R.eye={ex,ey,ez}end
local e=R.eye
e[1],e[2],e[3]=e[1]+(ex-e[1])*0.5,e[2]+(ey-e[2])*0.5,e[3]+(ez-e[3])*0.5
if bS then e[1],e[2],e[3]=ex,ey,ez end
local s=gLakituState
s.pos.x,s.pos.y,s.pos.z=e[1],e[2],e[3]
s.curPos.x,s.curPos.y,s.curPos.z=e[1],e[2],e[3]
s.goalPos.x,s.goalPos.y,s.goalPos.z=e[1],e[2],e[3]
s.focus.x,s.focus.y,s.focus.z=fx,fy,fz
s.curFocus.x,s.curFocus.y,s.curFocus.z=fx,fy,fz
s.goalFocus.x,s.goalFocus.y,s.goalFocus.z=fx,fy,fz
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
local back=atan2s(e[3]-fz,e[1]-fx)
s.yaw=back
s.roll=math.floor(az(move.roll[0]or 0)*move.CAM_ROLL_SHARE)
local c=m.area.camera
c.pos.x,c.pos.y,c.pos.z=e[1],e[2],e[3]
c.focus.x,c.focus.y,c.focus.z=fx,fy,fz
c.yaw=back
if bS then OF.util.optional("skip_camera_interpolation",nil)end
local dive=(m.actionState or 0)>=5
if dive~=(R.lens or false)and OF.util.asks(OF.modifiers,"lens_fov")then
OF.modifiers.lens_fov(dive,move.CAM_DIVE_FOV,move.CAM_HOLDER)
R.lens=dive
end
return true
end
move.shakeLeft=0
function move.quake(m)
move.shakeLeft=move.CAPE_SLAM_SHAKE
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_GROUND_POUND or 1)
U(m,PARTICLE_MIST_CIRCLE)
sound("SOUND_ACTION_HIT_2",m)
sound("SOUND_OBJ_POUNDING_LOUD",m)
move.quakeAt={m.pos.x,m.pos.y,m.pos.z}
end
function move.shake_frame()
if move.shakeLeft<=0 then return end
move.shakeLeft=move.shakeLeft-1
if move.shakeLeft>0 and move.shakeLeft%8==0 then
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_GROUND_POUND or 1)
end
end
move.CAPE_IMMUNE_NAMES={"id_bhvSmallWhomp","id_bhvWhompKingBoss","id_bhvThwomp","id_bhvThwomp2",
"id_bhvSmallBully","id_bhvBigBully","id_bhvBigBullyWithMinions","id_bhvSmallChillBully",
"id_bhvBigChillBully","id_bhvChuckya","id_bhvKingBobomb","id_bhvBowser","id_bhvEyerokBoss",
"id_bhvEyerokHand","id_bhvWigglerHead","id_bhvWigglerBody","id_bhvBoo","id_bhvGhostHuntBoo",
"id_bhvGhostHuntBigBoo","id_bhvBalconyBigBoo","id_bhvMerryGoRoundBoo","id_bhvMerryGoRoundBigBoo",
"id_bhvBooWithCage","id_bhvCourtyardBooTriplet","id_bhvBooInCastle","id_bhvMadPiano","id_bhvKlepto",
"id_bhvUnagi","id_bhvUnagiSubobject","id_bhvDorrie","id_bhvSpindrift"}
function move.cape_immune(o)
if o==nil or type(obj_has_behavior_id)~="function"then return false end
for _,name in ipairs(move.CAPE_IMMUNE_NAMES)do
local id=_G[name]
if type(id)=="number"and obj_has_behavior_id(o,id)==1 then return true end
end
if OF.util.asks(OF.powerups,"is_boss")and OF.powerups.is_boss(o)then return true end
return false
end
function move.cape_strike(o)
local p=dp()
local word=ATTACK_KICK_OR_TRIP or 2
if p==nil or o==nil or o.activeFlags==0 then return false end
if type(id_bhvBobomb)=="number"and obj_has_behavior_id~=nil and obj_has_behavior_id(o,id_bhvBobomb)==1 then
if(o.oHeldState or 0)~=0 then return false end
o.oInteractStatus=(INT_STATUS_INTERACTED or 0x8000)|(INT_STATUS_WAS_ATTACKED or 0x4000)|word
return true
end
return p.strike(o,word)==true
end
function move.in_spin_box(m,x,z,r,gm,gn)
local s=math.max(0.25,math.abs((al(m)~=nil and al(m).scale.y)or 1))
local ca=move.CAPE_SPIN_REACH*s+(r or 0)
local dx,dz=x-m.pos.x,z-m.pos.z
if dx*dx+dz*dz>ca*ca then return false end
return gn>=m.pos.y+move.CAPE_SPIN_LOW*s and gm<=m.pos.y+move.CAPE_SPIN_HIGH*s
end
local function bI(o)
local r=math.max(tonumber(o.hitboxRadius)or 0,tonumber(o.hurtboxRadius)or 0)
local h=math.max(tonumber(o.hitboxHeight)or 0,tonumber(o.hurtboxHeight)or 0)
local fe=(o.oPosY or 0)-(tonumber(o.hitboxDownOffset)or 0)
if h<=0 then h=60 end
return r,fe,fe+h
end
function move.spin_strike(m,cJ)
local p=dp()
if p==nil or type(p.each_enemy)~="function"then return 0 end
local n=0
p.each_enemy(function(o)
if cJ[o]or not p.may_hit_enemy(o)then return end
local r,gp,gq=bI(o)
if not move.in_spin_box(m,o.oPosX or 0,o.oPosZ or 0,r,gp,gq)then return end
cJ[o]=true
if move.cape_immune(o)then return end
if move.cape_strike(o)then n=n+1 end
end)
return n
end
move.CAPE_BOX_NAMES={"id_bhvExclamationBox","id_bhvBreakableBox"}
function move.spin_boxes(m,cK)
if type(obj_get_first_with_behavior_id)~="function"then return 0 end
local n=0
for _,name in ipairs(move.CAPE_BOX_NAMES)do
local bhv=_G[name]
local o=type(bhv)=="number"and obj_get_first_with_behavior_id(bhv)or nil
while o~=nil do
if not cK[o]and o.activeFlags~=0 then
local r,gr,gs=bI(o)
if move.in_spin_box(m,o.oPosX or 0,o.oPosZ or 0,r,gr,gs)then
cK[o]=true
o.oInteractStatus=(INT_STATUS_INTERACTED or 0x8000)|(INT_STATUS_WAS_ATTACKED or 0x4000)
|(ATTACK_PUNCH or 1)
n=n+1
end
end
o=obj_get_next_with_same_behavior_id(o)
end
end
return n
end
move.CAPE_SHOT_NAMES={"id_bhvSmallPiranhaFlame","id_bhvFlyguyFlame","id_bhvSnufitBalls","id_bhvMrIParticle",
"id_bhvFlameMovingForwardGrowing","id_bhvBlueBowserFlame","id_bhvFlameBouncing"}
function move.destroy_one(o,cL)
if OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0)end
if cL then kit.remove(o)return end
if OF.util.asks(OF.slots,"delete_synced")then OF.slots.delete_synced(o)end
end
function move.destroy_near(m,gt,aP)
local gi=aU(gt)
if gi==nil or m==nil or m.pos==nil then return 0 end
local aD=0
local function near(o)return move.in_spin_box(m,o.oPosX or 0,o.oPosZ or 0,30,(o.oPosY or 0)-30,(o.oPosY or 0)+30)end
local P_=dp()
local bhv=P_~=nil and _G[P_.BALL_BEHAVIOUR or""]or nil
if type(bhv)=="number"and type(obj_get_first_with_behavior_id)=="function"then
local o=obj_get_first_with_behavior_id(bhv)
while o~=nil do
local ff=obj_get_next_with_same_behavior_id(o)
if not aP[o]and o.activeFlags~=0 and(o.oBehParams or 0)~=gi+1 and(o.oBehParams or 0)>0
and near(o)then
aP[o]=true
move.destroy_one(o,false)
aD=aD+1
end
o=ff
end
end
for o,fg in pairs(kit.live or{})do
if fg.lobbed and not fg.done and not aP[o]and o.activeFlags~=0
and tonumber(o.oBehParams2ndByte)~=gi and near(o)then
aP[o]=true
move.destroy_one(o,true)
aD=aD+1
end
end
if type(obj_get_first_with_behavior_id)=="function"then
for _,name in ipairs(move.CAPE_SHOT_NAMES)do
local id=_G[name]
local o=type(id)=="number"and obj_get_first_with_behavior_id(id)or nil
while o~=nil do
local fh=obj_get_next_with_same_behavior_id(o)
if not aP[o]and o.activeFlags~=0 and near(o)and(P_==nil or P_.may_hit_enemy(o))then
aP[o]=true
move.destroy_one(o,false)
aD=aD+1
end
o=fh
end
end
end
return aD
end
move.SPIN_KEY="ofCapeSpin"
move.spinLeft,move.spinQ,move.spinRow={},{},{}
move.spinN=0
function move.spin_on(gu)return(move.spinLeft[gu]or 0)>0 end
function move.spin_age(gv)return move.CAPE_SPIN-(move.spinLeft[gv]or 0)end
function move.spin_yaw(m,fi)
local q=((move.spinQ[fi]or 0)+move.spin_age(fi))%4
return aj((m.faceAngle.y or 0)+0x8000+q*move.CAPE_SPIN_STEP)
end
function move.spin_flips(q0)return(q0 or 0)%4<2 end
local aQ=nil
function move.spin_may(m)
if m==nil or m.heldObj~=nil or m.riddenObj~=nil or(m.health or 0x880)<0x100 then return false end
local a=OF.act.of(m)or 0
if a~=kit.ACT_CAPE_FLY and move.OURS[a]then return false end
if move.CLOTH_LOW[a]then return false end
if aQ==nil then
aQ=G({"ACT_BUBBLED","ACT_FLYING","ACT_FLYING_TRIPLE_JUMP","ACT_SHOT_FROM_CANNON",
"ACT_RIDING_SHELL_GROUND","ACT_RIDING_SHELL_JUMP","ACT_RIDING_SHELL_FALL","ACT_FIRST_PERSON"})
end
if aQ[a]then return false end
if(kit.more~=nil and kit.more.OURS~=nil and kit.more.OURS[a])
or(OF.grips~=nil and OF.grips.OURS~=nil and OF.grips.OURS[a])
or(kit.is_drill~=nil and kit.is_drill(a))or a==kit.ACT_HOVER or a==kit.ACT_ROCK then
return false
end
if OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)or OF.util.has_flag(a,ACT_FLAG_ON_POLE or 0)
or OF.util.has_flag(a,ACT_FLAG_HANGING or 0)or OF.util.has_flag(a,ACT_FLAG_INTANGIBLE or 0)then
return false
end
local group=OF.util.action_group(a)
return group~=OF.util.action_group(ACT_GROUP_CUTSCENE or 0x100)
and group~=OF.util.action_group(ACT_GROUP_AUTOMATIC or 0x140)
end
function move.spin_start(m,ee,q)
move.spinLeft[ee],move.spinQ[ee]=move.CAPE_SPIN,(q or 0)%4
move.caught[ee]={}
sound("SOUND_ACTION_SPIN",m)
end
function move.spin_input(m)
if m==nil or m.playerIndex~=0 or move.capeWorn==nil or not move.capeOn[0]or P(0)then return end
local c=m.controller
if c==nil or kit.b_refused()then return end
local p=dp()
local cb=B_BUTTON or 0x4000
if p~=nil and type(p.use_is_b)=="function"and not p.use_is_b()then cb=p.USE_BUTTON or cb end
if((c.buttonPressed or 0)&cb)==0 then return end
if bG()~=nil or not move.spin_may(m)then return end
c.buttonPressed=c.buttonPressed&~cb
local q=(OF.util.optional("get_global_timer",0)or 0)%4
move.spin_start(m,0,q)
move.spinN=move.spinN%250+1
move.spinRow[0]=move.spinN*4+q
if OF.util.asks(OF.util,"publish_row")then OF.util.publish_row(0,move.SPIN_KEY,move.spinRow[0])end
end
function move.spin_end(m)
if not move.spin_flips(move.spinQ[0])then return false end
local a=OF.act.of(m)or 0
if a==kit.ACT_CAPE_FLY or(OF.util.has_flag(a,ACT_FLAG_AIR or 0)and not OF.util.has_flag(a,ACT_FLAG_SWIMMING or 0))then
m.faceAngle.y=aj((m.faceAngle.y or 0)+0x8000)
m.forwardVel=-(m.forwardVel or 0)
return true
end
if math.abs(m.forwardVel or 0)<1 and(m.intendedMag or 0)<1 then
m.faceAngle.y=aj((m.faceAngle.y or 0)+0x8000)
return true
end
return false
end
function move.spin_frame(m,li)
if li~=0 then
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[li]or nil
local v=row~=nil and tonumber(row[move.SPIN_KEY])or 0
local was=move.spinRow[li]
if v~=was then
move.spinRow[li]=v
if was~=nil and v~=0 and move.capeOn[li]then move.spin_start(m,li,v%4)end
end
end
if not move.spin_on(li)then return end
if OF.act.of(m)~=kit.ACT_CAPE_FLY then am(m,move.CAPE_SPIN_CLIP,move.spin_age(li))end
local d0=al(m)
if d0~=nil then d0.angle.y=move.spin_yaw(m,li)end
if not P(li)and ag(li)then
local bp=move.caught[li]or{}
move.caught[li]=bp
move.spin_strike(m,bp)
move.spin_boxes(m,bp)
move.destroy_near(m,li,bp)
move.meets_me(m,li,move.CAPE_SPIN_REACH,move.CAPE_PUSH,move.CAPE_PUSH_UP)
end
move.spinLeft[li]=move.spinLeft[li]-1
if move.spinLeft[li]<=0 then
move.spinLeft[li]=nil
if li==0 then move.spin_end(m)end
if OF.act.of(m)~=kit.ACT_CAPE_FLY then aA(m)end
end
end
function move.start_spin(m)
if m==nil then return false end
move.spin_start(m,m.playerIndex or 0,(OF.util.optional("get_global_timer",0)or 0)%4)
return true
end
function move.act_cape_spin(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
if m.playerIndex~=0 then
kit.draw_at(m,aj((m.faceAngle.y or 0)+t*move.CAPE_SPIN_STEP))
return false
end
set_mario_action(m,OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)and(m.actionArg or 0)==1
and ACT_FREEFALL or ACT_IDLE,0)
return false
end
function move.spin_gravity(m)
if m==nil then return end
m.vel.y=math.max((m.vel.y or 0)-4,-75)
end
function kit.cape_body_frame(m)
if m==nil then return false end
if move.capeWorn==nil then
move.capeWorn=true
sound("SOUND_GENERAL_COIN_SPURT",m)
U(m,PARTICLE_SPARKLES)
end
local a=OF.act.of(m)or 0
local bJ=OF.util.has_flag(a,ACT_FLAG_AIR or 0)
if not bJ then
move.spunAir=false
if(m.forwardVel or 0)>=move.CAPE_METER_RUN and OF.util.has_flag(a,ACT_FLAG_MOVING or 0x400)then
move.capeMeter=math.min(move.CAPE_METER,move.capeMeter+1)
else
move.capeMeter=math.max(0,move.capeMeter-move.CAPE_METER_DRAIN)
end
elseif not move.wasAir then
move.jumpMeter=move.capeMeter
move.takeoffClock=move.capeMeter>=move.CAPE_METER and move.SMW_TAKEOFF or nil
elseif move.takeoffClock~=nil then
move.takeoffClock=move.takeoffClock-2
if move.takeoffClock<=1 then move.takeoffClock=nil end
end
move.wasAir=bJ
if move.OURS[a]then return true end
local cc=OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)
if bJ and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED or 0x0002)then
move.floatLatch=move.CAPE_FLOAT_LATCH
elseif move.floatLatch>0 then
move.floatLatch=bJ and move.floatLatch-1 or 0
end
if bJ and(cc or move.floatLatch>0)and move.free(m,false)and m.heldObj==nil then
local jump=cc and(a==ACT_JUMP or a==ACT_DOUBLE_JUMP or a==ACT_TRIPLE_JUMP or a==ACT_LONG_JUMP
or a==ACT_SIDE_FLIP or a==ACT_BACKFLIP)
if jump and move.takeoffClock~=nil and(m.vel.y or 0)<=move.smw_vy(move.SMW_RISE_MOST)
and move.jumpMeter>=move.CAPE_METER and(m.forwardVel or 0)>=move.CAPE_METER_RUN-6
and kit.ACT_CAPE_FLY~=nil then
return move.cape_takeoff(m)
end
if(m.vel.y or 0)<move.CAPE_FLOAT and not OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)then
m.vel.y=move.CAPE_FLOAT
m.peakHeight=m.pos.y
end
end
return true
end
function kit.cape_meter_share()
local m=gMarioStates[0]
if m==nil or move.capeWorn==nil then return nil end
if OF.act.of(m)==kit.ACT_CAPE_FLY and(m.actionState or 0)==0 then
return J((move.fly.clock or 0)/move.SMW_TAKEOFF,0,1)
end
if OF.act.of(m)==kit.ACT_CAPE_FLY then return nil end
local fj=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)
local v=fj and move.jumpMeter or move.capeMeter
if v<=0 then return nil end
return v/move.CAPE_METER
end
function kit.cape_off(ef)
move.capeWorn=nil
move.capeMeter,move.jumpMeter=0,0
move.spinLeft[0]=nil
if not ef then move.capeOn[0]=nil end
local m=gMarioStates[0]
if m~=nil and move.OURS[OF.act.of(m)or 0]and(OF.act.of(m)==kit.ACT_CAPE_FLY or OF.act.of(m)==kit.ACT_CAPE_SPIN)then
m.faceAngle.x=0
set_mario_action(m,ACT_FREEFALL,0)
end
return true
end
function move.cape_look()
local p=dp()
if p==nil or type(p.carrying)~="function"then return end
for cM=0,(MAX_PLAYERS or 16)-1 do
local fk=aU(cM)
local has
if cM==0 then
has=type(p.carries)=="function"and p.carries("cape")==true
else
has=fk~=nil and gNetworkPlayers[cM].connected and p.carrying(fk,"cape")==true
end
local on=has and not P(cM)
move.capeOn[cM]=on or nil
end
end
local function ay(list,fm,kind,model,x,y,z)
local o=list[fm]
if not kit.fx_kept(o,kind)then
o=kit.spawn_fx(kind,model,x,y,z)
list[fm]=o
if o==nil then return nil end
end
local fo=kit.live[o]
if fo~=nil then fo.idle=0 end
return o
end
local function put(o,x,y,z,yaw,cd,cN)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,cd,cN
local ba=o.header.gfx
ba.pos.x,ba.pos.y,ba.pos.z=x,y,z
ba.angle.x,ba.angle.y,ba.angle.z=cd,yaw,cN
end
local function cO(list,fp)
local bq=list[fp]
if bq~=nil and OF.util.alive(bq)and kit.live[bq]~=nil then kit.remove(bq)end
list[fp]=nil
end
move.CLOTH_MODEL="of_kit_capecloth_geo"
move.CLOTH_COLS,move.CLOTH_ROWS=5,6
move.CLOTH_N=30
move.CLOTH_TORSO_MARK=0x4B
move.CLOTH_LIST_MARK=0x4A
move.CLOTH_SPAN=18
move.CLOTH_FLARE=1.5
move.CLOTH_ITER=2
move.CLOTH_FLY_LONG=1.75
move.CLOTH_STALL_LONG=1.35
move.CLOTH_GRAVITY=1.9
move.CLOTH_DAMP=0.93
move.CLOTH_NEAR=1600
move.CLOTH_FIT={
[0]={up=22,back=24,span=22,len=62,chest=2,chestR=23,buttR=21,legR=10},
[1]={up=23,back=22,span=21,len=68,chest=2,chestR=21,buttR=19,legR=9},
[2]={up=19,back=23,span=21,len=48,chest=2,chestR=22,buttR=22,legR=9},
[3]={up=24,back=21,span=20,len=76,chest=2,chestR=19,buttR=17,legR=8},
[4]={up=21,back=36,span=27,len=58,chest=2,chestR=35,buttR=34,legR=12},
}
move.torsoMat,move.torsoAt,move.torsoSeen={},{},{}
move.cloth,move.clothOf,move.clothGfx={},{},{}
move.clothCost={frames=0,ms=0,worst=0}
function move.torso_node(bT,ce)
if bT==nil or ce>12 then return nil end
local first,at=bT,bT
while at~=nil do
if at.type==GRAPH_NODE_TYPE_ROTATION then
local child=at.children
if child~=nil and child.type==GRAPH_NODE_TYPE_ANIMATED_PART then return child end
end
if at.children~=nil then
local found=move.torso_node(at.children,ce+1)
if found~=nil then return found end
end
at=at.next
if at==nil or at==first then break end
end
return nil
end
function move.mark_torso(m)
local o=m.marioObj
local shared=o~=nil and o.header.gfx.sharedChild or nil
local br=shared~=nil and move.torso_node(shared,0)or nil
if br==nil then return false end
local H=OF.hats
if H~=nil and type(H.node_key)=="function"then move.torsoSeen[H.node_key(br)]=get_global_timer()end
if br.hookProcess==0 then br.hookProcess=move.CLOTH_TORSO_MARK end
return true
end
function move.on_torso(bU,index)
if bU==nil then return end
local byte=bU.hookProcess
if byte~=move.CLOTH_TORSO_MARK then
if OF.ragdoll==nil or byte~=OF.ragdoll.MARK or OF.hats==nil then return end
local cP=move.torsoSeen[OF.hats.node_key(bU)]
if cP==nil or cP<get_global_timer()-1 then return end
end
local d1=geo_get_current_object~=nil and geo_get_current_object()or nil
if d1~=nil and d1.oBehParams==0x484F5244 then return end
local m=geo_get_mario_state()
if m==nil or OF.util.flag(m.marioBodyState.mirrorMario)==1 then return end
local H=OF.hats
local bb=H~=nil and type(H.camera_inverse)=="function"and H.camera_inverse()or nil
if bb==nil then return end
local eg=m.playerIndex
local out=move.torsoMat[eg]or gMat4Zero()
mtxf_mul(out,gMatStack[index],bb)
if type(H.unscale)=="function"then H.unscale(out)end
move.torsoMat[eg]=out
move.torsoAt[eg]=get_global_timer()
end
local function ao(x,y,z)
local l=math.sqrt(x*x+y*y+z*z)
if l<1e-6 then return nil end
return x/l,y/l,z/l,l
end
local bV={}
function move.cloth_frame(m,fq,bd,now)
local F=bV
local aC=move.torsoMat[fq]
local ux,uy,uz,a2,bs,bt,s,dt,du,dv
if aC~=nil and move.torsoAt[fq]==now then
local l
ux,uy,uz=ao(aC.m00,aC.m01,aC.m02)
a2,bs,bt,l=ao(aC.m10,aC.m11,aC.m12)
if ux==nil or a2==nil or l<1e-4 then return nil end
dt,du,dv=aC.m30,aC.m31,aC.m32
else
if type(kit.pack_frame)~="function"or type(get_mario_anim_part_pos)~="function"then return nil end
local _x,_y,_z,gw,fs,gd,sc,f,u=kit.pack_frame(m)
if f==nil or u==nil then return nil end
move.partPos=move.partPos or gVec3fZero()
local p=move.partPos
if not get_mario_anim_part_pos(m,MARIO_ANIM_PART_TORSO,p)then return nil end
ux,uy,uz,a2,bs,bt=u[1],u[2],u[3],f[1],f[2],f[3]
dt,du,dv=p.x,p.y,p.z
end
s=math.abs(m.marioObj.header.gfx.scale.y or 1)
if s<0.01 then return nil end
local d=a2*ux+bs*uy+bt*uz
a2,bs,bt=ao(a2-ux*d,bs-uy*d,bt-uz*d)
if a2==nil then return nil end
F.rx,F.ry,F.rz=uy*bt-uz*bs,uz*a2-ux*bt,ux*bs-uy*a2
F.ux,F.uy,F.uz,F.fx,F.fy,F.fz,F.s=ux,uy,uz,a2,bs,bt,s
F.tx,F.ty,F.tz=dt,du,dv
F.ox=dt+(ux*bd.up-a2*bd.back)*s
F.oy=du+(uy*bd.up-bs*bd.back)*s
F.oz=dv+(uz*bd.up-bt*bd.back)*s
return F
end
local function bK(F,ft,k)
local u=k/(move.CLOTH_COLS-1)*2-1
local x=u*ft.span*F.s
local z=(u*u)*5*F.s
return F.ox+F.rx*x+F.fx*z,F.oy+F.ry*x+F.fy*z,F.oz+F.rz*x+F.fz*z
end
function move.cloth_reset(C,F,cQ)
local bW=move.CLOTH_COLS
local cR=cQ.len/(move.CLOTH_ROWS-1)*F.s
for k=0,bW-1 do
local x,y,z=bK(F,cQ,k)
local cS=(k/(bW-1)*2-1)*cQ.span*F.s
for r=0,move.CLOTH_ROWS-1 do
local i=r*bW+k+1
local w=cS*(move.CLOTH_FLARE-1)*r/(move.CLOTH_ROWS-1)
C.px[i]=x-F.ux*cR*r+F.rx*w-F.fx*r*1.5
C.py[i]=y-F.uy*cR*r+F.ry*w-F.fy*r*1.5
C.pz[i]=z-F.uz*cR*r+F.rz*w-F.fz*r*1.5
C.qx[i],C.qy[i],C.qz[i]=C.px[i],C.py[i],C.pz[i]
C.fy[i]=-11000
end
end
C.lx,C.ly,C.lz=F.ox,F.oy,F.oz
end
function move.cloth_new()
return{px={},py={},pz={},qx={},qy={},qz={},fy={},at=nil,ct=nil}
end
local cq={}
move.CLOTH_LYING=G({"ACT_SLEEPING","ACT_START_SLEEPING","ACT_WAKING_UP"})
move.CLOTH_LOW=G({"ACT_CROUCHING","ACT_START_CROUCHING","ACT_STOP_CROUCHING","ACT_START_CRAWLING",
"ACT_CRAWLING","ACT_STOP_CRAWLING","ACT_CROUCH_SLIDE"})
move.CLOTH_HANG=G({"ACT_LEDGE_GRAB","ACT_LEDGE_CLIMB_SLOW_1","ACT_LEDGE_CLIMB_SLOW_2",
"ACT_LEDGE_CLIMB_DOWN","ACT_LEDGE_CLIMB_FAST","ACT_START_HANGING","ACT_HANGING","ACT_HANG_MOVING"})
move.CLOTH_POLE=G({"ACT_HOLDING_POLE","ACT_GRAB_POLE_SLOW","ACT_GRAB_POLE_FAST","ACT_CLIMBING_POLE",
"ACT_TOP_OF_POLE_TRANSITION","ACT_TOP_OF_POLE"})
move.CLOTH_SIT=G({"ACT_STAR_DANCE_EXIT","ACT_STAR_DANCE_NO_EXIT","ACT_STAR_DANCE_WATER",
"ACT_READING_AUTOMATIC_DIALOG","ACT_READING_NPC_DIALOG","ACT_READING_SIGN","ACT_WAITING_FOR_DIALOG",
"ACT_IN_QUICKSAND","ACT_SHIVERING","ACT_COUGHING","ACT_PANTING"})
move.CLOTH_SKID=G({"ACT_TURNING_AROUND","ACT_FINISH_TURNING_AROUND","ACT_SIDE_FLIP_LAND_STOP",
"ACT_HOLD_DECELERATING","ACT_BRAKING","ACT_BRAKING_STOP"})
move.CLOTH_SLIDE=G({"ACT_BUTT_SLIDE","ACT_STOMACH_SLIDE","ACT_DIVE_SLIDE","ACT_HOLD_BUTT_SLIDE",
"ACT_HOLD_STOMACH_SLIDE","ACT_SLIDE_KICK","ACT_SLIDE_KICK_SLIDE","ACT_BUTT_SLIDE_AIR",
"ACT_HOLD_BUTT_SLIDE_AIR","ACT_STOMACH_SLIDE_STOP","ACT_BUTT_SLIDE_STOP"})
move.CLOTH_STREAM=G({"ACT_DIVE","ACT_FLYING","ACT_SHOT_FROM_CANNON","ACT_FLYING_TRIPLE_JUMP",
"ACT_LONG_JUMP"})
move.CLOTH_SWING=G({"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_WALL_KICK_AIR",
"ACT_THROWING","ACT_AIR_THROW","ACT_HEAVY_THROW"})
move.CLOTH_WHIRL=G({"ACT_HOLDING_BOWSER","ACT_TWIRLING","ACT_RELEASING_BOWSER"})
move.CLOTH_BURN=G({"ACT_BURNING_JUMP","ACT_BURNING_FALL","ACT_BURNING_GROUND","ACT_LAVA_BOOST"})
move.SMW_CAPE_IMAGE={[0]=10,8,6,4,3,2,1,1}
function move.flutter_period(speed)
local fu=math.abs(speed or 0)/(2/16*move.SMW_PX)
local i=math.min(7,math.floor(fu/8))
return math.max(1,math.ceil(move.SMW_CAPE_IMAGE[i]/2))
end
move.CLOTH_FLY_AIM={
[0]={0.6,0.35,0.6},{0.35,0.35,0.8},{0.6,0.35,0.5},{0.9,0.3,0.15},
{0.9,0.45,0.05},{0.8,0.6,-0.05},{0.6,0.85,-0.15},
}
move.CLOTH_FLY_K,move.CLOTH_FLY_RIPPLE=0.5,0.25
move.CLOTH_SWIM_AIM={0.9,0.3,0.05}
move.CLOTH_SWIM_K,move.CLOTH_SWIM_G=0.2,0.15
move.CLOTH_OFF_BACK=0.5
move.CLOTH_SPIN_LAG=0.65
move.CLOTH_SPIN_K,move.CLOTH_SPIN_DAMP=0.85,0.35
move.CLOTH_SPIN_DIP,move.CLOTH_SPIN_SPREAD,move.CLOTH_SPIN_LONG=-0.5,1.6,1.3
move.CLOTH_SKIRT_AT,move.CLOTH_SKIRT=0.55,1.45
move.CLOTH_AIM_EASE=0.35
move.CLOTH_SWING_FRAMES=6
move.clothAim,move.swingAt={},{}
move.HELD_R_MOST=90
local cT=G({"ACT_DEATH_ON_BACK","ACT_DEATH_ON_STOMACH","ACT_STANDING_DEATH","ACT_QUICKSAND_DEATH",
"ACT_DROWNING","ACT_WATER_DEATH","ACT_ELECTROCUTION","ACT_SUFFOCATION","ACT_DEATH_EXIT",
"ACT_DEATH_EXIT_LAND","ACT_UNUSED_DEATH_EXIT","ACT_FALLING_DEATH_EXIT","ACT_SPECIAL_DEATH_EXIT",
"ACT_EATEN_BY_BUBBA","ACT_SQUISHED"})
move.CLOTH_DEATH=cT
local function aR(M,fv,hd,he,hf,F,a)
local x=-F.ux*a[1]-F.fx*a[2]
local y=-F.uy*a[1]-F.fy*a[2]-a[3]
local z=-F.uz*a[1]-F.fz*a[2]
local nx,ny,nz=ao(x,y,z)
if nx==nil then nx,ny,nz=0,-1,0 end
local A=move.clothAim[fv]
if A==nil then
A={nx,ny,nz}
move.clothAim[fv]=A
else
local e=move.CLOTH_AIM_EASE
A[1],A[2],A[3]=A[1]+(nx-A[1])*e,A[2]+(ny-A[2])*e,A[3]+(nz-A[3])*e
end
M.dx,M.dy,M.dz=A[1],A[2],A[3]
end
function move.cloth_mode(m,bX,F)
local M=cq
local a=OF.act.of(m)or 0
local vx,vy,vz=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local speed=math.sqrt(vx*vx+vz*vz)
M.g,M.damp,M.k,M.ripple,M.spin,M.butt,M.pole=move.CLOTH_GRAVITY,move.CLOTH_DAMP,0,0,false,1,nil
M.long,M.bend,M.flap,M.period,M.spread,M.iter,M.hands,M.held=1,0.3,0.85,nil,1,move.CLOTH_ITER,
false,nil
M.bare,M.skirt=false,false
local aW=false
local cU,cV=-sins(m.faceAngle.y or 0),-coss(m.faceAngle.y or 0)
local back=J(speed/40,0,1.2)
M.dx,M.dy,M.dz=cU*back,-1,cV*back
M.k=0.02+0.003*math.min(speed,40)
if speed>1 then
M.ripple,M.period=0.25+math.min(speed,40)/40*0.45,move.flutter_period(speed)
if speed>=30 then M.long,M.dy=1.1,-0.45 end
end
if m.heldObj~=nil then M.held=m.heldObj end
local fw=OF.util.has_flag(a,ACT_FLAG_AIR or 0x800)
local d2=(a&(ACT_FLAG_SWIMMING or 0x2000))~=0
or OF.util.action_group(a)==OF.util.action_group(ACT_GROUP_SUBMERGED or 0x0C0)
if move.spin_on(bX)or move.CLOTH_WHIRL[a]then
local dw,_,eh=ao(-F.fx,0,-F.fz)
if dw==nil then dw,eh=-sins(m.faceAngle.y or 0),-coss(m.faceAngle.y or 0)end
local d3=math.floor(move.CAPE_SPIN_STEP*move.CLOTH_SPIN_LAG)
local c,sn=coss(d3),sins(d3)
M.spin,M.k,M.ripple,M.period=true,move.CLOTH_SPIN_K,0.3,1
M.dx,M.dy,M.dz=dw*c-eh*sn,move.CLOTH_SPIN_DIP,eh*c+dw*sn
M.long,M.spread,M.damp=move.CLOTH_SPIN_LONG,move.CLOTH_SPIN_SPREAD,move.CLOTH_SPIN_DAMP
if d2 then M.g=move.CLOTH_GRAVITY*move.CLOTH_SWIM_G end
elseif a==kit.ACT_CAPE_FLY then
local cf=m.actionState or 0
aR(M,bX,nil,nil,nil,F,move.CLOTH_FLY_AIM[cf]or move.CLOTH_FLY_AIM[3])
aW=true
M.k,M.ripple,M.period,M.damp=move.CLOTH_FLY_K,move.CLOTH_FLY_RIPPLE,2,0.95
M.long,M.g,M.bend=move.CLOTH_FLY_LONG,move.CLOTH_GRAVITY*0.4,0.6
M.hands=cf>=5
if bX==0 then M.iter=3 end
elseif move.CLOTH_STREAM[a]then
aR(M,bX,nil,nil,nil,F,move.CLOTH_FLY_AIM[vy<-20 and 6 or 3])
aW=true
M.k,M.ripple,M.period,M.long,M.g,M.hands=0.4,0.3,2,move.CLOTH_FLY_LONG*0.85,move.CLOTH_GRAVITY*0.5,
true
elseif a==ACT_GROUND_POUND then
if(m.actionState or 0)==0 then
M.dx,M.dy,M.dz,M.k=0,1,0,0.22
else
M.dx,M.dy,M.dz,M.k=0,1,0,0.05
end
elseif a==ACT_GROUND_POUND_LAND and(m.actionTimer or 0)<4 then
M.dx,M.dy,M.dz,M.k,M.ripple,M.period=0,-1,0,0.3,0.8,1
elseif d2 then
aR(M,bX,nil,nil,nil,F,move.CLOTH_SWIM_AIM)
aW=true
M.g,M.damp,M.k=move.CLOTH_GRAVITY*move.CLOTH_SWIM_G,0.85,move.CLOTH_SWIM_K
M.long,M.spread=1.35,1.25
M.ripple,M.period=0.3,move.flutter_period(speed+math.abs(vy))*2
elseif move.CLOTH_DEATH[a]or move.CLOTH_LYING[a]then
M.k,M.ripple=0,0
elseif move.CLOTH_LOW[a]then
M.butt,M.k,M.bend=1.25,0.07,0.08
M.dx,M.dy,M.dz=-F.ux*0.8-F.fx*0.35,-F.uy*0.8-F.fy*0.35-0.3,-F.uz*0.8-F.fz*0.35
if a==ACT_CROUCH_SLIDE and speed>4 then M.ripple,M.period=0.3,move.flutter_period(speed)else M.ripple=0 end
elseif move.CLOTH_SIT[a]then
M.butt,M.k,M.ripple=1.4,0.04,0
M.dx,M.dy,M.dz=-F.fx*0.3,-1,-F.fz*0.3
if a==ACT_SHIVERING then M.ripple,M.period=0.25,2 end
elseif move.CLOTH_HANG[a]then
local ob=move.CLOTH_OFF_BACK
M.dx,M.dy,M.dz,M.k,M.ripple=-F.fx*ob,-1-F.fy*ob,-F.fz*ob,0.14,0
M.spread=1.15
if a==ACT_HANG_MOVING then M.ripple,M.period=0.2,3 end
elseif move.CLOTH_POLE[a]then
local o=m.usedObj
if o~=nil then
M.pole=M.pole or{}
M.pole[1],M.pole[2]=o.oPosX,o.oPosZ
local fB,_,gx=ao(m.pos.x-o.oPosX,0,m.pos.z-o.oPosZ)
if fB~=nil then M.dx,M.dy,M.dz,M.k=fB*0.6,-1,gx*0.6,0.06 end
end
local fC=move.CLOTH_OFF_BACK
M.dx,M.dz,M.k=M.dx-F.fx*fC,M.dz-F.fz*fC,0.14
M.ripple,M.spread=0,1.15
elseif move.CLOTH_SKID[a]then
M.dx,M.dy,M.dz,M.k,M.ripple=F.fx*0.8-F.ux*0.2,0.4,F.fz*0.8-F.uz*0.2,0.2,0
elseif move.CLOTH_SLIDE[a]then
local fD,gy,gz=ao(-vx,-vy,-vz)
if fD~=nil and speed>2 then M.dx,M.dy,M.dz=fD,gy-0.15,gz end
M.k,M.long,M.ripple,M.period=0.12,1.3,0.4,move.flutter_period(speed)
M.butt=1.35
elseif move.CLOTH_BURN[a]then
M.dx,M.dy,M.dz,M.k,M.ripple,M.period=cU*0.5,0.2,cV*0.5,0.08,1.0,1
elseif fw then
M.k,M.period=0.05,2
if vy>0 then
M.dx,M.dy,M.dz,M.ripple=cU*0.6,-1,cV*0.6,0.5
else
M.dx,M.dy,M.dz,M.ripple=cU*0.4,0.6,cV*0.4,1.0
if vy>=move.CAPE_FLOAT-1.5 and vy<=move.CAPE_FLOAT+1.5 then
M.dx,M.dy,M.dz,M.spread,M.k,M.hands=cU*0.3,1,cV*0.3,1.3,0.08,true
end
end
elseif speed<=1 then
M.ripple=0
end
if move.CLOTH_SWING[a]and(m.actionTimer or 0)<move.CLOTH_SWING_FRAMES then
local side=((m.actionArg or 0)%2==0)and 1 or-1
M.dx,M.dy,M.dz=M.dx+F.rx*0.7*side,M.dy+0.2,M.dz+F.rz*0.7*side
M.k=math.max(M.k,0.15)
end
if not aW then move.clothAim[bX]=nil end
if OF.util.asks(OF.util,"on_planet")and OF.util.on_planet()then
M.gx,M.gy,M.gz=OF.util.lean_vec(bX,0,-1,0)
else
M.gx,M.gy,M.gz=0,-1,0
end
return M
end
local aa={}
local ak=nil
local function part(m,id)
if id==nil or type(get_mario_anim_part_pos)~="function"then return nil end
ak=ak or gVec3fZero()
if not get_mario_anim_part_pos(m,id,ak)then return nil end
return ak.x,ak.y,ak.z
end
local function N(n,x,y,z,r)
local s=aa[n]
if s==nil then s={}aa[n]=s end
s[1],s[2],s[3],s[4]=x,y,z,r
return n
end
local dA={0.35,0.7}
local dB={MARIO_ANIM_PART_LEFT_HAND,MARIO_ANIM_PART_RIGHT_HAND}
local ei={{MARIO_ANIM_PART_LEFT_THIGH,MARIO_ANIM_PART_LEFT_LEG},
{MARIO_ANIM_PART_RIGHT_THIGH,MARIO_ANIM_PART_RIGHT_LEG}}
local function aB(m,F,ap,M)
local s=F.s
local n=N(1,F.tx+F.ux*ap.chest*s,F.ty+F.uy*ap.chest*s,F.tz+F.uz*ap.chest*s,
ap.chestR*s)
local cr,by,dC=part(m,MARIO_ANIM_PART_BUTT)
if cr~=nil then
n=N(n+1,cr,by,dC,ap.buttR*s*M.butt)
local fE,fF,fG=aa[1][1],aa[1][2],aa[1][3]
for _,k in ipairs(dA)do
n=N(n+1,fE+(cr-fE)*k,fF+(by-fF)*k,fG+(dC-fG)*k,
(ap.chestR+(ap.buttR*M.butt-ap.chestR)*k)*s)
end
end
for _,side in ipairs(ei)do
local cW,dD,dE=part(m,side[1])
if cW~=nil then
local kx,fH,fI=part(m,side[2])
if kx~=nil then
n=N(n+1,cW+(kx-cW)*0.25,dD+(fH-dD)*0.25,dE+(fI-dE)*0.25,ap.legR*s)
n=N(n+1,cW+(kx-cW)*0.7,dD+(fH-dD)*0.7,dE+(fI-dE)*0.7,ap.legR*s*0.9)
end
end
end
if M.skirt and cr~=nil then
local lx,gA,lz=part(m,MARIO_ANIM_PART_LEFT_LEG)
if lx~=nil then
local ej,ky,kz=lx,gA,lz
local rx,ry,rz=part(m,MARIO_ANIM_PART_RIGHT_LEG)
if rx~=nil then ej,ky,kz=(ej+rx)*0.5,(ky+ry)*0.5,(kz+rz)*0.5 end
local k=move.CLOTH_SKIRT_AT
n=N(n+1,cr+(ej-cr)*k-F.fx*ap.buttR*s*0.3,
by+(ky-by)*k-F.fy*ap.buttR*s*0.3,dC+(kz-dC)*k-F.fz*ap.buttR*s*0.3,
ap.buttR*s*move.CLOTH_SKIRT)
end
end
if M.hands then
for _,id in ipairs(dB)do
local x,y,z=part(m,id)
if x~=nil then n=N(n+1,x,y,z,9*s)end
end
end
local h=M.held
if h~=nil and h.activeFlags~=0 then
local r=J(math.max(tonumber(h.hitboxRadius)or 0,30),20,move.HELD_R_MOST)
local up=(tonumber(h.hitboxHeight)or 60)*0.5-(tonumber(h.hitboxDownOffset)or 0)
n=N(n+1,h.oPosX or 0,(h.oPosY or 0)+up,h.oPosZ or 0,r)
end
return n
end
move.body_spheres,move.bodySpheres=aB,aa
local function aH(C,i,j,rest,dF,dG)
local cs,py,ct=C.px,C.py,C.pz
local dx,dy,dz=cs[j]-cs[i],py[j]-py[i],ct[j]-ct[i]
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<1e-6 then return end
local f=(d-rest)/d*dF
if dG then
f=f*0.5
cs[i],py[i],ct[i]=cs[i]+dx*f,py[i]+dy*f,ct[i]+dz*f
end
cs[j],py[j],ct[j]=cs[j]-dx*f,py[j]-dy*f,ct[j]-dz*f
end
local ab={x=0,y=0,z=0}
function move.cloth_step(C,F,a3,M,t,m,near)
local O,ROWS=move.CLOTH_COLS,move.CLOTH_ROWS
local s=F.s
local bL=a3.len*(M.long or 1)/(ROWS-1)*s
local px,py,pz,qx,qy,qz=C.px,C.py,C.pz,C.qx,C.qy,C.qz
local jx,jy,jz=F.ox-(C.lx or F.ox),F.oy-(C.ly or F.oy),F.oz-(C.lz or F.oz)
if jx*jx+jy*jy+jz*jz>400*400 then move.cloth_reset(C,F,a3)end
C.lx,C.ly,C.lz=F.ox,F.oy,F.oz
for k=0,O-1 do
local i=k+1
px[i],py[i],pz[i]=bK(F,a3,k)
qx[i],qy[i],qz[i]=px[i],py[i],pz[i]
end
local g,bY,kb=M.g,M.damp,M.k
local gB,gC,gD=M.gx*g,M.gy*g,M.gz*g
local d4=M.ripple
local ek=M.period~=nil and math.floor(t/M.period)*(math.pi/2)or t*(M.flap or 0.85)
local gE,gF=F.tx,F.tz
for r=1,ROWS-1 do
local share=r/(ROWS-1)
for k=0,O-1 do
local i=r*O+k+1
local x,y,z=px[i],py[i],pz[i]
local gG,gH,gI=(x-qx[i])*bY,(y-qy[i])*bY,(z-qz[i])*bY
qx[i],qy[i],qz[i]=x,y,z
local cX,cY,cZ=gB,gC,gD
if kb>0 then
local c_=k+1
local dx,dy,dz=M.dx,M.dy,M.dz
if M.spin then
local ox,oz=x-gE,z-gF
local l=math.sqrt(ox*ox+oz*oz)
if l>1e-3 then
local fJ,gJ,gK=ao(dx+ox/l*0.5,dy,dz+oz/l*0.5)
if fJ~=nil then dx,dy,dz=fJ,gJ,gK end
end
end
local bu=r*bL
cX=cX+(px[c_]+dx*bu-x)*kb
cY=cY+(py[c_]+dy*bu-y)*kb
cZ=cZ+(pz[c_]+dz*bu-z)*kb
end
if d4>0 then
local w=math.sin(ek+r*1.1+k*0.45)*d4*share
cX,cY,cZ=cX-F.fx*w,cY-F.fy*w,cZ-F.fz*w
end
px[i],py[i],pz[i]=x+gG+cX,y+gH+cY,z+gI+cZ
end
end
local n=M.bare and 0 or aB(m,F,a3,M)
local W=a3.span*2*s/(O-1)
local dH=move.CLOTH_FLARE*(M.spread or 1)
for _=1,(M.iter or move.CLOTH_ITER)do
for r=0,ROWS-2 do
local w=W*(1+(dH-1)*(r+1)/(ROWS-1))
local c0=math.sqrt(w*w+bL*bL)
for k=0,O-1 do
local i=r*O+k+1
aH(C,i,i+O,bL,1,r>0)
if k<O-1 then
aH(C,i+O,i+O+1,w,1,true)
aH(C,i,i+O+1,c0,0.5,r>0)
aH(C,i+1,i+O,c0,0.5,r>0)
end
if r<ROWS-2 then aH(C,i,i+2*O,bL*2,M.bend or 0.3,r>0)end
end
end
for i=O+1,O*ROWS do
local x,y,z=px[i],py[i],pz[i]
for j=1,n do
local sp=aa[j]
local dx,dy,dz=x-sp[1],y-sp[2],z-sp[3]
local fK=dx*dx+dy*dy+dz*dz
local rr=sp[4]
if fK<rr*rr then
local d=math.sqrt(fK)
if d<1e-4 then dx,dy,dz,d=-F.fx,-F.fy,-F.fz,1 end
local f=rr/d
x,y,z=sp[1]+dx*f,sp[2]+dy*f,sp[3]+dz*f
end
end
if i<=O*3 then
local b=(x-F.ox)*F.fx+(y-F.oy)*F.fy+(z-F.oz)*F.fz
if b>-1*s then
local bZ=b+s
x,y,z=x-F.fx*bZ,y-F.fy*bZ,z-F.fz*bZ
end
end
local a4=M.pole
if a4~=nil then
local dx,dz=x-a4[1],z-a4[2]
local el=dx*dx+dz*dz
local rr=16*s
if el<rr*rr and el>1e-4 then
local f=rr/math.sqrt(el)
x,z=a4[1]+dx*f,a4[2]+dz*f
end
end
px[i],py[i],pz[i]=x,y,z
end
end
if near then
for i=O*2+1,O*ROWS do
if(i+t)%2==0 or C.fy[i]==nil then C.fy[i]=find_floor_height(px[i],py[i]+60,pz[i])end
local dI=C.fy[i]
if dI>-10000 and py[i]<dI+1.5 and py[i]>dI-70 then
py[i]=dI+1.5
qx[i],qz[i]=qx[i]+(px[i]-qx[i])*0.5,qz[i]+(pz[i]-qz[i])*0.5
qy[i]=py[i]
end
end
if type(resolve_and_return_wall_collisions)=="function"then
for i=O*(ROWS-1)+1,O*ROWS do
if(i+t)%3==0 or(m.playerIndex or 0)==0 then
ab.x,ab.y,ab.z=px[i],py[i],pz[i]
if resolve_and_return_wall_collisions(ab,0,8)~=nil then
px[i],py[i],pz[i]=ab.x,ab.y,ab.z
end
end
end
end
end
local eo=(a3.len*(M.long or 1)*s*2.2)^2
local i=O*ROWS
local dx,dy,dz=px[i]-F.ox,py[i]-F.oy,pz[i]-F.oz
if dx*dx+dy*dy+dz*dz>eo or px[i]~=px[i]then move.cloth_reset(C,F,a3)end
end
local cu,cv,cw=0.36,0.82,0.44
move.clothMat={}
function move.cloth_draw(o,C,F,fL,d5,bw)
bw=bw or 255
local aI=o.header.gfx
local wide=fL.span/move.CLOTH_SPAN
local s=F.s
local fM,sy=s*wide,s
local M=move.clothMat
M.m00,M.m01,M.m02=F.rx,F.ry,F.rz
M.m10,M.m11,M.m12=F.ux,F.uy,F.uz
M.m20,M.m21,M.m22=F.fx,F.fy,F.fz
local cg,yaw,ep=OF.hats.angles_from(M)
if cg==nil then return false end
aI.pos.x,aI.pos.y,aI.pos.z=F.ox,F.oy,F.oz
aI.angle.x,aI.angle.y,aI.angle.z=cg,yaw,ep
aI.scale.x,aI.scale.y,aI.scale.z=fM,sy,sy
o.oPosX,o.oPosY,o.oPosZ=F.ox,F.oy,F.oz
if d5==nil then return true end
local a5,ROWS=move.CLOTH_COLS,move.CLOTH_ROWS
local c1,py,c2=C.px,C.py,C.pz
local at=d5
for r=0,ROWS-1 do
for k=0,a5-1 do
local i=r*a5+k+1
local dx,dy,dz=c1[i]-F.ox,py[i]-F.oy,c2[i]-F.oz
at.x=(dx*F.rx+dy*F.ry+dz*F.rz)/fM
at.y=(dx*F.ux+dy*F.uy+dz*F.uz)/sy
at.z=(dx*F.fx+dy*F.fy+dz*F.fz)/sy
local a,b=(k>0)and i-1 or i,(k<a5-1)and i+1 or i
local c,d=(r>0)and i-a5 or i,(r<ROWS-1)and i+a5 or i
local fN,fO,fP=c1[b]-c1[a],py[b]-py[a],c2[b]-c2[a]
local fQ,by,fR=c1[d]-c1[c],py[d]-py[c],c2[d]-c2[c]
local eq,er,es=fO*fR-fP*by,fP*fQ-fN*fR,fN*by-fO*fQ
local l=math.sqrt(eq*eq+er*er+es*es)
local d6=0.7
if l>1e-6 then d6=math.abs(eq*cu+er*cv+es*cw)/l end
local bx=math.floor(150+105*d6)
at.r,at.g,at.b,at.a=bx,bx,bx,bw
at=vtx_get_next_vertex(at)
end
end
return true
end
move.CLOTH_SHAPES={"of_kit_capecloth_shape_cloth","of_kit_capecloth_shape_clothlin"}
move.CLOTH_DRAW="of_kit_capecloth_draw_5"
local function bf(name,length)
local found,have=gfx_get_from_name(name)
if found~=nil and have==length then return found end
if found~=nil and type(gfx_resize)=="function"then gfx_resize(found,length)return found end
return gfx_create(name,length)
end
local function bg(x)
local ok,p=pcall(function()return x._pointer end)
return ok and p or x
end
function move.cloth_lists(c3)
local have=move.clothGfx[c3]
if have~=nil then return have end
for _,fn in ipairs({"gfx_get_from_name","gfx_create","gfx_copy","gfx_get_command","gfx_set_command",
"gfx_get_op","gfx_get_display_list","vtx_get_from_name","vtx_create","vtx_get_next_vertex"})do
if type(_G[fn])~="function"then return nil end
end
local aE,ROWS=move.CLOTH_COLS,move.CLOTH_ROWS
local ch="of_capecloth_v"..c3
local bh=vtx_get_from_name(ch)
if bh==nil then bh=vtx_create(ch,move.CLOTH_N)end
if bh==nil then return nil end
local at=bh
for r=0,ROWS-1 do
for k=0,aE-1 do
at.flag,at.a=0,255
at.tu=math.floor((0.5+k/(aE-1)*63)*32+0.5)
at.tv=math.floor((0.5+r/(ROWS-1)*63)*32+0.5)
at.x,at.y,at.z=0,-r*12,0
at.r,at.g,at.b=220,220,220
at=vtx_get_next_vertex(at)
end
end
local bM={}
for n,name in ipairs(move.CLOTH_SHAPES)do
local src,c4=gfx_get_from_name(name)
if src==nil then return nil end
local ci=bf("of_capecloth_s"..n.."_"..c3,c4)
if ci==nil then return nil end
gfx_copy(ci,src,c4)
local av={}
for r=0,ROWS-2 do
for k=0,aE-2 do
local a,b=r*aE+k,r*aE+k+1
local c,d=b+aE,a+aE
if n==1 then
av[#av+1]={a,b,c}
av[#av+1]={a,c,d}
else
av[#av+1]={a,c,b}
av[#av+1]={a,d,c}
end
end
end
local t=1
for i=0,c4-1 do
local cmd=gfx_get_command(ci,i)
local op=gfx_get_op(cmd)
if op==(G_VTX or 0x01)then
gfx_set_command(cmd,"gsSPVertex(%v, %i, 0)",bh,move.CLOTH_N)
elseif op==(G_TRI2 or 0x06)or op==(G_TRI1 or 0x05)then
local p,q=av[t],av[t+1]
if p==nil then
gfx_set_command(cmd,"gsSPNoOp()")
elseif q==nil then
gfx_set_command(cmd,"gsSP1Triangle(%i, %i, %i, %i)",p[1],p[2],p[3],0)
else
gfx_set_command(cmd,"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",
p[1],p[2],p[3],0,q[1],q[2],q[3],0)
end
t=t+2
end
end
bM[n]={from=bg(src),to=ci}
end
local src,c5=gfx_get_from_name(move.CLOTH_DRAW)
if src==nil then return nil end
local bz=bf("of_capecloth_d"..c3,c5)
if bz==nil then return nil end
gfx_copy(bz,src,c5)
for i=0,c5-1 do
local cmd=gfx_get_command(bz,i)
if gfx_get_op(cmd)==(G_DL or 0xDE)then
local target=gfx_get_display_list(cmd)
local p=target~=nil and bg(target)or nil
for _,c in ipairs(bM)do
if p~=nil and p==c.from then gfx_set_command(cmd,"gsSPDisplayList(%g)",c.to)end
end
end
end
have={vtx=bh,draw=bz}
move.clothGfx[c3]=have
return have
end
function move.cloth_list_of(o)
local fS=move.clothOf[o]
local L=fS~=nil and move.clothGfx[fS]or nil
return L~=nil and L.draw or nil
end
local function bi(b_,cj)
if b_==nil or cj>6 then return nil end
local first,at=b_,b_
while at~=nil do
if at.type==(GRAPH_NODE_TYPE_DISPLAY_LIST or 0x01B)then return at end
local found=bi(at.children,cj+1)
if found~=nil then return found end
at=at.next
if at==nil or at==first then break end
end
return nil
end
function move.hand_list(o)
local S=OF.stretch
if S==nil or type(S.handBy)~="table"then return false end
S.handBy[move.CLOTH_LIST_MARK]=move.cloth_list_of
local bA=bi(o.header.gfx.sharedChild,0)
if bA==nil then return false end
if bA.hookProcess==0 then bA.hookProcess=move.CLOTH_LIST_MARK end
return bA.hookProcess==move.CLOTH_LIST_MARK
end
function move.cloth_hidden(m,et)
if not move.capeOn[et]or not ag(et)or kit.ACT_ROCK==OF.act.of(m)then return true end
local o=m.marioObj
if o==nil or(o.header.gfx.node.flags&(GRAPH_RENDER_INVISIBLE or 0x10))~=0 then return true end
if move.CLOTH_DEATH[OF.act.of(m)or 0]or(m.health or 0x880)<0x100 then return true end
if et==0 and(m.action==ACT_FIRST_PERSON or OF.util.optional("get_first_person_enabled",false)==true)then
return true
end
return false
end
function move.cloth_alpha(m)
local fT=m~=nil and m.marioBodyState~=nil and m.marioBodyState.modelState or 0
if(fT&(MODEL_STATE_ALPHA or 0x100))==0 then return 255 end
local a=fT&0xFF
if a<=0 or a>=255 then return 0x80 end
return a
end
function move.cape_place(m,a6)
if move.cloth_hidden(m,a6)then
cO(move.capes,a6)
move.capeModel[a6]=nil
return
end
local o=ay(move.capes,a6,kit.KIND_CAPE,move.CLOTH_MODEL,m.pos.x,m.pos.y+60,m.pos.z)
if o==nil then return end
if move.clothOf[o]~=a6 then
move.clothOf[o]=a6
move.cloth[a6]=move.cloth[a6]or move.cloth_new()
move.cloth[a6].at=nil
end
move.capeModel[a6]=move.CLOTH_MODEL
if o.hookRender~=1 then o.hookRender=1 end
move.mark_torso(m)
move.cloth_lists(a6)
move.hand_list(o)
end
move.CLOTH_FIT_REF={[0]=44.6,50.6,6.3,94.1,46.7}
move.FIT_REF_LEAST=20
move.FIT_LEAST,move.FIT_MOST=0.55,1.9
move.FIT_SAME=0.12
move.fitRatio,move.fitOf,move.fitSeen={},{},{}
local X={x=0,y=0,z=0}
function move.fit_measure(m,c6,F,gL)
if F==nil or OF.act.of(m)~=ACT_IDLE or type(get_mario_anim_part_pos)~="function"then return nil end
if not get_mario_anim_part_pos(m,MARIO_ANIM_PART_LEFT_FOOT,X)then return nil end
local gM,gN,gO=X.x,X.y,X.z
if not get_mario_anim_part_pos(m,MARIO_ANIM_PART_RIGHT_FOOT,X)then return nil end
local hg,gP,hh=(gM+X.x)*0.5,(gN+X.y)*0.5,(gO+X.z)*0.5
local d=(F.ty-gP)/F.s
move.fitSeen[c6]=d
local c7=move.CLOTH_FIT_REF[gL or 0]or move.CLOTH_FIT_REF[0]
if d<=1 or c7==nil or c7<move.FIT_REF_LEAST then
move.fitRatio[c6]=nil
return nil
end
local r=J(d/c7,move.FIT_LEAST,move.FIT_MOST)
move.fitRatio[c6]=(move.fitRatio[c6]or r)+(r-(move.fitRatio[c6]or r))*0.25
return d
end
local b0={"up","back","span","len","chest","chestR","buttR","legR"}
function move.fit_for(eu,gQ)
local base=move.CLOTH_FIT[gQ or 0]or move.CLOTH_FIT[0]
local r=move.fitRatio[eu]or 1
if math.abs(r-1)<move.FIT_SAME then return base end
r=math.floor(r*20+0.5)/20
local have=move.fitOf[eu]
if have~=nil and have.r==r and have.base==base then return have end
have={r=r,base=base}
for _,k in ipairs(b0)do have[k]=base[k]*r end
move.fitOf[eu]=have
return have
end
move.CLOTH_FAR=4000
function move.cloth_render(o)
local aJ=move.clothOf[o]
if aJ==nil or move.capes[aJ]~=o then return end
local m=gMarioStates[aJ]
if m==nil or m.marioObj==nil then return end
local cx=kit.char_of(aJ)
local aK=move.fit_for(aJ,cx)
local now=get_global_timer()
local F=move.cloth_frame(m,aJ,aK,now)
if F==nil then return end
local C=move.cloth[aJ]
if C==nil then return end
local L=move.clothGfx[aJ]
local dJ=move.cloth_alpha(m)
if C.at~=now then
local t0=clock_elapsed_f64~=nil and clock_elapsed_f64()or nil
if(now+aJ)%8==0 then move.fit_measure(m,aJ,F,cx)end
if C.at==nil or now-C.at>3 or C.ct~=cx or C.fit~=aK
or(C.s~=nil and math.abs(F.s-C.s)>C.s*0.15)then
if C.ct~=nil and C.ct~=cx then move.fitRatio[aJ],move.fitOf[aJ]=nil,nil end
move.cloth_reset(C,F,aK)
C.ct,C.fit=cx,aK
end
C.s=F.s
local near,c8=true,false
local ck=gLakituState~=nil and gLakituState.pos or nil
if ck~=nil then
local dx,dy,dz=ck.x-m.pos.x,ck.y-m.pos.y,ck.z-m.pos.z
local fU=dx*dx+dy*dy+dz*dz
near=fU<move.CLOTH_NEAR*move.CLOTH_NEAR
c8=fU>move.CLOTH_FAR*move.CLOTH_FAR
end
if c8 and(now+aJ)%2==1 and C.at==now-1 then
move.cloth_draw(o,C,F,aK,nil)
return
end
local M=move.cloth_mode(m,aJ,F)
M.bare=c8
M.skirt=aK~=(move.CLOTH_FIT[cx or 0]or move.CLOTH_FIT[0])
move.cloth_step(C,F,aK,M,now,m,near)
C.at=now
move.cloth_draw(o,C,F,aK,L~=nil and L.vtx or nil,dJ)
if t0~=nil then
local ms=(clock_elapsed_f64()-t0)*1000
local aS=move.clothCost
aS.frames,aS.ms=aS.frames+1,aS.ms+ms
if ms>aS.worst then aS.worst=ms end
end
return
end
move.cloth_draw(o,C,F,aK,nil)
end
move.vaultRest=0
move.vpoles={}
move.carrySeen={}
function move.tip_of(m)
return m.slideVelX or 0,(m.actionArg or 0)-move.Y_BIAS,m.slideVelZ or 0
end
function move.vault_lean(t)
local k=J(t/move.VAULT_FRAMES,0,1)
k=k*k*(3-2*k)
return move.VAULT_FROM+(move.VAULT_TO-move.VAULT_FROM)*k
end
function move.vault_throw(run)
return move.VAULT_UP+move.VAULT_UP_RUN*J(run,0,60)
end
function move.vault_on(run)
return math.max(12,J(run,0,60)*move.VAULT_ON+move.VAULT_SWING)
end
function move.start_vault(m)
if kit.ACT_VAULT==nil then return false end
local bj=OF.act.of(m)==kit.ACT_VAULT_RUN
if not bj and move.vaultRest>0 then return false end
if not bj and(not move.free(m,true)or m.heldObj~=nil)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then return false end
if(m.forwardVel or 0)<move.VAULT_RUN then return false end
local yaw=m.faceAngle.y or 0
local fV,fW=m.pos.x+sins(yaw)*move.VAULT_REACH,m.pos.z+coss(yaw)*move.VAULT_REACH
local ev=OF.util.optional("find_floor_height",nil,fV,m.pos.y+120,fW)
if type(ev)~="number"or math.abs(ev-m.pos.y)>90 then return false end
local run=m.forwardVel
set_mario_action(m,kit.ACT_VAULT,math.floor(ev+move.Y_BIAS))
m.slideVelX,m.slideVelZ=fV,fW
m.actionState=math.floor(J(run,0,60))
m.vel.x,m.vel.y,m.vel.z=0,0,0
sound("SOUND_ACTION_METAL_STEP_TIPTOE",m)
aG(m,"CHAR_SOUND_HOOHOO")
move.vaultRest=move.VAULT_REST
return true
end
function move.start_run_up(m)
if kit.ACT_VAULT_RUN==nil or move.vaultRest>0 then return false end
if not move.free(m,true)or m.heldObj~=nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then return false end
set_mario_action(m,kit.ACT_VAULT_RUN,0)
m.forwardVel=math.max(m.forwardVel or 0,8)
aG(m,"CHAR_SOUND_LETS_A_GO")
return true
end
function move.act_vault_run(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
local speed=math.max(4,m.forwardVel or 0)
OF.util.optional("set_character_anim_with_accel",nil,m,CHAR_ANIM_RUNNING,math.floor(speed/4*0x10000))
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
m.forwardVel=T(m.forwardVel or 0,move.VAULT_SPRINT,move.VAULT_ACCEL)
if(m.intendedMag or 0)>8 then
local fX=az((m.intendedYaw or 0)-(m.faceAngle.y or 0))
m.faceAngle.y=aj((m.faceAngle.y or 0)+J(fX,-move.VAULT_RUN_TURN,move.VAULT_RUN_TURN))
end
m.vel.x=m.forwardVel*sins(m.faceAngle.y)
m.vel.z=m.forwardVel*coss(m.faceAngle.y)
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=OF.util.optional("perform_ground_step",nil,m)
if t%6==0 then sound("SOUND_ACTION_TERRAIN_STEP",m)end
if t%3==0 then U(m,PARTICLE_DUST)end
if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)
return false
elseif step==GROUND_STEP_HIT_WALL or step==GROUND_STEP_HIT_WALL_STOP_QSTEPS then
m.forwardVel=0
set_mario_action(m,ACT_IDLE,0)
return false
end
if t>=move.VAULT_APPROACH then
if not move.start_vault(m)then set_mario_action(m,ACT_WALKING,0)end
end
return false
end
function move.carry_tip(gR,gS,gT,yaw,t)
local k=J(t/move.VAULT_APPROACH,0,1)
local a=move.VAULT_CARRY_FROM+(move.VAULT_CARRY_TO-move.VAULT_CARRY_FROM)*k*k
local bB=move.VAULT_LEN*0.8
return gR+sins(yaw)*coss(a)*bB,gS+sins(a)*bB,gT+coss(yaw)*coss(a)*bB
end
function move.act_vault(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
a_(m,move.VAULT_CLIP,math.min(t,move.VAULT_FRAMES-1))
if m.playerIndex~=0 then kit.draw_at(m,m.faceAngle.y)return false end
local gU,ew,gV=move.tip_of(m)
local yaw=m.faceAngle.y or 0
if t>=move.VAULT_FRAMES then
local run=m.actionState or 0
set_mario_action(m,ACT_TRIPLE_JUMP,0)
m.vel.y=move.vault_throw(run)
m.forwardVel=move.vault_on(run)
m.faceAngle.y=yaw
m.peakHeight=m.pos.y
sound("SOUND_ACTION_SPIN",m)
aG(m,"CHAR_SOUND_YAHOO")
return false
end
local b1=move.vault_lean(t+1)
local dK=gU-sins(yaw)*sins(b1)*move.VAULT_RIDE
local dL=gV-coss(yaw)*sins(b1)*move.VAULT_RIDE
local bC=ew+coss(b1)*move.VAULT_RIDE-120
if bC<ew then bC=ew end
m.vel.x,m.vel.y,m.vel.z=dK-m.pos.x,bC-m.pos.y,dL-m.pos.z
m.forwardVel=0
local step=perform_air_step(m,0)
m.faceAngle.y=yaw
if step==AIR_STEP_HIT_WALL or step==AIR_STEP_HIT_LAVA_WALL then
m.vel.y=math.min(m.vel.y,10)
set_mario_action(m,ACT_FREEFALL,0)
end
return false
end
function move.vault_gravity(m)end
local aX={x=0,y=0,z=0}
local aY={x=0,y=0,z=0}
move.handSeen={}
function move.fists_of(m,fY)
local cl=al(m)
local dM,py,dN=m.pos.x,m.pos.y,m.pos.z
if cl~=nil then dM,py,dN=cl.pos.x,cl.pos.y,cl.pos.z end
local aw=move.handSeen[fY]
local dO,eA,eB
if aw~=nil and type(get_mario_anim_part_pos)=="function"and MARIO_ANIM_PART_RIGHT_HAND~=nil
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_RIGHT_HAND,aY)
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_LEFT_HAND,aX)then
local eC=(aY.x+aX.x)*0.5-aw[1]
local oy=(aY.y+aX.y)*0.5-aw[2]
local eD=(aY.z+aX.z)*0.5-aw[3]
if eC*eC+oy*oy+eD*eD<400*400 then dO,eA,eB=dM+eC,py+oy,dN+eD end
end
aw=aw or{}
aw[1],aw[2],aw[3]=dM,py,dN
move.handSeen[fY]=aw
if dO==nil then dO,eA,eB=dM,py+150,dN end
return dO,eA,eB
end
local function ae(dx,dy,dz)
local l=math.sqrt(dx*dx+dy*dy+dz*dz)
if l<0.001 then return 0,0,0,0 end
local fZ,c9,f_=dx/l,dy/l,dz/l
local dP,dQ,dR=-fZ*c9,1-c9*c9,-f_*c9
local fl=math.sqrt(dP*dP+dQ*dQ+dR*dR)
if fl<0.05 then dP,dQ,dR,fl=0,0,1,1 end
local yaw,dS,eE=kit.frame_angles(dP/fl,dQ/fl,dR/fl,fZ,c9,f_)
return yaw,dS,eE,l
end
function move.vpole_place(m,da)
local tx,ty,tz=move.tip_of(m)
local hx,hy,hz=move.fists_of(m,da)
if OF.act.of(m)==kit.ACT_VAULT_RUN then
local sm=move.carrySeen[da]
if sm~=nil then hx,hy,hz=sm[1]*0.6+hx*0.4,sm[2]*0.6+hy*0.4,sm[3]*0.6+hz*0.4 end
move.carrySeen[da]={hx,hy,hz}
tx,ty,tz=move.carry_tip(hx,hy,hz,m.faceAngle.y or 0,m.actionTimer or 0)
local yaw,dT,eF=ae(hx-tx,hy-ty,hz-tz)
local o=ay(move.vpoles,da,kit.KIND_VPOLE,move.VAULT_MODEL,tx,ty,tz)
if o~=nil then put(o,tx,ty,tz,yaw,dT,eF)end
return
end
local yaw,dU,eG,l=ae(hx-tx,hy-ty,hz-tz)
local o=ay(move.vpoles,da,kit.KIND_VPOLE,move.VAULT_MODEL,tx,ty,tz)
if o==nil then return end
put(o,tx,ty,tz,yaw,dU,eG)
local eH=kit.live[o]
if eH~=nil then eH.tip,eH.up={tx,ty,tz},{(hx-tx)/math.max(l,1),(hy-ty)/math.max(l,1),
(hz-tz)/math.max(l,1)}end
end
function move.vpole_fall(o,st)
st.age=(st.age or 0)+1
if st.age>move.VAULT_FALL+20 then return false end
local k=math.min(1,st.age/move.VAULT_FALL)
k=k*k
local u=st.up or{0,1,0}
local cy,cz=u[1],u[3]
local hl=math.sqrt(cy*cy+cz*cz)
if hl<0.01 then cy,cz,hl=0,1,1 end
cy,cz=cy/hl,cz/hl
local a=0x4000*k
local dx,dy,dz=cy*sins(a),coss(a),cz*sins(a)
local yaw,dV,eI=ae(dx,dy,dz)
local tip=st.tip or{o.oPosX,o.oPosY,o.oPosZ}
put(o,tip[1],tip[2],tip[3],yaw,dV,eI)
if st.age==move.VAULT_FALL then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_BOX_LANDING or 0)
end
if st.age>move.VAULT_FALL then o.oOpacity=math.max(0,255-(st.age-move.VAULT_FALL)*12)end
return true
end
function move.vpole_release(f0)
local o=move.vpoles[f0]
move.vpoles[f0]=nil
if o==nil or not OF.util.alive(o)then return end
local eJ=kit.live[o]
if eJ==nil then return end
eJ.kind=kit.KIND_VPOLE_FALL
eJ.age=0
if o.oBehParams2ndByte~=nil then o.oBehParams2ndByte=kit.KIND_VPOLE_FALL end
end
move.ROPE_LOOK={70,110,150,190,230,270}
move.ROPE_DROP=240
move.ROPE_MOST=2440
move.ROPE_LEAST=200
move.ROPE_CLEAR=72
move.ROPE_CLEAR_MOST=150
move.ROPE_PROBE=120
move.ROPE_SPOOL_BACK=16
move.ROPE_LIFE=900
move.ROPE_MOST_OUT=2
move.ROPE_MARK=0x5A
move.ROPE_PIECE=400
move.ROPE_PAY=85
move.ROPE_DRESSED=8
move.ROPE_UNIT=100
move.ROPE_MODEL="of_kit_rope_geo"
move.ROPE_PIECE_MODEL="of_kit_ropepiece_geo"
move.SPOOL_MODEL="of_kit_spool_geo"
move.SPOOL_TAIL={22,2}
kit.KIND_ROPE=47
move.ropes={}
function move.edge_between(eK,eM,f1,f2,y,b2)
for _=1,5 do
local mx,mz=(eK+f1)*0.5,(eM+f2)*0.5
local f=b2(mx,y+80,mz)
if f~=nil and f>=y-60 then eK,eM=mx,mz else f1,f2=mx,mz end
end
return eK,eM
end
function move.find_edge(x,y,z,yaw,aF)
local cm,cn=x,z
local f3,f4=sins(yaw),coss(yaw)
for _,d in ipairs(move.ROPE_LOOK)do
local eN,eO=x+f3*d,z+f4*d
local f=aF(eN,y+80,eO)
if f==nil or f<y-move.ROPE_DROP then
local f5,f6=move.edge_between(cm,cn,eN,eO,y,aF)
local f7,f8=f5+f3*move.ROPE_CLEAR,f6+f4*move.ROPE_CLEAR
local bD=aF(f7,y-40,f8)
local db=(bD~=nil and bD>y-move.ROPE_MOST)and bD or(y-move.ROPE_MOST)
local d7=y-db
if d7<move.ROPE_LEAST then return nil end
return{x=f7,z=f8,top=y,foot=db,len=d7,edgeX=f5,edgeZ=f6,clear=move.ROPE_CLEAR}
end
if math.abs(f-y)>60 then return nil end
cm,cn=eN,eO
end
return nil
end
function move.rope_clear_of(e,yaw,b3)
local gW,gX=sins(yaw),coss(yaw)
local clear=e.clear or move.ROPE_CLEAR
while clear<=move.ROPE_CLEAR_MOST do
local x,z=e.edgeX+gW*clear,e.edgeZ+gX*clear
local ok=true
local y=e.top-60
while y>e.foot and ok do
if b3(x,y,z)then ok=false end
y=y-move.ROPE_PROBE
end
if ok then
e.x,e.z,e.clear=x,z,clear
return e
end
clear=clear+26
end
return nil
end
local function b4(x,y,z)
local h=OF.util.optional("find_floor_height",nil,x,y,z)
if type(h)~="number"or h<=(kit.floor_limit~=nil and kit.floor_limit()or-11000)+1 then return nil end
return h
end
local aq={x=0,y=0,z=0}
local function b5(x,y,z)
for _,r in ipairs({{60,50},{30,24}})do
aq.x,aq.y,aq.z=x,y,z
local f9=OF.util.optional("resolve_and_return_wall_collisions",nil,aq,r[1],r[2])
if f9~=nil then return true end
end
return false
end
function move.rope_params(b6,clear,yaw)
local turn=math.floor(aj(yaw)/256)%256
return turn*0x1000000+(b6%256)*0x10000+(math.floor(clear)%256)*0x100+move.ROPE_MARK
end
function move.rope_of(o)
if o==nil then return nil end
local p=math.floor(o.oBehParams or 0)
if p%0x100~=move.ROPE_MARK then return nil end
local height=(p//0x10000)%256*10
local clear=(p//0x100)%256
local yaw=((p//0x1000000)%256)*256
if height<=100 then return nil end
local x,z,dc=o.oPosX or 0,o.oPosZ or 0,o.oPosY or 0
local top=dc+height-100
local gY,gZ=sins(yaw),coss(yaw)
local g_,g0=x-gY*clear,z-gZ*clear
return{x=x,z=z,foot=dc,top=top,yaw=yaw,clear=clear,edgeX=g_,edgeZ=g0}
end
function move.lay_rope(m)
if not move.free(m,true)or OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then return false end
local aZ=OF.slots
if aZ==nil or type(aZ.spawn_lobby)~="function"or type(id_bhvPoleGrabbing)~="number"then
return false
end
local yaw=m.faceAngle.y or 0
local e=move.find_edge(m.pos.x,m.pos.y,m.pos.z,yaw,b4)
if e~=nil then e=move.rope_clear_of(e,yaw,b5)end
if e==nil then
sound("SOUND_MENU_CAMERA_BUZZ",m)
return false
end
if kit.model_id(move.ROPE_PIECE_MODEL)==nil then return false end
while#move.ropes>=move.ROPE_MOST_OUT do move.take_rope(1)end
local a7=math.min(255,math.floor((e.len+100)/10+0.5))
local eP=e.top+100-a7*10
local rope=aZ.spawn_lobby(id_bhvPoleGrabbing,E_MODEL_NONE or 0,e.x,eP,e.z,function(o)
o.oBehParams=move.rope_params(a7,e.clear,yaw)
o.oFaceAngleYaw=yaw
o.oMoveAngleYaw=yaw
end)
if rope==nil then return false end
local spool=nil
local aL=kit.model_id(move.SPOOL_MODEL)
if aL~=nil and type(id_bhvStaticObject)=="number"then
local g1=e.edgeX-sins(yaw)*move.ROPE_SPOOL_BACK
local g2=e.edgeZ-coss(yaw)*move.ROPE_SPOOL_BACK
spool=aZ.spawn_lobby(id_bhvStaticObject,aL,g1,e.top,g2,function(o)
o.oFaceAngleYaw=yaw
o.oMoveAngleYaw=yaw
end)
end
table.insert(move.ropes,{rope=rope,spool=spool,born=move.clock})
sound("SOUND_GENERAL_ROPE",m)
if type(ACT_PLACING_DOWN)=="number"then
m.forwardVel=0
set_mario_action(m,ACT_PLACING_DOWN,0)
end
return true
end
function move.take_rope(i)
local r=table.remove(move.ropes,i)
if r==nil then return end
if not OF.util.asks(OF.slots,"delete_synced")then return end
for _,o in ipairs({r.rope,r.spool})do
if o~=nil and o.activeFlags~=0 then OF.slots.delete_synced(o)end
end
end
function move.rope_frame()
if#move.ropes==0 then return end
local cA=kit.carries(mine(),"spool")
for i=#move.ropes,1,-1 do
local r=move.ropes[i]
if not cA or move.clock-r.born>=move.ROPE_LIFE or r.rope==nil or r.rope.activeFlags==0 then
move.take_rope(i)
end
end
end
function move.top_of_rope(m)
if m==nil or m.playerIndex~=0 or m.action~=ACT_TOP_OF_POLE_TRANSITION then return false end
if(m.actionArg or 0)~=0 then return false end
local r=move.rope_of(m.usedObj)
if r==nil then return false end
m.faceAngle.y=aj(r.yaw+0x8000)
return true
end
local ad={}
function move.ropes_here()
local n=0
if type(id_bhvPoleGrabbing)~="number"or obj_get_first_with_behavior_id==nil then return ad,0 end
local o=obj_get_first_with_behavior_id(id_bhvPoleGrabbing)
while o~=nil and n<move.ROPE_DRESSED do
if o.activeFlags~=0 then
local r=move.rope_of(o)
if r~=nil then
n=n+1
local entry=ad[n]or{}
ad[n]=entry
entry.o,entry.r=o,r
end
end
o=obj_get_next_with_same_behavior_id(o)
end
for k=n+1,#ad do ad[k]=nil end
return ad,n
end
local function co(g3,py,g4,g5,g6,g7)
local yaw,dW,eQ,l=ae(g5-g3,g6-py,g7-g4)
return yaw,dW,eQ,l
end
move.along=co
function move.rope_pieces(r,eR)
local out={}
local eS,eT=sins(r.yaw),coss(r.yaw)
local dd=r.edgeX-eS*move.ROPE_SPOOL_BACK
local de=r.edgeZ-eT*move.ROPE_SPOOL_BACK
local g8=dd+eS*move.SPOOL_TAIL[1]
local g9=de+eT*move.SPOOL_TAIL[1]
local ha=r.top+move.SPOOL_TAIL[2]
local df,dg,dh=r.edgeX+eS*3,r.top+3,r.edgeZ+eT*3
local bE=r.top-26
for _,aM in ipairs({{g8,ha,g9,df,dg,dh},{df,dg,dh,r.x,bE,r.z}})do
local yaw,dX,eU,l=co(aM[1],aM[2],aM[3],aM[4],aM[5],aM[6])
out[#out+1]={aM[1],aM[2],aM[3],yaw,dX,eU,l/move.ROPE_UNIT,move.ROPE_MODEL}
end
local bF=math.min(math.max(0,eR),bE-r.foot)
local y=bE
while bF>1 do
local piece=math.min(bF,move.ROPE_PIECE)
out[#out+1]={r.x,y,r.z,r.yaw,0,0,piece/move.ROPE_PIECE,move.ROPE_PIECE_MODEL}
y=y-piece
bF=bF-piece
end
return out
end
move.ROPE_SEEN_EVERY=8
move.dressed={}
move.ropeN=nil
function move.dress_ropes()
if move.ropeN==nil or move.clock%move.ROPE_SEEN_EVERY==0 then
move.ropeList,move.ropeN=move.ropes_here()
end
local n=move.ropeN or 0
if n==0 then
if next(move.dressed)~=nil then move.dressed={}end
return 0
end
local aT=0
for k=1,n do
local entry=move.ropeList[k]
local o=entry.o
if o~=nil and o.activeFlags~=0 and math.floor(o.oBehParams or 0)%0x100==move.ROPE_MARK then
local d=move.dressed[o]
if d==nil or d.mark~=o.oBehParams then
d={born=move.clock,pieces={},mark=o.oBehParams}
move.dressed[o]=d
end
local eV=(move.clock-d.born+1)*move.ROPE_PAY
local pieces=move.rope_pieces(entry.r,eV)
for i,p in ipairs(pieces)do
local f=d.pieces[i]
if not kit.fx_kept(f,kit.KIND_ROPE)then
f=kit.spawn_fx(kit.KIND_ROPE,p[8],p[1],p[2],p[3])
d.pieces[i]=f
end
if f~=nil then
local ga=kit.live[f]
if ga~=nil then ga.idle=0 end
put(f,p[1],p[2],p[3],p[4],p[5],p[6])
OF.util.optional("obj_scale_xyz",nil,f,1,math.max(0.02,p[7]),1)
aT=aT+1
end
end
end
end
return aT
end
move.tornadoRest=0
move.caught={}
function move.start_tornado(m)
if kit.ACT_TORNADO==nil or move.tornadoRest>0 or not move.free(m,false)or m.heldObj~=nil then
return false
end
set_mario_action(m,kit.ACT_TORNADO,0)
m.vel.y=math.max(m.vel.y or 0,0)
aG(m,"CHAR_SOUND_YAHOO_WAHA_YIPPEE")
sound("SOUND_ACTION_TWIRL",m)
return true
end
function move.tornado_goes(t,eW)
if t<move.TORNADO_LEAST then return true end
return eW and t<move.TORNADO_MOST
end
function move.act_tornado(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
a_(m,move.TORNADO_CLIP,t%16)
local d8=al(m)
local spin=aj((m.faceAngle.y or 0)+t*move.TORNADO_SPIN)
if m.playerIndex~=0 then
kit.draw_at(m,spin)
return false
end
if not move.tornado_goes(t,kit.b_held(m))then
move.tornadoRest=move.TORNADO_REST
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local d9=J((m.intendedMag or 0)/32,0,1)
local yaw=m.intendedYaw or m.faceAngle.y
m.vel.x=T(m.vel.x or 0,move.TORNADO_DRIFT*d9*sins(yaw),1.5)
m.vel.z=T(m.vel.z or 0,move.TORNADO_DRIFT*d9*coss(yaw),1.5)
m.forwardVel=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
local over=m.pos.y-(m.floorHeight or m.pos.y)
local dY=over<move.TORNADO_HOVER and 6 or-2
m.vel.y=T(m.vel.y or 0,dY,2)
perform_air_step(m,0)
if d8~=nil then d8.angle.y=spin end
if t%2==0 then U(m,PARTICLE_DUST)end
if t%10==0 then sound("SOUND_ACTION_TWIRL",m)end
return false
end
function move.tornado_gravity(m)end
move.COIN_BHVS={"id_bhvYellowCoin","id_bhvMovingYellowCoin","id_bhvMovingBlueCoin","id_bhvOneCoin"}
function move.pull_coins(m)
for _,name in ipairs(move.COIN_BHVS)do
local bhv=_G[name]
if type(bhv)=="number"then
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,bhv)
local n=0
while o~=nil and n<64 do
n=n+1
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y+60-o.oPosY,m.pos.z-o.oPosZ
local gb=dx*dx+dz*dz
if gb<move.TORNADO_COINS*move.TORNADO_COINS and math.abs(dy)<600 then
local d=math.sqrt(gb)
local step=math.min(move.TORNADO_PULL,d)
local k=d>0.01 and step/d or 0
o.oPosX=o.oPosX+dx*k-dz*k*0.4
o.oPosZ=o.oPosZ+dz*k+dx*k*0.4
o.oPosY=o.oPosY+J(dy,-8,8)
end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
end
end
end
function move.meets_me(m,di,cp,eX,eY)
if di==0 or not ag(di)then return false end
local me=gMarioStates[0]
if me==nil then return false end
local dx,dy,dz=me.pos.x-m.pos.x,me.pos.y-m.pos.y,me.pos.z-m.pos.z
if dx*dx+dz*dz>cp*cp or dy<-120 or dy>260 then return false end
local start=move.clock-(m.actionTimer or 0)
if move.bumped[di]==start then return false end
move.bumped[di]=start
if kit.hit_me~=nil then return kit.hit_me(di,m.pos.x,m.pos.z,eX,eY,0)==true end
return false
end
function move.lift_for(hb)
if hb==(CT_WARIO or 4)then return move.TORNADO_LIFT*move.TORNADO_HEAVY end
return move.TORNADO_LIFT
end
kit.EXTRA=kit.EXTRA or{}
kit.EXTRA.vault=function(m,eZ)
if not eZ then return false end
return move.start_run_up(m)
end
kit.EXTRA.spool=function(m,e_)
if not e_ then return false end
return move.lay_rope(m)
end
kit.EXTRA.tornado=function(m,e0)
if not e0 then return false end
return move.start_tornado(m)
end
function move.fly_gravity(m)end
if kit.ACT_CAPE_FLY~=nil then
at_load("hook_mario_action",kit.ACT_CAPE_FLY,{every_frame=move.act_cape_fly,gravity=move.fly_gravity})
end
if kit.ACT_CAPE_SPIN~=nil then
at_load("hook_mario_action",kit.ACT_CAPE_SPIN,{every_frame=move.act_cape_spin,gravity=move.spin_gravity})
end
if kit.ACT_VAULT~=nil then
at_load("hook_mario_action",kit.ACT_VAULT,{every_frame=move.act_vault,gravity=move.vault_gravity})
end
if kit.ACT_TORNADO~=nil then
at_load("hook_mario_action",kit.ACT_TORNADO,{every_frame=move.act_tornado,gravity=move.tornado_gravity})
end
if kit.ACT_VAULT_RUN~=nil then
at_load("hook_mario_action",kit.ACT_VAULT_RUN,{every_frame=move.act_vault_run})
end
kit.FX_EXTRA=kit.FX_EXTRA or{}
local function a8(o,e1)
e1.idle=(e1.idle or 0)+1
return e1.idle<=2
end
kit.FX_EXTRA[kit.KIND_CAPE]=a8
kit.FX_EXTRA[kit.KIND_VPOLE]=a8
kit.FX_EXTRA[kit.KIND_ROPE]=a8
kit.FX_EXTRA[kit.KIND_VPOLE_FALL]=function(o,hc)return move.vpole_fall(o,hc)end
move.seen={}
function move.quake_seen(m,dZ)
if m==nil or dZ==0 or m.pos==nil or not ag(dZ)or P(dZ)then return false end
move.quakeAt={m.pos.x,m.pos.y,m.pos.z}
local me=gMarioStates[0]
if me==nil or me.pos==nil then return false end
local dx,dy,dz=me.pos.x-m.pos.x,me.pos.y-m.pos.y,me.pos.z-m.pos.z
if dx*dx+dz*dz<move.CAPE_SLAM_REACH*move.CAPE_SLAM_REACH then
move.shakeLeft=move.CAPE_SLAM_SHAKE
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_GROUND_POUND or 1)
end
if OF.util.has_flag(me.action or 0,ACT_FLAG_AIR or 0x800)then return false end
if dx*dx+dz*dz>move.CAPE_QUAKE_REACH*move.CAPE_QUAKE_REACH or math.abs(dy)>200 then
return false
end
if kit.hit_me==nil then return false end
return kit.hit_me(dZ,m.pos.x,m.pos.z,move.CAPE_QUAKE_PUSH,move.CAPE_QUAKE_UP,0)==true
end
function move.entered(m,aV,ah,was)
if was==kit.ACT_CAPE_FLY and ah==ACT_GROUND_POUND_LAND and aV~=0 then move.quake_seen(m,aV)end
if was==kit.ACT_CAPE_FLY and ah==ACT_GROUND_POUND_LAND then move.quakeAt0[aV]=move.clock end
if was==kit.ACT_CAPE_FLY then move.stageSeen[aV],move.catchAt[aV],move.roll[aV]=nil,nil,nil end
if was==kit.ACT_CAPE_FLY and ah==ACT_DIVE_SLIDE then move.skidAt[aV]=move.clock end
if move.OURS[was or 0]and ah~=was then
aA(m)
local dj=al(m)
if dj~=nil then dj.angle.x,dj.angle.z=0,0 end
if was==kit.ACT_VAULT then move.vpole_release(aV)end
if was==kit.ACT_VAULT_RUN and ah~=kit.ACT_VAULT then cO(move.vpoles,aV)end
if was==kit.ACT_VAULT_RUN then move.carrySeen[aV]=nil end
end
if ah==kit.ACT_CAPE_SPIN or ah==kit.ACT_TORNADO then move.caught[aV]={}end
if ah==kit.ACT_VAULT then move.handSeen[aV]=nil end
end
move.FLOAT_ACTS={}
for _,n in ipairs({"ACT_FREEFALL","ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP"})do
if type(_G[n])=="number"then move.FLOAT_ACTS[_G[n]]=true end
end
function move.cape_poses(m,a9)
local q=move.quakeAt0[a9]
if q~=nil then
local f=move.clock-q
if m.action==ACT_GROUND_POUND_LAND and f<move.CAPE_QUAKE_FRAMES then
am(m,move.CAPE_QUAKE_CLIP,f)
else
move.quakeAt0[a9]=nil
aA(m)
end
return
end
local sk=move.skidAt[a9]
if sk~=nil then
if m.action==ACT_DIVE_SLIDE and move.clock-sk<move.CAPE_SKID_FRAMES then
am(m,move.CAPE_FLY_CLIP,0)
return
end
move.skidAt[a9]=nil
aA(m)
end
if not move.capeOn[a9]then
if move.floatN[a9]~=nil then move.floatN[a9]=nil end
return
end
local gc=m.vel~=nil and m.vel.y or 0
local b7=move.FLOAT_ACTS[OF.act.of(m)or 0]and gc<=move.CAPE_FLOAT+1.5 and gc>=move.CAPE_FLOAT-5
local n=b7 and(move.floatN[a9]or 0)+1 or nil
if n==nil and(move.floatN[a9]or 0)>=3 then aA(m)end
move.floatN[a9]=n
if n~=nil and n>=3 then am(m,move.CAPE_FLOAT_CLIP,(n-3)%18)end
end
function move.watch(m)
local ax=m.playerIndex or 0
local ai=OF.act.of(m)
local was=move.seen[ax]
if move.capeOn[ax]or move.capes[ax]~=nil then move.cape_place(m,ax)end
if move.capeOn[ax]or move.quakeAt0[ax]~=nil or move.floatN[ax]~=nil or move.skidAt[ax]~=nil then
move.cape_poses(m,ax)
end
if move.capeOn[ax]or move.spinLeft[ax]~=nil then move.spin_frame(m,ax)end
if not move.OURS[ai]and not move.OURS[was or 0]then
move.seen[ax]=ai
return
end
if ai~=was then
move.seen[ax]=ai
move.entered(m,ax,ai,was)
end
if P(ax)or not ag(ax)then return end
if ai==kit.ACT_VAULT or ai==kit.ACT_VAULT_RUN then
move.vpole_place(m,ax)
elseif ai==kit.ACT_TORNADO then
kit.strike_near(m.pos.x,m.pos.y+80,m.pos.z,move.TORNADO_REACH,"ATTACK_FROM_BELOW",
move.caught[ax]or{})
if(m.actionTimer or 0)%2==0 then move.pull_coins(m)end
move.meets_me(m,ax,move.TORNADO_REACH,8,move.lift_for(kit.char_of(0)))
end
end
function move.grounded(o)
local e2=OF.util.optional("find_floor_height",nil,o.oPosX or 0,(o.oPosY or 0)+80,o.oPosZ or 0)
return type(e2)=="number"and e2>-10000 and math.abs((o.oPosY or 0)-e2)<move.CAPE_SLAM_GROUNDED
end
function move.slam_near(x,y,z)
local p=dp()
if p==nil or type(p.each_enemy)~="function"then return 0 end
local n,r2=0,move.CAPE_SLAM_REACH*move.CAPE_SLAM_REACH
p.each_enemy(function(o)
if not p.may_hit_enemy(o)then return end
local dx,dy,dz=(o.oPosX or 0)-x,(o.oPosY or 0)-y,(o.oPosZ or 0)-z
if dx*dx+dz*dz>r2 or math.abs(dy)>600 then return end
if move.cape_immune(o)or not move.grounded(o)then return end
if move.cape_strike(o)then n=n+1 end
end)
return n
end
function move.quake_frame()
move.shake_frame()
local q=move.quakeAt
if q==nil then return end
move.quakeAt=nil
move.slam_near(q[1],q[2],q[3])
end
move.HURT_ACTS=G({"ACT_BACKWARD_AIR_KB","ACT_FORWARD_AIR_KB","ACT_HARD_BACKWARD_AIR_KB",
"ACT_HARD_FORWARD_AIR_KB","ACT_BACKWARD_GROUND_KB","ACT_FORWARD_GROUND_KB","ACT_HARD_BACKWARD_GROUND_KB",
"ACT_HARD_FORWARD_GROUND_KB","ACT_SOFT_BACKWARD_GROUND_KB","ACT_SOFT_FORWARD_GROUND_KB",
"ACT_BACKWARD_WATER_KB","ACT_FORWARD_WATER_KB","ACT_SHOCKED","ACT_WATER_SHOCKED"})
move.BURN_ACTS=G({"ACT_BURNING_JUMP","ACT_BURNING_FALL","ACT_BURNING_GROUND"})
move.loseCape=false
function move.hit_door(m,bN)
if m==nil or m.playerIndex~=0 or move.capeWorn==nil or not move.capeOn[0]or P(0)then return nil end
local e3=move.BURN_ACTS[bN]
if not e3 and not(move.HURT_ACTS[bN]and(m.hurtCounter or 0)>0)then return nil end
if OF.act.of(m)==kit.ACT_CAPE_FLY then
m.hurtCounter=0
m.invincTimer=math.max(m.invincTimer or 0,move.CAPE_HIT_SAFE)
m.faceAngle.x=0
move.spinLeft[0]=nil
sound("SOUND_ACTION_HIT_3",m)
return ACT_FREEFALL
end
move.loseCape=true
return nil
end
function move.lose_cape_frame(m)
if not move.loseCape then return false end
move.loseCape=false
local p=dp()
if p==nil or type(p.set_mine)~="function"or not(type(p.carries)=="function"and p.carries("cape"))then
return false
end
p.set_mine("cape",false)
if OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(m.pos.x,m.pos.y+100,m.pos.z)end
return true
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,dl)
return move.hit_door(m,dl)
end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m~=nil and m.playerIndex==0 and move.capeWorn~=nil then move.spin_input(m)end
end)
move.clock=0
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
if(m.playerIndex or 0)==0 then
move.clock=move.clock+1
if move.clock%move.CAPE_LOOK==0 then move.cape_look()end
if move.vaultRest>0 then move.vaultRest=move.vaultRest-1 end
if move.tornadoRest>0 then move.tornadoRest=move.tornadoRest-1 end
move.rope_frame()
move.dress_ropes()
move.top_of_rope(m)
move.quake_frame()
move.lose_cape_frame(m)
move.fly_cam(m)
end
move.watch(m)
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
move.ropes,move.capes,move.vpoles={},{},{}
move.dressed,move.ropeN={},nil
move.seen,move.handSeen,move.caught,move.bumped={},{},{},{}
move.capeModel,move.stageSeen,move.catchAt,move.roll,move.yawSeen={},{},{},{},{}
move.quakeAt0,move.floatN,move.openAt,move.skidAt={},{},{},{}
move.spinLeft,move.spinQ,move.spinRow,move.shakeLeft={},{},{},0
move.vaultRest,move.tornadoRest,move.quakeAt=0,0,nil
move.cloth,move.clothOf,move.torsoMat,move.torsoAt,move.torsoSeen={},{},{},{},{}
end)
hook_event(HOOK_ON_GEO_PROCESS,move.on_torso,{route={marks=function()
return{move.CLOTH_TORSO_MARK,OF.ragdoll~=nil and OF.ragdoll.MARK or nil}
end}})
hook_event(HOOK_ON_OBJECT_RENDER,move.cloth_render,{route="other",busyOf={move,"clothOf"}})
function kit.move_ready()return move.watch~=nil end
