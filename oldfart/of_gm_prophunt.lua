OF=OF or{}
local aa="a seeker"
local X="a hider"
local a4=3*30
local bU=6
local aI={
"metalbox","exbox",
"signpost","post",
"tree","snowtree","palmtree","spikytree",
"shell","clam","seaweed","coinswitch",
"coin","redcoin",
}
local G={
coin={model="E_MODEL_YELLOW_COIN",lift=0},
redcoin={model="E_MODEL_RED_COIN",lift=0},
}
local ah={exbox=3}
OF.gm_prophunt_WHITELIST_STATE=ah
local function R(bA,key)
local ce=G[key]
if ce~=nil then
local id=_G[ce.model]
return type(id)=="number"and id or nil
end
local entry=bA~=nil and bA.BY_KEY[key]or nil
return entry~=nil and entry.model or nil
end
local a_={"E_MODEL_BUBBLY_TREE","E_MODEL_SNOW_TREE",
"E_MODEL_COURTYARD_SPIKY_TREE","E_MODEL_PALM_TREE",
"E_MODEL_YELLOW_COIN","E_MODEL_RED_COIN","E_MODEL_BLUE_COIN",
"E_MODEL_YELLOW_COIN_NO_SHADOW","E_MODEL_RED_COIN_NO_SHADOW",
"E_MODEL_BLUE_COIN_NO_SHADOW",
"E_MODEL_1UP","E_MODEL_BOWLING_BALL"}
local function bg(model)
for i=1,4 do
local id=_G[a_[i]]
if id~=nil and id==model then return true end
end
return false
end
local function bw(model)
for _,name in ipairs(a_)do
if _G[name]~=nil and _G[name]==model then return true end
end
return false
end
local ay="ofM_PhProps"
local aB=250
local bO={
"E_MODEL_METAL_BOX",
"E_MODEL_EXCLAMATION_BOX",
"E_MODEL_WOODEN_SIGNPOST","E_MODEL_WOODEN_POST",
"E_MODEL_BUBBLY_TREE","E_MODEL_COURTYARD_SPIKY_TREE","E_MODEL_SNOW_TREE",
"E_MODEL_PALM_TREE",
"E_MODEL_KOOPA_SHELL","E_MODEL_CLAM_SHELL",
"E_MODEL_SEAWEED","E_MODEL_WATER_MINE",
"E_MODEL_BLUE_COIN_SWITCH","E_MODEL_PURPLE_SWITCH",
"E_MODEL_STAR","E_MODEL_1UP","E_MODEL_HEART",
"E_MODEL_YELLOW_COIN","E_MODEL_YELLOW_COIN_NO_SHADOW",
"E_MODEL_RED_COIN","E_MODEL_RED_COIN_NO_SHADOW",
"E_MODEL_BLUE_COIN","E_MODEL_BLUE_COIN_NO_SHADOW",
"E_MODEL_CAP_SWITCH","E_MODEL_BBH_WOODEN_TOMB",
"E_MODEL_BOOKEND","E_MODEL_HAUNTED_CHAIR","E_MODEL_MAD_PIANO",
"E_MODEL_JRB_ROCK","E_MODEL_BOWSER_BOMB",
"E_MODEL_BOWLING_BALL","E_MODEL_CASTLE_WATER_LEVEL_PILLAR",
"E_MODEL_TTC_PUSH_BLOCK","E_MODEL_SSL_TOX_BOX",
"E_MODEL_GOOMBA","E_MODEL_BLACK_BOBOMB","E_MODEL_BOBOMB_BUDDY",
"E_MODEL_KOOPA_WITH_SHELL","E_MODEL_CHAIN_CHOMP","E_MODEL_PIRANHA_PLANT",
"E_MODEL_SPINDRIFT","E_MODEL_PENGUIN","E_MODEL_SCUTTLEBUG","E_MODEL_BULLY",
"E_MODEL_CHUCKYA","E_MODEL_SKEETER","E_MODEL_MONTY_MOLE","E_MODEL_FLYGUY",
"E_MODEL_AMP","E_MODEL_SWOOP","E_MODEL_MONEYBAG","E_MODEL_HEAVE_HO",
"E_MODEL_KLEPTO","E_MODEL_BOO","E_MODEL_SNUFIT","E_MODEL_TRANSPARENT_STAR",
"E_MODEL_TOAD","E_MODEL_MIPS","E_MODEL_UKIKI",
}
local am=nil
local function ad(model)
if type(model)~="number"or model<=0 then return false end
if model==E_MODEL_ERROR_MODEL then return false end
if am==nil then
am={}
for _,name in ipairs(bO)do
local id=_G[name]
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then
am[id]=true
end
end
end
return am[model]==true
end
function OF.gm_prophunt_prop_model(model)
return ad(model)
end
local a5={
"id_bhvBreakableBox","id_bhvBreakableBoxSmall","id_bhvExclamationBox",
"id_bhvJumpingBox","id_bhvPushableMetalBox","id_bhvMessagePanel",
"id_bhvWoodenPost","id_bhvBlueCoinSwitch","id_bhvCapSwitch",
"id_bhvFloorSwitchHardcodedModel","id_bhvFloorSwitchAnimatesObject",
"id_bhvFloorSwitchGrills","id_bhvFloorSwitchHiddenObjects",
}
local aJ=100
local aK=0
local b1=0x800
local bh,bx=0.1,4.0
local aL=300
local b2=300
local aM=50
local aC="ofPhLift"
local aq=nil
local function b3()
if aq~=nil then return aq end
aq={}
local bi=OF.possess
if bi==nil or bi.catalogue==nil then return aq end
local bB=bi.catalogue()
if bB==nil then
aq=nil
return{}
end
for _,key in ipairs(aI)do
if bB.BY_KEY[key]~=nil or G[key]~=nil then
table.insert(aq,key)
end
end
return aq
end
local aN,az=nil,nil
local ab={}
local bz={E_MODEL_1UP=32,E_MODEL_HEART=55}
local function a6(model)
for name,cA in pairs(bz)do
if _G[name]~=nil and _G[name]==model then return cA end
end
return 0
end
OF.gm_prophunt_least_lift=a6
local function bC(cB)
local pieces={}
for part in string.gmatch(cB or"","[^;]+")do
local model,size,cC,cv,cw=part:match("^(%d+),(%d+),(%d+),(%d),?(%d*)$")
if model~=nil and ad(tonumber(model))then
local bQ=tonumber(size)/100
pieces[#pieces+1]={model=tonumber(model),
size=bQ,
lift=math.max(tonumber(cC),a6(tonumber(model))*bQ),
turns=cv=="1"or bw(tonumber(model)),
state=tonumber(cw)}
end
end
return pieces
end
local aV="ofM_PhBad"
local bj,aW=nil,nil
local function b4()
local all=b3()
local b5=gGlobalSyncTable[aV]
if type(b5)~="string"or b5==""then return all end
if b5==bj and aW~=nil then return aW end
local bk=OF.possess
local bD=bk~=nil and bk.catalogue~=nil and bk.catalogue()or nil
if bD==nil then return all end
local hidden={}
for id in string.gmatch(b5,"%d+")do hidden[tonumber(id)]=true end
local list={}
for _,key in ipairs(all)do
local model=R(bD,key)
if model==nil or not hidden[model]then list[#list+1]=key end
end
if#list==0 then list=all end
bj,aW=b5,list
return list
end
local function bq()
local all=b4()
local bE=gGlobalSyncTable[ay]
if type(bE)~="string"or bE==""then
ab={}
return all
end
if bE==aN and az~=nil then return az end
ab=bC(bE)
local list={}
for i=1,#ab do list[i]="lv"..i end
if#list==0 then list=all end
aN,az=bE,list
return list
end
local function ag(key)
if type(key)~="string"then return nil end
local n=tonumber(key:match("^lv(%d+)$"))
if n==nil then return nil end
bq()
return ab[n]
end
local al={}
local function N(list)
if list~=nil then al[#al+1]=list end
end
N(OBJ_LIST_DESTRUCTIVE)
N(OBJ_LIST_GENACTOR)
N(OBJ_LIST_PUSHABLE)
N(OBJ_LIST_LEVEL)
N(OBJ_LIST_DEFAULT)
N(OBJ_LIST_SURFACE)
N(OBJ_LIST_POLELIKE)
N(OBJ_LIST_UNIMPORTANT)
local function a7(o)
for _,name in ipairs(a5)do
local id=_G[name]
if type(id)=="number"then
local yes=OF.util.optional("obj_has_behavior_id",0,o,id)
if yes~=nil and yes~=0 and yes~=false then return true end
end
end
return false
end
local function bl(o)
local cf=o.header~=nil and o.header.gfx or nil
if cf==nil then return false end
if OF.util.has_flag(cf.node~=nil and cf.node.flags or 0,
GRAPH_RENDER_INVISIBLE or 0x10)then
return false
end
local ok,cD=pcall(function()return cf.animInfo.curAnim end)
if ok and cD~=nil then return false end
return true
end
local a8={
coin={model="E_MODEL_YELLOW_COIN",lift=aK,coin=true,turns=true},
redcoin={model="E_MODEL_RED_COIN",lift=aK,coin=true,turns=true},
bluecoin={model="E_MODEL_BLUE_COIN",lift=aK,coin=true,turns=true},
star={model="E_MODEL_STAR",lift=aJ,spin=true},
oneup={model="E_MODEL_1UP",lift=32,turns=true},
heart={model="E_MODEL_HEART",lift=55,spin=true,spinRate=0x200},
bluestar={model="E_MODEL_TRANSPARENT_STAR",lift=aJ,spin=true},
sign={model="E_MODEL_WOODEN_SIGNPOST"},
post={model="E_MODEL_WOODEN_POST",size=0.5},
exbox={model="E_MODEL_EXCLAMATION_BOX",size=2.0},
exmetal={model="E_MODEL_EXCLAMATION_BOX",size=2.0,state=1},
exvanish={model="E_MODEL_EXCLAMATION_BOX",size=2.0,state=2},
exyellow={model="E_MODEL_EXCLAMATION_BOX",size=2.0,state=3},
metalbox={model="E_MODEL_METAL_BOX"},
coinswitch={model="E_MODEL_BLUE_COIN_SWITCH",size=3.0},
purpleswitch={model="E_MODEL_PURPLE_SWITCH",size=1.5},
capswitch={model="E_MODEL_CAP_SWITCH"},
bubblytree={model="E_MODEL_BUBBLY_TREE",turns=true},
snowtree={model="E_MODEL_SNOW_TREE",turns=true},
spikytree={model="E_MODEL_COURTYARD_SPIKY_TREE",turns=true},
clam={model="E_MODEL_CLAM_SHELL",anims="clam_shell_seg5_anims_05001744",anim=0},
seaweed={model="E_MODEL_SEAWEED",anims="seaweed_seg6_anims_0600A4D4",anim=0},
goomba={model="E_MODEL_GOOMBA",size=1.5,anims="goomba_seg8_anims_0801DA4C",anim=0},
bobomb={model="E_MODEL_BLACK_BOBOMB",anims="bobomb_seg8_anims_0802396C",anim=0},
buddy={model="E_MODEL_BOBOMB_BUDDY",anims="bobomb_seg8_anims_0802396C",anim=0},
koopa={model="E_MODEL_KOOPA_WITH_SHELL",size=1.5,anims="koopa_seg6_anims_06011364",anim=9},
chomp={model="E_MODEL_CHAIN_CHOMP",size=2.0,anims="chain_chomp_seg6_anims_06025178",anim=0},
piranha={model="E_MODEL_PIRANHA_PLANT",anims="piranha_plant_seg6_anims_0601C31C",anim=8},
spindrift={model="E_MODEL_SPINDRIFT",anims="spindrift_seg5_anims_05002D68",anim=0},
penguin={model="E_MODEL_PENGUIN",anims="penguin_seg5_anims_05008B74",anim=0},
babypenguin={model="E_MODEL_PENGUIN",size=0.4,anims="penguin_seg5_anims_05008B74",anim=0},
scuttlebug={model="E_MODEL_SCUTTLEBUG",anims="scuttlebug_seg6_anims_06015064",anim=0},
bully={model="E_MODEL_BULLY",anims="bully_seg5_anims_0500470C",anim=0},
chuckya={model="E_MODEL_CHUCKYA",anims="chuckya_seg8_anims_0800C070",anim=5},
skeeter={model="E_MODEL_SKEETER",anims="skeeter_seg6_anims_06007DE0",anim=0},
montymole={model="E_MODEL_MONTY_MOLE",size=1.5,anims="monty_mole_seg5_anims_05007248",anim=3},
flyguy={model="E_MODEL_FLYGUY",size=1.5,anims="flyguy_seg8_anims_08011A64",anim=0},
amp={model="E_MODEL_AMP",anims="amp_seg8_anims_08004034",anim=0,lift=60},
swoop={model="E_MODEL_SWOOP",anims="swoop_seg6_anims_060070D0",anim=0},
moneybag={model="E_MODEL_MONEYBAG",anims="moneybag_seg6_anims_06005E5C",anim=0},
heaveho={model="E_MODEL_HEAVE_HO",size=2.0,anims="heave_ho_seg5_anims_0501534C",anim=0},
klepto={model="E_MODEL_KLEPTO",anims="klepto_seg5_anims_05008CFC",anim=0,lift=200},
chair={model="E_MODEL_HAUNTED_CHAIR",anims="chair_seg5_anims_05005784",anim=0},
piano={model="E_MODEL_MAD_PIANO",anims="mad_piano_seg5_anims_05009B14",anim=0},
boo={model="E_MODEL_BOO",lift=60},
snufit={model="E_MODEL_SNUFIT",lift=60},
ukiki={model="E_MODEL_UKIKI",anims="ukiki_seg5_anims_05015784",anim=0},
toad={model="E_MODEL_TOAD",anims="toad_seg6_anims_0600FB58",anim=0},
mips={model="E_MODEL_MIPS",anims="mips_seg6_anims_06015634",anim=0},
}
OF.gm_prophunt_PIECES=a8
local T={}
local function course(level,keys)
if type(level)=="number"then T[level]=keys end
end
course(LEVEL_BOB,{"star","exyellow","bluestar","goomba","bobomb","buddy","koopa",
"chomp","sign","post","bubblytree","exbox","coin","redcoin","oneup","heart"})
course(LEVEL_WF,{"star","exyellow","bluestar","piranha","sign","exmetal",
"coinswitch","coin","redcoin","bluecoin","oneup"})
course(LEVEL_JRB,{"star","exyellow","bluestar","clam","seaweed","buddy","sign",
"coinswitch","coin","redcoin","bluecoin","oneup"})
course(LEVEL_CCM,{"star","exyellow","bluestar","spindrift","penguin","babypenguin",
"snowtree","sign","coinswitch","coin","redcoin","bluecoin","oneup","heart"})
course(LEVEL_BBH,{"star","exyellow","bluestar","boo","chair","piano","scuttlebug",
"sign","exvanish","coinswitch","coin","redcoin","bluecoin","oneup"})
course(LEVEL_HMC,{"star","exyellow","bluestar","swoop","scuttlebug","sign",
"exmetal","coinswitch","purpleswitch","coin","redcoin","bluecoin","oneup",
"heart"})
course(LEVEL_LLL,{"star","exyellow","bluestar","bully","sign","exbox",
"coin","redcoin","oneup","heart"})
course(LEVEL_SSL,{"star","exyellow","bluestar","goomba","bobomb","klepto","flyguy",
"sign","exbox","coin","redcoin","bluecoin","oneup","heart"})
course(LEVEL_DDD,{"star","exyellow","bluestar","clam","seaweed","sign","exmetal",
"exvanish","coinswitch","coin","redcoin","bluecoin","oneup"})
course(LEVEL_SL,{"star","exyellow","bluestar","spindrift","goomba","flyguy",
"penguin","snowtree","sign","coin","redcoin","oneup"})
course(LEVEL_WDW,{"star","exyellow","bluestar","skeeter","heaveho","buddy","sign",
"exvanish","metalbox","coin","redcoin","bluecoin","oneup"})
course(LEVEL_TTM,{"star","exyellow","bluestar","bobomb","goomba","ukiki","flyguy",
"sign","coin","redcoin","bluecoin","oneup"})
course(LEVEL_THI,{"star","exyellow","bluestar","goomba","koopa","piranha","flyguy",
"chuckya","bubblytree","sign","post","coinswitch","coin","redcoin","bluecoin",
"oneup"})
course(LEVEL_TTC,{"star","exyellow","bluestar","bobomb","heaveho","coinswitch",
"coin","redcoin","bluecoin","oneup","heart"})
course(LEVEL_RR,{"star","exyellow","bluestar","bobomb","amp","coin","redcoin",
"bluecoin","oneup","heart"})
course(LEVEL_CASTLE_GROUNDS,{"star","exyellow","bluestar","bubblytree","sign",
"exbox","coin","oneup"})
course(LEVEL_CASTLE,{"star","exyellow","bluestar","toad","mips","coin","oneup"})
course(LEVEL_CASTLE_COURTYARD,{"star","exyellow","bluestar","boo","spikytree",
"sign","coin"})
course(LEVEL_BITDW,{"star","exyellow","bluestar","goomba","amp","sign","exmetal",
"purpleswitch","coin","redcoin","oneup"})
course(LEVEL_BITFS,{"star","exyellow","bluestar","bully","bobomb","amp","coin",
"redcoin","oneup","heart"})
course(LEVEL_BITS,{"star","exyellow","bluestar","goomba","bobomb","chuckya","amp",
"metalbox","purpleswitch","coin","redcoin","oneup","heart"})
course(LEVEL_PSS,{"star","exyellow","bluestar","sign","coinswitch","coin",
"bluecoin","oneup"})
course(LEVEL_SA,{"star","exyellow","bluestar","redcoin","oneup"})
course(LEVEL_WMOTR,{"star","exyellow","bluestar","buddy","exbox","coin","redcoin",
"oneup"})
course(LEVEL_TOTWC,{"star","exyellow","bluestar","exbox","capswitch","coin",
"redcoin"})
course(LEVEL_COTMC,{"star","exyellow","bluestar","snufit","sign","exmetal",
"capswitch","coin","redcoin","oneup"})
course(LEVEL_VCUTM,{"star","exyellow","bluestar","amp","exvanish","capswitch",
"coin","redcoin","oneup"})
OF.gm_prophunt_COURSE_PIECES=T
local U=nil
local function aD(model)
if U==nil then
U={}
for _,spec in pairs(a8)do
local id=_G[spec.model]
if type(id)=="number"and U[id]==nil then U[id]=spec end
end
end
return model~=nil and U[model]or nil
end
OF.gm_prophunt_piece_spec=aD
local function aG(level)
local keys=level~=nil and T[level]or nil
if keys==nil then return nil end
local parts,used={},0
for _,key in ipairs(keys)do
local spec=a8[key]
local id=spec~=nil and _G[spec.model]or nil
if type(id)=="number"and ad(id)then
local part=string.format("%.0f,%.0f,%.0f,%.0f",id,
math.floor((spec.size or 1)*100+0.5),spec.lift or 0,spec.turns and 1 or 0)
if spec.state~=nil then part=part..","..spec.state end
if used+#part+1<=aB then
parts[#parts+1]=part
used=used+#part+1
end
end
end
return table.concat(parts,";")
end
OF.gm_prophunt_course_pieces=aG
local function bF()
if obj_get_first==nil or obj_get_next==nil then return nil end
local cq={}
local cg=OF.possess~=nil and OF.possess.props or nil
if type(cg)=="table"then
for _,cE in pairs(cg)do cq[cE]=true end
end
local b7,parts,used={},{},0
for _,list in ipairs(al)do
local o=obj_get_first(list)
while o~=nil do
if o.activeFlags~=0 and not cq[o]and bl(o)
and(o.collisionData==nil or a7(o))then
local model=OF.util.optional("obj_get_model_id_extended",nil,o)
local spec=aD(model)
if ad(model)and not b7[model]
and not(spec~=nil and spec.anims~=nil)then
b7[model]=true
local scale=o.header.gfx.scale~=nil and o.header.gfx.scale.y or 1
local x,y,z=o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0
local floor=OF.util.optional("find_floor_height",nil,x,y+80,z)
local b8=0
if type(floor)=="number"and floor>-10000 then
b8=math.max(0,y-floor)
end
if scale>=bh and scale<=bx
and b8<=aL then
local cx=OF.util.has_flag(o.header.gfx.node.flags or 0,
GRAPH_RENDER_BILLBOARD or 4)
or OF.util.has_flag(o.header.gfx.node.flags or 0,
GRAPH_RENDER_CYLBOARD or 0x40)
local part=string.format("%.0f,%.0f,%.0f,%.0f",model,
math.floor(scale*100+0.5),math.floor(b8+0.5),
cx and 1 or 0)
if used+#part+1<=aB then
parts[#parts+1]=part
used=used+#part+1
end
end
end
end
o=obj_get_next(o)
end
end
local star=E_MODEL_STAR
if type(star)=="number"and not b7[star]and#parts>0 then
local part=string.format("%.0f,100,%.0f,0",star,aJ)
while#parts>0 and used+#part+1>aB do
used=used-#parts[#parts]-1
parts[#parts]=nil
end
table.insert(parts,1,part)
end
return table.concat(parts,";")
end
local co=-30000
function OF.gm_prophunt_node_has_geometry(root)
if root==nil then return nil end
local DL,cP,BB=GRAPH_NODE_TYPE_DISPLAY_LIST,GRAPH_NODE_TYPE_GENERATED_LIST,
GRAPH_NODE_TYPE_BILLBOARD
if DL==nil then return nil end
local cr,budget,br=false,400,false
local function walk(aO,ch)
local first=aO
while aO~=nil and budget>0 do
budget=budget-1
local t=aO.type or 0
if t==DL or t==cP or(t&0xFF)==(DL&0xFF)then cr=true end
if BB~=nil and(t==BB or(t&0xFF)==(BB&0xFF))then br=true end
if ch<24 and aO.children~=nil then walk(aO.children,ch+1)end
aO=aO.next
if aO==first then break end
end
end
walk(root,0)
if budget<=0 then return nil end
return cr,br
end
local ao={}
local function bs()
local cQ=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return cQ~=nil and cQ.currLevelNum or 0
end
local function a0(model)
if type(model)~="number"or spawn_non_sync_object==nil
or id_bhvStaticObject==nil or obj_get_model_id_extended==nil
or obj_mark_for_deletion==nil then
return nil
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local x=m~=nil and m.pos~=nil and m.pos.x or 0
local z=m~=nil and m.pos~=nil and m.pos.z or 0
local ok,o=pcall(spawn_non_sync_object,id_bhvStaticObject,model,x,co,z,nil)
if not ok or o==nil then return nil end
local id=OF.util.optional("obj_get_model_id_extended",nil,o)
local geo=true
pcall(function()geo=OF.gm_prophunt_node_has_geometry(o.header.gfx.sharedChild)end)
pcall(function()
o.header.gfx.node.flags=o.header.gfx.node.flags|(GRAPH_RENDER_INVISIBLE or 16)
end)
obj_mark_for_deletion(o)
if type(id)~="number"then return nil end
return id~=E_MODEL_NONE and id~=E_MODEL_ERROR_MODEL and geo~=false
end
local function ai(models)
local key=bs()
local cache=ao[key]
if cache==nil then
if a0(E_MODEL_STAR)~=true then return nil end
cache={}
ao[key]=cache
end
for _,model in ipairs(models)do
if cache[model]==nil then
local drawn=a0(model)
if drawn==nil then return nil end
cache[model]=drawn
end
end
return cache
end
OF.gm_prophunt_models_drawn=ai
function OF.gm_prophunt_forget_probes()ao={}end
local function bG(cs)
local models,parts={},{}
for part in string.gmatch(cs or"","[^;]+")do
local id=tonumber(part:match("^(%d+),"))
if id~=nil then
models[#models+1]=id
parts[#parts+1]={id=id,part=part}
end
end
local drawn=ai(models)
if drawn==nil then return cs,{}end
local keep,aX={},{}
for _,entry in ipairs(parts)do
if drawn[entry.id]then keep[#keep+1]=entry.part
else aX[#aX+1]=entry.id end
end
if#keep==0 then return"",aX end
return table.concat(keep,";"),aX
end
local function a2()
local bn=OF.possess
local bH=bn~=nil and bn.catalogue~=nil and bn.catalogue()or nil
if bH==nil then return""end
local models,ct={},{}
for _,key in ipairs(aI)do
local model=R(bH,key)
if model~=nil and not ct[model]then
ct[model]=true
models[#models+1]=model
end
end
local drawn=ai(models)
if drawn==nil then return""end
local ci={}
for _,model in ipairs(models)do
if not drawn[model]then ci[#ci+1]=string.format("%.0f",model)end
end
if#ci>=#models then return""end
return table.concat(ci,";")
end
function OF.gm_prophunt_probe_report()
local level=bs()
ao[level]=nil
local rows,models={},{}
local added={}
local function add(label,model)
if type(model)=="number"and not added[model]then
added[model]=true
rows[#rows+1]={label=label,model=model}
models[#models+1]=model
end
end
for _,key in ipairs(T[level]or{})do
local spec=a8[key]
add(key,spec~=nil and _G[spec.model]or nil)
end
local bo=OF.possess
local bI=bo~=nil and bo.catalogue~=nil and bo.catalogue()or nil
if bI~=nil then
for _,key in ipairs(aI)do
add(key,R(bI,key))
end
end
local drawn=ai(models)
if drawn==nil then return nil,level end
local ok,hidden={},{}
for _,row in ipairs(rows)do
local list=drawn[row.model]and ok or hidden
list[#list+1]=row.label
end
return{drawn=ok,hidden=hidden,level=level,
listed=T[level]~=nil},level
end
local function bJ()
local place=gGlobalSyncTable.ofGmPlace
if type(place)=="number"then return place end
if type(place)~="string"then return 0 end
local total=0
for i=1,#place do
total=(total+place:byte(i)*i)%100003
end
return total
end
local a3="ofPhProp"
local function bK(bV)
local row=gPlayerSyncTable[bV]
local n=row~=nil and row[a3]or 0
if type(n)~="number"then return 0 end
return math.floor(n)
end
local function O(aE)
local list=bq()
if#list==0 then return nil end
local np=gNetworkPlayers[aE]
if np==nil or not np.connected then return nil end
local seed=(np.globalIndex or aE)+bJ()*13
+bK(aE)
return list[(seed%#list)+1]
end
local b6={
coinswitch=3.0,
exbox=2.0,
boxoutline=2.0,
cratesmall=0.4,
post=0.5,
}
local function bt(key)
local piece=ag(key)
if piece~=nil then return piece.size end
return b6[key]or 1
end
local function bR(bW)
local row=gPlayerSyncTable[bW]
local n=row~=nil and row[aC]or 0
if type(n)~="number"then return 0 end
return math.floor(n)
end
local function aF(base)
return-math.floor(base/aM),math.floor(b2/aM)
end
OF.gm_prophunt_lift_range=aF
local function bL(a9,m)
if m==nil or m.pos==nil then return nil end
local key=O(a9)
local piece=ag(key)
local floor=m.pos.y
local base=piece~=nil and piece.lift
or(G[key]~=nil and G[key].lift)or 0
local cT,cU=aF(base)
local n=math.max(cT,math.min(bR(a9),cU))
return floor+math.max(0,base+n*aM)
end
OF.gm_prophunt_prop_y=bL
local function aP(o,m)
if o==nil or m==nil then return false end
local key=O(m.playerIndex or 0)
local piece=ag(key)
local model=piece~=nil and piece.model or nil
if model==nil then
local b9=OF.util.asks(OF.possess,"catalogue")and OF.possess.catalogue()or nil
model=key~=nil and R(b9,key)or nil
end
local spec=aD(model)
if spec==nil then return false end
local now=OF.util.optional("get_global_timer",0)or 0
o.oOpacity=255
if spec.spin then
o.oFaceAngleYaw=(now*(spec.spinRate or b1))%0x10000
elseif spec.coin then
o.oAnimState=now%8
elseif spec.anims~=nil then
local bM=gObjectAnimations~=nil and gObjectAnimations[spec.anims]or nil
if bM~=nil then
if o.oAnimations~=bM then o.oAnimations=bM end
local walk,ca,rate,aQ=spec.anim or 0,spec.anim or 0,nil,1.0
local cb=OF.pets
if type(cb)=="table"and type(cb.CATALOGUE)=="table"then
for _,e in ipairs(cb.CATALOGUE)do
if e.model==model and e.anims==spec.anims then
walk,ca=e.walk or walk,e.idle or ca
rate,aQ=e.walkRate or rate,e.idleAccel or aQ
break
end
end
end
local speed=math.abs(m.forwardVel or 0)
if rate==nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,walk,1.0)
elseif speed>0.5 then
local ba=speed*rate
if ba<0.5 then ba=0.5 elseif ba>3 then ba=3 end
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,walk,ba)
else
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,ca,aQ)
end
end
end
if piece~=nil and piece.state~=nil then o.oAnimState=piece.state
elseif piece==nil and ah[key]~=nil then o.oAnimState=ah[key]end
return true
end
OF.gm_prophunt_pose_prop=aP
local cF={
pose=aP,
model=function(key)
local piece=ag(key)
if piece~=nil then return piece.model end
return G[key]~=nil and R(nil,key)or nil
end,
y=bL,
cam=function(key)
local piece=ag(key)
return piece~=nil and bg(piece.model)or false
end,
flat=function(key)
local piece=ag(key)
if piece~=nil then return piece.turns end
return G[key]~=nil
end,
}
local bN={L_TRIG,R_JPAD}
local aR=X_BUTTON or 0x0040
local aS=Y_BUTTON or 0x0080
local P=0
local function av(m,button)
local cG=OF.util.has_flag(m.controller.buttonDown or 0,button)
local was=OF.util.has_flag(P,button)
return cG and not was
end
local function aT(button)
return OF.util.asks(OF.input,"opener")and OF.input.opener()==button
end
local function ak(bX)
if OF.gamemodes==nil or not OF.gamemodes.is_running()then return false end
local now=OF.gamemodes.current()
if now==nil or now.key~="prophunt"then return false end
if OF.gamemodes.role(bX)~=X then return false end
return true
end
local function cp(m)
if m==nil then return false end
return math.abs(m.forwardVel or 0)>bU
end
local J=0
function OF.gm_prophunt_miss_left()
if J<=0 then return nil end
return math.min(1,J/a4)
end
local bP=170
function OF.gm_prophunt_catch_point(ap)
if not ak(ap)then return nil end
local m=gMarioStates[ap]
if m==nil or m.pos==nil then return nil end
local y=bL(ap,m)
if y==nil then return nil end
local size=bt(O(ap))or 1
return m.pos.x,y+40*size,m.pos.z,bP*math.max(1,size)
end
function OF.gm_prophunt_disguise_for(bb)
if not ak(bb)then return nil end
return O(bb)
end
function OF.gm_prophunt_animate_props()
local cj=OF.possess~=nil and OF.possess.props or nil
if type(cj)~="table"then return end
for bd,o in pairs(cj)do
if o~=nil and o.activeFlags~=0 and ak(bd)then
aP(o,gMarioStates[bd])
end
end
end
local a1={}
OF.gamemodes.hook("prophunt",HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
local cc=m.playerIndex or 0
local cd=ak(cc)
if not cd and not a1[cc]then return end
a1[cc]=cd or nil
OF.gamemodes.quiet_bubbles(m,cd)
end)
local mode={
key="prophunt",
ownBody=function(cV)local r=OF.gamemodes.role(cV)return r~=nil and r~="a seeker"end,
contract={
nameTag="off",
syncKeys={"ofM_PhBad","ofM_PhProps"},
late="play",
afk=false,
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Hiders are dressed as the course's furniture and hold still. Seekers hit them before the clock runs out - a wrong swing holds you for three seconds.",
},
bonking=true,
enemiesIgnore=true,
marking={players=false},
noNametags=true,
allActs=true,
catchers={[aa]=true},
catchChime=true,
name="Prop Hunt",
blurb="the hiders are the furniture - the seekers have to guess",
seekerMetal=true,
aims={
[aa]="Swing at what you think is a person. A wrong guess costs you.",
[X]="You are part of the furniture. Hold still until the clock runs out.",
["out"]="You were found - watch the rest of it.",
},
how="One course. The hiders are dressed as its furniture.\n"
.."You are hidden, not a ghost - you can still be hit.\n"
.."Hiders and seekers bump; your side and the out pass.\n"
.."A prop slides when you walk, so holding still is the skill.\n"
.."How many of you seek is set below.\n"
.."A wrong swing holds a seeker for three seconds.\n"
.."Seekers are held while the hiders scatter and settle.\n"
.."A catch is a close attack, as in Hide and Seek.\n"
.."What being found costs a hider is set below.\n"
.."Every catch adds a minute to the clock.",
minPlayers=2,
hackOk=true,
maps="anywhere",
roomsOut=OF.gm_single_level_rooms_out({
"bowser1","bowser2","bowser3","the_plate","ice_donut",
"desert_cage","tower","wmotr","aquarium",
{level=LEVEL_CCM,area=2},{level=LEVEL_TTM,area=2},
{level=LEVEL_PSS,area=1},
{level=LEVEL_DDD,area=1},
{level=LEVEL_THI,area=1},{level=LEVEL_RR,area=1},
}),
mainCourses=true,
oneSpace={[LEVEL_JRB]=true},
cheatsGiven=OF.gamemodes.water_rule("hide"),
noDozing=true,
room={sweep={"cannons"},rules={interactions=0}},
defaultLimit=3*60,
target={name="seconds on the clock",
asks="How long the round runs",
help="each catch adds a minute",
clock=true,
default=3*60,
min=60,max=480,step=30},
caps={tiebreak=false,noTags=true},
outWord="FOUND",
lastWord="LAST PROP",
options={
{key="seekers",name="How many of you seek",
help="the share of the lobby that is looking",
choices={
{key="sized",name="by the size of the lobby",
help="one seeker at four players, three at ten, five at sixteen"},
{key="quarter",name="one in four",
help="about a quarter - two from five players"},
{key="third",name="one in three",
help="a faster sweep, for a course with few places to "
.."stand"},
{key="half",name="one in two",
help="half is looking, so a good hiding spot beats a far "
.."one"},
{key="one",name="one, however many are playing",
help="one seeker against a full level; the long game"},
}},
{key="scatter",name="How long the hiders get",
help="the seekers are held, and cannot see out",
choices={
{key="twenty",name="twenty seconds",
help="long enough to cross a course and settle in"},
{key="ten",name="ten seconds",
help="there is no time to reach the good half of the "
.."course"},
{key="forty",name="forty seconds",
help="enough to choose a place, not grab the first one"},
{key="sixty",name="a minute",
help="the widest setting; it eats into a short round's "
.."clock"},
}},
{key="caught",name="A hider who is found",
help="what being caught costs you",
choices={
{key="seeks",name="seeks with them",
help="the hunt speeds up; one fewer prop, one more "
.."seeker"},
{key="out",name="is out, and the last one hiding wins",
help="the last prop left standing takes the round"},
{key="freeze",name="is frozen until a hider frees them",
help="break cover to free them, or stay hidden"},
}},
{key="miss",name="A seeker who guesses wrong",
help="what it costs a seeker to guess wrong",
choices={
{key="held",name="is held for three seconds",
help="keeps swinging a guess, not a habit"},
{key="free",name="pays nothing",
help="a wrong swing is free, so stillness no longer helps"},
}},
},
}
local function aU()
return OF.gamemodes.option_is("miss","held")
end
mode.target.auto=function(n)
return n>=9 and 240 or 180
end
function mode.setup(players,aY)
if aY~=nil then aY.target=OF.gamemodes.auto_target(mode,players,aY)end
OF.hunt.setup(players,aY,mode)
end
function mode.on_start()
OF.hunt.on_start()
OF.gm_prophunt_forget_catches()
if OF.util.asks(OF.possess,"set_round_layer")then
OF.possess.set_round_layer(OF.gm_prophunt_disguise_for,bt,cF)
end
OF.util.publish_row(0,a3,0)
OF.util.publish_row(0,aC,0)
if OF.util.asks(OF.markers,"set_hide_veto")then
OF.markers.set_hide_veto(ak)
end
J=0
end
function mode.late_join(bY)
return OF.hunt.late_join(bY)
end
function mode.caught_role(bZ)
if OF.hunt==nil or OF.hunt.caught_role==nil then return nil end
return OF.hunt.caught_role(bZ)
end
function mode.caught_out()
if OF.hunt==nil or OF.hunt.caught_out==nil then return false end
return OF.hunt.caught_out()
end
function mode.update()
OF.hunt.update()
if J>0 then J=J-1 end
end
local function aZ(m,o)
if m==nil or o==nil then return false end
if m.playerIndex~=0 then return false end
if not OF.gamemodes.is_running()then return false end
local now=OF.gamemodes.current()
if now==nil or now.key~="prophunt"then return false end
if OF.gamemodes.role(0)~=aa then return false end
if not aU()then return false end
if OF.hunt.head_start_left()>0 then return false end
local ck=OF.possess~=nil and OF.possess.props or nil
if type(ck)=="table"then
for _,cH in pairs(ck)do
if cH==o then return false end
end
end
return true
end
local function aH(m,o)
if m==nil or o==nil or m.playerIndex~=0 then return nil end
if not OF.gamemodes.is_running()then return nil end
local now=OF.gamemodes.current()
if now==nil or now.key~="prophunt"then return nil end
if OF.gamemodes.role(0)~=aa then return nil end
local cl=OF.possess~=nil and OF.possess.props or nil
if type(cl)~="table"then return nil end
for li,cI in pairs(cl)do
if cI==o and type(li)=="number"and li~=0 then
OF.gamemodes.send_hit_claim(li)
return li
end
end
return nil
end
OF.gm_prophunt_struck=aH
OF.gamemodes.hook("prophunt",HOOK_ON_ATTACK_OBJECT,function(m,o)
aH(m,o)
if not aZ(m,o)then return end
J=a4
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("medal",OF.lang.t("MISS"),nil,{tone="bad"})end
OF.gamemodes.cue("bad")
end)
local aA={x=928,y=1050,z=-1248}
local bf=300
local bp=700
local aw={x=5795,y=-4600,z=2900}
local ae=false
local function bu(m)
local cu=OF.gamemodes.holding()
local cJ=gNetworkPlayers[0]
if cu==nil or cJ==nil or m==nil or m.pos==nil
or cu.level~=LEVEL_JRB or cJ.currLevelNum~=LEVEL_JRB
or cJ.currAreaIndex~=2 or not OF.gamemodes.one_space(LEVEL_JRB)then
ae=false
return false
end
local dx=m.pos.x-aA.x
local dy=m.pos.y-aA.y
local dz=m.pos.z-aA.z
local cz=math.sqrt(dx*dx+dy*dy+dz*dz)
if cz>bp then ae=true end
if not ae or cz>bf then return false end
ae=false
return OF.gamemodes.owe_passage(1,aw)
end
function OF.gm_prophunt_ship_door(m)
return bu(m)
end
OF.gm_prophunt_SHIP_DOOR=aA
OF.gm_prophunt_BAY_OUTSIDE_SHIP=aw
function mode.before_mario_update(m)
OF.hunt.before_mario_update(m)
if m~=nil and m.playerIndex==0 then bu(m)end
if J>0 and m~=nil and m.playerIndex==0 then
OF.input.hold(m)
end
local cy=OF.hunt~=nil and type(OF.hunt.rescue_on)=="function"and OF.hunt.rescue_on()
and OF.hunt.frozen(0)
if m~=nil and m.playerIndex==0 and ak(0)and not cy then
OF.input.poll(m)
local bS=false
for _,button in ipairs(bN)do
if not aT(button)and OF.input.pressed(button)then
bS=true
end
end
if bS then
OF.util.publish_row(0,a3,bK(0)+1)
OF.util.publish_row(0,aC,0)
OF.gamemodes.round_sound(SOUND_MENU_CLICK_CHANGE_VIEW)
end
local step=0
if av(m,aR)then step=1 end
if av(m,aS)then step=-1 end
local cK=m.controller.buttonDown or 0
P=0
for _,button in ipairs({aR,aS})do
if OF.util.has_flag(cK,button)then
P=P+button
end
end
if step~=0 then
local piece=ag(O(0))
local key=O(0)
local base=piece~=nil and piece.lift
or(G[key]~=nil and G[key].lift)or 0
local lo,hi=aF(base)
local want=math.max(lo,math.min(bR(0),hi))+step
if want>=lo and want<=hi then
OF.util.publish_row(0,aC,want)
OF.gamemodes.round_sound(SOUND_MENU_CLICK_CHANGE_VIEW)
end
end
end
end
local b_=60
local aj=nil
local ax={}
function OF.gm_prophunt_forget_catches()
aj=nil
ax={}
end
function OF.gm_prophunt_catch_minute()
if not OF.util.is_host()then return false end
local now,count={},0
local cL=OF.hunt~=nil and type(OF.hunt.rescue_on)=="function"and OF.hunt.rescue_on()
for _,entry in ipairs(OF.gamemodes.with_role(X))do
local cM=gNetworkPlayers[entry.localIndex]
if cM~=nil and type(cM.globalIndex)=="number"
and not(cL and OF.hunt.frozen(entry.localIndex))then
now[cM.globalIndex]=true
count=count+1
end
end
local was=aj
aj=now
if was==nil or count<=0 then return false end
local caught=0
for gi in pairs(was)do
if not now[gi]then
local cR=OF.util.local_from_global(gi)
if cR~=nil and not OF.gamemodes.left_the_round(cR)and not ax[gi]then
ax[gi]=true
caught=caught+1
end
end
end
if caught<=0 then return false end
local cm=gGlobalSyncTable.ofGmLimit or 0
if cm<=0 then return false end
OF.gamemodes.set_round_clock(cm+b_*caught)
return true
end
function mode.host_update()
OF.gm_prophunt_catch_minute()
OF.hunt.host_update()
end
function mode.scenery()
if OF.util.asks(OF.hunt,"grace_step")then OF.hunt.grace_step()end
end
function mode.on_timeout()
OF.hunt.on_timeout()
end
function mode.pin()
local at=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
local here=at==nil and OF.gamemodes.here_place(0)or nil
local cS=gNetworkPlayers[0]
local level=(at~=nil and at.level)or(here~=nil and here.level)
or(cS~=nil and cS.currLevelNum)or nil
local own=aG(level)
local text=bG(own or bF()or"")
OF.util.publish(ay,text)
OF.util.publish(aV,text==""and a2()or"")
end
function mode.cleanup()
OF.hunt.cleanup()
if OF.util.is_host()then
OF.util.publish(ay,nil)
OF.util.publish(aV,nil)
end
aN,az,ab=nil,nil,{}
bj,aW=nil,nil
if OF.util.asks(OF.possess,"set_round_layer")then
OF.possess.set_round_layer(nil)
end
if OF.util.asks(OF.markers,"set_hide_veto")then
OF.markers.set_hide_veto(nil)
end
J=0
P=0
end
OF.gm_prophunt_height_press=function(m,button)return av(m,button)end
OF.gm_prophunt_hold_height=function(bits)P=bits end
function mode.paint(b0)
return OF.hunt.side_colour(OF.gamemodes.role(b0))
end
function mode.terms()
local bT=OF.gamemodes.option_showing(mode.key,"caught")
if bT=="out"then
return OF.lang.t("every prop found, one prop left, or the clock")
end
if bT=="freeze"then
return OF.lang.t("every prop frozen at once, or the clock")
end
return OF.lang.t("every prop found, or furniture beats the clock")
end
function mode.controls_lines()
if not ak(0)then return{}end
local cN=aT(R_JPAD)and"L - another prop"
or"L or D-pad right - another prop"
return{
OF.lang.t(cN),
OF.lang.t("X raise, Y lower (up to a box high)"),
OF.lang.t("Stand still - a prop that moves is a player"),
}
end
function mode.hud()
if not OF.gamemodes.is_running()then return end
if OF.util.asks(OF.hunt,"hud")then OF.hunt.hud()end
local cn=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local left=OF.gm_prophunt_miss_left()
if left~=nil then
cn("held",OF.lang.t("Held"),{prio=80,tone="bad",
figure=tostring(math.floor(left*100)).."%"})
return
end
if OF.gamemodes.role(0)~=X then return end
local key=O(0)
if key~=nil then OF.util.legend(mode.controls_lines())end
if OF.hunt.head_start_left()>0 then return end
if cp(gMarioStates[0])then
cn("sliding",OF.lang.t("Sliding"),{prio=70,tone="warn",urgent=true})
end
end
mode.catch_point=OF.gm_prophunt_catch_point
function mode.cluster()
if OF.util.asks(OF.hunt,"cluster")then return OF.hunt.cluster()end
return nil
end
function mode.blind()
return OF.util.asks(OF.hunt,"blind")and OF.hunt.blind()==true
end
mode.headStart={role=aa,from=X,
left=function()return OF.hunt.head_start_left()end,
said="@ left before the search began - @ seeks instead.",
taken=function(cW)
if aj==nil then return end
local cO=gNetworkPlayers[cW]
if cO~=nil and type(cO.globalIndex)=="number"then aj[cO.globalIndex]=nil end
end}
function mode.pauseControls()
if OF.gamemodes.role(0)==X then
local list={{"move",OF.lang.t("Move")},{"L",OF.lang.t("Another prop")}}
if not aT(R_JPAD)then list[#list+1]={"leave",OF.lang.t("Another prop")}end
list[#list+1]={"sprint",OF.lang.t("Raise - up to a box high")}
list[#list+1]={"grenade",OF.lang.t("Lower")}
list[#list+1]={nil,OF.lang.t("Stand still - a prop that moves is a player")}
return list
end
return OF.pause.walking({attack=OF.lang.t("Punch a hider to catch them")})
end
mode.leadPin={keys={ay,aV}}
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
