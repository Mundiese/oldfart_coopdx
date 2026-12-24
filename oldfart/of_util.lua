OF=OF or{}
OF.util=OF.util or{}
local G=OF.util
function G.clamp(v,q8,q9)
if v<q8 then return q8 end
if v>q9 then return q9 end
return v
end
function G.byte(v)
if type(v)~="number"then return 255 end
if v<0 then return 0 end
if v>255 then return 255 end
return math.floor(v)
end
local jh=256
local function eR(command)
return jh-(1+#command+1+2+1+2+1)
end
function G.describe(command,items,dX)
if type(command)~="string"or command==""then return false end
if type(items)~="table"or#items==0 then return false end
if update_chat_command_description==nil then return false end
local clean={}
for _,ib in ipairs(items)do
if type(ib)=="string"and ib~=""and not string.find(ib,"%s")then
table.insert(clean,ib)
end
end
if#clean==0 then return false end
table.sort(clean)
local mp,ji=nil,{}
for _,key in ipairs(clean)do
if key~=mp then table.insert(ji,key)end
mp=key
end
clean=ji
if dX~=nil then
if#dX>eR(command)then return false end
if string.find(dX,"[",1,true)~=nil
or string.find(dX,"]",1,true)~=nil then
return false
end
end
local list="["..table.concat(clean,"|").."]"
update_chat_command_description(command,
dX~=nil and("- "..dX.." "..list)or list)
return true
end
local function kd(thing)return~thing end
function G.alive(thing)
if thing==nil then return false end
if type(thing)~="userdata"then return true end
local ok,pQ=pcall(kd,thing)
if not ok then return true end
return pQ~=true
end
G.handleSerial=G.handleSerial or 0
G.HANDLE_TOKEN_BASE=0x6F660000
function G.handle(o,od,field)
if o==nil then return nil end
field=field or"oBehParams"
G.handleSerial=(G.handleSerial+1)%0xFFFF
local token=G.HANDLE_TOKEN_BASE+G.handleSerial
o[field]=token
return{obj=o,bhv=od,field=field,token=token}
end
function G.handle_alive(h)
if h==nil then return false end
local o=h.obj
if o==nil or o.activeFlags==nil or o.activeFlags==0 then return false end
if o[h.field or"oBehParams"]~=h.token then return false end
if h.bhv~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(o,h.bhv)~=1 then
return false
end
return true
end
function G.handle_obj(h)
if G.handle_alive(h)then return h.obj end
return nil
end
function G.handle_drop(h)
if not G.handle_alive(h)then return false end
if obj_mark_for_deletion~=nil then obj_mark_for_deletion(h.obj)end
return true
end
OF.roomGen=OF.roomGen or 0
G.owned=G.owned or setmetatable({},{__mode="k"})
G.ownSerial=G.ownSerial or 0
function G.own(o,bhv)
if o==nil then return o end
local o7=G.ownSerial+1
G.ownSerial=o7
G.owned[o]={gen=OF.roomGen,bhv=bhv,ser=o7}
return o
end
function G.ser(o)
local o8=o~=nil and G.owned[o]or nil
return o8~=nil and o8.ser or nil
end
function G.owns(o,o9)
if o==nil or o.activeFlags==nil or o.activeFlags==0 then return false end
local jj=G.owned[o]
if jj==nil or jj.gen~=OF.roomGen then return false end
if o9~=nil and jj.ser~=o9 then return false end
if jj.bhv~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(o,jj.bhv)~=1 then
return false
end
return true
end
function G.stale(o)
if o==nil then return false end
local pa=G.owned[o]
return pa~=nil and pa.gen~=OF.roomGen
end
function G.drop_own(o,pb)
if o==nil then return false end
local mine=G.owns(o,pb)
if mine or pb==nil then G.owned[o]=nil end
if mine and obj_mark_for_deletion~=nil then obj_mark_for_deletion(o)end
return mine
end
function G.new_room()OF.roomGen=(OF.roomGen or 0)+1 end
function G.has_flag(value,ke)
if value==nil or ke==nil or ke==0 then return false end
return math.floor(value/ke)%2==1
end
function G.add_flag(value,ic)
if ic==nil or ic==0 then return value end
value=value or 0
if G.has_flag(value,ic)then return value end
return value+ic
end
function G.action_group(jk)
if jk==nil then return nil end
return math.floor(jk/0x40)%8
end
function G.stopping(m)
if m==nil or m.action==nil then return false end
return m.action==ACT_TURNING_AROUND
or m.action==ACT_BRAKING
or m.action==ACT_DECELERATING
or m.action==ACT_HOLD_DECELERATING
end
G.STRIDE_MOST=4.0
G.strideTick=0
G.stride={tick=-10,k=1.0}
G.strideApplied={tick=-10,k=1.0}
local ht=32
function G.stride_of(m,want)
local now=tonumber(m.forwardVel)or 0
local ra=math.min(tonumber(m.intendedMag)or 0,ht)
local base=math.max(now,ra,1)
local k=want/base
if k>G.STRIDE_MOST then k=G.STRIDE_MOST end
return k
end
function G.stride_now(m)
if m==nil or m.playerIndex~=0 then return nil end
local pR=G.stride
if pR.tick<G.strideTick-1 then return nil end
if pR.k<=1.0 then return nil end
return pR.k
end
function G.speed_up(m,want,oe)
if m==nil then return false end
want=tonumber(want)
if want==nil then return false end
local now=tonumber(m.forwardVel)or 0
if want<=now then return false end
if oe~=true and m.playerIndex==0
and not G.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
and not G.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then
local k=G.stride_of(m,want)
if k<=1.0 then return false end
local mq=G.stride
if mq.tick==G.strideTick then
if k>mq.k then mq.k=k end
else
mq.tick,mq.k=G.strideTick,k
end
return true
end
if G.stopping(m)then return false end
m.forwardVel=want
return true
end
function G.ground_speed(m)
if m==nil then return 0 end
return(tonumber(m.forwardVel)or 0)*(G.stride_now(m)or 1.0)
end
function G.forget_stride()
G.stride.tick,G.stride.k=-10,1.0
G.strideApplied.tick,G.strideApplied.k=-10,1.0
if G.strideScaled~=nil then G.strideScaled.tick=-10 end
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_stride()end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m~=nil and m.playerIndex==0 then G.strideTick=G.strideTick+1 end
end,OF.LOCAL_MARIO)
G.strideScaled={tick=-10,x=0,z=0,k=1.0}
function G.stride_step(m,kf)
if m==nil or m.playerIndex~=0 then return nil end
if kf~=(STEP_TYPE_GROUND or 0)then return nil end
local k=G.stride_now(m)
if k==nil then return nil end
local ms=G.strideScaled
if ms.tick==G.strideTick then return nil end
local v=m.vel
if v==nil then return nil end
v.x,v.z=(tonumber(v.x)or 0)*k,(tonumber(v.z)or 0)*k
ms.tick,ms.x,ms.z,ms.k=G.strideTick,v.x,v.z,k
G.strideApplied.tick,G.strideApplied.k=G.strideTick,k
return nil
end
hook_event(HOOK_BEFORE_PHYS_STEP,function(m,kg)
G.stride_step(m,kg)
end)
function G.stride_legs(m)
if m==nil or m.playerIndex~=0 then return false end
local sc=G.strideScaled
if sc.tick==G.strideTick and m.vel~=nil and sc.k>0
and m.vel.x==sc.x and m.vel.z==sc.z then
m.vel.x,m.vel.z=sc.x/sc.k,sc.z/sc.k
end
local a=G.strideApplied
if a.tick~=G.strideTick or a.k<=1.0 then return false end
local gM=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if gM==nil or type(gM.animAccel)~="number"or gM.animAccel<=0 then return false end
gM.animAccel=math.floor(gM.animAccel*a.k)
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)
G.stride_legs(m)
G.camera_behind_lend(m)
end,OF.LOCAL_MARIO)
function G.hex_to_rgb(rc)
local digits=string.match(rc or"","#(%x+)")
local n=digits~=nil and#digits or 0
if n==6 or n==8 then
return tonumber(string.sub(digits,1,2),16),tonumber(string.sub(digits,3,4),16),
tonumber(string.sub(digits,5,6),16)
elseif n==3 or n==4 then
return tonumber(string.sub(digits,1,1),16)*17,tonumber(string.sub(digits,2,2),16)*17,
tonumber(string.sub(digits,3,3),16)*17
end
return 255,255,255
end
function G.player_color(ie)
return G.hex_to_rgb(network_get_player_text_color_string(ie))
end
function G.name_colour()
return 255,255,255
end
function G.asks(from,name)
return from~=nil and from[name]~=nil
end
function G.menu_has_screen()
if G.asks(OF.panel,"is_open")and OF.panel.is_open()==true then return true end
if G.asks(OF.soundeditui,"is_open")and OF.soundeditui.is_open()==true then return true end
if G.asks(OF.pause,"owns_hud")and OF.pause.owns_hud()==true then return true end
if G.asks(OF.charselect,"menu_open")and OF.charselect.menu_open()==true then return true end
local te=OF.texeditui
if te~=nil and te.S~=nil and te.S.open==true then return true end
return G.asks(OF.mapvote,"owns_pad")and OF.mapvote.owns_pad()==true
end
function G.flag(value)
if value==nil or value==false or value==0 then return 0 end
return 1
end
function G.is_host()
return network_is_server()
end
function G.is_host_player(ig)
return network_global_index_from_local(ig)==0
end
do
local function eS(og,me)
return og.currCourseNum==me.currCourseNum and og.currActNum==me.currActNum
and og.currLevelNum==me.currLevelNum and og.currAreaIndex==me.currAreaIndex
end
G.same_place=eS
function G.area_authority()
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return nil end
local best,jl=0,tonumber(me.globalIndex)or 0
for rd=1,MAX_PLAYERS-1 do
local lP=gNetworkPlayers[rd]
if lP~=nil and lP.connected and type(lP.globalIndex)=="number"
and lP.globalIndex<jl and eS(lP,me)then
best,jl=rd,lP.globalIndex
end
end
return best
end
end
function G.i_decide_here()
return G.area_authority()==0
end
G.OWNER_SWITCH_FRAMES=10
do
local fx={}
G.object_owners=fx
function G.object_authority(o)
if o==nil then return false end
local id=o.oSyncID
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil or id==nil or id==0 or not me.currAreaSyncValid then return false end
if type(sync_object_is_owned_locally)~="function"then return false end
local engine=sync_object_is_owned_locally(id)==true
local bV=fx[id]
if bV==nil then
fx[id]={mine=engine,n=0,at=get_global_timer()}
return engine
end
local now=get_global_timer()
if bV.at==now then return bV.mine end
bV.at=now
if engine==bV.mine then
bV.n=0
else
bV.n=bV.n+1
if bV.n>=G.OWNER_SWITCH_FRAMES then bV.mine,bV.n=engine,0 end
end
return bV.mine
end
end
function G.forget_object_owner(o)
local jm=G.object_owners
if o~=nil and o.oSyncID~=nil and jm~=nil then jm[o.oSyncID]=nil end
G.forget_kept(o)
if o~=nil and G.flyState~=nil then G.flyState[o]=nil end
end
hook_event(HOOK_ON_OBJECT_UNLOAD,G.forget_object_owner)
G.keptIn=G.keptIn or{}
function G.keep_in(list,o)
if list==nil or o==nil then return o end
list[#list+1]=o
G.keptIn[o]=list
local pc=G.owned~=nil and G.owned[o]or nil
if G.own~=nil and(pc==nil or pc.gen~=OF.roomGen)then G.own(o,nil)end
return o
end
G.unloadSets=G.unloadSets or{}
function G.watch_unload(kX)
for _,pS in ipairs(G.unloadSets)do
if pS==kX then return kX end
end
G.unloadSets[#G.unloadSets+1]=kX
return kX
end
function G.forget_kept(o)
if o==nil then return end
local mt=G.unloadSets
for i=1,#mt do mt[i][o]=nil end
local list=G.keptIn[o]
if list==nil then return end
G.keptIn[o]=nil
for i=#list,1,-1 do
if list[i]==o then table.remove(list,i)end
end
end
local c8={["-1"]=true,["0"]=true,[""]=true}
function G.player_identities(cQ)
if type(cQ)~="number"then return nil,nil end
local hF=nil
local id=get_coopnet_id(cQ)
if id~=nil then
id=tostring(id)
if not c8[id]then
hF="cn"..id
end
end
local named=nil
local oh=gNetworkPlayers[cQ]
if oh~=nil and oh.name~=nil and oh.name~=""then
named="nm"..string.lower(oh.name)
end
return hF,named
end
function G.coopnet()
local id=G.optional("get_coopnet_id",nil,0)
if id==nil then return false end
return not c8[tostring(id)]
end
function G.player_id(ih)
local lQ,named=G.player_identities(ih)
return lQ or named
end
function G.sanction_ids(ii)
local fy,named=G.player_identities(ii)
local out={}
local first=fy or named
if first==nil then return out end
out[1]=first
local sp=OF.ranks
local gm=(named~=nil and sp~=nil and type(sp.alias_of)=="function")and sp.alias_of(named)or nil
if fy~=nil then
if named~=nil and gm==fy then out[#out+1]=named end
elseif gm~=nil and gm~=named then
out[#out+1]=gm
end
return out
end
function G.local_from_global(eo)
if type(eo)~="number"then return nil end
local mu=network_local_index_from_global(eo)
if mu==nil or mu<0 or mu>=MAX_PLAYERS then return nil end
if not gNetworkPlayers[mu].connected then return nil end
return mu
end
local aU=nil
local bp=nil
local function bP()
if get_global_timer~=nil then return get_global_timer()end
return nil
end
G.seatForgetters=G.seatForgetters or{}
function G.on_forget_seat(name,mv)
if type(name)~="string"or name==""then return false end
if type(mv)~="function"then return false end
G.seatForgetters[name]=mv
return true
end
OF.areaForgets=OF.areaForgets or{}
G.areaAt={level=nil,area=nil}
function G.on_area_change(name,jn)
if type(name)~="string"or name==""or type(jn)~="function"then return false end
OF.areaForgets[name]=jn
return true
end
function G.area_change(level,area)
local at=G.areaAt
if type(level)~="number"or type(area)~="number"then return 0 end
local moved=at.level~=nil and at.level==level and at.area~=area
at.level,at.area=level,area
if not moved then return 0 end
G.new_room()
local names={}
for name in pairs(OF.areaForgets)do names[#names+1]=name end
table.sort(names)
for _,name in ipairs(names)do pcall(OF.areaForgets[name],level,area)end
return#names
end
hook_event(HOOK_ON_LEVEL_INIT,function()
local oi=gNetworkPlayers[0]
G.areaAt.level=oi~=nil and oi.currLevelNum or nil
G.areaAt.area=oi~=nil and oi.currAreaIndex or nil
end)
hook_event(HOOK_ON_WARP,function(_,level,area)
G.area_change(level,area)
end)
if HOOK_ON_INSTANT_WARP~=nil then
hook_event(HOOK_ON_INSTANT_WARP,function(area)
G.area_change(G.areaAt.level,area)
end)
end
do
local LE={flashes=6,holds=12,mark=7.25,retry=30}
G.LE=LE
local T={gen=0,anchor=nil,flash={},hold={},owner={},checked=nil,failedAt=nil,
pulsing=0}
G.lePool=T
local function call(name,...)return G.optional(name,nil,...)end
local function eA()
local a=T.anchor
if a==nil or G.optional("le_light_exists",false,a)~=true then return false end
local r=tonumber(call("le_get_light_radius",a))
return r~=nil and math.abs(r-LE.mark)<0.01
end
local function eB()
local id=tonumber(call("le_add_light",0,-30000,0,0,0,0,LE.mark,0))
if id==nil or id<0 then return nil end
return id
end
local function build(pT)
if pT then T.gen=T.gen+1 end
T.anchor=nil
T.flash,T.hold,T.owner,T.pulsing={},{},{},0
if G.binding("le_add_light")==nil then return false end
local was=G.optional("le_is_enabled",false)==true
local a=eB()
if a~=nil then
T.anchor=a
for i=1,LE.flashes do
local id=eB()
if id==nil then break end
T.flash[i]={id=id,left=0,frames=1,intensity=0}
end
for i=1,LE.holds do
local id=eB()
if id==nil then break end
T.hold[i]={id=id,key=nil}
end
end
if not was and OF.modifiers~=nil and type(OF.modifiers.le_switch_back_off)=="function"then
OF.modifiers.le_switch_back_off()
end
T.failedAt=a==nil and bP()or nil
return a~=nil
end
function G.le_gen()
local t=bP()
if t~=nil and T.checked==t then return T.gen end
T.checked=t
if eA()then return T.gen end
if T.anchor==nil and T.failedAt~=nil and t~=nil and t-T.failedAt<LE.retry then
return T.gen
end
build(T.anchor~=nil or T.failedAt==nil)
return T.gen
end
function G.le_ours(pd)
return pd~=nil and pd==G.le_gen()
end
function G.le_new_room()
T.checked=nil
return G.le_gen()
end
local function pe()
return G.optional("le_is_enabled",false)==true
end
local function wear(id,x,y,z,r,g,b,mw,jo)
call("le_set_light_pos",id,x,y,z)
call("le_set_light_color",id,r or 255,g or 255,b or 255)
call("le_set_light_radius",id,mw or 500)
call("le_set_light_intensity",id,jo or 1)
end
function G.le_flash(x,y,z,r,g,b,mx,jp,frames)
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
if not pe()then return false end
G.le_gen()
local best=nil
for _,s in ipairs(T.flash)do
if s.left<=0 then best=s break end
if best==nil or s.left<best.left then best=s end
end
if best==nil then return false end
if best.left<=0 then T.pulsing=T.pulsing+1 end
best.frames=math.max(1,math.floor(frames or 3))
best.left,best.intensity=best.frames,jp or 2
wear(best.id,x,y,z,r,g,b,mx,best.intensity)
return true
end
function G.le_flashing()return T.pulsing end
function G.le_hold(key,x,y,z,r,g,b,my,jq)
if key==nil then return false end
if type(x)~="number"or not pe()then
G.le_let_go(key)
return false
end
G.le_gen()
local s=T.owner[key]
if s==nil then
for _,h in ipairs(T.hold)do
if h.key==nil then s=h break end
end
if s==nil then return false end
s.key=key
T.owner[key]=s
end
wear(s.id,x,y,z,r,g,b,my,jq)
return true
end
function G.le_let_go(key)
local s=key~=nil and T.owner[key]or nil
if s==nil then return false end
T.owner[key]=nil
s.key=nil
if eA()then call("le_set_light_intensity",s.id,0)end
return true
end
function G.le_held(key)return key~=nil and T.owner[key]~=nil end
function G.le_frame()
if T.pulsing<=0 then return 0 end
local kY=eA()
local n=0
for _,s in ipairs(T.flash)do
if s.left>0 then
s.left=s.left-1
if s.left<=0 then
if kY then call("le_set_light_intensity",s.id,0)end
else
n=n+1
if kY then call("le_set_light_intensity",s.id,s.intensity*s.left/s.frames)end
end
end
end
T.pulsing=n
return n
end
end
hook_event(HOOK_UPDATE,function()G.le_frame()end)
hook_event(HOOK_ON_LEVEL_INIT,function()G.le_new_room()end)
G.on_area_change("~le_slots",function()G.le_new_room()end)
G.PUFF={most=48}
G.puffs={}
function G.puff(model,x,y,z,scale,frames,sq,pU)
if model==nil or type(x)~="number"or id_bhvStaticObject==nil then return nil end
if not G.asks(OF.slots,"spawn_non_sync")then return nil end
local list=G.puffs
if#list>=G.PUFF.most then
local old=table.remove(list,1)
if old.o~=nil then G.optional("obj_mark_for_deletion",nil,old.o)end
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
if o==nil then return nil end
scale=scale or 1
G.optional("obj_scale",nil,o,scale)
frames=math.max(1,math.floor(frames or 8))
list[#list+1]={o=o,left=frames,frames=frames,vy=sq or 0,scale=scale,grow=pU or 1}
return o
end
function G.puffs_frame()
local list=G.puffs
for i=#list,1,-1 do
local p=list[i]
p.left=p.left-1
local o=p.o
if p.left<=0 or o==nil then
if o~=nil then G.optional("obj_mark_for_deletion",nil,o)end
table.remove(list,i)
else
o.oPosY=o.oPosY+p.vy
o.oAnimState=(o.oAnimState or 0)+1
if p.grow~=1 then
local t=1-p.left/p.frames
G.optional("obj_scale",nil,o,p.scale*(1+(p.grow-1)*t))
end
end
end
return#list
end
function G.puffs_forget()
for i=#G.puffs,1,-1 do G.puffs[i]=nil end
end
hook_event(HOOK_UPDATE,function()G.puffs_frame()end)
hook_event(HOOK_ON_LEVEL_INIT,function()G.puffs_forget()end)
G.on_area_change("~puffs",function()G.puffs_forget()end)
function G.forget_seat(eT)
if type(eT)~="number"then return 0 end
local ran=0
for _,pV in pairs(G.seatForgetters)do
pcall(pV,eT)
ran=ran+1
end
return ran
end
function G.forget_player_cache(m)
aU=nil
bp=nil
if m~=nil and type(m.playerIndex)=="number"then
G.forget_seat(m.playerIndex)
end
end
local fZ={}
function G.connected_players()
local now=bP()
if aU~=nil and now~=nil and now==bp then
return aU
end
local list={}
local sw=OF.seatwatch
local hG=sw~=nil and sw.phantom or nil
for i=0,MAX_PLAYERS-1 do
local pW=gNetworkPlayers[i]
if pW~=nil and pW.connected and(hG==nil or hG[i]==nil)then
local row=fZ[i]
if row==nil then
row={localIndex=i}
fZ[i]=row
end
row.np=pW
table.insert(list,row)
end
end
aU=list
bp=now
return list
end
hook_event(HOOK_ON_PLAYER_CONNECTED,G.forget_player_cache)
hook_event(HOOK_ON_PLAYER_DISCONNECTED,G.forget_player_cache)
function G.is_present(bd)
if type(bd)~="number"or bd<0 or bd>=MAX_PLAYERS then return false end
local rf=gNetworkPlayers[bd]
if rf==nil or not rf.connected then return false end
local rg=OF.seatwatch
return rg==nil or rg.phantom[bd]==nil
end
function G.find_player_by_name(name)
local eU=string.lower(G.plain(name or""))
if eU==""then return nil end
for _,entry in ipairs(G.connected_players())do
if string.lower(G.plain(entry.np.name))==eU then
return entry.localIndex
end
end
for _,entry in ipairs(G.connected_players())do
if string.sub(string.lower(G.plain(entry.np.name)),1,#eU)==eU then
return entry.localIndex
end
end
return nil
end
local aB=0
local bf=nil
function G.answering(fn,...)
aB=aB+1
bf=bP()
local ok,first,mz=pcall(fn,...)
aB=aB-1
if aB<=0 then
aB=0
bf=nil
end
if not ok then error(first,0)end
return first,mz
end
function G.asked_in_chat()
if aB<=0 then return false end
local now=bP()
if now~=nil and bf~=nil and now~=bf then
aB=0
bf=nil
return false
end
return true
end
G.RANK_REFUSAL="Your rank cannot do that."
local function ep(lR)
if not G.asks(OF.perms,"required")then return""end
return" ("..OF.lang.t(OF.perms.tier_name(OF.perms.required(lR))).."+)"
end
local function f_(cF)
if type(cF)~="string"or cF==""then return nil end
if not G.asks(OF.perms,"required")then return nil end
if OF.perms.DEFAULTS==nil or OF.perms.DEFAULTS[cF]==nil then
return nil
end
if OF.perms.can(cF)then return nil end
local needs=OF.perms.required(cF)
if needs>=OF.TIER.HOST then
return OF.lang.t(
"Host is whoever is running the lobby, not a rank to be given.")
end
return OF.lang.fill("You are @. The menu's Ask the host for @ row asks.",
OF.lang.t(OF.perms.tier_name(OF.perms.my_tier())),
OF.lang.t(OF.perms.tier_name(needs)))
end
local function c9(lS)
local line=f_(lS)
if line==nil then return false end
G.chat(line,nil,{more=true})
return true
end
local function cj()
if G.is_host()then return end
G.chat(OF.lang.t(
"A greyed row says the rank it wants, and offers to ask the host."),nil,{more=true})
end
function G.allowed(dY)
if OF.perms.can(dY)then return true end
local mA=OF.lang.t(G.RANK_REFUSAL)..ep(dY)
if G.asked_in_chat()or not G.asks(OF.notify,"show")then
G.chat(mA,"warn")
c9(dY)
else
OF.notify.show(mA,"bad")
end
if G.asks(OF.trouble,"refused")then OF.trouble.refused(dY)end
return false
end
function G.players_named(name)
local eV=string.lower(G.plain(name or""))
if eV==""then return 0 end
local exact,gN=0,0
for _,entry in ipairs(G.connected_players())do
local have=string.lower(G.plain(entry.np.name))
if have==eV then
exact=exact+1
elseif string.sub(have,1,#eV)==eV then
gN=gN+1
end
end
if exact>0 then return exact end
return gN
end
function G.named_player(kZ,pX)
local target=G.find_player_by_name(kZ)
if target~=nil and pX==true and G.players_named(kZ)>1 then
G.chat(OF.lang.fill("More than one player is called '@' - type more of the name.",
tostring(kZ)),"warn")
return nil
end
if target~=nil then return target end
G.chat(OF.lang.fill("No player called '@'.",tostring(kZ)),"warn")
return nil
end
function G.keep_awake(m)
if m==nil then return false end
local jr=m.action
if jr==ACT_IDLE then
if(m.actionState or 0)>=3 then
m.actionState=0
m.actionTimer=0
return true
end
return false
end
if jr~=nil and(jr==ACT_START_SLEEPING or jr==ACT_SLEEPING
or jr==ACT_WAKING_UP)then
set_mario_action(m,ACT_IDLE,0)
return true
end
return false
end
function G.row_score_or_nil(row)
local v=row~=nil and row.ofScore or nil
if type(v)~="number"or v~=v or v==math.huge or v==-math.huge then return nil end
return v
end
function G.row_score(row)
return G.row_score_or_nil(row)or 0
end
function G.score(eW)
local row=gPlayerSyncTable~=nil and type(eW)=="number"and gPlayerSyncTable[eW]or nil
return G.row_score_or_nil(row)or 0
end
do
local az,cR=0,false
local k_,hH,k0={},{},{}
local mB={}
local ad={hits=0,misses=0,mismatches=0,bumps=0,passes=0}
G.canPlayStats=ad
G.passMemoProbe=false
function G.pass_memo_bump()
az=az+1
ad.bumps=ad.bumps+1
end
local eC,aR=-1,0
local function f0()
return get_global_timer~=nil and get_global_timer()or nil
end
function G.pass_memo_open(phase)
ad.passes=ad.passes+1
cR=true
if phase~=nil and aR~=0 and phase>aR then
local t=f0()
if t~=nil and((phase==2 and t==eC)or(phase==3 and t==eC+1))then
aR=phase
ad.joins=(ad.joins or 0)+1
return
end
end
az=az+1
aR=0
if phase==1 or phase==2 then
local t=f0()
if t~=nil then eC,aR=t,phase end
end
end
function G.pass_memo_close(phase)
cR=false
if aR~=0 and(phase==1 or phase==2)then return end
az=az+1
aR=0
end
function G.pass_memo_cut()
az=az+1
ad.bumps=ad.bumps+1
aR=0
end
function G.pass_memo_gen()
if cR then return az end
return nil
end
function G.can_play_stats()
local asked=ad.hits+ad.misses
return string.format("can_play memo: %.0f asks, %.0f kept (%.1f%%), %.0f mismatches, %.0f bumps, %.0f passes, %.0f joined",
asked,ad.hits,asked>0 and 100*ad.hits/asked or 0,ad.mismatches,
ad.bumps,ad.passes,ad.joins or 0)
end
local function hu(i)
local mC=OF.cabinet
return mC~=nil and type(mC.sits_out)=="function"and mC.sits_out(i)==true
end
function G.can_play(ab,kind)
if not cR or type(ab)~="number"then return G.can_play_full(ab,kind)end
local asked=kind
if asked==nil then
local sr=OF.speedrun
if sr~=nil and type(sr.kind_now)=="function"then asked=sr.kind_now()end
end
local k=asked or mB
local js=k_[k]
if js==nil then
js={}
k_[k],hH[k],k0[k]=js,{},{}
end
local mD,mE=hH[k],k0[k]
local pf=hu(ab)
local a=js[ab]
if a~=nil and mD[ab]==az and mE[ab]==pf then
ad.hits=ad.hits+1
if G.passMemoProbe then
local full=G.can_play_full(ab,kind)
if full~=a then
ad.mismatches=ad.mismatches+1
G.canPlayMismatch={i=ab,kind=kind,kept=a,full=full}
end
end
return a
end
ad.misses=ad.misses+1
local at=az
a=G.can_play_full(ab,asked)
if at==az then
js[ab],mD[ab],mE[ab]=a,at,pf
end
return a
end
end
function G.can_play_full(am,kind)
local asked=kind
if asked==nil and OF.util.asks(OF.speedrun,"kind_now")then asked=OF.speedrun.kind_now()end
if OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(am,asked)then return false end
if OF.util.asks(OF.groups,"refuses")and OF.groups.refuses(am,asked)then return false end
local q7=OF.groups
if q7~=nil and q7.plays~=nil and q7.plays(am)then
local g=q7.of(am)
if asked~=nil and OF.speedrun~=nil and asked==OF.speedrun.KIND_RUN then
if g==q7.MODE then return false end
elseif g==q7.RUN then
return false
end
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(am)
and not(OF.util.asks(OF.harsh,"is_permadead")and OF.harsh.is_permadead(am))then
return false
end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(am)then return false end
if OF.util.asks(OF.cabinet,"sits_out")and OF.cabinet.sits_out(am)then return false end
if OF.util.asks(OF.idle,"left_out")and OF.idle.left_out(am)then
return false
end
return true
end
for i=1,MAX_PLAYERS-1 do
for _,key in ipairs({"ofNoRun","ofPermadead","ofIdle"})do
hook_on_sync_table_change(gPlayerSyncTable[i],key,i,function()end)
end
end
function G.in_fight(eX,kind)
if not G.can_play(eX,kind)then return false end
local modes=OF.gamemodes
if modes~=nil and type(modes.is_out)=="function"and modes.is_out(eX)then return false end
return true
end
local ag=MARIO_VANISH_CAP or 0x00000002
local av=MARIO_CAP_ON_HEAD or 0x00000010
local al={}
local aj={vanish=false,cap=false}
local function jt(value,bit)
if G.has_flag(value,bit)then return value end
return value+bit
end
local function dZ(value,bit)
if not G.has_flag(value,bit)then return value end
return value-bit
end
function G.intangible_held(name)
return al[name]==true
end
function G.intangible_any()
return next(al)~=nil
end
function G.intangible(name,on)
local m=gMarioStates[0]
if m==nil or name==nil then return false end
if on then
if not G.intangible_any()then
aj.vanish=G.has_flag(m.flags,ag)
aj.cap=G.has_flag(m.flags,av)
end
al[name]=true
m.flags=jt(jt(m.flags,ag),av)
return true
end
if al[name]==nil then return false end
al[name]=nil
if G.intangible_any()then return true end
local kh=aj.vanish and(m.capTimer or 0)>0
if not kh then m.flags=dZ(m.flags,ag)end
if not aj.cap then m.flags=dZ(m.flags,av)end
return true
end
function G.intangible_borrowed(mF)
if not G.intangible_any()then return false end
if mF==ag then return aj.vanish==false end
if mF==av then return aj.cap==false end
return false
end
function G.own_flags(value)
value=tonumber(value)or 0
if G.intangible_borrowed(ag)then
value=dZ(value,ag)
end
if G.intangible_borrowed(av)then
value=dZ(value,av)
end
return value
end
function G.course_of_level(ki)
for _,entry in ipairs(OF.COURSES)do
if entry.level==ki then return entry.num end
end
return 0
end
G.CHAT_ROLES={
info="\\#dcdcdc\\",
warn="\\#ffb060\\",
mode="\\#f00\\",
joined="\\#a0ffa0\\",
left="\\#ff6060\\",
}
G.CHAT_COMMAND="\\#ff0\\"
function G.chat_highlight(text,base)
local mG=G.CHAT_COMMAND
text=string.gsub(text,"^(/%a[%w_]*)",mG.."%1"..base)
text=string.gsub(text,"([%s%(\"'])(/%a[%w_]*)","%1"..mG.."%2"..base)
text=string.gsub(text,"(%[[%u%d][%u%d%- ]*%])",mG.."%1"..base)
return text
end
function G.chat_name(name)
return"\1"..G.name_safe(tostring(name or"")).."\2"
end
do
local gO=nil
local function hv(fz)
local ij=OF.lang~=nil and OF.lang.CLOSE or nil
if type(ij)~="string"or string.find(fz,ij,1,true)==nil then return fz end
if gO==nil then
gO="([^%s\1\2]*".."\\".."#%x+".."\\"..".-)"..string.gsub(ij,"%p","%%%0")
end
return(string.gsub(fz,gO,"\1%1\2"))
end
G.chat_wrap_filled=hv
end
function G.chat_paint(bq,base,keep)
bq=G.chat_wrap_filled(bq)
local out,k1={},1
local function k2(text)
if not keep then text=G.plain(text)end
return G.chat_highlight(text,base)
end
while true do
local open=string.find(bq,"\1",k1,true)
local ik=open~=nil and string.find(bq,"\2",open+1,true)or nil
if ik==nil then break end
out[#out+1]=k2(string.sub(bq,k1,open-1))
local name=string.sub(bq,open+1,ik-1)
if string.find(name,string.char(92,35),1,true)~=1 then
name="\\#fff\\"..name
end
out[#out+1]=name..base
k1=ik+1
end
out[#out+1]=k2(string.sub(bq,k1))
return(string.gsub(table.concat(out),"[\1\2]",""))
end
function G.chat_line(lT,role,fB)
local base=G.CHAT_ROLES[role or"info"]or G.CHAT_ROLES.info
local text=G.chat_paint(tostring(lT or""),base,fB~=nil and fB.keep)
if fB~=nil and fB.more then return"  "..base..text end
if fB~=nil and fB.bare then return base..text end
if role=="mode"then return base..OF.PREFIX..text end
local d_=OF.BRAND
if type(d_)~="table"or d_.r==nil then d_={r=255,g=255,b=0}end
return G.colour_escape(d_.r,d_.g,d_.b)..OF.PREFIX..base..text
end
function G.say_buttons(text,gP)
if type(text)~="string"or text==""then return text end
local input=OF.input
if input==nil or type(input.button_text)~="function"then return text end
if gP then
local hud=OF.hud
local rh=hud~=nil and type(hud.glyph_set)=="function"and hud.glyph_set()or nil
if rh~="kbm"then return text end
return input.button_text(text,"kbm")
end
return input.button_text(text)
end
G.CHAT_HELD_MOST=12
G.chatHeld={}
function G.chat(fC,role,kj)
if OF.input~=nil and type(OF.input.button_text)=="function"then fC=OF.input.button_text(fC)end
local line=G.chat_line(fC,role,kj)
local mH=type(kj)=="table"and kj.now==true
if not mH and OF.panel~=nil and OF.panel.open==true and OF.panel.pressing~=true
and not G.asked_in_chat()then
local il=G.chatHeld
if#il>=G.CHAT_HELD_MOST then table.remove(il,1)end
il[#il+1]=line
return line
end
djui_chat_message_create(line)
return line
end
function G.chat_flush()
local im=G.chatHeld
if#im==0 or(OF.panel~=nil and OF.panel.open==true)then return 0 end
local n=#im
for i=1,n do
djui_chat_message_create(im[i])
im[i]=nil
end
return n
end
function G.report(ok,reason,br)
if ok then return true end
if reason~=nil and reason~=""then
local gQ=type(reason)=="string"
and string.find(reason,G.RANK_REFUSAL,1,true)~=nil
local named=type(br)=="string"and br~=""
if gQ and named and OF.util.asks(OF.perms,"locked")
and OF.perms.locked("f."..br)then
reason,gQ=OF.perms.lock_says("f."..br),false
end
if OF.util.asks(OF.lang,"get")then reason=OF.lang.get(reason)end
if gQ and named and f_(br)~=nil
and string.find(reason,"+)",1,true)==nil then
reason=reason..ep(br)
end
if G.asked_in_chat()or not OF.util.asks(OF.notify,"show")then
G.chat(reason,"warn")
if gQ and named then
c9(br)
elseif gQ then
cj()
end
if OF.util.asks(OF.sounds,"play")then
OF.sounds.play(OF.sounds.DENIED)
end
else
OF.notify.show(reason,"bad")
end
end
return false
end
local k3={
["%"]="%25",
["["]="%5b",
["]"]="%5d",
["="]="%3d",
}
local fD="%%25"
local hw="%%5b"
local gR="%%5d"
local gf="%%3d"
do
local di,bg={},0
function G.storage_escape(text)
if text==nil then return""end
local gS=type(text)=="string"
if gS then
local done=di[text]
if done~=nil then return done end
end
local was=text
text=string.gsub(text,"%%",fD)
text=string.gsub(text,"%[",hw)
text=string.gsub(text,"%]",gR)
text=string.gsub(text,"=",gf)
text=string.gsub(text,"[\128-\255]",function(c)return string.format("%%%02x",string.byte(c))end)
if gS then
if bg>=512 then di,bg={},0 end
di[was]=text
bg=bg+1
end
return text
end
end
function G.storage_key(mI,id)
return mI..G.storage_escape(id)
end
function G.storage_unescape(text)
if text==nil then return""end
text=string.gsub(text,"%%(%x%x)",function(h)return string.char(tonumber(h,16))end)
return text
end
function G.storage_value(text)
if text==nil then return""end
return(string.gsub(tostring(text),"[%z\1-\31]"," "))
end
G.STORAGE_TEXT_MARK="%~"
function G.storage_text(text)
text=G.storage_value(text)
local mark=G.STORAGE_TEXT_MARK
if not string.find(text,"[\128-\255]")and string.sub(text,1,#mark)~=mark then return text end
return mark..string.gsub(text,"[%%\128-\255]",
function(c)return string.format("%%%02x",string.byte(c))end)
end
function G.storage_text_read(text)
if type(text)~="string"then return text end
local mark=G.STORAGE_TEXT_MARK
if string.sub(text,1,#mark)~=mark then return text end
return(string.gsub(string.sub(text,#mark+1),"%%(%x%x)",
function(h)return string.char(tonumber(h,16))end))
end
local aw=0
local function aG(key)
if G.asks(OF.stats,"on_refused_write")then OF.stats.on_refused_write()end
if aw>0 then return end
aw=300
if not G.asks(OF.notify,"show")then
G.chat("Could not save '"..tostring(key)
.."'. The save file is full.","warn")
return
end
OF.notify.show("Could not save - the save file is full","bad",8)
end
local ae=0
function G.storage_stamp()
return ae+(OF.store.stamp or 0)
end
local aH={count=nil,check=true,job=nil}
local function io(key)
local mJ=OF.store.ini
if mJ.exists~=nil then return mJ.exists(key)==true end
return mJ.load(key)~=nil
end
local function gT()
local lU={
"save","save_bool","save_number","save_integer","remove","clear",
}
for _,name in ipairs(lU)do
local engine=OF.store.engine[name]
if type(engine)=="function"and not G.stampedWriters then
local removes=name=="remove"
local ju=name=="clear"
OF.store.ini[name]=function(...)
local key=...
if aH.count==nil or ju or type(key)~="string"then
ae=ae+1
local result=engine(...)
if ju and aH.count~=nil then aH.count=0 end
return result
end
local had=io(key)
ae=ae+1
local result=engine(...)
if removes then
if had and result then aH.count=aH.count-1 end
elseif result and not had then
aH.count=aH.count+1
aH.check=true
end
return result
end
end
end
G.stampedWriters=true
end
gT()
function G.stored_count(cu,list,f1)
if type(cu)~="table"or type(list)~="function"then return 0 end
local now=G.asks(OF.jail,"now")and OF.jail.now()or 0
local pY=cu.due~=nil and cu.due>0 and now>0 and now>=cu.due
if cu.stamp==ae and not pY then return cu.count or 0 end
local hI=list()
local k4
if type(f1)=="function"then
for _,entry in ipairs(hI)do
local ends=f1(entry)
if type(ends)=="number"and ends>0
and(k4==nil or ends<k4)then k4=ends end
end
end
cu.stamp=ae
cu.due=k4
cu.count=#hI
return cu.count
end
G.MAX_KEYS=4096
G.TIDY_AT=0.90
G.TIDY_TOURNEY_AT=0.85
G.TIDY_TO=0.75
G.TIDY_PER_FRAME=2
G.TIDY_ORDER={
{key="stats",name="old stat keys",from=function()
return G.asks(OF.stats,"tidy_entries")and OF.stats.tidy_entries()or{}end},
{key="trails",name="old trails",from=function()
return G.trail_tidy_entries()end},
{key="today",name="past Today lists",from=function()
local list=G.asks(OF.cabinet,"tidy_today")and OF.cabinet.tidy_today()or{}
if G.asks(OF.machines,"tidy_today")then
for _,entry in ipairs(OF.machines.tidy_today())do list[#list+1]=entry end
end
return list end},
{key="ranks",name="unused ranks",from=function()
return G.asks(OF.ranks,"tidy_entries")and OF.ranks.tidy_entries()or{}end},
{key="mutes",name="mutes",from=function()
return G.asks(OF.mute,"tidy_entries")and OF.mute.tidy_entries()or{}end},
{key="warnings",name="warnings",from=function()
return G.asks(OF.jail,"tidy_warnings")and OF.jail.tidy_warnings()or{}end},
{key="notes",name="notes",from=function()
return G.asks(OF.notes,"tidy_entries")and OF.notes.tidy_entries()or{}end},
}
function G.trail_tidy_entries()
local list,eY={},{}
local all=OF.store.load_all()or{}
local pZ=all.trail_last
for key in pairs(all)do
local world=string.match(key,"^trail_(%w+)$")or string.match(key,"^trail_(%w+)_%d+$")
if world~=nil and world~="last"and world~=pZ then
eY[world]=eY[world]or{}
table.insert(eY[world],key)
end
end
for _,keys in pairs(eY)do
table.sort(keys)
list[#list+1]={keys=keys,at=0}
end
return list
end
G.SETTINGS_PREFIX="set_"
function G.storage_keys()
if OF.store.on_fs()then return OF.store.count()end
if aH.count==nil then
local n=0
for _ in pairs(OF.store.load_all()or{})do n=n+1 end
aH.count=n
end
return aH.count
end
function G.tidy_job()
return aH.job
end
local function fE()
local keep={}
for _,entry in ipairs(G.connected_players())do
local hJ,named=G.player_identities(entry.localIndex)
if hJ~=nil then keep[hJ]=true end
if named~=nil then keep[named]=true end
end
local hK,named=G.player_identities(0)
if hK~=nil then keep[hK]=true end
if named~=nil then keep[named]=true end
return keep
end
function G.start_tidy(share)
if OF.store.on_fs()then return false end
if aH.job~=nil then return false end
share=tonumber(share)or G.TIDY_AT
if G.storage_keys()<math.ceil(G.MAX_KEYS*share)then return false end
local keep=fE()
local gn={}
for p_,category in ipairs(G.TIDY_ORDER)do
local ok,hL=pcall(category.from)
local mine={}
for _,entry in ipairs(ok and type(hL)=="table"and hL or{})do
local jv=false
for _,id in ipairs(entry.who or{})do
if keep[id]then jv=true end
end
if not jv and type(entry.keys)=="table"and#entry.keys>0 then
local at=tonumber(entry.at)or 0
if type(entry.who)=="table"then at=math.max(at,G.seen_of(entry.who))end
mine[#mine+1]={keys=entry.keys,at=at,
first=tostring(entry.keys[1]),rank=p_,
gone=entry.gone,rewrite=entry.rewrite}
end
end
table.sort(mine,function(a,b)
if a.at~=b.at then return a.at<b.at end
return a.first<b.first
end)
for _,entry in ipairs(mine)do gn[#gn+1]=entry end
end
aH.job={queue=gn,entry=1,key=1,freed=0,keysFreed=0,
byRank={},
target=math.floor(G.MAX_KEYS*G.TIDY_TO)}
return#gn
end
function G.tidy_before_tournament()
return G.start_tidy(G.TIDY_TOURNEY_AT)
end
G.TIDY_NOTHING="nothing - all of it is in use"
local function hx(pg)
local parts={}
for p0,category in ipairs(G.TIDY_ORDER)do
local n=pg.byRank[p0]
if n~=nil and n>0 then
parts[#parts+1]=tostring(n).." "..category.name
end
end
local mK=#parts>0 and table.concat(parts,", ")or G.TIDY_NOTHING
pg.said=mK
local nothing=#parts==0
if nothing and G.tidyFullSaid then return end
G.tidyFullSaid=nothing or nil
if G.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("Tidied the save file: freed @",mK))
end
if nothing and G.is_host()then
G.chat(OF.lang.t("Save file is full and nothing could be cleared - see /ofdiag"),"warn")
end
end
function G.tidy_reading()
local ph=G.lastTidy
if ph==nil then return nil end
return tostring(G.storage_keys()).." of "..tostring(G.MAX_KEYS)
.." keys   last tidy freed "..tostring(ph.said or G.TIDY_NOTHING)
end
function G.tidy_remove(key)
if OF.store.trim~=nil then return OF.store.trim(OF.store.remove,key)end
return OF.store.remove(key)
end
function G.tidy_step()
local a9=aH.job
if a9==nil then return 0 end
local removed=0
while removed<G.TIDY_PER_FRAME do
local entry=a9.queue[a9.entry]
if entry==nil or(a9.key==1 and G.storage_keys()<=a9.target)then
aH.job=nil
G.lastTidy=a9
hx(a9)
return removed
end
local key=entry.keys[a9.key]
if key~=nil then
G.drop_pending(key)
local keep=type(entry.rewrite)=="table"and entry.rewrite[key]or nil
if keep~=nil then
G.store(key,keep)
elseif G.tidy_remove(key)then
a9.keysFreed=a9.keysFreed+1
end
removed=removed+1
a9.key=a9.key+1
end
if entry.keys[a9.key]==nil then
if type(entry.gone)=="function"then pcall(entry.gone)end
a9.byRank[entry.rank]=(a9.byRank[entry.rank]or 0)+1
a9.freed=a9.freed+1
a9.entry,a9.key=a9.entry+1,1
end
end
return removed
end
function G.tidy_frame(taken)
if OF.store.on_fs()then return 0 end
if aH.job~=nil then
if taken then return 0 end
return G.tidy_step()
end
if not aH.check then return 0 end
aH.check=false
G.start_tidy(G.TIDY_AT)
return 0
end
local hM={}
local da=-1
local snapshot=nil
local cS={}
local f2=OF.store.engine.load_all
local function hN()
if snapshot~=nil and da==ae then return snapshot end
if type(f2)~="function"then return nil end
local all=f2()
if all==nil then return nil end
snapshot=all
da=ae
cS={}
G.storageCopies=(G.storageCopies or 0)+1
return snapshot
end
local function dj(key)
local all=hN()
if all==nil then return nil,false end
local kk=cS[key]
if kk~=nil then
if kk==hM then return nil,true end
return kk,true
end
local raw=all[key]
if raw==nil or raw==""then
cS[key]=hM
return nil,true
end
local text=string.sub(raw,1,1023)
cS[key]=text
return text,true
end
local function gU()
if G.cachedReaders then return end
G.cachedReaders=true
local E=OF.store.engine
local cT=E.load
local a1=E.load_integer
local bh=E.load_number
local cU=E.load_bool
local b5=E.exists
local bW=E.load_all
local hO=OF.store.ini
if type(cT)=="function"then
hO.load=function(key,...)
local k5=select("#",...)
local fallback=...
if type(key)~="string"or k5>1
or(k5==1 and type(fallback)~="string")then
return cT(key,...)
end
local text,mL=dj(key)
if not mL then return cT(key,...)end
if text~=nil then return text end
return fallback
end
end
if type(a1)=="function"then
hO.load_integer=function(key,...)
local k6=select("#",...)
local fallback=...
if type(key)~="string"or k6>1
or(k6==1 and type(fallback)~="number"
and type(fallback)~="boolean")then
return a1(key,...)
end
local text,mM=dj(key)
if not mM then return a1(key,...)end
if text==nil then return fallback end
local number=tonumber(text)
if number==nil then return a1(key,...)end
return math.floor(number)
end
end
if type(bh)=="function"then
hO.load_number=function(key,...)
local k7=select("#",...)
local fallback=...
if type(key)~="string"or k7>1
or(k7==1 and type(fallback)~="number"
and type(fallback)~="boolean")then
return bh(key,...)
end
local text,mN=dj(key)
if not mN then return bh(key,...)end
if text==nil then return fallback end
local number=tonumber(text)
if number==nil then return bh(key,...)end
return number
end
end
if type(cU)=="function"then
hO.load_bool=function(key,...)
local k8=select("#",...)
local fallback=...
if type(key)~="string"or k8>1
or(k8==1 and type(fallback)~="boolean")then
return cU(key,...)
end
local text,mO=dj(key)
if not mO then return cU(key,...)end
if text==nil then return fallback end
return text=="true"
end
end
if type(bW)=="function"then
hO.load_all=function(...)
if select("#",...)~=0 then return bW(...)end
local all=hN()
if all==nil then return bW()end
local out={}
for key,text in pairs(all)do out[key]=text end
G.storageCopies=(G.storageCopies or 0)+1
return out
end
end
if type(b5)=="function"then
hO.exists=function(key,...)
if type(key)~="string"or select("#",...)~=0 then
return b5(key,...)
end
local text,mP=dj(key)
if not mP then return b5(key)end
return text~=nil
end
end
end
gU()
G.storageCopies=G.storageCopies or 0
function G.storage_copies()
return G.storageCopies or 0
end
function G.write_frame()
local taken=(G.flush_storage(false)or 0)>0
local hP=G.bulk_frame(taken)
if type(hP)=="number"and hP>0 then taken=true end
local jw=G.tidy_frame(taken)
if type(jw)=="number"and jw>0 then taken=true end
return taken
end
hook_event(HOOK_UPDATE,function()
if aw>0 then aw=aw-1 end
G.write_frame()
OF.fsb.frame()
G.storage_warn_frame()
G.tick_frame()
G.sweep_stale_rows()
G.chat_flush()
G.camera_behind_update()
G.round_meter_step()
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
G.flush_storage(true);G.bulk_flush();OF.store.level()
if G.asks(OF.keep,"restored")and not OF.keep.restored.room and G.is_host()
and G.asks(OF.keep,"restore")then
pcall(OF.keep.restore,"room")
end
if G.asks(OF.texedit,"prime")then pcall(OF.texedit.prime)end
if G.asks(OF.texshuffle,"prime")then pcall(OF.texshuffle.prime)end
end)
hook_event(HOOK_ON_EXIT,function()G.flush_storage(true);G.bulk_flush();OF.store.exit()end)
local function bs(key,text)
if OF.store.load==nil then return false end
return G.stored(key)==text
end
G.storeWrites=G.storeWrites or 0
do
local J={files={},ready=false,tried=false,dead=false,
dirty=false,still=0,left={},drop=nil,dropAt=1,
moved=0,warned={}}
G.bulkStore=J
G.BULK_FORM="ofbulk1"
G.BULK_SAVE_AFTER=90
G.BULK_DROP_PER_FRAME=2
G.RANK_ASIDE_PREFIX="rankaside_"
G.SEEN_PREFIX="seen_"
function G.bulk_path(key)
return OF.store.big_path(key)
end
function J.quiet(p1)
local hide=G.binding("mod_fs_hide_errors")
if hide~=nil then pcall(hide,true)end
local ok,result=pcall(p1)
if hide~=nil then pcall(hide,false)end
if not ok then return nil end
return result
end
function J.fs(make)
local get=G.binding("mod_fs_get")
if get==nil then return nil end
local ri=J.quiet(function()return get()end)
if ri~=nil or not make then return ri end
local f3=G.binding("mod_fs_get_last_error")
local pi=f3~=nil and J.quiet(function()return f3()end)or nil
if type(pi)=="string"and pi~=""then return nil end
local jx=G.binding("mod_fs_create")
if jx==nil then return nil end
return J.quiet(function()return jx()end)
end
function J.escape(text)
return(string.gsub(tostring(text),"[\\\n\t\r]",function(c)
if c=="\\"then return"\\\\"elseif c=="\n"then return"\\n"
elseif c=="\t"then return"\\t"end
return"\\r"
end))
end
function J.unescape(text)
return(string.gsub(text,"\\(.)",function(c)
if c=="n"then return"\n"elseif c=="t"then return"\t"
elseif c=="r"then return"\r"end
return c
end))
end
function J.parse(text)
local map={}
if type(text)~="string"then return map end
local first=true
for line in string.gmatch(text.."\n","([^\n]*)\n")do
if first then
if line~=G.BULK_FORM then return map end
first=false
elseif line~=""then
local key,value=string.match(line,"^([^\t]+)\t(.*)$")
if key~=nil then map[key]=J.unescape(value)end
end
end
return map
end
function J.read(ss,path)
local file=J.quiet(function()return ss:get_file(path)end)
if file==nil then return nil end
J.quiet(function()return file:set_text_mode(true)end)
J.quiet(function()return file:rewind()end)
local text=J.quiet(function()return file:read_string()end)
return J.parse(text)
end
function J.file(path)
local f=J.files[path]
if f~=nil then return f end
local rj=J.fs(false)
f={path=path,map=(rj~=nil and J.read(rj,path))or{},dirty=false}
J.files[path]=f
return f
end
function J.serialize(map)
local keys={}
for key in pairs(map)do keys[#keys+1]=key end
if#keys==0 then return nil end
table.sort(keys)
local out={G.BULK_FORM}
for _,key in ipairs(keys)do out[#out+1]=key.."\t"..J.escape(map[key])end
return table.concat(out,"\n").."\n"
end
function J.write_files(oj)
local wrote=nil
for path,f in pairs(J.files)do
if f.dirty then
local text=J.serialize(f.map)
if text==nil then
if J.quiet(function()return oj:get_file(path)end)~=nil then
J.quiet(function()return oj:delete_file(path)end)
end
else
local file=J.quiet(function()return oj:get_file(path)end)
if file==nil then file=J.quiet(function()return oj:create_file(path,true)end)end
if file==nil then return false end
J.quiet(function()return file:set_text_mode(true)end)
J.quiet(function()return file:rewind()end)
local size=tonumber(file.size)or 0
if size>0 then J.quiet(function()return file:erase(size)end)end
J.quiet(function()return file:rewind()end)
if J.quiet(function()return file:write_string(text)end)~=true then return false end
end
f.dirty=false
wrote=true
end
end
J.dirty=false
return wrote
end
function J.write(su)
if J.write_files(su)==false then return false end
OF.fsb.mark("bulk")
return OF.fsb.save("bulk",true)
end
OF.fsb.register("bulk",function(sv)
if not J.ready or not J.dirty then return nil end
return J.write_files(sv)
end,nil,function()
if J.ready then J.spill()end
end)
function J.spill()
J.ready,J.dead=false,true
for _,f in pairs(J.files)do
for key,value in pairs(f.map)do G.store_soon(key,value)end
end
J.files={}
if G.asks(OF.notify,"show")then
OF.notify.show("File storage would not save - builds stay in the save file","warn",8)
end
end
function J.begin()
J.tried=true
local p2=J.fs(true)
if p2==nil then return 0 end
local all=G.stored_all()or{}
local keys={}
for key,value in pairs(all)do
local path=G.bulk_path(key)
if path~=nil then
local f=J.file(path)
local text=tostring(value)
if f.map[key]~=text then
f.map[key]=text
f.dirty=true
J.dirty=true
end
keys[#keys+1]=key
end
end
if J.dirty then
if not J.write(p2)then
J.files,J.dead={},true
return 0
end
local back={}
for _,key in ipairs(keys)do
local path=G.bulk_path(key)
if back[path]==nil then back[path]=J.read(p2,path)or{}end
if back[path][key]~=tostring(all[key])then
J.files,J.dead={},true
return 0
end
end
end
table.sort(keys)
for _,key in ipairs(keys)do
G.drop_pending(key)
J.left[key]=true
end
J.drop,J.dropAt,J.moved=keys,1,#keys
J.ready=true
return#keys
end
function J.unleave(key)
if not J.left[key]then return end
J.left[key]=nil
if OF.store.remove~=nil then OF.store.remove(key)end
end
function G.bulk_ready()
return J.ready==true or OF.store.on_fs()
end
function G.bulk_routes(key)
return J.ready and G.bulk_path(key)~=nil
end
function G.bulk_get(key)
return J.file(G.bulk_path(key)).map[key]
end
function G.bulk_remove(key)
J.unleave(key)
local f=J.file(G.bulk_path(key))
if f.map[key]~=nil then
f.map[key]=nil
f.dirty,J.dirty,J.still=true,true,0
OF.fsb.mark("bulk")
end
return true
end
function G.bulk_set(key,text)
local f=J.file(G.bulk_path(key))
J.unleave(key)
if f.map[key]==text then return true end
f.map[key]=text
f.dirty,J.dirty,J.still=true,true,0
OF.fsb.mark("bulk")
return true
end
function G.bulk_flush()
if not J.ready or not J.dirty then return false end
local rk=J.fs(true)
if rk==nil or J.write_files(rk)==false then
J.spill()
return false
end
OF.fsb.mark("bulk")
return true
end
function G.bulk_frame(taken)
if J.off then return G.seen_frame()end
if OF.store.on_fs()then
J.off,J.tried,J.ready=true,true,false
return
end
if not J.tried then
local ok=pcall(J.begin)
if not ok then J.files,J.ready,J.dead={},false,true end
return
end
local n=0
if J.drop~=nil and not taken then
while n<G.BULK_DROP_PER_FRAME and J.drop[J.dropAt]~=nil do
local key=J.drop[J.dropAt]
J.dropAt=J.dropAt+1
if J.left[key]then
J.left[key]=nil
if OF.store.remove~=nil then OF.store.remove(key)end
n=n+1
end
end
if J.drop[J.dropAt]==nil then J.drop=nil end
end
if J.ready then G.seen_frame()end
return n
end
function G.seen_of(who)
local best=0
if not G.bulk_ready()or type(who)~="table"then return 0 end
for _,id in ipairs(who)do
if id~=nil then
local at=tonumber(G.stored(G.storage_key(G.SEEN_PREFIX,id)))or 0
if at>best then best=at end
end
end
return best
end
function G.note_seen(id,now)
if not G.bulk_ready()or id==nil or now==nil or now<=0 then return false end
local key=G.storage_key(G.SEEN_PREFIX,id)
local had=tonumber(G.stored(key))or 0
if math.floor(had/86400)==math.floor(now/86400)then return false end
return G.store(key,string.format("%.0f",now))
end
G.SEEN_DONE="seen__dated"
function G.seen_frame()
if not G.is_host()then return end
local now=G.asks(OF.jail,"now")and OF.jail.now()or 0
if now<=0 then return end
J.seenTick=(J.seenTick or 0)-1
if J.seenTick>0 then return end
J.seenTick=300
if G.stored(G.SEEN_DONE)==nil then
for _,category in ipairs(G.TIDY_ORDER)do
local ok,hQ=pcall(category.from)
for _,entry in ipairs(ok and type(hQ)=="table"and hQ or{})do
if(tonumber(entry.at)or 0)<=0 and type(entry.who)=="table"
and G.seen_of(entry.who)<=0 then
for _,id in ipairs(entry.who)do G.note_seen(id,now)end
end
end
end
G.store(G.SEEN_DONE,string.format("%.0f",now))
end
for _,entry in ipairs(G.connected_players())do
local lV,named=G.player_identities(entry.localIndex)
G.note_seen(lV,now)
G.note_seen(named,now)
end
local lW,named=G.player_identities(0)
G.note_seen(lW,now)
G.note_seen(named,now)
end
G.FS_MAX_BYTES=0x2000000
G.FS_MAX_FILES=0x200
G.STORAGE_WARN_AT=0.80
function G.storage_gauge()
local g={keys=G.storage_keys(),maxKeys=G.MAX_KEYS,
bytes=0,maxBytes=G.FS_MAX_BYTES,files=0,maxFiles=G.FS_MAX_FILES,
fs=false,moved=J.moved or 0}
local p3=J.fs(false)
if p3~=nil then
g.fs=true
g.bytes=tonumber(J.quiet(function()return p3.totalSize end))or 0
g.files=tonumber(J.quiet(function()return p3.numFiles end))or 0
end
g.keyShare=g.keys/g.maxKeys
g.store=OF.store.on_fs()
if g.store then g.keyShare=0 end
g.byteShare=g.bytes/g.maxBytes
g.fileShare=g.files/g.maxFiles
return g
end
function G.storage_mb(bytes)
local p4=(tonumber(bytes)or 0)/1048576
if p4>0 and p4<0.1 then return"0.1"end
return string.format("%.1f",p4)
end
function G.storage_warn_frame()
J.tick=(J.tick or 0)+1
if J.tick<300 then return false end
J.tick=0
if not G.asks(OF.notify,"show")then return false end
local g=G.storage_gauge()
local kl=false
if g.keyShare>=G.STORAGE_WARN_AT and not J.warned.keys then
J.warned.keys=true
OF.notify.show("The save file holds @ of @ keys - see Control, Reset","warn",8,
tostring(g.keys),tostring(g.maxKeys))
kl=true
end
if g.fs and(g.byteShare>=G.STORAGE_WARN_AT or g.fileShare>=G.STORAGE_WARN_AT)
and not J.warned.fs then
J.warned.fs=true
OF.notify.show("The mod's file storage holds @ of 32 MB - see Control, Reset","warn",8,
G.storage_mb(g.bytes))
kl=true
end
return kl
end
end
local function cG()
if OF.store.on_fs()then return end
G.storeWrites=G.storeWrites+1
end
function G.store(key,value)
local text=G.storage_value(value)
if text==""then return G.clear(key)end
if G.bulk_routes(key)then G.drop_pending(key);return G.bulk_set(key,text)end
if bs(key,text)then return true end
G.drop_pending(key)
cG()
local ok=OF.store.save(key,text)
if not ok then aG(key)end
return ok
end
local P={byKey={},order={},count=0}
function G.storage_pending()
return P.count
end
function G.forget_pending()
local lX=P.count
P.byKey,P.order,P.count={},{},0
return lX
end
function G.drop_pending(key)
if P.byKey[key]==nil then return false end
P.byKey[key]=nil
P.count=P.count-1
return true
end
function G.stored(key,default)
if G.bulk_routes(key)then
local mQ=G.bulk_get(key)
if mQ==nil then return default end
return mQ
end
local jy=P.byKey[key]
if jy~=nil then return jy end
if default==nil then return OF.store.load(key)end
return OF.store.load(key,default)
end
function G.stored_integer(key,default)
if G.bulk_routes(key)then
local mR=G.bulk_get(key)
if mR==nil then return default or 0 end
return math.floor(tonumber(mR)or 0)
end
local jz=P.byKey[key]
if jz~=nil then return math.floor(tonumber(jz)or 0)end
return OF.store.load_integer(key,default or 0)
end
function G.stored_all()
local all=OF.store.load_all()
if all==nil then return nil end
local out={}
for key,text in pairs(all)do out[key]=text end
for key,text in pairs(P.byKey)do out[key]=text end
return out
end
function G.store_soon(key,value)
local text=G.storage_value(value)
if text==""then return G.clear(key)end
if G.bulk_routes(key)then return G.bulk_set(key,text)end
if OF.store.on_fs()then
G.store(key,text)
return true
end
if G.stored(key)==text then return true end
if P.byKey[key]==nil then
P.count=P.count+1
table.insert(P.order,key)
end
P.byKey[key]=text
return true
end
function G.store_soon_integer(key,value)
return G.store_soon(key,tostring(math.floor(tonumber(value)or 0)))
end
function G.storage_busy()
local mS=G.bulkStore
return P.count>0 or aH.job~=nil or(mS~=nil and mS.drop~=nil)
end
function G.flush_storage(everything)
local wrote=0
while#P.order>0 do
local key=table.remove(P.order,1)
local text=P.byKey[key]
if text~=nil then
P.byKey[key]=nil
P.count=P.count-1
cG()
if not OF.store.save(key,text)then aG(key)end
wrote=wrote+1
if not everything then return wrote end
end
end
return wrote
end
local bL=256
function G.publish_to(ah,key,value)
if ah==nil then return false end
if value~=value then return false end
if type(value)=="string"then
if value==""then
if OF.wireWatch then
local was=ah[key]
ah[key]=nil
OF.note_sync(key,was~=nil)
if OF.syncaudit_note then OF.syncaudit_note(ah,key,nil)end
return true
end
ah[key]=nil
if OF.syncaudit_note then OF.syncaudit_note(ah,key,nil)end
return true
end
if#value>bL then
G.chat("Too much to send in '"..tostring(key)
.."' ("..#value.." characters, "..bL.." is the limit).","warn")
return false
end
end
if ah[key]==value then
if OF.wireWatch then OF.note_sync(key,false,value)end
return true
end
if OF.wireWatch then
local was=ah[key]
ah[key]=value
OF.note_sync(key,was~=value,value)
if OF.syncaudit_note then OF.syncaudit_note(ah,key,value)end
return true
end
ah[key]=value
if OF.syncaudit_note then OF.syncaudit_note(ah,key,value)end
return true
end
G.publishHeld=nil
function G.publish(key,value)
local km=G.publishHeld
if km~=nil then
km[#km+1]={key=key,value=value}
return true
end
local guard=OF.guard
local hR=guard~=nil and guard.remember~=nil
local was
if hR then
was=guard.truth[key]
if value==""then
guard.remember(key,nil)
else
guard.remember(key,value)
end
end
local ok=G.publish_to(gGlobalSyncTable,key,value)
if hR then
if not ok then guard.remember(key,was)end
if ok then guard.begin(key)end
end
return ok
end
function G.chunk_parts(parts,width)
local gV,current={},""
for _,piece in ipairs(parts)do
if#piece>width then return nil end
if#current+#piece>width then
table.insert(gV,current)
current=""
end
current=current..piece
end
if current~=""then table.insert(gV,current)end
return gV
end
do
local eZ=setmetatable({},{__mode="k"})
local hS=setmetatable({},{__mode="k"})
function G.joined(keys,p5,to)
local first,found,bt,ip=nil,0,eZ[keys],false
for index=1,#keys do
local key=keys[index]
local piece=gGlobalSyncTable[key]
if key==p5 then piece=to end
if type(piece)~="string"or piece==""then break end
found=found+1
if found==1 then
first=piece
elseif bt==nil then
bt={first}
eZ[keys]=bt
ip=true
end
if bt~=nil and bt[found]~=piece then
bt[found]=piece
ip=true
end
end
if found<=1 then
if bt~=nil then bt.n=found end
if found==0 then return""end
return first
end
if ip or bt.n~=found then
bt.n=found
bt.glued=table.concat(bt,"",1,found)
end
return bt.glued
end
function G.joined_row(cV,keys)
local row=gPlayerSyncTable[cV]
if row==nil then return""end
local d0=hS[keys]
local first,found,bu,iq=nil,0,d0 and d0[cV],false
for index=1,#keys do
local piece=row[keys[index]]
if type(piece)~="string"or piece==""then break end
found=found+1
if found==1 then
first=piece
elseif bu==nil then
bu={first}
if d0==nil then
d0={}
hS[keys]=d0
end
d0[cV]=bu
iq=true
end
if bu~=nil and bu[found]~=piece then
bu[found]=piece
iq=true
end
end
if found<=1 then
if bu~=nil then bu.n=found end
if found==0 then return""end
return first
end
if iq or bu.n~=found then
bu.n=found
bu.glued=table.concat(bu,"",1,found)
end
return bu.glued
end
end
function G.pack_to_keys(list,row,e_,dl,dm,keys,width)
dm=dm or";"
e_=e_ or 12
dl=math.min(dl or 6,e_)
local at=e_
while true do
local parts={}
for _,entry in ipairs(list)do
table.insert(parts,row(entry,at)..dm)
end
local b6=G.chunk_parts(parts,width)
if b6~=nil and#b6<=#keys then
return b6,#parts,at
end
if at>dl then
at=at-1
else
while#parts>0 do
table.remove(parts)
b6=G.chunk_parts(parts,width)
if b6~=nil and#b6<=#keys then
return b6,#parts,at
end
end
return{},0,at
end
end
end
local bi=256
G.PACKET_BYTES_MAX=2500
G.PACKET_KEYS_MAX=200
function G.lnt_size(v)
local kind=type(v)
if kind=="number"or kind=="nil"then return kind=="nil"and 1 or 9 end
if kind=="boolean"then return 2 end
if kind=="string"then return 3+#v end
return 9
end
function G.packet_cost(data)
if type(data)~="table"then return 0,0 end
local bytes,keys=16,0
for k,v in pairs(data)do
keys=keys+1
bytes=bytes+G.lnt_size(k)+G.lnt_size(v)
end
return bytes,keys
end
function G.packet_fits(data)
local bytes,keys=G.packet_cost(data)
if bytes<=G.PACKET_BYTES_MAX and keys<=G.PACKET_KEYS_MAX then return true end
if OF.record_fault~=nil then
OF.record_fault("packet "..tostring(type(data)=="table"and data.ofp or"?"),
"not sent: "..bytes.." bytes, "..keys.." keys")
end
return false
end
G.packetTextMax=bi
local ck,eq={},{}
local cv=nil
function G.packet_last_dropped()return cv end
function G.packet_text_dropped(key)
if key==nil then
local n=0
for _,c in pairs(ck)do n=n+c end
return n
end
return ck[key]or 0
end
function G.packet_safe(data)
if type(data)~="table"then return data end
local d1=nil
cv=nil
for key,value in pairs(data)do
if type(value)=="string"then
if value==""then
data[key]=nil
elseif#value>bi then
data[key]=nil
ck[key]=(ck[key]or 0)+1
d1=d1==nil and tostring(key)or(d1..","..tostring(key))
if not eq[key]then
eq[key]=true
if log_to_console~=nil then
pcall(log_to_console,"Oldfart: packet field '"..tostring(key).."' was "
..tostring(#value).." characters, over the "..tostring(bi)
.." a packet carries - dropped")
end
end
end
end
end
cv=d1
return data
end
G.sendAllDirected=0
function G.send_all(data)
if OF.wireWatch then OF.note_packet(data~=nil and data.ofp or nil,data,true)end
if not G.packet_fits(data)then return false end
local mT=G.packet_safe(data)
if G.is_host()or G.coopnet()then
G.sendAllDirected=G.sendAllDirected+1
for i=1,MAX_PLAYERS-1 do
local rm=gNetworkPlayers[i]
if rm~=nil and rm.connected then network_send_to(i,true,mT)end
end
return true
end
network_send(true,mT)
return true
end
G.sendRoomSkipped=0
function G.send_room(data)
if not(G.is_host()or G.coopnet())or OF.traffic==nil
or type(OF.traffic.room_peers)~="function"then
return G.send_all(data)
end
if OF.wireWatch then OF.note_packet(data~=nil and data.ofp or nil,data,true)end
if not G.packet_fits(data)then return false end
local p6=G.packet_safe(data)
local k9=OF.traffic.room_peers(0)
for _,sA in ipairs(k9)do network_send_to(sA,true,p6)end
for i=1,MAX_PLAYERS-1 do
local rn=gNetworkPlayers[i]
if rn~=nil and rn.connected then G.sendRoomSkipped=G.sendRoomSkipped+1 end
end
G.sendRoomSkipped=G.sendRoomSkipped-#k9
return true
end
function G.unsettled_seats()
if not G.is_host()or OF.pass==nil or type(OF.pass.confirmed)~="function"then return nil end
local skip=nil
for ro=1,MAX_PLAYERS-1 do
local p7=gNetworkPlayers[ro]
if p7~=nil and p7.connected and not OF.pass.confirmed(p7.globalIndex)then
skip=skip or{}
skip[ro]=true
end
end
return skip
end
function G.send_all_unreliable(data)
if OF.wireWatch then OF.note_packet(data~=nil and data.ofp or nil,data,true)end
if not G.packet_fits(data)then return false end
local skip=G.unsettled_seats()
if skip==nil then
network_send(false,G.packet_safe(data))
return true
end
local p8=G.packet_safe(data)
for p9=1,MAX_PLAYERS-1 do
local rp=gNetworkPlayers[p9]
if rp~=nil and rp.connected and not skip[p9]then network_send_to(p9,false,p8)end
end
return true
end
function G.send_area_unreliable(data)
if not G.packet_fits(data)then return false,0 end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return false,0 end
local here,away={},0
local skip=G.unsettled_seats()
for qa=1,MAX_PLAYERS-1 do
local qb=gNetworkPlayers[qa]
if qb~=nil and qb.connected then
if G.same_place(qb,me)and not(skip~=nil and skip[qa])then
here[#here+1]=qa
else
away=away+1
end
end
end
if#here==0 then return true,0 end
local mU=G.packet_safe(data)
if away==0 then
if OF.wireWatch then OF.note_packet(data.ofp,data,true)end
network_send(false,mU)
return true,#here
end
for _,sB in ipairs(here)do
if OF.wireWatch then OF.note_packet(data.ofp,data)end
network_send_to(sB,false,mU)
end
return true,#here
end
function G.send_raw(bX,data)
if bX==nil then return false end
if bX<=0 or bX>=MAX_PLAYERS then return false end
data.from=network_global_index_from_local(0)
if OF.wireWatch then OF.note_packet(data.ofp,data)end
if not G.packet_fits(data)then return false end
network_send_to(bX,true,G.packet_safe(data))
return true
end
function G.tell_all(data)
if not G.is_host()then return false end
local kn=0
for _,entry in ipairs(G.connected_players())do
if entry.localIndex>0 then
local copy={}
for key,value in pairs(data)do copy[key]=value end
if G.send_to_player(entry.localIndex,copy)then kn=kn+1 end
end
end
return true,kn
end
G.sendAllStamped=0
G.PASS_STAND_IN=string.rep("0",24)
function G.send_all_stamped(data,jA)
if type(data)~="table"or not G.is_host()then return false,0,0 end
local d2={}
for key,value in pairs(data)do d2[key]=value end
d2.from,d2.pk,d2.es=0,G.PASS_STAND_IN,0
local bytes,keys=G.packet_cost(d2)
if bytes>G.PACKET_BYTES_MAX or keys>G.PACKET_KEYS_MAX then
return G.packet_fits(d2),0,0
end
G.sendAllStamped=G.sendAllStamped+1
local ko,kp=0,0
for _,entry in ipairs(G.connected_players())do
local i=entry.localIndex
if i>0 and(jA==nil or network_global_index_from_local(i)~=jA)then
local copy={}
for key,value in pairs(data)do copy[key]=value end
if G.send_to_player(i,copy)then ko=ko+1 else kp=kp+1 end
end
end
return true,ko,kp
end
function G.from_host(data)
if type(data)~="table"then return false end
if G.is_host()then return false end
if not G.asks(OF.pass,"is_mine")then return false end
return OF.pass.is_mine(data.pk)
end
function G.from_host_effect(data)
if type(data)~="table"then return false end
if G.is_host()then return false end
if G.from_host(data)then return true end
if G.asks(OF.pass,"settled")and OF.pass.settled()then return false end
return data.from==0
end
function G.may_act_on(ol,target)
if target==nil then
return false,"They have left the lobby."
end
if G.is_host_player(target)then
return false,"The host is not somebody you can do that to."
end
if OF.perms.shield(target)>=OF.perms.tier(ol)then
if OF.util.asks(OF.perms,"is_shielded")and OF.perms.is_shielded(target)then
return false,"The host has put them out of a moderator's reach."
end
return false,"They are your rank or above it."
end
return true
end
function G.may_touch(om,target)
local may,why=G.may_act_on(om,target)
if not may then return may,why end
if OF.util.asks(OF.cabinet,"protected")and OF.cabinet.protected(target)then
return false,"They are playing at a cabinet - nothing reaches them there."
end
return true
end
function G.tell_asker(er,why)
if er==nil or why==nil then return false end
if not OF.util.asks(OF.notify,"send_to")then return false end
OF.notify.send_to(er,"@","bad",5,tostring(why))
return true
end
function G.not_asked(data,why)
if type(OF.packet_refuse)=="function"and type(data)=="table"and type(data.ofp)=="string"then
OF.packet_refuse(data.ofp,why)
end
return nil
end
function G.asked_by(data)
if type(data)~="table"then return nil end
if not G.is_host()then return nil end
if not G.asks(OF.pass,"owner")then return G.not_asked(data,"no pass")end
local cw=OF.pass.owner(data.pk)
if cw==nil then return G.not_asked(data,"pass unknown")end
local cW=G.local_from_global(cw)
if cW==nil then return G.not_asked(data,"sender gone")end
if G.asks(OF.actionlog,"behalf")then
local rq=gNetworkPlayers[cW]
if rq~=nil then OF.actionlog.behalf(rq.name)end
end
return cW,cw
end
function G.send_to_host(data,ir)
if G.is_host()then return false end
local qc=G.local_from_global(0)
if qc==nil or qc<=0 then return false end
data.from=network_global_index_from_local(0)
if G.asks(OF.pass,"mine")then data.pk=OF.pass.mine()end
if OF.wireWatch then OF.note_packet(data.ofp,data)end
if not G.packet_fits(data)then return false end
network_send_to(qc,ir~=true,G.packet_safe(data))
return true
end
function G.send_anonymous(data)
if G.is_host()then return false end
local qd=G.local_from_global(0)
if qd==nil or qd<=0 then return false end
if OF.wireWatch then OF.note_packet(data~=nil and data.ofp or nil,data)end
if not G.packet_fits(data)then return false end
network_send_to(qd,true,G.packet_safe(data))
return true
end
function G.send_to_player(aV,data,bY,mV)
if aV==nil then return false end
if aV<=0 or aV>=MAX_PLAYERS then return false end
data.from=network_global_index_from_local(0)
if mV~=nil and mV.plain==true then
if OF.wireWatch then OF.note_packet(data.ofp,data)end
if not G.packet_fits(data)then return false end
network_send_to(aV,bY~=true,G.packet_safe(data))
return true
end
local gW=nil
if G.is_host()and G.asks(OF.pass,"of")then
local cx=network_global_index_from_local(aV)
data.pk=OF.pass.of(cx)
if data.pk==nil then
if bY==true then return false end
OF.pass.hold(cx,data)
return false,"They are still arriving - it will reach them."
end
if bY~=true and G.asks(OF.net,"note_event")then
data.es=OF.net.event_serial()
gW=cx
end
end
if OF.wireWatch then OF.note_packet(data.ofp,data)end
if not G.packet_fits(data)then return false end
network_send_to(aV,bY~=true,G.packet_safe(data))
if gW~=nil then OF.net.note_event(gW,data)end
return true
end
function G.publish_row(bj,key,value)
if bj==0 and OF.output_muted~=nil and OF.output_muted("restore")then
local own=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
if own==nil or own[key]~=value then return false end
end
if key=="ofScore"and value~=G.PLAYER_ROW_DEFAULTS.ofScore
and G.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()then
local oo=OF.groups
local kq=true
if oo~=nil and type(oo.round_here)=="function"and type(oo.of)=="function"then
if bj==0 then
kq=oo.round_here(true)==true
elseif oo.of(bj)==oo.FREE and type(oo.has_list)=="function"and oo.has_list(oo.MODE)then
kq=false
end
end
if kq then return false end
end
local before=nil
if bj==0 and not G.viewSwapped
and OF.util.asks(OF.guard,"remember_mine")then
if OF.util.asks(OF.guard,"mine_before")then before=OF.guard.mine_before(key)end
OF.guard.remember_mine(key,value)
end
local ok=G.publish_to(gPlayerSyncTable[bj],key,value)
if ok==false and before~=nil and OF.util.asks(OF.guard,"mine_undo")then
OF.guard.mine_undo(key,before)
end
return ok
end
function G.publish_limit()
return bL
end
G.STORE_MAX=1023
function G.pack_rows(rows,dn,iu)
dn=dn or";"
iu=iu or bL
local gX=""
local used=0
for _,row in ipairs(rows)do
local candidate=(used==0)and row or(gX..dn..row)
if#candidate>iu then break end
gX=candidate
used=used+1
end
return gX,used
end
G.WIRE_WIDE=240
function G.fit_tail(pieces,cl,iv)
cl=cl or";"
iv=iv or G.WIRE_WIDE
local first,used=#pieces+1,0
for index=#pieces,1,-1 do
local add=#tostring(pieces[index])+((first<=#pieces)and#cl or 0)
if used+add>iv then break end
used,first=used+add,index
end
local kept={}
for index=first,#pieces do kept[#kept+1]=tostring(pieces[index])end
return table.concat(kept,cl),#kept
end
function G.pack_to_fit(list,row,e0,dp,jB,oq)
e0=e0 or 12
dp=math.min(dp or 6,e0)
local width=e0
while true do
local parts={}
for _,entry in ipairs(list)do
table.insert(parts,row(entry,width))
end
local mW,used=G.pack_rows(parts,jB,oq)
if used>=#list or width<=dp then
return mW,used,width
end
width=width-1
end
end
function G.clear(key)
G.drop_pending(key)
if G.bulk_routes(key)then return G.bulk_remove(key)end
cG()
if OF.store.remove(key)then return true end
if not OF.store.exists(key)then return true end
aG(key)
return false
end
function G.store_integer(key,value)
if G.bulk_routes(key)then return G.store(key,tostring(math.floor(value or 0)))end
if bs(key,tostring(math.floor(value or 0)))then return true end
G.drop_pending(key)
cG()
local ok=OF.store.save_integer(key,value)
if not ok then aG(key)end
return ok
end
function G.store_bool(key,value)
if G.bulk_routes(key)then return G.store(key,value and"true"or"false")end
if bs(key,value and"true"or"false")then return true end
G.drop_pending(key)
cG()
local ok=OF.store.save_bool(key,value)
if not ok then aG(key)end
return ok
end
function G.migrate_storage_keys()
if OF.store.load_all==nil then return 0 end
local all=OF.store.load_all()
if all==nil then return 0 end
local hT={}
for key,value in pairs(all)do
if string.find(key,"%%")~=nil then
local jC,id=string.match(key,"^(%w+_)(.*)$")
if jC~=nil then
local lY=G.storage_escape(G.storage_unescape(id))==id
local iw=jC..G.storage_escape(id)
if not lY and iw~=key and all[iw]==nil then
hT[key]={key=iw,value=value}
end
end
end
end
local count=0
for old,entry in pairs(hT)do
OF.store.save(entry.key,tostring(entry.value))
OF.store.remove(old)
count=count+1
end
return count
end
G.migrate_storage_keys()
G.PLAYER_ROW_DEFAULTS={
ofTier=nil,
ofMuted=false,
ofJailed="",
ofNoRace=false,
ofNoRun=false,
ofSpectating=false,
ofArmsHud="",
ofGunDrop="",
ofGunTake="",
ofRole="",
ofScore=0,
ofChips=0,
ofTitle=0,
ofBadge=0,
ofGmTime=0,
ofHpGrab=0,
ofSplits="",
ofBrHit=0,
ofRunTime=0,
ofRunGot=0,
ofRunMine="",
ofRunSide=0,
ofRunPick=0,
ofSplitGot=0,
ofCheats="",
ofCheats2="",
ofCheats3="",
ofCheats4="",
ofCheats5="",
ofKoPct=0,
ofKoKOs=0,
ofKoFall="",
ofKoGrab=0,
ofKoUse="",
ofKoShare="",
ofKoRev="",
ofShotFar=0,
ofGmBlastPress=0,
ofCapeSpin=0,
ofTeam="",
ofVoted="",
ofIdle=false,
ofInMenu=false,
ofPicking=false,
ofSteerYaw="",
ofChar=0,
ofHsFresh=false,
ofHsFrozen=false,
ofMhDied=0,
ofMhCard="",
ofTcFx=0,
ofForgeSize="",
ofCostume="",
ofMyShape="",
ofCrownGave=0,
ofCrownDied=0,
ofBingoMarks=0,
ofEmote=0,
ofHold="",
ofHeld="",
ofPerch="",
ofScale=1.0,
ofUnseen=false,
ofTasPlay=false,
ofClones=0,
ofClonesGone=0,
ofInvisible=0,
ofCoinSpill=0,
ofStill=false,
ofFacing=false,
ofPresses=0,
ofForgeReach="",
ofForgeMoved="",
ofForgeLook="",
ofForgeTint="",
ofForgeTint2="",
ofFrBox="",
ofFxBln="",
ofDoorMine="",
ofHat="",
ofPet="",
ofPetName="",
ofPossess="",
ofWorn="",
ofSpotsClaim=0,
ofBonusTook="",
ofRollAim=0,
ofHpGrabAt=1,
ofBankHeld=0,
ofRcState="",
ofDhState="",
ofNwOut="",
ofOrb="",
ofOrbFed="",
ofCoil="",
ofCoilHit="",
ofOrbBite="",
ofCoilCut="",
ofPatch="",
ofPatchHit="",
ofNwHit="",
ofBb="",
ofBbClaim="",
ofMpHit="",
ofMpMole="",
ofLsBet="",
ofCkBet="",
ofGtVote=0,
ofIrStar=0,
ofTtCur="",
ofTlMe="",
ofSbMe="",
ofTwMe="",
ofLink=0,
ofAct=0,
ofSgSwing="0 0 0 0 0 0 0",
ofSgHit="0 0",
ofSgLives=0,
ofNbHp="100 -1",
ofNbGun="0 0 0",
ofNbTake=0,
ofGfBall="",
ofFkOn="",
ofFkMelt="",
ofFkLook="",
ofDown=0,
ofGmDeaths=0,
ofTrans=0,
ofSqV="",
ofFrStack=0,
ofFrBoom=0,
ofBountyAt="",
ofBountyTo=-1,
ofBountySeq=0,
ofHzLife="",
ofBalAt="",
ofBalFound="",
ofPhProp=0,
ofPhLift=0,
ofOitcKills=0,
ofRktBlast="",
ofRktGrab=0,
ofRktShot="",
ofRktDownBy="",
ofCrHeld=false,
ofFtIce=0,
ofFrStack=0,
ofFrBoom=0,
ofCrownTo="",
ofRope="",
ofBond="",
ofCrew="",
ofTicks="",
ofPhoto=false,
ofMvPick=0,
ofSilverGot=0,
ofSbState="",
ofSbGrab="",
ofPermadead=false,
ofFbKick="",
ofVbHit="",
ofSsStat="",
ofSsDemo="",
ofChPose="",
ofChDecoy="",
ofBallRide="",
ofGlassRow=0,
ofGlassFell=0,
ofPanes="",
ofGdPos="",
ofFcCp="",
ofCrys="",
ofDfParry="0 0 0",
ofDfHit="0 0",
ofDfLives=0,
ofGravity=0,
ofSeatBack="",
ofAuLease="",
}
function G.clear_player_row(cX)
local row=gPlayerSyncTable[cX]
if row==nil then return end
G.forget_host_records(cX)
for key,value in pairs(G.PLAYER_ROW_DEFAULTS)do
local have=row[key]
if have~=nil and(have~=value or have=="")then
G.publish_row(cX,key,value)
end
end
row.ofTier=nil
end
function G.forget_host_records(e1)
if OF.util.asks(OF.ranks,"forget")then
OF.ranks.forget(e1)
end
if OF.util.asks(OF.jail,"forget_sentence")then
OF.jail.forget_sentence(e1)
end
end
local function dq(ix)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[ix]or nil
if row==nil then return false end
if row.ofTier~=nil then return true end
for key,value in pairs(G.PLAYER_ROW_DEFAULTS)do
local have=row[key]
if have~=nil and have~=value then return true end
end
return false
end
G.sweptRows=G.sweptRows or false
function G.sweep_stale_rows()
if G.sweptRows then return 0 end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil or me.connected~=true then return 0 end
G.sweptRows=true
if not G.is_host()then return 0 end
local iy=0
for i=1,(MAX_PLAYERS or 1)-1 do
local rs=gNetworkPlayers[i]
if(rs==nil or rs.connected~=true)and dq(i)then
G.clear_player_row(i)
iy=iy+1
end
end
return iy
end
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
if m==nil then return end
if not G.is_host()then return end
if m.playerIndex==0 then return end
if OF.wireWatch then OF.wire_mark("a player left")end
G.clear_player_row(m.playerIndex)
end)
local gY="ofTicks"
local eD=30
local db=8
local a4=5999
local cm=6
G.TICK_WIDEST=cm*(db+1+#tostring(a4))
+(cm-1)
local aC={}
local gZ={}
local hU={}
local g_={}
local dc=nil
local function dr(frames)
return math.ceil(frames/eD)
end
local function dt(name)
if type(name)~="string"then return false end
if#name<1 or#name>db then return false end
return string.match(name,"^%w+$")~=nil
end
local function jD(jE,qe)
local names={}
for name in pairs(jE)do table.insert(names,name)end
table.sort(names)
local parts={}
for _,name in ipairs(names)do
local seconds=dr(jE[name])
qe[name]=seconds
table.insert(parts,name..":"..seconds)
end
return table.concat(parts,";")
end
local function iz(text)
local out={}
if type(text)~="string"or text==""then return out end
local kept=0
for piece in string.gmatch(text,"[^;]+")do
local name,seconds=string.match(piece,"^(%w+):(%d+)$")
local value=tonumber(seconds)
if kept<cm and name~=nil and value~=nil
and dt(name)and value<=a4 then
out[name]=value
kept=kept+1
end
end
return out
end
local function b7()
local mine=aC[0]
local mX={}
local g0=(mine~=nil)and jD(mine,mX)or""
g_=mX
dc=(g0~="")and g0 or nil
G.publish_row(0,gY,g0)
end
function G.tick_row(name,seconds)
if not dt(name)then return false end
local mine=aC[0]
if mine==nil then
mine={}
aC[0]=mine
end
if seconds==nil then
if mine[name]==nil then return true end
mine[name]=nil
b7()
return true
end
if type(seconds)~="number"then return false end
if seconds~=seconds then return false end
if seconds<0 or seconds>a4 then return false end
if mine[name]==nil then
local live=0
for _ in pairs(mine)do live=live+1 end
if live>=cm then return false end
end
mine[name]=math.floor(seconds*eD)
b7()
return true
end
function G.row_ticks(iA,name)
local mY=aC[iA]
if mY==nil then return nil end
return mY[name]
end
function G.tick_frame()
for ao=0,MAX_PLAYERS-1 do
local row=gPlayerSyncTable[ao]
if ao~=0 and row~=nil then
local raw=row[gY]
if raw~=hU[ao]then
hU[ao]=raw
local mZ=iz(raw)
local iB=gZ[ao]or{}
local iC=aC[ao]or{}
for name,seconds in pairs(mZ)do
if iB[name]~=seconds then
iB[name]=seconds
iC[name]=seconds*eD
end
end
for name in pairs(iC)do
if mZ[name]==nil then
iC[name]=nil
iB[name]=nil
end
end
gZ[ao]=iB
aC[ao]=iC
end
end
local kr=aC[ao]
if kr~=nil then
for name,frames in pairs(kr)do
if frames>0 then kr[name]=frames-1 end
end
end
end
local mine=aC[0]
if mine==nil or dc==nil then return end
for name,frames in pairs(mine)do
if g_[name]~=dr(frames)then
b7()
return
end
end
end
G.missing=G.missing or{}
local gg={r=255,g=255,b=0}
function G.gold()
local value=OF.GOLD
if type(value)~="table"or value.r==nil then return gg end
return value
end
local function channel(value)
value=tonumber(value)
if value==nil then return 255 end
value=math.floor(value+0.5)
if value<0 then return 0 end
if value>255 then return 255 end
return value
end
local gh="\\#%02x%02x%02x\\"
function G.colour_escape(r,g,b)
return string.format(gh,channel(r),channel(g),channel(b))
end
function G.accent()
local ks=G.gold()
return G.colour_escape(ks.r,ks.g,ks.b)
end
local b8=OF.shadowed or{}
function G.binding(name)
local fn=b8[name]or _G[name]
if type(fn)=="function"then return fn end
G.missing[name]=true
return nil
end
function G.optional(name,fallback,...)
local fn=b8[name]or _G[name]
if type(fn)~="function"then
G.missing[name]=true
return fallback
end
local ok,result=pcall(fn,...)
if not ok then return fallback end
return result
end
function G.wall_s()
local f=rawget(_G,"clock_elapsed_f64")
if type(f)=="function"then return f()end
f=rawget(_G,"clock_elapsed")
if type(f)=="function"then return f()end
return(get_global_timer()or 0)/30
end
G.WATCH_RECOUNT=900
G.WATCH_NONE={}
G.watches={}
G.watchByBhv={}
G.watchOf=setmetatable({},{__mode="k"})
function G.watch_behaviour(bhv,cap)
local w={bhv=bhv,cap=cap or 64,objs=nil,set={},at=nil,walks=0}
G.watches[#G.watches+1]=w
if bhv~=nil then
local list=G.watchByBhv[bhv]
if list==nil then
list={}
G.watchByBhv[bhv]=list
end
list[#list+1]=w
end
return w
end
function G.watch_dirty(w)
if w~=nil then w.objs=nil end
end
function G.watch_all_dirty()
for _,w in ipairs(G.watches)do w.objs=nil end
end
function G.watch_spawned(o,bhv)
if bhv==nil then return end
for _,w in ipairs(G.watches)do
if w.bhv==bhv then w.objs=nil end
end
end
function G.watched(w)
if w==nil or w.bhv==nil then return G.WATCH_NONE end
local now=type(get_global_timer)=="function"and get_global_timer()or 0
local du=w.objs
if du~=nil and(now<w.at or now-w.at>=G.WATCH_RECOUNT)then
du=nil
end
if du~=nil then
for i=1,#du do
if(du[i].activeFlags or 0)==0 then
du=nil
break
end
end
if du~=nil then return du end
end
local m_=w.set
for o in pairs(m_)do m_[o]=nil end
local out=nil
local o=G.optional("obj_get_first_with_behavior_id",nil,w.bhv)
local guard=0
local of=G.watchOf
while o~=nil and guard<w.cap do
guard=guard+1
out=out or{}
out[#out+1]=o
m_[o]=true
local had=of[o]
if had==nil then of[o]=w elseif had~=w then of[o]=true end
o=G.optional("obj_get_next_with_same_behavior_id",nil,o)
end
w.objs=out or G.WATCH_NONE
w.at,w.walks=now,w.walks+1
return w.objs
end
function G.watch_load(o)
if o==nil then return end
local ws,live=G.watches,false
for i=1,#ws do
if ws[i].objs~=nil then live=true break end
end
if not live then return end
local g1=o.behavior
local m0=g1~=nil and(b8["get_id_from_behavior"]or _G["get_id_from_behavior"])or nil
if type(m0)=="function"then
local list=G.watchByBhv[m0(g1)]
if list~=nil then
for i=1,#list do list[i].objs=nil end
end
return
end
local has=b8["obj_has_behavior_id"]or _G["obj_has_behavior_id"]
if type(has)~="function"then return G.watch_all_dirty()end
for _,w in ipairs(G.watches)do
if w.objs~=nil and w.bhv~=nil and has(o,w.bhv)~=0 then w.objs=nil end
end
end
function G.watch_unloaded(o)
if o==nil then return end
local w=G.watchOf[o]
if w==nil then return end
G.watchOf[o]=nil
if w~=true then
if w.set[o]then w.objs=nil end
return
end
for _,x in ipairs(G.watches)do
if x.set[o]then x.objs=nil end
end
end
hook_event(HOOK_ON_OBJECT_LOAD,G.watch_load)
hook_event(HOOK_ON_OBJECT_UNLOAD,G.watch_unloaded)
hook_event(HOOK_ON_LEVEL_INIT,G.watch_all_dirty)
hook_event(HOOK_ON_WARP,G.watch_all_dirty)
function G.world_sound(names,x,y,z)
if type(names)=="string"then names={names}end
local play=b8.play_sound or _G.play_sound
if type(names)~="table"or type(play)~="function"then return false end
for _,name in ipairs(names)do
local bits=rawget(_G,name)
if type(bits)=="number"then
local m=gMarioStates~=nil and gMarioStates[0]or nil
if x==nil and m~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
pcall(play,bits,{x=x or 0,y=y or 0,z=z or 0})
return true
end
end
return false
end
do
local b9=nil
local function e2(o)
local fn=b9
b9=nil
if fn~=nil then return fn(o)end
end
function G.spawn_setup(fn)
if fn==nil or fn==e2 then return fn end
b9=fn
return e2
end
end
local ot,ou,iD=1103515245,12345,2147483648
local a5=1
function G.seed_own(value)
local n=math.floor(math.abs(tonumber(value)or 1))%iD
a5=n>0 and n or 1
return true
end
function G.random()
a5=(ot*a5+ou)%iD
return math.floor(a5/65536)/32768
end
function G.random_int(low,high)
if high==nil then low,high=1,low end
low,high=math.floor(low or 1),math.floor(high or 1)
if high<low then low,high=high,low end
return low+math.floor(G.random()*(high-low+1))%(high-low+1)
end
G.WEIGHT_MOST=8
local function bw(value,fallback)
value=tonumber(value)
if value==nil then return fallback end
value=math.floor(value)
if value<1 then return 1 end
if value>G.WEIGHT_MOST then return G.WEIGHT_MOST end
return value
end
function G.draw_weight(entry,hV)
if type(entry)~="table"then return 1 end
local cH=bw(entry.weight,1)
local m1=bw(entry.lift,cH)
hV=tonumber(hV)or 0
if hV<=0 or m1==cH then return cH end
if hV>1 then hV=1 end
local delta=(m1-cH)*hV
delta=delta>=0 and math.floor(delta)or math.ceil(delta)
return bw(cH+delta,cH)
end
function G.pick_weighted(fF,rt,m2)
if type(fF)~="table"or#fF==0 then return nil end
if type(m2)~="function"then return nil end
local la={}
for _,entry in ipairs(fF)do
for _=1,G.draw_weight(entry,rt)do
table.insert(la,entry)
end
end
local at=m2(#la)
if type(at)~="number"then return nil end
at=math.floor(at)
if at<1 or at>#la then return nil end
return la[at]
end
local jF=false
function G.seed_random()
if jF then return false end
jF=true
local kt=G.optional("clock_elapsed_f64",nil)
if type(kt)~="number"then
kt=(G.optional("get_global_timer",0)or 0)/30
end
local mixed=(G.optional("get_time",0)or 0)
+math.floor((kt%1)*1000000000)
+network_global_index_from_local(0)
a5=math.floor(math.abs(mixed)%iD)
if a5<=0 then a5=1 end
return true
end
function G.missing_bindings()
local list={}
for name in pairs(G.missing)do table.insert(list,name)end
table.sort(list)
return list
end
local bx=false
local ap=nil
local bZ=nil
local function aW()
if bx then return end
bx=true
local p=_G["djui_hud_print_text_interpolated"]
if type(p)=="function"then ap=p end
local r=_G["djui_hud_render_rect_interpolated"]
if type(r)=="function"then bZ=r end
end
function G.forget_interp()
bx=false
ap=nil
bZ=nil
end
function G.interpolates()
aW()
return ap~=nil
end
local function ca(ku,ok,...)
djui_hud_set_font(ku)
if not ok then error((...),0)end
return...
end
function G.in_font(m3,kv)
if type(kv)~="function"then return end
if m3==nil or djui_hud_set_font==nil then return kv()end
local g2=FONT_NORMAL
if djui_hud_get_font~=nil then g2=djui_hud_get_font()end
djui_hud_set_font(m3)
return ca(g2,pcall(kv))
end
function G.in_font_call(m4,fn,...)
if type(fn)~="function"then return end
if m4==nil or djui_hud_set_font==nil then return fn(...)end
local g3=FONT_NORMAL
if djui_hud_get_font~=nil then g3=djui_hud_get_font()end
djui_hud_set_font(m4)
return ca(g3,pcall(fn,...))
end
function G.hud_face(text)
local face=_G["FONT_MENU"]
if face==nil then return nil end
if type(text)~="string"then return face end
if string.find(text,"[^\032-\126\t\n]")~=nil then return nil end
return face
end
local eh=32/64
function G.hud_scale(face,scale)
if face==nil or face~=_G["FONT_MENU"]then return scale end
return scale*eh
end
function G.round_faces_on()
local groups=OF and OF.groups
if not G.asks(groups,"busy")then return false end
return groups.busy()==true
end
function G.round_screen()
if not G.round_faces_on()then return false end
if OF.groups.sees_round(0)then return true end
local modes=OF and OF.gamemodes
return G.asks(modes,"role")and modes.role(0)~=nil and modes.role(0)~=""
end
function G.title_face(text)
local face=G.hud_face(text)
if face~=nil then return face end
if G.round_faces_on()then return _G["FONT_ALIASED"]end
return nil
end
function G.round_title_face(text)
if not G.round_faces_on()then return nil end
return G.title_face(text)
end
function G.round_board_face()
if not G.round_faces_on()then return nil end
return _G["FONT_ALIASED"]
end
function G.board_heading_face(text)
return G.round_title_face(text)
end
function G.board_title_size(text,scale)
if type(text)~="string"then text=tostring(text or"")end
local face=G.board_heading_face(text)
local at=G.hud_scale(face,scale)
return G.in_font(face,function()
local w,h=G.text_size(text,at)
return w,h,at
end)
end
function G.round_title(text,x,y,scale,r,g,b,a,from)
if type(text)~="string"then text=tostring(text or"")end
local face=G.round_title_face(text)
local at=G.hud_scale(face,scale)
if from~=nil and at~=scale then
from.scale=G.hud_scale(face,from.scale or scale)
end
return G.in_font(face,function()
G.text(text,x,y,at,r,g,b,a,from)
return G.text_size(text,at)
end)
end
function G.round_title_size(text,scale)
if type(text)~="string"then text=tostring(text or"")end
local face=G.round_title_face(text)
local at=G.hud_scale(face,scale)
return G.in_font(face,function()
local w,h=G.text_size(text,at)
return w,h,at
end)
end
function G.round_board(text,x,y,scale,r,g,b,a,raw)
if type(text)~="string"then text=tostring(text or"")end
return G.in_font(G.round_board_face(),function()
if raw then
G.text_raw(text,x,y,scale,r,g,b,a)
else
G.text(text,x,y,scale,r,g,b,a)
end
return G.text_size(G.plain(text),scale)
end)
end
function G.round_board_size(text,scale)
if type(text)~="string"then text=tostring(text or"")end
return G.in_font(G.round_board_face(),function()
return G.text_size(text,scale)
end)
end
do
G.ROUND_SIZE={headline=1.4,line=1.0,under=0.76,legend=0.55}
local iE={1.4,1.0,0.76}
local ov={1.15,0.92}
function G.round_scale(size)
if size==nil then return nil end
if type(size)=="string"then
return G.ROUND_SIZE[size]or G.ROUND_SIZE.line
end
if type(size)~="number"then return G.ROUND_SIZE.line end
for index,edge in ipairs(ov)do
if size>=edge then return iE[index]end
end
return iE[#iE]
end
G.ROUND_TONE_NAME={
text="ink",info="ink2",dim="mute",good="good",bad="bad",
warn="warn",cold="cold",target="target",objective="target",
}
G.ROUND_TONE=setmetatable({},{__index=function(_,name)
local token=G.ROUND_TONE_NAME[name]
local hud=OF.hud
if token==nil or hud==nil or hud.C==nil then return nil end
return hud.C[token]
end})
function G.round_tone(kw)
if kw=="gold"or kw=="accent"then
local kx=G.gold()
return kx.r,kx.g,kx.b
end
local t=G.ROUND_TONE[kw or"text"]or G.ROUND_TONE.text
if t==nil then return 255,255,255 end
return t[1],t[2],t[3]
end
G.ROUND_ONE_LINE=true
G.roundLineDrops=0
function G.round_line(text,size,iF,fG)
if fG~=nil and type(fG.state)=="table"and OF.hud~=nil
and type(OF.hud.state_line)=="function"then
local jG=fG.state
OF.hud.state_line(jG.id or jG[1]or text,text,{prio=jG.prio or jG[2],
tone=jG.tone or(iF~=nil and iF~="text"and G.round_tone_token(iF))or nil,
figure=jG.figure,urgent=jG.urgent,colour=jG.colour})
return false
end
local r,g,b=G.round_tone(iF)
local ow=fG~=nil and fG.alpha or 255
return G.banner(text,G.round_scale(size or"line"),r,g,b,
ow,fG)
end
function G.round_tone_token(ky)
if ky=="gold"or ky=="accent"then return"accent"end
return G.ROUND_TONE_NAME[ky or"text"]or"ink"
end
function G.round_line_low(text,size,qf,kz)
local r,g,b=G.round_tone(qf)
local ox=kz~=nil and kz.alpha or 255
return G.banner_low(text,G.round_scale(size or"line"),r,g,b,
ox,kz)
end
function G.round_under(text,size,qg)
local r,g,b=G.round_tone(qg or"info")
return{text=text,scale=G.round_scale(size or"under"),
r=r,g=g,b=b}
end
local aD=6
local hy=16
local cb=4
G.LEGEND_ON_SCREEN=false
G.legendLines=nil
G.legendDrawn=0
function G.legend_forget()
G.legendLines=nil
end
function G.legend(lines,m5)
if type(lines)~="table"or#lines==0 then return false end
if G.menu_has_screen()then return false end
local jH=OF and OF.replay
if G.asks(jH,"playing")and jH.playing()~=nil then
return false
end
local hW=OF and OF.gamemodes and OF.gamemodes.current and OF.gamemodes.current()or nil
local kept={}
for index,line in ipairs(lines)do kept[index]=line end
G.legendLines={key=hW~=nil and hW.key or nil,lines=kept}
if G.LEGEND_ON_SCREEN~=true then return false end
G.legendDrawn=G.legendDrawn+1
if OF.input~=nil and type(OF.input.button_text)=="function"then
local m6={}
for index,line in ipairs(lines)do m6[index]=OF.input.button_text(line)end
lines=m6
end
local scale=G.ROUND_SIZE.legend
djui_hud_set_resolution(RESOLUTION_DJUI)
local gp,width=0,0
for _,line in ipairs(lines)do
local w,h=G.round_title_size(line,scale)
if w>width then width=w end
if h>gp then gp=h end
end
local height=#lines*gp
local x=djui_hud_get_screen_width()-width-hy-cb
local y=math.floor((djui_hud_get_screen_height()-height)/2)
local qh=G.gold()
G.plate(x-aD,y-aD,width+aD*2+cb,
height+aD*2,{edge=qh,alpha=200})
local lZ=m5==nil or m5.dimLast~=false
for at,line in ipairs(lines)do
local kA=(lZ and at==#lines)and 180 or 235
G.round_title(line,x+4,y+(at-1)*gp,scale,
kA,kA,kA,255)
end
return true,x-aD,y-aD,width+aD*2+cb,
height+aD*2
end
local aE,aX=0,0
G.cameraBehindResets=0
G.behindLook={yaw=nil,left=0,turned=false,hold=nil}
function G.camera_behind_soon(qi)
aE,aX=2,0
local b=G.behindLook
b.yaw,b.left,b.turned=tonumber(qi),0,false
if b.yaw~=nil then b.yaw=math.floor(b.yaw)%0x10000 end
b.hold=b.yaw
return true
end
function G.camera_behind_owed()
return aE
end
local aY=0
G.BEHIND_HOLD=30*30
function G.centre_romhack_camera(yaw)
local m=gMarioStates[0]
if m==nil or G.binding("center_rom_hack_camera")==nil then return false end
local was=m.intendedYaw
if yaw~=nil then m.intendedYaw=yaw end
G.optional("center_rom_hack_camera",nil)
m.intendedYaw=was
return true
end
local cI,d3=nil,0
local function hz()
local m=gMarioStates[0]
if cI==nil or m==nil or m.pos==nil then return false end
d3=d3+1
local dx,dz=m.pos.x-cI.x,m.pos.z-cI.z
local m7=m.controller~=nil and((m.controller.buttonDown or 0)
&((L_CBUTTONS or 0)|(R_CBUTTONS or 0)|(U_CBUTTONS or 0)|(D_CBUTTONS or 0)))~=0
if m7 or d3>G.BEHIND_HOLD or dx*dx+dz*dz>80*80 or(m.intendedMag or 0)>0.1 then
cI=nil
return false
end
G.centre_romhack_camera(G.behindLook.hold)
return true
end
function G.camera_behind_update()
if aE<=0 then
if aY<=0 then return hz()end
aY=aY-1
G.centre_romhack_camera(G.behindLook.hold)
if aY==0 then
local m=gMarioStates[0]
cI=m~=nil and m.pos~=nil and{x=m.pos.x,z=m.pos.z}or nil
d3=0
end
return false
end
aY,cI=45,nil
local m=gMarioStates[0]
if m==nil or m.area==nil or m.area.camera==nil then
aX=aX+1
if aX>150 then aE,aX=aE-1,0 end
return false
end
aE,aX=aE-1,0
G.optional("reset_camera",nil,m.area.camera)
G.cameraBehindResets=G.cameraBehindResets+1
return true
end
G.LOOK_FRAMES=60
function G.camera_behind_lend(m)
local b=G.behindLook
if b.yaw==nil or m==nil or m.playerIndex~=0 or m.statusForCamera==nil then return false end
b.left=b.left+1
local lb=aE<=0 and aY<=44
local qj=m.controller~=nil and((m.controller.buttonDown or 0)&(L_TRIG or 0x0020))~=0
if b.left>G.LOOK_FRAMES or(lb and b.turned and not qj)or(m.intendedMag or 0)>0.1 then
b.yaw=nil
return false
end
m.statusForCamera.faceAngle.y=b.yaw
if lb and not b.turned then
b.turned=true
if G.optional("camera_config_is_free_cam_enabled",false)==true then
G.optional("center_free_camera",nil)
end
end
return true
end
end
local cc
do
local function cd(hX,lc,oy,f4,x,y,scale)
if lc==nil or ap==nil then
djui_hud_print_text(hX,x,y,scale)
return
end
ap(hX,lc,oy,f4,f4,x,y,scale,scale)
end
local cn=0.48
local function co(fH)
if type(fH)~="string"or string.find(fH,"'",1,true)==nil then
return 0,0
end
local face=_G["FONT_MENU"]
if face==nil or djui_hud_get_font==nil or djui_hud_get_font()~=face then
return 0,0
end
local count=select(2,string.gsub(fH,"'","'"))
return count*djui_hud_measure_text("'")*cn,count
end
G.title_tick_pull=co
cc=function(bz,iG,ld,dv,x,y,scale)
aW()
if co(bz)==0 then
cd(bz,iG,ld,dv,x,y,scale)
return
end
local qk=djui_hud_measure_text("'")*cn
local start,back=1,0
while start<=#bz do
local tick=string.find(bz,"'",start,true)
local ql=tick or#bz
local run=string.sub(bz,start,ql)
local qm=start>1 and djui_hud_measure_text(string.sub(bz,1,start-1))or 0
local dx=qm-back
cd(run,
iG~=nil and iG+dx*(dv or scale)or nil,ld,dv,
x+dx*scale,y,scale)
if tick==nil then break end
back=back+qk
start=tick+1
end
end
end
function G.rect(x,y,w,h,r,g,b,a,from)
local floor=math.floor
if type(r)~="number"then r=255 elseif r<0 then r=0 elseif r>255 then r=255 else r=floor(r)end
if type(g)~="number"then g=255 elseif g<0 then g=0 elseif g>255 then g=255 else g=floor(g)end
if type(b)~="number"then b=255 elseif b<0 then b=0 elseif b>255 then b=255 else b=floor(b)end
if type(a)~="number"then a=255 elseif a<0 then a=0 elseif a>255 then a=255 else a=floor(a)end
djui_hud_set_color(r,g,b,a)
if from==nil or from.x==nil then
djui_hud_render_rect(x,y,w,h)
return
end
aW()
if bZ==nil then
djui_hud_render_rect(x,y,w,h)
return
end
bZ(from.x,from.y,from.width or w,from.height or h,x,y,w,h)
end
function G.meter(x,y,width,height,share,first,dw)
share=G.clamp(share or 0.5,0,1)
local left=math.floor(width*share+0.5)
first=first or{r=255,g=255,b=255}
dw=dw or{r=90,g=90,b=90}
if left>0 then
G.rect(x,y,left,height,first.r,first.g,first.b,235)
end
if left<width then
G.rect(x+left,y,width-left,height,
dw.r,dw.g,dw.b,235)
end
end
G.CHECKS_MOST=24
local bk=7
local f5=4
function G.checks(x,y,done,total,colour)
total=math.floor(G.clamp(total or 0,0,G.CHECKS_MOST))
if total<=0 then return 0 end
done=math.floor(G.clamp(done or 0,0,total))
colour=colour or G.gold()
local step=bk+f5
for index=1,total do
local at=x+(index-1)*step
if index<=done then
G.rect(at,y,bk,bk,
colour.r,colour.g,colour.b,235)
else
G.rect(at,y,bk,bk,255,255,255,40)
end
end
return total*step-f5
end
do
local l_={}
local iH={r=10,g=10,b=14}
local function iI(value,oz)return math.floor(value*(oz/255))end
function G.plate(x,y,width,height,cY)
cY=cY or l_
local cp=cY.alpha or 255
if cp<=0 then return end
local m8=OF.util.asks(OF.theme,"active")
and OF.theme.active()or nil
local kB=m8~=nil and m8.panel or iH
for step=2,1,-1 do
local e3=step*2
G.rect(x-e3,y-e3,
width+e3*2,height+e3*2,0,0,0,iI(22-step*6,cp))
end
G.rect(x,y,width,height,kB.r,kB.g,kB.b,iI(238,cp))
G.rect(x,y,width,1,255,255,255,iI(30,cp))
G.rect(x,y+height-1,width,1,0,0,0,iI(60,cp))
if cY.edge~=nil then
local e=cY.edge
if e.r==nil and e.g==nil and e.b==nil and e[1]~=nil then
G.rect(x,y,4,height,e[1],e[2],e[3],cp)
else
G.rect(x,y,4,height,e.r,e.g,e.b,cp)
end
end
if cY.accent~=nil then
G.rect(x,y+height,width,2,
cY.accent.r,cY.accent.g,cY.accent.b,cp)
end
end
end
local dA="\\".."#%x*".."\\"
function G.list_of(names)
if names==nil or#names==0 then return""end
if#names==1 then return names[1]end
local m9={}
for i=1,#names-1 do table.insert(m9,names[i])end
return table.concat(m9,", ").." and "..names[#names]
end
do
local cJ,b_,eE={},0,{}
G.PLAIN_MOST=512
function G.plain(text)
if type(text)~="string"then return text end
local done=cJ[text]
if done~=nil then return done end
done=eE[text]
if done==nil then done=(string.gsub(text,dA,""))end
if b_>=G.PLAIN_MOST then eE,cJ,b_=cJ,{},0 end
cJ[text]=done
b_=b_+1
return done
end
function G.plain_generations()return cJ,eE end
end
do
local find,byte=string.find,string.byte
function G.next_star(s,at)
if type(s)~="string"then return nil end
at=at or 1
for _=1,#s do
local p=find(s,"[\127\226]",at)
if p==nil then return nil end
if byte(s,p)==127 then return p,p,"full"end
if byte(s,p+1)==152 then
local c=byte(s,p+2)
if c==133 then return p,p+2,"full"end
if c==134 then return p,p+2,"hollow"end
end
at=p+1
end
return nil
end
function G.has_star(s)
return G.next_star(s,1)~=nil
end
local qn="\\".."#"
function G.has_marks(s)
if type(s)~="string"then return false end
if find(s,qn,1,true)~=nil and G.plain(s)~=s then return true end
return G.next_star(s,1)~=nil
end
function G.star_cap(g4)
local edge=OF.edge
if g4==nil or g4==_G["FONT_MENU"]then
if edge~=nil and type(edge.star_cap)=="function"then return edge.star_cap(_G["FONT_MENU"])end
return 12,53
end
if g4==_G["FONT_HUD"]or g4==_G["FONT_CUSTOM_HUD"]or g4==_G["FONT_RECOLOR_HUD"]then
return 1,15
end
return 6,26
end
end
do
local hA="\\".."#(%x*)".."\\"
local function kC(hY)
local n=#hY
if n==4 then hY=string.sub(hY,1,3)elseif n==8 then hY=string.sub(hY,1,6)
elseif n~=0 and n~=3 and n~=6 then return nil end
return"\\".."#"..string.lower(hY).."\\"
end
local eF,cq={},0
function G.name_safe(name)
if type(name)~="string"then return name==nil and""or tostring(name)end
local kept=eF[name]
if kept~=nil then return kept end
kept=(string.gsub(name,hA,kC))
kept=(string.gsub(kept,"\\".."#%x*$",""))
if cq>=256 then eF,cq={},0 end
eF[name]=kept
cq=cq+1
return kept
end
end
function G.display_name(name,most)
local na=G.name_safe(name)
if most==nil then return na end
return G.shorten(na,most)
end
function G.name_closed(name,most)
local iJ=G.display_name(name,most)
local le=OF.lang~=nil and OF.lang.CLOSE or nil
if le~=nil and iJ~=G.plain(iJ)then return iJ..le end
return iJ
end
function G.name_runs(name)
local r,g,b=G.name_colour()
return G.colour_runs(G.name_safe(name),{r=r,g=g,b=b})
end
function G.presser(e4)
if e4==nil then return nil end
local oA=gNetworkPlayers[e4]
if oA==nil or oA.name==nil or oA.name==""then return nil end
return G.plain(oA.name)
end
function G.row_key(text)
text=G.plain(tostring(text or""))
local cut
repeat
text,cut=string.gsub(text,"^%[[xX%s%-]%]%s*","")
until cut==0
local kD=string.match(text,"^(.-): ")
if kD~=nil and kD~=""then return kD end
return text
end
function G.cut_coloured(text,budget)
if type(text)~="string"then return""end
budget=math.floor(tonumber(budget)or 0)
if budget<0 then budget=0 end
local pieces,at,iK={},1,0
while at<=#text do
local e5,hZ=string.find(text,dA,at)
if e5==at then
pieces[#pieces+1]=string.sub(text,e5,hZ)
at=hZ+1
else
if iK>=budget then break end
local dB=(e5~=nil)and(e5-1)or#text
local room=budget-iK
if dB-at+1>room then dB=at+room-1 end
pieces[#pieces+1]=string.sub(text,at,dB)
iK=iK+(dB-at+1)
at=dB+1
end
end
return table.concat(pieces)
end
function G.text_lift(scale)
local edge=OF.edge
if edge==nil or edge.lift==nil or type(scale)~="number"then return scale end
local nb=djui_hud_get_font~=nil and djui_hud_get_font()or nil
return edge.lift(scale,nb==nil and edge.CAP_ROW or edge.cap_rows(nb))
end
function G.text(b3,x,y,scale,r,g,b,a,from)
local g5=G.text_lift(scale)
if g5~=scale then
local nc=djui_hud_get_font~=nil and djui_hud_get_font()or nil
local pj=(nc~=nil and nc==_G["FONT_MENU"])and 32.5 or 16
y=y+pj*(scale-g5)
if from~=nil and from.scale~=nil then
local ru=G.text_lift(from.scale)
from={x=from.x,y=(from.y or y)+pj*(from.scale-ru),scale=ru}
end
scale=g5
end
if G.has_marks(b3)and G.asks(OF.hud,"ink_runs")then
return G.text_runs(b3,x,y,scale,r,g,b,a,from)
end
b3=G.plain(b3)
local floor=math.floor
if type(a)~="number"then a=255 elseif a<0 then a=0 elseif a>255 then a=255 else a=floor(a)end
local gq,gr,bQ
if from~=nil then
gq,gr,bQ=from.x,from.y,from.scale or scale
end
if not G.flatText then
djui_hud_set_color(0,0,0,math.floor(a*0.65))
cc(b3,
gq~=nil and gq+2*bQ or nil,
gr~=nil and gr+2*bQ or nil,bQ,
x+2*scale,y+2*scale,scale)
end
if type(r)~="number"then r=255 elseif r<0 then r=0 elseif r>255 then r=255 else r=floor(r)end
if type(g)~="number"then g=255 elseif g<0 then g=0 elseif g>255 then g=255 else g=floor(g)end
if type(b)~="number"then b=255 elseif b<0 then b=0 elseif b>255 then b=255 else b=floor(b)end
djui_hud_set_color(r,g,b,a)
cc(b3,gq,gr,bQ,x,y,scale)
end
G.flatText=false
function G.flat(fn,...)
G.flatText=true
local ok,a,b=pcall(fn,...)
G.flatText=false
if not ok then error(a,0)end
return a,b
end
function G.text_runs(l0,x,y,scale,r,g,b,a,from)
local hud=OF.hud
local floor=math.floor
r,g,b=floor(tonumber(r)or 255),floor(tonumber(g)or 255),floor(tonumber(b)or 255)
local runs=hud.ink_runs(l0,r,g,b,false)
local kE=djui_hud_get_font~=nil and djui_hud_get_font()or nil
local top,base=G.star_cap(kE)
local jI,h_=y+top*scale,y+base*scale
local _,_,qo=hud.star_slot(h_-jI)
local f6=0
local oB=(from~=nil and from.scale~=nil and scale~=0)and from.scale/scale or 1
local oC=type(a)=="number"and a or 255
for i=1,#runs do
local run=runs[i]
if run.star~=nil then
hud.name_star(run.star,x+f6,jI,h_,oC,nil,run)
f6=f6+qo
elseif run.text~=""then
local f=nil
if from~=nil then
f={x=(from.x or x)+f6*oB,y=from.y,scale=from.scale}
end
G.text(run.text,x+f6,y,scale,run.r,run.g,run.b,a,f)
f6=f6+G.width(run.text,scale)
end
end
if kE~=nil then djui_hud_set_font(kE)end
return f6
end
function G.marked_width(l1,scale)
local hud=OF.hud
local runs=hud.ink_runs(l1,255,255,255,false)
local qp=djui_hud_get_font~=nil and djui_hud_get_font()or nil
local nd=G.text_lift(scale)
local top,base=G.star_cap(qp)
local _,_,qq=hud.star_slot((base-top)*nd)
local w=0
for i=1,#runs do
local run=runs[i]
if run.star~=nil then w=w+qq
elseif run.text~=""then w=w+G.width(run.text,scale)end
end
return w
end
function G.text_checked(d4,x,y,scale,r,g,b,a,sa,iL,lf,ba)
aW()
djui_hud_set_color(0,0,0,sa)
if iL==nil or ap==nil then
djui_hud_print_text(d4,x+2*scale,y+2*scale,scale)
djui_hud_set_color(r,g,b,a)
djui_hud_print_text(d4,x,y,scale)
return
end
ap(d4,iL+2*ba,lf+2*ba,ba,ba,
x+2*scale,y+2*scale,scale,scale)
djui_hud_set_color(r,g,b,a)
ap(d4,iL,lf,ba,ba,x,y,scale,scale)
end
G.stock_text=G.text
function G.text_raw(d5,x,y,scale,r,g,b,a)
if type(d5)~="string"then d5=tostring(d5)end
a=G.byte(a)
local jJ=G.colour_escape(r,g,b)..d5
djui_hud_set_color(0,0,0,math.floor(a*0.65))
djui_hud_print_text(jJ,x+2*scale,y+2*scale,scale)
djui_hud_set_color(255,255,255,a)
djui_hud_print_text(jJ,x,y,scale)
end
function G.mirror_x(x)
if G.asks(OF.modifiers,"mirror_screen_x")then return OF.modifiers.mirror_screen_x(x)end
return x
end
local g6=20000
local function dC(world,out)
if djui_hud_world_pos_to_screen_pos==nil then return false end
local point=world
if not djui_hud_world_pos_to_screen_pos(point,out)then return false end
if math.abs(out.x)>g6 or math.abs(out.y)>g6 then
return false
end
out.x=G.mirror_x(out.x)
local rv=gLakituState
local g7=rv~=nil and rv.roll or 0
if g7~=nil and g7~=0 then
local kept=G.screenRoll
if kept==nil or kept[1]~=g7 then
local t=g7*math.pi/32768
kept={g7,math.cos(t),math.sin(t)}
G.screenRoll=kept
end
local c,sn=kept[2],kept[3]
local rw=djui_hud_get_screen_width()*0.5
local rA=djui_hud_get_screen_height()*0.5
local dx,dy=out.x-rw,out.y-rA
out.x=rw+dx*c+dy*sn
out.y=rA-dx*sn+dy*c
end
return true
end
G.world_screen=dC
local eG={x=0,y=0,z=0}
local d6={x=0,y=0,z=0}
local function ai(x,y,z)
d6.x,d6.y,d6.z=x,y,z
if not dC(d6,eG)then return nil end
return eG.x,eG.y
end
local function bR()
local e6=gLakituState
if e6==nil or e6.pos==nil or e6.focus==nil then return nil end
if G.optional("is_game_paused",false)==true then return nil end
local qr,qs,qt=e6.pos.x,e6.pos.y,e6.pos.z
local l2,l3,l4=e6.focus.x,e6.focus.y,e6.focus.z
if type(qr)~="number"or type(qs)~="number"or type(qt)~="number"
or type(l2)~="number"or type(l3)~="number"
or type(l4)~="number"then
return nil
end
l2,l3,l4=l2-qr,l3-qs,l4-qt
local length=math.sqrt(l2*l2+l3*l3+l4*l4)
if not(length>0.0001)then return nil end
return qr,qs,qt,l2/length,l3/length,l4/length
end
local function b0(x,y,z)
local rB,sC,sD,sE,sF,sG=bR()
if rB==nil then return nil end
return(x-rB)*sE+(y-sC)*sF+(z-sD)*sG
end
G.view_depth=b0
G.view_axis=bR
function G.project_seen(iM,x,y,z)
if iM==nil then return ai(x,y,z)end
local pk=iM.pts
local jK=pk[y]
if jK==nil then jK={};pk[y]=jK end
local jL=jK[x]
if jL==nil then jL={};jK[x]=jL end
local e7=jL[z]
if e7==nil then e7={};jL[z]=e7 end
if e7.stamp~=iM.stamp then
e7.stamp=iM.stamp
e7.sx,e7.sy=ai(x,y,z)
end
return e7.sx,e7.sy
end
local function dd(oD,oE,qu,qv,y,ne)
local lg,lh=oD,oE
local nf,ng=qu,qv
local li,lj=nil,nil
for _=1,6 do
local iN=(lg+nf)*0.5
local iO=(lh+ng)*0.5
local px,py
if ne==nil then px,py=ai(iN,y,iO)
else px,py=G.project_seen(ne,iN,y,iO)end
if px==nil then
nf,ng=iN,iO
else
lg,lh=iN,iO
li,lj=px,py
end
end
return li,lj
end
G.lineHoles={}
G.lineHoleN=0
G.lineHoleAt=-1
function G.line_hole(x,y,w,h,sH,sI)
if type(x)~="number"or type(y)~="number"or type(w)~="number"or type(h)~="number"then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
if G.lineHoleAt~=now then G.lineHoleN,G.lineHoleAt=0,now end
local n=G.lineHoleN+1
if n>96 then return false end
local cZ=G.lineHoles[n]
if cZ==nil then cZ={}G.lineHoles[n]=cZ end
cZ.x,cZ.y,cZ.w,cZ.h=x,y,w,h
cZ.sw,cZ.sh=sH or 0,sI or 0
G.lineHoleN=n
return true
end
do
local function jM()
if G.lineHoleN==0 then return 0 end
local now=get_global_timer~=nil and get_global_timer()or 0
if G.lineHoleAt~=now then G.lineHoleN=0 return 0 end
return G.lineHoleN
end
local function cr(p,q,nh,ni)
if p==0 then
if q<0 then return nil end
return nh,ni
end
local t=q/p
if p<0 then
if t>nh then nh=t end
elseif t<ni then
ni=t
end
if nh>=ni then return nil end
return nh,ni
end
local function l5(rC,rD,dx,dy,rE,rF,rG,rH)
local lo,kF=cr(-dx,rC-rE,0,1)
if lo~=nil then lo,kF=cr(dx,rG-rC,lo,kF)end
if lo~=nil then lo,kF=cr(-dy,rD-rF,lo,kF)end
if lo~=nil then lo,kF=cr(dy,rH-rD,lo,kF)end
return lo,kF
end
local ce,dD={},{}
function G.hud_line(x0,y0,x1,y1,width)
local n=jM()
if n==0 then return djui_hud_render_line(x0,y0,x1,y1,width)end
local W=djui_hud_get_screen_width~=nil and djui_hud_get_screen_width()or 0
local H=djui_hud_get_screen_height~=nil and djui_hud_get_screen_height()or 0
local pad=(width or 4)*0.5
local dx,dy=x1-x0,y1-y0
local rI,rJ=math.min(x0,x1)-pad,math.max(x0,x1)+pad
local rK,rL=math.min(y0,y1)-pad,math.max(y0,y1)+pad
local g8=0
for i=1,n do
local h=G.lineHoles[i]
local rM=(h.sw>0 and W>0)and W/h.sw or 1
local rN=(h.sh>0 and H>0)and H/h.sh or 1
local pl,pm=h.x*rM-pad,h.y*rN-pad
local pn,po=(h.x+h.w)*rM+pad,(h.y+h.h)*rN+pad
if pn>rI and pl<rJ and po>rK and pm<rL then
local qw,sJ=l5(x0,y0,dx,dy,pl,pm,pn,po)
if qw~=nil then
local at=g8+1
while at>1 and ce[at-1]>qw do
ce[at],dD[at]=ce[at-1],dD[at-1]
at=at-1
end
ce[at],dD[at]=qw,sJ
g8=g8+1
end
end
end
if g8==0 then return djui_hud_render_line(x0,y0,x1,y1,width)end
local t=0
for i=1,g8 do
if ce[i]>t then
djui_hud_render_line(x0+dx*t,y0+dy*t,x0+dx*ce[i],y0+dy*ce[i],width)
end
if dD[i]>t then t=dD[i]end
end
if t<1 then djui_hud_render_line(x0+dx*t,y0+dy*t,x1,y1,width)end
end
end
local a2,a3,bo,de={},{},{},{}
local fI,h0={},{}
local function ak(count,y,width,first,qx,nj)
local drawn=0
for k=1,qx or count do
local index=first~=nil and(((first-1+k-1)%count)+1)or k
local step=index+1
if bo[index]~=nil and bo[step]~=nil then
G.hud_line(bo[index],de[index],bo[step],de[step],
width)
drawn=drawn+1
elseif bo[index]~=nil then
local lk,oF=dd(a2[index],a3[index],
a2[step],a3[step],y,nj)
if lk~=nil then
G.hud_line(bo[index],de[index],lk,oF,width)
drawn=drawn+1
end
elseif bo[step]~=nil then
local ll,oG=dd(a2[step],a3[step],
a2[index],a3[index],y,nj)
if ll~=nil then
G.hud_line(ll,oG,bo[step],de[step],width)
drawn=drawn+1
end
end
end
return drawn
end
G.EDGE_SHINE_PERIOD=120
function G.ring_edge_passes(bA,y,width,r,g,b,a)
a=a or 255
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a/6))
ak(bA,y,width+8)
djui_hud_set_color(G.byte(r*0.22),G.byte(g*0.22),G.byte(b*0.22),
G.byte(a*0.55))
ak(bA,y,width+3)
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
local drawn=ak(bA,y,width)
local oH=G.optional("get_global_timer",0)or 0
local jN=G.EDGE_SHINE_PERIOD
local first=math.floor((oH%jN)/jN*bA)+1
djui_hud_set_color(G.byte(r+(255-r)*0.7),G.byte(g+(255-g)*0.7),
G.byte(b+(255-b)*0.7),G.byte(a))
ak(bA,y,math.max(1,width-2),first,math.max(2,math.floor(bA/6)))
return drawn
end
function G.world_ring(at,dE,bB,size,r,g,b,a,style)
if at==nil or type(dE)~="number"or dE<=0 then return 0 end
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return 0
end
bB=math.max(8,math.floor(bB or 32))
local width=size or 3
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
local es=b0(at.x,at.y,at.z)
if es~=nil and es+dE<=0 then
djui_hud_set_rotation(0,0,0)
return 0
end
for index=1,bB+1 do
local lm=((index-1)/bB)*2*math.pi
a2[index]=at.x+math.cos(lm)*dE
a3[index]=at.z+math.sin(lm)*dE
bo[index],de[index]=ai(a2[index],at.y,a3[index])
end
local drawn
if style=="edge"then
drawn=G.ring_edge_passes(bB,at.y,width,r,g,b,a)
else
drawn=ak(bB,at.y,width)
end
djui_hud_set_rotation(0,0,0)
return drawn
end
G.ZONE_RING_SEGMENTS=24
function G.zone_ring(at,jO,c_,size,r,g,b,a)
c_=math.max(G.ZONE_RING_SEGMENTS,math.floor(tonumber(c_)or 0))
local ln=G.ring_route
if type(ln)=="function"then
return ln(nil,at,jO,{r=r or 255,g=g or 255,b=b or 255},
{alpha=a or 200,segments=c_,size=size or 4})
end
return G.world_ring(at,jO,c_,size or 4,r,g,b,a or 200,"edge")
end
function G.world_wedge(at,cK,facing,half,a6,size,r,g,b,a)
if at==nil or type(cK)~="number"or cK<=0 then return 0 end
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return 0
end
local gs=math.abs(tonumber(half)or 0)
if gs==0 or gs>=0x8000 then
return G.world_ring(at,cK,a6,size,r,g,b,a)
end
a6=math.max(4,math.floor(a6 or 20))
local width=size or 2
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
local et=b0(at.x,at.y,at.z)
if et~=nil and et+cK<=0 then
djui_hud_set_rotation(0,0,0)
return 0
end
local from=((tonumber(facing)or 0)-gs)*2*math.pi/0x10000
local qy=gs*2*2*math.pi/0x10000
for index=1,a6+1 do
local lp=from+qy*(index-1)/a6
a2[index]=at.x+math.sin(lp)*cK
a3[index]=at.z+math.cos(lp)*cK
bo[index],de[index]=ai(a2[index],at.y,a3[index])
end
local drawn=ak(a6,at.y,width)
local nl,qz=ai(at.x,at.y,at.z)
if nl~=nil then
for _,index in ipairs({1,a6+1})do
if bo[index]~=nil then
G.hud_line(nl,qz,bo[index],de[index],width)
drawn=drawn+1
end
end
end
djui_hud_set_rotation(0,0,0)
return drawn
end
function G.world_column(at,e8,height,bC,size,cf,
r,g,b,a)
if at==nil or type(e8)~="number"or e8<=0 then return 0 end
if type(height)~="number"or height<=0 then return 0 end
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return 0
end
bC=math.max(8,math.floor(bC or 20))
local width=size or 2
cf=math.max(0,math.floor(cf or 6))
local drawn=G.world_ring(at,e8,bC,width,r,g,b,a)
for index=1,bC+1 do
fI[index],h0[index]=bo[index],de[index]
end
local rO={x=at.x,y=at.y+height,z=at.z}
drawn=drawn+G.world_ring(rO,e8,bC,width,r,g,b,a)
if cf==0 then return drawn end
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
for qA=0,cf-1 do
local index=math.floor(qA*bC/cf)+1
if fI[index]~=nil and bo[index]~=nil then
G.hud_line(fI[index],h0[index],
bo[index],de[index],width)
drawn=drawn+1
end
end
djui_hud_set_rotation(0,0,0)
return drawn
end
function G.world_outline(at,d7,size,r,g,b,a,cy)
if at==nil or type(d7)~="table"then return 0 end
local count=#d7
if count<3 then return 0 end
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return 0
end
local width=size or 3
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
local e9=0
for index=1,count do
local corner=d7[index]
local away=corner.x*corner.x+corner.z*corner.z
if away>e9 then e9=away end
end
e9=math.sqrt(e9)
local bM
if cy==nil then
bM=b0(at.x,at.y,at.z)
elseif cy.ex~=nil then
bM=(at.x-cy.ex)*cy.fx+(at.y-cy.ey)*cy.fy
+(at.z-cy.ez)*cy.fz
end
if bM~=nil and bM+e9<=0 then
djui_hud_set_rotation(0,0,0)
return 0
end
for index=1,count do
local corner=d7[index]
a2[index]=at.x+corner.x
a3[index]=at.z+corner.z
bo[index],de[index]=G.project_seen(cy,a2[index],at.y,a3[index])
end
a2[count+1],a3[count+1]=a2[1],a3[1]
bo[count+1],de[count+1]=bo[1],de[1]
local drawn=ak(count,at.y,width,nil,nil,cy)
djui_hud_set_rotation(0,0,0)
return drawn
end
function G.outline_view(bD,oI)
bD=bD or{}
if oI or bD.pts==nil then bD.pts={}end
bD.stamp=(bD.stamp or 0)+1
bD.ex,bD.ey,bD.ez,bD.fx,bD.fy,bD.fz=bR()
return bD
end
function G.world_arrow()
return 0
end
local bE
do
local function fJ(qB,rP,rQ,rR,rS,rT,rU,rV,rW,rX,by,rY,size,r,g,b,a)
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return false
end
if qB~=nil then
local jP=(rU-qB)*rR+(rV-rP)*rS+(rW-rQ)*rT
local l6=(rX-qB)*rR+(by-rP)*rS+(rY-rQ)*rT
if jP<=0 and l6<=0 then return false end
end
local lq,oJ=ai(rU,rV,rW)
local pp,rZ=ai(rX,by,rY)
if lq==nil or pp==nil then return false end
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
G.hud_line(lq,oJ,pp,rZ,size or 4)
djui_hud_set_rotation(0,0,0)
return true
end
bE=function(sK,sL,sM,sN,by,sO,size,r,g,b,a)
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return false
end
local sP,sQ,sR,sS,sT,sU=bR()
return fJ(sP,sQ,sR,sS,sT,sU,sK,sL,sM,sN,by,sO,size,r,g,b,a)
end
G.view_axis=function()return bR()end
end
function G.stroke_screen(axis,sV,sW,r_,sX,r0,by,size,r,g,b,a)
if djui_hud_render_line==nil or djui_hud_world_pos_to_screen_pos==nil then
return false
end
if axis~=nil and axis.ex~=nil and sV<=0 and sW<=0 then return false end
if r_==nil or r0==nil then return false end
djui_hud_set_color(G.byte(r),G.byte(g),G.byte(b),G.byte(a))
G.hud_line(r_,sX,r0,by,size or 4)
djui_hud_set_rotation(0,0,0)
return true
end
function G.world_beam(at,height,size,r,g,b,a)
if at==nil then return false end
height=height or 1000
if type(height)~="number"or height<=0 then return false end
if type(at.y)~="number"then return false end
return bE(at.x,at.y,at.z,at.x,at.y+height,at.z,
size,r,g,b,a)
end
function G.world_line(from,to,size,r,g,b,a)
if type(from)~="table"or type(to)~="table"then return false end
if type(from.x)~="number"or type(from.y)~="number"
or type(from.z)~="number"then
return false
end
if type(to.x)~="number"or type(to.y)~="number"
or type(to.z)~="number"then
return false
end
return bE(from.x,from.y,from.z,to.x,to.y,to.z,
size,r,g,b,a)
end
function G.width(d8,scale)
if G.has_star(d8)and G.asks(OF.hud,"ink_runs")then
return G.marked_width(d8,scale)
end
return(djui_hud_measure_text(d8)-G.title_tick_pull(d8))*G.text_lift(scale)
end
function G.drawn_width(l7,scale)
return G.width(G.plain(l7),scale)
end
function G.shorten(text,most)
if type(text)~="string"then return""end
most=most or 14
if most<4 then most=4 end
if#G.plain(text)<=most then return text end
local budget=most-3
local kept,kG,index={},0,1
while index<=#text and kG<budget do
local from,to=string.find(text,dA,index)
if from==index then
table.insert(kept,string.sub(text,from,to))
index=to+1
else
table.insert(kept,string.sub(text,index,index))
kG=kG+1
index=index+1
end
end
return table.concat(kept).."..."
end
function G.short_name(name,most)
return G.shorten(G.plain(tostring(name or"")),most)
end
function G.fit(aI,scale,room)
if type(aI)~="string"or room==nil or room<=0 then return aI end
if G.width(aI,scale)<=room then return aI end
local eH="..."
local budget=room-G.width(eH,scale)
if budget<=0 then return eH end
local kept=""
local index=1
for _=1,#aI do
if index>#aI then break end
local eI=index
local from,to=string.find(aI,dA,index)
if from==index then
eI=to
else
local b=string.byte(aI,index)
if b>=194 and b<=244 then
while eI<#aI do
local r1=string.byte(aI,eI+1)
if r1<128 or r1>191 then break end
eI=eI+1
end
end
end
local candidate=string.sub(aI,1,eI)
if G.width(candidate,scale)>budget then break end
kept=candidate
index=eI+1
end
kept=string.gsub(kept,"%s+$","")
return kept..eH
end
G.HUD_EDGE=18
G.HUD_PAD_X,G.HUD_PAD_Y=8,5
G.HUD_GLYPH_GAP=0.15
function G.corner_counter(fa,text,r,g,b,jQ,scale,iP)
if text==nil or text==""then return 0 end
if G.game_hud_hidden()then return 0 end
scale=scale or 1.0
local face=G.title_face(text)
local at=G.hud_scale(face,scale)
local width,height=G.in_font_call(face,G.text_size,text,at)
local box,nm=height,math.floor(height*G.HUD_GLYPH_GAP)
if fa==nil then box,nm=0,0 end
local total=box+nm+width
local x=djui_hud_get_screen_width()-total-G.HUD_EDGE
-(jQ or 0)
local y=G.HUD_EDGE
G.plate(x-G.HUD_PAD_X,y-G.HUD_PAD_Y,
total+G.HUD_PAD_X*2,height+G.HUD_PAD_Y*2)
if fa~=nil then
if type(iP)=="table"then
djui_hud_set_color(iP[1]or 255,iP[2]or 255,iP[3]or 255,255)
else
djui_hud_set_color(255,255,255,255)
end
djui_hud_render_texture(fa,x,y,
box/(fa.width or box),box/(fa.height or box))
end
G.in_font_call(face,G.text,text,x+box+nm,y,at,r,g,b,255)
return total+G.HUD_PAD_X*3
end
function G.text_size(d9,scale)
local w,h=djui_hud_measure_text(d9)
if G.has_star(d9)and G.asks(OF.hud,"ink_runs")then
return G.marked_width(d9,scale),h*scale
end
return(w-G.title_tick_pull(d9))*scale,h*scale
end
function G.fit_name(name,scale,room)
local dF=G.name_safe(type(name)=="string"and name or tostring(name or""))
local fc=G.plain(dF)
if room==nil or room<=0 then return dF end
if G.text_size(fc,scale)<=room then return dF end
if fc~=dF then
local budget=room-G.text_size("...",scale)
local kept,iQ,index={},"",1
while index<=#dF do
local from,to=string.find(dF,dA,index)
if from==index then
kept[#kept+1]=string.sub(dF,from,to)
index=to+1
else
local qC=string.sub(dF,index,index)
if iQ~=""and G.text_size(iQ..qC,scale)>budget then break end
iQ=iQ..qC
kept[#kept+1]=qC
index=index+1
end
end
return(string.gsub(table.concat(kept),"%s+$","")).."..."
end
local g9="..."
local budget=room-G.text_size(g9,scale)
local kept=""
for index=1,#fc do
local candidate=string.sub(fc,1,index)
if G.text_size(candidate,scale)>budget then break end
kept=candidate
end
if kept==""then kept=string.sub(fc,1,1)end
kept=string.gsub(kept,"%s+$","")
return kept..g9
end
function G.line_height(scale)
local _,h=djui_hud_measure_text("Ag")
return h*scale
end
G.ROW_FIT_MARGIN=24
function G.rows_that_fit(top,c0,nn)
if c0==nil or c0<=0 then return 1 end
local bottom=djui_hud_get_screen_height()-(nn or G.ROW_FIT_MARGIN)
return math.max(1,math.floor((bottom-top)/c0))
end
function G.scroll_list(panel,rows,first,eJ)
if panel==nil or type(rows)~="table"then return false end
if first==nil then first=1 end
if type(first)~="number"then return false end
if eJ==nil then eJ=#rows end
if eJ>#rows then eJ=#rows end
if first<1 then first=1 end
if eJ<first then return false end
local fits=nil
if G.asks(panel,"rows_that_fit")then fits=panel.rows_that_fit()end
if type(fits)~="number"then fits=panel.visibleRows end
if type(fits)~="number"or fits<1 then fits=1 end
local function l8(r)
if type(r)~="table"then return true end
return r.action~=nil or r.walk==true
end
local jR=false
local bF=nil
for index=first,eJ+1 do
if index>eJ or l8(rows[index])then
if bF~=nil and index-bF>fits then
for at=bF,index-1 do
local r=rows[at]
if type(r)=="table"and r.heading~=true
and r.slider==nil then
r.walk=true
jR=true
end
end
end
bF=nil
elseif bF==nil then
bF=index
end
end
return jR
end
local jS=0.045
local f7=6
local dG=0.045
G.hudStack=nil
G.hudStackLow=nil
local aZ=nil
local function R()
if get_global_timer~=nil then return get_global_timer()end
return nil
end
local bS=34
function G.game_hud_hidden()
if G.optional("hud_is_hidden",false)==true then return true end
if OF.panel~=nil and OF.panel.hudHeld==true then return true end
local mods=OF.modifiers
return mods~=nil and mods.hudHeld==true
end
function G.game_counters_bottom(height)
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)~="number"then return 0 end
if G.optional("hud_is_hidden",false)==true then return 0 end
if G.has_flag(flags,HUD_DISPLAY_FLAG_LIVES)
or G.has_flag(flags,HUD_DISPLAY_FLAG_COIN_COUNT)
or G.has_flag(flags,HUD_DISPLAY_FLAG_STAR_COUNT)then
return bS*height/240
end
return 0
end
G.topBand={share=0,pass=-10}
function G.claim_top_band(bottom,height)
height=height or(djui_hud_get_screen_height~=nil and djui_hud_get_screen_height())or 0
G.topBand.share=height>0 and(tonumber(bottom)or 0)/height or 0
G.topBand.pass=OF.hudPass or 0
end
function G.counters_bottom(height)
local base=G.game_counters_bottom(height)
local band=G.topBand
local bottom=band.share*height
if bottom>base and(OF.hudPass or 0)-band.pass<=1 then return bottom end
return base
end
function G.camera_icon_top(height)
if G.roundMeterCorner then
local _,top=G.round_meter_box(0,height)
return top-2*height/240
end
return 203*height/240
end
function G.camera_icon_left(width,height)
if G.roundMeterCorner then
local left=G.round_meter_box(width,height)
return left
end
return width-56*height/240
end
local cg="roundmeter"
local a7="roundcoins"
local aO=64
local ei=22
local bT=19
local ej=20
local bU=45
G.ROUND_METER_HIDDEN="hidden"
G.ROUND_METER_EMPHASIZED="emphasized"
G.ROUND_METER_VISIBLE="visible"
G.ROUND_METER_HIDING="hiding"
G.roundMeterOwned=false
G.roundMeterCorner=false
G.roundMeter={state=G.ROUND_METER_HIDDEN,stored=8,timer=0,
slide=0}
function G.round_meter_box(width,height)
local f=height/240
local size=aO*f
return width-(ei+aO)*f,
height-(bT+aO)*f,size
end
function G.in_round_corner(x,y,w,h)
if not G.roundMeterCorner then return false end
local height=djui_hud_get_screen_height()
local left,top=G.round_meter_box(djui_hud_get_screen_width(),height)
local pq=2*height/240
return x+w>left-pq and y+h>top-pq
end
local function dH()
return OF.groups.sees_round(0)
end
local function dh(flags)
if type(flags)~="number"or flags==0 then return false end
if not G.has_flag(flags,HUD_DISPLAY_FLAG_CAMERA_AND_POWER or 0x0008)then
return false
end
if G.hudBitWas[HUD_DISPLAY_FLAG_POWER or 0x0100]==false then
return false
end
return true
end
local function df()
local modes=OF and OF.gamemodes
if G.asks(modes,"state")and modes.RESULTS~=nil
and modes.state()==modes.RESULTS then
return true
end
local run=OF and OF.speedrun
local sm=OF and OF.groups
return run~=nil and run.RESULTS~=nil and gGlobalSyncTable~=nil
and gGlobalSyncTable.ofRunState==run.RESULTS
and(not G.asks(sm,"mine")or sm.RUN==nil or sm.mine()==sm.RUN)
end
G.on_the_podium=df
local function a_(gt)
gt.state,gt.stored,gt.timer,gt.slide=
G.ROUND_METER_HIDDEN,8,0,0
end
do
local gi=OF.bind("hud_get_value")
function G.round_meter_step()
local owned=dH()
if owned or G.roundMeterOwned then
G.hud_hide(HUD_DISPLAY_FLAG_POWER or 0x0100,cg,owned)
G.hud_hide(HUD_DISPLAY_FLAG_CAMERA or 0x0080,cg,owned)
local modes=OF and OF.gamemodes
local eK=owned and modes~=nil and modes.state~=nil
and modes.state()~=modes.OFF
G.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT or 0x0002,a7,eK)
G.hud_hide(HUD_DISPLAY_FLAG_LIVES or 0x0001,a7,eK)
G.hud_hide(HUD_DISPLAY_FLAG_STAR_COUNT or 0x0004,a7,eK)
end
G.roundMeterOwned=owned
local current=owned and OF~=nil and G.asks(OF.gamemodes,"current")
and OF.gamemodes.current()or nil
local spec=OF~=nil and OF.spectate or nil
local kH=spec~=nil and((G.asks(spec,"is_active")and spec.is_active())
or(G.asks(spec,"is_spectating")and spec.is_spectating(0)==true))
G.roundMeterCorner=owned and not kH and not df()
and not(current~=nil and current.holdsHealth==true)
and not(OF~=nil and G.asks(OF.arms,"health_plate_shown")and OF.arms.health_plate_shown())
local U=G.roundMeter
if not G.roundMeterCorner then
if U.state~=G.ROUND_METER_HIDDEN then a_(U)end
return
end
local m=gMarioStates and gMarioStates[0]
if m==nil then return end
if not dh(gi(HUD_DISPLAY_FLAGS))then
a_(U)
return
end
local jT=m.health or 0x880
local cL=jT>0 and math.floor(jT/0x100)or 0
if cL>8 then cL=8 end
if U.state~=G.ROUND_METER_HIDING then
if cL<8 and U.stored==8 and U.state==G.ROUND_METER_HIDDEN then
U.state,U.slide=G.ROUND_METER_EMPHASIZED,0
end
if cL==8 and U.stored==7 then U.timer=0 end
if cL==8 and U.timer>bU then
U.state=G.ROUND_METER_HIDING
end
U.stored=cL
if G.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then
if U.state==G.ROUND_METER_HIDDEN
or U.state==G.ROUND_METER_EMPHASIZED then
U.state,U.slide=G.ROUND_METER_VISIBLE,0
end
U.timer=0
end
end
if U.state==G.ROUND_METER_HIDDEN then return end
if U.state==G.ROUND_METER_EMPHASIZED then
if(m.hurtCounter or 0)>0 then
U.timer=0
elseif U.timer==bU then
U.state=G.ROUND_METER_VISIBLE
end
elseif U.state==G.ROUND_METER_HIDING then
U.slide=U.slide+ej
if U.slide>=aO+bT then
a_(U)
return
end
end
U.timer=U.timer+1
end
end
function G.round_meter_render()
if not G.roundMeterOwned then return false end
G.round_coins_render()
if not G.roundMeterCorner then return true end
local lr=G.roundMeter
if lr.state==G.ROUND_METER_HIDDEN then return true end
if G.optional("hud_is_hidden",false)==true then return true end
local m=gMarioStates and gMarioStates[0]
local nq=G.binding("hud_render_power_meter")
if m==nil or nq==nil then return true end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_color(255,255,255,255)
local height=djui_hud_get_screen_height()
local x,y,size=G.round_meter_box(djui_hud_get_screen_width(),height)
nq(m.health or 0,x,y+lr.slide*height/240,size,size)
return true
end
local gj=0.8
do
local fK=5
local fd=13
local eu=94
local ev=80
function G.round_top_on()
return G.roundMeterCorner==true
end
function G.round_coins_wanted()return false end
function G.round_coins_render()return false end
function G.round_top_room()
local width=djui_hud_get_screen_width()
local f=djui_hud_get_screen_height()/240
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)~="number"or G.optional("hud_is_hidden",false)==true then
return width
end
local gu=0
if G.has_flag(flags,HUD_DISPLAY_FLAG_LIVES)then gu=eu*f end
if G.has_flag(flags,HUD_DISPLAY_FLAG_STAR_COUNT)
or G.round_coins_wanted()then
gu=math.max(gu,ev*f)
end
return width-gu*2
end
local ax={}
local function gk(width,height)
local f=height/240
local n=0
local function add(sY,sZ,s0,s1)
ax[n+1],ax[n+2]=sY,sZ
ax[n+3],ax[n+4]=s0,s1
n=n+4
end
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)=="number"and G.optional("hud_is_hidden",false)~=true then
local top,bottom=fd*f,bS*f
if G.has_flag(flags,HUD_DISPLAY_FLAG_LIVES)then
add(0,eu*f,top,bottom)
end
if G.has_flag(flags,HUD_DISPLAY_FLAG_STAR_COUNT)then
add(width-ev*f,width,top,bottom)
end
if G.has_flag(flags,HUD_DISPLAY_FLAG_COIN_COUNT)then
local jU=width*0.5
add(jU+6*f,jU+74*f,top,bottom)
end
end
for index=#ax,n+1,-1 do ax[index]=nil end
return ax,n
end
local function ek(y,height,fL,nr)
if not G.round_top_on()then return y end
local width=djui_hud_get_screen_width()
local gv,n=gk(width,djui_hud_get_screen_height())
local left=(width-math.min(nr or width,width))*0.5
local oK=width-left
for _=1,4 do
local moved=false
for index=1,n,4 do
local s2,s3=gv[index],gv[index+1]
local s4,r2=gv[index+2],gv[index+3]
if left<s3 and oK>s2 and y-fL<r2
and y+height+fL>s4 then
y=r2+fL
moved=true
end
end
if not moved then break end
end
return y
end
function G.hud_reset()
local height=djui_hud_get_screen_height()
if G.round_top_on()then
G.hudStack=fK*height/240
else
G.hudStack=math.max(height*jS,G.counters_bottom(height))
end
G.hudStackLow=height-height*dG
aZ=R()
G.hudClaims={}
G.hudClaimsLow={}
end
function G.hud_push(height)
if G.hudStack==nil then G.hud_reset()end
G.hudStack=G.hudStack+height
end
function G.hud_claim(height,bG,ns)
bG=bG or 6
local stamp=R()
if G.hudStack==nil or stamp==nil or stamp~=aZ then
G.hud_reset()
end
local y=ek(G.hudStack+bG,height,bG,ns)
G.hudStack=y+height+bG+f7
table.insert(G.hudClaims,{y=y-bG,height=height+bG*2})
return y
end
end
function G.claim_card(x,y,h)
local stamp=R()
if G.hudStack==nil or stamp==nil or stamp~=aZ then
G.hud_reset()
end
table.insert(G.hudClaims,{y=y,height=h,left=x})
end
function G.hud_claim_low(height,b4)
b4=b4 or 6
local stamp=R()
if G.hudStackLow==nil or stamp==nil or stamp~=aZ then
G.hud_reset()
end
local y=G.hudStackLow-b4-height
G.hudStackLow=y-b4-f7
table.insert(G.hudClaimsLow,{y=y-b4,height=height+b4*2})
return y
end
G.hudHeldBy={}
G.hudBitWas={}
function G.hud_hidden(qD)
local h1=G.hudHeldBy[qD]
if h1==nil then return false end
return next(h1)~=nil
end
function G.hud_holders(qE)
local n=0
for _ in pairs(G.hudHeldBy[qE]or{})do n=n+1 end
return n
end
G.hudLastWord=nil
G.hudNoneSaved=nil
G.HUD_FRAME_BITS={HUD_DISPLAY_FLAG_COIN_COUNT or 0x0002,HUD_DISPLAY_FLAG_EMPHASIZE_POWER or 0x8000,
HUD_DISPLAY_FLAG_TIMER or 0x0040}
function G.hud_observe(flags,f8)
if type(flags)~="number"then return 0 end
local kI=G.hudLastWord
G.hudLastWord=flags
if f8~=true and(kI==nil or kI==flags)then return 0 end
local moved=0
local function c1(nt,want)
if G.hudBitWas[nt]~=want then
G.hudBitWas[nt]=want
moved=moved+1
end
end
if f8==true then
G.hudNoneSaved=nil
for nu,l9 in pairs(G.hudHeldBy)do
if next(l9)~=nil then c1(nu,G.has_flag(flags,nu))end
end
return moved
end
local rest,c2=flags,kI
for _,bit in ipairs(G.HUD_FRAME_BITS)do
if G.has_flag(rest,bit)then rest=rest-bit end
if G.has_flag(c2,bit)then c2=c2-bit end
end
local eM=rest==0 and c2~=0
local h2=not eM and G.hudNoneSaved~=nil and rest~=0
local saved=G.hudNoneSaved
if eM and saved==nil then G.hudNoneSaved={}end
if h2 then G.hudNoneSaved=nil end
for dI,ma in pairs(G.hudHeldBy)do
if next(ma)~=nil then
if G.has_flag(flags,dI)then
c1(dI,true)
elseif eM then
if saved==nil then G.hudNoneSaved[dI]=G.hudBitWas[dI]end
c1(dI,false)
elseif h2 and saved[dI]~=nil then
c1(dI,saved[dI])
end
end
end
return moved
end
G.HUD_ENGINE_DEFAULT=HUD_DISPLAY_DEFAULT or 0x01BF
function G.hud_level_init()
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
local engine=flags==G.HUD_ENGINE_DEFAULT
or(flags==(HUD_DISPLAY_NONE or 0)and flags~=G.hudLastWord)
return G.hud_observe(flags,engine)
end
hook_event(HOOK_ON_LEVEL_INIT,G.hud_level_init)
function G.hud_write(flags)
G.optional("hud_set_value",nil,HUD_DISPLAY_FLAGS,flags)
G.hudLastWord=flags
end
do
local gl=OF.bind("hud_get_value")
function G.hud_hide(cz,who,wanted)
if type(cz)~="number"or who==nil then return false end
local flags=gl(HUD_DISPLAY_FLAGS)
if type(flags)=="number"then G.hud_observe(flags)end
local bH=G.hudHeldBy[cz]
if bH==nil then
bH={}
G.hudHeldBy[cz]=bH
end
local ha=next(bH)~=nil
if wanted then bH[who]=true else bH[who]=nil end
local fe=next(bH)~=nil
if type(flags)~="number"then return fe end
local nv=G.has_flag(flags,cz)
if fe and not ha then G.hudBitWas[cz]=nv end
if fe~=ha and G.hudNoneSaved~=nil then G.hudNoneSaved[cz]=nil end
if fe then
if nv then G.hud_write(flags-cz)end
return true
end
if ha then
local was=G.hudBitWas[cz]
G.hudBitWas[cz]=nil
if was==true and not nv then G.hud_write(flags+cz)end
end
return false
end
end
function G.hud_set_base(eN,on)
if type(eN)~="number"then return false end
on=on==true
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)=="number"then G.hud_observe(flags)end
if G.hud_hidden(eN)then
G.hudBitWas[eN]=on
if G.hudNoneSaved~=nil then G.hudNoneSaved[eN]=on end
return false
end
if type(flags)~="number"then return false end
local pr=G.has_flag(flags,eN)
if on and not pr then
G.hud_write(flags+eN)
return true
elseif not on and pr then
G.hud_write(flags-eN)
return true
end
return false
end
function G.hud_release(who)
if who==nil then return 0 end
local mine={}
for qF,mb in pairs(G.hudHeldBy)do
if mb[who]then mine[#mine+1]=qF end
end
for _,qG in ipairs(mine)do G.hud_hide(qG,who,false)end
if G.coverHeld~=nil then G.coverHeld[who]=nil end
return#mine
end
G.COVER_NAMES={"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT",
"HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER",
"HUD_DISPLAY_FLAG_KEYS","HUD_DISPLAY_FLAG_TIMER"}
G.coverHeld={}
function G.cover_game_hud(who,on)
on=on==true
if who==nil or(G.coverHeld[who]==true)==on then return on end
G.coverHeld[who]=on or nil
for _,name in ipairs(G.COVER_NAMES)do
local bit=_G[name]
if type(bit)=="number"then G.hud_hide(bit,who,on)end
end
return on
end
G.WHEEL_HUDS={}
function G.hud_wheel(who,hb)
if who==nil or type(hb)~="function"then return false end
for _,w in ipairs(G.WHEEL_HUDS)do
if w.who==who then w.isOpen=hb return true end
end
G.WHEEL_HUDS[#G.WHEEL_HUDS+1]={who=who,isOpen=hb}
return true
end
function G.wheel_open_field(mod,key,field)
return function()
local m=OF[mod]
local t=m~=nil and(key~=nil and m[key]or m)or nil
return type(t)=="table"and t[field]==true
end
end
G.hud_wheel("forgeWheel",function()
local f=OF.forge
return f~=nil and f.open==true and f.wheelOpen==true
end)
G.hud_wheel("forgeToolWheel",function()
local f=OF.forge
return f~=nil and f.open==true and f.toolWheelOpen==true
end)
G.hud_wheel("emoteWheel",G.wheel_open_field("emotes",nil,"open"))
G.hud_wheel("quickChatWheel",G.wheel_open_field("quickchat","state","open"))
G.hud_wheel("quickWheel",G.wheel_open_field("shortcuts","wheel","open"))
G.hud_wheel("sprayWheel",G.wheel_open_field("spray","wheel","open"))
G.hud_wheel("sprayGroundWheel",G.wheel_open_field("spray","gwheel","open"))
function G.hold_wheel_huds()
local n=0
local list,qH=G.WHEEL_HUDS,G.coverHeld
for i=1,#list do
local w=list[i]
local open=w.isOpen()==true
if(qH[w.who]==true)~=open then G.cover_game_hud(w.who,open)end
if open then n=n+1 end
end
return n
end
function G.reassert_hud_holds()
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)~="number"then return 0 end
G.hud_observe(flags)
local out,taken=flags,0
for nx,mc in pairs(G.hudHeldBy)do
if next(mc)~=nil and G.has_flag(out,nx)then
out=out-nx
taken=taken+1
end
end
if taken>0 then G.hud_write(out)end
return taken
end
function G.hud_behind_frame()
local p=OF.panel
if p==nil or p.hudHeld~=true then G.hold_wheel_huds()end
return G.reassert_hud_holds()
end
if HOOK_ON_HUD_RENDER_BEHIND~=nil then
hook_event(HOOK_ON_HUD_RENDER_BEHIND,G.hud_behind_frame,{group="any"})
end
function G.hud_room_flags()
local flags=G.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)~="number"then return nil end
for kJ,was in pairs(G.hudBitWas)do
local ps=G.has_flag(flags,kJ)
if was==true and not ps then
flags=flags+kJ
elseif was==false and ps then
flags=flags-kJ
end
end
return flags
end
G.aboveMenu={}
local c3=nil
function G.above_menu(lt)
if type(lt)~="function"then return false end
local stamp=R()
if stamp==nil or stamp~=c3 then
G.aboveMenu={}
c3=stamp
end
table.insert(G.aboveMenu,lt)
return true
end
function G.paint_above_menu()
local jV=G.aboveMenu
G.aboveMenu={}
c3=nil
for _,oM in ipairs(jV)do
pcall(djui_hud_set_resolution,RESOLUTION_DJUI)
pcall(djui_hud_set_font,FONT_NORMAL)
pcall(oM)
end
return#jV
end
local O=5
local cs=6
local iR=0x0180
local jW=0x00E0
local jX=0x0110
local ew=0x0E00
local ff=0x0700
G.limpTick=G.limpTick or 0
local function ct(gw,qI,oN,yaw)
if gw==nil then return end
gw.x=qI
gw.y=oN
gw.z=yaw
end
function G.limp(m,tick)
m=m or gMarioStates[0]
if m==nil or m.marioObj==nil then return false end
G.limpTick=tick or(G.limpTick+1)
local t=G.limpTick
local lu=m.marioObj.header.gfx
if lu~=nil and lu.angle~=nil then
lu.angle.x=math.floor(t*iR)%0x10000
lu.angle.z=math.floor(t*jW)%0x10000
end
local iS=m.marioBodyState
if iS==nil then return false end
iS.allowPartRotation=true
local lv=math.sin(t*jX/0x8000*math.pi)
ct(iS.torsoAngle,
math.floor(ew*lv),
math.floor(ew*0.6*math.cos(t*0.07)),0)
ct(iS.headAngle,
math.floor(ff*-lv),
math.floor(ff*0.5*math.sin(t*0.05)),0)
return true
end
function G.stand_up(m)
m=m or gMarioStates[0]
G.limpTick=0
if m==nil or m.marioObj==nil then return false end
local lw=m.marioObj.header.gfx
if lw~=nil and lw.angle~=nil then
lw.angle.x=0
lw.angle.z=0
end
local iT=m.marioBodyState
if iT==nil then return false end
ct(iT.torsoAngle,0,0,0)
ct(iT.headAngle,0,0,0)
iT.allowPartRotation=false
return true
end
G.limping=G.limping or false
function G.limp_until_landed()
G.limping=true
G.limpTick=0
end
function G.limp_update(m)
if not G.limping then return false end
m=m or gMarioStates[0]
if m==nil then return false end
if G.action_group(m.action)==G.action_group(ACT_GROUP_AIRBORNE)then
G.limp(m)
return true
end
G.limping=false
G.stand_up(m)
return false
end
function G.skip_interpolation(pt)
if pt==nil then return false end
local fn=G.binding("obj_skip_interpolation")
if fn==nil then return false end
local ok=pcall(fn,pt)
return ok
end
function G.wall_in(m,qJ,qK,gx)
if m==nil or m.pos==nil or type(qJ)~="number"or type(qK)~="number"
or type(gx)~="number"then return false end
local dx,dz=m.pos.x-qJ,m.pos.z-qK
local iU=math.sqrt(dx*dx+dz*dz)
if iU<=gx or iU<=0 then return false end
local oO,oP=dx/iU,dz/iU
m.pos.x,m.pos.z=qJ+oO*gx,qK+oP*gx
if m.vel~=nil then
local out=(m.vel.x or 0)*oO+(m.vel.z or 0)*oP
if out>0 then m.vel.x,m.vel.z=m.vel.x-out*oO,m.vel.z-out*oP end
end
if m.faceAngle~=nil and(m.forwardVel or 0)>0 then
local yaw=m.faceAngle.y*math.pi/32768
local lx=math.sin(yaw)*oO+math.cos(yaw)*oP
if lx>0 then m.forwardVel=m.forwardVel*(1-lx)end
end
return true
end
function G.place_player(iV,x,y,z)
local m=gMarioStates~=nil and gMarioStates[iV]or nil
if m==nil or m.pos==nil then return false end
if type(x)~="number"or type(y)~="number"
or type(z)~="number"then return false end
local hc=m.marioObj
if hc==nil then return false end
local moved=m.pos.x~=x or m.pos.y~=y or m.pos.z~=z
m.pos.x,m.pos.y,m.pos.z=x,y,z
if type(hc.oPosX)=="number"then
hc.oPosX,hc.oPosY,hc.oPosZ=x,y,z
end
local header=hc.header
local pu=header~=nil and header.gfx or nil
local at=pu~=nil and pu.pos or nil
if at~=nil and type(at.x)=="number"then
at.x,at.y,at.z=x,y,z
end
if moved then G.skip_interpolation(hc)end
return true
end
local function fM(line)
line.face=G.title_face(line.segments~=nil
and G.segments_text(line.segments)or line.text)
line.at=G.hud_scale(line.face,line.want)
line.w,line.h=G.in_font(line.face,function()
if line.segments~=nil then
return G.segments_width(line.segments,line.at),
G.line_height(line.at)
end
return G.text_size(line.text,line.at)
end)
end
local function hB(line,x,y,ly)
G.in_font(line.face,function()
if line.segments~=nil then
G.draw_segments(line.segments,x,y,line.at,ly)
else
G.text(line.text,x,y,line.at,line.r,line.g,line.b,ly)
end
end)
end
local cA=24
local function fg(lines,nz)
local dJ=0
for _,line in ipairs(lines)do
if line.w>dJ then dJ=line.w end
end
local room=nz-cA*2-O*4
if dJ<=room or room<=0 or dJ<=0 then return end
local fit=room/dJ
for _,line in ipairs(lines)do
line.at=line.at*fit
line.w=line.w*fit
line.h=line.h*fit
end
end
local function f9(fh,text,scale,r,g,b,gy,dK)
dK=dK or{}
local dL=djui_hud_get_screen_width()
gy=gy or 255
local aJ=dK.under
if aJ~=nil and G.ROUND_ONE_LINE and fh==G.hud_claim
and G.round_faces_on()and G.optional("is_game_paused",false)~=true then
local n=(aJ.text~=nil or aJ.segments~=nil)and 1 or#aJ
G.roundLineDrops=(G.roundLineDrops or 0)+n
aJ=nil
end
if aJ~=nil and aJ.text==nil and aJ.segments==nil then
elseif aJ~=nil then
aJ={aJ}
end
local nA=G.round_faces_on()and not dK.exact
local lines={{text=text,want=nA and G.round_scale(scale)or scale,
segments=dK.segments,r=r,g=g,b=b}}
if aJ~=nil then
for _,line in ipairs(aJ)do
line.want=line.scale or 0.7
if nA then line.want=G.round_scale(line.want)end
line.r=line.r or 220
line.g=line.g or 220
line.b=line.b or 220
lines[#lines+1]=line
end
end
for _,line in ipairs(lines)do fM(line)end
local corner=nil
if G.roundMeterCorner then
local stamp=R()
if G.hudStack==nil or G.hudStackLow==nil or stamp==nil
or stamp~=aZ then
G.hud_reset()
end
local height=djui_hud_get_screen_height()
local iW,ga=G.round_meter_box(dL,height)
local nB=2*height/240
local fN
if fh==G.hud_claim_low then
fN=G.hudStackLow-O>ga-nB
else
fg(lines,dL)
local kK=0
for index,line in ipairs(lines)do
kK=kK+line.h+(index>1 and cs or 0)
end
fN=G.hudStack+O*2+kK>ga-nB
end
if fN then corner=iW-nB end
end
fg(lines,corner or dL)
local aF,total=0,0
for index,line in ipairs(lines)do
if line.w>aF then aF=line.w end
total=total+line.h
if index>1 then total=total+cs end
end
if fh==G.hud_claim and G.round_top_on()and aF>0 then
local room=G.round_top_room()-O*4
if aF>room and room/aF>=gj then
local fit=room/aF
aF,total=0,0
for index,line in ipairs(lines)do
line.at,line.w,line.h=line.at*fit,line.w*fit,line.h*fit
if line.w>aF then aF=line.w end
total=total+line.h
if index>1 then total=total+cs end
end
end
end
local top=lines[1]
local dM=dL*0.5
if corner~=nil then
local half=aF*0.5+O*2
if dM+half>corner-cA then
dM=corner-cA-half
end
end
local x=dM-top.w*0.5
local y=fh(total,O,aF+O*4)
dK.alpha=dK.alpha or gy
if fh==G.hud_claim then
local hd=G.hudClaims
local nC=hd~=nil and hd[#hd]or nil
if nC~=nil then nC.left=(dL-aF)*0.5-O*2 end
end
G.round_plate(dM-aF*0.5-O*2,y-O,
aF+O*4,total+O*2,dK)
local fi=y
for index,line in ipairs(lines)do
if index>1 then fi=fi+cs end
hB(line,G.ink_centred_x(line,dM),fi,gy)
fi=fi+line.h
end
return y,x,top.w,top.h
end
G.ROUND_PLATE_NONE={}
function G.round_plate(x,y,width,height,fO)
local hud=OF.hud
if hud==nil or type(hud.plate)~="function"then
return G.plate(x,y,width,height,fO)
end
fO=fO or G.ROUND_PLATE_NONE
local strip=fO.edge or fO.accent
hud.plate(x,y,width,height,{alpha=(fO.alpha or 255)/255,
strip=strip~=nil and{strip.r or 255,strip.g or 255,strip.b or 255}or nil})
return true
end
function G.ink_centred_x(line,he)
local hud=OF.hud
if hud==nil or type(hud.ink_at)~="function"then return he-line.w*0.5 end
local text=line.segments~=nil and G.segments_text(line.segments)or line.text
local l,r=hud.ink_at(text,line.face,line.at)
if l==nil then return he-line.w*0.5 end
return he-(l+r)*0.5
end
G.BOARD_PLATE={}
do
local oQ,pv,pw={face="board",scale=1},{0,0,0},{key=""}
local pz,mn={},0
end
function G.banner(text,scale,r,g,b,oR,qL)
return f9(G.hud_claim,text,scale,r,g,b,oR,qL)
end
function G.banner_low(text,scale,r,g,b,oS,qM)
return f9(G.hud_claim_low,text,scale,r,g,b,oS,qM)
end
local fj={}
do
G.LABEL_STEPS,G.LABEL_MOST=2,32
local c4={n=0,stamp=nil}
local function hC(s5,s6,s7,s8)
local box=c4
for i=1,box.n*4,4 do
if s5<box[i+2]and s7>box[i]and s6<box[i+3]and s8>box[i+1]then return false end
end
return true
end
local function hD()
local box=c4
local stamp=OF.hudPass or R()
if box.stamp~=stamp then box.n,box.stamp=0,stamp end
end
function G.world_label(md,mf,text,scale,r,g,b,gz)
if type(text)~="string"or text==""then return false end
gz=gz or 255
hD()
local drawn=true
local face=G.title_face(text)
local at=G.hud_scale(face,scale)
if G.asks(OF.edge,"lift")then at=OF.edge.lift(at,OF.edge.cap_rows(face))end
G.in_font(face,function()
local width,height=G.text_size(text,at)
local left=md-width*0.5-O*2
local top=mf-height*0.5-O
local dN,c5=width+O*4,height+O*2
local fP=djui_hud_get_screen_width()
local cM=djui_hud_get_screen_height()
if left<fP and left+dN>0 then
left=math.max(2,math.min(left,fP-dN-2))
end
if top<cM and top+c5>0 then
top=math.max(2,math.min(top,cM-c5-2))
end
if G.in_round_corner(left,top,dN,c5)then
local iX,jY=G.round_meter_box(fP,cM)
local pA=2*cM/240
local jZ=left+dN-(iX-pA)
local nD=top+c5-(jY-pA)
if jZ<=nD then left=left-jZ else top=top-nD end
end
local tries=0
while not hC(left,top,left+dN,top+c5)do
tries=tries+1
if tries>G.LABEL_STEPS or top+c5*2+2>cM then drawn=false return end
top=top+c5+2
end
local box=c4
if box.n<G.LABEL_MOST then
local i=box.n*4
box[i+1],box[i+2],box[i+3],box[i+4]=left,top,left+dN,top+c5
box.n=box.n+1
end
fj.alpha=gz
G.round_plate(left,top,dN,c5,fj)
local lz=left+O*2
local hud=OF.hud
if hud~=nil and type(hud.ink_at)=="function"then
local l,rr=hud.ink_at(text,face,at)
if l~=nil then lz=left+dN*0.5-(l+rr)*0.5 end
end
G.text(text,lz,top+O,at,r,g,b,gz)
end)
return drawn
end
end
local iY=6
local hf=4
function G.banner_meter(top,x,width,share,first,nE,qN)
if type(top)~="number"or type(x)~="number"then return false end
if type(width)~="number"or width<=0 then return false end
G.meter(x,top-iY-(qN or 0),width,hf,
share,first,nE)
return true
end
local hE=11
function G.banner_checks(top,x,done,total,colour,qO)
if type(top)~="number"or type(x)~="number"then return false end
return G.checks(x,top-hE-(qO or 0),
done,total,colour)>0
end
function G.segments_width(kL,scale)
local w=0
for _,r3 in ipairs(kL)do
w=w+G.drawn_width(r3.text,scale)
end
return w
end
function G.segments_text(kM)
local pieces={}
for _,r4 in ipairs(kM)do
pieces[#pieces+1]=tostring(r4.text or"")
end
return table.concat(pieces)
end
do
local iZ="\\".."#(%x*)".."\\"
local j_={[0]=true,[3]=true,[4]=true,[6]=true,[8]=true}
local function i_(j0,i0)
local n=#j0
if not j_[n]then return nil end
if n==0 then return i0.r,i0.g,i0.b end
if n<=4 then
local function one(i)return tonumber(string.sub(j0,i,i),16)*17 end
return one(1),one(2),one(3)
end
return tonumber(string.sub(j0,1,2),16),tonumber(string.sub(j0,3,4),16),
tonumber(string.sub(j0,5,6),16)
end
function G.colour_runs(text,fallback)
local runs={}
if type(text)~="string"then return runs end
local gA=fallback or{r=255,g=255,b=255}
local r,g,b=gA.r,gA.g,gA.b
local at,i1=1,1
while i1<=#text do
local from,to,r5=string.find(text,iZ,i1)
if from==nil then break end
local r6,s9,ta=i_(r5,gA)
if r6==nil then
i1=to+1
else
if from>at then
table.insert(runs,{text=string.sub(text,at,from-1),
r=r,g=g,b=b})
end
r,g,b=r6,s9,ta
at=to+1
i1=at
end
end
if at<=#text then
table.insert(runs,{text=string.sub(text,at),r=r,g=g,b=b})
end
return runs
end
end
function G.runs_width(runs,scale)
local total=0
for _,run in ipairs(runs)do
total=total+G.drawn_width(run.text,scale)
end
return total
end
function G.draw_segments(kN,x,y,scale,lA)
for _,ex in ipairs(kN)do
if ex.raw then
G.text_raw(ex.text,x,y,scale,ex.r,ex.g,ex.b,lA)
else
G.text(ex.text,x,y,scale,ex.r,ex.g,ex.b,lA)
end
x=x+G.drawn_width(ex.text,scale)
end
end
G.BOARD_NAME_LETTERS=10
local b1=0.85
local cB=0.5
local fQ=0.7
local aq=8
local X=5
local gb=12
local ch=18
local fR=4
G.BOARD_NAME_ROOM=150
G.nameRoomRatios={}
G.NAME_ROOM_SAMPLE="abcdefghij..."
function G.name_room_ratio()
if djui_hud_get_font==nil then return 1 end
local face=djui_hud_get_font()
if face==nil or face==FONT_NORMAL then return 1 end
local lB=G.nameRoomRatios[face]
if lB~=nil then return lB end
local here=djui_hud_measure_text(G.NAME_ROOM_SAMPLE)
local i2=G.in_font(FONT_NORMAL,function()
return djui_hud_measure_text(G.NAME_ROOM_SAMPLE)
end)
local i3=1
if type(here)=="number"and type(i2)=="number"and here>0 and i2>0 then
i3=math.min(1,here/i2)
end
G.nameRoomRatios[face]=i3
return i3
end
local el=52
function G.board_bottom()
local height=djui_hud_get_screen_height()
return height-height*dG-el
end
local function b2(scale)
return G.line_height(scale)+fR*scale/b1
end
function G.board_fit(count,headings,top,bottom,want)
want=want or b1
local room=bottom-top
local scale=want
while scale>=0.6-1e-6 do
local line=b2(scale)
if(count+headings)*line+X*2*headings<=room then
return scale,1,line,true
end
scale=scale-0.05
end
scale=math.min(want,fQ)
local half=math.ceil(count/2)
while scale>=cB-1e-6 do
local line=b2(scale)
if(half+headings)*line+X*2*headings<=room then
return scale,2,line,true
end
scale=scale-0.05
end
return cB,2,b2(cB),false
end
local hg={}
local bN=0
function G.board_name(name,scale,room)
if type(name)~="string"then name=tostring(name or"")end
local face=djui_hud_get_font~=nil and djui_hud_get_font()or 0
local key=(math.floor(room)*1000+math.floor(scale*100+0.5))*8
+((tonumber(face)or 0)+1)
local dO=hg[name]
if dO~=nil then
local pB=dO[key]
if pB~=nil then return pB end
else
if bN>2048 then hg={}bN=0 end
dO={}
hg[name]=dO
end
local most=G.BOARD_NAME_LETTERS+3
local cut=G.shorten(name,most)
while most>4 and G.width(cut,scale)>room do
most=most-1
cut=G.shorten(name,most)
end
dO[key]=cut
bN=bN+1
return cut
end
local lC={}
local function i4(place)
local mark=lC[place]
if mark==nil then
mark=tostring(place)..".  "
lC[place]=mark
end
return mark
end
local mo=40
local dg={}
function G.board_measure(y,title,rows,qP)
return G.in_font(G.round_board_face(),function()
return G.board_measure_here(y,title,rows,qP)
end)
end
function G.board_measure_here(y,title,rows,bI)
bI=bI or dg
local count=math.min(#rows,bI.max or#rows)
local headings=(title~=nil and title~="")and 1 or 0
local scale,bb,line=bI.scale,bI.columns,nil
if scale==nil or bb==nil then
scale,bb,line=G.board_fit(count,headings,y-X,
bI.bottom or G.board_bottom(),scale or b1)
else
line=b2(scale)
end
local c6=G.BOARD_NAME_ROOM*scale/b1
*G.name_room_ratio()*(bI.wide or 1)
local per=bb==2 and math.ceil(count/2)or count
local edge=OF.edgeend
if edge~=nil and type(edge.board_span)=="function"then
local tw,qQ=edge.board_span(title,rows,count,line,headings,bb,bI.wide,bI.share,
bI.titleRight)
return scale,bb,line,per,0,0,0,tw,math.max(0,qQ-aq*2),
c6,headings
end
local gB,gC,dP=0,0,0
local smooth=G.round_board_face()==_G["FONT_ALIASED"]
for place=1,count do
local entry=rows[place]
if entry.place~=nil then
local w=G.width(i4(entry.place),scale)
if w>gB then gB=w end
end
local cut=G.board_name(entry.name,scale,c6)
local w=G.width(cut,scale)
if smooth and cut~=entry.name then
w=math.max(w,math.min(G.width(entry.name,scale),c6))
end
if w>gC then gC=w end
if entry.right~=nil then
w=G.width(entry.right,scale)
if w>dP then dP=w end
end
end
local ea=gB+gC+(dP>0 and(gb+dP)or 0)
if bI.wide~=nil and bI.wide>1 then
ea=ea+gb*(bI.wide-1)*2
end
local hh=ea*bb+(bb==2 and ch or 0)
if headings>0 then
local j1=G.board_title_size(title,scale)
if j1>hh then hh=j1 end
end
return scale,bb,line,per,gB,gC,dP,ea,hh,
c6,headings
end
function G.board_box(x,y,title,rows,qR)
local _,_,line,per,_,_,_,_,nF,_,headings=
G.board_measure(y,title,rows,qR)
return x-aq,y-X,nF+aq*2,
line*(per+headings)+X*2
end
function G.stack_bottom_over(left,oT)
local hi=G.hudClaims
if hi==nil or R()~=aZ then return nil end
local nG=djui_hud_get_screen_width()
local bottom=nil
for index=1,#hi do
local i5=hi[index]
local from=i5.left
if from~=nil and from<oT and nG-from>left then
local under=i5.y+i5.height
if bottom==nil or under>bottom then bottom=under end
end
end
return bottom
end
local function ey(x,y,nH)
local bottom=G.stack_bottom_over(x-aq,x+nH+aq)
if bottom==nil then return y end
return math.max(y,bottom+X+2)
end
function G.board_top(x,y,width)
return ey(x,y,width or 300)
end
G.boardBoxes={}
G.boardBoxCount=0
G.boardBoxFrame=nil
function G.note_board(x,y,w,h)
local stamp=R()
local w0,r7=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if stamp~=G.boardBoxFrame or w0~=G.boardBoxW or r7~=G.boardBoxH then
G.boardBoxCount=0
G.boardBoxFrame,G.boardBoxW,G.boardBoxH=stamp,w0,r7
end
local n=G.boardBoxCount
local gD=G.boardBoxes
gD[n+1],gD[n+2],gD[n+3],gD[n+4]=x,y,x+w,y+h
G.boardBoxCount=n+4
end
function G.boards_now()
if G.boardBoxFrame~=R()or G.boardBoxW~=djui_hud_get_screen_width()
or G.boardBoxH~=djui_hud_get_screen_height()then
return nil,0
end
return G.boardBoxes,G.boardBoxCount
end
function G.board_floor(tb,tc,top)
local stamp=R()
local at=G.boardBoxFrame
if at==nil or stamp==nil or(at~=stamp and at~=stamp-1)
or G.boardBoxW~=djui_hud_get_screen_width()or G.boardBoxH~=djui_hud_get_screen_height()then
return nil
end
local gE,floor,half=G.boardBoxes,nil,djui_hud_get_screen_width()*0.5
for index=1,G.boardBoxCount,4 do
local pC,nI,pD=gE[index],gE[index+1],gE[index+2]
if tc>pC and tb<pD and(pC+pD)*0.5<half and gE[index+3]>top and nI>=top then
if floor==nil or nI<floor then floor=nI end
end
end
return floor
end
function G.on_a_board(td,tf,tg,th)
if G.boardBoxFrame~=R()or G.boardBoxW~=djui_hud_get_screen_width()
or G.boardBoxH~=djui_hud_get_screen_height()then
return false
end
local gF=G.boardBoxes
for index=1,G.boardBoxCount,4 do
if tg>gF[index]and td<gF[index+2]and th>gF[index+1]
and tf<gF[index+3]then
return true
end
end
return false
end
function G.right_of_boards(ti,tj,tk,tl)
if G.boardBoxFrame~=R()or G.boardBoxW~=djui_hud_get_screen_width()
or G.boardBoxH~=djui_hud_get_screen_height()then
return nil
end
local gG,half,gH=G.boardBoxes,djui_hud_get_screen_width()*0.5,nil
for index=1,G.boardBoxCount,4 do
local pE,r8,lD,r9=gG[index],gG[index+1],gG[index+2],gG[index+3]
if tk>pE and ti<lD and tl>r8 and tj<r9 and(pE+lD)*0.5<half then
if gH==nil or lD>gH then gH=lD end
end
end
return gH
end
function G.clear_of_boards(x,y,eb)
local width=djui_hud_get_screen_width()
if G.boardBoxFrame~=R()or G.boardBoxW~=width
or G.boardBoxH~=djui_hud_get_screen_height()then
return x,y
end
local gI=G.boardBoxes
local half=width*0.5
for index=1,G.boardBoxCount,4 do
local qS,tm,qT,tn=gI[index],gI[index+1],
gI[index+2],gI[index+3]
if x+eb>qS and x-eb<qT and y+eb*0.5>tm
and y-eb*0.5<tn then
if(qS+qT)*0.5<half then x=qT+eb else x=qS-eb end
end
end
return x,y
end
G.boardsDrawn=0
function G.board(x,y,title,rows,fS)
fS=fS or dg
G.boardsDrawn=G.boardsDrawn+1
local count=math.min(#rows,fS.max or#rows)
local scale,h3,line,per,lE,_,_,h4,fk,hj,
headings=G.board_measure(y,title,rows,fS)
local moved=ey(x,y,fk)
if moved~=y then
y=moved
scale,h3,line,per,lE,_,_,h4,fk,hj,
headings=G.board_measure(y,title,rows,fS)
end
local ec=per
if G.asks(OF.hud,"band_area")then
local fT,i6=OF.hud.band_area()
if fT~=nil and y-X<i6
and y+line*(per+headings)+X>fT then
ec=math.min(per,math.floor((fT-2-X-y)/line)-headings)
if ec<1 then
G.boardClipped=per
return y
end
end
end
G.boardClipped=per-ec
local height=line*(ec+headings)
G.note_board(x-aq,y-X,fk+aq*2,
height+X*2)
local h5=djui_hud_get_font~=nil and djui_hud_get_font()or nil
OF.edgeend.board(x,y,title,rows,fS,count,line,per,lE,h4,fk,hj,headings,
ec<per and ec or nil,h3,aq,X,ch,height)
if h5~=nil then djui_hud_set_font(h5)end
return y+height+X
end
local mg,mh=18,10
local lF={}
OF.LEVELS={
{name="Castle Grounds",group="Castle",level=LEVEL_CASTLE_GROUNDS,area=1,act=0},
{name="Castle Lobby",group="Castle",level=LEVEL_CASTLE,area=1,act=0},
{name="Castle Upstairs",group="Castle",level=LEVEL_CASTLE,area=2,act=0},
{name="Castle Basement",group="Castle",level=LEVEL_CASTLE,area=3,act=0},
{name="Castle Courtyard",group="Castle",level=LEVEL_CASTLE_COURTYARD,area=1,act=0},
{name="Bob-omb Battlefield",group="Courses",level=LEVEL_BOB,area=1,act=1},
{name="Whomp's Fortress",group="Courses",level=LEVEL_WF,area=1,act=1},
{name="Jolly Roger Bay",group="Courses",level=LEVEL_JRB,area=1,act=1},
{name="Jolly Roger Bay - Inside the Ship",group="Courses",level=LEVEL_JRB,area=2,act=1},
{name="Cool, Cool Mountain",group="Courses",level=LEVEL_CCM,area=1,act=1},
{name="Cool, Cool Mountain - Slide",group="Courses",level=LEVEL_CCM,area=2,act=1},
{name="Big Boo's Haunt",group="Courses",level=LEVEL_BBH,area=1,act=1},
{name="Hazy Maze Cave",group="Courses",level=LEVEL_HMC,area=1,act=1},
{name="Lethal Lava Land",group="Courses",level=LEVEL_LLL,area=1,act=1},
{name="Lethal Lava Land - Volcano",group="Courses",level=LEVEL_LLL,area=2,act=1},
{name="Shifting Sand Land",group="Courses",level=LEVEL_SSL,area=1,act=1},
{name="Shifting Sand Land - Pyramid",group="Courses",level=LEVEL_SSL,area=2,act=1},
{name="Dire, Dire Docks",group="Courses",level=LEVEL_DDD,area=1,act=1},
{name="Snowman's Land",group="Courses",level=LEVEL_SL,area=1,act=1},
{name="Snowman's Land - Igloo",group="Courses",level=LEVEL_SL,area=2,act=1},
{name="Wet-Dry World",group="Courses",level=LEVEL_WDW,area=1,act=1},
{name="Tall, Tall Mountain",group="Courses",level=LEVEL_TTM,area=1,act=1},
{name="Tall, Tall Mountain - Slide",group="Courses",level=LEVEL_TTM,area=2,act=1},
{name="Tiny-Huge Island (huge)",group="Courses",level=LEVEL_THI,area=1,act=1},
{name="Tiny-Huge Island (tiny)",group="Courses",level=LEVEL_THI,area=2,act=1},
{name="Tiny-Huge Island - Red Coin Cave",group="Courses",level=LEVEL_THI,area=3,act=1},
{name="Tick Tock Clock",group="Courses",level=LEVEL_TTC,area=1,act=1},
{name="Rainbow Ride",group="Courses",level=LEVEL_RR,area=1,act=1},
{name="Bowser in the Dark World",group="Bowser",level=LEVEL_BITDW,area=1,act=0},
{name="Bowser in the Fire Sea",group="Bowser",level=LEVEL_BITFS,area=1,act=0},
{name="Bowser in the Sky",group="Bowser",level=LEVEL_BITS,area=1,act=0},
{name="Bowser 1 Arena",group="Bowser",level=LEVEL_BOWSER_1,area=1,act=0},
{name="Bowser 2 Arena",group="Bowser",level=LEVEL_BOWSER_2,area=1,act=0},
{name="Bowser 3 Arena",group="Bowser",level=LEVEL_BOWSER_3,area=1,act=0},
{name="Princess's Secret Slide",group="Secret",secret=true,level=LEVEL_PSS,area=1,act=0},
{name="Cavern of the Metal Cap",group="Secret",secret=true,level=LEVEL_COTMC,area=1,act=0},
{name="Tower of the Wing Cap",group="Secret",secret=true,level=LEVEL_TOTWC,area=1,act=0},
{name="Vanish Cap under the Moat",group="Secret",secret=true,level=LEVEL_VCUTM,area=1,act=0},
{name="Wing Mario over the Rainbow",group="Secret",secret=true,level=LEVEL_WMOTR,area=1,act=0},
{name="The Secret Aquarium",group="Secret",secret=true,level=LEVEL_SA,area=1,act=0},
}
OF.LEVEL_GROUPS={"Castle","Courses","Bowser","Secret"}
OF.WAYPOINT_GROUP="Waypoints"
OF.BOWSER_GROUP="Bowser"
function G.waypoint_destinations()
if OF.waypoints==nil or OF.waypoints.list==nil then return{}end
local list={}
for _,point in ipairs(OF.waypoints.list())do
table.insert(list,{
name=point.name,
group=OF.WAYPOINT_GROUP,
level=point.level,area=point.area,act=point.act,
point=point,
})
end
return list
end
local h6={
{word="lava",types={"SURFACE_BURNING"}},
{word="quicksand",types={"SURFACE_SHALLOW_QUICKSAND",
"SURFACE_DEEP_QUICKSAND","SURFACE_INSTANT_QUICKSAND",
"SURFACE_DEEP_MOVING_QUICKSAND","SURFACE_SHALLOW_MOVING_QUICKSAND",
"SURFACE_QUICKSAND","SURFACE_MOVING_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND"}},
{word="pits",types={"SURFACE_DEATH_PLANE"}},
{word="wind",types={"SURFACE_HORIZONTAL_WIND","SURFACE_VERTICAL_WIND"}},
{word="ice",types={"SURFACE_ICE"}},
}
G.HAZARDS=h6
G.hazardsRead={}
function G.level_hazards(level,area)
if type(level)~="number"then return{}end
area=area or 1
local key=level*16+area
if G.hazardsRead[key]~=nil then return G.hazardsRead[key]end
local i7={}
local get=_G.smlua_collision_util_get_level_collision
local find=_G.smlua_collision_util_find_surface_types
if type(get)=="function"and type(find)=="function"
and level>=0 and level<(LEVEL_COUNT or 39)then
local ok,collision=pcall(get,level,area)
local i8=nil
if ok and collision~=nil then
local found
ok,found=pcall(find,collision)
if ok and type(found)=="table"then i8=found end
end
if i8~=nil then
local present={}
for _,t in pairs(i8)do present[t]=true end
for _,j2 in ipairs(h6)do
for _,name in ipairs(j2.types)do
local value=_G[name]
if value~=nil and present[value]then
local word=j2.word
if word=="lava"and level==LEVEL_SL then
word="icy water"
end
table.insert(i7,word)
break
end
end
end
end
end
G.hazardsRead[key]=i7
return i7
end
function G.level_hazard_line(level,area)
local lG=G.level_hazards(level,area)
if#lG==0 then return nil end
return table.concat(lG,", ")
end
OF.VENUE_GROUP="Venues"
function G.venue_destinations()
local list={}
if OF.arena==nil or type(OF.arena.PLACES)~="table"then return list end
local fl={}
for _,entry in ipairs(G.custom_levels())do fl[entry.level]=true end
for _,place in ipairs(OF.arena.PLACES)do
if place.venue==true and type(place.level)=="number"
and fl[place.level]then
table.insert(list,{
name=place.name,
group=OF.VENUE_GROUP,
level=place.level,
area=place.area or 1,
act=place.act or 1,
custom=true,
key=place.key,
})
end
end
return list
end
OF.MODEMAP_GROUP="Game Mode Maps"
OF.MODEMAP_PREFIX="Game Mode Maps: "
function G.modemap_modes()
local out={}
local list=OF.gamemodes~=nil and OF.gamemodes.LIST or nil
if type(list)~="table"or not G.asks(OF.gamemodes,"rooms_for")then return out end
local ed={}
for _,entry in ipairs(G.venue_destinations())do
ed[tostring(entry.level)..":"..tostring(entry.area or 1)]=entry
end
if next(ed)==nil then return out end
local kO=G.levelMemo
local aL=nil
if kO then
aL=kO.rooms
if aL==nil then aL={}kO.rooms=aL end
end
for _,mode in ipairs(list)do
local ok,rooms
local kept=aL~=nil and aL[mode.key]or nil
if kept~=nil then
ok,rooms=kept[1],kept[2]
else
ok,rooms=pcall(OF.gamemodes.rooms_for,mode.key)
if aL~=nil then aL[mode.key]={ok,rooms}end
end
if ok and type(rooms)=="table"then
local fU,nJ={},{}
for _,place in ipairs(rooms)do
local at=tostring(place.level)..":"..tostring(place.area or 1)
if place.venue==true and ed[at]~=nil and not nJ[at]then
nJ[at]=true
table.insert(fU,ed[at])
end
end
if#fU>0 then
table.insert(out,{key=mode.key,name=mode.name or mode.key,entries=fU})
end
end
end
return out
end
G.levelsAhead={rooms={},cursor=1}
function G.levels_ahead_step(frames)
local list=OF.gamemodes~=nil and OF.gamemodes.LIST or nil
if type(list)~="table"or#list==0 or not G.asks(OF.gamemodes,"rooms_for")then return 0 end
local A=G.levelsAhead
if A.custom==nil then
A.custom=G.custom_levels_read()
return 1
end
if A.venueIndex==nil and OF.venues~=nil and type(OF.venues.at_walk)=="function"then
local index={}
OF.venues.at_walk(nil,nil,index)
A.venueIndex=index
return 1
end
local share=math.ceil(#list/math.max(1,(frames or 3)-2))
local n=0
while n<share and A.cursor<=#list do
local mode=list[A.cursor]
A.cursor=A.cursor+1
if mode~=nil and mode.key~=nil and A.rooms[mode.key]==nil then
local ok,rooms=pcall(OF.gamemodes.rooms_for,mode.key)
A.rooms[mode.key]={ok,rooms}
n=n+1
end
end
return n
end
function G.levels_ahead_take()
local A=G.levelsAhead
local qU={rooms=A.rooms,custom=A.custom,venueIndex=A.venueIndex}
G.levels_ahead_drop()
return qU
end
function G.levels_ahead_drop()
G.levelsAhead={rooms={},cursor=1}
end
function G.modemap_union()
local cN={}
for _,m in ipairs(G.modemap_modes())do
for _,entry in ipairs(m.entries)do
local at=tostring(entry.level)..":"..tostring(entry.area or 1)
cN[at]=cN[at]or{}
table.insert(cN[at],m.name)
end
end
local out={}
for _,entry in ipairs(G.venue_destinations())do
local at=tostring(entry.level)..":"..tostring(entry.area or 1)
if cN[at]then
entry.modes=cN[at]
table.insert(out,entry)
end
end
return out
end
OF.BOSS_GROUP="Boss arenas"
OF.BOSS_ARENAS={wardenrest="Vorhelm, the Elemental Warden",felledgrove="Liorah, the Thornbound Dancer",
hollowloom="Skarnith, the Webmother",
slagpit="Ferrox, the Siege Colossus"}
function G.boss_destinations()
local out={}
for _,entry in ipairs(G.venue_destinations())do
local nK=entry.key~=nil and OF.BOSS_ARENAS[entry.key]or nil
if nK~=nil then
entry.group=OF.BOSS_GROUP
entry.name=entry.name.." - "..nK
table.insert(out,entry)
end
end
return out
end
OF.TILES_GROUP="The Tiles"
function G.tiles_destinations()
local list={}
local A=OF.arena
if A==nil or type(A.TILES)~="table"or A.find==nil then return list end
local fm={}
for _,entry in ipairs(G.custom_levels())do fm[entry.level]=true end
for _,key in ipairs(A.TILES)do
local place=A.find(key)
if place~=nil and type(place.level)=="number"and fm[place.level]then
table.insert(list,{
name=place.name,
group=OF.TILES_GROUP,
level=place.level,
area=place.area or 1,
act=place.act or 1,
custom=true,
key=place.key,
})
end
end
return list
end
function G.on_planet()
local GP=OF.gravplanet
if GP==nil or GP.on~=true or type(GP.gap)~="function"then return false end
return not(type(GP.flat)=="function"and GP.flat())
end
function G.lean_frame(i)
local tp=OF.gravplayer
if tp==nil or type(tp.frame_of)~="function"or i==nil then return nil end
local nL=tp.frame_of(i)
if nL==nil or nL==0 then return nil end
local m=gMarioStates[i]
local C=OF.gravcollide
if m~=nil and C~=nil and type(C.active_for)=="function"and C.active_for(m)then return nil end
return nL
end
function G.lean_angles(i,i9,yaw,kP)
local oU=OF.gravplanet
if oU==nil or oU.on~=true or type(oU.lean_angles)~="function"then
local pF=G.lean_frame(i)
if pF==nil then return i9,yaw,kP end
local A=OF.gravaxes.AXES[pF]
return OF.gravaxes.world_euler(A[1],A[2],A[3],i9 or 0,yaw or 0,kP or 0)
end
return oU.lean_angles(i,i9,yaw,kP)
end
function G.lean_vec(i,x,y,z)
local oV=OF.gravplanet
if oV==nil or oV.on~=true or type(oV.lean_vec)~="function"then
local pG=G.lean_frame(i)
if pG==nil then return x,y,z end
return OF.gravaxes.to_world(pG,x,y,z)
end
return oV.lean_vec(i,x,y,z)
end
function G.lean_point(i,x,y,z)
local oW=OF.gravplanet
if oW==nil or oW.on~=true or type(oW.lean_point)~="function"then
local pH=G.lean_frame(i)
if pH==nil then return x,y,z end
local p=gMarioStates[i].pos
local dx,dy,dz=OF.gravaxes.to_world(pH,x-p.x,y-p.y,z-p.z)
return p.x+dx,p.y+dy,p.z+dz
end
return oW.lean_point(i,x,y,z)
end
function G.thrower_frame(sb)
local tq=OF.gravplayer
if sb==nil or tq==nil or type(tq.frame_of)~="function"then return 0 end
return tq.frame_of(sb)or 0
end
function G.thrower_frame_global(sd)
if sd==nil or type(network_local_index_from_global)~="function"then return 0 end
local qV=network_local_index_from_global(sd)
if type(qV)~="number"or qV<0 then return 0 end
return G.thrower_frame(qV)
end
function G.pull_of(lH,x,y,z)
if G.on_planet()then return G.down_at(x,y,z)end
if lH==nil or lH==0 or OF.gravaxes==nil or not OF.gravaxes.valid(lH)then return 0,-1,0 end
return OF.gravaxes.to_world(lH,0,-1,0)
end
G.flyState=G.flyState or setmetatable({},{__mode="k"})
G.FLY_RADIUS=30
G.FLY_WALL_LIFT=20
G.FLY_STEP=78
function G.frame_fly(o,fo,qW,pI,ground)
local M=OF.gravaxes
if o==nil or M==nil or not M.valid(fo)or fo==0 then return false end
local pJ=ACTIVE_FLAG_FAR_AWAY or 2
if not G.has_flag(o.activeFlags or 0,pJ)then o.activeFlags=G.add_flag(o.activeFlags or 0,pJ)end
local st=G.flyState[o]
if st==nil then
st={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
G.flyState[o]=st
end
local nM,oX,nN=M.to_local(fo,st.x,st.y,st.z)
local yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
local hk=tonumber(o.oForwardVel)or 0
local vy=(tonumber(o.oVelY)or 0)-(qW or 0)
if vy<-75 then vy=-75 end
local sx,sz=sins(yaw),coss(yaw)
local nO,ny,nP=nM+sx*hk,oX+vy,nN+sz*hk
if pI~=nil then
local nQ=OF.gravplayer~=nil and OF.gravplayer.frame_cast or nil
if nQ~=nil and hk>0 then
local qX,tr=G.FLY_WALL_LIFT,G.FLY_RADIUS
local oY,_,qY,pK=nQ(fo,nM,oX+qX,nN,sx*(hk+tr),ny-oX,sz*(hk+tr))
if oY~=nil then
local d=math.sqrt((oY-nM)*(oY-nM)+(qY-nN)*(qY-nN))
if math.abs(pK)<0.5 then
local go=math.max(0,d-tr)
if go<hk then nO,nP=nM+sx*go,nN+sz*go end
elseif pK>=0.5 and d<hk then
nO,nP=oY,qY
end
end
end
local h=nil
local top=math.max(oX,ny)+G.FLY_STEP
if ground~=nil then
h=ground(M.to_world(fo,nO,ny,nP))
elseif OF.gravplayer~=nil and type(OF.gravplayer.ground_under)=="function"then
local ts,py,tt=M.to_world(fo,nO,ny,nP)
local tu,_,_,_,tv=OF.gravplayer.ground_under(fo,ts,py,tt,top-ny,200+math.max(0,-vy))
if tu~=nil then h=tv end
end
if h~=nil and ny<=h then
ny=h
if vy<0 then vy=pI end
end
end
o.oVelY=vy
local wx,wy,wz=M.to_world(fo,nO,ny,nP)
o.oPosX,o.oPosY,o.oPosZ=wx,wy,wz
st.x,st.y,st.z=wx,wy,wz
local copy=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 8
local flags=math.tointeger(tonumber(o.oFlags)or 0)or 0
if flags&copy~=0 then o.oFlags=flags&~copy end
local fp=o.header~=nil and o.header.gfx or nil
if fp~=nil and fp.pos~=nil then
local off=tonumber(o.oGraphYOffset)or 0
local ty,tA,tB=M.to_world(fo,0,1,0)
fp.pos.x,fp.pos.y,fp.pos.z=wx+ty*off,wy+tA*off,wz+tB*off
if fp.angle~=nil then
fp.angle.x=math.floor(tonumber(o.oFaceAnglePitch)or 0)
fp.angle.y=math.floor(tonumber(o.oFaceAngleYaw)or 0)
fp.angle.z=math.floor(tonumber(o.oFaceAngleRoll)or 0)
end
end
return true
end
function G.down_at(x,y,z)
local oZ=OF.gravplanet
if oZ==nil or oZ.on~=true or type(oZ.down_at)~="function"then return 0,-1,0 end
return oZ.down_at(x,y,z)
end
function G.place_gap(se,py,sf,sg,sy,sh)
if G.on_planet()then return OF.gravplanet.gap(se,py,sf,sg,sy,sh)end
local dx,dz=se-sg,sf-sh
return math.sqrt(dx*dx+dz*dz),py-sy
end
function G.lift_point(x,y,z,nR)
if G.on_planet()then return OF.gravplanet.lift_point(x,y,z,nR or 0)end
return x,y+(nR or 0),z
end
function G.view_up()
if G.on_planet()and type(OF.gravplanet.view_up)=="function"then return OF.gravplanet.view_up()end
return 0,1,0
end
function G.yaw_toward(x,y,z,tx,tC,tz)
if G.on_planet()then
local si,M=OF.gravplanet,OF.gravaxes
local _,tD,tE,tF=si.planet_of(x,y,z)
local q={si.chart(tD,tE,tF)}
local tG,_,tH=M.quat_rotate(q[1],-q[2],-q[3],-q[4],tx-x,tC-y,tz-z)
return M.yaw_of(tG,tH)
end
if atan2s==nil then return nil end
if math.abs(tx-x)<1e-6 and math.abs(tz-z)<1e-6 then return nil end
return atan2s(tz-z,tx-x)
end
function G.planet_ground(x,y,z,over)
if not G.on_planet()then return nil end
local tI,tJ,tK=OF.gravplanet.ground_point(x,y,z,over)
return tI,tJ,tK
end
function G.camera_axes()
local L=gLakituState
if L==nil or L.pos==nil or L.focus==nil then return nil end
local kQ,mi,kR=L.focus.x-L.pos.x,L.focus.y-L.pos.y,L.focus.z-L.pos.z
local lI=math.sqrt(kQ*kQ+mi*mi+kR*kR)
if lI<0.001 then return nil end
kQ,mi,kR=kQ/lI,mi/lI,kR/lI
local o_,by,o0=-kQ,-mi,-kR
local mj,mk=kQ,kR
local qZ=math.sqrt(mj*mj+mk*mk)
if qZ>1e-6 then mj,mk=-mj/qZ,-mk/qZ else mj,mk=0,0 end
local nS=(L.roll or 0)*math.pi/0x8000
local sj,tL=math.sin(nS),math.cos(nS)
local ux,uy,uz=sj*mk,tL,-sj*mj
local rx,ry,rz=uy*o0-uz*by,uz*o_-ux*o0,ux*by-uy*o_
local rl=math.sqrt(rx*rx+ry*ry+rz*rz)
if rl<1e-6 then return nil end
rx,ry,rz=rx/rl,ry/rl,rz/rl
ux,uy,uz=by*rz-o0*ry,o0*rx-o_*rz,o_*ry-by*rx
return rx,ry,rz,ux,uy,uz,kQ,mi,kR
end
OF.PLANET_GROUP="Planets"
function G.planet_here(key)return OF.mappacks==nil or OF.mappacks.has(key)end
OF.PLANETS={"littlemoon"}
function G.planet_destinations()
local out={}
local want={}
for i,key in ipairs(OF.PLANETS)do
if G.planet_here(key)then want[key]=i end
end
for _,entry in ipairs(G.venue_destinations())do
if entry.key~=nil and want[entry.key]~=nil then
table.insert(out,{
name=entry.name,group=OF.PLANET_GROUP,level=entry.level,area=entry.area,
act=entry.act,custom=true,key=entry.key,
})
end
end
table.sort(out,function(a,b)return want[a.key]<want[b.key]end)
return out
end
function G.venue_other()
local fV={}
for _,entry in ipairs(G.boss_destinations())do
fV[tostring(entry.level)..":"..tostring(entry.area or 1)]=true
end
for _,entry in ipairs(G.modemap_union())do
fV[tostring(entry.level)..":"..tostring(entry.area or 1)]=true
end
local out={}
for _,entry in ipairs(G.venue_destinations())do
if not fV[tostring(entry.level)..":"..tostring(entry.area or 1)]then
table.insert(out,entry)
end
end
return out
end
function G.levels_in_group(group)
if group==OF.VENUE_GROUP then return G.venue_other()end
if group==OF.BOSS_GROUP then return G.boss_destinations()end
if group==OF.TILES_GROUP then return G.tiles_destinations()end
if group==OF.PLANET_GROUP then return G.planet_destinations()end
if group==OF.MODEMAP_GROUP then return G.modemap_union()end
if type(group)=="string"and string.sub(group,1,#OF.MODEMAP_PREFIX)==OF.MODEMAP_PREFIX then
local name=string.sub(group,#OF.MODEMAP_PREFIX+1)
for _,m in ipairs(G.modemap_modes())do
if m.name==name then return m.entries end
end
return{}
end
if group=="Mod levels"then
local venue={}
for _,entry in ipairs(G.venue_destinations())do venue[entry.level]=true end
for _,entry in ipairs(G.tiles_destinations())do venue[entry.level]=true end
if OF.arena~=nil and type(OF.arena.PLACES)=="table"then
for _,place in ipairs(OF.arena.PLACES)do
if place.noTravel==true then
if type(place.level)=="number"then venue[place.level]=true end
venue[place.name]=true
end
end
end
local list={}
for _,entry in ipairs(G.custom_levels())do
if not venue[entry.level]and not venue[entry.name]then table.insert(list,entry)end
end
return list
end
if group==OF.WAYPOINT_GROUP then return G.waypoint_destinations()end
local list={}
for _,entry in ipairs(OF.LEVELS)do
if entry.group==group and G.place_exists(entry)then table.insert(list,entry)end
end
return list
end
function G.place_exists(entry)
if type(entry)~="table"or not G.asks(OF.romhack,"has_area")then return true end
return OF.romhack.has_area(entry.level,entry.area)~=false
end
function G.level_groups()
local groups={}
for _,group in ipairs(OF.LEVEL_GROUPS)do
if#G.levels_in_group(group)>0 then table.insert(groups,group)end
end
if#G.tiles_destinations()>0 then table.insert(groups,OF.TILES_GROUP)end
if#G.planet_destinations()>0 then table.insert(groups,OF.PLANET_GROUP)end
if#G.boss_destinations()>0 then table.insert(groups,OF.BOSS_GROUP)end
if#G.venue_other()>0 then table.insert(groups,OF.VENUE_GROUP)end
if#G.modemap_union()>0 then table.insert(groups,OF.MODEMAP_GROUP)end
if#G.levels_in_group("Mod levels")>0 then table.insert(groups,"Mod levels")end
if#G.waypoint_destinations()>0 then
table.insert(groups,OF.WAYPOINT_GROUP)
end
return groups
end
OF.COURSES={
{num=COURSE_BOB,name="Bob-omb Battlefield",level=LEVEL_BOB},
{num=COURSE_WF,name="Whomp's Fortress",level=LEVEL_WF},
{num=COURSE_JRB,name="Jolly Roger Bay",level=LEVEL_JRB},
{num=COURSE_CCM,name="Cool, Cool Mountain",level=LEVEL_CCM},
{num=COURSE_BBH,name="Big Boo's Haunt",level=LEVEL_BBH},
{num=COURSE_HMC,name="Hazy Maze Cave",level=LEVEL_HMC},
{num=COURSE_LLL,name="Lethal Lava Land",level=LEVEL_LLL},
{num=COURSE_SSL,name="Shifting Sand Land",level=LEVEL_SSL},
{num=COURSE_DDD,name="Dire, Dire Docks",level=LEVEL_DDD},
{num=COURSE_SL,name="Snowman's Land",level=LEVEL_SL},
{num=COURSE_WDW,name="Wet-Dry World",level=LEVEL_WDW},
{num=COURSE_TTM,name="Tall, Tall Mountain",level=LEVEL_TTM},
{num=COURSE_THI,name="Tiny-Huge Island",level=LEVEL_THI},
{num=COURSE_TTC,name="Tick Tock Clock",level=LEVEL_TTC},
{num=COURSE_RR,name="Rainbow Ride",level=LEVEL_RR},
}
G.PAINTING_WIDTH=64
G.PAINTING_HALF=32
G.PAINTINGS={
[COURSE_BOB]={bottom="inside_castle_seg7_texture_0700B800",
top="inside_castle_seg7_texture_0700A800"},
[COURSE_CCM]={bottom="inside_castle_seg7_texture_0700D800",
top="inside_castle_seg7_texture_0700C800"},
[COURSE_WF]={bottom="inside_castle_seg7_texture_0700F800",
top="inside_castle_seg7_texture_0700E800"},
[COURSE_JRB]={bottom="inside_castle_seg7_texture_07011800",
top="inside_castle_seg7_texture_07010800"},
[COURSE_LLL]={bottom="inside_castle_seg7_texture_07012800",
top="inside_castle_seg7_texture_07013800"},
[COURSE_SSL]={bottom="inside_castle_seg7_texture_07015800",
top="inside_castle_seg7_texture_07014800"},
[COURSE_WDW]={bottom="inside_castle_seg7_texture_07018800",
top="inside_castle_seg7_texture_07017800"},
[COURSE_THI]={bottom="inside_castle_seg7_texture_0701A800",
top="inside_castle_seg7_texture_07019800"},
[COURSE_TTM]={bottom="inside_castle_seg7_texture_0701C800",
top="inside_castle_seg7_texture_0701B800"},
[COURSE_TTC]={bottom="inside_castle_seg7_texture_0701E800",
top="inside_castle_seg7_texture_0701D800"},
[COURSE_SL]={bottom="inside_castle_seg7_texture_07020800",
top="inside_castle_seg7_texture_0701F800"},
}
G.PAINTING_FACES={}
for course,key in pairs({
[COURSE_BOB]="bob",[COURSE_CCM]="ccm",[COURSE_WF]="wf",[COURSE_JRB]="jrb",
[COURSE_LLL]="lll",[COURSE_SSL]="ssl",[COURSE_WDW]="wdw",[COURSE_THI]="thihuge",
[COURSE_TTM]="ttm",[COURSE_TTC]="ttc",[COURSE_SL]="sl",
})do
G.PAINTING_FACES[course]={top="of_pnt_"..key.."_top",bottom="of_pnt_"..key.."_bottom"}
end
G.VANILLA_ART={
[COURSE_BOB]="bob",[COURSE_WF]="wf",[COURSE_JRB]="jrb",[COURSE_CCM]="ccm",[COURSE_LLL]="lll",
[COURSE_WDW]="wdw",[COURSE_TTM]="ttm",[COURSE_TTC]="ttc",
}
G.VANILLA_ART_KEYS={}
for _,entry in ipairs(OF.COURSES)do
local key=G.VANILLA_ART[entry.num]
if key~=nil then
G.VANILLA_ART_KEYS[#G.VANILLA_ART_KEYS+1]=key
local j3=G.PAINTINGS[entry.num]
OF.retint=OF.retint or{}
OF.retint.wantPaintings=OF.retint.wantPaintings or{}
table.insert(OF.retint.wantPaintings,{key,j3.top,j3.bottom})
end
end
G.VANILLA_ART_BY_KEY={}
for course,key in pairs(G.VANILLA_ART)do G.VANILLA_ART_BY_KEY[key]=course end
function G.vanilla_painting(key)
local course=G.VANILLA_ART_BY_KEY[key or""]
local hl=course~=nil and G.PAINTINGS[course]or nil
if hl==nil or not G.asks(OF.retint,"painting")then return nil end
return OF.retint.painting(key,hl.top,hl.bottom)
end
function G.vanilla_art_of_place(level,area)
area=area or 1
if area~=1 then return nil end
return G.VANILLA_ART[G.course_of_level(level)or-1]
end
do
local function N(level,area)
return tostring(level).."."..tostring(area or 1)
end
G.PLACE_FACES={
[N(LEVEL_BITDW,1)]={top="of_pnt_bitdw_top",bottom="of_pnt_bitdw_bottom"},
[N(LEVEL_BITFS,1)]={top="of_pnt_bitfs_top",bottom="of_pnt_bitfs_bottom"},
[N(LEVEL_BITS,1)]={top="of_pnt_bits_top",bottom="of_pnt_bits_bottom"},
[N(LEVEL_BOWSER_1,1)]={top="of_pnt_b1_top",bottom="of_pnt_b1_bottom"},
[N(LEVEL_BOWSER_2,1)]={top="of_pnt_b2_top",bottom="of_pnt_b2_bottom"},
[N(LEVEL_BOWSER_3,1)]={top="of_pnt_b3_top",bottom="of_pnt_b3_bottom"},
[N(LEVEL_PSS,1)]={top="of_pnt_pss_top",bottom="of_pnt_pss_bottom"},
[N(LEVEL_SA,1)]={top="of_pnt_sa_top",bottom="of_pnt_sa_bottom"},
[N(LEVEL_COTMC,1)]={top="of_pnt_cotmc_top",bottom="of_pnt_cotmc_bottom"},
[N(LEVEL_TOTWC,1)]={top="of_pnt_wc_top",bottom="of_pnt_wc_bottom"},
[N(LEVEL_VCUTM,1)]={top="of_pnt_vc_top",bottom="of_pnt_vc_bottom"},
[N(LEVEL_WMOTR,1)]={top="of_pnt_wmotr_top",bottom="of_pnt_wmotr_bottom"},
[N(LEVEL_BBH,1)]={top="of_pnt_bbh_top",bottom="of_pnt_bbh_bottom"},
[N(LEVEL_RR,1)]={top="of_pnt_rr_top",bottom="of_pnt_rr_bottom"},
[N(LEVEL_HMC,1)]={top="of_pnt_hmc_top",bottom="of_pnt_hmc_bottom"},
[N(LEVEL_DDD,1)]={top="of_pnt_ddd_top",bottom="of_pnt_ddd_bottom"},
[N(LEVEL_JRB,2)]={top="of_pnt_ship_top",bottom="of_pnt_ship_bottom"},
[N(LEVEL_CCM,2)]={top="of_pnt_ccmslide_top",bottom="of_pnt_ccmslide_bottom"},
[N(LEVEL_TTM,2)]={top="of_pnt_ttmslide_top",bottom="of_pnt_ttmslide_bottom"},
[N(LEVEL_LLL,2)]={top="of_pnt_volcano_top",bottom="of_pnt_volcano_bottom"},
[N(LEVEL_SSL,2)]={top="of_pnt_pyramid_top",bottom="of_pnt_pyramid_bottom"},
[N(LEVEL_SL,2)]={top="of_pnt_igloo_top",bottom="of_pnt_igloo_bottom"},
[N(LEVEL_THI,1)]={top="of_pnt_thihuge_top",bottom="of_pnt_thihuge_bottom"},
[N(LEVEL_THI,2)]={top="of_pnt_thitiny_top",bottom="of_pnt_thitiny_bottom"},
[N(LEVEL_THI,3)]={top="of_pnt_wigglercave_top",bottom="of_pnt_wigglercave_bottom"},
[N(LEVEL_CASTLE_GROUNDS,1)]={top="of_pnt_grounds_top",bottom="of_pnt_grounds_bottom"},
[N(LEVEL_CASTLE,1)]={top="of_pnt_castle_lobby_top",bottom="of_pnt_castle_lobby_bottom"},
[N(LEVEL_CASTLE,2)]={top="of_pnt_castle_upstairs_top",bottom="of_pnt_castle_upstairs_bottom"},
[N(LEVEL_CASTLE,3)]={top="of_pnt_castle_basement_top",bottom="of_pnt_castle_basement_bottom"},
[N(LEVEL_CASTLE_COURTYARD,1)]={top="of_pnt_castle_courtyard_top",bottom="of_pnt_castle_courtyard_bottom"},
}
G.ARENA_FACES={
desert_cage={top="of_pnt_desert_cage_top",bottom="of_pnt_desert_cage_bottom"},
ice_donut={top="of_pnt_ice_donut_top",bottom="of_pnt_ice_donut_bottom"},
the_plate={top="of_pnt_the_plate_top",bottom="of_pnt_the_plate_bottom"},
}
function G.register_place_face(level,area,key,own)
if type(own)=="table"then return G.file_place_face(level,area,own)end
local pair=G.ARENA_FACES[key]
if pair==nil or level==nil then return false end
G.PLACE_FACES[N(level,area or 1)]=pair
return true
end
function G.file_place_face(level,area,pair)
if type(level)~="number"or type(pair)~="table"then return false end
if type(pair.top)~="string"or type(pair.bottom)~="string"then return false end
G.PLACE_FACES[N(level,area or 1)]={top=pair.top,bottom=pair.bottom}
return true
end
local aA={}
local function aP(name)
local kS=aA[name]
if kS~=nil then
if kS==false then return nil end
return kS
end
if get_texture_info==nil then
aA[name]=false
return nil
end
local ok,kT=pcall(get_texture_info,name)
if not ok or kT==nil then
aA[name]=false
return nil
end
aA[name]=kT
return kT
end
function G.painting_texel(nT)
local width=nT~=nil and tonumber(nT.width)or nil
if width==nil or width<=0 then return 1 end
return G.PAINTING_WIDTH/width
end
local function dQ(pair,x,y,scale,lJ)
if pair==nil then return false end
if djui_hud_render_texture==nil then return false end
local top=aP(pair.top)
local bottom=aP(pair.bottom)
if top==nil or bottom==nil then return false end
scale=scale or 1
djui_hud_set_color(255,255,255,G.byte(lJ==nil and 255 or lJ))
local lK=scale*G.painting_texel(top)
local hm=scale*G.painting_texel(bottom)
djui_hud_render_texture(top,x,y,lK,lK)
djui_hud_render_texture(bottom,x,y+G.PAINTING_HALF*scale,
hm,hm)
return true
end
local function ay(level,area)
local pair=G.PLACE_FACES[N(level,area)]
if pair~=nil then return pair end
if area~=nil and area~=1 then return nil end
local course=G.course_of_level(level)
return G.PAINTING_FACES[course]or G.PAINTINGS[course]
end
function G.has_painting_for_place(level,area)
return ay(level,area)~=nil
end
function G.painting_ready(level,area,q_)
local key=not q_ and G.vanilla_art_of_place(level,area)or nil
if key~=nil and OF.retint~=nil and type(OF.retint.vp)=="table"and type(OF.retint.painting)=="function"then
local made=OF.retint.vp[key]
if made then return true end
if made==nil then return false end
end
local pair=ay(level,area)
if pair==nil then return true end
return aA[pair.top]~=nil and aA[pair.bottom]~=nil
end
function G.warm_place_painting(level,area,nU)
if G.painting_ready(level,area,nU)then return false end
local key=not nU and G.vanilla_art_of_place(level,area)or nil
if key~=nil and OF.retint~=nil and type(OF.retint.vp)=="table"and OF.retint.vp[key]==nil then
G.vanilla_painting(key)
if G.painting_ready(level,area)then return true end
end
local pair=ay(level,area)
if pair~=nil then
aP(pair.top)
aP(pair.bottom)
end
return true
end
function G.draw_vanilla_painting(key,x,y,scale,lL)
if djui_hud_render_texture==nil then return false end
local tex=G.vanilla_painting(key)
if tex==nil then return false end
scale=(scale or 1)*G.painting_texel(tex)
djui_hud_set_color(255,255,255,G.byte(lL==nil and 255 or lL))
djui_hud_render_texture(tex,x,y,scale,scale)
return true
end
function G.painting_for_place(level,area,x,y,scale,lM,q0)
local key=not q0 and G.vanilla_art_of_place(level,area)or nil
if key~=nil and G.draw_vanilla_painting(key,x,y,scale,lM)then return true end
return dQ(ay(level,area),x,y,scale,lM)
end
G.RANDOM_ART_FRAMES=40
function G.random_art_key(t)
local keys=G.VANILLA_ART_KEYS
if#keys==0 then return nil end
if G.randomArtOrder==nil then
local order,state={},(math.floor(G.optional("get_time",0)or 0)%65536)*7+12345
for i=1,#keys do order[i]=keys[i]end
for i=#order,2,-1 do
state=(1103515245*state+12345)%2147483648
local j=(state//65536)%i+1
order[i],order[j]=order[j],order[i]
end
G.randomArtOrder=order
end
local order=G.randomArtOrder
local step=math.floor((t or G.optional("get_global_timer",0)or 0)/G.RANDOM_ART_FRAMES)
return order[step%#order+1]
end
function G.random_painting(x,y,scale,o1,t)
local key=G.random_art_key(t)
return key~=nil and G.draw_vanilla_painting(key,x,y,scale,o1)
end
end
function G.every_destination()
local list={}
for _,entry in ipairs(OF.LEVELS)do
if G.place_exists(entry)then table.insert(list,entry)end
end
for _,entry in ipairs(G.custom_levels())do table.insert(list,entry)end
for _,entry in ipairs(G.waypoint_destinations())do
table.insert(list,entry)
end
return list
end
function G.find_destination(text)
local dR=string.lower(text or"")
if dR==""then return nil end
local all=G.every_destination()
for _,entry in ipairs(all)do
if string.lower(entry.name)==dR then return entry end
end
for _,entry in ipairs(all)do
if string.sub(string.lower(entry.name),1,#dR)==dR then
return entry
end
end
for _,entry in ipairs(all)do
if string.find(string.lower(entry.name),dR,1,true)~=nil then
return entry
end
end
return nil
end
function G.destination_act(entry)
if type(entry)~="table"then return 0 end
local fallback=math.floor(tonumber(entry.act)or 0)
local level=entry.level
if level==nil then return fallback end
local area=entry.area
local fq,ee=nil,nil
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and np.currLevelSyncValid
and np.currLevelNum==level then
local nV=math.floor(tonumber(np.currActNum)or 0)
if nV~=99 then
if np.currAreaSyncValid and np.currAreaIndex==area then
if fq==nil then fq=nV end
elseif ee==nil then
ee=nV
end
end
end
end
if fq~=nil then return fq end
if ee~=nil then return ee end
return fallback
end
G.SECRET_STAGE="Secret stage"
function G.level_name(ci,dS)
if OF.romhack~=nil and type(OF.romhack.level_name)=="function"then
local j4=OF.romhack.level_name(ci,dS)
if j4~=nil then return j4 end
end
if dS~=nil then
for _,entry in ipairs(OF.LEVELS)do
if entry.level==ci and entry.area==dS then
return entry.name
end
end
end
for _,entry in ipairs(OF.LEVELS)do
if entry.level==ci then
return entry.name
end
end
if type(ci)~="number"then return"Unknown"end
local ok,eO=pcall(smlua_level_util_get_info,ci)
if ok and eO~=nil then
if eO.fullName~=nil and eO.fullName~=""then return eO.fullName end
if eO.shortName~=nil and eO.shortName~=""then return eO.shortName end
end
return"Unknown"
end
function G.concealed_level_name(hn,gc)
if G.level_is_secret(hn,gc)then return G.SECRET_STAGE end
return G.level_name(hn,gc)
end
function G.level_is_secret(eP,gd)
if type(eP)~="number"then return false end
if gd~=nil then
for _,entry in ipairs(OF.LEVELS)do
if entry.level==eP and entry.area==gd then
return entry.secret==true
end
end
end
for _,entry in ipairs(OF.LEVELS)do
if entry.level==eP then return entry.secret==true end
end
return false
end
function G.secret_order()
for index,entry in ipairs(OF.LEVELS)do
if entry.secret==true then return index end
end
return#OF.LEVELS+1
end
function G.level_order(ho,ge)
if ge~=nil then
for index,entry in ipairs(OF.LEVELS)do
if entry.level==ho and entry.area==ge then return index end
end
end
for index,entry in ipairs(OF.LEVELS)do
if entry.level==ho then return index end
end
return#OF.LEVELS+1
end
local cC=50
local cD=250
G.levelMemo=nil
function G.custom_levels()
local fW=G.levelMemo
if fW~=nil and fW.custom~=nil then
local copy={}
for i=1,#fW.custom do copy[i]=fW.custom[i]end
return copy
end
local list=G.custom_levels_read()
if fW~=nil then
local kept={}
for i=1,#list do kept[i]=list[i]end
fW.custom=kept
end
return list
end
function G.custom_levels_read()
local found={}
local list={}
local function take(fX)
while fX~=nil do
local a8=fX.levelNum
if a8~=nil and G.asks(OF.groups,"is_clone")and OF.groups.is_clone(a8)then
found[a8]=true
end
if a8~=nil and not found[a8]then
found[a8]=true
local name=fX.fullName
if name==nil or name==""then name=fX.shortName end
if name~=nil and name~=""then
table.insert(list,{
name=name,
group="Mod levels",
level=a8,
area=1,
act=1,
custom=true,
})
end
end
fX=fX.next
end
end
for hp=cC,cD do
if not found[hp]then
local ok,nW=pcall(smlua_level_util_get_info,hp)
if ok and nW~=nil then take(nW)end
end
end
table.sort(list,function(a,b)return a.name<b.name end)
return list
end
function G.course_name(dT)
if OF.romhack~=nil and type(OF.romhack.course_name)=="function"then
local j5=OF.romhack.course_name(dT)
if j5~=nil then return j5 end
end
for _,entry in ipairs(OF.COURSES)do
if entry.num==dT then return entry.name end
end
return"Course "..tostring(dT)
end
function G.star_act_index(nX)
if nX==nil or nX.oBehParams==nil then return nil end
local raw=math.floor(nX.oBehParams/16777216)
if gLevelValues~=nil and OF.util.flag(gLevelValues.useGlobalStarIds)==1 then
return(raw%256)%7
end
return raw%32
end
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
G.limp_update(m)
end,OF.LOCAL_MARIO)
do
local ledger={}
function G.lend_setting(name,dU,j6,hq,value)
if name==nil or dU==nil then return false end
if G.binding(hq)==nil then return false end
local cE=ledger[name]
if cE==nil then
local was=G.optional(j6,nil)
if was==nil then return false end
cE={was=was,holders={},count=0,get=j6,
set=hq,wants={},order={}}
ledger[name]=cE
end
if not cE.holders[dU]then
cE.holders[dU]=true
cE.count=cE.count+1
table.insert(cE.order,dU)
end
cE.wants[dU]=value
cE.value=value
G.optional(hq,nil,value)
return true
end
function G.return_setting(name,dV)
local aQ=ledger[name]
if aQ==nil or dV==nil then return false end
if not aQ.holders[dV]then return false end
aQ.holders[dV]=nil
aQ.count=aQ.count-1
aQ.wants[dV]=nil
for at=#aQ.order,1,-1 do
if aQ.order[at]==dV then table.remove(aQ.order,at)end
end
if aQ.count>0 then
local j7=aQ.order[#aQ.order]
if j7~=nil then
aQ.value=aQ.wants[j7]
G.optional(aQ.set,nil,aQ.value)
end
return true
end
ledger[name]=nil
G.optional(aQ.set,nil,aQ.was)
return true
end
function G.setting_was(name)
local nY=ledger[name]
if nY==nil then return nil end
return nY.was
end
function G.setting_count(name)
local nZ=ledger[name]
if nZ==nil then return 0 end
return nZ.count
end
function G.setting_holders(name)
local n_=ledger[name]
local list={}
if n_==nil then return list end
for n0 in pairs(n_.holders)do table.insert(list,n0)end
table.sort(list)
return list
end
local j8=CAMERA_MODE_NEWCAM or 0x12
local function aa()
if gLakituState==nil or type(gLakituState.mode)~="number"then return false end
if gLakituState.mode==j8 then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local camera=m~=nil and m.area~=nil and m.area.camera or nil
if camera==nil or type(camera.mode)~="number"then return false end
if camera.mode~=j8 then return false end
camera.mode=gLakituState.mode
return true
end
G.settle_camera_mode=aa
function G.lend_free_cam(n1)
local q1=G.lend_setting("freeCam",n1,
"camera_config_is_free_cam_enabled",
"camera_config_enable_free_cam",false)
aa()
return q1
end
function G.lend_free_cam_on(n2)
local q2=G.lend_setting("freeCam",n2,
"camera_config_is_free_cam_enabled",
"camera_config_enable_free_cam",true)
aa()
return q2
end
function G.return_free_cam(n3)
local o2=G.return_setting("freeCam",n3)
aa()
return o2
end
local aS,aT={},{}
G.lookHands=aS
local function c7()
local n4=gFirstPersonCamera
if n4==nil then return end
local yaw,gJ=false,false
for _,h in ipairs(aT)do
local w=aS[h]
if w~=nil then
yaw=yaw or w.yaw==true
gJ=gJ or w.pitch==true
end
end
if n4.forceYaw~=yaw then n4.forceYaw=yaw end
if n4.forcePitch~=gJ then n4.forcePitch=gJ end
end
function G.look_hold(fs,yaw,o3)
if fs==nil then return false end
if aS[fs]==nil then aT[#aT+1]=fs end
aS[fs]={yaw=yaw~=false,pitch=o3~=false}
c7()
return true
end
function G.look_free(ft)
if ft==nil or aS[ft]==nil then return false end
aS[ft]=nil
for i=#aT,1,-1 do
if aT[i]==ft then table.remove(aT,i)end
end
c7()
return true
end
function G.look_held_by_other(n5)
for _,h in ipairs(aT)do
if h~=n5 and aS[h]~=nil then return true end
end
return false
end
G.look_apply=c7
function G.lend_mouse_look(n6)
local q3=G.lend_setting("cam.mouse",n6,
"camera_config_is_mouse_look_enabled",
"camera_config_enable_mouse_look",false)
aa()
return q3
end
function G.return_mouse_look(n7)
local o4=G.return_setting("cam.mouse",n7)
aa()
return o4
end
function G.lend_hud_mouse(n8)
return G.lend_setting("hudMouseLock",n8,
"djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",false)
end
function G.return_hud_mouse(n9)
return G.return_setting("hudMouseLock",n9)
end
function G.reset_camera_overrides()
if G.binding("camera_reset_overrides")==nil then return false end
G.optional("camera_reset_overrides",nil)
for _,ja in pairs(ledger)do
if ja.count>0 and ja.value~=nil then
G.optional(ja.set,nil,ja.value)
end
end
aa()
return true
end
function G.forget_settings()
ledger={}
end
end
do
local MODES={
{key="spectate",name="spectating",
at=function()return OF.spectate end,yields=false},
{key="photo",name="photo mode",
at=function()return OF.camera end,yields=true},
{key="forge",name="the forge",
at=function()return OF.forge end,yields=true},
{key="gun",name="the doorway gun",
at=function()return OF.doorways end,yields=true},
{key="noclip",name="noclip",
at=function()return OF.cheats end,yields=true},
}
local function oa(row,what)
local owner=row.at()
if not G.asks(owner,what)then return nil end
if type(owner[what])~="function"then return nil end
return owner[what]()
end
local function bJ(row)
return oa(row,"mode_live")==true
end
local function fY(key)
for _,row in ipairs(MODES)do
if row.key==key then return row end
end
return nil
end
local bO={}
local eQ=false
local function say(text)
if not G.asks(OF.notify,"show")then return end
OF.notify.show(text,"info",4)
end
local function j9()
if eQ then return false end
eQ=true
local handed=nil
while#bO>0 do
local entry=bO[#bO]
if bJ(entry.by)then break end
table.remove(bO)
if oa(entry.row,"mode_resume")==true then
handed=entry.row.name
break
end
end
eQ=false
if handed~=nil then say(OF.lang.fill("@ is back",handed))end
return handed~=nil
end
function G.hands_on()
for _,row in ipairs(MODES)do
if bJ(row)then return row.key,row.name end
end
return nil
end
function G.enter_mode(key)
local row=fY(key)
if row==nil then return true end
if eQ then return true end
for _,other in ipairs(MODES)do
if other.key~=key and not other.yields and bJ(other)then
return false,OF.lang.fill("Stop @ first.",other.name)
end
end
eQ=true
for i=#bO,1,-1 do
if bO[i].row.key==key then table.remove(bO,i)end
end
local kU=nil
for _,other in ipairs(MODES)do
if other.key~=key and bJ(other)then
if oa(other,"mode_suspend")==true then
table.insert(bO,{row=other,by=row})
kU=other.name
end
end
end
eQ=false
if kU~=nil then
say(OF.lang.fill("@ is off until you are done",kU))
end
return true
end
function G.leave_mode(key)
local row=fY(key)
if row==nil then return false end
return j9()
end
function G.mode_notice(key)
local row=fY(key)
if row==nil then return nil end
if bJ(row)then return nil end
for _,other in ipairs(MODES)do
if other.key~=key and bJ(other)then
if other.yields then
return OF.lang.fill(
"@ is on - this puts it away and gives it back after",
other.name)
end
return OF.lang.fill("@ is on - stop that first",other.name)
end
end
return nil
end
function G.forget_modes()
bO={}
eQ=false
end
function G.suspended_modes()
local list={}
for _,entry in ipairs(bO)do table.insert(list,entry.row.key)end
return list
end
hook_event(HOOK_UPDATE,function()
j9()
end)
end
G.FLY_PACES={6,20,50,110}
G.FLY_PACE_NAMES={"crawl","walk","sweep","rush"}
G.FLY_SPRINT=3
G.FLY_LIFT=34
G.flyPace=2
function G.fly_pace_name()
return G.FLY_PACE_NAMES[G.flyPace]or G.FLY_PACE_NAMES[2]
end
function G.step_fly_pace(delta)
local count=#G.FLY_PACES
G.flyPace=((G.flyPace-1+(delta or 1))%count)+1
return true
end
function G.fly_speed(q4)
local base=G.FLY_PACES[G.flyPace]or G.FLY_PACES[2]
if G.has_flag(q4,A_BUTTON)then base=base*G.FLY_SPRINT end
return base
end
function G.fly_lift(jb)
if G.has_flag(jb,Z_TRIG)then return 0 end
local jc=G.FLY_LIFT
if G.has_flag(jb,A_BUTTON)then jc=jc*G.FLY_SPRINT end
if G.has_flag(jb,R_TRIG)then return jc end
if G.has_flag(jb,L_TRIG)then return-jc end
return 0
end
function G.fly_mag(ka,kb)
local raw=math.sqrt((ka or 0)*(ka or 0)+(kb or 0)*(kb or 0))
return math.min(raw,64)/64,math.max(raw,1)
end
G.COIN_KINDS={
{model=E_MODEL_YELLOW_COIN,worth=1,weight=82},
{model=E_MODEL_RED_COIN,worth=2,weight=14},
{model=E_MODEL_BLUE_COIN,worth=5,weight=4},
}
local a0=0
for _,kind in ipairs(G.COIN_KINDS)do
a0=a0+kind.weight
end
G.COIN_EVERY=45
G.COIN_BURST=5
G.COIN_SPREAD=900
G.COIN_HEIGHT=700
G.COIN_LIVE_MAX=40
G.COIN_WORTH_MAX=50
function G.coin_worth(pL)
if pL==nil then return 1 end
local value=pL.oDamageOrCoinValue
if type(value)~="number"or value<1 then return 1 end
return math.floor(G.clamp(value,1,G.COIN_WORTH_MAX))
end
function G.coin_kind()
local kV=math.random(a0)
for _,kind in ipairs(G.COIN_KINDS)do
if kV<=kind.weight then return kind end
kV=kV-kind.weight
end
return G.COIN_KINDS[1]
end
local function ez(coin,kind)
if coin==nil then return end
coin.oInteractType=INTERACT_COIN
coin.oDamageOrCoinValue=kind.worth
coin.oHealth=0
coin.oNumLootCoins=0
local flags=coin.oFlags or 0
if not G.has_flag(flags,OBJ_FLAG_30)then
coin.oFlags=flags+OBJ_FLAG_30
end
end
G.claim_worth=ez
G.COIN_POUCH_MAX=120
local function cO()
if not G.asks(OF.gamemodes,"option_is")then
return id_bhvSingleCoinGetsSpawned
end
if OF.gamemodes.option_is("drop","float")then return id_bhvYellowCoin end
return id_bhvSingleCoinGetsSpawned
end
function G.coin_put(gK,x,y,z,kind)
if gK==nil then return false end
if#gK>=G.COIN_POUCH_MAX then G.coin_live(gK)end
kind=kind or G.COIN_KINDS[1]
local coin=OF.slots.spawn_sync(
cO(),kind.model,x,y,z,
function(o)ez(o,kind)end)
if coin==nil then return false end
G.keep_in(gK,coin)
return true
end
function G.coin_live(ef)
if ef==nil then return 0 end
local kept=0
for index=1,#ef do
local coin=ef[index]
ef[index]=nil
if G.alive(coin)and coin.activeFlags~=0 and not G.stale(coin)then
kept=kept+1
ef[kept]=coin
elseif coin~=nil and G.keptIn[coin]==ef then
G.keptIn[coin]=nil
end
end
return kept
end
function G.coin_sweep(lN)
if lN==nil then return end
for _,coin in ipairs(lN)do
if G.alive(coin)and not G.stale(coin)then coin.activeFlags=0 end
end
end
G.PACKET_RAIN="gmrain"
G.leadPouch={}
local function dW(a,b)
return a~=nil and b~=nil and a.currLevelNum==b.currLevelNum
and a.currAreaIndex==b.currAreaIndex and a.currActNum==b.currActNum
end
function G.coin_rain_by_lead(h7,bK)
if not G.is_host()then return nil end
local me=gNetworkPlayers[0]
for _,entry in ipairs(h7)do
if entry.localIndex==0 or dW(gNetworkPlayers[entry.localIndex],me)then
return nil
end
end
local jd=G.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if jd==nil or jd==0 then return nil end
local ob=gNetworkPlayers[jd]
local who={}
for _,entry in ipairs(h7)do
local q5=gNetworkPlayers[entry.localIndex]
if q5~=nil and dW(q5,ob)then who[#who+1]=q5.globalIndex end
end
if#who==0 then return 0 end
bK=bK or{}
local coins=math.floor(tonumber(bK.coins)or G.COIN_BURST)
if not G.send_to_player(jd,{
ofp=G.PACKET_RAIN,g=table.concat(who,","),n=coins,
sp=bK.spread,h=bK.height,mx=bK.max,
pl=bK.plain==true and 1 or nil,
})then
return 0
end
return coins
end
function G.receive_rain(data)
if type(data)~="table"or data.ofp~=G.PACKET_RAIN then return 0 end
if G.is_host()or not G.from_host(data)then return 0 end
if not(G.asks(OF.net,"is_round_lead")and OF.net.is_round_lead(0))then return 0 end
local me=gNetworkPlayers[0]
local eg={}
for piece in string.gmatch(tostring(data.g or""),"[^,]+")do
local q6=G.local_from_global(tonumber(piece)or-1)
if q6~=nil and dW(gNetworkPlayers[q6],me)then
eg[#eg+1]={localIndex=q6}
end
end
if#eg==0 then return 0 end
local coins=math.max(1,math.min(math.floor(tonumber(data.n)or G.COIN_BURST),
G.COIN_LIVE_MAX))
return G.coin_rain(G.leadPouch,eg,{
coins=coins,spread=tonumber(data.sp),height=tonumber(data.h),
max=tonumber(data.mx),plain=data.pl~=nil,
})
end
function G.coin_lead_sweep()
G.coin_sweep(G.leadPouch)
G.leadPouch={}
end
function G.coin_rain(gL,cP,aK)
if gL==nil or cP==nil or#cP==0 then return 0 end
aK=aK or{}
local kc=G.coin_rain_by_lead(cP,aK)
if kc~=nil then return kc end
local room=(aK.max or G.COIN_LIVE_MAX)-G.coin_live(gL)
if room<=0 then return 0 end
local fu=aK.spread or G.COIN_SPREAD
local height=aK.height or G.COIN_HEIGHT
local fv=aK.plain==true
local hr=0
for _=1,math.min(aK.coins or G.COIN_BURST,room)do
local entry=cP[math.random(#cP)]
local m=gMarioStates[entry.localIndex]
local je=aK.spots~=nil and aK.spots[math.random(#aK.spots)]or nil
if je~=nil then
local kind=fv and G.COIN_KINDS[1]or G.coin_kind()
kind=G.coin_maybe_black(kind)
if G.coin_put(gL,je.x+math.random(-150,150),je.y+height,
je.z+math.random(-150,150),kind)then
hr=hr+1
end
elseif m~=nil and m.pos~=nil then
local kind=G.COIN_KINDS[1]
if not fv then kind=G.coin_kind()end
kind=G.coin_maybe_black(kind)
if G.coin_put(gL,
m.pos.x+math.random(-fu,fu),
m.pos.y+height,
m.pos.z+math.random(-fu,fu),kind)then
hr=hr+1
end
end
end
return hr
end
G.COIN_BLACK={model=E_MODEL_BURN_SMOKE,worth=1,weight=0,black=true}
G.COIN_BLACK_ONE_IN=10
G.COIN_BLACK_TAKES=3
function G.is_black_coin(pM)
if pM==nil or G.COIN_BLACK.model==nil then return false end
return G.optional("obj_has_model_extended",0,pM,G.COIN_BLACK.model)~=0
end
function G.coin_black_wanted()
return G.asks(OF.gamemodes,"option_is")and OF.gamemodes.option_is("black","on")
end
function G.coin_maybe_black(kind)
if G.COIN_BLACK.model==nil or not G.coin_black_wanted()then return kind end
if math.random(G.COIN_BLACK_ONE_IN)==1 then return G.COIN_BLACK end
return kind
end
G.FEVER_KEY="ofCoinFever"
G.FEVER_CALM=20*30
G.FEVER_LENGTH=15*30
G.FEVER_FULL=0x880
local aM,aN=0,0
local bl=nil
function G.coin_fever_wanted()
return G.asks(OF.gamemodes,"option_is")and OF.gamemodes.option_is("fever","on")
end
function G.coin_fever_on()
return gGlobalSyncTable[G.FEVER_KEY]=="1"and G.coin_fever_wanted()
end
function G.coin_all_full(h8)
if h8==nil then return false end
local counted=0
for _,entry in ipairs(h8)do
if G.can_play(entry.localIndex)then
local m=gMarioStates[entry.localIndex]
if m==nil or(m.health or 0)<G.FEVER_FULL then return false end
counted=counted+1
end
end
return counted>0
end
function G.coin_fever_host(ml)
if not G.is_host()then return G.coin_fever_on()end
if not G.coin_fever_wanted()then
if gGlobalSyncTable[G.FEVER_KEY]~=nil then G.publish(G.FEVER_KEY,nil)end
aM,aN=0,0
return false
end
local full=G.coin_all_full(ml)
if aN>0 then
aN=aN-1
if not full or aN<=0 then
aN,aM=0,0
G.publish(G.FEVER_KEY,nil)
return false
end
return true
end
if full then aM=aM+1 else aM=0 end
if aM>=G.FEVER_CALM then
aM,aN=0,G.FEVER_LENGTH
G.publish(G.FEVER_KEY,"1")
return true
end
return false
end
function G.coin_fever_reset()
aM,aN=0,0
bl=nil
if G.is_host()and gGlobalSyncTable[G.FEVER_KEY]~=nil then
G.publish(G.FEVER_KEY,nil)
end
end
function G.coin_fever_watch()
local on=G.coin_fever_on()
if bl==nil then bl=on return end
if on==bl then return end
bl=on
if not G.asks(OF.notify,"show")then return end
if on then
OF.notify.show("Coin Fever - every coin counts double","good",4)
else
OF.notify.show("The Fever is over","info",3)
end
end
G.STREAK_CAP=4
function G.coin_streak_wanted()
return G.asks(OF.gamemodes,"option_is")and OF.gamemodes.option_is("streak","on")
end
function G.coin_score(pN,bn)
local fever=G.coin_fever_on()
if G.is_black_coin(pN)then
if bn~=nil then bn.kind,bn.award=nil,0 end
if fever then return G.COIN_BLACK_TAKES end
return-G.COIN_BLACK_TAKES
end
local worth=G.coin_worth(pN)
local fw=worth
if bn~=nil and G.coin_streak_wanted()then
if bn.kind==worth and(bn.award or 0)>0 then
fw=math.min(bn.award*2,worth*G.STREAK_CAP)
end
bn.kind,bn.award=worth,fw
end
if fever then fw=fw*2 end
return fw
end
OF.objsync=OF.objsync or{}
OF.objsync.censusMode=OF.objsync.censusMode or"count"
OF.objsync.syncedDeletes=OF.objsync.syncedDeletes or 0
OF.objsync.foreignDeletes=OF.objsync.foreignDeletes or 0
OF.objsync.foreignSites=OF.objsync.foreignSites or{}
OF.objsync.CENSUS_SITES=8
function OF.objsync.census_site(o)
local name=nil
local hs=o~=nil and o.behavior or nil
local id=nil
if hs~=nil then
id=G.optional("get_id_from_behavior",nil,hs)
end
if id~=nil then name=G.optional("get_behavior_name_from_id",nil,id)end
if type(name)~="string"or name==""then name=tostring(id or"?")end
return name
end
function G.census_delete(o)
if o==nil then return false end
local id=o.oSyncID
if type(id)~="number"or id==0 then return false end
if G.optional("sync_object_is_initialized",false,id)~=true then return false end
OF.objsync.syncedDeletes=OF.objsync.syncedDeletes+1
local lO=OF.slots
local pO=type(lO)=="table"and lO.delete_allowed or nil
if type(pO)~="function"then return false end
local asked,mm=pcall(pO,o)
if not asked or mm~=false then return false end
OF.objsync.foreignDeletes=OF.objsync.foreignDeletes+1
local jf=OF.objsync.census_site(o)
local sites=OF.objsync.foreignSites
if sites[jf]~=nil then
sites[jf]=sites[jf]+1
else
local kW=0
for _ in pairs(sites)do kW=kW+1 end
if kW<OF.objsync.CENSUS_SITES then sites[jf]=1 end
end
return true
end
G.PLAYER_PARTS={"PANTS","SHIRT","GLOVES","SHOES","HAIR","SKIN","CAP","EMBLEM"}
G.BODY_STILL_FIELDS={"action","allowPartRotation","handState","punchState","capState","eyeState",
"modelState","wingFlutter","grabPos"}
G.BODY_STILL={action=ACT_IDLE or 0x0C400201,allowPartRotation=0,handState=MARIO_HAND_OPEN or 1,
punchState=0,capState=MARIO_HAS_DEFAULT_CAP_ON or 0,eyeState=MARIO_EYES_BLINK or 0,modelState=0,
wingFlutter=0,grabPos=0}
function G.palette_of(o5)
if o5==nil or type(network_player_get_override_palette_color_channel)~="function"then return nil end
local out={}
for i,name in ipairs(G.PLAYER_PARTS)do
local part=_G[name]
if part==nil then return nil end
out[i]={network_player_get_override_palette_color_channel(o5,part,0),
network_player_get_override_palette_color_channel(o5,part,1),
network_player_get_override_palette_color_channel(o5,part,2)}
end
return out
end
function G.paint_palette(sk,h9)
if sk==nil or h9==nil or type(network_player_set_override_palette_color)~="function"then return end
for i,name in ipairs(G.PLAYER_PARTS)do
local part,c=_G[name],h9[i]
if part~=nil and c~=nil then
network_player_set_override_palette_color(sk,part,{r=c[1],g=c[2],b=c[3]})
end
end
end
function G.body_hold(m,o6,oc,ia)
local b=m~=nil and m.marioBodyState or nil
if b==nil or b.torsoAngle==nil or b.headAngle==nil then return nil end
local t,h=b.torsoAngle,b.headAngle
local saved={body=b,f={},torso={t.x,t.y,t.z},head={h.x,h.y,h.z}}
for _,k in ipairs(G.BODY_STILL_FIELDS)do saved.f[k]=b[k];b[k]=G.BODY_STILL[k]end
if oc~=nil then b.eyeState=oc end
t.x,t.y,t.z=0,0,0
h.x,h.y,h.z=0,0,0
local pP=m.statusForCamera
local r=pP~=nil and pP.headRotation or nil
if r~=nil then
saved.rot,saved.camHead=r,{r.x,r.y,r.z}
r.x,r.y,r.z=0,0,0
end
if ia~=nil and o6~=nil then
saved.pal=G.palette_of(o6)
if saved.pal~=nil then
saved.np=o6
G.paint_palette(o6,ia)
end
end
return saved
end
function G.body_back(saved)
if saved==nil then return end
local b=saved.body
for _,k in ipairs(G.BODY_STILL_FIELDS)do b[k]=saved.f[k]end
local t,h=b.torsoAngle,b.headAngle
t.x,t.y,t.z=saved.torso[1],saved.torso[2],saved.torso[3]
h.x,h.y,h.z=saved.head[1],saved.head[2],saved.head[3]
local r,c=saved.rot,saved.camHead
if r~=nil then r.x,r.y,r.z=c[1],c[2],c[3]end
if saved.np~=nil then G.paint_palette(saved.np,saved.pal)end
end
function G.census_sites(most)
local list={}
for name,count in pairs(OF.objsync.foreignSites)do list[#list+1]={name=name,count=count}end
table.sort(list,function(a,b)
if a.count~=b.count then return a.count>b.count end
return a.name<b.name
end)
local out={}
for i,e in ipairs(list)do
if most~=nil and i>most then break end
out[#out+1]=e.name.." x"..e.count
end
return out
end
if type(obj_mark_for_deletion)=="function"and obj_mark_for_deletion~=OF.objsync.wrapper then
local jg=obj_mark_for_deletion
OF.objsync.wrapper=function(o)
G.census_delete(o)
return jg(o)
end
obj_mark_for_deletion=OF.objsync.wrapper
end
