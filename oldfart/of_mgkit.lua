OF=OF or{}
OF.mgkit=OF.mgkit or{}
local kit=OF.mgkit
local aE="0123456789abcdefghijklmnopqrstuvwxyz"
function kit.to36(n,width)
n=math.floor(tonumber(n)or 0)
local top=36^width-1
if n<0 then n=0 end
if n>top then n=top end
local out=""
for _=1,width do
local d=n%36
out=string.sub(aE,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
function kit.from36(text)
return tonumber(text or"",36)or 0
end
local T=1000003.0
function kit.seeded01(a,b,aH)
local n=((a or 0)*7919.0+(b or 0)*104729.0+(aH or 0)*15485863.0)%T
if n<0 then n=n+T end
n=(n*n+7777.0)%T
n=(n*1103.0+(b or 0)*31.0+(a or 0))%T
return n/T
end
function kit.s16(aI)return math.floor((aI or 0)*32768/math.pi)%65536 end
function kit.place_here(order)
if not OF.util.asks(OF.arena,"find")then return nil end
local np=gNetworkPlayers[0]
if np==nil then return nil end
for _,key in ipairs(order)do
local place=OF.arena.find(key)
if place~=nil and place.level~=nil and place.level==np.currLevelNum
and(place.area or 1)==(np.currAreaIndex or 1)then
return key
end
end
return nil
end
local ad,am,ao=50,4200,400
function kit.arena_reach(at,most)
if at==nil then return 0 end
most=most or am
local R=nil
for k=0,15 do
local a=k*math.pi/8
local ap,al=0,false
for d=ad,most,ad do
local y=OF.util.optional("find_floor_height",nil,at.x+math.sin(a)*d,at.y+300,
at.z+math.cos(a)*d)
if type(y)~="number"or y<at.y-ao or y>at.y+120 then
if al or d>most/2 then break end
else
al,ap=true,d
end
end
if R==nil or ap<R then R=ap end
end
return R or 0
end
function kit.arena_measure()
local here=OF.util.asks(OF.gamemodes,"here_place")and OF.gamemodes.here_place(0)or nil
if here==nil then return nil end
local at={x=here.x,y=here.y,z=here.z,level=here.level,area=here.area}
if type(OF.ring_venue_centre)=="function"then
local ae=OF.ring_venue_centre(at)
if ae~=nil then at.x,at.y,at.z=ae.x,ae.y,ae.z end
end
local y=OF.util.optional("find_floor_height",nil,at.x,at.y+300,at.z)
if type(y)=="number"and math.abs(y-at.y)<300 then at.y=y end
at.reach=kit.arena_reach(at)
return at
end
function kit.snap(x,y,z,av)
if not OF.util.asks(OF.net,"snap_to")then return false end
local aq=av~=nil and kit.s16(av)or nil
if aq==0x8000 then aq=0x7FFF end
OF.net.snap_to(x,y,z,aq)
if OF.util.asks(OF.util,"camera_behind_soon")then OF.util.camera_behind_soon()end
return true
end
local J={}
J.__index=J
function kit.ledger(key,width)
return setmetatable({key=key,width=width or 2,host={},seen=-1},J)
end
function J:reset()
self.host={}
self.seen=-1
end
function J:publish()
local out={}
for g=0,15 do out[#out+1]=kit.to36(self.host[g]or 0,self.width)end
OF.util.publish(self.key,table.concat(out))
end
function J:add(N,delta)
if N==nil then return 0 end
local v=math.max((self.host[N]or 0)+(delta or 0),0)
self.host[N]=v
self:publish()
return v
end
function J:set(X,value)
if X==nil then return end
self.host[X]=math.max(math.floor(value or 0),0)
self:publish()
end
function J:of(aa)
local text=gGlobalSyncTable[self.key]
if type(text)~="string"or aa==nil then return 0 end
local at=aa*self.width+1
if#text<at+self.width-1 then return 0 end
return kit.from36(string.sub(text,at,at+self.width-1))
end
function J:to_score()
local aJ=gNetworkPlayers[0]
if aJ==nil then return end
local got=self:of(aJ.globalIndex)
local row=gPlayerSyncTable[0]
local had=math.floor((row~=nil and tonumber(row.ofScore))or 0)
if got~=had then
if self.seen>=0 then OF.gamemodes.cue(got>had and"good"or"bad")end
OF.util.publish_row(0,"ofScore",got)
end
self.seen=got
end
kit.CLAIM="mgclaim"
function kit.host_claim(aw,aD,a,b)
if not OF.util.is_host()then return false,"Only the host."end
local az=OF.gamemodes.current()
if az==nil or az.key~=aD or type(az.claim)~="function"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local li=tonumber(aw)or-1
if gNetworkPlayers[li]==nil or gMarioStates[li]==nil then return false,"Nobody."end
return az.claim(li,a,b)
end
local ag=false
function kit.register()
if ag or not OF.util.asks(OF.net,"register_action")then return end
ag=true
OF.net.register_action(kit.CLAIM,"round_move",kit.host_claim)
end
local O={}
function kit.forget_asks()O={}end
function kit.ask(tag,a,b,again)
local aF=OF.gamemodes.current()
if aF==nil or type(aF.claim)~="function"then return false end
local t=OF.gamemodes.since_start()or 0
local key=tostring(tag)
if O[key]~=nil and t-O[key]<(again or 0.4)and t>=O[key]then return false end
O[key]=t
kit.register()
if not OF.util.asks(OF.net,"host_claims")then return false end
OF.net.host_claims(kit.CLAIM,aF.key,a~=nil and tostring(a)or"",b~=nil and tostring(b)or nil)
return true
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function ah(o)
o.oFlags=OF.util.add_flag(o.oFlags or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)
if o.collisionData~=nil then OF.util.optional("load_object_collision_model",nil)end
end
kit.PROP_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,ah,ah,"of mg prop")
local function ai(o)
if o==nil or o.activeFlags==0 then return true end
if OF.util~=nil and type(OF.util.owns)=="function"then return not OF.util.owns(o)end
return false
end
kit.gone=ai
local function P(o)
if not ai(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local ab={}
ab.__index=ab
local aA=setmetatable({},{__mode="k"})
function kit.pool()
local p=setmetatable({objs={},models={},put_now={}},ab)
aA[p]=true
return p
end
function ab:put(id,model,x,y,z,G)
G=G or{}
local o=self.objs[id]
if not ai(o)and self.models[id]~=model then
P(o)
o=nil
end
if ai(o)then
local bhv=kit.PROP_BHV or id_bhvStaticObject
o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(n)
n.oOpacity=255
if G.mesh~=nil then
n.collisionData=at_load("smlua_collision_util_get",G.mesh)
n.oCollisionDistance=G.reach or 2000
end
if G.billboard then OF.util.optional("obj_set_billboard",nil,n)end
end)
self.objs[id]=o
self.models[id]=model
if o~=nil and G.anims~=nil then
local aB=gObjectAnimations~=nil and gObjectAnimations[G.anims]or nil
if aB~=nil then o.oAnimations=aB end
end
end
self.put_now[id]=true
if o==nil then return nil end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw=G.yaw or o.oFaceAngleYaw or 0
o.oFaceAnglePitch=G.pitch or 0
o.oFaceAngleRoll=G.roll or 0
o.oMoveAngleYaw=o.oFaceAngleYaw
if G.state~=nil then o.oAnimState=G.state end
if G.alpha~=nil then o.oOpacity=G.alpha end
local s=G.scale or 1
if type(s)=="table"then
OF.util.optional("obj_scale_xyz",nil,o,s[1],s[2],s[3])
else
OF.util.optional("obj_scale",nil,o,s)
end
if G.anim~=nil and o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,G.anim,G.accel or 1.0)
end
return o
end
function ab:get(id)local o=self.objs[id]return not ai(o)and o or nil end
function ab:sweep()
for id,o in pairs(self.objs)do
if not self.put_now[id]then
P(o)
self.objs[id],self.models[id]=nil,nil
end
end
self.put_now={}
end
function ab:clear()
for id,o in pairs(self.objs)do P(o)self.objs[id]=nil end
self.models,self.put_now={},{}
end
function kit.forget_props()
for p in pairs(aA)do p.objs,p.models,p.put_now={},{},{}end
end
hook_event(HOOK_ON_LEVEL_INIT,kit.forget_props)
local ax="breakable_box_seg8_collision_08012D70"
local aj=setmetatable({},{__mode="k"})
local function ay(o)
local data=_G["gGlobalObjectCollisionData"]
if o.collisionData==nil then o.collisionData=data~=nil and data[ax]or nil end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=0,0,0
if o.collisionData~=nil then
aj[o]=OF.util.optional("load_static_object_collision",nil)
end
end
kit.WALL_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,ay,nil,"of mg wall")
function kit.wall(pieces,model)
local out={}
if kit.WALL_BHV==nil or model==nil then return out end
local aC=1
if OF.util.asks(OF.spawner,"build_fit")then aC=OF.spawner.build_fit(0)or 1 end
for _,p in ipairs(pieces)do
out[#out+1]=OF.slots.spawn_non_sync(kit.WALL_BHV,model,p.x,p.y,p.z,function(o)
OF.util.optional("obj_scale_xyz",nil,o,aC*p.sx/200,aC*p.sy/200,aC*p.sz/200)
end)
end
return out
end
function kit.wall_clear(list)
for i,o in pairs(list or{})do
local ak=o~=nil and aj[o]or nil
if ak~=nil then
if OF.util.alive(ak)then OF.util.optional("remove_static_object_collision",nil,ak)end
aj[o]=nil
end
P(o)
list[i]=nil
end
end
function kit.block_model(aG)
local entry=OF.util.asks(OF.spawner,"block_entry")and OF.spawner.block_entry(aG)or nil
local id=entry~=nil and entry.model or nil
if id==nil and OF.util.asks(OF.spawner,"block_geo")then
local geo=OF.spawner.block_geo(aG)
id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
function kit.puff(x,y,z)
OF.util.optional("spawn_non_sync_object",nil,id_bhvStarKeyCollectionPuffSpawner,E_MODEL_NONE,x,y,z,nil)
if OF.util.asks(OF.replay,"note_effect")then
OF.replay.note_effect(id_bhvStarKeyCollectionPuffSpawner,E_MODEL_NONE,x,y,z)
end
end
local U={}
function kit.boom(x,y,z)
local o=nil
if OF.slots~=nil and type(OF.slots.spawn_non_sync)=="function"then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_EXPLOSION,x,y+100,z,nil)
end
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=0
U[#U+1]={o=o,frame=0}
end
OF.gamemodes.round_sound_throttled("mgboom",3,SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<1500*1500 then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)
end
end
function kit.booms_frame()
local live={}
for _,b in ipairs(U)do
b.frame=b.frame+1
if b.frame>=9 or ai(b.o)then
P(b.o)
else
b.o.oAnimState=b.frame
live[#live+1]=b
end
end
U=live
end
function kit.booms_clear()
for _,b in ipairs(U)do P(b.o)end
U={}
end
function kit.alone_test()
return OF.debug~=nil and OF.debug.on==true and OF.util.is_host()
and type(OF.debug.holds)=="function"and OF.debug.holds()==true
end
function kit.ready()
return type(kit.ledger)=="function"and type(kit.pool)=="function"and type(kit.wall)=="function"
end
