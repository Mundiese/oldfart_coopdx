local O=OF.bind("get_global_timer",0)
OF=OF or{}
OF.looks=OF.looks or{}
local looks=OF.looks
looks.MARK=0x4C
looks.FLASH_FRAMES=6
looks.OBJ_FLASH_FRAMES=4
local aU=320
local aV=400
local a1=0x40
looks.KIND={flash={rank=1,colour={255,255,255}},ice={rank=2,colour={205,235,255},pull=0.85},ghost={rank=3,colour={170,215,255},pull=0.7,alpha=110},shimmer={rank=4,colour={255,236,160}},glow={rank=5},}
local L={flashAt={},health={},action={},objFlash={},objHealth={},marked={},want={},lookOf={},marioByPtr={},saved={},swapped={},models={},wraps={},wrapCount=0,on=nil,cost={calls=0,swaps=0},}looks.state=L
local function N()return O()or 0
end
local function aM(x)return x._pointer
end
local function G(x)if x==nil then return nil end
local ok,aJ=pcall(aM,x)if ok and aJ~=nil then return aJ end
return x
end
looks.key_of=G
function looks.available()if L.on~=nil then return L.on end
L.on=type(HOOK_BEFORE_GEO_PROCESS)=="number"and type(HOOK_ON_GEO_PROCESS)=="number"and type(geo_get_current_object)=="function"and type(network_player_set_override_palette_color)=="function"and type(network_player_get_override_palette_color_channel)=="function"return L.on
end
function looks.objects_available()return looks.available()and type(gfx_create)=="function"and type(gfx_set_command)=="function"and type(gfx_get_command)=="function"and type(cast_graph_node)=="function"end
function looks.flash_player(am)if type(am)~="number"then return false end
L.flashAt[am]=N()return true
end
function looks.flash(aW)if aW==nil then return false end
local hz=OF.forgehaz
if hz~=nil and type(hz.rigid)=="function"and hz.rigid(aW)then return false end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and G(m.marioObj)==G(aW)then
return looks.flash_player(i)end
end
L.objFlash[G(aW)]={obj=aW,at=N()}return true
end
local function X()
local modes=OF.gamemodes
if modes==nil or type(modes.is_running)~="function"then return false end
return modes.is_running()and true or false
end
local function ao(ap,running)if not running then return false end
local bX=OF.groups
if bX~=nil and type(bX.of)=="function"then return bX.of(ap)~=bX.FREE end
return OF.gamemodes.role(ap)~=nil
end
looks.CARRIER_GLOW=false
local function bg(aN,running)if not running or not looks.CARRIER_GLOW then return nil end
local modes=OF.gamemodes
if type(modes.current)~="function"then return nil end
local bl=modes.current()if bl==nil or type(bl.glows)~="function"then return nil end
local bI,bJ=pcall(bl.glows,aN)if bI then return bJ end
return nil
end
local function bn(aq,running)if not running then return false end
local modes=OF.gamemodes
local mode=modes.current~=nil and modes.current()or nil
if mode~=nil and mode.outStaysSolid==true then return false end
local bM=OF.groups
if bM~=nil and type(bM.of)=="function"and bM.MODE~=nil and bM.of(aq)~=bM.MODE then return false end
local role=modes.role(aq)return role~=nil and modes.OUT_ROLES~=nil and modes.OUT_ROLES[role]==true
end
local function bh(aO)
local bG=OF.util.asks(OF.powerups,"iced")and OF.powerups.iced[aO]or nil
return bG~=nil and bG.on==true
end
looks.PACKET_SHIMMER="lkshim"looks.SHIMMER_MOST=300
L.shimmerUntil={}
function looks.announce_shimmer(frames)frames=math.floor(tonumber(frames)or 0)if frames<=0 then return false end
frames=math.min(frames,looks.SHIMMER_MOST)L.shimmerUntil[0]=N()+frames
local me=network_global_index_from_local(0)if OF.util.is_host()then
return OF.util.tell_all({ofp=looks.PACKET_SHIMMER,who=me,f=frames})end
return OF.util.send_to_host({ofp=looks.PACKET_SHIMMER,f=frames})end
function looks.shimmer_heard(data)
local frames=math.min(math.floor(tonumber(data.f)or 0),looks.SHIMMER_MOST)if frames<=0 then return false end
if OF.util.is_host()then
if not OF.util.asks(OF.pass,"owner")then return false end
local who=OF.pass.owner(data.pk)
local li=who~=nil and OF.util.local_from_global(who)or nil
if li==nil or li==0 then return false end
if not ao(li,X())then return false end
local a8=L.shimmerUntil[li]if a8~=nil and N()<a8 then return false end
L.shimmerUntil[li]=N()+frames
OF.util.tell_all({ofp=looks.PACKET_SHIMMER,who=who,f=frames})return true
end
if not OF.util.from_host_effect(data)then return false end
local bK=OF.util.local_from_global(tonumber(data.who))if bK==nil or bK==0 then return false end
L.shimmerUntil[bK]=N()+frames
return true
end
OF.packet_kind(looks.PACKET_SHIMMER,{fields={who="gi?",f="int"}},looks.shimmer_heard)
local function av(m)
local mv=OF.komoves
return mv~=nil and mv.ACT_REVIVE~=nil and m.action==mv.ACT_REVIVE
end
local function aB(into,kind,bo,k,bD)
local out=into or{}out.kind,out.colour,out.k,out.alpha=kind,bo,k,bD
return out
end
function looks.look_for(J,now,into)
local m=gMarioStates[J]if m==nil then return nil end
now=now or N()
local at=L.flashAt[J]if at~=nil then
local a9=now-at
if a9>=0 and a9<looks.FLASH_FRAMES then
local k=a9<2 and 1 or(1-(a9-2)/(looks.FLASH_FRAMES-2))*0.9
return aB(into,"flash",looks.KIND.flash.colour,k)end
L.flashAt[J]=nil
end
if bh(J)then
return aB(into,"ice",looks.KIND.ice.colour,looks.KIND.ice.pull)end
local running=X()if bn(J,running)then
return aB(into,"ghost",looks.KIND.ghost.colour,looks.KIND.ghost.pull,looks.KIND.ghost.alpha)end
local aP=L.shimmerUntil[J]if aP~=nil and now>=aP then L.shimmerUntil[J],aP=nil,nil end
if ao(J,running)and((m.invincTimer or 0)>0 or av(m)or aP~=nil)then
local k=0.25+0.4*(0.5+0.5*math.sin(now*0.55))return aB(into,"shimmer",looks.KIND.shimmer.colour,k)end
local bp=bg(J,running)if bp~=nil then
local r,g,b=255,210,60
if OF.hud~=nil and type(OF.hud.colour)=="function"then r,g,b=OF.hud.colour(bp)end
local k=0.35+0.3*(0.5+0.5*math.sin(now*0.2))
local aX=into~=nil and into.glowRgb or{}aX[1],aX[2],aX[3]=r,g,b
if into~=nil then into.glowRgb=aX end
return aB(into,"glow",aX,k)end
return nil
end
local P=nil
local function ab(bq)if P==nil then
P={}for _,name in ipairs({"ACT_BACKWARD_GROUND_KB","ACT_FORWARD_GROUND_KB","ACT_HARD_BACKWARD_GROUND_KB","ACT_HARD_FORWARD_GROUND_KB","ACT_SOFT_BACKWARD_GROUND_KB","ACT_SOFT_FORWARD_GROUND_KB","ACT_BACKWARD_AIR_KB","ACT_FORWARD_AIR_KB","ACT_HARD_BACKWARD_AIR_KB","ACT_HARD_FORWARD_AIR_KB","ACT_BACKWARD_WATER_KB","ACT_FORWARD_WATER_KB","ACT_SHOCKED","ACT_WATER_SHOCKED","ACT_THROWN_FORWARD","ACT_THROWN_BACKWARD"})do
local v=_G[name]if type(v)=="number"then P[v]=true end
end
end
return P[bq]==true
end
looks.knockback=ab
local function bE(i,now)
local at=L.flashAt[i]return at==nil or now-at>=15 or now<at
end
function looks.watch_hits()
local now=N()for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local bN=gNetworkPlayers[i]if m~=nil and bN~=nil and bN.connected then
local bO=tonumber(m.health)or 0
local was=L.health[i]
local bP=(was~=nil and bO<=was-a1)or(ab(m.action)and not ab(L.action[i]))if bP and bE(i,now)then looks.flash_player(i)end
L.health[i],L.action[i]=bO,m.action
else
L.health[i],L.action[i]=nil,nil
end
end
end
local bi={}
function looks.watch_objects(now)if not looks.objects_available()or type(obj_get_first)~="function"then return end
if now%2~=0 then return end
local aQ=bi
for key in pairs(aQ)do aQ[key]=nil end
for pass=1,2 do
local list=pass==1 and(OBJ_LIST_GENACTOR or 4)or(OBJ_LIST_PUSHABLE or 5)
local o=obj_get_first(list)
local guard=0
while o~=nil and guard<200 do
guard=guard+1
local hp=tonumber(o.oHealth)or 0
local key=G(o)if hp>0 or L.objHealth[key]~=nil then
local was=L.objHealth[key]if was~=nil and hp<was then looks.flash(o)end
L.objHealth[key]=hp
aQ[key]=true
end
o=obj_get_next(o)end
end
for key in pairs(L.objHealth)do
if not aQ[key]then L.objHealth[key]=nil end
end
end
local function ax(ba)if ba==nil or ba.header==nil or ba.header.gfx==nil then return nil end
return ba.header.gfx.sharedChild
end
local function ad(bQ)
local root=ax(bQ)if root==nil then return end
L.want[G(root)]=root
end
local function aC()for key,root in pairs(L.want)do
if L.marked[key]==nil and root.hookProcess==0 then
root.hookProcess=looks.MARK
L.marked[key]=root
end
end
for key,root in pairs(L.marked)do
if L.want[key]==nil then
if root.hookProcess==looks.MARK then root.hookProcess=0 end
L.marked[key]=nil
end
end
if next(L.want)~=nil then L.want={}end
end
local function aG(m)if m==nil or m.marioBodyState==nil then return end
local a2=L.lookOf[m.playerIndex]if a2==nil or a2.alpha==nil then return end
local br=m.marioBodyState
local bb=tonumber(br.modelState)or 0
br.modelState=bb-bb%0x200+0x100+a2.alpha
end
local function T()for i,saved in pairs(L.saved)do
local bR=gNetworkPlayers[i]if bR~=nil then
for part=0,#saved do
local c=saved[part]if c~=nil then network_player_set_override_palette_color(bR,part,c)end
end
end
L.saved[i]=nil
end
for key,list in pairs(L.swapped)do
for _,entry in ipairs(list)do entry.typed.displayList=entry.orig end
L.swapped[key]=nil
end
end
function looks.update()if not looks.available()then return end
T()
local now=N()looks.watch_hits()looks.watch_objects(now)
local bd=L.marioByPtr
for key in pairs(bd)do bd[key]=nil end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local bS=gNetworkPlayers[i]
local a3=nil
if m~=nil and bS~=nil and bS.connected and m.marioObj~=nil then
L.lookInto=L.lookInto or{}
local into=L.lookInto[i]if into==nil then
into={}L.lookInto[i]=into
end
a3=looks.look_for(i,now,into)if a3~=nil then
L.marioByPtr[G(m.marioObj)]=i
ad(m.marioObj)end
end
L.lookOf[i]=a3
end
looks.work_outlines()if looks.objects_available()then
for key,bs in pairs(L.objFlash)do
local bH=now-bs.at
if bH<0 or bH>=looks.OBJ_FLASH_FRAMES or not OF.util.alive(bs.obj)then
L.objFlash[key]=nil
else
ad(bs.obj)end
end
else
L.objFlash={}end
aC()end
local bF=8
local function bt(a,b,k)return math.floor(a+(b-a)*k+0.5)end
local R={r=0,g=0,b=0}
local ay={}
local function ae(i,bu)
local np=gNetworkPlayers[i]if np==nil then return false end
local saved=ay[i]if saved==nil then
saved={}ay[i]=saved
end
local most=(PLAYER_PART_MAX or bF)-1
local c,k=bu.colour,bu.k
for part=0,most do
local r=network_player_get_override_palette_color_channel(np,part,0)
local g=network_player_get_override_palette_color_channel(np,part,1)
local b=network_player_get_override_palette_color_channel(np,part,2)
local keep=saved[part]if keep==nil then
keep={}saved[part]=keep
end
keep.r,keep.g,keep.b=r,g,b
R.r,R.g,R.b=bt(r,c[1],k),bt(g,c[2],k),bt(b,c[3],k)network_player_set_override_palette_color(np,part,R)end
L.saved[i]=saved
return true
end
local function ag(i)
local saved=L.saved[i]if saved==nil then return false end
local bT=gNetworkPlayers[i]if bT~=nil then
for part,c in pairs(saved)do network_player_set_override_palette_color(bT,part,c)end
end
L.saved[i]=nil
return true
end
local a4={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true,}
local function U(root)
local key=G(root)
local bf=L.models[key]if bf~=nil then return bf end
local out,budget={},aV
local function walk(first)if first==nil or budget<=0 then return end
local al=first
repeat
budget=budget-1
if budget<=0 then return end
if a4[al.type]then
local bL,aA=pcall(cast_graph_node,al)if bL and aA~=nil and aA.displayList~=nil then
out[#out+1]={typed=aA,orig=aA.displayList}end
end
walk(al.children)al=al.next
until al==nil or G(al)==G(first)or budget<=0
end
walk(root.children)L.models[key]=out
return out
end
looks.walk_model=U
local function aj(bw)
local key=G(bw)
local made=L.wraps[key]if made~=nil then return made end
if L.wrapCount>=aU then return nil end
L.wrapCount=L.wrapCount+1
local name=string.format("of_look_flash_%.0f",L.wrapCount)
local dl=nil
if type(gfx_get_from_name)=="function"then dl=gfx_get_from_name(name)end
if dl==nil then dl=gfx_create(name,5)end
if dl==nil then return nil end
gfx_set_command(gfx_get_command(dl,0),"gsSPGeometryMode(%i, %i)",0,G_FRESNEL_COLOR_EXT or 0x40)gfx_set_command(gfx_get_command(dl,1),"gsSPFresnel(%i, %i)",0,127)gfx_set_command(gfx_get_command(dl,2),"gsSPDisplayList(%g)",bw)gfx_set_command(gfx_get_command(dl,3),"gsSPGeometryMode(%i, %i)",G_FRESNEL_COLOR_EXT or 0x40,0)gfx_set_command(gfx_get_command(dl,4),"gsSPEndDisplayList()")L.wraps[key]=dl
return dl
end
looks.wrapper_for=aj
looks.OUTLINE=true
looks.HULL_SCALE=1.07
local aY=360
L.hulls,L.hullCount={},0
L.shells,L.shellModel,L.outlineByPtr,L.outlineActive={},{},{},{}
local function aD(bx)
local key=G(bx)
local made=L.hulls[key]if made~=nil then return made end
if L.hullCount>=aY then return nil end
L.hullCount=L.hullCount+1
local name=string.format("of_look_hull_%.0f",L.hullCount)
local aH=nil
if type(gfx_get_from_name)=="function"then aH=gfx_get_from_name(name)end
if aH==nil then aH=gfx_create(name,4)end
if aH==nil then return nil end
local aZ=G_CULL_INVERT_EXT or 0x100
gfx_set_command(gfx_get_command(aH,0),"gsSPGeometryMode(%i, %i)",0,aZ)gfx_set_command(gfx_get_command(aH,1),"gsSPDisplayList(%g)",bx)gfx_set_command(gfx_get_command(aH,2),"gsSPGeometryMode(%i, %i)",aZ,0)gfx_set_command(gfx_get_command(aH,3),"gsSPEndDisplayList()")L.hulls[key]=aH
return aH
end
looks.hull_for=aD
local function a_(bj,root)
local done={}for _,entry in ipairs(U(root))do
local bU=aD(entry.orig)if bU~=nil then
entry.typed.displayList=bU
done[#done+1]=entry
end
end
if#done>0 then L.swapped[bj]=done end
end
local function a5(i)
local m=gMarioStates[i]
local bV=gNetworkPlayers[i]if m==nil or m.marioObj==nil or bV==nil then return nil end
local model=OF.slots.model_of(m.marioObj)if model==nil or OF.slots==nil or type(id_bhvStaticObject)~="number"then return nil end
local h=L.shells[i]
local o=OF.util.handle_obj(h)if h~=nil and(o==nil or L.shellModel[i]~=model)then
if o~=nil then OF.util.handle_drop(h)end
L.shells[i],L.shellModel[i]=nil,nil
o=nil
end
if o==nil then
local bz=bV.globalIndex
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,m.pos.x,m.pos.y,m.pos.z,function(a0)a0.globalPlayerIndex=bz
a0.oIntangibleTimer=-1
a0.oInteractType=0
a0.oCollisionDistance=0
OF.util.skip_interpolation(a0)end)if o~=nil then L.shells[i],L.shellModel[i]=OF.util.handle(o,id_bhvStaticObject),model end
end
return o
end
local aa=GRAPH_RENDER_HAS_ANIMATION or 0x20
local function aw(o,m)
local from=m.marioObj.header.gfx
local ak=o.header.gfx
local k=looks.HULL_SCALE
local bA=160*(k-1)/2
o.oPosX,o.oPosY,o.oPosZ=from.pos.x,from.pos.y-bA,from.pos.z
ak.pos.x,ak.pos.y,ak.pos.z=from.pos.x,from.pos.y-bA,from.pos.z
ak.angle.x,ak.angle.y,ak.angle.z=from.angle.x,from.angle.y,from.angle.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=from.angle.x,from.angle.y,from.angle.z
local sc,fs=ak.scale,from.scale
sc.x,sc.y,sc.z=(fs.x or 1)*k,(fs.y or 1)*k,(fs.z or 1)*k
ak.shadowInvisible=true
local bB=ak.node
local flags=tonumber(bB.flags)or 0
if not OF.util.has_flag(flags,aa)then bB.flags=flags+aa end
local a,b=ak.animInfo,from.animInfo
if a~=nil and b~=nil then
a.curAnim,a.animID,a.animFrame=b.curAnim,b.animID,b.animFrame
a.animAccel,a.animYTrans,a.animTimer=0,b.animYTrans,b.animTimer
end
end
function looks.pose_with(m)if m==nil or m.playerIndex==nil then return end
local o=OF.util.handle_obj(L.shells[m.playerIndex])if o==nil or m.marioObj==nil then return end
aw(o,m)
local from=m.marioObj.header.gfx
local stamp=tonumber(from.skipInterpolationTimestamp)if stamp~=nil and type(O)=="function"and stamp>=O()then
OF.util.skip_interpolation(o)end
end
function looks.drop_shell(i)
local h=L.shells[i]if h~=nil then OF.util.handle_drop(h)end
L.shells[i],L.shellModel[i]=nil,nil
end
L.hullRec=L.hullRec or{}
local function az()
local aR=L.outlineByPtr
for key in pairs(aR)do aR[key]=nil end
for i=0,MAX_PLAYERS-1 do
local aS=L.lookOf[i]
local m=gMarioStates[i]
local want=looks.OUTLINE and looks.objects_available()and aS~=nil
and aS.kind=="glow"and m~=nil and m.marioObj~=nil
and OF.util.optional("is_player_active",1,m)~=0
if want then
local o=a5(i)if o~=nil then
aw(o,m)
local aK=L.hullRec[i]if aK==nil then
aK={i=i,look={k=1}}L.hullRec[i]=aK
end
aK.colour,aK.look.colour=aS.colour,aS.colour
aR[G(o)]=aK
ad(o)end
elseif L.shells[i]~=nil then
looks.drop_shell(i)end
end
end
looks.work_outlines=az
local function aT(bk,root)
local nodes=U(root)
local done={}for _,entry in ipairs(nodes)do
local bW=aj(entry.orig)if bW~=nil then
entry.typed.displayList=bW
done[#done+1]=entry
end
end
if#done>0 then L.swapped[bk]=done end
L.cost.swaps=L.cost.swaps+#done
end
function looks.before_geo(aE,_)if aE==nil or aE.hookProcess~=looks.MARK then return end
L.cost.calls=L.cost.calls+1
local o=geo_get_current_object()if o==nil then return end
local ah=G(aE)if G(ax(o))~=ah then return end
local a6=G(o)
local i=L.marioByPtr[a6]if i~=nil then
local bC=L.lookOf[i]if bC~=nil then ae(i,bC)end
return
end
local aF=L.outlineByPtr[a6]if aF~=nil then
ae(aF.i,aF.look or{colour=aF.colour,k=1})L.outlineActive[ah]=aF.i
a_(ah,aE)return
end
if L.objFlash[a6]~=nil and looks.objects_available()then
aT(ah,aE)end
end
function looks.after_geo(a7,_)if a7==nil or a7.hookProcess~=looks.MARK then return end
L.cost.calls=L.cost.calls+1
local o=geo_get_current_object()
local i=o~=nil and L.marioByPtr[G(o)]or nil
if i~=nil then ag(i)end
local ai=G(a7)
local aL=L.outlineActive[ai]if aL~=nil then
ag(aL)L.outlineActive[ai]=nil
end
local list=L.swapped[ai]if list~=nil then
for _,entry in ipairs(list)do entry.typed.displayList=entry.orig end
L.swapped[ai]=nil
end
end
function looks.forget_level()
local live={}for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates~=nil and gMarioStates[i]or nil
local root=m~=nil and ax(m.marioObj)or nil
if root~=nil then live[G(root)]=root end
end
for key in pairs(L.marked)do
L.marked[key]=live[key]end
L.models,L.swapped,L.objFlash,L.objHealth={},{},{},{}L.shells,L.shellModel,L.outlineByPtr,L.outlineActive={},{},{},{}if type(gfx_delete)=="function"then
for _,bY in pairs(L.hulls)do pcall(gfx_delete,bY)end
end
L.hulls,L.hullCount={},0
if type(gfx_delete)=="function"then
for _,bZ in pairs(L.wraps)do pcall(gfx_delete,bZ)end
end
L.wraps,L.wrapCount={},0
end
local function aI(m,o,_,_)if m==nil or m.playerIndex~=0 or o==nil then return end
local status=tonumber(o.oInteractStatus)or 0
if OF.util.has_flag(status,INT_STATUS_WAS_ATTACKED or 0x4000)then looks.flash(o)end
end
hook_event(HOOK_UPDATE,function()looks.update()end,{group="FREE",lend="of_looks.lua"})hook_event(HOOK_MARIO_UPDATE,function(m)aG(m)looks.pose_with(m)end,{group="FREE",lend="of_looks.lua"})hook_event(HOOK_ON_INTERACT,aI,{group="FREE",lend="of_looks.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()looks.forget_level()end,{group="FREE",lend="of_looks.lua"})if type(HOOK_BEFORE_GEO_PROCESS)=="number"then
hook_event(HOOK_BEFORE_GEO_PROCESS,looks.before_geo,{group="FREE",lend="of_looks.lua",route={marks={looks.MARK}}})end
hook_event(HOOK_ON_GEO_PROCESS,looks.after_geo,{group="FREE",lend="of_looks.lua",route={marks={looks.MARK}}})
function looks.forget()T()for key,root in pairs(L.marked)do
if root.hookProcess==looks.MARK then root.hookProcess=0 end
L.marked[key]=nil
end
L.flashAt,L.health,L.action,L.objFlash,L.objHealth={},{},{},{},{}L.shimmerUntil={}for i in pairs(L.shells)do looks.drop_shell(i)end
L.outlineByPtr,L.outlineActive={},{}L.lookOf,L.marioByPtr,L.want={},{},{}L.on=nil
L.cost={calls=0,swaps=0}return true
end
