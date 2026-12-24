OF=OF or{}
OF.warden=OF.warden or{}
local W=OF.warden
function W.map_here()return OF.mappacks.has(W.KEY)end
W.KEY="wardenrest"
W.DRIFT=5
W.GATE_Z=3300
W.BRAZIER_R,W.BRAZIER_Y=3200,382
W.BRAZIERS={33.75,-33.75,78.75,-78.75,123.75,-123.75,168.75,-168.75}
W.KIND_SKY,W.KIND_VEIL,W.KIND_FLAME=1,2,3
W.MOODS={
dormant={weather="a thunderstorm"},
[0]={weather="rain"},
[1]={weather="a blizzard"},
[2]={weather="a thunderstorm"},
}
W.FLASH={2,1,2,3,3,3,0}
W.objects={}
W.flashAt,W.flashPeak=-100,0
W.frame=0
if type(smlua_model_util_get_id)=="function"then
W.SKY_MODEL=smlua_model_util_get_id("of_warden_sky_geo")
end
function W.here()
local v=OF.venues
return v~=nil and v.built==W.KEY and W.map_here()
end
function W.flash(level)
W.flashAt=W.frame
W.flashPeak=level or 1
end
function W.look()
local k=W.frame-W.flashAt+1
if k>=1 and k<=#W.FLASH then
local v=W.FLASH[k]
if v==2 and W.flashPeak<2 then v=1 end
return v
end
local c=OF.celebrate
if c~=nil and type(c.flash_alpha)=="function"then
local a=c.flash_alpha()or 0
if a>150 then return 2 elseif a>60 then return 1 elseif a>0 then return 3 end
end
return 0
end
function W.loop(o)
if not W.here()then
obj_mark_for_deletion(o)
return
end
local kind=o.oBehParams2ndByte or 0
local t=o.oTimer or 0
if kind==W.KIND_SKY then
o.oFaceAngleYaw=((o.oFaceAngleYaw or 0)+W.DRIFT)&0xFFFF
o.oAnimState=W.look()
elseif kind==W.KIND_VEIL then
local G=(o.oHealth or 0)*1.7
o.oFaceAngleYaw=math.floor(math.sin(t*0.021+G)*900)&0xFFFF
obj_scale_xyz(o,1.0+0.04*math.sin(t*0.033+G),1.0+0.02*math.sin(t*0.027+G*2),1)
elseif kind==W.KIND_FLAME then
o.oAnimState=(o.oAnimState or 0)+1
obj_scale(o,7+0.8*math.sin(t*0.4+(o.oHealth or 0)))
end
end
if type(hook_behavior)=="function"then
W.BHV=hook_behavior(nil,OBJ_LIST_DEFAULT,false,function(o)
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=32000
end,W.loop,"of warden dressing")
end
local function spawn(kind,model,x,y,z,yaw,tag)
if W.BHV==nil or model==nil or type(spawn_non_sync_object)~="function"then return nil end
local sl=OF.slots
local put=(sl~=nil and type(sl.spawn_non_sync)=="function")and sl.spawn_non_sync or spawn_non_sync_object
return put(W.BHV,model,x,y,z,function(o)
o.oBehParams2ndByte=kind
o.oFaceAngleYaw=yaw or 0
o.oHealth=tag or 0
end)
end
function W.dress()
local list={}
list[#list+1]=spawn(W.KIND_SKY,W.SKY_MODEL,0,0,0,0)
local J=OF.foes~=nil and OF.foes.FX_MODEL~=nil and OF.foes.FX_MODEL.veil or nil
for k,dz in ipairs({-30,30})do
list[#list+1]=spawn(W.KIND_VEIL,J,0,0,W.GATE_Z+dz,0,k)
end
for k,N in ipairs(W.BRAZIERS)do
local a=math.rad(N)
local x=math.floor(W.BRAZIER_R*math.sin(a)/10+0.5)*10
local z=math.floor(W.BRAZIER_R*math.cos(a)/10+0.5)*10
list[#list+1]=spawn(W.KIND_FLAME,E_MODEL_RED_FLAME,x,W.BRAZIER_Y,z,0,k)
end
W.objects=list
W.objectsGen=OF.roomGen
return#list
end
function W.mine(o)
return o~=nil and o.activeFlags~=0 and W.BHV~=nil and obj_has_behavior_id(o,W.BHV)==1
end
function W.dressed()
if#W.objects==0 or W.objectsGen~=OF.roomGen then return false end
for _,o in ipairs(W.objects)do
if not W.mine(o)then return false end
end
return true
end
function W.mood()
if not W.here()then return nil end
local k=OF.knight
local o=k~=nil and type(k.nearest_awake)=="function"and k.nearest_awake()or nil
if o==nil then return W.MOODS.dormant end
local O=OF.foes.st(o)
return W.MOODS[(O.aux or 0)%3]or W.MOODS.dormant
end
function W.tick()
W.frame=W.frame+1
local here=W.here()
if OF.util.asks(OF.venues,"set_mood_over")then
local want=here and W.mood()or nil
if want~=nil or W.moodWorn then
OF.venues.set_mood_over(want)
W.moodWorn=want~=nil
end
end
if not here then
if next(W.objects)~=nil then W.objects={}end
return
end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me~=nil and me.currAreaSyncValid==false then return end
if W.frame%30==0 and not W.dressed()then
if W.objectsGen==OF.roomGen then
for _,o in ipairs(W.objects)do
if OF.util.owns(o)and W.mine(o)then obj_mark_for_deletion(o)end
end
end
W.dress()
end
end
if type(hook_event)=="function"then hook_event(HOOK_UPDATE,W.tick)end
function W.ready()return true end
