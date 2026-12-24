OF=OF or{}
local G="collecting"
local J=0
local R=0
local P={kind=nil,award=0}
local bw=0.25
local aF=2
local aC=8
local ax={
steady={},
thin={coins=2,max=16},
heavy={coins=10,max=70},
none={coins=0},
}
local function aX()
return ax[OF.gamemodes.option_now("rain")or"steady"]
or ax.steady
end
local aK=60
local aq={quarter=0.25,none=0,half=0.5,lot=1.0}
local ai="quarter"
local function aY()
local bk=aq[OF.gamemodes.option_now("spill")or ai]
if bk==nil then return aq[ai]end
return bk
end
function OF.gm_coinrush_drop(al)
if type(al)~="number"or al<1 then return 0 end
local share=aY()
if share<=0 then return 0 end
local most=al
if share<=aq[ai]then
most=math.min(OF.util.random_int(aF,aC),al)
end
return math.floor(OF.util.clamp(math.ceil(al*share),1,most))
end
function OF.gm_coinrush_drop_grace()
return aK
end
function OF.gm_coinrush_drop_ends()
return aF,aC
end
local am=150
local ay="ofM_RushTarget"
local ao="ofM_RushPool"
local aQ=5
local ab=0
local X=0
local az=0
local aL=false
local U=0
local O=0
local ak=false
local aM=false
local aN={}
OF.gamemodes.hook("coinrush",HOOK_ON_LEVEL_INIT,function()
for i=#aN,1,-1 do aN[i]=nil end
end)
local T,N=nil,nil
local ad=0
local function aa(a1)
local s=gPlayerSyncTable[a1]
return OF.util.row_score(s)
end
local function ag()
local value=gGlobalSyncTable[ay]
if type(value)~="number"or value<=0 then return am end
return value
end
local function aG()
if not OF.util.asks(OF.rules,"lend")then return end
OF.util.report(OF.rules.lend("coinstar","coinrush",OF.rules.WIRE_MAX))
end
local function aA()
if not OF.util.asks(OF.rules,"give_back")then return end
OF.rules.give_back("coinstar","coinrush")
end
local aS={pickups=true,cannons=true}
local function aO()
local keys={}
for _,a6 in ipairs(OF.util.asks(OF.arena,"OPTIONS")
and OF.arena.OPTIONS or{})do
if not aS[a6.key]then table.insert(keys,a6.key)end
end
return keys
end
OF.gm_coinrush_sweep_keys=aO
local aB=false
local function aP()
if not OF.util.is_host()then return end
if not OF.util.asks(OF.arena,"arm")then return end
if gGlobalSyncTable.ofArenaClear==true then return end
OF.arena.arm(true,aO(),nil)
aB=true
end
local function aE()
if not OF.util.is_host()then return end
if not aB then return end
aB=false
if OF.util.asks(OF.arena,"close")then OF.arena.close()end
end
local function a7()
local best,ap,aH=nil,0,nil
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local score=aa(entry.localIndex)
local np=gNetworkPlayers[entry.localIndex]
if type(score)=="number"and score>0 and np~=nil then
if score>ap
or(score==ap and aH~=nil
and np.globalIndex<aH)then
best,ap,aH=entry,score,np.globalIndex
end
end
end
if best==nil then return nil end
return best,ap
end
local function aI()
local entry=a7()
if entry==nil then return nil end
local m=gMarioStates[entry.localIndex]
local bA=gNetworkPlayers[entry.localIndex]
if m==nil or bA==nil or m.pos==nil then return nil end
return{x=m.pos.x,y=m.pos.y+170,z=m.pos.z,
level=bA.currLevelNum,area=bA.currAreaIndex},entry,m
end
local function aT()
local here=OF.gamemodes.here_place(0)
if here==nil then return nil end
local ba,bb,bd,count=0,0,0,0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil
and OF.gamemodes.in_place_room(here,entry.localIndex)then
ba,bb,bd=ba+m.pos.x,bb+m.pos.y,bd+m.pos.z
count=count+1
end
end
if count==0 then return nil end
return{x=ba/count,y=bb/count+400,z=bd/count,
level=here.level,area=here.area}
end
local aD="coinrush"
local mode={
lobbyRules=function()return{interactions=PLAYER_INTERACTIONS_PVP,
coinstar=OF.rules.WIRE_MAX}end,
key="coinrush",
name="Coin Rush",
blurb="most coins before the clock - it rains more, and a hit spills yours",
blurbTeams="your side's coins are added up - most between you before the clock",
how="Every coin you touch is a point, and more fall as you play.\n"
.."A punch can spill some of yours for anybody - how much is a setting.\n"
.."Nothing here can kill you - a hit only costs coins.\n"
.."The level is cleared, and no coin star is coming.\n"
.."First to the target wins; on the clock or with a pool gone, the most.\n"
.."In sides the coins are pooled across your side.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium","tower"},
room={rules={cannons=0}},
defaultLimit=120,
music=SEQ_EVENT_POWERUP,
teams=true,
spawnFlips=true,
fourSides=true,
target={auto=function(n,teams,bE)
if teams then return 200 end
return OF.util.clamp(OF.gamemodes.round_to(600/n,10),40,300)
end,
name="coins to win",
asks="How many coins take the round",
default=am,
shownIf={pool="endless"},
min=50,max=500,step=50},
boardTitle="Coins",
options={
OF.gamemodes.SIDES_ROW,
{key="rain",name="How hard it rains",
help="how many coins fall at a time, and how many lie there",
choices={
{key="steady",name="normal",
help="five a burst, forty down"},
{key="thin",name="a thin drizzle",
help="two a burst, sixteen down; a hit costs more"},
{key="heavy",name="a downpour",
help="ten a burst, seventy down; the floor is never empty"},
{key="none",name="not at all",
help="no rain - play the coins the course already has"},
}},
{key="drop",name="Where the coins end up",
help="whether a coin falls to the floor or hangs there",
choices={
{key="land",name="they fall and land",
help="coins bounce down; the floor is where you look"},
{key="float",name="they hang in the air",
help="coins hang where they fell; the round is climbed"},
}},
{key="spill",name="What a hit costs",
help="how much of a pocket a punch knocks out of them",
choices={
{key="quarter",name="a quarter of it",
help="a quarter goes; it hurts and leaves you in the round"},
{key="none",name="nothing at all",
help="a race, not a fight; a punch takes nothing"},
{key="half",name="half of it",
help="a hit costs half; carrying a lead is a risk"},
{key="lot",name="the lot",
help="one punch empties you; a round of ambushes"},
}},
{key="pool",name="How many coins fall in all",
help="a fixed pool ends the round once it is picked up",
shownIf={rain={"steady","thin","heavy"}},
choices={
{key="endless",name="as many as the clock allows",
help="the rain keeps on until the buzzer"},
{key="pool",name="five a player, then it ends",
help="the last coin of the pool picked up ends the round"},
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
function mode.setup(players,av)
if av~=nil then av.target=OF.gamemodes.auto_target(mode,players,av)end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(ay,math.floor(tonumber(av~=nil
and av.target)or am))
OF.util.report(OF.rules.lend("interactions","coinrush",
PLAYER_INTERACTIONS_PVP))
aG()
end
function mode.on_start()
local here=OF.gamemodes.here_place(0)
mode.arenaSpots=here~=nil and OF.gamemodes.surveyed_list(here,"sbCoin",64)or nil
J=0
R=0
P.kind,P.award=nil,0
ab=0
X=0
az=gMarioStates[0]~=nil and(gMarioStates[0].hurtCounter or 0)or 0
aL=false
U=0
O=0
ak=false
aM=false
end
function mode.pin()
aP()
end
function mode.late_join(a2)
if a2==0 then
J=0
P.kind,P.award=nil,0
X=0
end
return G
end
local function aJ()
if X>0 then X=X-1 end
end
local function a3()
local total=0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
total=total+aa(entry.localIndex)
end
return total
end
local a8=15*30
local function aj()
if ak then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.gamemodes.option_is("rain","none")then return end
local total=a3()
if total<O then O=total end
if total>O then
O=total
U=0
return
end
U=U+1
if U<a8 then return end
ak=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("LIGHT RAIN"),OF.lang.t("The course ran dry"))
end
end
function mode.drought_step()aj()return ak end
function mode.streak_state(kind,bx,bz)
if kind~=nil then P.kind,P.award,X=kind,bx or 0,bz or 0 end
return P.kind,P.award,X
end
function mode.scenery()
OF.util.coin_fever_watch()
aj()
aJ()
local place=aI()or aT()
if place==nil then
OF.gamemodes.hide_token("rushlead")
return
end
OF.gamemodes.mark_place("rushlead",E_MODEL_STAR,place,0x0400)
end
function OF.gm_coinrush_marker()
return OF.gamemodes.tokens["rushlead"]
end
local function sweep()
OF.util.coin_sweep(aN)
aN={}
end
function mode.cleanup()
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,aD,false)
aA()
OF.rules.give_back("interactions","coinrush")
OF.util.coin_fever_reset()
J=0
R=0
P.kind,P.award=nil,0
ab=0
X=0
az=0
U=0
O=0
ak=false
T,N,ad=nil,nil,0
if OF.util.is_host()then
OF.util.publish(ay,nil)
OF.util.publish(ao,nil)
end
sweep()
aE()
end
local bf=90
local function aR()
local bl=a7()
local bh=bl~=nil and bl.localIndex==0
if bh and not aL then
OF.gamemodes.round_sound_throttled("rushlead",bf,OF.sounds.WARN)
end
aL=bh
end
function mode.update()
local m=gMarioStates[0]
if m~=nil then
local bn=m.hurtCounter or 0
if bn>az then OF.gm_coinrush_robbed()end
az=bn
end
mode.adopt_score()
if J~=aa(0)then
OF.util.publish_row(0,"ofScore",J)
R=J
end
aR()
end
function mode.rejoin_fresh()
J,R=0,0
P.kind,P.award=nil,0
end
function mode.adopt_score()
local had=math.floor(tonumber(aa(0))or 0)
if had>R then
J=J+(had-R)
R=had
end
end
function mode.terms()
if mode.pool_on()then return OF.lang.t("the most coins once the pool is picked up")end
return OF.lang.fill("first to @ coins - the most on the clock",
tostring(math.floor(ag())))
end
function mode.pool_on()
return OF.gamemodes.option_now("pool")=="pool"and not OF.gamemodes.option_is("rain","none")
end
function mode.on_timeout()
if OF.teams.in_play()then
local bo=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(bo))
return
end
local ae,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)return aa(entry.localIndex)end)
if ae==nil or ae<=0 then
OF.gamemodes.finish("Nobody found a coin.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ each.",nil,ae)
elseif ae==1 then
OF.gamemodes.finish("@ wins with 1 coin.",names[1],names[1],ae)
else
OF.gamemodes.finish("@ wins with @ coins.",names[1],names[1],ae)
end
end
function mode.finish_pool()
if OF.teams.in_play()then
local bp=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(bp))
return
end
local ah,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)return aa(entry.localIndex)end)
if ah==nil or ah<=0 then
OF.gamemodes.finish("The pool is gone and nobody kept a coin.")
elseif#names>1 then
OF.gamemodes.finish("The pool is gone - a draw at @ each.",nil,ah)
else
OF.gamemodes.finish((ah==1 and"The pool is gone - @ wins with 1 coin."or"The pool is gone - @ wins with @ coins."),names[1],names[1],ah)
end
end
function mode.hud()
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,aD,true)
local bq=tonumber(gGlobalSyncTable[ao])
local bi=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if bq~=nil and bq<=0 then
bi("pool",OF.lang.t("Pool empty"),{prio=70,tone="warn"})
if not aM and OF.util.asks(OF.hud,"banner")then
aM=true
OF.hud.banner("roundstate",OF.lang.t("LAST COINS"),OF.lang.t("The last coin ends it"))
end
end
local _,bj=aI()
if bj~=nil and bj.localIndex==0 then
bi("lead",OF.lang.t("You lead"),{prio=60,tone="target"})
end
end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="battle",name="Coin Battle",help="SMB3's battle: a fixed pool, a hit spills half",
sets={pool="pool",spill="half"}},
{key="sky",name="Sky Coins",help="coins hang in the air in a downpour",
sets={drop="float",rain="heavy"}},
{key="chaos",name="Chaos",help="black coins, Coin Fever and streaks",
sets={black="on",fever="on",streak="on"}},
}
local function aZ(m,bD,aU)
if m==nil or m.playerIndex~=0 then return end
if aU~=INTERACT_COIN then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.my_role()~=G then return end
J=math.max(0,J+OF.util.coin_score(bD,P))
end
OF.gamemodes.hook("coinrush",HOOK_ON_INTERACT,aZ)
local function bB()
ab=ab+1
if ab<OF.util.COIN_EVERY then return end
ab=0
local wanted=aX()
if OF.gamemodes.option_is("rain","none")then
if not ak then return end
wanted=ax.thin
end
if N~=nil then
if N<=0 then return end
local aV={}
for k,v in pairs(wanted)do aV[k]=v end
aV.coins=math.min(wanted.coins or OF.util.COIN_BURST,N)
wanted=aV
end
local here=OF.gamemodes.here_place(0)
local a_={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.gamemodes.in_place_room(here,entry.localIndex)then
table.insert(a_,entry)
end
end
local spots=mode.arenaSpots
if spots~=nil and#spots>0 then
local a0={spots=spots}
for k,v in pairs(wanted)do a0[k]=v end
wanted=a0
end
local br=OF.util.coin_rain(aN,a_,wanted)
if N~=nil and br>0 then
N=math.max(0,N-br)
OF.util.publish(ao,N)
end
end
function mode.pool_spent()
return N~=nil and N<=0 and OF.util.coin_live(aN)==0
end
function mode.pool_for(count)
return aQ*math.max(1,tonumber(count)or 1)
end
function mode.host_update()
if T==nil and mode.pool_on()then
ad=#OF.gamemodes.with_role(G)
T=mode.pool_for(ad)
N=T
OF.util.publish(ao,N)
elseif T~=nil then
local a4=#OF.gamemodes.with_role(G)
if a4>ad then
local more=aQ*(a4-ad)
ad=a4
T,N=T+more,(N or 0)+more
OF.util.publish(ao,N)
end
end
bB()
OF.util.coin_fever_host(OF.gamemodes.with_role(G))
if mode.pool_spent()then
mode.finish_pool()
return
end
local target=ag()
if OF.teams.in_play()then
for _,bs in ipairs(OF.teams.LIST)do
if OF.teams.score(bs.key)>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(bs))
return
end
end
return
end
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)return aa(entry.localIndex)end)
if type(best)~="number"or best<target then return end
if#names>1 then
OF.gamemodes.finish((best==1 and"A draw at 1 coin each."or"A draw at @ coins each."),nil,tostring(best))
elseif best==1 then
OF.gamemodes.finish("@ won with 1 coin.",names[1],names[1],tostring(best))
else
OF.gamemodes.finish("@ won with @ coins.",
names[1],names[1],tostring(best))
end
end
local a5=190
function OF.gm_coinrush_spill_spot(x,z,k,n,bg)
if(bg or 0)<=0 then return x,z end
local a=(k-1)*2*math.pi/math.max(1,n)
return x+math.cos(a)*bg,z+math.sin(a)*bg
end
function OF.gm_coinrush_robbed()
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.my_role()~=G then return end
if X>0 then return end
if J<=0 then return end
local bt=OF.gm_coinrush_drop(J)
X=aK
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local bC=OF.gamemodes.option_is("drop","float")and a5 or 0
local aw=0
for k=1,bt do
local x,z=OF.gm_coinrush_spill_spot(m.pos.x,m.pos.z,k,bt,bC)
if OF.util.coin_put(aN,x,m.pos.y+60,z)then
aw=aw+1
end
end
if aw==0 then return end
J=J-aw
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal","-"..tostring(aw),nil,{tone="bad"})
end
OF.gamemodes.cue("bad")
end
OF.gamemodes.hook("coinrush",HOOK_ON_PVP_ATTACK,function(aW,a9,bu)
if a9==nil or a9.playerIndex~=0 then return end
if aW==nil or aW.playerIndex==0 then return end
OF.gm_coinrush_robbed()
end)
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,ag())
end
mode.target_now=ag
function mode.pauseControls()
if OF.gamemodes.option_is("spill","none")then
return OF.pause.walking({attack=OF.lang.t("Punch a player - it costs them nothing")})
end
return OF.pause.walking({attack=OF.lang.t("Punch a player - coins spill out")})
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
mode.contract={
respawn="team",
syncKeys={"ofM_RushPool","ofM_RushTarget"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Every coin you touch is a point; a punch spills the other's coins. The most coins wins.",
}
OF.gamemodes.register(mode)
