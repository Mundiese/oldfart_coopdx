OF=OF or{}
OF.koshield=OF.koshield or{}
local G=OF.koshield
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local T=ACT_FLAG_STATIONARY or(1<<9)
local aT=ACT_FLAG_MOVING or(1<<10)
local aJ=ACT_FLAG_AIR or(1<<11)
local O=ACT_FLAG_INTANGIBLE or(1<<12)
local ao=ACT_FLAG_CUSTOM_ACTION or(1<<30)G.ACT_SHIELD=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|T)G.ACT_DODGE=at_load("allocate_mario_action",(ACT_GROUP_MOVING or(1<<6))|aT|O)G.ACT_AIRDODGE=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or(2<<6))|aJ|O)G.HP=60
G.DRAIN=0.56
G.REGEN=0.14
G.HIT_COST=0.7
G.STUN_BASE=1
G.STUN_PER_DAMAGE=0.2
G.STUN_MOST=8
G.PUSH_PER_DAMAGE=1.6
G.AFTER_BREAK=30
G.BROKEN_FRAMES=120
G.STICK=40
G.REST=24
G.FLICK=4
G.DODGE_FRAMES=10
G.ROLL_SPEED=40
G.ROLL_FRAMES=12
G.ROLL_SLIDE=4
G.AIR_SPEED=30
G.AIR_FRAMES=10
G.STALE_WINDOW=60
G.STALE_STEP=2
G.STALE_MOST=3
G.SWING_FRAMES=15
local function ae(m,bK,f,fallback)if OF.util.asks(OF.kokit,"wear")and OF.kokit.wear(m,bK,f)then return true end
OF.util.optional("set_mario_animation",nil,m,fallback)return false
end
local aY=MARIO_ANIM_FIRST_PERSON or 0xC0
local a5=MARIO_ANIM_CROUCHING or 0x98
local a6=MARIO_ANIM_FORWARD_SPINNING or 0x6A
local bf=MARIO_ANIM_FORWARD_SPINNING_FLIP or 0x6B
local J={hp=60,broken=0,helpless=false,stickRest=0,stickRestY=0,lastDodge=-1000,stale=0,clock=0,swings={},crouchHeld=false,stun=0,push=0,pushYaw=0,}
local function api()return OF.gm_ko_api
end
function G.on()return OF.gamemodes.option_now("d")~="n"end
function G.helpless()return J.helpless==true end
function G.state()return{hp=J.hp,broken=J.broken,helpless=J.helpless,stale=J.stale,stun=J.stun}end
local function aZ()J.hp=G.HP
J.broken=0
J.helpless=false
J.stale=0
J.lastDodge=-1000
J.swings={}J.crouchHeld=false
J.stun,J.push=0,0
end
function G.dodge_frames(bn)
local base=bn and G.ROLL_FRAMES or G.DODGE_FRAMES
return math.max(4,base-G.STALE_STEP*J.stale)end
function G.roll_speed(t,frames)
local left=(frames or G.ROLL_FRAMES)-(t or 0)if left>=G.ROLL_SLIDE then return G.ROLL_SPEED end
return G.ROLL_SPEED*math.max(0,left)/G.ROLL_SLIDE
end
local function ap(m,bV,arg)if J.clock-J.lastDodge<=G.STALE_WINDOW then
J.stale=math.min(G.STALE_MOST,J.stale+1)else
J.stale=0
end
J.lastDodge=J.clock
set_mario_action(m,bV,arg or 0)end
local function am(m,b1,b2)
local a7=0
if m.area~=nil and m.area.camera~=nil then a7=m.area.camera.yaw or 0 end
return atan2s(-b2,b1)+a7
end
function G.act_shield(m)m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
OF.util.optional("stationary_ground_step",nil,m)ae(m,"of_sm_guard",J.clock or 0,aY)if m.playerIndex~=0 then return false end
J.hp=J.hp-G.DRAIN
m.actionArg=math.max(0,math.floor(J.hp))if J.hp<=0 then
G.break_it(m)return true
end
if J.stun>0 then
J.stun=J.stun-1
if J.push>0 then
local step=J.push/math.max(1,J.stun+1)J.push=J.push-step
m.pos.x=m.pos.x+step*sins(J.pushYaw)m.pos.z=m.pos.z+step*coss(J.pushYaw)end
return false
end
local c=m.controller
local bL=c~=nil and(tonumber(c.buttonDown)or 0)or 0
local bo=c~=nil and(tonumber(c.buttonPressed)or 0)or 0
if(bo&((X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080)))~=0 then
set_mario_action(m,ACT_JUMP,0)return true
end
if not OF.util.has_flag(bL,Z_TRIG)then
set_mario_action(m,ACT_IDLE,0)return true
end
return false
end
function G.flick(m,bM,bW)if-bW>=G.STICK and-bW>=math.abs(bM)and J.stickRestY<=G.FLICK then
ap(m,G.ACT_DODGE,0)return true
end
if math.abs(bM)>=G.STICK and J.stickRest<=G.FLICK then
m.faceAngle.y=am(m,bM,0)ap(m,G.ACT_DODGE,1)return true
end
return false
end
function G.act_dodge(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local aW=(m.actionArg or 0)==1
if aW then
local speed=G.roll_speed(t,G.dodge_frames(true))m.forwardVel=speed
ae(m,"of_sm_roll",t,a6)if m.vel~=nil then
m.vel.x=speed*sins(m.faceAngle.y)m.vel.z=speed*coss(m.faceAngle.y)end
local bp=OF.util.optional("perform_ground_step",nil,m)if OF.moves~=nil and type(OF.moves.drive_the_pose)=="function"then
OF.moves.drive_the_pose(m,math.floor(t*0x10000/G.ROLL_FRAMES))end
if m.playerIndex==0 and GROUND_STEP_LEFT_GROUND~=nil
and bp==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)return true
end
else
m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
ae(m,"of_sm_spotdodge",t,a5)
OF.util.optional("stationary_ground_step",nil,m)end
if m.playerIndex~=0 then return false end
if t>=G.dodge_frames(aW)then
m.forwardVel=0
local c=m.controller
local bN=c~=nil and OF.util.has_flag(tonumber(c.buttonDown)or 0,Z_TRIG)if bN and J.broken<=0 and G.on()and J.hp>0 then
set_mario_action(m,G.ACT_SHIELD,math.max(0,math.floor(J.hp)))else
set_mario_action(m,ACT_IDLE,0)end
return true
end
return false
end
function G.act_airdodge(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
ae(m,"of_sm_airdodge",t,bf)if t==0 and m.vel~=nil then
local bO,bP=J.airX or 0,J.airY or 0
local bs=math.sqrt(bO*bO+bP*bP)if m.playerIndex==0 and bs>=G.REST then
local across,up=bO/bs,bP/bs
local yaw=am(m,1,0)m.vel.x=G.AIR_SPEED*across*sins(yaw)m.vel.z=G.AIR_SPEED*across*coss(yaw)m.vel.y=G.AIR_SPEED*up
else
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
m.forwardVel=0
end
if m.vel~=nil then
m.vel.x,m.vel.y,m.vel.z=m.vel.x*0.9,m.vel.y*0.9,m.vel.z*0.9
J.waveX,J.waveZ=m.vel.x,m.vel.z
end
local bq=OF.util.optional("perform_air_step",nil,m,0)if m.playerIndex~=0 then return false end
if bq==AIR_STEP_LANDED then
J.helpless=false
if OF.util.asks(OF.kokit,"waveland")and m.vel~=nil
and OF.kokit.waveland(m,J.waveX or m.vel.x,J.waveZ or m.vel.z)then
return true
end
set_mario_action(m,ACT_FREEFALL_LAND,0)return true
end
if t>=G.AIR_FRAMES then
J.helpless=true
set_mario_action(m,ACT_FREEFALL,0)return true
end
return false
end
if G.ACT_SHIELD~=nil then
at_load("hook_mario_action",G.ACT_SHIELD,{every_frame=G.act_shield})end
if G.ACT_DODGE~=nil then
at_load("hook_mario_action",G.ACT_DODGE,{every_frame=G.act_dodge})end
if G.ACT_AIRDODGE~=nil then
at_load("hook_mario_action",G.ACT_AIRDODGE,{every_frame=G.act_airdodge})end
function G.break_it(m)J.broken=G.BROKEN_FRAMES
J.hp=G.AFTER_BREAK
set_mario_action(m,ACT_IDLE,0)
local a=api()if a~=nil and m~=nil and m.pos~=nil then
if a.MOVES~=nil and a.MOVES.shieldbreak==nil then
a.MOVES.shieldbreak={d=0,bkb=70,kbg=0,angle=90}end
a.take_hit({pos={x=m.pos.x,y=m.pos.y-10,z=m.pos.z},faceAngle={y=m.faceAngle.y},flags=0},"shieldbreak",0)end
OF.notify.show("Shield broken","bad",3)
OF.gamemodes.cue("bad",nil,"smashbreak")return true
end
G.ACT_GRAB=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|T)G.ACT_THROW=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|T)G.ACT_HELD=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|T)G.GRAB_REACH=115
G.GRAB_CATCH=3
G.HELD_EASE=3
G.GRAB_BEHIND=30
G.GRAB_SIDE=0.7
G.GRAB_UP=120
G.GRAB_WHIFF=12
G.HOLD_DIST=60
G.SWING_DIST=55
G.HOLD_BASE=45
G.HOLD_PER_PCT=0.85
G.HOLD_MOST=120
G.MASH_STEP=4
G.PUMMEL=3
G.HOLD_CONFIRM=24
G.HOLD_LAG=8
G.THROW_RELEASE=5
G.THROW_AFTER=10
G.SWING_FRAMES=24
G.SWING_START=0x0800
G.SWING_TOP=0x1C00
G.ESCAPE_HOP=22
G.ESCAPE_PUSH=14
G.THROWS={f="fthrow",b="bthrow",d="dthrow",u="uthrow"}
local aG={f=1,b=2,d=3,u=4}
local av={[1]="f",[2]="b",[3]="d",[4]="u"}
local a_=MARIO_ANIM_GRAB_BOWSER or 0xB5
local aH=MARIO_ANIM_HOLDING_BOWSER or 0xB8
local a0=MARIO_ANIM_SWINGING_BOWSER or 0xB6
local aK=MARIO_ANIM_RELEASE_BOWSER or 0xB7
local a1=MARIO_ANIM_GROUND_THROW or 0x65
local a2=MARIO_ANIM_HEAVY_THROW or 0x5A
local a8=MARIO_ANIM_PLACE_LIGHT_OBJ or 0x6C
local a9=MARIO_ANIM_SHIVERING or 0x1B
local N={seq=0,hold=nil,held=nil,seen={}}G.bumpSeen={}
local function ba()
local bX=gNetworkPlayers[0]return bX~=nil and bX.globalIndex or nil
end
local function aL(aB)if aB==nil then return nil end
return OF.util.local_from_global(aB)end
function G.hold_frames(bY)
local f=G.HOLD_BASE+G.HOLD_PER_PCT*math.max(0,tonumber(bY)or 0)return math.floor(math.min(G.HOLD_MOST,f))end
function G.grab_target(m)
local a=api()if a==nil or m==nil or m.pos==nil then return nil end
local me=gNetworkPlayers[0]
local yaw=m.faceAngle.y or 0
local fx,fz=sins(yaw),coss(yaw)
local best,a3=nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(a.ROLE_FIGHT))do
local i=entry.localIndex
local o=gMarioStates[i]
local bZ=gNetworkPlayers[i]if i~=0 and o~=nil and o.pos~=nil and bZ~=nil and bZ.connected
and OF.util.can_play(i)and me~=nil
and OF.groups.beside(i)and not OF.util.has_flag(o.action or 0,O)and o.action~=G.ACT_HELD
and not(OF.util.asks(OF.teams,"refuses_hit")and OF.teams.refuses_hit(m,o))then
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local bj=dx*fx+dz*fz
local bQ=math.abs(dx*fz-dz*fx)if bj>=-G.GRAB_BEHIND and bj<=G.GRAB_REACH
and bQ<=G.GRAB_REACH*G.GRAB_SIDE
and math.abs(o.pos.y-m.pos.y)<=G.GRAB_UP then
local d=dx*dx+dz*dz
if a3==nil or d<a3 then best,a3=i,d end
end
end
end
return best
end
function G.try_grab(m)if G.ACT_GRAB==nil or m==nil then return nil end
N.hold=nil
N.reaching=true
set_mario_action(m,G.ACT_GRAB,0)return false
end
function G.catch(m)N.reaching=false
local target=G.grab_target(m)
local np=target~=nil and gNetworkPlayers[target]or nil
if np==nil or type(np.globalIndex)~="number"then
N.hold=nil
return false
end
N.seq=N.seq+1
N.hold={global=np.globalIndex,seq=N.seq,seen=false,lost=0}m.actionArg=np.globalIndex+1
OF.util.publish_row(0,OF.koitems.USE_KEY,"g:"..tostring(np.globalIndex)..":"..tostring(N.seq))if OF.util.asks(OF.koitems,"fighter_grab_sound")then OF.koitems.fighter_grab_sound(m)end
return target
end
local function P(m)N.hold=nil
N.reaching=false
set_mario_action(m,ACT_IDLE,0)return true
end
function G.act_grab(m)m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
local t=(m.actionTimer or 0)+1
m.actionTimer=t
if t<=6 or(m.actionArg or 0)==0 then
ae(m,"of_sm_grab",t-1,a_)else
local i=m.playerIndex or 0
local b=G.bumpSeen[i]if b==nil or b.state~=(m.actionState or 0)then
b={state=m.actionState or 0,t=(b==nil)and 99 or 0}G.bumpSeen[i]=b
end
if b.t<7 then
ae(m,"of_sm_kneebump",b.t,aH)b.t=b.t+1
else
ae(m,"of_sm_hold",t,aH)end
if i==0 and N.bumpT~=nil then
N.bumpT=N.bumpT+1
if N.bumpT>=7 then N.bumpT=nil end
end
end
OF.util.optional("stationary_ground_step",nil,m)if m.playerIndex~=0 then return false end
if N.reaching then
if t<G.GRAB_CATCH then return false end
G.catch(m)end
if(m.actionArg or 0)==0 or N.hold==nil then
if t>=G.GRAB_CATCH+G.GRAB_WHIFF then return P(m)end
return false
end
local i=aL(N.hold.global)
local o=i~=nil and gMarioStates[i]or nil
if o==nil then return P(m)end
if o.action==G.ACT_HELD then
N.hold.seen,N.hold.lost=true,0
else
N.hold.lost=N.hold.lost+1
end
if not N.hold.seen and t>G.HOLD_CONFIRM then return P(m)end
if N.hold.seen and N.hold.lost>G.HOLD_LAG then return P(m)end
if t>G.HOLD_MOST+G.HOLD_CONFIRM then return P(m)end
return false
end
function G.throw_dir(m,bt,bu)bt,bu=tonumber(bt)or 0,tonumber(bu)or 0
if math.max(math.abs(bt),math.abs(bu))<G.STICK then return nil end
if math.abs(bu)>math.abs(bt)then return bu>0 and"u"or"d"end
local bR=am(m,bt,0)-(m.faceAngle.y or 0)return coss(bR)>=0 and"f"or"b"end
function G.throw(m,dir,b3)if N.hold==nil or not N.hold.seen or aG[dir]==nil then return false end
N.hold.dir=dir
N.hold.yaw=m.faceAngle.y or 0
if dir=="b"then N.hold.yaw=am(m,tonumber(b3)or 0,0)end
m.angleVel.y=G.SWING_START
set_mario_action(m,G.ACT_THROW,aG[dir])return true
end
local function release(m)
local h=N.hold
if h==nil or h.released then return end
h.released=true
local yaw=h.yaw or(m.faceAngle.y or 0)yaw=math.floor(yaw)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
OF.util.publish_row(0,OF.koitems.USE_KEY,"t:"..tostring(h.global)..":"..tostring(h.seq)..":"..h.dir..":"..tostring(yaw))
OF.util.optional("play_character_sound",nil,m,h.dir=="b"and(CHAR_SOUND_SO_LONGA_BOWSER or 0)or(CHAR_SOUND_HERE_WE_GO or 0))end
function G.act_throw(m)m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
local t=(m.actionTimer or 0)+1
m.actionTimer=t
local dir=av[m.actionArg or 0]or"f"
local aD=G.THROW_RELEASE
if dir=="b"then
aD=G.SWING_FRAMES
if t<aD then
local share=t/G.SWING_FRAMES
m.angleVel.y=math.floor(G.SWING_START+(G.SWING_TOP-G.SWING_START)*share)m.faceAngle.y=((m.faceAngle.y or 0)+m.angleVel.y+0x8000)%0x10000-0x8000
ae(m,"of_sm_swing",t,a0)else
m.angleVel.y=0
ae(m,"of_sm_pushoff",5+(t-aD),aK)end
elseif dir=="u"then
ae(m,"of_sm_heave",t,a2)elseif dir=="d"then
ae(m,"of_sm_slam",t,a8)else
ae(m,"of_sm_pushoff",t,a1)end
OF.util.optional("stationary_ground_step",nil,m)if m.playerIndex~=0 then return false end
if t==aD then release(m)end
if t>=aD+G.THROW_AFTER then
N.hold=nil
set_mario_action(m,ACT_IDLE,0)return true
end
return false
end
G.HELD_BELOW=40
G.HELD_ABOVE=20
function G.held_spot(aa)
local yaw=aa.faceAngle.y or 0
local d=G.HOLD_DIST
if aa.action==G.ACT_THROW and av[aa.actionArg or 0]=="b"then
d=G.SWING_DIST
end
local x,z=aa.pos.x+d*sins(yaw),aa.pos.z+d*coss(yaw)
local y=aa.pos.y
local floor=OF.util.optional("find_floor_height",nil,x,aa.pos.y+80,z)if type(floor)=="number"and floor>-10000 then
y=math.max(aa.pos.y-G.HELD_BELOW,math.min(aa.pos.y+G.HELD_ABOVE,floor))end
return x,y,z,yaw
end
local function aq(m,why)N.held=nil
if m.playerIndex~=0 then return true end
set_mario_action(m,ACT_FREEFALL,0)if m.vel~=nil then m.vel.y=G.ESCAPE_HOP end
m.forwardVel=-G.ESCAPE_PUSH
if why=="mash"then OF.gamemodes.cue("good",nil,"smashfree")end
return true
end
function G.holder_of(m)
local b_=m~=nil and gNetworkPlayers[m.playerIndex]or nil
if b_==nil then return nil end
for i=0,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[i]if i~=m.playerIndex and o~=nil and o.pos~=nil
and(o.action==G.ACT_GRAB or o.action==G.ACT_THROW)then
local row=gPlayerSyncTable[i]
local bw=row~=nil and row[OF.koitems.USE_KEY]or nil
if type(bw)=="string"then
local g=string.match(bw,"^[gt]:(%d+):")if tonumber(g)==b_.globalIndex then return o end
end
end
end
return nil
end
local aM={}
local function bk(m,x,y,z)
local i=m.playerIndex or 0
local e=aM[i]if e==nil or e.act~=m.action then
e={act=m.action,t=0,x=m.pos.x,y=m.pos.y,z=m.pos.z}aM[i]=e
end
e.t=e.t+1
if G.HELD_EASE<=0 or e.t>G.HELD_EASE then return x,y,z end
local k=e.t/(G.HELD_EASE+1)k=k*k*(3-2*k)return e.x+(x-e.x)*k,e.y+(y-e.y)*k,e.z+(z-e.z)*k
end
function G.ease_done(m)aM[(m~=nil and m.playerIndex)or 0]=nil
end
local function aI(m,aw,yaw,eh)
local o=m.marioObj
local hg=aw.marioObj~=nil and aw.marioObj.header.gfx or nil
if o==nil then return end
local bl=o.header.gfx
local x,y,z=m.pos.x,m.pos.y,m.pos.z
if hg~=nil and hg.pos~=nil and eh then
x,y,z=x+(hg.pos.x-aw.pos.x),y+(hg.pos.y-aw.pos.y),z+(hg.pos.z-aw.pos.z)end
bl.pos.x,bl.pos.y,bl.pos.z=x,y,z
bl.angle.y=yaw
end
function G.act_held(m)m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
ae(m,"of_sm_held",J.clock or 0,a9)if m.playerIndex~=0 then
local aN=G.holder_of(m)if aN~=nil then
local x,y,z,yaw=G.held_spot(aN)x,y,z=bk(m,x,y,z)m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=((yaw+0x8000)+0x8000)%0x10000-0x8000
aI(m,aN,m.faceAngle.y,true)end
return false
end
local h=N.held
local i=h~=nil and aL(h.global)or nil
local ab=i~=nil and gMarioStates[i]or nil
if ab==nil or ab.pos==nil then return aq(m,"gone")end
if ab.action==G.ACT_GRAB or ab.action==G.ACT_THROW then
h.lost=0
else
h.lost=h.lost+1
if h.lost>G.HOLD_LAG then return aq(m,"dropped")end
end
local x,y,z,yaw=G.held_spot(ab)x,y,z=bk(m,x,y,z)m.pos.x,m.pos.y,m.pos.z=x,y,z
m.peakHeight=y
m.faceAngle.y=((yaw+0x8000)+0x8000)%0x10000-0x8000
aI(m,ab,m.faceAngle.y,true)
local a4=ab.action==G.ACT_GRAB and(ab.actionState or 0)or 0
if h.bumps==nil then h.bumps=a4 end
if a4~=h.bumps then
h.bumps=a4
local a=api()if a~=nil and a.grace()<=0 then
a.set_percent(a.percent()+G.PUMMEL)if OF.util.asks(OF.gamemodes,"round_sound_from")and m.marioObj~=nil then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_HIT or 0)end
end
end
if ab.action~=G.ACT_THROW then
h.left=h.left-1
if h.left<=0 then return aq(m,"mash")end
end
return false
end
if G.ACT_GRAB~=nil then
at_load("hook_mario_action",G.ACT_GRAB,{every_frame=G.act_grab})end
if G.ACT_THROW~=nil then
at_load("hook_mario_action",G.ACT_THROW,{every_frame=G.act_throw})end
if G.ACT_HELD~=nil then
at_load("hook_mario_action",G.ACT_HELD,{every_frame=G.act_held})end
function G.grabbed_by(aU,aO,seq)
local a=api()
local m=gMarioStates[0]if a==nil or m==nil or G.ACT_HELD==nil or not a.fighting()then return false end
if N.held~=nil and m.action~=G.ACT_HELD then N.held=nil end
if a.grace()>0 or N.held~=nil then return false end
local bx=m.action or 0
if OF.util.has_flag(bx,O)then return false end
if bx==G.ACT_GRAB or bx==G.ACT_THROW then return false end
local aE=gMarioStates[aU]if aE==nil or aE.pos==nil or m.pos==nil then return false end
local dx,dz=aE.pos.x-m.pos.x,aE.pos.z-m.pos.z
local bJ=G.GRAB_REACH*2
if dx*dx+dz*dz>bJ*bJ then return false end
N.held={global=aO,seq=seq,lost=0,left=G.hold_frames(a.percent())}set_mario_action(m,G.ACT_HELD,0)
OF.gamemodes.cue("bad",nil,"smashgrabbed")return true
end
function G.thrown(aV,ax,seq,dir,yaw)
local a=api()
local m=gMarioStates[0]
local h=N.held
if a==nil or m==nil or h==nil or G.THROWS[dir]==nil then return nil end
if h.global~=ax or h.seq~=seq or m.action~=G.ACT_HELD then return nil end
local ak=gMarioStates[aV]if ak==nil or ak.pos==nil then return nil end
N.held=nil
local d=dir=="b"and G.SWING_DIST or G.HOLD_DIST
m.pos.x=ak.pos.x+d*sins(yaw)m.pos.z=ak.pos.z+d*coss(yaw)m.pos.y=ak.pos.y
if dir=="d"then
if m.floorHeight~=nil then m.pos.y=m.floorHeight end
OF.gamemodes.round_sound(SOUND_ACTION_TERRAIN_HEAVY_LANDING or SOUND_GENERAL_BREAK_BOX)end
local from={pos={x=ak.pos.x,y=ak.pos.y,z=ak.pos.z},faceAngle={y=yaw},flags=0}return a.take_hit(from,G.THROWS[dir],nil,ax)end
function G.read_holds()
local me=ba()for _,entry in ipairs(OF.util.connected_players())do
local who=entry.localIndex
if who~=0 then
local row=gPlayerSyncTable[who]
local aC=row~=nil and row[OF.koitems.USE_KEY]or""if aC==nil then aC=""end
if type(aC)=="string"then
local first=N.seen[who]==nil
if aC~=N.seen[who]then
N.seen[who]=aC
local by=entry.np~=nil and entry.np.globalIndex or nil
if not first and me~=nil and by~=nil then
local g,n=string.match(aC,"^g:(%d+):(%d+)$")if tonumber(g)==me then
G.grabbed_by(who,by,tonumber(n))end
local tg,tn,dir,yaw=string.match(aC,"^t:(%d+):(%d+):(%a):(%-?%d+)$")if tonumber(tg)==me then
G.thrown(who,by,tonumber(tn),dir,tonumber(yaw))end
end
end
end
end
end
end
local function ay(m,bS,b0,aX)
local bz=m.action
if bz==G.ACT_HELD and N.held~=nil then
local n=0
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG})do
if b~=nil and OF.util.has_flag(aX,b)then n=n+1 end
end
local bA,bB=math.abs(bS)>=G.STICK,math.abs(b0)>=G.STICK
if bA and not N.wasX then n=n+1 end
if bB and not N.wasY then n=n+1 end
N.wasX,N.wasY=bA,bB
N.held.left=N.held.left-G.MASH_STEP*n
return true
end
if bz==G.ACT_GRAB then
if OF.util.has_flag(aX,A_BUTTON)and N.hold~=nil and N.hold.seen and N.bumpT==nil then
N.bumpT=0
m.actionState=((m.actionState or 0)%15)+1
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_PUNCH_HOO or 0)return true
end
local dir=G.throw_dir(m,bS,b0)if dir~=nil then G.throw(m,dir,bS)end
return true
end
return bz==G.ACT_THROW
end
function G.grab_state()return{hold=N.hold,held=N.held,seq=N.seq}end
function G.suite_held(h)N.held=h
end
local function az()N.hold,N.held,N.seen=nil,nil,{}end
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
local function U(m)return m~=nil and G.ACT_SHIELD~=nil and m.action==G.ACT_SHIELD
end
function part.before_moveset(m)if not G.on()or m==nil or m.controller==nil then return nil end
local c=m.controller
local sx=tonumber(c.stickX)or 0
local sy=tonumber(c.stickY)or 0
if math.abs(sx)<G.REST then J.stickRest=0
elseif J.stickRest<99 then J.stickRest=J.stickRest+1 end
if math.abs(sy)<G.REST then J.stickRestY=0
elseif J.stickRestY<99 then J.stickRestY=J.stickRestY+1 end
local X=m.action or 0
local bC=OF.util.has_flag(X,aJ)if not bC then J.helpless=false end
if J.helpless and bC then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,B_BUTTON)
OF.input.take(m,Z_TRIG)if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON)then
c.buttonPressed=c.buttonPressed-A_BUTTON
end
return true
end
local ag=tonumber(c.buttonPressed)or 0
if(X==G.ACT_GRAB or X==G.ACT_HELD or X==G.ACT_THROW)and X~=nil then
ay(m,sx,sy,ag)return true
end
if X==G.ACT_SHIELD then
if J.stun>0 then return true end
if OF.util.has_flag(ag,A_BUTTON)and G.ACT_GRAB~=nil then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,A_BUTTON)G.try_grab(m)return true
end
G.flick(m,sx,sy)return true
end
if X==G.ACT_DODGE or X==G.ACT_AIRDODGE then
return true
end
local bD=tonumber(c.buttonDown)or 0
local group=X&(ACT_GROUP_MASK or 0x1C0)
local a=api()
local bT=a~=nil and a.hitstun()>0
if bT or m.heldObj~=nil then return nil end
local aP=group==(ACT_GROUP_STATIONARY or 0)and not OF.util.has_flag(X,ao)and not OF.util.has_flag(X,O)
local moving=group==(ACT_GROUP_MOVING or 0x40)and not OF.util.has_flag(X,ao)and not OF.util.has_flag(X,O)and X~=ACT_CROUCH_SLIDE
local aQ=aP or moving
if aQ and OF.util.has_flag(ag,Z_TRIG)then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,Z_TRIG)if OF.util.has_flag(ag,A_BUTTON)and G.ACT_GRAB~=nil then
OF.input.take(m,A_BUTTON)G.try_grab(m)return true
end
if J.broken<=0 and G.ACT_SHIELD~=nil and X~=ACT_CROUCHING
and X~=ACT_START_CROUCHING then
set_mario_action(m,G.ACT_SHIELD,math.floor(J.hp))c.buttonDown=OF.util.add_flag(c.buttonDown or 0,Z_TRIG)end
return true
end
if aQ and OF.util.has_flag(bD,Z_TRIG)and J.broken<=0
and G.ACT_SHIELD~=nil and X~=ACT_CROUCHING
and X~=ACT_START_CROUCHING and X~=ACT_STOP_CROUCHING then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
set_mario_action(m,G.ACT_SHIELD,math.floor(J.hp))return true
end
if bC and OF.util.has_flag(ag,Z_TRIG)and G.ACT_AIRDODGE~=nil
and not(-sy>=G.STICK and-sy>=math.abs(sx))then
if OF.util.has_flag(X,ACT_FLAG_ATTACKING or(1<<23))or OF.util.has_flag(X,ao)or X==ACT_GROUND_POUND then
return nil
end
local moves=OF.util.asks(OF,"gm_ko_moveset")and OF.gm_ko_moveset()or nil
if moves~=nil and moves.helpless then return nil end
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,Z_TRIG)J.airX,J.airY=sx,sy
ap(m,G.ACT_AIRDODGE,0)return true
end
if aQ and(OF.util.has_flag(bD,Z_TRIG)or OF.util.has_flag(ag,Z_TRIG))then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,Z_TRIG)end
local bb=-sy>=G.STICK and-sy>=math.abs(sx)if bb and not OF.util.has_flag(ag,B_BUTTON)and(aP or X==ACT_CROUCH_SLIDE)then
if not J.crouchHeld then
c.buttonPressed=OF.util.add_flag(c.buttonPressed or 0,Z_TRIG)end
c.buttonDown=OF.util.add_flag(c.buttonDown or 0,Z_TRIG)J.crouchHeld=true
return nil
end
J.crouchHeld=false
return nil
end
function part.may_attack(ah,aR)if not G.on()or not U(aR)then return nil end
if aR.playerIndex==0 and ah~=nil then
local key=ah.playerIndex or-1
local bg=J.swings[key]if bg==nil or bg.action~=ah.action
or J.clock-bg.at>G.SWING_FRAMES then
J.swings[key]={action=ah.action,at=J.clock}
local _,bE=OF.gm_ko_hit_of(ah)G.take(aR,bE,ah)end
end
return false
end
function part.blocks(kind,bF,from)if not G.on()then return nil end
local m=gMarioStates[0]if not U(m)or kind=="shieldbreak"then return nil end
G.take(m,tonumber(bF)or 8,from)return true
end
function G.stun_of(bG)
local n=math.floor(G.STUN_BASE+G.STUN_PER_DAMAGE*(tonumber(bG)or 0))return math.max(1,math.min(G.STUN_MOST,n))end
function G.stun_left()return J.stun end
function G.take(m,aS,from)J.hp=J.hp-G.HIT_COST*(tonumber(aS)or 0)J.stun=G.stun_of(aS)J.push=G.PUSH_PER_DAMAGE*(tonumber(aS)or 0)if m~=nil and m.pos~=nil and from~=nil and from.pos~=nil then
J.pushYaw=atan2s(m.pos.z-from.pos.z,m.pos.x-from.pos.x)elseif m~=nil and m.faceAngle~=nil then
J.pushYaw=(m.faceAngle.y or 0)+0x8000
end
OF.gamemodes.cue("tick",nil,"koshield")if J.hp<=0 and m~=nil and m.playerIndex==0 then
G.break_it(m)return true
end
if m~=nil then m.actionArg=math.max(0,math.floor(J.hp))end
return false
end
hook_event(HOOK_ALLOW_INTERACT,function(m,o,aA)if m==nil then return end
if aA==(INTERACT_PLAYER or(1<<31))and m.action~=nil
and(m.action==G.ACT_HELD or m.action==G.ACT_GRAB or m.action==G.ACT_THROW)then
return false
end
if m.playerIndex~=0 then return end
if aA~=(INTERACT_DAMAGE or(1<<3))then return end
if OF.util.asks(OF.koitems,"power_of")and OF.koitems.power_of(0)=="s"then
local a=api()if a~=nil and a.fighting()then return false end
end
if not U(m)then return end
local a=api()if a==nil or not a.fighting()or not G.on()then return end
if id_bhvExplosion==nil
or OF.util.optional("obj_has_behavior_id",0,o,id_bhvExplosion)~=1 then
return
end
local key="blast"
local bH=J.swings[key]if bH==nil or J.clock-bH.at>G.SWING_FRAMES then
J.swings[key]={action=0,at=J.clock}
local d=a.MOVES~=nil and a.MOVES.bomb~=nil and a.MOVES.bomb.d or 20
G.take(m,d,o~=nil and{pos={x=o.oPosX,y=o.oPosY,z=o.oPosZ}}or nil)end
return false
end)
function part.update(m)J.clock=J.clock+1
if not U(m)and not(m~=nil and m.action==G.ACT_DODGE)then
J.hp=math.min(G.HP,J.hp+G.REGEN)end
if J.broken>0 then J.broken=J.broken-1 end
return nil
end
local R={}
local ai=0x5348D000
G.BUBBLE_MARK=ai
local function ad(b)if b==nil or not OF.util.alive(b)then return false end
if b.activeFlags==nil or b.activeFlags==0 then return false end
if OF.util.optional("obj_has_behavior_id",1,b,id_bhvStaticObject)==0 then
return false
end
local mark=tonumber(b.oBehParams)or 0
return mark>=ai and mark<ai+0x100
end
G.is_my_bubble=ad
local function aj(i)
local b=R[i]if b~=nil and ad(b)then
OF.util.optional("obj_mark_for_deletion",nil,b)end
R[i]=nil
end
function G.sweep_orphans()if id_bhvStaticObject==nil or OF.util.binding("obj_get_first_with_behavior_id")==nil then
return 0
end
local bI={}for _,b in pairs(R)do bI[b]=true end
local bh=0
local o=obj_get_first_with_behavior_id(id_bhvStaticObject)
local guard=0
while o~=nil and guard<2000 do
guard=guard+1
local br=obj_get_next_with_same_behavior_id(o)if not bI[o]and ad(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)bh=bh+1
end
o=br
end
return bh
end
function G.bubble_scale(hp)
local share=math.max(0,math.min(1,(tonumber(hp)or 0)/G.HP))return 0.45+0.55*share
end
local function aF(i)if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local m=gMarioStates[i]
local bU=gNetworkPlayers[i]if m==nil or m.pos==nil or bU==nil or not bU.connected then return false end
if not U(m)then return false end
if i==0 then return true end
local me=gNetworkPlayers[0]if me==nil then return false end
if bU.currAreaSyncValid==false then return false end
return OF.groups.beside(i)end
G.drawn_here=aF
function G.keep(i)if not aF(i)then
if R[i]~=nil then aj(i)end
return false
end
local m=gMarioStates[i]
local b=R[i]if b~=nil and not ad(b)then
aj(i)b=nil
end
if b==nil then
b=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_BUBBLE_PLAYER,m.pos.x,m.pos.y+80,m.pos.z,nil,true)if b==nil then return false end
b.oBehParams=ai+i
R[i]=b
end
b.oPosX,b.oPosY,b.oPosZ=m.pos.x,m.pos.y+80,m.pos.z
local bd=b.header~=nil and b.header.gfx or nil
if bd~=nil and bd.pos~=nil then
bd.pos.x,bd.pos.y,bd.pos.z=b.oPosX,b.oPosY,b.oPosZ
end
OF.util.optional("obj_scale",nil,b,G.bubble_scale(m.actionArg))return true
end
local al=0
function G.draw()
local bi={}for i=0,(MAX_PLAYERS or 16)-1 do
if G.keep(i)then bi[i]=true end
end
for i in pairs(R)do
if not bi[i]then aj(i)end
end
al=al+1
if al>=30 then
al=0
G.sweep_orphans()end
return bi
end
function part.scenery()G.draw()if OF.gamemodes.state()==OF.gamemodes.ACTIVE then G.read_holds()end
return nil
end
function part.hud()
local a=api()if a==nil or not a.fighting()then return nil end
local lines={
OF.lang.t("B + Stick - specials (up, down or side)"),
OF.lang.t("Hold A + Stick - charged strike"),}if G.on()then
lines[#lines+1]=OF.lang.t("Z - shield; flick the stick to dodge")lines[#lines+1]=OF.lang.t("Z + A - grab; the stick throws")lines[#lines+1]=OF.lang.t("Z in the air - air dodge")lines[#lines+1]=OF.lang.t("Stick down - crouch")end
OF.util.legend(lines)return nil
end
function G.controls()
local lines={}if OF.kokit~=nil and type(OF.kokit.CONTROLS)=="table"then
for _,line in ipairs(OF.kokit.CONTROLS)do lines[#lines+1]=line end
end
if G.on()then
lines[#lines+1]="Z - shield; flick to dodge"lines[#lines+1]="Z in the air - air dodge"lines[#lines+1]="Z + A - grab, A - knee; mash: free"lines[#lines+1]="Stick forward - forward throw"lines[#lines+1]="Stick back - spin and throw"lines[#lines+1]="Stick down - slam throw"lines[#lines+1]="Stick up - up throw"end
return lines
end
part.controls=G.controls
local function leave(m)az()if m~=nil and m.action~=nil and(m.action==G.ACT_SHIELD
or m.action==G.ACT_DODGE or m.action==G.ACT_GRAB
or m.action==G.ACT_THROW or m.action==G.ACT_HELD)then
set_mario_action(m,ACT_IDLE,0)elseif m~=nil and m.action==G.ACT_AIRDODGE then
set_mario_action(m,ACT_FREEFALL,0)end
end
function part.stock_lost()aZ()N.hold,N.held,N.reaching=nil,nil,false
return nil
end
function part.on_start()aZ()az()return nil
end
function part.cleanup()leave(gMarioStates[0])aZ()for i in pairs(R)do aj(i)end
R={}G.sweep_orphans()return nil
end
hook_event(HOOK_ON_LEVEL_INIT,function()R={}end)
function G.ready()return G.act_shield~=nil and part.may_attack~=nil
end
