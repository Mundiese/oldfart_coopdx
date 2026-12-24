OF=OF or{}
OF.charbox=OF.charbox or{}
local J=OF.charbox
J.CHARS={
{key="mario",name="Mario",ct=CT_MARIO,cap="E_MODEL_MARIOS_CAP"},
{key="luigi",name="Luigi",ct=CT_LUIGI,cap="E_MODEL_LUIGIS_CAP"},
{key="wario",name="Wario",ct=CT_WARIO,cap="E_MODEL_WARIOS_CAP"},
{key="waluigi",name="Waluigi",ct=CT_WALUIGI,cap="E_MODEL_WALUIGIS_CAP"},
{key="toad",name="Toad",ct=CT_TOAD,cap="E_MODEL_TOADS_CAP"},
}
J.ANY=0
J.PALETTES={
mario={{0,0,255},{255,0,0},{255,255,255},{114,28,14},{115,6,0},{254,193,121},{255,0,0},{255,0,0}},
luigi={{0,0,255},{0,255,0},{255,255,255},{114,28,14},{115,6,0},{254,193,121},{0,255,0},{0,255,0}},
wario={{127,32,122},{255,189,0},{255,255,255},{14,114,28},{115,83,0},{254,193,121},{255,189,0},{0,0,255}},
waluigi={{22,22,39},{97,38,176},{255,255,255},{254,118,0},{115,83,0},{254,193,121},{97,38,176},{255,222,0}},
toad={{255,255,255},{76,44,211},{255,255,255},{104,64,27},{115,6,0},{254,213,161},{255,0,0},{255,0,0}},
}
J.PART_NAMES={"PANTS","SHIRT","GLOVES","SHOES","HAIR","SKIN","CAP","EMBLEM"}
J.SCALE=0.52
J.SIZE=200*J.SCALE
J.MESH="of_ak_box_col"
J.ROW="ofChar"
J.CAP_LIFE=30*30
J.CAP_REACH=110
J.CAP_SCALE=1.6
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,value=pcall(fn,...)
if ok then return value end
return nil
end
J.MODELS={}
for i,aH in ipairs(J.CHARS)do
J.MODELS[i]=at_load("smlua_model_util_get_id","of_cbx_"..aH.key.."_geo")
end
function J.model_of(index)
return J.MODELS[index]or J.MODELS[1]or E_MODEL_EXCLAMATION_BOX
end
function J.index_of_ct(ct)
for i,aI in ipairs(J.CHARS)do
if aI.ct==ct then return i end
end
return nil
end
function J.allowed(aJ)
aJ=aJ or 0
local inside=OF.groups.plays(aJ)==true
if not inside then return true end
local modes=OF.gamemodes
local mode=(modes~=nil and OF.util.asks(modes,"current"))and modes.current()or nil
return mode~=nil and mode.characterBoxes==true
end
function J.current(li)
li=li or 0
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[li]or nil
local ae=row~=nil and tonumber(row[J.ROW])or 0
if ae~=nil and J.CHARS[ae]~=nil and J.allowed(li)then return ae end
local aL=gNetworkPlayers~=nil and gNetworkPlayers[li]or nil
if OF.util.asks(OF.charselect,"present")and OF.charselect.present()then
return J.index_of_ct(OF.charselect.base_type(li))or 1
end
return(aL~=nil and J.index_of_ct(aL.modelIndex))or 1
end
function J.any_but(aO,x,z)
local mine=J.current(aO)
local R={}
for i=1,#J.CHARS do
if i~=mine then R[#R+1]=i end
end
local h=math.floor(math.abs(tonumber(x)or 0)/7+math.abs(tonumber(z)or 0)/13)
return R[(h%#R)+1]
end
function J.box_char(o)
local v=tonumber(o.oBehParams2ndByte)or 0
if J.CHARS[v]~=nil then return v end
return J.any_but(0,o.oHomeX or o.oPosX,o.oHomeZ or o.oPosZ)
end
local function ag(o)
return o==nil or not OF.util.alive(o)or o.activeFlags==0
end
local function ax(o)
if type(o.oSyncID)=="number"and o.oSyncID~=0 then
OF.util.optional("network_send_object",nil,o,true)
end
end
local function U(o)
o.oFlags=(o.oFlags or 0)|OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE|OBJ_FLAG_COMPUTE_DIST_TO_MARIO
o.collisionData=at_load("smlua_collision_util_get",J.MESH)
OF.util.optional("obj_scale_xyz",nil,o,J.SCALE,J.SCALE,J.SCALE)
o.oCollisionDistance=600
o.oInteractType=INTERACT_BREAKABLE
local across,ay=J.SIZE,J.SIZE
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=across*0.6,ay+10,5
o.hurtboxRadius,o.hurtboxHeight=across*0.6,ay+10
o.oIntangibleTimer=0
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
o.oInteractStatus=0
end
function J.break_box(o)
local ak=J.box_char(o)
local x,y,z=o.oPosX,o.oPosY+J.SIZE*0.5,o.oPosZ
OF.util.optional("spawn_triangle_break_particles",nil,20,138,0.7,3)
OF.util.optional("spawn_mist_particles",nil)
OF.sounds.play(SOUND_GENERAL_BREAK_BOX or SOUND_GENERAL_WALL_EXPLOSION)
local az=type(o.oSyncID)=="number"and o.oSyncID~=0
local yaw=(gMarioStates[0]~=nil and gMarioStates[0].faceAngle.y or 0)
local aw=function(av)
av.oBehParams2ndByte=ak
av.oVelY=38
av.oForwardVel=6
av.oMoveAngleYaw=yaw
end
local model=_G[J.CHARS[ak].cap]or E_MODEL_MARIOS_CAP
if az then
OF.slots.spawn_sync(J.CAP_BHV,model,x,y,z,aw)
else
OF.slots.spawn_non_sync(J.CAP_BHV,model,x,y,z,aw)
end
OF.util.optional("obj_mark_for_deletion",nil,o)
ax(o)
return ak
end
function J.broken_here(o)
local status=tonumber(o.oInteractStatus)or 0
local ai=(status&INT_STATUS_INTERACTED)~=0 and(status&INT_STATUS_WAS_ATTACKED)~=0
if not ai then
local m=gMarioStates[0]
ai=m~=nil and m.marioObj~=nil
and OF.util.optional("obj_is_mario_ground_pounding_platform",0,m,o)~=0
end
if not ai then ai=J.head_bonk(gMarioStates[0],o)end
o.oInteractStatus=0
return ai
end
function J.head_bonk(m,o)
if m==nil or o==nil or m.pos==nil then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return false end
local aA=m.ceil
if aA==nil or aA.object~=o then return false end
local top=m.pos.y+160
return top>=(tonumber(m.ceilHeight)or math.huge)-8
end
local function X(o)
if not J.allowed(0)then
o.header.gfx.node.flags=o.header.gfx.node.flags&~GRAPH_RENDER_ACTIVE
o.oIntangibleTimer=-1
return
end
o.header.gfx.node.flags=o.header.gfx.node.flags|GRAPH_RENDER_ACTIVE
o.oIntangibleTimer=0
local al=J.box_char(o)
if o.oAnimState~=al then
o.oAnimState=al
OF.slots.set_model(o,J.model_of(al))
end
if J.broken_here(o)then
J.break_box(o)
return
end
OF.util.optional("load_object_collision_model",nil)
end
local function aa(o)
o.oFlags=(o.oFlags or 0)|OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
OF.util.optional("obj_scale",nil,o,J.CAP_SCALE)
o.oIntangibleTimer=-1
o.oOpacity=255
J.cap_claim(o)
end
function J.caught(o,m)
if m==nil or m.pos==nil or(o.oTimer or 0)<12 then return false end
if not J.allowed(0)then return false end
if not OF.util.can_play(0)then return false end
local dx,dz=o.oPosX-m.pos.x,o.oPosZ-m.pos.z
local dy=o.oPosY-(m.pos.y+60)
return dx*dx+dz*dz+dy*dy*0.5<J.CAP_REACH*J.CAP_REACH
end
local function ab(o)
o.oVelY=(o.oVelY or 0)-3
if o.oVelY<-40 then o.oVelY=-40 end
local yaw=o.oMoveAngleYaw or 0
o.oPosX=o.oPosX+sins(yaw)*(o.oForwardVel or 0)
o.oPosZ=o.oPosZ+coss(yaw)*(o.oForwardVel or 0)
o.oPosY=o.oPosY+o.oVelY
local floor=OF.util.optional("find_floor_height",-11000,o.oPosX,o.oPosY+100,o.oPosZ)
if type(floor)=="number"and floor>-10000 and o.oPosY<floor then
o.oPosY=floor
o.oVelY=math.abs(o.oVelY)>8 and-o.oVelY*0.4 or 0
o.oForwardVel=(o.oForwardVel or 0)*0.5
end
o.oFaceAngleYaw=((o.oFaceAngleYaw or 0)+0x500)%0x10000
if not J.allowed(0)then
o.header.gfx.node.flags=o.header.gfx.node.flags&~GRAPH_RENDER_ACTIVE
return
end
o.header.gfx.node.flags=o.header.gfx.node.flags|GRAPH_RENDER_ACTIVE
if J.caught(o,gMarioStates[0])then
J.become(o.oBehParams2ndByte)
OF.util.optional("obj_mark_for_deletion",nil,o)
ax(o)
return
end
if(o.oTimer or 0)>J.CAP_LIFE then
OF.slots.delete_synced(o)
end
end
if type(hook_behavior)=="function"then
J.BHV=hook_behavior(nil,OBJ_LIST_SURFACE,false,U,X,"of character box")
J.CAP_BHV=hook_behavior(nil,OBJ_LIST_LEVEL,false,aa,ab,"of character cap")
end
J.box_init,J.box_loop,J.cap_init,J.cap_loop=U,X,aa,ab
function J.become(index)
index=tonumber(index)
if index==nil or J.CHARS[index]==nil then return false end
OF.util.publish_row(0,"ofChar",index)
OF.sounds.play(SOUND_MENU_STAR_SOUND or SOUND_GENERAL_COLLECT_1UP)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE,
m.pos.x,m.pos.y+80,m.pos.z,nil)
end
OF.notify.show("You are @ now","good",3,OF.lang.t(J.CHARS[index].name))
return true
end
function J.forget()
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
if row==nil or(tonumber(row[J.ROW])or 0)==0 then return false end
OF.util.publish_row(0,"ofChar",0)
return true
end
function J.paint(aP,aK)
local ad=J.PALETTES[aK.key]
if ad==nil or type(network_player_set_override_palette_color)~="function"then return false end
for i,name in ipairs(J.PART_NAMES)do
local part,c=_G[name],ad[i]
if part~=nil and c~=nil then
OF.util.optional("network_player_set_override_palette_color",nil,aP,part,
{r=c[1],g=c[2],b=c[3]})
end
end
return true
end
J.dressed={}
J.csModel,J.csSettle={},{}
local function am()
local cs=OF.charselect
return cs~=nil and OF.util.asks(cs,"can_switch")and cs.can_switch()
end
function J.dress_all()
if gNetworkPlayers==nil or gPlayerSyncTable==nil then return 0 end
local n=0
local ah=am()
for N=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[N]
if np~=nil and np.connected then
local row=gPlayerSyncTable[N]
local T=row~=nil and tonumber(row[J.ROW])or 0
local P=T~=nil and J.CHARS[T]or nil
if P~=nil and P.ct~=nil and J.allowed(N)then
if ah then
if N==0 then OF.charselect.borrow(P.ct)end
elseif np.overrideModelIndex~=P.ct then np.overrideModelIndex=P.ct end
if J.dressed[N]~=T then J.paint(np,P)end
if ah then
local who=OF.charselect.character_of(N)
local model=who~=nil and who.model or nil
if model~=J.csModel[N]then
J.csModel[N]=model
J.csSettle[N]=2
elseif(J.csSettle[N]or 0)>0 then
J.csSettle[N]=J.csSettle[N]-1
J.paint(np,P)
end
end
J.dressed[N]=T
n=n+1
elseif J.dressed[N]then
if ah then
if N==0 then OF.charselect.give_back()end
OF.charselect.restore_palette(np)
else
np.overrideModelIndex=np.modelIndex
OF.util.optional("network_player_reset_override_palette",nil,np)
end
J.dressed[N]=nil
end
if J.dressed[N]==nil then J.csModel[N],J.csSettle[N]=nil,nil end
elseif J.dressed[N]then
J.dressed[N]=nil
J.csModel[N],J.csSettle[N]=nil,nil
end
end
return n
end
J.YELLOW_NO_STAR={[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[9]=true}
J.HIDE_DROP=30000
J.SETTLE=15
local G={key=nil,wait=0,hidden=nil,hiddenY=nil,box=nil}
J.placed=G
function J.modifier_on()
return OF.util.asks(OF.modifiers,"level")and OF.modifiers.level("charbox")>0
end
function J.candidates()
local out={}
if id_bhvExclamationBox==nil or obj_get_first_with_behavior_id==nil then return out end
local o=obj_get_first_with_behavior_id(id_bhvExclamationBox)
local ao=0
while o~=nil and ao<64 do
ao=ao+1
if o.activeFlags~=0 and J.YELLOW_NO_STAR[tonumber(o.oBehParams2ndByte)or-1]
and(tonumber(o.oAction)or 0)<=2 then
out[#out+1]=o
end
o=obj_get_next_with_same_behavior_id(o)
end
table.sort(out,function(a,b)
local aM,bx=math.floor(a.oHomeX or a.oPosX),math.floor(b.oHomeX or b.oPosX)
if aM~=bx then return aM<bx end
return math.floor(a.oHomeZ or a.oPosZ)<math.floor(b.oHomeZ or b.oPosZ)
end)
return out
end
function J.unplace()
if OF.util.owns(G.box)then
OF.util.optional("obj_mark_for_deletion",nil,G.box)
end
if G.hidden~=nil and not ag(G.hidden)and G.hiddenY~=nil
and obj_has_behavior_id~=nil and id_bhvExclamationBox~=nil
and obj_has_behavior_id(G.hidden,id_bhvExclamationBox)~=0 then
G.hidden.oPosY=G.hiddenY
G.hidden.header.gfx.node.flags=G.hidden.header.gfx.node.flags|GRAPH_RENDER_ACTIVE
end
G.box,G.hidden,G.hiddenY=nil,nil,nil
end
function J.place(ap,aj)
local list=J.candidates()
if#list==0 then return nil end
local pick=list[(math.floor(tonumber(ap)or 0)*3+math.floor(tonumber(aj)or 0))%#list+1]
local x,y,z=pick.oPosX,pick.oPosY,pick.oPosZ
G.hidden,G.hiddenY=pick,y
J.hide(pick)
G.box=OF.slots.spawn_non_sync(J.BHV,J.model_of(1),x,y,z,function(o)
o.oBehParams2ndByte=J.ANY
end)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(G.box)end
if G.box~=nil and OF.util.asks(OF.warp,"land_leave")then OF.warp.land_leave(G.box)end
return G.box
end
function J.hide(pick)
if pick==nil or G.hiddenY==nil then return false end
local want=G.hiddenY-J.HIDE_DROP
local aq=pick.header.gfx.node
if pick.oPosY==want and(aq.flags&GRAPH_RENDER_ACTIVE)==0 then return false end
pick.oPosY=want
aq.flags=aq.flags&~GRAPH_RENDER_ACTIVE
return true
end
function J.swap_lost()
if G.hidden==nil then return false end
local hidden=G.hidden
local aG=ag(hidden)or(G.hiddenY~=nil
and math.abs((hidden.oPosY or 0)-(G.hiddenY-J.HIDE_DROP))>1
and ag(G.box))
return aG
end
function J.level_update()
local aB=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if aB==nil then return end
if not J.modifier_on()or not J.allowed(0)or J.BHV==nil then
if G.box~=nil or G.hidden~=nil then J.unplace()end
G.key=nil
return
end
local key=tostring(aB.currLevelNum)..":"..tostring(aB.currAreaIndex)
if G.key~=key then
G.key,G.wait=key,J.SETTLE
G.box,G.hidden,G.hiddenY=nil,nil,nil
return
end
if G.wait>0 then
G.wait=G.wait-1
if G.wait==0 then J.place(aB.currLevelNum,aB.currAreaIndex)end
return
end
if J.swap_lost()then
G.wait=J.SETTLE
G.box,G.hidden,G.hiddenY=nil,nil,nil
return
end
if G.hidden~=nil and not ag(G.hidden)then J.hide(G.hidden)end
end
function J.level_init()
G.key,G.wait=nil,0
G.box,G.hidden,G.hiddenY=nil,nil,nil
end
J.CAP_MARK=0x43
local O=nil
function J.cap_claim(o)
if o==nil then return false end
if gNetworkPlayers~=nil and gNetworkPlayers[0]~=nil then
o.globalPlayerIndex=gNetworkPlayers[0].globalIndex
end
o.hookRender=1
local aC=o.header.gfx.node
if(aC.hookProcess or 0)==0 then aC.hookProcess=J.CAP_MARK end
return true
end
function J.cap_render(o)
if o==nil or J.CAP_BHV==nil or obj_has_behavior_id==nil then return false end
if obj_has_behavior_id(o,J.CAP_BHV)==0 then return false end
if o.header.gfx.node.hookProcess~=J.CAP_MARK then return false end
local aD=J.CHARS[o.oBehParams2ndByte or 0]
local aE=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if aD==nil or aE==nil then return false end
if type(network_player_get_override_palette_color_channel)~="function"then return false end
local saved={}
for i,name in ipairs(J.PART_NAMES)do
local part=_G[name]
if part~=nil then
saved[i]={part,
network_player_get_override_palette_color_channel(aE,part,0),
network_player_get_override_palette_color_channel(aE,part,1),
network_player_get_override_palette_color_channel(aE,part,2)}
end
end
O=saved
return J.paint(aE,aD)
end
function J.cap_unrender(aF)
if aF==nil or aF.hookProcess~=J.CAP_MARK or O==nil then return false end
local aN=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local saved=O
O=nil
if aN==nil then return false end
for _,s in pairs(saved)do
network_player_set_override_palette_color(aN,s[1],{r=s[2],g=s[3],b=s[4]})
end
return true
end
hook_event(HOOK_ON_OBJECT_RENDER,J.cap_render,{route="other"})
hook_event(HOOK_ON_GEO_PROCESS,J.cap_unrender,{route={marks={J.CAP_MARK}}})
hook_event(HOOK_UPDATE,function()
J.dress_all()
J.level_update()
end)
hook_event(HOOK_ON_LEVEL_INIT,function()J.level_init()end)
hook_event(HOOK_ON_DEATH,function(m)
if m~=nil and m.playerIndex==0 then J.forget()end
end)
