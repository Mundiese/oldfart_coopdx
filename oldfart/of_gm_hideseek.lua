OF=OF or{}
local ai=170
local bB=20*30
local bN={
twenty=bB,ten=10*30,forty=40*30,sixty=60*30,
}
local ba=4
local bU={quarter=ba,third=3,half=2}
local ak=3*60
local ao=nil
local a7=3*30
local ay=2*30
local cm=5*ai
local cn=0.5
local bn={g=120,b=120}
local bS=2
local a1=1
local cO={["a hider"]={team="blue",key="hider"}}
local bo={}
local G="a seeker"
local J="a hider"
local al="out"
local R=0
local aX=false
local X=0
local aE={frozen={},near=false}
local P=0
local aa=nil
local az={}
local function aM()
return OF.gamemodes.role(0)==G
end
local b9=30
local bC={
{key="whole",name="The whole game",
help="every course and the castle, starting on the grounds"},
{key="castle",name="The castle",
help="grounds, inside, courtyard - paintings send you back"},
{key="bob",name="Bob-omb Battlefield",level=LEVEL_BOB},
{key="wf",name="Whomp's Fortress",level=LEVEL_WF},
{key="jrb",name="Jolly Roger Bay",level=LEVEL_JRB},
{key="ccm",name="Cool, Cool Mountain",level=LEVEL_CCM},
{key="bbh",name="Big Boo's Haunt",level=LEVEL_BBH},
{key="hmc",name="Hazy Maze Cave",level=LEVEL_HMC},
{key="lll",name="Lethal Lava Land",level=LEVEL_LLL},
{key="ssl",name="Shifting Sand Land",level=LEVEL_SSL},
{key="ddd",name="Dire, Dire Docks",level=LEVEL_DDD},
{key="sl",name="Snowman's Land",level=LEVEL_SL},
{key="wdw",name="Wet-Dry World",level=LEVEL_WDW},
{key="ttm",name="Tall, Tall Mountain",level=LEVEL_TTM},
{key="thi",name="Tiny-Huge Island",level=LEVEL_THI,area=2},
{key="ttc",name="Tick Tock Clock",level=LEVEL_TTC},
{key="rr",name="Rainbow Ride",level=LEVEL_RR},
{key="cotmc",name="Cavern of the Metal Cap",level=LEVEL_COTMC},
{key="bitdw",name="Bowser in the Dark World",level=LEVEL_BITDW},
{key="bitfs",name="Bowser in the Fire Sea",level=LEVEL_BITFS},
{key="bits",name="Bowser in the Sky",level=LEVEL_BITS},
}
local bb={}
for _,row in ipairs(bC)do
if row.level~=nil and row.help==nil then
row.help="the whole course, every area - the way out is closed"
end
bb[row.key]=row
end
local function where()
local df=OF.util.asks(OF.gamemodes,"option_showing")
and OF.gamemodes.option_showing("hideseek","where")or nil
local row=bb[df or""]
if row==nil or(row.offeredIf~=nil and not row.offeredIf())then return bC[1]end
return row
end
function OF.gm_hideseek_where()
return where()
end
OF.gm_hideseek_WHERE=bC
function OF.gm_single_level_rooms_out(own)
local cache,bX=nil,nil
local function list()
local places=OF.arena~=nil and OF.arena.PLACES or{}
local stamp=#(OF.LEVELS or{})*10000+#places
if cache~=nil and bX==stamp then return cache end
local out={}
for _,row in ipairs(own or{})do out[#out+1]=row end
local bT={}
for _,entry in ipairs(OF.LEVELS or{})do
if entry.custom~=true and entry.level~=nil then bT[entry.level]=true end
if entry.group=="Courses"and(entry.area or 1)>1 then
out[#out+1]={level=entry.level,area=entry.area}
end
end
for _,place in ipairs(places)do
if place.key~=nil and place.level~=nil and bT[place.level]then
out[#out+1]=place.key
end
end
cache,bX=out,stamp
return out
end
return setmetatable({},{
__index=function(_,i)return list()[i]end,
__len=function()return#list()end,
})
end
local function ap()
local now=OF.gamemodes.current()
return now~=nil and now.wholeGame==true
end
local function ah()
local now=OF.gamemodes.current()
return now~=nil and now.key=="hideseek"
end
local function ad(co)
local row=gPlayerSyncTable[co]
return row~=nil and row.ofHsFresh==true
end
local function aY()
return OF.gamemodes.with_role(J,true)
end
local function av()
local list={}
for _,entry in ipairs(aY())do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function T()
return OF.gamemodes.option_is("caught","freeze")
end
local function U(cp)
local row=gPlayerSyncTable[cp]
return row~=nil and row.ofHsFrozen==true
end
local function ca()
local list={}
for _,entry in ipairs(aY())do
if not(T()and U(entry.localIndex))then
table.insert(list,entry)
end
end
return list
end
local function bw()
local count=0
for _,entry in ipairs(aY())do
if not(T()and U(entry.localIndex))then
count=count+1
end
end
return count
end
local function aG()
local list={}
for _,entry in ipairs(av())do
if not(T()and U(entry.localIndex))then
table.insert(list,entry)
end
end
return list
end
local bx=5
local function aN(count)
count=math.floor(tonumber(count)or 0)
return math.max(1,math.min(math.floor((count+1)/3),count-1))
end
function OF.gm_hideseek_seekers_by_size(count)return aN(count)end
local function bD(wanted)
local mode=OF.gamemodes.current()
local cS=mode~=nil and tonumber(mode.seekerCap)or nil
if cS~=nil and cS>=1 and wanted>cS then return math.floor(cS)end
return wanted
end
local function aZ(count)
if OF.gamemodes.option_is("seekers","one")then return 1 end
if OF.gamemodes.option_is("seekers","sized")then return bD(aN(count))end
local share=bU[OF.gamemodes.option_now("seekers")or"quarter"]
or ba
local wanted=math.floor(count/share)
if count>=bx and wanted<2 then wanted=2 end
return bD(OF.gamemodes.fair_minority(count,wanted))
end
local function aj()
return OF.gamemodes.option_is("caught","out")
end
local function aB()
local live=OF.gamemodes.round_seconds()
if live~=nil then return live end
if type(ao)=="number"and ao>0 then return ao end
return ak
end
local function bO()
local want=bN[OF.gamemodes.option_now("scatter")or"twenty"]
or bB
local half=math.floor(aB()*30/2)
if half>0 and want>half then return half end
return want
end
local function N()
local cY=(OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed)or 0
return math.max(0,math.floor(bO()/30)-cY)
end
function OF.gm_hideseek_disperse_left()
return N()
end
local function ae()
local mine=gNetworkPlayers[0]
if mine==nil or mine.currLevelNum==nil then return false end
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local index=entry.localIndex
if index~=0 and OF.gamemodes.in_contention(index)then
local dm=gNetworkPlayers[index]
if dm~=nil and dm.currLevelNum==mine.currLevelNum then
return true
end
end
end
return false
end
local function aU()
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local index=entry.localIndex
if index~=0 and OF.util.can_play(index)
and not ad(index)then
local bY=OF.gamemodes.distance(0,index)
if bY~=nil and bY<cm then return true end
end
end
return false
end
function OF.gm_hideseek_warning_tint(seconds)
local c_=0.5-0.5*math.cos((seconds or 0)*2*math.pi*cn)
return 255,
255-(255-bn.g)*c_,
255-(255-bn.b)*c_
end
local function cb(level)
if level==nil then return false end
if OF.util.asks(OF.groups,"kind_of")then return OF.groups.kind_of(level)~="hub"end
return level~=LEVEL_CASTLE and level~=LEVEL_CASTLE_GROUNDS
and level~=LEVEL_CASTLE_COURTYARD
end
function OF.gm_hideseek_exit_locked()
if not ap()then return false end
if not OF.gamemodes.is_running()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=J then return false end
if not OF.util.can_play(0)then return false end
if OF.gamemodes.is_out(0)then return false end
if N()>0 then return false end
local dn=gNetworkPlayers[0]
if dn==nil or not cb(dn.currLevelNum)then return false end
return ae()
end
local mode={
exitBanner=function()return OF.gm_hideseek_exit_locked()end,
enemiesIgnore=true,
lobbyRules=function(now)
local wants={}
if now.noWhereabouts==true then wants.whereabouts=0 end
if now.allActs==true then wants.allstars=1 end
if now.openGates==true then wants.gates=1 end
return wants
end,
key="hideseek",
quickExit=true,
contract={
nameTag="off",
late="play",
afk=false,
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Seekers catch every hider with an attack before the clock runs out. Hiders stay out of reach until it does.",
},
bonking=true,
catchers={[G]=true},
catchChime=true,
name="Hide and Seek",
blurb="the metal seekers hunt the hiders in blue",
seekerMetal=true,
aims={
["a seeker"]="Hunt them down - find every hider before the clock.",
["a hider"]="Stay hidden until the clock runs out.",
["out"]="You were found - watch the rest of it.",
},
how="The whole game, the castle, or one course - set below.\n"
.."Every door is open; the way out of one place is closed.\n"
.."How many seek is set below. Seekers metal, hiders blue.\n"
.."Seekers are held while the hiders scatter.\n"
.."A catch is an attack - punch, kick, dive, slide, pound.\n"
.."On a pole or in water, a touch is enough.\n"
.."What being found costs a hider is set below.\n"
.."A catch resets the clock; in one place it adds 30 s.\n"
.."Seekers win by finding everybody. Lifts run 2.5x as fast.",
minPlayers=2,
defaultLimit=ak,
target={name="seconds on the clock",
asks="Round length",
help="whole game: each catch sets the clock back to it",
clock=true,
default=ak,
min=60,max=480,step=30},
caps={tiebreak=false,noTags=true},
outWord="FOUND",
lastWord="LAST HIDER",
options={
{key="where",name="Where",
help="everywhere, the castle, or one course",
choices=bC},
{key="seekers",name="How many of you seek",
help="the share of the lobby that is looking",
choices={
{key="sized",name="by the size of the lobby",
help="one seeker at four players, three at ten, five at sixteen"},
{key="quarter",name="one in four",
help="one seeker for every four playing"},
{key="third",name="one in three",
help="a faster hunt, for a castle that empties slowly"},
{key="half",name="one in two",
help="half the lobby is looking; far is no longer enough"},
{key="one",name="one, however many are playing",
help="one seeker against the whole castle; the long game"},
}},
{key="scatter",name="How long the hiders get",
help="how long the seekers are held, and cannot see out",
choices={
{key="twenty",name="twenty seconds",
help="long enough to get out of the grounds and into a course"},
{key="ten",name="ten seconds",
help="you are found in the first place you reach"},
{key="forty",name="forty seconds",
help="far enough to reach the far side of the castle"},
{key="sixty",name="a minute",
help="the widest this goes; the clock runs throughout"},
}},
{key="caught",name="A hider who is found",
help="what being caught costs you",
choices={
{key="seeks",name="seeks with them",
help="the caught join the hunt, so it grows as it goes"},
{key="out",name="is out, and the last one hiding wins",
help="the caught are out; the hunt never grows"},
{key="freeze",name="is frozen until a hider frees them",
help="the caught stand there until somebody comes back"},
}},
{key="wallmaster",name="Wallmaster",
help="a hand falls on a hider who stands still too long",
choices={
{key="off",name="off",
help="a hider may stand in one spot all round"},
{key="on",name="on",
help="10 s still: a shadow; 1.5 s more and back you go"},
}},
},
noNametags=true,
marking={players=false},
room={rules={interactions=0}},
noDozing=true,
maps="own",
startPlace=setmetatable({},{__index=function(_,field)
local row=where()
if row.level~=nil then
if field=="level"then return row.level end
if field=="area"then return row.area or 1 end
if field=="act"then return 1 end
return nil
end
if field=="level"then return LEVEL_CASTLE_GROUNDS end
if field=="area"then return 1 end
if field=="act"then return 0 end
return nil
end}),
placeOption="where",
votePlaces=function()
local out={}
for _,row in ipairs(bC)do
if row.level~=nil then
table.insert(out,{what="level",option="where",choice=row.key,
value={level=row.level,area=row.area or 1,act=1,name=row.name}})
end
end
return out
end,
realActs=true,
noCopy=true,
saysOut=true,
inertStarsAndCaps=true,
noWaterBombs=true,
capsUnlocked=true,
wingCap=true,
enemiesBack=10,
teams=false,
stallRole=J,
lensRole=G,
noWhereabouts=true,
allActs=true,
openGates=true,
castleOpen=true,
clockStopped=true,
cheatsGiven=OF.gamemodes.water_rule("hide",{speedo=1}),
}
local function aA(text)
local names={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local dg=entry.np
if dg~=nil and dg.name~=nil then names[#names+1]=dg.name end
end
if#names==0 then
OF.gamemodes.finish(text)
return
end
OF.gamemodes.finish(text,{names=names})
end
mode.seekers_win=aA
function mode.setup(players,bi,own)
own=(type(own)=="table"and own.target~=nil)and own or mode
local now=OF.gamemodes.current()
if now~=nil and OF.util.asks(OF.rules,"lend_many")then
local wants={}
if now.noWhereabouts==true then
table.insert(wants,{key="whereabouts",value=0})
end
if now.allActs==true then
table.insert(wants,{key="allstars",value=1})
end
if now.openGates==true then
table.insert(wants,{key="gates",value=1})
end
if#wants>0 then
OF.util.report(OF.rules.lend_many(wants,"hideseek"))
end
end
if bi==nil or tonumber(bi.limit)==nil then
OF.gamemodes.set_round_clock(OF.util.clamp(
math.floor(tonumber(bi~=nil and bi.target)
or OF.gamemodes.target_for(own.key)or ak),
own.target.min,own.target.max))
end
ao=gGlobalSyncTable.ofGmLimit
local it=OF.gamemodes.deal_it(players,aZ(#players),true)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,
it[entry.localIndex]and G or J)
end
end
function mode.late_join(c7)
return G
end
function mode.caught_role(c8)
if aj()then return al end
return G
end
function mode.caught_out()
return aj()
end
local aO=nil
local aV=false
function mode.on_start()
R=0
aX=false
aE={frozen={},near=false}
aa=nil
az={}
X=0
P=0
OF.util.publish_row(0,"ofHsFresh",nil)
OF.util.publish_row(0,"ofHsFrozen",nil)
ao=gGlobalSyncTable.ofGmLimit
aO=nil
aV=false
end
local cc="Caught by @"
local bP="Went down near a seeker"
local ab={left={},right={}}
local function aH(cF,cG,cP,cq,cr,cH)
local H=OF.hud
if H==nil or H.C==nil then return nil end
local L,dv=ab.left,ab.right
L.label,L.score,L.colour,L.shape=string.upper(OF.lang.t(cF)),cG,
H.C[cP]or H.C.ink,"down"
dv.label,dv.score,dv.colour,dv.shape=string.upper(OF.lang.t(cq)),cr,
H.C[cH]or H.C.ink,"circle"
ab.target,ab.you,ab.leader=nil,nil,nil
return ab
end
mode.role_cluster=aH
function mode.cluster()
if OF.gamemodes.is_waiting()then return nil end
return aH("Seek",#OF.gamemodes.with_role(G),"hunter",
"Hide",bw(),"runner")
end
function mode.out_cause()
return aO
end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="infection",name="Infection",
help="one seeker; everybody found joins the hunt",
sets={seekers="one",caught="seeks"}},
{key="freeze",name="Freeze Tag",
help="half the lobby seeks; the found stand frozen until freed",
sets={seekers="half",caught="freeze"}},
}
local function found(text,who)
if T()then
X=0
OF.util.publish_row(0,"ofHsFrozen",true)
elseif aj()then
OF.gamemodes.set_role(0,al)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.set_ghost(true)
else
OF.gamemodes.set_role(0,G)
R=a7
OF.util.publish_row(0,"ofHsFresh",true)
end
aO=who~=nil and OF.lang.fill(text,who)or OF.lang.t(text)
if T()and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("FROZEN"),aO,{quiet=true})
end
end
local function aI(cs)
for _,entry in ipairs(OF.gamemodes.participants())do
if entry.localIndex~=0
and OF.gamemodes.role(entry.localIndex)==J
and U(entry.localIndex)==(cs==true)then
local bZ=OF.gamemodes.distance(0,entry.localIndex)
if bZ~=nil and bZ<ai then return entry end
end
end
return nil
end
local function cd(ct)
local mode=OF.gamemodes.current()
if mode==nil or type(mode.catch_point)~="function"then return nil end
local ok,x,y,z,cu=pcall(mode.catch_point,ct)
if not ok or type(x)~="number"or type(y)~="number"or type(z)~="number"then
return nil
end
return x,y,z,(type(cu)=="number"and cu>0)and cu or ai
end
local function a2(bE,bp)
local b_=OF.gamemodes.distance(bE,bp)
if b_==nil then return nil,nil end
local best,cv=b_,ai
local x,y,z,r=cd(bE)
local sm=gMarioStates[bp]
if x~=nil and sm~=nil and sm.pos~=nil then
local dx,dy,dz=sm.pos.x-x,sm.pos.y-y,sm.pos.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d/r<best/cv then best,cv=d,r end
end
return best,cv
end
OF.gm_hideseek_reach_to=a2
local function ch()
if OF.util.asks(OF.gamemodes,"untaggable")and OF.gamemodes.untaggable(0)then
return nil
end
local running=OF.gamemodes.current()
if running~=nil and running.shotsOnly==true then return nil end
for _,entry in ipairs(OF.gamemodes.participants())do
if OF.gamemodes.role(entry.localIndex)==G
and not ad(entry.localIndex)then
local b0,c9=a2(0,entry.localIndex)
if b0~=nil
and OF.gamemodes.tag_lands(entry.localIndex,0,c9,b0)then
return entry
end
end
end
return nil
end
local function bF()
if OF.gamemodes.role(0)~=G then return 0 end
if not OF.util.asks(OF.gamemodes,"send_hit_claim")then return 0 end
local m=gMarioStates[0]
if m==nil then return 0 end
if not OF.gamemodes.tag_move(0)then return 0 end
local cQ=0
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local dh=entry.localIndex
if dh~=0 then
local b1,da=a2(dh,0)
if b1~=nil and b1<da
and OF.gamemodes.send_hit_claim(dh)then
cQ=cQ+1
end
end
end
return cQ
end
OF.gm_hideseek_claim_hits=bF
local function aP()
local asked=0
for i=0,MAX_PLAYERS-1 do
local dp=gNetworkPlayers[i]
local now=dp~=nil and dp.connected and T()and U(i)and OF.groups.same(i)or false
if now and not aE.frozen[i]then
local m=gMarioStates[i]
OF.gamemodes.cue("out",m~=nil and m.marioObj or nil,"hsfrozen"..i)
if i==0 then
OF.gamemodes.cue("bad")
elseif OF.gamemodes.catcher_of(i)==0 then
OF.gamemodes.cue("good")
end
asked=asked+1
end
aE.frozen[i]=now
end
local near=OF.gamemodes.role(0)==J and OF.util.can_play(0)
and N()<=0 and not(T()and U(0))
and aU()
if near and not aE.near then
OF.gamemodes.cue("hazard")
asked=asked+1
end
aE.near=near
return asked
end
OF.gm_hideseek_hear=aP
function mode.update()
aP()
OF.gamemodes.count_the_hold(N())
if ah()and OF.gamemodes.role(0)==J then
local me=gMarioStates[0]
local c0=me~=nil and(me.health or 0x880)<=0xFF
if c0 and not aX then
aX=true
if ae()and not(T()and U(0))then
found(bP)
return
end
elseif not c0 then
aX=false
end
end
if aM()then
if N()<=0 then bF()end
return
end
if OF.gamemodes.role(0)~=J then return end
if N()>0 then return end
if T()then
if U(0)then
local cT=aI(false)
if cT==nil then
X=0
else
X=X+1
if X>=ay then
X=0
OF.util.publish_row(0,"ofHsFrozen",nil)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("FREED"),cT.np.name,
{side="us"})
end
OF.gamemodes.cue("good")
end
end
return
end
local cR=aI(true)
if cR==nil then
P=0
elseif P<ay then
P=P+1
end
end
local cw=ch()
if cw~=nil then
found(cc,cw.np.name)
if OF.util.asks(OF.lobbytalk,"feed")then
OF.lobbytalk.feed(cw.localIndex,0)
end
return
end
end
function OF.gm_hideseek_thawing()
if P<=0 then return nil end
return math.min(1,P/ay)
end
local function bV(m)
if m==nil then return false end
if not OF.gm_hideseek_exit_locked()then return false end
if(m.skipWarpInteractionsTimer or 0)>=bS then return false end
m.skipWarpInteractionsTimer=bS
return true
end
local function bq(m)
if m==nil then return false end
if m.playerIndex~=0 then return false end
if not ah()then return false end
if type(m.numLives)~="number"then return false end
if m.numLives>=a1 then return false end
m.numLives=a1
return true
end
function OF.gm_hideseek_life_floor()
return a1
end
function OF.gm_hideseek_hold_a_life(m)
return bq(m)
end
if HOOK_ON_PAUSE_EXIT~=nil then
OF.gamemodes.hook(nil,HOOK_ON_PAUSE_EXIT,function()
if not OF.gm_hideseek_exit_locked()then return end
return false
end)
end
function mode.before_mario_update(m)
if ah()and OF.gamemodes.role(0)==J
and m~=nil and m.action==ACT_IDLE
and(m.actionState or 0)>=3 then
m.actionState=0
m.actionTimer=0
end
bV(m)
bq(m)
if OF.gamemodes.role(0)==al then
OF.gamemodes.set_ghost(true)
end
if T()and U(0)then
OF.input.hold(m)
end
if not aM()then return end
if N()<=0 then return end
OF.input.hold(m)
end
function mode.cleanup()
if OF.gm_hideseek_wall_forget~=nil then OF.gm_hideseek_wall_forget()end
R=0
aX=false
aE={frozen={},near=false}
aa=nil
az={}
ao=nil
X=0
P=0
OF.util.publish_row(0,"ofHsFresh",nil)
OF.util.publish_row(0,"ofHsFrozen",nil)
if ap()and OF.util.is_host()
and OF.util.asks(OF.net,"undo_warp")and OF.net.can_undo()then
OF.util.report(OF.net.undo_warp(true))
end
end
function mode.terms()
local ci=OF.gamemodes.option_showing(mode.key,"caught")
if ci=="out"then
return OF.lang.t("every hider found, one hider left, or the clock")
end
if ci=="freeze"then
return OF.lang.t("every hider frozen at once, or the clock")
end
return OF.lang.t("every hider found, or the hiders beat the clock")
end
local function a8()
if not OF.util.is_host()then return false end
local cx=gGlobalSyncTable.ofGmLimit or 0
if cx<=0 then return false end
if not ap()then
OF.gamemodes.set_round_clock(cx+b9)
return true
end
local wanted=((OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed)or 0)+aB()
if wanted<=cx then return false end
OF.gamemodes.set_round_clock(wanted)
return true
end
function OF.gm_hideseek_restart_clock()
return a8()
end
function mode.host_update()
if OF.util.asks(OF.hunt,"refill_update")then OF.hunt.refill_update()end
if ah()then
local now,count={},0
for _,entry in ipairs(aY())do
if not(T()and U(entry.localIndex))then
local di=gNetworkPlayers[entry.localIndex]
if di~=nil and type(di.globalIndex)=="number"then
now[di.globalIndex]=true
count=count+1
end
end
end
local caught,first=0,0
if aa~=nil then
for gi in pairs(aa)do
if not now[gi]then
local dq=OF.util.local_from_global(gi)
if dq~=nil and not OF.gamemodes.left_the_round(dq)then
caught=caught+1
if not T()then
first=first+1
elseif not az[gi]then
az[gi]=true
first=first+1
end
end
end
end
end
if caught>0 and count>0 then
if first>0 then a8()end
OF.gamemodes.tell_round("Found one.","warn",4)
end
aa=now
end
if OF.oneall.role_gone(G)then
OF.gamemodes.abandon("Nobody is seeking any more.")
return
end
if OF.gamemodes.role_is_gone(J)and not OF.oneall.role_gone(J)then return end
if#aY()==0 then
aA("Everyone was found - the seekers win.")
return
end
local left=av()
if#left==0 then
OF.gamemodes.abandon("Nobody left to find.")
return
end
if T()and#aG()==0 then
aA("Everyone was frozen - the seekers win.")
return
end
if aj()and#left==1
and#OF.gamemodes.with_role(al)>0 then
OF.gamemodes.finish("@ won - never found.",left[1].np.name,
left[1].np.name)
end
end
function mode.on_timeout()
local left=aG()
if#left==0 then
aA("The seekers win.")
elseif#left==1 then
OF.gamemodes.finish("@ won - never found.",left[1].np.name,left[1].np.name)
else
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish("The hiders won - @ never found.",{names=names},#left)
end
end
local cI=0.03
local cJ=0.24
local aw={scale=0.85,columns=1}
local a3=190
local br=8
local bs={}
local function aQ(role)
local rows=bs[role]
if rows==nil then
rows={}
bs[role]=rows
end
local count=0
for _,entry in ipairs(OF.gamemodes.with_role(role))do
if entry.np~=nil then
local name=entry.np.name
local mark=nil
if T()and role==J and U(entry.localIndex)then
mark=OF.lang.t("frozen")
end
local c1=OF.gamemodes.current()
local cU=mark==nil and c1~=nil and c1.side_points~=nil and c1.side_points(entry.localIndex,role)or nil
count=count+1
local row=rows[count]
if row==nil then
row={}
rows[count]=row
end
if cU~=nil then
if cU~=row.pts or not row.ptsText then row.ptsText=OF.lang.fill("@ pts",cU)end
mark=row.ptsText
end
row.name,row.right,row.localIndex=name,mark,entry.localIndex
row.pts=cU
end
end
for index=#rows,count+1,-1 do rows[index]=nil end
if count>1 and rows[1].pts~=nil then
for k,row in ipairs(rows)do row.order=k end
table.sort(rows,function(a,b)
local pa,pb=a.pts or 0,b.pts or 0
if pa~=pb then return pa>pb end
return a.order<b.order
end)
end
return rows
end
local function bG(place)
if place.secret then return OF.util.secret_order()end
return OF.util.level_order(place.level,place.area)
end
local function bH(a,b)
local ra,rb=bG(a),bG(b)
if ra~=rb then return ra<rb end
if a.secret~=b.secret then return a.secret==true end
if a.level~=b.level then return a.level<b.level end
return(a.area or 0)<(b.area or 0)
end
local function bz(level)
for _,entry in ipairs(OF.COURSES or{})do
if entry.level==level then return entry.name end
end
return OF.util.level_name(level,1)
end
local a_={[1]="Castle main",[2]="Castle upper",[3]="Castle basement"}
local a0="Castle outside"
OF.gm_hideseek_castle_words={sections=a_,outside=a0}
local function ax(level)
return level~=nil and(level==LEVEL_CASTLE_GROUNDS or level==LEVEL_CASTLE_COURTYARD)
end
OF.gm_hideseek_castle_outside=ax
function OF.gm_hideseek_hiding_places()
return OF.gm_hideseek_places_of(OF.gamemodes.with_role(J))
end
function OF.gm_hideseek_places_of(cZ)
local c2,list={},{}
for _,entry in ipairs(cZ or{})do
local np=gNetworkPlayers[entry.localIndex]
if np~=nil and np.currLevelNum~=nil then
local area=np.currAreaIndex
local bI=OF.util.level_is_secret(np.currLevelNum,area)
local sections=np.currLevelNum==LEVEL_CASTLE
local outside=not bI and ax(np.currLevelNum)
local key=bI and"secret"
or(outside and"castle:outside")
or(sections and(tostring(np.currLevelNum)..":"..tostring(area)))
or tostring(np.currLevelNum)
if not c2[key]then
c2[key]=true
local name=nil
if outside then name=a0
elseif sections then name=a_[area]
elseif not bI then name=bz(np.currLevelNum)end
table.insert(list,{level=outside and LEVEL_CASTLE_GROUNDS or np.currLevelNum,
area=sections and area or 1,secret=bI or nil,
outside=outside or nil,whole=(not sections and not outside)or nil,
name=name})
end
end
end
table.sort(list,bH)
return list
end
local function aR(x,y,places,scale,title)
if#places==0 then return y end
scale=scale or 0.85
local a4=OF.util.line_height(scale)+4*scale/0.85
local c3=#places
local db=c3
local mine=gNetworkPlayers[0]
local bd=mine~=nil and mine.currLevelNum or nil
local b2=mine~=nil and mine.currAreaIndex or nil
local cy=OF.util.level_is_secret(bd,b2)
local heading=OF.lang.t(title or"Hiding in")
local names={}
local b3=OF.util.round_title_size(OF.util.plain(heading),scale)
for row,place in ipairs(places)do
if row>c3 then break end
local dc=place.secret and OF.util.concealed_level_name
or OF.util.level_name
local ok,b4=true,place.name
if b4==nil then ok,b4=pcall(dc,place.level,place.area)end
local name=(ok and type(b4)=="string"and b4~="")and b4
or OF.lang.t("Somewhere")
names[row]=name
local drawn=OF.util.round_board_size(OF.util.plain(name),scale)
if drawn>b3 then b3=drawn end
end
local width=math.max(a3,b3+br*2)
OF.util.round_plate(x-br,y-5,width,
a4*(db+1)+10)
OF.util.round_title(heading,x,y,scale,
OF.util.gold().r,OF.util.gold().g,OF.util.gold().b,255)
y=y+a4
for row,place in ipairs(places)do
if row>c3 then break end
local name=names[row]
local here
if place.secret then
here=cy
elseif place.outside then
here=ax(bd)
else
here=place.level==bd and(place.whole or place.area==b2)
end
if here then
OF.util.round_board(name,x,y,scale,255,235,120,255,true)
else
OF.util.round_board(name,x,y,scale,190,190,200,255,true)
end
y=y+a4
end
return y
end
local function am()
local ce=djui_hud_get_screen_width()
local b5=djui_hud_get_screen_height()
OF.util.rect(0,0,ce+2,b5+2,0,0,0,255)
end
local cK="Eyes shut - the others are hiding"
local bJ={}
local function bf(left,why)
left=math.floor(tonumber(left)or 0)
if left<=0 or not OF.util.asks(OF.hud,"countdown_at")then return nil end
local dr,dt=OF.hud.countdown_centre()
local c4=0
if OF.util.asks(OF.gamemodes,"since_start")then
c4=OF.gamemodes.since_start()%1
end
OF.hud.countdown_at(dr,dt,left,c4,OF.hud.COUNT_RING or 78,1)
if OF.util.asks(OF.hud,"text_mid")then
local key=why or cK
local b6=bJ[key]
if b6==nil then b6=OF.lang.t(key);bJ[key]=b6 end
OF.hud.text_mid(b6,dr,dt+(OF.hud.COUNT_RING or 78)+44,"title","ink",255,"center")
if OF.hunt~=nil then OF.hunt.blindWhy=b6 end
end
if OF.hunt~=nil then OF.hunt.blindShown=left end
return left
end
function OF.gm_hideseek_blind(left)
if not OF.gamemodes.is_running()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not aM()then return false end
if not OF.util.can_play(0)then return false end
if type(left)~="number"then left=N()end
return left>0
end
function mode.hud()
if OF.gm_hideseek_draw_wallmasters~=nil then OF.gm_hideseek_draw_wallmasters()end
local bj=OF.gamemodes.is_waiting()
local aS=bj and 0 or N()
if OF.gm_hideseek_blind()then
am()
bf(aS)
end
if not bj and aS<=0 and not aV and OF.gamemodes.is_running()then
aV=true
if OF.gamemodes.since_start()>2 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("SEEKERS OUT"),nil)
end
end
if OF.gamemodes.role(0)==al then
OF.gamemodes.out_banner()
return
end
local bK=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if aS>0 and not aM()and not bj then
bK("hide",OF.lang.t("Hide"),{prio=70,figure=aS,tone="runner"})
end
if T()and U(0)then
bK("frozen",OF.lang.t("Frozen"),{prio=80,tone="cold",colour=true})
end
local cj=OF.gm_hideseek_thawing()
if cj~=nil then
bK("freeing",OF.lang.t("Freeing"),{prio=75,tone="good",
figure=tostring(math.floor(cj*100)).."%"})
end
if OF.gm_hideseek_exit_locked()then
bK("shut",OF.lang.t("Course exit shut"),{prio=20,tone="dim"})
end
if OF.gamemodes.role(0)==J and OF.util.can_play(0)
and N()<=0 and aU()then
bK("near",OF.lang.t("Seeker near"),{prio=85,urgent=true,tone="bad"})
end
local de=OF.gamemodes.current()
local asked=de~=nil and de.sideLists==true
if not(ap()or asked)or bj or OF.gm_hideseek_blind()then return end
local x=djui_hud_get_screen_width()*cI
local y=djui_hud_get_screen_height()*cJ
local bk=aQ(G)
local hiding=aQ(J)
local out=aQ(al)
local places=OF.gm_hideseek_hiding_places()
local headings=2+(#out>0 and 1 or 0)+(#places>0 and 1 or 0)
local from=y
local scale,ck
for _=1,2 do
scale,ck=OF.util.board_fit(#bk+#hiding+#out
+2*#places+3,headings,y-5,OF.util.board_bottom()-18*headings)
aw.scale,aw.columns=scale,ck
local c5=math.max(a3,
select(9,OF.util.board_measure(y,"",hiding,aw)),
select(9,OF.util.board_measure(y,"",bk,aw)))
local moved=OF.util.board_top(x,from,c5)
if moved==y then break end
y=moved
end
y=OF.util.board(x,y,OF.lang.fill("Seeking (@)",#bk),bk,aw)
y=OF.util.board(x,y+8,OF.lang.fill("Hiding (@)",#hiding),hiding,aw)
if#out>0 then
y=OF.util.board(x,y+8,OF.lang.fill("Out (@)",#out),out,aw)
end
aR(x,y+8,places,scale)
end
OF.hunt=OF.hunt or{}
function OF.hunt.side_colour(role)
local b7=cO[role or""]
if b7==nil then return nil end
local cached=bo[b7.key]
if cached~=nil then return cached end
local cz=OF.util.asks(OF.teams,"find")and OF.teams.find(b7.team)or nil
if cz==nil then return nil end
cached={key=b7.key,r=cz.r,g=cz.g,b=cz.b}
bo[b7.key]=cached
return cached
end
function mode.sideTitle(role)
if role==G then return"Seeking"end
if role==J then return"Hiding"end
return nil
end
function mode.paint(cA)
return OF.hunt.side_colour(OF.gamemodes.role(cA))
end
function OF.gm_hideseek_castle_round()
local open=OF.gamemodes.is_running()
or(OF.gamemodes.is_waiting~=nil and OF.gamemodes.is_waiting())
if not(open and ap())then return false end
if OF.util.asks(OF.groups,"in_mode")and not OF.groups.in_mode()then return false end
local now=OF.gamemodes.current()
return now~=nil and now.castleOpen==true
end
local aW=false
function OF.gm_hideseek_popups_taken()
return aW
end
hook_event(HOOK_UPDATE,function()
if OF.groups.in_mode()and OF.util.asks(OF.hunt,"refill_update")then OF.hunt.refill_update()end
local wanted=OF.gm_hideseek_castle_round()
if wanted==aW then return end
if wanted then
OF.util.optional("djui_set_popup_disabled_override",nil,true)
else
OF.util.optional("djui_reset_popup_disabled_override",nil)
end
aW=wanted
end,{group="any"})
local aD=10*30
local bt=45
local aC=100
local cL=140
local a5,ag={},{}
local bL={x=0,y=0,z=0}
local function bW()
return OF.gamemodes.option_now("wallmaster")=="on"
end
function OF.gm_hideseek_wallmaster(cB)
return ag[cB]or 0
end
local function a6(i)
a5[i],ag[i]=nil,0
end
function OF.gm_hideseek_wall_forget()
OF.gamemodes.every_seat(a6)
end
function OF.gm_hideseek_wallmaster_step()
local on=bW()and OF.gamemodes.state()==OF.gamemodes.ACTIVE
and N()<=0
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local du=gNetworkPlayers[i]
if not on or m==nil or du==nil or not du.connected or not OF.groups.same(i)
or OF.gamemodes.role(i)~=J or not OF.util.can_play(i)
or U(i)then
a6(i)
else
local a=a5[i]
local dx=a~=nil and(m.pos.x-a.x)or 0
local dz=a~=nil and(m.pos.z-a.z)or 0
if a==nil or dx*dx+dz*dz>aC*aC then
a5[i]={x=m.pos.x,z=m.pos.z}
ag[i]=0
else
ag[i]=(ag[i]or 0)+1
end
local cV=ag[i]
if cV==aD and i==0 then
OF.gamemodes.cue("hazard")
end
if cV>=aD+bt and i==0 then
local start=m.spawnInfo~=nil and m.spawnInfo.startPos or nil
if start~=nil then
OF.net.snap_to(start.x,start.y,start.z,nil)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("WALLMASTER"),
OF.lang.t("Back to the start"),{side="them"})
end
end
a6(i)
end
end
end
end
local function bA()
local cW=ag[0]or 0
if cW>=aD then
local m=gMarioStates[0]
local share=math.min(1,(cW-aD)/bt)
bL.x,bL.y,bL.z=m.pos.x,m.pos.y+3,m.pos.z
OF.util.zone_ring(bL,cL*(1.1-share*0.6),24,
3+share*5,40,20,60,220)
end
end
OF.gm_hideseek_draw_wallmasters=bA
local function bM()
if R>0 then
R=R-1
if R==0 then OF.util.publish_row(0,"ofHsFresh",nil)end
end
return R
end
OF.gm_hideseek_grace_step=bM
function mode.scenery()
OF.gm_hideseek_wallmaster_step()
bM()
end
function OF.gm_hideseek_look_line()
local cl=OF.gamemodes.current()
if cl==nil or(cl.key~="hideseek"and cl.key~="prophunt")then return nil end
if OF.gamemodes.state()==OF.gamemodes.OFF then return nil end
local role=OF.gamemodes.role(0)
if role==G then
return string.format("%s seeker: fresh %s, grace %.0f",cl.key,
tostring(ad(0)),R)
end
if role~=J then return cl.key.." "..tostring(role)end
local parts={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local li=entry.localIndex
if li~=0 then
local d,r=a2(0,li)
local nt,ng=gNetworkPlayers[li],gNetworkPlayers[0]
parts[#parts+1]=string.format("%s d%s/%.0f%s%s%s%s",
string.sub(OF.util.plain(entry.np.name or"?"),1,8),
d~=nil and tostring(math.floor(d))or"-",math.floor(r or 0),
ad(li)and" FRESH"or"",
(nt~=nil and ng~=nil and nt.currActNum~=ng.currActNum)and" ACT"or"",
OF.gamemodes.tag_move(li)and" swing"or"",
OF.gamemodes.hit_claimed(li)and" claim"or"")
end
end
return cl.key.." hider; seekers: "..table.concat(parts,", ")
end
setmetatable(mode,{__index=function(_,field)
if field=="wholeGame"then return where().key=="whole"end
return nil
end})
function mode.blind()return OF.gm_hideseek_blind()==true end
mode.headStart={role=G,from=J,
left=function()return N()end,
said="@ left before the search began - @ seeks instead.",
taken=function(dw)
if aa==nil then return end
local dj=gNetworkPlayers[dw]
if dj~=nil and type(dj.globalIndex)=="number"then aa[dj.globalIndex]=nil end
end}
function mode.pauseControls()
local c6=OF.gamemodes.role(0)==G
return OF.pause.walking(c6 and{attack=OF.lang.t("Punch a hider to catch them")}or{attack=false})
end
function mode.may_bank(cC)
return not U(cC)
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
OF.hunt=OF.hunt or{}
do
local O=OF.hunt
O.ROLE_SEEKER=G
O.ROLE_HIDER=J
O.ROLE_OUT=al
O.side_rows=aQ
O.CATCH_RANGE=ai
O.CONVERT_GRACE=a7
O.RESCUE_HOLD=ay
O.seekers_wanted=aZ
O.refill=OF.gamemodes.redeal
function O.refill_update()
return OF.gamemodes.redeal_update()
end
O.head_start_left=N
O.catcher=ch
O.turn=found
O.rescue_on=T
O.frozen=U
O.reach=aI
O.hiders=aY
O.hiders_in_play=av
O.free_hiders=ca
O.free_in_play=aG
O.elimination=aj
O.seeker_in_my_level=ae
O.seeker_near=aU
O.round_seconds=aB
O.setup=mode.setup
O.on_start=mode.on_start
O.late_join=mode.late_join
O.caught_role=mode.caught_role
O.caught_out=mode.caught_out
O.update=mode.update
O.before_mario_update=mode.before_mario_update
O.host_update=mode.host_update
O.on_timeout=mode.on_timeout
O.cleanup=mode.cleanup
O.grace_step=OF.gm_hideseek_grace_step
O.hud=mode.hud
O.blind=OF.gm_hideseek_blind
O.draw_curtain=am
O.blind_number=bf
O.role_cluster=aH
O.cluster=mode.cluster
function O.curtain(left)
if not OF.gm_hideseek_blind(left)then return false end
am()
return true
end
function O.hiding_board(dd,places,title)
places=places or OF.gm_hideseek_hiding_places()
if#places==0 then return false end
local x=djui_hud_get_screen_width()*cI
local y=OF.util.board_top(x,math.max(
djui_hud_get_screen_height()*cJ,tonumber(dd)or 0),
a3)
local scale=OF.util.board_fit(#places,1,y-5,
OF.util.board_bottom()-18)
aR(x,y,places,scale,title)
return true
end
end
local cX=MODEL_STATE_METAL or 0x200
function OF.hunt.wear_metal(m)
if m==nil then return false end
local now=OF.gamemodes.current()
if now==nil or now.seekerMetal~=true then return false end
if not OF.gamemodes.is_running()then return false end
if OF.gamemodes.role(m.playerIndex)~=G then return false end
local b8=m.marioBodyState
if b8==nil or type(b8.modelState)~="number"then return false end
if not OF.util.has_flag(b8.modelState,cX)then
b8.modelState=b8.modelState+cX
end
return true
end
OF.gamemodes.hook(nil,HOOK_MARIO_UPDATE,OF.hunt.wear_metal)
local aT=OBJ_FLAG_PERSISTENT_RESPAWN or 0x4000
local aq={}
for _,bu in ipairs({
id_bhvChuckya,id_bhvBreakableBox,id_bhvHeaveHo,
})do
if bu~=nil then table.insert(aq,bu)end
end
function OF.gm_hideseek_respawn_count()
return#aq
end
local function bQ(o)
if o==nil then return false end
for _,cf in ipairs(aq)do
local yes=OF.util.optional("obj_has_behavior_id",0,o,cf)
if yes~=nil and yes~=0 and yes~=false then return true end
end
return false
end
function OF.gm_hideseek_keep_respawning(o)
if o==nil then return false end
if not OF.gm_hideseek_castle_round()then return false end
if not bQ(o)then return false end
local flags=o.oFlags or 0
if OF.util.has_flag(flags,aT)then return false end
o.oFlags=flags+aT
return true
end
if HOOK_ON_OBJECT_LOAD~=nil then
OF.gamemodes.hook(nil,HOOK_ON_OBJECT_LOAD,function(o)
OF.gm_hideseek_keep_respawning(o)
end)
end
local aJ=false
function OF.gm_hideseek_respawn_armed()
return aJ
end
hook_event(HOOK_UPDATE,function()
local wanted=OF.gm_hideseek_castle_round()
if wanted==aJ then return end
aJ=wanted
if not wanted then return end
for _,cg in ipairs(aq)do
local object=obj_get_first_with_behavior_id(cg)
while object~=nil do
OF.gm_hideseek_keep_respawning(object)
object=obj_get_next_with_same_behavior_id(object)
end
end
end,{group="any"})
local cD=(ACTIVE_FLAG_ACTIVE or 1)+(ACTIVE_FLAG_UNK8 or 0x100)
local cM=MIPS_ACT_IDLE or 4
local bR=MIPS_STAR_STATUS_ALREADY_SPAWNED_STAR or 2
function OF.gm_hideseek_stand_mips(o)
if o==nil then return false end
if not OF.gm_hideseek_castle_round()then return false end
o.activeFlags=cD
o.oAction=cM
o.oMipsStarStatus=bR
return true
end
if id_bhvMips~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvMips,OBJ_LIST_GENACTOR,false,
OF.gm_hideseek_stand_mips)
end
local cE=LEVEL_CASTLE_GROUNDS
local cN=1
local aK={1,2}
local bg=-800
local aF=nil
function OF.gm_hideseek_moat_borrowed()
return aF~=nil
end
local function bl()
local dl=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if dl==nil then return false end
return dl.currLevelNum==cE and dl.currAreaIndex==cN
end
local function a9(index)
local height=OF.util.optional("get_environment_region",nil,index)
if type(height)~="number"then return nil end
local floor=nil
if gLevelValues~=nil then floor=gLevelValues.floorLowerLimit end
if type(floor)=="number"and height==floor then return nil end
return height
end
hook_event(HOOK_UPDATE,function()
if not bl()then return end
if OF.util.binding("set_environment_region")==nil then return end
if OF.gm_hideseek_castle_round()then
if aF==nil then
local were={}
for _,index in ipairs(aK)do
local height=a9(index)
if height==nil then return end
were[index]=height
end
aF=were
end
for _,index in ipairs(aK)do
if a9(index)~=bg then
OF.util.optional("set_environment_region",nil,index,
bg)
end
end
elseif aF~=nil then
local were=aF
aF=nil
for _,index in ipairs(aK)do
OF.util.optional("set_environment_region",nil,index,were[index])
end
end
end,{group="any"})
local bh=0
local aL=nil
function OF.gm_hideseek_grills_open()
return aL~=nil
end
function OF.gm_hideseek_moat_grill(o)
if o==nil then return end
if OF.gm_hideseek_castle_round()then
if aL==nil and type(o.oCollisionDistance)=="number"
and o.oCollisionDistance>0 then
aL=o.oCollisionDistance
end
if o.oCollisionDistance~=bh then
o.oCollisionDistance=bh
OF.util.optional("cur_obj_hide",nil)
end
elseif aL~=nil and o.oCollisionDistance==bh then
o.oCollisionDistance=aL
OF.util.optional("cur_obj_unhide",nil)
end
end
if id_bhvMoatGrills~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvMoatGrills,OBJ_LIST_SURFACE,false,nil,
OF.gm_hideseek_moat_grill)
end
