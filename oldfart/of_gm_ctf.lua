OF=OF or{}
local al="in the fight"
local a0=3
local az=160
local aq=160
local cu=250
local cr=30
local cv=2
local bd=10*30
local cw=15
local bE={double=2,even=1,triple=3}
local bf="double"
local bj=nil
local function bk()
if bj~=nil and bj.here()then return 1 end
local d3=bE[OF.gamemodes.option_now("carry")or bf]
if d3==nil then return bE[bf]end
return d3
end
OF.gm_ctf_carry_damage=bk
local cs=0.4
local J=-1
local P=-2
local bw="ofM_CtfRed"
local a6="ofM_CtfBlue"
local a1="ofM_CtfRedS"
local aS="ofM_CtfBlueS"
local a7="ofM_CtfTarget"
local aw="ofM_CtfLevel"
local aC="ofM_CtfArea"
local bL={red="ofM_CtfRedBase",blue="ofM_CtfBlueBase"}
local bM={red="ofM_CtfRedDrop",blue="ofM_CtfBlueDrop"}
local function aT(dP)
if dP==nil then return nil end
return string.format("%.1f %.1f %.1f",dP.x,dP.y,dP.z)
end
local function bl(text)
if type(text)~="string"then return nil end
local x,y,z=string.match(text,"^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
x,y,z=tonumber(x),tonumber(y),tonumber(z)
if x==nil or y==nil or z==nil then return nil end
return{x=x,y=y,z=z}
end
local X={"red","blue"}
local bx={red="blue",blue="red"}
local T={red=0,blue=0}
local aG={red=0,blue=0}
local aD={red=0,blue=0}
local a8={red=nil,blue=nil}
local av=0
local ad={}
local aU=false
local a2=nil
local function bF(step)
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"set_round_level")then return false end
return OF.modifiers.set_round_level("floor",step)==true
end
local function b8()
if not OF.util.is_host()then return end
if not OF.util.asks(OF,"gm_line_grip_step")then return end
local step=OF.gm_line_grip_step()
if step==nil then return end
local was=OF.util.asks(OF.modifiers,"level")
and OF.modifiers.level("floor")or 0
if not bF(step)then return end
a2=was
end
local function bi()
if not OF.util.is_host()then return end
if a2==nil then return end
local was=a2
a2=nil
bF(was)
end
local ae=nil
local aA,aH=nil,nil
local function b9()
if ae~=nil then return end
if not OF.util.asks(OF,"gm_line_walkable_terrain")then return end
local m=gMarioStates[0]
local d4=gNetworkPlayers[0]
if m==nil or m.area==nil or d4==nil then return end
if type(m.area.terrainType)~="number"then return end
local level=gGlobalSyncTable[aw]
local area=gGlobalSyncTable[aC]
if level==nil then return end
if d4.currLevelNum~=level or d4.currAreaIndex~=area then return end
local cx=OF.gm_line_walkable_terrain(m.area.terrainType)
if cx==nil then return end
ae=m.area.terrainType
aA,aH=d4.currLevelNum,d4.currAreaIndex
m.area.terrainType=cx
end
function OF.gm_ctf_slide_held()return ae~=nil end
local function aR()
if ae==nil then return end
local was=ae
local level,area=aA,aH
ae,aA,aH=nil,nil,nil
local m=gMarioStates[0]
local eD=gNetworkPlayers[0]
if m==nil or m.area==nil or eD==nil then return end
if eD.currLevelNum~=level or eD.currAreaIndex~=area then return end
m.area.terrainType=was
end
OF.gamemodes.hook("ctf",HOOK_ON_LEVEL_INIT,function()
ae,aA,aH=nil,nil,nil
end)
local function c2()
for _,ca in ipairs(X)do
local dQ=gGlobalSyncTable[ca=="red"and bw or a6]
if dQ~=P or a8[ca]~=P then
aD[ca]=0
else
aD[ca]=aD[ca]+1
end
a8[ca]=dQ
end
end
local function bV()
return not OF.gamemodes.option_is("return","timer")
end
local function a3()
return not OF.gamemodes.option_is("return","touch")
end
local function cy(eE)
local left=bd-aD[eE]
if left<0 then left=0 end
return math.ceil(left/30)
end
local ai={red=nil,blue=nil}
local function O(eF)return eF=="red"and bw or a6 end
local function bn(eG)return eG=="red"and a1 or aS end
local function G(eH)
local value=gGlobalSyncTable[O(eH)]
if type(value)~="number"then return J end
return value
end
local function U(eI)
local value=gGlobalSyncTable[bn(eI)]
if type(value)~="number"then return 0 end
return value
end
local function bg(d5)
local mine=gGlobalSyncTable[d5=="red"and a1 or aS]
local cz=gGlobalSyncTable[d5=="red"and aS or a1]
if type(mine)~="number"then mine=0 end
if type(cz)~="number"then cz=0 end
if cz-mine>=cv then return 2 end
return 1
end
local function aa()
local value=gGlobalSyncTable[a7]
if type(value)~="number"or value<=0 then return a0 end
return value
end
local function am(eJ)
return bl(gGlobalSyncTable[bL[eJ]])
end
local function cb(eK)
return bl(gGlobalSyncTable[bM[eK]])
end
local function aj(eM,ez)
if eM=="red"then
OF.util.publish("ofM_CtfRedBase",aT(ez))
else
OF.util.publish("ofM_CtfBlueBase",aT(ez))
end
end
local function N(eN,eA)
if eN=="red"then
OF.util.publish("ofM_CtfRedDrop",aT(eA))
else
OF.util.publish("ofM_CtfBlueDrop",aT(eA))
end
end
local function aN(dD)
local dR=G(dD)
if dR==J then return am(dD)end
if dR==P then return cb(dD)end
return nil
end
local cA=120
local function aK(d6)
local at=aN(d6)
if at~=nil then return at end
local cS=OF.util.local_from_global(G(d6))
local m=cS~=nil and gMarioStates[cS]or nil
if m==nil or m.pos==nil then return nil end
local fe,ff,fg=OF.util.lift_point(m.pos.x,m.pos.y,m.pos.z,cA)
return{x=fe,y=ff,z=fg}
end
local function c3(name,at,eO)
if OF.util.asks(OF.gamemodes,"team_flag")then
return OF.gamemodes.team_flag(name,at,eO)
end
local token=OF.gamemodes.show_token(name,E_MODEL_KOOPA_FLAG,at,nil,
id_bhvKoopaFlag)
if token~=nil then
token.oInteractType=0
token.oIntangibleTimer=-1
token.oTimer=0
end
return token
end
local function cP()
for _,cB in ipairs(X)do
local at=aK(cB)
if at==nil then
OF.gamemodes.hide_token("flag"..cB)
else
local token=c3("flag"..cB,at,cB)
if token~=nil then
local e5=gNetworkPlayers[0]
local scale=1.0
if e5~=nil and G(cB)==e5.globalIndex then
scale=cs
end
OF.util.optional("obj_scale",nil,token,scale)
end
end
end
end
function OF.gm_ctf_flag_object(eP)
return OF.gamemodes.tokens["flag"..eP]
end
function OF.gm_ctf_base(eQ)
return am(eQ)
end
local function ab(c4)
if not(OF.util.asks(OF.teams,"of"))then return nil end
local key=OF.teams.of(c4)
if key~="red"and key~="blue"then return nil end
return key
end
local function aW()
return ab(0)
end
local function dZ()
return OF.gamemodes.with_role(al)
end
local function R(c5)
local et=gNetworkPlayers[c5 or 0]
if et==nil or not et.connected then return false end
local level=gGlobalSyncTable[aw]
local area=gGlobalSyncTable[aC]
if type(level)~="number"then return false end
if et.currLevelNum~=level then return false end
if type(area)=="number"and et.currAreaIndex~=area then return false end
return true
end
local function ao(dE)
if dE==nil or not R(0)then return dE end
return OF.gamemodes.reachable_drop(dE)
end
local function within(bW,c6,c7)
local dS=OF.gamemodes.judge_pos(bW)
if dS==nil or c6==nil then return nil end
c7=OF.gamemodes.reach_for(bW,c7)
local d7,over=OF.util.place_gap(dS.x,dS.y,dS.z,c6.x,c6.y,c6.z)
if d7>=c7 then return nil end
if math.abs(over)>=cu then return nil end
return d7
end
local du={}
local function ah(dv)
if dv~=nil then du[dv]=true end
end
ah(ACT_BUBBLED)
ah(ACT_DROWNING)
ah(ACT_WATER_DEATH)
ah(ACT_STANDING_DEATH)
ah(ACT_QUICKSAND_DEATH)
ah(ACT_ELECTROCUTION)
ah(ACT_SUFFOCATION)
ah(ACT_DEATH_ON_STOMACH)
ah(ACT_DEATH_ON_BACK)
ah(ACT_EATEN_BY_BUBBA)
local function cT(bX)
local m=gMarioStates[bX]
if m==nil then return false end
if bj~=nil and bj.down(bX)then return true end
return du[m.action]==true
end
local function dw(bY)
local m=gMarioStates[bY]
if m==nil then return false end
if cT(bY)then return false end
return OF.util.action_group(m.action)
~=OF.util.action_group(ACT_GROUP_CUTSCENE)
end
local a4={}
local function cC(e6)
return tostring(e6.currLevelNum)..":"..tostring(e6.currAreaIndex)
end
local a5=nil
local ak=0
local function aO()
if not OF.util.is_host()then return end
local frame=OF.util.optional("get_global_timer",0)or 0
if frame==a5 then return end
a5=frame
local d8={}
for _,entry in ipairs(OF.util.connected_players())do
local eu=entry.np
local where=cC(eu)
local was=a4[eu.globalIndex]
if was==nil or was.where~=where then
a4[eu.globalIndex]={where=where,frames=0}
else
was.frames=was.frames+1
end
d8[eu.globalIndex]=true
end
for bG in pairs(a4)do
if not d8[bG]then a4[bG]=nil end
end
end
local function bZ(c8)
local eR=gNetworkPlayers[c8]
if eR==nil then return false end
local entry=a4[eR.globalIndex]
if entry~=nil and entry.where~=cC(eR)then return false end
if entry==nil then return true end
return entry.frames>=cr
end
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
target={name="captures to win",
asks="How many captures win the round",
default=3,
min=1,max=10,step=1},
options={
{key="home",name="Flag at home to score",
help="whether a capture needs your own flag at its base",
choices={
{key="anyway",name="no",
help="both sides can be out at once and both runs land"},
{key="wait",name="yes",
help="a run only counts while your own flag is standing"},
}},
{key="carry",name="Carrier damage",
help="how hard a carrier is to stop",
choices={
{key="double",name="double damage",
help="every new hit takes twice what it would"},
{key="even",name="nothing extra",
help="a carrier is as hard to stop as anybody else"},
{key="triple",name="triple damage",
help="crossing alone is a mistake"},
}},
{key="return",name="Flag return",
help="how a dropped flag goes back to its base",
choices={
{key="both",name="touch or timer",
help="its side touches it home, or it goes home in ten seconds"},
{key="timer",name="timer only",
help="it lies there ten seconds whatever its side does"},
{key="touch",name="touch only",
help="it waits on the floor until its own side touches it"},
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
key="ctf",
name="Capture the Flag",
pointBanner="CAPTURED",
blurb="two flags, two bases - carry theirs home while yours still stands",
blurbTeams="two flags, two bases - carry theirs home while yours still stands",
how="Two flags, two bases, two sides.\n"
.."Carry theirs home to score.\n"
.."Whether yours must be on base is set below.\n"
.."How a dropped flag goes home is set below.\n"
.."What carrying costs you is set below.\n"
.."Two behind, and your captures count double.\n"
.."First side to the target wins; then the clock.",
minPlayers=2,
sidesFrom=2,
pinsOnPlayers=false,
hackOk=true,
maps={},
ownMapsOnly=true,
ownMapsShare={oneflag=true},
spawnZones=true,
room={sweep={"cannons"},rules={waterheal=1}},
surveyKeys={"ctfRed","ctfBlue"},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=300,
teams="always",
symmetric=true,
}
function mode.terms()
if OF.gamemodes.option_showing(mode.key,"home")=="wait"then
return OF.lang.fill("first to @ - and yours must be home to score",
tostring(aa()))
end
return OF.lang.fill("first to @ - two behind and yours count double",
tostring(aa()))
end
local function c9(d9,mine)
if mine==nil then
return d9=="red"and"red flag"or"blue flag"
end
if d9==mine then return"your flag"end
return"their flag"
end
local function aI(eS)
local da=OF.util.asks(OF.teams,"find")and OF.teams.find(eS)or nil
if da==nil then return 230,230,230 end
return da.r,da.g,da.b
end
function mode.side_place(eT)
local at=am(eT)
if at==nil then return nil end
local level=gGlobalSyncTable[aw]
local area=gGlobalSyncTable[aC]
if type(level)~="number"then return nil end
return{x=at.x,y=at.y,z=at.z,level=level,
area=type(area)=="number"and area or nil}
end
function mode.death_place(from)
local dF=aW()
if dF~="red"and dF~="blue"then return nil end
return OF.gamemodes.team_respawn(dF,from,mode)
end
function mode.spawn_focus(cc)
if cc~="red"and cc~="blue"then return nil end
if G(cc)~=J then return aK(cc)end
local other=cc=="red"and"blue"or"red"
local cU=G(other)
if cU>=0 then
local li=OF.util.local_from_global(cU)
if li~=nil and ab(li)==cc then return aK(other)end
end
return nil
end
local cQ={red={},blue={}}
local a9={id="base",label="your base",priority=95,
compass="offscreen",ring={radius=aq}}
local aE={}
function mode.targets(ea)
local _=ea
for i=#aE,1,-1 do aE[i]=nil end
if not R(0)then return nil end
local eU=gNetworkPlayers[0]
if eU==nil then return nil end
local mine=aW()
local cD=mine~=nil and G(bx[mine])==eU.globalIndex
for _,bo in ipairs(X)do
local bz=G(bo)
local b_=cD and bo==mine and bz==J
if bz~=eU.globalIndex and not b_ then
local t=cQ[bo]
local r,g,b=aI(bo)
t.id="flag:"..bo
t.label=c9(bo,mine)
t.tone={r,g,b}
t.compass="offscreen"
t.pos,t.player,t.ring=nil,nil,nil
local eb=mine~=nil and bo==mine
t.priority=eb and(bz==J and 30 or 85)or 90
t.urgent=eb and bz~=J
if bz>=0 then
t.player=OF.util.local_from_global(bz)
else
t.pos=aK(bo)
t.ring={radius=az}
end
if t.pos~=nil or t.player~=nil then aE[#aE+1]=t end
end
end
if cD then
local ec=am(mine)
if ec~=nil then
local r,g,b=aI(mine)
a9.pos=ec
a9.tone={r,g,b}
aE[#aE+1]=a9
end
end
return aE
end
local function db(players)
local best,bA,bN=-1,nil,nil
for _,a in ipairs(players)do
local dc=ab(a.localIndex)
local ma=gMarioStates[a.localIndex]
if dc~=nil and ma~=nil and ma.pos~=nil then
for _,b in ipairs(players)do
local dT=ab(b.localIndex)
local mb=gMarioStates[b.localIndex]
if dT~=nil and dT~=dc and mb~=nil and mb.pos~=nil then
local dx=ma.pos.x-mb.pos.x
local dy=ma.pos.y-mb.pos.y
local dz=ma.pos.z-mb.pos.z
local d=dx*dx+dy*dy+dz*dz
if d>best then
best=d
if dc=="red"then
bA={x=ma.pos.x,y=ma.pos.y,z=ma.pos.z}
bN={x=mb.pos.x,y=mb.pos.y,z=mb.pos.z}
else
bA={x=mb.pos.x,y=mb.pos.y,z=mb.pos.z}
bN={x=ma.pos.x,y=ma.pos.y,z=ma.pos.z}
end
end
end
end
end
end
if bA==nil then return nil,nil,0 end
return bA,bN,math.sqrt(best)
end
local bH=900
function mode.setup(players,d_)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,al)
end
OF.util.publish(a7,d_.target or a0)
OF.util.publish(a1,0)
OF.util.publish(aS,0)
OF.util.publish(bw,J)
OF.util.publish(a6,J)
N("red",nil)
N("blue",nil)
OF.util.report(OF.rules.lend("interactions","ctf",
PLAYER_INTERACTIONS_PVP))
b8()
end
function mode.pin()
local np=gNetworkPlayers[0]
if np~=nil then
OF.util.publish(aw,np.currLevelNum)
OF.util.publish(aC,np.currAreaIndex)
end
local here={level=np~=nil and np.currLevelNum or nil,
area=np~=nil and np.currAreaIndex or nil}
local dA=OF.gamemodes.surveyed(here,"ctfRed")
local cV=OF.gamemodes.surveyed(here,"ctfBlue")
if dA~=nil and cV~=nil then
aj("red",dA)
aj("blue",cV)
else
local red,dd,bB=nil,nil,0
if bj~=nil and bj.here()then red,dd,bB=bj.far_pair(here)end
if red==nil then
red,dd,bB=db(
OF.gamemodes.landed(OF.gamemodes.with_role(al)))
end
if red==nil or bB<bH then
local course=OF.gamemodes.derived_spots(here,2)
if course~=nil and#course>=2 then
local a,b=course[1],course[2]
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
local ed=math.sqrt(dx*dx+dy*dy+dz*dz)
if red==nil or ed>bB then
red,dd,bB=a,b,ed
end
end
end
aj("red",red)
aj("blue",dd)
if red~=nil and bB<bH then
OF.groups.toast("MODE","The bases came out close - spread out next round",
"warn",5)
end
end
local moved=false
for _,bO in ipairs(X)do
local de=G(bO)
if de~=J then moved=true end
N(bO,nil)
if de~=J and de~=P then
OF.util.publish(O(bO),P)
end
OF.util.publish(O(bO),J)
T[bO]=0
aG[bO]=0
ai[bO]=nil
end
if moved then
OF.groups.toast("MODE","The pitch moved - both flags are back on their bases",
"info",4)
end
end
local cd={red=nil,blue=nil}
local dB=15
local bC=0
mode.leadPin={
keys=function()
return{aw,aC,bL.red,bL.blue,bM.red,bM.blue,
bw,a6}
end,
take=function()
for _,dG in ipairs(X)do
T[dG],aG[dG],ai[dG]=0,0,nil
end
end,
eye=function()
bC=bC+1
if bC<dB then return end
bC=0
for _,bP in ipairs(X)do
local ce=G(bP)==P and cb(bP)or nil
local key=ce~=nil and string.format("%.0f %.0f %.0f",ce.x,ce.y,ce.z)or nil
if key~=nil and cd[bP]~=key and R(0)then
cd[bP]=key
local where=ao(ce)
if where==nil then
OF.gamemodes.lead_tell("home",{s=bP,at=key})
elseif math.abs(where.y-ce.y)>4 then
OF.gamemodes.lead_tell("lay",{s=bP,at=key,y=math.floor(where.y)})
end
elseif key==nil then
cd[bP]=nil
end
end
end,
heard=function(tag,f)
local bQ=f.s=="red"and"red"or f.s=="blue"and"blue"or nil
if bQ==nil or G(bQ)~=P then return end
local cf=cb(bQ)
if cf==nil or string.format("%.0f %.0f %.0f",cf.x,cf.y,cf.z)~=f.at then return end
if tag=="home"then
OF.util.publish(O(bQ),J)
N(bQ,nil)
T[bQ]=0
elseif tag=="lay"and tonumber(f.y)~=nil then
N(bQ,{x=cf.x,y=tonumber(f.y),z=cf.z})
end
end,
}
function mode.late_join(ev)
return al
end
function mode.on_start()
T={red=0,blue=0}
aG={red=0,blue=0}
ai={red=nil,blue=nil}
aD={red=0,blue=0}
a8={red=nil,blue=nil}
ad={}
local m=gMarioStates[0]
av=m~=nil and(m.hurtCounter or 0)or 0
aU=false
end
local function cg()
local e7=gNetworkPlayers[0]
if e7==nil then return nil end
for _,ee in ipairs(X)do
if G(ee)==e7.globalIndex then return ee end
end
return nil
end
function mode.say_near_if()
if not R(0)then return false end
for _,eV in ipairs(X)do
local ef=aN(eV)
if ef~=nil and within(0,ef,az)~=nil then
return OF.gamemodes.say_near()
end
end
local mine=aW()
if cg()~=nil and mine~=nil and within(0,am(mine),aq)~=nil then
return OF.gamemodes.say_near()
end
return false
end
function mode.update()
mode.say_near_if()
local m=gMarioStates[0]
if m==nil then
av=0
return
end
local ch=m.hurtCounter or 0
if cg()==nil then
av=ch
return
end
if m.action~=ACT_SHOT_FROM_CANNON then
local again=bk()-1
if ch>av and again>0 then
m.hurtCounter=ch+(ch-av)*again
ch=m.hurtCounter
end
end
av=ch
end
function mode.cleanup()
bi()
aR()
OF.rules.give_back("interactions","ctf")
T={red=0,blue=0}
aG={red=0,blue=0}
ai={red=nil,blue=nil}
aD={red=0,blue=0}
a8={red=nil,blue=nil}
ad={}
a4={}
av=0
if OF.util.is_host()then
for _,df in ipairs(X)do
OF.util.publish(O(df),nil)
OF.util.publish(bn(df),nil)
aj(df,nil)
N(df,nil)
end
OF.util.publish(a7,nil)
OF.util.publish(aw,nil)
OF.util.publish(aC,nil)
end
end
local function dg(bR,bp,es)
if not OF.util.is_host()then return end
if bR==nil or bp==nil then return end
if not OF.gamemodes.is_running()then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="ctf"then return end
if bj~=nil and bj.here()then return end
local e8=gNetworkPlayers[bp.playerIndex]
if e8==nil then return end
local bq=ab(bR.playerIndex)
local b0=ab(bp.playerIndex)
if bq==nil or b0==nil or bq==b0 then
return
end
local b1,eg=bR.playerIndex,bp.playerIndex
if OF.gamemodes.role(b1)~=al or not OF.util.can_play(b1)then return end
if mode.carries~=nil and mode.carries(b1)then return end
local dU=OF.gamemodes.distance(b1,eg)
if dU~=nil and dU>mode.TAG_FAR then return end
for _,br in ipairs(X)do
if G(br)==e8.globalIndex and aG[br]<=0 then
local m=gMarioStates[bp.playerIndex]
if m~=nil and m.pos~=nil then
local where=ao({x=m.pos.x,y=m.pos.y,z=m.pos.z})
if where~=nil then N(br,where)end
OF.util.publish(O(br),P)
if where==nil then
OF.util.publish(O(br),J)
N(br,nil)
end
T[br]=0
OF.groups.toast("MODE","The @ flag was knocked loose","warn",3,
OF.lang.t(br=="red"and"red"or"blue"))
end
end
end
end
local function b2(eW,d0,cj)
local ck,aX=nil,nil
local cl,aY=nil,nil
local cm,aZ=nil,nil
for _,entry in ipairs(dZ())do
if OF.gamemodes.can_play(entry.localIndex)
and d0(entry.localIndex)and R(entry.localIndex)then
local d=within(entry.localIndex,eW,az)
if d~=nil then
if not dw(entry.localIndex)then
if aY==nil or d<aY then
cl,aY=entry.localIndex,d
end
elseif cj~=nil and cj(entry.localIndex)then
if aZ==nil or d<aZ then
cm,aZ=entry.localIndex,d
end
elseif aX==nil or d<aX then
ck,aX=entry.localIndex,d
end
end
end
end
return ck,cl,cm
end
local function aJ(dh,d1,value)
local ew=gNetworkPlayers[dh]
if ew==nil then return false end
if(ad[ew.globalIndex]or 0)>0 then return false end
ad[ew.globalIndex]=3*30
OF.notify.send_to(ew.globalIndex,d1,"warn",3,value)
return true
end
local function ct()
for bI,frames in pairs(ad)do
if frames<=1 then
ad[bI]=nil
else
ad[bI]=frames-1
end
end
end
local function bs(eh)
local di=G(eh)
if di==J or di==P then return true end
local ap=OF.util.local_from_global(di)
if ap==nil then return false end
if OF.gamemodes.role(ap)~=al then return false end
if not OF.gamemodes.can_play(ap)then return false end
if not R(ap)then return false end
if cT(ap)then return false end
local bJ=ab(ap)
if bJ==nil or bJ==eh then return false end
return true
end
mode.reachable_drop=ao
local function ax(aF)
local dV=G(aF)
local ba=type(dV)=="number"
and OF.util.local_from_global(dV)or nil
local m=ba~=nil and gMarioStates[ba]or nil
local dj=ai[aF]
if m~=nil and m.pos~=nil and R(ba)then
dj={x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
ai[aF]=nil
local where=ao(dj)
if dj~=nil and where==nil then
OF.util.publish(O(aF),P)
OF.util.publish(O(aF),J)
N(aF,nil)
T[aF]=0
elseif dj~=nil then
N(aF,where)
OF.util.publish(O(aF),P)
T[aF]=0
else
OF.util.publish(O(aF),P)
OF.util.publish(O(aF),J)
N(aF,nil)
end
end
OF.gm_ctf_drop_where_they_stood=ax
OF.gm_ctf_tick_landings=aO
OF.gm_ctf_has_landed=bZ
function mode.host_update()
ct()
aO()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and(am("red")==nil or am("blue")==nil)then
ak=ak+1
if ak>=150 then
ak=0
OF.gamemodes.abandon("Capture the Flag found no two places for its bases.")
return
end
else
ak=0
end
for _,cE in ipairs(X)do
if aG[cE]>0 then aG[cE]=aG[cE]-1 end
local dl=G(cE)
if dl~=J and dl~=P then
local at=OF.util.local_from_global(dl)
local m=at~=nil and gMarioStates[at]or nil
if m~=nil and m.pos~=nil and R(at)then
ai[cE]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
end
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
return
end
for _,ag in ipairs(X)do
local d2=bx[ag]
if not bs(ag)then
ax(ag)
end
local dm=G(ag)
if dm==P then
T[ag]=T[ag]+1
if T[ag]>=bd and a3()then
OF.util.publish(O(ag),J)
N(ag,nil)
T[ag]=0
dm=J
end
end
local dH=aN(ag)
if dH~=nil then
local bS,a_=nil,nil
if dm==P and bV()then
bS,a_=b2(dH,function(index)
return ab(index)==ag
end)
end
if a_~=nil and bS==nil then
aJ(a_,
"You cannot send your flag home while you are down")
end
if bS~=nil then
OF.util.publish(O(ag),J)
N(ag,nil)
T[ag]=0
else
local dn,cn,cW=b2(dH,
function(index)return ab(index)==d2 end,
function(index)return not bZ(index)end)
if dn==nil then
if cW~=nil then
aJ(cW,
"Find your feet first - you have only just landed")
elseif cn~=nil then
aJ(cn,
"You cannot pick the flag up while you are down")
end
end
if dn~=nil then
local e9=gNetworkPlayers[dn]
if e9~=nil then
OF.util.publish(O(ag),e9.globalIndex)
N(ag,nil)
aG[ag]=cw
T[ag]=0
end
end
end
end
end
for _,bT in ipairs(X)do
local bt=bx[bT]
local dp=G(bt)
if dp~=J and dp~=P then
local aB=OF.util.local_from_global(dp)
local ei=am(bT)
local d=nil
if aB~=nil and ei~=nil and R(aB)then
d=within(aB,ei,aq)
end
if d~=nil and G(bT)~=J
and OF.gamemodes.option_is("home","wait")then
aJ(aB,
"Your own @ flag is out - get it home before you can score",
OF.lang.t(bT))
d=nil
end
if d~=nil then
local worth=bg(bT)
OF.util.publish(O(bt),J)
N(bt,nil)
OF.util.publish(bn(bT),U(bT)+worth)
T[bt]=0
aG[bt]=0
local fh=gNetworkPlayers[aB]
local _=fh
end
end
end
local target=aa()
for _,ej in ipairs(X)do
if U(ej)>=target then
local eX=OF.util.asks(OF.teams,"find")and OF.teams.find(ej)or nil
OF.gamemodes.finish(OF.teams.result_text(U("red"),U("blue")),
OF.gamemodes.team_winner(eX))
return
end
end
end
function mode.overtime()
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
return false
end
local red,ek=U("red"),U("blue")
local function running(eY)
local dW=G(bx[eY])
return dW~=J and dW~=P
end
if red==ek then return running("red")or running("blue")end
return running(red<ek and"red"or"blue")
end
function mode.still_winnable()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
function mode.on_timeout()
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
OF.gamemodes.finish("Nobody had a side to carry for.")
return
end
local red,dI=U("red"),U("blue")
if red==dI then
OF.gamemodes.finish("Time - a draw at @ each.",nil,red)
return
end
local eZ=OF.teams.find(red>dI and"red"or"blue")
OF.gamemodes.finish(OF.teams.result_text(red,dI),
OF.gamemodes.team_winner(eZ))
end
function mode.standing(b3)
local e_=ab(b3)
if e_==nil then return nil end
return tostring(OF.util.score(b3))
end
local function ci(mine)
if OF.util.asks(OF.markers,"ring")then return end
if not R(0)then return end
if not OF.util.asks(OF.markers,"place_ring")then return end
local e0=gNetworkPlayers[0]
if e0==nil then return end
local m=gMarioStates[0]
local function cF(at)
if m==nil or m.pos==nil then return nil end
return(OF.util.place_gap(m.pos.x,m.pos.y,m.pos.z,at.x,at.y or m.pos.y,at.z))
end
local dJ=mine~=nil and G(bx[mine])==e0.globalIndex
local dq=dJ and am(mine)or nil
for _,cG in ipairs(X)do
local el=dq~=nil and cG==mine
and G(cG)==J
if G(cG)~=e0.globalIndex and not el then
local at=aK(cG)
if at~=nil then
local fi,fj,fk=aI(cG)
OF.markers.place_ring(at,az,{
r=fi,g=fj,b=fk,
distance=cF(at),
})
end
end
end
if dq~=nil then
local fl,fm,fo=aI(mine)
OF.markers.place_ring(dq,aq,{
r=fl,g=fm,b=fo,
distance=cF(dq),
})
end
end
function mode.hud()
local mine=aW()
ci(mine)
local dr=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local fa=gNetworkPlayers[0]
if mine~=nil and fa~=nil then
if G(bx[mine])==fa.globalIndex then
dr("carry",OF.lang.t("You have the flag"),{prio=60,tone="target"})
end
local eo=G(mine)
if eo==P then
dr("return",OF.lang.t("Return it"),{prio=70,tone="warn",
figure=a3()and cy(mine)or nil})
elseif eo~=J then
dr("taken",OF.lang.t("Flag taken"),{prio=65,tone="bad",colour=true})
end
if bg(mine)>1 then
if not aU and OF.util.asks(OF.hud,"banner")then
aU=true
OF.hud.banner("objective",OF.lang.t("DOUBLE POINTS"),
OF.lang.t("Two behind"),{side="us"})
end
else
aU=false
end
end
end
function mode.flag_icon(dK)
local dX=G(dK)
if dX==J then return{icon="flag",tone=dK,state="home"}end
if dX==P then return{icon="flag",tone=dK,dim=true,state="dropped"}end
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
return{icon="flag",tone="warn",dim=math.floor(now/15)%2==1,state="carried"}
end
local function co(ep,cH,b4)
if not OF.util.asks(OF.hud,"banner")then return nil end
local mine=aW()
local fc=gNetworkPlayers[0]
if type(b4)=="number"and b4>=0 and(cH==J or cH==P)then
if fc~=nil and b4==fc.globalIndex then return nil end
if mine==nil then return OF.hud.banner("objective",OF.lang.t("FLAG TAKEN"),nil,{quiet=true})end
return OF.hud.banner("objective",OF.lang.t("FLAG TAKEN"),nil,
{side=ep==mine and"them"or"us",quiet=true})
end
if b4==J and cH==P then
if mine==nil then return OF.hud.banner("objective",OF.lang.t("RETURNED"),nil,{quiet=true})end
return OF.hud.banner("objective",OF.lang.t("RETURNED"),nil,
{side=ep==mine and"us"or"them",quiet=true})
end
return nil
end
mode.flag_news=co
local function ex(cI)
hook_on_sync_table_change(gGlobalSyncTable,O(cI),0,
function(tag,cJ,aL)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(O(cI))then
return
end
if aL==cJ then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="ctf"then return end
local ey=gNetworkPlayers[0]
if ey==nil then return end
co(cI,cJ,aL)
if type(aL)=="number"and aL>=0 and aL~=ey.globalIndex
and cI==aW()then
local cX=OF.util.local_from_global(aL)
if cX==nil or ab(cX)~=cI then
OF.gamemodes.cue("hazard")
end
end
if aL==ey.globalIndex then
OF.gamemodes.cue("good")
elseif cJ==ey.globalIndex then
if aL==J then
local row=gPlayerSyncTable[0]
OF.util.publish_row(0,"ofScore",
(OF.util.row_score(row))+1)
end
end
end)
end
for _,e1 in ipairs(X)do ex(e1)end
function OF.gm_ctf_flag(e2)
return G(e2)
end
function mode.scenery()
OF.gamemodes.hear_sides(U("red"),U("blue"))
if OF.gamemodes.sceneryGone then aR()else b9()end
aO()
c2()
cP()
end
mode.TAG_FAR=1000
mode.on_tag=function(a,v)
return dg(gMarioStates[a],gMarioStates[v])
end
function mode.carries(b5)
local fd=b5~=nil and gNetworkPlayers[b5]or nil
if fd==nil then return false end
for _,e3 in ipairs(X)do
if G(e3)==fd.globalIndex then return true end
end
return false
end
function mode.may_attack(cK,eq)
if cK==nil or eq==nil then return false end
return not mode.carries(cK.playerIndex)
end
function mode.cluster()
local out=OF.gamemodes.side_cluster(U,aa())
if out==nil then return nil end
for _,cL in ipairs({out.left,out.right})do
if cL~=nil and(cL.key=="red"or cL.key=="blue")then
cL.icon=mode.flag_icon(cL.key)
end
end
return out
end
mode.target_now=aa
function mode.glows(b6)
if not mode.carries(b6)then return nil end
local dL=OF.teams.of(b6)
return(dL=="red"or dL=="blue")and dL or"target"
end
mode.contract={
syncKeys={"ofM_CtfArea","ofM_CtfBlue","ofM_CtfBlueBase","ofM_CtfBlueDrop",
"ofM_CtfBlueS","ofM_CtfLevel","ofM_CtfRed","ofM_CtfRedBase","ofM_CtfRedDrop",
"ofM_CtfRedS","ofM_CtfTarget"},
death="fake",
respawn="base",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Captures","Deaths"},
controls={
{button="B",text="Punch"},
{button="A",text="Jump"},
},
rules="Two flags, two bases. Carry the other side's flag home to score while yours still stands. First side to the target wins; then the clock.",
}
function mode.end_stat(key,i)
if key=="Captures"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
local dC,aP="kit","classic"
local cR,bK="shoot","knife"
function OF.gm_ctf_kit(mode,spec)
local V={mode=mode}
mode.KIT_ROW={
key="style",name="Game style",
help="with the shooter's weapons, or the round without them",
choices={
{key=dC,name="shooter",
help="classes, grenades, flash bangs and sprint - only weapons hurt"},
{key=aP,name="Classic (no weapons)",
help="no guns: run the flag and stop the runner with your fists"},
},
}
mode.CARRIER_ROW={
key="carrier",name="Flag carrier",
help="what the player with the flag may fight with",
choices={
{key=cR,name="can shoot",
help="every weapon stays in hand while you carry"},
{key=bK,name="knife only",
help="guns and throws wait while you carry - the knife still works"},
},
}
mode.options=mode.options or{}
table.insert(mode.options,1,mode.CARRIER_ROW)
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
mode.kitFrom="shooter"
mode.kitKeepsMaps=true
local cM=mode.room
local dM={sweep={"cannons"},rules={bubble=0,waterheal=1}}
local aM={sniper=function()return 2 end}
local aQ=nil
local function bu(eB,on)
if type(eB)=="table"then eB[mode.key]=on and true or nil end
end
function V.kit_on()
local modes=OF.gamemodes
if modes==nil or type(modes.option_showing)~="function"then return true end
return modes.option_showing(mode.key,"style")~=aP
end
local dt=nil
function V.wear(on)
if on==nil then on=V.kit_on()end
if on==dt then return on end
dt=on
local cN=on and spec.kit or spec.classic
mode.shooterKit=on
mode.roundKills=on
mode.noFriendlyFire=on
mode.noLeaderMark=on
mode.tagRule=on and"shooter"or nil
mode.shooterMoves=on
mode.cheatsGiven=on and aM or nil
mode.room=on and dM or cM
mode.how=cN.how
mode.blurb,mode.blurbTeams=cN.blurb,cN.blurb
if type(mode.contract)=="table"then
mode.contract.controls=cN.controls
mode.contract.endStats=cN.endStats
end
local modes=OF.gamemodes
if modes~=nil then
bu(modes.FIRSTPERSON_MODES,on)
bu(modes.AIM_ON_L,on)
if type(modes.SPAWN_RULES)=="table"then
if aQ==nil then aQ=modes.SPAWN_RULES[mode.key]end
modes.SPAWN_RULES[mode.key]=on and spec.spawn or aQ
end
end
if OF.arms~=nil then bu(OF.arms.MODES,on)end
if OF.input~=nil then bu(OF.input.SPACE_JUMP_MODES,on)end
if OF.markers~=nil and type(OF.markers.MAP)=="table"then bu(OF.markers.MAP.FIXED,on)end
return on
end
function V.here()
return dt==true and OF.shooter~=nil
end
function V.knife_only()
if not V.here()then return false end
return OF.gamemodes.option_showing(mode.key,"carrier")==bK
end
function V.knifing_carrier()
return V.knife_only()and spec.carrying()==true
end
function V.down(bb)
if not V.here()then return false end
if OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(bb)then return true end
local m=gMarioStates[bb]
return bb==0 and m~=nil and OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)
end
function V.far_pair(here)
local list=OF.gamemodes.surveyed_list(here,"points")
if list==nil or#list<2 then return nil,nil,0 end
local best,a,b=-1,nil,nil
for i=1,#list do
for j=i+1,#list do
local dx,dy,dz=list[i].x-list[j].x,list[i].y-list[j].y,list[i].z-list[j].z
local d=dx*dx+dy*dy+dz*dz
if d>best then best,a,b=d,list[i],list[j]end
end
end
return a,b,math.sqrt(best)
end
function mode.row_shown(b7,pick)
local cY=pick("style")==aP
for _,row in ipairs(spec.hide or{})do
if row==b7 then return cY end
end
if not cY then return true end
if b7==mode.CARRIER_ROW then return false end
if b7==OF.gamemodes.FIRSTPERSON_ROW then return false end
local rows=OF.shooter~=nil and OF.shooter.KIT_ROWS or nil
for _,row in ipairs(rows or{})do
if row==b7 then return false end
end
return true
end
function mode.kit_lent()
for _,row in ipairs({mode.KIT_ROW,mode.CARRIER_ROW})do
for at,there in ipairs(mode.options)do
if there==row then table.remove(mode.options,at)break end
end
end
local after=0
local rows=OF.shooter~=nil and OF.shooter.KIT_ROWS or{}
for at,row in ipairs(mode.options)do
for _,kit in ipairs(rows)do
if kit==row then after=at end
end
end
table.insert(mode.options,after+1,mode.CARRIER_ROW)
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
if type(mode.cheatsGiven)=="table"and mode.cheatsGiven~=aM then
aM.sniper=mode.cheatsGiven.sniper or aM.sniper
end
mode.cheatsGiven=dt~=false and aM or nil
end
function mode.kit_allows(kind)
local _=kind
return not V.knifing_carrier()
end
V.gun_down=function()return V.knifing_carrier()end
local ay,aV=nil,false
local function bh(m)
local modes=OF.gamemodes
local dN=modes.died_inside()
if dN and not aV and type(mode.death_place)=="function"then
local ok,at=pcall(mode.death_place,modes.died_at())
ay=(ok and type(at)=="table"and type(at.x)=="number")and at or nil
end
aV=dN
if dN or ay==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
local at=ay
ay=nil
local e4=gNetworkPlayers[0]
if e4==nil or(at.level~=nil and e4.currLevelNum~=at.level)
or(at.area~=nil and e4.currAreaIndex~=at.area)then
return false
end
if not OF.util.asks(OF.doorways,"put_at")then return false end
local put=OF.doorways.put_at(m,at.x,at.y,at.z)==true
if put then OF.util.camera_behind_soon()end
return put
end
V.place_respawn=bh
local bD=0
local bU=false
function V.start()
V.wear()
ay,aV=nil,false
if not V.here()then return end
bD=OF.shooter.kill_seq()
OF.shooter.kit_start()
if OF.util.asks(OF.shooter,"set_stands_down")then
OF.shooter.set_stands_down(V.gun_down)
bU=true
end
end
function V.stop()
ay,aV=nil,false
if bU and OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(nil)end
bU=false
if V.here()then OF.shooter.kit_stop()end
end
function V.work()
if not V.here()or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local m=gMarioStates[0]
if m==nil then return end
bh(m)
if not OF.util.can_play(0)then return end
OF.shooter.work_the_kit(m)
local seq=OF.shooter.kill_seq()
if seq>bD then
OF.util.publish_row(0,"ofScore",OF.util.row_score(gPlayerSyncTable[0])+(seq-bD))
bD=seq
end
end
local dY,cZ,c_,update,eC=mode.setup,mode.on_start,mode.cleanup,mode.update,mode.hud
local c0,cp,cO,c1=mode.cluster,mode.may_attack,mode.pauseControls,mode.end_stat
function mode.setup(...)
V.wear()
if dY~=nil then return dY(...)end
end
function mode.on_start(...)
V.start()
if cZ~=nil then return cZ(...)end
end
function mode.cleanup(...)
V.stop()
if c_~=nil then return c_(...)end
end
function mode.update(...)
V.work()
if update~=nil then return update(...)end
end
function mode.hud(...)
local out=nil
if eC~=nil then out=eC(...)end
if V.here()then
if V.knifing_carrier()and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("knife",OF.lang.t("Knife only while you carry"),
{prio=58,tone="warn"})
end
OF.shooter.kit_hud()
end
return out
end
function mode.cluster(...)
local out=c0~=nil and c0(...)or nil
if V.here()and out~=nil and OF.util.asks(OF.shooter,"with_pips")then return OF.shooter.with_pips(out)end
return out
end
function mode.may_attack(dO,er)
if V.here()then return false end
if cp~=nil then return cp(dO,er)end
return true
end
function mode.pauseControls(...)
if V.here()then
local list=OF.shooter.kit_controls(mode)
if V.knife_only()and type(list)=="table"then
for _,row in ipairs(list)do
if row[1]=="attack"then row[2]=row[2].." - all a carrier has"end
end
end
return list
end
if cO~=nil then return cO(...)end
return nil
end
function mode.pauseRows()
if V.here()and OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if c1~=nil then return c1(key,i)end
return nil
end
OF.gamemodes.hook(mode.key,HOOK_UPDATE,function()V.wear()end)
V.wear(true)
return V
end
local cq=nil
for _,row in ipairs(mode.options)do
if row.key=="carry"then cq=row end
end
bj=OF.gm_ctf_kit(mode,{
classic={how=mode.how,blurb=mode.blurb,controls=mode.contract.controls,
endStats=mode.contract.endStats},
kit={
how="Two flags, two bases, two sides.\n"
.."Carry theirs home to score.\n"
.."Whether yours must be on base is set below.\n"
.."How a dropped flag goes home is set below.\n"
.."What a carrier may fight with is set below.\n"
.."A carrier who goes down drops the flag.\n"
.."Pick a class; R fires, L aims, Y grenade, B flash bang.\n"
.."Only weapons hurt; kills and captures are your score.\n"
.."Two behind, and your captures count double.\n"
.."First side to the target wins; then the clock.",
blurb="two flags, two bases, guns drawn - carry theirs home while yours still stands",
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
},
endStats={"Score","Deaths"},
},
spawn={family="flag",wait=3,protect=0,own=false,
why="Military shooters' Capture the Flag: three seconds at the base, held and untouchable, "
.."so an attack can land; then three seconds of protection, broken by firing."},
hide={cq},
carrying=function()return cg()~=nil end,
})
OF.gm_ctf=bj
OF.gamemodes.register(mode)
