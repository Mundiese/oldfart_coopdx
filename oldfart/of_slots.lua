OF=OF or{}
OF.slots=OF.slots or{}
local G=OF.slots
G.forced=G.forced or 0
G.VANILLA_END=255
G.WARM_PER_FRAME=4
G.KNOWN="BBH BITDW BITFS BITS BOB BOWSER_1 BOWSER_2 BOWSER_3 CASTLE CASTLE_COURTYARD CASTLE_GROUNDS CCM COTMC DDD ENDING HMC JRB LLL PSS RR SA SL SSL THI TOTWC TTC TTM VCUTM WDW WF WMOTR"G.TABLE={[0x12]={{"E_MODEL_BITS_WARP_PIPE","BITDW"},{false,"BITFS BITS RR TTM WF"},},[0x16]={{"E_MODEL_BITS_WARP_PIPE","CASTLE_GROUNDS THI VCUTM"},{false,"RR TTM"},},[0x1D]={{"E_MODEL_BBH_HAUNTED_DOOR","BBH"},{"E_MODEL_HMC_WOODEN_DOOR","CASTLE HMC"},},[0x27]={{"E_MODEL_CCM_CABIN_DOOR","CCM"},{"E_MODEL_HMC_WOODEN_DOOR","CASTLE CASTLE_COURTYARD"},},[0x35]={{"E_MODEL_CASTLE_BOWSER_TRAP","CASTLE"},{"E_MODEL_BBH_STAIRCASE_STEP","BBH"},{"E_MODEL_JRB_SHIP_LEFT_HALF_PART","JRB"},{"E_MODEL_LLL_WOOD_BRIDGE","LLL"},{"E_MODEL_TTM_ROLLING_LOG","TTM"},},[0x36]={{"E_MODEL_BITFS_PLATFORM_ON_TRACK","BITFS"},{"E_MODEL_BITS_SLIDING_PLATFORM","BITS"},{"E_MODEL_BOB_CHAIN_CHOMP_GATE","BOB"},{"E_MODEL_BOWSER_2_TILTING_ARENA","BOWSER_2"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_1","BOWSER_3"},{"E_MODEL_CASTLE_WATER_LEVEL_PILLAR","CASTLE"},{"E_MODEL_CASTLE_GROUNDS_VCUTM_GRILL","CASTLE_GROUNDS"},{"E_MODEL_CCM_ROPEWAY_LIFT","CCM"},{"E_MODEL_DDD_BOWSER_SUB_DOOR","DDD"},{"E_MODEL_BBH_TILTING_FLOOR_PLATFORM","BBH"},{"E_MODEL_BITDW_SQUARE_PLATFORM","BITDW"},{"E_MODEL_HMC_METAL_PLATFORM","HMC"},{"E_MODEL_JRB_SHIP_BACK_LEFT_PART","JRB"},{"E_MODEL_LLL_MOVING_OCTAGONAL_MESH_PLATFORM","LLL"},{"E_MODEL_RR_SLIDING_PLATFORM","RR"},{"E_MODEL_SL_SNOW_TRIANGLE","SL"},{"E_MODEL_SSL_GRINDEL","SSL"},{"E_MODEL_THI_HUGE_ISLAND_TOP","THI"},{"E_MODEL_TTC_ROTATING_CUBE","TTC"},{"E_MODEL_TTM_STAR_CAGE","TTM"},{"E_MODEL_WDW_SQUARE_FLOATING_PLATFORM","WDW"},{"E_MODEL_WF_BREAKABLE_WALL_RIGHT","WF"},{false,"VCUTM"},},[0x37]={{"E_MODEL_BITFS_TILTING_SQUARE_PLATFORM","BITFS"},{"E_MODEL_BITS_TWIN_SLIDING_PLATFORMS","BITS"},{"E_MODEL_BOB_SEESAW_PLATFORM","BOB"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_2","BOWSER_3"},{"E_MODEL_CASTLE_CLOCK_MINUTE_HAND","CASTLE"},{"E_MODEL_CASTLE_GROUNDS_FLAG","CASTLE_GROUNDS"},{"E_MODEL_CCM_SNOWMAN_HEAD","CCM"},{"E_MODEL_DDD_BOWSER_SUB","DDD"},{"E_MODEL_BBH_TUMBLING_PLATFORM","BBH"},{"E_MODEL_BITDW_SEESAW_PLATFORM","BITDW"},{"E_MODEL_HMC_METAL_ARROW_PLATFORM","HMC"},{"E_MODEL_JRB_SHIP_RIGHT_HALF_PART","JRB"},{"E_MODEL_LLL_SINKING_ROCK_BLOCK","LLL"},{"E_MODEL_RR_FLYING_CARPET","RR"},{"E_MODEL_SL_CRACKED_ICE","SL"},{"E_MODEL_SSL_SPINDEL","SSL"},{"E_MODEL_THI_TINY_ISLAND_TOP","THI"},{"E_MODEL_TTC_ROTATING_PRISM","TTC"},{"E_MODEL_TTM_BLUE_SMILEY","TTM"},{"E_MODEL_WDW_ARROW_LIFT","WDW"},{"E_MODEL_WF_BREAKABLE_WALL_LEFT","WF"},},[0x38]={{"E_MODEL_BITFS_SINKING_PLATFORMS","BITFS"},{"E_MODEL_BOB_BARS_GRILLS","BOB"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_3","BOWSER_3"},{"E_MODEL_CASTLE_CLOCK_HOUR_HAND","CASTLE"},{"E_MODEL_CASTLE_GROUNDS_CANNON_GRILL","CASTLE_GROUNDS"},{"E_MODEL_DDD_POLE","DDD"},{"E_MODEL_BBH_TUMBLING_PLATFORM_PART","BBH"},{"E_MODEL_BITDW_SLIDING_PLATFORM","BITDW"},{"E_MODEL_HMC_ELEVATOR_PLATFORM","HMC"},{"E_MODEL_JRB_SHIP_BACK_RIGHT_PART","JRB"},{"E_MODEL_LLL_DRAWBRIDGE_PART","LLL"},{"E_MODEL_RR_OCTAGONAL_PLATFORM","RR"},{"E_MODEL_SL_CRACKED_ICE_CHUNK","SL"},{"E_MODEL_SSL_MOVING_PYRAMID_WALL","SSL"},{"E_MODEL_TTC_PENDULUM","TTC"},{"E_MODEL_TTM_YELLOW_SMILEY","TTM"},{"E_MODEL_WDW_WATER_LEVEL_DIAMOND","WDW"},{"E_MODEL_WF_KICKABLE_BOARD","WF"},},[0x39]={{"E_MODEL_BITFS_BLUE_POLE","BITFS"},{"E_MODEL_BITS_OCTAGONAL_PLATFORM","BITS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_4","BOWSER_3"},{"E_MODEL_CASTLE_CLOCK_PENDULUM","CASTLE"},{"E_MODEL_BBH_MOVING_BOOKSHELF","BBH"},{"E_MODEL_BITDW_FERRIS_WHEEL_AXLE","BITDW"},{"E_MODEL_HMC_ROLLING_ROCK","HMC"},{"E_MODEL_JRB_SUNKEN_SHIP","JRB"},{"E_MODEL_LLL_ROLLING_LOG","LLL"},{"E_MODEL_RR_ROTATING_BRIDGE_PLATFORM","RR"},{"E_MODEL_SSL_PYRAMID_ELEVATOR","SSL"},{"E_MODEL_TTC_LARGE_TREADMILL","TTC"},{"E_MODEL_TTM_STAR_SMILEY","TTM"},{"E_MODEL_WDW_HIDDEN_PLATFORM","WDW"},{"E_MODEL_WF_TOWER_DOOR","WF"},},[0x3A]={{"E_MODEL_BITFS_SINKING_CAGE_PLATFORM","BITFS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_5","BOWSER_3"},{"E_MODEL_BBH_MESH_ELEVATOR","BBH"},{"E_MODEL_BITDW_BLUE_PLATFORM","BITDW"},{"E_MODEL_HMC_ROCK_PIECE","HMC"},{"E_MODEL_JRB_SUNKEN_SHIP_BACK","JRB"},{"E_MODEL_LLL_ROTATING_BLOCK_FIRE_BARS","LLL"},{"E_MODEL_RR_TRIANGLE_PLATFORM","RR"},{"E_MODEL_SSL_PYRAMID_TOP","SSL"},{"E_MODEL_TTC_SMALL_TREADMILL","TTC"},{"E_MODEL_TTM_MOON_SMILEY","TTM"},{"E_MODEL_WDW_EXPRESS_ELEVATOR","WDW"},{"E_MODEL_WF_KICKABLE_BOARD_FELLED","WF"},},[0x3B]={{"E_MODEL_BITFS_ELEVATOR","BITFS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_6","BOWSER_3"},{"E_MODEL_BBH_MERRY_GO_ROUND","BBH"},{"E_MODEL_BITDW_STAIRCASE_FRAME4","BITDW"},{"E_MODEL_HMC_ROCK_SMALL_PIECE","HMC"},{"E_MODEL_JRB_ROCK","JRB"},{"E_MODEL_LLL_LARGE_WOOD_BRIDGE","LLL"},{"E_MODEL_RR_CRUISER_WING","RR"},{"E_MODEL_TTC_PUSH_BLOCK","TTC"},{"E_MODEL_WDW_RECTANGULAR_FLOATING_PLATFORM","WDW"},},[0x3C]={{"E_MODEL_BITFS_STRETCHING_PLATFORMS","BITFS"},{"E_MODEL_BITS_BLUE_PLATFORM","BITS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_7","BOWSER_3"},{"E_MODEL_BBH_WOODEN_TOMB","BBH"},{"E_MODEL_BITDW_STAIRCASE_FRAME3","BITDW"},{"E_MODEL_HMC_RED_GRILLS","HMC"},{"E_MODEL_JRB_SLIDING_BOX","JRB"},{"E_MODEL_LLL_FALLING_PLATFORM","LLL"},{"E_MODEL_RR_SEESAW_PLATFORM","RR"},{"E_MODEL_TTC_ROTATING_HEXAGON","TTC"},{"E_MODEL_WDW_ROTATING_PLATFORM","WDW"},},[0x3D]={{"E_MODEL_BITFS_SEESAW_PLATFORM","BITFS"},{"E_MODEL_BITS_FERRIS_WHEEL_AXLE","BITS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_8","BOWSER_3"},{"E_MODEL_BITDW_STAIRCASE_FRAME2","BITDW"},{"E_MODEL_JRB_FALLING_PILLAR","JRB"},{"E_MODEL_LLL_LARGE_FALLING_PLATFORM","LLL"},{"E_MODEL_RR_L_SHAPED_PLATFORM","RR"},{"E_MODEL_TTC_ROTATING_TRIANGLE","TTC"},},[0x3E]={{"E_MODEL_BITFS_MOVING_SQUARE_PLATFORM","BITFS"},{"E_MODEL_BITS_ARROW_PLATFORM","BITS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_9","BOWSER_3"},{"E_MODEL_BITDW_STAIRCASE_FRAME1","BITDW"},{"E_MODEL_JRB_FALLING_PILLAR_BASE","JRB"},{"E_MODEL_LLL_ROTATING_HEXAGONAL_RING","LLL"},{"E_MODEL_RR_SWINGING_PLATFORM","RR"},{"E_MODEL_TTC_PIT_BLOCK","TTC"},},[0x3F]={{"E_MODEL_BITFS_SLIDING_PLATFORM","BITFS"},{"E_MODEL_BITS_SEESAW_PLATFORM","BITS"},{"E_MODEL_BOWSER_3_FALLING_PLATFORM_10","BOWSER_3"},{"E_MODEL_BITDW_STAIRCASE","BITDW"},{"E_MODEL_JRB_FLOATING_PLATFORM","JRB"},{"E_MODEL_LLL_SINKING_RECTANGULAR_PLATFORM","LLL"},{"E_MODEL_RR_DONUT_PLATFORM","RR"},{"E_MODEL_TTC_PIT_BLOCK_UNUSED","TTC"},},[0x40]={{"E_MODEL_BITFS_TUMBLING_PLATFORM_PART","BITFS"},{"E_MODEL_BITS_TILTING_W_PLATFORM","BITS"},{"E_MODEL_LLL_SINKING_SQUARE_PLATFORMS","LLL"},{"E_MODEL_RR_ELEVATOR_PLATFORM","RR"},{"E_MODEL_TTC_ELEVATOR_PLATFORM","TTC"},},[0x41]={{"E_MODEL_BITFS_TUMBLING_PLATFORM","BITFS"},{"E_MODEL_BITS_STAIRCASE","BITS"},{"E_MODEL_LLL_TILTING_SQUARE_PLATFORM","LLL"},{"E_MODEL_RR_TRICKY_TRIANGLES","RR"},{"E_MODEL_TTC_CLOCK_HAND","TTC"},},[0x42]={{"E_MODEL_BITS_STAIRCASE_FRAME1","BITS"},{"E_MODEL_RR_TRICKY_TRIANGLES_FRAME1","RR"},{"E_MODEL_TTC_SPINNER","TTC"},},[0x43]={{"E_MODEL_BITS_STAIRCASE_FRAME2","BITS"},{"E_MODEL_LLL_BOWSER_PIECE_1","LLL"},{"E_MODEL_RR_TRICKY_TRIANGLES_FRAME2","RR"},{"E_MODEL_TTC_SMALL_GEAR","TTC"},},[0x44]={{"E_MODEL_BITS_STAIRCASE_FRAME3","BITS"},{"E_MODEL_LLL_BOWSER_PIECE_2","LLL"},{"E_MODEL_RR_TRICKY_TRIANGLES_FRAME3","RR"},{"E_MODEL_TTC_LARGE_GEAR","TTC"},},[0x45]={{"E_MODEL_BITS_STAIRCASE_FRAME4","BITS"},{"E_MODEL_LLL_BOWSER_PIECE_3","LLL"},{"E_MODEL_RR_TRICKY_TRIANGLES_FRAME4","RR"},},[0x49]={{"E_MODEL_LLL_BOWSER_PIECE_7","LLL"},{"E_MODEL_BITS_WARP_PIPE","BITS"},},[0x54]={{"E_MODEL_BIRDS","CASTLE_GROUNDS"},{"E_MODEL_BLARGG","BITFS LLL WMOTR"},{"E_MODEL_BOO","BBH CASTLE_COURTYARD"},{"E_MODEL_BULLET_BILL","TTC WDW WF"},{"E_MODEL_ENEMY_LAKITU","BITDW RR THI"},{"E_MODEL_MANTA_RAY","DDD JRB SA"},{"E_MODEL_POKEY_HEAD","SSL"},{"E_MODEL_SPINDRIFT","CCM SL"},{"E_MODEL_WATER_BOMB","BOB"},{false,"COTMC HMC PSS TOTWC TTM VCUTM"},},[0x55]={{"E_MODEL_CAP_SWITCH","COTMC PSS TOTWC VCUTM"},{"E_MODEL_MONTY_MOLE","HMC TTM"},{"E_MODEL_MR_BLIZZARD_HIDDEN","CCM SL"},{"E_MODEL_POKEY_BODY_PART","SSL"},{"E_MODEL_BETA_BOO_KEY","BBH CASTLE_COURTYARD"},{"E_MODEL_SPINY_BALL","BITDW RR THI"},{"E_MODEL_UNAGI","DDD JRB SA"},{"E_MODEL_WATER_BOMB_SHADOW","BOB"},{"E_MODEL_YELLOW_SPHERE","TTC WDW WF"},{"E_MODEL_YOSHI","CASTLE_GROUNDS"},},[0x56]={{"E_MODEL_BULLY","BITFS LLL WMOTR"},{"E_MODEL_HAUNTED_CHAIR","BBH CASTLE_COURTYARD"},{"E_MODEL_HOOT","TTC WDW WF"},{"E_MODEL_KING_BOBOMB","BOB"},{"E_MODEL_MR_BLIZZARD","CCM SL"},{"E_MODEL_SPINY","BITDW RR THI"},{"E_MODEL_SUSHI","DDD JRB SA"},{"E_MODEL_TWEESTER","SSL"},{"E_MODEL_UKIKI","HMC TTM"},{false,"COTMC PSS TOTWC VCUTM"},},[0x57]={{"E_MODEL_BULLY_BOSS","BITFS LLL WMOTR"},{"E_MODEL_FWOOSH","HMC TTM"},{"E_MODEL_KLEPTO","SSL"},{"E_MODEL_MAD_PIANO","BBH CASTLE_COURTYARD"},{"E_MODEL_PENGUIN","CCM SL"},{"E_MODEL_WIGGLER_HEAD","BITDW RR THI"},{"E_MODEL_YOSHI_EGG","TTC WDW WF"},{false,"DDD JRB SA"},},[0x58]={{"E_MODEL_BOOKEND_PART","BBH CASTLE_COURTYARD"},{"E_MODEL_CLAM_SHELL","DDD JRB SA"},{"E_MODEL_EYEROK_LEFT_HAND","SSL"},{"E_MODEL_THWOMP","TTC WDW WF"},{"E_MODEL_WIGGLER_BODY","BITDW RR THI"},},[0x59]={{"E_MODEL_BOOKEND","BBH CASTLE_COURTYARD"},{"E_MODEL_BUBBA","BITDW RR THI"},{"E_MODEL_EYEROK_RIGHT_HAND","SSL"},{"E_MODEL_HEAVE_HO","TTC WDW WF"},},[0x64]={{"E_MODEL_BOWSER","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_BUB","DDD JRB SA WDW"},{"E_MODEL_CHILL_BULLY","CCM SL"},{"E_MODEL_MIPS","CASTLE CASTLE_GROUNDS"},{"E_MODEL_PIRANHA_PLANT","BITS BOB THI WF"},{"E_MODEL_SWOOP","BBH BITDW BITFS COTMC HMC LLL WMOTR"},},[0x65]={{"E_MODEL_BOO_CASTLE","CASTLE CASTLE_GROUNDS"},{"E_MODEL_BOWSER_BOMB_CHILD_OBJ E_MODEL_BOWSER_BOMB","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_BIG_CHILL_BULLY","CCM SL"},{"E_MODEL_METALLIC_BALL","BITS BOB THI WF"},{"E_MODEL_SCUTTLEBUG","BBH BITDW BITFS COTMC HMC LLL WMOTR"},{"E_MODEL_TREASURE_CHEST_BASE","DDD JRB SA WDW"},},[0x66]={{"E_MODEL_BOWSER_SMOKE","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_CHAIN_CHOMP","BITS BOB THI WF"},{"E_MODEL_LAKITU","CASTLE CASTLE_GROUNDS"},{"E_MODEL_MONEYBAG","CCM SL"},{"E_MODEL_MR_I_IRIS","BBH BITDW BITFS COTMC HMC LLL WMOTR"},{"E_MODEL_TREASURE_CHEST_LID","DDD JRB SA WDW"},},[0x67]={{"E_MODEL_BOWSER_FLAMES","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_CYAN_FISH","DDD JRB SA WDW"},{"E_MODEL_MR_I","BBH BITDW BITFS COTMC HMC LLL WMOTR"},{"E_MODEL_WHOMP","BITS BOB THI WF"},},[0x68]={{"E_MODEL_DORRIE","BBH BITDW BITFS COTMC HMC LLL WMOTR"},{"E_MODEL_BOWSER_WAVE","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_KOOPA_WITH_SHELL","BITS BOB THI WF"},{"E_MODEL_WATER_RING","DDD JRB SA WDW"},},[0x69]={{"E_MODEL_BOWSER2","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_SKEETER","DDD JRB SA WDW"},},[0xB3]={{"E_MODEL_BOWSER_BOMB_CHILD_OBJ E_MODEL_BOWSER_BOMB","BOWSER_1 BOWSER_2 BOWSER_3"},{"E_MODEL_WATER_MINE","DDD JRB SA WDW"},},}
local MODEL,X,ax={},{},{}G.MODEL,G.HOLDS,G.KNOWN_LEVELS=MODEL,X,ax
local function aJ(text)
local out={}for word in string.gmatch(text or"","%S+")do out[#out+1]=word end
return out
end
function G.build()for k in pairs(MODEL)do MODEL[k]=nil end
for k in pairs(X)do X[k]=nil end
for k in pairs(ax)do ax[k]=nil end
for _,name in ipairs(aJ(G.KNOWN))do
local level=_G["LEVEL_"..name]if type(level)=="number"then
ax[level]=true
X[level]=X[level]or{}end
end
for id,rows in pairs(G.TABLE or{})do
for _,row in ipairs(rows)do
local key=false
if row[1]then
local names=aJ(row[1])key=names[1]for _,name in ipairs(names)do
local e=_G[name]if type(e)=="number"then
MODEL[e]=MODEL[e]or{key=key,at={}}MODEL[e].at[id]=true
end
end
end
for _,name in ipairs(aJ(row[2]))do
local level=_G["LEVEL_"..name]if type(level)=="number"and X[level]~=nil then
X[level][id]=key
end
end
end
end
end
G.build()
function G.risky(e)return MODEL[e]~=nil
end
function G.level()
local bj=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local level=bj~=nil and bj.currLevelNum or nil
local bn=OF.groups
if level~=nil and bn~=nil and type(bn.vanilla_of)=="function"then
local ok,v=pcall(bn.vanilla_of,level)if ok and type(v)=="number"then level=v end
end
return level
end
local function ae(level)if level==nil or not ax[level]then return false end
if type(level_is_vanilla_level)=="function"then
local ok,vanilla=pcall(level_is_vanilla_level,level)if ok and vanilla==false then return false end
end
return true
end
G.known=ae
function G.held(id,level)level=level or G.level()if not ae(level)then return nil end
return X[level][id]end
local function ag(a_,level)if not ae(level)then return false end
local here=X[level]for id in pairs(a_.at)do
if here[id]==a_.key then return true end
end
return false
end
function G.room_ready()
local bg=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bg==nil then return false end
if bg.currAreaSyncValid==false or bg.currLevelSyncValid==false then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
return m~=nil and m.area~=nil
end
G.copy={}
local O={}
function G.level_loaded()
local level=G.level()
local unknown=not ae(level)
local ay=0
for _,aP in pairs(MODEL)do
if G.copy[aP.key]=="good"and(unknown or ag(aP,level))then
G.copy[aP.key]="stale"ay=ay+1
end
end
G.staleMarked=(G.staleMarked or 0)+ay
return ay
end
local function aK(a0,level)
local here=X[level]for id in pairs(a0.at)do
if here[id]~=nil and here[id]~=a0.key then return true end
end
return false
end
G.FALLBACK={[E_MODEL_BBH_HAUNTED_DOOR]=E_MODEL_CASTLE_CASTLE_DOOR,[E_MODEL_HMC_WOODEN_DOOR]=E_MODEL_CASTLE_CASTLE_DOOR,[E_MODEL_CCM_CABIN_DOOR]=E_MODEL_CASTLE_CASTLE_DOOR,}G.fallbacks=G.fallbacks or 0
function G.look(e)if MODEL[e]==nil then return e end
if G.safe(e)then return e end
local fb=G.FALLBACK[e]if fb~=nil and MODEL[fb]==nil then
G.fallbacks=G.fallbacks+1
return fb
end
G.forced=(G.forced or 0)+1
return e
end
function G.free(e)if type(spawn_non_sync_object)~="function"or type(obj_has_model_extended)~="function"then
return nil
end
OF.keepErrorModel=true
local made,aL=pcall(spawn_non_sync_object,id_bhvStaticObject,E_MODEL_ERROR_MODEL,0,-30000,0,nil)
OF.keepErrorModel=false
if not made or aL==nil then return nil end
local a1=obj_has_model_extended(aL,e)~=0
obj_mark_for_deletion(aL)return a1
end
function G.safe(e)
local ai=MODEL[e]if ai==nil then return true,"no level puts another model at its id"end
if not G.room_ready()then return false,"the lobby is not synchronised"end
local aD=G.copy[ai.key]if aD=="good"then return true,"its own copy"end
local level=G.level()if ag(ai,level)then return true,"this level loads it"end
if aD=="stale"then
if ae(level)and not aK(ai,level)then return true,"its slots are empty here"end
if O[ai.key]then return false,"its copy would take a slot this level fills"end
if G.free(e)==true then
G.copy[ai.key]="good"return true,"its slot is free again"end
O[ai.key]=true
return false,"its copy would take a slot this level fills"end
if type(aD)=="number"then
if ae(level)and X[level][aD]==nil then
return true,"filed under a slot this level leaves empty"end
return false,"filed under a slot this level fills"end
if O[ai.key]then return false,"its slot is not free"end
if G.free(e)==true then return true,"its slot is free"end
O[ai.key]=true
return false,"its slot is not free"end
function G.would_misfile(e)
local aA=MODEL[e]if aA==nil then return false end
if not G.room_ready()then return false end
if G.copy[aA.key]=="stale"then return not G.safe(e)end
if G.copy[aA.key]~=nil then return false end
if ag(aA,G.level())then return false end
if O[aA.key]then return true end
if G.free(e)==false then
O[aA.key]=true
return true
end
return false
end
local aa,T=nil,nil
local function aN(e,raw)
local al=MODEL[e]if al==nil or type(raw)~="number"then return true end
if raw>G.VANILLA_END then
if G.copy[al.key]~="stale"then G.copy[al.key]="good"end
return true
end
local level=G.level()if not ae(level)then
if G.copy[al.key]~="good"then G.copy[al.key]=raw end
return true
end
local here=X[level][raw]if here==al.key then return true end
if G.copy[al.key]~="good"then G.copy[al.key]=raw end
return here==nil
end
local U=setmetatable({},{__mode="k"})G.putModel=U
function G.model_of(o)if o==nil then return nil end
local id=OF.util.optional("obj_get_model_id_extended",nil,o)if id==E_MODEL_ERROR_MODEL then
local put=U[o]if put~=nil then return put end
end
return id
end
local function az(aX,bhv,e,x,y,z,fn)
local ba,aQ=aa,T
aa,T=e,nil
local o=OF.util.optional(aX,nil,bhv,e,x,y,z,fn)
local raw=T
aa,T=ba,aQ
if o~=nil then
aN(e,raw)U[o]=e
end
return o
end
local function aH(aB,bhv,e,x,y,z,fn,must)fn=OF.util.spawn_setup(fn)if MODEL[e]==nil then return OF.util.optional(aB,nil,bhv,e,x,y,z,fn)end
local a2=G.look(e)if a2~=e then return OF.util.optional(aB,nil,bhv,a2,x,y,z,fn)end
return az(aB,bhv,e,x,y,z,fn)end
function G.spawn_sync(bhv,e,x,y,z,fn,must)
local o=aH("spawn_sync_object",bhv,e,x,y,z,fn,must)if o~=nil and G.note_sync_spawn~=nil then G.note_sync_spawn(o)end
if o~=nil then G.face_sprite(o,e)end
return o
end
function G.spawn_lobby(bhv,e,x,y,z,fn,must,always)if OF.util.asks(OF.groups,"lobby_setup")then
fn=OF.groups.lobby_setup(fn,always)end
return G.spawn_sync(bhv,e,x,y,z,fn,must)end
G.POOL_HEADROOM=60
G.poolSeen,G.poolSeenAt=0,nil
G.refusedFull=0
function G.pool_full()
local S=OF.spawner
if not OF.util.asks(S,"pool_count")then return false end
local line=(S.POOL_CAPACITY or 1200)-G.POOL_HEADROOM
local now=get_global_timer~=nil and get_global_timer()or 0
if OF.util.asks(S,"pool_live")and S.pool_live()then
G.poolSeen,G.poolSeenAt=S.pool_count()or 0,now
return G.poolSeen>=line
end
if G.poolSeenAt==nil or now<G.poolSeenAt or now-G.poolSeenAt>=30 then
G.poolSeen=S.pool_count()or 0
G.poolSeenAt=now
end
if G.poolSeen>=line and G.poolSeenAt~=now then
G.poolSeen=S.pool_count()or 0
G.poolSeenAt=now
end
return G.poolSeen>=line
end
function G.spawn_non_sync(bhv,e,x,y,z,fn,must)if G.pool_full()then
G.refusedFull=G.refusedFull+1
return nil
end
local o=aH("spawn_non_sync_object",bhv,e,x,y,z,fn,must)if o~=nil then
G.poolSeen=G.poolSeen+1
if OF.util.asks~=nil and OF.util.asks(OF.util,"own")then OF.util.own(o,bhv)end
G.note_round_spawn(o,bhv)G.face_sprite(o,e)end
return o
end
G.roundSpawned=setmetatable({},{__mode="k"})G.roundSer=setmetatable({},{__mode="k"})
function G.note_round_spawn(o,bhv)if o==nil then return false end
local gm=OF.gamemodes
if gm==nil or type(gm.is_running)~="function"or not gm.is_running()then return false end
if not G.spawns_for_round(gm)then return false end
G.roundSpawned[o]=bhv or true
local bo=OF.util
G.roundSer[o]=bo~=nil and bo.ser~=nil and bo.ser(o)or nil
return true
end
function G.spawns_for_round(bb)
local GR=OF.groups
if GR==nil or type(GR.round_here)~="function"or type(GR.mine)~="function"then return true end
local mode=type(bb.current)=="function"and bb.current()or nil
local mg=GR.MODE
if mode~=nil and type(bb.contract_value)=="function"and bb.contract_value(mode,"group")=="RUN"then
mg=GR.RUN
end
local mark=type(GR.spawn_mark)=="function"and GR.spawn_mark()or nil
if mark~=nil and GR.MARKS~=nil and mark==GR.MARKS[mg]then return true end
if not GR.round_here()then return false end
local mine=GR.mine()return mine==mg or mine==GR.FREE
end
function G.sweep_keeps(bhv)
local v=OF.venues
if v==nil or bhv==nil or bhv==true then return false end
return bhv==v.PIECE or bhv==v.BATCH
end
function G.keep_through_round(o)if o==nil then return o end
G.roundSpawned[o]=nil
G.roundSer[o]=nil
return o
end
function G.sweep_round()
local aE=0
local m=gMarioStates~=nil and gMarioStates[0]or nil
local me=m~=nil and m.marioObj or nil
local a3=G.roundSer
for o,bhv in pairs(G.roundSpawned)do
G.roundSpawned[o]=nil
local bk=a3[o]a3[o]=nil
local bh=not(OF.util~=nil and type(OF.util.owns)=="function")or OF.util.owns(o,bk)if bh and o.activeFlags~=nil and o.activeFlags~=0 and o.collisionData~=nil
and not G.sweep_keeps(bhv)then
if me~=nil and me.platform==o then me.platform=nil end
OF.util.optional("obj_mark_for_deletion",nil,o)aE=aE+1
end
end
G.roundSwept=(G.roundSwept or 0)+aE
return aE
end
OF.objsync=OF.objsync or{}
local J=OF.objsync
J.authorityDeletes=J.authorityDeletes or 0
J.hushedDeletes=J.hushedDeletes or 0
J.fallbackDeletes=J.fallbackDeletes or 0
J.syncSpawns=J.syncSpawns or 0
J.earlyIds=J.earlyIds or 0
J.runtimeObjects=J.runtimeObjects or 0
J.pendingHushed=J.pendingHushed or 0
G.RUNTIME_ID_BASE=4096
G.HUSH_WAIT_FRAMES=60
G.RUNTIME_WARN=64
G.RUNTIME_EVERY=150
local function am()return get_global_timer~=nil and get_global_timer()or 0
end
local function ao(o)
local id=o~=nil and o.oSyncID or nil
if type(id)~="number"or id==0 then return nil end
if OF.util.optional("sync_object_is_initialized",false,id)~=true then return nil end
return id
end
G.synced_id=ao
local function aj(bl)if bl==0 then return true end
local np,me=gNetworkPlayers[bl],gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
return np.currCourseNum==me.currCourseNum and np.currActNum==me.currActNum
and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
G.in_my_area=aj
function G.area_authority()
local best,aO=0,gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or 0
for li=1,MAX_PLAYERS-1 do
local a4=gNetworkPlayers[li]if a4~=nil and a4.connected and aj(li)and type(a4.globalIndex)=="number"and a4.globalIndex<aO then
best,aO=li,a4.globalIndex
end
end
return best
end
function G.delete_authority(o)
local id=ao(o)if id==nil then return nil end
if id>=G.RUNTIME_ID_BASE then
local bi=OF.util.local_from_global(math.floor(id/G.RUNTIME_ID_BASE)-1)if bi~=nil and aj(bi)then return bi end
end
return G.area_authority()end
local R=0
function G.delete_allowed(o)if o==nil or R>0 then return true end
local at=G.delete_authority(o)return at==nil or at==0
end
local P,N={},0
function G.forget_hushed_deletes()for id in pairs(P)do P[id]=nil end
N=0
J.pendingHushed=0
end
function G.delete_synced(o)if o==nil then return false end
local at=G.delete_authority(o)if at==nil or at==0 then
if at==0 then J.authorityDeletes=J.authorityDeletes+1 end
obj_mark_for_deletion(o)return true
end
local a5=OF.arena~=nil and OF.arena.hush or nil
if type(a5)~="function"then
obj_mark_for_deletion(o)return true
end
a5(o)
local id=o.oSyncID
if P[id]==nil then
P[id]={o=o,at=am()}N=N+1
J.hushedDeletes=J.hushedDeletes+1
J.pendingHushed=N
end
return false
end
local function aC(now)for id,entry in pairs(P)do
if now<entry.at or now-entry.at>=G.HUSH_WAIT_FRAMES then
P[id]=nil
N=N-1
local o=entry.o
local flags=o.activeFlags
if type(flags)=="number"and flags~=ACTIVE_FLAG_DEACTIVATED
and o.oSyncID==id and ao(o)==id then
R=R+1
pcall(obj_mark_for_deletion,o)R=R-1
J.fallbackDeletes=J.fallbackDeletes+1
end
end
end
if N<0 then N=0 end
J.pendingHushed=N
end
function G.note_sync_spawn(o)
local id=o~=nil and o.oSyncID or nil
if type(id)~="number"or id==0 then return end
J.syncSpawns=J.syncSpawns+1
if id<G.RUNTIME_ID_BASE then J.earlyIds=J.earlyIds+1 end
end
local aF={"OBJ_LIST_PLAYER","OBJ_LIST_EXT","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_LEVEL","OBJ_LIST_DEFAULT","OBJ_LIST_SURFACE","OBJ_LIST_POLELIKE","OBJ_LIST_SPAWNER","OBJ_LIST_UNIMPORTANT"}
local ah=nil
function G.runtime_objects()
local first=OF.util.binding("obj_get_first")
local bf=OF.util.binding("obj_get_next")
local count=0
if first~=nil and bf~=nil then
for _,name in ipairs(aF)do
local list=_G[name]
local o=list~=nil and first(list)or nil
local guard=0
while o~=nil and guard<1200 do
local id=o.oSyncID
if type(id)=="number"and id>=G.RUNTIME_ID_BASE
and o.activeFlags~=ACTIVE_FLAG_DEACTIVATED then
count=count+1
end
guard=guard+1
o=bf(o)end
end
end
J.runtimeObjects=count
J.runtimeWarn=count>G.RUNTIME_WARN
ah=am()return count
end
function G.objsync_line()return string.format("objsync: deletes %.0f own, %.0f hidden (%.0f waiting, %.0f late), ".."early ids %d of %d spawns, runtime objects %d%s",J.authorityDeletes,J.hushedDeletes,J.pendingHushed,J.fallbackDeletes,J.earlyIds,J.syncSpawns,J.runtimeObjects,J.runtimeWarn and" (over "..G.RUNTIME_WARN..")"or"")end
function G.objsync_step()
local now=am()if N>0 then aC(now)end
if ah==nil or now<ah or now-ah>=G.RUNTIME_EVERY then
G.runtime_objects()end
end
function G.set_model(o,e)if o==nil then return false end
if MODEL[e]==nil then
OF.util.optional("obj_set_model_extended",nil,o,e)if U[o]~=nil then U[o]=nil end
G.face_sprite(o,e)return true
end
local aR=G.look(e)if aR~=e then
OF.util.optional("obj_set_model_extended",nil,o,aR)if U[o]~=nil then U[o]=nil end
G.face_sprite(o,aR)return true
end
local bd,aS=aa,T
aa,T=e,nil
OF.util.optional("obj_set_model_extended",nil,o,e)
local raw=T
aa,T=bd,aS
U[o]=e
aN(e,raw)G.face_sprite(o,e)return true
end
local function ap(o,raw,ext)if G.face_sprite~=nil and ext~=E_MODEL_ERROR_MODEL then G.face_sprite(o,ext)end
if aa~=nil then
if T==nil then T=raw end
return
end
if type(raw)~="number"or raw>G.VANILLA_END then return end
local aG=ext~=nil and MODEL[ext]or nil
if aG==nil or G.copy[aG.key]=="good"or G.copy[aG.key]=="stale"then return end
local level=G.level()if ae(level)and X[level][raw]==aG.key then return end
G.copy[aG.key]=raw
end
G.on_set_model=ap
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
function G.needs()
local out,a6={},{}
local function add(e)if type(e)=="number"and MODEL[e]~=nil and not a6[e]then
a6[e]=true
out[#out+1]=e
end
end
local function row(value)if type(value)=="number"then
add(value)elseif type(value)=="table"then
add(value.model)if type(value.variants)=="table"then
for _,variant in pairs(value.variants)do
if type(variant)=="table"then add(variant.model)end
end
end
end
end
for _,av in ipairs(OF.SLOT_NEEDS)do
local list=av
if type(av)=="function"then
local ok,result=pcall(av)list=ok and result or nil
end
if type(list)=="number"then
add(list)elseif type(list)=="table"then
for _,value in pairs(list)do row(value)end
end
end
table.sort(out)return out
end
G.warmPending=true
local ab,ad=nil,0
function G.warm_step()if ab==nil then
ab,ad={},1
local level=G.level()for _,e in ipairs(G.needs())do
local a7=MODEL[e]
local aW=G.copy[a7.key]if aW~="good"and aW~="stale"and not ag(a7,level)then
ab[#ab+1]=e
end
end
end
local made,asked=0,0
while ad<=#ab and asked<G.WARM_PER_FRAME do
local e=ab[ad]ad=ad+1
asked=asked+1
if G.safe(e)then
local o=az("spawn_non_sync_object",id_bhvStaticObject,e,0,-30000,0,nil)if o~=nil then
obj_mark_for_deletion(o)made=made+1
end
end
end
if ad>#ab then
ab=nil
G.warmPending=false
end
return made
end
local function ak()for k in pairs(O)do O[k]=nil end
ab=nil
G.warmPending=true
if G.forget_hushed_deletes~=nil then G.forget_hushed_deletes()end
end
G.new_room=ak
function G.forget()for k in pairs(G.copy)do G.copy[k]=nil end
ak()end
G.SPRITES={E_MODEL_YELLOW_COIN="coin",E_MODEL_YELLOW_COIN_NO_SHADOW="coin",E_MODEL_RED_COIN="coin",E_MODEL_RED_COIN_NO_SHADOW="coin",E_MODEL_BLUE_COIN="coin",E_MODEL_BLUE_COIN_NO_SHADOW="coin",E_MODEL_RED_FLAME="flame",E_MODEL_RED_FLAME_SHADOW="flame",E_MODEL_BLUE_FLAME="flame",E_MODEL_SMOKE="face",E_MODEL_BURN_SMOKE="face",E_MODEL_WHITE_PUFF="face",E_MODEL_MIST="face",E_MODEL_EXPLOSION="face",E_MODEL_SPARKLES="face",E_MODEL_SPARKLES_ANIMATION="face",E_MODEL_CARTOON_STAR="face",E_MODEL_BUBBLE="face",E_MODEL_WATER_SPLASH="face",E_MODEL_WHITE_PARTICLE="face",E_MODEL_1UP="face",E_MODEL_HEART="face",E_MODEL_BOWLING_BALL="face",E_MODEL_TRAJECTORY_MARKER_BALL="face",E_MODEL_METALLIC_BALL="face",E_MODEL_YELLOW_SPHERE="face",E_MODEL_PURPLE_MARBLE="face",E_MODEL_YOSHI_EGG="face",E_MODEL_POKEY_HEAD="face",E_MODEL_POKEY_BODY_PART="face",E_MODEL_FWOOSH="face",E_MODEL_MR_I="face",E_MODEL_BOWSER_SMOKE="face",E_MODEL_BOWSER_FLAMES="face",E_MODEL_BUBBLY_TREE="upright",E_MODEL_COURTYARD_SPIKY_TREE="upright",E_MODEL_SNOW_TREE="upright",E_MODEL_PALM_TREE="upright",}G.SPRITE_KEEPS_FLAT={E_MODEL_HEART="id_bhvRecoveryHeart"}G.SPRITE_STEP={coin=1,flame=2}G.spriteKind=nil
G.spriteTurned=setmetatable({},{__mode="k"})G.spriteStepped=setmetatable({},{__mode="k"})G.spriteStepModel=setmetatable({},{__mode="k"})
function G.sprite_kind(e)if type(e)~="number"then return nil end
local map=G.spriteKind
if map==nil then
map={}for name,kind in pairs(G.SPRITES)do
local id=rawget(_G,name)if type(id)=="number"then map[id]=kind end
end
G.spriteKind=map
end
return map[e]end
local function aq(o)
local h=o.header
local g=h~=nil and h.gfx or nil
local aT=g~=nil and g.node or nil
if aT==nil or type(aT.flags)~="number"then return nil end
return aT
end
G.keptFlat=setmetatable({},{__mode="k"})
function G.keep_flat(o)if o==nil or G.keptFlat[o]then return end
G.keptFlat[o]=true
G.spriteTurned[o]=nil
local aM=aq(o)if aM==nil then return end
for _,aU in ipairs({GRAPH_RENDER_BILLBOARD,GRAPH_RENDER_CYLBOARD})do
if aU~=nil and OF.util.has_flag(aM.flags,aU)then aM.flags=aM.flags-aU end
end
end
function G.face_sprite(o,e)if o==nil then return nil end
if G.spriteStepped[o]~=nil and G.spriteStepModel[o]~=e then G.spriteStepped[o]=nil end
local aw=aq(o)if aw==nil then return nil end
local kind=G.sprite_kind(e)if kind==nil then
if G.spriteTurned[o]then
G.spriteTurned[o]=nil
G.spriteStepped[o]=nil
for _,a8 in ipairs({GRAPH_RENDER_BILLBOARD,GRAPH_RENDER_CYLBOARD})do
if OF.util.has_flag(aw.flags,a8)then aw.flags=aw.flags-a8 end
end
end
return nil
end
if id_bhvMario~=nil and OF.util.optional("obj_has_behavior_id",0,o,id_bhvMario)~=0 then return nil end
if G.keptFlat[o]then return nil end
for name,aY in pairs(G.SPRITE_KEEPS_FLAT)do
local bhv=rawget(_G,aY)if rawget(_G,name)==e and bhv~=nil
and OF.util.optional("obj_has_behavior_id",0,o,bhv)~=0 then return nil end
end
local aI=kind=="upright"and OF.util.asks(OF.costumes,"vanilla_turn")and OF.costumes.vanilla_turn()==true
local want=aI and GRAPH_RENDER_CYLBOARD or GRAPH_RENDER_BILLBOARD
if not OF.util.has_flag(aw.flags,GRAPH_RENDER_BILLBOARD)and not OF.util.has_flag(aw.flags,GRAPH_RENDER_CYLBOARD)then
OF.util.optional(aI and"obj_set_cylboard"or"obj_set_billboard",nil,o)if OF.util.has_flag(aw.flags,want)then G.spriteTurned[o]=true end
end
if G.SPRITE_STEP[kind]~=nil then
G.spriteStepped[o]=o.oAnimState or 0
G.spriteStepModel[o]=e
end
return kind
end
G.SPRITE_MODEL_EVERY=60
function G.sprite_step(frame)
local aZ=G.SPRITE_MODEL_EVERY
local n=0
for o,a9 in pairs(G.spriteStepped)do
local e=G.spriteStepModel[o]n=n+1
local aV=((frame or 0)+n)%aZ==0
if o.activeFlags==0 or not OF.util.alive(o)or o.oAnimState~=a9
or(aV and OF.util.optional("obj_has_model_extended",1,o,e)==0)then
G.spriteStepped[o]=nil
else
local every=G.SPRITE_STEP[G.sprite_kind(e)or""]or 1
if(frame or 0)%every==0 then
o.oAnimState=(a9+1)%0x10000
end
G.spriteStepped[o]=o.oAnimState
end
end
end
hook_event(HOOK_OBJECT_SET_MODEL,ap)hook_event(HOOK_ON_LEVEL_INIT,function()G.level_loaded();ak()end)hook_event(HOOK_ON_SYNC_VALID,ak)hook_event(HOOK_UPDATE,function()if G.warmPending and G.room_ready()then G.warm_step()end
if G.objsync_step~=nil then G.objsync_step()end
if next(G.spriteStepped)~=nil then
G.spriteFrame=(G.spriteFrame or 0)+1
G.sprite_step(G.spriteFrame)end
end)
function G.ready()return next(MODEL)~=nil
end
