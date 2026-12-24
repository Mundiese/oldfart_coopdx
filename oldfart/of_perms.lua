OF=OF or{}
OF.perms=OF.perms or{}
local G=OF.perms
OF.TIER={
MUTED=0,
NORMAL=10,
CREW=30,
MOD=40,
COHOST=45,
HOST=50,
}
OF.TIER.VIP=OF.TIER.CREW
OF.TIER.TRUSTED=OF.TIER.CREW
OF.TIER_ALIAS={[20]=OF.TIER.CREW}
function G.canon(tier)
if tier==nil then return nil end
return OF.TIER_ALIAS[tier]or tier
end
OF.TIER_ORDER={OF.TIER.MUTED,OF.TIER.NORMAL,OF.TIER.CREW,
OF.TIER.MOD,OF.TIER.COHOST,OF.TIER.HOST}
local aP="CREW"
OF.TIER_INFO={
[OF.TIER.MUTED]={key="muted",label="MUTED",r=120,g=120,b=120},
[OF.TIER.NORMAL]={key="normal",label="",r=200,g=200,b=200},
[OF.TIER.CREW]={key="crew",label=aP,r=255,g=215,b=0},
[OF.TIER.MOD]={key="mod",label="MOD",r=150,g=255,b=150},
[OF.TIER.COHOST]={key="cohost",label="CO-HOST",r=255,g=150,b=60},
[OF.TIER.HOST]={key="host",label="HOST",r=255,g=80,b=80},
}
G.TIER_NAMES={
[OF.TIER.MUTED]={"MUTED","SILENCED","BENCHED"},
[OF.TIER.NORMAL]={"","PLAYER","GUEST"},
[OF.TIER.CREW]={aP,"PATRON","VETERAN"},
[OF.TIER.MOD]={"MOD","STAFF","TEAM"},
[OF.TIER.COHOST]={"CO-HOST","DEPUTY","SECOND"},
[OF.TIER.HOST]={"HOST","OWNER","KEEPER"},
}
G.RUNG_ID={
[OF.TIER.MUTED]="The silenced rung",
[OF.TIER.NORMAL]="The rung everybody joins on",
[OF.TIER.CREW]="The rung with the menu",
[OF.TIER.MOD]="The moderators' rung",
[OF.TIER.COHOST]="The host's second",
[OF.TIER.HOST]="The host's own rung",
}
G.OPTIONAL_TIERS={
[OF.TIER.CREW]=true,
[OF.TIER.MOD]=true,
[OF.TIER.COHOST]=true,
}
G.DEFAULTS={
panel=OF.TIER.CREW,
round_move=OF.TIER.MUTED,
corpse_find=OF.TIER.MUTED,
harsh_report=OF.TIER.MUTED,
spray=OF.TIER.CREW,
spray_clear=OF.TIER.MOD,
chat=OF.TIER.NORMAL,
vote=OF.TIER.NORMAL,
share_health=OF.TIER.MOD,
teleport_self=OF.TIER.CREW,
waypoint_use=OF.TIER.CREW,
waypoint_save=OF.TIER.CREW,
spectate=OF.TIER.CREW,
costume_self=OF.TIER.CREW,
possess_self=OF.TIER.CREW,
doorway_own=OF.TIER.CREW,
powerup_self=OF.TIER.CREW,
modifier_self=OF.TIER.CREW,
harsh_self=OF.TIER.CREW,
powerup_tune=OF.TIER.CREW,
spawn_object=OF.TIER.CREW,
teleport_other=OF.TIER.MOD,
music=OF.TIER.MOD,
rules=OF.TIER.MOD,
warp_lobby=OF.TIER.MOD,
message=OF.TIER.MOD,
mute=OF.TIER.MOD,
jail=OF.TIER.MOD,
speedrun=OF.TIER.MOD,
end_round=OF.TIER.MOD,
vision=OF.TIER.MOD,
texedit=OF.TIER.MOD,
soundedit=OF.TIER.MOD,
powerup_other=OF.TIER.MOD,
costume_other=OF.TIER.MOD,
possess_other=OF.TIER.MOD,
save_edit=OF.TIER.MOD,
ban=OF.TIER.COHOST,
ranks=OF.TIER.COHOST,
settings=OF.TIER.COHOST,
permissions=OF.TIER.HOST,
cheats_self=OF.TIER.CREW,
cheats_lobby=OF.TIER.MOD,
fun_self=OF.TIER.CREW,
chaos=OF.TIER.MOD,
signpost=OF.TIER.CREW,
music_self=OF.TIER.CREW,
mode_start=OF.TIER.MOD,
run_start=OF.TIER.MOD,
twists=OF.TIER.MOD,
scaler=OF.TIER.MOD,
spawner=OF.TIER.CREW,
terrain=OF.TIER.CREW,
}
G.CARVED_FROM={
cheats_self="powerup_self",
cheats_lobby="powerup_other",
fun_self="costume_self",
chaos="speedrun",
signpost="chat",
music_self="costume_self",
}
G.CARVED_FROM_3={
mode_start="speedrun",
run_start="speedrun",
twists="speedrun",
scaler="vision",
spawner="spawn_object",
terrain="spawn_object",
}
local N="perm_"
G.LABELS={
panel="Open the mod menu",
round_move="Play their part in a round",
corpse_find="Report a body they find",
harsh_report="Set off an armed save wipe",
spray="Spray their mark on a wall",
spray_clear="Clear every spray",
chat="Talk in chat",
vote="Start a vote",
share_health="Share a health bar",
teleport_self="Teleport themselves",
waypoint_use="Use waypoints",
waypoint_save="Save waypoints",
doorway_own="Place their own doorways",
spectate="Spectate players",
powerup_self="Give themselves powerups",
modifier_self="Set modifiers and moves for themselves",
harsh_self="Set what a mistake costs for themselves",
powerup_tune="Change how powerups are handed out",
spawn_object="Build in the Forge",
teleport_other="Teleport other players",
music="Change the lobby's music",
soundedit="Edit the lobby's sounds",
warp_lobby="Load a map for everybody",
message="Send screen messages",
mute="Mute players",
jail="Jail and freeze players",
speedrun="Set up modes, maps and the queue",
mode_start="Start a game mode",
run_start="Start a run",
twists="Lobby twists",
scaler="World size",
spawner="Enemy spawner",
terrain="Dig and raise the ground",
end_round="End a round that is running",
vision="Build the lobby's picture",
texedit="Edit the lobby's textures",
powerup_other="Give others powerups",
costume_self="Wear a costume",
costume_other="Dress other players",
possess_self="Ride a creature",
possess_other="Put others on creatures",
save_edit="Edit save files",
ban="Ban players",
ranks="Change ranks",
settings="Change the lobby's settings",
rules="Change how the game plays",
permissions="Change what a rank may do",
cheats_self="Use cheats on themselves",
cheats_lobby="Turn on cheats for the lobby",
fun_self="Use emotes, pets and hats",
chaos="Run Chaos and the Randomizer",
signpost="Leave signposts",
music_self="Personal music",
}
G.COVERS={
panel="opening this menu at all - everything else is decided inside it",
round_move="a player's own move inside a round: the swing, the accusation, the answer",
corpse_find="telling the lobby about a body you walked up to, and taking your own coins back off yours",
harsh_report="a bonk or a death of their own reaching the save wipe the host armed on Difficulty",
spray="spraying a mark in their own colour where they aim, and wiping their own",
spray_clear="wiping every mark in the lobby off every screen at once",
chat="typing in the lobby's chat, and nothing else",
vote="putting a question to the lobby and starting the count on it",
share_health="tying two players to one health bar, with nobody asked",
teleport_self="moving yourself - to a player, to a waypoint, to the moon",
waypoint_use="travelling to a place somebody has already saved",
waypoint_save="writing a new place into the lobby's list of them",
spectate="watching the lobby from somebody else's camera",
costume_self="your own character, and what your own screen and speakers do",
possess_self="getting on a creature yourself",
possess_other="putting somebody else on a creature",
doorway_own="placing a pair of openings the whole lobby can see and walk through",
powerup_self="handing yourself a cap, a shell, a star or a boost",
modifier_self="the right-hand box on a modifier or a move row - your own camera, sound, body and moveset",
harsh_self="the right-hand box on Difficulty - what your own mistakes cost you",
powerup_tune="the amount on a counted hand-out - how many coins or lives one gives",
spawn_object="the Forge: building, its pieces, logic and saved levels",
teleport_other="moving somebody else - to you, to a player, to a place, to the moon",
music="what the lobby is listening to, and whether it plays at all",
soundedit="the sound editor: the game's own sound effects and voice lines muted, swapped and pitched, for everybody",
warp_lobby="loading a level for the whole lobby, taking one back, and opening an arena",
message="putting a line of your own on everybody's screen",
mute="taking somebody's chat away, giving it back, the reports the lobby files, and clearing a pet name or a poll somebody else put up",
jail="timeouts, the moon, freezing somebody, and lifting any of it",
speedrun="every mode's settings and map pick, the teams, the queue, the tournament and the session plan, even from inside a round",
mode_start="starting a game mode, voting one in, and a round the queue or the session plan starts",
run_start="starting a speedrun race of any kind",
twists="the lobby's twists, Gravity Swap among them, and their settings",
scaler="the world's size: the whole course or one axis, grown or shrunk for everybody",
spawner="dropping enemies and creatures into the level from the spawner",
terrain="digging, raising and mending the level's own ground",
end_round="stopping a game mode or a race that is already running, which a round's own lock never takes away",
vision="how the lobby is drawn - the light, the lens, the weather, the shapes",
texedit="the texture editor: the game's own textures recoloured and painted, for everybody",
powerup_other="handing somebody else a cap, a shell, a star or a boost",
costume_other="changing what another player looks like",
save_edit="rewriting the stars, coins and keys in another player's save file",
ban="keeping somebody out of the lobby, and letting them back in",
ranks="promoting and demoting people, and how long a promotion lasts",
rules="the game's own settings, and what a mistake costs, while nothing is running",
settings="the session reset, the chat filter, the stats and calling a vote off",
permissions="this page and the four beside it - what every rung in the lobby may reach",
cheats_self="the right-hand box of a cheat row - cheats that reach only their own Mario",
cheats_lobby="the left-hand box of a cheat row, and the item boxes the lobby never shows",
fun_self="playing an emote, keeping a pet and wearing a hat - an emote also needs chat",
chaos="the Chaos clock, its deck and blocklist, and the Randomizer's rows",
signpost="leaving a signpost where they stand, and taking their own down",
music_self="Z on a track or the volume on the Music page - what this machine alone hears",
}
G.IMPLIES={
teleport_other={"teleport_self"},
warp_lobby={"teleport_self"},
speedrun={"end_round"},
mode_start={"end_round"},
run_start={"end_round"},
}
G.IMPLIED_BY={}
for b1,cb in pairs(G.IMPLIES)do
for _,bh in ipairs(cb)do
local aW=G.IMPLIED_BY[bh]or{}
aW[#aW+1]=b1
G.IMPLIED_BY[bh]=aW
end
end
G.HOST_ONLY={
permissions=true,
}
function G.needs_host(bR)
return G.HOST_ONLY[bR]==true
end
G.ORDER={
"panel","vote","teleport_self","waypoint_use","waypoint_save","spectate",
"powerup_self","spawn_object","teleport_other","warp_lobby","message",
"mute","jail","speedrun","powerup_other","save_edit","ban","ranks",
"settings",
"music",
"permissions",
"vision",
"costume_self","costume_other",
"powerup_tune",
"chat",
"possess_self","possess_other",
"share_health",
"rules",
"doorway_own",
"end_round",
"modifier_self",
"harsh_self",
"round_move",
"corpse_find",
"spray",
"spray_clear",
"cheats_self",
"cheats_lobby",
"fun_self",
"chaos",
"signpost",
"music_self",
"harsh_report",
"mode_start","run_start","twists","scaler","spawner","terrain",
"texedit",
"soundedit",
}
G.GROUPS={
{key="modes",name="Game modes and runs",
help="starting game modes and races, setting them up, and ending them",
features={"mode_start","speedrun","run_start","end_round"}},
{key="twists",name="Twists and how the game plays",
help="what changes how the lobby plays: twists, Gravity Swap, Chaos, the game's own settings, the world's size",
features={"twists","chaos","rules","scaler"}},
{key="forge",name="Forge and building",
help="the Forge, the enemy spawner, the ground, and the doorways and waypoints that stay in a level",
features={"spawn_object","spawner","terrain","doorway_own","waypoint_save"}},
{key="texedit",name="Texture Editor",
help="recolouring and painting the lobby's textures, which everybody sees and the host keeps",
features={"texedit"}},
{key="visuals",name="Visuals",
help="how the lobby is drawn",
features={"vision"}},
{key="powerups",name="Powerups and cheats",
help="powerups and cheats, for a player's own Mario and for the lobby",
features={"powerup_self","powerup_tune","cheats_self","cheats_lobby"}},
{key="travel",name="Warp and travel",
help="loading a map for everybody, and moving yourself or others",
features={"warp_lobby","teleport_self","teleport_other","waypoint_use","spectate"}},
{key="music",name="Music and sound",
help="the lobby's music, and a track only this machine hears",
features={"music","music_self","soundedit"}},
{key="self",name="Yourself",
help="what a player may do with and for their own Mario, which lands on nobody else",
subs={chat="Talking and marks",costume_self="Their own look",
modifier_self="How their own game plays"},
features={"chat","vote","spray","signpost","costume_self","fun_self",
"possess_self","modifier_self","harsh_self"}},
{key="others",name="Others",
help="every row here is felt by a player who did not press it",
features={"costume_other","possess_other","powerup_other","share_health"}},
{key="moderation",name="Moderation",
help="keeping the lobby in order: chat, the jail, bans, ranks and the save file",
subs={message="Chat and conduct",settings="The lobby's records"},
features={"message","mute","jail","spray_clear",
"settings","save_edit","ban","ranks"}},
{key="host",name="Host only",
help="the ladder itself - no rank can be handed it",
features={"permissions"}},
{key="always",name="Always open",
help="fixed rungs: opening the menu, a player's own part in a round",
features={"panel","round_move","corpse_find","harsh_report"}},
}
G.GROUP_NAMES={}
for _,group in ipairs(G.GROUPS)do G.GROUP_NAMES[#G.GROUP_NAMES+1]=group.name end
G.OLD_GROUP_KEYS={"own","others","world","evening","around","record",
"lobby","rounds","building"}
function G.grouped_order()
local filed,out={},{}
for _,group in ipairs(G.GROUPS)do
local features={}
for _,aK in ipairs(group.features)do
if G.DEFAULTS[aK]~=nil and not filed[aK]then
filed[aK]=true
features[#features+1]=aK
end
end
if#features>0 then
out[#out+1]={key=group.key,name=group.name,
help=group.help,features=features,
subs=group.subs}
end
end
local rest={}
for _,bi in ipairs(G.ORDER)do
if not filed[bi]then rest[#rest+1]=bi end
end
if#rest>0 then
out[#out+1]={key="unfiled",
name="Not sorted into a group yet",
help="this build added them and has not said what they are about",
features=rest}
end
return out
end
local function R(bS)
local bE=OF.store.load_integer(N..bS,-1)
if bE>=0 then return G.canon(bE)end
return nil
end
local U=":"
local aa=","
local az=900
local aO=901
local aE=800
G.NAME_ROW=az
G.RUNG_ROW=aO
local aj="permrung_"
local T="permname_"
local function O(tier)
local order=OF.TIER_ORDER
for at=1,#order do
if order[at]==tier then return at end
end
return nil
end
G.tier_position=O
local function ak(tier)
local b2=G.TIER_NAMES[tier]
if b2==nil then return 1 end
local pick=OF.store.load_integer(
T..G.tier_info(tier).key,1)
if pick<1 or pick>#b2 then return 1 end
return pick
end
local function aB(tier)
if G.OPTIONAL_TIERS[tier]~=true then return true end
return OF.store.load_integer(
aj..G.tier_info(tier).key,1)~=0
end
G.stored_in_use=aB
G.stored_name_index=ak
local function aX()
local names,bq={},{}
local moved=false
for at,tier in ipairs(OF.TIER_ORDER)do
local pick=ak(tier)
names[at]=tostring(pick)
bq[at]=aB(tier)and"1"or"0"
if pick~=1 or bq[at]=="0"then moved=true end
end
if not moved then return nil,nil end
return table.concat(names),table.concat(bq)
end
local aQ=112
local ax={"ofPerms","ofPerms2","ofPerms3","ofPerms4","ofPerms5",
"ofPerms6","ofPerms7","ofPerms8","ofPerms9"}
G.WIRE_CHUNK=aQ
G.WIRE_KEYS=ax
function G.wire_text()
return OF.util.joined(ax)
end
local function a2(parts)
local a4=OF.util.chunk_parts(parts,aQ)
if a4==nil or#a4>#ax then
OF.util.chat("Too many permission changes to send at once ("
..tostring(#parts).." of them).","warn")
return false
end
local ok=true
for index,bT in ipairs(ax)do
if not OF.util.publish(bT,a4[index]or"")then ok=false end
end
return ok
end
local aF=nil
local aC={}
local aR={}
local aG=nil
local aH=nil
local function overrides()
local a5=G.wire_text()
if a5==aF then return aC end
local a6={}
local names,bP=nil,nil
local round={}
for row in string.gmatch(a5,"[^"..aa.."]+")do
local index,tier=string.match(row,
"^(%d+)"..U.."(%d+)$")
local at=index~=nil and tonumber(index)or nil
if at==az then
names=tier
elseif at==aO then
bP=tier
elseif at==aE then
round[true]=true
elseif at~=nil and at>aE and at<az then
else
local aY=at~=nil and G.ORDER[at]or nil
if aY~=nil and G.DEFAULTS[aY]~=nil then
a6[aY]=tonumber(tier)
end
end
end
aF=a5
aC=a6
aR=round
aG=names
aH=bP
return a6
end
G.lockdown=false
G.roundHold=false
function G.set_round_hold(on)
if not OF.util.is_host()then return false end
on=(on==true)
if G.roundHold==on then return true end
G.roundHold=on
G.publish()
return true
end
function G.set_lockdown(on)
if not OF.util.is_host()then return false end
G.lockdown=(on==true)
G.publish()
return true
end
function G.publish()
if not OF.util.is_host()then return false end
local parts={}
for index,ah in ipairs(G.ORDER)do
local aI=R(ah)
if G.FIXED[ah]or G.HOST_ONLY[ah]then aI=nil end
if G.lockdown and not G.FIXED[ah]and ah~="chat"
and ah~="end_round"then
aI=OF.TIER.HOST
end
if aI~=nil and aI~=G.DEFAULTS[ah]then
table.insert(parts,
index..U..aI..aa)
end
end
if G.roundHold and not G.lockdown then
table.insert(parts,aE..U.."1"..aa)
end
local names,ca=aX()
if names~=nil then
table.insert(parts,az..U..names..aa)
table.insert(parts,aO..U..ca..aa)
end
if G.wire_text()==table.concat(parts,"")then return true end
return a2(parts)
end
G.FIXED={panel=true,round_move=true,corpse_find=true,harsh_report=true}
local function ab(ap,who)
if G.FIXED[ap]then
return G.DEFAULTS[ap]or OF.TIER.NORMAL
end
if G.HOST_ONLY[ap]then return OF.TIER.HOST end
local bM=overrides()[ap]
local needs=bM
if needs==nil then needs=G.DEFAULTS[ap]or OF.TIER.HOST end
return G.in_the_round(ap,needs,who)
end
G.CROSSES_GROUPS={chat=true,end_round=true,mute=true,jail=true,ban=true}
function G.in_the_round(bU,needs,who)
if G.CROSSES_GROUPS[bU]then return needs end
if aR[true]~=true then return needs end
local br=OF.TIER.HOST
if br<=needs then return needs end
if OF.util.asks(OF.groups,"busy")and not OF.groups.busy()then
return br
end
local groups=OF.groups
if groups==nil or groups.of==nil then return br end
if groups.of(who or 0)~=groups.FREE then return br end
return needs
end
OF.TIER.LOCKED=99
function G.locked(key)
local bs=OF.locks
if key==nil or bs==nil or type(bs.holds)~="function"then
return false
end
return bs.holds(key)==true
end
function G.lock_says(key)
if not G.locked(key)then return nil end
local bt,mp=OF.locks,OF.mappacks
if mp~=nil and mp.lock_reason~=nil and mp.lock_reason(key)~=nil
and not(bt~=nil and bt.host_holds~=nil and bt.host_holds(key))then
return OF.lang.t(mp.lock_reason(key))
end
return OF.lang.t("That is locked right now.")
end
G.LOCK_KEYS={}
function G.required(aL,who)
local a3=OF.locks
if a3~=nil and type(a3.none)=="function"and not a3.none()then
local key=G.LOCK_KEYS[aL]
if key==nil then
key="f."..tostring(aL)
G.LOCK_KEYS[aL]=key
end
if a3.holds(key)then return OF.TIER.LOCKED end
end
return G.rank_required(aL,who)
end
function G.rank_required(bj,who)
local needs=ab(bj,who)
local bk=G.IMPLIED_BY[bj]
if bk~=nil then
for _,b3 in ipairs(bk)do
local bF=ab(b3,who)
if bF<needs then needs=bF end
end
end
return G.nearest_in_use(needs,1)
end
local function P()
if not OF.perms.can("permissions")then
return false,"Your rank cannot do that.","permissions"
end
if not OF.util.is_host()then
return false,"Only the host may change what a rank can do."
end
return true
end
G.may_set=P
function G.set_required(aq,tier)
tier=G.canon(tier)
local bV,why=P()
if not bV then return false,why end
if G.DEFAULTS[aq]==nil then return false end
if G.FIXED[aq]then
return false,"That rung is fixed in the build - it is not a setting."
end
if G.HOST_ONLY[aq]then
return false,"That one is the host's own machine, whatever the rank."
end
for _,a7 in ipairs(G.IMPLIED_BY[aq]or{})do
if tier>ab(a7)then
return false,OF.lang.fill(
"Anyone who may already do @ can do this - move that one first.",
G.LABELS[a7]or a7)
end
end
for _,bN in ipairs(G.IMPLIES[aq]or{})do
if tier<ab(bN)then
return false,OF.lang.fill(
"This already opens @, which sits higher - move that one first.",
G.LABELS[bN]or bN)
end
end
if not OF.util.store_integer(N..aq,tier)then return false end
G.publish()
return true
end
function G.changed_rules()
local list={}
local moved=overrides()
for _,av in ipairs(G.ORDER)do
local now,rest=moved[av],G.DEFAULTS[av]
if now~=nil and rest~=nil and not G.FIXED[av]and not G.HOST_ONLY[av]
and G.canon(now)~=G.canon(rest)then
list[#list+1]={name=G.LABELS[av]or av,
now=G.tier_name(now),rest=G.tier_name(rest)}
end
end
return list
end
function G.reset()
local bW,why=P()
if not bW then return false,why end
for bX,_ in pairs(G.DEFAULTS)do
OF.store.remove(N..bX)
end
G.publish()
return true
end
local aw="permround_"
function G.set_tier_name(tier,index)
local bY,why=P()
if not bY then return false,why end
local b4=G.TIER_NAMES[tier]
if b4==nil then return false,"That is not a rung."end
index=OF.util.clamp(math.floor(tonumber(index)or 1),1,#b4)
if not OF.util.store_integer(
T..G.tier_info(tier).key,index)then
return false,"The save file would not take that name - nothing changed."
end
G.publish()
return true
end
function G.cycle_tier_name(tier)
local b5=G.TIER_NAMES[tier]
if b5==nil then return false,"That is not a rung."end
return G.set_tier_name(tier,(G.tier_name_index(tier)%#b5)+1)
end
function G.set_tier_in_use(tier,on)
local bZ,why=P()
if not bZ then return false,why end
if G.OPTIONAL_TIERS[tier]~=true then
return false,"That rung is on every ladder - it cannot be switched off."
end
on=(on==true)
if not on then
local left=0
for other,_ in pairs(G.OPTIONAL_TIERS)do
if other~=tier and G.tier_in_use(other)then left=left+1 end
end
if left==0 then
return false,"Keep one rung between joining and the host."
end
end
if not OF.util.store_integer(
aj..G.tier_info(tier).key,on and 1 or 0)then
return false,"The save file would not take that - nothing changed."
end
G.publish()
return true
end
function G.reset_rungs()
local b_,why=P()
if not b_ then return false,why end
for _,tier in ipairs(OF.TIER_ORDER)do
local key=G.tier_info(tier).key
OF.store.remove(T..key)
OF.store.remove(aj..key)
end
G.publish()
return true
end
local ad="permmigrate"
local ay=3
G.MIGRATED_KEY=ad
G.MIGRATION=ay
local aS=-99
local function al()
for _,group in ipairs(G.GROUPS)do
OF.store.remove(aw..group.key)
end
for _,key in ipairs(G.OLD_GROUP_KEYS)do
OF.store.remove(aw..key)
end
OF.store.remove(aw.."unfiled")
end
local function bu(map)
local moved=false
for aM,source in pairs(map)do
local own=R(aM)
local old=R(source)
if own==nil and old~=nil and old~=G.DEFAULTS[aM]then
OF.util.store_integer(N..aM,old)
end
local bG=OF.locks~=nil and OF.locks.STORE_PREFIX or"lock_"
local was=OF.store.load(bG.."f."..source)
if was~=nil and was~=""then
OF.util.store(bG.."f."..aM,was)
moved=true
end
end
if moved and OF.util.asks(OF.locks,"publish")then OF.locks.publish()end
end
G.carve=bu
function G.migrate()
if not OF.util.is_host()then return false end
local done=OF.store.load_integer(ad,0)
if done>=ay then return false end
if done>=1 then
if done<2 then al()end
bu(G.CARVED_FROM_3)
OF.util.store_integer(ad,ay)
return true
end
OF.store.remove(N.."pact")
for bl,_ in pairs(G.DEFAULTS)do
local raw=OF.store.load_integer(N..bl,-1)
if OF.TIER_ALIAS[raw]~=nil then
OF.util.store_integer(N..bl,OF.TIER_ALIAS[raw])
end
end
for _,aJ in ipairs({T,aj})do
local was=OF.store.load_integer(aJ.."vip",aS)
if was~=aS and OF.store.load_integer(aJ.."crew",aS)==aS then
OF.util.store_integer(aJ.."crew",was)
end
OF.store.remove(aJ.."vip")
OF.store.remove(aJ.."trusted")
end
if OF.util.asks(OF.ranks,"remembered")then OF.ranks.remembered()end
for aZ,source in pairs(G.CARVED_FROM)do
local own=R(aZ)
local old=R(source)
if own==nil and old~=nil and old~=G.DEFAULTS[aZ]then
OF.util.store_integer(N..aZ,old)
end
end
al()
bu(G.CARVED_FROM_3)
OF.util.store_integer(ad,ay)
return true
end
local function aD(tier)
return G.nearest_in_use(G.canon(tier)or OF.TIER.NORMAL,-1)
end
function G.tier(ae)
if ae==nil then return OF.TIER.NORMAL end
if network_is_server()then
if OF.util.asks(OF.util,"is_host_player")and OF.util.is_host_player(ae)then
return OF.TIER.HOST
end
if OF.util.asks(OF.ranks,"published")then
return aD(OF.ranks.published[ae]
or OF.TIER.NORMAL)
end
return OF.TIER.NORMAL
end
local s=gPlayerSyncTable[ae]
if s==nil or s.ofTier==nil then
if ae==0 and network_is_server()then return OF.TIER.HOST end
return OF.TIER.NORMAL
end
local raw=s.ofTier
if type(raw)~="number"then return OF.TIER.NORMAL end
return aD(raw)
end
function G.my_tier()
if G.plainDepth>0 then return OF.TIER.NORMAL end
if network_is_server()then return OF.TIER.HOST end
return G.tier(0)
end
G.plainDepth=0
function G.as_plain(run,...)
G.plainDepth=G.plainDepth+1
local ok,a,b=pcall(run,...)
G.plainDepth=G.plainDepth-1
if not ok then return false,tostring(a)end
return a,b
end
function G.can(b0)
return G.my_tier()>=G.required(b0)
end
function G.setup_required(who)
if G.locked("f.speedrun")then return OF.TIER.LOCKED end
local needs=overrides().speedrun
if needs==nil then needs=G.DEFAULTS.speedrun or OF.TIER.HOST end
return G.nearest_in_use(needs,1)
end
function G.can_set_up(who)
if who==nil then
return G.can("speedrun")or G.my_tier()>=G.setup_required()
end
return G.tier(who)>=G.required("speedrun",who)
or G.tier(who)>=G.setup_required(who)
end
function G.is_cohost(bw)
return G.tier(bw or 0)>=OF.TIER.COHOST
end
function G.is_muted_rank(ag)
ag=ag or 0
local raw
if network_is_server()then
local bx=OF.ranks
raw=bx~=nil and type(bx.published)=="table"and bx.published[ag]or nil
else
local row=gPlayerSyncTable[ag]
raw=row~=nil and row.ofTier or nil
end
if raw==nil then return false end
local tier=G.canon(raw)
if tier~=OF.TIER.MUTED and G.tier_position(tier)~=nil then return false end
return G.tier(ag)<=OF.TIER.MUTED
end
function G.tier_info(tier)
tier=G.canon(tier)
return OF.TIER_INFO[tier]or OF.TIER_INFO[OF.TIER.NORMAL]
end
function G.tier_in_use(tier)
if G.OPTIONAL_TIERS[tier]~=true then return true end
overrides()
if aH==nil then return true end
local at=O(tier)
if at==nil then return true end
return string.sub(aH,at,at)~="0"
end
function G.tiers_in_use()
local list={}
for _,tier in ipairs(OF.TIER_ORDER)do
if G.tier_in_use(tier)then list[#list+1]=tier end
end
return list
end
function G.nearest_in_use(tier,bH)
if G.tier_in_use(tier)then return tier end
local at=O(tier)
if at==nil then return tier end
local step=(bH or 1)>=0 and 1 or-1
local i=at+step
while OF.TIER_ORDER[i]~=nil do
if G.tier_in_use(OF.TIER_ORDER[i])then return OF.TIER_ORDER[i]end
i=i+step
end
i=at-step
while OF.TIER_ORDER[i]~=nil do
if G.tier_in_use(OF.TIER_ORDER[i])then return OF.TIER_ORDER[i]end
i=i-step
end
return tier
end
function G.tier_name_index(tier)
local b6=G.TIER_NAMES[tier]
if b6==nil then return 1 end
overrides()
if aG==nil then return 1 end
local at=O(tier)
if at==nil then return 1 end
local pick=tonumber(string.sub(aG,at,at))
if pick==nil or pick<1 or pick>#b6 then return 1 end
return pick
end
function G.tier_label(tier)
tier=G.canon(tier)
if tier==OF.TIER.LOCKED then return"LOCKED"end
local b7=G.TIER_NAMES[tier]
if b7~=nil then
local pick=b7[G.tier_name_index(tier)]
if pick~=nil then return pick end
end
return G.tier_info(tier).label
end
function G.tier_from_word(word)
word=string.lower(tostring(word or""))
if word==""then return nil end
for _,tier in ipairs(OF.TIER_ORDER)do
if G.tier_info(tier).key==word or G.tier_name(tier)==word then
return tier
end
end
return nil
end
function G.tier_name(tier)
local label=G.tier_label(tier)
if label==""then return"normal"end
return string.lower(label)
end
function G.tier_color(tier)
local bO=G.tier_info(tier)
return bO.r,bO.g,bO.b
end
function G.tier_opens(tier,bz)
bz=bz or 3
local named,bA={},0
for _,aN in ipairs(G.ORDER)do
if G.rank_required(aN)==tier and not G.FIXED[aN]then
if#named<bz then
local label=OF.lang.t(G.LABELS[aN]or aN)
table.insert(named,string.lower(string.sub(label,1,1))
..string.sub(label,2))
else
bA=bA+1
end
end
end
if#named==0 then return nil end
local text=table.concat(named,", ")
if bA>0 then text=text..OF.lang.t(", and more")end
return text
end
function G.ladder()
local bQ={}
for _,tier in ipairs(OF.TIER_ORDER)do
local adds={}
for _,ai in ipairs(G.ORDER)do
if G.rank_required(ai)==tier then
table.insert(adds,{
feature=ai,
label=OF.lang.t(G.LABELS[ai]or ai),
fixed=G.FIXED[ai]==true,
hostOnly=G.needs_host(ai),
opens=G.IMPLIES[ai],
})
end
end
table.insert(bQ,{
tier=tier,
name=G.tier_name(tier),
label=G.tier_label(tier),
inUse=G.tier_in_use(tier),
adds=adds,
})
end
return bQ
end
function G.step_tier(tier,a0)
local index=1
for i,value in ipairs(OF.TIER_ORDER)do
if value==tier then index=i end
end
if a0==0 then return OF.TIER_ORDER[index]end
local step=(a0 or 1)>=0 and 1 or-1
local at=index+step
while OF.TIER_ORDER[at]~=nil do
if G.tier_in_use(OF.TIER_ORDER[at])then return OF.TIER_ORDER[at]end
at=at+step
end
return OF.TIER_ORDER[OF.util.clamp(index,1,#OF.TIER_ORDER)]
end
local J="permshield_"
function G.stored_shield(a8)
if a8==nil then return nil end
local a9=G.canon(OF.store.load_integer(
OF.util.storage_key(J,a8),-1))
if a9<0 then return nil end
if O(a9)==nil then return nil end
return a9
end
function G.shield(am)
local tier=G.tier(am)
if am==nil then return tier end
if not OF.util.is_host()then return tier end
if OF.util.is_host_player(am)then return tier end
local bI=G.stored_shield(OF.util.player_id(am))
if bI==nil then return tier end
return G.nearest_in_use(bI,-1)
end
function G.is_shielded(aT)
if aT==nil then return false end
if not OF.util.is_host()then return false end
return G.stored_shield(OF.util.player_id(aT))~=nil
end
function G.set_shield(aA,tier)
if not G.can("ranks")then
return false,"Your rank cannot do that.","ranks"
end
if not OF.util.is_host()then
return false,"Only the host may change who is protected."
end
if OF.util.is_host_player(aA)then
return false,"The host is already out of everybody's reach."
end
local id=OF.util.player_id(aA)
if id==nil then return false,"They have left the lobby."end
if tier==nil or tier==G.tier(aA)then
OF.store.remove(OF.util.storage_key(J,id))
return true
end
if O(tier)==nil then return false,"That is not a rung."end
if not OF.util.store_integer(
OF.util.storage_key(J,id),tier)then
return false,"The save file would not take that - nothing changed."
end
return true
end
function G.cycle_shield(ao,bJ)
local own=G.tier(ao)
local a_={own}
for _,tier in ipairs(G.tiers_in_use())do
if tier>own then a_[#a_+1]=tier end
end
local now=G.shield(ao)
local at=1
for i,value in ipairs(a_)do
if value==now then at=i end
end
if(bJ or 1)<0 then
if at<=1 then
return false,"They are already behind nothing but their own rank."
end
return G.set_shield(ao,a_[at-1])
end
return G.set_shield(ao,a_[(at%#a_)+1])
end
function G.shielded_ids()
local bn={}
if not OF.util.is_host()then return bn end
local all=OF.store.load_prefix(J)
if all==nil then return bn end
for key,_ in pairs(all)do
if string.sub(key,1,#J)==J then
bn[#bn+1]=OF.util.storage_unescape(
string.sub(key,#J+1))
end
end
table.sort(bn)
return bn
end
local bB={}
function G.shielded_count()
return OF.util.stored_count(bB,G.shielded_ids)
end
function G.lift_all_shields()
if not G.can("ranks")then
return false,"Your rank cannot do that.","ranks"
end
if not OF.util.is_host()then
return false,"Only the host may change who is protected."
end
local ba=0
for _,id in ipairs(G.shielded_ids())do
OF.store.remove(OF.util.storage_key(J,id))
ba=ba+1
end
return true,ba
end
function G.rank_view(tier)
local may,bb={},{}
for _,group in ipairs(G.grouped_order())do
for _,bo in ipairs(group.features)do
local needs=G.rank_required(bo)
local entry={feature=bo,needs=needs}
if tier~=nil and tier>=needs then
may[#may+1]=entry
else
bb[#bb+1]=entry
end
end
end
return may,bb
end
function G.step_rank_view(now,bK)
local bd={false}
for _,tier in ipairs(G.tiers_in_use())do bd[#bd+1]=tier end
local at=1
for i,value in ipairs(bd)do
if value==(now or false)then at=i end
end
local step=(bK or 1)>=0 and 1 or-1
local a1=bd[((at-1+step)%#bd)+1]
if a1==false then return nil end
return a1
end
function G.build_ladder_page(panel)
local rows={}
local X=panel.permRankView
if X~=nil and not G.tier_in_use(X)then X=nil end
local picker=panel.gated_row("permissions",OF.lang.t("What can this rank do?"),
255,255,255,
function()panel.permRankView=G.step_rank_view(panel.permRankView,1)end)
if picker.action~=nil then
picker.altAction=function()
panel.permRankView=G.step_rank_view(panel.permRankView,-1)
end
picker.altPad=true
picker.altLabel="rank before"
picker.actionLabel="next rank"
end
picker=panel.with_right(picker,X~=nil
and string.upper(OF.lang.t(G.tier_name(X)))or OF.lang.t("every rung"))
if X~=nil then
local r,g,b=G.tier_color(X)
picker.rightInk={r,g,b}
end
rows[#rows+1]=panel.with_help(picker,
OF.lang.t("pick a rank to see all it may and may not do; read-only"))
if X~=nil then
local may,bL=G.rank_view(X)
local function line(entry,word)
local built=panel.with_right(panel.label_row(
OF.lang.t(G.LABELS[entry.feature]or entry.feature),235,235,235),
OF.lang.fill(word,OF.lang.t(G.tier_name(entry.needs))))
built.walk=true
local r,g,b=G.tier_color(entry.needs)
built.rightInk={r,g,b}
return panel.with_help(built,G.COVERS[entry.feature])
end
rows[#rows+1]=panel.with_help(panel.header_row(OF.lang.fill("It may (@)",
tostring(#may))),OF.lang.t("everything this rank reaches in this lobby"))
for _,entry in ipairs(may)do rows[#rows+1]=line(entry,"@ and up")end
rows[#rows+1]=panel.with_help(panel.header_row(OF.lang.fill("It may not (@)",
tostring(#bL))),OF.lang.t("and the rank each of these waits for"))
for _,entry in ipairs(bL)do rows[#rows+1]=line(entry,"needs @")end
rows[#rows+1]=panel.back_row()
return rows
end
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t(
"A rank may do everything the ranks below it may. This is what each one adds.")),
OF.lang.t("read down, and each rung is what that rank adds to the one under it"))
for _,bC in ipairs(G.ladder())do
rows[#rows+1]=panel.header_row(
string.upper(OF.lang.t(G.tier_name(bC.tier))))
if not bC.inUse then
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t(
"This lobby does not use this rung.")),
OF.lang.t("switched off on the rungs page, so nothing sits here"))
elseif#bC.adds==0 then
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t(
"Nothing of its own - it inherits the rung below.")),
OF.lang.t("a step on the ladder that opens nothing new in this lobby"))
else
for _,add in ipairs(bC.adds)do
local note=""
if add.fixed then
note=OF.lang.t("the way in")
elseif add.hostOnly then
note=OF.lang.t("host only")
elseif add.opens~=nil and add.opens[1]~=nil then
local bp=OF.lang.t(
G.LABELS[add.opens[1]]or add.opens[1])
note=OF.lang.fill("also @",
string.lower(string.sub(bp,1,1))
..string.sub(bp,2))
end
local built=panel.with_right(
panel.label_row(add.label,235,235,235),note)
built.walk=true
rows[#rows+1]=panel.with_help(built,
G.COVERS[add.feature])
end
end
end
rows[#rows+1]=panel.back_row()
return rows
end
function G.build_rungs_page(panel)
local rows={}
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t(
"Six rungs as this build ships. Both halves are yours to change.")),
OF.lang.t("how many ranks this lobby has, and what the lobby calls each of them"))
rows[#rows+1]=panel.with_help(panel.gated_confirm_row("permissions",
"resetrungs",OF.lang.t("Reset this page"),
255,140,90,function()
OF.util.report(G.reset_rungs())
end),
OF.lang.t("six rungs again, each under the name this build gives it"))
rows[#rows+1]=panel.header_row(OF.lang.t("Which rungs this lobby has"))
for _,tier in ipairs(OF.TIER_ORDER)do
local on=G.tier_in_use(tier)
local bf=G.OPTIONAL_TIERS[tier]==true
local text=panel.tick(on,OF.lang.t(G.RUNG_ID[tier]))
local built
if bf then
built=panel.gated_row("permissions",text,255,255,255,
function()
OF.util.report(G.set_tier_in_use(tier,not on))
end)
else
built=panel.label_row(text)
end
built=panel.level_right(built,on,
string.upper(OF.lang.t(G.tier_name(tier))))
rows[#rows+1]=panel.with_help(built,bf
and OF.lang.t("switch it off and everything on it moves to the rung above")
or OF.lang.t("every ladder has this one - it cannot be switched off"))
end
local names={}
for _,tier in ipairs(OF.TIER_ORDER)do
local cc=G.TIER_NAMES[tier]or{}
local bD=G.tier_label(tier)
if bD==""then bD=OF.lang.t("no tag")end
local named=panel.with_help(panel.with_right(
panel.gated_row("permissions",
OF.lang.fill("What @ is called",
string.lower(OF.lang.t(G.RUNG_ID[tier]))),
255,255,255,function()
OF.util.report(G.cycle_tier_name(tier))
end),
bD),
OF.lang.fill("one of @ this lobby can call it, everywhere the rank is drawn",
tostring(#cc)))
named.popKeeps=true
names[#names+1]=named
end
if type(panel.pop_row)=="function"and#names>1 then
rows[#rows+1]=panel.with_help(panel.pop_row(OF.lang.t("Rename a rung..."),names),
OF.lang.t("what each rung is called, everywhere the rank is drawn"))
else
for _,r in ipairs(names)do rows[#rows+1]=r end
end
rows[#rows+1]=panel.back_row()
return rows
end
function G.build_shields_page(panel)
local rows={}
local aU=panel.with_help(panel.label_row(OF.lang.t(
"Rank says what somebody may do. This says what may be done to them.")),
OF.lang.t("press a name to put them out of a moderator's reach; Z brings them back"))
aU.walk=true
rows[#rows+1]=aU
rows[#rows+1]=panel.with_help(
panel.header_row(OF.lang.t("Everybody here")),
OF.lang.t("the lobby as it stands, and who a moderator may not act on"))
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local own=G.tier(li)
local aV=G.shield(li)
local name=tostring(entry.np~=nil and entry.np.name or li)
if OF.util.is_host_player(li)then
rows[#rows+1]=panel.with_help(panel.with_right(
panel.label_row(name),
OF.lang.t("out of reach")),
OF.lang.t("the host is not somebody anybody in the lobby can act on"))
else
local built=panel.host_row("ranks",
panel.tick(aV~=own,name),255,255,255,
function()
OF.util.report(G.cycle_shield(li,1))
end)
if built.action~=nil then
built.altAction=function()
OF.util.report(G.cycle_shield(li,-1))
end
built.altPad=true
built.altLabel="back"
end
built=panel.level_right(built,aV~=own,
OF.lang.t(G.tier_name(aV)))
rows[#rows+1]=panel.with_help(built,aV~=own
and OF.lang.fill("only somebody above the rung on the right can act on @",name)
or OF.lang.fill("@ can be acted on by anybody who outranks them, which is the ladder as it stands",name))
end
end
rows[#rows+1]=panel.with_help(
panel.header_row(OF.lang.t("The host's own record")),
OF.lang.t("protections outlive a session, so this is where the ones nobody is standing in show up"))
local bg=OF.lang.fill("Put everybody back behind their own rank (@)",
tostring(G.shielded_count()))
local function b8()
local ok,b9=G.lift_all_shields()
OF.util.report(ok,b9)
end
rows[#rows+1]=panel.with_help(OF.util.is_host()
and panel.gated_confirm_row("ranks","liftshields",bg,255,140,90,b8)
or panel.host_row("ranks",bg,255,140,90,b8),
OF.lang.t("every protection this lobby is holding, including players who have gone home"))
rows[#rows+1]=panel.back_row()
return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
G.migrate()
G.publish()
end)
