local am=OF.bind("get_skybox",-1)
OF=OF or{}
OF.skydome=OF.skydome or{}
local G=OF.skydome
G.KEYS={false,false,false,"abendgold",false,false,
"pastell",false,"tiefsee","galaxie",false,"gotik",
"mondnacht"}
G.handle,G.key,G.look,G.tint=nil,nil,nil,nil
G.COLS={galaxie=20,mondhimmel=20,abendgold=20,pastell=20,mondnacht=20}
G.EL_LOW=-34
G.SECTOR_COLS=2
G.MARGIN=12
G.gates,G.open=nil,nil
G.cullStats={drawn=0,sectors=0}
G.models={}
G.placed=0
G.coverBackground=true
G.culling=true
function G.model_of(key)
if G.models[key]==nil and type(smlua_model_util_get_id)=="function"then
G.models[key]=smlua_model_util_get_id("of_sky_"..key.."_geo")
end
return G.models[key]
end
function G.venue_dome()
local v=OF.venues
if v~=nil and(v.domeModel~=nil
or(v.built~=nil and OF.util.asks(v,"dome_of")and v.dome_of(v.built)~=nil))then
return true
end
local w=OF.warden
return w~=nil and OF.util.asks(w,"here")and w.here()==true
end
function G.venue_sky()
local v=OF.venues
local key=v~=nil and v.built or nil
local bh=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if key~=nil and v.builtLevel~=nil and bh~=nil and bh.currLevelNum~=v.builtLevel then return nil,0 end
local layout=key~=nil and v.LAYOUTS~=nil and v.LAYOUTS[key]or nil
local ao=layout~=nil and layout.look or nil
if type(ao)~="table"or type(ao.sky_dome)~="string"then return nil,0 end
return ao.sky_dome,tonumber(ao.sky_turn)or 0
end
G.ROLL_MIN,G.ROLL_KEEP,G.ROLL_HOLD=0x200,30,20
G.ROLL_SKY={}
for name,key in pairs({BACKGROUND_FLAMING_SKY="abendgold",BACKGROUND_UNDERWATER_CITY="tiefsee",
BACKGROUND_HAUNTED="gotik",BACKGROUND_PURPLE_SKY="galaxie"})do
if type(_G[name])=="number"then G.ROLL_SKY[_G[name]]=key end
end
G.ROLL_DEFAULT=nil
G.rolledAt=nil
function G.roll_owned()
local bt=OF.gravcam
return bt~=nil and bt.owned==true
end
function G.roll_sky()
if not G.roll_owned()then
G.rolledAt,G.rollFor=nil,0
return nil
end
local modes=OF.gamemodes
local bo=OF.groups
local here=bo==nil or type(bo.round_here)~="function"or bo.round_here(true)
if here and modes~=nil and type(modes.state)=="function"and modes.state()~=modes.OFF then
local a1=modes.state()==modes.ACTIVE and modes.current~=nil and modes.current()or nil
local aY=OF.util.asks(OF.shooter,"death_share")and OF.shooter.death_share()>0
if a1==nil or a1.key=="skyaces"or aY then
G.rolledAt=nil
return nil
end
end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()then
G.rolledAt=nil
return nil
end
local L=gLakituState
local r=L~=nil and tonumber(L.roll)or 0
r=r%65536
if r>32767 then r=r-65536 end
local now=get_global_timer~=nil and get_global_timer()or 0
if math.abs(r)>=G.ROLL_MIN then
G.rollFor=(G.rollFor or 0)+1
else
G.rollFor=0
end
if G.rollFor>G.ROLL_HOLD then G.rolledAt=now end
if G.rolledAt==nil or now-G.rolledAt>G.ROLL_KEEP or now<G.rolledAt then return nil end
local bi=OF.util.optional("get_skybox",-1)or-1
if bi<0 then return nil end
return G.ROLL_SKY[bi]
end
function G.studio_sky()
local aR=rawget(_G,"OldfartStudioHub")
if type(aR)~="table"or type(aR.skies)~="table"then return false end
for _,on in pairs(aR.skies)do
if on then return true end
end
return false
end
function G.player_sky()
local mods=OF.modifiers
if mods==nil or not OF.util.asks(mods,"level")then return nil end
local custom=OF.util.asks(mods,"custom_sky")and mods.custom_sky()or nil
if custom==nil and mods.level("night")<=0 then return nil end
if custom~=nil and G.handle~=nil and G.key==custom then return"dome"end
return"player"
end
function G.round_sky()
local aQ=OF.gamemodes
if aQ==nil or type(aQ.current)~="function"or type(aQ.state)~="function"then return nil,0 end
local s=aQ.state()
if s~=aQ.COUNTDOWN and s~=aQ.ACTIVE and s~=aQ.MOMENT and s~=aQ.RESULTS then return nil,0 end
if OF.groups~=nil and type(OF.groups.mine)=="function"and OF.groups.mine()==OF.groups.FREE
and type(OF.groups.has_list)=="function"and OF.groups.has_list(OF.groups.MODE)then
return nil,0
end
local OG=OF.groups
if OG~=nil and type(OG.mine)=="function"and OG.PRACTICE~=nil then
local g=OG.mine()
local mg=OG.MODE
local a2=aQ.current()
if a2~=nil and type(aQ.contract_value)=="function"and aQ.contract_value(a2,"group")=="RUN"then
mg=OG.RUN
end
if g==OG.PRACTICE or(g~=OG.FREE and g~=mg)then return nil,0 end
end
local mode=aQ.current()
if mode==nil or type(mode.sky_dome)~="function"then return nil,0 end
local ok,key=pcall(mode.sky_dome)
if not ok or type(key)~="string"then return nil,0 end
return key,0
end
function G.want()
local mods=OF.modifiers
if mods==nil or not OF.util.asks(mods,"level")then return nil end
local key,turn=OF.util.asks(OF.modifiers,"custom_sky")and OF.modifiers.custom_sky()or nil,0
if key==nil then
if mods.level("night")>0 then return nil end
if G.studio_sky()then return nil end
key,turn=G.round_sky()
if key==nil then key,turn=G.venue_sky()end
if key==nil then key,turn=G.roll_sky(),0 end
if key==nil then return nil end
end
if(am()or-1)<0 then return nil end
if G.venue_dome()then return nil end
return key,turn
end
function G.obj()
return OF.util.handle_obj(G.handle)
end
if type(hook_behavior)=="function"then
G.BHV=hook_behavior(nil,OBJ_LIST_DEFAULT,false,function(o)
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=32000
o.hookRender=1
o.header.gfx.skipInViewCheck=true
end,function(o)
if G.obj()~=o then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local c=gLakituState.pos
o.oPosX,o.oPosY,o.oPosZ=c.x,c.y,c.z
end,"of custom sky dome")
end
function G.paint(r,g,b)
if G.look==nil or type(gfx_set_command)~="function"then return false end
r,g,b=r or 255,g or 255,b or 255
local t=G.tint
if t~=nil and t[1]==r and t[2]==g and t[3]==b then return false end
G.tint={r,g,b}
gfx_set_command(G.look,"gsDPSetPrimColor(%i, %i, %i, %i, %i, %i)",0,0,r,g,b,255)
return true
end
function G.place(key,turn)
G.take()
local model=G.model_of(key)
if model==nil or G.BHV==nil then return false end
local c=gLakituState.pos
local yaw=math.floor((tonumber(turn)or 0)/360*65536+0.5)&0xFFFF
local o=OF.slots.spawn_non_sync(G.BHV,model,c.x,c.y,c.z,function(a3)
a3.oFaceAngleYaw=yaw
a3.oMoveAngleYaw=yaw
end)
if o==nil then return false end
G.handle=OF.util.handle(o,G.BHV)
G.key,G.turn=key,turn or 0
G.placed=G.placed+1
local list=OF.util.optional("gfx_get_from_name",nil,"of_sky_"..key.."_look_0")
G.look=list~=nil and(OF.util.optional("gfx_get_command",nil,list,0)or list)or nil
G.tint=nil
G.gates_of(key)
if G.coverBackground~=false and G.level_is_vanilla()then G.hide_background(true)end
return true
end
function G.gates_of(key)
G.gates,G.open=nil,nil
local ad=G.COLS[key]or 18
local n=math.max(1,ad//G.SECTOR_COLS)
local gates={}
for i=0,n-1 do
local gate=OF.util.optional("gfx_get_from_name",nil,"of_sky_"..key.."_gate_"..i)
local a4=OF.util.optional("gfx_get_from_name",nil,"of_sky_"..key.."_sec_"..i)
if gate==nil or a4==nil then return nil end
local cmd=OF.util.optional("gfx_get_command",nil,gate,0)or gate
local first=i*ad//n
local a7=(i+1)*ad//n
gates[#gates+1]={cmd=cmd,sec=a4,a0=first*360/ad,a1=a7*360/ad,
whole=G.WHOLE[key]==true}
end
G.gates,G.open=gates,{}
for i=1,#gates do G.open[i]=true end
return gates
end
function G.cone()
local aI=tonumber(OF.util.optional("get_current_fov",45))or 45
if aI<=0 or aI>170 then aI=45 end
local w=tonumber(OF.util.optional("djui_hud_get_screen_width",320))or 320
local h=tonumber(OF.util.optional("djui_hud_get_screen_height",240))or 240
local aspect=h>0 and w/h or 4/3
local tv=math.tan(math.rad(aI/2))
local th=tv*aspect
return math.deg(math.atan(math.sqrt(tv*tv+th*th)))+G.MARGIN
end
local aC={G.EL_LOW,-15,0,15,30,45,60,75,90}
local av={-90,-75,-60,-45,-30,-15,0,15,30,45,60,75,90}
G.WHOLE={mondhimmel=true,abendgold=true,pastell=true,mondnacht=true}
G.MAP_ONLY={"mondhimmel",
"sturmgrau"}
local function al(g,aw)
local ae=g.dirs or{}
local n=0
for k=1,3 do
local a=(k==1 and g.a0)or(k==2 and(g.a0+g.a1)/2)or g.a1
local bj=math.rad(a+aw)
local sa,ca=math.sin(bj),math.cos(bj)
local a5=g.whole and av or aC
for i=1,#a5 do
local e=math.rad(a5[i])
local ce=math.cos(e)
ae[n+1],ae[n+2],ae[n+3]=ce*sa,math.sin(e),ce*ca
n=n+3
end
end
g.dirs,g.dirsYaw=ae,aw
return ae
end
function G.sector_seen(g,ax,v,half)
local aM=math.cos(math.rad(math.min(half,179)))
local X=g.dirs
if X==nil or g.dirsYaw~=ax then X=al(g,ax)end
local bp,vy,bq=v.x,v.y,v.z
for i=1,#X,3 do
if X[i]*bp+X[i+1]*vy+X[i+2]*bq>=aM then return true end
end
return false
end
local aN={x=0,y=0,z=1}
function G.cull(o)
local gates=G.gates
if gates==nil or type(gfx_set_command)~="function"then return nil end
local L=gLakituState
local dx,dy,dz=L.focus.x-L.pos.x,L.focus.y-L.pos.y,L.focus.z-L.pos.z
local ay=math.sqrt(dx*dx+dy*dy+dz*dz)
local drawn=0
local aS=(tonumber(o.oFaceAngleYaw)or 0)*360/65536
local half=G.cone()
local v=aN
if ay>1 then v.x,v.y,v.z=dx/ay,dy/ay,dz/ay end
for i,g in ipairs(gates)do
local want=true
if ay>1 then want=G.sector_seen(g,aS,v,half)end
if want~=G.open[i]then
G.open[i]=want
if want then gfx_set_command(g.cmd,"gsSPDisplayList(%g)",g.sec)
else gfx_set_command(g.cmd,"gsSPEndDisplayList()")end
end
if want then drawn=drawn+1 end
end
G.cullStats.drawn,G.cullStats.sectors=drawn,#gates
return drawn
end
function G.open_all()
if G.gates==nil or type(gfx_set_command)~="function"then return end
for i,g in ipairs(G.gates)do
if G.open[i]==false then gfx_set_command(g.cmd,"gsSPDisplayList(%g)",g.sec)end
G.open[i]=true
end
end
local T=(GRAPH_NODE_TYPE_BACKGROUND or 0x12C)
local N=GRAPH_RENDER_ACTIVE or 1
G.bg=nil
function G.same(a,b)
if a==b then return true end
local ok,same=pcall(function()return a._pointer~=nil and a._pointer==b._pointer end)
return ok and same==true
end
function G.background_node()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local root=m~=nil and m.area~=nil and m.area.root or nil
local top=root~=nil and root.node or nil
local aD=0
local function walk(aE,aJ)
if aE==nil or aJ>12 then return nil end
local first,ag=aE,aE
repeat
aD=aD+1
if aD>400 then return nil end
if ag.type==T then return ag end
local found=walk(ag.children,aJ+1)
if found~=nil then return found end
ag=ag.next
until ag==nil or G.same(ag,first)
return nil
end
return top~=nil and walk(top.children,0)or nil
end
function G.level_is_vanilla()
local bk=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bk==nil then return false end
return OF.util.optional("level_is_vanilla_level",false,bk.currLevelNum)==true
end
function G.hide_background(on)
if on then
if G.bg~=nil then return true end
local aa=G.background_node()
if aa==nil or aa.children~=nil then return false end
G.bg={node=aa,flags=aa.flags|N}
aa.flags=aa.flags&~N
return true
end
local bg=G.bg
G.bg=nil
if bg~=nil then pcall(function()bg.node.flags=bg.flags end)end
return false
end
function G.take()
OF.util.handle_drop(G.handle)
G.paint(255,255,255)
G.open_all()
G.hide_background(false)
G.handle,G.key,G.turn,G.look,G.tint=nil,nil,nil,nil,nil
G.gates,G.open=nil,nil
end
function G.update()
local want,turn=G.want()
if want==nil then
if G.handle~=nil or G.key~=nil then G.take()end
return
end
if want~=G.key or turn~=G.turn or G.obj()==nil then G.place(want,turn)end
end
G.refresh=G.update
local J=GRAPH_RENDER_INVISIBLE or 16
function G.render(o)
if G.handle==nil or o~=G.handle.obj then return end
if o.oBehParams~=G.handle.token then return end
local ah=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local want=G.want()
local flags=ah~=nil and tonumber(ah.flags)or 0
if ah==nil then
if want~=G.key then return end
elseif want~=G.key then
if(flags&J)==0 then ah.flags=flags|J end
G.gated=(G.gated or 0)+1
return
elseif(flags&J)~=0 then
ah.flags=flags&~J
end
local c=gLakituState.pos
local p=o.header.gfx.pos
p.x,p.y,p.z=c.x,c.y,c.z
if type(get_skybox_color)=="function"then
G.paint(get_skybox_color(0),get_skybox_color(1),get_skybox_color(2))
end
if G.culling~=false then G.cull(o)end
end
hook_event(HOOK_UPDATE,G.update)
hook_event(HOOK_ON_OBJECT_RENDER,G.render,{route="other"})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.bg=nil
G.open_all()
G.handle,G.key,G.turn,G.look,G.tint=nil,nil,nil,nil,nil
G.gates,G.open=nil,nil
end)
G.WX={
rain={kind="rain",fall={1500,1180,900},wind=150,gust=0.5,
rgb={205,220,245},alpha=150},
storm={kind="rain",fall={2100,1650,1250},wind=780,gust=0.75,
rgb={195,205,235},alpha=200},
snow={kind="snow",fall={150,118,90},wind=30,gust=0.9,sway=55,swayRate=0.32,
turn=14,rgb={255,255,255},alpha=235},
ash={kind="ash",fall={96,76,58},wind=26,gust=0.9,sway=46,swayRate=0.26,
turn=20,rgb={255,250,245},alpha=215},
sakura={kind="sakura",fall={128,100,76},wind=44,gust=0.9,sway=90,swayRate=0.38,
turn=34,rgb={255,250,252},alpha=245},
fireflies={kind="fireflies",fall={-14,-10,-7},wind=0,gust=0,sway=70,swayRate=0.17,
turn=9,rgb={255,255,255},alpha=255,pulse=true},
}
G.WX_FADE=1.2
G.WX_LEAN_MOST=0.62
G.WX_GUST={0.23,0.071}
G.WX_WIND_YAW=0x2800
G.WX_PERIOD=64*32
G.WX_STEP=0.1
G.wx={handle=nil,key=nil,at=0,rings=nil,models={},base={},fade=0,drift=0,
clock=nil,leaving=false}
function G.round_weather()
local aZ=OF.gamemodes
if aZ==nil or type(aZ.current)~="function"or type(aZ.state)~="function"then return nil,1 end
local s=aZ.state()
if s~=aZ.COUNTDOWN and s~=aZ.ACTIVE and s~=aZ.MOMENT and s~=aZ.RESULTS then return nil,1 end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and OF.groups.round_here(true)~=true then
return nil,1
end
local mode=aZ.current()
if mode==nil or type(mode.weather_now)~="function"then return nil,1 end
local ok,kind,share=pcall(mode.weather_now)
if not ok or type(kind)~="string"or G.WX[kind]==nil then return nil,1 end
return kind,OF.util.clamp(tonumber(share)or 1,0,1)
end
G.WX_RING_FROM={0.5,0.25,0.0}
G.WX_RING_SPAN=0.5
function G.wx_ring_share(share,a8)
if share==nil or share>=1 then return 1 end
local from=G.WX_RING_FROM[a8]or 0
return OF.util.clamp((share-from)/G.WX_RING_SPAN,0,1)
end
function G.weather_want()
local mods=OF.modifiers
local O,ap=G.round_weather()
G.wx.share=O~=nil and ap or nil
if O~=nil then
if OF.util.asks(OF.celebrate,"roofed")and OF.celebrate.roofed()==true then return nil end
return O
end
if OF.util.asks(OF.zoneworld,"weather_here")then
local aF=OF.zoneworld.weather_here()
if aF~=nil and G.WX[aF]~=nil
and not(OF.util.asks(OF.celebrate,"roofed")and OF.celebrate.roofed()==true)then
return aF
end
end
if mods==nil or not OF.util.asks(mods,"level")or not OF.util.asks(mods,"setting")then return nil end
if mods.level("snow")<=0 then return nil end
local wx=mods.setting("snow","wx",nil)
if wx==nil then
local aG=mods.setting("snow","rain",nil)
if aG=="rain"or aG=="storm"then wx=aG end
end
if wx==nil and G.moon_snow()then wx="snow"end
if wx==nil or G.WX[wx]==nil then return nil end
if OF.util.asks(OF.celebrate,"roofed")and OF.celebrate.roofed()==true then return nil end
return wx
end
function G.moon_snow()
local bl=OF.gravplanet
if bl==nil or bl.on~=true then return false end
local mods=OF.modifiers
if mods==nil or not OF.util.asks(mods,"level")or not OF.util.asks(mods,"setting")then return false end
if mods.level("snow")<=0 then return false end
local fx=mods.setting("snow","envfx",nil)
return fx~=nil and(fx==ENVFX_SNOW_NORMAL or fx==ENVFX_SNOW_BLIZZARD)
end
G.moonSnowHeld=false
function G.moon_snow_hold()
local want=G.moon_snow()
if want==G.moonSnowHeld then return false end
if not OF.util.asks(OF.modifiers,"envfx_hold")then return false end
G.moonSnowHeld=want
OF.modifiers.envfx_hold(want)
return true
end
function G.weather_standing()
return G.wx.handle~=nil and G.wx.key~=nil
end
local function aH(kind)
local W=G.wx
if W.models[kind]==nil and type(smlua_model_util_get_id)=="function"then
W.models[kind]=smlua_model_util_get_id("of_wx_"..kind.."_geo")
end
return W.models[kind]
end
function G.weather_angle(aK,yaw)
local GP=OF.gravplanet
local aT=GP~=nil and GP.on==true and GP.cam or nil
local q=aT~=nil and aT.owned==true and aT.q or nil
local M=OF.gravaxes
if q==nil or M==nil or type(M.quat_rotate)~="function"then return aK,yaw,0 end
local p,w=aK*math.pi/0x8000,yaw*math.pi/0x8000
local lx,ly,lz=math.sin(p)*math.sin(w),math.cos(p),math.sin(p)*math.cos(w)
local vx,br,vz=M.quat_rotate(q[1],q[2],q[3],q[4],lx,ly,lz)
local h=math.sqrt(vx*vx+vz*vz)
local np=math.floor(math.atan(h,br)*0x8000/math.pi+0.5)
local ny=h>1e-6 and math.floor(math.atan(vx,vz)*0x8000/math.pi+0.5)or yaw
np,ny=np%0x10000,ny%0x10000
if np>=0x8000 then np=np-0x10000 end
if ny>=0x8000 then ny=ny-0x10000 end
return np,ny,0
end
if type(hook_behavior)=="function"then
G.WX_BHV=hook_behavior(nil,OBJ_LIST_DEFAULT,false,function(o)
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=32000
o.hookRender=1
o.header.gfx.skipInViewCheck=true
end,function(o)
if G.wx.handle==nil or OF.util.handle_obj(G.wx.handle)~=o then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local c=gLakituState.pos
o.oPosX,o.oPosY,o.oPosZ=c.x,c.y,c.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=G.weather_angle(G.wx.pitch or 0,G.WX_WIND_YAW)
end,"of weather sheets")
end
G.WX_SHEETS,G.WX_CHUNKS=3,2
local function R(kind)
if vtx_get_from_name==nil or vtx_get_next_vertex==nil then return nil end
local W=G.wx
local kept=W.base[kind]
local U={}
for ai=0,G.WX_SHEETS-1 do
local list,col={},0
for a_=0,G.WX_CHUNKS-1 do
local ok,v,count=pcall(vtx_get_from_name,string.format("of_wx_%s_vtx_%.0f_%.0f",kind,ai,a_))
if not ok or v==nil or type(count)~="number"then return nil end
local rows,top=nil,nil
for n=1,count do
if v==nil then return nil end
local y=v.y
if top==nil then top=y elseif rows==nil and y==top then rows=n-1 end
list[#list+1]={v=v,n=n}
v=vtx_get_next_vertex(v)
end
rows=rows or count
for k=#list-count+1,#list do
local e=list[k]
e.row=(e.n-1)%rows+1
e.col=col+math.floor((e.n-1)/rows)
end
col=col+math.floor(count/rows)
U[ai+1]=U[ai+1]or{rows=rows}
end
local bs=U[ai+1]
bs.list=list
local base=kept~=nil and kept[ai+1]or nil
if base==nil then
base={}
for k,e in ipairs(list)do base[k]={e.v.tu,e.v.tv,e.v.a,e.v.y}end
end
if#base~=#list then return nil end
for k,e in ipairs(list)do
e.tu,e.tv,e.a,e.y=base[k][1],base[k][2],base[k][3],base[k][4]
end
bs.base=base
local first,aj=list[1],list[2]
local dy=(first~=nil and aj~=nil)and(first.y-aj.y)or 0
bs.perUnit=dy~=0 and(aj.tv-first.tv)/dy or 1
end
if kept==nil then
kept={}
for i,bw in ipairs(U)do kept[i]=bw.base end
W.base[kind]=kept
end
return U
end
G.weather_vertices=R
local function aO(a0)
for _,bx in ipairs(a0 or{})do
for _,e in ipairs(bx.list)do
e.v.tu,e.v.tv,e.v.a=e.tu,e.tv,e.a
end
end
end
function G.weather_take()
local W=G.wx
if W.rings~=nil and W.handle~=nil and OF.util.handle_obj(W.handle)~=nil then
pcall(aO,W.rings)
end
OF.util.handle_drop(W.handle)
W.handle,W.key,W.rings=nil,nil,nil
W.fade,W.leaving,W.clock,W.pitch,W.wroteOnce=0,false,nil,0,false
end
function G.weather_place(key)
G.weather_take()
local spec=G.WX[key]
local model=spec~=nil and aH(spec.kind)or nil
if model==nil or G.WX_BHV==nil then return false end
local c=gLakituState.pos
local o=OF.slots.spawn_non_sync(G.WX_BHV,model,c.x,c.y,c.z,nil)
if o==nil then return false end
local W=G.wx
W.handle=OF.util.handle(o,G.WX_BHV)
W.key=key
W.rings=R(spec.kind)
W.fade,W.leaving,W.clock,W.drift,W.wroteOnce=0,false,nil,0,false
if type(gfx_set_command)=="function"then
for i=0,G.WX_SHEETS-1 do
local list=OF.util.optional("gfx_get_from_name",nil,"of_wx_"..spec.kind.."_ring_"..i)
local prim=list~=nil and OF.util.optional("gfx_get_command",nil,list,11)or nil
if prim~=nil then
gfx_set_command(prim,"gsDPSetPrimColor(%i, %i, %i, %i, %i, %i)",0,0,
spec.rgb[1],spec.rgb[2],spec.rgb[3],255)
end
end
end
return true
end
function G.weather_clock()
local t=OF.util.optional("clock_elapsed_f64",nil)
if type(t)=="number"then return t end
return(tonumber(OF.util.optional("get_global_timer",0))or 0)/30
end
function G.weather_motion(spec,a9,t)
local ba=(spec.fall[a9]or spec.fall[1]or 0)*t
local bu=G.WX_GUST
local aU=0.6*math.sin(t*2*math.pi*bu[1])+0.4*math.sin(t*2*math.pi*bu[2]+1.7)
local aV=(spec.wind or 0)*(1+(spec.gust or 0)*aU)
local speed=math.abs(spec.fall[1]or 0)
local aW=0
if speed>0 and aV~=0 then aW=math.min(G.WX_LEAN_MOST,math.atan(aV/speed))end
return ba,aU,aW
end
function G.weather_sway(spec,bb,row,t)
local aL=spec.sway or 0
if aL==0 then return 0 end
return aL*math.sin(t*2*math.pi*(spec.swayRate or 0.3)+bb*2.1+row*1.25)
end
function G.weather_update()
G.moon_snow_hold()
local want=G.weather_want()
local W=G.wx
if want==nil then
if W.handle~=nil then
if W.rings==nil or OF.util.handle_obj(W.handle)==nil or(W.leaving and W.fade<=0)then
G.weather_take()
else
W.leaving=true
end
end
return
end
if want~=W.key then
if W.handle~=nil and W.rings~=nil and OF.util.handle_obj(W.handle)~=nil and W.fade>0 then
W.leaving=true
return
end
G.weather_place(want)
elseif OF.util.handle_obj(W.handle)==nil then
G.weather_place(want)
else
W.leaving=false
end
end
G.wxWrites=0
function G.weather_render(o)
local W=G.wx
if W.handle==nil or o~=W.handle.obj then return end
local c=gLakituState.pos
local a6=o.header.gfx
local p=a6.pos
p.x,p.y,p.z=c.x,c.y,c.z
local spec=G.WX[W.key]
if spec==nil or W.rings==nil then return end
local now=G.weather_clock()
local dt=W.clock~=nil and(now-W.clock)or 0
if dt<0 then dt=0 elseif dt>G.WX_STEP then dt=G.WX_STEP end
if W.clock~=nil and dt==0 and W.wroteOnce then return end
local first=not W.wroteOnce
W.clock,W.wroteOnce=now,true
local aP=W.fade
local step=dt/G.WX_FADE
if W.leaving then W.fade=math.max(0,W.fade-step)else W.fade=math.min(1,W.fade+step)end
local _,_,bd=G.weather_motion(spec,1,now)
W.pitch=math.floor(-bd*0x8000/math.pi)
local aq=a6.angle
aq.x,aq.y,aq.z=G.weather_angle(W.pitch,G.WX_WIND_YAW)
W.drift=(W.drift or 0)+(spec.turn or 0)*dt
local az=G.WX_PERIOD
local share=W.share
local aX=first or W.fade~=aP or spec.pulse==true or share~=W.shareDrawn
W.shareDrawn=share
local writes=0
for ak,bn in ipairs(W.rings)do
local per=bn.perUnit
local bf=G.weather_motion(spec,ak,now)
local dv=(bf*per)%az
local du=(W.drift*per*(ak==2 and-0.7 or 1))%az
local aA=(spec.sway or 0)~=0
local ab=bn.sway or{}
bn.sway=ab
for row=1,bn.rows do
ab[row]=aA and G.weather_sway(spec,ak,row,now)*per or 0
end
local list=bn.list
local floor=math.floor
local aB=G.wx_ring_share(share,ak)
for k=1,#list do
local e=list[k]
local v=e.v
v.tv=floor(e.tv-dv+0.5)
if aA or du~=0 then
v.tu=floor(e.tu-du+ab[e.row]+0.5)
writes=writes+1
end
if aX and e.a>0 then
local a=e.a*W.fade*(spec.alpha/255)*aB
if spec.pulse then
a=a*(0.3+0.7*(0.5+0.5*math.sin(now*1.9+e.col*2.4+ak*1.3)))
end
v.a=math.floor(a)
writes=writes+1
end
writes=writes+1
end
end
G.wxWrites=writes
end
hook_event(HOOK_UPDATE,G.weather_update)
hook_event(HOOK_ON_OBJECT_RENDER,G.weather_render,{route="other"})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.wx.handle,G.wx.key,G.wx.rings=nil,nil,nil
G.wx.fade,G.wx.leaving,G.wx.clock,G.wx.pitch,G.wx.wroteOnce=0,false,nil,0,false
end)
function G.ready()
return type(G.update)=="function"and type(G.render)=="function"
end
