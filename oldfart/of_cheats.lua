OF=OF or{}
OF.cheats=OF.cheats or{}
local G=OF.cheats
G.PACKET="chet"
G.LIST={
{key="moonjump",name="Moon jump",blurb="hold L in the air - tools that use L take it first"},
{key="lowgrav",name="Fall speed",blurb="deep space to a dropped anvil - how hard everybody falls",
order={7,3,2,1,4,5,6},
levels={
{name="light",fall=0.72},
{name="floaty",fall=0.55},
{name="the moon",fall=0.33},
{name="a little heavy",fall=1.30},
{name="like lead",fall=1.80},
{name="a dropped anvil",fall=2.60},
{name="deep space",fall=0.17},
},
drawnOn="gravity"},
{key="nofall",name="No fall damage",blurb="land from anywhere"},
{key="giant",name="Giant",blurb="enormous, and there is more than one enormous",
drawnOn="shapes",
levels={
{name="big",scale=1.8},
{name="huge",scale=2.6},
{name="absurd",scale=3.6},
{name="a kaiju",scale=5.0},
{name="bigger the longer you live",
scale=1.0,per=1.12,every=30,cap=3.6},
}},
{key="tiny",name="Tiny",blurb="small, and there is smaller than small",
drawnOn="shapes",
levels={
{name="small",scale=0.45},
{name="tiny",scale=0.28},
{name="a crumb",scale=0.15},
{name="a grain of sand",scale=0.08},
}},
{key="invisible",name="Invisible",blurb="nobody sees your Mario, its shadow or its name tag",
drawnOn="shapes"},
{key="godmode",name="God mode",blurb="nothing can hurt or kill you"},
{key="noclip",name="Noclip",blurb="fly through it all - stick flies, R lifts, L drops, A sprints"},
{key="infinitelives",name="Infinite lives",blurb="never run out"},
{key="blj",name="BLJ anywhere",blurb="backwards long jumps build speed without stairs; hold Z"},
{key="ceilgrip",name="Ceiling grip",blurb="hold A as you jump into any ceiling - hang there, the stick climbs along"},
{key="capkeep",name="Caps never run out",blurb="a cap you pick up keeps its time topped up"},
{key="drysuit",name="Dry suit",blurb="deep water never runs your breath out"},
{key="surefeet",name="Sure feet",blurb="ice and slopes stop sliding you about"},
{key="slick",name="Skates",blurb="every slope behaves like sheet ice"},
{key="bouncy",name="Bouncy",blurb="every landing throws you back up",
levels={
{name="a proper bounce",keep=1.39,cap=156,floor=12},
{name="a little",keep=0.80,cap=90,floor=12},
{name="you never stop",keep=1.39,cap=156,floor=0},
}},
{key="secondchance",name="Second chance",blurb="one killing blow a level is survived"},
{key="fins",name="Faster swim",blurb="swim faster than the game allows, faster than on land",
levels={
{name="fins",swim=48},
{name="a propeller",swim=60},
{name="a torpedo",swim=72},
}},
{key="frog",name="Frog swim",blurb="a steady glide in water, any way you point - A bursts"},
{key="kicks",name="Wall kicks never close",blurb="the window after a bonk stays open"},
{key="turn",name="Sharp turns",blurb="face where the stick points, with no swing",
levels={
{name="a shade quicker",swing=0x0800},
{name="sharp",swing=0x2000},
{name="instant"},
}},
{key="unseen",name="Enemies ignore you",blurb="nothing that chases picks you to chase"},
{key="sand",name="Light on sand",blurb="quicksand never pulls you under"},
{key="nowarp",name="Warps ignore you",blurb="pipes and paintings let you walk over them"},
{key="nosquish",name="Never flat",blurb="a squash is over the frame it lands"},
{key="hover",name="Hover",blurb="hold R in the air and hang there, still steering",
levels={
{name="a jump's worth",frames=30},
{name="a held breath",frames=60},
{name="a full tank",frames=120},
{name="no limit at all"},
}},
{key="airhold",name="Hold A in the air",
blurb="hold A while falling and you float, flutter, or hang there",
levels={
{name="a slow float",fall=-12.0,frames=60},
{name="a flutter",fall=-12.0,frames=60,rise=30},
{name="the full hover"},
}},
{key="magnet",name="Coin magnet",blurb="coins nearby come to you",
levels={
{name="across the room",reach=700.0,pull=0.22},
{name="the whole hall",reach=1150.0,pull=0.28},
{name="the next room too",reach=1700.0,pull=0.34},
{name="everything loose in the level",reach=2600.0,pull=0.42},
}},
{key="starmagnet",name="Star magnet",blurb="stars come to you - the standing ones and a boss's",
levels={
{name="a good jump away",reach=700.0,pull=0.22},
{name="the whole hall",reach=1150.0,pull=0.28},
{name="the next hall too",reach=1700.0,pull=0.34},
{name="everything the level is holding",reach=2600.0,pull=0.42},
}},
{key="backstop",name="Backstop",blurb="walk off the world and you are put back on solid ground"},
{key="sealegs",name="Sea legs",blurb="deep water never pulls you into a swim"},
{key="windproof",name="Windproof",blurb="no wind moves you - not the cloud, breath or the gusts"},
{key="gasmask",name="Gas mask",blurb="poison gas cannot hurt you",onStop=1,
levels={
{name="the gas"},
{name="the gas and the water",water=true},
{name="everything, including lava",water=true,lava=true},
}},
{key="sniper",name="Weapon",blurb="R fires, L aims - the slider picks the gun",
drawnOn="powerups",
firstStop=3,
levels=(function()
local out={
{name="a bolt to work",wait=90},
{name="a faster hand",wait=45},
{name="Sniper rifle - one shot, one kill",wait=20},
}
local hJ=OF.arms
for _,kC in ipairs(hJ~=nil and hJ.ORDER or{})do
local w=hJ.WEAPONS[kC]
out[#out+1]={name=w.name,wait=20,gun=kC}
end
return out
end)(),
restore=function()return G.forget_the_rifle()end},
{key="warpgun",name="Warp gun",blurb="R shoots two linked warps - walk in one, out the other",
drawnOn="powerups",
restore=function()return G.forget_the_rifle()end},
{key="blast",name="Blast fists",blurb="a punch or a kick sets off a bang where it lands",
drawnOn="powerups",
stopOnWire=true,
levels={
{name="one bang",count=1,spread=0},
{name="a wider swing",count=4,spread=160},
{name="clear the room",count=8,spread=320},
}},
{key="airjump",name="Mid-air jumps",blurb="press A again with nothing under you",
drawnOn="moves",
levels={
{name="one more",jumps=1},
{name="two more",jumps=2},
{name="three more",jumps=3},
{name="five more",jumps=5},
{name="as many as you like",jumps=99,endless=true},
}},
{key="stroke",name="Strong stroke",blurb="underwater you face where you point, at once",
drawnOn="moves"},
{key="coinsize",name="Coin growth",blurb="every coin changes how big you are",
levels={
{name="grow",per=1.06,low=1.0,high=2.6},
{name="grow fast",per=1.15,low=1.0,high=3.4},
{name="shrink",per=0.95,low=0.30,high=1.0},
{name="shrink fast",per=0.88,low=0.12,high=1.0},
{name="grow on coins, shrink on hits",
per=1.06,hit=0.90,low=0.30,high=2.6},
}},
{key="regen",name="Auto heal",blurb="your health comes back on its own",
levels={
{name="a wedge a minute",every=1796},
{name="a wedge every ten seconds",every=296},
{name="quickly",every=6},
{name="quickly, and a wedge per enemy beaten",
every=6,beat=4},
{name="and a wedge for anyone you touch",
every=6,beat=4,touch=4},
}},
{key="coininvinc",name="A coin buys a moment",blurb="picking one up leaves you briefly untouchable",
levels={
{name="half a second",frames=15},
{name="a second",frames=30},
{name="two seconds",frames=60},
{name="four seconds",frames=120},
{name="eight seconds for a blue coin",per=48},
}},
{key="nolava",name="Lava never burns",blurb="the fire floor and the fire walls take nothing off you"},
{key="noflame",name="Fireproof",blurb="nothing sets you alight"},
{key="noshock",name="Shockproof",blurb="nothing electric makes you drop what you are doing"},
{key="notwister",name="Twister-proof",blurb="the tornado and the whirlpool cannot take you"},
{key="nokb",name="Nothing knocks you back",blurb="a hit hurts and it leaves you the stick"},
{key="nobite",name="Nothing swallows you",blurb="the clam and the big fish let you past"},
{key="still",name="Never dozes off",blurb="standing about never puts you to sleep"},
{key="capstay",name="Your cap stays on",blurb="nothing takes it off your head and keeps it"},
{key="poundcut",name="Pound cancel",blurb="press A during a ground pound and you jump out of it",
drawnOn="moves"},
{key="twirl",name="Twirl down",blurb="press A while falling and you spin down - hold for slower",
drawnOn="moves"},
{key="triples",name="Every jump is the third one",blurb="the triple jump's height and its somersault, from standing",
drawnOn="moves"},
{key="ledgeup",name="Quick ledge climbs",blurb="you never do the slow haul over an edge",
drawnOn="moves"},
{key="nodialog",name="Skip the talking",blurb="signs and speeches never open a box in front of you"},
{key="nofade",name="No fades",blurb="warps and level changes land without the wipe"},
{key="keepcam",name="Keep your camera",blurb="going under water never takes the camera off you"},
{key="airsteer",name="Air steering",blurb="turn to face the stick while your feet are off the ground",
levels={
{name="a shade",turn=0x0400},
{name="quickly",turn=0x1000},
{name="at once"},
}},
{key="revup",name="Off the mark",blurb="your top speed on foot arrives on the first frame you ask"},
{key="wallbounce",name="Walls give it back",blurb="a bonk stops costing you everything you were carrying",
levels={
{name="you keep your speed",keep=1.0,lift=0},
{name="it throws you off",keep=1.0,lift=30},
{name="it throws you right off",keep=1.6,lift=55},
{name="and you keep going up",keep=1.6,climb=14},
}},
{key="heavy",name="Heavy",blurb="you fall like you weigh something, and jump shorter for it",
levels={
{name="half again",pull=2.0},
{name="twice as heavy",pull=4.0},
{name="like a stone",pull=8.0},
}},
{key="coinheal",name="A coin patches you up",blurb="picking one up mends more of you than it does",
levels={
{name="twice over",per=4},
{name="four times over",per=12},
{name="the whole meter",full=true},
}},
{key="nodance",name="Stars never stop you",hidden=true,
blurb="no dance, no fanfare, and the course keeps you in"},
{key="enemycoins",name="What you beat leaves a coin",blurb="coins only you can see, and only you can take",
levels={
{name="one",coins=1},
{name="three",coins=3},
{name="a handful",coins=5},
}},
{key="reach",name="Longer reach",blurb="you touch the world further off, and it reaches you as far",
levels={
{name="as wide as everything else",wide=1.35},
{name="twice as far",wide=2.0},
{name="three times as far",wide=3.0},
}},
{key="stompchain",name="Stomps chain",blurb="land on enemy after enemy and each throws you higher",
levels={
{name="a little more each time",add=12},
{name="a jump more each time",add=22},
{name="higher every time",add=34},
{name="higher, and each one heals you",add=34,heal=1},
}},
{key="cough",name="Catching cough",blurb="caught off anybody near; a full meter shakes it off",
levels={
{name="a tickle",every=150,catch=1,clear=600},
{name="a bad chest",every=90,catch=2,clear=450},
{name="the full thing",every=45,catch=3,clear=300},
}},
{key="speedo",name="Speedometer",blurb="how fast you are going, and your best this run",
shows=true},
{key="timer",name="Stopwatch",blurb="how long you have been in this level",
shows=true},
{key="facing",name="Facing",blurb="which way you point, and the slope under you",
shows=true},
{key="coords",name="Coords",blurb="where you are standing, in the corner",
shows=true},
{key="height",name="Altimeter",blurb="how far above the floor, and how far you have fallen",
shows=true},
{key="inputs",name="Inputs",blurb="the buttons and sticks you are pressing",
shows=true,deep=true},
{key="hitbox",name="Show player hitboxes",
blurb="both cylinders the game tests, red while a swing lands",
shows=true,deep=true,advantage=true},
{key="hitboxobj",name="Show object hitboxes",
blurb="the same cylinder round everything that reacts to touch",
shows=true,deep=true,advantage=true},
{key="cost",name="Frame cost",blurb="which of this mod's hooks spent longest on one frame",
shows=true,deep=true},
{key="act",name="Action",blurb="which action you are in, how long, and the one before it",
shows=true},
{key="meter",name="Health wheel",blurb="the game's own dial, always on and as big as you like",
shows=true,
levels={
{name="small",size=44},
{name="the size the game draws it",size=64},
{name="big",size=96},
{name="across the corner",size=144},
}},
{key="vitals",name="Vitals",blurb="your health to the wedge, and what it is about to do",
shows=true,deep=true},
{key="clocks",name="Timers",blurb="every counter the engine is running down on you",
shows=true,deep=true},
{key="surface",name="The floor under you",blurb="what you stand on, how steep it is, whether it grips",
shows=true,deep=true},
{key="load",name="Object count",blurb="how many objects this level runs, and how many near",
shows=true,deep=true},
}
G.HOVER_BUTTON=R_TRIG
G.MOONJUMP_BUTTON=L_TRIG
function G.hover_takes(button)
if button==nil then return false end
return button==G.HOVER_BUTTON and G.is_on("hover")
end
G.MOON_BONKS={"ACT_SOFT_BONK","ACT_BACKWARD_AIR_KB","ACT_FORWARD_AIR_KB",
"ACT_HARD_BACKWARD_AIR_KB","ACT_HARD_FORWARD_AIR_KB"}
function G.moon_out_of_bonk(m)
if m==nil then return false end
for _,name in ipairs(G.MOON_BONKS)do
local kD=_G[name]
if type(kD)=="number"and m.action==kD then
if(m.forwardVel or 0)<0 then m.forwardVel=0 end
set_mario_action(m,ACT_FREEFALL,0)
return true
end
end
return false
end
function G.moonjump_stands_down()
local _,name=OF.util.hands_on()
return name
end
local bb=30
local cf=1
local cg=10
local es=0.25
local a5=20
G.hoverTank=G.hoverTank or 1
G.hoverLatched=false
G.hoverPeak=nil
function G.hover_wet(m)
if m==nil or m.waterLevel==nil then return false end
return m.pos.y<m.waterLevel
end
function G.hover_footed(m)
if m==nil then return true end
return m.pos.y<=m.floorHeight+a5
end
function G.hover_size()
if G.is_on("hover")then
return G.setting("hover","frames",nil)
end
local entry=G.find("hover")
local first=entry~=nil and(entry.levels or{})[1]or nil
return first~=nil and first.frames or nil
end
function G.slide_arg()
local M,A=OF.moves,OF.anim
if M==nil or M.ARG==nil or A==nil or A.CLIPS==nil
or A.CLIPS["of_mv_wall_slide"]==nil
or type(A.available)~="function"or not A.available()then
return 0
end
return M.ARG.slide
end
function G.hover_tick(m,holding)
if m==nil then return false end
local size=G.hover_size()
local kE=G.hover_wet(m)
local g2=G.hover_footed(m)
local a6=G.hoverTank or 1
local full=bb*cf
if kE then
a6=math.min(1,a6+1/full)
elseif g2 then
a6=math.min(1,a6+1/(full*cg))
end
if not holding and a6>=es then
G.hoverLatched=false
end
local hK=holding and not kE and not g2 and m.vel.y<0
if size==nil then
G.hoverTank=1
G.hoverLatched=false
if not hK then G.hoverPeak=nil end
return hK
end
if not hK or G.hoverLatched then
G.hoverTank=a6
G.hoverPeak=nil
return false
end
a6=a6-1/size
if a6*size<1 then
a6=0
G.hoverLatched=true
end
G.hoverTank=a6
return true
end
function G.hover_on_a()
if not G.is_on("airhold")then return false end
return G.setting("airhold","fall",nil)==nil
end
G.airHeld=0
function G.air_hold_floor(m,holding)
if m==nil or m.vel==nil then return nil end
if not G.is_on("airhold")then
G.airHeld=0
return nil
end
local hL=G.setting("airhold","fall",nil)
if hL==nil then
G.airHeld=0
return nil
end
if not holding or G.hover_wet(m)or G.hover_footed(m)
or m.vel.y>=0 then
G.airHeld=0
return nil
end
local g3=G.setting("airhold","frames",0)
if G.airHeld>=g3 then return nil end
G.airHeld=G.airHeld+1
local hM=G.setting("airhold","rise",nil)
if hM==nil or hM<=0 then return hL end
local i2=G.airHeld/hM
if i2>=1 then return 0.0 end
return hL*(1-i2)
end
G.GRANTED={
grip={
levels={
{name="a slow slide",rise=-12.0},
},
},
springs={
levels={
{name="spring heels",lift=1.4,cap=100},
{name="a pogo stick",lift=1.8,cap=130},
{name="a launchpad",lift=2.4,cap=175},
{name="the moon and back",lift=3.2,cap=240},
},
},
float={
levels={
{name="a little slower",fall=-30.0},
{name="like a leaf",fall=-16.0},
{name="like a feather",fall=-8.0},
{name="barely at all",fall=-3.0},
},
},
}
function G.is_instrument(key)
local entry=G.find(key)
return entry~=nil and entry.shows==true and entry.advantage~=true
end
G.GROUPS={
{name="How you move",help="how fast you go, and what is no longer in the way",
keys={"blj","noclip",
"frog",
"ceilgrip"}},
{name="Once your feet leave the ground",help="how you get up there, how long you stay, and where you can steer",
keys={"moonjump","hover","airhold",
"airsteer"}},
{name="What the ground does",help="what happens to you when you touch a floor, a wall or something you land on",
keys={"bouncy","kicks","turn","slick","surefeet","revup",
"wallbounce","stompchain"}},
{name="Nothing can kill you",help="everything that would end your run, and no longer does",
keys={"godmode","nofall","infinitelives","secondchance",
"nosquish","backstop","regen"}},
{name="The level can't touch you",help="the course itself - its water, its wind, its sand and its fire",
keys={"drysuit","sand","nowarp","sealegs","windproof",
"gasmask","nolava"}},
{name="The creatures can't get to you",help="what lives in the level and has its own idea about you",
keys={"unseen","noflame","noshock","notwister","nokb",
"nobite"}},
{name="Your body",help="what you are: how big, how heavy, how far you reach - and what you have caught",
keys={"giant","tiny","fins","heavy",
"reach","cough"}},
{name="Your cap",help="the cap you are wearing: its clock, and keeping it on your head",
keys={"capkeep","capstay"}},
{name="What a coin is worth",help="what picking a coin up does to you, and where the coins come from",
keys={"magnet","starmagnet","coinsize","coininvinc",
"coinheal","enemycoins"}},
{name="Nothing interrupts you",help="text boxes, screen wipes, naps and dances that cost you seconds",
keys={"nodialog","nofade","keepcam","still"}},
{name="On the dashboard",instruments=true,
help="read-outs about your own run - a round puts these away until it ends"},
{name="Under the bonnet",instruments="deep",
help="read-outs about the machine underneath your run"},
}
G.UNGROUPED="Everything else"
G.HOMES={
moves={
{name="Move cheats",help="your own moves bent past what the game allows",
keys={"blj","frog","ceilgrip","kicks","turn","revup","stompchain","fins","reach"}},
{name="Air cheats",help="how you get up there, how long you stay, and where you can steer",
keys={"moonjump","hover","airhold","airsteer"}},
},
body={
{name="Through walls",help="fly through the level, walls and floors included",
keys={"noclip"}},
},
ground={
{name="Your own footing",help="what a floor or a wall does to you alone",
keys={"surefeet","wallbounce"}},
},
harsh={
{name="Nothing can kill you",help="everything that would end your run, and no longer does",
keys={"godmode","nofall","infinitelives","secondchance","nosquish","backstop","regen"}},
{name="The level can't touch you",help="the course itself - its water, its wind, its sand and its fire",
keys={"drysuit","sand","nolava","nowarp","windproof","gasmask"}},
{name="Creatures can't get to you",help="what lives in the level and has its own idea about you",
keys={"unseen","noflame","noshock","notwister","nokb","nobite"}},
{name="Coins on your side",help="what picking a coin up or beating something does for you",
keys={"coininvinc","coinheal","enemycoins"}},
{name="Your own camera",help="what the level's own cameras may do to yours",
keys={"keepcam"}},
},
rules={
{name="Nothing interrupts you",help="text boxes, screen wipes and naps that cost you seconds",
keys={"nodialog","nofade","still"}},
{name="Catching",help="what one player can pass on to the others",
keys={"cough"}},
},
powerups={
{shelf="Caps",keys={"capkeep","capstay"}},
{shelf="Lives and coins",keys={"magnet","starmagnet"}},
},
}
G.DRAWN_ON={heavy="gravity",coinsize="shapes"}
G.MENU_GONE={bouncy=true,slick=true,sealegs=true}
for page,groups in pairs(G.HOMES)do
for _,group in ipairs(groups)do
for _,key in ipairs(group.keys)do
for _,entry in ipairs(G.LIST)do
if entry.key==key then
entry.drawnOn,entry.homeGroup=page,group
end
end
end
end
end
for _,entry in ipairs(G.LIST)do
if G.DRAWN_ON[entry.key]~=nil then entry.drawnOn=G.DRAWN_ON[entry.key]end
if G.MENU_GONE[entry.key]then entry.hidden=true end
end
function G.grouped(part)
local where={}
for index,group in ipairs(G.GROUPS)do
for _,key in ipairs(group.keys or{})do where[key]=index end
end
local aT,g4=nil,nil
for index,group in ipairs(G.GROUPS)do
if group.instruments=="deep"then g4=index
elseif group.instruments then aT=index end
end
local cL={}
for index=1,#G.GROUPS do cL[index]={}end
local rest={}
for _,entry in ipairs(G.LIST)do
local index=where[entry.key]
if entry.drawnOn~=nil or entry.hidden==true then
index=false
elseif index==nil and entry.shows==true then
index=entry.deep==true and(g4 or aT)
or aT
end
if index==nil then
table.insert(rest,entry)
elseif index~=false then
table.insert(cL[index],entry)
end
end
local out={}
for index,group in ipairs(G.GROUPS)do
local wanted=part==nil
or(part=="readouts")==(group.instruments~=nil
and group.instruments~=false)
if#cL[index]>0 and wanted then
table.insert(out,{name=group.name,help=group.help,
entries=cL[index]})
end
end
if#rest>0 and part~="readouts"then
table.insert(out,{name=G.UNGROUPED,
help=OF.lang.t("cheats no heading has claimed yet"),
entries=rest})
end
return out
end
G.active=G.active or{}
local kZ=1.5
local i1=48.0
local eb=-30000
local hN=-30
local et=-15
local g5=72
local aB=32
local dW=160
local aN=OF.bind("get_global_timer")
local function f9(value,bit)
if bit==nil or bit==0 then return value end
if OF.util.has_flag(value,bit)then return value end
return value+bit
end
local function ch(value,bit)
if bit==nil or bit==0 then return value end
if not OF.util.has_flag(value,bit)then return value end
return value-bit
end
local fG=1200
local fH=1.39
local gp=156
local eH=12
local ci=0x100
local aK=0x880
local dj=28
local hO=48
local aY=4
local b2=8*aY
local fI=1.4
local gq=100
local function ec(to,from)
local ij=(to-from)%0x10000
if ij>=0x8000 then ij=ij-0x10000 end
return ij
end
local cj={}
local bB={ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,
ACT_BACKFLIP,ACT_SIDE_FLIP,ACT_WALL_KICK_AIR}
for i=1,6 do
if bB[i]~=nil then cj[bB[i]]=true end
end
local al={}
do
local list={
ACT_SOFT_FORWARD_GROUND_KB,ACT_FORWARD_GROUND_KB,
ACT_HARD_FORWARD_GROUND_KB,ACT_SOFT_BACKWARD_GROUND_KB,
ACT_BACKWARD_GROUND_KB,ACT_HARD_BACKWARD_GROUND_KB,
ACT_FORWARD_AIR_KB,ACT_HARD_FORWARD_AIR_KB,
ACT_BACKWARD_AIR_KB,ACT_HARD_BACKWARD_AIR_KB,
ACT_FORWARD_WATER_KB,ACT_BACKWARD_WATER_KB,
}
for i=1,12 do
if list[i]~=nil then al[list[i]]=true end
end
end
function G.is_knockback(g6)
if g6==nil then return false end
return al[g6]==true
end
local ah={}
local eI={ACT_AIR_HIT_WALL,ACT_SOFT_BONK,ACT_BACKWARD_AIR_KB}
for i=1,3 do
if eI[i]~=nil then ah[eI[i]]=true end
end
G.WALL_KICK_HOLDS={}
for i3 in pairs(ah)do G.WALL_KICK_HOLDS[i3]=true end
if ACT_WALL_KICK_AIR~=nil then
G.WALL_KICK_HOLDS[ACT_WALL_KICK_AIR]=true
end
function G.wall_kick_holds(g7)
if g7==nil then return false end
return G.WALL_KICK_HOLDS[g7]==true
end
local cU={}
local ed={INTERACT_BOUNCE_TOP,INTERACT_BOUNCE_TOP2,INTERACT_KOOPA}
for i=1,3 do
if ed[i]~=nil then cU[ed[i]]=true end
end
local eJ=ATTACK_FROM_ABOVE or 3
local fJ=256
local cO=30
local dX=240
local function fK(o,eK)
if not cU[eK]then return false end
local status=tonumber(o~=nil and o.oInteractStatus or nil)or 0
return math.floor(status)%fJ==eJ
end
local cV={}
local bC={ACT_STAR_DANCE_EXIT,ACT_STAR_DANCE_NO_EXIT,
ACT_STAR_DANCE_WATER,ACT_FALL_AFTER_STAR_GRAB}
for i=1,4 do
if bC[i]~=nil then cV[bC[i]]=true end
end
local b3={}
local ee={ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,
ACT_DIVE,ACT_SLIDE_KICK}
for i=1,5 do
if ee[i]~=nil then b3[ee[i]]=true end
end
local bD=2
local N={
gripSlide=12.0,
gripHold=5,
magnetReach=700.0,
magnetPull=0.22,
magnetClose=60.0,
starReach=700.0,
starPull=0.22,
starWireMatch=500.0,
starClose=90.0,
}
local ez,ga=nil,-1
function G.find(key)
if ez==nil or ga~=#G.LIST then
ez,ga={},#G.LIST
for _,entry in ipairs(G.LIST)do ez[entry.key]=entry end
end
return ez[key]
end
function G.stops_of(key)
local entry=G.find(key)
if entry~=nil then return entry end
return G.GRANTED[key]
end
function G.god_on()
if G.is_on("godmode")then return true end
return OF.forge~=nil and OF.forge.open==true
end
function G.is_on(key)
return(G.in_force(key))>0
end
G.ALL_ROUNDS={still=1}
function G.round_grants(key,i4)
if not OF.util.asks(OF.gamemodes,"current")then return nil end
local mode=OF.gamemodes.current()
if mode==nil then return nil end
local ik=type(mode.cheatsGiven)=="table"and mode.cheatsGiven or nil
local aU=ik~=nil and ik[key]or nil
if aU~=nil and i4~=nil and i4~=0 and type(mode.cheatsOwn)=="table"and mode.cheatsOwn[key]then
return nil
end
if aU==nil then aU=G.ALL_ROUNDS[key]end
if aU==nil and key=="fins"and OF.util.asks(OF.gamemodes,"fast_swim_for")
and OF.gamemodes.fast_swim_for(mode)then
aU=1
end
if aU==nil then return nil end
if not OF.util.asks(OF.gamemodes,"is_running")then return nil end
if not(OF.gamemodes.is_running()
or(OF.util.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()))then
return nil
end
if not OF.groups.in_mode()then
return nil
end
if type(aU)=="function"then aU=aU()end
if type(aU)~="number"or aU<1 then return nil end
return math.floor(aU)
end
function G.granted(key)
local bd=nil
if OF.util.asks(OF.powerups,"granting")then
bd=OF.powerups.granting(key)
end
local round=G.round_grants(key)
if round~=nil and(bd==nil or round>bd)then bd=round end
if OF.util.asks(OF.speedrun,"grants")then
local run=OF.speedrun.grants(key)
if run~=nil and(bd==nil or run>bd)then bd=run end
end
return bd
end
function G.page_count(part)
local n=0
for _,group in ipairs(G.grouped(part or"cheats"))do
for _,entry in ipairs(group.entries)do
if G.is_on(entry.key)then n=n+1 end
end
end
return n
end
function G.any_on()
for _,entry in ipairs(G.LIST)do
if G.is_on(entry.key)then return true end
end
return false
end
G.dialled=G.dialled or{}
local dl=190
local bf={"ofRoomCheats","ofRoomCheats2","ofRoomCheats3",
"ofRoomCheats4","ofRoomCheats5"}
G.WIRE_CHUNK=dl
G.WIRE_KEYS=bf
local dm=190
local aO={"ofCheats","ofCheats2","ofCheats3",
"ofCheats4","ofCheats5"}
G.MINE_CHUNK=dm
G.MINE_KEYS=aO
local g8,dY=nil,nil
function G.room_text()
return OF.util.joined(bf)
end
local function gr(piece)
local key,level=string.match(piece,"^([^=]+)=(%d+)$")
if key==nil then key,level=piece,1 end
local entry=G.find(key)
if entry==nil then return nil end
return key,OF.util.clamp(math.floor(tonumber(level)or 1),1,
G.step_count(entry))
end
function G.room_parse(eM)
local i5={}
if eM==nil or eM==""then return i5 end
for piece in string.gmatch(eM,"[^,]+")do
local key,level=gr(piece)
if key~=nil and not G.MENU_GONE[key]then i5[key]=level end
end
return i5
end
function G.room()
local text=G.room_text()
if dY==nil or g8~=text then
g8=text
dY=G.room_parse(text)
end
return dY
end
function G.room_level(key)
return G.room()[key]
end
function G.room_on(key)
return G.room()[key]~=nil
end
function G.room_any()
return next(G.room())~=nil
end
local function bL(lC)
local parts={}
for _,entry in ipairs(G.LIST)do
local level=lC[entry.key]
if level~=nil then
local piece=entry.key
if level>1 then piece=piece.."="..tostring(level)end
table.insert(parts,piece..",")
end
end
return parts
end
G.room_parts=bL
local function eN(lD)
local eO=OF.util.chunk_parts(bL(lD),dl)
if eO==nil or#eO>#bf then
return false
end
local ok=true
for index,iO in ipairs(bf)do
if not OF.util.publish(iO,eO[index]or"")then ok=false end
end
if G.publish_mine~=nil then G.publish_mine()end
return ok
end
local dn=false
local function am()
if dn and OF.net~=nil and OF.net.ACTIONS~=nil and OF.net.ACTIONS["roomcheat"]~=nil then return end
if not OF.util.asks(OF.net,"register_action")then return end
dn=true
OF.net.register_action("roomcheat","cheats_lobby",
function(_,key,level)
if not OF.util.is_host()then return false,"Only the host."end
local at=math.floor(tonumber(level)or 0)
local g9=at>0 and OF.perms.lock_says("c."..tostring(key))or nil
if g9~=nil then return false,g9 end
return G.write_room(tostring(key),at>0,at>0 and at or nil)
end)
OF.net.register_action("roomcheatclear","cheats_lobby",function()
if not OF.util.is_host()then return false,"Only the host."end
return G.write_room_set({})
end)
end
G.register_requests=am
function G.host_only_refusal(key,on)
if on~=true then return nil end
local ha=OF.perms.lock_says("c."..tostring(key))
if ha~=nil then return ha end
local entry=G.find(key)
if entry==nil or not entry.hostOnly then return nil end
if OF.util.is_host()then return nil end
return"Only the host hands that one out."
end
function G.set_room(key,value,level)
local entry=G.find(key)
if entry==nil then return false,"No such cheat."end
local eP=G.host_only_refusal(key,value~=false and value~=nil)
if eP~=nil then return false,eP end
if not OF.perms.can("cheats_lobby")then
return false,"Your rank cannot set the lobby's cheats. ("
..OF.perms.tier_name(OF.perms.required("cheats_lobby")).."+)"
end
local cW=G.round_refusal(key,value)
if cW~=nil then return false,cW end
am()
if OF.util.asks(OF.net,"host_does")then
local i6=value and math.floor(level or 1)or 0
local ok,why=OF.net.host_does("roomcheat",key,i6)
if ok and OF.util.asks(OF.panel,"want")then OF.panel.want("cheat",key,i6)end
return ok,why
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room(key,value,level)
end
function G.write_room(key,value,level)
local entry=G.find(key)
if entry==nil then return false,"No such cheat."end
local cX=G.round_refusal(key,value)
if cX~=nil then return false,cX end
local il=G.room_parse(G.room_text())
if value then
il[key]=OF.util.clamp(
math.floor(type(level)=="number"and level or 1),
1,G.step_count(entry))
for _,hP in ipairs(G.opposites_of(key))do il[hP]=nil end
else
il[key]=nil
end
return G.write_room_set(il)
end
function G.write_room_set(lE)
if not eN(lE)then
return false,"Too many cheats for the lobby to carry at once."
end
return true
end
function G.panel_level(key)
local hb=G.room_level(key)or 0
if OF.util.asks(OF.panel,"wanted")then
local i7=OF.panel.wanted("cheat",key,hb)
if i7~=nil then return i7,true end
end
return hb,false
end
function G.set_room_level(key,level)
local entry=G.find(key)
if entry==nil then return false,"No such cheat."end
if type(level)~="number"then return false,"That is not a setting."end
level=math.floor(level)
if level<=0 then return G.set_room(key,false)end
if level>G.step_count(entry)then
return false,"That cheat only has "..G.step_count(entry)
.." setting(s)."
end
return G.set_room(key,true,level)
end
function G.clear_room()
if not OF.perms.can("cheats_lobby")then
return false,"Your rank cannot set the lobby's cheats. ("
..OF.perms.tier_name(OF.perms.required("cheats_lobby")).."+)"
end
am()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roomcheatclear")
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room_set({})
end
G.OPPOSITES={
giant="tiny",tiny="giant",
slick="surefeet",surefeet="slick",
lowgrav="heavy",heavy="lowgrav",
}
G.ONE_HAND={"sniper","warpgun"}
for _,key in ipairs(G.ONE_HAND)do
local eQ={}
for _,other in ipairs(G.ONE_HAND)do
if other~=key then eQ[#eQ+1]=other end
end
G.OPPOSITES[key]=eQ
end
local eR={}
function G.opposites_of(key)
local o=G.OPPOSITES[key]
if type(o)=="string"then return{o}end
if type(o)=="table"then return o end
return eR
end
function G.in_force(key,cY)
local im=G.quietNow
if im~=nil and not cY and im[key]==nil then return 0,false end
if G.active[key]==nil and G.room_level(key)==nil then
local io=G.granted(key)
if io~=nil then
return OF.util.clamp(io,1,
G.step_count(G.stops_of(key))),false
end
return 0,false
end
local holds=(not cY)and G.round_holds(key)
local gs=nil
if not holds then gs=G.mine_state(key)end
if gs==true then
local wanted=G.dialled[key]or 1
return OF.util.clamp(wanted,1,G.step_count(G.find(key))),
true
end
if gs==false then return 0,true end
local ck=false
for _,hQ in ipairs(G.opposites_of(key))do
if G.mine_state(hQ)==true then ck=true end
end
if not holds
and not ck then
local level=G.room_level(key)
if level~=nil then return level,false end
end
local ip=G.granted(key)
if ip~=nil then
return OF.util.clamp(ip,1,
G.step_count(G.stops_of(key))),false
end
return 0,false
end
function G.step_count(entry)
if entry==nil or entry.levels==nil then return 1 end
return#entry.levels
end
function G.level(key)
return(G.in_force(key))
end
function G.level_is_yours(key)
local _,mine=G.in_force(key)
return mine
end
function G.setting(key,field,fallback)
local entry=G.stops_of(key)
if entry==nil then return fallback end
local level=G.level(key)
if level<=0 then return fallback end
local step=(entry.levels or{})[level]
if step==nil or step[field]==nil then return fallback end
return step[field]
end
function G.owe_a_wedge(gt)
if type(gt)~="number"or gt<=0 then return end
local hR=(G.healOwed or 0)+gt
if hR>b2 then hR=b2 end
G.healOwed=hR
end
do
local iq=120
local k_=200
local j8=100
function G.coughing(bM)
if bM==0 then return G.level("cough")end
local shared=G.room_level("cough")
local i8=G.worn_set(bM)
local ir=i8~=nil and i8.cough or nil
if shared==nil and ir==nil and G.round_grants("cough")==nil then
return nil
end
if G.seat_holds("cough",bM)then
return G.round_grants("cough")
end
if shared~=nil then return shared end
return ir
end
local function cZ(m)
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil or m==nil or m.pos==nil then return nil end
if not OF.util.asks(OF.util,"connected_players")then return nil end
for _,other in ipairs(OF.util.connected_players())do
local mH=other.np
local eS=nil
if other.localIndex~=0 and mH~=nil then
eS=G.coughing(other.localIndex)
end
if eS~=nil and OF.groups.beside(other.localIndex)then
local om=gMarioStates[other.localIndex]
if om~=nil and om.pos~=nil then
local dy=(tonumber(m.pos.y)or 0)
-(tonumber(om.pos.y)or 0)
if dy<=k_ and dy>=-j8 then
local dx=(tonumber(m.pos.x)or 0)
-(tonumber(om.pos.x)or 0)
local dz=(tonumber(m.pos.z)or 0)
-(tonumber(om.pos.z)or 0)
if dx*dx+dz*dz<iq*iq then
return eS
end
end
end
end
end
return nil
end
G.caught_from=cZ
local function cl(m,eT)
if m==nil or eT==nil or eT<=0 then return end
m.hurtCounter=math.min(255,
(tonumber(m.hurtCounter)or 0)+eT*4)
end
local function i9()
if not OF.util.asks(OF.notify,"show")then return end
OF.notify.show("You have caught it - fill your meter to shake it off.",
"warn",5)
end
local function hc(m)
if ACT_COUGHING==nil or ACT_IDLE==nil then return end
if m.action~=ACT_IDLE then return end
OF.util.optional("set_mario_action",nil,m,ACT_COUGHING,0)
end
function G.cough_tick(m)
if m==nil then return end
if(G.coughClear or 0)>0 then
G.coughClear=G.coughClear-1
if G.coughClear<=0 then G.coughClear=nil end
end
local level=G.level("cough")
if level<=0 then
G.coughWait=nil
if(G.coughClear or 0)<=0 then
local eU=cZ(m)
if eU~=nil and eU>0 then
local ok=G.set_level("cough",eU)
if ok then
cl(m,G.setting("cough","catch",1))
i9()
end
end
end
return
end
if(tonumber(m.health)or 0)>=aK
and(tonumber(m.hurtCounter)or 0)==0 then
local clear=G.setting("cough","clear",450)
if G.set_level("cough",0)then
G.coughClear=clear
G.coughWait=nil
end
return
end
G.coughWait=(G.coughWait or 0)+1
if G.coughWait>=G.setting("cough","every",90)then
G.coughWait=0
cl(m,1)
hc(m)
end
end
end
function G.stop_name_at(key,level)
local entry=G.stops_of(key)
if entry==nil then return nil end
if type(level)~="number"or level<=0 then return nil end
local step=(entry.levels or{})[level]
if step==nil then return nil end
return step.name
end
function G.step_name(key)
return G.stop_name_at(key,G.level(key))
end
local function dZ()
local kF={}
for _,entry in ipairs(G.LIST)do
if G.active[entry.key]then
local ja=1
if entry.stopOnWire then
ja=math.max(1,math.floor(G.dialled[entry.key]or 1))
end
kF[entry.key]=ja
end
end
local eV=OF.util.chunk_parts(bL(kF),dm)
if eV==nil or#eV>#aO then return end
for index,iP in ipairs(aO)do
OF.util.publish_row(0,iP,eV[index]or"")
end
OF.util.publish_row(0,"ofUnseen",G.is_on("unseen")==true)
local own=G.active.invisible
local hS=0
if own==false then hS=-1 elseif own~=nil then hS=1 end
OF.util.publish_row(0,"ofInvisible",hS)
end
G.publish_mine=dZ
function G.cheats_of(gu)
local eW=OF.util.joined_row(gu,aO)
if eW==""then return""end
local names,iu={},false
for piece in string.gmatch(eW,"[^,]+")do
local key=string.match(piece,"^([^=]+)=%d+$")or piece
local entry=G.find(key)
if entry~=nil then
iu=true
table.insert(names,entry.name)
end
end
if not iu then return eW end
return table.concat(names,", ")
end
do
local hd,d_={},{}
function G.worn_set(aj)
local text=OF.util.joined_row(aj,aO)
if d_[aj]==nil or hd[aj]~=text then
hd[aj]=text
d_[aj]=G.room_parse(text)
end
return d_[aj]
end
end
function G.eject_start()
local m=gMarioStates[0]
if m==nil then return false end
local kept={health=m.health,lives=m.numLives}
set_mario_action(m,ACT_SPECIAL_DEATH_EXIT,0)
G.ejectKept=kept
G.ejecting=true
G.ejectLiftOwed=true
return true
end
G.EJECT_EXITS={}
for _,name in ipairs({"ACT_DEATH_EXIT","ACT_FALLING_DEATH_EXIT",
"ACT_UNUSED_DEATH_EXIT","ACT_SPECIAL_DEATH_EXIT"})do
local id=rawget(_G,name)
if id~=nil then G.EJECT_EXITS[id]=ACT_SPECIAL_DEATH_EXIT end
end
for _,name in ipairs({"ACT_EXIT_AIRBORNE","ACT_FALLING_EXIT_AIRBORNE",
"ACT_SPECIAL_EXIT_AIRBORNE"})do
local id=rawget(_G,name)
if id~=nil and ACT_SPECIAL_EXIT_AIRBORNE~=nil then
G.EJECT_EXITS[id]=ACT_SPECIAL_EXIT_AIRBORNE
end
end
function G.eject_level()
local gv=OF.harsh
if gv==nil or type(gv.level)~="function"then return 0 end
return tonumber(gv.level("eject"))or 0
end
function G.eject_boost()
local level=G.eject_level()
if level<=0 then return 1.0 end
local entry=OF.harsh.BY_KEY~=nil and OF.harsh.BY_KEY.eject or nil
local step=entry~=nil and(entry.levels or{})[level]or nil
return step~=nil and tonumber(step.boost)or 1.0
end
function G.eject_flight(eX)
return eX~=nil and(eX==ACT_SPECIAL_DEATH_EXIT
or(ACT_SPECIAL_EXIT_AIRBORNE~=nil and eX==ACT_SPECIAL_EXIT_AIRBORNE))
end
function G.eject_exit(m,jb)
if m==nil or m.playerIndex~=0 then return nil end
local gb=G.EJECT_EXITS[jb]
if gb==nil then return nil end
if G.eject_level()<=0 then return nil end
if not OF.groups.free_here()then
return nil
end
G.ejectKept=nil
G.ejecting=true
G.ejectLiftOwed=true
return gb
end
local function c_(key,value,level)
if value and type(level)=="number"and level>=1 then
G.dialled[key]=math.floor(level)
end
if value and key=="giant"then G.active.tiny=nil end
if value and key=="tiny"then G.active.giant=nil end
if value and key=="slick"then G.active.surefeet=nil end
if value and key=="surefeet"then G.active.slick=nil end
if value and key=="lowgrav"then G.active.heavy=nil end
if value and key=="heavy"then G.active.lowgrav=nil end
if value and G.hand_key(key)then
for _,other in ipairs(G.opposites_of(key))do G.active[other]=nil end
end
if key=="noclip"then
local was=G.is_on("noclip")
local he=value or G.room_on("noclip")
if he and not was then
local iQ,why=OF.util.enter_mode("noclip")
if not iQ then return false,why end
elseif was and not he then
G.active[key]=nil
OF.util.leave_mode("noclip")
end
end
G.active[key]=value and true or false
if key=="giant"or key=="tiny"then G.apply_scale()end
if key=="secondchance"and value then G.chanceSpent=false end
if not value then
if key=="coinsize"then
G.coinScale=nil
G.apply_scale()
elseif key=="stompchain"then
G.stompChain=nil
G.healOwed=nil
elseif key=="regen"then
G.regenWait=nil
G.healOwed=nil
G.touchWait=nil
end
end
dZ()
return true
end
function G.round_holds(key)
if OF.groups==nil then
return false
end
return not OF.groups.free_here()
end
function G.seat_holds(key,bN)
if G.round_holds(key)then return true end
if bN==nil or bN==0 then return false end
return not OF.groups.affects(bN)
end
local function eu(key,value)
if not value then return false end
return G.round_holds(key)
end
function G.suspended(key)
if not G.round_holds(key)then return false end
return(G.in_force(key,true))>0 and(G.in_force(key))==0
end
function G.round_refusal(key,value)
if not eu(key,value)then return nil end
return"A round is on - cheats are put away until it ends."
end
function G.set_local(key,value,level)
local eY=G.host_only_refusal(key,value==true)
if eY~=nil then return false,eY end
local entry=G.find(key)
if entry==nil then
if G.GRANTED[key]~=nil then
return false,"That is a powerup now - hand it over from Powerups."
end
return false,"No such cheat."
end
local c0=G.round_refusal(key,value)
if c0~=nil then return false,c0 end
return c_(key,value,level)
end
function G.set_level(key,level)
local entry=G.find(key)
if entry==nil then return false,"No such cheat."end
if G.MENU_GONE[key]then return false,"That cheat is gone - its better twin has its own row."end
if type(level)~="number"then return false,"That is not a setting."end
level=math.floor(level)
if level<=0 then return G.set_mine(key,false)end
if level>G.step_count(entry)then
return false,"That cheat only has "..G.step_count(entry)
.." setting(s)."
end
local ok,why=G.set_local(key,true,level)
if ok then
G.settle_mine(key)
G.publish_mine()
end
return ok,why
end
function G.cycle_local(key)
local entry=G.find(key)
if entry==nil then return false,"No such cheat."end
local next=G.level(key)+1
if next>G.step_count(entry)then next=0 end
return G.set_level(key,next)
end
function G.put_back(key)
if G.find(key)==nil then return false end
return c_(key,true)
end
function G.toggle_local(key)
return G.set_local(key,not G.is_on(key))
end
function G.mine_state(key)
local jc=G.active[key]
if jc==nil then return nil end
local cm=G.room_level(key)
if jc==false then
if cm==nil then return nil end
return false
end
local steps=G.step_count(G.find(key))
if cm~=nil and steps<=1 then
local mine=OF.util.clamp(G.dialled[key]or 1,1,steps)
if mine==cm then return nil end
end
return true
end
function G.settle_mine(key)
if G.mine_state(key)==nil then G.active[key]=nil end
end
function G.set_mine(key,eA)
if G.find(key)==nil then return false,"No such cheat."end
local eZ=G.host_only_refusal(key,eA==true)
if eZ~=nil then return false,eZ end
if key=="inputs"and OF.util.asks(OF.tas,"pad_follows")then
OF.tas.pad_follows(eA==true)
end
if eA==nil then
G.active[key]=nil
if key=="giant"or key=="tiny"then G.apply_scale()end
if key=="noclip"and not G.is_on("noclip")then
OF.util.leave_mode("noclip")
end
G.publish_mine()
return true
end
local ok,why=G.set_local(key,eA==true)
if ok then
G.settle_mine(key)
G.publish_mine()
end
return ok,why
end
function G.clear_local()
G.active={}
G.forget_swings()
G.dialled={}
G.coinScale=nil
G.aliveSince=nil
G.aliveDeaths=nil
G.timedSize=nil
G.bonkSpeed=nil
G.stompChain=nil
G.regenWait=nil
G.healOwed=nil
G.touchWait=nil
G.apply_scale()
dZ()
end
G.coinScale=G.coinScale or nil
G.aliveSince=G.aliveSince or nil
G.aliveDeaths=G.aliveDeaths or nil
function G.alive_scale()
local per=G.setting("giant","per",nil)
local gw=G.aliveSince
if type(per)~="number"or type(gw)~="number"then return 1.0 end
local now=OF.util.optional("get_global_timer",nil)
if type(now)~="number"or now<=gw then return 1.0 end
local every=(G.setting("giant","every",30)or 30)*bb
if every<1 then return 1.0 end
local steps=math.floor((now-gw)/every)
if steps<1 then return 1.0 end
if steps>64 then steps=64 end
local gx=per^steps
local kG=G.setting("giant","cap",3.6)or 3.6
if gx>kG then gx=kG end
return gx
end
function G.alive_clock(m)
if m==nil or m.playerIndex~=0 then return end
if type(G.setting("giant","per",nil))~="number"then
G.aliveSince,G.aliveDeaths=nil,nil
return
end
local now=OF.util.optional("get_global_timer",nil)
if type(now)~="number"then return end
local e_=nil
if OF.util.asks(OF.modifiers,"deaths_here")then
e_=OF.modifiers.deaths_here()
end
if G.aliveSince==nil or e_~=G.aliveDeaths then
G.aliveSince,G.aliveDeaths=now,e_
end
end
G.timedSize=G.timedSize or nil
function G.timed_size(scale,frames,owner)
scale,frames=tonumber(scale),tonumber(frames)
if scale==nil or frames==nil or scale<=0 or frames<=0 then return false end
G.timedSize={scale=scale,left=math.floor(frames),owner=owner or"row"}
G.apply_scale()
return true
end
function G.timed_size_left()
local t=G.timedSize
return t~=nil and t.left or 0
end
function G.end_timed_size()
if G.timedSize==nil then return false end
G.timedSize=nil
G.apply_scale()
return true
end
function G.timed_scale()
local t=G.timedSize
if t==nil or t.left<=0 then return nil end
if t.owner~="mode"and G.round_holds("timedsize")then return nil end
return t.scale
end
function G.timed_size_tick()
local t=G.timedSize
if t==nil then return false end
if t.owner~="mode"and G.round_holds("timedsize")then return false end
t.left=t.left-1
if t.left<=0 then
G.timedSize=nil
G.apply_scale()
return true
end
return false
end
local function bE()
local iv=G.timed_scale()
if iv~=nil then return iv end
local eB=G.coinScale or 1.0
if G.round_holds("coinsize")then eB=1.0 end
if G.is_on("giant")then
return G.setting("giant","scale",1.8)*G.alive_scale()*eB
end
if G.is_on("tiny")then
return G.setting("tiny","scale",0.45)*eB
end
return eB
end
function G.publish_scale()
OF.util.publish_row(0,"ofScale",bE())
end
function G.wanted_scale_for(dp)
if OF.modifiers~=nil then
if OF.modifiers.is_on("giant")then
return OF.modifiers.setting("giant","scale",1.8)
end
if OF.modifiers.is_on("tiny")then
return OF.modifiers.setting("tiny","scale",0.45)
end
end
local k0=OF.util.asks(OF.spawner,"zone_factor")and OF.spawner.zone_factor(dp)or 1
return G.row_scale(dp)*k0
end
function G.row_scale(aZ)
local row=gPlayerSyncTable[aZ]
local own=row~=nil and row.ofScale or nil
if not(type(own)=="number"and own>0)or own==1.0 then
return 1.0
end
if aZ~=0 and not OF.groups.affects(aZ)then
local mode=nil
if OF.util.asks(OF.gamemodes,"current")then mode=OF.gamemodes.current()end
if mode~=nil and type(mode.sized_by_round)=="function"
and mode.sized_by_round(aZ)==true then
return own
end
return 1.0
end
return own
end
function G.wanted_scale()
return G.wanted_scale_for(0)
end
function G.apply_scale()
G.forget_room_scale()
G.publish_scale()
for i=0,MAX_PLAYERS-1 do
local lF=gNetworkPlayers[i]
if lF~=nil and lF.connected then
G.draw_scale(gMarioStates[i])
end
end
end
local cn=37
local co=160
local cp=100
local e0=ACT_FLAG_SHORT_HITBOX or 0x00008000
local bO={}
local cq=nil
local aP=nil
local function hT()
if get_global_timer==nil then return nil end
return get_global_timer()
end
local function cr()
local stamp=hT()
if stamp~=nil and stamp==cq then return end
aP=false
if OF.modifiers~=nil then
if OF.modifiers.is_on("giant")then
aP=OF.modifiers.setting("giant","scale",1.8)
elseif OF.modifiers.is_on("tiny")then
aP=OF.modifiers.setting("tiny","scale",0.45)
end
end
cq=stamp
end
local function da(gy)
if not OF.util.asks(OF.theme,"drawn_shape")then return 1,1,1 end
return OF.theme.drawn_shape(gy)
end
function G.look_size_for(dq)
local w=G.wanted_scale_for(dq or 0)
if not(type(w)=="number"and w>0)then w=1.0 end
local lG,lH,lI=da(dq or 0)
return w*(lG or 1),w*(lH or 1),w*(lI or 1),w
end
function G.forget_room_scale()
cq=nil
end
function G.draw_scale(m)
if m==nil or m.marioObj==nil then return end
local bg=(m.squishTimer or 0)~=0 or(m.bounceSquishTimer or 0)~=0
local gz=(m.squishTimer or 0)==0xFF
and(m.bounceSquishTimer or 0)==0
local ad=m.playerIndex
if bg and gz then
bO[ad]=nil
return
end
cr()
local wanted=aP
if not wanted then
wanted=G.row_scale(ad)
end
if OF.util.asks(OF.spawner,"zone_factor")then
wanted=wanted*OF.spawner.zone_factor(ad)
end
local scale=m.marioObj.header.gfx.scale
if bg then
local was=bO[ad]
if was==nil or scale.x~=was.x or scale.y~=was.y
or scale.z~=was.z then
local kH=(scale.x or 1)*wanted
local kI=(scale.y or 1)*wanted
local kJ=(scale.z or 1)*wanted
scale.x,scale.y,scale.z=kH,kI,kJ
bO[ad]={x=kH,y=kI,z=kJ}
end
end
if not bg then bO[ad]=nil end
if not bg then
local jd,je,jf=da(ad)
if OF.util.asks(OF.gadgets,"jar_body_shape")then
local k1=OF.gadgets.jar_body_shape(m)
jd,je,jf=jd*k1,je*k1,jf*k1
end
local sx=wanted*jd
local sy=wanted*je
local sz=wanted*jf
if scale.x~=sx or scale.y~=sy or scale.z~=sz then
scale.x=sx
scale.y=sy
scale.z=sz
end
end
local bP=m.marioObj
local iw=1.0
if m.playerIndex==0 and G.is_on("reach")then
iw=G.setting("reach","wide",1.35)
end
local hf=cn*wanted*iw
local base=OF.util.has_flag(m.action or 0,e0)
and cp or co
local height=base*wanted
if bP.hitboxRadius~=hf then bP.hitboxRadius=hf end
if bP.hitboxHeight~=height then bP.hitboxHeight=height end
end
local X=FIRST_PERSON_MARIO_HEAD_POS or 120
local aV=FIRST_PERSON_MARIO_HEAD_POS_SHORT or 60
G.HEAD_ABOVE_FEET=X
G.HEAD_CROUCHED=aV
function G.drawn_height(dr)
cr()
local wanted=aP
if not wanted then
wanted=G.row_scale(dr or 0)
end
local _,lJ=da(dr or 0)
return wanted*(lJ or 1)
end
function G.eye_height(gA,jg)
local e1=tonumber(jg)or 0
if e1<0 then e1=0 end
local jh=X-aV
if e1>jh then e1=jh end
return(X-e1)*G.drawn_height(gA)
end
function G.eye_offset(gB,ji)
local d0=tonumber(ji)or 0
if d0<0 then d0=0 end
local jj=X-aV
if d0>jj then d0=jj end
return G.eye_height(gB,d0)-(X-d0)
end
function G.wants_unseen(ak)
local yes=OF.util.asks(OF.possess,"hides_from_world")
and OF.possess.hides_from_world(ak)
if not yes then
local row=gPlayerSyncTable[ak]
yes=row~=nil and row.ofUnseen==true
if yes and not OF.groups.affects(ak)then
yes=false
end
end
if not yes then yes=G.round_unseen(ak)end
if not yes and OF.util.asks(OF.enemies,"ignores_players")and OF.enemies.ignores_players()
and OF.groups.affects(ak)then
yes=true
end
if not yes then return false end
if OF.util.asks(OF.spectate,"is_spectating")
and OF.spectate.is_spectating(ak)then
return false
end
return true
end
function G.round_unseen(bQ)
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"or not modes.is_running()then return false end
local kK=modes.current()
if kK==nil or kK.enemiesIgnore~=true then return false end
if not OF.util.can_play(bQ)then return false end
local mG=OF.groups
if mG~=nil and type(mG.of)=="function"then return mG.of(bQ)==mG.MODE end
return modes.role(bQ)~=nil
end
function G.apply_unseen(m)
if m==nil then return end
if G.wants_unseen(m.playerIndex)then m.visibleToObjects=false end
end
do
local bh=GRAPH_RENDER_INVISIBLE or 16
function G.flying(aC)
if aC==0 then return G.is_on("noclip")end
local jk=G.worn_set(aC)
local ix=jk~=nil and jk.noclip~=nil
if not ix and not G.room_on("noclip")
and G.round_grants("noclip",aC)==nil then
return false
end
if G.seat_holds("noclip",aC)then
return G.round_grants("noclip",aC)~=nil
end
if G.room_on("noclip")then return true end
return ix
end
function G.hidden_by_countdown(gC)
local lK=OF.groups
if lK==nil or lK.of==nil then return false end
local g=lK.of(gC)
if g==lK.MODE then
local M=OF.gamemodes
return M~=nil and M.COUNTDOWN~=nil
and gGlobalSyncTable.ofGmState==M.COUNTDOWN
elseif g==lK.RUN then
local S=OF.speedrun
return S~=nil and S.COUNTDOWN~=nil
and gGlobalSyncTable.ofRunState==S.COUNTDOWN
end
return false
end
function G.drawn_invisible(a_)
if G.hidden_by_countdown(a_)then return true end
if a_==0 then return G.is_on("invisible")end
local row=gPlayerSyncTable[a_]
local jl=row~=nil and row.ofInvisible or 0
local on
if jl==1 then on=true
elseif jl==-1 then on=false
else on=G.room_on("invisible")end
if not on then return false end
if not OF.groups.affects(a_)then
return false
end
return true
end
function G.apply_invisible(m)
if m==nil or m.marioObj==nil then return end
if not G.drawn_invisible(m.playerIndex)then return end
local hU=m.marioObj.header.gfx.node
if OF.util.has_flag(hU.flags,bh)then return end
hU.flags=hU.flags+bh
end
function G.apply_flier(m)
if m==nil then return end
if m.playerIndex==0 then return end
if not G.flying(m.playerIndex)then return end
local kL=m.marioObj
if kL==nil then return end
local hV=kL.header.gfx.node
if OF.util.has_flag(hV.flags,bh)then return end
hV.flags=hV.flags+bh
end
end
local cP=32
local dt=false
function G.remote_worn(m)
if m==nil or m.playerIndex==nil or m.playerIndex==0 then return nil end
local lL=gNetworkPlayers[m.playerIndex]
if lL==nil or not lL.connected then return nil end
if G.seat_holds(nil,m.playerIndex)then return nil end
return G.worn_set(m.playerIndex)
end
function G.remote_sand(m,gD)
if gD~=HAZARD_TYPE_QUICKSAND then return nil end
local gE=G.remote_worn(m)
if gE==nil then return nil end
if gE.godmode~=nil or gE.noclip~=nil or gE.sand~=nil then return false end
return nil
end
function G.remote_noclip(m)
local jm=G.remote_worn(m)
return jm~=nil and jm.noclip~=nil
end
function G.owns_step(m)
if m==nil or m.playerIndex~=0 then return false end
if G.is_on("noclip")then return true end
return dt and OF.util.hands_on()~=nil
end
local function cs(m)
if G.owns_step(m)then return true end
dt=false
return false
end
local function fL(m,db,lA)
if m~=nil and m.playerIndex~=0 then
if not G.remote_noclip(m)then return nil end
if db==STEP_TYPE_GROUND then return GROUND_STEP_NONE end
return AIR_STEP_NONE
end
if not cs(m)then return nil end
if not G.is_on("noclip")then
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if m.marioObj~=nil then
vec3f_copy(m.marioObj.header.gfx.pos,m.pos)
end
if db==STEP_TYPE_GROUND then return GROUND_STEP_NONE end
return AIR_STEP_NONE
end
local jn=m.controller.buttonDown or 0
local kM=OF.util.clamp((m.intendedMag or 0)/cP,0,1)
local speed=OF.util.fly_speed(jn)*kM
if kM>0 then
m.pos.x=m.pos.x+speed*sins(m.intendedYaw)
m.pos.z=m.pos.z+speed*coss(m.intendedYaw)
end
m.pos.y=m.pos.y+OF.util.fly_lift(jn)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if m.marioObj~=nil then
vec3f_copy(m.marioObj.header.gfx.pos,m.pos)
end
if db==STEP_TYPE_GROUND then return GROUND_STEP_NONE end
return AIR_STEP_NONE
end
hook_event(HOOK_BEFORE_PHYS_STEP,fL,{group="FREE",lend="of_cheats.lua"})
function G.keep_warp_floor(m)
if m==nil or m.pos==nil or find_floor==nil then return false end
local _,floor=find_floor(m.pos.x,m.pos.y,m.pos.z)
if floor==nil then return false end
m.floor=floor
return true
end
hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)
if m~=nil and m.playerIndex~=0 then
if G.remote_noclip(m)then return false end
return
end
if not cs(m)then return end
G.keep_warp_floor(m)
return false
end,{group="FREE",lend="of_cheats.lua"})
function G.noclip_hints()
if not G.is_on("noclip")then return false end
if OF.util.asks(OF.camera,"active")and OF.camera.active()then return false end
if OF.util.asks(OF.camera,"controls_shown")and not OF.camera.controls_shown()then return false end
local H=OF.hud
if H==nil or type(H.hints)~="function"or OF.camera.FLY_HINTS==nil then return false end
return H.hints(OF.camera.FLY_HINTS,{y=OF.hud.corner_hint_y()})>0
end
function G.hud_noclip_rows()
G.noclip_hints()
if OF.util.asks(OF.ball,"ride_hints")then OF.ball.ride_hints()end
end
function G.mode_live()
return G.is_on("noclip")
end
function G.mode_suspend()
if not G.is_on("noclip")then return false end
if G.set_local("noclip",false)~=true then return false end
dt=true
return true
end
function G.mode_resume()
dt=false
if G.is_on("noclip")then return true end
return G.set_local("noclip",true)==true
end
local jo={
[HAZARD_TYPE_LAVA_FLOOR]=true,
[HAZARD_TYPE_LAVA_WALL]=true,
[HAZARD_TYPE_QUICKSAND]=true,
}
hook_event(HOOK_ALLOW_HAZARD_SURFACE,function(m,aD)
if m==nil then return end
if m.playerIndex~=0 then return G.remote_sand(m,aD)end
if aD==HAZARD_TYPE_HORIZONTAL_WIND
or aD==HAZARD_TYPE_VERTICAL_WIND then
if G.is_on("windproof")then return false end
return
end
if(G.is_on("nolava")
or G.setting("gasmask","lava",false)==true)
and(aD==HAZARD_TYPE_LAVA_FLOOR
or aD==HAZARD_TYPE_LAVA_WALL)then
return false
end
if G.god_on()or G.is_on("noclip")then return false end
end,{group="FREE",lend="of_cheats.lua"})
local aX={}
do
local hg={
{INTERACT_FLAME,"noflame"},
{INTERACT_SHOCK,"noshock"},
{INTERACT_TORNADO,"notwister"},
{INTERACT_WHIRLPOOL,"notwister"},
{INTERACT_STRONG_WIND,"windproof"},
{INTERACT_CLAM_OR_BUBBA,"nobite"},
}
for i=1,6 do
local one=hg[i]
if one~=nil and one[1]~=nil then aX[one[1]]=one[2]end
end
end
OF.add_interact("of_cheats.lua",function(m,ng,e2)
if m==nil or m.playerIndex~=0 then return end
local key=aX[e2]
if key~=nil and G.is_on(key)then return false end
end,{group="FREE"})
do
local a3="ofNoBoxes"
G.BOX_KEY=a3
local bF=16
G.lastDialogSeen=G.lastDialogSeen or nil
local ef,ct=nil,nil
G.boxParses=0
local function aE()
local text=gGlobalSyncTable[a3]
if type(text)~="string"then text=""end
if ct~=nil and text==ef then return ct end
G.boxParses=G.boxParses+1
local list={}
if text~=""then
for piece in string.gmatch(text,"[^,]+")do
local id=tonumber(piece)
if id~=nil then table.insert(list,math.floor(id))end
end
end
ef,ct=text,list
return list
end
local function bi()
local kept=aE()
local list={}
for i=1,#kept do list[i]=kept[i]end
return list
end
G.suppressed_boxes=bi
function G.box_is_suppressed(e3)
if type(e3)~="number"then return false end
if not OF.groups.free_here()then
return false
end
for _,id in ipairs(aE())do
if id==e3 then return true end
end
return false
end
function G.box_preview(e4)
if type(e4)~="number"then return nil end
local entry=OF.util.optional("smlua_text_utils_dialog_get",nil,e4)
local text=entry~=nil and entry.text or nil
if type(text)~="string"or text==""then return nil end
text=text:gsub("[\n\r]"," ")
return OF.util.shorten(text,40)
end
local function b4(list)
table.sort(list)
local parts={}
for _,id in ipairs(list)do table.insert(parts,tostring(id))end
return OF.util.publish(a3,table.concat(parts,","))
end
hook_on_sync_table_change(gGlobalSyncTable,a3,a3,function()
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(a3)then
return
end
end)
local du=false
local function aa()
if du and OF.net~=nil and OF.net.ACTIONS~=nil and OF.net.ACTIONS["noboxadd"]~=nil then return end
if not OF.util.asks(OF.net,"register_action")then return end
du=true
OF.net.register_action("noboxadd","cheats_lobby",function(_,id)
if not OF.util.is_host()then return false,"Only the host."end
return G.suppress_box(id)
end)
OF.net.register_action("noboxdel","cheats_lobby",function(_,id)
if not OF.util.is_host()then return false,"Only the host."end
return G.unsuppress_box(id)
end)
end
G.register_box_requests=aa
G.BOX_ID_MOST=65535
function G.suppress_box(ax)
ax=math.floor(tonumber(ax)or-1)
if ax<0 or ax>G.BOX_ID_MOST then return false,"That is not a box."end
if not OF.perms.can("cheats_lobby")then
return false,"Your rank cannot change this lobby's boxes. ("
..OF.perms.tier_name(OF.perms.required("cheats_lobby")).."+)"
end
if not OF.groups.free_here()then
return false,"A round is on - try again when it ends."
end
aa()
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("noboxadd",ax)
end
return false,"No host to ask yet - try again in a second."
end
local list=bi()
for _,id in ipairs(list)do
if id==ax then return true end
end
if#list>=bF then
return false,"This lobby already has "..bF
.." boxes suppressed - take one off first."
end
table.insert(list,ax)
return b4(list)
end
function G.unsuppress_box(bR)
bR=math.floor(tonumber(bR)or-1)
if not OF.perms.can("cheats_lobby")then
return false,"Your rank cannot change this lobby's boxes. ("
..OF.perms.tier_name(OF.perms.required("cheats_lobby")).."+)"
end
if not OF.groups.free_here()then
return false,"A round is on - try again when it ends."
end
aa()
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("noboxdel",bR)
end
return false,"No host to ask yet - try again in a second."
end
local list=aE()
local kept={}
for _,id in ipairs(list)do
if id~=bR then table.insert(kept,id)end
end
return b4(kept)
end
end
hook_event(HOOK_ON_DIALOG,function(dc)
G.lastDialogSeen=dc
local iR=G.is_on("nodialog")
local named=G.box_is_suppressed(dc)
if not iR and not named then return end
if OF.util.asks(OF.modeworld,"dialog_is_a_response")
and OF.modeworld.dialog_is_a_response(dc)then
return
end
return false
end)
function G.build_box_page(panel)
local rows={}
table.insert(rows,panel.label_row(OF.lang.t(
"Specific boxes this lobby never shows - everything else still opens.")))
local d1=G.lastDialogSeen
if d1==nil then
table.insert(rows,panel.label_row(OF.lang.t(
"Walk up to the box you want gone - the last one you see is what this remembers.")))
elseif G.box_is_suppressed(d1)then
table.insert(rows,panel.label_row(OF.lang.t(
"The last box you saw is already on this list.")))
else
local preview=G.box_preview(d1)
or OF.lang.fill("box #@",tostring(d1))
table.insert(rows,panel.host_row("cheats_lobby",
OF.lang.t("Suppress the last box you saw")..": "..preview,
255,255,255,function()
OF.util.report(G.suppress_box(d1))
end,panel.ask_host(G.BOX_ON_ACTION,d1)))
end
local list=G.suppressed_boxes()
if#list==0 then
table.insert(rows,panel.label_row(OF.lang.t("Nothing on the list yet.")))
else
table.insert(rows,panel.sub_header_row(OF.lang.t("On the list")))
for _,id in ipairs(list)do
local preview=G.box_preview(id)
or OF.lang.fill("box #@",tostring(id))
table.insert(rows,panel.host_row("cheats_lobby",
OF.lang.t("Remove")..": "..preview,255,255,255,
function()OF.util.report(G.unsuppress_box(id))end,
panel.ask_host(G.BOX_OFF_ACTION,id)))
end
end
table.insert(rows,panel.back_row())
return rows
end
G.BOX_ON_ACTION="boxon"
G.BOX_OFF_ACTION="boxoff"
hook_event(HOOK_ON_MODS_LOADED,function()
G.register_requests()
G.register_box_requests()
if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(G.BOX_ON_ACTION,"cheats_lobby",function(_,x)
local id=tonumber(x)
if id==nil then return false,"No box to put on the list."end
return G.suppress_box(id)
end)
OF.net.register_cohost_action(G.BOX_OFF_ACTION,"cheats_lobby",function(_,x)
local id=tonumber(x)
if id==nil then return false,"No box to take off the list."end
return G.unsuppress_box(id)
end)
end
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.cheatboxes==nil then
panel.PAGES.cheatboxes={
title="Boxes this lobby never shows",tab="room",up="rules",
build=function()return G.build_box_page(panel)end,
}
end
if panel.PAGES.weapons==nil then
panel.PAGES.weapons={
title="Weapon",tab="room",up="powerups",
build=function()return G.build_weapon_page(panel)end,
}
end
end)
hook_event(HOOK_ON_SCREEN_TRANSITION,function()
if G.is_on("nofade")then return false end
end,{group="FREE",lend="of_cheats.lua"})
local aQ={}
do
local list={CAMERA_MODE_CLOSE,CAMERA_MODE_BEHIND_MARIO,
CAMERA_MODE_WATER_SURFACE}
for i=1,3 do
if list[i]~=nil then aQ[list[i]]=true end
end
end
hook_event(HOOK_ON_SET_CAMERA_MODE,function(c,mode)
if not G.is_on("keepcam")then return end
local m=gMarioStates[0]
if m==nil then return end
local lM=OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)
or OF.util.has_flag(m.action,ACT_FLAG_METAL_WATER)
if not lM then return end
if aQ[mode]then return false end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,j9)
if m==nil then return end
local gF,gG
if m.playerIndex~=0 then
local hW=G.remote_worn(m)
if hW==nil then return end
gF,gG=hW.surefeet~=nil,hW.slick~=nil
else
gF=G.is_on("surefeet")
gG=G.is_on("slick")
end
if not gF and not gG then return end
if OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("floor")then return end
if not OF.groups.free_here()then return end
if gF then return SURFACE_CLASS_NOT_SLIPPERY end
return SURFACE_CLASS_VERY_SLIPPERY
end)
hook_event(HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if G.god_on()or G.is_on("noclip")then return false end
if G.catch_the_drop(m)then return false end
if OF.horde~=nil and type(OF.horde.catch_death)=="function"and OF.horde.catch_death(m)then return false end
if OF.forgecoins~=nil and type(OF.forgecoins.catch_death)=="function"and OF.forgecoins.catch_death(m)then
return false
end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_ALLOW_FORCE_WATER_ACTION,function(m,dv)
if m==nil or m.playerIndex~=0 then return end
if dv then return end
if G.is_on("sealegs")then return false end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_CHARACTER_SOUND,function(m)
if m==nil then return end
if m.playerIndex~=0 then
if OF.groups.mutes_voice(m)then
return 0
end
end
end,{group="FREE",lend="of_cheats.lua"})
local bS={}
do
local hh={id_bhvYellowCoin,id_bhvSingleCoinGetsSpawned,
id_bhvRedCoin,id_bhvHiddenBlueCoin,id_bhvBlueCoinSliding,
id_bhvBlueCoinJumping,id_bhvMovingYellowCoin,id_bhvMovingBlueCoin}
for i=1,8 do
local one=hh[i]
if one~=nil then bS[#bS+1]=one end
end
end
function G.pull_coins(m)
if not G.is_on("magnet")then return false end
if m==nil or m.pos==nil then return false end
if obj_get_first_with_behavior_id==nil then return false end
local kN=G.setting("magnet","reach",N.magnetReach)
local ka=kN*kN
local kb=N.magnetClose*N.magnetClose
local hX=G.setting("magnet","pull",N.magnetPull)
local moved=0
for _,kind in ipairs(bS)do
local coin=obj_get_first_with_behavior_id(kind)
while coin~=nil do
local dx=m.pos.x-(coin.oPosX or 0)
local dy=m.pos.y-(coin.oPosY or 0)
local dz=m.pos.z-(coin.oPosZ or 0)
local away=dx*dx+dy*dy+dz*dz
if away<ka and away>kb then
coin.oPosX=(coin.oPosX or 0)+dx*hX
coin.oPosY=(coin.oPosY or 0)+dy*hX
coin.oPosZ=(coin.oPosZ or 0)+dz*hX
coin.oVelY=0
moved=moved+1
end
coin=obj_get_next_with_same_behavior_id(coin)
end
end
return moved>0
end
G.starHomes=G.starHomes or{}
local function e5(star)
if star==nil then return nil end
local params=tonumber(star.oBehParams)
if params==nil then return nil end
return tostring(math.floor(params))
end
function G.forget_star_homes()
G.starHomes={}
return true
end
function G.star_home(star)
local key=e5(star)
if key==nil then return nil end
return G.starHomes[key]
end
function G.wire_match()
return N.starWireMatch
end
function G.pull_venue_stars(m,on,kc,kd,hY)
local venues=OF.venues
local list=venues~=nil and venues.starObjects or nil
if type(list)~="table"or next(list)==nil then return false end
local moved=0
for _,star in pairs(list)do
if OF.util.owns(star)then
local k2=(star.oHomeX or star.oPosX or 0)
local k3=(star.oHomeY or star.oPosY or 0)
local k4=(star.oHomeZ or star.oPosZ or 0)
local lN,lO,lP=m.pos.x-k2,m.pos.y-k3,m.pos.z-k4
if on and lN*lN+lO*lO+lP*lP<kc then
local dx=m.pos.x-(star.oPosX or 0)
local dy=m.pos.y-(star.oPosY or 0)
local dz=m.pos.z-(star.oPosZ or 0)
if dx*dx+dy*dy+dz*dz>kd then
star.oPosX=(star.oPosX or 0)+dx*hY
star.oPosY=(star.oPosY or 0)+dy*hY
star.oPosZ=(star.oPosZ or 0)+dz*hY
moved=moved+1
end
elseif star.oPosX~=k2 or star.oPosY~=k3 or star.oPosZ~=k4 then
star.oPosX,star.oPosY,star.oPosZ=k2,k3,k4
moved=moved+1
end
end
end
return moved>0
end
function G.pull_stars(m)
if m==nil or m.pos==nil then return false end
local gc=G.is_on("starmagnet")
local e6=G.setting("starmagnet","reach",N.starReach)
local aF=G.pull_venue_stars(m,gc,e6*e6,
N.starClose*N.starClose,
G.setting("starmagnet","pull",N.starPull))
if obj_get_first_with_behavior_id==nil then return aF end
if id_bhvStar==nil then return aF end
local on=gc
if not on and next(G.starHomes)==nil then return aF end
local kO=G.setting("starmagnet","reach",N.starReach)
local iy=kO*kO
local iz=N.starClose*N.starClose
local gH=G.setting("starmagnet","pull",N.starPull)
local moved=0
local holding=false
local star=obj_get_first_with_behavior_id(id_bhvStar)
while star~=nil do
local key=e5(star)
local aI=key~=nil and G.starHomes[key]or nil
if on and aI==nil and key~=nil then
aI={x=star.oPosX or 0,y=star.oPosY or 0,z=star.oPosZ or 0}
G.starHomes[key]=aI
end
if aI~=nil then
local lQ=m.pos.x-aI.x
local lR=m.pos.y-aI.y
local lS=m.pos.z-aI.z
if on and lQ*lQ+lR*lR+lS*lS<iy then
holding=true
local dx=m.pos.x-(star.oPosX or 0)
local dy=m.pos.y-(star.oPosY or 0)
local dz=m.pos.z-(star.oPosZ or 0)
if dx*dx+dy*dy+dz*dz>iz then
star.oPosX=(star.oPosX or 0)+dx*gH
star.oPosY=(star.oPosY or 0)+dy*gH
star.oPosZ=(star.oPosZ or 0)+dz*gH
moved=moved+1
end
elseif star.oPosX~=aI.x or star.oPosY~=aI.y
or star.oPosZ~=aI.z then
star.oPosX,star.oPosY,star.oPosZ=aI.x,aI.y,aI.z
moved=moved+1
end
end
star=obj_get_next_with_same_behavior_id(star)
end
if not holding then G.starHomes={}end
if not on then return moved>0 or aF end
return G.pull_dropped_stars(m,iy,iz,gH)or moved>0 or aF
end
local dd=nil
function G.star_back_from_the_wire()
local one=dd
dd=nil
if one==nil or one.obj==nil then return false end
if one.obj.oPosX~=one.homeX or one.obj.oPosY~=one.homeY
or one.obj.oPosZ~=one.homeZ then return false end
one.obj.oPosX,one.obj.oPosY,one.obj.oPosZ=one.x,one.y,one.z
return true
end
function G.star_to_the_wire(m,bG,e7)
G.star_back_from_the_wire()
if e7~=INTERACT_STAR_OR_KEY then return end
if m==nil or m.playerIndex~=0 then return end
if bG==nil or id_bhvStar==nil then return end
if OF.util.optional("obj_has_behavior_id",0,bG,id_bhvStar)==0 then return end
local bs=G.star_home(bG)
if bs==nil then return end
if bG.oPosX==bs.x and bG.oPosY==bs.y and bG.oPosZ==bs.z then return end
dd={obj=bG,x=bG.oPosX,y=bG.oPosY,z=bG.oPosZ,
homeX=bs.x,homeY=bs.y,homeZ=bs.z}
bG.oPosX,bG.oPosY,bG.oPosZ=bs.x,bs.y,bs.z
end
hook_event(HOOK_ON_INTERACT,G.star_back_from_the_wire,{group="FREE",lend="of_cheats.lua"})
local ai={}
do
local hi={id_bhvStarSpawnCoordinates,id_bhvSpawnedStar,
id_bhvGrandStar,id_bhvSpawnedStarNoLevelExit}
for i=1,4 do
local one=hi[i]
if one~=nil then ai[#ai+1]=one end
end
end
function G.pull_dropped_stars(m,ke,kf,hZ)
local moved=0
for _,kind in ipairs(ai)do
local star=obj_get_first_with_behavior_id(kind)
while star~=nil do
local mine=OF.util.optional("sync_object_is_owned_locally",false,
star.oSyncID or 0)==true
if mine then
local dx=m.pos.x-(star.oPosX or 0)
local dy=m.pos.y-(star.oPosY or 0)
local dz=m.pos.z-(star.oPosZ or 0)
local away=dx*dx+dy*dy+dz*dz
if away<ke and away>kf then
star.oPosX=(star.oPosX or 0)+dx*hZ
star.oPosY=(star.oPosY or 0)+dy*hZ
star.oPosZ=(star.oPosZ or 0)+dz*hZ
moved=moved+1
end
end
star=obj_get_next_with_same_behavior_id(star)
end
end
return moved>0
end
G.footing=nil
G.fell=false
local function aR(kind)
if kind==nil then return false end
return kind==SURFACE_DEATH_PLANE or kind==SURFACE_VERTICAL_WIND
end
function G.remember_footing(m)
if not G.is_on("backstop")then
G.footing=nil
return false
end
if m==nil or m.pos==nil then return false end
if m.floor==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
if m.pos.y>(m.floorHeight or 0)+40 then return false end
if aR(m.floor.type)then return false end
local f=G.footing
if f==nil then
f={}
G.footing=f
end
f.x,f.y,f.z=m.pos.x,m.pos.y,m.pos.z
return true
end
function G.catch_them(m)
if not G.fell then
G.remember_footing(m)
return false
end
G.fell=false
local back=G.footing
if not G.is_on("backstop")or back==nil then return false end
if m==nil or m.pos==nil then return false end
m.pos.x,m.pos.y,m.pos.z=back.x,back.y,back.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.peakHeight=back.y
local bj=m.marioObj
if bj~=nil then
bj.oPosX,bj.oPosY,bj.oPosZ=back.x,back.y,back.z
bj.oVelX,bj.oVelY,bj.oVelZ=0,0,0
if bj.header~=nil and bj.header.gfx~=nil
and bj.header.gfx.pos~=nil then
bj.header.gfx.pos.x=back.x
bj.header.gfx.pos.y=back.y
bj.header.gfx.pos.z=back.z
end
OF.util.skip_interpolation(bj)
end
return true
end
function G.note_the_edge(m)
if m==nil or m.playerIndex~=0 then return end
if not G.is_on("backstop")then return end
G.fell=true
end
hook_event(HOOK_ON_COLLIDE_LEVEL_BOUNDS,G.note_the_edge,{group="FREE",lend="of_cheats.lua"})
function G.catch_the_drop(m)
if not G.is_on("backstop")then return false end
if m==nil or m.playerIndex~=0 then return false end
if m.floor==nil then return false end
if not aR(m.floor.type)then return false end
if G.footing==nil then return false end
G.fell=true
return true
end
G.BLAST_MARK=6220
local bt=100
function G.blast_stamp(k5)
return G.BLAST_MARK*bt+(k5 or 0)+1
end
function G.blast_seat_of(kP)
if kP==nil then return nil end
local stamp=kP.oBehParams2ndByte
if type(stamp)~="number"then return nil end
if math.floor(stamp/bt)~=G.BLAST_MARK then return nil end
return(stamp%bt)-1
end
function G.blast_stop_for(m)
if m==nil then return nil end
local function dw(level)
if type(level)~="number"or level<=0 then return nil end
local entry=G.stops_of("blast")
local step=entry~=nil and(entry.levels or{})[level]or nil
if step==nil then return nil end
return step.count or 1,step.spread or 0
end
local h_=m.playerIndex or 0
if h_==0 then
if not G.is_on("blast")then return nil end
return G.setting("blast","count",1),
G.setting("blast","spread",0)
end
if G.seat_holds("blast",h_)then
return dw(G.round_grants("blast"))
end
local level=nil
if OF.util.asks(G,"worn_set")then
level=(G.worn_set(h_)or{})["blast"]
end
if level==nil then level=G.room_level("blast")end
return dw(level)
end
local bT={}
function G.watch_the_swing(m)
if m==nil then return false end
local jp=m.playerIndex or 0
local was=bT[jp]
bT[jp]=m.action
if b3[m.action]~=true then return false end
if was==m.action then return false end
local count,jq=G.blast_stop_for(m)
if count==nil then return false end
return G.blow_up_around(m,count,jq)~=false
end
function G.forget_swings()
for key in pairs(bT)do bT[key]=nil end
return true
end
G.SNIPER_REACH=20000
G.MARIO_RADIUS=37
G.SNIPER_ASSIST=33
local a7=-9999
local J=false
function G.gun_in_hand()
return G.is_on("sniper")or G.is_on("warpgun")
end
function G.forget_the_rifle()
a7=-9999
J=false
return true
end
function G.rifle_is_aimed()
return J
end
function G.rifle_cooldown()
local now=aN()or 0
local left=a7-now
if left<0 then return 0 end
return left
end
function G.body_drawn_at(o)
local jr=o~=nil and o.marioObj or nil
local kQ=jr~=nil and jr.header~=nil and jr.header.gfx or nil
local at=kQ~=nil and kQ.pos or nil
if at~=nil and type(at.x)=="number"and type(at.y)=="number"and type(at.z)=="number"
and(at.x~=0 or at.y~=0 or at.z~=0)then
return at.x,at.y,at.z
end
return o.pos.x,o.pos.y,o.pos.z
end
function G.rifle_target(js,jt,kg,dx,dy,dz)
if type(js)~="number"or type(dx)~="number"then return nil end
local de=nil
local own=gMarioStates[0]
if own~=nil and own.pos~=nil then
de=(own.pos.x-js)*dx+(own.pos.y-jt)*dy
+(own.pos.z-kg)*dz
end
local best,aS=nil,nil
for _,entry in ipairs(OF.util.connected_players())do
local h0=entry.localIndex
if h0~=0 then
local o=gMarioStates[h0]
local live=OF.util.optional("is_player_active",0,o)
if o~=nil and o.pos~=nil and live~=0
and OF.util.in_fight(h0)then
local mI,by,mJ=G.body_drawn_at(o)
local px=mI-js
local py=by-jt
local pz=mJ-kg
local bk=px*dx+py*dy+pz*dz
if bk>0 and bk<=G.SNIPER_REACH
and(de==nil or bk>=de)then
local lT=px-dx*bk
local lU=pz-dz*bk
local off=math.sqrt(lT*lT+lU*lU)
local lV=jt+bk*dy
if off<=(G.MARIO_RADIUS+G.SNIPER_ASSIST)
and lV>=by-10 and lV<=by+170
and(aS==nil or bk<aS)then
best,aS=entry,bk
end
end
end
end
end
if best==nil then return nil end
local wall=OF.util.optional("collision_find_surface_on_ray",nil,
js,jt,kg,dx*aS,dy*aS,dz*aS)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local lW=wall.hitPos.x-js
local lX=wall.hitPos.y-jt
local lY=wall.hitPos.z-kg
local ju=math.sqrt(lW*lW+lX*lX+lY*lY)
if ju<aS-1 then return nil end
end
return best,aS
end
function G.muzzle_of(m,k6,k7,k8)
if m==nil then return k6,k7,k8 end
if OF.util.asks(OF.shooter,"muzzle_tip")then
local lZ,mK,mL=OF.shooter.muzzle_tip(m)
if type(lZ)=="number"then return lZ,mK,mL end
end
if OF.util.asks(OF.shooter,"hand_of")then
local l_,mM,mN=OF.shooter.hand_of(m)
if type(l_)=="number"then return l_,mM,mN end
return k6,k7,k8
end
local k9=OF.util.optional("get_hand_foot_pos_x",nil,m,0)
local la=OF.util.optional("get_hand_foot_pos_y",nil,m,0)
local lb=OF.util.optional("get_hand_foot_pos_z",nil,m,0)
if type(k9)~="number"or type(la)~="number"
or type(lb)~="number"or m.pos==nil
or(k9-m.pos.x)^2+(la-m.pos.y)^2+(lb-m.pos.z)^2>400*400 then
return k6,k7,k8
end
return k9,la,lb
end
function G.shot_reaches(l0,l1,l2,dx,dy,dz,gI)
if type(gI)=="number"and gI>0 then return gI end
local wall=OF.util.optional("collision_find_surface_on_ray",nil,
l0,l1,l2,dx*G.SNIPER_REACH,dy*G.SNIPER_REACH,
dz*G.SNIPER_REACH)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local l3=wall.hitPos.x-l0
local l4=wall.hitPos.y-l1
local l5=wall.hitPos.z-l2
local hj=math.sqrt(l3*l3+l4*l4+l5*l5)
if hj>1 then return hj end
end
return G.SNIPER_REACH
end
function G.fire_the_rifle(m,l6)
if m==nil or m.playerIndex~=0 then return false end
local wait=G.setting("sniper","wait",nil)
if wait==nil then return false end
if G.rifle_cooldown()>0 then return false end
if OF.util.asks(OF.shooter,"rifle_stands_down")
and OF.shooter.rifle_stands_down()then
return false
end
if not OF.util.asks(OF.util,"view_axis")then return false end
local fM,fN,gJ,dx,dy,dz
if OF.util.asks(OF.arms,"aim_axis")then
fM,fN,gJ,dx,dy,dz=OF.arms.aim_axis(m)
else
fM,fN,gJ,dx,dy,dz=OF.util.view_axis()
end
if fM==nil then return false end
if l6==true and OF.util.asks(OF.arms,"scatter")then
dx,dy,dz=OF.arms.scatter(dx,dy,dz,OF.arms.hip_extra("sniper"),0,
math.random(),math.random())
end
local now=OF.util.optional("get_global_timer",0)or 0
a7=now+wait
local gd,eC=G.rifle_target(fM,fN,gJ,dx,dy,dz)
if OF.util.asks(G,"show_a_shot")then
local mO,mP,iS=G.muzzle_of(m,fM,fN,gJ)
local bU=G.shot_reaches(fM,fN,gJ,dx,dy,dz,eC)
local A=OF.arms
local w=(A~=nil and A.INDEX~=nil)and A.INDEX.sniper or nil
G.show_a_shot(mO,mP,iS,
fM+dx*bU,fN+dy*bU,gJ+dz*bU,w~=nil and{w=w,n=1}or nil)
if gd==nil and bU<G.SNIPER_REACH-2 and OF.util.asks(OF.arms,"terrain_impact")then
OF.arms.terrain_impact(fM+dx*bU,fN+dy*bU,gJ+dz*bU,"bullet",nil,dx,dy,dz,3)
end
end
if gd==nil and OF.util.asks(OF.logic,"shot")then
OF.logic.shot(fM,fN,gJ,dx,dy,dz,
G.shot_reaches(fM,fN,gJ,dx,dy,dz,eC))
end
if OF.util.asks(OF.arms,"fx_shot")then OF.arms.fx_shot(0,"rifle")end
if OF.util.asks(OF.camfeel,"recoil")then OF.camfeel.recoil(2.5)end
if OF.util.asks(OF.arms,"play")then OF.arms.play("sniper",nil,1)end
if gd==nil then return true end
local cu=gd.localIndex~=nil and gMarioStates[gd.localIndex]or nil
if type(eC)=="number"and cu~=nil and cu.pos~=nil then
local _,by=G.body_drawn_at(cu)
local lc=cu.marioObj~=nil and cu.marioObj.hitboxHeight or 160
if(fN+dy*eC)-by>(tonumber(lc)or 160)*0.78
and OF.util.asks(OF.arms,"headshot_sound")then
OF.arms.headshot_sound()
end
end
if OF.util.asks(OF.shooter,"put_down")
and OF.shooter.put_down(gd.np.globalIndex)
and OF.util.asks(OF.shooter,"credit_a_kill")then
OF.shooter.credit_a_kill()
end
return true
end
local aG=false
function G.work_the_rifle(m)
if m==nil or m.playerIndex~=0 then return false end
local hk=OF.util.asks(OF.spawner,"gun_ride")and OF.spawner.gun_ride(0)
if hk or not G.gun_in_hand()then
if J then J=false end
if hk then aG=true end
return false
end
local pad=m.controller
if pad==nil then return false end
if OF.util.asks(OF.gamemodes,"is_out")and OF.gamemodes.is_out(0)then
J,aG=false,false
return false
end
J=OF.util.has_flag(pad.buttonDown,L_TRIG)
if J and OF.util.asks(OF.arms,"pair_up")and OF.arms.pair_up()then J=false end
local cv
if OF.util.asks(OF.arms,"fire_held")then
cv=OF.arms.fire_held()
elseif OF.util.asks(OF.input,"aim_held")then
cv=OF.input.aim_held(m,B_BUTTON)
else
cv=OF.util.has_flag(pad.buttonDown,B_BUTTON)
end
if OF.util.asks(OF.shooter,"throw_busy")and OF.shooter.throw_busy()then
J,cv=false,false
end
if OF.util.asks(OF.arms,"owns_trigger")and OF.arms.owns_trigger()then
aG=cv
return OF.arms.trigger(m,J,cv)
end
local iT=cv and not aG
aG=cv
if not iT then return false end
return G.fire_the_rifle(m,not J)
end
do
local ae=4
local fO=900
G.MUZZLE_SLACK=400
local a0=G.SNIPER_REACH+G.MUZZLE_SLACK
local e8=3
local ev,ew,ex=255,236,140
local dA,dB,dC=130,200,255
local b5="shot"
local live={}
local bH={x=0,y=0,z=0}
G.TRACER_MODEL,G.TRACER_SCALE="of_wpn_tracer_geo",0.55
local P={}
local aq=nil
local bI={x=0,y=0,z=0}
local function ab()
return aN()or 0
end
local function ao(c1)
local me=gNetworkPlayers[0]
if me==nil then return false end
if c1==network_global_index_from_local(0)then return true end
local l7=OF.util.local_from_global(c1)
if l7==nil then return false end
local np=gNetworkPlayers[l7]
if np==nil then return false end
return np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex
and(np.currActNum or 0)==(me.currActNum or 0)
end
G.TRACER_PIECES=4
local eD,eE={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.tracer_seen(x,y,z)
local e9=gLakituState~=nil and gLakituState.pos or nil
if e9==nil then return true end
local dx,dy,dz=x-e9.x,y-e9.y,z-e9.z
local ge=OF.util.optional("collision_find_surface_on_ray",nil,e9.x,e9.y,e9.z,dx,dy,dz)
if ge==nil or ge.surface==nil or ge.hitPos==nil then return true end
local l8,l9,ma=ge.hitPos.x-x,ge.hitPos.y-y,ge.hitPos.z-z
return l8*l8+l9*l9+ma*ma<40*40
end
function G.draw_seen_line(a,b,r,g,mQ,kh)
local n=G.TRACER_PIECES
local drawn=0
local fa=G.tracer_seen(a.x,a.y,a.z)
for i=1,n do
local t0,t1=(i-1)/n,i/n
local x1=a.x+(b.x-a.x)*t1
local y1=a.y+(b.y-a.y)*t1
local z1=a.z+(b.z-a.z)*t1
local jv=G.tracer_seen(x1,y1,z1)
if fa and jv then
eD.x,eD.y,eD.z=a.x+(b.x-a.x)*t0,a.y+(b.y-a.y)*t0,a.z+(b.z-a.z)*t0
eE.x,eE.y,eE.z=x1,y1,z1
if OF.util.world_line(eD,eE,e8,r,g,mQ,kh)then drawn=1 end
end
fa=jv
end
return drawn
end
local function b6(mb,mc,md,mf,by,mg)
if type(mb)~="number"or type(mc)~="number"or type(md)~="number"
or type(mf)~="number"or type(by)~="number"
or type(mg)~="number"then
return false
end
local dx,dy,dz=mf-mb,by-mc,mg-md
local length=math.sqrt(dx*dx+dy*dy+dz*dz)
return length>1 and length<=a0
end
G.shot_shape_ok=b6
local function bl(bu,ld,le,lf,lg,by,lh)
if type(bu)~="number"then return false end
if type(ld)~="number"or type(le)~="number"or type(lf)~="number"
or type(lg)~="number"or type(by)~="number"
or type(lh)~="number"then
return false
end
local dx,dy,dz=lg-ld,by-le,lh-lf
local length=math.sqrt(dx*dx+dy*dy+dz*dz)
if not(length>1)then return false end
if not(length<=a0)then return false end
if not ao(bu)then return false end
live[bu]={
x=ld,y=le,z=lf,
ux=dx/length,uy=dy/length,uz=dz/length,
length=length,at=ab(),
}
if length<G.SNIPER_REACH-2 and OF.util.asks(OF.arms,"fx_impact")then
OF.arms.fx_impact(lg,by,lh)
end
return true
end
G.tracerDrawn=0
function G.tracer_lines()
return G.tracerDrawn
end
local c2=12
local dD=14
local fc=5
local a8=-9999
function G.mark_a_hit()
a8=ab()
return true
end
function G.hit_marked()
if a8<=-9999 then return false end
return(ab()-a8)<c2
end
function G.forget_the_tracers()
for key in pairs(live)do live[key]=nil end
for key in pairs(P)do P[key]=nil end
a8=-9999
G.tracerDrawn=0
return true
end
function G.show_a_shot(ki,kj,kk,kl,by,km,bn)
local mine=network_global_index_from_local(0)
local kn=type(bn)=="table"and type(bn.w)=="number"
and OF.util.asks(OF.arms,"flies")and OF.arms.flies(bn.w)
local kept=kn or bl(mine,ki,kj,kk,kl,by,km)
if not kept then return false end
if type(bn)=="table"and OF.util.asks(OF.spray,"paint_splat")then
OF.spray.paint_splat(mine,bn.w,ki,kj,kk,kl,by,km)
end
if OF.util.asks(OF.shooter,"view_kick")then OF.shooter.view_kick()end
local w,n=nil,nil
if type(bn)=="table"then w,n=bn.w,bn.n end
if OF.util.is_host()then
G.pass_a_shot_on(0,mine,ki,kj,kk,kl,by,km,w,n)
else
OF.util.send_to_host({ofp=b5,
t=G.pack_a_shot(ki,kj,kk,kl,by,km,w,n)},true)
end
return true
end
local eg,eh=2,1<<17
function G.pack_a_shot(mR,mS,mT,mU,by,mV,w,n)
local t=OF.traffic
local parts={}
for _,v in ipairs({mR,mS,mT,mU,by,mV})do
parts[#parts+1]=t.b64_put(v,3,eg,eh)
end
parts[#parts+1]=t.b64_put(type(w)=="number"and(w+1)or 0,1)
parts[#parts+1]=t.b64_put(type(n)=="number"and(n+1)or 0,1)
return table.concat(parts)
end
function G.unpack_a_shot(text)
local t=OF.traffic
if t==nil or type(text)~="string"or#text~=20 then return nil end
local v={}
for i=1,6 do
v[i]=t.b64_get(text,(i-1)*3+1,3,eg,eh)
if v[i]==nil then return nil end
end
local w,n=t.b64_get(text,19,1),t.b64_get(text,20,1)
if w==nil or n==nil then return nil end
return v[1],v[2],v[3],v[4],v[5],v[6],
w>0 and(w-1)or nil,n>0 and(n-1)or nil
end
G.TRACER_PER_SECOND=30
G.tracerBudget=G.tracerBudget or{}
function G.tracer_budget(c3)
local now=OF.util.optional("get_global_timer",0)or 0
local b=G.tracerBudget[c3]
if b==nil or now-b.at>=30 or now<b.at then
b=b or{}
b.at,b.n=now,0
G.tracerBudget[c3]=b
end
b.n=b.n+1
return b.n<=G.TRACER_PER_SECOND
end
function G.pass_a_shot_on(fd,fP,mW,mX,mY,mZ,by,m_,w,n)
if not OF.util.is_host()then return false end
if OF.util.asks(OF.traffic,"queue_tracer")then
return OF.traffic.queue_tracer(fd,fP,mW,mX,mY,mZ,by,m_,w,n)
end
return false
end
function G.take_a_shot(O,ko,kp,kq,kr,by,ks,w,n)
if type(O)~="number"then return false end
if O==network_global_index_from_local(0)then return false end
if type(w)=="number"and OF.util.asks(OF.arms,"flies")and OF.arms.flies(w)then
if not ao(O)then return false end
OF.arms.fly_picture(O,w,ko,kp,kq,kr,by,ks)
G.hear_a_shot(O,w,n)
return true
end
if not bl(O,ko,kp,kq,kr,by,ks)then return false end
G.hear_a_shot(O,w,n)
if OF.util.asks(OF.spray,"paint_splat")then
OF.spray.paint_splat(O,w,ko,kp,kq,kr,by,ks)
end
if type(w)=="number"and OF.util.asks(OF.arms,"wonder_heard")then
OF.arms.wonder_heard(w,ko,kp,kq,kr,by,ks)
end
return true
end
function G.hear_a_shot(av,w,n)
if type(av)~="number"then return end
if av==network_global_index_from_local(0)then return end
if not ao(av)then return end
if type(w)=="number"and OF.util.asks(OF.arms,"heard_shots")
and OF.arms.heard_shots(av,w,n)then
return
end
local li=OF.util.local_from_global(av)
if li==nil then return end
local m=gMarioStates[li]
if m==nil or m.marioObj==nil then return end
play_sound(SOUND_OBJ_SNUFIT_SHOOT,
m.marioObj.header.gfx.cameraToObject)
if li~=0 and OF.util.asks(OF.arms,"fx_shot")then OF.arms.fx_shot(li,"rifle")end
if li~=0 and OF.util.asks(OF.wpnanim,"kick")then OF.wpnanim.kick(li,"rifle")end
end
local function hl(data)
if data==nil or data.ofp~=b5 then return end
local h1,iU,iV,iW,by,iX,w,n
if type(data.t)=="string"then
h1,iU,iV,iW,by,iX,w,n=G.unpack_a_shot(data.t)
if h1==nil then return end
else
h1,iU,iV,iW,by,iX=data.ax,data.ay,data.az,data.bx,data.by,data.bz
w,n=tonumber(data.w),tonumber(data.n)
end
if OF.util.is_host()then
if not OF.util.asks(OF.pass,"owner")then return end
local aw=OF.pass.owner(data.pk)
if aw==nil then return end
if not b6(h1,iU,iV,iW,by,iX)then return end
if not G.tracer_budget(aw)then return end
G.take_a_shot(aw,h1,iU,iV,iW,by,iX,w,n)
G.pass_a_shot_on(OF.util.local_from_global(aw),aw,
h1,iU,iV,iW,by,iX,w,n)
return
end
if not OF.util.from_host_effect(data)then return end
G.take_a_shot(data.gi,h1,iU,iV,iW,by,iX,w,n)
end
hook_event(HOOK_ON_PACKET_RECEIVE,hl,{group="FREE",lend="of_cheats.lua"})
G.FPS_MUZZLE_CLEAR=0.6
G.FPS_ADS_PAST=2.6
function G.fps_ads_clear(m1,m2,m3,m4,m5,m6)
local share=OF.util.asks(OF.wpnanim,"ads_share")and OF.wpnanim.ads_share()or 0
if share<=0.001 then return 0 end
local mh,m7,m8,mi,mj,mk=OF.util.view_axis()
if mh==nil then return 0 end
local iA=(m1-mh)*mi+(m2-m7)*mj+(m3-m8)*mk
local iB=m4*mi+m5*mj+m6*mk
if iA<=0 or iB<=0.2 then return 0 end
return share*(G.FPS_ADS_PAST-1)*iA/iB
end
local function d2()
G.tracerDrawn=0
if OF.util.menu_has_screen()then return end
if not OF.util.asks(OF.util,"world_line")then return end
local mine=gMarioStates[0]
if mine==nil or mine.pos==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local now=ab()
local drawn=0
for bw,jw in pairs(live)do
local iC=now-jw.at
if iC<0 or iC>=ae then
live[bw]=nil
else
local ml,mm,mn,mo,mp,mq,length=G.tracer_path(bw,jw)
local gK=length*(iC+1)/ae
local fe=gK-fO
if fe<0 then fe=0 end
bH.x=ml+mo*fe
bH.y=mm+mp*fe
bH.z=mn+mq*fe
bI.x=ml+mo*gK
bI.y=mm+mp*gK
bI.z=mn+mq*gK
if G.tracer_model()==nil then
drawn=drawn+G.tracer_stroke(bw,iC,mine)
end
end
end
G.tracerDrawn=drawn+G.tracerFlying
end
function G.tracer_path(fQ,ap)
local ms,mt,mu,ux,uy,uz,length=ap.x,ap.y,ap.z,
ap.ux,ap.uy,ap.uz,ap.length
if fQ==network_global_index_from_local(0)
and OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()
and OF.util.asks(OF.shooter,"fps_tip_world")then
local tx,ty,tz=OF.shooter.fps_tip_world()
if tx~=nil then
local m9=ap.x+ap.ux*ap.length
local na=ap.y+ap.uy*ap.length
local nb=ap.z+ap.uz*ap.length
local vx,vy,vz=m9-tx,na-ty,nb-tz
local vl=math.sqrt(vx*vx+vy*vy+vz*vz)
if vl>1 then
local clear=G.FPS_MUZZLE_CLEAR
ux,uy,uz=vx/vl,vy/vl,vz/vl
clear=clear+G.fps_ads_clear(tx,ty,tz,ux,uy,uz)
ms,mt,mu=tx+ux*clear,ty+uy*clear,tz+uz*clear
length=vl-clear
end
end
end
return ms,mt,mu,ux,uy,uz,length
end
function G.tracer_stroke(fR,mv,mine)
local drawn=0
local dx=bH.x-mine.pos.x
local dz=bH.z-mine.pos.z
local near=dx*dx+dz*dz
dx=bI.x-mine.pos.x
dz=bI.z-mine.pos.z
local kR=dx*dx+dz*dz
if kR<near then near=kR end
if near<=a0*a0 then
local own=fR==network_global_index_from_local(0)
local r,g,b=dA,dB,
dC
if own then
r,g,b=ev,ew,ex
end
local kt=math.floor(255-150*(mv/ae))
drawn=drawn+G.draw_seen_line(bH,bI,r,g,b,kt)
end
return drawn
end
function G.tracer_model_forget()aq=nil end
function G.tracer_model()
if aq==nil then
aq=false
local got=OF.util.optional("smlua_model_util_get_id",nil,G.TRACER_MODEL)
if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then aq=got end
end
return aq or nil
end
G.tracerFlying=0
function G.step_tracer_rounds()
local id=G.tracer_model()
local now=ab()
local n=0
for aL,gL in pairs(live)do
local jx=now-gL.at
local o=P[aL]
if id~=nil and jx>=0 and jx<ae then
local nc,nd,ne,ku,mw,kv,length=G.tracer_path(aL,gL)
local h2=length*(jx+1)/ae
local x,y,z=nc+ku*h2,nd+mw*h2,ne+kv*h2
if not OF.util.owns(o)then
o=OF.util.asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync(id_bhvStaticObject,id,x,y,z,function(b)
OF.util.optional("obj_scale",nil,b,G.TRACER_SCALE)
end)or nil
P[aL]=o
end
if o~=nil and not gL.tracked and OF.util.asks(OF.replay,"track")then
gL.tracked=true
OF.replay.track(o,id,true)
end
if o~=nil then
local h=math.sqrt(ku*ku+kv*kv)
local yaw=math.floor(math.atan(ku,kv)*0x8000/math.pi)
local iD=math.floor(-math.atan(mw,math.max(h,0.001))*0x8000/math.pi)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,iD,0
local g=o.header~=nil and o.header.gfx or nil
if g~=nil and g.pos~=nil then
g.pos.x,g.pos.y,g.pos.z=x,y,z
if g.angle~=nil then g.angle.x,g.angle.y,g.angle.z=iD,yaw,0 end
end
n=n+1
end
elseif o~=nil then
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
P[aL]=nil
end
end
for c4,o in pairs(P)do
if live[c4]==nil then
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
P[c4]=nil
end
end
G.tracerFlying=n
return n
end
hook_event(HOOK_UPDATE,G.step_tracer_rounds,{group="FREE",lend="of_cheats.lua"})
local function d3()
if not G.hit_marked()then return end
if OF.util.asks(OF.arms,"on")and OF.arms.on()then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local lj=djui_hud_get_screen_width()/2
local lk=djui_hud_get_screen_height()/2
local mx=ab()-a8
local kw=math.floor(255-200*(mx/c2))
djui_hud_set_color(255,255,255,OF.util.byte(kw))
for _,turn in ipairs({{1,1},{1,-1},{-1,1},{-1,-1}})do
local iE=lj+turn[1]*fc
local iF=lk+turn[2]*fc
djui_hud_render_line(iE,iF,
iE+turn[1]*dD,iF+turn[2]*dD,2)
end
djui_hud_set_rotation(0,0,0)
end
local function bV()
d2()
d3()
end
G.hud_shot_feedback=bV
hook_event(HOOK_ON_LEVEL_INIT,G.forget_the_tracers,{group="FREE",lend="of_cheats.lua"})
end
function G.blow_up_around(m,count,cw)
if m==nil then return false end
if count==nil then
count=G.setting("blast","count",1)
cw=G.setting("blast","spread",0)
end
if cw==nil then cw=0 end
local made=0
for index=0,count-1 do
local iG=index*2*math.pi/count
local blast=OF.util.optional("spawn_non_sync_object",nil,
id_bhvExplosion,E_MODEL_EXPLOSION,
m.pos.x+math.sin(iG)*cw,
m.pos.y+60,
m.pos.z+math.cos(iG)*cw,
nil)
if blast~=nil then
blast.oBehParams2ndByte=G.blast_stamp(m.playerIndex or 0)
made=made+1
end
end
return made>0
end
function G.own_blast_stands_down(m,kS,ff)
if m==nil or m.playerIndex~=0 then return end
if ff~=INTERACT_DAMAGE then return end
if kS==nil then return end
if G.blast_seat_of(kS)~=(m.playerIndex or 0)then return end
return false
end
OF.add_interact("of_cheats.lua",function(m,kT,cx)
G.star_to_the_wire(m,kT,cx)
return G.own_blast_stands_down(m,kT,cx)
end,{group="FREE"})
local function gM(o)
local worth=o~=nil and o.oDamageOrCoinValue or 1
if type(worth)~="number"or worth<1 then return 1 end
if worth>5 then return 5 end
return math.floor(worth)
end
hook_event(HOOK_ON_INTERACT,function(m,o,fg)
if m==nil or m.playerIndex~=0 then return end
if fg~=INTERACT_COIN then return end
local worth=gM(o)
if G.is_on("coinsize")then
local per=G.setting("coinsize","per",1.0)
local low=G.setting("coinsize","low",0.15)
local high=G.setting("coinsize","high",3.0)
local gN=G.coinScale or 1.0
for _=1,worth do gN=gN*per end
G.coinScale=OF.util.clamp(gN,low,high)
G.apply_scale()
end
if G.is_on("coininvinc")then
local per=G.setting("coininvinc","per",nil)
local frames=per~=nil and(per*worth)
or G.setting("coininvinc","frames",30)
if(m.invincTimer or 0)<frames then m.invincTimer=frames end
end
if G.is_on("coinheal")then
local add
if G.setting("coinheal","full",false)then
add=math.floor(math.max(0x880-(tonumber(m.health)or 0),0)/0x40)
else
add=G.setting("coinheal","per",4)*worth
end
if add>0 then
m.healCounter=math.min(255,(m.healCounter or 0)+add)
end
end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_ON_INTERACT,function(m,o,fh)
if m==nil or m.playerIndex~=0 then return end
local hm=G.setting("coinsize","hit",nil)
if hm~=nil then
local now=tonumber(m.hurtCounter)or 0
local ll=now-(tonumber(G.sizeMark)or now)
G.sizeMark=now
local hn=math.floor(ll/4)
if hn>0 then
local gO=G.coinScale or 1.0
for _=1,hn do gO=gO*hm end
G.coinScale=OF.util.clamp(gO,
G.setting("coinsize","low",0.15),
G.setting("coinsize","high",3.0))
G.apply_scale()
end
end
local gf=OF.util.asks(OF.enemies,"hit_keep")and OF.enemies.hit_keep()or nil
if gf~=nil then
local now=tonumber(m.hurtCounter)or 0
local mark=tonumber(G.hurtMark)or now
local jy=now-mark
if jy>0 then
local keep=gf
local back=math.floor(jy*(1-keep))
if back>0 then m.hurtCounter=math.max(0,now-back)end
end
G.hurtMark=tonumber(m.hurtCounter)or 0
end
if not fK(o,fh)then return end
if G.is_on("stompchain")then
G.stompChain=(tonumber(G.stompChain)or 0)+1
local add=G.setting("stompchain","add",12)
local jz=math.min(cO+add*(G.stompChain-1),
dX)
if(m.vel.y or 0)<jz then m.vel.y=jz end
local jA=G.setting("stompchain","heal",nil)
if jA~=nil and G.stompChain>1 then
G.owe_a_wedge(jA)
end
end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_ON_ATTACK_OBJECT,function(m,o)
if m==nil or m.playerIndex~=0 then return end
if not G.is_on("regen")then return end
G.owe_a_wedge(G.setting("regen","beat",nil))
end,{group="FREE",lend="of_cheats.lua"})
local d4=30
hook_event(HOOK_ON_INTERACT,function(m,o,fi)
if m==nil or m.playerIndex~=0 then return end
if fi~=INTERACT_PLAYER then return end
if not G.is_on("regen")then return end
local kU=G.setting("regen","touch",nil)
if kU==nil then return end
if(G.touchWait or 0)>0 then return end
G.touchWait=d4
G.owe_a_wedge(kU)
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_ON_ATTACK_OBJECT,function(m,o)
if m==nil or m.playerIndex~=0 then return end
if o==nil or o.oPosX==nil then return end
if not G.is_on("enemycoins")then return end
local bhv,model=id_bhvSingleCoinGetsSpawned,E_MODEL_YELLOW_COIN
if type(bhv)~="number"or type(model)~="number"then return end
local lm=G.setting("enemycoins","coins",1)
for _=1,lm do
OF.slots.spawn_non_sync(
bhv,model,o.oPosX,o.oPosY+60,o.oPosZ,nil)
end
end,{group="FREE",lend="of_cheats.lua"})
local cQ={
[ACT_WATER_IDLE]=true,
[ACT_HOLD_WATER_IDLE]=true,
[ACT_WATER_ACTION_END]=true,
[ACT_HOLD_WATER_ACTION_END]=true,
}
local function dE(m)
if not OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(m.action,ACT_FLAG_MOVING)then return true end
return cQ[m.action]==true
end
local function dF(m,h3,lB)
if m==nil or m.playerIndex~=0 then return nil end
if h3~=STEP_TYPE_WATER then return nil end
if m.vel==nil or m.faceAngle==nil then return nil end
if not G.is_on("fins")then return nil end
if OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("quick")then
return nil
end
if not dE(m)then return nil end
local speed=m.forwardVel or 0
if speed<=1 or speed>dj then return nil end
local ln=G.setting("fins","swim",hO)
local scale=ln/dj
if scale<=1 then return nil end
local climb=speed*sins(m.faceAngle.x)
m.vel.x=m.vel.x*scale
m.vel.z=m.vel.z*scale
m.vel.y=m.vel.y+climb*(scale-1)
return nil
end
hook_event(HOOK_BEFORE_PHYS_STEP,dF,{group="FREE",lend="of_cheats.lua"})
function G.eject_step(m,fj)
if m==nil or m.playerIndex~=0 then return end
if fj~=nil and fj~=STEP_TYPE_AIR then return end
if not G.ejecting then return end
if not G.eject_flight(m.action)then return end
if m.vel==nil then return end
if G.ejectLiftOwed then
G.ejectLiftOwed=false
m.vel.y=m.vel.y*G.eject_lift()
end
local gP=G.eject_boost()
if gP==1.0 then return end
m.vel.x=m.vel.x*gP
m.vel.z=m.vel.z*gP
end
function G.eject_lift()
local fk=OF.warp
if fk~=nil and type(fk.exit_lift)=="function"then return 1.0 end
if fk==nil or type(fk.land_height_factor)~="function"then return 1.0 end
local my=tonumber(fk.land_height_factor())or 1.0
if my<=0 then return 1.0 end
return math.sqrt(my)
end
hook_event(HOOK_BEFORE_PHYS_STEP,G.eject_step,{group="FREE",lend="of_cheats.lua"})
G.GOD_INVINC=2
G.QUIET_VERIFY=false
G.quietWrong=0
do
local bo={}
function G.handout_keys()
if not G.round_holds()and(next(G.active)~=nil or G.room_any())then
return nil
end
for k in pairs(bo)do bo[k]=nil end
local pu=OF.powerups
if pu~=nil and type(pu.worn)=="table"and next(pu.worn)~=nil then
local fl=type(pu.GRANTS)=="table"and pu.GRANTS or nil
for _,lo in pairs(pu.worn)do
local gQ=fl~=nil and fl[lo]or nil
if gQ==nil or gQ.cheat==nil then
if fl==nil then return nil end
else
bo[gQ.cheat]=true
end
end
end
local modes=OF.gamemodes
if OF.util.asks(modes,"current")then
local mode=modes.current()
if mode~=nil then
if type(mode.cheatsGiven)=="table"then
for k in pairs(mode.cheatsGiven)do bo[k]=true end
end
for k in pairs(G.ALL_ROUNDS)do bo[k]=true end
bo.fins=true
end
end
local run=OF.speedrun
if run~=nil and type(run.GRANTS)=="table"then
for k in pairs(run.GRANTS)do bo[k]=true end
end
return bo
end
end
local function fm(m)
if m==nil or m.playerIndex~=0 then return G.update_mario_body(m)end
local keys=G.handout_keys()
if keys~=nil and G.QUIET_VERIFY then
G.quietNow=keys
local jB={}
for _,entry in ipairs(G.LIST)do jB[entry.key]=(G.in_force(entry.key))end
G.quietNow=nil
for _,entry in ipairs(G.LIST)do
if(G.in_force(entry.key))~=jB[entry.key]then
G.quietWrong=G.quietWrong+1
keys=nil
end
end
end
G.quietNow=keys
local ok,why=pcall(G.update_mario_body,m)
G.quietNow=nil
if not ok then error(why,0)end
end
function G.hold_lives(m)
if m==nil or type(m.numLives)~="number"then return end
if G.is_on("infinitelives")then
if G.livesFound==nil then G.livesFound=m.numLives end
if m.numLives<99 then m.numLives=99 end
G.livesHeld=m.numLives
elseif G.livesFound~=nil then
if m.numLives==G.livesHeld then m.numLives=G.livesFound end
G.livesFound,G.livesHeld=nil,nil
end
end
function G.update_mario_body(m)
G.draw_scale(m)
G.watch_the_swing(m)
G.apply_flier(m)
G.apply_invisible(m)
if m.playerIndex~=0 then return end
G.capBeforeStar=m.capTimer
G.work_the_rifle(m)
local kept=G.ejectKept
if G.ejecting and kept~=nil then
if type(kept.health)=="number"then m.health=kept.health end
if type(kept.lives)=="number"and(m.numLives or 0)<kept.lives then
m.numLives=kept.lives
end
end
if G.ejecting and not G.eject_flight(m.action)then
G.ejecting=false
G.ejectKept=nil
end
if G.is_on("moonjump")and not G.moonjump_stands_down()then
if OF.util.has_flag(m.controller.buttonDown,G.MOONJUMP_BUTTON)
and m.pos.y>m.floorHeight+a5 then
if m.vel.y<30 then m.vel.y=30 end
G.moon_out_of_bonk(m)
end
end
local kV=G.hover_on_a()
if(G.is_on("hover")or kV)and not G.is_on("noclip")then
local holding=(G.is_on("hover")
and OF.util.has_flag(m.controller.buttonDown,
G.HOVER_BUTTON))
or(kV and OF.util.has_flag(m.controller.buttonDown,A_BUTTON))
if G.hover_tick(m,holding)then
m.vel.y=0
local fo=G.hoverPeak
if fo==nil or m.peakHeight>fo then fo=m.peakHeight end
G.hoverPeak=fo
m.peakHeight=fo
if ACT_GROUND_POUND~=nil and m.action==ACT_GROUND_POUND then
set_mario_action(m,ACT_FREEFALL,0)
end
end
end
if not G.is_on("noclip")then
local floor=G.air_hold_floor(m,
OF.util.has_flag(m.controller.buttonDown,A_BUTTON))
if floor~=nil and m.vel.y<floor then m.vel.y=floor end
end
if G.is_on("float")and not G.is_on("noclip")then
local floor=G.setting("float","fall",-30.0)
if OF.util.has_flag(m.action,ACT_FLAG_AIR)and m.vel.y<floor then
m.vel.y=floor
end
end
if G.is_on("grip")then
local h4=G.gripFrames or 0
local ho=ah[m.action]==true
and(m.action==ACT_AIR_HIT_WALL or h4>0)
if m.wall~=nil or ho then
G.gripFrames=N.gripHold
if ho and G.wasAction~=m.action
and G.wasYaw~=nil and m.faceAngle~=nil then
m.faceAngle.y=G.wasYaw
if(m.forwardVel or 0)<0 then m.forwardVel=0 end
end
elseif h4>0 then
G.gripFrames=h4-1
end
if(G.gripFrames or 0)>0 and m.pos.y>m.floorHeight+20 then
local iH=G.slide_arg()
if ah[m.action]==true
or(iH~=0 and m.action==ACT_FREEFALL and m.actionArg==0
and(m.vel.y or 0)<=0)then
set_mario_action(m,ACT_FREEFALL,iH)
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
if m.faceAngle~=nil then
m.faceAngle.y=((m.faceAngle.y+0x10000)%0x10000)-0x8000
end
set_mario_action(m,ACT_WALL_KICK_AIR,0)
G.gripFrames=0
else
local jC=G.setting("grip","rise",-N.gripSlide)
if m.vel.y<jC then m.vel.y=jC end
end
end
elseif(G.gripFrames or 0)>0 then
G.gripFrames=0
end
if(G.gripFrames or 0)<=0 and m.action==ACT_FREEFALL
and m.actionArg~=0 and m.actionArg==G.slide_arg()then
set_mario_action(m,ACT_FREEFALL,0)
end
G.pull_coins(m)
G.pull_stars(m)
G.catch_them(m)
if G.is_on("capkeep")and m.capTimer>0 then
m.capTimer=fG
end
if G.is_on("capstay")
and OF.util.optional("does_mario_have_normal_cap_on_head",1,m)==0
and not OF.util.has_flag(m.flags,MARIO_WING_CAP)
and not OF.util.has_flag(m.flags,MARIO_METAL_CAP)
and not OF.util.has_flag(m.flags,MARIO_VANISH_CAP)then
m.flags=f9(f9(m.flags,MARIO_NORMAL_CAP),MARIO_CAP_ON_HEAD)
m.cap=ch(ch(ch(m.cap,
SAVE_FLAG_CAP_ON_KLEPTO),SAVE_FLAG_CAP_ON_UKIKI),
SAVE_FLAG_CAP_ON_MR_BLIZZARD)
end
local cy=nil
if OF.util.asks(OF.modifiers,"quick_speed")then
cy=OF.modifiers.quick_speed(m)
end
local ay=cy
if ay~=nil and ay>1
and OF.util.optional("analog_stick_held_back",0,m)~=0 then
ay=nil
end
local gg=false
if ay~=nil then
local want=math.min(m.intendedMag or 0,aB)*ay
local top=g5
if OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("quick")then
top=dW
end
if want>top then want=top end
if ay<1 then
if m.forwardVel>want then m.forwardVel=want end
elseif m.forwardVel>1 then
gg=OF.util.speed_up(m,math.min(m.forwardVel*ay,want))
end
end
local ei=aN()
if cy~=nil and not gg
and not OF.util.has_flag(m.action,ACT_FLAG_AIR)
and not OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)
and ei~=nil and G.wasVelFrame==ei
and G.wasVel~=nil and m.forwardVel>0
and G.wasVel>m.forwardVel
and G.wasVel>aB then
local lp=G.wasVel-m.forwardVel
local iI=lp*(cy*cy-1)
if m.forwardVel-iI<0 then
m.forwardVel=0
else
m.forwardVel=m.forwardVel-iI
end
end
if G.is_on("stroke")
and OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)
and m.faceAngle~=nil and m.angleVel~=nil
and m.controller~=nil then
m.faceAngle.y=m.intendedYaw
m.angleVel.y=0
local cz=-252*(m.controller.stickY or 0)
if cz>=0 then
m.faceAngle.x=math.floor(cz)
else
m.faceAngle.x=-math.floor(-cz)
end
end
local jD=not OF.util.has_flag(m.action,ACT_FLAG_AIR)
and not OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)
if G.is_on("revup")and jD
and(m.intendedMag or 0)>8 then
OF.util.speed_up(m,math.min(m.intendedMag or 0,aB),true)
end
if G.is_on("nowarp")
and(m.skipWarpInteractionsTimer or 0)<bD then
m.skipWarpInteractionsTimer=bD
end
if G.is_on("turn")and m.faceAngle~=nil
and(m.action==ACT_WALKING or m.action==ACT_HOLD_WALKING)then
local dG=G.setting("turn","swing",nil)
if dG==nil then
m.faceAngle.y=m.intendedYaw
else
local hp=ec(m.intendedYaw,m.faceAngle.y)
if hp>dG then hp=dG elseif hp<-dG then hp=-dG end
m.faceAngle.y=((m.faceAngle.y+hp+0x8000)%0x10000)-0x8000
end
end
if G.is_on("airsteer")and m.faceAngle~=nil
and not G.is_on("noclip")
and not G.wall_kick_holds(m.action)
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
and(m.intendedMag or 0)>8 then
local turn=G.setting("airsteer","turn",nil)
if turn==nil then
m.faceAngle.y=m.intendedYaw
else
local hq=ec(m.intendedYaw,m.faceAngle.y)
if hq>turn then hq=turn elseif hq<-turn then hq=-turn end
m.faceAngle.y=((m.faceAngle.y+hq+0x8000)%0x10000)-0x8000
end
end
if G.is_on("heavy")and not G.is_on("noclip")
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
local lq=G.setting("heavy","pull",2.0)
m.vel.y=math.max(m.vel.y-lq,-75.0)
end
do
local cM=ah[m.action]==true
local gh=cM and G.wasBonk~=true
G.wasBonk=cM
if not cM then
G.bonkSpeed=nil
elseif gh then
local stamp=aN()
if G.wasVelFrame~=nil and G.wasVelFrame==stamp then
G.bonkSpeed=math.abs(tonumber(G.wasVel)or 0)
else
G.bonkSpeed=nil
end
end
if cM and G.bonkSpeed~=nil and G.is_on("wallbounce")
and not G.is_on("noclip")then
local keep=G.setting("wallbounce","keep",1.0)
m.forwardVel=G.bonkSpeed*keep
if gh then
local h5=G.setting("wallbounce","lift",0)
if h5>0 and m.vel.y<h5 then m.vel.y=h5 end
end
local climb=G.setting("wallbounce","climb",nil)
if climb~=nil then m.vel.y=(m.vel.y or 0)+climb end
end
end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
G.stompChain=nil
end
if G.is_on("sand")and(m.quicksandDepth or 0)>0 then
m.quicksandDepth=0
end
local gi=m.action==ACT_LONG_JUMP_LAND
if G.is_on("blj")and gi then
if G.bljHeld==nil then
G.bljHeld=math.min(G.bljCarried or 0,m.forwardVel)
end
if m.forwardVel<G.bljHeld then G.bljHeld=m.forwardVel end
if G.bljHeld>=0 then
G.bljHeld=nil
G.bljCarried=nil
else
m.forwardVel=math.max(G.bljHeld,eb)
if OF.util.has_flag(m.controller.buttonDown,A_BUTTON)
and m.forwardVel>eb then
set_mario_action(m,ACT_LONG_JUMP,0)
G.bljHeld=nil
end
end
elseif not gi then
G.bljHeld=nil
end
local gR=nil
if OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("lowgrav")then
gR=OF.modifiers.setting("lowgrav","fall",0.72)
elseif G.is_on("lowgrav")then
gR=G.setting("lowgrav","fall",0.72)
end
if gR~=nil then
if m.vel.y<0 then m.vel.y=m.vel.y*gR end
end
if(G.wasSquish or 0)==0 and(m.squishTimer or 0)~=0 then
local jE=OF.util.asks(OF.powerups,"is_their_flatten")
and OF.powerups.is_their_flatten(m.squishTimer)
G.squishIsTheirs=jE==true
elseif(m.squishTimer or 0)==0 then
G.squishIsTheirs=false
end
if G.is_on("nosquish")and G.squishIsTheirs~=true then
if(m.squishTimer or 0)~=0 then m.squishTimer=0 end
if(m.bounceSquishTimer or 0)~=0 then m.bounceSquishTimer=0 end
end
if G.is_on("springs")and cj[m.action]==true
and G.wasAction~=m.action and m.vel.y>0 then
m.vel.y=math.min(m.vel.y*G.setting("springs","lift",fI),
G.setting("springs","cap",gq))
end
local group=OF.util.action_group(m.action)
local hr=G.wasAir==true
and not OF.util.has_flag(m.action,ACT_FLAG_AIR)
and(group==OF.util.action_group(ACT_GROUP_MOVING)
or group==OF.util.action_group(ACT_GROUP_STATIONARY))
local fS=G.setting("bouncy","floor",eH)
if G.is_on("bouncy")and hr
and(G.wasFall or 0)<-fS then
local up=math.min(-(G.wasFall)*G.setting("bouncy","keep",fH),
G.setting("bouncy","cap",gp))
set_mario_action(m,ACT_JUMP,0)
m.vel.y=up
if MARIO_UNKNOWN_08~=nil and type(m.flags)=="number"then
m.flags=m.flags&~MARIO_UNKNOWN_08
end
end
if not OF.util.has_flag(m.action,ACT_FLAG_AIR)then
G.airJumps=0
elseif G.is_on("airjump")
and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)
and(G.setting("airjump","endless",false)==true
or(G.airJumps or 0)<G.setting("airjump","jumps",1))
and G.wasAction==m.action then
G.airJumps=(G.airJumps or 0)+1
if m.heldObj~=nil
and OF.util.has_flag(m.heldObj.oInteractionSubtype or 0,
INT_SUBTYPE_GRABS_MARIO)then
OF.util.optional("mario_drop_held_object",nil,m)
set_mario_action(m,ACT_JUMP,0)
else
set_mario_action(m,m.heldObj~=nil and ACT_HOLD_JUMP or ACT_JUMP,0)
end
G.spentA=true
end
if G.is_on("poundcut")and m.action==ACT_GROUND_POUND
and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
local jF=OF.moves~=nil and OF.moves.ARG~=nil and OF.moves.ARG.launch or 0
set_mario_action(m,ACT_JUMP,jF)
G.spentA=true
end
if G.is_on("twirl")and not G.spentA
and OF.util.has_flag(m.action,ACT_FLAG_AIR)
and m.action~=ACT_TWIRLING
and m.vel.y<0
and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)
and G.wasAction==m.action then
set_mario_action(m,ACT_TWIRLING,0)
G.spentA=true
end
if G.is_on("triples")and m.action==ACT_JUMP
and G.wasAction~=m.action
and G.wasAir~=true
and not(OF.util.asks(OF.rules,"denied_move")
and OF.rules.denied_move(m,ACT_TRIPLE_JUMP)~=nil)then
set_mario_action(m,ACT_TRIPLE_JUMP,0)
end
if G.is_on("ledgeup")
and(m.action==ACT_LEDGE_CLIMB_SLOW_1
or m.action==ACT_LEDGE_CLIMB_SLOW_2)then
set_mario_action(m,ACT_LEDGE_CLIMB_FAST,0)
end
if(G.is_on("still")or(m.playerIndex==0 and OF.util.asks(OF.palace,"here")and OF.palace.here()))
and(m.action==ACT_START_SLEEPING or m.action==ACT_SLEEPING
or m.action==ACT_WAKING_UP)then
set_mario_action(m,ACT_IDLE,0)
end
if G.is_on("nokb")and al[m.action]==true then
if OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)then
set_mario_action(m,ACT_WATER_IDLE,0)
elseif OF.util.has_flag(m.action,ACT_FLAG_AIR)then
set_mario_action(m,ACT_FREEFALL,0)
else
set_mario_action(m,ACT_IDLE,0)
end
end
if G.is_on("nofall")
or(OF.util.asks(OF.modifiers,"softland_clears_the_fall")
and OF.modifiers.softland_clears_the_fall())then
m.peakHeight=m.pos.y
end
if G.god_on()then
m.invincTimer=G.GOD_INVINC
m.hurtCounter=0
if m.health<0x880 then m.health=0x880 end
m.peakHeight=m.pos.y
end
G.hold_lives(m)
if(G.is_on("drysuit")
or G.setting("gasmask","water",false)==true)
and OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)
and not OF.util.has_flag(m.input,INPUT_IN_POISON_GAS)
and(G.wasHurt or 0)==0
and G.wasHealth~=nil and m.health<G.wasHealth then
m.health=G.wasHealth
end
if G.is_on("gasmask")
and OF.util.has_flag(m.input,INPUT_IN_POISON_GAS)
and(G.wasHurt or 0)==0
and G.wasHealth~=nil and m.health<G.wasHealth then
m.health=G.wasHealth
end
if G.is_on("secondchance")and G.chanceSpent~=true
and m.health<ci then
G.chanceSpent=true
m.health=aK
m.hurtCounter=0
if m.invincTimer<60 then m.invincTimer=60 end
OF.notify.show("Second chance used - that is the one for this level",
"warn",4)
end
if(G.touchWait or 0)>0 then
G.touchWait=G.touchWait-1
if G.touchWait<=0 then G.touchWait=nil end
end
if G.is_on("regen")and m.health>=ci and m.health<aK
and(m.hurtCounter or 0)==0 and(m.healCounter or 0)==0 then
G.regenWait=(G.regenWait or 0)+1
if G.regenWait>=G.setting("regen","every",30)then
G.regenWait=0
G.owe_a_wedge(aY)
end
else
G.regenWait=0
end
if G.healOwed~=nil and G.round_holds()
and not G.is_on("regen")and not G.is_on("stompchain")then
G.healOwed=nil
end
if(G.healOwed or 0)>0 and m.health>=ci
and m.health<aK and(m.hurtCounter or 0)==0
and(m.healCounter or 0)==0 then
local gS=G.healOwed
if gS>aY then gS=aY end
G.healOwed=G.healOwed-gS
if G.healOwed<=0 then G.healOwed=nil end
m.healCounter=gS
end
G.cough_tick(m)
G.alive_clock(m)
G.timed_size_tick()
if G.wanted_scale()~=1.0 then G.apply_scale()end
local row=gPlayerSyncTable[0]
local lr=row~=nil and tonumber(row.ofScale)or nil
if lr~=bE()then G.apply_scale()end
end
local function cR(data)
if data==nil then return end
if data.ofp~=G.PACKET then return end
if not OF.util.from_host(data)then return end
if data.what=="clear"then
G.clear_local()
OF.notify.show("The host turned your cheats off","info",4)
return
end
end
G.peak=G.peak or 0
local function hs(m)
if m==nil then return 0,0 end
local k=OF.util.asks(OF.util,"stride_now")and OF.util.stride_now(m)or nil
k=k or 1.0
local ground=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)*k
local speed=OF.util.asks(OF.util,"ground_speed")and OF.util.ground_speed(m)
or(m.forwardVel or 0)*k
return speed,ground
end
function G.reset_peak()
G.peak=0
return true
end
hook_event(HOOK_ON_LEVEL_INIT,function()
G.peak=0
G.chanceSpent=false
G.levelFrames=0
G.footing=nil
G.fell=false
G.regenWait=0
G.healOwed=nil
G.touchWait=nil
G.spentA=false
G.hoverTank=1
G.hoverLatched=false
G.hoverPeak=nil
G.airHeld=0
G.forget_star_homes()
end,{group="FREE",lend="of_cheats.lua"})
local h6={["+"]=6,["-"]=2}
local aW=52
local function cA()
if not G.is_on("speedo")then return end
local m=gMarioStates[0]
if m==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local forward,ground=hs(m)
local size=math.abs(forward)
if size>G.peak then G.peak=size end
if OF.util.menu_has_screen()then return end
if OF.util.asks(OF.hud,"card_up")and OF.hud.card_up()then return end
local gT=forward<0 and"-"or"+"
local digits=string.format("%.0f",math.abs(forward))
djui_hud_set_font(FONT_HUD)
local scale=2.3
local kW=h6[gT]*scale
local ej=djui_hud_measure_text(gT)*scale
local width=ej+kW+djui_hud_measure_text(digits)*scale
local x=(djui_hud_get_screen_width()-width)/2
local y=djui_hud_get_screen_height()-aW
local r,g,b=255,255,255
if forward<-1 then r,g,b=255,140,140 end
local fp=x+ej+kW
local dH=2*scale/1.15
djui_hud_set_color(0,0,0,160)
djui_hud_print_text(gT,x+dH,y+dH,scale)
djui_hud_print_text(digits,fp+dH,y+dH,scale)
djui_hud_set_color(r,g,b,255)
djui_hud_print_text(gT,x,y,scale)
djui_hud_print_text(digits,fp,y,scale)
djui_hud_set_font(FONT_NORMAL)
end
local bW=96
local c5=6
local ek=16
local a1={r=255,g=90,b=90}
local gU={r=40,g=40,b=40}
local function cS()
local jG=OF.moves~=nil and type(OF.moves.climb_wants_tank)=="function"
and OF.moves.climb_wants_tank()
if jG and not G.is_on("hover")and not G.hover_on_a()then
if G.is_on("noclip")or OF.util.menu_has_screen()then return end
local left=OF.util.clamp(G.hoverTank or 1,0,1)
local m0=gMarioStates[0]
local climbing=m0~=nil and OF.moves.CLIMB~=nil and OF.act.of(m0)==OF.moves.CLIMB
if left>=1 and not climbing then return end
if not OF.util.asks(OF.hud,"meter")then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local w=160
local x=(djui_hud_get_screen_width()-w)/2
local y=djui_hud_get_screen_height()-aW-ek-18
local lt=left<=0 and{255,90,90}or"target"
OF.hud.meter(x,y,w,left,lt,{h=8,
label=OF.lang.t(left<=0 and"Holding on"or"Climb")})
return
end
if not G.is_on("hover")and not G.hover_on_a()and not jG then return end
if G.hover_size()==nil then return end
if G.is_on("noclip")then return end
if OF.util.menu_has_screen()then return end
local left=OF.util.clamp(G.hoverTank or 1,0,1)
if left>=1 and not G.hoverLatched then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local x=(djui_hud_get_screen_width()-bW)/2
local y=djui_hud_get_screen_height()-aW-ek
local lu=G.hoverLatched and a1 or OF.util.gold()
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,bW,left,
G.hoverLatched and{a1.r,a1.g,a1.b}or"target",
OF.lang.t(G.hoverLatched and"Holding on"or"Hover"),{h=c5})
return
end
OF.util.meter(x,y,bW,c5,left,lu,gU)
end
local function bX()
cA()
cS()
end
function G.hip_cross_gap(height)
local mz=OF.util.asks(OF.arms,"hip_extra")and OF.arms.hip_extra("sniper")or 7
local jH=5+math.tan(math.rad(mz))*height*1.2
if jH>height*0.12 then jH=height*0.12 end
return jH
end
local function aH()
if not G.gun_in_hand()then return false end
if OF.util.asks(OF.arms,"live")and OF.arms.live()then return false end
if OF.util.menu_has_screen()or not OF.util.can_play(0)then return false end
local iJ=G.rifle_is_aimed()
if iJ and OF.util.asks(OF.wpnanim,"ads_hides_cross")and OF.wpnanim.ads_hides_cross()then
return false
end
local width=OF.util.optional("djui_hud_get_screen_width",nil)
local height=OF.util.optional("djui_hud_get_screen_height",nil)
if width==nil or height==nil then return false end
if OF.util.asks(OF.camset,"own_crosshair")and OF.camset.own_crosshair(width,height)then return true end
local ht,hu=width/2,height/2
local bp,dI,R=9,5,2
if not iJ then dI=G.hip_cross_gap(height)end
local col=nil
if OF.util.asks(OF.camset,"mod_cross_style")then
local k
col,k=OF.camset.mod_cross_style()
bp,R=math.floor(bp*k+0.5),math.max(2,math.floor(R*k+0.5))
end
djui_hud_set_color(0,0,0,140)
djui_hud_render_rect(ht-dI-bp-1,hu-R/2-1,bp+2,R+2)
djui_hud_render_rect(ht+dI-1,hu-R/2-1,bp+2,R+2)
djui_hud_render_rect(ht-R/2-1,hu-dI-bp-1,R+2,bp+2)
djui_hud_render_rect(ht-R/2-1,hu+dI-1,R+2,bp+2)
local lv=G.rifle_cooldown()>0
if lv then
djui_hud_set_color(230,90,70,200)
elseif col~=nil then
djui_hud_set_color(col[1],col[2],col[3],220)
else
djui_hud_set_color(255,255,255,220)
end
djui_hud_render_rect(ht-dI-bp,hu-R/2,bp,R)
djui_hud_render_rect(ht+dI,hu-R/2,bp,R)
djui_hud_render_rect(ht-R/2,hu-dI-bp,R,bp)
djui_hud_render_rect(ht-R/2,hu+dI,R,bp)
return true
end
G.render_the_crosshair=aH
function G.hud_bottom_and_crosshair()
bX()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
aH()
end
local b7=0.62
local fq=14
local d5=18
local bx=3
local function fT(m)
return string.format("X %.0f   Y %.0f   Z %.0f",m.pos.x,m.pos.y,m.pos.z)
end
local iY={
{name="A",flag=A_BUTTON},
{name="B",flag=B_BUTTON},
{name="Z",flag=Z_TRIG},
{name="L",flag=L_TRIG},
{name="R",flag=R_TRIG},
{name="START",flag=START_BUTTON},
{name="C-up",flag=U_CBUTTONS},
{name="C-down",flag=D_CBUTTONS},
{name="C-left",flag=L_CBUTTONS},
{name="C-right",flag=R_CBUTTONS},
{name="D-up",flag=U_JPAD},
{name="D-down",flag=D_JPAD},
{name="D-left",flag=L_JPAD},
{name="D-right",flag=R_JPAD},
}
local gV=60
local fU={{"A","framesSinceA"},{"B","framesSinceB"}}
G.PAD_DRAWS={A=true,B=true,Z=true,L=true,R=true,START=true,
["C-up"]=true,["C-down"]=true,["C-left"]=true,["C-right"]=true}
local function fV(m,jI)
local c=m.controller
if c==nil then return nil end
local h7={}
for _,button in ipairs(iY)do
if OF.util.has_flag(c.buttonDown,button.flag)
and not(jI and G.PAD_DRAWS[button.name])then
table.insert(h7,button.name)
end
end
local line=string.format("%.0f, %.0f",c.stickX or 0,c.stickY or 0)
local rx,ry=c.extStickX or 0,c.extStickY or 0
if rx~=0 or ry~=0 then
line=line..string.format("   R %.0f, %.0f",rx,ry)
end
if#h7>0 then line=line.."   "..table.concat(h7," ")end
for _,kX in ipairs(fU)do
local eF=m[kX[2]]
if type(eF)=="number"and eF>=0 and eF<gV then
line=line..string.format("   %s %.0ff ago",kX[1],eF)
end
end
return line
end
local cB={}
do
local named={
{ACT_IDLE,"standing"},
{ACT_WALKING,"walking"},
{ACT_BRAKING,"braking"},
{ACT_TURNING_AROUND,"turning"},
{ACT_FINISH_TURNING_AROUND,"turning"},
{ACT_CROUCHING,"crouching"},
{ACT_CRAWLING,"crawling"},
{ACT_START_CRAWLING,"crawling"},
{ACT_BUTT_SLIDE,"butt slide"},
{ACT_CROUCH_SLIDE,"crouch slide"},
{ACT_DIVE_SLIDE,"dive slide"},
{ACT_SLIDE_KICK_SLIDE,"slide kick"},
{ACT_JUMP,"jump"},
{ACT_DOUBLE_JUMP,"double jump"},
{ACT_TRIPLE_JUMP,"triple jump"},
{ACT_SPECIAL_TRIPLE_JUMP,"special triple"},
{ACT_BACKFLIP,"backflip"},
{ACT_SIDE_FLIP,"side flip"},
{ACT_LONG_JUMP,"long jump"},
{ACT_WALL_KICK_AIR,"wall kick"},
{ACT_AIR_HIT_WALL,"bonk"},
{ACT_FREEFALL,"falling"},
{ACT_DIVE,"dive"},
{ACT_GROUND_POUND,"ground pound"},
{ACT_TWIRLING,"twirling"},
{ACT_FLYING,"flying"},
{ACT_SHOT_FROM_CANNON,"cannon"},
{ACT_LAVA_BOOST,"lava boost"},
{ACT_BURNING_JUMP,"on fire"},
{ACT_BURNING_FALL,"on fire"},
{ACT_SHOCKED,"shocked"},
{ACT_SQUISHED,"squished"},
{ACT_LEDGE_GRAB,"ledge grab"},
{ACT_LEDGE_CLIMB_FAST,"quick climb"},
{ACT_LEDGE_CLIMB_SLOW_1,"slow climb"},
{ACT_LEDGE_CLIMB_SLOW_2,"slow climb"},
{ACT_WATER_IDLE,"treading"},
{ACT_BREASTSTROKE,"swimming"},
{ACT_FLUTTER_KICK,"flutter kick"},
{ACT_WATER_PLUNGE,"plunging"},
{ACT_WATER_JUMP,"out of the water"},
{ACT_DROWNING,"drowning"},
{ACT_CLIMBING_POLE,"on a pole"},
{ACT_HANGING,"hanging"},
{ACT_START_SLEEPING,"dozing off"},
{ACT_SLEEPING,"asleep"},
{ACT_BUBBLED,"bubbled"},
}
for i=1,96 do
local one=named[i]
if one~=nil and one[1]~=nil then cB[one[1]]=one[2]end
end
end
local dJ={[0]="uninitialised","standing","moving",
"airborne","in water","cutscene","automatic",
"on an object"}
function G.inputs_detail(m)
if m==nil then return nil end
return fV(m,true)
end
local function c6(bJ)
if bJ==nil then return"-"end
local word=cB[bJ]
if word~=nil then return word end
if OF.util.asks(OF.moves,"custom_word")then
local jJ=OF.moves.custom_word(bJ)
if jJ~=nil then return jJ end
end
local family=dJ[OF.util.action_group(bJ)or-1]or"action"
if OF.util.asks(OF.moves,"is_custom")and OF.moves.is_custom(bJ)then
family=string.format("%s, a mod's own",family)
end
return string.format("%s %s",family,
string.format("0x%08X",bJ))
end
local function fW(m)
return string.format("%s   %.0ff   was %s",
c6(OF.act.of(m)),m.actionTimer or 0,c6(OF.act.prev(m)))
end
local function fX(m)
local jK=(m.health or 0)/0x100
local line=string.format("Health %.2f/8.5",jK)
local jL=m.hurtCounter or 0
local jM=m.healCounter or 0
if jL>0 then line=line..string.format("   -%.0f",jL)end
if jM>0 then line=line..string.format("   +%.0f",jM)end
line=line..string.format("   %.0f lives   %.0f coins",m.numLives or 0,
m.numCoins or 0)
return line
end
local fs={
{"invinc","invincTimer"},
{"cap","capTimer"},
{"squish","squishTimer"},
{"bounce","bounceSquishTimer"},
{"knockback","knockbackTimer"},
{"wallkick","wallKickTimer"},
{"jumpchain","doubleJumpTimer"},
{"nowarp","skipWarpInteractionsTimer"},
}
local function fY(m)
local parts={}
for _,field in ipairs(fs)do
local value=m[field[2]]
if type(value)=="number"and value~=0 then
table.insert(parts,string.format("%s %.0f",field[1],value))
end
end
if#parts==0 then return OF.lang.t("Timers: none running")end
return"Timers: "..table.concat(parts,"  ")
end
local cC={}
do
local named={
{SURFACE_CLASS_VERY_SLIPPERY,"sheet ice"},
{SURFACE_CLASS_SLIPPERY,"slippery"},
{SURFACE_CLASS_NOT_SLIPPERY,"grippy"},
{SURFACE_CLASS_DEFAULT,"normal"},
}
for i=1,4 do
local one=named[i]
if one~=nil and one[1]~=nil then cC[one[1]]=one[2]end
end
end
local b8={}
do
local named={
{SURFACE_DEFAULT,"plain"},
{SURFACE_BURNING,"lava"},
{SURFACE_HANGABLE,"hangable"},
{SURFACE_SLOW,"slow"},
{SURFACE_DEATH_PLANE,"death plane"},
{SURFACE_WATER,"water"},
{SURFACE_FLOWING_WATER,"flowing water"},
{SURFACE_INTANGIBLE,"intangible"},
{SURFACE_VERY_SLIPPERY,"very slippery"},
{SURFACE_SLIPPERY,"slippery"},
{SURFACE_NOT_SLIPPERY,"not slippery"},
{SURFACE_ICE,"ice"},
{SURFACE_HARD,"hard"},
{SURFACE_SHALLOW_QUICKSAND,"shallow quicksand"},
{SURFACE_DEEP_QUICKSAND,"deep quicksand"},
{SURFACE_INSTANT_QUICKSAND,"instant quicksand"},
{SURFACE_QUICKSAND,"quicksand"},
{SURFACE_HORIZONTAL_WIND,"side wind"},
{SURFACE_VERTICAL_WIND,"updraft"},
{SURFACE_WARP,"warp"},
{SURFACE_TIMER_START,"timer start"},
{SURFACE_TIMER_END,"timer end"},
{SURFACE_VANISH_CAP_WALLS,"vanish walls"},
}
for i=1,48 do
local one=named[i]
if one~=nil and one[1]~=nil then b8[one[1]]=one[2]end
end
end
local function ft(m)
local floor=m.floor
if floor==nil or not OF.util.alive(floor)then
return OF.lang.t("Floor: none - you are over nothing")
end
local kind=b8[floor.type]
or string.format("type %.0f",floor.type or 0)
local lw=cC[OF.util.optional("mario_get_floor_class",-1,m)]
or"?"
local up=1.0
if floor.normal~=nil and floor.normal.y~=nil then up=floor.normal.y end
if up>1.0 then up=1.0 end
if up<-1.0 then up=-1.0 end
local kx=math.deg(math.acos(up))
return string.format("Floor: %s   %s   %.0f deg",kind,lw,kx)
end
local cD={}
do
local list={OBJ_LIST_PLAYER,OBJ_LIST_DESTRUCTIVE,OBJ_LIST_GENACTOR,
OBJ_LIST_PUSHABLE,OBJ_LIST_LEVEL,OBJ_LIST_DEFAULT,
OBJ_LIST_SURFACE,OBJ_LIST_POLELIKE,OBJ_LIST_SPAWNER,
OBJ_LIST_UNIMPORTANT}
for i=1,10 do
if list[i]~=nil then table.insert(cD,list[i])end
end
end
local gW=30
local el=1500.0
local function ey(m)
if obj_get_first==nil or obj_get_next==nil then return nil,nil end
local total,near=0,0
local ky=el*el
for _,which in ipairs(cD)do
local o=obj_get_first(which)
while o~=nil do
total=total+1
if m~=nil and m.pos~=nil then
local dx=m.pos.x-(o.oPosX or 0)
local dy=m.pos.y-(o.oPosY or 0)
local dz=m.pos.z-(o.oPosZ or 0)
if dx*dx+dy*dy+dz*dz<ky then near=near+1 end
end
o=obj_get_next(o)
end
end
return total,near
end
local function hv(m)
G.loadWait=(G.loadWait or 0)+1
if G.loadTotal==nil or G.loadWait>=gW then
G.loadWait=0
G.loadTotal,G.loadNear=ey(m)
end
if G.loadTotal==nil then return nil end
return string.format("Objects %.0f   near you %.0f",G.loadTotal,
G.loadNear or 0)
end
local function d6()
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
return nil
end
local frames=G.levelFrames or 0
if OF.util.asks(OF.speedrun,"format_time")then
return OF.lang.fill("In this level @",OF.speedrun.format_time(frames))
end
return OF.lang.fill("In this level @s",math.floor(frames/30))
end
local function degrees(kz)
return math.floor(((kz or 0)*360/65536)%360)
end
local function fZ(m)
return string.format("Facing %.0f   Floor %.0f",
degrees(m.faceAngle.y),degrees(m.floorAngle))
end
local function f_(m)
if m.pos==nil then return nil end
local y=tonumber(m.pos.y)or 0
local up=y-(tonumber(m.floorHeight)or 0)
if up<0 then up=0 end
local fu=(tonumber(m.peakHeight)or 0)-y
if fu<0 then fu=0 end
return string.format("Up %.0f   Fallen %.0f",up,fu)
end
do
local bq=20
local aM=2
local a9=1.75
local function f0(m)
local kY=m.marioObj
if kY==nil then return nil end
local jN=m.marioBodyState
local dK=jN~=nil and jN.torsoPos or nil
if dK==nil or dK.y==nil then return nil end
return{x=dK.x,y=dK.y-(kY.hitboxDownOffset or 0),z=dK.z}
end
local function f1(m)
local hw=m.marioObj
if hw==nil then return nil end
local y=tonumber(hw.oPosY)
if y==nil then return nil end
return{x=tonumber(hw.oPosX)or 0,
y=y-(tonumber(hw.hitboxDownOffset)or 0),
z=tonumber(hw.oPosZ)or 0}
end
do
local dL=0x2AAA
local dM=0x4000
local df=0x25C8
local c7=26.0
local function gX(m)
local ag=tonumber(m.action)or 0
if ag==ACT_WATER_PUNCH then return df end
if not OF.util.has_flag(ag,ACT_FLAG_ATTACKING)then return nil end
local flags=tonumber(m.flags)or 0
if OF.util.has_flag(flags,MARIO_PUNCHING)
or OF.util.has_flag(flags,MARIO_KICKING)then
return dL
end
if OF.util.has_flag(flags,MARIO_TRIPPING)then return dM end
local jO=(m.vel~=nil and(tonumber(m.vel.y)or 0)or 0)<0
if jO and(ag==ACT_GROUND_POUND or ag==ACT_TWIRLING)then
return 0
end
if jO and(tonumber(m.actionState)or 0)==0
and(ag==ACT_GROUND_POUND_LAND or ag==ACT_TWIRL_LAND)then
return 0
end
if ag==ACT_SLIDE_KICK or ag==ACT_SLIDE_KICK_SLIDE then return 0 end
if OF.util.has_flag(ag,ACT_FLAG_RIDING_SHELL)then return 0 end
if ag~=ACT_PUNCHING and ag~=ACT_MOVE_PUNCHING
and ag~=ACT_JUMP_KICK then
local speed=tonumber(m.forwardVel)or 0
if speed<=-c7 or speed>=c7 then return 0 end
end
return nil
end
G.attack_arc=gX
end
local a2=8000
local bz=1500
local T=10
local br=6
local U=4
local function eo(fv)
if fv<=bz then return 1.0 end
local jP=a2-bz
if jP<=0 then return 0.0 end
local jQ=(fv-bz)/jP
if jQ>1 then jQ=1 end
return 1.0-jQ
end
local b9,ca,cb=150,235,150
local cc,cd,ce=255,70,70
local ba=110
local cT=255
local function dN(m,mine,r,g,b,detail)
local jR=m.marioObj
if jR==nil then return 0 end
local base=f0(m)
if base==nil then return 0 end
local cE=tonumber(jR.hitboxRadius)or 0
local height=tonumber(jR.hitboxHeight)or 0
if cE<=0 or height<=0 then return 0 end
detail=detail or 1.0
local bY=math.floor(T
+(bq-T)*detail)
local fw=math.floor(U
+(br-U)*detail)
local eG=math.floor(ba
+(cT-ba)*detail)
local arc=G.attack_arc(m)
if arc~=nil then
local h8=OF.util.gold()
local mA=cc-(tonumber(h8.r)or 0)
local mB=cd-(tonumber(h8.g)or 0)
local mC=ce-(tonumber(h8.b)or 0)
if mA*mA+mB*mB+mC*mC<3000 then
r,g,b=255,235,40
else
r,g,b=cc,cd,ce
end
end
local drawn=0
local d7=f1(m)
if d7~=nil then
local fr,mD,fb=b9,ca,cb
if arc~=nil then fr,mD,fb=r,g,b end
drawn=drawn+(OF.util.world_column(d7,cE,height,bY,
aM,fw,fr,mD,fb,eG)or 0)
end
drawn=drawn+(OF.util.world_column(base,cE,height,bY,
aM,fw,r,g,b,eG)or 0)
if arc~=nil and d7~=nil then
drawn=drawn+(OF.util.world_wedge(d7,
cE*2*a9,tonumber(m.faceAngle.y)or 0,arc,
bY,aM,r,g,b,eG)or 0)
elseif mine and d7~=nil then
drawn=drawn+(OF.util.world_ring(d7,cE*2*a9,
bY,1,r,g,b,math.floor(eG*0.45))or 0)
end
return drawn
end
local dg={
OBJ_LIST_GENACTOR,OBJ_LIST_PUSHABLE,OBJ_LIST_DESTRUCTIVE,
OBJ_LIST_POLELIKE,OBJ_LIST_LEVEL,OBJ_LIST_SURFACE,OBJ_LIST_DEFAULT,
}
local d8=12
local dh=512
local function bZ(here,mine,hx)
if not G.is_on("hitboxobj")then return 0 end
if OF.util.binding("obj_get_first")==nil then return 0 end
local near={}
for _,list in ipairs(dg)do
local object=obj_get_first(list)
local guard=0
while object~=nil and guard<dh do
guard=guard+1
if object.activeFlags~=0
and(tonumber(object.oInteractType)or 0)~=0
and(tonumber(object.hitboxRadius)or 0)>0
and(tonumber(object.hitboxHeight)or 0)>0 then
local dx=(tonumber(object.oPosX)or 0)-mine.pos.x
local dz=(tonumber(object.oPosZ)or 0)-mine.pos.z
local jS=math.sqrt(dx*dx+dz*dz)
if jS<=a2 then
near[#near+1]={object=object,flat=jS}
end
end
object=obj_get_next(object)
end
end
table.sort(near,function(a,b)return a.flat<b.flat end)
local drawn=0
for index=1,math.min(#near,d8)do
local one=near[index]
local object=one.object
local detail=hx(one.flat)
local h9=math.floor(T
+(bq-T)*detail)
local ia=math.floor(U
+(br-U)*detail)
local kA=math.floor(60+110*detail)
local base={
x=tonumber(object.oPosX)or 0,
y=(tonumber(object.oPosY)or 0)
-(tonumber(object.hitboxDownOffset)or 0),
z=tonumber(object.oPosZ)or 0,
}
drawn=drawn+(OF.util.world_column(base,
tonumber(object.hitboxRadius)or 0,
tonumber(object.hitboxHeight)or 0,
h9,aM,ia,
b9,ca,cb,kA)or 0)
end
return drawn
end
G.hitboxDrawn=0
function G.hitbox_lines()
return G.hitboxDrawn
end
local function dO()
G.hitboxDrawn=0
if not G.is_on("hitbox")and not G.is_on("hitboxobj")then
return
end
if OF.util.menu_has_screen()then return end
if not OF.util.asks(OF.util,"world_ring")then return end
local me=gNetworkPlayers[0]
if me==nil then return end
local mine=gMarioStates[0]
if mine==nil or mine.pos==nil then return end
local ib=OF.util.gold()
local drawn=bZ(me,mine,eo)
if not G.is_on("hitbox")then
G.hitboxDrawn=drawn
return
end
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]
local nf=entry.np
local here=entry.localIndex==0
or(OF.groups.beside(entry.localIndex)
and not(OF.groups.hides_body(entry.localIndex)))
if m~=nil and m.pos~=nil and nf~=nil and here then
local own=entry.localIndex==0
local dx=m.pos.x-mine.pos.x
local dz=m.pos.z-mine.pos.z
if own or dx*dx+dz*dz<=a2*a2 then
local r,g,b=130,200,255
if own then r,g,b=ib.r,ib.g,ib.b end
local detail=own and 1.0
or eo(math.sqrt(dx*dx+dz*dz))
drawn=drawn+dN(m,own,r,g,b,detail)
end
end
end
G.hitboxDrawn=drawn
end
G.render_hitboxes=dO
end
local hy=6
local dP=nil
local function f2()
local wanted=G.is_on("cost")
if wanted~=dP then
dP=wanted
if OF.util.asks(OF,"watch_cost")then
if wanted then
OF.watch_cost(true)
elseif not OF.wireWatch then
OF.watch_cost(false)
end
end
end
if not wanted then return end
if OF.util.menu_has_screen()then return end
if not OF.util.asks(OF,"hook_costs")then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local iK=OF.hook_costs(hy)
if#iK==0 then
OF.util.text(OF.lang.t("Frame cost: nothing measured yet"),
16,220,0.6,200,200,200,220)
return
end
OF.util.text(OF.lang.t("Worst frame since this was switched on"),
16,220,0.6,OF.util.gold().r,OF.util.gold().g,OF.util.gold().b,230)
for index,entry in ipairs(iK)do
local mE=entry.seconds*1000
local r,g,b=220,220,220
if mE>=16 then r,g,b=255,80,80 end
OF.util.text(string.format("%s   %.1f ms",entry.name,mE),
16,220+index*14,0.55,r,g,b,220)
end
end
local cF=20
local function fx()
if OF.util.round_meter_render()then return end
if not G.is_on("meter")then return end
if OF.util.menu_has_screen()then return end
if OF.util.game_hud_hidden()then return end
local m=gMarioStates[0]
if m==nil then return end
if hud_render_power_meter==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_color(255,255,255,255)
local size=G.setting("meter","size",64)
local x=djui_hud_get_screen_width()-cF-size
local y=djui_hud_get_screen_height()-cF-size
hud_render_power_meter(m.health or 0,x,y,size,size)
end
local function dQ()
if OF.util.menu_has_screen()then return end
local m=gMarioStates[0]
if m==nil then return end
local lines=nil
if G.is_on("timer")then
local jT=d6()
if jT~=nil then lines=lines or{};lines[#lines+1]=jT end
end
if G.is_on("coords")then lines=lines or{};lines[#lines+1]=fT(m)end
if G.is_on("facing")then lines=lines or{};lines[#lines+1]=fZ(m)end
if G.is_on("height")then
local jU=f_(m)
if jU~=nil then lines=lines or{};lines[#lines+1]=jU end
end
if G.is_on("act")then lines=lines or{};lines[#lines+1]=fW(m)end
if G.is_on("vitals")then lines=lines or{};lines[#lines+1]=fX(m)end
if G.is_on("surface")then lines=lines or{};lines[#lines+1]=ft(m)end
if G.is_on("clocks")then lines=lines or{};lines[#lines+1]=fY(m)end
if G.is_on("load")then
local jV=hv(m)
if jV~=nil then lines=lines or{};lines[#lines+1]=jV end
end
if lines==nil or#lines==0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local height=OF.util.line_height(b7)
local bottom=djui_hud_get_screen_height()-d5
if OF.util.asks(OF.tas,"pad_rect")then
local _,hz=OF.tas.pad_rect()
if hz~=nil then bottom=math.min(bottom,hz-bx)end
end
local y=bottom-#lines*(height+bx)
for _,line in ipairs(lines)do
OF.util.text(line,fq,y,b7,255,255,255,255)
y=y+height+bx
end
djui_hud_set_font(FONT_NORMAL)
end
hook_event(HOOK_ON_HUD_RENDER,function()
G.hud_noclip_rows()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
G.hud_shot_feedback()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
G.hud_bottom_and_crosshair()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
local ok,mF=pcall(G.render_hitboxes)
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
f2()
fx()
dQ()
if not ok then error(mF,0)end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_ON_PACKET_RECEIVE,cR,{group="FREE",lend="of_cheats.lua"})
local hA=false
local function cG()
G.apply_scale()
local wants=G.is_on("noclip")
if wants~=hA then
hA=wants
if wants then
OF.util.enter_mode("noclip")
else
OF.util.leave_mode("noclip")
end
end
end
G.room_changed=cG
for _,d9 in ipairs(G.WIRE_KEYS)do
hook_on_sync_table_change(gGlobalSyncTable,d9,d9,function()
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(d9)then
return
end
cG()
end)
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m==nil then return end
G.apply_unseen(m)
if m.playerIndex~=0 then return end
G.levelFrames=(G.levelFrames or 0)+1
G.spentA=false
G.wasHealth=m.health
G.wasHurt=m.hurtCounter
G.wasAir=OF.util.has_flag(m.action,ACT_FLAG_AIR)
G.wasFall=m.vel.y
G.wasAction=m.action
G.wasSquish=m.squishTimer
G.wasYaw=m.faceAngle~=nil and m.faceAngle.y or nil
G.wasVel=m.forwardVel
G.wasVelFrame=aN()
G.hurtMark=m.hurtCounter
G.sizeMark=m.hurtCounter
if not G.is_on("blj")then
G.bljCarried=nil
return
end
if m.action==ACT_LONG_JUMP and(m.forwardVel or 0)<0 then
G.bljCarried=m.forwardVel
elseif m.action~=ACT_LONG_JUMP_LAND then
G.bljCarried=nil
end
if m.action==ACT_LONG_JUMP
and(m.forwardVel or 0)<et
and OF.util.has_flag(m.controller.buttonDown,Z_TRIG)then
m.vel.y=hN
end
end,{group="FREE",lend="of_cheats.lua"})
hook_event(HOOK_MARIO_UPDATE,fm,{group="FREE",lend="of_cheats.lua"})
function G.after_star(m)
if m==nil then return ACT_FREEFALL end
local now=m.action
if OF.util.has_flag(m.flags,MARIO_WING_CAP)
and(now==ACT_FLYING or now==ACT_FLYING_TRIPLE_JUMP
or now==ACT_SHOT_FROM_CANNON)then
return ACT_FLYING
end
if OF.util.action_group(now)==OF.util.action_group(ACT_GROUP_SUBMERGED)then
local ep=rawget(_G,"ACT_METAL_WATER_FALLING")
if OF.util.has_flag(now,ACT_FLAG_METAL_WATER)and ep~=nil then
return ep
end
return ACT_WATER_IDLE
end
return ACT_FREEFALL
end
function G.keep_cap_after_star(m)
if m==nil then return end
local had=G.capBeforeStar
if type(had)~="number"or had<=1 then return end
if m.capTimer==1 then m.capTimer=had end
end
function G.round_keeps_the_dance()
local modes=OF.gamemodes
if modes==nil or modes.state==nil or modes.state()==modes.OFF then
return false
end
local current=OF.util.asks(modes,"current")and modes.current()or nil
local gY=current~=nil and type(current.cheatsGiven)=="table"
and current.cheatsGiven.nodance or nil
if gY~=nil and gY~=0 and gY~=false then return false end
return OF.groups.plays(0)
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,cH,hB)
if m==nil or m.playerIndex~=0 then return end
if OF.horde~=nil and type(OF.horde.catch_dying)=="function"then
local hC=OF.horde.catch_dying(m,cH)
if hC~=nil then return hC end
end
local gj=G.eject_exit(m,cH)
if gj~=nil then return gj end
if cV[cH]==true and G.is_on("nodance")
and not G.round_keeps_the_dance()then
if(tonumber(hB)or 0)%2==0
and OF.util.asks(OF.music,"owe_restart_after_star")then
OF.music.owe_restart_after_star()
end
G.keep_cap_after_star(m)
return G.after_star(m)
end
if cH~=ACT_LONG_JUMP then return end
if not G.is_on("blj")then return end
if(m.forwardVel or 0)<=0 then return end
if(m.intendedMag or 0)<=8 then return end
if OF.util.optional("analog_stick_held_back",0,m)==0 then return end
if OF.util.asks(OF.rules,"denied_move")
and OF.rules.denied_move(m,cH)~=nil then return end
m.forwardVel=-m.forwardVel
end)
G.ALSO_LOBBY={
nofall="softland",
lowgrav="lowgrav",
giant="giant",
tiny="tiny",
}
function G.lobby_already(key)
local mod=G.ALSO_LOBBY[key]
if mod==nil then return nil end
if not(OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on(mod))then
return nil
end
if OF.util.asks(OF.modifiers,"covers_cheat")
and not OF.modifiers.covers_cheat(mod)then
return nil
end
local entry=OF.modifiers.BY_KEY[mod]
return OF.lang.fill("The lobby has this already - @, for everybody",
entry~=nil and entry.name or mod)
end
function G.entry_row(panel,entry,f3)
local key=entry.key
if OF.perms.locked("c."..tostring(key))and not G.room_on(key)
and not G.is_on(key)and type(panel.locked_row)=="function"then
return panel.locked_row(OF.lang.t(entry.name),"c."..tostring(key))
end
local first=entry.firstStop
local steps=first~=nil and(#entry.levels-first+1)
or(entry.onStop~=nil and 1 or G.step_count(entry))
local order=entry.order
if order~=nil then steps=#order end
local function bK(level)
if entry.onStop~=nil and level~=nil and level>=1 then
return entry.onStop
end
if order~=nil and level~=nil and level>=1 then return order[level]or order[#order]end
if first~=nil and level~=nil and level>=1 then return level+first-1 end
return level
end
local function a4(level)
if order~=nil and level~=nil and level>=1 then
for i,at in ipairs(order)do if at==level then return i end end
return 1
end
if first~=nil and level~=nil and level>=1 then return math.max(1,level-first+1)end
return level
end
local room=G.room_on(key)
local dR,jW=G.panel_level(key)
if jW then room=dR>0 end
local mine=G.mine_state(key)
local level,kB=G.in_force(key)
local on=level>0
local r,g,b=255,255,255
if on then r,g,b=120,255,140 end
if f3 then
r,g,b=130,130,130
end
local help=G.lobby_already(key)or entry.blurb
if G.suspended(key)then
help=OF.lang.t(
"put away until the round ends - your setting is kept")
end
local function dS(from)
if steps<=1 then return from>0 and 0 or 1 end
local next=from+1
if next>steps then next=0 end
return next
end
local eq=mine
if G.hand_cancelled(key)~=nil then eq=false end
local built=panel.with_help(panel.two_box({
lobbyOn=room,
mineBox=panel.mine_shown(eq,room),
name=OF.lang.t(entry.name),
lobbyNeed="cheats_lobby",
mineNeed="cheats_self",
r=r,g=g,b=b,
onLobby=function()
OF.util.report(G.set_room_level(key,
bK(dS(a4(dR)))))
end,
onMine=function()
local jX=a4(G.in_force(key,true))
local want=panel.next_mine_level(mine,jX,steps,
a4(G.room_level(key))or 0)
if want==nil then
OF.util.report(G.set_mine(key,nil))
return
end
OF.util.report(G.set_level(key,bK(want)))
end,
}),OF.util.say_buttons(help~=nil and OF.lang.t(help)or nil,true))
local fy=nil
if steps>1 and on then
fy=G.stop_name_at(key,level)
if fy~=nil then fy=OF.lang.t(fy)end
end
local cI=panel.two_box_level(fy,kB)
if mine==false then
cI=panel.two_box_level(OF.lang.t("off"),true)
end
local away=G.hand_cancelled(key)
if away~=nil then
cI=panel.two_box_level(G.hand_word(away),true)
end
local gk=nil
if steps>1 then
local hD=G.room_level(key)
local b_=hD~=nil and G.stop_name_at(key,hD)or nil
if b_~=nil then b_=OF.lang.t(b_)end
local aJ=nil
if mine==false then aJ=OF.lang.t("off")
elseif mine==true then
aJ=G.stop_name_at(key,level)
if aJ~=nil then aJ=OF.lang.t(aJ)end
end
cI,gk=panel.two_box_column(b_,aJ,mine~=nil)
end
built=panel.level_right(built,on or cI~=nil,cI)
built.rightMine=gk
if steps>1 then
local fz=a4(dR)
local fB=nil
if mine==false then fB=0 elseif mine==true then fB=a4(level)end
local function gl(dT)
if dT==nil then return OF.lang.t("follow lobby")end
if dT<=0 then return OF.lang.t("off")end
local jY=G.stop_name_at(key,bK(dT))
return jY~=nil and OF.lang.t(jY)or tostring(dT)
end
built=panel.two_slider(built,{
steps=steps,room=fz,mine=fB,
mayRoom=panel.may("cheats_lobby"),mayMine=panel.may("cheats_self"),
setRoom=function(wanted)
OF.util.report(G.set_room_level(key,bK(wanted)))
end,
setMine=function(wanted)
OF.util.report(G.set_level(key,bK(wanted)))
end,
clearMine=function()
OF.util.report(G.set_mine(key,nil))
end,
roomNext=gl(dS(fz)),
mineNext=gl(panel.next_mine_level(mine,
a4(G.in_force(key,true)),steps,fz)),
})
end
built.catalogue="cheat"
if jW then built=panel.pending_row(built,dR)end
return built
end
G.SIZE_KEYS={small="tiny",big="giant"}
function G.size_row(panel,f4)
local tiny,iL=G.find("tiny"),G.find("giant")
if tiny==nil or iL==nil then return nil end
local iM,jZ=G.step_count(tiny),G.step_count(iL)
local middle=iM+1
local steps=iM+jZ+1
local function gm(er,dU)
if(er or 0)>0 then return middle-er end
if(dU or 0)>0 then return middle+dU end
return middle
end
local function cN(fC)
if fC==nil then return OF.lang.t("follow lobby")end
if fC<middle then return OF.lang.t(G.stop_name_at("tiny",middle-fC)or"?")end
if fC>middle then return OF.lang.t(G.stop_name_at("giant",fC-middle)or"?")end
return OF.lang.t("as the game made you")
end
local function fD(gZ)
local ok,why
if gZ<middle then
ok,why=G.set_room_level("giant",0)
if ok==false then return ok,why end
return G.set_room_level("tiny",middle-gZ)
elseif gZ>middle then
ok,why=G.set_room_level("tiny",0)
if ok==false then return ok,why end
return G.set_room_level("giant",gZ-middle)
end
ok,why=G.set_room_level("giant",0)
if ok==false then return ok,why end
return G.set_room_level("tiny",0)
end
local function fE(g_)
local ok,why
if g_<middle then
ok,why=G.set_mine("giant",false)
if ok==false then return ok,why end
return G.set_level("tiny",middle-g_)
elseif g_>middle then
ok,why=G.set_mine("tiny",false)
if ok==false then return ok,why end
return G.set_level("giant",g_-middle)
end
ok,why=G.set_mine("tiny",false)
if ok==false then return ok,why end
return G.set_mine("giant",false)
end
local function dV()
local ok,why=G.set_mine("tiny",nil)
if ok==false then return ok,why end
return G.set_mine("giant",nil)
end
local j_,ic=G.panel_level("tiny")
local iZ,hE=G.panel_level("giant")
local az=gm(ic and j_ or G.room_level("tiny"),
hE and iZ or G.room_level("giant"))
local fF=az~=middle
local di,cJ=G.mine_state("tiny"),G.mine_state("giant")
local mine=nil
if di==true or cJ==true then mine=true
elseif di==false or cJ==false then mine=false end
local aA=nil
if mine~=nil then
aA=gm(di==true and G.in_force("tiny",true)or 0,
cJ==true and G.in_force("giant",true)or 0)
end
local hF=G.in_force("tiny")
local g0=G.in_force("giant")
local on=(hF or 0)>0 or(g0 or 0)>0
local r,g,b=255,255,255
if on then r,g,b=120,255,140 end
if f4 then r,g,b=130,130,130 end
local function after(lx)
local j0=(lx or middle)+1
if j0>steps then j0=1 end
return j0
end
local built=panel.with_help(panel.two_box({
lobbyOn=fF,
mineBox=panel.mine_shown(mine,fF),
name=OF.lang.t("Giant or tiny"),
lobbyNeed="cheats_lobby",
mineNeed="cheats_self",
r=r,g=g,b=b,
onLobby=function()OF.util.report(fD(after(az)))end,
onMine=function()
if mine~=nil and after(aA)==middle then
OF.util.report(dV())
return
end
OF.util.report(fE(after(aA or az)))
end,
}),OF.util.say_buttons(OF.lang.t("everybody smaller or bigger, from a grain of sand to a kaiju"),true))
local hG,i_=panel.two_box_column(fF and cN(az)or nil,
mine~=nil and cN(aA)or nil,mine~=nil)
built=panel.level_right(built,on or hG~=nil,hG)
built.rightMine=i_
built=panel.two_slider(built,{
steps=steps-1,room=az-1,
mine=aA~=nil and(aA-1)or nil,
mayRoom=panel.may("cheats_lobby"),mayMine=panel.may("cheats_self"),
setRoom=function(wanted)OF.util.report(fD(wanted+1))end,
setMine=function(wanted)OF.util.report(fE(wanted+1))end,
clearMine=function()OF.util.report(dV())end,
roomNext=cN(after(az)),
mineNext=cN(after(aA or az)),
})
return built
end
function G.page_rows(panel,page)
local rows={}
local bA=not OF.groups.free_here()
for _,entry in ipairs(G.LIST)do
if entry.drawnOn==page and entry.homeGroup==nil
and entry.key=="giant"and page=="shapes"then
local size=G.size_row(panel,bA)
if size~=nil then table.insert(rows,size)end
elseif entry.drawnOn==page and entry.homeGroup==nil
and entry.key=="tiny"and page=="shapes"then
elseif entry.drawnOn==page and entry.homeGroup==nil then
if page=="powerups"and G.hand_key(entry.key)then
if entry.key=="sniper"then
table.insert(rows,G.weapon_door(panel))
for _,built in ipairs(G.hand_rows(panel,bA))do table.insert(rows,built)end
end
else
table.insert(rows,G.entry_row(panel,entry,bA))
end
end
end
return rows
end
function G.home_rows(panel,page,shelf)
local rows={}
local f5=not OF.groups.free_here()
for _,group in ipairs(G.HOMES[page]or{})do
if group.shelf==shelf then
local list={}
for _,key in ipairs(group.keys)do
local entry=G.find(key)
if entry~=nil and entry.hidden~=true then list[#list+1]=entry end
end
if#list>0 and group.name~=nil then
local heading=page=="harsh"and panel.sub_header_row or panel.header_row
table.insert(rows,panel.with_help(heading(OF.lang.t(group.name)),
group.help~=nil and OF.lang.t(group.help)or nil))
end
for _,entry in ipairs(list)do table.insert(rows,G.entry_row(panel,entry,f5))end
end
end
return rows
end
G.WEAPON_PAGE_KEYS={sniper=true}
function G.paint_levels()
local entry=G.find("sniper")
local out={}
if entry==nil or type(entry.levels)~="table"then return out,entry end
for level=entry.firstStop or 1,#entry.levels do
local ie=entry.levels[level]
local ig=OF.arms
local w=ie~=nil and ie.gun~=nil and ig~=nil and ig.WEAPONS~=nil and ig.WEAPONS[ie.gun]or nil
if w~=nil and w.paint then out[#out+1]=level end
end
return out,entry
end
function G.hand_rows(panel,c8)
local rows={}
local j1=G.find("warpgun")
if j1~=nil then rows[#rows+1]=G.entry_row(panel,j1,c8)end
local j2,j3=G.paint_levels()
for _,level in ipairs(j2)do rows[#rows+1]=G.weapon_row(panel,j3,level,c8)end
return rows
end
function G.hand_cancelled(key,level)
if not G.hand_key(key)or G.mine_state(key)~=nil then return nil end
local hH=G.room_level(key)
if hH==nil or(level~=nil and hH~=level)then return nil end
for _,other in ipairs(G.opposites_of(key))do
if G.mine_state(other)==true then return other end
end
return nil
end
G.HAND_NAMES={sniper="gun",warpgun="warp gun"}
function G.hand_word(away)
return OF.lang.fill(OF.lang.t("@ in hand"),OF.lang.t(G.HAND_NAMES[away]or away))
end
function G.hand_key(key)
for _,k in ipairs(G.ONE_HAND)do if k==key then return true end end
return false
end
function G.weapon_door(panel)
local level=G.in_force("sniper")
local ea=nil
if level>0 then
local j4=G.paint_levels()
local iN=false
for _,l in ipairs(j4)do if l==level then iN=true end end
if not iN then
ea=G.stop_name_at("sniper",level)
if ea~=nil then ea=OF.lang.t(ea)end
end
end
local built=panel.with_help(panel.door_for_either("cheats_lobby","cheats_self",
OF.lang.t("Weapon..."),255,255,255,function()panel.go("weapons")end),
OF.lang.t("every gun to hold, by kind - one thing in hand on R, so a gun puts the three below away"))
if ea~=nil then built=panel.with_right(built,ea)end
return built
end
function G.weapon_shelf(ih)
if ih==nil or ih.gun==nil then return"The rifle"end
local ii=OF.arms
local w=ii~=nil and ii.WEAPONS~=nil and ii.WEAPONS[ih.gun]or nil
if w==nil then return"The shooters' guns"end
if w.paint then return"Lobby guns"end
if w.upgraded then return"Upgraded at the bench"end
if w.wonder~=nil then return"Wonder weapons"end
return"The shooters' guns"
end
G.WEAPON_SHELVES={"The rifle","The shooters' guns","Wonder weapons","Upgraded at the bench",
"Lobby guns"}
function G.weapon_row(panel,entry,level,f6)
local key=entry.key
local j5=entry.levels[level]
local j6=G.room_level(key)
local mine=G.mine_state(key)
local hI=mine==true and G.in_force(key,true)or nil
local b0=j6==level
local b1=nil
if mine==true then b1=hI==level elseif mine==false then b1=false end
local away=b0 and G.hand_cancelled(key,level)or nil
if away~=nil then b1=false end
local i0=G.in_force(key)==level
local r,g,b=255,255,255
if i0 then r,g,b=120,255,140 end
if f6 then r,g,b=130,130,130 end
local built=panel.two_box({
lobbyOn=b0,
mineBox=panel.mine_shown(b1,b0),
name=OF.lang.t(j5.name),
lobbyNeed="cheats_lobby",
mineNeed="cheats_self",
r=r,g=g,b=b,
onLobby=function()
OF.util.report(G.set_room_level(key,b0 and 0 or level))
end,
onMine=function()
if mine==true and hI==level then
OF.util.report(G.set_mine(key,nil))
return
end
OF.util.report(G.set_level(key,level))
end,
})
built.catalogue="cheat"
if away~=nil and panel.with_right~=nil then
built=panel.with_right(built,G.hand_word(away))
end
return panel.with_help(built,OF.lang.t(G.WEAPON_HELP[G.weapon_shelf(j5)]or
"R fires, L aims - A hands it to everybody, Z to you"))
end
G.WEAPON_HELP={
["The rifle"]="one shot, one kill - R fires, L looks down the scope",
["The shooters' guns"]="the shooter rounds' gun, off a round - R fires, L aims (a pair: L the left gun, R the right)",
["Wonder weapons"]="a Zombies box gun with its own trick - R fires, L aims",
["Upgraded at the bench"]="the bench's finish: a bigger magazine, a harder hit - R fires, L aims",
["Lobby guns"]="each round leaves a splat in your own colour where it lands - R fires, L aims",
}
G.weaponPickFor=nil
function G.weapon_pick_begin(apply,title)
G.weaponPickFor={apply=apply,title=title}
return true
end
function G.weapon_pick_cancel()
G.weaponPickFor=nil
return true
end
function G.build_weapon_pick_page(panel)
local rows={}
table.insert(rows,panel.label_row(OF.lang.t(G.weaponPickFor.title or"Pick a weapon")))
local entry=G.find("sniper")
local ly=OF.spawner~=nil and OF.spawner.WEAPON_GUNS or{}
local first=entry~=nil and entry.firstStop or 1
for _,shelf in ipairs(G.WEAPON_SHELVES)do
local header=false
for level=first,entry~=nil and type(entry.levels)=="table"and#entry.levels or 0 do
if G.weapon_shelf(entry.levels[level])==shelf then
for _,j7 in ipairs(ly)do
if j7.stop==level then
if not header then
header=true
table.insert(rows,panel.header_row(OF.lang.t(shelf)))
end
local lz=j7.stop
local row=panel.gated_row("spawn_object",OF.lang.t(j7.name),255,255,255,function()
local pick=G.weaponPickFor
G.weaponPickFor=nil
if pick~=nil and type(pick.apply)=="function"then
OF.util.report(pick.apply(lz))
end
if OF.util.asks(panel,"travel_return")then panel.go(panel.travel_return("forgepick"))end
end)
table.insert(rows,row)
end
end
end
end
end
table.insert(rows,panel.back_row())
return rows
end
function G.build_weapon_page(panel)
if G.weaponPickFor~=nil then
if panel.travelFrom~=nil then return G.build_weapon_pick_page(panel)end
G.weaponPickFor=nil
end
local rows={}
if panel.page_reset_row~=nil then
table.insert(rows,panel.page_reset_row("weapons",G.reset_weapons_page))
end
local entry=G.find("sniper")
local f7=not OF.groups.free_here()
table.insert(rows,panel.label_row(OF.lang.t("One thing in hand on R. A ticks the lobby's box, Z yours.")))
if entry==nil or type(entry.levels)~="table"then
table.insert(rows,panel.back_row())
return rows
end
local first=entry.firstStop or 1
for _,shelf in ipairs(G.WEAPON_SHELVES)do
local mine={}
for level=first,#entry.levels do
local g1=entry.levels[level]
local w=g1~=nil and g1.gun~=nil and OF.arms~=nil and OF.arms.WEAPONS~=nil
and OF.arms.WEAPONS[g1.gun]or nil
if G.weapon_shelf(g1)==shelf and not(w~=nil and w.paint)then mine[#mine+1]=level end
end
if#mine>0 then
table.insert(rows,panel.header_row(OF.lang.t(shelf)))
for _,level in ipairs(mine)do
table.insert(rows,G.weapon_row(panel,entry,level,f7))
end
end
end
table.insert(rows,panel.back_row())
return rows
end
function G.box_door_row(panel)
return panel.with_help(
panel.row(OF.lang.t("Boxes this lobby never shows..."),
255,255,255,function()panel.go("cheatboxes")end),
OF.lang.t("a short, named list of specific text boxes that stay closed - not the blanket Skip the talking"))
end
function G.group_rows(panel,part,f8)
local rows={}
for _,group in ipairs(G.grouped(part))do
table.insert(rows,panel.with_help(
panel.sub_header_row(OF.lang.t(group.name)),
group.help~=nil and OF.lang.t(group.help)or nil))
for _,entry in ipairs(group.entries)do
table.insert(rows,G.entry_row(panel,entry,f8))
end
end
return rows
end
function G.reset_keys(keys)
local lobby=OF.perms.can("cheats_lobby")
for _,key in ipairs(keys or{})do
if G.find(key)~=nil then
if G.active[key]~=nil then G.set_mine(key,nil)end
if lobby and G.room_level(key)~=nil then G.set_room(key,false)end
end
end
return lobby
end
function G.drawn_keys(page,gn)
local keys={}
for _,entry in ipairs(G.LIST)do
local w=G.WEAPON_PAGE_KEYS~=nil and G.WEAPON_PAGE_KEYS[entry.key]~=nil
if entry.drawnOn==page and(gn==nil or w==gn)then keys[#keys+1]=entry.key end
end
return keys
end
function G.reset_weapons_page()
local lobby=G.reset_keys(G.drawn_keys("powerups",true))
if lobby then return true,"Weapon: the lobby's back to its defaults, your own boxes off."end
return true,"Weapon: your own boxes off - the lobby's ask a higher rank."
end
function G.reset_page(part)
part=part or"cheats"
local keys={}
for _,group in ipairs(G.grouped(part))do
for _,entry in ipairs(group.entries)do keys[#keys+1]=entry.key end
end
local lobby=G.reset_keys(keys)
local mods=true
if part=="cheats"and OF.util.asks(OF.modifiers,"reset_home")then mods=OF.modifiers.reset_home("cheats")end
if lobby and mods then return true,"This page is back to its defaults, your own boxes off."end
return true,"Your own boxes on this page are off - the lobby's ask a higher rank."
end
function G.build_rows(panel,part)
local rows={}
part=part or"cheats"
table.insert(rows,panel.label_row(OF.lang.t(
"A ticks the lobby's box, Z yours - and yours wins.")))
if part=="readouts"then
local cK=not OF.groups.free_here()
if cK then
table.insert(rows,panel.label_row(
OF.lang.t("A round is on - these come back when it ends.")))
end
for _,row in ipairs(G.group_rows(panel,"readouts",
cK))do
table.insert(rows,row)
end
return rows
end
local c9=not OF.groups.free_here()
if c9 then
table.insert(rows,panel.label_row(
OF.lang.t("A round is on - these come back when it ends.")))
end
for _,row in ipairs(G.group_rows(panel,"cheats",c9))do
table.insert(rows,row)
end
return rows
end
