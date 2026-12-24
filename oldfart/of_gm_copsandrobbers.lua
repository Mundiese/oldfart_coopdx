OF=OF or{}
local O="cop"
local G="robber"
local aq=250
local aW=250
local function ae()
local width=OF.markers~=nil and tonumber(OF.markers.RING_WIDTH)or 48
return aq+width/2
end
local aR=0
local a7=40
local aF={balanced=0.4,quarter=0.25,third=1/3,half=0.5}
local aS=2
local aG=10
local ay=aG*30
local aM,av="blue","red"
local function aH(total)
local bF=aF[OF.gamemodes.option_now("cops")]or aF.balanced
local n=math.floor(total*bF+0.5)
if total>=4 then n=math.max(n,aS)end
return math.max(1,math.min(total-1,n))
end
function OF.gm_copsandrobbers_cops_for(total)
return aH(total)
end
local function U()
return OF.gamemodes.option_now("release")=="pound"
end
local P=false
local N={}
local T=0
local R=0
local ao=nil
local aK=false
local X=nil
local aU={}
local aa=0
local ap={}
local ab=false
local a8=600
local mode={
key="copsandrobbers",
contract={
syncKeys={"ofM_CrCellAt"},
late="play",
afk=false,
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Cops tag robbers into the cell, a free robber at the cell sets them loose. Cops win with every robber locked up, robbers when the clock runs out.",
},
name="Cops and Robbers",
blurb="cops catch robbers with a touch - a free robber breaks them out",
how="A touch from a cop sends a robber to the cell.\n"
.."After ten seconds, a free robber at the cell frees you.\n"
.."Cops cannot open the cell themselves.\n"
.."Cops win once the cell holds every robber.\n"
.."Robbers win if the clock runs out first.\n"
.."How many cops, and how the cell opens, are dials.",
aims={
[O]="Tag robbers into the cell, and guard it - only you cannot open it.",
[G]="Stay free, or reach the cell to free everybody held in it.",
},
minPlayers=2,
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
openCourses=true,
roomsOut={
{level=LEVEL_RR,area=1},{level=LEVEL_BITDW,area=1},
{level=LEVEL_BITFS,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_LLL,area=1},{level=LEVEL_COTMC,area=1},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},
},
room={rules={interactions=PLAYER_INTERACTIONS_PVP}},
defaultLimit=180,
music=SEQ_LEVEL_KOOPA_ROAD,
teams=false,
sideNames={blue="Cops",red="Robbers"},
surveyOverrides={"cvrCell"},
catchers={[O]=true},
cheatsGiven=OF.gamemodes.water_rule("chase"),
caps={tiebreak=false},
options={
{key="cops",name="How many cops",
help="the share of the lobby dealt cops rather than robbers",
choices={
{key="balanced",name="two in five",
help="two against three at five, six against ten at sixteen"},
{key="quarter",name="a quarter",help="4 cops at 16"},
{key="third",name="a third",help="a smaller robber side, a shorter hunt"},
{key="half",name="half",help="an even split - the hardest the cell ever has it"},
}},
{key="release",name="How the cell opens",
help="what a free robber has to do at the cell to open it",
choices={
{key="touch",name="touch it",help="the simpler shape - reach it, and everybody is free"},
{key="pound",name="ground-pound it",
help="a free robber must ground-pound the cell"},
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
local al,ai
local aj="ofM_CrCellAt"
local bG="ofCrHeld"
function OF.gm_copsandrobbers_cell_from(place)
if place==nil then return nil end
local own=OF.gamemodes.surveyed(place,"cvrCell")
if type(own)=="table"and own.x~=nil then
return{x=own.x,y=own.y,z=own.z}
end
local points=OF.gamemodes.surveyed_list(place,"points",3)
if points==nil or points[1]==nil then return nil end
return points[1]
end
local function ad()
local text=gGlobalSyncTable[aj]
if type(text)~="string"or text==""then return nil end
local points,level,area=string.match(text,"^([^@]*)@(%d+)%.(%d+)$")
local list=OF.gamemodes.unpack_points(points or text)
local a_=list[1]
if a_~=nil and level~=nil then a_.level,a_.area=tonumber(level),tonumber(area)end
return a_
end
local function within(ag,aQ,bB)
if aQ==nil or not OF.gamemodes.in_place_room(aQ,ag)then return nil end
local bI=gNetworkPlayers[ag]
if bI==nil or(ag~=0 and not OF.gamemodes.seen_now(ag,bI))then return nil end
local bi=OF.gamemodes.judge_pos(ag)
if bi==nil or aQ==nil then return nil end
local dx,dz=bi.x-aQ.x,bi.z-aQ.z
local bs=math.sqrt(dx*dx+dz*dz)
if bs>=bB then return nil end
if math.abs(bi.y-aQ.y)>=aW then return nil end
return bs
end
local function J(a0)
local row=gPlayerSyncTable[a0]
return row~=nil and row.ofCrHeld==true
end
local function aI(role)
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(role))do
if OF.util.can_play(entry.localIndex)then table.insert(out,entry)end
end
return out
end
function mode.clock_for(total)
local bq=math.max(0,total-aH(total))
return OF.util.clamp(OF.gamemodes.round_to(90+18*bq,30),150,270)
end
function mode.setup(players,aY)
if aY==nil or tonumber(aY.limit)==nil then
OF.gamemodes.set_round_clock(mode.clock_for(#players))
end
local count=aH(#players)
local a9=OF.gamemodes.deal_it(players,count,false)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,
a9[entry.localIndex]and O or G)
OF.util.publish_row(entry.localIndex,"ofCrHeld",nil)
end
OF.teams.set_sides_on(true)
for _,entry in ipairs(players)do
OF.util.publish_row(entry.localIndex,"ofTeam",
a9[entry.localIndex]and aM or av)
end
end
function mode.pin()
P=false
local here=OF.gamemodes.here_place(0)
if here==nil then
P=true
OF.util.publish(aj,nil)
return
end
local bt=OF.gm_copsandrobbers_cell_from(here)
if bt==nil then
P=true
OF.util.publish(aj,nil)
return
end
local room=""
if type(here.level)=="number"and type(here.area)=="number"then
room=string.format("@%.0f.%.0f",here.level,here.area)
end
OF.util.publish(aj,OF.gamemodes.pack_points({bt})..room)
end
mode.leadPin={
keys=function()return{aj}end,
facts=function()
local bH={nocell=P and 1 or nil}
P=false
return bH
end,
take=function(f)P=f.nocell~=nil end,
}
function mode.side_place(bN)
local place=OF.gamemodes.round_place()
if place==nil then
local np=gNetworkPlayers[0]
if np==nil or not np.currAreaSyncValid then return nil end
place={level=np.currLevelNum,area=np.currAreaIndex}
end
local at=nil
if OF.gamemodes.role(0)==O then
at=ad()or OF.gm_copsandrobbers_cell_from(place)
else
local points=OF.gamemodes.surveyed_list(place,"points",3)
at=points~=nil and(points[2]or points[1])or nil
end
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,level=place.level,
area=place.area}
end
function mode.on_start()
aK=false
ap={}
ab=false
N={}
T=0
R=0
ao=nil
X=nil
aa=0
end
function mode.late_join(az)
OF.gamemodes.set_role(az,G)
OF.util.publish_row(az,"ofCrHeld",nil)
if OF.util.is_host()then
OF.util.publish_row(az,"ofTeam",av)
end
return G
end
function mode.caught_role(aP)
if OF.util.is_host()and aP~=nil then OF.util.publish_row(aP,"ofCrHeld",nil)end
return O
end
function mode.rejoin_side(bC)
return aM
end
function mode.scenery()end
local function aD()
local asked=0
local a1=0
for i=0,MAX_PLAYERS-1 do
local ba=OF.gamemodes.role(i)==G and OF.groups.same(i)
local bd=ba and J(i)
if ba and ap[i]and not bd then a1=a1+1 end
if bd and not ap[i]then
local m=gMarioStates[i]
OF.gamemodes.cue("out",m~=nil and m.marioObj or nil,"crcell"..i)
if i==0 then
OF.gamemodes.cue("bad")
elseif OF.gamemodes.catcher_of(i)==0 then
OF.gamemodes.cue("good")
end
asked=asked+1
end
ap[i]=bd
end
if a1>0 then
local mine=OF.gamemodes.role(0)
if mine==G then
OF.gamemodes.cue("good",nil,"crfree")
asked=asked+1
elseif mine==O then
OF.gamemodes.cue("bad",nil,"crfree")
asked=asked+1
end
end
if OF.gamemodes.role(0)==G and not J(0)then
local a2=false
for _,entry in ipairs(OF.gamemodes.with_role(O))do
local d=OF.gamemodes.distance(0,entry.localIndex)
if d~=nil and d<=a8 then a2=true break end
end
if a2 and not ab then
OF.gamemodes.cue("hazard")
asked=asked+1
end
ab=a2
else
ab=false
end
return asked
end
OF.gm_copsandrobbers_hear=aD
function OF.gm_copsandrobbers_held_for()return R end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
aD()
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
local aV=J(0)
local aN=ad()
ai()
if aV and not aK then
if aN~=nil and OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(aN.x,aN.y+a7,aN.z,nil)
OF.util.camera_behind_soon()
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("CAUGHT"),OF.lang.t("To the cell"))
end
end
aK=aV
local back=aV and OF.util.asks(OF.gamemodes,"seat_back")and OF.gamemodes.seat_back(0)or nil
if back~=nil and back~=ao then
ao=back
local bb=tonumber(string.match(back,"^held:(%d+)$"))
if bb~=nil then R=bb end
end
if aV then R=R+1 else R=0 end
if aV and aN~=nil then
OF.util.wall_in(gMarioStates[0],aN.x,aN.z,aq+aR)
end
end
mode.TAG_FAR=1000
function mode.on_tag(aw,ak)
if not OF.util.is_host()then return false end
if OF.gamemodes.current()~=mode then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if aw==nil or ak==nil or aw==ak then return false end
if OF.gamemodes.role(aw)~=O then return false end
if OF.gamemodes.role(ak)~=G then return false end
if J(ak)then return false end
if not OF.util.can_play(aw)then return false end
local bj=OF.gamemodes.distance(aw,ak)
if bj~=nil and bj>mode.TAG_FAR then return false end
OF.util.publish_row(ak,"ofCrHeld",true)
N[ak]=T
if OF.util.asks(OF.lobbytalk,"feed")then OF.lobbytalk.feed(aw,ak)end
return true
end
al=function(bk,aA)
if#aA==0 then return 0 end
for _,bJ in ipairs(aA)do
OF.util.publish_row(bJ,"ofCrHeld",nil)
N[bJ]=nil
end
if bk~=nil and OF.util.asks(OF.lobbytalk,"feed")then
OF.lobbytalk.feed(bk,aA[1],2)
end
return#aA
end
local function bf()
local out={}
if not OF.util.is_host()then return out end
for _,entry in ipairs(aI(G))do
local bD=entry.localIndex
if J(bD)and N[bD]~=nil and T-N[bD]>=ay then
table.insert(out,bD)
end
end
return out
end
local aX=2
function mode.on_claim(bu,what)
if what~="cell"or not OF.util.is_host()then return false end
if OF.gamemodes.role(bu)~=G or J(bu)then return false end
if not OF.util.can_play(bu)then return false end
local bw=ad()
if bw==nil or within(bu,bw,ae()*aX)==nil then return false end
local list=bf()
if#list==0 then return false end
return al(bu,list)>0
end
ai=function()
if aa>0 then aa=aa-1 return false end
if OF.gamemodes.role(0)~=G or J(0)then return false end
local aZ=false
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if J(entry.localIndex)then aZ=true break end
end
if not aZ then return false end
local bx=ad()
if bx==nil or within(0,bx,ae())==nil then return false end
local m=gMarioStates[0]
if U()and(m==nil or m.action~=ACT_GROUND_POUND)then return false end
aa=30
return OF.gamemodes.claim("cell")
end
OF.gm_copsandrobbers_claim_the_cell=ai
function mode.claim_wait(n)if n~=nil then aa=n end return aa end
mode.rescue_reach=ae
local a3=1500
local function aT(aB)
if OF.gamemodes.role(0)~=O then return false end
if OF.gamemodes.role(aB)~=G or J(aB)then return false end
local d=OF.gamemodes.distance(0,aB)
return d~=nil and d<=a3
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
T=T+1
if P then
OF.gamemodes.abandon("No spot for the cell was found on this course.")
return
end
local bz=aI(O)
local ax=aI(G)
if#bz==0 then
if not OF.oneall.role_gone(O)then return end
OF.gamemodes.abandon("The last cop left.")
return
end
if#ax==0 then
if not OF.oneall.role_gone(G)then return end
OF.gamemodes.abandon("Every robber left.")
return
end
local aO={}
for _,entry in ipairs(ax)do
local li=entry.localIndex
if J(li)then
if N[li]==nil then N[li]=T end
if T-N[li]>=ay then
table.insert(aO,li)
end
else
N[li]=nil
end
end
if#aO>0 then
local a4=U()
local a5=nil
for _,entry in ipairs(ax)do
if not J(entry.localIndex)then
local d=within(entry.localIndex,ad(),ae())
if d~=nil then
local m=gMarioStates[entry.localIndex]
if not a4 or(m~=nil and m.action==ACT_GROUND_POUND)then
a5=entry.localIndex
break
end
end
end
end
if a5~=nil then al(a5,aO)end
end
local aJ=0
for _,entry in ipairs(ax)do
if J(entry.localIndex)then aJ=aJ+1 end
end
if aJ==#ax then
local names={}
for _,entry in ipairs(bz)do
if entry.np~=nil then table.insert(names,entry.np.name)end
end
OF.gamemodes.finish("The cell holds every robber - the cops win.",
{names=names})
end
end
function mode.still_winnable()
return#aI(O)>0 and#aI(G)>0
end
function mode.terms()
if U()then
return"every robber in the cell - a pound frees them"
end
return"every robber in the cell - a touch frees them"
end
function mode.on_timeout()
local br=OF.gamemodes.with_role(G)
local names={}
for _,entry in ipairs(br)do
if entry.np~=nil then table.insert(names,entry.np.name)end
end
if#names==0 then
OF.gamemodes.finish("Time - no robbers were left to credit.")
return
end
OF.gamemodes.finish("Time - the robbers stayed free and win.",{names=names})
end
function mode.robber_pips()
local items={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
items[#items+1]={icon="pip",tone="runner",empty=not J(entry.localIndex)}
end
return items
end
function mode.hud()
local a6=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local aL=aU
for g in pairs(aL)do aL[g]=nil end
local bg,bl=0,false
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local bK=entry.np or gNetworkPlayers[entry.localIndex]
local g=bK~=nil and bK.globalIndex or nil
if J(entry.localIndex)then
bg=bg+1
if g~=nil then aL[g]=true end
elseif g~=nil and type(X)=="table"and X[g]then
bl=true
end
end
if type(X)=="table"and next(X)~=nil and bg==0 and bl
and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("JAILBREAK"),nil,
{side=OF.gamemodes.role(0)==G and"us"or"them"})
end
aU=type(X)=="table"and X or{}
X=aL
if OF.gamemodes.role(0)==O then
a6("robbers",nil,{prio=50,icons=mode.robber_pips()})
elseif OF.gamemodes.role(0)==G then
if J(0)then
local wait=math.ceil((ay-R)/30)
a6("held",OF.lang.t("Held"),{prio=70,tone="bad",colour=true,
figure=wait>0 and wait or nil})
else
a6("free",OF.lang.t("Free"),{prio=30,tone="good"})
end
end
local bh=ad()
if bh~=nil and OF.gamemodes.in_place_room(bh)then
local bn,bo,bp=255,210,60
if OF.gamemodes.role(0)==G and J(0)then
bn,bo,bp=255,120,120
end
OF.util.zone_ring(bh,aq,40,4,bn,bo,bp,200)
end
end
function mode.cluster()
if not OF.util.asks(OF.hunt,"role_cluster")or OF.gamemodes.is_waiting()then return nil end
local free=0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if not J(entry.localIndex)then free=free+1 end
end
return OF.hunt.role_cluster("Cops",#OF.gamemodes.with_role(O),"hunter",
"Free",free,"runner")
end
function mode.cleanup()
if OF.util.is_host()then
OF.util.publish(aj,nil)
for _,entry in ipairs(OF.gamemodes.with_role(G))do
OF.util.publish_row(entry.localIndex,"ofCrHeld",nil)
end
end
P=false
aK=false
ap={}
ab=false
N={}
R=0
return true
end
local aE={}
local ah={}
function mode.targets(bA)
local _=bA
for i=#ah,1,-1 do ah[i]=nil end
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
if index~=0 and aT(index)then
local t=aE[index]or{label="robber",tone="runner",
priority=70,compass="offscreen"}
aE[index]=t
t.id="robber:"..tostring(index)
t.player=index
ah[#ah+1]=t
end
end
return ah
end
mode.fairAfk={role=O,back=G,
may_take=function(bL)return OF.gamemodes.role(bL)==G and not J(bL)end,
swapped=function(bM,bE)
if not OF.util.is_host()then return end
OF.util.publish_row(bE,"ofTeam",aM)
OF.util.publish_row(bM,"ofTeam",av)
OF.util.publish_row(bM,"ofCrHeld",nil)
end}
mode.bank_rows={"ofCrHeld"}
function mode.bank(aC)
if not OF.util.is_host()then return nil end
if not J(aC)or N[aC]==nil then return nil end
return T-N[aC]
end
function mode.rejoin(am,kept)
if not OF.util.is_host()then return false end
N[am]=nil
if type(kept)=="number"and J(am)then
N[am]=T-kept
if OF.util.asks(OF.gamemodes,"seat_send")then
OF.gamemodes.seat_send(am,"held:"..string.format("%.0f",math.max(0,kept)))
end
end
return true
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
