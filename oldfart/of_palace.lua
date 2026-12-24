OF=OF or{}
OF.palace=OF.palace or{}
local G=OF.palace
function G.map_here()return OF.mappacks.has(G.KEY)end
G.KEY="coinpalace"
G.NAME="The Coin Palace"
G.PLACES={
{kind="prizes",n=1,x=-1075,y=0,z=1500,yaw=90,w=380,d=170,zone="foyer"},
{kind="table",n=1,x=-2550,y=0,z=-2750,yaw=0,w=860,d=860,zone="club"},
{kind="table",n=2,x=-1650,y=0,z=-2750,yaw=0,w=860,d=860,zone="club"},
{kind="table",n=3,x=-3450,y=0,z=-2750,yaw=0,w=700,d=700,zone="club"},
{kind="table",n=4,x=-750,y=0,z=-2750,yaw=0,w=700,d=700,zone="club"},
{kind="table",n=5,x=-3450,y=0,z=-1600,yaw=0,w=700,d=700,zone="club"},
{kind="table",n=6,x=-2550,y=0,z=-1600,yaw=0,w=700,d=700,zone="club"},
{kind="table",n=7,x=-1650,y=0,z=-1600,yaw=0,w=700,d=700,zone="club"},
{kind="table",n=8,x=-750,y=0,z=-1600,yaw=0,w=700,d=700,zone="club"},
{kind="claw",n=1,x=620,y=0,z=-3320,yaw=0,w=160,d=160,zone="casino"},
{kind="claw",n=2,x=790,y=0,z=-3320,yaw=0,w=160,d=160,zone="casino"},
{kind="claw",n=3,x=960,y=0,z=-3320,yaw=0,w=160,d=160,zone="casino"},
{kind="claw",n=4,x=1130,y=0,z=-3320,yaw=0,w=160,d=160,zone="casino"},
{kind="rollball",n=1,x=2900,y=0,z=-3050,yaw=0,w=120,d=700,zone="casino"},
{kind="rollball",n=2,x=3030,y=0,z=-3050,yaw=0,w=120,d=700,zone="casino"},
{kind="rollball",n=3,x=3160,y=0,z=-3050,yaw=0,w=120,d=700,zone="casino"},
{kind="rollball",n=4,x=3290,y=0,z=-3050,yaw=0,w=120,d=700,zone="casino"},
{kind="slot",n=1,x=1435,y=0,z=-1955,yaw=180,w=100,d=90,zone="casino"},
{kind="slot",n=2,x=1565,y=0,z=-1955,yaw=180,w=100,d=90,zone="casino"},
{kind="slot",n=3,x=1435,y=0,z=-1845,yaw=0,w=100,d=90,zone="casino"},
{kind="slot",n=4,x=1565,y=0,z=-1845,yaw=0,w=100,d=90,zone="casino"},
{kind="gleam",n=1,x=2635,y=0,z=-1935,yaw=180,w=80,d=70,zone="casino"},
{kind="gleam",n=2,x=2765,y=0,z=-1935,yaw=180,w=80,d=70,zone="casino"},
{kind="gleam",n=3,x=2635,y=0,z=-1865,yaw=0,w=80,d=70,zone="casino"},
{kind="gleam",n=4,x=2765,y=0,z=-1865,yaw=0,w=80,d=70,zone="casino"},
{kind="snake",n=1,x=-3555,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="snake",n=2,x=-3445,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="snake",n=3,x=-3555,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="snake",n=4,x=-3445,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="prism",n=1,x=-2705,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="prism",n=2,x=-2595,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="prism",n=3,x=-2705,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="prism",n=4,x=-2595,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="bricks",n=1,x=-1855,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="bricks",n=2,x=-1745,y=0,z=1515,yaw=180,w=80,d=70,zone="arcade"},
{kind="bricks",n=3,x=-1855,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="bricks",n=4,x=-1745,y=0,z=1585,yaw=0,w=80,d=70,zone="arcade"},
{kind="neon",n=1,x=-3555,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="neon",n=2,x=-3445,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="neon",n=3,x=-3555,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="neon",n=4,x=-3445,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="paddle",n=1,x=-2705,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="paddle",n=2,x=-2595,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="paddle",n=3,x=-2705,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="paddle",n=4,x=-2595,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="volley",n=1,x=-1855,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="volley",n=2,x=-1745,y=0,z=2615,yaw=180,w=80,d=70,zone="arcade"},
{kind="volley",n=3,x=-1855,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="volley",n=4,x=-1745,y=0,z=2685,yaw=0,w=80,d=70,zone="arcade"},
{kind="billiards",n=1,x=2200,y=0,z=1450,yaw=0,w=340,d=190,zone="lounge"},
{kind="billiards",n=2,x=3100,y=0,z=1450,yaw=0,w=340,d=190,zone="lounge"},
{kind="billiards",n=3,x=2200,y=0,z=2250,yaw=0,w=340,d=190,zone="lounge"},
{kind="billiards",n=4,x=3100,y=0,z=2250,yaw=0,w=340,d=190,zone="lounge"},
{kind="pinball",n=1,x=1900,y=0,z=3095,yaw=180,w=170,d=330,zone="lounge"},
{kind="pinball",n=2,x=2120,y=0,z=3095,yaw=180,w=170,d=330,zone="lounge"},
{kind="pinball",n=3,x=2340,y=0,z=3095,yaw=180,w=170,d=330,zone="lounge"},
{kind="pinball",n=4,x=2560,y=0,z=3095,yaw=180,w=170,d=330,zone="lounge"},
{kind="bowling",n=1,x=5300,y=0,z=-2400,yaw=270,w=1300,d=150,zone="sports"},
{kind="bowling",n=2,x=5300,y=0,z=-2240,yaw=270,w=1300,d=150,zone="sports"},
{kind="bowling",n=3,x=5300,y=0,z=-2080,yaw=270,w=1300,d=150,zone="sports"},
{kind="bowling",n=4,x=5300,y=0,z=-1920,yaw=270,w=1300,d=150,zone="sports"},
{kind="hoops",n=1,x=7525,y=0,z=-2110,yaw=180,w=128,d=272,zone="sports"},
{kind="hoops",n=2,x=7675,y=0,z=-2110,yaw=180,w=128,d=272,zone="sports"},
{kind="hoops",n=3,x=7525,y=0,z=-1790,yaw=0,w=128,d=272,zone="sports"},
{kind="hoops",n=4,x=7675,y=0,z=-1790,yaw=0,w=128,d=272,zone="sports"},
{kind="puck",n=1,x=5300,y=0,z=-800,yaw=0,w=220,d=400,zone="sports"},
{kind="kicker",n=1,x=5300,y=0,z=950,yaw=0,w=330,d=300,zone="sports"},
{kind="puck",n=2,x=5820,y=0,z=-800,yaw=0,w=220,d=400,zone="sports"},
{kind="kicker",n=2,x=5860,y=0,z=950,yaw=0,w=330,d=300,zone="sports"},
{kind="puck",n=3,x=6340,y=0,z=-800,yaw=0,w=220,d=400,zone="sports"},
{kind="kicker",n=3,x=6420,y=0,z=950,yaw=0,w=330,d=300,zone="sports"},
{kind="puck",n=4,x=6860,y=0,z=-800,yaw=0,w=220,d=400,zone="sports"},
{kind="kicker",n=4,x=6980,y=0,z=950,yaw=0,w=330,d=300,zone="sports"},
{kind="darts",n=1,x=5110,y=0,z=2700,yaw=180,w=160,d=60,zone="sports"},
{kind="darts",n=2,x=5370,y=0,z=2700,yaw=180,w=160,d=60,zone="sports"},
{kind="darts",n=3,x=5630,y=0,z=2700,yaw=180,w=160,d=60,zone="sports"},
{kind="darts",n=4,x=5890,y=0,z=2700,yaw=180,w=160,d=60,zone="sports"},
}
G.DRESS={
{m="chase",x=-1500,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-1300,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-1100,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-900,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=900,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=1100,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=1300,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=1500,y=690,z=-490,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-2950,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-2750,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-2550,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-2350,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=2350,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=2550,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=2750,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=2950,y=690,z=490,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=-600,y=0,z=0,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=600,y=0,z=0,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=3800,y=0,z=0,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="star",x=0,y=1450,z=1700,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-330,y=1260,z=1150,yaw=180,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=-110,y=1260,z=1150,yaw=180,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=110,y=1260,z=1150,yaw=180,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=330,y=1260,z=1150,yaw=180,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=-330,y=1260,z=2250,yaw=0,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=-110,y=1260,z=2250,yaw=0,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=110,y=1260,z=2250,yaw=0,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="chase",x=330,y=1260,z=2250,yaw=0,pitch=0,roll=0,sx=1.1,sy=1.0,sz=1.0},
{m="lane",x=0,y=0,z=760,yaw=90,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=-1200,y=0,z=-900,yaw=90,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=1410,y=30,z=-2032,yaw=180,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=1590,y=30,z=-2032,yaw=180,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=1410,y=30,z=-1768,yaw=0,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=1590,y=30,z=-1768,yaw=0,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=2610,y=30,z=-2032,yaw=180,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=2790,y=30,z=-2032,yaw=180,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=2610,y=30,z=-1768,yaw=0,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="chase",x=2790,y=30,z=-1768,yaw=0,pitch=0,roll=0,sx=0.9,sy=1.0,sz=1.0},
{m="lane",x=1200,y=0,z=-900,yaw=90,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-3592,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-3408,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-2863,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.067,sy=1.0,sz=1.0},
{m="chase",x=-2650,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.067,sy=1.0,sz=1.0},
{m="chase",x=-2437,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.067,sy=1.0,sz=1.0},
{m="chase",x=-2024,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.12,sy=1.0,sz=1.0},
{m="chase",x=-1800,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.12,sy=1.0,sz=1.0},
{m="chase",x=-1576,y=820,z=1500,yaw=180,pitch=0,roll=0,sx=1.12,sy=1.0,sz=1.0},
{m="chase",x=-3788,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.96,sy=1.0,sz=1.0},
{m="chase",x=-3596,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.96,sy=1.0,sz=1.0},
{m="chase",x=-3404,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.96,sy=1.0,sz=1.0},
{m="chase",x=-3212,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.96,sy=1.0,sz=1.0},
{m="chase",x=-2926,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-2742,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-2558,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-2374,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=0.92,sy=1.0,sz=1.0},
{m="chase",x=-2100,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-1900,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-1700,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="chase",x=-1500,y=820,z=2600,yaw=180,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=-2650,y=0,z=860,yaw=270,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=2650,y=0,z=860,yaw=270,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="disco",x=5800,y=1150,z=-1700,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
{m="lane",x=4760,y=0,z=0,yaw=0,pitch=0,roll=0,sx=1.0,sy=1.0,sz=1.0},
}
G.ROOMS={
{key="hall",id=2,x0=-4000,x1=4400,z0=-500,z1=500},
{key="foyer",id=3,x0=-1200,x1=1200,z0=500,z1=2900},
{key="club",id=4,x0=-4000,x1=-200,z0=-3500,z1=-600},
{key="casino",id=5,x0=200,x1=4000,z0=-3500,z1=-600},
{key="arcade",id=6,x0=-4000,x1=-1300,z0=600,z1=3300},
{key="lounge",id=7,x0=1300,x1=4000,z0=600,z1=3300},
{key="sports",id=8,x0=4500,x1=8500,z0=-2700,z1=2700},
}
G.DOORS={
{room="club",x=-1200,z=-550,yaw=0},
{room="casino",x=1200,z=-550,yaw=0},
{room="arcade",x=-2650,z=550,yaw=180},
{room="lounge",x=2650,z=550,yaw=180},
{room="sports",x=4450,z=0,yaw=270},
}
G.BOUNDS={x0=-4000,x1=8500,z0=-3500,z1=3300,foyer={x0=-1200,x1=1200,z1=2900}}
G.ARCADE_NAMES={
snake="Snake",bricks="Brick Bash",neon="Neon Swarm",paddle="Paddle Duel",
pinball="Pinball",gleam="Gleam Cascade",volley="Block Volley",
prism="Prism Pop",
}
G.SPOT_WORDS={
table="Card table",slot="Slot machine",rollball="Roll lane",claw="Prize claw",
puck="Puck table",kicker="Kicker table",free="Room for the next cabinet",
}
G.HOUSE_KINDS={slot=true,roulette=true,blackjack=true,baccarat=true}
G.HOUSE_KEY="ofCpHouse"
G.DRESS_MODELS={
star="of_cp_star_geo",chase="of_cp_chase_geo",lane="of_cp_lane_geo",
disco="of_cp_disco_geo",pad="of_cp_pad_geo",
}
G.SCROLLS={
{"of_cp_chase_shape_bulbs",2,0},
{"of_cp_lane_shape_chev",3,0},
{"of_cp_pad_shape_frame",2,0},
{"of_cp_star_shape_ring",2,0},
{"of_cp_disco_shape_mirror",1,0},
}
G.SCROLL_PERIOD=128
G.SCROLL_SIZE=124
G.SPAWN_A_FRAME=24
G.LABEL_EVERY=8
G.LABEL_NEAR=420
G.EXIT_NEAR=160
G.STAR_SPIN=0x60
G.DISCO_SPIN=0x90
G.PAD_LIFT=18
G.HALL_ID=100000
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local ab={}
local function model(name)
if ab[name]==nil then ab[name]=at_load("smlua_model_util_get_id",name)or false end
return ab[name]or nil
end
G.model=model
function G.level()
local A=OF.arena
if A==nil or type(A.find)~="function"then return nil end
if not G.map_here()then return nil end
local place=A.find(G.KEY)
return place~=nil and type(place.level)=="number"and place.level or nil
end
function G.place()
local A=OF.arena
if A==nil or type(A.find)~="function"then return nil end
return A.find(G.KEY)
end
function G.holds(i)
local level=G.level()
if level==nil then return false end
local aN=gNetworkPlayers[i or 0]
if aN==nil or not aN.connected then return false end
return aN.currLevelNum==level
end
function G.here()
return G.holds(0)
end
function G.house_games()
local v=gGlobalSyncTable~=nil and gGlobalSyncTable[G.HOUSE_KEY]or nil
return v~=0
end
function G.set_house_games(on)
if not OF.util.is_host()then return false end
OF.util.publish(G.HOUSE_KEY,on and 1 or 0)
return true
end
function G.shut(kind)
return G.HOUSE_KINDS[kind]==true and not G.house_games()
end
G.PLACERS={}
function G.placer(kind,fn)
if type(kind)~="string"or type(fn)~="function"then return false end
G.PLACERS[kind]=fn
G.dirty=true
return true
end
function G.places(kind)
local out={}
for _,row in ipairs(G.PLACES)do
if kind==nil or row.kind==kind then out[#out+1]=row end
end
return out
end
local function R(aT)return math.floor((aT or 0)*0x10000/360+0.5)%0x10000 end
G.yaw_of=R
local function face(o,yaw,aI,aO)
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw or 0,aI or 0,aO or 0
o.oMoveAngleYaw=o.oFaceAngleYaw
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,o.header.gfx.angle,o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll)
end
end
local function put(bhv,name,x,y,z,fn)
local id=model(name)
if id==nil or bhv==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
if bhv~=id_bhvStaticObject and OF.util.asks(OF.cabinet,"solid_dirty")then OF.cabinet.solid_dirty()end
return OF.slots.spawn_non_sync(bhv,id,x,y,z,fn)
end
local function ae(row)
local PB=OF.pinball
if PB==nil or PB.BHV==nil then return nil end
return put(PB.BHV,"of_pb_table_geo",row.x,row.y,row.z,function(o)
o.oBehParams=G.HALL_ID+row.n
face(o,R(row.yaw))
end)
end
local function am(row)
return put(id_bhvStaticObject,G.DRESS_MODELS.pad,row.x,row.y+G.PAD_LIFT,row.z,function(o)
OF.util.optional("obj_scale_xyz",nil,o,(row.w+40)/400,0.25,(row.d+40)/400)
o.oDrawingDistance=3500
face(o,R(row.yaw))
end)
end
local function ak(row)
local C=OF.cabinet
local ap=C~=nil and type(C.GAMES)=="table"and C.GAMES[row.kind]or nil
if ap==nil or ap.bhv==nil or ap.geo==nil then return nil end
return put(ap.bhv,ap.geo,row.x,row.y,row.z,function(o)
o.oBehParams=G.HALL_ID+row.n
face(o,R(row.yaw))
end)
end
function G.placer_of(kind)
if G.PLACERS[kind]~=nil then return G.PLACERS[kind],false end
local C=OF.cabinet
local aD=C~=nil and type(C.GAMES)=="table"and C.GAMES[kind]or nil
if aD~=nil and aD.bhv~=nil and aD.geo~=nil then return ak,false end
if kind=="pinball"then return ae,false end
return am,true
end
local function aq(o)
o.oDrawingDistance=20000
OF.util.optional("obj_scale",nil,o,0.25)
end
local function av(o)
local step=o.oBehParams==2 and G.DISCO_SPIN or G.STAR_SPIN
o.oFaceAngleYaw=(o.oFaceAngleYaw+step)%0x10000
end
G.SPIN_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,aq,av,"of palace spin")
G.objects={}
G.objSer={}
G.pads={}
G.queue=nil
G.inside=false
G.dirty=false
G.cameFrom=nil
local function aP(o)return o==nil or o.activeFlags==0 end
function G.take(ai)
if not ai then
local aQ=G.objSer
for i,o in ipairs(G.objects)do
OF.util.drop_own(o,aQ[i])
end
end
G.cull_release(ai)
G.objects,G.objSer,G.pads,G.queue,G.doors={},{},{},nil,{}
if OF.pinball~=nil and type(OF.pinball.forget_scans)=="function"then OF.pinball.forget_scans()end
end
function G.keep(o)
local n=#G.objects+1
G.objects[n]=o
G.objSer[n]=OF.util.ser~=nil and OF.util.ser(o)or nil
end
function G.start_build()
G.take(false)
if OF.mappacks.feature_says("a.palace")~=nil then
G.queue=nil
return
end
G.queue={i=1,j=1,doors=false}
end
function G.build_step()
local q=G.queue
if q==nil then return 0 end
local made=0
while made<G.SPAWN_A_FRAME and q.i<=#G.PLACES do
local row=G.PLACES[q.i]
q.i=q.i+1
local fn,az=G.placer_of(row.kind)
local ok,o=pcall(fn,row)
if ok and o~=nil then
G.keep(o)
if az then G.pads[#G.pads+1]={o=o,row=row}end
end
made=made+1
end
while made<G.SPAWN_A_FRAME and q.j<=#G.DRESS do
local d=G.DRESS[q.j]
q.j=q.j+1
local name=G.DRESS_MODELS[d.m]
local ao=d.m=="star"or d.m=="disco"
local o=put(ao and G.SPIN_BHV or id_bhvStaticObject,name,d.x,d.y,d.z,function(o)
if ao then o.oBehParams=d.m=="disco"and 2 or 1 end
OF.util.optional("obj_scale_xyz",nil,o,0.25*(d.sx or 1),0.25*(d.sy or 1),0.25*(d.sz or 1))
o.oDrawingDistance=ao and 20000 or 6000
face(o,R(d.yaw),R(d.pitch),R(d.roll))
end)
if o~=nil then G.keep(o)end
made=made+1
end
if q.i>#G.PLACES and q.j>#G.DRESS then
if not q.doors then
q.doors=true
G.doors_build()
end
G.queue=nil
if OF.pinball~=nil and type(OF.pinball.forget_scans)=="function"then OF.pinball.forget_scans()end
end
return made
end
function G.count()
local n=0
for _,o in ipairs(G.objects)do if not aP(o)then n=n+1 end end
return n
end
local T={}
local N={}
function G.scroll_cmd(i)
local aE=T[i]
if aE~=nil then return aE or nil end
local row=G.SCROLLS[i]
local get,at,op=rawget(_G,"gfx_get_from_name"),rawget(_G,"gfx_get_command"),rawget(_G,"gfx_get_op")
local cmd=false
if row~=nil and get~=nil and at~=nil and op~=nil then
local ok,list=pcall(get,row[1])
if ok and list~=nil then
local aU,c=pcall(at,list,0)
if aU and c~=nil and op(c)==0xF2 then cmd=c end
end
end
T[i]=cmd
return cmd or nil
end
function G.scroll_step(now)
local aK=rawget(_G,"gfx_set_command")
if aK==nil then return 0 end
local written=0
local aW,S=G.SCROLL_PERIOD,G.SCROLL_SIZE
for i,row in ipairs(G.SCROLLS)do
local cmd=G.scroll_cmd(i)
if cmd~=nil then
local s=math.floor(now*row[2])%aW
local t=math.floor(now*row[3])%aW
local key=s*256+t
if N[i]~=key then
N[i]=key
aK(cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,s,t,s+S,t+S)
written=written+1
end
end
end
return written
end
function G.scroll_rest()
local aL=rawget(_G,"gfx_set_command")
if aL==nil then return 0 end
local n=0
for i in ipairs(G.SCROLLS)do
local cmd=T[i]
if cmd and N[i]~=nil and N[i]~=0 then
pcall(aL,cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,0,0,G.SCROLL_SIZE,G.SCROLL_SIZE)
n=n+1
end
N[i]=nil
end
return n
end
G.labelRow=nil
local U=0
function G.find_label(m)
U=U+1
if U%G.LABEL_EVERY~=0 then return G.labelRow end
G.labelRow=nil
if m==nil then return nil end
local best,bd=nil,G.LABEL_NEAR*G.LABEL_NEAR
for _,p in ipairs(G.pads)do
local r=p.row
local dx,dz=m.pos.x-r.x,m.pos.z-r.z
local d=dx*dx+dz*dz
if d<bd then best,bd=r,d end
end
G.labelRow=best
return best
end
function G.label_lines(row)
local name=OF.lang.t(G.SPOT_WORDS[row.kind]or row.kind)
if row.kind=="free"then return name,OF.lang.t("the arcade grows here")end
local aF=name.." "..tostring(row.n)
if G.shut(row.kind)then return aF,OF.lang.t("closed by the host")end
return aF,OF.lang.t("opening soon")
end
function G.label_text(row)
local aR,aJ=G.label_lines(row)
return aR.." - "..aJ
end
local X,ad={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_label()
if not G.inside then return false end
local row=G.labelRow
if row==nil then return false end
local H=OF.hud
if H==nil or type(H.plate)~="function"or type(H.text_mid)~="function"
or type(H.ink_width)~="function"then return false end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return false end
X.x,X.y,X.z=row.x,row.y+160,row.z
djui_hud_set_resolution(RESOLUTION_DJUI)
if not OF.util.world_screen(X,ad)then return false end
local aG,aA=G.label_lines(row)
local w=math.max(H.ink_width(aG,"body"),H.ink_width(aA,"body"))+40
local h=64
local x,y=math.floor(ad.x-w/2),math.floor(ad.y-h)
H.plate(x,y,w,h,{strip=G.shut(row.kind)and"bad"or"accent",lit=true})
H.text_mid(aG,x+18,y+19,"body","ink",255,"left")
H.text_mid(aA,x+18,y+45,"body","ink2",255,"left")
return true
end
function G.exit_check(m)
if m==nil or G.queue~=nil then return false end
local B=G.BOUNDS.foyer
if math.abs(m.pos.x)>420 or m.pos.z<B.z1-G.EXIT_NEAR or m.pos.y>400 then return false end
if OF.util.action_group(m.action or 0)==OF.util.action_group(ACT_GROUP_AUTOMATIC or 0)then return false end
local back=G.cameFrom
local level=back~=nil and back.level or LEVEL_CASTLE_GROUNDS or 16
local area=back~=nil and back.area or 1
local aM=back~=nil and back.act or 0
if level==G.level()then level,area,aM=LEVEL_CASTLE_GROUNDS or 16,1,0 end
if OF.net==nil or type(OF.net.warp_local)~="function"then return false end
OF.net.warp_local(level,area,aM)
return true
end
G.DOOR_OPEN=560
G.DOOR_SEE=1500
G.DOOR_FRAMES=9
G.DOOR_SLIDE=240
G.DOOR_LEAF_X=120
G.DOOR_LEAF_Z=14
G.CULL_EVERY=6
G.CULL_LISTS={1,2,4,5,6,8,9,10,11,12}
G.DOOR_MODELS={frame="of_cp_doorframe_geo",leaf="of_cp_doorleaf_geo"}
G.doors={}
G.roomDrawn=nil
G.hidden={}
function G.room_at(x,z)
for _,r in ipairs(G.ROOMS or{})do
if x>=r.x0 and x<=r.x1 and z>=r.z0 and z<=r.z1 then return r end
end
return nil
end
local function aa(key)
for _,r in ipairs(G.ROOMS or{})do if r.key==key then return r.id end end
return nil
end
local function aw(room)
for _,r in ipairs(G.ROOMS or{})do if r.id==room then return true end end
return false
end
local function ax(aV)
local lk,ms=rawget(_G,"gLakituState"),rawget(_G,"gMarioStates")
local m=ms~=nil and ms[0]or nil
local spots={aV,lk~=nil and lk.focus or nil,m~=nil and m.pos or nil}
for i=1,3 do
local s=spots[i]
local r=s~=nil and G.room_at(s.x,s.z)or nil
if r~=nil then return r.id end
end
return aa("foyer")
end
function G.room_pick(room,aB)
local pick=nil
if not aw(room)then
room=ax(aB)
pick=room
end
if aB~=nil and(room==aa("hall")or room==aa("foyer"))then
local best=G.DOOR_SEE*G.DOOR_SEE
for _,d in ipairs(G.DOORS or{})do
local dx,dz=aB.x-d.x,aB.z-d.z
local d2=dx*dx+dz*dz
if d2<best then best,pick=d2,aa(d.room)end
end
end
G.roomDrawn=pick or room
return pick
end
local ah=setmetatable({},{__mode="k"})
function G.light_skip(L)
local drawn=G.roomDrawn
if drawn==nil or type(L)~="table"then return false end
local id=ah[L]
if id==nil then
local r=G.room_at(L[1]or 0,L[3]or 0)
id=r~=nil and r.id or 0
ah[L]=id
end
return id>3 and id~=drawn
end
local function ay(r)
return r==nil or r.id<=3 or G.roomDrawn==nil or r.id==G.roomDrawn
end
function G.cull_step(now)
if now%G.CULL_EVERY~=0 or G.ROOMS==nil then return 0 end
local first,aC=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")
if first==nil or aC==nil then return 0 end
local aj=GRAPH_RENDER_ACTIVE or 1
local away=0
for _,list in ipairs(G.CULL_LISTS)do
local o=first(list)
while o~=nil do
local ag=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if ag~=nil then
local r=G.room_at(o.oPosX,o.oPosZ)
local was=G.hidden[o]
if not ay(r)then
if was==nil then
G.hidden[o]={drawn=(ag.flags&aj)~=0,far=o.oDrawingDistance}
ag.flags=ag.flags&~aj
o.oDrawingDistance=0
end
away=away+1
elseif was~=nil then
G.hidden[o]=nil
o.oDrawingDistance=was.far
if was.drawn then ag.flags=ag.flags|aj end
end
end
o=aC(o)
end
end
G.culled=away
return away
end
function G.cull_release(aS)
if not aS then
local aH=GRAPH_RENDER_ACTIVE or 1
for o,was in pairs(G.hidden)do
if o.activeFlags~=nil and o.activeFlags~=0 and o.header~=nil then
o.oDrawingDistance=was.far
if was.drawn then o.header.gfx.node.flags=o.header.gfx.node.flags|aH end
end
end
end
G.hidden={}
end
local function O(o,d,lx,lz,turn)
if o==nil or o.activeFlags==0 then return end
local a=(d.yaw or 0)*math.pi/180
o.oPosX=d.x+lx*math.cos(a)+lz*math.sin(a)
o.oPosZ=d.z-lx*math.sin(a)+lz*math.cos(a)
o.oPosY=0
face(o,R((d.yaw or 0)+(turn or 0)))
end
function G.doors_build()
G.doors={}
for _,d in ipairs(G.DOORS or{})do
local function piece(name)
return put(id_bhvStaticObject,name,d.x,0,d.z,function(o)
OF.util.optional("obj_scale",nil,o,0.25)
o.oDrawingDistance=6000
end)
end
local D={row=d,k=0,want=false,frame=piece(G.DOOR_MODELS.frame),
left=piece(G.DOOR_MODELS.leaf),right=piece(G.DOOR_MODELS.leaf)}
O(D.frame,d,0,0,0)
O(D.left,d,-G.DOOR_LEAF_X,G.DOOR_LEAF_Z,0)
O(D.right,d,G.DOOR_LEAF_X,G.DOOR_LEAF_Z,180)
for _,o in ipairs({D.frame,D.left,D.right})do G.keep(o)end
G.doors[#G.doors+1]=D
end
end
function G.door_wanted(d)
local near=G.DOOR_OPEN*G.DOOR_OPEN
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and m.pos~=nil and G.holds(i)then
local dx,dz=m.pos.x-d.x,m.pos.z-d.z
if dx*dx+dz*dz<near and math.abs(m.pos.y)<600 then return true end
end
end
return false
end
function G.doors_step()
for _,D in ipairs(G.doors)do
local want=G.door_wanted(D.row)
if want and not D.want and D.frame~=nil and D.frame.activeFlags~=0 and D.frame.header~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_SWISH_AIR_2 or SOUND_ACTION_KEY_SWISH,
D.frame.header.gfx.cameraToObject)
end
D.want=want
local k=D.k+(want and 1 or-1)/G.DOOR_FRAMES
k=math.max(0,math.min(1,k))
if k~=D.k then
D.k=k
local s=k*k*(3-2*k)
local off=G.DOOR_LEAF_X+s*G.DOOR_SLIDE
O(D.left,D.row,-off,G.DOOR_LEAF_Z,0)
O(D.right,D.row,off,G.DOOR_LEAF_Z,180)
end
end
end
function G.door_state()
local out={}
for i,D in ipairs(G.doors)do out[i]=D.k end
return out
end
local J=nil
function G.walk_in()
G.inside=true
local V=OF.venues
if type(V)=="table"then V.room_pick,V.light_skip=G.room_pick,G.light_skip end
G.cameFrom=J~=nil and{level=J.level,area=J.area,act=J.act}or nil
G.start_build()
end
function G.walk_out()
G.inside=false
local V=OF.venues
if type(V)=="table"then
if V.room_pick==G.room_pick then V.room_pick=nil end
if V.light_skip==G.light_skip then V.light_skip=nil end
end
G.roomDrawn=nil
G.take(true)
G.scroll_rest()
G.labelRow=nil
end
function G.update()
local here=G.here()
if here~=G.inside then
if here then G.walk_in()else G.walk_out()end
end
if not here then
local np=gNetworkPlayers[0]
if np~=nil then
J=J or{}
J.level,J.area,J.act=np.currLevelNum,np.currAreaIndex,np.currActNum
end
return
end
if G.dirty then
G.dirty=false
G.start_build()
end
G.build_step()
local now=(rawget(_G,"get_global_timer")or function()return 0 end)()
G.scroll_step(now)
G.doors_step()
G.cull_step(now)
local m=gMarioStates[0]
G.find_label(m)
G.exit_check(m)
end
hook_event(HOOK_UPDATE,function()G.update()end)
hook_event(HOOK_ON_LEVEL_INIT,function()
G.take(true)
if G.inside then G.dirty=true end
for i in pairs(N)do N[i]=nil end
end)
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()
G.draw_label()
end,{group="FREE"})
function G.go()
local al=OF.mappacks.feature_says("a.palace")
if al~=nil then return false,al end
local place=G.place()
if place==nil or type(place.level)~="number"then return false,"not installed"end
if G.here()then return false,"already here"end
if OF.net==nil or type(OF.net.warp_local)~="function"then return false,"no warp"end
OF.net.warp_local(place.level,place.area or 1,place.act or 1)
return true
end
function G.build_page(panel)
local rows={}
local level=G.level()
if level==nil then
local missing=OF.mappacks.lacks_maps()and OF.mappacks.missing(G.KEY)or nil
table.insert(rows,panel.label_row(missing~=nil and OF.lang.t(missing)
or OF.lang.t("The Coin Palace is not installed on this machine.")))
elseif G.here()then
table.insert(rows,panel.label_row(OF.lang.t("You are in the Coin Palace. Rounds skip you only while you play at a game.")))
elseif OF.perms.locked("a.palace")then
table.insert(rows,panel.with_help(panel.locked_row(OF.lang.t("Walk in"),"a.palace"),
OF.lang.t("the hall's machines and tables are the Asset Pack's models")))
else
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Walk in"),255,226,150,function()
local ok=G.go()
if ok then panel.close()end
end),OF.lang.t("takes you alone into the hall of games - you sit out of rounds while you play at a game")))
end
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
if G.holds(i)then n=n+1 end
end
table.insert(rows,panel.label_row(OF.lang.fill("Inside now: @",n)))
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("For the whole lobby")),
"what the host decides for everybody in the hall"))
local text=panel.tick(G.house_games(),OF.lang.t("House games"))
local P
if OF.util.is_host()and panel.host_row~=nil then
P=panel.host_row("settings",text,255,255,255,
function()G.set_house_games(not G.house_games())end)
elseif OF.util.is_host()then
P=panel.row(text,255,255,255,function()G.set_house_games(not G.house_games())end)
P.feature="settings"
else
P=panel.label_row(text.."   "..OF.lang.t("(host only)"))
P.hostOnly=true
end
table.insert(rows,panel.with_help(P,
"slots, roulette and blackjack - off for a young lobby; the arcade and the card tables stay open"))
table.insert(rows,panel.label_row(OF.lang.t("Coins here are Mario coins: never bought, never paid out.")))
table.insert(rows,panel.back_row())
return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.palace~=nil then return end
panel.PAGES.palace={
title="The Coin Palace",tab="travel",up="travel",
build=function()return G.build_page(panel)end,
}
end)
function G.ready()
return type(G.PLACES)=="table"and type(G.update)=="function"
end
