OF=OF or{}
OF.forgecat=OF.forgecat or{}
local cat=OF.forgecat
cat.TABS={
{key="of",chip="Custom",name="Oldfart's own"},
{key="game",chip="Vanilla",name="From the game"},
{key="cut",chip="Cut content",name="Cut from the game"},
}
cat.VIEWS={
{key="recent",chip="Recent"},
{key="fav",chip="Favourites"},
{key="search",chip="Search"},
{key="of",chip="Custom",tab=true},
{key="game",chip="Vanilla",tab=true},
{key="cut",chip="Cut content",tab=true},
{key="world",chip="By world"},
{key="hack",chip="This romhack",hack=true},
{key="blocks",chip="Blocks & shapes"},
}
cat.EFFECTS={
"ride",
"pipe",
"warp",
"bounce",
"belt",
"track",
"onoff",
"pswitch",
"pow",
"blast",
"fire",
"water",
"wind",
"claw",
"content",
"mega",
"winged",
"parachute",
"stack",
"key",
"hit",
}
cat.SOURCES={
"carry","pipe","warp","bounce","belt","track","onoff","pswitch","pow",
"blast","fire","water","wind","claw","content","key","hit","spawn",
}
cat.EFFECT_BIT,cat.SOURCE_BIT={},{}
for i,name in ipairs(cat.EFFECTS)do cat.EFFECT_BIT[name]=i-1 end
for i,name in ipairs(cat.SOURCES)do cat.SOURCE_BIT[name]=i-1 end
cat.CLASSES={
EN="ride pipe warp bounce belt track pow blast fire water wind claw content mega winged parachute stack key hit",
EO="ride bounce belt track pow blast fire water wind key hit mega",
BO="ride belt track blast fire key hit mega",
TH="track onoff pswitch mega",
CA="ride pipe warp bounce belt track blast fire water wind claw content mega parachute stack key",
IT="ride pipe bounce belt track pswitch pow wind claw content mega winged parachute",
RI="ride bounce belt wind water",
BL="track onoff pswitch pow blast fire hit mega",
}
cat.FAMILIES={
{key="rides",tab="of",name="Vehicles and rides",body="RI",tags="ride vehicle",
src="carry"},
{key="maker",tab="of",name="Maker blocks",body="BL",tags="block platform",
src="carry"},
{key="travel",tab="of",name="Traversal",body="TH",tags="move travel"},
{key="hazards",tab="of",name="Hazards",body="TH",tags="hazard trap"},
{key="gizmos",tab="of",name="Gizmos",body="TH",tags="gizmo maker machine"},
{key="stars",tab="of",name="Coins and stars",body="TH",tags="coin star collect"},
{key="logic",tab="of",name="Logic and automation",body="TH",tags="logic wire automation"},
{key="monsters",tab="of",name="Monsters and bosses",body="EO",tags="monster enemy",hidden=true},
{key="effects",tab="of",name="Water and effects",body="TH",tags="effect"},
{key="fun",tab="of",name="Fun and machines",body="TH",tags="fun machine"},
{key="retired",tab="of",name="Retired from the Forge",body="TH",tags="retired",hidden=true},
{key="training",tab="of",name="Training courses",body="TH",tags="target",hidden=true},
{key="enemies",tab="game",name="Enemies",body="EN",tags="enemy walks"},
{key="bosses",tab="game",name="Bosses",body="BO",tags="boss star",hidden=true},
{key="ghosts",tab="game",name="Ghosts and fliers",body="EN",tags="enemy flies ghost",
ix="-belt -ride -bounce -stack -parachute -winged"},
{key="water",tab="game",name="Water life",body="EN",tags="water swims",
ix="-ride -pipe -warp -bounce -belt -fire -wind -stack -parachute -winged"},
{key="pickups",tab="game",name="Coins and pickups",body="IT",tags="pickup collect"},
{key="carry",tab="game",name="Things to carry",body="CA",tags="carry throw"},
{key="platforms",tab="game",name="Platforms",body="TH",tags="platform stand",
src="carry"},
{key="lifts",tab="game",name="Lifts and wheels",body="TH",tags="lift moving platform",
src="carry"},
{key="clockwork",tab="game",name="Clockwork",body="TH",tags="clock moving platform",
src="carry"},
{key="fire",tab="game",name="Fire and hazards",body="TH",tags="hazard"},
{key="crushers",tab="game",name="Crushers and traps",body="TH",tags="trap crush",
src="carry hit"},
{key="friends",tab="game",name="Friends and scenery",body="BL",tags="friend scenery"},
{key="switches",tab="game",name="Switches and pipes",body="TH",tags="switch"},
{key="doors",tab="game",name="Doors and walls",body="TH",tags="door wall"},
{key="decor",tab="game",name="Scenery and critters",body="TH",tags="decor scenery",
ix="-ride -pipe -warp -bounce -belt -track -content -stack -claw"},
{key="cut",tab="cut",name="Cut objects",body="TH",tags="cut beta unused"},
{key="hackobj",tab="game",name="This romhack",body="EO",tags="romhack hack custom",
hidden=true},
}
cat.ROWS={
ball={"rides","kick roll",ix="+pipe",src="hit"},
car={"rides","drive"},
plane={"rides","fly air",ix="-belt -bounce"},
tank={"rides","drive shoot",src="blast"},
gunship={"rides","fly air shoot",ix="-belt -bounce -ride",src="blast"},
skateboard={"rides","board grind"},
catapult={"rides","throw launch",body="TH",src="bounce"},
mountgun={"rides","gun shoot seat",body="TH",src="hit"},
onoff={"maker","switch onoff red blue",src="onoff"},
triblock={"maker","wall run slope"},
stage={"maker","platform shape move"},
flippanel={"maker","flip tile jump"},
starsling={"travel","launch star throw",src="bounce"},
clearpipe={"travel","pipe tube",src="pipe"},
mvsnake={"travel","snake path moving platform",src="carry track"},
mvsnakelong={"retired","snake path moving platform",src="carry track"},
cage={"logic","spawner enemy cage",src="spawn"},
knight={"monsters","boss warden",body="BO"},
dancer={"monsters","boss thorn",body="BO"},
mech={"monsters","boss ferrox siege colossus",body="BO"},
spider={"monsters","boss skarnith webmother",body="BO"},
jukebox={"effects","music sound"},
charbox={"fun","character box",body="CA"},
wpnpickup={"fun","weapon gun pickup",body="IT"},
ausource={"retired","switch sensor button"},
augate={"retired","gate and or not"},
aulamp={"retired","lamp light output"},
audoor={"retired","door gate output"},
aupiston={"retired","piston push output",src="carry"},
audispense={"retired","dispenser output",src="content spawn"},
autone={"retired","tone sound speaker chime output"},
auonoff={"retired","onoff switch output",src="onoff"},
aubelt={"retired","conveyor belt output",src="belt carry"},
auboost={"retired","boost speed output",src="belt"},
ausignal={"retired","channel sender receiver"},
auactuate={"retired","actuator output"},
autrap={"retired","trap hazard output",src="hit"},
aupower={"retired","power source"},
poolblock={"retired","water swim pool",src="water"},
fxzone={"retired","zone gravity size speed"},
lamp={"retired","light lamp"},
soundspot={"retired","sound"},
cab_snake={"retired","arcade cabinet game"},
cab_bricks={"retired","arcade cabinet game"},
cab_neon={"retired","arcade cabinet game"},
cab_paddle={"retired","arcade cabinet game"},
cab_gleam={"retired","arcade cabinet game"},
cab_volley={"retired","arcade cabinet game"},
cab_prism={"retired","arcade cabinet game"},
pinball={"retired","arcade table game"},
halloffame={"retired","records board sign"},
logic={"training","target trigger button"},
goomba={"enemies","stomp"},
bobomb={"enemies","bomb explode",src="blast"},
koopa={"enemies","shell"},
bully={"enemies","push"},
chillbully={"enemies","push ice"},
chuckya={"enemies","throw grab"},
spiny={"enemies","spike"},
pokey={"enemies","cactus desert",ix="-pipe -stack"},
spindrift={"enemies","snow spin"},
blizzard={"enemies","snow throw",src="hit"},
scuttlebug={"enemies","spider charge"},
heaveho={"enemies","throw",ix="-pipe"},
moneybag={"enemies","coin disguise"},
montymole={"enemies","mole rock hole",ix="-pipe -warp -belt -ride -stack -winged -parachute",
src="hit"},
whomp={"enemies","crush stone",ix="-pipe -bounce -stack",src="carry"},
thwomp={"enemies","crush stone",ix="-pipe -warp -bounce -belt -stack -winged -parachute",
src="carry hit"},
chainchomp={"enemies","chain bite",ix="-pipe -warp -stack -winged"},
piranha={"enemies","plant bite",ix="-pipe -warp -belt -ride -stack -winged"},
firepiranha={"enemies","plant fire",ix="-pipe -warp -belt -ride -stack -winged",src="fire"},
kingbobomb={"bosses","bomb king throw"},
whompking={"bosses","crush stone king",src="carry"},
bigbully={"bosses","push"},
bigchill={"bosses","push ice"},
wiggler={"bosses","caterpillar"},
bowser={"bosses","bowser fire",src="fire"},
finalbowser={"bosses","bowser fire",src="fire"},
bowserbomb={"bosses","bomb explode mine",body="TH",src="blast"},
amp={"ghosts","electric circle",src="hit"},
homingamp={"ghosts","electric chase",src="hit"},
bulletbill={"ghosts","bullet explode",ix="-content -key",src="blast"},
swoop={"ghosts","bat"},
flyguy={"ghosts","propeller fire",src="fire"},
lakitu={"ghosts","cloud spiny throw",src="content spawn"},
snufit={"ghosts","shoot",src="hit"},
klepto={"ghosts","bird steal"},
boo={"ghosts","boo haunt"},
mrI={"ghosts","eye shoot",src="hit"},
bookend={"ghosts","book haunt"},
piano={"ghosts","piano haunt bite",ix="-pipe"},
chair={"ghosts","chair haunt"},
unagi={"water","eel",ix="-content -key"},
bubba={"water","fish swallow"},
skeeter={"water","bug skate"},
bub={"water","fish cheep"},
clam={"water","clam shell",ix="-content"},
coin={"pickups","coin yellow"},
bluecoin={"pickups","coin blue",ix="-pswitch"},
redcoin={"pickups","coin red",ix="-pswitch"},
coins={"pickups","coin line ring"},
["1up"]={"pickups","life mushroom",ix="-pswitch"},
["1upwalk"]={"pickups","life mushroom run",ix="-pswitch"},
heart={"pickups","heal heart",ix="-pswitch"},
wingcap={"pickups","cap wing fly",ix="-pswitch"},
box={"carry","box crate break",src="content hit"},
smallbox={"carry","box crate break",src="hit"},
exclam={"carry","box item block",body="BL",src="content"},
metalbox={"carry","box metal push",ix="-pipe -warp -content -parachute -claw",src="carry"},
shell={"carry","shell ride kick",src="carry hit"},
waterbomb={"carry","bomb water",src="hit"},
bowling={"carry","ball roll",ix="-claw -content",src="hit"},
checkplat={"platforms","solid"},
floatplat={"platforms","float water"},
raft={"platforms","float water raft"},
kickboard={"platforms","board kick"},
tumbling={"platforms","bridge fall"},
drumroll={"platforms","log roll"},
logwide={"platforms","log roll"},
rockblock={"platforms","sink lava"},
sinkplat={"platforms","sink"},
tugplat={"platforms","tilt"},
tiltplat={"platforms","tilt"},
meshplat={"platforms","mesh moving"},
elevator={"lifts","elevator"},
arrowlift={"lifts","arrow"},
towerlift={"lifts","tower"},
rrlift={"lifts","rise"},
checkers={"lifts","checkerboard"},
ferris={"lifts","wheel ferris spinning"},
cageplat={"lifts","cage bob"},
ttclift={"lifts","clock"},
seesaw={"clockwork","seesaw tilt"},
swingplat={"clockwork","swing"},
octaplat={"clockwork","spinning octagon"},
hexring={"clockwork","spinning ring lava"},
ttccog={"clockwork","cog spinning"},
ttcgear={"clockwork","gear spinning"},
ttcsolid={"clockwork","turning block"},
ttctread={"clockwork","treadmill conveyor",src="belt"},
ttcpend={"clockwork","pendulum swing",src="hit"},
ttcbar={"clockwork","push bar",src="hit"},
ttcpit={"clockwork","pit block"},
ttcspin={"clockwork","spinner"},
fire={"fire","fire flame bounce",src="fire"},
firespitter={"fire","fire flame shoot",src="fire"},
flamejet={"fire","fire flame jet",src="fire"},
fireball={"fire","fire flame vent lava",src="fire"},
firebar={"fire","fire flame bar spinning block",body="BL",src="fire carry"},
firebridge={"fire","bridge spinning",src="carry"},
lavaplat={"fire","fire lava arena tilt",src="carry fire"},
toxbox={"fire","box roll crush",src="hit carry"},
tweester={"fire","wind tornado",src="wind"},
snowvent={"fire","snow ice spawner",src="spawn"},
grindel={"crushers","crush stone"},
grindelh={"crushers","crush stone slide"},
spindel={"crushers","crush roll"},
boulder={"crushers","rock roll"},
pillar={"crushers","fall"},
trapdoor={"crushers","trap door fall",src="-carry -hit"},
fallwall={"crushers","wall fall"},
risewall={"crushers","wall rise"},
squishplat={"crushers","squish"},
donut={"crushers","fall donut",src="-hit"},
mips={"friends","rabbit catch",body="EN",ix="-pow -hit"},
yoshi={"friends","dinosaur",body="EN",ix="-pow -hit -pipe"},
penguin={"friends","penguin carry",body="CA"},
tree={"friends","tree climb"},
cannon={"friends","cannon launch"},
pole={"friends","pole climb"},
woodpost={"friends","post pound"},
purpleswitch={"switches","switch press",ix="+hit"},
capswitch={"switches","cap switch",ix="+hit"},
blueswitch={"switches","coin blue switch",ix="+hit",src="content"},
warppipe={"switches","pipe warp travel",src="warp"},
scuttlenest={"enemies","spider spawner nest",body="TH",src="spawn"},
ukiki={"enemies","monkey cap steal thief"},
fwoosh={"ghosts","cloud wind blow",src="wind"},
bookshelf={"ghosts","book haunt shoot spawner",body="TH",src="spawn hit"},
sushi={"water","shark bite"},
jetstream={"water","current push stream",body="TH",src="wind"},
fish={"water","fish school swim",body="TH",ix="-hit -blast -pow"},
hidden1up={"pickups","life mushroom secret hidden",ix="-pswitch"},
trigger1up={"pickups","life mushroom secret trigger",ix="-pswitch"},
["1upslide"]={"pickups","life mushroom slide",ix="-pswitch"},
hiddenblue={"pickups","coin blue hidden switch",ix="-pswitch"},
runbluecoin={"pickups","coin blue run",ix="-pswitch"},
metalcap={"pickups","cap metal heavy",ix="-pswitch"},
vanishcap={"pickups","cap vanish invisible ghost",ix="-pswitch"},
crazybox={"carry","box crate jump hop break",src="hit"},
firepyramid={"platforms","tilt pyramid"},
rockplat={"platforms","rock sink lava tilt"},
bobsquares={"platforms","sink bob lava squares"},
hexmesh={"platforms","mesh hexagon lava"},
drawbridge={"platforms","bridge open close lava"},
slideplat={"platforms","slide moving back forth"},
wallslide={"platforms","slide wall brick"},
wdwraft={"platforms","float water raft"},
bbcannon={"platforms","cannon block bullet solid"},
wftower={"platforms","tower fortress solid"},
hiddenplat={"switches","hidden platform box timer"},
abfplat={"lifts","moving back forth arrow"},
steerplat={"lifts","steer arrow button moving"},
squarepath={"lifts","square path moving"},
expresslift={"lifts","elevator drop express"},
turnplat={"clockwork","spinning turn"},
hexplat={"clockwork","spinning hexagon lava"},
woodspin={"clockwork","spinning wooden"},
torch={"fire","fire flame torch",src="fire"},
pitball={"crushers","ball roll pit",src="hit"},
bombcannon={"fire","cannon water bomb shoot",src="hit"},
bombdrop={"fire","bomb water rain spawner",src="hit spawn"},
snowwind={"fire","wind blow snow",src="wind"},
coffins={"crushers","coffin stand trap haunt"},
largebomp={"crushers","wall push bomp"},
smallbomp={"crushers","wall push bomp"},
buddy={"friends","bomb talk",body="EN",ix="-pow -hit"},
toad={"friends","talk mushroom",body="EN",ix="-pow -hit"},
giantpole={"friends","pole climb tall"},
hiddenswitch={"switches","switch press hidden timer",ix="+hit"},
door={"doors","door open"},
towerdoor={"doors","door break punch"},
wallleft={"doors","wall break punch"},
wallright={"doors","wall break punch"},
birds={"decor","bird fly"},
butterfly={"decor","butterfly"},
butterflies={"decor","butterfly bomb",src="blast"},
castleflag={"decor","flag wave"},
hourhand={"decor","clock hand"},
minutehand={"decor","clock hand"},
pendulum={"decor","clock pendulum swing"},
pillarbase={"decor","pillar stone solid"},
bayrock={"decor","rock solid"},
cruiserwing={"decor","airship wing"},
seaweed={"decor","plant water seaweed"},
shippart={"decor","ship wreck"},
sunkenship={"decor","ship wreck sunken"},
watermist={"decor","mist fountain water"},
trampoline={"cut","spring bounce",src="bounce"},
betachest={"cut","chest"},
betakey={"cut","key",body="IT",ix="-pswitch -content"},
betaflame={"cut","fire flame",src="fire"},
iceplate={"cut","ice pound",body="BL",src="carry"},
fakestar={"cut","star decoy"},
betashell={"cut","test carry throw",body="CA"},
}
cat.SEARCH_WORDS={
{tag="walks",name="Walkers"},
{tag="flies",name="Fliers"},
{tag="swims",name="Swimmers"},
{tag="boss",name="Bosses"},
{tag="ride",name="Rides"},
{tag="carry",name="Carried"},
{tag="coin",name="Coins"},
{tag="fire",name="Fire"},
{tag="ice",name="Ice and snow"},
{tag="water",name="Water"},
{tag="platform",name="Platforms"},
{tag="spinning",name="Spinning"},
{tag="switch",name="Switches"},
{tag="logic",name="Logic"},
{tag="spawner",name="Spawners"},
{tag="trap",name="Traps"},
{tag="ghost",name="Ghosts"},
{tag="sound",name="Sound and music"},
}
local P,ak=nil,nil
local O={}
local R,aq=nil,nil
local function N()
if P~=nil then return end
P,ak={},{}
for i,f in ipairs(cat.FAMILIES)do
P[f.key]=f
ak[f.key]=i
end
end
function cat.family(key)
N()
return P[key]
end
local function J(aH,words)
if type(words)~="string"then return aH end
for word in string.gmatch(words,"%S+")do
local first=string.sub(word,1,1)
if first=="-"then
aH[string.sub(word,2)]=nil
elseif first=="+"then
aH[string.sub(word,2)]=true
else
aH[word]=true
end
end
return aH
end
local function listed(a9,order)
local out={}
for _,name in ipairs(order)do
if a9[name]then out[#out+1]=name end
end
return out
end
function cat.of(key)
if key==nil then return nil end
local done=O[key]
if done~=nil then return done or nil end
N()
local row=cat.ROWS[key]
if row==nil then
O[key]=false
return nil
end
local al=P[row[1]]
if al==nil then
O[key]=false
return nil
end
local aR=row.body or al.body or"TH"
local ix=J(J(J({},cat.CLASSES[aR]),al.ix),row.ix)
local src=J(J({},al.src),row.src)
local tags=J(J({},al.tags),row[2])
local aj={}
for tag in pairs(tags)do aj[#aj+1]=tag end
table.sort(aj)
local a1={
key=key,origin=row.origin or al.tab,tab=al.tab,family=al.key,
familyName=al.name,hidden=al.hidden==true,body=aR,
tags=tags,tagList=aj,
ix=ix,ixList=listed(ix,cat.EFFECTS),
src=src,srcList=listed(src,cat.SOURCES),
}
O[key]=a1
return a1
end
function cat.forget(key)
if key==nil then O={}else O[key]=nil end
end
function cat.receives(key,aS)
local a2=cat.of(key)
return a2~=nil and a2.ix[aS]==true
end
function cat.emits(key,aT)
local a3=cat.of(key)
return a3~=nil and a3.src[aT]==true
end
function cat.stamp(entry)
if type(entry)~="table"or entry.key==nil then return false end
local U=cat.of(entry.key)
if U==nil then return false end
entry.origin,entry.family,entry.tags,entry.body=U.origin,U.family,U.tagList,U.body
entry.ix,entry.ixsrc=U.ix,U.src
if U.ixMask==nil then
local function mask(ba,bits)
local n=0
for name,on in pairs(ba)do
if on and bits[name]~=nil then n=n+2^bits[name]end
end
return math.floor(n)
end
U.ixMask,U.srcMask=mask(U.ix,cat.EFFECT_BIT),mask(U.src,cat.SOURCE_BIT)
end
entry.ixMask,entry.srcMask=U.ixMask,U.srcMask
return true
end
function cat.adopt(entry)
if type(entry)~="table"or type(entry.key)~="string"then return false,"no key"end
if cat.ROWS[entry.key]~=nil and entry.family==nil then
cat.stamp(entry)
return true
end
N()
if type(entry.family)~="string"or P[entry.family]==nil then
return false,"no family"
end
local tags=entry.tags
if type(tags)=="table"then tags=table.concat(tags," ")end
cat.ROWS[entry.key]={entry.family,tags,body=entry.body,
ix=type(entry.ix)=="string"and entry.ix or nil,
src=type(entry.src)=="string"and entry.src or nil,origin=entry.origin}
O[entry.key]=nil
R=nil
cat.stamp(entry)
cat.publish_shelves()
return true
end
local av,aw=nil,-1
function cat.by_bhv(bhv)
local S=OF.spawner
if bhv==nil or S==nil or type(S.LIST)~="table"then return nil end
if av==nil or aw~=#S.LIST then
av,aw={},#S.LIST
for _,row in ipairs(S.LIST)do
if row.bhv~=nil and av[row.bhv]==nil and cat.ROWS[row.key]~=nil then
av[row.bhv]=row.key
end
end
end
return cat.of(av[bhv])
end
function cat.shelves()
N()
local T={}
for _,f in ipairs(cat.FAMILIES)do T[f.key]={}end
local aJ={}
for _,key in ipairs(cat.ORDER)do
local row=cat.ROWS[key]
if row~=nil and T[row[1]]~=nil and not aJ[key]then
aJ[key]=true
table.insert(T[row[1]],key)
end
end
local late={}
for key,row in pairs(cat.ROWS)do
if not aJ[key]and T[row[1]]~=nil then late[#late+1]=key end
end
table.sort(late)
for _,key in ipairs(late)do table.insert(T[cat.ROWS[key][1]],key)end
local out={}
for _,f in ipairs(cat.FAMILIES)do
if#T[f.key]>0 then
out[#out+1]={name=f.name,keys=T[f.key],hidden=f.hidden==true or nil,
tab=f.tab,family=f.key}
end
end
return out
end
function cat.publish_shelves()
local F=OF.forge
if F==nil then return false end
F.CATEGORIES=cat.shelves()
return true
end
function cat.tab_of_view(a5)
for _,t in ipairs(cat.TABS)do
if t.key==a5 then return t end
end
return nil
end
function cat.shelves_of(tab)
local F=OF.forge
local out={}
for _,shelf in ipairs(F~=nil and F.CATEGORIES or{})do
if shelf.tab==tab and not shelf.hidden then out[#out+1]=shelf end
end
return out
end
cat.WORLDS={
{key="bob",name="Bob-omb Battlefield"},
{key="wf",name="Whomp's Fortress"},
{key="jrb",name="Jolly Roger Bay"},
{key="ccm",name="Cool, Cool Mountain"},
{key="bbh",name="Big Boo's Haunt"},
{key="hmc",name="Hazy Maze Cave"},
{key="lll",name="Lethal Lava Land"},
{key="ssl",name="Shifting Sand Land"},
{key="ddd",name="Dire, Dire Docks"},
{key="sl",name="Snowman's Land"},
{key="wdw",name="Wet-Dry World"},
{key="ttm",name="Tall, Tall Mountain"},
{key="thi",name="Tiny-Huge Island"},
{key="ttc",name="Tick Tock Clock"},
{key="rr",name="Rainbow Ride"},
{key="castle_grounds",name="Castle grounds"},
{key="castle_inside",name="Inside the castle"},
{key="bitdw",name="Bowser in the Dark World"},
{key="bitfs",name="Bowser in the Fire Sea"},
{key="bowser",name="Bowser's arenas"},
{key="totwc",name="Tower of the Wing Cap"},
{key="cotmc",name="Cavern of the Metal Cap"},
{key="moat",name="Vanish Cap under the Moat"},
{key="cut",name="Cut from the game"},
}
cat.WORLD={
goomba="bob",bobomb="bob",koopa="bob",bully="lll",chillbully="sl",chuckya="wdw",
spiny="thi",pokey="ssl",spindrift="ccm",blizzard="ccm",scuttlebug="bbh",heaveho="wdw",
moneybag="sl",montymole="hmc",whomp="wf",thwomp="wf",chainchomp="bob",piranha="wf",
firepiranha="thi",amp="ssl",homingamp="ssl",bulletbill="wf",swoop="hmc",flyguy="ssl",
lakitu="thi",snufit="hmc",klepto="ssl",boo="bbh",mrI="bbh",bookend="bbh",
piano="bbh",chair="bbh",unagi="jrb",bubba="thi",skeeter="wdw",bub="jrb",clam="jrb",
coin="bob",bluecoin="ccm",redcoin="bob",coins="bob",["1up"]="bob",["1upwalk"]="bob",
heart="bob",wingcap="totwc",box="bob",smallbox="bob",exclam="bob",metalbox="wdw",
shell="bob",waterbomb="bob",bowling="bob",checkplat="bitdw",floatplat="wdw",raft="jrb",
kickboard="wf",tumbling="bbh",drumroll="lll",logwide="ttm",rockblock="lll",
sinkplat="bitfs",tugplat="bbh",tiltplat="lll",meshplat="lll",elevator="hmc",
arrowlift="wdw",towerlift="wf",rrlift="rr",checkers="bob",ferris="bitdw",
cageplat="bitfs",ttclift="ttc",seesaw="bob",swingplat="rr",octaplat="rr",hexring="lll",
ttccog="ttc",ttcgear="ttc",ttcsolid="ttc",ttctread="ttc",ttcpend="ttc",ttcbar="ttc",
ttcpit="ttc",ttcspin="ttc",fire="lll",firespitter="hmc",flamejet="bbh",fireball="lll",
firebar="lll",firebridge="rr",lavaplat="bowser",toxbox="ssl",tweester="ssl",
snowvent="sl",grindel="ssl",grindelh="ssl",spindel="ssl",boulder="hmc",pillar="jrb",
trapdoor="castle_inside",fallwall="lll",risewall="ssl",squishplat="bitfs",donut="rr",
mips="castle_inside",yoshi="castle_grounds",penguin="ccm",tree="bob",
cannon="castle_grounds",pole="wf",woodpost="bob",purpleswitch="bitdw",capswitch="totwc",
blueswitch="wf",warppipe="thi",scuttlenest="hmc",ukiki="ttm",fwoosh="ttm",
bookshelf="bbh",sushi="ddd",jetstream="jrb",fish="jrb",hidden1up="bob",
trigger1up="bob",["1upslide"]="ccm",hiddenblue="wf",runbluecoin="ccm",metalcap="cotmc",
vanishcap="moat",crazybox="bbh",firepyramid="bitfs",rockplat="lll",bobsquares="lll",
hexmesh="lll",drawbridge="lll",slideplat="rr",wallslide="wf",wdwraft="wdw",
bbcannon="wf",wftower="wf",hiddenplat="wdw",abfplat="bitfs",steerplat="hmc",
squarepath="bitdw",expresslift="wdw",turnplat="wf",hexplat="lll",woodspin="wf",
torch="bbh",pitball="bob",bombcannon="bob",bombdrop="bob",snowwind="sl",coffins="bbh",
largebomp="wf",smallbomp="wf",buddy="bob",toad="castle_inside",giantpole="wf",
hiddenswitch="wdw",door="castle_inside",towerdoor="wf",wallleft="wf",wallright="wf",
birds="castle_grounds",butterfly="castle_grounds",butterflies="castle_grounds",
castleflag="castle_grounds",hourhand="castle_inside",minutehand="castle_inside",
pendulum="castle_inside",pillarbase="jrb",bayrock="jrb",cruiserwing="rr",seaweed="jrb",
shippart="jrb",sunkenship="jrb",watermist="castle_grounds",trampoline="cut",
betachest="cut",betakey="cut",betaflame="cut",iceplate="cut",fakestar="cut",
betashell="cut",
}
function cat.world_shelves()
local F=OF.forge
local ad,rest={},{}
for _,shelf in ipairs(F~=nil and F.CATEGORIES or{})do
if not shelf.hidden and(shelf.tab=="game"or shelf.tab=="cut")then
for _,key in ipairs(shelf.keys)do
local w=cat.WORLD[key]
if w~=nil then
ad[w]=ad[w]or{}
table.insert(ad[w],key)
else
rest[#rest+1]=key
end
end
end
end
local out={}
local a6=OF.romhack
for i,w in ipairs(cat.WORLDS)do
if ad[w.key]~=nil then
local name=w.name
if i<=15 and a6~=nil and type(a6.course_name)=="function"then
local ok,am=pcall(a6.course_name,i)
if ok and type(am)=="string"and am~=""then name=am end
end
out[#out+1]={name=name,keys=ad[w.key],world=w.key}
end
end
if#rest>0 then out[#out+1]={name="Anywhere",keys=rest}end
return out
end
cat.HACK_KEY="^hk_(%d+)_(%d+)$"
cat.hackSeen=cat.hackSeen or{}
cat.hackOrder=cat.hackOrder or{}
function cat.hack_on()
local a7=OF.romhack
return a7~=nil and type(a7.active)=="function"and a7.active()==true
end
local X=nil
function cat.own_prefix()
if X~=nil then return X end
local a8=OF.romhack
local own=a8~=nil and type(a8.scan)=="function"and a8.scan().own or nil
local mods=rawget(_G,"gActiveMods")
local mod=(type(own)=="number"and own>=0 and mods~=nil)and mods[own]or nil
if mod==nil or type(mod.name)~="string"then return nil end
local out,aE={"bhv"},true
for ch in string.gmatch(mod.name,".")do
if ch:match("%d")then out[#out+1]=ch;aE=true
elseif ch:match("%u")then out[#out+1]=ch;aE=false
elseif ch:match("%l")then out[#out+1]=aE and ch:upper()or ch;aE=false
else aE=true end
end
X=table.concat(out).."Custom"
return X
end
cat.OWN_NAMED={"of ","of_","water2 "}
cat.NOT_THINGS={"studio_"}
function cat.hack_bhv(id)
if type(id)~="number"or type(id_bhv_max_count)~="number"or id<id_bhv_max_count then return false end
if OF.ownBhv~=nil and OF.ownBhv[id]then return false end
local name=OF.util.optional("get_behavior_name_from_id",nil,id)
if type(name)=="string"then
local aF=cat.own_prefix()
if aF~=nil and string.sub(name,1,#aF)==aF then return false end
local low=string.lower(name)
for _,p in ipairs(cat.OWN_NAMED)do
if string.sub(low,1,#p)==p then return false end
end
for _,p in ipairs(cat.NOT_THINGS)do
if string.sub(low,1,#p)==p then return false end
end
end
return true
end
function cat.hack_name(bhv)
local raw=OF.util.optional("get_behavior_name_from_id",nil,bhv)
raw=type(raw)=="string"and raw or""
local hack=OF.util.asks(OF.romhack,"name")and OF.romhack.name()or nil
if type(hack)~="string"or hack==""then hack=OF.lang.t("Romhack")end
local n=string.match(raw,"Custom(%d+)$")
if n~=nil then return OF.lang.fill("@ object @",hack,tonumber(n))end
local plain=string.gsub(raw,"^bhv","")
if plain~=""then return plain end
return OF.lang.fill("@ object",hack)
end
function cat.hack_row(key)
local b,m=string.match(tostring(key),cat.HACK_KEY)
b,m=tonumber(b),tonumber(m)
if b==nil or m==nil or m==0 or not cat.hack_bhv(b)then return nil end
return{key=key,name=cat.hack_name(b),bhv=b,model=m,family="hackobj",
tags="romhack hack custom"}
end
local function ah(bhv,model,world)
if not cat.hack_bhv(bhv)or type(model)~="number"or model==0 then return nil end
local key=string.format("hk_%.0f_%.0f",bhv,model)
if cat.hackSeen[key]==nil then
local S=OF.spawner
if S~=nil and type(S.find)=="function"and S.find(key)==nil then
local row=cat.hack_row(key)
if row==nil or type(S.add_row)~="function"then return nil end
S.add_row(row)
end
cat.hackSeen[key]={world=world}
cat.hackOrder[#cat.hackOrder+1]=key
end
return key
end
local function az()
local np=gNetworkPlayers[0]
if np==nil then return OF.lang.t("This level")end
local bb=OF.romhack
local name=OF.util.asks(bb,"level_name")and bb.level_name(np.currLevelNum,np.currAreaIndex)or nil
if type(name)~="string"or name==""then
local course=OF.util.optional("get_level_course_num",0,np.currLevelNum)
name=OF.util.optional("get_level_name",nil,course,np.currLevelNum,np.currAreaIndex)
end
if type(name)~="string"or name==""then return OF.lang.t("This level")end
return name
end
function cat.hack_key_of(object)
if object==nil or not cat.hack_on()then return nil end
local bhv=object.behavior~=nil and OF.util.optional("get_id_from_behavior",nil,object.behavior)or nil
if not cat.hack_bhv(bhv)then return nil end
local model=OF.util.optional("obj_get_model_id_extended",nil,object)
return ah(bhv,model,az())
end
function cat.hack_scan()
if not cat.hack_on()then return 0 end
local rh=OF.romhack
if type(rh.catalogue)=="function"then
local ok,rows=pcall(rh.catalogue)
if ok and type(rows)=="table"then
for _,r in ipairs(rows)do
if type(r)=="table"and cat.hack_bhv(r.bhv)then
local world=nil
for level in pairs(r.levels or{})do
world=world or(OF.util.asks(rh,"level_name")and rh.level_name(level)or nil)
end
ah(r.bhv,r.model,world or rh.name())
end
end
end
end
local world=az()
for list=0,(NUM_OBJ_LISTS or 13)-1 do
local o=OF.util.optional("obj_get_first",nil,list)
local guard=0
while o~=nil and guard<1500 do
guard=guard+1
if o.activeFlags~=0 and o.header.gfx.sharedChild~=nil then
local bhv=o.behavior~=nil and OF.util.optional("get_id_from_behavior",nil,o.behavior)or nil
if cat.hack_bhv(bhv)then
ah(bhv,OF.util.optional("obj_get_model_id_extended",nil,o),world)
end
end
o=OF.util.optional("obj_get_next",nil,o)
end
end
return#cat.hackOrder
end
function cat.hack_shelves()
cat.hack_scan()
local out,at={},{}
for _,key in ipairs(cat.hackOrder)do
local world=cat.hackSeen[key].world or OF.lang.t("This level")
if at[world]==nil then
out[#out+1]={name=world,keys={}}
at[world]=out[#out]
end
table.insert(at[world].keys,key)
end
return out
end
local function lower(s)return string.lower(tostring(s or""))end
function cat.is_tag(word)
if R==nil or aq~=cat.ROWS then
R,aq={},cat.ROWS
for _,f in ipairs(cat.FAMILIES)do J(R,f.tags)end
for _,row in pairs(cat.ROWS)do J(R,row[2])end
end
return R[word]==true
end
local function ao(a,b,cap)
if a==b then return 0 end
local la,lb=#a,#b
if la>lb then a,b,la,lb=b,a,lb,la end
if lb-la>cap then return cap+1 end
local before,ap=nil,{}
for j=0,lb do ap[j]=j end
for i=1,la do
local aL={[0]=i}
local best=i
local bd=string.byte(a,i)
for j=1,lb do
local bj=string.byte(b,j)
local step=ap[j-1]+((bd==bj)and 0 or 1)
if ap[j]+1<step then step=ap[j]+1 end
if aL[j-1]+1<step then step=aL[j-1]+1 end
if before~=nil and i>1 and j>1 and bd==string.byte(b,j-1)
and string.byte(a,i-1)==bj and before[j-2]+1<step then
step=before[j-2]+1
end
aL[j]=step
if step<best then best=step end
end
if best>cap then return cap+1 end
before,ap=ap,aL
end
return ap[lb]
end
cat.word_gap=ao
function cat.slips_allowed(word)
if#word<4 then return 0 end
if#word<7 then return 1 end
return 2
end
local function ax(word,key,aA,name,blurb)
if word==""then return 0 end
if string.sub(name,1,#word)==word then return 60 end
if string.find(name,"%f[%w]"..word:gsub("%p","%%%0"))~=nil then return 50 end
if string.find(name,word,1,true)~=nil then return 40 end
if aA~=nil then
if aA.tags[word]or aA.key==word then return 30 end
for tag in pairs(aA.tags)do
if#word>=3 and string.sub(tag,1,#word)==word then return 25 end
end
if not cat.is_tag(word)and string.find(lower(aA.familyName),word,1,true)~=nil then return 20 end
local tab=cat.tab_of_view(aA.tab)
if tab~=nil and(string.find(lower(tab.chip),word,1,true)~=nil
or string.find(lower(tab.name),word,1,true)~=nil)then return 15 end
end
if#word>=3 and string.find(blurb,word,1,true)~=nil then return 10 end
local cap=cat.slips_allowed(word)
if cap>0 then
local best=0
for had in string.gmatch(name,"[%w']+")do
if#had>=3 then
local gap=ao(word,had,cap)
if gap<=cap and 9-3*gap>best then best=9-3*gap end
end
end
if aA~=nil and best==0 then
for tag in pairs(aA.tags)do
if#tag>=4 and ao(word,tag,cap)<=cap then best=2 end
end
end
return best
end
return 0
end
cat.word_score=ax
local function aG(aX)
local words={}
for w in string.gmatch(lower(aX),"[%w']+")do words[#words+1]=w end
return words
end
local function aB(words,key,bf,name,blurb)
local total=0
for _,w in ipairs(words)do
local s=ax(w,key,bf,name,blurb)
if s==0 then return nil end
total=total+s
end
return total
end
function cat.search(aY)
local words=aG(aY)
if#words==0 then return{}end
local S,F=OF.spawner,OF.forge
local hits,aU={},{}
for _,shelf in ipairs(F~=nil and F.CATEGORIES or{})do
if not shelf.hidden then
for _,key in ipairs(shelf.keys)do
local a4=cat.of(key)
local entry=S~=nil and type(S.find)=="function"and S.find(key)or nil
if a4~=nil and entry~=nil and not aU[key]then
aU[key]=true
local name=lower(entry.name)
local blurb=lower(F.BLURBS~=nil and F.BLURBS[key]or"")
local total=aB(words,key,a4,name,blurb)
if total~=nil then hits[#hits+1]={key=key,score=total,name=name}end
end
end
end
end
table.sort(hits,function(a,b)
if a.score~=b.score then return a.score>b.score end
return a.name<b.name
end)
local out={}
for i,h in ipairs(hits)do out[i]=h.key end
return out
end
function cat.search_blocks(aZ)
local words=aG(aZ)
local out={}
if#words==0 then return out end
local S=OF.spawner
if S==nil then return out end
local aV={}
local function try(entry,a_)
if entry==nil or entry.key==nil or aV[entry.key]then return end
aV[entry.key]=true
local total=aB(words,entry.key,nil,lower(entry.name),lower(a_ or""))
if total~=nil then out[#out+1]={entry=entry,score=total,name=lower(entry.name)}end
end
for _,shelf in ipairs(S.BUILD_SHELVES or{})do
for _,key in ipairs(shelf.keys or{})do
local entry=type(S.build_find)=="function"and S.build_find(key)or nil
try(entry,shelf.name)
end
end
table.sort(out,function(a,b)
if a.score~=b.score then return a.score>b.score end
return a.name<b.name
end)
return out
end
function cat.count_all(aM)
return#cat.search(aM)+#cat.search_blocks(aM)
end
cat.RECENT_MOST=12
cat.FAV_MOST=48
cat.recent={}
cat.favs={}
cat.favList={}
local aI=false
local function ay(text)
local out={}
for key in string.gmatch(tostring(text or""),"[%w_]+")do out[#out+1]=key end
return out
end
function cat.load()
aI=true
if not OF.util.asks(OF.util,"stored")then return false end
cat.recent={}
for _,key in ipairs(ay(OF.util.stored("of_forgerecent","")))do
if#cat.recent<cat.RECENT_MOST then cat.recent[#cat.recent+1]=key end
end
cat.favs,cat.favList={},{}
for _,key in ipairs(ay(OF.util.stored("of_forgefav","")))do
if not cat.favs[key]and#cat.favList<cat.FAV_MOST then
cat.favs[key]=true
cat.favList[#cat.favList+1]=key
end
end
return true
end
local function ag()
if not aI then cat.load()end
end
function cat.note_placed(key)
if key==nil or cat.of(key)==nil or cat.of(key).hidden then return false end
ag()
for i=#cat.recent,1,-1 do
if cat.recent[i]==key then table.remove(cat.recent,i)end
end
table.insert(cat.recent,1,key)
while#cat.recent>cat.RECENT_MOST do table.remove(cat.recent)end
if OF.util.asks(OF.util,"store")then OF.util.store("of_forgerecent",table.concat(cat.recent," "))end
return true
end
function cat.recent_keys()
ag()
return cat.recent
end
function cat.is_fav(key)
ag()
return key~=nil and cat.favs[key]==true
end
function cat.fav_keys()
ag()
return cat.favList
end
function cat.toggle_fav(key)
ag()
if key==nil or cat.of(key)==nil then return nil end
if cat.favs[key]then
cat.favs[key]=nil
for i=#cat.favList,1,-1 do
if cat.favList[i]==key then table.remove(cat.favList,i)end
end
else
if#cat.favList>=cat.FAV_MOST then return nil end
cat.favs[key]=true
table.insert(cat.favList,key)
end
if OF.util.asks(OF.util,"store")then OF.util.store("of_forgefav",table.concat(cat.favList," "))end
return cat.favs[key]==true
end
cat.view="game"
cat.query=""
cat.QUERIES_MOST=6
cat.queries={}
local function aC(on)
local F=OF.forge
if F==nil then return end
F.pick_blocks=on==true and(type(F.build_count)~="function"or F.build_count()>0)
end
function cat.show_view(aK)
if aK=="blocks"then
aC(true)
return true
end
for _,v in ipairs(cat.VIEWS)do
if v.key==aK then
cat.view=aK
aC(false)
return true
end
end
return false
end
function cat.step_view(step)
local at=1
local now=(OF.forge~=nil and OF.forge.pick_blocks==true)and"blocks"or cat.view
for i,v in ipairs(cat.VIEWS)do
if v.key==now then at=i end
end
local n=#cat.VIEWS
local key=cat.VIEWS[((at-1+(step or 1))%n)+1].key
if key=="hack"and not cat.hack_on()then
key=cat.VIEWS[((at-1+2*(step or 1))%n)+1].key
end
cat.show_view(key)
return key
end
function cat.view_of_key(key)
local aW=cat.of(key)
if aW==nil or aW.hidden then return nil end
return aW.tab
end
function cat.search_for(ab,name)
ab=tostring(ab or""):gsub("^%s+",""):gsub("%s+$","")
cat.query=ab
cat.queryName=ab~=""and name or nil
cat.view="search"
if ab~=""then
for i=#cat.queries,1,-1 do
if cat.queries[i]==ab then table.remove(cat.queries,i)end
end
table.insert(cat.queries,1,ab)
while#cat.queries>cat.QUERIES_MOST do table.remove(cat.queries)end
end
return ab
end
local G,aD=nil,nil
function cat.chips()
ag()
if G~=nil and aD~=cat.hack_on()then G=nil end
if G==nil then
aD=cat.hack_on()
G={}
for _,v in ipairs(cat.VIEWS)do
if not v.hack or cat.hack_on()then
G[#G+1]={key=v.key,name=v.chip,tab=v.tab==true}
end
end
end
local blocks=OF.forge~=nil and OF.forge.pick_blocks==true
for _,ai in ipairs(G)do
if blocks then ai.on=ai.key=="blocks"else ai.on=ai.key==cat.view end
if ai.key=="recent"then ai.count=#cat.recent
elseif ai.key=="fav"then ai.count=#cat.favList end
end
return G
end
function cat.wants_chat()
local F,a0=OF.forge,OF.panel
if F~=nil and F.open==true then return true end
if a0==nil or a0.open~=true or a0.page==nil or type(a0.forge_page)~="function"then return false end
if a0.TRAVEL_PAGES~=nil and a0.TRAVEL_PAGES[a0.page]then return false end
return a0.forge_page(a0.page)==true
end
function cat.notice(aN,n)
if n==1 then return"Search: "..aN.." - 1 result"end
return"Search: "..aN.." - "..tostring(n).." results"
end
cat.CLEAR_HINT="Clear it: type /f on its own, or press Clear the search"
function cat.find_chat(aO)
local aQ,F=OF.panel,OF.forge
aO=tostring(aO or""):gsub("^%s+",""):gsub("%s+$","")
if aQ==nil or F==nil or type(aQ.go)~="function"then return false end
if aO==""then
cat.search_for("")
if aQ.open and aQ.page=="forgepick"and type(aQ.rebuild)=="function"then aQ.rebuild()end
OF.notify.show("Search cleared","info",3)
return true
end
local aP=cat.search_for(aO)
F.pick_blocks=false
F.slotEdit=nil
if type(aQ.show)=="function"and not aQ.open then aQ.show()end
aQ.go("forgepick")
if type(aQ.rebuild)=="function"then aQ.rebuild()end
local n=cat.count_all(aP)
OF.notify.show(cat.notice(aP,n),n>0 and"info"or"warn",4)
return true
end
cat.ORDER={
"ball","car","plane","tank","gunship","skateboard","catapult","mountgun",
"onoff","triblock","stage","flippanel",
"starsling","clearpipe","mvsnake","mvsnakelong",
"cage",
"knight","dancer","mech","spider",
"jukebox",
"charbox","wpnpickup",
"ausource","augate","aulamp","audoor","aupiston","audispense","autone","auonoff",
"aubelt","auboost","ausignal","auactuate","autrap","aupower",
"poolblock","fxzone","lamp","soundspot",
"cab_snake","cab_bricks","cab_neon","cab_paddle","cab_gleam","cab_volley","cab_prism","pinball","halloffame",
"logic",
"goomba","bobomb","koopa","bully","chillbully","chuckya","spiny","pokey","spindrift",
"blizzard","scuttlebug","heaveho","moneybag","montymole","whomp","thwomp","chainchomp",
"piranha","firepiranha",
"kingbobomb","whompking","bigbully","bigchill","wiggler","bowser","finalbowser","bowserbomb",
"amp","homingamp","bulletbill","swoop","flyguy","lakitu","snufit","klepto","boo",
"mrI","bookend","piano","chair",
"unagi","bubba","skeeter","bub","clam",
"coin","bluecoin","redcoin","coins","1up","1upwalk","heart","wingcap",
"box","smallbox","exclam","metalbox","shell","waterbomb","bowling",
"checkplat","floatplat","raft","kickboard","tumbling","drumroll","logwide","rockblock",
"sinkplat","tugplat","tiltplat","meshplat",
"elevator","arrowlift","towerlift","rrlift","checkers","ferris","cageplat","ttclift",
"seesaw","swingplat","octaplat","hexring","ttccog","ttcgear","ttcsolid","ttctread",
"ttcpend","ttcbar","ttcpit","ttcspin",
"fire","firespitter","flamejet","fireball","firebar","firebridge","lavaplat","toxbox",
"tweester","snowvent",
"grindel","grindelh","spindel","boulder","pillar","trapdoor","fallwall","risewall",
"squishplat","donut",
"mips","yoshi","penguin","tree","cannon","pole","woodpost",
"purpleswitch","capswitch","blueswitch","warppipe",
"scuttlenest","ukiki","fwoosh","bookshelf","sushi","jetstream","fish","hidden1up",
"trigger1up","1upslide","hiddenblue","runbluecoin","metalcap","vanishcap","crazybox","firepyramid",
"rockplat","bobsquares","hexmesh","drawbridge","slideplat","wallslide","wdwraft","bbcannon",
"wftower","hiddenplat","abfplat","steerplat","squarepath","expresslift","turnplat","hexplat",
"woodspin","torch","pitball","bombcannon","bombdrop","snowwind","coffins","largebomp","smallbomp",
"buddy","toad","giantpole","hiddenswitch","door","towerdoor","wallleft","wallright","birds",
"butterfly","butterflies","castleflag","hourhand","minutehand","pendulum","pillarbase","bayrock",
"cruiserwing","seaweed","shippart","sunkenship","watermist",
"trampoline","betachest","betakey","betaflame","iceplate","fakestar","betashell",
}
cat.publish_shelves()
function cat.ready()
return true
end
