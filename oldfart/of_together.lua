OF=OF or{}
OF.together=OF.together or{}
local G=OF.together
G.STAND=1
G.CARRY=2
G.ROPE=4
G.KICKOFF=8
G.ROPE_MIN=300
G.ROPE_MAX=3000
G.ROPE_STEP=100
G.ROPE_DEFAULT=900
G.ROPE_STOPS={{name="handcuffed",units=300},{name="an arm's length",units=600},{name="across a room",units=900},{name="down a corridor",units=1600},{name="out of sight",units=2400},{name="the whole level",units=3000},}G.BITE_STOPS={{name="holds you back"},{name="reels you in",pull=0.03},{name="snaps you together",snap=true},{name="hurts",wedges=1},{name="springs you back",spring=0.7},}G.BITE_PLAIN=1
G.TOSS_STOPS={{name="set them down",push=0},{name="a gentle toss",push=0.6},{name="a proper throw",push=1.0},{name="over the trees",push=1.6},{name="across the room",push=2.4},{name="they keep your momentum",push=1.0,keepFall=true},}G.TOSS_PLAIN=3
G.RELOAD_STOPS={{name="never"},{name="when you die",onDeath=true},{name="when you reach the end",onFinish=true},{name="either way",onDeath=true,onFinish=true},}G.RELOAD_PLAIN=1
G.RELOAD_DEFAULT=4
G.MARK_STOPS={{name="nowhere - the level start"},{name="every few steps",every=150},{name="every landing",every=600},{name="once a courtyard",every=1800},{name="wherever you last scored",onScore=true},}G.MARK_PLAIN=1
G.BITE_KEY="ofRopeBite"G.TOSS_KEY="ofToss"
local function d3(list,value,fm)
local at=math.floor(tonumber(value)or fm)if at<1 or at>#list then at=fm end
return list[at],at
end
function G.rope_bite()return d3(G.BITE_STOPS,gGlobalSyncTable[G.BITE_KEY],G.BITE_PLAIN)end
function G.toss()return d3(G.TOSS_STOPS,gGlobalSyncTable[G.TOSS_KEY],G.TOSS_PLAIN)end
function G.rope_name(ge)for _,fE in ipairs(G.ROPE_STOPS)do
if fE.units==ge then return fE.name end
end
return nil
end
G.SLOTS=4
local a2="tgstate"
function G.switches()
local value=gGlobalSyncTable.ofTogether
if type(value)~="number"then return 0 end
return math.floor(value)end
G.CARRY_OFFERED=false
function G.allows(bit)if bit==G.CARRY and not G.CARRY_OFFERED then return false end
if not OF.util.has_flag(G.switches(),bit)then return false end
return not G.stands_down()end
function G.stands_down()return not OF.groups.free_here()end
function G.rope_length()
local value=gGlobalSyncTable.ofRopeLen
if type(value)~="number"then return G.ROPE_DEFAULT end
return OF.util.clamp(value,G.ROPE_MIN,G.ROPE_MAX)end
function G.still_there(bj)if bj==nil then return nil end
local aq=OF.util.local_from_global(bj)if aq==nil or aq==0 then return nil end
local np=gNetworkPlayers[aq]
local me=gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return nil end
if np.globalIndex~=bj then return nil end
if not OF.groups.same(0,aq)then
return nil
end
if np.currLevelNum~=me.currLevelNum then return nil end
if np.currAreaIndex~=me.currAreaIndex then return nil end
if not np.currAreaSyncValid or not me.currAreaSyncValid then return nil end
if np.currActNum~=me.currActNum then return nil end
if np.currPositionValid==false then return nil end
local m=gMarioStates[aq]if m==nil or m.pos==nil then return nil end
return aq
end
local function am(a,b)
local dx=a.pos.x-b.pos.x
local dz=a.pos.z-b.pos.z
return math.sqrt(dx*dx+dz*dz)end
local function aI(m)
local box=160
if m.marioObj~=nil and type(m.marioObj.hitboxHeight)=="number"and m.marioObj.hitboxHeight>0 then
box=m.marioObj.hitboxHeight
end
return box
end
local function bk(m)
local wide=37
if m.marioObj~=nil and type(m.marioObj.hitboxRadius)=="number"and m.marioObj.hitboxRadius>0 then
wide=m.marioObj.hitboxRadius
end
return wide
end
local function eD(x,y,z)
local lower=-11000
if gLevelValues~=nil then
lower=tonumber(gLevelValues.floorLowerLimit)or lower
end
local height=OF.util.optional("find_floor_height",nil,x,y,z)if height==nil then return true end
return height>lower
end
local function aQ(m)
local fo=m.marioObj
if fo==nil or fo.header==nil or fo.header.gfx==nil then return end
vec3f_copy(fo.header.gfx.pos,m.pos)end
local function aE(cj)
local m=gMarioStates[cj]if m==nil or m.pos==nil then return false end
if m.action==ACT_BUBBLED then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then
return false
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(cj)then
return false
end
return true
end
local R={on=nil,x=0,y=0,z=0,yaw=0}G.PERCH_REACH=86
G.PERCH_CATCH=80
G.PERCH_KEY="ofPerch"
function G.perched_on()return R.on
end
local function aP(dS)
OF.util.publish_row(0,"ofPerch",dS)end
function G.perch_row(ed)
local row=gPlayerSyncTable[ed or 0]
local value=row~=nil and row[G.PERCH_KEY]or nil
if type(value)~="number"then return nil end
return value
end
local function O()if R.on~=nil then aP(nil)end
R.on=nil
end
local cd=60
local U={who=nil,frames=0}
local function ce(m)if R.on~=nil then
U.who=R.on
U.frames=cd
end
O()end
local function dT(m,dU,them)if U.who==nil or U.who~=dU then return false end
if U.frames<=0 then U.who=nil;return false end
if them~=nil and am(m,them)>G.PERCH_REACH then
U.who=nil
return false
end
return true
end
local function cI(m)if U.who==nil then return end
U.frames=U.frames-1
if m~=nil and(m.action==ACT_FREEFALL or OF.util.action_group(m.action)~=OF.util.action_group(ACT_GROUP_AIRBORNE))then
U.frames=0
end
if U.frames<=0 then U.who=nil end
end
local function bD(them)if them==nil then return false end
local eE=them.action
return eE==ACT_START_SLEEPING or eE==ACT_SLEEPING
end
G.lying_down=bD
function G.someone_on_me()
local me=gNetworkPlayers[0]if me==nil then return false end
local mine=me.globalIndex
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 and G.perch_row(entry.localIndex)==mine then
local them=gMarioStates[entry.localIndex]
local m=gMarioStates[0]if them~=nil and m~=nil and them.pos~=nil
and am(them,m)<=G.PERCH_REACH then
return true
end
end
end
return false
end
function G.keep_awake(m,eF)if m==nil or m.playerIndex~=0 then return nil end
if eF~=ACT_START_SLEEPING and eF~=ACT_SLEEPING then return nil end
if not G.allows(G.STAND)then return nil end
if not G.someone_on_me()then return nil end
if m.action==ACT_IDLE then return ACT_IDLE end
return 1
end
if HOOK_BEFORE_SET_MARIO_ACTION~=nil then
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,fF)return G.keep_awake(m,fF)end,{group="FREE"})end
local function a3(mine,eG)
local d4,de=aI(mine),aI(eG)return eG.pos.y+(d4>de and d4 or de)+12
end
local function ee(m)if m.vel.y>0 then return nil end
local best,d5=nil,G.PERCH_REACH+1
for _,entry in ipairs(OF.util.connected_players())do
if G.still_there(network_global_index_from_local(entry.localIndex))~=nil then
local them=gMarioStates[entry.localIndex]if them~=nil and them.pos~=nil and aE(entry.localIndex)and G.carried_by(entry.localIndex)==nil
and not bD(them)and not dT(m,network_global_index_from_local(entry.localIndex),them)then
local top=a3(m,them)
local gx=am(m,them)if gx<d5 and m.pos.y<=top+G.PERCH_CATCH
and m.pos.y>=top-40 then
best=entry
d5=gx
end
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)end
local function ck(m)if R.on==nil then return false end
local aR=G.still_there(R.on)if aR==nil then O();return false end
local them=gMarioStates[aR]if them==nil or them.pos==nil then O();return false end
if not aE(aR)then O();return false end
if G.carried_by(aR)~=nil then O();return false end
if bD(them)then ce(m);return false end
if am(m,them)>G.PERCH_REACH then O();return false end
local moved={x=them.pos.x-R.x,z=them.pos.z-R.z}
local bE=them.faceAngle.y-R.yaw
R.x,R.y,R.z=them.pos.x,them.pos.y,them.pos.z
R.yaw=them.faceAngle.y
m.pos.x=m.pos.x+moved.x
m.pos.z=m.pos.z+moved.z
while bE>32767 do bE=bE-65536 end
while bE<-32768 do bE=bE+65536 end
if bE~=0 then
local ox,oz=m.pos.x-them.pos.x,m.pos.z-them.pos.z
local s,c=sins(bE),coss(bE)m.pos.x=them.pos.x+ox*c+oz*s
m.pos.z=them.pos.z+oz*c-ox*s
end
m.pos.y=a3(m,them)if m.vel.y<0 then m.vel.y=0 end
G.perch_footing(m)aQ(m)return true
end
G.PERCH_WALK=10
function G.perch_footing(m)if m==nil or m.vel==nil then return false end
if(m.intendedMag or 0)<1 then
m.forwardVel=0
m.vel.x,m.vel.z=0,0
return true
end
local speed=m.forwardVel or 0
if math.abs(speed)>G.PERCH_WALK then
local k=G.PERCH_WALK/math.abs(speed)m.forwardVel=speed*k
m.vel.x,m.vel.z=(m.vel.x or 0)*k,(m.vel.z or 0)*k
end
return true
end
local function ef(m)
local speed=math.abs(m.forwardVel or 0)
local want=math.abs(m.intendedMag or 0)if want>speed then speed=want end
if speed<3 then return CHAR_ANIM_IDLE_HEAD_CENTER end
if speed<=11 then return CHAR_ANIM_WALKING end
return CHAR_ANIM_RUNNING
end
local function cl(m)set_character_animation(m,ef(m))end
G.HOLD_KEY="ofHold"G.HELD_KEY="ofHeld"
function G.held_by(eg)
local row=gPlayerSyncTable[eg or 0]
local value=row~=nil and row[G.HELD_KEY]or nil
if type(value)~="number"then return nil end
return value
end
local function aB(dV)
OF.util.publish_row(0,"ofHeld",dV)end
G.GRAB_REACH=120
G.GRAB_CONE=0x2000
local bF=nil
local aA=nil
G.REGRAB_WAIT=15
local aJ=G.REGRAB_WAIT
local av=600
local c1=20
local aL=0
local aZ=0
G.CONSENT_WAIT=15
local df=G.CONSENT_WAIT
local br=0
function G.carried_by(bG)
local mine=network_global_index_from_local(bG)if mine==nil then return nil end
local cm=G.held_by(bG)if cm==nil then return nil end
local c6=OF.util.local_from_global(cm)if c6==nil or c6==bG then return nil end
if c6~=0 and G.still_there(cm)==nil then return nil end
if G.holding(c6)~=mine then return nil end
return cm
end
local aC=G.carried_by
function G.carrying(bH)
local c7=G.holding(bH)if c7==nil then return nil end
local mine=network_global_index_from_local(bH)if mine==nil then return nil end
local cn=OF.util.local_from_global(c7)if cn==nil or cn==bH then return nil end
if cn~=0 and G.still_there(c7)==nil then return nil end
if G.held_by(cn)~=mine then return nil end
return c7
end
local function co()
local mine=network_global_index_from_local(0)if mine==nil then return nil end
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0
and G.holding(entry.localIndex)==mine then
return network_global_index_from_local(entry.localIndex)end
end
return nil
end
local function cp()return aC(0)end
function G.grabbing(m)if m==nil or m.pos==nil then return nil end
if m.action~=ACT_PUNCHING and m.action~=ACT_MOVE_PUNCHING
and m.action~=ACT_WATER_PUNCH then
return nil
end
local best,d6=nil,G.GRAB_REACH+1
for _,entry in ipairs(OF.util.connected_players())do
local them=G.still_there(network_global_index_from_local(entry.localIndex))~=nil
and gMarioStates[entry.localIndex]or nil
if them~=nil and them~=m and them.pos~=nil
and aE(entry.localIndex)and aC(entry.localIndex)==nil then
local gy=am(m,them)if gy<d6 and math.abs(them.pos.y-m.pos.y)<160 then
local fG=atan2s(them.pos.z-m.pos.z,them.pos.x-m.pos.x)
local off=fG-m.faceAngle.y
while off>32767 do off=off-65536 end
while off<-32768 do off=off+65536 end
if math.abs(off)<=G.GRAB_CONE then
best=entry
d6=gy
end
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)end
function G.holding(eh)
local row=gPlayerSyncTable[eh or 0]
local value=row~=nil and row[G.HOLD_KEY]or nil
if type(value)~="number"then return nil end
return value
end
local function ag(dW)
OF.util.publish_row(0,"ofHold",dW)end
local bI=0.5
local a8=0.35
G.CARRY_OFF_FLOOR=a8
local dX=12
local b3=2
local function cq(m,d7)if m==nil or m.pos==nil then return 0 end
local dg=m.marioBodyState
if dg==nil or dg.torsoPos==nil then return 0 end
local stamp=dg.updateTorsoTime
if type(stamp)~="number"or get_global_timer()-stamp>b3 then
return 0
end
local dx=dg.torsoPos.x-m.pos.x
local dz=dg.torsoPos.z-m.pos.z
return dx*sins(d7.faceAngle.y)+dz*coss(d7.faceAngle.y)end
function G.arm_height(bs)
local box=aI(bs)
local middle=bs.pos.y+box*bI
local ei=bs.marioBodyState
local stamp=ei~=nil and ei.updateTorsoTime or nil
local fH=middle
if type(stamp)=="number"and ei.torsoPos~=nil
and get_global_timer()-stamp<=b3 then
fH=OF.util.clamp(ei.torsoPos.y,bs.pos.y,bs.pos.y+box)end
return fH
end
function G.carry_point(P,ai)
local bJ=G.arm_height(P)
local wide=bk(P)if ai~=nil then wide=math.max(wide,bk(ai))end
local aS=wide*2+dX+cq(P,P)if ai~=nil then
aS=aS-cq(ai,P)end
local c8=aI(ai~=nil and ai or P)bJ=bJ-c8*bI
local clear=c8*a8
if bJ<P.pos.y+clear then bJ=P.pos.y+clear end
local hf,hg=sins(P.faceAngle.y),coss(P.faceAngle.y)
local hh=bJ+c8*bI
if collision_find_surface_on_ray~=nil and aS>0 then
local eH=collision_find_surface_on_ray(P.pos.x,hh,P.pos.z,hf*aS,0,hg*aS)
local cJ=eH~=nil and eH.surface or nil
local n=cJ~=nil and cJ.normal or nil
if cJ~=nil and eH.hitPos~=nil
and(n==nil or math.abs(n.y or 0)<0.7)then
local hi,hj=eH.hitPos.x-P.pos.x,eH.hitPos.z-P.pos.z
local gz=math.sqrt(hi*hi+hj*hj)
local back=bk(ai~=nil and ai or P)+10
if gz<aS then aS=math.max(0,gz-back)end
end
end
local x=P.pos.x+aS*hf
local z=P.pos.z+aS*hg
if find_floor_height~=nil then
local floor=find_floor_height(x,bJ+c8,z)if type(floor)=="number"and floor>-10000 and bJ<floor+clear then
bJ=floor+clear
end
end
return x,bJ,z
end
local ay=G.carry_point
local anchor=nil
local function b4(m)if anchor==nil then return false end
if not OF.util.owns(anchor)then anchor=nil;return false end
return m~=nil and m.heldObj~=nil and m.heldObj==anchor
end
local function az(m)if OF.util.owns(anchor)then
if m~=nil and m.heldObj~=nil and m.heldObj==anchor then
mario_drop_held_object(m)end
obj_mark_for_deletion(anchor)end
anchor=nil
end
G.anchor_let_go=az
local function ej(m)
local group=OF.util.action_group(m.action)if group==OF.util.action_group(ACT_GROUP_SUBMERGED)then
return ACT_HOLD_WATER_IDLE
end
if group==OF.util.action_group(ACT_GROUP_AIRBORNE)then
return ACT_HOLD_FREEFALL
end
return ACT_HOLD_IDLE
end
local function b5(m,e3)if m==nil or m.playerIndex~=0 then return end
if not e3 then
local gK=b4(m)az(m)if gK then
local group=OF.util.action_group(m.action)if group==OF.util.action_group(ACT_GROUP_AIRBORNE)then
set_mario_action(m,ACT_FREEFALL,0)elseif group==OF.util.action_group(ACT_GROUP_STATIONARY)or group==OF.util.action_group(ACT_GROUP_MOVING)then
set_mario_action(m,ACT_IDLE,0)end
end
return
end
if b4(m)then return end
az(m)anchor=spawn_non_sync_object(id_bhvCarrySomething3,E_MODEL_NONE,m.pos.x,m.pos.y,m.pos.z,OF.util.spawn_setup(function(o)o.oFlags=OBJ_FLAG_HOLDABLE
o.oInteractType=INTERACT_GRABBABLE
end))if anchor==nil then return end
OF.util.own(anchor,id_bhvCarrySomething3)m.usedObj=anchor
mario_grab_used_object(m)if m.heldObj~=anchor then
az(m)return
end
if m.marioBodyState~=nil then
m.marioBodyState.grabPos=GRAB_POS_LIGHT_OBJ
end
set_mario_action(m,ej(m),0)end
local function eI(m)
local group=OF.util.action_group(m.action)if group==OF.util.action_group(ACT_GROUP_AIRBORNE)then
return(m.vel~=nil and m.vel.y>0)and CHAR_ANIM_JUMP_WITH_LIGHT_OBJ
or CHAR_ANIM_FALL_WITH_LIGHT_OBJ
end
if group==OF.util.action_group(ACT_GROUP_STATIONARY)then
return CHAR_ANIM_IDLE_WITH_LIGHT_OBJ
end
if group~=OF.util.action_group(ACT_GROUP_MOVING)then return nil end
local speed=math.abs(m.forwardVel or 0)
local want=math.abs(m.intendedMag or 0)if want>speed then speed=want end
if speed<3 then return CHAR_ANIM_SLOW_WALK_WITH_LIGHT_OBJ end
if speed<=11 then return CHAR_ANIM_WALK_WITH_LIGHT_OBJ end
return CHAR_ANIM_RUN_WITH_LIGHT_OBJ
end
local function bt(m)if G.carrying(m.playerIndex)==nil then return end
local fI=eI(m)if fI~=nil then set_character_animation(m,fI)end
end
local function minted(name,...)
local fn=_G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.ACT_CARRIED=minted("allocate_mario_action",ACT_GROUP_AUTOMATIC|ACT_FLAG_STATIONARY)
local function a9(m)if m==nil or m.playerIndex~=0 then return end
local status=m.statusForCamera
if status==nil or status.pos==nil then return end
status.pos.x,status.pos.y,status.pos.z=m.pos.x,m.pos.y,m.pos.z
end
G.tell_the_camera=a9
G.CARRY_EASE=0.4
G.CARRY_SNAP=400
G.carrySeen=nil
function G.carry_smooth(aF,x,y,z)
local bS=G.carrySeen
local now=get_global_timer~=nil and get_global_timer()or 0
local who=aF~=nil and aF.playerIndex or nil
if bS~=nil and(now-(bS.frame or-10)~=1 or bS.who~=who)then
bS=nil
end
if bS~=nil then
local vx,vy,vz=0,0,0
if aF~=nil and aF.vel~=nil then
vx,vy,vz=aF.vel.x or 0,aF.vel.y or 0,aF.vel.z or 0
end
local px,py,pz=bS.x+vx,bS.y+vy,bS.z+vz
local dx,dy,dz=x-px,y-py,z-pz
if dx*dx+dy*dy+dz*dz<=G.CARRY_SNAP*G.CARRY_SNAP then
local k=G.CARRY_EASE
x,y,z=px+dx*k,py+dy*k,pz+dz*k
end
end
G.carrySeen={x=x,y=y,z=z,frame=now,who=who}return x,y,z
end
local function b6(m)if m==nil or m.pos==nil then return false end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
local bu=aC(m.playerIndex)if bu==nil and m.playerIndex==0 then bu=co()end
local bZ=bu~=nil and OF.util.local_from_global(bu)or nil
if bZ~=nil and bZ~=0 and G.still_there(bu)==nil then
bZ=nil
end
if bZ==nil or not G.allows(G.CARRY)then
if m.playerIndex==0 then
G.carrySeen=nil
set_mario_action(m,ACT_FREEFALL,0)end
return false
end
local them=gMarioStates[bZ]if them~=nil and them.pos~=nil and bZ~=m.playerIndex then
local x,y,z=ay(them,m)if m.playerIndex==0 then x,y,z=G.carry_smooth(them,x,y,z)end
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=them.faceAngle.y
end
set_character_animation(m,CHAR_ANIM_BEING_GRABBED)
local eJ=m.marioObj
if eJ~=nil and eJ.header~=nil and eJ.header.gfx~=nil then
vec3f_copy(eJ.header.gfx.pos,m.pos)eJ.header.gfx.angle.y=m.faceAngle.y
end
return false
end
G.act_carried=b6
if G.ACT_CARRIED~=nil then
minted("hook_mario_action",G.ACT_CARRIED,{every_frame=b6})end
local function ek(m)if not G.allows(G.CARRY)then return end
if G.holding(m.playerIndex)~=nil then
bt(m)return
end
local d8=aC(m.playerIndex)if d8==nil then return end
set_character_animation(m,CHAR_ANIM_BEING_GRABBED)
local fp=G.still_there(d8)if fp==nil then return end
local d9=m.marioObj
if d9==nil or d9.header==nil or d9.header.gfx==nil then return end
local x,y,z=ay(gMarioStates[fp],m)
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if(dx*dx+dy*dy+dz*dz)>(av*av)then return end
d9.header.gfx.pos.x,d9.header.gfx.pos.y,d9.header.gfx.pos.z=x,y,z
end
local function b2(m)if not G.allows(G.STAND)then return end
local on=G.perch_row(m.playerIndex)if on==nil then return end
local under=G.still_there(on)if under==nil then return end
local them=gMarioStates[under]if them==nil or them.pos==nil then return end
if am(m,them)>G.PERCH_REACH then return end
local fq=m.marioObj
if fq==nil or fq.header==nil or fq.header.gfx==nil then return end
fq.header.gfx.pos.y=a3(m,them)cl(m)end
local function eK(m,bw)if bw~=nil then
m.faceAngle.y=bw.faceAngle.y
local speed=math.abs(bw.forwardVel or 0)
local fJ=G.toss()
local e4=fJ.push or 1.0
if speed>4 and e4>0 then
mario_set_forward_vel(m,math.min((14+speed*1.4)*e4,52))if fJ.keepFall==true then
local dh=bw.vel~=nil and(bw.vel.y or 0)or 0
if dh>52 then dh=52 end
if dh<-52 then dh=-52 end
m.vel.y=dh
else
m.vel.y=26*math.min(e4,1.6)end
set_mario_action(m,ACT_THROWN_FORWARD,0)return
end
end
mario_set_forward_vel(m,0)m.vel.y=0
set_mario_action(m,ACT_FREEFALL,0)end
G.ROPE_KEY="ofRope"
function G.roped_to(el)
local row=gPlayerSyncTable[el or 0]
local value=row~=nil and row[G.ROPE_KEY]or nil
if type(value)~="number"then return nil end
return value
end
local function di(m)if G.stands_down()then return nil end
local named=G.roped_to(0)if named~=nil then
local cr=G.still_there(named)if cr~=nil then return gMarioStates[cr]end
return nil
end
if not G.allows(G.ROPE)then return nil end
local fs,dj=nil,-1
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 then
local them=gMarioStates[entry.localIndex]if them~=nil and them.pos~=nil
and G.still_there(network_global_index_from_local(entry.localIndex))~=nil then
local gA=am(m,them)if gA>dj then fs,dj=them,gA end
end
end
end
return fs
end
function G.rope_end(m,hk,oy,hl,fK)
local dx,dy,dz=m.pos.x-hk,m.pos.y-oy,m.pos.z-hl
local fL=math.sqrt(dx*dx+dy*dy+dz*dz)if fL<=fK or fL<=0 then return nil end
local scale=fK/fL
local x,y,z=hk+dx*scale,oy+dy*scale,hl+dz*scale
if not eD(x,y,z)then return nil end
return x,y,z
end
function G.rope_pin(m,x,y,z,dx,dz,fM,dl)m.pos.x,m.pos.y,m.pos.z=x,y,z
aQ(m)
local ea=(m.vel.x*dx+m.vel.z*dz)/fM
if ea>0 then
local take=ea*(1+(dl or 0))m.vel.x=m.vel.x-(dx/fM)*take
m.vel.z=m.vel.z-(dz/fM)*take
if m.forwardVel>4 then
if dl~=nil then
mario_set_forward_vel(m,-m.forwardVel*dl)else
mario_set_forward_vel(m,m.forwardVel*0.5)end
end
end
end
function G.rope_clamp(m,hm,hn,ho,fN,fO)if m==nil or m.pos==nil or fN==nil then return false end
local x,y,z=G.rope_end(m,hm,hn,ho,fN)if x==nil then return false end
local dx,dy,dz=m.pos.x-hm,m.pos.y-hn,m.pos.z-ho
G.rope_pin(m,x,y,z,dx,dz,math.sqrt(dx*dx+dy*dy+dz*dz),fO)return true
end
local eo=30
local dm=4
local aM=0
local bx=false
local eM=6
local cs=2
local function eN(m)
local them=di(m)if them==nil then aM=0;bx=false;return false end
local rope=G.rope_length()
local dx=m.pos.x-them.pos.x
local dy=m.pos.y-them.pos.y
local dz=m.pos.z-them.pos.z
local dn=math.sqrt(dx*dx+dy*dy+dz*dz)
local cK=G.rope_bite()
local dp=nil
if cK.pull~=nil then
if dn>rope then bx=true end
if bx then
if dn<=G.PERCH_REACH+eM then
bx=false
else
local ep=(dn-G.PERCH_REACH)*cK.pull
if ep<cs then ep=cs end
dp=dn-ep
end
end
else
bx=false
end
if dp==nil then
if dn<=rope or dn<=0 then aM=0;return false end
dp=rope
if cK.snap==true then dp=math.min(rope,G.PERCH_REACH)end
end
local x,y,z=G.rope_end(m,them.pos.x,them.pos.y,them.pos.z,dp)if x==nil then aM=0;return false end
if cK.wedges~=nil then
if aM<=0 then
m.hurtCounter=(m.hurtCounter or 0)+dm*cK.wedges
aM=eo
else
aM=aM-1
end
else
aM=0
end
G.rope_pin(m,x,y,z,dx,dz,dn,cK.spring)return true
end
G.ROPE_DRAW_SEGMENTS=10
G.ROPE_DRAW_MAX=10
G.ROPE_SHINE_PERIOD=90
G.ropesDrawn=0
function G.rope_partner_of(i,same)
local named=G.roped_to(i)if named~=nil then
local li=OF.util.local_from_global(named)if li~=nil and li~=i and same[li]then return li end
return nil
end
if not G.allows(G.ROPE)then return nil end
local me=gMarioStates[i]
local ft,dq=nil,-1
for gL in pairs(same)do
if gL~=i then
local gB=am(me,gMarioStates[gL])if gB>dq then ft,dq=gL,gB end
end
end
return ft
end
local RX,RY,RD={},{},{}G.ropeProjections=0
function G.draw_rope_line(axis,hx,hy,hz,hS,by,hT,c9,ct,eq)
local steps=G.ROPE_DRAW_SEGMENTS
local r,g,b=255,205,60
if ct~=nil then
r,g,b=ct.r,ct.g,ct.b
else
local dr=OF.util.asks(OF.theme,"active")and OF.theme.active()or nil
if dr~=nil and dr.accent~=nil then r,g,b=dr.accent.r,dr.accent.g,dr.accent.b end
end
eq=eq or(OF.util.optional("get_global_timer",0)or 0)
local dx,dy,dz=hS-hx,by-hy,hT-hz
c9=math.max(0,c9 or 0)
local e5=c9<=0
local hp=math.min(c9*0.30,260)
local da=e5 and 255 or 200
local width=e5 and 3 or 4
for k=0,steps do
local t=k/steps
local gM=4*t*(1-t)*hp
local x,y,z=hx+dx*t,hy+dy*t-gM,hz+dz*t
RX[k],RY[k]=OF.util.project_seen(nil,x,y,z)G.ropeProjections=G.ropeProjections+1
if axis~=nil then
RD[k]=(x-axis.ex)*axis.fx+(y-axis.ey)*axis.fy+(z-axis.ez)*axis.fz
else
RD[k]=1
end
end
local function cu(k,size,hU,hV,hW,hX)
OF.util.stroke_screen(axis,RD[k-1],RD[k],RX[k-1],RY[k-1],RX[k],RY[k],size,hU,hV,hW,hX)end
for k=1,steps do cu(k,width+8,r,g,b,da/6)end
for k=1,steps do cu(k,width+3,r*0.22,g*0.22,b*0.22,da*0.55)end
for k=1,steps do cu(k,width,r,g,b,da)end
local eO=e5 and G.ROPE_SHINE_PERIOD/2 or G.ROPE_SHINE_PERIOD
local gN=math.floor((eq%eO)/eO*steps)+1
for e6=0,1 do
local k=gN-e6
if k>=1 and k<=steps then
cu(k,math.max(1,width-1+(1-e6)*2),r+(255-r)*0.7,g+(255-g)*0.7,b+(255-b)*0.7,da*(e6==0 and 1 or 0.55))end
end
end
local ao={}
function G.rope_axis()
local hq,hY,hZ,h_,h0,h1=OF.util.view_axis()if hq==nil then return nil end
ao.ex,ao.ey,ao.ez,ao.fx,ao.fy,ao.fz=hq,hY,hZ,h_,h0,h1
return ao
end
function G.draw_ropes()G.ropesDrawn=0
if G.stands_down()then return end
if OF.util.menu_has_screen()then return end
if not G.allows(G.ROPE)and not G.any_named()then return end
local mine=gNetworkPlayers[0]if mine==nil then return end
local same={}for _,entry in ipairs(OF.util.connected_players())do
local gf=gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]if gf~=nil and m~=nil and m.pos~=nil
and gf.currLevelNum==mine.currLevelNum
and gf.currAreaIndex==mine.currAreaIndex
and(entry.localIndex==0 or gf.currPositionValid~=false)then
same[entry.localIndex]=true
end
end
local fP=OF.util.asks(OF.theme,"active")and OF.theme.active()or nil
local fQ=fP~=nil and fP.accent or{r=255,g=205,b=60}
local gg=OF.util.optional("get_global_timer",0)or 0
local length=G.rope_length()djui_hud_set_resolution(RESOLUTION_DJUI)
local axis=G.rope_axis()
local fR={}for i in pairs(same)do
local j=G.rope_partner_of(i,same)if j~=nil then
local key=math.min(i,j)*64+math.max(i,j)if not fR[key]and G.ropesDrawn<G.ROPE_DRAW_MAX then
fR[key]=true
local a,c=gMarioStates[i],gMarioStates[j]
local dx,dy,dz=c.pos.x-a.pos.x,c.pos.y-a.pos.y,c.pos.z-a.pos.z
local hr=math.sqrt(dx*dx+dy*dy+dz*dz)G.draw_rope_line(axis,a.pos.x,a.pos.y+70,a.pos.z,c.pos.x,c.pos.y+70,c.pos.z,math.max(0,length-hr),fQ,gg)G.ropesDrawn=G.ropesDrawn+1
end
end
end
djui_hud_set_rotation(0,0,0)end
function G.any_named()for _,entry in ipairs(OF.util.connected_players())do
if G.roped_to(entry.localIndex)~=nil then return true end
end
return false
end
hook_event(HOOK_ON_HUD_RENDER,function()G.draw_ropes()
local e7=OF.kit~=nil and OF.kit.toys or nil
if e7~=nil and type(e7.draw_ties)=="function"then
if type(OF.hud_reset_params)=="function"then OF.hud_reset_params()end
e7.draw_ties()end
end,{group="FREE"})G.BOND_KEY="ofBond"
function G.bonded_to(er)
local row=gPlayerSyncTable[er or 0]
local value=row~=nil and row[G.BOND_KEY]or nil
if type(value)~="number"then return nil end
return value
end
local dt={}
local function aa(eP)if type(eP)=="number"then dt[eP]=true end
end
aa(ACT_STANDING_DEATH)aa(ACT_DEATH_ON_BACK)aa(ACT_DEATH_ON_STOMACH)aa(ACT_QUICKSAND_DEATH)aa(ACT_ELECTROCUTION)aa(ACT_SUFFOCATION)aa(ACT_DROWNING)aa(ACT_WATER_DEATH)aa(ACT_DEATH_EXIT)aa(ACT_FALLING_DEATH_EXIT)aa(ACT_SPECIAL_DEATH_EXIT)G.FULL_HEALTH=0x880
G.ONE_WEDGE=0x100
local aT=nil
local du=nil
local b_=false
local function ah()aT=nil
du=nil
b_=false
end
function G.share_bar(mine,bz,e8)if e8==nil then return mine end
if bz<e8 and mine>bz then return bz end
if bz>e8 and mine<bz then return bz end
return mine
end
local function c2()if not OF.util.asks(OF.cheats,"is_on")then return false end
return OF.cheats.is_on("godmode")==true
end
function G.bar_is_held()if c2()then return true end
if not OF.groups.free_here()then
return true
end
if not OF.util.asks(OF.gamemodes,"opening")then return false end
if OF.util.asks(OF.gamemodes,"is_running")and not OF.gamemodes.is_running()then
return false
end
local opening=OF.gamemodes.opening()return opening~=nil and opening.safe==true
end
local function eQ(m)if G.bar_is_held()then ah();return false end
local bA=G.bonded_to(0)if bA==nil then ah();return false end
local aU=OF.util.local_from_global(bA)if aU==nil or aU==0 then ah();return false end
local gO=gNetworkPlayers[aU]if gO==nil or not gO.connected or gO.globalIndex~=bA then
ah()return false
end
local them=gMarioStates[aU]if them==nil or type(them.health)~="number"then
ah()return false
end
local cv=them.health
local changed=false
local e9=dt[them.action]==true or them.action==ACT_BUBBLED
if du~=bA then
du=bA
aT=nil
b_=e9
if cv<m.health then
m.health=cv
changed=true
end
end
local wanted=G.share_bar(m.health,cv,aT)if wanted~=m.health then
m.health=wanted
changed=true
end
aT=cv
if e9 and not b_ then
if m.health>=G.ONE_WEDGE then
m.health=G.ONE_WEDGE-1
changed=true
end
end
b_=e9
return changed
end
G.CREW_KEY="ofCrew"
function G.crewing(es)
local row=gPlayerSyncTable[es or 0]
local value=row~=nil and row[G.CREW_KEY]or nil
if type(value)~="number"then return nil end
if value>=G.CREW_TAKE then return value-G.CREW_TAKE end
return value
end
G.CREW_TAKE=256
G.STEER_YAW_KEY="ofSteerYaw"G.STEER_YAW_STEP=0x100
function G.steer_yaw(cw)
local row=gPlayerSyncTable[cw or 0]
local value=row~=nil and row[G.STEER_YAW_KEY]or nil
local hR,hs=OF.traffic,gNetworkPlayers[cw or 0]if hR~=nil and hR.peer_read~=nil and hs~=nil then
local fa,gh=hR.peer_read(hR.PEER_STEER,hs.globalIndex)if gh then return tonumber(fa)end
end
return tonumber(value)end
function G.turn_stick(x,y,delta)x,y=tonumber(x)or 0,tonumber(y)or 0
local a=(tonumber(delta)or 0)*math.pi/0x8000
local c,s=math.cos(a),math.sin(a)
local h2=x*c-y*s
local h3=y*c+x*s
return OF.util.clamp(math.floor(h2+0.5),-128,127),
OF.util.clamp(math.floor(h3+0.5),-128,127)end
function G.stick_is_raw(m)if m==nil then return false end
local dv=tonumber(m.action)or 0
if OF.util.has_flag(dv,ACT_FLAG_SWIMMING or 0x00002000)then return true end
if OF.util.has_flag(dv,ACT_FLAG_SWIMMING_OR_FLYING or 0x10000000)then return true end
return(dv&(ACT_GROUP_MASK or 0x1C0))==(ACT_GROUP_SUBMERGED or 0x0C0)end
function G.lend_yaw(m)
local fS=m~=nil and m.area~=nil and m.area.camera or nil
if fS==nil or fS.yaw==nil then return nil end
local L=gLakituState
if L~=nil and CAMERA_MODE_NEWCAM~=nil and L.mode==CAMERA_MODE_NEWCAM then return nil end
if OF.util.optional("get_first_person_enabled",false)==true then return nil end
return fS
end
function G.crew_taking(et)
local row=gPlayerSyncTable[et or 0]
local value=row~=nil and row[G.CREW_KEY]or nil
return type(value)=="number"and value>=G.CREW_TAKE
end
function G.crew_of(bl)
local out={}if bl==nil then return out end
for _,entry in ipairs(OF.util.connected_players())do
local at=entry.localIndex
if at~=nil and G.crewing(at)==bl
and network_global_index_from_local(at)~=bl then
table.insert(out,at)end
end
return out
end
function G.crew_size(dY)return#G.crew_of(dY)end
function G.crew_up(ba,bK,take)if not OF.util.is_host()then
return false,"Only the host can put players on one Mario."end
local at=OF.util.local_from_global(tonumber(ba))if at==nil then return false,"They have left the lobby."end
if bK==nil then
OF.util.publish_row(at,"ofCrew",nil)return true
end
local eu=OF.util.local_from_global(tonumber(bK))if eu==nil then return false,"They have left the lobby."end
if at==eu then return false,"Nobody can steer their own Mario twice."end
if G.crewing(eu)~=nil then
return false,"They are already steering somebody else's Mario."end
if G.crew_size(tonumber(ba))>0 then
return false,"Somebody is already steering their Mario."end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(eu)then
return false,"They are spectating. Their Mario can be steered once they stop watching."end
local value=tonumber(bK)if take==true then value=value+G.CREW_TAKE end
OF.util.publish_row(at,"ofCrew",value)return true
end
function G.clamp_stick(x,y)
local eR=math.sqrt(x*x+y*y)
local top=64
if eR>top then
x,y,eR=x*(top/eR),y*(top/eR),top
end
return x,y,eR
end
function G.sum_the_sticks(fT)
local x,y=0,0
for _,pair in ipairs(fT or{})do
x=x+(tonumber(pair.x)or 0)y=y+(tonumber(pair.y)or 0)end
return G.clamp_stick(x,y)end
G.CREW_BUTTONS={A_BUTTON,B_BUTTON,Z_TRIG,L_TRIG,U_CBUTTONS,D_CBUTTONS,L_CBUTTONS,R_CBUTTONS,U_JPAD,D_JPAD,L_JPAD,R_JPAD,}
local function bL(value,button)if OF.util.has_flag(value,button)then return value end
return value+button
end
local function ak(value,button)if not OF.util.has_flag(value,button)then return value end
return value-button
end
local bM=0
function G.forget_crew_press()bM=0
return true
end
G.PAD_FRESH=4
G.PAD_FORMAT="<I2i2ffI2ffI2ffI2"G.PAD_DRAIN=15
local dw=0
local fy={x1=0,y1=0,d1=0,x2=0,y2=0,d2=0}
local a4=false
G.padSent={x=0,y=0,down=0,yaw=0,body=nil}
function G.send_pad(m,gP)
local ht=OF.traffic
if m==nil or m.controller==nil or ht==nil or ht.peer_send==nil or ht.PEER_PAD==nil then return false end
local gi=OF.util.local_from_global(gP)if gi==nil or gi<=0 then return false end
local c=m.controller
local sx,sy,ev=0,0,0
if not OF.util.menu_has_screen()then
sx=OF.util.clamp(tonumber(c.stickX)or 0,-128,127)sy=OF.util.clamp(tonumber(c.stickY)or 0,-128,127)ev=math.floor(tonumber(c.buttonDown)or 0)%0x10000
end
local yaw=0
if OF.util.asks(OF.spectate,"view_yaw")then yaw=math.floor(tonumber(OF.spectate.view_yaw())or 0)end
yaw=((yaw+0x8000)%0x10000)-0x8000
dw=(dw+1)%0x10000
local h=fy
local now=get_global_timer()if a4==false or now-a4>1 then
h.x1,h.y1,h.d1,h.x2,h.y2,h.d2=0,0,0,0,0,0
end
a4=now
local bytes=string.pack(G.PAD_FORMAT,dw,yaw,sx,sy,ev,h.x1,h.y1,h.d1,h.x2,h.y2,h.d2)h.x2,h.y2,h.d2,h.x1,h.y1,h.d1=h.x1,h.y1,h.d1,sx,sy,ev
local dA=G.padSent
dA.x,dA.y,dA.down,dA.yaw,dA.body=sx,sy,ev,yaw,gi
return ht.peer_send(ht.PEER_PAD,bytes,{gi})>0
end
local cf={}for i=0,(MAX_PLAYERS or 16)-1 do
cf[i]={seq=false,x=0,y=0,d=0,behind=0,called=false}end
local bb=0
for _,button in ipairs(G.CREW_BUTTONS)do bb=bb|button end
function G.crew_pad(at)
local hu=OF.traffic
local hv=gNetworkPlayers[at]
local st=cf[at]if hu==nil or hu.peer_read==nil or hu.PEER_PAD==nil or hv==nil or st==nil then return nil end
local now=get_global_timer()if st.called==false or now-st.called>1 then st.seq,st.behind=false,0 end
st.called=now
local value,gj=hu.peer_read(hu.PEER_PAD,hv.globalIndex,G.PAD_FRESH)if not gj or type(value)~="string"then
st.seq=false
return nil
end
local ok,seq,yaw,x0,y0,hw,x1,y1,gQ,x2,y2,hA=pcall(string.unpack,G.PAD_FORMAT,value)if not ok then return nil end
local fU=st.seq~=false and(seq-st.seq)%0x10000 or 1
if fU==0 or fU>=0x8000 then
st.behind=0
return st.x,st.y,st.d,yaw
end
local back=fU-1
if back>2 then back=2 end
if back>=1 then
st.behind=st.behind+1
if st.behind>=G.PAD_DRAIN then
local qx,qy,qd=x1,y1,gQ
local nx,ny,nd=x0,y0,hw
if back==2 then qx,qy,qd,nx,ny,nd=x2,y2,hA,x1,y1,gQ end
if qx==0 and qy==0 and qd&bb==0 and nx==0 and ny==0 and nd&bb==0 then
back=back-1
st.behind=0
end
end
else
st.behind=0
end
local x,y,d=x0,y0,hw
if back==1 then x,y,d=x1,y1,gQ elseif back==2 then x,y,d=x2,y2,hA end
st.seq=(seq-back)%0x10000
st.x,st.y,st.d=x,y,d
return x,y,d,yaw
end
function G.pad_played(at)
local hB=cf[at]return hB~=nil and hB.seq or false
end
local bT,cx,cy,cL,dB={},{},{},{},{}
function G.crew_into(bn,out)
local n=0
if bn~=nil then
for _,entry in ipairs(OF.util.connected_players())do
local at=entry.localIndex
if at~=nil and G.crewing(at)==bn
and network_global_index_from_local(at)~=bn then
n=n+1
out[n]=at
end
end
end
return n
end
local function bB(m)if m==nil or m.playerIndex~=0 then return end
local mine=network_global_index_from_local(0)
local ew=G.crew_into(mine,bT)if ew==0 then
bM=0
return
end
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
local taken=false
for i=1,ew do
if G.crew_taking(bT[i])then taken=true end
end
local n,db=0,0
if not taken then
n=1
cx[1],cy[1],cL[1]=c.stickX,c.stickY,false
end
local fV=taken and G.lend_yaw(m)or nil
local cM=nil
local eS=m.area~=nil and m.area.camera or nil
for i=1,ew do
local at=bT[i]
local other=gMarioStates[at]
local pad=other~=nil and other.controller or nil
if pad~=nil and G.still_there(network_global_index_from_local(at))==nil then
pad=nil
end
if pad~=nil then
local gk,gl,fW=pad.stickX,pad.stickY,pad.buttonDown
local eT=G.crew_taking(at)
local a5=eT and G.steer_yaw(at)or nil
if eT then
local hC,py,gm,gR=G.crew_pad(at)if hC~=nil then gk,gl,fW,a5=hC,py,gm,gR end
end
if fV~=nil then
if cM==nil and a5~=nil then cM=a5 end
else
if G.stick_is_raw(m)then a5=nil end
if a5~=nil and eS~=nil and eS.yaw~=nil then
gk,gl=G.turn_stick(gk,gl,a5-eS.yaw)end
end
n=n+1
cx[n],cy[n]=gk,gl
cL[n]=a5 or(eS~=nil and eS.yaw)or false
db=db+1
dB[db]=tonumber(fW)or 0
end
end
if cM~=nil then
for i=1,n do
local yaw=cL[i]if yaw and yaw~=cM then
cx[i],cy[i]=G.turn_stick(cx[i],cy[i],yaw-cM)end
end
fV.yaw=((math.floor(cM)+0x8000)%0x10000)-0x8000
end
local x,y=0,0
for i=1,n do
x=x+(tonumber(cx[i])or 0)y=y+(tonumber(cy[i])or 0)end
local gC
x,y,gC=G.clamp_stick(x,y)c.stickX,c.stickY,c.stickMag=x,y,gC
local bU=tonumber(c.buttonDown)or 0
local a_=tonumber(c.buttonPressed)or 0
local aG=tonumber(c.buttonReleased)or 0
local cN=0
if taken then
for _,button in ipairs(G.CREW_BUTTONS)do
bU=ak(bU,button)end
end
for _,button in ipairs(G.CREW_BUTTONS)do
local fX=OF.util.has_flag(bU,button)for j=1,db do
if OF.util.has_flag(dB[j],button)then fX=true end
end
local was=OF.util.has_flag(bM,button)if fX then
bU=bL(bU,button)cN=cN+button
a_=was and ak(a_,button)or bL(a_,button)aG=ak(aG,button)else
bU=ak(bU,button)a_=ak(a_,button)aG=was and bL(aG,button)or ak(aG,button)end
end
bM=cN
c.buttonDown=bU
c.buttonPressed=a_
c.buttonReleased=aG
end
local ab=nil
local aK=nil
local ap=nil
local aN={body=nil}
local function ax(yaw,fY)if yaw~=nil then
local step=G.STEER_YAW_STEP
yaw=math.floor(yaw/step+0.5)*step
end
local he=OF.traffic
if he~=nil and he.can_bytes~=nil and he.can_bytes()then
local changed=yaw~=ap
if fY~=nil then aN.body=fY end
if changed then
ap=yaw
local gS=aN.body~=nil and OF.util.local_from_global(aN.body)or nil
if gS~=nil and gS>0 then he.peer_send(he.PEER_STEER,yaw,{gS})end
end
if yaw==nil then aN.body=nil end
if he.trickle_due(aN,yaw,yaw==nil)then
OF.util.publish_row(0,"ofSteerYaw",yaw~=nil and yaw or"")end
return changed
end
if yaw==ap then return false end
ap=yaw
OF.util.publish_row(0,"ofSteerYaw",yaw~=nil and yaw or"")return true
end
G.publish_steer_yaw=ax
function G.forget_riding()aK=nil
return true
end
function G.reachable(bo)if bo==nil then return false end
local aV=OF.util.local_from_global(bo)if aV==nil or aV==0 then return false end
local gT=gNetworkPlayers[aV]if gT==nil or not gT.connected or gT.globalIndex~=bo then return false end
if not OF.groups.same(0,aV)then
return false
end
return true
end
local bd=nil
function G.end_steering(gU,why)bd=gU
OF.notify.show("@","warn",5,OF.lang.t(why or"Steering ended."))
local mine=network_global_index_from_local(0)if OF.util.is_host()then
OF.util.report(G.crew_up(mine,nil))elseif OF.util.asks(OF.net,"host_does")then
OF.util.report(OF.net.host_does("crew",mine,nil))end
if OF.util.asks(OF.spectate,"stop")and OF.spectate.is_active()then OF.spectate.stop()end
return true
end
local function cz(m)if m==nil or m.playerIndex~=0 then return end
local ad=G.crewing(0)if ad==nil or ad~=bd then bd=nil end
if ad~=nil and ad==bd then ad=nil end
if ad~=nil and not G.reachable(ad)then
G.end_steering(ad,"Steering ended - they left or a round stands between you.")ad=nil
elseif ad~=nil and ab==ad and OF.spectate~=nil
and not OF.spectate.is_active()then
ab=nil
G.end_steering(ad,"Steering ended - they went where you cannot follow.")ad=nil
end
if ad==nil then
if ab~=nil then
if OF.util.asks(OF.spectate,"stop")and OF.spectate.target==ab then
OF.spectate.stop()end
end
ab,aK=nil,nil
if ap~=nil then ax(nil)end
G.predictAt=nil
return
end
m.freeze=2
if ab~=ad and aK~=ad
and OF.spectate~=nil and OF.spectate.target~=ad
and OF.util.asks(OF.spectate,"start")then
aK=ad
if OF.util.asks(OF.spectate,"remember_home")and not OF.spectate.is_active()then
OF.spectate.remember_home(true)end
if OF.spectate.start(ad)then
ab=ad
elseif not OF.spectate.is_active()then
OF.spectate.home=nil
end
end
G.predictAt=nil
if OF.util.asks(OF.spectate,"view_yaw")and OF.spectate.target==ad
and G.crew_taking(0)then
ax(OF.spectate.view_yaw(),ad)if G.send_pad(m,ad)then G.predictAt=G.padSent.body end
end
end
G.predictAt=nil
local bp=0
local dC=(INPUT_A_PRESSED or 0x2)|(INPUT_A_DOWN or 0x80)|(INPUT_B_PRESSED or 0x2000)|(INPUT_Z_DOWN or 0x4000)|(INPUT_Z_PRESSED or 0x8000)|(INPUT_NONZERO_ANALOG or 0x1)
function G.predict_body(m)if m==nil then return false end
local gn=m.playerIndex
if gn==nil or gn==0 or gn~=G.predictAt then return false end
local dD,c=G.padSent,m.controller
if dD.body~=gn or c==nil then return false end
local x,y,gD=G.clamp_stick(dD.x,dD.y)c.stickX,c.stickY,c.stickMag=x,y,gD
local cO=dD.down
local b0=cO&~bp&0xFFFF
c.buttonReleased=bp&~cO&0xFFFF
c.buttonDown,c.buttonPressed=cO,b0
bp=cO
local input=(math.floor(tonumber(m.input)or 0))&~dC
if b0&(A_BUTTON or 0x8000)~=0 then input=input|(INPUT_A_PRESSED or 0x2)end
if cO&(A_BUTTON or 0x8000)~=0 then input=input|(INPUT_A_DOWN or 0x80)end
if(m.squishTimer or 0)==0 then
if b0&(B_BUTTON or 0x4000)~=0 then input=input|(INPUT_B_PRESSED or 0x2000)end
if cO&(Z_TRIG or 0x2000)~=0 then input=input|(INPUT_Z_DOWN or 0x4000)end
if b0&(Z_TRIG or 0x2000)~=0 then input=input|(INPUT_Z_PRESSED or 0x8000)end
end
if gD>0 then
input=input|(INPUT_NONZERO_ANALOG or 0x1)m.intendedYaw=((OF.util.optional("atan2s",0,-y,x)+dD.yaw+0x8000)%0x10000)-0x8000
end
m.input=input
return true
end
G.drive_the_crew=bB
G.ride_along=cz
G.PACKET_ZOOM_ASK="ofzoomask"G.PACKET_ZOOM="ofzoom"G.zoomOwed=0
G.ZOOM_OWED_MOST=3
function G.pass_zoom(c3)if not OF.util.is_host()then return false end
local fc=OF.util.local_from_global(tonumber(c3))if fc==nil then return false end
local fZ=G.crewing(fc)if fZ==nil or not G.crew_taking(fc)then return false end
local gV=OF.util.local_from_global(fZ)if gV==nil then return false end
if gV==0 then
G.zoomOwed=math.min(G.ZOOM_OWED_MOST,G.zoomOwed+1)return true
end
return OF.util.send_to_player(gV,{ofp=G.PACKET_ZOOM})end
function G.ask_zoom()if G.crewing(0)==nil or not G.crew_taking(0)then return false end
if OF.util.is_host()then return G.pass_zoom(network_global_index_from_local(0))end
return OF.util.send_to_host({ofp=G.PACKET_ZOOM_ASK})end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil then return end
if data.ofp==G.PACKET_ZOOM_ASK then
local cA,b7=OF.util.asked_by(data)if b7==nil then return end
if OF.util.asks(OF.net,"do_budget")and cA~=nil and not OF.net.do_budget(cA)then return end
G.pass_zoom(b7)elseif data.ofp==G.PACKET_ZOOM then
if OF.util.from_host_effect(data)then
G.zoomOwed=math.min(G.ZOOM_OWED_MOST,G.zoomOwed+1)end
end
end,{group="FREE"})
function G.pay_zoom(m)if m==nil or m.playerIndex~=0 or G.zoomOwed<=0 then return false end
G.zoomOwed=G.zoomOwed-1
if OF.util.optional("camera_config_is_free_cam_enabled",false)~=true then return false end
local c=m.controller
if c==nil then return false end
c.buttonPressed=bL(tonumber(c.buttonPressed)or 0,R_TRIG)return true
end
hook_event(HOOK_MARIO_UPDATE,G.pay_zoom,{group="FREE",seat=OF.LOCAL_MARIO})
local function cB()
local m=gMarioStates[0]
local f_=gNetworkPlayers[0]if m==nil or f_==nil or m.pos==nil then
return nil,"Nothing is loaded to save."end
if not f_.currAreaSyncValid then
return nil,"Wait for the level to finish loading."end
return{level=f_.currLevelNum,area=f_.currAreaIndex,act=f_.currActNum,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y,health=m.health,coins=m.numCoins,}end
local ae={}
local T=nil
local J={from=nil,at=nil,running=false,frames=0,best=nil,last=nil,auto=true,wasAt=nil,reload=G.RELOAD_DEFAULT}
local aO=false
local aH=0
local dZ=(TIME_STOP_ENABLED or 0x02)|(TIME_STOP_MARIO_AND_DOORS or 0x08)|(TIME_STOP_ALL_OBJECTS or 0x10)
local bR=0x7F
function G.state(gW)return ae[gW]end
function G.drill_state()return J
end
function G.is_frozen()return aO
end
local function b8(dE)if dE<1 or dE>G.SLOTS then return end
local s=ae[dE]if s==nil then
OF.util.store(a2..tostring(dE),"")return
end
OF.util.store(a2..tostring(dE),table.concat({math.floor(s.level),math.floor(s.area),math.floor(s.act),math.floor(s.x),math.floor(s.y),math.floor(s.z),math.floor(s.yaw),math.floor(s.health),math.floor(s.coins),}," "))end
local function c4()for f0=1,G.SLOTS do
local line=OF.store.load(a2..tostring(f0),"")if line~=nil and line~=""then
local n={}for word in string.gmatch(line,"%S+")do
table.insert(n,tonumber(word))end
if#n==9 and n[9]~=nil then
ae[f0]={level=n[1],area=n[2],act=n[3],x=n[4],y=n[5],z=n[6],yaw=n[7],health=n[8],coins=n[9]}end
end
end
end
hook_event(HOOK_ON_MODS_LOADED,function()c4()end,{group="FREE"})G.HAND_PACKET="handstate"G.received=nil
local function eU(s)return{l=math.floor(s.level),a=math.floor(s.area),c=math.floor(s.act or 0),x=math.floor(s.x),y=math.floor(s.y),z=math.floor(s.z),w=math.floor(s.yaw or 0)}end
local function bV(data,cC)for _,field in ipairs({"l","a","c","x","y","z","w"})do
if type(data[field])~="number"or not OF.finite(data[field])then return false end
end
G.received={from=cC,state={level=data.l,area=data.a,act=data.c,x=data.x,y=data.y,z=data.z,yaw=data.w,placeOnly=true},}
local gX=OF.util.local_from_global(cC)
local who=gX~=nil and gNetworkPlayers[gX]~=nil
and OF.util.name_safe(gNetworkPlayers[gX].name)or OF.lang.t("Somebody")
OF.notify.show(OF.lang.fill("@ handed you a practice state",who),"info",5)return true
end
G.take_hand=bV
function G.hand_state(fd,bW)fd=math.floor(tonumber(fd)or 1)
local s=ae[fd]if s==nil then return false,"That slot is empty."end
if not OF.perms.can("teleport_self")then
return false,"Your rank cannot do that.","teleport_self"end
local target=OF.util.local_from_global(bW)if target==nil or target==0 then
return false,"They have left the lobby."end
local dF=eU(s)dF.ofp=G.HAND_PACKET
dF.t=bW
if OF.util.is_host()then
dF.f=network_global_index_from_local(0)if not OF.util.send_to_player(target,dF)then
return false,"They are not ready to be sent anything yet."end
elseif not OF.util.send_to_host(dF)then
return false,"No host to ask yet - try again in a second."end
return true
end
local dc
function G.go_to_received()
local got=G.received
if got==nil then return false,"Nobody has handed you a state."end
return dc(got.state,nil)end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.HAND_PACKET then return end
if OF.util.is_host()then
local bN,dG=OF.util.asked_by(data)if dG==nil then return end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(bN)then return end
if OF.perms.tier(bN)<OF.perms.required("teleport_self",bN)then return end
local target=OF.util.local_from_global(data.t)if target==nil then return end
if target==0 then
bV(data,dG)return
end
local gY={ofp=G.HAND_PACKET,f=dG,l=data.l,a=data.a,c=data.c,x=data.x,y=data.y,z=data.z,w=data.w}if not OF.util.send_to_player(target,gY)then return end
return
end
if not OF.util.from_host_effect(data)then return end
bV(data,data.f)end,{group="FREE"})
function G.save_state(cP)cP=math.floor(tonumber(cP)or 1)if cP<1 or cP>G.SLOTS then
return false,"There is no slot with that number."end
if not OF.perms.can("teleport_self")then
return false,"Your rank cannot do that.","teleport_self"end
local s,why=cB()if s==nil then return false,why end
ae[cP]=s
b8(cP)return true
end
function G.clear_state(dH)dH=math.floor(tonumber(dH)or 1)if ae[dH]==nil then return false,"That slot is empty."end
ae[dH]=nil
b8(dH)return true
end
dc=function(s,gZ)if s==nil then return false,"There is nowhere to go back to."end
if not OF.perms.can("teleport_self")then
return false,"Your rank cannot do that.","teleport_self"end
local g_=gNetworkPlayers[0]if g_==nil then return false,"Nothing is loaded."end
T={state=s,slot=gZ,waited=0}if g_.currLevelNum~=s.level or g_.currAreaIndex~=s.area then
if not OF.util.asks(OF.net,"warp_local")then
T=nil
return false,"This build cannot warp."end
if not OF.net.warp_local(s.level,s.area,s.act)then
T=nil
return false,"There is no way into that part of the level."end
end
return true
end
function G.load_state(ex)ex=math.floor(tonumber(ex)or 1)
local s=ae[ex]if s==nil then return false,"That slot is empty."end
return dc(s,ex)end
local function cQ()if T==nil then return end
local gp=gNetworkPlayers[0]
local m=gMarioStates[0]
local s=T.state
T.waited=T.waited+1
if gp==nil or m==nil then return end
if gp.currLevelNum==s.level and gp.currAreaIndex==s.area
and gp.currAreaSyncValid then
if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(s.x,s.y,s.z,s.yaw)else
m.pos.x,m.pos.y,m.pos.z=s.x,s.y,s.z
m.faceAngle.y=s.yaw
end
if not s.placeOnly then
m.health=s.health
m.numCoins=s.coins
m.hurtCounter=0
m.healCounter=0
end
T=nil
return
end
if T.waited>600 then
T=nil
OF.notify.show("That state could not be reached","bad",5)end
end
function G.reset()if J.from~=nil then
ae[0]=J.from
return G.load_state(0)end
for f1=1,G.SLOTS do
if ae[f1]~=nil then return G.load_state(f1)end
end
if G.checkpoint()~=nil then return G.to_checkpoint()end
return false,"Save a state first."end
function G.drill_start()if not OF.perms.can("teleport_self")then
return false,"Your rank cannot do that.","teleport_self"end
local s,why=cB()if s==nil then return false,why end
local dI=J.at~=nil
and J.at.level==s.level and J.at.area==s.area
if not dI then J.at=nil end
if J.from==nil or J.from.x~=s.x or J.from.y~=s.y
or J.from.z~=s.z or not dI then
J.best=nil
J.last=nil
end
J.from=s
ae[0]=s
J.running=false
J.frames=0
return true
end
function G.drill_finish()
local m=gMarioStates[0]
local g0=gNetworkPlayers[0]if m==nil or g0==nil or m.pos==nil then
return false,"Nothing is loaded."end
if J.from==nil then return false,"Set the start first."end
J.at={level=g0.currLevelNum,area=g0.currAreaIndex,x=m.pos.x,y=m.pos.y,z=m.pos.z}return true
end
function G.drill_clear()J.from=nil
J.at=nil
J.running=false
J.frames=0
J.best=nil
J.last=nil
J.wasAt=nil
return true
end
function G.reload_stop()
local at=math.floor(tonumber(J.reload)or G.RELOAD_DEFAULT)if at<1 or at>#G.RELOAD_STOPS then at=G.RELOAD_DEFAULT end
return G.RELOAD_STOPS[at],at
end
function G.set_reload(at)at=math.floor(tonumber(at)or G.RELOAD_DEFAULT)if at<1 then at=#G.RELOAD_STOPS end
if at>#G.RELOAD_STOPS then at=1 end
J.reload=at
J.auto=(at~=G.RELOAD_PLAIN)return true
end
function G.drill_auto(on)return G.set_reload(on==true and#G.RELOAD_STOPS
or G.RELOAD_PLAIN)end
G.DRILL_REACH=150
local aD=3000
local b9=300
local function bf(m,h4,was)if m.health<G.ONE_WEDGE then return true end
if m.action==ACT_BUBBLED then return true end
if dt[m.action]==true then return true end
local here=h4.currLevelNum
if J.from~=nil and here~=J.from.level
and(J.at==nil or here~=J.at.level)then
return true
end
if was~=nil then
local dx,dy,dz=m.pos.x-was.x,m.pos.y-was.y,m.pos.z-was.z
if(dx*dx+dy*dy+dz*dz)>(aD*aD)then
return true
end
local spawn=m.spawnInfo~=nil and m.spawnInfo.startPos or nil
if spawn~=nil then
local hD,hE,nz=m.pos.x-spawn.x,m.pos.y-spawn.y,m.pos.z-spawn.z
local hF,hG,hH=was.x-spawn.x,was.y-spawn.y,was.z-spawn.z
if(hD*hD+hE*hE+nz*nz)<(b9*b9)and(hF*hF+hG*hG+hH*hH)>(aD*aD)then
return true
end
end
end
return false
end
G.attempt_is_over=bf
local function bX()ae[0]=J.from
local ok,why=G.load_state(0)if ok then return end
G.set_reload(G.RELOAD_PLAIN)
OF.notify.show("The drill could not put you back: @","bad",6,tostring(why))end
local function eV(m)if J.from==nil then return end
if T~=nil then
J.wasAt=nil
return
end
local fz=gNetworkPlayers[0]if fz==nil or m==nil or m.pos==nil then return end
local gq=J.wasAt
J.wasAt={x=m.pos.x,y=m.pos.y,z=m.pos.z}
local fB=fz.currLevelNum==J.from.level
and fz.currAreaIndex==J.from.area
if not J.running then
if fB then
local dx=m.pos.x-J.from.x
local dz=m.pos.z-J.from.z
if math.sqrt(dx*dx+dz*dz)>60 then
J.running=true
J.frames=0
end
end
return
end
J.frames=J.frames+1
if J.at~=nil and fz.currLevelNum==J.at.level
and fz.currAreaIndex==J.at.area then
local dx=m.pos.x-J.at.x
local dy=m.pos.y-J.at.y
local dz=m.pos.z-J.at.z
if math.sqrt(dx*dx+dy*dy+dz*dz)<G.DRILL_REACH then
J.last=J.frames
if J.best==nil or J.frames<J.best then
J.best=J.frames
end
J.running=false
OF.notify.show("@ frames","good",4,tostring(J.frames))if G.reload_stop().onFinish==true then bX()end
return
end
end
if G.reload_stop().onDeath==true
and bf(m,fz,gq)then
J.running=false
bX()end
end
local mark=nil
local eW=G.MARK_PLAIN
function G.mark_stop()
local at=math.floor(tonumber(eW)or G.MARK_PLAIN)if at<1 or at>#G.MARK_STOPS then at=G.MARK_PLAIN end
return G.MARK_STOPS[at],at
end
function G.set_mark(at)at=math.floor(tonumber(at)or G.MARK_PLAIN)if at<1 then at=#G.MARK_STOPS end
if at>#G.MARK_STOPS then at=1 end
eW=at
if at==G.MARK_PLAIN then mark=nil end
return true
end
function G.reset_screen()
local _,at=G.mark_stop()if at==G.MARK_PLAIN then return false end
return G.set_mark(G.MARK_PLAIN)end
function G.checkpoint()return mark
end
local function ca(m)if m==nil or m.pos==nil or m.floor==nil then return false end
local group=OF.util.action_group(m.action)if group~=OF.util.action_group(ACT_GROUP_STATIONARY)and group~=OF.util.action_group(ACT_GROUP_MOVING)then
return false
end
if OF.util.has_flag(m.action or 0,ACT_FLAG_INVULNERABLE)then return false end
if OF.util.has_flag(m.input or 0,INPUT_ABOVE_SLIDE)then return false end
if OF.util.has_flag(m.floor.flags or 0,SURFACE_FLAG_DYNAMIC)then return false end
if m.floor.object~=nil then return false end
return true
end
G.safe_ground=ca
local bg=nil
local aW=false
local function eX(m)
local dJ=G.mark_stop()if dJ.onScore==true then
local coins=m.numCoins or 0
if bg~=nil and coins>bg then aW=true end
bg=coins
if not aW then return false end
else
bg=nil
aW=false
if dJ.every==nil then
mark=nil
return false
end
end
local fe=gNetworkPlayers[0]if fe==nil or not fe.currAreaSyncValid then return false end
if mark~=nil and(mark.level~=fe.currLevelNum
or mark.area~=fe.currAreaIndex)then
mark=nil
end
if T~=nil then return false end
if cp()~=nil or R.on~=nil then return false end
if not ca(m)then return false end
if mark~=nil and dJ.every~=nil then
local dx,dy,dz=m.pos.x-mark.x,m.pos.y-mark.y,m.pos.z-mark.z
if(dx*dx+dy*dy+dz*dz)<(dJ.every*dJ.every)then
return false
end
end
aW=false
mark={level=fe.currLevelNum,area=fe.currAreaIndex,act=fe.currActNum,placeOnly=true,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y}return true
end
function G.to_checkpoint()if mark==nil then return false,"Nowhere has been safe yet."end
return dc(mark)end
function G.can_freeze()
local count=0
for _,_ in ipairs(OF.util.connected_players())do count=count+1 end
if count>1 then
return false,"Frame steps only work on your own, with nobody else here."end
if OF.util.binding("set_time_stop_flags")==nil then
return false,"This build cannot stop time."end
return true
end
function G.freeze(on)if on==true then
local may,why=G.can_freeze()if not may then return false,why end
aO=true
aH=0
return true
end
aO=false
aH=0
OF.util.optional("clear_time_stop_flags",nil,bR)return true
end
function G.step_frame()if not aO then return false,"Nothing is frozen."end
aH=2
return true
end
local function d_()if not aO then return end
if not G.can_freeze()then G.freeze(false)return end
if aH>0 then
aH=aH-1
OF.util.optional("clear_time_stop_flags",nil,bR)return
end
OF.util.optional("set_time_stop_flags",nil,dZ)end
local function cg(o)if o==nil then return nil end
for _,entry in ipairs(OF.util.connected_players())do
local other=gMarioStates[entry.localIndex]if other~=nil and other.marioObj~=nil and other.marioObj==o then
return entry.localIndex
end
end
return nil
end
local function c5(mine,dK)
local ch=network_global_index_from_local(mine)
local bq=network_global_index_from_local(dK)if ch==nil or bq==nil then return false end
if G.allows(G.CARRY)then
if G.holding(mine)==bq then return true end
if G.holding(dK)==ch then return true end
end
if G.allows(G.STAND)then
if G.perch_row(mine)==bq then return true end
if G.perch_row(dK)==ch then return true end
end
return false
end
hook_event(HOOK_ALLOW_INTERACT,function(m,o,dL)if dL~=INTERACT_PLAYER then return end
if m==nil or o==nil then return end
local dM=cg(o)if dM==nil or dM==m.playerIndex then return end
if c5(m.playerIndex,dM)then return false end
end,{group="FREE"})hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)bB(m)cz(m)end,{group="FREE",seat=OF.LOCAL_MARIO})hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if G.predictAt~=nil then G.predict_body(m)end
end,{group="FREE"})hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 or m.pos==nil then return end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then
O()return
end
if not G.allows(G.STAND)then O();return end
if G.holding(0)~=nil then O();return end
local cD=cp()if cD~=nil and cD~=bF
and G.allows(G.CARRY)then
O()return
end
cI(m)if R.on~=nil and m.controller~=nil then
local cR=m.controller.buttonPressed
if OF.util.has_flag(cR,A_BUTTON)then
ce(m)set_mario_action(m,ACT_JUMP,0)return
end
if OF.util.has_flag(cR,Z_TRIG)or OF.util.has_flag(cR,B_BUTTON)then
ce(m)return
end
end
if R.on==nil then
local found=ee(m)if found==nil then return end
local cE=G.still_there(found)if cE==nil then return end
local them=gMarioStates[cE]R.on=found
aP(found)R.x,R.y,R.z=them.pos.x,them.pos.y,them.pos.z
R.yaw=them.faceAngle.y
end
ck(m)end,{group="FREE",seat=OF.LOCAL_MARIO})
function G.follow_carrier(a0)if a0==nil or a0.pos==nil then return false end
if not G.allows(G.CARRY)then return false end
local fu=G.carrying(a0.playerIndex)if fu==nil then return false end
local p=OF.util.local_from_global(fu)if p==nil or p==a0.playerIndex then return false end
local them=gMarioStates[p]if them==nil or them.pos==nil or them.marioObj==nil then return false end
local x,y,z=ay(a0,them)if p==0 then
if aA==nil
or network_global_index_from_local(a0.playerIndex)~=aA then
return false
end
them.pos.x,them.pos.y,them.pos.z=x,y,z
local f2=them.marioObj
f2.oPosX,f2.oPosY,f2.oPosZ=x,y,z
aQ(them)return true
end
local dx,dy,dz=them.pos.x-x,them.pos.y-y,them.pos.z-z
if(dx*dx+dy*dy+dz*dz)>(av*av)then return false end
local fv=them.marioObj.header~=nil and them.marioObj.header.gfx or nil
if fv==nil then return false end
fv.pos.x,fv.pos.y,fv.pos.z=x,y,z
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.pos==nil then return end
G.follow_carrier(m)if m.playerIndex~=0 then ek(m);b2(m);return end
eQ(m)if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then
G.kickWas=nil
O()if G.held_by(0)~=nil then aB(nil)end
b5(m,false)return
end
G.kick_off(m)
local named=co()if named==nil then bF=nil end
local al=(named~=bF)and named or nil
local bh=al~=nil and G.still_there(al)or nil
local eY=m.controller~=nil
and OF.util.has_flag(m.controller.buttonPressed,A_BUTTON)and not(OF.util.asks(OF.perms,"is_muted_rank")and OF.perms.is_muted_rank(0))if bh~=nil and aC(bh)~=nil then
al,bh=nil,nil
end
if bh~=nil and not aE(bh)then al,bh=nil,nil end
if al~=nil and bh~=nil and G.allows(G.CARRY)and not eY then
if G.held_by(0)~=al then aB(al)end
aA=al
O()
local them=gMarioStates[bh]
local x,y,z=ay(them,m)m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
mario_set_forward_vel(m,0)m.faceAngle.y=them.faceAngle.y
aQ(m)if G.ACT_CARRIED~=nil and m.action~=G.ACT_CARRIED then
G.carrySeen=nil
set_mario_action(m,G.ACT_CARRIED,0)end
a9(m)set_character_animation(m,CHAR_ANIM_BEING_GRABBED)return
end
if al~=nil and eY then bF=al end
if G.held_by(0)~=nil then aB(nil)end
if aA~=nil then
local f3=G.still_there(aA)eK(m,f3~=nil and gMarioStates[f3]or nil)aA=nil
end
if aL>0 then aL=aL-1 end
local ff=G.holding(0)if ff~=nil then
local aw=G.still_there(ff)
local mine=network_global_index_from_local(0)
local f4=aw~=nil and mine~=nil
and G.holding(aw)==mine and ff<mine
if aw==nil or f4 or not G.allows(G.CARRY)or not aE(aw)then
ag(nil)aL=aJ
elseif m.controller~=nil
and OF.util.has_flag(m.controller.buttonPressed,B_BUTTON)then
ag(nil)aL=aJ
else
if G.held_by(aw)==mine then
br=0
else
br=br+1
if br>=df then
ag(nil)aL=aJ
br=0
end
end
local them=gMarioStates[aw]
local h5,h6,h7=ay(m,them)
local dx,dy,dz=them.pos.x-h5,them.pos.y-h6,them.pos.z-h7
if(dx*dx+dy*dy+dz*dz)>(av*av)then
aZ=aZ+1
if aZ>=c1 then
ag(nil)aL=aJ
aZ=0
end
else
aZ=0
end
end
elseif aL==0 and G.allows(G.CARRY)then
aZ=0
br=0
local cS=G.grabbing(m)if cS~=nil and G.still_there(cS)~=nil then
ag(cS)end
end
b5(m,G.carrying(0)~=nil)bt(m)if G.allows(G.STAND)and ck(m)then cl(m)end
eN(m)eX(m)end,{group="FREE"})G.parked={}
local bY=false
function G.lobby_busy()
local g1=OF.gamemodes
if OF.util.asks(g1,"state")and g1.state()~=g1.OFF then return true end
if OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()then return true end
if OF.util.asks(OF.mapvote,"running")and OF.mapvote.running()then return true end
if OF.util.asks(OF.vote,"current")then
local q=OF.vote.current()if q~=nil and(q.kind=="playlist"or q.kind=="rematch")then return true end
end
return false
end
local function bi(cb)
local at=OF.util.local_from_global(tonumber(cb))
local gr=at~=nil and gNetworkPlayers[at]or nil
if gr==nil or not gr.connected or gr.globalIndex~=cb then return nil end
return gr.name
end
function G.park_crews()if not OF.util.is_host()then return 0 end
local count=0
for _,entry in ipairs(OF.util.connected_players())do
local at=entry.localIndex
local ey=G.crewing(at)if ey~=nil then
local fg=network_global_index_from_local(at)table.insert(G.parked,{seat=fg,body=ey,take=G.crew_taking(at),seatName=bi(fg),bodyName=bi(ey),})
OF.util.publish_row(at,"ofCrew",nil)count=count+1
for _,who in ipairs({fg,ey})do
OF.notify.send_to(who,"Steering paused for the round - it comes back after.","info",5)end
end
end
return count
end
function G.resume_crews()if not OF.util.is_host()then return 0 end
local back=0
local list=G.parked
G.parked={}for _,p in ipairs(list)do
local dN,dO=bi(p.seat),bi(p.body)
local eZ=OF.util.local_from_global(p.seat)
local e_=OF.util.local_from_global(p.body)
local gs=eZ~=nil and e_~=nil
and not OF.groups.same(eZ,e_)if dN~=nil and dN==p.seatName and dO~=nil
and dO==p.bodyName and not gs
and G.crew_up(p.seat,p.body,p.take)==true then
back=back+1
for _,who in ipairs({p.seat,p.body})do
OF.notify.send_to(who,"Steering is back.","info",4)end
end
end
return back
end
function G.forget_parked(cc)
local keep={}for _,p in ipairs(G.parked)do
if p.seat~=cc and p.body~=cc then table.insert(keep,p)end
end
G.parked=keep
end
function G.steer_hold()if not OF.util.is_host()then return end
local fh=G.lobby_busy()if fh and not bY then
G.park_crews()elseif bY and not fh and#G.parked>0 then
G.resume_crews()end
bY=fh
end
hook_event(HOOK_UPDATE,function()G.ready()d_()G.steer_hold()cQ()eV(gMarioStates[0])end,{group="FREE"})hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_crew_press()G.forget_riding()end,{group="FREE"})hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
if R.on~=nil
and R.on==network_global_index_from_local(m.playerIndex)then
O()end
if G.holding(0)==network_global_index_from_local(m.playerIndex)then
ag(nil)end
if G.held_by(0)==network_global_index_from_local(m.playerIndex)then
aB(nil)end
if G.perch_row(0)==network_global_index_from_local(m.playerIndex)then
aP(nil)end
if not OF.util.is_host()then return end
local ez=network_global_index_from_local(m.playerIndex)for _,entry in ipairs(OF.util.connected_players())do
if G.roped_to(entry.localIndex)==ez then
OF.util.publish_row(entry.localIndex,"ofRope",nil)end
if G.bonded_to(entry.localIndex)==ez then
OF.util.publish_row(entry.localIndex,"ofBond",nil)end
if G.crewing(entry.localIndex)==ez then
OF.util.publish_row(entry.localIndex,"ofCrew",nil)end
end
OF.util.publish_row(m.playerIndex,"ofRope",nil)
OF.util.publish_row(m.playerIndex,"ofBond",nil)
OF.util.publish_row(m.playerIndex,"ofCrew",nil)G.forget_parked(ez)end,{group="FREE"})
function G.set_switch(bit,on)if not OF.util.is_host()then
return OF.net.host_does("together",bit,on and 1 or 0)end
bit=math.floor(tonumber(bit)or 0)if bit~=G.STAND and bit~=G.CARRY and bit~=G.ROPE
and bit~=G.KICKOFF then
return false,"There is no such switch."end
local now=G.switches()
local wanted
if on then
wanted=OF.util.has_flag(now,bit)and now or(now+bit)else
wanted=OF.util.has_flag(now,bit)and(now-bit)or now
end
OF.util.publish("ofTogether",wanted)return true
end
function G.set_rope(dd)if not OF.util.is_host()then
return OF.net.host_does("rope",math.floor(tonumber(dd)or 0),0)end
dd=OF.util.clamp(math.floor(tonumber(dd)or G.ROPE_DEFAULT),G.ROPE_MIN,G.ROPE_MAX)
OF.util.publish("ofRopeLen",dd)return true
end
local function dP(key,list,at,gt)at=math.floor(tonumber(at)or gt)if at<1 then at=#list end
if at>#list then at=1 end
OF.util.publish(key,at)return true
end
function G.set_bite(at)if not OF.util.is_host()then
return OF.net.host_does("ropebite",math.floor(tonumber(at)or 0),0)end
return dP(G.BITE_KEY,G.BITE_STOPS,at,G.BITE_PLAIN)end
function G.set_toss(at)if not OF.util.is_host()then
return OF.net.host_does("toss",math.floor(tonumber(at)or 0),0)end
return dP(G.TOSS_KEY,G.TOSS_STOPS,at,G.TOSS_PLAIN)end
function G.pair_up()if not OF.util.is_host()then return OF.net.host_does("pairup")end
local order={}for _,entry in ipairs(OF.util.connected_players())do
table.insert(order,network_global_index_from_local(entry.localIndex))end
table.sort(order)if#order<2 then return false,"There is nobody to tie you to."end
local fi=0
local at=1
while at+1<=#order do
if G.tie(order[at],order[at+1])then fi=fi+1 end
at=at+2
end
if at==#order then G.tie(order[at],nil)end
return true,nil,fi
end
function G.cut_all()if not OF.util.is_host()then return OF.net.host_does("cutall")end
local cut=0
for _,entry in ipairs(OF.util.connected_players())do
if G.roped_to(entry.localIndex)~=nil then
OF.util.publish_row(entry.localIndex,"ofRope",nil)cut=cut+1
end
end
local why=nil
if G.allows(G.ROPE)then
local ok,refused=G.set_switch(G.ROPE,false)if ok then cut=cut+1 else why=refused end
end
return true,why,cut
end
function G.tie(eb,cT)if not OF.util.is_host()then
return false,"Only the host can tie players together."end
local a=OF.util.local_from_global(tonumber(eb))if a==nil then return false,"They have left the lobby."end
local was=G.roped_to(a)if was~=nil then
local other=OF.util.local_from_global(was)if other~=nil then OF.util.publish_row(other,"ofRope",nil)end
end
if cT==nil then
OF.util.publish_row(a,"ofRope",nil)return true
end
local b=OF.util.local_from_global(tonumber(cT))if b==nil then return false,"They have left the lobby."end
if a==b then return false,"Nobody can be tied to themselves."end
local f5=G.roped_to(b)if f5~=nil then
local other=OF.util.local_from_global(f5)if other~=nil then OF.util.publish_row(other,"ofRope",nil)end
end
OF.util.publish_row(a,"ofRope",tonumber(cT))
OF.util.publish_row(b,"ofRope",tonumber(eb))return true
end
function G.share_health(b1,bC)if not OF.util.is_host()then return false,"Only the host can share a health bar."end
local a=OF.util.local_from_global(tonumber(b1))if a==nil then return false,"They have left the lobby."end
if bC==nil then
local was=G.bonded_to(a)if was==nil then return false,"They do not share a health bar."end
local other=OF.util.local_from_global(was)
OF.util.publish_row(a,"ofBond",nil)if other~=nil then OF.util.publish_row(other,"ofBond",nil)end
OF.notify.send_to(tonumber(b1),"Your health is your own again","info",5)if other~=nil then
OF.notify.send_to(was,"Your health is your own again","info",5)end
return true
end
local b=OF.util.local_from_global(tonumber(bC))if b==nil then return false,"They have left the lobby."end
if a==b then return false,"Nobody can share a health bar with themselves."end
if G.bonded_to(a)==tonumber(bC)then return true end
if G.bonded_to(a)~=nil or G.bonded_to(b)~=nil then
return false,"One of them already shares a health bar."end
OF.util.publish_row(a,"ofBond",tonumber(bC))
OF.util.publish_row(b,"ofBond",tonumber(b1))
OF.notify.send_to(tonumber(b1),"One bar between you now","good",6)
OF.notify.send_to(tonumber(bC),"One bar between you now","good",6)return true
end
function G.snapshot()
local _,g2=G.rope_bite()
local _,g3=G.toss()
local f6={switches=G.switches(),rope=G.rope_length(),bite=g2,toss=g3,ropes={},}for _,entry in ipairs(OF.util.connected_players())do
local hI=gNetworkPlayers[entry.localIndex]if hI~=nil then
f6.ropes[hI.globalIndex]=G.roped_to(entry.localIndex)end
end
return f6
end
function G.restore(bO)if not OF.util.is_host()then return 0 end
bO=type(bO)=="table"and bO or{}
local moved=0
local aj=math.floor(tonumber(bO.switches)or 0)
local most=G.STAND+G.CARRY+G.ROPE+G.KICKOFF
if aj>most and aj<=most+G.RETIRED_CAM_BITS then aj=aj%(most+1)end
if aj<0 or aj>most then aj=0 end
if aj~=G.switches()then
OF.util.publish("ofTogether",aj)moved=moved+1
end
local fw=OF.util.clamp(math.floor(tonumber(bO.rope)or G.ROPE_DEFAULT),G.ROPE_MIN,G.ROPE_MAX)if fw~=G.rope_length()then
OF.util.publish("ofRopeLen",fw)moved=moved+1
end
local a6=math.floor(tonumber(bO.bite)or G.BITE_PLAIN)if a6<1 or a6>#G.BITE_STOPS then
a6=G.BITE_PLAIN
end
local _,fC=G.rope_bite()if a6~=fC then
OF.util.publish(G.BITE_KEY,a6)moved=moved+1
end
local a7=math.floor(tonumber(bO.toss)or G.TOSS_PLAIN)if a7<1 or a7>#G.TOSS_STOPS then
a7=G.TOSS_PLAIN
end
local _,fD=G.toss()if a7~=fD then
OF.util.publish(G.TOSS_KEY,a7)moved=moved+1
end
local gu=type(bO.ropes)=="table"and bO.ropes or{}for _,entry in ipairs(OF.util.connected_players())do
local hJ=gNetworkPlayers[entry.localIndex]
local rope=nil
if hJ~=nil then rope=tonumber(gu[hJ.globalIndex])end
if rope~=G.roped_to(entry.localIndex)then
OF.util.publish_row(entry.localIndex,"ofRope",rope)moved=moved+1
end
end
return moved
end
function G.on_now()
local dQ={}for _,e0 in ipairs({{bit=G.STAND,name="standing on each other"},{bit=G.CARRY,name="carrying each other"},{bit=G.ROPE,name="everybody roped"},})do
if G.allows(e0.bit)then dQ[#dQ+1]=e0.name end
end
local eA=0
for _,entry in ipairs(OF.util.connected_players())do
if G.roped_to(entry.localIndex)~=nil then eA=eA+1 end
end
if eA>0 then dQ[#dQ+1]=OF.lang.fill("@ on a rope",eA)end
return dQ
end
local cF=false
function G.ready()if cF then return end
if not OF.util.asks(OF.net,"register_action")then return end
cF=true
OF.net.register_action("together","rules",function(gE,bit,on)if not OF.util.is_host()then return false,"Only the host."end
return G.set_switch(tonumber(bit),tonumber(on)==1)end)
OF.net.register_action("rope","rules",function(gF,gv)if not OF.util.is_host()then return false,"Only the host."end
return G.set_rope(tonumber(gv))end)
OF.net.register_action("ropebite","rules",function(gG,at)if not OF.util.is_host()then return false,"Only the host."end
return G.set_bite(tonumber(at))end)
OF.net.register_action("toss","rules",function(gH,at)if not OF.util.is_host()then return false,"Only the host."end
return G.set_toss(tonumber(at))end)
OF.net.register_action("pairup","teleport_other",function(gI)if not OF.util.is_host()then return false,"Only the host."end
return G.pair_up()end)
OF.net.register_action("cutall","teleport_other",function(gJ)if not OF.util.is_host()then return false,"Only the host."end
return G.cut_all()end)
local function a1(cX,d0)
local at=OF.util.local_from_global(tonumber(d0))if at==cX then return true end
return OF.util.may_touch(cX,at)end
OF.net.register_action("tie","teleport_other",function(cY,a,b)if not OF.util.is_host()then
return false,"Only the host can tie players together."end
local may,f7=a1(cY,a)if not may then return false,f7 end
if b~=nil and tonumber(b)~=nil then
local g4,g5=a1(cY,b)if not g4 then return false,g5 end
end
return G.tie(a,b)end)
OF.net.register_action("crew","teleport_other",function(cZ,a,b,c)if not OF.util.is_host()then
return false,"Only the host can put players on one Mario."end
local may,f8=a1(cZ,a)if not may then return false,f8 end
if b~=nil and tonumber(b)~=nil then
local g6,g7=a1(cZ,b)if not g6 then return false,g7 end
end
return G.crew_up(a,b,c=="take")end)
OF.net.register_action("bond","share_health",function(c_,a,b)if not OF.util.is_host()then
return false,"Only the host can share a health bar."end
local may,f9=a1(c_,a)if not may then return false,f9 end
if b~=nil and tonumber(b)~=nil then
local g8,g9=a1(c_,b)if not g8 then return false,g9 end
end
return G.share_health(a,tonumber(b))end)end
function G.summary(bP)
local parts={}
local ga=G.holding(bP)if ga~=nil then
local hK=OF.util.local_from_global(ga)
local hL=hK~=nil and gNetworkPlayers[hK]or nil
table.insert(parts,OF.lang.fill("carrying @",
OF.util.plain(hL~=nil and hL.name or"somebody")))end
local rope=G.roped_to(bP)if rope~=nil then
local hM=OF.util.local_from_global(rope)
local hN=hM~=nil and gNetworkPlayers[hM]or nil
table.insert(parts,OF.lang.fill("roped to @",
OF.util.plain(hN~=nil and hN.name or"somebody")))end
local gb=G.bonded_to(bP)if gb~=nil then
local hO=OF.util.local_from_global(gb)
local hP=hO~=nil and gNetworkPlayers[hO]or nil
table.insert(parts,OF.lang.fill("one bar with @",
OF.util.plain(hP~=nil and hP.name or"somebody")))end
if#parts==0 then return nil end
return table.concat(parts,", ")end
function G.tie_candidates(cG)
local out={}if cG==nil then return out end
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=cG and entry.localIndex~=0 then
table.insert(out,entry)end
end
return out
end
function G.build_tie_page(panel)
local aX=OF.util.local_from_global(panel.selected)if aX==nil then
return{panel.label_row(OF.lang.t("They have left the lobby.")),panel.back_row(),}end
local name=OF.util.name_safe(gNetworkPlayers[aX].name)
local rows={panel.label_row(
OF.lang.fill("Tie @ to which player?",name))}
local d1=network_global_index_from_local(aX)for _,entry in ipairs(G.tie_candidates(aX))do
local other=network_global_index_from_local(entry.localIndex)
local r,g,b=OF.util.name_colour()table.insert(rows,panel.gated_row("teleport_other",entry.np.name,r,g,b,function()
OF.util.report(OF.net.host_does("tie",d1,other))panel.go("player")end))end
table.insert(rows,panel.back_row())return rows
end
function G.bond_candidates(cH)
local out={}if cH==nil then return out end
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=cH and G.bonded_to(entry.localIndex)==nil then
table.insert(out,entry)end
end
return out
end
function G.build_bond_page(panel)
local aY=OF.util.local_from_global(panel.selected)if aY==nil then
return{panel.label_row(OF.lang.t("They have left the lobby.")),panel.back_row(),}end
local name=OF.util.name_safe(gNetworkPlayers[aY].name)
local rows={panel.label_row(
OF.lang.fill("Share @'s health bar with which player?",name))}
local d2=network_global_index_from_local(aY)for _,entry in ipairs(G.bond_candidates(aY))do
local other=network_global_index_from_local(entry.localIndex)
local r,g,b=OF.util.name_colour()table.insert(rows,panel.gated_row("share_health",entry.np.name,r,g,b,function()
OF.util.report(OF.net.host_does("bond",d2,other))panel.go("player")end))end
table.insert(rows,panel.back_row())return rows
end
function G.build_rows(panel,X)
local rows={}if X==nil or X==0 then return rows end
local ha=gNetworkPlayers[X]if ha==nil or not ha.connected then return rows end
local name=OF.util.name_safe(ha.name)
local N=network_global_index_from_local(X)
local rope=G.roped_to(X)if rope~=nil then
table.insert(rows,panel.gated_confirm_row("teleport_other","untie"..tostring(N),
OF.lang.fill("Cut @'s rope",name),255,180,120,function()
OF.util.report(OF.net.host_does("tie",N,nil))end))else
table.insert(rows,panel.gated_confirm_row("teleport_other","tie"..tostring(N),
OF.lang.fill("Tie @ to me",name),180,220,255,function()
OF.util.report(OF.net.host_does("tie",N,network_global_index_from_local(0)))end))if#G.tie_candidates(X)>0 then
table.insert(rows,panel.with_help(panel.gated_row("teleport_other",
OF.lang.fill("Tie @ to somebody else...",name),180,220,255,function()panel.go("tie")end),
OF.lang.t("two other players, tied to each other rather than to you")))end
end
local fj=G.crewing(X)==network_global_index_from_local(0)
local eB=G.crewing(0)==N
if fj then
table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","uncrew"..tostring(N),
OF.lang.fill("Take @ off my Mario",name),255,180,120,function()
OF.util.report(OF.net.host_does("crew",N,nil))end),OF.lang.t("they get their own body and their own camera back")))elseif eB then
table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","uncrewme"..tostring(N),
OF.lang.fill("Stop steering @'s Mario",name),255,180,120,function()
OF.util.report(OF.net.host_does("crew",network_global_index_from_local(0),nil))end),OF.lang.t("you get your own body and your own camera back")))else
table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","crew"..tostring(N),
OF.lang.fill("Put @ on my Mario",name),180,220,255,function()
OF.util.report(OF.net.host_does("crew",N,network_global_index_from_local(0)))end),OF.lang.t("their stick is added to yours and the sum is capped; any one press counts")))table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","crewme"..tostring(N),
OF.lang.fill("Steer @'s Mario",name),180,220,255,function()
OF.util.report(OF.net.host_does("crew",network_global_index_from_local(0),N,"take"))end),OF.lang.t("you take their Mario over and see through it; yours stands still")))end
local ec=G.bonded_to(X)if ec~=nil then
local pi=OF.util.local_from_global(ec)
local gw=pi~=nil and gNetworkPlayers[pi]~=nil
and OF.util.name_safe(gNetworkPlayers[pi].name)or OF.lang.t("somebody")table.insert(rows,panel.with_help(panel.gated_confirm_row("share_health","unbond"..tostring(N),
OF.lang.fill("Untie @'s health",name),255,180,120,function()
OF.util.report(OF.net.host_does("bond",N,nil))end),OF.lang.fill("@ and @ each get their own bar back",name,gw)))elseif#G.bond_candidates(X)>0 then
table.insert(rows,panel.with_help(panel.gated_row("share_health",
OF.lang.fill("Share @'s health bar with...",name),180,255,200,
function()panel.go("bond")end),
OF.lang.t("pick a second player; the two of them get one bar at once")))end
for fk=1,G.SLOTS do
local s=ae[fk]if s~=nil then
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("teleport_self",
OF.lang.fill("Hand @ your practice slot @",name,fk),220,220,200,function()if OF.util.report(G.hand_state(fk,N))then
OF.notify.show(OF.lang.fill("Handed to @",name),"good",3)end
end),
OF.util.level_name(s.level,s.area)or OF.lang.t("somewhere")),
OF.lang.t("they get the place as an offer, and go there when they choose")))end
end
local caught=G.summary(X)if caught~=nil then
table.insert(rows,panel.label_row("   "..caught))end
return rows
end
local function box(on)return OF.panel.tick(on,"")end
G.STAND_RUNGS={"a head is only a head","a head becomes a floor","and a body is a wall to kick off"}
function G.stand_rung()
local now=G.switches()if not OF.util.has_flag(now,G.STAND)then return 1 end
if OF.util.has_flag(now,G.KICKOFF)then return 3 end
return 2
end
function G.set_stand_rung(cU)cU=math.floor(tonumber(cU)or 1)if cU<1 or cU>3 then return false,"There is no such stop."end
local ok,why=G.set_switch(G.STAND,cU>=2)if not ok then return ok,why end
return G.set_switch(G.KICKOFF,cU>=3)end
function G.stand_row(panel)
local eC=G.stand_rung()
local row=panel.gated_row("rules",box(eC>1)..OF.lang.t("Stand on each other"),200,220,255,
function()
local ci=eC+1
if ci>3 then ci=1 end
OF.util.report(G.set_stand_rung(ci))end)row=panel.with_help(row,
OF.lang.t("a head becomes a floor; at the top stop A beside somebody in the air kicks off them"))if eC>1 then
row=panel.level_right(row,true,OF.lang.t(G.STAND_RUNGS[eC]))end
return row
end
G.KICK_REACH=90
G.KICK_HIGH=110
function G.kick_off(m)
local was=G.kickWas
G.kickWas=m.action
if not G.allows(G.STAND)or not G.allows(G.KICKOFF)then return false end
if was~=m.action then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or(1<<11))then return false end
if m.action==ACT_WALL_KICK_AIR then return false end
if not OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then return false end
for i=1,(MAX_PLAYERS or 16)-1 do
local other=gMarioStates[i]
local hQ=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if other~=nil and hQ~=nil and hQ.connected and aE(i)and OF.groups.beside(i)then
local dx,dz=m.pos.x-other.pos.x,m.pos.z-other.pos.z
local dy=m.pos.y-other.pos.y
if dx*dx+dz*dz<G.KICK_REACH*G.KICK_REACH
and dy>-40 and dy<G.KICK_HIGH then
m.faceAngle.y=atan2s(dz,dx)set_mario_action(m,ACT_WALL_KICK_AIR,0)G.kickWas=m.action
return true
end
end
end
return false
end
G.RETIRED_CAM_BITS=16+32+64
function G.build_page(panel)
local rows={}table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The rope")),"an invisible line between players that neither of them can walk past"))table.insert(rows,panel.gated_row("rules",box(G.allows(G.ROPE))..OF.lang.t("Everybody roped together"),200,220,255,
function()
OF.util.report(G.set_switch(G.ROPE,not G.allows(G.ROPE)))end))rows[#rows]=panel.with_help(rows[#rows],
OF.lang.t("nobody in the lobby can get further from the rest than the rope"))
local rope=G.rope_length()
local steps=math.floor((G.ROPE_MAX-G.ROPE_MIN)/G.ROPE_STEP)
local named=G.rope_name(rope)table.insert(rows,panel.with_right(panel.with_slider(panel.gated_row("rules",named~=nil and OF.lang.fill("How far apart: @",OF.lang.t(named))or OF.lang.fill("How far apart: @",tostring(rope)),200,220,255,function()
local wanted=G.ROPE_STOPS[1].units
for _,gc in ipairs(G.ROPE_STOPS)do
if gc.units>rope then
wanted=gc.units
break
end
end
OF.util.report(G.set_rope(wanted))end),math.floor((rope-G.ROPE_MIN)/G.ROPE_STEP),steps,
function(value)
OF.util.report(G.set_rope(G.ROPE_MIN+value*G.ROPE_STEP))end),tostring(rope)))rows[#rows]=panel.with_help(rows[#rows],
OF.lang.t("press for the next named length, drag for anything between"))
local hb,e1=G.rope_bite()table.insert(rows,panel.with_help(panel.with_slider(panel.gated_row("rules",
OF.lang.fill("At the end of the rope it: @",OF.lang.t(hb.name)),200,220,255,
function()OF.util.report(G.set_bite(e1+1))end),e1-1,#G.BITE_STOPS-1,
function(value)OF.util.report(G.set_bite(value+1))end),
OF.lang.t("what the rope does to somebody who reaches the end of it")))table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","pairup",OF.lang.t("Tie the lobby into pairs"),180,220,255,
function()
local ok,why,gd=G.pair_up()if OF.util.report(ok,why)and type(gd)=="number"then
OF.notify.show("Tied the lobby into @ pair(s).","info",4,tostring(gd))end
end),OF.lang.t("two by two")))table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","cutall",OF.lang.t("Cut every rope"),255,180,120,
function()
local ok,why,cut=G.cut_all()if OF.util.report(ok,why)and type(cut)=="number"then
OF.notify.show("Cut @ rope(s).","info",4,tostring(cut))if why~=nil then OF.util.report(false,why)end
end
end),
OF.lang.t("unties everybody at once, however they were tied")))table.insert(rows,panel.label_row(
OF.lang.t("   Tie two players from a player's own page.")))table.insert(rows,panel.label_row(
OF.lang.t("   To swap two players, open one of them in the list behind this page.")))if OF.util.asks(OF.swap,"build_room_rows")then
for _,r in ipairs(OF.swap.build_room_rows(panel))do table.insert(rows,r)end
end
if OF.util.asks(OF.swap,"build_timer_row")then
local fx=OF.swap.build_timer_row(panel)if fx~=nil then table.insert(rows,fx)end
end
if type(panel.pop_gather)=="function"then
rows=panel.pop_gather(rows,{panel.text_is(OF.lang.t("Tie the lobby into pairs")),panel.text_is(OF.lang.t("Cut every rope")),},OF.lang.t("Ropes..."),OF.lang.t("tie the lobby two by two, or untie everybody at once"))end
table.insert(rows,panel.back_row())return rows
end
function G.build_practice(panel)
local rows={}table.insert(rows,panel.label_row(
OF.lang.t("Save where you are standing, and drill the bit you keep losing.")))
local bQ={}for cV=1,G.SLOTS do
local s=ae[cV]
local text=OF.lang.fill("Slot @",tostring(cV))
local hc=s==nil and OF.lang.t("empty")or(OF.util.level_name(s.level,s.area)or OF.lang.t("somewhere"))
local cW=panel.with_right(panel.gated_row("teleport_self",text,220,220,200,
function()if ae[cV]==nil then
OF.util.report(G.save_state(cV))else
OF.util.report(G.load_state(cV))end
end),hc)if cW.action~=nil and s~=nil then
cW.altAction=function()
OF.util.report(G.save_state(cV))end
end
table.insert(bQ,panel.with_help(cW,s==nil and"stand where you want to come back to, and press"or"press to go there, tick to save over it"))end
if#bQ>1 and type(panel.pop_row)=="function"then
local dR=0
for hd=1,G.SLOTS do if ae[hd]~=nil then dR=dR+1 end end
table.insert(rows,panel.with_help(panel.with_right(panel.pop_row(OF.lang.t("Save states..."),bQ),
OF.lang.fill("@ of @",tostring(dR),tostring(G.SLOTS))),"four places to come back to: press one to go there, Z to save over it"))else
for _,r in ipairs(bQ)do table.insert(rows,r)end
end
if G.received~=nil then
local got=G.received.state
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("teleport_self",OF.lang.t("The state you were handed"),220,220,200,
function()OF.util.report(G.go_to_received())end),
OF.util.level_name(got.level,got.area)or OF.lang.t("somewhere")),
OF.lang.t("press to go there - the place only, your meter stays yours")))end
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",
OF.lang.t("Put me back now"),220,220,200,
function()OF.util.report(G.reset())end),"the drill's start, then a saved state, then the checkpoint"))
local fl,c0=G.mark_stop()table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(panel.row(OF.lang.t("Remember where I last stood"),220,220,200,
function()OF.util.report(G.set_mark(c0+1))end),
OF.lang.t(fl.name)),c0-1,#G.MARK_STOPS-1,
function(value)OF.util.report(G.set_mark(value+1))end),
OF.lang.t("anything that ends your attempt puts you here, not at the door")))
local kept=G.checkpoint()if kept~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("   Kept in @",
OF.util.level_name(kept.level,kept.area)or OF.lang.t("somewhere"))))end
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",J.from==nil and OF.lang.t("Start a drill here")or OF.lang.t("Move the drill's start here"),220,220,200,
function()OF.util.report(G.drill_start())end),
OF.lang.t("where the clock starts, and where you are put back to")))if J.from~=nil then
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",
OF.lang.t("The drill ends here"),220,220,200,
function()OF.util.report(G.drill_finish())end),"where the clock stops - reaching it counts the frames it took"))
local back,e2=G.reload_stop()table.insert(rows,panel.with_help(panel.with_slider(panel.gated_row("teleport_self",
OF.lang.fill("Put me back: @",OF.lang.t(back.name)),220,220,200,
function()OF.util.report(G.set_reload(e2+1))end),e2-1,#G.RELOAD_STOPS-1,
function(value)OF.util.report(G.set_reload(value+1))end),
OF.lang.t("drill a landing without losing the run, or a survival without being sent back")))table.insert(rows,panel.label_row(OF.lang.fill("   Last @, best @",J.last~=nil and(tostring(J.last)..OF.lang.t(" frames"))or OF.lang.t("nothing yet"),J.best~=nil and(tostring(J.best)..OF.lang.t(" frames"))or OF.lang.t("nothing yet"))))table.insert(rows,panel.with_help(panel.confirm_row("drillclear",
OF.lang.t("Forget the drill"),255,180,120,
function()OF.util.report(G.drill_clear())end),
OF.lang.t("takes the start, the finish and both times away")))end
local may,why=G.can_freeze()if may then
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",box(aO)..OF.lang.t("Stop time"),220,220,200,
function()OF.util.report(G.freeze(not aO))end),
OF.lang.t("the level holds still so a landing can be read frame by frame")))if aO then
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",
OF.lang.t("One frame"),220,220,200,
function()OF.util.report(G.step_frame())end),
OF.lang.t("lets exactly one frame through, then stops again")))end
else
table.insert(rows,panel.label_row("   "..tostring(why)))end
table.insert(rows,panel.back_row())return rows
end
