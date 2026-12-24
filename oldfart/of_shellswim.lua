OF=OF or{}
OF.shellswim=OF.shellswim or{}
local G=OF.shellswim
G.KEY="shellswim"G.DEEP=300
G.FALL_SPEED=-40
G.SURFACE=110
G.DIVE_DEPTH=160
G.DIVE_PITCH=-0x1800
G.JUMP_VEL=42
G.SHOT_SPEED=60
G.SHOT_LIFE=24
G.SHOT_HIT=140
G.STUN=45
G.held=nil
G.from=nil
G.breath=nil
G.lastVelY=0
G.swimming={}G.shots={}
local function has(flags,bit)return bit~=nil and((flags or 0)&bit)~=0
end
function G.on()
local mods=OF.modifiers
if mods==nil or type(mods.level)~="function"then return false end
if mods.level(G.KEY)<=0 then return false end
if type(mods.water_is_the_rounds)=="function"and mods.water_is_the_rounds()then return false end
local modes=OF.gamemodes
local mode=modes~=nil and type(modes.current)=="function"and modes.current()or nil
if mode~=nil and type(mode.excludes)=="table"then
for _,key in ipairs(mode.excludes)do
if key==G.KEY then return false end
end
end
return true
end
function G.deep_under(m)if m==nil or m.pos==nil then return false end
local wl=tonumber(m.waterLevel)if wl==nil or wl<-10000 then return false end
if m.pos.y>wl+60 then return false end
local floor=OF.util.optional("find_floor_height",-11000,m.pos.x,wl,m.pos.z)if type(floor)~="number"or floor<-10000 then return false end
return wl-floor>=G.DEEP
end
function G.ride_of(m)if m==nil or m.action==nil then return nil,false end
local r=OF.shellride
if r~=nil and r.RIDE_GROUND~=nil then
if m.action==r.RIDE_GROUND then return"ride",false end
if m.action==r.RIDE_AIR then return"ride",true end
end
if m.action==ACT_RIDING_SHELL_GROUND then return"vanilla",false end
if m.action==ACT_RIDING_SHELL_JUMP or m.action==ACT_RIDING_SHELL_FALL then
return"vanilla",true
end
if m.action==ACT_CROUCH_SLIDE and m.prevAction==ACT_RIDING_SHELL_GROUND then
return"vanilla",false
end
return nil,false
end
function G.wants_dive(m)if m==nil or m.playerIndex~=0 then return nil end
local kind,ag=G.ride_of(m)if kind==nil or ag then return nil end
if not G.deep_under(m)then return nil end
if has(m.input,INPUT_Z_PRESSED)then return kind end
if(G.lastVelY or 0)<=G.FALL_SPEED and m.prevAction~=m.action then
local R,X=G.ride_of({action=m.prevAction})if R~=nil and X then return kind end
end
return nil
end
local function P(m)
local T=function(o)o.oHeldState=HELD_HELD
o.heldByPlayerIndex=0
end
local bhv,model=id_bhvKoopaShellUnderwater,E_MODEL_KOOPA_SHELL
if bhv==nil or model==nil then return nil end
if type(spawn_sync_object)=="function"then
return OF.slots.spawn_sync(bhv,model,m.pos.x,m.pos.y,m.pos.z,T)end
return OF.slots.spawn_non_sync(bhv,model,m.pos.x,m.pos.y,m.pos.z,T)end
function G.dive(m,kind)if m==nil or ACT_WATER_SHELL_SWIMMING==nil then return false end
if m.riddenObj~=nil then
if type(mario_stop_riding_object)=="function"then
mario_stop_riding_object(m)else
m.riddenObj.oInteractStatus=INT_STATUS_STOP_RIDING
m.riddenObj=nil
end
end
local shell=P(m)if shell==nil then return false end
m.heldObj=shell
m.usedObj=shell
local aj=tonumber(m.waterLevel)or m.pos.y
m.pos.y=aj-G.DIVE_DEPTH
set_mario_action(m,ACT_WATER_SHELL_SWIMMING,0)if m.faceAngle~=nil then m.faceAngle.x=G.DIVE_PITCH end
OF.util.optional("set_mario_particle_flags",nil,m,PARTICLE_WATER_SPLASH,false)G.held,G.from=shell,kind
return true
end
function G.let_go(m)m=m or gMarioStates[0]if m~=nil and G.held~=nil and m.heldObj==G.held then
m.heldObj.oInteractStatus=INT_STATUS_STOP_RIDING
m.heldObj=nil
if m.action==ACT_WATER_SHELL_SWIMMING and ACT_FLUTTER_KICK~=nil then
set_mario_action(m,ACT_FLUTTER_KICK,0)end
end
G.held,G.from,G.breath=nil,nil,nil
return true
end
local function O(m)if id_bhvKoopaShell==nil or E_MODEL_KOOPA_SHELL==nil or type(spawn_sync_object)~="function"then
return false
end
local shell=OF.slots.spawn_sync(id_bhvKoopaShell,E_MODEL_KOOPA_SHELL,m.pos.x,m.pos.y,m.pos.z,
function(o)o.oAction=1
o.heldByPlayerIndex=0
end)if shell==nil then return false end
m.riddenObj,m.interactObj,m.usedObj=shell,shell,shell
set_mario_action(m,ACT_RIDING_SHELL_JUMP,0)return true
end
function G.wants_surface(m)if m==nil or m.playerIndex~=0 then return false end
if m.action~=ACT_WATER_SHELL_SWIMMING then return false end
if G.held==nil or m.heldObj~=G.held then return false end
if not has(m.input,INPUT_A_PRESSED)then return false end
local ah=tonumber(m.waterLevel)return ah~=nil and m.pos.y>=ah-G.SURFACE
end
function G.surface(m)
local from=G.from
m.heldObj.oInteractStatus=INT_STATUS_STOP_RIDING
m.heldObj=nil
G.held,G.from=nil,nil
m.pos.y=tonumber(m.waterLevel)or m.pos.y
local done=false
local r=OF.shellride
if from=="ride"and r~=nil and r.RIDE_AIR~=nil then
set_mario_action(m,r.RIDE_AIR,0)done=true
elseif from=="vanilla"then
done=O(m)end
if not done then
set_mario_action(m,ACT_WATER_JUMP or ACT_FREEFALL,0)end
m.vel.y=G.JUMP_VEL
OF.util.optional("set_mario_particle_flags",nil,m,PARTICLE_WATER_SPLASH,false)return true
end
function G.launch(m)if m==nil or m.pos==nil or m.faceAngle==nil then return nil end
local np=gNetworkPlayers~=nil and gNetworkPlayers[m.playerIndex]or nil
local yaw,U=m.faceAngle.y or 0,m.faceAngle.x or 0
local aa=coss(U)
local st={owner=np~=nil and np.globalIndex or nil,ownerLi=m.playerIndex,yaw=yaw,x=m.pos.x+sins(yaw)*80,y=m.pos.y+60,z=m.pos.z+coss(yaw)*80,dx=sins(yaw)*aa*G.SHOT_SPEED,dy=sins(U)*G.SHOT_SPEED,dz=coss(yaw)*aa*G.SHOT_SPEED,age=0,hit=false,stunned={},}if id_bhvStaticObject~=nil and E_MODEL_KOOPA_SHELL~=nil then
st.obj=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_KOOPA_SHELL,st.x,st.y,st.z,nil)end
table.insert(G.shots,st)return st
end
function G.struck(m,yaw)if m==nil then return false end
local z=OF.gadgets
if z~=nil and type(z.pvp_allowed)=="function"and not z.pvp_allowed()then return false end
if OF.util.asks(OF.powerups,"ball_may_touch")and not OF.powerups.ball_may_touch(m)then
return false
end
if m.faceAngle~=nil then m.faceAngle.y=(yaw+0x8000)%0x10000 end
m.forwardVel=0
local ae=(z~=nil and z.BOOM_STUN)or G.STUN
if OF.util.asks(OF.powerups,"freeze")then
OF.powerups.freeze(m,ae/(OF.powerups.FREEZE_FRAMES or 90))end
if z~=nil and type(z.dizzy)=="function"then z.dizzy(m.pos.x,m.pos.y,m.pos.z)end
OF.sounds.play(SOUND_GENERAL_BOING1 or SOUND_ACTION_HIT)return true
end
function G.fly(J)J.age=J.age+1
if J.age>G.SHOT_LIFE then return false end
local ad=OF.util.optional("collision_find_surface_on_ray",nil,J.x,J.y,J.z,J.dx,J.dy,J.dz)if ad~=nil and ad.surface~=nil then return false end
J.x,J.y,J.z=J.x+J.dx,J.y+J.dy,J.z+J.dz
if OF.util.owns(J.obj)then
J.obj.oPosX,J.obj.oPosY,J.obj.oPosZ=J.x,J.y,J.z
J.obj.oFaceAngleYaw=((J.obj.oFaceAngleYaw or 0)+0x2000)%0x10000
end
local me=gMarioStates[0]
local mine=gNetworkPlayers~=nil and gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or nil
if not J.hit and me~=nil and me.pos~=nil and J.owner~=mine then
local dx,dy,dz=me.pos.x-J.x,me.pos.y+60-J.y,me.pos.z-J.z
if dx*dx+dy*dy+dz*dz<G.SHOT_HIT*G.SHOT_HIT then
J.hit=true
G.struck(me,J.yaw)return false
end
end
if OF.util.asks(OF.gadgets,"stun_enemies")then OF.gadgets.stun_enemies(J)end
return true
end
function G.fly_all()
local keep={}for _,ab in ipairs(G.shots)do
if G.fly(ab)then
table.insert(keep,ab)else
if OF.util.owns(ab.obj)then
OF.util.optional("obj_mark_for_deletion",nil,ab.obj)
OF.util.optional("spawn_mist_particles",nil)end
end
end
G.shots=keep
return#keep
end
function G.drop_shots()for _,ai in ipairs(G.shots)do
if OF.util.owns(ai.obj)then
OF.util.optional("obj_mark_for_deletion",nil,ai.obj)end
end
G.shots={}end
function G.keep_foreign_shell(o)if o==nil or o.activeFlags~=ACTIVE_FLAG_DEACTIVATED then return false end
local N=OF.slots
if N==nil or N.synced_id==nil or N.delete_authority==nil then return false end
local id=N.synced_id(o)if id==nil or id<(N.RUNTIME_ID_BASE or 4096)then return false end
local at=N.delete_authority(o)if at==nil or at==0 then return false end
o.activeFlags=ACTIVE_FLAG_ACTIVE
N.delete_synced(o)return true
end
if type(hook_behavior)=="function"then
if id_bhvKoopaShellUnderwater~=nil then
hook_behavior(id_bhvKoopaShellUnderwater,OBJ_LIST_GENACTOR,false,nil,G.keep_foreign_shell)end
if id_bhvKoopaShell~=nil then
hook_behavior(id_bhvKoopaShell,OBJ_LIST_LEVEL,false,nil,function(o)if G.keep_foreign_shell(o)then return end
local ak=OF.shellride
if ak~=nil and type(ak.free_shell_loop)=="function"then ak.free_shell_loop(o)end
end)end
end
function G.before_mario_update(m)if m==nil or m.playerIndex~=0 then return end
G.breath=nil
if not G.on()then return end
if m.action==ACT_WATER_SHELL_SWIMMING and m.heldObj~=nil then G.breath=m.health end
end
function G.mario_update(m)if m==nil then return end
local li=m.playerIndex
local on=G.on()if on and m.action==ACT_WATER_THROW and G.swimming[li]then G.launch(m)end
G.swimming[li]=m.action==ACT_WATER_SHELL_SWIMMING
if li~=0 then return end
if G.held~=nil and m.heldObj~=G.held then G.held,G.from=nil,nil end
if not on then
G.lastVelY=m.vel~=nil and m.vel.y or 0
return
end
if G.breath~=nil and m.action==ACT_WATER_SHELL_SWIMMING
and(tonumber(m.health)or 0)<G.breath and(tonumber(m.hurtCounter)or 0)==0 then
m.health=G.breath
end
G.breath=nil
if OF.util.can_play(0)then
local kind=G.wants_dive(m)if kind~=nil then
G.dive(m,kind)elseif G.wants_surface(m)then
G.surface(m)end
end
G.lastVelY=m.vel~=nil and m.vel.y or 0
end
function G.update()if#G.shots>0 then G.fly_all()end
end
function G.restore()G.drop_shots()if G.held~=nil then G.let_go(gMarioStates[0])end
G.swimming={}return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.before_mario_update,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,G.mario_update)hook_event(HOOK_UPDATE,G.update)
function G.ready()return type(G.mario_update)=="function"and type(G.restore)=="function"end
