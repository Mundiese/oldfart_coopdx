OF=OF or{}
OF.arena=OF.arena or{}
local arena=OF.arena
local aN=12*30
local aY=10
arena.KEEP={
id_bhvBowserKey,id_bhvBowserKeyUnlockDoor,id_bhvBowserKeyCourseExit,
id_bhvGrandStar,id_bhvStar,id_bhvStarSpawnCoordinates,
id_bhvSpawnedStar,id_bhvSpawnedStarNoLevelExit,id_bhvCelebrationStar,
id_bhvHiddenStar,id_bhvHiddenStarTrigger,id_bhvHiddenRedCoinStar,
id_bhvBowserCourseRedCoinStar,id_bhvRedCoinStarMarker,
id_bhvUnlockDoorStar,id_bhvUkikiCageStar,id_bhvHiddenAt120Stars,
id_bhvActSelectorStarType,id_bhvAirborneStarCollectWarp,
id_bhvLaunchStarCollectWarp,id_bhvPaintingStarCollectWarp,
id_bhvBooBossSpawnedBridge,
}
arena.KEEP_SET={}
for _,id in ipairs(arena.KEEP)do
if id~=nil then arena.KEEP_SET[id]=true end
end
arena.BOSSES={
id_bhvBowser,id_bhvBowserBodyAnchor,id_bhvBowserTailAnchor,
id_bhvBowserBomb,id_bhvBowserBombExplosion,id_bhvBowserFlameSpawn,
id_bhvBowserShockWave,id_bhvFlameBowser,id_bhvBlueBowserFlame,
id_bhvKingBobomb,id_bhvWhompKingBoss,id_bhvEyerokBoss,id_bhvEyerokHand,
id_bhvBigBully,id_bhvBigBullyWithMinions,id_bhvBigChillBully,
id_bhvWigglerHead,id_bhvWigglerBody,
id_bhvGhostHuntBigBoo,id_bhvMerryGoRoundBigBoo,
id_bhvBigSnowmanWhole,id_bhvSnowmansBottom,id_bhvSnowmansHead,
id_bhvSnowmansBodyCheckpoint,
}
arena.HAZARDS={
id_bhvFlamethrower,id_bhvFlamethrowerFlame,id_bhvFlame,
id_bhvFlameBouncing,id_bhvFireSpitter,id_bhvBouncingFireball,
id_bhvBouncingFireballFlame,id_bhvSmallPiranhaFlame,id_bhvFlyguyFlame,
id_bhvVolcanoFlames,id_bhvBulletBillCannon,id_bhvThwomp,id_bhvThwomp2,
id_bhvWaterBombSpawner,id_bhvWaterBomb,id_bhvWaterBombCannon,
id_bhvHomingAmp,id_bhvCirclingAmp,id_bhvMrI,id_bhvMrIBody,
id_bhvBlueFlamesGroup,id_bhvFlameFloatingLanding,
id_bhvFlameLargeBurningOut,id_bhvFlameMovingForwardGrowing,
id_bhvLllRotatingHexFlame,id_bhvKoopaShellFlame,
id_bhvGrindel,id_bhvHorizontalGrindel,id_bhvSpindel,
id_bhvFallingPillar,id_bhvFallingPillarHitbox,
id_bhvBowlingBall,id_bhvPitBowlingBall,id_bhvFreeBowlingBall,
id_bhvBobBowlingBallSpawner,id_bhvTtmBowlingBallSpawner,
id_bhvThiBowlingBallSpawner,
}
arena.ENEMIES={
id_bhvGoomba,id_bhvGoombaTripletSpawner,id_bhvKoopa,id_bhvBobomb,
id_bhvSmallBully,id_bhvSmallChillBully,id_bhvSmallWhomp,id_bhvChuckya,
id_bhvHeaveHo,id_bhvPokey,id_bhvPokeyBodyPart,id_bhvSpiny,
id_bhvEnemyLakitu,id_bhvMontyMole,id_bhvKlepto,id_bhvSnufit,
id_bhvSnufitBalls,id_bhvSwoop,id_bhvScuttlebug,id_bhvScuttlebugSpawn,
id_bhvSkeeter,id_bhvBoo,id_bhvGhostHuntBoo,id_bhvBalconyBigBoo,
id_bhvMrBlizzard,id_bhvSpindrift,id_bhvPiranhaPlant,
id_bhvFirePiranhaPlant,id_bhvToxBox,id_bhvUnagi,id_bhvBubba,
id_bhvFlyingBookend,id_bhvMoneybag,
id_bhvBooWithCage,id_bhvMerryGoRoundBoo,
id_bhvChuckyaAnchorMario,id_bhvHeaveHoThrowMario,id_bhvBobombAnchorMario,
id_bhvUnagiSubobject,id_bhvChainChomp,id_bhvChainChompChainPart,
id_bhvSushiShark,id_bhvSushiSharkCollisionChild,
id_bhvMadPiano,id_bhvHauntedChair,
id_bhvBulletBill,id_bhvClamShell,id_bhvBub,id_bhvUkiki,id_bhvMacroUkiki,
id_bhvSmallPenguin,id_bhvPenguinBaby,id_bhvRacingPenguin,
id_bhvSLWalkingPenguin,
id_bhvFlyGuy,
}
arena.PROJECTILES={
id_bhvBulletBill,id_bhvMrBlizzardSnowball,id_bhvMontyMoleRock,
id_bhvSnufitBalls,id_bhvMrIParticle,id_bhvKoopaShellFlame,
id_bhvBowserBomb,id_bhvBowserBombExplosion,id_bhvExplosion,
id_bhvWaterBomb,id_bhvWaterBombShadow,id_bhvKoopaShell,
id_bhvKoopaShellUnderwater,
id_bhvBowlingBall,id_bhvPitBowlingBall,id_bhvFreeBowlingBall,
}
arena.SPAWNERS={
id_bhvGoombaTripletSpawner,id_bhvScuttlebugSpawn,id_bhvBookendSpawn,
id_bhvWaterBombSpawner,id_bhvBowserFlameSpawn,id_bhvMontyMoleHole,
id_bhvCourtyardBooTriplet,id_bhvMerryGoRoundBooManager,
id_bhvFishSpawner,id_bhvFishGroup,id_bhvManyBlueFishSpawner,
id_bhvFewBlueFishSpawner,id_bhvTankFishGroup,id_bhvJetStreamRingSpawner,
id_bhvBobBowlingBallSpawner,id_bhvTtmBowlingBallSpawner,
id_bhvThiBowlingBallSpawner,
id_bhvChirpChirp,
id_bhvSnowMoundSpawn,
}
arena.BYSTANDERS={
id_bhvToadMessage,id_bhvEndToad,id_bhvBobombBuddy,
id_bhvBobombBuddyOpensCannon,id_bhvButterfly,id_bhvTripletButterfly,
id_bhvFish,id_bhvBlueFish,id_bhvSeaweed,id_bhvSeaweedBundle,
id_bhvMantaRay,id_bhvDorrie,id_bhvBooCage,id_bhvSkeeterWave,
id_bhvPiranhaPlantBubble,
id_bhvMessagePanel,id_bhvSignOnWall,id_bhvTuxiesMother,id_bhvYoshi,
id_bhvBird,
id_bhvHoot,
}
arena.CURRENTS={
id_bhvTweester,id_bhvTweesterSandParticle,id_bhvWhirlpool,
id_bhvJetStream,id_bhvStrongWindParticle,id_bhvTinyStrongWindParticle,
id_bhvSLSnowmanWind,id_bhvWind,
id_bhvCloud,id_bhvCloudPart,
}
arena.CANNONS={
id_bhvCannon,id_bhvCannonBarrel,
id_bhvCannonBarrelBubbles,id_bhvCannonBaseUnused,id_bhvInsideCannon,
}
arena.PICKUPS={
id_bhvYellowCoin,id_bhvTemporaryYellowCoin,id_bhvMovingYellowCoin,
id_bhvSingleCoinGetsSpawned,id_bhvOneCoin,id_bhvCoinFormation,
id_bhvCoinFormationSpawn,id_bhvThreeCoinsSpawn,id_bhvTenCoinsSpawn,
id_bhvRedCoin,id_bhvHiddenBlueCoin,id_bhvBlueCoinSwitch,
id_bhvBlueCoinJumping,id_bhvBlueCoinSliding,id_bhvMovingBlueCoin,
id_bhvMrIBlueCoin,id_bhvCoinInsideBoo,
id_bhv1Up,id_bhv1upWalking,id_bhv1upRunningAway,id_bhv1upSliding,
id_bhv1upJumpOnApproach,id_bhvHidden1up,id_bhvHidden1upInPole,
id_bhvNormalCap,id_bhvWingCap,id_bhvMetalCap,id_bhvVanishCap,
id_bhvRecoveryHeart,id_bhvBreakableBox,id_bhvBreakableBoxSmall,
id_bhvExclamationBox,id_bhvJumpingBox,id_bhvMoneybagHidden,
}
local SWEEP_BARE={"bosses","hazards","enemies","projectiles","spawners",
"bystanders","currents","cannons","pickups"}
local U={"bosses","hazards","enemies","projectiles","spawners",
"bystanders","currents"}
arena.PLACES={
{
key="bowser1",name="Bowser 1 Arena",
blurb="flat, round, and a long way down",
note="an empty disc with a rim - the only thing in it is Bowser",
level=LEVEL_BOWSER_1,area=1,act=1,
sweep=SWEEP_BARE,
clock=0.75,
suits={"sumo","laststanding","koth","spots","balloonbrawl"},
},
{
key="bowser2",name="Bowser 2 Arena",
blurb="the tilting slab over the lava",
note="one platform that tips under whoever stands on the edge of it",
level=LEVEL_BOWSER_2,area=1,act=1,
sweep=SWEEP_BARE,
clock=0.75,
suits={"sumo","laststanding","hotpotato","balloonbrawl"},
},
{
key="bowser3",name="Bowser 3 Arena",
blurb="the big star-shaped floor",
note="the largest of the three, with points you can be pushed off",
level=LEVEL_BOWSER_3,area=1,act=1,
sweep=SWEEP_BARE,
suits={"crown","spots","balloonbrawl"},
},
{
key="igloo",name="The Igloo",
blurb="one round room with one way out",
note="a ring of ice with a goomba, a spindrift and the cannon that is the exit",
level=LEVEL_SL,area=2,act=1,
sweep=SWEEP_BARE,
clock=0.75,
suits={"hotpotato","laststanding"},
},
{
key="volcano",name="Inside the Volcano",
blurb="ledges over the lava, and two bullies already on them",
note="a spiral of ledges around a lava pit: two bullies, one bouncing fireball",
level=LEVEL_LLL,area=2,act=1,
sweep=SWEEP_BARE,
suits={"laststanding"},
},
{
key="pyramid",name="Inside the Pyramid",
blurb="ramps down to a sand pit, with amps on the way",
note="a homing amp, a circling amp, and a spawner that keeps making Goombas",
level=LEVEL_SSL,area=2,act=1,
sweep=SWEEP_BARE,
clock=1.25,
suits={"crown"},
notFor={"sumo"},
},
{
key="wigglercave",name="Red Coin Cave",
blurb="the chamber under Tiny-Huge Island, in by its lower door",
note="the wiggler itself, one fire spitter and eight red coins - one way back out",
level=LEVEL_THI,area=3,act=1,
sweep=SWEEP_BARE,
clock=0.75,
suits={},
onlyFor={},
},
{
key="desert_cage",name="Desert Cage",
blurb="your own map, opened from the level you exported",
note="whatever you built into it - the sweep is all this mod brings",
script="desert_cage",area=1,act=1,
sweep=SWEEP_BARE,
suits={"sumo","laststanding","koth","balloonbrawl"},
},
{
key="ice_donut",name="Ice Donut",
blurb="your own map, opened from the level you exported",
note="whatever you built into it - the sweep is all this mod brings",
script="ice_donut",area=1,act=1,
sweep=SWEEP_BARE,
suits={"laststanding","koth","hotpotato","balloonbrawl"},
},
{
key="the_plate",name="The Plate",
blurb="your own map, opened from the level you exported",
note="a round plate with an edge, about a Bowser arena across",
script="the_plate",area=1,act=1,
sweep=SWEEP_BARE,
suits={"sumo","laststanding","koth","hotpotato","balloonbrawl","lastspark",
"plankpanic","giltframe","inkrelay","molepatch","flyguy","onoffclimb",
"trapline","tethertower","crookedhand","swingback","noodlebrawl","tabletop"},
},
{
key="the_stadium",name="The Stadium",
blurb="a football pitch, walls all round",
note="a big walled grass pitch, twice as long as it is wide - Football lays the goals and the lines",
script="the_stadium",area=1,act=1,
sweep=SWEEP_BARE,
suits={"football"},
onlyFor={"football"},
},
{
key="the_stadium2",name="The Sand Court",
blurb="a volleyball stadium, sand and walls all round",
note="a walled sand court the size of the pitch - Volleyball strings the net",
script="the_stadium2",area=1,act=1,
sweep=SWEEP_BARE,
suits={"volleyball"},
onlyFor={"volleyball"},
},
{
key="empty",name="The Tiles",
blurb="a huge flat stone floor over a long drop",
note="one huge stone floor and nothing on it - the big-field rounds build on it",
script="empty",area=1,act=1,
sweep=SWEEP_BARE,
suits={"blastgrid","bombsort","lakitu","megarampage","neonwake","orbfeast","coilclash","patchwork"},
onlyFor={"blastgrid","bombsort","lakitu","megarampage","neonwake","orbfeast","coilclash","patchwork"},
},
{
key="tiles_sand",name="The Tiles: Sand",
blurb="The Tiles' huge floor, all sand",
note="The Tiles in sand: the same huge floor, sand underfoot, footprints behind you",
script="of_tiles_sand",base="empty",area=1,act=1,
ground="sand",tilesOf="empty",
sweep=SWEEP_BARE,
suits={},
onlyFor={},
},
{
key="tiles_grass",name="The Tiles: Grass",
blurb="The Tiles' huge floor, all grass",
note="The Tiles in grass: the same huge floor, a meadow underfoot",
script="of_tiles_grass",base="empty",area=1,act=1,
ground="grass",tilesOf="empty",
sweep=SWEEP_BARE,
suits={},
onlyFor={},
},
{
key="tiles_stone",name="The Tiles: Stone",
blurb="The Tiles' huge floor, all flagstones",
note="The Tiles in stone: the same huge floor, warm flagstones underfoot",
script="of_tiles_stone",base="empty",area=1,act=1,
ground="stone",tilesOf="empty",
sweep=SWEEP_BARE,
suits={},
onlyFor={},
},
{
key="tiles_snow",name="The Tiles: Snow",
blurb="The Tiles' huge floor, all snow",
note="The Tiles in snow: the same huge floor, fresh snow underfoot, footprints behind you",
script="of_tiles_snow",base="empty",area=1,act=1,
ground="snow",tilesOf="empty",
sweep=SWEEP_BARE,
suits={},
onlyFor={},
},
{
key="empty2",name="The Void",
blurb="nothing but sky and a death plane, to build in",
note="no floor at all - only a death plane far below; bring your own arena",
script="empty2",area=1,act=1,
sweep=SWEEP_BARE,
suits={},
onlyFor={},
noTravel=true,
},
{
key="lt_stack",name="Honey Tower",
blurb="hexagon floors stacked over nothing",
note="Last Tile's classic: floor under floor of hexagon tiles, fall through one and land on the next",
script="empty2",area=1,act=1,
sweep=SWEEP_BARE,
suits={"lasttile"},
onlyFor={"lasttile"},
noTravel=true,
art="of_lt_card_stack",
},
{
key="lt_halo",name="Halo Drop",
blurb="rings over plates, an open middle in every ring",
note="Last Tile in rings: each ring's open middle drops onto a smaller plate, then the next ring",
script="empty2",area=1,act=1,
sweep=SWEEP_BARE,
suits={"lasttile"},
onlyFor={"lasttile"},
noTravel=true,
art="of_lt_card_halo",
},
{
key="lt_drum",name="Orbit Drum",
blurb="a drum of tiles in the sky - run all the way round it",
note="Last Tile round a drum: the pull is toward its middle, a spiral of holes to jump, fall in and you are out",
script="empty2",area=1,act=1,
sweep=SWEEP_BARE,
suits={"lasttile"},
onlyFor={"lasttile"},
noTravel=true,
art="of_lt_card_drum",
},
{
key="the_studio",name="The Studio",
blurb="a closed studio in one colour, for filming",
note="a closed white studio with nothing in it - the colour is yours to pick",
script="the_studio",area=1,act=1,
sweep=SWEEP_BARE,
suits={},
onlyFor={},
},
{
key="tower",name="Tower of the Wing Cap",
blurb="one platform in the sky",
note="a square of floor, eight red coins, and open air on every side",
level=LEVEL_TOTWC,area=1,act=1,
sweep=SWEEP_BARE,
clock=0.75,
suits={"laststanding","koth","hotpotato"},
},
{
key="wmotr",name="Wing Mario over the Rainbow",
blurb="scattered islands, endless drop",
note="islands too far apart to walk between - a round here is a flying round",
level=LEVEL_WMOTR,area=1,act=1,
sweep=U,
clock=1.25,
suits={},
},
{
key="cotmc",name="Cavern of the Metal Cap",
blurb="a river through a cave, and nothing in it",
note="one long cave with a current running through it and no enemies at all",
level=LEVEL_COTMC,area=1,act=1,
sweep=U,
clock=1.25,
suits={"assassins","crown"},
},
{
key="aquarium",name="The Secret Aquarium",
blurb="underwater, nowhere to run",
note="one glass box, eight red coins and a great many fish",
level=LEVEL_SA,area=1,act=1,
sweep=U,
clock=0.75,
suits={"hotpotato"},
},
{
key="ship",name="Inside the Sunken Ship",
blurb="a flooded hull with one box in it",
note="the emptiest room in the game: one star box, and water above the deck",
level=LEVEL_JRB,area=2,act=1,
sweep=U,
clock=0.75,
suits={},
},
}
do
local aJ,a_,al={},nil,-1
local function bq(list)
aJ={}
for bk,place in ipairs(list)do
if place.key~=nil and aJ[place.key]==nil then
aJ[place.key]=bk
end
end
a_,al=list,#list
end
function arena.find(key)
if key==nil then return nil end
local list=arena.PLACES
if list~=a_ or#list~=al then bq(list)end
local aO=aJ[key]
local row=aO~=nil and list[aO]or nil
if row~=nil and row.key==key then return row end
return arena.find_walk(key)
end
end
function arena.find_walk(key)
if key==nil then return nil end
for _,place in ipairs(arena.PLACES)do
if place.key==key then return place end
end
return nil
end
arena.TILES={"empty","tiles_sand","tiles_grass","tiles_stone","tiles_snow"}
function arena.is_tiles(key)
if key==nil then return false end
for _,k in ipairs(arena.TILES)do
if k==key then return true end
end
return false
end
function arena.name_of(key)
local place=arena.find(key)
if place==nil then return nil end
return place.name
end
function arena.clock_of(key)
local place=arena.find(key)
if place==nil then return 1 end
local scale=tonumber(place.clock)
if scale==nil or scale<=0 then return 1 end
return scale
end
function arena.recommended(key)
local place=arena.find(key)
local keys={}
if place~=nil and type(place.sweep)=="table"then
for _,bt in ipairs(place.sweep)do table.insert(keys,bt)end
end
if#keys==0 then keys={"bosses"}end
return keys
end
local am="arenafor_"
arena.MOVED={
depotnine="brinemark",
lindensquare="vantage",
sundriftharbor="wrenmere",
gatorback="wrenmere",
cascadahill="hollin",
dustwell="vantage",
harrowgate="hollin",
kitsunehollow="wrenmere",
lanterncourt="brinemark",
selenerelay="palmglass",
lumenpavilion="mosaic",
copingcove="tramyard",
battlement="pagoda",
stargazer="colonnade",
amberleaf="marigoldbay",
seabreeze="marigoldbay",
glimmerdunes="ochremesa",
frostfang="whitecrown",
skyrail="cometcrown",
rustlinedeep="brinemark",
palewarddeep="brinemark",
petalfall="cinderhold",
gptesseract="gporgan",
gprelativity="gporgan",
gpbelfry="gplanternfall",
gporrery="gprosepane",
gpmobius="gprosepane",
}
function arena.current_key(key,a0)
local moved=arena.MOVED[key]
if moved==nil or arena.find(moved)==nil then return key end
if a0~=nil and OF.gamemodes~=nil and OF.util.asks(OF.gamemodes,"accepts_arena")
and not OF.gamemodes.accepts_arena(a0,moved)then
return key
end
return moved
end
function arena.remembered_for(aq)
if aq==nil or aq==""then return{}end
local bu=OF.store.load(am..aq,"")
local list,bw={},{}
for key in string.gmatch(tostring(bu or""),"[^,]+")do
key=arena.current_key(key,aq)
if arena.find(key)~=nil and not bw[key]then
bw[key]=true
table.insert(list,key)
end
end
return list
end
function arena.note_pairing(av,aC)
if av==nil or av==""then return false end
if arena.find(aC)==nil then return false end
local was=arena.remembered_for(av)
local out={aC}
for _,key in ipairs(was)do
if key~=aC and#out<3 then table.insert(out,key)end
end
if table.concat(out,",")==table.concat(was,",")then return false end
return OF.util.store(am..av,table.concat(out,","))
end
function arena.for_mode(aw)
local out,a2={},{}
for _,key in ipairs(arena.remembered_for(aw))do
local was=arena.find(key)
if not a2[key]and not(was~=nil and(was.hidden==true
or(type(was.onlyModes)=="table"and not was.onlyModes[aw])))then
a2[key]=true
table.insert(out,key)
end
end
for _,place in ipairs(arena.PLACES)do
local off=place.hidden==true or(type(place.onlyModes)=="table"and not place.onlyModes[aw])
for _,key in ipairs(off and{}or place.suits or{})do
if key==aw and not a2[place.key]then
a2[place.key]=true
table.insert(out,place.key)
end
end
end
return out
end
function arena.suits_named(key)
local place=arena.find(key)
if place==nil then return{}end
local names={}
for _,a1 in ipairs(place.suits or{})do
local mode=nil
if OF.gamemodes~=nil and OF.gamemodes.BY_KEY~=nil then
mode=OF.gamemodes.BY_KEY[a1]
end
if mode~=nil and not arena.still_offered(mode,a1,key)then mode=nil end
if mode~=nil then table.insert(names,OF.lang.t(mode.name))end
end
return names
end
function arena.still_offered(mode,br,key)
if type(mode.own_rooms)=="function"then
local ok,rooms=pcall(mode.own_rooms)
if ok and type(rooms)=="table"then
for _,room in ipairs(rooms)do
if room==key then return true end
end
end
end
if OF.gamemodes==nil or not OF.util.asks(OF.gamemodes,"accepts_arena")then return true end
return OF.gamemodes.accepts_arena(br,key)==true
end
arena.OPTIONS={
{key="bosses",id="bo",list="BOSSES",
name="Bosses",blurb="Bowser, the kings, the big bullies"},
{key="hazards",id="ha",list="HAZARDS",
name="Hazards",blurb="fire, thwomps, amps, crushers"},
{key="enemies",id="en",list="ENEMIES",
name="Enemies",blurb="the ordinary cast, goomba to boo"},
{key="projectiles",id="pr",list="PROJECTILES",
name="In flight",blurb="bullets, snowballs, rocks, shells"},
{key="spawners",id="sp",list="SPAWNERS",
name="Spawners",blurb="the things that make more things"},
{key="bystanders",id="by",list="BYSTANDERS",
name="Bystanders",blurb="toads, buddies, fish, scenery"},
{key="currents",id="cu",list="CURRENTS",
name="Currents",blurb="tweesters, whirlpools, wind"},
{key="cannons",id="ca",list="CANNONS",
name="Cannons",blurb="the ways out of the ring, sealed shut"},
{key="pickups",id="pi",list="PICKUPS",
name="Pickups",blurb="coins, caps, boxes - never stars"},
{key="placed",id="pd",list="PLACED",
name="Put here",blurb="what was put down since the level loaded"},
}
arena.PLACED={}
local ae=false
function arena.build_placed()
arena.PLACED={}
ae=false
if OF.spawner==nil or OF.spawner.LIST==nil then return arena.PLACED end
local bx={}
for _,entry in ipairs(OF.spawner.LIST)do
local bhv=entry.bhv
if bhv~=nil and not bx[bhv]and not arena.KEEP_SET[bhv]then
bx[bhv]=true
table.insert(arena.PLACED,bhv)
end
end
ae=true
return arena.PLACED
end
function arena.list_of(aP)
if aP==nil then return{}end
if aP.list=="PLACED"then
if not ae then arena.build_placed()end
return arena.PLACED
end
return arena[aP.list]or{}
end
local a3=2
local aZ=1
function arena.put_here(object)
if object==nil then return false end
local flags=object.coopFlags
if type(flags)~="number"then return false end
local bI=COOP_OBJ_FLAG_LUA or a3
local bz=COOP_OBJ_FLAG_NETWORK or aZ
if OF.util.has_flag(flags,bI)then return true end
return OF.util.has_flag(flags,bz)
end
function arena.laid_by_the_level(object)
return object~=nil and not arena.put_here(object)
end
local bl=4
function arena.put_for_the_lobby(object)
if not arena.put_here(object)then return false end
local flags=object.coopFlags
return not OF.util.has_flag(flags,COOP_OBJ_FLAG_NON_SYNC or bl)
end
arena.OPTION_BY_KEY={}
arena.OPTION_BY_ID={}
for _,ab in ipairs(arena.OPTIONS)do
if ab.key=="placed"then
ab.only=arena.put_for_the_lobby
else
ab.only=arena.laid_by_the_level
end
arena.OPTION_BY_KEY[ab.key]=ab
arena.OPTION_BY_ID[ab.id]=ab
end
function arena.pack(keys)
if keys==nil then return""end
local wanted={}
for _,key in ipairs(keys)do wanted[key]=true end
local out={}
for _,a9 in ipairs(arena.OPTIONS)do
if wanted[a9.key]then table.insert(out,a9.id)end
end
return table.concat(out,",")
end
function arena.unpack(ba)
local keys={}
if type(ba)~="string"then return keys end
for id in string.gmatch(ba,"[^,]+")do
local bb=arena.OPTION_BY_ID[id]
if bb~=nil then table.insert(keys,bb.key)end
end
return keys
end
local bd={clear=nil,sweep=nil,hazards=nil,enemies=nil,set=nil}
arena.armedBuilds=0
local ad
function arena.armed_set()
local G,K=gGlobalSyncTable,bd
local clear,sweep,hazards,bA=G.ofArenaClear,G.ofArenaSweep,G.ofArenaHazards,G.ofArenaEnemies
if K.set~=nil and K.clear==clear and K.sweep==sweep and K.hazards==hazards
and K.enemies==bA then
return K.set
end
arena.armedBuilds=arena.armedBuilds+1
K.clear,K.sweep,K.hazards,K.enemies=clear,sweep,hazards,bA
K.set=ad()
return K.set
end
ad=function()
if gGlobalSyncTable.ofArenaClear~=true then return{}end
local aQ=gGlobalSyncTable.ofArenaSweep
if type(aQ)=="string"and aQ~=""then
local set={}
for _,key in ipairs(arena.unpack(aQ))do set[key]=true end
return set
end
local set={bosses=true}
if gGlobalSyncTable.ofArenaHazards==true then set.hazards=true end
if gGlobalSyncTable.ofArenaEnemies==true then set.enemies=true end
return set
end
local a4={clear=false,sweep=false,hazards=false,enemies=false,set=nil}
function arena.option_on(key)
local G,K=gGlobalSyncTable,a4
if K.set==nil or K.clear~=G.ofArenaClear or K.sweep~=G.ofArenaSweep
or K.hazards~=G.ofArenaHazards or K.enemies~=G.ofArenaEnemies then
K.clear,K.sweep,K.hazards,K.enemies=G.ofArenaClear,G.ofArenaSweep,G.ofArenaHazards,G.ofArenaEnemies
K.set=arena.armed_set()
end
return K.set[key]==true
end
function arena.script_names(script)
if type(script)~="string"or script==""then return{}end
return{"level_"..script.."_entry",script}
end
local aH=0
local aR=20000
local ag=0x00
local function aE(place)
place.tried=arena.script_names(place.script)
place.level=nil
place.foundAs=nil
local packs=OF.mappacks
for _,name in ipairs(place.tried)do
local declared=packs==nil or packs.level_declared==nil or packs.level_declared(name)
local found=declared and tonumber(OF.util.optional("level_register",0,
name,aH,place.name,place.script,
place.reach or aR,ag,ag,ag))or nil
if found~=nil and found~=0 then
place.level=math.floor(found)
place.foundAs=name
if OF.util.register_place_face~=nil then
OF.util.register_place_face(place.level,place.area,place.key,place.face)
end
if place.pack==nil and packs~=nil and packs.owner_of~=nil then
local owner=packs.owner_of("levels/"..name..".lvl")
if owner~=nil and owner~="main"and owner~="other"then place.pack=owner end
end
return true
end
end
return false
end
function arena.resolve_custom_levels()
local found=0
for _,place in ipairs(arena.PLACES)do
if place.script~=nil and place.hidden~=true and aE(place)then found=found+1 end
end
return found
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.mappacks,"adopt")then
OF.mappacks.adopt()
else
arena.resolve_custom_levels()
end
end)
function arena.missing_level(key)
local place=arena.find(key)
if place==nil then return nil end
local tried=arena.custom_missing(place)
if tried==nil then return nil end
return place.name,tried
end
function arena.custom_missing(place)
if place==nil or place.script==nil then return nil end
if place.level~=nil then return nil end
local tried=place.tried
if tried==nil or#tried==0 then tried=arena.script_names(place.script)end
return table.concat(tried,", ")
end
local J=0
local R={}
arena.swept=0
arena.PAYING_OUT={
{id=id_bhvBowser,actions={[4]=true}},
{id=id_bhvKingBobomb,actions={[7]=true,[8]=true}},
{id=id_bhvWhompKingBoss,actions={[8]=true}},
{id=id_bhvEyerokBoss,actions={[4]=true}},
{id=id_bhvWigglerHead,actions={[4]=true}},
{id=id_bhvBigBully,actions={[100]=true,[101]=true}},
{id=id_bhvBigBullyWithMinions,actions={[100]=true,[101]=true}},
{id=id_bhvBigChillBully,actions={[100]=true,[101]=true}},
}
function arena.may_take(object)
if object==nil then return false end
local aS=object.oInteractType
if aS~=nil and OF.util.has_flag(aS,INTERACT_STAR_OR_KEY)then
return false
end
for _,entry in ipairs(arena.PAYING_OUT)do
if entry.id~=nil
and OF.util.optional("obj_has_behavior_id",0,object,entry.id)~=0
and entry.actions[object.oAction or-1]then
return false
end
end
return true
end
local X={}
local function bB(object,sweep)
if object==nil then return false end
local flags=object.activeFlags
if type(flags)~="number"then return false end
if flags&ACTIVE_FLAG_DORMANT~=0 then return false end
object.activeFlags=flags|ACTIVE_FLAG_DORMANT
local gfx=object.header~=nil and object.header.gfx or nil
local aT=gfx~=nil and gfx.node or nil
local drawn=true
if aT~=nil and type(aT.flags)=="number"then
drawn=aT.flags&GRAPH_RENDER_ACTIVE~=0
aT.flags=aT.flags&~GRAPH_RENDER_ACTIVE
end
X[object]={drawn=drawn,touch=object.oIntangibleTimer,sweep=sweep==true}
object.oInteractStatus=INT_STATUS_INTERACTED
object.oIntangibleTimer=-1
return true
end
local function bC(object)
if object==nil then return false end
local flags=object.activeFlags
if type(flags)~="number"then return false end
if flags&ACTIVE_FLAG_DORMANT==0 then return false end
local was=X[object]
X[object]=nil
object.activeFlags=flags&~ACTIVE_FLAG_DORMANT
local gfx=object.header~=nil and object.header.gfx or nil
local a5=gfx~=nil and gfx.node or nil
if a5~=nil and type(a5.flags)=="number"and(was==nil or was.drawn)then
a5.flags=a5.flags|GRAPH_RENDER_ACTIVE
end
object.oInteractStatus=0
local bp=was~=nil and was.touch or 0
object.oIntangibleTimer=type(bp)=="number"and bp or 0
return true
end
arena.hush=bB
arena.wake=bC
function arena.swept_here(object)
local was=object~=nil and X[object]or nil
return was~=nil and was.sweep==true
end
function arena.is_hushed(object)
if object==nil then return false end
local flags=object.activeFlags
if type(flags)~="number"then return false end
return flags&ACTIVE_FLAG_DORMANT~=0
end
function arena.in_use(object)
if object==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]
if m~=nil then
local floor=m.floor
if floor~=nil and floor.object==object then return true end
if m.heldObj==object then return true end
if m.heldByObj==object then return true end
if m.usedObj==object then return true end
if m.riddenObj==object then return true end
end
end
return false
end
local O=0
function arena.hushed()
return O
end
function arena.restore()
if O<=0 then
O=0
return 0
end
local a6=0
for _,bD in ipairs(arena.OPTIONS)do
for _,aA in ipairs(arena[bD.list])do
if aA~=nil then
local object=obj_get_first_with_behavior_id(aA)
while object~=nil do
if arena.swept_here(object)and bC(object)then a6=a6+1 end
object=obj_get_next_with_same_behavior_id(object)
end
end
end
end
O=0
return a6
end
function arena.forget_hushed()
O=0
X={}
end
local function ax(list,bE,bF,only)
for _,ah in ipairs(list)do
if ah~=nil and not arena.KEEP_SET[ah]then
local object=obj_get_first_with_behavior_id(ah)
while object~=nil do
local a7=obj_get_next_with_same_behavior_id(object)
if not bF[object]and arena.may_take(object)
and(only==nil or only(object))then
bF[object]=true
table.insert(bE,object)
end
object=a7
end
end
end
end
local function a8(list)
local aU,bK={},{}
ax(list,aU,bK)
local slots=OF.slots
local delete=slots~=nil and slots.delete_synced or nil
for _,object in ipairs(aU)do
if delete~=nil then delete(object)else obj_mark_for_deletion(object)end
end
return#aU
end
arena.sweep_list=a8
arena.collect=ax
function arena.begin_sweep(bosses,hazards,enemies)
arena.restore()
R={}
if type(bosses)=="table"then
for _,key in ipairs(bosses)do
if arena.OPTION_BY_KEY[key]~=nil then R[key]=true end
end
else
R.bosses=bosses~=false
R.hazards=hazards==true
R.enemies=enemies==true
end
J=aN
arena.swept=0
end
function arena.stop_sweep()
J=0
R={}
arena.restore()
OF.groups.forget_swept()
end
function arena.is_sweeping()
return J>0
end
function arena.sweeping_set()
local out={}
for key,on in pairs(R)do if on then out[key]=true end end
return out
end
local T=""
local function aI()
local ai=gGlobalSyncTable.ofArenaPlace
if type(ai)~="string"or ai==""then
T=""
return
end
if gGlobalSyncTable.ofArenaClear~=true then
T=""
return
end
if not OF.util.asks(OF.gamemodes,"is_running")or not OF.gamemodes.is_running()then
T=""
return
end
local ay=gGlobalSyncTable.ofGmKey
if type(ay)~="string"or ay==""then
T=""
return
end
local pair=ay.."/"..ai
if pair==T then return end
T=pair
arena.note_pairing(ay,ai)
end
local aG=nil
function arena.update()
aI()
local bf=gGlobalSyncTable.ofArenaSweep
if bf~=aG then
aG=bf
if gGlobalSyncTable.ofArenaClear==true and not OF.util.is_host()then arena.sync_sweep()end
end
if J<=0 then return end
local bO=(J%aY==0)
J=J-1
if not bO then return end
local bG=OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()==true
local aa=OF.groups
local bs=type(aa.has_list)=="function"and aa.has_list(aa.MODE)
if aa.mine()==aa.RUN or(aa.mine()~=aa.MODE and bs)then
if O>0 then arena.restore()end
aa.forget_swept()
return
end
if bG then
local list,bn={},{}
for _,aV in ipairs(arena.OPTIONS)do
if R[aV.key]then
ax(arena.list_of(aV),list,bn,aV.only)
end
end
local aF=0
for _,object in ipairs(list)do
if aa.ghost_swept(object)then aF=aF+1 end
end
arena.ghostedForRace=aF
return
end
local bg,bL={},{}
for _,aW in ipairs(arena.OPTIONS)do
if R[aW.key]then
ax(arena.list_of(aW),bg,bL,aW.only)
end
end
local aK=0
for _,object in ipairs(bg)do
if not arena.in_use(object)then
if bB(object,true)then aK=aK+1 end
end
end
O=O+aK
arena.swept=arena.swept+aK
end
function arena.wanted()
local set=arena.armed_set()
return gGlobalSyncTable.ofArenaClear==true,
set.hazards==true,
set.enemies==true
end
function arena.sync_sweep()
if gGlobalSyncTable.ofArenaClear~=true then
arena.stop_sweep()
return
end
local keys={}
for key in pairs(arena.armed_set())do table.insert(keys,key)end
arena.begin_sweep(keys)
end
function arena.on_level_init(...)
arena.forget_hushed()
OF.groups.forget_swept()
arena.sync_sweep(...)
end
hook_event(HOOK_UPDATE,arena.update)
hook_event(HOOK_ON_LEVEL_INIT,arena.on_level_init)
hook_on_sync_table_change(gGlobalSyncTable,"ofArenaClear",0,function()
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofArenaClear")then return end
arena.sync_sweep()
end)
function arena.preview(key)
local place=arena.find(key)
if place==nil then return nil end
local lines={}
local function say(label,value)
if value==nil or value==""then return end
table.insert(lines,{label=label,value=value})
end
say(OF.lang.t("What it is"),OF.lang.t(place.blurb))
say(OF.lang.t("What lives here"),OF.lang.t(place.note))
local tried=arena.custom_missing(place)
if tried~=nil then
say(OF.lang.t("Not installed here"),
OF.lang.fill("no level called @",tried))
say(OF.lang.t("Where that name comes from"),OF.lang.t(
"the LevelScript array in the folder's script.c, not the folder"))
elseif place.script~=nil then
say(OF.lang.t("Your own level"),tostring(place.foundAs or place.script))
end
local levelName=OF.util.level_name(place.level,place.area)
if levelName~=nil and levelName~=place.name then
say(OF.lang.t("The level"),levelName)
end
local wanted={}
for _,bh in ipairs(arena.recommended(key))do wanted[bh]=true end
local named={}
for _,bi in ipairs(arena.OPTIONS)do
if wanted[bi.key]then table.insert(named,OF.lang.t(bi.name))end
end
say(OF.lang.t("Its own sweep"),table.concat(named,", "))
local aL={}
for _,bj in ipairs(arena.OPTIONS)do
if arena.armed_set()[bj.key]then table.insert(aL,OF.lang.t(bj.name))end
end
if table.concat(aL,", ")~=table.concat(named,", ")then
say(OF.lang.t("Armed right now"),
#aL>0 and table.concat(aL,", ")or OF.lang.t("nothing"))
end
local suits=arena.suits_named(key)
if#suits>0 then say(OF.lang.t("Good for"),table.concat(suits,", "))end
local there=0
for _,entry in ipairs(OF.util.connected_players())do
local bM=gNetworkPlayers[entry.localIndex]
if bM~=nil and bM.currLevelNum==place.level
and bM.currAreaIndex==place.area then
there=there+1
end
end
if there>0 then
say(OF.lang.t("Standing there now"),
OF.lang.fill("@ of @",tostring(there),
tostring(#OF.util.connected_players())))
end
return{place=place,lines=lines}
end
function arena.scout(key)
if not OF.perms.can("teleport_self")then
return false,"Your rank cannot do that.","teleport_self"
end
local place=arena.find(key)
if place==nil then return false,"No such arena."end
local tried=arena.custom_missing(place)
if tried~=nil then
return false,OF.lang.fill("@ is not installed here. Tried: @",
place.name,tried)
end
if not OF.net.warp_local(place.level,place.area,place.act)then
return false
end
OF.notify.show("@ - you are there alone. The lobby has not moved.","info",5,
place.name)
return true
end
arena.PACKET_ASK="arnask"
function arena.open(key,hazards,enemies,aX,aj)
if not OF.perms.can("warp_lobby")then
return false,"Your rank cannot do that.","warp_lobby"
end
local place=arena.find(key)
if place==nil then return false,"No such arena."end
if place.noTravel==true and aX~=true then
return false,OF.lang.fill("@ is not a place to travel to.",place.name)
end
local tried=arena.custom_missing(place)
if tried~=nil then
return false,OF.lang.fill("@ is not installed here. Tried: @",
place.name,tried)
end
local keys
if type(hazards)=="table"then
keys=hazards
else
keys={"bosses"}
if hazards==true then table.insert(keys,"hazards")end
if enemies==true then table.insert(keys,"enemies")end
end
if not OF.util.is_host()then
local set={}
for _,k in ipairs(keys)do set[k]=true end
if not OF.util.send_to_host({
ofp=arena.PACKET_ASK,k=place.key,
h=set.hazards==true,e=set.enemies==true,
s=arena.pack(keys),
})then
return false,"There is no host to ask."
end
return true
end
local bH=OF.net.warp_everyone
if aX and OF.util.asks(OF.net,"warp_the_round")then
bH=OF.net.warp_the_round
end
local moved,why=bH(place.level,place.area,place.act)
if not moved then return false,why or"The lobby could not be moved."end
arena.arm(true,keys,place.key)
OF.groups.toast("VOTE","@ - swept clear for a fight","info",5,place.name)
if aj~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aj,
OF.lang.fill("opened @",OF.lang.t(place.name)))
end
OF.actionlog.by_hand(OF.util.presser(aj),
OF.lang.fill("opened the arena: @",OF.lang.t(place.name)))
return true
end
function arena.arm(clear,hazards,enemies,place)
local keys
if type(hazards)=="table"then
keys=hazards
place=enemies
else
keys={}
if clear~=false then table.insert(keys,"bosses")end
if hazards==true then table.insert(keys,"hazards")end
if enemies==true then table.insert(keys,"enemies")end
end
local set={}
for _,key in ipairs(keys)do set[key]=true end
if clear~=true then OF.util.publish("ofArenaClear",false)end
OF.util.publish("ofArenaHazards",clear==true and set.hazards==true)
OF.util.publish("ofArenaEnemies",clear==true and set.enemies==true)
OF.util.publish("ofArenaSweep",clear==true and arena.pack(keys)or"")
OF.util.publish("ofArenaPlace",clear and(place or"")or"")
if clear==true then OF.util.publish("ofArenaClear",true)end
arena.sync_sweep()
end
function arena.close()
arena.arm(false,false,false,nil)
end
function arena.left_by_warp(level,area)
if not OF.util.is_host()or gGlobalSyncTable==nil or gGlobalSyncTable.ofArenaClear~=true then
return false
end
local place=arena.find(gGlobalSyncTable.ofArenaPlace)
local ap,ak
if place~=nil then
ap,ak=place.level,place.area
else
local bN=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bN==nil then return false end
ap,ak=bN.currLevelNum,bN.currAreaIndex
end
if level==ap and(area==nil or ak==nil or area==ak or place==nil)then
return false
end
arena.close()
return true
end
local function az(data)
if data==nil then return end
if data.ofp~=arena.PACKET_ASK then return end
if not OF.util.is_host()then return end
local aM,aB=OF.util.asked_by(data)
if aM==nil then return end
if OF.perms.tier(aM)<OF.perms.required("warp_lobby",aM)then
OF.notify.send_to(aB,"Your rank cannot do that.","bad",5)
return
end
local keys
if type(data.s)=="string"and data.s~=""then
keys=arena.unpack(data.s)
else
keys={"bosses"}
if data.h==true then table.insert(keys,"hazards")end
if data.e==true then table.insert(keys,"enemies")end
end
local ok,why=arena.open(data.k,keys,nil,nil,aM)
if not ok then
OF.notify.send_to(aB,"@","bad",5,tostring(why or"Refused."))
return
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,az)
local function ao(m)
if m==nil then return end
if not network_is_server()then return end
if m.playerIndex==0 then return end
if gGlobalSyncTable.ofArenaClear~=true then return end
local place=arena.find(gGlobalSyncTable.ofArenaPlace)
if place==nil then return end
local host=gNetworkPlayers[0]
if host==nil or host.currLevelNum~=place.level
or(place.area~=nil and host.currAreaIndex~=place.area)then
return
end
local np=gNetworkPlayers[m.playerIndex]
if np==nil or not np.connected then return end
if OF.util.asks(OF.groups,"has_list")and OF.groups.has_list(OF.groups.MODE)then return end
if arena.custom_missing(place)~=nil then
OF.notify.send_to(np.globalIndex,
"The lobby is in @, which is not installed here","warn",6,
place.name)
return
end
OF.net.warp_player(np.globalIndex,place.level,place.area,place.act)
OF.notify.send_to(np.globalIndex,"The lobby is in @","info",5,place.name)
end
hook_event(HOOK_ON_PLAYER_CONNECTED,ao)
function arena.sweep_rows(panel,rows)
local bJ=arena.armed_set()
local on=gGlobalSyncTable.ofArenaClear==true
table.insert(rows,panel.with_help(panel.gated_row("warp_lobby",
OF.lang.t("Stop sweeping (reload to bring them back)"),
200,200,200,function()
arena.close()
OF.notify.show("The arena sweep is off","info",3)
end),
"disarms it - what was taken away comes back on the next level load"))
if on then
table.insert(rows,panel.label_row(
OF.lang.fill("Swept so far: @",tostring(arena.swept))))
end
for _,aD in ipairs(arena.OPTIONS)do
if aD.key~="placed"then
local key=aD.key
local bo=bJ[key]==true
local built=panel.gated_row("warp_lobby",
panel.tick(bo,OF.lang.t(aD.name)),
255,255,255,function()
local keys={}
for other in pairs(arena.armed_set())do
if other~=key then table.insert(keys,other)end
end
if not bo then table.insert(keys,key)end
arena.arm(#keys>0,keys,gGlobalSyncTable.ofArenaPlace)
end)
table.insert(rows,panel.with_help(
panel.level_right(built,bo,OF.lang.t("swept")),aD.blurb))
end
end
return rows
end
