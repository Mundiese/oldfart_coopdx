OF=OF or{}
OF.groups=OF.groups or{}
local groups=OF.groups
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function aY(i)
local bp=gNetworkPlayers[i]return bp~=nil and bp.connected==true
end
local function aD()
local modes=OF.gamemodes
if modes==nil or modes.state==nil then return nil end
if modes.state()==modes.OFF then return nil end
return modes
end
local function N()
local modes=aD()if modes==nil or not asks(modes,"current")then return nil end
return modes.current()end
function groups.plays(i)i=i or 0
if groups.of(i)==groups.FREE then return false end
return groups.role(i)==groups.PLAY
end
function groups.sees_round(i)
local g=groups.of(i or 0)return g~=groups.FREE and g~=groups.PRACTICE
end
function groups.watching(i)return groups.role(i or 0)==groups.WATCH
end
function groups.round_here(a9)
local g=groups.mine()
local modes=OF.gamemodes
if modes~=nil and type(modes.is_running)=="function"then
local on=modes.is_running()if not on and a9 and type(modes.is_waiting)=="function"then on=modes.is_waiting()end
if on then
local mode=type(modes.current)=="function"and modes.current()or nil
local mg=groups.MODE
if mode~=nil and type(modes.contract_value)=="function"and modes.contract_value(mode,"group")=="RUN"then
mg=groups.RUN
end
if g==mg then return true end
if g==groups.FREE and not groups.has_list(mg)then
return not groups.sat_out(mg==groups.RUN and"run"or"mode")end
end
end
local run=OF.speedrun
if run==nil or type(run.is_running)~="function"or run.is_running()~=true then return false end
return g==groups.RUN or(g==groups.FREE and not groups.has_list(groups.RUN)and not groups.sat_out("run"))end
function groups.sat_out(kind)
local run=OF.speedrun
if run==nil or type(run.is_excluded)~="function"then return false end
return run.is_excluded(0,kind)==true
end
groups.ONLOOKER=3
function groups.body_group(i)
local g=groups.of(i or 0)if g==groups.FREE or g==groups.PRACTICE then return g end
if groups.role(i or 0)~=groups.PLAY then return groups.ONLOOKER end
return g
end
function groups.beside(i)if i==nil or i==0 then return false end
local np,mine=gNetworkPlayers[i],gNetworkPlayers[0]if np==nil or mine==nil or not np.connected then return false end
if np.currPositionValid==false then return false end
if not groups.same(i,0)then return false end
local m=gMarioStates~=nil and gMarioStates[i]or nil
if m~=nil and type(is_player_in_local_area)=="function"then
local aH=is_player_in_local_area(m)if aH~=nil then return aH~=0 and aH~=false end
end
return np.currLevelNum==mine.currLevelNum and np.currAreaIndex==mine.currAreaIndex
and(np.currActNum or 0)==(mine.currActNum or 0)and(np.currCourseNum or 0)==(mine.currCourseNum or 0)end
function groups.seen_here(i)if i==0 then return true end
if not groups.beside(i)then return false end
return not groups.hides_body(i)end
function groups.draws_body(i)if i==nil or i==0 then return true end
return groups.seen_here(i)end
function groups.apart(a,b)if a==nil or b==nil or a==b then return false end
if not groups.busy()then return false end
return groups.body_group(a)~=groups.body_group(b)end
function groups.may_attack(aI,aZ)if aI==nil or aZ==nil then return true end
local a,v=aI.playerIndex,aZ.playerIndex
if a==nil or v==nil then return true end
return not groups.apart(a,v)end
function groups.shares_room()if groups.mine()~=groups.FREE then return false end
local me=gNetworkPlayers[0]if me==nil then return false end
for j=1,MAX_PLAYERS-1 do
local bb=gNetworkPlayers[j]if bb~=nil and bb.connected and bb.currLevelNum==me.currLevelNum
and bb.currAreaIndex==me.currAreaIndex and bb.currActNum==me.currActNum
and groups.plays(j)then
return true
end
end
return false
end
function groups.out_of_reach(list)
local kept={}for _,am in ipairs(list or{})do
local li=type(network_local_index_from_global)=="function"and network_local_index_from_global(am)or nil
if li==nil or li<0 or groups.of(li)==groups.FREE then
kept[#kept+1]=am
end
end
return kept
end
local function aO(aJ)for _,kind in ipairs({INTERACT_COIN,INTERACT_STAR_OR_KEY,INTERACT_CAP,INTERACT_GRABBABLE,INTERACT_BREAKABLE,INTERACT_KOOPA_SHELL})do
if kind~=nil and aJ==kind then return true end
end
return false
end
function groups.refuses_touch(m,o,ai)if m==nil or o==nil then return false end
if m.playerIndex==0 and aO(ai)and groups.shares_room()then return true end
if m.playerIndex==0 and groups.ghosts(o)then return true end
if ai~=INTERACT_PLAYER then return false end
for j=0,MAX_PLAYERS-1 do
local other=gMarioStates[j]if other~=nil and other.marioObj==o then
return groups.apart(m.playerIndex,j)end
end
return false
end
groups.MARK_FIELD="oOfMark"groups.MARKS={[0]=0x4F460001,[1]=0x4F460002,[2]=0x4F460003}
local aF={[0x4F460001]=0,[0x4F460002]=1,[0x4F460003]=2}groups.marking=false
do
local a_=rawget(_G,"define_custom_obj_fields")if type(a_)=="function"then
local aK=a_({oOfMark="u32"})groups.marking=aK~=nil and aK~=false and aK~=0
end
end
function groups.placed_by(o)if o==nil or not groups.marking then return nil end
return aF[o[groups.MARK_FIELD]]end
groups.spawnFor=nil
local aP={MODE=1,RUN=2}
local function ae()if not groups.marking or not groups.busy()then return nil end
local owner=OF.hook_owner~=nil and OF.hook_owner()or nil
if owner=="FREE"and groups.mine()~=groups.FREE then return groups.MARKS[groups.FREE]end
local g=aP[owner]or groups.spawnFor
if g~=nil then return groups.MARKS[g]end
if not groups.plays(0)then return nil end
return groups.MARKS[groups.mine()]end
groups.spawn_mark=ae
function groups.spawning_for(g,fn,...)
local was=groups.spawnFor
groups.spawnFor=g
local ok,a,b=pcall(fn,...)groups.spawnFor=was
if not ok then error(a,0)end
return a,b
end
local aA,aa=nil,false
local function aU(o)
local fn,always=aA,aa
aA,aa=nil,false
if o~=nil and groups.marking then
local mark=(not always)and ae()or nil
o[groups.MARK_FIELD]=mark or groups.MARKS[groups.FREE]end
if fn~=nil then return fn(o)end
end
function groups.lobby_setup(fn,always)aA,aa=fn,always
return aU
end
local function aj(o)if o==nil then return end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=0,0,0
local bk=o.header~=nil and o.header.gfx or nil
local a=bk~=nil and bk.angle or nil
if a~=nil then a.x,a.y,a.z=0,0,0 end
end
groups.square_spawn=aj
function groups.keep_spawner_angle(o)
local m=gMarioStates~=nil and gMarioStates[0]or nil
local from=m~=nil and m.marioObj or nil
if o==nil or from==nil then return false end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=from.oFaceAnglePitch,from.oFaceAngleYaw,from.oFaceAngleRoll
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=from.oMoveAnglePitch,from.oMoveAngleYaw,from.oMoveAngleRoll
return true
end
local ab,T=nil,nil
local function av(o)
local fn,mark=ab,T
ab,T=nil,nil
local a0=nil
aj(o)if fn~=nil then a0=fn(o)end
if mark~=nil and o~=nil and groups.placed_by(o)==nil then
o[groups.MARK_FIELD]=mark
end
if o~=nil and groups.ghost_now~=nil then groups.ghost_now(o)end
return a0
end
local function ak(name)
local raw=rawget(_G,name)
local aw=(OF.shadowed~=nil and OF.shadowed[name])or raw
if type(aw)~="function"then return end
local al
local aB=false
local function call(engine,...)if engine==aw then return engine(...)end
aB=true
local ok,o=pcall(engine,...)aB=false
if not ok then error(o,0)end
return o
end
local function bi(o,model)if o~=nil and OF.slots~=nil and type(OF.slots.face_sprite)=="function"then
OF.slots.face_sprite(o,model)end
return o
end
al=function(bhv,model,x,y,z,fn,...)if aB then return aw(bhv,model,x,y,z,fn,...)end
local engine=rawget(_G,name)if engine==al or engine==raw or type(engine)~="function"then engine=aw end
local mark=ae()
local ba,a1=ab,T
ab,T=fn,mark
local o=call(engine,bhv,model,x,y,z,av,...)ab,T=ba,a1
local SP=OF.spawner
if o~=nil and SP~=nil and SP.on_spawned~=nil then SP.on_spawned(o,bhv)end
return bi(o,model)end
OF.shadowed=OF.shadowed or{}
OF.shadowed[name]=al
_ENV[name]=al
end
ak("spawn_sync_object")ak("spawn_non_sync_object")
function groups.secret_round()
local mode=N()return mode~=nil and(mode.noNametags==true or mode.secret==true)end
function groups.secret_from_me(i)if i==nil or i==0 then return false end
if not groups.secret_round()then return false end
if groups.mine()==groups.MODE then return false end
if groups.of(i)~=groups.MODE or not groups.plays(i)then return false end
local modes=OF.gamemodes
return not(asks(modes,"is_out")and modes.is_out(i)==true)end
function groups.may_watch(i)return not groups.secret_from_me(i)end
function groups.keeps_whereabouts()return groups.secret_round()and groups.mine()~=groups.MODE
end
function groups.outside_round()
local modes=aD()if modes==nil or not asks(modes,"hears_round")then return false end
return modes.hears_round()~=true
end
local function aE(i)
local mode=N()return mode~=nil and type(mode.keeps_body)=="function"and mode.keeps_body(i)==true
end
function groups.drawn_out(i)
local mode=N()return mode~=nil and type(mode.draws_out)=="function"and mode.draws_out(i)==true
end
local function aL(i)if i==nil or i==0 then return false end
local mode=N()
local modes=OF.gamemodes
if mode==nil or not asks(modes,"is_out")then return false end
if mode.outVanishes~=true and mode.hidesAlive~=true then return false end
if not modes.is_out(i)or modes.is_out(0)then return false end
if aE(i)then return false end
return groups.plays(0)end
local function a2()
local mode=N()
local modes=OF.gamemodes
if mode==nil or type(mode.dead_sees)~="function"or not asks(modes,"is_out")then return nil end
if not modes.is_out(0)or not groups.plays(0)then return nil end
return mode.dead_sees
end
function groups.hides_body(i)if i==nil or i==0 then return false end
if not groups.busy()or not aY(i)then return false end
if aE(i)or groups.drawn_out(i)then return false end
if aL(i)then return true end
local fn=a2()if fn~=nil and fn(i)~=true then return true end
return groups.body_group(i)~=groups.mine()end
function groups.hides_reflection(aQ)return groups.hides_body(aQ)end
function groups.mutes_voice(m)if m==nil or m.playerIndex==nil then return false end
return groups.hides_body(m.playerIndex)end
local function aC(o)
local header=o.header
local bl=header~=nil and header.gfx or nil
return bl~=nil and bl.node or nil
end
local G=GRAPH_RENDER_INVISIBLE or 16
groups.PARTICLES_HELD=0x7FFFFFFF
local O,P={},{}
function groups.hide_body(m)if m==nil or m.marioObj==nil or m.playerIndex==0 then return false end
local i,o=m.playerIndex,m.marioObj
if groups.hides_body(i)then
local aV=aC(o)if aV~=nil and not OF.util.has_flag(aV.flags,G)then
aV.flags=aV.flags+G
end
o.oActiveParticleFlags=groups.PARTICLES_HELD
O[i]=true
o.oIntangibleTimer=-1
P[i]=true
m.visibleToObjects=false
return true
end
if O[i]then
O[i]=nil
o.oActiveParticleFlags=0
end
if P[i]then
P[i]=nil
if o.oIntangibleTimer==-1 and groups.beside(i)then o.oIntangibleTimer=0 end
end
return false
end
groups.ghostingNow=false
groups.ghostFlag=OF.feature~=nil and OF.feature("groups.ghosting",false)or{on=true}
local ag=groups.FREE
groups.sweptGhosts=setmetatable({},{__mode="k"})
local function a6()return(groups.marking and groups.busy())and true or false
end
function groups.ghosts(o)if not groups.ghostingNow or o==nil then return false end
if groups.sweptGhosts[o]~=nil and ag==groups.MODE then return true end
local by=groups.placed_by(o)return by~=nil and by~=ag
end
function groups.ghost_swept(o)if o==nil then return false end
groups.sweptGhosts[o]=true
if OF.util.asks(OF.spawner,"wake")then OF.spawner.wake(o)end
return true
end
function groups.forget_swept()
local n=0
for o in pairs(groups.sweptGhosts)do
groups.sweptGhosts[o]=nil
n=n+1
end
if n>0 and OF.util.asks(OF.spawner,"wake_all")then OF.spawner.wake_all()end
return n
end
local function U(o)return groups.placed_by(o)~=nil or groups.sweptGhosts[o]~=nil
end
local J={}
local R={}
local ad=0
groups.SWEEP_FRAMES=10
local aR={"OBJ_LIST_EXT","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_LEVEL","OBJ_LIST_DEFAULT","OBJ_LIST_SURFACE","OBJ_LIST_POLELIKE","OBJ_LIST_SPAWNER","OBJ_LIST_UNIMPORTANT"}
local function a3(o,kept)J[o]=nil
if o.activeFlags==0 or not U(o)then return end
if kept.dist~=nil then o.oCollisionDistance=kept.dist end
if kept.hook~=nil then o.hookRender=kept.hook end
end
local function bd(o)
local kept=J[o]if kept==nil then
kept={dist=o.oCollisionDistance,hook=o.hookRender}J[o]=kept
elseif kept.dist==nil then
kept.dist=o.oCollisionDistance
end
o.oCollisionDistance=0
if o.hookRender~=1 then o.hookRender=1 end
end
local function aq(o)if o==nil or not groups.ghostingNow or J[o]==nil then return end
local aW=aC(o)if aW~=nil and not OF.util.has_flag(aW.flags,G)then
aW.flags=aW.flags+G
R[o]=true
end
end
local function aG()if next(R)==nil then return end
for o in pairs(R)do
R[o]=nil
local aX=o.activeFlags~=0 and aC(o)or nil
if aX~=nil and OF.util.has_flag(aX.flags,G)then
aX.flags=aX.flags-G
end
end
end
function groups.ghost_now(o)if o==nil or J[o]~=nil or not groups.ghosts(o)then return false end
J[o]={dist=nil,hook=o.hookRender}if o.hookRender~=1 then o.hookRender=1 end
return true
end
function groups.ghost_frame()aG()
local on=a6()if on~=groups.ghostingNow and OF.util.asks(OF.spawner,"wake_all")then
OF.spawner.wake_all()end
groups.ghostingNow=on
groups.ghostFlag.on=on
if on then ag=groups.mine()end
if not on then
if next(J)~=nil then
for o,kept in pairs(J)do a3(o,kept)end
end
ad=0
return 0
end
if ad<=0 and obj_get_first~=nil then
ad=groups.SWEEP_FRAMES
for _,name in ipairs(aR)do
local list=rawget(_G,name)
local o=list~=nil and obj_get_first(list)or nil
while o~=nil do
if groups.ghosts(o)then bd(o)end
o=obj_get_next(o)end
end
end
ad=ad-1
local count=0
for o in pairs(J)do
if o.activeFlags==0 or not U(o)then
J[o]=nil
elseif not groups.ghosts(o)then
a3(o,J[o])else
bd(o)count=count+1
end
end
return count
end
groups.MUTED_SOUND=15<<28
local function ao(o)
local header=o~=nil and o.header or nil
local bn=header~=nil and header.gfx or nil
return bn~=nil and bn.cameraToObject or nil
end
local function ax(bf,at)return at~=nil and bf.x==at.x and bf.y==at.y and bf.z==at.z
end
function groups.mutes_sound(aT)if aT==nil or not groups.busy()then return nil end
if aT.x==0 and aT.y==0 and aT.z==0 then return nil end
for i=1,MAX_PLAYERS-1 do
if O[i]and groups.hides_body(i)then
local m=gMarioStates[i]if ax(aT,ao(m~=nil and m.marioObj or nil))then return groups.MUTED_SOUND end
end
end
for o in pairs(J)do
if ax(aT,ao(o))then return groups.MUTED_SOUND end
end
return nil
end
local function ay()
local X=OF.spectate
if X==nil or X.target==nil or not asks(X,"stop")then return false end
local bo=type(network_local_index_from_global)=="function"and network_local_index_from_global(X.target)or nil
if bo==nil or bo<0 or groups.may_watch(bo)then return false end
X.stop()if asks(OF.notify,"show")then
OF.notify.show(OF.lang.t("A hide round is on - you cannot watch its players"),"warn",4)end
return true
end
local ah,ap,az=false,false,false
local function bj()
local now,a8=groups.plays(0),groups.watching(0)if now~=ah or a8~=ap then
local a4=now~=ah
ah,ap=now,a8
local panel=OF.panel
if a4 and now and asks(panel,"remember_before_round")then panel.remember_before_round()end
if a4 and not now and asks(panel,"restore_after_round")then panel.restore_after_round()end
if asks(OF.cheats,"room_changed")then OF.cheats.room_changed()end
if asks(OF.rules,"apply")then OF.rules.apply()end
if asks(panel,"mark_dirty")then panel.mark_dirty()end
end
local keep=groups.keeps_whereabouts()if keep~=az then
az=keep
if asks(OF.rules,"apply")then OF.rules.apply()end
end
end
groups.SKIPPED_ROUND="You are in the speedrun - this round goes on without you."groups.SKIPPED_RUN="You are in the round - this speedrun goes on without you."
local aM,a5=false,false
local function aS()
local round,run=groups.has_list(groups.MODE),groups.has_list(groups.RUN)
local aN=nil
if round and not aM and groups.mine()==groups.RUN and groups.plays(0)then
aN=groups.SKIPPED_ROUND
elseif run and not a5 and groups.mine()==groups.MODE and groups.plays(0)then
aN=groups.SKIPPED_RUN
end
aM,a5=round,run
if aN~=nil and asks(OF.notify,"show")then OF.notify.show(OF.lang.t(aN),"info",6)end
return aN
end
hook_event(HOOK_UPDATE,function()bj()if asks(OF.gamemodes,"iso_frame")then OF.gamemodes.iso_frame()end
aS()groups.ghost_frame()ay()end)hook_event(HOOK_ON_OBJECT_RENDER,aq,{when=groups.ghostFlag,busy=J})hook_event(HOOK_ALLOW_PVP_ATTACK,function(a7,bg)if groups.may_attack(a7,bg)then return nil end
return false
end)
function groups.is_hub(level)return groups.kind_of(level)=="hub"end
function groups.private_act(bh)return type(bh)=="number"and groups.instance_of_act(bh)>0 and bh~=groups.CREDITS_ACT
end
function groups.scope_ready()return true
end
