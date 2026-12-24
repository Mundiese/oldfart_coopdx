OF=OF or{}
OF.enemies=OF.enemies or{}
local enemies=OF.enemies
enemies.KEY="ofEnemy"
enemies.PACKET="enmy"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
enemies.ROSTER={
{key="goomba",name="Goomba",bhv=id_bhvGoomba,
list=OBJ_LIST_PUSHABLE,model=E_MODEL_GOOMBA},
{key="koopa",name="Koopa",bhv=id_bhvKoopa,
list=OBJ_LIST_PUSHABLE,model=E_MODEL_KOOPA_WITH_SHELL},
{key="spiny",name="Spiny",bhv=id_bhvSpiny,
list=OBJ_LIST_PUSHABLE,model=E_MODEL_SPINY},
{key="bobomb",name="Bob-omb",bhv=id_bhvBobomb,
list=OBJ_LIST_DESTRUCTIVE,model=E_MODEL_BLACK_BOBOMB},
{key="chuckya",name="Chuckya",bhv=id_bhvChuckya,
list=OBJ_LIST_GENACTOR,model=E_MODEL_CHUCKYA},
{key="bully",name="Bully",bhv=id_bhvSmallBully,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BULLY},
{key="chillbully",name="Chill Bully",bhv=id_bhvSmallChillBully,
list=OBJ_LIST_GENACTOR,model=E_MODEL_CHILL_BULLY},
{key="flyguy",name="Fly Guy",bhv=id_bhvFlyGuy,
list=OBJ_LIST_GENACTOR,model=E_MODEL_FLYGUY},
{key="blizzard",name="Mr. Blizzard",bhv=id_bhvMrBlizzard,
list=OBJ_LIST_GENACTOR,model=E_MODEL_MR_BLIZZARD},
{key="mole",name="Monty Mole",bhv=id_bhvMontyMole,
list=OBJ_LIST_GENACTOR,model=E_MODEL_MONTY_MOLE},
{key="scuttlebug",name="Scuttlebug",bhv=id_bhvScuttlebug,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SCUTTLEBUG},
{key="pokey",name="Pokey",bhv=id_bhvPokey,
list=OBJ_LIST_GENACTOR,model=E_MODEL_POKEY_HEAD},
{key="swoop",name="Swoop",bhv=id_bhvSwoop,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SWOOP},
{key="boo",name="Boo",bhv=id_bhvBoo,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BOO},
{key="snufit",name="Snufit",bhv=id_bhvSnufit,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SNUFIT},
{key="lakitu",name="Enemy Lakitu",bhv=id_bhvEnemyLakitu,
list=OBJ_LIST_PUSHABLE,model=E_MODEL_ENEMY_LAKITU},
{key="klepto",name="Klepto",bhv=id_bhvKlepto,
list=OBJ_LIST_GENACTOR,model=E_MODEL_KLEPTO},
{key="moneybag",name="Moneybag",bhv=id_bhvMoneybag,
list=OBJ_LIST_GENACTOR,model=E_MODEL_MONEYBAG},
{key="spindrift",name="Spindrift",bhv=id_bhvSpindrift,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SPINDRIFT},
{key="skeeter",name="Skeeter",bhv=id_bhvSkeeter,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SKEETER},
{key="sushi",name="Sushi",bhv=id_bhvSushiShark,
list=OBJ_LIST_GENACTOR,model=E_MODEL_SUSHI},
{key="unagi",name="Unagi",bhv=id_bhvUnagi,
list=OBJ_LIST_GENACTOR,model=E_MODEL_UNAGI},
{key="bubba",name="Bubba",bhv=id_bhvBubba,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BUBBA},
{key="amp",name="Amp",bhv=id_bhvHomingAmp,
list=OBJ_LIST_GENACTOR,model=E_MODEL_AMP},
{key="circleamp",name="Circling Amp",bhv=id_bhvCirclingAmp,
list=OBJ_LIST_GENACTOR,model=E_MODEL_AMP},
{key="chomp",name="Chain Chomp",bhv=id_bhvChainChomp,
list=OBJ_LIST_GENACTOR,model=E_MODEL_CHAIN_CHOMP},
{key="piano",name="Mad Piano",bhv=id_bhvMadPiano,
list=OBJ_LIST_GENACTOR,model=E_MODEL_MAD_PIANO},
{key="chair",name="Haunted Chair",bhv=id_bhvHauntedChair,
list=OBJ_LIST_GENACTOR,model=E_MODEL_HAUNTED_CHAIR},
{key="bookend",name="Flying Bookend",bhv=id_bhvFlyingBookend,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BOOKEND},
{key="mri",name="Mr. I",bhv=id_bhvMrI,
list=OBJ_LIST_GENACTOR,model=E_MODEL_MR_I},
{key="piranha",name="Piranha Plant",bhv=id_bhvPiranhaPlant,
list=OBJ_LIST_GENACTOR,model=E_MODEL_PIRANHA_PLANT},
{key="firepiranha",name="Fire Piranha",bhv=id_bhvFirePiranhaPlant,
list=OBJ_LIST_GENACTOR,model=E_MODEL_PIRANHA_PLANT},
{key="heaveho",name="Heave-Ho",bhv=id_bhvHeaveHo,
list=OBJ_LIST_GENACTOR,model=E_MODEL_HEAVE_HO},
{key="wiggler",name="Wiggler",bhv=id_bhvWigglerHead,
list=OBJ_LIST_GENACTOR,model=E_MODEL_WIGGLER_HEAD,boss=true},
{key="kingbobomb",name="King Bob-omb",bhv=id_bhvKingBobomb,
list=OBJ_LIST_GENACTOR,model=E_MODEL_KING_BOBOMB,boss=true},
{key="bigbully",name="Big Bully",bhv=id_bhvBigBully,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BULLY_BOSS,boss=true},
{key="bigchill",name="Big Chill Bully",bhv=id_bhvBigChillBully,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BIG_CHILL_BULLY,boss=true},
{key="bigboo",name="Big Boo",bhv=id_bhvBalconyBigBoo,
list=OBJ_LIST_GENACTOR,model=E_MODEL_BOO,boss=true},
{key="eyerok",name="Eyerok",bhv=id_bhvEyerokHand,
list=OBJ_LIST_SURFACE,model=E_MODEL_EYEROK_LEFT_HAND,boss=true},
{key="whomp",name="King Whomp",bhv=id_bhvWhompKingBoss,
list=OBJ_LIST_SURFACE,model=E_MODEL_WHOMP,boss=true},
}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return enemies.ROSTER end)
enemies.DRESSES={
{key="goomba",name="a Goomba",model=E_MODEL_GOOMBA,
radius=72,height=50,down=0,hurtR=42,hurtH=40,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="bobomb",name="a Bob-omb",model=E_MODEL_BLACK_BOBOMB,
radius=85,height=70,down=0,hurtR=50,hurtH=40,
damage=0,interact=INTERACT_GRABBABLE},
{key="spiny",name="a Spiny",model=E_MODEL_SPINY,
radius=80,height=50,down=0,hurtR=50,hurtH=40,
damage=2,interact=INTERACT_SPINY_WALKING},
{key="scuttle",name="a Scuttlebug",model=E_MODEL_SCUTTLEBUG,
radius=100,height=60,down=0,hurtR=50,hurtH=40,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="boo",name="a Boo",model=E_MODEL_BOO,
radius=140,height=80,down=0,hurtR=40,hurtH=60,
damage=3,interact=INTERACT_BOUNCE_TOP},
{key="amp",name="an Amp",model=E_MODEL_AMP,
radius=40,height=50,down=40,hurtR=40,hurtH=50,
damage=1,interact=INTERACT_SHOCK},
{key="chuckya",name="a Chuckya",model=E_MODEL_CHUCKYA,
radius=150,height=100,down=0,hurtR=80,hurtH=60,
damage=0,interact=INTERACT_GRABBABLE},
{key="piranha",name="a Piranha Plant",model=E_MODEL_PIRANHA_PLANT,
radius=100,height=200,down=0,hurtR=50,hurtH=100,
damage=3,interact=INTERACT_DAMAGE},
{key="blizzard",name="a Mr. Blizzard",model=E_MODEL_MR_BLIZZARD,
radius=70,height=100,down=0,hurtR=50,hurtH=80,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="chomp",name="a Chain Chomp",model=E_MODEL_CHAIN_CHOMP,
radius=150,height=100,down=0,hurtR=80,hurtH=60,
damage=3,interact=INTERACT_BOUNCE_TOP},
{key="koopa",name="a Koopa",model=E_MODEL_KOOPA_WITH_SHELL,
radius=60,height=40,down=0,hurtR=40,hurtH=30,
damage=0,interact=INTERACT_KOOPA},
{key="flyguy",name="a Fly Guy",model=E_MODEL_FLYGUY,
radius=70,height=60,down=0,hurtR=40,hurtH=50,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="mole",name="a Monty Mole",model=E_MODEL_MONTY_MOLE,
radius=70,height=50,down=0,hurtR=30,hurtH=40,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="bully",name="a Bully",model=E_MODEL_BULLY,
radius=73,height=123,down=0,hurtR=63,hurtH=113,
damage=1,interact=INTERACT_BULLY},
{key="swoop",name="a Swoop",model=E_MODEL_SWOOP,
radius=100,height=80,down=0,hurtR=70,hurtH=70,
damage=1,interact=INTERACT_HIT_FROM_BELOW},
{key="spindrift",name="a Spindrift",model=E_MODEL_SPINDRIFT,
radius=90,height=80,down=0,hurtR=80,hurtH=70,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="snufit",name="a Snufit",model=E_MODEL_SNUFIT,
radius=100,height=60,down=0,hurtR=70,hurtH=50,
damage=2,interact=INTERACT_HIT_FROM_BELOW},
{key="lakitu",name="an Enemy Lakitu",model=E_MODEL_ENEMY_LAKITU,
radius=50,height=50,down=0,hurtR=40,hurtH=50,
damage=2,interact=INTERACT_HIT_FROM_BELOW},
{key="klepto",name="a Klepto",model=E_MODEL_KLEPTO,
radius=160,height=250,down=0,hurtR=80,hurtH=200,
damage=0,interact=INTERACT_HIT_FROM_BELOW},
{key="moneybag",name="a Moneybag",model=E_MODEL_MONEYBAG,
radius=120,height=60,down=0,hurtR=100,hurtH=50,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="wiggler",name="a Wiggler",model=E_MODEL_WIGGLER_HEAD,
radius=60,height=50,down=0,hurtR=30,hurtH=40,
damage=3,interact=INTERACT_BOUNCE_TOP},
{key="skeeter",name="a Skeeter",model=E_MODEL_SKEETER,
radius=180,height=100,down=20,hurtR=150,hurtH=90,
damage=2,interact=INTERACT_BOUNCE_TOP},
{key="piano",name="a Mad Piano",model=E_MODEL_MAD_PIANO,
radius=200,height=150,down=0,hurtR=200,hurtH=150,
damage=3,interact=INTERACT_MR_BLIZZARD},
{key="chair",name="a Haunted Chair",model=E_MODEL_HAUNTED_CHAIR,
radius=50,height=50,down=0,hurtR=50,hurtH=50,
damage=2,interact=INTERACT_MR_BLIZZARD},
{key="crate",name="a crate",model=E_MODEL_BREAKABLE_BOX,
radius=90,height=60,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="mario",name="Mario",model=E_MODEL_MARIO,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="luigi",name="Luigi",model=E_MODEL_LUIGI,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="wario",name="Wario",model=E_MODEL_WARIO,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="waluigi",name="Waluigi",model=E_MODEL_WALUIGI,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="toad",name="Toad",model=E_MODEL_TOAD_PLAYER,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="peach",name="Peach",model=E_MODEL_PEACH,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="yoshi",name="Yoshi",model=E_MODEL_YOSHI,
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="metalbox",name="a metal box",model=E_MODEL_METAL_BOX,
radius=90,height=90,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="coin",name="a coin",model=E_MODEL_YELLOW_COIN,
radius=100,height=64,down=0,hurtR=0,hurtH=0,
damage=1,interact=INTERACT_COIN},
{key="post",name="a wooden post",model=E_MODEL_WOODEN_POST,
radius=80,height=300,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="tree",name="a tree",model=E_MODEL_BUBBLY_TREE,
radius=80,height=400,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="bubble",name="a bubble",model=E_MODEL_BUBBLE,
radius=60,height=60,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="penguin",name="a penguin",model=E_MODEL_PENGUIN,
radius=40,height=40,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="mips",name="a rabbit",model=E_MODEL_MIPS,
radius=50,height=75,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="snowtree",name="a snow tree",model=E_MODEL_SNOW_TREE,
radius=80,height=400,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="sphere",name="a yellow ball",model=E_MODEL_YELLOW_SPHERE,
radius=60,height=60,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="dorrie",name="a Dorrie",model=E_MODEL_DORRIE,
radius=0,height=0,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="bowser",name="a Bowser",model=E_MODEL_BOWSER,
radius=400,height=400,down=0,hurtR=0,hurtH=0,
damage=0,interact=0},
{key="player",name="a player",model=E_MODEL_MARIO,
wears="nearest",
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
{key="mirror",name="you",model=E_MODEL_MARIO,
wears="you",
radius=37,height=160,down=0,hurtR=37,hurtH=160,
damage=1,interact=INTERACT_BOUNCE_TOP},
}
enemies.DRESS_GROUPS={
{name="Enemies",keys={goomba=true,bobomb=true,spiny=true,
scuttle=true,amp=true,chuckya=true,piranha=true,blizzard=true,
chomp=true,koopa=true,flyguy=true,mole=true,bully=true,
swoop=true,spindrift=true,snufit=true,lakitu=true,klepto=true,
moneybag=true}},
{name="Ghosts",keys={boo=true,piano=true,chair=true}},
{name="In the water",keys={skeeter=true,bubble=true}},
{name="Bosses",keys={wiggler=true,bowser=true}},
{name="The lobby's own monsters",foe=true},
{name="Heroes and players",keys={mario=true,luigi=true,wario=true,
waluigi=true,toad=true,peach=true,yoshi=true,player=true,
mirror=true}},
{name="Friends",keys={penguin=true,mips=true,dorrie=true}},
{name="Things",keys={crate=true,metalbox=true,coin=true,sphere=true}},
{name="Scenery",keys={post=true,tree=true,snowtree=true}},
}
function enemies.dress_group(cm,cy)
for i,g in ipairs(enemies.DRESS_GROUPS)do
if g.foe and cm.foe~=nil then return i end
if g.keys~=nil and g.keys[cm.key]then return i end
end
if cy then return nil end
return 1
end
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return enemies.DRESSES end)
local aw={}
for _,name in ipairs({
"E_MODEL_BOO","E_MODEL_BOO_CASTLE","E_MODEL_BOWSER",
"E_MODEL_MONEYBAG","E_MODEL_PEACH","E_MODEL_TOAD",
})do
local id=_G[name]
if type(id)=="number"then aw[id]=true end
end
enemies.DARK_MODELS=aw
local ax={}
for _,name in ipairs({
"E_MODEL_BUBBLY_TREE","E_MODEL_SNOW_TREE","E_MODEL_PALM_TREE",
"E_MODEL_COURTYARD_SPIKY_TREE","E_MODEL_MR_I","E_MODEL_BOWLING_BALL",
"E_MODEL_METALLIC_BALL","E_MODEL_PURPLE_MARBLE","E_MODEL_YELLOW_SPHERE",
})do
local id=_G[name]
if type(id)=="number"then ax[id]=true end
end
enemies.FLAT_MODELS=ax
local a0={
{name="it heals you",heals=true},
{name="nothing",keep=0},
{name="a scratch",keep=0.1},
{name="a quarter",keep=0.25},
{name="half",keep=0.5},
{name="as the game made them"},
{name="one wedge more",add=1},
{name="two wedges more",add=2},
{name="four wedges more",add=4},
{name="one hit and you are out",add=8},
}
local bF={
{name="as the game made them"},
{name="one wedge more",add=1},
{name="two wedges more",add=2},
{name="four wedges more",add=4},
{name="one hit and you are out",add=8},
{name="it heals you instead",heals=true},
}
local bG={
{name="a grain of sand",scale=0.08},
{name="a crumb",scale=0.15},
{name="tiny",scale=0.28},
{name="small",scale=0.45},
{name="as the game made them",scale=1.0},
{name="big",scale=1.8},
{name="huge",scale=2.6},
{name="absurd",scale=3.6},
{name="a kaiju",scale=5.0},
}
local ba={
{name="statues",freeze=true},
{name="terrified",push=-22},
{name="shy",push=-9},
{name="as the game made them"},
{name="bold",push=9},
{name="relentless",push=22},
{name="only when you move",stillness=true},
}
local ay={
{name="as the game made them",units=1500},
{name="ignore you",units=1500,ignore=true},
{name="the whole level",units=20000,always=true},
}
local aW={
{name="never"},
{name="at once",seconds=0},
{name="after five seconds",seconds=5},
{name="after ten seconds",seconds=10,round=true},
}
local bs={
{name="as the game made them"},
{name="frozen in place",freeze=true},
{name="fastest",factor=3.0},
}
local bb={
{name="off"},
{name="once they notice you",notice=true},
{name="across the level",units=4000},
}
local bt=18
local bS={
{name="as the game does it"},
{name="it throws you across the level",launch=true},
{name="it swallows you whole",swallow=true},
}
local bu={
{name="one, as the game made them",takes=1},
{name="three, like a Chuck",takes=3},
{name="the first only angers them",takes=2,angry=true},
}
local function bw()
local steps={{name="as the game made them"}}
for _,cn in ipairs(enemies.DRESSES)do
table.insert(steps,{name=cn.name,dress=cn})
end
return steps
end
enemies.ROWS={
{key="dress",id="dr",name="Every enemy is",
help="model, hitbox and damage - a dress, not a behaviour",
steps=bw(),plain=1},
{key="temper",id="tp",name="Temper",
help="what they do about you, from statues to relentless",
steps=ba,plain=4},
{key="reach",id="rn",name="How far they notice you",
help="ignore you: they never see a free player - the whole level: they never lose you",
steps=ay,plain=1},
{key="speed",id="sq",name="How fast they move",
help="all that walks, swims or flies - frozen in place, or as fast as they go",
steps=bs,plain=1},
{key="hurt",id="hc",name="What an enemy hit costs",
help="from healing you to one hit and out - a wedge is one stop of the meter",
steps=a0,plain=6,mine=true},
{key="bosshurt",id="bh",name="Boss damage",
help="the same ladder, for the seven the game calls a fight",
steps=bF,plain=1,mine=true},
{key="size",id="zs",name="Enemy size",
help="the players' own size steps - the hitbox goes with it, never just a picture",
steps=bG,plain=5},
{key="back",id="bc",name="Beaten enemies come back",
help="back where they fell, in every level the lobby is in",
steps=aW,plain=1,shown=3},
{key="mirror",id="mn",name="They copy whoever is nearest",
help="it walks where the nearest player pushes - once it notices you, or anywhere",
steps=bb,plain=1},
{key="hit",id="hk",name="What a hit does to you",
help="a bump that launches like Bowser's, or one that eats you",
steps=bS,plain=1},
{key="tough",id="tg",name="How many hits they take",
help="a hit before the last knocks it back and stuns it",
steps=bu,plain=1},
}
enemies.BY_KEY={}
for _,row in ipairs(enemies.ROWS)do enemies.BY_KEY[row.key]=row end
enemies.MIGRATED={
rc={to="rn",map={1,1,3,3}},
sp={to="sq",map={1,1,1,1,1,3}},
ht={to="hc",map={6,7,8,9,10,1}},
sz={to="zs",map={3,4,5,6,7,8}},
bk={to="bc",map={1,2,3,3,3,3}},
mr={to="mn",map={1,2,2,3}},
}
local aX,aK=nil,nil
enemies.parseCount=0
local function parse()
local text=gGlobalSyncTable[enemies.KEY]
if type(text)~="string"then text=nil end
if aK~=nil and text==aX then return aK end
enemies.parseCount=enemies.parseCount+1
local bB={}
aX,aK=text,bB
if text==nil then return bB end
for id,step in string.gmatch(text,"(%a%a):(%d+)")do
local moved=enemies.MIGRATED[id]
if moved~=nil then
local now=moved.map[tonumber(step)]
if now~=nil and bB[moved.to]==nil then bB[moved.to]=now end
else
bB[id]=tonumber(step)
end
end
return bB
end
local function pack(dh)
local parts={}
for _,row in ipairs(enemies.ROWS)do
local step=dh[row.key]
if step~=nil and step~=row.plain then
table.insert(parts,row.id..":"..tostring(step))
end
end
return table.concat(parts,",")
end
function enemies.text()
local text=gGlobalSyncTable[enemies.KEY]
return type(text)=="string"and text or""
end
function enemies.put_text(text)
if not OF.util.is_host()then return false end
text=tostring(text or"")
if enemies.text()==text then return false end
return OF.util.publish(enemies.KEY,text)==true
end
function enemies.wire_width()
local c4={}
for _,row in ipairs(enemies.ROWS)do c4[row.key]=#row.steps end
return#pack(c4)
end
local function T()
if not OF.util.asks(OF.modeworld,"round_refills_enemies")then return nil end
local cz=OF.modeworld.round_refills_enemies()
if type(cz)~="number"then return nil end
for at,db in ipairs(aW)do
if db.seconds==cz then return at end
end
return nil
end
enemies.round_asks_back=T
local function J()
return not OF.groups.free_here()
end
enemies.round_has_the_room=J
function enemies.room_step(key)
local row=enemies.BY_KEY[key]
if row==nil then return 1 end
if J()then
if row.key=="back"then
local asked=T()
if asked~=nil then return asked end
end
return row.plain
end
return enemies.wanted_step(key)
end
function enemies.wanted_step(key)
local row=enemies.BY_KEY[key]
if row==nil then return 1 end
local step=parse()[row.id]
if type(step)~="number"then return row.plain end
step=math.floor(step)
if step<1 then return 1 end
if step>(row.shown or#row.steps)then return row.shown or#row.steps end
return step
end
enemies.mine=enemies.mine or{}
enemies.mine_at=enemies.mine_at or{}
local function ak(row)
if row.plain<#row.steps then return row.plain+1 end
if row.plain>1 then return row.plain-1 end
return row.plain
end
function enemies.mine_state(key)
local row=enemies.BY_KEY[key]
if row==nil or not row.mine then return nil end
local cA=enemies.mine[key]
if cA==nil then return nil end
local room=enemies.wanted_step(key)
if cA==false then
if room==row.plain then return nil end
return false
end
local at=enemies.mine_at[key]or ak(row)
if at<1 then at=1 end
if at>#row.steps then at=#row.steps end
if at==room and#row.steps<=2 then return nil end
return true
end
function enemies.settle_mine(key)
if enemies.mine_state(key)==nil then
enemies.mine[key]=nil
enemies.mine_at[key]=nil
end
end
function enemies.in_force(key,bx)
local row=enemies.BY_KEY[key]
if row==nil then return 1,false end
if not bx and J()then
return enemies.room_step(key),false
end
local co=enemies.mine_state(key)
if co==true then
local at=enemies.mine_at[key]or ak(row)
if at<1 then at=1 end
if at>#row.steps then at=#row.steps end
return at,true
end
if co==false then return row.plain,true end
return enemies.wanted_step(key),false
end
function enemies.step(key)
return(enemies.in_force(key))
end
function enemies.step_is_yours(key)
local _,mine=enemies.in_force(key)
return mine
end
function enemies.suspended(key)
if not J()then return false end
return enemies.in_force(key,true)~=enemies.step(key)
end
function enemies.stop(key)
local row=enemies.BY_KEY[key]
if row==nil then return nil end
return row.steps[enemies.step(key)]
end
function enemies.stop_name(key)
local cB=enemies.stop(key)
return cB~=nil and cB.name or"?"
end
function enemies.anything_on()
for _,row in ipairs(enemies.ROWS)do
if enemies.room_step(row.key)~=row.plain then return true end
end
return false
end
function enemies.page_line()
local changed=0
for _,row in ipairs(enemies.ROWS)do
if enemies.room_step(row.key)~=row.plain then changed=changed+1 end
end
if changed==0 then return OF.lang.t("Now: the course as it was written")end
return OF.lang.fill("Now: @ of @ rows changed for the lobby",changed,#enemies.ROWS)
end
function enemies.label()
local b9={}
for _,row in ipairs(enemies.ROWS)do
local at=enemies.room_step(row.key)
if at~=row.plain then
local cC=row.steps[at]
table.insert(b9,row.name..": "
..(cC~=nil and cC.name or"?"))
end
end
if#b9==0 then return OF.lang.t("the course as it was written")end
return table.concat(b9,", ")
end
function enemies.set_step(key,step,c_,bH)
if not OF.util.is_host()then
return false,OF.lang.t("Only the host sets what the enemies are.")
end
local row=enemies.BY_KEY[key]
if row==nil then return false,OF.lang.t("No such row.")end
step=math.floor(tonumber(step)or row.plain)
if step<1 then step=1 end
if step>(row.shown or#row.steps)then step=row.shown or#row.steps end
if OF.util.asks(OF.chaos,"release_enemy")then OF.chaos.release_enemy(key)end
local cv=row.steps[enemies.wanted_step(key)]~=nil
and row.steps[enemies.wanted_step(key)].name or nil
local cD={}
for _,other in ipairs(enemies.ROWS)do
cD[other.key]=enemies.wanted_step(other.key)
end
cD[key]=step
if not OF.util.publish(enemies.KEY,pack(cD))then
return false,OF.lang.t("That is too much to send to the lobby at once.")
end
if not c_ then
local dc=row.name..": "..row.steps[step].name
local who=OF.util.presser(bH)
if who~=nil then
OF.actionlog.by_hand(who,OF.lang.fill("set the enemies: @",dc),
cv,row.steps[step].name)
end
end
return true
end
function enemies.ask_step(key,step)
if not OF.perms.can("speedrun")then
return false,OF.util.RANK_REFUSAL,"speedrun"
end
if enemies.BY_KEY[key]==nil then return false,OF.lang.t("No such row.")end
if OF.util.is_host()then return enemies.set_step(key,step,false,0)end
if OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does("enemy",key,step)
if ok and OF.util.asks(OF.panel,"want")then OF.panel.want("enemy",key,step)end
return ok,why
end
return false,OF.lang.t("No host to ask yet - try again in a second.")
end
function enemies.set_here(a7,key,step)
if not OF.util.is_host()then
return false,OF.lang.t("Only the host sets what the enemies are.")
end
if a7==nil then return false,OF.lang.t("Who asked?")end
if OF.perms.tier(a7)<OF.perms.required("speedrun",a7)then
return false,OF.util.RANK_REFUSAL
end
return enemies.set_step(key,step,false,a7)
end
function enemies.panel_step(key)
local bT=enemies.wanted_step(key)
if OF.util.asks(OF.panel,"wanted")then
local cE=OF.panel.wanted("enemy",key,bT)
if cE~=nil then return cE,true end
end
return bT,false
end
function enemies.next_step(key)
local row=enemies.BY_KEY[key]
if row==nil then return false,OF.lang.t("No such row.")end
local step=enemies.panel_step(key)+1
if step>(row.shown or#row.steps)then step=1 end
return enemies.ask_step(key,step)
end
function enemies.clear(bI)
if not OF.util.is_host()then
return false,OF.lang.t("Only the host sets what the enemies are.")
end
if not enemies.anything_on()then
return false,OF.lang.t("The enemies are already as the game made them.")
end
local ca=enemies.label()
if not OF.util.publish(enemies.KEY,"")then
return false,OF.lang.t("That is too much to send to the lobby at once.")
end
local who=OF.util.presser(bI)
if who~=nil then
OF.actionlog.by_hand(who,
OF.lang.t("put the enemies back as the game made them"),
ca,nil)
end
return true
end
function enemies.ask_clear()
if not OF.perms.can("speedrun")then
return false,OF.util.RANK_REFUSAL,"speedrun"
end
if OF.util.is_host()then return enemies.clear(0)end
if not enemies.anything_on()then
return false,OF.lang.t("The enemies are already as the game made them.")
end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("enemyclear")
end
return false,OF.lang.t("No host to ask yet - try again in a second.")
end
function enemies.clear_here(a8)
if not OF.util.is_host()then
return false,OF.lang.t("Only the host sets what the enemies are.")
end
if a8==nil then return false,OF.lang.t("Who asked?")end
if OF.perms.tier(a8)<OF.perms.required("speedrun",a8)then
return false,OF.util.RANK_REFUSAL
end
return enemies.clear(a8)
end
function enemies.set_mine(key,cp)
local row=enemies.BY_KEY[key]
if row==nil then return false,OF.lang.t("No such row.")end
if not row.mine then
return false,OF.lang.t("That one is the lobby's - an enemy is one enemy.")
end
if cp==nil then
enemies.mine[key]=nil
enemies.mine_at[key]=nil
elseif cp==false then
enemies.mine[key]=false
else
enemies.mine[key]=true
if enemies.mine_at[key]==nil then
enemies.mine_at[key]=ak(row)
end
end
enemies.settle_mine(key)
enemies.forget_tune()
return true
end
function enemies.set_mine_step(key,step)
local row=enemies.BY_KEY[key]
if row==nil then return false,OF.lang.t("No such row.")end
if not row.mine then
return false,OF.lang.t("That one is the lobby's - an enemy is one enemy.")
end
step=math.floor(tonumber(step)or row.plain)
if step<1 then step=1 end
if step>#row.steps then step=#row.steps end
if step==row.plain then return enemies.set_mine(key,false)end
enemies.mine[key]=true
enemies.mine_at[key]=step
enemies.settle_mine(key)
enemies.forget_tune()
return true
end
function enemies.mine_any()
for _,row in ipairs(enemies.ROWS)do
if row.mine and enemies.mine_state(row.key)~=nil then return true end
end
return false
end
function enemies.forget_mine()
enemies.mine={}
enemies.mine_at={}
enemies.forget_tune()
end
local function bU(data)
if data==nil then return end
if data.ofp==enemies.HIT_ASK then
if not OF.util.is_host()then return end
if OF.util.asked_by(data)==nil then return end
if not enemies.hit_ok(data.s,data.n)then return end
enemies.host_hit(data.s,data.n)
return
end
if data.ofp==enemies.HIT then
if not OF.util.from_host_effect(data)then return end
enemies.apply_hit(data.s,data.n)
return
end
if data.ofp~=enemies.PACKET then return end
if not OF.util.from_host(data)then return end
if data.what=="clear"then enemies.forget_mine()end
end
local aL={}
function enemies.held_count()
local n=0
for _ in pairs(aL)do n=n+1 end
return n
end
function enemies.forget_held()
aL={}
end
local function follow(cb,now)
if cb==nil or cb.wrote~=now then return{base=now}end
return cb
end
local aa
local function ao(o,box,aA)
o.hitboxRadius=box.radius*aA
o.hitboxHeight=box.height*aA
o.hitboxDownOffset=box.down*aA
o.hurtboxRadius=box.hurtR*aA
o.hurtboxHeight=box.hurtH*aA
o.oWallHitboxRadius=box.wall*aA
end
local function aM(o,record)
if o==nil or record==nil then return end
if record.damage~=nil then o.oDamageOrCoinValue=record.damage.base end
if record.interact~=nil then o.oInteractType=record.interact.base end
if record.subtype~=nil then o.oInteractionSubtype=record.subtype.base end
if record.opacity~=nil then o.oOpacity=record.opacity.base end
aa(o,record)
if record.scale~=nil then
OF.util.optional("obj_scale",nil,o,record.scale.base)
end
if record.boxWritten and record.box~=nil then ao(o,record.box,1)end
if record.model~=nil then
OF.slots.set_model(o,record.model)
end
aL[o]=nil
end
enemies.hand_back=aM
local function aB(o,m)
if o==nil or m==nil or m.pos==nil then return nil end
local dx=(o.oPosX or 0)-m.pos.x
local dz=(o.oPosZ or 0)-m.pos.z
return dx*dx+dz*dz
end
local function ad(o)
local a1=OF.util.optional("nearest_mario_state_to_object",nil,o)
if a1==nil or a1.pos==nil then return nil end
return a1
end
local bV=1
local function ag(m)
if m==nil then return false end
return(m.intendedMag or 0)>bV
end
local function bz(o,al)
local m=ad(o)
if m==nil then return nil end
local away=aB(o,m)
if away==nil then return nil end
if al.mirror~=nil and away<al.mirror*al.mirror then
local cF=m.intendedMag or 0
if ag(m)then
if cF>32 then cF=32 end
return m.intendedYaw or 0,bt*cF/32
end
end
if al.push==nil then return nil end
if al.reachMoving and not ag(m)then return nil end
if not al.reachAll and away>al.reach*al.reach then return nil end
local bd=atan2s(m.pos.z-(o.oPosZ or 0),m.pos.x-(o.oPosX or 0))
if al.push<0 then return bd+0x8000,-al.push end
return bd,al.push
end
local function c0(o,dd)
local yaw,step=bz(o,dd)
if yaw==nil or step==nil or step==0 then return false end
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
o.oPosX=(o.oPosX or 0)+step*sins(yaw)
o.oPosZ=(o.oPosZ or 0)+step*coss(yaw)
OF.util.optional("cur_obj_resolve_wall_collisions",nil)
return true
end
local az=22
local aY=4
local function bJ(o,bf)
if bf==nil or bf==1 then return false end
local vx=o.oVelX or 0
local vz=o.oVelZ or 0
if vx==0 and vz==0 then return false end
local bK=bf-1
local dx=vx*bK
local dz=vz*bK
if bK<0 then
o.oPosX=(o.oPosX or 0)+dx
o.oPosZ=(o.oPosZ or 0)+dz
OF.util.optional("cur_obj_resolve_wall_collisions",nil)
return true
end
local bW=math.sqrt(dx*dx+dz*dz)
local aU=1
if bW>az then
aU=math.ceil(bW/az)
if aU>aY then aU=aY end
local bL=az*aU
if bW>bL then
dx=dx*bL/bW
dz=dz*bL/bW
end
end
local c1=dx/aU
local c2=dz/aU
for _=1,aU do
o.oPosX=(o.oPosX or 0)+c1
o.oPosZ=(o.oPosZ or 0)+c2
OF.util.optional("cur_obj_resolve_wall_collisions",nil)
end
return true
end
local aZ=nil
local aF=-1
local function cc()
local a5=enemies.stop("dress")
local U=enemies.stop("temper")
local aG=enemies.stop("size")
local aH=enemies.stop("mirror")
local P=enemies.stop("reach")
local ae=enemies.stop("speed")
return{
dress=a5~=nil and a5.dress or nil,
push=U~=nil and U.push or nil,
freeze=(U~=nil and U.freeze==true)
or(ae~=nil and ae.freeze==true),
still=U~=nil and U.stillness==true,
reach=P~=nil and P.units or ay[1].units,
reachAll=P~=nil and P.always==true,
reachMoving=P~=nil and P.movingOnly==true,
scale=aG~=nil and aG.scale or 1,
sizeNear=aG~=nil and aG.asNearest==true,
speed=ae~=nil and ae.factor or 1,
speedMatch=ae~=nil and ae.match==true,
mirror=aH~=nil and(aH.units
or(aH.notice and(P~=nil and P.units or ay[1].units)))or nil,
hurt=enemies.stop("hurt"),
boss=enemies.stop("bosshurt"),
back=enemies.stop("back"),
hit=enemies.stop("hit"),
tough=enemies.stop("tough"),
}
end
local cd={}
local ap={}
for _,row in ipairs(enemies.ROWS)do
if row.mine then ap[#ap+1]=row.key end
end
local function aS()
local text=gGlobalSyncTable[enemies.KEY]
local stands=J()==true
local asks=stands and T()or nil
local f=cd
local moved=f.text~=text or f.stands~=stands or f.asks~=asks
f.text,f.stands,f.asks=text,stands,asks
local mine,at=enemies.mine,enemies.mine_at
for i=1,#ap do
local key=ap[i]
local a,b=2*i-1,2*i
if f[a]~=mine[key]or f[b]~=at[key]then
moved=true
f[a],f[b]=mine[key],at[key]
end
end
return moved
end
function enemies.tune()
local frame=get_global_timer~=nil and get_global_timer()or 0
if aZ==nil or frame~=aF then
if aS()or aZ==nil then aZ=cc()end
aF=frame
end
return aZ
end
function enemies.forget_tune()
aZ=nil
aF=-1
end
function enemies.scaled_damage(base,ce)
if ce==nil or base==0 or ce.add==nil then return base end
return math.floor(base+ce.add)
end
local function bX(o,record,cG)
local scale=o.header~=nil and o.header.gfx~=nil
and o.header.gfx.scale or nil
if scale==nil then return record end
record.scale=follow(record.scale,scale.x or 1)
local wanted=record.scale.base*cG
OF.util.optional("obj_scale",nil,o,wanted)
record.scale.wrote=wanted
return record
end
local function aT(o)
local header=o~=nil and o.header or nil
local c5=header~=nil and header.gfx or nil
return c5~=nil and c5.node or nil
end
local function aq(bM,cH)
if type(bM.flags)~="number"then return end
if OF.util.has_flag(bM.flags,cH)then bM.flags=bM.flags-cH end
end
local function bN(o,record,model)
if not aw[model]then
if record.opacity~=nil then
o.oOpacity=record.opacity.base
record.opacity=nil
end
return record
end
record.opacity=follow(record.opacity,o.oOpacity or 0)
if o.oOpacity~=255 then o.oOpacity=255 end
record.opacity.wrote=255
return record
end
local function bY(o,record,model)
local bg=aT(o)
if bg==nil then return record end
if not ax[model]then return aa(o,record)end
if record.turn==nil then
record.turn={
billboard=OF.util.has_flag(bg.flags,GRAPH_RENDER_BILLBOARD),
cylboard=OF.util.has_flag(bg.flags,GRAPH_RENDER_CYLBOARD),
}
end
local cw=OF.util.asks(OF.costumes,"vanilla_turn")
and OF.costumes.vanilla_turn()==true
if cw then
aq(bg,GRAPH_RENDER_BILLBOARD)
OF.util.optional("obj_set_cylboard",nil,o)
else
aq(bg,GRAPH_RENDER_CYLBOARD)
OF.util.optional("obj_set_billboard",nil,o)
end
return record
end
function aa(o,record)
if record==nil or record.turn==nil then return record end
local was=record.turn
record.turn=nil
local bO=aT(o)
if bO==nil or type(bO.flags)~="number"then return record end
aq(bO,GRAPH_RENDER_BILLBOARD)
aq(bO,GRAPH_RENDER_CYLBOARD)
if was.billboard then OF.util.optional("obj_set_billboard",nil,o)end
if was.cylboard then OF.util.optional("obj_set_cylboard",nil,o)end
return record
end
local function bh(m)
local cI=m~=nil and m.marioObj or nil
if cI==nil then return nil end
local id=OF.slots.model_of(cI)
if id==E_MODEL_ERROR_MODEL then return nil end
if type(id)~="number"or id<=0 then return nil end
return id
end
local function bA(o,aR)
if aR.foe~=nil then
return OF.foes~=nil and OF.foes.MODEL~=nil and OF.foes.MODEL[aR.foe]or nil
end
if aR.wears==nil then return aR.model end
local m=nil
if aR.wears=="you"then
m=gMarioStates~=nil and gMarioStates[0]or nil
else
m=ad(o)
end
return bh(m)or aR.model
end
local function bP(o,record,a9)
local model=bA(o,a9)
if model==nil then return record end
local now=OF.slots.model_of(o)
if record.model==nil and now==E_MODEL_ERROR_MODEL then return record end
if record.model==nil and now~=nil then record.model=now end
if now~=model then
OF.slots.set_model(o,model)
end
if a9.foe~=nil and OF.foes~=nil and type(OF.foes.pose_as)=="function"then
local cJ=o.header~=nil and o.header.gfx.animInfo or nil
if cJ~=nil and record.anim==nil then record.anim={cJ.curAnim}end
local t=get_global_timer~=nil and get_global_timer()or 0
local moving=math.abs(tonumber(o.oForwardVel)or 0)>1
if OF.foes.pose_as(o,model,moving and"walk"or"idle",t)==nil then
OF.foes.pose_as(o,model,"idle",t)
end
end
record.interact=follow(record.interact,o.oInteractType or 0)
o.oInteractType=a9.interact
record.interact.wrote=a9.interact
record=bN(o,record,model)
record=bY(o,record,model)
return record
end
local function a2(o,record)
if record.interact~=nil then
o.oInteractType=record.interact.base
record.interact=nil
end
if record.opacity~=nil then
o.oOpacity=record.opacity.base
record.opacity=nil
end
aa(o,record)
if record.model~=nil then
OF.slots.set_model(o,record.model)
record.model=nil
end
if record.anim~=nil then
local cK=o.header~=nil and o.header.gfx.animInfo or nil
if cK~=nil then pcall(function()cK.curAnim=record.anim[1]end)end
record.anim=nil
end
end
function enemies.is_thrown(o)
if o==nil or not OF.util.asks(OF.shooter,"lobbed")then return false end
return OF.shooter.lobbed(o)~=nil
end
function enemies.tune_object(o,entry)
if o==nil or entry==nil or o.activeFlags==0 then return false end
if entry.key=="bobomb"and enemies.is_thrown(o)then
local was=aL[o]
if was~=nil then aM(o,was)end
return false
end
local N=enemies.tune()
local record=aL[o]
local X=N.dress~=nil
local av=N.scale~=1 or N.sizeNear
local aV=entry.boss and N.boss or N.hurt
local aN=aV~=nil and aV.add~=nil
local a6=N.push~=nil or N.freeze or N.mirror~=nil
or N.speed~=1 or N.still or N.speedMatch
local aC=N.hit
local bi=aC~=nil and(aC.launch==true
or(aC.swallow==true and not entry.boss))
if not(X or av or aN or a6 or bi)then
if record~=nil then aM(o,record)end
return false
end
if record~=nil and record.what~=entry.key then
aL[o]=nil
record=nil
end
if record==nil then
record={
what=entry.key,
box={
radius=o.hitboxRadius or 0,
height=o.hitboxHeight or 0,
down=o.hitboxDownOffset or 0,
hurtR=o.hurtboxRadius or 0,
hurtH=o.hurtboxHeight or 0,
wall=o.oWallHitboxRadius or 0,
},
}
aL[o]=record
end
if X then
record=bP(o,record,N.dress)
elseif record.model~=nil or record.interact~=nil then
a2(o,record)
end
local aj=N.scale
if N.sizeNear then
aj=1
local near=ad(o)
if near~=nil and OF.util.asks(OF.cheats,"wanted_scale_for")then
local was=OF.cheats.wanted_scale_for(near.playerIndex or 0)
if type(was)=="number"and was>0 then aj=was end
end
end
if av then
record=bX(o,record,aj)
elseif record.scale~=nil then
OF.util.optional("obj_scale",nil,o,record.scale.base)
record.scale=nil
end
local bZ=av and aj or 1
if X then
ao(o,{
radius=N.dress.radius,height=N.dress.height,
down=N.dress.down,hurtR=N.dress.hurtR,
hurtH=N.dress.hurtH,wall=record.box.wall,
},bZ)
record.boxWritten=true
elseif av then
ao(o,record.box,bZ)
record.boxWritten=true
elseif record.boxWritten then
ao(o,record.box,1)
record.boxWritten=nil
end
if aN or X then
record.damage=follow(record.damage,o.oDamageOrCoinValue or 0)
local from=X and N.dress.damage or record.damage.base
local value=aN and enemies.scaled_damage(from,aV)or from
o.oDamageOrCoinValue=value
record.damage.wrote=value
elseif record.damage~=nil then
o.oDamageOrCoinValue=record.damage.base
record.damage=nil
end
if bi then
record.subtype=follow(record.subtype,o.oInteractionSubtype or 0)
local want=record.subtype.base
if aC.launch then
want=OF.util.add_flag(want,INT_SUBTYPE_BIG_KNOCKBACK or 0x8)
end
if aC.swallow then
want=OF.util.add_flag(want,INT_SUBTYPE_EATS_MARIO or 0x2000)
if not X then
record.interact=follow(record.interact,o.oInteractType or 0)
local cL=INTERACT_CLAM_OR_BUBBA or 0x04000000
o.oInteractType=cL
record.interact.wrote=cL
end
end
o.oInteractionSubtype=want
record.subtype.wrote=want
elseif record.subtype~=nil then
o.oInteractionSubtype=record.subtype.base
record.subtype=nil
end
local bj=N.freeze
if not bj and N.still then
bj=not ag(ad(o))
end
if bj then
bJ(o,0)
o.oForwardVel=0
o.oVelX=0
o.oVelZ=0
elseif a6 then
local speed=N.speed
if N.speedMatch then
speed=1
local di,dj=o.oVelX or 0,o.oVelZ or 0
local own=math.sqrt(di*di+dj*dj)
if own>0 then
local near=ad(o)
local want=near~=nil and math.abs(near.forwardVel or 0)or 0
speed=want/own
end
end
bJ(o,speed)
c0(o,N)
end
return true
end
enemies.queue={}
enemies.MOST_OWED=40
enemies.refused=0
enemies.MOST_AT_ONCE=4
function enemies.forget_queue()
enemies.queue={}
enemies.refused=0
end
function enemies.owed()
return#enemies.queue
end
local function a_(seconds)
local now=get_global_timer~=nil and get_global_timer()or 0
return now+math.floor(seconds*30)
end
local function aO()
local de=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if de==nil then return nil,nil end
return de.currLevelNum,de.currAreaIndex
end
local function cf()
local c3=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if c3==nil then return nil,nil,nil end
return c3.currLevelNum,c3.currAreaIndex,c3.globalIndex
end
function enemies.mine_to_put_back()
if OF.groups.shares_room()then
return false
end
local level,area,me=cf()
if level==nil or me==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local np=entry.np
if np~=nil and np.currLevelNum==level
and np.currAreaIndex==area
and type(np.globalIndex)=="number"
and np.globalIndex<me then
return false
end
end
return true
end
local aD=2
local aI=3
function enemies.is_a_person(o,entry)
if o==nil or entry==nil then return false end
if entry.key~="koopa"then return false end
local byte=o.oBehParams2ndByte
if type(byte)~="number"then return false end
return byte>=aD and byte<=aI
end
function enemies.remember_fallen(o,entry)
if o==nil or entry==nil or entry.boss then return false end
if enemies.is_a_person(o,entry)then return false end
if not enemies.mine_to_put_back()then return false end
local cg=enemies.tune().back
if cg==nil or cg.seconds==nil then return false end
if#enemies.queue>=enemies.MOST_OWED then
enemies.refused=enemies.refused+1
return false
end
local level,area=aO()
table.insert(enemies.queue,{
bhv=entry.bhv,
model=entry.model,
x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0,
bp=tonumber(o.oBehParams)or 0,
due=a_(cg.seconds),
level=level,area=area,
})
return true
end
function enemies.put_back_due()
if#enemies.queue==0 then return 0 end
local mine=enemies.mine_to_put_back()
local now=get_global_timer~=nil and get_global_timer()or 0
local level,area=aO()
local bC={}
local put=0
for _,am in ipairs(enemies.queue)do
if am.level~=level or am.area~=area then
am.due=nil
elseif mine and am.due<=now and put<enemies.MOST_AT_ONCE then
local df=am.bp or 0
local cq=nil
if df~=0 then
cq=function(n)
n.oBehParams=df
n.oBehParams2ndByte=(df>>16)&0xFF
end
end
if OF.slots.spawn_sync(am.bhv,am.model,
am.x,am.y,am.z,cq)~=nil then
put=put+1
end
else
table.insert(bC,am)
end
end
enemies.queue=bC
return put
end
function enemies.roster_of(o)
if o==nil then return nil end
for _,entry in ipairs(enemies.ROSTER)do
if entry.bhv~=nil then
local yes=OF.util.optional("obj_has_behavior_id",0,o,entry.bhv)
if yes~=nil and yes~=0 and yes~=false then return entry end
end
end
return nil
end
enemies.HIT_ASK="enmy_hit_ask"
enemies.HIT="enmy_hit"
enemies.STUN_FRAMES=20
enemies.KNOCK_BACK=120
enemies.ANGRY_SPEED=1.3
local O={}
local R={}
local G=0
enemies.TOUGH_IDS_MOST=512
function enemies.forget_tough()
O={}
R={}
G=0
end
function enemies.tough_ids()
return G
end
local function aE(c6,n)
local was=R[c6]
if was==nil then
if G>=enemies.TOUGH_IDS_MOST then return false end
G=G+1
end
R[c6]=math.max(was or 0,n)
return true
end
local function a3(cM)
if cM~=nil and R[cM]~=nil then
R[cM]=nil
G=G-1
end
end
function enemies.forget_tough_of(o)
if o==nil then return end
local cN=O[o]
if cN==nil and enemies.tough_ids()==0 then return end
O[o]=nil
local b_=cN~=nil and cN.sid or nil
if b_==nil or b_<=0 then b_=math.tointeger(tonumber(o.oSyncID)or 0)or 0 end
if b_>0 then a3(b_)end
end
function enemies.hit_ok(b0,n)
b0,n=math.tointeger(tonumber(b0)),math.tointeger(tonumber(n))
if b0==nil or n==nil or b0<=0 or b0>0x7FFFFFFF then return false end
local cO=enemies.stop("tough")
local takes=cO~=nil and cO.takes or 1
return n>=1 and n<takes
end
local function aP(o,entry)
local b1=O[o]
if b1==nil or b1.what~=entry.key then
local cP=math.tointeger(tonumber(o.oSyncID)or 0)or 0
b1={what=entry.key,n=cP>0 and R[cP]or 0,stun=0,sid=cP}
O[o]=b1
end
return b1
end
function enemies.hits_taken(o)
local c7=O[o]
return c7~=nil and c7.n or 0
end
function enemies.stunned(o)
local c8=O[o]
return c8~=nil and c8.stun or 0
end
function enemies.angry(o)
local cQ=enemies.stop("tough")
return cQ~=nil and cQ.angry==true and enemies.hits_taken(o)>0
end
function enemies.live_by_sync(b2)
b2=tonumber(b2)
if b2==nil or b2<=0 then return nil,nil end
local first=rawget(_G,"obj_get_first_with_behavior_id")
local b3=rawget(_G,"obj_get_next_with_same_behavior_id")
if first==nil or b3==nil then return nil,nil end
for _,entry in ipairs(enemies.ROSTER)do
if entry.bhv~=nil then
local o=first(entry.bhv)
while o~=nil do
if o.oSyncID==b2 and o.activeFlags~=0 then return o,entry end
o=b3(o)
end
end
end
return nil,nil
end
function enemies.apply_hit(bD,n)
bD,n=math.tointeger(tonumber(bD)),math.tointeger(tonumber(n))
if bD==nil or bD<=0 or n==nil or n<0 then return false end
if not aE(bD,n)then return false end
local o,entry=enemies.live_by_sync(bD)
if o==nil or entry==nil then return false end
local b4=aP(o,entry)
if n>b4.n then
b4.n=n
b4.stun=enemies.STUN_FRAMES
b4.x,b4.z=o.oPosX,o.oPosZ
end
return true
end
function enemies.host_hit(c9,n)
if not OF.util.is_host()then return false end
enemies.apply_hit(c9,n)
OF.util.tell_all({ofp=enemies.HIT,s=tonumber(c9),n=tonumber(n)})
return true
end
local function b5(o,n)
local cr=math.tointeger(tonumber(o.oSyncID)or 0)or 0
if cr<=0 then return false end
aE(cr,n)
if OF.util.is_host()then return enemies.host_hit(cr,n)end
return OF.util.send_to_host({ofp=enemies.HIT_ASK,s=cr,n=n})
end
function enemies.take_hit(m,o)
if m==nil or o==nil or m.playerIndex~=0 then return nil end
local ch=enemies.stop("tough")
if ch==nil or(ch.takes or 1)<=1 then return nil end
local entry=enemies.roster_of(o)
if entry==nil or entry.boss or enemies.is_a_person(o,entry)then return nil end
local bk=aP(o,entry)
if bk.stun>0 then
o.oInteractStatus=0
return"stunned"
end
if enemies.hits_taken(o)+1>=ch.takes then
O[o]=nil
return"beaten"
end
bk.n=bk.n+1
o.oInteractStatus=0
bk.stun=enemies.STUN_FRAMES
local dx,dz=(o.oPosX or 0)-m.pos.x,(o.oPosZ or 0)-m.pos.z
local cR=math.sqrt(dx*dx+dz*dz)
if cR>1 then
o.oPosX=(o.oPosX or 0)+dx/cR*enemies.KNOCK_BACK
o.oPosZ=(o.oPosZ or 0)+dz/cR*enemies.KNOCK_BACK
end
bk.x,bk.z=o.oPosX,o.oPosZ
if OF.util.asks(OF.sounds,"play_from")and SOUND_OBJ_BULLY_METAL~=nil then
OF.sounds.play_from(o,SOUND_OBJ_BULLY_METAL)
end
b5(o,bk.n)
return"shrugged"
end
function enemies.toughen(o,entry)
local bl=O[o]
if bl==nil or o==nil then return false end
if bl.what~=entry.key or o.activeFlags==0 then
O[o]=nil
return false
end
local cS=enemies.stop("tough")
if cS==nil or(cS.takes or 1)<=1 then
O[o]=nil
return false
end
if enemies.stunned(o)>0 then
bl.stun=bl.stun-1
if bl.x~=nil then o.oPosX,o.oPosZ=bl.x,bl.z end
o.oForwardVel=0
return true
end
if enemies.angry(o)then return bJ(o,enemies.ANGRY_SPEED)end
return false
end
hook_event(HOOK_ON_ATTACK_OBJECT,function(m,o)
enemies.take_hit(m,o)
end,{group="FREE"})
local ah=nil
function enemies.heals(entry)
local key=(entry~=nil and entry.boss)and"bosshurt"or"hurt"
local cT=enemies.stop(key)
return cT~=nil and cT.heals==true
end
function enemies.turn_hurt_round(m,was)
if m==nil or type(was)~="number"then return 0 end
local now=m.hurtCounter or 0
local bn=now-was
if bn<=0 then return 0 end
m.hurtCounter=was
local ci=(m.healCounter or 0)+bn
if ci>255 then ci=255 end
m.healCounter=ci
return bn
end
function enemies.watch_interact(m,o)
ah=nil
if m==nil or o==nil then return false end
if m.playerIndex~=0 then return false end
local bQ=enemies.tune()
local any=(bQ.hurt~=nil and bQ.hurt.heals==true)
or(bQ.boss~=nil and bQ.boss.heals==true)
if not any then return false end
local entry=enemies.roster_of(o)
if entry==nil or not enemies.heals(entry)then return false end
ah=m.hurtCounter or 0
return true
end
function enemies.settle_interact(m)
local was=ah
ah=nil
if was==nil then return 0 end
return enemies.turn_hurt_round(m,was)
end
function enemies.forget_interact()
ah=nil
end
function enemies.build_page(panel)
local rows={}
table.insert(rows,panel.label_row(enemies.page_line()))
table.insert(rows,panel.label_row(
OF.lang.t("These reach the course itself, on every machine at once.")))
table.insert(rows,panel.label_row(OF.lang.t(
"What an enemy hit costs and Boss damage carry a box of your own. The rest are "
.."the lobby's: an enemy has one size and one place it is standing.")))
if not OF.groups.free_here()then
local cU="A round has the course - the lobby's own come back after it."
if T()~=nil then
cU="This round asks for beaten enemies back - the lobby's own come back after it."
end
table.insert(rows,panel.label_row(OF.lang.t(cU)))
end
table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Reset this page"),255,140,90,
function()OF.util.report(enemies.ask_clear())end),
OF.lang.t("every setting on this page back to how the course ships, for everybody")))
for _,row in ipairs(enemies.ROWS)do
local key=row.key
local step,dl=enemies.in_force(key)
local bo,bR=enemies.panel_step(key)
if bR then step=bo end
local help=OF.lang.t(row.help)
if key=="dress"and panel.PAGES~=nil and panel.PAGES.enemydress~=nil then
local text=OF.lang.t(row.name).."..."
local built=panel.with_help(panel.with_right(panel.gated_row("speedrun",text,
255,255,255,function()panel.go("enemydress")end),
OF.lang.t(row.steps[step].name)),help)
if bR then built=panel.pending_row(built,step)end
table.insert(rows,built)
elseif not row.mine then
local text=row.name..": "..row.steps[step].name
local built=panel.with_help(panel.gated_row("speedrun",text,
255,255,255,
function()OF.util.report(enemies.next_step(key))end),help)
built=panel.with_slider(built,step-1,(row.shown or#row.steps)-1,
function(wanted)
OF.util.report(enemies.ask_step(key,wanted+1))
end)
if bR then built=panel.pending_row(built,step)end
table.insert(rows,built)
else
local ai=bo
local b6=ai~=row.plain
local mine=enemies.mine_state(key)
if enemies.suspended(key)then
help=OF.lang.t(
"put away until the round ends - your setting is kept")
end
local built=panel.with_help(panel.two_box({
lobbyOn=b6,
mineBox=panel.mine_shown(mine,b6),
name=OF.lang.t(row.name),
lobbyNeed="speedrun",
mineNeed="powerup_self",
r=255,g=255,b=255,
onLobby=function()
OF.util.report(enemies.next_step(key))
end,
onMine=function()
local cV=enemies.in_force(key,true)
local want=panel.next_mine_level(mine,
cV-row.plain,
#row.steps-row.plain,ai-row.plain)
if want==nil then
OF.util.report(enemies.set_mine(key,nil))
return
end
OF.util.report(enemies.set_mine_step(key,want+row.plain))
end,
}),help)
local cj=ai~=row.plain and OF.lang.t(row.steps[ai].name)or nil
local bp=nil
local ab=nil
if mine==false then ab=row.plain
elseif mine==true then ab=enemies.in_force(key,true)end
if ab~=nil and row.steps[ab]~=nil then
bp=OF.lang.t(row.steps[ab].name)
end
local b7,cx=panel.two_box_column(cj,bp,mine~=nil)
built=panel.level_right(built,b7~=nil,b7)
built.rightMine=cx
local function bE(bq)
if bq==nil then return OF.lang.t("follow lobby")end
local cW=row.steps[bq]
return cW~=nil and OF.lang.t(cW.name)or tostring(bq)
end
local br=panel.next_mine_level(mine,
(enemies.in_force(key,true))-row.plain,
#row.steps-row.plain,ai-row.plain)
local aJ=ai+1
if aJ>#row.steps then aJ=1 end
built=panel.two_slider(built,{
steps=#row.steps-1,room=ai-1,
mine=ab~=nil and(ab-1)or nil,
mayRoom=panel.may("speedrun"),mayMine=panel.may("powerup_self"),
setRoom=function(wanted)
OF.util.report(enemies.ask_step(key,wanted+1))
end,
setMine=function(wanted)
OF.util.report(enemies.set_mine_step(key,wanted+1))
end,
clearMine=function()OF.util.report(enemies.set_mine(key,nil))end,
roomNext=bE(aJ),
mineNext=bE(br~=nil and(br+row.plain)or nil),
})
if bR then built=panel.pending_row(built,ai)end
table.insert(rows,built)
end
end
local cX=enemies.owed()
if cX>0 then
table.insert(rows,panel.label_row(OF.lang.fill(
"Waiting to come back: @",tostring(cX))))
end
if enemies.refused>0 then
table.insert(rows,panel.label_row(OF.lang.fill(
"Turned away: @, the course was already owed @",
tostring(enemies.refused),tostring(enemies.MOST_OWED))))
end
if OF.util.asks(OF.rules,"rows_for")then
for _,r in ipairs(OF.rules.rows_for(panel,"enemies",true))do
table.insert(rows,r)
end
local b8=OF.rules.rows_for(panel,"singlelevels",true)
if#b8>0 then
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("Single levels")),
"rows that change one place in the game"))
for _,r in ipairs(b8)do
table.insert(rows,r)
end
end
end
table.insert(rows,panel.back_row())
return rows
end
hook_on_sync_table_change(gGlobalSyncTable,"ofEnemy","enemies",function()
if OF.util.asks(OF.guard,"repair")then OF.guard.repair("ofEnemy")end
enemies.forget_tune()
end)
function enemies.hit_keep()
local ck=enemies.tune().hurt
if ck==nil or ck.keep==nil then return nil end
return ck.keep
end
function enemies.ignores_players()
local cY=enemies.stop("reach")
return cY~=nil and cY.ignore==true
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.enemies==nil then
panel.PAGES.enemies={
title="The enemies",tab="room",up="room",
build=function()return enemies.build_page(panel)end,
}
end
if panel.PAGES.enemydress==nil then
panel.PAGES.enemydress={
title="Every enemy is",tab="room",up="enemies",
build=function()return enemies.build_dress_page(panel)end,
}
end
end,{group="FREE"})
function enemies.build_dress_page(panel)
local rows={}
local row=nil
for _,r in ipairs(enemies.ROWS)do if r.key=="dress"then row=r end end
if row==nil then
table.insert(rows,panel.back_row())
return rows
end
local step=enemies.in_force("dress")
local cl,dg=enemies.panel_step("dress")
if dg then step=cl end
local function add(index)
local s=row.steps[index]
local on=index==step
local text=(on and"> "or"")..OF.lang.t(s.name)
table.insert(rows,panel.gated_row("speedrun",text,
255,on and 220 or 255,on and 120 or 255,
function()
OF.util.report(enemies.ask_step("dress",index))
end))
end
table.insert(rows,panel.label_row(OF.lang.t(
"Model, hitbox and damage - a dress, not a behaviour.")))
add(1)
for g,group in ipairs(enemies.DRESS_GROUPS)do
local mine={}
for index=2,#row.steps do
local cs=row.steps[index].dress
if cs~=nil and enemies.dress_group(cs)==g then mine[#mine+1]=index end
end
if#mine>0 then
table.insert(rows,panel.header_row(OF.lang.t(group.name)))
for _,index in ipairs(mine)do add(index)end
end
end
table.insert(rows,panel.back_row())
return rows
end
hook_event(HOOK_ON_LEVEL_INIT,function()
enemies.forget_held()
enemies.forget_queue()
enemies.forget_interact()
enemies.forget_tune()
enemies.forget_tough()
end,{group="FREE"})
hook_event(HOOK_ALLOW_INTERACT,function(m,o)
enemies.watch_interact(m,o)
end,{group="FREE"})
hook_event(HOOK_ON_INTERACT,function(m)
enemies.settle_interact(m)
end,{group="FREE"})
hook_event(HOOK_UPDATE,function()
enemies.put_back_due()
end,{group="FREE"})
hook_event(HOOK_ON_PACKET_RECEIVE,bU,{group="FREE"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
aL[o]=nil
enemies.forget_tough_of(o)
local back=enemies.tune().back
if back==nil or back.seconds==nil then return end
if OF.util.asks(OF.modifiers,"bomb_marked")
and OF.modifiers.bomb_marked(o)then
return
end
local entry=enemies.roster_of(o)
if entry==nil or entry.boss then return end
enemies.remember_fallen(o,entry)
end,{group="FREE"})
enemies.installed={}
for _,entry in ipairs(enemies.ROSTER)do
if entry.bhv~=nil then
local mine=entry
local loop=function(o)
if mine.key=="bobomb"and enemies.is_thrown(o)then
enemies.tune_object(o,mine)
return
end
enemies.tune_object(o,mine)
enemies.toughen(o,mine)
end
if at_load("hook_behavior",entry.bhv,entry.list,false,nil,loop)
~=nil then
table.insert(enemies.installed,entry.key)
end
end
end
enemies.CADENCE_FROM=2
local function aQ(...)
local da={}
for _,a in ipairs({...})do da[a]=true end
return da
end
enemies.CADENCE={
{key="thwomp",name="Thwomp",bhv=id_bhvThwomp,list=OBJ_LIST_SURFACE,
acts=aQ(0,1,3,4),rise=0,riseStep=10},
{key="thwomp2",name="Thwomp",bhv=id_bhvThwomp2,list=OBJ_LIST_SURFACE,
acts=aQ(0,1,3,4),rise=0,riseStep=10},
{key="grindel",name="Grindel",bhv=id_bhvGrindel,list=OBJ_LIST_SURFACE,
acts=aQ(0,1,3,4),rise=0,riseStep=10},
{key="toxbox",name="Tox Box",bhv=id_bhvToxBox,list=OBJ_LIST_SURFACE,
acts=aQ(1,2,3)},
{key="whomp",name="Whomp",bhv=id_bhvSmallWhomp,list=OBJ_LIST_SURFACE,
acts=aQ(4,6)},
{key="piranha",name="Piranha Plant",bhv=id_bhvPiranhaPlant,
list=OBJ_LIST_GENACTOR,acts=aQ(PIRANHA_PLANT_ACT_WOKEN_UP or 3)},
{key="firepiranha",name="Fire Piranha",bhv=id_bhvFirePiranhaPlant,
list=OBJ_LIST_GENACTOR,acts=aQ(FIRE_PIRANHA_PLANT_ACT_HIDE or 0)},
{key="snufit",name="Snufit",bhv=id_bhvSnufit,list=OBJ_LIST_GENACTOR,
acts=aQ(SNUFIT_ACT_IDLE or 0)},
}
enemies.CADENCE_REFUSED={
"koopa","bully","chillbully","bigbully","bigchill","moneybag","mri",
"chomp","amp","circleamp","heaveho","wiggler","kingbobomb","bigboo",
"eyerok","whomp_king","spindel","flamethrower",
}
function enemies.cadence_ticks(a4)
a4=a4 or enemies.tune()
if a4==nil or a4.freeze or a4.speedMatch then return 0 end
if(a4.speed or 1)>=enemies.CADENCE_FROM then return 1 end
return 0
end
function enemies.hasten(o,entry)
if o==nil or entry==nil then return false end
local cZ=enemies.tune()
if enemies.cadence_ticks(cZ)<=0 then return false end
if cZ.still and not ag(ad(o))then return false end
local ct=o.oAction
if ct==nil or not entry.acts[ct]then return false end
if o.oPrevAction~=nil and o.oPrevAction~=ct then return false end
local cu=tonumber(o.oTimer)or 0
if cu>=0x3FFFFFFF then return false end
o.oTimer=cu+1
if entry.rise~=nil and ct==entry.rise then
o.oPosY=(o.oPosY or 0)+(entry.riseStep or 0)
end
return true
end
enemies.cadenceInstalled={}
for _,entry in ipairs(enemies.CADENCE)do
if entry.bhv~=nil then
local mine=entry
local loop=function(o)enemies.hasten(o,mine)end
if at_load("hook_behavior",entry.bhv,entry.list,false,nil,loop)~=nil then
table.insert(enemies.cadenceInstalled,entry.key)
end
end
end
function enemies.count()
return#enemies.installed
end
