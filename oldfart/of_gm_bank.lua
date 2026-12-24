OF=OF or{}
local ao="ofM_BankAt"
local ap="ofM_BankLevel"
local aA="ofM_BankArea"
local P="ofBankHeld"
local G="running"
local U=300
local T=100
local aF={
steady={},
thin={coins=2,max=16},
heavy={coins=10,max=70},
}
local function aU()
return aF[OF.gamemodes.option_now("rain")or"steady"]
or aF.steady
end
local N=0
local aq={kind=nil,award=0}
local ag=0
local J=nil
local aB={}
OF.gamemodes.hook("bank",HOOK_ON_LEVEL_INIT,function()
for i=#aB,1,-1 do aB[i]=nil end
end)
local R=0
local az=nil
local function aG(target,a6)
if a6==nil then return string.format("%.0f",target)end
return string.format("%.0f %.0f %.0f %.0f",target,a6.x,a6.y,a6.z)
end
local function bank()
local text=gGlobalSyncTable[ao]
if type(text)~="string"or text==""then return nil end
local x,y,z=text:match(
"^%-?[%d%.]+ (%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
x,y,z=tonumber(x),tonumber(y),tonumber(z)
if x==nil or y==nil or z==nil then return nil end
return{
x=x,y=y,z=z,
level=gGlobalSyncTable[ap],
area=gGlobalSyncTable[aA],
}
end
local ad={flat=1.0,rich=1.5,double=2.0}
local X="flat"
local function aM(bb)
local bd=ad[
OF.gamemodes.option_now("worth")or X]
or ad[X]
return math.max(1,math.ceil(bb*bd))
end
local function ab(aX)
local row=gPlayerSyncTable[aX]
return OF.util.row_score(row)
end
local function aC(aY)
local row=gPlayerSyncTable[aY]
local value=row~=nil and row[P]or 0
if type(value)~="number"or value<0 then return 0 end
return value
end
local function O()
local text=gGlobalSyncTable[ao]
if type(text)~="string"then return T end
local value=tonumber(text:match("^(%-?[%d%.]+)"))
if type(value)~="number"or value<=0 then return T end
return math.floor(value)
end
local function aJ()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.util.can_play(entry.localIndex)then table.insert(list,entry)end
end
return list
end
local function av()
if not OF.util.asks(OF.rules,"lend")then return end
OF.util.report(OF.rules.lend("coinstar","bank",OF.rules.WIRE_MAX))
end
local function ah()
if not OF.util.asks(OF.rules,"give_back")then return end
OF.rules.give_back("coinstar","bank")
end
local function ax()
if not OF.util.asks(OF.rules,"lend")then return end
OF.util.report(OF.rules.lend("interactions","bank",
PLAYER_INTERACTIONS_PVP))
end
local function al()
if not OF.util.asks(OF.rules,"give_back")then return end
OF.rules.give_back("interactions","bank")
end
local aO={pickups=true,cannons=true}
local function aH()
local keys={}
for _,a0 in ipairs(OF.util.asks(OF.arena,"OPTIONS")
and OF.arena.OPTIONS or{})do
if not aO[a0.key]then table.insert(keys,a0.key)end
end
return keys
end
OF.gm_bank_sweep_keys=aH
local ai=false
local function aI()
if not OF.util.is_host()then return end
if not OF.util.asks(OF.arena,"arm")then return end
if gGlobalSyncTable.ofArenaClear==true then return end
OF.arena.arm(true,aH(),nil)
ai=true
end
local function am()
if not OF.util.is_host()then return end
if not ai then return end
ai=false
if OF.util.asks(OF.arena,"close")then OF.arena.close()end
end
local ak="bank"
local mode={
lobbyRules=function()return{interactions=PLAYER_INTERACTIONS_PVP,
coinstar=OF.rules.WIRE_MAX}end,
key="bank",
name="The Bank",
blurb="coins are a loan until you carry them home",
blurbTeams="carry them home - the side that banks the most wins",
aims={[G]="Grab coins, carry them to the flag - a punch spills what you carry."},
how="Coins are everywhere and more rain down as you play.\n"
.."None of them are yours until you carry them home.\n"
.."Carry them to the flag. Banked is safe for good.\n"
.."A punch bursts some of your pocket out - how much is a setting.\n"
.."Nothing here can kill you - a hit only costs coins.\n"
.."The one carrying the most is the one worth hitting.\n"
.."The level is cleared, and no coin star is coming.\n"
.."First to the target wins; on the clock, the most.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium"},
room={rules={cannons=0}},
defaultLimit=180,
music=SEQ_LEVEL_SLIDE,
teams=true,
spawnFlips=true,
fourSides=true,
boardTitle="Banked",
target={auto=function(n,teams,bl)
local worth=ad[OF.gamemodes.option_showing("bank","worth")or X]
or 1
if teams then return math.floor(OF.gamemodes.round_to(250*worth,10))end
return math.floor(OF.util.clamp(OF.gamemodes.round_to(800/n*worth,10),50,300))
end,
name="coins to bank",
asks="How many banked coins win the round",
default=T,
min=10,max=300,step=10},
options={
OF.gamemodes.SIDES_ROW,
{key="rain",name="How hard it rains",
help="how many coins fall at a time, and how many lie there",
choices={
{key="steady",name="normal",
help="five a burst, forty down"},
{key="thin",name="a thin drizzle",
help="two a burst, sixteen down; a pocket is slow to fill"},
{key="heavy",name="a downpour",
help="ten a burst, seventy down; pockets fill on the way"},
}},
{key="spill",name="What a hit costs",
help="how much of an unbanked pocket a punch knocks out",
choices={
{key="quarter",name="a quarter of the pocket",
help="a quarter goes; enough that a big pocket is a decision"},
{key="none",name="nothing at all",
help="your pocket stays yours; the walk home is safe"},
{key="half",name="half of it",
help="half a pocket goes; the walk home is a gamble"},
{key="lot",name="the lot",
help="one punch and the walk was for nothing; bank early"},
}},
{key="worth",name="What a deposit is worth",
help="a multiplier on every deposit; the auto goal grows with it",
choices={
{key="flat",name="x1",
help="one coin banked is one coin scored"},
{key="rich",name="x1.5",
help="half again on every deposit, rounded up - a single coin banks as two"},
{key="double",name="x2",
help="every coin banks twice over; the auto goal doubles with it"},
}},
{key="black",name="Black coins",
help="one coin in ten is black and takes coins",
choices={
{key="off",name="off",
help="every coin is worth what its colour says"},
{key="on",name="on",
help="a black one takes 3 - and pays 3 during a Fever"},
}},
{key="fever",name="Coin Fever",
help="a calm lobby earns a spell of double coins",
choices={
{key="off",name="off",
help="a coin is always worth the same"},
{key="on",name="on",
help="everybody at full health 20 s: 15 s of double"},
}},
{key="streak",name="Same colour pays double",
help="the same colour again pays twice the last",
choices={
{key="off",name="off",
help="every coin is worth its own colour"},
{key="on",name="on",
help="up to 16 times a coin; a new colour starts over"},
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
{key="classic",name="Classic",help="the usual round",sets={}},
{key="heist",name="Heist",help="a hit takes the lot; a deposit pays double",
sets={spill="lot",worth="double"}},
{key="chaos",name="Chaos",help="a downpour, black coins, Coin Fever and streaks",
sets={rain="heavy",black="on",fever="on",streak="on"}},
}
function mode.setup(players,ae)
if ae~=nil then ae.target=OF.gamemodes.auto_target(mode,players,ae)end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(ao,aG(math.floor(tonumber(ae~=nil
and ae.target)or T),nil))
ax()
av()
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
OF.util.publish(ap,here.level)
OF.util.publish(aA,here.area)
OF.util.publish(ao,aG(O(),here))
aI()
end
function mode.late_join(ba)
return G
end
function mode.rejoin_fresh()
N=0
aq.kind,aq.award=nil,0
OF.util.publish_row(0,P,0)
end
function mode.on_start()
N=0
aq.kind,aq.award=nil,0
ag=0
aB={}
R=0
J=nil
OF.util.publish_row(0,P,0)
OF.util.publish_row(0,"ofScore",0)
end
local function aK()
if ag>0 then ag=ag-1 end
end
local aj=4
local function aL(score,whole)
if type(score)~="number"or type(whole)~="number"or whole<=0 then
return 0
end
local step=math.floor(score*aj/whole)
if step<0 then return 0 end
if step>aj-1 then return aj-1 end
return step
end
local function ay()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
J=nil
return
end
if OF.teams.in_play()then
OF.gamemodes.hear_sides(OF.teams.totals())
return
end
local target=O()
local first=J==nil
J=J or{}
local a1=false
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local np=gNetworkPlayers[entry.localIndex]
if entry.localIndex~=0 and np~=nil then
local step=aL(ab(entry.localIndex),target)
local was=J[np.globalIndex]
if not first and step>(was or 0)then a1=true end
J[np.globalIndex]=step
end
end
if a1 then OF.gamemodes.cue("chime")end
end
function mode.scenery()
OF.util.coin_fever_watch()
aK()
ay()
OF.gamemodes.mark_flag("bank",bank(),nil,"neutral")
az()
end
local function aV(m,bk,aP)
if m==nil or m.playerIndex~=0 then return end
if aP~=INTERACT_COIN then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.my_role()~=G then return end
if not OF.util.can_play(0)then return end
N=math.max(0,N+OF.util.coin_score(bk,aq))
OF.util.publish_row(0,P,N)
end
OF.gamemodes.hook("bank",HOOK_ON_INTERACT,aV)
local function aZ(count,a_)
local m=gMarioStates[a_ or 0]
if m==nil or m.pos==nil or count<=0 then return end
for step=1,count do
local a7=step*(2*math.pi/count)
OF.util.coin_put(aB,m.pos.x+math.cos(a7)*90,m.pos.y+60,
m.pos.z+math.sin(a7)*90,OF.util.COIN_KINDS[1])
end
end
az=function()
if OF.gamemodes.sceneryGone then
N=0
return
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.my_role()~=G then return end
if N==0 and aC(0)>0 then OF.util.publish_row(0,P,0)end
if N<=0 or OF.util.can_play(0)then return end
local bf=N
N=0
OF.util.publish_row(0,P,0)
aZ(bf)
end
local function aN(bg,a2)
if a2==nil or a2.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ag>0 or N<=0 then return end
ag=OF.gm_coinrush_drop_grace()
local a4=OF.gm_coinrush_drop(N)
N=N-a4
OF.util.publish_row(0,P,N)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal","-"..tostring(a4),nil,{tone="bad"})
end
OF.gamemodes.cue("bad")
aZ(a4)
end
OF.gamemodes.hook("bank",HOOK_ON_PVP_ATTACK,aN)
local function bh()
local here=OF.gamemodes.here_place(0)
local aW={}
for _,entry in ipairs(aJ())do
if OF.gamemodes.in_place_room(here,entry.localIndex)then
table.insert(aW,entry)
end
end
OF.util.coin_rain(aB,aW,aU())
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
if N<=0 then return end
if OF.gamemodes.at_place(bank(),U)then
local worth=aM(N)
local target=O()
if ab(0)<target and ab(0)+worth>=target and not OF.teams.in_play()then
OF.gamemodes.stamp_home()
end
OF.util.publish_row(0,"ofScore",ab(0)+worth)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal","+"..tostring(worth),nil,{tone="good"})
end
if not OF.teams.in_play()then OF.gamemodes.cue("good")end
N=0
OF.util.publish_row(0,P,0)
end
end
function mode.host_update()
R=R+1
if R>=OF.util.COIN_EVERY then
R=0
bh()
end
OF.util.coin_fever_host(OF.gamemodes.with_role(G))
local target=O()
if OF.teams.in_play()then
for _,bi in ipairs(OF.teams.LIST)do
if OF.teams.score(bi.key)>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
return
end
end
return
end
local aQ=OF.gamemodes.first_home(aJ(),
function(entry)return ab(entry.localIndex)>=target end)
if aQ~=nil then
if#aQ==1 then
OF.gamemodes.finish_home(aQ,"@ won - @ banked.",nil,tostring(ab(aQ[1].localIndex)))
else
OF.gamemodes.finish_home(aQ,nil,"@ players banked @ at once and share the win.",
tostring(target))
end
end
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
return
end
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)return ab(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody banked anything.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ banked.",nil,tostring(best))
else
OF.gamemodes.finish("@ won - @ banked.",names[1],names[1],tostring(best))
end
end
function mode.terms()
return OF.lang.fill("first to @ banked - the most on the clock",
tostring(O()))
end
function mode.cleanup()
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,ak,false)
ah()
al()
OF.util.coin_fever_reset()
OF.util.coin_sweep(aB)
aB={}
N=0
ag=0
R=0
J=nil
am()
if OF.util.is_host()then
OF.util.publish(ao,nil)
OF.util.publish(ap,nil)
OF.util.publish(aA,nil)
end
OF.util.publish_row(0,P,nil)
end
local function a8()
local aw,aD=nil,0
for _,entry in ipairs(aJ())do
local a3=aC(entry.localIndex)
if a3>aD then aw,aD=entry,a3 end
end
if aw==nil then return nil,0 end
return aw,aD
end
function mode.draw_ring(at,aR)
if at==nil or aR==nil then return false end
if OF.util.asks(OF.markers,"ring")then return true end
local inside=aR<=U
local r,g,b=255,210,80
if inside then r,g,b=140,255,160 end
OF.util.zone_ring({x=at.x,y=(at.y or 0)+4,z=at.z},U,40,
inside and 4 or 3,r,g,b,220)
return true
end
local aa={id="bank",label="Bank",tone="target",
ring={radius=U}}
local a5={aa}
function mode.targets(a9)
local _=a9
local at=bank()
if at==nil or OF.gamemodes.distance_to_place(at)==nil then return nil end
aa.pos=at
aa.priority=N>0 and 95 or 40
aa.compass=N>0 and"offscreen"or"never"
return a5
end
function mode.hud()
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,ak,true)
local at=bank()
local aS=at~=nil and OF.gamemodes.distance_to_place(at)or nil
mode.draw_ring(at,aS)
if OF.util.asks(OF.hud,"state_line")and N>0 then
local aT=a8()
if aT~=nil and aT.localIndex==0 then
OF.hud.state_line("wanted",OF.lang.t("Most wanted"),{prio=60,tone="warn",
figure=N})
else
OF.hud.state_line("carry",nil,{prio=50,
icons={{icon="coin",count=N}}})
end
end
local _=aS
end
function mode.milestone_of(score,whole)
return aL(score,whole)
end
mode.target_now=O
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch a player - coins spill out")})
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
local function aE(i,_)
if not OF.util.is_host()or i==nil or i==0 then return end
if OF.groups==nil or OF.groups.mine()~=OF.groups.MODE then return end
local bj,me=gNetworkPlayers[i],gNetworkPlayers[0]
if bj==nil or me==nil or bj.currLevelNum~=me.currLevelNum
or bj.currAreaIndex~=me.currAreaIndex then return end
aZ(aC(i),i)
end
mode.contract={
respawn="team",
syncKeys={"ofM_BankArea","ofM_BankAt","ofM_BankLevel"},
leaves=aE,
endStats={},
controls={},
rules="Carry coins to the flag to bank them - a punch spills what you carry. The most banked wins.",
}
OF.gamemodes.register(mode)
