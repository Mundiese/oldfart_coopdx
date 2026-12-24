OF=OF or{}
local T="on the hunt"
local aj={ordinary=550,tight=300,wide=900,huge=1400}
local am="ordinary"
local bH={wide=true,huge=true}
local function bI()
local pick=OF.gamemodes.option_now("size")or am
if bH[pick]and not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
pick=am
end
return aj[pick]or aj[am]
end
local aI={stays=false,closes=true}
local ax="stays"
local aS={stays=false,moves=true}
local aJ="stays"
local function aC()
local b0=aS[OF.gamemodes.option_now("moves")or aJ]
if b0==nil then return aS[aJ]end
return b0
end
local J=60
local aP=3
local function a9()
local bq=OF.gamemodes.elapsed()
if type(bq)~="number"or bq<0 then bq=0 end
return math.floor(bq/J)%3+1
end
local function aQ()
local text=gGlobalSyncTable.ofM_HillPts
if type(text)~="string"or text==""then return nil end
local list=OF.gamemodes.unpack_points(text)
if list[3]==nil then return nil end
return list
end
local bb={900,700,500,350}
local bk=700
local function bl(x,z,from)
local found=OF.util.optional("find_floor_height",nil,x,from+400,z)
if type(found)~="number"then return nil end
if math.abs(found-from)>bk then return nil end
return found
end
local function bM(cx,cy,cz,bW,cd)
local turn=math.random()*2*math.pi
local list={}
for step=1,2 do
local bX=turn+(step-1)*math.pi
local x=cx+math.cos(bX)*bW
local z=cz+math.sin(bX)*bW
local y=cy
if cd then
y=bl(x,z,cy)
if y==nil then return nil end
end
list[step]={x=x,y=y,z=z}
end
return list
end
local function ai(aK,aL,aM,here)
local own=OF.gamemodes.surveyed_list(here,"hillPts")
if own~=nil and#own>=3 then
return OF.gamemodes.pack_points({own[1],own[2],own[3]})
end
local surveyed=OF.gamemodes.surveyed_list(here,"points",3)
if surveyed~=nil and#surveyed>=3 then
local cf={}
for i=1,3 do cf[i]=surveyed[i]end
return OF.gamemodes.pack_points(cf)
end
local list={{x=aK,y=aL,z=aM}}
local chosen=nil
for _,ce in ipairs(bb)do
chosen=bM(aK,aL,aM,ce,true)
if chosen~=nil then break end
end
if chosen==nil then
chosen={{x=aK,y=aL,z=aM},{x=aK,y=aL,z=aM}}
end
list[2]=chosen[1]
list[3]=chosen[2]
return OF.gamemodes.pack_points(list)
end
local aD=aj.tight
local function bn()
local b1=aI[OF.gamemodes.option_now("shrink")or ax]
if b1==nil then return aI[ax]end
return b1
end
local function a3()
local whole=OF.gamemodes.round_seconds(300)
if type(whole)~="number"or whole<=0 then return 0 end
local br=OF.gamemodes.elapsed()
if type(br)~="number"or br<=0 then return 0 end
if br>=whole then return 1 end
return br/whole
end
local function P()
local size=bI()
if not bn()then return size end
return aD+(size-aD)*(1-a3())
end
OF.gm_koth_hill_floor=function()return aD,aj end
OF.gm_koth_hill_radius=P
local ay=45
local bo=300
local bN=700
local a4=500
local a5=-10000
local function ag()
local value=gGlobalSyncTable.ofM_HillTarget
if type(value)~="number"or value<=0 then return ay end
return value
end
local a6={frame=nil}
local function az()a6.frame=nil end
local aw=0
local aq=false
local U=false
local X=false
local aN=0
local R=nil
local O=nil
local ao=nil
local function ba()
local x,y,z=gGlobalSyncTable.ofM_HillX or 0,gGlobalSyncTable.ofM_HillY or 0,
gGlobalSyncTable.ofM_HillZ or 0
if aC()then
local cg=aQ()
if cg~=nil then
local at=cg[a9()]
if at~=nil then x,y,z=at.x,at.y,at.z end
end
end
return{
x=x,y=y,z=z,
level=gGlobalSyncTable.ofM_HillLevel or 0,
area=gGlobalSyncTable.ofM_HillArea or 1,
height=bN,
}
end
local function N()
if gGlobalSyncTable.ofM_HillX==nil then return nil end
return ba()
end
local ah=nil
local function aT()
local bJ=nil
if ah~=nil and OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local _,_,ci=ah()
bJ=ci
end
OF.gamemodes.mark_flag("hill",N(),nil,bJ or"neutral")
end
local function place()
local bO=N()
if not OF.gamemodes.in_place_room(bO)then return nil end
bO.label="the hill"
return bO
end
local function G(aU,at)
local b2=at or N()
local bd=OF.gamemodes.distance_to_place(b2,aU)
if bd==nil or bd>=P()then return false end
local m=gMarioStates[aU or 0]
if m==nil then return false end
if OF.util.on_planet()then return true end
local floor=tonumber(m.floorHeight)
if floor==nil then return false end
return math.abs(floor-(b2.y or 0))<=bo
end
local function aR(bs)
local s=gPlayerSyncTable[bs]
return OF.util.row_score(s)
end
local mode={
target={auto=function(n,teams,cj)
if teams then return OF.util.clamp(OF.gamemodes.round_to(22*cj,15),60,180)end
return OF.util.clamp(OF.gamemodes.round_to(45+3*n,15),45,90)
end,
name="seconds on the hill",
asks="How many seconds on the hill win the round",
default=45,
min=15,max=180,step=15},
key="koth",
name="King of the Hill",
boardTitle="Hill time",
overtimeSub="Every second on the hill still counts",
blurb="hold the circle the longest",
blurbTeams="hold the circle - and stand in it to stop them holding it",
aims={[T]="Stand inside the circle and the seconds add up."},
how="A flag is planted and a circle drawn round it.\n"
.."Stand inside and the seconds add up.\n"
.."Everybody inside scores - shove the others out.\n"
.."A lone holder is marked - knock them out.\n"
.."First to the target wins; on the clock, the most.",
minPlayers=2,
pinsOnPlayers=false,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium","tower"},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_PVP}},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=240,
teams=true,
fourSides=true,
sideHomes=true,
spawnFlips=true,
scoreIsTime=true,
options={
{key="size",name="Hill size",
help="whether the circle is a scrum or a team fight",
choices={
{key="ordinary",name="normal",
help="three or four fit and the rest are pushing"},
{key="tight",name="small",
help="barely space for two; holding it is a fight"},
{key="wide",name="large",
help="sides only: half a lobby fits; without sides, normal"},
{key="huge",name="huge",
help="sides only: the circle is the arena; without sides, normal"},
}},
{key="shrink",name="Hill closes in",
help="whether the circle stays the size it started",
choices={
{key="stays",name="no",
help="one circle, the same size from first to last"},
{key="closes",name="yes",
help="the circle comes in to a scrum by the end"},
}},
{key="moves",name="Hill moves",
help="whether the circle stays put or relocates on a timer",
choices={
{key="stays",name="no",
help="one hill, planted once, for the whole round"},
{key="moves",name="every minute",
help="the hill relocates on a timer, with three seconds' warning"},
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
mode.presets={
{key="classic",name="Classic",help="the usual hill",sets={}},
{key="laststand",name="Last Stand",help="with sides: a huge hill that closes in",
sets={size="huge",shrink="closes"}},
}
function mode.terms()
local seconds=tostring(math.floor(ag()))
local base
if OF.gamemodes.option_showing(mode.key,"shrink")=="closes"then
base=OF.lang.fill("first to @s on a hill that closes in",seconds)
else
base=OF.lang.fill("first to @s on the hill",seconds)
end
if OF.gamemodes.option_showing(mode.key,"moves")=="moves"then
base=base.." - moves every minute"
end
return base
end
function mode.setup(players,aO)
if aO~=nil then aO.target=OF.gamemodes.auto_target(mode,players,aO)end
OF.util.publish("ofM_HillTarget",aO.target or ay)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,T)
end
end
mode.RING_MARGIN=150
function mode.musterRadius()
return P()+mode.RING_MARGIN
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local bP,bQ,count=0,0,0
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.with_role(T)))do
local ck=gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]
if ck~=nil and m~=nil and m.pos~=nil
and ck.currLevelNum==here.level
and ck.currAreaIndex==here.area then
bP=bP+m.pos.x
bQ=bQ+m.pos.z
count=count+1
end
end
local ak,aA,al=here.x,here.y,here.z
if count>0 then
ak=bP/count
al=bQ/count
end
if OF.gamemodes.side_homes_on(mode)then
local hx,hz,aV=0,0,0
for _,cl in ipairs(OF.teams.LIST)do
local bR=OF.gamemodes.side_home(cl.key,mode)
if bR~=nil then hx,hz,aV=hx+bR.x,hz+bR.z,aV+1 end
end
if aV==#OF.teams.LIST then ak,al=hx/aV,hz/aV end
end
local under=OF.util.optional("find_floor_height",nil,
ak,aA+a4,al)
if type(under)=="number"and under>a5 then
aA=under
end
local surveyed=OF.gamemodes.surveyed(here,"hill",true)
if surveyed~=nil then
ak,aA,al=surveyed.x,surveyed.y,surveyed.z
end
OF.util.publish("ofM_HillX",ak)
OF.util.publish("ofM_HillY",aA)
OF.util.publish("ofM_HillZ",al)
OF.util.publish("ofM_HillLevel",here.level)
OF.util.publish("ofM_HillArea",here.area)
if aC()then
OF.util.publish("ofM_HillPts",
ai(ak,aA,al,here))
else
OF.util.publish("ofM_HillPts",nil)
end
end
mode.leadPin={keys={"ofM_HillX","ofM_HillY","ofM_HillZ","ofM_HillLevel",
"ofM_HillArea","ofM_HillPts"}}
mode.rejoin_role=T
function mode.death_place(from)
if not OF.teams.in_play()then return nil end
return OF.gamemodes.team_respawn(OF.teams.of(0),from,mode)
end
function mode.on_start()
aw=0
aq=false
U=false
X=false
aN=0
R=nil
O=nil
ao=nil
az()
end
function mode.cleanup()
aw=0
aq=false
U=false
X=false
aN=0
ao=nil
az()
if OF.util.is_host()then
OF.util.publish("ofM_HillTarget",nil)
OF.util.publish("ofM_HillLevel",nil)
OF.util.publish("ofM_HillArea",nil)
OF.util.publish("ofM_HillX",nil)
OF.util.publish("ofM_HillY",nil)
OF.util.publish("ofM_HillZ",nil)
OF.util.publish("ofM_HillPts",nil)
end
R=nil
O=nil
end
local function a7()
local counts={any=0,list={}}
for _,cm in ipairs(OF.teams.LIST)do counts[cm.key]=0 end
local b3=N()
if b3==nil then return counts end
for _,entry in ipairs(OF.gamemodes.with_role(T))do
if OF.gamemodes.can_play(entry.localIndex)then
if G(entry.localIndex,b3)then
counts.any=counts.any+1
table.insert(counts.list,entry.localIndex)
local bS=OF.teams.of(entry.localIndex)
if counts[bS]~=nil then counts[bS]=counts[bS]+1 end
end
end
end
return counts
end
local function aa()
local counts=a7()
if not OF.teams.in_play()then
return counts,false,nil
end
local inside,bK=0,nil
for _,b4 in ipairs(OF.teams.LIST)do
if(counts[b4.key]or 0)>0 then inside,bK=inside+1,b4.key end
end
if inside~=1 then return counts,false,nil end
return counts,false,bK
end
mode.hill_state=aa
mode.moving_hill_points=ai
ah=function()return mode.hill_state()end
local a8={r=255,g=230,b=120}
local function snapshot(counts,aE,bt)
local frame=OF.util.optional("get_global_timer",0)or 0
if a6.frame==frame and a6.value~=nil then return a6.value end
if counts==nil then counts,aE,bt=aa()end
local value={aim=nil,targets={},contested=aE}
local teams=OF.teams.in_play()
local mine=OF.teams.of(0)
local me=gMarioStates[0]
local aB={}
if teams then
if bt~=nil then
for _,index in ipairs(counts.list)do
if OF.teams.of(index)==bt then table.insert(aB,index)end
end
end
elseif counts.any==1 then
aB[1]=counts.list[1]
end
if#aB>0 and not(teams and bt==mine)and aB[1]~=0 then
local best,bu=nil,nil
for _,index in ipairs(aB)do
local m=gMarioStates[index]
if m~=nil and m.pos~=nil and me~=nil and me.pos~=nil then
local d=OF.util.place_gap(m.pos.x,m.pos.y,m.pos.z,me.pos.x,me.pos.y,me.pos.z)^2
if bu==nil or d<bu then best,bu=index,d end
end
end
value.aim=best
end
if aE and G(0)then
for _,index in ipairs(counts.list)do
if index~=0 and(not teams or OF.teams.of(index)~=mine)then
table.insert(value.targets,index)
end
end
end
a6.frame,a6.value=frame,value
return value
end
local function ad(bw)
if OF.teams.in_play()then
local bx=OF.teams.find(OF.teams.of(bw))
if bx~=nil then return bx.r,bx.g,bx.b end
end
local t=OF.hud~=nil and OF.hud.C~=nil and OF.hud.C.target or{255,210,60}
return t[1],t[2],t[3]
end
local function bp(bz)
local cr=gNetworkPlayers[bz]
return OF.util.short_name(cr~=nil and cr.name or"?",14)
end
local ae={id="hill",label="the hill",priority=90,
compass="offscreen",ring={radius=0}}
local ab={}
local aH={}
function mode.free_tone()
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()and type(OF.teams.LIST)=="table"then
for _,cn in ipairs(OF.teams.LIST)do
if cn.key=="yellow"then return"neutral"end
end
end
return"target"
end
function mode.targets(b5)
local _=b5
for i=#ab,1,-1 do ab[i]=nil end
local b6=place()
if b6==nil then return nil end
local counts,aW,bf=aa()
local bT=mode.free_tone()
local bA=bf~=nil and OF.teams.find(bf)or nil
if bA~=nil then
bT={bA.r,bA.g,bA.b}
elseif counts.any==1 and counts.list[1]~=nil then
local r,g,b=ad(counts.list[1])
bT={r,g,b}
end
ae.pos=b6
ae.tone=bT
ae.ring.radius=P()
ae.contested=aW==true
ab[1]=ae
local bg=snapshot(counts,aW,bf)
local aX={}
if bg.aim~=nil then aX[1]=bg.aim end
for _,index in ipairs(bg.targets)do aX[#aX+1]=index end
for n,index in ipairs(aX)do
local t=aH[n]or{}
aH[n]=t
local r,g,b=ad(index)
t.id="holder:"..tostring(index)
t.player=index
t.label=bp(index)
t.tone={r,g,b}
t.priority=(index==bg.aim)and 75 or 65
t.compass="offscreen"
t.overhead=index==bg.aim
ab[#ab+1]=t
end
return ab
end
function mode.update()
local inside=G(0)
if inside~=aq then
aq=inside
if inside then
OF.gamemodes.cue("good")
end
end
if not inside then
U=false
X=false
return
end
do
local _,bB,b7=aa()
local _=b7
U=bB==true
if U and not X then
OF.gamemodes.cue("hazard")
end
X=U
if U then return end
end
mode.adopt_score()
aw=aw+1
if aw%30==0 then
OF.util.publish_row(0,"ofScore",math.floor(aw/30))
end
end
function mode.rejoin_fresh()
aw=0
end
function mode.adopt_score()
local had=math.floor(tonumber(aR(0))or 0)
if had>aw//30 then aw=had*30+aw%30 end
end
function mode.host_update()
local target=ag()
if OF.teams.in_play()then
for _,co in ipairs(OF.teams.LIST)do
if OF.teams.score(co.key)>=target then
local b8=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(b8))
return
end
end
return
end
for _,entry in ipairs(OF.gamemodes.with_role(T))do
if aR(entry.localIndex)>=target then
OF.gamemodes.finish("@ won the hill.",entry.np.name,entry.np.name)
return
end
end
end
function mode.on_timeout()
if OF.teams.in_play()then
local b9=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(b9))
return
end
local av,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(T),
function(entry)return aR(entry.localIndex)end,
false,
function(entry)
return G(entry.localIndex)and 1 or 0
end)
if av==nil or av<=0 then
OF.gamemodes.finish("Nobody held the hill.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ each.",nil,av)
else
OF.gamemodes.finish("@ wins with @ seconds.",names[1],names[1],av)
end
end
mode.FILL_BANDS,mode.FILL_SEGMENTS=3,28
function mode.fill_colour(counts,aY,bh)
if counts==nil then counts,aY,bh=aa()end
if aY then return nil end
local bC=bh~=nil and OF.teams.find(bh)or nil
if bC~=nil then return bC.r,bC.g,bC.b end
if counts.any~=1 or counts.list[1]==nil then return nil end
local np=gNetworkPlayers[counts.list[1]]
if np~=nil and type(network_player_get_override_palette_color_channel)=="function"and CAP~=nil then
return network_player_get_override_palette_color_channel(np,CAP,0),
network_player_get_override_palette_color_channel(np,CAP,1),
network_player_get_override_palette_color_channel(np,CAP,2)
end
return ad(counts.list[1])
end
function mode.draw_fill(bD,counts,bE,ca)
if bD==nil then return 0 end
local r,g,b=mode.fill_colour(counts,bE,ca)
if r==nil then return 0 end
local bL=P()
local cb=0.8+0.2*math.sin(aN*0.08)
local drawn=0
local band=bL/mode.FILL_BANDS
local M=OF.markers
for k=1,mode.FILL_BANDS do
local ch=bL-band*(k-0.5)
local at={x=bD.x,y=bD.y+2,z=bD.z}
local cp={r,g,b}
local bY=math.floor(90*cb)
if M~=nil and type(M.ring)=="function"then
M.ring("kothfill"..k,at,ch,cp,{alpha=bY,width=band*1.05,segments=mode.FILL_SEGMENTS})
else
OF.util.zone_ring(at,ch,mode.FILL_SEGMENTS,6,r,g,b,bY)
end
drawn=drawn+1
end
return drawn
end
function mode.hud()
aN=aN+1
local counts,aF,ap=aa()
if OF.gamemodes.in_place_room(N())then mode.draw_fill(N(),counts,aF,ap)end
local here=OF.gamemodes.in_place_room(N())
if here then
local bU=OF.util.gold()
local aZ,a_,a0=bU.r,bU.g,bU.b
local size,bZ=3,200
if aF then
aZ,a_,a0=a8.r,a8.g,a8.b
size=5
bZ=170+math.floor(70*(0.5+0.5*math.sin(aN*0.12)))
else
local bF=ap~=nil and OF.teams.find(ap)or nil
if bF~=nil then
aZ,a_,a0=bF.r,bF.g,bF.b
size=4
elseif counts.any>0 then
local who=counts.list[1]
if counts.any==1 and who~=nil then
aZ,a_,a0=ad(who)
else
aZ,a_,a0=140,255,160
end
size=4
end
end
if not OF.util.asks(OF.markers,"ring")then
OF.util.zone_ring(N(),P(),40,size,
aZ,a_,a0,bZ,"edge")
end
end
local a1=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local b_=G(0)
local mine=OF.teams.of(0)
if b_ and aF then
a1("contested",OF.lang.t("Contested"),{prio=70,tone="warn",urgent=true})
elseif b_ and(ap==nil or ap==mine)then
a1("on",OF.lang.t("On the hill"),{prio=50,tone="good"})
elseif not OF.teams.in_play()and counts.any==1 and counts.list[1]~=0 then
a1("holder",OF.lang.fill("@ holds it",OF.util.display_name(gNetworkPlayers[counts.list[1]]~=nil
and gNetworkPlayers[counts.list[1]].name or"?")),
{prio=60,tone="bad"})
elseif ap~=nil and ap~=mine then
a1("holder",OF.lang.t("They hold it"),{prio=60,tone="bad"})
end
if ao~=nil then
a1("moves",OF.lang.t("Hill moves"),{prio=75,tone="warn",figure=ao,
urgent=true})
end
end
function mode.note_move_in(seconds)ao=seconds end
function mode.moves_in()return ao end
local function a2()
if not aC()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if aQ()==nil then return end
local bG=OF.gamemodes.elapsed()
if type(bG)~="number"or bG<0 then bG=0 end
local aG=bG%J
local bi=a9()
if R==nil then
R=bi
return
end
ao=nil
if bi~=R then
R=bi
O=nil
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("HILL MOVED"),nil)
end
OF.gamemodes.cue("hazard")
elseif J-aG<=aP
and not((OF.gamemodes.time_left()or math.huge)<=J-aG)then
OF.gamemodes.tick_down(math.ceil(J-aG))
mode.note_move_in(math.ceil(J-aG))
if O~=bi then
O=bi
end
end
end
function mode.scenery()
aT()
a2()
end
mode.target_now=ag
function mode.harmless_hit(cq,bj)
if bj==nil or bj.playerIndex~=0 then return false end
if OF.gamemodes.current()~=mode then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
bj.hurtCounter=0
return true
end
OF.gamemodes.hook("koth",HOOK_ON_PVP_ATTACK,function(bV,cc)mode.harmless_hit(bV,cc)end)
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch whoever holds the circle")})
end
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.contract={
respawn="team",
syncKeys={"ofM_HillArea","ofM_HillLevel","ofM_HillPts","ofM_HillTarget","ofM_HillX",
"ofM_HillY","ofM_HillZ"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Stand inside the circle - every second inside counts. First to the target wins; on the clock, the most.",
}
OF.gamemodes.register(mode)
