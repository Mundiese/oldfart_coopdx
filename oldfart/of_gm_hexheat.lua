OF=OF or{}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_LLL_MOVING_OCTAGONAL_MESH_PLATFORM}end)
local aC="up"
local ak="out"
local bg="ofM_HeatAt"
local aF="ofM_HeatLevel"
local aQ="ofM_HeatArea"
local a9="ofM_HeatCall"
local bo={
{key="white",name="WHITE",r=240,g=240,b=240},
{key="red",name="RED",r=235,g=70,b=60},
{key="yellow",name="YELLOW",r=250,g=225,b=70},
{key="blue",name="BLUE",r=70,g=130,b=245},
{key="green",name="GREEN",r=70,g=195,b=95},
{key="purple",name="PURPLE",r=185,g=95,b=235},
{key="orange",name="ORANGE",r=255,g=150,b=45},
}
local P=#bo
local bT={{dx=0,dz=0}}
for step=0,P-2 do
local ch=(step/(P-1))*2*math.pi
table.insert(bT,{dx=math.cos(ch),dz=math.sin(ch)})
end
local cv=240
local al=1.25
local bC=20000
local av=900
local cb=400
local cc=400
local bV=600
local aq=18
local aK=18
local aL=22
local aT=15
local ag=nil
local am=nil
local bz=4.0
local bE=0.25
local aU=1/30
local ax={
steady={start=bz,step=bE},
gentle={start=5.0,step=0.2},
brisk={start=3.0,step=0.3},
}
local a7=math.ceil(600*al)
local ay=16
local bN=8
local a8=1/math.cos(math.pi/8)
local bp=65536/(2*math.pi)
local bu=8.0
local bw=6.0
local function cs()
return OF.gamemodes.option_is("ring","turning")
end
local function bq()
return OF.gamemodes.option_is("spin","turning")
end
local function bh()
return OF.gamemodes.option_is("private","on")
end
local function b3(cd,bF)
if bF==nil or bF<=0 then return 0 end
return(OF.gamemodes.since_start()/aU)*(cd/bF)
end
local br=30
local b4=3*a7+cv
local aG=3
local aM=8
local bG=1.35
local aH=nil
local aY=nil
local ba=nil
local aZ=nil
local T=nil
local aD=nil
local a_=false
local ao=nil
local frame=0
local ad=nil
local az=nil
local out=false
local bH=nil
local bD=0
local a4=nil
local X=false
local O=false
local J=nil
local G=nil
local U=0
OF.gamemodes.hook("hexheat",HOOK_ON_LEVEL_INIT,function()
T=nil
aD=nil
J=nil
end)
local ah=0
local aE=0
local R=nil
local ap=0
local function a5()
local shelf=gGlobalObjectCollisionData
if shelf==nil then return nil end
return shelf.lll_seg7_collision_octagonal_moving_platform
end
function OF.gm_hexheat_forget()
aH,aY,ba,aZ=nil,nil,nil,nil
end
local mode={
key="hexheat",
caps={tiebreak=false},
hearsAll=function()return OF.gamemodes.option_is("view","above")end,
resultsBy="survival",
name="Octagon Heat",
blurb="a colour is called and the rest of the board drops - be on it",
how="Seven coloured platforms hang in the air over the place.\n"
.."A colour is called and a short clock runs down.\n"
.."When it stops, every other platform sinks away.\n"
.."Fall below the board and you are out.\n"
.."The clock shortens every call. Last player up wins.",
minPlayers=2,
pinsOnPlayers=false,
maps=OF.gamemodes.TILE_ARENAS,
saysOut=true,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=150,
teams=false,
music=SEQ_EVENT_POWERUP,
lensRole=ak,
aims={
[aC]="Get onto the colour that was called before the clock stops.",
[ak]="You are out - watch the rest.",
},
options={
{key="pace",name="Call pace",
help="where the clock starts, and what each call takes off",
choices={
{key="steady",name="normal",
help="four seconds, a quarter off each call"},
{key="gentle",name="gentle",
help="five seconds, a fifth off - for a first meeting"},
{key="brisk",name="brisk",
help="three seconds, three tenths off - for old hands"},
}},
{key="view",name="Camera",
help="how much of the ring you can see at once",
choices={
{key="lobby",name="your own",
help="whatever camera you already play on, left as it is"},
{key="above",name="from above",
help="the camera at its steepest, and handed back after"},
}},
{key="ring",name="Outer ring",
help="the six outer platforms orbiting the middle one",
choices={
{key="still",name="still",
help="seven plates that only ever move up and down"},
{key="turning",name="orbits",
help="a slow orbit - lead your crossing"},
}},
{key="spin",name="Plates",
help="each plate turning about its own middle, and you with it",
choices={
{key="still",name="still",
help="the plates face the way they were built"},
{key="turning",name="spinning",
help="each plate turns and carries you"},
}},
{key="private",name="Call",
help="everybody told the same colour, or each their own",
choices={
{key="off",name="shared",
help="one colour for the whole lobby"},
{key="on",name="private",
help="your own colour - the crowd is no shortcut"},
}},
},
presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="top",name="Top",help="the outer ring orbits and every plate spins",
sets={ring="turning",spin="turning"}},
{key="mind",name="Mind Game",help="private calls at a brisk pace",
sets={private="on",pace="brisk"}},
},
out_cause=function()return bH end,
}
local function cO()
local cw=ax[OF.gamemodes.option_now("pace")or"steady"]
if cw==nil then return ax.steady end
return cw
end
local function aw(bW)
local np=gNetworkPlayers[bW or 0]
if np==nil then return false end
if gGlobalSyncTable[aF]~=np.currLevelNum then return false end
if gGlobalSyncTable[aQ]~=np.currAreaIndex then return false end
return true
end
local function aA()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(aC))do
if OF.util.can_play(entry.localIndex)
and aw(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
OF.gm_hexheat_up_count=function()return#aA()end
local function ci()
return OF.gamemodes.role(0)==aC
end
local function bi()
return OF.gamemodes.role(0)==ak
end
local function aI()
local bI=gGlobalSyncTable[bg]
if type(bI)~="string"then return nil end
local x,y,z,a0,edge,top,bX=string.match(bI,
"^(%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%-?%d+) (%d+)$")
if x==nil then return nil end
a0,edge,bX=tonumber(a0),tonumber(edge),tonumber(bX)
if a0<40 or edge<a0 then return nil end
if bX>=ay then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),
span=a0,edge=edge,top=tonumber(top),
flat=bX*2*math.pi/ay,
radius=2*a0+cv,
ring=cs()and b3(bu,2*a0+cv)or 0,
spin=bq()and b3(bw,a0*a8)or 0,
packed=bI}
end
local function bY()
if not aw(0)then return nil end
return aI()
end
local function aJ(at)
return at.y+av
end
local function ai(at,index)
local bb=bT[index]
if bb==nil then return nil end
local turn=at.ring or 0
if turn==0 or index==1 then
return at.x+bb.dx*at.radius,at.z+bb.dz*at.radius
end
local cK,cL=math.cos(turn),math.sin(turn)
return at.x+(bb.dx*cK-bb.dz*cL)*at.radius,
at.z+(bb.dx*cL+bb.dz*cK)*at.radius
end
local function bd()
local b5=gGlobalSyncTable[a9]
if type(b5)~="string"then return nil end
local serial,a1,frames=string.match(b5,"^(%d+) (%d+) (%d+)$")
if serial==nil then return nil end
a1=tonumber(a1)
if a1<1 or a1>P then return nil end
return{serial=tonumber(serial),colour=a1,
frames=tonumber(frames)}
end
local function beat(call)
if call==nil or ad==nil then return"waiting",0 end
local ae=frame-ad
if ae<call.frames then return"call",0 end
ae=ae-call.frames
if ae<aq then return"sink",ae/aq end
ae=ae-aq
if ae<aK then return"down",1 end
ae=ae-aK
if ae<aL then return"rise",1-ae/aL end
return"waiting",0
end
local function bj(at,index,call,phase,cx)
local top=aJ(at)
if call==nil or index==call.colour then return top end
if phase=="call"or phase=="waiting"then return top end
return top-bV*cx
end
local function aa(at,index,x,z)
local px,pz=ai(at,index)
if px==nil then return false end
local dx,dz=x-px,z-pz
local out=at.span*a8
if dx*dx+dz*dz>out*out then return false end
for ct=0,3 do
local cj=at.flat+(at.spin or 0)+ct*(math.pi/4)
local ck=dx*math.cos(cj)+dz*math.sin(cj)
if ck>at.span or ck<-at.span then return false end
end
return true
end
OF.gm_hexheat_over_platform=aa
local function cP(seed)
return(seed*1103515245+12345)%2147483648
end
local function aN(at,bO,serial)
local seed=(bO*104729+serial*40503
+math.floor(at.x)+math.floor(at.z)*7919)%2147483648
seed=cP(seed)
return(seed%P)+1
end
local function aj(at,call)
if call==nil then return nil end
if not bh()then return call.colour end
local cU=gNetworkPlayers[0]
if cU==nil then return nil end
return aN(at,cU.globalIndex,call.serial)
end
OF.gm_hexheat_private_colour=aN
function OF.gm_hexheat_turns()
return{ring=bu,plate=bw,walk=32.0}
end
local function bA()
return av+cb
end
local function bk()
local entry=OF.util.asks(OF.modifiers,"BY_KEY")
and OF.modifiers.BY_KEY["view"]or nil
if entry==nil or entry.levels==nil then return nil end
local best,bf=nil,nil
for index,step in ipairs(entry.levels)do
local stand=step.view
if type(stand)=="table"and#stand>=4 then
local away=(stand[1]or 0)+(stand[2]or 0)
local up=(stand[3]or 0)+(stand[4]or 0)
if away>0 and(bf==nil or up/away>bf)then
best,bf=index,up/away
end
end
end
return best
end
OF.gm_hexheat_view_step=bk
local function bx(step)
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"set_round_level")then return false end
return OF.modifiers.set_round_level("view",step)==true
end
local function bB()
if not OF.gamemodes.option_is("view","above")then return end
local step=bk()
if step==nil then return end
local was=OF.util.asks(OF.modifiers,"level")
and OF.modifiers.level("view")or 0
if not bx(step)then return end
a4=was
end
local function a2()
if a4==nil then return end
local was=a4
a4=nil
bx(was)
end
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,aC)
end
if OF.util.asks(OF.util,"seed_random")then OF.util.seed_random()end
bB()
end
local function aX(x,z,cl)
local from=cl+av
local aO=cl
local found=OF.util.optional("find_floor_height",nil,x,from,z)
if type(found)=="number"and found>gLevelValues.floorLowerLimit
and found>aO then
aO=found
end
for cQ=1,aG do
local away=b4*cQ/aG
for cV=0,aM-1 do
local cm=(cV/aM)*2*math.pi
local c_=x+math.cos(cm)*away
local c0=z+math.sin(cm)*away
local here=OF.util.optional("find_floor_height",nil,c_,from,c0)
if type(here)=="number"and here>gLevelValues.floorLowerLimit
and here>aO then
aO=here
end
end
end
return aO
end
local function aV(x,cG,z)
OF.util.publish(bg,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f",
x,cG,z,aH,aY,ba,aZ))
end
function mode.pin()
local cR=gNetworkPlayers[0]
local m=gMarioStates[0]
if cR==nil or m==nil or m.pos==nil then return end
if a5()==nil then
O=true
return
end
local bZ,b_,count,aP=0,0,0,nil
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.participants()))do
local other=gMarioStates[entry.localIndex]
if other~=nil and other.pos~=nil then
bZ=bZ+other.pos.x
b_=b_+other.pos.z
count=count+1
if aP==nil or other.pos.y<aP then aP=other.pos.y end
end
end
if count==0 then
bZ,b_,count,aP=m.pos.x,m.pos.z,1,m.pos.y
end
local x=math.floor(bZ/count+0.5)
local z=math.floor(b_/count+0.5)
local aB=OF.util.optional("find_floor_height",nil,x,aP or m.pos.y,z)
if type(aB)~="number"or aB<=gLevelValues.floorLowerLimit then
aB=aP or m.pos.y
end
aB=math.floor(aX(x,z,math.floor(aB+0.5))+0.5)
local cn=OF.util.optional("find_ceil_height",nil,x,aB+100,z)
if type(cn)=="number"and cn-aB<bA()then
X=true
return
end
OF.util.publish(aF,cR.currLevelNum)
OF.util.publish(aQ,cR.currAreaIndex)
if aH~=nil then
aV(x,aB,z)
return
end
G={x=x,y=aB+av,z=z}
U=0
J=OF.slots.spawn_non_sync(
id_bhvStaticCheckeredPlatform,
E_MODEL_LLL_MOVING_OCTAGONAL_MESH_PLATFORM,
G.x,G.y,G.z,function(o)
o.oCollisionDistance=bC
OF.util.optional("obj_scale",nil,o,al)
end,true)
if J==nil then O=true end
end
local function measure()
if J==nil or G==nil then return true end
U=U+1
local mesh=a5()
if mesh~=nil and OF.util.owns(J)then
J.collisionData=mesh
J.oCollisionDistance=bC
end
if U<3 then return false end
local from=G.y+400
local top=OF.util.optional("find_floor_height",nil,
G.x,from,G.z)
if type(top)~="number"or top<G.y-200 then
if U<br then return false end
O=true
return true
end
local cH=40
local ab,a6,bU=nil,nil,0
for cM=0,ay-1 do
local co=(cM/ay)*2*math.pi
local cW,cX=math.cos(co),math.sin(co)
local near,cN=0,a7
for _=1,bN do
local cp=(near+cN)*0.5
local here=OF.util.optional("find_floor_height",nil,
G.x+cW*cp,from,G.z+cX*cp)
if type(here)=="number"and math.abs(here-top)<=cH then
near=cp
else
cN=cp
end
end
if ab==nil or near<ab then
ab,bU=near,cM
end
if a6==nil or near>a6 then a6=near end
end
if OF.util.owns(J)then OF.util.optional("obj_mark_for_deletion",nil,J)end
J=nil
if ab==nil or ab<40 then
O=true
return true
end
aH=math.floor(ab)
aY=math.floor(math.max(a6 or ab,ab))
ba=math.floor(top-G.y+0.5)
aZ=bU
aV(G.x,G.y-av,G.z)
return true
end
mode.leadPin={
keys={bg,aF,aQ},
step=function()return measure()end,
facts=function()
local cS={noroom=X and 1 or nil,nomesh=O and 1 or nil}
X,O=false,false
return cS
end,
take=function(cq)
X=cq.noroom~=nil
O=cq.nomesh~=nil
end,
}
function mode.on_start()
frame=0
ad=nil
az=nil
out=false
a_=false
ao=nil
ag=nil
am=nil
bD=0
ah=0
aE=0
R=nil
ap=aT
end
function mode.late_join(cI)
return ak
end
function mode.terms()
local cy=ax[OF.gamemodes.option_showing(mode.key,"pace")
or"steady"]or ax.steady
return OF.lang.fill("the last one still up - @s a call, then @s less",
string.format("%.0f",cy.start),string.format("%g",cy.step))
end
function mode.standing(bl)
if OF.gamemodes.role(bl)==ak then return"OUT"end
if not OF.util.can_play(bl)then return"AWAY"end
return"UP"
end
local function build(at)
T={}
aD=at.packed
local mesh=a5()
local function cJ(o)
o.oCollisionDistance=bC
if mesh~=nil then o.collisionData=mesh end
OF.util.optional("obj_scale",nil,o,al)
end
local cu=bq()and id_bhvLllHexagonalMesh
or id_bhvStaticCheckeredPlatform
for index=1,P do
local x,z=ai(at,index)
T[index]=OF.slots.spawn_non_sync(
cu,
E_MODEL_LLL_MOVING_OCTAGONAL_MESH_PLATFORM,
x,aJ(at)-at.top,z,cJ,true)
end
end
local function a3()
if T~=nil then
for index,bJ in pairs(T)do
if OF.util.owns(bJ)then
OF.util.optional("obj_mark_for_deletion",nil,bJ)
end
T[index]=nil
end
end
T=nil
aD=nil
end
local function bP(at,call,phase,cz)
if T==nil then return end
local mesh=a5()
local ce=bq()
local yaw=math.floor((at.spin or 0)*bp+0.5)%0x10000
for index=1,P do
local N=T[index]
if OF.util.owns(N)then
if mesh~=nil then N.collisionData=mesh end
N.oCollisionDistance=bC
N.oPosY=bj(at,index,call,phase,cz)-at.top
local x,z=ai(at,index)
N.oVelX=x-N.oPosX
N.oVelZ=z-N.oPosZ
N.oPosX=x
N.oPosZ=z
if ce then
local was=N.oFaceAngleYaw or 0
local delta=yaw-was
if delta>0x8000 then delta=delta-0x10000 end
if delta<-0x8000 then delta=delta+0x10000 end
N.oAngleVelYaw=delta
N.oFaceAngleYaw=yaw
end
end
end
end
local function aW(at,x,z)
return math.floor(math.atan(at.x-x,at.z-z)*32768/math.pi)%65536
end
local function bQ(at)
if ao==at.packed then return end
if not ci()then
ao=at.packed
return
end
if not OF.util.asks(OF.net,"snap_to")then
ao=at.packed
return
end
local cY=gNetworkPlayers[0]
if cY==nil then return end
local cr=(cY.globalIndex%MAX_PLAYERS)/MAX_PLAYERS*2*math.pi
local away=at.span*0.6
local x,z=at.x+math.cos(cr)*away,at.z+math.sin(cr)*away
OF.net.snap_to(x,aJ(at)+80,z,aW(at,x,z))
OF.util.camera_behind_soon()
ao=at.packed
end
local function bR(at)
if not OF.util.asks(OF.net,"snap_to")then return end
local cZ=gNetworkPlayers[0]
local b0=0
if cZ~=nil then
b0=(cZ.globalIndex%MAX_PLAYERS)/MAX_PLAYERS*2*math.pi
end
local away=(at.radius+at.edge)*bG
local x,z=at.x+math.cos(b0)*away,at.z+math.sin(b0)*away
OF.net.snap_to(x,at.y+60,z,aW(at,x,z))
OF.util.camera_behind_soon()
end
local function b6(at,cf)
if out or not ci()then return end
out=true
OF.gamemodes.set_role(0,ak)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
bR(at)
bH=cf and OF.lang.t("The platform sank")or OF.lang.t("Off the board")
end
local function b7()
local best,bK=nil,nil
for _,entry in ipairs(aA())do
if entry.localIndex~=0 then
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or near<bK then best,bK=entry,near end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function bL(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
a_=false
return
end
local cA=b7()
if cA==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
a_=OF.spectate.start(cA)==true
end
local aR=nil
local function bs(call)
if T==nil or call==nil then return nil end
local m=gMarioStates[0]
local best,b1=nil,nil
for index=1,P do
local aS=T[index]
if index~=call.colour and OF.util.owns(aS)then
local d=0
if m~=nil and m.pos~=nil then
local dx=aS.oPosX-m.pos.x
local dz=aS.oPosZ-m.pos.z
d=dx*dx+dz*dz
end
if b1==nil or d<b1 then best,b1=aS,d end
end
end
return best
end
local function bt(call,phase)
local was=aR
aR=phase
if was==nil or call==nil then return end
local modes=OF.gamemodes
local plate=bs(call)
if phase~=was then
if phase=="call"then
modes.round_sound(SOUND_GENERAL2_ROTATING_BLOCK_ALERT)
elseif phase=="sink"then
modes.round_sound_from(plate,SOUND_GENERAL_PLATFORM)
elseif phase=="waiting"and was=="rise"then
modes.round_sound_from(plate,SOUND_GENERAL2_ROTATING_BLOCK_CLICK)
end
end
if phase=="sink"or phase=="rise"then
modes.round_sound_from(plate,SOUND_ENV_ELEVATOR1)
end
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
aR=nil
return
end
frame=frame+1
bD=bD+1
local at=bY()
if at==nil or not OF.util.round_screen()then
if aD~=nil then a3()end
return
end
if aD~=at.packed then
a3()
build(at)
end
local call=bd()
if call~=nil and call.serial~=az then
az=call.serial
ad=frame
end
local phase,cB=beat(call)
bP(at,call,phase,cB)
bt(call,phase)
end
function mode.update()
local at=bY()
if at==nil then
ao=nil
return
end
bQ(at)
if bi()then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local call=bd()
if m.pos.y<aJ(at)-cc then
local mine=nil
if bh()then mine=aj(at,call)end
if mine==nil or not aa(at,mine,m.pos.x,m.pos.z)then
b6(at)
return
end
end
local phase=beat(call)
if phase=="call"and ad~=nil and call~=nil then
OF.gamemodes.tick_down(math.max(0,math.ceil((call.frames-(frame-ad))/30)))
end
if phase=="sink"and ag~="sink"then am=call end
if phase=="sink"and ag~="sink"and call~=nil then
local mine=aj(at,call)
if mine~=nil and aa(at,mine,m.pos.x,m.pos.z)then
OF.gamemodes.cue("good",nil,"hhsafe")
end
end
local b8=ag=="rise"
ag=phase
if not(b8 and phase~="rise")then return end
if am~=nil then call=am end
am=nil
if call==nil then return end
local judge=aj(at,call)
if judge==nil then return end
if not aa(at,judge,m.pos.x,m.pos.z)then
b6(at,true)
end
end
function mode.before_mario_update(m)
if not bi()then return end
bL(m)
end
local function bS()
local cC=cO()
if R==nil then
R=cC.start
else
R=math.max(aU,R-cC.step)
end
return math.max(1,math.floor(R*30))
end
local function cT()
local cg={}
for index=1,P do
if index~=aE then table.insert(cg,index)end
end
aE=cg[math.random(#cg)]
ah=ah+1
local b9=bS()
OF.util.publish(a9,string.format("%.0f %.0f %.0f",
ah,aE,b9))
ap=b9+aq+aK+aL+aT
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if O then
O=false
OF.gamemodes.abandon("This build has no octagon and cannot make a board.")
return
end
if X then
X=false
OF.gamemodes.abandon("There is not enough air over this floor.")
return
end
if J~=nil then
measure()
return
end
local left=aA()
if#left<=1 and#OF.gamemodes.still_here()>1 then
if#left==1 then
OF.gamemodes.finish("@ won.",
left[1].np.name,left[1].np.name)
elseif#OF.gamemodes.with_role(aC)>0 then
OF.gamemodes.abandon(OF.gamemodes.NO_CONTEST)
else
OF.gamemodes.finish("The board took everybody.")
end
return
end
if aI()==nil then return end
ap=ap-1
if ap>0 then return end
cT()
end
function mode.on_timeout()
local left=aA()
if#left==1 then
OF.gamemodes.finish("@ won.",
left[1].np.name,left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("The board took everybody.")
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
function mode.cleanup()
a3()
a2()
if a_ and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
a_=false
if bi()and OF.gamemodes.state()~=OF.gamemodes.OFF then
OF.gamemodes.set_role(0,aC)
end
if OF.util.is_host()then
OF.util.publish(bg,nil)
OF.util.publish(aF,nil)
OF.util.publish(aQ,nil)
OF.util.publish(a9,nil)
end
if J~=nil then
OF.util.optional("obj_mark_for_deletion",nil,J)
J=nil
end
G=nil
U=0
R=nil
aE=0
ah=0
ap=0
X=false
O=false
ad=nil
az=nil
out=false
ao=nil
ag=nil
am=nil
end
mode.RING={HALF_BAND=24,MARGIN=20,INSET=0.85}
function mode.ring_radius(at)
local cD=at~=nil and tonumber(at.span)or 0
return math.max(40,math.min(cD*mode.RING.INSET,cD-mode.RING.HALF_BAND-mode.RING.MARGIN))
end
OF.gm_hexheat_ring_radius=mode.ring_radius
function mode.hud()
local at=bY()
if at==nil then
OF.gamemodes.away_banner("The board is somewhere else")
return
end
local call=bd()
local phase,ca=beat(call)
local judge=aj(at,call)
for index=1,P do
local bM=bo[index]
local x,z=ai(at,index)
local y=bj(at,index,call,phase,ca)
local named=judge~=nil and index==judge
local b2,size=235,3
if named then
size=6
b2=190+math.floor(65*(0.5+0.5*math.sin(bD*0.14)))
elseif phase~="call"and phase~="waiting"then
b2=math.floor(90+145*(1-ca))
end
OF.util.world_ring({x=x,y=y,z=z},mode.ring_radius(at),
named and 32 or 16,size,bM.r,bM.g,bM.b,b2,"edge")
end
if bi()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
if call==nil or judge==nil then
OF.hud.state_line("wait",OF.lang.t("Wait"),{prio=20,tone="mute"})
return
end
local bn=bo[judge]
local m=gMarioStates[0]
local cE=false
if m~=nil and m.pos~=nil then
cE=aa(at,judge,m.pos.x,m.pos.z)and true or false
end
local left=0
if ad~=nil and phase=="call"then
left=math.max(0,math.ceil((call.frames-(frame-ad))/30))
end
OF.hud.state_line("colour",mode.colour_word(bn),
{prio=70,tone={bn.r,bn.g,bn.b},colour=true,
figure=left,urgent=not cE})
end
function mode.colour_word(cF)
local word=OF.lang.t(cF.name)
return string.upper(string.sub(word,1,1))..string.lower(string.sub(word,2))
end
mode.contract={
syncKeys={"ofM_HeatArea","ofM_HeatAt","ofM_HeatCall","ofM_HeatLevel"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Get onto the called colour before the clock stops - the others sink. The last player up wins.",
}
OF.gamemodes.register(mode)
