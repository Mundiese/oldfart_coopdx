local bj=OF.bind("is_game_paused",false)
OF=OF or{}
OF.costumes=OF.costumes or{}
local G=OF.costumes
local aw="ofCostume"
G.ROW_KEY=aw
local aA="-"
G.NONE=aA
local aT="costume"
local bG="costumefav"
local bq="costumeroll"
local b6={
{
key="heroes",name="Heroes",
blurb="the five the game ships, and two it does not let you be",
items={
{key="mario",name="Mario",model=E_MODEL_MARIO},
{key="luigi",name="Luigi",model=E_MODEL_LUIGI},
{key="wario",name="Wario",model=E_MODEL_WARIO},
{key="waluigi",name="Waluigi",model=E_MODEL_WALUIGI},
{key="toad",name="Toad",model=E_MODEL_TOAD_PLAYER},
{key="peach",name="Peach",model=E_MODEL_PEACH},
{key="yoshi",name="Yoshi",model=E_MODEL_YOSHI},
},
},
{
key="friends",name="Friends",
blurb="the ones that do not want a fight",
items={
{key="koopa",name="Koopa",model=E_MODEL_KOOPA_WITH_SHELL},
{key="buddy",name="Bob-omb Buddy",model=E_MODEL_BOBOMB_BUDDY},
{key="penguin",name="Penguin",model=E_MODEL_PENGUIN},
{key="ukiki",name="Ukiki",model=E_MODEL_UKIKI},
{key="dorrie",name="Dorrie",model=E_MODEL_DORRIE},
{key="hoot",name="Hoot",model=E_MODEL_HOOT},
{key="lakitu",name="Lakitu",model=E_MODEL_LAKITU},
{key="mips",name="MIPS",model=E_MODEL_MIPS},
{key="butterfly",name="Butterfly",model=E_MODEL_BUTTERFLY},
{key="castletoad",name="Castle Toad",model=E_MODEL_TOAD},
{key="birds",name="Birds",model=E_MODEL_BIRDS},
},
},
{
key="enemies",name="Enemies",
blurb="everything in the game that has ever knocked you off something",
items={
{key="goomba",name="Goomba",model=E_MODEL_GOOMBA},
{key="koopabare",name="Koopa without shell",model=E_MODEL_KOOPA_WITHOUT_SHELL},
{key="bobomb",name="Black Bob-omb",model=E_MODEL_BLACK_BOBOMB},
{key="spiny",name="Spiny",model=E_MODEL_SPINY},
{key="spinyball",name="Spiny ball",model=E_MODEL_SPINY_BALL},
{key="flyguy",name="Fly Guy",model=E_MODEL_FLYGUY},
{key="chuckya",name="Chuckya",model=E_MODEL_CHUCKYA},
{key="amp",name="Amp",model=E_MODEL_AMP},
{key="thwomp",name="Thwomp",model=E_MODEL_THWOMP},
{key="whomp",name="Whomp",model=E_MODEL_WHOMP},
{key="montymole",name="Monty Mole",model=E_MODEL_MONTY_MOLE},
{key="pokey",name="Pokey head",model=E_MODEL_POKEY_HEAD},
{key="piranha",name="Piranha Plant",model=E_MODEL_PIRANHA_PLANT},
{key="bulletbill",name="Bullet Bill",model=E_MODEL_BULLET_BILL},
{key="chomp",name="Chain Chomp",model=E_MODEL_CHAIN_CHOMP},
{key="heaveho",name="Heave-Ho",model=E_MODEL_HEAVE_HO},
{key="snufit",name="Snufit",model=E_MODEL_SNUFIT},
{key="scuttlebug",name="Scuttlebug",model=E_MODEL_SCUTTLEBUG},
{key="swoop",name="Swoop",model=E_MODEL_SWOOP},
{key="spindrift",name="Spindrift",model=E_MODEL_SPINDRIFT},
{key="blizzard",name="Mr. Blizzard",model=E_MODEL_MR_BLIZZARD},
{key="klepto",name="Klepto",model=E_MODEL_KLEPTO},
{key="moneybag",name="Moneybag",model=E_MODEL_MONEYBAG},
{key="lakituenemy",name="Enemy Lakitu",model=E_MODEL_ENEMY_LAKITU},
{key="bully",name="Bully",model=E_MODEL_BULLY},
{key="chillbully",name="Chill Bully",model=E_MODEL_CHILL_BULLY},
{key="tweester",name="Tweester",model=E_MODEL_TWEESTER},
{key="blizzardhid",name="Mr. Blizzard hiding",model=E_MODEL_MR_BLIZZARD_HIDDEN},
},
},
{
key="ghosts",name="Ghosts",
blurb="Big Boo's Haunt, which is furniture as much as it is ghosts",
items={
{key="boo",name="Boo",model=E_MODEL_BOO},
{key="mri",name="Mr. I",model=E_MODEL_MR_I},
{key="piano",name="Mad piano",model=E_MODEL_MAD_PIANO},
{key="chair",name="Haunted chair",model=E_MODEL_HAUNTED_CHAIR},
{key="bookend",name="Bookend",model=E_MODEL_BOOKEND},
{key="cage",name="Haunted cage",model=E_MODEL_HAUNTED_CAGE},
},
},
{
key="bosses",name="Bosses",
blurb="the big ones, at exactly the size the game draws them",
items={
{key="bowser",name="Bowser",model=E_MODEL_BOWSER},
{key="kingbobomb",name="King Bob-omb",model=E_MODEL_KING_BOBOMB},
{key="bigbully",name="Big Bully",model=E_MODEL_BULLY_BOSS},
{key="bigchill",name="Big Chill Bully",model=E_MODEL_BIG_CHILL_BULLY},
{key="wiggler",name="Wiggler head",model=E_MODEL_WIGGLER_HEAD},
{key="eyerok",name="Eyerok's hand",model=E_MODEL_EYEROK_LEFT_HAND},
{key="eyerokright",name="Eyerok's other hand",model=E_MODEL_EYEROK_RIGHT_HAND},
{key="blargg",name="Blargg",model=E_MODEL_BLARGG},
},
},
{
key="water",name="In the water",
blurb="Jolly Roger Bay and Dire Dire Docks, on dry land if you like",
items={
{key="sushi",name="Sushi",model=E_MODEL_SUSHI},
{key="manta",name="Manta ray",model=E_MODEL_MANTA_RAY},
{key="unagi",name="Unagi",model=E_MODEL_UNAGI},
{key="bubba",name="Bubba",model=E_MODEL_BUBBA},
{key="bub",name="Bub",model=E_MODEL_BUB},
{key="cyanfish",name="Cyan fish",model=E_MODEL_CYAN_FISH},
{key="fish",name="Fish",model=E_MODEL_FISH},
{key="clam",name="Clam shell",model=E_MODEL_CLAM_SHELL},
{key="skeeter",name="Skeeter",model=E_MODEL_SKEETER},
{key="watermine",name="Water mine",model=E_MODEL_WATER_MINE},
{key="seaweed",name="Seaweed",model=E_MODEL_SEAWEED},
{key="waterbomb",name="Water bomb",model=E_MODEL_WATER_BOMB},
},
},
{
key="things",name="Things",
blurb="props, and the reason a room full of crates is funny",
items={
{key="crate",name="Breakable box",model=E_MODEL_BREAKABLE_BOX},
{key="cratesmall",name="Small breakable box",model=E_MODEL_BREAKABLE_BOX_SMALL},
{key="metalbox",name="Metal box",model=E_MODEL_METAL_BOX},
{key="exbox",name="Exclamation box",model=E_MODEL_EXCLAMATION_BOX},
{key="shell",name="Koopa shell",model=E_MODEL_KOOPA_SHELL},
{key="bowlingball",name="Bowling ball",model=E_MODEL_BOWLING_BALL},
{key="yoshiegg",name="Yoshi egg",model=E_MODEL_YOSHI_EGG},
{key="star",name="Star",model=E_MODEL_STAR},
{key="starghost",name="Transparent star",model=E_MODEL_TRANSPARENT_STAR},
{key="key",name="Bowser key",model=E_MODEL_BOWSER_KEY},
{key="chest",name="Treasure chest",model=E_MODEL_TREASURE_CHEST_BASE},
{key="metalball",name="Metallic ball",model=E_MODEL_METALLIC_BALL},
{key="marble",name="Purple marble",model=E_MODEL_PURPLE_MARBLE},
{key="sphere",name="Yellow sphere",model=E_MODEL_YELLOW_SPHERE},
{key="cannon",name="Cannon barrel",model=E_MODEL_CANNON_BARREL},
{key="signpost",name="Wooden signpost",model=E_MODEL_WOODEN_SIGNPOST},
{key="post",name="Wooden post",model=E_MODEL_WOODEN_POST},
{key="flag",name="Koopa flag",model=E_MODEL_KOOPA_FLAG},
{key="platform",name="Checkerboard platform",model=E_MODEL_CHECKERBOARD_PLATFORM},
{key="purpleswitch",name="Purple switch",model=E_MODEL_PURPLE_SWITCH},
{key="capswitch",name="Cap switch",model=E_MODEL_CAP_SWITCH},
{key="coinswitch",name="Blue coin switch",model=E_MODEL_BLUE_COIN_SWITCH},
{key="boxoutline",name="Box outline",model=E_MODEL_EXCLAMATION_BOX_OUTLINE},
{key="cannonbase",name="Cannon base",model=E_MODEL_CANNON_BASE},
{key="chestlid",name="Treasure chest lid",model=E_MODEL_TREASURE_CHEST_LID},
{key="trampoline",name="Trampoline top",model=E_MODEL_TRAMPOLINE},
{key="spring",name="Trampoline spring",model=E_MODEL_TRAMPOLINE_CENTER},
{key="springbase",name="Trampoline base",model=E_MODEL_TRAMPOLINE_BASE},
{key="smallkey",name="Small key",model=E_MODEL_BETA_BOO_KEY},
{key="switchbase",name="Cap switch base",model=E_MODEL_CAP_SWITCH_BASE},
{key="bomb",name="Bomb",model=E_MODEL_BOWSER_BOMB},
{key="error",name="Error model",model=E_MODEL_ERROR_MODEL},
},
},
{
key="caps",name="Caps you become",
blurb="a hat with legs, which is smaller than it sounds",
items={
{key="mariocap",name="Mario's cap",model=E_MODEL_MARIOS_CAP},
{key="wingcap",name="Mario's wing cap",model=E_MODEL_MARIOS_WING_CAP},
{key="metalcap",name="Mario's metal cap",model=E_MODEL_MARIOS_METAL_CAP},
{key="wingmetal",name="Mario's winged metal cap",model=E_MODEL_MARIOS_WINGED_METAL_CAP},
{key="luigicap",name="Luigi's cap",model=E_MODEL_LUIGIS_CAP},
{key="luigiwing",name="Luigi's wing cap",model=E_MODEL_LUIGIS_WING_CAP},
{key="luigimetal",name="Luigi's metal cap",model=E_MODEL_LUIGIS_METAL_CAP},
{key="luigiwingmetal",name="Luigi's winged metal cap",model=E_MODEL_LUIGIS_WINGED_METAL_CAP},
{key="toadcap",name="Toad's cap",model=E_MODEL_TOADS_CAP},
{key="toadwing",name="Toad's wing cap",model=E_MODEL_TOADS_WING_CAP},
{key="toadmetal",name="Toad's metal cap",model=E_MODEL_TOADS_METAL_CAP},
{key="waluigicap",name="Waluigi's cap",model=E_MODEL_WALUIGIS_CAP},
{key="waluigiwing",name="Waluigi's wing cap",model=E_MODEL_WALUIGIS_WING_CAP},
{key="waluigimetal",name="Waluigi's metal cap",model=E_MODEL_WALUIGIS_METAL_CAP},
{key="waluigiwingmetal",name="Waluigi's winged metal cap",model=E_MODEL_WALUIGIS_WINGED_METAL_CAP},
{key="wariocap",name="Wario's cap",model=E_MODEL_WARIOS_CAP},
{key="wariowing",name="Wario's wing cap",model=E_MODEL_WARIOS_WING_CAP},
{key="wariometal",name="Wario's metal cap",model=E_MODEL_WARIOS_METAL_CAP},
{key="wariowingmetal",name="Wario's winged metal cap",model=E_MODEL_WARIOS_WINGED_METAL_CAP},
},
},
{
key="scenery",name="Scenery",
blurb="the level itself, walking about",
items={
{key="tree",name="Bubbly tree",model=E_MODEL_BUBBLY_TREE},
{key="snowtree",name="Snow tree",model=E_MODEL_SNOW_TREE},
{key="palmtree",name="Palm tree",model=E_MODEL_PALM_TREE},
{key="spikytree",name="Courtyard spiky tree",model=E_MODEL_COURTYARD_SPIKY_TREE},
{key="castledoor",name="Castle door",model=E_MODEL_CASTLE_CASTLE_DOOR},
{key="haunteddoor",name="Haunted door",model=E_MODEL_BBH_HAUNTED_DOOR},
{key="woodendoor",name="Wooden door",model=E_MODEL_HMC_WOODEN_DOOR},
{key="metaldoor",name="Metal door",model=E_MODEL_HMC_METAL_DOOR},
{key="hazydoor",name="Hazy maze door",model=E_MODEL_HMC_HAZY_MAZE_DOOR},
{key="door0",name="Castle door, no stars",model=E_MODEL_CASTLE_DOOR_0_STARS},
{key="door1",name="Castle door, one star",model=E_MODEL_CASTLE_DOOR_1_STAR},
{key="door3",name="Castle door, three stars",model=E_MODEL_CASTLE_DOOR_3_STARS},
{key="keydoor",name="Key door",model=E_MODEL_CASTLE_KEY_DOOR},
{key="cabindoor",name="Cabin door",model=E_MODEL_CCM_CABIN_DOOR},
{key="pipe",name="Warp pipe",model=E_MODEL_BITS_WARP_PIPE},
},
},
}
G.GROUPS={}
G.BY_KEY={}
G.LIST={}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return G.LIST end)
for _,group in ipairs(b6)do
local kept={}
for _,a1 in ipairs(group.items)do
if type(a1.model)=="number"and a1.model>0 then
a1.group=group.key
kept[#kept+1]=a1
G.BY_KEY[a1.key]=a1
G.LIST[#G.LIST+1]=a1
end
end
if#kept>0 then
G.GROUPS[#G.GROUPS+1]={
key=group.key,name=group.name,blurb=group.blurb,items=kept,
}
end
end
function G.count()
return#G.LIST
end
function G.group_of(key)
for _,group in ipairs(G.GROUPS)do
if group.key==key then return group end
end
return nil
end
function G.find(text)
if text==nil then return nil end
local a4=string.lower(tostring(text))
if a4==""then return nil end
if G.BY_KEY[a4]~=nil then return G.BY_KEY[a4]end
for _,cw in ipairs(G.LIST)do
if string.lower(cw.name)==a4 then return cw end
end
return nil
end
function G.random_key(cq)
local n=#G.LIST
if n==0 then return nil end
if n==1 then return G.LIST[1].key end
for _=1,12 do
local key=G.LIST[math.random(n)].key
if key~=cq then return key end
end
return G.LIST[math.random(n)].key
end
G.LOOK_LISTS={
"OBJ_LIST_EXT","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_GENACTOR",
"OBJ_LIST_PUSHABLE","OBJ_LIST_LEVEL","OBJ_LIST_DEFAULT",
"OBJ_LIST_SURFACE","OBJ_LIST_POLELIKE","OBJ_LIST_SPAWNER",
"OBJ_LIST_UNIMPORTANT",
}
G.LOOK_AHEAD=220
G.LOOK_REACH=420
G.BY_MODEL={}
for _,cb in ipairs(G.LIST)do
if G.BY_MODEL[cb.model]==nil then
G.BY_MODEL[cb.model]=cb
end
end
function G.in_your_sights(m)
m=m or(gMarioStates~=nil and gMarioStates[0]or nil)
if m==nil or m.pos==nil then return nil end
if OF.util.binding("obj_get_first")==nil then return nil end
if OF.util.binding("obj_get_next")==nil then return nil end
local yaw=(m.faceAngle~=nil and tonumber(m.faceAngle.y))or 0
local at={
x=m.pos.x+sins(yaw)*G.LOOK_AHEAD,
y=m.pos.y,
z=m.pos.z+coss(yaw)*G.LOOK_AHEAD,
}
local best,aJ=nil,G.LOOK_REACH*G.LOOK_REACH
for _,name in ipairs(G.LOOK_LISTS)do
local list=_G[name]
if type(list)=="number"then
local object=obj_get_first(list)
local guard=0
while object~=nil and guard<512 do
if object.activeFlags~=0 then
local dx=(object.oPosX or 0)-at.x
local dy=(object.oPosY or 0)-at.y
local dz=(object.oPosZ or 0)-at.z
local square=dx*dx+dy*dy+dz*dz
if square<aJ then
local model=OF.util.optional(
"obj_get_model_id_extended",nil,object)
local cx=model~=nil and G.BY_MODEL[model]
or nil
if cx~=nil then best,aJ=cx,square end
end
end
object=obj_get_next(object)
guard=guard+1
end
end
end
return best,best~=nil and math.sqrt(aJ)or nil
end
local O={}
local ae={}
local aX=12
G.FAV_MAX=aX
local function ay()
OF.util.store(bG,table.concat(O,","))
end
function G.favourites()
local out={}
for _,key in ipairs(O)do
local entry=G.BY_KEY[key]
if entry~=nil then out[#out+1]=entry end
end
return out
end
function G.is_favourite(key)
return key~=nil and ae[key]==true
end
function G.toggle_favourite(key)
if key==nil or G.BY_KEY[key]==nil then
return false,"There is no costume by that name."
end
if ae[key]then
ae[key]=nil
for i=#O,1,-1 do
if O[i]==key then table.remove(O,i)end
end
ay()
return true,false
end
if#O>=aX then
return false,OF.lang.fill("You can keep @ at a time.",aX)
end
O[#O+1]=key
ae[key]=true
ay()
return true,true
end
local function az()
O={}
ae={}
local br=OF.store.load(bG,"")
if br==nil or br==""then return end
for piece in string.gmatch(br,"[^,]+")do
if not ae[piece]and#O<aX then
O[#O+1]=piece
ae[piece]=true
end
end
end
G.load_favourites=az
local aF=false
function G.rolling()
return aF
end
function G.set_rolling(on)
aF=(on==true)
OF.util.store(bq,aF and"1"or"")
return true
end
local aK="ofRoomCostume"
G.ROOM_KEY=aK
function G.room_key()
local key=gGlobalSyncTable[aK]
if key==nil or key==""then return nil end
if G.BY_KEY[key]==nil then return nil end
return key
end
function G.room_on(key)
return key~=nil and G.room_key()==key
end
function G.room_any()
return G.room_key()~=nil
end
local aG=false
local function aL()
if aG then return end
if not OF.util.asks(OF.net,"register_action")then return end
aG=true
OF.net.register_action("roomcostume","costume_other",
function(_,_,_,key)
if not OF.util.is_host()then return false,"Only the host."end
return G.write_room(tostring(key or""))
end)
end
function G.write_room(key)
if key==nil or key==""then
if not OF.util.publish(aK,"")then
return false,"The lobby would not take that."
end
return true
end
if G.BY_KEY[key]==nil then
return false,"There is no costume by that name."
end
if not OF.util.publish(aK,key)then
return false,"The lobby would not take that."
end
return true
end
function G.set_room(key)
if not OF.perms.can("costume_other")then
return false,"Your rank cannot set the lobby's costume. ("
..OF.perms.tier_name(OF.perms.required("costume_other")).."+)"
end
if key~=nil and key~=""and G.BY_KEY[key]==nil then
return false,"There is no costume by that name."
end
aL()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roomcostume",0,0,key or"")
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room(key)
end
function G.clear_room()
if G.room_facing()then G.set_room_facing(false)end
return G.set_room(nil)
end
function G.mine_choice(bJ)
local s=gPlayerSyncTable[bJ]
if s==nil then return nil end
local key=s[aw]
if key==nil or key==""then return nil end
local room=G.room_key()
if key==aA then
if room==nil then return nil end
return aA
end
if G.BY_KEY[key]==nil then return nil end
if key==room then return nil end
return key
end
function G.mine_state(bK,key)
local choice=G.mine_choice(bK)
if choice==nil then return nil end
if choice==key then return true end
if G.room_on(key)then return false end
return nil
end
function G.settled_choice(choice)
local room=G.room_key()
if choice==nil or choice==""then return nil end
if choice==aA then
if room==nil then return nil end
return aA
end
if G.BY_KEY[choice]==nil then return nil end
if choice==room then return nil end
return choice
end
function G.worn(bL)
local s=gPlayerSyncTable[bL]
if s==nil then return nil end
local key=s[aw]
if key~=nil and key~=""then
if key==aA then return nil end
if G.BY_KEY[key]~=nil then return key end
end
return G.room_key()
end
function G.name_worn(bM)
local key=G.worn(bM)
if key==nil then return nil end
return G.BY_KEY[key].name
end
function G.routed()
if not OF.util.asks(OF.charselect,"can_dress")then return false end
return OF.charselect.can_dress()
end
function G.blocked()
if not OF.util.asks(OF.charselect,"present")then return false end
if not OF.charselect.present()then return false end
return not G.routed()
end
function G.round_hides(bN)
return not OF.groups.affects(bN)
end
function G.suppressed(bO)
return G.round_hides(bO)
end
function G.in_force(aM)
local key=G.worn(aM)
if key==nil then return nil,false end
if G.suppressed(aM)then return nil,false end
return key,G.mine_choice(aM)==key
end
function G.round_model(bP)
if G.blocked()then return nil end
local cV=OF.gamemodes
if cV==nil or not OF.util.asks(cV,"current")or not OF.util.asks(cV,"is_running")then return nil end
if not cV.is_running()then return nil end
local mode=cV.current()
if mode==nil or type(mode.dress)~="function"then return nil end
local ok,model=pcall(mode.dress,bP)
if not ok or type(model)~="number"then return nil end
return model
end
function G.own_body(bQ)
local cW=OF.gamemodes
if cW==nil or not OF.util.asks(cW,"current")or not OF.util.asks(cW,"is_running")then return false end
if not cW.is_running()then return false end
local mode=cW.current()
if mode==nil or mode.ownBody==nil then return false end
if type(mode.ownBody)~="function"then return mode.ownBody==true end
local ok,yes=pcall(mode.ownBody,bQ)
return ok and yes==true
end
function G.model_for(bR)
if G.blocked()then return nil end
local key=G.in_force(bR)
if key==nil then return nil end
return G.BY_KEY[key].model
end
function G.head_is_covered(a5)
if G.suppressed(a5)then return true end
return G.model_for(a5)~=nil
end
local U={}
local al=false
local ao=false
function G.forget_faces()
U={}
al=false
end
function G.note_blocked()
if ao then return false end
ao=true
OF.notify.show("This build of Character Select has no way to show a costume",
"warn",7)
return true
end
local function bs()
if al then return false end
al=true
OF.notify.show("This build cannot read your model, so it will not change it",
"warn",6)
return true
end
local bt=false
local aU
local function bD()
local hiding=G.round_hides()
if hiding==bt then return false end
bt=hiding
if not hiding then
if not aF then return false end
local was=G.mine_choice(0)
if was==nil or was==aA then return false end
if not OF.perms.can("costume_self")then return false end
local key=G.random_key(was)
if key==nil or key==was then return false end
G.set_mine(key)
OF.notify.show("A new face for the next round: @","info",6,
G.BY_KEY[key].name)
return true
end
if G.worn(0)==nil then return false end
OF.notify.show("Costumes are off for the round - yours comes back at the end",
"info",6)
return true
end
local function P(bS)
if OF.util.asks(OF.teams,"repaint")then OF.teams.repaint(bS)end
end
local aB={
tree=true,snowtree=true,palmtree=true,spikytree=true,
mri=true,bowlingball=true,metalball=true,sphere=true,
marble=true,pokey=true,yoshiegg=true,
}
G.BILLBOARDED=aB
G.CAM_FOLLOWING={tree=true,snowtree=true,palmtree=true,spikytree=true}
local R="ofFacing"
G.FACING_KEY=R
G.FACING_FLAT="flat"
function G.facing_held(bT)
local row=gPlayerSyncTable[bT]
if row==nil then return false end
local cy=row[R]
return cy==true or cy==G.FACING_FLAT
end
function G.facing_kind(bU)
local row=gPlayerSyncTable[bU]
if row==nil then return nil end
local cc=row[R]
if cc==G.FACING_FLAT then return G.FACING_FLAT end
if cc==true then return true end
if G.room_facing()and cc~=false then return true end
return nil
end
G.ROOM_FACING_KEY="ofRoomFacing"
function G.room_facing()
return gGlobalSyncTable[G.ROOM_FACING_KEY]==true
end
function G.write_room_facing(on)
if not OF.util.is_host()then return false,"Only the host."end
if not OF.util.publish(G.ROOM_FACING_KEY,on==true)then
return false,"The lobby would not take that."
end
return true
end
function G.set_room_facing(on)
if not OF.perms.can("costume_other")then
return false,"Your rank cannot set the lobby's costume. ("
..OF.perms.tier_name(OF.perms.required("costume_other")).."+)"
end
if OF.util.asks(OF.net,"register_action")and not G.facingRegistered then
G.facingRegistered=true
OF.net.register_action("roomfacing","costume_other",function(_,_,_,on)
return G.write_room_facing(tostring(on)=="1")
end)
end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roomfacing",0,0,on and"1"or"0")
end
return G.write_room_facing(on)
end
function G.toggle_facing_mine()
local row=gPlayerSyncTable[0]
local bV=nil
if row~=nil then bV=row[R]end
if bV==true or bV==G.FACING_FLAT then
if not G.room_facing()then
return OF.util.publish_row(0,R,nil)
end
return OF.util.publish_row(0,R,false)
end
if bV==false and G.room_facing()then
return OF.util.publish_row(0,R,nil)
end
return OF.util.publish_row(0,R,true)
end
function G.reset_mine()
if G.facing_kind(0)==nil then return false end
OF.util.publish_row(0,R,nil)
return true
end
function G.set_facing(on)
if on==G.FACING_FLAT then
return OF.util.publish_row(0,R,G.FACING_FLAT)
end
return OF.util.publish_row(0,R,on==true)
end
function G.cycle_facing()
local now=G.facing_kind(0)
if now==nil then return G.set_facing(true)end
if now==true then return G.set_facing(G.FACING_FLAT)end
return G.set_facing(false)
end
function G.facing_name(bW)
local now=G.facing_kind(bW)
if now==G.FACING_FLAT then return"flat"end
if now==true then return"upright"end
return"off"
end
local aV={}
function G.vanilla_turn()
if OF.util.optional("camera_config_is_free_cam_enabled",false)==true then
return true
end
if OF.util.optional("get_first_person_enabled",false)==true then
return true
end
return G.FACING_FLAT
end
function G.turn_reaches(bX)
local m=gMarioStates[bX]
local cO=m~=nil and m.marioObj or nil
local header=cO~=nil and cO.header or nil
local cP=header~=nil and header.gfx or nil
local shared=cP~=nil and cP.sharedChild or nil
if shared==nil then return true end
local cj=shared.extraFlags
if type(cj)~="number"then return true end
local b7=GRAPH_EXTRA_FORCE_3D
if type(b7)~="number"then return true end
return not OF.util.has_flag(cj,b7)
end
function G.facing_level(a6)
local kind=G.facing_kind(a6)
if kind==nil then return nil end
local cd="Upright, like a tree"
if kind==G.FACING_FLAT then cd="Flat, like a coin"end
if not G.turn_reaches(a6)then
return cd..", but your model pack is holding it still"
end
return cd
end
local function aC(a7,key)
local bY=G.facing_kind(a7)
if key~=nil and aB[key]then
if bY==G.FACING_FLAT then return bY end
if not G.CAM_FOLLOWING[key]then return G.FACING_FLAT end
return G.vanilla_turn()
end
if bY==nil then return nil end
if G.round_hides(a7)then return nil end
return bY
end
G.turn_wanted=aC
local function bE(m,key)
local cz=m.marioObj
local header=cz.header
local cQ=header~=nil and header.gfx or nil
local am=cQ~=nil and cQ.node or nil
if am==nil then return end
local ap=m.playerIndex
local cA=aC(ap,key)
if cA~=nil then
if cA==G.FACING_FLAT then
if type(am.flags)=="number"
and OF.util.has_flag(am.flags,GRAPH_RENDER_CYLBOARD)then
am.flags=am.flags-GRAPH_RENDER_CYLBOARD
end
OF.util.optional("obj_set_billboard",nil,cz)
else
if type(am.flags)=="number"
and OF.util.has_flag(am.flags,GRAPH_RENDER_BILLBOARD)then
am.flags=am.flags-GRAPH_RENDER_BILLBOARD
end
OF.util.optional("obj_set_cylboard",nil,cz)
end
aV[ap]=true
return
end
if aV[ap]==nil then return end
aV[ap]=nil
if type(am.flags)~="number"then return end
for _,cB in ipairs({GRAPH_RENDER_CYLBOARD,GRAPH_RENDER_BILLBOARD})do
if OF.util.has_flag(am.flags,cB)then
am.flags=am.flags-cB
end
end
end
function G.forget_facing(a8)
if a8==nil then
aV={}
else
aV[a8]=nil
end
end
local aN={}
local function bu(m,cr)
local ck=m.marioObj
local ai=m.playerIndex
if cr then
if aN[ai]==nil then aN[ai]=ck.oOpacity or 0 end
if ck.oOpacity~=255 then ck.oOpacity=255 end
return
end
if aN[ai]==nil then return end
local was=aN[ai]
aN[ai]=nil
ck.oOpacity=was
end
local bw=150
local bZ=4
local cC={
yoshi=true,koopa=true,koopabare=true,buddy=true,bobomb=true,
lakitu=true,lakituenemy=true,goomba=true,pokey=true,ukiki=true,
}
local a2={
amp=1,
cratesmall=1,
}
local ag={}
local function a9(m,cs,key)
local bH=m.marioObj
local ab=m.playerIndex
if not cs then
if ag[ab]==nil then return end
local was=ag[ab]
ag[ab]=nil
bH.oAnimState=was
return
end
local fixed=a2[key]
if fixed==nil and not cC[key]then return end
if ag[ab]==nil then ag[ab]=bH.oAnimState or 0 end
if fixed~=nil then
if bH.oAnimState~=fixed then bH.oAnimState=fixed end
return
end
local t=OF.util.optional("get_global_timer",0)or 0
local phase=(t+ab*53)%bw
local want=(phase<bZ)and 1 or 0
if bH.oAnimState~=want then bH.oAnimState=want end
end
function G.forget_anim_state(ba)
if ba==nil then
ag={}
else
ag[ba]=nil
end
end
local function bb(m,ct)
if not ct then return end
if(m.squishTimer or 0)==0 and(m.bounceSquishTimer or 0)==0 then return end
local wanted=1.0
if OF.util.asks(OF.cheats,"wanted_scale_for")then
wanted=tonumber(OF.cheats.wanted_scale_for(m.playerIndex))or 1.0
end
local scale=m.marioObj.header.gfx.scale
if scale.x~=wanted or scale.y~=wanted or scale.z~=wanted then
scale.x,scale.y,scale.z=wanted,wanted,wanted
end
end
local a_
do
local bx=ACT_FLAG_SHORT_HITBOX or 0x00008000
local ce=ACT_FLAG_AIR or 0x00000800
local b8=ACT_LONG_JUMP or 0x03000888
local bz=ACT_GROUND_POUND or 0x008008A9
local aZ=ACT_GROUND_POUND_LAND or 0x0080023C
local ax={}
local b_=1000.0
local cD={
{flag=bx,wide=1.20,tall=0.62},
{action=aZ,wide=1.30,tall=0.55},
{action=bz,state=1,wide=1.14,tall=0.78},
{depth=b_,wide=1.10,tall=0.86},
{action=b8,wide=0.86,tall=1.18},
}
local function cf(m)
local bA=m.action
for _,rule in ipairs(cD)do
local cl
if rule.flag~=nil then
cl=OF.util.has_flag(bA,rule.flag)
elseif rule.action~=nil then
cl=bA==rule.action
and(rule.state==nil or m.actionState==rule.state)
else
local cR=m.pos
cl=cR~=nil
and OF.util.has_flag(bA,ce)
and((m.peakHeight or 0)-(cR.y or 0))>rule.depth
end
if cl then return rule.wide,rule.tall end
end
return nil
end
function a_(m,cu)
local aj=m.playerIndex
local base=1.0
if OF.util.asks(OF.cheats,"wanted_scale_for")then
base=tonumber(OF.cheats.wanted_scale_for(aj))or 1.0
end
local wide,cE
if cu then
if(m.squishTimer or 0)~=0 or(m.bounceSquishTimer or 0)~=0 then
ax[aj]=nil
return
end
wide,cE=cf(m)
end
local scale=m.marioObj.header.gfx.scale
if wide==nil then
if ax[aj]==nil then return end
ax[aj]=nil
if(m.squishTimer or 0)~=0 or(m.bounceSquishTimer or 0)~=0 then
return
end
if scale.x~=base or scale.y~=base or scale.z~=base then
scale.x,scale.y,scale.z=base,base,base
end
return
end
ax[aj]=true
local bd,b9=base*wide,base*cE
if scale.x~=bd or scale.y~=b9 or scale.z~=bd then
scale.x,scale.y,scale.z=bd,b9,bd
end
end
function G.shape_held(b0)
return ax[b0]==true
end
function G.forget_squash(bf)
if bf==nil then
ax={}
else
ax[bf]=nil
end
end
end
function G.squashes(key)
if key==nil then return false end
return aB[key]==true or G.HEROES[key]==true
end
G.HEROES={mario=true,luigi=true,wario=true,waluigi=true,toad=true}
function G.forget_opacity(bg)
if bg==nil then
aN={}
else
aN[bg]=nil
end
end
local aD,aH
do
local bB={
star={yaw=0x800},
starghost={yaw=0x800},
shell={yaw=0x1000},
key={yaw=0x400},
smallkey={yaw=0x200,roll=0x200},
tweester={yaw=0x2C00},
}
G.MOTION=bB
function G.motion_of(key)
if key==nil then return nil end
return bB[key]
end
local X={}
local aa={}
local aI={}
local function cv(bh,bC)
local phase=X[bh]
if phase==nil then
phase={yaw=0,pitch=0,roll=0}
X[bh]=phase
end
phase.yaw=(phase.yaw+(bC.yaw or 0))%0x10000
phase.pitch=(phase.pitch+(bC.pitch or 0))%0x10000
phase.roll=(phase.roll+(bC.roll or 0))%0x10000
return phase
end
function G.motion_phase(b1)
return X[b1]
end
function aD(m)
if m==nil or m.marioObj==nil then return end
local N=m.playerIndex
local cF=m.marioObj
local key=G.worn(N)
if key~=nil and(G.blocked()or G.suppressed(N)
or G.BY_KEY[key].model==nil)then
key=nil
end
local bi=key~=nil and bB[key]or nil
local turning=aC(N,key)~=nil
if bi==nil and not turning then
if aa[N]==nil then return end
cF.hookRender=aa[N]
aa[N]=nil
X[N]=nil
aI[N]=nil
return
end
if aa[N]==nil then
aa[N]=cF.hookRender or 0
end
cF.hookRender=1
aI[N]=turning or(bi~=nil)or nil
if bi~=nil then
cv(N,bi)
else
X[N]=nil
end
end
function aH(cG)
if cG==nil then return end
for aq=0,MAX_PLAYERS-1 do
local phase=X[aq]
if phase~=nil or aI[aq]then
local m=gMarioStates[aq]
local mine=m~=nil and m.marioObj or nil
if mine~=nil and mine==cG then
local header=cG.header
local cH=header~=nil and header.gfx or nil
if cH==nil then return end
if aI[aq]then cH.throwMatrix=nil end
local aO=cH.angle
if aO==nil or phase==nil then return end
aO.x=(aO.x+phase.pitch)%0x10000
aO.y=(aO.y+phase.yaw)%0x10000
aO.z=(aO.z+phase.roll)%0x10000
return
end
end
end
end
function G.forget_motion(av)
if av==nil then
X={}
aa={}
aI={}
else
aI[av]=nil
X[av]=nil
aa[av]=nil
end
end
end
hook_event(HOOK_MARIO_UPDATE,aD,{group="FREE"})
hook_event(HOOK_ON_OBJECT_RENDER,aH,{group="FREE",route="mario"})
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
if m==nil then return end
G.forget_motion(m.playerIndex)
end,{group="FREE"})
local function cI(m)
if m==nil or m.marioObj==nil then return end
local J=m.playerIndex
if J==0 then bD()end
local ad=G.round_model(J)
local wanted=ad or G.model_for(J)
if J==0 and OF.util.asks(OF.charselect,"suppress_for_round")then
if ad~=nil or G.own_body(0)then
local _,cg=OF.charselect.suppress_for_round()
if cg then P(0)end
elseif OF.charselect.restore_after_round()then
P(0)
end
end
local b2=G.worn(J)
bE(m,wanted~=nil and ad==nil and b2 or nil)
bu(m,wanted~=nil and ad==nil)
a9(m,wanted~=nil and ad==nil,b2)
local bI=wanted~=nil and ad==nil
a_(m,bI and not G.HEROES[b2])
bb(m,bI and not G.squashes(b2))
if G.routed()then
local was=U[J]
if was~=nil then
U[J]=nil
OF.slots.set_model(m.marioObj,was)
end
if J~=0 then return end
if wanted==nil then
if OF.charselect.undress()then P(0)end
else
local ok,changed=OF.charselect.dress(wanted)
if ok and changed then P(0)end
end
return
end
if wanted==nil then
local was=U[J]
if was==nil then return end
U[J]=nil
OF.slots.set_model(m.marioObj,was)
return
end
if U[J]==nil then
local was=OF.util.optional("obj_get_model_id_extended",nil,m.marioObj)
if was==nil or was==E_MODEL_NONE then
if J==0 then bs()end
return
end
U[J]=was
end
G.put_model(m.marioObj,wanted)
G.heldModel[J]=wanted
end
hook_event(HOOK_MARIO_UPDATE,cI,{group="FREE",lend="of_costumes.lua"})
G.heldModel={}
function G.put_model(o,e)
if e~=E_MODEL_ERROR_MODEL then return OF.slots.set_model(o,e)end
OF.keepErrorModel=true
local ok,cS=pcall(OF.slots.set_model,o,e)
OF.keepErrorModel=false
if not ok then error(cS,0)end
return cS
end
local T={}
hook_event(HOOK_UPDATE,function()
local ca=bj()==true
if not ca and next(T)==nil then return end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local o=m~=nil and m.marioObj or nil
if o~=nil then
if ca and G.heldModel[i]~=nil and U[i]~=nil then
if T[i]==nil then T[i]=o.hookRender or 0 end
o.hookRender=1
elseif T[i]~=nil then
o.hookRender=T[i]
T[i]=nil
end
else
T[i]=nil
end
end
end,{group="FREE",lend="of_costumes.lua"})
hook_event(HOOK_ON_OBJECT_RENDER,function(cm)
if cm==nil or next(T)==nil then return end
for i in pairs(T)do
local m=gMarioStates[i]
if m~=nil and m.marioObj==cm then
local want=G.heldModel[i]
if want~=nil and U[i]~=nil
and OF.util.optional("obj_get_model_id_extended",nil,cm)~=want then
G.put_model(cm,want)
end
return
end
end
end,{group="FREE",lend="of_costumes.lua",route="mario",busy=T})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.forget_faces()
G.forget_opacity()
G.forget_motion()
G.forget_squash()
G.forget_anim_state()
for b3=0,MAX_PLAYERS-1 do
local m=gMarioStates[b3]
if m~=nil and m.marioObj~=nil then
aD(m)
cI(m)
end
end
end,{group="FREE",lend="of_costumes.lua"})
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
if m==nil then return end
U[m.playerIndex]=nil
G.forget_facing(m.playerIndex)
G.forget_opacity(m.playerIndex)
G.forget_squash(m.playerIndex)
G.forget_anim_state(m.playerIndex)
end,{group="FREE"})
G.PACKET_SET="dressset"
G.PACKET_ASK="dressask"
function aU(key)
OF.util.publish_row(0,aw,key or"")
OF.util.store(aT,key or"")
end
function G.set_mine(choice)
aU(G.settled_choice(choice))
return true
end
function G.set(aP,key)
if key~=nil and G.BY_KEY[key]==nil then
return false,"There is no costume by that name."
end
if aP==0 then
if not OF.perms.can("costume_self")then
return false,"Your rank cannot do that.","costume_self"
end
G.set_mine(key==nil and aA or key)
if key~=nil and G.blocked()then G.note_blocked()end
return true
end
if not OF.perms.can("costume_other")then
return false,"Your rank cannot do that.","costume_other"
end
local a0=network_global_index_from_local(aP)
if a0==nil then return false,"They are not here."end
if not OF.util.is_host()then
OF.util.send_to_host({
ofp=G.PACKET_ASK,
who=a0,
off=(key==nil)and 1 or 0,
key=key or"off",
})
return true,"Asked the host."
end
if not OF.util.send_to_player(aP,{
ofp=G.PACKET_SET,
off=(key==nil)and 1 or 0,
key=key or"off",
})then
return false,"They are not here to tell."
end
return true
end
function G.forget_mine()
OF.util.publish_row(0,aw,"")
OF.util.store(aT,"")
return true
end
function G.anyone_chose()
for index=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[index]
if np~=nil and np.connected
and G.mine_choice(index)~=nil then
return true
end
end
return false
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=G.PACKET_SET then return end
if not OF.util.from_host(data)then return end
if data.clear==1 then
G.forget_mine()
return
end
local key=data.key
if data.off==1 then key=nil end
if key~=nil and G.BY_KEY[key]==nil then return end
G.set_mine(key==nil and aA or key)
if key==nil then
OF.notify.show("The host took your costume off","info",5)
else
OF.notify.show("The host dressed you as @","info",5,
G.BY_KEY[key].name)
end
end,{group="FREE"})
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=G.PACKET_ASK then return end
if not OF.util.is_host()then return end
local bo,aE=OF.util.asked_by(data)
if bo==nil then return end
if OF.perms.tier(bo)<OF.perms.required("costume_other",bo)then
OF.notify.send_to(aE,"Your rank cannot do that.","bad",5)
return
end
local target=OF.util.local_from_global(data.who)
local may,cJ=OF.util.may_act_on(bo,target)
if not may then
OF.util.tell_asker(aE,cJ)
return
end
local key=data.key
if data.off==1 then key=nil end
local ok,why=G.set(target,key)
if not ok then OF.util.tell_asker(aE,why)end
end,{group="FREE"})
hook_event(HOOK_ON_MODS_LOADED,function()
az()
aF=OF.store.load(bq,"")=="1"
if OF.util.asks(OF.net,"on_fenced")then
OF.net.on_fenced("saved costume",G.restore_saved)
return
end
G.restore_saved()
end,{group="FREE"})
function G.restore_saved()
local aW=OF.store.load(aT,"")
if aW==nil or aW==""then return false end
if aW~=aA and G.BY_KEY[aW]==nil then return false end
if not OF.perms.can("costume_self")then return false end
if OF.util.asks(OF.hats,"lift_own_counter")and not OF.util.is_host()then OF.hats.lift_own_counter(aw)end
G.set_mine(aW)
return true
end
local ak="costume_other"
local ah="costume_self"
local function bF(key)
if G.room_on(key)then
OF.util.report(G.set_room(nil))
return
end
OF.util.report(G.set_room(key))
end
local function b4(panel,key)
local cN=G.mine_state(0,key)
local next=panel.next_mine(cN,G.room_on(key))
if next==true then
OF.util.report(G.set(0,key))
return
end
if next==false then
OF.util.report(G.set(0,nil))
return
end
OF.util.report(G.set_mine(nil))
end
local function b5(cK,kept)
local bp=cK and OF.lang.t("(yours)")or nil
if kept then
bp=(bp~=nil)and OF.lang.fill("kept @",bp)
or OF.lang.t("kept")
end
return bp
end
local function a3(panel,built)
panel.all_for_me({built})
return built
end
local function aS(panel,bk)
local room=G.room_on(bk.key)
local cn=G.mine_state(0,bk.key)
local cL=panel.mine_marked(cn)
local built=panel.two_box({
lobbyOn=room,
mineBox=panel.mine_shown(cn,room),
name=bk.name,
lobbyNeed=ak,
mineNeed=ah,
r=255,g=255,b=255,
onLobby=function()bF(bk.key)end,
onMine=function()b4(panel,bk.key)end,
})
local co=b5(cL,G.is_favourite(bk.key))
return panel.with_help(panel.level_right(built,co~=nil,co),
OF.lang.t("A dresses the lobby, Z dresses you - and yours wins"))
end
function G.build_page(panel)
local rows={}
local aQ=0
local ch=G.name_worn(aQ)
local ci=G.mine_choice(aQ)~=nil
if ch~=nil then
rows[#rows+1]=panel.label_row(ci
and OF.lang.fill("Wearing: @ - your own choice.",ch)
or OF.lang.fill("Wearing: @ - the lobby's.",ch))
rows[#rows+1]=a3(panel,panel.with_help(
panel.gated_row(ah,OF.lang.t("Take it off"),
255,200,120,function()
OF.util.report(G.set(0,nil))
end),
OF.lang.t("your own face, whatever the lobby is wearing")))
else
rows[#rows+1]=panel.label_row("Wearing: nothing - your own face.")
end
if G.room_any()then
rows[#rows+1]=panel.with_help(
panel.gated_row(ak,
OF.lang.fill("Take the lobby's @ off everybody",
G.BY_KEY[G.room_key()].name),
255,200,120,function()
OF.util.report(G.clear_room())
end),
OF.lang.t("everybody following the lobby goes back to their own face"))
end
rows[#rows+1]=panel.label_row(
"A costume reshapes your own Mario - your walk, your name tag, only you.")
do
local kind=G.facing_kind(0)
local cX=G.facing_level(0)or"Off"
local aR=nil
if gPlayerSyncTable[0]~=nil then aR=gPlayerSyncTable[0][R]end
local bl=nil
if aR==true or aR==G.FACING_FLAT then bl=true
elseif aR==false then bl=false end
rows[#rows+1]=panel.with_help(panel.two_box({
lobbyOn=G.room_facing(),
mineBox=bl,
name=OF.lang.t("Turn to face whoever is looking"),
lobbyNeed=ak,
mineNeed=ah,
r=255,g=255,b=255,
onLobby=function()OF.util.report(G.set_room_facing(not G.room_facing()))end,
onMine=function()OF.util.report(G.toggle_facing_mine())panel.mark_dirty()end,
}),OF.lang.t("your model turns to each viewer's camera - A for the lobby, Z for you"))
rows[#rows+1]=panel.label_row(
"Upright is the trick the trees use - yawed, feet on the floor.")
end
if G.blocked()then
rows[#rows+1]=panel.label_row(
"Character Select is here, and this build of it has no way in.")
rows[#rows+1]=panel.label_row(
"A costume is still saved here and comes back without that mod.")
elseif G.round_hides()then
rows[#rows+1]=panel.label_row(
"A round is on, so costumes are put away until it is over.")
rows[#rows+1]=panel.label_row(
"Pick one now and you will be wearing it when the round ends.")
end
local kept=G.favourites()
if#kept>0 then
rows[#rows+1]=panel.header_row("Kept")
for _,cT in ipairs(kept)do
rows[#rows+1]=aS(panel,cT)
end
end
local aY=G.worn(aQ)
if aY~=nil then
local cp=G.is_favourite(aY)
rows[#rows+1]=a3(panel,panel.with_help(
panel.row(cp and"Stop keeping this one"or"Keep this one",
200,200,255,function()
local ok,added=G.toggle_favourite(aY)
if not ok then
OF.util.report(false,added)
return
end
panel.mark_dirty()
end),
cp
and"takes it off the short list at the top of this page"
or"puts it on the short list at the top of this page"))
elseif#kept>0 then
rows[#rows+1]=panel.label_row(
"Wear one and this page will offer to keep it.")
end
rows[#rows+1]=panel.header_row("Pick one")
rows[#rows+1]=panel.with_help(panel.two_box({
boxes=false,
name=OF.lang.t("Surprise me"),
lobbyNeed=ak,
mineNeed=ah,
r=120,g=255,b=120,
onLobby=function()
OF.util.report(G.set_room(
G.random_key(G.room_key())))
end,
onMine=function()
OF.util.report(G.set(0,G.random_key(aY)))
end,
}),"one of the "..G.count()..", and never the one already on")
local function bn()
local cM=G.in_your_sights()
if cM==nil then
OF.util.report(false,
"Nothing in front of you that this page has a face for.")
return nil
end
return cM.key
end
rows[#rows+1]=panel.with_help(panel.two_box({
boxes=false,
name=OF.lang.t("Be what you are looking at"),
lobbyNeed=ak,
mineNeed=ah,
r=120,g=255,b=120,
onLobby=function()
local key=bn()
if key~=nil then OF.util.report(G.set_room(key))end
end,
onMine=function()
local key=bn()
if key~=nil then OF.util.report(G.set(0,key))end
end,
}),"the nearest thing ahead of you that is one of the "
..G.count())
rows[#rows+1]=a3(panel,panel.with_help(
panel.with_right(
panel.gated_row(ah,"A different one every round",
120,255,120,function()
G.set_rolling(not G.rolling())
panel.mark_dirty()
end),
G.rolling()and"on"or"off"),
"when a round ends and yours comes back, it comes back different"))
for _,group in ipairs(G.GROUPS)do
rows[#rows+1]=panel.with_help(
panel.with_right(
panel.row(group.name.."...",255,255,255,function()
panel.dressGroup=group.key
panel.go("costumeset")
end),
tostring(#group.items)),
group.blurb)
end
rows[#rows+1]=panel.back_row("fun")
return rows
end
function G.build_group_page(panel)
local group=G.group_of(panel.dressGroup)or G.GROUPS[1]
local rows={}
if group==nil then
rows[#rows+1]=panel.label_row("This build has no costumes to offer.")
rows[#rows+1]=panel.back_row("costumes")
return rows
end
rows[#rows+1]=panel.label_row(
group.name.." - "..group.blurb..".")
rows[#rows+1]=panel.label_row(OF.lang.t(
"Left box the lobby, right box you - and yours wins."))
for _,cU in ipairs(group.items)do
rows[#rows+1]=aS(panel,cU)
end
rows[#rows+1]=panel.back_row("costumes")
return rows
end
