OF=OF or{}
OF.kokit=OF.kokit or{}
local kit=OF.kokit
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local ai=ACT_FLAG_STATIONARY or(1<<9)
local ay=ACT_FLAG_MOVING or(1<<10)
local N=ACT_FLAG_AIR or(1<<11)
local ae=ACT_FLAG_CUSTOM_ACTION or(1<<30)kit.ACT_GROUND=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|ai)kit.ACT_DASH=at_load("allocate_shared_action",(ACT_GROUP_MOVING or(1<<6))|ay)kit.ACT_AIR=at_load("allocate_shared_action",(ACT_GROUP_AIRBORNE or(2<<6))|N)kit.STICK=40
kit.REST=24
kit.FLICK=3
kit.DASH_SPEED=16
kit.CHARGE_MOST=30
kit.CHARGE_BONUS=0.4
kit.CHAIN_FROM=2
kit.SQUAT=2
kit.FAST_FALL=60
kit.TECH_WINDOW=10
kit.TECH_ROLL=24
kit.TECH_LOCK=20
kit.LCANCEL=4
kit.WAVE_KEEP=1.0
kit.WAVE_FRICTION=0.85
kit.LEDGE_MOST=240
kit.RISE=72
kit.RISE_FRAMES=19
kit.RISE_BUNNY=1.3
kit.RISE_DRIFT=14
kit.SPIN_SPEED=24
kit.SPIN_HOP=20
kit.SPIN_LIFT=14
kit.SPIN_LIFTS=4
kit.SPIN_FALL=12
kit.SWAT_STALL=8
kit.STALE={8,7,6,5,4,3,2,2,1}kit.ROWS={pop={d=3,bkb=0,kbg=100,set=20,angle=83},poppop={d=2,bkb=0,kbg=100,set=20,angle=85},snapheel={d=5,bkb=10,kbg=100},tackle={d=9,bkb=70,kbg=50,angle=110},tackle_late={d=7,bkb=45,kbg=30,angle=120},pivotkick={d=9,bkb=6,kbg=100},pivotkick_hi={d=10,bkb=6,kbg=100},pivotkick_lo={d=8,bkb=6,kbg=100},arcswipe={d=8,bkb=26,kbg=125,angle=96},shinsweep={d=8,bkb=10,kbg=80,angle=80},flarepalm={d=18,bkb=25,kbg=95},flarepalm_sour={d=11,bkb=25,kbg=96},crownbutt={d=15,bkb=32,kbg=97,angle=83},floorspin={d=16,bkb=40,kbg=75,away=true},floorspin_back={d=11,bkb=35,kbg=75,away=true},splitkick={d=12,bkb=20,kbg=100},splitkick_late={d=8,bkb=15,kbg=100},hammerfist={d=15,bkb=30,kbg=70,angle=-80},mulekick={d=11,bkb=10,kbg=100,away=true},mulekick_late={d=9,bkb=7,kbg=100,away=true},wheelkick={d=11,bkb=0,kbg=100,angle=55},corkscrew={d=2,bkb=0,kbg=100,set=30,angle=-60},embershot={d=6,bkb=5,kbg=25},swatback={d=10,bkb=30,kbg=80,angle=110,turn=true},risingcut={d=5,bkb=0,kbg=100,set=130,angle=70},risingcut_multi={d=1,bkb=0,kbg=100,set=10,angle=76},risingcut_last={d=3,bkb=40,kbg=140,angle=50},topspin_multi={d=1,bkb=25,kbg=0,angle=95,away=true},topspin_last={d=5,bkb=60,kbg=115,angle=80,away=true},ledgesweep={d=8,bkb=30,kbg=50},wakeupkick={d=6,bkb=35,kbg=50,away=true},wheelkick_late={d=6,bkb=10,kbg=80,angle=60},corkscrew_late={d=2,bkb=0,kbg=100,set=20,angle=-60},fthrow={d=9,bkb=60,kbg=65,angle=45},bthrow={d=12,bkb=80,kbg=65,angle=45},uthrow={d=8,bkb=70,kbg=72,angle=90},dthrow={d=6,bkb=75,kbg=30,angle=90},}kit.LINGER={wheelkick={from=5,to=11,row="wheelkick_late"},}kit.HITBOX={}kit.LIST={{key="pop",clip="of_sm_pop",act="ground",faf=8,iasa=6,turn=true,chain="poppop",voice="punch"},{key="poppop",clip="of_sm_poppop",act="ground",faf=9,iasa=7,chain="snapheel",voice="punch2"},{key="snapheel",clip="of_sm_snapheel",act="ground",faf=12,iasa=10,voice="kick"},{key="tackle",clip="of_sm_tackle",act="dash",faf=24,iasa=19,voice="kick"},{key="pivot",clip="of_sm_pivot",act="ground",faf=16,iasa=13,voice="kick"},{key="pivot_hi",clip="of_sm_pivot_hi",act="ground",faf=16,iasa=13,voice="kick"},{key="pivot_lo",clip="of_sm_pivot_lo",act="ground",faf=16,iasa=13,voice="kick"},{key="arcswipe",clip="of_sm_arcswipe",act="ground",faf=15,iasa=13,turn=true,voice="punch"},{key="shinsweep",clip="of_sm_shinsweep",act="ground",faf=17,iasa=14,turn=true,after="crouch",voice="kick"},{key="charge_side",clip="of_sm_charge_side",act="ground",charge="flarepalm"},{key="charge_up",clip="of_sm_charge_up",act="ground",turn=true,charge="crownbutt"},{key="charge_down",clip="of_sm_charge_down",act="ground",turn=true,charge="floorspin"},{key="flarepalm",clip="of_sm_flarepalm",act="ground",faf=21,iasa=19,strong=true,voice="strong"},{key="crownbutt",clip="of_sm_crownbutt",act="ground",faf=20,iasa=18,strong=true,voice="strong"},{key="floorspin",clip="of_sm_floorspin",act="ground",faf=19,iasa=17,strong=true,voice="strong"},{key="splitkick",clip="of_sm_splitkick",act="air",faf=23,iasa=23,land=8,auto={0,1,18},voice="kick"},{key="hammerfist",clip="of_sm_hammerfist",act="air",faf=30,iasa=30,land=11,auto={0,1,22},voice="strong"},{key="mulekick",clip="of_sm_mulekick",act="air",faf=15,iasa=14,land=8,auto={0,2,10},voice="kick"},{key="wheelkick",clip="of_sm_wheelkick",act="air",faf=15,iasa=15,land=8,auto={0,0,8},voice="hoo"},{key="corkscrew",clip="of_sm_corkscrew",act="air",faf=19,iasa=19,land=12,auto={0,2,17},voice="kick"},{key="embershot",clip="of_sm_embershot",act="ground",faf=22,iasa=18,turn=true,voice="punch"},{key="embershot_air",clip="of_sm_embershot",act="air",faf=22,iasa=18,land=3,voice="punch"},{key="swatback",clip="of_sm_swatback",act="ground",faf=18,iasa=15,voice="punch2"},{key="swatback_air",clip="of_sm_swatback",act="air",faf=18,iasa=15,land=3,voice="punch2"},{key="risingcut",clip="of_sm_risingcut",act="air",faf=19,helpless=true,voice="hoo"},{key="topspin",clip="of_sm_topspin",act="air",faf=40,voice="yahoo"},{key="ledgesweep",clip="of_sm_ledgesweep",act="ground",faf=25,voice="kick"},{key="wakeup",clip="of_sm_wakeup",act="ground",faf=24,voice="kick"},{key="tech",clip="of_sm_tech",act="ground",faf=13},{key="tech_roll",clip="of_sm_tech",act="dash",faf=13},{key="squat",act="ground",faf=2},{key="land",act="ground",faf=4},{key="waveland",act="dash",faf=6},{key="hammerthrow",clip="of_sm_embershot",act="ground",faf=12,iasa=10,speed=1.75,release=4,voice="punch"},{key="hammerthrow_air",clip="of_sm_embershot",act="air",faf=12,iasa=10,speed=1.75,release=4,land=2,voice="punch"},}kit.ID={}for id,bI in ipairs(kit.LIST)do
bI.id=id
kit.ID[bI.key]=id
end
function kit.pack(id,aX,seq,bj,bk)return(math.floor(id or 0)&0xFF)|((math.floor(aX or 0)&0x3F)<<8)|((math.floor(seq or 0)&0xF)<<14)|((math.floor(bj or 0)&0x3F)<<18)|((math.floor(bk or 0)&0xF)<<24)end
function kit.unpack(arg)arg=math.floor(tonumber(arg)or 0)return arg&0xFF,(arg>>8)&0x3F,(arg>>14)&0xF,(arg>>18)&0x3F,(arg>>24)&0xF
end
function kit.mine(aa)return aa~=nil and aa~=0
and(aa==kit.ACT_GROUND or aa==kit.ACT_DASH or aa==kit.ACT_AIR)end
function kit.move_of(m)if m==nil or not kit.mine(OF.act.of(m))then return nil end
local id=kit.unpack(m.actionArg)return kit.LIST[id]end
kit.POUND={{0,8,0,34,0,1,0}}kit.POUND_LAND={{0,10,0,70,0,1,1}}kit.POUND_LAND_FRAMES=3
function kit.clip_frame(bz,t)if bz~=nil and bz.speed~=nil then return math.floor(t*bz.speed)end
return t
end
function kit.state_of(m)if m==nil or OF.act.of(m)==nil then return nil end
if kit.mine(OF.act.of(m))then
local id,aY,seq,bl=kit.unpack(m.actionArg)
local aZ=kit.LIST[id]if aZ==nil then return nil end
local frame=kit.clip_frame(aZ,math.max(0,(m.actionTimer or 0)-1))return{clip=aZ.clip,frame=frame,seq=seq,key=aZ.key,charge=aY,stale=bl,move=aZ}end
if ACT_GROUND_POUND~=nil and m.action==ACT_GROUND_POUND and(m.actionState or 0)~=0 then
return{frame=0,key="pound",spheres=kit.POUND,rows={"pound"}}end
if ACT_GROUND_POUND_LAND~=nil and m.action==ACT_GROUND_POUND_LAND
and(m.actionTimer or 0)<=kit.POUND_LAND_FRAMES then
return{frame=0,key="poundland",spheres=kit.POUND_LAND,rows={"pound","poundland"}}end
return nil
end
function kit.damage_of(ap,st,aF)
local a=OF.gm_ko_api
local row=(a~=nil and a.MOVES[aF])or kit.ROWS[aF]
local d=row~=nil and row.d or 0
if st~=nil and st.move~=nil and st.move.strong then
d=d*(1+kit.CHARGE_BONUS*math.min(kit.CHARGE_MOST,st.charge or 0)/kit.CHARGE_MOST)end
if st~=nil and(st.stale or 0)>0 then d=d*(1-math.min(60,st.stale)/100)end
if ap~=nil and OF.util.has_flag(ap.flags or 0,MARIO_METAL_CAP or 0x00000004)then
d=d*((a~=nil and a.METAL_DAMAGE)or 1.25)end
return d
end
kit.queue={}
function kit.stale_of(key)
local a_=0
for i,k in ipairs(kit.queue)do
if k==key then a_=a_+(kit.STALE[i]or 0)end
end
return a_
end
function kit.landed(aJ)if aJ==nil or aJ.key==nil then return end
if kit.lastLanded==(aJ.key..":"..tostring(aJ.seq))then return end
kit.lastLanded=aJ.key..":"..tostring(aJ.seq)table.insert(kit.queue,1,aJ.key)while#kit.queue>#kit.STALE do table.remove(kit.queue)end
end
kit.seq=0
local bA={}
local function aq(kind)if kind=="ground"then return kit.ACT_GROUND end
if kind=="dash"then return kit.ACT_DASH end
return kit.ACT_AIR
end
bA.of=aq
function kit.start(m,key,a0,bn)
local id=kit.ID[key]
local bJ=kit.LIST[id or 0]if bJ==nil or m==nil then return nil end
local a1=aq(bJ.act)if a1==nil then return nil end
local a=OF.gm_ko_api
if a~=nil and kit.mine(OF.act.of(m))and a.turbo_open()and m.playerIndex==0 then
if a.turbo_from()==key then return nil end
a.turbo_spend()end
kit.seq=(kit.seq+1)%16
set_mario_action(m,a1,kit.pack(id,a0,kit.seq,kit.stale_of(key),bn))return a1
end
local a2=type(_G["smlua_anim_util_set_animation"])=="function"
function kit.wear(m,name,f)
local o=m~=nil and m.marioObj or nil
if o==nil or not a2 or name==nil then return false end
local row=OF.anim~=nil and OF.anim.CLIPS[name]or nil
if row==nil then return false end
local aK=o.header.gfx.animInfo
aK.animID=-1
smlua_anim_util_set_animation(o,name)aK.animAccel=0
if(row.flags or 0)==0 then f=f%row.frames else f=math.min(f,row.frames-1)end
aK.animFrame=f-1
return true
end
local bo={punch=CHAR_SOUND_PUNCH_YAH,punch2=CHAR_SOUND_PUNCH_WAH,kick=CHAR_SOUND_PUNCH_HOO,strong=CHAR_SOUND_PUNCH_WAH,hoo=CHAR_SOUND_HOOHOO,yahoo=CHAR_SOUND_YAHOO,}
local function aC(m,bK)
local s=bK.voice~=nil and bo[bK.voice]or nil
if s~=nil then OF.util.optional("play_character_sound",nil,m,s)end
end
local function aj(m)return m.playerIndex==0 and OF.util.asks(OF.kohit,"attacker_frozen")and OF.kohit.attacker_frozen()end
local function ak(what)return OF.gm_ko_spent~=nil and OF.gm_ko_spent(what)end
local function ao(what)if OF.gm_ko_spend~=nil then OF.gm_ko_spend(what)end end
local J={}
function J.charge(m,bT,t)m.particleFlags=(m.particleFlags or 0)|(PARTICLE_SPARKLES or(1<<3))if m.playerIndex~=0 then return false end
local bB=m.controller~=nil and OF.util.has_flag(m.controller.buttonDown or 0,A_BUTTON)if t+1>=kit.CHARGE_MOST or(t>=1 and not bB)then
kit.start(m,bT.charge,math.min(kit.CHARGE_MOST,t+1))return true
end
return false
end
function J.embershot(m,bU,t)if m.playerIndex~=0 then return false end
local row=OF.anim~=nil and OF.anim.CLIPS[bU.clip]or nil
if row==nil or t~=(row.release or 7)then return false end
local bL=OF.powerups
if bL==nil or type(bL.throw_ball)~="function"then return false end
local mine=OF.util.optional("network_global_index_from_local",0,0)or 0
if type(bL.ice_alive)=="function"and bL.ice_alive(mine,1)>=1 then return false end
local at=OF.util.asks(OF.throws,"release_point")and OF.throws.release_point(m,row)or nil
bL.throw_ball(m,1,at)return false
end
function J.hammerthrow(m,bV,t)if m.playerIndex~=0 or t~=(bV.release or 4)then return false end
if OF.util.asks(OF.koitems,"hammer_release")then OF.koitems.hammer_release(m)end
return false
end
function J.tech_roll(m,b5,t)
local bY,_c,_s,bZ,dir=kit.unpack(m.actionArg)
local bC=dir==2 and-1 or 1
m.forwardVel=(t<9)and kit.TECH_ROLL*bC or 0
return false
end
kit.TRACTION=2.6
local function O(m,a3)
local ab=m.forwardVel or 0
if not a3 then
if ab>kit.TRACTION then ab=ab-kit.TRACTION
elseif ab<-kit.TRACTION then ab=ab+kit.TRACTION
else ab=0 end
end
m.forwardVel=ab
if a3 or ab==0 then
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
local keep=m.forwardVel
local step=OF.util.optional("stationary_ground_step",nil,m)m.forwardVel=keep
return step
end
local yaw=m.faceAngle.y or 0
m.vel.x,m.vel.y,m.vel.z=ab*sins(yaw),0,ab*coss(yaw)m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
return OF.util.optional("perform_ground_step",nil,m)end
kit.ground_slide=O
local function aD(m,bW,t)if not bW.turn or t>1 or m.playerIndex~=0 or m.controller==nil then return false end
local bD=tonumber(kit.raw and kit.raw.x)or tonumber(m.controller.stickX)or 0
if math.abs(bD)<kit.STICK or OF.gm_ko_stick_yaw==nil then return false end
local bp=kit.faces_right~=nil and kit.faces_right(m)if(bD>0)==bp then return false end
m.faceAngle.y=OF.gm_ko_stick_yaw(m,bD,0)m.forwardVel=-(m.forwardVel or 0)return true
end
local function ah(m,bM,t)if bM.iasa==nil or t<bM.iasa or m.playerIndex~=0 or ACT_WALKING==nil then return false end
if(tonumber(m.intendedMag)or 0)<16 then return false end
m.faceAngle.y=m.intendedYaw or m.faceAngle.y
m.forwardVel=math.max(math.abs(m.forwardVel or 0),8)return set_mario_action(m,ACT_WALKING,0)end
kit.walk_out=ah
function kit.act_ground(m)
local U=kit.move_of(m)if U==nil then return set_mario_action(m,ACT_IDLE,0)end
if kit.posed~=nil and m.playerIndex==0 then return false end
local t=m.actionTimer or 0
if U.act~="ground"then return set_mario_action(m,ACT_IDLE,0)end
if aj(m)then
kit.wear(m,U.clip,kit.clip_frame(U,math.max(0,t-1)))O(m,true)return false
end
m.actionTimer=t+1
if t==0 then aC(m,U)end
aD(m,U,t)if U.clip~=nil then
kit.wear(m,U.clip,kit.clip_frame(U,t))elseif U.key=="squat"then
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_START_CROUCHING or 0x99)else
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_GENERAL_LAND or 0x82)end
local step=O(m,false)if U.charge~=nil then
if J.charge(m,U,t)then return true end
return false
end
local fn=J[U.key]if fn~=nil and fn(m,U,t)then return true end
if m.playerIndex~=0 then return false end
if step==(GROUND_STEP_LEFT_GROUND or 1)then
return set_mario_action(m,ACT_FREEFALL,0)end
if U.key=="squat"and t+1>=kit.SQUAT then return kit.leave_squat(m)end
if ah(m,U,t)then return true end
local a4=U.faf
if U.key=="land"then
local b_,b6,b7,b0,bu=kit.unpack(m.actionArg)a4=bu>0 and bu or a4
end
if t+1>=a4 then
if U.after=="crouch"and ACT_CROUCHING~=nil then return set_mario_action(m,ACT_CROUCHING,0)end
return set_mario_action(m,ACT_IDLE,0)end
return false
end
function kit.act_dash(m)
local mv=kit.move_of(m)if mv==nil then return set_mario_action(m,ACT_IDLE,0)end
if kit.posed~=nil and m.playerIndex==0 then return false end
local t=m.actionTimer or 0
if aj(m)then
kit.wear(m,mv.clip,math.max(0,t-1))return false
end
m.actionTimer=t+1
if t==0 then aC(m,mv)end
if mv.key~="tackle"and mv.key~="waveland"and mv.key~="tech_roll"then
local fv=m.forwardVel or 0
m.forwardVel=fv>kit.TRACTION and fv-kit.TRACTION or(fv<-kit.TRACTION and fv+kit.TRACTION or 0)end
if mv.key=="tackle"then
if t==0 then m.forwardVel=math.max(m.forwardVel or 0,30)end
m.forwardVel=math.max(0,(m.forwardVel or 0)-(t<12 and 1 or 3))elseif mv.key=="waveland"then
m.forwardVel=(m.forwardVel or 0)*kit.WAVE_FRICTION
elseif mv.key=="tech_roll"then
J.tech_roll(m,mv,t)end
if mv.clip~=nil then
kit.wear(m,mv.clip,t)else
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_STOP_SKID or 0x8E)end
local step=OF.util.optional("perform_ground_step",nil,m)if m.playerIndex~=0 then return false end
if step==(GROUND_STEP_LEFT_GROUND or 1)then return set_mario_action(m,ACT_FREEFALL,0)end
if ah(m,mv,t)then return true end
if t+1>=mv.faf then
if math.abs(m.forwardVel or 0)>4 and ACT_WALKING~=nil then return set_mario_action(m,ACT_WALKING,0)end
return set_mario_action(m,ACT_IDLE,0)end
return false
end
local R={}
function R.risingcut(m,b8,t)if t==0 then
m.vel.y=kit.RISE
if OF.gamemodes.option_now("s")=="b"then m.vel.y=m.vel.y*kit.RISE_BUNNY end
m.forwardVel=(m.forwardVel or 0)*0.3
if m.playerIndex==0 and m.controller~=nil then
local bN=tonumber(m.controller.stickX)or 0
if math.abs(bN)>=kit.STICK and OF.gm_ko_stick_yaw~=nil then
m.faceAngle.y=OF.gm_ko_stick_yaw(m,bN,0)m.forwardVel=kit.RISE_DRIFT
end
end
end
if m.playerIndex==0 and((m.vel.y or 0)<=0 and t>2 or t>=kit.RISE_FRAMES)then
if OF.gm_ko_set_helpless~=nil then OF.gm_ko_set_helpless(true)end
return set_mario_action(m,ACT_FREEFALL,0)end
return false
end
function R.topspin(m,b9,t)if t==0 then
local b1,ca,cb,b2,bO=kit.unpack(m.actionArg)if bO==1 then m.vel.y=kit.SPIN_HOP end
kit.lifts=0
end
local aS=(tonumber(m.intendedMag)or 0)/32
if aS>1 then aS=1 end
if aS>0.1 then m.faceAngle.y=m.intendedYaw or m.faceAngle.y end
local want=kit.SPIN_SPEED*aS
local aA=m.forwardVel or 0
if aA<want then aA=math.min(want,aA+3)else aA=math.max(want,aA-3)end
m.forwardVel=aA
if m.playerIndex==0 and m.controller~=nil and t>0
and OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON)and(kit.lifts or 0)<kit.SPIN_LIFTS and not ak("spinlift")then
kit.lifts=(kit.lifts or 0)+1
m.vel.y=math.min(2*kit.SPIN_LIFT,math.max(m.vel.y or 0,0)+kit.SPIN_LIFT)if OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON)end
end
if(m.vel.y or 0)<-kit.SPIN_FALL then m.vel.y=-kit.SPIN_FALL end
return false
end
function R.swatback_air(m,cc,t)
local b3,cd,ce,b4,bq=kit.unpack(m.actionArg)if bq==1 and t<kit.SWAT_STALL and(m.vel.y or 0)<0 then m.vel.y=0 end
return false
end
local function aG(m,a5,t)if a5.key=="topspin"then return false end
local auto=a5.auto
local clean=auto~=nil and((t>=auto[1]and t<=auto[2])or t>=auto[3])if a5.land==nil or clean then return set_mario_action(m,ACT_FREEFALL_LAND,0)end
local bw=kit.landing_lag(a5.land,kit.clock-kit.lcAt)if bw<a5.land then m.particleFlags=(m.particleFlags or 0)|(PARTICLE_SPARKLES or(1<<3))end
return kit.start(m,"land",0,bw)end
function kit.landing_lag(a6,av)if av~=nil and av>=0 and av<=kit.LCANCEL then return math.ceil(a6/2)end
return a6
end
function kit.z_pressed(aE)if aE-kit.zAt>=kit.TECH_LOCK then kit.zAt=aE end
kit.lcAt=aE
end
function kit.act_air(m)
local T=kit.move_of(m)if T==nil then return set_mario_action(m,ACT_FREEFALL,0)end
if kit.posed~=nil and m.playerIndex==0 then return false end
local t=m.actionTimer or 0
if aj(m)then
kit.wear(m,T.clip,kit.clip_frame(T,math.max(0,t-1)))return false
end
m.actionTimer=t+1
if t==0 then aC(m,T)end
kit.wear(m,T.clip,kit.clip_frame(T,t))
local fn=R[T.key]if fn~=nil and fn(m,T,t)then return true end
if T.key=="embershot_air"then J.embershot(m,T,t)end
if T.key=="hammerthrow_air"then J.hammerthrow(m,T,t)end
if T.key~="topspin"then OF.util.optional("update_air_without_turn",nil,m)end
if T.key=="topspin"then
m.vel.x=(m.forwardVel or 0)*sins(m.faceAngle.y)m.vel.z=(m.forwardVel or 0)*coss(m.faceAngle.y)end
if kit.fast and m.playerIndex==0 and(m.vel.y or 0)>-kit.FAST_FALL and(m.vel.y or 0)<=0 then
m.vel.y=-kit.FAST_FALL
end
local ad=OF.util.optional("perform_air_step",nil,m,0)if T.key=="topspin"and ad==AIR_STEP_LANDED then m.vel.y=0 end
if m.playerIndex~=0 then return false end
if ad==AIR_STEP_LANDED and T.key~="topspin"then return aG(m,T,t)end
if ad==AIR_STEP_GRABBED_LEDGE then return set_mario_action(m,ACT_LEDGE_GRAB,0)end
if t+1>=T.faf then
if T.helpless and OF.gm_ko_set_helpless~=nil then OF.gm_ko_set_helpless(true)end
if T.key=="topspin"and ad==AIR_STEP_LANDED then return set_mario_action(m,ACT_FREEFALL_LAND,0)end
return set_mario_action(m,ACT_FREEFALL,0)end
return false
end
if kit.ACT_GROUND~=nil then at_load("hook_mario_action",kit.ACT_GROUND,{every_frame=kit.act_ground})end
if kit.ACT_DASH~=nil then at_load("hook_mario_action",kit.ACT_DASH,{every_frame=kit.act_dash})end
if kit.ACT_AIR~=nil then at_load("hook_mario_action",kit.ACT_AIR,{every_frame=kit.act_air})end
local function has(value,bE)return OF.util.has_flag(value or 0,bE)end
local function take(m,button)if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
if OF.util.asks(OF.input,"take")then OF.input.take(m,button)end
local c=m.controller
if c~=nil and has(c.buttonPressed,button)then c.buttonPressed=c.buttonPressed-button end
end
kit.JUMP_BUTTONS=(X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080)kit.raw={x=0,y=0}kit.away={x=99,y=99}kit.clock=0
kit.zAt=-99
kit.lcAt=-99
kit.fast=false
kit.ledgeT=0
kit.prevAction=0
local function api()return OF.gm_ko_api
end
local function fighting()
local a=api()return a~=nil and a.fighting()end
local function ag(m)
local br=OF.gm_ko_stick_yaw~=nil and OF.gm_ko_stick_yaw(m,64,0)or 0x4000
local diff=((m.faceAngle.y or 0)-br+0x8000)%0x10000-0x8000
return math.abs(diff)<0x4000
end
kit.faces_right=ag
function kit.aerial_for(aU,aV,aH)aU,aV=tonumber(aU)or 0,tonumber(aV)or 0
if aV>=kit.STICK and aV>=math.abs(aU)then return"wheelkick"end
if-aV>=kit.STICK and-aV>=math.abs(aU)then return"corkscrew"end
if math.abs(aU)>=kit.STICK then
if(aU>0)==(aH==true)then return"hammerfist"end
return"mulekick"end
return"splitkick"end
function kit.ground_for(aL,sy,a7,aI,running,aM)aL,sy=tonumber(aL)or 0,tonumber(sy)or 0
local up=sy>=kit.STICK and sy>=math.abs(aL)
local a8=-sy>=kit.STICK and-sy>=math.abs(aL)
local bF=math.abs(aL)>=kit.STICK and math.abs(aL)>math.abs(sy)if bF and a7 then return"charge_side"end
if up and aI then return"charge_up"end
if a8 and aI then return"charge_down"end
if running then return"tackle"end
if a8 or aM then return"shinsweep"end
if up then return"arcswipe"end
if math.abs(aL)>=kit.STICK then
if sy>kit.REST then return"pivot_hi"end
if sy<-kit.REST then return"pivot_lo"end
return"pivot"end
return"pop"end
function kit.special_for(a9,aW)a9,aW=tonumber(a9)or 0,tonumber(aW)or 0
if aW>=kit.STICK and aW>=math.abs(a9)then return"up"end
if-aW>=kit.STICK and-aW>=math.abs(a9)then return"down"end
if math.abs(a9)>=kit.STICK then return"side"end
return"neutral"end
local function am(m)
local aT=OF.act.of(m)or 0
if aT==kit.ACT_GROUND or aT==kit.ACT_DASH then return true end
if has(aT,ae)then return false end
local group=aT&(ACT_GROUP_MASK or 0x1C0)return group==(ACT_GROUP_STATIONARY or 0)or group==(ACT_GROUP_MOVING or 0x40)end
local P={}for _,bx in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,ACT_FREEFALL,ACT_SIDE_FLIP,ACT_BACKFLIP,ACT_LONG_JUMP,ACT_WALL_KICK_AIR,ACT_TOP_OF_POLE_JUMP})do
if bx~=nil then P[bx]=true end
end
kit.AIR_FROM=P
function kit.jump(m)if has(m.action or 0,N)then
if kit.mine(OF.act.of(m))and ACT_FREEFALL~=nil then
if OF.gm_ko_spent~=nil and OF.gm_ko_spent("air")then return false end
set_mario_action(m,ACT_FREEFALL,0)end
return OF.gm_ko_air_jump~=nil and OF.gm_ko_air_jump(m)or false
end
kit.start(m,"squat",0)kit.squatHeld=true
return true
end
function kit.leave_squat(m)
local c=m.controller
local bG=c~=nil and((tonumber(c.buttonDown)or 0)&(kit.JUMP_BUTTONS|A_BUTTON))~=0
local ba=kit.squatTap==true
kit.squatTap=nil
set_mario_action(m,ACT_JUMP,0)if(not bG and not ba)and m.vel~=nil and OF.korules~=nil then
m.vel.y=(m.vel.y or 0)*(OF.korules.SHORT_HOP or 0.55)
OF.korules.hop=nil
end
return true
end
function kit.read(m)
local c=m.controller
local G=tonumber(c.buttonPressed)or 0
local sx,aN=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
local X=OF.act.of(m)or 0
local aw=has(X,N)
local a=api()if kit.mine(X)then
local az=kit.move_of(m)
local t=m.actionTimer or 0
if has(G,A_BUTTON)and az~=nil and az.chain~=nil and t>=kit.CHAIN_FROM then
take(m,A_BUTTON)return kit.start(m,az.chain,0)~=nil
end
if has(G,A_BUTTON)and az~=nil and az.key=="squat"and aN>=kit.STICK and aN>=math.abs(sx)then
take(m,A_BUTTON)kit.squatTap,kit.squatHeld=nil,nil
return kit.start(m,"charge_up",0)~=nil
end
local free=az~=nil and az.iasa~=nil and t>=az.iasa and not aj(m)if not free and not(a~=nil and a.turbo_open())then
if has(G,A_BUTTON)then take(m,A_BUTTON)end
if has(G,B_BUTTON)and not(az~=nil and az.key=="topspin")then take(m,B_BUTTON)end
return nil
end
end
if m.heldObj~=nil then return nil end
if has(X,ae)and not kit.mine(X)then return nil end
if OF.gm_ko_busy~=nil and OF.gm_ko_busy(m)and not kit.mine(X)then
if has(G,A_BUTTON)then take(m,A_BUTTON)end
if has(G,B_BUTTON)then take(m,B_BUTTON)end
return nil
end
if aw and OF.gm_ko_helpless~=nil and OF.gm_ko_helpless()then return nil end
if aw and OF.koshield~=nil and type(OF.koshield.helpless)=="function"and OF.koshield.helpless()then
return nil
end
if has(G,Z_TRIG)then return nil end
if(G&kit.JUMP_BUTTONS)~=0 and not has(X,ACT_FLAG_SWIMMING or 0x2000)then
if kit.jump(m)then return true end
end
local bb=math.abs(sx)>=kit.STICK and kit.away.x<=kit.FLICK
local bd=math.abs(aN)>=kit.STICK and kit.away.y<=kit.FLICK
if aw and not P[X]and not kit.mine(X)then
if has(G,A_BUTTON)then take(m,A_BUTTON)end
if has(G,B_BUTTON)then take(m,B_BUTTON)end
return nil
end
if(has(G,A_BUTTON)or has(G,B_BUTTON))and(aw or am(m))and OF.util.asks(OF.koitems,"hammer_held")and OF.koitems.hammer_held()then
if has(G,A_BUTTON)then take(m,A_BUTTON)end
if has(G,B_BUTTON)then take(m,B_BUTTON)end
if aw and kit.mine(X)then set_mario_action(m,ACT_FREEFALL,0)end
return kit.start(m,aw and"hammerthrow_air"or"hammerthrow",0)~=nil
end
if aw then
if has(G,A_BUTTON)then
take(m,A_BUTTON)return kit.start(m,kit.aerial_for(sx,aN,ag(m)),0)~=nil
end
if has(G,B_BUTTON)then
take(m,B_BUTTON)
local which=kit.special_for(sx,aN)if which=="up"then
if ak("up")then return true end
ao("up")return kit.start(m,"risingcut",0)~=nil
elseif which=="down"then
if ak("spin")then return true end
ao("spin")return kit.start(m,"topspin",0,0)~=nil
elseif which=="side"then
m.faceAngle.y=OF.gm_ko_stick_yaw(m,sx,0)
local bs=ak("side")and 0 or 1
ao("side")return kit.start(m,"swatback_air",0,bs)~=nil
end
return kit.start(m,"embershot_air",0)~=nil
end
return nil
end
if not am(m)then
if has(G,A_BUTTON)then take(m,A_BUTTON)end
if has(G,B_BUTTON)then take(m,B_BUTTON)end
return nil
end
if has(G,A_BUTTON)then
take(m,A_BUTTON)
local group=X&(ACT_GROUP_MASK or 0x1C0)
local running=group==(ACT_GROUP_MOVING or 0x40)and(m.forwardVel or 0)>=kit.DASH_SPEED
local aO=X==ACT_CROUCHING or X==ACT_START_CROUCHING
local key=kit.ground_for(sx,aN,bb,bd,running,aO)if key=="charge_side"or key=="pivot"or key=="pivot_hi"or key=="pivot_lo"then
m.faceAngle.y=OF.gm_ko_stick_yaw(m,sx,0)end
return kit.start(m,key,0)~=nil
end
if has(G,B_BUTTON)then
take(m,B_BUTTON)
local which=kit.special_for(sx,aN)if which=="up"then
if ak("up")then return true end
ao("up")return kit.start(m,"risingcut",0)~=nil
elseif which=="down"then
return kit.start(m,"topspin",0,1)~=nil
elseif which=="side"then
m.faceAngle.y=OF.gm_ko_stick_yaw(m,sx,0)return kit.start(m,"swatback",0)~=nil
end
return kit.start(m,"embershot",0)~=nil
end
return nil
end
function kit.move_frame(m)
local c=m.controller
local bX=tonumber(c.stickY)or 0
local al=OF.act.of(m)or 0
local bf=has(al,N)if not bf then kit.fast=false end
if bf and not kit.fast and(m.vel.y or 0)<=0 and-bX>=50 and kit.away.y<=kit.FLICK
and(P[al]or kit.mine(al))then
kit.fast=true
m.vel.y=-kit.FAST_FALL
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_SPARKLES or(1<<3))end
if kit.fast and P[al]and(m.vel.y or 0)>-kit.FAST_FALL then m.vel.y=-kit.FAST_FALL end
local a=api()
local bg=a~=nil and a.air_kb(kit.prevAction)if bg and a.ground_kb(al)then kit.try_tech(m)end
if not bf and al~=ACT_LEDGE_GRAB then kit.ledgeFresh=true end
if ACT_LEDGE_GRAB~=nil and al==ACT_LEDGE_GRAB and kit.ledgeT==0 then
kit.ledgeSafe=kit.ledgeFresh~=false
kit.ledgeFresh=false
end
if ACT_LEDGE_GRAB~=nil and al==ACT_LEDGE_GRAB then
kit.ledgeT=kit.ledgeT+1
if has(c.buttonPressed,A_BUTTON)then
take(m,A_BUTTON)return kit.ledge_sweep(m)end
if kit.ledgeT>kit.LEDGE_MOST then
kit.ledgeT=0
return set_mario_action(m,ACT_FREEFALL,0)end
else
kit.ledgeT=0
end
if a~=nil and a.ground_kb(al)and a.hitstun()<=0 and(m.actionTimer or 0)>4
and has(c.buttonPressed,A_BUTTON)then
take(m,A_BUTTON)return kit.start(m,"wakeup",0)end
return nil
end
function kit.try_tech(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
if kit.clock-kit.zAt>kit.TECH_WINDOW then return false end
kit.zAt=-99
local bP=tonumber(kit.raw.x)or tonumber(m.controller.stickX)or 0
m.forwardVel=0
if math.abs(bP)>=kit.STICK and OF.gm_ko_stick_yaw~=nil then
m.faceAngle.y=OF.gm_ko_stick_yaw(m,64,0)kit.start(m,"tech_roll",0,bP>0 and 1 or 2)else
kit.start(m,"tech",0)end
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_SPARKLES or(1<<3))
local a=api()if a~=nil and OF.util.asks(a,"clear_hitstun")then a.clear_hitstun()end
return true
end
function kit.ledge_sweep(m)
local yaw=m.faceAngle.y or 0
local x,z=m.pos.x+sins(yaw)*60,m.pos.z+coss(yaw)*60
local y=OF.util.optional("find_floor_height",nil,x,m.pos.y+300,z)if type(y)~="number"or y<m.pos.y-50 or y>m.pos.y+300 then return false end
m.pos.x,m.pos.y,m.pos.z=x,y,z
kit.ledgeT=0
return kit.start(m,"ledgesweep",0)~=nil
end
function kit.waveland(m,vx,vz)
local speed=math.sqrt((vx or 0)^2+(vz or 0)^2)*kit.WAVE_KEEP
if speed<4 then return false end
m.faceAngle.y=atan2s(vz,vx)m.forwardVel=speed
return kit.start(m,"waveland",0)~=nil
end
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
function part.before_moveset(m)if m==nil or m.playerIndex~=0 or not fighting()then return nil end
local c=m.controller
if c==nil or OF.act.of(m)==nil then return nil end
kit.clock=kit.clock+1
if has(tonumber(c.buttonPressed)or 0,Z_TRIG)then kit.z_pressed(kit.clock)end
local bQ,bR=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
kit.raw.x,kit.raw.y=bQ,bR
if math.abs(bQ)<kit.REST then kit.away.x=0 elseif kit.away.x<99 then kit.away.x=kit.away.x+1 end
if math.abs(bR)<kit.REST then kit.away.y=0 elseif kit.away.y<99 then kit.away.y=kit.away.y+1 end
local aP=kit.move_frame(m)if aP==nil then aP=kit.read(m)end
kit.prevAction=OF.act.of(m)or 0
if aP then return true end
if OF.util.asks(OF.komoves,"snap_turn")and am(m)and OF.util.asks(OF.gm_ko_api,"flat_on")and OF.gm_ko_api.flat_on()then
OF.komoves.snap_turn(m)end
return nil
end
function part.hit_kind(aQ,kind)
local bS=kit.state_of(aQ)if bS==nil then return nil end
return bS.key
end
function part.cleanup()kit.queue={}kit.fast=false
kit.ledgeT=0
kit.ledgeFresh,kit.ledgeSafe=true,true
kit.lastLanded=nil
if OF.kohit~=nil then OF.kohit.forget()end
local m=gMarioStates[0]if m~=nil and kit.mine(OF.act.of(m))then
if has(m.action,N)then set_mario_action(m,ACT_FREEFALL,0)else set_mario_action(m,ACT_IDLE,0)end
end
return nil
end
function kit.ball_on_me(m,ax,kind,aB)
local a=api()if a==nil or kind==nil or ax==nil or kind.hurts~="burn"then return nil end
if OF.gamemodes.current()~=a.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local from=OF.util.optional("network_local_index_from_global",nil,aB)if type(from)~="number"or OF.gamemodes.role(from)~=a.ROLE_FIGHT then return nil end
if not a.fighting()then return false end
local bH=kit.move_of(m)if bH~=nil and(bH.key=="swatback"or bH.key=="swatback_air")and(m.actionTimer or 0)<=16 then
return true
end
local aR=gMarioStates[from]
local d=kit.damage_of(aR,nil,"embershot")
local yaw=tonumber(ax.oMoveAngleYaw)or 0
return a.take_hit({pos={x=ax.oPosX or 0,y=ax.oPosY or 0,z=ax.oPosZ or 0},faceAngle={y=yaw},flags=0},"embershot",d,aB)~=nil
end
OF.powerups=OF.powerups or{}
OF.powerups.BALL_DOORS=OF.powerups.BALL_DOORS or{}table.insert(OF.powerups.BALL_DOORS,kit.ball_on_me)
function kit.register_rows()
local a=api()if a==nil or a.MOVES==nil then return false end
for key,row in pairs(kit.ROWS)do a.MOVES[key]=row end
return true
end
kit.register_rows()kit.CONTROLS={"A + Stick - attack; flick: charged strike","B + Stick - specials; X or Y - jump","Z just before an air attack lands - quick landing",}kit.posed=nil
function kit.pose(key,frame)if key==nil then kit.posed=nil return true end
local id=kit.ID[key]if id==nil then
local bh="of_sm_"..tostring(key)if OF.anim==nil or OF.anim.CLIPS[bh]==nil then return false end
kit.posed={key=key,clip=bh,frame=tonumber(frame),t=0}return true
end
kit.posed={key=key,id=id,frame=tonumber(frame),t=0}return true
end
function kit.pose_frame(m)
local p=kit.posed
if p==nil or m==nil or m.playerIndex~=0 then return false end
if p.clip~=nil then
local row=OF.anim.CLIPS[p.clip]
local f=p.frame
if f==nil then
f=p.t%row.frames
p.t=p.t+1
end
kit.wear(m,p.clip,f)return true
end
local bt=kit.LIST[p.id]
local bi=aq(bt.act)if bi==nil or bt.clip==nil then return false end
local row=OF.anim~=nil and OF.anim.CLIPS[bt.clip]or nil
if row==nil then return false end
local f=p.frame
if f==nil then
f=p.t%row.frames
p.t=p.t+1
end
if OF.act.of(m)~=bi then set_mario_action(m,bi,kit.pack(p.id,0,0,0,0))end
m.actionArg=kit.pack(p.id,0,0,0,0)m.actionTimer=f+1
kit.wear(m,bt.clip,f)if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)if kit.posed~=nil then kit.pose_frame(m)end
end)
function kit.ready()return kit.ACT_GROUND~=nil and type(kit.read)=="function"end
