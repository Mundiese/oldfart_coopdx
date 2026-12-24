OF=OF or{}
local G="alive"
local ab="out"
local av=3
local aB={three=3,one=1,two=2,five=5}
local aO=0x880
local aK=60
local function aW()
return OF.util.optional("get_global_timer",0)or 0
end
local function ad()
return aB[OF.gamemodes.option_now("lives")or"three"]
or av
end
local function aL()
return OF.gamemodes.with_role(G)
end
local function aM(aP)
return OF.gamemodes.in_contention(aP)
end
local function X()
local list={}
for _,entry in ipairs(aL())do
if aM(entry.localIndex)then table.insert(list,entry)end
end
return list
end
local function aj(aQ)
local row=gPlayerSyncTable[aQ]
local score=OF.util.row_score(row)
if type(score)~="number"then return 0 end
return score
end
local function ai(aR)
local row=gPlayerSyncTable[aR]
local a0=row~=nil and row.ofOitcKills or 0
if type(a0)~="number"then return 0 end
return a0
end
local N=0
local al=false
local ah=nil
local ax=nil
local J=0
local P=false
local aq=0
local aa=-9999
local ag=0
local am=false
local T=0
local ak=20*30
local R={key="ofM_OitcPts",pts=nil,seen={},heard=0}
local mode={
key="oitc",
tagRule="shooter",
noLeaderMark=true,
name="One in the Chamber",
blurb="one round, no reload - land a kill and you get another",
how="One round in the rifle and no reload.\n"
.."Land a kill - rifle or knife - and get one more round.\n"
.."Twenty seconds empty and the round comes back.\n"
.."Three lives. Go down a third time and you watch.\n"
.."Last player alive wins.\n"
.."On the clock, most lives left; ties go to most kills.\n"
.."Kills and outlasting both score; the best score wins.",
aims={[G]="One round. Land a kill and get another."},
minPlayers=2,
hackOk=true,
maps="surveyed",
roomsOut={
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1},
{level=LEVEL_RR,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=1},
{level=LEVEL_SSL,area=2},{level=LEVEL_COTMC,area=1},
{level=LEVEL_CASTLE_GROUNDS,area=1},
},
spreadOpening=true,
surveyKeys={"points"},
openCourses=true,
room={sweep={"cannons"},
rules={bubble=0,interactions=PLAYER_INTERACTIONS_PVP}},
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
resultsBy="survival",
saysOut=true,
lensRole=ab,
defaultLimit=180,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=false,
options={
{key="lives",name="Lives",
help="how long it takes to put somebody out",
choices={
{key="three",name="three lives",
help="the usual round"},
{key="one",name="one life",
help="sudden death - the first kill settles it"},
{key="two",name="two lives",
help="one mistake forgiven rather than two"},
{key="five",name="five lives",
help="a longer war of attrition for a small lobby"},
}},
{key="scoring",name="Winner",
help="the last one standing, or the highest score",
choices={
{key="last",name="last one standing",
help="on the clock, the most lives left"},
{key="survive",name="highest score",
help="a kill is two points, outlasting a player one"},
}},
{key="medals",name="Medals",
help="Excellent and Humiliation, told to the two players involved",
choices={
{key="on",name="on",
help="two kills in three seconds; a kill with the knife"},
{key="off",name="off",
help="a kill is a kill, nothing more said"},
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
{key="killcam",name="Kill cam",
help="the seconds before you went down, from their side",
choices={
{key="on",name="on",
help="no extra wait - it plays through the death"},
{key="off",name="off",
help="you watch yourself fall, as before"},
}},
},
}
function mode.pauseControls()
return OF.shooter.kit_controls(mode)
end
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
end
local function ay()
OF.shooter.set_stands_down(function()
if J>0 then return false end
local now=aW()
if now~=aa then
aa=now
OF.gamemodes.round_sound(SOUND_MENU_CLICK_FILE_SELECT)
end
return true
end)
end
function mode.on_start()
if OF.util.asks(OF.terrain,"mode_fire")then OF.terrain.mode_fire()end
ay()
N=ad()
J=1
T=0
P=false
aq=0
aa=-9999
ag=OF.shooter.kill_seq()
am=false
R.pts,R.seen,R.heard=nil,{},0
al=false
mode.livesShown=false
if OF.gamemodes.role(0)==G then
OF.util.publish_row(0,"ofScore",N)
OF.util.publish_row(0,"ofOitcKills",0)
mode.livesShown=true
end
ah=N
ax=nil
end
function mode.lives_for_a_latecomer()
if mode.livesShown==true then return false end
if OF.gamemodes.role(0)~=G then return false end
local row=gPlayerSyncTable[0]
local most=ad()
local aC=nil
for _,entry in ipairs(X())do
if entry.localIndex~=0 then
local l=aj(entry.localIndex)
if l>0 and(aC==nil or l<aC)then aC=l end
end
end
N=math.max(1,math.min(most,aC or most))
ah=most
mode.livesShown=true
OF.util.publish_row(0,"ofScore",N)
if row==nil or type(row.ofOitcKills)~="number"then OF.util.publish_row(0,"ofOitcKills",0)end
return true
end
function mode.late_join(aS)
OF.gamemodes.set_role(aS,G)
return G
end
mode.seat={
score="lives",
take=function(aD)
return string.format("%.0f,%.0f",aj(aD),ai(aD))
end,
give=function(aT,kept,a6)
if a6=="back"and type(kept)=="string"then OF.gamemodes.seat_send(aT,kept)end
end,
}
function mode.take_back()
if al then return false end
local text=OF.gamemodes.seat_back(0)
if text==nil then return false end
local l,k=string.match(text,"^(%d+),(%d+)$")
if l==nil then return false end
al=true
N=math.max(1,math.min(ad(),tonumber(l)))
ah=ad()
mode.livesShown=true
OF.util.publish_row(0,"ofScore",N)
OF.util.publish_row(0,"ofOitcKills",tonumber(k))
return true
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
end
mode.leadPin={keys=function()return{OF.shooter.SPAWN_KEY}end}
function mode.death_place()
return OF.shooter.ffa_respawn_point()
end
local function aE()
return OF.gamemodes.role(0)==ab
end
function mode.weapon(a7)
if OF.gamemodes.role(a7 or 0)==ab then return nil end
return"rifle"
end
local function O()
return OF.gamemodes.option_is("scoring","survive")
end
local function aw(text)
local list={}
if type(text)~="string"then return list end
for g,n in text:gmatch("(%d+):(%d+)")do list[tonumber(g)]=tonumber(n)end
return list
end
local aF,aG=nil,{}
local function aX(aU)
local a8=gNetworkPlayers[aU]
if a8==nil then return 0 end
local text=gGlobalSyncTable[R.key]
if text~=aF then aF,aG=text,aw(text)end
return aG[a8.globalIndex]or 0
end
local function ao()
if not O()then return end
if R.pts==nil then
local az=gGlobalSyncTable[R.key]
R.pts=aw(az)
if type(az)=="string"and az~=""then
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
local g=entry.np and entry.np.globalIndex
if g~=nil then R.seen[g]=true end
end
end
end
local changed=false
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
local g=entry.np and entry.np.globalIndex
if g~=nil and not R.seen[g]then
R.seen[g]=true
for _,a1 in ipairs(X())do
local sg=a1.np and a1.np.globalIndex
if sg~=nil then
R.pts[sg]=(R.pts[sg]or 0)+1
changed=true
end
end
end
end
if changed then
local out={}
for g,n in pairs(R.pts)do table.insert(out,{g,n})end
table.sort(out,function(a,b)return a[1]<b[1]end)
for i,pair in ipairs(out)do out[i]=pair[1]..":"..pair[2]end
OF.util.publish(R.key,table.concat(out," "))
end
end
local function aN(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.util.asks(OF.input,"pressed")or not OF.input.pressed(L_JPAD)then
return
end
if OF.spectate.is_active()then
OF.spectate.stop()
am=false
return
end
local best=nil
for _,entry in ipairs(X())do
if entry.localIndex~=0 then best=entry;break end
end
if best==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
am=OF.spectate.start(network_global_index_from_local(best.localIndex))
==true
end
local function a2(reason)
OF.gamemodes.set_role(0,ab)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
ax=reason
end
local function aV()
N=math.max(N-1,0)
OF.util.publish_row(0,"ofScore",N)
if N<=0 then
a2("You are out of lives")
return true
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("DOWN"),
OF.lang.plural(N,"1 life left","@ lives left"),{quiet=true})
end
OF.gamemodes.cue("bad")
return false
end
OF.gamemodes.hook("oitc",HOOK_ON_PVP_ATTACK,function(aA,ap,a4)
if aA==nil or ap==nil then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ap.playerIndex==0 then
ap.health=aO
ap.hurtCounter=0
local an=gNetworkPlayers[aA.playerIndex]
if an~=nil and an.connected then OF.shooter.punched(an.globalIndex)end
end
if aA.playerIndex==0 and OF.util.can_play(0)and not aE()then
local np=gNetworkPlayers[ap.playerIndex]
if np~=nil and np.connected and type(np.globalIndex)=="number"then
OF.shooter.put_down(np.globalIndex,true,nil,{punch=true})
end
end
end)
function mode.update()
local m=gMarioStates[0]
if m==nil then return end
if aE()then
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then aN(m)end
return
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
mode.take_back()
mode.lives_for_a_latecomer()
if P then
local group=OF.util.action_group(m.action)
if group~=OF.util.action_group(ACT_GROUP_CUTSCENE)then
P=false
m.invincTimer=aK
J=1
end
end
local a_=0
if OF.util.asks(OF.cheats,"rifle_cooldown")then
a_=OF.cheats.rifle_cooldown()
end
local a5=a_>0 and aq<=0
aq=a_
if a5 then
m.invincTimer=0
J=math.max(J-1,0)
if OF.util.asks(OF.shooter,"shot_feedback")then OF.shooter.shot_feedback(m)end
end
local seq=OF.shooter.kill_seq()
if seq>ag then
local aY=seq-ag
ag=seq
J=J+aY
OF.util.publish_row(0,"ofOitcKills",ai(0)+aY)
end
if J>0 then
T=0
else
T=T+1
if T>=ak then
T=0
J=1
OF.gamemodes.round_sound(SOUND_MENU_CLICK_FILE_SELECT)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("RELOADED"),nil,{quiet=true})
end
end
end
end
function OF.gm_oitc_refill_in()
if J>0 then return nil end
return ak-T
end
function mode.before_mario_update(m)
if not aE()then return end
OF.gamemodes.set_ghost(true)
end
OF.gamemodes.hook("oitc",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G then return end
P=true
aV()
end)
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
ao()
local aH=X()
if O()and#aH<=1 and#OF.gamemodes.still_here()>1 then
mode.finish_on_score()
return
end
if#aH==1 and#OF.gamemodes.still_here()>1 then
OF.gamemodes.finish("@ won.",aH[1].np.name,
aH[1].np.name)
elseif#aH==0 then
OF.gamemodes.finish("Everyone went down at once.")
end
end
function mode.still_winnable()
return#X()>=1
end
function mode.terms()
local a3=aB[OF.gamemodes.option_showing(mode.key,"lives")
or"three"]or av
if OF.gamemodes.option_showing(mode.key,"scoring")=="survive"then
return OF.lang.plural(a3,"one round, 1 life - highest score wins",
"one round, @ lives - highest score wins")
end
return OF.lang.plural(a3,"one round, 1 life - most lives left",
"one round, @ lives - most lives left")
end
mode.KILL_POINTS=2
function mode.score_of(aI)
return ai(aI)*mode.KILL_POINTS+aX(aI)
end
function mode.finish_on_score()
local best,names=OF.gamemodes.best_of(OF.gamemodes.played(),
function(entry)return mode.score_of(entry.localIndex)end,false,
function(entry)
return ai(entry.localIndex)*1000+aj(entry.localIndex)
end)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish(best==1 and"A draw at 1 point each."or"A draw at @ points each.",
nil,tostring(best))
else
OF.gamemodes.finish(best==1 and"@ won with 1 point."or"@ won with @ points.",
names[1],names[1],tostring(best))
end
end
function mode.on_timeout()
if O()then
mode.finish_on_score()
return
end
local best,names=OF.gamemodes.best_of(X(),
function(entry)return aj(entry.localIndex)end,false,
function(entry)return ai(entry.localIndex)end)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish(best==1 and"Time - a draw at 1 life each."or"Time - a draw at @ lives each.",
nil,tostring(best))
else
OF.gamemodes.finish(best==1 and"@ won with 1 life."or"@ won with @ lives.",
names[1],names[1],tostring(best))
end
end
function mode.standing(aJ)
if OF.gamemodes.role(aJ)==ab then return"OUT"end
if not OF.util.can_play(aJ)then return"AWAY"end
return nil
end
function mode.hud()
if aE()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local aZ=OF.gm_oitc_refill_in()
if aZ~=nil then
OF.hud.state_line("refill",OF.lang.t("Back in"),{prio=70,tone="warn",
figure=math.ceil(aZ/30)})
end
OF.hud.state_line("lives",nil,{prio=50,icons=mode.life_icons()})
end
local ae={most=-1,held=-1,items=nil}
function mode.life_icons()
local most=math.max(ah or N,N)
if ae.items~=nil and ae.most==most and ae.held==N then return ae.items end
local items={}
for i=1,most do
items[i]={icon="pip",tone="ink",empty=i>N}
end
ae.most,ae.held,ae.items=most,N,items
return items
end
function mode.out_cause()return ax end
local U={}
function mode.cluster()
if not O()or not OF.util.asks(OF.hud,"ordinal")then return nil end
local rows={}
for _,entry in ipairs(OF.gamemodes.played())do
rows[#rows+1]={localIndex=entry.localIndex,name=entry.np.name,
value=mode.score_of(entry.localIndex)}
end
if#rows==0 then return nil end
table.sort(rows,function(a,b)
if a.value~=b.value then return a.value>b.value end
return a.name<b.name
end)
local mine=1
for index,row in ipairs(rows)do
if row.localIndex==0 then mine=index end
end
local function plate(row,label)
return{label=label or OF.util.display_name(row.name or""),
score=row.value,localIndex=row.localIndex}
end
U.you=plate(rows[mine],OF.hud.ordinal(mine))
local other=rows[mine==1 and 2 or 1]
U.leader=other~=nil and plate(other)or nil
U.leaderIndex=nil
if rows[2]==nil or rows[1].value>rows[2].value then U.leaderIndex=rows[1].localIndex end
U.target,U.left,U.right=nil,nil,nil
return U
end
function mode.cleanup()
if am and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
am=false
OF.shooter.set_stands_down(nil)
if OF.util.is_host()then
OF.util.publish("ofM_ShootAt",nil)
OF.util.publish(R.key,nil)
end
R.pts,R.seen,R.heard=nil,{},0
N=0
mode.livesShown=false
J=0
P=false
aq=0
T=0
aa=-9999
OF.util.publish_row(0,"ofOitcKills",nil)
return true
end
mode.contract={
syncKeys={"ofM_OitcPts"},
death="fake",
respawn="ffa",
late="watch",
leaves=function(i,why)return i,why end,
endStats={"Score","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="B",text="Knife"},
},
rules="One round in the rifle: a kill gives you another. Three lives each - the last player alive wins.",
}
function mode.end_stat(key,i)
if key=="Score"and O()then return mode.score_of(i)end
if key=="Score"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
