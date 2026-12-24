local aS=OF.bind("camera_config_is_free_cam_enabled",false)
local er=OF.bind("get_current_play_mode",PLAY_MODE_NORMAL or 0)
OF=OF or{}
OF.warp=OF.warp or{}
local G=OF.warp
G.KEY="ofWarp"
local x9=5
local kJ="0123456789abcdefghijklmnopqrstuvwxyz"
local function bl(index)if type(index)~="number"then return kJ:sub(1,1)end
if index<1 or index>#kJ then return kJ:sub(1,1)end
return kJ:sub(index,index)end
local function ba(character,fallback)if type(character)~="string"or#character~=1 then return fallback end
local found=kJ:find(character,1,true)if found==nil then return fallback end
return found
end
G.DIRECTIONS={{key="down",name="down",blurb="the way it has always been",dx=0,dz=0},}
local u1=1.0/512.0
G.SCALES={{key="m4",name="four times over, mirrored",factor=-4.0},{key="m2",name="twice over, mirrored",factor=-2.0},{key="m1",name="mirrored",factor=-1.0},{key="mh",name="half, mirrored",factor=-0.5},{key="mq",name="a quarter, mirrored",factor=-0.25},{key="flat",name="flat",factor=u1},{key="q",name="a quarter",factor=0.25},{key="h",name="half",factor=0.5},{key="one",name="unchanged",factor=1.0},{key="hh",name="half again",factor=1.5},{key="two",name="twice",factor=2.0},{key="four",name="four times",factor=4.0},}
local X=9
local aU=8
local j2=7
local function a0(axis,index)index=tonumber(index)or X
if axis~="x"and axis~="z"then return index end
if index==j2 then return aU end
if index<aU then return X end
return index
end
G.SCALE_NEUTRAL=X
G.SCALE_FIRST_XZ=aU
G.FLAT=u1
function G.ladder(axis)if axis~="x"and axis~="z"then return G.SCALES,0 end
local list={}for index=aU,#G.SCALES do
table.insert(list,G.SCALES[index])end
return list,aU-1
end
local b9={}
local function a1(list)if list~=nil then b9[#b9+1]=list end
end
a1(OBJ_LIST_SURFACE)a1(OBJ_LIST_GENACTOR)a1(OBJ_LIST_PUSHABLE)a1(OBJ_LIST_LEVEL)a1(OBJ_LIST_DESTRUCTIVE)a1(OBJ_LIST_POLELIKE)a1(OBJ_LIST_DEFAULT)a1(OBJ_LIST_SPAWNER)
local es={}
local function dn(list)if list~=nil then es[#es+1]=list end
end
dn(OBJ_LIST_PLAYER)dn(OBJ_LIST_EXT)dn(OBJ_LIST_UNIMPORTANT)
local bz={}for _,list in ipairs(b9)do bz[#bz+1]=list end
for _,list in ipairs(es)do bz[#bz+1]=list end
G.ALL_LISTS=bz
G.LEVEL_LISTS=b9
G.UNSIZED_LISTS=es
do
local gz={}
local function uq(object)
local kK=gz[object]if kK~=nil then return kK end
if object==nil then return nil end
local header=object.header
local mU=header~=nil and header.gfx or nil
if mU==nil then return nil end
kK={gfx=mU,node=mU.node,pos=mU.pos,ear=mU.cameraToObject,scale=mU.scale}if G.slot_keeps(object)then gz[object]=kK end
return kK
end
G.slot_of=uq
G.slotsKept=gz
function G.slot_keeps(object)return type(object)=="userdata"end
function G.slots_forget()for k in pairs(gz)do gz[k]=nil end
end
function G.slots_kept()
local n=0
for _ in pairs(gz)do n=n+1 end
return n
end
end
G.HORIZONS={{key="flat",name="not at all",share=0.0},{key="full",name="all the way",share=1.0},}
local aw=2
function G.stands_down()return not OF.groups.free_here()end
function G.code(raw)if not raw and G.stands_down()then return G.round_code()end
local value=gGlobalSyncTable[G.KEY]if type(value)~="string"then return nil end
if#value~=x9 then return nil end
return value
end
G.ROUND_CODES={}
function G.round_code()if not OF.util.asks(OF.gamemodes,"round_world_scale")then return nil end
local key=OF.gamemodes.round_world_scale()if key==nil then return nil end
if OF.groups.plays(0)~=true then
return nil
end
local cached=G.ROUND_CODES[key]if cached~=nil then return cached end
local index=nil
for at,step in ipairs(G.SCALES)do
if step.key==key then index=at end
end
if index==nil or index<aU then return nil end
cached=bl(1)..bl(index)..bl(index)..bl(index)..bl(aw)G.ROUND_CODES[key]=cached
return cached
end
local function gA(list,index,fallback)if type(index)~="number"then return list[fallback]end
if index<1 or index>#list then return list[fallback]end
return list[index]end
local pj={code=nil}
function G.scale(raw)
local code=G.code(raw)if code==nil then return 1.0,1.0,1.0 end
local M=pj
if M.code==code and M.list==G.SCALES then return M.x,M.y,M.z end
local x=gA(G.SCALES,a0("x",ba(code:sub(2,2),X)),X)
local y=gA(G.SCALES,ba(code:sub(3,3),X),X)
local z=gA(G.SCALES,a0("z",ba(code:sub(4,4),X)),X)M.code,M.list,M.x,M.y,M.z=code,G.SCALES,x.factor,y.factor,z.factor
return x.factor,y.factor,z.factor
end
function G.indices(raw)
local code=G.code(raw)if code==nil then
return 1,X,X,X,aw
end
return ba(code:sub(1,1),1),a0("x",ba(code:sub(2,2),X)),ba(code:sub(3,3),X),a0("z",ba(code:sub(4,4),X)),ba(code:sub(5,5),aw)end
function G.is_on()
local dir,x,y,z=G.indices(true)if x~=X or y~=X or z~=X then return true end
return false
end
local function db(index,count)if type(index)~="number"then return nil end
local whole=math.tointeger(index)if whole==nil or whole<1 or whole>count then return nil end
return whole
end
local function write(dir,x,y,z,gB)if not OF.util.is_host()then
return false,"Only the host can change the world."end
if not OF.perms.can("scaler")then return false,OF.util.RANK_REFUSAL end
dir=1
x=a0("x",x)z=a0("z",z)x,y,z=db(x,#G.SCALES),db(y,#G.SCALES),db(z,#G.SCALES)if x==nil or y==nil or z==nil then
return false,"That is not one of the world's dials."end
gB=db(gB,#G.HORIZONS)or aw
local code=bl(dir)..bl(x)..bl(y)..bl(z)..bl(gB)if dir<=1
and x==X and y==X and z==X
and gB==aw then
OF.util.publish(G.KEY,"")return true
end
OF.util.publish(G.KEY,code)return true
end
G.write=write
local hG=false
local function ya()if hG then return end
if not OF.util.asks(OF.net,"register_action")then return end
hG=true
OF.net.register_action("world","scaler",function(As,x,_,z)if not OF.util.is_host()then return false,"Only the host."end
local field=tostring(z)if field=="clear"then return G.clear()end
local index=tonumber(x)if index==nil then return false,"That is not one of the world's dials."end
if field=="all"then return G.set_all(index)end
return G.set(field,index)end)end
hook_event(HOOK_UPDATE,function()ya()end,{group="FREE"})
function G.set(field,index)if not OF.groups.free_here()then
return false,"A round or a run has the world's size out on loan."end
if not OF.util.is_host()then
return OF.net.host_does("world",index,nil,field)end
local dir,x,y,z,mV=G.indices(true)if field=="x"then x=index
elseif field=="y"then y=index
elseif field=="z"then z=index
elseif field=="horizon"then mV=index
else return false,"That is not one of the world's dials."end
return write(dir,x,y,z,mV)end
function G.set_all(index)if not OF.groups.free_here()then
return false,"A round or a run has the world's size out on loan."end
if not OF.util.is_host()then
return OF.net.host_does("world",index,nil,"all")end
local dir,_,_,_,ur=G.indices(true)return write(dir,index,index,index,ur)end
function G.clear()if not OF.groups.free_here()then
return false,"A round or a run has the world's size out on loan."end
if not OF.util.is_host()then
return OF.net.host_does("world",0,nil,"clear")end
return write(1,X,X,X,aw)end
local function ca(pk)if type(pk)~="number"then return nil end
for index,step in ipairs(G.SCALES)do
if step.factor==pk then return index end
end
return nil
end
function G.world_snapshot()
local dir,x,y,z,ut=G.indices(true)
local Kr,Ks,Kt=G.scale(true)return{x=Kr,y=Ks,z=Kt,xStop=x,yStop=y,zStop=z,direction=dir,horizon=ut,}end
function G.borrow_world(value)if not OF.util.is_host()then return false end
if type(value)~="table"then return false end
local dir=tonumber(value.direction)or 1
local mW=tonumber(value.horizon)or aw
local x=a0("x",tonumber(value.xStop)or ca(value.x)or X)
local y=tonumber(value.yStop)or ca(value.y)or X
local z=a0("z",tonumber(value.zStop)or ca(value.z)or X)
local u2,AZ,A_,A0,nh=G.indices(true)if dir==u2 and x==AZ and y==A_ and z==A0
and mW==nh then
return false
end
return write(dir,x,y,z,mW)==true
end
local function uu(m)return m~=nil and m.playerIndex==0
end
local function qP(value)value=math.floor(value)&0xFFFF
if value>=0x8000 then value=value-0x10000 end
return value
end
G.walks=0
local kL=false
local cb=setmetatable({},{__mode="k"})
function G.uncull_frame()
local dL=G.picture_scaled()==true
if not dL and not kL then return 0 end
local i_=0
local uv,kept=G.slot_of,G.slotsKept
for _,list in ipairs(bz)do
G.walks=G.walks+1
local object=obj_get_first(list)
local qQ=0
while object~=nil and qQ<1200 do
local u3=kept[object]or uv(object)
local sN=u3~=nil and u3.gfx or nil
if sN~=nil then
if dL then
if sN.skipInViewCheck~=true then
sN.skipInViewCheck=true
cb[object]=true
end
elseif cb[object]and not(OF.util.asks(OF.stretch,"wants_uncull")and OF.stretch.wants_uncull(object))then
sN.skipInViewCheck=false
cb[object]=nil
end
end
i_=i_+1
qQ=qQ+1
object=obj_get_next(object)end
end
kL=dL
if not dL then
for o in pairs(cb)do cb[o]=nil end
end
return i_
end
local qR=30000
local dM=nil
function G.far_reach(EL,EM,EN)if type(EL)~="number"or type(EM)~="number"or type(EN)~="number"then
return nil
end
local mX=math.max(math.abs(EL),math.abs(EM),math.abs(EN))if not(mX>1.0)then return nil end
return qR*mX
end
function G.far_frame()if type(set_override_far)~="function"then return nil end
local want=nil
local on,Ku,Kv,Kw=G.picture_scaled()if on then want=G.far_reach(Ku,Kv,Kw)end
if want~=nil and type(draw_distance_scalar_is_infinite)=="function"and draw_distance_scalar_is_infinite()then
want=nil
end
if want==dM then return dM end
set_override_far(want or 0)dM=want
return dM
end
local ax=32767
G.landClamped=0
G.landShaped=0
G.landDropped=0
G.landDeathKept=0
G.landRoofs=0
G.landStood=0
G.landNoFloor=0
G.landFlightArrivals=0
local dN=SURFACE_FLAG_INTANGIBLE or 4
local fO=160.0
local function dp(yb)if yb<0 then yb=-yb end
return(2*ax)*yb<=fO
end
local dq=nil
local T=nil
G.REFUSED={}do
local function ay(level,reason)if type(level)~="number"then return end
G.REFUSED[level]=reason
end
ay(LEVEL_NONE,"not a level: the number a load reports before it has landed")ay(LEVEL_UNKNOWN_1,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_2,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_3,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_32,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_35,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_37,"a stub: no level script, no area, no terrain")ay(LEVEL_UNKNOWN_38,"a stub: no level script, no area, no terrain")ay(LEVEL_ENDING,"a screen, not a place: the ending has no terrain and nobody walks in it")end
function G.level_refused(level)if type(level)~="number"then return nil end
return G.REFUSED[level]end
local aj=nil
local function fK()
local mode=er()if type(mode)~="number"then return false end
return mode==(PLAY_MODE_CHANGE_LEVEL or 4)end
local cL=false
function G.forget_refusal()aj=nil
G.landAreaNext=nil
cL=false
end
function G.land_level_next()return aj
end
function G.land_credits()return cL
end
do
local mg=99
local cc=false
local function eX()
local kM=0
if OF.modifiers~=nil and type(OF.modifiers.quietHeld)=="number"then
kM=kM|OF.modifiers.quietHeld
end
if OF.celebrate~=nil and type(OF.celebrate.hush_left)=="function"and OF.celebrate.hush_left()>0 then
local eY=SOUND_BANKS_BACKGROUND
if type(eY)~="number"then
eY=((1<<(SOUND_BANK_COUNT or 13))-1)&~((1<<(SOUND_BANK_ACTION or 0))|(1<<(SOUND_BANK_MARIO_VOICE or 2))|(1<<(SOUND_BANK_MENU or 7))|(1<<(SOUND_BANK_LUIGI_VOICE or 10))|(1<<(SOUND_BANK_WARIO_VOICE or 11))|(1<<(SOUND_BANK_TOAD_VOICE or 12)))end
kM=kM|eY
end
return kM
end
function G.in_credits()
local EO=gNetworkPlayers[0]return EO~=nil and EO.currActNum==mg
end
function G.credits_voices(hh)if G.in_credits()then
cc=true
return false
end
if not cc then return false end
if hh==nil and gNetworkPlayers[0]~=nil then
hh=gNetworkPlayers[0].currLevelNum
end
if LEVEL_ENDING~=nil and hh==LEVEL_ENDING then return false end
cc=false
local all=SOUND_BANKS_ALL
if type(all)~="number"then all=(1<<(SOUND_BANK_COUNT or 13))-1 end
local u5=all&~eX()if u5==0 then return false end
OF.util.optional("sound_banks_enable",nil,0,u5)return true
end
function G.credits_heard()return cc
end
end
function G.land_warp_seen(jA,fP,kN)if type(jA)=="number"then
aj=jA
else
aj=nil
end
G.landAreaNext=type(kN)=="number"and kN or nil
cL=(type(fP)=="number"and fP>=(WARP_NODE_CREDITS_MIN or 0xF8))end
do
G.DEATH_LOOP={lives=3,frames=30*5}G.life=G.life or{start=nil,dead=false,bubbled=false,short=0,key=nil}G.loopSteps=G.loopSteps or{}
local function hH()return OF.util.optional("get_global_timer",0)or 0
end
function G.loop_stands_down()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"is_running")or not modes.is_running()then return false end
return OF.groups.plays(0)==true
end
function G.life_begin()
local qS=G.life
qS.start,qS.dead,qS.bubbled=hH(),false,false
end
function G.life_frame(m)if m==nil or m.playerIndex~=0 then return end
local qT=G.life
if not qT.dead then return end
if m.action==ACT_BUBBLED then
qT.bubbled=true
elseif qT.bubbled then
G.life_begin()end
end
local function bb(bW)for index,step in ipairs(G.SCALES)do
if step.factor==bW then
if index<X then return G.SCALES[index+1].factor end
if index>X then return G.SCALES[index-1].factor end
return bW
end
end
if type(bW)=="number"and bW==bW and bW~=1.0 then
local best=nil
for _,step in ipairs(G.SCALES)do
local f=step.factor
if bW>1.0 and f<bW and f>=1.0 and(best==nil or f>best)then best=f end
if bW<1.0 and f>bW and f<=1.0 and(best==nil or f<best)then best=f end
end
if best~=nil then return best end
end
return 1.0
end
G.toward_one=bb
function G.loop_step(hI,qU,hJ)if qU<0 then return hI,1.0,hJ end
local narrow=math.min(hI,hJ)if narrow>0 and math.abs(qU)/narrow>1.0 then
if narrow<1.0 then
if hI==narrow then hI=bb(hI)end
if hJ==narrow then hJ=bb(hJ)end
return hI,qU,hJ
end
return hI,bb(qU),hJ
end
if math.abs(qU)<1.0 then return hI,bb(qU),hJ end
if hI>1.0 or hJ>1.0 then
local wide=math.max(hI,hJ)if hI==wide then hI=bb(hI)end
if hJ==wide then hJ=bb(hJ)end
end
return hI,qU,hJ
end
G.LEVEL_FLOORS={{level="LEVEL_CASTLE_GROUNDS",area=1,xz=1.0},{level="LEVEL_TTM",area=1,xz=1.0},{level="LEVEL_CASTLE",area=1,xz=0.5,y=0.5},{level="LEVEL_CASTLE",area=2,y=0.5},{level="LEVEL_CASTLE",area=3,xz=0.5,y=0.5},{level="LEVEL_BOB",area=1,xz=0.5},{level="LEVEL_WF",area=1,xz=0.5},{level="LEVEL_JRB",area=1,xz=0.5},{level="LEVEL_SL",area=2,xz=0.5,y=0.5},{level="LEVEL_TTM",area=2,xz=0.5,y=0.5},{level="LEVEL_THI",area=1,xz=0.5},{level="LEVEL_BITFS",area=1,xz=0.5},{level="LEVEL_COTMC",area=1,xz=0.5},{level="LEVEL_WMOTR",area=1,xz=0.5},{level="LEVEL_RR",area=1,y=0.5},{level="LEVEL_PSS",area=1,y=0.5},}G.LEVEL_CEILINGS={{level="LEVEL_CASTLE",area=3,most=2.0},{level="LEVEL_DDD",area=1,most=2.0},{level="LEVEL_PSS",area=1,most=2.0},{level="LEVEL_TTM",area=3,most=2.0},}G.LEVEL_REACH={{level="LEVEL_BOB",area=1,reach=8192},{level="LEVEL_WF",area=1,reach=8192},{level="LEVEL_CCM",area=1,reach=8192},{level="LEVEL_CCM",area=2,reach=8192},{level="LEVEL_HMC",area=1,reach=8191},{level="LEVEL_LLL",area=1,reach=8192},{level="LEVEL_SSL",area=1,reach=8447},{level="LEVEL_DDD",area=1,reach=9037},{level="LEVEL_SL",area=1,reach=8192},{level="LEVEL_TTM",area=1,reach=8325},{level="LEVEL_TTM",area=2,reach=8192},{level="LEVEL_TTM",area=3,reach=10239},{level="LEVEL_TTM",area=4,reach=8192},{level="LEVEL_THI",area=1,reach=8192},{level="LEVEL_THI",area=2,reach=8191},{level="LEVEL_TTC",area=1,reach=8192},{level="LEVEL_RR",area=1,reach=8192},{level="LEVEL_BITDW",area=1,reach=8192},{level="LEVEL_BITFS",area=1,reach=8192},{level="LEVEL_BITS",area=1,reach=8192},{level="LEVEL_BOWSER_3",area=1,reach=8192},{level="LEVEL_PSS",area=1,reach=10034},{level="LEVEL_TOTWC",area=1,reach=8192},{level="LEVEL_WMOTR",area=1,reach=8192},{level="LEVEL_CASTLE_GROUNDS",area=1,reach=8192},{level="LEVEL_CASTLE",area=3,reach=11008},}
function G.level_reach_most(level,area)if type(level)~="number"then return nil end
local edge=(OF.scaler~=nil and tonumber(OF.scaler.EDGE))or 32000
local most=nil
for _,row in ipairs(G.LEVEL_REACH)do
if _G[row.level]==level and(area==nil or row.area==area)then
local m=edge/row.reach
if most==nil or m<most then most=m end
end
end
return most
end
function G.level_as_built(level)if type(level)~="number"then return level end
if OF.util.asks(OF.groups,"vanilla_of")then return OF.groups.vanilla_of(level)or level end
return level
end
function G.level_rows_hold(built)if type(built)~="number"then return false end
return OF.util.optional("level_is_vanilla_level",true,built)~=false
end
function G.level_ceiling(level,area)if type(level)~="number"then return nil end
level=G.level_as_built(level)
local most=nil
local rows=G.level_rows_hold(level)and G.LEVEL_CEILINGS or{}for _,row in ipairs(rows)do
if _G[row.level]==level and(area==nil or row.area==area)then
if most==nil or row.most<most then most=row.most end
end
end
if#rows>0 then
local ni=G.level_reach_most(level,area)if ni~=nil and(most==nil or ni<most)then most=ni end
end
if most==nil and OF.util.asks(OF.venues,"level_most")then most=OF.venues.level_most(level,area)end
return most
end
function G.land_level_factors(level,area,code,qV,pl,qW)if type(level)=="number"then
local built=G.level_as_built(level)
local xz,y=nil,nil
for _,row in ipairs(G.level_rows_hold(built)and G.LEVEL_FLOORS or{})do
if _G[row.level]==built and(area==nil or row.area==area)then
if row.xz~=nil and(xz==nil or row.xz>xz)then xz=row.xz end
if row.y~=nil and(y==nil or row.y>y)then y=row.y end
end
end
if xz~=nil then
if qV<xz then qV=xz end
if qW<xz then qW=xz end
end
if y~=nil and math.abs(pl)<y then
pl=pl<0 and-y or y
end
local et=G.loopSteps[level]if et~=nil and et.code==code and not G.loop_stands_down()then
qV,pl,qW=et.x,et.y,et.z
end
local most=G.level_ceiling(level,area)if most~=nil then
if math.abs(qV)>most then qV=qV<0 and-most or most end
if math.abs(pl)>most then pl=pl<0 and-most or most end
if math.abs(qW)>most then qW=qW<0 and-most or most end
end
end
return qV,pl,qW
end
function G.note_death(m)if m==nil or m.playerIndex~=0 then return false end
local cu=G.life
if cu.dead then return false end
cu.dead=true
if(G.landShaped or 0)<=0 or G.loop_stands_down()then
cu.short=0
return false
end
local yc=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local level=yc~=nil and yc.currLevelNum or nil
local area=yc~=nil and yc.currAreaIndex or nil
if type(level)~="number"then return false end
local code=G.code(true)or""
local key=tostring(level)..":"..tostring(area)..":"..code
local sO=cu.start~=nil and(hH()-cu.start)or nil
if cu.key~=key then cu.short=0 end
cu.key=key
if sO==nil or sO>=G.DEATH_LOOP.frames then
cu.short=0
return false
end
cu.short=cu.short+1
if cu.short<G.DEATH_LOOP.lives then return false end
cu.short=0
return G.loop_step_level(level,area,code)end
function G.loop_step_level(level,area,code)
local EP,EQ,ER=G.land_level_factors(level,area,code,G.scale(true))
local A4,A5,A6=G.loop_step(EP,EQ,ER)if A4==EP and A5==EQ and A6==ER then return false end
G.loopSteps[level]={code=code,x=A4,y=A5,z=A6}if OF.util.asks(OF.notify,"show")then
OF.notify.show("This level kept killing you - it now loads at @ for you","warn",6,string.format("%g x %g x %g",A4,A5,A6))end
local ES=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local ET=ES~=nil and ES.currActNum or 0
OF.groups.engine_node_warp(level,1,ET,0x0A)return true
end
hook_event(HOOK_ON_DEATH,function(m)G.note_death(m)end,{group="FREE"})end
function G.land_refuses()if cL then
return true,"credits"end
if fK()then
return true,"screen"end
if G.level_refused(aj)~=nil then
return true,"level"end
if OF.util.asks(OF.venues,"keeps_own_size")then
local own,why=OF.venues.keeps_own_size(aj)if own then return true,why or"planet"end
end
return false,nil
end
function G.land_built_blind(level,area)
local size=T
if size==nil or size.level~=nil or type(level)~="number"then return false end
local pm,qX=aj,G.landAreaNext
aj,G.landAreaNext=level,type(area)=="number"and area or nil
local refused=G.land_refuses()
local Kx,Ky,Kz=G.land_level_factors(level,G.landAreaNext,dq or"",G.scale())aj,G.landAreaNext=pm,qX
if refused then return size.refused~=true end
return size.refused==true or size.x~=Kx or size.y~=Ky or size.z~=Kz
end
function G.land_refused()
local size=T
return size~=nil and size.refused==true
end
function G.land_refused_why()
local size=T
if size==nil then return nil end
return size.why
end
G.landRefused=0
local a2=nil
local bX=nil
local cM=nil
local bd=nil
local R=math.floor
local N=math.abs
local U=math.sqrt
local ad=math.min
local P=math.max
local function ap(value)if value>ax then
G.landClamped=G.landClamped+1
return ax
end
if value<-ax then
G.landClamped=G.landClamped+1
return-ax
end
return value
end
local function hi(value)if value>ax then return ax end
if value<-ax then return-ax end
return value
end
local function ai(value)return R(value+0.5)end
function G.shape_surface(aq,uw)if uw then return false end
if aq==nil then return false end
local u6=aq.poolType
if u6~=nil and u6~=(SURFACE_POOL_STATIC or 0)then return false end
local code=G.code()or""if dq~=code or T==nil then
local KA,EU,KC=G.land_level_factors(aj,G.landAreaNext,code,G.scale())
local refused,why=G.land_refuses()dq=code
T={x=KA,y=EU,z=KC,cramped=dp(EU),refused=refused==true,why=why,level=aj,area=G.landAreaNext}end
if T.refused then
G.landRefused=G.landRefused+1
return false
end
local ux,nj,uy=T.x,T.y,T.z
if ux==1.0 and nj==1.0 and uy==1.0 then return false end
local v1,v2,v3=aq.vertex1,aq.vertex2,aq.vertex3
if nj>0 and nj<1.0 and aq.type==SURFACE_DEATH_PLANE
and v1~=nil and v2~=nil and v3~=nil
and P(v1.y or 0,v2.y or 0,v3.y or 0)<=0 then
nj=1.0
G.landDeathKept=(G.landDeathKept or 0)+1
end
local n=aq.normal
if v1==nil or v2==nil or v3==nil or n==nil then return false end
local yd=ap(ai((v1.x or 0)*ux))
local y1=ap(ai((v1.y or 0)*nj))
local z1=ap(ai((v1.z or 0)*uy))
local EV=ap(ai((v2.x or 0)*ux))
local y2=ap(ai((v2.y or 0)*nj))
local EW=ap(ai((v2.z or 0)*uy))
local EX=ap(ai((v3.x or 0)*ux))
local y3=ap(ai((v3.y or 0)*nj))
local EY=ap(ai((v3.z or 0)*uy))
local EZ,E_,E0=EV-yd,y2-y1,EW-z1
local E1,E2,E3=EX-yd,y3-y1,EY-z1
local KD=E_*E3-E0*E2
local KE=E0*E1-EZ*E3
local KF=EZ*E2-E_*E1
local jB=(KD==0 and KE==0 and KF==0)
local uz=(n.x or 0)*nj*uy
local qY=(n.y or 0)*ux*uy
local uA=(n.z or 0)*ux*nj
local sP=U(uz*uz+qY*qY+uA*uA)if sP<0.0001 then jB=true end
v1.x,v1.y,v1.z=yd,y1,z1
v2.x,v2.y,v2.z=EV,y2,EW
v3.x,v3.y,v3.z=EX,y3,EY
if jB then
aq.flags=(aq.flags or 0)|dN
aq.lowerY=ap(ad(y1,y2,y3)-5)aq.upperY=ap(P(y1,y2,y3)+5)if OF.util.asks(OF.ground,"remeasure")then
OF.ground.remeasure(aq)end
G.landDropped=G.landDropped+1
G.landShaped=G.landShaped+1
if bd==nil and not(OF.scaler~=nil and OF.scaler.shaping)then
bd={x=T.x,y=T.y,z=T.z}end
return true
end
uz=uz/sP
qY=qY/sP
uA=uA/sP
n.x,n.y,n.z=uz,qY,uA
aq.originOffset=-(uz*yd+qY*y1+uA*z1)aq.lowerY=ap(ad(y1,y2,y3)-5)aq.upperY=ap(P(y1,y2,y3)+5)if T.cramped and qY<((gLevelValues or{}).ceilNormalMaxY or-0.01)then
aq.flags=(aq.flags or 0)|dN
G.landRoofs=G.landRoofs+1
end
if OF.util.asks(OF.ground,"remeasure")then
OF.ground.remeasure(aq)end
if bd==nil and not(OF.scaler~=nil and OF.scaler.shaping)then
bd={x=T.x,y=T.y,z=T.z}end
G.landShaped=G.landShaped+1
return true
end
local dO=nil
local function aK()
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return nil end
return tostring(me.currLevelNum)..":"..tostring(me.currAreaIndex)end
local az=false
local cN=false
local bZ=nil
local aJ=false
local bf=nil
local cR={}
local aA=0
function G.forget_land()G.exactRec=setmetatable({},{__mode="k"})G.exactPos=setmetatable({},{__mode="k"})if G.forget_seams~=nil then G.forget_seams()end
G.landClamped=0
G.landShaped=0
G.landRefused=0
G.landDropped=0
G.landDeathKept=0
G.landRoofs=0
dq=nil
T=nil
az=false
cN=false
bZ=nil
G.landStood=0
G.landNoFloor=0
G.landFlightArrivals=0
G.landFlights=0
G.landFlightRefusals=0
G.landFlightWhy=nil
G.landFlightSeen=0
G.landArrivalsKept=0
G.landGrown=0
G.landPressed=0
G.landClimbed=0
G.landWarped=0
G.landCulled=0
G.landCullRefused=0
G.landClimbStubs=0
G.landPoleTops=0
G.landLate=0
G.landPathed=0
G.landReached=0
G.landSeated=0
G.landTravel=0
G.landTravelRefused=0
G.landMotion=0
G.landMotionRefused=0
G.landFixtures=0
G.landFixtureRefused=0
G.landBombRefused=0
G.landRouted=0
G.landRouteRefused=0
G.landRouteCapped=0
G.landDoors=0
G.landLeaves=0
G.landLids=0
G.landGates=0
G.landQueueFull=0
aJ=false
bf=nil
cR={}aA=0
bd=nil
G.landSizedAt=setmetatable({},{__mode="k"})if G.land_live_forget~=nil then G.land_live_forget()end
G.liveFieldsWhere=nil
G.liveOrig=setmetatable({},{__mode="k"})G.seatOrigin,G.seatOriginWhere=nil,nil
a2=nil
bX=nil
cM=nil
end
local function bR(object,u7,u8,u9)
local A7,py,A8=object.oPosX,object.oPosY,object.oPosZ
if type(A7)~="number"or type(py)~="number"or type(A8)~="number"then return false end
local from,F=G.exact_totals()if from~=nil and OF.util.asks(OF.scaler,"exact_axis")then
local hK=G.exactPos[object]if hK==nil then hK={};G.exactPos[object]=hK end
local A9=OF.scaler.exact_axis
object.oPosX=A9(hK,"x",A7,u7,F.x,from.x)object.oPosY=A9(hK,"y",py,u8,F.y,from.y)object.oPosZ=A9(hK,"z",A8,u9,F.z,from.z)hK.wx,hK.wy,hK.wz=object.oPosX,object.oPosY,object.oPosZ
else
object.oPosX,object.oPosY,object.oPosZ=A7*u7,py*u8,A8*u9
end
local Ba,Bb,Bc=object.oHomeX,object.oHomeY,object.oHomeZ
if type(Ba)=="number"and type(Bb)=="number"and type(Bc)=="number"then
local kO=G.exactPos[object]if kO~=nil and from~=nil then
local Bd=OF.scaler.exact_axis
object.oHomeX=Bd(kO,"hx",Ba,u7,F.x,from.x)object.oHomeY=Bd(kO,"hy",Bb,u8,F.y,from.y)object.oHomeZ=Bd(kO,"hz",Bc,u9,F.z,from.z)kO.whx,kO.why,kO.whz=object.oHomeX,object.oHomeY,object.oHomeZ
else
object.oHomeX,object.oHomeY,object.oHomeZ=Ba*u7,Bb*u8,Bc*u9
end
end
local header=object.header
local At=header~=nil and header.gfx or nil
local at=At~=nil and At.pos or nil
if at~=nil and type(at.x)=="number"and type(at.y)=="number"and type(at.z)=="number"then
at.x,at.y,at.z=at.x*u7,at.y*u8,at.z*u9
end
return true
end
local aX
do
local bK={}G.landReachableMissing=0
for _,name in ipairs({"id_bhvExclamationBox","id_bhvHiddenObject","id_bhvBreakableBox","id_bhvYellowCoin","id_bhvOneCoin","id_bhvRedCoin","id_bhvHiddenBlueCoin","id_bhv1Up","id_bhv1upJumpOnApproach","id_bhvRecoveryHeart","id_bhvStar","id_bhvHiddenStar","id_bhvHiddenRedCoinStar","id_bhvBowserCourseRedCoinStar",})do
local id=_G[name]if type(id)=="number"then
bK[#bK+1]=id
else
G.landReachableMissing=G.landReachableMissing+1
end
end
local function fy(object)
local ok,pn=pcall(function()for _,id in ipairs(bK)do
if obj_has_behavior_id(object,id)~=0 then return true end
end
return false
end)return ok and pn
end
local function c0(object)if object==nil then return false end
if obj_has_behavior_id==nil then return false end
if G.liveMemoOn then return G.live_is(object,"reach",fy)end
return fy(object)end
G.land_is_reachable=c0
G.LAND_REACHABLE=bK
local bL=630.0+fO
G.landSeated=0
G.LAND_CLIMB_TOPS={bhvTree=500,bhvGiantPole=2100,bhvKoopaFlag=700,bhvDDDPole=800}
local dP=300.0
G.climbTopsResolved=0
local hj,jC=nil,nil
local function po()
local qZ=G.LAND_CLIMB_TOPS
if hj~=nil and jC==qZ then return hj end
G.climbTopsResolved=G.climbTopsResolved+1
local list={}for name,height in pairs(qZ)do
local id=_G["id_"..name]if id~=nil then list[#list+1]={id,height}end
end
hj,jC=list,qZ
return list
end
function G.land_climb_top_under(object,q_)
local size=T
if size==nil or object==nil or obj_get_first==nil then return nil end
local E4,Be,E5=N(size.x),N(size.y),N(size.z)if E4==0 or Be==0 or E5==0 then return nil end
local sQ,km=nil,nil
local climb=obj_get_first(OBJ_LIST_POLELIKE)
local q0=0
local va=climb~=nil and po()or nil
while climb~=nil and q0<256 do
local h=nil
for i=1,#va do
local row=va[i]if obj_has_behavior_id(climb,row[1])~=0 then h=row[2]end
end
if h==nil and id_bhvPoleGrabbing~=nil and obj_has_behavior_id(climb,id_bhvPoleGrabbing)~=0 then
h=R((tonumber(climb.oBehParams)or 0)/0x10000)%0x100*10
end
if h~=nil and h>0 then
local dx=(climb.oPosX-object.oPosX)/E4
local dz=(climb.oPosZ-object.oPosZ)/E5
if dx*dx+dz*dz<=dP*dP then
local q1=climb.oPosY/Be+h
if q1<=q_ and(km==nil or q1>km)then
km,sQ=q1,climb.oPosY+h*Be
end
end
end
q0=q0+1
climb=obj_get_next(climb)end
return sQ,km
end
G.LAND_PLATFORM_TOPS={bhvLllBowserPuzzle={half=1000,top=50}}
function G.land_platform_top_under(object,q2)
local size=T
if size==nil or object==nil or obj_get_first_with_behavior_id==nil then return nil end
local E6,Bf,E7=N(size.x),N(size.y),N(size.z)if E6==0 or Bf==0 or E7==0 then return nil end
for name,spec in pairs(G.LAND_PLATFORM_TOPS)do
local id=_G["id_"..name]
local spawner=id~=nil and obj_get_first_with_behavior_id(id)or nil
if spawner~=nil then
local dx=(spawner.oPosX-object.oPosX)/E6
local dz=(spawner.oPosZ-object.oPosZ)/E7
if N(dx)<=spec.half and N(dz)<=spec.half then
local vb=spawner.oPosY/Bf+spec.top
if vb<=q2 then
return spawner.oPosY+spec.top*Bf,vb
end
end
end
end
return nil
end
function aX(object,bA,uB)if object==nil then return false end
if find_floor==nil then return false end
if type(bA)~="number"or type(uB)~="number"then return false end
if uB==1.0 then return false end
if uB==0 then return false end
if dp(uB)then return false end
if not c0(object)then return false end
local ok,wrote=pcall(function()
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
local before=G.liveSeat~=nil and G.liveSeat[object]or nil
if G.landLiveSeating and before~=nil then
local now=before*uB
local pp=bA-before
local W,TB=G.liveSeatFromY,G.liveSeatToY
if type(W)=="number"and type(TB)=="number"and W~=0 then
local vc=G.seatOrigin
local hL=vc[object]if hL==nil or(not hL.skip and hL.wy~=bA)then
hL={f0=before/W,g=pp}if N(pp)>bL then hL.skip=true end
vc[object]=hL
end
if hL.skip then return false end
now,pp=hL.f0*TB,hL.g
end
G.liveSeat[object]=now
if N(pp)>bL then return false end
local nl=now+pp
local sR=G.seatOrigin[object]if nl==y then
if sR~=nil then sR.wy=object.oPosY end
return false
end
local delta=nl-y
object.oPosY=nl
if sR~=nil then sR.wy=object.oPosY end
if type(object.oHomeY)=="number"and object.oHomeY==y then object.oHomeY=nl end
local pq=object.header~=nil and object.header.gfx or nil
if pq~=nil and pq.pos~=nil and type(pq.pos.y)=="number"then
pq.pos.y=pq.pos.y+delta
end
return true
end
local nm,q3=G.land_climb_top_under(object,bA)if nm==nil then nm,q3=G.land_platform_top_under(object,bA)end
if nm~=nil and bA-q3<=bL then
local nn=nm+(bA-q3)if nn==y then return false end
local delta=nn-y
object.oPosY=nn
if type(object.oHomeY)=="number"and object.oHomeY==y then object.oHomeY=nn end
local pr=object.header~=nil and object.header.gfx or nil
if pr~=nil and pr.pos~=nil and type(pr.pos.y)=="number"then
pr.pos.y=pr.pos.y+delta
end
return true
end
local height,floor=find_floor(x,y,z)if floor==nil or type(height)~="number"then return false end
local Bg=height/uB
local Au=N(bA-Bg)if Au>bL then return false end
local np=height+Au
if np==y then return false end
local delta=np-y
object.oPosY=np
local E8=object.oHomeY
if type(E8)=="number"and E8==y then object.oHomeY=np end
local header=object.header
local Av=header~=nil and header.gfx or nil
local at=Av~=nil and Av.pos or nil
if at~=nil and type(at.y)=="number"then at.y=at.y+delta end
return true
end)if not(ok and wrote)then return false end
G.landSeated=(G.landSeated or 0)+1
return true
end
end
G.land_seat_object=aX
function G.land_place()dO=aK()or dO
if az then return 0 end
if(G.landShaped or 0)<=0 then return 0 end
local size=T
if size==nil then return 0 end
local E9,Bh,Fb=size.x,size.y,size.z
if E9==1.0 and Bh==1.0 and Fb==1.0 then return 0 end
az=true
local moved=0
local kn,kP={},{}for _,list in ipairs(b9)do
G.walks=G.walks+1
local object=obj_get_first(list)
local q4=0
while object~=nil and q4<1200 do
local Bi=object.oPosY
if bR(object,E9,Bh,Fb)then
moved=moved+1
kn[#kn+1]=object
kP[#kP+1]=Bi
end
q4=q4+1
object=obj_get_next(object)end
end
for i=1,#kn do aX(kn[i],kP[i],Bh)end
return moved
end
function G.land_pending()if G.land_refused()then return false end
if G.land_refuses()then return false end
local ye=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local lvl=T~=nil and T.level or(ye~=nil and ye.currLevelNum or nil)
local ar=T~=nil and T.area or(ye~=nil and ye.currAreaIndex or nil)
local KG,KH,KI=G.land_level_factors(lvl,ar,G.code()or"",G.scale())
local yf,yg,yh=1.0,1.0,1.0
local was=bd
if was~=nil then yf,yg,yh=was.x,was.y,was.z end
local live=G.landLive
if live~=nil then yf,yg,yh=yf*live.x,yg*live.y,yh*live.z end
local function near(a,b)return math.abs(a-b)<1e-6 end
return not(near(KG,yf)and near(KH,yg)and near(KI,yh))end
function G.land_live_target()if G.land_refused()then return false,1,1,1,"this course is refused by the scaler"end
if G.land_refuses()then return false,1,1,1,"this screen is not a course"end
local yi=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local lvl=T~=nil and T.level or(yi~=nil and yi.currLevelNum or nil)
local ar=T~=nil and T.area or(yi~=nil and yi.currAreaIndex or nil)
local Fc,Fd,Fe=G.land_level_factors(lvl,ar,G.code()or"",G.scale())if Fc==0 or Fd==0 or Fe==0 then return false,1,1,1,"a size of nothing"end
return true,Fc,Fd,Fe,nil
end
local eZ=nil
local ec=nil
local cO=nil
function G.forget_settle()eZ=nil
ec=nil
cO=nil
end
function G.settled_at()return cO
end
function G.settle_shape()
local code=G.code()or""
local room=aK()or""if code==eZ and room==ec then return false end
if OF.net~=nil and OF.net.pendingWarp~=nil then return false end
if OF.groups~=nil and type(OF.groups.warping)=="function"and OF.groups.warping()then return false end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil or me.currAreaSyncValid==false then return false end
eZ=code
ec=room
if not G.stands_down()then return false end
if not G.land_pending()then return false end
local key=room.."|"..code
if cO==key then return false end
cO=key
if not OF.util.asks(OF.net,"reload_here")then return false end
local ok=OF.net.reload_here()if ok and OF.util.asks(OF.notify,"show")then
OF.notify.show("Loading the map at the world's own size.","info",5)end
return ok==true
end
function G.land_placed()return az
end
function G.land_area_watch()
local where=aK()if where==nil or where==dO then return 0 end
dO=where
az=false
aJ=false
bf=nil
cR={}aA=0
G.apply_warps()G.apply_whirlpools()return G.land_place()end
G.landGrown=0
G.landLate=0
G.landPathed=0
G.landReached=0
local hM=2
local function e_(object,key)return object[key]end
G.read_field=e_
local function aC(object)if object==nil then return false end
local ok,data=pcall(e_,object,"collisionData")return ok and data~=nil
end
G.land_is_landscape=aC
local fQ={"oCollisionDistance","oDrawingDistance"}G.landLiveOn=false
local bg=setmetatable({},{__mode="k"})G.LIVE_FIELD_AXES={hitboxRadius="w",hurtboxRadius="w",hitboxHeight="t",hurtboxHeight="t",hitboxDownOffset="t",oCollisionDistance="a",oDrawingDistance="a"}G.liveWasT,G.liveNowT,G.liveFieldsWhere=nil,nil,nil
function G.live_axes(kind,t)if t==nil then return nil end
local x,y,z=N(t.x or 1),N(t.y or 1),N(t.z or 1)if kind=="w"then return P(x,z)end
if kind=="t"then return y end
return P(x,y,z)end
function G.land_live_forget()for object in pairs(bg)do bg[object]=nil end
G.exactRec=setmetatable({},{__mode="k"})G.exactPos=setmetatable({},{__mode="k"})G.liveBhv=setmetatable({},{__mode="k"})G.liveAt=setmetatable({},{__mode="k"})G.liveOrder,G.liveCursor,G.liveOwed,G.liveBalls={},1,0,{}end
G.liveBhv=setmetatable({},{__mode="k"})G.liveFrame=0
G.liveMemoOn=false
do
local b1,bB=nil,nil
local kQ,hk=nil,nil
local function dQ(object)
local e0=G.liveBhv[object]
local frame=G.liveFrame
if e0~=nil and e0.frame==frame then return e0 end
local Aw=object.behavior
local bid=(Aw~=nil and get_id_from_behavior~=nil)and get_id_from_behavior(Aw)or-1
if e0==nil or e0.bid~=bid then
e0={bid=bid}G.liveBhv[object]=e0
end
e0.frame=frame
return e0
end
G.live_memo=dQ
G.bhvClass,G.bhvClassOf={},nil
local function uC(object,id)if object==nil or id==nil then return b1(object,id)end
local vd=dQ(object)
local bid=vd.bid
local keep=vd
if bid~=nil and bid>=0 and bid~=(id_bhv_max_count or-2)then
keep=G.bhvClass[bid]if keep==nil then keep={};G.bhvClass[bid]=keep end
end
local v=keep[id]if v==nil then v=b1(object,id);keep[id]=v end
return v
end
local function ps(object,id)if object==nil or id==nil or bB==nil then return bB(object,id)end
local ve=dQ(object)
local key=-1-id
local v=ve[key]if v==nil then v=bB(object,id);ve[key]=v end
return v
end
function G.live_is(object,key,fn)if not G.liveMemoOn or object==nil then return fn(object)end
local vf=dQ(object)
local v=vf[key]if v==nil then v=fn(object)and true or false;vf[key]=v end
return v
end
function G.live_bhv_on()if b1~=nil or obj_has_behavior_id==nil then return false end
G.liveFrame=G.liveFrame+1
b1,bB=obj_has_behavior_id,obj_has_model_extended
if G.bhvClassOf~=b1 then G.bhvClass,G.bhvClassOf={},b1 end
kQ,hk=rawget(_ENV,"obj_has_behavior_id"),rawget(_ENV,"obj_has_model_extended")rawset(_ENV,"obj_has_behavior_id",uC)if bB~=nil then rawset(_ENV,"obj_has_model_extended",ps)end
G.liveMemoOn=true
return true
end
function G.live_bhv_off()if b1==nil then return end
rawset(_ENV,"obj_has_behavior_id",kQ)if bB~=nil then rawset(_ENV,"obj_has_model_extended",hk)end
b1,bB,kQ,hk=nil,nil,nil,nil
G.liveMemoOn=false
end
end
function G.land_live_note(object,field,value)
local Ax=bg[object]
local e=Ax~=nil and Ax[field]or nil
if e~=nil then e.last=value end
end
function G.land_live_base(object,field,was)
local kind=G.LIVE_FIELD_AXES[field]
local before=kind~=nil and G.live_axes(kind,G.liveWasT)or nil
local after=kind~=nil and G.live_axes(kind,G.liveNowT)or nil
if before==nil or after==nil then return nil end
local pt=bg[object]if pt==nil then pt={}bg[object]=pt end
local e=pt[field]
local yj=e==nil or e.base==nil or e.last==nil
or N(e.last-was)>1e-4*P(1.0,N(was))if yj then
local base=was
if e==nil and before>1.0 then
base=was/before
if field=="hitboxRadius"and G.land_is_climbed~=nil
and G.land_is_climbed(object)then
base=G.climb_radius_base(was,G.climb_side(G.liveWasT))end
if field=="hitboxRadius"and G.land_is_pipe(object)and N(was-(G.pipe_trigger(before)or-1))<0.5 then
base=G.PIPE_TRIGGER
end
end
e={base=base}pt[field]=e
end
return e,after
end
function G.land_live_field(object,field,vg)
local was=object[field]if type(was)~="number"or not(was>0)then return false end
local Bj,after=G.land_live_base(object,field,was)if Bj~=nil then
local want=Bj.base*(after>1.0 and after or 1.0)Bj.last=want
if want==was then return false end
object[field]=want
return true
end
local pu=bg[object]if pu==nil then pu={}bg[object]=pu end
local e=pu[field]if e==nil or e.last~=was then
e={orig=was,cum=1}pu[field]=e
end
e.cum=e.cum*vg
local want=e.orig*(e.cum>1.0 and e.cum or 1.0)e.last=want
if want==was then return false end
object[field]=want
return true
end
local function br(object,a)if G.landLiveOn and type(a)=="number"and a>0 then
local jD=false
for _,field in ipairs(fQ)do
if G.land_live_field(object,field,a)then jD=true end
end
return jD
end
if type(a)~="number"or not(a>1.0)then return false end
local wrote=false
for _,field in ipairs(fQ)do
local was=object[field]if type(was)=="number"and was>0 then
object[field]=was*a
wrote=true
end
end
return wrote
end
function G.land_signed_height(yk)if type(yk)~="number"then return yk end
local size=T
if size~=nil and type(size.y)=="number"and size.y<0 then
return-N(yk)end
return yk
end
G.BODY_LISTS={OBJ_LIST_GENACTOR,OBJ_LIST_PUSHABLE,OBJ_LIST_DESTRUCTIVE}G.BODY_BEHAVIOURS={"bhvMrIBody","bhvSmallWhomp","bhvWhompKingBoss","bhvEyerokHand",}
function G.land_body_ids()if G.bodyIds~=nil then return G.bodyIds end
local sS={}for _,name in ipairs(G.BODY_BEHAVIOURS)do
local id=_G["id_"..name]if type(id)=="number"then sS[#sS+1]=id end
end
G.bodyIds=sS
return sS
end
function G.land_is_body(object)if object==nil then return false end
if type(get_object_list_from_behavior)=="function"then
local ok,list=pcall(function()return get_object_list_from_behavior(object.behavior)end)if ok and type(list)=="number"then
for _,vh in ipairs(G.BODY_LISTS)do
if vh~=nil and list==vh then return true end
end
end
end
if obj_has_behavior_id==nil then return false end
for _,id in ipairs(G.land_body_ids())do
local ok,is=pcall(obj_has_behavior_id,object,id)if ok and is~=0 and is~=false and is~=nil then return true end
end
return false
end
function G.land_height_factor()
local size=T
if(G.landShaped or 0)<=0 or size==nil or size.refused then return 1.0 end
if type(size.y)~="number"or size.y==0 then return 1.0 end
return N(size.y)end
local function ae(object,KJ,KK,KL,kept)if not kept and G.land_is_body(object)then return false end
local header=object.header
local sT=header~=nil and header.gfx or nil
local was=sT~=nil and sT.scale or nil
local Ff,Fg,Fh=1.0,1.0,1.0
if was~=nil and type(was.x)=="number"and type(was.y)=="number"and type(was.z)=="number"then
Ff,Fg,Fh=was.x,was.y,was.z
end
obj_scale_xyz(object,Ff*KJ,Fg*KK,Fh*KL)
local now=sT~=nil and sT.scale or nil
if now~=nil then G.landSizedAt[object]=now.x end
return true
end
G.landSizedAt=setmetatable({},{__mode="k"})
function G.loaded_size()if(G.landShaped or 0)<=0 then return nil end
return T
end
function G.land_was_sized(object)if object==nil then return false end
local was=G.landSizedAt[object]if was==nil then return false end
local vi=G.slot_of(object)
local size=vi~=nil and vi.scale or nil
return size~=nil and size.x==was
end
function G.land_attach_offset(dx,dy,dz,Fi,Fj,Fk)if type(dx)~="number"or type(dy)~="number"or type(dz)~="number"or type(Fi)~="number"or type(Fj)~="number"or type(Fk)~="number"then
return nil
end
return dx*N(Fi),dy*Fj,dz*N(Fk)end
G.landFixtures=0
G.landFixtureRefused=0
function G.land_attach_size(object,KM,KN,KO)if object==nil then return false end
if obj_scale_xyz==nil then return false end
local ok,yl=pcall(ae,object,KM,KN,KO)if not ok or yl==false then return false end
G.landFixtures=(G.landFixtures or 0)+1
return true
end
G.LAND_FIXTURES={}for _,id in ipairs({id_bhvClockMinuteHand,id_bhvClockHourHand,id_bhvDecorativePendulum})do
if id~=nil then
G.LAND_FIXTURES[#G.LAND_FIXTURES+1]=id
end
end
function G.land_fixture_object(object,KP,KQ,KR)if object==nil then return false end
if obj_has_behavior_id==nil then return false end
local mY=false
for _,id in ipairs(G.LAND_FIXTURES)do
local ok,is=pcall(obj_has_behavior_id,object,id)if ok and is~=0 and is~=false and is~=nil then
mY=true
break
end
end
if not mY then return false end
if not G.land_attach_size(object,KP,KQ,KR)then
G.landFixtureRefused=(G.landFixtureRefused or 0)+1
return false
end
return true
end
G.landBombRefused=0
function G.land_bomb_refuse(object)if object==nil then return false end
if obj_has_behavior_id==nil or id_bhvBowserBomb==nil then return false end
local ok,is=pcall(obj_has_behavior_id,object,id_bhvBowserBomb)if not(ok and is~=0 and is~=false and is~=nil)then return false end
G.landBombRefused=(G.landBombRefused or 0)+1
return true
end
local fR=OBJ_FLAG_30 or 0x40000000
local mh={"hitboxRadius","hurtboxRadius"}
local mi={"hitboxHeight","hurtboxHeight","hitboxDownOffset"}
local function bC(object)if object==nil then return false end
local ok,flags=pcall(function()return object.oFlags end)if not(ok and type(flags)=="number")then return false end
return flags&fR~=0
end
G.land_engine_hitbox=bC
G.landPressed=0
local function bS(object,fields,eu)if G.landLiveOn and type(eu)=="number"and eu>0 then
local jE=false
for _,field in ipairs(fields)do
local ok,did=pcall(G.land_live_field,object,field,eu)if ok and did then jE=true end
end
return jE
end
if type(eu)~="number"or not(eu>1.0)then return false end
local wrote=false
for _,field in ipairs(fields)do
local ok,did=pcall(function()
local was=object[field]if type(was)~="number"or not(was>0)then return false end
object[field]=was*eu
return true
end)if ok and did then wrote=true end
end
return wrote
end
G.PIPE_MOUTH=102
G.PIPE_TRIGGER=50
function G.pipe_trigger(kR)if type(kR)~="number"or not(kR>1.0)then return nil end
return G.PIPE_MOUTH*kR-(G.PIPE_MOUTH-G.PIPE_TRIGGER)end
function G.land_is_pipe(object)if obj_has_behavior_id==nil or id_bhvWarpPipe==nil then return false end
local ok,yes=pcall(function()return obj_has_behavior_id(object,id_bhvWarpPipe)~=0
end)return ok and yes==true
end
local function bD(object,Fl,KS,Fm)if object==nil then return false end
if G.land_is_body(object)then return false end
if bC(object)then return false end
local wrote=false
if bS(object,mh,P(Fl,Fm))then
wrote=true
local Fn=P(Fl,Fm)if G.landLiveOn and G.liveNowT~=nil then Fn=G.live_axes("w",G.liveNowT)end
local ko=G.land_is_pipe(object)and G.pipe_trigger(Fn)or nil
if ko~=nil then
pcall(function()if ko>(tonumber(object.hitboxRadius)or 0)then
object.hitboxRadius=ko
G.land_live_note(object,"hitboxRadius",ko)end
end)end
end
if bS(object,mi,KS)then wrote=true end
if wrote then G.landPressed=(G.landPressed or 0)+1 end
return wrote
end
G.land_hitbox_object=bD
do
local pv=INTERACT_WARP or 0x2000
G.landWarped=0
local function hl(object,Fo,Fp,Fq)if object==nil then return false end
if aC(object)then return false end
local ok,kind=pcall(function()return object.oInteractType end)if not(ok and type(kind)=="number")then return false end
if kind&pv==0 then return false end
local wrote=bD(object,Fo,Fp,Fq)if br(object,P(Fo,Fp,Fq))then wrote=true end
if wrote then G.landWarped=(G.landWarped or 0)+1 end
return wrote
end
G.land_warp_object=hl
end
do
local pw=OBJ_FLAG_COMPUTE_DIST_TO_MARIO or(1<<6)
local px=OBJ_FLAG_ACTIVE_FROM_AFAR or(1<<7)
local kS=-1
G.landCulled=0
G.landCullRefused=0
local function hm(object,KT,KU,KV)if object==nil then return false end
if aC(object)then return false end
local ok,flags=pcall(function()return object.oFlags end)if not(ok and type(flags)=="number")then return false end
if flags&pw==0 then return false end
if flags&px~=0 then return false end
local Bk,room=pcall(function()return object.oRoom end)if not(Bk and type(room)=="number")then return false end
if room~=kS then return false end
if not br(object,P(KT,KU,KV))then
G.landCullRefused=(G.landCullRefused or 0)+1
return false
end
G.landCulled=(G.landCulled or 0)+1
return true
end
G.land_cull_object=hm
end
local dr=0x4000
local fS=0x10000
local function aZ(object)if object==nil then return false end
if obj_has_behavior_id==nil or id_bhvStaticObject==nil then
return false
end
local ok,is=pcall(function()return obj_has_behavior_id(object,id_bhvStaticObject)~=0
end)return ok and is
end
G.land_is_static_geometry=aZ
function G.land_static_axes(object,Fr,Fs,Ft)if object==nil then return nil end
local sU,yaw,vj=object.oFaceAnglePitch,object.oFaceAngleYaw,object.oFaceAngleRoll
if type(sU)~="number"or type(yaw)~="number"or type(vj)~="number"then return nil end
if sU%fS~=0 or vj%fS~=0 then return nil end
local turn=yaw%fS
if turn==0 or turn==2*dr then
return Fr,Fs,Ft
end
if turn==dr or turn==3*dr then
return Ft,Fs,Fr
end
return nil
end
G.LAND_BACKDROPS={"E_MODEL_TTM_BLUE_SMILEY","E_MODEL_TTM_YELLOW_SMILEY","E_MODEL_TTM_STAR_SMILEY","E_MODEL_TTM_MOON_SMILEY"}
function G.land_is_backdrop(object)if object==nil or obj_has_model_extended==nil then return false end
for _,name in ipairs(G.LAND_BACKDROPS)do
local id=_G[name]if id~=nil then
local ok,is=pcall(obj_has_model_extended,object,id)if ok and is~=0 and is~=false and is~=nil then return true end
end
end
return false
end
function G.land_put_by_mod(object)if object==nil then return false end
local flags=tonumber(object.coopFlags)or 0
return OF.util.has_flag(flags,COOP_OBJ_FLAG_LUA or 0x2)or OF.util.has_flag(flags,COOP_OBJ_FLAG_NETWORK or 0x1)end
G.landBred=setmetatable({},{__mode="k"})
function G.land_own(object)if object~=nil and G.landBred[object]then return true end
return object~=nil and not G.land_put_by_mod(object)end
local function bE(object,KW,KX,KY)if obj_scale_xyz==nil then return false end
if not aZ(object)then return false end
if G.land_put_by_mod(object)then return false end
if G.land_is_backdrop(object)then return false end
if G.land_is_static_cloud(object)then return false end
if(tonumber(object.oFaceAnglePitch)or 1)==0 and(tonumber(object.oFaceAngleRoll)or 1)==0
and G.land_exact_mesh(object)then return true end
local Fu,KZ,K_=G.land_static_axes(object,KW,KX,KY)if Fu==nil then return false end
ae(object,Fu,G.land_signed_height(KZ),K_)return true
end
G.land_static_object=bE
function G.land_is_static_cloud(object)if not aZ(object)then return false end
local Fv=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return Fv~=nil and LEVEL_TOTWC~=nil and Fv.currLevelNum==LEVEL_TOTWC
end
local function ev(object)return G.land_is_body(object)or G.land_is_kept(object)or G.land_is_reachable(object)or G.land_is_backdrop(object)or G.land_is_static_cloud(object)end
function G.land_keeps_size(object)if object==nil then return false end
if G.liveMemoOn then return G.live_is(object,"keeps",ev)end
return ev(object)end
function G.land_keep_axes(K0,K1,K2)return ad(1.0,K0),ad(1.0,K1),ad(1.0,K2)end
do
local function hn(object,K3,K4,K5)if obj_scale_xyz==nil or object==nil then return false end
if not G.land_keeps_size(object)then return false end
if G.land_was_sized(object)then return false end
local ym,yn,yo=G.land_keep_axes(K3,K4,K5)if ym==1.0 and yn==1.0 and yo==1.0 then return false end
ym,yn,yo=G.land_grow_axes(object,ym,yn,yo)return ae(object,ym,yn,yo,true)end
G.land_keep_object=hn
end
function G.land_is_purple_switch(object)for _,name in ipairs({"id_bhvFloorSwitchGrills","id_bhvFloorSwitchHardcodedModel","id_bhvFloorSwitchAnimatesObject","id_bhvFloorSwitchHiddenObjects"})do
local id=_G[name]if id~=nil and obj_has_behavior_id(object,id)~=0 then return true end
end
return false
end
function G.land_grow_refused(object)if object==nil or obj_has_behavior_id==nil then return false end
local ok,refused=pcall(function()return(id_bhvToxBox~=nil and obj_has_behavior_id(object,id_bhvToxBox)~=0)or(id_bhvSpindel~=nil and obj_has_behavior_id(object,id_bhvSpindel)~=0)or(id_bhvControllablePlatformSub~=nil
and obj_has_behavior_id(object,id_bhvControllablePlatformSub)~=0)or G.land_is_purple_switch(object)end)return(ok and refused==true)or G.land_is_body(object)or G.land_is_kept(object)end
G.LAND_KEPT={"bhvBreakableBox","bhvExclamationBox","bhvMessagePanel","bhvSignOnWall","bhvCapSwitch","bhvCapSwitchBase"}
function G.land_is_kept(object)if object==nil or obj_has_behavior_id==nil then return false end
for _,name in ipairs(G.LAND_KEPT)do
local id=_G["id_"..name]if id~=nil then
local ok,is=pcall(obj_has_behavior_id,object,id)if ok and is~=0 and is~=false and is~=nil then return true end
end
end
return false
end
G.LAND_TURNING={"bhvRotatingPlatform","bhvWfRotatingWoodenPlatform","bhvLllRotatingHexagonalPlatform","bhvLllRotatingHexagonalRing","bhvLllRotatingBlockWithFireBars","bhvTTCCog","bhvTTCRotatingSolid","bhvMerryGoRound","bhvFerrisWheelAxle"}
function G.land_grow_axes(object,vk,yp,vl)if vk==vl or object==nil then return vk,yp,vl end
local turning=false
if obj_has_behavior_id~=nil then
for _,name in ipairs(G.LAND_TURNING)do
local id=_G["id_"..name]if id~=nil and obj_has_behavior_id(object,id)~=0 then turning=true end
end
end
local yaw=tonumber(object.oFaceAngleYaw)or 0
local turn=yaw%0x10000
if not turning and(turn==0 or turn==0x8000)then return vk,yp,vl end
if not turning and(turn==0x4000 or turn==0xC000)then return vl,yp,vk end
local vm=U(vk*vl)return vm,yp,vm
end
G.exactPos=setmetatable({},{__mode="k"})G.LAND_ALONG_X={"bhvDoor","bhvDoorWarp","bhvStarDoor","bhvFloorTrapInCastle"}G.exactRec=setmetatable({},{__mode="k"})do
local Fw={x=1.0,y=1.0,z=1.0}
local Bl={}
local function pz(object,names)for _,name in ipairs(names)do
local id=_G["id_"..name]if id~=nil and obj_has_behavior_id(object,id)~=0 then return true end
end
return false
end
function G.exact_totals()if G.landLiveOn then
local was,now=G.liveWasT,G.liveNowT
if type(was)~="table"or type(now)~="table"then return nil end
local Fx,Fy,Fz=G.land_loaded()
local c=Bl
if c.was~=was or c.now~=now or c.wx~=was.x or c.wy~=was.y or c.wz~=was.z
or c.nx~=now.x or c.ny~=now.y or c.nz~=now.z
or c.lx~=Fx or c.ly~=Fy or c.lz~=Fz then
c.was,c.now,c.wx,c.wy,c.wz=was,now,was.x,was.y,was.z
c.nx,c.ny,c.nz,c.lx,c.ly,c.lz=now.x,now.y,now.z,Fx,Fy,Fz
c.from={x=was.x,y=was.y,z=was.z}c.to={x=now.x,y=now.y,z=now.z}end
return c.from,c.to
end
if T==nil then return nil end
return Fw,T
end
function G.land_exact_mesh(object)if obj_scale_xyz==nil or obj_has_behavior_id==nil then return false end
local from,now=G.exact_totals()if from==nil then return false end
local sV=object.header~=nil and object.header.gfx or nil
local size=sV~=nil and sV.scale or nil
if size==nil or type(size.x)~="number"then return false end
local bs=G.exactRec[object]if bs~=nil and(bs.wx~=size.x or bs.wy~=size.y or bs.wz~=size.z)then bs=nil end
if bs==nil then
if from.x~=1.0 or from.y~=1.0 or from.z~=1.0 then return false end
bs={sx=size.x,sy=size.y,sz=size.z,face=tonumber(object.oFaceAngleYaw)or 0,move=tonumber(object.oMoveAngleYaw),axis=pz(object,G.LAND_ALONG_X)and"x"or"z",turning=pz(object,G.LAND_TURNING)or(tonumber(object.oAngleVelYaw)or 0)~=0}bs.lastFace,bs.lastMove=bs.face,bs.move
G.exactRec[object]=bs
end
if not bs.turning and(object.oFaceAngleYaw~=bs.lastFace
or(bs.move~=nil and object.oMoveAngleYaw~=bs.lastMove))then
bs.turning=true
end
local K6,K7,K8,face,move=OF.scaler.mesh_at(bs,now)obj_scale_xyz(object,K6,K7,K8)if not bs.turning then
object.oFaceAngleYaw=face
if move~=nil then object.oMoveAngleYaw=move end
if sV.angle~=nil then sV.angle.y=face end
bs.lastFace,bs.lastMove=object.oFaceAngleYaw,object.oMoveAngleYaw
end
bs.wx,bs.wy,bs.wz=size.x,size.y,size.z
G.landSizedAt[object]=size.x
return true
end
end
local function bh(object,vo,vp,vq)if not aC(object)then return false end
if G.land_was_sized(object)then return false end
if G.land_grow_refused(object)then return false end
local exact=G.land_exact_mesh(object)vo,vp,vq=G.land_grow_axes(object,vo,vp,vq)if not exact then ae(object,vo,G.land_signed_height(vp),vq)end
br(object,P(vo,vp,vq))bD(object,vo,vp,vq)return true
end
G.land_reach_grow=br
local nq=INTERACT_POLE or 0x40
local gW=100.0
local function bt(object)if object==nil then return false end
local ok,kind=pcall(e_,object,"oInteractType")if not(ok and type(kind)=="number")then return false end
return kind&nq~=0
end
G.land_is_climbed=bt
function G.climb_height(was,FA)if type(was)~="number"or type(FA)~="number"then return nil end
if not(was>0)then return nil end
local now=was*FA
if now<gW then now=gW end
return now
end
G.landClimbed=0
G.landClimbStubs=0
local nr={"hitboxDownOffset"}G.CLIMB_TRUNK=16.0
function G.climb_side(t)if type(t)~="table"then return nil end
return ad(N(t.x or 1),N(t.z or 1))end
function G.climb_radius(built,s)if type(built)~="number"or type(s)~="number"or not(built>0)then return nil end
if not(s>1.0)then return built end
return built+G.CLIMB_TRUNK*(s-1.0)end
function G.climb_radius_base(was,s)if type(was)~="number"or type(s)~="number"then return was end
if not(s>1.0)then return was end
local base=was-G.CLIMB_TRUNK*(s-1.0)if not(base>0)then return was end
return base
end
G.LAND_SHAFTS={"bhvDddMovingPole","bhvGiantPole"}
function G.land_is_shaft(object)if object==nil or obj_has_behavior_id==nil then return false end
for _,name in ipairs(G.LAND_SHAFTS)do
local id=_G["id_"..name]if id~=nil then
local ok,is=pcall(obj_has_behavior_id,object,id)if ok and is~=0 and is~=false and is~=nil then return true end
end
end
return false
end
local function a6(object,FB,yq,FC)if not bt(object)then return false end
if G.land_was_sized(object)then return false end
local wrote=false
local sW=G.land_is_shaft(object)if obj_scale_xyz~=nil then
local wide,vr=FB,FC
if sW then wide,vr=1.0,1.0 end
ae(object,wide,yq,vr)end
if bC(object)then
if wrote then G.landClimbed=(G.landClimbed or 0)+1 end
return wrote
end
local ok,high=pcall(function()return object.hitboxHeight end)if ok then
local now
local uD,after=nil,nil
if G.landLiveOn and type(high)=="number"and high>0 then
uD,after=G.land_live_base(object,"hitboxHeight",high)end
if uD~=nil then
now=after==1.0 and uD.base or G.climb_height(uD.base,after)uD.last=now
else
now=G.climb_height(high,yq)end
if now~=nil and now~=high then
object.hitboxHeight=now
wrote=true
end
if uD==nil and type(high)=="number"and high>0 and now~=nil
and now>high*yq then
G.landClimbStubs=(G.landClimbStubs or 0)+1
end
end
if not sW then
local FD,r=pcall(function()return object.hitboxRadius end)if FD and type(r)=="number"and r>0 then
local want
if G.landLiveOn and G.liveNowT~=nil then
local Bm=G.land_live_base(object,"hitboxRadius",r)if Bm~=nil then
want=G.climb_radius(Bm.base,G.climb_side(G.liveNowT))Bm.last=want
end
else
want=G.climb_radius(r,ad(FB,FC))end
if want~=nil and want~=r then
object.hitboxRadius=want
wrote=true
end
end
end
if bS(object,nr,yq)then wrote=true end
if wrote then G.landClimbed=(G.landClimbed or 0)+1 end
return wrote
end
G.land_climb_object=a6
do
local j3=50.0
local function j4(object)if object==nil then return false end
if obj_has_behavior_id==nil or id_bhvYellowBall==nil then return false end
local ok,Bn=pcall(function()return obj_has_behavior_id(object,id_bhvYellowBall)~=0
end)if not(ok and Bn)then return false end
local ew=object.parentObj
if ew==nil then return false end
if not bt(ew)then return false end
local read,FE,py,FF,high=pcall(function()return ew.oPosX,ew.oPosY,ew.oPosZ,ew.hitboxHeight
end)if not read then return false end
if type(FE)~="number"or type(py)~="number"or type(FF)~="number"or type(high)~="number"then return false end
object.oPosX,object.oPosY,object.oPosZ=FE,py+high+j3,FF
local header=object.header
local Ay=header~=nil and header.gfx or nil
local at=Ay~=nil and Ay.pos or nil
if at~=nil and type(at.x)=="number"and type(at.y)=="number"and type(at.z)=="number"then
at.x,at.y,at.z=object.oPosX,object.oPosY,object.oPosZ
end
G.landPoleTops=(G.landPoleTops or 0)+1
return true
end
G.land_pole_top=j4
end
G.landPoleTops=0
local function cv(object)if object==nil then return false end
local ok,vs=pcall(function()return obj_has_behavior_id(object,id_bhvPlatformOnTrack)~=0
end)return ok and vs
end
G.land_is_pathed=cv
local function bT(object,vt,whole)if object==nil or vt==1.0 then return false end
local ok,wrote=pcall(function()
local kT=object.oHomeY
if type(kT)~="number"then return false end
local i0=nil
if obj_has_behavior_id(object,id_bhvTTCElevator)~=0 then
i0="oTTCElevatorPeakY"elseif obj_has_behavior_id(object,id_bhvTTCPitBlock)~=0 then
i0="oTTCPitBlockPeakY"end
if i0~=nil then
local was=object[i0]if type(was)~="number"then return false end
if whole then
object[i0]=vt*was
else
object[i0]=kT+vt*(was-kT)end
return true
end
local function is(id)return id~=nil and obj_has_behavior_id(object,id)~=0 end
if not(is(id_bhvRrElevatorPlatform)or is(id_bhvHmcElevatorPlatform)or is(id_bhvMeshElevator)or is(id_bhvAnotherElavator))then
return false
end
local low,high=object.oElevatorUnkF4,object.oElevatorUnkF8
if type(low)~="number"or type(high)~="number"then return false end
if whole or low~=kT then low=vt*low end
if whole or high~=kT then high=vt*high end
object.oElevatorUnkF4=low
object.oElevatorUnkF8=high
object.oElevatorUnkFC=(low+high)/2
return true
end)if not(ok and wrote)then return false end
G.landReached=(G.landReached or 0)+1
return true
end
G.land_reach_object=bT
local c1=1
G.landTravel=0
G.landTravelRefused=0
local function kU(yaw,Bo,Bp)if type(yaw)~="number"then return P(Bo,Bp)end
local FG,FH=coss(yaw)*Bo,sins(yaw)*Bp
local length=U(FG*FG+FH*FH)if length<=0.0 then return P(Bo,Bp)end
return length
end
do
local function i1(yaw,Bq,Br)if type(yaw)~="number"then return P(Bq,Br)end
local FI,FJ=sins(yaw)*Bq,coss(yaw)*Br
local length=U(FI*FI+FJ*FJ)if length<=0.0 then return P(Bq,Br)end
return length
end
G.land_travel_forward=i1
local jF=41
local pA=5.0
local pB=(10.0*jF+pA)/10.0
local kV=1-jF
local function mj(Bs,pC)
local want=R(Bs*pC+pB*(pC-1.0)+0.5)if want<kV then return kV,false end
return want,true
end
G.land_thwomp_rise=mj
local function mk(yr,speed)return(1+R(yr/speed))*2+1
end
G.land_tower_cycle=mk
end
local function bF(object,Bt,vu,Bu)if object==nil then return false end
if Bt==1.0 and vu==1.0 and Bu==1.0 then return false end
local ok,wrote=pcall(function()if obj_has_behavior_id(object,id_bhvCheckerboardPlatformSub)~=0 then
local frames=object.oCheckerBoardPlatformUnkFC
if type(frames)~="number"then return false end
local want=R(frames*vu+0.5)if want<c1 then want=c1 end
object.oCheckerBoardPlatformUnkFC=want
local sX=object.areaTimerDuration
if type(sX)=="number"and sX==132+frames*2 then
object.areaTimerDuration=132+want*2
end
local turn=object.oCheckerBoardPlatformUnk1AC
if type(turn)=="number"and turn~=0 then
object.oCheckerBoardPlatformUnk1AC=turn*vu
end
return true
end
if obj_has_behavior_id(object,id_bhvSlidingPlatform2)~=0 then
local length=object.oBackAndForthPlatformPathLength
if type(length)~="number"or length==0 then return false end
local dir=object.oBackAndForthPlatformDirection
local kW
if type(dir)=="number"and dir~=0.0 then
kW=vu
else
kW=kU(object.oMoveAngleYaw,Bt,Bu)end
object.oBackAndForthPlatformPathLength=length*kW
return true
end
if obj_has_behavior_id(object,id_bhvThwomp)~=0
or obj_has_behavior_id(object,id_bhvThwomp2)~=0
or obj_has_behavior_id(object,id_bhvGrindel)~=0 then
local q5=object.oBehParams2ndByte
if type(q5)~="number"then return false end
local want,exact=G.land_thwomp_rise(q5,vu)if want==q5 then return false end
object.oBehParams2ndByte=want
if not exact then
G.landTravelRefused=(G.landTravelRefused or 0)+1
return false
end
return true
end
if obj_has_behavior_id(object,id_bhvWfSlidingTowerPlatform)~=0 then
local kp=object.oPlatformUnk110
local speed=object.oPlatformUnk10C
if type(kp)~="number"or kp==0.0 then return false end
if type(speed)~="number"or speed==0.0 then return false end
local want=kp*G.land_travel_forward(object.oMoveAngleYaw,Bt,Bu)object.oPlatformUnk110=want
local sY=object.areaTimerDuration
if type(sY)=="number"and sY==G.land_tower_cycle(kp,speed)then
object.areaTimerDuration=G.land_tower_cycle(want,speed)end
return true
end
if obj_has_behavior_id(object,id_bhvHorizontalGrindel)~=0 then
G.landTravelRefused=(G.landTravelRefused or 0)+1
return false
end
return false
end)if not(ok and wrote)then return false end
G.landTravel=(G.landTravel or 0)+1
return true
end
G.land_travel_object=bF
do
G.landMotion=0
G.landMotionRefused=0
local function al()if(G.landShaped or 0)<=0 then return false end
local size=T
if size==nil or size.refused then return false end
local ys,yt,yu=size.x,size.y,size.z
if type(ys)~="number"or type(yt)~="number"or type(yu)~="number"then return false end
if ys==1.0 and yt==1.0 and yu==1.0 then return false end
if ys==0.0 or yt==0.0 or yu==0.0 then return false end
return true,ys,yt,yu
end
G.land_size_now=al
local function O()if(G.landShaped or 0)<=0 then return false end
local size=T
if size==nil then return false end
local yv,yw,yx=size.x,size.y,size.z
if type(yv)~="number"or type(yw)~="number"or type(yx)~="number"then return false end
if yv==1.0 and yw==1.0 and yx==1.0 then return false end
if yv==0.0 or yw==0.0 or yx==0.0 then return false end
return true,yv,yw,yx
end
local function aa()
local ok,K9,La,Lb=O()if not ok then return false end
return true,N(K9),N(La),N(Lb)end
local dt=1.0
local fT=1
local ex=3
local function cS(object)
local ok,Lc,FK,Ld=O()if not ok then return false end
local Le,Lf=N(Lc),N(Ld)
local hN=object.parentObj
if hN==nil then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local Bv=object.oParentRelativePosX
local FL=object.oParentRelativePosY
local Bw=object.oParentRelativePosZ
local sZ=object.oFaceAnglePitch
local vv=object.oFaceAngleRoll
local yaw=object.oFaceAngleYaw
if type(Bv)~="number"or type(FL)~="number"or type(Bw)~="number"or type(yaw)~="number"or(type(sZ)=="number"and sZ~=0)or(type(vv)=="number"and vv~=0)then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local s,c=sins(yaw),coss(yaw)
local FM=Bv*c+Bw*s
local FN=FL
local FO=Bw*c-Bv*s
local Bx,py,By=hN.oPosX,hN.oPosY,hN.oPosZ
local FP,FQ,FR=object.oPosX,object.oPosY,object.oPosZ
if type(Bx)~="number"or type(py)~="number"or type(By)~="number"or type(FP)~="number"or type(FQ)~="number"or type(FR)~="number"then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
if N((FP-Bx)-FM)>dt
or N((FQ-py)-FN)>dt
or N((FR-By)-FO)>dt then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
object.oPosX=Bx+FM*Le
object.oPosY=py+FN*FK
object.oPosZ=By+FO*Lf
if FK<0.0 then
local Az=object.oAction
if Az==fT then
object.oAction=ex
elseif Az==ex then
object.oAction=fT
end
end
object.oHomeX,object.oHomeY,object.oHomeZ=object.oPosX,object.oPosY,object.oPosZ
G.landMotion=(G.landMotion or 0)+1
return true
end
G.land_stagger_plate=cS
local c2=62
local hO=61
local ey=2
local function dc(vw)
local vx=R(c2*vw+0.5)if vx<ey then return ey,false end
return vx,true
end
local function cd(object)
local ok,Lg,_,Lh=aa()if not ok then return false end
local ez=object.oAction
if type(ez)~="number"then return false end
if ez~=object.oPrevAction then return false end
local kX
if ez==2 or ez==4 then
kX=Lg
elseif ez==1 or ez==3 then
kX=Lh
else
return false
end
local vy=dc(kX)if vy==c2 then return false end
local count=object.oSubAction
if type(count)~="number"then count=0 end
count=count+1
object.oSubAction=count
object.oTimer=R(count*hO/(vy-1))-1
return true
end
G.land_square_leg=cd
function G.land_tower_child(object,Li,Lj,Lk)if object==nil or obj_has_behavior_id==nil then return false end
local ok,yy=pcall(function()return(id_bhvWfSolidTowerPlatform~=nil
and obj_has_behavior_id(object,id_bhvWfSolidTowerPlatform)~=0)or(id_bhvWfSlidingTowerPlatform~=nil
and obj_has_behavior_id(object,id_bhvWfSlidingTowerPlatform)~=0)or(id_bhvWfElevatorTowerPlatform~=nil
and obj_has_behavior_id(object,id_bhvWfElevatorTowerPlatform)~=0)end)if not(ok and yy)then return false end
local hP=object.parentObj
if hP==nil then return false end
local FS,by,FT=hP.oPosX,hP.oPosY-300.0,hP.oPosZ
object.oPosX=FS+(object.oPosX-FS)*Li
object.oPosY=by+(object.oPosY-by)*Lj
object.oPosZ=FT+(object.oPosZ-FT)*Lk
return true
end
function G.land_tower_group_init(object)
local ok,_,yz=aa()if not ok or type(yz)~="number"or yz<=0 or yz==1.0 then return false end
local base=object.oPosY-300.0
object.oHomeY=base+(300.0-1000.0)*yz+1000.0
return true
end
G.land_square_leg_frames=dc
function G.land_square_child(object,Ll,Lm)if object==nil or obj_has_behavior_id==nil or id_bhvSquarishPathMoving==nil then
return false
end
if obj_has_behavior_id(object,id_bhvSquarishPathMoving)==0 then return false end
local kY=object.parentObj
if kY==nil then return false end
local kZ=307
local q6=kZ*2
local function pD(p,corner,f)
local AA=p-corner
local sides=R(AA/q6+0.5)return corner+sides*q6*f+(AA-sides*q6)end
object.oPosX=pD(object.oPosX,kY.oPosX-kZ,Ll)object.oPosZ=pD(object.oPosZ,kY.oPosZ-kZ,Lm)return true
end
local function ho(object)
local ok,Ln,_,Lo=aa()if not ok then return false end
local _,vz=dc(Ln)
local _,vA=dc(Lo)if vz and vA then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return cd(object)end
local jG=0x100
local fz=0x4000
local function jH(vB)
local want=jG/vB
if want>fz then return fz,false end
return want,true
end
local function aY(object)
local ok,_,FU,_=aa()if not ok then return false end
if FU==1.0 then return false end
local t=object.oPlatformTimer
if type(t)~="number"then return false end
local step=jH(FU)object.oPlatformTimer=R(t-jG+step+0.5)return true
end
G.land_swing_platform=aY
local function dR(object)
local ok,_,Lp,_=aa()if not ok then return false end
local _,exact=jH(Lp)if exact then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return aY(object)end
local pE=300.0
local function dS(object)
local ok,_,Lq,_=O()if ok then
local s0=object.oBehParams2ndByte
local yA=object.oTimer
local y=object.oPosY
if type(s0)=="number"and s0~=0 and yA==0
and type(y)=="number"then
object.oPosY=y-pE*(Lq-1.0)end
end
return dR(object)end
G.land_swing_drop=dS
local function J(id,vC,vD,i2)if id==nil then return false end
if type(hook_behavior)~="function"then return false end
if i2==nil then i2=OBJ_LIST_SURFACE end
hook_behavior(id,i2,false,vC,vD)return true
end
J(id_bhvCheckerboardPlatformSub,cS,nil)J(id_bhvSquarishPathMoving,ho,cd)J(id_bhvBitfsSinkingPlatforms,dR,aY)J(id_bhvBitfsSinkingCagePlatform,dS,aY)do
local du=150.0
local cT=530.0
local bp=30.0
local u0=0
local c3=1
local dT=2
local dv=3
local k_={[c3]=15,[dT]=60,[dv]=90}
local function gX(k0,m,large)if k0==c3 then
return ad(du,bp+25.0*m)elseif k0==dT then
return ad(cT,du+(large and 10.0 or 40.0)*m)elseif k0==dv then
return P(bp,cT-10.0*m)end
return bp
end
G.land_bomp_offset=gX
local function c4(object,base,Bz)if Bz==1.0 then return false end
local hQ=object.oAction
if type(hQ)~="number"then return false end
local large=obj_has_behavior_id~=nil and id_bhvLargeBomp~=nil
and obj_has_behavior_id(object,id_bhvLargeBomp)~=0
local gC=P(Bz,1.0)
local m
if hQ~=object.oPrevAction then
m=1.0/gC
elseif gC>1.0 and k_[hQ]~=nil then
local n=(tonumber(object.oSubAction)or 0)+1
object.oSubAction=n
m=(n+1)/gC
object.oTimer=R(n/gC)-1
else
m=(tonumber(object.oTimer)or 0)+2
end
object.oForwardVel=0.0
object.oPosX=base+gX(hQ,m,large)*Bz
return true
end
local function bM(object)
local ok,Lr=aa()if not ok then return false end
local base=object.oSmallBompInitX
if type(base)~="number"then return false end
return c4(object,base,N(Lr))end
function G.land_bomp_cycle(vE)if type(vE)~="number"or vE<=1.0 then return 168 end
return math.ceil(15*vE)+math.ceil(60*vE)+math.ceil(90*vE)+3
end
local function b2(object)
local ok,Ls=aa()if not ok then return end
if object.areaTimerDuration==168 then
object.areaTimerDuration=G.land_bomp_cycle(N(Ls))end
end
local function e1(object)if aa()then
b2(object)G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return bM(object)end
local function e2(object)if aa()then
object.oSmallBompInitX=object.oPosX
b2(object)G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return bM(object)end
G.land_bomp_correct=c4
J(id_bhvSmallBomp,e1,bM,OBJ_LIST_SURFACE)J(id_bhvLargeBomp,e2,bM,OBJ_LIST_SURFACE)end
do
local jI=1000.0
local q7=256.0
local q8=3.0
local i3,j5=4,7
function G.land_tox_scale()
local ok,Lt,_,Lu=aa()if not ok then return nil end
local s=ad(N(Lt),N(Lu))if s==1.0 or s<=0 then return nil end
return s
end
local function j6(object)
local s=G.land_tox_scale()if s==nil then return false end
ae(object,s,s,s)
local vF=q7*(s-1.0)object.oHomeY=object.oHomeY+vF
object.oPosY=object.oPosY+vF
object.oCollisionDistance=0.0
G.landMotion=(G.landMotion or 0)+1
return true
end
function G.land_tox_loop(object)if type(load_object_collision_model)~="function"then return false end
local s=G.land_tox_scale()if s==nil then
if object.oCollisionDistance==0.0 then object.oCollisionDistance=jI end
return false
end
local ran=object.oPrevAction
if type(ran)=="number"and ran>=i3 and ran<=j5 then
object.oPosX=object.oPosX+(s-1.0)*(tonumber(object.oVelX)or 0)object.oPosZ=object.oPosZ+(s-1.0)*(tonumber(object.oVelZ)or 0)
local rest=object.oHomeY+q8
object.oPosY=rest+(object.oPosY-rest)*s
end
object.oCollisionDistance=jI*s
load_object_collision_model()object.oCollisionDistance=0.0
return true
end
J(id_bhvToxBox,j6,G.land_tox_loop,OBJ_LIST_SURFACE)end
G.landBombPending=setmetatable({},{__mode="k"})
function G.land_bomb_place(object)if object~=nil then G.landBombPending[object]=nil end
local ok,Lv,TD,Lw=O()if not ok or object==nil then return false end
local flags=tonumber(object.coopFlags)or 0
if OF.util.has_flag(flags,COOP_OBJ_FLAG_LUA or 0x2)or OF.util.has_flag(flags,COOP_OBJ_FLAG_NETWORK or 0x1)then
return false
end
if Lv==0 or Lw==0 then return false end
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
G.landBombPending[object]=true
G.land_bomb_seat(object)return true
end
G.BOMB_GAP=100.0
G.BOMB_SEAT_REACH=300.0
G.BOMB_STAND_TOP=512.0
function G.land_bomb_stand_under(object,Lx,Ly)if id_bhvStaticObject==nil or obj_get_first_with_behavior_id==nil then return nil end
local s1=60.0*P(N(Lx),N(Ly))
local stand=obj_get_first_with_behavior_id(id_bhvStaticObject)
local q9=0
while stand~=nil and q9<256 do
if N(stand.oPosX-object.oPosX)<=s1 and N(stand.oPosZ-object.oPosZ)<=s1
and stand.oPosY<object.oPosY then
return stand
end
q9=q9+1
stand=obj_get_next_with_same_behavior_id(stand)end
return nil
end
function G.land_bomb_seat(object)if object==nil or not G.landBombPending[object]then return false end
if not G.land_grown()then return false end
G.landBombPending[object]=nil
local ok,Lz,uE,LA=O()if not ok or uE<=0 or uE==1.0 then return false end
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local floor=OF.util.optional("find_floor_height",nil,x,y+200,z)
local stand=nil
if not(type(floor)=="number"and floor>-10000 and floor<=y
and(y-floor)<=G.BOMB_SEAT_REACH*uE)then
stand=G.land_bomb_stand_under(object,Lz or 1.0,LA or 1.0)floor=nil
end
local vG=stand~=nil and stand.header~=nil and stand.header.gfx or nil
local BA=vG~=nil and vG.scale~=nil and tonumber(vG.scale.y)or nil
if floor~=nil then
y=floor+(y-floor)/uE
elseif stand~=nil and BA~=nil and BA~=0 then
local top=G.BOMB_STAND_TOP
y=stand.oPosY+top*N(BA)+((y-stand.oPosY)/uE-top)else
y=y-G.BOMB_GAP*(uE-1.0)end
object.oPosY,object.oHomeY=y,y
return true
end
J(id_bhvBowserBomb,G.land_bomb_place,G.land_bomb_seat,OBJ_LIST_GENACTOR)G.BOWSER_THROWN=1
G.landBowserThrow=setmetatable({},{__mode="k"})G.BOWSER_MINE_REACH=800.0
function G.land_bowser_mine_distance(dx,dy,dz,FV,FW,LB)if FV<=0 or FW<=0 then return nil end
local x,z=dx/FV,dz/FW
local y=dy/P(1.0,LB or 1.0)return U(x*x+y*y+z*z)end
function G.land_bearing_width(x,z,FX,FY)
local drawn=U(x*x+z*z)if drawn<=0 then return ad(FX,FY)end
local FZ,F_=x/FX,z/FY
return drawn/U(FZ*FZ+F_*F_)end
function G.land_bowser_mine(object,BB,BC)if obj_get_first_with_behavior_id==nil or id_bhvBowserBomb==nil then return false end
if BB<=1.0 and BC<=1.0 then return false end
local best,s2=nil,G.BOWSER_MINE_REACH
local mine=obj_get_first_with_behavior_id(id_bhvBowserBomb)while mine~=nil do
if mine.activeFlags~=0 and mine~=object and not G.land_put_by_mod(mine)then
local LC=G.land_bearing_width(mine.oPosX,mine.oPosZ,BB,BC)
local d=G.land_bowser_mine_distance(mine.oPosX-object.oPosX,mine.oPosY-object.oPosY,mine.oPosZ-object.oPosZ,BB,BC,LC)if d~=nil and d<s2 then best,s2=mine,d end
end
mine=obj_get_next_with_same_behavior_id(mine)end
if best==nil then return false end
best.oInteractStatus=(best.oInteractStatus or 0)|(INT_STATUS_HIT_MINE or 0x00200000)object.oHealth=(object.oHealth or 0)-1
if object.oHealth<=0 then object.oAction=4 else object.oAction=12 end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and type(is_nearest_mario_state_to_object)=="function"and is_nearest_mario_state_to_object(m,object)then
OF.util.optional("network_send_object",nil,object,true)end
G.landBowserMines=(G.landBowserMines or 0)+1
return true
end
function G.land_bowser_throw(object)if object==nil then return false end
if object.oAction~=G.BOWSER_THROWN then
G.landBowserThrow[object]=nil
return false
end
if G.landBowserThrow[object]then
local ok,LD,_,LE=al()if ok and not G.land_put_by_mod(object)then
G.land_bowser_mine(object,N(LD),N(LE))end
return false
end
G.landBowserThrow[object]=true
local ok,LF,_,LG=O()if not ok or G.land_put_by_mod(object)then return false end
local F0,F1=N(LF),N(LG)if F0==1.0 and F1==1.0 then return false end
local v,yaw=tonumber(object.oForwardVel)or 0,tonumber(object.oMoveAngleYaw)or 0
if v==0 then return false end
local BD,BE=v*sins(yaw)*F0,v*coss(yaw)*F1
object.oForwardVel=math.sqrt(BD*BD+BE*BE)object.oMoveAngleYaw=atan2s(BE,BD)return true
end
G.landBowserWas=setmetatable({},{__mode="k"})
function G.land_bowser_choice(object,BF)
local was=G.landBowserWas[object]G.landBowserWas[object]=object.oAction
if was~=0 or object.oAction==0 then return false end
local w=G.land_width(object)if w==nil or type(nearest_mario_state_to_object)~="function"then return false end
local m=nearest_mario_state_to_object(object)if m==nil or m.marioObj==nil or m.playerIndex~=0 then return false end
if((object.oBowserUnkF4 or 0)&2)==0 then return false end
local d=dist_between_objects(object,m.marioObj)
local r=BF or math.random()
local arena,gY,want=object.oBehParams2ndByte,object.oAction,nil
if arena==0 then
if gY==17 and d>=1500.0 and d<1500.0*w then want=15 end
elseif arena==1 then
if(gY==7 or gY==13)and d>=1300.0 and d<1300.0*w then
want=r<0.5 and 16 or 9
elseif gY==7 or gY==13 then
local c=tonumber(object.oBowserDistToCentre)or 0
local inside=500.0*w<c and c<1500.0*w
if gY==13 and not inside then want=7
elseif gY==7 and inside and not(500.0<c and c<1500.0)and r<0.5 then want=13 end
end
elseif arena==2 then
if(object.oBowserUnk106 or 0)==0 and(gY==13 or gY==7)and d>=1000.0 and d<1000.0*w then
want=r<0.4 and 9 or(r<0.8 and 8 or 15)end
end
if want==nil or want==gY then return false end
object.oAction=want
G.landBowserWas[object]=want
OF.util.optional("network_send_object",nil,object,true)G.landBowserChoices=(G.landBowserChoices or 0)+1
return true
end
if id_bhvBowser~=nil then
J(id_bhvBowser,nil,function(object)
local yB=G.land_bowser_choice(object)return G.land_bowser_throw(object)or yB
end,OBJ_LIST_GENACTOR)end
G.POLE_PUSH=70.0
function G.land_pole_push(object)
local ok,LH,_,LI=al()if not ok or not G.land_own(object)then return false end
local s=ad(N(LH),N(LI))if not(s>1.0)then return false end
if(tonumber(object.oTimer)or 0)<=10 then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return false end
if((tonumber(m.action)or 0)&(MARIO_PUNCHING or 0x00100000))~=0 then return false end
local y=m.pos.y
local base=tonumber(object.oPosY)or 0
if not(base-10.0<y and y<base+(tonumber(object.hitboxHeight)or 0)+30.0)then return false end
local r=G.climb_radius(G.POLE_PUSH,s)
local dx,dz=m.pos.x-object.oPosX,m.pos.z-object.oPosZ
local d=U(dx*dx+dz*dz)if not(d<r)or d<=0 then return false end
m.pos.x=m.pos.x+(r-d)/r*dx
m.pos.z=m.pos.z+(r-d)/r*dz
return true
end
for _,name in ipairs({"bhvTree","bhvKoopaFlag","bhvPoleGrabbing"})do
local id=_G["id_"..name]if id~=nil then J(id,nil,G.land_pole_push,OBJ_LIST_POLELIKE)end
end
G.HIDE_INVISIBLE=0x10
function G.land_hide_far_y(object,yC)
local ok,_,LJ=al()if not ok or not G.land_own(object)then return false end
local F2=N(LJ)if not(F2>1.0)then return false end
if type(draw_distance_scalar_is_infinite)~="function"or draw_distance_scalar_is_infinite()then
return false
end
local ns=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
if ns==nil or((ns.flags or 0)&G.HIDE_INVISIBLE)==0 then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local F3=m~=nil and m.marioObj or nil
if F3==nil then return false end
local vH=type(draw_distance_scalar)=="function"and draw_distance_scalar()or 1.0
if N(object.oPosY-F3.oPosY)>=yC*vH*F2 then return false end
ns.flags=ns.flags&~G.HIDE_INVISIBLE
return true
end
function G.land_whomp_hide(object)if object==nil or object.oAction==9 then return false end
local BG=(tonumber(object.oBehParams2ndByte)or 0)~=0
return G.land_hide_far_y(object,BG and 2000.0 or 1000.0)end
for _,name in ipairs({"bhvSmallWhomp","bhvWhompKingBoss"})do
local id=_G["id_"..name]if id~=nil then J(id,nil,G.land_whomp_hide,OBJ_LIST_SURFACE)end
end
if id_bhvSLWalkingPenguin~=nil then
J(id_bhvSLWalkingPenguin,nil,function(object)return G.land_hide_far_y(object,1000.0)end,OBJ_LIST_SURFACE)end
G.GOOMBA_WAKE=500.0
G.GOOMBA_LEASH=1000.0
G.GOOMBA_FAR=25000.0
G.landGoombaWas=setmetatable({},{__mode="k"})
function G.land_vanilla_length(dx,dy,dz,LK,LL,LM)dx,dy,dz=dx/LK,dy/LL,dz/LM
return U(dx*dx+dy*dy+dz*dz)end
function G.land_far_home(object,player,jJ,BH,BI,BJ,at)
local L=G.land_vanilla_length
local yD,BK,yE=object.oPosX,object.oPosY,object.oPosZ
if at~=nil then yD,BK,yE=at.x,at.y,at.z end
local F4,LN,F5=object.oHomeX-yD,object.oHomeY-BK,object.oHomeZ-yE
if L(F4,LN,F5,BH,BI,BJ)>jJ then return 25000.0,atan2s(F5,F4)end
local s3=atan2s(player.oPosZ-yE,player.oPosX-yD)
local LO,py,LP=object.oHomeX-player.oPosX,object.oHomeY-player.oPosY,object.oHomeZ-player.oPosZ
if L(LO,py,LP,BH,BI,BJ)>jJ then return 20000.0,s3 end
return R(L(player.oPosX-yD,player.oPosY-BK,player.oPosZ-yE,BH,BI,BJ)),s3
end
function G.land_goomba_path(object,player,LQ,LR,LS,at)
local d,nt=G.land_far_home(object,player,G.GOOMBA_LEASH,LQ,LR,LS,at)if d>=G.GOOMBA_FAR then return"far",nt end
if d<G.GOOMBA_WAKE then return"chase",nt end
return"wander",nt
end
local function a_()
local r=OF.util.optional("random_u16",nil)if type(r)~="number"then r=math.random(0,0xFFFF)end
return r
end
local function ml(object)
local was=G.landGoombaWas[object]if was==nil then was={};G.landGoombaWas[object]=was end
was.act,was.rel=object.oAction,tonumber(object.oGoombaRelativeSpeed)or 0
was.timer,was.target=tonumber(object.oGoombaWalkTimer)or 0,object.oGoombaTargetYaw or 0
was.yaw,was.cool=object.oMoveAngleYaw or 0,tonumber(object.oGoombaJumpCooldown)or 0
was.wall,was.fwd=object.oGoombaTurningAwayFromWall or 0,tonumber(object.oForwardVel)or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
end
function G.land_goomba_wake(object)
local was=G.landGoombaWas[object]
local BL=G.land_goomba_decide(object,was)ml(object)return BL
end
function G.land_goomba_decide(object,was)if not G.land_own(object)then return false end
local ok,LT,LU,LV=al()if not ok then return false end
local walk,jump=GOOMBA_ACT_WALK or 0,GOOMBA_ACT_JUMP or 2
local pF=object.oAction
if pF~=walk and pF~=jump then return false end
if(tonumber(object.oGoombaTurningAwayFromWall)or 0)~=0 then return false end
if was==nil then
if pF~=walk then return false end
was={act=walk,rel=tonumber(object.oGoombaRelativeSpeed)or 0,timer=tonumber(object.oGoombaWalkTimer)or 0,target=object.oGoombaTargetYaw or 0,yaw=object.oMoveAngleYaw or 0,cool=tonumber(object.oGoombaJumpCooldown)or 0,wall=0,fwd=tonumber(object.oForwardVel)or 0}end
if was.act~=walk or(tonumber(was.wall)or 0)~=0 then return false end
if type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local LW,LX,LY=N(LT),N(LU),N(LV)
local at=was.x~=nil and was or nil
local engine=G.land_goomba_path(object,player,1.0,1.0,1.0,at)
local want,s4=G.land_goomba_path(object,player,LW,LX,LY,at)if engine==want then return false end
local target,gD,vI,pG=was.target,was.timer,was.rel,false
if want=="far"then
target=s4
gD=20+a_()%30
end
if want=="chase"then
if was.rel<=2.0 then pG=true end
target,vI=s4,20.0
else
vI=4.0/3.0
if gD~=0 then
gD=gD-1
elseif(a_()&3)~=0 or was.cool>0 then
target=was.yaw+(a_()>=0x7FFF and 1 or-1)*0x2000
gD=100+a_()%100
else
pG=true
target=was.yaw+(a_()>=0x7FFF and 1 or-1)*0x6000
end
end
target=((target+0x8000)%0x10000)-0x8000
local nu=pG and 10 or was.cool
if nu>0 then nu=nu-1 end
object.oGoombaTargetYaw,object.oGoombaWalkTimer=target,gD
object.oGoombaRelativeSpeed,object.oGoombaJumpCooldown=vI,nu
local yaw=G.land_turn_toward(was.yaw,target,0x200)object.oAngleVelYaw=((yaw-was.yaw+0x8000)%0x10000)-0x8000
object.oMoveAngleYaw=yaw
local scale=tonumber(object.oGoombaScale)or 1.0
if pG and pF==walk then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_GOOMBA_ALERT)object.oAction=jump
object.oForwardVel=0.0
object.oVelY=50.0/3.0*scale
elseif not pG and pF==jump then
object.oAction=walk
local ra,mZ=was.rel*scale,was.fwd
if mZ<ra then mZ=ad(ra,mZ+0.4)else mZ=P(ra,mZ-0.4)end
object.oForwardVel=mZ
object.oVelY=0.0
if type(object.oFloorHeight)=="number"and object.oFloorHeight>-10000 then
object.oPosY=object.oFloorHeight
end
if type(stop_sound)=="function"and object.header~=nil and object.header.gfx~=nil then
pcall(stop_sound,SOUND_OBJ_GOOMBA_ALERT,object.header.gfx.cameraToObject)end
end
G.landGoombaWakes=(G.landGoombaWakes or 0)+1
return true
end
if id_bhvGoomba~=nil then
J(id_bhvGoomba,nil,G.land_goomba_wake,OBJ_LIST_PUSHABLE)end
function G.land_wake(object,s5)if not G.land_own(object)then return nil end
local ok,LZ,_,L_=al()if not ok then return nil end
local w=P(N(LZ),N(L_))if not(w>1.0)or type(nearest_player_to_object)~="function"then return nil end
local player=nearest_player_to_object(object)if player==nil then return nil end
local d=dist_between_objects(object,player)if d<s5 or d>=s5*w then return nil end
return player,d,w
end
local function ak(from,to,step)
local diff=((to-from+0x8000)%0x10000)-0x8000
if diff>step then diff=step elseif diff<-step then diff=-step end
local out=((from+diff+0x8000)%0x10000)-0x8000
return out,out==((to+0x8000)%0x10000)-0x8000
end
G.land_turn_toward=ak
function G.land_swoop_wake(object)if object==nil or object.oAction~=(SWOOP_ACT_IDLE or 0)then return false end
local player=G.land_wake(object,1500.0)if player==nil then return false end
local want=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)
local yaw,there=ak(object.oMoveAngleYaw,want,800)object.oMoveAngleYaw=yaw
if there then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ2_SWOOP)object.oAction=SWOOP_ACT_MOVE or 1
object.oVelY=-12.0
end
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_fly_guy_wake(object)if object==nil or object.oAction~=(FLY_GUY_ACT_IDLE or 0)then return false end
local player,_,w=G.land_wake(object,2000.0)if player==nil then return false end
local F6,F7=object.oPosX-object.oHomeX,object.oPosZ-object.oHomeZ
local s6=2000.0*w
if F6*F6+F7*F7>s6*s6 then return false end
object.oAction=FLY_GUY_ACT_APPROACH_MARIO or 1
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_snufit_wake(object)if object==nil or object.oAction~=(SNUFIT_ACT_IDLE or 0)then return false end
local player,d,w=G.land_wake(object,800.0)if player==nil then return false end
if not((tonumber(object.oTimer)or 0)>math.floor(d/w/10.0))then return false end
object.oSnufitCircularPeriod=(object.oSnufitCircularPeriod or 0)-400
object.oSnufitBodyScalePeriod=ak(object.oSnufitBodyScalePeriod or 0,0,1500)
local base=object.oSnufitBodyBaseScale or 0
if base<600 then base=ad(600,base+15)elseif base>600 then base=P(600,base-15)end
object.oSnufitBodyBaseScale=base
if object.oSnufitBodyScalePeriod==0 and base==600 then
object.oAction=SNUFIT_ACT_SHOOT or 1
object.oSnufitBullets=0
end
G.landWakes=(G.landWakes or 0)+1
return true
end
G.landFlyGuyWas=setmetatable({},{__mode="k"})
local function e3(v,rc,step)if v<rc then return ad(rc,v+step)end
return P(rc,v-step)end
G.land_approach_f=e3
local function hR(a,b)return N(((a-b+0x8000)%0x10000)-0x8000)end
G.land_angle_diff=hR
function G.land_fly_guy_approach(object,was)
local e4=FLY_GUY_ACT_APPROACH_MARIO or 1
if was==nil or was.act~=e4 or not G.land_own(object)then return false end
local vJ,s7,vK=FLY_GUY_ACT_IDLE or 0,FLY_GUY_ACT_LUNGE or 2,FLY_GUY_ACT_SHOOT_FIRE or 3
local s8=object.oAction
if s8~=e4 and s8~=vJ and s8~=s7 and s8~=vK then return false end
local ok,L0,L1,L2=al()if not ok or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local L3,F8,L4=N(L0),N(L1),N(L2)
local at=was.x~=nil and was or nil
local L5=at~=nil and at.y or object.oPosY
local function pH(L6,by,L7)
local d,nv=G.land_far_home(object,player,2000.0,L6,by,L7,at)
local near=d>=25000.0 or d<2000.0
local pI=false
if near then
local face=ak(was.face,nv,0x400)if hR(nv,face)<0x2000
and((L5-player.oPosY)/by>400.0 or d<400.0)then pI=true end
end
return near,pI,nv
end
local yF,uF=pH(1.0,1.0,1.0)
local s9,m_,ta=pH(L3,F8,L4)if yF==s9 and uF==m_ then return false end
if s9 then
object.oAction=e4
object.oForwardVel=e3(was.fwd,10.0,0.5)object.oFaceAngleYaw=ak(was.face,ta,0x400)object.oMoveAngleYaw=ak(was.yaw,ta,0x200)object.oVelY=was.vy
if m_ then
if(tonumber(object.oBehParams2ndByte)or 0)~=0 and(a_()%2)==1 then
object.oAction=vK
object.oFlyGuyScaleVel=0.06
else
object.oAction=s7
local F9=OF.util.optional("nearest_mario_state_to_object",nil,object)
local kq=F9~=nil and OF.util.optional("obj_turn_pitch_toward_mario",0,F9,-200.0*F8,0)or 0
kq=tonumber(kq)or 0
object.oFlyGuyLungeTargetPitch=kq
local AB=kq*math.pi/0x8000
object.oForwardVel=25.0*math.cos(AB)object.oVelY=25.0*-math.sin(AB)object.oFlyGuyLungeYDecel=-object.oVelY/30.0
end
end
else
object.oFaceAngleYaw,object.oMoveAngleYaw,object.oVelY=was.face,was.yaw,was.vy
object.oForwardVel=e3(was.fwd,0.0,0.2)object.oAction=object.oForwardVel==0.0 and vJ or e4
end
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_fly_guy(object)
local was=G.landFlyGuyWas[object]
local k1=G.land_fly_guy_approach(object,was)if not k1 then k1=G.land_fly_guy_wake(object)end
if not k1 and G.land_fly_guy_shrink~=nil then k1=G.land_fly_guy_shrink(object,was)end
if was==nil then was={};G.landFlyGuyWas[object]=was end
was.act,was.fwd,was.vy=object.oAction,tonumber(object.oForwardVel)or 0,tonumber(object.oVelY)or 0
was.face,was.yaw=object.oFaceAngleYaw or 0,object.oMoveAngleYaw or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
return k1
end
function G.land_bubba_charge(object)if G.landActWas[object]~=1 then return false end
if not G.land_own(object)then return false end
local ok,L8,L9,Ma=al()if not ok or type(nearest_player_to_object)~="function"then return false end
local Ga,Gb,Gc=N(L8),N(L9),N(Ma)
local player=nearest_player_to_object(object)if player==nil then return false end
local t=tonumber(object.oBubbaUnk100)or 0
if object.oAction==1 and G.landActWas[object]==1 then
local d=G.land_far_home(object,player,2500.0,Ga,Gb,Gc,G.landBubbaAt[object])if d>2500.0 then
object.oAction=0
G.landActWas[object]=0
return true
end
return false
end
if t==1 then return false end
local d,e5=G.land_far_home(object,player,2500.0,Ga,Gb,Gc,G.landBubbaAt[object])if d>2500.0 then return false end
object.oAction=1
if t~=0 then
t=t-1
object.oBubbaUnk100=t
if t<15 then
object.oAnimState=1
elseif t==20 then
local yG=OF.util.optional("find_water_level",object.oPosY,object.oPosX,object.oPosZ)or object.oPosY
local BM=10000-(((R(20.0*(yG-object.oPosY))+0x8000)%0x10000)-0x8000)object.oBubbaUnk1AC=(object.oBubbaUnk1AC or 0)-BM
object.oMoveAnglePitch=object.oBubbaUnk1AC
object.oBubbaUnkF4=40.0
OF.util.optional("obj_compute_vel_from_move_pitch",nil,40.0)object.oAnimState=0
else
object.oBubbaUnk1AE=e5
object.oBubbaUnk1AC=object.oBubbaUnk104
object.oMoveAngleYaw=ak(object.oMoveAngleYaw,e5,400)object.oMoveAnglePitch=ak(object.oMoveAnglePitch or 0,object.oBubbaUnk1AC or 0,400)end
else
local target=e5
if G.land_angle_diff(player.oFaceAngleYaw or 0,e5)<0x3000 then
local rd=0x4000-atan2s(800.0,d-800.0)if((((object.oMoveAngleYaw-e5)+0x8000)%0x10000)-0x8000)<0 then rd=-rd end
target=e5+rd
end
object.oBubbaUnk1AE=((target+0x8000)%0x10000)-0x8000
object.oBubbaUnk1AC=object.oBubbaUnk104
if d<500.0 and G.land_angle_diff(object.oMoveAngleYaw,e5)<3000
and G.land_angle_diff(object.oBubbaUnk1AC or 0,object.oMoveAnglePitch or 0)<3000 then
object.oBubbaUnk100=30
object.oBubbaUnkF4=0.0
object.oAnimState=1
else
object.oBubbaUnkF4=G.land_approach_f(tonumber(object.oBubbaUnkF4)or 0,20.0,0.5)end
end
G.landActWas[object]=1
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_bubba_bite(object)if(object.oAnimState or 0)==0 or not G.land_own(object)then return false end
local ok,Mb,Mc,Md=al()if not ok or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local Me,Mf,Mg=N(Mb),N(Mc),N(Md)
local d=G.land_vanilla_length(player.oPosX-object.oPosX,player.oPosY-object.oPosY,player.oPosZ-object.oPosZ,Me,Mf,Mg)
local rf=INT_SUBTYPE_EATS_MARIO or 0x2000
local yH=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)if not(d<250.0)or G.land_angle_diff(yH,object.oMoveAngleYaw)>=0x1000
or G.land_angle_diff((object.oBubbaUnk104 or 0)+0x800,object.oMoveAnglePitch or 0)>=0x2000 then
if d>=250.0 and((object.oInteractionSubtype or 0)&rf)~=0 then
object.oInteractionSubtype=object.oInteractionSubtype&~rf
return true
end
return false
end
object.oInteractionSubtype=(object.oInteractionSubtype or 0)|rf
return true
end
G.landBubbaAt=setmetatable({},{__mode="k"})
function G.land_bubba_all(object)
local k2=G.land_bubba_charge(object)if not k2 then k2=G.land_bubba(object)end
if not k2 and G.land_bubba_shrink~=nil then k2=G.land_bubba_shrink(object)end
G.landActWas[object]=object.oAction
local at=G.landBubbaAt[object]if at==nil then at={};G.landBubbaAt[object]=at end
at.x,at.y,at.z=object.oPosX,object.oPosY,object.oPosZ
G.land_bubba_bite(object)return k2
end
G.landSwoopFlag=setmetatable({},{__mode="k"})
function G.land_swoop_reach(object)
local rg=OBJ_FLAG_COMPUTE_DIST_TO_MARIO or(1<<6)
local ok,Mh,Mi,Mj=al()if not ok or not G.land_own(object)then
if G.landSwoopFlag[object]then
object.oFlags=(object.oFlags or 0)|rg
G.landSwoopFlag[object]=nil
end
return false
end
local me=gMarioStates~=nil and gMarioStates[0]~=nil and gMarioStates[0].marioObj or nil
if me==nil then return false end
local Gd,Ge,Gf=N(Mh),N(Mi),N(Mj)
local L=G.land_vanilla_length
local hp=false
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and(i==0 or(OF.util.optional("is_player_active",0,m)or 0)~=0)then
local p=m.marioObj
if L(object.oHomeX-p.oPosX,object.oHomeY-p.oPosY,object.oHomeZ-p.oPosZ,Gd,Ge,Gf)<=2000.0 then
hp=true
end
end
end
local dx,dy,dz=me.oPosX-object.oPosX,me.oPosY-object.oPosY,me.oPosZ-object.oPosZ
local BN=L(dx,dy,dz,Gd,Ge,Gf)if object.oAction==(SWOOP_ACT_MOVE or 1)and(tonumber(object.oForwardVel)or 0)~=0
and not hp and BN>2000.0 then
object.oAction=SWOOP_ACT_IDLE or 0
object.oPosX,object.oPosY,object.oPosZ=object.oHomeX,object.oHomeY,object.oHomeZ
object.oForwardVel,object.oVelY,object.oFaceAngleRoll=0.0,0.0,0
if object.header~=nil and object.header.gfx~=nil and object.header.gfx.scale~=nil then
object.header.gfx.scale.x=0.0
end
end
if((object.oFlags or 0)&rg)~=0 then
object.oFlags=object.oFlags&~rg
G.landSwoopFlag[object]=true
end
if not G.landSwoopFlag[object]then return false end
object.oDistanceToMario=hp and ad(BN,2000.0)or BN
local k3=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
local BO=OBJ_FLAG_ACTIVE_FROM_AFAR or(1<<7)if k3~=nil and(object.oRoom or-1)==-1 and object.collisionData==nil
and((object.oFlags or 0)&BO)==0 then
local pJ=GRAPH_RENDER_ACTIVE or 1
local vL=ACTIVE_FLAG_FAR_AWAY or 0x2
local Gg=type(draw_distance_scalar_is_infinite)~="function"or draw_distance_scalar_is_infinite()
local vM=type(draw_distance_scalar)=="function"and draw_distance_scalar()or 1.0
local real=U(dx*dx+dy*dy+dz*dz)if not Gg and real>(tonumber(object.oDrawingDistance)or 4000.0)*vM then
k3.flags=k3.flags&~pJ
local bv=rawget(_G,"gBehaviorValues")if bv~=nil and bv.InfiniteRenderDistance~=nil and bv.InfiniteRenderDistance~=0 then
object.activeFlags=(object.activeFlags or 0)&~vL
else
object.activeFlags=(object.activeFlags or 0)|vL
end
elseif(object.oHeldState or 0)==(HELD_FREE or 0)then
k3.flags=k3.flags|pJ
object.activeFlags=(object.activeFlags or 0)&~vL
end
end
return true
end
function G.land_swoop(object)
local BP=G.land_swoop_wake(object)return G.land_swoop_reach(object)or BP
end
G.landBobombWas=setmetatable({},{__mode="k"})
function G.land_bobomb_patrol(object,was)if was==nil or was.act~=(BOBOMB_ACT_PATROL or 0)or(object.oHeldState or 0)~=(HELD_FREE or 0)then
return false
end
if not G.land_own(object)then return false end
local pK,nx=BOBOMB_ACT_PATROL or 0,BOBOMB_ACT_CHASE_MARIO or 2
if object.oAction~=pK and object.oAction~=nx then return false end
local ok,Mk,Ml,Mm=al()if not ok or gMarioStates==nil or type(nearest_player_to_object)~="function"then return false end
local Mn,Mo,Mp=N(Mk),N(Ml),N(Mm)
local L=G.land_vanilla_length
local function jK(Mq,by,Mr)for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and m.visibleToObjects~=false
and(OF.util.optional("is_player_active",i==0 and 1 or 0,m)or 0)~=0 then
local p=m.marioObj
local g=p.header~=nil and p.header.gfx~=nil and p.header.gfx.pos or nil
local Ms=g~=nil and g.x or p.oPosX
local py=g~=nil and g.y or p.oPosY
local Mt=g~=nil and g.z or p.oPosZ
if L(object.oHomeX-Ms,object.oHomeY-py,object.oHomeZ-Mt,Mq,by,Mr)<400.0 then
return true
end
end
end
return false
end
local yI,ny=jK(1.0,1.0,1.0),jK(Mn,Mo,Mp)if yI==ny then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local rh=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)
local yaw=was.yaw
if not ny then
yaw=ak(was.yaw,atan2s(object.oHomeZ-object.oPosZ,object.oHomeX-object.oPosX),320)end
object.oMoveAngleYaw=yaw
if ny and G.land_angle_diff(yaw,rh)<0x2000 then
object.oBobombFuseLit=1
object.oAction=nx
elseif object.oAction==nx then
object.oBobombFuseLit=was.fuse
object.oAction=pK
end
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_bobomb(object)
local was=G.landBobombWas[object]
local BQ=G.land_bobomb_patrol(object,was)if was==nil then was={};G.landBobombWas[object]=was end
was.act,was.yaw,was.fuse=object.oAction,object.oMoveAngleYaw or 0,object.oBobombFuseLit or 0
return BQ
end
if id_bhvBobomb~=nil then J(id_bhvBobomb,nil,G.land_bobomb,OBJ_LIST_DESTRUCTIVE)end
G.landKoopaWas=setmetatable({},{__mode="k"})
function G.land_koopa_run(object,was)if was==nil or(object.oKoopaMovementType or 0)~=(KOOPA_BP_NORMAL or 1)then return false end
if not G.land_own(object)then return false end
local nz,vN,k4=KOOPA_SHELLED_ACT_STOPPED or 0,KOOPA_SHELLED_ACT_WALK or 1,KOOPA_SHELLED_ACT_RUN_FROM_MARIO or 2
local m0=object.oAction
local ok,Mu,Mv,Mw=al()if not ok or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local Gh,Gi,Gj=N(Mu),N(Mv),N(Mw)if was.act==nz or was.act==vN then
if m0~=nz and m0~=vN and m0~=k4 then return false end
local function runs(Mx,by,Mz)
local d,yJ=G.land_far_home(object,player,1000.0,Mx,by,Mz,was)return d<300.0 and G.land_angle_diff(yJ,object.oMoveAngleYaw)<0x3000
end
local e,v=runs(1.0,1.0,1.0),runs(Gh,Gi,Gj)if e==v then return false end
if v then
object.oAction=k4
elseif m0==k4 then
object.oAction=was.act
end
G.landWakes=(G.landWakes or 0)+1
return true
end
if was.act~=k4 or(m0~=k4 and m0~=nz)then return false end
if not((tonumber(object.oTimer)or 0)>30)then return false end
local function tb(MA,by,MC)
local d,tc=G.land_far_home(object,player,1000.0,MA,by,MC,was)if d>=25000.0 then return false,tc+0x8000 end
return d>800.0,tc
end
local e=tb(1.0,1.0,1.0)
local v,yK=tb(Gh,Gi,Gj)if e==v then return false end
if v then
object.oMoveAngleYaw=was.yaw
object.oForwardVel=G.land_approach_f(was.fwd,0.0,1.0)object.oAction=object.oForwardVel==0.0 and nz or k4
else
object.oAction=k4
object.oMoveAngleYaw=ak(was.yaw,yK+0x8000,0x400)object.oForwardVel=G.land_approach_f(was.fwd,17.0,1.0)end
G.landWakes=(G.landWakes or 0)+1
return true
end
function G.land_koopa(object)
local was=G.landKoopaWas[object]
local BR=G.land_koopa_run(object,was)if was==nil then was={};G.landKoopaWas[object]=was end
was.act,was.yaw,was.fwd=object.oAction,object.oMoveAngleYaw or 0,tonumber(object.oForwardVel)or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
return BR
end
if id_bhvKoopa~=nil then J(id_bhvKoopa,nil,G.land_koopa,OBJ_LIST_PUSHABLE)end
G.landBooWas=setmetatable({},{__mode="k"})
local function mm(object)if((object.activeFlags or 0)&(ACTIVE_FLAG_IN_DIFFERENT_ROOM or 0x8))~=0 then return false end
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and(OF.util.optional("is_player_active",i==0 and 1 or 0,m)or 0)~=0
and(m.currentRoom==object.oRoom or m.currentRoom==0)then return true end
end
return false
end
function G.land_boo_react(object,was,td,rate,i4)if was==nil or not G.land_own(object)then return false end
local ok,MD,ME,MF=al()if not ok or gMarioStates==nil then return false end
local pL=nearest_mario_state_to_object
local Gk=type(pL)=="function"and pL(object)or nil
local player=Gk~=nil and Gk.marioObj or nil
if player==nil then return false end
local Gl,MG,Gm=N(MD),N(ME),N(MF)
local L=G.land_vanilla_length
local dx,dy,dz=player.oPosX-was.x,player.oPosY-was.y,player.oPosZ-was.z
if i4~=nil and was.act==0 and(object.oAction==0 or object.oAction==i4)then
local room=(object.oRoom or-1)==-1 or mm(object)
local e=room and R(L(dx,dy,dz,1,1,1))<td
local v=room and R(L(dx,dy,dz,Gl,MG,Gm))<td
if e==v then return false end
object.oAction=v and i4 or 0
G.landWakes=(G.landWakes or 0)+1
return true
end
if was.act~=1 or object.oAction~=1 or object.oInteractType~=0x8000 then return false end
local BS,BT=player.oPosX-object.oHomeX,player.oPosZ-object.oHomeZ
local yL=U(BS*BS+BT*BT)>1500.0
local te=L(BS,0,BT,Gl,1,Gm)>1500.0
if yL==te then return false end
local target=te and atan2s(object.oHomeZ-was.z,object.oHomeX-was.x)or atan2s(player.oPosZ-was.z,player.oPosX-was.x)object.oMoveAngleYaw=ak(was.yaw,target,rate)return true
end
local function e6(yM,vO,vP)return function(object)
local was=G.landBooWas[object]
local BU=G.land_boo_react(object,was,yM,vO(object),vP(object))if was==nil then was={};G.landBooWas[object]=was end
was.act,was.yaw=object.oAction,object.oMoveAngleYaw or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
return BU
end
end
local function k5(object)
local h=object.oHealth or 3
return h==3 and 0x180 or(h==2 and 0x240 or 0x300)end
local function one()return 1 end
G.land_boo=e6(1500.0,function(o)return(tonumber(o.oBooTurningSpeed)or 0)+0x180 end,
function(o)return o.oBehParams2ndByte==2 and 5 or 1 end)for _,row in ipairs({{"bhvBoo",G.land_boo},{"bhvGhostHuntBoo",G.land_boo},{"bhvBooWithCage",e6(1500.0,function()return 512 end,one)},{"bhvGhostHuntBigBoo",e6(1500.0,k5,function()return nil end)},{"bhvBalconyBigBoo",e6(5000.0,k5,function()return nil end)},})do
local id=_G["id_"..row[1]]if id~=nil then J(id,nil,row[2],OBJ_LIST_GENACTOR)end
end
G.landWhompWas=setmetatable({},{__mode="k"})
function G.land_whomp_step(object,was)if was==nil or not G.land_own(object)then return false end
local ok,MH,MI,MJ=al()if not ok or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local BV,Gn,BW=N(MH),N(MI),N(MJ)
local L=G.land_vanilla_length
local dx,dy,dz=player.oPosX-was.x,player.oPosY-was.y,player.oPosZ-was.z
local Go,Gp=R(L(dx,dy,dz,1,1,1)),R(L(dx,dy,dz,BV,Gn,BW))
local nA=(tonumber(object.oBehParams2ndByte)or 0)~=0
local m1=object.oAction
if was.act==0 and nA then
if m1~=0 or(was.sub or 0)~=0 then return false end
local BX=(tonumber(object.oSubAction)or 0)==1
local MK=L(player.oPosX-object.oPosX,player.oPosY-object.oPosY,player.oPosZ-object.oPosZ,BV,Gn,BW)
local v=R(MK)<600
if BX==v then return false end
local level=rawget(_G,"SEQ_PLAYER_LEVEL")or 0
if v then
object.oSubAction=1
if type(seq_player_lower_volume)=="function"then pcall(seq_player_lower_volume,level,60,40)end
else
object.oSubAction=0
if type(seq_player_unlower_volume)=="function"then pcall(seq_player_unlower_volume,level,60)end
local k6=rawget(_G,"gBehaviorValues")if k6~=nil and k6.KingWhompHealth~=nil then object.oHealth=k6.KingWhompHealth end
end
return true
end
if was.act==0 and not nA then
if m1~=0 and m1~=1 then return false end
local e,v=Go<500,Gp<500
if e==v then return false end
object.oAction=v and 1 or 0
return true
end
if not((was.act==1 and not nA)or(was.act==2 and nA))then return false end
if m1~=was.act and m1~=3 and m1~=7 then return false end
local ML,MM=was.x-object.oHomeX,was.z-object.oHomeZ
local yN=(gCurrLevelNum==LEVEL_BITS)and 200.0 or 700.0
local function frame(d,MN,MO)if was.act==1 and L(ML,0,MM,MN,1,MO)>yN then return 7,3.0 end
if was.act==2 and(tonumber(object.oTimer)or 0)<=30 then return was.act,3.0 end
local yO=atan2s(player.oPosZ-was.z,player.oPosX-was.x)if G.land_angle_diff(yO,object.oMoveAngleYaw)<0x2000 then
return d<300 and 3 or was.act,d<1500 and 9.0 or 3.0
end
return was.act,3.0
end
local BY,BZ=frame(Go,1,1)
local vQ,ri=frame(Gp,BV,BW)if BY==vQ and BZ==ri then return false end
object.oAction=vQ
object.oForwardVel=ri
OF.util.optional("cur_obj_init_animation_with_accel_and_sound",nil,0,ri==9.0 and 3.0 or 1.0)return true
end
function G.land_whomp(object)
local was=G.landWhompWas[object]
local B_=G.land_whomp_step(object,was)if was==nil then was={};G.landWhompWas[object]=was end
was.act,was.sub=object.oAction,object.oSubAction
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
return B_
end
for _,name in ipairs({"bhvSmallWhomp","bhvWhompKingBoss"})do
local id=_G["id_"..name]if id~=nil then J(id,nil,G.land_whomp,OBJ_LIST_SURFACE)end
end
if id_bhvSwoop~=nil then J(id_bhvSwoop,nil,G.land_swoop,OBJ_LIST_GENACTOR)end
if id_bhvFlyGuy~=nil then J(id_bhvFlyGuy,nil,G.land_fly_guy,OBJ_LIST_GENACTOR)end
if id_bhvSnufit~=nil then J(id_bhvSnufit,nil,G.land_snufit_wake,OBJ_LIST_GENACTOR)end
G.landKingWas=setmetatable({},{__mode="k"})
function G.land_king_bobomb(object)if not G.land_own(object)then return false end
local was=G.landKingWas[object]G.landKingWas[object]=object.oAction
local ok,MQ,MR,MS=al()if not ok then return false end
local w=P(N(MQ),N(MS))
local Gq=N(MR)
local did=false
if Gq>1.0 and object.oAction==0 and(was==1 or was==2 or was==5)and gMarioStates~=nil then
local near=false
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and(i==0 or(OF.util.optional("is_player_active",0,m)or 0)~=0)and object.oPosY-m.marioObj.oPosY<=1200.0*Gq then
near=true
end
end
if near then
object.oAction=was
G.landKingWas[object]=was
OF.util.optional("play_music",nil,SEQ_PLAYER_LEVEL or 0,(4<<8)|(SEQ_EVENT_BOSS or 22),0)did=true
end
end
if w>1.0 and object.oAction==1 and type(nearest_player_to_object)=="function"then
local player=nearest_player_to_object(object)if player~=nil then
local d=dist_between_objects(object,player)if d>=2500.0 and d<2500.0*w then object.oAction=2 did=true end
end
end
if w>1.0 and type(draw_distance_scalar_is_infinite)=="function"and not draw_distance_scalar_is_infinite()then
local nB=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
local m=gMarioStates~=nil and gMarioStates[0]or nil
if nB~=nil and m~=nil and m.marioObj~=nil and((nB.flags or 0)&0x1)==0 then
local vR=type(draw_distance_scalar)=="function"and draw_distance_scalar()or 1.0
if dist_between_objects(object,m.marioObj)<5000.0*vR*w then
nB.flags=nB.flags|0x1
did=true
end
end
end
return did
end
if id_bhvKingBobomb~=nil then
J(id_bhvKingBobomb,nil,G.land_king_bobomb,OBJ_LIST_GENACTOR)end
G.landActWas=setmetatable({},{__mode="k"})G.landYawWas=setmetatable({},{__mode="k"})
function G.land_player_dist_to(x,y,z,uG)if gMarioStates==nil then return nil end
local best=nil
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and m.visibleToObjects~=false
and(i==0 or(OF.util.optional("is_player_active",0,m)or 0)~=0)then
local B0=m.marioObj
local dx,dz=B0.oPosX-x,B0.oPosZ-z
local dy=uG and 0 or(B0.oPosY-y)
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if best==nil or d<best then best=d end
end
end
return best
end
function G.land_width(object)if not G.land_own(object)then return nil end
local ok,MT,_,MU=al()if not ok then return nil end
local w=P(N(MT),N(MU))if not(w>1.0)then return nil end
return w
end
function G.land_mr_i(object)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
local w=G.land_width(object)if w==nil or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil then return false end
local d=dist_between_objects(object,player)if object.oAction==0 and(was==1 or was==2)and d>3000.0 and d<=3000.0*w
and((object.activeFlags or 0)&(ACTIVE_FLAG_IN_DIFFERENT_ROOM or 0))==0 then
object.oAction=was
G.landActWas[object]=was
return true
end
if object.oAction==0 and d>=1500.0 and d<1500.0*w then
object.oAction=1
G.landActWas[object]=1
return true
end
return false
end
function G.land_homing_amp(object)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
local w=G.land_width(object)if w==nil then return false end
local d=G.land_player_dist_to(object.oHomeX,object.oHomeY,object.oHomeZ,false)if d==nil then return false end
local rj,pM=HOMING_AMP_ACT_INACTIVE or 0,HOMING_AMP_ACT_APPEAR or 1
local nC,vS=HOMING_AMP_ACT_CHASE or 2,HOMING_AMP_ACT_GIVE_UP or 3
if object.oAction==vS and was==nC and d>=1500.0 and d<=1500.0*w then
object.oAction=nC
G.landActWas[object]=nC
return true
end
if object.oAction==rj and d>=800.0 and d<800.0*w then
object.oAction=pM
G.landActWas[object]=pM
local rk=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
if rk~=nil then rk.flags=rk.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)end
return true
end
return false
end
function G.land_mr_blizzard(object)if object.oAction~=(MR_BLIZZARD_ACT_HIDE_UNHIDE or 1)then return false end
local player=G.land_wake(object,1000.0)if player==nil then return false end
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_SNOW_SAND2)object.oAction=MR_BLIZZARD_ACT_RISE_FROM_GROUND or 2
object.oMoveAngleYaw=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)object.oMrBlizzardGraphYVel=42.0
local rl=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
if rl~=nil then rl.flags=rl.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)end
object.oIntangibleTimer=0
return true
end
function G.land_bubba(object)if object.oAction~=0 or not((tonumber(object.oTimer)or 0)>30)then return false end
if object.oBubbaUnkFC~=nil and object.oBubbaUnkFC~=0 then return false end
local player,_,w=G.land_wake(object,2000.0)if player==nil then return false end
local h=G.land_player_dist_to(object.oHomeX,object.oHomeY,object.oHomeZ,false)if h==nil or h>2000.0*w then return false end
object.oAction=1
return true
end
function G.land_leash_turn(object,tf,rate)
local was=G.landYawWas[object]
local w=G.land_width(object)if w==nil or was==nil or type(nearest_player_to_object)~="function"then
G.landYawWas[object]=object.oMoveAngleYaw
return false
end
local player=nearest_player_to_object(object)
local d=nil
if player~=nil then
local dx,dz=object.oHomeX-player.oPosX,object.oHomeZ-player.oPosZ
d=math.sqrt(dx*dx+dz*dz)end
if d==nil or d<=tf or d>tf*w then
G.landYawWas[object]=object.oMoveAngleYaw
return false
end
local want=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)
local yaw=ak(was,want,rate)object.oMoveAngleYaw=yaw
object.oAngleToMario=want
G.landYawWas[object]=yaw
return true
end
function G.land_scuttlebug(object)if object.oSubAction~=1 then
G.landYawWas[object]=object.oMoveAngleYaw
return false
end
return G.land_leash_turn(object,1000.0,0x200)end
function G.land_spindrift(object)if object.oAction~=0 then
G.landYawWas[object]=object.oMoveAngleYaw
return false
end
return G.land_leash_turn(object,1000.0,0x400)end
if id_bhvMrI~=nil then J(id_bhvMrI,nil,G.land_mr_i,OBJ_LIST_GENACTOR)end
if id_bhvHomingAmp~=nil then J(id_bhvHomingAmp,nil,G.land_homing_amp,OBJ_LIST_GENACTOR)end
if id_bhvMrBlizzard~=nil then J(id_bhvMrBlizzard,nil,G.land_mr_blizzard,OBJ_LIST_GENACTOR)end
if id_bhvBubba~=nil then J(id_bhvBubba,nil,G.land_bubba_all,OBJ_LIST_GENACTOR)end
if id_bhvScuttlebug~=nil then J(id_bhvScuttlebug,nil,G.land_scuttlebug,OBJ_LIST_GENACTOR)end
if id_bhvSpindrift~=nil then J(id_bhvSpindrift,nil,G.land_spindrift,OBJ_LIST_GENACTOR)end
do
G.landTargetWas=setmetatable({},{__mode="k"})G.landTimerWas=setmetatable({},{__mode="k"})G.landBlizzardWas=setmetatable({},{__mode="k"})
local function near(object)if type(nearest_player_to_object)~="function"then return nil end
local player=nearest_player_to_object(object)if player==nil then return nil end
return player,dist_between_objects(object,player)end
local function cU(object,x,y,z,uH)
local dx,dz=x-object.oHomeX,z-object.oHomeZ
local dy=uH and 0 or(y-object.oHomeY)return math.sqrt(dx*dx+dy*dy+dz*dz)end
local function cw(object,other)return atan2s(other.oPosZ-object.oPosZ,other.oPosX-object.oPosX)end
local function owned(object)return OF.util.optional("sync_object_is_owned_locally",true,object.oSyncID)~=false
end
local function vT(object)if owned(object)and type(network_send_object)=="function"then pcall(network_send_object,object,true)end
end
local function k7(object)
local rm=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
if rm~=nil then rm.flags=rm.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)end
end
local function hide(object)
local rn=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
if rn~=nil then rn.flags=rn.flags|(GRAPH_RENDER_INVISIBLE or 0x10)end
end
function G.land_chuckya(object)
local pN,k8,tg=G.landYawWas[object],G.landActWas[object],G.landTimerWas[object]
local function keep()G.landYawWas[object],G.landActWas[object]=object.oMoveAngleYaw,object.oSubAction
G.landTimerWas[object]=object.oChuckyaUnkFC
end
local w=G.land_width(object)if w==nil or object.oAction~=0 or k8==nil then keep()return false end
local player=near(object)if player==nil then keep()return false end
local d=cU(object,player.oPosX,0,player.oPosZ,true)
local want=cw(object,player)
local sub=object.oSubAction
local k9=false
if k8==0 and sub==3 and d<2000.0*w then
local yaw=G.land_turn_toward(pN,want,0x400)object.oMoveAngleYaw=yaw
local Gr=(tg or 0)+1
local diff=math.abs(((want-yaw+0x8000)%0x10000)-0x8000)if Gr>40 or diff<0x1000 then
object.oSubAction,object.oChuckyaUnkFC=1,0
else
object.oSubAction,object.oChuckyaUnkFC=0,Gr
end
object.oForwardVel=0.0
k9=true
elseif k8==1 and sub==3 and d<=2000.0*w then
object.oMoveAngleYaw=pN
object.oSubAction,object.oChuckyaUnkFC=1,(tg or 0)+1
k9=true
elseif sub==3 and d>=1900.0 and d<1900.0*w then
object.oSubAction,object.oChuckyaUnkFC=0,0
k9=true
end
keep()if k9 then G.landWakes=(G.landWakes or 0)+1 end
return k9
end
function G.land_heave_ho(object)
local pO=G.landYawWas[object]G.landYawWas[object]=object.oMoveAngleYaw
local w=G.land_width(object)if w==nil or object.oAction~=2 or pO==nil then return false end
local player=near(object)if player==nil then return false end
local d=cU(object,player.oPosX,0,player.oPosZ,true)if d<=1000.0 or d>1000.0*w then return false end
local rate=R((tonumber(object.oHeaveHoUnkF4)or 1.0)*0x400)object.oMoveAngleYaw=G.land_turn_toward(pO,cw(object,player),rate)G.landYawWas[object]=object.oMoveAngleYaw
return true
end
local function la(object,player,d,w)
local B1=cU(object,object.oPosX,object.oPosY,object.oPosZ,false)if B1>1000.0*w then return nil end
local Gs=cU(object,player.oPosX,player.oPosY,player.oPosZ,false)
local nD=B1<=1000.0 and Gs<=1000.0
if nD then return nil end
if Gs>1000.0*w then
if B1<=1000.0 then return nil end
return 20000.0,cw(object,player)end
return d,cw(object,player)end
function G.land_pokey(object)
local lb,jL,lc=G.landYawWas[object],G.landTargetWas[object],G.landTimerWas[object]
local function keep()G.landYawWas[object],G.landTargetWas[object]=object.oMoveAngleYaw,object.oPokeyTargetYaw
G.landTimerWas[object]=object.oPokeyChangeTargetTimer
end
local w=G.land_width(object)if w==nil or object.oAction~=(POKEY_ACT_WANDER or 1)or lb==nil or jL==nil then keep()return false end
if(object.oPokeyHeadWasKilled or 0)~=0 or(object.oPokeyTurningAwayFromWall or 0)~=0 then keep()return false end
local player,d=near(object)if player==nil then keep()return false end
local ro,th=la(object,player,d,w)if ro==nil then keep()return false end
local target
if(lc or 0)==0 and ro<=2000.0*w then
local offset=R(0x4000-(ro/w-200.0)*10.0)if offset<0 then offset=0 elseif offset>0x4000 then offset=0x4000 end
if((th-lb+0x8000)%0x10000)-0x8000>0 then offset=-offset end
target=(th+offset)%0x10000
object.oPokeyChangeTargetTimer=0
elseif(lc or 0)~=0 then
target=jL
else
keep()return false
end
object.oPokeyTargetYaw=target
object.oMoveAngleYaw=G.land_turn_toward(lb,target,0x200)keep()return true
end
function G.land_skeeter(object)
local pP,jM=G.landYawWas[object],G.landTargetWas[object]
local function keep()G.landYawWas[object],G.landTargetWas[object]=object.oMoveAngleYaw,object.oSkeeterTargetAngle
end
local w=G.land_width(object)if w==nil or object.oAction~=(SKEETER_ACT_WALK or 2)or pP==nil or jM==nil then keep()return false end
if(object.oSkeeterUnkF8 or 0)~=0 then keep()return false end
local player,d=near(object)if player==nil then keep()return false end
local vU,yP=la(object,player,d,w)if vU==nil then keep()return false end
local target
local MV=cU(object,object.oPosX,object.oPosY,object.oPosZ,false)
local B2=atan2s(object.oHomeZ-object.oPosZ,object.oHomeX-object.oPosX)if vU<500.0*w then
target=yP
object.oSkeeterUnkFC=20.0
elseif MV>1000.0 and((object.oSkeeterTargetAngle-B2)&0xFFFF)==0 then
target=jM
else
keep()return false
end
object.oSkeeterTargetAngle=target
object.oMoveAngleYaw=G.land_turn_toward(pP,target,0x400)keep()return true
end
function G.land_monty_mole(object)if object.oAction~=(MONTY_MOLE_ACT_SELECT_HOLE or 0)or not owned(object)then return false end
local w=G.land_width(object)if w==nil or obj_get_first_with_behavior_id==nil or id_bhvMontyMoleHole==nil then return false end
local open={}
local fU=obj_get_first_with_behavior_id(id_bhvMontyMoleHole)while fU~=nil and#open<64 do
if(fU.oMontyMoleHoleCooldown or 0)==0 and G.land_own(fU)then
local player=nearest_player_to_object(fU)
local d=player~=nil and dist_between_objects(fU,player)or 10000
if d>=1500.0 and d<1500.0*w then open[#open+1]=fU end
end
fU=obj_get_next_with_same_behavior_id(fU)end
if#open==0 then return false end
local pick=open[R((OF.util.optional("random_float",0.0)or 0.0)*#open)+1]or open[1]object.oMontyMoleHoleX,object.oMontyMoleHoleY,object.oMontyMoleHoleZ=pick.oPosX,pick.oPosY,pick.oPosZ
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ2_MONTY_MOLE_APPEAR)pick.oMontyMoleHoleCooldown=-1
object.oMontyMoleCurrentHole=pick
object.oPosX,object.oPosY,object.oPosZ=pick.oPosX,pick.oPosY,pick.oPosZ
object.oFloorHeight=pick.oPosY
object.oFaceAnglePitch=0
local hS=nearest_player_to_object(pick)if hS~=nil then object.oMoveAngleYaw=cw(pick,hS)end
object.oAction=MONTY_MOLE_ACT_RISE_FROM_HOLE or 1
object.oVelY,object.oGravity=3.0,0.0
k7(object)object.oIntangibleTimer=0
vT(object)return true
end
local function running(object)
local yQ=OF.util.optional("nearest_mario_state_to_object",nil,object)if yQ==nil then return false end
return(yQ.vel~=nil and yQ.vel.y>10.0)or(yQ.forwardVel or 0)>10.0
end
function G.land_piranha(object)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
local w=G.land_width(object)if w==nil then return false end
local player,d=near(object)if player==nil then return false end
local m2,gZ=object.oAction,nil
if m2==0 and d>=1200.0 and d<1200.0*w then
gZ=1
elseif m2==1 and was==1 and d>=400.0 and d<400.0*w and running(object)then
gZ=3
elseif m2==4 and was==2 and d<=500.0*w then
gZ=2
elseif(m2==4 or(m2==1 and was==4))and d>=400.0 and d<400.0*w and running(object)then
gZ=2
elseif m2==8 and was==7 and d<=1200.0*w then
gZ=7
end
if gZ==nil then return false end
object.oAction=gZ
G.landActWas[object]=gZ
if gZ~=2 and gZ~=7 then vT(object)end
return true
end
function G.land_fire_piranha(object)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
if obj_get_first_with_behavior_id==nil or id_bhvFirePiranhaPlant==nil then return false end
local hT=0
local p=obj_get_first_with_behavior_id(id_bhvFirePiranhaPlant)while p~=nil do
if p.oFirePiranhaPlantActive~=0 and p.oFirePiranhaPlantActive~=false then hT=hT+1 end
p=obj_get_next_with_same_behavior_id(p)end
local gE,rp=FIRE_PIRANHA_PLANT_ACT_HIDE or 0,FIRE_PIRANHA_PLANT_ACT_GROW or 1
if object.oAction==rp and was==gE and hT>2 then
object.oAction=gE
G.landActWas[object]=gE
hide(object)object.oTimer=0
if type(stop_sound)=="function"and object.header~=nil then
pcall(stop_sound,SOUND_OBJ_PIRANHA_PLANT_APPEAR,object.header.gfx.cameraToObject)end
return true
end
local w=G.land_width(object)if w==nil or object.oAction~=gE then return false end
if(object.oFirePiranhaPlantDeathSpinTimer or 0)~=0 or(object.oFirePiranhaPlantScale or 0)~=0 then return false end
if object.oFirePiranhaPlantActive~=0 and object.oFirePiranhaPlantActive~=false then return false end
if hT>=2 or not((tonumber(object.oTimer)or 0)>100)then return false end
local player,d=near(object)if player==nil or d<800.0 or d>=800.0*w then return false end
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_PIRANHA_PLANT_APPEAR)object.oFirePiranhaPlantActive=1
k7(object)object.oAction=rp
G.landActWas[object]=rp
object.oMoveAngleYaw=cw(object,player)return true
end
function G.land_lakitu_wake(object)if object.oAction~=(ENEMY_LAKITU_ACT_UNINITIALIZED or 0)then return false end
local player=G.land_wake(object,2000.0)if player==nil or type(spawn_non_sync_object)~="function"then return false end
spawn_non_sync_object(id_bhvCloud,E_MODEL_MIST,object.oPosX,object.oPosY,object.oPosZ,function(kr)kr.oBehParams2ndByte=CLOUD_BP_LAKITU_CLOUD or 1
kr.oBehParams=(CLOUD_BP_LAKITU_CLOUD or 1)<<16
kr.parentObj=object
OF.util.optional("obj_scale",nil,kr,2.0)end)k7(object)object.oAction=ENEMY_LAKITU_ACT_MAIN or 1
return true
end
function G.land_bug_spawner(object)if object.oAction~=0 or not((tonumber(object.oTimer)or 0)>30)then return false end
local Gt=OF.util.optional("nearest_mario_state_to_object",nil,object)if Gt==nil or Gt.playerIndex~=0 then return false end
local player,d,w=G.land_wake(object,1500.0)if player==nil then return false end
return G.land_bug_spawn(object)end
function G.land_bug_spawn(object)if type(spawn_sync_object)~="function"then return false end
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ2_SCUTTLEBUG_ALERT)
local AC=spawn_sync_object(id_bhvScuttlebug,E_MODEL_SCUTTLEBUG,object.oPosX,object.oPosY,object.oPosZ,
function(o)o.parentObj=object
o.oScuttlebugUnkF4=object.oScuttlebugSpawnerUnkF4
o.oForwardVel,o.oVelY=30.0,80.0
o.oMoveAngleYaw,o.oFaceAngleYaw=object.oMoveAngleYaw,object.oFaceAngleYaw
G.landBred[o]=true
end)if AC~=nil then G.landBred[AC]=true end
object.oAction=1
object.oScuttlebugSpawnerUnkF4=1
if type(network_send_object)=="function"then pcall(network_send_object,object,true)end
return true
end
function G.land_blizzard_burrow(object)
local was=G.landBlizzardWas[object]
local function keep()G.landBlizzardWas[object]={act=object.oAction,held=object.oMrBlizzardHeldObj,prev=object.prevObj,change=object.oMrBlizzardChangeInDizziness}end
local vV=MR_BLIZZARD_ACT_BURROW or 5
if object.oAction~=vV or was==nil or was.act~=(MR_BLIZZARD_ACT_ROTATE or 3)then keep()return false end
if(object.oMrBlizzardDizziness or 0)~=0 then keep()return false end
local w=G.land_width(object)
local player,d=near(object)if w==nil or player==nil or d>1500.0*w then keep()return false end
object.oAction=was.act
object.oMrBlizzardHeldObj,object.prevObj=was.held,was.prev
object.oMrBlizzardChangeInDizziness=was.change
keep()return true
end
if id_bhvChuckya~=nil then J(id_bhvChuckya,nil,G.land_chuckya,OBJ_LIST_GENACTOR)end
if id_bhvHeaveHo~=nil then J(id_bhvHeaveHo,nil,G.land_heave_ho,OBJ_LIST_GENACTOR)end
if id_bhvPokey~=nil then J(id_bhvPokey,nil,G.land_pokey,OBJ_LIST_GENACTOR)end
if id_bhvSkeeter~=nil then J(id_bhvSkeeter,nil,G.land_skeeter,OBJ_LIST_GENACTOR)end
if id_bhvMontyMole~=nil then J(id_bhvMontyMole,nil,G.land_monty_mole,OBJ_LIST_GENACTOR)end
if id_bhvPiranhaPlant~=nil then J(id_bhvPiranhaPlant,nil,G.land_piranha,OBJ_LIST_GENACTOR)end
if id_bhvFirePiranhaPlant~=nil then
J(id_bhvFirePiranhaPlant,nil,G.land_fire_piranha,OBJ_LIST_GENACTOR)end
if id_bhvEnemyLakitu~=nil then J(id_bhvEnemyLakitu,nil,G.land_lakitu_wake,OBJ_LIST_PUSHABLE)end
if id_bhvScuttlebugSpawn~=nil then
J(id_bhvScuttlebugSpawn,nil,G.land_bug_spawner,OBJ_LIST_SPAWNER)end
if id_bhvMrBlizzard~=nil then J(id_bhvMrBlizzard,nil,G.land_blizzard_burrow,OBJ_LIST_GENACTOR)end
end
do
local function owned(object)return OF.util.optional("sync_object_is_owned_locally",true,object.oSyncID)~=false
end
function G.land_fire_spitter(object)if object.oAction~=(FIRE_SPITTER_ACT_IDLE or 0)or not((tonumber(object.oTimer)or 0)>150)then return false end
if OBJ_MOVE_MASK_IN_WATER~=nil and((object.oMoveFlags or 0)&OBJ_MOVE_MASK_IN_WATER)~=0 then return false end
if G.land_wake(object,800.0)==nil then return false end
object.oAction=FIRE_SPITTER_ACT_SPIT_FIRE or 1
object.oFireSpitterScaleVel=0.05
return true
end
function G.land_bullet_bill(object)if object.oAction~=1 then return false end
local player=G.land_wake(object,1500.0)if player==nil then return false end
local want=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)if math.abs(((want-object.oMoveAngleYaw+0x8000)%0x10000)-0x8000)>=0x2000 then return false end
object.oAction=2
return true
end
function G.land_clam(object)if object.oAction~=0 or not((tonumber(object.oTimer)or 0)>150)then return false end
local player=G.land_wake(object,500.0)if player==nil or gMarioStates[0]==nil or player~=gMarioStates[0].marioObj then return false end
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_CLAM_SHELL2)object.oAction=1
if owned(object)and type(network_send_object)=="function"then pcall(network_send_object,object,true)end
return true
end
function G.land_falling_pillar(object)if object.oAction~=(FALLING_PILLAR_ACT_IDLE or 0)then return false end
local w=G.land_width(object)if w==nil then return false end
local d=G.land_player_dist_to(object.oPosX,object.oPosY,object.oPosZ,false)if d==nil or d<1300.0 or d>=1300.0*w then return false end
local player=type(nearest_player_to_object)=="function"and nearest_player_to_object(object)or nil
if player~=nil then object.oMoveAngleYaw=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)end
object.oForwardVel=1.0
if type(spawn_non_sync_object)=="function"and id_bhvFallingPillarHitbox~=nil then
for i=0,3 do
spawn_non_sync_object(id_bhvFallingPillarHitbox,E_MODEL_NONE,object.oPosX,object.oPosY+i*400+300,object.oPosZ,function(box)box.oBehParams2ndByte=i
box.oBehParams=i<<16
box.parentObj=object
end)end
end
object.oAction=FALLING_PILLAR_ACT_TURNING or 1
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_POUND_ROCK)return true
end
function G.land_buddy_turn(object)if object.oAction~=(BOBOMB_BUDDY_ACT_IDLE or 0)then return false end
local player=G.land_wake(object,1000.0)if player==nil then return false end
local want=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)object.oMoveAngleYaw=G.land_turn_toward(object.oMoveAngleYaw,want,0x140)return true
end
function G.land_floor_trap(object)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
if object.oAction~=3 or was~=2 then return false end
local w=G.land_width(object)if w==nil or type(nearest_player_to_object)~="function"then return false end
local player=nearest_player_to_object(object)if player==nil or dist_between_objects(object,player)>1000.0*w then return false end
object.oAction=2
G.landActWas[object]=2
return true
end
if id_bhvFireSpitter~=nil then J(id_bhvFireSpitter,nil,G.land_fire_spitter,OBJ_LIST_GENACTOR)end
if id_bhvBulletBill~=nil then J(id_bhvBulletBill,nil,G.land_bullet_bill,OBJ_LIST_GENACTOR)end
if id_bhvClamShell~=nil then J(id_bhvClamShell,nil,G.land_clam,OBJ_LIST_GENACTOR)end
if id_bhvFallingPillar~=nil then
J(id_bhvFallingPillar,nil,G.land_falling_pillar,OBJ_LIST_GENACTOR)end
if id_bhvBobombBuddy~=nil then J(id_bhvBobombBuddy,nil,G.land_buddy_turn,OBJ_LIST_GENACTOR)end
if id_bhvBobombBuddyOpensCannon~=nil then
J(id_bhvBobombBuddyOpensCannon,nil,G.land_buddy_turn,OBJ_LIST_GENACTOR)end
if id_bhvCastleFloorTrap~=nil then J(id_bhvCastleFloorTrap,nil,G.land_floor_trap,OBJ_LIST_DEFAULT)end
end
G.landWigglerWas=setmetatable({},{__mode="k"})
function G.land_wiggler(object)
local nE=G.landWigglerWas[object]
local function keep()G.landWigglerWas[object]={target=object.oWigglerTargetYaw,yaw=object.oMoveAngleYaw,face=object.oFaceAngleYaw}end
if object.oAction~=(WIGGLER_ACT_WALK or 1)or nE==nil then keep()return false end
if(object.oWigglerWalkAwayFromWallTimer or 0)~=0 then keep()return false end
local w=G.land_width(object)if w==nil then keep()return false end
local dx,dy,dz=object.oHomeX-object.oPosX,object.oHomeY-object.oPosY,object.oHomeZ-object.oPosZ
local Gu=math.sqrt(dx*dx+dy*dy+dz*dz)if Gu<=1200.0 or Gu>1200.0*w then keep()return false end
local B3=atan2s(dz,dx)if((object.oWigglerTargetYaw-B3)&0xFFFF)~=0 then keep()return false end
local target=nE.target
if(object.oHealth or 4)<4 and type(nearest_player_to_object)=="function"then
local player=nearest_player_to_object(object)if player~=nil then target=atan2s(player.oPosZ-object.oPosZ,player.oPosX-object.oPosX)end
end
local rate=math.floor(30.0*(tonumber(object.oForwardVel)or 0))object.oWigglerTargetYaw=target
object.oMoveAngleYaw=ak(nE.yaw,target,rate)object.oFaceAngleYaw=ak(nE.face,object.oMoveAngleYaw,2*rate)keep()G.landWigglerTurns=(G.landWigglerTurns or 0)+1
return true
end
if id_bhvWigglerHead~=nil then
J(id_bhvWigglerHead,nil,G.land_wiggler,OBJ_LIST_GENACTOR)end
function G.land_one_up_seen(object,ti)
local w=G.land_width(object)if w==nil then return false end
if type(draw_distance_scalar_is_infinite)=="function"and draw_distance_scalar_is_infinite()then return false end
local nF=object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
local me=gMarioStates~=nil and gMarioStates[0]or nil
if nF==nil or me==nil or me.marioObj==nil then return false end
if((nF.flags or 0)&(GRAPH_RENDER_INVISIBLE or 0x10))==0 then return false end
local pQ=type(draw_distance_scalar)=="function"and draw_distance_scalar()or 1.0
local d=dist_between_objects(object,me.marioObj)if d<ti*pQ or d>=ti*pQ*w then return false end
nF.flags=nF.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)return true
end
G.land_seen_at=G.land_one_up_seen
function G.land_one_up(object,rq,nG,pR)
local was=G.landActWas[object]G.landActWas[object]=object.oAction
local w=G.land_width(object)if w==nil then return false end
local d=G.land_player_dist_to(object.oPosX,object.oPosY,object.oPosZ,false)
local did=false
if d~=nil and nG~=nil and object.oAction==2 and was==1 and d>nG and d<=nG*w then
object.oAction=1
G.landActWas[object]=1
did=true
elseif d~=nil and rq~=nil and object.oAction==0 and d>=rq and d<rq*w then
object.oAction=1
G.landActWas[object]=1
if pR~=nil then pR(object)end
did=true
end
return G.land_one_up_seen(object,3000.0)or did
end
function G.land_one_up_plain(object)return G.land_one_up_seen(object,3000.0)end
function G.land_one_up_sliding(object)return G.land_one_up(object,1000.0,5000.0)end
function G.land_one_up_jumper(object)return G.land_one_up(object,1000.0,3000.0,function(o)o.oVelY=40.0 end)end
if id_bhv1Up~=nil then J(id_bhv1Up,nil,G.land_one_up_plain,OBJ_LIST_LEVEL)end
if id_bhv1upWalking~=nil then J(id_bhv1upWalking,nil,G.land_one_up_plain,OBJ_LIST_LEVEL)end
if id_bhv1upSliding~=nil then J(id_bhv1upSliding,nil,G.land_one_up_sliding,OBJ_LIST_LEVEL)end
if id_bhv1upJumpOnApproach~=nil then
J(id_bhv1upJumpOnApproach,nil,G.land_one_up_jumper,OBJ_LIST_LEVEL)end
G.LAND_SEEN={{"id_bhvBobombBuddy",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBobombBuddyOpensCannon",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBowlingBall",4000.0,"OBJ_LIST_GENACTOR"},{"id_bhvPitBowlingBall",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBowserBomb",7000.0,"OBJ_LIST_GENACTOR"},{"id_bhvSmallBully",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBigBully",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvSmallChillBully",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBigChillBully",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvButterfly",3000.0,"OBJ_LIST_DEFAULT"},{"id_bhvHoot",2000.0,"OBJ_LIST_POLELIKE"},{"id_bhvBlueCoinSliding",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvBlueCoinJumping",3000.0,"OBJ_LIST_GENACTOR"},{"id_bhvSnowmansBottom",8000.0,"OBJ_LIST_GENACTOR"},{"id_bhvJetStreamWaterRing",5000.0,"OBJ_LIST_LEVEL"},{"id_bhvMantaRayWaterRing",5000.0,"OBJ_LIST_LEVEL"},{"id_bhvWhirlpool",5000.0,"OBJ_LIST_POLELIKE"},}G.landSeenReach={}for _,row in ipairs(G.LAND_SEEN)do
local id,list=_G[row[1]],_G[row[3]]if id~=nil and list~=nil then
local tj=row[2]G.landSeenReach[id]=tj
J(id,nil,function(object)return G.land_seen_at(object,tj)end,list)end
end
function G.land_hand_child(object,MW,Gv,MX)if object==nil or obj_has_behavior_id==nil then return false end
local function is(id)return id~=nil and obj_has_behavior_id(object,id)~=0
end
local ok,kind=pcall(function()if is(id_bhvLllDrawbridge)or is(id_bhvLllBowserPuzzlePiece)then return"offset"end
if is(id_bhvPyramidElevatorTrajectoryMarkerBall)then return"ball"end
return nil
end)if not ok or kind==nil then return false end
local hU=object.parentObj
if hU==nil then return false end
local B4,py,B5=hU.oPosX,hU.oPosY,hU.oPosZ
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local yR=object.oHomeX==x and object.oHomeY==y and object.oHomeZ==z
if kind=="ball"then
object.oPosX,object.oPosY,object.oPosZ=B4,y*Gv,B5
else
object.oPosX=B4+(x-B4)*MW
object.oPosY=py+(y-py)*Gv
object.oPosZ=B5+(z-B5)*MX
end
if yR then
object.oHomeX,object.oHomeY,object.oHomeZ=object.oPosX,object.oPosY,object.oPosZ
end
return true
end
function G.land_puzzle_piece(object)
local ok,Gw,Gx,Gy=O()if not ok or object==nil then return false end
local Gz,MY,MZ=object.oHomeX,object.oHomeY,object.oHomeZ
local GA,M_,M0=object.oBowserPuzzlePieceOffsetX,object.oBowserPuzzlePieceOffsetY,object.oBowserPuzzlePieceOffsetZ
if type(Gz)~="number"or type(GA)~="number"then return false end
object.oPosX=Gz+GA*N(Gw)object.oPosY=MY+(tonumber(M_)or 0)*Gx
object.oPosZ=MZ+(tonumber(M0)or 0)*N(Gy)if not G.land_was_sized(object)and obj_scale_xyz~=nil then
ae(object,N(Gw),G.land_signed_height(Gx),N(Gy))end
return true
end
J(id_bhvLllBowserPuzzlePiece,nil,G.land_puzzle_piece,OBJ_LIST_SURFACE)
function G.land_grindel_beat(object)
local ok,M4,_,M5=aa()if not ok or object==nil then return false end
local f=P(M4,M5)if f<=1.0 then return false end
local d=object.oHorizontalGrindelDistToHome
if type(d)~="number"or d<=0 then return false end
local dx,dz=object.oPosX-object.oHomeX,object.oPosZ-object.oHomeZ
if N(U(dx*dx+dz*dz)-d)>0.01 then return false end
object.oHorizontalGrindelDistToHome=d/f
return true
end
J(id_bhvHorizontalGrindel,nil,G.land_grindel_beat,OBJ_LIST_SURFACE)do
local hV,hW=-4.0,-16.0
function G.land_grindel_hop(object)
local ok,M6,B6,M7=aa()if not ok or object==nil then return false end
if not G.land_route_kit.level_own(object)then return false end
local nH=G.land_route_kit.npc_state(object)if object.oHorizontalGrindelOnGround==1 or object.oHorizontalGrindelOnGround==true then
nH.hop=nil
return false
end
local B7,g=tonumber(object.oVelY)or 0,tonumber(object.oGravity)or 0
if not nH.hop then
if g~=hV or B7<=0 then return false end
nH.hop=true
local yaw=tonumber(object.oMoveAngleYaw)or 0
object.oVelY=B7*B6
object.oGravity=hV*B6
object.oForwardVel=(tonumber(object.oForwardVel)or 0)*U((sins(yaw)*M6)^2+(coss(yaw)*M7)^2)return true
end
if g==hW then
object.oVelY=B7+hW*(B6-1.0)return true
end
return false
end
J(id_bhvHorizontalGrindel,nil,G.land_grindel_hop,OBJ_LIST_SURFACE)end
do
local function e7(object,yS)object.oCollisionDistance=yS
load_object_collision_model()object.oCollisionDistance=0.0
end
local eA,cx=20000.0,128.0
local cY,ld,mn=2,3,4
function G.land_pyramid_elevator(object)if type(load_object_collision_model)~="function"or object==nil then return false end
local ok,_,B8=O()if not ok or B8<=0 or B8==1.0 then
if object.oCollisionDistance==0.0 then object.oCollisionDistance=eA end
return false
end
if object.oCollisionDistance~=0.0 then
object.oCollisionDistance=0.0
return false
end
local bottom=cx*B8
local a=object.oAction
if a==cY then
if object.oPosY<bottom then
object.oPosY=bottom
object.oAction=ld
end
elseif a==ld then
if object.oPrevAction==cY and bottom<cx then
object.oAction=cY
else
object.oPosY=object.oPosY-cx+bottom
end
elseif a==mn then
object.oPosY=bottom
end
e7(object,eA)return true
end
local hX=1000.0
local pS={[1]=256.0,[2]=512.0}
local function ed(object)if type(load_object_collision_model)~="function"then return false end
local ok,_,B9=O()if not ok or B9<=0 or B9==1.0 then return false end
local Ca=pS[tonumber(object.oBehParams2ndByte)or 0]or 0.0
object.oPosY=object.oPosY-Ca*(B9-1.0)object.oCollisionDistance=0.0
G.landMotion=(G.landMotion or 0)+1
return true
end
function G.land_pyramid_wall(object)if type(load_object_collision_model)~="function"or object==nil then return false end
local ok,M8,yT,M9=O()if not ok or yT<=0 or yT==1.0 then
if object.oCollisionDistance==0.0 then object.oCollisionDistance=hX end
return false
end
object.oPosY=object.oPosY+(tonumber(object.oVelY)or 0)*(yT-1.0)e7(object,hX*P(N(M8),yT,N(M9)))return true
end
J(id_bhvPyramidElevator,nil,G.land_pyramid_elevator,OBJ_LIST_SURFACE)
function G.land_lll_sink(object)
local ok,_,GB=aa()if not ok or object==nil or GB<=1.0 then return false end
local t=object.oLllWoodPieceOscillationTimer
if type(t)~="number"then return false end
local step
if obj_has_behavior_id~=nil and id_bhvLllWoodPiece~=nil
and obj_has_behavior_id(object,id_bhvLllWoodPiece)~=0 then
step=0x400
else
if object.oAction~=1 or object.oPrevAction~=1 then return false end
if id_bhvLllSinkingRectangularPlatform~=nil
and obj_has_behavior_id(object,id_bhvLllSinkingRectangularPlatform)~=0
and object.oMoveAngleYaw==0 then
return false
end
step=0x100
end
object.oLllWoodPieceOscillationTimer=R(t-step+step/GB+0.5)return true
end
J(id_bhvLllSinkingRectangularPlatform,nil,G.land_lll_sink,OBJ_LIST_SURFACE)J(id_bhvLllSinkingSquarePlatforms,nil,G.land_lll_sink,OBJ_LIST_SURFACE)J(id_bhvLllWoodPiece,nil,G.land_lll_sink,OBJ_LIST_SURFACE)
local hY=-987654.0
function G.land_fire_bar_flame(object)
local ok,_,Na=O()if not ok or object==nil then return false end
local fV=object.parentObj
if fV==nil then return false end
if object.oLllRotatingHexFlameUnkF8~=hY then
local yU=fV.header~=nil and fV.header.gfx~=nil and fV.header.gfx.scale or nil
local Nb=yU~=nil and tonumber(yU.x)or 1.0
local Nc=yU~=nil and tonumber(yU.z)or 1.0
object.oLllRotatingHexFlameUnkF4=(tonumber(object.oLllRotatingHexFlameUnkF4)or 0)*Nb
object.oLllRotatingHexFlameUnkFC=(tonumber(object.oLllRotatingHexFlameUnkFC)or 0)*Nc
object.oLllRotatingHexFlameUnkF8=hY
end
object.oPosY=fV.oPosY+100.0*Na
return true
end
J(id_bhvLllRotatingHexFlame,nil,G.land_fire_bar_flame,OBJ_LIST_LEVEL)
function G.land_arrow_lift(object)
local ok,Nd,_,Ne=aa()if not ok or object==nil then return false end
if object.oForwardVel~=12 then return false end
local f=G.land_travel_forward(object.oMoveAngleYaw,Nd,Ne)if f==1.0 or f<=0 then return false end
local k=tonumber(object.oTimer)or 0
if object.oAction==1 then
object.oArrowLiftDisplacement=12*(k+2)-384*f+372
elseif object.oAction==2 then
k=k-61
object.oArrowLiftDisplacement=12+384*f-12*(k+2)else
return false
end
return true
end
function G.land_bf_reach(object)
local ok,Nf,Ng,Nh=aa()if not ok or object==nil then return false end
local tk=object.oActivatedBackAndForthPlatformMaxOffset
if type(tk)~="number"then return false end
local f
if object.oActivatedBackAndForthPlatformVertical~=0
and object.oActivatedBackAndForthPlatformVertical~=false then
f=Ng
else
local yaw=object.oActivatedBackAndForthPlatformStartYaw
local GC,GD=coss(yaw or 0)*Nf,sins(yaw or 0)*Nh
f=U(GC*GC+GD*GD)end
if f==1.0 or f<=0 then return false end
object.oActivatedBackAndForthPlatformMaxOffset=tk*f
G.landMotion=(G.landMotion or 0)+1
return true
end
J(id_bhvArrowLift,nil,G.land_arrow_lift,OBJ_LIST_SURFACE)J(id_bhvActivatedBackAndForthPlatform,G.land_bf_reach,nil,OBJ_LIST_SURFACE)
function G.land_express_elevator(object)
local ok,_,GE=aa()if not ok or object==nil or GE<=1.0 then return false end
if object.oAction~=1 or object.oPrevAction~=1 then return false end
local yV=R(134*GE+0.5)
local n=(tonumber(object.oSubAction)or 0)+1
object.oSubAction=n
object.oTimer=R(n*133/(yV-1))-1
return true
end
local g_=1000.0
function G.land_floating_platform(object)if type(load_object_collision_model)~="function"or object==nil then return false end
local ok,Ni,vW,Nj=O()if not ok or vW<=0 or vW==1.0 then
if object.oCollisionDistance==0.0 then object.oCollisionDistance=g_ end
return false
end
if object.oCollisionDistance~=0.0 then
object.oCollisionDistance=0.0
return false
end
local rs=object.oHomeY
local yW=tonumber(object.oFloatingPlatformUnkFC)or 0
if type(rs)=="number"then
object.oPosY=rs+(vW-1.0)*yW+(object.oPosY-rs)*vW
end
e7(object,g_*P(N(Ni),vW,N(Nj)))return true
end
J(id_bhvWdwExpressElevator,nil,G.land_express_elevator,OBJ_LIST_SURFACE)J(id_bhvWdwSquareFloatingPlatform,nil,G.land_floating_platform,OBJ_LIST_SURFACE)J(id_bhvWdwRectangularFloatingPlatform,nil,G.land_floating_platform,OBJ_LIST_SURFACE)J(id_bhvJrbFloatingPlatform,nil,G.land_floating_platform,OBJ_LIST_SURFACE)
function G.land_cap_switch(object)
local ok,_,yX=O()if not ok or object==nil or yX<=0 or yX==1.0 then return false end
if yX>=1.0 then return false end
object.oPosY=object.oPosY+71.0*(yX-1.0)return true
end
J(id_bhvCapSwitch,G.land_cap_switch,nil,OBJ_LIST_SURFACE)
local ce,c5=0,1
local cy,cf=2,3
function G.land_sl_penguin(object)
local ok,Cb=aa()if not ok or object==nil or Cb==1.0 then return false end
local x,a,was=object.oPosX,object.oAction,object.oPrevAction
local near,AD=300.0*Cb,1700.0*Cb
if a==c5 and was==ce and x>=near then
object.oAction=ce
elseif a==ce and x<near then
object.oAction=c5
elseif a==cf and was==cy and x<=AD then
object.oAction=cy
elseif a==cy and x>AD then
object.oAction=cf
else
return false
end
return true
end
local j7={{1450.0,562.0,8.0},{3288.0,-1770.0,50.0}}
function G.land_chain_chomp(object)
local ok,GF,_,GG=aa()if not ok or object==nil or(GF==1.0 and GG==1.0)then return false end
for _,t in ipairs(j7)do
if object.oHomeX==t[1]and object.oHomeZ==t[2]then
local GH,GI=t[1]*GF,t[2]*GG
object.oHomeX,object.oHomeZ=GH,GI
local dx,dz=GH-object.oPosX,GI-object.oPosZ
object.oMoveAngleYaw=atan2s(dz,dx)object.oForwardVel=U(dx*dx+dz*dz)/t[3]return true
end
end
return false
end
J(id_bhvSLWalkingPenguin,nil,G.land_sl_penguin,OBJ_LIST_SURFACE)J(id_bhvChainChomp,nil,G.land_chain_chomp,OBJ_LIST_GENACTOR)J(id_bhvSslMovingPyramidWall,ed,G.land_pyramid_wall,OBJ_LIST_SURFACE)end
do
local fB=1000.0
function G.land_spindel_scale()
local ok,Nk,Nl,Cc=aa()if not ok or Cc==1.0 or Cc<=0 then return nil end
return Nk,Nl,Cc
end
local function gO(object)
local GJ,GK,s=G.land_spindel_scale()if GJ==nil then return false end
if obj_scale_xyz~=nil then ae(object,GJ,s,s)end
local i5=object.oHomeY
local floor=OF.util.optional("find_floor_height",nil,object.oPosX,i5+100,object.oPosZ)if type(floor)=="number"and floor>-10000 and floor<=i5 and GK>0 then
i5=floor+(i5-floor)/GK*s
end
object.oHomeY,object.oPosY=i5,i5
object.oHomeZ=object.oPosZ
object.oCollisionDistance=0.0
G.landMotion=(G.landMotion or 0)+1
return true
end
function G.land_spindel_loop(object)if type(load_object_collision_model)~="function"then return false end
local GL,_,s=G.land_spindel_scale()if GL==nil then
if object.oCollisionDistance==0.0 then object.oCollisionDistance=fB end
return false
end
local rt=object.oHomeZ
if type(rt)=="number"then
local step=object.oPosZ-rt
if step~=0 then
object.oPosZ=rt+step*s
object.oPosY=object.oHomeY+(object.oPosY-object.oHomeY)*s
end
end
object.oHomeZ=object.oPosZ
object.oCollisionDistance=fB*P(GL,s)load_object_collision_model()object.oCollisionDistance=0.0
return true
end
J(id_bhvSpindel,gO,G.land_spindel_loop,OBJ_LIST_SURFACE)end
do
local function ag(object)
local flags=tonumber(object.coopFlags)or 0
if OF.util.has_flag(flags,COOP_OBJ_FLAG_LUA or 0x2)or OF.util.has_flag(flags,COOP_OBJ_FLAG_NETWORK or 0x1)then
return false
end
return true
end
local function b3(a)a=R(a)%65536
if a>=32768 then a=a-65536 end
return a
end
local function dd(value,target,step)
local ru=b3(target-value)if ru>=0 then
if ru>step then return b3(value+step)end
return b3(target)end
if ru<-step then return b3(value-step)end
return b3(target)end
local function cP(value,target,step)
local vX=b3(target-value)if vX==0 then return b3(value)end
if vX>0 then return b3(value-step)end
return b3(value+step)end
local function hZ(yaw,Nm,Nn)return b3(atan2s(coss(yaw)*Nn,sins(yaw)*Nm))end
local function h_(object,x,y,z)
local dx,dy,dz=x-object.oPosX,y-object.oPosY,z-object.oPosZ
return U(dx*dx+dy*dy+dz*dz)end
local cz=setmetatable({},{__mode="k"})
local function aF(object,yY)
local ks=cz[object]if ks==nil or yY then
ks={}cz[object]=ks
end
return ks
end
G.land_npc_state=aF
local function rv(object)return cz[object]end
local function de(object)if object~=nil then cz[object]=nil end
return false
end
G.land_npc_forget=de
function G.forget_npc_states()cz=setmetatable({},{__mode="k"})end
local function le(yaw,tl,Np,Nq,Nr)
local GM,GN=sins(yaw)*Np,coss(yaw)*Nr
return b3(atan2s(coss(tl)*U(GM*GM+GN*GN),sins(tl)*Nq))end
local function bN(object,Cd,GO,Ce,h0,join)if type(cur_obj_follow_path)~="function"then return nil end
if object.oPlatformOnTrackStartWaypoint==nil then return nil end
if h0.waypoint~=nil then
object.oPlatformOnTrackPrevWaypoint=h0.waypoint
object.oPlatformOnTrackPrevWaypointFlags=h0.waypointFlags
elseif not join then
object.oPlatformOnTrackPrevWaypointFlags=0
end
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
object.oPosX,object.oPosY,object.oPosZ=x/Cd,y/GO,z/Ce
local vY=cur_obj_follow_path(0)object.oPosX,object.oPosY,object.oPosZ=x,y,z
h0.waypoint=object.oPlatformOnTrackPrevWaypoint
h0.waypointFlags=object.oPlatformOnTrackPrevWaypointFlags
local yaw=tonumber(object.oPathedTargetYaw)or 0
local yZ=tonumber(object.oPathedTargetPitch)or 0
return vY,hZ(yaw,Cd,Ce),le(yaw,yZ,Cd,GO,Ce)end
G.land_follow_vanilla=bN
G.land_route_kit={level_own=ag,s16=b3,yaw_toward=dd,turned_from=cP,scaled_yaw=hZ,npc_state=aF,follow=bN,npc_peek=rv,npc_forget=de,}do
local fW,lf,fX=-4230.0,-1344.0,1813.0
local nI=300.0
local jN=350.0
local jO,dU,jP=1,2,3
local jQ=0x400
function G.land_snowman_bottom(object)
local ok,Cf,GP,Cg=O()if not ok or object==nil or not ag(object)then return false end
local was,now=object.oPrevAction,object.oAction
if was==jO then
local y_=aF(object,(tonumber(object.oTimer)or 0)==0)
local from=cP(object.oMoveAngleYaw,object.oSnowmansBottomUnkF8,jQ)
local pT,yaw=bN(object,Cf,GP,Cg,y_)if pT==nil then return false end
object.oSnowmansBottomUnkF8=yaw
object.oMoveAngleYaw=dd(from,yaw,jQ)if pT==-1 then
object.oSnowmansBottomUnkF8=object.oMoveAngleYaw
local player=OF.util.optional("nearest_player_to_object",nil,object)if player~=nil and object.oSnowmansBottomUnk1AC==1 then
local lg=OF.util.optional("obj_angle_to_object",nil,object,player)if type(lg)=="number"and N(b3(lg-object.oMoveAngleYaw))<0x2000 then
object.oSnowmansBottomUnkF8=b3(lg)end
end
object.oAction=dU
elseif now==dU then
object.oAction=jO
end
return true
end
if was==dU and now==dU then
local GQ,Ns,GR=fW*Cf,lf*GP,fX*Cg
if h_(object,GQ,Ns,GR)>=nI then return false end
OF.util.optional("spawn_mist_particles_variable",nil,0,0,70.0)object.oMoveAngleYaw=b3(atan2s(GR-object.oPosZ,GQ-object.oPosX))object.oVelY,object.oForwardVel=80.0,15.0
object.oAction=jP
local rw=object.parentObj
if rw~=nil then rw.oAction,rw.oVelY=2,100.0 end
if SOUND_OBJ_SNOWMAN_BOUNCE~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_SNOWMAN_BOUNCE)end
return true
end
if was==jP and object.oPosX==fW and object.oPosZ==fX then
object.oPosX,object.oPosZ=fW*Cf,fX*Cg
return true
end
return false
end
local cA,eB=3,4
local c6=-994.0
function G.land_snowman_head_init(object)
local ok,Nt,Nu,Nv=O()if not ok or object==nil or not ag(object)then return false end
if object.oPosX==fW and object.oPosZ==fX and object.oPosY==c6 then
object.oPosX,object.oPosZ=fW*Nt,fX*Nv
object.oPosY=lf*Nu+jN
return true
end
return false
end
function G.land_snowman_head(object)
local ok,_,Nw=O()if not ok or object==nil or not ag(object)then return false end
if object.oPrevAction~=cA then return false end
local rest=lf*Nw+jN
local nJ=aF(object)if object.oAction==eB and rest<c6-0.5 then
object.oAction=cA
nJ.sounded=true
return true
end
if object.oAction==cA and object.oPosY<rest then
object.oPosY=rest
object.oAction=eB
if not nJ.sounded then
if SOUND_OBJ_SNOWMAN_EXPLODE~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_SNOWMAN_EXPLODE)end
OF.util.optional("play_puzzle_jingle",nil)end
nJ.sounded=nil
return true
end
return false
end
end
do
local a3={{0,-5625},{-1364,-5912},{-1403,-4609},{-1004,-5308}}
local cZ={-12406.0,1076.0,-8567.0}
local bO,nK,mo=3174.0,2100.0,200.0
local cg,ch,cB=0,1,3
local dV,j8,cC=4,5,7
local eC=60
local function nL(object,Nx,Ny)for _,nM in ipairs(a3)do
if object.oHomeX==nM[1]and object.oHomeZ==nM[2]then
object.oHomeX,object.oHomeZ=nM[1]*Nx,nM[2]*Ny
object.oYoshiTargetYaw=b3(atan2s(object.oHomeZ-object.oPosZ,object.oHomeX-object.oPosX))return true
end
end
return false
end
function G.land_yoshi(object)
local ok,vZ,uI,v_=O()if not ok or object==nil or not ag(object)then return false end
local was,now=object.oPrevAction,object.oAction
local wrote=false
if now~=was and(now==ch or now==j8)then
wrote=nL(object,vZ,v_)end
if was==cg and now==ch and bO*uI<nK then
object.oAction=cg
return true
end
local near=h_(object,object.oHomeX,bO*uI,object.oHomeZ)<mo
if was==ch then
if now==cg and not near then
object.oAction=ch
return true
elseif now==ch and near then
object.oAction=cg
return true
end
elseif was==cB then
if now==cB and near then
OF.util.optional("cur_obj_init_animation",nil,2)if SOUND_GENERAL_ENEMY_ALERT1~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_ENEMY_ALERT1)end
object.oForwardVel,object.oVelY=50.0,40.0
object.oMoveAngleYaw=-0x3FFF
object.oAction=dV
return true
elseif now==dV and not near then
object.oForwardVel,object.oVelY=10.0,0.0
object.oMoveAngleYaw=b3(object.oYoshiTargetYaw or object.oMoveAngleYaw)object.oAction=cB
return true
end
elseif was==cC then
local GS,Nz,GT=cZ[1],cZ[2],cZ[3]if now==cC and(tonumber(object.oTimer)or 0)==0 then
object.oHomeX=a3[2][1]*vZ
object.oHomeZ=a3[2][2]*v_
object.oHomeY=bO*uI
object.oPosX=object.oPosX+GS*(vZ-1.0)object.oPosY=object.oPosY+Nz*(uI-1.0)object.oPosZ=object.oPosZ+GT*(v_-1.0)return true
elseif now==cC then
local dx,dz=object.oHomeX-GS*vZ,object.oHomeZ-GT*v_
local want=U(dx*dx+dz*dz)/eC
local tm=want-(tonumber(object.oForwardVel)or 0)object.oPosX=object.oPosX+tm*sins(object.oMoveAngleYaw)object.oPosZ=object.oPosZ+tm*coss(object.oMoveAngleYaw)return true
elseif now==cg and object.oPosY==bO then
object.oPosY,object.oHomeY=bO*uI,bO*uI
if object.oPosX==a3[2][1]and object.oPosZ==a3[2][2]then
object.oPosX,object.oPosZ=a3[2][1]*vZ,a3[2][2]*v_
object.oHomeX,object.oHomeZ=object.oPosX,object.oPosZ
end
return true
end
end
return wrote
end
end
do
local e8={800.0,-150.0,300.0}
local nN,df=6500.0,8000.0
local cQ,h1=0,1
function G.land_hoot_init(object)
local ok,NA,NB,NC=O()if not ok or object==nil or not ag(object)then return false end
object.oHomeX=object.oPosX+e8[1]*NA
object.oHomeY=object.oPosY+e8[2]*NB
object.oHomeZ=object.oPosZ+e8[3]*NC
return true
end
function G.land_hoot(object)
local ok,ND,NE,NF=O()if not ok or object==nil or not ag(object)then return false end
local kt=aF(object)
local ku,kv=kt.x,kt.z
local x,z=object.oPosX,object.oPosZ
local uJ=object.oInteractStatus==(INT_STATUS_HOOT_GRABBED_BY_MARIO or 1)
local changed=false
if uJ then
local climb=nN*P(N(NE),1.0)
local was,now=object.oPrevAction,object.oAction
if was==cQ and now==h1 and object.oPosY<=climb then
object.oAction,changed=cQ,true
elseif was==cQ and now==cQ and object.oPosY>climb then
object.oAction,changed=h1,true
end
local Ch,Ci=tonumber(object.oVelX)or 0,tonumber(object.oVelZ)or 0
local tn,tp=df*N(ND),df*N(NF)if ku~=nil and x==ku and N(x+Ch)>df
and N(x+Ch)<=tn then
object.oPosX,changed=x+Ch,true
elseif N(x)>tn and ku~=nil then
object.oPosX,changed=ku,true
end
if kv~=nil and z==kv and N(z+Ci)>df
and N(z+Ci)<=tp then
object.oPosZ,changed=z+Ci,true
elseif N(z)>tp and kv~=nil then
object.oPosZ,changed=kv,true
end
end
kt.x,kt.z=object.oPosX,object.oPosZ
return changed
end
end
do
local i6={{2200.0,1250.0,-2820.0},{-6200.0,1250.0,-2800.0},{-6200.0,1250.0,1150.0}}
local eD=1500.0
local fC,fD=-2000.0,-1000.0
local lh,i7=5,7
function G.land_klepto(object)
local ok,GU,Cj,GV=O()if not ok or object==nil or not ag(object)then return false end
local was,now=object.oPrevAction,object.oAction
local target=i6[(tonumber(object.oKleptoTargetNumber)or-1)+1]
local climb=tonumber(object.oKleptoUnkF8)or 0
if target~=nil and object.oHomeX==target[1]and object.oHomeZ==target[3]and object.oHomeY==target[2]+climb then
object.oHomeX,object.oHomeZ=target[1]*GU,target[3]*GV
object.oHomeY=object.oHomeY*Cj
object.oKleptoUnkF8=climb*Cj
if now~=was then
local dx,dz=object.oHomeX-object.oPosX,object.oHomeZ-object.oPosZ
object.oKleptoUnkFC=U(dx*dx+dz*dz)/2
end
return true
end
if now==lh and was==i7 and object.oHomeY==eD then
object.oHomeY=eD*Cj
return true
end
if object.oHomeX==fC and object.oHomeZ==fD then
object.oHomeX,object.oHomeZ=fC*GU,fD*GV
return true
end
return false
end
end
do
local e9,fa,h2=-1000.0,-9000.0,-5000.0
local li=0x5A8
function G.land_castle_boo(object)
local ok,NG,_,GW=O()if not ok or object==nil or not ag(object)then return false end
if object.oHomeX~=e9 or object.oHomeZ~=fa then return false end
local NH,NI=tonumber(object.oVelX)or 0,tonumber(object.oVelZ)or 0
local Ck,z0=object.oPosX-NH,object.oPosZ-NI
local engine=b3(atan2s(fa-z0,e9-Ck))
local from=cP(object.oMoveAngleYaw,engine,li)
local GX,GY=e9*NG,fa*GW
local yaw=dd(from,b3(atan2s(GY-z0,GX-Ck)),li)
local speed=tonumber(object.oForwardVel)or 0
object.oMoveAngleYaw=yaw
object.oVelX,object.oVelZ=speed*sins(yaw),speed*coss(yaw)object.oPosX,object.oPosZ=Ck+object.oVelX,z0+object.oVelZ
object.oHomeX,object.oHomeZ=GX,GY
local tq,tr=object.oPosZ<h2,object.oPosZ<h2*GW
local m3=tonumber(object.oOpacity)or 0
if tq and not tr then
object.oOpacity=ad(m3+20,255)elseif tr and not tq then
object.oOpacity=P(m3-20,0)end
return true
end
end
do
local pU,nO=-1550.0,-1300.0
local bP,b_,aD=0,4,7
local h3,pV=0,1
local fY=7
local c7,bG=0,1
local h4,fZ=0x400,10.0
local function gP(object,NJ,NK,NL)
local kw=aF(object,(tonumber(object.oTimer)or 0)==0)
local sub=object.oSubAction
if sub~=c7 and not(sub==bG and kw.running)then
return false
end
local ts=sub==bG
local nP=tonumber(object.oMoveAngleYaw)or 0
local from=nP
if not ts then from=cP(nP,tonumber(object.oPathedTargetYaw)or 0,h4)end
local pW,v0=bN(object,NJ,NK,NL,kw)if pW==nil then return false end
if pW==-1 then
kw.running=nil
object.oForwardVel=0.0
object.oSubAction=bG
return true
end
kw.running=true
object.oSubAction=c7
object.oForwardVel=fZ
local yaw=dd(from,v0,h4)if not ts then
object.oPosX=object.oPosX+fZ*(sins(yaw)-sins(nP))object.oPosZ=object.oPosZ+fZ*(coss(yaw)-coss(nP))end
object.oMoveAngleYaw=yaw
return true
end
function G.land_ukiki(object)
local ok,NM,Cl,NN=O()if not ok or object==nil or not ag(object)then return false end
local was,now=object.oPrevAction,object.oAction
local kind=object.oBehParams2ndByte
if kind==h3 and was==b_ and now==b_
and gP(object,NM,Cl,NN)then
return true
end
if Cl==1.0 then return false end
local y=object.oPosY/Cl
if kind==pV then
local low=y<pU
if was==bP and now==aD and not low then
object.oAction=bP
return true
elseif was==bP and now==bP and low then
object.oAction=aD
return true
elseif was==aD and now==bP and low then
object.oAction=aD
return true
elseif was==aD and now==aD and not low then
object.oAction=bP
return true
end
elseif kind==h3 and was==b_
and object.oSubAction==fY and y<nO
and(tonumber(object.activeFlags)or 0)~=0 then
OF.util.optional("obj_mark_for_deletion",nil,object)return true
end
return false
end
end
do
local rx=0x875C3D/0x800
local mp=1700.0
local j9=0
local bH={1800.0,2400.0,-2400.0}
local h5=2
function G.land_camera_lakitu(object)
local ok,y0,NO,NP=O()if not ok or object==nil or not ag(object)then return false end
if object.oBehParams2ndByte~=j9 then
if object.oAction==h5 and object.oPrevAction~=h5
and object.oPosX==bH[1]and object.oPosZ==bH[3]then
object.oPosX=bH[1]*y0
object.oPosY=bH[2]*NO
object.oPosZ=bH[3]*NP
return true
end
return false
end
if y0==1.0 then return false end
local pX=gLakituState~=nil and gLakituState.curPos or nil
if pX==nil or type(pX.x)~="number"then return false end
local h6=rx*y0
local near=mp*y0
local NQ,NR=ad(near,h6),P(near,h6)if pX.x<NQ or pX.x>NR then
OF.util.optional("cur_obj_hide",nil)return true
end
OF.util.optional("cur_obj_unhide",nil)object.oPosX=h6+(h6-pX.x)return true
end
end
do
local g0,g1,h7=10.0,300.0,250.0
local mq,h8=50.0,200.0
local nQ,ms,ka,pY=400.0,32,150,20.0
local ee=1000.0
local fc,fE,fd=0,5,6
local h9={{0,1,2},{0,-1,1},{1,0,4},{-1,0,3}}
local jR={{0,204},{0,-204},{204,0},{-204,0}}
local dW,mt,g2,nR=51.0,41.0,4.0,30
local function ia(object,y4)if type(load_object_collision_model)~="function"then return end
object.oCollisionDistance=y4
load_object_collision_model()object.oCollisionDistance=0.0
end
local function lj(object)for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local v4=m~=nil and m.marioObj or nil
local on=v4~=nil and v4.platform or nil
if on~=nil and(on==object or on.parentObj==object)then return true end
end
return false
end
local mu={{x=0,y=0,z=0},{x=0,y=0,z=0},{x=0,y=0,z=0}}
local function bn(nS,x,y,z,v5)nS.x,nS.y,nS.z=0,0,0
local AE=OF.util.optional("obj_find_wall_displacement",0,nS,x,y,z,v5)return AE==1 or AE==true
end
local function nT(object,y5,v6,NS,v7)
local dir=h9[y5]
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local eE=ad(mq*P(v6,v7),h8)
local moves=mu
local nU,ry,nV
if dir[1]==0 then
local nW,v8=z+dir[2]*g1*v7,h7*v6
nU=bn(moves[1],x+v8,y,nW,eE)ry=bn(moves[2],x,y,nW,eE)nV=bn(moves[3],x-v8,y,nW,eE)else
local nX,v9=x+dir[1]*g1*v6,h7*v7
nU=bn(moves[1],nX,y,z+v9,eE)ry=bn(moves[2],nX,y,z,eE)nV=bn(moves[3],nX,y,z-v9,eE)end
local wall=ry or(nU and nV)if not wall then
local lk=(nU and moves[1])or(nV and moves[3])or nil
if lk then
local tt=dir[1]==0 and lk.z or lk.x
if tt>=1.0 or tt<=-1.0 then
wall=true
else
object.oPosX=object.oPosX+lk.x
object.oPosZ=object.oPosZ+lk.z
end
end
end
if wall then
object.oControllablePlatformUnkF8=dir[3]object.oAction=fE
if SOUND_GENERAL_QUIET_POUND1~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_QUIET_POUND1)end
end
local near=OF.util.optional("is_point_within_radius_of_any_player",true,object.oPosX,object.oPosY,object.oPosZ,nQ*P(v6,NS,v7))if near==false or near==0 then
object.oAction=fd
aF(object).again=true
end
object.oVelX=dir[1]*g0*v6
object.oVelZ=dir[2]*g0*v7
object.oPosX=object.oPosX+object.oVelX
object.oPosZ=object.oPosZ+object.oVelZ
if SOUND_ENV_ELEVATOR2~=nil then
OF.util.optional("cur_obj_play_sound_1",nil,SOUND_ENV_ELEVATOR2)end
end
local function bI(object,Cm,Cn,Co)if obj_scale_xyz==nil then return false end
Cm,Cn,Co=G.land_grow_axes(object,Cm,Cn,Co)
local size=object.header~=nil and object.header.gfx~=nil and object.header.gfx.scale or nil
if size~=nil and(size.x~=1.0 or size.y~=1.0 or size.z~=1.0)then return false end
return ae(object,Cm,G.land_signed_height(Cn),Co)end
G.land_arrow_platform_size=bI
local function f_(object)if object~=nil and object.oCollisionDistance==0.0 and ag(object)then
object.oCollisionDistance=ee
return true
end
return false
end
function G.land_arrow_platform(object)
local ok,NT,NU,NV=O()if not ok then
f_(object)return false
end
if object==nil or not ag(object)then return false end
local Cp,y6,Cq=N(NT),N(NU),N(NV)bI(object,Cp,y6,Cq)
local gF,kx=object.oAction,tonumber(object.oTimer)or 0
local was=gF
if gF==fE then
local back=object.oControllablePlatformUnkF8
local wa=sins((kx+1)*0x1000)*182.04444*10.0
if back==1 or back==2 then
object.oFaceAnglePitch=wa
else
object.oFaceAngleRoll=wa
end
local base=tonumber(object.oControllablePlatformUnkFC)or object.oPosY
object.oPosY=base+sins((kx+1)*0x2000)*pY*y6
if kx+1>=ms then
object.oFaceAnglePitch,object.oFaceAngleRoll=0,0
object.oPosY=base
object.oAction=back
end
elseif gF==fd then
if lj(object)then
object.oAction=fc
OF.util.optional("cur_obj_unhide",nil)elseif OF.util.optional("obj_flicker_and_disappear",false,object,ka)==true then
object.activeFlags=ACTIVE_FLAG_ACTIVE or 1
OF.util.optional("cur_obj_unhide",nil)object.oPosX,object.oPosY,object.oPosZ=object.oHomeX,object.oHomeY,object.oHomeZ
object.oVelX,object.oVelZ=0,0
object.oAction=fc
aF(object).again=nil
end
elseif gF==fc then
if aF(object).again and kx>30 then object.oAction=fd end
elseif h9[gF]~=nil then
nT(object,gF,Cp,y6,Cq)end
local sync=tonumber(object.oSyncID)if object.oAction~=was and sync~=nil and sync~=0
and OF.util.optional("sync_object_is_owned_locally",false,sync)==true then
OF.util.optional("network_send_object",nil,object,true)end
ia(object,ee*P(Cp,y6,Cq))return true
end
local function c8(object)
local ok,GZ,G_,G0=O()if not ok then
if f_(object)then
local own=jR[object.oBehParams2ndByte]if own~=nil then
object.oParentRelativePosX,object.oParentRelativePosZ=own[1],own[2]end
end
return false
end
if object==nil or not ag(object)then return false end
local ib,kind=object.parentObj,object.oBehParams2ndByte
local at=jR[kind]if ib==nil or at==nil then return false end
local G1,G2,G3=N(GZ),N(G_),N(G0)object.oTimer,object.oAction=0,0
local fe=aF(object)
local y=fe.y or dW
local wc=ib.oAction==kind
if wc then
y=P(y-g2,mt)fe.up=0
elseif y<dW then
y=ad(y+g2,dW)fe.up=0
else
fe.up=(fe.up or 0)+1
end
local m=gMarioStates[0]
local wd=m~=nil and m.marioObj or nil
if not wc and y>=dW and fe.up>nR and wd~=nil
and wd.platform==object then
ib.oAction=kind
if SOUND_GENERAL_MOVING_PLATFORM_SWITCH~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_MOVING_PLATFORM_SWITCH)end
OF.util.optional("network_send_object",nil,ib,true)end
fe.y=y
object.oParentRelativePosX=at[1]*GZ
object.oParentRelativePosY=y*G_
object.oParentRelativePosZ=at[2]*G0
local NW,NX,NY=G.land_grow_axes(object,G1,G2,G3)ae(object,NW,G.land_signed_height(NX),NY)ia(object,ee*P(G1,G2,G3))return true
end
G.land_arrow_button=c8
J(id_bhvControllablePlatform,de,G.land_arrow_platform,OBJ_LIST_SURFACE)J(id_bhvControllablePlatformSub,de,c8,OBJ_LIST_SURFACE)end
do
local f0=1500.0
local fF=3
local nY=160.0
local mv=300.0
local nZ,pZ,ic=1000.0,2000.0,2500.0
local ci=2
local function i8(NZ,N_,N0)return P(N(NZ),N(N_),N(N0))end
function G.land_thwomp_slam(object)
local ok,N1,N2,N3=O()if not ok or object==nil then return false end
if object.oAction~=fF or object.oPrevAction~=fF
or(tonumber(object.oTimer)or 0)~=0 then return false end
local s=i8(N1,N2,N3)
local n_=gMarioStates[0]~=nil and gMarioStates[0].marioObj or nil
if s<=1.0 or n_==nil then return false end
local d=h_(object,n_.oPosX,n_.oPosY,n_.oPosZ)if d<f0 or d>=f0*s then return false end
OF.util.optional("cur_obj_shake_screen",nil,SHAKE_POS_SMALL or 1)if SOUND_OBJ_THWOMP~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_THWOMP)end
return true
end
local function mw(object,m)
local rz=m.marioObj
if rz==nil then return false end
local m4=OF.util.optional("obj_check_if_collided_with_object",0,object,rz)if m4~=1 and m4~=true then return false end
if N(b3((tonumber(object.oMoveAngleYaw)or 0)-(tonumber(rz.oMoveAngleYaw)or 0)))<=0x6000 then return false end
return m.action==ACT_JUMP_KICK or m.action==ACT_WALL_KICK_AIR
end
function G.land_kickable_board(object)
local ok,_,N4=O()if not ok or object==nil or not ag(object)then return false end
local G4=N(N4)
local n0=aF(object)
local start=n0.timer
n0.timer=(tonumber(object.oTimer)or 0)+1
if G4>=1.0 or object.oPrevAction~=1 or object.oAction~=1 then return false end
if start==nil or start<=30 or object.oTimer~=0 then return false end
local m=OF.util.optional("nearest_mario_state_to_object",nil,object)or gMarioStates[0]if m==nil or m.marioObj==nil then return false end
if m.marioObj.oPosY<=object.oPosY+nY*G4 then return false end
if not mw(object,m)then return false end
object.oAction=2
n0.timer=nil
if SOUND_GENERAL_BUTTON_PRESS_2~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_BUTTON_PRESS_2)end
local sync=tonumber(object.oSyncID)if sync~=nil and sync~=0
and OF.util.optional("sync_object_is_owned_locally",false,sync)==true then
OF.util.optional("network_send_object",nil,object,true)end
return true
end
function G.land_plank_fall(object)
local ok,N5,N6,N7=O()if not ok or object==nil or object.oPrevAction~=2 then return false end
local s=i8(N5,N6,N7)
local floor=tonumber(object.oFloorHeight)if s==1.0 or floor==nil then return false end
local under=object.oPosY<floor-mv*s
if object.oAction==3 and not under then
object.oAction=2
return true
elseif object.oAction==2 and under then
object.oAction=3
return true
end
return false
end
function G.land_donut(object)
local ok,N8,N9,Oa=O()if not ok or object==nil or not ag(object)then return false end
local s=i8(N8,N9,Oa)if s==1.0 then return false end
local player=OF.util.optional("nearest_player_to_object",nil,object)if player==nil and gMarioStates[0]~=nil then player=gMarioStates[0].marioObj end
if player==nil then return false end
local d=h_(object,player.oPosX,player.oPosY,player.oPosZ)
local was,now=object.oPrevAction,object.oAction
if was==ci then
local back=d>nZ*s and d<pZ*s
if now~=ci and not back then
OF.util.optional("cur_obj_hide",nil)
OF.util.optional("cur_obj_become_intangible",nil)object.oPosX,object.oPosY,object.oPosZ=object.oHomeX,object.oHomeY,object.oHomeZ
object.oAction=ci
return true
elseif now==ci and back then
OF.util.optional("cur_obj_unhide",nil)
OF.util.optional("cur_obj_become_tangible",nil)object.oAction=0
return true
end
return false
end
if now==ci and d>ic and d<=ic*s then
local flags=object.activeFlags
OF.util.optional("obj_explode_and_spawn_coins",nil,150.0,1)object.activeFlags=flags
if SOUND_GENERAL_DONUT_PLATFORM_EXPLOSION~=nil then
OF.util.optional("create_sound_spawner",nil,SOUND_GENERAL_DONUT_PLATFORM_EXPLOSION)end
OF.util.optional("network_send_object",nil,object,true)return true
end
return false
end
J(id_bhvThwomp,nil,G.land_thwomp_slam,OBJ_LIST_SURFACE)J(id_bhvThwomp2,nil,G.land_thwomp_slam,OBJ_LIST_SURFACE)J(id_bhvGrindel,nil,G.land_thwomp_slam,OBJ_LIST_SURFACE)J(id_bhvKickableBoard,nil,G.land_kickable_board,OBJ_LIST_SURFACE)J(id_bhvTumblingBridgePlatform,nil,G.land_plank_fall,OBJ_LIST_SURFACE)J(id_bhvDonutPlatform,nil,G.land_donut,OBJ_LIST_SURFACE)end
do
local ff,ie,mx=973.0,626.0,717.0
local n1=4
local jS,n2=8.0,620.0
local p_={[0]=-206.0,[1]=0.0,[2]=-413.0}
local n3=5.0
local f1=500.0
local ig=0x10
function G.land_ghost_hunt_boo(object)
local ok,Ob,_,Oc=O()if not ok or object==nil or not ag(object)then return false end
if object.oAction~=n1 or object.oBehParams2ndByte~=0 then return false end
if object.oPosX~=ff or object.oPosZ~=ie then return false end
object.oPosX,object.oPosZ=ff*Ob,ie*Oc
return true
end
function G.land_boo_step_init(object)
local ok,G5,Cr,G6=O()if not ok or object==nil or not ag(object)then return false end
local G7,G8=object.oHomeX,object.oHomeZ
if N(G7-ff)>300 or N(G8-mx)>300 then return false end
object.oHomeX,object.oHomeY,object.oHomeZ=G7*G5,object.oHomeY*Cr,G8*G6
object.oPosX,object.oPosZ=object.oHomeX,object.oHomeZ
local tu=aF(object,true)tu.y=object.oHomeY-(n2-jS)*N(Cr)object.oPosY=tu.y
bh(object,N(G5),N(Cr),N(G6))return true
end
function G.land_boo_step(object)
local ok,_,G9=O()if not ok or object==nil then return false end
local dX=cz[object]if dX==nil or dX.y==nil or object.oPrevAction~=1 then return false end
local top=(p_[object.oBehParams2ndByte]or 0.0)*G9
dX.y=dX.y+jS*N(G9)if dX.y>top then
dX.y=top
object.oAction=2
else
object.oAction=1
end
object.oPosY=dX.y
if object.oAction==2 then dX.y=nil end
return true
end
function G.land_bookshelf(object)
local ok,Ha=O()if not ok or object==nil or Ha==1.0 then return false end
if object.oAction~=1 or object.oPrevAction~=1 then return false end
object.oPosX=object.oPosX+n3*(Ha-1.0)return true
end
function G.land_tiny_summit(object)
local ok,Od,Oe,Of=O()if not ok or object==nil or not ag(object)then return false end
if object.oAction~=0 then return false end
local s=P(N(Od),N(Oe),N(Of))if s<=1.0 then return false end
local header=object.header
local flags=header~=nil and header.gfx~=nil and header.gfx.node~=nil
and header.gfx.node.flags or 0
if OF.util.has_flag(tonumber(flags)or 0,ig)then return false end
local m=OF.util.optional("nearest_mario_state_to_object",nil,object)or gMarioStates[0]
local n4=m~=nil and m.marioObj or nil
if n4==nil then return false end
local d=h_(object,n4.oPosX,n4.oPosY,n4.oPosZ)if d<f1 or d>=f1*s then return false end
local m5=OF.util.optional("mario_is_ground_pound_landing",false,m)if m5~=true and m5~=1 then return false end
object.oAction=1
OF.util.optional("spawn_triangle_break_particles",nil,20,138,0.3,3)if SOUND_GENERAL_ACTIVATE_CAP_SWITCH~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_GENERAL_ACTIVATE_CAP_SWITCH)end
OF.util.optional("cur_obj_hide",nil)
OF.util.optional("network_send_object",nil,object,true)return true
end
J(id_bhvGhostHuntBigBoo,nil,G.land_ghost_hunt_boo,OBJ_LIST_GENACTOR)J(id_bhvBooBossSpawnedBridge,G.land_boo_step_init,G.land_boo_step,OBJ_LIST_SURFACE)J(id_bhvHauntedBookshelf,nil,G.land_bookshelf,OBJ_LIST_SURFACE)J(id_bhvThiTinyIslandTop,nil,G.land_tiny_summit,OBJ_LIST_DEFAULT)end
J(id_bhvSnowmansBottom,nil,G.land_snowman_bottom,OBJ_LIST_GENACTOR)J(id_bhvSnowmansHead,G.land_snowman_head_init,G.land_snowman_head,OBJ_LIST_DEFAULT)J(id_bhvYoshi,nil,G.land_yoshi,OBJ_LIST_GENACTOR)J(id_bhvHoot,G.land_hoot_init,G.land_hoot,OBJ_LIST_POLELIKE)J(id_bhvKlepto,nil,G.land_klepto,OBJ_LIST_GENACTOR)J(id_bhvBooInCastle,nil,G.land_castle_boo,OBJ_LIST_DEFAULT)J(id_bhvUkiki,nil,G.land_ukiki,OBJ_LIST_GENACTOR)J(id_bhvMacroUkiki,nil,G.land_ukiki,OBJ_LIST_GENACTOR)J(id_bhvCameraLakitu,nil,G.land_camera_lakitu,OBJ_LIST_DEFAULT)end
function G.land_layout_child(object,Og,Oh,Oi)if object==nil or obj_has_behavior_id==nil then return false end
local function is(id)return id~=nil and obj_has_behavior_id(object,id)~=0 end
local ok,layout=pcall(function()return is(id_bhvTumblingBridgePlatform)or is(id_bhvDonutPlatform)or is(id_bhvLllWoodPiece)or is(id_bhvCoffin)end)if not(ok and layout)then return false end
local ih=object.parentObj
if ih==nil then return false end
local Hb,py,Hc=ih.oPosX,ih.oPosY,ih.oPosZ
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local y7=object.oHomeX==x and object.oHomeY==y and object.oHomeZ==z
object.oPosX=Hb+(x-Hb)*Og
object.oPosY=py+(y-py)*Oh
object.oPosZ=Hc+(z-Hc)*Oi
if y7 then
object.oHomeX,object.oHomeY,object.oHomeZ=object.oPosX,object.oPosY,object.oPosZ
end
return true
end
do
local i9=setmetatable({},{__mode="k"})
local function rA(coin,object,Hd,py,He,Oj,Ok,Ol)
local Cs,Ct,Cu=coin.oParentRelativePosX,coin.oParentRelativePosY,coin.oParentRelativePosZ
if type(Cs)~="number"or type(Ct)~="number"or type(Cu)~="number"then
Cs,Ct,Cu=coin.oPosX-Hd,coin.oPosY-py,coin.oPosZ-He
end
coin.oPosX=Hd+Cs*Oj
coin.oPosZ=He+Cu*Ol
if(tonumber(coin.oTimer)or 0)>0 and(tonumber(coin.oCoinUnkF8)or 0)~=0 then
local floor=OF.util.optional("find_floor_height",nil,coin.oPosX,py+300.0,coin.oPosZ)if type(floor)=="number"and floor>-10000 then coin.oPosY=floor end
else
coin.oPosY=py+Ct*Ok
end
end
function G.land_coin_formation(object)
local ok,Om,Hf,On=O()if not ok or object==nil then return false end
if object.oAction~=1 then return false end
if object.oPrevAction==0 then i9[object]=nil end
if i9[object]==T then return false end
if id_bhvCoinFormationSpawn==nil then return false end
if not G.land_route_kit.level_own(object)then return false end
i9[object]=T
local Oo,Op=N(Om),N(On)
local Oq=ad(1.0,N(Hf))*(Hf<0 and-1.0 or 1.0)
local Os,py,Ot=object.oPosX,object.oPosY,object.oPosZ
local rB=0
for _,id in ipairs({id_bhvCoinFormationSpawn,id_bhvYellowCoin})do
local coin=OF.util.optional("obj_get_first_with_behavior_id",nil,id)
local guard=0
while coin~=nil and guard<512 do
if coin.parentObj==object and coin.activeFlags~=0 then
rA(coin,object,Os,py,Ot,Oo,Oq,Op)rB=rB+1
end
guard=guard+1
coin=OF.util.optional("obj_get_next_with_same_behavior_id",nil,coin)end
end
return rB>0
end
J(id_bhvCoinFormation,nil,G.land_coin_formation,OBJ_LIST_SPAWNER)
local n5,n6,p0,p1=400.0,0x30000,200,-190.0
local kb=0x0000FF00
function G.land_wooden_post(object)
local ok,Ou,Ov,Ow=O()if not ok or object==nil then return false end
local Hg,Hh,Hi=N(Ou),N(Ov),N(Ow)
local off=tonumber(object.oWoodenPostOffsetY)or 0
if off~=0 then
local we=tonumber(object.oHomeY)if we~=nil then object.oPosY=we+P(off,p1)*Hh end
return true
end
local Ox=tonumber(object.oBehParams)or 0
if R(Ox/0x100)%0x100~=0 then return false end
if not G.land_route_kit.level_own(object)then return false end
local bu=G.land_route_kit.npc_state(object)
local player=OF.util.optional("nearest_player_to_object",nil,object)if player==nil then return false end
local dx,dy,dz=player.oPosX-object.oPosX,player.oPosY-object.oPosY,player.oPosZ-object.oPosZ
local near=U((dx/Hg)^2+(dy/Hh)^2+(dz/Hi)^2)<=n5
local ky=atan2s(dz,dx)if not near then
bu.total,bu.timer=0,0
else
local step=(ky-(bu.lastAngle or ky))%0x10000
if step>=0x8000 then step=step-0x10000 end
bu.total=(bu.total or 0)+step
bu.timer=(bu.timer or 0)+1
end
bu.lastAngle=ky
local f=P(Hg,Hi,1.0)object.oWoodenPostTotalMarioAngle=bu.total
object.oWoodenPostPrevAngleToMario=ky
object.oTimer=R((bu.timer or 0)/f)if near and N(bu.total)>n6 and bu.timer<p0*f then
OF.util.optional("obj_spawn_loot_yellow_coins",nil,object,5,20.0)
OF.util.optional("set_object_respawn_info_bits",nil,object,1)object.oBehParams=kb
OF.util.optional("network_send_object",nil,object,true)bu.total,bu.timer=0,0
end
return true
end
J(id_bhvWoodenPost,nil,G.land_wooden_post,OBJ_LIST_SURFACE)
local my,mz,mA=1100.0,3328.0,1164.0
local ii,ij,ja=1000.0,160.0,30.0
local dY,eF,dZ=1500.0,500.0,0x1500
local p2,ll,lm=0,1,2
function G.land_snowman_wind(object)
local ok,Hj,Hk,Hl=O()if not ok or object==nil then return false end
if not G.land_route_kit.level_own(object)then return false end
local Hm,y8,Hn=N(Hj),N(Hk),N(Hl)
local sub=object.oSubAction
if sub==p2 then
local m=gMarioStates[0]
local ln=m~=nil and m.marioObj or nil
if ln==nil or m.visibleToObjects==false or m.visibleToObjects==0 then return false end
local dx,dz=(ln.oPosX-my*Hj)/Hm,(ln.oPosZ-mA*Hl)/Hn
local py=mz*Hk
local Ho=ACT_FLAG_AIR~=nil and OF.util.has_flag(tonumber(m.action)or 0,ACT_FLAG_AIR)if U(dx*dx+dz*dz)<ii and py<ln.oPosY+ij*y8
and ln.oPosY<py+ja*y8 and not Ho
and OF.util.optional("mario_ready_to_speak",0,m)~=0 then
object.oSubAction=ll
return true
end
return false
end
if sub~=lm then return false end
local player=OF.util.optional("nearest_player_to_object",nil,object)if player==nil then return false end
local dx,dy,dz=player.oPosX-object.oPosX,player.oPosY-object.oPosY,player.oPosZ-object.oPosZ
if U(dx*dx+dy*dy+dz*dz)<dY
and N(player.oPosY-object.oHomeY)<eF then return false end
local vanilla=U((dx/Hm)^2+(dy/y8)^2+(dz/Hn)^2)if vanilla>=dY or N(player.oPosY-object.oHomeY)/y8>=eF then
return false
end
local wg=atan2s(dz,dx)
local base=tonumber(object.oSLSnowmanWindOriginalYaw)or 0
local off=(wg-base)%0x10000
if off>=0x8000 then off=off-0x10000 end
if off>dZ then off=dZ elseif off<-dZ then off=-dZ end
object.oMoveAngleYaw=(base+off)%0x10000
OF.util.optional("cur_obj_spawn_strong_wind_particles",nil,12,3.0,0,0,0)if SOUND_AIR_BLOW_WIND~=nil then
OF.util.optional("cur_obj_play_sound_1",nil,SOUND_AIR_BLOW_WIND)end
return true
end
function G.land_wind_particle(object)
local ok,Oy,Oz,OA=O()if not ok or object==nil then return false end
local OB,OC,OD=N(Oy),N(Oz),N(OA)
local yaw=tonumber(object.oMoveAngleYaw)or 0
local across=U((sins(yaw)*OB)^2+(coss(yaw)*OD)^2)object.oForwardVel=(tonumber(object.oForwardVel)or 0)*across
object.oVelY=(tonumber(object.oVelY)or 0)*OC
return true
end
J(id_bhvSLSnowmanWind,nil,G.land_snowman_wind,OBJ_LIST_DEFAULT)J(id_bhvStrongWindParticle,G.land_wind_particle,nil,OBJ_LIST_POLELIKE)
local n7=2000.0
local rC=4
function G.land_flamethrower(object)
local ok,OE,OG,OH=O()if not ok or object==nil or object.oAction~=0 then return false end
if not G.land_route_kit.level_own(object)then return false end
if LEVEL_BBH~=nil and gNetworkPlayers[0]~=nil
and gNetworkPlayers[0].currLevelNum==LEVEL_BBH then return false end
local m=OF.util.optional("nearest_mario_state_to_object",nil,object)if m==nil or m.playerIndex~=0 or m.marioObj==nil then return false end
local rD=m.marioObj
local dx,dy,dz=rD.oPosX-object.oPosX,rD.oPosY-object.oPosY,rD.oPosZ-object.oPosZ
local vanilla=U((dx/N(OE))^2+(dy/N(OG))^2+(dz/N(OH))^2)if vanilla>=n7 then return false end
object.oAction=1
OF.util.optional("network_send_object",nil,object,true)return true
end
function G.land_flame(object)
local ok,OI,OJ,OK=O()if not ok or object==nil then return false end
local AF=tonumber(object.oForwardVel)or 0
if object.oBehParams2ndByte==rC then
object.oForwardVel=AF*N(OJ)else
local yaw=tonumber(object.oMoveAngleYaw)or 0
object.oForwardVel=AF*U((sins(yaw)*OI)^2+(coss(yaw)*OK)^2)end
return true
end
J(id_bhvFlamethrower,nil,G.land_flamethrower,OBJ_LIST_DEFAULT)J(id_bhvRrRotatingBridgePlatform,nil,G.land_flamethrower,OBJ_LIST_SURFACE)J(id_bhvFlamethrowerFlame,G.land_flame,nil,OBJ_LIST_GENACTOR)end
do
local mB,mC=1000.0,1200.0
function G.land_bridge_reach(object)
local ok,OL,_,OM=aa()if not ok or object==nil then return false end
local f=P(OL,OM)if f<=1.0 then return false end
local ik=object.oAction
if ik~=0 and not(ik==3 and object.oPrevAction==2)then return false end
local dm=nil
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local n8=m~=nil and m.marioObj or nil
if n8~=nil and(type(is_player_active)~="function"or is_player_active(m)~=0)then
local dx,dy,dz=n8.oPosX-object.oPosX,n8.oPosY-object.oPosY,n8.oPosZ-object.oPosZ
local d=U(dx*dx+dy*dy+dz*dz)if dm==nil or d<dm then dm=d end
end
end
if dm==nil then return false end
if ik==0 and dm<mB*f then
object.oAction=1
return true
end
if ik==3 and dm<=mC*f then
object.oAction=2
return true
end
return false
end
local function hq(object)
local ok,Cv,Cw,Cx=aa()if not ok or object==nil or obj_scale_xyz==nil then return false end
Cv,Cw,Cx=G.land_grow_axes(object,Cv,Cw,Cx)return ae(object,Cv,G.land_signed_height(Cw),Cx)end
G.land_bridge_size=hq
J(id_bhvWfTumblingBridge,G.land_bridge_size,G.land_bridge_reach,OBJ_LIST_SPAWNER)J(id_bhvBbhTumblingBridge,G.land_bridge_size,G.land_bridge_reach,OBJ_LIST_SPAWNER)J(id_bhvLllTumblingBridge,G.land_bridge_size,nil,OBJ_LIST_SPAWNER)end
local f2=10000.0
local function aP(object)if type(load_object_collision_model)~="function"then return false end
local ok,_,ON=aa()
local wh=(object.oCollisionDistance==0.0)if not ok then
if wh then object.oCollisionDistance=f2 end
return false
end
local header=object.header
local AG=header~=nil and header.gfx or nil
local scale=AG~=nil and AG.scale or nil
if scale==nil then return false end
if not wh then
object.oCollisionDistance=0.0
return false
end
local wi=scale.y
if type(wi)~="number"then return false end
object.oCollisionDistance=f2
scale.y=wi*G.land_signed_height(ON)load_object_collision_model()object.oCollisionDistance=0.0
return true
end
G.land_squish_platform=aP
local function hr(object)if type(load_object_collision_model)~="function"then return false end
local ok=aa()if not ok then return aP(object)end
G.landMotion=(G.landMotion or 0)+1
return aP(object)end
J(id_bhvSquishablePlatform,hr,aP)
local jT=1
local n9=2
local kc=510.0
local rE=152
local function il(object)
local yaw=object.oMoveAngleYaw
if type(yaw)~="number"then return false end
return N(sins(yaw))>0.999
end
local function cD(object)
local ok,Cy=aa()if not ok then return false end
if Cy<=1.0 then return false end
if not il(object)then return false end
local running=object.oPrevAction
local tv=object.oTimer
local wj=object.oWFSlidBrickPtfmMovVel
if type(running)~="number"or type(tv)~="number"then return false end
if running==jT and type(wj)=="number"and wj~=0.0
and tv>=500.0/wj then
local wk=object.oHomeX
if type(wk)=="number"then
object.oPosX=wk+kc*Cy
end
end
if object.oAction~=running then return false end
if running~=jT and running~=n9 then return false end
local count=object.oSubAction
if type(count)~="number"then count=0 end
count=count+1
object.oSubAction=count
object.oTimer=R(count/Cy)-1
return true
end
G.land_brick_leg=cD
local function im(object)
local ok,y9=aa()if not ok then return false end
if y9<1.0 or not il(object)then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
G.landMotion=(G.landMotion or 0)+1
if y9>1.0 then
local tw=object.areaTimerDuration
if type(tw)=="number"and tw==rE then
object.areaTimerDuration=math.ceil(60*y9)+math.ceil(90*y9)+2
end
end
return cD(object)end
J(id_bhvWfSlidingPlatform,im,cD)do
local io=141
local p3=141
local lo=1
local mD=1
local kd=3
local function fg(wl)
local p4=io*wl
local lp=p4<0.0
local climbs=R(N(p4)+0.5)if climbs<lo then return lo,false,lp end
return climbs,true,lp
end
G.land_tower_lift_climb=fg
local function cj(object)
local ok,_,OO=O()if not ok then return false end
local ip=object.oAction
if type(ip)~="number"then return false end
if ip~=object.oPrevAction then return false end
if ip~=mD and ip~=kd then return false end
local climbs=fg(OO)if climbs==io then return false end
local count=object.oSubAction
if type(count)~="number"then count=0 end
count=count+1
object.oSubAction=count
object.oTimer=R(count*p3/climbs)-1
return true
end
G.land_tower_lift=cj
local function fh(object)
local ok,_,OP=O()if not ok then return false end
local _,exact,rF=fg(OP)if exact and not rF then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return cj(object)end
J(id_bhvTowerPlatformGroup,G.land_tower_group_init,nil)J(id_bhvWfElevatorTowerPlatform,fh,cj)end
do
local function ef(object,rG,rH,rI,kept)
local ok,za,wm,zb=O()if not ok then return false end
if kept then
local OQ=wm<0 and-1.0 or 1.0
za,zb=ad(1.0,N(za)),ad(1.0,N(zb))wm=OQ*ad(1.0,N(wm))if za==1.0 and zb==1.0 and wm==1.0 then return false end
end
local Hp,Hq,Hr=object.oPosX,object.oPosY,object.oPosZ
if type(Hp)~="number"or type(Hq)~="number"or type(Hr)~="number"or type(rG)~="number"or type(rH)~="number"or type(rI)~="number"then return false end
local dx,dy,dz=G.land_attach_offset(Hp-rG,Hq-rH,Hr-rI,za,wm,zb)if dx==nil then return false end
object.oPosX,object.oPosY,object.oPosZ=rG+dx,rH+dy,rI+dz
return true
end
local function d_(object)
local iq=object.parentObj
if iq==nil then return false end
return ef(object,iq.oCloudCenterX,iq.oCloudCenterY,iq.oPosZ,true)end
local function fi(object)
local wrote=d_(object)if wrote then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return wrote
end
J(id_bhvCloudPart,fi,d_,OBJ_LIST_DEFAULT)
local mE,f3=0,30000.0
local p5,oa,mF,fG=1650.0,2300.0,440.0,2000.0
local function ke(object)for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local wn=m~=nil and m.marioObj or nil
if wn~=nil and wn.platform==object then return true end
end
return false
end
local function eg(object)
local ok,OR,_,OS=O()if not ok or object==nil then
if object~=nil and object.oCollisionDistance==0.0 then
object.oCollisionDistance=f3
G.land_route_kit.npc_forget(object)end
return false
end
local Cz,CA=object.oHomeX,object.oHomeZ
if type(Cz)~="number"or type(CA)~="number"then return false end
local kit=G.land_route_kit
local lq,wo,ob=kit.s16,kit.yaw_toward,kit.scaled_yaw
local zc,zd=N(OR),N(OS)
local ah=kit.npc_state(object)if ah.vx==nil then
ah.vx,ah.vz=object.oPosX-Cz,object.oPosZ-CA
ah.yaw=lq(tonumber(object.oMoveAngleYaw)or 0)ah.yawVel=tonumber(object.oDorrieYawVel)or 0
else
local wp=tonumber(ah.fvel)or 0
ah.vx=ah.vx+wp*sins(ah.yaw)ah.vz=ah.vz+wp*coss(ah.yaw)
local lr=atan2s(-ah.vz,-ah.vx)
local d=U(ah.vx*ah.vx+ah.vz*ah.vz)
local tx=mF*coss(tonumber(object.oDorrieNeckAngle)or 0)*coss(ah.yaw-lr)
local Hs,Ht=p5+tx,oa+tx
if d<Hs or d>Ht then
d=ad(P(d,Hs),Ht)ah.vx,ah.vz=-d*sins(lr),-d*coss(lr)end
if object.oAction==mE and not ke(object)and(tonumber(object.oForwardVel)or 0)~=0 then
local turn=0x4000-atan2s(fG,d-fG)if lq(ah.yaw-lr)<0 then turn=-turn end
local target=lq(lr+turn)ah.yawVel=wo(ah.yawVel,R(lq(target-ah.yaw)/50),5)ah.yaw=lq(ah.yaw+ah.yawVel)else
local y=tonumber(object.oMoveAngleYaw)or 0
ah.yaw=lq(atan2s(coss(y)/zd,sins(y)/zc))ah.yawVel=tonumber(object.oDorrieYawVel)or 0
end
end
ah.fvel=tonumber(object.oForwardVel)or 0
local was=tonumber(object.oMoveAngleYaw)or 0
local drawn=ob(ah.yaw,zc,zd)object.oPosX,object.oPosZ=Cz+ah.vx*zc,CA+ah.vz*zd
object.oMoveAngleYaw,object.oFaceAngleYaw=drawn,drawn
object.oDorrieYawVel=ah.yawVel
object.oAngleVelYaw=lq(drawn-was)if type(load_object_collision_model)=="function"then
object.oCollisionDistance=f3*P(zc,zd,1.0)load_object_collision_model()object.oCollisionDistance=0.0
end
return true
end
G.land_dorrie=eg
local function hs(object)G.land_route_kit.npc_state(object,true)
local wrote=eg(object)if wrote then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return wrote
end
J(id_bhvDorrie,hs,eg,OBJ_LIST_SURFACE)G.EYEROK_REACH=400
G.EYEROK_FAR=100000
function G.eyerok_sees_front(object,CB)if object==nil or type(object.oPosZ)~="number"then return false end
if type(CB)~="number"or CB==0.0 then return false end
local CC=object.oPosZ
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local rJ=m~=nil and m.marioObj or nil
local wq=rJ~=nil and(type(is_player_active)~="function"or is_player_active(m)~=0)if wq and type(rJ.oPosZ)=="number"and(rJ.oPosZ-CC)/CB>=G.EYEROK_REACH then
return true
end
end
return false
end
function G.land_eyerok(object)
local ok,_,_,CD=O()if not ok or CD==1.0 then return false end
if CD>1.0 then return false end
if object==nil or type(object.oPosZ)~="number"then return false end
if G.eyerok_sees_front(object,CD)then
object.oHomeZ=object.oPosZ-G.EYEROK_FAR
else
object.oHomeZ=object.oPosZ+G.EYEROK_FAR
end
return true
end
J(id_bhvEyerokBoss,nil,G.land_eyerok,OBJ_LIST_GENACTOR)do
local mG=500.0
local lt,jb=0,1
function G.land_eyerok_wake(object)
local ok,OT,OU,OV=O()if not ok or object==nil or object.oAction~=lt then return false end
if(tonumber(object.oTimer)or 0)==0 then return false end
local sync=object.parentObj~=nil and tonumber(object.parentObj.oSyncID)or nil
if sync~=nil and sync~=0
and OF.util.optional("sync_object_is_owned_locally",true,sync)==false then
return false
end
local player=OF.util.optional("nearest_player_to_object",nil,object)if player==nil then return false end
local dx=(player.oPosX-object.oPosX)/N(OT)
local dy=(player.oPosY-object.oPosY)/N(OU)
local dz=(player.oPosZ-object.oPosZ)/N(OV)if U(dx*dx+dy*dy+dz*dz)>=mG then return false end
if SOUND_OBJ_EYEROK_EXPLODE~=nil then
OF.util.optional("cur_obj_play_sound_2",nil,SOUND_OBJ_EYEROK_EXPLODE)end
object.oAction=jb
OF.util.optional("network_send_object",nil,object,true)return true
end
J(id_bhvEyerokBoss,nil,G.land_eyerok_wake,OBJ_LIST_GENACTOR)
local f4,g3=0,1
local p6,oc=800.0,1000.0
G.landMinionPlaced=setmetatable({},{__mode="k"})
function G.land_minion_placed(object)if object==nil then return false end
local mark=G.landMinionPlaced[object]return mark~=nil and mark==object.oHomeX
end
function G.land_bully_minions(object)
local ok,OW,OX,OY=O()if not ok or object==nil or id_bhvSmallBully==nil then return false end
if not G.land_route_kit.level_own(object)then return false end
local lu=0
local av=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvSmallBully)
local guard=0
while av~=nil and guard<64 do
if av.parentObj==object and(tonumber(av.oTimer)or 0)==0 then
av.oPosX,av.oPosY,av.oPosZ=av.oPosX*OW,av.oPosY*OX,av.oPosZ*OY
av.oHomeX,av.oHomeY,av.oHomeZ=av.oPosX,av.oPosY,av.oPosZ
local at=av.header~=nil and av.header.gfx~=nil and av.header.gfx.pos or nil
if at~=nil then at.x,at.y,at.z=av.oPosX,av.oPosY,av.oPosZ end
G.landMinionPlaced[av]=av.oHomeX
lu=lu+1
end
guard=guard+1
av=OF.util.optional("obj_get_next_with_same_behavior_id",nil,av)end
return lu>0
end
local function ir(object,p7,OZ,O_,O0)for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local od=m~=nil and m.marioObj or nil
if od~=nil and(type(is_player_active)~="function"or is_player_active(m)~=0)and m.visibleToObjects~=false and m.visibleToObjects~=0 then
local dx=(od.oPosX-object.oHomeX)/N(OZ)
local dy=(od.oPosY-object.oPosY)/N(O_)
local dz=(od.oPosZ-object.oHomeZ)/N(O0)if dx*dx+dy*dy+dz*dz<p7*p7 then return true end
end
end
return false
end
function G.land_bully_territory(object)
local ok,Hu,Hv,Hw=O()if not ok or object==nil then return false end
if not G.land_route_kit.level_own(object)and not G.land_minion_placed(object)then
return false
end
local wr,wt=object.oAction,object.oPrevAction
if wr~=f4 then return false end
local ze=(wt==f4 and ir(object,p6,Hu,Hv,Hw))or(wt==g3 and ir(object,oc,Hu,Hv,Hw))if not ze then return false end
object.oAction=g3
OF.util.optional("cur_obj_init_animation",nil,1)return true
end
J(id_bhvBigBullyWithMinions,G.land_bully_minions,G.land_bully_territory,OBJ_LIST_GENACTOR)J(id_bhvSmallBully,nil,G.land_bully_territory,OBJ_LIST_GENACTOR)J(id_bhvBigBully,nil,G.land_bully_territory,OBJ_LIST_GENACTOR)J(id_bhvSmallChillBully,nil,G.land_bully_territory,OBJ_LIST_GENACTOR)J(id_bhvBigChillBully,nil,G.land_bully_territory,OBJ_LIST_GENACTOR)end
do
G.LAND_PARK=0x7A11
G.MONTY_HOLE_FAR=-1223
G.landShrinkWas=setmetatable({},{__mode="k"})G.landParked=setmetatable({},{__mode="k"})G.landShrinks=0
function G.land_shrink(object)if not G.land_own(object)then return nil end
local ok,Hx,O1,Hy=al()if not ok then return nil end
local w=P(N(Hx),N(Hy))if not(w<1.0)then return nil end
return w,N(Hx),N(O1),N(Hy)end
local aI=G.land_shrink
local L=G.land_vanilla_length
local turn=G.land_turn_toward
local function aL(object)
local was=G.landShrinkWas[object]if was==nil then was={};G.landShrinkWas[object]=was end
return was
end
local function keep(object,was)was.act,was.sub=object.oAction,object.oSubAction
was.yaw,was.face=object.oMoveAngleYaw,object.oFaceAngleYaw
was.vy,was.fwd=tonumber(object.oVelY)or 0,tonumber(object.oForwardVel)or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
was.timer=tonumber(object.oTimer)or 0
end
local function counted()G.landShrinks=(G.landShrinks or 0)+1
return true
end
local function aE(object)if type(nearest_player_to_object)~="function"then return nil end
return nearest_player_to_object(object)end
local function bY(object,player,O2,O3,O4,at)
local Hz,HA,HB=object.oPosX,object.oPosY,object.oPosZ
if at~=nil and at.x~=nil then Hz,HA,HB=at.x,at.y,at.z end
local dx,dy,dz=player.oPosX-Hz,player.oPosY-HA,player.oPosZ-HB
return U(dx*dx+dy*dy+dz*dz),L(dx,dy,dz,O2,O3,O4)end
local function eh(x,y,z,O5,O6,O7,uK)if gMarioStates==nil then return nil end
local zf,bv=nil,nil
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and m.visibleToObjects~=false
and(i==0 or(OF.util.optional("is_player_active",0,m)or 0)~=0)then
local p=m.marioObj
local dx,dz=p.oPosX-x,p.oPosZ-z
local dy=uK and 0 or(p.oPosY-y)
local HC,HD=U(dx*dx+dy*dy+dz*dz),L(dx,dy,dz,O5,O6,O7)if zf==nil or HC<zf then zf=HC end
if bv==nil or HD<bv then bv=HD end
end
end
return zf,bv
end
G.land_point_dists=eh
local function uL(object)return object.header~=nil and object.header.gfx~=nil and object.header.gfx.node or nil
end
local function hide(object)
local rK=uL(object)if rK~=nil then rK.flags=rK.flags|(GRAPH_RENDER_INVISIBLE or 0x10)end
end
local function wu(object,bits)if bits==nil or type(stop_sound)~="function"or object.header==nil then return end
pcall(stop_sound,bits,object.header.gfx.cameraToObject)end
local function owned(object)if object.oSyncID==nil then return false end
return OF.util.optional("sync_object_is_owned_locally",true,object.oSyncID)~=false
end
local function ww(object)if owned(object)and type(network_send_object)=="function"then pcall(network_send_object,object,true)end
end
local function rL(object)
local rM=object.header~=nil and object.header.gfx~=nil and object.header.gfx.animInfo or nil
local rN=rM~=nil and rM.curAnim or nil
if rN==nil then return false end
local near=(rN.loopEnd or 0)-2
local frame=rM.animFrame or 0
if((rN.flags or 0)&(ANIM_FLAG_NOLOOP or 1))~=0 and near+1==frame then return true end
return frame==near or frame==near-1
end
function G.land_park(object,wx,ty)
local p8=G.landParked[object]if p8~=nil then
if object.oAction~=G.LAND_PARK then G.landParked[object]=nil return false end
if ty then
object.oAction=p8
G.landParked[object]=nil
end
return true
end
if ty or object.oAction~=wx then return false end
object.oAction=G.LAND_PARK
G.landParked[object]=wx
return counted()end
local function lv(object)
local p9=G.landParked[object]if p9~=nil and object.oAction==G.LAND_PARK then object.oAction=p9 end
G.landParked[object]=nil
end
function G.land_swoop_shrink(object)
local was=G.landShrinkWas[object]
local w,O8,O9,Pa=aI(object)
local wy=false
if w~=nil and was~=nil and was.act==(SWOOP_ACT_IDLE or 0)then
local player=aE(object)if player~=nil then
local Pb,Pc=bY(object,player,O8,O9,Pa)if Pb<1500.0 and Pc>=1500.0 then
object.oMoveAngleYaw=was.yaw
if object.oAction~=(SWOOP_ACT_IDLE or 0)then
object.oAction=SWOOP_ACT_IDLE or 0
object.oVelY=was.vy
wu(object,SOUND_OBJ2_SWOOP)end
wy=counted()end
end
end
keep(object,aL(object))return wy
end
function G.land_fly_guy_shrink(object,was)
local wz,rO=FLY_GUY_ACT_IDLE or 0,FLY_GUY_ACT_APPROACH_MARIO or 1
if was==nil or was.act~=wz or was.face==nil then return false end
local w,Pd,Pe,Pf=aI(object)if w==nil then return false end
local player=aE(object)if player==nil then return false end
local at=was.x~=nil and was or nil
local HE=G.land_far_home(object,player,2000.0,1.0,1.0,1.0,at)
local HF=G.land_far_home(object,player,2000.0,Pd,Pe,Pf,at)
local zg=HE>=25000.0 or HE<2000.0
local zh=HF>=25000.0 or HF<2000.0
if not zg or zh then return false end
local scale=object.header~=nil and object.header.gfx~=nil and object.header.gfx.scale or nil
if scale~=nil and scale.x<1.5 then return false end
object.oFaceAngleYaw,object.oMoveAngleYaw=was.face,was.yaw
local t=tonumber(object.oFlyGuyIdleTimer)or 0
local r=OF.util.optional("random_u16",nil)if type(r)~="number"then r=math.random(0,0xFFFF)end
if t>=3 or t==(r&1)+2 then
object.oFlyGuyIdleTimer=0
object.oAction=rO
else
object.oFlyGuyIdleTimer=t+1
object.oAction=wz
end
return counted()end
function G.land_snufit_shrink(object)
local was=G.landShrinkWas[object]
local w,Pg,Ph,Pi=aI(object)
local wA=false
if w~=nil and was~=nil and was.act==(SNUFIT_ACT_IDLE or 0)then
local player=aE(object)if player~=nil then
local HG,HI=bY(object,player,Pg,Ph,Pi,was)
local t=tonumber(object.oTimer)or 0
if was.period==nil then t=-1 end
local zi=t>R(HG/10.0)and HG<800.0
local zj=t>R(HI/10.0)and HI<800.0
if zi and not zj then
object.oAction=SNUFIT_ACT_IDLE or 0
object.oSnufitBodyScalePeriod=was.period
object.oSnufitBodyBaseScale=was.base
object.oSnufitCircularPeriod=(was.circle or 0)+400
wA=counted()end
end
end
was=aL(object)keep(object,was)was.period,was.base=object.oSnufitBodyScalePeriod,object.oSnufitBodyBaseScale
was.circle=object.oSnufitCircularPeriod
return wA
end
function G.land_mr_i_shrink(object)
local was=G.landShrinkWas[object]
local w,Pj,Pk,Pl=aI(object)
local rP=false
if w~=nil and was~=nil then
local player=aE(object)if player~=nil then
local HJ,HK=bY(object,player,Pj,Pk,Pl)if was.act==0 and object.oAction==1 and HJ<1500.0 and HK>=1500.0 then
object.oAction=0
rP=counted()elseif(object.oAction==1 or object.oAction==2)and HJ<=3000.0 and HK>3000.0 then
object.oAction=0
rP=counted()end
end
end
keep(object,aL(object))return rP
end
function G.land_homing_amp_shrink(object)
local was=G.landShrinkWas[object]
local w,Pm,Pn,Po=aI(object)
local rQ=false
local lw,wB=HOMING_AMP_ACT_INACTIVE or 0,HOMING_AMP_ACT_APPEAR or 1
local zk,wC=HOMING_AMP_ACT_CHASE or 2,HOMING_AMP_ACT_GIVE_UP or 3
if w~=nil and was~=nil then
local CE,HL=eh(object.oHomeX,object.oHomeY,object.oHomeZ,Pm,Pn,Po,false)if CE~=nil then
if was.act==lw and object.oAction==wB and CE<800.0 and HL>=800.0 then
object.oAction=lw
hide(object)rQ=counted()elseif object.oAction==zk and CE<1500.0 and HL>=1500.0 then
object.oAction=wC
rQ=counted()end
end
end
keep(object,aL(object))return rQ
end
function G.land_mr_blizzard_shrink(object)
local was=G.landShrinkWas[object]
local w,Pp,Pq,Pr=aI(object)
local uM=MR_BLIZZARD_ACT_HIDE_UNHIDE or 1
if w==nil then
lv(object)keep(object,aL(object))return false
end
local player=aE(object)
local rR=false
if player~=nil then
local Ps,HM=bY(object,player,Pp,Pq,Pr)rR=G.land_park(object,uM,HM<1000.0)
local qa,zl=MR_BLIZZARD_ACT_ROTATE or 3,MR_BLIZZARD_ACT_THROW_SNOWBALL or 4
if was~=nil and was.act==qa and(object.oAction==qa or object.oAction==zl)and(tonumber(object.oMrBlizzardDizziness)or 0)==0 and Ps<=1500.0 and HM>1500.0 then
object.oAction=MR_BLIZZARD_ACT_BURROW or 5
object.oMrBlizzardChangeInDizziness=300.0
object.prevObj,object.oMrBlizzardHeldObj=nil,nil
rR=counted()end
end
keep(object,aL(object))return rR
end
function G.land_bubba_shrink(object)if G.landActWas[object]~=0 or object.oAction~=1 then return false end
local w,Pt,Pu,Pv=aI(object)if w==nil then return false end
local player=aE(object)if player==nil then return false end
local HN=G.land_far_home(object,player,2000.0,Pt,Pu,Pv,G.landBubbaAt[object])if HN<2000.0 or HN>=25000.0 then return false end
object.oAction=0
return counted()end
function G.land_leash_home(object,tz,rate,wD)
local was=G.landShrinkWas[object]
local w,Pw,TE,Px=aI(object)
local wE=false
if w~=nil and was~=nil and wD then
local player=aE(object)if player~=nil then
local dx,dz=object.oHomeX-player.oPosX,object.oHomeZ-player.oPosZ
local Py,Pz=U(dx*dx+dz*dz),L(dx,0,dz,Pw,1.0,Px)if Py<=tz and Pz>tz then
local wF=atan2s(object.oHomeZ-object.oPosZ,object.oHomeX-object.oPosX)object.oMoveAngleYaw=turn(was.yaw,wF,rate)object.oAngleToMario=wF
wE=counted()end
end
end
keep(object,aL(object))return wE
end
function G.land_scuttlebug_shrink(object)return G.land_leash_home(object,1000.0,0x200,object.oSubAction==1)end
function G.land_spindrift_shrink(object)return G.land_leash_home(object,1000.0,0x400,object.oAction==0)end
function G.land_heave_ho_shrink(object)
local rate=R((tonumber(object.oHeaveHoUnkF4)or 1.0)*0x400)return G.land_leash_home(object,1000.0,rate,object.oAction==2)end
function G.land_chuckya_shrink(object)
local was=G.landShrinkWas[object]
local w,PA,TF,PB=aI(object)
local oe=false
if w~=nil and was~=nil and was.act==0 and object.oAction==0 then
local player=aE(object)if player~=nil then
local dx,dz=object.oHomeX-player.oPosX,object.oHomeZ-player.oPosZ
local CF,CG=U(dx*dx+dz*dz),L(dx,0,dz,PA,1.0,PB)
local sub=object.oSubAction
if was.sub==0 and sub~=3 and CF<2000.0 and CG>=2000.0 then
object.oMoveAngleYaw,object.oForwardVel=was.yaw,0.0
object.oSubAction,object.oChuckyaUnkFC=3,0
oe=counted()elseif was.sub==1 and sub~=3 and CF<=2000.0 and CG>2000.0 then
object.oSubAction,object.oChuckyaUnkFC=3,0
oe=counted()elseif was.sub==3 and sub==0 and CF<1900.0 and CG>=1900.0 then
object.oSubAction,object.oChuckyaUnkFC=3,(was.fc or 0)+1
oe=counted()end
end
end
was=aL(object)keep(object,was)was.fc=tonumber(object.oChuckyaUnkFC)or 0
return oe
end
function G.land_pokey_shrink(object)
local was=G.landShrinkWas[object]
local w,PC,PD,PE=aI(object)
local wG=false
local qb=POKEY_ACT_WANDER or 1
if w~=nil and was~=nil and was.act==qb and object.oAction==qb and was.target~=nil
and(object.oPokeyHeadWasKilled or 0)==0 and(object.oPokeyTurningAwayFromWall or 0)==0 then
local player=aE(object)if player~=nil then
local CH=G.land_far_home(object,player,1000.0,1.0,1.0,1.0,was)
local zm,og=G.land_far_home(object,player,1000.0,PC,PD,PE,was)
local target=nil
if CH==zm then
target=nil
elseif(was.change or 0)~=0 then
if zm>=25000.0 and CH<25000.0 then target=og end
elseif zm>2000.0 then
if CH<=2000.0 then
local r=OF.util.optional("random_u16",nil)if type(r)~="number"then r=math.random(0,0xFFFF)end
target=(was.yaw+(((r&1)==0)and 0x2000 or-0x2000))%0x10000
object.oPokeyChangeTargetTimer=30+math.random(0,49)end
else
local offset=R(0x4000-(zm-200.0)*10.0)if offset<0 then offset=0 elseif offset>0x4000 then offset=0x4000 end
if((og-was.yaw+0x8000)%0x10000)-0x8000>0 then offset=-offset end
target=(og+offset)%0x10000
end
if target~=nil then
object.oPokeyTargetYaw=target
object.oMoveAngleYaw=turn(was.yaw,target,0x200)wG=counted()end
end
end
was=aL(object)keep(object,was)was.target,was.change=object.oPokeyTargetYaw,tonumber(object.oPokeyChangeTargetTimer)or 0
return wG
end
function G.land_skeeter_shrink(object)
local was=G.landShrinkWas[object]
local w,PF,PG,PH=aI(object)
local wH=false
local walk=SKEETER_ACT_WALK or 2
if w~=nil and was~=nil and was.act==walk and object.oAction==walk and was.target~=nil
and(object.oSkeeterUnkF8 or 0)==0 then
local player=aE(object)if player~=nil then
local PI=G.land_far_home(object,player,1000.0,1.0,1.0,1.0,was)
local CI,zn=G.land_far_home(object,player,1000.0,PF,PG,PH,was)if PI<500.0 and CI>=500.0 then
local target=CI>=25000.0 and zn or was.target
object.oSkeeterTargetAngle=target
object.oSkeeterUnkFC=10.0
local wait=tonumber(object.oSkeeterWaitTime)or 0
if CI>=25000.0 then
object.oSkeeterWaitTime=20+math.random(0,29)elseif wait>0 then
object.oSkeeterWaitTime=wait-1
end
object.oMoveAngleYaw=turn(was.yaw,target,0x400)wH=counted()end
end
end
was=aL(object)keep(object,was)was.target=object.oSkeeterTargetAngle
return wH
end
function G.land_monty_hole_shrink(object)
local mark=G.MONTY_HOLE_FAR
local w,PJ,PK,PM=aI(object)
local CJ=object.oMontyMoleHoleCooldown or 0
if w==nil then
if CJ==mark then object.oMontyMoleHoleCooldown=0 end
return false
end
local player=aE(object)
local wI=false
if player~=nil then
local PN,PO=bY(object,player,PJ,PK,PM)wI=PN<1500.0+400.0 and PO>=1500.0
end
if wI and CJ==0 then
object.oMontyMoleHoleCooldown=mark
return counted()elseif not wI and CJ==mark then
object.oMontyMoleHoleCooldown=0
return true
end
return false
end
local function running(object)
local zo=type(nearest_mario_state_to_object)=="function"and nearest_mario_state_to_object(object)or nil
if zo==nil then return false end
return(zo.vel~=nil and zo.vel.y>10.0)or(zo.forwardVel or 0)>10.0
end
function G.land_piranha_shrink(object)
local was=G.landShrinkWas[object]
local w,PP,PQ,PR=aI(object)if w==nil then
lv(object)keep(object,aL(object))return false
end
local player=aE(object)
local rS=false
if player~=nil then
local zp,wJ=bY(object,player,PP,PQ,PR)rS=G.land_park(object,0,wJ<1200.0)
local tA,lx=object.oAction,nil
if was~=nil then
if was.act==1 and tA==3 and zp<400.0 and wJ>=400.0 then
lx=1
elseif was.act==4 and tA==2 and zp<400.0 and wJ>=400.0 then
lx=4
elseif was.act==2 and tA==2 and zp<=500.0 and wJ>500.0 and rL(object)then
lx=4
elseif was.act==7 and tA==7 and zp<=1200.0 and wJ>1200.0 then
lx=8
end
end
if lx~=nil then
object.oAction=lx
if lx==1 then ww(object)end
rS=counted()end
end
keep(object,aL(object))return rS
end
function G.land_fire_piranha_shrink(object)
local w,PS,PT,PU=aI(object)if w==nil or object.oAction~=(FIRE_PIRANHA_PLANT_ACT_HIDE or 0)then return false end
local player=aE(object)if player==nil then return false end
local PV,PW=bY(object,player,PS,PT,PU)if PV<800.0+200.0 and PW>=800.0 and(tonumber(object.oTimer)or 0)>99 then
object.oTimer=99
return counted()end
return false
end
function G.land_lakitu_shrink(object)if G.land_home_back~=nil then G.land_home_back(object)end
local w,PX,PY,PZ=aI(object)if w==nil then lv(object)return false end
local player=aE(object)
local CK=0.0
if player~=nil then CK=select(2,bY(object,player,PX,PY,PZ))else CK=25000.0 end
return G.land_park(object,ENEMY_LAKITU_ACT_UNINITIALIZED or 0,CK<2000.0)end
function G.land_bug_spawner_shrink(object)if object.oAction~=0 then return false end
local w,P_,P0,P1=aI(object)if w==nil then return false end
local zq=type(nearest_mario_state_to_object)=="function"and nearest_mario_state_to_object(object)or nil
if zq==nil or zq.playerIndex~=0 or zq.marioObj==nil then return false end
local CL,HO=bY(object,zq.marioObj,P_,P0,P1)
local tB=CL>500.0 and CL<1500.0
local tC=HO>500.0 and HO<1500.0
local t=tonumber(object.oTimer)or 0
if not tC and(tB or CL<1500.0+200.0)and t>29 then
object.oTimer=29
return counted()end
if tC and not tB and t>30 then
return G.land_bug_spawn(object)and counted()end
return false
end
function G.land_king_bobomb_shrink(object)
local was=G.landShrinkWas[object]
local ok,P2,P3,P4=al()
local rT=false
if ok and G.land_own(object)and was~=nil then
local HP,CM,HQ=N(P2),N(P3),N(P4)
local w=P(HP,HQ)
local player=aE(object)if w<1.0 and player~=nil and was.act==1 and object.oAction==2 then
local P5,P6=bY(object,player,HP,CM,HQ)if P5<2500.0 and P6>=2500.0 then object.oAction=1 rT=counted()end
end
local tD=object.oAction
if CM<1.0 and(tD==1 or tD==2 or tD==5)and tD==was.act and gMarioStates~=nil then
local tE,near=true,false
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and(i==0 or(OF.util.optional("is_player_active",0,m)or 0)~=0)then
near=true
if object.oPosY-m.marioObj.oPosY<=1200.0*CM then tE=false end
end
end
if near and tE then
object.oAction=0
OF.util.optional("stop_background_music",nil,(4<<8)|(SEQ_EVENT_BOSS or 22))rT=counted()end
end
end
keep(object,aL(object))return rT
end
function G.land_eyerok_shrink(object)
local was=G.landShrinkWas[object]
local ok,P7,P8,P9=O()
local wK=false
if ok and was~=nil and was.act==0 and object.oAction==1 then
local HR,HS,HT=N(P7),N(P8),N(P9)
local player=aE(object)if player~=nil and(HR<1.0 or HS<1.0 or HT<1.0)then
local Qa,Qb=bY(object,player,HR,HS,HT)if Qa<500.0 and Qb>=500.0 then
object.oAction=0
wu(object,SOUND_OBJ_EYEROK_EXPLODE)wK=counted()end
end
end
keep(object,aL(object))return wK
end
function G.land_bully_shrink(object)
local was=G.landShrinkWas[object]
local ok,Qc,Qd,Qe=O()
local rU=false
if ok and was~=nil and(G.land_own(object)or G.land_minion_placed(object))then
local HU,HV,HW=N(Qc),N(Qd),N(Qe)if HU<1.0 or HV<1.0 or HW<1.0 then
local CN,HX=eh(object.oHomeX,object.oPosY,object.oHomeZ,HU,HV,HW,false)if CN~=nil then
local ly,oh=0,1
if was.act==ly and object.oAction==oh and CN<800.0 and HX>=800.0 then
object.oAction=ly
OF.util.optional("obj_init_animation",nil,object,0)rU=counted()elseif was.act==oh and object.oAction==oh and CN<1000.0 and HX>=1000.0 then
object.oAction=ly
OF.util.optional("obj_init_animation",nil,object,0)rU=counted()end
end
end
end
keep(object,aL(object))return rU
end
function G.land_wiggler_shrink(object)
local was=G.landShrinkWas[object]
local w,Qf,Qg,Qh=aI(object)
local wL=false
local walk=WIGGLER_ACT_WALK or 1
if w~=nil and was~=nil and was.act==walk and object.oAction==walk
and(object.oWigglerWalkAwayFromWallTimer or 0)==0 then
local dx,dy,dz=object.oHomeX-object.oPosX,object.oHomeY-object.oPosY,object.oHomeZ-object.oPosZ
local Qi=U(dx*dx+dy*dy+dz*dz)if Qi<=1200.0 and L(dx,dy,dz,Qf,Qg,Qh)>1200.0 then
local wM=atan2s(dz,dx)
local rate=R(30.0*(tonumber(object.oForwardVel)or 0))object.oWigglerTargetYaw=wM
object.oMoveAngleYaw=turn(was.yaw,wM,rate)object.oFaceAngleYaw=turn(was.face,object.oMoveAngleYaw,2*rate)wL=counted()end
end
keep(object,aL(object))return wL
end
function G.land_bowser_shrink(object,CO)
local was=G.landShrinkWas[object]
local w,Qj,Qk,Ql=aI(object)
local wN=false
if w~=nil and was~=nil and was.act==0 and object.oAction~=0
and((object.oBowserUnkF4 or 0)&2)~=0 and type(nearest_mario_state_to_object)=="function"then
local m=nearest_mario_state_to_object(object)if m~=nil and m.marioObj~=nil and m.playerIndex==0 then
local CP,CQ=bY(object,m.marioObj,Qj,Qk,Ql)
local r=CO or math.random()
local arena,iu,want=object.oBehParams2ndByte,object.oAction,nil
local c=tonumber(object.oBowserDistToCentre)or 0
local jc=500.0*w<c and c<1500.0*w
local uN=500.0<c and c<1500.0
if arena==0 then
if iu==15 and CP<1500.0 and CQ>=1500.0 then want=17 end
elseif arena==1 then
if(iu==16 or iu==9)and CP<1300.0 and CQ>=1300.0 then
want=(jc and r<0.5)and 13 or 7
elseif iu==13 and not jc then
want=7
elseif iu==7 and jc and not uN and r<0.5 then
want=13
end
elseif arena==2 then
if(iu==9 or iu==8 or iu==15)and CP<1000.0 and CQ>=1000.0 then
want=r<0.5 and 13 or 7
end
end
if want~=nil and want~=iu then
object.oAction=want
ww(object)wN=counted()end
end
end
keep(object,aL(object))return wN
end
if id_bhvSwoop~=nil then J(id_bhvSwoop,nil,G.land_swoop_shrink,OBJ_LIST_GENACTOR)end
if id_bhvSnufit~=nil then J(id_bhvSnufit,nil,G.land_snufit_shrink,OBJ_LIST_GENACTOR)end
if id_bhvMrI~=nil then J(id_bhvMrI,nil,G.land_mr_i_shrink,OBJ_LIST_GENACTOR)end
if id_bhvHomingAmp~=nil then J(id_bhvHomingAmp,nil,G.land_homing_amp_shrink,OBJ_LIST_GENACTOR)end
if id_bhvMrBlizzard~=nil then J(id_bhvMrBlizzard,nil,G.land_mr_blizzard_shrink,OBJ_LIST_GENACTOR)end
if id_bhvScuttlebug~=nil then J(id_bhvScuttlebug,nil,G.land_scuttlebug_shrink,OBJ_LIST_GENACTOR)end
if id_bhvSpindrift~=nil then J(id_bhvSpindrift,nil,G.land_spindrift_shrink,OBJ_LIST_GENACTOR)end
if id_bhvHeaveHo~=nil then J(id_bhvHeaveHo,nil,G.land_heave_ho_shrink,OBJ_LIST_GENACTOR)end
if id_bhvChuckya~=nil then J(id_bhvChuckya,nil,G.land_chuckya_shrink,OBJ_LIST_GENACTOR)end
if id_bhvPokey~=nil then J(id_bhvPokey,nil,G.land_pokey_shrink,OBJ_LIST_GENACTOR)end
if id_bhvSkeeter~=nil then J(id_bhvSkeeter,nil,G.land_skeeter_shrink,OBJ_LIST_GENACTOR)end
if id_bhvMontyMoleHole~=nil then
J(id_bhvMontyMoleHole,nil,G.land_monty_hole_shrink,OBJ_LIST_DEFAULT)end
if id_bhvPiranhaPlant~=nil then J(id_bhvPiranhaPlant,nil,G.land_piranha_shrink,OBJ_LIST_GENACTOR)end
if id_bhvFirePiranhaPlant~=nil then
J(id_bhvFirePiranhaPlant,nil,G.land_fire_piranha_shrink,OBJ_LIST_GENACTOR)end
if id_bhvEnemyLakitu~=nil then J(id_bhvEnemyLakitu,nil,G.land_lakitu_shrink,OBJ_LIST_PUSHABLE)end
if id_bhvScuttlebugSpawn~=nil then
J(id_bhvScuttlebugSpawn,nil,G.land_bug_spawner_shrink,OBJ_LIST_SPAWNER)end
if id_bhvKingBobomb~=nil then J(id_bhvKingBobomb,nil,G.land_king_bobomb_shrink,OBJ_LIST_GENACTOR)end
if id_bhvEyerokBoss~=nil then J(id_bhvEyerokBoss,nil,G.land_eyerok_shrink,OBJ_LIST_GENACTOR)end
for _,name in ipairs({"bhvBigBullyWithMinions","bhvSmallBully","bhvBigBully","bhvSmallChillBully","bhvBigChillBully"})do
local id=_G["id_"..name]if id~=nil then J(id,nil,G.land_bully_shrink,OBJ_LIST_GENACTOR)end
end
if id_bhvWigglerHead~=nil then J(id_bhvWigglerHead,nil,G.land_wiggler_shrink,OBJ_LIST_GENACTOR)end
if id_bhvBowser~=nil then J(id_bhvBowser,nil,G.land_bowser_shrink,OBJ_LIST_GENACTOR)end
end
do
local L=G.land_vanilla_length
function G.land_sized(object)if not G.land_own(object)then return nil end
local ok,Qm,Qn,Qo=al()if not ok then return nil end
return N(Qm),N(Qn),N(Qo)end
local gG=G.land_sized
G.landBothWas=setmetatable({},{__mode="k"})
local function f5(object)
local was=G.landBothWas[object]if was==nil then was={};G.landBothWas[object]=was end
return was
end
local function keep(object,was)was.act,was.sub,was.timer=object.oAction,object.oSubAction,tonumber(object.oTimer)or 0
was.yaw,was.fwd=object.oMoveAngleYaw,tonumber(object.oForwardVel)or 0
was.x,was.y,was.z=object.oPosX,object.oPosY,object.oPosZ
end
local function counted()G.landShrinks=(G.landShrinks or 0)+1
return true
end
local function iv(object,player,Qp,Qq,Qr)
local dx,dy,dz=player.oPosX-object.oPosX,player.oPosY-object.oPosY,player.oPosZ-object.oPosZ
return U(dx*dx+dy*dy+dz*dz),L(dx,dy,dz,Qp,Qq,Qr)end
local function fj(object)if type(nearest_mario_state_to_object)~="function"then return nil end
return nearest_mario_state_to_object(object)end
local function gH(object)if type(nearest_player_to_object)~="function"then return nil end
return nearest_player_to_object(object)end
local function wO(object)if object.oSyncID==nil or OF.util.optional("sync_object_is_owned_locally",true,object.oSyncID)==false then return end
if type(network_send_object)=="function"then pcall(network_send_object,object,true)end
end
local function rV(object)
local rW=object.header~=nil and object.header.gfx~=nil and object.header.gfx.animInfo or nil
local rX=rW~=nil and rW.curAnim or nil
if rX==nil then return false end
local near=(rX.loopEnd or 0)-2
local frame=rW.animFrame or 0
if((rX.flags or 0)&(ANIM_FLAG_NOLOOP or 1))~=0 and near+1==frame then return true end
return frame==near or frame==near-1
end
function G.land_mad_piano(object)
local was=G.landBothWas[object]
local HY,Qs,Qt=gG(object)
local lz=false
local gI,lA=MAD_PIANO_ACT_WAIT or 0,MAD_PIANO_ACT_ATTACK or 1
local zr=fj(object)if HY~=nil and was~=nil and zr~=nil and zr.marioObj~=nil then
local zs,wP=iv(object,zr.marioObj,HY,Qs,Qt)
local t=was.timer+1
if was.act==gI then
local zt=wP<500.0 and t>20 and(zr.forwardVel or 0)>10.0
if zs<500.0 and wP>=500.0 then
object.oAction,object.oTimer,object.oIntangibleTimer=gI,0,-1
lz=counted()elseif zs>=500.0 and wP<500.0 then
object.oTimer=t
if zt then object.oAction,object.oIntangibleTimer=lA,0 end
lz=counted()end
elseif was.act==lA then
if zs>=500.0 and wP<500.0 then
object.oTimer=0
if object.oAction==gI then
object.oAction,object.oForwardVel,object.oIntangibleTimer=lA,was.fwd,0
end
lz=counted()elseif zs<500.0 and wP>=500.0 then
object.oTimer=t
if t>80 and rV(object)then
object.oAction,object.oForwardVel,object.oIntangibleTimer=gI,0.0,-1
end
lz=counted()end
end
end
keep(object,f5(object))return lz
end
function G.land_mr_i_shoot(object)
local was=G.landBothWas[object]
local HZ,Qu,Qv=gG(object)
local lB=false
local wQ=fj(object)if HZ~=nil and was~=nil and wQ~=nil and wQ.marioObj~=nil then
local zu,zv=iv(object,wQ.marioObj,HZ,Qu,Qv)
local p=wQ.marioObj
if was.act==2 then
if object.oAction==1 and zu>800.0 and zv<=800.0 then
object.oAction=2
lB=counted()elseif object.oAction==2 and zu<=800.0 and zv>800.0 then
object.oAction=1
lB=counted()end
elseif was.act==1 and(object.oAction==1 or object.oAction==2)and(tonumber(object.oTimer)or 0)>0 then
local want=atan2s(p.oPosZ-object.oPosZ,p.oPosX-object.oPosX)
local wR=G.land_angle_diff(was.yaw,want)<1024
and G.land_angle_diff(was.yaw,p.oFaceAngleYaw or 0)>0x4000
if wR and wQ.playerIndex==0 then
if object.oAction==1 and zu>=700.0 and zv<700.0 then
object.oAction=2
wO(object)lB=counted()elseif object.oAction==2 and zu<700.0 and zv>=700.0 then
object.oAction=1
wO(object)lB=counted()end
end
end
end
keep(object,f5(object))return lB
end
function G.land_monty_mole_rise(object)
local was=G.landBothWas[object]
local H_,Qw,Qx=gG(object)
local rY=false
local wS,rZ,jump=MONTY_MOLE_ACT_SELECT_HOLE or 0,MONTY_MOLE_ACT_RISE_FROM_HOLE or 1,MONTY_MOLE_ACT_JUMP_OUT_OF_HOLE or 7
if H_~=nil and was~=nil and was.act==wS and(object.oAction==rZ or object.oAction==jump)and object.oBehParams2ndByte==(MONTY_MOLE_BP_NO_ROCK or 1)then
local H0,player=fj(object),gH(object)if H0~=nil and player~=nil and(H0.forwardVel or 0)<8.0 then
local H1,H2=iv(object,player,H_,Qw,Qx)if object.oAction==rZ and H1>500.0 and H2<=500.0 and math.random()<0.5 then
object.oAction,object.oVelY,object.oGravity=jump,50.0,-4.0
rY=counted()elseif object.oAction==jump and H1<=500.0 and H2>500.0 then
object.oAction,object.oVelY,object.oGravity=rZ,3.0,0.0
rY=counted()end
end
end
keep(object,f5(object))return rY
end
function G.land_lakitu_throw(object)if G.land_home_back~=nil then G.land_home_back(object)end
local was=G.landBothWas[object]
local H3,Qy,Qz=gG(object)
local oi=false
local main=ENEMY_LAKITU_ACT_MAIN or 1
local none,r_,tF=ENEMY_LAKITU_SUB_ACT_NO_SPINY or 0,ENEMY_LAKITU_SUB_ACT_HOLD_SPINY or 1,ENEMY_LAKITU_SUB_ACT_THROW_SPINY or 2
local player=gH(object)if H3~=nil and was~=nil and player~=nil and object.oAction==main and was.act==main then
local d,zw=G.land_far_home(object,player,2000.0,1.0,1.0,1.0)
local CR=G.land_far_home(object,player,2000.0,H3,Qy,Qz)
local wT=G.land_angle_diff(zw,object.oFaceAngleYaw or 0)if was.sub==r_ then
local CS=tonumber(object.oEnemyLakituSpinyCooldown)or 0
if object.oSubAction==r_ and CS==0 and d>=500.0 and CR<500.0 and wT<0x2000
and object.prevObj~=nil then
object.oSubAction=tF
object.oEnemyLakituFaceForwardCountdown=20
oi=counted()elseif object.oSubAction==tF and d<500.0 and CR>=500.0
and d<=(tonumber(object.oDrawingDistance)or 4000.0)-100.0 then
object.oSubAction=r_
object.oEnemyLakituFaceForwardCountdown=P(0,(was.cd or 0)-1)oi=counted()end
elseif was.sub==none and object.oSubAction==none and d<800.0 and CR>=800.0
and(tonumber(object.oEnemyLakituSpinyCooldown)or 0)==0 then
object.oEnemyLakituSpinyCooldown=1
oi=counted()end
end
was=f5(object)keep(object,was)was.cd=tonumber(object.oEnemyLakituFaceForwardCountdown)or 0
return oi
end
G.landAliveWas=setmetatable({},{__mode="k"})
function G.land_spiny(object)
local kz=G.landAliveWas[object]G.landAliveWas[object]=object.activeFlags
local H4,QA,QB=gG(object)if H4==nil then return false end
local AH=object.oAction
if AH~=(SPINY_ACT_WALK or 0)and AH~=(SPINY_ACT_THROWN_BY_LAKITU or 2)then return false end
local lC=object.parentObj
if lC==nil or lC==object or id_bhvEnemyLakitu==nil
or OF.util.optional("get_id_from_behavior",nil,lC.behavior)~=id_bhvEnemyLakitu then
return false
end
local player=gH(object)if player==nil then return false end
local H5,H6=iv(object,player,H4,QA,QB)
local wU=(object.activeFlags or 0)==(ACTIVE_FLAG_DEACTIVATED or 0)if wU and kz~=nil and kz~=(ACTIVE_FLAG_DEACTIVATED or 0)and H5>2500.0 and H6<=2500.0 then
object.activeFlags=kz
G.landAliveWas[object]=kz
return counted()end
if not wU and H5<=2500.0 and H6>2500.0 then
OF.util.optional("obj_mark_for_deletion",nil,object)return counted()end
return false
end
function G.land_small_penguin(object)
local was=G.landBothWas[object]
local H7,QC,QD=gG(object)
local wV=false
local player=gH(object)if H7~=nil and was~=nil and player~=nil and(was.act==0 or was.act==1 or was.act==2)then
local u=tonumber(object.oSmallPenguinUnk108)or 0
local QE,QF=iv(object,player,H7,QC,QD)
local function pick(d)if was.act==0 then
if d<1000.0 and u+600.0<d then return 1 end
if d<u+300.0 then return 2 end
return 0
elseif was.act==1 then
if d<u+300.0 or d>1100.0 then return 0 end
return 1
end
if d>u+500.0 then return 0 end
return 2
end
local e,v=pick(QE),pick(QF)if e~=v and object.oAction==e then
object.oAction=v
wV=counted()end
end
keep(object,f5(object))return wV
end
if id_bhvMadPiano~=nil then J(id_bhvMadPiano,nil,G.land_mad_piano,OBJ_LIST_GENACTOR)end
if id_bhvMrI~=nil then J(id_bhvMrI,nil,G.land_mr_i_shoot,OBJ_LIST_GENACTOR)end
if id_bhvMontyMole~=nil then J(id_bhvMontyMole,nil,G.land_monty_mole_rise,OBJ_LIST_GENACTOR)end
if id_bhvEnemyLakitu~=nil then J(id_bhvEnemyLakitu,nil,G.land_lakitu_throw,OBJ_LIST_PUSHABLE)end
if id_bhvSpiny~=nil then J(id_bhvSpiny,nil,G.land_spiny,OBJ_LIST_PUSHABLE)end
if id_bhvSmallPenguin~=nil then J(id_bhvSmallPenguin,nil,G.land_small_penguin,OBJ_LIST_GENACTOR)end
end
do
local kA=G.land_sized
local L=G.land_vanilla_length
local turn=G.land_turn_toward
G.landPre=setmetatable({},{__mode="k"})G.landPreCount=0
local function each(id,fn)if id==nil or obj_get_first_with_behavior_id==nil then return end
local o=obj_get_first_with_behavior_id(id)
local guard=0
while o~=nil and guard<64 do
fn(o)guard=guard+1
o=obj_get_next_with_same_behavior_id(o)end
end
local function wW(object,m)if type(nearest_player_to_object)~="function"then return nil end
local p=nearest_player_to_object(object)if p==nil then return nil end
if m~=nil and p==m.marioObj and m.pos~=nil then return m.pos.x,m.pos.y,m.pos.z end
return p.oPosX,p.oPosY,p.oPosZ
end
local function sound(object,bits)if bits==nil or type(play_sound)~="function"or object.header==nil then return end
local at=object.header.gfx~=nil and object.header.gfx.cameraToObject or nil
if at~=nil then pcall(play_sound,bits,at)end
end
function G.land_chomp_pre(object,m)if object.oAction~=(CHAIN_CHOMP_ACT_MOVE or 1)or(object.oChainChompReleaseStatus or 0)~=0 then return false end
if object.oSubAction~=(CHAIN_CHOMP_SUB_ACT_TURN or 0)then return false end
local H8,QG,QH=kA(object)if H8==nil then return false end
local H9,py,QI=wW(object,m)if H9==nil then return false end
local dx,dy,dz=H9-object.oPosX,py-object.oPosY,QI-object.oPosZ
local QJ=L(dx,dy,dz,H8,QG,QH)
local oj=atan2s(dz,dx)object.oGravity=-4.0
local part=G.land_approach_f(tonumber(object.oChainChompMaxDistFromPivotPerChainPart)or 150.0,150.0,4.0)object.oChainChompMaxDistFromPivotPerChainPart,object.oChainChompMaxDistBetweenChainParts=part,part
object.oMoveAnglePitch=turn(object.oMoveAnglePitch or 0,0,0x100)
local sub=CHAIN_CHOMP_SUB_ACT_TURN or 0
local t=tonumber(object.oTimer)or 0
if((object.oMoveFlags or 0)&(OBJ_MOVE_MASK_ON_GROUND or 0x3))~=0 then
object.oMoveAngleYaw=turn(object.oMoveAngleYaw,oj,0x400)if G.land_angle_diff(oj,object.oMoveAngleYaw)<0x800 and QJ<3000.0 then
if t>30 then
local r0=object.header.gfx.animInfo
if(r0.animFrame or 0)==0 then
r0.animFrame=r0.animFrame-1
if t>40 then
sound(object,SOUND_GENERAL_CHAIN_CHOMP2)sub=CHAIN_CHOMP_SUB_ACT_LUNGE or 1
object.oChainChompMaxDistFromPivotPerChainPart=900.0/5
object.oForwardVel,object.oVelY,object.oGravity=140.0,20.0,0.0
object.oChainChompTargetPitch=-atan2s(object.oForwardVel,object.oVelY)end
else
object.oTimer=t-1
end
else
object.oForwardVel=0.0
end
else
sound(object,SOUND_GENERAL_CHAIN_CHOMP1)object.oForwardVel,object.oVelY=10.0,20.0
end
else
object.oMoveAngleYaw=turn(object.oMoveAngleYaw,oj,0x190)object.oTimer=0
end
G.landPre[object]={sub=sub}object.oSubAction=G.LAND_PARK
G.landPreCount=G.landPreCount+1
return true
end
function G.land_chomp_post(object)
local wX=G.landPre[object]G.landPre[object]=nil
if wX==nil or wX.sub==nil then return false end
if object.oSubAction==G.LAND_PARK then object.oSubAction=wX.sub end
return true
end
function G.land_lakitu_pre(object,m)if object.oAction~=(ENEMY_LAKITU_ACT_MAIN or 1)then return false end
local Ia,QK,QL=kA(object)if Ia==nil then return false end
local zx,zy,zz=object.oHomeX-object.oPosX,object.oHomeY-object.oPosY,object.oHomeZ-object.oPosZ
local w=U(zx*zx+zy*zy+zz*zz)if w<1.0 then return false end
local k=L(zx,zy,zz,Ia,QK,QL)/w
G.landPre[object]={hx=object.oHomeX,hy=object.oHomeY,hz=object.oHomeZ}object.oHomeX,object.oHomeY,object.oHomeZ=object.oPosX+zx*k,object.oPosY+zy*k,object.oPosZ+zz*k
G.landPreCount=G.landPreCount+1
return true
end
function G.land_home_back(object)
local qc=G.landPre[object]if qc==nil or qc.hx==nil then return false end
G.landPre[object]=nil
object.oHomeX,object.oHomeY,object.oHomeZ=qc.hx,qc.hy,qc.hz
return true
end
function G.land_klepto_pre(object,m)if object.oAction~=(KLEPTO_ACT_CIRCLE_TARGET_HOLDING or 0)or(object.oAnimState or 0)==(KLEPTO_ANIM_STATE_HOLDING_NOTHING or 0)then return false end
local Ib,QM,QN=kA(object)if Ib==nil then return false end
local Ic,py,QO=wW(object,m)if Ic==nil then return false end
local dx,dy,dz=Ic-object.oPosX,py-object.oPosY,QO-object.oPosZ
local Id,Ie=U(dx*dx+dy*dy+dz*dz),L(dx,dy,dz,Ib,QM,QN)
local t=tonumber(object.oTimer)or 0
local qd=tonumber(object.oKleptoTimeUntilTargetChange)or 0
if t>=qd then return false end
local want=nil
if t>60 and Id>2000.0 and Ie<=2000.0 then want=60
elseif t>60 and Id<=2000.0 and Ie>2000.0 then want=qd end
if want==nil then return false end
G.landPre[object]={timer=t}object.oTimer=want
G.landPreCount=G.landPreCount+1
return true
end
function G.land_klepto_post(object)
local wY=G.landPre[object]G.landPre[object]=nil
if wY==nil or wY.timer==nil then return false end
if object.oAction==(KLEPTO_ACT_CIRCLE_TARGET_HOLDING or 0)then object.oTimer=wY.timer end
return true
end
function G.land_preframe(m)if m==nil or m.playerIndex~=0 then return end
each(id_bhvChainChomp,function(o)G.land_chomp_pre(o,m)end)each(id_bhvEnemyLakitu,function(o)G.land_lakitu_pre(o,m)end)each(id_bhvKlepto,function(o)G.land_klepto_pre(o,m)end)end
G.landUkikiWas=setmetatable({},{__mode="k"})
local function qe(object)if object.oBehParams2ndByte~=(UKIKI_CAP or 1)or gMarioStates==nil then return false end
for i=0,(MAX_PLAYERS or 16)-1 do
local s=gMarioStates[i]if s~=nil and s.marioObj~=nil and(i==0 or(OF.util.optional("is_player_active",0,s)or 0)~=0)then
local f=s.flags or 0
if(f&(MARIO_NORMAL_CAP or 1))==0 or(f&(MARIO_CAP_ON_HEAD or 0x10))==0 then return false end
end
end
return true
end
function G.land_ukiki_reach(object)
local was=G.landUkikiWas[object]G.landUkikiWas[object]={act=object.oAction,yaw=object.oMoveAngleYaw}
local If,QP,QQ=kA(object)if If==nil or was==nil or(object.oUkikiTextState or 0)~=(UKIKI_TEXT_DEFAULT or 0)then return false end
local lD,run,dw=UKIKI_ACT_IDLE or 0,UKIKI_ACT_RUN or 1,UKIKI_ACT_TURN_TO_MARIO or 2
if was.act~=lD and was.act~=run and was.act~=dw then return false end
local tG=object.oAction
if tG~=lD and tG~=run and tG~=dw then return false end
if type(nearest_player_to_object)~="function"then return false end
local p=nearest_player_to_object(object)if p==nil then return false end
local dx,dy,dz=p.oPosX-object.oPosX,p.oPosY-object.oPosY,p.oPosZ-object.oPosZ
local QR,QS=U(dx*dx+dy*dy+dz*dz),L(dx,dy,dz,If,QP,QQ)
local tH=atan2s(dz,dx)
local wZ=qe(object)
local tI=tonumber(object.oUkikiChaseFleeRange)or 400.0
local function pick(d)if was.act==lD then
if wZ then
if d>700.0 and d<1000.0 then return run end
if d<=700.0 and d>200.0 and G.land_angle_diff(tH,was.yaw)>0x1000 then return dw end
elseif d<300.0 then
return run
end
return lD
elseif was.act==dw then
local a=object.oMoveAngleYaw==tH and lD or dw
if wZ then
if d>500.0 then a=run end
elseif d<300.0 then
a=run
end
return a
end
if wZ then
if d<tI then return dw end
elseif d>tI then
return dw
end
return run
end
local e,v=pick(QR),pick(QS)if e==v or tG~=e then return false end
object.oAction=v
G.landUkikiWas[object].act=v
G.landShrinks=(G.landShrinks or 0)+1
return true
end
if id_bhvChainChomp~=nil then J(id_bhvChainChomp,nil,G.land_chomp_post,OBJ_LIST_GENACTOR)end
if id_bhvEnemyLakitu~=nil then J(id_bhvEnemyLakitu,nil,G.land_home_back,OBJ_LIST_PUSHABLE)end
if id_bhvKlepto~=nil then J(id_bhvKlepto,nil,G.land_klepto_post,OBJ_LIST_GENACTOR)end
if id_bhvUkiki~=nil then J(id_bhvUkiki,nil,G.land_ukiki_reach,OBJ_LIST_GENACTOR)end
if id_bhvMacroUkiki~=nil then J(id_bhvMacroUkiki,nil,G.land_ukiki_reach,OBJ_LIST_GENACTOR)end
end
local function d0(object)
local ok,QT,QU,_=O()if not ok then return false end
local wrote=false
local CT=object.oVelX
if type(CT)=="number"and CT~=0.0 then
object.oPosX=object.oPosX+CT*(QT-1.0)wrote=true
end
local CU=object.oVelY
if type(CU)=="number"and CU~=0.0 then
object.oPosY=object.oPosY+CU*(QU-1.0)wrote=true
end
return wrote
end
local function fk(object)
local ok,QV,QW,QX=aa()if ok then
bh(object,QV,QW,QX)G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return d0(object)end
J(id_bhvSlidingSnowMound,fk,d0,OBJ_LIST_SURFACE)
local function dg(object)
local ok,QY,QZ,Q_=aa()if ok and a6(object,QY,QZ,Q_)then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return true
end
J(id_bhvDddMovingPole,dg,nil,OBJ_LIST_POLELIKE)end
do
local f6=400
local fl=1000.0
local kf=0x2000
local function mH(yaw,CV,CW,CX)if type(yaw)~="number"then return nil end
if type(CV)~="number"or type(CW)~="number"or type(CX)~="number"then return nil end
local Ig,Ih=sins(yaw)*CV,coss(yaw)*CX
local across=U(Ig*Ig+Ih*Ih)if not(across>0.0)then across=P(CV,CX)end
if across>CW then return across end
return CW
end
local function cV(yaw,Q0,Q1,Q2)
local iw=mH(yaw,Q0,Q1,Q2)if iw==nil then return nil end
if not(iw>0.0)then return nil end
local step=R(f6/iw+0.5)if step<1 or step>kf then return nil end
return step,iw
end
G.land_ring_turn=cV
local function eG(object)
local ok,Q3,Q4,Q5=aa()if not ok then return false end
local step=cV(object.oMoveAngleYaw,Q3,Q4,Q5)if step==nil or step==f6 then return false end
local w_=object.oFaceAngleRoll
if type(w_)~="number"then return false end
object.oFaceAngleRoll=qP(w_+step-f6)return true
end
local function fL(object)
local ok,Q6,Q7,Q8=aa()if not ok then return false end
if cV(object.oMoveAngleYaw,Q6,Q7,Q8)==nil then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
G.landMotion=(G.landMotion or 0)+1
return eG(object)end
local function d1(object)if type(load_object_collision_model)~="function"then return false end
local ok,Ii,Ij,Ik=O()
local r1=(object.oCollisionDistance==0.0)
local CY,CZ,C_=1.0,1.0,1.0
if ok then CY,CZ,C_=N(Ii),N(Ij),N(Ik)end
local kB=fl
local qf=P(CY,CZ,C_)if qf>1.0 then kB=fl*qf end
if not ok then
if r1 then object.oCollisionDistance=kB end
return false
end
local f7=object.parentObj
if f7==nil
or cV(f7.oMoveAngleYaw,CY,CZ,C_)==nil then
if r1 then object.oCollisionDistance=kB end
return false
end
if not r1 then
object.oCollisionDistance=0.0
return false
end
local C0,py,C1=f7.oPosX,f7.oPosY,f7.oPosZ
local C2,C3,C4=object.oPosX,object.oPosY,object.oPosZ
if type(C0)~="number"or type(py)~="number"or type(C1)~="number"or type(C2)~="number"or type(C3)~="number"or type(C4)~="number"then return false end
local Il,Q9,Ra=G.land_attach_offset(C2-C0,C3-py,C4-C1,Ii,Ij,Ik)if Il==nil then return false end
local Im,Io,Ip=C0+Il,py+Q9,C1+Ra
local Iq,Ir,Is=object.oVelX,object.oVelY,object.oVelZ
if type(Iq)=="number"then object.oVelX=Im-(C2-Iq)end
if type(Ir)=="number"then object.oVelY=Io-(C3-Ir)end
if type(Is)=="number"then object.oVelZ=Ip-(C4-Is)end
object.oPosX,object.oPosY,object.oPosZ=Im,Io,Ip
object.oCollisionDistance=kB
load_object_collision_model()object.oCollisionDistance=0.0
return true
end
local function fm(object)
local ok,Rb,Rc,Rd=O()if not ok then return false end
local qg=object.parentObj
if qg==nil
or cV(qg.oMoveAngleYaw,N(Rb),N(Rc),N(Rd))==nil then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
G.landMotion=(G.landMotion or 0)+1
return d1(object)end
G.RING_TRUE_MIN=0.5
function G.ring_true(object)if object==nil or type(load_object_collision_model)~="function"then return false end
local lE=object.parentObj
if lE==nil or lE==object then return false end
local yaw=lE.oMoveAngleYaw
if type(yaw)~="number"then return false end
local tJ=-600.0*coss(yaw)if N(tJ)<G.RING_TRUE_MIN then return false end
local C5=object.oPosX
if type(C5)~="number"then return false end
local It=C5+tJ
local Iu=object.oVelX
if type(Iu)=="number"then object.oVelX=It-(C5-Iu)end
object.oPosX=It
object.oCollisionDistance=fl
load_object_collision_model()object.oCollisionDistance=0.0
return true
end
J(id_bhvFerrisWheelAxle,fL,eG)J(id_bhvFerrisWheelPlatform,fm,function(object)if d1(object)then return true end
return G.ring_true(object)end)
local qh=1.0
local function eH(object)
local ok,Re,Rf,Rg=O()if not ok then return false end
local ix=object.parentObj
if ix==nil then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local C6=object.oParentRelativePosX
local C7=object.oParentRelativePosY
local C8=object.oParentRelativePosZ
local C9,py,Da=ix.oPosX,ix.oPosY,ix.oPosZ
local Iv,Iw,Ix=object.oPosX,object.oPosY,object.oPosZ
if type(C6)~="number"or type(C7)~="number"or type(C8)~="number"or type(C9)~="number"or type(py)~="number"or type(Da)~="number"or type(Iv)~="number"or type(Iw)~="number"or type(Ix)~="number"then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local dx,dy,dz=Iv-C9,Iw-py,Ix-Da
local kept=U(C6*C6+C7*C7+C8*C8)if not(kept>0.0)then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
if N(U(dx*dx+dy*dy+dz*dz)-kept)>qh then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local Iy,Rh,Ri=G.land_attach_offset(dx,dy,dz,Re,Rf,Rg)if Iy==nil then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
object.oPosX,object.oPosY,object.oPosZ=C9+Iy,py+Rh,Da+Ri
G.landMotion=(G.landMotion or 0)+1
return true
end
G.land_trap_leaf=eH
J(id_bhvFloorTrapInCastle,eH,nil)
local function eI(object)
local ok,Rj,_,Rk=O()if not ok then return false end
local Iz,Rl=N(Rj),N(Rk)if Iz~=Rl then
G.landMotionRefused=(G.landMotionRefused or 0)+1
return false
end
local was=object.oAmpRadiusOfRotation
if type(was)~="number"or was==0.0 then return false end
object.oAmpRadiusOfRotation=was*Iz
G.landMotion=(G.landMotion or 0)+1
return true
end
G.land_amp_orbit=eI
J(id_bhvCirclingAmp,eI,nil,OBJ_LIST_GENACTOR)
local iy=1000.0
local kg=9
local function cE(object)if type(load_object_collision_model)~="function"then return false end
local ok,IA,IB,IC=aa()
local w0=(object.oCollisionDistance==0.0)
local ol=iy
if ok then
local qi=P(IA,IB,IC)if qi>1.0 then ol=iy*qi end
end
if not ok then
if w0 then object.oCollisionDistance=ol end
return false
end
if not w0 then
object.oCollisionDistance=0.0
return false
end
if object.oAction==kg then return false end
if object.oAction==0 and object.oBehParams2ndByte~=0 then
ae(object,IA,IB,IC)end
object.oCollisionDistance=ol
load_object_collision_model()object.oCollisionDistance=0.0
return true
end
G.land_king_size=cE
local function jd(object)if type(load_object_collision_model)~="function"then return false end
if aa()then
G.landMotion=(G.landMotion or 0)+1
end
return cE(object)end
J(id_bhvWhompKingBoss,jd,cE)end
local ck={}G.landRouted=0
G.landRouteRefused=0
G.landRouteCapped=0
local function om()if(G.landShaped or 0)<=0 then return false end
if not az then return false end
local size=T
if size==nil then return false end
local ID,IE,IF=size.x,size.y,size.z
if ID==1.0 and IE==1.0 and IF==1.0 then return false end
return true,ID,IE,IF
end
local ei=1000000.0
local oo={{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1},}
local fM=400
local ht=-1
local f8=0
local kh=32767
local iz=BBALL_ACT_INITIALIZE or 0
local gQ=KOOPA_BP_KOOPA_THE_QUICK_BASE or 2
local function g4(object)
local IG=object.oBehParams
if type(IG)~="number"then return nil end
return(IG&0xF0000)>>16
end
local function fo(object,tK)
local start=object.oPlatformOnTrackStartWaypoint
if start==nil then return nil end
object.oPlatformOnTrackPrevWaypointFlags=0
local zA,py,IH=tK(1,start)if zA==nil then return nil end
for index=2,fM do
local iA=f8
for _,dir in ipairs(oo)do
object.oPosX=zA+ei*dir[1]object.oPosY=py+ei*dir[2]object.oPosZ=IH+ei*dir[3]iA=cur_obj_follow_path(0)if iA~=f8 then break end
end
if iA==f8 then return nil end
local here=object.oPlatformOnTrackPrevWaypoint
if here==nil then return nil end
zA,py,IH=tK(index,here)if zA==nil then return nil end
if iA==ht then return index end
end
return nil
end
G.ROUTE_WRITES=false
G.landRouteHeld=0
local function ej(object,key,uO)if key==nil then return false end
if not G.ROUTE_WRITES then
G.landRouteHeld=(G.landRouteHeld or 0)+1
return nil
end
if object.oPlatformOnTrackStartWaypoint==nil then return false end
if cur_obj_follow_path==nil then return false end
local ok,mI,mJ,mK=om()
local aH=ck[key]if not ok and aH==nil then return false end
if not ok then mI,mJ,mK=1.0,1.0,1.0 end
if aH==nil then
aH={n=0,farX=0,farY=0,farZ=0}
local qj=fo(object,function(at,r2)
local tL=r2.pos
if tL==nil then return nil end
local x,y,z=tL.x,tL.y,tL.z
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return nil end
aH[at]={x=x,y=y,z=z}if N(x)>aH.farX then aH.farX=N(x)end
if N(y)>aH.farY then aH.farY=N(y)end
if N(z)>aH.farZ then aH.farZ=N(z)end
return x,y,z
end)if qj==nil then
G.landRouteRefused=(G.landRouteRefused or 0)+1
return"refused",mI,mJ,mK
end
aH.n=qj
ck[key]=aH
end
local qk=false
local function f9(iB,AI)if AI<=0 then return iB end
local oq=kh/AI
local size=N(iB)if size<=oq then return iB end
qk=true
if iB<0 then return-oq end
return oq
end
if ok then
mI=f9(mI,aH.farX)mJ=f9(mJ,aH.farY)mK=f9(mK,aH.farZ)if qk then
G.landRouteCapped=(G.landRouteCapped or 0)+1
end
end
if aH.atX==mI and aH.atY==mJ and aH.atZ==mK then
if ok and uO then
G.landRouted=(G.landRouted or 0)+1
end
return"skipped",mI,mJ,mK
end
local wrote=fo(object,function(at,r3)
local base=aH[at]
local tM=r3.pos
if base==nil or tM==nil then return nil end
local x=R(base.x*mI+0.5)
local y=R(base.y*mJ+0.5)
local z=R(base.z*mK+0.5)tM.x,tM.y,tM.z=x,y,z
return x,y,z
end)if wrote==nil then
G.landRouteRefused=(G.landRouteRefused or 0)+1
return"refused",mI,mJ,mK
end
aH.atX,aH.atY,aH.atZ=mI,mJ,mK
if ok then
G.landRouted=(G.landRouted or 0)+1
end
return"written",mI,mJ,mK
end
local function c9(object)
local index=g4(object)if index==nil then return false end
local tN,Rm,Rn,Ro=ej(object,index,true)if tN==nil then return false end
local ot=ck[index]if ot==nil then return false end
local balls=object.oPlatformOnTrackBaseBallIndex
if type(balls)=="number"then
object.oPlatformOnTrackBaseBallIndex=balls+99
end
object.oPlatformOnTrackPrevWaypointFlags=0
object.oAction=0
local first=ot~=nil and ot[1]or nil
if first~=nil then
object.oPosX=first.x*Rm
object.oPosY=first.y*Rn
object.oPosZ=first.z*Ro
end
return tN~="refused"end
local function d2(object)
local style=object.oBehParams2ndByte
if type(style)~="number"then return false end
local where,why,when=object.oPosX,object.oPosY,object.oPosZ
local ou=ej(object,"bball"..style,true)if ou==nil or ou=="skipped"then return false end
object.oPosX,object.oPosY,object.oPosZ=where,why,when
object.oPlatformOnTrackPrevWaypointFlags=0
object.oAction=iz
return ou=="written"end
local function dA(object)
local lF=object.oKoopaMovementType
if type(lF)~="number"or lF<gQ then return false end
if object.oPlatformOnTrackStartWaypoint==nil then return false end
local race=object.oKoopaTheQuickRaceIndex
if type(race)~="number"then return false end
local where,why,when=object.oPosX,object.oPosY,object.oPosZ
local at=object.oPlatformOnTrackPrevWaypoint
local flags=object.oPlatformOnTrackPrevWaypointFlags
local ov=ej(object,"ktq"..race,flags==0)if ov==nil or ov=="skipped"then return false end
object.oPosX,object.oPosY,object.oPosZ=where,why,when
object.oPlatformOnTrackPrevWaypoint=at
object.oPlatformOnTrackPrevWaypointFlags=flags
return ov=="written"end
G.land_route_ball=d2
G.land_route_koopa=dA
G.land_route_object=c9
function G.land_route_base(index)return ck[index]end
function G.forget_routes()ck={}end
J(id_bhvPlatformOnTrack,c9,nil)J(id_bhvBowlingBall,d2,nil,OBJ_LIST_GENACTOR)J(id_bhvKoopa,nil,dA,OBJ_LIST_PUSHABLE);(function()
local kit=G.land_route_kit
local ql,jU,aQ=kit.level_own,kit.s16,kit.yaw_toward
local a4,aM,follow=kit.turned_from,kit.npc_state,kit.follow
local function ao(object)if G.ROUTE_WRITES then return false end
local ok,Rp,Rq,Rr=O()if not ok or object==nil or not ql(object)then return false end
return true,Rp,Rq,Rr
end
local function eJ(value,target,delta)if value>target then delta=-delta end
value=value+delta
if(value-target)*delta>=0 then return target end
return value
end
local function jV(a,b)
local d=jU(b-a)if d==-0x8000 then d=-0x7FFF end
return N(d)end
local function dB(a,b,Rs,Rt,Ru)
local dx=(b.oPosX-a.oPosX)/Rs
local dy=(b.oPosY-a.oPosY)/Rt
local dz=(b.oPosZ-a.oPosZ)/Ru
return U(dx*dx+dy*dy+dz*dz)end
local function iC(object)
local id=object.oSyncID
if id==nil then return end
if OF.util.optional("sync_object_is_owned_locally",false,id)==true then
OF.util.optional("network_send_object",nil,object,true)end
end
local function lG(object,w1,w2,tO,yaw)object.oPosX=object.oPosX+tO*sins(yaw)-w1*sins(w2)object.oPosZ=object.oPosZ+tO*coss(yaw)-w1*coss(w2)object.oVelX=tO*sins(yaw)object.oVelZ=tO*coss(yaw)end
local function g5(object,m6,lH,w3,ow,yaw)
local dx=coss(ow)*sins(yaw)-coss(lH)*sins(w3)
local dy=sins(lH)-sins(ow)
local dz=coss(ow)*coss(yaw)-coss(lH)*coss(w3)object.oPosX=object.oPosX+m6*dx
object.oPosY=object.oPosY+m6*dy
object.oPosZ=object.oPosZ+m6*dz
object.oVelX=(tonumber(object.oVelX)or 0)+m6*dx
object.oVelY=(tonumber(object.oVelY)or 0)+m6*dy
object.oVelZ=(tonumber(object.oVelZ)or 0)+m6*dz
end
local function rate(value)if value>=0 then return R(value)end
return-R(-value)end
local lI,eK=3,4
local g6=1
local lJ=50
local ox=400.0
function G.land_ktq_race(object)
local ok,Rv,Rw,Rx=ao(object)if not ok then return false end
local lK=object.oKoopaMovementType
if type(lK)~="number"or lK<(KOOPA_BP_KOOPA_THE_QUICK_BASE or 2)then
return false
end
if object.oPrevAction~=lI then return false end
local oy=tonumber(object.oTimer)or 0
if oy<=lJ then return false end
local dh=aM(object,oy==lJ+1)
local kC=object.oAction==eK
local gJ=tonumber(object.oKoopaAgility)or 1.0
local step=rate((dh.agility or gJ)*150.0)
local r4=tonumber(object.oMoveAngleYaw)or 0
local mL=tonumber(object.oPathedTargetPitch)or 0
local from=r4
if not kC then from=a4(r4,tonumber(object.oPathedTargetYaw)or 0,step)end
local qm,w4,zB=follow(object,Rv,Rw,Rx,dh,oy>lJ+1)if qm==nil then return false end
local lL=object.parentObj
if qm==-1 then
if lL~=nil and lL~=object then
lL.oKoopaRaceEndpointKoopaFinished=1
end
if not kC then
object.oAction=eK
iC(object)end
else
if kC then
object.oAction=lI
iC(object)end
local r5=tonumber(object.oForwardVel)or 0.0
local w5=r5
if not kC and dh.fwd~=nil and dh.sub==g6
and object.oSubAction==g6 then
local top,tP=gJ*6.0,gJ*0.1
w5=r5+eJ(dh.fwd,top*(1.0+sins(zB)),tP)-eJ(dh.fwd,top*(1.0+sins(mL)),tP)object.oForwardVel=w5
end
local yaw=aQ(from,w4,step)lG(object,r5,r4,w5,yaw)object.oMoveAngleYaw=yaw
end
dh.agility=tonumber(object.oKoopaAgility)or gJ
dh.fwd=tonumber(object.oForwardVel)or 0.0
dh.sub=object.oSubAction
return true
end
function G.land_ktq_finish(object)
local ok,Ry,Rz,RA=ao(object)if not ok then return false end
if(tonumber(object.oKoopaRaceEndpointRaceBegun)or 0)==0 then return false end
if(tonumber(object.oKoopaRaceEndpointRaceEnded)or 0)~=0 then return false end
if type(bhv_koopa_race_endpoint_update)~="function"then return false end
local player=OF.util.optional("nearest_player_to_object",nil,object)if player==nil then return false end
if dB(object,player,Ry,Rz,RA)>=ox then return false end
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
object.oPosX,object.oPosY,object.oPosZ=player.oPosX,player.oPosY,player.oPosZ
pcall(bhv_koopa_race_endpoint_update)object.oPosX,object.oPosY,object.oPosZ=x,y,z
return true
end
J(id_bhvKoopa,nil,G.land_ktq_race,OBJ_LIST_PUSHABLE)J(id_bhvKoopaRaceEndpoint,nil,G.land_ktq_finish,OBJ_LIST_DEFAULT)
local ga,eM=3,4
function G.land_racing_penguin(object)
local ok,RB,RC,RD=ao(object)if not ok then return false end
if object.oPrevAction~=ga then return false end
local tQ=tonumber(object.oTimer)or 0
local zC=aM(object,tQ==0)
local oz=object.oAction==eM
local w6=tonumber(object.oForwardVel)or 0.0
local step=rate(15.0*w6)
local r6=tonumber(object.oMoveAngleYaw)or 0
local from=r6
if not oz then from=a4(r6,tonumber(object.oPathedTargetYaw)or 0,step)end
local qn,w7=follow(object,RB,RC,RD,zC,tQ>0)if qn==nil then return false end
if qn==-1 then
if not oz then
object.oRacingPenguinReachedBottom=1
object.oAction=eM
iC(object)end
return true
end
if oz then
object.oRacingPenguinReachedBottom=0
object.oAction=ga
iC(object)end
local yaw=aQ(from,w7,step)lG(object,w6,r6,w6,yaw)object.oMoveAngleYaw=yaw
return true
end
local iD,eN=1000.0,500.0
local function eO(object)return OF.util.optional("nearest_player_to_object",nil,object)end
local function jW(a,b)
local dx,dy,dz=b.oPosX-a.oPosX,b.oPosY-a.oPosY,b.oPosZ-a.oPosZ
return U(dx*dx+dy*dy+dz*dz)end
function G.land_penguin_finish_line(object)
local ok,RE,RF,IJ=ao(object)if not ok then return false end
local racer=object.parentObj
if racer==nil then return false end
local kD=aM(object)
local before=kD.won
local won=(tonumber(racer.oRacingPenguinMarioWon)or 0)~=0
kD.won=won
if(tonumber(racer.oRacingPenguinReachedBottom)or 0)~=0 then return false end
local player=eO(object)if player==nil then return false end
local inside=dB(object,player,RE,RF,IJ)<iD
and(player.oPosZ-object.oPosZ)/IJ<0.0
if inside and not won then
racer.oRacingPenguinMarioWon=1
kD.won=true
OF.util.optional("network_send_object",nil,racer,true)return true
end
local engine=jW(object,player)<iD and player.oPosZ-object.oPosZ<0.0
if won and before==false and engine and not inside then
racer.oRacingPenguinMarioWon=0
kD.won=false
OF.util.optional("network_send_object",nil,racer,true)return true
end
return false
end
function G.land_penguin_shortcut(object)
local ok,RG,RH,RI=ao(object)if not ok then return false end
local racer=object.parentObj
if racer==nil then return false end
local kE=aM(object)
local before=kE.cheated
local je=(tonumber(racer.oRacingPenguinMarioCheated)or 0)~=0
kE.cheated=je
local player=eO(object)if player==nil then return false end
local inside=dB(object,player,RG,RH,RI)<eN
if inside and not je then
racer.oRacingPenguinMarioCheated=1
kE.cheated=true
OF.util.optional("network_send_object",nil,racer,true)return true
end
if je and before==false and jW(object,player)<eN and not inside then
racer.oRacingPenguinMarioCheated=0
kE.cheated=false
OF.util.optional("network_send_object",nil,racer,true)return true
end
return false
end
J(id_bhvRacingPenguin,nil,G.land_racing_penguin,OBJ_LIST_GENACTOR)J(id_bhvPenguinRaceFinishLine,nil,G.land_penguin_finish_line,OBJ_LIST_DEFAULT)J(id_bhvPenguinRaceShortcutCheck,nil,G.land_penguin_shortcut,OBJ_LIST_DEFAULT)
local d3,ek,lM=0,1,2
local jX=800.0
local g7={{-1831,-1177,-1178},{-3674,-1379,-962},{-1463,-1210,-2231},{-2019,-1279,-3077},{-3005,-1197,-1874},{-1387,-1254,-2541},{-894,-1223,-1421},{-187,-1279,-1662},{-1092,-1279,-3188},{-214,-1279,-2432},}
local dC=false
local function qo(object,IK,RJ,IL)
local x,y,z=object.oPosX/IK,object.oPosY/RJ,object.oPosZ/IL
local player=OF.util.optional("nearest_player_to_object",nil,object)
local best,AJ=-1,-10000.0
for i,p in ipairs(g7)do
local dx,dy,dz=p[1]-x,p[2]-y,p[3]-z
if dx*dx+dy*dy+dz*dz<jX*jX then
local d=10000.0
if player~=nil then
local IM,IN=p[1]-player.oPosX/IK,p[3]-player.oPosZ/IL
d=IM*IM+IN*IN
end
if AJ<d then best,AJ=i-1,d end
end
end
return best
end
function G.land_mips(object)
local ok,IO,IP,IR=ao(object)if not ok then return false end
if(tonumber(object.oHeldState)or 0)~=0 then return false end
local was,now=object.oPrevAction,object.oAction
if was==d3 then
if now==d3 or dC then return false end
local pick=qo(object,IO,IP,IR)object.oMipsStartWaypointIndex=pick
aM(object,true)if pick<0 then
object.oAction=lM
else
object.oAction=ek
OF.util.optional("cur_obj_init_animation",nil,1)end
return true
end
if was~=ek then return false end
local start=object.oPlatformOnTrackStartWaypoint
local first=g7[(tonumber(object.oMipsStartWaypointIndex)or-1)+1]
local tR=start~=nil and start.pos or nil
if first==nil or tR==nil or tR.x~=first[1]or tR.y~=first[2]or tR.z~=first[3]then
dC=true
end
local tS=tonumber(object.oTimer)or 0
local zD=aM(object,tS==0)
local Db=tonumber(object.oMoveAngleYaw)or 0
local lN,qp=follow(object,IO,IP,IR,zD,tS>0)if lN==nil then return false end
local tT=now==d3
if lN==-1 and not tT then
object.oAction=d3
OF.util.optional("cur_obj_init_animation",nil,0)elseif lN~=-1 and tT then
object.oAction=ek
OF.util.optional("cur_obj_init_animation",nil,1)end
local AK=tonumber(object.oForwardVel)or 0.0
lG(object,AK,Db,AK,qp)object.oMoveAngleYaw=qp
return true
end
function G.land_mips_table_off()return dC
end
J(id_bhvMips,nil,G.land_mips,OBJ_LIST_GENACTOR)
local oA,g8,iE,gb=0,1,2,4
local g9,iF=50,120
function G.land_unagi(object)
local ok,IS,IT,IU=ao(object)if not ok then return false end
local was,now=object.oPrevAction,object.oAction
if was==oA then
if now~=g8 then return false end
local start=object.oPlatformOnTrackStartWaypoint
local lO=start~=nil and start.pos or nil
if lO==nil or object.oPosX~=lO.x or object.oPosY~=lO.y
or object.oPosZ~=lO.z then return false end
object.oPosX,object.oPosY,object.oPosZ=lO.x*IS,lO.y*IT,lO.z*IU
return true
end
if was~=g8 and was~=gb then return false end
local tU=tonumber(object.oTimer)or 0
local zE=aM(object,tU==0)
local qq=tonumber(object.oMoveAnglePitch)or 0
local w8=tonumber(object.oMoveAngleYaw)or 0
local qr=a4(qq,tonumber(object.oPathedTargetPitch)or 0,g9)
local uP=a4(w8,tonumber(object.oPathedTargetYaw)or 0,iF)
local lP,w9,zF=follow(object,IS,IT,IU,zE,tU>0)if lP==nil then return false end
if was==gb then
local tV=now==iE
if lP==-1 and not tV then
object.oAction=iE
elseif lP~=-1 and tV then
object.oAction=gb
end
end
local hu=aQ(qr,zF,g9)
local qs=aQ(uP,w9,iF)g5(object,tonumber(object.oForwardVel)or 0.0,qq,w8,hu,qs)object.oMoveAnglePitch,object.oFaceAnglePitch=hu,hu
object.oMoveAngleYaw=qs
return true
end
J(id_bhvUnagi,nil,G.land_unagi,OBJ_LIST_GENACTOR)
local hv,oB=0,1
local di=0x80
function G.land_manta_ray(object)
local ok,RK,RL,RM=ao(object)if not ok then return false end
local was=object.oPrevAction
if was~=hv and was~=oB then return false end
local zG=aM(object)
local qt=tonumber(object.oMoveAnglePitch)or 0
local xa=tonumber(object.oMoveAngleYaw)or 0
local qu=a4(qt,tonumber(object.oMantaTargetPitch)or 0,di)
local uQ=a4(xa,tonumber(object.oMantaTargetYaw)or 0,di)
local xb,qv,tW=follow(object,RK,RL,RM,zG,true)if xb==nil then return false end
local lQ=aQ(qu,tW,di)
local qw=aQ(uQ,qv,di)g5(object,tonumber(object.oForwardVel)or 0.0,qt,xa,lQ,qw)object.oMoveAnglePitch,object.oMoveAngleYaw=lQ,qw
object.oMantaTargetPitch,object.oMantaTargetYaw=tW,qv
return true
end
function G.land_manta_ray_init(object)kit.npc_forget(object)return G.land_manta_ray(object)end
J(id_bhvMantaRay,G.land_manta_ray_init,G.land_manta_ray,OBJ_LIST_GENACTOR)
local r7,qx=0,1
local jY=0x400
local jf=7000
local function mM(Dc)if id_bhvWhitePuffExplosion==nil then return end
local lR=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvWhitePuffExplosion)while lR~=nil do
local after=OF.util.optional("obj_get_next_with_same_behavior_id",nil,lR)if lR.parentObj==Dc then OF.util.optional("obj_mark_for_deletion",nil,lR)end
lR=after
end
end
function G.land_ball_roll(object)
local ok,IV,IW,IX=ao(object)if not ok then return false end
local was=object.oPrevAction
if was==r7 then
local tX=aM(object,true)
local xc,xd=follow(object,IV,IW,IX,tX,false)if xc==nil then return false end
object.oMoveAngleYaw=xd
tX.active=object.activeFlags
return true
end
if was~=qx then return false end
local oC=aM(object)
local Dd=tonumber(object.oMoveAngleYaw)or 0
local from=a4(Dd,tonumber(object.oPathedTargetYaw)or 0,jY)
local tY=(tonumber(object.activeFlags)or 0)==0
local lS,qy=follow(object,IV,IW,IX,oC,true)if lS==nil then return false end
object.oMoveAngleYaw=aQ(from,qy,jY)object.oBowlingBallTargetYaw=qy
if lS==-1 and not tY then
local near=OF.util.optional("is_point_within_radius_of_mario",false,object.oPosX,object.oPosY,object.oPosZ,jf)if near==true or(type(near)=="number"and near~=0)then
OF.util.optional("spawn_mist_particles",nil)
OF.util.optional("spawn_mist_particles_variable",nil,0,0,92.0)end
OF.util.optional("obj_mark_for_deletion",nil,object)return true
end
if lS~=-1 and tY then
object.activeFlags=oC.active or ACTIVE_FLAG_ACTIVE or 1
mM(object)end
oC.active=object.activeFlags
return true
end
J(id_bhvBowlingBall,G.land_ball_roll,G.land_ball_roll,OBJ_LIST_GENACTOR)
function G.land_ball_spawner(object)
local ok,RN,RO,RP=ao(object)if not ok then return false end
local oD=tonumber(object.oBBallSpawnerMaxSpawnDist)if oD==nil or oD<=0 then return false end
object.oBBallSpawnerMaxSpawnDist=oD*P(N(RN),N(RO),N(RP))return true
end
J(id_bhvBobBowlingBallSpawner,G.land_ball_spawner,nil,OBJ_LIST_GENACTOR)J(id_bhvTtmBowlingBallSpawner,G.land_ball_spawner,nil,OBJ_LIST_GENACTOR)
local oE,oF=0,2
local jZ=-1
local d4,jg=0x80,0x100
local gc,jh=0x400,0x800
local lT=0
local ji,b0=300.0,5
local ha=1000.0
local el={}
local function oG(object)return R((tonumber(object.oBehParams)or 0)/65536)%65536
end
local function mN(object)
local start=object.oPlatformOnTrackStartWaypoint
local p=start~=nil and start.pos or nil
if p==nil then return nil end
local key=tostring(g4(object))..":"..p.x..","..p.y..","..p.z
local tZ=el[key]if tZ~=nil then return tZ or nil end
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local De=object.oPlatformOnTrackPrevWaypoint
local flags=object.oPlatformOnTrackPrevWaypointFlags
local zH,yaw=object.oPlatformOnTrackPitch,object.oPlatformOnTrackYaw
local list={}
local n=fo(object,function(at,hw)
local lU=hw.pos
if lU==nil then return nil end
list[at]={wp=hw,x=lU.x,y=lU.y,z=lU.z,flags=tonumber(hw.flags)or 0}return lU.x,lU.y,lU.z
end)object.oPosX,object.oPosY,object.oPosZ=x,y,z
object.oPlatformOnTrackPrevWaypoint=De
object.oPlatformOnTrackPrevWaypointFlags=flags
object.oPlatformOnTrackPitch,object.oPlatformOnTrackYaw=zH,yaw
if n==nil then
el[key]=false
return nil
end
el[key]=list
return list
end
local function iG(list,k,x,y,z,gd,loop)
local n=#list
local jj,gK=k,k
local dx,dy,dz,lV=0.0,0.0,0.0,100.0
local kF=false
if n<1 or not(gd<math.huge)then return x,y,z,jj,false end
local steps,t0=0,0.0
repeat
jj=gK
gK=gK+1
if gK>n then
kF=true
if not loop then return nil,nil,nil,jj,true end
gK=1
end
local w=list[gK]dx,dy,dz=w.x-x,w.y-y,w.z-z
lV=U(dx*dx+dy*dy+dz*dz)gd=gd-lV
x,y,z=x+dx,y+dy,z+dz
steps,t0=steps+1,t0+lV
if steps%n==0 then
if not(t0>0.0)then return x,y,z,jj,kF end
t0=0.0
end
if steps>=4096 then return x,y,z,jj,kF end
until not(gd>0.0)
local t=0.0
if lV>0.0 then t=gd/lV end
return x+dx*t,y+dy*t,z+dz*t,jj,kF
end
local function oH(list,hx)
local t1=hx~=nil and hx.pos or nil
if t1==nil then return 1 end
for i,w in ipairs(list)do
if w.x==t1.x and w.y==t1.y and w.z==t1.z
and w.flags==(tonumber(hx.flags)or 0)then return i end
end
return 1
end
local function mO(flags,loop,uR)if flags==jZ and not loop then return false end
if flags~=0 and uR then return false end
return true
end
local function hb(object,list,k,x,y,z,loop,base,first,Df,RQ,RS,RT)if id_bhvTrackBall==nil then return end
local mine={}
local jk=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvTrackBall)while jk~=nil do
if jk.parentObj==object then
local i=(tonumber(jk.oBehParams2ndByte)or 0)-base
if i>=first and i<=Df then mine[#mine+1]={jk,i}end
end
jk=OF.util.optional("obj_get_next_with_same_behavior_id",nil,jk)end
for _,entry in ipairs(mine)do
local AL,IY,IZ=iG(list,k,x,y,z,ji*entry[2],loop)if AL==nil then
OF.util.optional("obj_mark_for_deletion",nil,entry[1])else
entry[1].oPosX,entry[1].oPosY,entry[1].oPosZ=AL*RQ,IY*RS,IZ*RT
end
end
end
local function hc(value)return ad(P(value,100),500)end
function G.land_track(object)if object==nil then return false end
local ok,oI,oJ,oK=ao(object)if not ok then
local oM=kit.npc_peek(object)if oM~=nil and oM.reach~=nil and object.oCollisionDistance==0.0 then
object.oCollisionDistance=oM.reach
oM.vx=nil
end
return false
end
local ab=aM(object)if object.oPlatformOnTrackStartWaypoint==nil then return false end
local list=ab.list
if list==nil then
list=mN(object)if list==nil or#list<1 then return false end
ab.list=list
end
local first=ab.reach==nil
if first then
local t2=tonumber(object.oCollisionDistance)or 0.0
ab.reach=t2>0.0 and t2 or ha
end
local bits=oG(object)
local loop=OF.util.has_flag(bits,jg)
local jl=(tonumber(object.oPlatformOnTrackIsNotSkiLift)or 1)==0
local base=tonumber(object.oPlatformOnTrackBaseBallIndex)or 0
local was=object.oPrevAction
if was==oE then
local s=list[1]ab.k,ab.wpFlags=1,0
object.oPosX,object.oPosY,object.oPosZ=s.x*oI,s.y*oJ,s.z*oK
object.oHomeX,object.oHomeY,object.oHomeZ=s.x*oI,s.y*oJ,s.z*oK
if OF.util.has_flag(bits,d4)then
hb(object,list,1,s.x,s.y,s.z,loop,base,1,b0,oI,oJ,oK)end
elseif ab.vx==nil then
ab.k=oH(list,object.oPlatformOnTrackPrevWaypoint)ab.wpFlags=tonumber(object.oPlatformOnTrackPrevWaypointFlags)or 0
ab.pitch=tonumber(object.oPlatformOnTrackPitch)or 0
ab.yaw=tonumber(object.oPlatformOnTrackYaw)or 0
elseif was==oF and mO(ab.wpFlags,loop,jl)then
local zI,zJ,zK,k=ab.vx,ab.vy,ab.vz,ab.k
local xe,AM,AN,xf,zL=iG(list,k,zI,zJ,zK,tonumber(object.oForwardVel)or 0.0,loop)
local flags=0
if zL then flags=jZ end
if xe~=nil then
if xf~=k then
if flags==0 then flags=list[k].flags end
ab.k=xf
end
local oN,xg,oO=(xe-zI)*oI,(AM-zJ)*oJ,(AN-zK)*oK
object.oPosX,object.oPosY,object.oPosZ=xe*oI,AM*oJ,AN*oK
object.oVelX,object.oVelY,object.oVelZ=oN,xg,oO
ab.pitch=jU(atan2s(U(oN*oN+oO*oO),-xg))ab.yaw=jU(atan2s(oO,oN))else
object.oPosX,object.oPosY,object.oPosZ=zI*oI,zJ*oJ,zK*oK
object.oVelX,object.oVelY,object.oVelZ=ab.velX,ab.velY,ab.velZ
end
ab.wpFlags=flags
object.oPlatformOnTrackPitch,object.oPlatformOnTrackYaw=ab.pitch,ab.yaw
object.oMoveAnglePitch,object.oMoveAngleYaw=ab.pitch,ab.yaw
if not OF.util.has_flag(bits,gc)then
local target=jU(ab.yaw+0x4000)
local face=aQ(ab.face,target,hc(R(jV(target,ab.face)/20)))object.oFaceAngleYaw=face
object.oAngleVelYaw=jU(face-ab.face)end
if OF.util.has_flag(bits,jh)and not jl then
local xh=aQ(ab.roll,ab.pitch,hc(R(jV(ab.pitch,ab.roll)/20)))object.oFaceAngleRoll=xh
object.oAngleVelRoll=jU(xh-ab.roll)end
if not jl and object.oPlatformOnTrackType==lT then
object.oPosY=object.oPosY+(tonumber(object.oPlatformOnTrackOffsetY)or 0.0)end
if base~=ab.base and OF.util.has_flag(bits,d4)then
hb(object,list,k,zI,zJ,zK,loop,base,b0,b0,oI,oJ,oK)end
end
object.oPlatformOnTrackPrevWaypoint=list[ab.k].wp
object.oPlatformOnTrackPrevWaypointFlags=ab.wpFlags
ab.vx,ab.vy,ab.vz=object.oPosX/oI,object.oPosY/oJ,object.oPosZ/oK
ab.velX=tonumber(object.oVelX)or 0.0
ab.velY=tonumber(object.oVelY)or 0.0
ab.velZ=tonumber(object.oVelZ)or 0.0
ab.face=tonumber(object.oFaceAngleYaw)or 0
ab.roll=tonumber(object.oFaceAngleRoll)or 0
ab.base=base
if ab.pitch==nil then
ab.pitch=tonumber(object.oPlatformOnTrackPitch)or 0
ab.yaw=tonumber(object.oPlatformOnTrackYaw)or 0
end
if not first and type(load_object_collision_model)=="function"then
object.oCollisionDistance=P(ab.reach,ha*P(N(oI),N(oJ),N(oK)))load_object_collision_model()end
object.oCollisionDistance=0.0
return true
end
function G.land_track_init(object)kit.npc_forget(object)return G.land_track(object)end
J(id_bhvPlatformOnTrack,G.land_track_init,G.land_track)
local cl,j_,oP=1700.0,200.0,0x80
function G.land_sushi_shark(object)
local ok,I_,RU,I0=ao(object)if not ok then return false end
local a=jU((tonumber(object.oSushiSharkUnkF4)or 0)-oP)
local I1,RV,z0=object.oPosX,object.oPosY,object.oPosZ
if N(I1-(object.oHomeX+sins(a)*cl))>0.01
or N(z0-(object.oHomeZ+coss(a)*cl))>0.01 then
return false
end
local zM=RV-object.oHomeY-sins(a)*j_
object.oPosX=object.oHomeX+sins(a)*cl*I_
object.oPosZ=object.oHomeZ+coss(a)*cl*I0
object.oPosY=zM+object.oHomeY+sins(a)*j_*RU
object.oMoveAngleYaw=jU(atan2s(-sins(a)*I0,coss(a)*I_))if id_bhvObjectWaveTrail~=nil then
local dj=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvObjectWaveTrail)while dj~=nil do
if dj.parentObj==object and dj.oPosX==I1 and dj.oPosZ==z0 then
dj.oPosX,dj.oPosY,dj.oPosZ=object.oPosX,object.oPosY,object.oPosZ
end
dj=OF.util.optional("obj_get_next_with_same_behavior_id",nil,dj)end
end
return true
end
J(id_bhvSushiShark,nil,G.land_sushi_shark,OBJ_LIST_GENACTOR)end)()
local fN=3
local fp=30
local cm={}
local function fH(object,offset,speed)
local at=offset+speed
if object.oAction~=fN then return at end
if at>=0.0 then return at end
local iH=object.oTimer
if type(iH)~="number"then return at end
if object.oAction~=object.oPrevAction then
iH=0
else
iH=iH+1
end
if iH>fp then return 0.0 end
return at
end
G.land_bar_next=fH
local function dD(object)
local qz=object.oSyncID
if type(qz)~="number"or qz==0 then return false end
local ok,RW,_,RX=aa()
local ge=cm[qz]if not ok then
if ge~=nil then
object.oHomeX,object.oHomeZ=ge.x,ge.z
cm[qz]=nil
end
return false
end
if ge==nil then
local I2,I3=object.oHomeX,object.oHomeZ
if type(I2)~="number"or type(I3)~="number"then return false end
ge={x=I2,z=I3}cm[qz]=ge
end
local offset=object.oTTCMovingBarOffset
local speed=object.oTTCMovingBarSpeed
local yaw=object.oMoveAngleYaw
if type(offset)~="number"or type(speed)~="number"or type(yaw)~="number"then return false end
local at=fH(object,offset,speed)object.oHomeX=ge.x+at*coss(yaw)*(RW-1.0)object.oHomeZ=ge.z+at*sins(yaw)*(RX-1.0)return true
end
G.land_ttc_bar=dD
local function gR(object)
local ok=aa()if not ok then return false end
local m7=dD(object)if m7 then
G.landMotion=(G.landMotion or 0)+1
else
G.landMotionRefused=(G.landMotionRefused or 0)+1
end
return m7
end
function G.forget_bars()cm={}end
J(id_bhvTTCMovingBar,gR,dD)end
local oQ=200.0
local function gf(object)if object==nil then return false end
local ok,Dg=pcall(function()return obj_has_behavior_id(object,id_bhvDoor)~=0
or obj_has_behavior_id(object,id_bhvDoorWarp)~=0
end)return ok and Dg
end
G.land_is_door=gf
G.landDoors=0
local function cn(object,RY,RZ)if object==nil then return false end
if find_floor==nil or sins==nil or coss==nil then return false end
local t3=P(RY,RZ)if not(t3>1.0)then return false end
if G.landLiveOn then return false end
if not gf(object)then return false end
local ok,wrote=pcall(function()
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
local yaw=object.oMoveAngleYaw
if type(x)~="number"or type(y)~="number"or type(z)~="number"or type(yaw)~="number"then return false end
local out=oQ*t3
local dx,dz=sins(yaw)*out,coss(yaw)*out
local room=function(R_,R0)
local _,floor=find_floor(R_,y,R0)if floor==nil then return nil end
local n=floor.room
if type(n)~="number"then return nil end
return n
end
local here,t4,qA=room(x,z),room(x+dx,z+dz),room(x-dx,z-dz)
local any=false
if here~=nil then object.oDoorUnkF8=here;any=true end
if t4~=nil then object.oDoorUnkFC=t4;any=true end
if qA~=nil then object.oDoorUnk100=qA;any=true end
return any
end)if not(ok and wrote)then return false end
G.landDoors=(G.landDoors or 0)+1
return true
end
G.land_door_rooms=cn
do
local eP,jm=1,3
G.landLeaves=0
local function iI()if(G.landShaped or 0)<=0 then return false end
if not az then return false end
local size=T
if size==nil then return false end
local I4,I5=size.x,size.z
if type(I4)~="number"or type(I5)~="number"then return false end
local I6,I7=P(I4,1.0),P(I5,1.0)if I6==1.0 and I7==1.0 then return false end
return true,I6,I7
end
local function cF(object)if object==nil then return false end
local ran=object.oPrevAction
if ran~=eP and ran~=jm then return false end
local ok,I8,I9=iI()if not ok then return false end
local Dh,Di=object.oVelX,object.oVelZ
local Ja,Jb=object.oPosX,object.oPosZ
if type(Dh)~="number"or type(Di)~="number"or type(Ja)~="number"or type(Jb)~="number"then return false end
if Dh==0.0 and Di==0.0 then return false end
local xi=G.exactRec[object]if xi~=nil and not xi.turning and T~=nil then
local g=P(OF.scaler.reach_x(xi.face,T),1.0)I8,I9=g,g
end
object.oPosX=Ja+Dh*(I8-1.0)object.oPosZ=Jb+Di*(I9-1.0)if ran==eP and object.oTimer==0 then
G.landLeaves=(G.landLeaves or 0)+1
end
return true
end
G.land_star_leaf=cF
if id_bhvStarDoor~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvStarDoor,OBJ_LIST_SURFACE,false,cF,cF)end
end
do
local gg=2
G.landLids=0
local function hy()if(G.landShaped or 0)<=0 then return false end
if not az then return false end
local size=T
if size==nil then return false end
local Jc,Jd=size.x,size.y
if type(Jc)~="number"or type(Jd)~="number"then return false end
local Je,Jf=P(Jc,1.0),P(N(Jd),1.0)if Je==1.0 and Jf==1.0 then return false end
return true,Je,Jf
end
local function co(object)if object==nil then return false end
if object.oPrevAction~=gg then return false end
local flags=object.activeFlags
if type(flags)~="number"or flags==0 then return false end
local ok,R1,R2=hy()if not ok then return false end
local Dj,Dk=object.oVelX,object.oVelY
local Jg,py=object.oPosX,object.oPosY
if type(Dj)~="number"or type(Dk)~="number"or type(Jg)~="number"or type(py)~="number"then return false end
if Dj==0.0 and Dk==0.0 then return false end
object.oPosX=Jg+Dj*(R1-1.0)object.oPosY=py+Dk*(R2-1.0)if object.oTimer==0 then
G.landLids=(G.landLids or 0)+1
end
return true
end
G.land_cannon_lid=co
if id_bhvCannonClosed~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvCannonClosed,OBJ_LIST_SURFACE,false,co,co)end
end
do
G.landGates=0
local function hz()if(G.landShaped or 0)<=0 then return false end
if not az then return false end
local size=T
if size==nil then return false end
local Jh=size.x
if type(Jh)~="number"then return false end
local Ji=N(Jh)if Ji==1.0 then return false end
return true,Ji
end
local function d5(object)if object==nil then return false end
local ok,Dl=hz()if not ok then return false end
local Dm=object.oParentRelativePosX
local Jj=object.oParentRelativePosY
local Jk=object.oParentRelativePosZ
if type(Dm)~="number"or type(Jj)~="number"or type(Jk)~="number"then return false end
if Dm==0.0 or Jj~=0.0 or Jk~=0.0 then return false end
local lW=object.parentObj
if lW==nil then return false end
local Dn,Do=object.oPosX,object.oPosZ
local Jl,Jm=lW.oPosX,lW.oPosZ
if type(Dn)~="number"or type(Do)~="number"or type(Jl)~="number"or type(Jm)~="number"then return false end
object.oPosX=Dn+(Dn-Jl)*(Dl-1.0)object.oPosZ=Do+(Do-Jm)*(Dl-1.0)object.oParentRelativePosX=Dm*Dl
G.landGates=(G.landGates or 0)+1
return true
end
G.land_grill_half=d5
if id_bhvOpenableCageDoor~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvOpenableCageDoor,OBJ_LIST_SURFACE,false,d5,nil)end
end
function G.land_grow_one(object,oR,qB,oS,R3,sizes)
local jn=false
if not G.landLiveOn and G.live_keep_vanilla~=nil then G.live_keep_vanilla(object)end
if sizes and bh(object,oR,qB,oS)then
jn=true
elseif sizes and bE(object,oR,qB,oS)then
jn=true
elseif a6(object,oR,qB,oS)then
jn=true
elseif G.land_fixture_object(object,oR,qB,oS)then
jn=true
elseif sizes and G.land_keep_object(object,oR,qB,oS)then
jn=true
end
if not G.land_warp_object(object,oR,qB,oS)then
G.land_cull_object(object,oR,qB,oS)end
G.land_bomb_refuse(object)bT(object,R3,false)bF(object,oR,qB,oS)cn(object,oR,oS)G.land_pole_top(object)return jn
end
function G.land_grow()if aJ then return 0 end
if(G.landShaped or 0)<=0 then return 0 end
local size=T
if size==nil then return 0 end
local Jn,Dp,Jo=size.x,size.y,size.z
if Jn==1.0 and Dp==1.0 and Jo==1.0 then return 0 end
aJ=true
local sizes=obj_scale_xyz~=nil
local R4,R5,R6=N(Jn),N(Dp),N(Jo)
local kG=0
for _,list in ipairs(b9)do
G.walks=G.walks+1
local object=obj_get_first(list)
local r8=0
while object~=nil and r8<1200 do
if G.land_grow_one(object,R4,R5,R6,Dp,sizes)then
kG=kG+1
end
if cv(object)then
G.landPathed=(G.landPathed or 0)+1
end
r8=r8+1
object=obj_get_next(object)end
end
G.landGrown=(G.landGrown or 0)+kG
return kG
end
G.LIVE_SIZE_MS=2.5
G.LIVE_SIZE_LEAST=8
G.liveAt=setmetatable({},{__mode="k"})G.liveOrder,G.liveCursor,G.liveOwed={},1,0
G.liveBalls={}G.liveSizedMs=0
do
local Jp,Jq,Jr=1.0,1.0,1.0
function G.live_keep_axes()return Jp,Jq,Jr end
local function keep(v)return math.min(1.0,N(v))end
local xj={"hitboxRadius","hitboxHeight","hurtboxRadius","hurtboxHeight","hitboxDownOffset","oCollisionDistance","oDrawingDistance"}G.liveOrig=setmetatable({},{__mode="k"})
local function oT(object)
local h=object~=nil and object.header or nil
return h~=nil and h.gfx~=nil and h.gfx.scale~=nil
end
local function fq(object)
local Dq=object.header.gfx.scale
local t={Dq.x,Dq.y,Dq.z}for i,f in ipairs(xj)do t[3+i]=object[f]end
return t
end
local function qC(a,b)for i=1,#a do
if N((a[i]or 0)-(b[i]or 0))>1e-4*P(1,N(a[i]or 0))then return false end
end
return true
end
local function m8(t)
local R7,R8,R9=G.land_loaded()return t.x==R7 and t.y==R8 and t.z==R9
end
local function oU(t)return t.x==1.0 and t.y==1.0 and t.z==1.0 end
local function iJ(object,a,sizes)if sizes and obj_scale_xyz~=nil then obj_scale_xyz(object,a[1],a[2],a[3])end
for i,f in ipairs(xj)do object[f]=a[3+i]end
end
function G.live_keep_vanilla(object)if G.landLiveOn or object==nil or not oT(object)then return end
local xk=G.liveOrig
local where=aK()
local xl=xk[object]if xl~=nil and xl.where==where and xl.van~=nil then return end
xk[object]={where=where,van=fq(object)}end
local function r9(object,from,now,sizes)G.liveAt[object]=now
local Js,Dr,Jt=now.x/from.x,now.y/from.y,now.z/from.z
if Js==1.0 and Dr==1.0 and Jt==1.0 then return false end
local lX=G.liveOrig
local b4=lX[object]
local where=aK()if b4~=nil and b4.where~=where then b4=nil;lX[object]=nil end
if not oT(object)then b4=nil;lX[object]=nil end
if b4==nil and oT(object)then
b4={where=where}lX[object]=b4
end
if b4~=nil and b4.last~=nil and not qC(b4.last,fq(object))then
b4=nil;lX[object]=nil
end
if b4~=nil and b4.at==nil and m8(from)then b4.at=fq(object)end
Jp,Jq,Jr=keep(now.x)/keep(from.x),keep(now.y)/keep(from.y),keep(now.z)/keep(from.z)G.liveWasT,G.liveNowT=from,now
G.land_grow_one(object,N(Js),N(Dr),N(Jt),Dr,sizes)if b4~=nil then
if m8(now)and b4.at~=nil then
iJ(object,b4.at,sizes)elseif oU(now)and b4.van~=nil then
iJ(object,b4.van,sizes)end
b4.last=fq(object)end
return true
end
function G.land_live_size(now,sizes,budget,zN)
local order=G.liveOrder
local n=#order
if n==0 then G.liveOwed=0;return 0 end
local kH=OF.scaler~=nil and OF.scaler.ms_now or nil
local zO=kH~=nil and kH()or nil
local i=G.liveCursor
if i<1 or i>n then i=1 end
local done,sb,oV=0,0,false
for _=1,n do
local object=order[i]i=i%n+1
local from=G.liveAt[object]if from~=nil and(from.x~=now.x or from.y~=now.y or from.z~=now.z)and(not zN or object.activeFlags~=0)then
if oV then
sb=sb+1
else
r9(object,from,now,sizes)done=done+1
if done>=G.LIVE_SIZE_LEAST and zO~=nil and kH()-zO>=budget then
oV=true
G.liveCursor=i
end
end
end
end
if not oV then G.liveCursor=i end
G.liveOwed=sb
for _,Ds in ipairs(G.liveBalls)do G.land_pole_top(Ds)end
if zO~=nil then G.liveSizedMs=G.liveSizedMs+(kH()-zO)end
return done
end
end
function G.land_live_sweep(Sa,Ju,Sb,Sc,Sd,Se,sizes,t5,qD,was,now)
local moved=0
local frame=OF.util.optional("get_global_timer",0)or 0
if G.liveSeat==nil or G.liveSeatAt==nil or frame-G.liveSeatAt>1 then
G.liveSeat=setmetatable({},{__mode="k"})end
G.liveSeatAt=frame
local order,n=G.liveOrder,0
local balls,zP=G.liveBalls,0
local qE=G.liveAt
for _,list in ipairs(b9)do
local object=obj_get_first(list)
local sc=0
while object~=nil and sc<1200 do
local xm=object.oPosY
if G.liveSeat[object]==nil and find_floor~=nil and G.land_is_reachable(object)then
local h,floor=find_floor(object.oPosX,xm,object.oPosZ)if floor~=nil and type(h)=="number"then G.liveSeat[object]=h end
end
if bR(object,Sa,Ju,Sb)then
moved=moved+1
t5[#t5+1]=object
qD[#qD+1]=xm
end
if not G.live_is(object,"mod",G.land_put_by_mod)then
if now==nil then
G.land_grow_one(object,Sc,Sd,Se,Ju,sizes)else
if qE[object]==nil then qE[object]=was end
n=n+1
order[n]=object
if id_bhvYellowBall~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(object,id_bhvYellowBall)~=0 then
zP=zP+1
balls[zP]=object
end
end
end
sc=sc+1
object=obj_get_next(object)end
end
for k=#order,n+1,-1 do order[k]=nil end
for k=#balls,zP+1,-1 do balls[k]=nil end
if now~=nil then G.land_live_size(now,sizes,G.LIVE_SIZE_MS,false)end
return moved
end
G.livePre=nil
function G.land_live_prefetch(budget)
local Dt=G.live_bhv_on()
local ok,done=pcall(G.land_live_prefetch_walk,budget)if Dt then G.live_bhv_off()end
if not ok then error(done,0)end
return done
end
function G.land_live_prefetch_walk(budget)
local frame=OF.util.optional("get_global_timer",0)or 0
if G.liveSeat==nil or G.liveSeatAt==nil or frame-G.liveSeatAt>1 then
G.liveSeat=setmetatable({},{__mode="k"})G.livePre={list=1,skip=0}end
G.liveSeatAt=frame
local hd=G.livePre
if hd==nil then G.livePre={list=1,skip=0};hd=G.livePre end
if find_floor==nil then hd.list=#b9+1 end
local oW=OF.scaler~=nil and OF.scaler.ms_now or nil
local Jv=oW~=nil and oW()or nil
while hd.list<=#b9 do
local object=obj_get_first(b9[hd.list])
local gh=0
while object~=nil and gh<hd.skip do gh=gh+1;object=obj_get_next(object)end
while object~=nil and gh<1200 do
if G.liveSeat[object]==nil and G.land_is_reachable(object)then
local h,floor=find_floor(object.oPosX,object.oPosY,object.oPosZ)if floor~=nil and type(h)=="number"then G.liveSeat[object]=h end
end
gh=gh+1
object=obj_get_next(object)if gh%8==0 and Jv~=nil then
local t=oW()if t~=nil and t-Jv>=(budget or 2)then hd.skip=gh;return false end
end
end
hd.list,hd.skip=hd.list+1,0
end
return true
end
G.liveSeatWatch=nil
function G.land_live_objects(Du,xn,Dv,was,now)if Du==1.0 and xn==1.0 and Dv==1.0 then return 0 end
local sizes=obj_scale_xyz~=nil
local Sf,Sg,Sh=N(Du),N(xn),N(Dv)G.landSizedAt=setmetatable({},{__mode="k"})
local sd=G.land_keep_axes
local gi=type(was)=="table"and type(now)=="table"if gi then G.land_keep_axes=G.live_keep_axes end
local gL,lY={},{}
local where=aK()if where~=G.liveFieldsWhere then
G.land_live_forget()G.liveFieldsWhere=where
end
if gi then G.liveWasT,G.liveNowT=was,now end
G.landLiveOn=true
local xo=G.live_bhv_on()
local ok,moved=pcall(G.land_live_sweep,Du,xn,Dv,Sf,Sg,Sh,sizes,gL,lY,gi and was or nil,gi and now or nil)G.landLiveOn=false
G.liveWasT,G.liveNowT=nil,nil
G.land_keep_axes=sd
if not ok then
if xo then G.live_bhv_off()end
error(moved,0)end
G.liveSeatFromY,G.liveSeatToY=nil,nil
if gi then G.liveSeatFromY,G.liveSeatToY=was.y,now.y end
if G.seatOrigin==nil or G.seatOriginWhere~=where then
G.seatOrigin=setmetatable({},{__mode="k"})G.seatOriginWhere=where
end
G.landLiveSeating=true
local xp,why=pcall(function()for i=1,#gL do
aX(gL[i],lY[i],xn)if gL[i]==G.liveSeatWatch then
local t=G.liveSeatTrace or{}G.liveSeatTrace=t
if#t<400 then
t[#t+1]=string.format("%.0f:%.4f:%.1f>%.1f:H%s",G.liveSeatAt or-1,xn,lY[i],gL[i].oPosY,tostring(G.liveSeat~=nil and G.liveSeat[gL[i]]))end
end
end
end)G.landLiveSeating=false
if xo then G.live_bhv_off()end
if not xp then error(why,0)end
return moved
end
function G.land_live_catchup(budget)if(G.liveOwed or 0)<=0 then return 0 end
local now=OF.scaler~=nil and OF.scaler.total or nil
if type(now)~="table"or aK()~=G.liveFieldsWhere then
G.liveOwed=0
return 0
end
G.landSizedAt=setmetatable({},{__mode="k"})
local se=G.land_keep_axes
G.land_keep_axes=G.live_keep_axes
G.landLiveOn=true
local Dw=G.live_bhv_on()
local ok,n=pcall(G.land_live_size,now,obj_scale_xyz~=nil,budget,true)if Dw then G.live_bhv_off()end
G.landLiveOn=false
G.liveWasT,G.liveNowT=nil,nil
G.land_keep_axes=se
if not ok then
G.liveOwed=0
error(n,0)end
return n
end
function G.land_grown()return aJ
end
local jo=200
G.landQueueFull=0
G.landLeave=setmetatable({},{__mode="k"})G.landLeft=0
function G.land_leave(object)if object~=nil then G.landLeave[object]=true end
return object
end
function G.land_from_wire(object)
local flags=tonumber(object.coopFlags)or 0
if not OF.util.has_flag(flags,COOP_OBJ_FLAG_NETWORK or 0x1)then return false end
local ok,own=pcall(function()return object.parentObj==object end)return ok and own==true
end
function G.land_left(object)if object==nil then return false end
if G.landLeave[object]then return true end
if G.land_from_wire(object)then return true end
return OF.util.asks(OF.powerups,"owns")and OF.powerups.owns(object)==true
end
function G.land_watch_object(object)if object==nil then return false end
if not az then return false end
if(G.landShaped or 0)<=0 then return false end
if T==nil then return false end
if aA>=jo then
G.landQueueFull=(G.landQueueFull or 0)+1
return false
end
aA=aA+1
cR[aA]=object
return true
end
local function lZ(object)
local gj=object.parentObj
if gj==nil then return false end
if id_bhvCoinFormation~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(gj,id_bhvCoinFormation)~=0 then return true end
local Jw=object.oParentRelativePosX
local Jx=object.oParentRelativePosY
local Jy=object.oParentRelativePosZ
if(type(Jw)=="number"and Jw~=0)or(type(Jx)=="number"and Jx~=0)or(type(Jy)=="number"and Jy~=0)then return true end
local ok,same=pcall(function()return gj.oPosX==object.oPosX
and gj.oPosY==object.oPosY
and gj.oPosZ==object.oPosZ
end)return ok and same
end
local function dE(object)if object==nil then return false end
if obj_has_behavior_id==nil then return false end
local ok,star=pcall(function()return obj_has_behavior_id(object,id_bhvStarSpawnCoordinates)~=0
or obj_has_behavior_id(object,id_bhvSpawnedStar)~=0
or obj_has_behavior_id(object,id_bhvSpawnedStarNoLevelExit)~=0
end)return ok and star
end
G.land_is_star=dE
function G.star_lands_over_its_earner(object)if object==nil then return end
if not OF.util.asks(OF.modifiers,"level")then return end
if not OF.util.asks(OF.modifiers,"star_home_lift")then return end
local over=OF.modifiers.star_home_lift()if type(over)~="number"then return end
local m=OF.util.optional("nearest_mario_state_to_object",nil,object)if m==nil or m.pos==nil then return end
object.oHomeX=m.pos.x
object.oHomeY=m.pos.y+over
object.oHomeZ=m.pos.z
end
if hook_behavior~=nil and id_bhvStarSpawnCoordinates~=nil then
hook_behavior(id_bhvStarSpawnCoordinates,OBJ_LIST_LEVEL,false,G.star_lands_over_its_earner)end
local function iK(object,Si,Sj,Sk)if dE(object)then return false end
local sf=object.setHome
if sf~=nil and sf~=0 and sf~=false then return false end
local zQ,zR,zS=object.oHomeX,object.oHomeY,object.oHomeZ
if type(zQ)~="number"or type(zR)~="number"or type(zS)~="number"then return false end
if zQ==0 and zR==0 and zS==0 then return false end
if zQ==object.oPosX and zR==object.oPosY
and zS==object.oPosZ then return false end
object.oHomeX,object.oHomeY,object.oHomeZ=zQ*Si,zR*Sj,zS*Sk
return true
end
do
G.landRespawnRefused=0
G.landRespawnReach=0
local function da(object)if object==nil then return false end
if obj_has_behavior_id==nil or id_bhvRespawner==nil then return false end
local ok,yes=pcall(function()return obj_has_behavior_id(object,id_bhvRespawner)~=0
end)return ok and yes
end
G.land_is_respawner=da
function G.land_respawner(object,Sl,Dx)if not da(object)then return false end
G.landRespawnRefused=(G.landRespawnRefused or 0)+1
local oX=object.oRespawnerMinSpawnDist
if type(oX)~="number"or oX<=0 then return true end
local eQ=Sl
if type(eQ)~="number"or type(Dx)~="number"then return true end
if Dx<eQ then eQ=Dx end
if eQ<=0 or eQ==1.0 then return true end
object.oRespawnerMinSpawnDist=oX*eQ
G.landRespawnReach=(G.landRespawnReach or 0)+1
return true
end
end
function G.land_late_frame()if aA==0 then return 0 end
local size=T
local xq=(G.landShaped or 0)>0
local gk,gS,gl=1.0,1.0,1.0
if size~=nil then gk,gS,gl=size.x,size.y,size.z end
local b5=0
for i=1,aA do
local object=cR[i]cR[i]=nil
if object~=nil and xq and size~=nil
and not(gk==1.0 and gS==1.0 and gl==1.0)then
pcall(function()
local flags=object.activeFlags
if type(flags)=="number"and flags==0 then return end
if G.land_left(object)then
G.landLeft=G.landLeft+1
return
end
if cv(object)then
if aJ then
G.landPathed=(G.landPathed or 0)+1
end
elseif G.land_is_respawner(object)then
G.land_respawner(object,N(gk),N(gl))elseif dE(object)then
elseif G.land_minion_placed(object)or G.land_square_child(object,N(gk),N(gl))or G.land_tower_child(object,N(gk),gS,N(gl))or G.land_layout_child(object,N(gk),gS,N(gl))or G.land_hand_child(object,N(gk),gS,N(gl))then
b5=b5+1
elseif lZ(object)then
if iK(object,gk,gS,gl)then
b5=b5+1
end
else
local Dy=object.oPosY
if aJ then
bT(object,gS,true)bF(object,N(gk),N(gS),N(gl))end
if bR(object,gk,gS,gl)then
aX(object,Dy,gS)if aJ then
cn(object,N(gk),N(gl))end
b5=b5+1
end
end
if aJ and aC(object)and obj_scale_xyz~=nil then
if bh(object,N(gk),N(gS),N(gl))then
G.landGrown=(G.landGrown or 0)+1
end
elseif aJ and obj_scale_xyz~=nil
and bE(object,N(gk),N(gS),N(gl))then
G.landGrown=(G.landGrown or 0)+1
elseif aJ then
if not a6(object,N(gk),N(gS),N(gl))then
G.land_keep_object(object,N(gk),N(gS),N(gl))end
end
if aJ then
if not G.land_warp_object(object,N(gk),N(gS),N(gl))then
G.land_cull_object(object,N(gk),N(gS),N(gl))end
end
end)end
end
aA=0
G.landLate=(G.landLate or 0)+b5
return b5
end
function G.land_object_frame()G.land_late_frame()if aJ then return false end
if not az then return false end
if bf==nil then
bf=0
return false
end
bf=bf+1
if bf<hM then return false end
G.land_grow()return true
end
local eR=-32768
local d6=32767
local function dF(value)
local n=R(value+0.5)if n<eR then return eR end
if n>d6 then return d6 end
return n
end
local function mP(m,Sm,Sn,So)
local xr=m~=nil and m.spawnInfo or nil
local at=xr~=nil and xr.startPos or nil
if at==nil then return false end
local Jz,JA,JB=at.x,at.y,at.z
if type(Jz)~="number"or type(JA)~="number"or type(JB)~="number"then return false end
at.x,at.y,at.z=dF(Jz*Sm),dF(JA*Sn),dF(JB*So)return true
end
local function eS(m)
local at=m~=nil and m.pos or nil
if at==nil then return false end
local x,y,z=at.x,at.y,at.z
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
local height,floor=find_floor(x,y,z)if floor==nil or type(height)~="number"then return false end
if y>=height then return false end
at.y=height
local t6=m.marioObj
if t6~=nil and type(t6.oPosY)=="number"then t6.oPosY=height end
OF.util.skip_interpolation(t6)return true
end
function G.land_stand()if(G.landShaped or 0)<=0 then return false end
return eS(gMarioStates~=nil and gMarioStates[0]or nil)end
local dG={}for _,name in ipairs({"ACT_EXIT_AIRBORNE","ACT_FALLING_EXIT_AIRBORNE","ACT_SPECIAL_EXIT_AIRBORNE","ACT_DEATH_EXIT","ACT_FALLING_DEATH_EXIT","ACT_SPECIAL_DEATH_EXIT","ACT_UNUSED_DEATH_EXIT",})do
local value=_G[name]if type(value)=="number"then dG[value]=true end
end
G.EXIT_ACTIONS=dG
G.landFlights=0
G.landFlightRefusals=0
G.landFlightWhy=nil
G.landFlightSeen=0
local function bq(m)if m==nil then return false end
local qF=m.action
if type(qF)~="number"then return false end
return dG[qF]==true
end
G.land_is_exit_flight=bq
do
local mQ,mR=64.0,1.1
function G.exit_lift(xs)if type(xs)~="number"or xs<=0 or xs==1.0 then return 1.0 end
local sg=U(xs)if xs>1.0 then sg=sg*mR end
return sg
end
local function a7(why)G.landFlightRefusals=(G.landFlightRefusals or 0)+1
G.landFlightWhy=why
return false
end
function G.exit_frame(m,l_)if l_~=nil and l_~=STEP_TYPE_AIR then return false end
if not uu(m)then return false end
G.landFlightSeen=(G.landFlightSeen or 0)+1
if not bq(m)then return false end
if(G.landShaped or 0)<=0 then
return a7("the level being entered is not shaped")end
local size=T
if size==nil then return a7("no size carved for this level")end
local JC,JD=N(size.x),N(size.z)
local Dz=N(size.y)if JC==1.0 and JD==1.0 and Dz==1.0 then
return a7("the course is unchanged")end
local eT=m.vel
if eT==nil or type(eT.x)~="number"or type(eT.z)~="number"or type(eT.y)~="number"then
return a7("the velocity could not be read")end
local xt=G.exit_lift(Dz)if eT.y==mQ and xt~=1.0 then eT.y=eT.y*xt end
local xu=U(Dz)if eT.x==0.0 and eT.z==0.0 then
return a7("the launch has no horizontal speed")end
eT.x,eT.z=eT.x*JC/xu,eT.z*JD/xu
G.landFlights=(G.landFlights or 0)+1
return true
end
end
do
local cp=300.0
local gm=80.0
G.landDoorCleared=0
function G.door_clearance(Sp,Sq)
local DA=P(1.0,N(Sp or 1),N(Sq or 1))return gm*DA+cp-gm
end
local function oY(at,xv,yaw,DB,TG,DC)if at==nil or xv==nil or type(yaw)~="number"then return false end
local AO=yaw*math.pi/32768
local dx,dz=math.sin(AO),math.cos(AO)
local DD,DE=dx*DB,dz*DC
local t7=U(DD*DD+DE*DE)if t7<=0 then return false end
local need=G.door_clearance(DB,DC)if cp*t7>=need then return false end
local zT=(xv.x-cp*dx)*DB
local zU=(xv.z-cp*dz)*DC
local x=dF(zT+DD/t7*need)
local z=dF(zU+DE/t7*need)if find_floor~=nil then
local _,floor=find_floor(x,at.y,z)if floor==nil then return false end
end
if not G.same_room(at.x,at.y,at.z,x,at.y,z)then return false end
at.x,at.z=x,z
return true
end
G.door_clear=oY
end
do
G.DOOR_SPAWN_LIMIT=60
G.doorSpawnsReleased=0
local cW=0
function G.room_at(x,y,z)if type(find_floor)~="function"then return nil end
local _,floor=find_floor(x,y+100,z)if floor==nil then return nil end
return floor.room
end
function G.same_room(Sr,Ss,St,Su,by,Sv)
local a=G.room_at(Sr,Ss,St)if a==nil or a==0 then return true end
return G.room_at(Su,by,Sv)==a
end
function G.door_draws_at(xw,x,y,z)if xw==nil then return true end
local room=G.room_at(x,y,z)if room==nil or room==0 then return true end
for _,field in ipairs({"oDoorUnkF8","oDoorUnkFC","oDoorUnk100"})do
if xw[field]==room then return true end
end
return false
end
function G.door_spawn_watch(m)if m==nil or m.playerIndex~=0 then return false end
if ACT_WARP_DOOR_SPAWN==nil or m.action~=ACT_WARP_DOOR_SPAWN or m.actionState~=1 then
cW=0
return false
end
cW=cW+1
if cW<=G.DOOR_SPAWN_LIMIT then return false end
cW=0
set_mario_action(m,ACT_IDLE,0)G.doorSpawnsReleased=G.doorSpawnsReleased+1
return true
end
end
do
G.DOOR_SPARE=183
G.DOOR_ARRIVAL_FRAMES=30
G.doorArrivalsCleared=0
local bo=0
function G.arm_door_arrival()bo=G.DOOR_ARRIVAL_FRAMES
end
function G.door_arrival_need(m,xx)if m==nil or m.marioObj==nil or xx==nil then return nil end
local zV=tonumber(xx.hitboxRadius)or 80
local mine=tonumber(m.marioObj.hitboxRadius)or 37
return zV+mine+G.DOOR_SPARE
end
function G.door_arrival_clear(m)if m==nil or m.playerIndex~=0 or m.pos==nil or m.marioObj==nil then
return false
end
if ACT_WARP_DOOR_SPAWN==nil or m.action~=ACT_WARP_DOOR_SPAWN then return false end
if id_bhvDoorWarp==nil then return false end
local gn=OF.util.optional("obj_get_nearest_object_with_behavior_id",nil,m.marioObj,id_bhvDoorWarp)if gn==nil or type(gn.oPosX)~="number"then return false end
local need=G.door_arrival_need(m,gn)if need==nil then return false end
local dx,dz=m.pos.x-gn.oPosX,m.pos.z-gn.oPosZ
local oZ=U(dx*dx+dz*dz)if oZ>=need then return false end
local DF,DG
if oZ>1 then
DF,DG=dx/oZ,dz/oZ
else
local sh=m.spawnInfo
local yaw=(sh~=nil and sh.startAngle~=nil and sh.startAngle.y)or(m.faceAngle~=nil and m.faceAngle.y)or 0
local AP=yaw*math.pi/32768
DF,DG=math.sin(AP),math.cos(AP)end
local x,z=gn.oPosX+DF*need,gn.oPosZ+DG*need
local ground=OF.util.optional("find_floor_height",nil,x,m.pos.y+100,z)if type(ground)~="number"then return false end
local xy=-11000
if OF.is_object(gLevelValues)and type(gLevelValues.floorLowerLimit)=="number"then
xy=gLevelValues.floorLowerLimit
end
if ground<=xy or N(ground-m.pos.y)>150 then return false end
if not G.door_draws_at(gn,x,ground,z)then return false end
if not OF.util.place_player(0,x,ground,z)then return false end
G.doorArrivalsCleared=G.doorArrivalsCleared+1
return true
end
function G.door_arrival_frame(m)if bo<=0 then return false end
if m==nil or m.playerIndex~=0 then return false end
bo=bo-1
if ACT_WARP_DOOR_SPAWN==nil or m.action~=ACT_WARP_DOOR_SPAWN then
bo=0
return false
end
local moved=G.door_arrival_clear(m)if moved then bo=0 end
return moved
end
end
do
G.DOOR_PASS_END=300
G.STAR_PASS_END=150
G.doorPassHeld=0
local aR=nil
local function hA(l0)return l0~=nil and(l0==ACT_PULLING_DOOR or l0==ACT_PUSHING_DOOR)end
function G.inside_door_trigger(m,l1)if m==nil or m.pos==nil or l1==nil or type(l1.oPosX)~="number"then return false end
local zW=(tonumber(l1.hitboxRadius)or 80)+(m.marioObj~=nil and tonumber(m.marioObj.hitboxRadius)or 37)
local dx,dz=m.pos.x-l1.oPosX,m.pos.z-l1.oPosZ
return U(dx*dx+dz*dz)<zW
end
function G.door_pass_frame(m)if m==nil or m.playerIndex~=0 then return end
if hA(m.action)then
aR=m.usedObj
return
end
if aR~=nil then
local DH=(tonumber(aR.activeFlags)or 1)==0
if DH or not G.inside_door_trigger(m,aR)then aR=nil end
end
end
function G.door_pass_allow(m,xB,l2)if m==nil or m.playerIndex~=0 or xB==nil then return nil end
if l2~=INTERACT_DOOR or aR==nil or xB~=aR then return nil end
if not G.inside_door_trigger(m,xB)then
aR=nil
return nil
end
G.doorPassHeld=G.doorPassHeld+1
return false
end
function G.forget_door_pass()aR=nil
end
end
do
local si=SAVE_FLAG_UNLOCKED_PSS_DOOR or(1<<10)
local uS=SAVE_FLAG_UNLOCKED_WF_DOOR or(1<<11)
local sj=SAVE_FLAG_UNLOCKED_CCM_DOOR or(1<<12)
local sk=SAVE_FLAG_UNLOCKED_JRB_DOOR or(1<<13)G.doorFlagsMended=0
local b6=nil
function G.door_flag_at(stars,x,y)if stars==1 then return y>500.0 and si or uS end
if stars==3 then return x<0.0 and sj or sk end
return nil
end
function G.door_flags(gp)if gp==nil or type(gp.oPosX)~="number"or type(gp.oPosY)~="number"then return nil end
local stars=math.floor((tonumber(gp.oBehParams)or 0)/0x1000000)%0x100
if stars~=1 and stars~=3 then return nil end
local size=T
local DI=size~=nil and tonumber(size.x)or 1.0
local DJ=size~=nil and tonumber(size.y)or 1.0
if(G.landShaped or 0)<=0 or DI==0 or DJ==0 then DI,DJ=1.0,1.0 end
local read=G.door_flag_at(stars,gp.oPosX,gp.oPosY)
local zX=G.door_flag_at(stars,gp.oPosX/DI,gp.oPosY/DJ)return read,zX,stars
end
local function l3(m,sm)
local dx,dz=sm.oPosX-m.pos.x,sm.oPosZ-m.pos.z
local turn=((sm.oMoveAngleYaw or 0)-atan2s(dz,dx))%0x10000
if turn>=0x8000 then turn=turn-0x10000 end
return(turn>=-0x4000 and turn<=0x4000)and 1 or 2
end
function G.door_flag_allow(m,m9,l4)if m==nil or m.playerIndex~=0 or m9==nil or l4~=INTERACT_DOOR then return nil end
if m.action~=ACT_WALKING and m.action~=ACT_DECELERATING then return nil end
local read,o_,stars=G.door_flags(m9)if read==nil or read==o_ then return nil end
local have=OF.util.optional("save_file_get_total_star_count",0,(gCurrSaveFileNum or 1)-1,(COURSE_MIN or 1)-1,(COURSE_MAX or 25)-1)or 0
if have<stars then return nil end
local flags=OF.util.optional("save_file_get_flags",0)or 0
local arg=l3(m,m9)m.interactObj,m.usedObj=m9,m9
if flags&o_~=0 then
set_mario_action(m,arg==1 and ACT_PULLING_DOOR or ACT_PUSHING_DOOR,arg)else
b6={door=m9,truth=o_,read=read,had=flags&read~=0}set_mario_action(m,ACT_UNLOCKING_STAR_DOOR,arg)end
G.doorFlagsMended=G.doorFlagsMended+1
return false
end
function G.door_flag_frame(m)if b6==nil or m==nil or m.playerIndex~=0 then return end
if m.action==ACT_UNLOCKING_STAR_DOOR then return end
OF.util.optional("save_file_set_flags",nil,b6.truth)if not b6.had then OF.util.optional("save_file_clear_flags",nil,b6.read)end
b6=nil
end
end
local function gT(Sw,Sx,Sy)
local me=gMarioStates~=nil and gMarioStates[0]or nil
local xC=me~=nil and me.spawnInfo or nil
local at=xC~=nil and xC.startPos or nil
if at==nil then return true end
local JE,JF,JG=at.x,at.y,at.z
if type(JE)~="number"or type(JF)~="number"or type(JG)~="number"then return true end
if bq(me)then
G.landFlightArrivals=(G.landFlightArrivals or 0)+1
return true
end
if find_floor==nil then return true end
local _,floor=find_floor(JE*Sw,JF*Sx,JG*Sy)return floor~=nil
end
function G.land_arrived()return cN
end
local qG=WARP_TYPE_SAME_AREA or 3
G.landArrivalsKept=0
function G.land_arrive(l5)if(G.landShaped or 0)<=0 then return 0 end
local size=T
if size==nil then return 0 end
local zY,zZ,z2=size.x,size.y,size.z
if zY==1.0 and zZ==1.0 and z2==1.0 then return 0 end
local l6=(type(l5)=="number"and l5==qG)if l6 then
G.landArrivalsKept=(G.landArrivalsKept or 0)+1
end
local where=aK()
local jp=0
if(not l6)and((not cN)or where~=bZ)then
cN=true
bZ=where
if not gT(zY,zZ,z2)then
G.landNoFloor=(G.landNoFloor or 0)+1
return 0
end
local t8=gMarioStates~=nil and gMarioStates[0]or nil
local hB=t8~=nil and t8.spawnInfo or nil
local xD=nil
if hB~=nil and hB.startPos~=nil then
xD={x=hB.startPos.x,y=hB.startPos.y,z=hB.startPos.z}end
for i=0,(MAX_PLAYERS or 1)-1 do
local m=gMarioStates~=nil and gMarioStates[i]or nil
if mP(m,zY,zZ,z2)then jp=jp+1 end
end
if t8~=nil and ACT_WARP_DOOR_SPAWN~=nil and t8.action==ACT_WARP_DOOR_SPAWN
and xD~=nil and hB.startAngle~=nil then
local yaw=hB.startAngle.y
local fixed=nil
for i=0,(MAX_PLAYERS or 1)-1 do
local m=gMarioStates~=nil and gMarioStates[i]or nil
local l7=m~=nil and m.spawnInfo or nil
if l7~=nil and l7.startPos~=nil then
if i==0 then
if G.door_clear(l7.startPos,xD,yaw,zY,zZ,z2)then
fixed={x=l7.startPos.x,z=l7.startPos.z}G.landDoorCleared=(G.landDoorCleared or 0)+1
end
elseif fixed~=nil then
l7.startPos.x,l7.startPos.z=fixed.x,fixed.z
end
end
end
end
local me=gMarioStates~=nil and gMarioStates[0]or nil
local xE=me~=nil and me.spawnInfo or nil
local at=xE~=nil and xE.startPos or nil
if at~=nil then
OF.util.place_player(0,at.x,at.y,at.z)end
end
if eS(gMarioStates~=nil and gMarioStates[0]or nil)then
G.landStood=(G.landStood or 0)+1
end
return jp
end
local function fI(under)if gLevelValues==nil then return false end
local bottom=gLevelValues.floorLowerLimit
if type(bottom)~="number"then return false end
return under==bottom
end
do
local l8=0
function G.land_water_diamond(object)if object==nil or object.oAction~=l8 then return false end
if(G.landShaped or 0)<=0 then return false end
local size=T
local z3=size~=nil and size.y or nil
if type(z3)~="number"or z3==0 or z3==1.0 then return false end
local y=tonumber(object.oPosY)if y==nil then return false end
local cG=y/z3
if cG>=0 then cG=R(cG)else cG=-R(-cG)end
object.oWaterLevelTriggerTargetWaterLevel=cG
return true
end
if id_bhvWaterLevelDiamond~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvWaterLevelDiamond,OBJ_LIST_SURFACE,false,nil,G.land_water_diamond)end
end
local jq=false
local function o0(x,z)if jq then return nil end
if(G.landShaped or 0)<=0 then return nil end
local size=T
if size==nil then return nil end
local DK,DL,DM=size.x,size.y,size.z
if DK==1.0 and DL==1.0 and DM==1.0 then return nil end
if DK==0 or DL==0 or DM==0 then return nil end
local AQ=OF.util.binding("find_water_level")if AQ==nil then return nil end
jq=true
local under=AQ(x/DK,z/DM)jq=false
if type(under)~="number"then return nil end
if fI(under)then return under end
return under*DL
end
G.land_water=o0
do
local o1=false
local function sn(x,z)if o1 then return nil end
if(G.landShaped or 0)<=0 then return nil end
local size=T
if size==nil then return nil end
local DN,DO,DP=size.x,size.y,size.z
if DN==1.0 and DO==1.0 and DP==1.0 then return nil end
if DN==0 or DO==0 or DP==0 then return nil end
local AR=OF.util.binding("find_poison_gas_level")if AR==nil then return nil end
o1=true
local under=AR(x/DN,z/DP)o1=false
if type(under)~="number"then return nil end
if fI(under)then return under end
return under*DO
end
G.land_gas=sn
end
function G.land_height(y)if type(y)~="number"then return y end
local scaled,_,Sz=G.picture_scaled()if not scaled then return y end
return y*Sz
end
function G.land_point(x,y,z)
local scaled,SB,SC,SD=G.picture_scaled()if not scaled then return x,y,z end
if type(x)=="number"then x=x*SB end
if type(y)=="number"then y=y*SC end
if type(z)=="number"then z=z*SD end
return x,y,z
end
function G.land_spot(jr)if type(jr)~="table"then return jr end
local x,y,z=G.land_point(jr.x,jr.y,jr.z)
local out={}for key,value in pairs(jr)do out[key]=value end
out.x,out.y,out.z=x,y,z
return out
end
local bi=nil
local he=false
local aV={}
local function cq()if bi~=nil then return true end
if gLevelValues==nil then return false end
bi={}
local names={lower="floorLowerLimit",misc="floorLowerLimitMisc",shadow="floorLowerLimitShadow",ceiling="cellHeightLimit",}for key,field in pairs(names)do
local value=nil
if OF.util.asks(OF.rules,"land_limit_base")then
value=OF.rules.land_limit_base(field)end
if type(value)~="number"then value=gLevelValues[field]end
if type(value)=="number"then
bi[key]={field=field,base=value,sentinel=(field=="cellHeightLimit")}end
end
aV={}for key in pairs(bi)do aV[#aV+1]=key end
table.sort(aV)return true
end
function G.apply_limits()if not OF.util.asks(OF.rules,"set_land_limit")then return false end
if not cq()then return false end
local z4=1.0
local size=T
if(G.landShaped or 0)>0 and size~=nil then
z4=size.y
end
if z4==0 then z4=1.0 end
local gM=z4
if gM<0 then gM=-gM end
if gM==1.0 and not he then return false end
for index=1,#aV do
local fs=bi[aV[index]]
local moved=fs.base*gM
if fs.sentinel and moved<fs.base then moved=fs.base end
if(not fs.sentinel)and fs.base<0 and moved>fs.base then
moved=fs.base
end
OF.rules.set_land_limit(fs.field,hi(ai(moved)))end
he=(gM~=1.0)return true
end
function G.land_limits_base()cq()
local out={}if bi~=nil then
for key,DQ in pairs(bi)do out[key]=DQ.base end
end
return out
end
local ft={"BalconyBooStarPos","BigBullyStarPos","BigBullyTrioStarPos","BigPiranhasStarPos","CcmSlideStarPos","ChillBullyStarPos","EyerockStarPos","GhostHuntBooStarPos","JetstreamRingStarPos","KingBobombStarPos","KingWhompStarPos","KleptoStarPos","KoopaBobStarPos","KoopaThiStarPos","MantaRayStarPos","MerryGoRoundStarPos","MrIStarPos","PssSlideStarPos","RacingPenguinStarPos","SnowmanHeadStarPos","TreasureChestStarPos","TreasureJrbStarPos","TuxieMotherStarPos","UkikiCageStarPos","UnagiStarPos","WigglerStarPos",}G.STAR_HOMES=ft
local b7=nil
local hf=false
local fJ=nil
local function cs()if b7~=nil then return true end
if gLevelValues==nil then return false end
local all=gLevelValues.starPositions
if all==nil then return false end
b7={}for _,field in ipairs(ft)do
local hC=all[field]if hC~=nil and type(hC.x)=="number"and type(hC.y)=="number"and type(hC.z)=="number"then
b7[field]={x=hC.x,y=hC.y,z=hC.z}end
end
return true
end
function G.apply_stars()if not OF.util.asks(OF.rules,"set_star_home")then return false end
if not cs()then return false end
local xF,xG,xH=1.0,1.0,1.0
local size=T
if(G.landShaped or 0)>0 and size~=nil then
xF,xG,xH=size.x,size.y,size.z
end
local t9=(xF==1.0 and xG==1.0 and xH==1.0)if t9 and not hf then return false end
local at=fJ
if at~=nil and at.x==xF and at.y==xG and at.z==xH then return false end
local wrote=0
for _,field in ipairs(ft)do
local base=b7[field]if base~=nil then
if OF.rules.set_star_home(field,base.x*xF,base.y*xG,base.z*xH)then
wrote=wrote+1
end
end
end
hf=not t9
if wrote>0 then fJ={x=xF,y=xG,z=xH}end
return wrote>0
end
function G.land_star_base(field)cs()if b7==nil then return nil end
local base=b7[field]if base==nil then return nil end
return base.x,base.y,base.z
end
do
local d7=nil
local hg=false
local function ct()if d7~=nil then return true end
if gBehaviorValues==nil then return false end
local base=nil
if OF.util.asks(OF.rules,"bully_death_base")then
base=OF.rules.bully_death_base()end
if type(base)~="number"then base=gBehaviorValues.ChillBullyDeathPosY end
if type(base)~="number"then return false end
d7=base
return true
end
function G.apply_bully()if not OF.util.asks(OF.rules,"set_bully_death")then return false end
if not ct()then return false end
local uT=1.0
local size=T
if(G.landShaped or 0)>0 and size~=nil then
uT=size.y
end
if uT==0 then uT=1.0 end
if uT==1.0 and not hg then return false end
local wrote=OF.rules.set_bully_death(d7*uT)hg=(uT~=1.0)return wrote
end
function G.land_bully_base()ct()return d7
end
end
local gq={}G.landWarpsRefused=0
local function aW(value)return value>=-ax and value<=ax
end
G.seamRest=G.seamRest or{}
function G.seam_key(level,id,sp)return tostring(level)..":"..tostring(id)..":"..tostring(sp)end
function G.forget_seams()G.seamRest={}end
function G.carry_seam(sq,id)
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return false end
if(G.landShaped or 0)<=0 then return false end
local rest=G.seamRest[G.seam_key(me.currLevelNum,id,sq)]if rest==nil then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return false end
m.pos.x,m.pos.y,m.pos.z=m.pos.x+rest.x,m.pos.y+rest.y,m.pos.z+rest.z
if m.nonInstantWarpPos~=nil then
m.nonInstantWarpPos.x=m.pos.x
m.nonInstantWarpPos.y=m.pos.y
m.nonInstantWarpPos.z=m.pos.z
end
local o=m.marioObj
if o~=nil then o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y,m.pos.z end
OF.util.optional("warp_camera",nil,rest.x,rest.y,rest.z)G.seamsCarried=(G.seamsCarried or 0)+1
return true
end
if HOOK_ON_INSTANT_WARP~=nil then
hook_event(HOOK_ON_INSTANT_WARP,function(area,id)G.carry_seam(area,id)end,{group="FREE"})end
function G.apply_warps()if get_instant_warp==nil then return 0 end
local where=aK()if where==nil then return 0 end
local DR,DS,DT=1.0,1.0,1.0
local size=T
if(G.landShaped or 0)>0 and size~=nil then
DR,DS,DT=size.x,size.y,size.z
end
local ua=(DR==1.0 and DS==1.0 and DT==1.0)
local wrote=0
for index=0,3 do
pcall(function()
local seam=get_instant_warp(index)if seam==nil then return end
local id=seam.id
if type(id)~="number"or id==0 then return end
local at=seam.displacement
if at==nil then return end
if type(at.x)~="number"or type(at.y)~="number"or type(at.z)~="number"then return end
local key=where..":"..tostring(index)
local a8=gq[key]if a8~=nil and(a8.id~=id or a8.area~=seam.area)then
a8=nil
end
if a8==nil then
a8={x=at.x,y=at.y,z=at.z,away=false,id=id,area=seam.area}gq[key]=a8
end
local js=G.seam_key(where:match("^([^:]*)"),id,seam.area)if ua and not a8.away then
G.seamRest[js]=nil
return
end
local DU=ai(a8.x*DR)
local DV=ai(a8.y*DS)
local DW=ai(a8.z*DT)if not(aW(DU)and aW(DV)and aW(DW))then
G.landWarpsRefused=(G.landWarpsRefused or 0)+1
if a8.away then
at.x,at.y,at.z=a8.x,a8.y,a8.z
a8.away=false
end
G.seamRest[js]={x=DU-a8.x,y=DV-a8.y,z=DW-a8.z}return
end
G.seamRest[js]=nil
at.x,at.y,at.z=DU,DV,DW
a8.away=not ua
wrote=wrote+1
end)end
return wrote
end
function G.land_warp_base(where,index)
local o2=gq[tostring(where)..":"..tostring(index)]if o2==nil then return nil end
return o2.x,o2.y,o2.z
end
do
local iL={}G.landWhirlRefused=0
G.landWhirls=0
function G.apply_whirlpools()
local where=aK()if where==nil then return 0 end
local me=gMarioStates~=nil and gMarioStates[0]or nil
if me==nil then return 0 end
local area=me.area
if area==nil then return 0 end
local ub=area.whirlpools
if ub==nil then return 0 end
local DY,DZ,D_=1.0,1.0,1.0
local size=T
if(G.landShaped or 0)>0 and size~=nil then
DY,DZ,D_=size.x,size.y,size.z
end
local uc=(DY==1.0 and DZ==1.0 and D_==1.0)
local wrote=0
for index=1,2 do
pcall(function()
local o3=ub[index]if o3==nil then return end
local at=o3.pos
if at==nil then return end
if type(at.x)~="number"or type(at.y)~="number"or type(at.z)~="number"then return end
local key=where..":"..tostring(index)
local bU=iL[key]if bU~=nil and bU.strength~=o3.strength then bU=nil end
if bU==nil then
bU={x=at.x,y=at.y,z=at.z,away=false,strength=o3.strength}iL[key]=bU
end
if uc and not bU.away then return end
local JH=ai(bU.x*DY)
local JI=ai(bU.y*DZ)
local JJ=ai(bU.z*D_)if not(aW(JH)and aW(JI)and aW(JJ))then
G.landWhirlRefused=(G.landWhirlRefused or 0)+1
if bU.away then
at.x,at.y,at.z=bU.x,bU.y,bU.z
bU.away=false
end
return
end
at.x,at.y,at.z=JH,JI,JJ
bU.away=not uc
wrote=wrote+1
end)end
G.landWhirls=(G.landWhirls or 0)+wrote
return wrote
end
end
local eo=GRAPH_NODE_TYPE_CAMERA or 0x114
local aT=0x57
local cH=nil
local bj=0
local ki=4
local function dH()if not OF.util.asks(OF.modifiers,"camera_node")then return nil end
return OF.modifiers.camera_node()end
local function qH()
local o4=dH()if o4==nil then return false end
local was=o4.hookProcess or 0
if was==0 then
o4.hookProcess=aT
cH=o4
elseif was~=aT then
cH=nil
end
return true
end
local function mS()bj=0
if cH==nil then return end
local o5=dH()if o5~=nil and o5==cH
and(o5.hookProcess or 0)==aT then
o5.hookProcess=0
end
cH=nil
end
G.landLive={x=1.0,y=1.0,z=1.0}
function G.land_loaded()
local was=bd
if was==nil then return 1.0,1.0,1.0 end
return was.x,was.y,was.z
end
function G.land_live(z5,z6,z7,xI)
local size=T
G.landLive={x=z5,y=z6,z=z7}if size==nil then return false end
local SE,SF,SG=G.land_loaded()
local x,y,z=SE*z5,SF*z6,SG*z7
local first=size.baseShaped==nil
if first then
if z5==1.0 and z6==1.0 and z7==1.0 then return true end
size.baseShaped=G.landShaped or 0
elseif size.x==x and size.y==y and size.z==z then
return true
end
size.x,size.y,size.z=x,y,z
size.cramped=dp(y)dq=G.code()or""if z5==1.0 and z6==1.0 and z7==1.0 then
G.landShaped=size.baseShaped or 0
size.baseShaped=nil
elseif(G.landShaped or 0)<=0 then
G.landShaped=math.max(1,xI or 1)end
G.apply_limits()G.apply_stars()G.apply_bully()if type(G.apply_warps)=="function"then pcall(G.apply_warps)end
if type(G.apply_whirlpools)=="function"then pcall(G.apply_whirlpools)end
return true
end
function G.picture_scaled()if(G.landShaped or 0)<=0 then return false end
if OF.util.asks(OF.venues,"holds_camera")and OF.venues.holds_camera()then return false end
local size=T
if size==nil then return false end
local D0,D1,D3=size.x,size.y,size.z
if D0==1.0 and D1==1.0 and D3==1.0 then return false end
if D0==0 or D1==0 or D3==0 then return false end
return true,D0,D1,D3
end
local function gr(cI)if cI==nil then return false end
a2=a2 or{}
local v=a2
v[1],v[2],v[3]=cI.m00 or 0,cI.m01 or 0,cI.m02 or 0
v[4],v[5],v[6]=cI.m10 or 0,cI.m11 or 0,cI.m12 or 0
v[7],v[8],v[9]=cI.m20 or 0,cI.m21 or 0,cI.m22 or 0
v[10],v[11],v[12]=cI.m30 or 0,cI.m31 or 0,cI.m32 or 0
return true
end
function G.land_view()return a2
end
function G.land_earshot(z8,py,z9)
local v=a2
if v==nil then return nil end
if type(z8)~="number"or type(py)~="number"or type(z9)~="number"then
return nil
end
return z8*v[1]+py*v[4]+z9*v[7]+v[10],z8*v[2]+py*v[5]+z9*v[8]+v[11],z8*v[3]+py*v[6]+z9*v[9]+v[12]end
local kj=0.0001
local iM=4096
do
local bV=GRAPH_RENDER_CYLBOARD or 0x0040
local d8=(GRAPH_RENDER_BILLBOARD or 0x0004)|bV
local l9=GRAPH_EXTRA_FORCE_3D or 0x0001
local function gU(xJ)if xJ==nil then return false end
local xK=xJ.node
local flags=xK~=nil and xK.flags or nil
if type(flags)~="number"then return false end
if flags&d8==0 then return false end
local shared=xJ.sharedChild
local ud=shared~=nil and shared.extraFlags or nil
if type(ud)=="number"and ud&l9~=0 then return false end
return true
end
G.land_is_billboard=gU
function G.land_is_billboard_at(xL,shared)
local xM=xL~=nil and xL.node or nil
local flags=xM~=nil and xM.flags or nil
if type(flags)~="number"then return false,false end
if flags&d8==0 then return false,false end
local ue=shared~=nil and shared.extraFlags or nil
if type(ue)=="number"and ue&l9~=0 then return false,false end
return true,flags&bV~=0
end
local function iN(AS)if AS==nil then return false end
local xN=AS.node
local flags=xN~=nil and xN.flags or nil
if type(flags)~="number"then return false end
return flags&bV~=0
end
G.land_is_upright=iN
local function kk(object)if object==nil then return false end
return aC(object)or bt(object)end
G.land_is_sized=kk
end
function G.billboard_counter(JK,JL,JM,ep)if type(JK)~="number"or type(JL)~="number"or type(JM)~="number"then
return nil
end
if type(ep)~="table"then return nil end
local function axis(a,b,c)if type(a)~="number"or type(b)~="number"or type(c)~="number"then
return nil
end
return OF.scaler.billboard_axis(JK,JL,JM,a,b,c,kj)end
local JN=axis(ep[1],ep[4],ep[7])
local JO=axis(ep[2],ep[5],ep[8])
local JP=axis(ep[3],ep[6],ep[9])if JN==nil or JO==nil or JP==nil then return nil end
return JN,JO,JP
end
function G.billboard_landscape(JQ,D4,JR)if type(JQ)~="number"or type(D4)~="number"or type(JR)~="number"then
return nil
end
local JS,D5,JT=N(JQ),N(D4),N(JR)if JS==0 or D5==0 or JT==0 then return nil end
return 1.0/JS,1.0/D5,1.0/JT,D4/D5
end
local a5={}
local am=0
local function iO(list,SH,SI,SJ,JU,SK,SM,SN)
local iP=G.land_is_billboard_at
local sr=G.land_is_sized
local o6=G.land_inner_mark_shared
local uU,kept=G.slot_of,G.slotsKept
local object=obj_get_first(list)
local ss=0
while object~=nil and ss<1200 do
if am>=iM then return end
local jt=kept[object]or uU(object)
local xO=jt~=nil and jt.gfx or nil
local shared=xO~=nil and xO.sharedChild or nil
if shared~=nil and shared~=jt.shared then
jt.shared=shared
o6(shared)end
local j0,na=false,false
if xO~=nil then j0,na=iP(jt,shared)end
if j0 then
local size=jt.scale
if size~=nil then
local D6,D7,D8=size.x,size.y,size.z
if type(D6)=="number"and type(D7)=="number"and type(D8)=="number"then
local xP,xQ,xR=SH,SI,SJ
if JU~=nil and sr(object)then
xP,xR=JU,SM
xQ=na and SN or SK
end
local at=am*4
a5[at+1]=size
a5[at+2]=D6
a5[at+3]=D7
a5[at+4]=D8
am=am+1
size.x,size.y,size.z=D6*xP,D7*xQ,D8*xR
end
end
end
ss=ss+1
object=obj_get_next(object)end
end
function G.land_unshape()if am==0 then return 0 end
local o7=0
for index=0,am-1 do
local at=index*4
local size=a5[at+1]a5[at+1]=nil
if size~=nil then
size.x=a5[at+2]size.y=a5[at+3]size.z=a5[at+4]o7=o7+1
end
end
am=0
return o7
end
function G.land_shape()G.land_unshape()G.landInner.on=false
if a2==nil then return 0 end
local on,JV,JW,JX=G.picture_scaled()if not on then return 0 end
local Aa,D9,Ea=G.billboard_counter(JV,JW,JX,a2)if Aa==nil then return 0 end
if Aa==1.0 and D9==1.0 and Ea==1.0 then return 0 end
local JY,JZ,J_,SO=G.billboard_landscape(JV,JW,JX)
local fu=G.landInner
fu.on,fu.cx,fu.cy,fu.cz=true,Aa,D9,Ea
fu.gx,fu.gy,fu.gz=JY,JZ,J_
for _,list in ipairs(bz)do
G.walks=G.walks+1
iO(list,Aa,D9,Ea,JY,JZ,J_,SO)end
return am
end
function G.land_held()return am
end
function G.forget_held()for index=0,am-1 do
a5[index*4+1]=nil
end
am=0
end
G.landInner={on=false}G.landInnerMarked=0
do
local fv=GRAPH_NODE_TYPE_BILLBOARD or 0x01A
local ma=128
local j1=setmetatable({},{__mode="k"})
local aB={size=nil,prevSize=nil}
local function mark(first,budget)if first==nil or budget<=0 then return 0,budget end
local eU,gs=0,first
repeat
budget=budget-1
if budget<0 then return eU,0 end
if gs.type==fv then
if(gs.hookProcess or 0)==0 then gs.hookProcess=aT end
eU=eU+1
end
local more
more,budget=mark(gs.children,budget)eU=eU+more
gs=gs.next
until gs==nil or gs==first or budget<=0
return eU,budget
end
function G.land_inner_mark_shared(shared)if shared==nil or j1[shared]then return 0 end
j1[shared]=true
local qI=mark(shared,ma)G.landInnerMarked=(G.landInnerMarked or 0)+qI
return qI
end
function G.land_inner_factors(object)
local d9=G.landInner
if not d9.on or object==nil then return nil end
local st=G.slot_of(object)
local AT=st~=nil and st.gfx or nil
if AT==nil or G.land_is_billboard_at(st,AT.sharedChild)then return nil end
if G.land_was_sized(object)and d9.gx~=nil then
return d9.gx,d9.gy,d9.gz
end
return d9.cx,d9.cy,d9.cz
end
function G.land_inner_before(xS)if xS==nil or xS.type~=fv then return false end
if aB.size~=nil then return false end
local object=nil
local xT=OF.util.optional("geo_get_current_held_object",nil)if xT~=nil then object=xT.objNode end
if object==nil then object=OF.util.optional("geo_get_current_object",nil)end
local Eb,J0,J1=G.land_inner_factors(object)if Eb==nil then return false end
local o8=G.slot_of(object)
local J2=o8.gfx
local size=o8.scale
local cr=o8.prev
if cr==nil then cr=J2.prevScale;o8.prev=cr end
if size==nil then return false end
aB.size,aB.sx,aB.sy,aB.sz=size,size.x,size.y,size.z
size.x,size.y,size.z=size.x*Eb,size.y*J0,size.z*J1
if cr~=nil then
aB.prevSize,aB.px,aB.py,aB.pz=cr,cr.x,cr.y,cr.z
cr.x,cr.y,cr.z=cr.x*Eb,cr.y*J0,cr.z*J1
end
return true
end
function G.land_inner_after(xU)if xU==nil or xU.type~=fv then return false end
local size=aB.size
if size==nil then return false end
size.x,size.y,size.z=aB.sx,aB.sy,aB.sz
local o9=aB.prevSize
if o9~=nil then o9.x,o9.y,o9.z=aB.px,aB.py,aB.pz end
aB.size,aB.prevSize=nil,nil
return true
end
end
local function bw(aN,SP,SQ,SR)if aN==nil then return false end
local Ab,Ac,Ad=1.0/SP,1.0/SQ,1.0/SR
aN.m00=(aN.m00 or 0)*Ab
aN.m01=(aN.m01 or 0)*Ab
aN.m02=(aN.m02 or 0)*Ab
aN.m03=(aN.m03 or 0)*Ab
aN.m10=(aN.m10 or 0)*Ac
aN.m11=(aN.m11 or 0)*Ac
aN.m12=(aN.m12 or 0)*Ac
aN.m13=(aN.m13 or 0)*Ac
aN.m20=(aN.m20 or 0)*Ad
aN.m21=(aN.m21 or 0)*Ad
aN.m22=(aN.m22 or 0)*Ad
aN.m23=(aN.m23 or 0)*Ad
return true
end
local function bx(aO,Ae,Af,Ag)if aO==nil then return false end
aO.m00=(aO.m00 or 0)*Ae
aO.m01=(aO.m01 or 0)*Ae
aO.m02=(aO.m02 or 0)*Ae
aO.m03=(aO.m03 or 0)*Ae
aO.m10=(aO.m10 or 0)*Af
aO.m11=(aO.m11 or 0)*Af
aO.m12=(aO.m12 or 0)*Af
aO.m13=(aO.m13 or 0)*Af
aO.m20=(aO.m20 or 0)*Ag
aO.m21=(aO.m21 or 0)*Ag
aO.m22=(aO.m22 or 0)*Ag
aO.m23=(aO.m23 or 0)*Ag
return true
end
G.LAND_MOVE_TYPES={[GRAPH_NODE_TYPE_TRANSLATION_ROTATION or 0x015]=true,[GRAPH_NODE_TYPE_TRANSLATION or 0x016]=true,[GRAPH_NODE_TYPE_ROTATION or 0x017]=true,}G.LAND_OBJECT_PARENT=GRAPH_NODE_TYPE_OBJECT_PARENT or 0x029
G.LAND_MOVE_HOLDERS={[GRAPH_NODE_TYPE_START or 0x00A]=true,[GRAPH_NODE_TYPE_LEVEL_OF_DETAIL or 0x00B]=true,[GRAPH_NODE_TYPE_SWITCH_CASE or 0x10C]=true,[GRAPH_NODE_TYPE_CULLING_RADIUS or 0x02F]=true,}
function G.land_find_moves(first,iQ,budget,out)if first==nil or budget<=0 then return budget end
local hD=first
repeat
budget=budget-1
if budget<0 then return 0 end
local kind=hD.type
if G.LAND_MOVE_TYPES[kind]then
if iQ~=nil and G.LAND_MOVE_HOLDERS[iQ.type]then
local AU=false
for _,have in ipairs(out)do if have==iQ then AU=true end end
if not AU then out[#out+1]=iQ end
end
elseif kind~=G.LAND_OBJECT_PARENT then
budget=G.land_find_moves(hD.children,hD,budget,out)end
hD=hD.next
until hD==nil or hD==first or budget<=0
return budget
end
G.landMovesNode=nil
function G.land_moves(camera)if camera==nil then return 0 end
if G.landMovesNode~=nil and camera==G.landMovesNode then return 0 end
G.landMovesNode=camera
local found={}G.land_find_moves(camera.children,camera,256,found)
local iR=0
for _,xV in ipairs(found)do
if(xV.hookProcess or 0)==0 then
xV.hookProcess=aT
iR=iR+1
end
end
G.landMoves=iR
return iR
end
function G.forget_moves()G.landMovesNode=nil
G.landMoves=0
end
G.landMoveSlot=nil
function G.land_move_in(su,index)if su==nil or not G.LAND_MOVE_HOLDERS[su.type]then return false end
if(su.hookProcess or 0)~=aT then return false end
if G.landMoveSlot~=nil then return false end
local J3,J4,J5,J6=G.picture_scaled()if not J3 or gMatStack==nil or index==nil then return false end
if not bx(gMatStack[index],J4,J5,J6)then return false end
if gMatStackPrev~=nil then bx(gMatStackPrev[index],J4,J5,J6)end
G.landMoveSlot=index
return true
end
function G.land_move_out(sv)if sv==nil or(sv.hookProcess or 0)~=aT then return false end
if not G.LAND_MOVE_HOLDERS[sv.type]then return false end
local index=G.landMoveSlot
if index==nil then return false end
G.landMoveSlot=nil
local J7,J8,J9,Ka=G.picture_scaled()if not J7 or gMatStack==nil then return false end
bw(gMatStack[index],J8,J9,Ka)if gMatStackPrev~=nil then bw(gMatStackPrev[index],J8,J9,Ka)end
return true
end
local cJ=GRAPH_NODE_TYPE_SCALE or 0x01C
local cK=GRAPH_NODE_TYPE_SCALE_XYZ or 0x01D
local hE=64
local a9=nil
G.landIslands=0
local function ea(first,budget)if first==nil or budget<=0 then return nil,budget end
local gt=first
repeat
budget=budget-1
if budget<0 then return nil,0 end
local kind=gt.type
if kind==cJ or kind==cK then
return gt,budget
end
if not G.LAND_MOVE_TYPES[kind]and not((gt.hookProcess or 0)==aT and G.LAND_MOVE_HOLDERS[kind])then
local found
found,budget=ea(gt.children,budget)if found~=nil then return found,budget end
end
gt=gt.next
until gt==nil or gt==first or budget<=0
return nil,budget
end
function G.land_island_uniform(Kb,Ec,Kc)if type(Kb)~="number"or type(Ec)~="number"or type(Kc)~="number"then
return false
end
return Kb==Ec and Ec==Kc
end
function G.land_island(mb,Ed,Kd,Ke)if mb==nil then return false end
if a9~=nil and mb==a9 then return false end
local found=ea(mb.children,hE)if found==nil then return false end
local kind=found.type
if kind==cJ and not G.land_island_uniform(Ed,Kd,Ke)then
a9=mb
if(found.hookProcess or 0)==0 then
found.hookProcess=aT
end
G.landIslands=(G.landIslands or 0)+1
return true
end
if cast_graph_node==nil then return false end
local mc=cast_graph_node(found)if mc==nil then return false end
local was=mc.scale
if was==nil then return false end
a9=mb
if kind==cK then
if type(was.x)~="number"or type(was.y)~="number"or type(was.z)~="number"then
return false
end
was.x,was.y,was.z=was.x*Ed,was.y*Kd,was.z*Ke
else
if type(was)~="number"then return false end
mc.scale=was*Ed
end
G.landIslands=(G.landIslands or 0)+1
return true
end
function G.forget_island()G.forget_moves()a9=nil
G.landIslands=0
end
function G.landscape_frame(gu,aG)if gu==nil then return false end
if gu.type==cJ or gu.type==cK then
if(gu.hookProcess or 0)~=aT then return false end
local Kf,Kg,Kh,Ki=G.picture_scaled()if not Kf then return false end
if gMatStack==nil or aG==nil then return false end
local wrote=bx(gMatStack[aG],Kg,Kh,Ki)if gMatStackPrev~=nil then
bx(gMatStackPrev[aG],Kg,Kh,Ki)end
return wrote
end
if gu.type~=eo then return G.land_move_in(gu,aG)end
bj=0
G.landMoveSlot=nil
local on,Ee,Ef,Eg=G.picture_scaled()if not on then return false end
if gMatStack==nil or aG==nil then return false end
gr(gMatStack[aG])
local done=bw(gMatStack[aG],Ee,Ef,Eg)if done then bX=OF.util.optional("get_global_timer",nil)end
if gMatStackPrev~=nil then
bw(gMatStackPrev[aG],Ee,Ef,Eg)end
pcall(G.land_moves,gu)pcall(G.land_island,gu,Ee,Ef,Eg)G.land_shape()return done
end
local function eV(list,count)
local v=a2
if v==nil then return count end
local v1,SS,ST,SU,SV,SW=v[1],v[2],v[3],v[4],v[5],v[6]
local SX,SY,SZ,Kj,Kk,Kl=v[7],v[8],v[9],v[10],v[11],v[12]
local uV,kept=G.slot_of,G.slotsKept
local object=obj_get_first(list)
local sw=0
while object~=nil and sw<1200 do
local pa=kept[object]or uV(object)
local uf=pa~=nil and pa.pos or nil
local ug=pa~=nil and pa.ear or nil
if uf~=nil and ug~=nil then
local Ah,py,Ai=uf.x,uf.y,uf.z
if type(Ah)=="number"and type(py)=="number"and type(Ai)=="number"then
ug.x=Ah*v1+py*SU+Ai*SX+Kj
ug.y=Ah*SS+py*SV+Ai*SY+Kk
ug.z=Ah*ST+py*SW+Ai*SZ+Kl
count=count+1
end
end
sw=sw+1
object=obj_get_next(object)end
return count
end
function G.land_hear()if not G.picture_scaled()then return 0 end
if a2==nil then return 0 end
local count=0
for _,list in ipairs(b9)do
G.walks=G.walks+1
count=eV(list,count)end
for _,list in ipairs(es)do
G.walks=G.walks+1
count=eV(list,count)end
return count
end
function G.reach_counter(Eh,Ei,Ej)if type(Eh)~="number"or type(Ei)~="number"or type(Ej)~="number"then
return nil
end
return Eh*Eh,Ei*Ei,Ej*Ej
end
function G.land_reach()
local on,S_,S0,S1=G.picture_scaled()if not on then return 0 end
local now=OF.util.optional("get_global_timer",nil)if type(now)~="number"then return 0 end
if bX~=now then return 0 end
if cM==now then return 0 end
cM=now
local Km,S2,S3=G.reach_counter(S_,S0,S1)if Km==nil then return 0 end
local pb=0
for index=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[index]
local sx=m~=nil and m.marioBodyState or nil
local fw=sx~=nil and sx.torsoPos or nil
if fw~=nil and sx.updateTorsoTime==now then
local x,y,z=fw.x,fw.y,fw.z
if type(x)=="number"and type(y)=="number"and type(z)=="number"then
fw.x,fw.y,fw.z=x*Km,y*S2,z*S3
pb=pb+1
end
end
end
return pb
end
function G.land_reached()return cM
end
function G.land_drawn_at()return bX
end
G.READBACK_PARENTS={"id_bhvBowser","id_bhvKingBobomb","id_bhvChuckya","id_bhvEnemyLakitu",}do
local gN={}
local iS=nil
local function sy(v,S4,S5,S6)if v==nil then return false end
local x,y,z=v.x,v.y,v.z
if type(x)~="number"or type(y)~="number"or type(z)~="number"then
return false
end
v.x,v.y,v.z=x*S4,y*S5,z*S6
return true
end
local function ju(iT,child,S7,S8,S9)if iT==nil or child==nil then return false end
local Ek,py,Kn=iT.oPosX,iT.oPosY,iT.oPosZ
local Aj,El,Em=child.oPosX,child.oPosY,child.oPosZ
if type(Ek)~="number"or type(Aj)~="number"then return false end
local En,Eo,Ep=Aj*S7,El*S8,Em*S9
local xW=(Aj-Ek)^2+(El-py)^2+(Em-Kn)^2
local uW=(En-Ek)^2+(Eo-py)^2+(Ep-Kn)^2
if not(uW<xW)then return false end
child.oPosX,child.oPosY,child.oPosZ=En,Eo,Ep
local AV=child.header~=nil and child.header.gfx or nil
local at=AV~=nil and AV.pos or nil
if at~=nil and at.x==Aj and at.y==El and at.z==Em then
at.x,at.y,at.z=En,Eo,Ep
end
return true
end
local function sz(Ta,Tb,Tc)if obj_get_first_with_behavior_id==nil then return 0 end
local pc=0
for _,name in ipairs(G.READBACK_PARENTS)do
local id=_G[name]if type(id)=="number"then
local eW=obj_get_first_with_behavior_id(id)
local sA=0
while eW~=nil and sA<64 do
local ok,child=pcall(function()return eW.prevObj end)if ok and child~=nil and child~=eW
and ju(eW,child,Ta,Tb,Tc)then
pc=pc+1
end
sA=sA+1
eW=obj_get_next_with_same_behavior_id~=nil
and obj_get_next_with_same_behavior_id(eW)or nil
end
end
end
return pc
end
local function parts(Eq,Td,Te,Tf)
local list=Eq.animPartsPos
local count=MARIO_ANIM_PART_MAX
if list==nil or type(count)~="number"then return 0 end
local pd=0
local at=(OF.compat~=nil and type(OF.compat.c_index)=="function")and OF.compat.c_index or function(i)return i end
for index=1,count do
if sy(list[at(index)],Td,Te,Tf)then pd=pd+1 end
end
return pd
end
local function uX(index,m,Er,Tg,Th,Ti)
local gv=Er.heldObjLastPosition
if gv==nil or m.heldObj==nil then
gN[index]=nil
return false
end
local put=gN[index]if put~=nil and put.x==gv.x and put.y==gv.y and put.z==gv.z then
return false
end
if not sy(gv,Tg,Th,Ti)then return false end
gN[index]={x=gv.x,y=gv.y,z=gv.z}return true
end
function G.land_readback()
local on,Tj,Tk,Tl=G.picture_scaled()if not on then return 0 end
local now=OF.util.optional("get_global_timer",nil)if type(now)~="number"then return 0 end
if bX~=now then return 0 end
if iS==now then return 0 end
iS=now
local xX,Ak,Al=G.reach_counter(Tj,Tk,Tl)if xX==nil then return 0 end
local fx=G.land_reach()for index=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[index]
local jv=m~=nil and m.marioBodyState or nil
if jv~=nil then
if jv.updateHeadPosTime==now and sy(jv.headPos,xX,Ak,Al)then
fx=fx+1
end
if jv.updateTorsoTime==now then
fx=fx+parts(jv,xX,Ak,Al)if uX(index,m,jv,xX,Ak,Al)then fx=fx+1 end
end
end
end
return fx+sz(xX,Ak,Al)end
function G.land_read_at()return iS
end
function G.forget_readback()gN={}iS=nil
end
end
G.ARENA_SLACK=30
G.ARENA_ASK=30000
G.ARENA_BOWSER_JUMP_BACK=2
function G.arena_deck(x,z)if find_floor==nil or id_bhvTiltingBowserLavaPlatform==nil then return nil end
if type(x)~="number"or type(z)~="number"then return nil end
local height,floor=find_floor(x,G.ARENA_ASK,z)if floor==nil or type(height)~="number"then return nil end
local ok,object=pcall(function()return floor.object end)if not ok or object==nil then return nil end
if obj_has_behavior_id(object,id_bhvTiltingBowserLavaPlatform)==0 then return nil end
return height
end
function G.arena_floor_frame()if gNetworkPlayers[0]==nil
or gNetworkPlayers[0].currLevelNum~=LEVEL_BOWSER_2 then return 0 end
if not G.picture_scaled()then return 0 end
local iU=0
local m=gMarioStates[0]if m~=nil and m.pos~=nil then
local sB=G.arena_deck(m.pos.x,m.pos.z)if sB~=nil and m.pos.y<sB-G.ARENA_SLACK then
m.pos.y=sB
if m.vel~=nil and(m.vel.y or 0)<0 then m.vel.y=0 end
iU=iU+1
end
end
local cX=id_bhvBowser~=nil and obj_get_first_with_behavior_id(id_bhvBowser)or nil
if cX~=nil and cX.oAction~=G.ARENA_BOWSER_JUMP_BACK then
local sC=G.arena_deck(cX.oPosX,cX.oPosZ)if sC~=nil and cX.oPosY<sC-G.ARENA_SLACK then
cX.oPosY=sC
if(cX.oVelY or 0)<0 then cX.oVelY=0 end
iU=iU+1
end
end
return iU
end
function G.land_watch()if not G.picture_scaled()then
bj=0
if cH~=nil then mS()end
return false
end
bj=bj+1
if bj<=ki then return false end
bj=0
return qH()end
local function gw()G.forget_held()end
G.forget_level=gw
function G.scale_name(axis)
local _,x,y,z=G.indices(true)
local index=x
if axis=="y"then index=y elseif axis=="z"then index=z end
local step=gA(G.SCALES,index,X)return step~=nil and step.name or"unchanged"end
function G.direction_name()return OF.lang.t("down")end
function G.summary()
local Tm,Tn,To=G.scale(true)
local parts={}if Tm~=1.0 or Tn~=1.0 or To~=1.0 then
table.insert(parts,OF.lang.fill("the landscape is @ (wide / tall / deep)",G.scale_name("x").." / "..G.scale_name("y").." / "..G.scale_name("z")))end
if#parts==0 then return OF.lang.t("The world is the way it was built.")end
return table.concat(parts,"; ")end
function G.land_diag()
local lines={}
local function add(label,value)lines[#lines+1]={label=label,value=value}end
local size=T
local qJ=G.landShaped or 0
if size==nil then
add("level scaler","no level carved yet")elseif size.refused then
add("level scaler","refused here - "..tostring(size.why or"no reason recorded"))else
add("level scaler",string.format("%s / %s / %s  (wide / tall / deep)",tostring(size.x),tostring(size.y),tostring(size.z)))end
add("terrain",qJ.." triangles shaped, "..tostring(G.landDropped or 0).." flattened, "..tostring(G.landRoofs or 0).." roofs out, "..tostring(G.landClamped or 0).." corners clamped, "..tostring(G.landRefused or 0).." refused")
local xY=size~=nil and not size.refused and qJ>0
local function jw(done,word,Es)if not xY then return Es end
return done and word or("NOT "..string.upper(word))end
add("objects",jw(G.land_placed(),"carried","nothing to carry")..", "..jw(G.land_grown(),"sized","nothing to size").."   "..tostring(G.landGrown or 0).." sized, "..tostring(G.landLate or 0).." arrived late")add("the arrival",jw(G.land_arrived(),"carried","nothing to carry")..", "..tostring(G.landStood or 0).." stood on the floor, "..tostring(G.landNoFloor or 0).." refused for no floor, "..tostring(G.landArrivalsKept or 0).." already carried")
local uh=G.landFlights or 0
local qK=G.landFlightRefusals or 0
local dI=uh.." frames lengthened, "..qK.." turned down"if qK>0 then
dI=dI.."   ("..tostring(G.landFlightWhy
or"no reason recorded")..")"elseif uh==0 then
local nb=G.landFlightSeen or 0
if nb==0 then
dI=dI.."   (the pass has not been reached in this".." course)"else
dI=dI.."   (reached on "..nb.." airborne steps here, none of them a launch)"end
end
add("the flight out",dI.."   "..tostring(G.landFlightArrivals or 0).." launch arrivals")return lines
end
hook_event(HOOK_BEFORE_PHYS_STEP,function(m,sD,EK)G.exit_frame(m,sD)end,{group="FREE"})do
local function iV()
local Tp=OF.groups
if Tp==nil or type(Tp.free_here)~="function"then return true end
if Tp.free_here()then return true end
return G.round_code()~=nil
end
G.world_here=iV
G.WHIRL_REACH,G.WHIRL_REACH_DDD2,G.WHIRL_SPIRAL=2000.0,4000.0,1000.0
function G.whirl_pull(m,xZ,w)
local at=xZ.pos
local dx,dy,dz=at.x-m.pos.x,at.y-m.pos.y,at.z-m.pos.z
local jx=math.sqrt(dx*dx+dz*dz)
local d=math.sqrt(jx*jx+dy*dy)
local pe=atan2s(jx,dy)
local qL=G.WHIRL_SPIRAL*w
local turn=R(0x2000*qL/(d+qL))
local yaw=(atan2s(dz,dx)-turn+0x8000)%0x10000-0x8000
local dJ,S=0.0,xZ.strength
if S>=0 then
local Ko=G.WHIRL_REACH
local Et=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if Et~=nil and Et.currLevelNum==LEVEL_DDD and Et.currAreaIndex==2 then
Ko=G.WHIRL_REACH_DDD2
end
Ko=Ko*w
if d>=26.0 and d<Ko then dJ=S*(1.0-d/Ko)end
else
local TC=G.WHIRL_REACH*w
if d<TC then dJ=S*(1.0-d/TC)end
end
return dJ*coss(pe)*sins(yaw),dJ*sins(pe),dJ*coss(pe)*coss(yaw)end
function G.whirl_extra(m)if m==nil or m.playerIndex~=0 or m.area==nil then return nil end
if ACT_FLAG_SWIMMING==nil or((m.action or 0)&ACT_FLAG_SWIMMING)==0 then return nil end
local ok,Tq,_,Tr=G.land_size_now()if not ok then return nil end
local w=P(N(Tq),N(Tr))if w==1.0 or not(w>0.0)then return nil end
local ui=m.area.whirlpools
if ui==nil then return nil end
local Am,An,Ao,any=0.0,0.0,0.0,false
for index=1,2 do
local pf=ui[index]if pf~=nil and pf.pos~=nil then
local Ts,Tt,Tu=G.whirl_pull(m,pf,w)
local Tv,by,Tw=G.whirl_pull(m,pf,1.0)Am,An,Ao=Am+Ts-Tv,An+Tt-by,Ao+Tu-Tw
any=true
end
end
if not any or(Am==0.0 and An==0.0 and Ao==0.0)then return nil end
return Am,An,Ao
end
local eq=false
function G.whirl_step(m,sE)if eq or sE~=STEP_TYPE_WATER or type(perform_water_step)~="function"then return nil end
local Eu,Kp,Kq=G.whirl_extra(m)if Eu==nil then return nil end
local v=m.vel
local Ev,Ew,Ex=v.x+Eu,v.y+Kp,v.z+Kq
v.x,v.y,v.z=Ev,Ew,Ex
eq=true
local ok,result=pcall(perform_water_step,m)eq=false
if v.x==Ev then v.x=Ev-Eu end
if v.y==Ew then v.y=Ew-Kp end
if v.z==Ex then v.z=Ex-Kq end
if not ok or type(result)~="number"then return nil end
G.whirlSteps=(G.whirlSteps or 0)+1
return result
end
hook_event(HOOK_BEFORE_PHYS_STEP,function(m,sF)if not iV()then return nil end
return G.whirl_step(m,sF)end)end
local uY=800.0
local bQ=true
function G.camera_holds()return bQ==true
end
function G.hold_camera(on)if on==nil then on=not bQ end
bQ=(on==true)return bQ
end
function G.reset_screen()if bQ==true then return false end
G.hold_camera(true)return true
end
do
function G.camera_angle_stops()
local n=0
for _,Ey in ipairs(G.SCALES)do
if N(Ey.factor or 1.0)>1.0 then n=n+1 end
end
return n
end
local function dK()if aS()==true then
return false
end
if gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then
return false
end
return true
end
function G.camera_is_claimed()if OF.util.asks(OF.camera,"mode_live")and OF.camera.mode_live()then
return true
end
if OF.util.asks(OF.spectate,"mode_live")and OF.spectate.mode_live()then
return true
end
if OF.util.asks(OF.modifiers,"camera_is_held")and OF.modifiers.camera_is_held()then
return true
end
local AW=OF.gravcam
if AW~=nil and AW.owned then
return true
end
return false
end
local function gV(iW,x,iX,z)
local qM=0.9
if iW==nil then return iX end
local dx,dy,dz=x-iW.x,iX-iW.y,z-iW.z
if dx==0 and dy==0 and dz==0 then return iX end
local x_=OF.util.optional("collision_find_surface_on_ray",nil,iW.x,iW.y,iW.z,dx,dy,dz)if x_==nil or x_.surface==nil then return iX end
local at=x_.hitPos
if at==nil or type(at.y)~="number"then return iX end
return iW.y+(at.y-iW.y)*qM
end
local function gx(pg)if not(pg>=1.0)then pg=1.0 end
local nc=gLakituState.pos
local x0=gLakituState.focus
local Ez=nc.y-x0.y
local want=x0.y+Ez/pg
want=gV(x0,nc.x,want,nc.z)
local step=want-nc.y
if N(step)<1.0 then return false end
nc.y=nc.y+step
if gLakituState.curPos~=nil then
gLakituState.curPos.y=gLakituState.curPos.y+step
end
return true
end
function G.camera_frame()if gLakituState==nil or gLakituState.pos==nil then return false end
if gLakituState.focus==nil then return false end
if not dK()then return false end
local x1,_,EA=G.picture_scaled()if not x1 or type(EA)~="number"then return false end
local x2=N(EA)
local sG=(EA<0)if not(x2>1.0 or sG)then return false end
local kI=x2
if kI<1.0 then kI=1.0 end
if G.camera_is_claimed()then return false end
local moved=gx(kI)if not bQ then return moved end
local m=gMarioStates[0]if m==nil or m.pos==nil then return moved end
local uj=gLakituState.pos.y-m.pos.y
local most=uY*kI
local over=0
if uj>most then over=most-uj
elseif uj<-most then over=-most-uj
else return moved end
gLakituState.pos.y=gLakituState.pos.y+over
gLakituState.focus.y=gLakituState.focus.y+over
if gLakituState.curPos~=nil then
gLakituState.curPos.y=gLakituState.curPos.y+over
end
if gLakituState.curFocus~=nil then
gLakituState.curFocus.y=gLakituState.curFocus.y+over
end
return true
end
end
do
local c_={[COURSE_WF]={any=8},[COURSE_CCM]={any=-5068,[2]=-5856},[COURSE_PSS]={any=-4600},[COURSE_BITDW]={any=-3416},[COURSE_TTM]={[1]=-6000},[COURSE_RR]={any=-4790},[COURSE_BITS]={any=-5065},}
function G.camera_floor_of(course,area)
local row=c_[course]if row==nil then return nil end
local exact=row[area]if type(exact)=="number"then return exact end
return row.any
end
function G.camera_floor_courses()
local n=0
for _ in pairs(c_)do n=n+1 end
return n
end
function G.camera_floor_scaled(x3,Ap)if type(x3)~="number"or type(Ap)~="number"then return nil end
if Ap==0 then return nil end
return x3*Ap,(Ap<0)end
function G.camera_floor_needs_lever(x4,Tx)
local uk,Aq=G.camera_floor_scaled(x4,Tx)if uk==nil then return false end
if Aq then return true end
return uk<x4
end
function G.camera_floor_stops()
local n=0
for _,EB in ipairs(G.SCALES)do
local x5=EB.factor or 1.0
local AX=false
for _,row in pairs(c_)do
for _,x6 in pairs(row)do
local ul=G.camera_floor_scaled(x6,x5)if ul~=nil and ul~=x6 then AX=true end
end
end
if AX then n=n+1 end
end
return n
end
local bJ=nil
local dl=false
function G.camera_floor_release()if bJ==nil then return false end
bJ=nil
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local sH=me~=nil and me.currLevelNum or 0
local vanilla=OF.util.optional("level_is_vanilla_level",true,sH)
OF.util.optional("camera_set_use_course_specific_settings",nil,vanilla~=false and 1 or 0)return true
end
function G.camera_floor_held()return bJ~=nil
end
function G.camera_floor_owns_flag()return dl==true
end
function G.camera_flag_latch()dl=true
return true
end
function G.camera_floor_init()if not dl then return false end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local sI=me~=nil and me.currLevelNum or 0
local vanilla=OF.util.optional("level_is_vanilla_level",true,sI)
OF.util.optional("camera_set_use_course_specific_settings",nil,vanilla~=false and 1 or 0)return true
end
local function bk()G.camera_floor_release()return false
end
function G.camera_floor_frame()if aS()~=true then
return bk()end
if gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then
return bk()end
if G.camera_is_claimed()then return bk()end
if gLakituState==nil or gLakituState.pos==nil then
return bk()end
if CAMERA_MODE_NEWCAM==nil then return bk()end
if gLakituState.mode~=CAMERA_MODE_NEWCAM then return bk()end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return bk()end
local x7,_,EC=G.picture_scaled()if not x7 or type(EC)~="number"then
return bk()end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return bk()end
if OF.util.optional("level_is_vanilla_level",false,me.currLevelNum)~=true then
return bk()end
local md=G.camera_floor_of(me.currCourseNum,me.currAreaIndex)if md==nil then return bk()end
local iY,Ar=G.camera_floor_scaled(md,EC)if iY==nil then return bk()end
local um=gLakituState.pos
local where=tostring(me.currLevelNum)..":"..tostring(me.currAreaIndex)
local x8=(um.y<=md+1.0)and(m.pos.y<md)if x8 and G.camera_floor_needs_lever(md,EC)then
if bJ~=nil and bJ~=where then
G.camera_floor_release()end
if bJ~=where then
bJ=where
dl=true
OF.util.optional("camera_set_use_course_specific_settings",nil,0)end
else
G.camera_floor_release()end
local want=um.y
if Ar then
if want>iY then want=iY end
else
if want<iY then want=iY end
end
local step=want-um.y
if N(step)<1.0 then return false end
um.y=want
if gLakituState.curPos~=nil then
gLakituState.curPos.y=gLakituState.curPos.y+step
end
return true
end
end
hook_event(HOOK_UPDATE,function()G.uncull_frame()G.far_frame()G.land_watch()G.land_area_watch()G.arena_floor_frame()G.land_object_frame()G.settle_shape()G.camera_frame()G.camera_floor_frame()end,{group="FREE"})do
local eb,b8=0,false
function G.baked_surface(uZ)if uZ then return false end
if b8==false then
b8=nil
local Ty,Tz,TA=G.scale()
local u_=Ty==1.0 and Tz==1.0 and TA==1.0
if u_ and OF.util.asks(OF.venues,"level_baked")then
b8=OF.venues.level_baked(aj,G.landAreaNext or 1)end
end
if b8==nil then return false end
eb=eb+1
return eb>b8
end
function G.baked_surface_forget()eb,b8=0,false
end
end
hook_event(HOOK_ON_CLEAR_AREAS,G.baked_surface_forget,{group="FREE"})hook_event(HOOK_ON_ADD_SURFACE,function(nd,ne)if ne then return end
if OF.gravplanet~=nil and OF.gravplanet.loadingCollision then return end
if OF.util.asks(OF.terrain,"is_own")and OF.terrain.is_own(nd)then return end
if OF.scaler~=nil and OF.scaler.adding and not OF.scaler.shaping then return end
if G.baked_surface(false)then return end
G.shape_surface(nd,false)if not ne then
G.apply_limits()G.apply_stars()G.apply_bully()end
end,{group="FREE",route="static"})hook_event(HOOK_ON_FIND_WATER_LEVEL,function(x,z)return G.land_water(x,z)end,{group="FREE"})hook_event(HOOK_ON_FIND_POISON_GAS_LEVEL,function(x,z)return G.land_gas(x,z)end,{group="FREE"})hook_event(HOOK_ON_GEO_PROCESS_CHILDREN,function(ED,kl)G.landscape_frame(ED,kl)end,{group="FREE"})hook_event(HOOK_ON_GEO_PROCESS,function(ph)if ph==nil then return end
if G.land_inner_after(ph)then return end
if G.land_move_out(ph)then return end
if ph.type~=eo then return end
G.land_readback()end,{group="FREE",route={types=function()
local list={GRAPH_NODE_TYPE_BILLBOARD or 0x01A,eo}for t in pairs(G.LAND_MOVE_HOLDERS)do list[#list+1]=t end
return list
end}})hook_event(HOOK_BEFORE_GEO_PROCESS,function(EE)G.land_inner_before(EE)end,{group="FREE",route={types={GRAPH_NODE_TYPE_BILLBOARD or 0x01A}}})hook_event(HOOK_ON_HUD_RENDER,function()G.land_unshape()G.land_hear()G.land_reach()end,{group="FREE"})hook_event(HOOK_MARIO_UPDATE,function(m)if G.land_preframe~=nil then G.land_preframe(m)end
G.door_arrival_frame(m)G.door_spawn_watch(m)G.door_pass_frame(m)G.door_flag_frame(m)G.life_frame(m)end,{group="FREE",seat=OF.ALL_SEATS})hook_event(HOOK_ALLOW_INTERACT,function(m,AY,gy)if G.door_pass_allow(m,AY,gy)==false then return false end
if G.door_flag_allow(m,AY,gy)==false then return false end
end,{group="FREE"})if OF.groups~=nil and type(OF.groups.on)=="function"then
OF.groups.on("warp",function(sJ)G.land_warp_seen(sJ.toLevel,sJ.toNode,sJ.toArea)end)end
hook_event(HOOK_ON_WARP,function(sK)G.life_begin()G.land_arrive(sK)G.arm_door_arrival()G.forget_door_pass()G.credits_voices(nil)G.camera_floor_release()end,{group="FREE"})hook_event(HOOK_ON_OBJECT_LOAD,function(object)if object~=nil then G.liveBhv[object]=nil;G.liveAt[object]=nil end
G.land_watch_object(object)end,{group="FREE"})hook_event(HOOK_ON_LEVEL_INIT,function(EF,sL)gw()G.credits_voices(sL)G.forget_refusal()G.camera_floor_release()G.camera_floor_init()G.land_place()G.apply_warps()G.apply_whirlpools()G.land_stand()end,{group="FREE"})hook_event(HOOK_ON_CLEAR_AREAS,function()G.forget_land()G.forget_bars()G.forget_npc_states()G.forget_island()G.apply_limits()G.apply_stars()G.apply_bully()end,{group="FREE"})
local function qN(index,list)if#list==0 then return index end
index=index+1
if index>#list then index=1 end
return index
end
local function mT(step,list)return OF.util.clamp(math.floor(step or 1),1,#list)end
local function iZ(panel,key,name,sM,hF,index,list,apply)
local pi=OF.lang.t(name)if hF~=nil and hF~=""then
pi=pi..": "..OF.lang.t(hF)end
local built=panel.with_help(panel.gated_row(key,pi,255,255,255,function()
OF.util.report(apply(qN(index,list)))end),sM)return panel.with_slider(built,index-1,#list-1,function(step)
OF.util.report(apply(mT((step or 0)+1,list)))end)end
function G.build_page(panel)
local rows={}
local _,x,y,z=G.indices(true)table.insert(rows,panel.label_row(G.summary()))table.insert(rows,panel.header_row(OF.lang.t("Level scale")))
local jy=G.land_pending()
local mf=G.landShaped or 0
local nf=G.landClamped or 0
local ng=G.landDropped or 0
local uo=G.landRoofs or 0
local notes={}
local live=OF.scaler
if live~=nil and type(live.moving)=="function"and live.moving()then
notes[#notes+1]=OF.lang.t("The course is changing size around everybody now.")elseif live~=nil and jy and live.why~=nil then
notes[#notes+1]=OF.lang.t("This size cannot be taken while you stand in the course:")notes[#notes+1]=OF.lang.t(live.why).."."elseif jy then
notes[#notes+1]=OF.lang.t("The ground is only re-shaped as a course loads, so this lands")notes[#notes+1]=OF.lang.t("on the next level rather than on the one you are in.")else
notes[#notes+1]=OF.lang.t("This course is standing at the size below.")end
if(G.landNoFloor or 0)>0 and#notes<3 then
notes[#notes+1]=OF.lang.t("Nothing under the spawn at this size, so it was left where it was.")end
if(G.landPathed or 0)>0 and#notes<3 then
notes[#notes+1]=OF.lang.fill("@ platforms still travel the route the level built, at its own size.",tostring(G.landPathed or 0))end
if nf>0 and#notes<3 then
notes[#notes+1]=OF.lang.fill("@ far corners were too far out to hold and were cut back.",tostring(nf))end
if ng>0 and#notes<3 then
notes[#notes+1]=OF.lang.fill("@ walls had no thickness left and were taken out of it.",tostring(ng))end
if uo>0 and#notes<3 then
notes[#notes+1]=OF.lang.fill("@ ceilings had no room left under them and came out too.",tostring(uo))end
if mf>0 and#notes<3 then
notes[#notes+1]=OF.lang.fill("Ground re-shaped on the way in: @.",tostring(mf))end
if mf==0 and not jy and#notes<3 then
notes[#notes+1]=OF.lang.t("Move a slider and the course takes the size while you stand in it.")end
for _,note in ipairs(notes)do
table.insert(rows,panel.label_row("   "..note))end
do
local list,offset=G.ladder("x")
local shared=(x==y and y==z)and(x-offset)or(y-offset)if shared<1 then shared=1 end
if shared>#list then shared=#list end
local name=(x==y and y==z)and G.scale_name("x")or OF.lang.t("each its own")table.insert(rows,iZ(panel,"scaler","World size","the whole course at once - half to four times over - it grows or shrinks around everybody while you play",name,shared,list,
function(EG)return G.set_all(EG+offset)end))end
local EH={{field="x",index=x,label="Wide (x)"},{field="y",index=y,label="Tall (y)"},{field="z",index=z,label="Deep (z)"},}for _,axis in ipairs(EH)do
local list,offset=G.ladder(axis.field)
local help="four times over mirrored, through flat, to four times over - the big steps put the camera in the scenery, and a distance built into the game never scales"if offset>0 then
help="half to four times over - width and depth are never mirrored, flattened or quartered, and a tree faces you, so it takes the width across your view when these two differ"end
table.insert(rows,iZ(panel,"scaler",axis.label,help,G.scale_name(axis.field),axis.index-offset,list,
function(EI)return G.set(axis.field,EI+offset)end))end
table.insert(rows,panel.label_row("   "..OF.lang.t("The course changes shape - the picture and what you stand")))table.insert(rows,panel.label_row("   "..OF.lang.t("on, together. You, the enemies and the coins keep their")))table.insert(rows,panel.label_row("   "..OF.lang.t("size and their reach, and go where the ground goes.")))if G.is_on()then
table.insert(rows,panel.gated_row("scaler",
OF.lang.t("Put the world back"),255,140,90,function()
OF.util.report(G.clear())end))end
table.insert(rows,panel.back_row())return rows
end
G.RIPPLING_POOLS={{field="hmc_painting",level="LEVEL_CASTLE",area=3},{field="cotmc_painting",level="LEVEL_HMC",area=1},}G.PAINTING_IDLE,G.PAINTING_RIPPLE=0,1
G.RIPPLE_CONTINUOUS=20
function G.keep_pools_rippling()
local qO=gPaintingValues
local EJ=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if qO==nil or EJ==nil then return 0 end
local jz=0
for _,row in ipairs(G.RIPPLING_POOLS)do
local p=qO[row.field]if p~=nil and _G[row.level]==EJ.currLevelNum and row.area==EJ.currAreaIndex
and p.state==G.PAINTING_IDLE and p.rippleTrigger==G.RIPPLE_CONTINUOUS then
p.currRippleMag=p.passiveRippleMag
p.rippleDecay=p.passiveRippleDecay
p.currRippleRate=p.passiveRippleRate
p.dispersionFactor=p.passiveDispersionFactor
p.rippleTimer=0
p.state=G.PAINTING_RIPPLE
jz=jz+1
end
end
return jz
end
hook_event(HOOK_UPDATE,function()G.keep_pools_rippling()end,{group="FREE"})
function G.loaded()return true
end
