OF=OF or{}
local G="running"
OF.course=OF.course or{}
local course=OF.course
course.BOSSES={
{name="King Bob-omb",level=LEVEL_BOB,area=1,act=1,star=0,
instanced=true,
spawn={area=1,x=2800,y=4293,z=-5200,yaw=-19570}},
{name="King Whomp",level=LEVEL_WF,area=1,act=1,star=0,
instanced=true,
spawn={area=1,x=0,y=3584,z=1000,yaw=-32768}},
{name="Big Boo (the balcony)",level=LEVEL_BBH,area=1,act=1,
star=4,instanced=true,
spawn={area=1,x=400,y=1922,z=2350,yaw=13238}},
{name="The Big Bully",level=LEVEL_LLL,area=1,act=1,star=0,
instanced=true,
spawn={area=1,x=-470,y=307,z=-4385,yaw=16384}},
{name="Chill Bully",level=LEVEL_SL,area=1,act=2,star=1,
instanced=true,
spawn={area=1,x=350,y=1352,z=-4300,yaw=-32108}},
{name="Eyerok",level=LEVEL_SSL,area=1,act=4,star=3,
instanced=true,warpArea=2,
hop={x=0,y=240,z=-1330,floor=233},
spawn={area=3,x=0,y=-1534,z=-2500,yaw=-32768}},
{name="Wiggler",level=LEVEL_THI,area=1,act=6,star=5,
instanced=true,warpArea=3,
spawn={area=3,x=0,y=1885,z=900,yaw=32584}},
{name="Bowser",level=LEVEL_BOWSER_1,area=1,act=1,
instanced=true,stallSeconds=60},
{name="Bowser again",level=LEVEL_BOWSER_2,area=1,act=1,
instanced=true,stallSeconds=60},
{name="Bowser, finally",level=LEVEL_BOWSER_3,area=1,act=1,
instanced=true,stallSeconds=3*60},
}
local function U()
local mode=OF.gamemodes.current()
if mode==nil or mode.stages==nil then return nil end
if not OF.gamemodes.is_running()then return nil end
return mode
end
course.FLOOR_KEY="ofM_CourseFloor"
course.STALL_SECONDS=120
function course.stall_seconds(mode,stage)
if mode==nil then mode=OF.gamemodes.current()end
if stage~=nil and type(stage.stallSeconds)=="number"and stage.stallSeconds>0 then
return math.floor(stage.stallSeconds)
end
local want=mode~=nil and mode.stallSeconds or nil
if type(want)~="number"or want<=0 then return course.STALL_SECONDS end
return math.floor(want)
end
function course.backstop(mode)
local total=0
for number=1,#mode.stages do
total=total+course.stall_seconds(mode,mode.stages[number])
end
return total
end
function course.floor()
return gGlobalSyncTable[course.FLOOR_KEY]or 0
end
local function aa(a4)
local row=gPlayerSyncTable[a4]
local done=OF.util.row_score(row)
if course.floor()>done then done=course.floor()end
return done
end
local function J()
return aa(0)+1
end
local ap=nil
local function aH()
local bN=gNetworkPlayers[0]
if bN==nil then return end
ap={level=bN.currLevelNum,area=bN.currAreaIndex,act=bN.currActNum}
end
local function bw()
local aB=ap
ap=nil
if aB==nil then return end
if OF.util.asks(OF.groups,"owns_return")and OF.groups.owns_return()then return end
local bS=gNetworkPlayers[0]
if bS~=nil and bS.currLevelNum==aB.level
and bS.currAreaIndex==aB.area then
return
end
OF.net.warp_local(aB.level,aB.area,aB.act)
end
course.ORDER_KEY="ofM_CourseOrder"
course.wantShuffle=course.wantShuffle or false
course.ORDER_OPTIONS={
{key="order",name="Running order",
help="which order the stages come in",
choices={
{key="listed",name="the game's order",
help="the order the game itself puts its own stages in"},
{key="shuffled",name="shuffled",
help="a fresh order each round - a pinned last stage stays last"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
}
function course.order()
local aK=gGlobalSyncTable[course.ORDER_KEY]
if aK==nil or aK==""then return nil end
local list={}
for piece in string.gmatch(tostring(aK),"[^,]+")do
local index=math.floor(tonumber(piece)or 0)
if index<=0 then return nil end
table.insert(list,index)
end
return#list>0 and list or nil
end
local function bx(a,b)
while b~=0 do a,b=b,a%b end
return a==1
end
function course.stride(count)
if type(count)~="number"or count<3 then return 1 end
for step=math.floor(count/2),count-1 do
if bx(step,count)then return step end
end
return 1
end
function course.lane_for(aW,count)
if type(count)~="number"or count<=1 then return 0 end
local index=math.floor(tonumber(aW)or 0)
if index<0 then index=0 end
return(index*course.stride(count))%count
end
function course.lane_of(mode,a5)
if mode==nil or mode.stages==nil then return 0 end
if not mode.lanes then return 0 end
return course.lane_for(network_global_index_from_local(a5 or 0),
#mode.stages)
end
course.INSTANCE_ACT=7
function course.instance_act(aX)
local index=math.floor(tonumber(aX)or 0)
if index<0 then index=0 end
return course.INSTANCE_ACT+index
end
function course.act_for(stage,_)
if stage==nil then return nil end
if not stage.instanced then return stage.act end
local b4=OF.groups
if b4~=nil and type(b4.own_act)=="function"then
local bO=b4.own_act(stage.act or 1,0)
if bO~=nil then return bO end
end
return stage.act
end
function course.index_at(mode,number,bq)
if mode==nil or mode.stages==nil or number==nil then return nil end
local count=#mode.stages
if count==0 or number<1 or number>count then return nil end
local aq=number
if bq~=nil and bq>0 then
aq=((number-1+bq)%count)+1
end
local order=course.order()
return order~=nil and order[aq]or aq
end
function course.stage_at(mode,number,bT)
local at=course.index_at(mode,number,bT)
if at==nil then return nil end
return mode.stages[at]
end
function course.shuffled(count)
OF.util.seed_random()
local list={}
for i=1,count do list[i]=i end
for i=count,2,-1 do
local j=math.random(i)
list[i],list[j]=list[j],list[i]
end
return list
end
function course.publish_order(mode)
if mode==nil or mode.stages==nil then return false end
if not course.wantShuffle then
OF.util.publish(course.ORDER_KEY,"")
return true
end
local parts={}
local count=#mode.stages
local a6=count
if mode.pinLast and count>1 then a6=count-1 end
for _,index in ipairs(course.shuffled(a6))do
table.insert(parts,tostring(index))
end
if a6<count then table.insert(parts,tostring(count))end
return OF.util.publish(course.ORDER_KEY,table.concat(parts,","))
end
function course.warp_area(stage)
if stage==nil then return 1 end
return stage.warpArea or stage.area or 1
end
local function a7(mode,number)
local stage=course.stage_at(mode,number,course.lane_of(mode,0))
if stage==nil then return end
local bP=course.act_for(stage,network_global_index_from_local(0))
if OF.util.asks(OF.gamemodes,"hold_here")
and OF.util.asks(OF.gamemodes,"is_running")
and OF.gamemodes.is_running()then
OF.gamemodes.hold_here(stage.level,course.warp_area(stage),bP,stage.also)
end
OF.net.warp_local(stage.level,course.warp_area(stage),bP,stage.also)
end
course.ARENA={
[LEVEL_BOB]={
{bhv=id_bhvKingBobomb,model=E_MODEL_KING_BOBOMB,
x=1636,y=4242,z=-5567,yaw=-147,params=0x00000000},
},
[LEVEL_WF]={
{bhv=id_bhvWhompKingBoss,model=E_MODEL_WHOMP,
x=0,y=3584,z=0,yaw=0,params=0x00000000},
},
[LEVEL_BBH]={
{bhv=id_bhvBalconyBigBoo,model=E_MODEL_BOO,
x=1030,y=1922,z=2546,yaw=-90,params=0x04000000},
},
}
function course.arena_for(stage)
if stage==nil or not stage.instanced then return nil end
return course.ARENA[stage.level]
end
local aL=300
local P=0
local function ak(degrees)
local raw=(tonumber(degrees)or 0)*0x8000
if raw<0 then return-math.floor(-raw/180)end
return math.floor(raw/180)
end
local ai={}
local function aF(thing)
if thing==nil or thing.bhv==nil or OF.slots==nil then return nil end
local turn,bt,bB=ak(thing.yaw),ak(thing.pitch),ak(thing.roll)
local params=thing.params or 0
local o=OF.slots.spawn_sync(thing.bhv,thing.model,thing.x,thing.y,thing.z,function(o)
o.oBehParams=params
o.oBehParams2ndByte=math.floor(params/0x10000)%0x100
o.oMoveAngleYaw,o.oFaceAngleYaw=turn,turn
o.oMoveAnglePitch,o.oFaceAnglePitch=bt,bt
o.oMoveAngleRoll,o.oFaceAngleRoll=bB,bB
end,true)
if o~=nil then ai[#ai+1]=o end
return o
end
function course.unstock()
local n=0
for i=#ai,1,-1 do
local o=ai[i]
ai[i]=nil
if OF.util.alive(o)and OF.slots~=nil then
OF.slots.delete_synced(o)
n=n+1
end
end
return n
end
function course.stock_tick()
if P<=0 then return false end
P=P-1
local mode=U()
if mode==nil then P=0 return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=G then P=0 return false end
local stage=course.stage_at(mode,J(),
course.lane_of(mode,0))
local want=course.arena_for(stage)
if want==nil or#want==0 then P=0 return false end
local bU=gNetworkPlayers[0]
if bU==nil or bU.currLevelNum~=stage.level
or bU.currAreaIndex~=stage.area then
return false
end
if OF.util.asks(OF.romhack,"vanilla")and not OF.romhack.vanilla(stage.level)then
P=0
return false
end
if OF.util.optional("obj_get_first_with_behavior_id",nil,
want[1].bhv)~=nil then
P=0
return false
end
if aF(want[1])==nil then return false end
for index=2,#want do aF(want[index])end
P=0
return true
end
OF.gamemodes.hook("bossrush",HOOK_ON_LEVEL_INIT,function()P=aL end)
OF.gamemodes.hook("bossrush",HOOK_UPDATE,function()course.stock_tick()end)
course.HOP_EVERY,course.HOP_TRIES=20,3
local R={arrival=0,done=-1,hopFrames=0,hopTries=0}
function course.settle_reset()
R.arrival=R.arrival+1
R.hopFrames,R.hopTries=0,0
end
function course.settle_spawn(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if R.done==R.arrival then return false end
local mode=U()
if mode==nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return false end
local stage=course.stage_at(mode,J(),course.lane_of(mode,0))
if stage==nil or stage.spawn==nil then return false end
local np=gNetworkPlayers[0]
if np==nil or np.currLevelNum~=stage.level then return false end
if np.currAreaSyncValid==false then return false end
if not OF.util.asks(OF.doorways,"put_at")then return false end
local al=stage.spawn
if np.currAreaIndex~=al.area then
local bk=stage.hop
if bk==nil or np.currAreaIndex~=course.warp_area(stage)then return false end
R.hopFrames=R.hopFrames+1
if R.hopTries<course.HOP_TRIES
and(R.hopFrames==1 or R.hopFrames%course.HOP_EVERY==0)then
R.hopTries=R.hopTries+1
OF.doorways.put_at(m,bk.x,bk.y,bk.z,{floor=bk.floor,venue=false})
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
return true
end
return false
end
local y=al.y
local aM=OF.util.optional("find_floor_height",nil,al.x,al.y+300,al.z)
if type(aM)=="number"and math.abs(aM-al.y)<=200 then y=aM end
OF.doorways.put_at(m,al.x,y,al.z,{floor=y,venue=false})
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.peakHeight=y
if m.faceAngle~=nil then m.faceAngle.y=al.yaw end
OF.util.camera_behind_soon()
if ACT_IDLE~=nil then set_mario_action(m,ACT_IDLE,0)end
R.done=R.arrival
return true
end
OF.gamemodes.hook("bossrush",HOOK_ON_LEVEL_INIT,function()
course.settle_reset()
course.hit_arrive()
end)
OF.gamemodes.hook("bossrush",HOOK_MARIO_UPDATE,function(m)
course.settle_spawn(m)
course.hit_watch(m)
if m.playerIndex==0 then course.hit_follow()end
end,OF.LOCAL_MARIO)
OF.gamemodes.hook("bossrush",HOOK_ON_DEATH,function(m)course.hit_death(m)end)
local aG=","
function course.splits_of(a8)
local aN=gPlayerSyncTable[a8].ofSplits
local list={}
if aN==nil or aN==""then return list end
for piece in string.gmatch(tostring(aN),"[^"..aG.."]+")do
table.insert(list,math.floor(tonumber(piece)or 0))
end
return list
end
function course.total_of(a9)
local total=0
for _,split in ipairs(course.splits_of(a9))do
total=total+split
end
return total
end
local function aO(index)
local already=course.total_of(0)
local split=math.floor(OF.gamemodes.since_start())-already
if split<0 then split=0 end
local list=course.splits_of(0)
while#list<index-1 do table.insert(list,0)end
list[index]=split
local parts={}
for _,value in ipairs(list)do table.insert(parts,tostring(value))end
OF.util.publish_row(0,"ofSplits",(OF.util.pack_rows(parts,aG)))
end
local aP={}
local function aY(a,b)
if a.clean~=b.clean then return a.clean end
if a.finished~=b.finished then return a.finished end
if a.finished then
if a.total~=b.total then return a.total<b.total end
elseif a.done~=b.done then
return a.done>b.done
end
return a.name<b.name
end
function course.board()
local mode=OF.gamemodes.current()
if mode==nil or mode.stages==nil then return{}end
local bC=#mode.stages
local ba=course.damageless~=nil and course.damageless()
local bb={}
for _,entry in ipairs(OF.gamemodes.played())do
local index=entry.localIndex
local done=aa(index)
local total=course.total_of(index)
local aQ=done>=bC
local row=aP[index]
if row==nil then
row={}
aP[index]=row
end
row.localIndex=index
row.name=entry.np.name
row.done=done
row.total=total
row.finished=aQ
row.right=aQ and OF.gamemodes.clock(total)
or OF.lang.fill("@ of @",done,bC)
row.clean=true
if ba then
row.clean=course.hit_of(index)<=0
row.right=row.right.." "..OF.lang.t(row.clean and"clean"or"hit")
end
table.insert(bb,row)
end
table.sort(bb,aY)
return bb
end
local function ae(stage,level)
if stage==nil then return false end
if level==stage.level then return true end
for _,other in ipairs(stage.also or{})do
if level==other then return true end
end
return false
end
course.stage_covers=ae
function course.red_coins_here()
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
local total=area~=nil and area.numRedCoins or nil
if type(total)~="number"or total<=0 then return nil end
if count_objects_with_behavior==nil or get_behavior_from_id==nil then
return nil
end
local ok,left=pcall(count_objects_with_behavior,
get_behavior_from_id(id_bhvRedCoin))
if not ok or type(left)~="number"or left<0 then return nil end
local taken=total-left
if taken<0 then taken=0 end
if taken>total then taken=total end
return taken,total
end
function course.own_copy_here(stage)
if stage==nil or not stage.instanced then return true end
local b_=gNetworkPlayers[0]
local bD=b_~=nil and b_.currActNum or nil
local b0=OF.groups
if type(bD)~="number"or b0==nil or type(b0.own_act)~="function"then return true end
local mine=b0.own_act(stage.act or 1,0)
if mine==nil or bD==mine then return true end
local k=math.floor((bD-1)/(b0.ACTS_PER_INSTANCE or 6))
for _,sub in ipairs(b0.SUB_INSTANCES or{})do
if sub==k then return false end
end
return true
end
local function bd(stage,b1)
if not ae(stage,gNetworkPlayers[0].currLevelNum)then return false end
if not course.own_copy_here(stage)then return false end
if stage.star==nil then return true end
local index=OF.util.star_act_index(b1)
return index~=nil and index==stage.star
end
local function aC(mode,stage,index)
if stage==nil or index==nil then return 0 end
if stage.instanced then return 0 end
local aD=0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local i=entry.localIndex
if i~=0 then
local bE=course.index_at(mode,aa(i)+1,
course.lane_of(mode,i))
local b2=gNetworkPlayers[i]
if bE==index and b2~=nil
and ae(stage,b2.currLevelNum)then
aD=aD+1
end
end
end
return aD
end
local function aZ(m,bu,aR,aI)
if m==nil or m.playerIndex~=0 then return end
if aR~=INTERACT_STAR_OR_KEY then return end
if aI==false and bu~=nil
and not OF.util.has_flag(bu.oInteractStatus or 0,INT_STATUS_INTERACTED or 0x8000)then
return
end
local mode=U()
if mode==nil then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G then return end
local number=J()
local br=course.lane_of(mode,0)
local index=course.index_at(mode,number,br)
local stage=course.stage_at(mode,number,br)
if stage==nil or index==nil then return end
if stage.own then return end
if not bd(stage,bu)then return end
course.clear_stage(mode,number,br,index,stage,bu)
end
function course.clear_stage(mode,number,bV,index,stage,bQ)
local ad=course.stage_at(mode,number+1,bV)
local bz=ad~=nil
if bQ~=nil then OF.reserve.again(bQ,aC(mode,stage,index),bz)end
if ad==nil then
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
OF.util.publish_row(0,"ofScore",number)
aO(index)
OF.gamemodes.heal_checkpoint()
if ad==nil then
return
end
if OF.util.asks(OF.hud,"banner")then
if number+1>=#mode.stages then
OF.hud.banner("roundstate",OF.lang.t("FINAL STAGE"),OF.lang.t(ad.name),{quiet=true})
else
OF.hud.banner("objective",OF.lang.t("STAGE CLEAR"),OF.lang.t(ad.name),{quiet=true})
end
end
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND)
a7(mode,number+1)
end
OF.gamemodes.hook("bossrush",HOOK_ON_INTERACT,aZ)
do
local at,am=nil,nil
function course.own_stage_here()
local now=OF.util.optional("get_global_timer",nil)
if now~=nil and at==now then return am end
at,am=now,nil
local mode=U()
if mode==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.gamemodes.role(0)~=G then return nil end
local stage=course.stage_at(mode,J(),course.lane_of(mode,0))
local b3=gNetworkPlayers[0]
if stage==nil or not stage.own or b3==nil or b3.currLevelNum~=stage.level then return nil end
if not course.own_copy_here(stage)then return nil end
am=stage
return stage
end
function course.own_forget()at,am=nil,nil end
end
function course.thing_stands(row)
local stage=course.own_stage_here()
return stage~=nil and type(row)=="table"and row[1]==stage.foe
end
course.OWN_FALL_FRAMES=60
local N={number=nil,at=nil,foe=nil,seen=false}
local function a_(o,key)
if key~=N.foe then return end
local st=OF.foes.state~=nil and OF.foes.state[o]or nil
if st~=nil and st.act==OF.foes.ACT_DEATH then N.seen=true end
end
function course.own_tick(mode)
local stage=course.own_stage_here()
local number=J()
if stage==nil or N.number~=number then
N.number,N.at=number,nil
if stage==nil then return false end
end
local now=OF.util.optional("get_global_timer",0)or 0
if N.at==nil then
local F=OF.foes
if F==nil or type(F.each)~="function"then return false end
N.foe,N.seen=stage.foe,false
F.each(a_)
if not N.seen then return false end
N.at=now
end
if now-N.at<course.OWN_FALL_FRAMES then return false end
local bF=course.lane_of(mode,0)
local index=course.index_at(mode,number,bF)
N.at,N.number=nil,nil
if index==nil then return false end
course.clear_stage(mode,number,bF,index,stage,nil)
return true
end
function course.own_reset()N.number,N.at,N.seen=nil,nil,false end
course.HIT_KEY="ofBrHit"
course.HIT_GRACE=30
local T={last=nil,grace=0,done=false,seat=nil,wait=0}
function course.damageless()
return course.option_read~=nil and course.option_read("damageless")=="on"
end
function course.hit_of(bf)
local row=gPlayerSyncTable[bf]
local at=row~=nil and tonumber(row[course.HIT_KEY])or 0
return at or 0
end
function course.hit_arrive()
T.last,T.grace=nil,course.HIT_GRACE
end
function course.hit_reset()
if T.seat~=nil and OF.util.asks(OF.spectate,"stop")and OF.spectate.is_active()then
OF.spectate.stop()
end
T.last,T.grace,T.done,T.seat,T.wait=nil,0,false,nil,0
end
function course.hit_seat_for()
local best,near=nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if entry.localIndex~=0 then
local d=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or d<near then best,near=entry,d end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function aS()
if not OF.util.asks(OF.spectate,"start")then return false end
local gi=course.hit_seat_for()
if gi==nil then return false end
if OF.spectate.start(gi)==true then
T.seat=gi
return true
end
return false
end
function course.hit_follow()
if not T.done or T.seat==nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
T.wait=T.wait-1
if T.wait>0 then return false end
T.wait=30
if not OF.spectate.is_active()then
T.seat=nil
return false
end
local li=OF.util.local_from_global(T.seat)
if li~=nil and OF.gamemodes.role(li)==G then return false end
return aS()
end
local function a1()
if U()==nil or not course.damageless()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return false end
return true
end
function course.hit_watch(m)
if m==nil or m.playerIndex~=0 then return false end
if T.done or not a1()then
T.last=nil
return false
end
local hp=m.health or 0
if T.grace>0 then
T.grace=T.grace-1
T.last=hp
return false
end
local bW=(m.hurtCounter or 0)>0 or(T.last~=nil and hp<T.last)
T.last=hp
if not bW then return false end
return course.took_hit()
end
function course.hit_death(m)
if m==nil or m.playerIndex~=0 or T.done or not a1()then return false end
return course.took_hit()
end
function course.took_hit()
if T.done then return false end
T.done=true
local at=math.max(1,math.floor((OF.gamemodes.since_start()or 0)+0.5))
OF.util.publish_row(0,course.HIT_KEY,at)
local alone=#OF.gamemodes.with_role(G)<=1
OF.gamemodes.set_role(0,"out")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("HIT"),
OF.lang.t(alone and"Damageless - the run is over"or"Damageless - you are out"))
end
if not alone then
T.wait=30
aS()
end
return true
end
function course.hit_end()
if not course.damageless()then return false end
local running,hits,bg,bs=0,0,0,nil
for _,entry in ipairs(OF.gamemodes.played())do
bg=bg+1
if OF.gamemodes.role(entry.localIndex)==G then running=running+1 end
if course.hit_of(entry.localIndex)>0 then
hits=hits+1
bs=entry.np~=nil and entry.np.name or bs
end
end
if running>0 or hits==0 then return false end
if bg<=1 then
OF.gamemodes.finish("@ took a hit - the run is over.",nil,bs or"?")
else
OF.gamemodes.finish("Everybody took a hit - nobody stayed clean.")
end
return true
end
local ab=nil
local function aw(list,value)
local bA=OF.save.before
local ok=OF.save.set_flags(list,value)
OF.save.before=bA
return ok
end
function course.hold_caps(wanted)
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.save,"set_flags")then return false end
if wanted then
if ab~=nil then return false end
local were,off={},{}
for _,bh in ipairs(OF.save.CAP_FLAGS)do
were[bh]=OF.save.has_flag(bh)
if not were[bh]then table.insert(off,bh)end
end
ab=were
if#off>0 then aw(off,true)end
return true
end
if ab==nil then return false end
local were=ab
ab=nil
local back={}
for _,bG in ipairs(OF.save.CAP_FLAGS)do
if not were[bG]then table.insert(back,bG)end
end
if#back>0 then aw(back,false)end
return true
end
function course.caps_held()
return ab~=nil
end
local ao=4
local function bl(score,whole)
if type(score)~="number"or type(whole)~="number"or whole<=0 then
return 0
end
local step=math.floor(score*ao/whole)
if step<0 then return 0 end
if step>ao-1 then return ao-1 end
return step
end
function course.make(spec)
local ag,X,ah=-1,0,0
local O=nil
local mode={
key=spec.key,
reserveRound=true,
contract={
syncKeys={"ofM_CourseFloor","ofM_CourseOrder"},
late="play",
death="engine",
leaves=function(_,_)
end,
endStats={"Place","Time"},
controls={},
rules="Beat the game's bosses back to back, each in a copy of its own. The first to clear them all ends it; the rest are ranked by how far they got and how fast.",
},
name=spec.name,
blurb=spec.blurb,
how=spec.how,
stages=spec.stages,
options=spec.options,
settingPops=spec.settingPops,
minPlayers=spec.minPlayers or 1,
countsUp=spec.countsUp==true,
collectsStars=true,
allActs=false,
defaultLimit=spec.defaultLimit or 0,
stallSeconds=spec.stallSeconds,
lanes=spec.lanes~=false,
redCoins=spec.redCoins==true,
fightsBosses=spec.fightsBosses==true,
wantsCaps=spec.wantsCaps==true,
wingCap=spec.wingCap==true,
pinLast=spec.pinLast==true,
holdsPerRunner=true,
music=spec.music,
noArena=true,
maps="own",
resultsBy="splits",
caps={canDraw=true},
board=course.board,
wakesFoes=function()return course.own_stage_here()~=nil end,
thingStands=course.thing_stands,
}
function mode.setup(players,a2)
if(a2==nil or tonumber(a2.limit)==nil)and mode.stallSeconds~=nil then
OF.gamemodes.set_round_clock(course.backstop(mode))
end
course.wantShuffle=OF.gamemodes.option_is("order","shuffled")
course.publish_order(mode)
OF.util.publish(course.FLOOR_KEY,0)
if mode.wantsCaps then course.hold_caps(true)end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
end
function mode.on_start()
ag,X,ah=-1,0,course.floor()
O=nil
course.hit_reset()
course.own_reset()
if OF.gamemodes.role(0)~=G then return end
aH()
a7(mode,J())
end
local function a3(ax,number)
local bH=gNetworkPlayers[ax]
local stage=course.stage_at(mode,number,
course.lane_of(mode,ax))
if bH~=nil and stage~=nil then
local bX,why=OF.net.warp_player(bH.globalIndex,
stage.level,course.warp_area(stage),
course.act_for(stage,bH.globalIndex),true)
if not bX then
OF.notify.send_to(bH.globalIndex,
"The round could not take you to @ - @","bad",6,
stage.name,why or OF.lang.t("no reason was given"))
elseif number>1 then
OF.notify.send_to(bH.globalIndex,"The round is on @ - @",
"warn",6,stage.name,number.." of "..#mode.stages)
end
end
return stage~=nil
end
function mode.late_join(bi)
a3(bi,course.floor()+1)
return G
end
function mode.bank(bj)
return OF.util.score(bj)
end
function mode.rejoin(ay,kept)
if not OF.util.is_host()then return false end
if OF.gamemodes.role(ay)~=G then return false end
local done=math.max(course.floor(),math.floor(tonumber(kept)or 0))
if done>=#mode.stages then return false end
return a3(ay,done+1)
end
function mode.cleanup()
P=0
course.own_reset()
course.own_forget()
course.hit_reset()
course.unstock()
bw()
ag,X,ah=-1,0,0
O=nil
course.hold_caps(false)
end
local function az()
local current=OF.gamemodes.current()
local whole=current~=nil and current.stages~=nil and#current.stages or 0
if whole<=0 then return end
local first=O==nil
O=O or{}
local bn=false
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local bY=gNetworkPlayers[entry.localIndex]
if entry.localIndex~=0 and bY~=nil then
local step=bl(
OF.util.score(entry.localIndex),whole)
local was=O[bY.globalIndex]
if not first and step>(was or 0)then bn=true end
O[bY.globalIndex]=step
end
end
if bn then OF.gamemodes.cue("chime")end
end
function mode.update()
az()
course.own_tick(mode)
local floor=course.floor()
if floor==ah then return end
ah=floor
if OF.gamemodes.role(0)~=G then return end
if OF.util.score(0)>=floor then return end
local number=J()
local stage=course.stage_at(mode,number,course.lane_of(mode,0))
if stage==nil then return end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("MOVED ON"),OF.lang.t(stage.name))
end
a7(mode,number)
end
function mode.host_update()
if course.hit_end()then return end
local av=0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local done=OF.util.score(entry.localIndex)
if done>av then av=done end
if done>=#mode.stages then
local bI=gPlayerSyncTable[entry.localIndex].ofGmTime or 0
if bI>0 then
OF.gamemodes.finish("@ won the run - @ on the clock.",
entry.np.name,entry.np.name,OF.gamemodes.clock(bI))
else
OF.gamemodes.finish("@ won the run.",entry.np.name,
entry.np.name)
end
return
end
end
local aj=math.max(av,course.floor())
if aj~=ag then
ag=aj
X=0
return
end
X=X+1
if X<course.stall_seconds(mode,course.stage_at(mode,aj+1))*30 then return end
X=0
if aj>=#mode.stages-1 then return end
OF.util.publish(course.FLOOR_KEY,aj+1)
OF.gamemodes.tell_round("Nobody is getting through - everybody moves on.",
"warn",6)
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(G),
function(entry)
return aa(entry.localIndex)
end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody cleared a stage.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @ each.",nil,
best.." of "..#mode.stages)
else
OF.gamemodes.finish("@ won - furthest: @.",names[1],names[1],
best.." of "..#mode.stages)
end
end
function mode.terms()
local mine=#mode.stages>0
for _,stage in ipairs(mode.stages)do
if not stage.instanced then mine=false end
end
if mine then
return OF.lang.fill("first to clear all @ stages, one each",
tostring(#mode.stages))
end
return OF.lang.fill("first to clear all @ stages",tostring(#mode.stages))
end
function mode.standing(aA)
if OF.gamemodes.role(aA)~=G then return nil end
return aa(aA).."/"..#mode.stages
end
function mode.hud()
local a0=djui_hud_get_screen_width()
local aT=djui_hud_get_screen_height()
local number=J()
local stage=course.stage_at(mode,number,course.lane_of(mode,0))
if OF.util.asks(OF.hud,"state_line")and stage~=nil then
local taken,total=nil,nil
if mode.redCoins then taken,total=course.red_coins_here()end
if taken~=nil then
OF.hud.state_line("coins",nil,{prio=50,icons=course.coin_icons(taken,total)})
else
OF.hud.state_line("stage",OF.lang.fill("Stage @/@",number,#mode.stages),
{prio=20})
end
end
local rows=course.board()
if OF.util.asks(OF.gamemodes,"board_cap")then
rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(a0*0.03,aT*0.26,
OF.lang.t("Progress"),rows,
{scale=0.8,width=180,column=120})
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
return mode
end
course.BOSS_COUNTS={five=5,three=3,ten=10}
course.OWN_BOSSES={
{name="Vorhelm, the Elemental Warden",venue="wardenrest",foe="knight",stallSeconds=3*60},
{name="Liorah, the Thornbound Dancer",venue="felledgrove",foe="dancer",stallSeconds=3*60},
{name="Ferrox, the Siege Colossus",venue="slagpit",foe="mech",stallSeconds=3*60},
{name="Skarnith, the Webmother",venue="hollowloom",foe="spider",stallSeconds=3*60},
}
for _,row in ipairs(course.OWN_BOSSES)do row.instanced,row.own=true,true end
do
local bo,aE=nil,0
function course.own_here_mask()
local now=OF.util.optional("get_global_timer",nil)
if now~=nil and bo==now then return aE end
bo=now
aE=0
local A=OF.arena
if A==nil or type(A.find)~="function"then return aE end
for i,row in ipairs(course.OWN_BOSSES)do
local place=A.find(row.venue)
if place~=nil and type(place.level)=="number"then
row.level,row.area,row.act=place.level,place.area or 1,place.act or 1
aE=aE|(1<<(i-1))
end
end
return aE
end
end
function course.set_list(bJ)
if bJ~="own"and bJ~="mixed"then return course.BOSSES end
local here=course.own_here_mask()
local own={}
for i,row in ipairs(course.OWN_BOSSES)do
if(here&(1<<(i-1)))~=0 then own[#own+1]=row end
end
if#own==0 then return course.BOSSES end
if bJ=="own"then return own end
local list,bowsers={},{}
for _,row in ipairs(course.BOSSES)do
if row.level==LEVEL_BOWSER_1 or row.level==LEVEL_BOWSER_2 or row.level==LEVEL_BOWSER_3 then
bowsers[#bowsers+1]=row
else
list[#list+1]=row
end
end
for _,row in ipairs(own)do list[#list+1]=row end
for _,row in ipairs(bowsers)do list[#list+1]=row end
return list
end
course.STAGE_KEYS,course.STAGE_INDEX={},{}
do
local all={}
for _,row in ipairs(course.BOSSES)do all[#all+1]=row end
for _,row in ipairs(course.OWN_BOSSES)do all[#all+1]=row end
for i,row in ipairs(all)do
course.STAGE_KEYS[i]="st"..i
course.STAGE_INDEX[row.name]=i
end
course.STAGE_ROWS=all
end
function course.boss_pick_from(all,count)
count=math.max(1,math.min(#all,count or 5))
local list={}
for j=1,count do
local at=count==1 and#all
or math.floor(1+(j-1)*(#all-1)/(count-1)+0.5)
list[j]=all[at]
end
return list
end
do
local aU={}
function course.boss_pick(count)
local all=course.BOSSES
count=math.max(1,math.min(#all,count or 5))
if aU[count]==nil then
aU[count]=course.boss_pick_from(all,count)
end
return aU[count]
end
local built,aV=nil,nil
local function opt(bp)
local modes=OF.gamemodes
if OF.util.asks(modes,"current")then
local now=modes.current()
if now~=nil and now.key=="bossrush"then
return modes.option_now(bp)
elseif OF.util.asks(modes,"option_showing")then
return modes.option_showing("bossrush",bp)
end
end
return nil
end
course.option_read=opt
local bZ={vanilla=1,own=2,mixed=3}
local bK={five=1,three=2,ten=3,picked=4}
function course.chosen_list()
local bL=bZ[opt("set")or"vanilla"]or 1
local count=bK[opt("bosses")or"five"]or 1
local aJ=0
if count==4 then
for i,key in ipairs(course.STAGE_KEYS)do
if opt(key)~="off"then aJ=aJ+(1<<(i-1))end
end
end
local here=course.own_here_mask()
local bR=((aJ*16+here)*8+bL)*8+count
if built~=nil and aV==bR then return built end
local list=course.set_list(bL==2 and"own"or bL==3 and"mixed"or"vanilla")
if count==4 then
local kept={}
for _,row in ipairs(list)do
local at=course.STAGE_INDEX[row.name]
if at~=nil and(aJ&(1<<(at-1)))~=0 then kept[#kept+1]=row end
end
if#kept>0 then list=kept end
else
local n=course.BOSS_COUNTS[count==2 and"three"or count==3 and"ten"or"five"]or 5
if count==3 then n=#list end
list=course.boss_pick_from(list,n)
end
built,aV=list,bR
return list
end
local function chosen()return course.chosen_list()end
course.BOSSES_CHOSEN=setmetatable({},{
__index=function(_,i)return chosen()[i]end,
__len=function()return#chosen()end,
})
end
function course.coin_icons(taken,total)
local items={}
for i=1,math.min(total or 0,8)do
items[i]={icon="coin",tone="bad",empty=i>(taken or 0)}
end
return items
end
function course.own_offered()
return course.own_here_mask()~=0
end
course.BOSS_OPTIONS={
{key="set",name="Boss set",
help="the game's own bosses, this mod's own boss fights, or both",
choices={
{key="vanilla",name="the game's",help="King Bob-omb to Bowser in the Sky"},
{key="own",name="this mod's",offeredIf=function()return course.own_offered()end,
help="Vorhelm, Liorah, Ferrox and Skarnith, each in your own copy of their arena"},
{key="mixed",name="both",offeredIf=function()return course.own_offered()end,
help="the mod's own among the game's, before the three Bowsers"},
}},
{key="bosses",name="Bosses",
help="spread over the set's order, always ending on its last boss",
choices={
{key="five",name="five",help="about ten minutes"},
{key="three",name="three",help="a short run"},
{key="ten",name="all",help="every boss of the set - a long run"},
{key="picked",name="my pick",help="the bosses ticked under Stages..."},
}},
{key="damageless",name="Damageless",
help="any damage ends your run - alone the run is over, in a group you are out",
choices={
{key="off",name="off",help="a hit costs health, as always"},
{key="on",name="on",
help="a hit, a fall, lava or a boss's blow is out - the results say who stayed clean"},
}},
course.ORDER_OPTIONS[1],course.ORDER_OPTIONS[2],
}
for i,row in ipairs(course.STAGE_ROWS)do
local own=row.own==true
course.BOSS_OPTIONS[#course.BOSS_OPTIONS+1]={
key=course.STAGE_KEYS[i],name=row.name,
help=own and"one of the mod's own boss fights"or"one of the game's bosses",
shownIf=function(pick)
if pick("bosses")~="picked"then return false end
local bM=pick("set")
if own then return bM=="own"or bM=="mixed"end
return bM~="own"
end,
choices={
{key="on",name="on",help="this boss is a stage"},
{key="off",name="off",help="this boss is left out"},
}}
end
course.STAGE_POPS={
{name="Stages...",id="bossstages",
help="tick the bosses this run plays - nothing ticked plays the whole set",
keys=course.STAGE_KEYS,
right=function(m)
local list=course.chosen_list()
return OF.lang.fill("@ on",tostring(#list))
end},
}
course.make({
key="bossrush",
how="The bosses, back to back - five, three, all or your pick.\n"
.."The game's own, this mod's own boss fights, or both.\n"
.."Everybody runs the same ones in the same order.\n"
.."Every one of them is your own copy to fight.\n"
.."Beat one and you are sent straight to the next.\n"
.."Thirty seconds on one, then you move on (Bowser longer).\n"
.."First to clear them all ends it for the lobby.",
name="Boss Rush",
blurb="every boss in the game, one each",
stages=course.BOSSES_CHOSEN,
pinLast=true,
lanes=false,
music=SEQ_EVENT_BOSS,
fightsBosses=true,
options=course.BOSS_OPTIONS,
settingPops=course.STAGE_POPS,
stallSeconds=30,
countsUp=true,
defaultLimit=7*30+2*60+3*60,
})
