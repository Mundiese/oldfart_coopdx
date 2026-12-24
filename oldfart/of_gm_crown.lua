local ca=OF.bind("obj_scale")
local a2=OF.bind("obj_set_billboard")
OF=OF or{}
local G="on the hunt"
local aO="out"
local cb={never=nil,thirty=30,twenty=20}
local az=0
local al=60
local aV=15
local b0=30
local aP="ofM_CrownTarget"
local bB=0.5
local b1=20
local cy="ofCrownTo"
local bC="ofCrownGave"
local bD="ofCrownDied"
local a9=5
local aa=3
local O={"ofM_Crown","ofM_Crown2","ofM_Crown3"}
local ab={"ofM_CrownStreak","ofM_CrownStreak2","ofM_CrownStreak3"}
local aC={"ofM_CrownNeed","ofM_CrownNeed2","ofM_CrownNeed3"}
local aQ="ofM_CrownActive"
local aW=5
local aU=10
local ah=0
local aD=0
local av={near=false}
local U=0
local aL=0
local am={{},{},{}}
local a_=0
local ad=false
local ae={{},{},{}}
local aw={}
local ai={0,0,0}
local function N()
local cm=gGlobalSyncTable[aQ]
if type(cm)~="number"or cm<1 then return 1 end
return math.min(aa,math.floor(cm))
end
local function bl(cT)
local cn=gGlobalSyncTable[ab[cT]]
if type(cn)~="number"or cn<=0 then return 0 end
return math.floor(math.min(cn,b1)*bB)
end
local function aj(cU)
local co=gGlobalSyncTable[aC[cU]]
if type(co)~="number"or co<=0 then return nil end
return co
end
local function bE(cV)
local cp=gGlobalSyncTable[ab[cV]]
if type(cp)~="number"or cp<0 then return 0 end
return cp
end
local function aq(cW)
local value=gGlobalSyncTable[O[cW]]
if type(value)~="number"then return-1 end
return value
end
local function P(cX)
local target=aq(cX)
if target<0 then return nil end
return OF.util.local_from_global(target)
end
local function X(bV,b2)
for cE=1,N()do
if cE~=b2 and aq(cE)==bV then
return true
end
end
return false
end
local a4={even=1.0,quicker=1.15}
local aS="even"
local bW=32
local function a5()
local cF=a4[OF.gamemodes.option_now("carry")or aS]
if cF==nil then return a4[aS]end
return cF
end
OF.gm_crown_carry_speed=a5
local function cc(cY)
local dc=gNetworkPlayers[0]
return dc~=nil and dc.globalIndex==aq(cY)
end
local function ay()
for cG=1,N()do
if cc(cG)then return cG end
end
return nil
end
local function bf(b3,cz)
if not cz then return 1 end
return math.max(1,math.min(aa,
math.floor((b3 or 0)/a9)))
end
local function bX(b4)
return bf(b4,OF.gamemodes.option_now("balls")=="several")
end
local function aE(cH)
if cH==1 then return"crown"end
return"crown"..cH
end
local bg=0.5
local ao=210
function OF.gm_crown_ball_look()return bg,ao end
local function bY()
for cI=1,N()do
local key=aE(cI)
local aX=P(cI)
local m=aX~=nil and gMarioStates[aX]or nil
local cZ=aX~=nil and gNetworkPlayers[aX]or nil
if m==nil or cZ==nil or m.pos==nil then
OF.gamemodes.hide_token(key)
else
local c_,by,c0=m.pos.x,m.pos.y+ao,m.pos.z
if OF.util.asks(OF.gravplayer,"over_head")then
c_,by,c0=OF.gravplayer.over_head(aX,c_,by,c0,ao)
end
local token=OF.gamemodes.mark_place(key,E_MODEL_BOWLING_BALL,
{x=c_,y=by,z=c0,
level=cZ.currLevelNum,area=cZ.currAreaIndex},0)
if token~=nil then
ca(token,bg)
a2(token)
end
end
end
end
function OF.gm_crown_object(c1)
return OF.gamemodes.tokens[aE(c1 or 1)]
end
local function T()
local value=gGlobalSyncTable[aP]
if type(value)~="number"or value<=0 then return al end
return value
end
local function aA(b5)
local row=gPlayerSyncTable[b5]
return OF.util.row_score(row)
end
local function a6()
local had=math.floor(tonumber(aA(0))or 0)
if had>ah//30 then ah=had*30+ah%30 end
end
local function cq(c2)
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.util.can_play(entry.localIndex)and entry.np~=nil
and not X(entry.np.globalIndex,c2)then
table.insert(list,entry)
end
end
return list
end
local ag={nil,nil,nil}
local function bZ(aM,c3)
if aM[1]==nil then return nil end
local at=ag[c3]
if at~=nil then
local best,bF=nil,nil
for _,entry in ipairs(aM)do
local ba=OF.gamemodes.distance_to_place(at,entry.localIndex)
if ba~=nil and(bF==nil or ba<bF)then
best,bF=entry,ba
end
end
if best~=nil then return best end
end
local cJ=OF.gamemodes.deal_fair(aM,1,"crown")
for _,entry in ipairs(aM)do
if cJ[entry.localIndex]then return entry end
end
return aM[1]
end
local function bx(cA,cB)
local best,aF,bh=nil,nil,nil
for _,entry in ipairs(cA)do
if entry.localIndex~=cB and entry.np~=nil then
local score=aA(entry.localIndex)
local bG=entry.np.globalIndex
if type(bG)=="number"
and(aF==nil or score<aF
or(score==aF and bG<bh))then
best,aF,bh=entry,score,bG
end
end
end
return best
end
local a0=5
local function ap()
if OF.teams.in_play()then return nil end
local every=cb[OF.gamemodes.option_now("cut")or"never"]
if every==nil then return nil end
if#OF.gamemodes.with_role(G,true)+#OF.gamemodes.with_role(aO,true)<a0 then
return nil
end
return every
end
local function bH()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.util.can_play(entry.localIndex)then table.insert(list,entry)end
end
return list
end
local function bI(list,count)
local bJ={}
for c4=1,count do
local w=P(c4)
if w~=nil then bJ[w]=true end
end
local cr={}
for _,entry in ipairs(list)do
if not bJ[entry.localIndex]then table.insert(cr,entry)end
end
if#cr==0 then return nil end
local function bb(bi)
local best=nil
for c5=1,count do
local w=P(c5)
if w~=nil and w~=bi then
local d=OF.gamemodes.distance(w,bi)
if d~=nil and(best==nil or d<best)then best=d end
end
end
return best
end
local pick,aG,bn,bj=nil,nil,nil,nil
for _,entry in ipairs(cr)do
if entry.np~=nil and type(entry.np.globalIndex)=="number"then
local score=aA(entry.localIndex)
local cK=bb(entry.localIndex)or math.huge
local cd=entry.np.globalIndex
local cQ=pick==nil or score<aG
or(score==aG and cK>bn)
or(score==aG and cK==bn and cd<bj)
if cQ then
pick,aG,bn,bj=entry,score,cK,cd
end
end
end
return pick
end
local function aT(count)
local every=ap()
if every==nil then return false end
local cS=math.floor(OF.gamemodes.since_start()/every)
if cS>az then
az=cS
local list=bH()
if#list>1 then
local pick=bI(list,count)
if pick~=nil then
OF.gamemodes.set_role(pick.localIndex,aO)
OF.groups.toast("MODE","@ is cut - lowest on the clock","warn",4,
pick.np.name)
end
end
end
local list=bH()
if#list==1 and list[1].np~=nil then
OF.gamemodes.finish("@ won through every cut.",list[1].np.name,
list[1].np.name)
return true
end
return false
end
function OF.gm_crown_knockout()
return{pick=bI,step=aT,seconds=ap,
cuts=function()return az end,
min=function(n)if n~=nil then a0=n end return a0 end}
end
function OF.gm_crown_dropped_at(cL,b6)
b6=b6 or 1
if cL~=nil then ag[b6]=cL end
return ag[b6]
end
local function aH()
local modes=OF.gamemodes
return not(modes.wantSides==true and modes.BY_KEY.crown~=nil
and modes.sides_wanted(modes.BY_KEY.crown))
end
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
boardTitle="Ball time",
outWord="Cut",
target={auto=function(n,teams,df)
if teams then return 120 end
return OF.util.clamp(OF.gamemodes.round_to(400/n,20),40,120)
end,
name="seconds carrying it",
asks="How many seconds it must be carried",
default=60,
min=20,max=240,step=20},
key="crown",
name="Oddball",
noMatchPoint=true,
blurb="carry it the longest - everybody else wants it",
blurbTeams="carry it the longest - your side keeps the seconds, so pass it on",
aims={[G]="Hit the carrier to take the ball - carrying it scores."},
how="One carries the ball, scoring a second a second.\n"
.."Hit the carrier and it is yours, clock and all.\n"
.."Taking it off a long carrier pays up to ten seconds.\n"
.."First to the target wins; on the clock, the most.",
minPlayers=2,
maps={"bowser3","cotmc","pyramid"},
room={sweep={"cannons"},rules={waterheal=1,knockback=1}},
music=SEQ_LEVEL_BOSS_KOOPA,
defaultLimit=300,
teams=true,
spawnFlips=true,
fourSides=true,
saysOut=true,
scoreIsTime=true,
options={
OF.gamemodes.SIDES_ROW,
{key="carry",name="What carrying the ball does to you",
help="whether the ball moves the player holding it",
choices={
{key="even",name="nothing",
help="the ball is weightless; cover decides the carry"},
{key="quicker",name="quicker",
help="a body length over an arena; a carry is a chase"},
}},
{key="win",name="How it is won",
help="every carry added up, or one carry going the distance",
shownIf=aH,
choices={
{key="seconds",name="most seconds in total",
help="every second carrying it adds up; first to the target wins"},
{key="shine",name="hold it out, unbroken",
help="one unbroken carry clears the bar; each drop shortens it"},
}},
{key="balls",name="How many balls",
help="one ball for the whole lobby, or several smaller fights",
choices={
{key="one",name="one ball",
help="the whole lobby converges on a single carrier"},
{key="several",name="one ball per five players",
help="three at sixteen, scored apart; nobody may hold two"},
}},
{key="cut",name="Knockout",
help="the lowest score is cut on a clock - for 5+ players",
shownIf=aH,
choices={
{key="never",name="nobody is cut",
help="first to the target wins"},
{key="thirty",name="every thirty seconds",
help="the lowest is out; holding a ball at the cut saves you"},
{key="twenty",name="every twenty seconds",
help="the same, faster - for a full lobby"},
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
local a7={}
local aB={}
function mode.targets(cM)
local _=cM
for i=#aB,1,-1 do aB[i]=nil end
for b7=1,N()do
local bK=P(b7)
if bK~=nil and bK~=0 then
local t=a7[b7]or{label="Ball",tone="target",
priority=85,compass="offscreen"}
a7[b7]=t
t.id="ball:"..tostring(b7)
t.player=bK
aB[#aB+1]=t
end
end
return aB
end
local a3=260
function mode.prompt_now()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if ay()~=nil or not OF.util.can_play(0)then return nil end
for c6=1,N()do
local bL=P(c6)
if bL~=nil and bL~=0 then
local d=OF.gamemodes.distance(0,bL)
if d~=nil and d<=a3 then
return"attack","Take the ball"
end
end
end
return nil
end
function mode.may_attack(bM,ce)
if bM==nil or ce==nil then return false end
local function bN(m)
local dd=gNetworkPlayers[m.playerIndex]
return dd~=nil and X(dd.globalIndex,nil)
end
return bN(ce)and not bN(bM)
end
function mode.friendlyFire(bO,cf)
if bO==nil or cf==nil then return false end
return mode.may_attack(bO,cf)
end
function mode.terms()
if OF.gamemodes.option_showing(mode.key,"cut")~=nil
and OF.gamemodes.option_showing(mode.key,"cut")~="never"
and#OF.util.connected_players()>=a0 then
return OF.lang.fill("first to @s, or the last one left",
tostring(math.floor(T())))
end
local cC=OF.gamemodes.option_showing(mode.key,"balls")=="several"
local n=bf(#OF.util.connected_players(),cC)
local current=OF.gamemodes.current()
if current~=nil and current.key==mode.key and OF.gamemodes.state()~=OF.gamemodes.OFF then
n=N()
end
local bP=(n>1)and(tostring(n).." balls")or"it"
if OF.gamemodes.option_showing(mode.key,"win")=="shine"and not OF.teams.in_play()then
return OF.lang.fill("hold @ for @s straight",
bP,tostring(math.floor(T())))
end
return OF.lang.fill("first to @s carrying @",
tostring(math.floor(T())),bP)
end
function mode.setup(players,aN)
if aN~=nil then aN.target=OF.gamemodes.auto_target(mode,players,aN)end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(aP,aN.target or al)
OF.util.report(OF.rules.lend("interactions","crown",
PLAYER_INTERACTIONS_PVP))
local count=bX(#players)
OF.util.publish(aQ,count)
if#players>0 then
local it=OF.gamemodes.deal_it(players,count,false)
local bo=1
for _,entry in ipairs(players)do
if bo>count then break end
if it[entry.localIndex]and entry.np~=nil then
OF.util.publish(O[bo],entry.np.globalIndex)
bo=bo+1
end
end
if bo<=count and players[1]~=nil and players[1].np~=nil then
for s=bo,count do
OF.util.publish(O[s],players[1].np.globalIndex)
end
end
end
local cD=OF.gamemodes.option_is("win","shine")and not OF.teams.in_play()
local cg=aN.target or al
for cs=1,aa do
OF.util.publish(ab[cs],0)
OF.util.publish(aC[cs],(cD and cs<=count)and cg or nil)
end
end
function mode.late_join(cR)
return G
end
function mode.rejoin_fresh()
ah=0
end
function mode.on_start()
av={near=false}
az=0
ah=0
aD=0
U=0
aL=0
a_=0
ad=false
for b8=1,aa do
ae[b8]={}
ai[b8]=0
ag[b8]=nil
aw[b8]=nil
end
end
function mode.cleanup()
OF.rules.give_back("interactions","crown")
az=0
av={near=false}
ah=0
aD=0
U=0
aL=0
ad=false
for bQ=1,aa do
am[bQ]={}
ae[bQ]={}
ag[bQ]=nil
ai[bQ]=0
aw[bQ]=nil
end
if OF.util.is_host()then
OF.util.publish(aP,nil)
OF.util.publish(aQ,nil)
for ct=1,aa do
OF.util.publish(O[ct],-1)
OF.util.publish(ab[ct],nil)
OF.util.publish(aC[ct],nil)
end
end
end
local a8=0x880
local function bp()
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
if(m.health or 0)<a8 then m.health=a8 end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local function bq()
if aD>0 then aD=aD-1 end
if U>0 then U=U-1 end
end
local b_=450
local function br()
local near=false
if ay()~=nil and OF.gamemodes.role(0)==G then
for i=1,MAX_PLAYERS-1 do
if OF.gamemodes.role(i)==G and OF.util.can_play(i)and OF.groups.same_world(i)then
local bR=OF.gamemodes.distance(0,i)
if bR~=nil and bR<=b_ then near=true end
end
end
end
local ch=near and not av.near
if ch then OF.gamemodes.cue("hazard")end
av.near=near
return ch
end
function mode.update()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then bp()end
local every=ap()
if every~=nil and OF.gamemodes.role(0)==G then
OF.gamemodes.tick_down(math.ceil(every-(OF.gamemodes.since_start()%every)))
end
br()
if ay()==nil then return end
if OF.gamemodes.role(0)~=G then return end
a6()
ah=ah+1
if ah%30==0 then
OF.util.publish_row(0,"ofScore",math.floor(ah/30))
end
local rate=a5()
if rate>1.0 then
local m=gMarioStates[0]
if m~=nil then
OF.util.speed_up(m,math.min(m.intendedMag or 0,bW)*rate)
end
end
end
local function bz(bS,ci,cP)
if ci==nil or bS==nil then return end
if ci.playerIndex~=0 then return end
if not OF.gamemodes.is_running()then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="crown"then return end
if ay()==nil then return end
if aD>0 then return end
if U>0 then return end
if OF.gamemodes.role(0)~=G then return end
local ax=bS.playerIndex
if ax==nil or ax==0 then return end
if OF.gamemodes.role(ax)~=G then return end
local np=gNetworkPlayers[ax]
if np==nil or not np.connected then return end
if X(np.globalIndex,nil)then return end
aD=aV
U=b0
aL=aL+1
OF.util.publish_row(0,cy,np.globalIndex)
OF.util.publish_row(0,bC,aL..":"..np.globalIndex)
end
function OF.gm_crown_read_gave(value)
if type(value)=="number"then return value,nil end
if type(value)~="string"then return 0,nil end
local seq,to=string.match(value,"^(%d+):(%d+)$")
if seq==nil then return 0,nil end
return tonumber(seq),tonumber(to)
end
OF.gamemodes.hook("crown",HOOK_ON_PVP_ATTACK,bz)
OF.gamemodes.hook("crown",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if not OF.gamemodes.is_running()then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="crown"then return end
if ay()==nil then return end
if ad then return end
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
ad=true
a_=a_+1
OF.util.publish_row(0,bD,a_)
end)
local function aJ(cu)
ai[cu]=0
local need=aj(cu)
if need~=nil then
OF.util.publish(aC[cu],
math.max(aU,need-aW))
end
end
function mode.host_update()
local count=N()
for R=1,count do
local bs=cq(R)
local J=P(R)
local bt=false
for _,entry in ipairs(bs)do
if entry.localIndex==J then bt=true end
end
if bt and J~=nil then
local m=gMarioStates[J]
local c7=gNetworkPlayers[J]
if m~=nil and m.pos~=nil and c7~=nil then
ag[R]={x=m.pos.x,y=m.pos.y,z=m.pos.z,
level=c7.currLevelNum,area=c7.currAreaIndex}
end
end
ai[R]=ai[R]+1
if ai[R]==1 or ai[R]%30==0 then
OF.util.publish(ab[R],math.floor(ai[R]/30))
end
local pick=(not bt)and bZ(bs,R)or nil
if pick~=nil then
aJ(R)
OF.util.publish(O[R],pick.np.globalIndex)
OF.groups.toast("MODE","The ball was dropped - @ has it now","warn",4,
pick.np.name)
J=pick.localIndex
end
if J~=aw[R]then
aw[R]=J
if J~=nil then
am[R][J]=nil
ae[R][J]=nil
end
end
local aY=false
if J~=nil then
local row=gPlayerSyncTable[J]
local bT=row~=nil and row[bD]or 0
if type(bT)~="number"then bT=0 end
if ae[R][J]==nil then
ae[R][J]=bT
elseif bT>ae[R][J]then
ae[R][J]=bT
local a1=bx(bs,J)
if a1~=nil then
local de=gNetworkPlayers[J]
aJ(R)
aY=true
OF.util.publish(O[R],a1.np.globalIndex)
OF.groups.toast("MODE","@ died with the ball - @ has it now",
"warn",4,
(de~=nil and de.name or""),
a1.np.name)
J=a1.localIndex
end
end
end
if J~=nil and not aY then
local row=gPlayerSyncTable[J]
local cv,aR=OF.gm_crown_read_gave(row~=nil and row[bC]or 0)
if am[R][J]==nil then
am[R][J]=cv
elseif cv>am[R][J]then
am[R][J]=cv
local bu=type(aR)=="number"
and OF.util.local_from_global(aR)or nil
if bu~=nil and bu~=J
and OF.gamemodes.role(bu)==G
and not X(aR,R)then
aJ(R)
OF.util.publish(O[R],aR)
end
end
end
end
if aT(count)then return end
local target=T()
if OF.teams.in_play()then
for _,c8 in ipairs(OF.teams.LIST)do
if OF.teams.score(c8.key)>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner((OF.teams.leader())))
return
end
end
return
end
if OF.gamemodes.option_now("win")=="shine"then
for cw=1,count do
local need=aj(cw)
local w=P(cw)
if need~=nil and w~=nil and gNetworkPlayers[w]~=nil
and math.floor(ai[cw]/30)>=need then
OF.gamemodes.finish("@ won - the ball held unbroken.",
gNetworkPlayers[w].name,gNetworkPlayers[w].name)
return
end
end
return
end
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if aA(entry.localIndex)>=target then
OF.gamemodes.finish("@ won - the ball carried longest.",entry.np.name,entry.np.name)
return
end
end
end
function mode.on_timeout()
if OF.teams.in_play()then
local cN=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(cN))
return
end
local aI,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)return aA(entry.localIndex)end)
if aI==nil or aI<=0 then
OF.gamemodes.finish("Nobody held the ball.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ each.",nil,aI)
else
OF.gamemodes.finish("@ wins with @ seconds.",names[1],names[1],aI)
end
end
local function ak(cx)
return function(tag,aZ,cj)
if OF.util.asks(OF.guard,"repair")
and OF.guard.repair(O[cx])then return end
if cj==aZ then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="crown"then return end
if cx>N()then return end
local c9=gNetworkPlayers[0]
if c9==nil then return end
if cj==c9.globalIndex then
U=0
aD=aV
ad=false
local bounty=bl(cx)
local ck=type(aZ)=="number"and aZ>=0 and OF.util.local_from_global(aZ)or nil
if bounty>0 and OF.teams.in_play()and ck~=nil and OF.teams.same(0,ck)then
bounty=0
end
if bounty>0 then
a6()
ah=ah+bounty*30
OF.util.publish_row(0,"ofScore",math.floor(ah/30))
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal","+"..tostring(bounty).."s",nil,{tone="good"})
end
end
OF.gamemodes.cue("good")
elseif aZ==c9.globalIndex then
U=0
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("BALL TAKEN"),nil,{side="them"})
end
end
end
end
hook_on_sync_table_change(gGlobalSyncTable,O[1],0,ak(1))
hook_on_sync_table_change(gGlobalSyncTable,O[2],0,ak(2))
hook_on_sync_table_change(gGlobalSyncTable,O[3],0,ak(3))
function mode.hud()
if OF.gamemodes.role(0)==aO then
OF.gamemodes.out_banner("Cut")
return
end
local target=T()
local count=N()
local bk=ay()
local cl,word=mode.prompt_now()
if cl~=nil and OF.util.asks(OF.hud,"prompt")then
OF.hud.prompt(cl,OF.lang.t(word),nil,{id="crown"})
end
if not OF.util.asks(OF.hud,"state_line")then return end
local bA=OF.hud.state_line
if bk~=nil then
local cO
if aj(bk)~=nil then
cO=tostring(bE(bk)).."/"..tostring(aj(bk))
else
cO=math.floor(ah/30)
end
bA("mine",OF.lang.t("You have it"),{prio=60,tone="target",figure=cO})
else
local bw,aK,any=nil,nil,false
for da=1,count do
local bU=P(da)
if bU~=nil then
any=true
local bd=OF.gamemodes.distance(0,bU)
if bd~=nil and(aK==nil or bd<aK)then
bw,aK=bU,bd
end
end
end
if bw~=nil then
bA("theirs",OF.lang.fill("@ has it",
OF.util.display_name(gNetworkPlayers[bw].name)),
{prio=50,tone="warn"})
elseif not any then
bA("free",OF.lang.t("Ball free"),{prio=40,tone="target"})
end
end
local every=ap()
if every~=nil then
local left=math.ceil(every-(OF.gamemodes.since_start()%every))
if left<=5 then
bA("cut",OF.lang.t("Cut in"),{prio=70,tone="bad",urgent=true,figure=left})
end
end
end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="shine",name="Keep Away",help="one unbroken carry wins; the ball makes you quicker",
sets={win="shine",carry="quicker"},shownIf=aH},
{key="elimination",name="Elimination",help="several balls, the lowest cut every thirty seconds",
sets={cut="thirty",balls="several"},shownIf=aH},
}
function mode.scenery()
bq()
bY()
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.role(0)==aO then OF.gamemodes.set_ghost(true)end
end
mode.target_now=T
mode.roundKeys={"ofM_Crown","ofM_Crown2","ofM_Crown3"}
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Hit the carrier to take the ball")})
end
function mode.glows(b9)
for db=1,N()do
if P(db)==b9 then return"target"end
end
return nil
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
mode.contract={
respawn="team",
syncKeys={"ofM_Crown","ofM_Crown2","ofM_Crown3","ofM_CrownActive","ofM_CrownNeed",
"ofM_CrownNeed2","ofM_CrownNeed3","ofM_CrownStreak","ofM_CrownStreak2",
"ofM_CrownStreak3","ofM_CrownTarget"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Carry the ball - every second with it counts; hit the carrier to take it. First to the target wins.",
}
OF.gamemodes.register(mode)
