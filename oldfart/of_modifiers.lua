OF=OF or{}
OF.modifiers=OF.modifiers or{}
local modifiers=OF.modifiers
modifiers.PACKET="mods"
local nh=0
local ip=-1
local eq=ENVFX_MODE_NO_OVERRIDE or-1
do
local qS=30
local lanes,held,shown,jg={},{},{},{}
local ea=255
local painted=nil
local weather={0,255,255,255}
local gL=false
function modifiers.field_taken(key)
if gL then return end
held[key]=true
end
function modifiers.field_is_taken(key)
return held[key]==true
end
function modifiers.fade_open(key,from,frames)
if from==nil then return false end
lanes[key]={
now={from[1]or 0,from[2]or 0,from[3]or 0,from[4]or 0},
left=math.max(1,math.floor(frames or qS)),
}
return true
end
function modifiers.fade_frames(key)
local lane=lanes[key]
if lane==nil then return 0 end
return lane.left
end
function modifiers.fade_running(key)
return modifiers.fade_frames(key)>0
end
function modifiers.fade_pull(key,target)
local lane=lanes[key]
if lane==nil then return target end
local now=lane.now
for i=1,4 do
local ux=target[i]or 0
now[i]=now[i]+(ux-now[i])/lane.left
end
lane.left=lane.left-1
if lane.left<=0 then lanes[key]=nil end
return now
end
function modifiers.fade_shown(key)
return shown[key]
end
function modifiers.fade_forget(key)
shown[key]=nil
end
function modifiers.forget_fades()
lanes,held,shown,jg={},{},{},{}
ea,painted,weather=255,nil,{0,255,255,255}
end
function modifiers.paint_the_sky(g9,r,g,b)
g9=OF.util.clamp(g9 or 0,0,1)
local uy,uz,uA=r or 255,g or 255,b or 255
local tint,qT=modifiers.sky_layers()
local tP,tQ,tR=OF.venues.sky_mix(g9,uy,uz,uA,ea,tint,qT)
weather[1],weather[2],weather[3],weather[4]=g9,uy,uz,uA
if painted~=nil and painted[1]==tP and painted[2]==tQ
and painted[3]==tR then
return
end
painted={tP,tQ,tR}
OF.util.optional("set_skybox_color",nil,0,tP)
OF.util.optional("set_skybox_color",nil,1,tQ)
OF.util.optional("set_skybox_color",nil,2,tR)
end
function modifiers.sky_layers()
local tint=nil
if modifiers.level("skycolour")>0 then
tint=modifiers.setting("skycolour","tint",nil)
elseif OF.util.asks(OF.venues,"sky_tint")then
tint=OF.venues.sky_tint()
end
local ni=1
if modifiers.level("skybright")>0 then
ni=modifiers.setting("skybright","bright",1)
end
local k,night=modifiers.nightK or 0,modifiers.nightSky
if k>0 and night~=nil then
local base=tint or{255,255,255}
local out=modifiers.nightTint or{}
for c=1,3 do
out[c]=math.floor((base[c]or 255)*(255-(255-night[c])*k)/255+0.5)
end
modifiers.nightTint=out
tint=out
end
return tint,ni
end
function modifiers.sky_dim()
return ea
end
local function hY()
modifiers.paint_the_sky(weather[1],weather[2],weather[3],weather[4])
end
modifiers.repaint_sky=hY
function modifiers.clear_sky_dim()
ea,shown["night"]=255,nil
hY()
end
local function nj(key,oR)
if oR~=nil and jg[key]~=nil and jg[key]~=oR then
modifiers.fade_open(key,shown[key])
end
jg[key]=oR
end
local function jh(key,on,target,write)
if held[key]then
held[key]=nil
shown[key]=nil
return
end
if not on then
lanes[key]=nil
shown[key]=nil
return
end
local moving=modifiers.fade_running(key)
local got=modifiers.fade_pull(key,target)
local was=shown[key]
local moved=moving or was==nil
if not moved then
for i=1,4 do
if was[i]~=(got[i]or 0)then
moved=true
break
end
end
end
if was==nil then
shown[key]={got[1]or 0,got[2]or 0,got[3]or 0,got[4]or 0}
else
was[1],was[2],was[3],was[4]=
got[1]or 0,got[2]or 0,got[3]or 0,got[4]or 0
end
if moved then write(got)end
end
local function nl(got)modifiers.wear_sun({got[1],got[2],got[3]})end
local function l2(got)modifiers.set_lighting(got[1],got[2],got[3])end
local function kX(got)ea=OF.util.clamp(got[1],0,255)end
local function nm(got)
modifiers.set_fog(got[1],{got[2],got[3],got[4]})
end
local fc={0,0,0,0}
function modifiers.dress_the_world()
gL=true
local turning=modifiers.setting("sun","hours",nil)==true
or modifiers.setting("sun","shoulder",nil)==true
local dir=modifiers.sun_wanted()
local l3=dir~=nil and not turning
if l3 then fc[1],fc[2],fc[3],fc[4]=dir[1]or 0,dir[2]or 0,dir[3]or 0,0 end
jh("sun",l3,l3 and fc or nil,nl)
nj("dark",modifiers.dark_rung())
local dark=modifiers.dark_wanted()
jh("dark",dark~=nil,dark,l2)
local gM=modifiers.level("night")>0
jh("night",gM,
gM and{modifiers.setting("night","dim",255),0,0,0}
or nil,
kX)
if not gM and not modifiers.fade_running("night")then
ea=255
end
local air=modifiers.fog_wanted()
jh("fog",air~=nil,air,nm)
hY()
gL=false
end
end
local l4={
[LEVEL_BOB]=true,[LEVEL_HMC]=true,[LEVEL_JRB]=true,
[LEVEL_LLL]=true,[LEVEL_SSL]=true,[LEVEL_TTM]=true,
[LEVEL_TTC]=true,[LEVEL_PSS]=true,[LEVEL_COTMC]=true,
[LEVEL_CASTLE]=true,[LEVEL_BOWSER_1]=true,[LEVEL_BOWSER_2]=true,
}
local function hZ()
return modifiers.setting("fog","fogx",118)/100
end
local er={r=150,g=152,b=160}
local aw=255
local function jx()
if modifiers.setting("fog","fromSky",false)==true then
local sky=modifiers.air_of_the_sky()
if sky~=nil then
local dim=(modifiers.sky_dim~=nil and modifiers.sky_dim()or 255)/255
return math.floor(sky[1]*dim+0.5),math.floor(sky[2]*dim+0.5),
math.floor(sky[3]*dim+0.5)
end
end
local hue=modifiers.setting("fog","hue",nil)
if hue==nil then return er.r,er.g,er.b end
return hue[1],hue[2],hue[3]
end
function modifiers.fog_density()
local air=modifiers.setting("fog","air",nil)
if type(air)~="number"then return nil end
return OF.util.clamp(air,0,1)
end
function modifiers.fog_is_real(oS)
return l4[oS]==true
end
local FOG_THICKEST=1.40
do
modifiers.FOG_PLANES={near=5,far=32767,levelNear=100,levelFar=32767}
local function l5(d)
local tS=modifiers.FOG_PLANES
local n,f=tS.near,tS.far
local z=d*(n+f)/(f-n)-2*n*f/(f-n)
z=(z-tS.levelNear)*(tS.levelFar-n)/(tS.levelFar-tS.levelNear)+(2*n-tS.levelNear)
return z/d
end
modifiers.fog_x_at=l5
local function kY()
local ts=modifiers.FOG_PLANES
return(ts.near+ts.far)/(ts.far-ts.near)*(ts.levelFar-ts.near)/(ts.levelFar-ts.levelNear)
end
local function iq(v)
v=math.floor(v+0.5)
if v>32767 then return 32767 elseif v<-32768 then return-32768 end
return v
end
function modifiers.haze_words(start,finish,dp)
dp=dp or 1.0
local x0=l5(start)
local x1=finish==nil and kY()or l5(finish)
local tT=math.max(x1-x0,1e-6)
local mul=255/(tT*dp)
return iq(mul),iq(-x0*mul*dp)
end
end
modifiers.PAINT_FAR,modifiers.PAINT_NEAR,modifiers.PAINT_WHOLE=9000,600,4
modifiers.FOG_SPAN_DEFAULT=8192
modifiers.FOG_SPAN_LEAST=4000
modifiers.FOG_WHOLE_LEAST=3500
modifiers.FOG_START_LEAST=900
modifiers.FOG_SPANS={
{level="LEVEL_BBH",area=1,span=6758},
{level="LEVEL_BOWSER_1",area=1,span=7168},
{level="LEVEL_BOWSER_2",area=1,span=6546},
{level="LEVEL_CASTLE_COURTYARD",area=1,span=3839},
{level="LEVEL_CASTLE",area=1,span=7431},
{level="LEVEL_CASTLE",area=2,span=7642},
{level="LEVEL_COTMC",area=1,span=7505},
{level="LEVEL_DDD",area=2,span=7167},
{level="LEVEL_JRB",area=2,span=3699},
{level="LEVEL_LLL",area=2,span=2943},
{level="LEVEL_SA",area=1,span=3072},
{level="LEVEL_SL",area=2,span=3482},
{level="LEVEL_SSL",area=2,span=6758},
{level="LEVEL_SSL",area=3,span=3954},
{level="LEVEL_THI",area=3,span=2458},
{level="LEVEL_TTC",area=1,span=3301},
{level="LEVEL_VCUTM",area=1,span=6681},
{level="LEVEL_WDW",area=1,span=4608},
{level="LEVEL_WDW",area=2,span=4569},
}
function modifiers.fog_span(level,area,scale)
local sY=gNetworkPlayers[0]
if level==nil then level=sY~=nil and sY.currLevelNum or nil end
if area==nil then area=sY~=nil and sY.currAreaIndex or nil end
local qU=modifiers.FOG_SPAN_DEFAULT
for _,row in ipairs(modifiers.FOG_SPANS)do
if _G[row.level]~=nil and _G[row.level]==level and row.area==area then
qU=row.span
end
end
if scale==nil then
scale=1.0
local size=OF.util.asks(OF.warp,"loaded_size")and OF.warp.loaded_size()or nil
if size~=nil then
scale=math.max(math.abs(tonumber(size.x)or 1),math.abs(tonumber(size.z)or 1))
end
end
return math.max(qU*math.max(scale,0.01),modifiers.FOG_SPAN_LEAST)
end
function modifiers.fog_reach(fd,l6)
fd=OF.util.clamp(fd or 0,0,1)
local haze=modifiers.setting("fog","haze",nil)
if type(haze)=="number"and haze>0 then
local full=modifiers.fog_density()
or(modifiers.setting("fog","fogx",118)/100-1.0)/(FOG_THICKEST-1.0)
local share=OF.util.clamp(fd/math.max(full,0.01),0.05,1)
return haze/share,nil
end
l6=l6 or modifiers.fog_span()
local start=math.max(l6*(0.85-0.75*fd),modifiers.FOG_START_LEAST)
local finish=math.max(l6*(4.0-3.0*fd),modifiers.FOG_WHOLE_LEAST)
return start,finish
end
function modifiers.fog_at(d,start,finish)
local mul,off=modifiers.haze_words(start,finish,1.0)
local x=modifiers.fog_x_at(d)
return OF.util.clamp((x*mul+off)/255,0,1)
end
modifiers.FOG_SKY_SHARE=0.55
function modifiers.fog_planes_here()
if cast_graph_node==nil then return nil end
local me=gMarioStates~=nil and gMarioStates[0]or nil
local area=me~=nil and me.area or nil
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top==nil then return nil end
if modifiers.fogPlanesAt==top and modifiers.fogPlanes~=nil then
return modifiers.fogPlanes[1],modifiers.fogPlanes[2]
end
local kZ=GRAPH_NODE_TYPE_PERSPECTIVE or 0x103
local found=nil
local budget=400
local function walk(first)
if first==nil or found~=nil or budget<=0 then return end
local gN=first
repeat
budget=budget-1
if gN.type==kZ then
local ok,nn=pcall(cast_graph_node,gN)
if ok and nn~=nil then found=nn return end
end
walk(gN.children)
gN=gN.next
until gN==nil or gN==first or found~=nil or budget<=0
end
walk(top.children)
if found==nil then return nil end
local near,far=tonumber(found.near),tonumber(found.far)
if near==nil or far==nil or near<=0 or far<=near then return nil end
modifiers.fogPlanesAt,modifiers.fogPlanes=top,{near,far}
return near,far
end
modifiers.fogColourWanted=nil
modifiers.lightingNow=nil
function modifiers.world_dark()
local V=OF.venues
if OF.util.asks(V,"dark_baked")then
local bake=V.dark_baked()
if type(bake)=="table"then return{bake[1],bake[2],bake[3]}end
local layout=V.built~=nil and V.LAYOUTS~=nil and V.LAYOUTS[V.built]or nil
if layout~=nil and OF.util.asks(V,"lightfog_v2")and V.lightfog_v2(layout)then
return nil
end
end
local now=modifiers.lightingNow
if modifiers.owns_lighting()and now~=nil then return{now[1],now[2],now[3]}end
return nil
end
function modifiers.fog_intensity(v)
modifiers.fogIntensityNow=v
if modifiers.fogLend~=nil then return end
OF.util.optional("set_fog_intensity",nil,v)
end
function modifiers.fog_white()
if modifiers.fogLend~=nil then return end
for index=0,2 do OF.util.optional("set_fog_color",nil,index,aw)end
end
function modifiers.fog_colour_wanted(r,g,b)
if r==nil then
modifiers.fogColourWanted=nil
return nil
end
modifiers.fogColourWanted={r,g or r,b or r}
return modifiers.write_fog_colour()
end
function modifiers.write_fog_colour()
local want=modifiers.fogColourWanted
if want==nil or modifiers.fogLend~=nil then return nil end
local r,g,b=modifiers.fog_in_the_dark(want[1],want[2],want[3],modifiers.world_dark())
OF.util.optional("set_fog_color",nil,0,r)
OF.util.optional("set_fog_color",nil,1,g)
OF.util.optional("set_fog_color",nil,2,b)
return{r,g,b}
end
function modifiers.round_fogless()
local uB=OF.gamemodes
if uB==nil or type(uB.is_running)~="function"then return false end
local groups=OF.groups
if groups~=nil and type(groups.round_here)=="function"and not groups.round_here(true)then return false end
if uB.is_running()then return true end
return type(uB.is_waiting)=="function"and uB.is_waiting()==true
end
function modifiers.set_fog(b3,tint)
modifiers.field_taken("fog")
b3=OF.util.clamp(b3 or 0,0,1)
if b3>0 and modifiers.round_fogless()then b3=0 end
local uC=gNetworkPlayers[0]
local here=uC~=nil and uC.currLevelNum or nil
local real=modifiers.fog_is_real(here)
if modifiers.fog_paint~=nil and modifiers.fog_can_paint()then
if b3>0 then
local near,far=modifiers.fog_planes_here()
local vS=modifiers.FOG_PLANES
if near~=nil then
vS.levelNear,vS.levelFar=near,far
end
local start,finish=modifiers.fog_reach(b3)
modifiers.fog_words(modifiers.haze_words(start,finish,
1.0+(FOG_THICKEST-1.0)*b3))
modifiers.fog_paint(true)
real=true
else
modifiers.fog_paint(false)
end
end
if not real then
modifiers.fog_intensity(1.0)
modifiers.fog_colour_wanted(nil)
modifiers.fog_white()
modifiers.paint_the_sky(0,aw,aw,aw)
return
end
local ji,jj,jk=jx()
if tint~=nil then
ji,jj,jk=tint[1]or ji,tint[2]or jj,tint[3]or jk
end
modifiers.fog_colour_wanted(ji,jj,jk)
modifiers.fog_intensity(1.0+(FOG_THICKEST-1.0)*b3)
modifiers.paint_the_sky(b3*modifiers.FOG_SKY_SHARE,ji,jj,jk)
end
do
local dU=2
local l7=12
function modifiers.still_seconds()
local m=gMarioStates[0]
if m==nil or m.pos==nil then return 0 end
local now=OF.util.optional("get_global_timer",0)or 0
local was=modifiers.stillAt
if was==nil
or math.abs(m.pos.x-was.x)>dU
or math.abs(m.pos.y-was.y)>dU
or math.abs(m.pos.z-was.z)>dU then
modifiers.stillAt={x=m.pos.x,y=m.pos.y,z=m.pos.z,at=now}
return 0
end
if now<was.at then
modifiers.stillAt={x=m.pos.x,y=m.pos.y,z=m.pos.z,at=now}
return 0
end
return(now-was.at)/30
end
function modifiers.forget_stillness()
modifiers.stillAt=nil
end
function modifiers.fog_wanted()
if modifiers.level("fog")<=0 then return nil end
local jy
if modifiers.setting("fog","still",false)==true then
jy=OF.util.clamp(modifiers.still_seconds()/l7,0,1)
else
jy=modifiers.fog_density()or(hZ()-1.0)/(FOG_THICKEST-1.0)
end
local r,g,b=jx()
return{OF.util.clamp(jy,0,1),r,g,b}
end
end
function modifiers.fog_step(name)
local entry=modifiers.BY_KEY["fog"]
for _,step in ipairs(entry~=nil and entry.levels or{})do
if step.name==name and step.fogx~=nil then
return OF.util.clamp((step.fogx/100-1.0)/(FOG_THICKEST-1.0),
0,1)
end
end
return 1
end
local aM=false
local bB=false
function modifiers.set_lighting(r,g,b)
modifiers.field_taken("dark")
r=math.floor(OF.util.clamp(r or 127,0,255))
g=math.floor(OF.util.clamp(g or r,0,255))
b=math.floor(OF.util.clamp(b or r,0,255))
if not aM then
if OF.util.optional("le_is_enabled",false)
and modifiers.lantern_count()==0 then
if not bB then
bB=true
OF.notify.show("Another mod owns the lighting - darkness is off",
"warn",5)
end
return false
end
aM=true
end
OF.util.optional("le_set_ambient_color",nil,r,g,b)
modifiers.lightingNow={r,g,b}
modifiers.write_fog_colour()
return true
end
function modifiers.set_dark(grey)
grey=OF.util.clamp(grey or 127,0,255)
return modifiers.set_lighting(grey,grey,grey)
end
do
local qV=30
local function eb()
local out={}
local entry=modifiers.BY_KEY["dark"]
for _,step in ipairs(entry~=nil and entry.levels or{})do
if step.grey~=nil then out[#out+1]=step.grey end
end
return out
end
function modifiers.dark_rung()
if modifiers.setting("dark","closes",false)~=true then return nil end
local pL=#eb()
if pL==0 then return nil end
local lw=0
local groups=OF.groups
if OF.util.asks(OF.gamemodes,"state")
and OF.gamemodes.state()~=OF.gamemodes.OFF
and(groups==nil or type(groups.round_here)~="function"or groups.round_here(true))
and OF.util.asks(OF.gamemodes,"elapsed")then
lw=OF.gamemodes.elapsed()or 0
end
return math.min(pL,1+math.floor(lw/qV))
end
local function ha()
local qW=modifiers.dark_rung()
if qW~=nil then
local grey=eb()[qW]or 127
return{grey,grey,grey,0}
end
if modifiers.setting("dark","fromSky",false)==true then
return modifiers.dark_of_the_sky()
end
local pM=modifiers.setting("dark","light",nil)
if pM~=nil then return{pM[1],pM[2],pM[3],0}end
local grey=modifiers.setting("dark","grey",100)
return{grey,grey,grey,0}
end
function modifiers.dark_wanted()
if modifiers.level("dark")<=0 then return nil end
return modifiers.dark_over_bake(ha())
end
end
function modifiers.dark_over_bake(want)
if want==nil or not OF.util.asks(OF.venues,"dark_baked")then return want end
local bake=OF.venues.dark_baked()
if type(bake)~="table"then return want end
local A=tonumber(OF.venues.DARK_AMBIENT)or 208
local out={0,0,0,want[4]or 0}
for i=1,3 do
local c=A*(tonumber(want[i])or 127)/math.max(1,tonumber(bake[i])or 70)
out[i]=math.floor(OF.util.clamp(c,0,255)+0.5)
end
return out
end
function modifiers.clear_dark()
if not aM then return false end
aM=false
bB=false
OF.util.optional("le_set_ambient_color",nil,127,127,127)
modifiers.lightingNow=nil
modifiers.write_fog_colour()
if modifiers.lantern_count()==0 then
OF.util.optional("le_set_enabled",nil,false)
end
return true
end
function modifiers.owns_lighting()
return aM
end
function modifiers.lighting_held_by()
if modifiers.lantern_count()>0 then return"lanterns"end
if aM then return"ambient"end
local venues=OF.venues
local tU=venues~=nil and venues.lightsState or nil
if tU~=nil and type(tU.ids)=="table"and next(tU.ids)~=nil then
return"venue"
end
return nil
end
function modifiers.le_switch_back_off()
OF.util.optional("le_set_enabled",nil,false)
return true
end
function modifiers.settle_lighting(edge)
local moved=false
if edge==true and aM and modifiers.level("dark")<=0 then
moved=modifiers.clear_dark()or moved
end
if modifiers.lighting_held_by()==nil
and OF.util.optional("le_is_enabled",false)==true then
OF.util.optional("le_set_ambient_color",nil,127,127,127)
OF.util.optional("le_set_enabled",nil,false)
moved=true
end
return moved
end
function modifiers.clear_fog()
if modifiers.fog_paint~=nil then modifiers.fog_paint(false)end
modifiers.fog_colour_wanted(nil)
modifiers.fog_white()
modifiers.paint_the_sky(0,aw,aw,aw)
modifiers.fog_intensity(1.0)
end
function modifiers.lend_fog(who,tt)
if tt~=nil then
modifiers.fogLend=who or true
for i=1,3 do OF.util.optional("set_fog_color",nil,i-1,tt[i]or aw)end
OF.util.optional("set_fog_intensity",nil,1.0)
return true
end
if modifiers.fogLend==nil or(who~=nil and modifiers.fogLend~=who)then return false end
modifiers.fogLend=nil
if modifiers.write_fog_colour()==nil then modifiers.fog_white()end
OF.util.optional("set_fog_intensity",nil,modifiers.fogIntensityNow or 1.0)
return true
end
modifiers.WEATHER_LAPSE=3
modifiers.weatherPass=0
modifiers.weatherLend=nil
function modifiers.lend_weather(who,k,spec)
k=OF.util.clamp(tonumber(k)or 0,0,1)
spec=spec or{}
local L=modifiers.weatherLend
if L~=nil and L.who~=who then return false end
if L==nil then
L={who=who,rgb={}}
modifiers.weatherLend=L
end
L.k,L.at=k,modifiers.weatherPass
local now=spec.skyNow
if now~=nil then
modifiers.paint_the_sky(1,now[1]or aw,now[2]or aw,now[3]or aw)
else
local sky=spec.sky or er
modifiers.paint_the_sky((spec.skyShare or 0.6)*k,sky[1]or aw,sky[2]or aw,sky[3]or aw)
end
local light=spec.light
if light~=nil then
modifiers.set_lighting(math.floor(aw+((light[1]or aw)-aw)*k+0.5),
math.floor(aw+((light[2]or aw)-aw)*k+0.5),
math.floor(aw+((light[3]or aw)-aw)*k+0.5))
L.lit=true
end
local uD=gNetworkPlayers[0]
local fog=spec.fog
if fog~=nil and modifiers.fog_is_real(uD~=nil and uD.currLevelNum or nil)then
for i=1,3 do L.rgb[i]=math.floor(aw+((fog[i]or aw)-aw)*k+0.5)end
modifiers.lend_fog(who,L.rgb)
OF.util.optional("set_fog_intensity",nil,1.0+(spec.fogMore or 0)*k)
L.fogged=true
elseif L.fogged then
modifiers.lend_fog(who,nil)
L.fogged=false
end
if spec.stormAt~=nil and k>=spec.stormAt and not L.stormed
and OF.util.asks(OF.celebrate,"lend_storm")then
L.stormed=OF.celebrate.lend_storm(who,true)==true
end
return true
end
function modifiers.weather_lent()
local L=modifiers.weatherLend
return L~=nil and L.who or nil,L~=nil and L.k or 0
end
function modifiers.give_weather_back(who)
local L=modifiers.weatherLend
if L==nil or(who~=nil and L.who~=who)then return false end
modifiers.weatherLend=nil
modifiers.paint_the_sky(0,aw,aw,aw)
if L.lit then modifiers.clear_dark()end
if L.fogged then modifiers.lend_fog(L.who,nil)end
if L.stormed and OF.util.asks(OF.celebrate,"lend_storm")then OF.celebrate.lend_storm(L.who,false)end
modifiers.fade_forget("dark")
modifiers.fade_forget("fog")
modifiers.fade_forget("night")
return true
end
function modifiers.weather_watch()
modifiers.weatherPass=modifiers.weatherPass+1
local L=modifiers.weatherLend
if L~=nil and modifiers.weatherPass-(L.at or 0)>modifiers.WEATHER_LAPSE then
modifiers.give_weather_back(L.who)
end
end
hook_event(HOOK_UPDATE,function()modifiers.weather_watch()end,{group="FREE",lend="of_modifiers.lua"})
if OF.groups~=nil and type(OF.groups.on)=="function"then
OF.groups.on("returned",function()modifiers.give_weather_back(nil)end)
end
function modifiers.fog_painter()
local aq={}
local cJ,az=0xDB,0xE2
local f7,c3=0xD9,0xF8
local ec=0x08
local dq=0x00010000
aq.CYCLE1_MASK=0xCCC00000
aq.FOG_SHADE_A=0xC8000000
aq.mul,aq.off=3200,-2944
aq.positions={}
aq.BUDGET=4096
aq.EVERY=15
local oT={
[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,
[0x030]=true,
}
aq.held={}
aq.painted={}
aq.ownOnly=false
local jl={[0xE7]="gsDPPipeSync()",[0xE6]="gsDPLoadSync()",[0xE8]="gsDPTileSync()"}
local lx={[0x01]=true,[0x11]=true}
local oU={[0x05]=true,[0x06]=true,[0x07]=true,[0x12]=true}
local aj={
"gsSPGeometryMode(%i, %i)","gsSPFogFactor(%i, %i)","gsDPSetFogColor(%i, %i, %i, %i)"}
local function l8(cmd,op,which)
if which==1 then
gfx_set_command(cmd,aj[1],0,dq)
elseif which==2 then
gfx_set_command(cmd,aj[2],aq.mul,aq.off)
aq.positions[#aq.positions+1]=cmd
else
gfx_set_command(cmd,aj[3],255,255,255,255)
end
aq.held[#aq.held+1]={cmd,"sync",jl[op]}
end
local function h_(cmd)
local uE,vo=cmd.w0 or 0,cmd.w1 or 0
local qX=(uE&0xFF)+1
local qY=32-qX-((uE>>8)&0xFF)
if qY>18 or qY+qX<32 then return nil end
local data=vo&0xFFFFFFFF
if(data&aq.CYCLE1_MASK)==aq.FOG_SHADE_A then return nil end
return qY,qX,data
end
local function hb(cmd)
local qZ,tu,data=h_(cmd)
if qZ==nil then return end
local now=(data&~aq.CYCLE1_MASK)|aq.FOG_SHADE_A
gfx_set_command(cmd,"gsSPSetOtherMode(%i, %i, %i, %i)",
az,qZ,tu,now)
aq.held[#aq.held+1]={cmd,"mode",data,qZ,tu}
end
function aq.plan_list(jz)
local cz,ch=nil,nil
local modes={}
local have={}
for i,one in ipairs(jz)do
local op,cmd=one[2],one[1]
if op==az and h_(cmd)~=nil then
modes[#modes+1]=cmd
cz=cz or i
elseif lx[op]then
ch=ch or i
elseif op==f7 and((cmd.w1 or 0)&dq)~=0 then
have[1]=have[1]or i
elseif op==cJ and(((cmd.w0 or 0)>>16)&0xFF)==ec then
have[2]=have[2]or i
elseif op==c3 then
have[3]=have[3]or i
end
end
if cz==nil then return nil,modes,false end
local jA=ch==nil or ch>cz
local bj=#jz+1
for i=cz+1,#jz do
if oU[jz[i][2]]then bj=i break end
end
local limit={ch or bj,ch or bj,bj}
if limit[1]>bj then limit[1],limit[2]=bj,bj end
local l9,at={},1
for which=1,3 do
if have[which]==nil or have[which]>=limit[which]then
while at<limit[which]and jl[jz[at][2]]==nil do at=at+1 end
if at>=limit[which]then return nil,modes,jA end
l9[#l9+1]={at,which}
at=at+1
end
end
return l9,modes,jA
end
aq.NAME="of_fogmode_"
aq.made,aq.live={},{}
local function nq(data)
local hc=aq.made[data]
if hc~=nil then
if not aq.live[data]then
local nr=gfx_get_command(hc,1)
gfx_set_command(nr,aj[2],aq.mul,aq.off)
aq.positions[#aq.positions+1]=nr
aq.live[data]=true
end
return hc
end
if gfx_create==nil or gfx_get_command==nil then return nil end
local name=aq.NAME..string.format("%08x",data)
if gfx_get_from_name~=nil then hc=gfx_get_from_name(name)end
if hc==nil then hc=gfx_create(name,5)end
if hc==nil then return nil end
gfx_set_command(gfx_get_command(hc,0),aj[1],0,dq)
local ns=gfx_get_command(hc,1)
gfx_set_command(ns,aj[2],aq.mul,aq.off)
aq.positions[#aq.positions+1]=ns
aq.live[data]=true
gfx_set_command(gfx_get_command(hc,2),aj[3],255,255,255,255)
gfx_set_command(gfx_get_command(hc,3),"gsSPSetOtherMode(%i, %i, %i, %i)",
az,3,29,(data&~aq.CYCLE1_MASK)|aq.FOG_SHADE_A)
gfx_set_command(gfx_get_command(hc,4),"gsSPEndDisplayList()")
aq.made[data]=hc
return hc
end
aq.LAYER_MODES={[0]=0x00552230,[1]=0x00552078,[2]=0x00552D58,[3]=0x00552478,
[4]=0x00553078,[5]=0x005049D8,[6]=0x00504DD8,[7]=0x005045D8}
aq.layerOf={}
aq.prefixes={}
local function gb(fY)
local i0=aq.prefixes[fY]
local data=((aq.LAYER_MODES[fY]or aq.LAYER_MODES[1])&~aq.CYCLE1_MASK)|aq.FOG_SHADE_A
if i0==nil then
if gfx_create==nil or gfx_get_command==nil then return nil end
local name=aq.NAME.."layer"..tostring(fY)
if gfx_get_from_name~=nil then i0=gfx_get_from_name(name)end
if i0==nil then i0=gfx_create(name,5)end
if i0==nil then return nil end
gfx_set_command(gfx_get_command(i0,0),aj[1],0,dq)
gfx_set_command(gfx_get_command(i0,2),aj[3],255,255,255,255)
gfx_set_command(gfx_get_command(i0,3),"gsSPSetOtherMode(%i, %i, %i, %i)",
az,3,29,data)
gfx_set_command(gfx_get_command(i0,4),"gsSPEndDisplayList()")
aq.prefixes[fY]=i0
end
if not aq.live["layer"..tostring(fY)]then
local nt=gfx_get_command(i0,1)
gfx_set_command(nt,aj[2],aq.mul,aq.off)
aq.positions[#aq.positions+1]=nt
aq.live["layer"..tostring(fY)]=true
end
return i0
end
aq.prefix_list=gb
function aq.prefix_bare(oV,sZ)
local gO=nil
for i,one in ipairs(oV)do
if lx[one[2]]then gO=i break end
end
if gO==nil then return false end
for i=1,gO-1 do
local cmd,op=oV[i][1],oV[i][2]
if jl[op]~=nil then
local uF=gb(sZ)
if uF==nil then return false end
gfx_set_command(cmd,"gsSPDisplayList(%g)",uF)
aq.held[#aq.held+1]={cmd,"sync",jl[op]}
return true
end
end
return false
end
local function gP(cmd)
local q_,tv,data=h_(cmd)
if q_==nil or q_~=3 or tv~=29 then return false end
local uG=nq(data)
if uG==nil then return false end
gfx_set_command(cmd,"gsSPDisplayList(%g)",uG)
aq.held[#aq.held+1]={cmd,"mode",data,q_,tv}
return true
end
local function jB(cmd)
local vp,uH=cmd.w0 or 0,cmd.w1 or 0
if((vp>>16)&0xFF)~=ec then return end
local mul=(uH>>16)&0xFFFF
local off=uH&0xFFFF
if mul>=0x8000 then mul=mul-0x10000 end
if off>=0x8000 then off=off-0x10000 end
if mul==aq.mul and off==aq.off then return end
gfx_set_command(cmd,"gsSPFogFactor(%i, %i)",aq.mul,aq.off)
aq.positions[#aq.positions+1]=cmd
aq.held[#aq.held+1]={cmd,"word",mul,off}
end
local function ma(cmd)
local w1=cmd.w1 or 0
if(w1&0xFFFFFFFF)==0xFFFFFFFF then return end
gfx_set_command(cmd,aj[3],255,255,255,255)
aq.held[#aq.held+1]={cmd,"colour",(w1>>24)&0xFF,(w1>>16)&0xFF,(w1>>8)&0xFF,w1&0xFF}
end
local cA=nil
local function qo(cmd,op)cA[#cA+1]={cmd,op}end
local function oW(cmd,op)
if op==cJ then jB(cmd)end
end
function aq.paint_list(pN)
if pN==nil then return end
if aq.ownOnly then
gfx_parse(pN,oW)
return
end
cA={}
gfx_parse(pN,qo)
local mb=cA
cA=nil
for _,one in ipairs(mb)do
if one[2]==c3 then ma(one[1])
elseif one[2]==cJ then jB(one[1])end
end
local pO,modes,oX=aq.plan_list(mb)
if pO~=nil then
for _,one in ipairs(pO)do
local at=mb[one[1]]
l8(at[1],at[2],one[2])
end
for _,cmd in ipairs(modes)do hb(cmd)end
elseif oX then
for _,cmd in ipairs(modes)do
if not gP(cmd)then break end
end
elseif#modes==0 then
aq.prefix_bare(mb,aq.layerOf[pN]or 1)
end
end
aq.LISTS_PER_FRAME=48
aq.queue,aq.queued={},0
aq.seen={}
function aq.drain(most)
local done=0
while aq.queued>0 and done<most do
local uI=aq.queue[aq.queued]
aq.queue[aq.queued]=nil
aq.queued=aq.queued-1
aq.paint_list(uI)
done=done+1
end
return done
end
function aq.walk(first,budget,models)
if first==nil or budget<=0 then return budget end
local es=first
repeat
budget=budget-1
if budget<=0 then return 0 end
local kind=es.type
if models and(((es.flags or 0x100)>>8)&0xF)==0 then
kind=nil
end
if kind~=nil and oT[kind]and cast_graph_node~=nil then
local nu=cast_graph_node(es)
local q0=nu~=nil and nu.displayList or nil
if q0~=nil and not aq.seen[q0]then
aq.seen[q0]=true
aq.layerOf[q0]=((es.flags or 0x100)>>8)&0xF
aq.queued=aq.queued+1
aq.queue[aq.queued]=q0
end
end
budget=aq.walk(es.children,budget,models)
es=es.next
until es==nil or es==first or budget<=0
return budget
end
function aq.paint_models(budget)
if obj_get_first==nil or obj_get_next==nil then return budget end
local q1,dr={},0
for list=0,12 do
local object=obj_get_first(list)
while object~=nil and budget>0 do
local ly=object.header~=nil and object.header.gfx or nil
local shared=ly~=nil and ly.sharedChild or nil
if shared~=nil then
local already=false
for index=1,dr do
if q1[index]==shared then already=true break end
end
if not already then
dr=dr+1
q1[dr]=shared
budget=aq.walk(shared,budget,true)
end
end
object=obj_get_next(object)
end
end
return budget
end
function aq.can()
return gfx_parse~=nil and gfx_set_command~=nil and cast_graph_node~=nil
end
function aq.area(budget)
local me=gMarioStates~=nil and gMarioStates[0]or nil
local area=me~=nil and me.area or nil
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top~=nil and not aq.painted[top]then
aq.painted[top]=true
budget=aq.walk(top.children,budget)
end
return budget
end
function aq.restore()
for index=#aq.held,1,-1 do
local one=aq.held[index]
pcall(function()
if one[2]=="sync"then
gfx_set_command(one[1],one[3]or"gsDPPipeSync()")
elseif one[2]=="word"then
gfx_set_command(one[1],"gsSPFogFactor(%i, %i)",one[3],one[4])
elseif one[2]=="colour"then
gfx_set_command(one[1],aj[3],one[3],one[4],one[5],one[6])
else
gfx_set_command(one[1],"gsSPSetOtherMode(%i, %i, %i, %i)",
az,one[4],one[5],one[3])
end
end)
end
aq.held,aq.painted,aq.positions,aq.live={},{},{},{}
aq.queue,aq.queued,aq.seen,aq.layerOf={},0,{},{}
end
function aq.words(mul,off)
mul,off=math.floor(mul),math.floor(off)
if mul==aq.mul and off==aq.off then return false end
aq.mul,aq.off=mul,off
for _,cmd in ipairs(aq.positions)do
pcall(gfx_set_command,cmd,"gsSPFogFactor(%i, %i)",mul,off)
end
return true
end
return aq
end
function modifiers.fog_in_the_dark(r,g,b,dark)
r,g,b=r or 255,g or 255,b or 255
if type(dark)~="table"then return r,g,b end
local function one(c,d)
d=math.max(0,math.min(255,tonumber(d)or 255))
return math.floor(c*d/255+0.5)
end
return one(r,dark[1]),one(g,dark[2]or dark[1]),one(b,dark[3]or dark[1])
end
do
local eW=modifiers.fog_painter()
local wanted=false
local tick=0
local jC,k_,hd=eW.BUDGET,eW.EVERY,eW.LISTS_PER_FRAME
function modifiers.fog_can_paint()
return eW.can()
end
function modifiers.fog_paint(on,he)
if OF.util.asks(OF.stretch,"fog")then OF.stretch.fog(on==true)end
if not on then
wanted=false
if OF.util.asks(OF.venues,"fog_heads")then OF.venues.fog_heads(false)end
eW.restore()
return 0
end
wanted=true
if not modifiers.fog_can_paint()then return#eW.held end
local uJ=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
eW.ownOnly=uJ~=nil and modifiers.fog_is_real(uJ.currLevelNum)
local budget=jC
local pP=OF.util.asks(OF.venues,"fog_heads_here")and OF.venues.fog_heads_here()
if pP and not he then
OF.venues.fog_heads(true,eW.mul,eW.off)
end
if not he and not pP then budget=eW.area(budget)end
eW.drain(hd)
if not eW.ownOnly then eW.paint_models(budget)end
return#eW.held
end
function modifiers.fog_queued()
return eW.queued
end
function modifiers.fog_painted()
return#eW.held
end
function modifiers.fog_words(mul,off)
if mul==nil or off==nil then return eW.mul,eW.off end
if not eW.words(mul,off)then return eW.mul,eW.off end
mul,off=eW.mul,eW.off
if wanted and OF.util.asks(OF.venues,"fog_heads_here")and OF.venues.fog_heads_here()then
OF.venues.fog_heads(true,mul,off)
end
if OF.util.asks(OF.stretch,"fog_refresh")then OF.stretch.fog_refresh()end
return eW.mul,eW.off
end
function modifiers.fog_paint_wanted()
return wanted
end
function modifiers.fog_forget_range(vq,vr)
local function inside(cmd)
local ok,p=pcall(function()return cmd._pointer end)
return ok and type(p)=="number"and p>=vq and p<vr
end
local kept={}
for _,one in ipairs(eW.held)do
if not inside(one[1])then kept[#kept+1]=one end
end
eW.held=kept
local words={}
for _,cmd in ipairs(eW.positions)do
if not inside(cmd)then words[#words+1]=cmd end
end
eW.positions=words
for uK in pairs(eW.seen)do
if inside(uK)then eW.seen[uK]=nil end
end
end
function modifiers.fog_repaint_list(pQ)
if not wanted or pQ==nil or eW.seen[pQ]then return false end
eW.seen[pQ]=true
eW.queued=eW.queued+1
eW.queue[eW.queued]=pQ
return true
end
hook_event(HOOK_UPDATE,function()
if not wanted then return end
tick=tick+1
modifiers.fog_paint(true,tick%k_~=0)
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
if#eW.held==0 and not wanted then return end
local still=wanted
modifiers.fog_paint(false)
wanted=still
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_EXIT,function()modifiers.fog_paint(false)end,{group="FREE",lend="of_modifiers.lua"})
end
local hf=1200
local mc=3000
local i1=6000
local nv=1500
local md=9000
local k0=20
local ci={}
local function ba()
local q2=gNetworkPlayers[0]
if q2==nil then return nil end
if type(q2.currLevelNum)~="number"then return nil end
if type(q2.currAreaIndex)~="number"then return nil end
return q2.currLevelNum,q2.currAreaIndex
end
local function bC(level,area)
local rooms=ci[level]
if rooms==nil then return nil end
return rooms[area]
end
local function bh(index)
local here=get_water_level(index)
if type(here)~="number"then return false end
if gLevelValues~=nil and here==gLevelValues.floorLowerLimit then
return false
end
return true
end
local function ay()
if not bh(0)then return false end
local m=gMarioStates[0]
if m~=nil and find_poison_gas_level~=nil and gLevelValues~=nil then
modifiers.gasHushed=true
local ok,tw=pcall(find_poison_gas_level,m.pos.x,m.pos.z)
modifiers.gasHushed=false
if ok and tw~=nil and tw>gLevelValues.floorLowerLimit then
return false
end
end
return true
end
local function bb(by)
if not bh(0)then
modifiers.dry_water(by)
return
end
if not ay()then
modifiers.flood_to(nil)
return
end
if not ay()then return end
local level,area=ba()
if level==nil then return end
local record=bC(level,area)
if record==nil then
record={}
local found=false
for index=0,k0-1 do
if bh(index)then
record[index]=get_water_level(index)
found=true
end
end
if not found then return end
local rooms=ci[level]
if rooms==nil then
rooms={}
ci[level]=rooms
end
rooms[area]=record
end
local bottom=nil
if gLevelValues~=nil and type(gLevelValues.floorLowerLimit)=="number"then
bottom=gLevelValues.floorLowerLimit
end
local top=nil
if by>0 then
for _,base in pairs(record)do
if top==nil or base>top then top=base end
end
top=top+math.floor(by)
end
for index,base in pairs(record)do
local wanted=base+by
if top~=nil then wanted=(bottom or-11000)+1 end
if bottom~=nil and wanted<=bottom then wanted=bottom+1 end
set_water_level(index,wanted,false)
end
modifiers.flood_to(top)
end
local function bK()
local level,area=ba()
if level==nil then return end
local record=bC(level,area)
if record==nil then return end
for index,base in pairs(record)do
set_water_level(index,base,false)
end
ci[level][area]=nil
if next(ci[level])==nil then ci[level]=nil end
end
do
local dt="ofFlooded"
local cS=32000
local et=8
local eu=8000
local oY=20000
local flood={place=nil,base=nil,top=nil,built=nil}
modifiers.flooded=flood
local function dV()
local W=OF.warp
if not OF.util.asks(W,"land_size_now")then return 1,1,1 end
local on,tV,q3,tW=W.land_size_now()
if not on then return 1,1,1 end
tV,q3,tW=tonumber(tV)or 1,tonumber(q3)or 1,tonumber(tW)or 1
if q3<0.05 then q3=1 end
return tV,q3,tW
end
modifiers.course_size=dV
local function nx()
local limit=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
local qp=SURFACE_FLAG_DYNAMIC or 1
local vs,uL,vt=dV()
local from=math.min(32000,oY*uL)
local fe=nil
for i=0,et do
for j=0,et do
local x=(-eu+2*eu*i/et)*vs
local z=(-eu+2*eu*j/et)*vt
local mf=OF.util.optional("collision_find_floor",nil,x,from,z)
local moving=mf~=nil and type(mf.flags)=="number"and(mf.flags&qp)~=0
if mf~=nil and not moving then
local h=tonumber(OF.util.optional("find_floor_height",nil,x,from,z))
if h~=nil and h>limit+100 and(fe==nil or h<fe)then fe=h end
end
end
end
return fe~=nil and math.floor(fe/uL+0.5)or nil
end
function modifiers.dry_base()
local level,area=ba()
if level==nil then return nil end
local place=level*1000+area
if flood.place~=place or flood.base==nil then
local now=tonumber(OF.util.optional("get_global_timer",0))or 0
if flood.place==place and flood.base==nil and now-(flood.askedAt or-1000)<15 then return nil end
if OF.util.asks(OF.scaler,"moving")and OF.scaler.moving()then return flood.place==place and flood.base or nil end
flood.place,flood.base,flood.askedAt=place,nx(),now
end
return flood.base
end
function modifiers.flood_to(top)
if top~=nil then top=math.floor(top)end
flood.built=top
if top~=nil and not flood.heard and OF.util.asks(OF.scaler,"listen")then
flood.heard=OF.scaler.listen(function(s0)return modifiers.flood_rescale(s0)end)
end
if top~=nil then
local _,uM=dV()
if uM~=1 then top=math.floor(top*uM+0.5)end
end
if top==flood.top then return end
local V=OF.venues
if top==nil then
if V~=nil and OF.util.asks(V,"water_remove")then V.water_remove(dt)end
else
if V==nil or not OF.util.asks(V,"water_add")then return end
if V.water[dt]==nil then
local bottom=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
V.water_add(dt,-cS,-cS,cS,cS,top,bottom)
else
V.water_lift(dt,top)
end
end
flood.top=top
if OF.util.asks(OF.ground,"water_line")then OF.ground.water_line(top)end
end
function modifiers.flood_rescale(mg)
if mg~="ratio"and mg~="settled"and mg~="restored"then return false end
if flood.built==nil then return false end
modifiers.flood_to(flood.built)
return true
end
function modifiers.flood_drop()
flood.waiting=nil
if flood.top==nil then return end
modifiers.flood_to(nil)
end
function modifiers.dry_water(by)
if type(by)~="number"then return end
local base=modifiers.dry_base()
flood.waiting=(base==nil and by>0)and by or nil
if base==nil or by<=0 then
modifiers.flood_to(nil)
return
end
modifiers.flood_to(base+math.floor(by))
end
function modifiers.flood_wait()
local by=flood.waiting
if by==nil then return end
if modifiers.level("water")<=0 then flood.waiting=nil return end
modifiers.dry_water(by)
end
hook_event(HOOK_UPDATE,function()modifiers.flood_wait()end,{group="FREE",lend="of_modifiers.lua"})
end
do
local k1=150
local cs=8
local aR=nil
function modifiers.forget_the_chase()
aR=nil
end
function modifiers.chase_the_lowest()
if modifiers.setting("water","follows",false)~=true then
aR=nil
return
end
local base=modifiers.water_baseline()
if base==nil then return end
local ff=nil
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil
and OF.util.optional("is_player_active",0,m)~=0
and(ff==nil or m.pos.y<ff)then
ff=m.pos.y
end
end
if ff==nil then return end
local _,vu=modifiers.course_size()
local want=(ff+k1)/vu
if aR==nil then aR=base end
if want>aR+cs then
aR=aR+cs
elseif want<aR-cs then
aR=aR-cs
else
aR=want
end
bb(aR-base)
end
local k2=40
local ny=700
local ev=false
function modifiers.chase_the_tide()
if not OF.util.asks(OF.ground,"tide_height")then return end
if modifiers.setting("water","tide",false)~=true then
if ev and OF.util.is_host()then OF.ground.tide_disarm()end
ev=false
return
end
if OF.util.is_host()and not OF.ground.tide_armed()then
OF.ground.tide_arm(k2)
ev=true
end
if modifiers.water_baseline()==nil then return end
local off=OF.ground.tide_height(0,ny)
if off~=nil then bb(off)end
end
end
hook_event(HOOK_UPDATE,function()modifiers.chase_the_lowest()end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,function()modifiers.chase_the_tide()end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
modifiers.forget_the_chase()
bK()
modifiers.flood_drop()
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_EXIT,function()
bK()
modifiers.flood_drop()
end,{group="FREE",lend="of_modifiers.lua"})
modifiers.water_baselines=function(level,area)
if level==nil then level,area=ba()end
if level==nil then return nil end
local record=bC(level,area)
if record==nil then return nil end
local copy={}
for index,base in pairs(record)do copy[index]=base end
return copy
end
modifiers.water_baseline=function(level,area,region)
local here=level==nil
if level==nil then level,area=ba()end
if level==nil then return nil end
local record=bC(level,area)
if record==nil then
if here and(region or 0)==0 and not bh(0)then return modifiers.dry_base()end
return nil
end
return record[region or 0]
end
function modifiers.water_note()
if modifiers.level("water")<=0 then return nil end
if modifiers.setting("water","tide",false)==true
and OF.util.asks(OF.ground,"tide_progress")then
local at=OF.ground.tide_progress()
if at~=nil then
return OF.lang.fill("Tide: @ of the way round",
string.format("%.0f%%",at/100))
end
return OF.lang.t("Tide: waiting for the host's mark")
end
if ay()then return nil end
if modifiers.flooded~=nil and modifiers.flooded.top~=nil then return nil end
return OF.lang.t("No water in this level to move.")
end
local function hg(fZ)
if type(fZ)~="string"or fZ==""then return false end
if not OF.util.asks(OF.gamemodes,"is_running")then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
if not(OF.util.asks(OF.groups,"round_here")and OF.groups.round_here(true))then return false end
if not(OF.gamemodes.is_running()
or(OF.util.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()))then
return false
end
local mode=OF.gamemodes.current()
if mode==nil then return false end
return mode["uses"..fZ:sub(1,1):upper()..fZ:sub(2)]==true
end
modifiers.round_owns=hg
local function am()
return hg("water")
end
modifiers.water_is_the_rounds=am
function modifiers.water_to(height)
if not ay()or am()then return false end
if modifiers.setting("water","follows",false)==true
or modifiers.setting("water","tide",false)==true then
return false
end
if height==nil then
local by=modifiers.level("water")>0 and modifiers.setting("water","by",nil)or nil
if type(by)=="number"then bb(by)else bK()end
return true
end
bb(0)
local level,area=ba()
local record=level~=nil and bC(level,area)or nil
if record==nil then return false end
local bottom=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or nil
local want=math.floor(height)
if bottom~=nil and want<=bottom then want=bottom+1 end
if want>32000 then want=32000 end
for index in pairs(record)do set_water_level(index,want,false)end
return true
end
function modifiers.water_here()
return ay()
end
function modifiers.dry_note()
if modifiers.level("dry")<=0 then return nil end
if am()then
return OF.lang.t("The round owns the water - this is standing down.")
end
if ay()then return nil end
return OF.lang.t("No water in this level to walk through.")
end
local ir=2
function modifiers.swim_note()
local level=modifiers.level("swim")
if level<=0 then return nil end
if level>=ir then
return OF.lang.t("No water needed, and no way out until this is off.")
end
if ay()then return nil end
return OF.lang.t("No water in this level to swim out of - try the next stop.")
end
function modifiers.true_swim_on()
return modifiers.level("swim")>=ir
end
hook_event(HOOK_ALLOW_FORCE_WATER_ACTION,function(m,hh)
if m==nil or m.playerIndex~=0 then return end
if hh then
if modifiers.level("swim")<=0 then return end
if modifiers.true_swim_on()then return false end
local hi=m.pos.y+1.5
hi=(hi>=0)and math.floor(hi)or math.ceil(hi)
if OF.util.has_flag(m.input,INPUT_A_PRESSED)
and m.pos.y<=m.waterLevel-80
and hi>=m.waterLevel-80
and m.faceAngle.x>=0
and m.controller.stickY<-60 then
return
end
if m.waterLevel-80<=m.floorHeight then return end
return false
end
if modifiers.level("dry")<=0 then return end
if am()then return end
local q4=modifiers.setting("dry","wade",nil)
if q4~=nil and type(m.floorHeight)=="number"
and type(m.waterLevel)=="number"
and m.waterLevel-m.floorHeight>q4 then
return
end
return false
end,{group="FREE",lend="of_modifiers.lua"})
local aY=nil
local c4=nil
local function bR(nz)
if type(nz)~="number"or ACT_GROUP_MASK==nil then return nil end
return nz&ACT_GROUP_MASK
end
modifiers.action_group=bR
function modifiers.drop_the_swim()
local m=gMarioStates[0]
if m==nil or set_mario_action==nil then return false end
if bR(m.action or 0)~=ACT_GROUP_SUBMERGED then return false end
if m.waterLevel~=nil and m.pos~=nil
and m.pos.y<=m.waterLevel-80 then return false end
set_mario_action(m,ACT_FREEFALL,0)
return true
end
local function c5(m)
if m==nil or m.playerIndex~=0 then return end
aY=nil
c4=nil
if not modifiers.true_swim_on()then return end
if set_mario_action==nil then return end
aY=m.health
c4=m.hurtCounter or 0
if not OF.util.can_play(0)then return end
local group=bR(m.action or 0)
if group==nil then return end
if group==ACT_GROUP_CUTSCENE then return end
if group==ACT_GROUP_SUBMERGED then return end
if m.action==ACT_BUBBLED then return end
set_mario_action(m,ACT_WATER_IDLE,0)
end
local function du(m)
if m==nil or m.playerIndex~=0 then return end
if not modifiers.true_swim_on()then return end
if aY==nil then return end
if c4~=0 then return end
if OF.util.has_flag(m.input or 0,INPUT_IN_POISON_GAS)then return end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return end
if m.health>=aY then return end
m.health=aY
end
modifiers.true_swim_before=c5
modifiers.true_swim_after=du
hook_event(HOOK_BEFORE_MARIO_UPDATE,c5,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_MARIO_UPDATE,du,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
function modifiers.gates_note()
if modifiers.level("gates")<=0 then return nil end
return OF.lang.t("Only the courtyard Boo changes now.")
end
function modifiers.semitone_steps(field,jD,nA)
local out={}
for n=-12,12 do
if n~=0 then
local size=math.abs(n)
local name
if size==12 then
name="an octave "..(n<0 and jD or nA)
else
name=size..(size==1 and" semitone "or" semitones ")
..(n<0 and jD or nA)
end
table.insert(out,{name=name,[field]=n})
end
end
return out
end
function modifiers.semitone_index(n)
n=math.floor(tonumber(n)or 0)
if n==0 or n<-12 or n>12 then return 0 end
return n<0 and n+13 or n+12
end
modifiers.LIST={
{
key="lowgrav",id="lg",name="Everybody's gravity",
blurb="lighter than the moon, or heavier than lead",
levels={
{name="light",fall=0.72},
{name="floaty",fall=0.55},
{name="the moon",fall=0.33},
{name="a little heavy",fall=1.30},
{name="like lead",fall=1.80},
{name="a dropped anvil",fall=2.60},
{name="deep space",fall=0.17},
},
},
{
key="giant",id="gi",name="Everybody is giant",
blurb="everybody is enormous",
excludes={"tiny"},
levels={
{name="big",scale=1.8},
{name="huge",scale=2.6},
{name="absurd",scale=3.6},
{name="a kaiju",scale=5.0},
},
world=function()OF.cheats.apply_scale()end,
restore=function()OF.cheats.apply_scale()end,
},
{
key="tiny",id="ty",name="Everybody is tiny",
blurb="everybody is a thimble",
excludes={"giant"},
levels={
{name="small",scale=0.45},
{name="tiny",scale=0.28},
{name="a crumb",scale=0.15},
{name="a grain of sand",scale=0.08},
},
world=function()OF.cheats.apply_scale()end,
restore=function()OF.cheats.apply_scale()end,
},
{
key="night",id="sk",name="The sky",
blurb="somebody else's weather, everywhere",
excludes={"customsky"},
levels={
{name="haunted",sky=BACKGROUND_HAUNTED},
{name="on fire",sky=BACKGROUND_FLAMING_SKY},
{name="underwater",sky=BACKGROUND_UNDERWATER_CITY},
{name="above the clouds",sky=BACKGROUND_ABOVE_CLOUDS},
{name="desert",sky=BACKGROUND_DESERT},
{name="green",sky=BACKGROUND_GREEN_SKY},
{name="purple",sky=BACKGROUND_PURPLE_SKY},
{name="at sea",sky=BACKGROUND_OCEAN_SKY},
{name="below the clouds",sky=BACKGROUND_BELOW_CLOUDS},
{name="snowy peaks",sky=BACKGROUND_SNOW_MOUNTAINS},
{retired="a total eclipse"},
{retired="no sky at all",lands=0,
becomes={skybright=5}},
},
fades=true,
world=function()
set_override_skybox(modifiers.setting("night","sky",BACKGROUND_HAUNTED))
end,
restore=function()
set_override_skybox(modifiers.placeSky or ip)
modifiers.clear_sky_dim()
end,
},
{
key="customsky",id="ys",name="Custom sky",
blurb="a whole sky of our own, round the camera",
excludes={"night"},
levels={
{retired="violet nebula",lands=10},
{retired="northern lights",lands=13},
{retired="blood eclipse",lands=13},
{name="golden evening",dome="abendgold"},
{retired="alien sky",lands=10},
{retired="thunder night",lands=13},
{name="pastel dawn",dome="pastell"},
{retired="synthwave",lands=4},
{name="under the sea",dome="tiefsee"},
{name="galaxy core",dome="galaxie"},
{retired="candy sky",lands=7},
{name="gothic night",dome="gotik"},
{name="moonlit night",dome="mondnacht"},
},
world=function()
if OF.util.asks(OF.skydome,"refresh")then OF.skydome.refresh()end
end,
restore=function()
if OF.util.asks(OF.skydome,"refresh")then OF.skydome.refresh()end
end,
},
{
key="skycolour",id="ky",name="Sky colour",
blurb="the sky's own colour, over any sky",
levels={
{name="night blue",tint={60,74,125}},
{name="dusk",tint={235,140,125}},
{name="dawn rose",tint={250,175,185}},
{name="ember red",tint={220,55,45}},
{name="toxic green",tint={120,225,80}},
{name="gold",tint={255,205,110}},
{name="ice",tint={175,225,255}},
{name="your own colour",own="ky"},
},
world=function()modifiers.repaint_sky()end,
restore=function()modifiers.repaint_sky()end,
},
{
key="skybright",id="kh",name="Sky brightness",
blurb="how much light the sky lets through",
note=function()return modifiers.sky_note()end,
levels={
{name="brighter",bright=1.3},
{name="dim",bright=0.7},
{name="dark",bright=0.45},
{name="very dark",bright=0.22},
{name="pitch black",bright=0},
},
world=function()modifiers.repaint_sky()end,
restore=function()modifiers.repaint_sky()end,
},
{
key="sun",id="su",name="Sun direction",
blurb="where the light comes from, so the shading turns with it",
levels={
{name="morning, from the east",was="early, from the east",dir={0.9,0.35,0.1}},
{name="overhead",dir={0,1,0}},
{name="evening, from the west",was="late, from the west",dir={-0.9,0.35,-0.1}},
{name="from below",was="from underneath",dir={0,-1,0}},
{name="the day going by",hours=true},
{name="from the north",dir={0.1,0.4,0.9}},
{name="low and behind",dir={0,0.15,-1.0}},
{name="from the south",dir={-0.1,0.4,-0.9}},
{name="low from the east",was="flat on from the east",dir={1.0,0.05,0}},
{name="low from the west",was="flat on from the west",dir={-1.0,0.05,0}},
{name="the sun goes round in a minute",hours=true,
turn=60*30},
{retired="it follows whoever is winning"},
{retired="it goes out, a stop on every death",lands=0},
{name="over your shoulder",shoulder=true},
{name="the sky decides it",fromSky=true},
},
fades=true,
note=function()return modifiers.sun_note()end,
restore=function()
modifiers.wear_sun(nil)
modifiers.rewear_place_light("sun")
end,
},
{
key="dark",id="dk",name="Darkness",
blurb="the light goes out of the world itself",
levels={
{name="dusk",grey=100},
{name="night",grey=70},
{name="pitch",grey=45},
{name="a red night",light={110,45,45}},
{name="a green murk",light={50,100,60}},
{name="a cold blue",light={50,70,115}},
{name="sodium dusk",light={120,85,40}},
{name="a purple hour",light={95,55,120}},
{name="hospital light",light={105,125,105}},
{name="under water",light={45,85,105}},
{name="it closes in",closes=true},
{name="the sky decides it",fromSky=true},
{name="a moonlit night",light={60,68,100},sky={70,86,150},
moon={-0.42,0.78,0.46}},
{name="your own colour",own="dk"},
},
fades=true,
note=function()return modifiers.dark_note()end,
restore=function()
modifiers.clear_dark()
modifiers.rewear_place_light("dark")
end,
},
{
key="fog",id="fg",name="Fog",
blurb="how thick the air is - its colour is the picker under it",
first=25,
levels={
{name="hazy",fogx=105,hidden=true},
{name="thick",fogx=118,hidden=true},
{name="pea soup",fogx=140,hidden=true},
{name="a red haze",fogx=118,hue={175,85,80},hidden=true},
{name="sulphur",fogx=125,hue={185,175,90},hidden=true},
{name="a blue distance",fogx=112,hue={105,130,180},hidden=true},
{name="a green murk",fogx=122,hue={105,160,110},hidden=true},
{name="smoke",fogx=132,hue={90,88,92},hidden=true},
{name="a pink evening",fogx=108,hue={200,150,175},hidden=true},
{name="it thickens behind you",still=true,hidden=true},
{name="the sky decides it",fogx=118,fromSky=true,hidden=true},
{name="the sky's haze",fogx=106,fromSky=true,haze=8000,hidden=true},
{name="a violet haze",fogx=114,hue={60,20,95},hidden=true},
{name="a crimson fog",fogx=124,hue={35,8,10},hidden=true},
{name="your own colour",fogx=118,own="fg",hidden=true},
{name="5 percent",air=0.05,own="fg"},
{name="10 percent",air=0.1,own="fg"},
{name="15 percent",air=0.15,own="fg"},
{name="20 percent",air=0.2,own="fg"},
{name="25 percent",air=0.25,own="fg"},
{name="30 percent",air=0.3,own="fg"},
{name="35 percent",air=0.35,own="fg"},
{name="40 percent",air=0.4,own="fg"},
{name="45 percent",air=0.45,own="fg"},
{name="50 percent",air=0.5,own="fg"},
{name="55 percent",air=0.55,own="fg"},
{name="60 percent",air=0.6,own="fg"},
{name="65 percent",air=0.65,own="fg"},
{name="70 percent",air=0.7,own="fg"},
{name="75 percent",air=0.75,own="fg"},
{name="80 percent",air=0.8,own="fg"},
{name="85 percent",air=0.85,own="fg"},
{name="90 percent",air=0.9,own="fg"},
{name="95 percent",air=0.95,own="fg"},
{name="100 percent",air=1.0,own="fg"},
{name="it thickens behind you",still=true,own="fg"},
{name="the sky decides it",fogx=118,fromSky=true},
{name="the sky's haze",fogx=106,fromSky=true,haze=8000},
},
fades=true,
note=function()return modifiers.fog_note()end,
restore=function()modifiers.clear_fog()end,
},
{
key="cloud",id="cl",name="Cloud",
blurb="B in the air: a cloud underfoot - four, refilled in time",
levels={
{name="on"},
},
note=function()return modifiers.cloud_note()end,
world=function()end,
restore=function()modifiers.clear_clouds()end,
},
{
key="charbox",id="cx",name="Character boxes",
blurb="a ! box in every level turns you into somebody else",
levels={
{name="on"},
},
world=function()end,
restore=function()
if OF.util.asks(OF.charbox,"unplace")then OF.charbox.unplace()end
end,
},
{
key="demon",id="gd",name="The Green Demon",
blurb="a 1-UP comes after you, and it does not stop",
note=function()return modifiers.demon_note()end,
levels={
{retired="patient",lands=2},
{name="Brisk",speed=1},
{retired="relentless",lands=2},
{name="Run!",speed=2},
{name="On your heels",speed=3},
},
world=function()end,
restore=function()modifiers.clear_demon()end,
},
{
key="clones",id="kc",name="Cosmic Clones",
blurb="dark copies of you run your path - a touch hurts",
note=function()
return OF.util.asks(OF.clones,"note")and OF.clones.note()or nil
end,
world=function()end,
restore=function()
if OF.util.asks(OF.clones,"clear")then OF.clones.clear()end
end,
},
{
key="gravityswap",id="gs",name="Gravity Swap",
blurb="walk on walls and ceilings - pick where gravity pulls",
excludes={"horizon","autograv"},
levels={
{name="up - the ceiling is the floor"},
{name="north"},
{name="east"},
{name="south"},
{name="west"},
{name="a new way every 30 seconds"},
},
world=function()end,
restore=function()end,
},
{
key="autograv",id="ag",name="Auto grav",
blurb="jump into a wall or ceiling and it becomes your floor",
excludes={"gravityswap","horizon"},
world=function()end,
restore=function()end,
},
{
key="spray",id="pt",name="Spray paint",
blurb="spray your mark in your own colour where you aim",
note=function()
return OF.util.asks(OF.spray,"note")and OF.spray.note()or nil
end,
world=function()end,
restore=function()end,
},
{
key="snow",id="we",name="Weather",
blurb="whatever is falling, wherever you are",
levels={
{name="snow",envfx=ENVFX_SNOW_NORMAL},
{name="a blizzard",envfx=ENVFX_SNOW_BLIZZARD},
{name="flower petals on the ground",envfx=ENVFX_FLOWERS,
needs="ground"},
{name="bubbles, deep under water",envfx=ENVFX_SNOW_WATER,
needs="water"},
{name="lava bubbles, over lava",envfx=ENVFX_LAVA_BUBBLES,
needs="lava"},
{name="rain",rain="rain"},
{name="a thunderstorm",rain="storm"},
{name="a rain of Bob-ombs",bombs=true,drop="bombs"},
{name="a rain of coins",drop="coins"},
{name="a rain of 1-Ups",drop="lives"},
{retired="falling stars",lands=0},
{retired="hail",lands=0},
{retired="a wind that turns every minute",
lands=0},
{retired="ash",lands=0},
{retired="rain you can shelter from",
lands=0},
{name="heavy snowfall",wx="snow"},
{name="falling ash",wx="ash"},
{name="fireflies",wx="fireflies"},
{name="cherry petals",wx="sakura"},
},
note=function()return modifiers.weather_note()end,
world=function()
local rain=modifiers.setting("snow","rain",nil)
local drop=modifiers.setting("snow","drop",nil)or modifiers.setting("snow","wx",nil)
set_override_envfx((rain~=nil or drop~=nil or modifiers.envfxHeld)and eq
or modifiers.setting("snow","envfx",ENVFX_SNOW_NORMAL))
if OF.util.asks(OF.celebrate,"set_weather")then
OF.celebrate.set_weather(rain)
end
end,
restore=function()
set_override_envfx(eq)
if OF.util.asks(OF.celebrate,"set_weather")then
OF.celebrate.set_weather(nil)
end
if modifiers.rain_held_here()then
modifiers.hide_bombs(modifiers.bombs_standing(),true)
return
end
modifiers.clear_bombs()
modifiers.clear_drops()
end,
},
{
key="quick",id="qk",name="How fast everybody moves",
blurb="the whole lobby, quicker or wading through treacle",
note=function()return modifiers.quick_note()end,
levels={
{name="brisk",speed=1.35},
{name="fast",speed=1.8},
{name="silly",speed=2.6},
{name="wading",speed=0.72},
{name="through treacle",speed=0.45},
{name="ludicrous",speed=3.6},
{name="faster the fuller your pockets",pocket=1},
{name="faster the emptier your pockets",pocket=-1},
},
order={5,4,1,2,3,6,7,8},
},
{
key="momentum",id="mm",name="Endless momentum",
blurb="the speed you build stays with you and keeps building",
note=function()return modifiers.momentum_note()end,
levels={
{name="it builds as you run",gain=0.35},
{name="it builds quickly",gain=0.9},
{name="it runs away with you",gain=2.0},
},
apply=function(m)modifiers.hold_momentum(m)end,
restore=function()modifiers.forget_momentum()end,
},
{
key="tech",id="tc",name="Roll out of a hit",
blurb="press Z as a hit lands to roll out, instead of riding it out",
apply=function(m)modifiers.tech_out(m)end,
restore=function()modifiers.forget_the_hit()end,
},
{
key="coinhit",id="oh",name="Coins on hit",
blurb="a hit knocks your coins loose for anybody to grab",
note=function()return modifiers.coin_hit_note()end,
levels={
{name="a hit spills your coins"},
{name="coins take the hit",shield=true},
{name="coins are your life",shield=true,life=true},
},
world=function()end,
restore=function()modifiers.forget_coin_hit()end,
},
{
key="softland",id="sl",name="Soft landings",
blurb="falls cost nothing - lent by game modes, not on a menu",
world=function()end,
},
{
key="learn",id="ln",name="Earn your moveset",
blurb="start with almost nothing; take it back a star at a time",
note=function()return modifiers.learn_note()end,
levels={
{name="all back by 30 stars"},
{name="all back by 50 stars"},
{name="all back by 70 stars"},
{name="all back by 120 stars"},
},
},
{
key="face",id="fc",name="Everybody's face",
blurb="what the whole lobby's eyes and hands are doing",
note=function()return modifiers.face_note()end,
levels={
{name="asleep",eyes=MARIO_EYES_CLOSED,
hands=MARIO_HAND_FISTS},
{name="sleepwalking",eyes=MARIO_EYES_CLOSED,
hands=MARIO_HAND_OPEN},
{name="half awake",eyes=MARIO_EYES_HALF_CLOSED,
hands=MARIO_HAND_OPEN},
{name="not at all well",eyes=MARIO_EYES_DEAD,
hands=MARIO_HAND_OPEN},
{name="looking somewhere else",eyes=MARIO_EYES_LOOK_LEFT,
hands=MARIO_HAND_OPEN},
{name="watching the sky",eyes=MARIO_EYES_LOOK_UP,
hands=MARIO_HAND_OPEN},
{name="very pleased with themselves",eyes=MARIO_EYES_OPEN,
hands=MARIO_HAND_PEACE_SIGN},
{name="holding an invisible cap",eyes=MARIO_EYES_OPEN,
hands=MARIO_HAND_HOLDING_CAP},
{name="whatever last happened to you",mood=true},
{name="somebody else's",dealt=true},
},
},
{
key="posture",id="ps",name="Everybody's posture",
blurb="the whole lobby stands wrong, waist to neck",
levels={
{name="heads on backwards",head={0,0,0x7FFF}},
{name="leaning back",torso={0,-0x1200,0}},
{name="hunched forward",torso={0,0x1600,0},head={0,-0x0800,0}},
{name="listing to one side",torso={0x1800,0,0}},
{name="looking over one shoulder",head={0,0,0x3800}},
{name="wrong in every joint",torso={0x2000,0x1800,0x2000},
head={-0x1800,0x1000,0x4000}},
{name="frozen mid-animation",frame=0},
},
restore=function()modifiers.clear_posture()end,
},
{
key="trail",id="tl",name="Everybody leaves a trail",
blurb="something comes off the whole lobby as it moves",
levels={
{name="sparkles",particle=PARTICLE_SPARKLES},
{name="fire",particle=PARTICLE_FIRE},
{name="snow",particle=PARTICLE_SNOW},
{name="leaves",particle=PARTICLE_LEAF},
{name="dust",particle=PARTICLE_DUST},
{name="bubbles",particle=PARTICLE_BUBBLE},
{name="stars",particle=PARTICLE_VERTICAL_STAR},
{name="dirt",particle=PARTICLE_DIRT},
{name="breath, as if it were freezing",particle=PARTICLE_BREATH},
{name="everything at once",
particle=PARTICLE_SPARKLES|PARTICLE_FIRE|PARTICLE_SNOW
|PARTICLE_LEAF|PARTICLE_DUST|PARTICLE_VERTICAL_STAR},
{name="only whoever is winning",lead=true},
{name="only whoever is behind you",chase=true},
{name="coins",coins=true},
{name="your team's colour",team=true},
},
restore=function()return modifiers.clear_coin_trail()end,
},
{
key="horizon",id="hz",name="The horizon",
blurb="the world does not sit level any more",
excludes={"gravityswap","autograv"},
levels={
{name="a slight lean",tilt=0x0700},
{name="properly crooked",tilt=0x1A00},
{name="slowly turning",drift=900},
{name="upside down",tilt=0x8000},
{name="leaning the other way",tilt=-0x1A00},
{name="on its side",tilt=0x4000},
{name="turning, and quickly",drift=450},
{name="a lean you can feel",tilt=0x0E00},
{name="turning, slowly, for ever",drift=2200},
{name="it leans towards whoever is nearest",lean=0x1E00},
{name="it rights itself when you stop",moving=0x2200},
{name="it flips on every jump",press=0x4000},
},
},
{
key="mirror",id="mi",name="Mirror",
blurb="the whole world, left for right",
levels={
{name="the world, and your stick with it",stick=true},
},
world=function()modifiers.wear_mirror(true)end,
restore=function()modifiers.wear_mirror(false)end,
note=function()return modifiers.mirror_note()end,
},
{
key="budget",id="bg",name="Your A presses",
blurb="every jump is counted, and there may be a budget",
excludes={"buttons"},
note=function()return modifiers.press_note()end,
levels={
{name="counted only"},
{name="ten a level",budget=10},
{name="three a level",budget=3},
{name="one a level",budget=1},
{name="fifty a level",budget=50},
{name="twenty-five a level",budget=25},
{name="three a level, and coins buy them back",
budget=3,coin=1},
{name="one a minute",budget=1,every=1800},
},
order={1,5,6,2,7,3,8,4},
world=function()end,
restore=function()modifiers.forget_presses()end,
},
{
key="buttons",id="bt",name="The buttons",
blurb="a button taken away, or one you can never let go of",
excludes={"budget"},
levels={
{name="no jumping (A)",mask=A_BUTTON},
{name="no hands (B)",mask=B_BUTTON},
{name="no crouching (Z)",mask=Z_TRIG},
{name="walk only",walk=true},
{name="all three at once",mask=A_BUTTON|B_BUTTON|Z_TRIG},
{name="no jumping and no hands",mask=A_BUTTON|B_BUTTON},
{name="no hands and no crouching",mask=B_BUTTON|Z_TRIG},
{name="no jumping and no crouching",mask=A_BUTTON|Z_TRIG},
{name="a slow walk and nothing else",walk=true,
mask=A_BUTTON|B_BUTTON|Z_TRIG},
{name="crouching for ever (Z)",hold=Z_TRIG},
{name="fists up for ever (B)",hold=B_BUTTON},
{name="one button each, and not the same one",deal="own"},
{name="whoever is nearest's button",deal="near"},
{name="the buttons rotate every twenty seconds",rotate=600},
{retired="a button for every death",lands=0},
{name="never the same button twice in a row",norepeat=true},
{name="it presses buttons by itself",phantom=true},
{name="one A press in three does nothing",flaky=A_BUTTON},
},
restore=function()modifiers.forget_buttons()end,
},
{
key="controls",id="ct",name="The controls",
blurb="the stick, turned on its way to Mario",
levels={
{name="mirrored",turn="mirror"},
{name="backwards",turn="flip"},
{name="sideways",turn="quarter"},
{name="drunk",turn="drunk"},
{name="sideways, the other way",turn="backquarter"},
{name="askew",turn="askew"},
{name="eight directions only",turn="eight"},
{name="no backing up",turn="noback"},
{name="relative to the level, not the camera",turn="level"},
{name="relative to whoever is nearest",turn="near"},
{name="it turns a little more each second",turn="creep"},
{name="a rudder",turn="rudder"},
{name="only on the beat",turn="beat"},
},
},
{
key="view",id="vw",name="Where the camera sits",
blurb="where the camera stands while you play",
levels={
{name="over the shoulder",view={350,550,120,190}},
{name="far away",view={1600,2400,500,800}},
{name="from above",view={700,900,1300,1700}},
{name="down at your heels",view={900,1400,60,90}},
{name="through your own eyes",eyes=true},
{name="right behind you",view={200,320,90,140}},
{name="a long way up",view={500,700,2200,2800}},
{name="down at ankle height",view={700,1000,20,60}},
{name="a satellite",view={3200,4000,2600,3400}},
{name="practically inside you",view={120,180,100,150}},
{name="left where you put it",pin="still"},
{name="left where you put it, and watching you",pin="watch"},
{name="the television camera",pin="crowd"},
{name="a periscope",eyes=true,lift=320},
{name="an ant's eye view",eyes=true,lift=-100},
{name="through somebody else's eyes",pin="second"},
},
world=function(level)
modifiers.wear_eyes(modifiers.setting("view","eyes",false)==true)
modifiers.lift_eyes(modifiers.setting("view","lift",nil))
modifiers.wear_view(modifiers.setting("view","view",nil))
end,
restore=function()
modifiers.lift_eyes(nil)
modifiers.wear_eyes(false)
modifiers.wear_view(nil)
modifiers.forget_pin()
end,
},
{
key="voice",id="vo",name="The voice",
blurb="what everybody in the lobby sounds like",
levels={
{name="silent",voice={silent=true}},
{name="a Goomba",voice={
jump=SOUND_OBJ_GOOMBA_ALERT,
hurt=SOUND_OBJ_GOOMBA_ALERT,
quiet=SOUND_OBJ_GOOMBA_WALK,
other=SOUND_OBJ_GOOMBA_WALK,
}},
{name="Bowser",voice={
jump=SOUND_OBJ_BOWSER_LAUGH,
hurt=SOUND_OBJ_BOWSER_DEFEATED,
quiet=SOUND_OBJ_BOWSER_INHALING,
other=SOUND_OBJ_BOWSER_WALK,
}},
{name="a monkey",voice={
jump=SOUND_OBJ_UKIKI_CHATTER_SHORT,
hurt=SOUND_OBJ_UKIKI_CHATTER_LONG,
quiet=SOUND_OBJ_UKIKI_CHATTER_IDLE,
other=SOUND_OBJ_UKIKI_STEP_DEFAULT,
}},
{name="a Boo",voice={
jump=SOUND_OBJ_BOO_LAUGH_SHORT,
hurt=SOUND_OBJ_BOO_LAUGH_LONG,
quiet=SOUND_OBJ_BOO_LAUGH_LONG,
other=SOUND_OBJ_BOO_BOUNCE_TOP,
}},
{name="a Wiggler",voice={
jump=SOUND_OBJ_WIGGLER_JUMP,
hurt=SOUND_OBJ_WIGGLER_ATTACKED,
quiet=SOUND_OBJ_WIGGLER_TALK,
other=SOUND_OBJ_WIGGLER_LOW_PITCH,
}},
{name="a cartoon",voice={
jump=SOUND_GENERAL_BOING1,
hurt=SOUND_GENERAL_BOING2,
quiet=SOUND_GENERAL_BOING2_LOWPRIO,
other=SOUND_GENERAL_BOING1,
}},
{name="money",voice={
jump=SOUND_GENERAL_COIN,
hurt=SOUND_GENERAL_COIN,
quiet=SOUND_GENERAL_COIN,
other=SOUND_GENERAL_COIN,
}},
{name="a Koopa",voice={
jump=SOUND_OBJ_KOOPA_TALK,
hurt=SOUND_OBJ_KOOPA_DAMAGE,
quiet=SOUND_OBJ_KOOPA_TALK,
other=SOUND_OBJ_KOOPA_DAMAGE,
}},
{name="a penguin",voice={
jump=SOUND_OBJ_BIG_PENGUIN_YELL,
hurt=SOUND_OBJ_BIG_PENGUIN_YELL,
quiet=SOUND_OBJ_BIG_PENGUIN_WALK,
other=SOUND_OBJ_BIG_PENGUIN_WALK,
}},
{name="a bully",voice={
jump=SOUND_OBJ_BULLY_METAL,
hurt=SOUND_OBJ_BULLY_EXPLODE,
quiet=SOUND_OBJ_BULLY_METAL,
other=SOUND_OBJ_BULLY_METAL,
}},
{name="a piranha plant",voice={
jump=SOUND_OBJ2_PIRANHA_PLANT_BITE,
hurt=SOUND_OBJ_SNUFIT_SHOOT,
quiet=SOUND_OBJ2_PIRANHA_PLANT_BITE,
other=SOUND_OBJ2_PIRANHA_PLANT_BITE,
}},
{name="a Bob-omb",voice={
jump=SOUND_AIR_BOBOMB_LIT_FUSE,
hurt=SOUND_OBJ_BOBOMB_BUDDY_TALK,
quiet=SOUND_OBJ_BOBOMB_WALK,
other=SOUND_OBJ_BOBOMB_WALK,
dying=SOUND_GENERAL2_BOBOMB_EXPLOSION,
}},
{name="the Big Bob-omb",voice={
jump=SOUND_OBJ_KING_BOBOMB_TALK,
hurt=SOUND_OBJ2_KING_BOBOMB_DAMAGE,
quiet=SOUND_OBJ_KING_BOBOMB_TALK,
other=SOUND_OBJ_KING_BOBOMB_TALK,
dying=SOUND_GENERAL2_BOBOMB_EXPLOSION,
}},
{name="a Thwomp",voice={
jump=SOUND_OBJ_THWOMP,
hurt=SOUND_OBJ_THWOMP,
quiet=SOUND_OBJ_POUNDING_LOUD,
other=SOUND_OBJ_POUNDING_LOUD,
dying=SOUND_OBJ_THWOMP,
}},
{name="a Chuckya",voice={
jump=SOUND_OBJ_HEAVEHO_TOSSED,
hurt=SOUND_OBJ_CHUCKYA_DEATH,
quiet=SOUND_OBJ_HEAVEHO_TOSSED,
other=SOUND_OBJ_HEAVEHO_TOSSED,
dying=SOUND_OBJ_CHUCKYA_DEATH,
}},
{name="a Chain Chomp",voice={
jump=SOUND_GENERAL_CHAIN_CHOMP1,
hurt=SOUND_GENERAL_CHAIN_CHOMP2,
quiet=SOUND_GENERAL_CHAIN_CHOMP1,
other=SOUND_GENERAL_CHAIN_CHOMP1,
dying=SOUND_GENERAL_WALL_EXPLOSION,
}},
{name="Peach",voice={
jump=SOUND_PEACH_MARIO,
hurt=SOUND_PEACH_MARIO2,
quiet=SOUND_PEACH_DEAR_MARIO,
other=SOUND_PEACH_THANK_YOU_MARIO,
dying=SOUND_PEACH_POWER_OF_THE_STARS,
}},
{name="silent unless you are hurt",voice={
jump=0,
quiet=0,
other=0,
dying=0,
}},
},
},
{
key="floor",id="fl",name="The floor",
blurb="every surface, as slippery as the lobby decides",
levels={
{name="slippery",class=SURFACE_CLASS_SLIPPERY},
{name="ice",class=SURFACE_CLASS_VERY_SLIPPERY},
{name="grippy",class=SURFACE_CLASS_NOT_SLIPPERY},
},
},
{
key="lava",id="lv",name="The floor is lava",
blurb="the ground under the line burns - stay above it",
levels={
{name="low"},
{name="middle"},
{name="high"},
{retired="a spreading fire",lands=0},
{retired="only where nobody is standing",lands=0},
{retired="only where somebody has stood",lands=0},
{retired="it pulls back while somebody is down",lands=0},
{retired="where somebody died",lands=0},
},
world=function(level)
if OF.util.asks(OF.ground,"floor_line")then OF.ground.floor_line("lava",level)end
end,
restore=function()
if OF.util.asks(OF.ground,"floor_line")then OF.ground.floor_line("lava",nil)end
end,
},
{
key="quicksand",id="qs",name="The floor is quicksand",
blurb="the ground under the line swallows you at once - stay above it",
levels={
{name="low"},
{name="middle"},
{name="high"},
},
world=function(level)
if OF.util.asks(OF.ground,"floor_line")then OF.ground.floor_line("sand",level)end
end,
restore=function()
if OF.util.asks(OF.ground,"floor_line")then OF.ground.floor_line("sand",nil)end
end,
},
{
key="water",id="wt",name="Flooded",
blurb="the whole level under water - lava or sand under it is put out",
excludes={"dry"},
levels={
{name="high",by=hf},
{name="deep",by=mc},
{name="drowned",by=i1},
{name="lowered",by=-nv},
{name="drained",by=-md},
{name="it follows the lowest player",follows=true},
{name="it rises and falls on a tide",tide=true},
},
note=function()return modifiers.water_note()end,
world=function(level)
if modifiers.setting("water","follows",false)==true
or modifiers.setting("water","tide",false)==true then
bb(0)
return
end
bb(modifiers.setting("water","by",hf))
end,
restore=function()
modifiers.forget_the_chase()
modifiers.chase_the_tide()
bK()
modifiers.flood_drop()
end,
},
{
key="dry",id="dl",name="Walk in water",
blurb="every water box is a pit",
levels={
{name="everywhere"},
},
excludes={"swim","water","shellswim"},
note=function()return modifiers.dry_note()end,
},
{
key="swim",id="sw",name="Swim anywhere",
blurb="the surface does not hold you down; swim into the sky",
levels={
{name="past the surface"},
{name="in the air, in any level"},
},
excludes={"dry"},
note=function()return modifiers.swim_note()end,
world=function()end,
restore=function()modifiers.drop_the_swim()end,
},
{
key="invertwater",id="iw",name="You breathe water, not air",
blurb="the air empties your meter and the water fills it back up",
note=function()return modifiers.invert_water_note()end,
levels={
{name="as slow as drowning",drain=1},
{name="twice as quick",drain=2},
{name="as quick as the gas",drain=4},
},
apply=function(m)modifiers.hold_invert_water(m)end,
},
{
key="shellswim",id="uw",name="Shell swim",
blurb="a shell rider dives with the shell and swims at its speed",
levels={
{name="on"},
},
excludes={"dry"},
world=function()end,
restore=function()
if OF.util.asks(OF.shellswim,"restore")then OF.shellswim.restore()end
end,
},
{
key="floorwater",id="fz",name="Swim in the ground",
blurb="pound into a floor, push into a wall or jump into a ceiling: swim through",
levels={
{name="on"},
},
world=function()end,
restore=function()
if OF.util.asks(OF.floorwater,"restore")then OF.floorwater.restore()end
end,
},
{
key="mspeed",id="mt",name="Speed",
blurb="faster or slower, the key stays where it is",
rest=5,
levels={
{name="50%",tempo=50},
{name="60%",tempo=60},
{name="70%",tempo=70},
{name="80%",tempo=80},
{name="90%",tempo=90},
{name="110%",tempo=110},
{name="125%",tempo=125},
{name="150%",tempo=150},
{name="175%",tempo=175},
{name="200%",tempo=200},
{name="with your running",low=70,high=130},
{name="against your running",low=130,high=70},
},
world=function()modifiers.studio_hold()end,
apply=function(m)modifiers.studio_hold(m)end,
restore=function()modifiers.studio_hold()end,
},
{
key="mkeys",id="mk",name="Keys",
blurb="higher or lower, same speed - the drums stay put",
rest=12,
levels=modifiers.semitone_steps("trans","down","up"),
world=function()modifiers.studio_hold()end,
apply=function(m)modifiers.studio_hold(m)end,
restore=function()modifiers.studio_hold()end,
},
{
key="mpitch",id="mh",name="Pitch",
blurb="like a tape: speed and key move together",
rest=12,
levels=modifiers.semitone_steps("pitch","lower","higher"),
world=function()modifiers.studio_hold()end,
apply=function(m)modifiers.studio_hold(m)end,
restore=function()modifiers.studio_hold()end,
},
{
key="rtape",id="rt",name="Tape speed",
blurb="a recording faster and higher, or slower and lower",
rest=5,
levels={
{name="50%",freq=0.5},
{name="60%",freq=0.6},
{name="70%",freq=0.7},
{name="80%",freq=0.8},
{name="90%",freq=0.9},
{name="110%",freq=1.1},
{name="125%",freq=1.25},
{name="150%",freq=1.5},
{name="175%",freq=1.75},
{name="200%",freq=2.0},
},
},
{
key="rvolume",id="rv",name="MP3/OGG volume",
blurb="your MP3 and OGG files louder or softer than the music",
rest=3,
levels={
{name="25%",gain=0.25},
{name="50%",gain=0.5},
{name="75%",gain=0.75},
{name="125%",gain=1.25},
{name="150%",gain=1.5},
},
},
{
key="rloop",id="rl",name="Play once",
blurb="plays a recording once, then the place's own music",
levels={
{name="on",once=true},
},
},
{
key="flat",id="fw",name="Flat light",
blurb="every face lit the same - the map loses its shading",
excludes={"b3313"},
world=function()modifiers.wear_flat(true)end,
restore=function()
if not modifiers.studio_holds("flat")then modifiers.wear_flat(false)end
end,
},
{
key="quake",id="ea",name="The camera shakes",
blurb="the ground keeps moving, or somebody is holding it still",
levels={
{name="a tremor",mag=0x30},
{name="an earthquake",mag=0xA0},
{name="the whole world",mag=0x180},
{name="a steady hand",hand=HAND_CAM_SHAKE_LOW},
{name="handheld",hand=HAND_CAM_SHAKE_STAR_DANCE},
{name="somebody who has had a coffee",hand=HAND_CAM_SHAKE_HIGH},
{name="an earthquake, filmed badly",mag=0xA0,
hand=HAND_CAM_SHAKE_HIGH},
{name="a rolling sea",sea=0x300},
},
apply=function()modifiers.hold_quake()end,
restore=function()modifiers.calm_the_sea()end,
},
{
key="anim",id="am",name="Everybody's animation",
blurb="everybody's limbs running faster or slower than they are",
levels={
{name="in slow motion",rate=35},
{name="wound up",rate=220},
{name="a cartoon",rate=420},
{name="a flip-book",rate=8},
{name="a blur",rate=900},
},
},
{
key="overlay",id="ov",name="Screen overlay",
blurb="a picture over the screen: a coloured edge, a flicker, an old TV",
levels={
{name="a purple edge",hud="blacklight"},
{name="a red edge, flickering",hud="horror"},
{name="an old TV",hud="tv"},
},
},
{
key="overlaystrength",id="og",name="Overlay strength",
blurb="how strongly the screen overlay is drawn",
levels=(function()
local out={}
for step=1,20 do out[step]={name=(step*10).." percent",gain=step/10}end
return out
end)(),
},
{
key="shading",id="sg",name="The light and the shadow",
blurb="the lit side and the shaded side, coloured apart",
levels={
{name="hard shadows",dir={255,255,255},amb={25,25,30}},
{name="a warm sun",dir={255,205,130},amb={70,80,130}},
{name="moonlight",dir={150,175,255},amb={40,45,70}},
{name="sickly",dir={150,255,120},amb={110,70,110}},
{name="a sunset",dir={255,150,90},amb={100,60,90}},
{name="a fluorescent office",dir={235,245,255},
amb={160,170,175}},
{name="firelight",dir={255,170,80},amb={60,30,25}},
{name="blacklight",dir={215,120,255},amb={45,15,90}},
{name="horror",dir={235,150,125},amb={35,18,22}},
{name="phosphor",dir={240,255,235},amb={120,140,120}},
{name="your own light and shadow",own="sl"},
},
world=function()modifiers.wear_shading(true)end,
restore=function()modifiers.wear_shading(false)end,
},
{
key="quiet",id="qt",name="The level goes quiet",
blurb="the world's own sounds, off - the music plays on",
levels={
{name="the objects"},
{name="the whole world"},
{name="everything but the music"},
},
world=function()modifiers.wear_quiet(true)end,
restore=function()modifiers.wear_quiet(false)end,
},
{
key="steps",id="sp",name="The ground underfoot",
blurb="what every footstep sounds like, wherever it lands",
levels={
{name="grass",terrain=SOUND_TERRAIN_GRASS},
{name="stone",terrain=SOUND_TERRAIN_STONE},
{name="water",terrain=SOUND_TERRAIN_WATER},
{name="the squeaky floor",terrain=SOUND_TERRAIN_SPOOKY},
{name="snow",terrain=SOUND_TERRAIN_SNOW},
{name="ice",terrain=SOUND_TERRAIN_ICE},
{name="sand",terrain=SOUND_TERRAIN_SAND},
{name="bare hard ground",terrain=SOUND_TERRAIN_DEFAULT},
{name="metal",terrain=SOUND_TERRAIN_STONE,metal=true},
},
},
{
key="lantern",id="la",name="Everybody carries a light",
blurb="a lamp on every player, and the world dims to meet it",
levels={
{name="a candle",light={255,214,150},radius=1260,glow=1.6},
{name="a lantern",light={255,226,180},radius=2380,glow=2.24},
{name="a floodlight",light={255,255,255},radius=4480,glow=3.2},
{name="a red flare",light={255,80,60},radius=2100,glow=2.72},
{name="a cold blue torch",light={110,170,255},radius=2100,glow=2.56},
{name="a green lamp",light={110,255,140},radius=2100,glow=2.56},
{name="barely a match",light={255,190,120},
radius=590,glow=1.28},
{name="a guttering flame",light={255,186,104},
radius=2100,glow=2.4,beat="gutter"},
{name="a slow pulse",light={255,226,180},
radius=2380,glow=2.24,beat="breathe"},
{name="an alarm",light={255,60,60},
radius=2240,glow=2.88,beat="alarm"},
{name="a glow with no direction",light={200,220,255},
radius=2100,glow=2.4,spread=true},
},
note=function()return modifiers.lantern_note()end,
world=function()end,
restore=function()modifiers.clear_lanterns()end,
},
{
key="delay",id="dy",name="The controls arrive late",
blurb="what you press now happens in a moment",
levels={
{name="a hair late",frames=3},
{name="late",frames=6},
{name="a bad connection",frames=10},
{name="half a second",frames=15},
{name="a whole second",frames=30},
{name="it drifts, and a death puts it back",drift=true},
},
note=function()return modifiers.delay_note()end,
world=function()end,
restore=function()modifiers.forget_delay()end,
},
{
key="buffer",id="pr",name="An early press still counts",
blurb="ask for a jump early and the game still hears it",
levels={
{name="a hair early",frames=2},
{name="early",frames=4},
{name="a beat early",frames=6},
},
world=function()end,
restore=function()modifiers.forget_early()end,
},
{
key="cluster",id="cu",name="Ground pounds explode",
blurb="a pound sends rings of explosions across the floor",
levels={
{name="one ring",rings=1,reach=320},
{name="three rings",rings=3,reach=340},
{name="six rings, and they reach",rings=6,reach=360},
{name="and it throws you through a stunt",
rings=6,reach=360,stunt=10},
},
world=function()end,
restore=function()modifiers.clear_cluster()end,
},
{
key="wave",id="wv",name="Ground pounds send a shockwave",
blurb="a pound sends Bowser's wave out; it never hits you",
levels={
{name="one wave",waves=1},
{name="two waves",waves=2},
{name="four waves",waves=4},
},
world=function()end,
restore=function()
modifiers.clear_waves()
modifiers.clear_spared()
end,
},
{
key="shove",id="gq",name="Ground pounds shake the floor",
blurb="a pound shakes the screen and bounces anyone near",
levels={
{name="a tremor",reach=320,shove=12,shake=SHAKE_POS_SMALL or 1},
{name="a real shake",reach=1020,shove=30,shake=SHAKE_POS_MEDIUM or 2},
{name="an earthquake",reach=2160,shove=60,shake=SHAKE_POS_LARGE or 3},
},
world=function()end,
restore=function()modifiers.clear_shove()end,
},
{
key="blinders",id="bd",name="What you see of the screen",
blurb="the screen is boarded up, all but a piece in the middle",
levels={
{name="a letterbox",across=1.0,down=0.42},
{name="a narrow slit",across=1.0,down=0.18},
{name="a tall window",across=0.30,down=1.0},
{name="a keyhole",across=0.42,down=0.42},
{name="barely a gap",across=0.22,down=0.22},
{name="a slit that follows your stick",
across=0.30,down=0.30,follows=0.34},
{name="it opens when you stand still",
across=0.22,down=0.22,opens=0.86},
{name="a block that bounces round it",bounce=0.34},
{name="all of it, five seconds in forty",every=1200,dark=150},
},
restore=function()modifiers.forget_blinders()end,
},
{
key="camdrive",id="cf",name="What moves the camera",
blurb="the stick, D-pad or mouse instead of the C buttons",
levels={
{name="the right stick",analog=true,dpad=false,mouse=false},
{name="the D-pad as well",analog=true,dpad=true,mouse=false},
{name="the D-pad alone",analog=false,dpad=true,mouse=false},
{name="the mouse, on a PC",analog=true,dpad=false,mouse=true},
},
world=function()modifiers.wear_camdrive(true)end,
restore=function()modifiers.wear_camdrive(false)end,
},
{
key="breathe",id="bh",name="The view never sits still",
blurb="the view will not quite sit still",
levels={
{name="a slow swell",amp=0x100,speed=0x200},
{name="seasick",amp=0x300,speed=0x400},
{name="a heartbeat",amp=0x180,speed=0x900},
{name="something is very wrong",amp=0x600,speed=0xC00},
},
apply=function()modifiers.hold_breathe()end,
},
{
key="pitch",id="ph",name="Everything sounds wrong",
blurb="every sound in the game, played at the wrong speed",
levels={
{name="the world is huge",freq=0.55},
{name="a little slow",freq=0.8},
{name="a little fast",freq=1.3},
{name="the world is tiny",freq=1.9},
{name="underwater",freq=0.33},
{name="wasps",freq=2.6},
{name="it follows your height",low=0.7,high=1.6},
{name="every sound is another one",shuffle=true},
},
apply=function(m)modifiers.hold_pitch(m)end,
},
{
key="bank",id="bk",name="Instruments",
blurb="every track on one soundfont - recordings keep theirs",
levels={
{name="the outdoor courses",bank=34},
{name="inside the castle",bank=14},
{name="the water courses",bank=19},
{name="the fire courses",bank=15},
{name="the snow courses",bank=11},
{name="the slides",bank=13},
{name="Bowser's Road",bank=25},
{name="the boss fights",bank=27},
{name="Big Boo's Haunt",bank=16},
{name="the title screen",bank=17},
{name="Bowser's battle",bank=18},
{name="the Piranha Plant's lullaby",bank=20},
{name="the caves",bank=21},
{name="the star select",bank=22},
{name="the wing cap",bank=23},
{name="the metal cap",bank=24},
{name="the race fanfare",bank=26},
{name="the endless stairs",bank=28},
{name="Bowser's organ",bank=29},
{name="Peach's letter",bank=30},
{name="a new record",bank=31},
{name="Toad",bank=32},
{name="the merry-go-round",bank=33},
{name="the ending",bank=35},
{name="the file select",bank=36},
{name="the credits",bank=37},
},
world=function()modifiers.wear_bank(true)end,
restore=function()modifiers.wear_bank(false)end,
},
{
key="gate",id="gt",name="The shape of the stick's gate",
blurb="how far the stick reaches; off is a circle, no corners",
levels={
{name="an octagon",gate="octagon"},
{name="a square",gate="square"},
{name="a triangle",gate="triangle"},
{name="a cross",gate="cross"},
},
},
{
key="deadzone",id="dz",name="The stick's dead zone",
blurb="how far the stick moves before anything happens",
levels={
{name="none at all",dead=0,raw=true},
{name="a nudge is ignored",dead=6},
{name="a quarter of the stick",dead=16},
{name="a third of the stick",dead=21},
{name="half the stick",dead=32},
},
},
{
key="saturate",id="st",name="Where the stick counts as full",
blurb="how far the stick must go before it asks for everything",
levels={
{name="three quarters out",full=48},
{name="halfway out",full=32},
{name="a third of the way",full=21},
{name="a nudge is a sprint",full=12},
},
},
{
key="fastest",id="sm",name="Shared momentum",
blurb="nobody moves slower than the fastest player around",
apply=function(m)modifiers.hold_shared_speed(m)end,
},
{
key="b3313",id="bz",name="B3313 lighting",
blurb="every player lit hard, the far side dark",
excludes={"flat"},
levels={
{name="on",light={255,255,255},shade={64,64,64}},
},
restore=function()return modifiers.clear_body_light()end,
},
{
key="texshuffle",id="ts",name="Texture shuffle",
blurb="any texture in the game, swapped for another at random",
levels={{name="on"}},
excludes={"texswap"},
},
{
key="texswap",id="tw",name="Texture swap",
blurb="walls and floors in the mod's own textures, kind for kind",
levels={{name="on"}},
excludes={"texshuffle"},
},
{
key="texscroll",id="xs",name="Textures scroll",
blurb="every texture of the level and its objects runs",
levels={
{name="to the right"},
{name="to the left"},
{name="upward"},
{name="downward"},
{name="up and right"},
{name="up and left"},
{name="down and right"},
{name="down and left"},
{name="every texture its own way"},
{name="a slow wobble"},
},
world=function()end,
restore=function()
if OF.util.asks(OF.texscroll,"restore_all")then OF.texscroll.restore_all()end
end,
},
{
key="texpace",id="xp",name="Scroll speed",
blurb="how fast the textures scroll while they do",
levels={
{name="slow"},
{name="fast"},
{name="crazy"},
},
},
{
key="paintswap",id="pw",name="Painting swap",
blurb="every painting in the mod's own picture of its own course",
levels={{name="on"}},
},
{
key="trampoline",id="tp",name="Trampoline world",
blurb="every landing throws you back up - hold Z to stay down",
levels={
{name="bouncy"},
{name="trampoline"},
{name="moon bounce"},
},
},
{
key="rubberwalls",id="rw",name="Rubber walls",
blurb="run or fly into a wall and it throws you back",
levels={
{name="soft rubber"},
{name="rubber"},
{name="superball"},
},
},
{
key="wallboost",id="wb",name="Walls launch you up",
blurb="run or jump into a wall and it throws you straight up",
levels={
{name="a hop",up=42},
{name="a launch",up=64},
{name="a rocket",up=92},
},
},
}
function modifiers.wear_bank(on)
if OF.util.binding("set_sound_bank_override")==nil then return false end
local bank=nil
if on then
bank=modifiers.setting("bank","bank",nil)
if type(bank)~="number"then return false end
end
if not OF.util.asks(OF.music,"wear_bank")then return false end
local was=OF.util.asks(OF.music,"worn_bank")and OF.music.worn_bank()or nil
OF.music.wear_bank(bank)
if not on and OF.util.asks(OF.music,"restore_banks")then
OF.music.restore_banks()
if OF.util.asks(OF.music,"free_the_voice")then
OF.music.free_the_voice()
end
end
local again=OF.util.asks(OF.music,"play_again")and OF.music.play_again()
if not again and was~=OF.music.worn_bank()and OF.util.asks(OF.music,"replay_level")then
OF.music.replay_level()
end
return true
end
do
local ew=160
local hj=512
local h0=8
local gQ=1
local ag=0
function modifiers.forget_momentum()
ag=0
return true
end
function modifiers.momentum_held()
return ag
end
function modifiers.momentum_note()
if modifiers.level("momentum")<=0 then return nil end
return OF.lang.t("No top of any kind - brake to be rid of what you built.")
end
local f8=48/32
function modifiers.quick_note()
if modifiers.setting("quick","speed",1)<=f8 then
return nil
end
return OF.lang.t("Past this a plain run is capped - it tells in the air.")
end
local dW=30
local gc=0.72
local k3=1.8
function modifiers.quick_speed(m)
if modifiers.level("quick")<=0 then return nil end
local flat=modifiers.setting("quick","speed",nil)
if flat~=nil then return flat end
local nB=modifiers.setting("quick","pocket",0)
if nB==0 then return nil end
local coins=tonumber(m~=nil and m.numCoins or nil)or 0
if coins<0 then coins=0 end
if coins>dW then coins=dW end
local share=coins/dW
if nB<0 then share=1-share end
return gc+(k3-gc)*share
end
function modifiers.hold_momentum(m)
if m==nil or m.playerIndex~=0 then return false end
if modifiers.level("momentum")<=0 then return false end
if not OF.util.can_play(0)then
ag=0
return false
end
local now=tonumber(m.forwardVel)or 0
if OF.util.stopping(m)or now<0 then
ag=0
return false
end
local still=type(ACT_FLAG_STATIONARY)=="number"
and OF.util.has_flag(m.action or 0,ACT_FLAG_STATIONARY)
local oZ=type(ACT_FLAG_AIR)~="number"or not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
if still or(oZ and now<gQ)then
ag=0
return false
end
if(tonumber(m.intendedMag)or 0)<=h0 then
ag=math.max(0,now)
return false
end
if now>ag then ag=now end
local q5=modifiers.setting("momentum","gain",0)
if q5>0 then
ag=ag+q5
end
return OF.util.speed_up(m,ag,true)
end
local aT=0
modifiers.TECH_FRAMES=20
local ct=false
local function jE(m)
if m==nil or m.action==nil then return false end
if not OF.util.asks(OF.cheats,"is_knockback")then return false end
return OF.cheats.is_knockback(m.action)==true
end
local function i2(m)
if m==nil or m.playerIndex~=0 then return end
if modifiers.level("tech")<=0 then
aT=0
return
end
if not jE(m)then
aT=0
return
end
if aT==0 then
ct=(tonumber(m.forwardVel)or 0)<0
end
aT=aT+1
end
hook_event(HOOK_MARIO_UPDATE,i2,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
function modifiers.hit_frames()
return aT
end
function modifiers.tech_out(m)
if m==nil or m.playerIndex~=0 then return false end
if modifiers.level("tech")<=0 then return false end
local window=modifiers.TECH_FRAMES
if not OF.util.can_play(0)then return false end
if not jE(m)then return false end
if aT>window then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
if not OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then return false end
local o_=ACT_FORWARD_ROLLOUT
if ct then o_=ACT_BACKWARD_ROLLOUT end
if o_==nil then return false end
local arg=0
if OF.moves~=nil and OF.moves.ARG~=nil then
arg=ct and OF.moves.ARG.kip or OF.moves.ARG.tech
end
set_mario_action(m,o_,arg)
aT=0
return true
end
function modifiers.forget_the_hit()
aT=0
ct=false
return true
end
local f_=false
local function jF(m,o0,qq)
if o0==STEP_TYPE_GROUND then return perform_ground_step(m)end
return perform_air_step(m,qq)
end
function modifiers.carve_step(m,bk,lz)
if f_ then return nil end
if m==nil or m.playerIndex~=0 then return nil end
if bk~=STEP_TYPE_GROUND and bk~=STEP_TYPE_AIR then return nil end
if modifiers.level("momentum")<=0 then return nil end
if not OF.util.can_play(0)then return nil end
if m.action==ACT_FLYING then return nil end
if OF.util.asks(OF.cheats,"owns_step")and OF.cheats.owns_step(m)then
return nil
end
local eX=m.vel
if eX==nil then return nil end
local vx=tonumber(eX.x)or 0
local vz=tonumber(eX.z)or 0
if bk==STEP_TYPE_GROUND then
local before=tonumber(m.forwardVel)or 0
if before>0 and OF.util.speed_up(m,ag,true)then
local ratio=((tonumber(m.forwardVel)or before)/before)
vx,vz=vx*ratio,vz*ratio
eX.x,eX.z=vx,vz
m.slideVelX=(tonumber(m.slideVelX)or 0)*ratio
m.slideVelZ=(tonumber(m.slideVelZ)or 0)*ratio
end
end
local flat=math.sqrt(vx*vx+vz*vz)
if not(flat>ew)then return nil end
local parts
if flat>ew*hj then
parts=hj
else
parts=math.ceil(flat/ew)
end
local jm=1/parts
local s1=tonumber(eX.y)or 0
local q6=tonumber(m.peakHeight)
local fg=nil
local h1=false
local h2=0
f_=true
while h2<parts-1 do
eX.x,eX.z=vx*jm,vz*jm
if bk==STEP_TYPE_AIR then eX.y=0 end
local ex=jF(m,bk,lz)
h2=h2+1
if bk==STEP_TYPE_GROUND then
if ex==GROUND_STEP_LEFT_GROUND
or ex==GROUND_STEP_HIT_WALL_STOP_QSTEPS then
fg=ex
h1=true
break
end
else
if ex~=AIR_STEP_NONE then fg=ex end
if ex==AIR_STEP_LANDED or ex==AIR_STEP_GRABBED_LEDGE
or ex==AIR_STEP_GRABBED_CEILING
or ex==AIR_STEP_HIT_LAVA_WALL then
h1=true
break
end
end
end
eX.x,eX.z=vx*jm,vz*jm
if bk==STEP_TYPE_AIR then
eX.y=s1
if q6~=nil then m.peakHeight=q6 end
end
if fg==nil then
f_=false
return nil
end
if not h1 then
local q7=jF(m,bk,lz)
if q7~=AIR_STEP_NONE then fg=q7 end
end
f_=false
return fg
end
hook_event(HOOK_BEFORE_PHYS_STEP,modifiers.carve_step,{group="FREE",lend="of_modifiers.lua"})
end
function modifiers.softland_clears_the_fall()
return modifiers.level("softland")>0
end
function modifiers.covers_cheat(key)
return true
end
do
local k4=0x1A
local dv=0x100
local hk=0x880
function modifiers.invert_water_note()
if modifiers.level("invertwater")<=0 then return nil end
if am()then
return OF.lang.t("The round owns the water - this is standing down.")
end
if ay()then return nil end
return OF.lang.t("No water here to breathe - only air, and it drowns.")
end
function modifiers.hold_invert_water(m)
if m==nil or m.playerIndex~=0 then return false end
if modifiers.level("invertwater")<=0 then return false end
if am()then return false end
if not OF.util.can_play(0)then return false end
local hl=tonumber(m.health)or 0
if hl<dv then return false end
if(tonumber(m.hurtCounter)or 0)~=0 then return false end
if(tonumber(m.healCounter)or 0)~=0 then return false end
if OF.util.has_flag(m.input or 0,INPUT_IN_POISON_GAS)then return false end
if OF.util.has_flag(m.flags or 0,MARIO_METAL_CAP)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_INTANGIBLE)then return false end
if bR(m.action or 0)==ACT_GROUP_CUTSCENE then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then
if hl>=hk then return false end
m.health=math.min(hk,hl+k4)
return true
end
local s2=modifiers.setting("invertwater","drain",1)
local left=hl-s2
if left<dv then
left=dv-1
modifiers.drownedInAir=true
end
m.health=left
return true
end
local cT={}
if ACT_STANDING_DEATH~=nil then cT[ACT_STANDING_DEATH]=true end
if ACT_DEATH_ON_BACK~=nil then cT[ACT_DEATH_ON_BACK]=true end
if ACT_DEATH_ON_STOMACH~=nil then cT[ACT_DEATH_ON_STOMACH]=true end
function modifiers.air_death(m,q8)
if m==nil or m.playerIndex~=0 then return nil end
if modifiers.drownedInAir~=true then return nil end
if(tonumber(m.health)or 0)>=dv or modifiers.level("invertwater")<=0 then
modifiers.drownedInAir=false
return nil
end
if cT[q8]~=true or ACT_SUFFOCATION==nil then return nil end
modifiers.drownedInAir=false
return ACT_SUFFOCATION
end
end
function modifiers.tally_coin(m,o,jG)
if m==nil or m.playerIndex~=0 then return false end
if jG~=INTERACT_COIN then return false end
local lA=modifiers.setting("budget","coin",nil)
if lA==nil or o==nil then return false end
modifiers.refund_press(OF.util.coin_worth(o)*lA)
return true
end
do
local pR={
aggression={"camera_config_get_aggression","camera_config_set_aggression"},
pan={"camera_config_get_pan_level","camera_config_set_pan_level"},
decel={"camera_config_get_deceleration","camera_config_set_deceleration"},
sensitivity={"camera_config_get_x_sensitivity","camera_config_set_x_sensitivity"},
sensitivityY={"camera_config_get_y_sensitivity","camera_config_set_y_sensitivity"},
centering={"camera_config_get_centering","camera_config_enable_centering"},
collision={"camera_config_is_collision_enabled","camera_config_enable_collisions"},
invertX={"camera_config_is_x_inverted","camera_config_invert_x"},
invertY={"camera_config_is_y_inverted","camera_config_invert_y"},
analog={"camera_config_is_analog_cam_enabled","camera_config_enable_analog_cam"},
dpad={"camera_config_is_dpad_enabled","camera_config_enable_dpad"},
mouse={"camera_config_is_mouse_look_enabled","camera_config_enable_mouse_look"},
}
modifiers.camHeld=modifiers.camHeld or setmetatable({},{
__index=function(_,dial)
return OF.util.setting_was("cam."..tostring(dial))
end,
})
local gd="modifiers"
function modifiers.lend_camera(dial,value)
local pair=pR[dial]
if pair==nil then return false end
return OF.util.lend_setting("cam."..dial,gd,
pair[1],pair[2],value)
end
function modifiers.return_camera(dial)
local pair=pR[dial]
if pair==nil then return false end
if OF.util.setting_was("cam."..dial)==nil then return true end
if OF.util.binding(pair[2])==nil then return false end
return OF.util.return_setting("cam."..dial,gd)
end
end
do
function modifiers.round_refuses_camera(mode)
if mode~=CAMERA_MODE_BOSS_FIGHT or CAMERA_MODE_BOSS_FIGHT==nil then return false end
local tX=OF.gamemodes
if tX==nil or type(tX.state)~="function"then return false end
local uN=tX.state()
if uN~=tX.ACTIVE and uN~=tX.COUNTDOWN then return false end
local tx=type(tX.current)=="function"and tX.current()or nil
if tx==nil or tx.bossCamera==true then return false end
local GR=OF.groups
if GR~=nil and type(GR.round_here)=="function"and not GR.round_here()then return false end
return true
end
function modifiers.camera_mode_refused(mode)
return modifiers.round_refuses_camera(mode)
end
hook_event(HOOK_ON_SET_CAMERA_MODE,function(c,mode,frames)
if modifiers.camera_mode_refused(mode)then return false end
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.round_camera_frame()
local m=gMarioStates[0]
local c=m~=nil and m.area~=nil and m.area.camera or nil
if c==nil or not modifiers.round_refuses_camera(c.mode)then return false end
if set_camera_mode==nil or CAMERA_MODE_FREE_ROAM==nil then return false end
set_camera_mode(c,CAMERA_MODE_FREE_ROAM,1)
return true
end
hook_event(HOOK_UPDATE,function()modifiers.round_camera_frame()end,{group="FREE",lend="of_modifiers.lua"})
end
do
modifiers.camHeld=modifiers.camHeld or{}
function modifiers.wear_camdrive(on)
if not on then
local a=modifiers.return_camera("analog")
local b=modifiers.return_camera("dpad")
local c=modifiers.return_camera("mouse")
return a and b and c
end
local nC=modifiers.setting("camdrive","analog",nil)
local q9=modifiers.setting("camdrive","dpad",nil)
local pS=modifiers.setting("camdrive","mouse",nil)
local ok=true
if nC~=nil then ok=modifiers.lend_camera("analog",nC)and ok end
if q9~=nil then ok=modifiers.lend_camera("dpad",q9)and ok end
if pS~=nil then ok=modifiers.lend_camera("mouse",pS)and ok end
return ok
end
end
do
function modifiers.hold_breathe()
if OF.util.binding("set_fov_shake")==nil then return false end
if modifiers.level("breathe")<=0 then return false end
if not OF.util.can_play(0)then return false end
local amp=modifiers.setting("breathe","amp",nil)
local speed=modifiers.setting("breathe","speed",nil)
if amp==nil then return false end
OF.util.optional("set_fov_shake",nil,amp,30,speed)
return true
end
end
do
local iu,ed,ey=nil,nil,nil
hook_event(HOOK_ON_CLEAR_AREAS,function()
iu,ed,ey=nil,nil,nil
end,{group="FREE",lend="of_modifiers.lua"})
local function dw(m)
if m==nil or m.pos==nil then return nil end
if not OF.util.asks(OF.ground,"counted")
or not OF.util.asks(OF.ground,"lowest")
or not OF.util.asks(OF.ground,"highest")then
return nil
end
local counted=OF.ground.counted()
iu=counted
ed,ey=OF.ground.lowest(),OF.ground.highest()
if type(ed)~="number"or type(ey)~="number"then
return nil
end
local ra=ey-ed
if ra<1 then return nil end
local here=tonumber(m.pos.y)
if here==nil then return nil end
local gR=(here-ed)/ra
if gR<0 then return 0 end
if gR>1 then return 1 end
return gR
end
modifiers.height_fraction=dw
modifiers.pitchSwing=modifiers.pitchSwing or nil
function modifiers.hold_pitch(m)
local low=modifiers.setting("pitch","low",nil)
local high=modifiers.setting("pitch","high",nil)
if low==nil or high==nil then
modifiers.pitchSwing=nil
return false
end
local jH=dw(m)
if jH==nil then
modifiers.pitchSwing=nil
return false
end
modifiers.pitchSwing=low+(high-low)*jH
return true
end
local fh=false
modifiers.CANCEL_SOUND=15<<28
function modifiers.pitch_for(iv,pos,pT)
if fh then return nil end
if type(iv)~="number"then return nil end
local scale=modifiers.setting("pitch","freq",nil)
if scale==nil and modifiers.setting("pitch","low",nil)~=nil then
scale=modifiers.pitchSwing
end
if pT~=nil then scale=(scale or 1)*pT end
if scale==nil then return nil end
if OF.util.binding("play_sound_with_freq_scale")==nil then return nil end
fh=true
modifiers.inReplay=true
OF.util.optional("play_sound_with_freq_scale",nil,iv,pos,scale)
fh=false
modifiers.inReplay=false
return modifiers.CANCEL_SOUND
end
end
modifiers.ROW_RANK="twists"
modifiers.GROUPS={
{home="body",name="The speed you carry",
help="how fast everybody moves, whose speed it is and whether the ground may ask any of it back",
keys={"quick","momentum","fastest"}},
{home="harsh",name="A level that fights back",tail="rules",
help="a floor that burns, a level under water, bad air, and a course that turns on you",
keys={"lava","quicksand","water","invertwater","shellswim","floorwater"}},
{home="ground",name="What the floor does",
help="how slippery every floor is, what a footstep sounds like, and floors that throw you up",
keys={"floor","steps","trampoline"}},
{home="visuals",name="Light & air",ordered=true,
help="its light and its shadow, the dark, the sun and the fog",
keys={"shading","flat","dark","sun","fog"}},
{home="visuals",name="Lights and players",tail="lightshow",ordered=true,
help="a lamp on every player, B3313 lighting, and the disco light show",
keys={"lantern","b3313"}},
{home="visuals",name="The sky and the weather",ordered=true,
help="which sky, its colour and brightness, and what falls out of it",
keys={"night","customsky","skycolour","skybright","snow"}},
{home="visuals",name="The textures",
help="which picture is on the walls, and whether it moves",
keys={"texshuffle","texswap","paintswap","texscroll","texpace"},tail="texedit"},
{home="shapes",name="How a body carries itself",
help="what everybody's face is doing, how they stand and what comes off them",
keys={"face","posture","trail","anim"}},
{home="harsh",name="What you may press",tail="rules",tailHome="press",
help="which moves and which buttons exist at all, how late a press may arrive, and a mirrored world",
keys={"learn","budget","buttons","controls","mirror","delay"}},
{home="controls",name="The stick, and an early press",
help="the plastic under your thumb, what moves the camera, and a press that arrives before it can count",
keys={"gate","deadzone","saturate","camdrive","buffer"}},
{home="controls",name="What a ground pound does",
help="what a landing sets off under your feet, and how it has to be dodged",
keys={"cluster","wave","shove"}},
{home="harsh",name="The camera fights you",
help="where the camera sits, how it shakes and swells, how much of the screen you get, and the horizon",
keys={"view","quake","breathe","blinders","horizon"}},
{home="music",name="What the lobby sounds like",
help="the voices, the level's noises and how high everybody sounds",
keys={"voice","quiet","pitch"}},
{home="music",name="Vanilla music",
help="the game's own tracks and what bends them: speed, keys, pitch and instruments",
keys={"mspeed","mkeys","mpitch","bank"},
tail="studio",reset="Reset vanilla music",
resetHelp="speed, keys, pitch and instruments back to the track's own - for Mod+ the lobby's too"},
{home="music",late=true,name="Custom music",
help="the imported tracks, and what bends a recording: tape speed, volume and play once",
keys={"rtape","rvolume","rloop"},
tail="studio",reset="Reset custom music",
resetHelp="tape speed, MP3/OGG volume and play once back to the recording's own - for Mod+ the lobby's too"},
{home="harsh",name="Water",
help="walk on the bottom of the water as if it were air, and swim where there is none",
keys={"dry","swim"}},
}
modifiers.HOMELESS={
demon="its own page, Green Demon, beside Chaos and the Randomizer",
clones="its own page, Cosmic Clones, beside the Green Demon's",
spray="its own page, Spray paint, beside the Cosmic Clones'",
gravityswap="its own page, Gravity Swap, on the Twists door",
autograv="drawn on World physics > Gravity beside Gravity Swap",
lowgrav="drawn as the cheat of the same name (his third playtest list §18)",
giant="drawn as the cheat of the same name (his third playtest list §18)",
softland="lent by a game mode's level dress; no row of its own any more",
coinhit="drawn on Difficulty beside Coins bite (of_harsh)",
cloud="drawn on Powerups beside the propeller (of_panel give_catalogue_rows)",
charbox="drawn on Powerups right after the cloud (of_panel give_catalogue_rows)",
tiny="drawn as the cheat of the same name (his third playtest list §18)",
tech="drawn on the Controls editor under Moves nobody taught you (MV3 1028)",
wallboost="drawn on World physics > Walls and edges under the level's own walls",
rubberwalls="drawn on World physics > Walls and edges beside Walls launch you up",
overlay="drawn on Visuals under The screen, after the dials (MV2 1203)",
overlaystrength="drawn on Visuals under The screen, after the overlay (MV3 1203)",
}
modifiers.UNGROUPED="Everything else"
function modifiers.grouped(home)
local where={}
for index,group in ipairs(modifiers.GROUPS)do
for _,key in ipairs(group.keys)do where[key]=index end
end
local ee={}
for index=1,#modifiers.GROUPS do ee[index]={}end
local rest={}
for _,entry in ipairs(modifiers.LIST)do
local index=where[entry.key]
if index==nil then
if modifiers.HOMELESS[entry.key]==nil then
table.insert(rest,entry)
end
else
table.insert(ee[index],entry)
end
end
for index,group in ipairs(modifiers.GROUPS)do
if group.ordered then
local o1={}
for at,key in ipairs(group.keys)do o1[key]=at end
table.sort(ee[index],function(a,b)return o1[a.key]<o1[b.key]end)
end
end
local out={}
for index,group in ipairs(modifiers.GROUPS)do
if#ee[index]>0 and(home==nil or group.home==home)then
table.insert(out,{name=group.name,tail=group.tail,tailHome=group.tailHome,
head=group.head,reset=group.reset,resetHelp=group.resetHelp,
late=group.late,
says=group.says,help=group.help,
entries=ee[index]})
end
end
if home==nil and#rest>0 then
table.insert(out,{name=modifiers.UNGROUPED,
help="modifiers no heading has claimed yet",
entries=rest})
end
return out
end
function modifiers.homes()
local rc,out={},{}
for _,group in ipairs(modifiers.GROUPS)do
if group.home~=nil and not rc[group.home]then
rc[group.home]=true
table.insert(out,group.home)
end
end
return out
end
modifiers.BY_KEY={}
modifiers.BY_ID={}
modifiers.RETIRED={
fisheye="Fisheye",fe="Fisheye",
camlag="The camera drags",cg="The camera drags",
near="How close you can see",np="How close you can see",
camaggr="How hard the camera chases",cq="How hard the camera chases",
campan="How far the camera leads",cn="How far the camera leads",
camdrag="How the camera stops",cd="How the camera stops",
camwall="The camera goes through walls",cw="The camera goes through walls",
camcentre="The camera never re-centres",cr="The camera never re-centres",
camlock="The level's own cameras",cz="The level's own cameras",
camangle="Nobody may switch camera style",cj="Nobody may switch camera style",
camstick="How fast the camera turns",ck="How fast the camera turns",
caminvert="The camera is inverted",ci="The camera is inverted",
look="A whole look",
wl="A whole look",
upsidedown="Upside down",
ud="Upside down",
nocoins="Coins cannot be picked up",
nc="Coins cannot be picked up",
nostomp="Nothing may be stomped",
ns="Nothing may be stomped",
nocarry="Nothing may be picked up",
ng="Nothing may be picked up",
nosigns="Signs and characters say nothing",
ni="Signs and characters say nothing",
nobreak="Nothing breaks",
nk="Nothing breaks",
nopoles="Poles cannot be held",
nz="Poles cannot be held",
nocaps="Caps cannot be picked up",
nq="Caps cannot be picked up",
starhome="Where a star you earned lands",
sx="Where a star you earned lands",
cards="Cards from stars",
ca="Cards from stars",
whirl="The water pulls",
wh="The water pulls",
carousel="The level turns",
ro="The level turns",
ridekb="Ride the hit",
kp="Ride the hit",
made="What everybody is made of",
mo="What everybody is made of",
lines="Who says what",
lw="Who says what",
coinhealth="A hit costs coins, not health",
ch="A hit costs coins, not health",
spared="Your own shockwave spares you",
sr="Your own shockwave spares you",
headhop="Hop off a head",
hh="Hop off a head",
squish="A stomp squashes a friend",
fq="A stomp squashes a friend",
bubbleup="Bubble up when you like",
bu="Bubble up when you like",
bubblecost="A bubble costs your power-up",
bp="A bubble costs your power-up",
kinstone="Kinstones",
kn="Kinstones",
owncloud="A cloud of your own",
oc="A cloud of your own",
mswitch="Track changes",
mw="Track changes",
rfade="Fades",
rf="Fades",
destruct="Destructible world",
tz="Destructible world",
softworld="Soft world",
jw="Soft world",
lobbylight="How everybody is lit",
lt="How everybody is lit",
ownlight="Everybody in their own light",
ow="Everybody in their own light",
glowlight="Light from fire and lava",
gx="Light from fire and lava",
shadow="Shadows",
sd="Shadows",
jelly="The paintings wobble",
jp="The paintings wobble",
disco="Disco",
dj="Disco",
fogdensity="Fog density",
fd="Fog density",
tint="The world's colour",
tn="The world's colour",
lavaline="The lava rises",
lk="The lava rises",
}
for _,entry in ipairs(modifiers.LIST)do
modifiers.BY_KEY[entry.key]=entry
if entry.id~=nil then modifiers.BY_ID[entry.id]=entry end
end
do
local si=modifiers.semitone_index
local MS={
[1]={mspeed=2},
[2]={mspeed=8},
[3]={mspeed=10},
[4]={mkeys=si(-12)},
[5]={mkeys=si(12)},
[6]={mkeys=si(5)},
[7]={mspeed=1},
[8]={mspeed=10},
[9]={mkeys=si(-12)},
[10]={mkeys=si(7)},
[11]={mspeed=9,mkeys=si(-7)},
[12]={mspeed=1,mkeys=si(-12)},
[13]={mspeed=11},
[14]={mspeed=12},
}
modifiers.MIGRATED={ms=MS,music=MS}
end
local function ge(name,level)
local map=modifiers.MIGRATED[name]
if map==nil then return nil end
return map[math.floor(tonumber(level)or 1)]or{}
end
local bW,nD,h3,pU,jI=0,nil,nil,nil,nil
function modifiers.active()
if jI==nil or pU~=bW then
pU=bW
jI=modifiers.parse(modifiers.text())
end
return jI
end
function modifiers.becomes(entry,level)
local levels=entry~=nil and entry.levels or nil
local step=type(level)=="number"and levels~=nil and levels[level]or nil
if step==nil or step.retired==nil or type(step.becomes)~="table"then return nil end
return step.becomes
end
local function o2(piece)
local key,level=string.match(piece,"^([^=]+)=(%d+)$")
if key==nil then key,level=piece,1 end
if modifiers.RETIRED[key]~=nil then return false end
local entry=modifiers.BY_KEY[key]or modifiers.BY_ID[key]
if entry==nil then return nil end
return entry,modifiers.stored_step(entry,math.max(1,math.min(
modifiers.step_count(entry),math.floor(tonumber(level)or 1))))
end
local function rd(piece,qr)
local found=nil
local at=1
while at<=#piece do
local id,digits,after=string.match(piece,"^(%a%a)(%d*)()",at)
found=found or{}
if id~=nil and modifiers.RETIRED[id]~=nil then
at=after
elseif id~=nil and modifiers.MIGRATED[id]~=nil then
for k,v in pairs(ge(id,digits~=""and digits or 1))do
found[k]=v
end
at=after
else
if id==nil or modifiers.BY_ID[id]==nil then return nil end
local entry=modifiers.BY_ID[id]
local raw=math.max(1,math.min(modifiers.step_count(entry),
math.floor(tonumber(digits)or 1)))
if not qr then
for _,other in ipairs(entry.excludes or{})do found[other]=nil end
end
found[entry.key]=modifiers.stored_step(entry,raw)
for k,v in pairs(modifiers.becomes(entry,raw)or{})do found[k]=v end
at=after
end
end
return found
end
local function put(ty,key,level,raw)
local entry=modifiers.BY_KEY[key]
if not raw then
for _,other in ipairs(entry~=nil and entry.excludes or{})do ty[other]=nil end
end
ty[key]=level
end
function modifiers.parse(jJ,rows)
local lB={}
if jJ==nil or jJ==""then return lB end
for piece in string.gmatch(jJ,"[^,]+")do
local name,raw=string.match(piece,"^([^=]+)=(%d+)$")
local moved=ge(name or piece,raw or 1)
local entry,level=nil,nil
if moved==nil then entry,level=o2(piece)end
if moved~=nil then
for k,v in pairs(moved)do put(lB,k,v,rows)end
elseif entry==false then
elseif entry~=nil then
if level>0 then put(lB,entry.key,level,rows)end
local key,raw=string.match(piece,"^([^=]+)=(%d+)$")
raw=math.floor(tonumber(raw)or 1)
for k,v in pairs(modifiers.becomes(entry,raw)or{})do
if v>0 then put(lB,k,v,rows)end
end
else
local run=rd(piece,rows)
if run~=nil then
for key,at in pairs(run)do
if at>0 then put(lB,key,at,rows)end
end
end
end
end
return lB
end
function modifiers.step_count(entry)
if entry==nil then return 1 end
if entry.levels==nil then return 1 end
return#entry.levels
end
function modifiers.stored_step(entry,level)
local levels=entry~=nil and entry.levels or nil
local step=type(level)=="number"and levels~=nil and levels[level]or nil
if step~=nil and step.retired~=nil and step.lands==0 then return 0 end
if step~=nil and step.retired~=nil and type(step.lands)=="number"
and step.lands>0 then
return modifiers.live_step(entry,step.lands)
end
return modifiers.live_step(entry,level)
end
function modifiers.live_step(entry,level)
if type(level)~="number"or level<=0 then return level end
local levels=entry~=nil and entry.levels or nil
if levels==nil then return level end
local n=#levels
local at=level
for _=1,n do
local step=levels[at]
if step~=nil and step.name~=nil and step.retired==nil then
return at
end
at=at+1
if at>n then return 0 end
end
return level
end
local function fi(key)
if not OF.util.asks(OF.rules,"step")then return 0 end
return OF.rules.step(key)
end
local function fj(key,field,fallback)
if not OF.util.asks(OF.rules,"step_setting")then return fallback end
return OF.rules.step_setting(key,field,fallback)
end
modifiers.room_step=fi
modifiers.room_setting=fj
modifiers.LOBBY_ONLY={
lowgrav="set as a cheat - your own box is on its cheat row",
giant="set as a cheat - your own box is on its cheat row",
tiny="set as a cheat - your own box is on its cheat row",
water="the level has one water line - the whole lobby shares it",
cluster="your pounds still reach everybody else - this one is the lobby's",
wave="one wave, on every screen at once - the engine draws it for the lobby",
lava="one floor, and it burns for the whole lobby or for nobody",
demon="one demon, coming after whoever in the lobby it can reach",
}
function modifiers.can_be_mine(key)
if modifiers.BY_KEY[key]==nil then return false end
return modifiers.LOBBY_ONLY[key]==nil
end
function modifiers.lobby_only_why(key)
return modifiers.LOBBY_ONLY[key]
end
modifiers.mine=modifiers.mine or{}
modifiers.mineLevel=modifiers.mineLevel or{}
function modifiers.mine_level(key)
local entry=modifiers.BY_KEY[key]
if entry==nil then return 1 end
return OF.util.clamp(math.floor(modifiers.mineLevel[key]or 1),1,
modifiers.step_count(entry))
end
function modifiers.mine_state(key)
if not modifiers.can_be_mine(key)then return nil end
local held=modifiers.mine[key]
if held==nil then return nil end
local dA=modifiers.active()[key]
if held==false then
if dA==nil or dA<=0 then return nil end
return false
end
local entry=modifiers.BY_KEY~=nil and modifiers.BY_KEY[key]or nil
local steps=entry~=nil and modifiers.step_count(entry)or 1
if steps<=1 and dA~=nil and dA==modifiers.mine_level(key)then
return nil
end
return true
end
function modifiers.mine_any()
for key in pairs(modifiers.mine)do
if modifiers.mine_state(key)~=nil then return true end
end
return false
end
modifiers.ROUND_KEY="ofRoundMods"
do
local lC,gS=nil,nil
function modifiers.round_text()
local text=gGlobalSyncTable[modifiers.ROUND_KEY]
if type(text)~="string"then return""end
return text
end
function modifiers.round_set()
local text=modifiers.round_text()
if gS==nil or lC~=text then
lC=text
gS=modifiers.parse(text)
end
return gS
end
end
function modifiers.round_level(key)
return modifiers.round_set()[key]or 0
end
function modifiers.round_dress_misses_here()
local tz=OF.groups
if tz~=nil and type(tz.mine)=="function"and tz.PRACTICE~=nil and tz.mine()==tz.PRACTICE then
return true
end
if tz==nil or type(tz.in_run)~="function"or not tz.in_run()then return false end
local M=OF.gamemodes
local tA=M~=nil and type(M.current)=="function"and M.current()or nil
if tA~=nil and type(M.contract_value)=="function"and M.contract_value(tA,"group")=="RUN"then
return false
end
return true
end
function modifiers.round_holds()
return not OF.groups.free_here()
end
function modifiers.select_holds()
if not OF.util.asks(OF.venues,"mood_held")then return false end
return OF.venues.mood_held()==true
end
modifiers.visualsKeys=nil
function modifiers.on_visuals(key)
if modifiers.visualsKeys==nil then
modifiers.visualsKeys={}
for _,group in ipairs(modifiers.GROUPS or{})do
if group.home=="visuals"then
for _,k in ipairs(group.keys or{})do modifiers.visualsKeys[k]=true end
end
end
end
return modifiers.visualsKeys[key]==true
end
modifiers.RUN_DRAWN={night=true,sun=true,bank=true}
modifiers.QUIET_LONG={night=true,sun=true,bank=true,mirror=true}
modifiers.QUIET_VERIFY=false
modifiers.quietWrong=0
modifiers.QUIET_NONE={}
function modifiers.quiet_keys()
if modifiers.round_holds()then return modifiers.round_set()end
if next(modifiers.mine)~=nil or next(modifiers.active())~=nil
or next(modifiers.round_set())~=nil then
return nil
end
if modifiers.placeVisuals~=nil and next(modifiers.placeVisuals)~=nil then return nil end
return modifiers.QUIET_NONE
end
function modifiers.quiet_scoped(fn)
return function(m,...)
local was=modifiers.quietNow
local keys=modifiers.quiet_keys()
if keys~=nil and modifiers.QUIET_VERIFY then
modifiers.quietNow=keys
local fast={}
for _,entry in ipairs(modifiers.LIST)do fast[entry.key]=(modifiers.in_force(entry.key))end
modifiers.quietNow=nil
for _,entry in ipairs(modifiers.LIST)do
if(modifiers.in_force(entry.key))~=fast[entry.key]then
modifiers.quietWrong=modifiers.quietWrong+1
keys=nil
end
end
end
modifiers.quietNow=keys
local ok,a,b=pcall(fn,m,...)
modifiers.quietNow=was
if not ok then error(a,0)end
return a,b
end
end
modifiers.FORCE_VERIFY=false
modifiers.forceVersion=0
modifiers.forceMisses=0
modifiers.forceMissKey=nil
modifiers.forceHits=0
modifiers.forceChecks=0
function modifiers.force_moved()
modifiers.forceVersion=modifiers.forceVersion+1
end
do
local function b4(entry,key,dX)
local drawn=nil
if modifiers.RUN_DRAWN[key]and OF.rando~=nil
and type(OF.rando.layer_level)=="function"then
drawn=OF.rando.layer_level(key)
end
local jK=modifiers.placeVisuals~=nil and modifiers.placeVisuals[key]or nil
local jn=nil
if not dX and OF.speedrun~=nil and OF.speedrun.RACE_LAYER~=nil
and OF.speedrun.RACE_LAYER[key]and type(OF.speedrun.race_level)=="function"then
jn=OF.speedrun.race_level(key)
if jn~=nil and jn>0 then return jn,false,false end
end
if modifiers.mine[key]==nil and modifiers.active()[key]==nil
and modifiers.round_set()[key]==nil and drawn==nil and jK==nil then
return 0,false,"none"
end
local aF=not dX and modifiers.on_visuals(key)
if aF and modifiers.select_holds()then
return 0,false,"held"
end
if not dX and modifiers.round_holds()then
if modifiers.round_dress_misses_here()then return 0,false,aF end
return modifiers.round_level(key),false,aF
end
local state=modifiers.mine_state(key)
if state==true then return modifiers.mine_level(key),true,aF end
if state==false then return 0,true,aF end
local level=modifiers.active()[key]
if level~=nil then
local jL=entry.excludes
if jL~=nil then
for _,other in ipairs(jL)do
if modifiers.mine_state(other)==true then return 0,false,aF end
end
end
return level,false,aF
end
if drawn~=nil then return drawn,false,aF end
if jK~=nil then return jK,false,aF end
return 0,false,aF
end
local bX,jM,mh,lD=0,nil,nil,nil
local gen,lE,lF,lG,nE=0,nil,nil,nil,nil
local c6=nil
local ef,named={},{}
local nF,nG,pV,lH={},{},{},{}
local nH,nI,pW,lI={},{},{},{}
local iw,gf,aV,ez={},{},0,0
local function nJ()
local L,V=OF.groups,OF.venues
return tostring(modifiers.active)..tostring(modifiers.round_set)
..tostring(modifiers.round_holds)..tostring(modifiers.mine_state)
..tostring(modifiers.mine_level)..tostring(modifiers.select_holds)
..tostring(modifiers.round_level)..tostring(modifiers.can_be_mine)
..tostring(L~=nil and L.free_here or nil)
..tostring(V~=nil and V.mood_held or nil)
..tostring(modifiers.mine)..tostring(modifiers.mineLevel)
end
local function jN()
local sync,ver=OF.syncChanges or 0,modifiers.forceVersion
if sync~=jM or ver~=mh then
jM,mh=sync,ver
bX=bX+1
end
if modifiers.FORCE_VERIFY then
local tB=nJ()
if tB~=lD then
lD=tB
bX=bX+1
end
end
return bX
end
local function current(frame)
local modes=OF.gamemodes
local place=OF.syncChanges or 0
local early=modes~=nil and modes.goneEarly or false
if frame~=lE or bX~=nE or place~=lF or early~=lG then
lE,nE,lF,lG=frame,bX,place,early
gen=gen+1
aV=0
end
return gen
end
local function nK(key,k5)
local level,mine,rf
if k5 then level,mine,rf=nI[key],pW[key],lI[key]
else level,mine,rf=nG[key],pV[key],lH[key]end
if rf and modifiers.select_holds()then return 0,false end
return level,mine
end
local function shadow(entry,key,gg,level,mine)
local mi,ix=b4(entry,key,gg)
if mi~=level or ix~=mine then
modifiers.forceMisses=modifiers.forceMisses+1
modifiers.forceMissKey=tostring(key)..(gg and" (round out)"or"")
..": kept "..tostring(level)..", fresh "..tostring(mi)
end
return mi,ix
end
function modifiers.in_force(key,av)
local entry=modifiers.BY_KEY[key]
if entry==nil then return fi(key),false end
local quiet=modifiers.quietNow
local long=modifiers.QUIET_LONG[key]
if quiet~=nil and not av and quiet[key]==nil and not long then
return 0,false
end
if long or c6~=nil then
if c6~=nil and get_global_timer()~=c6 then c6=nil end
local level,mine=b4(entry,key,av)
return level,mine
end
if OF.syncChanges~=jM or modifiers.forceVersion~=mh
or modifiers.FORCE_VERIFY then
jN()
end
local tY=bX
if ef[key]==tY and not named[key]then
modifiers.forceHits=modifiers.forceHits+1
if modifiers.FORCE_VERIFY then return shadow(entry,key,av,0,false)end
return 0,false
end
local frame=get_global_timer~=nil and get_global_timer()or nil
if frame==nil then
local level,mine=b4(entry,key,av)
return level,mine
end
local g=current(frame)
local nL=av and nH or nF
if ef[key]==tY and nL[key]==g then
modifiers.forceHits=modifiers.forceHits+1
local level,mine=nK(key,av)
if modifiers.FORCE_VERIFY then return shadow(entry,key,av,level,mine)end
return level,mine
end
local level,mine,nM=b4(entry,key,av)
ef[key],named[key]=tY,nM~="none"
if nM=="none"or nM=="held"then return level,mine end
if av then nI[key],pW[key],lI[key]=level,mine,nM
else nG[key],pV[key],lH[key]=level,mine,nM end
nL[key]=g
aV=aV+1
iw[aV],gf[aV]=key,av==true
return level,mine
end
function modifiers.in_force_long(key,k6)
local entry=modifiers.BY_KEY[key]
if entry==nil then return fi(key),false end
local level,mine=b4(entry,key,k6)
return level,mine
end
modifiers.FORCE_CHECK_EVERY=30
function modifiers.force_selfcheck()
local frame=get_global_timer~=nil and get_global_timer()or nil
if frame==nil or frame%modifiers.FORCE_CHECK_EVERY~=0 then return nil end
local uO=jN()
local g=current(frame)
local key,cu,level,mine=nil,false,nil,nil
if aV>0 then
ez=ez%aV+1
key,cu=iw[ez],gf[ez]
local rg=cu and nH or nF
if rg[key]~=g or ef[key]~=uO then return nil end
level,mine=nK(key,cu)
else
local list=modifiers.LIST
for _=1,#list do
ez=ez%#list+1
local k=list[ez].key
if ef[k]==uO and not named[k]then key=k break end
end
if key==nil then return nil end
level,mine=0,false
end
modifiers.forceChecks=modifiers.forceChecks+1
local pX,nN=modifiers.in_force_long(key,cu)
if pX==level and nN==mine then return true end
modifiers.forceMisses=modifiers.forceMisses+1
modifiers.forceMissKey=tostring(key)
modifiers.force_moved()
c6=frame
if OF.record_fault~=nil then
OF.record_fault("modifier cache","kept a stale answer for "..tostring(key)
.." (kept "..tostring(level)..", fresh "..tostring(pX)..")")
end
return false
end
end
function modifiers.level_is_yours(key)
local _,mine=modifiers.in_force(key)
return mine
end
function modifiers.suspended(key)
if not modifiers.round_holds()then return false end
return(modifiers.in_force(key,true))>0 and(modifiers.in_force(key))==0
end
function modifiers.settle_mine(key)
if modifiers.mine_state(key)==nil then
modifiers.mine[key]=nil
modifiers.mineLevel[key]=nil
modifiers.force_moved()
end
end
local function dB(key)
local entry=modifiers.BY_KEY[key]
for _,other in ipairs(entry~=nil and entry.excludes or{})do
if modifiers.mine[other]==true then
modifiers.mine[other]=nil
modifiers.mineLevel[other]=nil
modifiers.force_moved()
end
end
end
function modifiers.set_mine(key,state)
if modifiers.BY_KEY[key]==nil then return false,"No such modifier."end
if state==true then
local nO=OF.perms.lock_says("o."..tostring(key))
if nO~=nil then return false,nO end
end
if not modifiers.can_be_mine(key)then
return false,OF.lang.t(modifiers.LOBBY_ONLY[key])
end
if state==true and OF.quickslots~=nil and type(OF.quickslots.on_tick)=="function"then
local fine,why=OF.quickslots.on_tick(key)
if fine==false then return false,why end
end
if state==nil then
modifiers.mine[key]=nil
modifiers.mineLevel[key]=nil
else
modifiers.mine[key]=state==true
if state==true and modifiers.mineLevel[key]==nil then
modifiers.mineLevel[key]=1
end
end
modifiers.force_moved()
if state~=nil then
if state==true then dB(key)end
modifiers.settle_mine(key)
end
modifiers.mine_changed()
return true
end
function modifiers.set_mine_level(key,level)
local entry=modifiers.BY_KEY[key]
if entry==nil then return false,"No such modifier."end
if(tonumber(level)or 0)>0 then
local nP=OF.perms.lock_says("o."..tostring(key))
if nP~=nil then return false,nP end
end
if not modifiers.can_be_mine(key)then
return false,OF.lang.t(modifiers.LOBBY_ONLY[key])
end
if type(level)~="number"then return false,"That is not a setting."end
level=math.floor(level)
if level<=0 then return modifiers.set_mine(key,false)end
if level>modifiers.step_count(entry)then
return false,"That modifier does not go that far."
end
local live=modifiers.live_step(entry,level)
if live<=0 then return modifiers.set_mine(key,false)end
if modifiers.mine[key]~=true and OF.quickslots~=nil and type(OF.quickslots.on_tick)=="function"then
local fine,why=OF.quickslots.on_tick(key)
if fine==false then return false,why end
end
modifiers.mine[key]=true
modifiers.mineLevel[key]=live
modifiers.force_moved()
dB(key)
modifiers.settle_mine(key)
modifiers.mine_changed()
return true
end
function modifiers.clear_mine()
modifiers.mine={}
modifiers.mineLevel={}
modifiers.force_moved()
modifiers.mine_changed()
return true
end
function modifiers.level(key)
return(modifiers.in_force(key))
end
function modifiers.is_on(key)
return modifiers.level(key)>0
end
function modifiers.setting(key,field,fallback)
local entry=modifiers.BY_KEY[key]
if entry==nil then return fj(key,field,fallback)end
local level=modifiers.level(key)
if level<=0 then return fallback end
local levels=entry.levels
if not levels then return fallback end
local step=levels[level]
if step==nil then return fallback end
if step.own~=nil then
local free=modifiers.free_field(key,field)
if free~=nil then return free end
end
local value=step[field]
if value==nil then return fallback end
return value
end
function modifiers.custom_sky()
return modifiers.setting("customsky","dome",nil)
end
do
modifiers.COLOURS_KEY="ofColours"
modifiers.COLOUR_ACTION="modcolour"
modifiers.FREE_COLOURS={
{id="sl",key="shading",field="dir",title="The light's colour",door="+ Pick the light's colour",
rgb={255,215,160}},
{id="ss",key="shading",field="amb",title="The shadow's colour",door="+ Pick the shadow's colour",
rgb={70,80,130}},
{id="fg",key="fog",field="hue",title="The fog's colour",door="+ Pick the fog's colour",
rgb={150,152,160},presets={{name="grey",rgb={150,152,160}}}},
{id="ky",key="skycolour",field="tint",title="The sky's colour",door="+ Pick the sky's colour",
rgb={120,150,230}},
{id="dk",key="dark",field="light",title="The darkness's colour",
door="+ Pick the darkness's colour",rgb={120,136,200},scale=0.5},
}
modifiers.FREE_BY_ID={}
modifiers.FREE_ROWS={}
local eY={}
for _,eA in ipairs(modifiers.FREE_COLOURS)do
modifiers.FREE_BY_ID[eA.id]=eA
eY[eA.key.."."..eA.field]=eA
modifiers.FREE_ROWS[eA.key]=modifiers.FREE_ROWS[eA.key]or{}
table.insert(modifiers.FREE_ROWS[eA.key],eA.id)
end
local function h4(text)
if type(text)~="string"or not string.match(text,"^%x%x%x%x%x%x$")then return nil end
return{tonumber(string.sub(text,1,2),16),tonumber(string.sub(text,3,4),16),
tonumber(string.sub(text,5,6),16)}
end
local function bY(c)
local function b(v)return math.max(0,math.min(255,math.floor((tonumber(v)or 0)+0.5)))end
return string.format("%02X%02X%02X",b(c[1]),b(c[2]),b(c[3]))
end
function modifiers.colours_parse(text)
local out={}
if type(text)~="string"then return out end
for id,uP in string.gmatch(text,"(%a%a)(%x%x%x%x%x%x)")do
if modifiers.FREE_BY_ID[id]~=nil then out[id]=h4(uP)end
end
return out
end
function modifiers.colours_pack(tC)
local parts={}
for _,rh in ipairs(modifiers.FREE_COLOURS)do
local c=tC~=nil and tC[rh.id]or nil
if type(c)=="table"then parts[#parts+1]=rh.id..bY(c)end
end
return table.concat(parts)
end
function modifiers.colours_text()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[modifiers.COLOURS_KEY]or nil
return type(text)=="string"and text or""
end
local gT,lJ=nil,{}
function modifiers.room_colours()
local text=modifiers.colours_text()
if text~=gT then gT,lJ=text,modifiers.colours_parse(text)end
return lJ
end
function modifiers.room_colour(id)
local c=modifiers.room_colours()[id]
if c~=nil then return c end
local ri=modifiers.FREE_BY_ID[id]
return ri~=nil and ri.rgb or nil
end
modifiers.mineColours=modifiers.mineColours or{}
function modifiers.mine_colour(id)
return modifiers.mineColours[id]or modifiers.room_colour(id)
end
function modifiers.free_colour(id,mine)
if mine then return modifiers.mine_colour(id)end
return modifiers.room_colour(id)
end
local scaled={}
function modifiers.free_field(key,field)
local h5=eY[tostring(key).."."..tostring(field)]
if h5==nil then return nil end
local _,mine=modifiers.in_force(key)
local c=modifiers.free_colour(h5.id,mine==true)
if c==nil or h5.scale==nil then return c end
local out=scaled[h5.id]or{}
scaled[h5.id]=out
for i=1,3 do out[i]=math.floor((tonumber(c[i])or 0)*h5.scale+0.5)end
return out
end
function modifiers.own_stop(key)
local entry=modifiers.BY_KEY[key]
local first=nil
for at,step in ipairs(entry~=nil and entry.levels or{})do
if step.own~=nil then
if modifiers.walkable(entry,at)then return at end
first=first or at
end
end
return first
end
local function fk(key,level)
local entry=modifiers.BY_KEY[key]
local step=entry~=nil and type(level)=="number"and level>0 and(entry.levels or{})[level]or nil
return step~=nil and step.own~=nil
end
local iy={fog="50 percent"}
local function nQ(key)
local entry=modifiers.BY_KEY[key]
return(iy[key]~=nil and modifiers.stop_named(entry,iy[key]))or modifiers.own_stop(key)
end
local fl={}
function modifiers.colour_presets(id)
local jO=modifiers.FREE_BY_ID[id]
if jO==nil then return{}end
if fl[id]~=nil then return fl[id]end
local out,rj={},{}
local function add(name,c)
if type(name)~="string"or type(c)~="table"or rj[name]then return end
rj[name]=true
local k=jO.scale or 1
local tD={}
for i=1,3 do tD[i]=math.max(0,math.min(255,math.floor((tonumber(c[i])or 0)/k+0.5)))end
out[#out+1]={name=name,rgb=tD}
end
for _,p in ipairs(jO.presets or{})do add(p.name,p.rgb)end
local entry=modifiers.BY_KEY[jO.key]
for _,step in ipairs(entry~=nil and entry.levels or{})do
if step.retired==nil and step.own==nil then add(step.name,step[jO.field])end
end
fl[id]=out
return out
end
function modifiers.free_colours_moved()
gT=nil
if modifiers.level("shading")>0 then modifiers.wear_shading(true)end
if type(modifiers.repaint_sky)=="function"then pcall(modifiers.repaint_sky)end
if type(modifiers.write_fog_colour)=="function"then pcall(modifiers.write_fog_colour)end
if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
end
function modifiers.set_colour_here(mj,id,uQ)
if not OF.util.is_host()then return false,"Only the host sets these."end
if mj==nil then return false,"Who asked?"end
if OF.perms.tier(mj)<OF.perms.required(modifiers.ROW_RANK,mj)then
return false,"Your rank cannot do that."
end
local c=h4(tostring(uQ or""))
if modifiers.FREE_BY_ID[id]==nil or c==nil then return false,"That is not a colour."end
local tE=modifiers.colours_parse(modifiers.colours_text())
tE[id]=c
OF.util.publish(modifiers.COLOURS_KEY,modifiers.colours_pack(tE))
return true
end
function modifiers.publish_colours(text)
if not OF.util.is_host()then return false end
local nR=modifiers.colours_pack(modifiers.colours_parse(text))
OF.util.publish(modifiers.COLOURS_KEY,nR~=""and nR or nil)
return true
end
function modifiers.set_room_colour(id,r,g,b)
if modifiers.FREE_BY_ID[id]==nil then return false,"No such colour."end
if not OF.perms.can(modifiers.ROW_RANK)then return false,"Your rank cannot do that."end
local tF=bY({r,g,b})
if OF.util.is_host()then return modifiers.set_colour_here(0,id,tF)end
if OF.util.asks(OF.net,"host_does")then return OF.net.host_does(modifiers.COLOUR_ACTION,id,tF)end
return false,"No host to ask yet - try again in a second."
end
function modifiers.set_mine_colour(id,r,g,b)
if modifiers.FREE_BY_ID[id]==nil then return false,"No such colour."end
modifiers.mineColours[id]=h4(bY({r,g,b}))
modifiers.free_colours_moved()
return true
end
function modifiers.mine_colours_text()
local parts={}
for _,rk in ipairs(modifiers.FREE_COLOURS)do
local c=modifiers.mineColours[rk.id]
if c~=nil then parts[#parts+1]=rk.id.."="..tostring(tonumber(bY(c),16))end
end
return table.concat(parts,",")
end
function modifiers.put_mine_colours(text)
local done=0
for id,n in string.gmatch(tostring(text or""),"(%a%a)=(%d+)")do
n=tonumber(n)
if modifiers.FREE_BY_ID[id]~=nil and n~=nil and n>=0 and n<=0xFFFFFF then
modifiers.mineColours[id]={n//65536,(n//256)%256,n%256}
done=done+1
end
end
if done>0 then modifiers.free_colours_moved()end
return done
end
local function only(keys)
if keys==nil then return nil end
local out={}
for _,k in ipairs(keys)do out[k]=true end
return out
end
function modifiers.clear_mine_colours(keys)
local want=only(keys)
if want==nil then
modifiers.mineColours={}
else
for id in pairs(modifiers.mineColours)do
local rl=modifiers.FREE_BY_ID[id]
if rl~=nil and want[rl.key]then modifiers.mineColours[id]=nil end
end
end
modifiers.free_colours_moved()
return true
end
function modifiers.reset_room_colours(keys)
if not OF.perms.can(modifiers.ROW_RANK)then return false,"Your rank cannot do that."end
local want=only(keys)
local rm=modifiers.room_colours()
if OF.util.is_host()then
local kept={}
for id,c in pairs(rm)do
local rn=modifiers.FREE_BY_ID[id]
if want~=nil and rn~=nil and not want[rn.key]then kept[id]=c end
end
return modifiers.publish_colours(modifiers.colours_pack(kept))
end
local ok,why=true,nil
for _,fm in ipairs(modifiers.FREE_COLOURS)do
if(want==nil or want[fm.key])and rm[fm.id]~=nil
and bY(rm[fm.id])~=bY(fm.rgb)then
ok,why=modifiers.set_room_colour(fm.id,fm.rgb[1],fm.rgb[2],fm.rgb[3])
end
end
return ok,why
end
function modifiers.open_free_colour(id,lobby)
local c7=modifiers.FREE_BY_ID[id]
if c7==nil then return false,"No such colour."end
if not OF.util.asks(OF.cwheel,"open_screen")then return false,"The colour wheel is missing."end
if lobby and not OF.perms.can(modifiers.ROW_RANK)then return false,"Your rank cannot do that."end
local c=lobby and modifiers.room_colour(id)or modifiers.mine_colour(id)
local stop=nQ(c7.key)
return OF.cwheel.open_screen({
kind="wheel",rgb={c[1],c[2],c[3]},
title=OF.lang.fill(lobby and"@ - the lobby's"or"@ - your screen",OF.lang.t(c7.title)),
presets=modifiers.colour_presets(id),
keep=function(r,g,b)
if lobby then
local ok,why=modifiers.set_room_colour(id,r,g,b)
if ok and stop~=nil and not fk(c7.key,modifiers.room_stop(c7.key))then
ok,why=modifiers.set_level(c7.key,stop)
end
OF.util.report(ok,why)
else
modifiers.set_mine_colour(id,r,g,b)
local o3=modifiers.seen_stop(c7.key)
if stop~=nil and(modifiers.mine_state(c7.key)~=true or not fk(c7.key,o3))then
OF.util.report(modifiers.set_mine_level(c7.key,fk(c7.key,o3)and o3 or stop))
end
end
end,
})
end
function modifiers.free_colour_rows(panel,entry)
local rows={}
for _,id in ipairs(modifiers.FREE_ROWS[entry.key]or{})do
local tZ=modifiers.FREE_BY_ID[id]
local room,mine=modifiers.room_colour(id),modifiers.mineColours[id]
local built=panel.two_box({
boxes=false,
name=OF.lang.t(tZ.door),
lobbyNeed=modifiers.ROW_RANK,
mineNeed="modifier_self",
r=room[1],g=room[2],b=room[3],
onLobby=function()OF.util.report(modifiers.open_free_colour(id,true))end,
onMine=function()OF.util.report(modifiers.open_free_colour(id,false))end,
})
local column,qs=panel.two_box_column("#"..bY(room),mine~=nil and("#"..bY(mine))or nil,
mine~=nil)
built=panel.level_right(built,true,column)
built.rightMine=qs
built.freeColour=id
table.insert(rows,panel.with_help(built,
OF.lang.t("a colour wheel - A the lobby's, Z your screen; keeping it puts the row above on its own colour")))
end
return rows
end
end
function modifiers.room_level(key)
if modifiers.round_holds()then return modifiers.round_level(key)end
local level=modifiers.active()[key]
if level==nil and modifiers.placeVisuals~=nil then
level=modifiers.placeVisuals[key]
end
if type(level)~="number"or level<=0 then return 0 end
return level
end
modifiers.SEAT_ROWS={
gravityswap={row="ofGravity",seat=function(level)
if OF.gravity==nil or type(OF.gravity.seat)~="function"then return 0 end
return OF.gravity.seat(level)
end,publish=function(level)
OF.util.publish_row(0,"ofGravity",level)
end},
}
function modifiers.seat_level(key,eB)
if eB==nil or eB==0 then return(modifiers.in_force(key))end
local ro=modifiers.SEAT_ROWS[key]
if ro==nil then return(modifiers.in_force(key))end
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[eB]or nil
local value=row~=nil and tonumber(row[ro.row])or nil
if value==nil or value<=0 then return 0 end
return math.floor(value)
end
modifiers.seatSent=modifiers.seatSent or{}
function modifiers.publish_seats()
for key,o4 in pairs(modifiers.SEAT_ROWS)do
local level=(modifiers.in_force(key))
if o4.seat~=nil then level=o4.seat(level)end
if modifiers.seatSent[key]~=level then
modifiers.seatSent[key]=level
o4.publish(level)
end
end
end
hook_event(HOOK_UPDATE,function()modifiers.publish_seats()end,{group="FREE",lend="of_modifiers.lua"})
local jP=1400
function modifiers.bubbles_would_show()
local m=gMarioStates[0]
if m==nil or find_water_level==nil then return true end
local ok,level=pcall(find_water_level,m.pos.x,m.pos.z)
if not ok or type(level)~="number"then return true end
return(level-m.pos.y)>jP
end
local jQ="Lethal Lava Land and the Fire Sea"
function modifiers.fog_note()
local uR=gNetworkPlayers[0]
local here=uR~=nil and uR.currLevelNum or nil
if here==nil then return nil end
if modifiers.fog_is_real(here)then return nil end
if modifiers.fog_can_paint~=nil and modifiers.fog_can_paint()then return nil end
return OF.lang.t("No fog here - only twelve levels have any.")
end
local function jR(ids,total)
for _,id in ipairs(ids)do
local ok,found=pcall(count_objects_with_behavior,get_behavior_from_id(id))
if ok and type(found)=="number"then
total=total+found
end
end
return total
end
function modifiers.fight_count()
if OF.spawner==nil or OF.spawner.roster_ids==nil then return nil end
if count_objects_with_behavior==nil or get_behavior_from_id==nil then
return nil
end
return jR(OF.spawner.roster_ids(),0)
end
function modifiers.fight_note()
if modifiers.level("fightback")<=0 then return nil end
local found=modifiers.fight_count()
if found==nil then
return OF.lang.t("Acts on every moving part already here.")
end
if found<=0 then
return OF.lang.t("Nothing here to turn up - most courses have some.")
end
return OF.lang.fill("@ of them here, turned up.",found)
end
function modifiers.dark_note()
if modifiers.level("dark")<=0 then return nil end
if modifiers.setting("dark","closes",false)==true then
return OF.lang.t("One step darker every thirty seconds a round runs.")
end
if modifiers.setting("dark","moon",nil)~=nil then
return OF.lang.t("The sky darkens too; the moon holds still as you turn.")
end
return OF.lang.t("The sky is not lit by this - the picture reaches it.")
end
function modifiers.sky_note()
if modifiers.level("skybright")<=0 then return nil end
if modifiers.setting("skybright","bright",1)<1 then
return OF.lang.t("The ground keeps its own light - only the sky goes.")
end
return nil
end
function modifiers.sun_note()
if modifiers.level("sun")<=0 then return nil end
return OF.lang.t("Metal keeps the level's own light.")
end
modifiers.envfxHeld=false
function modifiers.envfx_hold(on)
on=on==true
if on==modifiers.envfxHeld then return false end
modifiers.envfxHeld=on
if on then
set_override_envfx(eq)
else
local entry=modifiers.BY_KEY~=nil and modifiers.BY_KEY.snow or nil
if entry~=nil and(modifiers.level("snow")or 0)>0 and type(entry.world)=="function"then
pcall(entry.world)
else
set_override_envfx(eq)
end
end
return true
end
function modifiers.weather_note()
if modifiers.setting("snow","bombs",false)then
return modifiers.bomb_note()
end
if modifiers.setting("snow","rain",nil)~=nil then
if OF.util.asks(OF.celebrate,"spectacle")
and not OF.celebrate.spectacle()then
return OF.lang.t("Your own presentation setting is hiding this.")
end
return nil
end
local needs=modifiers.setting("snow","needs",nil)
if needs==nil then return nil end
if needs=="ground"then
return OF.lang.t("These settle on the ground rather than falling.")
end
if needs=="lava"then
if modifiers.level("lava")>0 then return nil end
return OF.lang.fill("Only over lava - @",jQ)
end
if needs=="water"and not modifiers.bubbles_would_show()then
return OF.lang.t("Nothing until you are deep under water.")
end
return nil
end
function modifiers.any()
return modifiers.text()~=""
end
function modifiers.count_on()
local n=0
for _ in pairs(modifiers.active())do n=n+1 end
return n
end
function modifiers.count_on_home(home)
local n=0
for _,group in ipairs(modifiers.grouped(home))do
for _,entry in ipairs(group.entries)do
if modifiers.level(entry.key)>0 then n=n+1 end
end
end
return n
end
function modifiers.names(nS)
local uS=nS~=nil and modifiers.parse(nS)or modifiers.active()
local list={}
for _,entry in ipairs(modifiers.LIST)do
if uS[entry.key]then table.insert(list,entry.name)end
end
return list
end
local hm={
[SHADER_FLAG_HUE]=0.0,
[SHADER_FLAG_SATURATION]=1.0,
[SHADER_FLAG_BRIGHTNESS]=1.0,
[SHADER_FLAG_CONTRAST]=1.0,
[SHADER_FLAG_EXPOSURE]=1.0,
[SHADER_FLAG_DITHERING]=0.0,
[SHADER_FLAG_POSTERIZATION]=8.0,
[SHADER_FLAG_SCANLINES]=1.0,
}
modifiers.shaderHeld=modifiers.shaderHeld or{}
modifiers.viewHeld=modifiers.viewHeld or nil
local gh=math.pi/4
local function nT(x,y,gi,frame,angle)
if gi=="mirror"then return-x,y end
if gi=="flip"then return-x,-y end
if gi=="quarter"then return-y,x end
if gi=="backquarter"then return y,-x end
if gi=="askew"then
local c,s=math.cos(gh),math.sin(gh)
return x*c-y*s,x*s+y*c
end
if gi=="eight"then
local rp=math.sqrt(x*x+y*y)
if rp<1 then return x,y end
local step=math.pi/4
local angle=math.floor(math.atan(y,x)/step+0.5)*step
return math.cos(angle)*rp,math.sin(angle)*rp
end
if gi=="noback"then
if y<0 then return x,0 end
return x,y
end
if gi=="drunk"then
local nU=math.sin(frame/47.0)*2.2
local c,s=math.cos(nU),math.sin(nU)
return x*c-y*s,x*s+y*c
end
if gi=="level"or gi=="creep"then
local c,s=math.cos(angle or 0),math.sin(angle or 0)
return x*c-y*s,x*s+y*c
end
return x,y
end
modifiers.turned=nT
local bl=0
local T={creep=0,beat=nil,beatAt=0,half=nil}
function modifiers.camera_yaw()
if gLakituState==nil then return 0 end
return gLakituState.yaw or 0
end
function modifiers.aim_the_stick(wanted,rq,nV)
local turn=(wanted-rq-0x8000)*(math.pi/32768)
nV=OF.util.clamp(nV or 0,0,64)
return-math.sin(turn)*nV,math.cos(turn)*nV,nV
end
function modifiers.creep_angle(frames)
return(math.max(frames or 0,0)/30)*(math.pi/12)
end
function modifiers.beat_frames(tempo)
local bpm=(tempo or 0)/48
if bpm<20 or bpm>400 then bpm=120 end
return math.max(math.floor(900/bpm+0.5),1)
end
local function h6(m)
if m==nil or m.playerIndex~=0 then return end
bl=bl+1
local jS=modifiers.setting("controls","turn",nil)
if jS==nil then
T.creep,T.beat=0,nil
return
end
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
local x,y=c.stickX or 0,c.stickY or 0
local rs=c.stickMag or 0
if jS=="rudder"then
local facing=(m.faceAngle~=nil and m.faceAngle.y or 0)
local heading=facing+math.floor(x*12)
local mk=math.abs(y)
if y<0 then heading=heading+0x8000 end
if mk<8 then mk=0 end
c.stickX,c.stickY,c.stickMag=
modifiers.aim_the_stick(heading,modifiers.camera_yaw(),mk)
return
end
if jS=="near"then
local _,who=modifiers.nearest_other()
local other=who~=nil and gMarioStates[who]or nil
if other==nil or other.faceAngle==nil then return end
c.stickX,c.stickY,c.stickMag=
modifiers.aim_the_stick(other.faceAngle.y or 0,
modifiers.camera_yaw(),rs)
return
end
if jS=="beat"then
local ml=nil
if OF.util.asks(OF.theme,"music_beat")then ml=OF.theme.music_beat()end
local take
if ml~=nil then
local half=math.floor(ml*2)
take=T.beat==nil or T.half~=half
T.half=half
else
T.half=nil
local every=modifiers.beat_frames(
OF.util.optional("sequence_player_get_tempo",0,SEQ_PLAYER_LEVEL))
take=T.beat==nil or bl-T.beatAt>=every
end
if take then
T.beat={x=x,y=y,mag=rs}
T.beatAt=bl
end
c.stickX,c.stickY,c.stickMag=
T.beat.x,T.beat.y,T.beat.mag
return
end
local angle=nil
if jS=="creep"then
if rs<=0 then
T.creep=0
else
T.creep=T.creep+1
end
angle=modifiers.creep_angle(T.creep)
elseif jS=="level"then
angle=-modifiers.camera_yaw()*(math.pi/32768)
end
x,y=nT(x,y,jS,bl,angle)
c.stickX,c.stickY=x,y
end
modifiers.STICK_FULL=64
function modifiers.gate_polygon(sides,offset,angle,full)
full=full or modifiers.STICK_FULL
local step=(2*math.pi)/sides
local half=step/2
local away=(angle-offset)%step
if away>half then away=away-step end
return full*math.cos(half)/math.cos(half-math.abs(away))
end
modifiers.CROSS_ARM=0.28
function modifiers.gate_cross(angle,full)
full=full or modifiers.STICK_FULL
local c=math.abs(math.cos(angle))
local s=math.abs(math.sin(angle))
local wide=full*modifiers.CROSS_ARM
local flat=math.min(s>0 and(wide/s)or full,c>0 and(full/c)or full)
local qt=math.min(c>0 and(wide/c)or full,s>0 and(full/s)or full)
return math.min(full,math.max(flat,qt))
end
function modifiers.gate_radius(shape,angle,full)
full=full or modifiers.STICK_FULL
if shape=="octagon"then
return modifiers.gate_polygon(8,0,angle,full)
elseif shape=="square"then
return modifiers.gate_polygon(4,math.pi/4,angle,full)
elseif shape=="triangle"then
return modifiers.gate_polygon(3,math.pi/2,angle,full)
elseif shape=="cross"then
return modifiers.gate_cross(angle,full)
end
return full
end
function modifiers.stick_window(pY,dead,full)
local top=modifiers.STICK_FULL
pY=OF.util.clamp(tonumber(pY)or 0,0,top)
dead=OF.util.clamp(tonumber(dead)or 0,0,top-1)
full=OF.util.clamp(tonumber(full)or top,dead+1,top)
if pY<=dead then return 0 end
return OF.util.clamp((pY-dead)/(full-dead)*top,0,top)
end
local function cO(m)
if m==nil or m.playerIndex~=0 then return end
local shape=modifiers.setting("gate","gate",nil)
local dead=modifiers.setting("deadzone","dead",nil)
local full=modifiers.setting("saturate","full",nil)
if shape==nil and dead==nil and full==nil then return end
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
local x,y=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
if modifiers.setting("deadzone","raw",false)then
x,y=tonumber(c.rawStickX)or 0,tonumber(c.rawStickY)or 0
end
local jT=math.sqrt(x*x+y*y)
if jT<=0 then
c.stickX,c.stickY,c.stickMag=0,0,0
return
end
if jT>modifiers.STICK_FULL then
local down=modifiers.STICK_FULL/jT
x,y,jT=x*down,y*down,modifiers.STICK_FULL
end
local want=jT
if dead~=nil or full~=nil then
want=modifiers.stick_window(jT,dead or 0,full or modifiers.STICK_FULL)
end
if shape~=nil then
local limit=modifiers.gate_radius(shape,math.atan(y,x))
if want>limit then want=limit end
end
if want<=0 then
c.stickX,c.stickY,c.stickMag=0,0,0
return
end
local scale=want/jT
c.stickX,c.stickY,c.stickMag=x*scale,y*scale,want
end
modifiers.reshape_the_stick=cO
function modifiers.fastest_ground_speed()
local best=0
local moving=OF.util.action_group(ACT_GROUP_MOVING)
for index=0,(MAX_PLAYERS or 16)-1 do
local uT=gNetworkPlayers[index]
local other=gMarioStates[index]
if uT~=nil and uT.connected and other~=nil
and OF.util.can_play(index)
and OF.util.action_group(other.action)==moving
and not OF.util.stopping(other)
and not(OF.util.asks(OF.cheats,"is_knockback")
and OF.cheats.is_knockback(other.action))then
local speed=tonumber(other.forwardVel)or 0
if speed>best then best=speed end
end
end
return best
end
function modifiers.hold_shared_speed(m)
if m==nil or m.playerIndex~=0 then return false end
if modifiers.level("fastest")<=0 then return false end
if not OF.util.can_play(0)then return false end
if OF.util.action_group(m.action)~=OF.util.action_group(ACT_GROUP_MOVING)then
return false
end
local best=modifiers.fastest_ground_speed()
if best<=0 then return false end
return OF.util.speed_up(m,best,true)
end
local ad=nil
function modifiers.forget_climb()
ad=nil
return true
end
function modifiers.climb_origin()
return ad
end
local function gU()
return modifiers.round_holds()
end
function modifiers.climb_note()
if not OF.util.asks(OF.rules,"shown_value")then return nil end
local shown=OF.rules.shown_value("climb")
if type(shown)~="number"or shown<=0 then return nil end
if OF.util.asks(OF.rules,"value")and OF.rules.value("stairs")==999 then
return OF.lang.t("The castle's own stairs are on How the game plays.")
end
return OF.lang.t("Any climb on foot, anywhere - not only stairs.")
end
local function k7(m)
if m==nil or m.pos==nil or m.floor==nil then return false end
if m.action==nil then return false end
return OF.util.has_flag(m.action,ACT_FLAG_STATIONARY)
or OF.util.has_flag(m.action,ACT_FLAG_MOVING)
end
local function jU(m)
if m==nil or m.playerIndex~=0 then return end
local climb=modifiers.setting("climb","climb",nil)
if climb==nil or gU()then
ad=nil
return
end
local rt=gNetworkPlayers[0]
if rt==nil then return end
if not k7(m)then return end
if ad==nil
or ad.level~=rt.currLevelNum
or ad.area~=rt.currAreaIndex then
ad={level=rt.currLevelNum,area=rt.currAreaIndex,
x=m.pos.x,y=m.pos.y,z=m.pos.z,
facing=m.faceAngle.y}
return
end
if m.pos.y<=ad.y then
ad.x,ad.y,ad.z=m.pos.x,m.pos.y,m.pos.z
ad.facing=m.faceAngle.y
return
end
if m.pos.y-ad.y<climb then return end
m.pos.x,m.pos.y,m.pos.z=ad.x,ad.y,ad.z
m.faceAngle.y=ad.facing
if m.marioObj~=nil then
vec3f_copy(m.marioObj.header.gfx.pos,m.pos)
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=
m.pos.x,m.pos.y,m.pos.z
OF.util.skip_interpolation(m.marioObj)
end
OF.sounds.play(SOUND_MENU_CAMERA_BUZZ)
end
hook_event(HOOK_MARIO_UPDATE,jU,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
local dC={}
for name,value in pairs(_G)do
if type(name)=="string"and type(value)=="number"
and string.sub(name,1,6)=="LEVEL_"then
if dC[value]==nil then dC[value]=name end
end
end
do
local eC=false
function modifiers.rest_fov()
if set_override_fov==nil then return end
set_override_fov(modifiers.own_fov()or nh)
end
function modifiers.own_fov()
local C=OF.camset
if C==nil or type(C.third_fov)~="function"then return nil end
return C.third_fov()
end
local gj,bD=nil,nil
function modifiers.own_fov_frame()
if eC or set_override_fov==nil then return end
local want=modifiers.own_fov()
if want~=gj then
gj=want
set_override_fov(want or nh)
end
local nW=gFirstPersonCamera
local C=OF.camset
if nW==nil or modifiers.adsFovFrom~=nil then return end
local o5=C~=nil and type(C.first_fov)=="function"and C.first_fov()or nil
if o5~=nil then
if bD==nil then bD=nW.fov end
if nW.fov~=o5 then nW.fov=o5 end
elseif bD~=nil then
nW.fov=bD
bD=nil
end
end
modifiers.adsFovFrom=nil
function modifiers.ads_fov(ru)
local pZ=gFirstPersonCamera
if pZ==nil then return false end
if ru==nil then
if modifiers.adsFovFrom~=nil then
pZ.fov=modifiers.adsFovFrom
modifiers.adsFovFrom=nil
end
return true
end
if modifiers.adsFovFrom==nil then modifiers.adsFovFrom=pZ.fov end
pZ.fov=modifiers.adsFovFrom/math.max(1,ru)
return true
end
modifiers.FP_FOV_SANE={30,130}
modifiers.FP_FOV_ENGINE=70
function modifiers.lens_watch()
local nX=gFirstPersonCamera
if nX==nil or nX.enabled~=true then return false end
if modifiers.adsFovFrom~=nil then return false end
local lK=tonumber(nX.fov)
local rv=modifiers.FP_FOV_SANE
if lK~=nil and lK==lK and lK>=rv[1]and lK<=rv[2]then return false end
local C=OF.camset
local t1=C~=nil and type(C.first_fov)=="function"and C.first_fov()or nil
nX.fov=t1 or modifiers.FP_FOV_ENGINE
OF.util.optional("log_to_console",nil,"Oldfart lens watch: first-person field of view "
..tostring(lK).." put back to "..tostring(nX.fov))
return true
end
modifiers.eyeLiftHeld=nil
function modifiers.lift_eyes(lift)
local nY=gFirstPersonCamera
if nY==nil or nY.offset==nil then return false end
if lift==nil then
if modifiers.eyeLiftHeld==nil then return true end
nY.offset.y=modifiers.eyeLiftHeld
modifiers.eyeLiftHeld=nil
return true
end
if modifiers.eyeLiftHeld==nil then modifiers.eyeLiftHeld=nY.offset.y or 0 end
nY.offset.y=lift
return true
end
local o6=18
modifiers.lensStack={}
function modifiers.lens_fov(on,uU,who)
if set_override_fov==nil then return false end
who=who or"lens"
local dD=modifiers.lensStack
for i=#dD,1,-1 do
if dD[i].who==who then table.remove(dD,i)end
end
if on then dD[#dD+1]={who=who,fov=tonumber(uU)or o6}end
eC=#dD>0
if not eC then
modifiers.rest_fov()
return true
end
set_override_fov(dD[#dD].fov)
return true
end
function modifiers.lens_is_held(who)
if who==nil then return eC end
for _,e in ipairs(modifiers.lensStack)do
if e.who==who then return true end
end
return false
end
function modifiers.lens_frame()
modifiers.own_fov_frame()
modifiers.lens_watch()
end
hook_event(HOOK_UPDATE,function()
modifiers.lens_frame()
end,{group="FREE",lend="of_modifiers.lua"})
end
local c8=nil
local bn=true
modifiers.pressClock=modifiers.pressClock or 0
function modifiers.presses(mm)
local row=gPlayerSyncTable[mm or 0]
local value=row~=nil and row.ofPresses or 0
if type(value)~="number"or value<0 then return 0 end
return math.floor(value)
end
function modifiers.press_budget()
return modifiers.setting("budget","budget",nil)
end
function modifiers.press_refill()
return modifiers.setting("budget","every",nil)
end
function modifiers.refund_press(by)
local p_=modifiers.presses(0)
if p_<=0 then return false end
local left=math.max(p_-math.max(math.floor(by or 1),1),0)
OF.util.publish_row(0,"ofPresses",left>0 and left or nil)
return true
end
function modifiers.forget_presses()
c8=nil
modifiers.pressClock=0
bn=true
if modifiers.presses(0)~=0 then
OF.util.publish_row(0,"ofPresses",nil)
end
end
function modifiers.press_note()
if modifiers.level("budget")<=0 then return nil end
local budget=modifiers.press_budget()
if budget==nil then
return OF.lang.fill("@ so far this level",tostring(modifiers.presses(0)))
end
if modifiers.press_refill()~=nil then
return OF.lang.fill("@ of @, and one comes back on the clock",
tostring(modifiers.presses(0)),tostring(budget))
end
if modifiers.setting("budget","coin",nil)~=nil then
return OF.lang.fill("@ of @, and a coin buys one back",
tostring(modifiers.presses(0)),tostring(budget))
end
return OF.lang.fill("@ of @ this level",tostring(modifiers.presses(0)),
tostring(budget))
end
function modifiers.count_the_press(c)
if modifiers.level("budget")<=0 then return end
local every=modifiers.press_refill()
if every==nil then
modifiers.pressClock=0
else
modifiers.pressClock=modifiers.pressClock+1
if modifiers.pressClock>=every then
modifiers.pressClock=0
modifiers.refund_press(1)
end
end
if c==nil then return end
local uV=gNetworkPlayers[0]
local here=uV~=nil and uV.currLevelNum or nil
local down=OF.util.has_flag(c.buttonDown or 0,A_BUTTON)
if c8~=here then
modifiers.forget_presses()
c8=here
bn=down
return
end
local o7=down and not bn
bn=down
if not o7 then return end
local p0=modifiers.presses(0)
local budget=modifiers.press_budget()
if budget~=nil and p0>=budget then
c.buttonDown=(c.buttonDown or 0)&0xFFFF&~A_BUTTON
c.buttonPressed=(c.buttonPressed or 0)&0xFFFF&~A_BUTTON
bn=false
return
end
OF.util.publish_row(0,"ofPresses",p0+1)
end
modifiers.BUTTON_DEAL={A_BUTTON,B_BUTTON,Z_TRIG}
modifiers.BUTTON_ALL=A_BUTTON|B_BUTTON|Z_TRIG
local G={
deaths=0,level=nil,refused=0,last=nil,
wasAction=nil,wasHealth=nil,frame=0,gone=0,
ghostAt=0,ghostBit=0,ghostLeft=0,swallowed=false,dice=12345,
}
function modifiers.dealt_button(index)
local rw=modifiers.BUTTON_DEAL
return rw[(math.floor(index or 0)%#rw)+1]
end
function modifiers.dealt_mask(index)
return modifiers.BUTTON_ALL&~modifiers.dealt_button(index)
end
function modifiers.rotated_mask(frame,every)
every=math.max(math.floor(every or 1),1)
return modifiers.dealt_mask(math.floor((frame or 0)/every))
end
function modifiers.no_repeat(qu,o8)
local h7=0
for _,bit in ipairs(modifiers.BUTTON_DEAL)do
if(qu&bit)~=0 and bit~=o8 then
h7=h7|bit
o8=bit
end
end
return h7,o8
end
function modifiers.a_death(rA,rB,nZ,n_)
if rA==ACT_BUBBLED and nZ~=ACT_BUBBLED then return true end
return(rB or 0x880)<0x100 and(n_ or 0x880)>=0x100
end
function modifiers.deaths_here()
return G.deaths
end
function modifiers.button_die(sides)
G.dice=(1103515245*G.dice+12345)%2147483648
return(math.floor(G.dice/65536)%sides)+1
end
function modifiers.phantom_press(frame)
if G.ghostLeft>0 then
G.ghostLeft=G.ghostLeft-1
return G.ghostBit,false
end
if G.ghostAt==0 then
G.ghostAt=frame+90+modifiers.button_die(150)
end
if frame<G.ghostAt then return 0,false end
G.ghostBit=modifiers.BUTTON_DEAL[modifiers.button_die(#modifiers.BUTTON_DEAL)]
G.ghostLeft=2
G.ghostAt=frame+120+modifiers.button_die(120)
return G.ghostBit,true
end
function modifiers.flaky_press(bit,down,qv)
if(down&bit)==0 then G.swallowed=false end
if(qv&bit)~=0 and modifiers.button_die(3)==1 then
G.swallowed=true
end
return G.swallowed
end
function modifiers.forget_buttons()
G.ghostAt,G.ghostBit,G.ghostLeft=0,0,0
G.swallowed=false
G.deaths,G.level=0,nil
G.refused,G.last,G.frame=0,nil,0
G.wasAction,G.wasHealth=nil,nil
G.gone=0
return true
end
function modifiers.watch_for_death(m)
G.frame=G.frame+1
local uW=gNetworkPlayers[0]
local here=uW~=nil and uW.currLevelNum or nil
if G.level~=here then
G.deaths,G.level=0,here
G.wasAction,G.wasHealth=m.action,m.health
return
end
if modifiers.a_death(m.action,m.health,
G.wasAction,G.wasHealth)then
G.deaths=G.deaths+1
end
G.wasAction,G.wasHealth=m.action,m.health
end
local function c9(m)
if m==nil or m.playerIndex~=0 then return end
modifiers.watch_for_death(m)
G.gone=0
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
modifiers.count_the_press(c)
local hold=modifiers.setting("buttons","hold",nil)
if hold~=nil then
c.buttonDown=(c.buttonDown or 0)&0xFFFF|hold
end
local mn=modifiers.setting("buttons","mask",nil)
if mn~=nil then
c.buttonDown=(c.buttonDown or 0)&0xFFFF&~mn
c.buttonPressed=(c.buttonPressed or 0)&0xFFFF&~mn
G.gone=G.gone|mn
end
local dE=nil
local rC=modifiers.setting("buttons","deal",nil)
if rC=="own"then
local uX=gNetworkPlayers[0]
dE=modifiers.dealt_mask(uX~=nil and uX.globalIndex or 0)
elseif rC=="near"then
local _,who=modifiers.nearest_other()
local other=who~=nil and gNetworkPlayers[who]or nil
if other~=nil then
dE=modifiers.dealt_mask(other.globalIndex or 0)
end
end
local n0=modifiers.setting("buttons","rotate",nil)
if n0~=nil then
dE=modifiers.rotated_mask(G.frame,n0)
end
if dE~=nil and dE~=0 then
c.buttonDown=(c.buttonDown or 0)&0xFFFF&~dE
c.buttonPressed=(c.buttonPressed or 0)&0xFFFF&~dE
G.gone=G.gone|dE
end
if modifiers.setting("buttons","norepeat",false)==true then
local down=(c.buttonDown or 0)&0xFFFF
G.refused=G.refused&down
local lL=(c.buttonPressed or 0)&modifiers.BUTTON_ALL&~G.refused
local lM
lM,G.last=modifiers.no_repeat(lL,G.last)
G.refused=G.refused|(lL&~lM)
if G.refused~=0 then
c.buttonDown=down&~G.refused
c.buttonPressed=(c.buttonPressed or 0)&0xFFFF&~G.refused
G.gone=G.gone|G.refused
end
end
if modifiers.setting("buttons","phantom",false)==true then
local bit,s3=modifiers.phantom_press(G.frame)
if bit~=0 then
c.buttonDown=((c.buttonDown or 0)&0xFFFF)|bit
if s3 then
c.buttonPressed=((c.buttonPressed or 0)&0xFFFF)|bit
end
end
end
local hn=modifiers.setting("buttons","flaky",nil)
if hn~=nil then
local down=(c.buttonDown or 0)&0xFFFF
if modifiers.flaky_press(hn,down,(c.buttonPressed or 0)&0xFFFF)then
c.buttonDown=down&~hn
c.buttonPressed=(c.buttonPressed or 0)&0xFFFF&~hn
G.gone=G.gone|hn
end
end
if modifiers.setting("buttons","walk",false)==true then
local uY=c.stickMag or 0
if uY>24 then c.stickMag=24 end
end
end
modifiers.mask_the_buttons=c9
do
local jV={
{flag=A_BUTTON,name="A"},
{flag=B_BUTTON,name="B"},
{flag=Z_TRIG,name="Z"},
}
function modifiers.buttons_gone_text()
local rD=G.gone or 0
if rD==0 then return nil end
local names={}
for _,button in ipairs(jV)do
if(rD&button.flag)~=0 then names[#names+1]=button.name end
end
if#names==0 then return nil end
if#names==1 then return names[1]end
local t2=table.remove(names)
return table.concat(names,", ").." and "..t2
end
function modifiers.taken_away()
local lines={}
if OF.util.asks(OF.rules,"moves_ban_step")
and OF.util.asks(OF.rules,"option_name")
and OF.util.asks(OF.rules,"find")then
local step=OF.rules.moves_ban_step()
if type(step)=="number"and step>0 then
local name=OF.rules.option_name(OF.rules.find("moveban"),step)
if type(name)=="string"and name~=""then
lines[#lines+1]=OF.lang.fill("The lobby: @",name)
end
end
end
local won,ho=modifiers.learn_card()
if won~=nil then lines[#lines+1]=OF.lang.fill("Won back: @",won)end
if ho~=nil then lines[#lines+1]=OF.lang.fill("Next: @",ho)end
if won==nil and ho~=nil then
lines[#lines]=OF.lang.fill("Nothing won back yet. Next: @",ho)
end
local rE=modifiers.buttons_gone_text()
if rE~=nil then
lines[#lines+1]=OF.lang.fill("Taken off the pad: @",rE)
end
if modifiers.setting("buttons","walk",false)==true then
lines[#lines+1]=OF.lang.t("And running with it.")
end
local budget=modifiers.BY_KEY.budget
if budget~=nil and modifiers.level("budget")>0 then
local o9=modifiers.press_note()
if type(o9)=="string"and o9~=""then
lines[#lines+1]=OF.lang.fill("@: @",OF.lang.t(budget.name),o9)
end
end
return lines
end
modifiers.pauseLines=0
local k8="Taken away, won back"
local k9=0.9
local la=0.68
local function jW()
modifiers.pauseLines=0
if OF.util.menu_has_screen()then return end
local jX
if OF.util.asks(OF.gamemodes,"paused")then
jX=OF.gamemodes.paused()==true
else
jX=OF.util.optional("is_game_paused",false)==true
end
if not jX then return end
local lines=modifiers.taken_away()
if#lines==0 then return end
local under={}
for index,text in ipairs(lines)do
under[index]={text=text,scale=la}
end
OF.util.banner_low(OF.lang.t(k8),k9,
255,225,160,255,{under=under})
modifiers.pauseLines=#lines
end
modifiers.render_taken=jW
end
local function jY(value)
value=math.floor(value)&0xFFFF
if value>=0x8000 then value=value-0x10000 end
return value
end
modifiers.LEAN_FAR=2000
modifiers.LEAN_CLOSE=400
modifiers.WALK_FULL=32
modifiers.horizonPresses=modifiers.horizonPresses or 0
modifiers.horizonHeldA=modifiers.horizonHeldA or false
function modifiers.forget_horizon_presses()
modifiers.horizonPresses=0
modifiers.horizonHeldA=false
end
function modifiers.lean_towards()
local away,who=modifiers.nearest_other()
if away==nil or who==nil then return nil end
local me,them=gMarioStates[0],gMarioStates[who]
if me==nil or them==nil or me.faceAngle==nil then return nil end
local dx=them.pos.x-me.pos.x
local dz=them.pos.z-me.pos.z
if dx==0 and dz==0 then return 0 end
local qw=math.atan(dx,dz)
local facing=(me.faceAngle.y or 0)*math.pi/0x8000
local pa=math.sin(qw-facing)
local near=OF.util.clamp(
(modifiers.LEAN_FAR-away)
/(modifiers.LEAN_FAR-modifiers.LEAN_CLOSE),0,1)
return pa*near
end
local function da()
if gLakituState==nil then return end
if OF.util.asks(OF.venues,"holds_camera")and OF.venues.holds_camera()then return end
local rF=modifiers.setting("horizon","tilt",nil)
local drift=modifiers.setting("horizon","drift",nil)
local pb=modifiers.setting("horizon","lean",nil)
local moving=modifiers.setting("horizon","moving",nil)
local press=modifiers.setting("horizon","press",nil)
local me=gMarioStates[0]
local p1=me~=nil and me.controller~=nil
and(me.controller.buttonDown&A_BUTTON)~=0
if p1 and not modifiers.horizonHeldA then
modifiers.horizonPresses=(modifiers.horizonPresses+1)%4
end
modifiers.horizonHeldA=p1 and true or false
if rF==nil and drift==nil and pb==nil and moving==nil
and press==nil then
return
end
local bE=rF or 0
if pb~=nil then
bE=bE+pb*(modifiers.lean_towards()or 0)
end
if moving~=nil then
local speed=0
if me~=nil and me.vel~=nil then
speed=math.sqrt(me.vel.x*me.vel.x+me.vel.z*me.vel.z)
end
bE=bE
+moving*OF.util.clamp(speed/modifiers.WALK_FULL,0,1)
end
if press~=nil then
bE=bE+press*modifiers.horizonPresses
end
if drift~=nil then
local now=OF.util.optional("get_global_timer",0)or 0
bE=bE+(now%drift)*0x10000/drift
end
gLakituState.roll=jY((gLakituState.roll or 0)+bE)
modifiers.horizonRoll,modifiers.horizonAt=jY(bE),OF.util.optional("get_global_timer",0)or 0
end
modifiers.tilt_the_horizon=da
do
local db=5
local function mo()
return OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on("kicks")==true
end
local function cB(m)
if m==nil or m.playerIndex~=0 then return false end
if not mo()then return false end
if(m.wallKickTimer or 0)<db then
m.wallKickTimer=db
end
return true
end
modifiers.hold_the_wall_kick=cB
hook_event(HOOK_MARIO_UPDATE,cB,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
end
do
local bS=30
local b5=bS+1
local cC={}
local bu=0
local iz={}
local cj=0
local cv=nil
local function hp()
for index=1,b5 do cC[index]=nil end
bu=0
end
function modifiers.forget_delay()
hp()
cj,cv=0,nil
return true
end
modifiers.DELAY_RING=b5
function modifiers.delay_pad(k)
return cC[k]
end
function modifiers.delay_held()
local held=0
for index=1,b5 do
if cC[index]~=nil then held=held+1 end
end
return held
end
function modifiers.drift_frames(frames)
local s4=3+math.floor(math.max(frames or 0,0)/300)
return math.floor(OF.util.clamp(s4,1,bS))
end
function modifiers.delay_frames()
local frames=modifiers.setting("delay","frames",nil)
if frames~=nil then return frames end
if modifiers.setting("delay","drift",false)~=true then return nil end
return modifiers.drift_frames(cj)
end
local function i3()
if modifiers.setting("delay","drift",false)~=true then
cj,cv=0,nil
return
end
local n1=modifiers.deaths_here()
if cv~=n1 then
cv,cj=n1,0
else
cj=cj+1
end
end
function modifiers.delay_note()
local frames=modifiers.delay_frames()
if frames==nil then return nil end
return OF.lang.fill("@ frames, about @ of a second",
tostring(frames),tostring(math.floor(frames/30*100+0.5)/100))
end
local function eZ(m)
if m==nil or m.playerIndex~=0 then return end
i3()
local frames=modifiers.delay_frames()
if frames==nil then
if bu~=0 then modifiers.forget_delay()end
return
end
if OF.util.menu_has_screen()then
if bu~=0 then hp()end
return
end
local c=m.controller
if c==nil then return end
frames=math.floor(OF.util.clamp(frames,1,bS))
bu=(bu%b5)+1
local pad=iz[bu]
if pad==nil then
pad={}
iz[bu]=pad
end
pad.stickX=c.stickX or 0
pad.stickY=c.stickY or 0
pad.stickMag=c.stickMag or 0
pad.buttonDown=(c.buttonDown or 0)&0xFFFF
pad.buttonPressed=(c.buttonPressed or 0)&0xFFFF
cC[bu]=pad
local from=((bu-1-frames)%b5)+1
local was=cC[from]
if was==nil then
c.stickX,c.stickY,c.stickMag=0,0,0
OF.input.clear_pad(c)
return
end
c.stickX,c.stickY,c.stickMag=was.stickX,was.stickY,was.stickMag
c.buttonDown,c.buttonPressed=was.buttonDown,was.buttonPressed
end
modifiers.delay_the_pad=eZ
hook_event(HOOK_BEFORE_MARIO_UPDATE,eZ,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()modifiers.forget_delay()end,{group="FREE",lend="of_modifiers.lua"})
end
do
local gV=10
local cU=nil
function modifiers.forget_early()
cU=nil
return true
end
function modifiers.early_press(jo,frames,now,gk)
if type(jo)~="number"then return nil end
if type(frames)~="number"or type(now)~="number"then return nil end
if type(gk)~="number"then return nil end
if jo<1 or jo>frames then return nil end
local made=now-1-jo
if made<=gk then return nil end
return made
end
local function i4(m)
local group=bR(m.action or 0)
if group==nil then return false end
return group==bR(ACT_GROUP_STATIONARY)
or group==bR(ACT_GROUP_MOVING)
end
local function cD(m)
if m==nil or m.playerIndex~=0 then return end
local frames=modifiers.setting("buffer","frames",nil)
if frames==nil then
if cU~=nil then modifiers.forget_early()end
return
end
if OF.util.menu_has_screen()or not OF.util.can_play(0)then
modifiers.forget_early()
return
end
local c=m.controller
if c==nil then
modifiers.forget_early()
return
end
frames=math.floor(OF.util.clamp(frames,1,gV))
local now=OF.util.optional("get_global_timer",0)or 0
local dY=cU
local jZ=i4(m)
if jZ then cU=now end
if not jZ or dY==nil then return end
local eg=(c.buttonPressed or 0)&0xFFFF
local s5=modifiers.early_press(m.framesSinceA,frames,now,dY)
if s5~=nil then eg=eg|A_BUTTON end
local s6=modifiers.early_press(m.framesSinceB,frames,now,dY)
if s6~=nil then eg=eg|B_BUTTON end
c.buttonPressed=eg
end
modifiers.remember_the_press=cD
hook_event(HOOK_BEFORE_MARIO_UPDATE,cD,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()modifiers.forget_early()end,{group="FREE",lend="of_modifiers.lua"})
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,c9,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,cO,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,h6,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_ON_PLAY_MODE_UPDATE,da,{group="FREE",lend="of_modifiers.lua"})
local cK=GRAPH_NODE_TYPE_CAMERA or 0x114
local i5=96
local hq=4
local dZ=0x4D
local b6=nil
local aN=0
local function gl(first,budget)
if first==nil or budget<=0 then return nil,budget end
local gW=first
repeat
budget=budget-1
if budget<0 then return nil,0 end
if gW.type==cK then return gW,budget end
local found
found,budget=gl(gW.children,budget)
if found~=nil then return found,budget end
gW=gW.next
until gW==nil or gW==first or budget<=0
return nil,budget
end
local function ai()
local me=gMarioStates~=nil and gMarioStates[0]or nil
if me==nil then return nil end
local area=me.area
if area==nil then return nil end
local root=area.root
if root==nil then return nil end
local top=root.node
if top==nil then return nil end
return(gl(top.children,i5))
end
modifiers.mirror_camera_here=ai
modifiers.camera_node=ai
local function gm()
local mp=ai()
if mp==nil then return false end
local was=mp.hookProcess or 0
if was==0 then
mp.hookProcess=dZ
b6=mp
elseif was~=dZ then
b6=nil
end
return true
end
local function i6()
aN=0
if b6==nil then return end
local mq=ai()
if mq~=nil and mq==b6
and(mq.hookProcess or 0)==dZ then
mq.hookProcess=0
end
b6=nil
end
function modifiers.mirror_scaled_slot(O,vv,vw,vy)
if O==nil then return false end
local lb,lc,ld=(O.m00 or 0)*vv,(O.m10 or 0)*vw,(O.m20 or 0)*vy
local t0=O.m30 or 0
local rG=lb*lb+lc*lc+ld*ld
if rG<1e-12 then return false end
local w0=(lb*(O.m00 or 0)+lc*(O.m10 or 0)+ld*(O.m20 or 0))/rG
local s7=(lb*(O.m01 or 0)+lc*(O.m11 or 0)+ld*(O.m21 or 0))/rG
local w2=(lb*(O.m02 or 0)+lc*(O.m12 or 0)+ld*(O.m22 or 0))/rG
local w3=(lb*(O.m03 or 0)+lc*(O.m13 or 0)+ld*(O.m23 or 0))/rG
O.m00,O.m01,O.m02,O.m03=(O.m00 or 0)-2*lb*w0,(O.m01 or 0)-2*lb*s7,
(O.m02 or 0)-2*lb*w2,(O.m03 or 0)-2*lb*w3
O.m10,O.m11,O.m12,O.m13=(O.m10 or 0)-2*lc*w0,(O.m11 or 0)-2*lc*s7,
(O.m12 or 0)-2*lc*w2,(O.m13 or 0)-2*lc*w3
O.m20,O.m21,O.m22,O.m23=(O.m20 or 0)-2*ld*w0,(O.m21 or 0)-2*ld*s7,
(O.m22 or 0)-2*ld*w2,(O.m23 or 0)-2*ld*w3
O.m30,O.m31,O.m32,O.m33=t0-2*t0*w0,(O.m31 or 0)-2*t0*s7,
(O.m32 or 0)-2*t0*w2,(O.m33 or 0)-2*t0*w3
return true
end
function modifiers.mirror_world_size()
local W=OF.warp
if not(OF.util.asks(W,"picture_scaled")and OF.util.asks(W,"land_drawn_at"))then return nil end
local on,vA,vB,vC=W.picture_scaled()
if not on then return nil end
local now=OF.util.optional("get_global_timer",nil)
if now==nil or W.land_drawn_at()~=now then return nil end
return vA,vB,vC
end
function modifiers.world_reflected()
local W=OF.warp
if not OF.util.asks(W,"picture_scaled")then return false end
local on,vD,vE,vF=W.picture_scaled()
return on==true and(vD or 1)*(vE or 1)*(vF or 1)<0
end
local function cP(rH,a7)
if rH==nil or rH.type~=cK then return end
aN=0
if not modifiers.mirror_live()then return end
if gMatStack==nil or a7==nil then return end
local t3,uZ,u_=modifiers.mirror_world_size()
if t3~=nil then
modifiers.mirror_scaled_slot(gMatStack[a7],t3,uZ,u_)
if gMatStackPrev~=nil then modifiers.mirror_scaled_slot(gMatStackPrev[a7],t3,uZ,u_)end
return
end
local eD=gMatStack[a7]
if eD~=nil then
eD.m00=-(eD.m00 or 0)
eD.m10=-(eD.m10 or 0)
eD.m20=-(eD.m20 or 0)
eD.m30=-(eD.m30 or 0)
end
if gMatStackPrev==nil then return end
local eE=gMatStackPrev[a7]
if eE~=nil then
eE.m00=-(eE.m00 or 0)
eE.m10=-(eE.m10 or 0)
eE.m20=-(eE.m20 or 0)
eE.m30=-(eE.m30 or 0)
end
end
modifiers.mirror_the_camera=cP
do
local aJ=nil
local cL=true
local bo=false
function modifiers.forget_mirror_flip()
aJ=nil
cL=true
bo=false
end
function modifiers.mirror_live()
if not modifiers.is_on("mirror")then return false end
if OF.util.asks(OF.venues,"holds_camera")and OF.venues.holds_camera()then return false end
if modifiers.setting("mirror","spare",nil)=="leader"then
return not bo
end
local every=modifiers.setting("mirror","every",nil)
if every~=nil then
return cL
end
return true
end
local function i7()
if gNetworkPlayers==nil or gNetworkPlayers[0]==nil then return false end
if not OF.util.asks(OF.gamemodes,"podium")then return false end
local ok,board=pcall(OF.gamemodes.podium)
if not ok or type(board)~="table"or board[1]==nil then return false end
return board[1].localIndex==0
end
local j_=60
local cE=0
local function f9()
if not modifiers.is_on("mirror")then
aJ=nil
return
end
local every=modifiers.setting("mirror","every",nil)
if every~=nil and every>0 then
local now=OF.util.optional("get_global_timer",0)or 0
if aJ==nil then aJ=now end
local s8=math.floor((now-aJ+1)/every)
cL=(s8%2)==0
else
aJ=nil
end
if modifiers.setting("mirror","spare",nil)=="leader"then
if cE>0 then
cE=cE-1
else
local now=i7()
if now~=bo then
bo=now
cE=j_
end
end
else
bo=false
cE=0
end
modifiers.mirror_cull_live(modifiers.mirror_live())
end
hook_event(HOOK_UPDATE,f9,{group="FREE",lend="of_modifiers.lua"})
end
do
local j0,hr,gn,eF=nil,nil,nil,false
modifiers.mirrorAsked=0
function modifiers.mirroring()
local now=OF.util.optional("get_global_timer",nil)
local sync,ver=OF.syncChanges or 0,modifiers.forceVersion
if now~=nil and now==j0 and sync==hr and ver==gn then
return eF
end
modifiers.mirrorAsked=modifiers.mirrorAsked+1
eF=modifiers.mirror_live()==true
j0,hr,gn=now,sync,ver
return eF
end
end
function modifiers.mirror_screen_x(x,width)
if x==nil or not modifiers.mirroring()then return x end
if width==nil then
width=OF.util.optional("djui_hud_get_screen_width",nil)
end
if type(width)~="number"or width<=0 then return x end
return width-x
end
function modifiers.mirror_world_pos(pos,into)
if pos==nil or not modifiers.mirroring()then return nil end
local L=gLakituState
if L==nil then return nil end
local c,f=L.pos,L.focus
local rI,by,qx=c.x-f.x,c.y-f.y,c.z-f.z
local p2=math.sqrt(rI*rI+by*by+qx*qx)
if p2<1e-3 then return nil end
rI,by,qx=rI/p2,by/p2,qx/p2
local rJ=(tonumber(L.roll)or 0)*math.pi/0x8000
local u0,u1=math.sin(rJ),math.cos(rJ)
local qy,ry,qz=u1*qx,-u0*qx,u0*by-u1*rI
local s9=math.sqrt(qy*qy+ry*ry+qz*qz)
if s9<1e-3 then return nil end
qy,ry,qz=qy/s9,ry/s9,qz/s9
local d=(pos.x-c.x)*qy+(pos.y-c.y)*ry+(pos.z-c.z)*qz
local x,y,z=pos.x-2*d*qy,pos.y-2*d*ry,pos.z-2*d*qz
if into~=nil then
into.x,into.y,into.z=x,y,z
return into
end
return{x=x,y=y,z=z}
end
local cQ=0xD9
local aW=0x00000100
local bL=0x00FFFFFF
local pc={[0xE6]=true,[0xE7]=true,[0xE8]=true}
local i8={
[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,
[0x030]=true,
}
local le=4096
local ab=false
local b7=false
local aG=0
local eG=nil
local ms=15
local ck=0
local aA=false
local function e_(cmd)
return((~(cmd.w0 or 0))&bL)==0
and((cmd.w1 or 0)&bL)==aW
end
local function j1(cmd,op,wanted)
if op~=cQ then return false end
if not wanted and e_(cmd)then return false end
if gfx_set_command==nil then return true end
local vG=cmd.w0 or 0
local lN=(cmd.w1 or 0)&bL
local clear=(~vG)&bL
if((lN&aW)~=0)==(wanted and true or false)
and(clear&aW)==0 then
return true
end
clear=clear&~aW
if wanted then
lN=lN|aW
else
lN=lN&~aW
end
aG=aG+1
gfx_set_command(cmd,"gsSPGeometryMode(%i, %i)",clear,lN)
return true
end
local function hs(cmd,op,wanted)
if wanted then
if not pc[op]then return false end
if gfx_set_command==nil then return true end
aG=aG+1
gfx_set_command(cmd,"gsSPGeometryMode(%i, %i)",0,aW)
return true
end
if op~=cQ then return false end
if not e_(cmd)then return false end
if gfx_set_command==nil then return true end
aG=aG+1
gfx_set_command(cmd,"gsDPPipeSync()")
return true
end
local dF
do
local cV,cw=nil,0
local function mt(cmd,op)
if j1(cmd,op,cV)then cw=cw+1 end
end
local function mu(cmd,op)
return hs(cmd,op,cV)
end
function dF(rK,wanted)
if rK==nil or gfx_parse==nil then return end
cV,cw=wanted,0
gfx_parse(rK,mt)
local qA=cw
if qA>0 then return end
cV=wanted
gfx_parse(rK,mu)
end
end
local function fo(first,wanted,budget)
if first==nil or budget<=0 then return budget end
local gX=first
repeat
budget=budget-1
if budget<=0 then return 0 end
local kind=gX.type
if kind~=nil and i8[kind]and cast_graph_node~=nil then
local n2=cast_graph_node(gX)
if n2~=nil then dF(n2.displayList,wanted)end
end
budget=fo(gX.children,wanted,budget)
gX=gX.next
until gX==nil or gX==first or budget<=0
return budget
end
local function mv(wanted,budget)
local me=gMarioStates~=nil and gMarioStates[0]or nil
local area=me~=nil and me.area or nil
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top==nil then return budget end
return fo(top.children,wanted,budget)
end
local function lf(wanted,budget)
if obj_get_first==nil or obj_get_next==nil then return budget end
local rL,dG={},0
for list=0,12 do
local object=obj_get_first(list)
while object~=nil and budget>0 do
local lO=object.header~=nil and object.header.gfx or nil
local shared=lO~=nil and lO.sharedChild or nil
if shared~=nil then
local already=false
for index=1,dG do
if rL[index]==shared then
already=true
break
end
end
if not already then
dG=dG+1
rL[dG]=shared
budget=fo(shared,wanted,budget)
end
end
object=obj_get_next(object)
end
end
return budget
end
local function gY(wanted,mw)
aG=0
if gfx_parse==nil or gfx_set_command==nil then return 0 end
local budget=le
if not mw then budget=mv(wanted and not modifiers.world_reflected(),budget)end
lf(wanted,budget)
return aG
end
function modifiers.mirror_cull(wanted)
ab=wanted and true or false
if ab then
b7=true
aA=false
else
aA=b7
end
ck=0
eG=ai()
return gY(ab)
end
function modifiers.mirror_cull_on()
return ab and true or false
end
function modifiers.mirror_cull_live(live)
live=live and true or false
if live==ab then return false end
modifiers.mirror_cull(live)
return true
end
function modifiers.mirror_cull_again()
if not ab and not b7 then return 0 end
if not ab then aA=true end
ck=0
eG=ai()
return gY(ab)
end
function modifiers.wear_mirror(on)
if not on then
modifiers.mirror_signs(false)
i6()
modifiers.mirror_cull(false)
modifiers.forget_mirror_flip()
return true
end
aN=0
modifiers.forget_mirror_flip()
local rM=gm()
modifiers.mirror_cull(modifiers.mirror_live())
return rM
end
local function fp()
if not modifiers.is_on("mirror")then return end
aN=aN+1
if aN<=hq then return end
aN=0
gm()
modifiers.mirror_cull_again()
end
modifiers.mirror_watch=fp
local function ht()
if not ab and not b7 then return false end
ck=ck+1
if ck<ms then return false end
ck=0
local rN=ai()
local moved=rN~=eG
eG=rN
local rO=modifiers.world_reflected()
if rO~=modifiers.cullFlipSeen then
modifiers.cullFlipSeen=rO
moved=true
end
if not ab and not aA and not moved then return false end
local changed=gY(ab,not moved)
if ab then
aA=false
elseif moved or changed>0 then
aA=true
else
aA=false
end
return true
end
modifiers.cull_watch=ht
local function dc(m)
if m==nil or m.playerIndex~=0 then return end
if modifiers.setting("mirror","stick",false)~=true then return end
if not modifiers.mirror_live()then return end
if OF.util.menu_has_screen()then return end
local c=m.controller
if c==nil then return end
c.stickX=-(c.stickX or 0)
if OF.util.optional("camera_config_is_free_cam_enabled",false)==true then return end
c.buttonDown=modifiers.swap_c_sides(c.buttonDown)
c.buttonPressed=modifiers.swap_c_sides(c.buttonPressed)
end
modifiers.mirror_the_stick=dc
do
local aZ=false
function modifiers.mirror_free_turn()
local want=modifiers.setting("mirror","stick",false)==true and modifiers.mirror_live()==true
and OF.util.optional("camera_config_is_free_cam_enabled",false)==true
local u=OF.util
if not want then
if aZ then u.return_setting("cam.invertX","mirror");aZ=false end
return false
end
if not aZ then
local was=u.optional("camera_config_is_x_inverted",false)==true
aZ=u.lend_setting("cam.invertX","mirror","camera_config_is_x_inverted",
"camera_config_invert_x",not was)==true
end
return aZ
end
end
function modifiers.swap_c_sides(word)
if word==nil or L_CBUTTONS==nil or R_CBUTTONS==nil then return word end
local left=OF.util.has_flag(word,L_CBUTTONS)
local right=OF.util.has_flag(word,R_CBUTTONS)
if left==right then return word end
if left then return word-L_CBUTTONS+R_CBUTTONS end
return word-R_CBUTTONS+L_CBUTTONS
end
do
modifiers.MIRROR_SIGNS={"DIALOG_001","DIALOG_088","DIALOG_089","DIALOG_122",
"DIALOG_123","DIALOG_127","DIALOG_138","DIALOG_140"}
local bM={}
local iA=false
function modifiers.swap_left_right(text)
if type(text)~="string"then return text end
local t4={
left="right",right="left",Left="Right",Right="Left",
LEFT="RIGHT",RIGHT="LEFT",
}
return(text:gsub("%f[%a](%a+)%f[%A]",function(word)
return t4[word]or word
end))
end
function modifiers.mirror_signs(on)
if OF.util.binding("smlua_text_utils_dialog_get")==nil then return false end
if on then
for _,name in ipairs(modifiers.MIRROR_SIGNS)do
local id=_G[name]
if id~=nil and not bM[id]then
local entry=OF.util.optional("smlua_text_utils_dialog_get",nil,id)
if entry~=nil and not entry.replaced and type(entry.text)=="string"then
OF.util.optional("smlua_text_utils_dialog_replace",nil,id,
entry.unused or 1,entry.linesPerBox,entry.leftOffset,
entry.width,modifiers.swap_left_right(entry.text))
bM[id]=true
end
end
end
else
for id in pairs(bM)do
OF.util.optional("smlua_text_utils_dialog_restore",nil,id)
end
bM={}
end
iA=on and true or false
return true
end
function modifiers.mirror_signs_watch()
local live=modifiers.mirror_live()==true
if live==iA then return false end
return modifiers.mirror_signs(live)
end
end
function modifiers.mirror_note()
if not modifiers.is_on("mirror")then return nil end
return OF.lang.t("The sky does not flip. Writing reads backwards.")
end
hook_event(HOOK_ON_GEO_PROCESS,cP,{group="FREE",lend="of_modifiers.lua",
route={types={cK}}})
hook_event(HOOK_BEFORE_MARIO_UPDATE,dc,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,fp,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,ht,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,function()modifiers.mirror_signs_watch();modifiers.mirror_free_turn()end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()modifiers.mirror_cull_again()end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_OBJECT_LOAD,function()
if b7 and not ab then aA=true end
end,{group="FREE",lend="of_modifiers.lua"})
local function bw(names)
local tG={}
for _,name in ipairs(names)do
local value=_G[name]
if type(value)=="number"then tG[value]=true end
end
return tG
end
local hu=bw({
"CHAR_SOUND_YAH_WAH_HOO","CHAR_SOUND_HOOHOO","CHAR_SOUND_YAHOO",
"CHAR_SOUND_WAH2","CHAR_SOUND_HERE_WE_GO","CHAR_SOUND_YAHOO_WAHA_YIPPEE",
"CHAR_SOUND_TWIRL_BOUNCE","CHAR_SOUND_LETS_A_GO",
})
local hv=bw({
"CHAR_SOUND_UH","CHAR_SOUND_WHOA","CHAR_SOUND_EEUH","CHAR_SOUND_ATTACKED",
"CHAR_SOUND_OOOF","CHAR_SOUND_OOOF2","CHAR_SOUND_WAAAOOOW",
"CHAR_SOUND_UH2","CHAR_SOUND_UH2_2","CHAR_SOUND_ON_FIRE",
"CHAR_SOUND_DOH",
})
local gp=bw({
"CHAR_SOUND_DYING","CHAR_SOUND_DROWNING","CHAR_SOUND_GAME_OVER",
})
local gq=bw({
"CHAR_SOUND_HRMM","CHAR_SOUND_YAWNING","CHAR_SOUND_SNORING1",
"CHAR_SOUND_SNORING2","CHAR_SOUND_SNORING3","CHAR_SOUND_PANTING_COLD",
"CHAR_SOUND_PANTING","CHAR_SOUND_COUGHING1","CHAR_SOUND_COUGHING2",
"CHAR_SOUND_COUGHING3","CHAR_SOUND_IMA_TIRED",
})
modifiers.VOICE_JUMP,modifiers.VOICE_HURT,modifiers.VOICE_QUIET=
hu,hv,gq
modifiers.VOICE_DYING=gp
function modifiers.voice_for(a_)
if type(a_)~="number"then return nil end
local dH=modifiers.setting("voice","voice",nil)
if dH==nil then return nil end
if dH.silent then return 0 end
local pick
if hu[a_]then pick=dH.jump
elseif gp[a_]then pick=dH.dying or dH.hurt
elseif hv[a_]then pick=dH.hurt
elseif gq[a_]then pick=dH.quiet
else pick=dH.other end
if type(pick)~="number"then return nil end
return pick
end
local function p3(m,eh)
if OF.util.asks(OF.soundedit,"voice_for")then
local rP=OF.soundedit.voice_for(m,eh)
if rP~=nil then return rP end
end
local sound=modifiers.voice_for(eh)
if sound==nil then return nil end
if sound==0 then return 0 end
local obj=m~=nil and m.marioObj or nil
local pos=obj~=nil and obj.header~=nil and obj.header.gfx~=nil
and obj.header.gfx.cameraToObject or nil
local play=OF.util.binding("play_sound")
if pos==nil or play==nil then return nil end
play(sound,pos)
return 0
end
modifiers.speak=p3
hook_event(HOOK_CHARACTER_SOUND,p3,{group="FREE",lend="of_modifiers.lua"})
function modifiers.wear_sun(dir)
if OF.util.binding("set_lighting_dir")==nil then return false end
if OF.util.asks(OF.stretch,"relight")then
OF.stretch.relight(modifiers.level("sun")>0 and dir or nil)
end
if dir==nil then
if modifiers.sunHeld==nil then return true end
for i=0,2 do
OF.util.optional("set_lighting_dir",nil,i,modifiers.sunHeld[i+1])
end
modifiers.sunHeld=nil
return true
end
if modifiers.sunHeld==nil then
modifiers.sunHeld={}
for i=0,2 do
modifiers.sunHeld[i+1]=OF.util.optional("get_lighting_dir",0,i)or 0
end
end
for i=0,2 do
OF.util.optional("set_lighting_dir",nil,i,dir[i+1]or 0)
end
return true
end
do
local j2=30
local bF=nil
local aU=nil
function modifiers.forget_sun_leader()
bF=nil
aU=nil
end
local function hw()
local now=OF.util.optional("get_global_timer",0)or 0
if bF~=nil and now>=bF
and now-bF<j2 then
return aU
end
bF=now
aU={0,1,0}
if not OF.util.asks(OF.gamemodes,"podium")then return aU end
local ok,board=pcall(OF.gamemodes.podium)
if not ok or type(board)~="table"or board[1]==nil then
return aU
end
local top=board[1].localIndex
local me=gMarioStates~=nil and gMarioStates[0]or nil
local them=gMarioStates~=nil and gMarioStates[top]or nil
if top==0 or me==nil or them==nil
or me.pos==nil or them.pos==nil then
return aU
end
local dx=them.pos.x-me.pos.x
local dz=them.pos.z-me.pos.z
local away=math.sqrt(dx*dx+dz*dz)
if away<1 then return aU end
aU={dx/away,0.4,dz/away}
return aU
end
modifiers.leader_dir=hw
function modifiers.sun_wanted()
if modifiers.level("sun")<=0 then return nil end
local dir=modifiers.setting("sun","dir",nil)
if dir~=nil then return dir end
if modifiers.setting("sun","leader",false)==true then
return hw()
end
if modifiers.setting("sun","fromSky",false)==true then
return modifiers.sun_of_the_sky()
end
return nil
end
end
local j3=90*30
local function fq()
local hours=modifiers.setting("sun","hours",nil)
if hours~=true then return end
if OF.util.binding("set_lighting_dir")==nil then return end
local now=OF.util.optional("get_global_timer",0)or 0
local turn=modifiers.setting("sun","turn",j3)
if turn<=0 then turn=j3 end
local angle=(now%turn)/turn*math.pi*2
modifiers.wear_sun({math.sin(angle),math.cos(angle)*0.8,0})
end
modifiers.turn_the_sun=fq
hook_event(HOOK_UPDATE,fq,{group="FREE",lend="of_modifiers.lua"})
do
local i9=0.45
local ei=0.8
local function bZ()
if modifiers.setting("sun","shoulder",nil)~=true then return end
if OF.util.binding("set_lighting_dir")==nil then return end
local j4=gLakituState
if j4==nil or j4.pos==nil or j4.focus==nil then return end
local dx=j4.pos.x-j4.focus.x
local dz=j4.pos.z-j4.focus.z
local away=math.sqrt(dx*dx+dz*dz)
if away<1 then
modifiers.wear_sun({0,1,0})
return
end
modifiers.wear_sun({
dx/away*ei,
i9,
dz/away*ei,
})
end
modifiers.aim_over_the_shoulder=bZ
hook_event(HOOK_UPDATE,bZ,{group="FREE",lend="of_modifiers.lua"})
end
do
local fs=4
local gr=300
local iB=12
local d0="of_kit_cloud_geo"
local b8=5*30
local hx=8
local hy=30
local gs=28
local ft=0x434C4F55
local mx=0.62
local e0=70
local j5=0.5
local gZ=0.09
modifiers.CLOUD_MAX=fs
modifiers.CLOUD_REGEN=gr
modifiers.CLOUD_GAP=iB
modifiers.CLOUD_MODEL=d0
modifiers.CLOUD_LIFE=b8
modifiers.CLOUD_TAG=ft
modifiers.CLOUD_PUFF=hx
modifiers.CLOUD_ORPHAN=90
local mine={}
local ah=0
local eH=nil
local looks=setmetatable({},{__mode="k"})
local a0={}
local spin=0
local regen=0
local cF=9999
local cW=nil
function modifiers.cloud_model()
if cW~=nil then return cW or nil end
local id=nil
if OF.util.optional("mod_file_exists",false,"actors/"..d0..".bin")then
id=OF.util.optional("smlua_model_util_get_id",nil,d0)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then id=nil end
end
cW=id or false
return id
end
function modifiers.forget_cloud_model()cW=nil end
function modifiers.clouds_left()return ah end
function modifiers.cloud_max()
if modifiers.level("cloud")<=0 then return 0 end
return fs
end
function modifiers.cloud_note()
local most=modifiers.cloud_max()
if most<=0 then return nil end
return OF.lang.fill("@ of @ clouds - land to fill them up",tostring(ah),tostring(most))
end
local function t5(o)
return o==nil or not OF.util.alive(o)or o.activeFlags==0
end
local function hold(o)
if o==nil then return nil end
return OF.util.handle(o,id_bhvStaticObject)
end
local function held(h)
if h==nil then return nil end
return OF.util.handle_obj(h)
end
modifiers.cloud_hold,modifiers.cloud_held=hold,held
function modifiers.is_cloud(o)
if t5(o)or id_bhvStaticCheckeredPlatform==nil then return false end
if OF.util.optional("obj_has_behavior_id",0,o,id_bhvStaticCheckeredPlatform)~=1 then
return false
end
return o.oBehParams==ft
end
local function gt()
for _,h in ipairs(a0)do OF.util.handle_drop(h)end
if next(a0)~=nil then a0={}end
end
function modifiers.clear_clouds()
for _,entry in ipairs(mine)do
if modifiers.is_cloud(entry.object)then
OF.util.optional("obj_mark_for_deletion",nil,entry.object)
end
end
mine={}
ah=0
eH=nil
regen,cF=0,9999
gt()
end
function modifiers.cloud_supply()return a0 end
function modifiers.cloud_may_make(m)
if modifiers.cloud_max()<=0 or ah<=0 then return false end
if cF<iB then return false end
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if not OF.util.can_play(0)then return false end
if OF.groups.shares_room()then return false end
local j6=tonumber(m.action)or 0
if not OF.util.has_flag(j6,ACT_FLAG_AIR or 0x00000800)then return false end
if OF.util.has_flag(j6,ACT_FLAG_SWIMMING_OR_FLYING or 0)
and(ACT_FLAG_SWIMMING_OR_FLYING or 0)~=0 then return false end
if OF.util.has_flag(j6,ACT_FLAG_RIDING_SHELL or 0)and(ACT_FLAG_RIDING_SHELL or 0)~=0 then
return false
end
if OF.util.asks(OF.powerups,"b_refused")and OF.powerups.b_refused()then return false end
if modifiers.cloud_b_taken()then return false end
if m.heldObj~=nil then return false end
return true
end
modifiers.CLOUD_SHARES_B={rock=true,shovegrenade=true,grenade=true,hammer=true}
modifiers.CLOUD_BODY_B={cape=true,bellsuit=true,rockroll=true}
function modifiers.cloud_takes_b(key)
if key==nil or modifiers.CLOUD_SHARES_B[key]then return false end
if modifiers.CLOUD_BODY_B[key]then return true end
local p=OF.powerups
if p==nil or type(p.slot_of)~="function"then return true end
return p.slot_of(key)==p.SLOT_FLOWER
end
function modifiers.cloud_b_taken()
if OF.util.asks(OF.powerups,"use_is_b")and not OF.powerups.use_is_b()then return false end
if not OF.util.asks(OF.powerups,"carried_keys")then
return OF.util.asks(OF.powerups,"any_carried")and OF.powerups.any_carried()
end
for _,key in ipairs(OF.powerups.carried_keys())do
if modifiers.cloud_takes_b(key)then return true end
end
return false
end
function modifiers.make_cloud(m)
if spawn_sync_object==nil or id_bhvStaticCheckeredPlatform==nil then return nil end
local yaw=(m.faceAngle~=nil and m.faceAngle.y)or 0
local made=spawn_sync_object(id_bhvStaticCheckeredPlatform,E_MODEL_NONE or 0,
m.pos.x,m.pos.y-gs,m.pos.z,OF.util.spawn_setup(function(o)
o.oBehParams=ft
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
OF.util.optional("obj_scale_xyz",nil,o,mx,1,1)
end))
if made==nil then return nil end
mine[#mine+1]={object=made,frames=b8}
ah=ah-1
cF=0
if m.vel~=nil and(m.vel.y or 0)<0 then m.vel.y=0 end
OF.sounds.play(SOUND_OBJ_FLAME_BLOWN or SOUND_GENERAL_SOFT_LANDING or SOUND_ACTION_TERRAIN_LANDING)
return made
end
function modifiers.cloud_press(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
if not OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON)then return false end
if not modifiers.cloud_may_make(m)then return false end
if modifiers.make_cloud(m)==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON)end
return true
end
function modifiers.cloud_look_at(age,life)
age,life=tonumber(age)or 0,tonumber(life)or b8
local grow=math.min(1,(age+1)/hx)
local size=grow<1 and(0.2+0.95*grow)or(1+0.05*math.sin(age*0.25))
local left=life-age
local p4=230
if left<hy then p4=math.max(0,math.floor(230*left/hy))end
return size,p4
end
local p5={{0,0,1.45},{80,30,1.0},{-80,30,1.0},{40,-70,0.9},{-40,-70,0.9}}
local function pd(platform)
local look=looks[platform]
if look~=nil then return look end
look={}
local own=modifiers.cloud_model()
if own~=nil then
look.own=hold(OF.slots.spawn_non_sync(id_bhvStaticObject,own,
platform.oPosX,platform.oPosY,platform.oPosZ,function(o)
o.oOpacity=255
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
end))
if look.own~=nil then
looks[platform]=look
return look
end
end
for i=1,#p5 do
look[i]=hold(OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_MIST,
platform.oPosX,platform.oPosY,platform.oPosZ,function(o)
OF.util.optional("obj_set_billboard",nil,o)
end))
end
looks[platform]=look
return look
end
local function my(platform)
local look=pd(platform)
local size,p6=modifiers.cloud_look_at(platform.oTimer or 0,b8)
local yaw=platform.oFaceAngleYaw or 0
if look.own~=nil then
local p=held(look.own)
if p~=nil then
local k=size*(p6/230)
p.oPosX,p.oPosY,p.oPosZ=platform.oPosX,platform.oPosY,platform.oPosZ
p.oFaceAngleYaw=yaw
OF.util.optional("obj_scale",nil,p,math.max(0.05,k))
end
return
end
local s,c=sins(yaw),coss(yaw)
for i,puff in ipairs(p5)do
local p=held(look[i])
if p~=nil then
local u2,u3=puff[1]*size,puff[2]*size
p.oPosX=platform.oPosX+u2*c+u3*s
p.oPosY=platform.oPosY+10
p.oPosZ=platform.oPosZ-u2*s+u3*c
p.oOpacity=p6
local k=puff[3]*size*1.6
OF.util.optional("obj_scale",nil,p,k)
end
end
end
local function lg(platform)
local look=looks[platform]
if look==nil then return end
if look.own~=nil then OF.util.handle_drop(look.own)end
for _,h in ipairs(look)do OF.util.handle_drop(h)end
looks[platform]=nil
end
local function lh(m)
local want=(modifiers.cloud_max()>0 and OF.util.can_play(0))and ah or 0
for i=#a0,1,-1 do
if held(a0[i])==nil then table.remove(a0,i)end
end
while#a0>want do
OF.util.handle_drop(table.remove(a0))
end
local own=modifiers.cloud_model()
while#a0<want do
local p
if own~=nil then
p=OF.slots.spawn_non_sync(id_bhvStaticObject,own,m.pos.x,m.pos.y,m.pos.z,
function(o)o.oOpacity=255 end)
else
p=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_MIST,m.pos.x,m.pos.y,m.pos.z,
function(o)OF.util.optional("obj_set_billboard",nil,o)end)
end
if p==nil then break end
a0[#a0+1]=hold(p)
end
spin=(spin+0x300)%0x10000
for i,h in ipairs(a0)do
local p=held(h)
if p~=nil then
local a=spin+(i-1)*math.floor(0x10000/fs)
p.oPosX=m.pos.x+sins(a)*e0
p.oPosY=m.pos.y+20+8*math.sin((spin+i*0x2000)*math.pi/0x8000)
p.oPosZ=m.pos.z+coss(a)*e0
if own~=nil then
OF.util.optional("obj_scale",nil,p,gZ)
else
p.oOpacity=200
OF.util.optional("obj_scale",nil,p,j5)
end
end
end
end
function modifiers.on_solid_ground(m)
if m==nil or m.pos==nil then return false end
local n3=tonumber(m.action)or 0
if OF.util.has_flag(n3,ACT_FLAG_AIR or 0x00000800)then return false end
if OF.util.has_flag(n3,ACT_FLAG_SWIMMING or 0x00002000)then return false end
local floor=m.floor
if floor==nil then return false end
if math.abs(m.pos.y-(m.floorHeight or m.pos.y))>4 then return false end
local o=floor.object
if o~=nil and modifiers.is_cloud(o)then return false end
for _,entry in ipairs(mine)do
local c=entry.object
if modifiers.is_cloud(c)then
local dx,dz=m.pos.x-c.oPosX,m.pos.z-c.oPosZ
local dy=m.pos.y-c.oPosY
if dy>-20 and dy<gs+60 and dx*dx+dz*dz<250*250 then
return false
end
end
end
return true
end
local n4={}
local function fu()
local m=gMarioStates[0]
local t6=gNetworkPlayers[0]
if id_bhvStaticCheckeredPlatform~=nil and obj_get_first_with_behavior_id~=nil then
local j7=n4
if next(j7)~=nil then
for k in pairs(j7)do j7[k]=nil end
end
local o=obj_get_first_with_behavior_id(id_bhvStaticCheckeredPlatform)
local count=0
while o~=nil and count<64 do
count=count+1
if modifiers.is_cloud(o)then
j7[o]=true
my(o)
if(tonumber(o.oTimer)or 0)>b8+modifiers.CLOUD_ORPHAN
and OF.util.asks(OF.slots,"delete_synced")then
OF.slots.delete_synced(o)
end
end
o=obj_get_next_with_same_behavior_id(o)
end
for platform in pairs(looks)do
if not j7[platform]then lg(platform)end
end
end
for index=#mine,1,-1 do
local entry=mine[index]
entry.frames=entry.frames-1
local still=modifiers.is_cloud(entry.object)
if entry.frames<=0 or not still then
if still then
OF.util.optional("obj_mark_for_deletion",nil,entry.object)
end
table.remove(mine,index)
end
end
local most=modifiers.cloud_max()
if most<=0 or m==nil or m.pos==nil or t6==nil then
ah=0
gt()
return
end
if eH~=t6.currLevelNum then
eH=t6.currLevelNum
ah=most
end
cF=cF+1
if ah<most and modifiers.on_solid_ground(m)then
ah=most
end
local ta=OF.util.has_flag(tonumber(m.action)or 0,ACT_FLAG_AIR or 0x00000800)
if ah<most and ta then
regen=regen+1
if regen>=gr then
regen=0
ah=ah+1
end
else
regen=0
end
lh(m)
end
modifiers.cloud_update=fu
hook_event(HOOK_UPDATE,fu,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,modifiers.cloud_press,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
end
do
local bp={11,23,29}
local gu=90
local d1=700
local hz=120
local dd=30
local fv=150
local e9=600
local fw=true
local cx=1
local a8={}
local aH={}
local cX={}
local dI={}
local bq={}
function modifiers.demon_home(mz)
return bq[mz or 0]
end
function modifiers.is_demon_object(jp)
if jp==nil then return false end
local ok,flags=pcall(function()return jp.activeFlags end)
if not ok or type(flags)~="number"or flags==0 then return false end
if OF.util.optional("obj_has_behavior_id",1,jp,id_bhvStaticObject)~=1 then
return false
end
if OF.util.optional("obj_has_model_extended",1,jp,E_MODEL_1UP)~=1 then
return false
end
return true
end
local function cM(mA)
return modifiers.is_demon_object(a8[mA or 0])
end
modifiers.DEMON_SPEEDS=bp
modifiers.DEMON_REACH=gu
modifiers.DEMON_START=d1
function modifiers.spawn_demon_object(x,y,z)
if spawn_non_sync_object==nil or id_bhvStaticObject==nil then
return nil
end
local made=spawn_non_sync_object(id_bhvStaticObject,E_MODEL_1UP,
x,y,z,nil)
if made==nil then return nil end
OF.util.optional("obj_set_billboard",nil,made)
if OF.util.asks(OF.kartitems,"paint")then OF.kartitems.paint(made,"purple1up",true)end
return made
end
function modifiers.demon_sparkle(jq)
if jq==nil then return end
OF.util.optional("spawn_non_sync_object",nil,id_bhvSparkleSpawn,
E_MODEL_NONE,jq.oPosX,jq.oPosY,jq.oPosZ,nil)
end
modifiers.demon_is_ours=cM
function modifiers.demon_allowed(j8)
if j8==nil then return false end
return(OF.util.course_of_level(j8)or 0)>0
end
modifiers.DEMON_OPTS_KEY="ofDemonOpts"
modifiers.DEMON_OPTS_ACTION="demonopt"
modifiers.DEMON_OPTS={
{key="where",name="Where it hunts",
help="which levels a demon may follow you into",
steps={"the fifteen courses","every level but the castle","everywhere"}},
{key="catch",name="When it catches you",
help="what a catch costs the player it reached",
steps={"you die","three wedges of health","back to the level's entry"}},
{key="wake",name="When it starts",
help="whether it waits for your first steps in a level",
steps={"on your first steps","at once"}},
{key="start",name="Where it appears",
help="how far behind you it turns up",
steps={"well behind you","close behind you","far away"},
order={2,1,3}},
{key="after",name="After a catch",
help="whether a player it caught is chased again in the same level",
steps={"another one comes","none until the next level"}},
{key="trail",name="Its sparkle trail",
help="the running 1-UP's sparkles behind every demon",
steps={"shown","hidden"}},
}
local j9={d1,350,1400}
function modifiers.demon_opt(key)
local text=gGlobalSyncTable[modifiers.DEMON_OPTS_KEY]
if type(text)~="string"then text=""end
for index,row in ipairs(modifiers.DEMON_OPTS)do
if row.key==key then
local step=tonumber(string.sub(text,index,index))or 1
if step<1 or step>#row.steps then step=1 end
return step
end
end
return 1
end
function modifiers.reset_options()
if not OF.util.is_host()then return false end
local was=gGlobalSyncTable[modifiers.DEMON_OPTS_KEY]
if was==nil or was==""then return false end
OF.util.publish(modifiers.DEMON_OPTS_KEY,nil)
return true
end
function modifiers.set_demon_opt(key,step,mB)
if mB==nil and not OF.perms.can(modifiers.ROW_RANK)then
return false,"Your rank cannot do that."
end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(modifiers.DEMON_OPTS_ACTION,tonumber(step),nil,
tostring(key))
end
return false,"No host to ask yet - try again in a second."
end
local digits,found={},false
for index,row in ipairs(modifiers.DEMON_OPTS)do
local now=modifiers.demon_opt(row.key)
if row.key==key then
now=math.floor(tonumber(step)or 1)
if now<1 or now>#row.steps then now=1 end
found=true
end
digits[index]=tostring(now)
end
if not found then return false,"No such setting."end
OF.util.publish(modifiers.DEMON_OPTS_KEY,table.concat(digits))
return true
end
function modifiers.reset_demon_opts(mC)
if mC==nil and not OF.perms.can(modifiers.ROW_RANK)then
return false,"Your rank cannot do that."
end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(modifiers.DEMON_OPTS_ACTION,0,nil,"reset")
end
return false,"No host to ask yet - try again in a second."
end
OF.util.publish(modifiers.DEMON_OPTS_KEY,nil)
return true
end
function modifiers.demon_hunts_in(cl)
if cl==nil or cl<=0 then return false end
local where=modifiers.demon_opt("where")
if where==3 then return true end
if where==2 then
return cl~=LEVEL_CASTLE and cl~=LEVEL_CASTLE_GROUNDS
and cl~=LEVEL_CASTLE_COURTYARD
end
return modifiers.demon_allowed(cl)
end
function modifiers.demon_start_distance()
return j9[modifiers.demon_opt("start")]or d1
end
local cG={}
function modifiers.forget_demon_done(mD)cG[mD]=nil end
function modifiers.demon_catch(m)
if m==nil then return end
local p7=modifiers.demon_opt("catch")
if p7==2 then
m.hurtCounter=math.max(m.hurtCounter or 0,12)
elseif p7==3 then
if OF.util.asks(OF.net,"reload_here")then OF.net.reload_here()end
else
m.hurtCounter=31
end
end
local d2=8
function modifiers.demon_note()
local speed=modifiers.setting("demon","speed",nil)
if speed==nil then return nil end
local u5=gNetworkPlayers[0]
if u5==nil or not modifiers.demon_hunts_in(u5.currLevelNum)then
return OF.lang.t("It does not hunt here - see Where it hunts.")
end
local step=bp[speed]or bp[1]
local refused,iC=modifiers.demon_faults()
if(refused or 0)>0 or(iC or 0)>d2 then
return OF.lang.fill("@ per frame - @",step,
tostring(refused or 0).." refused, "
..tostring(iC or 0).." re-made.")
end
if#OF.util.connected_players()>1 then
return OF.lang.fill("@ per frame - @ chases running here.",
step,modifiers.demon_count())
end
return OF.lang.fill("@ per frame - a run is 32.",step)
end
function modifiers.demon_awake(mE)
local index=mE or 0
return a8[index]~=nil and aH[index]~=nil
end
function modifiers.demon_count()
local n=0
for _ in pairs(a8)do n=n+1 end
return n
end
modifiers.demonRefused=0
modifiers.demonStrangers=0
function modifiers.demon_faults()
return modifiers.demonRefused,modifiers.demonStrangers
end
function modifiers.clear_demon(aE)
if aE==nil then
for index in pairs(a8)do modifiers.clear_demon(index)end
aH={}
cX={}
dI={}
bq={}
return
end
if a8[aE]~=nil then
if cM(aE)then
OF.util.optional("obj_mark_for_deletion",nil,a8[aE])
end
a8[aE]=nil
end
aH[aE]=nil
cX[aE]=nil
dI[aE]=nil
bq[aE]=nil
end
local function iD(J,speed)
local m=gMarioStates[J]
local np=gNetworkPlayers[J]
if m==nil or m.pos==nil or np==nil then return end
if not np.connected then
modifiers.clear_demon(J)
return
end
if J~=0 and np.currPositionValid==false then
modifiers.clear_demon(J)
return
end
if cX[J]~=np.currLevelNum
or dI[J]~=np.currAreaIndex then
modifiers.clear_demon(J)
cX[J]=np.currLevelNum
dI[J]=np.currAreaIndex
end
if not modifiers.demon_hunts_in(np.currLevelNum)then
modifiers.clear_demon(J)
return
end
if cG[J]~=nil then
if cG[J]==np.currLevelNum
and modifiers.demon_opt("after")==2 then
return
end
cG[J]=nil
end
if not OF.util.can_play(J)then return end
if a8[J]~=nil and not cM(J)then
a8[J]=nil
aH[J]=nil
bq[J]=nil
modifiers.demonStrangers=modifiers.demonStrangers+1
end
if a8[J]==nil then
if spawn_non_sync_object==nil or id_bhvStaticObject==nil then
return
end
local away=modifiers.demon_start_distance()
local made=modifiers.spawn_demon_object(
m.pos.x-sins(m.faceAngle.y)*away,
m.pos.y+60,
m.pos.z-coss(m.faceAngle.y)*away)
if made==nil then
modifiers.demonRefused=modifiers.demonRefused+1
return
end
a8[J]=made
if J==0 then
OF.util.optional("play_sound",nil,SOUND_GENERAL2_1UP_APPEAR,
gGlobalSoundSource)
end
aH[J]=nil
if modifiers.demon_opt("wake")==2 then
aH[J]=OF.util.optional("get_global_timer",0)or 0
end
bq[J]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
return
end
local a4=a8[J]
if aH[J]==nil then
local home=bq[J]
if home==nil then
bq[J]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
return
end
local dx,dz=m.pos.x-home.x,m.pos.z-home.z
if dx*dx+dz*dz<hz*hz then return end
aH[J]=OF.util.optional("get_global_timer",0)or 0
if J==0 then
OF.notify.show("It has noticed you","bad",4)
end
end
local dx=m.pos.x-a4.oPosX
local dy=m.pos.y+60-a4.oPosY
local dz=m.pos.z-a4.oPosZ
local distance=math.sqrt(dx*dx+dy*dy+dz*dz)
if distance<gu then
if J==0 then
modifiers.demon_catch(m)
end
modifiers.clear_demon(J)
cG[J]=np.currLevelNum
return
end
if distance>0.001 then
local step=bp[speed]or bp[1]
a4.oPosX=a4.oPosX+dx/distance*step
a4.oPosY=a4.oPosY+dy/distance*step
a4.oPosZ=a4.oPosZ+dz/distance*step
local mine=(J or 0)==0
if fw and modifiers.demon_opt("trail")==1 and(mine or cx<=1
or((OF.util.optional("get_global_timer",0)or 0)+J)
%cx==0)then
modifiers.demon_sparkle(a4)
end
end
local ground=OF.util.optional("find_floor_height",nil,
a4.oPosX,a4.oPosY+200,a4.oPosZ)
if ground~=nil and ground>-10000 and a4.oPosY<ground+40 then
a4.oPosY=ground+40
end
end
local function fx()
local speed=modifiers.setting("demon","speed",nil)
if speed==nil then return end
local running=modifiers.demon_count()
local others=math.max(0,running-1)
if others==0 then
cx=1
else
local each=(fv-dd)/others
cx=math.max(1,math.ceil(dd/math.max(1,each)))
end
local held=OF.util.optional("count_unimportant_objects",false)
fw=not(type(held)=="number"and held>e9)
iD(0,speed)
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 then iD(entry.localIndex,speed)end
end
end
modifiers.chase_update=fx
hook_event(HOOK_UPDATE,fx,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
if m==nil then return end
modifiers.clear_demon(m.playerIndex)
modifiers.forget_demon_done(m.playerIndex)
end,{group="FREE",lend="of_modifiers.lua"})
end
function modifiers.wear_eyes(on)
if OF.util.binding("set_first_person_enabled")==nil then return false end
if not on then
if modifiers.eyesHeld==nil then return true end
OF.util.optional("set_first_person_enabled",nil,modifiers.eyesHeld)
modifiers.eyesHeld=nil
return true
end
if modifiers.eyesHeld==nil then
modifiers.eyesHeld=gFirstPersonCamera~=nil
and gFirstPersonCamera.enabled==true or false
end
OF.util.optional("set_first_person_enabled",nil,true)
return true
end
modifiers.eyesBaseHeld=nil
modifiers.eyesRise=nil
modifiers.HEAD_TO_EYE=42
modifiers.ENGINE_EYES=120
modifiers.eyesRiseOf={}
function modifiers.body_drawn(m)
local obj=m~=nil and m.marioObj or nil
if obj==nil or obj.header==nil or obj.header.gfx==nil then return false end
local rQ=obj.header.gfx.node
if rQ==nil or OF.util.has_flag(rQ.flags,GRAPH_RENDER_INVISIBLE or 16)then return false end
return OF.util.optional("get_first_person_enabled",false)~=true
end
function modifiers.eyes_key(m)
if m~=nil and OF.util.asks(OF.charselect,"body_key")then
local key=OF.charselect.body_key(m.playerIndex)
if key~=nil then return key end
end
return m~=nil and m.character~=nil and m.character.type or 0
end
function modifiers.eyes_scale(m)
local u6=m~=nil and m.marioObj~=nil and m.marioObj.header.gfx.scale or nil
local y=u6~=nil and u6.y or 1
if type(y)~="number"or y<0.1 then y=1 end
return y
end
modifiers.EYE_STAND={[0]=120,[1]=124,[2]=104,[3]=138,[4]=128}
modifiers.EYE_TRUST=0.12
modifiers.eyeLast={x=nil,y=nil,z=nil}
function modifiers.eye_stand(m)
local t=m~=nil and m.character~=nil and m.character.type or 0
local rR=modifiers.EYE_STAND[t]or modifiers.ENGINE_EYES
if m~=nil and OF.util.asks(OF.charselect,"size_ratio")then
rR=rR*OF.charselect.size_ratio(m.playerIndex)
end
return rR
end
function modifiers.clean_eye_frame(m)
local p,cm=m.pos,modifiers.eyeLast
local still=cm.x~=nil and math.abs(p.x-cm.x)<0.5 and math.abs(p.y-cm.y)<0.5
and math.abs(p.z-cm.z)<0.5
cm.x,cm.y,cm.z=p.x,p.y,p.z
if not still or m.action~=ACT_IDLE then return false end
local f=m.floor
if f==nil or f.object~=nil or f.normal==nil or f.normal.y<0.99 then return false end
return math.abs(p.y-(m.floorHeight or p.y))<1
end
function modifiers.sample_eyes(m)
if m==nil or m.marioBodyState==nil or m.marioBodyState.headPos==nil then return false end
if not modifiers.clean_eye_frame(m)then return false end
if not modifiers.body_drawn(m)then return false end
local key=modifiers.eyes_key(m)
if type(key)=="number"then return false end
local rise=(m.marioBodyState.headPos.y-m.pos.y)/modifiers.eyes_scale(m)+modifiers.HEAD_TO_EYE
local base=modifiers.eye_stand(m)
if type(rise)~="number"or math.abs(rise-base)>base*modifiers.EYE_TRUST then return false end
local was=modifiers.eyesRiseOf[key]
modifiers.eyesRiseOf[key]=was==nil and rise or was+(rise-was)*0.2
return true
end
function modifiers.eyes_following()
return modifiers.eyesBaseHeld~=nil
end
function modifiers.follow_eyes()
local lP=gFirstPersonCamera
if lP==nil or lP.offset==nil then return false end
modifiers.sample_eyes(gMarioStates[0])
if modifiers.eyesHeld==nil and lP.enabled~=true then
if modifiers.eyesBaseHeld~=nil then
lP.offset.y=modifiers.eyesBaseHeld
modifiers.eyesBaseHeld=nil
end
modifiers.eyesRise=nil
modifiers.eyesDrop=nil
return false
end
if modifiers.setting("view","lift",nil)~=nil then return false end
local m=gMarioStates[0]
if m==nil then return false end
local kept=modifiers.eyesRiseOf[modifiers.eyes_key(m)]or modifiers.eye_stand(m)
modifiers.eyesRise=(kept-modifiers.HEAD_TO_EYE)*modifiers.eyes_scale(m)
if modifiers.eyesBaseHeld==nil then
local C=OF.camset
local added=C~=nil and type(C.look)=="table"and tonumber(C.look.eyeAdded)or 0
modifiers.eyesBaseHeld=(lP.offset.y or 0)-added
end
local stand=modifiers.eyesRise+modifiers.HEAD_TO_EYE
local keep=OF.util.asks(OF.shooter,"eyes_low")and OF.shooter.eyes_low(m)or nil
local target=type(keep)=="number"and math.max(0,stand*(1-keep))or 0
local drop=modifiers.eyesDrop or 0
drop=drop+(target-drop)*0.3
if math.abs(drop-target)<0.5 then drop=target end
modifiers.eyesDrop=drop
local C=OF.camset
local mine=OF.util.asks(C,"eye_want")and C.eye_want()or 0
lP.offset.y=modifiers.eyesBaseHeld
+(stand-modifiers.ENGINE_EYES)-drop+mine
return true
end
do
local ka="aimL"
local bN,a5=false,nil
do
local cH=OF.bind("camera_config_get_centering",false)
function modifiers.keep_l_clear()
local li=gFirstPersonCamera
local eI=false
local modes=OF.gamemodes
if modes~=nil and modes.AIM_ON_L~=nil and modes.is_running()then
local mode=modes.current()
eI=mode~=nil and modes.AIM_ON_L[mode.key]==true
and OF.groups.plays(0)==true
end
if not eI and OF.util.asks(OF.arms,"gun_up")then eI=OF.arms.gun_up()==true end
local qB=not eI and modifiers.eyesHeld~=nil
if li~=nil and li.centerL~=nil then
if eI then
if a5==nil then a5=li.centerL end
if li.centerL~=false then li.centerL=false end
elseif qB then
local own=OF.util.optional("camera_config_get_centering",true)==true
if a5==nil then a5=li.centerL end
if li.centerL~=own then li.centerL=own end
elseif a5~=nil then
if li.centerL==false then li.centerL=a5 end
a5=nil
end
end
if eI and(not bN
or cH()~=false)then
bN=OF.util.lend_setting("cam.centering",ka,
"camera_config_get_centering","camera_config_enable_centering",false)==true
elseif bN and not eI then
OF.util.return_setting("cam.centering",ka)
bN=false
end
end
end
end
function modifiers.wear_view(rS)
local get={
"camera_romhack_get_zoomed_in_dist","camera_romhack_get_zoomed_out_dist",
"camera_romhack_get_zoomed_in_height","camera_romhack_get_zoomed_out_height",
}
local rT={
"camera_romhack_set_zoomed_in_dist","camera_romhack_set_zoomed_out_dist",
"camera_romhack_set_zoomed_in_height","camera_romhack_set_zoomed_out_height",
}
if OF.util.binding(rT[1])==nil then return false end
if rS==nil then
if modifiers.viewHeld==nil then return true end
for i=1,4 do
OF.util.optional(rT[i],nil,modifiers.viewHeld[i])
end
OF.util.optional("camera_set_romhack_override",nil,modifiers.viewHeld[5])
OF.util.optional("camera_romhack_allow_only_mods",nil,0)
OF.util.return_free_cam("viewModifier")
OF.util.reset_camera_overrides()
modifiers.viewHeld=nil
return true
end
if modifiers.viewHeld==nil then
local was={}
for i=1,4 do was[i]=OF.util.optional(get[i],nil)end
was[5]=OF.util.optional("camera_get_romhack_override",nil)
modifiers.viewHeld=was
end
OF.util.lend_free_cam("viewModifier")
OF.util.optional("camera_romhack_allow_only_mods",nil,1)
OF.util.optional("camera_set_romhack_override",nil,RCO_ALL_INCLUDING_VANILLA)
for i=1,4 do
OF.util.optional(rT[i],nil,rS[i])
end
return true
end
modifiers.VISION_KEY="ofVision"
modifiers.LOOKS={
{name="blacklight",
blurb="violet light, a haze and a purple edge",
look={},
mods={shading="blacklight",fog="a violet haze",
overlay="a purple edge"}},
{name="horror",
blurb="a horror light, a crimson fog and a flickering edge",
look={},
mods={shading="horror",fog="a crimson fog",
overlay="a red edge, flickering"}},
{name="retro TV",
blurb="phosphor green light under the lines of an old TV",
look={},
mods={shading="phosphor",overlay="an old TV"}},
{name="black and white",
blurb="every colour drained out - the world in grey",
look={
{SHADER_FLAG_SATURATION,0.0},
}},
{name="an old photograph",
blurb="faded and warm, like a print left in a drawer",
look={
{SHADER_FLAG_SATURATION,0.25},
{SHADER_FLAG_HUE,0.08},
{SHADER_FLAG_CONTRAST,0.85},
}},
{name="a comic book",
blurb="loud colour in a few flat shades, hard-edged",
look={
{SHADER_FLAG_POSTERIZATION,3.0},
{SHADER_FLAG_CONTRAST,1.35},
{SHADER_FLAG_SATURATION,1.4},
}},
{name="a CRT in 1996",
blurb="banded and stippled, under lines across the glass",
look={
{SHADER_FLAG_SCANLINES,6.0},
{SHADER_FLAG_POSTERIZATION,6.0},
{SHADER_FLAG_DITHERING,1.0},
}},
{name="night vision",
blurb="green and hard, as through a scope",
look={
{SHADER_FLAG_SATURATION,0.0},
{SHADER_FLAG_HUE,0.33},
{SHADER_FLAG_CONTRAST,1.6},
{SHADER_FLAG_BRIGHTNESS,1.3},
}},
{name="a fever dream",
blurb="colour spun round the wheel, past real",
look={
{SHADER_FLAG_HUE,0.5},
{SHADER_FLAG_SATURATION,2.2},
{SHADER_FLAG_CONTRAST,1.2},
}},
{name="a photo negative",
blurb="every channel reflected through mid grey",
look={
{SHADER_FLAG_CONTRAST,-1.0},
}},
}
modifiers.VISION_DIALS={
{flag=SHADER_FLAG_HUE,name="Hue",
blurb="every colour walked round the wheel - a ring: A the lobby's, Z your screen",
from=0,to=1,step=0.05,rest=0.0,ring=true},
{flag=SHADER_FLAG_SATURATION,name="Saturation",
blurb="how much colour the world keeps",
from=0,to=3,step=0.1,rest=1.0},
{flag=SHADER_FLAG_BRIGHTNESS,name="Brightness",
blurb="lifts the picture before the contrast",
from=0,to=3,step=0.1,rest=1.0},
{flag=SHADER_FLAG_CONTRAST,name="Contrast",
blurb="pushes light and dark apart - under zero it swaps them",
from=-1,to=3,step=0.05,rest=1.0},
{flag=SHADER_FLAG_EXPOSURE,name="Exposure",
blurb="lifts the picture after the contrast",
from=0,to=3,step=0.1,rest=1.0},
{flag=SHADER_FLAG_POSTERIZATION,name="Posterization",
blurb="how many shades a colour is cut to",
from=1,to=16,step=1,rest=8.0},
{flag=SHADER_FLAG_SCANLINES,name="Scanlines",
blurb="dark lines drawn across the picture",
from=0,to=10,step=0.5,rest=1.0},
}
modifiers.VISION_DITHER=SHADER_FLAG_DITHERING
local bx=","
local function al()
local dials={}
for index,dial in ipairs(modifiers.VISION_DIALS)do
dials[index]=dial.rest
end
return dials,false
end
function modifiers.vision_pack(dials,rU)
local parts={}
for index in ipairs(modifiers.VISION_DIALS)do
parts[index]=string.format("%.2f",dials[index]or 0)
end
table.insert(parts,rU and"1"or"0")
return table.concat(parts,bx)
end
function modifiers.vision_parse(text)
local dials,kb=al()
if type(text)~="string"or text==""then return dials,kb end
local index=0
for field in string.gmatch(text,"[^"..bx.."]+")do
index=index+1
if index<=#modifiers.VISION_DIALS then
local value=tonumber(field)
if value~=nil then
local dial=modifiers.VISION_DIALS[index]
dials[index]=OF.util.clamp(value,dial.from,dial.to)
end
elseif index==#modifiers.VISION_DIALS+1 then
kb=(field=="1")
end
end
return dials,kb
end
function modifiers.vision()
return modifiers.vision_parse(gGlobalSyncTable[modifiers.VISION_KEY])
end
local g_="visionMine"
local gv="visionMineOn"
local aD=nil
local U=nil
local function iE(one,two)
if one==nil or two==nil then return false end
return math.abs(one-two)<0.001
end
local function lj(text)
local at,hA={},nil
if type(text)~="string"or text==""then return at,hA end
local index=0
for field in string.gmatch(text..bx,
"([^"..bx.."]*)"..bx)do
index=index+1
if index<=#modifiers.VISION_DIALS then
local value=tonumber(field)
if value~=nil then
local dial=modifiers.VISION_DIALS[index]
at[index]=OF.util.clamp(value,dial.from,dial.to)
end
elseif index==#modifiers.VISION_DIALS+1 then
if field=="1"then hA=true
elseif field=="0"then hA=false end
end
end
return at,hA
end
local function gw()
local parts={}
for index in ipairs(modifiers.VISION_DIALS)do
local value=aD[index]
parts[index]=value==nil and""or string.format("%.2f",value)
end
parts[#modifiers.VISION_DIALS+1]=
(U==true and"1")or(U==false and"0")or""
return table.concat(parts,bx)
end
local function fy()
if U~=nil then return true end
for index in ipairs(modifiers.VISION_DIALS)do
if aD[index]~=nil then return true end
end
return false
end
local function br()
if aD~=nil then return end
local n5=OF.store.load(g_,"")or""
local was=OF.store.load(gv,"")or""
if was~=""then
aD,U={},nil
if was=="true"then
local dials,rV=modifiers.vision_parse(n5)
for index in ipairs(modifiers.VISION_DIALS)do
aD[index]=dials[index]
end
U=rV
end
OF.util.store(g_,fy()and gw()or"")
OF.util.store(gv,"")
return
end
aD,U=lj(n5)
end
local function cY()
if not OF.util.store(g_,fy()and gw()or"")then
return false,"That did not fit in the save file."
end
modifiers.mine_changed()
return true
end
function modifiers.vision_mine_state(what)
br()
if what=="dither"then
if U==nil then return nil end
local _,room=modifiers.vision()
if U==room then return nil end
return U
end
local dial=modifiers.VISION_DIALS[what]
if dial==nil then return nil end
local value=aD[what]
if value==nil then return nil end
local room=modifiers.vision()[what]
if iE(value,room)then return nil end
if iE(value,dial.rest)then return false end
return true
end
function modifiers.vision_mine_value(index)
br()
if modifiers.vision_mine_state(index)==nil then return nil end
return aD[index]
end
function modifiers.vision_mine_any()
if modifiers.vision_mine_state("dither")~=nil then return true end
for index in ipairs(modifiers.VISION_DIALS)do
if modifiers.vision_mine_state(index)~=nil then return true end
end
return false
end
function modifiers.vision_in_force(lk)
if not lk and(modifiers.round_holds()or modifiers.select_holds())then
return al()
end
br()
local dials,hB=modifiers.vision()
local place=modifiers.placeVision
if place~=nil and modifiers.look_from(dials,hB)==nil then
for index in ipairs(modifiers.VISION_DIALS)do dials[index]=place.dials[index]end
hB=place.dither
end
for index in ipairs(modifiers.VISION_DIALS)do
if aD[index]~=nil then dials[index]=aD[index]end
end
if U~=nil then hB=U end
return dials,hB
end
local function fz(dials,rW)
br()
for index in ipairs(modifiers.VISION_DIALS)do
aD[index]=dials[index]
if modifiers.vision_mine_state(index)==nil then aD[index]=nil end
end
U=rW and true or false
if modifiers.vision_mine_state("dither")==nil then U=nil end
return cY()
end
function modifiers.look_from(dials,rX)
local look={}
for index,dial in ipairs(modifiers.VISION_DIALS)do
local value=dials[index]
if value~=nil and math.abs(value-dial.rest)>0.001 then
table.insert(look,{dial.flag,value})
end
end
if rX then table.insert(look,{modifiers.VISION_DITHER,1.0})end
if#look==0 then return nil end
return look
end
function modifiers.vision_look()
return modifiers.look_from(modifiers.vision())
end
function modifiers.look()
return modifiers.look_from(modifiers.vision_in_force())
end
modifiers.DIAL_ACTION="visiondial"
modifiers.DITHER_ACTION="visiondither"
function modifiers.hold(tb,key,value)
if OF.util.asks(OF.panel,"want")then return OF.panel.want(tb,key,value)end
return false
end
function modifiers.held(tc,key,rY)
if OF.util.asks(OF.panel,"wanted")then return OF.panel.wanted(tc,key,rY)end
return nil
end
function modifiers.set_dial(index,value)
local dial=modifiers.VISION_DIALS[index]
if dial==nil then return false,"No such dial."end
if not OF.perms.can("vision")then return false,"Your rank cannot do that."end
local kc=OF.util.clamp(tonumber(value)or dial.rest,dial.from,dial.to)
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does(modifiers.DIAL_ACTION,index,kc)
if ok then modifiers.hold("vision",index,tonumber(string.format("%.2f",kc)))end
return ok,why
end
local dials,rZ=modifiers.vision()
dials[index]=kc
return modifiers.publish_vision(dials,rZ)
end
function modifiers.set_dial_mine(index,value)
local dial=modifiers.VISION_DIALS[index]
if dial==nil then return false,"No such dial."end
br()
if value==nil then
aD[index]=nil
else
aD[index]=OF.util.clamp(tonumber(value)or dial.rest,
dial.from,dial.to)
if modifiers.vision_mine_state(index)==nil then aD[index]=nil end
end
return cY()
end
function modifiers.set_dither(on)
if not OF.perms.can("vision")then return false,"Your rank cannot do that."end
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does(modifiers.DITHER_ACTION,on and 1 or 0)
if ok then modifiers.hold("vision","dither",on and true or false)end
return ok,why
end
local dials=modifiers.vision()
return modifiers.publish_vision(dials,on and true or false)
end
function modifiers.set_dither_mine(state)
br()
if state~=true and state~=false then state=nil end
U=state
if modifiers.vision_mine_state("dither")==nil then U=nil end
return cY()
end
function modifiers.vision_snapshot()
local n6=gGlobalSyncTable[modifiers.VISION_KEY]
if type(n6)~="string"then return""end
return n6
end
function modifiers.borrow_vision(b9)
if not OF.util.is_host()then return false end
if type(b9)~="string"then b9=""end
local rest=modifiers.vision_pack(al())
if b9~=""then
local dials,r_=modifiers.vision_parse(b9)
b9=modifiers.vision_pack(dials,r_)
else
b9=rest
end
local now=modifiers.vision_snapshot()
if now==b9 then return false end
if now==""and b9==rest then return false end
OF.util.publish(modifiers.VISION_KEY,b9)
return true
end
function modifiers.vision_is_on()
local rest=modifiers.vision_pack(al())
local now=modifiers.vision_snapshot()
return now~=""and now~=rest
end
function modifiers.clear_vision()
if not OF.perms.can("vision")then return false,"Your rank cannot do that."end
local dials,r0=al()
return modifiers.publish_vision(dials,r0)
end
function modifiers.clear_vision_mine()
local dials,r1=al()
return fz(dials,r1)
end
function modifiers.forget_vision_mine()
br()
aD,U={},nil
return cY()
end
local function ca(name)
local look=modifiers.look_named(name)
if look==nil then return nil end
local dials,n7=al()
for _,pair in ipairs(look)do
local flag,value=pair[1],pair[2]
if flag==modifiers.VISION_DITHER then
n7=true
else
for index,dial in ipairs(modifiers.VISION_DIALS)do
if dial.flag==flag then
dials[index]=OF.util.clamp(value,dial.from,dial.to)
end
end
end
end
return dials,n7
end
modifiers.AIR_KEYS={"shading","fog","overlay"}
function modifiers.preset_mods(name)
for _,step in ipairs(modifiers.LOOKS)do
if step.name==name then
if type(step.mods)~="table"then return nil end
local out={}
for key,stop in pairs(step.mods)do
local entry=modifiers.BY_KEY[key]
if entry~=nil then out[key]=modifiers.stop_named(entry,stop)or 0 end
end
return out
end
end
return nil
end
function modifiers.room_stop(key)
local n8=(modifiers.active()or{})[key]or 0
return tonumber(modifiers.held("mod",key,n8)or n8)or 0
end
function modifiers.seen_stop(key)
local mine=nil
if modifiers.mine~=nil then mine=modifiers.mine[key]end
if mine==true then return modifiers.mine_level(key)end
if mine==false then return 0 end
return modifiers.room_stop(key)
end
function modifiers.load_preset(name)
if not OF.perms.can("vision")then return false,"Your rank cannot do that."end
local dials,r2=ca(name)
if dials==nil then return false,"No such preset."end
return modifiers.publish_vision(dials,r2)
end
function modifiers.load_preset_mine(name)
local dials,r3=ca(name)
if dials==nil then return false,"No such preset."end
local mods=modifiers.preset_mods(name)or{}
local before=modifiers.seen_preset()
local was=(before~=nil and before~=name)and(modifiers.preset_mods(before)or{})or{}
local ok,why=fz(dials,r3)
for _,key in ipairs(modifiers.AIR_KEYS)do
local want=mods[key]
if want==nil and(was[key]or 0)>0 and modifiers.seen_stop(key)==was[key]then want=0 end
if want~=nil and want>0 then
local u7,t7=modifiers.set_mine_level(key,want)
if not u7 and ok then ok,why=false,t7 end
elseif want~=nil and modifiers.seen_stop(key)>0 then
if modifiers.room_stop(key)>0 then
modifiers.set_mine(key,false)
else
modifiers.set_mine(key,nil)
end
end
end
return ok,why
end
function modifiers.preset_state(name)
local dials,r4=ca(name)
if dials==nil then return false,nil end
local want=modifiers.vision_pack(dials,r4)
local mods=modifiers.preset_mods(name)or{}
local function air(pe)
for key,at in pairs(mods)do
if pe(key)~=at then return false end
end
return true
end
local lQ=modifiers.vision_pack(modifiers.vision())==want and air(modifiers.room_stop)
local lR=modifiers.vision_mine_any()
for key in pairs(mods)do
if modifiers.mine~=nil and modifiers.mine[key]~=nil then lR=true end
end
local fB=nil
if lR then
local t8,mF=modifiers.vision_in_force(true)
if modifiers.vision_pack(t8,mF)==want and air(modifiers.seen_stop)then
fB=true
elseif lQ then
fB=false
end
end
return lQ,fB
end
function modifiers.toggle_preset(name)
local qC=modifiers.preset_state(name)
local mods=modifiers.preset_mods(name)or{}
if qC then
local ok,why=true,nil
if modifiers.vision_is_on()then ok,why=modifiers.clear_vision()end
for _,key in ipairs(modifiers.AIR_KEYS)do
if(mods[key]or 0)>0 and modifiers.room_stop(key)>0 then
local fine,r5=modifiers.set_level(key,0)
if not fine then return fine,r5 end
end
end
return ok,why
end
local before=modifiers.room_preset()
local was=before~=nil and(modifiers.preset_mods(before)or{})or{}
local ok,why=modifiers.load_preset(name)
if not ok then return ok,why end
for _,key in ipairs(modifiers.AIR_KEYS)do
local want=mods[key]
if want==nil and(was[key]or 0)>0 and modifiers.room_stop(key)==was[key]then want=0 end
if want~=nil and modifiers.room_stop(key)~=want then
local fine,r6=modifiers.set_level(key,want)
if not fine then return fine,r6 end
end
end
return ok,why
end
function modifiers.preset_mine_step(name,n9,qD)
local iF=OF.panel.next_mine(n9,qD)
if iF==true then return modifiers.load_preset_mine(name)end
local mods=modifiers.preset_mods(name)or{}
if iF==false then
local ok,why=modifiers.clear_vision_mine()
for _,key in ipairs(modifiers.AIR_KEYS)do
if(mods[key]or 0)>0 and modifiers.room_stop(key)>0 then modifiers.set_mine(key,false)end
end
return ok,why
end
local ok,why=modifiers.forget_vision_mine()
for _,key in ipairs(modifiers.AIR_KEYS)do
if mods[key]~=nil and modifiers.mine~=nil and modifiers.mine[key]~=nil then
modifiers.set_mine(key,nil)
end
end
return ok,why
end
function modifiers.room_preset()
for _,step in ipairs(modifiers.LOOKS)do
if(modifiers.preset_state(step.name))then return step.name end
end
return nil
end
function modifiers.seen_preset()
for _,step in ipairs(modifiers.LOOKS)do
local qE,iG=modifiers.preset_state(step.name)
if iG==true or(iG==nil and qE)then return step.name end
end
return nil
end
function modifiers.open_hue_ring(index,lobby)
local dial=modifiers.VISION_DIALS[index]
if dial==nil or not OF.util.asks(OF.cwheel,"open_screen")then return false,"No such dial."end
if lobby and not OF.perms.can("vision")then return false,"Your rank cannot do that."end
local oa=modifiers.vision()
local turn=oa[index]or dial.rest
if not lobby then
local mine=modifiers.vision_mine_value(index)
if mine~=nil and modifiers.vision_mine_state(index)==true then turn=mine end
end
return OF.cwheel.open_screen({
kind="ring",turn=turn,
title=OF.lang.t(lobby and"Hue - the lobby's"or"Hue - your screen"),
keep=function(value)
value=math.floor(OF.util.clamp(value,dial.from,dial.to)*100+0.5)/100
if value>=dial.to then value=dial.from end
if lobby then OF.util.report(modifiers.set_dial(index,value))
else OF.util.report(modifiers.set_dial_mine(index,value))end
end,
})
end
function modifiers.set_vision_here(mG,r7)
if not OF.util.is_host()then return false,"Only the host sets these."end
if mG==nil then return false,"Who asked?"end
if OF.perms.tier(mG)<OF.perms.required("vision",mG)then
return false,"Your rank cannot do that."
end
local dials,r8=modifiers.vision_parse(r7)
OF.util.publish(modifiers.VISION_KEY,modifiers.vision_pack(dials,r8))
return true
end
function modifiers.set_vision_dial_here(mH,index,value)
if not OF.util.is_host()then return false,"Only the host sets these."end
if mH==nil then return false,"Who asked?"end
if OF.perms.tier(mH)<OF.perms.required("vision",mH)then
return false,"Your rank cannot do that."
end
local dials,ob=modifiers.vision()
if index=="dither"then
ob=tonumber(value)==1
else
local at=math.floor(tonumber(index)or 0)
local dial=modifiers.VISION_DIALS[at]
if dial==nil or tonumber(value)==nil then return false,"No such dial."end
dials[at]=OF.util.clamp(tonumber(value),dial.from,dial.to)
end
OF.util.publish(modifiers.VISION_KEY,modifiers.vision_pack(dials,ob))
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()
if not OF.util.asks(OF.net,"register_action")then return end
OF.net.register_action(modifiers.DIAL_ACTION,"vision",function(td,index,value)
return modifiers.set_vision_dial_here(td,index,value)
end)
OF.net.register_action(modifiers.DITHER_ACTION,"vision",function(te,on)
return modifiers.set_vision_dial_here(te,"dither",on)
end)
OF.net.register_action(modifiers.COLOUR_ACTION,modifiers.ROW_RANK,function(tf,id,u8)
return modifiers.set_colour_here(tf,tostring(id or""),tostring(u8 or""))
end)
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.publish_vision(dials,r9)
local oc=modifiers.vision_pack(dials,r9)
if OF.util.is_host()then
OF.util.publish(modifiers.VISION_KEY,oc)
return true
end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("vision",oc)
end
return false,"No host to ask yet - try again in a second."
end
hook_on_sync_table_change(gGlobalSyncTable,"ofVision",0,
function()
if OF.util.asks(OF.guard,"repair")
and OF.guard.repair(modifiers.VISION_KEY)then
return
end
modifiers.wear_look(modifiers.look())
end)
hook_on_sync_table_change(gGlobalSyncTable,"ofColours",0,
function()
if OF.util.asks(OF.guard,"repair")
and OF.guard.repair(modifiers.COLOURS_KEY)then
return
end
modifiers.free_colours_moved()
end)
local eJ=nil
function modifiers.look_over(look)
eJ=look
return modifiers.wear_look(modifiers.look())
end
function modifiers.look_overridden()
return eJ~=nil
end
function modifiers.look_named(name)
for _,entry in ipairs(modifiers.LOOKS)do
if entry.name==name then return entry.look end
end
return nil
end
function modifiers.wear_look(look)
if set_shader_flag_enabled==nil or set_shader_flag_value==nil then
return false
end
if eJ~=nil then look=eJ end
for flag in pairs(modifiers.shaderHeld)do
set_shader_flag_value(flag,hm[flag]or 0.0)
set_shader_flag_enabled(flag,false)
end
modifiers.shaderHeld={}
if look==nil then return true end
for _,pair in ipairs(look)do
local flag,value=pair[1],pair[2]
if flag~=nil then
set_shader_flag_value(flag,value)
set_shader_flag_enabled(flag,true)
modifiers.shaderHeld[flag]=true
end
end
return true
end
local aO=SEQ_PLAYER_LEVEL
modifiers.musicHeld=modifiers.musicHeld or nil
local function pf(value)
return math.floor(value)&0xFFFF
end
local function ej(m)
local speed=math.abs(tonumber(m~=nil and m.forwardVel or 0)or 0)
if speed<=0 then return 0 end
if speed>=48.0 then return 1 end
return speed/48.0
end
modifiers.speed_fraction=ej
modifiers.TEMPO_CEILING=14360
modifiers.studioPace=modifiers.studioPace or nil
function modifiers.studio_wants(m)
local bs,shift=1,0
local tempo=modifiers.setting("mspeed","tempo",nil)
local low=modifiers.setting("mspeed","low",nil)
local high=modifiers.setting("mspeed","high",nil)
if low~=nil and high~=nil then
tempo=low+(high-low)*ej(m)
end
if tempo~=nil then bs=bs*tempo/100 end
shift=shift+(modifiers.setting("mkeys","trans",0)or 0)
local pitch=modifiers.setting("mpitch","pitch",0)or 0
if pitch~=0 then
bs=bs*2^(pitch/12)
shift=shift+pitch
end
if type(modifiers.studioPace)=="number"and modifiers.studioPace>0 then
bs=bs*modifiers.studioPace
end
local own=modifiers.studioMode
if type(own)~="table"then own=modifiers.round_studio()end
if type(own)=="table"then
if type(own.speed)=="number"and own.speed>0 then bs=bs*own.speed end
if type(own.keys)=="number"then shift=shift+math.floor(own.keys)end
if type(own.pitch)=="number"and own.pitch~=0 then
bs=bs*2^(own.pitch/12)
shift=shift+math.floor(own.pitch)
end
end
return bs,shift
end
function modifiers.round_studio()
local M=OF.music
if M==nil or M.round_hides==nil or not M.round_hides()then return nil end
local vH=OF.gamemodes
local mode=vH~=nil and vH.current~=nil and vH.current()or nil
if mode==nil or type(mode.musicStudio)~="table"then return nil end
local want=M.round_wants()
if type(want)~="number"or want<=0 then return nil end
return mode.musicStudio
end
modifiers.roundStudioOn=false
function modifiers.round_studio_tick()
local spec=modifiers.round_studio()
if spec==nil and not modifiers.roundStudioOn then return false end
modifiers.roundStudioOn=spec~=nil
return modifiers.studio_hold(gMarioStates~=nil and gMarioStates[0]or nil)
end
modifiers.studioMode=modifiers.studioMode or nil
function modifiers.studio_mode(spec,m)
if type(spec)~="table"then spec=nil end
modifiers.studioMode=spec
if m==nil and gMarioStates~=nil then m=gMarioStates[0]end
return modifiers.studio_hold(m)
end
function modifiers.studio_hold(m)
if aO==nil then return false end
if OF.util.binding("sequence_player_set_tempo")==nil then return false end
local kd,shift=modifiers.studio_wants(m)
local held=modifiers.musicHeld
if held==nil then
if kd==1 and shift==0 then return true end
held={}
modifiers.musicHeld=held
end
local now=OF.util.optional("sequence_player_get_tempo",nil,aO)
if kd~=1 then
if type(now)~="number"then return false end
if held.wroteTempo==nil or now~=held.wroteTempo then held.tempo=now end
local want=math.floor(held.tempo*kd)
local lS=math.max(modifiers.TEMPO_CEILING,held.tempo)
if want>lS then want=lS end
if want<1 then want=1 end
held.wroteTempo=want
if want~=now then
OF.util.optional("sequence_player_set_tempo",nil,aO,want)
end
elseif held.wroteTempo~=nil then
if now==held.wroteTempo then
OF.util.optional("sequence_player_set_tempo",nil,aO,
held.tempo)
end
held.wroteTempo,held.tempo=nil,nil
end
local key=OF.util.optional("sequence_player_get_transposition",nil,
aO)
if shift~=0 then
if type(key)~="number"then return false end
if held.wroteTrans==nil or key~=held.wroteTrans then held.trans=key end
held.wroteTrans=pf(held.trans+shift)
if held.wroteTrans~=key then
OF.util.optional("sequence_player_set_transposition",nil,
aO,held.wroteTrans)
end
elseif held.wroteTrans~=nil then
if key==held.wroteTrans then
OF.util.optional("sequence_player_set_transposition",nil,
aO,held.trans)
end
held.wroteTrans,held.trans=nil,nil
end
if held.wroteTempo==nil and held.wroteTrans==nil then
modifiers.musicHeld=nil
end
return true
end
function modifiers.studio_pace(fC,m)
if type(fC)~="number"or fC<=0 or fC==1 then fC=nil end
modifiers.studioPace=fC
if m==nil and gMarioStates~=nil then m=gMarioStates[0]end
return modifiers.studio_hold(m)
end
function modifiers.studio_stream()
return{
freq=modifiers.setting("rtape","freq",1)or 1,
gain=modifiers.setting("rvolume","gain",1)or 1,
once=modifiers.setting("rloop","once",false)==true,
}
end
modifiers.STUDIO_KEYS={"mspeed","mkeys","mpitch","bank",
"rtape","rvolume","rloop"}
function modifiers.studio_reset(keys)
local moved=0
local lobby=OF.util.asks(OF.perms,"can")and OF.perms.can(modifiers.ROW_RANK)
for _,key in ipairs(keys or modifiers.STUDIO_KEYS)do
if modifiers.BY_KEY[key]~=nil then
if modifiers.mine[key]~=nil then
modifiers.set_mine(key,nil)
moved=moved+1
end
if lobby and(modifiers.active()[key]or 0)>0 then
OF.util.report(modifiers.set_level(key,0))
moved=moved+1
end
end
end
return moved
end
function modifiers.terrain_rows(panel)
if panel==nil or panel.gated_row==nil then return{}end
if not OF.util.asks(OF.terrain,"repair_world")then return{}end
local row=panel.gated_row("terrain",OF.lang.t("Mend the world"),
255,255,255,function()OF.util.report(OF.terrain.repair_world())end)
return{panel.with_help(row,OF.lang.t("every terraform edit and paint made outside a round, "
.."put back for everybody - a round's own changes end with its round"))}
end
function modifiers.reset_keys(keys)
local lobby=OF.util.asks(OF.perms,"can")and OF.perms.can(modifiers.ROW_RANK)
for _,key in ipairs(keys or{})do
if modifiers.BY_KEY[key]~=nil then
if modifiers.mine[key]~=nil then modifiers.set_mine(key,nil)end
if lobby and(modifiers.active()[key]or 0)>0 then modifiers.set_level(key,0)end
end
end
return lobby
end
function modifiers.home_keys(home)
local keys,fD={},{}
for _,group in ipairs(modifiers.grouped(home))do
for _,entry in ipairs(group.entries)do keys[#keys+1]=entry.key end
if group.tail=="rules"then fD[#fD+1]=group.tailHome or home end
end
return keys,fD
end
function modifiers.reset_home(home)
local keys,od=modifiers.home_keys(home)
local lobby=modifiers.reset_keys(keys)
if OF.util.asks(OF.rules,"reset_page")then
for _,which in ipairs(od)do OF.rules.reset_page(which)end
end
return lobby
end
function modifiers.reset_visuals_page()
local can=OF.util.asks(OF.perms,"can")and OF.perms.can("vision")
if can and modifiers.vision_is_on()then modifiers.clear_vision()end
modifiers.forget_vision_mine()
local lobby=modifiers.reset_keys({"overlay","overlaystrength"})
lobby=modifiers.reset_home("visuals")and lobby
if OF.perms.can(modifiers.ROW_RANK)then modifiers.reset_room_colours()end
modifiers.clear_mine_colours()
if OF.util.asks(OF.theme,"reset_show")then lobby=OF.theme.reset_show()~=false and lobby end
if OF.util.asks(OF.rules,"reset_page")then lobby=OF.rules.reset_page("vision")~=false and lobby end
modifiers.force_moved()
if can and lobby then return true,"Visuals: the lobby's back to its defaults, your own boxes off."end
return true,"Visuals: your own boxes off - the lobby's ask a higher rank."
end
modifiers.LOOK_KEYS={"shading","flat","dark","sun","fog","overlay",
"overlaystrength"}
function modifiers.reset_look()
if not OF.perms.can("vision")then return false,"Your rank cannot do that."end
local ok,why=true,nil
if modifiers.vision_is_on()then ok,why=modifiers.clear_vision()end
for _,key in ipairs(modifiers.LOOK_KEYS)do
if modifiers.room_stop(key)>0 then
local fine,sb=modifiers.set_level(key,0)
if not fine then return fine,sb end
end
end
if OF.perms.can(modifiers.ROW_RANK)then modifiers.reset_room_colours(modifiers.LOOK_KEYS)end
return ok,why
end
function modifiers.reset_look_mine()
local ok,why=modifiers.clear_vision_mine()
for _,key in ipairs(modifiers.LOOK_KEYS)do
if modifiers.room_stop(key)>0 then
if modifiers.can_be_mine(key)then modifiers.set_mine(key,false)end
elseif modifiers.mine~=nil and modifiers.mine[key]~=nil then
modifiers.set_mine(key,nil)
end
end
modifiers.clear_mine_colours(modifiers.LOOK_KEYS)
return ok,why
end
function modifiers.studio_reset_rows(panel,group)
if panel==nil or panel.gated_row==nil then return{}end
local keys=nil
if group~=nil and group.entries~=nil then
keys={}
for _,entry in ipairs(group.entries)do keys[#keys+1]=entry.key end
end
local row=panel.gated_row("modifier_self",
OF.lang.t(group~=nil and group.reset or"Reset the sound"),
255,255,255,function()modifiers.studio_reset(keys)end)
return{panel.with_help(row,OF.lang.t(group~=nil and group.resetHelp
or"every studio row back to the track's own - for Mod+ the lobby's too"))}
end
modifiers.hudHeld=modifiers.hudHeld or nil
local function hC()
if modifiers.hudHeld then return true end
if modifiers.studio_holds("hud")then return true end
if OF.util.asks(OF.camera,"holds_hud")and OF.camera.holds_hud()then
return true
end
if OF.util.asks(OF.pause,"holds_hud")and OF.pause.holds_hud()then
return true
end
return false
end
function modifiers.settle_hud()
if OF.util.binding("hud_hide")==nil then return false end
if hC()then
OF.util.optional("hud_hide",nil)
else
OF.util.optional("hud_show",nil)
end
return true
end
function modifiers.wear_hud(on)
if OF.util.binding("hud_hide")==nil then return false end
modifiers.hudHeld=on and true or nil
return modifiers.settle_hud()
end
hook_event(HOOK_ON_LEVEL_INIT,function()modifiers.settle_hud()end,{group="FREE",lend="of_modifiers.lua"})
modifiers.flatHeld=modifiers.flatHeld or nil
do
local pg={
[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,
[0x030]=true,
}
local ll,sc,mI=0xD9,0x01,0x11
local ke=0x00020000
local kf=4096
local h8={}
local dJ={}
local eK={}
local function h9(cmd)
if gfx_get_vertex_buffer==nil or gfx_get_vertex_count==nil then return 0 end
local first=gfx_get_vertex_buffer(cmd)
local count=tonumber(gfx_get_vertex_count(cmd))or 0
if first==nil or count<=0 then return 0 end
local jr,v={},first
for i=1,count do
if v==nil then break end
jr[#jr+1]=v
if i<count then
v=vtx_get_next_vertex~=nil and vtx_get_next_vertex(v)or nil
end
end
local best,lT=nil,-1
for _,one in ipairs(jr)do
local tH=(one.r or 0)+(one.g or 0)+(one.b or 0)
if tH>lT then best,lT=one,tH end
end
if best==nil then return 0 end
local r,g,b=best.r,best.g,best.b
local wrote=0
for _,one in ipairs(jr)do
if one.r~=r or one.g~=g or one.b~=b then
h8[#h8+1]={one,one.r,one.g,one.b}
one.r,one.g,one.b=r,g,b
wrote=wrote+1
end
end
return wrote
end
local f0,dK=true,0
local function lm(cmd,op)
if op==ll then
local keep=(cmd.w0 or 0)&0xFFFFFF
f0=(f0 and(keep&ke)~=0)or((cmd.w1 or 0)&ke)~=0
elseif(op==sc or op==mI)and not f0 then
dK=dK+h9(cmd)
end
end
local function kg(tI)
if tI==nil or gfx_parse==nil then return 0 end
f0,dK=true,0
gfx_parse(tI,lm)
return dK
end
local function walk(first,budget,wrote)
if first==nil or budget<=0 then return budget,wrote end
local g0=first
repeat
budget=budget-1
if budget<=0 then return 0,wrote end
local kind=g0.type
if kind~=nil and pg[kind]and cast_graph_node~=nil then
local og=cast_graph_node(g0)
if og~=nil then wrote=wrote+kg(og.displayList)end
end
budget,wrote=walk(g0.children,budget,wrote)
g0=g0.next
until g0==nil or g0==first or budget<=0
return budget,wrote
end
function modifiers.flatten_map(on)
if not on then
local put=0
for index=#h8,1,-1 do
local one=h8[index]
pcall(function()one[1].r,one[1].g,one[1].b=one[2],one[3],one[4]end)
put=put+1
end
h8,dJ,eK={},{},{}
return put
end
local me=gMarioStates~=nil and gMarioStates[0]or nil
local area=me~=nil and me.area or nil
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top==nil then return 0 end
local wrote=0
if not dJ[top]then
dJ[top]=true
local _
_,wrote=walk(top.children,kf,0)
wrote=wrote+modifiers.flatten_pieces()
end
return wrote
end
function modifiers.flatten_pieces()
if obj_get_first==nil or obj_get_next==nil or OBJ_LIST_SURFACE==nil then
return 0
end
local wrote,ph=0,0
local o=obj_get_first(OBJ_LIST_SURFACE)
while o~=nil and ph<kf do
ph=ph+1
local tJ=o.header~=nil and o.header.gfx or nil
local root=tJ~=nil and tJ.sharedChild or nil
if root~=nil and not eK[root]then
eK[root]=true
local _,more=walk(root,kf,0)
wrote=wrote+more
end
o=obj_get_next(o)
end
return wrote
end
function modifiers.flat_map_held()
return#h8
end
local kh=30
local frames=0
hook_event(HOOK_UPDATE,function()
if modifiers.flatHeld==nil then return end
modifiers.flatten_map(true)
frames=frames+1
if frames>=kh then
frames=0
modifiers.flatten_pieces()
end
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_EXIT,function()modifiers.flatten_map(false)end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()dJ={}end,{group="FREE",lend="of_modifiers.lua"})
end
function modifiers.wear_flat(on)
if OF.util.binding("set_shading_fullbright_enabled")==nil then return false end
if not on then
modifiers.flatten_map(false)
if modifiers.flatHeld==nil then return true end
OF.util.optional("set_shading_fullbright_enabled",nil,modifiers.flatHeld)
modifiers.flatHeld=nil
return true
end
modifiers.flatten_map(true)
if modifiers.flatHeld==nil then
modifiers.flatHeld=
OF.util.optional("get_shading_fullbright_enabled",false)==true
end
OF.util.optional("set_shading_fullbright_enabled",nil,true)
return true
end
modifiers.studioWants=modifiers.studioWants or nil
modifiers.placeSky=modifiers.placeSky or nil
function modifiers.wear_place_sky(cb)
if type(cb)~="number"then cb=nil end
local was=modifiers.placeSky
modifiers.placeSky=cb
if modifiers.level("night")>0 then return false end
if cb==was then return false end
set_override_skybox(cb or ip)
return true
end
modifiers.placeLight=modifiers.placeLight or nil
local function cc(n)
local entry=modifiers.BY_KEY~=nil and modifiers.BY_KEY["dark"]or nil
if entry==nil or type(n)~="number"then return nil end
local stop=entry.levels[math.floor(n)]
if stop==nil or(stop.grey==nil and stop.light==nil)then return nil end
return stop
end
local function dL(stop)
if stop.light~=nil then
return modifiers.set_lighting(stop.light[1],stop.light[2],stop.light[3])
end
return modifiers.set_dark(stop.grey)
end
function modifiers.wear_place_light(light)
if type(light)~="table"then light=nil end
local was=modifiers.placeLight
modifiers.placeLight=light
if modifiers.level("sun")<=0 then
local dir=light~=nil and light.dir or nil
if type(dir)~="table"then dir=nil end
modifiers.wear_sun(dir)
end
if modifiers.level("dark")<=0 then
local stop=light~=nil and cc(light.dark)or nil
if stop~=nil then
dL(stop)
elseif was~=nil and cc(was.dark)~=nil then
modifiers.clear_dark()
end
end
return true
end
modifiers.PLACE_SUN_REACH=2.0
modifiers.PLACE_SUN_BASE={0,110/127,63/127}
modifiers.placeSunHeld=false
function modifiers.world_light_offset(s,k,base)
local lU=gLakituState
local from=lU~=nil and(lU.curPos or lU.pos)or nil
local at=lU~=nil and(lU.curFocus or lU.focus)or nil
if from==nil or at==nil then return nil end
local pi,pj,pk=at.x-from.x,at.y-from.y,at.z-from.z
local tg=math.sqrt(pi*pi+pj*pj+pk*pk)
if tg<1 then return nil end
pi,pj,pk=pi/tg,pj/tg,pk/tg
local rx,rz=-pk,pi
local t9=math.sqrt(rx*rx+rz*rz)
if t9<0.001 then return nil end
rx,rz=rx/t9,rz/t9
local vI,vJ,vK=-rz*pj,rz*pi-rx*pk,rx*pj
local sl=math.sqrt(s[1]*s[1]+s[2]*s[2]+s[3]*s[3])
if sl==0 then return nil end
local ua,u9,ub=s[1]/sl,s[2]/sl,s[3]/sl
return{k*(ua*rx+ub*rz)-base[1],
k*(ua*vI+u9*vJ+ub*vK)-base[2],
k*-(ua*pi+u9*pj+ub*pk)-base[3]}
end
function modifiers.place_sun_dir()
local light=modifiers.placeLight
if light==nil or type(light.sun)~="table"or type(light.dir)=="table"then return nil end
if modifiers.level("sun")>0 or modifiers.select_holds()then return nil end
return modifiers.world_light_offset(light.sun,modifiers.PLACE_SUN_REACH,modifiers.PLACE_SUN_BASE)
end
modifiers.NIGHT={ease=1/40,reach=2.0,base={40/127,40/127,40/127}}
modifiers.nightK=0
function modifiers.night_frame()
local pl=modifiers.level("dark")>0 and modifiers.setting("dark","moon",nil)or nil
if pl~=nil then
modifiers.nightMoon=pl
modifiers.nightSky=modifiers.setting("dark","sky",nil)
end
local k=modifiers.nightK or 0
if pl~=nil then k=math.min(1,k+modifiers.NIGHT.ease)else k=math.max(0,k-modifiers.NIGHT.ease)end
modifiers.nightK=k
return k
end
function modifiers.moon_dir()
local k=modifiers.nightK or 0
if k<=0 or modifiers.nightMoon==nil then return nil end
if modifiers.level("sun")>0 or modifiers.select_holds()then return nil end
local vT=modifiers.NIGHT
local dir=modifiers.world_light_offset(modifiers.nightMoon,vT.reach,vT.base)
if dir==nil then return nil end
for i=1,3 do dir[i]=dir[i]*k end
return dir
end
function modifiers.aim_place_sun()
modifiers.night_frame()
local dir=modifiers.moon_dir()or modifiers.place_sun_dir()
if dir~=nil then
modifiers.placeSunHeld=true
return modifiers.wear_sun(dir)
end
if not modifiers.placeSunHeld then return false end
modifiers.placeSunHeld=false
if modifiers.level("sun")>0 then return false end
local light=modifiers.placeLight
return modifiers.wear_sun(light~=nil and type(light.dir)=="table"and light.dir or nil)
end
hook_event(HOOK_UPDATE,function()modifiers.aim_place_sun()end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.rewear_place_light(field)
local light=modifiers.placeLight
if light==nil then return false end
if field=="sun"and type(light.dir)=="table"then
return modifiers.wear_sun(light.dir)
end
if field=="dark"then
local stop=cc(light.dark)
if stop~=nil then return dL(stop)end
end
return false
end
modifiers.placeVisuals=modifiers.placeVisuals or nil
function modifiers.stop_named(entry,name)
if entry==nil or type(name)~="string"then return nil end
local old=nil
for i,stop in ipairs(entry.levels or{})do
if stop.name==name then return i end
if old==nil and stop.was==name then old=i end
end
return old
end
function modifiers.wear_place_visuals(list)
if type(list)~="table"then list=nil end
local wants=nil
for _,pair in ipairs(list or{})do
local key,name=pair[1],pair[2]
local entry=type(key)=="string"and modifiers.BY_KEY~=nil
and modifiers.BY_KEY[key]or nil
local index=modifiers.stop_named(entry,name)
if index~=nil then
wants=wants or{}
wants[key]=index
end
end
local moved=not modifiers.same_place(modifiers.placeVisuals,wants)
modifiers.placeVisuals=wants
modifiers.force_moved()
if moved then modifiers.mine_changed()end
return wants~=nil
end
function modifiers.same_place(one,two)
if one==nil or two==nil then return one==two end
for key,value in pairs(one)do
if two[key]~=value then return false end
end
for key,value in pairs(two)do
if one[key]~=value then return false end
end
return true
end
modifiers.placeVision=modifiers.placeVision or nil
function modifiers.wear_place_vision(want)
local dials,ki,any=nil,nil,false
if type(want)=="table"then
if type(want.look)=="string"then
dials,ki=ca(want.look)
any=dials~=nil
end
if dials==nil then dials,ki=al()end
for name,value in pairs(type(want.dials)=="table"and want.dials or{})do
for index,dial in ipairs(modifiers.VISION_DIALS)do
if type(name)=="string"and string.lower(name)==string.lower(dial.name)
and type(value)=="number"then
dials[index]=OF.util.clamp(value,dial.from,dial.to)
any=true
end
end
end
end
local was=modifiers.placeVision
modifiers.placeVision=any and{dials=dials,dither=ki==true}or nil
local now=modifiers.placeVision
if was~=nil or now~=nil then modifiers.mine_changed()end
return now~=nil
end
function modifiers.studio_holds(field)
local wants=modifiers.studioWants
if wants==nil then return false end
if field=="tint"then return wants.tint~=nil end
return wants[field]==true
end
function modifiers.studio_channel(index)
local wants=modifiers.studioWants
if wants==nil or wants.tint==nil then return 255 end
local value=tonumber(wants.tint[index+1])or 255
return math.floor(OF.util.clamp(value,0,255))
end
function modifiers.wear_studio(wants)
if wants~=nil and type(wants)~="table"then wants=nil end
modifiers.studioWants=wants
modifiers.settle_hud()
modifiers.wear_shadows(not modifiers.studio_holds("shadows"))
if modifiers.studio_holds("flat")or modifiers.level("flat")>0 then
modifiers.wear_flat(true)
else
modifiers.wear_flat(false)
end
modifiers.wear_tint()
return true
end
local d3=0x3
local d4=0x8000
function modifiers.hold_quake()
local p8=modifiers.setting("quake","mag",nil)
local hand=modifiers.setting("quake","hand",nil)
local sea=modifiers.setting("quake","sea",nil)
if sea~=nil then return modifiers.roll_the_sea(sea)end
if p8==nil and hand==nil then return false end
if hand~=nil then
OF.util.optional("set_handheld_shake",nil,hand)
end
if p8==nil then return true end
if OF.util.binding("set_camera_pitch_shake")==nil then return false end
local half=math.floor(p8/2)
OF.util.optional("set_camera_pitch_shake",nil,p8,d3,d4)
OF.util.optional("set_camera_yaw_shake",nil,half,d3,d4)
OF.util.optional("set_camera_roll_shake",nil,half,d3,d4)
return true
end
modifiers.seaHeld=false
function modifiers.roll_the_sea(tK)
if OF.util.binding("set_camera_pitch_shake")==nil then return false end
modifiers.seaHeld=true
OF.util.optional("set_camera_pitch_shake",nil,tK,0,0x180)
OF.util.optional("set_camera_roll_shake",nil,math.floor(tK*1.5),0,0x100)
return true
end
function modifiers.calm_the_sea()
if not modifiers.seaHeld then return false end
modifiers.seaHeld=false
local js=gLakituState~=nil and gLakituState.shakeMagnitude or nil
if js==nil then return false end
js.x,js.y,js.z=0,0,0
return true
end
local ln=0x10000
function modifiers.wear_animation(m)
local rate=modifiers.setting("anim","rate",nil)
if rate==nil or m==nil then return false end
local obj=m.marioObj
if obj==nil or obj.header==nil then return false end
local sd=obj.header.gfx
if sd==nil or sd.animInfo==nil then return false end
sd.animInfo.animAccel=math.max(1,math.floor(ln*rate/100))
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)
modifiers.wear_animation(m)
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.face_note()
if modifiers.setting("face","hands",nil)~=MARIO_HAND_FISTS then
return nil
end
return OF.lang.t("The hands open in water and under a wing cap.")
end
do
local d5=90
local kj=30
local d6=2
local dM={}
local eM={}
local dN={}
local g1={}
local fE={}
function modifiers.forget_faces()
dM={}
eM={}
dN={}
g1={}
fE={}
end
local function sf(index,m,now)
local was=fE[index]
if was==nil
or math.abs(m.pos.x-was.x)>d6
or math.abs(m.pos.y-was.y)>d6
or math.abs(m.pos.z-was.z)>d6
or now<was.at then
fE[index]={x=m.pos.x,y=m.pos.y,z=m.pos.z,at=now}
return false
end
return(now-was.at)/30>=kj
end
local function kk(hD)
if hD==nil then return false end
return hD==ACT_STAR_DANCE_EXIT
or hD==ACT_STAR_DANCE_NO_EXIT
or hD==ACT_STAR_DANCE_WATER
end
local function qF(m)
local index=m.playerIndex
local now=OF.util.optional("get_global_timer",0)or 0
local sg=tonumber(m.hurtCounter)or 0
local before=g1[index]
g1[index]=sg
if before~=nil and sg>before then
dM[index]=now+d5
eM[index]=MARIO_EYES_DEAD
dN[index]=MARIO_HAND_OPEN
elseif kk(m.action)then
dM[index]=now+d5
eM[index]=MARIO_EYES_OPEN
dN[index]=MARIO_HAND_PEACE_SIGN
end
local kl=dM[index]
if kl~=nil and now<kl and now>=kl-d5 then
return eM[index],dN[index]
end
if m.pos~=nil and sf(index,m,now)then
return MARIO_EYES_CLOSED,MARIO_HAND_OPEN
end
return MARIO_EYES_OPEN,MARIO_HAND_OPEN
end
local iH,dO=nil,nil
local function gx()
local entry=modifiers.BY_KEY["face"]
local levels=entry~=nil and entry.levels or nil
if dO~=nil and levels~=nil and levels==iH and#levels==dO.n then
return dO
end
local out={}
for _,step in ipairs(levels or{})do
if step.eyes~=nil then out[#out+1]=step end
end
if levels~=nil then
out.n=#levels
iH,dO=levels,out
end
return out
end
modifiers.fixed_faces=gx
local function hE(index)
local mJ=gx()
if#mJ==0 then return nil end
local ti=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
local pm=ti~=nil and ti.globalIndex or index
local level=ti~=nil and ti.currLevelNum or 0
if type(pm)~="number"then pm=index end
if type(level)~="number"then level=0 end
local step=mJ[1+(pm*7+level*13)%#mJ]
return step.eyes,step.hands
end
modifiers.dealt_face=hE
function modifiers.face_for(m)
if m==nil then return nil end
if modifiers.level("face")<=0 then return nil end
local sh=modifiers.setting("face","eyes",nil)
if sh~=nil then
return sh,modifiers.setting("face","hands",nil)
end
if modifiers.setting("face","mood",false)==true then
return qF(m)
end
if modifiers.setting("face","dealt",false)==true then
return hE(m.playerIndex)
end
return nil
end
end
do
local eN=nil
local bG=nil
local bH=nil
local function e1()
local stamp=OF.util.optional("get_global_timer",nil)
if stamp~=nil and stamp==eN then return end
eN=stamp
bG,bH=nil,nil
if not OF.util.asks(OF.gamemodes,"podium")then return end
local ok,board=pcall(OF.gamemodes.podium)
if not ok or type(board)~="table"or board[1]==nil then return end
bG=board[1].localIndex
for place,entry in ipairs(board)do
if entry.localIndex==0 then
local behind=board[place+1]
if behind~=nil then bH=behind.localIndex end
break
end
end
end
function modifiers.forget_trail_board()
eN=nil
bG,bH=nil,nil
end
local mK=PARTICLE_SPARKLES
local lo=PARTICLE_FIRE
local mL={red=PARTICLE_FIRE,blue=PARTICLE_BUBBLE}
function modifiers.trail_bits(m)
if m==nil then return nil end
if modifiers.level("trail")<=0 then return nil end
local km=modifiers.setting("trail","particle",nil)
if km~=nil then return km end
local index=m.playerIndex
if modifiers.setting("trail","lead",false)==true then
e1()
if bG~=nil and index==bG then
return mK
end
return nil
end
if modifiers.setting("trail","chase",false)==true then
e1()
if bH~=nil and index==bH then
return lo
end
return nil
end
if modifiers.setting("trail","team",false)==true then
if not OF.util.asks(OF.teams,"of")then return nil end
return mL[OF.teams.of(index)]
end
return nil
end
end
do
local g2=12
local hF=24
local hG=60
local ga=8
local b_={}
local a9=0
function modifiers.coin_trail_count()
return OF.util.coin_live(b_)
end
function modifiers.clear_coin_trail()
OF.util.coin_sweep(b_)
OF.util.coin_live(b_)
a9=0
return true
end
function modifiers.coin_trail_update()
if modifiers.setting("trail","coins",false)~=true then
if#b_>0 then modifiers.clear_coin_trail()end
return false
end
if a9>0 then
a9=a9-1
return false
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil or m.marioObj==nil then return false end
if math.abs(m.forwardVel or 0)<ga then return false end
if OF.util.coin_live(b_)>=hF then return false end
a9=g2
return OF.util.coin_put(b_,m.pos.x,m.pos.y+hG,
m.pos.z,OF.util.COIN_KINDS[1])
end
hook_event(HOOK_UPDATE,modifiers.coin_trail_update,{group="FREE",lend="of_modifiers.lua"})
end
local function dP(angle,three)
if angle==nil then return end
angle.x=three~=nil and(three[1]or 0)or 0
angle.y=three~=nil and(three[2]or 0)or 0
angle.z=three~=nil and(three[3]or 0)or 0
end
function modifiers.wear_body(m)
if m==nil then return false end
local did=false
local body=m.marioBodyState
local sj,p9=modifiers.face_for(m)
if sj~=nil and body~=nil then
body.eyeState=sj
if p9~=nil then body.handState=p9 end
did=true
end
local pn=m.playerIndex==0 and OF.util.limping==true
local iI=modifiers.BY_KEY.posture==nil
or modifiers.level("posture")>0
local mM,po=nil,nil
if iI then
mM=modifiers.setting("posture","torso",nil)
po=modifiers.setting("posture","head",nil)
end
if(mM~=nil or po~=nil)and body~=nil and not pn then
body.allowPartRotation=true
dP(body.torsoAngle,mM)
dP(body.headAngle,po)
did=true
end
local frame=nil
if iI then frame=modifiers.setting("posture","frame",nil)end
if frame~=nil then
OF.util.optional("set_anim_to_frame",nil,m,frame)
did=true
end
local kn=modifiers.trail_bits(m)
if kn~=nil and m.particleFlags~=nil then
m.particleFlags=m.particleFlags|kn
did=true
end
local light=modifiers.light_for(m)
if light~=nil and body~=nil then
body.lightR,body.lightG,body.lightB=light[1],light[2],light[3]
body.shadeR,body.shadeG,body.shadeB=light[4],light[5],light[6]
did=true
end
return did
end
hook_event(HOOK_MARIO_UPDATE,modifiers.quiet_scoped(function(m)
modifiers.wear_body(m)
end),{group="FREE",lend="of_modifiers.lua"})
function modifiers.clear_posture()
for index=0,MAX_PLAYERS-1 do
local m=gMarioStates[index]
local body=m~=nil and m.marioBodyState or nil
if index==0 and OF.util.limping==true then body=nil end
if body~=nil then
body.allowPartRotation=false
dP(body.torsoAngle,nil)
dP(body.headAngle,nil)
end
end
return true
end
do
local bO=127
local bP=255
local ko={255,255,255,127,127,127}
function modifiers.light_for(m)
if m==nil then return nil end
local light=modifiers.setting("b3313","light",nil)
local shade=modifiers.setting("b3313","shade",nil)
if light==nil or shade==nil then return nil end
ko[1],ko[2],ko[3],ko[4],ko[5],ko[6]=light[1],light[2],light[3],shade[1],shade[2],shade[3]
return ko
end
function modifiers.clear_body_light()
for index=0,MAX_PLAYERS-1 do
local m=gMarioStates[index]
local body=m~=nil and m.marioBodyState or nil
if body~=nil then
body.shadeR,body.shadeG,body.shadeB=
bO,bO,bO
body.lightR,body.lightG,body.lightB=
bP,bP,bP
end
end
return true
end
function modifiers.neutral_body_light()
return bP,bO
end
end
local qG=255
function modifiers.wear_tint()
if OF.util.binding("set_vertex_color")==nil then return false end
for index=0,2 do
OF.util.optional("set_vertex_color",nil,index,math.floor(qG*modifiers.studio_channel(index)/255))
end
return true
end
do
function modifiers.nearest_other()
local uc=gNetworkPlayers[0]
local me=gMarioStates[0]
if uc==nil or me==nil or me.pos==nil then return nil end
local best,who=nil,nil
for index=1,MAX_PLAYERS-1 do
local other=gNetworkPlayers[index]
local body=gMarioStates[index]
if other~=nil and body~=nil and body.pos~=nil
and other.connected
and other.currLevelNum==uc.currLevelNum
and other.currAreaIndex==uc.currAreaIndex then
local dx=body.pos.x-me.pos.x
local dy=body.pos.y-me.pos.y
local dz=body.pos.z-me.pos.z
local away=math.sqrt(dx*dx+dy*dy+dz*dz)
if best==nil or away<best then best,who=away,index end
end
end
return best,who
end
end
do
local qH={
[0]={0.7,0.6,0.2},
[1]={0,-0.8,0.25},
[2]={0.1,1.0,0},
[3]={-0.3,0.9,0.2},
[4]={0.8,0.25,-0.4},
[5]={0,1.0,0},
[6]={-0.2,0.2,-1.0},
[7]={0.2,0.35,0.9},
[8]={-0.8,0.55,0},
[9]={-0.9,0.2,-0.3},
}
local lp={
[0]={85,100,120},
[1]={120,60,45},
[2]={55,95,100},
[3]={95,98,105},
[4]={95,105,125},
[5]={120,100,65},
[6]={60,75,60},
[7]={70,105,70},
[8]={110,115,125},
[9]={85,60,115},
}
local SKY_AIR={
[0]={140,165,195},
[1]={159,40,2},
[2]={41,37,129},
[3]={59,94,235},
[4]={185,194,230},
[5]={190,170,120},
[6]={19,19,82},
[7]={0,52,37},
[8]={135,182,235},
[9]={96,27,74},
}
local function g3(ia)
if OF.util.binding("get_skybox")==nil then return nil end
local sky=OF.util.optional("get_skybox",nil)
if type(sky)~="number"then return nil end
return ia[sky]
end
function modifiers.sun_of_the_sky()
local dir=g3(qH)
if dir==nil then return{0,0,0}end
return{dir[1],dir[2],dir[3]}
end
function modifiers.dark_of_the_sky()
local light=g3(lp)
if light==nil then return{127,127,127,0}end
return{light[1],light[2],light[3],0}
end
function modifiers.air_of_the_sky()
return g3(SKY_AIR)
end
end
local function ja(eO)
if eO==HAZARD_TYPE_LAVA_FLOOR
or eO==HAZARD_TYPE_LAVA_WALL then
return modifiers.setting("mercy","lava",false)==true
end
if eO==HAZARD_TYPE_QUICKSAND then
return modifiers.setting("mercy","sand",false)==true
end
return false
end
hook_event(HOOK_ALLOW_HAZARD_SURFACE,function(m,hH)
if m==nil then return end
if m.playerIndex~=0 then
if hH~=HAZARD_TYPE_QUICKSAND then return end
if OF.groups.of(m.playerIndex)~=OF.groups.FREE then return end
end
if ja(hH)then return false end
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.mercy_note()
if modifiers.level("mercy")<=0 then return nil end
if modifiers.setting("mercy","lava",false)~=true then return nil end
if modifiers.level("lava")<=0 then return nil end
return OF.lang.t("The floor is lava is on - it will not burn either.")
end
function modifiers.wear_shadows(on)
if not OF.util.asks(OF.rules,"set_shadows")then return false end
return OF.rules.set_shadows(on)==true
end
do
local mN=1000
local fF=125
local sk=400
local kp,kq=0.3,0.3
local kr,ks=0.8,0.3
local gy=0x3600
local sm=10
local gz=nil
local fG=nil
local ib=nil
local c1=nil
local fH=0
local c2=false
local function fold(value)
value=math.floor(value or 0)%0x10000
if value>=0x8000 then value=value-0x10000 end
return value
end
local function along(x,y,z,pp,pitch,yaw)
return x+pp*coss(pitch)*sins(yaw),
y+pp*sins(pitch),
z+pp*coss(pitch)*coss(yaw)
end
local function put(qa,x,y,z)
if qa==nil then return end
qa.x,qa.y,qa.z=x,y,z
end
local function pq()
local ud=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if ud==nil then return nil end
return tostring(ud.currLevelNum)..":"..tostring(ud.currAreaIndex)
end
local function iJ()
local s=gLakituState
if s==nil or s.pos==nil then return nil end
local pr=s.oldYaw
if type(pr)~="number"then pr=(s.yaw or 0)+0x8000 end
return{
x=s.pos.x,y=s.pos.y,z=s.pos.z,
yaw=fold(pr),
pitch=OF.util.clamp(fold(s.oldPitch or 0),-gy,gy),
}
end
local function fI()
local uf=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if uf==nil then return nil end
local ug,uh,ui,count=0,0,0,0
for _,entry in ipairs(OF.util.connected_players())do
local other=entry.np
if other~=nil and other.currLevelNum==uf.currLevelNum
and other.currAreaIndex==uf.currAreaIndex then
local m=gMarioStates~=nil and gMarioStates[entry.localIndex]or nil
if m~=nil and m.pos~=nil
and OF.util.optional("is_player_active",0,m)~=0 then
ug,uh,ui=ug+m.pos.x,uh+m.pos.y,ui+m.pos.z
count=count+1
end
end
end
if count==0 then return nil end
return ug/count,uh/count,ui/count,count
end
modifiers.pin_crowd_middle=fI
modifiers.SECOND_REACH,modifiers.SECOND_HOLD,modifiers.SECOND_EVERY=2500,60,10
local second={obj=nil,at=0,scan=0,place={x=0,y=0,z=0,yaw=0,pitch=0}}
modifiers.secondState=second
local kt={OBJ_LIST_GENACTOR or 4,OBJ_LIST_PUSHABLE or 5,OBJ_LIST_DEFAULT or 8,
OBJ_LIST_LEVEL or 6,OBJ_LIST_POLELIKE or 9}
local function iK(o)
if o==nil or o.activeFlags==0 or o.header==nil or o.header.gfx==nil then return false end
local g=o.header.gfx
if g.sharedChild==nil then return false end
if OF.util.has_flag(tonumber(g.node.flags)or 0,GRAPH_RENDER_INVISIBLE or 16)then return false end
local id=o.behavior~=nil and get_id_from_behavior(o.behavior)or nil
if id==id_bhvMario then return false end
return true
end
function modifiers.second_eye()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return nil end
local now=OF.util.optional("get_global_timer",0)or 0
local held=second.obj~=nil and iK(second.obj)
if not held then second.obj=nil end
if now>=second.scan then
second.scan=now+modifiers.SECOND_EVERY
local best,bd=nil,modifiers.SECOND_REACH*modifiers.SECOND_REACH
for _,list in ipairs(kt)do
local o=obj_get_first(list)
local n=0
while o~=nil and n<300 do
n=n+1
if o~=m.marioObj and iK(o)then
local dx,dy,dz=o.oPosX-m.pos.x,o.oPosY-m.pos.y,o.oPosZ-m.pos.z
local d=dx*dx+dy*dy+dz*dz
if d>150*150 and d<bd then best,bd=o,d end
end
o=obj_get_next(o)
end
end
if best~=nil and best~=second.obj and(second.obj==nil or now-second.at>=modifiers.SECOND_HOLD)then
second.obj,second.at=best,now
end
end
local o=second.obj
if o==nil then return nil end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)
local k=d>1 and 60/d or 0
local p=second.place
p.x,p.y,p.z=o.oPosX+dx*k,o.oPosY+90,o.oPosZ+dz*k
p.yaw,p.pitch=atan2s(dz,dx),0
return p
end
local function oh(stop)
if stop=="crowd"then return c1 or gz end
if stop=="second"then return modifiers.second_eye()or gz end
return gz
end
local function iL(stop,place)
if stop=="watch"or stop=="second"then
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and m.pos~=nil then
return m.pos.x,m.pos.y+fF,m.pos.z
end
elseif stop=="crowd"then
local x,y,z=fI()
if x~=nil then return x,y+fF,z end
end
return along(place.x,place.y,place.z,mN,place.pitch,place.yaw)
end
modifiers.pin_focus_for=iL
local function tj(place,tk,uj,tl)
local s=gLakituState
local sn,py,sp=place.x,place.y,place.z
local dx,dy,dz=sn-s.pos.x,py-s.pos.y,sp-s.pos.z
local sq=(dx*dx+dy*dy+dz*dz)>sk*sk
put(s.pos,sn,py,sp)
put(s.curPos,sn,py,sp)
put(s.goalPos,sn,py,sp)
put(s.focus,tk,uj,tl)
put(s.curFocus,tk,uj,tl)
put(s.goalFocus,tk,uj,tl)
s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
local uk,ul=tk-sn,tl-sp
if(uk*uk+ul*ul)>=1 then
s.yaw=fold(atan2s(ul,uk)+0x8000)
end
c2=true
if sq then OF.util.optional("skip_camera_interpolation",nil)end
end
local function hI()
if not c2 then return false end
c2=false
if gLakituState==nil then return false end
gLakituState.posHSpeed=kp
gLakituState.posVSpeed=kq
gLakituState.focHSpeed=kr
gLakituState.focVSpeed=ks
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function modifiers.forget_pin()
hI()
gz,fG,ib,c1,fH=nil,nil,nil,nil,0
return true
end
function modifiers.pin_place()
return gz
end
function modifiers.pin_start()
return c1
end
function modifiers.pin_driving()
return c2
end
function modifiers.camera_is_held()
return c2==true
end
function modifiers.pin_frame()
modifiers.keep_l_clear()
local s=gLakituState
if s==nil or s.pos==nil then return end
modifiers.follow_eyes()
local room=pq()
if room~=ib then
hI()
gz,fG,c1,fH=nil,nil,nil,0
ib=room
end
if c1==nil and room~=nil then
fH=fH+1
if fH>=sm then c1=iJ()end
end
local stop=modifiers.setting("view","pin",nil)
if stop==nil then
if gz~=nil or c2 then
hI()
gz,fG=nil,nil
end
return
end
if OF.util.hands_on()~=nil then
hI()
return
end
if gz==nil or fG~=stop then
gz=iJ()
fG=stop
end
local place=oh(stop)
if place==nil then return end
local vL,vM,vN=iL(stop,place)
tj(place,vL,vM,vN)
end
end
hook_event(HOOK_UPDATE,function()modifiers.pin_frame()end,{group="FREE",lend="of_modifiers.lua"})
local cZ=255
modifiers.shadingHeld=modifiers.shadingHeld or false
modifiers.lightKeep={before=nil}
function modifiers.lightKeep.keep()
if modifiers.lightKeep.before~=nil then return end
local cd={light={},amb={},vert={}}
modifiers.lightKeep.before=cd
for index=0,2 do
cd.light[index]=OF.util.optional("get_lighting_color",cZ,index)
cd.amb[index]=OF.util.optional("get_lighting_color_ambient",cZ,index)
cd.vert[index]=OF.util.optional("get_vertex_color",cZ,index)
end
end
function modifiers.lightKeep.value(kind,index)
local row=modifiers.lightKeep.before~=nil and modifiers.lightKeep.before[kind]or nil
local v=row~=nil and tonumber(row[index])or nil
if v==nil then return cZ end
return v
end
function modifiers.lightKeep.drop()
if not modifiers.shadingHeld and not modifiers.showHeld then modifiers.lightKeep.before=nil end
end
modifiers.LOOK_HUD={}
do
local function g4(x,y,w,h,r,g,b,a)
OF.util.rect(x,y,w,h,r,g,b,math.min(255,math.floor(a*(modifiers.overlayGain or 1)+0.5)))
end
local function edge(w,h,rings,r,g,b,top)
for i=0,rings-1 do
local a=math.floor(top*(1-i/rings)^2)
local t=i*3
g4(0,t,w,3,r,g,b,a)
g4(0,h-t-3,w,3,r,g,b,a)
g4(t,0,3,h,r,g,b,a)
g4(w-t-3,0,3,h,r,g,b,a)
end
end
modifiers.look_edge=edge
function modifiers.LOOK_HUD.blacklight(w,h,tick)
edge(w,h,8,30,0,60,150)
end
function modifiers.LOOK_HUD.horror(gA,fJ,tick)
edge(gA,fJ,12,25,0,0,210)
local beat=tick%173
if beat<4 then g4(0,0,gA,fJ,0,0,0,beat%2==0 and 90 or 40)end
end
function modifiers.LOOK_HUD.tv(w,h,tick)
for y=0,h,2 do g4(0,y,w,1,0,0,0,70)end
local um=(tick*2)%(h+40)-20
g4(0,um,w,14,220,255,220,22)
edge(w,h,10,0,0,0,200)
end
end
function modifiers.look_hud()
local hud=modifiers.setting("overlay","hud",nil)
modifiers.overlayGain=modifiers.setting("overlaystrength","gain",1)
local fn=hud~=nil and modifiers.LOOK_HUD[hud]or nil
if fn==nil then return false end
if OF.util.binding("djui_hud_set_resolution")==nil then return false end
djui_hud_set_resolution(RESOLUTION_N64)
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local ok=pcall(fn,w,h,tonumber(OF.util.optional("get_global_timer",0))or 0)
djui_hud_set_resolution(RESOLUTION_DJUI)
return ok
end
if type(hook_event)=="function"and HOOK_ON_HUD_RENDER_BEHIND~=nil then
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()pcall(modifiers.look_hud)end,{group="FREE",lend="of_modifiers.lua"})
end
function modifiers.wear_shading(on)
if OF.util.binding("set_lighting_color")==nil then return false end
if not on then
if not modifiers.shadingHeld then return true end
modifiers.shadingHeld=false
for index=0,2 do
OF.util.optional("set_lighting_color",nil,index,modifiers.lightKeep.value("light",index))
OF.util.optional("set_lighting_color_ambient",nil,index,modifiers.lightKeep.value("amb",index))
end
modifiers.lightKeep.drop()
return true
end
local dir=modifiers.setting("shading","dir",nil)
local amb=modifiers.setting("shading","amb",nil)
if dir==nil or amb==nil then return false end
modifiers.lightKeep.keep()
modifiers.shadingHeld=true
for index=0,2 do
OF.util.optional("set_lighting_color",nil,index,dir[index+1])
OF.util.optional("set_lighting_color_ambient",nil,index,amb[index+1])
end
return true
end
modifiers.showHeld=modifiers.showHeld or false
function modifiers.wear_lightshow(world,light,shadow)
if OF.util.binding("set_vertex_color")==nil then return false end
if world==nil and light==nil and shadow==nil then
if not modifiers.showHeld then return true end
modifiers.showHeld=false
for index=0,2 do
local studio=modifiers.studio_channel(index)
OF.util.optional("set_vertex_color",nil,index,
studio~=255 and studio or modifiers.lightKeep.value("vert",index))
OF.util.optional("set_lighting_color",nil,index,modifiers.lightKeep.value("light",index))
OF.util.optional("set_lighting_color_ambient",nil,index,modifiers.lightKeep.value("amb",index))
end
modifiers.lightKeep.drop()
return true
end
modifiers.lightKeep.keep()
modifiers.showHeld=true
local function part(colour,which)
return math.floor(OF.util.clamp(colour[which]or 255,0,255))
end
local function eP(which,index)
return math.floor(part(world,which)*modifiers.studio_channel(index)/255)
end
if world~=nil then
OF.util.optional("set_vertex_color",nil,0,eP("r",0))
OF.util.optional("set_vertex_color",nil,1,eP("g",1))
OF.util.optional("set_vertex_color",nil,2,eP("b",2))
end
if light~=nil then
OF.util.optional("set_lighting_color",nil,0,part(light,"r"))
OF.util.optional("set_lighting_color",nil,1,part(light,"g"))
OF.util.optional("set_lighting_color",nil,2,part(light,"b"))
end
if shadow~=nil then
OF.util.optional("set_lighting_color_ambient",nil,0,part(shadow,"r"))
OF.util.optional("set_lighting_color_ambient",nil,1,part(shadow,"g"))
OF.util.optional("set_lighting_color_ambient",nil,2,part(shadow,"b"))
end
return true
end
local function mO(level)
local function bit(name)
local value=_G[name]
if type(value)~="number"then return 0 end
return 1<<value
end
local objects=bit("SOUND_BANK_OBJ")|bit("SOUND_BANK_OBJ2")
if level<=1 then return objects end
local world=objects|bit("SOUND_BANK_ENV")|bit("SOUND_BANK_GENERAL")
|bit("SOUND_BANK_GENERAL2")|bit("SOUND_BANK_AIR")
if level<=2 then return world end
return world|bit("SOUND_BANK_ACTION")|bit("SOUND_BANK_MOVING")
|bit("SOUND_BANK_MARIO_VOICE")|bit("SOUND_BANK_LUIGI_VOICE")
|bit("SOUND_BANK_WARIO_VOICE")|bit("SOUND_BANK_TOAD_VOICE")
end
modifiers.quietHeld=modifiers.quietHeld or nil
function modifiers.wear_quiet(on)
if OF.util.binding("sound_banks_disable")==nil then return false end
if not on then
if modifiers.quietHeld==nil then return true end
OF.util.optional("sound_banks_enable",nil,0,modifiers.quietHeld)
modifiers.quietHeld=nil
return true
end
local level=modifiers.level("quiet")
if level<=0 then return false end
modifiers.quietHeld=mO(level)
OF.util.optional("sound_banks_disable",nil,0,modifiers.quietHeld)
return true
end
function modifiers.step_name(key,oi)
local entry=modifiers.BY_KEY[key]
if entry==nil then return nil end
if modifiers.step_count(entry)<=1 then return nil end
local level
if oi~=nil then
level=modifiers.parse(oi)[key]or 0
else
level=modifiers.level(key)
end
if level<=0 then return nil end
local step=(entry.levels or{})[level]
return step~=nil and step.name or nil
end
function modifiers.label(oj)
local list=modifiers.names(oj)
if#list==0 then return OF.lang.t("none")end
local ps={}
for _,name in ipairs(list)do
local entry=nil
for _,candidate in ipairs(modifiers.LIST)do
if candidate.name==name then entry=candidate break end
end
local step=entry~=nil and modifiers.step_name(entry.key,oj)or nil
if step~=nil then
table.insert(ps,OF.lang.fill("@: @",OF.lang.t(name),OF.lang.t(step)))
else
table.insert(ps,OF.lang.t(name))
end
end
return table.concat(ps,", ")
end
local function hJ(va)
local list={}
for _,entry in ipairs(modifiers.LIST)do
local level=va[entry.key]
if level~=nil and level>0 then
local id=entry.id or entry.key
if level<=1 then
table.insert(list,id)
else
table.insert(list,id..math.floor(level))
end
end
end
return list
end
function modifiers.pack(vb)
return table.concat(hJ(vb))
end
local eQ=160
local b0={"ofMods","ofMods2","ofMods3","ofMods4"}
modifiers.WIRE_CHUNK=eQ
modifiers.WIRE_KEYS=b0
local function jb(parts)
local ku=OF.util.chunk_parts(parts,eQ)
if ku==nil or#ku>#b0 then
OF.util.chat("Too many modifiers to send at once ("
..tostring(#parts).." of them).","warn")
return false
end
local ok=true
for index,qI in ipairs(b0)do
if not OF.util.publish(qI,ku[index]or"")then ok=false end
end
return ok
end
local function f1(vc)
if OF.util.asks(OF.cheats,"forget_room_scale")then
OF.cheats.forget_room_scale()
end
return jb(hJ(vc))
end
function modifiers.publish_text(text)
if not OF.util.is_host()then return false end
return f1(modifiers.parse(text))
end
function modifiers.publish_round(text)
if not OF.util.is_host()then return false end
local ol=modifiers.pack(modifiers.parse(text or""))
if#ol>eQ then
OF.util.chat("The round's modifier set is too long to send.","warn")
return false
end
return OF.util.publish(modifiers.ROUND_KEY,ol)
end
function modifiers.set_round_level(key,level)
if not OF.util.is_host()then return false end
local entry=modifiers.BY_KEY[key]
if entry==nil then return false end
local sr=modifiers.parse(modifiers.round_text())
level=math.floor(tonumber(level)or 0)
if level>0 then
sr[key]=math.min(level,modifiers.step_count(entry))
else
sr[key]=nil
end
return modifiers.publish_round(modifiers.pack(sr))
end
local aB={
ACT_DOUBLE_JUMP,ACT_SIDE_FLIP,ACT_BACKFLIP,ACT_GROUND_POUND,
ACT_TRIPLE_JUMP,ACT_LONG_JUMP,ACT_DIVE,
}
modifiers.LEARN_STAGES={30,50,70,120}
local qJ={
[ACT_LONG_JUMP]=ACT_JUMP,[ACT_BACKFLIP]=ACT_JUMP,
[ACT_SIDE_FLIP]=ACT_JUMP,[ACT_DOUBLE_JUMP]=ACT_JUMP,
[ACT_TRIPLE_JUMP]=ACT_JUMP,[ACT_DIVE]=ACT_JUMP,
[ACT_GROUND_POUND]=ACT_FREEFALL,
}
local mP={
[ACT_LONG_JUMP]="The long jump",
[ACT_BACKFLIP]="The backflip",
[ACT_SIDE_FLIP]="The side flip",
[ACT_DIVE]="The dive",
[ACT_GROUND_POUND]="The ground pound",
[ACT_TRIPLE_JUMP]="The triple jump",
[ACT_DOUBLE_JUMP]="The double jump",
}
function modifiers.move_name(st)
return mP[st]
end
modifiers.LEARN_KEY="ofLearn"
modifiers.mineLearn=modifiers.mineLearn or nil
function modifiers.room_learning()
local kv=gGlobalSyncTable[modifiers.LEARN_KEY]
if type(kv)~="string"or kv==""then return nil end
local count=string.match(kv,"^(%d+)$")
if count==nil then return nil end
return 0,tonumber(count)
end
function modifiers.learn_source()
local level,tm=modifiers.in_force("learn")
if level<=0 then return nil end
if tm then return"mine"end
return"room"
end
local function eR(source)
source=source or modifiers.learn_source()
if source=="mine"then
local own=modifiers.mineLearn
if own==nil then return nil end
return 0,own.count
end
return modifiers.room_learning()
end
function modifiers.learned(source)
local _,count=eR(source)
return count or 0
end
function modifiers.learnable_count()
return#aB
end
function modifiers.learn_threshold(index,level)
local total=modifiers.LEARN_STAGES[OF.util.clamp(
math.floor(tonumber(level)or 1),1,#modifiers.LEARN_STAGES)]
return math.ceil(total*index/#aB)
end
function modifiers.learn_count_for(stars,level)
local count=0
for index=1,#aB do
if(tonumber(stars)or 0)>=modifiers.learn_threshold(index,level)then
count=index
end
end
return count
end
function modifiers.learn_order()
local order={}
for index,su in ipairs(aB)do order[index]=su end
return order
end
function modifiers.begin_learning()
if not OF.util.is_host()then return false end
if modifiers.room_learning()~=nil then return true end
OF.util.publish(modifiers.LEARN_KEY,"0")
return true
end
function modifiers.clear_learning()
if not OF.util.is_host()then return false end
OF.util.publish(modifiers.LEARN_KEY,nil)
return true
end
function modifiers.set_learned(count)
if not OF.util.is_host()then return nil end
local _,was=modifiers.room_learning()
if was==nil then return nil end
count=OF.util.clamp(math.floor(tonumber(count)or 0),0,#aB)
if count==was then return nil end
OF.util.publish(modifiers.LEARN_KEY,tostring(count))
if count>was then return aB[count]end
return nil
end
function modifiers.set_learned_mine(count)
local own=modifiers.mineLearn
if own==nil then return nil end
count=OF.util.clamp(math.floor(tonumber(count)or 0),0,#aB)
local was=own.count
own.count=count
if count>was then return aB[count]end
return nil
end
function modifiers.keep_learning()
if OF.util.is_host()then
local room=modifiers.room_level("learn")>0
if room and modifiers.room_learning()==nil then modifiers.begin_learning()
elseif not room and modifiers.room_learning()~=nil and not modifiers.round_holds()then
modifiers.clear_learning()
end
end
local source=modifiers.learn_source()
if source=="mine"then
if modifiers.mineLearn==nil then modifiers.mineLearn={count=0}end
else
modifiers.mineLearn=nil
end
return source
end
function modifiers.learn_note()
local level=modifiers.level("learn")
if level<=0 then return nil end
if eR()==nil then return nil end
return OF.lang.fill("@ of @ moves back",tostring(modifiers.learned()),
tostring(modifiers.learnable_count()))
end
function modifiers.learn_card()
local level=modifiers.level("learn")
if level<=0 then return nil,nil end
local _,count=eR()
if count==nil then return nil,nil end
local won={}
for index=1,count do
won[#won+1]=OF.lang.t(modifiers.move_name(aB[index])or"A move")
end
local qK=#won>0 and table.concat(won,", ")or nil
local kw=nil
if count<#aB then
kw=OF.lang.fill("@ at @ stars",
OF.lang.t(modifiers.move_name(aB[count+1])or"A move"),
tostring(modifiers.learn_threshold(count+1,level)))
end
return qK,kw
end
function modifiers.moves_taken()
local mQ=modifiers.level("learn")
if mQ>0 then
local seed,count=eR()
if seed==nil then return nil end
local order=modifiers.learn_order()
local taken={}
for index=count+1,#order do
local om=order[index]
taken[om]=qJ[om]or ACT_JUMP
end
return taken
end
return nil
end
function modifiers.substitute_move(m,sv)
if m==nil or m.playerIndex~=0 then return nil end
local taken=modifiers.moves_taken()
if taken==nil then return nil end
return taken[sv]
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,oo)
local oq=modifiers.air_death(m,oo)
if oq~=nil then return oq end
return modifiers.substitute_move(m,oo)
end,{group="FREE",lend="of_modifiers.lua"})
modifiers.borrowing=false
function modifiers.borrow(fn)
local was=modifiers.borrowing
modifiers.borrowing=true
local ok,vd=pcall(fn)
modifiers.borrowing=was
if not ok then error(vd,0)end
end
function modifiers.set_text(sx)
if not OF.util.is_host()then return false end
if not modifiers.borrowing and OF.util.asks(OF.chaos,"release_all")then
OF.chaos.release_all()
end
local tL=modifiers.parse(sx)
f1(tL)
if not modifiers.borrowing and OF.util.asks(OF.chaos,"rebase")then
OF.chaos.rebase(tL)
end
return true
end
function modifiers.text()
if h3==nil or nD~=bW then
nD=bW
h3=OF.util.joined(b0)
end
return h3
end
function modifiers.toggle(key)
local entry=modifiers.BY_KEY[key]
if entry==nil then return false,"No such modifier."end
if not OF.perms.can(modifiers.ROW_RANK)then
return false,"Your rank cannot do that."
end
local next=(modifiers.held("mod",key,modifiers.active()[key]or 0)
or modifiers.level(key))
if next<=0 and entry.first~=nil then return modifiers.set_level(key,entry.first)end
local steps=modifiers.step_count(entry)
for _=1,steps+1 do
next=next+1
if next>steps then next=0 end
if modifiers.walkable(entry,next)then break end
end
return modifiers.set_level(key,next)
end
function modifiers.set_level_here(jt,key,level)
if not OF.util.is_host()then return false,"Only the host sets these."end
if jt==nil then return false,"Who asked?"end
if(tonumber(level)or 0)>0 then
local ot=OF.perms.lock_says("o."..tostring(key))
if ot~=nil then return false,ot end
end
if OF.perms.tier(jt)<OF.perms.required(modifiers.ROW_RANK,jt)then
return false,"Your rank cannot do that."
end
return modifiers.apply_level(key,level,jt)
end
function modifiers.set_level(key,level)
local entry=modifiers.BY_KEY[key]
if entry==nil and OF.util.asks(OF.rules,"find")
and OF.rules.find(key)~=nil then
return OF.rules.set(key,level)
end
if entry==nil then return false,"No such modifier."end
if not OF.perms.can(modifiers.ROW_RANK)then
return false,"Your rank cannot do that."
end
if(tonumber(level)or 0)>0 then
local ou=OF.perms.lock_says("o."..tostring(key))
if ou~=nil then return false,ou end
end
if OF.util.is_host()then return modifiers.apply_level(key,level,0)end
if OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does("modset",key,level)
if ok then modifiers.hold("mod",key,tonumber(level))end
return ok,why
end
return false,"No host to ask yet - try again in a second."
end
function modifiers.apply_level(key,level,c_)
local entry=modifiers.BY_KEY[key]
if entry==nil then return false,"No such modifier."end
level=math.floor(tonumber(level)or 0)
if level<0 then level=0 end
if level>modifiers.step_count(entry)then
return false,"That modifier does not go that far."
end
if OF.util.asks(OF.chaos,"release")then OF.chaos.release(key)end
local qb=modifiers.parse(modifiers.text())
if level>0 then level=modifiers.live_step(entry,level)end
if level<=0 then
qb[key]=nil
else
qb[key]=level
for _,other in ipairs(entry.excludes or{})do qb[other]=nil end
end
f1(qb)
if modifiers.round_holds()and level>0 then
if c_~=nil and OF.util.asks(OF.notify,"send_to")then
OF.notify.send_to(network_global_index_from_local(c_),
"A round has the modifiers - this takes effect when it ends.",
"quiet",4)
end
end
if c_~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(c_,modifiers.change_line(key,level))
end
return true
end
function modifiers.clear_here(ju)
if not OF.util.is_host()then return false,"Only the host clears these."end
if ju==nil then return false,"Who asked?"end
if OF.perms.tier(ju)<OF.perms.required(modifiers.ROW_RANK,ju)then
return false,"Your rank cannot do that."
end
return modifiers.clear_now(ju)
end
function modifiers.clear()
if not OF.perms.can(modifiers.ROW_RANK)then
return false,"Your rank cannot do that."
end
if not modifiers.any()then return false,"Nothing is on."end
if OF.util.is_host()then return modifiers.clear_now(0)end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("modclear")
end
return false,"No host to ask yet - try again in a second."
end
function modifiers.clear_now(hK)
if not modifiers.any()then return false,"Nothing is on."end
f1({})
if hK~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(hK,OF.lang.t("everything off"))
end
return true
end
local cn={}
modifiers.worldFaults=0
modifiers.worldFaultLast=nil
function modifiers.world_fault(key,why)
modifiers.worldFaults=modifiers.worldFaults+1
modifiers.worldFaultLast=tostring(key)..": "..tostring(why)
end
local function ce()
for _,entry in ipairs(modifiers.LIST)do
local wanted=(modifiers.in_force(entry.key))
local have=cn[entry.key]or 0
if entry.fades==true and have~=0 and wanted~=0 and have~=wanted then
modifiers.fade_open(entry.key,modifiers.fade_shown(entry.key))
end
if have~=0 and have~=wanted then
if entry.restore~=nil then
local ok,why=pcall(entry.restore)
if not ok then modifiers.world_fault(entry.key,why)end
end
cn[entry.key]=nil
have=0
end
if wanted~=0 and have==0 then
if entry.world~=nil then
local ok,why=pcall(entry.world,wanted)
if not ok then modifiers.world_fault(entry.key,why)end
end
cn[entry.key]=wanted
end
end
modifiers.dress_the_world()
if modifiers.keep_learning~=nil then modifiers.keep_learning()end
modifiers.wear_look(modifiers.look())
end
modifiers.sync_world=ce
hook_event(HOOK_ON_LEVEL_INIT,function()
modifiers.forget_fades()
modifiers.forget_stillness()
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,function()modifiers.dress_the_world()end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.resync()
for _,entry in ipairs(modifiers.LIST)do
if(modifiers.in_force(entry.key))~=0 then cn[entry.key]=nil end
end
ce()
return true
end
function modifiers.mine_changed()
if OF.util.asks(OF.cheats,"forget_room_scale")then
OF.cheats.forget_room_scale()
end
if modifiers.sync_world~=nil then modifiers.sync_world()end
end
modifiers.roundWas=nil
function modifiers.watch_the_round()
local now=modifiers.round_holds()==true
local select=modifiers.select_holds()
if now==modifiers.roundWas and select==modifiers.selectWas then return false end
modifiers.roundWas=now
modifiers.selectWas=select
modifiers.mine_changed()
return true
end
hook_event(HOOK_UPDATE,function()
modifiers.watch_the_round()
modifiers.force_selfcheck()
end,{group="FREE",lend="of_modifiers.lua"})
for _,f2 in ipairs(b0)do
hook_on_sync_table_change(gGlobalSyncTable,f2,f2,function(tag,ov)
bW=bW+1
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(f2)then
return
end
ce()
local pt=OF.util.asks(OF.notify,"credits_on")
and OF.notify.credits_on()
local qL=OF.util.asks(OF.guard,"putting_back")
and OF.guard.putting_back()
local qM=OF.util.asks(OF.chaos,"on")and OF.chaos.on()
if OF.util.asks(OF.notify,"show")and not pt and not qL
and not qM then
local line=modifiers.changed_line(
OF.util.joined(b0,f2,ov),modifiers.text())
if line~=nil then
OF.notify.show("Modifiers: @","quiet",3,line)
end
end
end)
end
hook_on_sync_table_change(gGlobalSyncTable,modifiers.ROUND_KEY,
modifiers.ROUND_KEY,function()
if OF.util.asks(OF.guard,"repair")
and OF.guard.repair(modifiers.ROUND_KEY)then
return
end
ce()
end)
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil then return end
if data.ofp~=modifiers.PACKET then return end
if not OF.util.from_host(data)then return end
if data.what=="clearmine"then
local had=modifiers.mine_any()
modifiers.clear_mine()
if had then
OF.notify.show("The host cleared your own modifier settings",
"info",4)
end
end
if data.what=="clearvision"then
local had=modifiers.vision_mine_any()
modifiers.forget_vision_mine()
if had then
OF.notify.show("The host cleared the picture you built","info",4)
end
end
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.forget_applied_on_load()
local kx=0
for _,entry in ipairs(modifiers.LIST)do
if(cn[entry.key]or 0)~=0
and(modifiers.in_force(entry.key))==0
and entry.restore~=nil then
local ok=pcall(entry.restore)
if ok then kx=kx+1 end
end
end
for key in pairs(cn)do cn[key]=nil end
return kx
end
hook_event(HOOK_ON_LEVEL_INIT,function()
modifiers.forget_applied_on_load()
ce()
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_MARIO_UPDATE,modifiers.quiet_scoped(function(m)
if m==nil or m.playerIndex~=0 then return end
for _,entry in ipairs(modifiers.LIST)do
if entry.apply~=nil and modifiers.level(entry.key)>0 then entry.apply(m)end
end
end),{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,tn)
if m==nil or m.playerIndex~=0 then return end
local class=modifiers.setting("floor","class",nil)
if class~=nil then return class end
return nil
end,{group="FREE",lend="of_modifiers.lua"})
do
local jc=8
local d7=nil
local function ic()
if d7~=nil then return d7 end
local bases={
"SOUND_ACTION_TERRAIN_JUMP",
"SOUND_ACTION_TERRAIN_LANDING",
"SOUND_ACTION_TERRAIN_STEP",
"SOUND_ACTION_TERRAIN_BODY_HIT_GROUND",
"SOUND_ACTION_TERRAIN_STEP_TIPTOE",
"SOUND_ACTION_TERRAIN_STUCK_IN_GROUND",
"SOUND_ACTION_TERRAIN_HEAVY_LANDING",
"SOUND_MOVING_TERRAIN_SLIDE",
"SOUND_MOVING_TERRAIN_RIDING_SHELL",
}
local map={}
for _,name in ipairs(bases)do
local base=_G[name]
if type(base)=="number"then
for terrain=0,jc-1 do
map[base+(terrain<<16)]=base
end
end
end
d7=map
return map
end
local g5=nil
local function fK()
if g5~=nil then return g5 end
local qN={
{"SOUND_ACTION_TERRAIN_STEP","SOUND_ACTION_METAL_STEP"},
{"SOUND_ACTION_TERRAIN_STEP_TIPTOE","SOUND_ACTION_METAL_STEP_TIPTOE"},
{"SOUND_ACTION_TERRAIN_JUMP","SOUND_ACTION_METAL_JUMP"},
{"SOUND_ACTION_TERRAIN_LANDING","SOUND_ACTION_METAL_LANDING"},
{"SOUND_ACTION_TERRAIN_HEAVY_LANDING","SOUND_ACTION_METAL_HEAVY_LANDING"},
}
local map={}
for _,ve in ipairs(qN)do
local base,qc=_G[ve[1]],_G[ve[2]]
if type(base)=="number"and type(qc)=="number"then map[base]=qc end
end
g5=map
return map
end
modifiers.metal_lookup=fK
function modifiers.footstep_for(dQ)
if type(dQ)~="number"then return nil end
local wanted=modifiers.setting("steps","terrain",nil)
if wanted==nil then return nil end
local base=ic()[dQ]
if base==nil then return nil end
if modifiers.setting("steps","metal",false)==true then
local mR=fK()[base]
if mR~=nil then return mR~=dQ and mR or nil end
end
local lV=base+(wanted<<16)
if lV==dQ then return nil end
return lV
end
local aC={}
do
local sy={}
local candidates=table.pack(
SOUND_GENERAL_COIN,SOUND_GENERAL_RED_COIN,SOUND_GENERAL_BOING1,
SOUND_GENERAL_EXPLOSION6,SOUND_OBJ_GOOMBA_ALERT,SOUND_GENERAL_OPEN_WOOD_DOOR,
SOUND_GENERAL_CLOSE_WOOD_DOOR,SOUND_ACTION_HIT,SOUND_ACTION_SPIN,
SOUND_ACTION_TWIRL,SOUND_ACTION_THROW,SOUND_ACTION_BONK,SOUND_OBJ_STOMPED,
SOUND_GENERAL_BREAK_BOX,SOUND_MENU_CAMERA_BUZZ,SOUND_GENERAL_COLLECT_1UP,
SOUND_OBJ_BOBOMB_WALK,SOUND_OBJ_KOOPA_TALK,SOUND_GENERAL_CANNON_UP,
SOUND_GENERAL_PAINTING_EJECT,SOUND_MENU_STAR_SOUND)
for index=1,candidates.n do
local bits=candidates[index]
if type(bits)=="number"and not sy[bits]then
sy[bits]=true
aC[#aC+1]=bits
end
end
end
modifiers.SHUFFLED_SOUNDS=aC
function modifiers.shuffled_sound(iM)
if type(iM)~="number"then return nil end
if modifiers.setting("pitch","shuffle",false)~=true then return nil end
local count=#aC
if count<2 then return nil end
local at=nil
for index,bits in ipairs(aC)do
if bits==iM then at=index break end
end
if at==nil then return nil end
local vf=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local level=vf~=nil and tonumber(vf.currLevelNum)or 0
local turn=(level*7)%(count-1)+1
return aC[(at-1+turn)%count+1]
end
hook_event(HOOK_ON_PLAY_SOUND,function(b1,pos)
do
local qd=OF.groups.mutes_sound(pos)
if qd~=nil then return qd end
end
if OF.util.asks(OF.zoneworld,"sound")then
local qe=OF.zoneworld.sound(b1,pos)
if qe~=nil then return qe end
end
local edited,gB=nil,nil
if OF.util.asks(OF.soundedit,"on_sound")then
edited,gB=OF.soundedit.on_sound(b1,pos)
if edited==0 then return modifiers.CANCEL_SOUND end
end
local f3=modifiers.footstep_for(edited or b1)or edited
local qf=modifiers.shuffled_sound(f3 or b1)
if qf~=nil then f3=qf end
local qO=modifiers.pitch_for(f3 or b1,pos,gB)
local out=qO or f3
if OF.util.asks(OF.gamemodes,"hears_all_bits")then
local whole=OF.gamemodes.hears_all_bits(out or b1)
if whole~=nil then return whole end
end
return out
end,{group="FREE",lend="of_modifiers.lua"})
end
do
local ky=16
local lanterns={}
local lq={}
local bT=false
local hL=nil
local function a1()
if next(lanterns)~=nil and not OF.util.le_ours(hL)then
for mS in pairs(lanterns)do lanterns[mS]=nil end
end
hL=OF.util.le_gen()
end
modifiers.lanterns_of_this_pool=a1
local ie=90
function modifiers.lantern_count()
local count=0
for _ in pairs(lanterns)do count=count+1 end
return count
end
function modifiers.clear_lanterns()
local had=next(lanterns)~=nil
a1()
for mT,id in pairs(lanterns)do
OF.util.optional("le_remove_light",nil,id)
lanterns[mT]=nil
end
bT=false
if had and not modifiers.owns_lighting()then
OF.util.optional("le_set_enabled",nil,false)
end
return true
end
function modifiers.lantern_note()
if modifiers.level("lantern")<=0 then return nil end
if modifiers.level("dark")>0 then return nil end
return OF.lang.t("Darkness under it - a lamp wants a dark room.")
end
local function lr(hM)
local m=gMarioStates[hM]
if m==nil or m.pos==nil then return nil end
if OF.util.optional("is_player_active",0,m)==0 then return nil end
local scale=1.0
if OF.util.asks(OF.cheats,"wanted_scale_for")then
local worn=OF.cheats.wanted_scale_for(hM)
if type(worn)=="number"and worn>0 then scale=worn end
end
local sz=m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
local at=(sz~=nil and sz.pos~=nil)and sz.pos or m.pos
return at.x,at.y+ie*scale,at.z
end
local function kz(kind,eS,e2,radius,glow)
if kind==nil then return nil end
local frame=OF.util.optional("get_global_timer",0)or 0
if kind=="gutter"then
local tick=math.floor(frame/3)+eS*977
local n=(tick*1103515245+12345)%2147483648
local sA=(n%1000)/1000
return e2[1],e2[2],e2[3],radius,glow*(0.45+0.55*sA)
end
if kind=="breathe"then
local phase=((frame+eS*11)%90)/90
local qg=math.sin(phase*2*math.pi)
return e2[1],e2[2],e2[3],
radius*(0.78+0.22*qg),glow*(0.70+0.30*qg)
end
if kind=="alarm"then
local other=(math.floor(frame/12)+eS)%2==1
if other then
return 255-e2[1],255-e2[2],255-e2[3],radius,glow
end
return e2[1],e2[2],e2[3],radius,glow
end
return nil
end
local function de(value)
local n=math.floor((value or 0)+0.5)
if n<0 then return 0 end
if n>255 then return 255 end
return n
end
local function ek()
local step=modifiers.level("lantern")
if step<=0 then
if next(lanterns)~=nil then modifiers.clear_lanterns()end
return
end
if next(lanterns)==nil and not modifiers.owns_lighting()
and OF.util.optional("le_is_enabled",false)then
if not bT then
bT=true
OF.notify.show("Another mod owns the lighting - the lanterns are off",
"warn",5)
end
return
end
local ow=modifiers.setting("lantern","light",nil)
if ow==nil then return end
local radius=modifiers.setting("lantern","radius",1200)
local glow=modifiers.setting("lantern","glow",1.2)
local beat=modifiers.setting("lantern","beat",nil)
local sB=modifiers.setting("lantern","spread",false)
local here=lq
for k in pairs(here)do here[k]=nil end
a1()
for _,entry in ipairs(OF.util.connected_players())do
local bz=entry.localIndex
if modifiers.lantern_count()<ky or lanterns[bz]~=nil then
local x,y,z=lr(bz)
if x~=nil then
here[bz]=true
local id=lanterns[bz]
if id==nil or not OF.util.optional("le_light_exists",false,id)then
id=OF.util.optional("le_add_light",nil,
x,y,z,ow[1],ow[2],ow[3],radius,glow)
lanterns[bz]=id
if sB and id~=nil then
OF.util.optional("le_set_light_use_surface_normals",
nil,id,false)
end
else
OF.util.optional("le_set_light_pos",nil,id,x,y,z)
local r,g,b,wide,sC=
kz(beat,bz,ow,radius,glow)
if r~=nil then
OF.util.optional("le_set_light_color",nil,id,
de(r),de(g),de(b))
OF.util.optional("le_set_light_radius",nil,id,wide)
OF.util.optional("le_set_light_intensity",nil,id,sC)
end
end
end
end
end
for hN,id in pairs(lanterns)do
if not here[hN]then
OF.util.optional("le_remove_light",nil,id)
lanterns[hN]=nil
end
end
end
modifiers.lantern_update=ek
hook_event(HOOK_UPDATE,ek,{group="FREE",lend="of_modifiers.lua"})
end
do
local ig=30000
function modifiers.gas_level()
if modifiers.level("gas")<=0 then return nil end
if modifiers.setting("gas","everywhere",false)==true then
return ig
end
local share=modifiers.setting("gas","share",nil)
if share==nil then return nil end
if not(OF.util.asks(OF.ground,"lowest")and OF.util.asks(OF.ground,"highest"))then
return nil
end
local low=OF.ground.lowest()
local high=OF.ground.highest()
if low==nil or high==nil or high<=low then return nil end
return low+(high-low)*share
end
function modifiers.gas_reaches()
local sD=modifiers.gas_level()
if sD==nil then return false end
if find_poison_gas_level==nil then return true end
local m=gMarioStates[0]
local x,z=0,0
if m~=nil and m.pos~=nil then x,z=m.pos.x,m.pos.z end
local ok,ox=pcall(find_poison_gas_level,x,z)
if not ok or type(ox)~="number"then return true end
return ox>=sD
end
function modifiers.gas_note()
if modifiers.level("gas")<=0 then return nil end
if modifiers.gas_level()==nil then
return OF.lang.t("This level's floors are not measured yet.")
end
if not modifiers.gas_reaches()then
return OF.lang.t("This course will not take gas - nothing happens.")
end
if modifiers.setting("gas","everywhere",false)==true then
return OF.lang.t("Everywhere - eighteen seconds from full.")
end
return nil
end
function modifiers.clear_gas()
return true
end
hook_event(HOOK_ON_FIND_POISON_GAS_LEVEL,function(x,z,current)
if modifiers.gasHushed then return nil end
local pu=modifiers.gas_level()
if pu==nil then return nil end
if type(current)=="number"and current>pu then return nil end
return pu
end,{group="FREE",lend="of_modifiers.lua"})
end
do
local fa=6
local el=8
local lt=5
local aX={}
local eT={}
local bU=nil
function modifiers.cluster_pending()
return#aX
end
function modifiers.stunt_pending()
return bU~=nil
end
function modifiers.clear_cluster()
for index=#aX,1,-1 do aX[index]=nil end
for key in pairs(eT)do eT[key]=nil end
bU=nil
return true
end
local function cy()
return OF.util.optional("get_global_timer",0)or 0
end
function modifiers.begin_cluster(x,y,z)
local rings=modifiers.setting("cluster","rings",nil)
if rings==nil then return false end
if x==nil or y==nil or z==nil then return false end
while#aX>=fa do table.remove(aX,1)end
table.insert(aX,{
x=x,y=y,z=z,
rings=rings,
reach=modifiers.setting("cluster","reach",340),
ring=0,
at=cy(),
})
return true
end
local function kA(mU,ring)
local radius=mU.reach*ring
for index=0,el-1 do
local angle=index*2*math.pi/el
OF.util.optional("spawn_non_sync_object",nil,
id_bhvExplosion,E_MODEL_EXPLOSION,
mU.x+math.sin(angle)*radius,
mU.y+30,
mU.z+math.cos(angle)*radius,
nil)
end
end
local function eo()
if#aX==0 then return end
if modifiers.level("cluster")<=0 then
modifiers.clear_cluster()
return
end
local now=cy()
for index=#aX,1,-1 do
local fL=aX[index]
if now-fL.at>=fL.ring*lt then
fL.ring=fL.ring+1
kA(fL,fL.ring)
if fL.ring>=fL.rings then table.remove(aX,index)end
end
end
end
modifiers.cluster_update=eo
local function fM()
if bU==nil then return false end
if modifiers.level("cluster")<=0 then
bU=nil
return false
end
if cy()<bU then return false end
bU=nil
local m=gMarioStates[0]
if m==nil then return false end
local jump,triple=_G["ACT_JUMP"],_G["ACT_TRIPLE_JUMP"]
if jump==nil or triple==nil then return false end
if m.action~=jump then return false end
local write=OF.util.binding("set_mario_action")
if write==nil then return false end
write(m,triple,0)
return true
end
modifiers.stunt_update=fM
function modifiers.watch_the_pound(m)
if m==nil then return false end
local rings=modifiers.level("cluster")>0
local qh=modifiers.level("wave")>0
local mV=modifiers.level("shove")>0
if not rings and not qh and not mV then return false end
local ih=_G["ACT_GROUND_POUND_LAND"]
if ih==nil then return false end
local index=m.playerIndex or 0
local was=eT[index]
eT[index]=m.action
if m.action~=ih or was==ih then return false end
if m.pos==nil then return false end
local made=rings and modifiers.begin_cluster(m.pos.x,m.pos.y,m.pos.z)
or false
if qh and m.playerIndex==0 then
local floor=tonumber(m.floorHeight)
if floor==nil then floor=m.pos.y end
if modifiers.begin_wave(m.pos.x,floor,m.pos.z)then made=true end
end
if mV and modifiers.shake_the_floor(m.pos.x,m.pos.y,m.pos.z)>0 then
made=true
end
if mV and modifiers.feel_the_tremor(m)then made=true end
if rings and m.playerIndex==0 and m.heldObj==nil then
local gap=modifiers.setting("cluster","stunt",nil)
local jump=_G["ACT_JUMP"]
local write=OF.util.binding("set_mario_action")
if gap~=nil and jump~=nil and write~=nil then
write(m,jump,0)
bU=cy()+gap
made=true
end
end
return made
end
hook_event(HOOK_MARIO_UPDATE,function(m)modifiers.watch_the_pound(m)end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_UPDATE,function()
eo()
fM()
end,{group="FREE",lend="of_modifiers.lua"})
end
do
local g6=4
local pv=24
local bf={}
local cN={}
function modifiers.wave_pending()
return#bf
end
function modifiers.waves_live()
local kept=0
for index=1,#cN do
local mW=cN[index]
cN[index]=nil
if OF.util.alive(mW)and mW.activeFlags~=0 and not OF.util.stale(mW)then
kept=kept+1
cN[kept]=mW
end
end
return kept
end
function modifiers.clear_waves()
for index=#bf,1,-1 do bf[index]=nil end
for index=#cN,1,-1 do
local pw=cN[index]
if OF.util.alive(pw)and not OF.util.stale(pw)then pw.activeFlags=0 end
cN[index]=nil
end
return true
end
local function kB()
return OF.util.optional("get_global_timer",0)or 0
end
local function oy(x,y,z)
if OF.groups.shares_room()then return nil end
local sE=OF.slots.spawn_sync(
id_bhvBowserShockWave,E_MODEL_BOWSER_WAVE,x,y,z,nil)
if sE==nil then return false end
OF.util.keep_in(cN,sE)
return true
end
function modifiers.begin_wave(x,y,z)
local qi=modifiers.setting("wave","waves",nil)
if qi==nil then return false end
if x==nil or y==nil or z==nil then return false end
while#bf>=g6 do table.remove(bf,1)end
table.insert(bf,{
x=x,y=y,z=z,
waves=qi,
sent=0,
at=kB(),
})
return true
end
local function gC()
if#cN>0 then modifiers.waves_live()end
if#bf==0 then return end
if modifiers.level("wave")<=0 then
modifiers.clear_waves()
return
end
local now=kB()
for index=#bf,1,-1 do
local c0=bf[index]
if now-c0.at>=c0.sent*pv then
c0.sent=c0.sent+1
oy(c0.x,c0.y,c0.z)
if c0.sent>=c0.waves then table.remove(bf,index)end
end
end
end
modifiers.wave_update=gC
local oz=70
local hO,jd=1.9,2.4
local hP,je=4.0,4.8
local function ii(kC)
if not OF.util.alive(kC)then return false end
if kC.activeFlags==0 then return false end
local qj=tonumber(kC.oTimer)
local size=tonumber(kC.oBowserShockWaveUnkF4)
local away=tonumber(kC.oDistanceToMario)
if qj==nil or size==nil or away==nil then return false end
if qj>=oz then return false end
if(size*hO<away and away<size*jd)
or(size*hP<away and away<size*je)then
return true
end
return false
end
local function kD(uo)
for index=1,#cN do
if cN[index]==uo then return true end
end
return false
end
local b2=false
function modifiers.wave_spares_you()
return b2
end
function modifiers.clear_spared()
b2=false
return true
end
local function dR()
b2=false
if#cN==0 then return false end
local m=gMarioStates[0]
if m==nil then return false end
if OF.util.optional("mario_is_in_air_action",0,m)~=0 then return false end
local mine,oA=false,false
local kE=OF.util.optional("obj_get_first_with_behavior_id",nil,
id_bhvBowserShockWave)
while kE~=nil do
local oB=OF.util.optional("obj_get_next_with_same_behavior_id",
nil,kE)
if ii(kE)then
if kD(kE)then mine=true else oA=true end
end
kE=oB
end
b2=mine and not oA
return b2
end
modifiers.judge_the_waves=dR
function modifiers.take_the_shock_back(m)
if not b2 then return false end
if m==nil or(m.playerIndex or 0)~=0 then return false end
local obj=m.marioObj
if obj==nil then return false end
local bit=_G["INT_STATUS_HIT_BY_SHOCKWAVE"]
if bit==nil then return false end
local status=tonumber(obj.oInteractStatus)
if status==nil or not OF.util.has_flag(status,bit)then return false end
obj.oInteractStatus=status-bit
return true
end
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_BOWSER_WAVE}end)
hook_event(HOOK_UPDATE,function()
gC()
dR()
end,{group="FREE",lend="of_modifiers.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)modifiers.take_the_shock_back(m)end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
end
do
local tp={
"id_bhvPushableMetalBox",
"id_bhvBreakableBox",
"id_bhvBreakableBoxSmall",
"id_bhvJrbFloatingBox",
"id_bhvExclamationBox",
"id_bhvFreeBowlingBall",
}
local mX=24
local f4=0
function modifiers.shove_shifted()
return f4
end
function modifiers.clear_shove()
f4=0
return true
end
local function oC(object)
local oD=tonumber(object.oSyncID)or 0
if OF.util.optional("sync_object_is_initialized",false,oD)~=true then
return true
end
if modifiers.room_level("shove")<=0 then return false end
return OF.util.optional("sync_object_is_owned_locally",false,oD)==true
end
modifiers.TREMOR_HEIGHT=300
function modifiers.feel_the_tremor(bA)
local mY=modifiers.setting("shove","reach",nil)
local qk=modifiers.setting("shove","shake",nil)
if mY==nil or bA==nil or bA.pos==nil then return false end
local me=gMarioStates[0]
if me==nil or me.pos==nil then return false end
local dx,dz=me.pos.x-bA.pos.x,me.pos.z-bA.pos.z
local flat=math.sqrt(dx*dx+dz*dz)
local high=math.abs(me.pos.y-bA.pos.y)
local px=false
if qk~=nil and flat<=mY*1.5 and high<=modifiers.TREMOR_HEIGHT*2 then
OF.util.optional("set_camera_shake_from_point",nil,qk,
bA.pos.x,bA.pos.y,bA.pos.z)
px=true
end
if(bA.playerIndex or 0)~=0 and flat<=mY
and high<=modifiers.TREMOR_HEIGHT then
local group=OF.util.action_group(me.action)
local standing=group==OF.util.action_group(ACT_GROUP_STATIONARY)
or group==OF.util.action_group(ACT_GROUP_MOVING)
local sF=_G["ACT_SHOCKWAVE_BOUNCE"]
local write=OF.util.binding("set_mario_action")
if standing and sF~=nil and me.action~=sF and write~=nil then
write(me,sF,0)
px=true
end
end
return px
end
function modifiers.shake_the_floor(x,y,z)
local jv=modifiers.setting("shove","reach",nil)
local ql=modifiers.setting("shove","shove",nil)
if jv==nil or ql==nil then return 0 end
if x==nil or z==nil then return 0 end
if jv<=0 then return 0 end
local moved=0
for _,name in ipairs(tp)do
local gD=_G[name]
if gD~=nil then
local object=OF.util.optional("obj_get_first_with_behavior_id",
nil,gD)
while object~=nil and moved<mX do
local oE=OF.util.optional(
"obj_get_next_with_same_behavior_id",nil,object)
if OF.util.alive(object)and object.activeFlags~=0 then
local dx=(tonumber(object.oPosX)or 0)-x
local dz=(tonumber(object.oPosZ)or 0)-z
local away=math.sqrt(dx*dx+dz*dz)
if away>0 and away<jv and oC(object)then
local share=ql*(1-away/jv)
object.oPosX=object.oPosX+dx/away*share
object.oPosZ=object.oPosZ+dz/away*share
moved=moved+1
end
end
object=oE
end
end
end
f4=f4+moved
return moved
end
end
do
local iN=0x4F460100
local iO=1500
local jf=300
local mZ=400
local fN=1600
local m_=3200
local iP=3900
local oF=36
local m0=2
local kF=1
local oG=450
modifiers.bombRefused=0
local df=0
function modifiers.beh_params_of(o)return o.oBehParams end
function modifiers.active_flags_of(o)return o.activeFlags end
function modifiers.bomb_marked(o)
if o==nil then return false end
local sG,mark=pcall(modifiers.beh_params_of,o)
return sG==true and mark==iN
end
modifiers.bombNodeSeen=setmetatable({},{__mode="k"})
local function dg(o)
if o==nil then return false end
local ok,flags=pcall(modifiers.active_flags_of,o)
if not ok or type(flags)~="number"or flags==0 then return false end
if OF.util.optional("obj_has_behavior_id",1,o,id_bhvBobomb)~=1 then
return false
end
if not modifiers.bomb_marked(o)then return false end
local tM=o.header~=nil and o.header.gfx or nil
local sH=tM~=nil and tM.sharedChild or nil
local key=sH~=nil and sH._pointer or false
if modifiers.bombNodeSeen[o]==key then return true end
if OF.util.optional("obj_has_model_extended",1,o,E_MODEL_BLACK_BOBOMB)~=1 then
return false
end
modifiers.bombNodeSeen[o]=key
return true
end
modifiers.bomb_is_ours=dg
local function aK()
local found={}
if id_bhvBobomb==nil then return found end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBobomb)
local guard=0
while o~=nil and guard<512 do
guard=guard+1
if dg(o)then table.insert(found,o)end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return found
end
modifiers.bombs_standing=aK
do
local cf=OF.bind("obj_get_first_with_behavior_id")
function modifiers.any_bomb_standing()
if id_bhvBobomb==nil then return false end
local o=cf(id_bhvBobomb)
local guard=0
while o~=nil and guard<512 do
guard=guard+1
if dg(o)then return true end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return false
end
end
function modifiers.bomb_count()
return#aK()
end
function modifiers.clear_bombs()
local pz=0
for _,o in ipairs(aK())do
OF.util.optional("obj_mark_for_deletion",nil,o)
pz=pz+1
end
df=0
return pz
end
function modifiers.bomb_mine_to_drop()
local sI=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if sI==nil then return false end
if type(sI.globalIndex)~="number"then return false end
local at=OF.util.area_authority()
if at~=nil then return at==0 end
for _,entry in ipairs(OF.util.connected_players())do
local other=entry.np
if other~=nil and other~=sI and modifiers.same_room(other,sI)
and other.currAreaSyncValid~=false
and type(other.globalIndex)=="number"
and other.globalIndex<sI.globalIndex then
return false
end
end
return true
end
function modifiers.same_room(a,b)
return a.currLevelNum==b.currLevelNum and a.currAreaIndex==b.currAreaIndex
and(a.currActNum or 0)==(b.currActNum or 0)
end
local function di()
local vg=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if vg==nil then return{}end
local out={}
for _,entry in ipairs(OF.util.connected_players())do
local other=entry.np
if other~=nil and modifiers.same_room(other,vg)then
local m=gMarioStates~=nil and gMarioStates[entry.localIndex]or nil
if m~=nil and m.marioObj~=nil and m.pos~=nil
and OF.util.optional("is_player_active",0,m)~=0 then
table.insert(out,{index=entry.localIndex,
global=other.globalIndex or 0,m=m})
end
end
end
table.sort(out,function(a,b)return a.global<b.global end)
return out
end
modifiers.bomb_targets=di
function modifiers.bomb_drop(x,ground,z)
if type(ground)~="number"then return nil end
local bottom=-11000
if gLevelValues~=nil and type(gLevelValues.floorLowerLimit)=="number"then
bottom=gLevelValues.floorLowerLimit
end
if ground<=bottom then return nil end
local fall=iO
if OF.util.asks(OF.warp,"land_height")then
local lW=OF.warp.land_height(iO)
if type(lW)=="number"then fall=lW end
end
if fall>fN then fall=fN end
local roof=OF.util.optional("find_ceil_height",nil,x,ground+20,z)
if type(roof)=="number"then
local room=roof-ground-jf
if room<fall then fall=room end
end
if fall<mZ then return nil end
return fall
end
local function iQ(o)
if o==nil then return end
if not modifiers.bomb_marked(o)then return end
local ground=o.oPosY
local fall=modifiers.bomb_drop(o.oPosX,ground,o.oPosZ)
if fall==nil then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
o.oPosY=ground+fall
o.oAction=BOBOMB_ACT_LAUNCHED
o.oVelY=0
o.oForwardVel=0
end
function modifiers.rain_spot(who,f5,tries)
if who==nil or#who==0 then return nil end
local kG,pA,m1,pB=nil,nil,nil,nil
for _,entry in ipairs(who)do
local p=entry.m~=nil and entry.m.pos or nil
if p~=nil then
kG=math.min(kG or p.x,p.x-f5)
pA=math.max(pA or p.x,p.x+f5)
m1=math.min(m1 or p.z,p.z-f5)
pB=math.max(pB or p.z,p.z+f5)
end
end
if kG==nil then return nil end
for _=1,tries or 8 do
local x=kG+(pA-kG)*OF.util.random_int(0,10000)/10000
local z=m1+(pB-m1)*OF.util.random_int(0,10000)/10000
local best,m2=nil,nil
for _,entry in ipairs(who)do
local p=entry.m~=nil and entry.m.pos or nil
if p~=nil then
local d=(x-p.x)*(x-p.x)+(z-p.z)*(z-p.z)
if d<=f5*f5 and(m2==nil or d<m2)then
best,m2=entry.m,d
end
end
end
if best~=nil then return x,z,best end
end
return nil
end
function modifiers.rain_floor(x,z,m)
local y=m.pos.y
local ground=OF.util.optional("find_floor_height",nil,x,y+100,z)
local bottom=-11000
if gLevelValues~=nil and type(gLevelValues.floorLowerLimit)=="number"then
bottom=gLevelValues.floorLowerLimit
end
if type(ground)~="number"or ground<=bottom then
ground=OF.util.optional("find_floor_height",nil,x,y+1500,z)
end
if type(ground)~="number"or ground<=bottom then return nil end
return ground
end
local function qP(who,own)
if OF.groups.shares_room()then return false end
local x,z,m=modifiers.rain_spot(who,m_)
if x==nil then return false end
local ground=modifiers.rain_floor(x,z,m)
if ground==nil then return false end
local sea=OF.util.optional("find_water_level",nil,x,z)
if type(sea)=="number"and sea>ground then return false end
local fall=modifiers.bomb_drop(x,ground,z)
if fall==nil then return false end
for _,y in ipairs({ground,ground+fall})do
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
if dx*dx+dy*dy+dz*dz>iP*iP then return false end
end
local made=OF.util.optional(own and"spawn_non_sync_object"or"spawn_sync_object",nil,
id_bhvBobomb,E_MODEL_BLACK_BOBOMB,x,ground+fall,z,
function(o)
o.oBehParams=iN
o.oAction=BOBOMB_ACT_LAUNCHED
o.oVelY=0
o.oForwardVel=0
end)
if made==nil then
modifiers.bombRefused=modifiers.bombRefused+1
return false
end
return true
end
local function e3()
local taken=0
for _,o in ipairs(aK())do
local held=o.oHeldState
local age=o.oTimer
if(held==nil or held==0)and type(age)=="number"
and age>oG then
OF.util.optional("obj_mark_for_deletion",nil,o)
taken=taken+1
end
end
return taken
end
modifiers.age_the_bombs=e3
function modifiers.rain_held_here()
if modifiers.select_holds()then return true end
return modifiers.mine_state("snow")==false
end
function modifiers.room_setting(key,field,fallback)
local entry=modifiers.BY_KEY[key]
if entry==nil or entry.levels==nil then return fallback end
local level=modifiers.room_level(key)
local step=level>0 and entry.levels[level]or nil
if step==nil or step[field]==nil then return fallback end
return step[field]
end
local gE=false
local function eU(list,hide)
local invisible=GRAPH_RENDER_INVISIBLE or 16
for _,o in ipairs(list)do
local m3=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if m3~=nil then
local flags=tonumber(m3.flags)or 0
local now=(flags&invisible)~=0
if hide and not now then m3.flags=flags|invisible
elseif not hide and now then m3.flags=flags&~invisible end
end
end
gE=hide
end
modifiers.hide_bombs=eU
local function gF()
local sJ=modifiers.setting("snow","bombs",false)
local kH=modifiers.room_setting("snow","bombs",false)==true
local held=not sJ and modifiers.rain_held_here()
if not sJ and not(held and kH)then
if modifiers.any_bomb_standing()then modifiers.clear_bombs()end
return false
end
if held then eU(aK(),true)
elseif gE then eU(aK(),false)end
e3()
if df>0 then
df=df-1
return false
end
local me=gMarioStates~=nil and gMarioStates[0]or nil
if me==nil or me.marioObj==nil then return false end
local own=not kH
local who
if own then
who={}
for _,target in ipairs(di())do
if target.index==0 then table.insert(who,target)end
end
else
if not modifiers.bomb_mine_to_drop()then return false end
who=di()
if held then
for i=#who,1,-1 do
if who[i].index==0 then table.remove(who,i)end
end
end
end
if#who==0 then return false end
df=m0
local room=oF-modifiers.bomb_count()
if room<=0 then return false end
local made=0
for _=1,math.min(kF,room)do
if qP(who,own)then made=made+1 end
end
return made>0
end
modifiers.bomb_update=gF
modifiers.bomb_init=iQ
function modifiers.bomb_note()
local refused=modifiers.bombRefused or 0
if refused>0 then
return OF.lang.fill("@ falling - @ the engine would not let us spawn.",
modifiers.bomb_count(),refused)
end
return OF.lang.fill("@ Bob-omb(s) falling, the same ones for everybody.",
modifiers.bomb_count())
end
hook_event(HOOK_UPDATE,gF,{group="FREE",lend="of_modifiers.lua"})
if id_bhvBobomb~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvBobomb,OBJ_LIST_DESTRUCTIVE,false,iQ,nil)
end
end
do
local hQ=6
local fO=3
local iR=80
local iS=8
local iT=180
local m4=3500
local iU=900
local a3={}
local a6=0
local function hR(who)
local x,z,m=modifiers.rain_spot(who,m4)
if x==nil then return nil end
local ground=modifiers.rain_floor(x,z,m)
if ground==nil then return nil end
local sea=OF.util.optional("find_water_level",nil,x,z)
if type(sea)=="number"and sea>ground then return nil end
local fall=iU
if OF.util.asks(OF.warp,"land_height")then
local lX=OF.warp.land_height(iU)
if type(lX)=="number"then fall=lX end
end
local roof=OF.util.optional("find_ceil_height",nil,x,ground+20,z)
if type(roof)=="number"then
local room=roof-ground-300
if room<fall then fall=room end
end
if fall<200 then return nil end
return x,ground+fall,z
end
function modifiers.drop_coin_count()
return OF.util.coin_live(a3)
end
function modifiers.drop_pouch()
return a3
end
function modifiers.drop_life_count()
local live=0
if id_bhv1upWalking==nil then return 0 end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,
id_bhv1upWalking)
local guard=0
while o~=nil and guard<512 do
guard=guard+1
local ok,flags=pcall(modifiers.active_flags_of,o)
if ok and type(flags)=="number"and flags~=0 then
live=live+1
end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return live
end
function modifiers.clear_drops()
OF.util.coin_sweep(a3)
OF.util.coin_live(a3)
a6=0
return true
end
local bt={}
function modifiers.drop_mine_count()
return OF.util.coin_live(bt)
end
local function m5()
for _,o in ipairs(bt)do
if OF.util.alive(o)and o.activeFlags~=0 and not OF.util.stale(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
OF.util.coin_live(bt)
end
local function oH(what,x,y,z)
if OF.groups.shares_room()then return false end
local made
if what=="coins"then
if id_bhvSingleCoinGetsSpawned==nil then return false end
made=OF.util.optional("spawn_non_sync_object",nil,
id_bhvSingleCoinGetsSpawned,E_MODEL_YELLOW_COIN,x,y,z,nil)
else
if id_bhv1upWalking==nil then return false end
made=OF.util.optional("spawn_non_sync_object",nil,
id_bhv1upWalking,E_MODEL_1UP,x,y,z,
OF.util.spawn_setup(function(o)
o.oAction=1
o.oVelY=0
o.oForwardVel=0
o.oIntangibleTimer=0
end))
end
if made==nil then return false end
OF.util.keep_in(bt,made)
return true
end
local function oI(x,y,z)
if id_bhv1upWalking==nil then return false end
if OF.groups.shares_room()then return false end
local made=OF.util.optional("spawn_sync_object",nil,
id_bhv1upWalking,E_MODEL_1UP,x,y,z,
OF.util.spawn_setup(function(o)
o.oAction=1
o.oVelY=0
o.oForwardVel=0
o.oIntangibleTimer=0
end))
return made~=nil
end
function modifiers.drop_update()
local what=modifiers.setting("snow","drop",nil)
if what~="coins"and what~="lives"then what=nil end
local cp=modifiers.room_setting("snow","drop",nil)
if cp~="coins"and cp~="lives"then cp=nil end
local own=what~=nil and cp==nil
if not own and#bt>0 then m5()end
if own then
if a6>0 then
a6=a6-1
return false
end
local me=gMarioStates~=nil and gMarioStates[0]or nil
if me==nil or me.marioObj==nil then return false end
local who={}
for _,target in ipairs(modifiers.bomb_targets())do
if target.index==0 then table.insert(who,target)end
end
if#who==0 then return false end
a6=hQ
for _,o in ipairs(bt)do
if OF.util.alive(o)and o.activeFlags~=0 and not OF.util.stale(o)
and type(o.oTimer)=="number"and o.oTimer>iT then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
local most=what=="coins"and iR or iS
local room=most-OF.util.coin_live(bt)
local pC=0
for _=1,math.min(fO,math.max(room,0))do
local x,y,z=hR(who)
if x~=nil and oH(what,x,y,z)then pC=pC+1 end
end
return pC>0
end
local pD=what==nil and cp~=nil
what=cp or what
if what==nil then
if#a3>0 and not modifiers.rain_held_here()then modifiers.clear_drops()end
return false
end
if a6>0 then
a6=a6-1
return false
end
local me=gMarioStates~=nil and gMarioStates[0]or nil
if me==nil or me.marioObj==nil then return false end
if not modifiers.bomb_mine_to_drop()then return false end
local who=modifiers.bomb_targets()
if pD then
for i=#who,1,-1 do
if who[i].index==0 then table.remove(who,i)end
end
end
if#who==0 then return false end
a6=hQ
local room
if what=="coins"then
for _,coin in ipairs(a3)do
if OF.util.alive(coin)and coin.activeFlags~=0 and not OF.util.stale(coin)
and type(coin.oTimer)=="number"and coin.oTimer>iT then
OF.util.optional("obj_mark_for_deletion",nil,coin)
end
end
room=iR-OF.util.coin_live(a3)
else
room=iS-modifiers.drop_life_count()
end
if room<=0 then return false end
local pE=0
for _=1,math.min(fO,room)do
do
local x,y,z=hR(who)
if x~=nil then
local put
if what=="coins"then
put=OF.util.coin_put(a3,x,y,z,
OF.util.COIN_KINDS[1])
else
put=oI(x,y,z)
end
if put then pE=pE+1 end
end
end
end
return pE>0
end
hook_event(HOOK_UPDATE,modifiers.drop_update,{group="FREE",lend="of_modifiers.lua"})
end
do
local aQ={r=8,g=8,b=10}
local function e4()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil then return 0,0,0 end
local c=m.controller
if c==nil then return 0,0,0 end
local x,y,sK=c.stickX,c.stickY,c.stickMag
if type(x)~="number"or type(y)~="number"then return 0,0,0 end
if type(sK)~="number"then sK=math.sqrt(x*x+y*y)end
return OF.util.clamp(x/64.0,-1,1),OF.util.clamp(-y/64.0,-1,1),
OF.util.clamp(sK/64.0,0,1)
end
local e5=1.0/15.0
local kI=8.0/64.0
local ao=0.0
local N={x=0.1,y=0.2,dx=0.0045,dy=0.0065}
local bI=0
function modifiers.forget_blinders()
ao=0.0
N.x,N.y,N.dx,N.dy=0.1,0.2,0.0045,0.0065
bI=0
end
function modifiers.blinder_block(width,height)
local share=modifiers.setting("blinders","bounce",nil)
if share==nil or width==nil or height==nil then return nil end
local w=math.floor(width*share+0.5)
local h=math.floor(height*share+0.5)
return math.floor((width-w)*N.x),math.floor((height-h)*N.y),w,h
end
function modifiers.blinder_dark()
local every=modifiers.setting("blinders","every",nil)
local dark=modifiers.setting("blinders","dark",nil)
if every==nil or dark==nil then return false end
return(bI%every)>=every-dark
end
function modifiers.blinder_open()
return ao
end
function modifiers.blinders_frame()
if modifiers.setting("blinders","bounce",nil)~=nil then
N.x=N.x+N.dx
N.y=N.y+N.dy
if N.x<=0 or N.x>=1 then
N.dx=-N.dx
N.x=OF.util.clamp(N.x,0,1)
end
if N.y<=0 or N.y>=1 then
N.dy=-N.dy
N.y=OF.util.clamp(N.y,0,1)
end
end
if modifiers.setting("blinders","every",nil)~=nil then
bI=bI+1
else
bI=0
end
local opens=modifiers.setting("blinders","opens",nil)
if opens==nil then
ao=0.0
return
end
local _,_,vh=e4()
local want=(vh<=kI)and 1.0 or 0.0
if ao<want then
ao=math.min(want,ao+e5)
elseif ao>want then
ao=math.max(want,ao-e5)
end
end
function modifiers.blinder_gap(width,height)
local across=modifiers.setting("blinders","across",nil)
local down=modifiers.setting("blinders","down",nil)
if across==nil or down==nil then return nil end
if width==nil or height==nil or width<=0 or height<=0 then return nil end
local opens=modifiers.setting("blinders","opens",nil)
if opens~=nil then
across=across+(OF.util.clamp(opens,0,1)-across)*ao
down=down+(OF.util.clamp(opens,0,1)-down)*ao
end
local m6=math.floor(width*OF.util.clamp(across,0,1)+0.5)
local m7=math.floor(height*OF.util.clamp(down,0,1)+0.5)
local x=math.floor((width-m6)/2)
local y=math.floor((height-m7)/2)
local follows=modifiers.setting("blinders","follows",nil)
if follows~=nil then
local vO,vP=e4()
local sL=math.floor((width-m6)/2*OF.util.clamp(follows,0,1))
local sM=math.floor((height-m7)/2*OF.util.clamp(follows,0,1))
x=OF.util.clamp(x+math.floor(vO*sL+0.5),0,width-m6)
y=OF.util.clamp(y+math.floor(vP*sM+0.5),0,height-m7)
end
return x,y,m6,m7
end
local function hS()
if OF.util.menu_has_screen()then return end
local width=djui_hud_get_screen_width()
local height=djui_hud_get_screen_height()
local vi,by,vQ,vR=modifiers.blinder_block(width,height)
if vi~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
OF.util.rect(vi,by,vQ,vR,aQ.r,aQ.g,aQ.b,255)
return
end
if modifiers.blinder_dark()then
djui_hud_set_resolution(RESOLUTION_DJUI)
OF.util.rect(0,0,width,height,aQ.r,aQ.g,aQ.b,255)
return
end
local x,y,pF,kJ=modifiers.blinder_gap(width,height)
if x==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
if y>0 then
OF.util.rect(0,0,width,y,aQ.r,aQ.g,aQ.b,255)
end
if y+kJ<height then
OF.util.rect(0,y+kJ,width,height-(y+kJ),
aQ.r,aQ.g,aQ.b,255)
end
if x>0 then
OF.util.rect(0,y,x,kJ,aQ.r,aQ.g,aQ.b,255)
end
if x+pF<width then
OF.util.rect(x+pF,y,width-(x+pF),kJ,
aQ.r,aQ.g,aQ.b,255)
end
end
modifiers.render_blinders=hS
hook_event(HOOK_UPDATE,function()modifiers.blinders_frame()end,{group="FREE",lend="of_modifiers.lua"})
end
do
local dS=255
local fP=24680
local cI={}
function modifiers.forget_stings()
for key in pairs(cI)do cI[key]=nil end
return true
end
function modifiers.sting_worth(added)
if added==nil or added<=0 then return added end
local oJ=modifiers.setting("sting","wedges",nil)
if oJ~=nil then return math.floor(OF.util.clamp(oJ*4,0,dS))end
if modifiers.setting("sting","lottery",false)==true then
fP=(1103515245*fP+12345)%2147483648
local drawn=(math.floor(fP/65536)%8)+1
return math.floor(OF.util.clamp(drawn*4,0,dS))
end
local oK=modifiers.setting("sting","factor",nil)
if oK==nil then return added end
return math.floor(OF.util.clamp(added*oK+0.5,1,dS))
end
local function ij(m)
if m==nil or m.playerIndex~=0 then return end
cI[m.playerIndex]=m.hurtCounter or 0
end
function modifiers.sting_the_hit(m)
if m==nil or m.playerIndex~=0 then return false end
if modifiers.level("sting")<=0 then return false end
local from=cI[m.playerIndex]
if from==nil then return false end
local now=m.hurtCounter or 0
local added=now-from
if added<=0 then return false end
local worth=modifiers.sting_worth(added)
if worth==added then return false end
m.hurtCounter=math.floor(OF.util.clamp(from+worth,0,dS))
cI[m.playerIndex]=m.hurtCounter
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,ij,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_ON_INTERACT,function(m,o,fQ)
modifiers.sting_the_hit(m)
modifiers.tally_coin(m,o,fQ)
modifiers.coin_hit_tally(m,o,fQ)
end,{group="FREE",lend="of_modifiers.lua"})
end
local lu=78
function modifiers.press_hud()
if modifiers.level("budget")<=0 then return nil end
local m8=modifiers.presses(0)
local budget=modifiers.press_budget()
if budget==nil then
return tostring(m8),nil,255,255,255
end
local left=budget-m8
local r,g,b=255,255,255
if left<=0 then
r,g,b=255,110,110
elseif left<=2 then
r,g,b=255,200,90
end
return tostring(m8),OF.lang.fill("of @",tostring(budget)),r,g,b
end
local function ik()
local count,oM,r,g,b=modifiers.press_hud()
if count==nil then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local text=count
if oM~=nil then text=count.." "..oM end
djui_hud_set_font(FONT_NORMAL)
local scale=0.6
local width=djui_hud_measure_text(text)*scale
local x=(djui_hud_get_screen_width()-width)/2
local y=djui_hud_get_screen_height()-lu
OF.util.text(text,x,y,scale,r,g,b,255)
end
modifiers.COIN_HIT_FROM=310
modifiers.COIN_HIT_KICK=20
modifiers.COIN_HIT_BLINK=60
modifiers.COIN_HIT_STANDING=32
modifiers.COIN_HIT_RING=40
modifiers.COIN_HIT_LINE=100
do
local cR="coinhit"
local P=nil
local a2,aP=nil,nil
local aS=0
local dj={}
local fR=nil
local cq=0
local bJ={}
function modifiers.coin_hit_pieces(players)
return OF.util.clamp(math.floor(96/math.max(players or 1,1)),6,16)
end
function modifiers.coin_hit_split(kK,pieces)
local out={}
kK=math.floor(kK or 0)
pieces=math.min(math.floor(pieces or 0),kK)
if pieces<=0 then return out end
local each=math.floor(kK/pieces)
local over=kK-each*pieces
local most=OF.util.COIN_WORTH_MAX or 50
for k=1,pieces do
local worth=each+(k<=over and 1 or 0)
if worth>most then worth=most end
out[k]=worth
end
return out
end
function modifiers.coin_hit_floor(hT,m9)
hT=math.floor(hT or 0)
m9=math.floor(m9 or 0)
local line=modifiers.COIN_HIT_LINE
if gLevelValues~=nil and type(gLevelValues.coinsRequiredForCoinStar)=="number"then
line=gLevelValues.coinsRequiredForCoinStar
end
if hT>=line then return math.max(0,math.min(m9,hT-line))end
return math.max(0,math.min(m9,hT))
end
function modifiers.coin_hit_held()return P end
function modifiers.coin_hit_live()return OF.util.coin_live(dj)end
local function na(worth)
if worth>=5 then return E_MODEL_BLUE_COIN end
if worth>=2 then return E_MODEL_RED_COIN end
return E_MODEL_YELLOW_COIN
end
local function kL()
local me=gNetworkPlayers[0]
local n=0
for _,entry in ipairs(OF.util.connected_players())do
local vj=gNetworkPlayers[entry.localIndex]
if vj~=nil and me~=nil and vj.currLevelNum==me.currLevelNum then
n=n+1
end
end
return math.max(n,1)
end
function modifiers.coin_hit_spill(m,sN)
if m==nil or m.pos==nil or sN<=0 then return 0 end
local room=modifiers.COIN_HIT_STANDING-OF.util.coin_live(dj)
local pieces=math.min(modifiers.coin_hit_pieces(kL()),math.max(room,0))
local oN=modifiers.coin_hit_split(sN,pieces)
local put,kM=0,0
local qm=OF.util.claim_worth
local vk=gNetworkPlayers[0]
local mine=vk~=nil and vk.globalIndex or 0
for k,worth in ipairs(oN)do
local angle=(k/#oN)*6.28318
local kind={model=na(worth),worth=worth}
local coin=OF.slots.spawn_sync(id_bhvSingleCoinGetsSpawned,kind.model,
m.pos.x+math.cos(angle)*modifiers.COIN_HIT_RING,
m.pos.y+60,
m.pos.z+math.sin(angle)*modifiers.COIN_HIT_RING,
function(o)
if qm~=nil then qm(o,kind)end
o.oCoinUnk110=modifiers.COIN_HIT_KICK
o.oTimer=modifiers.COIN_HIT_FROM
o.globalPlayerIndex=mine
end)
if coin~=nil then
OF.util.keep_in(dj,coin)
put=put+1
kM=kM+worth
end
end
if put>0 and SOUND_GENERAL_COIN_SPURT_2~=nil and m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_COIN_SPURT_2,
m.marioObj.header.gfx.cameraToObject)
end
return put,kM
end
local e6=nil
local function e7(m)
m.hurtCounter=0
a2=0
if aP~=nil and(m.health or 0)<aP then
m.health=aP
end
end
function modifiers.coin_hit_take(m,pG)
if P==nil then return 0 end
local now=OF.util.optional("get_global_timer",0)or 0
if aS>0 then
if pG and e6==now
and modifiers.setting("coinhit","shield",false)==true then
e7(m)
end
return 0
end
local coins=math.floor(P)
if coins<=0 then
if pG and modifiers.setting("coinhit","life",false)==true then
m.hurtCounter=31
a2=31
return 0
end
return 0
end
P=0
e6=now
aS=modifiers.COIN_HIT_BLINK
m.invincTimer=math.max(m.invincTimer or 0,modifiers.COIN_HIT_BLINK)
local _,sO=modifiers.coin_hit_spill(m,coins)
local nb=modifiers.coin_hit_floor(m.numCoins,sO)
if nb>0 then
m.numCoins=m.numCoins-nb
cq=cq+nb
OF.util.publish_row(0,"ofCoinSpill",cq)
end
if pG and modifiers.setting("coinhit","shield",false)==true then
e7(m)
end
return coins
end
local bQ={}
local ak={}
local aL={}
local bi=nil
local gG=nil
modifiers.COIN_HIT_RECHECK=10
local function kN(vl)
local first=OF.util.optional("obj_get_first_with_behavior_id",nil,
id_bhvSingleCoinGetsSpawned)
if first==nil then
if next(aL)~=nil then aL={}end
return ak[vl]or 0
end
local live={}
local o=first
local qQ=COOP_OBJ_FLAG_NETWORK or 0
while o~=nil do
if o.oCoinUnk110==modifiers.COIN_HIT_KICK and(o.coopFlags or 0)&qQ~=0 then
local id=o.oSyncID or 0
if id~=0 then
live[id]=true
local by=o.globalPlayerIndex
if aL[id]==nil and type(by)=="number"then
aL[id]=true
ak[by]=(ak[by]or 0)+OF.util.coin_worth(o)
end
end
end
o=obj_get_next_with_same_behavior_id(o)
end
for id in pairs(aL)do
if not live[id]then aL[id]=nil end
end
return ak[vl]or 0
end
function modifiers.coin_hit_purse(m)
local me=gNetworkPlayers[0]
local now=OF.util.optional("get_global_timer",0)or 0
local area=me~=nil and(me.currLevelNum*64+me.currAreaIndex)or nil
if area~=gG then
gG=area
if next(ak)~=nil then ak={}end
end
for i=1,(MAX_PLAYERS or 16)-1 do
local lv=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]
if lv~=nil and lv.connected and row~=nil then
local raw=tonumber(row.ofCoinSpill)or 0
if raw==raw and raw>=0 and raw<1e9 then
local total=math.floor(raw)
local key=lv.globalIndex
local kO=bJ[key]
if kO==nil or total<kO then
bJ[key]=total
bQ[key]=nil
elseif total>kO then
if me==nil or lv.currLevelNum~=me.currLevelNum then
bJ[key]=total
ak[key]=nil
else
local at=bQ[key]
if at==nil or now-at>=modifiers.COIN_HIT_BLINK or now<at then
local rise=total-kO
if lv.currAreaIndex==me.currAreaIndex then
local fS=ak[key]or 0
if fS<rise and(bi==nil or now<bi
or now-bi>=modifiers.COIN_HIT_RECHECK)then
bi=now
fS=kN(key)
end
if fS<rise then rise=fS end
ak[key]=fS-rise
end
if rise>0 then
bJ[key]=kO+rise
bQ[key]=now
m.numCoins=m.numCoins
-modifiers.coin_hit_floor(m.numCoins,rise)
end
end
end
end
end
elseif lv~=nil and not lv.connected then
bJ[lv.globalIndex]=nil
bQ[lv.globalIndex]=nil
ak[lv.globalIndex]=nil
end
end
end
function modifiers.forget_coin_hit()
P=nil
a2,aP=nil,nil
aS=0
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,"coinhit",false)
return true
end
function modifiers.watch_coin_hit(m)
if m==nil or m.playerIndex~=0 then return end
modifiers.coin_hit_purse(m)
if modifiers.level(cR)<=0 then
if P~=nil then modifiers.forget_coin_hit()end
return
end
local uq=gNetworkPlayers[0]
local here=uq~=nil and(tostring(uq.currLevelNum)..":"
..tostring(uq.currActNum))or""
if P==nil or here~=fR then
P=0
fR=here
end
if aS>0 then aS=aS-1 end
local sP=tonumber(m.hurtCounter)or 0
local lY=a2
a2=sP
if lY~=nil and sP>lY then modifiers.coin_hit_take(m,true)end
aP=tonumber(m.health)or 0
end
function modifiers.coin_hit_tally(m,o,kP)
if m==nil or m.playerIndex~=0 or o==nil then return false end
if kP~=INTERACT_COIN or P==nil then return false end
P=P+OF.util.coin_worth(o)
return true
end
function modifiers.coin_hit_knocked(ur,kQ)
if kQ==nil or kQ.playerIndex~=0 or P==nil then return false end
return modifiers.coin_hit_take(kQ,false)>0
end
function modifiers.coin_hit_hud()
if P==nil then return nil end
if P<=0 and modifiers.setting("coinhit","life",false)==true then
return tostring(P),255,110,110
end
return tostring(P),255,235,130
end
function modifiers.coin_hit_note()
if modifiers.level(cR)<=0 then return nil end
return OF.lang.t("Your own count, from nothing in every level.")
end
function modifiers.render_coin_hit()
local count,r,g,b=modifiers.coin_hit_hud()
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,"coinhit",count~=nil)
if count==nil or OF.util.menu_has_screen()then return end
local beside=0
if OF.util.asks(OF.speedrun,"tally_width")then
beside=beside+OF.speedrun.tally_width()
end
if OF.util.asks(OF.split,"tally_width")then
beside=beside+OF.split.tally_width()
end
djui_hud_set_resolution(RESOLUTION_DJUI)
local ut=gTextures~=nil and gTextures.coin or nil
OF.util.corner_counter(ut,count,r,g,b,beside,1.0)
end
end
hook_event(HOOK_MARIO_UPDATE,function(m)modifiers.watch_coin_hit(m)end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_modifiers.lua"})
hook_event(HOOK_ON_PVP_ATTACK,function(pH,sQ)
modifiers.coin_hit_knocked(pH,sQ)
end,{group="FREE",lend="of_modifiers.lua"})
local function iV()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
end
hook_event(HOOK_ON_HUD_RENDER,function()
modifiers.render_taken()
iV()
modifiers.render_blinders()
iV()
ik()
modifiers.render_coin_hit()
end,{group="FREE",lend="of_modifiers.lua"})
local d8="vis_"
modifiers.VISION_SLOTS=16
local dl="|"
local function iW(sR)
local fT=OF.store.load(d8..sR,"")
if fT==nil or fT==""then return nil end
local at=string.find(fT,dl,1,true)
if at==nil then return nil end
local name=string.sub(fT,1,at-1)
local ep=string.sub(fT,at+1)
local colours=""
local second=string.find(ep,dl,1,true)
if second~=nil then ep,colours=string.sub(ep,1,second-1),string.sub(ep,second+1)end
if name==""or ep==""then return nil end
return{slot=sR,name=name,packed=ep,colours=colours}
end
function modifiers.worn_colours()
local tN={}
for _,nc in ipairs(modifiers.FREE_COLOURS)do
local level,mine=modifiers.in_force(nc.key,true)
local entry=modifiers.BY_KEY[nc.key]
local step=entry~=nil and entry.levels~=nil and entry.levels[level]or nil
if step~=nil and step.own~=nil then tN[nc.id]=modifiers.free_colour(nc.id,mine==true)end
end
return tN
end
function modifiers.wear_colours(text)
local vm=modifiers.colours_parse(text)
local lobby=OF.perms.can(modifiers.ROW_RANK)
local done={}
local refused=nil
local function note(ok,why)
if not ok and refused==nil then refused=why or"Not every colour could be worn."end
end
for _,dn in ipairs(modifiers.FREE_COLOURS)do
local c=vm[dn.id]
if c~=nil then
local stop=modifiers.own_stop(dn.key)
if lobby then
note(modifiers.set_room_colour(dn.id,c[1],c[2],c[3]))
if stop~=nil and not done[dn.key]and modifiers.room_stop(dn.key)~=stop then
note(modifiers.set_level(dn.key,stop))
end
else
note(modifiers.set_mine_colour(dn.id,c[1],c[2],c[3]))
if stop~=nil and not done[dn.key]and modifiers.seen_stop(dn.key)~=stop then
note(modifiers.set_mine_level(dn.key,stop))
end
end
done[dn.key]=true
end
end
if refused~=nil then return false,refused end
return true
end
function modifiers.saved_visions()
local list={}
for uu=1,modifiers.VISION_SLOTS do
local kept=iW(uu)
if kept~=nil then table.insert(list,kept)end
end
return list
end
function modifiers.forget_vision(uv)
OF.store.remove(d8..uv)
return true
end
function modifiers.keep_vision(name)
name=string.gsub(tostring(name or""),"%"..dl,"/")
name=string.match(name,"^%s*(.-)%s*$")
if name==""then
name=OF.lang.fill("Vision @",#modifiers.saved_visions()+1)
end
local free=nil
for pI=1,modifiers.VISION_SLOTS do
local kept=iW(pI)
if kept~=nil and kept.name==name then
free=pI
break
end
if kept==nil and free==nil then free=pI end
end
if free==nil then
return false,"All "..modifiers.VISION_SLOTS.." vision slots are full."
end
local dials,sS=modifiers.vision_in_force(true)
local colours=modifiers.colours_pack(modifiers.worn_colours())
local ok=OF.util.store(d8..free,
name..dl..modifiers.vision_pack(dials,sS)
..(colours~=""and(dl..colours)or""))
if not ok then return false,"That did not fit in the save file."end
return true,name
end
function modifiers.wear_saved(name)
local sT=string.lower(tostring(name or""))
for _,kept in ipairs(modifiers.saved_visions())do
if string.lower(kept.name)==sT then
local dials,oO=modifiers.vision_parse(kept.packed)
local tO,sU=true,nil
if kept.colours~=nil and kept.colours~=""then tO,sU=modifiers.wear_colours(kept.colours)end
local ok,why
if OF.perms.can("vision")then
ok,why=modifiers.publish_vision(dials,oO)
else
ok,why=fz(dials,oO)
end
if ok and not tO then return false,sU end
return ok,why
end
end
return false,"No vision of that name is saved."
end
local ax="vision"
local ap="costume_self"
local function gH(dial)
local up=dial.rest+dial.step
if up<=dial.to+0.0001 then return up end
return dial.rest-dial.step
end
function modifiers.build_visuals_page(panel)
local rows={}
if panel.page_reset_row~=nil then
table.insert(rows,panel.page_reset_row("vision",modifiers.reset_visuals_page))
end
local oP,bg=modifiers.vision()
local nd,kR=modifiers.vision_in_force()
local pJ=modifiers.look_from(modifiers.vision_in_force(true))
local kS=modifiers.vision_look()
if pJ==nil then
table.insert(rows,panel.label_row(
OF.lang.t("Nothing turned - you see it as the game drew it.")))
elseif modifiers.vision_mine_any()then
table.insert(rows,panel.label_row(OF.lang.fill(
"@ dial(s) away from rest on your screen, and the lobby has @.",
#pJ,kS==nil and 0 or#kS)))
else
table.insert(rows,panel.label_row(OF.lang.fill(
"@ dial(s) away from rest, and everybody sees them.",#pJ)))
end
if modifiers.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has the picture - every dial comes back after it.")))
end
if#modifiers.grouped("visuals")>0 then
table.insert(rows,panel.label_row(OF.lang.t(
"What the lobby wears this session - the right-hand box keeps you "
.."out of it, and the host or a round takes them off.")))
end
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("The look")),
"a whole look in one press, its reset, and the looks you kept"))
local fU,il={},nil
table.insert(fU,panel.with_help(panel.two_box({
boxes=false,
name=OF.lang.t("Reset the look"),
lobbyNeed=ax,
mineNeed=ap,
r=255,g=200,b=120,
onLobby=function()OF.util.report(modifiers.reset_look())end,
onMine=function()
OF.util.report(modifiers.reset_look_mine())
panel.mark_dirty()
end,
}),OF.lang.t("the screen, the light and the air - A the lobby's, Z your screen; the rows further down keep theirs")))
local im=0
for _,step in ipairs(modifiers.LOOKS)do
local name=step.name
local f6,iX=modifiers.preset_state(name)
local iY=panel.two_box({
lobbyOn=f6,
mineBox=panel.mine_shown(iX,f6),
name=OF.lang.t(name),
lobbyNeed=ax,
mineNeed=ap,
r=200,g=230,b=255,
onLobby=function()
OF.util.report(modifiers.toggle_preset(name))
panel.mark_dirty()
end,
onMine=function()
OF.util.report(modifiers.preset_mine_step(name,iX,f6))
panel.mark_dirty()
end,
})
if step.mods~=nil then
im=im+1
iY.wholeLook=im
end
if f6 and il==nil then il=OF.lang.t(name)end
table.insert(fU,panel.with_help(iY,OF.lang.t(step.blurb)))
end
table.insert(rows,panel.with_help(panel.with_right(panel.pop_row(OF.lang.t("Look..."),fU),
il or OF.lang.t("none")),
OF.lang.t("a whole look in one press, or its reset - every row below is still yours afterwards")))
local kept=modifiers.saved_visions()
table.insert(rows,panel.with_help(
panel.sub_header_row(OF.lang.fill("Kept by you (@)",#kept)),
"looks you have saved on this machine, and nobody else has them"))
table.insert(rows,panel.with_help(panel.gated_row(ap,
OF.lang.t("+ Keep this one"),120,255,120,function()
local ok,what=modifiers.keep_vision(nil)
if ok then
OF.notify.show("Kept @","good",4,tostring(what))
else
OF.util.report(ok,what)
end
end),
OF.lang.t("keeps the picture on your screen, on this machine only")))
for _,entry in ipairs(kept)do
local uw,name=entry.slot,entry.name
local built=panel.gated_row(ap,name,
200,230,255,function()
OF.util.report(modifiers.wear_saved(name))
end)
if built~=nil and built.action~=nil then
built.altAction=function()
if OF.util.report(modifiers.forget_vision(uw))then
OF.notify.show("Forgot @","info",4,name)
end
end
end
table.insert(rows,panel.with_help(built,
panel.may(ax)
and OF.lang.t("press to wear it on the lobby's dials, the left "
.."strip to forget it")
or OF.lang.t("press to wear it on your screen, the left strip "
.."to forget it")))
end
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("The screen")),
"the picture itself, turned one property at a time, and a picture over it"))
for index,dial in ipairs(modifiers.VISION_DIALS)do
local steps=math.floor((dial.to-dial.from)/dial.step+0.5)
local gI=oP[index]or dial.rest
local iZ=modifiers.held("vision",index,gI)
local fV=iZ or gI
local cg=math.abs(fV-dial.rest)>0.001
local bV=modifiers.vision_mine_state(index)
local dT=modifiers.vision_mine_value(index)
local tq=nd[index]or dial.rest
local lZ=math.abs(tq-dial.rest)>0.001
local r,g,b=255,255,255
if lZ then
r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
end
local built=panel.with_help(panel.two_box({
lobbyOn=cg,
mineBox=panel.mine_shown(bV,cg),
name=OF.lang.t(dial.name),
lobbyNeed=ax,
mineNeed=ap,
r=r,g=g,b=b,
onLobby=function()
if dial.ring then
OF.util.report(modifiers.open_hue_ring(index,true))
return
end
OF.util.report(modifiers.set_dial(index,
cg and dial.rest or gH(dial)))
end,
onMine=function()
if dial.ring then
OF.util.report(modifiers.open_hue_ring(index,false))
panel.mark_dirty()
return
end
local want=panel.next_mine(bV,cg)
local value=nil
if want==false then value=dial.rest
elseif want==true then value=gH(dial)end
OF.util.report(modifiers.set_dial_mine(index,value))
panel.mark_dirty()
end,
}),OF.lang.t(dial.blurb))
local function sV(value)
if dial.ring then return OF.lang.fill("@ degrees",math.floor(value*360+0.5)%360)end
return string.format("%.2f",value)
end
local pK=cg and sV(fV)or nil
local g7=nil
if bV==false then g7=OF.lang.t("normal")
elseif bV~=nil and dT~=nil then
g7=sV(dT)
end
local column,qR=panel.two_box_column(pK,g7,bV~=nil)
built=panel.level_right(built,lZ or column~=nil,column)
built.rightMine=qR
local function nf(value)
return math.floor((value-dial.from)/dial.step+0.5)
end
local kT=nil
if bV==false then kT=nf(dial.rest)
elseif bV~=nil and dT~=nil then kT=nf(dT)end
if not dial.ring then built=panel.two_slider(built,{
steps=steps,room=nf(fV),mine=kT,
mayRoom=panel.may(ax),mayMine=panel.may(ap),
setRoom=function(wanted)
OF.util.report(modifiers.set_dial(index,dial.from+wanted*dial.step))
end,
setMine=function(wanted)
OF.util.report(modifiers.set_dial_mine(index,dial.from+wanted*dial.step))
end,
clearMine=function()
OF.util.report(modifiers.set_dial_mine(index,nil))
panel.mark_dirty()
end,
})end
table.insert(rows,panel.pending_row(built,iZ))
end
local d9=modifiers.held("vision","dither",bg)
if d9~=nil then bg=d9 end
local gJ=modifiers.vision_mine_state("dither")
local kU,kV,kW=255,255,255
if kR then
kU,kV,kW=
OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
end
table.insert(rows,panel.pending_row(panel.with_help(panel.two_box({
lobbyOn=bg,
mineBox=panel.mine_shown(gJ,bg),
name=OF.lang.t("Dithering"),
lobbyNeed=ax,
mineNeed=ap,
r=kU,g=kV,b=kW,
onLobby=function()
OF.util.report(modifiers.set_dither(not bg))
end,
onMine=function()
OF.util.report(modifiers.set_dither_mine(
panel.next_mine(gJ,bg)))
panel.mark_dirty()
end,
}),OF.lang.t("stipples the picture instead of shading it")),d9))
local fW=modifiers.BY_KEY~=nil and modifiers.BY_KEY["overlay"]or nil
if fW~=nil then table.insert(rows,modifiers.two_box_row(panel,fW))end
local e8=modifiers.BY_KEY~=nil and modifiers.BY_KEY["overlaystrength"]or nil
if e8~=nil then table.insert(rows,modifiers.two_box_row(panel,e8))end
for _,r in ipairs(modifiers.build_rows(panel,"visuals"))do
table.insert(rows,r)
end
if OF.util.asks(OF.rules,"rows_for")then
for _,r in ipairs(OF.rules.rows_for(panel,"vision",true))do
table.insert(rows,r)
end
end
local colours,io,kept={},nil,{}
for i,r in ipairs(rows)do
if r.freeColour~=nil then
colours[#colours+1]=r
if io==nil then io=i end
end
end
if#colours>1 and type(panel.pop_row)=="function"then
for i,r in ipairs(rows)do
if i==io then
kept[#kept+1]=panel.with_help(panel.pop_row(OF.lang.t("Colours..."),colours),
OF.lang.t("the light's, the shadow's, the darkness's, the fog's and the sky's colour, each on a colour wheel"))
end
if r.freeColour==nil then kept[#kept+1]=r end
end
rows=kept
end
table.insert(rows,panel.back_row("fun"))
return rows
end
function modifiers.change_line(key,level)
local entry=modifiers.BY_KEY[key]
if entry==nil then return nil end
local name=OF.lang.t(entry.name)
level=math.floor(tonumber(level)or 0)
if level<=0 then return OF.lang.fill("@ off",name)end
local step=modifiers.step_name(key,modifiers.pack({[key]=level}))
if step==nil then return OF.lang.fill("@ on",name)end
return OF.lang.fill("@: @",name,OF.lang.t(step))
end
function modifiers.changed_line(before,after)
local was,now=modifiers.parse(before),modifiers.parse(after)
local moved,only=0,nil
local keys={}
for key in pairs(was)do keys[key]=true end
for key in pairs(now)do keys[key]=true end
for key in pairs(keys)do
if(was[key]or 0)~=(now[key]or 0)then
moved=moved+1
only=key
end
end
if moved==0 then return nil end
if moved==1 then return modifiers.change_line(only,now[only]or 0)end
return OF.lang.fill("@ modifiers changed",tostring(moved))
end
function modifiers.stop_name_at(key,level)
local entry=modifiers.BY_KEY[key]
if entry==nil then return nil end
if type(level)~="number"or level<=0 then return nil end
local step=(entry.levels or{})[level]
return step~=nil and step.name or nil
end
function modifiers.slider_holes(entry)
local jw=nil
for index,step in ipairs(entry~=nil and entry.levels or{})do
if step.retired~=nil or step.name==nil or step.hidden==true then
jw=jw or{}
jw[index]=true
end
end
return jw
end
function modifiers.walkable(entry,level)
if type(level)~="number"or level<=0 then return true end
local step=entry~=nil and entry.levels~=nil and entry.levels[level]or nil
if step==nil then return entry~=nil and entry.levels==nil end
return step.name~=nil and step.retired==nil and step.hidden~=true
end
function modifiers.slider_pos(entry,level)
local rest=entry~=nil and tonumber(entry.rest)or 0
level=math.floor(tonumber(level)or 0)
if entry~=nil and entry.order~=nil and rest<=0 then
if level<=0 then return 0 end
for pos,at in ipairs(entry.order)do if at==level then return pos end end
return level
end
if rest<=0 then return level end
if level<=0 then return rest end
if level<=rest then return level-1 end
return level
end
function modifiers.slider_level(entry,pos)
local rest=entry~=nil and tonumber(entry.rest)or 0
pos=math.floor(tonumber(pos)or 0)
if entry~=nil and entry.order~=nil and rest<=0 then
if pos<=0 then return 0 end
return entry.order[pos]or pos
end
if rest<=0 then return pos end
if pos==rest then return 0 end
if pos<rest then return pos+1 end
return pos
end
function modifiers.slider_holes_at(entry)
local ng=modifiers.slider_holes(entry)
if ng==nil or entry==nil or((tonumber(entry.rest)or 0)<=0 and entry.order==nil)then return ng end
local moved={}
for index in pairs(ng)do moved[modifiers.slider_pos(entry,index)]=true end
return moved
end
function modifiers.two_box_row(panel,entry)
local key=entry.key
if OF.perms.locked("o."..tostring(key))and(modifiers.active()[key]or 0)<=0
and(modifiers.in_force(key)or 0)<=0 and type(panel.locked_row)=="function"then
return panel.locked_row(OF.lang.t(entry.name),"o."..tostring(key))
end
local steps=modifiers.step_count(entry)
local qn=modifiers.slider_holes_at(entry)
local function hU(level)return modifiers.slider_pos(entry,level)end
local function g8(pos)return modifiers.slider_level(entry,pos)end
local oQ=(tonumber(entry.rest)or 0)>0 and hU(0)or nil
local gK=modifiers.active()[key]or 0
local fX=modifiers.held("mod",key,gK)
local aI=fX or gK
local room=aI>0
local level,tr=modifiers.in_force(key)
local on=level>0
local r,g,b=255,255,255
if on then
r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
end
local title=OF.lang.t(entry.name)
local function hV(from)
if steps<=1 then return from>0 and 0 or 1 end
if from<=0 and entry.first~=nil then return entry.first end
local next=from
for _=1,steps+1 do
next=next+1
if next>steps then next=0 end
if modifiers.walkable(entry,next)then break end
end
return next
end
if not modifiers.can_be_mine(key)then
local built=panel.with_help(
panel.gated_row(modifiers.ROW_RANK,panel.tick(room,title),
r,g,b,function()modifiers.toggle(key)end),
OF.lang.t(modifiers.LOBBY_ONLY[key]))
local stop=room and modifiers.stop_name_at(key,aI)or nil
if stop~=nil then stop=OF.util.say_buttons(OF.lang.t(stop),true)end
built=panel.level_right(built,room,stop)
if steps>1 then
built=panel.with_slider(built,hU(aI),steps,function(wanted)
OF.util.report(modifiers.set_level(key,g8(wanted)))
end,qn)
if built~=nil and built.slider~=nil then built.slider.rest=oQ end
end
built.catalogue="modifier"
return panel.pending_row(built,fX)
end
local mine=modifiers.mine_state(key)
local help=OF.util.say_buttons(entry.blurb~=nil and OF.lang.t(entry.blurb)or nil,true)
if modifiers.suspended(key)then
help=OF.lang.t("put away until the round ends - your setting is kept")
end
local built=panel.with_help(panel.two_box({
lobbyOn=room,
mineBox=panel.mine_shown(mine,room),
name=title,
lobbyNeed=modifiers.ROW_RANK,
mineNeed="modifier_self",
r=r,g=g,b=b,
onLobby=function()
OF.util.report(modifiers.set_level(key,hV(aI)))
end,
onMine=function()
local want=panel.next_mine_level(mine,
modifiers.mine_level(key),steps,aI)
if(mine==nil or mine==false)and want~=nil and want>0 and entry.first~=nil then
want=entry.first
end
for _=1,steps+1 do
if want==nil or modifiers.walkable(entry,want)then break end
want=panel.next_mine_level(true,want,steps,aI)
end
if want==nil then
OF.util.report(modifiers.set_mine(key,nil))
return
end
OF.util.report(modifiers.set_mine_level(key,want))
end,
}),help)
local stop=nil
if steps>1 and on then
stop=modifiers.stop_name_at(key,level)
if stop~=nil then stop=OF.util.say_buttons(OF.lang.t(stop),true)end
end
local column=panel.two_box_level(stop,tr)
if mine==false then
column=panel.two_box_level(OF.lang.t("off"),true)
end
local l_=nil
if steps>1 then
local eV=room and modifiers.stop_name_at(key,aI)or nil
if eV~=nil then eV=OF.util.say_buttons(OF.lang.t(eV),true)end
local cr=nil
if mine==false then cr=OF.lang.t("off")
elseif mine==true then
cr=modifiers.stop_name_at(key,modifiers.mine_level(key))
if cr~=nil then cr=OF.util.say_buttons(OF.lang.t(cr),true)end
end
column,l_=panel.two_box_column(eV,cr,mine~=nil)
end
built=panel.level_right(built,on or column~=nil,column)
built.rightMine=l_
if steps>1 then
local hW=nil
if mine==false then hW=0
elseif mine==true then hW=modifiers.mine_level(key)end
local function l0(hX)
if hX==nil then return OF.lang.t("follow lobby")end
if hX<=0 then return OF.lang.t("off")end
local sW=modifiers.stop_name_at(key,hX)
return sW~=nil and OF.util.say_buttons(OF.lang.t(sW),true)or tostring(hX)
end
built=panel.two_slider(built,{
steps=steps,room=hU(aI),
mine=hW~=nil and hU(hW)or nil,holes=qn,
rest=oQ,
mayRoom=panel.may(modifiers.ROW_RANK),mayMine=panel.may("modifier_self"),
setRoom=function(wanted)OF.util.report(modifiers.set_level(key,g8(wanted)))end,
setMine=function(wanted)OF.util.report(modifiers.set_mine_level(key,g8(wanted)))end,
clearMine=function()OF.util.report(modifiers.set_mine(key,nil))end,
roomNext=l0(hV(aI)),
mineNext=l0(panel.next_mine_level(mine,
modifiers.mine_level(key),steps,aI)),
})
end
built.catalogue="modifier"
return panel.pending_row(built,fX)
end
function modifiers.demon_row(panel)
local entry=modifiers.BY_KEY["demon"]
if entry==nil then return nil end
return modifiers.two_box_row(panel,entry)
end
function modifiers.build_demon_page(panel)
local rows={}
table.insert(rows,panel.label_row(OF.lang.t(
"A 1-UP comes after everybody in the lobby, and it does not stop.")))
local switch=modifiers.demon_row(panel)
if switch~=nil then table.insert(rows,switch)end
table.insert(rows,panel.with_help(panel.gated_confirm_row(modifiers.ROW_RANK,
"demonreset",OF.lang.t("Reset the Green Demon"),200,200,200,
function()OF.util.report(modifiers.reset_demon_opts())end),
OF.lang.t("every row of how it hunts, back to its first stop")))
if modifiers.round_holds()and not noRoundLine then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - the settings come back after it.")))
end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("How it hunts")),
OF.lang.t("where it goes, what a catch costs and how it arrives")))
for _,row in ipairs(modifiers.DEMON_OPTS)do
local key=row.key
local step=modifiers.demon_opt(key)
local order=row.order
local pos=step
if order~=nil then
for i,at in ipairs(order)do if at==step then pos=i end end
end
local function l1(p)return order~=nil and order[p]or p end
local built=panel.gated_row(modifiers.ROW_RANK,OF.lang.t(row.name),
255,255,255,function()
OF.util.report(modifiers.set_demon_opt(key,l1(pos%#row.steps+1)))
end)
built=panel.with_right(built,OF.lang.t(row.steps[step]))
if panel.may(modifiers.ROW_RANK)then
built=panel.with_slider(built,pos-1,#row.steps-1,function(wanted)
OF.util.report(modifiers.set_demon_opt(key,l1(wanted+1)))
end)
else
built=panel.with_slider(built,pos-1,#row.steps-1,nil)
end
table.insert(rows,panel.with_help(built,OF.lang.t(row.help)))
end
table.insert(rows,panel.back_row())
return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(modifiers.DEMON_OPTS_ACTION,modifiers.ROW_RANK,
function(i_,x,_,z)
if not OF.util.is_host()then return false,"Only the host."end
if tostring(z)=="reset"then return modifiers.reset_demon_opts(i_)end
return modifiers.set_demon_opt(tostring(z),tonumber(x),i_)
end)
end
end,{group="FREE",lend="of_modifiers.lua"})
function modifiers.build_rows(panel,home,sX,late)
local rows={}
local groups=modifiers.grouped(home)
if#groups==0 then return rows end
if modifiers.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - the settings come back after it.")))
end
for _,group in ipairs(groups)do
if(group.late==true)==(late==true)then
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t(group.name)),
group.help~=nil and OF.lang.t(group.help)or nil))
if group.says~=nil then
table.insert(rows,panel.label_row(OF.lang.t(group.says)))
end
if not OF.perms.can(modifiers.ROW_RANK)then
table.insert(rows,panel.label_row(OF.lang.fill(
"Modifiers ask @ wherever they are drawn.",
OF.lang.t(OF.perms.tier_name(
OF.perms.required(modifiers.ROW_RANK))))))
end
if group.head=="volume"and OF.util.asks(OF.music,"volume_row")then
table.insert(rows,OF.music.volume_row(panel))
end
for _,entry in ipairs(group.entries)do
table.insert(rows,modifiers.two_box_row(panel,entry))
if modifiers.FREE_ROWS[entry.key]~=nil then
for _,r in ipairs(modifiers.free_colour_rows(panel,entry))do table.insert(rows,r)end
end
local note=entry.note~=nil and entry.note()or nil
if type(note)=="string"and note~=""then
table.insert(rows,panel.label_row("   "..note))
end
end
if group.tail=="rules"and OF.util.asks(OF.rules,"rows_for")then
for _,row in ipairs(OF.rules.rows_for(panel,group.tailHome or home,true))do
table.insert(rows,row)
end
end
if group.tail=="terrain"then
for _,row in ipairs(modifiers.terrain_rows(panel))do
table.insert(rows,row)
end
end
if group.tail=="studio"then
for _,row in ipairs(modifiers.studio_reset_rows(panel,group))do
table.insert(rows,row)
end
end
if group.tail=="texedit"and OF.util.asks(OF.texeditui,"door_rows")then
for _,r in ipairs(OF.texeditui.door_rows(panel))do table.insert(rows,r)end
end
if group.tail=="lightshow"and OF.util.asks(OF.theme,"show_rows")then
for _,row in ipairs(OF.theme.show_rows(panel))do
table.insert(rows,row)
end
end
end
end
return rows
end
