OF=OF or{}
local a9={}
if type(smlua_model_util_get_id)=="function"then a9.MODEL=smlua_model_util_get_id("of_dr_drum_geo")end
if type(smlua_collision_util_get)=="function"then a9.MESH=smlua_collision_util_get("of_dr_drum_col")end
OF.gm_drumroll=OF.gm_drumroll or{}
OF.gm_drumroll.DRUM=a9
local aq="on"
local R="turn"
local ah="out"
local a2="ofM_RollAt"
local aA="ofM_RollLevel"
local aH="ofM_RollArea"
local ba="ofRollAim"
local T=480
local a3=32.0
local aE=65536/(2*math.pi)
local bn=math.floor(a3/T*aE)
local aB={even=32.0,gentle=26.0,quick=42.0,vicious=56.0}
local ak="even"
local function bH()
local rim=aB[OF.gamemodes.option_now("pace")or ak]
or aB[ak]
local left=OF.gamemodes.time_left()
if left~=nil and left<=15 and rim<aB.quick then rim=aB.quick end
return rim
end
local function aI()
return math.floor(bH()/T*aE)
end
local av=32
local bO=bn/av
local function bh()
return aI()/av
end
local bI=-1
local O=16
local bJ=64
local a4=170
local aY=15
local ab=1400
local ao=900
local bo=600
local aa=2000
local bp=1.6
local aZ=220
local aJ=60
local a_=1300
local bB=12
local a5=1500
local bb=90
local aT=8000
local bi=45
local ae,U=nil,nil
local aw=nil
local frame=0
local bj=6
local aK=0
local ax=nil
local out=false
local aP=false
local aF=false
local J,G=nil,nil
local P=0
OF.gamemodes.hook("drumroll",HOOK_ON_LEVEL_INIT,function()
ae,U=nil,nil
aw=nil
J=nil
end)
local N,X=false,false
local aC,al,ay=nil,nil,nil
local aQ=false
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local ag=at_load("allocate_mario_action",
ACT_GROUP_AUTOMATIC|ACT_FLAG_STATIONARY|ACT_FLAG_INVULNERABLE)
OF.gm_drumroll=OF.gm_drumroll or{}
OF.gm_drumroll.OPERATE=ag
OF.gm_drumroll.ROLL_CAP=bn
OF.gm_drumroll.ROLL_STEP=bO
OF.gm_drumroll.LOG_RADIUS=T
OF.gm_drumroll.RIM_TARGET=a3
OF.gm_drumroll.RIDER_STEP=a4
OF.gm_drumroll.RIDERS_WIDE=aY
OF.gm_drumroll.LOG_HALF_LENGTH=ab
OF.gm_drumroll.PODIUM_AWAY=aa
OF.gm_drumroll.OUT_DROP=bo
OF.gm_drumroll.AIM_STOPS=O
OF.gm_drumroll.roll_cap=aI
OF.gm_drumroll.roll_step=bh
function OF.gm_drumroll_rim_speed()
return aI()*(2*math.pi/65536)*T
end
function OF.gm_drumroll.slot_offset(cc)
local r=math.floor(cc or 0)%aY
local cd=(r%2==0)and 1 or-1
return cd*math.ceil(r/2)*a4
end
function OF.gm_drumroll.rider_rank(bC)
local bT=0
for _,entry in ipairs(OF.gamemodes.with_role(aq))do
local np=entry.np or gNetworkPlayers[entry.localIndex]
if np~=nil and np.globalIndex~=nil and np.globalIndex<(bC or 0)then bT=bT+1 end
end
return bT
end
local function aL()
return a9.MESH
end
local function a0()
if gGlobalObjectCollisionData==nil then return nil end
return gGlobalObjectCollisionData.checkerboard_platform_seg8_collision_0800D710
end
local mode={
key="drumroll",
caps={tiebreak=false},
resultsBy="survival",
notInTheRace={turn=true},
name="Drum Roll",
blurb="the riders walk the drum, one player turns it - stay on",
how="The riders stand along one huge drum over the place.\n"
.."One player watches from a podium and turns it.\n"
.."Walk against the roll - riders only have the stick.\n"
.."Fall past the line under the drum and you are out.\n"
.."Last one still up wins.",
minPlayers=2,
pinsOnPlayers=false,
maps=(function()
local out={}
for _,key in ipairs(OF.gamemodes.TILE_ARENAS or{})do
if key~="tower"then out[#out+1]=key end
end
return out
end)(),
saysOut=true,
room={sweep={"cannons"},rules={interactions=0}},
defaultLimit=60,
target={name="round length",
asks="Round length",clock=true,
help="the riders still on the drum at the buzzer win",
default=60,min=60,max=240,step=30},
out_cause=function()return OF.lang.t("Off the drum")end,
teams=false,
music=SEQ_LEVEL_SLIDE,
lensRole=ah,
aims={
[aq]="Walk against the roll. You cannot jump - stay on your feet.",
[R]="Push the stick up and down to turn the drum. Time the reversal.",
[ah]="You are out - watch the rest.",
},
options={
{key="pace",name="Drum speed",
help="the speed at the rim, which a rider walks against",
choices={
{key="even",name="normal",
help="fast enough that nobody strolls; a reversal can be read"},
{key="gentle",name="gentle",
help="a walk rather than a run, for a lobby learning it"},
{key="quick",name="quick",
help="a reversal is a decision made late"},
{key="vicious",name="vicious",
help="one turn can clear the drum of anybody not reading"},
}},
OF.oneall.ROLE_OPTION,
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
local function ap(bK)
local ce=gNetworkPlayers[bK or 0]
if ce==nil then return false end
if gGlobalSyncTable[aA]~=ce.currLevelNum then return false end
if gGlobalSyncTable[aH]~=ce.currAreaIndex then return false end
return true
end
local function bk()
local bL=gGlobalSyncTable[a2]
if type(bL)~="string"or bL==""then return nil end
local x,y,z,axis,round,top=
string.match(bL,"^(-?%d+) (-?%d+) (-?%d+) (%d+) (%d+) (-?%d+)$")
if x==nil then return nil end
return{
packed=bL,
x=tonumber(x),y=tonumber(y),z=tonumber(z),
axisScale=tonumber(axis)/1000,
roundScale=tonumber(round)/1000,
top=tonumber(top),
}
end
local function a6()
if not ap(0)then return nil end
return bk()
end
local function bd(at)return at.y+at.top end
local function aM(at)
return at.x,bd(at)+aZ,at.z+aa
end
local function bf()return OF.gamemodes.role(0)end
local function ai()return bf()==aq end
local function ad()return bf()==R end
local function aR()return bf()==ah end
local function bq()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(aq))do
if OF.util.can_play(entry.localIndex)
and ap(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function br()
local found=OF.gamemodes.with_role(R)
return found[1]
end
local bs=30*30
local az=0
local function bG()
local at=br()
if at==nil then return 0 end
local row=gPlayerSyncTable[at.localIndex]
if row==nil then return 0 end
local bt=tonumber(row[ba])or 0
if bt>O then bt=O end
if bt<-O then bt=-O end
return bt/O
end
local function aO(x,z,bV)
local best=bV
for _,offset in ipairs({-ab,0,ab})do
for _,across in ipairs({0,aa})do
local here=OF.util.optional("find_floor_height",nil,
x+offset,bV+200,z+across)
if type(here)=="number"and here>gLevelValues.floorLowerLimit
and here>best then
best=here
end
end
end
return best
end
local function a1(x,y,z)
OF.util.publish(a2,string.format("%.0f %.0f %.0f %.0f %.0f %.0f",
x,y,z,
math.floor(ab/aC*1000+0.5),
math.floor(T/ay*1000+0.5),
math.floor(T+0.5)))
end
function mode.pin()
local cf=gNetworkPlayers[0]
local m=gMarioStates[0]
if cf==nil or m==nil or m.pos==nil then return end
if aL()==nil then
N=true
return
end
local bM,bN,count,aG=0,0,0,nil
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.participants()))do
local other=gMarioStates[entry.localIndex]
if other~=nil and other.pos~=nil then
bM=bM+other.pos.x
bN=bN+other.pos.z
count=count+1
if aG==nil or other.pos.y<aG then aG=other.pos.y end
end
end
if count==0 then
bM,bN,count,aG=m.pos.x,m.pos.z,1,m.pos.y
end
local x=math.floor(bM/count+0.5)
local z=math.floor(bN/count-aa*0.5+0.5)
local am=OF.util.optional("find_floor_height",nil,
x,aG or m.pos.y,z)
if type(am)~="number"or am<=gLevelValues.floorLowerLimit then
am=aG or m.pos.y
end
am=math.floor(aO(x,z,math.floor(am+0.5))+0.5)
local bW=OF.util.optional("find_ceil_height",nil,x,am+100,z)
if type(bW)=="number"
and bW-am<ao+T+aZ+400 then
X=true
return
end
OF.util.publish(aA,cf.currLevelNum)
OF.util.publish(aH,cf.currAreaIndex)
local b5=am+ao
if aC~=nil then
a1(x,b5,z)
return
end
G={x=x,y=am+a5,z=z,ground=am}
P=0
J=OF.slots.spawn_non_sync(
id_bhvLllHexagonalMesh,a9.MODEL,
G.x,G.y,G.z,function(o)
o.oCollisionDistance=aT
o.oFaceAngleYaw=0
o.oFaceAnglePitch=0
o.oFaceAngleRoll=0
end,true)
if J==nil then N=true end
end
local function measure()
if J==nil or G==nil then return true end
P=P+1
local mesh=aL()
if mesh~=nil and OF.util.owns(J)then
J.collisionData=mesh
J.oCollisionDistance=aT
end
if P<3 then return false end
local from=G.y+a_
local b6=G.ground+a5*0.5
local function bP(here)
return type(here)=="number"and here>b6
end
local top=OF.util.optional("find_floor_height",nil,
G.x,from,G.z)
if not bP(top)then
if P<bb then return false end
N=true
return true
end
local function bl(dx,dz)
local near,b9=0,a_
for _=1,bB do
local bX=(near+b9)*0.5
local here=OF.util.optional("find_floor_height",nil,
G.x+dx*bX,from,G.z+dz*bX)
if bP(here)then near=bX else b9=bX end
end
return near
end
local bu=math.min(bl(1,0),bl(-1,0))
local bw=math.min(bl(0,1),bl(0,-1))
if OF.util.owns(J)then OF.util.optional("obj_mark_for_deletion",nil,J)end
J=nil
if bu<40 or bw<40 then
N=true
return true
end
aC=math.max(bu,bw)
al=math.min(bu,bw)
ay=top-G.y
if ay<=40 or math.abs(ay-al)>al*0.35 then
N=true
return true
end
a1(G.x,G.ground+ao,G.z)
return true
end
function OF.gm_drumroll_forget()
aC,al,ay=nil,nil,nil
end
function mode.setup(players,aU)
if aU==nil or tonumber(aU.limit)==nil then
local want=OF.util.clamp(math.floor(tonumber(aU~=nil
and aU.target)or OF.gamemodes.target_for(mode.key)
or mode.target.default),mode.target.min,mode.target.max)
OF.gamemodes.set_round_clock(want)
end
local it=OF.oneall.deal(players,1,mode.key)
local pick=nil
for _,entry in ipairs(players)do
if it[entry.localIndex]then
OF.gamemodes.set_role(entry.localIndex,R)
pick=entry
else
OF.gamemodes.set_role(entry.localIndex,aq)
end
end
OF.util.report(pick~=nil,"Nobody could be put at the switch.")
end
function mode.late_join(b7)
return ah
end
mode.leadPin={
keys={a2,aA,aH},
step=function()return measure()end,
facts=function()
local cg={noroom=X and 1 or nil,nomesh=N and 1 or nil}
X,N=false,false
return cg
end,
take=function(bY)
X=bY.noroom~=nil
N=bY.nomesh~=nil
end,
}
function mode.on_start()
frame=0
az=0
aK=0
ax=nil
out=false
aP=false
aF=false
aQ=false
end
function mode.terms()
local pace=OF.gamemodes.option_showing(mode.key,"pace")or ak
if pace==ak then
return OF.lang.t("the last one still up when the clock stops")
end
return OF.lang.fill("the last one still up - the drum turns @",
OF.lang.t(pace=="gentle"and"gentler"
or pace=="quick"and"quicker"or"vicious"))
end
function mode.standing(a7)
local role=OF.gamemodes.role(a7)
if role==ah then return"OUT"end
if role==R then return"TURN"end
if not OF.util.can_play(a7)then return"AWAY"end
return"ON"
end
local function build(at)
aw=at.packed
local mesh=aL()
ae=OF.slots.spawn_non_sync(
id_bhvLllHexagonalMesh,a9.MODEL,
at.x,at.y,at.z,function(o)
o.oCollisionDistance=aT
if mesh~=nil then o.collisionData=mesh end
o.oFaceAngleYaw=0
o.oFaceAngleRoll=0
o.oFaceAnglePitch=0
OF.util.optional("obj_scale_xyz",nil,o,
at.axisScale,at.roundScale,at.roundScale)
end,true)
local px,py,pz=aM(at)
local bZ=a0()
U=OF.util.optional("spawn_non_sync_object",nil,
id_bhvLllHexagonalMesh,E_MODEL_CHECKERBOARD_PLATFORM,
px,py,pz,OF.util.spawn_setup(function(o)
o.oCollisionDistance=aT
if bZ~=nil then o.collisionData=bZ end
o.oFaceAngleYaw=0
o.oFaceAnglePitch=0
o.oFaceAngleRoll=0
OF.util.optional("obj_scale",nil,o,bp)
end))
if U~=nil then OF.util.own(U,id_bhvLllHexagonalMesh)end
end
local function aS()
for _,b0 in ipairs({ae,U})do
if OF.util.owns(b0)then
OF.util.optional("obj_mark_for_deletion",nil,b0)
end
end
ae,U=nil,nil
aw=nil
end
local function b8(at)
local mesh=aL()
if OF.util.owns(U)then
local b_=a0()
if b_~=nil then U.collisionData=b_ end
U.oCollisionDistance=aT
end
if not OF.util.owns(ae)then return end
if mesh~=nil then ae.collisionData=mesh end
ae.oCollisionDistance=aT
local wanted=0
if frame>=bi then
wanted=bG()*aI()*bI
end
local step=bh()
if aK<wanted then
aK=math.min(wanted,aK+step)
elseif aK>wanted then
aK=math.max(wanted,aK-step)
end
local delta=math.floor(aK+0.5)
ae.oAngleVelPitch=delta
local face=ae.oFaceAnglePitch+delta
if face>0x10000 then face=face-0x10000 end
if face<-0x10000 then face=face+0x10000 end
if delta~=0 and math.floor(ae.oFaceAnglePitch/0x2000)
~=math.floor(face/0x2000)then
OF.gamemodes.round_sound_throttled("drumroll",bj,
SOUND_GENERAL_UNKNOWN1_2,ae)
end
local bU=(delta>0 and 1)or(delta<0 and-1)or 0
if bU~=0 then
if ax~=nil and bU~=ax and ai()then
OF.gamemodes.cue("hazard",nil,"logturn")
end
ax=bU
end
ae.oFaceAnglePitch=face
end
function mode.scenery()
if N or X then return end
local at=a6()
if at==nil or not OF.util.round_screen()then
if aw~=nil then aS()end
return
end
frame=frame+1
if aw~=at.packed then
aS()
build(at)
end
b8(at)
end
local function bD(at)
if aF then return end
if not OF.util.asks(OF.net,"snap_to")then return end
local ch=gNetworkPlayers[0]
if ch==nil then return end
if ad()then
local cj,py,ck=aM(at)
OF.net.snap_to(cj,py+aJ,ck,-0x8000)
OF.util.camera_behind_soon()
aF=true
return
end
if not ai()then return end
OF.net.snap_to(at.x+OF.gm_drumroll.slot_offset(OF.gm_drumroll.rider_rank(ch.globalIndex)),
bd(at)+aJ,at.z,0)
OF.util.camera_behind_soon()
aF=true
end
local function bE(at)
if not OF.util.asks(OF.net,"snap_to")then return end
local ci=gNetworkPlayers[0]
local offset=OF.gm_drumroll.slot_offset(OF.gm_drumroll.rider_rank(ci~=nil and ci.globalIndex or 0))
local aV=OF.util.optional("find_floor_height",nil,
at.x+offset,at.y-ao+200,at.z-aa*0.5)
if type(aV)~="number"or aV<=gLevelValues.floorLowerLimit then
aV=at.y-ao
end
OF.net.snap_to(at.x+offset,aV+40,at.z-aa*0.5,0)
OF.util.camera_behind_soon()
end
local function b1(at)
if out or not ai()then return end
out=true
OF.gamemodes.set_role(0,ah)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
bE(at)
end
local function bQ()
local best,bx=nil,nil
for _,entry in ipairs(bq())do
if entry.localIndex~=0 then
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or near<bx then best,bx=entry,near end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function bz(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
aP=false
return
end
local b2=bQ()
if b2==nil then
OF.util.report(false,"There is nobody left on the drum.")
return
end
aP=OF.spectate.start(b2)==true
end
local function bg(m)
if not ai()then return end
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
OF.input.take(m,A_BUTTON|B_BUTTON|Z_TRIG)
end
local aD,aW=nil,nil
function mode.refused_move(m,bR)
if m==nil or m.playerIndex~=0 or not ai()then return nil end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if aW==nil then
aW={}
for _,ca in ipairs({ACT_DIVE,ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,
ACT_GROUND_POUND,ACT_SLIDE_KICK,ACT_DIVE_SLIDE})do
if ca~=nil then aW[ca]=true end
end
end
if aW[bR]then return 1 end
if aD==nil then
aD={}
for _,cb in ipairs({ACT_START_CROUCHING,ACT_CROUCHING,ACT_STOP_CROUCHING,
ACT_CROUCH_SLIDE,ACT_START_CRAWLING,ACT_CRAWLING,
ACT_STOP_CRAWLING})do
if cb~=nil then aD[cb]=true end
end
end
if aD[bR]then return 1 end
return nil
end
OF.gamemodes.hook("drumroll",HOOK_BEFORE_SET_MARIO_ACTION,function(m,b3)
return mode.refused_move(m,b3)
end)
OF.gm_drumroll.refused_move=mode.refused_move
OF.gm_drumroll.mode=mode
local function bF(m)
if m==nil then return false end
m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.faceAngle.x=0
m.faceAngle.y=-0x8000
if m.marioObj~=nil then m.marioObj.oMoveAngleYaw=-0x8000 end
local at=a6()
if at~=nil and m.pos~=nil then
local cl,py,cm=aM(at)
m.pos.x,m.pos.y,m.pos.z=cl,py+aJ,cm
end
local b4=0
if m.controller~=nil and not OF.util.menu_has_screen()then
b4=m.controller.stickY or 0
end
local aX=math.floor(b4/bJ*O+0.5)
if aX>O then aX=O end
if aX<-O then aX=-O end
if ad()then
OF.util.publish_row(0,ba,aX)
if aX~=0 then aQ=true end
end
if m.marioObj~=nil and m.marioObj.header~=nil then
local bS=m.marioObj.header.gfx
if bS~=nil and bS.pos~=nil and m.pos~=nil then
bS.pos.x,bS.pos.y,bS.pos.z=m.pos.x,m.pos.y,m.pos.z
end
end
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_IDLE_HEAD_CENTER)
return false
end
if ag~=nil then
at_load("hook_mario_action",ag,{every_frame=bF})
end
local function a8(m)
if ag==nil or not ad()then return end
if m.action==ag then return end
if a6()==nil then return end
OF.util.optional("set_mario_action",nil,m,ag,0)
end
function mode.update()
local at=a6()
if at==nil then
aF=false
return
end
bD(at)
if aR()or ad()then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if m.pos.y<bd(at)-bo then b1(at)end
end
function mode.before_mario_update(m)
if aR()then
bz(m)
return
end
a8(m)
bg(m)
end
function mode.host_update()
if N then
OF.gamemodes.abandon("This build has no drum to turn.")
return
end
if X then
OF.gamemodes.abandon("There is not enough air over this floor.")
return
end
if J~=nil then
measure()
return
end
if OF.oneall.role_gone(R)then
OF.gamemodes.abandon("Nobody is turning the drum any more.")
return
end
if bG()==0 then
az=az+1
if az>=bs then
OF.gamemodes.abandon("Nobody is turning the drum any more.")
return
end
else
az=0
end
local left=bq()
if#left==0 and#OF.gamemodes.still_here()>1 then
OF.oneall.note_loser(mode.key,{[R]=true})
local who=br()
if who~=nil and who.np~=nil then
OF.gamemodes.finish("@ won - turned everybody off the drum.",
who.np.name,who.np.name)
else
OF.gamemodes.finish("The drum took everybody.")
end
end
end
function mode.on_timeout()
local left=bq()
OF.oneall.note_loser(mode.key,{[R]=true})
if#left==1 then
OF.gamemodes.finish("@ won.",
left[1].np.name,left[1].np.name)
elseif#left==0 then
local who=br()
if who~=nil and who.np~=nil then
OF.gamemodes.finish("@ won - turned everybody off the drum.",
who.np.name,who.np.name)
else
OF.gamemodes.finish("The drum took everybody.")
end
else
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#left==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#left))
end
end
local function bA()
if not ad()then return nil end
if aQ then return nil end
return{
{text=OF.lang.t("Stick up rolls the drum away from you, down rolls it back")},
{text=OF.lang.t("Left and right do nothing")},
}
end
function OF.gm_drumroll_teach()
return bA()
end
local function aj()
if ai()then
return{
OF.lang.t("Stick - walk against the roll"),
OF.lang.t("A - off: nobody jumps on the drum"),
OF.lang.t("Dive and crouch - off as well"),
OF.lang.t("Fall past the line under it and you are out"),
}
end
if ad()then
if not aQ then return{}end
return{
OF.lang.t("Stick up - the drum rolls away from you"),
OF.lang.t("Stick down - it rolls back"),
OF.lang.t("Left and right do nothing"),
}
end
if aR()then
return{
OF.lang.t("D-pad left - ride along with somebody"),
OF.lang.t("Hold L - look further"),
}
end
return{}
end
function OF.gm_drumroll_controls()
return aj()
end
local function aN()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
return(OF.util.legend(aj()))
end
function OF.gm_drumroll_draw_controls()
return aN()
end
function mode.hud()
aN()
local at=a6()
if aR()then
OF.gamemodes.out_banner()
return
end
if at==nil then
OF.gamemodes.away_banner("The drum is somewhere else")
return
end
if ad()and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("turning",OF.lang.t("Turning"),{prio=50,tone="warn"})
end
end
function mode.cleanup()
aS()
if OF.util.asks(OF.rules,"give_back")then
OF.rules.give_back("interactions",mode.key)
end
local m=gMarioStates[0]
if m~=nil and ag~=nil and m.action==ag then
OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL,0)
end
OF.util.publish_row(0,ba,0)
if aP and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
aP=false
if aR()and OF.gamemodes.state()~=OF.gamemodes.OFF then
OF.gamemodes.set_role(0,aq)
end
if OF.util.is_host()then
OF.util.publish(a2,nil)
OF.util.publish(aA,nil)
OF.util.publish(aH,nil)
end
if OF.util.owns(J)then
OF.util.optional("obj_mark_for_deletion",nil,J)
end
J=nil
G=nil
P=0
N=false
X=false
frame=0
aK=0
ax=nil
out=false
aF=false
aQ=false
end
function mode.controls_lines()
return aj()
end
mode.contract={
syncKeys={"ofM_RollArea","ofM_RollAt","ofM_RollLevel"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Riders: walk against the drum's roll and stay on - the last one up wins. The turner: push the stick up and down to roll everybody off.",
}
OF.gamemodes.register(mode)
