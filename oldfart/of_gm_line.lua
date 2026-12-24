OF=OF or{}
local P="racing"
local bp="out"
local aj="home"
local J=400
local O=16
local al=O
local aV=O
local aC="ofM_HillTarget"
local a_=2.0
local bq=6
local bh,bE=2.5,5.0
local bO,bP=1.5,3.0
local a0=0.7
local av,ab,R=0,1,2
local U=0
local aP,a1=nil,nil
local N=0
local br=nil
local aD=false
local aW=nil
local aE=nil
local ae=nil
local ag,ai=nil,nil
local G=nil
local X=false
local aa=nil
local function bI(aF)
if aF==nil then return nil end
if aa==nil or aF>aa then aa=aF end
if aa<=J then return nil end
local done=1-math.max(0,aF-J)/(aa-J)
return OF.lang.fill("@% of the way to the line",
tostring(math.floor(math.max(0,math.min(1,done))*100)))
end
local T=nil
local function light()
return gGlobalSyncTable.ofM_LineLight or R
end
local function ah()
local value=gGlobalSyncTable[aC]
if type(value)~="number"or value<1 then
local mode=OF.gamemodes.BY_KEY.line
if OF.gamemodes.targetChoice.line==nil and mode~=nil and mode.target.auto~=nil then
local bQ=OF.gamemodes.option_showing("line","ends")or"half"
if bQ=="first"then return 1 end
if bQ=="all"then return O end
return math.max(1,math.ceil(#OF.gamemodes.participants()/2))
end
value=OF.gamemodes.target_for("line")
end
if type(value)~="number"or value<1 then return al end
return math.floor(value)
end
OF.gm_line_runners_home=ah
local function aw()
return ah()>=O
end
OF.gm_line_wants_everybody=aw
local function aM()
return OF.gamemodes.contending(P)
end
OF.gm_line_still_out=aM
local aB=nil
function OF.gm_line_leaves(_)
if not OF.util.is_host()then return false end
local can=#OF.gamemodes.with_role(aj)+#aM()
if can<1 then return false end
aB=math.min(aB or can,can)
return true
end
function OF.gm_line_leaves_reset()
aB=nil
end
local function bj()
local want=ah()
if not OF.util.is_host()then return want end
if aB~=nil and want<O then return math.min(want,aB)end
return want
end
local function ax()
return{
x=gGlobalSyncTable.ofM_HillX or 0,
y=gGlobalSyncTable.ofM_HillY or 0,
z=gGlobalSyncTable.ofM_HillZ or 0,
}
end
local function ay()
if gGlobalSyncTable.ofM_HillX==nil then return nil end
local bJ=ax()
bJ.level=gGlobalSyncTable.ofM_HillLevel or 0
bJ.area=gGlobalSyncTable.ofM_HillArea or 1
return bJ
end
local am={}
local function place()
local b2=gNetworkPlayers[0]
if b2==nil then return nil end
if b2.currLevelNum~=(gGlobalSyncTable.ofM_HillLevel or 0)then return nil end
if b2.currAreaIndex~=(gGlobalSyncTable.ofM_HillArea or 1)then return nil end
local bs=ax()
bs.label="the line"
bs.r,bs.g,bs.b=120,255,140
return bs
end
local function aR()
local at=place()
if at==nil then
OF.gamemodes.hide_token("finish")
return
end
OF.gamemodes.mark_flag("finish",at,nil,"neutral")
end
local function a2()
if G==nil then
OF.gamemodes.hide_token("start")
return
end
OF.gamemodes.mark_place("start",E_MODEL_PURPLE_SWITCH,G)
end
local function ad()
local bA=place()
if bA==nil then return nil end
local m=gMarioStates[0]
if m==nil then return nil end
local dx=m.pos.x-bA.x
local dz=m.pos.z-bA.z
if math.abs(m.pos.y-bA.y)>600 then return nil end
return math.sqrt(dx*dx+dz*dz)
end
local function bk()
if OF.util.asks(OF.markers,"ring")then return end
if not OF.util.asks(OF.markers,"place_ring")then return end
local at=place()
if at==nil then return end
OF.markers.place_ring(at,J,{
r=at.r,g=at.g,b=at.b,
distance=ad(),
})
end
local function aN()
return OF.gamemodes.role(0)==P
end
local function aU()
local entry=OF.util.asks(OF.modifiers,"BY_KEY")
and OF.modifiers.BY_KEY["floor"]or nil
if entry==nil or entry.levels==nil then return nil end
for index,step in ipairs(entry.levels)do
if step.class==SURFACE_CLASS_NOT_SLIPPERY then return index end
end
return nil
end
OF.gm_line_grip_step=aU
local function a3(step)
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"set_round_level")then return false end
return OF.modifiers.set_round_level("floor",step)==true
end
local function ba()
local step=aU()
if step==nil then return false end
local was=OF.util.asks(OF.modifiers,"level")
and OF.modifiers.level("floor")or 0
if not a3(step)then return false end
aE=was
return true
end
local function aL()
if aE==nil then return end
local was=aE
aE=nil
if not OF.util.is_host()then return end
a3(was)
end
local bl=8
local function ao(az)
if type(az)~="number"then return nil end
if az%bl~=TERRAIN_SLIDE then return nil end
return az-TERRAIN_SLIDE+TERRAIN_STONE
end
OF.gm_line_walkable_terrain=ao
local function bb()
local m=gMarioStates[0]
local bR=gNetworkPlayers[0]
if m==nil or m.area==nil or bR==nil then return end
if type(m.area.terrainType)~="number"then return end
local at=ay()
if at==nil then return end
if bR.currLevelNum~=at.level or bR.currAreaIndex~=at.area then return end
local bt=ao(m.area.terrainType)
if bt==nil then return end
ae=m.area.terrainType
ag,ai=bR.currLevelNum,bR.currAreaIndex
m.area.terrainType=bt
end
local function aS()
if ae==nil then return end
local was=ae
local level,area=ag,ai
ae,ag,ai=nil,nil,nil
local m=gMarioStates[0]
local b3=gNetworkPlayers[0]
if m==nil or m.area==nil or b3==nil then return end
if b3.currLevelNum~=level or b3.currAreaIndex~=area then return end
m.area.terrainType=was
end
OF.gamemodes.hook("line",HOOK_ON_LEVEL_INIT,function()
ae,ag,ai=nil,nil,nil
end)
local bu={pickups=true,cannons=true}
local function a4()
local keys={}
for _,bF in ipairs(OF.util.asks(OF.arena,"OPTIONS")
and OF.arena.OPTIONS or{})do
if not bu[bF.key]then table.insert(keys,bF.key)end
end
return keys
end
OF.gm_line_sweep_keys=a4
local aG=false
local function aX()
if not OF.util.is_host()then return end
if not OF.util.asks(OF.arena,"arm")then return end
if gGlobalSyncTable.ofArenaClear==true then return end
OF.arena.arm(true,a4(),nil)
aG=true
end
local function aH()
if not OF.util.is_host()then return end
if not aG then return end
aG=false
if OF.util.asks(OF.arena,"close")then OF.arena.close()end
end
local mode={
key="line",
contract={
syncKeys={"ofM_LineLight"},
late="watch",
death="engine",
leaves=function(i,_)
if type(OF.gm_line_leaves)=="function"then OF.gm_line_leaves(i)end
end,
endStats={"Time"},
controls={},
rules="Move on green, freeze on red - moving on red costs you. Reach the flag: first across wins, the round ends once enough runners are home.",
},
name="Red Light, Green Light",
blurb="run on green, freeze on red, first to the line wins",
how="Green light, a moment of amber, then red.\n"
.."Move on green. What moving on red costs is set below.\n"
.."You start on the pad and run at the flag.\n"
.."The floor grips for the round - slopes are walkable.\n"
.."The course is cleared - nothing in it walks into you.\n"
.."First across wins; everybody still in gets home.\n"
.."On the clock, whoever got closest.",
minPlayers=2,
maps="surveyed",
saysOut=true,
room={rules={cannons=0}},
surveyKeys={"lineStart","lineFinish"},
hidesStars=true,
music=SEQ_LEVEL_SLIDE,
defaultLimit=180,
resultsBy="survival",
teams=false,
target={name="runners home",
asks="Runners home",
shownIf=function()return false end,
default=al,
min=1,max=aV,step=1},
outWord="MOVED",
out_cause=function()return aW end,
roleBanner=false,
options={
{key="ends",name="Round ends when",
help="how many runners must get home",
choices={
{key="half",name="half are home",
help="half the runners across the line"},
{key="first",name="the first is home",
help="a race: first across ends it"},
{key="all",name="everybody is home",
help="until the last runner, however long"},
}},
{key="red",name="Moving on red",
help="what moving on red costs you",
choices={
{key="out",name="you are out",
help="one mistake and you watch the rest of the round"},
{key="back",name="back to the start",
help="nobody is ever out; everybody is still running"},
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
local a5={id="line",label="the line",tone={120,255,140},
priority=90,compass="offscreen",ring={radius=J}}
local bx={a5}
function mode.targets(bS)
local _=bS
local bT=place()
if bT==nil then return nil end
a5.pos=bT
return bx
end
mode.target.auto=function(n)
local bU=OF.gamemodes.option_now("ends")or"half"
if bU=="first"then return 1 end
if bU=="all"then return O end
return math.max(1,math.ceil(n/2))
end
function mode.setup(players,aQ)
OF.util.publish("ofM_LineLight",R)
OF.util.publish(aC,OF.gamemodes.auto_target(mode,players,
{target=(aQ~=nil and aQ.target)or al,
targetNamed=aQ~=nil and aQ.targetNamed}))
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,P)
end
ba()
if OF.util.asks(OF.rules,"lend")then
OF.rules.lend("interactions",mode.key,PLAYER_INTERACTIONS_NONE)
end
end
function mode.pin()
local m=gMarioStates[0]
local np=gNetworkPlayers[0]
if m==nil or np==nil then return end
am={}
local here={level=np.currLevelNum,area=np.currAreaIndex}
local finish=OF.gamemodes.surveyed(here,"lineFinish",true)
if finish~=nil and here.level==LEVEL_WF and here.area==1
and(tonumber(np.currActNum)or 1)>=2 then
finish=OF.gamemodes.surveyed(here,"floodGoalTower",true)or finish
end
local at=finish or{x=m.pos.x,y=m.pos.y,z=m.pos.z}
OF.util.publish("ofM_HillX",at.x)
OF.util.publish("ofM_HillY",at.y)
OF.util.publish("ofM_HillZ",at.z)
OF.util.publish("ofM_HillLevel",np.currLevelNum)
OF.util.publish("ofM_HillArea",np.currAreaIndex)
aX()
end
function mode.side_place(b4)
if b4~=nil then return nil end
local bV=gNetworkPlayers[0]
if bV==nil then return nil end
local here={level=bV.currLevelNum,area=bV.currAreaIndex}
local at=OF.gamemodes.surveyed(here,"lineStart")
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,
level=bV.currLevelNum,area=bV.currAreaIndex}
end
function mode.late_join(b0)
return P
end
function mode.on_start()
U=math.floor(bh*30)
aP,a1=nil,nil
N=0
br=nil
aD=false
X=false
aa=nil
T=nil
am={}
G=nil
local m=gMarioStates[0]
local b1=gNetworkPlayers[0]
if m~=nil and m.pos~=nil then
G={x=m.pos.x,y=m.pos.y,z=m.pos.z,
angle=m.faceAngle~=nil and m.faceAngle.y or nil,
level=b1~=nil and b1.currLevelNum or nil,
area=b1~=nil and b1.currAreaIndex or nil}
end
aW=nil
end
function mode.cleanup()
OF.gm_line_leaves_reset()
aP,a1=nil,nil
N=0
br=nil
aD=false
X=false
aa=nil
T=nil
am={}
G=nil
if OF.util.asks(OF.modifiers,"clear_dark")then OF.modifiers.clear_dark()end
aL()
aS()
if OF.util.asks(OF.rules,"give_back")then
OF.rules.give_back("interactions",mode.key)
end
aH()
if OF.util.is_host()then
OF.util.publish("ofM_HillLevel",nil)
OF.util.publish("ofM_HillArea",nil)
OF.util.publish("ofM_HillX",nil)
OF.util.publish("ofM_HillY",nil)
OF.util.publish("ofM_HillZ",nil)
OF.util.publish(aC,nil)
OF.util.publish("ofM_LineLight",nil)
end
end
local ak={
[av]={200,70,70},
[ab]={210,170,90},
[R]={120,200,120},
}
local function bL(value)
if not OF.util.asks(OF.modifiers,"set_lighting")then return end
local a6=ak[value]
if a6==nil then return end
OF.modifiers.set_lighting(a6[1],a6[2],a6[3])
end
local function bK(value)
if value==R then
return OF.gamemodes.round_sound(OF.sounds.GO)
elseif value==ab then
return OF.gamemodes.round_sound(OF.sounds.COUNT)
end
return OF.gamemodes.cue("hazard",nil,"linered")
end
hook_on_sync_table_change(gGlobalSyncTable,"ofM_LineLight",0,function(tag,bW,a7)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofM_LineLight")then
return
end
if a7==bW then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="line"then return end
if ak[a7]==nil then return end
bL(a7)
bK(a7)
end)
local function bi(reason)
if G==nil then return false end
local here=gNetworkPlayers[0]
if here==nil or G.level~=here.currLevelNum or G.area~=here.currAreaIndex then
return false
end
if not OF.util.asks(OF.net,"snap_to")then return false end
OF.net.snap_to(G.x,G.y,G.z,G.angle)
OF.util.camera_behind_soon()
X=false
aP,a1=nil,nil
N=0
OF.gamemodes.cue("bad",nil,"lineback")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("MOVED"),reason,{quiet=true})
end
return true
end
local function bX(reason)
if not aN()then return end
if OF.gamemodes.option_is("red","back")then
if bi(OF.lang.t("Back to the start"))then
return
end
end
OF.gamemodes.set_role(0,bp)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.set_ghost(true)
aW=OF.lang.t(reason)
end
function mode.update()
local ap=ay()
if ap~=nil then
if T==nil
or T.x~=ap.x or T.y~=ap.y
or T.z~=ap.z
or T.level~=ap.level or T.area~=ap.area then
T=ap
X=false
aa=nil
end
local bY,m=gNetworkPlayers[0],gMarioStates[0]
if bY~=nil and m~=nil and m.pos~=nil and bY.currLevelNum==ap.level
and bY.currAreaIndex==ap.area
and(G==nil or G.level~=ap.level or G.area~=ap.area)then
G={x=m.pos.x,y=m.pos.y,z=m.pos.z,
angle=m.faceAngle~=nil and m.faceAngle.y or nil,
level=bY.currLevelNum,area=bY.currAreaIndex}
end
end
local want=ak[light()]
local bn=OF.modifiers~=nil and OF.modifiers.lightingNow or nil
if want~=nil and(bn==nil or bn[1]~=want[1]or bn[2]~=want[2]
or bn[3]~=want[3])then
bL(light())
end
if not aN()then return end
local m=gMarioStates[0]
if m==nil then return end
local value=light()
local aI=ad()
if aI~=nil and aI>=J then X=true end
if not aD and X and aI~=nil and aI<J then
aD=true
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.util.publish_row(0,"ofScore",1)
OF.gamemodes.set_role(0,aj)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("HOME"),nil,{quiet=true})
end
return
end
local bz=0
if aP~=nil then
local dx,dz=m.pos.x-aP,m.pos.z-a1
bz=math.sqrt(dx*dx+dz*dz)
end
aP,a1=m.pos.x,m.pos.z
if value~=av then
N=0
return
end
if bz<=a_ then
N=math.max(0,N-1)
return
end
if mode.carried(m)then
N=0
return
end
N=N+1
if N>=bq then
N=0
bX("You moved on red")
end
end
function mode.carried(m)
if m==nil or m.marioObj==nil or m.marioObj.platform==nil then return false end
return(m.intendedMag or 0)<=0
end
local function bZ(a8,bB)
local b5=bB-a8
return math.floor((a8+math.random()*b5)*30)
end
local aT=1/3
local function aJ()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(aj))do
local row=gPlayerSyncTable[entry.localIndex]
local at=(row~=nil and type(row.ofGmTime)=="number")
and row.ofGmTime or math.huge
if entry.np~=nil then
table.insert(list,{
localIndex=entry.localIndex,
name=entry.np.name,
at=at,
})
end
end
table.sort(list,function(a,b)
if a.at~=b.at then return a.at<b.at end
return a.name<b.name
end)
local bd,a9=nil,1
for index,row in ipairs(list)do
if bd~=nil and row.at<math.huge
and row.at-bd<=aT then
row.place=a9
else
row.place,a9,bd=index,index,row.at
end
end
local bf={}
for _,row in ipairs(list)do
bf[row.place]=(bf[row.place]or 0)+1
end
for _,row in ipairs(list)do row.shared=bf[row.place]>1 end
return list
end
local function bg()
local names={}
for _,row in ipairs(aJ())do
if row.place~=1 then break end
table.insert(names,row.name)
end
return names
end
local function bG(place,shared,total)
if place==nil or total==nil or total<2 then
return OF.lang.t("You are home")
end
if not OF.util.asks(OF.stats,"ordinal")then
return OF.lang.t("You are home")
end
if shared then
return OF.lang.fill("You are home - joint @",OF.stats.ordinal(place))
end
return OF.lang.fill("You are home - @",OF.stats.ordinal(place))
end
OF.gm_line_home_line=bG
local function aO(names)
if#names==0 then return nil,nil end
if#names==1 then return names[1],names[1]end
return{names=names},OF.util.list_of(names)
end
OF.gm_line_winner_of=aO
OF.gm_line_home_order=aJ
OF.gm_line_leaders=bg
function mode.host_update()
local at=ay()
for _,entry in ipairs(OF.gamemodes.with_role(P))do
if at~=nil then
local away=OF.gamemodes.distance_to_place(at,entry.localIndex)
if away~=nil and away>=J then
am[entry.localIndex]=true
end
end
end
local b_=OF.gamemodes.with_role(aj)
local out=aM()
local over=OF.gamemodes.race_over(#b_,#out,bj())
if not over then OF.gm_line_overAt=nil end
if over and OF.gm_line_overAt==nil then OF.gm_line_overAt=OF.gamemodes.since_start()end
if over and OF.gamemodes.since_start()-OF.gm_line_overAt>=OF.gamemodes.CONTEST_REWIND then
OF.gm_line_overAt=nil
local who,b6=aO(bg())
if who~=nil then
OF.gamemodes.finish("@ won.",who,b6)
return
end
end
if#out==0 and#b_==0 then
if#OF.gamemodes.with_role(P,true)==0 then
OF.gamemodes.finish("Everybody moved. Nobody won.")
else
OF.gamemodes.finish("Nobody was left to reach it.")
end
return
end
U=U-1
if U>0 then return end
local value=light()
if value==R then
OF.util.publish("ofM_LineLight",ab)
U=math.floor(a0*30)
elseif value==ab then
OF.util.publish("ofM_LineLight",av)
U=bZ(bO,bP)
else
OF.util.publish("ofM_LineLight",R)
U=bZ(bh,bE)
end
end
function mode.terms()
local back=OF.gamemodes.option_showing("line","red")=="back"
local wanted=ah()
if aw()then
if back then
return OF.lang.t("everybody home - red sends you back")
end
return OF.lang.t("everybody home - move on red, you are out")
end
if wanted>1 then
if back then
return OF.lang.fill("@ have to get home - red sends you back",
tostring(wanted))
end
return OF.lang.fill("@ have to get home - move on red, you are out",
tostring(wanted))
end
if back then
return OF.lang.t("first across the line - red sends you back")
end
return OF.lang.t("first across the line - move on red, you are out")
end
function mode.on_timeout()
local who,b7=aO(bg())
if who~=nil then
OF.gamemodes.finish("@ won.",who,b7)
return
end
local at=ay()
local aK,aq=nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(P))do
local b8=entry.np
if b8~=nil and at~=nil and am[entry.localIndex]then
local aY=OF.gamemodes.distance_to_place(at,entry.localIndex)
if aY~=nil
and(aq==nil or aY<aq)then
aq=aY
aK=b8.name
end
end
end
if aK~=nil then
OF.gamemodes.finish("@ won - closest to the line.",aK,aK)
elseif#OF.gamemodes.with_role(P)==0 then
OF.gamemodes.finish("Nobody was left to reach it.")
else
OF.gamemodes.finish("Nobody got away from the line.")
end
end
local bC={
[av]={word="Freeze!",tone="bad"},
[ab]={word="Turning",tone="warn"},
[R]={word="Run!",tone="good"},
}
mode.LIGHT_WORDS=bC
local aA=6
function mode.edge_tint(bD)
if not OF.util.asks(OF.hud,"rect")or not OF.util.asks(OF.hud,"screen")then return false end
local sw,sh=OF.hud.screen()
local bo=math.floor(255*0.35)
OF.hud.rect(0,0,sw,aA,bD,bo)
OF.hud.rect(0,sh-aA,sw,aA,bD,bo)
OF.hud.rect(0,aA,aA,sh-aA*2,bD,bo)
OF.hud.rect(sw-aA,aA,aA,sh-aA*2,bD,bo)
return true
end
function mode.run_share(bw)
if bw==nil or aa==nil or aa<=J then return nil end
local done=1-math.max(0,bw-J)/(aa-J)
return math.max(0,math.min(1,done))
end
function mode.hud()
bk()
local bM=bC[light()]or bC[R]
mode.edge_tint(bM.tone)
local bN=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if OF.gamemodes.role(0)==bp then
OF.gamemodes.out_banner()
return
end
if OF.gamemodes.role(0)==aj then
local place=nil
for _,row in ipairs(aJ())do
if row.localIndex==0 then place=row.place end
end
local bH=nil
if place~=nil and OF.util.asks(OF.stats,"ordinal")then bH=OF.stats.ordinal(place)end
bN("home",OF.lang.t("Home"),{prio=50,tone="good",figure=bH})
return
end
local share=nil
if aN()and X then
local aZ=ad()
if aZ~=nil then
bI(aZ)
share=mode.run_share(aZ)
end
end
bN("light",OF.lang.t(bM.word),{prio=50,tone=bM.tone,colour=true,
urgent=bM.tone=="bad",meter=share})
end
function mode.scenery()
bb()
aR()
a2()
end
function mode.started_at()return G end
mode.sent_back=bi
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
