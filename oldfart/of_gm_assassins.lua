OF=OF or{}
local aQ=5*30
local ak=1200
local aG=60
local a1=15
local J="hunting"
local aR="out"
local R=nil
local aa=nil
local P=0
local G=0
local ax=nil
local U=0
local N={}
local aC=0
local ag=0
local a2=4
local aL={five=5*30,three=3*30,ten=10*30}
local function aS()
local bu=OF.gamemodes.option_now("penalty")
return aL[bu]or aQ
end
local function ay()
return OF.gamemodes.option_now("heartbeat")~="off"
end
local aq="ofAssassinsAssign"
local function a0(aY)
local bz=OF.util.local_from_global(aY)
local bA=bz~=nil and gNetworkPlayers[bz]or nil
return(bA~=nil and bA.name)or"somebody"
end
local function aH(al)
local had=R
R=al
if had~=nil and had~=al and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("NEW TARGET"),a0(al),{side="us"})
end
end
local function X(aD,fields)
if aD==nil then return end
local bw=OF.util.local_from_global(aD)
if bw==nil then return end
if bw==0 then
if fields.t~=nil then
aH(fields.t)
end
if fields.h~=nil then aa=fields.h end
return
end
if not OF.util.is_host()then return end
fields.ofp=aq
OF.util.send_to_player(bw,OF.packet_stamp(fields))
end
local function av(aZ)
for k,bF in ipairs(N)do
if bF==aZ then return k end
end
return nil
end
local function aj()
local n=#N
for k=1,n do
local bG=N[k]
local bd=N[(k%n)+1]
local bf=N[((k-2)%n)+1]
X(bG,{t=bd,h=bf})
end
end
local function aF(a_)
local a5=av(a_)
if a5==nil then return end
local n=#N
if n<=2 then
table.remove(N,a5)
return
end
local bk=((a5-2)%n)+1
local bl=(a5%n)+1
local a6=N[bk]
local a7=N[bl]
table.remove(N,a5)
X(a6,{t=a7})
X(a7,{h=a6})
end
OF.gamemodes.hook("assassins",HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=aq then return end
if data.from~=0 then return end
if type(data.r)=="number"and data.r~=OF.packet_round()then return end
if OF.util.asks(OF.pass,"settled")and OF.pass.settled()
and not OF.pass.is_mine(data.pk)then
return
end
if type(data.t)=="number"then
aH(data.t)
end
if type(data.h)=="number"then aa=data.h end
end)
local aO,az={},{}
local function a3(bj)
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local bB=entry.localIndex
local yes=bj~=nil and bj[bB]or nil
if yes==nil then yes=OF.gamemodes.in_contention(bB)end
if yes then
list[#list+1]=entry
end
end
return list
end
local am="asout"
local ah={}
local function aT(aw,O)
local bq=O~=nil and gNetworkPlayers[O]or nil
local me=gNetworkPlayers[0]
if bq~=nil and me~=nil and O~=0 then
OF.util.send_to_player(O,OF.packet_stamp({ofp=am,
g=bq.globalIndex,v=me.globalIndex,s=aw and 1 or 0}))
end
OF.gamemodes.set_role(0,aR)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
if O~=nil and O~=0 and OF.util.asks(OF.replay,"start_catch")then
OF.replay.start_catch(O)
end
ax=aw and"Your target got you first"or"Your hunter found you"
R=nil
aa=nil
G=0
end
local function aA(aM)
P=math.max(P,math.floor(tonumber(OF.util.row_score(gPlayerSyncTable[0]))or 0))
P=P+1
OF.util.publish_row(0,"ofScore",P)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",aM and OF.lang.t("SELF-DEFENCE")or OF.lang.t("CONTRACT"),
nil,{tone="good"})
end
OF.gamemodes.cue("good")
end
local function aN(aU,a8,bo)
if aU==nil or a8==nil then return end
if not OF.gamemodes.is_running()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="assassins"then return end
local T=aU.playerIndex
local ad=a8.playerIndex
if T==nil or ad==nil then return end
if T==ad then return end
if ad==0 and OF.gamemodes.role(0)==J then
local br=gNetworkPlayers[T]
local ao=br~=nil and br.globalIndex or nil
if ao~=nil then
if ao==aa then
aT(false,T)
elseif ao==R then
aT(true,T)
end
end
end
if T==0 and OF.gamemodes.role(0)==J then
local bs=gNetworkPlayers[ad]
local ap=bs~=nil and bs.globalIndex or nil
if ap~=nil and OF.gamemodes.role(ad)==J then
if ap==R or ap==aa then
local _=ap
else
G=aS()
OF.gamemodes.cue("bad")
end
end
end
end
OF.gamemodes.hook("assassins",HOOK_ON_PVP_ATTACK,aN)
local function aV(data)
local me=gNetworkPlayers[0]
if me==nil or data.g~=me.globalIndex then return false end
local current=OF.gamemodes.current()
if current==nil or current.key~="assassins"then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=J then return false end
if ah[data.v]then return false end
ah[data.v]=true
aA(data.s==1)
return true
end
OF.packet_kind(am,{round=true,fields={g="gi",v="gi",s="int"}},
aV)
local function ab()
if not ay()then return 0 end
if aa==nil then return 0 end
local bC=OF.util.local_from_global(aa)
if bC==nil then return 0 end
local bg=OF.gamemodes.distance(0,bC)
if bg==nil or bg>ak then return 0 end
return 1-math.min(1,bg/ak)
end
local function aK()
if not ay()then U=0;return end
local aW=ab()
if aW<=0 then U=0;return end
local bh=math.floor(aG-(aG-a1)*aW)
U=U+1
if U>=bh then
U=0
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_CLOCK)
end
end
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
key="assassins",
bonking=true,
name="Assassins",
blurb="everybody has a target, and a hunter",
aims={[J]=
"Hunt your one target. Only your hunter may hit you back."},
how="Everybody gets a private target.\n"
.."Nobody is told who has them.\n"
.."Hit your target: they are out and you inherit their target.\n"
.."Hit your own hunter back: allowed - that is self-defence.\n"
.."Hit anybody else and you are held for it.\n"
.."Your own heartbeat quickens when your hunter is close.\n"
.."Last two standing (four or fewer: the last one),\n"
.."or most contracts on the clock.",
minPlayers=2,
hackOk=true,
maps={"cotmc"},
mainCourses=true,
roomsOut={
{level=LEVEL_CCM,area=2},{level=LEVEL_TTM,area=2},
{level=LEVEL_JRB,area=2},{level=LEVEL_DDD,area=1},
{level=LEVEL_RR,area=1},{level=LEVEL_SL,area=2},
{level=LEVEL_THI,area=3},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_THI,area=2},{level=LEVEL_TTC,area=1},
{level=LEVEL_SSL,area=2},
{level=LEVEL_JRB,area=1},{level=LEVEL_CCM,area=1},
{level=LEVEL_WDW,area=1},{level=LEVEL_TTM,area=1},
},
room={sweep={"cannons"}},
defaultLimit=240,
target={name="seconds on the clock",
asks="How many seconds the round runs",
clock=true,
default=240,min=120,max=600,step=30},
music=SEQ_LEVEL_SPOOKY,
teams=false,
resultsBy="survival",
options={
{key="penalty",name="How long a wrong swing holds you",
help="the cost of hitting somebody who is not your contract",
choices={
{key="five",name="five seconds",help="the usual hold"},
{key="three",name="three seconds",help="forgiving"},
{key="ten",name="ten seconds",help="costly"},
}},
{key="heartbeat",name="Hunter warning",
help="a pulse that quickens as your hunter closes in",
choices={
{key="on",name="on",help="you feel your hunter coming"},
{key="off",name="off",help="no warning at all - a harder, quieter round"},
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
help="the seconds before you were caught, from their side",
choices={
{key="on",name="on",
help="plays as you go out - B skips it"},
{key="off",name="off",
help="straight to watching"},
}},
},
}
function mode.listLabel(aI)
if R==nil or aI==0 then return nil end
if not OF.gamemodes.in_contention(0)then return nil end
local bD=gNetworkPlayers[aI]
if bD~=nil and bD.globalIndex==R then return"Your target",255,75,62 end
return nil
end
function mode.setup(players,bx)
local order={}
for _,entry in ipairs(players)do
if entry.np~=nil then table.insert(order,entry.np.globalIndex)end
end
for i=#order,2,-1 do
local j=math.random(i)
order[i],order[j]=order[j],order[i]
end
N=order
aC=0
ag=#order
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,J)
end
aj()
OF.util.report(OF.rules.lend("interactions","assassins",
PLAYER_INTERACTIONS_PVP))
end
local function aB(ae)
local n=#N
if n<2 then
table.insert(N,ae)
aj()
return
end
local at=math.random(n)
local a9=N[at]
local ba=N[(at%n)+1]
table.insert(N,at+1,ae)
ag=math.max(ag,#N)
X(a9,{t=ae})
X(ae,{t=ba,h=a9})
X(ba,{h=ae})
end
function mode.late_join(a4)
local bE=gNetworkPlayers[a4]
if bE==nil then return nil end
aB(bE.globalIndex)
return J
end
function mode.rejoin(aJ)
if not OF.util.is_host()then return false end
if OF.gamemodes.role(aJ)~=J then return false end
local np=gNetworkPlayers[aJ]
if np==nil then return false end
local bn=av(np.globalIndex)
if bn==nil then
aB(np.globalIndex)
return true
end
local n=#N
if n>=2 then
X(np.globalIndex,{t=N[(bn%n)+1],h=N[((bn-2)%n)+1]})
end
return true
end
function mode.on_start()
G=0
ah={}
U=0
P=0
OF.util.publish_row(0,"ofScore",0)
ax=nil
end
function mode.out_cause()return ax end
function mode.update()
if OF.gamemodes.role(0)~=J then return end
if G>0 then G=G-1 end
aK()
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if G>0 and OF.gamemodes.role(0)==J then OF.input.hold(m)end
end
mode.penalty=function(bt)
if bt~=nil then G=bt end
return G
end
local bb={0,5}
local function aE()
local at=bb[aC+1]
if at==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if(tonumber(OF.gamemodes.since_start())or 0)<at then return end
aC=aC+1
if#N>=2 then aj()end
end
mode.redeal_step=aE
function mode.host_update()
aE()
for key in pairs(aO)do aO[key]=nil end
for key in pairs(az)do az[key]=nil end
local k=1
while k<=#N do
local gi=N[k]
local li=OF.util.local_from_global(gi)
local bi=(li==nil)or(OF.gamemodes.role(li)==aR)
if not bi then
local yes=OF.gamemodes.in_contention(li)
aO[li]=yes
bi=not yes
end
if bi then
aF(gi)
else
az[gi]=true
k=k+1
end
end
local ai=a3(aO)
for _,entry in ipairs(ai)do
local bp=entry.np or gNetworkPlayers[entry.localIndex]
if bp~=nil and not az[bp.globalIndex]then
aB(bp.globalIndex)
az[bp.globalIndex]=true
end
end
if#ai==0 then
OF.gamemodes.abandon("Nobody was left hunting.")
elseif#ai==1 then
OF.gamemodes.finish("@ won.",
ai[1].np.name,ai[1].np.name)
elseif#ai==2 and ag>a2 then
OF.gamemodes.finish("@ and @ won.",
{names={ai[1].np.name,ai[2].np.name}},
ai[1].np.name,ai[2].np.name)
end
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(OF.gamemodes.participants(),
function(entry)
local row=gPlayerSyncTable[entry.localIndex]
return OF.util.row_score(row)
end)
if best==nil or best==0 then
OF.gamemodes.finish("Time - nobody completed a contract.")
elseif#names>1 then
OF.gamemodes.finish(best==1 and"Time - a draw at 1 contract each."
or"Time - a draw at @ contracts each.",nil,tostring(best))
else
OF.gamemodes.finish(best==1 and"Time - @ won with 1 contract."
or"Time - @ won with @ contracts.",names[1],names[1],tostring(best))
end
end
function mode.terms()
return OF.lang.t("the last two (one if four or fewer), or most contracts on the clock")
end
function mode.hud()
if OF.gamemodes.role(0)~=J then return end
if not OF.util.asks(OF.hud,"state_line")then return end
local aP=OF.hud.state_line
if G>0 then
aP("held",OF.lang.t("Held"),{prio=80,tone="bad",
figure=math.ceil(G/30)})
end
local aX=ab()
if aX>=0.66 then
aP("hunter",OF.lang.t("Hunter close"),{prio=85,tone="bad",urgent=true})
elseif aX>0 then
aP("hunter",OF.lang.t("Hunter near"),{prio=70,tone="warn"})
end
if R~=nil and OF.gamemodes.in_contention(0)then
aP("target",OF.lang.fill("Target @",OF.util.display_name(a0(R))),
{prio=50,tone="target"})
end
end
function mode.cleanup()
OF.rules.give_back("interactions","assassins")
R=nil
aa=nil
P=0
G=0
ah={}
U=0
N={}
ag=0
end
function mode.my_target()return R end
function mode.my_hunter()return aa end
function mode.my_contracts()return P end
function mode.penalty_left()return G end
function mode.ring_size()return#N end
function mode.ring_peak()return ag end
function mode.ring_at(i)return N[i]end
function mode.heartbeat_now()return ab()end
mode.hear_out=aV
mode.PACKET_OUT=am
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch your target")})
end
mode.contract={
leaves=function(_,_)end,
death="none",
endStats={},
controls={
{button="Stick",text="run"},
{button="B",text="punch your target"},
},
rules="Everybody has a secret target. Hit yours to take their target; hit your own hunter back in "
.."self-defence. Hit anybody else and you are held. Last two standing (the last one in four or fewer), or most contracts on the clock.",
}
OF.gamemodes.register(mode)
