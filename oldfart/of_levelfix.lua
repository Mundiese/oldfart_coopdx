OF=OF or{}
OF.levelfix=OF.levelfix or{}
local G=OF.levelfix
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.DDD_PARTS={{id=id_bhvBowsersSub,what="the submarine"},{id=id_bhvBowserSubDoor,what="the sub door"},}
local function bf(o)if o==nil then return false end
if o.activeFlags~=0 then return false end
o.activeFlags=ACTIVE_FLAG_ACTIVE
return true
end
G.dddKept=0
local function ah(o)if bf(o)then G.dddKept=G.dddKept+1 end
end
local aD=ah
G.ddd_init=aD
G.ddd_loop=ah
local P=0
function G.cannons_sealed()
local arena=OF.arena
if arena==nil or arena.option_on==nil then return false end
local bt=OF.groups
if bt~=nil and type(bt.mine)=="function"then
local g=bt.mine()if g==bt.RUN or(bt.PRACTICE~=nil and g==bt.PRACTICE)then return false end
if g~=bt.MODE and type(bt.has_list)=="function"and bt.has_list(bt.MODE)then return false end
end
local ok,on=pcall(arena.option_on,"cannons")return ok and on==true
end
local function X(o)if o==nil then return end
G.note_lid(o)if not G.cannons_sealed()then return end
if o.activeFlags==0 then
o.activeFlags=ACTIVE_FLAG_ACTIVE
local bz=o.header~=nil and o.header.gfx or nil
local a2=bz~=nil and bz.node or nil
if a2~=nil and type(a2.flags)=="number"then
a2.flags=a2.flags|GRAPH_RENDER_ACTIVE
end
end
o.oAction=P
end
local function aa(o)if o==nil then return end
if not G.cannons_sealed()then return end
if o.oAction~=P then o.oAction=P end
end
G.cannon_lid_init=X
G.cannon_lid_loop=aa
G.lids={}G.lidsLaid=0
local aJ=nil
local J=30
local aV=15
local function aW()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)end
function G.note_lid(o)
local room=aW()if room==nil or o==nil then return end
if aJ~=room then
aJ=room
G.lids={}end
local hx,hy,hz=o.oHomeX,o.oHomeY,o.oHomeZ
if type(hx)~="number"or type(hy)~="number"or type(hz)~="number"then return end
for _,bk in ipairs(G.lids)do
if math.abs(bk.x-hx)<J and math.abs(bk.z-hz)<J
and math.abs(bk.y-hy)<J then
bk.o=o
return
end
end
table.insert(G.lids,{x=hx,y=hy,z=hz,yaw=o.oFaceAngleYaw or 0,bp=o.oBehParams or 0,bp2=o.oBehParams2ndByte or 0,o=o})end
local function a9(bo)
local o=bo.o
if o==nil or o.activeFlags==0 then return false end
if at_load("obj_has_behavior_id",o,id_bhvCannonClosed)~=1 then return false end
return math.abs((o.oHomeX or 0)-bo.x)<J and math.abs((o.oHomeZ or 0)-bo.z)<J
end
local ag=0
function G.reseal_frame()if#G.lids==0 or id_bhvCannonClosed==nil then return 0 end
ag=ag+1
if ag%aV~=0 then return 0 end
if aJ~=aW()then
G.lids={}return 0
end
if not G.cannons_sealed()then return 0 end
local a3=0
for _,ak in ipairs(G.lids)do
if not a9(ak)then
local o=at_load("spawn_non_sync_object",id_bhvCannonClosed,E_MODEL_DL_CANNON_LID,ak.x,ak.y,ak.z,function(n)n.oBehParams=ak.bp
n.oBehParams2ndByte=ak.bp2
n.oFaceAngleYaw,n.oMoveAngleYaw=ak.yaw,ak.yaw
end)if o~=nil then
ak.o=o
a3=a3+1
end
end
if id_bhvCannon~=nil then
local c=at_load("obj_get_first_with_behavior_id",id_bhvCannon)while c~=nil do
local bu=at_load("obj_get_next_with_same_behavior_id",c)if c.activeFlags~=0 and math.abs(c.oPosX-ak.x)<J
and math.abs(c.oPosZ-ak.z)<J and math.abs(c.oPosY-ak.y)<J then
at_load("obj_mark_for_deletion",c)end
c=bu
end
end
end
G.lidsLaid=G.lidsLaid+a3
return a3
end
local ax=5
local ay=ax*30
G.AUTO_SECS=ax
local ap=ACT_IN_CANNON or 0x00001371
local a1=A_BUTTON or 0x8000
local al=2
G.cannonFrames=0
G.cannonShots=0
function G.cannon_frames()return G.cannonFrames
end
function G.cannon_left()if G.cannonFrames<=0 then return nil end
local left=ay-G.cannonFrames
if left<0 then left=0 end
return math.ceil(left/30)end
local function aE()
local bp=OF.util
if bp==nil then return false end
local bw=OF.groups
if bw.busy()then
local g=bw.mine()if g==bw.MODE or g==bw.RUN then return true end
if g==bw.FREE and not bw.has_list(bw.MODE)and not bw.has_list(bw.RUN)then return true end
end
if not bp.asks(OF.rules,"value")then return false end
return(OF.rules.value("cannonfire")or 0)==1
end
local az=15
local aP=8*30
local aK,aQ=0,4
local U=ACT_SHOT_FROM_CANNON or 0x00880898
G.cannonSeated=0
G.cannonKicks=0
G.cannonEjects=0
local function aq(m)if m.action~=ap or m.usedObj==nil or m.actionState==2 then
G.cannonSeated=0
return false
end
local aL=OF.util
local o=m.usedObj
G.cannonSeated=G.cannonSeated+1
local aX=G.cannonSeated
if aX>=aP then
G.cannonSeated=0
G.cannonEjects=G.cannonEjects+1
o.oInteractStatus=0
m.forwardVel=10
if m.vel~=nil then m.vel.y=30 end
if m.pos~=nil then m.pos.y=m.pos.y+120 end
local a4=m.marioObj
local bg=a4~=nil and a4.header~=nil and a4.header.gfx~=nil
and a4.header.gfx.node or nil
if bg~=nil and aL~=nil then
bg.flags=aL.add_flag(bg.flags,GRAPH_RENDER_ACTIVE or 0x0001)end
if set_mario_action~=nil then
set_mario_action(m,U,0)else
m.action=U
end
if aL~=nil and aL.asks(OF.notify,"show")then
OF.notify.show("The cannon jammed - out you go","warn",4)end
return true
end
if aX>=az and(aX-az)%30==0
and o.oAction==aK then
o.oAction=aQ
o.oCannonUnk10C=1
o.oCannonUnkF8=1
o.oCannonPlayerIndex=0
if aL~=nil then aL.optional("network_send_object",nil,o,true)end
G.cannonKicks=G.cannonKicks+1
return true
end
return false
end
G.cannon_unjam=aq
local function am(m)if m~=nil and m.playerIndex==0 then aq(m)end
if m==nil or m.playerIndex~=0 then return end
if m.action~=ap or m.usedObj==nil then
G.cannonFrames=0
return
end
local a5=OF.util
if a5==nil then
G.cannonFrames=0
return
end
if not aE()then
G.cannonFrames=0
return
end
if G.cannons_sealed()then
G.cannonFrames=0
return
end
if not a5.can_play(0)then
G.cannonFrames=0
return
end
if m.actionState~=al then return end
G.cannonFrames=G.cannonFrames+1
if G.cannonFrames<ay then return end
local pad=m.controller
if pad==nil then return end
if not a5.has_flag(pad.buttonPressed or 0,a1)then
pad.buttonPressed=(pad.buttonPressed or 0)+a1
G.cannonShots=G.cannonShots+1
if a5.asks(OF.notify,"show")then
OF.notify.show("Out you go - nobody camps in a cannon","warn",4)end
end
end
G.cannon_update=am
local aF=0.9
local function ao()if OF.util==nil then return end
if OF.util.menu_has_screen()then return end
local left=G.cannon_left()if left==nil then return end
if type(OF.util.banner_low)~="function"then return end
G.countdown_low("Firing in @s",left)end
function G.countdown_low(fmt,left)if type(OF.util.banner_low)~="function"then return false end
OF.util.banner_low(OF.lang.fill(fmt,tostring(left)),aF,255,210,140,255)return true
end
G.render_cannon=ao
local ab=0x4000
local aw=2
local bC=0x10000
local function bh(value)return((value+0x8000)%bC)-0x8000
end
G.cannonTurns=0
G.cannonWalled=0
local function N()
local bq=OF.util
if bq==nil then return false end
if not bq.asks(OF.rules,"value")then return false end
return(OF.rules.value("cannons")or 0)==aw
end
G.turn_all_round_wanted=N
local function aA(m)if m==nil or m.action~=ap or m.usedObj==nil then return end
if m.actionState~=al then return end
local aY=m.marioObj
if aY==nil then return end
local input=tonumber(aY.oMarioCannonInputYaw)or 0
if input>=ab or input<=-ab then
G.cannonWalled=G.cannonWalled+1
end
if not N()then return end
if input==0 then return end
local base=tonumber(aY.oMarioCannonObjectYaw)or 0
aY.oMarioCannonObjectYaw=bh(base+input)aY.oMarioCannonInputYaw=0
G.cannonTurns=G.cannonTurns+1
end
G.cannon_turn=aA
G.bodiesKept=0
function G.keep_bodies()
local ba=gMarioStates
if ba==nil then return 0 end
local put=0
for index=0,MAX_PLAYERS-1 do
local m=ba[index]
local bi=m~=nil and m.marioObj or nil
if bi~=nil and bi.activeFlags==0 then
bi.activeFlags=ACTIVE_FLAG_ACTIVE
G.bodiesKept=G.bodiesKept+1
put=put+1
end
end
return put
end
local aR=1
local a0=2
local bb=3
local function a6()
local mw=OF.modeworld
return mw~=nil and type(mw.text_is_taken)=="function"and mw.text_is_taken()==true
end
local function aH(o)if o==nil then return false end
local bn=CHAIN_CHOMP_RELEASED_TRIGGER_CUTSCENE or aR
if o.oChainChompReleaseStatus~=bn then return false end
if((o.oMoveFlags or 0)&(OBJ_MOVE_MASK_ON_GROUND or bb))==0 then return false end
if not a6()then return false end
o.oChainChompReleaseStatus=CHAIN_CHOMP_RELEASED_LUNGE_AROUND or a0
o.oTimer=0
G.chompsFreed=G.chompsFreed+1
return true
end
G.chompsFreed=0
G.chomp_loop=aH
G.LIFT_REACH=1000
G.liftsCalled=0
local function aN(o)if o==nil or o.oAction~=0 then return false end
if(o.oElevatorUnk100 or 0)==2 then return false end
local bottom,middle=o.oElevatorUnkF4,o.oElevatorUnkFC
if type(bottom)~="number"or type(middle)~="number"then return false end
if o.oPosY<=bottom then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil or m.marioObj==nil then return false end
if m.pos.y>=middle then return false end
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-bottom,m.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz>G.LIFT_REACH*G.LIFT_REACH then return false end
o.oAction=2
at_load("network_send_object",o,false)G.liftsCalled=G.liftsCalled+1
return true
end
G.lift_loop=aN
local a7={top=setmetatable({},{__mode="k"})}G.blindLifts=a7
local function R(bx)
local r=OF.util.optional("is_player_active",true,bx)return r~=false and r~=0
end
local aO,aB=nil,false
local function ai()for i=0,15 do
local aT=gMarioStates~=nil and gMarioStates[i]or nil
if aT~=nil and aT.marioObj~=nil then
local v=aT.visibleToObjects
if v~=nil and v~=false and v~=0 and R(aT)then
return true
end
end
end
return false
end
local function aG()
local at=get_global_timer~=nil and get_global_timer()or nil
if at==nil or at~=aO then
aO,aB=at,ai()end
return aB
end
local function aC(o)for i=0,15 do
local aU=gMarioStates~=nil and gMarioStates[i]or nil
if aU~=nil and aU.marioObj~=nil and aU.marioObj.platform==o
and R(aU)then
return true
end
end
return false
end
local function T(o)if o==nil then return false end
local bottom,top,middle=o.oElevatorUnkF4,o.oElevatorUnkF8,o.oElevatorUnkFC
if type(bottom)~="number"or type(top)~="number"or type(middle)~="number"then
return false
end
local O=a7.top[o]
local br=O~=nil and O.hx==o.oHomeX and O.hz==o.oHomeZ and O.on or false
if O==nil then O={};a7.top[o]=O end
O.on,O.hx,O.hz=o.oPosY>=top-1,o.oHomeX,o.oHomeZ
if(o.oElevatorUnk100 or 0)==2 or aG()then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil then return false end
local aI=o.oAction
if aI==3 or aI==4 then
if aC(o)or(m.action&ACT_FLAG_AIR)~=0 then return false end
o.oAction=aI==3 and 0 or 1
at_load("network_send_object",o,false)return true
end
if aI==0 and br and o.oPosY<=bottom+1 and(o.oElevatorUnk100 or 0)==0 then
o.oPosY=top
O.on,O.hx,O.hz=true,o.oHomeX,o.oHomeZ
if aC(o)then o.oAction=2 end
at_load("network_send_object",o,false)return true
end
return false
end
G.blind_lift=T
G.LIFT_VANILLA=10
G.LIFT_FACTOR=2.25
G.liftsSped=0
local function ad(o)if o==nil then return false end
local aZ=o.oAction
if aZ~=1 and aZ~=2 then return false end
local modes=OF.gamemodes
if modes==nil or type(modes.fast_elevators_on)~="function"or not modes.fast_elevators_on()then
return false
end
local spawner=OF.spawner
if spawner~=nil and type(spawner.tempo_lift_factor)=="function"and spawner.tempo_lift_factor()>=G.LIFT_FACTOR then
return false
end
local bottom,top=o.oElevatorUnkF4,o.oElevatorUnkF8
local bA=o.oVelY
if type(bottom)~="number"or type(top)~="number"or type(bA)~="number"then return false end
local bd=o.oPosY+bA*(G.LIFT_FACTOR-1)if aZ==1 then bd=math.min(bd,top)else bd=math.max(bd,bottom)end
o.oPosY=bd
G.liftsSped=G.liftsSped+1
return true
end
G.fast_lift=ad
local function aj(o)T(o)aN(o)ad(o)end
G.lift_loops=aj
G.BOBOMB_WAKE=4000
G.BOBOMB_PATROL_SPEED=5
G.BOBOMB_HOME=400
local function aS(o,bj)
local a8=at_load("is_point_within_radius_of_mario",o.oPosX,o.oPosY,o.oPosZ,bj)if a8==nil or a8==true or(type(a8)=="number"and a8~=0)then return false end
for i=0,15 do
local ae=gMarioStates~=nil and gMarioStates[i]or nil
local v=nil
if ae~=nil then v=ae.visibleToObjects end
if ae~=nil and ae.marioObj~=nil and(v==false or v==0)and R(ae)then
local dx,dy,dz=ae.pos.x-o.oPosX,ae.pos.y-o.oPosY,ae.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz<bj*bj then return true end
end
end
return false
end
local function a_(floor)if floor==nil then return false end
local t=floor.type
return t==(SURFACE_BURNING or 0x0001)or t==(SURFACE_DEATH_PLANE or 0x000A)end
local function av(o)if o==nil or o.activeFlags==0 then return false end
if(o.oHeldState or 0)~=(HELD_FREE or 0)or(o.oAction or 0)~=0 or(o.oBehParams2ndByte or 0)~=0 then
return false
end
if not aS(o,G.BOBOMB_WAKE)then return false end
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oMoveAngleYaw
o.oForwardVel=G.BOBOMB_PATROL_SPEED
if at_load("object_step")==nil then return false end
at_load("obj_return_home_if_safe",o,o.oHomeX,o.oHomeY,o.oHomeZ,G.BOBOMB_HOME)if a_(at_load("cur_obj_update_floor_height_and_get_floor"))then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oMoveAngleYaw=(yaw+0x8000)&0xFFFF
end
return true
end
G.blind_bobomb=av
G.HOOKS={{id=id_bhvBowsersSub,list=OBJ_LIST_SURFACE,replace=false,init=aD,loop=ah,why="the DDD submarine, which the save flags delete"},{id=id_bhvBowserSubDoor,list=OBJ_LIST_SURFACE,replace=false,init=aD,loop=ah,why="the DDD sub door, which goes with it"},{id=id_bhvCannonClosed,list=OBJ_LIST_SURFACE,replace=false,init=X,loop=aa,why="the cannon lid, which is the floor over the shaft"},{id=id_bhvChainChomp,list=OBJ_LIST_GENACTOR,replace=false,init=nil,loop=aH,why="the Chain Chomp, which waited for a dialog a round never lets open"},{id=id_bhvHmcElevatorPlatform,list=OBJ_LIST_SURFACE,replace=false,init=nil,loop=aj,why="Hazy Maze Cave's lift, which stayed up for a player below"},{id=id_bhvMeshElevator,list=OBJ_LIST_SURFACE,replace=false,init=nil,loop=aj,why="the mesh lift, the same"},{id=id_bhvRrElevatorPlatform,list=OBJ_LIST_SURFACE,replace=false,init=nil,loop=function(o)T(o)return ad(o)end,why="Rainbow Ride's lift, fast in the rounds that ask"},{id=id_bhvAnotherElavator,list=OBJ_LIST_SURFACE,replace=false,init=nil,loop=function(o)T(o)return ad(o)end,why="the game's fourth lift, fast in the rounds that ask"},{id=id_bhvBobomb,list=OBJ_LIST_DESTRUCTIVE,replace=false,init=nil,loop=av,why="the Bob-omb, which stood walking on the spot beside a player the world cannot see"},}G.installed={}for _,entry in ipairs(G.HOOKS)do
if entry.id~=nil then
if at_load("hook_behavior",entry.id,entry.list,entry.replace,entry.init,entry.loop)~=nil then
table.insert(G.installed,entry.why)end
end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,am,OF.LOCAL_MARIO)hook_event(HOOK_BEFORE_MARIO_UPDATE,function()G.reseal_frame()end,OF.LOCAL_MARIO)hook_event(HOOK_BEFORE_MARIO_UPDATE,aA)hook_event(HOOK_BEFORE_MARIO_UPDATE,function()G.keep_bodies()end,OF.ALL_SEATS)hook_event(HOOK_ON_HUD_RENDER,ao,{group="any"})G.LIFE_FLOOR=1
function G.hold_a_life(m)if m==nil or m.playerIndex~=0 then return false end
if type(m.numLives)~="number"or m.numLives>=G.LIFE_FLOOR then return false end
local rh=OF.romhack
if rh~=nil and type(rh.active)=="function"and rh.active()then
local modes=OF.gamemodes
local round=modes~=nil and type(modes.is_running)=="function"and modes.is_running()
local bD=OF.groups
if round and bD~=nil and type(bD.round_here)=="function"then round=bD.round_here()end
if not round then return false end
end
m.numLives=G.LIFE_FLOOR
return true
end
hook_event(HOOK_MARIO_UPDATE,G.hold_a_life,OF.LOCAL_MARIO)
function G.belt_carry(m)if m==nil or m.playerIndex~=0 or id_bhvTTCTreadmill==nil then return false end
local S=OF.spawner
if S==nil or type(S.tempo_rate)~="function"then return false end
local F=tonumber(S.tempo_rate())or 1
if F<=1 then return false end
if type(S.tempo_carries)=="function"and not S.tempo_carries(m)then return false end
local bs=m.marioObj
local aM=bs~=nil and bs.platform or nil
if aM==nil or aM.activeFlags==0 or obj_has_behavior_id(aM,id_bhvTTCTreadmill)==0 then return false end
local vx,vz=aM.oVelX or 0,aM.oVelZ or 0
local own=math.abs(aM.oForwardVel or 0)
local bB=math.sqrt(vx*vx+vz*vz)if own<=0 or bB<=0 or bB>own*1.05 then return false end
local dx,dz=vx*(F-1),vz*(F-1)
local bl=collision_find_surface_on_ray(m.pos.x,m.pos.y+80,m.pos.z,dx*1.5,0,dz*1.5)if bl~=nil and bl.surface~=nil and bl.surface.normal~=nil
and math.abs(bl.surface.normal.y)<0.5 then return false end
m.pos.x,m.pos.z=m.pos.x+dx,m.pos.z+dz
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.belt_carry,OF.LOCAL_MARIO)
function G.count()return#G.installed
end
