OF=OF or{}
OF.powerups=OF.powerups or{}
local G=OF.powerups
local aA=OF.bind("obj_get_first")
local aI=OF.bind("obj_get_next")
local N=OF.bind("obj_get_first_with_behavior_id")
local O=OF.bind("obj_get_next_with_same_behavior_id")
local ai=OF.bind("obj_get_first_with_behavior_id_and_field_s32")
local J=OF.bind("network_global_index_from_local")
local aN=OF.bind("sync_object_is_owned_locally",true)
local a9=OF.bind("get_global_timer",0)
local a1=OF.bind("find_floor_height")
local cp=OF.bind("find_water_level")
local aj=OF.bind("collision_find_surface_on_ray")
local aT=OF.bind("atan2s")
local aU=OF.bind("obj_scale")
local bN=OF.bind("obj_scale_xyz")
local cc=OF.bind("obj_set_billboard")
G.PACKET_ASK="giveask"
G.PACKET="give"
local eq=0x880
local function f6(o)end
G.LENGTHS={0.25,0.5,1,2,4,8}
G.LENGTH_NAMES={
"a quarter as long","half as long","as long as the game gives",
"twice as long","four times as long","eight times as long",
}
G.AMOUNTS={1,5,10,25,50,100}
G.KINDER={good=3}
function G.kindness(kind)
return G.KINDER[kind]or 1
end
G.howLong=3
G.amount=6
G.stays=G.stays or{}
local function aR(value,list,fallback)
value=tonumber(value)
if value==nil then return fallback end
value=math.floor(value)
if value<1 or value>#list then return fallback end
return value
end
G.amounts=G.amounts or{}
function G.amount_of(key)
return aR(G.amounts[key],G.AMOUNTS,G.amount)
end
function G.set_row_amount(key,index)
if type(key)~="string"then return false end
G.amounts[key]=aR(index,G.AMOUNTS,G.amount_of(key))
return true
end
function G.on_menu(entry)
return type(entry)=="table"and entry.menu~=false
end
local dq={}
function G.lock_key(key)
local k=dq[key]
if k==nil then
k="p."..tostring(key)
dq[key]=k
end
return k
end
function G.locked(key)
return OF.perms~=nil and type(OF.perms.locked)=="function"
and OF.perms.locked(G.lock_key(key))==true
end
function G.reset_options()
local moved=G.howLong~=3 or G.amount~=6
or next(G.amounts)~=nil
G.howLong,G.amount=3,6
G.amounts={}
return moved
end
function G.can_stay(entry)
local key=entry
if type(entry)=="table"then key=entry.key end
if type(key)~="string"then return false end
return G.HELD~=nil and G.HELD[key]~=nil
end
function G.staying(key)
if not G.can_stay(key)then return false end
return G.stays[key]==true
end
function G.set_stays(key,on)
if not G.can_stay(key)then return false end
G.stays[key]=on and true or false
return true
end
function G.settings(key)
local out={
ln=G.howLong,
am=key~=nil and G.amount_of(key)or G.amount,
fv=G.staying(key)and 1 or 0,
}
if key~=nil then out.st=G.step(key)end
return out
end
local function bR(dP)
if type(dP)~="table"then dP={}end
return aR(dP.ln,G.LENGTHS,3),
aR(dP.am,G.AMOUNTS,#G.AMOUNTS),
tonumber(dP.fv)==1
end
function G.settings_from(dQ)
local length,ht,g7=bR(dQ)
local step=nil
if type(dQ)=="table"then step=tonumber(dQ.st)end
local hand=type(dQ)=="table"and tonumber(dQ.hd)==1
return G.LENGTHS[length],G.AMOUNTS[ht],g7,step,
hand
end
function G.given_note(entry,f7)
if type(entry)~="table"then return nil end
local name=OF.lang.t(entry.name)
local length,hu,g8=bR(f7)
if entry.timed and g8 then
return OF.lang.fill("@, @",name,
OF.lang.t("until it is switched off"))
end
if entry.timed then
return OF.lang.fill("@, @",name,
OF.lang.t(G.LENGTH_NAMES[length]or""))
end
if entry.counted then
return OF.lang.fill("@, @ of them",name,
tostring(G.AMOUNTS[hu]))
end
local levels=G.step_list(entry.key)
if levels~=nil then
local at=G.clamp_step(entry.key,
type(f7)=="table"and tonumber(f7.st)or nil)
local f8=at~=nil and levels[at]or nil
if type(f8)=="table"and f8.name~=nil then
return OF.lang.fill("@, @",name,OF.lang.t(f8.name))
end
end
return name
end
function G.frames(base,scale,c8)
local want=math.floor((base or 0)*(scale or 1))
if want<1 then want=1 end
if c8~=nil and want>c8 then want=c8 end
return want
end
G.U16_MAX=65535
G.U8_MAX=255
G.SQUISH_MAX=254
G.GROUPS={
"Caps","Strength","Swung in the fists","Transformations","In the air","Powers","Gadgets",
"Bombs and grenades","Up close","Gear","Health","Lives and coins","Toys",
}
G.ACTION_GROUPS={
"Off the ground","Mischief","Punishment","What they lose",
}
G.GROUP_HELP={
["Caps"]="the three the game has, all of them at once, how long they last, and the way out of all of it",
["Strength"]="what somebody can do, rather than what can be done to them",
["Powers"]="one mechanism in six weathers - a thrown ball that attacks what it lands on",
["Gadgets"]="tools a swing fires instead of a punch - a hook, a crawling bomb, a flash, a boomerang, a rock",
["Bombs and grenades"]="seven to throw or plant - grenades, a molotov, a sticky bomb, a remote charge, a fan mine and smoke",
["Up close"]="seven that work at arm's length - a jar, a Chomp, boots, a drill, a water pack, a breath of fire and a hammer",
["Transformations"]="five shapes to take, one at a time - a giant, bunny ears, a boulder, a cat and heavy metal",
["Gear"]="three things a player has, granted for as long as the row is on",
["Health"]="the meter, both directions, and the hit that never lands",
["Lives and coins"]="the counters that go up, and the coin field underneath them",
["Toys"]="five to play with - a teleport ball, a spiked egg, eggs to toss, a ribbon that ties and a whirl well",
["Off the ground"]="everything that takes their feet off the floor",
["Made to move"]="an action put on them, as if they had pressed it themselves",
["Launched"]="thrown by something the level would have thrown them with",
["Thrown"]="thrown by somebody, the way the game throws players",
["Mischief"]="nothing that hurts - things they feel and nothing they keep",
["Nothing that touches them"]="their screen, their ears and their coins - and Mario exactly as he was",
["Pratfalls"]="a fall they did not ask for, and get straight back up from",
["Punishment"]="damage, and the four ways this menu can end a run",
["An ending of its own"]="deaths with a shape - each one looks like something that happened",
["What they lose"]="taking away what somebody already had",
["The cap itself"]="their hat, and where it ends up",
["Swung in the fists"]="seven tools held in the hand - a whistle, a ride, a watch, a vine, a pole, a rope and a spin",
["In the air"]="worn to leave the ground - a balloon, a bee, a propeller, a cloud, a cape and a glider",
}
function G.say_group_help(rows)
if type(rows)~="table"then return 0 end
local eO=0
for _,r in ipairs(rows)do
if r.heading==true and r.help==nil then
local hv=G.GROUP_HELP[OF.util.plain(r.text)]
if hv~=nil then
r.help=OF.lang.t(hv)
eO=eO+1
end
end
end
return eO
end
G.LIST={
{key="wing",name="Wing Cap",kind="good",group="Caps",
carry=true,
note="triple jump and fly - on until it is off"},
{key="wingspeed",name="Wing cap speed",kind="good",group="Caps",
kept=true,
note="how fast every wing-cap flight goes"},
{key="glide",name="Wings any time",kind="good",group="Caps",
carry=true,
note="a press of A in the air, and they fly - any time"},
{key="metal",name="Metal Cap",kind="good",group="Caps",
carry=true,
note="no damage, walk under water, sink - on until off"},
{key="vanish",name="Vanish Cap",kind="good",group="Caps",
carry=true,
note="through some walls, untouchable - on until off"},
{key="allcaps",name="All three caps",kind="good",group="Caps",
carry=true,
note="all three at once - the engine allows it"},
{key="nocap",name="Remove caps",kind="warn",group="Caps",
note="ends caps, suits and anything carried"},
{key="triple",name="The winged triple jump",kind="good",group="Strength",
kept=true,
note="Yoshi's spin jump on every bounce - press again to stop"},
{key="surf",name="Surfboard",kind="good",group="Strength",
note="water, lava and quicksand are all floor"},
{key="soar",name="Weightless flight",kind="good",group="Strength",carry=true,
note="point anywhere and go - take off with a triple jump"},
{key="owlwhistle",name="Owl whistle",kind="good",group="Swung in the fists",carry=true,
note="a swing calls an owl to carry you - A lets go"},
{key="bulletride",name="Bullet ride",kind="good",group="Swung in the fists",carry=true,
note="hold the swing to fly as a bullet - let go to hop off"},
{key="rewindwatch",name="Rewind watch",kind="good",group="Swung in the fists",carry=true,
note="a swing winds you 3 s back - two charges that refill"},
{key="grapplevine",name="Grappling vine",kind="good",group="Swung in the fists",carry=true,
note="hold the swing to swing on a vine - let go to fly on"},
{key="polevault",name="Pole vault",kind="good",group="Swung in the fists",carry=true,
note="swing while running - vault twice as high over walls"},
{key="ropespool",name="Rope spool",kind="good",group="Swung in the fists",carry=true,
note="swing at an edge - a rope down anybody can climb"},
{key="tornado",name="Tornado spin",kind="good",group="Swung in the fists",carry=true,
note="hold the swing to spin - lifts coins and players"},
{key="mega",name="Mega",kind="good",group="Transformations",
carry=true,
note="giant for 20 s - enemies and boxes break underfoot"},
{key="bunnyears",name="Bunny ears",kind="good",group="Transformations",
carry=true,
note="bunny ears - faster, higher jumps, no fall damage"},
{key="rockroll",name="Rock roll",kind="good",group="Transformations",
carry=true,
note="B curls you into a boulder and lets you out - roll over them, A jumps, Z bursts"},
{key="bellsuit",name="Bell suit",kind="good",group="Transformations",
carry=true,
note="a cat suit - climb walls, B pounces, Z runs on fours"},
{key="heavymetal",name="Super Heavy Metal",kind="good",group="Transformations",
carry=true,
note="solid metal - every landing, pound, punch and kick dents the level"},
{key="balloon",name="Balloon",kind="good",group="In the air",
carry=true,
note="mid-air A blows them up - steer, A rises, Z sinks"},
{key="bee",name="Bee",kind="good",group="In the air",
carry=true,
note="hold A mid-air to hover for 3 s - landing refills it"},
{key="propeller",name="Propeller",kind="good",group="In the air",
carry=true,
note="mid-air A spins them up - A slows the fall, Z drills"},
{key="cape",name="Cape",kind="good",group="In the air",
carry=true,
note="run to charge, hold A to take off - swoop ahead, pull back to climb, B spins"},
{key="glider",name="Glider",kind="good",group="In the air",
carry=true,
note="in the air, A opens a paraglider - the stick steers, dives and brakes"},
{key="fire",name="Fire",kind="good",group="Powers",carry=true,
note="every swing throws fire - players burn, ice melts"},
{key="ice",name="Ice",kind="good",group="Powers",carry=true,
note="every swing throws ice - players and enemies freeze"},
{key="gale",name="Bubble",kind="good",group="Powers",carry=true,
note="every swing throws a bubble - it lifts them away"},
{key="spark",name="Thunder",kind="good",group="Powers",carry=true,
note="every swing throws a jolt - players seize, enemies chain"},
{key="dream",name="Dream",kind="good",group="Powers",carry=true,
note="every swing throws a yawn - players nap, enemies doze"},
{key="hammer",name="Hammer",kind="good",group="Powers",carry=true,
note="each swing lobs a hammer - crouch and fire cannot burn"},
{key="grapplehook",name="Grapple",kind="good",group="Gadgets",carry=true,
note="every swing hooks the wall, pole or friend at the dot"},
{key="crawlbomb",name="Wall-crawling bomb",kind="good",group="Gadgets",carry=true,
note="every swing sets down a bomb that runs up walls"},
{key="flashbang",name="Flash bang",kind="good",group="Gadgets",carry=true,
note="every swing throws a flash - it blinds and stuns"},
{key="boomerang",name="Boomerang",kind="good",group="Gadgets",carry=true,
note="each swing throws a boomerang: stuns, fetches coins"},
{key="rock",name="Rolling rock",kind="good",group="Gadgets",carry=true,
note="each swing rolls a boulder that flattens what it meets"},
{key="shovegrenade",name="Shove grenade",kind="good",group="Bombs and grenades",carry=true,
note="hold the swing, let go to lob it - its bang throws them far"},
{key="grenade",name="Grenade",kind="good",group="Bombs and grenades",carry=true,
note="hold the swing, let go to throw it - L aims it"},
{key="molotov",name="Molotov",kind="good",group="Bombs and grenades",carry=true,
note="hold the swing, let go to throw it - it bursts into a patch of fire"},
{key="stickybomb",name="Sticky bomb",kind="good",group="Bombs and grenades",carry=true,
note="hold the swing, let go - it sticks where it lands and goes off"},
{key="remotecharge",name="Remote charge",kind="good",group="Bombs and grenades",carry=true,
note="throw it, swing again to set it off"},
{key="fanmine",name="Fan mine",kind="good",group="Bombs and grenades",carry=true,
note="set it down facing ahead - it blasts whoever walks into its beams"},
{key="smokeshell",name="Smoke shell",kind="good",group="Bombs and grenades",carry=true,
note="hold the swing, let go - a thick cloud that hides name tags"},
{key="suctionjar",name="Suction jar",kind="good",group="Up close",
carry=true,
note="hold the swing to suck in players, coins and stars"},
{key="chompchain",name="Chomp on a chain",kind="good",group="Up close",
carry=true,
note="a swing lets it circle you, the next one throws it"},
{key="dashboots",name="Dash boots",kind="good",group="Up close",
carry=true,
note="hold the swing to charge a dash - A leaps, walls bonk"},
{key="drill",name="Drill",kind="good",group="Up close",carry=true,
note="a swing digs in, the stick tunnels, B bursts up and hits"},
{key="waterpack",name="Water pack",kind="good",group="Up close",carry=true,
note="hold B in the air to hover on two jets while water lasts"},
{key="flamebreath",name="Flame breath",kind="good",group="Up close",carry=true,
note="a swing breathes fire that burns what it reaches"},
{key="hammerswing",name="Hammer swing",kind="good",group="Up close",carry=true,
note="a swing slams a big hammer down - it flattens players"},
{key="springheel",name="Spring heels",kind="good",
group="Gear",carry=true,
note="the ground pushes back harder every time they leave it"},
{key="wallgrip",name="Wall slide",kind="good",
group="Gear",carry=true,
note="a wall they lean on takes over from gravity"},
{key="feather",name="Feather fall",kind="good",group="Gear",
carry=true,
note="gravity takes less off them, however far they drop"},
{key="healfull",name="Fill their health",kind="good",group="Health",top=true,
note="the whole pie, and any damage still landing"},
{key="life",name="Extra life",kind="good",group="Lives and coins",
note="one, a handful, or up to the level's maximum"},
{key="coins",name="Hand them coins",kind="good",group="Lives and coins",counted=true,
note="stops one short, so the coin star survives"},
{key="double",name="Coin pickup multiplier",kind="good",
group="Lives and coins",carry=true,
note="every coin they pick up is worth two, or three"},
{key="pearl",name="Teleport ball",kind="good",
group="Toys",kept=true,
note="Z and D-pad right throws it - you land where it lands"},
{key="spikeegg",name="Spike egg",kind="good",group="Toys",carry=true,
note="a swing lobs a spiked egg - it hatches and hunts"},
{key="eggtoss",name="Egg toss",kind="good",group="Toys",carry=true,
note="hold the swing to aim, let go - it bursts where you aimed"},
{key="ribbonbeam",name="Ribbon beam",kind="good",group="Toys",carry=true,
note="a swing ties what it hits to you, the next ties the two"},
{key="whirlwell",name="Whirl well",kind="good",group="Toys",carry=true,
note="hold the swing for distance, let go - a vortex pulls things in"},
}
G.ACTIONS={
{key="moon",name="Send to the moon",kind="bad",group="Off the ground",
note="straight up, and the trip down is the joke"},
{key="knockup",name="Knock them off their feet",kind="warn",group="Off the ground",
note="the engine's own knockback, backwards"},
{key="spintop",name="Spin them into the air",kind="warn",group="Off the ground",
note="high up, and spinning all the way down"},
{key="toss",name="Throw them across the room",kind="warn",group="Off the ground",
note="at whoever is nearest, or straight ahead alone"},
{key="spring",name="Rubber legs",kind="warn",group="Off the ground",carry=true,
note="the floor lets go of them at every landing"},
{key="tripled",name="Send them up on a triple jump",kind="warn",
group="Off the ground",
note="high into the air, and the somersault on the way"},
{key="dive",name="Trip them into a dive",kind="warn",group="Off the ground",sub="Made to move",
note="head first across the room, into the slide"},
{key="backflip",name="Backflip them",kind="warn",group="Off the ground",sub="Made to move",
note="up and backwards, exactly as Z and A would"},
{key="sideflip",name="Side-flip them",kind="warn",group="Off the ground",sub="Made to move",
note="off sideways, the way the stick was pointing"},
{key="longjumped",name="Long-jump them",kind="warn",group="Off the ground",sub="Made to move",
note="with the run-up, so it is a jump and not a hop"},
{key="slidekick",name="Slide-kick them",kind="warn",group="Off the ground",sub="Made to move",
note="off across the floor on their side, kicking"},
{key="pound",name="Ground-pound them",kind="warn",group="Off the ground",sub="Made to move",
note="the spin, the drop, and whatever is underneath"},
{key="cannon",name="Fire them out of a cannon",kind="warn",group="Off the ground",sub="Launched",
note="out at a cannon's speed, and a quarter gravity"},
{key="updraught",name="Catch them in an updraught",kind="warn",group="Off the ground",sub="Launched",
note="a long way up, steerable, into a dive slide"},
{key="gust",name="Gust - and their hat with it",kind="warn",group="Off the ground",sub="Launched",
note="blown backwards - the engine takes the cap off"},
{key="ballbounce",name="Bounce them like a ball",kind="warn",group="Off the ground",sub="Launched",
note="three bounces, higher each time, then a slide"},
{key="pipe",name="Pop them out of a pipe",kind="warn",
group="Off the ground",sub="Launched",
note="gone for eleven frames, then up out of the floor"},
{key="spawnspin",name="Drop them in like a new arrival",kind="warn",
group="Off the ground",sub="Launched",
note="straight up, spinning, and back down where they stood"},
{key="thrown",name="Throw them the way Chuckya does",kind="warn",group="Off the ground",sub="Thrown",
note="forwards and spinning, and the ground stops it"},
{key="wallkick",name="Wall-kick them off nothing",kind="warn",group="Off the ground",sub="Thrown",
note="the kick, three times its own height, with no wall"},
{key="jumpkick",name="Jump kick",kind="warn",group="Off the ground",sub="Thrown",
note="the flying kick, and it really is an attack"},
{key="thrownback",name="Throw them over backwards",kind="warn",
group="Off the ground",sub="Thrown",
note="the same throw as the one above, the other way"},
{key="bonk",name="Bonk them off nothing",kind="warn",
group="Off the ground",sub="Thrown",
note="a wall that was not there - they pick themselves up"},
{key="planted",name="Plant them in the ground",kind="warn",group="Mischief",
note="stuck to the knees - mashing A digs them out"},
{key="sleep",name="Send them to sleep",kind="warn",group="Mischief",
note="a yawn, and then they are out cold"},
{key="flatten",name="Flatten",kind="warn",group="Mischief",
timed=true,
note="eight seconds of pancake - slow, no B, no Z"},
{key="freeze",name="Freeze them",kind="bad",group="Mischief",
timed=true,
note="the controller unplugged - nothing they press lands"},
{key="shakescreen",name="Shake their screen",kind="warn",
group="Mischief",sub="Nothing that touches them",
note="the floor is fine - only the camera moves"},
{key="fanfare",name="Play them a fanfare",kind="good",
group="Mischief",sub="Nothing that touches them",
note="the star jingle and nothing else - well done"},
{key="repel",name="Coins run from them",kind="bad",
group="Mischief",sub="Nothing that touches them",timed=true,
note="the pull reversed, until the timer runs out"},
{key="headfirst",name="Plant them head first",kind="warn",group="Mischief",sub="Pratfalls",
note="upside down to the shoulders - A digs them out"},
{key="bottomfirst",name="Plant them on their bottom",kind="warn",group="Mischief",sub="Pratfalls",
note="the pound landing, without the pound - longer"},
{key="shockbounce",name="Bounce them on the spot",kind="warn",group="Mischief",sub="Pratfalls",
note="Bowser's shockwave hop - six bounces, no damage"},
{key="slide",name="Send them sliding",kind="warn",group="Mischief",sub="Pratfalls",
note="on their backside or their face - the slope picks"},
{key="flatback",name="Put them flat on their back",kind="warn",
group="Mischief",sub="Pratfalls",
note="the big hit's landing, without the hit"},
{key="shock",name="Zap",kind="bad",group="Punishment",
note="the shock stun - deadly on the last wedge"},
{key="burn",name="Set alight",kind="bad",group="Punishment",
note="burns until it burns out - water puts it out"},
{key="eject",name="Eject them",kind="bad",group="Punishment",
note="thrown out the way a level's exit throws you"},
{key="lavatoss",name="Lava launch",kind="bad",group="Punishment",
note="the lava throw, damage and all - Metal is free"},
{key="boom",name="Blow them up",kind="bad",group="Punishment",
note="a bob-omb blast without the bob-omb"},
{key="firework",name="Send them up as a firework",kind="bad",
group="Punishment",ends=true,
note="alight, up, a bang at the top, and gone"},
{key="wound",name="Drain their health",kind="bad",group="Punishment",
steps="wedges",
note="whole wedges, drained rather than dropped"},
{key="bubbleput",name="Quick death",kind="bad",group="Punishment",sub="An ending of its own",
ends=true,
note="costs a life and floats them until popped"},
{key="sink",name="Suck them under",kind="bad",group="Punishment",sub="An ending of its own",ends=true,
note="six seconds down, then the quicksand ending"},
{key="standing",name="Drop them where they stand",kind="bad",group="Punishment",sub="An ending of its own",ends=true,
note="the fall-over death - eighty frames of it"},
{key="electro",name="Electrocute them",kind="bad",group="Punishment",sub="An ending of its own",ends=true,
note="the shortest ending the game has - forty-three frames"},
{key="suffocate",name="Take their air",kind="bad",group="Punishment",sub="An ending of its own",ends=true,
note="the gas-cave ending, and the slowest of the three"},
{key="pop",name="Pop their bubble",kind="good",group="Punishment",sub="An ending of its own",
note="only somebody actually in one - no life back"},
{key="takelife",name="Take a life",kind="bad",group="What they lose",
note="one off the counter, never below zero"},
{key="takecoins",name="Empty their pockets",kind="bad",group="What they lose",
note="takes every coin they carry - the coin star comes back"},
{key="spillcoins",name="Empty their pockets onto the floor",
kind="bad",group="What they lose",
note="up to five hit the floor, and each one pays the lobby"},
{key="dropit",name="Make them drop everything",kind="warn",group="What they lose",
note="what they hold and what they ride - the cap is a stop"},
{key="capoff",name="Knock their cap into their hands",kind="warn",group="What they lose",sub="The cap itself",
note="off the head, carried - everything hurts more"},
{key="blowcap",name="Blow their cap away",kind="warn",group="What they lose",sub="The cap itself",
note="it lands somewhere - they have to fetch it"},
{key="capback",name="Put their cap back on",kind="good",group="What they lose",sub="The cap itself",
note="undoes both rows above, and no save write"},
}
G.EVERY={}
for _,entry in ipairs(G.LIST)do
table.insert(G.EVERY,entry)
end
for _,entry in ipairs(G.ACTIONS)do
table.insert(G.EVERY,entry)
end
function G.coins_without_eating_the_star(m,jm)
local want=(m.numCoins or 0)+jm
local need=gLevelValues.coinsRequiredForCoinStar
if type(need)~="number"or need<=0 then return want end
local course=OF.util.optional("get_level_course_num",nil,
gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currLevelNum or 0)
local dR=15
if type(course)~="number"or course<COURSE_MIN or course>dR then
return want
end
if m.numCoins<need and want>=need then return need-1 end
return want
end
function G.find(key)
for _,entry in ipairs(G.EVERY)do
if entry.key==key then return entry end
end
return nil
end
local function bS(f9)
if gLevelValues==nil then return 1800 end
if f9==MARIO_WING_CAP then return gLevelValues.wingCapDuration or 1800 end
if f9==MARIO_METAL_CAP then return gLevelValues.metalCapDuration or 1800 end
if f9==MARIO_VANISH_CAP then return gLevelValues.vanishCapDuration or 1800 end
return 1800
end
local function bs(value,bit)
if OF.util.has_flag(value,bit)then return value end
return value+bit
end
local function bh(value,bit)
if OF.util.has_flag(value,bit)then return value-bit end
return value
end
local function dS(m,hw,scale,iE)
m.flags=bh(m.flags,MARIO_CAP_IN_HAND)
m.flags=bs(m.flags,hw)
m.flags=bs(m.flags,MARIO_CAP_ON_HEAD)
local duration=G.frames(bS(hw),scale or 1,
G.U16_MAX)
if duration>m.capTimer then m.capTimer=duration end
if not iE then OF.sounds.play(SOUND_MENU_STAR_SOUND)end
end
local aF=nil
local cf=false
function G.round_takes_caps()
if OF.groups.free_here()then return false end
if OF.util.asks(OF.rules,"rounds_keep_handouts")
and OF.rules.rounds_keep_handouts()then
return false
end
return true
end
local function cq(m)
for _,eP in ipairs({MARIO_WING_CAP,MARIO_METAL_CAP,MARIO_VANISH_CAP})do
if eP~=nil and OF.util.has_flag(m.flags or 0,eP)
and not OF.util.intangible_borrowed(eP)then
return eP
end
end
return nil
end
function G.held_cap()
if aF==nil then return nil end
return aF.flag,aF.frames
end
function G.cap_round_update()
local now=G.round_takes_caps()
if now==cf then return false end
cf=now
local m=gMarioStates[0]
if m==nil then aF=nil;return false end
if now then
local hx=cq(m)
local left=m.capTimer or 0
if hx==nil or left<=1 then aF=nil;return false end
aF={flag=hx,frames=left}
m.capTimer=1
return true
end
local put=aF
aF=nil
if put==nil then return false end
local full=bS(put.flag)
local scale=full>0 and(put.frames/full)or 1
dS(m,put.flag,scale,true)
return true
end
G.SQUISH_FRAMES=240
G.FREEZE_FRAMES=90
G.SUIT_FRAMES=30*20
G.MOON_HEIGHT=12000
G.MOON_HEIGHTS={1500,3800,G.MOON_HEIGHT}
function G.moon(m,step)
local jn=G.MOON_HEIGHTS[G.clamp_step("moon",step)or 3]
or G.MOON_HEIGHT
if not OF.util.place_player(m.playerIndex or 0,
m.pos.x,m.pos.y+jn,m.pos.z)then
return
end
m.vel.x=0
m.vel.y=0
m.vel.z=0
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL,0)
end
function G.winged_triple_jump(m)
if m==nil then return false end
m.specialTripleJump=1
return true
end
function G.set_triple_byte(m,v)
if m==nil then return false end
m.specialTripleJump=v
return true
end
function G.pop_bubble(m)
if m==nil then return false end
if m.action~=ACT_BUBBLED then return false end
if mario_pop_bubble==nil then return false end
mario_pop_bubble(m)
return true
end
local cF=127
function G.lives_to_the_top(m)
if m==nil then return false end
local top=nil
if gLevelValues~=nil then top=gLevelValues.maxLives end
if type(top)~="number"or top<=0 then return false end
if top>cF then top=cF end
if m.numLives>=top then return false end
m.numLives=top
return true
end
function G.take_a_life(m)
if m==nil then return false end
if m.numLives<=0 then return false end
m.numLives=m.numLives-1
return true
end
function G.knock_the_cap_off(m)
if m==nil then return false end
m.flags=bh(m.flags,MARIO_CAP_ON_HEAD)
m.flags=bs(m.flags,MARIO_CAP_IN_HAND)
return true
end
G.FLATTEN_VALUES={}
for _,scale in ipairs(G.LENGTHS)do
G.FLATTEN_VALUES[
G.frames(G.SQUISH_FRAMES,scale,G.SQUISH_MAX)]=true
end
function G.is_their_flatten(value)
return G.FLATTEN_VALUES[value]==true
end
function G.flatten(m,scale)
if m==nil then return false end
local want=G.frames(G.SQUISH_FRAMES,scale or 1,
G.SQUISH_MAX)
if want>(m.squishTimer or 0)then m.squishTimer=want end
return true
end
function G.freeze(m,scale)
if m==nil then return false end
local want=G.frames(G.FREEZE_FRAMES,scale or 1,
G.U8_MAX)
if want>(m.freeze or 0)then m.freeze=want end
return true
end
function G.zap(m)
if m==nil then return false end
local bT=OF.act.of(m)or 0
if ACT_WATER_SHOCKED~=nil
and(OF.util.has_flag(bT,ACT_FLAG_SWIMMING)
or OF.util.has_flag(bT,ACT_FLAG_METAL_WATER))then
set_mario_action(m,ACT_WATER_SHOCKED,0)
return true
end
local fk=OF.util.has_flag(bT,ACT_FLAG_AIR)
or OF.util.has_flag(bT,ACT_FLAG_ON_POLE)
or OF.util.has_flag(bT,ACT_FLAG_HANGING)
set_mario_action(m,ACT_SHOCKED,fk and 0 or 1)
return true
end
function G.set_alight(m)
if m==nil or m.marioObj==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
if(m.waterLevel or-10000)-m.pos.y>50 then return false end
local eA=ACT_BURNING_JUMP
if ACT_BURNING_FALL~=nil
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
and(tonumber(m.vel~=nil and m.vel.y)or 0)<=0 then
eA=ACT_BURNING_FALL
end
m.marioObj.oMarioBurnTimer=0
set_mario_action(m,eA,1)
return true
end
local dD=id_bhvExplosion or 161
local cG=E_MODEL_EXPLOSION or 47
function G.blow_up(m)
if m==nil then return false end
if spawn_non_sync_object==nil then return false end
local blast=OF.slots.spawn_non_sync(dD,cG,
m.pos.x,m.pos.y+60,m.pos.z,f6)
if blast~=nil and OF.util.asks(OF.warp,"land_leave")then OF.warp.land_leave(blast)end
return blast~=nil
end
G.FUSE_SECONDS=12
G.FUSE_FRAMES=G.FUSE_SECONDS*30
G.FUSE_WARN_FRAMES=3*30
G.fuse=G.fuse or nil
function G.fuse_stop()
local names=(G.STEPS.boom or{}).names
return names~=nil and#names or 1
end
function G.light_the_fuse(m)
if m==nil then return false end
if G.fuse~=nil then return false,"That fuse is already lit."end
G.fuse=G.FUSE_FRAMES
OF.sounds.play(SOUND_GENERAL_SHORT_STAR)
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Lit. Ground pound to put it out.","warn")
end
return true
end
function G.fuse_left()
return G.fuse or 0
end
function G.put_the_fuse_out(jo)
if G.fuse==nil then return false end
G.fuse=nil
if jo and OF.util.asks(OF.notify,"show")then
OF.notify.show("Fuse out.","good")
end
return true
end
function G.fuse_update(m)
if G.fuse==nil then return false end
if m==nil then return false end
if not OF.groups.free_here()then
G.put_the_fuse_out(false)
return true
end
local fm=OF.act.of(m)or 0
if OF.util.action_group(fm)
==OF.util.action_group(ACT_GROUP_CUTSCENE)then
G.put_the_fuse_out(false)
return true
end
if ACT_GROUND_POUND_LAND~=nil and fm==ACT_GROUND_POUND_LAND then
G.put_the_fuse_out(true)
return true
end
G.fuse=G.fuse-1
if G.fuse==G.FUSE_WARN_FRAMES
and OF.util.asks(OF.notify,"show")then
OF.notify.show("The fuse is nearly gone.","bad")
end
if G.fuse>0 then return true end
G.fuse=nil
G.blow_up(m)
return true
end
G.HURT_PER_WEDGE=4
function G.wound(m,hy)
if m==nil then return false end
local want=(m.hurtCounter or 0)
+G.HURT_PER_WEDGE*(tonumber(hy)or 1)
if want>G.U8_MAX-1 then want=G.U8_MAX-1 end
if want<=(m.hurtCounter or 0)then return false end
m.hurtCounter=want
return true
end
function G.suck_under(m)
if m==nil then return false end
if ACT_QUICKSAND_DEATH==nil then return false end
local cH=OF.act.of(m)or 0
if OF.util.has_flag(cH,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(cH,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(cH,ACT_FLAG_ON_POLE)then return false end
if OF.util.has_flag(cH,ACT_FLAG_HANGING)then return false end
m.quicksandDepth=0.0
set_mario_action(m,ACT_QUICKSAND_DEATH,0)
return true
end
G.ENDINGS={
standing="ACT_STANDING_DEATH",
electro="ACT_ELECTROCUTION",
suffocate="ACT_SUFFOCATION",
}
local function fo(m,name)
local dT=OF.act.of(m)or 0
if OF.util.has_flag(dT,ACT_FLAG_SWIMMING)then
return ACT_WATER_DEATH,false
end
if OF.util.has_flag(dT,ACT_FLAG_ON_POLE)
or OF.util.has_flag(dT,ACT_FLAG_HANGING)then
return _G[name],true
end
return _G[name],false
end
function G.end_them(m,key)
if m==nil then return false end
local name=G.ENDINGS[key]
if name==nil then return false end
local dU,iF=fo(m,name)
if type(dU)~="number"then return false end
if iF and drop_and_set_mario_action~=nil then
drop_and_set_mario_action(m,dU,0)
else
set_mario_action(m,dU,0)
end
return true
end
G.FIREWORK_ARG=2
G.LAVA_BOOST_GRAVITY=3.2
G.FIREWORK_LIFT=200.0
G.FIREWORK_FRAMES=
math.ceil(G.FIREWORK_LIFT/G.LAVA_BOOST_GRAVITY)
local bA={}
local ba={}
function G.firework_burst(m)
if m==nil then return false end
G.blow_up(m)
if m.playerIndex~=0 then return true end
m.forwardVel=0
m.vel.x,m.vel.y,m.vel.z=0,0,0
set_mario_action(m,ACT_EATEN_BY_BUBBA,G.FIREWORK_ARG)
return true
end
G.FIREWORK_VANISH_FRAMES=60
function G.firework_update(m)
if m==nil then return end
local index=m.playerIndex
if index==nil then return end
local hz=(m.action==ACT_LAVA_BOOST)
and((m.actionArg or 0)==G.FIREWORK_ARG)
if m.action==ACT_EATEN_BY_BUBBA and(m.actionArg or 0)==G.FIREWORK_ARG then
ba[index]=true
elseif ba[index]then
ba[index]=nil
local eQ=m.marioObj~=nil and m.marioObj.header.gfx.node or nil
local fp=GRAPH_RENDER_ACTIVE or 1
if eQ~=nil and not OF.util.has_flag(eQ.flags or 0,fp)then
eQ.flags=(eQ.flags or 0)|fp
end
end
local left=bA[index]
if index==0 and m.action==ACT_EATEN_BY_BUBBA
and(m.actionArg or 0)==G.FIREWORK_ARG
and(m.actionTimer or 0)>G.FIREWORK_VANISH_FRAMES+1 then
set_mario_action(m,ACT_FREEFALL,0)
end
if not hz then
if left~=nil and left>0 then G.firework_burst(m)end
bA[index]=nil
return
end
if left==nil then left=G.FIREWORK_FRAMES end
if left<=0 then return end
left=left-1
bA[index]=left
if left>0 then return end
G.firework_burst(m)
end
function G.firework(m)
if m==nil then return false end
if ACT_LAVA_BOOST==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
if ACT_BUBBLED~=nil and m.action==ACT_BUBBLED then
return false,"They are already in a bubble."
end
OF.util.optional("drop_and_set_mario_action",nil,m,ACT_LAVA_BOOST,
G.FIREWORK_ARG)
if m.action~=ACT_LAVA_BOOST
or(m.actionArg or 0)~=G.FIREWORK_ARG then
set_mario_action(m,ACT_LAVA_BOOST,G.FIREWORK_ARG)
end
m.forwardVel=0
m.vel.x=0
m.vel.z=0
m.vel.y=G.FIREWORK_LIFT
return true
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then
G.missing=G.missing or{}
G.missing[name]=true
return nil
end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local ae=at_load("allocate_mario_action",
ACT_GROUP_MOVING|ACT_FLAG_MOVING|ACT_FLAG_RIDING_SHELL|ACT_FLAG_ATTACKING)
local aO=at_load("allocate_mario_action",
ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_RIDING_SHELL|ACT_FLAG_ATTACKING)
local bO=32.0
G.SURF_GROUND,G.SURF_AIR=ae,aO
local dE=42.0
local bB=0.25
local function cI(m)
if m==nil then return false end
if(m.input&INPUT_A_PRESSED)~=0 then
if set_mario_y_vel_based_on_fspeed~=nil then
set_mario_y_vel_based_on_fspeed(m,dE,bB)
end
set_mario_action(m,aO,0)
return false
end
if(m.input&INPUT_Z_PRESSED)~=0 then
if m.forwardVel<24.0 then mario_set_forward_vel(m,24.0)end
set_mario_action(m,ACT_CROUCH_SLIDE,0)
return false
end
update_shell_speed(m)
set_character_animation(m,CHAR_ANIM_RIDING_SHELL)
local step=perform_ground_step(m)
if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,aO,0)
elseif step==GROUND_STEP_HIT_WALL then
set_mario_particle_flags(m,PARTICLE_VERTICAL_STAR,false)
set_mario_action(m,ACT_BACKWARD_GROUND_KB,0)
end
return false
end
local function dV(m)
if m==nil then return false end
set_character_animation(m,CHAR_ANIM_JUMP_RIDING_SHELL)
update_air_without_turn(m)
local step=perform_air_step(m,0)
if step==AIR_STEP_LANDED then
set_mario_action(m,ae,1)
elseif step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0.0)
end
return false
end
if ae~=nil and aO~=nil then
at_load("hook_mario_action",ae,{every_frame=cI})
at_load("hook_mario_action",aO,{every_frame=dV})
end
G.surfShells=G.surfShells or{}
G.surfRoom=nil
local function fq()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return""end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)..":"..tostring(np.currActNum)
end
function G.surfing(m)
return m~=nil and ae~=nil and(OF.act.of(m)==ae or OF.act.of(m)==aO)
end
function G.surf_shell(m)
if m==nil then return nil end
local index=m.playerIndex or 0
local here=fq()
if G.surfRoom~=here then
G.surfShells,G.surfRoom={},here
end
local token=G.surfShells[index]
local j1=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
if not G.surfing(m)or j1==nil or not j1.connected then
if token~=nil then
if OF.util.owns(token)then OF.util.optional("obj_mark_for_deletion",nil,token)end
G.surfShells[index]=nil
end
return nil
end
if token==nil or not OF.util.owns(token)then
token=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_KOOPA_SHELL,m.pos.x,m.pos.y,m.pos.z,
function(o)
o.oFlags=0
o.header.gfx.skipInViewCheck=true
end)
if token==nil then return nil end
G.surfShells[index]=token
end
if OF.util.asks(OF.shellride,"place_shell")then
OF.shellride.place_shell(token,m)
else
token.oPosX,token.oPosY,token.oPosZ=m.pos.x,m.pos.y,m.pos.z
token.header.gfx.pos.x,token.header.gfx.pos.y,token.header.gfx.pos.z=m.pos.x,m.pos.y,m.pos.z
end
return token
end
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
if G.surfShells[m.playerIndex or 0]==nil and not G.surfing(m)then return end
G.surf_shell(m)
end,{group="FREE",lend="of_powerups.lua"})
function G.surf(m)
if m==nil or ae==nil then return false end
if m.forwardVel<bO then mario_set_forward_vel(m,bO)end
set_mario_action(m,ae,0)
return true
end
G.SLOT_BODY="body"
G.FREE_AIR={
"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_BACKFLIP",
"ACT_SIDE_FLIP","ACT_LONG_JUMP","ACT_FREEFALL","ACT_WALL_KICK_AIR",
"ACT_SPECIAL_TRIPLE_JUMP","ACT_TOP_OF_POLE_JUMP",
}
function G.free_air(fs)
if type(fs)~="number"then return false end
for _,name in ipairs(G.FREE_AIR)do
if _G[name]==fs then return true end
end
return false
end
G.lastAction=G.lastAction or nil
function G.spare_a_press(m)
if m==nil then return false end
local was=G.lastAction
G.lastAction=OF.act.of(m)
if was~=OF.act.of(m)then return false end
if not G.free_air(OF.act.of(m))then return false end
return OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)
end
do
G.BALLOON={
frames=600,blink=63,
puffMin=12,puffMax=16,quickMin=6,quickMax=12,quick=8,
riseMax=10,
sink=-6,ease=0.5,terminal=-12,entry=16,
floorBounce=2.5,wallBounce=1.25,wallMin=4,wallMax=20,
ceilingDrop=4,ceilingLock=30,
drift=16,driftStep=1/16,turnShare=32,turnMin=0x10,turnMax=0x2000,
spin=0x100,
}
local aw=at_load("allocate_shared_action",
ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)
G.BALLOON_ACT=aw
G.balloonRise=G.balloonRise or{}
local function a3(value,low,high)
if value<low then return low end
if value>high then return high end
return value
end
function G.balloon_puff(hA,dr)
local b=G.BALLOON
if dr~=nil and dr<b.quick then
return a3(hA+b.quickMin,b.quickMin,b.quickMax)
end
return a3(hA+b.puffMin,b.puffMin,b.puffMax)
end
function G.balloon_fall(bC)
local b=G.BALLOON
if bC>b.sink then
bC=math.max(bC-b.ease,b.sink)
elseif bC<b.sink then
bC=math.min(bC+b.ease,b.sink)
end
if bC<b.terminal then bC=b.terminal end
return bC
end
function G.balloon_turn(from,to)
local b=G.BALLOON
local ft=((to-from+0x8000)%0x10000)-0x8000
if ft==0 then return from end
local step=math.abs(ft)/b.turnShare
step=math.floor(a3(step,b.turnMin,b.turnMax))
if step>math.abs(ft)then step=math.abs(ft)end
local face=from+(ft>0 and step or-step)
return((face+0x8000)%0x10000)-0x8000
end
function G.balloon_wall(m)
local b=G.BALLOON
local wall=m.wall
if wall~=nil and wall.normal~=nil and aT~=nil then
local eB=aT(wall.normal.z,wall.normal.x)
local face=eB-(m.faceAngle.y-eB)+0x8000
m.faceAngle.y=((face+0x8000)%0x10000)-0x8000
else
m.faceAngle.y=((m.faceAngle.y+0x8000+0x8000)%0x10000)-0x8000
end
m.forwardVel=a3(math.abs(m.forwardVel)*b.wallBounce,b.wallMin,b.wallMax)
end
local function aa(m,name)
local id=_G[name]
if type(id)~="number"then return end
if OF.util.asks(OF.sounds,"play_from")then OF.sounds.play_from(m.marioObj,id)end
end
G.sound_at=aa
local function j2(m)
aa(m,"SOUND_OBJ_DEFAULT_DEATH")
set_mario_action(m,ACT_FREEFALL,0)
end
local function cg(m)
if m==nil then return false end
local b=G.BALLOON
m.actionTimer=(m.actionTimer or 0)+1
if m.actionTimer>=b.frames
or OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then
j2(m)
return false
end
if(m.actionState or 0)>0 then m.actionState=m.actionState-1 end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)and(m.actionState or 0)==0 then
local hB=(m.actionArg or 0)>0 and(m.actionArg-1)or nil
local iG=hB~=nil and(m.actionTimer-hB)or nil
m.vel.y=G.balloon_puff(m.vel.y,iG)
m.actionArg=m.actionTimer+1
aa(m,"SOUND_AIR_BLOW_WIND")
end
local want=b.drift*a3((m.intendedMag or 0)/32,0,1)
local speed=m.forwardVel or 0
if speed<want then
speed=math.min(speed+b.driftStep,want)
elseif speed>want then
speed=math.max(speed-b.driftStep,want)
end
m.forwardVel=speed
if(m.intendedMag or 0)>0 then
m.faceAngle.y=G.balloon_turn(m.faceAngle.y,m.intendedYaw or 0)
end
m.vel.x=m.forwardVel*sins(m.faceAngle.y)
m.vel.z=m.forwardVel*coss(m.faceAngle.y)
G.balloon_wear(m)
if m.vel.y>b.riseMax then m.vel.y=b.riseMax end
local hC=m.vel.y
G.balloonRise[m.playerIndex or 0]=hC
local step=perform_air_step(m,0)
if step==AIR_STEP_LANDED then
m.vel.y=math.min(math.abs(math.min(hC,0))*b.floorBounce,b.riseMax)
aa(m,"SOUND_ACTION_BOUNCE_OFF_OBJECT")
elseif step==AIR_STEP_HIT_WALL then
G.balloon_wall(m)
aa(m,"SOUND_ACTION_BOUNCE_OFF_OBJECT")
elseif step==AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall~=nil then
lava_boost_on_wall(m)
return false
end
local gI=m.marioObj~=nil and m.marioObj.header.gfx or nil
if gI~=nil and gI.angle~=nil then
local yaw=gI.angle.y+(m.actionTimer*b.spin)%0x10000
gI.angle.y=((yaw+0x8000)%0x10000)-0x8000
end
return false
end
local function bi(m)
if m==nil then return end
local b=G.BALLOON
local ga=G.balloonRise[m.playerIndex or 0]
if ga~=nil and ga>0 and m.vel.y==0 then
m.vel.y=-ga*b.ceilingDrop
if m.vel.y<-75 then m.vel.y=-75 end
m.actionState=b.ceilingLock
return
end
m.vel.y=G.balloon_fall(m.vel.y)
end
G.balloon_gravity=bi
G.act_balloon=cg
if aw~=nil then
at_load("hook_mario_action",aw,
{every_frame=cg,gravity=bi})
end
G.BALLOON_SMW={
frames=600,blink=63,
top=20,accel=1.25,coast=0.6,
rise=14,sink=-14,float=3,vAccel=1,
turn=0x800,
}
local T=at_load("allocate_shared_action",
ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)
G.BALLOON_SMW_ACT=T
function G.is_balloon(dW)
return dW~=nil and((aw~=nil and dW==aw)
or(T~=nil and dW==T))
end
local function cr(value,target,step)
if value<target then return math.min(value+step,target)end
if value>target then return math.max(value-step,target)end
return value
end
local function bj(m)
if m==nil then return false end
local b=G.BALLOON_SMW
m.actionTimer=(m.actionTimer or 0)+1
if m.actionTimer>=b.frames then
aa(m,"SOUND_GENERAL_FLAME_OUT")
set_mario_action(m,ACT_FREEFALL,0)
return false
end
local hD=a3((m.intendedMag or 0)/32,0,1)
local yaw=m.intendedYaw or m.faceAngle.y
local iH,iI=b.top*hD*sins(yaw),b.top*hD*coss(yaw)
local step=hD>0 and b.accel or b.coast
m.vel.x=cr(m.vel.x or 0,iH,step)
m.vel.z=cr(m.vel.z or 0,iI,step)
local speed=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
m.forwardVel=speed
if speed>1 and aT~=nil then
local heading=aT(m.vel.z,m.vel.x)
local j3=((heading-m.faceAngle.y+0x8000)%0x10000)-0x8000
local turn=a3(j3,-b.turn,b.turn)
m.faceAngle.y=((m.faceAngle.y+turn+0x8000)%0x10000)-0x8000
end
local eR=b.float
if OF.util.has_flag(m.input or 0,INPUT_A_DOWN or 0x0080)then eR=b.rise end
if OF.util.has_flag(m.input or 0,INPUT_Z_DOWN or 0x4000)then eR=b.sink end
m.vel.y=cr(m.vel.y or 0,eR,b.vAccel)
G.balloon_wear(m)
local vx,vz=m.vel.x,m.vel.z
local result=perform_air_step(m,0)
if result==AIR_STEP_LANDED then
if m.vel.y<0 then m.vel.y=0 end
m.vel.x,m.vel.z=vx,vz
elseif result==AIR_STEP_HIT_WALL then
local wall=m.wall
if wall~=nil and wall.normal~=nil then
local into=vx*wall.normal.x+vz*wall.normal.z
if into<0 then
m.vel.x=vx-into*wall.normal.x
m.vel.z=vz-into*wall.normal.z
end
else
m.vel.x,m.vel.z=0,0
end
elseif result==AIR_STEP_HIT_LAVA_WALL and lava_boost_on_wall~=nil then
lava_boost_on_wall(m)
return false
end
return false
end
G.act_balloon_smw=bj
local function aM(m)end
G.balloon_smw_gravity=aM
if T~=nil then
at_load("hook_mario_action",T,
{every_frame=bj,gravity=aM})
end
function G.balloon_style()
return"smw"
end
function G.inflate(m,style)
if m==nil or aw==nil then return false end
local b=G.BALLOON
if m.heldObj~=nil and mario_drop_held_object~=nil then
mario_drop_held_object(m)
end
style=style or G.balloon_style()
if style=="smw"and T~=nil then
m.vel.y=a3(m.vel.y or 0,-b.entry,b.entry)
set_mario_action(m,T,0)
m.actionTimer,m.actionState,m.actionArg=0,0,0
aa(m,"SOUND_AIR_BLOW_WIND")
return true
end
m.vel.y=a3(m.vel.y or 0,-b.entry,b.entry)
m.forwardVel=0
set_mario_action(m,aw,0)
m.actionTimer,m.actionState,m.actionArg=0,0,0
aa(m,"SOUND_AIR_BLOW_WIND")
return true
end
G.BALLOON_CLIP="of_kit_balloon"
G.BALLOON_PUFF_CLIP="of_kit_balloon_puff"
G.BALLOON_LOOP=60
G.BALLOON_PUFF=16
function G.balloon_look(m)
if m==nil then return nil end
local t=m.actionTimer or 0
if T~=nil and OF.act.of(m)==T then
local i7=G.BALLOON_SMW
if t>i7.frames-i7.blink and math.floor(t/4)%2==1 then return nil end
return G.BALLOON_CLIP,t%G.BALLOON_LOOP
end
if aw==nil or OF.act.of(m)~=aw then return nil end
local b=G.BALLOON
if t>b.frames-b.blink and math.floor(t/4)%2==1 then return nil end
local dL=(m.actionArg or 0)>0 and t-(m.actionArg-1)or nil
if dL~=nil and dL>=0 and dL<G.BALLOON_PUFF then
return G.BALLOON_PUFF_CLIP,dL
end
return G.BALLOON_CLIP,t%G.BALLOON_LOOP
end
function G.balloon_wear(m)
local name,frame=G.balloon_look(m)
local A=OF.anim
if name~=nil and A~=nil and type(A.wear)=="function"and A.wear(m,name,frame)then
local hE=m.marioBodyState
if hE~=nil and MARIO_HAND_OPEN~=nil then hE.handState=MARIO_HAND_OPEN end
G.balloonWorn[m.playerIndex or 0]=true
return true
end
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
if CHAR_ANIM_DOUBLE_JUMP_FALL~=nil then
set_character_animation(m,CHAR_ANIM_DOUBLE_JUMP_FALL)
end
return false
end
G.balloonWorn=G.balloonWorn or{}
function G.balloon_leave(m)
local i=m~=nil and(m.playerIndex or 0)or nil
if i==nil or not G.balloonWorn[i]or G.is_balloon(OF.act.of(m))then return false end
G.balloonWorn[i]=nil
local A=OF.anim
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
return true
end
G.BEE={meter=90,rise=10,push=2,fall=-10,fade=30,warn=45,
buzz=6}
G.beeLeft=G.beeLeft or G.BEE.meter
function G.bee_frame(m)
local dt=G.BEE
local j4=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
if not j4 then
G.beeLeft=dt.meter
return false
end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
if not G.free_air(OF.act.of(m))then return false end
local jp=OF.util.has_flag(m.input or 0,INPUT_A_DOWN)
if jp and G.beeLeft>0 then
G.beeLeft=G.beeLeft-1
local share=1
if G.beeLeft<dt.fade then
share=(G.beeLeft/dt.fade)^2
end
m.vel.y=math.min(m.vel.y+4+dt.push*share,dt.rise)
if G.beeLeft==0 then
aa(m,"SOUND_MENU_CAMERA_BUZZ")
elseif G.beeLeft%dt.buzz==0 then
aa(m,"SOUND_AIR_AMP_BUZZ")
end
return true
end
if m.vel.y<dt.fall then m.vel.y=dt.fall end
return false
end
function G.bee_look(m)
if m==nil or m.marioBodyState==nil then return false end
local index=m.playerIndex or 0
local j5=gNetworkPlayers[index]
local fu=j5~=nil and j5.globalIndex or nil
if index==0 then
if G.worn[G.SLOT_BODY]~="bee"then return false end
elseif fu==nil or not G.carrying(fu,"bee")then
return false
end
if not OF.groups.affects(index)then
return false
end
if not OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD)then return false end
m.marioBodyState.capState=MARIO_HAS_WING_CAP_ON or 2
local j6=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
local g9=m.controller~=nil and m.controller.buttonDown or 0
if j6 and OF.util.has_flag(g9,A_BUTTON)then
m.marioBodyState.wingFlutter=true
end
return true
end
G.PROPELLER={rise=44,hold=13,respin=15,spin=0x2000}
G.propeller=G.propeller or{used=false,lift=0,spunAt=-99,t=0}
function G.propeller_frame(m,iJ)
local p=G.PROPELLER
local ak=G.propeller
ak.t=ak.t+1
local j7=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
if not j7 then
ak.used,ak.lift=false,0
return false
end
if m.action==ACT_TWIRLING then
if ak.lift>0 then
ak.lift=ak.lift-1
if m.vel.y<p.rise then m.vel.y=p.rise end
return true
end
if m.vel.y<0 and OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)
and ACT_GROUND_POUND~=nil then
set_mario_action(m,ACT_GROUND_POUND,0)
return true
end
if m.vel.y<0 and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)
and ak.t-ak.spunAt>=p.respin then
ak.spunAt=ak.t
m.vel.y=0
m.angleVel.y=p.spin
aa(m,"SOUND_ACTION_TWIRL")
return true
end
return false
end
ak.lift=0
if ak.used or ACT_TWIRLING==nil then return false end
if not iJ then return false end
ak.used=true
ak.lift=p.hold
m.vel.y=p.rise
if m.angleVel~=nil then m.angleVel.y=0 end
set_mario_action(m,ACT_TWIRLING,0)
m.vel.y=p.rise
aa(m,"SOUND_ACTION_TWIRL")
return true
end
end
local bQ=0x40
local cJ=50.0
local dF=26.0
local dX=16.0
local cK=2.4
local bb=120
G.CAP_GRACE=bb
local al=nil
local function du()
return a9()or 0
end
local function bd(m)
if m==nil then return nil end
return ai(id_bhvNormalCap,bQ,(m.playerIndex or 0)+1)
end
local function dG(m)
local bD=bd(m)
if bD==nil then return false end
if bD.oForwardVel~=nil then bD.oForwardVel=dF end
if bD.oVelY~=nil then bD.oVelY=dX end
if bD.oGravity~=nil then bD.oGravity=cK end
return true
end
function G.cap_grace_left()
if al==nil then return 0 end
local left=al-du()
if left<=0 then
al=nil
return 0
end
return left
end
function G.end_cap_grace()
al=nil
end
function G.blow_the_cap_away(m)
if m==nil then return false end
if mario_blow_off_cap==nil then return false end
local dY=OF.util.optional("does_mario_have_normal_cap_on_head",nil,m)
if dY~=nil then
if dY==0 or dY==false then
return false,"Not wearing their own cap."
end
else
if not OF.util.has_flag(m.flags or 0,MARIO_NORMAL_CAP)then
return false,"Not wearing their own cap."
end
if not OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD)then
return false,"Their cap is not on their head."
end
end
if OF.util.optional("does_mario_have_blown_cap",false,m)==true then
return false,"Their cap is already lying about somewhere."
end
mario_blow_off_cap(m,cJ)
if OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD)then
return false,"The game would not take their cap off."
end
dG(m)
al=du()+bb
return true
end
function G.cap_back_on(m)
if m==nil then return false end
m.cap=0
m.flags=bh(m.flags,MARIO_CAP_IN_HAND)
m.flags=bs(m.flags,MARIO_NORMAL_CAP)
m.flags=bs(m.flags,MARIO_CAP_ON_HEAD)
G.take_back_the_loose_cap(m)
G.end_cap_grace()
return true
end
function G.take_back_the_loose_cap(m)
if m==nil then return false end
local gJ=bd(m)
if gJ==nil then return false end
OF.util.optional("obj_mark_for_deletion",nil,gJ)
return true
end
function G.empty_pockets(m)
if m==nil then return false end
local had=m.numCoins or 0
if had<=0 then return false end
m.numCoins=0
return true
end
G.POCKET_SPILL=5
G.spilled=G.spilled or{}
function G.spill_pockets(m)
if m==nil or m.pos==nil then return false end
local fv=m.numCoins or 0
if fv<=0 then return false,"Their pockets are already empty."end
local want=math.min(fv,G.POCKET_SPILL)
local c9=0
for _=1,want do
if OF.util.coin_put(G.spilled,
m.pos.x,m.pos.y+60,m.pos.z)then
c9=c9+1
end
end
if c9==0 then
return false,"Their coins have nowhere to land."
end
local ha,why=G.empty_pockets(m)
if not ha then return false,why end
return true
end
function G.plant_in_ground(m)
if m==nil then return false end
local cL=OF.act.of(m)or 0
if OF.util.has_flag(cL,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(cL,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(cL,ACT_FLAG_ON_POLE)then return false end
if OF.util.has_flag(cL,ACT_FLAG_HANGING)then return false end
set_mario_action(m,ACT_FEET_STUCK_IN_GROUND,0)
return true
end
function G.send_to_sleep(m)
if m==nil then return false end
local cM=OF.act.of(m)or 0
if OF.util.has_flag(cM,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(cM,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(cM,ACT_FLAG_ON_POLE)then return false end
if OF.util.has_flag(cM,ACT_FLAG_HANGING)then return false end
set_mario_action(m,ACT_START_SLEEPING,0)
return true
end
G.DREAM_HOLD=135
G.DREAM_YAWN=3
G.dreamHold=nil
local function dv(m)
local fw=OF.act.of(m)or 0
if fw==ACT_START_SLEEPING or fw==ACT_SLEEPING then return true end
if not G.send_to_sleep(m)then return false end
m.actionState=G.DREAM_YAWN
m.forwardVel=0
return true
end
function G.dream_hit(m)
if m==nil or(m.playerIndex or 0)~=0 then return false end
local cN=OF.act.of(m)or 0
if OF.util.has_flag(cN,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(cN,ACT_FLAG_ON_POLE)then return false end
if OF.util.has_flag(cN,ACT_FLAG_HANGING)then return false end
G.dreamHold={left=G.DREAM_HOLD}
if not OF.util.has_flag(cN,ACT_FLAG_AIR)then dv(m)end
if(m.freeze or 0)<3 then m.freeze=3 end
return true
end
function G.dream_frame(m)
local gK=G.dreamHold
if gK==nil or m==nil then return false end
gK.left=gK.left-1
local cO=OF.act.of(m)or 0
if gK.left<=0 or(m.health or 0)<0x100
or OF.util.has_flag(cO,ACT_FLAG_SWIMMING)
or OF.util.has_flag(cO,ACT_FLAG_INTANGIBLE)then
G.dreamHold=nil
return false
end
if(m.freeze or 0)<3 then m.freeze=3 end
if not OF.util.has_flag(cO,ACT_FLAG_AIR)then
local group=OF.util.action_group(cO)
if group==OF.util.action_group(ACT_GROUP_STATIONARY)
or group==OF.util.action_group(ACT_GROUP_MOVING)then
dv(m)
end
end
return true
end
G.SLEEP_HOLD_MAX=60*30
G.SLEEP_TOUCH=150
G.TALLY={
sleep={hold="sleep"},
freeze={hold="freeze"},
}
G.SLEEP_WAITS={
[1]={frames=5*30},[2]={frames=15*30},
[3]={frames=30*30},[4]={frames=60*30},
[5]={wait="touch"},
}
G.FREEZE_WAITS={[2]="touch"}
G.FREEZE_HOLD_TOP=30
G.tally=G.tally or{}
local function hb(m)
if m==nil then return false end
return OF.util.has_flag(m.action or 0,ACT_FLAG_STATIONARY)
end
function G.tally_clear(key)
if key==nil then
if next(G.tally)==nil then return false end
G.tally={}
return true
end
if G.tally[key]==nil then return false end
G.tally[key]=nil
return true
end
local function cP(m,j8)
local me=gNetworkPlayers[0]
if m==nil or me==nil or m.pos==nil then return false end
if j8.wait==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local jq=entry.np
local other=gMarioStates[i]
if i~=0 and other~=nil and jq~=nil
and jq.currLevelNum==me.currLevelNum
and jq.currAreaIndex==me.currAreaIndex then
if other.pos~=nil then
local dx=other.pos.x-m.pos.x
local dy=other.pos.y-m.pos.y
local dz=other.pos.z-m.pos.z
if dx*dx+dy*dy+dz*dz
<=G.SLEEP_TOUCH*G.SLEEP_TOUCH then
return true
end
end
end
end
return false
end
function G.sleep_frame(m,eC)
local jr=gNetworkPlayers[0]
if m==nil or jr==nil
or jr.currLevelNum~=eC.level or jr.currAreaIndex~=eC.area then
G.tally.sleep=nil
return false
end
eC.left=(eC.left or 0)-1
if eC.left<=0 or cP(m,eC)then
G.tally.sleep=nil
return false
end
local dZ=OF.act.of(m)or 0
if dZ==ACT_START_SLEEPING or dZ==ACT_SLEEPING then
return false
end
local group=OF.util.action_group(dZ)
if group~=OF.util.action_group(ACT_GROUP_STATIONARY)
and group~=OF.util.action_group(ACT_GROUP_MOVING)then
return false
end
return G.send_to_sleep(m)
end
function G.nap(m,step)
if m==nil then return false end
G.send_to_sleep(m)
local hF=G.SLEEP_WAITS[G.clamp_step("sleep",step)or 1]
or G.SLEEP_WAITS[1]
local iK=gNetworkPlayers[0]
G.tally.sleep={
left=hF.frames or G.SLEEP_HOLD_MAX,
wait=hF.wait,
level=iK~=nil and iK.currLevelNum or nil,
area=iK~=nil and iK.currAreaIndex or nil,
}
return true
end
function G.freeze_frame(m,eD)
local js=gNetworkPlayers[0]
if m==nil or js==nil
or js.currLevelNum~=eD.level or js.currAreaIndex~=eD.area then
G.tally.freeze=nil
if m~=nil then m.freeze=0 end
return false
end
eD.left=(eD.left or 0)-1
if eD.left<=0 or cP(m,eD)then
G.tally.freeze=nil
m.freeze=0
return true
end
if(m.freeze or 0)>=G.FREEZE_HOLD_TOP then return false end
m.freeze=G.FREEZE_HOLD_TOP
return true
end
function G.freeze_them(m,scale,step)
if not G.freeze(m,scale)then return false end
G.ice_me()
local wait=G.FREEZE_WAITS[G.clamp_step("freeze",step)or 1]
if wait==nil then
G.tally_clear("freeze")
return true
end
local iL=gNetworkPlayers[0]
G.tally.freeze={
left=G.SLEEP_HOLD_MAX,
wait=wait,
level=iL~=nil and iL.currLevelNum or nil,
area=iL~=nil and iL.currAreaIndex or nil,
}
return true
end
function G.tally_update(m)
if m==nil then return false end
if next(G.tally)==nil then return false end
if not OF.groups.free_here()then
if G.tally.freeze~=nil then m.freeze=0 end
G.tally.freeze,G.tally.sleep=nil,nil
end
local did=false
for key,i8 in pairs(G.tally)do
local spec=G.TALLY[key]
if spec==nil then
G.tally[key]=nil
elseif spec.hold=="sleep"then
if G.sleep_frame(m,i8)then did=true end
elseif spec.hold=="freeze"then
if G.freeze_frame(m,i8)then did=true end
end
end
return did
end
function G.drop_everything(m,step)
if m==nil then return false end
local jt=m.heldObj
OF.util.optional("mario_stop_riding_and_holding",nil,m)
local fx=false
if G.clamp_step("dropit",step)==2 then
if OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD)then
fx=G.knock_the_cap_off(m)==true
end
end
local custom=G.drop_custom(m)
return jt~=nil or m.riddenObj~=nil or fx or#custom>0
end
G.CUSTOM_HELD={
{name="gun",drop=function(m)
return OF.util.asks(OF.arms,"drop_lobby_gun")and OF.arms.drop_lobby_gun(m,"quiet")~=nil
end},
{name="hand",drop=function()
local key=G.worn~=nil and G.worn[G.SLOT_FLOWER]or nil
if key==nil then return false end
G.set_mine(key,false)
G.drop_carried(G.SLOT_FLOWER)
G.take_off(G.SLOT_FLOWER)
return true
end},
{name="forge",drop=function()
local F=OF.forge
if F==nil or F.held==nil or type(F.drop)~="function"then return false end
return pcall(F.drop)and F.held==nil
end},
{name="ride",drop=function(m)
return OF.util.asks(OF.spawner,"eject")and OF.spawner.eject(m,"drop")~=nil
end},
}
function G.drop_custom(m)
local out={}
if m==nil or m.playerIndex~=0 then return out end
if OF.util.asks(OF.arms,"off_round")and not OF.arms.off_round()then return out end
for _,row in ipairs(G.CUSTOM_HELD)do
local ok,did=pcall(row.drop,m)
if ok and did then out[#out+1]=row.name end
end
return out
end
G.LAVA_HURT_CAPPED=12
G.LAVA_HURT_BARE=18
function G.lava_launch(m)
if m==nil then return false end
if not OF.util.has_flag(m.flags or 0,MARIO_METAL_CAP)then
local hG=G.LAVA_HURT_BARE
if OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD)then
hG=G.LAVA_HURT_CAPPED
end
local now=(m.hurtCounter or 0)+hG
if now>G.U8_MAX then now=G.U8_MAX end
m.hurtCounter=now
end
OF.util.optional("drop_and_set_mario_action",nil,m,ACT_LAVA_BOOST,0)
if m.action~=ACT_LAVA_BOOST then
set_mario_action(m,ACT_LAVA_BOOST,0)
end
return true
end
function G.eject_them(m)
if m==nil or m.playerIndex~=0 then return false end
if not OF.util.asks(OF.cheats,"eject_start")then return false end
return OF.cheats.eject_start()==true
end
function G.knock_over(m)
if m==nil then return false end
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
return true
end
G.TWIRL_LIFT=70.0
function G.twirl(m)
if m==nil then return false end
if ACT_TWIRLING==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
m.vel.y=G.TWIRL_LIFT
set_mario_action(m,ACT_TWIRLING,0)
return true
end
G.TOSS_SPEED=120.0
G.TOSS_LIFT=45.0
G.TOSS_PUSH={0.6,1.0,1.6,2.4}
function G.toss(m,step)
if m==nil or m.pos==nil then return false end
local me=gNetworkPlayers[0]
local best,bf=nil,nil
for _,other in ipairs(OF.util.connected_players())do
local ju=other.np
if other.localIndex~=0 and me~=nil and ju~=nil
and ju.currLevelNum==me.currLevelNum
and ju.currAreaIndex==me.currAreaIndex then
local om=gMarioStates[other.localIndex]
if om~=nil and om.pos~=nil then
local dx=(tonumber(om.pos.x)or 0)-(tonumber(m.pos.x)or 0)
local dz=(tonumber(om.pos.z)or 0)-(tonumber(m.pos.z)or 0)
local away=dx*dx+dz*dz
if bf==nil or away<bf then
best,bf=om,away
end
end
end
end
if best~=nil then
local yaw=aT((tonumber(best.pos.z)or 0)-(tonumber(m.pos.z)or 0),
(tonumber(best.pos.x)or 0)-(tonumber(m.pos.x)or 0))
if yaw~=nil then
yaw=(yaw+0x8000)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
end
end
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
local jv=G.TOSS_PUSH[G.clamp_step("toss",step)or 2]or 1
OF.util.optional("mario_set_forward_vel",nil,m,
-G.TOSS_SPEED*jv)
m.vel.y=G.TOSS_LIFT
return true
end
function G.quake(step)
if set_camera_shake_from_hit==nil then return false end
if G.clamp_step("shakescreen",step)==1 then
set_camera_shake_from_hit(SHAKE_GROUND_POUND)
return true
end
set_camera_shake_from_hit(SHAKE_FALL_DAMAGE)
OF.util.optional("set_environmental_camera_shake",nil,
SHAKE_ENV_BOWSER_JUMP)
return true
end
G.STUCK={
headfirst="ACT_HEAD_STUCK_IN_GROUND",
bottomfirst="ACT_BUTT_STUCK_IN_GROUND",
}
G.SHOCKBOUNCE_FRAMES=48
G.SLIDE_SPEED=40.0
function G.stick_them_in(m,key)
if m==nil then return false end
local name=G.STUCK[key]
if name==nil then return false end
local fy=_G[name]
if type(fy)~="number"then return false end
if not G.on_their_feet(m)then
return false,"Only somebody standing on the floor."
end
set_mario_action(m,fy,0)
return true
end
function G.shockbounce(m)
if m==nil then return false end
if ACT_SHOCKWAVE_BOUNCE==nil then return false end
if not G.on_their_feet(m)then
return false,"Only somebody standing on the floor."
end
set_mario_action(m,ACT_SHOCKWAVE_BOUNCE,0)
return true
end
function G.send_them_sliding(m)
if m==nil then return false end
if ACT_BEGIN_SLIDING==nil then return false end
if not G.on_their_feet(m)then
return false,"Only somebody standing on the floor."
end
OF.util.optional("mario_set_forward_vel",nil,m,G.SLIDE_SPEED)
set_mario_action(m,ACT_BEGIN_SLIDING,0)
return true
end
G.LONG_JUMP_RUNUP=32.0
G.DIVE_RUNUP=33.0
G.DIVE_LIFT=25.0
G.MOVES={
dive={action="ACT_DIVE",runup=G.DIVE_RUNUP,
lift=G.DIVE_LIFT},
flatback={action="ACT_HARD_BACKWARD_GROUND_KB"},
tripled={action="ACT_TRIPLE_JUMP"},
backflip={action="ACT_BACKFLIP"},
sideflip={action="ACT_SIDE_FLIP"},
longjumped={action="ACT_LONG_JUMP",runup=G.LONG_JUMP_RUNUP},
slidekick={action="ACT_SLIDE_KICK"},
pound={action="ACT_GROUND_POUND"},
}
function G.on_their_feet(m)
if m==nil then return false end
local cQ=OF.act.of(m)or 0
if OF.util.has_flag(cQ,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(cQ,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(cQ,ACT_FLAG_ON_POLE)then return false end
if OF.util.has_flag(cQ,ACT_FLAG_HANGING)then return false end
return true
end
function G.make_them_move(m,key)
if m==nil then return false end
local move=G.MOVES[key]
if move==nil then return false end
local fz=_G[move.action]
if type(fz)~="number"then return false end
if not G.on_their_feet(m)then
return false,"Only somebody standing on the floor."
end
if move.runup~=nil and(m.forwardVel or 0)<move.runup then
m.forwardVel=move.runup
end
set_mario_action(m,fz,0)
if move.lift~=nil then m.vel.y=move.lift end
return true
end
G.CANNON_SPEED=100.0
G.CANNON_PITCH=0x1800
function G.cannon(m)
if m==nil then return false end
if ACT_SHOT_FROM_CANNON==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
m.faceAngle.x=G.CANNON_PITCH
m.forwardVel=G.CANNON_SPEED*coss(G.CANNON_PITCH)
m.vel.y=G.CANNON_SPEED*sins(G.CANNON_PITCH)
set_mario_action(m,ACT_SHOT_FROM_CANNON,0)
return true
end
G.UPDRAUGHT_LIFT=115.0
function G.updraught(m)
if m==nil then return false end
if ACT_VERTICAL_WIND==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
m.vel.y=G.UPDRAUGHT_LIFT
set_mario_action(m,ACT_VERTICAL_WIND,0)
return true
end
G.THROWN_SPEED=40.0
G.THROWN_LIFT=40.0
G.WALLKICK_LIFT=109.0
G.SPAWN_SPIN_LIFT=80.0
G.BONK_SPEED=-14.0
G.BONK_LIFT=18.0
G.LAUNCHES={
wallkick={action="ACT_WALL_KICK_AIR",lift=G.WALLKICK_LIFT},
jumpkick={action="ACT_JUMP_KICK"},
pipe={action="ACT_EMERGE_FROM_PIPE"},
spawnspin={action="ACT_SPAWN_SPIN_AIRBORNE",
lift=G.SPAWN_SPIN_LIFT},
thrownback={action="ACT_THROWN_BACKWARD",arg=1,
speed=-G.THROWN_SPEED,lift=G.THROWN_LIFT},
bonk={action="ACT_SOFT_BONK",speed=G.BONK_SPEED,
lift=G.BONK_LIFT},
}
function G.throw_them_forward(m)
if m==nil then return false end
if ACT_THROWN_FORWARD==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
m.forwardVel=G.THROWN_SPEED
m.vel.y=G.THROWN_LIFT
set_mario_action(m,ACT_THROWN_FORWARD,1)
return true
end
function G.launch_them(m,key)
if m==nil then return false end
local bg=G.LAUNCHES[key]
if bg==nil then return false end
local fB=_G[bg.action]
if type(fB)~="number"then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
if bg.speed~=nil then m.forwardVel=bg.speed end
set_mario_action(m,fB,bg.arg or 0)
if bg.lift~=nil then m.vel.y=bg.lift end
return true
end
G.GUST_GRAVITY=0.4
G.GUST_SPEED=-24.0
G.GUST_LIFT=12.0
local function gb(value)
return((value+0x8000)%0x10000)-0x8000
end
function G.gust(m,eE)
if m==nil then return false end
if ACT_GETTING_BLOWN==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
if type(eE)=="number"and m.faceAngle~=nil then
m.faceAngle.y=gb(eE+0x8000)
end
m.unkC4=G.GUST_GRAVITY
m.forwardVel=G.GUST_SPEED
m.vel.y=G.GUST_LIFT
set_mario_action(m,ACT_GETTING_BLOWN,0)
return true
end
function G.fanfare()
if play_power_star_jingle==nil then return false end
play_power_star_jingle(true)
return true
end
function G.lag_of(ch)
if type(ch)~="number"then return 0 end
if not OF.util.asks(OF.gamemodes,"finishing_order")then return 0 end
local cR=OF.util.local_from_global(ch)
if cR==nil then return 0 end
local dM,d_=OF.gamemodes.finishing_order()
if type(dM)~="table"or#dM<2 then return 0 end
if type(d_)~="function"then return 0 end
local mine=nil
for _,entry in ipairs(dM)do
if entry.localIndex==cR then mine=entry end
end
if mine==nil then return 0 end
local jw=d_(mine)
local cS,cT,fC=0,0,false
for _,entry in ipairs(dM)do
if entry==mine then
fC=true
elseif d_(entry)~=jw then
if fC then cT=cT+1 else cS=cS+1 end
end
end
if cS+cT==0 then return 0 end
return cS/(cS+cT)
end
function G.bounce_them(m)
if m==nil then return false end
if ACT_CRAZY_BOX_BOUNCE==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"Not while they are in the water."
end
set_mario_action(m,ACT_CRAZY_BOX_BOUNCE,0)
return true
end
G.SUITS={
wing={caps={MARIO_WING_CAP}},
metal={caps={MARIO_METAL_CAP}},
vanish={caps={MARIO_VANISH_CAP}},
allcaps={caps={MARIO_WING_CAP,MARIO_METAL_CAP,MARIO_VANISH_CAP}},
fire={ball=1},
ice={ball=2},
gale={ball=3},
spark={ball=4},
dream={ball=5},
hammer={ball=6},
grapplehook={tool="hook"},
crawlbomb={tool="crawlbomb"},
flashbang={tool="nut",kit=true},
boomerang={tool="boom"},
suctionjar={tool="jar"},
chompchain={tool="chomp"},
dashboots={tool="boots"},
rock={tool="rock",kit=true},
shovegrenade={tool="shove",kit=true},
grenade={tool="frag",kit=true},
molotov={tool="molotov",kit=true},
stickybomb={tool="whsticky",kit=true},
remotecharge={tool="whcharge",kit=true},
fanmine={tool="whfan",kit=true},
smokeshell={tool="whsmoke",kit=true},
drill={tool="drill",kit=true},
waterpack={tool="hover",kit=true},
owlwhistle={tool="owl",kit=true},
bulletride={tool="bullet",kit=true},
flamebreath={tool="breath",kit=true},
hammerswing={tool="swing",kit=true},
rewindwatch={tool="rewind",kit=true},
grapplevine={tool="vine",kit=true},
polevault={tool="vault",kit=true},
ropespool={tool="spool",kit=true},
tornado={tool="tornado",kit=true},
spikeegg={tool="spikeegg",kit=true},
eggtoss={tool="eggtoss",kit=true},
ribbonbeam={tool="ribbon",kit=true},
whirlwell={tool="whirl",kit=true},
spring={},
glide={caps={MARIO_WING_CAP},wing=true},
soar={caps={MARIO_WING_CAP},free=true},
repel={drift=-1},
springheel={grant=true},
wallgrip={grant=true},
feather={grant=true},
double={coins=2,coinsAt={2,3}},
balloon={body="balloon"},
bee={body="bee"},
propeller={body="propeller"},
mega={body="mega"},
bunnyears={body="bunny"},
rockroll={body="rock"},
bellsuit={body="cat"},
heavymetal={body="heavy"},
cape={body="cape"},
glider={body="glider"},
}
G.GRANTS={
springheel={cheat="springs",rung=2},
wallgrip={cheat="grip"},
feather={cheat="float",rung=3},
}
G.STEPS={
life={names={"one","a handful","to the top"},plain=1},
wingspeed={names={"slow","fast","faster","rocket"},plain=2},
springheel={cheat="springs",plain=2},
feather={cheat="float",plain=3},
boom={plain=1,names={"now","on a twelve-second fuse"}},
grapplehook={plain=1,names={"a short chain","a long chain"}},
wound={plain=1,names={
"one wedge","two wedges","three wedges","four wedges",
"five wedges","six wedges","seven wedges","the whole meter",
"as many wedges as it draws",
}},
double={plain=1,names={"twice","three times"}},
dropit={plain=1,names={
"what they carry","their cap as well",
}},
moon={plain=3,names={
"a hop","out of sight","out of the level",
}},
toss={plain=2,names={
"a gentle toss","a proper throw","over the trees","across the room",
}},
shakescreen={plain=2,names={"a tremor","an earthquake"}},
sleep={plain=1,names={
"five seconds","fifteen seconds","half a minute","a minute",
"until somebody touches them",
}},
freeze={plain=1,names={
"until the timer runs out","until somebody touches them",
}},
}
function G.wedges_asked(step)
local names=G.STEPS.wound.names
local at=G.clamp_step("wound",step)or 1
if at<#names then return at end
return math.random(1,#names-2)
end
G.NAMED_STEPS={}
G.steps=G.steps or{}
function G.step_list(key)
local spec=G.STEPS[key or""]
if spec==nil then return nil end
if spec.names~=nil then
local made=G.NAMED_STEPS[key]
if made==nil then
made={}
for n,name in ipairs(spec.names)do made[n]={name=name}end
G.NAMED_STEPS[key]=made
end
return made
end
if OF.cheats==nil or type(OF.cheats.GRANTED)~="table"then return nil end
local cU=OF.cheats.GRANTED[spec.cheat]
if type(cU)~="table"or type(cU.levels)~="table"then return nil end
if#cU.levels<2 then return nil end
return cU.levels
end
function G.step_count(entry)
local key=entry
if type(entry)=="table"then key=entry.key end
local levels=G.step_list(key)
if levels==nil then return 1 end
return#levels
end
function G.clamp_step(key,index)
local levels=G.step_list(key)
if levels==nil then return nil end
local spec=G.STEPS[key]
local at=math.floor(tonumber(index)or 0)
if at<1 or at>#levels then at=spec.plain or 1 end
if at>#levels then at=#levels end
return at
end
function G.step(key)
if G.step_list(key)==nil then return nil end
return G.clamp_step(key,G.steps[key]
or(G.STEPS[key]or{}).plain)
end
function G.set_step(key,index)
local at=G.clamp_step(key,index)
if at==nil then return false end
G.steps[key]=at
if G.mine[key]==true then
G.mineStop[key]=at
G.tally_clear(key)
G.settle_mine(key)
end
return true
end
function G.slider_at(key,hc)
local eS=G.mine_state(key)
if eS==nil and hc then
return G.room_stop(key)or 0,true
end
if eS==false then return 0,false end
if eS==true then return G.mine_stop(key)or 1,false end
return G.room_stop(key)or 0,false
end
function G.slider_set(key,wanted,fD)
wanted=math.floor(tonumber(wanted)or 0)
if fD then return G.set_room_stop(key,wanted)end
if wanted<=0 then return G.set_mine(key,false)end
local ok,why=G.set_step(key,wanted)
if not ok then return ok,why end
if G.mine[key]==true then return true end
G.mineStop[key]=G.clamp_step(key,wanted)
return G.set_mine(key,true)
end
function G.step_name_at(key,at)
local levels=G.step_list(key)
if levels==nil or type(at)~="number"or at<=0 then return nil end
local hH=levels[at]
if type(hH)~="table"then return nil end
return hH.name
end
function G.step_name(key)
return G.step_name_at(key,G.step(key))
end
function G.granting(gc)
if G.round_takes_caps()then return nil end
for jx,key in pairs(G.worn)do
local eT=G.GRANTS[key]
if eT~=nil and eT.cheat==gc then
return G.wornRung[jx]or eT.rung or 1
end
end
return nil
end
G.SLOT_CAP="cap"
G.SLOT_FLOWER="flower"
G.SLOT_PULL="pull"
function G.slot_of(key)
local da=key~=nil and G.SUITS[key]or nil
if da==nil then return nil end
if da.caps~=nil then return G.SLOT_CAP end
if da.ball~=nil then return G.SLOT_FLOWER end
if da.tool~=nil then return G.SLOT_FLOWER end
if da.drift~=nil then return G.SLOT_PULL end
if da.body~=nil then return G.SLOT_BODY end
return key
end
function G.share_slot(one,other)
local a=G.slot_of(one)
if a==nil then return false end
return a==G.slot_of(other)
end
G.worn={}
G.wornRung={}
G.wornPull=0
G.swinging=false
function G.worn_in(hI)
if hI==nil then return nil end
return G.worn[hI]
end
function G.wearing(key)
local hJ=G.slot_of(key)
if hJ==nil then return false end
return G.worn[hJ]==key
end
function G.any_worn()
return next(G.worn)~=nil
end
function G.worn_keys()
local keys={}
for _,key in pairs(G.worn)do keys[#keys+1]=key end
table.sort(keys)
return keys
end
G.PULL_MAX=0.9
G.PULL_MIN=0.01
function G.magnet_pull(hK)
local d0=(tonumber(hK)or 100)/100
if d0>G.PULL_MAX then d0=G.PULL_MAX end
if d0<G.PULL_MIN then d0=G.PULL_MIN end
return d0
end
function G.wear(m,key,scale,hL,gL,step)
if m==nil then return false end
local eU=G.SUITS[key]
if eU==nil then return false end
if eU.caps~=nil then
for index,jy in ipairs(eU.caps)do
dS(m,jy,scale,index<#eU.caps or gL)
end
else
local want=G.frames(G.SUIT_FRAMES,scale or 1,
G.U16_MAX)
if want>(m.capTimer or 0)then m.capTimer=want end
if not gL then OF.sounds.play(SOUND_MENU_STAR_SOUND)end
end
local hM=G.slot_of(key)
G.worn[hM]=key
G.wornPull=G.magnet_pull(hL)
G.wornRung[hM]=G.clamp_step(key,step)
G.swinging=false
return true
end
function G.take_off(db)
if db==nil or db==G.SLOT_BODY then G.body_off()end
if db==nil then
G.worn={}
G.wornRung={}
G.swinging=false
return true
end
G.worn[db]=nil
G.wornRung[db]=nil
if db==G.SLOT_FLOWER then G.swinging=false end
return true
end
local cs="ofWorn"
G.WORN_KEY=cs
G.carried={}
G.carriedAmount={}
G.carriedStep={}
function G.carried_in(hN)
if hN==nil then return nil end
return G.carried[hN]
end
function G.carries(key)
local hO=G.slot_of(key)
if hO==nil then return false end
return G.carried[hO]==key
end
function G.any_carried()
return next(G.carried)~=nil
end
function G.carried_keys()
local keys={}
for _,key in pairs(G.carried)do keys[#keys+1]=key end
if#keys>1 then table.sort(keys)end
return keys
end
local dw=","
function G.publish_carried()
local keys=G.carried_keys()
OF.util.publish_row(0,cs,
#keys>0 and table.concat(keys,dw)or nil)
return true
end
function G.carried_by(bo)
local mine=J(0)
if bo==nil or bo==mine then
return G.carried_keys()
end
local a4=OF.util.local_from_global(bo)
if a4==nil then return G.NONE_CARRIED end
local row=gPlayerSyncTable[a4]
if row==nil then return G.NONE_CARRIED end
local d1=row[cs]
if type(d1)~="string"or d1==""then return G.NONE_CARRIED end
local kept=G.carriedSeen[a4]
if kept~=nil and kept.said==d1 then return kept.keys end
local keys={}
for piece in string.gmatch(d1,"[^"..dw.."]+")do
keys[#keys+1]=piece
end
G.carriedSeen[a4]={said=d1,keys=keys}
return keys
end
G.NONE_CARRIED=setmetatable({},{__newindex=function()
error("powerups.NONE_CARRIED is shared and read-only",2)
end})
G.carriedSeen={}
function G.carrying(er,key)
if key==nil then return false end
for _,hd in ipairs(G.carried_by(er))do
if hd==key then return true end
end
return false
end
function G.carry(m,key,d2,eV,step)
if m==nil then return false end
if G.SUITS[key]==nil then return false end
local dc=G.slot_of(key)
if G.carried[dc]==key then
G.drop_carried(dc)
G.take_off(dc)
G.set_mine(key,false)
if not eV then OF.sounds.play(SOUND_MENU_CAMERA_BUZZ)end
return true
end
G.mineAmount[key]=d2
G.mineStop[key]=G.clamp_step(key,step)
local jz,why=G.set_mine(key,true)
if jz==false then
if not eV and why~=nil and OF.notify~=nil then OF.notify.show(why,"warn",3)end
return false
end
G.carried[dc]=key
G.carriedAmount[dc]=d2
G.carriedStep[dc]=step
G.publish_carried()
return G.wear(m,key,1,d2,eV,step)
end
function G.drop_carried(dd)
if dd==nil then
if not G.any_carried()then return false end
for _,key in pairs(G.carried)do G.tally_clear(key)end
G.carried={}
G.carriedAmount={}
G.carriedStep={}
G.publish_carried()
return true
end
if G.carried[dd]==nil then return false end
G.tally_clear(G.carried[dd])
G.carried[dd]=nil
G.carriedAmount[dd]=nil
G.carriedStep[dd]=nil
G.publish_carried()
return true
end
local cV
do
local function put(out,iM,key)
local eW=G.slot_of(key)
if eW==nil or out[eW]~=nil then return end
local at=G.in_force(key)
if at<=0 then return end
out[eW]=key
iM[eW]=G.clamp_step(key,at)
end
function cV()
local out,eX={},{}
for key,iN in pairs(G.mine)do
if iN==true then put(out,eX,key)end
end
if G.room_any()then
for _,entry in ipairs(G.EVERY)do
if G.room_stop(entry.key)~=nil then
put(out,eX,entry.key)
end
end
end
return out,eX
end
end
function G.carried_update(m)
if m==nil then return false end
local did=false
for key,kept in pairs(G.KEPT)do
if G.wished(key)or G.kept_given(key)then
local want=G.in_force(key)>0
local on=kept.is_on(m)==true
if want~=on then
G.kept_set(m,key,want,true)
did=true
elseif not want and not on then
G.keptGiven[key]=nil
end
end
end
local want,iO=cV()
if next(want)==nil and not G.any_carried()then return did end
if G.round_takes_caps()then
if G.any_worn()then G.take_off();did=true end
return did
end
for gd,key in pairs(G.carried)do
if want[gd]~=key then
G.drop_carried(gd)
G.take_off(gd)
did=true
end
end
for bU,key in pairs(want)do
if G.carried[bU]~=key then
G.carried[bU]=key
G.carriedAmount[bU]=G.mineAmount[key]
G.carriedStep[bU]=iO[bU]
G.publish_carried()
did=true
end
if G.worn[bU]~=key or(m.capTimer or 0)<=0 then
G.wear(m,key,1,G.carriedAmount[bU],true,
G.carriedStep[bU])
did=true
elseif G.cap_suit(key)and(m.capTimer or 0)<G.CAP_FLOOR then
m.capTimer=G.CAP_TOP
did=true
end
end
return did
end
G.CAP_FLOOR=90
G.CAP_TOP=300
function G.cap_suit(key)
local hP=G.SUITS~=nil and G.SUITS[key]or nil
return hP~=nil and hP.caps~=nil
end
G.KEPT={
pearl={
is_on=function(m)
return(m.playerIndex or 0)==0 and G.pearlArmed==true
end,
on=function(m,iP)
if(m.playerIndex or 0)~=0 then return false end
if G.pearlArmed then return true end
return G.arm_a_pearl(m,iP)
end,
off=function(m,iQ)
if(m.playerIndex or 0)~=0 then return false end
if not G.pearlArmed then return true end
return G.arm_a_pearl(m,iQ)
end,
},
wingspeed={
is_on=function(m)
return(m.playerIndex or 0)==0 and G.wingSpeedOn==true
end,
on=function(m)
if(m.playerIndex or 0)~=0 then return false end
G.wingSpeedOn=true
return true
end,
off=function(m)
if(m.playerIndex or 0)~=0 then return false end
G.wingSpeedOn=false
return true
end,
},
triple={
is_on=function(m)return(m.specialTripleJump or 0)~=0 end,
on=function(m)return G.winged_triple_jump(m)end,
off=function(m)
m.specialTripleJump=0
return true
end,
},
}
G.keptGiven=G.keptGiven or{}
function G.kept_set(m,key,on,gM)
local kept=G.KEPT[key]
if m==nil or kept==nil then return false end
local did
if on then did=kept.on(m,gM)==true else did=kept.off(m,gM)==true end
if did and(m.playerIndex or 0)==0 then
G.keptGiven[key]=on and true or nil
end
return did
end
function G.kept_given(key)
return G.keptGiven[key]==true
end
function G.is_toggle(entry)
if type(entry)~="table"then return false end
return entry.carry==true or entry.kept==true
end
function G.kept_on(ci,key)
local kept=G.KEPT[key]
if kept==nil or ci==nil then return false end
local cW=OF.util.local_from_global(ci)
if cW==nil then return false end
local m=gMarioStates[cW]
if m==nil then return false end
return kept.is_on(m)==true
end
function G.toggled_on(cj,entry)
if type(entry)~="table"then return false end
if entry.carry then return G.carrying(cj,entry.key)end
if entry.kept then return G.kept_on(cj,entry.key)end
return false
end
function G.keep(m,key,iR,hand)
local kept=G.KEPT[key]
if m==nil or kept==nil then return false end
if kept.is_on(m)then
if hand then
return false
end
local off=G.kept_set(m,key,false)
if off then G.set_mine(key,false)end
if off and not iR then OF.sounds.play(SOUND_MENU_CAMERA_BUZZ)end
return off
end
local on=G.kept_set(m,key,true)
if on then G.set_mine(key,true)end
return on
end
local ge="ofRoomPowers"
G.ROOM_KEY=ge
local cX=190
local bk={"ofRoomPowers","ofRoomPowers2","ofRoomPowers3"}
G.ROOM_CHUNK=cX
G.ROOM_KEYS=bk
local fE,de=nil,nil
function G.room_text()
local hQ=OF.util.joined(bk)
if type(hQ)~="string"then return""end
return hQ
end
local function eY(piece)
local key,at=string.match(piece,"^([^=]+)=(%d+)$")
if key==nil then key,at=piece,nil end
local entry=G.find(key)
if entry==nil or not G.is_toggle(entry)then return nil end
return key,G.clamp_step(key,at~=nil and tonumber(at)or nil)
end
function G.room_parse(d3)
local hR,fF={},{}
if d3==nil or d3==""then return hR end
local hS={}
for piece in string.gmatch(d3,"[^,]+")do
local key,at=eY(piece)
if key~=nil then hS[key]={at=at}end
end
for _,entry in ipairs(G.EVERY)do
local one=hS[entry.key]
if one~=nil then
local eZ=G.slot_of(entry.key)
if eZ==nil or fF[eZ]==nil then
if eZ~=nil then fF[eZ]=entry.key end
hR[entry.key]=one.at or 1
end
end
end
return hR
end
function G.room()
local text=G.room_text()
if de==nil or fE~=text then
fE=text
de=G.room_parse(text)
end
return de
end
function G.room_stop(key)
if key==nil then return nil end
return G.room()[key]
end
function G.room_on(key)
return G.room_stop(key)~=nil
end
function G.room_any()
return next(G.room())~=nil
end
function G.room_packed(j9)
local parts={}
for _,entry in ipairs(G.EVERY)do
local at=j9[entry.key]
if at~=nil then
local piece=entry.key
local gN=G.clamp_step(entry.key,nil)
if gN~=nil and at~=gN then
piece=piece.."="..tostring(at)
end
table.insert(parts,piece)
end
end
return table.concat(parts,",")
end
local bt=false
local function ad()
if bt and OF.net~=nil and OF.net.ACTIONS~=nil and OF.net.ACTIONS["roompower"]~=nil then return end
if not OF.util.asks(OF.net,"register_action")then return end
bt=true
OF.net.register_action("roompower","powerup_other",
function(_,key,at)
if not OF.util.is_host()then return false,"Only the host."end
local gf=math.floor(tonumber(at)or 0)
return G.write_room(tostring(key),gf>0,
gf>0 and gf or nil)
end)
OF.net.register_action("roompowerclear","powerup_other",function()
if not OF.util.is_host()then return false,"Only the host."end
return G.write_room_set({})
end)
end
G.register_room_action=ad
hook_event(HOOK_ON_MODS_LOADED,function()ad()end,{group="FREE",lend="of_powerups.lua"})
function G.write_room(key,value,at)
local entry=G.find(key)
if entry==nil or not G.is_toggle(entry)then
return false,"No such powerup."
end
if value then
local fG=OF.perms.lock_says(G.lock_key(key))
if fG~=nil then return false,fG end
end
local fH=G.room_parse(G.room_text())
if value then
fH[key]=G.clamp_step(key,
type(at)=="number"and math.floor(at)or nil)or 1
local hT=G.slot_of(key)
if hT~=nil then
for other in pairs(fH)do
if other~=key and G.slot_of(other)==hT then
fH[other]=nil
end
end
end
else
fH[key]=nil
end
return G.write_room_set(fH)
end
function G.write_room_set(ka)
local hU=G.room_packed(ka)
local parts={}
for piece in string.gmatch(hU,"[^,]+")do table.insert(parts,piece..",")end
if#parts>0 then parts[#parts]=string.sub(parts[#parts],1,-2)end
local d4=OF.util.chunk_parts(parts,cX)
if d4==nil or#d4>#bk then
return false,"The lobby would not take that."
end
for index,key in ipairs(bk)do
if not OF.util.publish(key,d4[index]or"")then
return false,"The lobby would not take that."
end
end
return true
end
function G.set_room(key,value,at)
local entry=G.find(key)
if entry==nil or not G.is_toggle(entry)then
return false,"No such powerup."
end
if value then
local fI=OF.perms.lock_says(G.lock_key(key))
if fI~=nil then return false,fI end
end
if not OF.perms.can("powerup_other")then
return false,"Your rank cannot set the lobby's powerups. ("
..OF.perms.tier_name(OF.perms.required("powerup_other")).."+)"
end
ad()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roompower",key,
value and math.floor(at or 1)or 0)
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room(key,value,at)
end
function G.set_room_stop(key,at)
if type(at)~="number"then return false,"That is not a setting."end
at=math.floor(at)
if at<=0 then return G.set_room(key,false)end
return G.set_room(key,true,at)
end
function G.clear_room()
if not OF.perms.can("powerup_other")then
return false,"Your rank cannot set the lobby's powerups. ("
..OF.perms.tier_name(OF.perms.required("powerup_other")).."+)"
end
ad()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roompowerclear")
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room_set({})
end
G.mine=G.mine or{}
G.mineStop=G.mineStop or{}
G.mineAmount=G.mineAmount or{}
function G.mine_stop(key)
return G.clamp_step(key,G.mineStop[key])
end
function G.mine_state(key)
local hV=G.mine[key]
if hV==nil then return nil end
local room=G.room_stop(key)
if hV==false then
if room==nil then return nil end
return false
end
if room~=nil and(G.mine_stop(key)or 1)==room then return nil end
return true
end
function G.wished(key)
if key==nil then return false end
if G.mine[key]~=nil then return true end
return G.room_stop(key)~=nil
end
function G.settle_mine(key)
if G.mine_state(key)~=nil then return false end
G.mine[key]=nil
G.mineStop[key]=nil
G.mineAmount[key]=nil
return true
end
function G.set_mine(key,bE)
local entry=G.find(key)
if entry==nil or not G.is_toggle(entry)then
return false,"No such powerup."
end
if bE~=nil and bE~=true and bE~=false then
return false,"That is not a setting."
end
if bE==true then
local fJ=OF.perms.lock_says(G.lock_key(key))
if fJ~=nil then return false,fJ end
if OF.quickslots~=nil and type(OF.quickslots.on_tick)=="function"then
local jA,why=OF.quickslots.on_tick(key)
if jA==false then return false,why end
end
end
if bE==true then
if G.mineStop[key]==nil then
G.mineStop[key]=G.step(key)
end
local hW=G.slot_of(key)
if hW~=nil then
for other,iS in pairs(G.mine)do
if other~=key and iS==true
and G.slot_of(other)==hW then
G.mine[other]=nil
G.mineStop[other]=nil
G.mineAmount[other]=nil
end
end
end
else
local e_=G.slot_of(key)
if e_~=nil and G.carried[e_]==key then
G.drop_carried(e_)
G.take_off(e_)
end
local kept=G.KEPT[key]
local m=gMarioStates[0]
if kept~=nil and G.mine[key]==true
and m~=nil and kept.is_on(m)then
G.kept_set(m,key,false)
end
end
G.mine[key]=bE
if bE==nil then
G.mineStop[key]=nil
G.mineAmount[key]=nil
end
G.settle_mine(key)
return true
end
function G.reset_page()
local lobby=OF.perms.can("powerup_other")
if lobby and G.room_any()then G.clear_room()end
local keys={}
for key in pairs(G.mine)do keys[#keys+1]=key end
for _,key in ipairs(keys)do G.set_mine(key,nil)end
G.reset_options()
G.stays={}
G.set_use_button("B")
local mods=true
if OF.util.asks(OF.modifiers,"reset_keys")then mods=OF.modifiers.reset_keys({"cloud","charbox"})end
if OF.util.asks(OF.cheats,"drawn_keys")then
mods=OF.cheats.reset_keys(OF.cheats.drawn_keys("powerups",false))and mods
end
if lobby and mods then return true,"Powerups: the lobby's back to its defaults, your own boxes off."end
return true,"Powerups: your own boxes off - the lobby's ask a higher rank."
end
function G.forget_mine()
local had=next(G.mine)~=nil
G.mine={}
G.mineStop={}
G.mineAmount={}
G.keptGiven={}
return had
end
function G.refuse_all()
for _,entry in ipairs(G.EVERY)do
if entry.carry==true then G.set_mine(entry.key,false)end
end
return true
end
function G.in_force(key,es)
local entry=G.find(key)
if entry==nil or not G.is_toggle(entry)then return 0,false end
if not es and G.round_takes_caps()then return 0,false end
local gO=G.mine_state(key)
if gO==true then return G.mine_stop(key)or 1,true end
if gO==false then return 0,true end
local hX=G.slot_of(key)
if hX~=nil then
for other,iT in pairs(G.mine)do
if iT==true and other~=key
and G.slot_of(other)==hX then
return 0,false
end
end
end
local at=G.room_stop(key)
if at~=nil then return at,false end
return 0,false
end
G.SOAR_CRUISE=34.0
G.SOAR_BOOST=68.0
G.SOAR_PITCH_RATE=0x180
G.SOAR_PITCH_MAX=0x3C00
G.SOAR_LEVEL=0x100
G.SOAR_DEADZONE=8
G.SOAR_STICK_FULL=64
G.soarPitch=0
G.soaring=false
local function et(value)
if value>=0 then return math.floor(value)end
return-math.floor(-value)
end
local function he(value,target,step)
if value>target then
value=value-step
if value<target then return target end
return value
end
if value<target then
value=value+step
if value>target then return target end
return value
end
return target
end
function G.free_flight_watch(m)
if m==nil then
G.soaring=false
return false
end
local key=G.worn[G.SLOT_CAP]
local hY=key~=nil and G.SUITS[key]or nil
if hY==nil or not hY.free
or ACT_FLYING==nil or m.action~=ACT_FLYING then
G.soaring=false
return false
end
return true
end
function G.free_flight_step(m)
if m==nil then return false end
if not G.free_flight_watch(m)then return false end
if not G.soaring then
G.soaring=true
G.soarPitch=0
end
local a5=m.controller
local d5=(a5~=nil and tonumber(a5.stickY))or 0
local jB=(a5~=nil and tonumber(a5.buttonDown))or 0
local aB=G.soarPitch
if d5>G.SOAR_DEADZONE or d5<-G.SOAR_DEADZONE then
aB=aB
-d5*G.SOAR_PITCH_RATE/G.SOAR_STICK_FULL
else
aB=he(aB,0,G.SOAR_LEVEL)
end
if aB>G.SOAR_PITCH_MAX then aB=G.SOAR_PITCH_MAX end
if aB<-G.SOAR_PITCH_MAX then aB=-G.SOAR_PITCH_MAX end
G.soarPitch=aB
local speed=G.SOAR_CRUISE
if OF.util.has_flag(jB,A_BUTTON)then speed=G.SOAR_BOOST end
local yaw=m.faceAngle~=nil and(tonumber(m.faceAngle.y)or 0)or 0
local hZ=speed*coss(aB)
m.forwardVel=speed
if m.faceAngle~=nil then m.faceAngle.x=et(aB)end
if m.vel~=nil then
m.vel.x=hZ*sins(yaw)
m.vel.y=speed*sins(aB)
m.vel.z=hZ*coss(yaw)
m.slideVelX=m.vel.x
m.slideVelZ=m.vel.z
end
return true
end
G.BALL_BEHAVIOUR="id_bhvBouncingFireballFlame"
G.BALL_AHEAD=90
G.BALL_LIFT=50
G.BALL_HIT=130
G.BALL_SWEEP=190
G.BALL_SPEED=75
G.BALL_DRAG=4.0
G.BALL_HOP=16
G.BALL_GRAVITY=-2.0
G.BALL_BOUNCE=-0.9
G.BALL_SCALE=1.5
G.BALLS={
[1]={model="E_MODEL_RED_FLAME",attack="ATTACK_FROM_ABOVE",
hurts="burn",thaw=true},
[2]={model="E_MODEL_BLUE_FLAME",attack="ATTACK_KICK_OR_TRIP",
hurts="hold",hold="ice"},
[3]={model="E_MODEL_BUBBLE",attack="ATTACK_FROM_BELOW",
hurts="blow",hold="bubble"},
[4]={model="E_MODEL_SPARKLES",attack="ATTACK_FAST_ATTACK",
hurts="shock",chain=true},
[5]={model="E_MODEL_MIST",attack="ATTACK_PUNCH",
hurts="sleep",opacity=230,scale=2.5,hold="sleep"},
[6]={model="E_MODEL_METALLIC_BALL",attack="ATTACK_GROUND_POUND_OR_TWIRL",
hurts="knock",scale=0.6,hop=66,speed=23,arc=true,most=2,
geo="of_hammer_geo",geoScale=1.5,throwSound="SOUND_ACTION_THROW"},
}
G.ENEMY_LISTS={
"OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_DESTRUCTIVE",
}
G.ENEMY_TOUCH={
"INTERACT_BOUNCE_TOP","INTERACT_BOUNCE_TOP2","INTERACT_DAMAGE",
"INTERACT_KOOPA","INTERACT_BULLY","INTERACT_MR_BLIZZARD",
"INTERACT_HIT_FROM_BELOW",
}
G.ENEMY_BEHAVIOURS={
"id_bhvBobomb","id_bhvChuckya","id_bhvHeaveHo",
"id_bhvKingBobomb","id_bhvSmallWhomp","id_bhvWhompKingBoss",
"id_bhvHomingAmp","id_bhvCirclingAmp","id_bhvBubba",
"id_bhvUnagi","id_bhvUnagiSubobject",
}
G.SURFACE_ENEMIES={"id_bhvSmallWhomp","id_bhvWhompKingBoss",
"id_bhvEyerokHand"}
local bF,bV=nil,nil
local function a6(names)
local out={}
for _,name in ipairs(names)do
local value=_G[name]
if type(value)=="number"then table.insert(out,value)end
end
return out
end
local function ck()
if bF==nil then bF=a6(G.ENEMY_LISTS)end
return bF
end
local function e0()
if bV==nil then bV=a6(G.ENEMY_TOUCH)end
return bV
end
local ct=nil
local function fK()
if ct==nil then ct=a6(G.ENEMY_BEHAVIOURS)end
return ct
end
local function ay(object)
if object==nil or obj_has_behavior_id==nil then return nil end
for _,id in ipairs(fK())do
if obj_has_behavior_id(object,id)==1 then return id end
end
return nil
end
local function aJ(iU)
for _,name in ipairs(G.SURFACE_ENEMIES)do
local id=_G[name]
local object=type(id)=="number"
and N(id)or nil
local gg=0
while object~=nil and gg<32 do
gg=gg+1
local hf=O(object)
if object.activeFlags~=0 then iU(object)end
object=hf
end
end
end
local function cu(object)
local d6=object.oInteractType
if type(d6)=="number"then
for _,bit in ipairs(e0())do
if OF.util.has_flag(d6,bit)then return true end
end
end
return ay(object)~=nil
end
G.KING_BOBOMB={fights={[1]=true,[2]=true},hurt=6,beaten=7}
G.WHOMP={lying=6,dying=8,gone=9,shake=1}
G.UNAGI_DEN=2
local function bW(object)
if type(object.oSyncID)=="number"and object.oSyncID~=0 then
OF.util.optional("network_send_object",nil,object,true)
end
end
local function aG(object)
if OF.util.asks(OF.celebrate,"puff")then
OF.celebrate.puff(object.oPosX or 0,(object.oPosY or 0)+80,object.oPosZ or 0)
end
OF.util.optional("obj_mark_for_deletion",nil,object)
bW(object)
end
G.puff_away=aG
function G.strike_king_bobomb(bG)
local K=G.KING_BOBOMB
if(bG.oHeldState or 0)~=0 or not K.fights[bG.oAction or-1]
or(bG.oHealth or 0)<=0 then
return false
end
bG.oHealth=bG.oHealth-1
bG.oAction=bG.oHealth>0 and K.hurt or K.beaten
bG.oSubAction=0
bW(bG)
return true
end
function G.strike_whomp(ag)
local W=G.WHOMP
if ag.oAction==W.dying or ag.oAction==W.gone then return false end
if(ag.oBehParams2ndByte or 0)==0 then
ag.oAction=W.dying
bW(ag)
return true
end
if ag.oAction~=W.lying or(ag.oSubAction or 0)~=0
or(ag.oHealth or 0)<=0 then
return false
end
ag.oHealth=ag.oHealth-1
if ag.oHealth<=0 then
ag.oAction=W.dying
else
ag.oSubAction=W.shake
ag.oWhompShakeVal=0
if OF.util.asks(OF.celebrate,"puff")then
OF.celebrate.puff(ag.oPosX or 0,(ag.oPosY or 0)+80,ag.oPosZ or 0)
end
end
bW(ag)
return true
end
function G.strike_unagi(object)
local cl=object
if obj_has_behavior_id(object,id_bhvUnagi)~=1 then cl=object.parentObj end
if cl==nil or cl.activeFlags==0 or obj_has_behavior_id(cl,id_bhvUnagi)~=1 then
return false
end
if(cl.oAnimState or 0)~=0 then
if cl.oAction==G.UNAGI_DEN then return false end
cl.oAction=G.UNAGI_DEN
bW(cl)
return true
end
cl.oUnagiUnk1B2=0
aG(cl)
return true
end
function G.unagi_piece(piece)
if piece==nil then return false end
local h_=piece.parentObj
if h_~=nil and h_.activeFlags~=0 and obj_has_behavior_id(h_,id_bhvUnagi)==1 then
return false
end
OF.util.optional("obj_mark_for_deletion",nil,piece)
return true
end
function G.blow_bobomb(object)
local eF=BOBOMB_ACT_EXPLODE or 3
if(object.oHeldState or 0)~=0 or object.oAction==eF then return false end
object.oAction=eF
G.bobombsBlown=(G.bobombsBlown or 0)+1
if type(object.oSyncID)=="number"and object.oSyncID~=0 then
OF.util.optional("network_send_object",nil,object,true)
end
return true
end
function G.shot_strike(object)
if object==nil or object.activeFlags==0 then return false end
if id_bhvBobomb~=nil and ay(object)==id_bhvBobomb then return G.blow_bobomb(object)end
return G.homing_strike(object)
end
function G.strike(object,cY,x,y,z)
if object==nil or object.activeFlags==0 then return false end
if OF.hits~=nil and type(OF.hits.is_foe)=="function"and OF.hits.is_foe(object)
and OF.foes~=nil and type(OF.foes.shot)=="function"then
return OF.foes.shot(object,x or object.oPosX or 0,y or((object.oPosY or 0)+100),z or object.oPosZ or 0,1)
end
local named=ay(object)
if named~=nil and named==id_bhvKingBobomb then
return G.strike_king_bobomb(object)
elseif named~=nil and(named==id_bhvSmallWhomp or named==id_bhvWhompKingBoss)then
return G.strike_whomp(object)
elseif named~=nil and(named==id_bhvUnagi or named==id_bhvUnagiSubobject)then
return G.strike_unagi(object)
elseif id_bhvBowser~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(object,id_bhvBowser)==1 then
return G.homing_strike(object)
elseif named~=nil and named==id_bhvBubba then
if type(cY)~="number"or INT_STATUS_INTERACTED==nil
or INT_STATUS_WAS_ATTACKED==nil then
return false
end
object.oHealth=0
object.oInteractStatus=INT_STATUS_INTERACTED+INT_STATUS_WAS_ATTACKED+cY
return true
elseif named~=nil and named==id_bhvBobomb then
return G.blow_bobomb(object)
elseif named~=nil then
aG(object)
return true
end
if type(cY)~="number"or INT_STATUS_INTERACTED==nil
or INT_STATUS_WAS_ATTACKED==nil then
return false
end
object.oInteractStatus=INT_STATUS_INTERACTED+INT_STATUS_WAS_ATTACKED+cY
return true
end
G.HOMING_KILL="ATTACK_GROUND_POUND_OR_TWIRL"
function G.homing_strike(object)
if object==nil or object.activeFlags==0 then return false end
local named=ay(object)
local function has(id)return type(id)=="number"and obj_has_behavior_id~=nil
and obj_has_behavior_id(object,id)==1 end
if named~=nil and named==id_bhvKingBobomb then
if(object.oHeldState or 0)~=0 or(object.oHealth or 0)<=0 then return false end
local K=G.KING_BOBOMB
object.oHealth=object.oHealth-1
object.oAction=object.oHealth>0 and K.hurt or K.beaten
object.oSubAction=0
bW(object)
return true
elseif named~=nil and named==id_bhvWhompKingBoss then
local W=G.WHOMP
if object.oAction==W.dying or object.oAction==W.gone or(object.oHealth or 0)<=0 then
return false
end
object.oHealth=object.oHealth-1
if object.oHealth<=0 then
object.oAction=W.dying
elseif object.oAction==W.lying and(object.oSubAction or 0)==0 then
object.oSubAction=W.shake
object.oWhompShakeVal=0
end
if OF.util.asks(OF.celebrate,"puff")then
OF.celebrate.puff(object.oPosX or 0,(object.oPosY or 0)+80,object.oPosZ or 0)
end
bW(object)
return true
elseif has(id_bhvBowser)then
local fL=object.oAction
if fL==G.BOWSER_HIT_ACTION or fL==G.BOWSER_DEAD_ACTION
or(object.oHealth or 0)<=0 or(object.oHeldState or 0)~=0 then
return false
end
object.oHealth=(object.oHealth or 1)-1
object.oAction=object.oHealth<=0 and G.BOWSER_DEAD_ACTION or G.BOWSER_HIT_ACTION
bW(object)
return true
elseif named~=nil and named==id_bhvBobomb then
if(object.oHeldState or 0)~=0 then return false end
aG(object)
return true
elseif named~=nil and(named==id_bhvHomingAmp or named==id_bhvCirclingAmp)then
aG(object)
return true
elseif named~=nil then
return G.strike(object,_G[G.HOMING_KILL])
end
local fM=_G[G.HOMING_KILL]
if type(fM)~="number"or INT_STATUS_INTERACTED==nil or INT_STATUS_WAS_ATTACKED==nil then
return false
end
if(object.oInteractType or 0)==(INTERACT_BULLY or-1)and not G.is_boss(object)
and not has(id_bhvBigBully)and not has(id_bhvBigChillBully)then
aG(object)
return true
end
object.oInteractStatus=INT_STATUS_INTERACTED+INT_STATUS_WAS_ATTACKED+fM
return true
end
local function a8(object)
local id=object.oSyncID
if type(id)~="number"or id==0 then return true end
return aN(id)==true
end
local function b5(object,x,y,z)
local dx=(object.oPosX or 0)-x
local dy=(object.oPosY or 0)-y
local dz=(object.oPosZ or 0)-z
return dx*dx+dy*dy+dz*dz
end
function G.touches(object,x,y,z,pad)
if object==nil then return false end
pad=pad or 0
local fN=math.max(tonumber(object.hitboxRadius)or 0,tonumber(object.hurtboxRadius)or 0)
local height=math.max(tonumber(object.hitboxHeight)or 0,tonumber(object.hurtboxHeight)or 0)
if fN<=0 or height<=0 then return b5(object,x,y,z)<pad*pad end
local dx,dz=(object.oPosX or 0)-x,(object.oPosZ or 0)-z
local gP=fN+pad
if dx*dx+dz*dz>gP*gP then return false end
local bottom=(object.oPosY or 0)-(tonumber(object.hitboxDownOffset)or 0)
return y>=bottom-pad and y<=bottom+height+pad
end
G.BODY_HEIGHT=160
function G.body_apart(m,x,y,z)
if m==nil or m.pos==nil then return math.huge end
local e1=m.pos.y
local bu=y
if bu<e1 then bu=e1 end
if bu>e1+G.BODY_HEIGHT then bu=e1+G.BODY_HEIGHT end
local dx,dy,dz=m.pos.x-x,bu-y,m.pos.z-z
return dx*dx+dy*dy+dz*dz
end
function G.each_enemy(gQ)
for _,list in ipairs(ck())do
local object=aA(list)
local gh=0
while object~=nil and gh<96 do
gh=gh+1
local hg=aI(object)
if object.activeFlags~=0 and cu(object)then gQ(object)end
object=hg
end
end
aJ(gQ)
end
function G.may_hit_enemy(object)return object~=nil and a8(object)end
function G.is_boss(object)
local named=ay(object)
return named~=nil and(named==id_bhvKingBobomb or named==id_bhvWhompKingBoss)
or(id_bhvEyerokHand~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(object,id_bhvEyerokHand)==1)
or(id_bhvBowser~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(object,id_bhvBowser)==1)
end
G.BALL_SPENT_PACKET="ballspent"
G.BALL_SPENT_NEAR=400
local function bX(e2)
e2.oBehParams2ndByte=0
local gi=e2.header~=nil and e2.header.gfx~=nil and e2.header.gfx.node or nil
if gi~=nil and GRAPH_RENDER_INVISIBLE~=nil then
gi.flags=(tonumber(gi.flags)or 0)|GRAPH_RENDER_INVISIBLE
end
end
local function bY(d7)
bX(d7)
OF.util.optional("obj_mark_for_deletion",nil,d7)
if type(d7.oSyncID)=="number"and d7.oSyncID~=0 then
OF.util.optional("network_send_object",nil,d7,true)
end
end
function G.ball_spent_heard(bw,x,y,z)
bw=tonumber(bw)
if bw==nil then return false end
local bhv=_G[G.BALL_BEHAVIOUR]
if type(bhv)~="number"then return false end
local near=G.BALL_SPENT_NEAR*G.BALL_SPENT_NEAR
local best,d8=nil,nil
local bH=N(bhv)
local gj=0
while bH~=nil and gj<64 do
gj=gj+1
if bH.activeFlags~=0 and(bH.oBehParams or 0)==bw+1 then
local dx=(bH.oPosX or 0)-(tonumber(x)or 0)
local dy=(bH.oPosY or 0)-(tonumber(y)or 0)
local dz=(bH.oPosZ or 0)-(tonumber(z)or 0)
local d=dx*dx+dy*dy+dz*dz
if d<near and(d8==nil or d<d8)then best,d8=bH,d end
end
bH=O(bH)
end
if best==nil then return false end
if J(0)==bw then
bY(best)
else
bX(best)
end
return true
end
local function bl(df)
local eG=(df.oBehParams or 0)-1
local mine=J(0)
if mine~=nil and eG==mine then
bY(df)
return
end
bX(df)
local h0={ofp=G.BALL_SPENT_PACKET,t=eG,
x=math.floor(df.oPosX or 0),y=math.floor(df.oPosY or 0),
z=math.floor(df.oPosZ or 0)}
if OF.util.is_host()then
OF.util.tell_all(h0)
else
OF.util.send_to_host(h0)
end
end
G.CHAIN_REACH=700
local function eu(live)
if INT_STATUS_INTERACTED==nil or INT_STATUS_WAS_ATTACKED==nil then
return 0
end
if G.flowers_stand_down()then return 0 end
local h1=0
local cm,fO={},{}
local function gR(object)
table.insert(cm,object)
local owned=a8(object)
for _,bI in ipairs(live)do
local which=bI.oBehParams2ndByte or 0
local kind=G.BALLS[which]
local cZ=kind~=nil and _G[kind.attack]or nil
if kind~=nil and type(cZ)=="number"and cZ~=0
and(kind.hold~=nil or owned)
and(bI.oBehParams2ndByte or 0)~=0
and G.touches(object,bI.oPosX or 0,bI.oPosY or 0,
bI.oPosZ or 0,G.BALL_SWEEP)then
if kind.hold~=nil then
G.hold_enemy(object,kind.hold)
else
if kind.thaw then G.let_go(object)end
G.strike(object,cZ,bI.oPosX,bI.oPosY,bI.oPosZ)
if kind.chain then
table.insert(fO,{from=object,attack=cZ})
end
end
bl(bI)
h1=h1+1
break
end
end
end
for _,list in ipairs(ck())do
local object=aA(list)
local gk=0
while object~=nil and gk<96 do
gk=gk+1
if object.activeFlags~=0 and cu(object)then gR(object)end
object=aI(object)
end
end
aJ(gR)
for _,link in ipairs(fO)do
G.chain_from(link.from,link.attack,cm)
end
return h1
end
function G.chain_from(from,h2,candidates)
if from==nil then return nil end
local iV=G.CHAIN_REACH*G.CHAIN_REACH
local best,d9=nil,nil
for _,other in ipairs(candidates or{})do
if other~=from and other.activeFlags~=0 then
local d=b5(other,from.oPosX or 0,from.oPosY or 0,from.oPosZ or 0)
if d<iV and(d9==nil or d<d9)then
best,d9=other,d
end
end
end
if best==nil then return nil end
G.spark_at(from.oPosX or 0,(from.oPosY or 0)+40,from.oPosZ or 0)
G.spark_at(best.oPosX or 0,(best.oPosY or 0)+40,best.oPosZ or 0)
if a8(best)then
G.strike(best,h2)
end
OF.sounds.play(SOUND_GENERAL_SHORT_STAR or SOUND_OBJ_SNUFIT_SHOOT)
return best
end
function G.spark_at(x,y,z)
if spawn_non_sync_object==nil then return nil end
local bhv=id_bhvSparkleSpawn or id_bhvSparkle
if type(bhv)~="number"or type(E_MODEL_SPARKLES)~="number"then return nil end
return OF.slots.spawn_non_sync(bhv,E_MODEL_SPARKLES,x,y,z,nil)
end
G.ICE_HOLD=0.5
local gl=2
G.QUIET_ROOM_NOTE="enemies only, until Players touching is fighting"
G.ONE_AT_A_TIME=
"One cap, one flower, one transformation, one coin field - the rest stacks."
G.is_enemy=cu
G.MEGA={scale=3.0,frames=600,lifeFrom=8,reach=2.0,
knockEvery=30,room=160}
G.MEGA_SOUND={grow="SOUND_MENU_EXIT_PIPE",shrink="SOUND_MENU_ENTER_PIPE",
shot="SOUND_MENU_MESSAGE_NEXT_PAGE"}
G.MEGA_PACKET="megas"
G.MEGA_KINDS={g="grow",s="shrink",f="shot"}
local function aX(bJ,kind)
local name=G.MEGA_SOUND[kind]
local m=gMarioStates~=nil and gMarioStates[bJ]or nil
if name==nil or m==nil then return false end
if bJ~=0 then
local kb=gNetworkPlayers~=nil and gNetworkPlayers[bJ]or nil
if kb==nil or not kb.connected then return false end
local here=OF.util.optional("is_player_in_local_area",true,m)
if here==false or here==0 then return false end
end
G.sound_at(m,name)
return true
end
function G.mega_sound(kind)
aX(0,kind)
return G.mega_tell(kind)
end
function G.mega_tell(kind)
local s=nil
for short,long in pairs(G.MEGA_KINDS)do
if long==kind then s=short end
end
if s==nil then return false end
if OF.util.is_host()then
return OF.util.tell_all({ofp=G.MEGA_PACKET,who=J(0),
s=s})
end
return OF.util.send_to_host({ofp=G.MEGA_PACKET,s=s})
end
function G.host_hears(data)
if type(data)~="table"or not OF.util.asks(OF.pass,"owner")then return nil end
local who=OF.pass.owner(data.pk)
local li=who~=nil and OF.util.local_from_global(who)or nil
if li==nil or li==0 then return nil end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(li)then return nil end
return li,who
end
function G.mega_heard(data)
local kind=G.MEGA_KINDS[data.s]
if kind==nil then return false end
if OF.util.is_host()then
local kc,who=G.host_hears(data)
if kc==nil then return false end
aX(kc,kind)
OF.util.tell_all({ofp=G.MEGA_PACKET,who=who,s=data.s})
return true
end
if not OF.util.from_host_effect(data)then return false end
local jC=OF.util.local_from_global(tonumber(data.who))
if jC==nil or jC==0 then return false end
return aX(jC,kind)
end
G.mega=G.mega or nil
G.megaLeft=G.megaLeft or nil
G.megaGate=G.megaGate or nil
G.megaTold=G.megaTold or false
G.megaKnockedAt=G.megaKnockedAt or-99
G.megaClock=G.megaClock or 0
function G.mega_fits(m,scale)
if m==nil or m.pos==nil then return false end
local jD=G.MEGA.room*(scale or G.MEGA.scale)
local h3=find_ceil_height~=nil and find_ceil_height(m.pos.x,m.pos.y+80,m.pos.z)
or nil
if type(h3)~="number"then return true end
return h3-m.pos.y>=jD
end
function G.mega_gate_allows(m)
local gate=G.megaGate
if type(gate)~="function"then return true end
local kd=gNetworkPlayers[m.playerIndex or 0]
return gate(kd~=nil and kd.globalIndex or 0)~=false
end
function G.mega_grow(m,frames,owner)
if m==nil or(m.playerIndex or 0)~=0 then return false,"not this machine's"end
if not G.mega_gate_allows(m)then return false,"one at a time"end
if not G.mega_fits(m)then return false,"no space"end
if not OF.util.asks(OF.cheats,"timed_size")then return false,"no size owner"end
OF.cheats.timed_size(G.MEGA.scale,frames or G.MEGA.frames,owner or"row")
local cv=G.megaSeen
if cv==nil then
cv={}
G.megaSeen=cv
if OF.util.asks(OF.util,"watch_unload")then OF.util.watch_unload(cv)end
end
for k in pairs(cv)do cv[k]=nil end
G.mega={crushed=0,seen=cv}
G.mega_sound("grow")
return true
end
function G.mega_on()
return G.mega~=nil and OF.util.asks(OF.cheats,"timed_size_left")
and(OF.cheats.timed_size_left()or 0)>0
end
function G.mega_shrink(gm)
local was=G.mega~=nil
if was and gm and OF.util.asks(OF.cheats,"timed_size_left")then
G.megaLeft=OF.cheats.timed_size_left()
end
if was and gMarioStates~=nil and gMarioStates[0]~=nil then
G.mega_sound("shrink")
end
G.mega=nil
if OF.util.asks(OF.cheats,"end_timed_size")then OF.cheats.end_timed_size()end
return was
end
function G.mega_crush(m)
local gS=G.mega
if gS==nil then return false end
gS.crushed=gS.crushed+1
G.sound_at(m,"SOUND_OBJ_STOMPED")
if gS.crushed>=G.MEGA.lifeFrom then
m.numLives=(m.numLives or 0)+1
G.sound_at(m,"SOUND_GENERAL_COLLECT_1UP")
return true
end
return false
end
function G.mega_sweep(m)
local h4=G.mega
if h4==nil or m==nil or m.marioObj==nil then return 0 end
if G.flowers_stand_down()then return 0 end
local fP=ATTACK_GROUND_POUND_OR_TWIRL
if INT_STATUS_INTERACTED==nil or INT_STATUS_WAS_ATTACKED==nil
or type(fP)~="number"then
return 0
end
local h5=(m.marioObj.hitboxRadius or 37)*G.MEGA.reach
local jE=m.marioObj.hitboxHeight or 160
local dg=0
local lists=G.MEGA_LISTS
if lists==nil then
lists={OBJ_LIST_GENACTOR,OBJ_LIST_PUSHABLE,OBJ_LIST_DESTRUCTIVE,OBJ_LIST_SURFACE}
G.MEGA_LISTS=lists
end
for _,list in ipairs(lists)do
local object=type(list)=="number"
and aA(list)or nil
local gn=0
while object~=nil and gn<96 do
gn=gn+1
local gp=object.oInteractType or 0
local h6=INTERACT_BREAKABLE~=nil
and OF.util.has_flag(gp,INTERACT_BREAKABLE)
if object.activeFlags~=0 and not h4.seen[object]
and(h6 or G.is_enemy(object))then
local dx=(object.oPosX or 0)-m.pos.x
local dz=(object.oPosZ or 0)-m.pos.z
local dy=(object.oPosY or 0)-m.pos.y
local gT=h5+(object.hitboxRadius or 0)
if dx*dx+dz*dz<gT*gT and dy>-60 and dy<jE then
h4.seen[object]=true
G.strike(object,fP)
G.mega_crush(m)
dg=dg+1
end
end
object=aI(object)
end
end
return dg
end
function G.mega_touch(m,eH)
if m==nil or eH==nil or(m.playerIndex or 0)~=0 then return false end
if not G.mega_on()then return false end
local i9=G.mega
local gq=eH.oInteractType or 0
local h7=INTERACT_BREAKABLE~=nil and OF.util.has_flag(gq,INTERACT_BREAKABLE)
if not h7 and not G.is_enemy(eH)then return false end
if type(ATTACK_GROUND_POUND_OR_TWIRL)~="number"or INT_STATUS_INTERACTED==nil then
return false
end
if not i9.seen[eH]then
i9.seen[eH]=true
G.strike(eH,ATTACK_GROUND_POUND_OR_TWIRL)
G.mega_crush(m)
end
return true
end
function G.mega_knock_me(m)
if m==nil or(m.playerIndex or 0)~=0 then return false end
G.megaClock=G.megaClock+1
if G.mega_on()then return false end
if G.megaClock-G.megaKnockedAt<G.MEGA.knockEvery then return false end
if not G.ball_may_touch(m)then return false end
for index=1,(MAX_PLAYERS or 16)-1 do
local jF=gNetworkPlayers[index]
local them=gMarioStates[index]
if jF~=nil and jF.connected and them~=nil and them.pos~=nil
and G.carrying(jF.globalIndex,"mega")
and OF.util.asks(OF.cheats,"row_scale")
and OF.cheats.row_scale(index)>=G.MEGA.scale*0.95 then
local scale=OF.cheats.row_scale(index)
local dx,dz=m.pos.x-them.pos.x,m.pos.z-them.pos.z
local gU=37*scale*G.MEGA.reach
local dy=m.pos.y-them.pos.y
if dx*dx+dz*dz<gU*gU and dy>-60 and dy<80*scale then
G.megaKnockedAt=G.megaClock
if aT~=nil then m.faceAngle.y=aT(-dz,-dx)end
m.forwardVel=-32
m.vel.y=30
if ACT_HARD_BACKWARD_AIR_KB~=nil then
set_mario_action(m,ACT_HARD_BACKWARD_AIR_KB,0)
end
return true
end
end
end
return false
end
function G.mega_frame(m)
if G.mega~=nil and not G.mega_on()then
G.mega=nil
G.megaLeft=nil
G.mega_sound("shrink")
G.set_mine("mega",false)
G.drop_carried(G.SLOT_BODY)
G.take_off(G.SLOT_BODY)
return true
end
if G.mega==nil then
local ok,why=G.mega_grow(m,G.megaLeft or G.MEGA.frames,"row")
if ok then
G.megaLeft=nil
G.megaTold=false
return true
end
if why=="no space"and not G.megaTold then
G.megaTold=true
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Not enough space to grow here - the Mega Mushroom waits","warn",4)
end
end
return false
end
m.hurtCounter=0
G.mega_sweep(m)
return true
end
G.balloonSpent=G.balloonSpent or false
function G.body_frame(m,bp)
local gV=G.spare_a_press(m)
if bp=="balloon"then
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
G.balloonSpent=false
return false
end
if G.is_balloon(OF.act.of(m))then
G.balloonSpent=true
return true
end
if gV and not G.balloonSpent then return G.inflate(m)end
return false
elseif bp=="bee"then
return G.bee_frame(m)
elseif bp=="propeller"then
return G.propeller_frame(m,gV)
elseif bp=="mega"then
return G.mega_frame(m)
elseif bp=="bunny"then
return OF.util.asks(OF.kit,"bunny_frame")and OF.kit.bunny_frame(m)==true
elseif bp=="rock"then
return OF.util.asks(OF.kit,"rock_body_frame")and OF.kit.rock_body_frame(m)==true
elseif bp=="cat"then
return OF.util.asks(OF.kit,"cat_body_frame")and OF.kit.cat_body_frame(m)==true
elseif bp=="heavy"then
return OF.util.asks(OF.terrain,"heavy_frame")and OF.terrain.heavy_frame(m)==true
elseif bp=="cape"then
return OF.util.asks(OF.kit,"cape_body_frame")and OF.kit.cape_body_frame(m)==true
elseif bp=="glider"then
return OF.util.asks(OF.grips,"glider_body_frame")and OF.grips.glider_body_frame(m)==true
end
return false
end
function G.body_off()
local m=gMarioStates[0]
if m~=nil and G.is_balloon(OF.act.of(m))then
set_mario_action(m,ACT_FREEFALL,0)
end
local h8=G.carried[G.SLOT_BODY]=="mega"
G.mega_shrink(h8)
if not h8 then G.megaLeft=nil end
G.beeLeft=G.BEE.meter
G.propeller.used,G.propeller.lift=false,0
G.balloonSpent=false
if OF.util.asks(OF.kit,"bunny_off")then
OF.kit.bunny_off(G.carried[G.SLOT_BODY]=="bunnyears")
end
if OF.util.asks(OF.kit,"rock_off")then OF.kit.rock_off()end
if OF.util.asks(OF.kit,"cat_off")then
OF.kit.cat_off(G.carried[G.SLOT_BODY]=="bellsuit")
end
if OF.util.asks(OF.kit,"cape_off")then
OF.kit.cape_off(G.carried[G.SLOT_BODY]=="cape")
end
if OF.util.asks(OF.grips,"glider_off")then OF.grips.glider_off()end
if OF.util.asks(OF.terrain,"heavy_off")then
local ja=G.worn[G.SLOT_CAP]
OF.terrain.heavy_off(ja=="metal"or ja=="allcaps")
end
return true
end
function G.body_share()
local m=gMarioStates[0]
if m==nil then return nil end
local e3=G.worn[G.SLOT_BODY]
if e3=="bee"and G.beeLeft<G.BEE.meter then
return G.beeLeft/G.BEE.meter
end
if e3=="balloon"and G.is_balloon(OF.act.of(m))then
return 1-(m.actionTimer or 0)/G.BALLOON.frames
end
if e3=="mega"and G.mega_on()then
return(OF.cheats.timed_size_left()or 0)/G.MEGA.frames
end
if e3=="cape"and OF.util.asks(OF.kit,"cape_meter_share")then
return OF.kit.cape_meter_share()
end
return nil
end
function G.body_word()
local gr=G.worn[G.SLOT_BODY]
if gr=="bee"then return"Hover"end
if gr=="balloon"then return"Balloon"end
if gr=="mega"then return"Giant"end
return"Power"
end
function G.body_bar()
local share=G.body_share()
if share==nil then return false end
if share<0 then share=0 end
if share>1 then share=1 end
if OF.util.menu_has_screen()then return false end
if djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local width=djui_hud_get_screen_width()
local height=djui_hud_get_screen_height()
local w,h=120,8
local x=width*0.5-w*0.5
local y=height*0.84
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y+14,w,share,"target",OF.lang.t(G.body_word()),{h=h})
return true
end
OF.util.plate(x-5,y-5,w+10,h+10)
OF.util.meter(x,y,w,h,share,OF.util.gold(),{r=40,g=40,b=40})
return true
end
function G.row_note(entry)
if type(entry)~="table"then return nil end
local h9=G.SUITS[entry.key]
if h9~=nil and h9.ball~=nil and not G.room_is_fighting()then
return OF.lang.t(G.QUIET_ROOM_NOTE)
end
return OF.util.say_buttons(OF.lang.t(entry.note),true)
end
function G.room_is_fighting()
if not OF.util.asks(OF.rules,"value")then return true end
return(OF.rules.value("interactions")or 0)==gl
end
G.PVP_CAPS={metal=true,vanish=true,allcaps=true}
local cd=0x00020000
function G.ball_may_touch(m)
if m==nil then return false end
if G.flowers_stand_down()then return false end
if not G.room_is_fighting()then return false end
if OF.util.has_flag(m.flags or 0,MARIO_METAL_CAP)then return false end
if OF.util.has_flag(m.flags or 0,MARIO_VANISH_CAP)then return false end
if OF.util.has_flag(m.action or 0,cd)then return false end
if(tonumber(m.invincTimer)or 0)~=0 then return false end
return true
end
G.DUCKS={"ACT_CROUCHING","ACT_START_CROUCHING","ACT_STOP_CROUCHING"}
function G.duck_shell(m)
if m==nil or(m.playerIndex or 0)~=0 then return false end
if not G.wearing("hammer")then return false end
for _,name in ipairs(G.DUCKS)do
local fQ=_G[name]
if fQ~=nil and OF.act.of(m)==fQ then return true end
end
return false
end
function G.hammer_hit(m)
if not G.knock_over(m)then return false end
m.hurtCounter=math.min((m.hurtCounter or 0)+G.HURT_PER_WEDGE,
G.U8_MAX)
return true
end
G.BALL_DOORS=G.BALL_DOORS or{}
function G.ball_door(m,jG,kind,hh)
for _,jH in ipairs(G.BALL_DOORS)do
local ok,ia=pcall(jH,m,jG,kind,hh)
if ok and ia~=nil then return ia==true end
end
return nil
end
G.ballsLive=G.ballsLive or{}
function G.balls_update(m)
if m==nil or m.pos==nil then return false end
local bhv=_G[G.BALL_BEHAVIOUR]
if type(bhv)~="number"then return false end
local mine=J(0)
local gW=G.BALL_HIT*G.BALL_HIT
local live,aK=G.ballsLive,0
for i=#live,1,-1 do live[i]=nil end
local P=N(bhv)
local gs=0
while P~=nil and gs<64 do
gs=gs+1
local kind=G.BALLS[P.oBehParams2ndByte or 0]
if kind~=nil and P.activeFlags~=0 then
P.oDragStrength=G.BALL_DRAG
G.shape_ball(P,kind)
local b6=(P.oBehParams or 0)-1
local ah=false
local near=mine~=nil and b6~=mine
and G.body_apart(m,P.oPosX or 0,P.oPosY or 0,P.oPosZ or 0)<gW
local e4=nil
if near then e4=G.ball_door(m,P,kind,b6)end
local H=OF.hits
if e4~=nil then
ah=e4
elseif H~=nil and mine~=nil and b6~=mine and kind.hurts~="hold"
and H.meets_my_ride(P.oPosX or 0,P.oPosY or 0,P.oPosZ or 0)then
ah=H.take(m,8,P.oPosX,P.oPosY,P.oPosZ,false)~=false
elseif H~=nil and mine~=nil and b6==mine
and H.parked_near(P.oPosX or 0,P.oPosY or 0,P.oPosZ or 0,G.BALL_HIT)~=nil then
ah=H.parked(H.parked_near(P.oPosX or 0,P.oPosY or 0,P.oPosZ or 0,G.BALL_HIT))
elseif near and G.ball_may_touch(m)then
if kind.hurts=="burn"and G.duck_shell(m)then
G.sound_at(m,"SOUND_GENERAL_METAL_POUND")
ah=true
elseif kind.hurts=="knock"then
ah=G.hammer_hit(m)
elseif kind.hurts=="burn"and G.iced[0]~=nil
and G.iced[0].on and(tonumber(m.freeze)or 0)>0 then
m.freeze=0
ah=true
elseif kind.hurts=="burn"then
ah=G.set_alight(m)
elseif kind.hurts=="shock"then
ah=G.zap(m)
elseif kind.hurts=="sleep"then
ah=G.dream_hit(m)
elseif kind.hurts=="blow"then
ah=G.gust(m,P.oMoveAngleYaw)
else
ah=G.ice_freeze(m)
if ah then G.saw_ice(0)end
end
end
if kind.hurts=="hold"and not ah then
G.ice_seen_near(P,gW)
end
if ah then
bl(P)
aK=aK+1
else
table.insert(live,P)
end
local frame=G.ball_frame(P)
if frame~=0 then
if kind.arc then
OF.util.frame_fly(P,frame,G.HAMMER_GRAVITY,nil)
P.oFaceAngleRoll=((tonumber(P.oFaceAngleRoll)or 0)+G.HAMMER_SPIN)%0x10000
if(tonumber(P.oTimer)or 0)>G.HAMMER_LIFE then bl(P)end
else
OF.util.frame_fly(P,frame,G.BALL_PULL,kind.hop or G.BALL_HOP)
end
elseif kind.arc then G.fly_hammer(P)
elseif OF.util.on_planet()and OF.util.asks(OF.gravplanet,"fly_step")then
if not OF.gravplanet.fly_step(P,4,kind.hop or G.BALL_HOP,10)then bl(P)end
end
end
P=O(P)
end
if#live>0 then aK=aK+G.hammer_break(live)end
if#live>0 then aK=aK+G.hammer_smash(live)end
if#live>0 then aK=aK+eu(live)end
return aK>0
end
G.HAMMER_SMASHES={"id_bhvThwomp","id_bhvThwomp2","id_bhvChainChomp"}
G.HAMMER_SMASH_REACH=190+150
function G.hammer_smash(live)
if G.flowers_stand_down()then return 0 end
local iW=G.HAMMER_SMASH_REACH*G.HAMMER_SMASH_REACH
local dh=0
for _,name in ipairs(G.HAMMER_SMASHES)do
local id=_G[name]
local object=type(id)=="number"
and N(id)or nil
local gt=0
while object~=nil and gt<32 do
gt=gt+1
local hi=O(object)
if object.activeFlags~=0 and a8(object)then
for _,di in ipairs(live)do
local kind=G.BALLS[di.oBehParams2ndByte or 0]
if kind~=nil and kind.arc and(di.oBehParams2ndByte or 0)~=0
and b5(object,di.oPosX or 0,di.oPosY or 0,
di.oPosZ or 0)<iW then
if OF.util.asks(OF.celebrate,"puff")then
OF.celebrate.puff(object.oPosX or 0,(object.oPosY or 0)+80,
object.oPosZ or 0)
end
OF.util.optional("obj_mark_for_deletion",nil,object)
if type(object.oSyncID)=="number"and object.oSyncID~=0 then
OF.util.optional("network_send_object",nil,object,true)
end
G.sound_at(gMarioStates[0],"SOUND_GENERAL_METAL_POUND")
bl(di)
dh=dh+1
break
end
end
end
object=hi
end
end
return dh+G.hammer_bowser(live)
end
G.BOWSER_HIT_ACTION,G.BOWSER_DEAD_ACTION=12,4
G.HAMMER_BOWSER_REACH=190+250
G.BOWSER_BALLS=5
function G.hammer_bowser(live)
if G.flowers_stand_down()then return 0 end
local id=id_bhvBowser
local am=type(id)=="number"
and N(id)or nil
if am==nil or am.activeFlags==0 or not a8(am)then return 0 end
local fR=am.oAction
if fR==G.BOWSER_HIT_ACTION or fR==G.BOWSER_DEAD_ACTION
or(am.oHealth or 0)<=0 or(am.oHeldState or 0)~=0 then
return 0
end
local iX=G.HAMMER_BOWSER_REACH*G.HAMMER_BOWSER_REACH
for _,cw in ipairs(live)do
local kind=G.BALLS[cw.oBehParams2ndByte or 0]
local ea=false
if kind~=nil and(cw.oBehParams2ndByte or 0)~=0
and b5(am,cw.oPosX or 0,cw.oPosY or 0,cw.oPosZ or 0)<iX then
if kind.arc then
ea=true
else
G.bowserBalls=(G.bowserBalls or 0)+1
G.sound_at(gMarioStates[0],"SOUND_OBJ_BOWSER_LAUGH")
if G.bowserBalls>=G.BOWSER_BALLS then
G.bowserBalls=0
ea=true
else
bl(cw)
return 1
end
end
end
if ea then
am.oHealth=(am.oHealth or 1)-1
am.oAction=am.oHealth<=0 and G.BOWSER_DEAD_ACTION
or G.BOWSER_HIT_ACTION
OF.util.optional("network_send_object",nil,am,true)
G.sound_at(gMarioStates[0],"SOUND_GENERAL_METAL_POUND")
bl(cw)
return 1
end
end
return 0
end
G.HAMMER_BREAK_REACH=190+100
G.HAMMER_BREAK_LISTS={"OBJ_LIST_SURFACE","OBJ_LIST_GENACTOR"}
function G.hammer_break(live)
if G.flowers_stand_down()then return 0 end
local dA=INTERACT_BREAKABLE
if type(dA)~="number"then return 0 end
local iY=G.HAMMER_BREAK_REACH*G.HAMMER_BREAK_REACH
local e5=0
for _,name in ipairs(G.HAMMER_BREAK_LISTS)do
local list=_G[name]
local object=type(list)=="number"
and aA(list)or nil
local gu=0
while object~=nil and gu<128 do
gu=gu+1
local hj=aI(object)
local gX=obj_has_behavior_id~=nil
and type(id_bhvExclamationBox)=="number"
and obj_has_behavior_id(object,id_bhvExclamationBox)==1
if object.activeFlags~=0
and OF.util.has_flag(object.oInteractType or 0,dA)
and(not gX or object.oAction==2)
and a8(object)then
for _,dj in ipairs(live)do
local kind=G.BALLS[dj.oBehParams2ndByte or 0]
if kind~=nil and kind.arc and(dj.oBehParams2ndByte or 0)~=0
and b5(object,dj.oPosX or 0,dj.oPosY or 0,
dj.oPosZ or 0)<iY then
if gX then
object.oExclamationBoxForce=1
OF.util.optional("network_send_object",nil,object,true)
else
G.strike(object,ATTACK_GROUND_POUND_OR_TWIRL)
end
bl(dj)
e5=e5+1
break
end
end
end
object=hj
end
end
return e5
end
function G.ice_seen_near(jI,iZ)
for index=1,(MAX_PLAYERS or 16)-1 do
local ke=gNetworkPlayers[index]
local other=gMarioStates[index]
if ke~=nil and ke.connected and other~=nil and other.pos~=nil
and b5(jI,other.pos.x,other.pos.y,other.pos.z)<iZ*2.25 then
G.saw_ice(index)
end
end
end
G.ICE_LIMIT={alive=3,young=45,most=150,mash=10,grace=60}
G.iceRun=G.iceRun or nil
G.iceGrace=G.iceGrace or 0
G.iceClock=G.iceClock or 0
function G.ice_alive(hk,which,gY)
local bhv=_G[G.BALL_BEHAVIOUR]
if type(bhv)~="number"then return 0 end
local count,gv=0,0
local cx=N(bhv)
while cx~=nil and gv<64 do
gv=gv+1
if cx.activeFlags~=0 and(cx.oBehParams or 0)==hk+1
and(cx.oBehParams2ndByte or 0)==which
and(gY==nil or(tonumber(cx.oTimer)or 0)<gY)then
count=count+1
end
cx=O(cx)
end
return count
end
function G.ice_may_freeze()
if G.iceGrace>0 then return false end
local run=G.iceRun
if run~=nil and G.iceClock-run.since>=G.ICE_LIMIT.most then
return false
end
return true
end
function G.ice_freeze(m)
if m==nil or not G.ice_may_freeze()then return false end
if not G.freeze(m,G.ICE_HOLD)then return false end
if G.iceRun==nil then G.iceRun={since=G.iceClock}end
local left=G.ICE_LIMIT.most-(G.iceClock-G.iceRun.since)
if(m.freeze or 0)>left then m.freeze=math.max(left,1)end
return true
end
function G.ice_limits(m)
if m==nil then return false end
G.iceClock=G.iceClock+1
if G.iceGrace>0 then G.iceGrace=G.iceGrace-1 end
local run=G.iceRun
if run==nil then return false end
local eI=m.controller~=nil and m.controller.buttonPressed or 0
if(m.freeze or 0)>0 and(OF.util.has_flag(eI,A_BUTTON)
or OF.util.has_flag(eI,B_BUTTON))then
m.freeze=math.max((m.freeze or 0)-G.ICE_LIMIT.mash,0)
end
local left=G.ICE_LIMIT.most-(G.iceClock-run.since)
if left<=0 then m.freeze=0 end
if(m.freeze or 0)<=0 then
G.iceRun=nil
G.iceGrace=G.ICE_LIMIT.grace
return true
end
return false
end
local function gw(m,eb)
local yaw=(m.faceAngle~=nil and tonumber(m.faceAngle.y))or 0
return m.pos.x+sins(yaw)*eb,m.pos.z+coss(yaw)*eb
end
local aV={}
function G.ball_look(kind)
if kind==nil then return nil,G.BALL_SCALE end
if kind.geo~=nil then
local id=aV[kind.geo]
if id==nil then
id=false
if OF.util.optional("mod_file_exists",false,"actors/"..kind.geo..".bin")then
local found=OF.util.optional("smlua_model_util_get_id",nil,kind.geo)
if type(found)=="number"and found~=E_MODEL_ERROR_MODEL then id=found end
end
aV[kind.geo]=id
end
if id then return id,kind.geoScale or 1 end
end
return _G[kind.model],kind.scale or G.BALL_SCALE
end
function G.forget_ball_looks()aV={}end
function G.resolve_looks_now()
local asked={}
local keys={}
for key in pairs(G.BALLS)do keys[#keys+1]=key end
table.sort(keys)
for _,key in ipairs(keys)do
local kind=G.BALLS[key]
if kind.geo~=nil and aV[kind.geo]==nil then
asked[#asked+1]=kind.geo
local id=false
if type(mod_file_exists)=="function"
and type(smlua_model_util_get_id)=="function"then
local ib,have=pcall(mod_file_exists,"actors/"..kind.geo..".bin")
if ib and have==true then
local ok,found=pcall(smlua_model_util_get_id,kind.geo)
if ok and type(found)=="number"and found~=E_MODEL_ERROR_MODEL then
id=found
end
end
end
if id then aV[kind.geo]=id end
end
end
return asked
end
G.LOOKS_ASKED_AT_LOAD=G.resolve_looks_now()
G.BALL_FRAME="oHealth"
G.BALL_PULL=2.0
function G.ball_frame(ic)
local f=math.tointeger(tonumber(ic~=nil and ic[G.BALL_FRAME]or 0)or 0)or 0
if f<1 or f>5 or OF.util.on_planet()then return 0 end
return f
end
function G.shape_ball(cy,kind)
if cy==nil or kind==nil then return end
cy.oGravity=G.BALL_GRAVITY
cy.oBounciness=G.BALL_BOUNCE
if kind.opacity~=nil then cy.oOpacity=kind.opacity end
local _,size=G.ball_look(kind)
local ie=cy.header~=nil and cy.header.gfx or nil
if ie==nil or ie.scale==nil or ie.scale.x~=size then
aU(cy,size)
end
end
G.HAMMER_GRAVITY=3.5
G.HAMMER_LIFE=60
G.HAMMER_REACH=14
G.HAMMER_STICK=16
G.HAMMER_FLAG=ACTIVE_FLAG_FAR_AWAY or 2
G.HAMMER_SPIN=0x1800
G.HAMMER_FACE=0x4000
function G.fly_hammer(ab)
if ab==nil then return false end
local jb=G.HAMMER_FLAG
if not OF.util.has_flag(ab.activeFlags or 0,jb)then
ab.activeFlags=OF.util.add_flag(ab.activeFlags,jb)
end
if(tonumber(ab.oTimer)or 0)>G.HAMMER_LIFE then
OF.util.optional("obj_mark_for_deletion",nil,ab)
return false
end
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"fly_step")then
if not OF.gravplanet.fly_step(ab,G.HAMMER_GRAVITY,nil,0)then
OF.util.optional("obj_mark_for_deletion",nil,ab)
return false
end
ab.oFaceAngleRoll=((tonumber(ab.oFaceAngleRoll)or 0)+G.HAMMER_SPIN)%0x10000
return true
end
local yaw=tonumber(ab.oMoveAngleYaw)or 0
local speed=tonumber(ab.oForwardVel)or 0
ab.oPosX=(ab.oPosX or 0)+sins(yaw)*speed
ab.oPosZ=(ab.oPosZ or 0)+coss(yaw)*speed
ab.oPosY=(ab.oPosY or 0)+(tonumber(ab.oVelY)or 0)
ab.oVelY=(tonumber(ab.oVelY)or 0)-G.HAMMER_GRAVITY
local jc=ab.header~=nil and ab.header.gfx or nil
local ec=jc~=nil and jc.node or nil
local ig=GRAPH_RENDER_BILLBOARD or 4
if ec~=nil and type(ec.flags)=="number"and OF.util.has_flag(ec.flags,ig)then
ec.flags=ec.flags-ig
end
ab.oFaceAngleRoll=((tonumber(ab.oFaceAngleRoll)or 0)+G.HAMMER_SPIN)%0x10000
return true
end
function G.owns(o)
if o==nil or OF.util.binding("obj_has_behavior_id")==nil then return false end
if OF.util.asks(OF.kit,"owns")and OF.kit.owns(o)then return true end
local tool=OF.gadgets~=nil and OF.gadgets.BEHAVIOUR or nil
if type(tool)=="number"and obj_has_behavior_id(o,tool)~=0 then return true end
local by=tonumber(o.oBehParams)or 0
if by<=0 then return false end
local mark=tonumber(o.oBehParams2ndByte)or 0
local ih=_G[G.BALL_BEHAVIOUR]
if type(ih)=="number"and obj_has_behavior_id(o,ih)~=0 then
return G.BALLS[mark]~=nil
end
local gZ=_G[G.PEARL_BEHAVIOUR]
if type(gZ)=="number"and obj_has_behavior_id(o,gZ)~=0 then
return mark==G.PEARL_MARK
end
return false
end
function G.throw_sound(kind)
local named=kind~=nil and kind.throwSound~=nil and _G[kind.throwSound]or nil
if type(named)=="number"then return named end
local ii=_G[G.MEGA_SOUND.shot]
if type(ii)=="number"then return ii end
return SOUND_GENERAL_FLAME_OUT
end
function G.fire_ball(m,which)
local kind=G.BALLS[which]
if kind==nil or not kind.arc or not OF.util.asks(OF.throws,"start")then
return G.throw_ball(m,which)
end
if OF.util.asks(OF.kit,"throw_footing")and not OF.kit.throw_footing(m)then
return false
end
local mine=(J(0)or 0)
if kind.most~=nil and G.ice_alive(mine,which)>=kind.most then
return false
end
return OF.throws.start(m,"hammer","hammer",function(at)
return G.throw_ball(m,which,at)
end)==true
end
function G.throw_ball(m,which,at)
if m==nil or m.pos==nil then return false end
local kind=G.BALLS[which]
if kind==nil then return false end
if spawn_sync_object==nil then return false end
local bhv,model=_G[G.BALL_BEHAVIOUR],(G.ball_look(kind))
if type(bhv)~="number"or type(model)~="number"then return false end
local mine=(J(0)or 0)
if kind.hurts=="hold"
and G.ice_alive(mine,which,G.ICE_LIMIT.young)>=G.ICE_LIMIT.alive then
return false
end
if kind.most~=nil and G.ice_alive(mine,which)>=kind.most then
return false
end
local x,z=gw(m,G.BALL_AHEAD)
local y=m.pos.y+G.BALL_LIFT
x,y,z=OF.util.lean_point(m.playerIndex or 0,x,y,z)
if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
local yaw=(m.faceAngle~=nil and tonumber(m.faceAngle.y))or 0
local ij=OF.slots.spawn_lobby(bhv,model,x,y,z,
function(o)
o.oIntangibleTimer=-1
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
if kind.arc then
o.oFaceAngleYaw=(yaw+G.HAMMER_FACE)%0x10000
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
end
o.oAction=1
o.oPrevAction=1
o.oTimer=1
o.oVelY=kind.hop or G.BALL_HOP
o.oForwardVel=kind.speed or G.BALL_SPEED
if kind.arc and(tonumber(m.intendedMag)or 0)>G.HAMMER_STICK then
o.oForwardVel=o.oForwardVel+G.HAMMER_REACH
end
o.oBehParams=mine+1
o.oBehParams2ndByte=which
o[G.BALL_FRAME]=OF.util.thrower_frame(m.playerIndex or 0)
G.shape_ball(o,kind)
end)
if ij~=nil then
if kind.throwSound==nil then
G.mega_sound("shot")
else
OF.sounds.play(G.throw_sound(kind))
end
end
return ij~=nil
end
G.HOLDS={
ice={frames=90,shell="ice"},
sleep={frames=120,shell="cloud"},
bubble={frames=75,shell="bubble",rise=4},
stun={frames=45,shell="sparkle"},
}
G.ICE_BLOCK_GEO="of_ice_block_geo"
G.ICE_BLOCK_UNIT=100
G.HOLD_MAX=24
G.held=G.held or{}
local aY,bK=false,nil
function G.ice_model()
if aY then return bK end
aY=true
if not OF.util.optional("mod_file_exists",false,
"actors/"..G.ICE_BLOCK_GEO..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,G.ICE_BLOCK_GEO)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
bK=id
return bK
end
function G.forget_ice_model()aY,bK=false,nil end
function G.flowers_stand_down()
return not OF.groups.free_here()
end
local function ed(o)
return o.behavior
end
local function bZ(o)
for index,jd in ipairs(G.held)do
if jd.o==o then return index,jd end
end
return nil
end
local function dB(kind,x,y,z,width,height)
if spawn_non_sync_object==nil or type(id_bhvStaticObject)~="number"then
return nil
end
local model,sx,sy,sz,dl
if kind=="ice"then
model=G.ice_model()
sx=width/G.ICE_BLOCK_UNIT
sz=sx
sy=height/G.ICE_BLOCK_UNIT
elseif kind=="bubble"then
model=E_MODEL_BUBBLE
sx=math.max(width,height)/100
sy,sz=sx,sx
y=y+height*0.5
elseif kind=="sparkle"then
model=E_MODEL_SPARKLES
sx,sy,sz=1.4,1.4,1.4
y=y+height+20
elseif kind=="cloud"then
model=E_MODEL_MIST
sx,sy,sz=1.6,1.6,1.6
y=y+height+30
dl=200
end
if type(model)~="number"then return nil end
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)
bN(o,sx,sy,sz)
if dl~=nil then o.oOpacity=dl end
if kind=="cloud"or kind=="sparkle"then
cc(o)
end
end)
end
G.ICE_SIZE={
[CT_MARIO or 0]={118,196},[CT_LUIGI or 1]={118,220},
[CT_TOAD or 2]={130,178},[CT_WALUIGI or 3]={118,236},
[CT_WARIO or 4]={146,198},
}
G.ICE_POP={0.55,0.85,1.04,1.08,1.05,1.02,1.0}
G.ICE_SHARDS=8
G.ICE_SHARDS_MOST=48
G.ICE_SHARD_LIFE=26
G.ICE_SHARD_FALL=2.4
G.iceShards=G.iceShards or{}
function G.ice_size_for(index)
local jJ=gNetworkPlayers~=nil and gNetworkPlayers[index or 0]or nil
local ks=jJ~=nil and(tonumber(jJ.overrideModelIndex)or tonumber(jJ.modelIndex))or nil
local size=G.ICE_SIZE[ks or 0]or G.ICE_SIZE[CT_MARIO or 0]
local r=OF.util.asks(OF.charselect,"size_ratio")and OF.charselect.size_ratio(index or 0)or 1
if r==1 or type(size)~="table"then return size end
local out={}
for k,v in pairs(size)do out[k]=type(v)=="number"and v*r or v end
return out
end
function G.ice_light(m,on)
local cz=m~=nil and m.marioBodyState or nil
if cz==nil then return false end
local light,dN=G.ICE_LIGHT,G.ICE_SHADE
if not on then light,dN={255,255,255},{127,127,127}end
cz.lightR,cz.lightG,cz.lightB=light[1],light[2],light[3]
cz.shadeR,cz.shadeG,cz.shadeB=dN[1],dN[2],dN[3]
return true
end
function G.ice_block(bx,x,y,z,width,height)
if bx==nil then return nil end
if bx.shell==nil and not bx.noShell then
bx.shell=dB("ice",x,y,z,width,height)
bx.age=0
if bx.shell==nil then bx.noShell=true end
end
bx.age=(bx.age or 0)+1
local o=bx.shell
if o==nil or not OF.util.owns(o)then return nil end
local k=G.ICE_POP[math.min(bx.age,#G.ICE_POP)]
local gx=G.ICE_BLOCK_UNIT
bN(o,width/gx*k,height/gx*k,width/gx*k)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
bx.w,bx.h=width,height
return o
end
function G.ice_pop_at(kf)
return G.ICE_POP[math.max(1,math.min(kf or 1,#G.ICE_POP))]
end
function G.ice_break(eJ,hl,i_)
if eJ==nil then return false end
local o=eJ.shell
eJ.shell=nil
if o==nil or not OF.util.owns(o)then return false end
if hl then
local x,y,z=o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0
if not i_ then
if OF.util.asks(OF.sounds,"play_from")then
OF.sounds.play_from(o,SOUND_GENERAL_BREAK_BOX)
else
OF.sounds.play(SOUND_GENERAL_BREAK_BOX)
end
end
G.ice_shatter(x,y,z,eJ.w or 110,eJ.h or 190,eJ.rep)
end
OF.util.optional("obj_mark_for_deletion",nil,o)
return true
end
function G.ice_shatter(x,y,z,width,height,ee)
local model=G.ice_model()
if ee~=nil and(ee==0 or OF.util.on_planet()or not OF.gravaxes.valid(ee))then ee=nil end
local made=0
if type(id_bhvSparkleSpawn)=="number"and OF.util.asks(OF.slots,"spawn_non_sync")then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE,
x,y+height*0.45,z)
end
if type(model)~="number"or type(id_bhvStaticObject)~="number"
or not OF.util.asks(OF.slots,"spawn_non_sync")then
return made
end
local n=G.ICE_SHARDS
for i=1,n do
if#G.iceShards>=G.ICE_SHARDS_MOST then break end
local a=(i-1)/n*math.pi*2+(i%2)*0.35
local ik=height*(0.25+0.5*((i*37)%10)/10)
local px,py,pz=x+math.sin(a)*width*0.3,y+ik,z+math.cos(a)*width*0.3
if ee~=nil then
local ox,oy,oz=OF.gravaxes.to_world(ee,math.sin(a)*width*0.3,ik,math.cos(a)*width*0.3)
px,py,pz=x+ox,y+oy,z+oz
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,px,py,pz)
if o~=nil then
local size=width*(0.12+0.06*((i*53)%4)/3)/G.ICE_BLOCK_UNIT
local speed=7+(i*29)%6
table.insert(G.iceShards,{
o=o,age=0,size=size,
x=px,y=py,z=pz,
vx=math.sin(a)*speed,vz=math.cos(a)*speed,vy=10+(i*13)%8,
spin=0x0900+((i*0x0700)%0x0C00),turn=(i*0x2345)%0x10000,rep=ee,
})
made=made+1
end
end
return made
end
function G.ice_shard_turned(s)
local M=OF.gravaxes
local lx,ly,lz=M.to_local(s.rep,s.x,s.y,s.z)
lx,ly,lz=lx+s.vx,ly+s.vy,lz+s.vz
local kt=OF.gravplayer
if kt~=nil and type(kt.ground_under)=="function"then
local wx,wy,wz=M.to_world(s.rep,lx,ly,lz)
local ku,_,_,_,h=kt.ground_under(s.rep,wx,wy,wz,40,200)
if ku~=nil and h~=nil and ly<h then
ly=h
s.vy=-s.vy*0.3
s.vx,s.vz=s.vx*0.6,s.vz*0.6
end
end
s.x,s.y,s.z=M.to_world(s.rep,lx,ly,lz)
end
function G.ice_shards_step()
local list=G.iceShards
local i=#list
while i>=1 do
local s=list[i]
s.age=s.age+1
local o=s.o
if s.age>G.ICE_SHARD_LIFE or o==nil or not OF.util.owns(o)then
if o~=nil and OF.util.owns(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
table.remove(list,i)
else
s.vy=s.vy-G.ICE_SHARD_FALL
if s.rep~=nil then
G.ice_shard_turned(s)
else
s.x,s.y,s.z=s.x+s.vx,s.y+s.vy,s.z+s.vz
local floor=a1(s.x,s.y+40,s.z)
if type(floor)=="number"and floor>-10000 and s.y<floor then
s.y=floor
s.vy=-s.vy*0.3
s.vx,s.vz=s.vx*0.6,s.vz*0.6
end
end
s.turn=(s.turn+s.spin)%0x10000
local k=s.size*(1-(s.age/G.ICE_SHARD_LIFE)^2)
o.oPosX,o.oPosY,o.oPosZ=s.x,s.y,s.z
o.oFaceAngleYaw,o.oFaceAnglePitch=s.turn,(s.turn*2)%0x10000
aU(o,math.max(k,0.01))
end
i=i-1
end
return#list
end
local function e6(g_)
if g_.shell~=nil and OF.util.owns(g_.shell)then
OF.util.optional("obj_mark_for_deletion",nil,g_.shell)
end
g_.shell=nil
end
local function release(index)
local b_=G.held[index]
if b_==nil then return end
table.remove(G.held,index)
if b_.kind=="ice"then
b_.rep=OF.forge~=nil and OF.forge.thingGrav~=nil and b_.o~=nil and OF.forge.thingGrav[b_.o]or nil
G.ice_break(b_,b_.o~=nil)
else
e6(b_)
end
local o=b_.o
if o~=nil and o.activeFlags~=0 and ed(o)==b_.bhv then
o.oIntangibleTimer=b_.intangible
end
end
function G.hold_enemy(o,kind)
local fS=G.HOLDS[kind or""]
if o==nil or fS==nil or o.activeFlags==0 then return nil end
if(tonumber(o.oHeldState)or 0)~=0 then return nil end
local _,aH=bZ(o)
if aH~=nil then
if aH.kind==kind then aH.left=fS.frames end
return aH
end
if#G.held>=G.HOLD_MAX then return nil end
local je=o.header~=nil and o.header.gfx or nil
local il=je~=nil and je.animInfo or nil
local fT=math.max(tonumber(o.hitboxRadius)or 0,40)
local height=math.max(tonumber(o.hitboxHeight)or 0,60)
local ef=(o.oPosY or 0)-(tonumber(o.hitboxDownOffset)or 0)
local i0=gNetworkPlayers[0]
aH={
o=o,kind=kind,bhv=ed(o),left=fS.frames,
level=i0~=nil and i0.currLevelNum or nil,
area=i0~=nil and i0.currAreaIndex or nil,
x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0,
feet=ef,
frame=il~=nil and il.animFrame or nil,
intangible=tonumber(o.oIntangibleTimer)or 0,
}
if fS.shell=="ice"then
aH.w,aH.h=fT*2.4,height*1.2
G.ice_block(aH,aH.x,ef,aH.z,aH.w,aH.h)
else
aH.shell=dB(fS.shell,aH.x,ef,aH.z,fT*2.4,height*1.2)
end
aH.shellLift=aH.shell~=nil and((aH.shell.oPosY or ef)-ef)or 0
table.insert(G.held,aH)
if kind=="ice"then OF.sounds.play(SOUND_OBJ_SNOW_SAND1)
elseif kind=="bubble"then OF.sounds.play(SOUND_OBJ_DIVING_IN_WATER or SOUND_GENERAL_BUBBLES)
end
return aH
end
function G.let_go(o)
local index=bZ(o)
if index==nil then return false end
release(index)
return true
end
function G.held_kind(o)
local _,jf=bZ(o)
return jf~=nil and jf.kind or nil
end
function G.holds_update()
local fU=G.flowers_stand_down()
local i1=gNetworkPlayers[0]
local level=i1~=nil and i1.currLevelNum or nil
local area=i1~=nil and i1.currAreaIndex or nil
local index=#G.held
while index>=1 do
local U=G.held[index]
local o=U.o
if fU or o==nil or o.activeFlags==0 or ed(o)~=U.bhv
or U.level~=level or U.area~=area then
if U.level~=level or U.area~=area then U.o=nil end
release(index)
else
U.left=U.left-1
if U.left<=0 then
release(index)
else
local im=G.HOLDS[U.kind]or{}
if im.rise~=nil then
U.y=U.y+im.rise
U.feet=U.feet+im.rise
end
o.oPosX,o.oPosY,o.oPosZ=U.x,U.y,U.z
o.oVelX,o.oVelY,o.oVelZ=0,0,0
o.oForwardVel=0
o.oIntangibleTimer=2
local eg=o.header~=nil and o.header.gfx or nil
if eg~=nil then
if eg.pos~=nil then
eg.pos.x,eg.pos.y,eg.pos.z=U.x,U.y,U.z
end
if U.frame~=nil and eg.animInfo~=nil then
eg.animInfo.animFrame=U.frame
end
end
local shell=U.shell
if U.kind=="ice"then
G.ice_block(U,U.x,U.feet,U.z,U.w or 110,U.h or 190)
elseif shell~=nil and OF.util.owns(shell)then
shell.oPosX,shell.oPosZ=U.x,U.z
shell.oPosY=U.feet+(U.shellLift or 0)
end
end
end
index=index-1
end
return nil
end
G.ICE_SEEN=30
G.ICE_LIGHT={150,205,255}
G.ICE_SHADE={50,95,160}
local aZ,a_=255,127
G.iced=G.iced or{}
function G.saw_ice(index,frames)
if index==nil then return end
local io=G.iced[index]or{}
io.seen=math.max(io.seen or 0,frames or G.ICE_SEEN)
G.iced[index]=io
end
G.ICE_PACKET="iced"
G.ICE_SAID_SEEN=60
G.ICE_SAY_EVERY=60
local aW=nil
function G.ice_me()
G.saw_ice(0,G.ICE_SAID_SEEN)
local now=a9()or 0
if aW~=nil and now-aW<G.ICE_SAY_EVERY
and now>=aW then
return false
end
aW=now
local me=J(0)
if OF.util.is_host()then
return OF.util.tell_all({ofp=G.ICE_PACKET,who=me})
end
return OF.util.send_to_host({ofp=G.ICE_PACKET})
end
function G.forget_ice_said()aW=nil end
function G.ice_heard(data)
if OF.util.is_host()then
local kg,who=G.host_hears(data)
if kg==nil then return false end
G.saw_ice(kg,G.ICE_SAID_SEEN)
OF.util.tell_all({ofp=G.ICE_PACKET,who=who})
return true
end
if not OF.util.from_host_effect(data)then return false end
local jK=OF.util.local_from_global(tonumber(data.who))
if jK==nil or jK==0 then return false end
G.saw_ice(jK,G.ICE_SAID_SEEN)
return true
end
local function c_(m,light,e7)
local cA=m.marioBodyState
if cA==nil then return end
cA.lightR,cA.lightG,cA.lightB=light[1],light[2],light[3]
cA.shadeR,cA.shadeG,cA.shadeB=e7[1],e7[2],e7[3]
end
local function dC(index,m,hm)
local g0=G.iced[index]
if g0==nil then return end
G.iced[index]=nil
g0.rep=m~=nil and OF.util.thrower_frame(m.playerIndex or 0)or nil
G.ice_break(g0,hm==true)
if g0.on and m~=nil then
local jg=OF.util.asks(OF.modifiers,"light_for")and OF.modifiers.light_for(m)
if jg==nil or jg==false then
c_(m,{aZ,aZ,aZ},
{a_,a_,a_})
end
end
end
function G.ice_look(m)
if m==nil then return false end
local index=m.playerIndex
local cn=G.iced[index]
if cn==nil then return false end
local fV=(tonumber(m.freeze)or 0)>0
local fW=not OF.groups.affects(index)
if fW then
dC(index,m,false)
return false
end
if not cn.on then
cn.seen=(cn.seen or 0)-1
if not fV then
if cn.seen<=0 then G.iced[index]=nil end
return false
end
cn.on=true
local ip=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
cn.frame=ip~=nil and ip.animFrame or nil
elseif not fV then
dC(index,m,true)
return false
end
c_(m,G.ICE_LIGHT,G.ICE_SHADE)
local iq=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if iq~=nil and cn.frame~=nil then iq.animFrame=cn.frame end
local size=G.ice_size_for(index)
G.ice_block(cn,m.pos.x,m.pos.y,m.pos.z,size[1],size[2])
return true
end
G.CARRY_PACKET="icecarry"
G.CARRY_REACH=170
G.CARRY_MAX=600
G.CARRY_SPEED=16
G.CARRY_HEIGHT=0.58
G.lifted=G.lifted or{}
G.flight=G.flight or nil
local ax=0
local function X(i)
local kh=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
return kh~=nil and kh.globalIndex or nil
end
function G.carry_of_target(ev)
for hn,jh in pairs(G.lifted)do
if jh.t==ev then return hn,jh end
end
return nil
end
local function bq(s,b7,t,y)
if s=="lift"then
G.lifted[b7]={t=t,at=ax}
elseif s=="drop"then
G.lifted[b7]=nil
elseif s=="throw"then
local ji=G.lifted[b7]
G.lifted[b7]=nil
local mine=X(0)
if ji~=nil and mine~=nil and ji.t==mine then
local yaw=tonumber(y)or 0
local a=yaw*math.pi/0x8000
G.flight={vx=math.sin(a)*26,vz=math.cos(a)*26,vy=22,age=0}
end
end
end
function G.carry_say(s,t,y)
local me=X(0)
if me==nil then return false end
bq(s,me,t,y)
local data={ofp=G.CARRY_PACKET,s=s,t=t,y=y}
if OF.util.is_host()then
data.who=me
return OF.util.tell_all(data)
end
return OF.util.send_to_host(data)
end
function G.carry_heard(data)
local s=data.s
if s~="lift"and s~="drop"and s~="throw"then return false end
if OF.util.is_host()then
local kv,who=G.host_hears(data)
if kv==nil then return false end
bq(s,who,tonumber(data.t),data.y)
OF.util.tell_all({ofp=G.CARRY_PACKET,s=s,t=data.t,y=data.y,who=who})
return true
end
if not OF.util.from_host_effect(data)then return false end
local who=tonumber(data.who)
if who==nil or who==X(0)then return false end
bq(s,who,tonumber(data.t),data.y)
return true
end
local function dH(m)
local best,ki=nil,G.CARRY_REACH
for i=1,(MAX_PLAYERS or 16)-1 do
local jj=G.iced[i]
local o=gMarioStates[i]
local jL=gNetworkPlayers[i]
if jj~=nil and jj.on and o~=nil and jL~=nil and jL.connected and(tonumber(o.freeze)or 0)>0
and OF.groups.affects(i)and G.carry_of_target(jL.globalIndex)==nil then
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<ki and math.abs(o.pos.y-m.pos.y)<120 then best,ki=i,d end
end
end
return best
end
function G.carry_input(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return end
ax=ax+1
local me=X(0)
if me==nil then return end
local fX=G.lifted[me]
local eK=(m.controller.buttonPressed or 0)&(B_BUTTON or 0x4000)~=0
and not G.b_refused()
if fX~=nil then
local kj=OF.util.local_from_global(fX.t)
local tm=kj~=nil and gMarioStates[kj]or nil
local group=(OF.act.of(m)or 0)&(ACT_GROUP_MASK or 0x1C0)
local jM=tm==nil or(tonumber(tm.freeze)or 0)<=0
or ax-fX.at>G.CARRY_MAX or(m.hurtCounter or 0)>0 or(m.health or 0x880)<0x100
or group==(ACT_GROUP_CUTSCENE or 0x100)or group==(ACT_GROUP_SUBMERGED or 0xC0)
if jM then
G.carry_say("drop",fX.t,0)
return
end
if eK then
m.controller.buttonPressed=m.controller.buttonPressed&~(B_BUTTON or 0x4000)
G.carry_say("throw",fX.t,m.faceAngle.y)
return
end
if m.forwardVel>G.CARRY_SPEED then m.forwardVel=G.CARRY_SPEED end
return
end
if not eK then return end
local a=OF.act.of(m)or 0
if a~=(ACT_IDLE or 0x0C400201)and a~=(ACT_WALKING or 0x04000440)and a~=(ACT_PANTING or 0x0C400205)then
return
end
local i=dH(m)
if i==nil then return end
m.controller.buttonPressed=m.controller.buttonPressed&~(B_BUTTON or 0x4000)
G.carry_say("lift",X(i),0)
end
function G.carry_target(m)
if m==nil or m.playerIndex~=0 then return end
local me=X(0)
local fl=G.flight
if fl~=nil then
fl.age=fl.age+1
m.freeze=math.max(m.freeze or 0,6)
fl.vy=fl.vy-3.2
m.pos.x,m.pos.y,m.pos.z=m.pos.x+fl.vx,m.pos.y+fl.vy,m.pos.z+fl.vz
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
local floor=a1(m.pos.x,m.pos.y+80,m.pos.z)
if(type(floor)=="number"and floor>-10000 and m.pos.y<=floor+4 and fl.vy<0)or fl.age>50 then
if type(floor)=="number"and floor>-10000 and m.pos.y<floor then m.pos.y=floor end
G.flight=nil
m.freeze=0
G.end_them(m,"standing")
end
return
end
local dm,kA=G.carry_of_target(me)
if dm==nil then return end
local i2=OF.util.local_from_global(dm)
local c=i2~=nil and gMarioStates[i2]or nil
if c==nil or i2==0 or(tonumber(m.freeze)or 0)<=0 then
G.lifted[dm]=nil
return
end
local size=G.ice_size_for(i2)
m.freeze=math.max(m.freeze,6)
m.pos.x,m.pos.z=c.pos.x,c.pos.z
m.pos.y=c.pos.y+size[2]*G.CARRY_HEIGHT
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=c.faceAngle.y
end
function G.carry_look(m)
if m==nil then return end
local kk=gNetworkPlayers[m.playerIndex or 0]
local kl=kk~=nil and G.lifted[kk.globalIndex]or nil
if kl==nil then return end
local A=OF.anim
if A==nil or not OF.util.asks(A,"mode_wear")then return end
local moving=(m.forwardVel or 0)>2 and(OF.act.of(m)or 0)~=(ACT_IDLE or 0x0C400201)
if moving then
A.mode_wear(m,"of_ice_carry",(ax+(m.playerIndex or 0)*3)%20)
else
A.mode_wear(m,"of_ice_carry_idle",(ax+(m.playerIndex or 0)*7)%40)
end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.carry_input,{group="FREE",lend="of_powerups.lua"})
G.PEARL_BEHAVIOUR="id_bhvBetaHoldableObject"
G.PEARL_MODEL="E_MODEL_METALLIC_BALL"
G.PEARL_GEO="of_pearl_geo"
G.PEARL_WISP_GEO="of_pearl_wisp_geo"
local aL={}
function G.prop_model(geo)
if aL[geo]~=nil then return aL[geo]or nil end
aL[geo]=false
if not OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
aL[geo]=id
return id
end
function G.forget_prop_models()aL={}end
function G.pearl_model()
return G.prop_model(G.PEARL_GEO)or _G[G.PEARL_MODEL]
end
G.PEARL_SCALE=0.5
G.PEARL_MARK=10
G.PEARL_LIFT=40
G.PEARL_SPEED_MIN=40
G.PEARL_SPEED_MAX=170
G.PEARL_LOFT_MIN=20
G.PEARL_LOFT_MAX=35
G.PEARL_CHARGE_FULL=60
G.PEARL_THROW_BUTTON=B_BUTTON
local b0=0x80000588
local c0=0x100
G.PEARL_WATCH=600
local b1=0
local fY=1
local ew=2
local eh=3
G.pearl=G.pearl or nil
G.pearlArmed=G.pearlArmed or false
G.PEARL_CHORD_HOLD=Z_TRIG
G.PEARL_CHORD_PRESS=R_JPAD
local function c1(button)
if not OF.util.asks(OF.input,"OPEN_BUTTONS")then return nil end
for _,entry in ipairs(OF.input.OPEN_BUTTONS)do
if entry.button==button then return entry.name end
end
return nil
end
local function cB(button)
if button==nil then return nil end
if OF.util.asks(OF.input,"opener")and OF.input.opener()==button then
return"the menu"
end
if OF.util.asks(OF.input,"wheel_button")
and OF.input.wheel_button()==button then
return"the emote wheel"
end
return nil
end
function G.pearl_chord_button()
local want=G.PEARL_CHORD_PRESS
local taken=cB(want)
if taken==nil then return want,c1(want)end
return nil,nil,taken
end
local function ei(eM,ho)
if eM==nil then return false end
return eM<0 and ho>=0
end
local function c2(fZ,f_)
if fZ==nil or f_==nil then return false end
local c3=math.abs(f_-fZ)
if c3>0x8000 then c3=0x10000-c3 end
return c3>c0
end
local function bz(gy)
local level=cp(tonumber(gy.oPosX)or 0,tonumber(gy.oPosZ)or 0)
if type(level)~="number"then return false end
return level>(tonumber(gy.oPosY)or 0)
end
function G.pearl_owner(m)
if OF.util.asks(OF.gamemodes,"may_leave_level")
and OF.gamemodes.may_leave_level()==false then
return"The round decides where they stand."
end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then
return"The jail is holding them."
end
if not OF.util.can_play(0)then
return"They are not in the game right now."
end
if OF.util.asks(OF.together,"roped_to")
and OF.together.roped_to(0)~=nil then
return"They are on the rope."
end
if OF.util.asks(OF.together,"allows")and OF.together.ROPE~=nil
and OF.together.allows(OF.together.ROPE)then
return"They are on the rope."
end
if OF.util.asks(OF.together,"holding")
and OF.together.holding(0)~=nil then
return"They are carrying somebody."
end
return nil
end
local function cC(e8)
local jN=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if jN==nil or e8.level==nil then return false end
return jN.currLevelNum==e8.level and jN.currAreaIndex==e8.area
end
local function aC(ir)
G.pearl=nil
if ir~=nil then
OF.util.optional("obj_mark_for_deletion",nil,ir)
end
return false
end
local function bL(bn)
G.pearl=nil
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return false end
if not cC(bn)then return false end
local owner=G.pearl_owner(m)
if owner~=nil then
if OF.util.asks(OF.notify,"show")then
OF.notify.show(owner,"bad",4)
end
return false
end
if not OF.util.asks(OF.net,"snap_to")then return false end
if G.pearl_burst~=nil then
G.pearl_burst(m.pos.x,m.pos.y,m.pos.z,false)
G.pearl_burst(bn.x,bn.y,bn.z,true)
end
OF.net.snap_to(bn.x,bn.y,bn.z,nil)
m.peakHeight=bn.y
return true
end
function G.arm_a_pearl(m,g1)
if m==nil or m.pos==nil then return false end
if G.pearlArmed then
G.pearlArmed=false
G.pearl=nil
if not g1 and OF.util.asks(OF.notify,"show")then
OF.notify.show("Teleport ball off","warn",4)
end
return true
end
G.pearlArmed=true
local _,name,taken=G.pearl_chord_button()
if g1 then return true end
if name==nil then
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("@ has the button this needs",
taken or"Something else"),"warn",6)
end
return true
end
if OF.util.asks(OF.notify,"line_note")then
OF.notify.line_note(OF.lang.fill(OF.lang.t("Hold Z and tap @ for a teleport ball"),
name),nil,"give")
end
return true
end
function G.give_a_pearl(m)
if m==nil or m.pos==nil then return false end
if G.pearl~=nil then
return false,"Their pearl is still in play."
end
if m.heldObj~=nil then return false,"Their hands are full."end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
or OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
return false,"They have to be standing."
end
local owner=G.pearl_owner(m)
if owner~=nil then return false,owner end
if spawn_sync_object==nil then return false end
local bhv=_G[G.PEARL_BEHAVIOUR]
local model=G.pearl_model()
if type(bhv)~="number"or type(model)~="number"then
return false,"This build has nothing to put in their hands."
end
local mine=(J(0)or 0)
local i3=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local box=OF.slots.spawn_lobby(bhv,model,
m.pos.x,m.pos.y+G.PEARL_LIFT,m.pos.z,
function(o)
o.oBehParams=mine+1
o.oBehParams2ndByte=G.PEARL_MARK
o.oInteractType=INTERACT_GRABBABLE
local ej=0x0400
if not OF.util.has_flag(tonumber(o.oFlags)or 0,ej)then
o.oFlags=(tonumber(o.oFlags)or 0)+ej
end
aU(o,G.PEARL_SCALE)
end)
if box==nil then return false end
m.usedObj=box
OF.util.optional("mario_grab_used_object",nil,m)
if m.heldObj==nil then
OF.util.optional("obj_mark_for_deletion",nil,box)
return false,"The game would not let them hold it."
end
set_mario_action(m,ACT_PICKING_UP,0)
G.pearl={
left=G.PEARL_WATCH,
thrown=false,sped=false,
x=m.pos.x,y=m.pos.y,z=m.pos.z,
level=i3~=nil and i3.currLevelNum or nil,
area=i3~=nil and i3.currAreaIndex or nil,
}
return true
end
function G.pearl_frame(m,R,aD)
local gz=tonumber(aD.oHeldState)or b1
if gz==fY then
if R.left>0 then return true end
OF.util.optional("mario_drop_held_object",nil,m)
return aC(aD)
end
if gz==ew then
R.thrown=true
return true
end
if gz==eh then return aC(aD)end
if not R.thrown then return aC(aD)end
if not R.sped then
R.sped=true
aD.oForwardVel=R.speed or G.PEARL_SPEED_MIN
aD.oVelY=R.loft or G.PEARL_LOFT_MIN
R.frame=OF.util.on_planet()and 0 or OF.util.thrower_frame(m.playerIndex or 0)
end
if(R.frame or 0)~=0 then return G.pearl_frame_turned(m,R,aD)end
local f0=R.flying==true and G.pearl_roofed(R,aD)
R.flying=true
if not f0 then
R.x=tonumber(aD.oPosX)or R.x
R.y=tonumber(aD.oPosY)or R.y
R.z=tonumber(aD.oPosZ)or R.z
end
local iu=tonumber(aD.oVelY)or 0
local yaw=tonumber(aD.oMoveAngleYaw)
local iv=ei(R.velY,iu)
local km=iv or f0
or c2(R.yaw,yaw)
or bz(aD)
R.velY=iu
R.yaw=yaw
if km or R.left<=0 then
OF.util.optional("obj_mark_for_deletion",nil,aD)
return bL(R)
end
return true
end
G.PEARL_PULL=2.5
function G.pearl_frame_turned(m,ap,ao)
if ap.fyaw==nil then
ap.fyaw=math.floor(tonumber(ao.oMoveAngleYaw)or 0)
ap.ffwd=tonumber(ao.oForwardVel)or 0
ap.fvy=tonumber(ao.oVelY)or 0
end
ao.oMoveAngleYaw,ao.oForwardVel,ao.oVelY=ap.fyaw,ap.ffwd,ap.fvy
local x0,y0,z0=tonumber(ao.oPosX)or 0,tonumber(ao.oPosY)or 0,tonumber(ao.oPosZ)or 0
local st=OF.util.flyState[ao]
if st~=nil then x0,y0,z0=st.x,st.y,st.z end
OF.util.frame_fly(ao,ap.frame,G.PEARL_PULL,nil)
ap.fvy=tonumber(ao.oVelY)or 0
local x,y,z=ao.oPosX,ao.oPosY,ao.oPosZ
local iw=aj(x0,y0,z0,x-x0,y-y0,z-z0)
local at=iw~=nil and iw.surface~=nil and iw.hitPos or nil
if at~=nil then x,y,z=at.x,at.y,at.z end
ap.x,ap.y,ap.z=x,y,z
if at~=nil or bz(ao)or(ap.left or 0)<=0 then
OF.util.flyState[ao]=nil
OF.util.optional("obj_mark_for_deletion",nil,ao)
return bL(ap)
end
return true
end
function G.pearl_roofed(aS,ek)
if aS==nil or ek==nil or aS.x==nil or aS.y==nil then return false end
if not((tonumber(ek.oVelY)or 0)>0)then return false end
local x,y,z=tonumber(ek.oPosX),tonumber(ek.oPosY),tonumber(ek.oPosZ)
if x==nil or y==nil or z==nil or not(y>aS.y)then return false end
local jk=aj(aS.x,aS.y,aS.z,x-aS.x,y-aS.y,z-aS.z)
local eN=jk~=nil and jk.surface or nil
local normal=eN~=nil and eN.normal or nil
return normal~=nil and(tonumber(normal.y)or 0)<-0.01
end
function G.pearl_update(m)
local b8=G.pearl
if b8==nil then return false end
if m==nil or m.pos==nil then return false end
local bhv=_G[G.PEARL_BEHAVIOUR]
if type(bhv)~="number"then
G.pearl=nil
return false
end
local mine=J(0)
b8.left=b8.left-1
local cD=N(bhv)
local gA=0
while cD~=nil and gA<64 do
gA=gA+1
if(tonumber(cD.oBehParams2ndByte)or 0)==G.PEARL_MARK
and mine~=nil
and(tonumber(cD.oBehParams)or 0)-1==mine
and cD.activeFlags~=0 then
return G.pearl_frame(m,b8,cD)
end
cD=O(cD)
end
G.pearl=nil
if not b8.thrown then return false end
return bL(b8)
end
function G.pearl_chord(m)
if m==nil or m.playerIndex~=0 then return false end
if not G.pearlArmed then return false end
if not OF.util.asks(OF.input,"pressed")then return false end
if OF.util.menu_has_screen()then return false end
local button=G.pearl_chord_button()
if button==nil then return false end
OF.input.poll(m)
if not OF.input.pressed(button)then return false end
if not OF.input.held(G.PEARL_CHORD_HOLD)then return false end
if OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(button)then return false end
local jO,why=G.give_a_pearl(m)
if jO then
OF.input.take(m,button)
return true
end
if why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"warn",4)
end
return false
end
local function dI(m)
if m==nil or m.heldObj==nil then return false end
return(tonumber(m.heldObj.oBehParams2ndByte)or 0)==G.PEARL_MARK
end
function G.pearl_charge_share()
local e9=G.pearl
if e9==nil or e9.charge==nil then return nil end
local full=G.PEARL_CHARGE_FULL
if type(full)~="number"or full<=0 then return nil end
return OF.util.clamp(e9.charge/full,0,1)
end
function G.pearl_throw_for(share)
share=OF.util.clamp(tonumber(share)or 0,0,1)
local speed=G.PEARL_SPEED_MIN
+(G.PEARL_SPEED_MAX-G.PEARL_SPEED_MIN)*share
local jP=G.PEARL_LOFT_MIN
+(G.PEARL_LOFT_MAX-G.PEARL_LOFT_MIN)*share
return speed,jP
end
G.PEARL_ARC_DEAD=0x0220
G.PEARL_ARC_MOST=0x2AAA
G.PEARL_VY_MOST=75+2.5
local function cE(i4)return i4*math.pi/0x8000 end
G.PEARL_REST_PITCH=0x05B0
function G.pearl_rest_pitch()
local lakitu=gLakituState
local mode=lakitu~=nil and tonumber(lakitu.mode)or nil
if OF.util.optional("camera_config_is_free_cam_enabled",false)==true then return 0 end
if mode~=nil and mode==(CAMERA_MODE_NEWCAM or 0x12)then return 0 end
if mode~=nil and mode==(CAMERA_MODE_C_UP or 0x06)then return 0 end
if gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then return 0 end
return-cE(G.PEARL_REST_PITCH)
end
function G.pearl_look_up()
if not OF.util.asks(OF.util,"view_axis")then return 0 end
local kw,_,_,dx,dy,dz=OF.util.view_axis()
if kw==nil or dx==nil then return 0 end
local jQ=math.sqrt(dx*dx+dz*dz)
local up=math.atan(dy,jQ)-G.pearl_rest_pitch()
-cE(G.PEARL_ARC_DEAD)
if not(up>0)then return 0 end
return up
end
function G.pearl_arc(speed,fa,up)
up=tonumber(up)or 0
if not(up>0)then return speed,fa end
local g2=math.sqrt(speed*speed+fa*fa)
local g3=math.min(math.atan(fa,speed)+up,cE(G.PEARL_ARC_MOST))
local forward,climb=g2*math.cos(g3),g2*math.sin(g3)
if climb>G.PEARL_VY_MOST then climb=G.PEARL_VY_MOST end
return forward,climb
end
function G.pearl_charge_step(m)
local a7=G.pearl
if a7==nil then return false end
if m==nil or m.playerIndex~=0 then return false end
if not OF.util.asks(OF.input,"held")then return false end
if a7.speed~=nil then return false end
local button=G.PEARL_THROW_BUTTON
if button==nil then return false end
if not dI(m)
or OF.util.menu_has_screen()
or G.b_refused()
or(OF.util.asks(OF.input,"blocked")and OF.input.blocked())
or OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
or OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
a7.charge=nil
return false
end
OF.input.poll(m)
if OF.input.held(button)then
OF.input.take(m,button)
a7.charge=math.min((a7.charge or 0)+1,
G.PEARL_CHARGE_FULL)
G.pearl_aim(m)
return true
end
local f1=a7.charge
a7.charge=nil
if f1==nil then return false end
local speed,gB=G.pearl_throw_for(f1/G.PEARL_CHARGE_FULL)
speed,gB=G.pearl_arc(speed,gB,G.pearl_look_up())
a7.speed=speed
a7.loft=gB
G.pearl_face_look(m,nil)
if not G.pearl_throw_clip(m)then
set_mario_action(m,b0,0)
end
return true
end
function G.pearl_look_yaw(m)
local own=m~=nil and m.faceAngle~=nil and m.faceAngle.y or 0
if not OF.util.asks(OF.util,"view_axis")then return own end
local kx,_,_,dx,_,dz=OF.util.view_axis()
if kx==nil or dx==nil or dz==nil or dx*dx+dz*dz<1e-6 then return own end
local yaw=aT(dz,dx)
if type(yaw)~="number"then yaw=math.floor(math.atan(dx,dz)*0x8000/math.pi)end
return yaw%0x10000
end
function G.pearl_face_look(m,step)
if m==nil or m.faceAngle==nil then return false end
local want=G.pearl_look_yaw(m)
local now=(m.faceAngle.y or 0)%0x10000
local d=((want-now+0x8000)%0x10000)-0x8000
if step~=nil and math.abs(d)>step then d=d>0 and step or-step end
local yaw=(now+d)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
return true
end
G.PEARL_AIM_TURN=0x1400
function G.pearl_aim(m)
if not OF.util.asks(OF.throws,"start_held")then return false end
local ix=OF.throws.ACT_HELD
if ix~=nil and OF.act.of(m)==ix then
return G.pearl_face_look(m,G.PEARL_AIM_TURN)
end
if m.action~=ACT_HOLD_IDLE then return false end
return OF.throws.start_held(m,"pearl_aim",nil,function()
return G.pearl~=nil and G.pearl.charge~=nil
end)
end
function G.pearl_throw_clip(m)
if not OF.util.asks(OF.throws,"start_held")then return false end
return OF.throws.start_held(m,"pearl",function()
if m.heldObj==nil then return false end
OF.util.optional("mario_throw_held_object",nil,m)
return true
end)
end
function G.pearl_pad(m)
local hp=G.pearl_charge_step(m)
local hq=G.pearl_chord(m)
return hp or hq
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.pearl_pad,{group="FREE",lend="of_powerups.lua"})
if id_bhvUnagiSubobject~=nil then
at_load("hook_behavior",id_bhvUnagiSubobject,OBJ_LIST_GENACTOR,false,
nil,G.unagi_piece)
end
local aq=120
local aE=8
local dn=0.80
local c4={r=40,g=40,b=40}
function G.pearl_bar()
local share=G.pearl_charge_share()
if share==nil then return false end
if OF.util.menu_has_screen()then return false end
if djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local width=djui_hud_get_screen_width()
local height=djui_hud_get_screen_height()
local x=width*0.5-aq*0.5
local y=height*dn
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,aq,share,"target",OF.lang.t("Throw"),
{h=aE})
return true
end
OF.util.plate(x-5,y-5,aq+10,aE+10)
OF.util.meter(x,y,aq,aE,share,
OF.util.gold(),c4)
return true
end
hook_event(HOOK_ON_HUD_RENDER,function()
G.pearl_bar()
G.body_bar()
end,{group="FREE",lend="of_powerups.lua"})
G.PEARL_WISP_LIFE=14
G.PEARL_WISP_EVERY=2
G.PEARL_WISPS_MOST=96
G.PEARL_BURST=12
G.PEARL_SPIN=0x0B00
G.pearlWisps=G.pearlWisps or{}
G.pearlSeen=G.pearlSeen or{}
local b9=0
function G.pearl_wisp(x,y,z,size,ky,vy,kz,jR)
if#G.pearlWisps>=G.PEARL_WISPS_MOST then return nil end
local model=G.prop_model(G.PEARL_WISP_GEO)
if type(model)~="number"or type(id_bhvStaticObject)~="number"
or not OF.util.asks(OF.slots,"spawn_non_sync")then
return nil
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z)
if o==nil then return nil end
aU(o,size)
local w={o=o,age=0,life=jR or G.PEARL_WISP_LIFE,size=size,
x=x,y=y,z=z,vx=ky or 0,vy=vy or 0,vz=kz or 0}
table.insert(G.pearlWisps,w)
return w
end
function G.pearl_burst(x,y,z,big)
local n=G.PEARL_BURST
local made=0
local speed=big and 9 or 6
for i=1,n do
local a=(i-1)/n*math.pi*2
if G.pearl_wisp(x,y+30,z,big and 1.6 or 1.2,
math.sin(a)*speed,1.5,math.cos(a)*speed,18)~=nil then
made=made+1
end
end
for i=1,(big and 5 or 3)do
if G.pearl_wisp(x+math.sin(i*2.1)*14,y+10*i,z+math.cos(i*2.1)*14,
big and 1.3 or 1.0,0,4+i,0,20)~=nil then
made=made+1
end
end
if type(id_bhvSparkleSpawn)=="number"and OF.util.asks(OF.slots,"spawn_non_sync")then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE,x,y+60,z)
end
if big then
OF.sounds.play(SOUND_ACTION_TELEPORT or SOUND_GENERAL_VANISH_SFX)
end
return made
end
function G.fx_update()
b9=b9+1
local list=G.pearlWisps
local i=#list
while i>=1 do
local w=list[i]
w.age=w.age+1
if w.age>w.life or w.o==nil or not OF.util.owns(w.o)then
if w.o~=nil and OF.util.owns(w.o)then
OF.util.optional("obj_mark_for_deletion",nil,w.o)
end
table.remove(list,i)
else
w.x,w.y,w.z=w.x+w.vx,w.y+w.vy,w.z+w.vz
w.vx,w.vy,w.vz=w.vx*0.88,w.vy*0.88,w.vz*0.88
local t=w.age/w.life
w.o.oPosX,w.o.oPosY,w.o.oPosZ=w.x,w.y,w.z
aU(w.o,math.max(0.01,w.size*(1-t*t)))
end
i=i-1
end
G.pearl_flights()
return#list
end
G.PEARL_LOOK_EVERY=8
function G.pearl_flights()
local bhv=_G[G.PEARL_BEHAVIOUR]
local fc=G.pearlSeen
if next(fc)==nil and G.pearl==nil
and b9%G.PEARL_LOOK_EVERY~=0 then
return false
end
local now={}
if type(bhv)=="number"then
local av=N(bhv)
local count=0
while av~=nil and count<64 do
count=count+1
if(tonumber(av.oBehParams2ndByte)or 0)==G.PEARL_MARK
and av.activeFlags~=0
and(tonumber(av.oHeldState)or b1)==b1 then
local moving=(tonumber(av.oForwardVel)or 0)~=0 or(tonumber(av.oVelY)or 0)~=0
local b2=fc[av]
if b2==nil and moving then
b2={owner=(tonumber(av.oBehParams)or 0)-1}
fc[av]=b2
end
if b2~=nil then
now[av]=b2
b2.x,b2.y,b2.z=av.oPosX or 0,av.oPosY or 0,av.oPosZ or 0
av.oFaceAnglePitch=((tonumber(av.oFaceAnglePitch)or 0)+G.PEARL_SPIN)%0x10000
if b9%G.PEARL_WISP_EVERY==0 then
G.pearl_wisp(b2.x,b2.y+6,b2.z,0.9,0,0.4,0)
end
end
end
av=O(av)
end
end
local mine=J(0)
for jS,f2 in pairs(fc)do
if now[jS]==nil then
if f2.owner~=mine then
G.pearl_burst(f2.x,f2.y,f2.z,true)
local kn=OF.util.local_from_global(f2.owner)
local them=kn~=nil and gMarioStates[kn]or nil
if them~=nil and them.pos~=nil then
G.pearl_burst(them.pos.x,them.pos.y,them.pos.z,false)
end
end
end
end
G.pearlSeen=now
return next(now)~=nil
end
G.COIN_KINDS={
"id_bhvYellowCoin","id_bhvSingleCoinGetsSpawned","id_bhvRedCoin",
}
G.COIN_REACH=900
G.COIN_CLOSE=60
local b3=nil
function G.drift_coins(m,fd)
if m==nil or m.pos==nil then return 0 end
if N==nil then return 0 end
if type(fd)~="number"or fd==0 then return 0 end
if b3==nil then b3=a6(G.COIN_KINDS)end
local f3=fd>0
local step=fd
local i5=G.COIN_REACH*G.COIN_REACH
local i6=G.COIN_CLOSE*G.COIN_CLOSE
local moved=0
for _,kind in ipairs(b3)do
local coin=N(kind)
while coin~=nil do
local dx=m.pos.x-(coin.oPosX or 0)
local dy=m.pos.y-(coin.oPosY or 0)
local dz=m.pos.z-(coin.oPosZ or 0)
local away=dx*dx+dy*dy+dz*dz
if away<i5 and(not f3 or away>i6)then
if not f3 and away<1 then
dx,dy,dz=-sins(m.faceAngle.y)*30,0,
-coss(m.faceAngle.y)*30
end
coin.oPosX=(coin.oPosX or 0)+dx*step
coin.oPosY=(coin.oPosY or 0)+dy*step
coin.oPosZ=(coin.oPosZ or 0)+dz*step
coin.oVelY=0
moved=moved+1
end
coin=O(coin)
end
end
return moved
end
G.HELD={
flatten={
on=function(m,scale)return G.flatten(m,scale)end,
off=function(m)m.squishTimer=0 return true end,
},
freeze={
on=function(m,scale,step)
return G.freeze_them(m,scale,step)
end,
off=function(m)m.freeze=0 return true end,
},
}
G.holding=nil
function G.hold(m,key)
local gC=G.HELD[key]
if m==nil or gC==nil then return false end
if G.holding==key then
G.holding=nil
gC.off(m)
OF.sounds.play(SOUND_MENU_CAMERA_BUZZ)
return true
end
if G.holding~=nil then
local was=G.HELD[G.holding]
if was~=nil then was.off(m)end
end
G.holding=key
return gC.on(m,1)
end
G.heldStoodDown=false
function G.held_update(m)
if m==nil or G.holding==nil then return false end
local gD=G.HELD[G.holding]
if gD==nil then
G.holding=nil
return false
end
if not OF.groups.free_here()then
if not G.heldStoodDown then
G.heldStoodDown=true
gD.off(m)
end
return false
end
G.heldStoodDown=false
return gD.on(m,1)==true
end
function G.worn_update(m)
if m==nil then return false end
G.carried_update(m)
G.held_update(m)
if not G.any_worn()then return false end
if(m.capTimer or 0)<=0 then
G.take_off()
return false
end
if G.round_takes_caps()then
G.take_off()
return false
end
local did=false
for jT,key in pairs(G.worn)do
if G.worn_frame(m,jT,key)then did=true end
end
return did
end
G.USE_BUTTON=B_BUTTON
G.USE_CHOICES={
{key="B",name="B (the punch)",button=B_BUTTON},
{key="X",name="X",button=X_BUTTON},
{key="L",name="L",button=L_TRIG},
}
G.USE_STORE="ofPuUse"
function G.use_choice()
for _,c in ipairs(G.USE_CHOICES)do
if c.button==G.USE_BUTTON then return c end
end
return G.USE_CHOICES[1]
end
function G.set_use_button(key,keep)
for i,c in ipairs(G.USE_CHOICES)do
if c.key==key and type(c.button)=="number"then
G.USE_BUTTON=c.button
if keep~=false and OF.util.asks(OF.util,"store_integer")then
OF.util.store_integer(G.USE_STORE,i)
end
return true
end
end
return false
end
function G.step_use_button()
local list=G.USE_CHOICES
local at=1
for i,c in ipairs(list)do if c.button==G.USE_BUTTON then at=i end end
local jl=list[at%#list+1]
G.set_use_button(jl.key)
return jl.key
end
function G.load_use_button()
if G.useLoaded then return end
if not OF.util.asks(OF.util,"stored_integer")then return end
G.useLoaded=true
local i=OF.util.stored_integer(G.USE_STORE,1)or 1
local c=G.USE_CHOICES[i]
if c~=nil then G.set_use_button(c.key,false)end
end
function G.use_is_b()
G.load_use_button()
return G.USE_BUTTON==nil or G.USE_BUTTON==B_BUTTON
end
function G.use_down(m)
if m==nil or m.controller==nil or G.b_refused()then return false end
G.load_use_button()
return OF.util.has_flag(m.controller.buttonDown or 0,G.USE_BUTTON or B_BUTTON)
end
function G.use_pressed(m)
if m==nil or G.b_refused()then return false end
if G.use_is_b()then
return type(INPUT_B_PRESSED)=="number"and OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)
end
return m.controller~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,G.USE_BUTTON)
end
function G.b_refused()
local I=OF.input
if I~=nil and I.menu_has_pad~=nil and I.menu_has_pad()==true then return true end
if OF.util.asks(OF.spawner,"gun_ride")and OF.spawner.gun_ride(0)then return true end
if OF.forge==nil then return false end
if OF.forge.open==true then return true end
return OF.util.asks(OF.forge,"claims_b")and OF.forge.claims_b()==true
end
function G.fists_press(m)
local out=OF.util.has_flag(m.flags or 0,MARIO_PUNCHING)
or OF.util.has_flag(m.flags or 0,MARIO_KICKING)
if G.b_refused()then
G.swinging=out
return false
end
local gE=type(ACT_FLAG_AIR)=="number"
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
local fe
if not G.use_is_b()then
fe=m.heldObj==nil and G.use_pressed(m)
elseif gE then
fe=type(INPUT_B_PRESSED)=="number"and m.heldObj==nil
and OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)
else
fe=out and not G.swinging
end
G.swinging=out
return fe==true
end
function G.worn_frame(m,iy,key)
local aP=G.SUITS[key]
if aP==nil then
G.take_off(iy)
return false
end
if aP.ball~=nil then
if G.fists_press(m)then G.fire_ball(m,aP.ball)end
return true
end
if aP.kit and aP.tool~=nil then
local jU=G.fists_press(m)
if G.b_refused()then return true end
if OF.util.asks(OF.kit,"worn_frame")then
OF.util.report(OF.kit.worn_frame(m,aP.tool,jU))
end
return true
end
if aP.tool~=nil then
if G.fists_press(m)and OF.util.asks(OF.gadgets,"use")then
OF.util.report(OF.gadgets.use(m,aP.tool,G.wornRung[iy]))
end
return true
end
if aP.drift~=nil then
G.drift_coins(m,G.wornPull*aP.drift)
return true
end
if aP.body~=nil then
return G.body_frame(m,aP.body)
end
if key=="spring"then
if ACT_CRAZY_BOX_BOUNCE==nil then return false end
local group=OF.util.action_group(m.action or 0)
if group~=OF.util.action_group(ACT_GROUP_STATIONARY)
and group~=OF.util.action_group(ACT_GROUP_MOVING)then
return false
end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
set_mario_action(m,ACT_CRAZY_BOX_BOUNCE,0)
return true
end
if aP.wing then
if ACT_FLYING==nil then return false end
if m.action==ACT_FLYING then return false end
if G.is_balloon(OF.act.of(m))or m.action==ACT_TWIRLING then
return false
end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then return false end
if not OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
return false
end
set_mario_action(m,ACT_FLYING,1)
return true
end
return false
end
local function ex(m,key,scale,c5,ff,step,hand,hr)
if key=="nocap"then
m.capTimer=0
G.drop_carried()
G.take_off()
G.refuse_all()
for _,jV in ipairs({MARIO_WING_CAP,MARIO_METAL_CAP,MARIO_VANISH_CAP})do
m.flags=bh(m.flags,jV)
end
elseif key=="healfull"then
m.health=eq
m.hurtCounter=0
m.healCounter=0
elseif key=="life"then
local at=G.clamp_step("life",step)or 1
if at==3 then
return G.lives_to_the_top(m)
elseif at==2 then
local want=(m.numLives or 0)+c5
if want>cF then want=cF end
if want==m.numLives then return false end
m.numLives=want
else
m.numLives=m.numLives+1
end
elseif key=="coins"then
m.numCoins=G.coins_without_eating_the_star(m,c5)
elseif key=="moon"then
G.moon(m,step)
elseif key=="bubbleput"then
mario_set_bubbled(m)
elseif G.KEPT[key]~=nil then
return G.keep(m,key,ff,hand)
elseif key=="pop"then
return G.pop_bubble(m)
elseif key=="capoff"then
return G.knock_the_cap_off(m)
elseif key=="blowcap"then
return G.blow_the_cap_away(m)
elseif key=="capback"then
return G.cap_back_on(m)
elseif G.HELD[key]~=nil then
if hr then return G.hold(m,key)end
return G.HELD[key].on(m,scale,step)
elseif key=="shock"then
return G.zap(m)
elseif key=="burn"then
return G.set_alight(m)
elseif key=="lavatoss"then
return G.lava_launch(m)
elseif key=="eject"then
return G.eject_them(m)
elseif key=="boom"then
if G.clamp_step("boom",step)==G.fuse_stop()then
return G.light_the_fuse(m)
end
return G.blow_up(m)
elseif key=="wound"then
return G.wound(m,G.wedges_asked(step))
elseif G.ENDINGS[key]~=nil then
return G.end_them(m,key)
elseif key=="firework"then
return G.firework(m)
elseif key=="takelife"then
return G.take_a_life(m)
elseif key=="takecoins"then
return G.empty_pockets(m)
elseif key=="spillcoins"then
return G.spill_pockets(m)
elseif key=="planted"then
return G.plant_in_ground(m)
elseif G.STUCK[key]~=nil then
return G.stick_them_in(m,key)
elseif key=="shockbounce"then
return G.shockbounce(m)
elseif key=="slide"then
return G.send_them_sliding(m)
elseif key=="sleep"then
return G.nap(m,step)
elseif key=="dropit"then
return G.drop_everything(m,step)
elseif key=="knockup"then
return G.knock_over(m)
elseif key=="fanfare"then
return G.fanfare()
elseif key=="surf"then
return G.surf(m)
elseif G.SUITS[key]~=nil then
local entry=G.find(key)
if entry~=nil and entry.carry then
return G.carry(m,key,c5,ff,step)
end
return G.wear(m,key,scale,c5,ff,step)
elseif key=="ballbounce"then
return G.bounce_them(m)
elseif G.MOVES[key]~=nil then
return G.make_them_move(m,key)
elseif key=="cannon"then
return G.cannon(m)
elseif key=="updraught"then
return G.updraught(m)
elseif key=="gust"then
return G.gust(m)
elseif key=="thrown"then
return G.throw_them_forward(m)
elseif G.LAUNCHES[key]~=nil then
return G.launch_them(m,key)
elseif key=="spintop"then
return G.twirl(m)
elseif key=="toss"then
return G.toss(m,step)
elseif key=="shakescreen"then
return G.quake(step)
elseif key=="sink"then
return G.suck_under(m)
else
return false,"no branch"
end
return true
end
function G.carried_row(key)
if key==nil then return false end
local entry=G.find(key)
if entry==nil or entry.carry~=true then return false end
return G.SUITS[key]~=nil
end
function G.take_carried(key)
if key==nil then
G.drop_carried()
G.take_off()
G.forget_mine()
G.pearlArmed=false
G.pearl=nil
return true
end
local fg=G.slot_of(key)
if fg==nil or G.carried[fg]~=key then return false end
G.drop_carried(fg)
G.take_off(fg)
G.set_mine(key,nil)
return true
end
function G.apply(key,gF)
local m=gMarioStates[0]
if m==nil then return false end
if gF~=nil and gF.off==true then
return G.take_carried(key)
end
local scale,iz,hs,step,hand=G.settings_from(gF)
return ex(m,key,scale,iz,false,step,hand,hs)
end
local a2={bubbleput=true,standing=true,
electro=true,suffocate=true}
local function a0(key,gG)
if not a2[key]then return false end
if not OF.util.asks(OF.cheats,"is_on")then return false end
if OF.util.asks(OF.arms,"lobby_harm_ok")and not OF.arms.lobby_harm_ok()then return false end
if gG==nil or gG==0 then return OF.cheats.is_on("sniper")end
if OF.util.asks(OF.cheats,"round_holds")and OF.cheats.round_holds("sniper")then
return false
end
if OF.util.asks(OF.cheats,"room_on")and OF.cheats.room_on("sniper")then
return true
end
if not OF.util.asks(OF.cheats,"worn_set")then return false end
return(OF.cheats.worn_set(gG)or{}).sniper~=nil
end
G.rifle_may_end=a0
local function dJ(key)
if not a2[key]then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
if not OF.util.asks(OF.gamemodes,"state")then return false end
local mode=OF.gamemodes.current()
return mode~=nil and mode.roundKills==true
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
function G.give(br,key,aQ,by,f4)
local entry=G.find(key)
if entry==nil then return false end
aQ=aQ or G.settings(key)
local ca=f4==true
and(dJ(key)or a0(key,0))
if not ca and not(type(aQ)=="table"and aQ.off==true)then
local f5=OF.perms.lock_says(G.lock_key(entry.key))
if f5~=nil then return false,f5 end
end
local function record(who)
if not OF.util.asks(OF.chatlog,"add_system")then return end
local note=G.given_note(entry,aQ)
if note==nil then return end
local iA=OF.lang.fill("gave @ @",OF.util.plain(who or"?"),note)
if entry.carry or G.staying(entry.key)then
iA=OF.lang.fill("switched @ @",OF.util.plain(who or"?"),note)
end
OF.chatlog.add_system(iA,by)
end
local me=J(0)
if br==me then
if not ca and not OF.perms.can("powerup_self")then
return false,"Your rank cannot do that. ("
..OF.perms.tier_name(OF.perms.required("powerup_self")).."+)"
end
if G.PVP_CAPS[key]and G.room_is_fighting()then
return false,"Players touching is fighting - not on yourself."
end
local jW,why=G.apply(key,aQ)
if not jW then
if why~=nil and why~="no branch"then return false,why end
return false,"Nothing to do that to."
end
local ko=gNetworkPlayers[0]
record(ko~=nil and ko.name or nil)
return true,nil,entry
end
if not ca and not OF.perms.can("powerup_other")then
return false,"Your rank cannot do that. ("
..OF.perms.tier_name(OF.perms.required("powerup_other")).."+)"
end
if not OF.util.is_host()then
local bM=G.settings(key)
OF.util.send_to_host({
ofp=G.PACKET_ASK,
who=br,
what=key,
ln=bM.ln,
am=bM.am,
q=(aQ~=nil and aQ.q)or bM.q,
st=bM.st,
rk=ca and 1 or nil,
})
return true,nil,entry
end
local jX=OF.util.local_from_global(br)
if jX==nil then return false end
local ok,why=OF.util.send_to_player(jX,{
ofp=G.PACKET,
what=key,
ln=aQ.ln,
am=aQ.am,
fv=aQ.fv,
st=aQ.st,
off=aQ.off==true or nil,
})
local kp=gNetworkPlayers[jX]
record(kp~=nil and kp.name or nil)
if not ok then return false,why end
return true,nil,entry
end
function G.take_back_many(bP,key)
if type(bP)~="table"then return 0 end
if not OF.util.is_host()then return 0 end
local el=0
local me=J(0)
for _,co in ipairs(bP)do
if co==me then
if G.take_carried(key)then el=el+1 end
else
local kq=OF.util.local_from_global(co)
if kq~=nil then
OF.util.send_to_player(kq,{
ofp=G.PACKET,
what=key,
off=true,
})
el=el+1
end
end
end
return el
end
function G.give_many(dK,key)
local fh,why,iB=0,nil,nil
for _,ey in ipairs(dK)do
local ok,reason,entry=G.give(ey,key)
if ok then
fh=fh+1
iB=entry
elseif why==nil then
why=reason
end
end
return fh,why,iB
end
local function ce(data)
if data==nil then return end
if data.ofp==G.PACKET_ASK then
if not OF.util.is_host()then return end
local cb,az=OF.util.asked_by(data)
if cb==nil then return end
local need="powerup_other"
if data.who==az then need="powerup_self"end
local eo=data.rk==1 and a0(data.what,cb)
if data.rk==1 and not eo then return end
if not eo and OF.perms.tier(cb)<OF.perms.required(need,cb)then
OF.notify.send_to(az,"Your rank cannot do that.","bad",5)
return
end
local target=OF.util.local_from_global(data.who)
if target==nil then
OF.util.tell_asker(az,"They have left the lobby.")
return
end
local g4=G.find(data.what)
local jY=g4~=nil and g4.group=="Lives and coins"
if not eo and not jY then
local may,iC=OF.util.may_touch(cb,target)
if not may then
OF.util.tell_asker(az,iC)
return
end
end
local kr=gNetworkPlayers[cb]
local jZ,ez=G.give(data.who,data.what,{
ln=data.ln,am=data.am,q=data.q,st=data.st,
},kr~=nil and OF.util.plain(kr.name)or nil)
if not jZ then
OF.util.tell_asker(az,ez)
return
end
return
end
if data.ofp==G.ICE_PACKET then
G.ice_heard(data)
return
end
if data.ofp==G.CARRY_PACKET then
G.carry_heard(data)
return
end
if data.ofp==G.BALL_SPENT_PACKET then
if OF.util.is_host()then
if G.host_hears(data)==nil then return end
G.ball_spent_heard(data.t,data.x,data.y,data.z)
OF.util.tell_all({ofp=G.BALL_SPENT_PACKET,t=data.t,
x=data.x,y=data.y,z=data.z})
return
end
if not OF.util.from_host_effect(data)then return end
G.ball_spent_heard(data.t,data.x,data.y,data.z)
return
end
if data.ofp==G.MEGA_PACKET then
G.mega_heard(data)
return
end
if data.ofp~=G.PACKET then return end
if not OF.util.from_host_effect(data)then return end
G.apply(data.what,data)
end
hook_event(HOOK_ON_PACKET_RECEIVE,ce,{group="FREE",lend="of_powerups.lua"})
local function fi(o)
local worth=o~=nil and o.oDamageOrCoinValue or 1
if type(worth)~="number"or worth<1 then return 1 end
if worth>5 then return 5 end
return math.floor(worth)
end
local function c6()
local most=1
for j_,key in pairs(G.carried)do
local dp=G.SUITS[key]
local dO=dp~=nil and dp.coins or nil
if dp~=nil and type(dp.coinsAt)=="table"then
local at=G.wornRung[j_]
if type(at)=="number"and dp.coinsAt[at]~=nil then
dO=dp.coinsAt[at]
end
end
if type(dO)=="number"and dO>most then most=dO end
end
return most
end
hook_event(HOOK_ON_INTERACT,function(m,o,ep)
if m==nil or m.playerIndex~=0 then return end
if ep~=INTERACT_COIN then return end
local g5=c6()
if g5<=1 then return end
local g6=fi(o)*(g5-1)
if g6<1 then return end
m.numCoins=G.coins_without_eating_the_star(m,g6)
end,{group="FREE",lend="of_powerups.lua"})
hook_event(HOOK_UPDATE,function()
G.cap_round_update()
end,{group="FREE",lend="of_powerups.lua"})
hook_event(HOOK_MARIO_UPDATE,function(m)
if m~=nil then G.firework_update(m)end
if m~=nil then G.ice_look(m)end
if m~=nil then G.carry_look(m)end
if m~=nil and m.playerIndex==0 then G.carry_target(m)end
if m~=nil then G.bee_look(m)end
if m~=nil and G.balloonWorn[m.playerIndex or 0]then G.balloon_leave(m)end
if m==nil or m.playerIndex~=0 then return end
if G.dreamHold~=nil then G.dream_frame(m)end
G.worn_update(m)
G.mega_knock_me(m)
G.ice_limits(m)
G.balls_update(m)
G.tally_update(m)
G.fuse_update(m)
G.pearl_update(m)
G.free_flight_watch(m)
end,OF.ALL_SEATS)
G.WING_SPEEDS={0.6,1.5,2.0,2.75}
G.wingSpeedOn=G.wingSpeedOn or false
function G.wing_speed_factor()
local at=G.in_force("wingspeed")
if type(at)~="number"or at<=0 then return 1 end
local mw=OF.modeworld
if not OF.groups.free_here()
and OF.util.asks(mw,"round_allows_cap")and mw.round_allows_cap("wing")then
return 1
end
return G.WING_SPEEDS[at]or 1
end
function G.wing_speed_step(m)
if m==nil or m.vel==nil or m.action~=ACT_FLYING then return false end
local c7=G.wing_speed_factor()
if c7==1 then return false end
m.vel.x=m.vel.x*c7
m.vel.y=m.vel.y*c7
m.vel.z=m.vel.z*c7
return true
end
hook_event(HOOK_BEFORE_PHYS_STEP,function(m,gH,j0)
if m==nil or m.playerIndex~=0 then return end
if gH~=STEP_TYPE_AIR then return end
G.free_flight_step(m)
G.wing_speed_step(m)
end,{group="FREE",lend="of_powerups.lua"})
hook_event(HOOK_ALLOW_INTERACT,function(m,iD,b4)
if G.mega_touch(m,iD)then return false end
if b4==INTERACT_FLAME and G.duck_shell(m)then return false end
if b4~=INTERACT_CAP then return end
if m==nil or m.playerIndex~=0 then return end
if iD==nil then return end
if G.cap_grace_left()<=0 then return end
if iD~=bd(m)then return end
return false
end,{group="FREE",lend="of_powerups.lua"})
hook_event(HOOK_ALLOW_HAZARD_SURFACE,function(m,fj)
if fj~=HAZARD_TYPE_LAVA_FLOOR then return end
if G.duck_shell(m)then return false end
end,{group="FREE",lend="of_powerups.lua"})
hook_event(HOOK_ON_PLAY_MODE_UPDATE,function()
if#G.held>0 then G.holds_update()end
if#G.iceShards>0 then G.ice_shards_step()end
if G.fx_update~=nil then G.fx_update()end
return nil
end,{group="FREE",lend="of_powerups.lua"})
