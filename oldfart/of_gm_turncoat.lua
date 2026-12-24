OF=OF or{}
OF.turncoat=OF.turncoat or{}
local G=OF.turncoat
local X="playing"
local P="detective"
local T="out"
local cH="ofTcHere"
local cI="ofTcGone"
local ay={here=cH,retire=cI}
G.BOOK=ay
local aU="ofTcRole"
local bR="ofTcAsk"
local aD="ofTcReport"
local br="ofTcMate"
local bs="ofTcSeal"
local bt="ofTcGear"
G.PACKET_GEAR=bt
local bu="ofTcScan"
local bf="ofTcTrail"
local az={here="ofTcKHere",retire="ofTcKGone"}
local aJ={here="ofTcJHere",retire="ofTcJGone",win="ofTcJWin"}
G.BOOK_K,G.BOOK_J=az,aJ
local av={here="ofTcXHere",retire="ofTcXGone"}
local aA={here="ofTcMHere",retire="ofTcMGone",win="ofTcMWin"}
local aB={here="ofTcAHere",retire="ofTcAGone"}
G.BOOK_X,G.BOOK_M,G.BOOK_A=av,aA,aB
local bw="ofTcHoly"
local aK="ofTcHolySaid"
local aR="ofTcBros"
local aL="ofTcGuard"
local aX="ofTcGuarded"
local bx="ofTcJoin"
local a2="ofTcSpy"
local bz="ofTcAmne"
local aY="ofTcRecruit"
local bA="ofTcSide"
G.FX_ROW="ofTcFx"
G.FX_HUSH=1
G.FX_MASK=2
function G.fx_of(cT)
local row=gPlayerSyncTable[cT]
return row~=nil and math.floor(tonumber(row[G.FX_ROW])or 0)or 0
end
G.FOUND_KEY="ofM_TcFound"
G.END_KEY="ofM_TcEnd"
G.ROLES_KEY="ofM_TcRoles"
G.SHEET_KEY="ofM_TcSheet"
local bg="tcfound"
local a9="tcsealed"
local ba="tcreveal"
G.SEARCH_REACH=220
G.SEARCH_SLACK=900
G.CAUSE_WINDOW=3*30
G.LAST_WORDS_WINDOW=10*30
G.LAST_SEEN_RANGE=3000
G.TRAITOR_WIN_HOLD=90
G.LEAVE_WAIT=5*30+30
G.BEAT_GRACE=12*30
G.REVEAL_WAIT=150
G.REVEAL_EVERY=15
G.CARD_FRAMES=10*30
G.CARD_REACH=300
local c9={four=4,five=5,six=6}
local aM={eight=8}
G.DETECTIVE_FROM=8
function G.traitors_wanted(count,way)
local fz=way or OF.gamemodes.option_now("traitors")
local per=c9[fz]or c9.four
return math.max(1,math.floor((count or 0)/per))
end
function G.detectives_wanted(count,way)
local dl=way or OF.gamemodes.option_now("dets")
if dl=="off"then return 0 end
if(count or 0)<G.DETECTIVE_FROM then return 0 end
if dl=="one"then return 1 end
local per=aM[dl]or aM.eight
return math.max(1,math.floor((count or 0)/per))
end
local dN={thirty=30,twenty=20,long=45}
function G.prep_seconds(way)
local d7=way or OF.gamemodes.option_now("prep")
if way==nil and d7=="thirty"and G.small_round()then return dN.twenty end
return dN[d7]or 30
end
G.ROUND_KEY="ofM_TcRnd"
G.POST_SECONDS=20
local da={three=3,one=1,four=4,six=6}
function G.rounds_wanted(way)
local fB=way or OF.gamemodes.option_now("rounds")
return da[fB]or da.three
end
G.SMALL_AT=6
G.SMALL_HASTE=180
local am={said=nil,n=1,start=0,small=false}
local function aw()
local co=gGlobalSyncTable[G.ROUND_KEY]
if type(co)~="string"then co=""end
if co~=am.said then
local n,start,eY=string.match(co,"^(%d+):(%d+):?(%d?)$")
am.said,am.n,am.start=co,tonumber(n)or 1,tonumber(start)or 0
am.small=eY=="1"
end
return am
end
function G.small_round()
return aw().small==true
end
function G.haste_start()
return G.small_round()and G.SMALL_HASTE or G.HASTE_START
end
function G.round_no()
return aw().n
end
function G.round_t()
return math.max(0,(OF.gamemodes.since_start()or 0)-aw().start)
end
G.HASTE_START=240
G.HASTE_PER_DEATH=30
G.FIXED_LENGTH=480
G.HASTE_ROOM=360
local function ah()
return OF.gamemodes.option_now("clock")~="fixed"
end
function G.clock_ends()
local dO=tonumber(gGlobalSyncTable.ofGmLimit)or 0
if dO<=0 then return nil,nil end
local start=aw().start
local dP=math.min(dO,start+G.prep_seconds()+(ah()and(G.haste_start()+G.HASTE_ROOM)
or G.FIXED_LENGTH))
if not ah()then return dP,dP end
return math.min(dP,start+G.prep_seconds()+G.haste_start()),dP
end
function G.real_end()
local base,fj=G.clock_ends()
if base==nil then return nil end
if not ah()then return fj end
local fC=#OF.gamemodes.with_role("out")
return math.min(fj,base+fC*G.HASTE_PER_DEATH)
end
function G.phase()
local modes=OF.gamemodes
if modes.current()~=G.mode or modes.state()~=modes.ACTIVE then return nil end
local dQ=gGlobalSyncTable[G.END_KEY]
if type(dQ)=="string"and dQ~=""then return"post"end
if G.round_t()<G.prep_seconds()then return"prep"end
return"active"
end
local me={
traitor=false,mates="",token=nil,dead=false,report=nil,
lastHit=nil,words=nil,card=nil,asked={},
revealSent=nil,revealSeen=nil,shown=nil,activeAt=nil,
kills={},hurt={},bonus=0,innocents=0,
role=nil,jesters="",target=nil,contracts=0,recruit=false,
spyIn=false,marked={},holyAt=0,brothers="",charge=nil,chargeCode=nil,
guardSide=nil,guardAsk=nil,guardWas=nil,guard=nil,
}
G.me=me
local U={said=nil}
local function J()
return OF.util.optional("get_global_timer",0)or 0
end
local function O()
local ge=gNetworkPlayers[0]
return ge~=nil and ge.globalIndex or network_global_index_from_local(0)
end
local function R(role)
return role==X or role==P
end
local function aa()
return R(OF.gamemodes.role(0))
end
local function aF()
local list=OF.gamemodes.with_role(X)
for _,entry in ipairs(OF.gamemodes.with_role(P))do
list[#list+1]=entry
end
return list
end
G.alive=aF
function G.my_role()
local phase=G.phase()
if phase~="active"and phase~="post"and not me.dead then return nil end
if me.role~=nil then return me.role end
if me.traitor then return"t"end
if OF.gamemodes.role(0)==P then return"d"end
if me.report~=nil and me.report.r~=nil then return me.report.r end
return"i"
end
function G.holds_traitor()
return me.traitor
end
local ax={t="traitor",i="innocent",d="detective",h="hitman",j="jester",
k="jackal",s="sidekick",v="survivalist",
y="spy",x="serial killer",m="marker",p="priest",a="amnesiac",g="bodyguard"}
function G.role_word(code)
return ax[code or""]or"unknown"
end
G.CODES="[tidhjksvyxmpag]"
local d3={t="t",h="t",k="k",s="k",j="j",i="i",d="i",v="i",
y="i",p="i",g="i",x="x",m="m",a="a"}
function G.team_of(code)
return d3[code or""]or"i"
end
function G.reads_red(code)
if code=="g"then return(me.guardSide or"i")~="i"end
local d8=G.team_of(code)
return d8~="i"and d8~="a"
end
local cU={t="bad",h="bad",d="info",j="warn",k="accent",s="accent",
x="bad",m="warn",a="warn",g="info"}
function G.role_tone(code)
return cU[code or""]or"good"
end
function G.list_label(bS)
if not me.traitor or bS==0 then return nil end
local gf=gNetworkPlayers[bS]
if gf==nil then return nil end
if OF.secret.set_of(me.mates)[gf.globalIndex]then return"Traitor",255,75,62 end
return nil
end
local mode={
key="turncoat",
outTagsInk=true,
settingPops={
{name="Optional roles...",id="roles",
help="at most three a round, drawn fairly when more roll; none below five players",
keys={"jester","jackal","survivor","hitman","spy","killer","marker","priest","amnesia","guard"},
right=function(m)
local on=0
for _,k in ipairs({"jester","jackal","survivor","hitman","spy","killer","marker","priest",
"amnesia","guard"})do
if OF.gamemodes.option_pick(m.key,k)~="off"then on=on+1 end
end
return on==0 and OF.lang.t("none")or OF.lang.fill("@ on",tostring(on))
end},
},
padKeepsX=true,
name="Turncoat",
blurb="traitors among you - find the bodies, find them",
how="Some of you are traitors. They know each other.\n"
.."The detective is shown to everybody.\n"
.."Thirty seconds to get ready, then the roles are dealt.\n"
.."Everybody carries a gun. R fires, L aims.\n"
.."A death is not announced - Y by a body searches it.\n"
.."The body says who it was and what killed them.\n"
.."X opens the quick chat; /t is the traitors' channel.\n"
.."Traitors and detectives shop on D-pad left.\n"
.."A traitor on its own starts with a credit more.\n"
.."Y takes a gun off the floor.\n"
.."Y beside the tester tests whoever stands on it.\n"
.."The dead see only their own side.\n"
.."Traitors win when every innocent is dead.\n"
.."Innocents win with the traitors gone, or on the clock.\n"
.."Optional roles, each its own option, all off by default:\n"
.."Jester: wins when killed by another; its guns do no harm.\n"
.."Jackal: a third side; one recruit shot makes a sidekick.\n"
.."Survivalist: an unknown innocent with a shop.\n"
.."Hitman: a traitor paid for killing its contracts.\n"
.."Spy: an innocent the traitors see as a mate; it jams /t.\n"
.."Serial killer: a side of one with a sharp knife and a radar.\n"
.."Marker: its shots paint; wins once most carry paint.\n"
.."Priest: its holy shot gathers innocents, or turns on it.\n"
.."Amnesiac: becomes the first unfound body it searches.\n"
.."Bodyguard: guards one player and plays for that side.",
minPlayers=4,
keepPlayers=2,
ownRounds=true,
noAnnounce=true,
saysOut=true,
outWord="DEAD",
outVanishes=true,
hidesAlive=true,
sidePlain=function()
return OF.gamemodes.is_running()==true
end,
music=SEQ_LEVEL_SPOOKY,
teams=false,
caps={tiebreak=false},
tagRule="ffa",
armsKit=true,
knifeDamage=50,
knifeSharpDamage=1000,
armsNoRegen=true,
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
shooterKit=true,
noKillFeed=true,
silentDead=true,
quickChat=true,
idleCounts=true,
room={sweep={"cannons"}},
hackOk=true,
maps={},
mainCourses=true,
levelsOnly=true,
levelsIn={
{level=LEVEL_CASTLE,area=1},{level=LEVEL_CASTLE,area=2},
{level=LEVEL_CASTLE,area=3},
{level=LEVEL_BBH,area=1},{level=LEVEL_HMC,area=1},
{level=LEVEL_SSL,area=2},
},
defaultLimit=30+240,
options={
{key="traitors",name="How many of you are traitors",
help="the share of the lobby dealt the traitor's job",
choices={
{key="four",name="one in four",
help="Turncoat's own share - four at sixteen"},
{key="five",name="one in five",
help="three at sixteen; a harder round for them"},
{key="six",name="one in six",
help="two at sixteen; a long hunt"},
}},
{key="dets",name="Detectives",
help="public innocents everybody can see",
aliases={one="eight"},
choices={
{key="eight",name="one in eight, from eight",
help="two at sixteen, none under eight players"},
{key="off",name="none",
help="nobody is shown to the lobby"},
}},
{key="prep",name="Time to get ready",
help="seconds before the roles are dealt",
choices={
{key="thirty",name="thirty seconds",
help="Turncoat's own preparing time"},
{key="twenty",name="twenty seconds",
help="a lobby that knows the place"},
{key="long",name="forty-five seconds",
help="a new place to walk first"},
}},
{key="clock",name="How the clock runs",
help="a short round every death feeds, or a fixed one",
choices={
{key="haste",name="haste",
help="four minutes, thirty seconds more for each death"},
{key="fixed",name="fixed",
help="eight minutes, whatever happens"},
}},
{key="loadout",name="Weapons",
help="what everybody carries from the start",
choices={
{key="floor",name="floor scramble",
help="a pistol each - the big guns lie about the level"},
{key="dealt",name="a gun and a pistol",
help="each player's gun is dealt by the round"},
{key="same",name="pistols only",
help="everybody the same - aim decides"},
}},
{key="rounds",name="Rounds in a row",
help="rounds back to back, no start card between",
choices={
{key="three",name="three",
help="a short series, then the end card"},
{key="one",name="one",
help="a single round, then the end card"},
{key="four",name="four",
help="a report after every round"},
{key="six",name="six",
help="a long evening in one place"},
}},
{key="karma",name="Karma",
help="killing your own side costs you damage next round",
choices={
{key="on",name="on",
help="Turncoat's own: low karma deals less damage"},
{key="off",name="off",
help="every gun hits as hard as it says"},
}},
{key="dv",name="What the dead see",
help="how much of the round a dead player still sees",
choices={
{key="own",name="own side only",
help="only the living a dead player knows are on its side - and the dead"},
{key="all",name="everything",
help="the dead watch the whole round"},
{key="no",name="nothing",
help="nobody alive until the round ends"},
}},
{key="gone",name="A body whose owner left",
help="whether it can still be searched",
choices={
{key="seal",name="still searchable",
help="the host keeps a sealed copy of each dead report"},
{key="off",name="says nothing",
help="nobody but its owner ever holds a report"},
}},
{key="jester",name="Jester",
help="a fool on no side who wins when another kills it",
choices={
{key="off",name="off",help="no jester"},
{key="now",name="now and then",
help="a jester in two rounds of five, from six players"},
{key="all",name="every round",help="a jester every round, from six players"},
}},
{key="jackal",name="Jackal",
help="a third side: a recruit shot makes a sidekick",
choices={
{key="off",name="off",help="no jackal"},
{key="now",name="now and then",
help="a jackal in two rounds of five, from eight players"},
{key="all",name="every round",
help="a jackal every round from eight - under twelve never with a serial killer"},
}},
{key="survivor",name="Survivalist",
help="an innocent nobody knows about, with a shop of its own",
choices={
{key="off",name="off",help="no survivalist"},
{key="now",name="now and then",
help="a survivalist in two rounds of five, from five players"},
{key="all",name="every round",help="a survivalist every round, from five players"},
}},
{key="hitman",name="Hitman",
help="a traitor with contracts: its credits come from its targets",
choices={
{key="off",name="off",help="no hitman"},
{key="now",name="now and then",
help="a hitman in two rounds of five, from six players"},
{key="all",name="every round",help="one traitor is the hitman every round, from six players"},
}},
{key="spy",name="Spy",
help="an innocent the traitors see as a mate - jams /t",
choices={
{key="off",name="off",help="no spy"},
{key="now",name="now and then",
help="a spy in two rounds of five, from seven players"},
{key="all",name="every round",help="a spy every round, from seven players"},
}},
{key="killer",name="Serial killer",
help="a side of one: knife, radar, armour and a shop",
choices={
{key="off",name="off",help="no serial killer"},
{key="now",name="now and then",
help="a serial killer in two rounds of five, from eight players"},
{key="all",name="every round",
help="a serial killer every round from eight - under twelve never with a jackal"},
}},
{key="marker",name="Marker",
help="its shots paint - wins once most carry paint",
choices={
{key="off",name="off",help="no Marker"},
{key="now",name="now and then",
help="a Marker in two rounds of five, from seven players"},
{key="all",name="every round",help="a Marker every round, from seven players"},
}},
{key="priest",name="Priest",
help="an innocent whose holy shot gathers - or kills it",
choices={
{key="off",name="off",help="no priest"},
{key="now",name="now and then",
help="a priest in two rounds of five, from seven players"},
{key="all",name="every round",help="a priest every round, from seven players"},
}},
{key="amnesia",name="Amnesiac",
help="no side till it searches an unfound body - then its role",
choices={
{key="off",name="off",help="no amnesiac"},
{key="now",name="now and then",
help="an amnesiac in two rounds of five, from seven players"},
{key="all",name="every round",help="an amnesiac every round, from seven players"},
}},
{key="guard",name="Bodyguard",
help="guards one player, learns what it is and plays for its side",
choices={
{key="off",name="off",help="no bodyguard"},
{key="now",name="now and then",
help="a bodyguard in two rounds of five, from six players"},
{key="all",name="every round",help="a bodyguard every round, from six players"},
}},
{key="tester",name="Traitor tester",
help="a pad: green for the innocents, red for the rest",
choices={
{key="auto",name="in the level from six",
help="a pad from the start once six play - below that detectives buy it"},
{key="room",name="one in the level",
help="in the level from the start; detectives buy a second"},
{key="shop",name="detectives buy it",
help="only a detective's shop has one"},
{key="off",name="off",help="no tester"},
}},
},
}
mode.listLabel=G.list_label
G.mode=mode
G.fairBooks={}
function G.fair_book(code)
local cV=G.fairBooks[code]
if cV==nil then
cV={job="turncoat."..tostring(code)}
G.fairBooks[code]=cV
end
return cV
end
G.EXTRA_ROLES={
{key="jester",code="j",least=6},
{key="jackal",code="k",least=8},
{key="survivor",code="v",least=5},
{key="hitman",code="h",least=6},
{key="spy",code="y",least=7},
{key="killer",code="x",least=8},
{key="marker",code="m",least=7},
{key="priest",code="p",least=7},
{key="amnesia",code="a",least=7},
{key="guard",code="g",least=6},
}
G.EXTRA_CHANCE=0.4
G.EXTRA_SHARE=0.34
G.EXTRA_MOST=3
function G.extra_room(dm)
return math.min(G.EXTRA_MOST,math.floor((tonumber(dm)or 0)*G.EXTRA_SHARE+1e-9))
end
G.KILLER_SHARE=0.3
G.KILLERS_APART_UNDER=12
G.KILLER_CODES={k=true,x=true}
function G.killer_budget(count)
return math.ceil((tonumber(count)or 0)*G.KILLER_SHARE-1e-9)
end
function G.killer_fits(code,bT,count,dn)
if not G.KILLER_CODES[code]then return true end
bT=bT or{}
count=tonumber(count)or 0
local b7=tonumber(dn)or 0
for c in pairs(bT)do
if G.KILLER_CODES[c]then b7=b7+1 end
end
if b7+1>G.killer_budget(count)then return false end
if count<G.KILLERS_APART_UNDER then
if(code=="k"and bT.x~=nil)or(code=="x"and bT.k~=nil)then return false end
end
return true
end
function G.extra_dealt(spec,count,fD,way)
if type(spec)~="table"then return false end
local dp=way or OF.gamemodes.option_now(spec.key)
if dp~="all"and dp~="now"then return false end
if(count or 0)<spec.least then return false end
if dp=="now"then return(tonumber(fD)or 1)<G.EXTRA_CHANCE end
return true
end
local bh={"smg","ar","shotgun","mpistol","smg","ar","shotgun",
"mpistol","sniper","lmg"}
G.PRIMARIES=bh
function G.gun_for(cJ,seed)
local gg=((tonumber(seed)or 0)*7919+(tonumber(cJ)or 0)*104729)%1000003
return bh[(gg%#bh)+1]
end
local a3={key="turncoat",name="Dealt",primary="smg",secondary="pistol",move=1}
function mode.arms_class()
local way=OF.gamemodes.option_now("loadout")
if way=="same"or way=="floor"or way==nil then
a3.primary="pistol"
else
a3.primary=G.gun_for(O(),OF.packet_round())
end
return a3
end
function mode.arms_scale(data)
if G.phase()~="active"then return 0 end
if me.role=="m"and data~=nil and me.marked[tonumber(data.k)or-1]then return 0 end
if OF.util.asks(OF.turncoatgear,"scale")then return OF.turncoatgear.scale(data)end
return 1
end
function mode.knife_sharp()
if G.phase()~="active"then return false end
if me.role=="x"and not me.dead then return true end
local gh=OF.turncoatgear
return gh~=nil and type(gh.has)=="function"and type(gh.role)=="function"
and gh.has("knife")and gh.role()=="t"
end
function mode.arms_heard(data,d9)
local k=tonumber(data.k)
if(tonumber(d9)or 1)<=0 and G.phase()=="active"and G.silent_hit(data)then
OF.util.publish_row(0,G.FX_ROW,G.fx_of(0)|G.FX_HUSH)
end
local db={k=k,w=tonumber(data.w),z=tonumber(data.z),at=J(),
ex=tonumber(data.ex),ey=tonumber(data.ey),ez=tonumber(data.ez)}
if db.ex==nil and k~=nil then
local gj=OF.util.local_from_global(k)
local o=gj~=nil and gMarioStates[gj]or nil
if o~=nil and o.pos~=nil then db.ex,db.ey,db.ez=o.pos.x,o.pos.y,o.pos.z end
end
me.lastHit=db
if k~=nil and G.phase()=="active"and not me.dead then
me.hurt[k]=(me.hurt[k]or 0)+math.max(0,math.floor(tonumber(data.d)or 0))
end
end
function G.silent_hit(data)
if type(data)~="table"then return false end
local w=tonumber(data.w)
if OF.arms~=nil and w~=nil and w==OF.arms.KNIFE_W then return true end
if w~=nil and OF.util.asks(OF.turncoatgear,"is_quarrel")and OF.turncoatgear.is_quarrel(w)then return true end
return OF.arms~=nil and OF.arms.ZONE~=nil and tonumber(data.z)==OF.arms.ZONE.head
end
OF.gamemodes.hook("turncoat",HOOK_CHARACTER_SOUND,function(m,sound)
if m==nil or CHAR_SOUND_DYING==nil or sound~=CHAR_SOUND_DYING then return end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.fx_of(m.playerIndex)&G.FX_HUSH~=0 then return 0 end
end)
G.CAMP_AFTER=150*30
G.CAMP_EVERY=4*30
G.PUFF_HEARD=4000
local bB="ofTcPuff"
function G.note_act()
me.lastAct=J()
end
local function cN(x,y,z)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
if dx*dx+dy*dy+dz*dz>G.PUFF_HEARD*G.PUFF_HEARD then return false end
return OF.util.asks(OF.celebrate,"puff")and OF.celebrate.puff(x,y+40,z)
end
function G.camp_frame(m)
local now=J()
me.lastAct=me.lastAct or now
if now-me.lastAct<G.CAMP_AFTER then return false end
if me.puffAt~=nil and now-me.puffAt<G.CAMP_EVERY then return false end
me.puffAt=now
local x,y,z=math.floor(m.pos.x+0.5),math.floor(m.pos.y+0.5),math.floor(m.pos.z+0.5)
cN(x,y,z)
OF.groups.send("MODE",OF.packet_stamp({ofp=bB,x=x,y=y,z=z}))
return true
end
OF.packet_kind(bB,{round=true,fields={x="int",y="int",z="int"}},function(data)
if G.phase()~="active"then return end
cN(data.x,data.y,data.z)
end)
G.CALL_REACH=280
G.CALL_FRAMES=30*30
function G.body_called(owner,cp)
if OF.gamemodes.role(0)~=P or not OF.util.asks(OF.corpse,"round_bodies")then return false end
local sm=gMarioStates[cp or-1]
for _,o in ipairs(OF.corpse.round_bodies())do
if OF.corpse.owner_of(o)==tonumber(owner)and sm~=nil and sm.pos~=nil then
local dx,dy,dz=o.oPosX-sm.pos.x,o.oPosY-sm.pos.y,o.oPosZ-sm.pos.z
if dx*dx+dy*dy+dz*dz<=(G.CALL_REACH+120)^2 then
me.calls=me.calls or{}
me.calls[#me.calls+1]={x=o.oPosX,y=o.oPosY,z=o.oPosZ,at=J()}
return true
end
end
end
return false
end
function mode.arms_killed(data)
local v=data~=nil and tonumber(data.v)or nil
if v==nil or me.dead or G.phase()~="active"then return false end
me.kills[#me.kills+1]=v
G.note_act()
if me.role=="g"and v==me.charge then G.guard_failed(true)end
if me.role=="h"and v==me.target then
me.contracts=me.contracts+1
me.target=nil
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("Contract done: @ credits",tostring(G.CONTRACT_PAY)),"bad",4)
end
end
if data.c=="knife"and OF.util.asks(OF.turncoatgear,"spend")then OF.turncoatgear.spend("knife")end
local gk=OF.util.local_from_global(v)
if me.traitor and gk~=nil and OF.gamemodes.role(gk)==P then
me.bonus=me.bonus+1
end
return true
end
function G.take_hazard(d,word)
if not aa()or G.phase()~="active"then return false end
if not OF.util.asks(OF.arms,"hurt_self")then return false end
me.lastHit={c=word,at=J()}
return OF.arms.hurt_self(math.floor(d+0.5),OF.lang.fill("Killed by @",word))
end
G.CREDITS={t=2,d=1,h=1,k=1,v=1,x=1}
G.CONTRACT_PAY=2
G.AWARD_SHARE=0.35
G.ALONE_BONUS=1
function G.alone_bonus(eZ,cW)
if cW==nil then cW=G.small_round()end
if cW then return 0 end
if OF.secret.count_of(eZ or"")>1 then return 0 end
return G.ALONE_BONUS
end
function G.earned()
if me.dead or G.phase()~="active"then return 0 end
if me.role=="h"then
return G.CREDITS.h+me.contracts*G.CONTRACT_PAY+me.bonus
end
if me.role=="k"then return G.CREDITS.k+me.bonus end
if me.role=="x"then return G.CREDITS.x+#me.kills+me.bonus end
if me.traitor then
local d4=OF.secret.set_of(me.mates)
local dq=0
for _,entry in ipairs(OF.gamemodes.with_role(T))do
if entry.np~=nil and not d4[entry.np.globalIndex]then dq=dq+1 end
end
local steps=0
if me.innocents>0 then steps=math.floor(dq/me.innocents/G.AWARD_SHARE+1e-9)end
return G.CREDITS.t+steps+me.bonus+G.alone_bonus(me.mates)
end
if OF.gamemodes.role(0)==P or me.role=="v"then
local found=gGlobalSyncTable[G.FOUND_KEY]
local bL=0
if type(found)=="string"then
for _ in string.gmatch(found,"%-?%d+:[th]")do bL=bL+1 end
end
return(me.role=="v"and G.CREDITS.v or G.CREDITS.d)+bL+me.bonus
end
return 0
end
function G.my_book()
return G.book_of(G.my_side())
end
function G.book_of(b8)
if b8=="t"then return ay end
if b8=="k"then return az end
if b8=="j"then return aJ end
if b8=="x"then return av end
if b8=="m"then return aA end
if b8=="a"then return aB end
return nil
end
function G.my_side()
local code=G.my_code()
if code=="g"then return me.guardSide or"i"end
return G.team_of(code)
end
function G.my_code()
if me.role~=nil then return me.role end
if me.traitor then return"t"end
if OF.gamemodes.role(0)==P then return"d"end
return"i"
end
function G.ask_gear(ea,x,y,z,q)
if not(me.traitor or me.role=="x")or me.dead or me.token==nil then return false end
if G.phase()~="active"then return false end
local token=me.token
local r=OF.packet_round()
x,y,z=math.floor((x or 0)+0.5),math.floor((y or 0)+0.5),math.floor((z or 0)+0.5)
if OF.util.is_host()then
return OF.util.asks(OF.turncoatgear,"hear_gear")
and OF.turncoatgear.hear_gear({r=r,t=token,i=ea,x=x,y=y,z=z})
end
return OF.util.send_anonymous({ofp=bt,r=r,t=token,i=ea,x=x,y=y,z=z,
q=tonumber(q)})
end
function G.token_heard(t)
if not OF.util.is_host()then return false end
local n=tonumber(t)
if n==nil then return false end
return(ay.tokens~=nil and ay.tokens[n]~=nil)or(av.tokens~=nil and av.tokens[n]~=nil)
end
function mode.arms_targets()
if G.phase()~="active"or not OF.util.asks(OF.turncoatgear,"targets")then return{}end
return OF.turncoatgear.targets()
end
function mode.arms_hit_actor(id,d)
if not OF.util.asks(OF.turncoatgear,"shoot")then return false end
return OF.turncoatgear.shoot(id,d)
end
function mode.may_attack(dr,eb)
local _,_=dr,eb
return false
end
function mode.kit_allows(kind)
local _=kind
return false
end
local N={traitors=0,dealtYet=false,dealtFrame=0,peakHeard=0,winHold=0,
quiet=0,realEnd=nil,preppedYet=false,nextAt=nil,found={}}
local function aZ()
if not OF.util.is_host()then return false end
N.dealtYet=true
N.dealtFrame=0
local players=OF.gamemodes.with_role(X)
if#players==0 then return false end
local it=OF.secret.deal_weighted(ay,players,G.traitors_wanted(#players))
local aN,aV={},{}
for _,entry in ipairs(players)do
if it[entry.localIndex]and entry.np~=nil then
table.insert(aN,entry)
elseif not it[entry.localIndex]then
table.insert(aV,entry)
end
end
N.traitors=#aN
local ae,dc,bU={},nil,{}
for _,spec in ipairs(G.EXTRA_ROLES)do
local fE=OF.secret.private_roll()
local dt=G.fair_book(spec.code)
if G.extra_dealt(spec,#players,fE)then
if spec.code=="h"then
for g7 in pairs(#aN>0 and OF.secret.deal_weighted(dt,aN,1,nil,dt.job)or{})do
for _,entry in ipairs(aN)do if entry.localIndex==g7 then dc=entry end end
end
else
bU[#bU+1]={code=spec.code,book=dt,order=OF.secret.private_roll()}
end
end
end
table.sort(bU,function(a,b)return a.order<b.order end)
local room=G.extra_room(#aV)
for _,one in ipairs(bU)do
if room>0 and#aV>1 and G.killer_fits(one.code,ae,#players,N.traitors)then
room=room-1
for g8 in pairs(OF.secret.deal_weighted(one.book,aV,1,nil,one.book.job))do
for at,entry in ipairs(aV)do
if entry.localIndex==g8 then ae[one.code]=table.remove(aV,at)break end
end
end
end
end
N.kDealt=ae.k~=nil and 1 or 0
N.jDealt=ae.j~=nil and 1 or 0
N.xDealt=ae.x~=nil and 1 or 0
local bn={}
for _,entry in ipairs(aN)do table.insert(bn,entry.np.globalIndex)end
local dR=ae.y~=nil and ae.y.np~=nil and ae.y.np.globalIndex or nil
if dR~=nil then table.insert(bn,dR)end
table.sort(bn)
for i,g9 in ipairs(bn)do bn[i]=tostring(g9)end
local du=table.concat(bn,",")
local cO=dR~=nil and string.format("%06x",math.random(0,0xFFFFFF))or nil
local fF=ae.j~=nil and ae.j.np~=nil and tostring(ae.j.np.globalIndex)or nil
for _,entry in ipairs(aN)do
OF.secret.tell(entry,OF.packet_stamp({ofp=aU,k=entry==dc and"h"or true,
w=du,j=fF,y=dR~=nil and 1 or nil,ys=cO}),function(data)G.take_the_deal(data)end)
end
for code,entry in pairs(ae)do
if entry.np~=nil then
OF.secret.tell(entry,OF.packet_stamp({ofp=aU,k=code,
w=tostring(entry.np.globalIndex),ys=code=="y"and cO or nil}),
function(data)G.take_the_deal(data)end)
end
end
local want=G.detectives_wanted(#players)
if want>0 and OF.util.asks(OF.turncoatgear,"clean_pool")then aV=OF.turncoatgear.clean_pool(aV,want)end
if want>0 then
local guards=OF.gamemodes.deal_fair(aV,want,"detective",{over=players})
for _,entry in ipairs(aV)do
if guards[entry.localIndex]then
OF.gamemodes.set_role(entry.localIndex,P)
end
end
end
return N.traitors>0
end
G.deal_the_round=aZ
G.DEALT_CODES={t=true,h=true,j=true,k=true,v=true,
y=true,x=true,m=true,p=true,a=true,g=true}
function G.take_the_deal(data)
local code=data.k==true and"t"or tostring(data.k or"")
if not G.DEALT_CODES[code]then return false end
me.role=code~="t"and code or nil
me.traitor=G.team_of(code)=="t"
if type(data.w)=="string"then me.mates=data.w end
me.jesters=me.traitor and type(data.j)=="string"and data.j or""
me.spyIn=me.traitor and tonumber(data.y)==1
me.spyWord=(me.spyIn or code=="y")and type(data.ys)=="string"and data.ys or nil
me.spyDown=false
if me.traitor then me.innocents=math.max(0,#aF()-OF.secret.count_of(me.mates))end
me.recruit=code=="k"
me.target,me.contracts=nil,0
me.marked,me.holyAt={},0
me.brothers=code=="p"and tostring(O())or""
me.charge,me.chargeCode,me.guardSide,me.guardAsk,me.guardWas=nil,nil,nil,nil,nil
local dv=G.my_book()
me.token=dv~=nil and OF.secret.new_token()or nil
if dv~=nil then dv.pulseIn=0 end
me.shown=nil
return true
end
OF.gamemodes.hook("turncoat",HOOK_ON_PACKET_RECEIVE,function(data)
if type(data)~="table"then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(ay,data)then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(az,data)then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(aJ,data)then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(av,data)then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(aA,data)then return end
if OF.util.asks(OF.secret,"receive")and OF.secret.receive(aB,data)then return end
if data.ofp~=aU then return end
if data.from~=0 then return end
if OF.util.asks(OF.pass,"settled")and OF.pass.settled()
and not OF.pass.is_mine(data.pk)then
return
end
if OF.gamemodes.current()~=mode then return end
if data.k~=nil then G.take_the_deal(data)end
end)
function G.jester_killed_by_player()
if me.role~="j"then return false end
local dd=me.lastHit
if dd==nil or dd.c~=nil or dd.k==nil then return false end
if dd.k==O()then return false end
return J()-(dd.at or-9999)<=G.CAUSE_WINDOW
end
function mode.arms_outgoing(aG,d)
if G.phase()~="active"then return 1 end
if me.dead or OF.gamemodes.role(0)==T then return 0 end
if me.role=="j"then return 0 end
if me.role=="k"and me.recruit and G.recruit(aG)then return 0 end
if me.role=="m"then
G.paint(aG)
return 0
end
if me.role=="p"and J()>=me.holyAt and G.bless(aG)then return 0 end
if me.role=="g"and me.charge~=nil then
local gl=gNetworkPlayers[aG or-1]
if gl~=nil and gl.globalIndex==me.charge then
local fG=tonumber(d)~=nil and d*G.GUARD_REFLECT or G.GUARD_KNIFE
if OF.util.asks(OF.arms,"hurt_self")then
OF.arms.hurt_self(math.floor(fG+0.5),OF.lang.t("You hurt your own charge"))
end
return tonumber(d)~=nil and G.GUARD_DEALT or 0
end
end
return 1
end
G.RECRUIT_REACH=6000
function G.recruit(aH)
local fH=gNetworkPlayers[aH or-1]
if fH==nil or aH==0 or not fH.connected then return false end
if OF.gamemodes.role(aH)~=X then return false end
me.recruit=false
OF.util.report(OF.util.send_to_player(aH,OF.packet_stamp({ofp=aY,
k=O(),v=fH.globalIndex})))
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
return true
end
function G.hear_recruit(data)
if G.phase()~="active"then return false end
if tonumber(data.v)~=O()then return false end
local li=OF.util.local_from_global(tonumber(data.k)or-1)
if li==nil or li==0 or not R(OF.gamemodes.role(li))then return false end
local refused=me.dead or not aa()
local o,m=gMarioStates[li],gMarioStates[0]
if not refused and o~=nil and m~=nil and o.pos~=nil and m.pos~=nil then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
refused=dx*dx+dy*dy+dz*dz>G.RECRUIT_REACH*G.RECRUIT_REACH
end
local dS=not refused and OF.gamemodes.role(0)==X and me.role~="j"
and G.team_of(me.role)~="k"
OF.util.report(OF.util.send_to_player(li,OF.packet_stamp({ofp=bA,k=tonumber(data.k),
f=O(),ok=dS and 1 or 0})))
if not dS then return false end
if me.role=="y"and me.spyWord~=nil then
OF.groups.send("MODE",OF.packet_stamp({ofp=a2,s=me.spyWord}))
me.spyWord=nil
end
local old=G.my_book()
if old~=nil and me.token~=nil then OF.secret.retire(old,me.token)end
me.role,me.traitor="s",false
me.mates=tostring(math.floor(tonumber(data.k)))..","..tostring(O())
me.jesters,me.target,me.innocents,me.bonus="",nil,0,0
me.token=OF.secret.new_token()
az.pulseIn=0
G.note_act()
if OF.util.asks(OF.hud,"banner")then
local gm=gNetworkPlayers[li]
OF.hud.banner("role",OF.lang.t("YOU ARE THE SIDEKICK"),
OF.lang.fill("The jackal is @ - win with them",gm~=nil and OF.util.display_name(gm.name,16)or"?"),
{tone="warn"})
end
G.sting("s")
return true
end
OF.packet_kind(aY,{round=true,fields={k="gi",v="gi"}},G.hear_recruit)
function G.hear_side(data)
if me.role~="k"or me.dead or tonumber(data.k)~=O()then return false end
local fI=OF.util.local_from_global(tonumber(data.f)or-1)
if fI==nil or fI==0 then return false end
if tonumber(data.ok)~=1 then
me.recruit=true
if OF.util.asks(OF.notify,"show")then OF.notify.show("That one cannot be recruited - the shot is back","warn",4)end
return false
end
me.mates=me.mates..","..tostring(math.floor(tonumber(data.f)))
local gn=gNetworkPlayers[fI]
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("@ is your sidekick",gn~=nil and gn.name or"?"),"good",5)
end
return true
end
OF.packet_kind(bA,{round=true,fields={k="gi",f="gi",ok="int"}},G.hear_side)
function G.pick_target()
local d5,e_,mine=OF.secret.set_of(me.mates),OF.secret.set_of(me.jesters),O()
local b9={}
for _,entry in ipairs(aF())do
local ec=entry.np~=nil and entry.np.globalIndex or nil
if ec~=nil and ec~=mine and not d5[ec]and not e_[ec]then b9[#b9+1]=ec end
end
table.sort(b9)
if#b9==0 then return nil end
return b9[(OF.secret.new_token()%#b9)+1]
end
function G.roles_frame()
if me.dead or G.phase()~="active"then return false end
if me.token~=nil and OF.gamemodes.role(0)==OF.gamemodes.WAITING then
local ed=G.my_book()
if ed~=nil then OF.secret.retire(ed,me.token)end
me.token=nil
return true
end
if me.role=="m"then return G.marker_frame()end
if me.role=="g"then return G.guard_frame()end
if me.role=="h"then
local gp=me.target~=nil and OF.util.local_from_global(me.target)or nil
if gp==nil or not R(OF.gamemodes.role(gp))then
me.target=G.pick_target()
local fk=me.target~=nil and OF.util.local_from_global(me.target)or nil
local gq=fk~=nil and gNetworkPlayers[fk]or nil
if gq~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("New contract: @",gq.name),"bad",5)
end
end
return true
end
if me.role=="s"then
local mine=O()
local bV=nil
for gr in string.gmatch(me.mates,"%d+")do
if tonumber(gr)~=mine and bV==nil then bV=tonumber(gr)end
end
local gs=bV~=nil and OF.util.local_from_global(bV)or nil
if gs==nil or not R(OF.gamemodes.role(gs))then
me.role="k"
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("YOU ARE THE JACKAL NOW"),OF.lang.t("Your jackal is gone - win it alone"),
{tone="warn"})
end
end
return true
end
return false
end
function G.spy_jammed()
if not me.spyIn then return false end
if me.spyDown then return false end
local found=gGlobalSyncTable[G.FOUND_KEY]
return not(type(found)=="string"and string.find(found,":y",1,true)~=nil)
end
function G.join_side(code,dw,keep)
local old=G.my_book()
if old~=nil and me.token~=nil then OF.secret.retire(old,me.token)end
local bM=G.team_of(code)
if keep then
me.guardSide=bM
else
me.role=(code~="t"and code~="i")and code or nil
me.traitor=bM=="t"
end
local mine,list=O(),{}
if bM=="t"or bM=="k"then
for gt in string.gmatch(dw or"","%d+")do
if tonumber(gt)~=mine then list[#list+1]=tostring(tonumber(gt))end
end
end
list[#list+1]=tostring(mine)
me.mates=(bM=="t"or bM=="k")and table.concat(list,",")or""
me.recruit,me.target,me.contracts,me.marked,me.holyAt=false,nil,0,{},0
if code=="p"then me.brothers=tostring(mine)end
if me.traitor then me.innocents=math.max(0,#aF()-OF.secret.count_of(me.mates))end
local dA=G.my_book()
me.token=dA~=nil and OF.secret.new_token()or nil
if dA~=nil then dA.pulseIn=0 end
for _,ha in ipairs(list)do
local e0=OF.util.local_from_global(tonumber(ha))
if e0~=nil and e0~=0 and R(OF.gamemodes.role(e0))then
OF.util.report(OF.util.send_to_player(e0,OF.packet_stamp({ofp=bx,f=mine,c=bM})))
end
end
G.note_act()
return true
end
function G.hear_join(data)
if G.phase()~="active"or me.dead or not G.has_side()then return false end
if tostring(data.c)~=G.my_side()then return false end
local e1=OF.util.local_from_global(tonumber(data.f)or-1)
if e1==nil or e1==0 or not R(OF.gamemodes.role(e1))then return false end
local f=math.floor(tonumber(data.f))
if OF.secret.set_of(me.mates)[f]then return false end
me.mates=me.mates~=""and(me.mates..","..tostring(f))or tostring(f)
local gu=gNetworkPlayers[e1]
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("@ joined your side",gu~=nil and gu.name or"?"),"warn",5)
end
return true
end
OF.packet_kind(bx,{round=true,fields={f="gi",c="str"}},G.hear_join)
function G.hear_spy(data)
if not me.spyIn or me.spyWord==nil then return false end
if tostring(data.s)~=me.spyWord then return false end
me.spyDown=true
return true
end
OF.packet_kind(a2,{round=true,fields={s="str"}},G.hear_spy)
G.MARK_SHARE,G.MARK_LEAST,G.MARK_MOST=0.75,4,9
function G.marker_need(ee)
local need=math.ceil(G.MARK_SHARE*(tonumber(ee)or 0)-1e-9)
return math.min(G.MARK_MOST,math.max(G.MARK_LEAST,need))
end
function G.marker_count()
local mine,bW,have=O(),0,0
for _,entry in ipairs(aF())do
local fJ=entry.np~=nil and entry.np.globalIndex or nil
if fJ~=nil and fJ~=mine then
bW=bW+1
if me.marked[fJ]then have=have+1 end
end
end
return have,G.marker_need(bW),bW
end
function G.paint(a4)
local e2=gNetworkPlayers[a4 or-1]
if e2==nil or a4==0 or not R(OF.gamemodes.role(a4))then return false end
if me.marked[e2.globalIndex]then return false end
me.marked[e2.globalIndex]=true
local have,need=G.marker_count()
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("Painted @ - @ to go",e2.name,tostring(math.max(0,need-have))),
"warn",3)
end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
return true
end
function G.marker_frame()
if me.role~="m"or me.token==nil then return false end
local have,need,ef=G.marker_count()
if ef<math.min(G.MARK_LEAST,need)or have<need then return false end
OF.secret.claim(aA,me.token)
me.token=nil
return true
end
G.HOLY_RELOAD=45*30
G.HOLY_STING=30
G.HOLY={none=0,joined=1,sting=2,smite=3,backfire=4}
function G.bless(aI)
local fK=gNetworkPlayers[aI or-1]
if fK==nil or aI==0 or not fK.connected then return false end
if not R(OF.gamemodes.role(aI))then return false end
me.holyAt=J()+G.HOLY_RELOAD
OF.util.report(OF.util.send_to_player(aI,OF.packet_stamp({ofp=bw,
k=O(),v=fK.globalIndex})))
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
return true
end
function G.holy_verdict()
local code,eg=G.my_code(),G.my_side()
if code=="p"then return G.HOLY.none end
if code=="d"or code=="m"then return G.HOLY.sting end
if code=="s"then return G.HOLY.smite end
if eg=="i"or eg=="a"then return G.HOLY.joined end
return G.HOLY.backfire
end
function G.hear_holy(data)
if G.phase()~="active"or me.dead or not aa()then return false end
if tonumber(data.v)~=O()then return false end
local e3=OF.util.local_from_global(tonumber(data.k)or-1)
if e3==nil or e3==0 or not R(OF.gamemodes.role(e3))then return false end
local cX=G.holy_verdict()
OF.util.report(OF.util.send_to_player(e3,OF.packet_stamp({ofp=aK,
k=tonumber(data.k),f=O(),ok=cX})))
if cX==G.HOLY.sting and OF.util.asks(OF.arms,"hurt_self")then
me.lastHit={k=tonumber(data.k),at=J()}
OF.arms.hurt_self(G.HOLY_STING,OF.lang.t("The holy shot stung you"))
elseif cX==G.HOLY.smite and OF.util.asks(OF.arms,"hurt_self")then
me.lastHit={k=tonumber(data.k),at=J()}
OF.arms.hurt_self(1000,OF.lang.t("Struck down by the holy shot"))
end
return cX
end
OF.packet_kind(bw,{round=true,fields={k="gi",v="gi"}},G.hear_holy)
function G.hear_holy_said(data)
if me.role~="p"or me.dead or tonumber(data.k)~=O()then return false end
local fL=OF.util.local_from_global(tonumber(data.f)or-1)
if fL==nil or fL==0 then return false end
local gv=gNetworkPlayers[fL]
local name=gv~=nil and OF.util.plain(gv.name)or"?"
local ok=tonumber(data.ok)or 0
local function say(text,fM)if OF.util.asks(OF.notify,"show")then OF.notify.show(text,fM,5)end end
if ok==G.HOLY.joined then
local f=math.floor(tonumber(data.f))
if not OF.secret.set_of(me.brothers)[f]then me.brothers=me.brothers..","..tostring(f)end
G.send_brothers()
say(OF.lang.fill("@ joined your brotherhood",name),"good")
elseif ok==G.HOLY.backfire then
say(OF.lang.t("The holy shot turned back on you"),"bad")
me.lastHit={k=tonumber(data.f),at=J()}
if OF.util.asks(OF.arms,"hurt_self")then OF.arms.hurt_self(1000,OF.lang.t("The holy shot turned back on you"))end
elseif ok==G.HOLY.smite then
say(OF.lang.fill("The holy shot struck @ down",name),"warn")
elseif ok==G.HOLY.sting then
say(OF.lang.fill("The holy shot stung @",name),"info")
else
say(OF.lang.t("Another priest - nothing happens"),"info")
end
return ok
end
OF.packet_kind(aK,{round=true,fields={k="gi",f="gi",ok="int"}},G.hear_holy_said)
function G.send_brothers()
local mine=O()
for gw in pairs(OF.secret.set_of(me.brothers))do
local fN=gw~=mine and OF.util.local_from_global(gw)or nil
if fN~=nil and fN~=0 then
OF.util.report(OF.util.send_to_player(fN,OF.packet_stamp({ofp=aR,
f=mine,b=me.brothers})))
end
end
return true
end
function G.hear_brothers(data)
if G.phase()~="active"or me.dead or type(data.b)~="string"then return false end
local list=OF.secret.set_of(data.b)
if not list[O()]or not list[tonumber(data.f)or-1]then return false end
local first=me.brothers==""
me.brothers=data.b
if first and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.t("You are in the priest's brotherhood"),"good",5)
end
return true
end
OF.packet_kind(aR,{round=true,fields={f="gi",b="str"}},G.hear_brothers)
G.REMEMBERS={i="i",d="i",y="i",g="i",v="v",p="p",t="t",h="h",
k="k",s="s",j="j",x="x",m="m"}
function G.remember(code,dB)
if me.role~="a"or me.dead then return false end
local into=G.REMEMBERS[code or""]
if into==nil then return false end
if me.token~=nil then
local token=me.token
if OF.util.is_host()then
G.hear_amne({t=token,c=into})
else
OF.util.report(OF.util.send_anonymous({ofp=bz,t=token,c=into}))
end
end
G.join_side(into,dB)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("YOU REMEMBER WHO YOU ARE"),
OF.lang.fill("You are @ now",OF.lang.t(G.role_word(into))),{tone=G.role_tone(into)})
end
G.sting(into)
me.shown=true
return true
end
function G.hear_amne(data)
if not OF.util.is_host()or G.phase()~="active"then return false end
local t,into=tonumber(data.t),tostring(data.c or"")
if t==nil or aB.tokens==nil or aB.tokens[t]==nil or ax[into]==nil then return false end
OF.groups.toast("MODE","An amnesiac remembered who it is: @","warn",6,G.role_word(into))
return true
end
OF.packet_kind(bz,{round=true,fields={t="int",c="str"}},G.hear_amne)
G.GUARD_DEALT,G.GUARD_REFLECT,G.GUARD_KNIFE,G.GUARD_FAIL=0.1,1.5,75,20
G.GUARD_RETRY=3*30
G.GUARD_SIDES={t=true,k=true,x=true}
function G.guard_pick()
local mine,ca=O(),{}
for _,entry in ipairs(aF())do
local e4=entry.np~=nil and entry.np.globalIndex or nil
if e4~=nil and e4~=mine and e4~=me.guardWas then ca[#ca+1]=e4 end
end
table.sort(ca)
me.guardAsk=J()
if#ca==0 then return nil end
local e5=ca[(OF.secret.new_token()%#ca)+1]
me.charge,me.chargeCode=e5,nil
local fO=OF.util.local_from_global(e5)
if fO~=nil and fO~=0 then
OF.util.report(OF.util.send_to_player(fO,OF.packet_stamp({ofp=aL,k=mine,v=e5})))
end
return e5
end
function G.hear_guard(data)
if G.phase()~="active"or me.dead or tonumber(data.v)~=O()then return false end
local eh=OF.util.local_from_global(tonumber(data.k)or-1)
if eh==nil or eh==0 then return false end
local gx=gNetworkPlayers[eh]
local name=gx~=nil and OF.util.name_safe(gx.name)or"?"
if tonumber(data.g)==0 then
if me.guard==tonumber(data.k)then me.guard=nil end
if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.fill("Your bodyguard @ is dead",name),"bad",5)end
return true
end
if not aa()or not R(OF.gamemodes.role(eh))then return false end
me.guard=tonumber(data.k)
local dC=G.my_side()
local dT={ofp=aX,k=tonumber(data.k),f=O(),c=G.my_code(),s=dC}
if dC=="t"or dC=="k"then dT.w=me.mates end
OF.util.report(OF.util.send_to_player(eh,OF.packet_stamp(dT)))
if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.fill("@ is your bodyguard",name),"good",5)end
return true
end
OF.packet_kind(aL,{round=true,fields={k="gi",v="gi",g="int?"}},G.hear_guard)
function G.hear_guarded(data)
if me.role~="g"or me.dead or tonumber(data.k)~=O()then return false end
if tonumber(data.f)~=me.charge then return false end
local code=tostring(data.c or"i")
if ax[code]==nil then code="i"end
me.chargeCode=code
local fP=G.GUARD_SIDES[tostring(data.s or"")]and tostring(data.s)or"i"
G.join_side(fP,type(data.w)=="string"and data.w or"",true)
local gy=OF.util.local_from_global(me.charge)
local gz=gy~=nil and gNetworkPlayers[gy]or nil
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("You guard @, @ - you play for their side",
gz~=nil and gz.name or"?",OF.lang.t(G.role_word(code))),G.role_tone(code),6)
end
return true
end
OF.packet_kind(aX,{round=true,
fields={k="gi",f="gi",c="str",s="str",w="str?"}},G.hear_guarded)
function G.guard_failed(dD)
if me.role~="g"or me.dead then return false end
me.guardWas,me.charge,me.chargeCode=me.charge,nil,nil
me.guardAsk=J()
if not OF.util.asks(OF.arms,"hurt_self")then return false end
if dD then return OF.arms.hurt_self(1000,OF.lang.t("You killed your own charge"))end
return OF.arms.hurt_self(G.GUARD_FAIL,OF.lang.t("Your charge is dead"))
end
function G.guard_frame()
if me.role~="g"then return false end
local now=J()
if me.charge==nil then
if me.guardAsk==nil or now-me.guardAsk>=G.GUARD_RETRY then G.guard_pick()end
return true
end
local gA=OF.util.local_from_global(me.charge)
if gA==nil or not R(OF.gamemodes.role(gA))then
G.guard_failed(false)
return true
end
if me.chargeCode==nil and now-(me.guardAsk or now)>=G.GUARD_RETRY then G.guard_pick()end
return true
end
local function cK(w)
if OF.arms~=nil and w~=nil and w==OF.arms.KNIFE_W then return"a knife"end
local key=OF.arms~=nil and OF.arms.ORDER~=nil and OF.arms.ORDER[w or-1]or nil
local de=key~=nil and OF.arms.WEAPONS[key]or nil
if de~=nil then return string.lower(de.name)end
return"a gun"
end
G.SEES_EVERY=6
local bi={}
function G.sees(x,y,z,key)
local now=J()
local c=key~=nil and bi[key]or nil
if c~=nil and now>=c.at and now-c.at<G.SEES_EVERY then return c.v end
local v=true
if OF.util.asks(OF.util,"view_axis")then
local e6,fQ,fR=OF.util.view_axis()
if e6~=nil then
local dx,dy,dz=x-e6,y-fQ,z-fR
local fl=math.sqrt(dx*dx+dy*dy+dz*dz)
local cP=fl>1 and OF.util.optional("collision_find_surface_on_ray",nil,
e6,fQ,fR,dx,dy,dz)or nil
if cP~=nil and cP.surface~=nil and cP.hitPos~=nil then
local hx,hy,hz=cP.hitPos.x-e6,cP.hitPos.y-fQ,cP.hitPos.z-fR
if math.sqrt(hx*hx+hy*hy+hz*hz)<fl-40 then v=false end
end
end
end
if key~=nil then bi[key]={v=v,at=now}end
return v
end
function G.aim_cos(x,y,z)
if not OF.util.asks(OF.util,"view_axis")then return 0 end
local gB,hb,hc,hd,he,hf=OF.util.view_axis()
if gB==nil then return 0 end
local dx,dy,dz=x-gB,y-hb,z-hc
local fo=math.sqrt(dx*dx+dy*dy+dz*dz)
if fo<1 then return 1 end
return(dx*hd+dy*he+dz*hf)/fo
end
G.SEEN_EVERY=10
G.SEEN_FRESH=5*30
function G.watch_crosshair()
if not OF.util.asks(OF.quickchat,"aimed")then return false end
local kind,e7=OF.quickchat.aimed()
if kind~="player"or e7==nil then return false end
local fS=OF.util.local_from_global(e7)
local o=fS~=nil and gMarioStates[fS]or nil
if o==nil or o.pos==nil or mode.tag_hidden(fS)then return false end
if not G.sees(o.pos.x,o.pos.y+100,o.pos.z,"seen"..tostring(e7))then return false end
me.seen={g=e7,at=J()}
return true
end
function G.last_seen(m)
if m==nil or m.pos==nil then return nil end
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)*math.pi/32768
local hg,hh=math.sin(yaw),math.cos(yaw)
local best,bN=nil,nil
for _,entry in ipairs(aF())do
if entry.localIndex~=0 and entry.np~=nil and not mode.tag_hidden(entry.localIndex)then
local o=gMarioStates[entry.localIndex]
local dU=OF.gamemodes.distance(0,entry.localIndex)
if o~=nil and o.pos~=nil and dU~=nil and dU<=G.LAST_SEEN_RANGE then
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local fp=math.sqrt(dx*dx+dz*dz)
local ei=(fp<1 or(dx*hg+dz*hh)/fp>0.5)
and G.sees(o.pos.x,o.pos.y+100,o.pos.z,nil)
if ei and(bN==nil or dU<bN)then
best,bN=entry.np.globalIndex,dU
end
end
end
end
return best
end
G.DNA_RANGE=1200
function G.dna_life(d)
d=tonumber(d)or math.huge
if d>G.DNA_RANGE then return 0 end
return math.max(0,100-(0.0086*d)^2)
end
local function cq(m)
local now=J()
local r=G.my_code()
local bX,cr,bY,dna=nil,0,nil,nil
local a_=me.lastHit
if a_~=nil and a_.c~=nil and now-(a_.at or-9999)<=G.CAUSE_WINDOW then
bX=a_.c
elseif a_~=nil and now-(a_.at or-9999)<=G.CAUSE_WINDOW then
bX=cK(a_.w)
bY=a_.k
if OF.arms~=nil and a_.z==OF.arms.ZONE.head then cr=1 end
if a_.ex~=nil and m~=nil and m.pos~=nil and bY~=nil then
local dx,dy,dz=a_.ex-m.pos.x,(a_.ey or m.pos.y)-m.pos.y,a_.ez-m.pos.z
local ej=G.dna_life(math.sqrt(dx*dx+dy*dy+dz*dz))
if ej>0 then dna={k=bY,life=ej}end
end
elseif m~=nil and(m.action==ACT_DROWNING or m.action==ACT_WATER_DEATH)then
bX="drowning"
else
bX="a fall, or the level itself"
end
local dV=nil
if me.words~=nil and now-(me.words.at or-9999)<=G.LAST_WORDS_WINDOW then
dV=me.words.text
end
local ek=nil
if m~=nil and m.pos~=nil then ek={x=m.pos.x,y=m.pos.y,z=m.pos.z}end
local kl={}
for _,v in ipairs(me.kills)do kl[#kl+1]=tostring(v)end
local cY=nil
if me.seen~=nil and now-me.seen.at<=G.SEEN_FRESH then cY=me.seen.g end
local credits=0
if cY==nil then cY=G.last_seen(m)end
return{
r=r,w=bX,h=cr,k=bY,
t=math.floor(G.round_t()),
l=dV,s=cY,spot=ek,
kl=#kl>0 and table.concat(kl,",")or nil,dna=dna,cr=credits,
}
end
function G.i_died(m)
if me.dead then return false end
if not aa()then return false end
if G.phase()~="active"then return false end
local credits=OF.util.asks(OF.turncoatgear,"credits")and OF.turncoatgear.credits()or 0
me.dead=true
me.report=cq(m)
me.report.cr=credits
OF.gamemodes.set_role(0,T)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
local dE=G.my_book()
if dE~=nil and me.token~=nil then
if me.role=="j"and G.jester_killed_by_player()then
OF.secret.claim(dE,me.token)
else
OF.secret.retire(dE,me.token)
end
end
if me.role=="y"and me.spyWord~=nil then
OF.groups.send("MODE",OF.packet_stamp({ofp=a2,s=me.spyWord}))
end
if me.role=="g"and me.charge~=nil then
local fT=OF.util.local_from_global(me.charge)
if fT~=nil and fT~=0 then
OF.util.report(OF.util.send_to_player(fT,OF.packet_stamp({ofp=aL,
k=O(),v=me.charge,g=0})))
end
end
if m~=nil and OF.util.asks(OF.corpse,"round_body")then OF.corpse.round_body(m)end
G.seal_the_report()
return true
end
function G.on_death(m)
if m==nil or m.playerIndex~=0 then return nil end
if OF.gamemodes.current()~=mode then return nil end
G.i_died(m)
if me.dead and(G.phase()=="active"or G.phase()=="post")then return false end
return nil
end
OF.gamemodes.hook("turncoat",HOOK_ON_DEATH,function(m)return G.on_death(m)end)
G.DEATH_ACTS={}
for _,fq in ipairs({ACT_STANDING_DEATH,ACT_DEATH_ON_BACK,ACT_DEATH_ON_STOMACH,ACT_QUICKSAND_DEATH,
ACT_ELECTROCUTION,ACT_SUFFOCATION,ACT_DROWNING,ACT_WATER_DEATH,ACT_EATEN_BY_BUBBA})do
if fq~=nil then G.DEATH_ACTS[fq]=true end
end
function G.stand_up(m)
if m==nil or not G.DEATH_ACTS[m.action or 0]then return false end
m.health=0x880
set_mario_action(m,ACT_IDLE,0)
return true
end
local function cL(report)
return string.format("%s|%s|%.0f|%.0f",report.r,report.w,report.h or 0,report.t or 0)
end
local function df(text)
if type(text)~="string"then return nil end
local r,w,h,t=string.match(text,"^("..G.CODES..")|([^|]+)|(%d+)|(%d+)$")
if r==nil then return nil end
return{r=r,w=w,h=tonumber(h),t=tonumber(t)}
end
local bj={}
function G.sealed_of(cM)return bj[cM]end
function G.seal_the_report()
if me.report==nil then return false end
if OF.gamemodes.option_now("gone")=="off"then return false end
local text=cL(me.report)
if OF.util.is_host()then
bj[O()]=df(text)
return true
end
return OF.util.send_to_host(OF.packet_stamp({ofp=bs,v=O(),z=text}))
end
OF.packet_kind(bs,{round=true,fields={v="gi",z="str"}},function(data)
if not OF.util.is_host()then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.option_now("gone")=="off"then return end
local gC=OF.util.local_from_global(data.v)
if gC==nil or OF.gamemodes.role(gC)~=T then return end
local _,el=OF.util.asked_by(data)
if el~=data.v then return end
bj[data.v]=df(data.z)
end)
local aS={said=nil,set={}}
local function cf()
if aS.said~=me.mates then
aS.said,aS.set=me.mates,OF.secret.set_of(me.mates)
end
return aS.set
end
mode.deadWatchAny=true
function mode.dead_sees(eo)
if eo==nil or eo==0 then return true end
local S=OF.spectate
local fs=gNetworkPlayers[eo]
if S~=nil and S.target~=nil and fs~=nil and fs.globalIndex==S.target then return true end
local ep=OF.gamemodes.option_now("dv")
if ep=="all"then return true end
local role=OF.gamemodes.role(eo)
if not R(role)then return true end
if ep=="no"then return false end
local gD=gNetworkPlayers[eo]
if gD~=nil and cf()[gD.globalIndex]then return true end
return role==P and G.my_side()=="i"
end
function G.dead_reads(fU)
if fU==nil or fU==0 then return true end
local eq=OF.gamemodes.option_now("dv")
if eq=="all"then return true end
if eq=="no"then return false end
local fV=gNetworkPlayers[fU]
if fV==nil then return false end
if cf()[fV.globalIndex]then return true end
local code=OF.secret.found_field(G.FOUND_KEY,fV.globalIndex)
return code~=nil and G.team_of(code)==G.my_side()
end
G.DEAD_SAY_GAP=150
local bZ=-10000
function G.tell_dead_speaker()
local now=J()
if now-bZ<G.DEAD_SAY_GAP then return false end
bZ=now
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.t("Only the dead read you until the round ends"),"info",4)
end
return true
end
function G.reads_dead_line(cb)
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if cb==nil or OF.gamemodes.role(cb)~=T then return nil end
if aa()then return false end
if OF.gamemodes.role(0)==T and not G.dead_reads(cb)then return false end
return nil
end
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.turncoat=function(hi)
return G.reads_dead_line(hi)
end
OF.gamemodes.hook("turncoat",HOOK_ON_CHAT_MESSAGE,function(m,cc)
if m==nil then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if m.playerIndex==0 and aa()and type(cc)=="string"then
me.words={text=string.sub(cc,1,120),at=J()}
end
if OF.gamemodes.role(m.playerIndex)~=T then return end
if m.playerIndex==0 then G.tell_dead_speaker()end
if OF.gamemodes.role(0)==T and not G.dead_reads(m.playerIndex)then return false end
return OF.secret.hush(ay,m,cc,
{livingOnly=true,readerDead=not aa()})
end)
function G.body_in_reach(m)
if m==nil or m.pos==nil or not OF.util.asks(OF.corpse,"round_bodies")then return nil end
local best,bO=nil,nil
for _,o in ipairs(OF.corpse.round_bodies())do
local dx,dy,dz=o.oPosX-m.pos.x,o.oPosY-m.pos.y,o.oPosZ-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<=G.SEARCH_REACH and(bO==nil or d<bO)then best,bO=o,d end
end
if best==nil then return nil end
return best,OF.corpse.owner_of(best)
end
function G.search(cs,dg)
if not aa()or G.phase()~="active"then return false,"Not now."end
local v=tonumber(cs)
if v==nil then return false,"There is nobody here."end
local now=J()
if me.asked[v]~=nil and now-me.asked[v]<45 then return false end
me.asked[v]=now
if OF.corpse~=nil and v==OF.corpse.DECOY_SEAT then
local m=gMarioStates[0]
me.card={v=v,decoy=true,cold=OF.gamemodes.role(0)~=P,at=now,
x=m~=nil and m.pos~=nil and m.pos.x or nil,z=m~=nil and m.pos~=nil and m.pos.z or nil}
return true
end
local cg=OF.gamemodes.role(0)==P and 1 or 0
local d6=(cg==1 and OF.util.asks(OF.turncoatgear,"has")and OF.turncoatgear.has("dna"))and 1 or 0
local owner=OF.util.local_from_global(v)
if owner==nil or gNetworkPlayers[owner]==nil or not gNetworkPlayers[owner].connected then
return OF.net.host_does(a9,v,dg and 1 or 0)
end
if owner==0 then return false,"That is you."end
local er=(me.role=="a"and not OF.secret.is_confirmed(G.FOUND_KEY,v))and 1 or nil
me.amneAsk=er~=nil and v or nil
return OF.util.send_to_player(owner,OF.packet_stamp({ofp=bR,v=v,
s=O(),c=dg and 1 or 0,d=cg,n=d6,m=er}))
end
local function a0(t)
return math.max(0,math.floor(G.round_t()-(t or 0)))
end
function G.answer_search(data)
if not me.dead or me.report==nil then return false end
if data.v~=O()then return false end
local al=OF.util.local_from_global(data.s)
if al==nil or al==0 then return false end
if not R(OF.gamemodes.role(al))then return false end
local o=gMarioStates[al]
local cZ=me.report.spot
local es,mine=gNetworkPlayers[al],gNetworkPlayers[0]
if o~=nil and o.pos~=nil and cZ~=nil and es~=nil and mine~=nil
and es.currLevelNum==mine.currLevelNum and es.currAreaIndex==mine.currAreaIndex
and es.currActNum==mine.currActNum and es.currCourseNum==mine.currCourseNum then
local dx,dy,dz=o.pos.x-cZ.x,o.pos.y-cZ.y,o.pos.z-cZ.z
if math.sqrt(dx*dx+dy*dy+dz*dz)>G.SEARCH_SLACK then return false end
end
local ch=OF.gamemodes.role(al)==P
local bo={ofp=aD,v=O(),c=me.report.r,w=me.report.w,
h=me.report.h or 0,a=a0(me.report.t),l=me.report.l}
if ch and me.report.s~=nil then bo.s=me.report.s end
if me.report.kl~=nil then bo.kl=me.report.kl end
local et=G.my_side()
if data.m==1 and(et=="t"or et=="k")then bo.mw=me.mates end
if(me.report.cr or 0)>0 and not me.looted then bo.cr=me.report.cr end
local dna=me.report.dna
if ch and data.n==1 and dna~=nil and dna.life~=nil then
local left=math.floor(dna.life-a0(me.report.t))
if left>0 then bo.dn=left end
end
OF.util.report(OF.util.send_to_player(al,OF.packet_stamp(bo)))
if data.c~=1 then
OF.util.report(OF.net.host_does(bg,O(),data.s,
string.format("%s|%s|%.0f",me.report.r,me.report.w,a0(me.report.t))))
end
return true
end
OF.packet_kind(bR,{round=true,
fields={v="gi",s="gi",c="int?",d="int?",n="int?",m="int?"}},G.answer_search)
function G.hear_report(data)
local v=tonumber(data.v)
if v==nil or me.asked[v]==nil then return false end
if J()-me.asked[v]>10*30 then return false end
local m=gMarioStates[0]
me.card={v=v,r=data.c,w=data.w,h=tonumber(data.h)or 0,
a=tonumber(data.a)or 0,l=data.l,s=tonumber(data.s),at=J(),
kl=type(data.kl)=="string"and data.kl or nil,cr=tonumber(data.cr),
x=m~=nil and m.pos~=nil and m.pos.x or nil,z=m~=nil and m.pos~=nil and m.pos.z or nil}
if(me.card.cr or 0)>0 and OF.util.asks(OF.turncoatgear,"loot_seen")then OF.turncoatgear.loot_seen(v,me.card.cr)end
local e8=tonumber(data.dn)
if e8~=nil and e8>0 and OF.util.asks(OF.turncoatgear,"dna_sample")then
me.card.dna=e8
OF.turncoatgear.dna_sample(v,e8)
end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
if me.role=="a"and me.amneAsk==v then
me.amneAsk=nil
G.remember(data.c,data.mw)
end
return true
end
OF.packet_kind(aD,{round=true,
fields={v="gi",c="str",w="str",h="int",a="int",l="str?",s="int?",
kl="str?",dn="int?",cr="int?",mw="str?"}},
G.hear_report)
local bC="ofTcLoot"
local bb="ofTcLooted"
function G.loot(ct)
if not aa()or G.phase()~="active"then return false,"Not now."end
if not me.traitor and OF.gamemodes.role(0)~=P then return false,"Only a traitor or a detective."end
local v=tonumber(ct)
local owner=v~=nil and OF.util.local_from_global(v)or nil
if owner==nil or owner==0 then return false,"The body's owner has left."end
me.lootAsked={v=v,q=OF.secret.new_token()}
return OF.groups.send("MODE",OF.packet_stamp({ofp=bC,v=v,q=me.lootAsked.q}))>0
end
function G.answer_loot(data)
if not me.dead or me.report==nil or me.looted or data.v~=O()then return false end
local n=me.report.cr or 0
if n<=0 then return false end
me.looted=true
local fW=OF.packet_stamp({ofp=bb,v=O(),q=data.q,n=n})
OF.groups.send("MODE",fW)
return true
end
OF.packet_kind(bC,{round=true,fields={v="gi",q="int"}},G.answer_loot)
function G.hear_looted(data)
local asked=me.lootAsked
if asked==nil or asked.v~=tonumber(data.v)or asked.q~=tonumber(data.q)then return false end
me.lootAsked=nil
local n=math.max(0,math.min(9,math.floor(tonumber(data.n)or 0)))
me.bonus=me.bonus+n
if OF.util.asks(OF.turncoatgear,"looted")then OF.turncoatgear.looted(data.v,n)end
return true
end
OF.packet_kind(bb,{round=true,fields={v="gi",q="int",n="int"}},G.hear_looted)
G.SCAN_GAP=25*30
function G.scan(cu)
if not aa()or G.phase()~="active"then return false,"Not now."end
if OF.gamemodes.role(0)~=P then return false,"Only a detective scans."end
local v=tonumber(cu)
local owner=v~=nil and OF.util.local_from_global(v)or nil
if owner==nil or owner==0 or gNetworkPlayers[owner]==nil or not gNetworkPlayers[owner].connected then
return false,"The sample's owner has left."
end
me.scanAsked={v=v,at=J()}
return OF.util.send_to_player(owner,OF.packet_stamp({ofp=bu,v=v,s=O()}))
end
function G.answer_scan(data)
if not me.dead or me.report==nil or data.v~=O()then return false end
local dna=me.report.dna
if dna==nil or a0(me.report.t)>=dna.life then return false end
local a5=OF.util.local_from_global(data.s)
if a5==nil or a5==0 or OF.gamemodes.role(a5)~=P then return false end
me.scanned=me.scanned or{}
local eu=me.scanned[data.s]
if eu~=nil and J()-eu<G.SCAN_GAP then return false end
me.scanned[data.s]=J()
local b_=OF.util.local_from_global(dna.k)
local o=b_~=nil and gMarioStates[b_]or nil
local b0={ofp=bf,v=O(),f=0}
if o~=nil and o.pos~=nil and R(OF.gamemodes.role(b_))
and G.fx_of(b_)&G.FX_MASK==0 then
b0.f=1
b0.x,b0.y,b0.z=math.floor(o.pos.x+0.5),math.floor(o.pos.y+0.5),math.floor(o.pos.z+0.5)
end
OF.util.report(OF.util.send_to_player(a5,OF.packet_stamp(b0)))
return true
end
OF.packet_kind(bu,{round=true,fields={v="gi",s="gi"}},G.answer_scan)
function G.hear_trail(data)
local asked=me.scanAsked
if asked==nil or asked.v~=tonumber(data.v)or J()-asked.at>10*30 then return false end
me.scanAsked=nil
if data.f~=1 then
if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.t("The scan found no trail"),"warn",3)end
return true
end
return OF.util.asks(OF.turncoatgear,"dna_trail")and OF.turncoatgear.dna_trail(data.x,data.y,data.z)
end
OF.packet_kind(bf,{round=true,
fields={v="gi",f="int",x="int?",y="int?",z="int?"}},G.hear_trail)
function mode.team_line(gE)
if not G.has_side()or me.dead or G.phase()~="active"then return false end
if G.spy_jammed()then return false,"A spy jams the traitors' channel - nothing went out."end
local text=string.gsub(tostring(gE or""),"^%s+","")
text=string.gsub(text,"%s+$","")
if text==""then return false,"Type the words after /t."end
if OF.util.asks(OF.lobbytalk,"may_say")then
local ok,why=OF.lobbytalk.may_say(0,text)
if not ok then return false,why end
end
text=string.sub(text,1,200)
local mine=O()
for gF in pairs(OF.secret.set_of(me.mates))do
local fX=gF~=mine and OF.util.local_from_global(gF)or nil
if fX~=nil and fX~=0 then
OF.util.report(OF.util.send_to_player(fX,
OF.packet_stamp({ofp=br,f=mine,t=text})))
end
end
G.show_mate_line(mine,text)
return true
end
function mode.team_wheel()
return me.traitor and not me.dead and G.phase()=="active"
end
function G.show_mate_line(b1,text)
local gG=OF.util.local_from_global(b1)
local gH=gG~=nil and gNetworkPlayers[gG]or nil
local name=gH~=nil and OF.util.name_safe(gH.name)or"?"
local line=OF.util.chat_line("["..OF.lang.t(G.my_side()=="t"and"Traitors"or"Jackal").."] "..name..": "
..OF.util.plain(text),"warn",{bare=true})
if OF.util.asks(OF.lobbytalk,"show_line")then
return OF.lobbytalk.show_line(line,b1,"t")
end
return false
end
function G.has_side()
local ev=G.my_side()
return me.traitor or ev=="t"or ev=="k"
end
function G.hear_mate(data)
if not G.has_side()or OF.gamemodes.current()~=mode then return false end
if not OF.secret.set_of(me.mates)[data.f]then return false end
local fY=OF.util.local_from_global(data.f)
if fY~=nil and fY~=0 and OF.gamemodes.role(fY)==T and aa()then return false end
return G.show_mate_line(data.f,data.t)
end
OF.packet_kind(br,{round=true,fields={f="gi",t="str"}},G.hear_mate)
local ai={}
local ending=nil
local cv=0
local function bq(cw)
if not OF.util.asks(OF.corpse,"round_bodies")then return nil end
for _,o in ipairs(OF.corpse.round_bodies())do
if OF.corpse.owner_of(o)==cw then return o end
end
return nil
end
local function bk(aO,ak,code,dW,gI)
if OF.secret.is_confirmed(G.FOUND_KEY,aO)then return true end
OF.util.publish(G.FOUND_KEY,OF.secret.found_plus(G.FOUND_KEY,
tostring(aO)..":"..(ax[code]~=nil and code or"u")))
local bD=OF.util.local_from_global(aO)
local cx=bD~=nil and gNetworkPlayers[bD]or nil
local a1=ak~=nil and gNetworkPlayers[ak]or nil
if a1~=nil then
N.found[a1.globalIndex]=(N.found[a1.globalIndex]or 0)+1
if OF.gamemodes.role(ak)==P then N.found[-1-a1.globalIndex]=true end
end
local who=cx~=nil and OF.util.plain(cx.name)or"somebody who left"
local fZ=who.." - "..OF.lang.t(G.role_word(code))
OF.groups.toast("MODE","@ found a body: @","warn",6,
a1~=nil and a1.name or"?",fZ)
if ak~=nil and OF.gamemodes.role(ak)==P and dW~=nil then
OF.groups.toast("MODE","The detective reads it: @, about @ seconds ago","info",6,
dW,tostring(gI or 0))
end
return true
end
local b2=false
local function a6()
if b2 then return end
if not OF.util.asks(OF.net,"register_action")then return end
b2=true
OF.net.register_action(bg,"round_move",
function(ci,cy,cz,f_)
if not OF.util.is_host()then return false,"Only the host."end
if OF.gamemodes.current()~=mode then return false,"No round."end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false,"No round."end
local dX=gNetworkPlayers[ci]
local v=tonumber(cy)
if dX==nil or v==nil or dX.globalIndex~=v then
return false,"Only a body may say it was found."
end
if OF.gamemodes.role(ci)~=T then return false,"Not dead."end
local b3=OF.util.local_from_global(tonumber(cz)or-1)
if b3==nil or not R(OF.gamemodes.role(b3))then
return false,"The dead do not search."
end
local o=bq(v)
local fm=gMarioStates[b3]
if o~=nil and fm~=nil and fm.pos~=nil then
local dx,dy,dz=fm.pos.x-o.oPosX,fm.pos.y-o.oPosY,fm.pos.z-o.oPosZ
if math.sqrt(dx*dx+dy*dy+dz*dz)>G.SEARCH_SLACK then
return false,"Too far away."
end
end
local code,e9,gJ=string.match(tostring(f_ or""),"^("..G.CODES..")|([^|]*)|(%d+)$")
return bk(v,b3,code,e9,tonumber(gJ))
end)
OF.net.register_action(a9,"round_move",
function(aC,cA,ew)
if not OF.util.is_host()then return false,"Only the host."end
if OF.gamemodes.current()~=mode then return false,"No round."end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false,"No round."end
if not R(OF.gamemodes.role(aC))then return false,"The dead do not search."end
local v=tonumber(cA)
if v==nil then return false,"There is nobody here."end
local f0=OF.util.local_from_global(v)
if f0~=nil and gNetworkPlayers[f0]~=nil and gNetworkPlayers[f0].connected then
return false,"Ask the body."
end
local s=bj[v]
if s==nil then return false,"This body says nothing."end
local fa=gNetworkPlayers[aC]
if fa==nil then return false,"Nobody is there."end
local dY=OF.packet_stamp({ofp=aD,v=v,c=s.r,w=s.w,
h=s.h or 0,a=a0(s.t)})
if aC==0 then
G.hear_report(dY)
else
OF.util.report(OF.util.send_to_player(aC,dY))
end
if tonumber(ew)~=1 then bk(v,aC,s.r,s.w,a0(s.t))end
return true
end)
OF.net.register_action(ba,"round_move",
function(dh,code,ex,ey,f1,dF,f2)
if not OF.util.is_host()then return false,"Only the host."end
if OF.gamemodes.current()~=mode then return false,"No round."end
if ending==nil then return false,"Not yet."end
local f3=gNetworkPlayers[dh]
if f3==nil then return false,"Nobody is there."end
local r=tostring(code or"")
if ax[r]==nil then r="i"end
ai[f3.globalIndex]={r=r,k=tonumber(ex),
h=type(ey)=="string"and ey or"",
t=math.floor(tonumber(f1)or-1),hs=tonumber(dF)==1}
local s=tostring(f2 or"")
if r=="g"and(s=="i"or G.GUARD_SIDES[s])then ai[f3.globalIndex].s=s end
return true
end)
end
OF.gamemodes.hook("turncoat",HOOK_UPDATE,function()a6()end)
G.TESTER_ROOM_FROM=6
G.TESTER_POINT_SECONDS=30
function G.settle_tester(count)
return OF.gamemodes.settle_option("tester",(count or 0)>=G.TESTER_ROOM_FROM and"room"or"shop")
end
local bd,ag={},{}
function mode.targets(ez)
local _=ez
for i=#ag,1,-1 do ag[i]=nil end
local phase=G.phase()
if phase~="prep"and phase~="active"then return ag end
if not OF.util.asks(OF.turncoatgear,"testers")then return ag end
local point=phase=="prep"
or G.round_t()<G.prep_seconds()+G.TESTER_POINT_SECONDS
for n,t in ipairs(OF.turncoatgear.testers())do
local mark=bd[n]
if mark==nil then
mark={id="tester"..n,label=OF.lang.t("Traitor tester"),priority=40,
pos={x=0,y=0,z=0},tone={255,190,80}}
bd[n]=mark
end
mark.pos.x,mark.pos.y,mark.pos.z=t.x,t.y,t.z
mark.compass=point and"offscreen"or"never"
ag[#ag+1]=mark
end
return ag
end
function mode.setup(players,cQ)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,X)
end
G.settle_tester(#players)
if cQ==nil or tonumber(cQ.limit)==nil then
local length=ah()and(G.HASTE_START+G.HASTE_ROOM)or G.FIXED_LENGTH
local each=G.prep_seconds()+length+G.POST_SECONDS+4
OF.gamemodes.set_round_clock(G.rounds_wanted()*each)
end
OF.util.publish(G.ROUND_KEY,"1:0:"..(#players<=G.SMALL_AT and"1"or"0"))
OF.util.publish(G.FOUND_KEY,"")
OF.util.publish(G.END_KEY,"")
OF.util.publish(G.ROLES_KEY,"")
OF.util.publish(G.SHEET_KEY,"")
end
local function ad()
me.traitor,me.mates,me.token,me.dead,me.report=false,"",nil,false,nil
me.lastHit,me.words,me.card,me.asked=nil,nil,nil,{}
me.revealSent,me.revealSeen,me.shown,me.activeAt=nil,nil,nil,nil
me.kills,me.hurt,me.bonus,me.innocents={},{},0,0
me.seen,me.scanAsked,me.scanned,me.cardShown=nil,nil,nil,nil
me.looted,me.lootAsked,me.calls,me.lastAct,me.puffAt=nil,nil,{},nil,nil
me.role,me.jesters,me.target,me.contracts,me.recruit=nil,"",nil,0,false
me.spyIn,me.marked,me.holyAt,me.brothers,me.amneAsk=false,{},0,"",nil
me.spyWord,me.spyDown=nil,false
me.charge,me.chargeCode,me.guardSide,me.guardAsk,me.guardWas,me.guard=nil,nil,nil,nil,nil,nil
bi={}
if gPlayerSyncTable[0]~=nil and G.fx_of(0)~=0 then OF.util.publish_row(0,G.FX_ROW,0)end
OF.secret.reset(ay)
OF.secret.reset(az)
OF.secret.reset(aJ)
OF.secret.reset(av)
OF.secret.reset(aA)
OF.secret.reset(aB)
N.xDealt,N.xPeak,N.xQuiet,N.xHold=0,0,0,0
N.traitors,N.kDealt,N.jDealt,N.kPeak,N.kQuiet,N.kHold=0,0,0,0,0,0
N.dealtYet,N.dealtFrame,N.peakHeard,N.winHold=false,0,0,0
N.quiet,N.realEnd,N.preppedYet,N.nextAt=0,nil,false,nil
N.leaveWait=0
N.found={}
ai,ending,bj={},nil,{}
if OF.util.asks(OF.turncoatgear,"forget")then OF.turncoatgear.forget()end
end
G.forget=ad
function mode.on_start()
ad()
G.forget_tally()
if OF.util.asks(OF.shooter,"kit_start")then OF.shooter.kit_start()end
end
function mode.cleanup()
G.stand_up(gMarioStates[0])
ad()
U.said,U.owed=nil,nil
if OF.util.asks(OF.shooter,"kit_stop")then OF.shooter.kit_stop()end
if OF.util.is_host()then
OF.util.publish("ofM_TcFloor",nil)
OF.util.publish("ofM_TcTraps",nil)
OF.util.publish("ofM_TcMines",nil)
OF.util.publish("ofM_TcHeal",nil)
OF.util.publish("ofM_TcTest",nil)
OF.util.publish("ofM_TcJam",nil)
OF.util.publish("ofM_TcAmmo",nil)
end
end
G.STINGS={t="SOUND_OBJ_BOO_LAUGH_LONG",d="SOUND_GENERAL2_RIGHT_ANSWER",i="SOUND_MENU_STAR_SOUND",
h="SOUND_OBJ_BOO_LAUGH_LONG",j="SOUND_GENERAL_BOING1",k="SOUND_OBJ_BOWSER_LAUGH",
s="SOUND_OBJ_BOWSER_LAUGH",v="SOUND_MENU_STAR_SOUND",
y="SOUND_MENU_STAR_SOUND",x="SOUND_OBJ_BOWSER_LAUGH",m="SOUND_GENERAL_BOING1",
p="SOUND_GENERAL2_RIGHT_ANSWER",a="SOUND_MENU_STAR_SOUND",g="SOUND_GENERAL2_RIGHT_ANSWER"}
G.BANNERS={
j={"YOU ARE THE JESTER","Get another player to kill you - your guns do no harm","warn"},
k={"YOU ARE THE JACKAL","Your next hit makes a sidekick - then win alone","warn"},
v={"YOU ARE A SURVIVALIST","An innocent nobody knows about - your shop is D-pad left","good"},
y={"YOU ARE THE SPY","An innocent - the traitors think you are one of them","good"},
x={"YOU ARE THE SERIAL KILLER","Kill everybody - sharp knife, radar, armour, shop on D-pad left","bad"},
m={"YOU ARE THE MARKER","Your shots paint - win once most of the living carry your paint","warn"},
p={"YOU ARE THE PRIEST","Your holy shot gathers innocents - and kills you if it hits evil","good"},
a={"YOU ARE THE AMNESIAC","Search a body nobody has found - you become what it was","warn"},
g={"YOU ARE THE BODYGUARD","Guard your charge - you play for its side","info"},
}
G.ROLE_GUIDE={
{"t","on the traitors' side - kill the innocents without being caught; shop on D-pad left"},
{"d","an innocent everybody can see - search bodies, test players, shop on D-pad left"},
{"i","find the traitors from the bodies and what players do - and survive"},
{"h","a traitor with contracts - kill the names you are given for credits"},
{"s","the jackal's recruit - win with the jackal"},
}
function G.role_rows(panel)
if panel==nil or panel.label_row==nil then return{}end
local rows={}
local first=panel.label_row(OF.lang.t("The roles - rest on one to read what it does"))
first.walk=true
table.insert(rows,panel.with_help(first,
OF.lang.t("every role a round of Turncoat can deal, and what each one is after")))
local function add(code,rule)
local built=panel.label_row("   "..OF.lang.t(G.role_word(code)):gsub("^%l",string.upper))
built.walk=true
table.insert(rows,panel.with_help(built,OF.lang.t(rule)))
end
for _,g in ipairs(G.ROLE_GUIDE)do add(g[1],g[2])end
for _,spec in ipairs(G.EXTRA_ROLES)do
local code=spec.code
local own=G.BANNERS[code]
if own~=nil then add(code,own[2])end
end
return rows
end
mode.build_rows=function(panel)return G.role_rows(panel)end
function G.sting(code)
local bank=_G[G.STINGS[code or"i"]or""]
if bank==nil then return false end
return OF.gamemodes.round_sound(bank)~=nil
end
function mode.reveal_role()
G.sting(G.my_code())
if not OF.util.asks(OF.hud,"banner")then return nil end
local own=G.BANNERS[me.role or""]
if own~=nil then
return OF.hud.banner("role",OF.lang.t(own[1]),OF.lang.t(own[2]),{tone=own[3]})
end
if me.traitor then
local b4={}
local mine=O()
for gK in pairs(OF.secret.set_of(me.mates))do
local gL=OF.util.local_from_global(gK)
local gM=gL~=nil and gNetworkPlayers[gL]or nil
if gM~=nil and gK~=mine then table.insert(b4,OF.util.short_name(gM.name,16))end
end
table.sort(b4)
return OF.hud.banner("role",OF.lang.t(me.role=="h"and"YOU ARE THE HITMAN"or"YOU ARE A TRAITOR"),
#b4>0 and OF.lang.fill(me.role=="h"and"Kill your contracts for credits - with @"or"With @",
table.concat(b4,", "))or(me.role=="h"and OF.lang.t("Kill your contracts for credits")or nil),
{tone="bad"})
end
if OF.gamemodes.role(0)==P then
return OF.hud.banner("role",OF.lang.t("YOU ARE A DETECTIVE"),nil,{tone="info"})
end
return OF.hud.banner("role",OF.lang.t("YOU ARE INNOCENT"),nil,{tone="good"})
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local eA=gGlobalSyncTable[G.ROUND_KEY]
if U.said==nil then
U.said=eA
elseif eA~=U.said then
G.new_round_here()
elseif U.owed~=nil then
G.respawn_owed()
end
local phase=G.phase()
if phase=="active"then
me.activeAt=me.activeAt or J()
if me.shown==nil and(me.traitor or me.role~=nil or J()-me.activeAt>=45)and not me.dead
and aa()then
me.shown=true
mode.reveal_role()
end
local eB=G.my_book()
if eB~=nil and not me.dead and me.token~=nil then
OF.secret.beat(eB,me.token)
end
G.roles_frame()
end
G.reveal_if_asked()
end
function G.reveal_if_asked()
local c_=gGlobalSyncTable[G.END_KEY]
if type(c_)~="string"or c_==""then return false end
local now=J()
if me.revealSeen==c_ and me.revealSent~=nil and now-me.revealSent<G.REVEAL_EVERY then
return false
end
me.revealSeen,me.revealSent=c_,now
local code=G.my_role()or"i"
local eC=me.report~=nil and me.report.k or-1
local c0={}
for k,d in pairs(me.hurt)do c0[#c0+1]=tostring(k)..":"..tostring(d)end
table.sort(c0)
local f4=me.report~=nil and me.report.t or-1
local hj=me.report~=nil and me.report.k~=nil and me.report.h==1 and 1 or 0
OF.util.report(OF.net.host_does(ba,code,eC,table.concat(c0,","),f4,hj,
G.my_side()))
return true
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local m=gMarioStates[0]
if m==nil or not aa()then return end
if OF.util.asks(OF.shooter,"work_the_kit")then OF.shooter.work_the_kit(m)end
local pad=m.controller
local phase=G.phase()
if pad==nil or(phase~="active"and phase~="prep")then return end
if phase=="active"and J()%G.SEEN_EVERY==0 then G.watch_crosshair()end
if phase=="active"and(me.traitor or me.role=="x")and not me.dead then G.camp_frame(m)end
if OF.util.menu_has_screen()or(OF.util.asks(OF.input,"blocked")and OF.input.blocked())then return end
local y=Y_BUTTON or 0x0080
if phase=="active"and OF.util.asks(OF.turncoatgear,"work_defuse")and OF.turncoatgear.work_defuse(m,pad)then return end
local cB=OF.util.has_flag(pad.buttonPressed or 0,y)
if OF.util.asks(OF.arms,"pad_edge")then cB=OF.arms.pad_edge(y)end
if cB then
local o,owner=nil,nil
if phase=="active"then o,owner=G.body_in_reach(m)end
if o~=nil and owner~=nil then
local eD=OF.util.has_flag(pad.buttonDown or 0,Z_TRIG or 0x2000)
OF.util.report(G.search(owner,eD))
if OF.util.asks(OF.input,"take")then OF.input.take(m,y)end
elseif OF.util.asks(OF.turncoatgear,"try_test")and OF.turncoatgear.try_test(m)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,y)end
elseif OF.util.asks(OF.turncoatgear,"try_grab")and OF.turncoatgear.try_grab(m)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,y)end
end
end
end
function mode.host_update()
if N.nextAt~=nil then
if J()>=N.nextAt then G.next_round()end
return
end
if ending~=nil then
G.close_when_revealed()
return
end
local phase=G.phase()
if phase=="prep"and not N.preppedYet then
N.preppedYet=true
if OF.util.asks(OF.turncoatgear,"host_prep")then OF.turncoatgear.host_prep()end
return
end
if phase=="prep"then
if J()%30==0 and OF.util.asks(OF.turncoatgear,"host_top_up")then OF.turncoatgear.host_top_up()end
return
end
if phase~="active"then return end
if not N.dealtYet then
if not N.preppedYet then
N.preppedYet=true
if OF.util.asks(OF.turncoatgear,"host_prep")then OF.turncoatgear.host_prep()end
end
aZ()
if OF.util.asks(OF.turncoatgear,"host_dealt")then OF.turncoatgear.host_dealt()end
return
end
if OF.util.asks(OF.turncoatgear,"host_frame")then OF.turncoatgear.host_frame()end
N.dealtFrame=N.dealtFrame+1
local fc=OF.secret.note_the_dead(ay,T,
{haste=ah(),perDeath=G.HASTE_PER_DEATH,private=true})
local base,gN=G.clock_ends()
if base~=nil then
N.realEnd=math.min(gN,(N.realEnd or base)+(ah()and fc*G.HASTE_PER_DEATH or 0))
if(OF.gamemodes.since_start()or 0)>=N.realEnd then
G.decide("time")
return
end
end
OF.secret.tick(ay)
OF.secret.tick(az)
OF.secret.tick(aJ)
OF.secret.tick(av)
OF.secret.tick(aA)
OF.secret.tick(aB)
if aJ.claimed then
G.decide("j")
return
end
if aA.claimed then
G.decide("m")
return
end
local ao=OF.secret.holders(ay)
if ao>N.peakHeard then N.peakHeard=ao end
local ap=OF.secret.holders(az)
if ap>(N.kPeak or 0)then N.kPeak=ap end
local aq=OF.secret.holders(av)
if aq>(N.xPeak or 0)then N.xPeak=aq end
if(N.leaveWait or 0)>0 then N.leaveWait=N.leaveWait-1 end
local a7=(N.leaveWait or 0)>0
if N.peakHeard==0 then
if N.dealtFrame>OF.secret.SILENCE_LIMIT then
OF.gamemodes.abandon("No traitor ever took up the job.")
end
return
end
local fd=OF.secret.holders(aJ)+OF.secret.holders(aA)+OF.secret.holders(aB)
local aT=math.max(0,#aF()-ao-ap-aq-fd)
if ao==0 then N.quiet=N.quiet+1 else N.quiet=0 end
if ap==0 then N.kQuiet=(N.kQuiet or 0)+1 else N.kQuiet=0 end
if aq==0 then N.xQuiet=(N.xQuiet or 0)+1 else N.xQuiet=0 end
local aP=ao==0 and(ay.emptiedByRetire or N.quiet>=G.BEAT_GRACE)
local bE=ap==0 and((N.kDealt or 0)==0 or(N.kPeak or 0)==0
or az.emptiedByRetire or N.kQuiet>=G.BEAT_GRACE)
local bF=aq==0 and((N.xDealt or 0)==0 or(N.xPeak or 0)==0
or av.emptiedByRetire or N.xQuiet>=G.BEAT_GRACE)
if aP and bE and bF then
G.decide(aT>0 and"i"or"n")
return
end
if ao>0 and ap==0 and aq==0 and aT<=0 then
N.winHold=N.winHold+1
if N.winHold>=G.TRAITOR_WIN_HOLD and not a7 then G.decide("t")end
else
N.winHold=0
end
if ap>0 and ao==0 and aP and aq==0 and bF and aT<=0 then
N.kHold=(N.kHold or 0)+1
if N.kHold>=G.TRAITOR_WIN_HOLD and not a7 then G.decide("k")end
else
N.kHold=0
end
if aq>0 and ao==0 and aP and ap==0 and bE and aT<=0 then
N.xHold=(N.xHold or 0)+1
if N.xHold>=G.TRAITOR_WIN_HOLD and not a7 then G.decide("x")end
else
N.xHold=0
end
end
function G.side_said(one)
if type(one)~="table"then return"i"end
return one.s or G.team_of(one.r)
end
function G.decide(eE)
if not OF.util.is_host()or ending~=nil then return false end
cv=cv+1
ending={side=eE,at=J()}
ai={}
OF.util.publish(G.END_KEY,eE..":"..tostring(cv))
G.reveal_if_asked()
return true
end
function G.close_when_revealed()
if ending==nil then return false end
local missing=0
for _,entry in ipairs(OF.gamemodes.still_here())do
if entry.np~=nil and ai[entry.np.globalIndex]==nil then missing=missing+1 end
end
if missing>0 and J()-ending.at<G.REVEAL_WAIT then return false end
return G.close_the_round(ending.side)
end
G.POINTS={innocentKillsTraitor=5,innocentKillsInnocent=-8,traitorKillsInnocent=1,
traitorKillsTraitor=-16,survive=1,find=1,detectiveFind=3}
function G.points_of(eF,found)
local f5=G.POINTS
local bG,c1,hs={},{},{}
local eG=G.side_said
for eH,one in pairs(eF)do
bG[eH]=bG[eH]or 0
if(one.t or-1)<0 then bG[eH]=bG[eH]+f5.survive end
local k=one.k
local di=k~=nil and k>=0 and k~=eH and eF[k]or nil
if di~=nil then
c1[k]=(c1[k]or 0)+1
if one.hs then hs[k]=(hs[k]or 0)+1 end
local ks,vs=eG(di),eG(one)
local add=0
if vs=="j"or vs=="a"then
add=0
elseif ks==vs then
add=ks=="i"and f5.innocentKillsInnocent or f5.traitorKillsTraitor
elseif ks=="i"then
add=f5.innocentKillsTraitor
else
add=f5.traitorKillsInnocent
end
bG[k]=(bG[k]or 0)+add
end
end
for eI,n in pairs(found or{})do
if eI>=0 and bG[eI]~=nil then
bG[eI]=bG[eI]+n*((found[-1-eI]==true)and f5.detectiveFind or f5.find)
end
end
return bG,c1,hs
end
local cm={}
function G.forget_tally()
cm={}
N.final=false
U.said,U.owed=nil,nil
end
function G.close_the_round(cC)
if OF.util.asks(OF.turncoatgear,"karma_round")then OF.turncoatgear.karma_round(ai)end
local bp,parts={},{}
local cR=(cC=="time")and"i"or cC
local dG={}
for _,entry in ipairs(OF.gamemodes.still_here())do
local eJ=entry.np
if eJ~=nil then
local one=ai[eJ.globalIndex]or{r="i",t=-1}
if(one.t or-1)<0 and OF.gamemodes.role(entry.localIndex)==T then
local row=gPlayerSyncTable[entry.localIndex]
local at=row~=nil and tonumber(row.ofGmTime)or nil
one.t=math.max(0,math.floor((at or 0)-aw().start))
end
dG[eJ.globalIndex]=one
local r=one.r or"i"
if G.side_said(one)==cR then table.insert(bp,eJ.name)end
local k=one.k
local guard=(r=="g"and type(one.s)=="string"and one.s~="i")and(":"..one.s)or""
table.insert(parts,string.format("%.0f:%s:%.0f:%.0f",eJ.globalIndex,r,
(k~=nil and k>=0)and k or-1,math.max(-1,one.t or-1))..guard)
end
end
OF.util.publish(G.ROLES_KEY,table.concat(parts,";"))
local ft,fe,hk=G.points_of(dG,N.found)
local c2={}
for _,entry in ipairs(OF.gamemodes.still_here())do
local f6=entry.np
local one=f6~=nil and dG[f6.globalIndex]or nil
if one~=nil then
local gi=f6.globalIndex
local id=OF.secret.stamp(entry.localIndex)or tostring(gi)
cm[id]=(cm[id]or 0)+(ft[gi]or 0)
c2[#c2+1]=string.format("%x%.0f%.0f%.0f%.0f:%.0f:%.0f",gi,(one.t or-1)<0 and 1 or 0,
math.min(9,fe[gi]or 0),math.min(9,hk[gi]or 0),math.min(9,N.found[gi]or 0),
ft[gi]or 0,cm[id])
end
end
OF.util.publish(G.SHEET_KEY,table.concat(c2,";"))
local dZ,a8={},{}
for _,entry in ipairs(OF.gamemodes.still_here())do
local id=entry.np~=nil and OF.secret.stamp(entry.localIndex)or nil
if id~=nil then
a8[#a8+1]=id
local eK=ai[entry.np.globalIndex]
if eK~=nil and G.side_said(eK)=="t"then dZ[id]=true end
end
end
OF.secret.weigh_round(ay,dZ,a8)
for _,spec in ipairs(G.EXTRA_ROLES)do
local had={}
for _,entry in ipairs(OF.gamemodes.still_here())do
local eM=entry.np~=nil and ai[entry.np.globalIndex]or nil
local id=eM~=nil and OF.secret.stamp(entry.localIndex)or nil
if id~=nil and eM.r==spec.code then had[id]=true end
end
OF.secret.weigh_round(G.fair_book(spec.code),had,a8)
end
local word=G.WIN_WORDS[cC]or G.WIN_WORDS.i
N.lastWord,N.lastWinners,N.lastSide=word,bp,cC
if not N.final and G.round_no()<G.rounds_wanted()
and#OF.gamemodes.still_here()>=(mode.minPlayers or 3)
and G.dealt_next()>=(mode.minPlayers or 3)then
N.nextAt=J()+G.POST_SECONDS*30
OF.groups.toast("MODE","Round @: @",(cR=="i")and"good"or"bad",6,
tostring(G.round_no()).."/"..tostring(G.rounds_wanted()),word)
return true
end
if#bp==0 or cC=="n"then return OF.gamemodes.finish("Nobody won.")end
return OF.gamemodes.finish(word,{names=bp})
end
G.WIN_WORDS={
t="The traitors won.",
i="The innocents won - the traitors are gone.",
time="Time - the innocents won.",
k="The jackal's side won - nobody else is left.",
j="The jester won - somebody killed it.",
x="The serial killer won - nobody else is left.",
m="The marker won - most of you carry its paint.",
n="Nobody is left - nobody won.",
}
local function cj(entry)
local role=OF.gamemodes.role(entry.localIndex)
if role==nil or role==""then return nil end
if OF.util.asks(OF.groups,"of")and OF.groups.of(entry.localIndex)~=OF.gamemodes.group_of(mode)then return nil end
local low=OF.util.asks(OF.turncoatgear,"karma_on")and OF.turncoatgear.karma_on()and entry.np~=nil
and OF.turncoatgear.karma_of(entry.np.globalIndex)<OF.turncoatgear.KARMA.sitOut
if low then return"low"end
if OF.util.asks(OF.idle,"is_idle")and OF.idle.is_idle(entry.localIndex)then return"away"end
return"play"
end
function G.dealt_next()
local n=0
for _,entry in ipairs(OF.util.connected_players())do
if cj(entry)=="play"then n=n+1 end
end
return n
end
function G.next_round()
if not OF.util.is_host()then return false end
N.nextAt=nil
if G.dealt_next()<(mode.minPlayers or 3)then
local cS=N.lastWinners or{}
if#cS==0 or N.lastSide=="n"then return OF.gamemodes.finish("Nobody won.")end
return OF.gamemodes.finish(N.lastWord or G.WIN_WORDS.i,{names=cS})
end
local n=G.round_no()+1
for _,entry in ipairs(OF.util.connected_players())do
local dH=cj(entry)
if dH~=nil then
local low,away=dH=="low",dH=="away"
if low then
OF.gamemodes.set_role(entry.localIndex,OF.gamemodes.WAITING)
OF.notify.send_to(entry.np.globalIndex,"Your karma is under @ - you watch this round","warn",6,
tostring(OF.turncoatgear.KARMA.sitOut))
elseif away then
OF.gamemodes.set_role(entry.localIndex,OF.gamemodes.WAITING)
else
OF.gamemodes.set_role(entry.localIndex,X)
end
end
end
ad()
OF.util.publish(G.FOUND_KEY,"")
OF.util.publish(G.END_KEY,"")
OF.util.publish(G.ROLES_KEY,"")
OF.util.publish(G.SHEET_KEY,"")
OF.util.publish("ofM_TcFloor","")
OF.util.publish("ofM_TcTraps","")
OF.util.publish("ofM_TcMines","")
OF.util.publish("ofM_TcHeal","")
OF.util.publish("ofM_TcTest","")
OF.util.publish("ofM_TcJam","")
OF.util.publish("ofM_TcAmmo","")
local here=0
for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)
if role==X or role==P then here=here+1 end
end
OF.util.publish(G.ROUND_KEY,string.format("%.0f:%.0f:%.0f",n,math.floor(OF.gamemodes.since_start()or 0),
here<=G.SMALL_AT and 1 or 0))
G.new_round_here()
return true
end
G.RESPAWN_OWED=150
function G.new_round_here()
U.said=gGlobalSyncTable[G.ROUND_KEY]
U.owed=nil
ad()
if OF.util.asks(OF.quickchat,"forget")then OF.quickchat.forget()end
if not R(OF.gamemodes.role(0))then
U.owed=J()+G.RESPAWN_OWED
return false
end
return G.respawn_here()
end
function G.respawn_owed()
if U.owed==nil then return false end
if J()>U.owed then
U.owed=nil
return false
end
if not R(OF.gamemodes.role(0))then return false end
U.owed=nil
return G.respawn_here()
end
function G.respawn_here()
local m=gMarioStates[0]
if m==nil or not R(OF.gamemodes.role(0))then return false end
OF.gamemodes.set_ghost(false)
G.stand_up(m)
m.health=0x880
m.hurtCounter=0
if OF.util.asks(OF.arms,"forget")then OF.arms.forget()end
if OF.util.asks(OF.shooter,"kit_start")then OF.shooter.kit_start()end
local place=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
local spots=place~=nil and OF.gamemodes.surveyed_list(place,"points",16)or nil
if(type(spots)~="table"or#spots==0)and place~=nil and OF.util.asks(OF.turncoatgear,"hand_spots")then
local list=OF.turncoatgear.hand_spots(place)or{}
spots={}
for n=1,#list do spots[n]=list[(n+(#list//2)-1)%#list+1]end
end
if type(spots)=="table"and#spots>0 then
local bl=spots[(O()%#spots)+1]
local ff=gNetworkPlayers[0]
if ff~=nil and(ff.currLevelNum~=place.level or ff.currAreaIndex~=(place.area or 1))
and OF.util.asks(OF.net,"teleport_to_position")then
OF.net.teleport_to_position({level=place.level,area=place.area or 1,act=ff.currActNum,
x=bl.x,y=bl.y+60,z=bl.z,angle=bl.yaw or 0})
elseif OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(bl.x,bl.y+60,bl.z,bl.yaw or 0)
if OF.util.asks(OF.util,"camera_behind_soon")then OF.util.camera_behind_soon()end
end
end
return true
end
function mode.body_round()
return G.round_no()
end
function mode.subround()
return G.round_no()
end
function mode.late_join(c3)
if G.phase()=="prep"or OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then
OF.gamemodes.set_role(c3,X)
return X
end
return nil
end
function mode.waiting_for_reveal()
if not OF.util.is_host()or ending==nil then return false end
return J()-ending.at<G.REVEAL_WAIT
end
function mode.on_timeout()
N.final=true
if N.nextAt~=nil then
N.nextAt=nil
return OF.gamemodes.finish("Time - the evening of rounds is over.")
end
if ending==nil then
if not N.dealtYet then return OF.gamemodes.finish("Nobody won.")end
G.decide("time")
return
end
G.close_when_revealed()
end
G.TRAITOR_FLASH={every=6*30,shown=2*30}
function mode.clock_face()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local base=G.clock_ends()
if base==nil then return nil end
local now=OF.gamemodes.since_start()or 0
local dj=OF.hud
local C=dj~=nil and dj.C or{}
local frame=J()
if G.phase()=="post"then
return{text=OF.lang.fill("Round @ of @",tostring(G.round_no()),tostring(G.rounds_wanted()))}
end
if not ah()then return{timer=math.max(0,base-now)}end
if me.traitor and G.phase()=="active"then
local real=G.real_end()
local over=now>=base
if real~=nil and(frame%G.TRAITOR_FLASH.every<G.TRAITOR_FLASH.shown
or(over and frame%30<15))then
local text=dj~=nil and type(dj.clock)=="function"
and dj.clock(math.ceil(math.max(0,real-now)))or tostring(math.ceil(real-now))
return{text=text,tone=C.bad,tint=C.bad}
end
end
if now<base then return{timer=base-now}end
local on=frame%30<18
return{text=OF.lang.t("OVERTIME"),tone=on and C.warn or C.ink2,tint=on and C.warn or nil}
end
function mode.terms_clock()
local each=ah()and G.haste_start()or G.FIXED_LENGTH
local n=G.rounds_wanted()
local d_=OF.gamemodes.clock(each)
if n<=1 then return d_ end
return OF.lang.fill("@ rounds, @ each",tostring(n),d_)
end
function mode.terms()
return OF.lang.t("find the traitors, or be alive at the end")
end
function mode.before_mario_update(m)
local _=m
if OF.gamemodes.role(0)==T then OF.gamemodes.set_ghost(true)end
end
local aQ={you={label="ALIVE",score=0}}
function mode.cluster()
if OF.gamemodes.is_waiting()then return nil end
aQ.you.label=string.upper(OF.lang.t("Alive"))
aQ.you.score=OF.secret.confirmed_alive(G.FOUND_KEY,#aF())
return aQ
end
function mode.tag_hidden(c4)
if OF.gamemodes.current()~=mode then return false end
return OF.util.asks(OF.turncoatgear,"disguised")and OF.turncoatgear.disguised(c4)==true
end
function mode.board_column(entry,d0)
local dI=type(d0)=="function"and d0(entry)or""
if entry==nil or entry.localIndex==nil or not OF.util.asks(OF.turncoatgear,"karma_word")then
return dI
end
local word=OF.turncoatgear.karma_word(entry.localIndex)
if word==nil then return dI end
return dI.."  "..word
end
G.JESTER_TONE={245,120,210}
G.JACKAL_TONE={70,215,200}
function mode.tag_tone(b5)
if OF.gamemodes.role(b5)==P then return"blue","square"end
local np=gNetworkPlayers[b5]
if np==nil then return nil end
if me.traitor then
if OF.secret.set_of(me.mates)[np.globalIndex]then return"red","circle"end
if OF.secret.set_of(me.jesters)[np.globalIndex]then return G.JESTER_TONE,"diamond"end
if me.role=="h"and me.target==np.globalIndex then return{255,170,60},"ring"end
end
if G.my_side()=="k"and OF.secret.set_of(me.mates)[np.globalIndex]then
return G.JACKAL_TONE,"star"
end
local eN=np.globalIndex
if G.my_side()=="t"and OF.secret.set_of(me.mates)[eN]then return"red","circle"end
if me.role=="m"and me.marked[eN]then return G.MARKER_TONE,"ring"end
if me.brothers~=""and OF.secret.set_of(me.brothers)[eN]then return G.BROTHER_TONE,"star"end
if(me.role=="g"and me.charge==eN)or me.guard==eN then return G.GUARD_TONE,"ring"end
return nil
end
G.MARKER_TONE={190,110,255}
G.BROTHER_TONE={255,215,90}
G.GUARD_TONE={120,200,255}
G.AMNESIAC_TONE={150,130,255}
function mode.controls_lines()
if OF.gamemodes.role(0)==T then
return{OF.lang.t("Dead: only the dead read your chat")}
end
local cd,bP=OF.lang.t("Hold L - aim down the sights"),OF.lang.t("R - fire, from the hip too")
if OF.util.asks(OF.arms,"trigger_lines")then cd,bP=OF.arms.trigger_lines(cd,bP)end
local lines={
cd,
bP,
OF.lang.t("Z - crouch, hold: prone"),
OF.lang.t("Y - search the body, take the gun, or start the tester"),
OF.lang.t("Z + Y - search it quietly"),
OF.lang.t("X - quick chat"),
}
if me.traitor then
lines[#lines+1]=OF.lang.t("Z + X - the traitors' quick chat")
lines[#lines+1]=OF.lang.t(G.spy_jammed()and"/t - jammed by a spy"or"/t - only the traitors read it")
elseif G.my_side()=="t"then
lines[#lines+1]=OF.lang.t("/t - only the traitors read it")
elseif G.my_side()=="k"then
lines[#lines+1]=OF.lang.t("/t - only the jackal's side reads it")
end
if me.role=="m"then lines[#lines+1]=OF.lang.t("R - your shots paint, they never hurt")end
if me.role=="p"and J()>=me.holyAt then
lines[#lines+1]=OF.lang.t("R - your next hit is the holy shot")
end
if me.role=="a"then lines[#lines+1]=OF.lang.t("Y - search a body nobody has found")end
if me.role=="k"and me.recruit then
lines[#lines+1]=OF.lang.t("R - your next hit recruits a sidekick")
end
if OF.util.asks(OF.turncoatgear,"controls_line")then
local eO=OF.turncoatgear.controls_line()
if eO~=nil then lines[#lines+1]=eO end
end
return lines
end
local function c5()
if not OF.util.asks(OF.hud,"state_line")then return end
local phase=G.phase()
if phase=="prep"then
local left=math.max(0,math.ceil(G.prep_seconds()-G.round_t()))
OF.hud.state_line("turncoat",OF.lang.t("Get ready"),{prio=60,figure=left})
return
end
local code=G.my_role()
local credits=OF.util.asks(OF.turncoatgear,"credits")and OF.turncoatgear.credits()or 0
local eP=G.fx_of(0)&G.FX_MASK~=0
if code=="t"then
local word=OF.lang.fill("Traitor - @",G.credit_word(credits))
if eP then word=word.." "..OF.lang.t("(masked)")end
OF.hud.state_line("turncoat",word,{prio=60,tone="bad",colour=true})
elseif code=="d"then
OF.hud.state_line("turncoat",OF.lang.fill("Detective - @",G.credit_word(credits)),
{prio=60,tone="info",colour=true})
elseif code=="i"then
OF.hud.state_line("turncoat",OF.lang.t("Innocent"),{prio=60,tone="good",colour=true})
elseif code~=nil then
OF.hud.state_line("turncoat",G.state_word(code,credits),{prio=60,tone=G.role_tone(code),colour=true})
end
end
function G.credit_word(n)
n=math.floor(tonumber(n)or 0)
return n==1 and OF.lang.t("1 credit")or OF.lang.fill("@ credits",tostring(n))
end
function G.state_word(code,credits)
local function ce(gO)
local gP=gO~=nil and OF.util.local_from_global(gO)or nil
local gQ=gP~=nil and gNetworkPlayers[gP]or nil
return gQ~=nil and OF.util.plain(gQ.name)or"?"
end
if code=="h"then
return OF.lang.fill("Hitman - @ - contract: @",G.credit_word(credits),
me.target~=nil and ce(me.target)or OF.lang.t("none"))
end
if code=="j"then return OF.lang.t("Jester - get yourself killed")end
if code=="k"then
return OF.lang.fill(me.recruit and"Jackal - @ - recruit shot loaded"or"Jackal - @",
G.credit_word(credits))
end
if code=="s"then
local mine,cD=O(),nil
for gR in string.gmatch(me.mates,"%d+")do
if tonumber(gR)~=mine and cD==nil then cD=tonumber(gR)end
end
return OF.lang.fill("Sidekick - win with @",ce(cD))
end
if code=="v"then return OF.lang.fill("Survivalist - @",G.credit_word(credits))end
if code=="y"then return OF.lang.t("Spy - the traitors think you are one of them")end
if code=="x"then return OF.lang.fill("Serial killer - @",G.credit_word(credits))end
if code=="m"then
local have,need=G.marker_count()
return OF.lang.fill("Marker - painted @ of @",tostring(have),tostring(need))
end
if code=="p"then
local left=math.ceil((me.holyAt-J())/30)
return left>0 and OF.lang.fill("Priest - holy shot in @ s",tostring(left))
or OF.lang.t("Priest - holy shot loaded")
end
if code=="a"then return OF.lang.t("Amnesiac - search a body nobody has found")end
if code=="g"then
return me.charge~=nil and OF.lang.fill("Bodyguard - guarding @",ce(me.charge))
or OF.lang.t("Bodyguard - looking for a charge")
end
return OF.lang.t(G.role_word(code))
end
G.BODY_LABEL=700
G.BODY_DOT=1200
G.BODY_AIM_COS=0.966
local ab={x=0,y=0,z=0}
local function aW(m,c6)
if m==nil or m.pos==nil or not OF.util.asks(OF.corpse,"round_bodies")then return end
for _,o in ipairs(OF.corpse.round_bodies())do
local dx,dy,dz=o.oPosX-m.pos.x,o.oPosY-m.pos.y,o.oPosZ-m.pos.z
local fg=dx*dx+dy*dy+dz*dz
local full,fu=c6 and fg<1800*1800,false
if not c6 and fg<G.BODY_DOT*G.BODY_DOT then
local key="b"..tostring(OF.corpse.owner_of(o))..":"..tostring(o.oSyncID or 0)
if G.sees(o.oPosX,o.oPosY+60,o.oPosZ,key)then
full=fg<G.BODY_LABEL*G.BODY_LABEL
and G.aim_cos(o.oPosX,o.oPosY+40,o.oPosZ)>=G.BODY_AIM_COS
fu=not full
end
end
if fu and OF.util.world_screen({x=o.oPosX,y=o.oPosY+80,z=o.oPosZ},ab)then
OF.util.world_label(ab.x,ab.y,"o",0.45,170,170,170,170)
end
local owner=OF.corpse.owner_of(o)
if not c6 and not full and me.role=="a"and owner~=nil
and not OF.secret.is_confirmed(G.FOUND_KEY,owner)
and OF.util.world_screen({x=o.oPosX,y=o.oPosY+100,z=o.oPosZ},ab)then
local c=G.AMNESIAC_TONE
OF.util.world_label(ab.x,ab.y,"?",0.6,c[1],c[2],c[3],220)
end
if full then
local owner=OF.corpse.owner_of(o)
local text=OF.lang.t("Unidentified body")
local r,g,b=200,200,200
if owner~=nil and OF.secret.is_confirmed(G.FOUND_KEY,owner)then
local gS=OF.util.local_from_global(owner)
local gT=gS~=nil and gNetworkPlayers[gS]or nil
local code=OF.secret.found_field(G.FOUND_KEY,owner)
text=(gT~=nil and OF.util.name_safe(gT.name)or"?").." - "..OF.lang.t(G.role_word(code))
if code=="t"then r,g,b=255,90,90 elseif code=="d"then r,g,b=110,160,255 end
end
if not c6 and fg<=G.SEARCH_REACH*G.SEARCH_REACH then
text=text.."  -  "..OF.lang.t("Y search, Z+Y quietly")
end
if OF.util.world_screen({x=o.oPosX,y=o.oPosY+120,z=o.oPosZ},ab)then
OF.util.world_label(ab.x,ab.y,text,0.6,r,g,b,220)
end
end
end
end
function G.draw_mates()
local bH=OF.hud
if not G.has_side()or me.dead or bH==nil or type(bH.plate)~="function"then return false end
local mine=O()
local rows={}
for gU in pairs(OF.secret.set_of(me.mates))do
local f7=OF.util.local_from_global(gU)
local gV=f7~=nil and gNetworkPlayers[f7]or nil
if gV~=nil and gU~=mine then
rows[#rows+1]={name=OF.util.short_name(gV.name,14),alive=R(OF.gamemodes.role(f7))}
end
end
table.sort(rows,function(a,b)return a.name<b.name end)
local f8=#OF.gamemodes.with_role(T)
local missing=math.max(0,f8-OF.secret.found_count(G.FOUND_KEY))
local sw,sh=bH.screen()
local width,dJ=230,22
local total=30+math.max(1,#rows)*dJ+24
local x,y=sw-bH.MARGIN-width-10,math.floor(sh*0.2)
local eQ=me.traitor and"bad"or"accent"
bH.plate(x-8,y-8,width+16,total+8,{strip=eQ,alpha=0.85})
bH.text(OF.lang.t(me.traitor and"Traitors"or"The jackal's side"),x,y,"body",eQ,255,"left")
for at,row in ipairs(rows)do
local yy=y+26+(at-1)*dJ
bH.text(row.name,x,yy,"body","ink",240,"left")
bH.text(row.alive and OF.lang.t("alive")or OF.lang.t("dead"),x+width,yy,"body",
row.alive and"good"or"bad",220,"right")
end
if#rows==0 then
bH.text(OF.lang.t("You are the only one"),x,y+26,"body","ink2",220,"left")
rows[1]=false
end
bH.text(OF.lang.fill("Missing: @",tostring(missing)),x,y+26+#rows*dJ,"body","ink2",220,"left")
local _=sw
return true
end
function G.draw_role_panel()
local bI=OF.hud
if me.dead or bI==nil or type(bI.plate)~="function"then return false end
local title,cE,rows,c7=nil,"info",{},nil
local function add(hl,fh,ok)
local f9=OF.util.local_from_global(hl)
local gW=f9~=nil and gNetworkPlayers[f9]or nil
if gW~=nil then
local ck=R(OF.gamemodes.role(f9))
rows[#rows+1]={name=OF.util.short_name(gW.name,14),right=fh or OF.lang.t(ck and"alive"or"dead"),
ok=ok==nil and ck or ok}
end
end
if me.role=="m"then
title,cE=OF.lang.t("Your paint"),"warn"
for hm in pairs(me.marked)do add(hm)end
local have,need=G.marker_count()
c7=OF.lang.fill("Painted @ of @",tostring(have),tostring(need))
elseif me.brothers~=""then
title,cE=OF.lang.t("Brotherhood"),"good"
local mine=O()
for gX in pairs(OF.secret.set_of(me.brothers))do if gX~=mine then add(gX)end end
elseif me.role=="g"and me.charge~=nil then
title,cE=OF.lang.t("Your charge"),"info"
add(me.charge,OF.lang.t(G.role_word(me.chargeCode or"i")),true)
else
return false
end
table.sort(rows,function(a,b)return a.name<b.name end)
local hn,ho=bI.screen()
local width,dK=230,22
local total=30+math.max(1,#rows)*dK+(c7~=nil and 24 or 0)
local x,y=hn-bI.MARGIN-width-10,math.floor(ho*0.2)
bI.plate(x-8,y-8,width+16,total+8,{strip=cE,alpha=0.85})
bI.text(title,x,y,"body",cE,255,"left")
for at,row in ipairs(rows)do
local gY=y+26+(at-1)*dK
bI.text(row.name,x,gY,"body","ink",240,"left")
bI.text(row.right,x+width,gY,"body",row.ok and"good"or"bad",220,"right")
end
if#rows==0 then
bI.text(OF.lang.t("Nobody yet"),x,y+26,"body","ink2",220,"left")
rows[1]=false
end
if c7~=nil then bI.text(c7,x,y+26+#rows*dK,"body","ink2",220,"left")end
return true
end
function G.draw_calls(m)
if me.calls==nil or#me.calls==0 then return end
local now=J()
for at=#me.calls,1,-1 do
local c=me.calls[at]
if now-c.at>G.CALL_FRAMES then
table.remove(me.calls,at)
elseif OF.util.world_screen({x=c.x,y=c.y+160,z=c.z},ab)then
OF.util.world_label(ab.x,ab.y,OF.lang.t("Body called out"),0.55,110,160,255,230)
end
end
local _=m
end
G.draw_bodies=aW
local function cl(m)
G.cardDrawn=me.card
local card=me.card
if card==nil then return end
if J()-card.at>G.CARD_FRAMES then
me.card=nil
return
end
if m~=nil and m.pos~=nil and card.x~=nil then
local dx,dz=m.pos.x-card.x,m.pos.z-card.z
if dx*dx+dz*dz>G.CARD_REACH*G.CARD_REACH then
me.card=nil
return
end
end
local bJ=OF.hud
if bJ==nil or type(bJ.plate)~="function"then return end
local hp,hu=bJ.screen()
local lines=G.card_lines(card)
local gZ=OF.util.local_from_global(card.v)
local g_=gZ~=nil and gNetworkPlayers[gZ]or nil
local name=g_~=nil and OF.util.name_safe(g_.name)or OF.lang.t("somebody who left")
if card.decoy then name=card.cold and OF.lang.t("unidentified")or OF.lang.t("nobody")end
local width=420
local eR=26
local total=56+#lines*eR
local x=math.floor((hp-width)/2)
local y=(OF.gamemodes.stateLineY or bJ.MARGIN)+64
local eS=card.decoy and"warn"or G.role_tone(card.r)
bJ.plate(x-10,y-10,width+20,total+20,{strip=eS})
bJ.text(bJ.fit(OF.lang.fill("Body of @",name),"heading",width-130),x,y,"heading","ink",255,"left")
local word=card.decoy and(card.cold and OF.lang.t("unknown")or OF.lang.t("decoy"))
or OF.lang.t(G.role_word(card.r))
bJ.text(string.upper(word),x+width,y+4,"body",eS,255,"right")
for at,line in ipairs(lines)do
bJ.text(bJ.fit(line,"body",width),x,y+44+(at-1)*eR,"body","ink2",240,"left")
end
local _=m
end
function G.card_lines(card)
if card.decoy and card.cold then
return{OF.lang.t("The body is cold and says nothing")}
end
if card.decoy then
return{OF.lang.t("Nobody died here - a traitor's decoy")}
end
local when=OF.lang.fill("Died about @ seconds ago",tostring(card.a))
if(card.a or 0)>=120 then when=OF.lang.t("Died a while ago")
elseif(card.a or 0)>=60 then when=OF.lang.t("Died about a minute ago")end
local lines={when,OF.lang.fill("Killed by: @",card.w or"?")}
if card.h==1 and(card.a or 0)<120 then lines[#lines+1]=OF.lang.t("A headshot - no time to scream")end
if card.l~=nil and card.l~=""then
lines[#lines+1]=OF.lang.fill("Last words: @",OF.util.plain(card.l))
end
if card.s~=nil and card.s>=0 then
local si=OF.util.local_from_global(card.s)
local fv=si~=nil and gNetworkPlayers[si]or nil
lines[#lines+1]=OF.lang.fill("Last seen: @",fv~=nil and OF.util.plain(fv.name)or"?")
end
if card.kl~=nil then
local names={}
for hq in string.gmatch(card.kl,"%d+")do
local ki=OF.util.local_from_global(tonumber(hq))
local fw=ki~=nil and gNetworkPlayers[ki]or nil
names[#names+1]=fw~=nil and OF.util.plain(fw.name)or"?"
end
if#names>0 then lines[#lines+1]=OF.lang.fill("Killed: @",table.concat(names,", "))end
end
if card.dna then
lines[#lines+1]=OF.lang.fill("DNA sample taken - @ s left to scan it (shop)",tostring(card.dna))
end
if(card.cr or 0)>0 then
lines[#lines+1]=OF.lang.fill("@ credits on the body - take them in your shop",tostring(card.cr))
end
return lines
end
G.draw_card=cl
function mode.hud()
local m=gMarioStates[0]
if G.phase()=="post"then
G.draw_report()
return
end
if OF.gamemodes.role(0)==T then
OF.gamemodes.out_banner("You are dead")
aW(m,true)
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("turncoat",OF.lang.t("Dead - talk only in dead chat, and please don't ghost on voice"),
{prio=40,tone="mute"})
end
return
end
if not aa()then return end
c5()
aW(m,false)
if not G.draw_mates()then G.draw_role_panel()end
G.draw_calls(m)
cl(m)
if OF.util.asks(OF.shooter,"kit_hud")then OF.shooter.kit_hud()end
if OF.util.asks(OF.turncoatgear,"render")then OF.turncoatgear.render()end
OF.util.legend(mode.controls_lines(),{dimLast=false})
end
local function bK()
local dL=gGlobalSyncTable[G.ROLES_KEY]
if type(dL)~="string"or dL==""then return nil end
local rows={}
for piece in string.gmatch(dL,"[^;]+")do
local g0,r,k,t,s=string.match(piece,"^(%d+):("..G.CODES.."):(%-?%d+):?(%-?%d*):?(%a?)$")
if g0~=nil then
rows[#rows+1]={gi=tonumber(g0),r=r,k=tonumber(k),t=tonumber(t)or-1,
s=(r=="g"and s~="")and s or nil}
end
end
return rows
end
G.report_rows=bK
local function aj(hr)
local g1=OF.util.local_from_global(hr or-1)
local g2=g1~=nil and gNetworkPlayers[g1]or nil
return g2~=nil and OF.util.plain(g2.name)or OF.lang.t("somebody who left")
end
G.REPORT_TURN=7*30
G.REPORT_TABS={"Highlights","Timeline","Scores"}
local c8={tab=1,manual=false,turnedAt=nil,seen=nil}
G.report_state=c8
function G.report_sheet()
local eT=gGlobalSyncTable[G.SHEET_KEY]
local out={}
if type(eT)~="string"then return out end
for ht,a,k,h,f,p,sp in string.gmatch(eT,"(%x)(%d)(%d)(%d)(%d):(%-?%d+):(%-?%d+)")do
out[tonumber(ht,16)]={alive=a=="1",kills=tonumber(k),hs=tonumber(h),found=tonumber(f),
pts=tonumber(p),total=tonumber(sp)}
end
return out
end
function G.awards(rows,fi)
local list={}
local function best(field,least)
local who,n=nil,least-1
for g3,one in pairs(fi)do
if(one[field]or 0)>n or((one[field]or 0)==n and who~=nil and g3<who)then who,n=g3,one[field]end
end
if who~=nil and n>=least then return who,n end
return nil
end
local first,cF=nil,nil
for _,row in ipairs(rows)do
if(row.t or-1)>=0 and row.k~=nil and row.k>=0 and row.k~=row.gi
and(cF==nil or row.t<cF)then first,cF=row.k,row.t end
end
if first~=nil then list[#list+1]={title="First Strike",gi=first,why="the round's first kill"}end
local fx,ga=best("kills",2)
if fx~=nil then list[#list+1]={title="Ace",gi=fx,why=tostring(ga).." kills"}end
local sharp,eU=best("hs",1)
if sharp~=nil then list[#list+1]={title="Sharpshooter",gi=sharp,why=tostring(eU).." headshots"}end
local fy,gb=best("found",1)
if fy~=nil then list[#list+1]={title="Coroner",gi=fy,why=tostring(gb).." bodies found"}end
local dM=G.side_said
local eV={}
for _,row in ipairs(rows)do eV[row.gi]=row end
for _,row in ipairs(rows)do
local kr=row.k~=nil and eV[row.k]or nil
if kr~=nil and row.k~=row.gi and dM(kr)==dM(row)then
list[#list+1]={title="Team Killer",gi=row.k,why="shot their own side"}
break
end
end
local bQ,eW=0,nil
for _,row in ipairs(rows)do
if(row.t or-1)<0 and dM(row)=="i"then bQ,eW=bQ+1,row.gi end
end
if bQ==1 then list[#list+1]={title="Last Stand",gi=eW,why="the last innocent standing"}end
return list
end
function G.timeline(rows)
local b6={}
for _,row in ipairs(rows)do
if(row.t or-1)>=0 then b6[#b6+1]=row end
end
table.sort(b6,function(a,b)if a.t~=b.t then return a.t<b.t end return a.gi<b.gi end)
return b6
end
function G.report_turn(step)
c8.tab=(c8.tab-1+step)%#G.REPORT_TABS+1
c8.manual=true
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("wheel_tick")end
return c8.tab
end
local function cG(now)
local step=0
if OF.util.asks(OF.arms,"pad_edge")then
if OF.arms.pad_edge(L_JPAD or 0x0200)then step=-1 elseif OF.arms.pad_edge(R_JPAD or 0x0100)then step=1 end
end
local d1=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if d1>0 then step=-1 elseif d1<0 then step=1 end
if step~=0 then G.report_turn(step)return end
if not c8.manual and(c8.turnedAt==nil or now-c8.turnedAt>=G.REPORT_TURN)then
if c8.turnedAt~=nil then c8.tab=c8.tab%#G.REPORT_TABS+1 end
c8.turnedAt=now
end
end
function G.draw_report(gc,g4)
local d2=OF.hud
if d2==nil or type(d2.card_frame)~="function"or d2.blocked()then return false end
local rows=bK()
if rows==nil or#rows==0 then return false end
local eX=gGlobalSyncTable[G.ROLES_KEY]
if c8.seen~=eX then c8.seen,c8.tab,c8.manual,c8.turnedAt=eX,1,false,nil end
cG(J())
local cn=G.report_sheet()
local aE={}
local tab=c8.tab
if tab==1 then
for _,a in ipairs(G.awards(rows,cn))do
aE[#aE+1]={left=OF.lang.t(a.title),right=aj(a.gi).." - "..OF.lang.t(a.why),
tone="accent",gi=a.gi}
end
if#aE==0 then aE[1]={left=OF.lang.t("A quiet round"),right="",tone="ink2"}end
elseif tab==2 then
for _,row in ipairs(G.timeline(rows))do
local who=aj(row.gi).." ("..OF.lang.t(G.role_word(row.r))..")"
local g5=(row.k~=nil and row.k>=0 and row.k~=row.gi)
and OF.lang.fill("killed by @",aj(row.k))or OF.lang.t("died")
aE[#aE+1]={left=d2.clock(row.t),right=who.." - "..g5,
tone=G.role_tone(row.r),gi=row.gi}
end
if#aE==0 then aE[1]={left="",right=OF.lang.t("Nobody died"),tone="ink2"}end
else
local order={}
for _,row in ipairs(rows)do order[#order+1]=row end
table.sort(order,function(a,b)
local sa,sb=cn[a.gi]or{},cn[b.gi]or{}
if(sa.total or 0)~=(sb.total or 0)then return(sa.total or 0)>(sb.total or 0)end
return a.gi<b.gi
end)
for _,row in ipairs(order)do
local one=cn[row.gi]or{}
aE[#aE+1]={left=aj(row.gi),
right=OF.lang.t(G.role_word(row.r)).."   "..string.format("%+.0f",one.pts or 0)
.."   "..OF.lang.fill("total @",tostring(one.total or 0)),
tone=G.role_tone(row.r),gi=row.gi}
end
end
local count=math.min(#aE,16)
local mine=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or-1
return OF.edgeend.report(OF.lang.t(mode.name),G.REPORT_TABS[tab]or"",tab,#G.REPORT_TABS,aE,
mine,g4 or 30,gc,OF.lang.t("D-pad left/right or the mouse wheel - next page"))
end
G.REPORT_DRAWN="results_card"
function mode.results_card(gd,g6)
local modes=OF.gamemodes
if modes==nil or modes.current()~=mode then return false end
return G.draw_report(gd,g6)
end
mode.presets={
{key="classic",name="Classic",help="Turncoat's own numbers",sets={}},
{key="small",name="Small lobby",help="one in six, twenty seconds to get ready",
sets={traitors="six",prep="twenty"}},
{key="slow",name="Slow burn",help="a fixed eight minutes, pistols only",
sets={clock="fixed",loadout="same"}},
}
mode.roundKeys={G.FOUND_KEY,G.END_KEY,G.ROLES_KEY,G.SHEET_KEY}
function G.seat_left(i,why)
local r=OF.gamemodes.role(i)
if r==nil or R(r)then N.leaveWait=G.LEAVE_WAIT end
return i,why
end
mode.contract={
syncKeys={"ofM_TcAmmo","ofM_TcEnd","ofM_TcFloor","ofM_TcFound","ofM_TcHeal",
"ofM_TcJam","ofM_TcMines","ofM_TcRnd","ofM_TcRoles","ofM_TcSheet","ofM_TcTest",
"ofM_TcTraps"},
death="engine",
late="play",
leaves=G.seat_left,
endStats={},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Search a body"},
{button="X",text="Quick chat"},
},
rules="Traitors hide among the innocents. Innocents find the bodies and the traitors; traitors win when every innocent is dead.",
}
mode.leadPin={
eye=function()
if OF.util.asks(OF.turncoatgear,"eye_pad")then OF.turncoatgear.eye_pad()end
end,
heard=function(tag,f)
if tag=="pad"and OF.util.asks(OF.turncoatgear,"host_move_pad")then
OF.turncoatgear.host_move_pad(f.n,f.x,f.y,f.z)
end
end,
}
OF.gamemodes.register(mode)
