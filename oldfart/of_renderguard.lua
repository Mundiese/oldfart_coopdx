OF=OF or{}
OF.renderguard=OF.renderguard or{}
local G=OF.renderguard
G.DELAY=2
G.JOIN_FRAMES=60
G.WALK_MAX=2400
local R={frame=0,due=nil,why=nil,venue=false,count=0,last=nil,flashCleared=0,}
local U=ACTIVE_FLAG_DITHERED_ALPHA or 0x80
local function call(name,...)return OF.util.optional(name,nil,...)end
local O=OF.bind("hud_get_flash")
function G.request(why)
local at=R.frame+G.DELAY
if R.due==nil or at<R.due then R.due=at end
R.why=tostring(why or"?")return R.due
end
local function P()
local M=OF.modifiers
if M==nil or type(M.wear_look)~="function"or type(M.look)~="function"then return 0 end
if OF.util.binding("set_shader_flag_enabled")==nil then return 0 end
local on=0
for ap=0,7 do
if call("get_shader_flag_enabled",ap)==true then on=on+1 end
end
if type(M.shaderHeld)~="table"then M.shaderHeld={}end
for aq=0,7 do M.shaderHeld[aq]=true end
local free=OF.util.asks(OF.groups,"free_here")and OF.groups.free_here()if free and OF.util.asks(M,"look_overridden")and M.look_overridden()and OF.util.asks(M,"look_over")then
M.look_over(nil)else
M.wear_look(M.look())end
return on
end
local function aj()
local M=OF.modifiers
if M==nil or not OF.util.asks(M,"level")or not OF.util.asks(M,"clear_fog")then return false end
if M.level("fog")>0 then return false end
if OF.util.asks(M,"fog_paint_wanted")and M.fog_paint_wanted()then return false end
local off=OF.util.asks(M,"fog_painted")and M.fog_painted()>0
if(tonumber(call("get_fog_intensity"))or 1)~=1 then off=true end
for i=0,2 do
if(tonumber(call("get_fog_color",i))or 255)~=255 then off=true end
end
if off then M.clear_fog()end
return off
end
local function X(o)if id_bhvBowser~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(o,id_bhvBowser)~=0 then
return true
end
local mark=o.oBehParams
if OF.ghostlook~=nil and mark==OF.ghostlook.MARK then return true end
if OF.clones~=nil and mark==OF.clones.MARK then return true end
return false
end
local function ad(fn)if obj_get_first==nil or obj_get_next==nil then return 0 end
local ae=0
for list=0,(NUM_OBJ_LISTS or 13)-1 do
local o=obj_get_first(list)while o~=nil and ae<G.WALK_MAX do
ae=ae+1
fn(o)o=obj_get_next(o)end
end
return ae
end
local function T()
local N=0
ad(function(o)
local flags=tonumber(o.activeFlags)or 0
if flags~=0 and OF.util.has_flag(flags,U)and not X(o)then
o.activeFlags=flags-U
N=N+1
end
end)return N
end
local function aa()
local n=0
if OF.util.asks(OF.clones,"light_back")then OF.clones.light_back()end
if OF.util.asks(OF.ghostlook,"light_back")then n=n+OF.ghostlook.light_back()end
return n
end
local function ag()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and ACT_EXIT_LAND_SAVE_DIALOG~=nil and m.action==ACT_EXIT_LAND_SAVE_DIALOG then return false end
return OF.util.optional("is_game_paused",false)~=true
end
local function J()if(tonumber(O())or 0)==0 or not ag()then return false end
call("hud_set_flash",0)R.flashCleared=R.flashCleared+1
return true
end
function G.reset(why)
local ak=P()aj()if OF.util.asks(OF.modifiers,"settle_lighting")then OF.modifiers.settle_lighting(false)end
local objects=T()
local am=aa()J()R.count=R.count+1
R.last={why=tostring(why or"?"),frame=R.frame,objects=objects,bodies=am,shaders=ak}if R.due~=nil and R.due<=R.frame then R.due,R.why=nil,nil end
return R.last
end
function G.last()return R.last,R.count
end
function G.update()R.frame=R.frame+1
J()
local V=OF.venues
local built=V~=nil and V.built or nil
if R.venue~=false and built~=R.venue then
G.request(built~=nil and"venue built"or"venue torn down")end
R.venue=built
if R.frame==G.JOIN_FRAMES then G.request("lobby join")end
if R.due~=nil and R.frame>=R.due then G.reset(R.why)end
end
local function ab(ah,al)if OF.groups==nil or type(OF.groups.on)~="function"then return end
OF.groups.on(ah,function(ai)if al and type(ai)=="table"and ai.localIndex~=nil and ai.localIndex~=0 then return end
if ah=="ended"and not G.ended_here(ai)then return end
G.request(ah)end)end
function G.ended_here(ao)
local av=OF.groups
if av==nil or type(av.was_in)~="function"then return true end
local g=type(ao)=="table"and ao.group or nil
if g==av.MODE then return av.was_in("MODE")==true end
if g==av.RUN then return av.was_in("RUN")==true end
return av.was_in("ROUND")==true
end
ab("entered")ab("ended")ab("left",true)ab("returned")ab("free")hook_event(HOOK_UPDATE,G.update,{group="any"})
function G.ready()return true
end
