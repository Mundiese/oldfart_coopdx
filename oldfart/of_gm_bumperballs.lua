local bB=OF.bind("obj_scale")
OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local bG=400
local aB=1200
local a5=650
local ae=2800
local aR=false
local am=100
local X=2*am
local bC=160
local aS=1.6
local a2=0.975
local a6=44
local bD=0.33
local a7=0.995
local aT=2.5
local a0=0.9
local aO=16
local aP=0.5
local bN=4
local bH=75
local bE=1.4
local ab=3
local ay=80
local bF=20
local bq=8
local aC=30
local ag,bj="of_ball_geo",100
pcall(function()OF.ball.resolve_at_load({ag})end)
local aW,br=E_MODEL_HMC_ROLLING_ROCK,180
local T,aK=nil,nil
local function az()
if T~=nil then return T,aK end
T,aK=aW,br
if OF.util.optional("mod_file_exists",false,"actors/"..ag..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,ag)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then
T,aK=id,bj
end
end
return T,aK
end
function OF.gm_bumperballs_forget_model()T,aK=nil,nil end
local av=0x8000/(math.pi*am)
local aj=4
local G,J=0,0
local N=0
local bs,bk=200,60
local aw=false
local a4,bt={},{}
local aD,aE={},{}
local aa={}
local P=0
local ah=false
local ad={}
local function aq()
G,J=0,0
N=0
aw=false
a4,bt,aD,aE={},{},{},{}
ad={}
aa,P={},0
end
local function ax()
G,J=0,0
N=0
aw=false
aa,P={},0
end
local function heading(yaw)
local turn=(tonumber(yaw)or 0)*2*math.pi/0x10000
return math.sin(turn),math.cos(turn)
end
local function a8(x,z)
return math.floor(math.atan(x,z)*0x8000/math.pi)
end
local function bu(m)
local area=m.area
local b5=area~=nil and area.camera or nil
return b5~=nil and b5.yaw or 0
end
local b_={A_BUTTON,B_BUTTON,Z_TRIG}
local function without(a9,bP)
a9=a9 or 0
if OF.util.has_flag(a9,bP)then return a9-bP end
return a9
end
local function ba(m)
local c=m.controller
if c==nil then return 0,0,false end
local sx,sy=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
local bK=math.min(64,math.sqrt(sx*sx+sy*sy))/64
local bQ,bR=0,0
if bK>0.05 then
local yaw=math.floor(math.atan(sx,-sy)*0x8000/math.pi)
+bu(m)
bQ,bR=heading(yaw)
else
bK=0
end
local bI=OF.util.has_flag(c.buttonDown or 0,B_BUTTON)
c.stickX,c.stickY,c.stickMag=0,0,0
for _,b7 in ipairs(b_)do
OF.input.take(m,b7)
end
return bQ*bK,bR*bK,bI
end
local function aF()
for _,entry in ipairs(OF.ring.still_in())do
local index=entry.localIndex
local them=index~=0 and gMarioStates[index]or nil
if them~=nil and them.pos~=nil then
local x,z=them.pos.x,them.pos.z
if a4[index]~=nil then
local ce,cf=x-a4[index],z-bt[index]
aD[index]=(aD[index]or 0)*0.5+ce*0.5
aE[index]=(aE[index]or 0)*0.5+cf*0.5
end
a4[index],bt[index]=x,z
end
end
end
local function a1(bb,mine)
mine=mine or 0
if bb>ay then bb=ay end
local aX=bb-mine
local out=mine
if aX>0 then out=mine+bE*aX end
if out<ab then out=ab end
if out>ay then out=ay end
return out,aX
end
local function bS(m)
for _,entry in ipairs(OF.ring.still_in())do
local index=entry.localIndex
local them=index~=0 and gMarioStates[index]or nil
if them~=nil and them.pos~=nil and not OF.ring.outside(index)then
local dx,dz=m.pos.x-them.pos.x,m.pos.z-them.pos.z
local aU=math.sqrt(dx*dx+dz*dz)
if aU>0.01 and aU<X
and math.abs(m.pos.y-them.pos.y)<=bC then
local b0,b1=dx/aU,dz/aU
local mine=G*b0+J*b1
local bd=(aD[index]or 0)*b0+(aE[index]or 0)*b1
local bT=them.vel~=nil
and((them.vel.x or 0)*b0+(them.vel.z or 0)*b1)or 0
if bT>bd then bd=bT end
local aY,bo=a1(bd,mine)
if aa[index]then
aY=math.max(mine,ab)
elseif bo>0 then
aa[index]=true
end
if mine<aY then
G=G+b0*(aY-mine)
J=J+b1*(aY-mine)
if aY>P then P=aY end
if bo>ab then
OF.gamemodes.round_sound_throttled("bbbump",10,
SOUND_ACTION_BOUNCE_OFF_OBJECT,m.marioObj)
end
end
elseif aa[index]and aU>=X+bF then
aa[index]=nil
end
end
end
end
local function bf()
return OF.gamemodes.option_now("boost")=="on"
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local O=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
local R=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)
local function aZ(m)
return m~=nil and O~=nil
and(OF.act.of(m)==O or OF.act.of(m)==R)
end
local function bw(m)
if m==nil or m.pos==nil then return end
aF()
ah=true
local cc,cd,bg=ba(m)
local bU=R~=nil and OF.act.of(m)==R
local bL=bU and bD or 1
local keep=bU and a7 or a2
G=(G+cc*aS*bL)*keep
J=(J+cd*aS*bL)*keep
bS(m)
local speed=math.sqrt(G*G+J*J)
if bf()and not bU then
if bg and speed<bq then
N=math.min(aC,N+1)
elseif not bg and N>0 then
local dx,dz=cc,cd
if dx*dx+dz*dz<0.01 then dx,dz=heading(m.faceAngle.y)end
local b6=math.sqrt(dx*dx+dz*dz)
local bh=a6*N/aC
G,J=dx/b6*bh,dz/b6*bh
N=0
OF.gamemodes.round_sound_throttled("bbdash",10,SOUND_ACTION_SPIN,
m.marioObj)
speed=bh
end
else
N=0
end
speed=math.sqrt(G*G+J*J)
local top=a6
if P>top then
top=P
P=P*keep
else
P=0
end
if speed>top then
G,J=G*top/speed,J*top/speed
speed=top
end
if math.abs(G)<0.02 then G=0 end
if math.abs(J)<0.02 then J=0 end
if speed>2 and m.faceAngle~=nil then
m.faceAngle.y=a8(G,J)
end
if O~=nil and not aZ(m)then
local group=(OF.act.of(m)or 0)&(ACT_GROUP_MASK or 0x1C0)
local b8=OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)
or group==(ACT_GROUP_CUTSCENE or 0x1C0)
or group==(ACT_GROUP_SUBMERGED or 0x0C0)
or(m.health or 0x880)<0x100
if not b8 then
local up=m.pos.y>(m.floorHeight or m.pos.y)+10
set_mario_action(m,up and R or O,0)
end
end
end
local function ai(m)
if m.playerIndex==0 then return G,J end
local cg,ch=m.vel~=nil and m.vel.x or 0,m.vel~=nil and m.vel.z or 0
return cg,ch
end
local function ao(m,speed)
if speed<1 then
set_character_animation(m,CHAR_ANIM_IDLE_HEAD_CENTER)
return
end
local b2=math.floor(math.max(speed,aj)/aj*0x10000)
set_character_anim_with_accel(m,CHAR_ANIM_WALKING,b2)
end
local function aG(m)
local n=m.wallNormal
if n==nil or m.playerIndex~=0 then return end
local nx,nz=n.x or 0,n.z or 0
local bV=math.sqrt(nx*nx+nz*nz)
if bV<0.01 then return end
nx,nz=nx/bV,nz/bV
local into=G*nx+J*nz
if into>=0 then return end
G=(G-2*into*nx)*a0
J=(J-2*into*nz)*a0
end
local function ap(m)
if m==nil then return false end
local bW,bX=ai(m)
if m.playerIndex==0 and m.floor~=nil and m.floor.normal~=nil then
G=G+(m.floor.normal.x or 0)*aT
J=J+(m.floor.normal.z or 0)*aT
bW,bX=G,J
end
local speed=math.sqrt(bW*bW+bX*bX)
m.vel.x,m.vel.y,m.vel.z=bW,0,bX
m.forwardVel=speed
m.slideVelX,m.slideVelZ=bW,bX
ao(m,speed)
local result=perform_ground_step(m)
if result==GROUND_STEP_LEFT_GROUND then
m.vel.y=0
set_mario_action(m,R,0)
elseif result==GROUND_STEP_HIT_WALL then
aG(m)
end
return false
end
local function aH(m)
if m==nil then return false end
local b9,ca=ai(m)
local speed=math.sqrt(b9*b9+ca*ca)
m.vel.x,m.vel.z=b9,ca
m.vel.y=math.max((m.vel.y or 0)-bN,-bH)
m.forwardVel=speed
ao(m,speed)
local bp=m.vel.y
local result=perform_air_step(m,0)
if result==AIR_STEP_LANDED then
if bp<-aO then
m.vel.y=-bp*aP
else
m.vel.y=0
set_mario_action(m,O,0)
end
elseif result==AIR_STEP_HIT_WALL then
aG(m)
end
return false
end
if O~=nil and R~=nil then
at_load("hook_mario_action",O,{every_frame=ap})
at_load("hook_mario_action",R,{every_frame=aH})
end
local function aQ(m)
if not aZ(m)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)or OF.act.of(m)==R then
set_mario_action(m,ACT_FREEFALL,0)
else
set_mario_action(m,ACT_IDLE,0)
end
return true
end
local function a3()
return G,J
end
local ak={}
local aA=300
local al=MAX_PLAYERS or 16
local aL={}
for k=1,aA*al do aL[k]=0 end
local function aI(cb,index)
return cb*aA+(index%aA)+1
end
local function aM()
if not OF.util.asks(OF.replay,"recording")or not OF.replay.recording()then return end
local index=OF.replay.written()
for s=0,al-1 do aL[aI(s,index)]=0 end
for _,entry in ipairs(OF.ring.still_in())do
if entry.localIndex<al then aL[aI(entry.localIndex,index)]=1 end
end
end
local function aJ(live,model,b3)
if not OF.util.asks(OF.replay,"playing")or OF.replay.playing()~="end"then return false end
local at=OF.replay.shown()
if at==nil then return false end
for s=0,al-1 do
local x,y,z=OF.replay.at(s,at)
if x~=nil and aL[aI(s,math.floor(at))]==1 then
local name="bumperball"..tostring(s)
local token=OF.gamemodes.show_token(name,model,
{x=x,y=y-X+am,z=z})
if token~=nil then
local px,_,pz=OF.replay.at(s,math.max(0,at-1))
local moved=px~=nil and math.sqrt((x-px)^2+(z-pz)^2)or 0
ad[s]=((ad[s]or 0)+moved*av)%0x10000
token.oFaceAnglePitch=math.floor(ad[s])
if moved>0.5 then token.oFaceAngleYaw=a8(x-px,z-pz)end
OF.util.optional("obj_scale",nil,token,am/b3)
end
live[name]=token~=nil
end
end
return true
end
local function aN()
local bM=OF.gamemodes.state()
if bM~=OF.gamemodes.MOMENT and bM~=OF.gamemodes.RESULTS then return false end
return not(OF.util.asks(OF.replay,"playing")and OF.replay.playing()=="end")
end
local function bx()
local live={}
if not ah and OF.gamemodes.is_running()then aF()end
ah=false
aM()
if OF.gamemodes.is_running()or aN()then
local model,b4=az()
for _,entry in ipairs(OF.ring.still_in())do
local index=entry.localIndex
local m=gMarioStates[index]
if m~=nil and m.pos~=nil then
local name="bumperball"..tostring(index)
local token=OF.gamemodes.show_token(name,model,
{x=m.pos.x,y=m.pos.y+am,z=m.pos.z})
if token~=nil then
local vx,vz=ai(m)
if index~=0 and vx*vx+vz*vz<0.01 then
vx,vz=aD[index]or vx,aE[index]or vz
end
local speed=math.sqrt(vx*vx+vz*vz)
ad[index]=((ad[index]or 0)+speed*av)%0x10000
token.oFaceAnglePitch=math.floor(ad[index])
if speed>0.5 then token.oFaceAngleYaw=a8(vx,vz)end
bB(token,am/b4)
end
live[name]=token~=nil
end
end
else
aJ(live,az())
end
for name in pairs(ak)do
if not live[name]then OF.gamemodes.hide_token(name)end
end
ak=live
end
local function bl(m)
if m==nil or m.marioObj==nil then return end
local now=OF.gamemodes.current()
if now==nil or now.key~="bumperballs"then return end
if not OF.gamemodes.is_running()and not aN()then return end
if OF.gamemodes.role(m.playerIndex)~=OF.ring.ROLE_IN then return end
local bY=m.marioObj.header.gfx
if bY~=nil and bY.pos~=nil and m.pos~=nil then
bY.pos.y=m.pos.y+X
end
OF.gm_bumperballs_place(m)
end
function OF.gm_bumperballs_place(m)
local token=OF.gamemodes.tokens~=nil and OF.gamemodes.tokens["bumperball"..tostring(m.playerIndex)]or nil
if token==nil or token.activeFlags==0 or m.pos==nil then return false end
local x,y,z=m.pos.x,m.pos.y+am,m.pos.z
token.oPosX,token.oPosY,token.oPosZ=x,y,z
local bi=token.header~=nil and token.header.gfx or nil
if bi~=nil and bi.pos~=nil then
bi.pos.x,bi.pos.y,bi.pos.z=x,y,z
bi.angle.x,bi.angle.y=token.oFaceAnglePitch or 0,token.oFaceAngleYaw or 0
end
return true
end
local function bn()
return OF.gamemodes.option_now("tide")~="still"
end
local function bO(m)
local at=OF.ring.at()
if at==nil then return false end
if m==nil or m.pos==nil then return false end
return m.pos.y<at.y-bG
end
local bJ="out"
local mode={
key="bumperballs",
bonking=true,
resultsBy="survival",
name="Ram Ring",
blurb="ride a ball and bump everybody else's into the sea",
how="Everybody rides a ball on an island in the sea.\n"
.."The stick rolls it; there is no jumping and no punching.\n"
.."Balls that meet bounce apart - the faster one hits harder.\n"
.."Cross the shore and you are in - there is no way back.\n"
.."A drop below the island counts the same.\n"
.."Whether the tide comes in is set below.\n"
.."Last one left on the island wins.\n"
.."On the clock, anybody still up shares the draw.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=120,
saysOut=true,
lensRole=bJ,
music=SEQ_LEVEL_WATER,
target={name="island width",
asks="Island width",
shownIf=function()return false end,
default=aB,
min=700,max=ae,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
ringFloor=a5,
options={
{key="size",name="Island size",
help="how big the island starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual island, grown for a big lobby"},
{key="snug",name="snug",help="a smaller island - less room to dodge"},
{key="roomy",name="roomy",help="a bigger island - more room to run"},
}},
{key="tide",name="Tide",
help="stops two players stalling a round between them",
choices={
{key="rising",name="rises",
help="the island narrows all round, faster with each "
.."fall"},
{key="still",name="still",
help="stays its opening size; fair footing for a small "
.."lobby"},
}},
{key="boost",name="B-charge boost",
help="hold B while nearly still, let go to launch",
choices={
{key="off",name="off",
help="the stick is the only way to speed up"},
{key="on",name="on",
help="a longer hold launches harder, up to top speed"},
}},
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
function mode.setup(players,a_)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
local named=a_~=nil and(a_.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(OF.ring.opening_for(a_.target,#players,ae))
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(aB*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,ae)
end
function mode.pin()
OF.ring.pin()
end
function mode.on_start()
OF.ring.on_start()
aR=false
aq()
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
if OF.ring.at()==nil then return end
local over=OF.ring.margin(0)
if over~=nil and over<bs and over>=0 then
if not aw then
aw=true
OF.gamemodes.cue("hazard",nil,"bbshore")
end
elseif over==nil or over>bs+bk then
aw=false
end
if not OF.ring.outside(0)then
aR=true
if not bO(gMarioStates[0])then return end
elseif not aR then
return
end
OF.ring.go_out("In the sea")
end
function mode.before_mario_update(m)
if OF.ring.am_out()then
ax()
aQ(m)
OF.ring.watch_frame(m)
return
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
bw(m)
end
function mode.scenery()
bx()
end
function mode.host_update()
if bn()then OF.ring.close_frame()end
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the island to push.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("Everybody went in the sea.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(20)
end
function mode.on_timeout()
local U=OF.ring.pushable()
if#U==1 then
OF.gamemodes.finish("@ won.",U[1].np.name,
U[1].np.name)
return
end
if#U==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(U)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#U==1 and"Time - a draw, 1 player won."or"Time - a draw, @ players won.",
{names=names},tostring(#U))
end
function mode.cleanup()
T,aK=nil,nil
OF.ring.let_go()
aR=false
aq()
aQ(gMarioStates[0])
for name in pairs(ak)do OF.gamemodes.hide_token(name)end
ak={}
end
function mode.terms()
return OF.lang.fill("the last one left on a @ island",
OF.lang.t(OF.gamemodes.option_showing("bumperballs","size")or"normal"))
end
function mode.ball_velocity()
return a3()
end
mode.BALL_GROUND=O
mode.BALL_AIR=R
mode.act_ball_ground=ap
mode.act_ball_air=aH
function mode.knock_for(bZ,mine)return a1(bZ,mine)end
function mode.boost_charge()return N end
function mode.rolled(index)return ad[index]end
function mode.set_ball(x,z)G,J=x,z end
function mode.note_riders()return aM()end
mode.RIDE_CAP=aA
function mode.replay_balls(live)return aJ(live,az())end
function mode.standing(aV)
if OF.gamemodes.role(aV)==OF.ring.ROLE_OUT then return"SEA"end
if not OF.util.can_play(aV)then return"AWAY"end
return nil
end
function mode.controls_lines()
local lines={OF.lang.t("Stick - roll the ball")}
if bf()then
lines[#lines+1]=OF.lang.t("Hold B nearly still - let go to dash")
end
lines[#lines+1]=OF.lang.t("No jumping off: the ball is yours")
return lines
end
function mode.hud()
local at=OF.ring.at()
if OF.ring.am_out()then
OF.gamemodes.out_banner("In the sea")
return
end
local over=OF.ring.margin(0)
if over==nil then
OF.gamemodes.away_banner("You are not in the island's area")
return
end
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
OF.util.legend(mode.controls_lines())
end
if over<bs and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("shore",OF.lang.t("On the shore"),{prio=60,tone="mute"})
end
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={},
rules="Roll your ball and bump the others off the island - past the shore and you are out. The last one rolling wins.",
}
OF.gamemodes.register(mode)
local function bz(m)
if m==nil or m.playerIndex~=0 or not aZ(m)then return end
local bA=OF.gamemodes.state()
local over=bA==OF.gamemodes.MOMENT or bA==OF.gamemodes.RESULTS
local away=bA==OF.gamemodes.ACTIVE and not OF.util.can_play(0)
if not(over or away)then return end
local now=OF.gamemodes.current()
if now~=nil and now.key~="bumperballs"then return end
if away and not over then ax()else aq()end
aQ(m)
end
OF.gamemodes.hook("bumperballs",HOOK_MARIO_UPDATE,function(m)
bz(m)
bl(m)
end)
