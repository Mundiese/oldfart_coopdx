OF=OF or{}
local aa="playing"
local bk="out"
local ai="safe"
local aZ=400
local az="ofM_FloodAt"
local J="ofM_FloodLevel"
local O="ofM_FloodArea"
local bl="ofM_FloodSpots"
local bu=100
local cf=5
local c1=4
local cG=15
local a2=0x300
local c2=2
local bN=0
local aG=400
local cv={"floodStart","floodGoal"}
local N=nil
local under=0
local bn=false
local aj=0
local ci=false
local ab=nil
local ay=nil
local ak=nil
local mode={
key="flood",
contract={
syncKeys={"ofM_FloodArea","ofM_FloodAt","ofM_FloodLevel","ofM_FloodSpots","ofM_FloodMvAt"},
late="watch",
death="fake",
respawn="own",
leaves=function(_,_)
end,
endStats={"Time"},
controls={},
rules="The level floods from below - keep above it. The last one out of it, or the first to the goal, wins.",
},
resultsBy="survival",
room={rules={cannons=0}},
name="Flood",
blurb="the flood rises from where you stand and nothing swims in it - be the last one above it",
aims={[aa]="Climb above the rising flood - the last one above it, or the first to the goal, wins."},
how="Water, lava, cloud or gas - by the course or set below.\n"
.."It rises from where you stand - how high is set below.\n"
.."Lava burns, gas clings, cloud will not lift you.\n"
.."Nothing swims in it. Climb whatever is standing.\n"
.."The floor grips, the level is cleared, warp points are off.\n"
.."Bodies pass through each other - nobody can be a wall.\n"
.."Five seconds under it and you are out. Last one up wins.",
minPlayers=2,
pinsOnPlayers=false,
maps="surveyed",
surveyOut={{level=LEVEL_HMC,area=1},{level=LEVEL_THI,area=1}},
saysOut=true,
surveyKeys=cv,
hidesStars=true,
defaultLimit=180,
teams=false,
usesWater=true,
target={name="rise rate",
asks="Rise rate",
shownIf=function()return false end,
default=120,
min=20,max=200,step=20},
outWord="UNDER",
presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="volcano",name="Volcano",help="lava and a storm",
sets={kind="lava",storm="often"}},
{key="calm",name="Calm",help="water and no storm",
sets={kind="water",storm="never"}},
},
options={
{key="top",name="Water top",
help="whether the rise has a ceiling",
choices={
{key="never",name="never stops",
help="it keeps coming until there is one of you left"},
{key="goal",name="stops at the goal",
help="the flag on top stays dry; the clock settles it"},
}},
{key="lag",name="Water lag",
help="how far below its usual line the water follows",
choices={
{key="off",name="off",
help="the water rises on its usual line"},
{key="ten",name="10% lower",
help="the rise held a tenth lower at every point"},
{key="twenty",name="20% lower",
help="the rise held a fifth lower at every point"},
}},
{key="kind",name="Floods with",
help="what the rise is made of",
choices={
{key="course",name="the course's own",
help="lava, water, cloud or gas - whatever belongs in it"},
{key="lava",name="lava",
help="it burns while you are under it, in every room"},
{key="gas",name="toxic gas",
help="the game's own haze: it hurts while you are in it and clings"},
{key="water",name="water",
help="plain water everywhere; the climb without a bite"},
}},
{key="storm",name="Lightning",
help="whether a storm strikes everybody under the surface",
choices={
{key="never",name="off",
help="it comes up in silence"},
{key="sometimes",name="now and then",
help="every twenty seconds, and it finds all of you"},
{key="often",name="often",
help="every eight seconds; the water is not a place to wait"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
local function stays(list)
local out={}
for _,entry in ipairs(list)do
if not OF.gamemodes.stepped_out(entry.localIndex)then table.insert(out,entry)end
end
return out
end
local function dC()
local list={}
for _,entry in ipairs(stays(OF.gamemodes.with_role(aa)))do
table.insert(list,entry)
end
for _,entry in ipairs(OF.gamemodes.with_role(ai))do
table.insert(list,entry)
end
return list
end
local function climbing()
return stays(OF.gamemodes.with_role(aa))
end
local function c3()
return OF.gamemodes.with_role(ai)
end
local function bw()
return OF.gamemodes.role(0)==bk
end
local function bY()
return OF.gamemodes.role(0)==ai
end
mode.PUBLISH_EVERY=30
mode.FIRST_EVERY=mode.PUBLISH_EVERY
mode.LEAD=mode.PUBLISH_EVERY*3/2
mode.RESEED=2000
local follow={v=nil,p0=nil,p1=nil,at=0,shown=nil,shownAt=nil}
local function c4()
return get_global_timer~=nil and get_global_timer()or 0
end
local function bJ(at)
if type(at)~="number"then
follow.v,follow.shown=nil,nil
return nil
end
local now=c4()
local beat=mode.PUBLISH_EVERY
local function cH(p0,p1,v)
local u=math.min(math.max((now-follow.at)/beat,0),1)
return 0.5*(1-u)*(1-u)*p0+(0.5+u-u*u)*p1+0.5*u*u*v
end
if at~=follow.v then
local step=follow.v~=nil and(at-follow.v)or-1
if step>0 and step<=mode.RESEED then
local was=cH(follow.p0,follow.p1,follow.v)
follow.p0,follow.p1=2*was-follow.v,follow.v
else
follow.p0,follow.p1,follow.shown=at,at,nil
end
follow.v,follow.at=at,now
elseif now-follow.at>=beat then
local was=cH(follow.p0,follow.p1,at)
follow.p0,follow.p1,follow.at=2*was-at,at,now
end
local h=cH(follow.p0,follow.p1,at)
if follow.shown~=nil and now>=follow.shownAt and h<follow.shown then h=follow.shown end
local top=mode.ceiling_at~=nil and mode.ceiling_at()or nil
if top~=nil and h>top then h=math.max(top,math.min(at,h))end
follow.shown,follow.shownAt=h,now
return h
end
mode.followed=bJ
local function U()
if gGlobalSyncTable[J]~=gNetworkPlayers[0].currLevelNum then
return nil
end
if gGlobalSyncTable[O]~=gNetworkPlayers[0].currAreaIndex then
return nil
end
local at=gGlobalSyncTable[az]
if type(at)~="number"then return nil end
return bJ(at)
end
local cw=20
local bx=32767
local aD={}
local wrote={}
local function P()
local dY=gNetworkPlayers[0]
if dY==nil then return nil end
if type(dY.currLevelNum)~="number"then return nil end
if type(dY.currAreaIndex)~="number"then return nil end
return dY.currLevelNum,dY.currAreaIndex
end
local function aH(level,area)
local rooms=aD[level]
if rooms==nil then return nil end
return rooms[area]
end
local function aS(index)
local here=get_water_level(index)
if type(here)~="number"then return false end
if gLevelValues~=nil and here==gLevelValues.floorLowerLimit then
return false
end
return true
end
local function bO()
if not aS(0)then return false end
local eQ=gNetworkPlayers[0]
if eQ~=nil and eQ.currLevelNum==LEVEL_WDW then return false end
local m=gMarioStates[0]
if m~=nil and find_poison_gas_level~=nil and gLevelValues~=nil then
local aT=OF.modifiers
if aT~=nil then aT.gasHushed=true end
local ok,ep=pcall(find_poison_gas_level,m.pos.x,m.pos.z)
if aT~=nil then aT.gasHushed=false end
if ok and type(ep)=="number"
and ep>gLevelValues.floorLowerLimit then
return false
end
end
return true
end
local function av()
wrote={}
local level,area=P()
if level==nil then return end
local record=aH(level,area)
if record==nil then return end
for index,base in pairs(record)do
set_water_level(index,base,false)
end
aD[level][area]=nil
if next(aD[level])==nil then aD[level]=nil end
end
local function cI(at)
local level,area=P()
if level==nil then return end
local record=aH(level,area)
if record==nil then
if not bO()then return end
record={}
local found=false
for index=0,cw-1 do
if aS(index)then
record[index]=get_water_level(index)
found=true
end
end
if not found then return end
local rooms=aD[level]
if rooms==nil then
rooms={}
aD[level]=rooms
end
rooms[area]=record
end
local dn={}
for index,base in pairs(record)do
local wanted=at
if wanted>bx then wanted=bx end
if wanted<base then wanted=base end
wanted=math.floor(wanted)
if wanted>base then
local was=dn[wanted]
if was==nil or base<was then dn[wanted]=base end
end
set_water_level(index,wanted,false)
end
wrote=dn
end
OF.gamemodes.hook("flood",HOOK_ON_FIND_WATER_LEVEL,function(x,z,bo)
if type(bo)~="number"then return end
local dZ=math.floor(bo)
if dZ~=bo then return end
local base=wrote[dZ]
if base==nil then return end
if OF.util.asks(OF.warp,"land_height")then
return OF.warp.land_height(base)
end
return base
end)
local al=5
local ao=700
local cx=9.0
local bP={}
do
local ef={
{LEVEL_LLL,"lava"},{LEVEL_BITFS,"lava"},{LEVEL_BOWSER_2,"lava"},
{LEVEL_HMC,"gas"},
{LEVEL_RR,"cloud"},{LEVEL_TOTWC,"cloud"},
{LEVEL_WMOTR,"cloud"},{LEVEL_BITS,"cloud"},
{LEVEL_BOWSER_3,"cloud"},
}
for i=1,9 do
local one=ef[i]
if one~=nil and one[1]~=nil then bP[one[1]]=one[2]end
end
end
local function X()
local dp=OF.gamemodes.option_now("kind")
if dp~=nil and dp~="course"then return dp end
local eR=gNetworkPlayers[0]
return(eR~=nil and bP[eR.currLevelNum])or"water"
end
local b4={
water={model=E_MODEL_IDLE_WATER_WAVE,faces=false,state=0},
lava={model=E_MODEL_RED_FLAME,faces=true,state=1},
cloud={model=E_MODEL_MIST,faces=true,state=2},
gas={model=E_MODEL_SMOKE,faces=true,state=3},
}
local function bQ()
return b4[X()]or b4.water
end
local function cy()
return bQ().model
end
OF.gm_flood_model=cy
OF.gm_flood_kind=X
local b5={
water={r=40,g=95,b=190,a=105},
lava={r=200,g=70,b=20,a=120},
cloud={r=210,g=215,b=230,a=110},
gas={r=90,g=165,b=70,a=115},
}
local function bR()
if gLakituState==nil or gLakituState.pos==nil then return nil end
local y=gLakituState.pos.y
if type(y)~="number"then return nil end
return y
end
local function bK(channel)
local v=OF.util.optional("get_lighting_color_ambient",nil,channel)
if type(v)~="number"then return 1 end
if v<0 then return 0 end
if v>255 then return 1 end
return v/255
end
OF.gm_flood_tint=function()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local at=U()
if at==nil then return nil end
local eq=bR()
if eq==nil or eq>=at then return nil end
local look=b5[X()]or b5.water
return{
r=look.r*bK(0),
g=look.g*bK(1),
b=look.b*bK(2),
a=look.a,
}
end
local function c5()
local cj=OF.gm_flood_tint()
if cj==nil then return end
OF.util.rect(0,0,djui_hud_get_screen_width(),
djui_hud_get_screen_height(),cj.r,cj.g,cj.b,cj.a)
end
local cz={sometimes=20,often=8}
local cJ=4
local dS=8
local cA=45
local bp=8
local aw=nil
local aU=0
local function bS()
local every=cz[OF.gamemodes.option_now("storm")]
if every==nil then
aw=nil
return false
end
local now=OF.gamemodes.elapsed()
if type(now)~="number"or now<every then return false end
local dD=now//every
if aw==dD then return false end
if aw==nil and dD>1 then aw=dD return false end
aw=dD
return true
end
OF.gm_flood_storm_tick=bS
local function eg()
local at=U()
if at==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if m.pos.y+bu>=at then return end
local kind=X()
if kind=="cloud"then
under=under+cA
elseif kind=="lava"then
aj=0
elseif m.health>a2 then
m.hurtCounter=math.min(255,(m.hurtCounter or 0)
+(kind=="gas"and dS or cJ))
end
OF.gamemodes.round_sound(SOUND_GENERAL_VOLCANO_EXPLOSION)
end
local function cK()
if aU<=0 then return end
local at=U()
if at==nil then return end
local ck=0.3
local er=bR()
if er~=nil and er<at then ck=1.0 end
OF.util.rect(0,0,djui_hud_get_screen_width(),
djui_hud_get_screen_height(),255,255,255,
200*ck*(aU/bp))
end
local c6={}
local function aN(i)
return"flood"..i
end
local bT={"of_flood_plane","of_flood_plane_geo"}
pcall(function()OF.ball.resolve_at_load(bT)end)
local function bU(geo)return"actors/"..geo..".bin"end
local ae="floodplane"
local aO="floodplanelava"
local a3=false
local aP=nil
local function bD()
if a3 then return aP end
a3=true
for _,geo in ipairs(bT)do
if OF.util.optional("mod_file_exists",false,bU(geo))then
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then
aP=id
return aP
end
end
end
return nil
end
OF.gm_flood_plane=bD
OF.gm_flood_forget_plane=function()
a3=false
aP=nil
end
local PLATE_UV_VTX="of_flood_plane_Plane_mesh_layer_5_vtx_0"
local bZ=5
local b_=3
local aR=false
local ah=nil
local function dq()
if aR then return ah end
aR=true
local v=OF.util.optional("vtx_get_from_name",nil,PLATE_UV_VTX)
if v==nil then return nil end
local list={}
while v~=nil do
list[#list+1]={vtx=v,tu=v.tu,tv=v.tv}
v=OF.util.optional("vtx_get_next_vertex",nil,v)
end
ah=list
return ah
end
OF.gm_flood_forget_plane_uv=function()
aR=false
ah=nil
end
local aI=0
local function bq()
local list=dq()
if list==nil then return end
aI=aI+1
for i=1,#list do
local one=list[i]
one.vtx.tu=one.tu+aI*bZ
one.vtx.tv=one.tv+aI*b_
end
end
OF.gm_flood_scroll_plane=bq
local aV="floodplanegas"
local cD="of_gas_plane_geo"
local cL="of_gas_plane_Plane_mesh_layer_5_vtx_0"
local cl=2
local cm=1
local bL,a4=false,nil
local function b6()
if bL then return a4 end
bL=true
if OF.util.optional("mod_file_exists",false,bU(cD))then
local id=OF.util.optional("smlua_model_util_get_id",nil,cD)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then a4=id end
end
return a4
end
OF.gm_flood_gas_plane=b6
OF.gm_flood_forget_gas=function()bL,a4=false,nil end
local bz,bA=nil,0
local function c7()
if bz==nil then
bz={}
local v=OF.util.optional("vtx_get_from_name",nil,cL)
while v~=nil do
bz[#bz+1]={vtx=v,tu=v.tu,tv=v.tv}
v=OF.util.optional("vtx_get_next_vertex",nil,v)
end
end
bA=(bA+1)%8192
for i=1,#bz do
local one=bz[i]
one.vtx.tu=one.tu+bA*cl
one.vtx.tv=one.tv+bA*cm
end
end
local function b7(kind)
if kind=="lava"and OF.util.asks(OF.scaler,"lava_model")then
local lava=OF.scaler.lava_model()
if lava~=nil then return lava,aO,true end
end
if kind=="gas"then
local es=b6()
if es~=nil then return es,aV,false,true end
end
local plate=bD()
if plate~=nil then return plate,ae,false end
return nil
end
OF.gm_flood_plate_for=b7
OF.gamemodes.hook("flood",HOOK_ON_FIND_POISON_GAS_LEVEL,function(x,z,b8)
local _=x
_=z
if X()~="gas"then return nil end
local m=gMarioStates[0]
if m==nil or m.health==nil or m.health<=a2 then return nil end
if OF.gamemodes.role(0)~=aa then return nil end
local at=U()
if at==nil then return nil end
if type(b8)=="number"and b8>=at then return nil end
return at
end)
local function bV()
OF.gamemodes.hide_token(ae)
OF.gamemodes.hide_token(aO)
OF.gamemodes.hide_token(aV)
for i=1,al*al do
OF.gamemodes.hide_token(aN(i))
end
end
local bM=8
local br=0
local function cM(token,look)
if token==nil then return end
OF.util.optional("obj_scale",nil,token,cx)
if look.faces then OF.util.optional("obj_set_billboard",nil,token)end
if br==0 then
token.oAnimState=(token.oAnimState or 0)+1
end
end
local aA=0
local function cN(at)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if at>bx then at=bx end
br=(br+1)%bM
local look=bQ()
local plate,token,d_,eh=b7(X())
if plate~=nil then
if d_ then OF.scaler.lava_flow()elseif eh then c7()else bq()end
if token~=ae then OF.gamemodes.hide_token(ae)end
if token~=aO then OF.gamemodes.hide_token(aO)end
if token~=aV then OF.gamemodes.hide_token(aV)end
token=OF.gamemodes.show_token(token,plate,
{x=aA,y=at,z=aA})
if token~=nil then
token.oAnimState=look.state
end
if token~=nil and token.header~=nil and token.header.gfx~=nil then
token.header.gfx.skipInViewCheck=true
end
for i=1,al*al do
OF.gamemodes.hide_token(aN(i))
end
return
end
OF.gamemodes.hide_token(ae)
local dT=math.floor(m.pos.x/ao+0.5)*ao
local dU=math.floor(m.pos.z/ao+0.5)*ao
local model=look.model
local half=math.floor(al/2)
local i=0
local cO=c6
cO.y=at
for row=-half,half do
for col=-half,half do
i=i+1
cO.x=dT+col*ao
cO.z=dU+row*ao
cM(OF.gamemodes.show_token(aN(i),model,cO),look)
end
end
end
local cP=4
local am={}
local function bg(level,area)
local rooms=am[level]
if rooms==nil then return nil end
return rooms[area]
end
local function cd()
local level,area=P()
if level==nil then return end
local d0=bg(level,area)
if d0==nil then return end
for eD,id in pairs(d0)do
local d1=OF.util.optional("get_instant_warp",nil,eD)
if d1~=nil then d1.id=id end
end
am[level][area]=nil
if next(am[level])==nil then am[level]=nil end
end
local function cQ()
local level,area=P()
if level==nil then return end
if bg(level,area)~=nil then return end
local cn=nil
for d2=0,cP-1 do
local co=OF.util.optional("get_instant_warp",nil,d2)
if co~=nil and type(co.id)=="number"and co.id~=0 then
cn=cn or{}
cn[d2]=co.id
co.id=0
end
end
if cn==nil then return end
local rooms=am[level]
if rooms==nil then
rooms={}
am[level]=rooms
end
rooms[area]=cn
end
local a5=nil
local function bE(step)
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"set_round_level")then return false end
return OF.modifiers.set_round_level("floor",step)==true
end
local function b0()
if not OF.util.is_host()then return end
if not OF.util.asks(OF,"gm_line_grip_step")then return end
local step=OF.gm_line_grip_step()
if step==nil then return end
local was=OF.util.asks(OF.modifiers,"level")
and OF.modifiers.level("floor")or 0
if not bE(step)then return end
a5=was
end
local function bi()
if not OF.util.is_host()then return end
if a5==nil then return end
local was=a5
a5=nil
bE(was)
end
local ap=nil
local aB,aJ=nil,nil
local function b1()
if ap~=nil then return end
if not OF.util.asks(OF,"gm_line_walkable_terrain")then return end
local m=gMarioStates[0]
if m==nil or m.area==nil then return end
if type(m.area.terrainType)~="number"then return end
local level,area=P()
if level==nil then return end
local walkable=OF.gm_line_walkable_terrain(m.area.terrainType)
if walkable==nil then return end
ap=m.area.terrainType
aB,aJ=level,area
m.area.terrainType=walkable
end
local function bC()
if ap==nil then return end
local was=ap
local level,area=aB,aJ
ap,aB,aJ=nil,nil,nil
local m=gMarioStates[0]
if m==nil or m.area==nil then return end
local here,dr=P()
if here~=level or dr~=area then return end
m.area.terrainType=was
end
local cp={pickups=true,cannons=true}
local function bW()
local keys={}
for _,c8 in ipairs(OF.util.asks(OF.arena,"OPTIONS")
and OF.arena.OPTIONS or{})do
if not cp[c8.key]then table.insert(keys,c8.key)end
end
return keys
end
OF.gm_flood_sweep_keys=bW
local a6=false
local function aW()
if not OF.util.is_host()then return end
if not OF.util.asks(OF.arena,"arm")then return end
if gGlobalSyncTable.ofArenaClear==true then return end
OF.arena.arm(true,bW(),nil)
a6=true
end
local function bj()
if not OF.util.is_host()then return end
if not a6 then return end
a6=false
if OF.util.asks(OF.arena,"close")then OF.arena.close()end
end
local function ce()
cQ()
b1()
end
local function ax()
cd()
bC()
end
local a7="floodgoal"
local b9=300
function mode.goal_floor(at,place)
if at==nil or place==nil then return at end
local eE=gNetworkPlayers[0]
if eE==nil or eE.currLevelNum~=place.level or eE.currAreaIndex~=(place.area or 1)then return at end
local h=OF.util.optional("find_floor_height",nil,at.x,at.y+b9,at.z)
if type(h)=="number"and h>(tonumber(gLevelValues.floorLowerLimit)or-11000)+1 and math.abs(h-at.y)<=b9 then
at.y=h
end
return at
end
function mode.goal_of(place)
local c9=mode.spots_for(place)
if c9~=nil and c9.goal~=nil then
return mode.goal_floor({x=c9.goal.x,y=c9.goal.y,z=c9.goal.z},place)
end
local at=mode.goal_floor(OF.gamemodes.surveyed(place,"floodGoal",true),place)
if at==nil or place==nil then return at end
if place.level==LEVEL_WF and(place.area or 1)==1 then
local act=place.act
if act==nil then
local eS=OF.gamemodes.round_place()
act=eS~=nil and eS.act or nil
end
if act==nil then
local eT=gNetworkPlayers[0]
act=eT~=nil and eT.currActNum or nil
end
if OF.util.asks(OF.groups,"content_act")then
act=OF.groups.content_act(act,place.level)
end
if(tonumber(act)or 1)>=2 then
return mode.goal_floor(OF.gamemodes.surveyed(place,"floodGoalTower",true),place)or at
end
end
return at
end
local function aC()
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
if type(level)~="number"or type(area)~="number"then level,area=P()end
if level==nil then return nil end
local at=mode.goal_of({level=level,area=area})
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,level=level,area=area}
end
local function da()
local at=aC()
if at==nil then
OF.gamemodes.hide_token(a7)
return
end
OF.gamemodes.mark_flag(a7,at,nil,"neutral")
end
local function ca()
OF.gamemodes.hide_token(a7)
end
local cq=400
local ag=nil
local function b2(at)
local cr=math.floor(at/cq)
if ag~=nil and cr>ag then
OF.gamemodes.round_sound(SOUND_GENERAL_WATER_LEVEL_TRIG)
end
if ag==nil or cr>ag then ag=cr end
end
mode.MOVERS={list={},room=nil,released=false,GUARD=512,SETTLE=2.0}
local R=mode.MOVERS
local function db(v)
v=math.floor(tonumber(v)or 0)%65536
if v>=32768 then v=v-65536 end
return v
end
local cb={}
local function aQ(o,id)
local most=id_bhv_max_count or 0
if id>=0 and id<most then return id end
local dE=cb[id]
if dE~=nil then return dE or nil end
local has=OF.util.binding("obj_has_behavior_id")
local found=false
if has~=nil then
for v=0,most-1 do
local ok,yes=pcall(has,o,v)
if ok and yes~=nil and yes~=0 and yes~=false then found=v break end
end
end
cb[id]=found
return found or nil
end
mode.mover_vanilla_id=aQ
local function bh(o)
if o==nil or o.activeFlags==0 then return false end
if OF.util.asks(OF.ghostlook,"MARK")and o.oBehParams==OF.ghostlook.MARK then return false end
local tokens=OF.gamemodes.tokens
if type(tokens)=="table"then
for _,t in pairs(tokens)do if t==o then return false end end
end
local get=OF.util.binding("get_id_from_behavior")
if get==nil or o.behavior==nil then return false end
local ok,id=pcall(get,o.behavior)
if not ok or type(id)~="number"then return false end
return aQ(o,id)~=nil
end
R.FIELDS={
id_bhvTTC2DRotator={"oTTC2DRotatorRandomDirTimer","oTTC2DRotatorMinTimeUntilNextTurn",
"oTTC2DRotatorIncrement","oTTC2DRotatorTargetYaw","oTTC2DRotatorSpeed"},
id_bhvTTCCog={"oTTCCogSpeed","oTTCCogTargetVel","oTTCCogDir"},
id_bhvTTCElevator={"oTTCElevatorDir","oTTCElevatorMoveTime","oTTCElevatorPeakY"},
id_bhvTTCMovingBar={"oTTCMovingBarSpeed","oTTCMovingBarOffset","oTTCMovingBarStoppedTimer",
"oTTCMovingBarDelay","oTTCMovingBarStartOffset"},
id_bhvTTCPendulum={"oTTCPendulumAngle","oTTCPendulumDelay","oTTCPendulumAngleVel",
"oTTCPendulumAngleAccel","oTTCPendulumAccelDir","oTTCPendulumSoundTimer"},
id_bhvTTCPitBlock={"oTTCPitBlockDir","oTTCPitBlockWaitTime","oTTCPitBlockPeakY"},
id_bhvTTCRotatingSolid={"oTTCRotatingSolidVelY","oTTCRotatingSolidRotationDelay",
"oTTCRotatingSolidNumTurns","oTTCRotatingSolidNumSides","oTTCRotatingSolidSoundTimer",
"oTTCChangeDirTimer"},
id_bhvTTCSpinner={"oTTCSpinnerDir","oTTCChangeDirTimer"},
id_bhvTTCTreadmill={"oTTCTreadmillTimeUntilSwitch","oTTCTreadmillTargetSpeed","oTTCTreadmillSpeed"},
}
local cR={"oAngleVelPitch","oAngleVelYaw","oAngleVelRoll"}
local a8=nil
local function cS(v)
if a8==nil then
a8={}
for name,list in pairs(R.FIELDS)do
local id=_G[name]
if type(id)=="number"then a8[id]=list end
end
end
return v~=nil and a8[v]or nil
end
R.PHASE={
id_bhvBitfsSinkingPlatforms={{"oPlatformTimer",0x100}},
id_bhvBitfsSinkingCagePlatform={{"oPlatformTimer",0x100}},
id_bhvSquishablePlatform={{"oPlatformTimer",0x80}},
id_bhvLllWoodPiece={{"oLllWoodPieceOscillationTimer",0x400}},
id_bhvLllSinkingRectangularPlatform={{"oLllWoodPieceOscillationTimer",0x100}},
id_bhvLllSinkingSquarePlatforms={{"oLllWoodPieceOscillationTimer",0x100}},
id_bhvFerrisWheelAxle={{"oFaceAngleRoll",400,angle=true}},
id_bhvLllRotatingHexagonalPlatform={{"oMoveAngleYaw",0x100,angle=true}},
}
local bB=nil
local function dc(v)
if bB==nil then
bB={}
for name,list in pairs(R.PHASE)do
local id=_G[name]
if type(id)=="number"then bB[id]=list end
end
end
return v~=nil and bB[v]or nil
end
R.NO_HOME={
"id_bhvAnimatesOnFloorSwitchPress","id_bhvBlueCoinSwitch","id_bhvBowserSubDoor","id_bhvBowsersSub",
"id_bhvBreakableBox","id_bhvBulletBillCannon","id_bhvCapSwitch","id_bhvCapSwitchBase",
"id_bhvChainChompGate","id_bhvCoffinSpawner","id_bhvControllablePlatformSub","id_bhvDddWarp",
"id_bhvExitPodiumWarp","id_bhvFerrisWheelAxle","id_bhvFerrisWheelPlatform",
"id_bhvFloorSwitchAnimatesObject","id_bhvFloorSwitchGrills","id_bhvFloorSwitchHardcodedModel",
"id_bhvFloorSwitchHiddenObjects","id_bhvFloorTrapInCastle","id_bhvHiddenAt120Stars","id_bhvHiddenObject",
"id_bhvInSunkenShip","id_bhvInSunkenShip2","id_bhvKickableBoard","id_bhvLargeBomp","id_bhvLllDrawbridge",
"id_bhvLllHexagonalMesh","id_bhvLllMovingOctagonalMeshPlatform","id_bhvLllRotatingBlockWithFireBars",
"id_bhvLllRotatingHexagonalRing","id_bhvMerryGoRound","id_bhvMessagePanel","id_bhvMoatGrills",
"id_bhvOctagonalPlatformRotating","id_bhvOpenableCageDoor","id_bhvPillarBase","id_bhvPlatformOnTrack",
"id_bhvPurpleSwitchHiddenBoxes","id_bhvRockSolid","id_bhvSeesawPlatform","id_bhvSignOnWall",
"id_bhvSmallBomp","id_bhvSpindel","id_bhvSquarishPathParent","id_bhvSquishablePlatform",
"id_bhvSslMovingPyramidWall","id_bhvSwingPlatform","id_bhvTTC2DRotator","id_bhvTTCCog","id_bhvTTCPendulum",
"id_bhvTTCSpinner","id_bhvTTCTreadmill","id_bhvThiHugeIslandTop","id_bhvTower","id_bhvTowerDoor",
"id_bhvTrackBall","id_bhvTumblingBridgePlatform","id_bhvWarpPipe","id_bhvWaterLevelDiamond",
"id_bhvWaterLevelPillar","id_bhvWfBreakableWallLeft","id_bhvWfBreakableWallRight",
"id_bhvWfElevatorTowerPlatform","id_bhvWfRotatingWoodenPlatform","id_bhvWfSlidingPlatform",
"id_bhvWfSlidingTowerPlatform","id_bhvWfSolidTowerPlatform"
}
local a9=nil
function R.spawn_point(o,v)
if a9==nil then
a9={}
for _,name in ipairs(R.NO_HOME)do
local id=_G[name]
if type(id)=="number"then a9[id]=true end
end
end
local hx,hy,hz=tonumber(o.oHomeX),tonumber(o.oHomeY),tonumber(o.oHomeZ)
if(v==nil or not a9[v])and hx~=nil and hy~=nil and hz~=nil
and(hx~=0 or hy~=0 or hz~=0)then return hx,hy,hz end
return o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0
end
local function cE(o)
local t=tonumber(o.oTimer)or 0
local own={}
for _,f in ipairs(cR)do own[f]=o[f]or 0 end
local get=OF.util.binding("get_id_from_behavior")
local ok,id=false,nil
if get~=nil then ok,id=pcall(get,o.behavior)end
local v=ok and type(id)=="number"and aQ(o,id)or nil
local list=cS(v)
if list~=nil then
for _,f in ipairs(list)do
local et=o[f]
if type(et)=="number"then own[f]=et end
end
end
local x,y,z=R.spawn_point(o,v)
local e={
own=own,
o=o,
x=x,y=y,z=z,
pitch=db((o.oFaceAnglePitch or 0)-(o.oAngleVelPitch or 0)*t),
yaw=db((o.oFaceAngleYaw or 0)-(o.oAngleVelYaw or 0)*t),
roll=db((o.oFaceAngleRoll or 0)-(o.oAngleVelRoll or 0)*t),
move=db(o.oMoveAngleYaw or 0),
action=o.oAction or 0,sub=o.oSubAction or 0,
}
local phase=dc(v)
if phase~=nil then
for _,p in ipairs(phase)do
local cc=o[p[1]]
if type(cc)=="number"then
cc=cc-p[2]*t
if p.angle then cc=db(cc)end
if p[1]=="oFaceAngleRoll"then e.roll=cc
elseif p[1]=="oMoveAngleYaw"then e.move=cc
else own[p[1]]=cc end
end
end
end
return e
end
R.DERIVED={"id_bhvFerrisWheelPlatform"}
R.UNHELD={"id_bhvLllBowserPuzzlePiece"}
local aX=nil
local function dV(o)
if aX==nil then
aX={}
for _,list in ipairs({R.DERIVED,R.UNHELD})do
for _,name in ipairs(list)do
local id=_G[name]
if type(id)=="number"then aX[id]=true end
end
end
end
local get=OF.util.binding("get_id_from_behavior")
if get==nil or o.behavior==nil then return false end
local ok,id=pcall(get,o.behavior)
if not ok or type(id)~="number"then return false end
local v=aQ(o,id)
return v~=nil and aX[v]==true
end
R.born,R.birth={},{}
local function bF()
if next(R.born)==nil then return end
local eF=R.born
R.born={}
for o in pairs(eF)do
if o.activeFlags~=0 and bh(o)then R.birth[o]=cE(o)end
end
end
R.births_step=bF
if HOOK_ON_OBJECT_LOAD~=nil then
OF.gamemodes.hook(nil,HOOK_ON_OBJECT_LOAD,function(o)
if o==nil or OBJ_LIST_SURFACE==nil then return end
local list=OF.util.binding("get_object_list_from_behavior")
if list==nil or o.behavior==nil then return end
local ok,at=pcall(list,o.behavior)
R.birth[o]=nil
if ok and at==OBJ_LIST_SURFACE then R.born[o]=true end
end)
end
OF.gamemodes.hook(nil,HOOK_UPDATE,bF)
OF.gamemodes.hook(nil,HOOK_ON_LEVEL_INIT,function()R.born,R.birth={},{}end)
function R.area_timed(o)
local t=o~=nil and tonumber(o.areaTimerType)or nil
if t==nil or t==(AREA_TIMER_TYPE_NONE or 0)then return false end
return(tonumber(o.areaTimerDuration)or 0)>0
end
local function aK()
local first,after=OF.util.binding("obj_get_first"),OF.util.binding("obj_get_next")
if first==nil or after==nil or OBJ_LIST_SURFACE==nil then return end
local d3={}
for _,e in ipairs(R.list)do d3[e.o]=true end
local o,guard=first(OBJ_LIST_SURFACE),0
while o~=nil and guard<R.GUARD do
guard=guard+1
if not d3[o]and bh(o)and not dV(o)and not R.area_timed(o)then
R.list[#R.list+1]=R.birth[o]or cE(o)
end
o=after(o)
end
end
local function aE(e,start)
local o=e.o
if o==nil or o.activeFlags==0 or R.area_timed(o)then return end
o.oPosX,o.oPosY,o.oPosZ=e.x,e.y,e.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=e.pitch,e.yaw,e.roll
o.oMoveAngleYaw=e.move
o.oVelX,o.oVelY,o.oVelZ,o.oForwardVel=0,0,0,0
o.oAction,o.oSubAction,o.oTimer=e.action,e.sub,0
if e.own~=nil then
for f,v in pairs(e.own)do o[f]=v end
end
if start then
o.oPrevAction=e.action
OF.util.skip_interpolation(o)
end
end
function mode.clock_runs()
return R.released==true and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
mode.clockSpeed=TTC_SPEED_SLOW
function mode.movers_clear()
R.list,R.room,R.released={},nil,false
end
function mode.movers_step()
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
local eG=gNetworkPlayers[0]
if eG==nil or level~=eG.currLevelNum or area~=eG.currAreaIndex then return end
local room=tostring(level).."."..tostring(area)
if R.room~=room then mode.movers_clear();R.room=room end
local cg=OF.gamemodes.state()
if cg==OF.gamemodes.COUNTDOWN or cg==OF.gamemodes.LOBBY then
R.released=false
aK()
for _,e in ipairs(R.list)do aE(e,false)end
elseif cg==OF.gamemodes.ACTIVE and R.reset_step()then
return
elseif cg==OF.gamemodes.ACTIVE and not R.released then
aK()
local now=OF.util.asks(OF.gamemodes,"hazard_time")and OF.gamemodes.hazard_time()or nil
if now~=nil and now<R.SETTLE then
for _,e in ipairs(R.list)do aE(e,false)end
return
end
for _,e in ipairs(R.list)do aE(e,true)end
R.released=true
end
end
R.RESET_KEY="ofM_FloodMvAt"
R.RESET_LEAD=0.5
function R.round_now()
return OF.util.asks(OF.gamemodes,"hazard_time")and OF.gamemodes.hazard_time()or nil
end
function R.reset_step()
local at=tonumber(gGlobalSyncTable[R.RESET_KEY])
if at==nil or at<R.SETTLE or at==R.resetDone then return false end
local now=R.round_now()
if now==nil then return false end
aK()
if now<at then
R.released=false
for _,e in ipairs(R.list)do aE(e,false)end
return true
end
for _,e in ipairs(R.list)do aE(e,true)end
R.released,R.resetDone=true,at
return false
end
function mode.movers_reset()
local now=R.round_now()
if now==nil or not OF.util.is_host()then
aK()
for _,e in ipairs(R.list)do aE(e,true)end
R.released=true
return
end
OF.util.publish("ofM_FloodMvAt",math.max(now,R.SETTLE)+R.RESET_LEAD)
R.reset_step()
end
function mode.movers_probe()
local e=R.list[1]
if e==nil or e.o==nil then return"none"end
local o=e.o
return string.format("%.0f %.1f %.1f %.1f %.0f",#R.list,o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0,
o.oFaceAngleYaw or 0)
end
function mode.scenery()
local at=nil
if not OF.gamemodes.sceneryGone then at=U()end
if at==nil then
ag=nil
av()
bV()
ca()
ax()
return
end
cI(at)
cN(at)
da()
ce()
b2(at)
mode.movers_step()
end
OF.gamemodes.hook("flood",HOOK_ON_LEVEL_INIT,function()
av()
am={}
ap,aB,aJ=nil,nil,nil
mode.movers_clear()
end)
OF.gamemodes.hook("flood",HOOK_ON_EXIT,function()
av()
ax()
end)
OF.gm_flood_baselines=function(level,area)
if level==nil then level,area=P()end
if level==nil then return nil end
local record=aH(level,area)
if record==nil then return nil end
local copy={}
for index,base in pairs(record)do copy[index]=base end
return copy
end
OF.gm_flood_baseline=function(level,area,region)
if level==nil then level,area=P()end
if level==nil then return nil end
local record=aH(level,area)
if record==nil then return nil end
return record[region or 0]
end
function mode.setup(players,a_)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,aa)
end
if not OF.util.is_host()then return end
mode.clockAsked=a_~=nil and tonumber(a_.limit)~=nil
OF.util.report(OF.rules.lend("interactions","flood",
PLAYER_INTERACTIONS_NONE))
local a0=nil
for _,entry in ipairs(players)do
local m=gMarioStates[entry.localIndex]
if m~=nil and(a0==nil or m.pos.y<a0)then
a0=m.pos.y
end
end
if a0==nil then a0=0 end
N=a0-aG
mode.lagBaseAt=nil
ci=true
OF.util.publish(az,N)
mode.publishIn,mode.risenFrames=mode.FIRST_EVERY,0
mode.peakHere=nil
local named=a_~=nil and(a_.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
local asked=named and tonumber(a_.target)or nil
if asked~=nil and math.floor(asked)==mode.target.default then asked=nil end
ay=asked==nil or nil
ab=OF.util.clamp(math.floor(asked or mode.target.default),
mode.target.min,mode.target.max)
mode.practice_setup()
b0()
end
local dd=105
local function cT(floor,level,area)
level=level or gGlobalSyncTable[J]
area=area or gGlobalSyncTable[O]
if type(level)=="number"and type(area)=="number"then
local place={level=level,area=area}
local top=mode.goal_of(place)
local bottom=mode.spot(place,"floodStart")
if top~=nil and bottom~=nil and type(top.y)=="number"
and type(bottom.y)=="number"and top.y>bottom.y then
return top.y-bottom.y
end
end
if type(floor)~="number"then return nil end
local cU=OF.util.optional("find_ceil_height",nil,
aA,floor+1,aA)
if type(cU)~="number"then return nil end
local open=(gLevelValues~=nil and gLevelValues.cellHeightLimit)or 20000
if cU>=open then return nil end
if cU<=floor then return nil end
return cU-floor
end
local MAP={RUN=600,UP=250,WIND=1.6,CLIMB=2.5,GRACE=8,MARGIN=1.3}
mode.MAP=MAP
mode.CURVE={MARGIN=1.0,GAP=150,LAG=1.0,EASE=0.5,STEP=0.5,MOST=200}
mode.ROUTES={
[LEVEL_BBH]={[1]={path=9120,climb=3395,src="reach"}},
[LEVEL_BOB]={[1]={path=25928,climb=4503,src="route"}},
[LEVEL_BITDW]={[1]={path=20800,climb=5918,src="est"}},
[LEVEL_BITFS]={[1]={path=17600,climb=7167,src="est"}},
[LEVEL_BITS]={[1]={path=18200,climb=11259,src="est"}},
[LEVEL_HMC]={[1]={path=12500,climb=3225,src="est"}},
[LEVEL_CCM]={[1]={path=14341,climb=7504,src="route"},
[2]={path=76656,climb=12494,src="route"}},
[LEVEL_LLL]={[2]={path=10700,climb=3442,src="est"}},
[LEVEL_PSS]={[1]={path=59450,climb=10842,src="route"}},
[LEVEL_RR]={[1]={path=11200,climb=3481,src="est"}},
[LEVEL_SSL]={[2]={path=12600,climb=4815,src="est"}},
[LEVEL_SL]={[1]={path=9100,climb=3328,src="est"}},
[LEVEL_TTM]={[1]={path=15219,climb=7479,src="reach"}},
[LEVEL_TTC]={[1]={path=15000,climb=10833,src="est"}},
[LEVEL_THI]={[1]={path=11360,climb=5785,src="route"}},
[LEVEL_WDW]={[1]={path=8500,climb=3840,src="est"}},
[LEVEL_WF]={[1]={path=8840,climb=3342,src="route",
tower={path=10400,climb=5134,src="est"}}},
}
mode.ROUTES[LEVEL_BBH]=mode.ROUTES[LEVEL_BBH]or{}
mode.ROUTES[LEVEL_BBH][1]=mode.ROUTES[LEVEL_BBH][1]or{}
mode.ROUTES[LEVEL_BBH][1].routeTime=19.50
mode.ROUTES[LEVEL_BBH][1].start={x=639,y=-204,z=5775}
mode.ROUTES[LEVEL_BBH][1].goal={x=656,y=3277,z=221}
mode.ROUTES[LEVEL_BBH][1].curve={step=0.5,y={-453,-305,-204,-204,-204,-151,-9,0,0,0,14,
270,536,805,819,819,819,819,819,847,999,1034,1251,1651,1741,1741,1741,1821,1921,1922,
1922,1936,2043,2121,2424,2572,2740,2961,3112,3258,3277,3277}}
mode.ROUTES[LEVEL_CCM]=mode.ROUTES[LEVEL_CCM]or{}
mode.ROUTES[LEVEL_CCM][2]=mode.ROUTES[LEVEL_CCM][2]or{}
mode.ROUTES[LEVEL_CCM][2].routeTime=60.23
mode.ROUTES[LEVEL_CCM][2].start={x=-6497,y=-5836,z=-6916}
mode.ROUTES[LEVEL_CCM][2].goal={x=-5720,y=6656,z=-6143}
mode.ROUTES[LEVEL_CCM][2].curve={step=0.5,y={-6085,-5937,-5813,-5761,-5718,-5622,-5541,-5435,
-5295,-5153,-5015,-4902,-4762,-4713,-4621,-4478,-4395,-4269,-4226,-4175,-4091,-4066,-3948,
-3899,-3775,-3686,-3639,-3561,-3474,-3413,-3337,-3258,-3185,-3094,-2894,-2821,-2755,-2644,
-2601,-2496,-2431,-2326,-2164,-1785,-1501,-1188,-1086,-919,-849,-753,-638,-492,-392,-205,
-126,17,139,284,304,359,387,479,572,626,770,814,926,1096,1238,1371,1539,1702,1805,1939,
1988,2158,2235,2313,2431,2541,2651,2796,2863,2952,3088,3166,3271,3313,3498,3588,3686,
3762,3835,4067,4133,4162,4228,4269,4330,4372,4385,4406,4410,4452,4612,4766,4930,5042,
5235,5387,5531,5669,5808,5908,6051,6092,6205,6345,6472,6583,6678,6856,6867}}
mode.ROUTES[LEVEL_SSL]=mode.ROUTES[LEVEL_SSL]or{}
mode.ROUTES[LEVEL_SSL][2]=mode.ROUTES[LEVEL_SSL][2]or{}
mode.ROUTES[LEVEL_SSL][2].routeTime=34.53
mode.ROUTES[LEVEL_SSL][2].start={x=-331,y=0,z=3546}
mode.ROUTES[LEVEL_SSL][2].goal={x=500,y=4815,z=-500}
mode.ROUTES[LEVEL_SSL][2].curve={step=0.5,y={-249,-101,0,0,0,1,193,495,632,698,955,1003,
1077,1206,1279,1287,1521,1848,1874,1874,1874,1883,1917,1920,1920,1920,1920,1920,1920,
1920,1920,1920,1920,1920,1920,1920,1920,1941,2242,2462,2559,2560,2600,2950,3179,3200,
3200,3200,3200,3200,3200,3200,3200,3200,3200,3200,3323,3508,3541,3648,3766,3835,3840,
3840,3840,3856,4006,4200,4413,4441,4453,4453}}
mode.ROUTES[LEVEL_BOB]=mode.ROUTES[LEVEL_BOB]or{}
mode.ROUTES[LEVEL_BOB][1]=mode.ROUTES[LEVEL_BOB][1]or{}
mode.ROUTES[LEVEL_BOB][1].routeTime=39.77
mode.ROUTES[LEVEL_BOB][1].start={x=-6113,y=0,z=6879}
mode.ROUTES[LEVEL_BOB][1].goal={x=3101,y=4293,z=-4715}
mode.ROUTES[LEVEL_BOB][1].curve={step=0.5,y={-249,-101,0,0,15,45,83,199,270,318,431,618,
704,706,706,706,706,706,706,706,706,706,717,792,892,895,895,895,934,1108,1192,1333,
1474,1606,1727,1856,1957,1991,2011,2035,2058,2120,2138,2264,2321,2388,2446,2484,2529,
2544,2580,2591,2602,2633,2670,2738,2752,2795,2878,2915,2967,2984,3009,3017,3032,3067,
3135,3166,3193,3347,3471,3531,3617,3703,3717,3743,3775,3965,4272,4379,4443,4443}}
mode.ROUTES[LEVEL_SL]=mode.ROUTES[LEVEL_SL]or{}
mode.ROUTES[LEVEL_SL][1]=mode.ROUTES[LEVEL_SL][1]or{}
mode.ROUTES[LEVEL_SL][1].routeTime=12.97
mode.ROUTES[LEVEL_SL][1].start={x=3043,y=1024,z=4052}
mode.ROUTES[LEVEL_SL][1].goal={x=-397,y=4352,z=732}
mode.ROUTES[LEVEL_SL][1].curve={step=0.5,y={775,923,1024,1024,1024,1144,1375,1445,1736,1904,
2094,2108,2147,2271,2335,2486,2805,2959,3032,3104,3169,3283,3328,3329,3441,3540,3618,
3834,3872}}
mode.ROUTES[LEVEL_WDW]=mode.ROUTES[LEVEL_WDW]or{}
mode.ROUTES[LEVEL_WDW][1]=mode.ROUTES[LEVEL_WDW][1]or{}
mode.ROUTES[LEVEL_WDW][1].routeTime=22.03
mode.ROUTES[LEVEL_WDW][1].start={x=2187,y=0,z=3992}
mode.ROUTES[LEVEL_WDW][1].goal={x=-217,y=3840,z=65}
mode.ROUTES[LEVEL_WDW][1].curve={step=0.5,y={-249,-101,0,0,0,5,221,387,475,512,613,1000,
1149,1158,1249,1280,1280,1280,1280,1280,1296,1614,1870,2172,2279,2304,2313,2407,2432,
2432,2432,2526,2950,3078,3349,3577,3584,3584,3584,3600,3782,3840,3840,3840,3910,4064,4080}}
mode.ROUTES[LEVEL_TTC]=mode.ROUTES[LEVEL_TTC]or{}
mode.ROUTES[LEVEL_TTC][1]=mode.ROUTES[LEVEL_TTC][1]or{}
mode.ROUTES[LEVEL_TTC][1].routeTime=62.03
mode.ROUTES[LEVEL_TTC][1].start={x=423,y=-5211,z=1663}
mode.ROUTES[LEVEL_TTC][1].goal={x=33,y=6011,z=-1286}
mode.ROUTES[LEVEL_TTC][1].curve={step=0.5,y={-5460,-5312,-5211,-5098,-4840,-4822,-4802,-4529,
-4408,-4408,-4330,-4040,-3908,-3848,-3839,-3769,-3655,-3524,-3489,-3240,-2851,-2716,-2695,
-2692,-2685,-2556,-2487,-2487,-2478,-2241,-2088,-1998,-1863,-1646,-1608,-1478,-1453,-1453,
-1451,-1414,-1401,-1401,-1401,-1401,-1401,-1395,-1352,-1065,-920,-697,-611,-582,-475,-356,
-227,-52,-19,-19,30,250,287,370,772,1104,1190,1228,1228,1228,1228,1228,1332,1555,1638,
2022,2219,2259,2267,2267,2296,2583,2678,2746,2927,2939,2939,2939,2939,2939,2939,2939,
2939,2998,3257,3297,3399,3639,3772,3860,3860,3860,3860,3870,4001,4066,4096,4110,4124,
4150,4247,4356,4474,4517,4719,4895,5128,5270,5311,5347,5374,5377,5380,5449,5655,5807,
5963,6149,6159}}
mode.ROUTES[LEVEL_RR]=mode.ROUTES[LEVEL_RR]or{}
mode.ROUTES[LEVEL_RR][1]=mode.ROUTES[LEVEL_RR][1]or{}
mode.ROUTES[LEVEL_RR][1].routeTime=30.33
mode.ROUTES[LEVEL_RR][1].start={x=-1569,y=-4598,z=6576}
mode.ROUTES[LEVEL_RR][1].goal={x=-2994,y=1648,z=-56}
mode.ROUTES[LEVEL_RR][1].curve={step=0.5,y={-4847,-4699,-4598,-4598,-4580,-4568,-4568,-4564,
-4495,-4376,-4256,-4136,-4016,-3896,-3662,-3450,-3295,-3267,-3168,-3045,-2893,-2718,-2307,
-2240,-2183,-2066,-1946,-1831,-1783,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,
-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1782,-1699,-1265,-772,-281,
223,711,1177,1491,1581,1647,1648,1652,1742,1779}}
mode.ROUTES[LEVEL_BITDW]=mode.ROUTES[LEVEL_BITDW]or{}
mode.ROUTES[LEVEL_BITDW][1]=mode.ROUTES[LEVEL_BITDW][1]or{}
mode.ROUTES[LEVEL_BITDW][1].routeTime=35.37
mode.ROUTES[LEVEL_BITDW][1].start={x=-7482,y=-3153,z=3909}
mode.ROUTES[LEVEL_BITDW][1].goal={x=5811,y=2765,z=4}
mode.ROUTES[LEVEL_BITDW][1].curve={step=0.5,y={-3607,-3459,-3358,-3358,-3358,-3358,-3356,
-3232,-3153,-3153,-3153,-3153,-3153,-3055,-2756,-2423,-2202,-2010,-1963,-1802,-1618,-1581,
-1581,-1558,-1446,-1342,-1291,-1129,-953,-863,-712,-593,-351,-95,81,266,485,709,796,812,
812,812,812,812,812,812,812,812,812,812,812,812,859,986,994,994,994,994,1088,1345,
1375,1413,1667,1740,1740,1751,1877,1944,2117,2339,2449,2580,2746,2762}}
mode.ROUTES[LEVEL_BITFS]=mode.ROUTES[LEVEL_BITFS]or{}
mode.ROUTES[LEVEL_BITFS][1]=mode.ROUTES[LEVEL_BITFS][1]or{}
mode.ROUTES[LEVEL_BITFS][1].routeTime=53.27
mode.ROUTES[LEVEL_BITFS][1].start={x=-7514,y=-2764,z=5}
mode.ROUTES[LEVEL_BITFS][1].goal={x=4213,y=4403,z=102}
mode.ROUTES[LEVEL_BITFS][1].curve={step=0.5,y={-3320,-3172,-3071,-3071,-3071,-3071,-3071,
-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,-3071,
-3071,-3071,-3071,-3058,-2626,-2095,-2047,-2047,-1970,-1804,-1781,-1690,-1566,-1299,-1161,
-1118,-1079,-945,-795,-625,-286,148,306,307,307,307,307,307,341,407,409,409,409,409,
409,409,409,409,410,435,607,747,853,1073,1259,1341,1470,1762,2032,2177,2401,2698,2843,
2848,2848,2851,2935,3065,3238,3449,3482,3482,3482,3482,3482,3482,3482,3482,3482,3482,
3482,3482,3482,3482,3482,3604,4220,4403,4403,4403,4403,4403,4403,4403,4403,4403,4403}}
mode.ROUTES[LEVEL_BITS]=mode.ROUTES[LEVEL_BITS]or{}
mode.ROUTES[LEVEL_BITS][1]=mode.ROUTES[LEVEL_BITS][1]or{}
mode.ROUTES[LEVEL_BITS][1].routeTime=84.03
mode.ROUTES[LEVEL_BITS][1].start={x=-7020,y=-4812,z=10}
mode.ROUTES[LEVEL_BITS][1].goal={x=346,y=6447,z=-5316}
mode.ROUTES[LEVEL_BITS][1].curve={step=0.5,y={-5163,-5015,-4914,-4914,-4914,-4914,-4815,-4671,
-4391,-4232,-4097,-4095,-4095,-4095,-4095,-4095,-4091,-4085,-4049,-3685,-3028,-2388,-2071,
-2046,-1970,-1840,-1738,-1551,-1471,-1463,-1463,-1463,-1463,-1463,-1463,-1463,-1463,-1463,
-1463,-1460,-1425,-1314,-1000,-839,-468,-331,-251,-234,-234,-156,60,221,478,781,1089,
1285,1301,1303,1329,1422,1820,2036,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,
2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,
2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,2039,
2039,2039,2136,2465,2521,2572,2688,2808,2928,3047,3167,3287,3407,3527,3647,3737,3749,
3749,3749,3749,3749,3749,3749,3764,3799,3800,3823,3995,4087,4219,4386,4403,4403,4403,
4403,4403,4405,4454,4605,4819,5028,5164,5289,5470,5644,5811,5833,5833,5833,5833,5833,
5844,5989,6038,6038,6038,6038,6038,6038,6038,6038,6059,6220,6427,6502}}
mode.ROUTES[LEVEL_LLL]=mode.ROUTES[LEVEL_LLL]or{}
mode.ROUTES[LEVEL_LLL][2]=mode.ROUTES[LEVEL_LLL][2]or{}
mode.ROUTES[LEVEL_LLL][2].routeTime=24.93
mode.ROUTES[LEVEL_LLL][2].start={x=-1544,y=97,z=609}
mode.ROUTES[LEVEL_LLL][2].goal={x=2221,y=3539,z=-1433}
mode.ROUTES[LEVEL_LLL][2].curve={step=0.5,y={-221,-74,27,27,37,78,82,82,126,179,181,296,
383,492,688,762,871,1021,1029,1110,1247,1546,1613,1613,1613,1613,1615,1659,1742,1867,
1953,2034,2109,2242,2272,2382,2442,2461,2499,2510,2703,2863,2943,3215,3257,3311,3586,
3808,3814,3855,4008,4023,4023}}
mode.ROUTES[LEVEL_WF]=mode.ROUTES[LEVEL_WF]or{}
mode.ROUTES[LEVEL_WF][1]=mode.ROUTES[LEVEL_WF][1]or{}
mode.ROUTES[LEVEL_WF][1].tower=mode.ROUTES[LEVEL_WF][1].tower or{}
mode.ROUTES[LEVEL_WF][1].tower.routeTime=12.07
mode.ROUTES[LEVEL_WF][1].tower.start={x=3071,y=256,z=5103}
mode.ROUTES[LEVEL_WF][1].tower.goal={x=2303,y=3584,z=-2307}
mode.ROUTES[LEVEL_WF][1].tower.curve={step=0.5,y={7,155,256,334,505,574,929,1079,1281,1508,
1745,2001,2222,2404,2462,2541,2560,2565,2804,3069,3237,3387,3517,3549,3549,3572,3584}}
mode.ROUTES[LEVEL_PSS]=mode.ROUTES[LEVEL_PSS]or{}
mode.ROUTES[LEVEL_PSS][1]=mode.ROUTES[LEVEL_PSS][1]or{}
mode.ROUTES[LEVEL_PSS][1].routeTime=47.13
mode.ROUTES[LEVEL_PSS][1].start={x=-6381,y=-4587,z=4986}
mode.ROUTES[LEVEL_PSS][1].goal={x=4629,y=6144,z=-5637}
mode.ROUTES[LEVEL_PSS][1].curve={step=0.5,y={-4836,-4688,-4576,-4540,-4525,-4425,-4384,-4284,
-4245,-4145,-4104,-3998,-3970,-3857,-3754,-3686,-3545,-3472,-3324,-3230,-3062,-2912,-2771,
-2698,-2579,-2431,-2364,-2223,-2136,-2020,-1955,-1848,-1805,-1570,-1464,-1360,-1232,-1180,
-1031,-971,-944,-879,-759,-716,-617,-480,-443,-321,-217,-159,-10,38,157,288,390,615,877,
1125,1298,1542,1856,2069,2382,2603,2772,2786,2800,2872,2953,3059,3175,3266,3453,3529,
3676,3769,3886,3956,4079,4125,4286,4368,4475,4618,4694,4894,5052,5214,5393,5509,5711,
5869,6012,6106,6144,6144,6144}}
mode.ROUTES[LEVEL_TTM]=mode.ROUTES[LEVEL_TTM]or{}
mode.ROUTES[LEVEL_TTM][1]=mode.ROUTES[LEVEL_TTM][1]or{}
mode.ROUTES[LEVEL_TTM][1].routeTime=41.53
mode.ROUTES[LEVEL_TTM][1].start={x=53,y=-4332,z=5752}
mode.ROUTES[LEVEL_TTM][1].goal={x=1083,y=2309,z=277}
mode.ROUTES[LEVEL_TTM][1].curve={step=0.5,y={-4637,-4490,-4388,-4388,-4388,-4361,-4254,-4217,
-4144,-4132,-3957,-3600,-2988,-2333,-2170,-2169,-2169,-2169,-2169,-2118,-2083,-2063,-2047,
-2047,-2037,-1924,-1860,-1628,-1549,-1548,-1548,-1548,-1548,-1548,-1548,-1548,-1548,-1529,
-1395,-1309,-1271,-1232,-1203,-1151,-1084,-1060,-958,-838,-747,-549,-390,-224,-122,11,24,
24,24,24,24,24,24,68,178,262,313,313,313,313,313,314,376,550,625,715,776,799,851,
956,1041,1219,1558,1719,1897,2114,2449,2494}}
function mode.route_row(level,area,top)
local rows=mode.ROUTES[level]
local row=rows~=nil and rows[area]or nil
if row~=nil and row.tower~=nil and top~=nil then
local de=OF.gamemodes.surveyed({level=level,area=area},"floodGoal")
if de~=nil and type(top.y)=="number"and top.y>de.y then return row.tower end
end
return row
end
function mode.clean_time(level,area,top,bottom)
local hosted=mode.host_time(level,area)
if hosted~=nil then return hosted,"host"end
local cs=mode.route_time(level,area)
if cs~=nil then return cs,"recorded"end
local row=mode.route_row(level,area,top)
local dt=row~=nil and tonumber(row.routeTime)or nil
if dt~=nil and dt>0 then return dt,"recorded"end
if row~=nil and row.path~=nil and row.climb~=nil then
return row.path/MAP.RUN+row.climb/MAP.UP,row.src
end
if top==nil or bottom==nil then return nil end
local dy=math.max(0,top.y-bottom.y)
local flat=math.sqrt((top.x-bottom.x)^2+(top.z-bottom.z)^2)
return(flat*MAP.WIND+dy*MAP.CLIMB)/MAP.RUN,"line"
end
function mode.map_rate(level,area)
local place={level=level,area=area}
local top=mode.goal_of(place)
local bottom=mode.spot(place,"floodStart")
if top==nil or bottom==nil or type(top.y)~="number"or type(bottom.y)~="number"
or top.y<=bottom.y then
return nil
end
local dy=top.y-bottom.y
local clean=mode.clean_time(level,area,top,bottom)
local seconds=clean*MAP.MARGIN+MAP.GRACE
local dF=mode.curve_for(level,area)
if dF~=nil then seconds=mode.curve_span(dF)end
local rate=math.floor((dy+aG)/seconds+0.5)
return math.max(mode.target.min,math.min(mode.target.max,rate)),seconds
end
function mode.clock_for(route)
if route==nil then return 180 end
return math.floor(OF.util.clamp(route*1.3,120,240)+0.5)
end
function mode.room_clock(level,area)
local base=mode.clock_for(mode.host_time(level,area)or mode.route_time(level,area))
local _,seconds=mode.map_rate(level,area)
if seconds==nil then return base end
return math.max(base,math.min(300,math.floor(seconds+40+0.5)))
end
function mode.route_time(level,area)
if not OF.util.asks(OF.venues,"at")then return nil end
local key=OF.venues.at(level,area)
local layout=key~=nil and OF.venues.LAYOUTS~=nil and OF.venues.LAYOUTS[key]or nil
if layout==nil then return nil end
local du=tonumber(layout.routeTime or(layout.survey~=nil and layout.survey.routeTime))
if du==nil or du<=0 then return nil end
return du
end
local function ct(floor,asked,level,area)
level=level or gGlobalSyncTable[J]
area=area or gGlobalSyncTable[O]
if type(level)=="number"and type(area)=="number"then
local df=mode.map_rate(level,area)
if df~=nil then return df end
end
local climb=cT(floor,level,area)
if climb==nil then return asked end
local step=mode.target.step
local want=math.floor(climb/dd/step+0.5)*step
if want<=asked then return asked end
if want>mode.target.max then return mode.target.max end
return want
end
function mode.pin()
if not(OF.util.is_host()or OF.util.publishHeld~=nil)then return end
ak=nil
local aq=nil
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.participants()))do
local m=gMarioStates[entry.localIndex]
if m~=nil and(aq==nil or m.pos.y<aq)then
aq=m.pos.y
end
end
local me=gMarioStates[0]
if aq==nil and me~=nil and me.pos~=nil then aq=me.pos.y end
if aq~=nil then
N=aq-aG
mode.lagBaseAt=nil
OF.util.publish(az,N)
mode.publishIn,mode.risenFrames=mode.FIRST_EVERY,0
end
local level,area=gNetworkPlayers[0].currLevelNum,gNetworkPlayers[0].currAreaIndex
OF.util.publish(J,level)
OF.util.publish(O,area)
if OF.util.is_host()and mode.publish_spots~=nil then
mode.publish_spots(OF.util.stored(mode.PRACTICE.SPOTS_KEY,"")or"")
end
if not OF.util.is_host()and OF.gamemodes.option_is("top","goal")then
local at=mode.goal_of({level=level,area=area})
ak=at~=nil and at.y or nil
end
if mode.practice_here()then
OF.gamemodes.set_round_clock(0)
if aq~=nil then
N=aq-mode.PRACTICE.BELOW
OF.util.publish(az,N)
end
elseif not mode.clockAsked then
OF.gamemodes.set_round_clock(mode.room_clock(level,area))
end
if ay then
local dg=mode.map_rate(level,area)
if dg~=nil then
ab=dg
else
ab=OF.util.clamp(math.floor(ct(aq,mode.target.default,level,area)+0.5),
mode.target.min,mode.target.max)
end
end
aW()
end
mode.leadPin={
keys=function()return{az,J,O,"ofGmLimit"}end,
give=function()
return{paced=ay and 1 or nil,rate=ab,asked=mode.clockAsked and 1 or nil,
practice=mode.practice_round()and 1 or nil,times=mode.practice_packed()}
end,
given=function(c)
ay,ab=c.paced~=nil or nil,tonumber(c.rate)or ab
mode.clockAsked=c.asked~=nil
mode.practice_given(c.practice~=nil,c.times)
end,
facts=function()
local eH={water=N,rate=ab,ceil=ak}
ak=nil
return eH
end,
take=function(f)
N=tonumber(f.water)or N
mode.lagBaseAt=nil
ab=tonumber(f.rate)or ab
ak=tonumber(f.ceil)
mode.publishIn,mode.risenFrames=mode.FIRST_EVERY,0
aW()
end,
}
function mode.side_place(side)
if side~=nil then return nil end
local level,area=P()
if level==nil then return nil end
local at=mode.spot({level=level,area=area},"floodStart")
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,level=level,area=area}
end
local ad=nil
function mode.death_place()
local level=gGlobalSyncTable[J]
local area=gGlobalSyncTable[O]
if type(level)~="number"or type(area)~="number"then return nil end
local at=mode.spot({level=level,area=area},"floodStart")
if at~=nil then
return{x=at.x,y=at.y,z=at.z,level=level,area=area}
end
if ad~=nil and ad.level==level
and ad.area==area then
return{x=ad.x,y=ad.y,z=ad.z,
level=level,area=area}
end
return nil
end
function mode.late_join(ei)
return aa
end
local function bX()
if not OF.gamemodes.option_is("top","goal")then return nil end
if ak~=nil and OF.gamemodes.room_by_lead()then return ak end
local level=gGlobalSyncTable[J]
local area=gGlobalSyncTable[O]
if type(level)~="number"or type(area)~="number"then return nil end
local at=mode.goal_of({level=level,area=area})
return at~=nil and at.y or nil
end
mode.ceiling_at=bX
mode.LAG={off=0,ten=0.10,twenty=0.20}
function mode.lag_share()
for key,share in pairs(mode.LAG)do
if share>0 and OF.gamemodes.option_is("lag",key)then return share end
end
return 0
end
function mode.lagged(h)
if type(h)~="number"or mode.lagBaseAt==nil then return h end
local share=mode.lag_share()
if share<=0 or h<=mode.lagBaseAt then return h end
return mode.lagBaseAt+(h-mode.lagBaseAt)*(1-share)
end
function mode.lag_base(v)
if v~=nil then mode.lagBaseAt=v end
return mode.lagBaseAt
end
function mode.lag_forget()mode.lagBaseAt=nil end
function mode.water_at()
return N
end
function mode.water_step(w,t,rate)
local aF,past=nil,true
if ay then aF,past=mode.planned_water(t)end
if aF~=nil and not past then
if aF>w then w=aF end
else
w=w+rate/30
if aF~=nil and aF>w then w=aF end
end
return w
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not ci then return end
local rate=ab or mode.target.default
local ba=mode.practice_round()
local now=OF.gamemodes.since_start()
if mode.lagBaseAt==nil then mode.lagBaseAt=N end
if ba then
if mode.PRACTICE.parked==nil then mode.PRACTICE.parked=N end
N=mode.test_water()or mode.PRACTICE.parked
else
N=mode.water_step(N,now,rate)
end
local top=bX()
if top~=nil and N>top then N=top end
mode.risenFrames=(mode.risenFrames or 0)+1
mode.publishIn=(mode.publishIn or 0)-1
if mode.publishIn<=0 then
mode.publishIn=mode.risenFrames<mode.PUBLISH_EVERY
and mode.FIRST_EVERY or mode.PUBLISH_EVERY
local bb
if ba then
bb=mode.test_water(mode.LEAD)or N
else
bb=N
for i=1,mode.LEAD do bb=mode.water_step(bb,now+i/30,rate)end
end
if top~=nil and bb>top then bb=top end
local line=math.max(bb,N)
if not ba then line=mode.lagged(line)end
OF.util.publish(az,line)
end
if ba then return end
local left=dC()
local here=#OF.gamemodes.still_here()
if here>(mode.peakHere or 0)then mode.peakHere=here end
if here<=1 and(mode.peakHere or 0)<=1 then return end
if#left==1 and aC()~=nil
and OF.gamemodes.role(left[1].localIndex)~=ai then
return
end
if#left<=1 then
if#left==1 then
local one=left[1]
OF.gamemodes.finish(
OF.gamemodes.role(one.localIndex)==ai
and"@ won at the goal."or"@ won.",
one.np.name,one.np.name)
else
OF.gamemodes.finish("The water took everybody.")
end
return
end
if#climbing()==0 then
local names={}
for _,entry in ipairs(c3())do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
if#names>0 then
OF.gamemodes.finish(#names==1 and"1 player won at the goal."or"@ players won at the goal.",{names=names},
tostring(#names))
end
end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if mode.practice_round()then
mode.practice_update()
return
end
if aU>0 then aU=aU-1 end
if bS()then
aU=bp
if not bw()and not bY()then eg()end
end
if bw()then return end
if bY()then return end
local goal=aC()
if goal~=nil and OF.gamemodes.in_place_room(goal)then
local reach=OF.gamemodes.distance_to_place(goal)
if reach~=nil and reach<=aZ then
OF.gamemodes.set_role(0,ai)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.util.publish_row(0,"ofScore",1)
OF.gamemodes.cue("good",nil,"flsafe")
under=0
bn=false
return
end
end
local at=U()
local kind
if at==nil then
local eI=gNetworkPlayers[0]
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
if eI==nil or type(level)~="number"or level~=eI.currLevelNum or area==eI.currAreaIndex
or gMarioStates[0].pos==nil then
under=0
return
end
at=gMarioStates[0].pos.y+bu+1
kind="water"
else
kind=X()
end
if gMarioStates[0].pos.y+bu<at then
if not bn then OF.gamemodes.cue("hazard",nil,"flunder")end
bn=true
under=under+1
if kind=="lava"then
local m=gMarioStates[0]
aj=aj-1
if aj<=0 then
aj=cG
if m.health>a2 then
m.hurtCounter=math.min(255,
(m.hurtCounter or 0)+c1)
end
end
end
elseif kind=="gas"then
under=under-c2
if under<0 then under=0 end
else
under=0
aj=0
end
if gMarioStates[0].pos.y+bu>=at then bn=false end
if under>0 then
OF.gamemodes.tick_down(math.ceil((cf*30-under)/30))
end
if under>=cf*30 then
under=0
bn=false
OF.gamemodes.set_role(0,bk)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
end
function mode.on_timeout()
local left=dC()
if#left==0 then
OF.gamemodes.finish("The water took everybody.")
else
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#left==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#left))
end
end
function mode.terms()
return OF.lang.t("the last one above the water")
end
function mode.on_start()
under=0
aj=0
aw=nil
aU=0
ad=nil
local me=gMarioStates[0]
local level,area=P()
if me~=nil and me.pos~=nil and level~=nil then
ad={x=me.pos.x,y=me.pos.y,z=me.pos.z,
level=level,area=area}
end
mode.practice_go()
end
function mode.out_cause()
return OF.lang.fill("Too long under the @",OF.lang.t(X()))
end
mode.UP_SAID={}
function mode.standing(bd)
local role=OF.gamemodes.role(bd)
if role==bk then return"OUT"end
if role==ai then return"SAFE"end
if role~=aa then return nil end
local eJ=gNetworkPlayers[bd]
local m=gMarioStates[bd]
local at=bJ(gGlobalSyncTable[az])
if eJ==nil or m==nil or m.pos==nil then return nil end
if type(at)~="number"then return nil end
if gGlobalSyncTable[J]~=eJ.currLevelNum then return nil end
if gGlobalSyncTable[O]~=eJ.currAreaIndex then return nil end
local over=math.floor((m.pos.y-at)/100)
if over<0 then over=0 end
local cV=mode.UP_SAID[over]
if cV==nil then
cV=OF.lang.fill("@ up",tostring(over))
if over<1000 then mode.UP_SAID[over]=cV end
end
return cV
end
function mode.before_mario_update(m)
if mode.practice_round()then mode.practice_frame(m)end
if bw()then
OF.gamemodes.set_ghost(true)
return
end
if X()~="cloud"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if m==nil or m.pos==nil or m.vel==nil then return end
local at=U()
if at==nil then return end
if m.pos.y+bu>=at then return end
if m.vel.y>bN then m.vel.y=bN end
end
function mode.cleanup()
if OF.util.is_host()then
OF.util.publish(az,nil)
OF.util.publish(J,nil)
OF.util.publish(O,nil)
end
av()
bV()
ca()
ax()
bi()
bj()
N=nil
mode.lagBaseAt=nil
ci=false
follow.v,follow.slope,follow.at=nil,0,0
mode.publishIn,mode.risenFrames=nil,nil
mode.peakHere=nil
under=0
aj=0
ab=nil
ay=nil
mode.practice_cleanup()
ak=nil
aw=nil
aU=0
end
function mode.hud()
c5()
cK()
mode.practice_hud()
local goal=aC()
if goal~=nil and OF.gamemodes.in_place_room(goal)then
local dv=OF.util.gold()
OF.util.zone_ring(goal,aZ,40,4,
dv.r,dv.g,dv.b,200)
end
local dG=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if bY()then
dG("safe",OF.lang.t("Safe"),{prio=50,tone="good"})
return
end
if bw()then
OF.gamemodes.out_banner("Under")
return
end
local at=U()
if at==nil then
OF.gamemodes.away_banner("The flood is somewhere else")
return
end
if under>0 then
dG("under",OF.lang.t("Under"),{prio=85,tone="bad",urgent=true,
figure=math.max(0,math.ceil((cf*30-under)/30))})
end
end
function OF.gm_flood_look_line()
local eu=OF.gamemodes.current()
if eu==nil or eu.key~="flood"or OF.gamemodes.state()==OF.gamemodes.OFF then return nil end
local ej=gNetworkPlayers[0]
local token=OF.gamemodes.tokens[ae]or OF.gamemodes.tokens[aN(1)]
local flags=token~=nil and token.activeFlags or-1
local drawn=token~=nil and token.header~=nil and token.header.gfx~=nil
and((token.header.gfx.node.flags or 0)&(GRAPH_RENDER_ACTIVE or 1))~=0
return string.format("flood at %s (level %s/%s, mine %s/%s), hears %s, plate %s flags %.0f drawn %s, y %.0f",
tostring(gGlobalSyncTable[az]),tostring(gGlobalSyncTable[J]),
tostring(gGlobalSyncTable[O]),tostring(ej and ej.currLevelNum),tostring(ej and ej.currAreaIndex),
tostring(OF.gamemodes.hears_round()),token~=nil and"yes"or"no",flags,tostring(drawn),
math.floor(gMarioStates[0].pos.y or 0))
end
mode.PRACTICE={
KEY="set_offlood",
TIMES_KEY="set_offloodTimes",
CURVE_KEY="set_offloodCurve",
SPOTS_KEY="set_offloodSpots",
RUNS_KEY="set_offloodRuns",
LOOK_KEY="set_offloodLook",
DIR="flood-runs/",
BELOW=30000,
MOST_FRAMES=30*60*10,
KEPT=50,
JUMP=1500,
BUTTONS={
{id="start",button=A_BUTTON or 0x8000,key="L+A",text="Record start (the clock from here)"},
{id="reset",button=B_BUTTON or 0x4000,key="L+B",text="Back to the start (recording dropped)"},
{id="stop",button=Z_TRIG or 0x2000,key="L+Z",text="Record end (kept, not a best)"},
{id="test",button=X_BUTTON or 0x0040,key="L+X",text="Test: the water on the best curve"},
{id="setstart",button=L_CBUTTONS or 0x0002,key="L+C<",text="Set the start here",late=true},
{id="setgoal",button=R_CBUTTONS or 0x0001,key="L+C>",text="Set the goal here",late=true},
{id="noclip",button=Y_BUTTON or 0x0080,key="L+Y",text="Noclip on or off (a run with it is not counted)"},
},
HOLD=L_TRIG or 0x0020,
round=false,
leadRound=false,
heldTimes=nil,
state="idle",
noclip=false,
rec=nil,
last=nil,
parked=nil,
test=nil,
cache={},
}
local T=mode.PRACTICE
local aL={
[LEVEL_BBH]="BBH",[LEVEL_CCM]="CCM",[LEVEL_CASTLE]="CASTLE",[LEVEL_HMC]="HMC",
[LEVEL_SSL]="SSL",[LEVEL_BOB]="BOB",[LEVEL_SL]="SL",[LEVEL_WDW]="WDW",[LEVEL_JRB]="JRB",
[LEVEL_THI]="THI",[LEVEL_TTC]="TTC",[LEVEL_RR]="RR",[LEVEL_CASTLE_GROUNDS]="CASTLE_GROUNDS",
[LEVEL_BITDW]="BITDW",[LEVEL_VCUTM]="VCUTM",[LEVEL_BITFS]="BITFS",[LEVEL_SA]="SA",
[LEVEL_BITS]="BITS",[LEVEL_LLL]="LLL",[LEVEL_DDD]="DDD",[LEVEL_WF]="WF",
[LEVEL_CASTLE_COURTYARD]="CASTLE_COURTYARD",[LEVEL_PSS]="PSS",[LEVEL_COTMC]="COTMC",
[LEVEL_TOTWC]="TOTWC",[LEVEL_BOWSER_1]="BOWSER_1",[LEVEL_WMOTR]="WMOTR",
[LEVEL_BOWSER_2]="BOWSER_2",[LEVEL_BOWSER_3]="BOWSER_3",[LEVEL_TTM]="TTM",
}
local function host()return OF.util.is_host()end
function mode.act_class(level,area,act)
if level==LEVEL_WF and(area or 1)==1 then
if act==nil then
local eU=OF.gamemodes.round_place()
act=eU~=nil and eU.act or nil
end
if act==nil then
local eV=gNetworkPlayers[0]
act=eV~=nil and eV.currActNum or nil
end
return(tonumber(act)or 1)>=2 and 2 or 1
end
return nil
end
local cu={}
function mode.room_key(level,area,act)
if type(level)~="number"then return nil end
area=area or 1
local class=mode.act_class(level,area,act)
local a1=cu[level]
if a1==nil then
a1={}
cu[level]=a1
end
local d4=area*4+(class or 0)
local key=a1[d4]
if key==nil then
if class~=nil then key=string.format("%.0f.%.0f.%.0f",level,area,class)
else key=string.format("%.0f.%.0f",level,area)end
a1[d4]=key
end
return key
end
function mode.room_of_key(key)
local l,a,c=string.match(tostring(key or""),"^(%d+)%.(%d+)%.?(%d*)$")
if l==nil then return nil end
return tonumber(l),tonumber(a),tonumber(c)
end
function mode.room_said(key)
local l,a,c=mode.room_of_key(key)
if l==nil then return tostring(key)end
local name=OF.util.level_name(l,a)or OF.lang.t("this course")
local dw=OF.lang.fill("@, area @",name,tostring(a))
if c~=nil then dw=dw.." "..OF.lang.t(c>=2 and"(act 2 on)"or"(act 1)")end
return dw
end
function mode.room_slug(key)
local l,a,c=mode.room_of_key(key)
local word=string.lower(aL[l or-1]or("level"..tostring(l)))
word=string.gsub(word,"[^%w]","")
return word.."-"..tostring(a)..(c~=nil and("-act"..tostring(c))or"")
end
function mode.practice_on()
if not host()then return false end
if T.on==nil then
local d5=tostring(OF.util.stored(T.KEY,"false"))
T.on=d5=="true"or d5=="1"
end
return T.on==true
end
function mode.set_practice(on)
if not host()then return false,"Only the host can do that."end
T.on=on==true
OF.util.store_bool(T.KEY,T.on)
return true
end
local function cB(text)
local out={}
for piece in string.gmatch(tostring(text or""),"[^;]+")do
local key,d6,file=string.match(piece,"^([%d%.]+)=([%d%.]+)@?(.*)$")
if key~=nil and tonumber(d6)~=nil then
out[key]={seconds=tonumber(d6),file=file~=""and file or nil}
end
end
return out
end
function mode.practice_packed()
if not host()then return nil end
return OF.util.stored(T.TIMES_KEY,"")or""
end
function mode.practice_times()
local text
if host()then text=mode.practice_packed()else text=T.heldTimes end
local c=T.cache
if c.timesText~=text then c.timesText,c.times=text,cB(text)end
return c.times
end
local function bG(t)
local keys={}
for key in pairs(t)do keys[#keys+1]=key end
table.sort(keys)
local parts={}
for _,key in ipairs(keys)do
local e=t[key]
parts[#parts+1]=string.format("%s=%.2f",key,e.seconds)..(e.file~=nil and("@"..e.file)or"")
end
return OF.util.store(T.TIMES_KEY,table.concat(parts,";"))
end
function mode.host_time(level,area,act)
local key=mode.room_key(level,area,act)
local e=key~=nil and mode.practice_times()[key]or nil
return e~=nil and e.seconds or nil
end
function mode.build_curve(ys)
if type(ys)~="table"or#ys<2 then return nil end
local C=mode.CURVE
local n=#ys
local w=math.max(1,math.floor(C.EASE*30+0.5))
local low,q=math.huge,{}
for i=n,1,-1 do
if ys[i]<low then low=ys[i]end
q[i]=low
end
local v,eW={},q[1]-(aG-C.GAP)
for i=1,2*w do v[i]=eW end
for i=1,n do v[2*w+i]=q[i]end
for i=1,2*w-2 do v[2*w+n+i]=q[n]end
local function dH(src)
local out,dh={},0
for i=1,#src do
dh=dh+src[i]
if i>w then dh=dh-src[i-w]end
out[i]=dh/math.min(i,w)
end
return out
end
local e=dH(dH(v))
local dA=#e-2*w
local seconds=(dA-1)/30
local step=C.STEP
while seconds/step+1>C.MOST do step=step+C.STEP end
local m=math.floor(seconds/step+0.5)+1
local y,keep={},-math.huge
for k=1,m do
local frame=math.min(dA,math.floor((k-1)*step*30+0.5)+1)
if k==m then frame=dA end
local h=math.floor(e[2*w+frame]+0.5)
if h<keep then h=keep end
keep=h
y[k]=h
end
return{step=step,y=y}
end
function mode.curve_seconds(c)
return(#c.y-1)*c.step
end
function mode.curve_span(c)
return mode.curve_seconds(c)*mode.CURVE.MARGIN+mode.CURVE.LAG
end
local function bH(y,i,h)
if i<=1 or i>=#y then return 0 end
local a,b=(y[i]-y[i-1])/h,(y[i+1]-y[i])/h
if a<=0 or b<=0 then return 0 end
return 2*a*b/(a+b)
end
function mode.curve_at(c,s)
local y=c.y
if s<=0 then return y[1],false end
local h=c.step
local f=s/h+1
local i=math.floor(f)
if i>=#y then return y[#y],s>mode.curve_seconds(c)end
local t=f-i
local t2=t*t
local t3=t2*t
return(2*t3-3*t2+1)*y[i]+(t3-2*t2+t)*h*bH(y,i,h)
+(3*t2-2*t3)*y[i+1]+(t3-t2)*h*bH(y,i+1,h),false
end
function mode.curve_water(c,t)
local C=mode.CURVE
local h,past=mode.curve_at(c,(t or 0)/C.MARGIN-C.LAG)
return h-C.GAP,past
end
function mode.encode_curve(c)
local d={}
for k=2,#c.y do d[#d+1]=tostring(c.y[k]-c.y[k-1])end
return string.format("p|%g|%.0f|",c.step,c.y[1])..table.concat(d,",")
end
function mode.decode_curve(text)
local step,first,rest=string.match(tostring(text or""),"^p|([%d%.]+)|(%-?%d+)|([%d,]*)$")
if step==nil or tonumber(step)==nil or tonumber(step)<=0 then return nil end
local y={tonumber(first)}
for piece in string.gmatch(rest,"%d+")do y[#y+1]=y[#y]+tonumber(piece)end
if#y<2 then return nil end
return{step=tonumber(step),y=y}
end
function mode.curve_for(level,area,act)
local key=mode.room_key(level,area,act)
if key==nil then return nil end
if host()then
local text=OF.util.stored(T.CURVE_KEY..key,"")or""
if text~=""then
local c=T.cache
c.curves=c.curves or{}
local kept=c.curves[key]
if kept==nil or kept.text~=text then
kept={text=text,curve=mode.decode_curve(text)}
c.curves[key]=kept
end
if kept.curve~=nil then return kept.curve end
end
end
local row=mode.route_row_of(level,area,act)
local baked=row~=nil and row.curve or nil
if type(baked)=="table"and type(baked.y)=="table"and#baked.y>=2 and tonumber(baked.step)~=nil then
return baked
end
return nil
end
function mode.planned_water(t)
if T.roundCurve==nil then
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
if type(level)~="number"or type(area)~="number"then return nil end
T.roundCurve=mode.curve_for(level,area)or false
end
if T.roundCurve==false then return nil end
return mode.curve_water(T.roundCurve,t)
end
local function aM(text)
local out={}
for piece in string.gmatch(tostring(text or""),"[^;]+")do
local key,a,b=string.match(piece,"^([%d%.]+)|([^|]*)|([^|]*)$")
if key~=nil then
local function ev(t)
local x,y,z=string.match(t,"^(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+)$")
if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z)}
end
out[key]={start=ev(a),goal=ev(b)}
end
end
return out
end
local function cW()
if host()then return OF.util.stored(T.SPOTS_KEY,"")or""end
local d7=gGlobalSyncTable[bl]
return type(d7)=="string"and d7 or""
end
function mode.spots_all()
local text=cW()
local c=T.cache
if c.spotsText~=text then c.spotsText,c.spots=text,aM(text)end
return c.spots
end
function mode.route_row_of(level,area,act)
local rows=mode.ROUTES[level]
local row=rows~=nil and rows[area or 1]or nil
if row~=nil and mode.act_class(level,area or 1,act)==2 then row=row.tower end
return row
end
function mode.spots_for(place)
if type(place)~="table"or type(place.level)~="number"then return nil end
local key=mode.room_key(place.level,place.area or 1,place.act)
local di=key~=nil and mode.spots_all()[key]or nil
local row=mode.route_row_of(place.level,place.area or 1,place.act)
if row==nil or(row.start==nil and row.goal==nil)then return di end
return{start=(di~=nil and di.start)or row.start,goal=(di~=nil and di.goal)or row.goal}
end
function mode.spot(place,key)
local d8=mode.spots_for(place)
if d8~=nil then
local at
if key=="floodStart"then at=d8.start else at=d8.goal end
if at~=nil then return{x=at.x,y=at.y,z=at.z}end
end
return OF.gamemodes.surveyed(place,key)
end
function mode.round_spots_text(text)
local rp=OF.gamemodes.round_place()
if rp==nil then
local d9=OF.gamemodes.lobbyState~=nil and OF.gamemodes.lobbyState.held or nil
rp=d9~=nil and d9.place or nil
end
local level,area,act=nil,nil,nil
if rp~=nil and type(rp.level)=="number"then
level,area,act=rp.level,rp.area or 1,rp.act
else
level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
end
if type(level)~="number"then return""end
local key=mode.room_key(level,area or 1,act)
for piece in string.gmatch(tostring(text or""),"[^;]+")do
if key~=nil and string.sub(piece,1,#key+1)==key.."|"then return piece end
end
return""
end
function mode.publish_spots(text)
local one=mode.round_spots_text(text)
OF.util.publish(bl,one~=""and one or nil)
end
local function cC(all)
local keys={}
for key in pairs(all)do keys[#keys+1]=key end
table.sort(keys)
local parts={}
local function ew(p)
if p==nil then return""end
return string.format("%.0f,%.0f,%.0f",math.floor(p.x+0.5),math.floor(p.y+0.5),math.floor(p.z+0.5))
end
for _,key in ipairs(keys)do
local e=all[key]
if e.start~=nil or e.goal~=nil then parts[#parts+1]=key.."|"..ew(e.start).."|"..ew(e.goal)end
end
local text=table.concat(parts,";")
OF.util.store(T.SPOTS_KEY,text)
local ex=OF.gamemodes.current()
if ex~=nil and ex.key==mode.key and OF.gamemodes.state()~=OF.gamemodes.OFF then
mode.publish_spots(text)
end
return text
end
function mode.set_spot(which)
if not host()then return false,"Only the host can do that."end
local np,m=gNetworkPlayers[0],gMarioStates[0]
if np==nil or m==nil or m.pos==nil then return false end
local place={level=np.currLevelNum,area=np.currAreaIndex}
if OF.gamemodes.surveyed(place,"floodStart")==nil and mode.route_row_of(place.level,place.area)==nil then
return false,"This is not a Flood room."
end
local key=mode.room_key(np.currLevelNum,np.currAreaIndex,np.currActNum)
local all={}
for k,e in pairs(aM(OF.util.stored(T.SPOTS_KEY,"")or""))do all[k]=e end
local e=all[key]or{}
e[which]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
all[key]=e
cC(all)
if which=="start"then mode.set_look(key,m)end
T.roundCurve=nil
return true,key
end
function mode.view_yaw()
local L=gLakituState
if L==nil or L.pos==nil or L.focus==nil then return nil end
local dx,dz=L.focus.x-L.pos.x,L.focus.z-L.pos.z
if dx*dx+dz*dz<1 then return nil end
return atan2s(dz,dx)%0x10000
end
local function bI(text)
local out={}
for key,face,eK in string.gmatch(tostring(text or""),"([%d%.]+)=(%-?%d+),(%-?%d+)")do
out[key]={face=tonumber(face),view=tonumber(eK)}
end
return out
end
function mode.look_for(key)
if key==nil or not host()then return nil end
return bI(OF.util.stored(T.LOOK_KEY,"")or"")[key]
end
function mode.set_look(key,m)
if not host()or key==nil or m==nil or m.faceAngle==nil then return false end
local face=math.floor(m.faceAngle.y or 0)%0x10000
local eM=mode.view_yaw()or face
local all=bI(OF.util.stored(T.LOOK_KEY,"")or"")
all[key]={face=face,view=math.floor(eM)}
local keys={}
for k in pairs(all)do keys[#keys+1]=k end
table.sort(keys)
local parts={}
for _,k in ipairs(keys)do
parts[#parts+1]=string.format("%s=%.0f,%.0f",k,all[k].face,all[k].view)
end
OF.util.store(T.LOOK_KEY,table.concat(parts,";"))
return true
end
function mode.practice_round()
return host()and T.round==true
end
function mode.practice_here()
if host()then return T.round==true end
return T.leadRound==true
end
function mode.alone_ok()return mode.practice_on()end
function mode.endless()return mode.practice_round()end
function mode.practice_noclip()
return T.noclip==true and T.test==nil and mode.practice_round()
end
mode.cheatsGiven={noclip=function()return mode.practice_noclip()and 1 or nil end}
mode.cheatsOwn={noclip=true}
function mode.practice_toggle_noclip()
if not mode.practice_round()then return false end
if T.test~=nil then
OF.notify.show(OF.lang.t("No noclip in a test run."),"warn",3)
return false
end
T.noclip=not T.noclip
OF.notify.show(OF.lang.t(T.noclip and"Noclip on (this run is not counted)."or"Noclip off."),"info",3)
return true
end
function mode.practice_given(dB,dI)
T.leadRound=dB==true
T.heldTimes=type(dI)=="string"and dI or nil
end
function mode.practice_setup()
T.round=mode.practice_on()
T.roundCurve,T.parked,T.test,T.rec,T.state=nil,nil,nil,nil,"idle"
T.noclip=false
mode.publish_spots(OF.util.stored(T.SPOTS_KEY,"")or"")
OF.util.publish("ofM_FloodMvAt",nil)
end
function mode.practice_cleanup()
if T.test~=nil then mode.test_end(nil)end
T.round,T.leadRound,T.heldTimes=false,false,nil
T.roundCurve,T.parked,T.test,T.rec,T.state=nil,nil,nil,nil,"idle"
T.noclip=false
if host()then OF.util.publish(bl,nil);OF.util.publish("ofM_FloodMvAt",nil)end
mode.movers_clear()
end
local function bs()
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
if type(level)~="number"or type(area)~="number"then level,area=P()end
if level==nil then return nil end
return mode.room_key(level,area)
end
local function dW()
local dX=gNetworkPlayers[0]
return{key=bs(),level=dX and dX.currLevelNum,area=dX and dX.currAreaIndex,
act=dX and dX.currActNum,frames=0,clean=true,why=nil,
x={},y={},z={},act_={},btn={},sx={},sy={},yaw={},anim={},af={}}
end
function mode.record_start()
if not mode.practice_round()then return false end
if T.test~=nil then mode.test_end(nil)end
T.rec=dW()
T.state="recording"
return true
end
function mode.practice_go()
if mode.practice_round()then mode.record_start()end
end
function mode.practice_reset()
if not mode.practice_round()then return false end
if T.test~=nil then mode.test_end(nil)end
T.rec,T.state=nil,"ready"
local m=gMarioStates[0]
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
local at=mode.spot({level=level,area=area},"floodStart")
if at~=nil and m~=nil and OF.util.asks(OF.doorways,"put_at")then
OF.doorways.put_at(m,at.x,at.y,at.z)
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.forwardVel=0
local look=type(level)=="number"and mode.look_for(mode.room_key(level,area))or nil
if look~=nil and m.faceAngle~=nil then
m.faceAngle.y=look.face
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=look.face end
end
if OF.util.asks(OF.util,"camera_behind_soon")then
OF.util.camera_behind_soon(look~=nil and look.view or nil)
end
end
mode.movers_reset()
return true
end
local function dj(m)
local r=T.rec
if r==nil or m==nil or m.pos==nil then return end
local n=r.frames+1
if n>T.MOST_FRAMES then
r.clean,r.why=false,"too long"
mode.record_end("stopped")
return
end
if n>1 then
local dx,dy,dz=m.pos.x-r.x[n-1],m.pos.y-r.y[n-1],m.pos.z-r.z[n-1]
if dx*dx+dy*dy+dz*dz>T.JUMP*T.JUMP then r.clean,r.why=false,"a warp or a fall"end
end
if(m.health or 0x880)<0x100 then r.clean,r.why=false,"a death"end
if mode.practice_noclip()then r.clean,r.why=false,"noclip"end
local eN=gNetworkPlayers[0]
if eN~=nil and(eN.currLevelNum~=r.level or eN.currAreaIndex~=r.area)then
r.clean,r.why=false,"left the room"
end
local c=m.controller
local ey=m.marioObj~=nil and m.marioObj.header.gfx or nil
local cX=ey~=nil and ey.animInfo or nil
r.frames=n
r.x[n],r.y[n],r.z[n]=m.pos.x,m.pos.y,m.pos.z
r.act_[n]=m.action or 0
r.btn[n]=c~=nil and(c.buttonDown or 0)or 0
r.sx[n],r.sy[n]=c~=nil and(c.stickX or 0)or 0,c~=nil and(c.stickY or 0)or 0
r.yaw[n]=m.faceAngle~=nil and m.faceAngle.y or 0
r.anim[n]=cX~=nil and(cX.animID or 0)or 0
r.af[n]=cX~=nil and(cX.animFrame or 0)or 0
end
function mode.practice_frame(m)
if m==nil or m.controller==nil or(m.playerIndex or 0)~=0 then return end
local c=m.controller
local eO,pressed=c.buttonDown or 0,c.buttonPressed or 0
if OF.util.has_flag(eO,T.HOLD)and not OF.util.menu_has_screen()then
for _,b in ipairs(T.BUTTONS)do
if OF.util.has_flag(pressed,b.button)then mode.practice_press(b.id)end
OF.input.take(m,b.button,b.late==true)
end
elseif T.state=="ready"then
local moved=math.abs(c.stickX or 0)>8 or math.abs(c.stickY or 0)>8
or((pressed or 0)&~(T.HOLD))~=0
if moved then mode.record_start()end
end
if T.state=="recording"then dj(m)end
if T.test~=nil then mode.test_frame(m)end
end
function mode.practice_press(id)
if id=="start"then return mode.record_start()end
if id=="reset"then return mode.practice_reset()end
if id=="stop"then
if T.state=="recording"then return mode.record_end("stopped")end
if T.test~=nil then return mode.test_end(nil)end
return false
end
if id=="test"then return mode.test_start()end
if id=="noclip"then return mode.practice_toggle_noclip()end
if id=="setstart"or id=="setgoal"then
local ok,key=mode.set_spot(id=="setstart"and"start"or"goal")
if ok then
OF.notify.show(OF.lang.fill(id=="setstart"and"Start set for @."or"Goal set for @.",
mode.room_said(key)),"info",4)
elseif type(key)=="string"then
OF.notify.show(OF.lang.t(key),"warn",4)
end
return ok
end
return false
end
function mode.practice_update()
local goal=aC()
if goal==nil or not OF.gamemodes.in_place_room(goal)then return end
local reach=OF.gamemodes.distance_to_place(goal)
local there=reach~=nil and reach<=aZ
if T.test~=nil then
mode.test_check(there)
return
end
if there and T.state=="recording"then mode.record_end("goal")end
end
function mode.run_text(r,number,eX)
local ek=gNetworkPlayers[0]
local level,area=r.level or(ek and ek.currLevelNum),r.area or(ek and ek.currAreaIndex)
local place={level=level,area=area}
local start=mode.spot(place,"floodStart")
local goal=mode.goal_of(place)
local function ez(p)
if p==nil then return"-"end
return string.format("%.0f %.0f %.0f",p.x,p.y,p.z)
end
local out={
"# Oldfart Flood practice run",
"form offlood1",
"run "..tostring(number),
"room "..tostring(OF.util.level_name(level,area)or"?"),
string.format("level %.0f area %.0f act %.0f",level or 0,area or 0,r.act or 0),
"key "..tostring(r.key),
"start "..ez(start),
"goal "..ez(goal),
"ended "..tostring(eX),
"clean "..(r.clean and"yes"or("no ("..tostring(r.why)..")")),
"frames "..tostring(r.frames),
string.format("seconds %.2f",r.frames/30),
"columns frame x y z action buttons stickX stickY yaw anim animFrame",
}
for i=1,r.frames do
out[#out+1]=string.format("%.0f %.1f %.1f %.1f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",i-1,r.x[i],r.y[i],r.z[i],
math.floor(r.act_[i]),math.floor(r.btn[i]),math.floor(r.sx[i]),math.floor(r.sy[i]),
math.floor(r.yaw[i]),math.floor(r.anim[i]),math.floor(r.af[i]))
end
return table.concat(out,"\n").."\n"
end
function mode.write_file(path,text,b3)
local fs=OF.store.fs~=nil and OF.store.fs(true)or nil
if fs==nil then return nil end
local ok=pcall(function()
if b3~=nil and b3>0 then
local eP="%-"..tostring(b3).."%.txt$"
for i=(tonumber(fs.numFiles)or 0)-1,0,-1 do
local name=fs:get_filename(i)
if type(name)=="string"and string.sub(name,1,#T.DIR)==T.DIR and string.find(name,eP)then
fs:delete_file(name)
end
end
end
local file=fs:get_file(path)
if file==nil then file=fs:create_file(path,true)end
file:set_text_mode(true)
file:rewind()
local size=tonumber(file.size)or 0
if size>0 then file:erase(size)end
file:rewind()
if file:write_string(text)~=true then error("write")end
end)
if ok and OF.fsb~=nil then OF.fsb.mark("flood",true)end
T.lastWrite=ok and path or nil
return ok and path or nil
end
mode.WHERE="inside sav/oldfart.modfs (a zip) in the game's user folder: %APPDATA%\\sm64coopdx on Windows, "
.."~/.local/share/sm64coopdx on Linux, ~/Library/Application Support/sm64coopdx on macOS"
function mode.record_end(dJ)
local r=T.rec
if r==nil then return false end
T.rec=nil
if r.frames<2 then
T.state="idle"
return false
end
local runs=(tonumber(OF.util.stored(T.RUNS_KEY,"0"))or 0)+1
OF.util.store(T.RUNS_KEY,tostring(runs))
local path=T.DIR..mode.room_slug(r.key).."-"..tostring(runs)..".txt"
local written=mode.write_file(path,mode.run_text(r,runs,dJ),runs-T.KEPT)
local seconds=r.frames/30
local result={key=r.key,seconds=seconds,clean=r.clean,why=r.why,how=dJ,file=written}
if dJ=="goal"and r.clean then
local dK=mode.practice_times()
local was=dK[r.key]
local copy={}
for k,e in pairs(dK)do copy[k]=e end
result.was=was~=nil and was.seconds or nil
if was==nil or seconds<was.seconds then
copy[r.key]={seconds=seconds,file=written}
bG(copy)
local dL=mode.build_curve(r.y)
if dL~=nil then OF.util.store(T.CURVE_KEY..r.key,mode.encode_curve(dL))end
result.improved=true
T.best=T.best or{}
T.best[r.key]=r
end
end
T.last=result
T.state=(dJ=="goal"and r.clean)and"saved"or(r.clean and"stopped"or"void")
mode.say_run(result)
return true
end
function mode.say_run(aY)
local name=mode.room_said(aY.key)
local line
if aY.how=="goal"and aY.clean then
line=OF.lang.fill("Flood practice: @ in @ s.",name,string.format("%.2f",aY.seconds))
if aY.improved and aY.was~=nil then
line=line.." "..OF.lang.fill("New best (was @ s).",string.format("%.2f",aY.was))
elseif aY.improved then
line=line.." "..OF.lang.t("First time for this room - kept.")
else
line=line.." "..OF.lang.fill("Best stays @ s.",string.format("%.2f",aY.was or 0))
end
elseif not aY.clean then
line=OF.lang.fill("Flood practice: @ - not counted (@).",name,OF.lang.t(tostring(aY.why)))
else
line=OF.lang.fill("Flood practice: @ - stopped at @ s.",name,string.format("%.2f",aY.seconds))
end
OF.util.chat(line)
if aY.file~=nil then
OF.util.chat(OF.lang.fill("Run file: @, @.",aY.file,mode.WHERE))
end
end
function mode.best_run(key)
if T.best~=nil and T.best[key]~=nil then return T.best[key]end
local e=mode.practice_times()[key]
if e==nil or e.file==nil then return nil end
local eY=OF.store.fs~=nil and OF.store.fs(false)or nil
if eY==nil then return nil end
local ok,text=pcall(function()
local f=eY:get_file(e.file)
if f==nil then return nil end
f:set_text_mode(true)
f:rewind()
return f:read_string()
end)
if not ok or type(text)~="string"then return nil end
local r={frames=0,x={},y={},z={},yaw={},anim={},af={}}
for line in string.gmatch(text,"[^\n]+")do
local f={}
for w in string.gmatch(line,"%S+")do f[#f+1]=w end
if#f==11 and tonumber(f[1])~=nil then
local n=r.frames+1
r.frames=n
r.x[n],r.y[n],r.z[n]=tonumber(f[2]),tonumber(f[3]),tonumber(f[4])
r.yaw[n],r.anim[n],r.af[n]=tonumber(f[9]),tonumber(f[10]),tonumber(f[11])
end
end
if r.frames==0 then return nil end
T.best=T.best or{}
T.best[key]=r
return r
end
mode.GHOST_KEY="offlood"
function mode.test_start()
if not mode.practice_round()then return false end
local key=bs()
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
local dM=type(level)=="number"and mode.curve_for(level,area)or nil
if dM==nil then
OF.notify.show(OF.lang.t("No best run of this room yet: record one to the goal first."),"warn",5)
return false
end
T.rec=nil
T.noclip=false
mode.practice_reset()
T.state="test"
T.test={key=key,curve=dM,frames=0,under=0,closest=math.huge,
ghost=mode.best_run(key),base=T.parked or N}
return true
end
function mode.test_water(el)
local t=T.test
if t==nil then return nil end
local want=mode.curve_water(t.curve,(t.frames+(el or 0))/30)
return math.max(t.base or want,want)
end
function mode.test_frame(m)
local t=T.test
t.frames=t.frames+1
local water=U()or mode.test_water()
local gap=m.pos.y-water
if gap<t.closest then t.closest=gap end
if m.pos.y+bu<water then t.under=t.under+1 else t.under=0 end
local g=t.ghost
if g~=nil and OF.util.asks(OF.ghostlook,"show")then
local i=math.min(g.frames,t.frames)
local me=gNetworkPlayers[0]
OF.ghostlook.show(mode.GHOST_KEY,me~=nil and me.globalIndex or 0,E_MODEL_MARIO,g.x[i],g.y[i],g.z[i],
0,g.yaw[i]or 0,0,g.anim[i],g.af[i])
end
end
function mode.test_check(there)
local t=T.test
if t==nil then return end
if there then
local m=gMarioStates[0]
mode.test_end("goal",m.pos.y-(U()or mode.test_water()or m.pos.y))
elseif t.under>=cf*30 then
mode.test_end("drowned")
end
end
function mode.test_end(ea,dm)
local t=T.test
T.test=nil
T.state="idle"
if OF.util.asks(OF.ghostlook,"remove")then OF.ghostlook.remove(mode.GHOST_KEY)end
if t==nil or ea==nil then return true end
local eb=string.format("%.2f",t.frames/30)
local cF=string.format("%.0f",t.closest==math.huge and 0 or t.closest)
local line
if ea=="goal"then
line=OF.lang.fill("Flood test: the goal at @ s, @ above the water.",eb,
string.format("%.0f",dm or 0)).." "..OF.lang.fill("It came within @.",cF)
else
line=OF.lang.fill("Flood test: under at @ s; the closest the water came before was @.",eb,cF)
end
t.said=line
T.lastTest={how=ea,seconds=t.frames/30,margin=dm,closest=t.closest}
OF.util.chat(line)
return true
end
local function clock(frames)
local s=frames/30
return string.format("%02.0f:%05.2f",math.floor(s/60),s-math.floor(s/60)*60)
end
function mode.practice_rows()
local rows={}
for _,b in ipairs(T.BUTTONS)do rows[#rows+1]={key=b.key,text=OF.lang.t(b.text)}end
local bf
if T.state=="recording"and T.rec~=nil then
bf=OF.lang.fill("Recording @",clock(T.rec.frames))
elseif T.state=="test"and T.test~=nil then
bf=OF.lang.fill("Test @",clock(T.test.frames))
elseif T.state=="saved"and T.last~=nil then
bf=OF.lang.fill("Saved @",string.format("%.2f s",T.last.seconds))
elseif T.state=="void"then
bf=OF.lang.t("Not counted - back to the start")
elseif T.state=="ready"then
bf=OF.lang.t("Ready - the clock starts when you move")
else
bf=OF.lang.t("Idle")
end
rows[#rows+1]={text=bf}
local key=bs()
if key~=nil then
rows[#rows+1]={text=mode.room_said(key),dim=true}
local e=mode.practice_times()[key]
rows[#rows+1]={text=e~=nil and OF.lang.fill("Best @ s",string.format("%.2f",e.seconds))
or OF.lang.t("No best yet"),dim=true}
end
local n,bt=0,0
for k in pairs(mode.practice_times())do
n=n+1
local l,a,c=mode.room_of_key(k)
if l~=nil and mode.curve_for(l,a,c~=nil and(c>=2 and 2 or 1)or nil)~=nil then
bt=bt+1
end
end
rows[#rows+1]={text=OF.lang.fill("Rooms with a curve: @ (/offlood list)",tostring(bt)),
dim=true}
local m=gMarioStates[0]
local level,area=gGlobalSyncTable[J],gGlobalSyncTable[O]
local dN=type(level)=="number"and mode.curve_for(level,area)or nil
if dN~=nil and m~=nil and m.pos~=nil then
local frames=(T.test~=nil and T.test.frames)or(T.rec~=nil and T.rec.frames)or 0
local plan=mode.curve_water(dN,frames/30)
rows[#rows+1]={text=OF.lang.fill("Water plan @, Mario @",string.format("%.0f",plan),
string.format("%.0f",m.pos.y)).." "..OF.lang.fill("(@ above)",string.format("%.0f",m.pos.y-plan)),
dim=true}
end
return rows
end
function mode.practice_hud()
if not mode.practice_round()then return false end
if OF.util.menu_has_screen()then return false end
local rows=mode.practice_rows()
T.shownRows=rows
local forge,eA=OF.forge,OF.hud
if forge==nil or eA==nil or type(forge.card_layout)~="function"or type(forge.draw_card)~="function"then
return false
end
local spec={id="offlood",title=OF.lang.t("Flood practice"),tag="",rows=rows,set="pad"}
local laid=forge.card_layout(spec)
local sw,sh=eA.screen()
forge.draw_card(spec,sw-forge.CARD.edge-laid.w,math.floor((sh-laid.h)/2),1,laid)
return true
end
function mode.practice_lines()
local dO=mode.practice_times()
local keys={}
for key in pairs(dO)do keys[#keys+1]=key end
table.sort(keys)
local out={}
for _,key in ipairs(keys)do
local l,a,c=mode.room_of_key(key)
local eo=l~=nil and mode.curve_for(l,a,c~=nil and(c>=2 and 2 or 1)or nil)or nil
out[#out+1]=OF.lang.fill("@: @ s",mode.room_said(key),string.format("%.2f",dO[key].seconds))
..(eo~=nil and(", "..OF.lang.t("curve"))or"")
end
return out
end
function mode.practice_find(word)
word=string.lower(tostring(word or""))
if word==""then return nil end
local dP=mode.practice_times()
if dP[word]~=nil then return word end
local found=nil
for key in pairs(dP)do
local slug=mode.room_slug(key)
if slug==word then return key end
if string.sub(slug,1,#word+1)==word.."-"then
if found~=nil then return nil end
found=key
end
end
return found
end
function mode.practice_clear(word)
if not host()then return false,"Only the host can do that."end
local key=mode.practice_find(word)
if key==nil then return false,"No stored time for that room - see /offlood list."end
local copy={}
for k,e in pairs(mode.practice_times())do if k~=key then copy[k]=e end end
bG(copy)
OF.util.clear(T.CURVE_KEY..key)
if T.best~=nil then T.best[key]=nil end
return true,key
end
function mode.practice_export()
local dQ=mode.practice_times()
local spots=aM(OF.util.stored(T.SPOTS_KEY,"")or"")
local keys={}
local ec={}
for key in pairs(dQ)do keys[#keys+1]=key;ec[key]=true end
for key in pairs(spots)do if not ec[key]then keys[#keys+1]=key end end
table.sort(keys)
local out={"-- /offlood export: the host's Flood routes (paste after mode.ROUTES)"}
for _,key in ipairs(keys)do
local l,a,c=mode.room_of_key(key)
local cY=aL[l]~=nil and("LEVEL_"..aL[l])or tostring(l)
local row=string.format("mode.ROUTES[%s][%.0f]",cY,a)
out[#out+1]=string.format("mode.ROUTES[%s] = mode.ROUTES[%s] or {}",cY,cY)
out[#out+1]=string.format("%s = %s or {}",row,row)
if c==2 then
out[#out+1]=string.format("%s.tower = %s.tower or {}",row,row)
row=row..".tower"
end
local e=dQ[key]
if e~=nil then
out[#out+1]=string.format("%s.routeTime = %.2f",row,e.seconds)
local text=OF.util.stored(T.CURVE_KEY..key,"")or""
local cZ=mode.decode_curve(text)
if cZ~=nil then
local eZ={}
for i,y in ipairs(cZ.y)do eZ[i]=tostring(y)end
out[#out+1]=string.format("%s.curve = { step = %g, y = { %s } }",row,cZ.step,
table.concat(eZ,", "))
end
end
local s=spots[key]
local function eB(p)
return string.format("{ x = %.0f, y = %.0f, z = %.0f }",math.floor(p.x),math.floor(p.y),math.floor(p.z))
end
if s~=nil and s.start~=nil then out[#out+1]=string.format("%s.start = %s",row,eB(s.start))end
if s~=nil and s.goal~=nil then out[#out+1]=string.format("%s.goal = %s",row,eB(s.goal))end
end
return out
end
mode.ROUTES_FILE="flood-routes.txt"
function mode.routes_text()
local dR=mode.practice_times()
local spots=aM(OF.util.stored(T.SPOTS_KEY,"")or"")
local keys,ed={},{}
for key in pairs(dR)do keys[#keys+1]=key;ed[key]=true end
for key in pairs(spots)do if not ed[key]then keys[#keys+1]=key end end
table.sort(keys)
local out={"# Oldfart Flood routes: the host's recorded rooms (/offlood export)","form floodroutes1"}
local function eC(p)
if p==nil then return"-"end
return string.format("%.0f %.0f %.0f",math.floor(p.x+0.5),math.floor(p.y+0.5),math.floor(p.z+0.5))
end
for _,key in ipairs(keys)do
local l,a,c=mode.room_of_key(key)
out[#out+1]=string.format("room %s %s %.0f %s",key,aL[l]or tostring(l),a,
c~=nil and tostring(c)or"-")
local e=dR[key]
out[#out+1]="time "..(e~=nil and string.format("%.2f",e.seconds)or"-")
local s=spots[key]or{}
out[#out+1]="start "..eC(s.start)
out[#out+1]="goal "..eC(s.goal)
local c_=mode.decode_curve(OF.util.stored(T.CURVE_KEY..key,"")or"")
if c_~=nil then
local e_={}
for i,y in ipairs(c_.y)do e_[i]=tostring(y)end
out[#out+1]=string.format("curve %g %s",c_.step,table.concat(e_," "))
else
out[#out+1]="curve -"
end
out[#out+1]="end"
end
return table.concat(out,"\n").."\n"
end
mode.OFFLOOD_USAGE="/offlood - the host's Flood practice on or off; /offlood list - the stored times; "
.."/offlood clear <room> - forget one (bob-1, or 9.1); /offlood export - the routes as Lua for mode.ROUTES"
function mode.offlood_command(e0)
if not OF.util.is_host()then
OF.util.report(false,"Only the host can do that.")
return true
end
local ch={}
for w in string.gmatch(tostring(e0 or""),"%S+")do ch[#ch+1]=w end
local c0=string.lower(ch[1]or"")
if c0==""then
local on=not mode.practice_on()
local ok,why=mode.set_practice(on)
if ok==false then
OF.util.report(false,why)
return true
end
if on then
OF.util.chat(OF.lang.t("Flood practice is ON: every Flood round you start has no clock and no rise, "
.."only the start and the goal; GO records until you touch the goal. Card on the right. "
.."/offlood again turns it off."))
else
OF.util.chat(OF.lang.t("Flood practice is OFF: Flood rounds rise along your stored runs."))
end
return true
end
if c0=="list"then
local lines=mode.practice_lines()
if#lines==0 then
OF.util.chat(OF.lang.t("No stored Flood runs yet."))
else
OF.util.chat(OF.lang.fill("Stored Flood runs (@):",tostring(#lines)))
for _,line in ipairs(lines)do OF.util.chat(line)end
end
return true
end
if c0=="clear"then
local ok,ee=mode.practice_clear(ch[2])
if ok then
OF.util.chat(OF.lang.fill("Forgot the stored run of @.",mode.room_said(ee)))
else
OF.util.report(false,ee)
end
return true
end
if c0=="export"then
local lines=mode.practice_export()
for _,line in ipairs(lines)do OF.util.chat(line)end
local path=mode.write_file(mode.ROUTES_FILE,mode.routes_text())
if path~=nil then
OF.util.chat(OF.lang.fill("Every recorded room is in @, @ - send that file.",path,mode.WHERE))
else
OF.util.report(false,"The routes file could not be saved.")
end
return true
end
OF.util.chat(mode.OFFLOOD_USAGE)
return true
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
