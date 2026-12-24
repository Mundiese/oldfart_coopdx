OF=OF or{}
OF.laststanding=OF.laststanding or{}
local aa=3
local ao=90
local aD={
three=3,one=1,two=2,five=5,
}
local ai=nil
local function ae()
local bf=OF.gamemodes.option_now("lives")or"auto"
if bf=="auto"then
if ai~=nil then return ai end
return#OF.gamemodes.participants()>=9 and 2 or aa
end
return aD[bf]or aa
end
local a_=1200
local aQ=30
local G="alive"
local al="out"
local J=0
local aE=nil
local R=0
local ad=false
local T=nil
local O=0
local av=false
local function N()
return OF.gamemodes.option_now("crumble")=="on"and OF.storm~=nil
end
local function aF()
return OF.gamemodes.role(0)==al
end
local function aL()
return OF.gamemodes.with_role(G)
end
local function ap(aV)
return OF.gamemodes.in_contention(aV)
end
local function ab()
local list={}
for _,entry in ipairs(aL())do
if ap(entry.localIndex)then table.insert(list,entry)end
end
return list
end
local function a3(aW)
local row=gPlayerSyncTable[aW]
local score=OF.util.row_score(row)
if type(score)~="number"then return 0 end
return score
end
local function a0(aG)
local a4=a3(aG)
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local mine=OF.teams.of(0)
if mine~=nil and mine~=OF.teams.NONE
and OF.teams.of(aG)==mine then
a4=a4+1000
end
end
return a4
end
local function a1()
local best,aB,aO=nil,nil,nil
for _,entry in ipairs(ab())do
if entry.localIndex~=0 then
local a5=a0(entry.localIndex)
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or a5>aB
or(a5==aB and near<aO)then
best,aB,aO=entry,a5,near
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function aP(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
av=false
return
end
local bg=a1()
if bg==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
av=OF.spectate.start(bg)==true
end
local function ay()
if not OF.util.asks(OF.hud,"banner")then return end
OF.hud.banner("out",OF.lang.t("DOWN"),
OF.lang.plural(J,"1 life left","@ lives left"),{quiet=true})
end
local aw=nil
local function aU(reason)
OF.gamemodes.set_role(0,al)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
aw=reason
end
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP,health=1},
key="laststanding",
resultsBy="survival",
saysOut=true,
name="Last One Standing",
blurb="lives on the line, fists out",
aims={[G]="Knock the others out of the arena - every fall costs you a life."},
blurbTeams="lives on the line, fists out - the last side with anybody left wins",
how="Fists are on and everybody has the same lives.\n"
.."Punches land twice as hard here as in the lobby.\n"
.."A fall costs one. Lose them all and you watch.\n"
.."Last player standing wins.\n"
.."In sides, the last side with anybody left.\n"
.."On the clock, whoever has the most lives left.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium","tower","igloo","volcano"},
room={sweep={"cannons"},rules={waterheal=1}},
defaultLimit=240,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=true,
spawnFlips=true,
fourSides=true,
lensRole=al,
options={
{key="lives",name="How many lives each",
help="how long it takes to put somebody out",
choices={
{key="auto",name="auto",
help="three lives up to eight players, two from nine"},
{key="one",name="one life",
help="sudden death; the first clean exchange settles it"},
{key="two",name="two lives",
help="one mistake forgiven rather than two"},
{key="three",name="three lives",
help="a life is something you can spend badly and survive"},
{key="five",name="five lives",
help="a war of attrition for a small lobby"},
}},
{key="vamp",name="Vampire",
help="what landing a hit does for you",
choices={
{key="off",name="off",
help="a hit heals nothing"},
{key="on",name="on",
help="a hit you land heals one health wedge"},
}},
{key="crumble",name="The arena crumbles in",
help="a closing circle: outside it the storm hurts and the floor falls",
choices={
{key="off",name="off",help="the arena stays whole"},
{key="on",name="on",help="four closings with pauses, to a small circle in the middle"},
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
function mode.out_cause()return aw end
mode.boardTitle="Still in"
function mode.setup(players,bo)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.report(OF.rules.lend_many({
{key="interactions",value=PLAYER_INTERACTIONS_PVP},
{key="health",value=1},
},"laststanding"))
end
function mode.on_start()
local ba=#OF.gamemodes.with_role(G)
ai=ba>0 and(ba>=9 and 2 or aa)or nil
J=ae()
R=ao
ad=false
av=false
T=nil
O=0
if OF.gamemodes.role(0)==G then
OF.util.publish_row(0,"ofScore",J)
end
aE=J
aw=nil
end
function mode.cleanup()
mode.zone=nil
if OF.storm~=nil then OF.storm.stop()end
ai=nil
if av and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
av=false
OF.rules.give_back("interactions","laststanding")
OF.rules.give_back("health","laststanding")
J=0
R=0
ad=false
T=nil
O=0
end
local function aH()
ad=true
J=J-1
OF.util.publish_row(0,"ofScore",math.max(0,J))
R=ao
O=0
T=nil
if J<=0 then return true end
OF.gamemodes.cue("bad")
OF.gamemodes.give_full_health()
return false
end
local function aq(m)
return ACT_BUBBLED~=nil and m~=nil and m.action==ACT_BUBBLED
end
local function aC(m)
return aq(m)and T==nil
end
local function aR(m)
if m==nil or m.pos==nil then return false end
if aq(m)then
O=0
return false
end
local floor=tonumber(m.floorHeight)
if floor~=nil and m.pos.y<=floor+8 then
T=m.pos.y
O=0
return false
end
if T==nil or m.pos.y>=T-a_ then
O=0
return false
end
O=O+1
return O>=aQ
end
function mode.update()
if N()then
OF.storm.tick_world()
if not aF()and R<=0 and OF.util.can_play(0)then OF.storm.tick_local(gMarioStates[0])end
end
if aF()then return end
local m=gMarioStates[0]
if m==nil then return end
local bh=(m.health or 0x880)<=0xFF
local a6=aR(m)
if bh and not ad and R<=0 and not aC(m)then
if aH()then
aU("You went down - that was your last life")
else
ay()
end
elseif a6 and not ad and R<=0 then
if aH()then
aU("You went off the stage - that was your last life")
else
ay()
end
elseif not bh then
ad=false
end
end
function mode.before_mario_update(m)
if not aF()then return end
OF.gamemodes.set_ghost(true)
aP(m)
end
mode.ZONE_END,mode.ZONE_STEP_FRAMES,mode.ZONE_REACH=800,90,32000
mode.ZONE_LEAD,mode.ZONE_WAIT,mode.ZONE_SHRINK=10,20,25
mode.zone=nil
local function aj()
mode.zone={frames=0}
OF.storm.host_begin("laststanding",{lead=mode.ZONE_LEAD,wait=mode.ZONE_WAIT,
shrink=mode.ZONE_SHRINK,final=mode.ZONE_END,shift=false,
players=#OF.gamemodes.participants(),
limit=tonumber(gGlobalSyncTable.ofGmLimit)or mode.defaultLimit or 240})
end
function mode.pin()
if OF.util.is_host()and N()then aj()end
end
mode.leadPin={
keys=function()return{OF.storm.KEY}end,
run=function()
if N()then aj()end
end,
step=function()
if not N()then return true end
OF.storm.host_step()
return not OF.storm.surveying()
end,
take=function()
if N()then mode.zone={frames=0}end
end,
}
function mode.zone_tick()
if not N()then return end
if mode.zone==nil then aj()end
if not OF.storm.host_step()then return end
local Z=mode.zone
Z.frames=Z.frames+1
if Z.frames%mode.ZONE_STEP_FRAMES~=0 then return end
local o=OF.storm.now()
if o==nil or not OF.util.asks(OF.terrain,"zone")then return end
OF.terrain.zone("laststanding",o.x,o.z,o.r,{round=true,reach=mode.ZONE_REACH})
end
function mode.host_update()
mode.zone_tick()
if OF.teams.in_play()then
local a7=OF.teams.last_side_standing(function(aI)
return OF.gamemodes.role(aI)==G
and ap(aI)
end)
if a7~=nil then
OF.gamemodes.finish(OF.teams.survival_text(a7),
OF.gamemodes.team_winner(a7))
end
return
end
local aM=ab()
if#aM==1 and#OF.gamemodes.still_here()>1 then
OF.gamemodes.finish("@ won.",aM[1].np.name,
aM[1].np.name)
elseif#aM==0 then
OF.gamemodes.finish("Everyone went down at once.")
end
end
function mode.terms()
local key=OF.gamemodes.option_showing(mode.key,"lives")or"auto"
local bl=key=="auto"and ae()or aD[key]or aa
return OF.lang.plural(bl,"last one standing on 1 life - most lives left",
"last one standing on @ lives - most lives left")
end
function mode.on_timeout()
if OF.teams.in_play()then
local ax={}
for _,bn in ipairs(OF.teams.LIST)do ax[bn.key]=0 end
for _,entry in ipairs(ab())do
local a8=OF.teams.of(entry.localIndex)
if ax[a8]~=nil then
ax[a8]=ax[a8]+OF.util.score(entry.localIndex)
end
end
OF.gamemodes.finish(OF.teams.result_text(ax),
OF.gamemodes.team_winner(OF.teams.leader(ax)))
return
end
local best,names=OF.gamemodes.best_of(ab(),
function(entry)return OF.util.score(entry.localIndex)end)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ each.",nil,best)
else
OF.gamemodes.finish(best==1 and"@ won with 1 life."or"@ won with @ lives.",
names[1],names[1],best)
end
end
function mode.standing(aJ)
if OF.gamemodes.role(aJ)==al then return"OUT"end
if not OF.util.can_play(aJ)then return"AWAY"end
return nil
end
function mode.hud()
if aF()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
if N()then OF.storm.hud()end
local aX=OF.hud.state_line
if R>0 then
aX("safe",OF.lang.t("Safe"),{prio=70,tone="good"})
end
if J==1 then
aX("last",OF.lang.t("Last life"),{prio=60,tone="warn"})
else
aX("lives",nil,{prio=50,icons=mode.life_icons()})
end
end
local U={most=-1,held=-1,items=nil}
function mode.life_icons()
local most=math.max(aE or J,J)
if U.items~=nil and U.most==most and U.held==J then return U.items end
local items={}
for i=1,most do
items[#items+1]={icon="heart",tone="bad",empty=i>J}
end
U.most,U.held,U.items=most,J,items
return items
end
local ak=2
local aY=0x100
local aS=0x880
function OF.laststanding.vampire_lands(mode,ag,bi,az)
if ag==nil or ag.playerIndex~=0
or ag.marioObj==nil then
return false
end
if OF.gamemodes.current()~=mode then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.option_now("vamp")~="on"then return false end
local aN
if type(az)=="number"then
aN=OF.laststanding.damage_of(ag,bi,az)
else
aN=tonumber(ag.marioObj.oDamageOrCoinValue)or 0
end
if aN<=0 then return false end
return aN
end
function OF.laststanding.damage_of(X,a2,aA)
if X==nil or type(aA)~="number"then return 0 end
local function has(bj)return bj~=nil and OF.util.has_flag(aA,bj)end
local bb=MARIO_METAL_CAP or 0x4
if a2~=nil and OF.util.has_flag(a2.flags or 0,bb)then return 0 end
local P
local a9=gServerSettings~=nil and PLAYER_PVP_REVAMPED~=nil
and gServerSettings.pvpType==PLAYER_PVP_REVAMPED
if a9 then
if ACT_GROUND_POUND_LAND~=nil and X.action==ACT_GROUND_POUND_LAND then P=2
elseif has(INT_GROUND_POUND)then P=3
elseif has(INT_KICK)or has(INT_SLIDE_KICK)or has(INT_TRIP)or has(INT_TWIRL)then P=2
elseif has(INT_PUNCH)and(X.actionArg or 0)<3 then P=2
elseif ACT_FLYING~=nil and X.action==ACT_FLYING then
P=math.floor(math.max(((X.forwardVel or 0)-40)/20,0))+1
else P=1 end
else
if has(INT_GROUND_POUND)or has(INT_TWIRL)then P=3
elseif has(INT_KICK)then P=2
elseif has(INT_SLIDE_KICK)or has(INT_FAST_ATTACK_OR_SHELL)then P=1
else P=2 end
end
if OF.util.has_flag(X.flags or 0,bb)then P=P*2 end
return P
end
OF.gamemodes.hook("laststanding",HOOK_ON_PVP_ATTACK,function(am,ah,aT)
if am==nil or am.marioObj==nil then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ah~=nil and ah.playerIndex==0
and OF.gamemodes.my_role()==G
and R<=0
and not OF.util.has_flag(ah.flags or 0,MARIO_METAL_CAP)then
local aK=tonumber(am.marioObj.oDamageOrCoinValue)or 0
if aK>0 then
if not OF.util.has_flag(ah.flags or 0,MARIO_CAP_ON_HEAD)then
aK=aK+math.floor((aK+1)/2)
end
local bd=ak
local left=OF.gamemodes.time_left()
if left~=nil and left<=60 then bd=ak*2 end
local bk=4*aK*(bd-1)
ah.hurtCounter=math.min(255,(ah.hurtCounter or 0)+bk)
end
end
if OF.gamemodes.my_role()==G and R<=0
and OF.laststanding.vampire_lands(mode,am,ah,aT)then
local m=gMarioStates[0]
if m~=nil then
m.health=math.min(aS,(m.health or 0)+aY)
end
end
end)
function mode.scenery()
if R>0 then R=R-1 end
end
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
function mode.may_bank(aZ)
local left=OF.util.row_score(gPlayerSyncTable[aZ])
if type(left)=="number"and left<ae()then return false end
return true
end
mode.contract={
death="fake",
respawn="team",
late="watch",
leaves=function(i,why)return i,why end,
endStats={"Lives","Falls"},
controls={
{button="B",text="Punch"},
{button="A",text="Jump"},
},
rules="Everybody has the same lives and punches land twice as hard. A fall costs one; the last player standing wins.",
}
function mode.end_stat(key,i)
if key=="Lives"then return OF.util.score(i)end
if key=="Falls"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
