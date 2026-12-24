local dF=OF.bind("coss")
local aw=OF.bind("get_global_timer",0)
local b8=OF.bind("is_player_active",0)
local bN=OF.bind("obj_has_behavior_id",1)
local dG=OF.bind("sins")
local shooter={}
local bC="ofM_ShootTo"
local ai="ofM_ShootAt"
local ch=16
local ab="shooting"
local aA=25
local bt=30
local aC=24
local aL=40
local bu=60
local ci=55
local aT=560
local ba=240
local a_=2600
local a4=2.5
local b9=12
local bb=75+a4
local aB=BOBOMB_ACT_LAUNCHED or 1
local aD="oBobombBuddyCannonStatus"
local bk=0x4F464E01
local cj=16
shooter.NADE_MARK,shooter.NADE_MARKS,shooter.NADE_MARK_FIELD=bk,cj,aD
shooter.CHARGE_FULL=bt
shooter.THROW_RANGE=a_
shooter.GRENADE_REACH=aT
local dH=48
local bD={measured=2,slow=1,fast=3}
local bP="measured"
local P={key="ofM_DmQuad",lasts=10*30,respawn=120*30,
firstMid=45*30,reach=150,mineUntil=-9999,
model=function()return E_MODEL_MARIOS_METAL_CAP end}
local function eJ(...)
local A=OF.arms
if A~=nil and type(A.ray_wall)=="function"then return A.ray_wall(...)end
return OF.util.optional("collision_find_surface_on_ray",nil,...)
end
local function bQ()
if P.mine()then return bD.fast end
return bD[OF.gamemodes.option_now("bolt")or bP]
or bD[bP]
end
local function bE()
local hC=OF.gamemodes.current()
return hC==nil or hC.kitThrows~=false
end
shooter.kit_throws=bE
local function aR()
return bE()and not OF.gamemodes.option_is("nade","none")
end
local bR=750
local bl=2600
local g7=bl
local function ak()
return bE()and not OF.gamemodes.option_is("nut","off")
end
local bz=Y_BUTTON or 0x0080
local bF=B_BUTTON or 0x4000
local function bS()
return not OF.gamemodes.option_is("run","off")
end
local ag=nil
local aa=nil
local ah={}
local ad=-9999
local aj=false
local aM={on=false,was=false}
local marks={}
function shooter.mark_ours(c_,model)
if c_==nil then return nil end
marks[c_]={model=model,sync=c_.oSyncID,
x=c_.oHomeX,y=c_.oHomeY,z=c_.oHomeZ}
return c_
end
local function fD(ei,model)
local mark=marks[ei]
if mark==nil or mark.model~=model then return false end
if mark.sync~=nil and mark.sync~=0 then return ei.oSyncID==mark.sync end
return mark.x~=nil and ei.oHomeX==mark.x and ei.oHomeY==mark.y
and ei.oHomeZ==mark.z
end
function shooter.still_ours(cI,bhv,model)
if cI==nil or not OF.util.alive(cI)then return false end
if cI.activeFlags==nil or cI.activeFlags==0 then return false end
if bhv~=nil and bN(cI,bhv)==0 then
return false
end
if model~=nil and fD(cI,model)then return true end
if model~=nil
and OF.util.optional("obj_has_model_extended",1,cI,model)==0 then
return false
end
if model~=nil then shooter.mark_ours(cI,model)end
return true
end
local b1=0
local bG="ofShotFar"
local aG=nil
local ae=false
local cw=0
local al=nil
local ao=false
local cJ={near=false}
local cx=60
local bd=false
local bH=false
local function O()
return aw()or 0
end
local function ap()
local want=gGlobalSyncTable[bC]
if type(want)~="number"or want<=0 then return aA end
return math.floor(OF.util.clamp(want,5,100))
end
local function bI(dI)
local row=gPlayerSyncTable[dI]
return OF.util.row_score(row)
end
local ax={
OF.arms~=nil and OF.arms.LOADOUT_ROW or nil,
{key="bolt",name="Fire rate",
help="how long the one-shot rifle waits between shots",
shownIf={loadout="rifle"},
choices={
{key="measured",name="normal",
help="a beat and a half between shots; a miss gives a turn"},
{key="slow",name="slow",
help="a second and a half of nothing; every shot decides"},
{key="fast",name="fast",
help="a firefight rather than a duel"},
}},
{key="nade",name="Grenades",
help="whether Y throws a bob-omb that goes off where it lands",
choices={
{key="on",name="thrown on Y",
help="hold for a longer throw, let go to throw it"},
{key="none",name="no grenades",
help="rifles only; nothing clears a corner for you"},
}},
{key="nut",name="Flashbangs",
help="thrown on B: blinds and stuns where it lands - no kill",
choices={
{key="on",name="on",
help="at the crosshair with L held, ahead of you without"},
{key="off",name="off",
help="nothing blinds anybody this round"},
}},
{key="run",name="Sprinting",
help="whether X runs, on a bar, and the gun waits",
choices={
{key="on",name="X runs",
help="X to sprint, a bar of seconds; no shooting while you run"},
{key="off",name="everybody moves the same",
help="no run; position is won by where you already stood"},
}},
}
local mode={
key="shooter",
tagRule="shooter",
noLeaderMark=true,
name="Deathmatch",
blurb="five classes, a grenade, and everybody against everybody",
blurbTeams="five classes, a grenade, and the side with the most",
how="Pick a class: two guns each.\n"
.."R fires, from the hip too; hold L to aim.\n"
.."The Pair of Jacks has no sights: L fires the left gun, R the right.\n"
.."100 health; a headshot hurts most, a foot least.\n"
.."Health comes back five seconds after the last hit.\n"
.."D-Up switches gun, D-Right reloads. Pause (middle mouse on a keyboard): Change class.\n"
.."Y throws a grenade - hold it longer to throw it further.\n"
.."B: a flash bang that blinds and stuns; hold to throw far.\n"
.."Hold L as you throw and it lands at the crosshair.\n"
.."Sprint with X on the run - but the rifle will not fire.\n"
.."First to the count wins; on the clock, the most.",
aims={[ab]="Put them down. Aim for the head."},
minPlayers=2,
hackOk=true,
maps="surveyed",openCourses=true,
roomsOut={
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1},
{level=LEVEL_RR,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=1},
{level=LEVEL_SSL,area=2},{level=LEVEL_COTMC,area=1},
{level=LEVEL_CASTLE_GROUNDS,area=1},
},
surveyOut={{level=LEVEL_PSS,area=1},{level=LEVEL_VCUTM,area=1},
{level=LEVEL_TTC,area=1},{level=LEVEL_RR,area=1},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1},
{level=LEVEL_THI,area=1}},
spreadOpening=true,
surveyKeys={"points"},
room={sweep={"cannons"},rules={bubble=0}},
cheatsGiven={sniper=bQ},
roundKills=true,
noFriendlyFire=true,
defaultLimit=300,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=true,
fourSides=true,
sideHomes=true,
minPerSide=3,
spawnFlips=true,
target={name="kills to win",
asks="How many kills win the round",
default=aA,
min=5,max=100,step=5},
options={
OF.gamemodes.SIDES_ROW,
ax[1],ax[2],ax[3],ax[4],ax[5],
{key="medals",name="Medals",
help="Excellent and Humiliation, told to the two players involved",
choices={
{key="on",name="on",
help="two kills in three seconds; a kill with the knife"},
{key="off",name="off",
help="a kill is a kill, nothing more said"},
}},
{key="quad",name="Quad damage",
help="a pickup that takes the bolt away for ten seconds",
shownIf={loadout="rifle"},
choices={
{key="off",name="off",
help="nothing on the ground"},
{key="on",name="on",
help="first up after 30-60 s, back two minutes after"},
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
{key="killcam",name="Kill cam",
help="the seconds before you went down, from their side",
choices={
{key="on",name="shown while you fall",
help="no extra wait - it plays through the death"},
{key="off",name="no kill cam",
help="you watch yourself fall, as before"},
}},
},
}
function shooter.kit_here()
local fQ=OF.gamemodes.current()
return fQ~=nil and(fQ==mode or fQ.shooterKit==true)
end
function shooter.kit_allows(kind)
local fd=OF.gamemodes.current()
if fd==nil or fd==mode or type(fd.kit_allows)~="function"then return true end
local ok,hV=pcall(fd.kit_allows,kind)
return not ok or hV~=false
end
function shooter.kit_spent(kind)
local fe=OF.gamemodes.current()
if fe==nil or fe==mode or type(fe.kit_spent)~="function"then return end
pcall(fe.kit_spent,kind)
end
local b3=aA/4
local function cQ(count,teams)
local n=math.max(count,1)
if teams then
return math.floor(OF.util.clamp(OF.gamemodes.round_to(b3*n,5),20,100))
end
return math.floor(OF.util.clamp(OF.gamemodes.round_to(12+n,5),15,30))
end
mode.target.auto=function(n,teams)
return cQ(n,teams)
end
function mode.setup(players,fE)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ab)
end
local target=math.floor(tonumber(OF.gamemodes.auto_target(mode,players,
fE or{target=aA}))or aA)
OF.util.publish(bC,target)
return true
end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="snipers",name="Snipers",help="everybody a Marksman, no grenades, no flashbangs",
sets={loadout="marksman",nade="none",nut="off"}},
{key="arena",name="Arena",help="fast one-shot rifles, quad damage, high jumps",
sets={loadout="rifle",bolt="fast",quad="on",jump="high"}},
}
function shooter.kit_start()
ag=nil
shooter.hand_the_nut()
for at=#ah,1,-1 do ah[at]=nil end
ad=-9999
aj=false
b1=0
bH=false
ae=false
ao=false
bd=false
aa=nil
end
function mode.on_start()
shooter.kit_start()
if OF.util.asks(OF.terrain,"mode_fire")then OF.terrain.mode_fire()end
OF.util.publish_row(0,"ofScore",0)
OF.util.publish_row(0,bG,0)
aG=nil
P.forget()
return true
end
OF.gamemodes.hook(nil,HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if not shooter.kit_here()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
ao=true
shooter.diedAt={r=OF.packet_round(),t=shooter.round_frame()}
end)
function shooter.round_frame()
return math.floor((OF.gamemodes.since_start()or 0)*30)
end
function mode.late_join(dJ)
OF.gamemodes.set_role(dJ,ab)
return ab
end
local function ck(side)
local here=OF.gamemodes.here_place(0)
if here==nil then return nil end
local points=OF.gamemodes.surveyed_list(here,"points")
if points==nil then return nil end
if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 then
local g8=OF.teams.spread(points,OF.teams.count())
for index,hW in ipairs(OF.teams.LIST)do
if hW.key==side then return g8[index]or points[1]end
end
return points[1]
end
local at=(side=="blue")and 2 or 1
if points[3]~=nil then
local level=here.level or 0
local eK=(level%2==0)and"red"or"blue"
if side==eK then at=3 end
end
return points[at]or points[1]
end
local function bJ()
local text=gGlobalSyncTable[ai]
if type(text)~="string"or text==""then return nil end
local list=OF.gamemodes.unpack_points(text)
if list[1]==nil then return nil end
return list
end
shooter.draw=function(count)return math.random(count)end
local function cR()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 then
local o=gMarioStates[entry.localIndex]
if o~=nil and o.pos~=nil and OF.util.in_fight(entry.localIndex)
and OF.util.optional("is_player_active",0,o)~=0 then
table.insert(list,{x=o.pos.x,y=o.pos.y,z=o.pos.z})
end
end
end
return list
end
local function aE()
local points=bJ()
if points==nil then return nil end
local cl=OF.gamemodes.rank_spawns(points,
{enemies=cR(),from=OF.gamemodes.died_at()})
local free=0
for _,r in ipairs(cl)do if not r.busy then free=free+1 end end
local hX=free>0 and free or#cl
local half=math.max(1,math.floor(hX/2))
local pick=math.floor(shooter.draw(half)or 1)
if pick<1 or pick>half then pick=1 end
return cl[pick]~=nil and cl[pick].spot or nil
end
function mode.team_home(side)
if not OF.teams.in_play()then return nil end
return ck(side)
end
function shooter.side_point(side)
return ck(side)
end
function mode.death_place(from)
if OF.teams.in_play()then
return OF.gamemodes.team_respawn(OF.teams.of(0),from,mode)
end
return aE()
end
function mode.pin()
if OF.teams.in_play()then
OF.util.publish(ai,nil)
return
end
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local players=math.max(#OF.gamemodes.with_role(ab),1)
local list=OF.gamemodes.surveyed_list(here,"points",ch)
if list==nil or#list<2 then
OF.util.publish(ai,nil)
return
end
OF.util.publish(ai,OF.gamemodes.pack_points(shooter.deal(list)))
end
function shooter.publish_ffa_points(role)
if OF.teams.in_play()then
OF.util.publish(ai,nil)
return
end
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local players=math.max(#OF.gamemodes.with_role(role),1)
local list=OF.gamemodes.surveyed_list(here,"points",ch)
if list==nil or#list<2 then
OF.util.publish(ai,nil)
return
end
OF.util.publish(ai,OF.gamemodes.pack_points(shooter.deal(list)))
end
function shooter.ffa_respawn_point()
if OF.teams.in_play()then return nil end
return aE()
end
function shooter.deal(list)
local out={}
for index,hY in ipairs(list or{})do out[index]=hY end
for index=#out,2,-1 do
local other=math.floor(shooter.draw(index)or index)
if other<1 or other>index then other=index end
out[index],out[other]=out[other],out[index]
end
return out
end
local bT=45
local bf=160
local cy=5
local bO=240
local cz=150
local R={done=false,waited=0,pts=0,frame=0,at=nil,reload=false,again=false}
function shooter.opening_spot(mode)
local i9=gNetworkPlayers[0]
if i9==nil then return nil end
local mine=i9.globalIndex
local order={}
for _,entry in ipairs(OF.gamemodes.participants())do
if entry.np~=nil then table.insert(order,entry.np.globalIndex)end
end
table.sort(order)
local slot=nil
for index,di in ipairs(order)do
if di==mine then slot=index end
end
if slot==nil then return nil end
if OF.teams.in_play()then
local side=OF.teams.of(0)
local zone,group=OF.gamemodes.team_split(side,
OF.gamemodes.team_home(side,mode),nil,mode)
if zone~=nil then
order,slot=group,nil
for index,dj in ipairs(group)do
if dj==mine then slot=index end
end
if slot==nil then return nil end
end
local ok,at=true,zone
if at==nil then
if type(mode.death_place)~="function"then return nil end
ok,at=pcall(mode.death_place)
end
if not ok or type(at)~="table"or type(at.x)~="number"then
return nil
end
local count=math.max(#order,1)
local studio=OF.gamemodes.muster_venue~=nil and OF.gamemodes.muster_venue()or nil
if studio~=nil or OF.util.on_planet()then
local ox,ja,jb,why=OF.gamemodes.ring_spot(at.x,at.y,at.z,slot,count,
studio,bf)
if ox==nil and why=="probe"and R.waited<bT-1 then
return nil
end
if ox==nil then
ox,ja,jb=OF.gamemodes.near_spot(studio,at.x,at.z,slot)
end
if ox~=nil then return{x=ox,y=ja,z=jb}end
return{x=at.x,y=at.y,z=at.z}
end
local ff=(2*math.pi*(slot-1))/count
local x=at.x+math.sin(ff)*bf
local z=at.z+math.cos(ff)*bf
local ej=OF.util.optional("find_floor_height",nil,x,at.y+160,z)
if type(ej)~="number"or ej<at.y-300 then
return{x=at.x,y=at.y,z=at.z}
end
return{x=x,y=at.y,z=z}
end
local points=bJ()
if points==nil then return nil end
return points[slot]or aE()
end
function shooter.work_the_opening()
local mode=OF.gamemodes.current()
if mode==nil or mode.spreadOpening~=true
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
R.done,R.waited,R.pts,R.at,R.reload,R.again=false,0,0,nil,false,false
return false
end
R.frame=R.frame+1
local np=gNetworkPlayers[0]
if R.done then
if R.at~=nil and not R.again and R.frame-R.at<=cz then
if np~=nil and np.currAreaSyncValid==false then R.reload=true end
if R.reload and np~=nil and np.currAreaSyncValid~=false then
R.done,R.again,R.waited,R.pts=false,true,0,0
end
end
if R.done then return false end
end
if not OF.util.can_play(0)then return false end
if np==nil or np.currAreaSyncValid==false then return false end
local place=OF.gamemodes.round_place()
if place~=nil and(np.currLevelNum~=place.level
or np.currAreaIndex~=place.area)then
return false
end
local fF=tonumber((OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed))or 0
local at=nil
if fF<=cy then
at=shooter.opening_spot(mode)
else
at=aE()
if at==nil and type(mode.death_place)=="function"then
local fG,eM=pcall(mode.death_place)
if fG and type(eM)=="table"and eM.x~=nil then at=eM end
end
end
if at==nil then
if not OF.teams.in_play()and bJ()==nil and R.pts<bO then
R.pts=R.pts+1
return false
end
R.waited=R.waited+1
if R.waited>bT then R.done=true end
return false
end
R.done=true
R.at,R.reload=R.frame,false
local m=gMarioStates[0]
if m==nil or not OF.util.asks(OF.doorways,"put_at")then return false end
local put=OF.doorways.put_at(m,at.x,at.y,at.z)==true
if put then OF.util.camera_behind_soon()end
return put
end
function shooter.opened()
return R.done
end
function shooter.forget_opening()
R.done,R.waited,R.pts,R.at,R.reload,R.again=false,0,0,nil,false,false
end
OF.gamemodes.hook(nil,HOOK_UPDATE,shooter.work_the_opening)
do
local c0={}
for _,name in ipairs({"ACT_STANDING_DEATH","ACT_DEATH_ON_BACK",
"ACT_DEATH_ON_STOMACH","ACT_QUICKSAND_DEATH","ACT_ELECTROCUTION",
"ACT_SUFFOCATION","ACT_DROWNING","ACT_WATER_DEATH","ACT_EATEN_BY_BUBBA",
"ACT_DEATH_EXIT","ACT_FALLING_DEATH_EXIT","ACT_SPECIAL_DEATH_EXIT"})do
local id=_G[name]
if type(id)=="number"then c0[id]=true end
end
function shooter.dying(m)
if m==nil then return false end
if(m.health or 0x880)<0x100 then return true end
return c0[OF.act.of(m)or 0]==true
end
function shooter.death_action(m)
return m~=nil and c0[OF.act.of(m)or 0]==true
end
end
function shooter.may_throw()
if not shooter.kit_here()then return false end
if not shooter.kit_allows("grenade")then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
if shooter.actions_held(gMarioStates[0])then return false end
return O()>=ad
end
function shooter.charge_share()
if ag==nil then return nil end
return OF.util.clamp((O()-ag)/bt,0,1)
end
function shooter.nut_share()
if aa==nil then return nil end
local jc=OF.shootmove~=nil and OF.shootmove.KNIFE_TAP or 0
if O()-aa<jc then return nil end
return OF.util.clamp((O()-aa)/bt,0,1)
end
function shooter.nut_reach(share)
local k=OF.util.clamp(tonumber(share)or 1,0,1)
return bR+(bl-bR)*k
end
shooter.FLASH_LOB,shooter.FLASH_FAR=bR,bl
function shooter.grenade_cooldown()
local left=ad-O()
if left<0 then return 0 end
return left
end
function shooter.grenade_ready()
ad=O()
end
local function cS(dK)
local modes=OF.gamemodes
if not OF.util.asks(modes,"state")or modes.state()==modes.OFF then
return true
end
return OF.groups.plays(dK)
end
function shooter.blast_reaches(x,y,z,reach)
reach=tonumber(reach)or aT
local out={}
if type(x)~="number"then return out end
for _,entry in ipairs(OF.util.connected_players())do
local o=gMarioStates[entry.localIndex]
if o~=nil and o.pos~=nil
and OF.util.in_fight(entry.localIndex)
and cS(entry.localIndex)
and OF.util.optional("is_player_active",0,o)~=0 then
local dx,dy,dz=o.pos.x-x,o.pos.y-y,o.pos.z-z
if math.sqrt(dx*dx+dy*dy+dz*dz)<=reach then
table.insert(out,entry)
end
end
end
return out
end
local b4="standing"
local function aW(dl)
for _,entry in ipairs(OF.util.connected_players())do
if entry.np~=nil and entry.np.globalIndex==dl then
return entry
end
end
return nil
end
function shooter.death_card(g9,c1)
local _=g9
return"@ got you",(type(c1)=="string"and c1~="")and c1 or"?"
end
shooter.PUNCH_CAUSE="fists"
shooter.PUNCH_MARK=3
shooter.PUNCH_WINDOW=60
local bn=nil
function shooter.punched(bA)
if type(bA)~="number"then return end
bn={k=bA,t=aw()}
end
local function cA(data)
if data.m~=1 or data.c~=shooter.PUNCH_CAUSE or bn==nil then return false end
return bn.k==data.k and aw()-bn.t<=shooter.PUNCH_WINDOW
end
function shooter.put_down(am,dL,dM,fR)
if type(am)~="number"then return false end
local fg=dL==true and type(fR)=="table"and fR.punch==true
if fg then dM=shooter.PUNCH_CAUSE end
if not OF.util.asks(OF.powerups,"give")then return false end
ae=false
local a5=aW(am)
if a5~=nil then
ae=OF.teams.in_play()
and OF.teams.same(0,a5.localIndex)
local hD=OF.gamemodes.current()
if ae and hD~=nil and hD.noFriendlyFire==true
and a5.localIndex~=0 then
return false
end
if not OF.util.can_play(a5.localIndex)then return false end
if OF.gamemodes.is_out(a5.localIndex)then return false end
local o=gMarioStates[a5.localIndex]
local action=o~=nil and OF.act.of(o)or nil
local already=OF.util.action_group(action)
==OF.util.action_group(ACT_GROUP_CUTSCENE)
if already then return false end
if OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(a5.localIndex)then
return false
end
if o~=nil and(o.invincTimer or 0)>(fg and shooter.PUNCH_MARK or 0)then return false end
end
if a5~=nil and a5.localIndex~=0 and not shooter.round_kills()
and OF.util.asks(OF.arms,"lobby_harm_ok")and not OF.arms.lobby_harm_ok()then
return false
end
if a5~=nil and a5.localIndex~=0 and shooter.round_kills()then
OF.util.send_to_player(a5.localIndex,OF.packet_stamp({ofp=shooter.PACKET_SHOT,
k=network_global_index_from_local(0),v=am,
m=dL==true and 1 or 0,c=dM,t=shooter.round_frame()}))
return false,"sent"
end
local ok,why=OF.powerups.give(am,b4,{q=1},
network_global_index_from_local(0),true)
OF.util.report(ok,why)
if ok==true and am==network_global_index_from_local(0)then
OF.notify.show("You blew yourself up","bad")
if OF.util.asks(OF.lobbytalk,"feed_self")then
OF.lobbytalk.feed_self(am)
end
return true
end
if ok==true and OF.util.asks(OF.cheats,"mark_a_hit")then
OF.cheats.mark_a_hit()
end
if ok==true then shooter.paid(am,dL,dM)end
return ok==true
end
function shooter.round_kills()
local hE=OF.gamemodes.current()
return hE~=nil and hE.roundKills==true
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
shooter.PACKET_SHOT="shkill"
shooter.PACKET_DOWN="shdown"
function shooter.hear_kill(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
if not shooter.round_kills()then return false end
if not OF.util.can_play(0)then return false end
if OF.gamemodes.is_out(0)then return false end
local m=gMarioStates[0]
if m==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
if OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(0)then return false end
if(m.invincTimer or 0)>0 and not cA(data)then return false end
local bU=OF.util.local_from_global(data.k)
if bU==nil or bU==0 then return false end
local eN=shooter.diedAt
if type(data.t)=="number"and eN~=nil and eN.r==OF.packet_round()
and data.t<eN.t then
return false
end
local jd=OF.gamemodes.current()
if jd.noFriendlyFire==true and OF.teams.in_play()and OF.teams.same(0,bU)then
return false
end
if not OF.util.asks(OF.powerups,"apply")then return false end
OF.powerups.apply(b4,{q=1})
if not shooter.death_action(m)then return false end
if OF.util.asks(OF.gamemodes,"mark_down")then OF.gamemodes.mark_down()end
if data.k~=0 then
local kn=gNetworkPlayers[bU]
local card,dN=shooter.death_card(data.c,kn~=nil and kn.name or nil)
OF.notify.show(OF.lang.fill(card,dN),"bad")
end
OF.util.send_to_player(bU,OF.packet_stamp({ofp=shooter.PACKET_DOWN,
k=data.k,v=data.v,m=data.m,c=data.c}))
return true
end
function shooter.hear_down(data)
local me=gNetworkPlayers[0]
if me==nil or data.k~=me.globalIndex then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local fS=aW(data.v)
ae=fS~=nil and OF.teams.in_play()and OF.teams.same(0,fS.localIndex)
if OF.util.asks(OF.cheats,"mark_a_hit")then OF.cheats.mark_a_hit()end
if OF.util.asks(OF.arms,"confirmed")then OF.arms.confirmed(data)end
shooter.paid(data.v,data.m==1,data.c)
if data.m~=1 and data.c~="grenade"then
shooter.note_the_range(data.v)
else
shooter.note_the_range(nil)
end
shooter.credit_a_kill()
return true
end
OF.packet_kind(shooter.PACKET_SHOT,{round=true,
fields={k="gi",v="gi",m="int?",c="str?",t="int?"}},shooter.hear_kill)
OF.packet_kind(shooter.PACKET_DOWN,{round=true,
fields={k="gi",v="gi",m="int?",c="str?"}},shooter.hear_down)
function shooter.paid(aS,fh,fi)
do
cw=cw+1
OF.gamemodes.cue("good")
local how=fh==true and(fi or"fists")or fi
or(OF.gamemodes.current()~=nil and OF.gamemodes.current().killCause)or"rifle"
local card,fT=shooter.death_card(how,gNetworkPlayers[0].name)
OF.notify.send_to(aS,card,"bad",nil,fT)
local bK=OF.util.local_from_global(aS)
local ek=bK~=nil and gNetworkPlayers[bK]~=nil
and gNetworkPlayers[bK].name or"?"
OF.notify.show(OF.lang.fill("You got @",ek),"good")
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("medal","+1",nil,{tone="good"})end
if OF.util.asks(OF.replay,"tell_victim")then
OF.replay.tell_victim(aS)
end
local dr=OF.gamemodes.current()
if(dr==nil or dr.noKillFeed~=true)
and OF.util.asks(OF.lobbytalk,"feed_globals")then
OF.lobbytalk.feed_globals(network_global_index_from_local(0),aS,nil,how)
end
shooter.medal(aS,fh==true)
end
return true
end
local c2={lastAt=-9999,window=3*30}
function shooter.medal(fU,ha)
if not OF.gamemodes.option_is("medals","on")then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local now=O()
local won={}
local say=OF.util.asks(OF.hud,"banner")and OF.hud.banner or function()end
if ha then
table.insert(won,"humiliation")
say("medal",OF.lang.t("HUMILIATION"),nil,{tone="good"})
end
if now-c2.lastAt<=c2.window then
table.insert(won,"excellent")
say("medal",OF.lang.t("EXCELLENT"),nil,{tone="good"})
end
c2.lastAt=now
if#won==0 then return nil end
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND)
return table.concat(won," ")
end
function P.on()
if not OF.gamemodes.option_is("quad","on")then return false end
local pick=OF.util.asks(OF.arms,"loadout")and OF.arms.loadout()or nil
return pick==nil or pick=="rifle"
end
function P.read(text)
if type(text)~="string"then return nil end
local x,y,z,up,fV,serial=text:match(
"^(%-?%d+),(%-?%d+),(%-?%d+) (%d) (%-?%d+) (%d+)$")
if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),
up=up=="1",holder=tonumber(fV),
serial=tonumber(serial)}
end
local function bg(h)
OF.util.publish(P.key,string.format("%.0f,%.0f,%.0f %.0f %.0f %.0f",
h.x,h.y,h.z,h.up and 1 or 0,h.holder,h.serial))
end
function P.mine()
if not P.on()then return false end
local line=P.read(gGlobalSyncTable[P.key])
local me=gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex
if line==nil or me==nil or line.holder~=me then return false end
return O()<P.mineUntil
end
local function cm()
local here=OF.gamemodes.here_place(0)
if here==nil then return nil end
local list=OF.gamemodes.surveyed_list(here,"points",
not OF.gamemodes.host_outside_room()and 16 or nil)
if list==nil or list[1]==nil then return nil end
local fW,fX,fY=0,0,0
for _,p in ipairs(list)do fW,fX,fY=fW+p.x,fX+p.y,fY+p.z end
fW,fX,fY=fW/#list,fX/#list,fY/#list
local best,dO=list[1],nil
for _,p in ipairs(list)do
local d=(p.x-fW)^2+(p.y-fX)^2+(p.z-fY)^2
if dO==nil or d<dO then best,dO=p,d end
end
return best
end
function P.host(now)
if not P.on()then return end
local h=P.h
local c3=P.read(gGlobalSyncTable[P.key])
if h==nil and c3~=nil then
h=c3
h.takenAt,h.untilAt=now,now+P.lasts
h.upAt=now+P.firstMid
P.h=h
end
if h==nil then
local dP=cm()
if dP==nil then return end
h={x=dP.x,y=dP.y,z=dP.z,up=false,holder=-1,
serial=0,
upAt=now+P.firstMid+30*math.random(-15,15)}
P.h=h
bg(h)
return
end
if h.holder~=-1 then
local dQ=aW(h.holder)
local o=dQ and gMarioStates[dQ.localIndex]
local hZ=dQ==nil or o==nil
or not OF.gamemodes.in_contention(dQ.localIndex)
or shooter.dying(o)or now>=(h.untilAt or 0)
if hZ then
h.holder=-1
h.upAt=(h.takenAt or now)+P.respawn
bg(h)
end
return
end
if not h.up then
if now>=(h.upAt or 0)then
h.up=true
bg(h)
end
return
end
local best,fj=nil,P.reach*P.reach
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
local o=gMarioStates[entry.localIndex]
if o~=nil and o.pos~=nil and OF.util.can_play(entry.localIndex)
and not shooter.dying(o)and entry.np~=nil then
local d=(o.pos.x-h.x)^2+(o.pos.y-h.y)^2
+(o.pos.z-h.z)^2
if d<=fj then best,fj=entry,d end
end
end
if best==nil then return end
h.up,h.holder,h.serial=false,best.np.globalIndex,h.serial+1
h.takenAt,h.untilAt=now,now+P.lasts
bg(h)
end
shooter.SPAWN_KEY=ai
mode.leadPin={
keys={ai,P.key},
run=function()
mode.pin()
if not P.on()then return end
local dR=cm()
if dR==nil then return end
bg({x=dR.x,y=dR.y,z=dR.z,up=false,holder=-1,
serial=0})
end,
}
function P.hear()
if not P.on()then
P.drop_mark()
return nil
end
local line=P.read(gGlobalSyncTable[P.key])
if line==nil then
P.drop_mark()
return nil
end
local dS=nil
local me=gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex
if P.heardSerial~=nil and line.serial~=P.heardSerial
and line.holder~=-1 then
local h_=aW(line.holder)
local _=h_
if line.holder==me then
P.mineUntil=O()+P.lasts
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("QUAD"),OF.lang.t("Ten seconds"),{side="us"})
end
dS="mine"
else
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("QUAD TAKEN"),nil,{side="them"})
end
dS="taken"
end
elseif P.heardUp==false and line.up then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("QUAD"),OF.lang.t("On the map"))
end
dS="up"
end
P.heardSerial,P.heardUp=line.serial,line.up
if line.up then
local cK=P.mark
if not shooter.still_ours(cK,nil,P.model())then
cK=OF.slots.spawn_non_sync(id_bhvStaticObject,P.model(),
line.x,line.y+60,line.z,nil,true)
shooter.mark_ours(cK,P.model())
P.mark=cK
end
if cK~=nil then
local now=O()
if OF.util.asks(OF.gravplanet,"stand_on")then
OF.gravplanet.stand_on(cK,line.x,line.y,line.z,60+12*math.sin(now/10),
(now*0x300)&0xFFFF)
else
cK.oFaceAngleYaw=(now*0x300)&0xFFFF
cK.oPosY=line.y+60+12*math.sin(now/10)
end
end
else
P.drop_mark()
end
return dS
end
function P.drop_mark()
if P.mark~=nil and shooter.still_ours(P.mark,nil,P.model())then
OF.util.optional("obj_mark_for_deletion",nil,P.mark)
end
P.mark=nil
end
function P.forget()
P.drop_mark()
P.h,P.heardSerial,P.heardUp=nil,nil,nil
P.mineUntil=-9999
end
function mode.scenery()
return P.hear()
end
function shooter.kill_seq()
return cw
end
local function cn(x,y,z,dT)
local reach=type(dT)=="table"and tonumber(dT.reach)or aT
local list=shooter.blast_reaches(x,y,z,reach)
local only=type(dT)=="table"and dT.only or nil
if type(only)~="function"then return list,reach end
local kept={}
for _,entry in ipairs(list)do
if only(entry)==true then kept[#kept+1]=entry end
end
return kept,reach
end
function shooter.set_off(x,y,z,bV,fZ)
local b2=bV
if type(b2)~="number"or b2<0 then
b2=network_global_index_from_local(0)
end
local c4=0
if OF.util.asks(OF.arms,"live")and OF.arms.live()and OF.util.asks(OF.arms,"blast")then
local list,reach=cn(x,y,z,fZ)
return OF.arms.blast(x,y,z,list,reach)
end
for _,entry in ipairs((cn(x,y,z,fZ)))do
local h0=OF.teams.in_play()
and OF.teams.same(0,entry.localIndex)
local el=entry.np~=nil and entry.np.globalIndex==b2
local h1,how=shooter.put_down(entry.np.globalIndex,false,"grenade")
if(h1 or how=="sent")and not h0 and not el then
c4=c4+1
end
end
return c4
end
function shooter.throw_aim(m,reach)
if m==nil or m.pos==nil then return nil end
if not OF.util.asks(OF.util,"view_axis")then return nil end
local f_,hb,hc,dx,dy,dz=OF.util.view_axis()
if f_==nil then return nil end
reach=(type(reach)=="number"and reach>0)and reach or a_
local je,jf,jg=m.pos.x,m.pos.y+60,m.pos.z
local own=(m.pos.x-f_)*dx+(m.pos.y-hb)*dy+(m.pos.z-hc)*dz
if own<0 then own=0 end
local eo=own+reach
local tx,ty,tz=f_+dx*eo,hb+dy*eo,hc+dz*eo
local body=nil
if OF.util.asks(OF.cheats,"rifle_target")then
local hit,along=OF.cheats.rifle_target(f_,hb,hc,dx,dy,dz)
if hit~=nil and type(along)=="number"and along<=eo then
local them=gMarioStates[hit.localIndex]
if them~=nil and them.pos~=nil then
if OF.util.asks(OF.cheats,"body_drawn_at")then
tx,ty,tz=OF.cheats.body_drawn_at(them)
else
tx,ty,tz=them.pos.x,them.pos.y,them.pos.z
end
body=hit
end
end
end
if body==nil then
local sx,sy,sz=f_+dx*own,hb+dy*own,hc+dz*own
local eO=eo-own
local wall=eJ(
sx,sy,sz,dx*eO,dy*eO,dz*eO)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
tx,ty,tz=wall.hitPos.x,wall.hitPos.y,wall.hitPos.z
end
end
local h2,h3,h4=tx-je,ty-jf,tz-jg
local d=math.sqrt(h2*h2+h3*h3+h4*h4)
if d>reach then
local k=reach/d
tx,ty,tz=je+h2*k,jf+h3*k,jg+h4*k
end
return tx,ty,tz,body
end
function shooter.throw_velocity(ke,kf,kg,kh,ki,kj)
local hd,he=kh-ke,kj-kg
local flat=math.sqrt(hd*hd+he*he)
local rise=ki-kf
local g=a4
local n=math.max(b9,math.ceil(flat/bu))
if rise>0 then
n=math.max(n,math.ceil(math.sqrt(2*rise/g)))
end
local vy=(rise+g*n*(n+1)/2)/n
if vy>bb then vy=bb end
local yaw=OF.util.optional("atan2s",nil,he,hd)
if type(yaw)~="number"then
yaw=math.floor(math.atan(hd,he)*0x8000/math.pi)
end
return yaw,flat/n,vy,n
end
local function ep(h5)return h5[aD]end
function shooter.lobbed(f0)
if f0==nil then return nil end
local ok,mark=pcall(ep,f0)
if not ok or type(mark)~="number"then return nil end
if mark<bk or mark>=bk+cj then return nil end
return mark
end
function shooter.nade_booms(eP)
if eP==nil or eP.oAction~=(BOBOMB_ACT_EXPLODE or 3)then return false end
local mark=shooter.lobbed(eP)
return mark==nil or shooter.landers[mark]==nil
end
function shooter.nade_leaves_the_hand(bh)
if bh==nil then return false end
if shooter.lobbed(bh)==nil then return false end
if OF.util.asks(OF.replay,"track")then OF.replay.track(bh,nil,false,shooter.nade_booms)end
local hand=tonumber(bh.oHomeY)
if hand==nil or bh.oPosY==nil then return false end
local floor=OF.util.optional("find_floor_height",nil,bh.oHomeX or 0,hand+200,
bh.oHomeZ or 0)
if type(floor)~="number"then return false end
bh.oPosY=hand+(bh.oPosY-floor)
if bh.oAction~=aB then bh.oAction=aB end
return true
end
shooter.landers=shooter.landers or{}
shooter.NADE_GRAVITY=4
function shooter.nade_round_planet(cB)
if cB==nil or cB.oAction~=aB or shooter.lobbed(cB)==nil then return false end
if not OF.util.on_planet()or not OF.util.asks(OF.gravplanet,"fly_step")then return false end
if not OF.gravplanet.fly_step(cB,shooter.NADE_GRAVITY,nil,0)then
cB.oAction=BOBOMB_ACT_EXPLODE or 3
cB.oTimer=0
end
return true
end
function shooter.nade_in_flight(dU)
if dU==nil then return false end
shooter.nade_round_planet(dU)
if next(shooter.landers)==nil then return false end
local mark=shooter.lobbed(dU)
local eq=mark~=nil and shooter.landers[mark]or nil
if eq==nil then return false end
return eq(dU,mark)==true
end
if id_bhvBobomb~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvBobomb,OBJ_LIST_DESTRUCTIVE or 2,false,
shooter.nade_leaves_the_hand,shooter.nade_in_flight)
end
shooter.FP_HAND={ahead=48,right=22,down=20}
function shooter.fp_hand(m)
if m==nil or m.playerIndex~=0 then return nil end
if OF.util.optional("get_first_person_enabled",false)~=true then return nil end
if not OF.util.asks(OF.util,"view_axis")then return nil end
local jh,kk,kl,dx,dy,dz=OF.util.view_axis()
if jh==nil then return nil end
local rx,rz=-dz,dx
local rn=math.sqrt(rx*rx+rz*rz)
if rn<0.001 then rx,rz=0,0 else rx,rz=rx/rn,rz/rn end
local H=shooter.FP_HAND
return jh+dx*H.ahead+rx*H.right,kk+dy*H.ahead-H.down,kl+dz*H.ahead+rz*H.right
end
function shooter.throw_from(m,cW,share)
local dt=OF.util.asks(OF.warheads,"lethal_now")and OF.warheads.lethal_now()or nil
if dt~=nil and m~=nil and m.playerIndex==0 and OF.util.asks(OF.warheads,"throw")then
ad=O()+ba
local ok=OF.warheads.throw(m,dt,cW,share)
if ok then shooter.kit_spent("grenade")end
return nil,ok
end
if OF.util.asks(OF.throws,"start")and m~=nil and m.playerIndex==0 then
local long=cW or(share or 1)>=(OF.throws.LOB_BELOW or 0.5)
ad=O()+ba
local c5=OF.gamemodes.current()
local ok=OF.throws.start(m,long and"nade_far"or"nade_lob","frag",function(at)
if OF.gamemodes.current()~=c5 then return false end
local function spawn(bhv,model,x,y,z,fn)
return OF.slots.spawn_sync(bhv,model,x,y,z,fn)
end
local from=(type(at)=="table"and at.x~=nil)and at or nil
local f1=shooter.lob(m,cW,share,{spawn=spawn,from=from})
if f1==nil then return false end
shooter.kit_spent("grenade")
table.insert(ah,f1)
return true
end)
return nil,ok
end
if OF.util.asks(OF.throws,"face_view")then OF.throws.face_view(m)end
local ji,km,ko=shooter.fp_hand(m)
local f2=shooter.lob(m,cW,share,ji~=nil and{from={x=ji,y=km,z=ko}}or nil)
if f2==nil then return nil end
ad=O()+ba
return f2
end
function shooter.throw_line(m,hf,share,from)
if m==nil or m.pos==nil then return nil end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local k=OF.util.clamp(tonumber(share)or 1,0,1)
local speed=aC+(bu-aC)*k
local f3=aL+(ci-aL)*k
local h6,h7,h8=m.pos.x,m.pos.y+60,m.pos.z
if type(from)=="table"and tonumber(from.x)~=nil then
h6,h7,h8=from.x,from.y,from.z
end
local h9,jj,jk=nil,nil,nil
if hf==true then h9,jj,jk=shooter.throw_aim(m,a_)end
if h9~=nil then
yaw,speed,f3=shooter.throw_velocity(h6,h7,h8,h9,jj,jk)
end
return h6,h7,h8,yaw,speed,f3
end
shooter.THROW_GRAVITY,shooter.THROW_VY_MAX=a4,bb
function shooter.lob(m,hg,share,aX)
if m==nil or m.pos==nil then return nil end
aX=type(aX)=="table"and aX or{}
local model=type(aX.model)=="number"and aX.model or E_MODEL_BLACK_BOBOMB
local stamp=shooter.lobbed({[aD]=aX.mark})or bk
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local k=OF.util.clamp(tonumber(share)or 1,0,1)
local speed=aC+(bu-aC)*k
local f4=aL+(ci-aL)*k
local hh,oy,oz=m.pos.x,m.pos.y+60,m.pos.z
if type(aX.from)=="table"and tonumber(aX.from.x)~=nil then
hh,oy,oz=aX.from.x,aX.from.y,aX.from.z
end
local ia,jl,jm=nil,nil,nil
if hg==true then ia,jl,jm=shooter.throw_aim(m,a_)end
if ia~=nil then
yaw,speed,f4=shooter.throw_velocity(hh,oy,oz,ia,jl,jm)
end
local cT=network_global_index_from_local(m.playerIndex or 0)
local function dV(o)
o.oBehParams=0x100
o.oBehParams2ndByte=cT or-1
o.oAction=aB
o.oMoveAngleYaw=yaw
o.oForwardVel=speed
o.oVelY=f4
o[aD]=stamp
end
local ca
if type(aX.spawn)=="function"then
ca=aX.spawn(id_bhvBobomb,model,hh,oy,oz,dV)
else
ca=OF.slots.spawn_sync(id_bhvBobomb,model,hh,oy,oz,dV)
end
if ca==nil then return nil end
dV(ca)
shooter.mark_ours(ca,model)
if m.playerIndex==0 then shooter.fp_launched(ca)end
return ca
end
shooter.FP_LAUNCH={from=0.12,frames=12}
local aH={}
function shooter.fp_launched(o)
if o==nil or not(OF.util.asks(OF.throws,"own_first_person")
and OF.throws.own_first_person(gMarioStates[0]))then return false end
aH[#aH+1]={o=o,t=0}
shooter.fp_launch_step()
return true
end
function shooter.fp_launch_step()
local L=shooter.FP_LAUNCH
for i=#aH,1,-1 do
local e=aH[i]
local fk=OF.util.alive(e.o)and e.o.activeFlags~=0 and e.o.header.gfx or nil
if fk==nil then
table.remove(aH,i)
else
if e.base==nil then
e.base=(fk.scale~=nil and fk.scale.x>0)and fk.scale.x or 1
end
local u=math.min(1,e.t/L.frames)
local k=e.base*(L.from+(1-L.from)*u*u*(3-2*u))
OF.util.optional("obj_scale",nil,e.o,k)
e.t=e.t+1
if u>=1 then table.remove(aH,i)end
end
end
return#aH
end
OF.gamemodes.hook(nil,HOOK_UPDATE,function()if#aH>0 then shooter.fp_launch_step()end end)
local function co(m)
return m~=nil and m.controller~=nil
and OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG)
end
function shooter.work_the_fuse(m)
if m==nil or m.playerIndex~=0 then return false end
local pad=m.controller
local held=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,bz)
local fl=held and not bH
bH=held
if shooter.gun_in_reach()~=nil then
ag=nil
return false
end
if not shooter.kit_here()then
ag=nil
return false
end
if not aR()then
ag=nil
return false
end
if pad==nil then return false end
if ag==nil then
if fl and OF.util.asks(OF.warheads,"y_press")and OF.warheads.y_press(m)then
return true,0
end
if fl and shooter.may_throw()then
ag=O()
end
return false
end
if held then return false end
if shooter.actions_held(m)then
ag=nil
return false
end
local share=shooter.charge_share()
ag=nil
m.invincTimer=0
shooter.end_round_protection()
local eQ=shooter.throw_from(m,co(m),share)
if eQ~=nil then shooter.kit_spent("grenade")end
if eQ~=nil then table.insert(ah,eQ)end
return true,0
end
function shooter.flash_live()
return shooter.kit_here()and ak()and shooter.kit_allows("flash")
and OF.gamemodes.state()==OF.gamemodes.ACTIVE and OF.util.can_play(0)
end
function shooter.throw_flash(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
local f5=OF.gamemodes.current()
if f5~=nil and type(f5.b_claimed)=="function"and f5.b_claimed()then
aa,bd=nil,true
return false
end
local held=OF.util.has_flag(m.controller.buttonDown or 0,bF)
or(OF.util.asks(OF.arms,"pad_held")and OF.arms.pad_held(bF))
if held and OF.util.asks(OF.arms,"fire_held")and OF.arms.fire_held()
and not(OF.util.asks(OF.arms,"pad_held")and OF.arms.pad_held(bF))then
held=false
end
local edge=held and not bd
bd=held
if not shooter.kit_here()or not ak()or not shooter.kit_allows("flash")
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not OF.util.can_play(0)
or shooter.actions_held(m)
or not OF.util.asks(OF.gadgets,"throw_nut")then
aa=nil
return false
end
if aa==nil then
if edge then aa=O()end
return false
end
if held then return false end
if O()-aa<((OF.shootmove~=nil and OF.shootmove.KNIFE_TAP)or 0)then
aa=nil
if OF.util.asks(OF.shootmove,"knife_tap")then OF.shootmove.knife_tap(m)end
return false
end
local share=shooter.nut_share()
aa=nil
local c6=OF.util.asks(OF.warheads,"tactical_now")and OF.warheads.tactical_now()or nil
if c6~=nil and OF.util.asks(OF.warheads,"throw")then
local ok=OF.warheads.throw(m,c6,co(m),share)
if ok then
m.invincTimer=0
shooter.kit_spent("flash")
end
return ok
end
shooter.hand_the_nut()
local fm=co(m)
if OF.util.asks(OF.throws,"face_view")then OF.throws.face_view(m)end
local reach=fm and bl or shooter.nut_reach(share)
local ok=OF.gadgets.throw_nut(m,reach,fm)==true
if ok then
m.invincTimer=0
shooter.end_round_protection()
shooter.kit_spent("flash")
end
return ok
end
function shooter.holds_the_nut(dm)
if not shooter.kit_here()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not ak()then return false end
local jn=OF.util.local_from_global(dm)
return jn~=nil and OF.util.can_play(jn)
end
function shooter.hand_the_nut()
if type(OF.gadgets)~="table"or type(OF.gadgets.hand_out)~="function"then
return false
end
return OF.gadgets.hand_out("nut",shooter.holds_the_nut)
end
shooter.hand_the_nut()
function shooter.watch_the_air()
local c7=0
for at=#ah,1,-1 do
local cb=ah[at]
local f6=not shooter.still_ours(cb,id_bhvBobomb,
E_MODEL_BLACK_BOBOMB)
if f6 or cb.oAction~=aB then
if not f6 and cb.oPosX~=nil then
c7=c7+shooter.set_off(cb.oPosX,cb.oPosY,
cb.oPosZ,cb.oBehParams2ndByte)
end
table.remove(ah,at)
end
end
return c7
end
local cp=aT+200
shooter.DEAF_RADIUS=900
local er=setmetatable({},{__mode="k"})
function shooter.deafen_near(m,o)
if m==nil or m.pos==nil or o==nil or er[o]then return false end
if type(BOBOMB_ACT_EXPLODE)~="number"or o.oAction~=BOBOMB_ACT_EXPLODE then return false end
if shooter.lobbed(o)==nil then return false end
er[o]=true
local dx,dy,dz=(o.oPosX or 0)-m.pos.x,(o.oPosY or 0)-m.pos.y,(o.oPosZ or 0)-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d>=shooter.DEAF_RADIUS or not OF.util.asks(OF.gadgets,"ring_ears")then return false end
return OF.gadgets.ring_ears(1-d/shooter.DEAF_RADIUS)
end
function shooter.hear_the_grenades(m)
local near=false
local me=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or nil
if m~=nil and m.pos~=nil and OF.util.can_play(0)then
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBobomb)
while o~=nil do
shooter.deafen_near(m,o)
local by=o.oBehParams2ndByte
if o.oAction==aB and by~=nil and by>=0 and by~=me then
local from=OF.util.local_from_global(by)
local ib=from~=nil and OF.teams.in_play()and OF.teams.same(0,from)
local dx,dy,dz=(o.oPosX or 0)-m.pos.x,(o.oPosY or 0)-m.pos.y,
(o.oPosZ or 0)-m.pos.z
if not ib and dx*dx+dy*dy+dz*dz<=cp*cp then
near=true
end
end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
end
local es=near and not cJ.near
if es then OF.gamemodes.cue("hazard")end
cJ.near=near
return es
end
function shooter.track_flying(eR)
if eR==nil then return false end
for _,held in ipairs(ah)do
if held==eR then return true end
end
table.insert(ah,eR)
return true
end
function shooter.sprinting()
return aj or shooter.free_sprinting()
end
local aq=nil
function shooter.free_sprint(m)
local now=aw()or 0
local dW=m~=nil and m.playerIndex==0 and m.controller~=nil
and not OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG or 0x0020)
and OF.util.asks(OF.moves,"solo_sprinting")and OF.moves.solo_sprinting(now)
and OF.util.asks(OF.arms,"free_gun")and OF.arms.free_gun()~=nil
if dW and aq==nil and OF.util.asks(OF.arms,"stop_reload")then OF.arms.stop_reload()end
aq=dW and now or nil
return dW==true
end
function shooter.free_sprinting()
if aq==nil then return false end
local now=OF.util.optional("get_global_timer",0)or 0
if now-aq>1 or now<aq then aq=nil return false end
return true
end
shooter.SPRINT_TOP=dH
shooter.SPRINT_BUTTON=X_BUTTON or 0x0040
shooter.SPRINT_FROM=16
shooter.SPRINT_CLASS={
pistol={secs=6,out=6},mpistol={secs=6,out=7},smg={secs=6,out=8},
blaster={secs=5,out=8},ar={secs=4.5,out=9},shotgun={secs=4.5,out=9},
rifle={secs=4,out=13},sniper={secs=4,out=13},lmg={secs=3.5,out=10},
hmg={secs=3,out=12},launcher={secs=3.5,out=12},
revolver={secs=5.5,out=7},dbarrel={secs=4.5,out=9},autoshot={secs=4,out=10},
burst={secs=4.5,out=9},dmr={secs=4,out=11},drumsmg={secs=5.5,out=8},
starshot={secs=6,out=7},warp={secs=6,out=7},paint={secs=6,out=7},gale={secs=3.5,out=12},arc={secs=4.5,out=10},
pike={secs=4.5,out=10},quarrel={secs=4.5,out=10},mortar={secs=4,out=11},
jacks={secs=6,out=7},rime={secs=3.5,out=12},
}
shooter.SPRINT_DEFAULT={secs=4,out=9}
local bi={secs=4,out=9}
function shooter.sprint_spec(shape)
local spec=shooter.SPRINT_CLASS[shape or""]or shooter.SPRINT_DEFAULT
local k=OF.util.asks(OF.arms,"kit_scale")and OF.arms.kit_scale("sprint_scale",shape)or 1
if k==1 then return spec end
bi.secs,bi.out=spec.secs*k,spec.out
return bi
end
function shooter.x_is_sprint()
return aM.on
end
function shooter.work_the_sprint(m)
if m==nil or m.playerIndex~=0 then return false end
local shape=OF.gamemodes.is_running()and shooter.weapon_of(0)or nil
local pad=m.controller
if not bS()or shape==nil or pad==nil or not OF.util.asks(OF.moves,"sprint_step")
or shooter.actions_held(m)or(OF.util.asks(OF.arms,"gun_moves")and not OF.arms.gun_moves())then
if(aj or aM.was)and OF.util.asks(OF.moves,"sprint_cod_reset")then OF.moves.sprint_cod_reset()end
aj,aM.on,aM.was=false,false,false
return false
end
local x=OF.util.has_flag(pad.buttonDown or 0,shooter.SPRINT_BUTTON)
or(OF.util.asks(OF.arms,"pad_held")and OF.arms.pad_held(shooter.SPRINT_BUTTON))
local cL=OF.util.has_flag(pad.buttonDown or 0,L_TRIG)
aM.on=x and not cL
if aM.on and OF.util.asks(OF.arms,"view_yaw")then
local yaw=OF.arms.view_yaw()
if yaw~=nil then
local off=((math.floor(yaw-(m.faceAngle.y or 0))+0x8000)&0xFFFF)-0x8000
if math.abs(off)>(OF.arms.SIDE_FROM or 0x2AAA)then aM.on=false end
end
end
aM.was=x
local was=aj
aj=OF.moves.sprint_step(m,aM.on and not cL,{cod=shooter.sprint_spec(shape)})==true
if aj and not was and OF.util.asks(OF.arms,"state")then
if OF.util.asks(OF.arms,"stop_reload")then OF.arms.stop_reload()else OF.arms.state.reloadAt=nil end
end
return aj
end
function shooter.sprint_blocks()
if aj then return true end
return OF.util.asks(OF.moves,"sprint_out_left")and OF.moves.sprint_out_left()>0
end
function shooter.set_stands_down(fn)
al=fn
end
function shooter.actions_held(m)
m=m or gMarioStates[0]
if m~=nil and shooter.dying(m)then return true,"dying"end
if OF.util.asks(OF.hordepin,"holds")and OF.hordepin.holds(m)then return true,"pinned"end
local modes=OF.gamemodes
if modes==nil or type(modes.state)~="function"then return false end
local kp=modes.state()
if kp==modes.COUNTDOWN then return true,"countdown"end
if OF.util.asks(modes,"ending_shown")and modes.ending_shown()then return true,"end card"end
return false
end
function shooter.rifle_stands_down()
if shooter.actions_held(gMarioStates[0])then return true end
local K=OF.shootmove
if K~=nil and K.knifing~=nil and(K.knifing()or K.stows(gMarioStates[0]))then return true end
if not shooter.kit_here()then
if al~=nil and al()then return true end
return OF.gamemodes.is_running()and shooter.sprint_blocks()
end
if al~=nil and al()then return true end
return shooter.sprint_blocks()
end
function shooter.credit_a_kill()
if OF.gamemodes.current()~=mode then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if ae then return false end
OF.util.publish_row(0,"ofScore",bI(0)+1)
shooter.keep_the_longest()
return true
end
shooter.SHAPES={
rifle={thick=0.09,long=0.60,ahead=55,down=14},
pistol={thick=0.08,long=0.28,ahead=40,down=12},
mpistol={thick=0.085,long=0.33,ahead=42,down=12},
smg={thick=0.095,long=0.42,ahead=46,down=14},
ar={thick=0.09,long=0.56,ahead=52,down=14},
lmg={thick=0.13,long=0.62,ahead=52,down=20},
hmg={thick=0.17,long=0.68,ahead=50,down=26},
shotgun={thick=0.115,long=0.56,ahead=50,down=16},
sniper={thick=0.08,long=0.72,ahead=58,down=14},
launcher={thick=0.24,long=0.66,ahead=45,down=36},
blaster={thick=0.13,long=0.40,ahead=44,down=18},
revolver={thick=0.08,long=0.30,ahead=40,down=12},
dbarrel={thick=0.11,long=0.56,ahead=50,down=16},
autoshot={thick=0.12,long=0.55,ahead=50,down=16},
burst={thick=0.09,long=0.56,ahead=52,down=14},
dmr={thick=0.085,long=0.66,ahead=56,down=14},
drumsmg={thick=0.11,long=0.42,ahead=46,down=16},
starshot={thick=0.1,long=0.30,ahead=40,down=12},
warp={thick=0.1,long=0.30,ahead=40,down=12},
paint={thick=0.11,long=0.40,ahead=44,down=14},
gale={thick=0.16,long=0.60,ahead=50,down=22},
arc={thick=0.11,long=0.56,ahead=52,down=16},
pike={thick=0.08,long=0.62,ahead=54,down=14},
quarrel={thick=0.12,long=0.50,ahead=50,down=14},
mortar={thick=0.15,long=0.42,ahead=46,down=16},
jacks={thick=0.09,long=0.30,ahead=40,down=12},
rime={thick=0.14,long=0.56,ahead=50,down=20},
}
shooter.MODEL_SCALE=0.25
shooter.MODELS={
pistol={geo="of_wpn_pistol_geo",muzzleY=6.2,muzzleZ=23.2,rear=-15},
mpistol={geo="of_wpn_mpistol_geo",muzzleY=6.8,muzzleZ=33,rear=-15.6},
smg={geo="of_wpn_smg_geo",muzzleY=7.5,muzzleZ=48.5,rear=-43},
ar={geo="of_wpn_ar_geo",muzzleY=6.5,muzzleZ=83,rear=-54},
lmg={geo="of_wpn_lmg_geo",muzzleY=8,muzzleZ=100,rear=-50},
hmg={geo="of_wpn_hmg_geo",muzzleY=10,muzzleZ=109,rear=-38},
shotgun={geo="of_wpn_shotgun_geo",muzzleY=6.6,muzzleZ=83,rear=-60},
sniper={geo="of_wpn_sniper_geo",muzzleY=6,muzzleZ=123,rear=-64},
launcher={geo="of_wpn_launcher_geo",muzzleY=14,muzzleZ=81,rear=-84},
blaster={geo="of_wpn_blaster_geo",muzzleY=7.5,muzzleZ=43,rear=-21},
revolver={geo="of_wpn_revolver_geo",muzzleY=6.8,muzzleZ=27,rear=-15.5},
dbarrel={geo="of_wpn_dbarrel_geo",muzzleY=5,muzzleZ=81,rear=-60},
autoshot={geo="of_wpn_autoshot_geo",muzzleY=6.5,muzzleZ=81,rear=-54},
burst={geo="of_wpn_burst_geo",muzzleY=6.5,muzzleZ=82,rear=-54},
dmr={geo="of_wpn_dmr_geo",muzzleY=6,muzzleZ=113,rear=-64},
drumsmg={geo="of_wpn_drumsmg_geo",muzzleY=7.5,muzzleZ=49,rear=-44},
starshot={geo="of_wpn_starshot_geo",muzzleY=6.8,muzzleZ=24,rear=-15.5},
warp={geo="of_wpn_warp_geo",muzzleY=7,muzzleZ=16.4,rear=-14.5},
paint={geo="of_wpn_paint_geo",muzzleY=7,muzzleZ=28,rear=-31},
gale={geo="of_wpn_gale_geo",muzzleY=8,muzzleZ=87,rear=-50},
arc={geo="of_wpn_arc_geo",muzzleY=6.5,muzzleZ=83,rear=-54},
pike={geo="of_wpn_pike_geo",muzzleY=6,muzzleZ=111,rear=-63},
quarrel={geo="of_wpn_quarrel_geo",muzzleY=6.5,muzzleZ=83,rear=-54},
mortar={geo="of_wpn_mortar_geo",muzzleY=7,muzzleZ=65,rear=-60},
rime={geo="of_wpn_rime_geo",muzzleY=8,muzzleZ=100,rear=-52},
}
shooter.MODEL_OF={rifle="sniper",jacks="mpistol"}
shooter.MODEL_HOLD={k=1,ahead=2,down=3,side=0}
shooter.HOLDS={
pistol={k=1,ahead=6,down=2,side=0},
mpistol={k=0.9,ahead=5,down=2,side=0},
blaster={k=0.85,ahead=4,down=2,side=0},
smg={k=0.75,ahead=2,down=2,side=0},
ar={k=0.62,ahead=0,down=2,side=0},
shotgun={k=0.6,ahead=0,down=2,side=0},
lmg={k=0.6,ahead=0,down=3,side=0},
hmg={k=0.6,ahead=0,down=4,side=0},
sniper={k=0.55,ahead=0,down=2,side=0},
launcher={k=0.6,ahead=-6,down=-10,side=14},
revolver={k=1,ahead=6,down=2,side=0},
starshot={k=1,ahead=6,down=2,side=0},
warp={k=1,ahead=6,down=2,side=0},
paint={k=0.8,ahead=4,down=2,side=0},
drumsmg={k=0.75,ahead=2,down=2,side=0},
burst={k=0.62,ahead=0,down=2,side=0},
autoshot={k=0.62,ahead=0,down=2,side=0},
arc={k=0.62,ahead=0,down=2,side=0},
dbarrel={k=0.6,ahead=0,down=2,side=0},
gale={k=0.6,ahead=0,down=3,side=0},
dmr={k=0.55,ahead=0,down=2,side=0},
pike={k=0.55,ahead=0,down=2,side=0},
quarrel={k=0.62,ahead=0,down=2,side=0},
mortar={k=0.6,ahead=0,down=2,side=0},
rime={k=0.6,ahead=0,down=3,side=0},
}
function shooter.hold_of(shape)
local key=shooter.MODEL_OF[shape]or shape
return shooter.HOLDS[key]or shooter.MODEL_HOLD
end
local cc={}
function shooter.model_spec(shape)
if shape==nil then return nil end
local key=shooter.MODEL_OF[shape]or shape
local row=shooter.MODELS[key]
if row==nil then return nil end
local id=cc[key]
if id==nil then
id=false
if OF.util.optional("mod_file_exists",false,"actors/"..row.geo..".bin")then
local got=OF.util.optional("smlua_model_util_get_id",nil,row.geo)
if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then id=got end
end
cc[key]=id
end
if id==false then return nil end
return row,id
end
function shooter.forget_model_ids()
cc={}
return true
end
function shooter.muzzle_offset(shape)
local row=shooter.model_spec(shape)
if row~=nil then
local k=shooter.hold_of(shape).k
return row.muzzleY*k,row.muzzleZ*k+shooter.MUZZLE_CLEAR
end
local spec=shooter.SHAPES[shape]or shooter.SHAPES.rifle
return 150*spec.thick,150*spec.long+shooter.MUZZLE_CLEAR
end
local a7=400
local aI={}
local aN={}
local aY={}
local aO={}
function shooter.hand_of(m)
if m==nil or m.pos==nil then return nil end
local ic=OF.util.optional("get_hand_foot_pos_x",nil,m,0)
local ie=OF.util.optional("get_hand_foot_pos_y",nil,m,0)
local ig=OF.util.optional("get_hand_foot_pos_z",nil,m,0)
if type(ic)~="number"or type(ie)~="number"
or type(ig)~="number"then
return nil
end
local dx,dy,dz=ic-m.pos.x,ie-m.pos.y,ig-m.pos.z
if dx*dx+dy*dy+dz*dz>a7*a7 then
return nil
end
return ic,ie,ig
end
local function aZ(jo,ih)
return shooter.still_ours(jo,id_bhvStaticObject,aO[ih]or E_MODEL_METAL_BOX)
end
local ay={}
shooter.lefts=ay
local function aQ(eS)
local f7=ay[eS]
if f7~=nil and shooter.still_ours(f7,id_bhvStaticObject,aO[eS]or E_MODEL_METAL_BOX)then
OF.util.optional("obj_mark_for_deletion",nil,f7)
end
ay[eS]=nil
end
local function bW(eT,m,dx,dy,dz)
local b5=ay[eT]
if b5==nil then return false end
local W=OF.wpnanim
local hj,ii,ik,dX,c8,dY=nil,nil,nil,nil,nil,nil
if W~=nil and W.gun_world_left~=nil then hj,ii,ik,dX,c8,dY=W.gun_world_left(m,dx,dy,dz)end
local jp=W~=nil and W.seat_state~=nil and W.seat_state(eT)or nil
local fo=eT==0 and W~=nil and W.mine~=nil and W.mine.doing or(jp~=nil and jp.doing or 0)
local eU=W~=nil and W.DOING~=nil and(fo==W.DOING.knife or fo==W.DOING.cleave)
local dZ=b5.header.gfx.node
if hj==nil or eU then
dZ.flags=dZ.flags&~GRAPH_RENDER_ACTIVE
return false
end
dZ.flags=dZ.flags|GRAPH_RENDER_ACTIVE
b5.oPosX,b5.oPosY,b5.oPosZ=hj,ii,ik
b5.oFaceAngleYaw,b5.oMoveAngleYaw,b5.oFaceAnglePitch,b5.oFaceAngleRoll=dX,dX,c8,dY
local g=b5.header.gfx
g.pos.x,g.pos.y,g.pos.z=hj,ii,ik
g.angle.x,g.angle.y,g.angle.z=c8,dX,dY
return true
end
local function aJ(az)
aQ(az)
local hF=aI[az]
if aZ(hF,az)then
OF.util.optional("obj_mark_for_deletion",nil,hF)
end
aI[az]=nil
aN[az]=nil
aY[az]=nil
aO[az]=nil
end
local bj
function shooter.weapon_of(eV)
local shape=bj(eV)
if shape==nil or not OF.util.can_play(eV)then return nil end
if OF.util.asks(OF.spawner,"gun_ride")and OF.spawner.gun_ride(eV)then return nil end
return shape
end
bj=function(d_)
if OF.gamemodes.is_running()then
local mode=OF.gamemodes.current()
if mode~=nil then
local shape=mode.weapon
if type(shape)=="function"then
local ok,f8=pcall(shape,d_)
shape=ok and f8 or nil
elseif shape==nil and type(mode.cheatsGiven)=="table"
and mode.cheatsGiven.sniper~=nil then
shape="rifle"
if OF.util.asks(OF.arms,"shape_of")then
shape=OF.arms.shape_of(d_)or shape
end
end
if shape~=nil then
return shooter.SHAPES[shape]~=nil and shape or nil
end
if mode.weapon~=nil then return nil end
end
local f9=shooter.cheat_weapon(d_)
if f9==nil then return nil end
if OF.util.asks(OF.cheats,"round_holds")
and OF.cheats.round_holds("sniper")then
return nil
end
return f9
end
return shooter.cheat_weapon(d_)
end
local function bw(ga)
local c9=nil
if ga==0 then
local gun=OF.util.asks(OF.arms,"free_gun")and OF.arms.free_gun()or nil
c9=gun~=nil and OF.arms.base_of(gun)or nil
elseif OF.util.asks(OF.wpnanim,"synced_shape")then
c9=OF.wpnanim.synced_shape(ga)
end
if c9~=nil and shooter.SHAPES[c9]~=nil then return c9 end
return"rifle"
end
function shooter.cheat_weapon(da)
if not OF.util.asks(OF.cheats,"is_on")then return nil end
if da==0 then
if OF.cheats.is_on("sniper")or OF.cheats.is_on("warpgun")then return bw(0)end
if OF.util.asks(OF.cheats,"worn_set")then
local eW=OF.cheats.worn_set(0)
if eW~=nil and(eW.sniper~=nil or eW.warpgun~=nil)then return bw(0)end
end
return nil
end
local et=OF.util.asks(OF.cheats,"room_on")
local d0=OF.util.asks(OF.cheats,"worn_set")and OF.cheats.worn_set(da)or nil
local sniper=(et and OF.cheats.room_on("sniper"))or(d0~=nil and d0.sniper~=nil)
local warp=(et and OF.cheats.room_on("warpgun"))or(d0~=nil and d0.warpgun~=nil)
if not sniper and not warp then return nil end
local held=OF.util.asks(OF.cheats,"seat_holds")
sniper=sniper and not(held and OF.cheats.seat_holds("sniper",da))
warp=warp and not(held and OF.cheats.seat_holds("warpgun",da))
return(sniper or warp)and bw(da)or nil
end
function shooter.grip_point(shape,kq,kr,ks,yaw)
local spec=shooter.model_spec(shape)~=nil and shooter.hold_of(shape)
or shooter.SHAPES[shape]or shooter.SHAPES.rifle
local hk=dG(yaw)
local hl=dF(yaw)
if type(hk)~="number"or type(hl)~="number"then
local turn=(yaw or 0)*math.pi/0x8000
hk,hl=math.sin(turn),math.cos(turn)
end
local side=spec.side or 0
return kq+hk*spec.ahead-hl*side,kr-spec.down,ks+hl*spec.ahead+hk*side
end
local function b6(aU,m,jq,jr,js,dx,dy,dz,shape)
if OF.util.asks(OF.wpnanim,"gun_world")and shooter.model_spec(shape)~=nil then
local hm,il,im,eX,eu,fp=OF.wpnanim.gun_world(m,jq+dx,jr+dy,js+dz,dx,dy,dz)
if hm~=nil then
aU.oPosX,aU.oPosY,aU.oPosZ=hm,il,im
aU.oFaceAngleYaw,aU.oMoveAngleYaw=eX,eX
aU.oFaceAnglePitch,aU.oFaceAngleRoll=eu,fp
local g=aU.header~=nil and aU.header.gfx or nil
if g~=nil and g.pos~=nil then
g.pos.x,g.pos.y,g.pos.z=hm,il,im
if g.angle~=nil then g.angle.x,g.angle.y,g.angle.z=eu,eX,fp end
end
return hm,il,im
end
end
aU.oFaceAnglePitch,aU.oFaceAngleRoll=0,0
local d1=aU.header~=nil and aU.header.gfx or nil
if d1~=nil and d1.angle~=nil then d1.angle.x,d1.angle.z=0,0 end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local x,y,z=shooter.grip_point(shape,jq+dx,jr+dy,js+dz,yaw)
aU.oPosX,aU.oPosY,aU.oPosZ=x,y,z
aU.oFaceAngleYaw=yaw
aU.oMoveAngleYaw=yaw
local db=aU.header~=nil and aU.header.gfx or nil
if db~=nil and db.pos~=nil then
db.pos.x,db.pos.y,db.pos.z=x,y,z
if db.angle~=nil then db.angle.y=yaw end
end
return x,y,z
end
function shooter.own_hidden(du,hide)
local d2=du~=nil and du.header~=nil and du.header.gfx.node or nil
if d2==nil then return false end
local io=OF.replay
local fq=GRAPH_RENDER_INVISIBLE or 16
local flags=tonumber(d2.flags)or 0
if hide then
if not OF.util.has_flag(flags,fq)then d2.flags=flags+fq end
if io~=nil and io.recordHidden~=nil then io.recordHidden[du]=true end
elseif io~=nil and io.recordHidden~=nil and io.recordHidden[du]then
io.recordHidden[du]=nil
if OF.util.has_flag(flags,fq)then d2.flags=flags-fq end
end
return true
end
function shooter.carry_the_rifles()
local cC=0
local d3=false
local wanted=nil
local running=OF.gamemodes.is_running()
local dw=running and OF.gamemodes.current()or nil
for _,entry in ipairs(OF.util.connected_players())do
local X=entry.localIndex
if running or shooter.cheat_weapon(X)~=nil then
local m=gMarioStates[X]
local shape=shooter.weapon_of(X)
local hx,hy,hz=nil,nil,nil
if shape~=nil then
hx,hy,hz=shooter.hand_of(m)
local d4=shooter.death_action(m)
local cM=not(dw~=nil and dw.noGunDrops==true)
if d4 and X==0 and cM then shooter.announce_drop(shape)end
if d4 and cM and(X~=0 or not shooter.fps_on())then
shooter.drop_the_gun(X,m,hx,hy,hz,shape)
elseif not d4 then
shooter.pick_the_gun_up(X)
end
d3=X==0 and shooter.fps_on()
if hx==nil or d4
or(X~=0 and OF.util.asks(OF.spectate,"pov_first_person")and OF.spectate.pov_first_person(X))
or(OF.util.asks(OF.shootmove,"stows")and OF.shootmove.stows(m))
or b8(m)==0 then
shape=nil
end
elseif not shooter.death_action(m)then
shooter.pick_the_gun_up(X)
end
if shape~=nil then
wanted=wanted or{}
wanted[X]=true
local spec=shooter.SHAPES[shape]
local row,fH=shooter.model_spec(shape)
local model=fH or E_MODEL_METAL_BOX
local a1=aI[X]
local eY=a1~=nil and aZ(a1,X)
if eY and aO[X]~=model then
if OF.util.asks(OF.replay,"drawn_before")then OF.replay.drawn_before(a1)end
aJ(X)
a1,eY=nil,false
end
if not eY then
a1=OF.slots.spawn_non_sync(
id_bhvStaticObject,model,hx,hy,hz,nil)
shooter.mark_ours(a1,model)
aI[X]=a1
if a1~=nil and OF.util.asks(OF.replay,"watch")then
OF.replay.watch("gun"..X,a1,model,function(o)return aZ(o,X)end,"pre")
end
aN[X]=nil
aO[X]=a1~=nil and model or nil
end
if a1~=nil then
if aN[X]~=shape then
if row~=nil then
local k=shooter.MODEL_SCALE*shooter.hold_of(shape).k
OF.util.optional("obj_scale_xyz",nil,a1,k,k,k)
else
OF.util.optional("obj_scale_xyz",nil,a1,
spec.thick,spec.thick,spec.long)
end
aN[X]=shape
end
if OF.util.asks(OF.replay,"drawn_before")then
OF.replay.drawn_before(a1)
if ay[X]~=nil then OF.replay.drawn_before(ay[X])end
end
b6(a1,m,hx,hy,hz,0,0,0,shape)
if X==0 then
shooter.own_hidden(a1,d3)
if ay[X]~=nil then shooter.own_hidden(ay[X],d3)end
end
local gb=OF.util.asks(OF.arms,"upgraded_of")and OF.arms.upgraded_of(X)and 1 or 0
a1.oAnimState=gb
if row~=nil and OF.util.asks(OF.arms,"pair_of")and OF.arms.pair_of(shape)then
local L=ay[X]
if L==nil or not shooter.still_ours(L,id_bhvStaticObject,model)then
L=OF.slots.spawn_non_sync(id_bhvStaticObject,model,hx,hy,hz,nil)
shooter.mark_ours(L,model)
ay[X]=L
if L~=nil and OF.util.asks(OF.replay,"watch")then
OF.replay.watch("gunL"..X,L,model,nil,"pre")
end
local k=shooter.MODEL_SCALE*shooter.hold_of(shape).k
if L~=nil then OF.util.optional("obj_scale_xyz",nil,L,k,k,k)end
end
if L~=nil then
L.oAnimState=gb
bW(X,m,0,0,0)
end
elseif ay[X]~=nil then
aQ(X)
end
local w=aY[X]
if w==nil then w={};aY[X]=w end
w.x,w.y,w.z=m.pos.x,m.pos.y,m.pos.z
cC=cC+1
end
end
end
end
for gc in pairs(aI)do
if not(wanted~=nil and wanted[gc])then aJ(gc)end
end
return cC
end
function shooter.hold_the_weapon(m)
if m==nil or m.pos==nil then return false end
local cD=m.playerIndex or 0
local hG=aI[cD]
local at=aY[cD]
if at==nil or not aZ(hG,cD)then return false end
local jt,kt,ku=shooter.hand_of(m)
if jt==nil then return false end
local dx,dy,dz=m.pos.x-at.x,m.pos.y-at.y,m.pos.z-at.z
if dx*dx+dy*dy+dz*dz>a7*a7 then return false end
b6(hG,m,jt,kt,ku,dx,dy,dz,aN[cD]or"rifle")
if ay[cD]~=nil then bW(cD,m,dx,dy,dz)end
return true
end
function shooter.drop_the_rifles()
local cE=0
for ip in pairs(aI)do
aJ(ip)
cE=cE+1
end
return cE
end
function shooter.weapon_obj(eZ)
return aI[eZ],aN[eZ],aO[eZ]
end
shooter.MUZZLE_CLEAR=4
function shooter.muzzle_tip(m)
if m==nil or m.pos==nil then return nil end
local a6=m.playerIndex or 0
if a6==0 and shooter.fps_on()then
local ju,kw,kz=shooter.fp_hand(m)
if ju~=nil then return ju,kw,kz end
end
local dA,shape=aI[a6],aN[a6]
if ay[a6]~=nil and OF.util.asks(OF.arms,"akimbo_left")and OF.arms.akimbo_left(a6)
and OF.util.asks(OF.wpnanim,"gun_axes_left")then
local L=ay[a6]
local jv,kA,kB,kC,kD,kE=OF.wpnanim.gun_axes_left(a6)
if jv~=nil and shooter.still_ours(L,id_bhvStaticObject,aO[a6]or E_MODEL_METAL_BOX)then
local up,ahead=shooter.muzzle_offset(shape)
return L.oPosX+jv*ahead+kC*up,L.oPosY+kA*ahead+kD*up,L.oPosZ+kB*ahead+kE*up
end
end
local x,y,z,yaw
if shape~=nil and aZ(dA,a6)then
x,y,z=dA.oPosX,dA.oPosY,dA.oPosZ
yaw=dA.oFaceAngleYaw or 0
else
shape=shooter.weapon_of(a6)
if shape==nil then return nil end
local jw,kF,kG=shooter.hand_of(m)
if jw==nil then return nil end
yaw=m.faceAngle~=nil and m.faceAngle.y or 0
x,y,z=shooter.grip_point(shape,jw,kF,kG,yaw)
end
local iq=OF.util.optional("sins",nil,yaw)
local ir=OF.util.optional("coss",nil,yaw)
if type(iq)~="number"or type(ir)~="number"then
local turn=(yaw or 0)*math.pi/0x8000
iq,ir=math.sin(turn),math.cos(turn)
end
local up,ahead=shooter.muzzle_offset(shape)
if OF.util.asks(OF.wpnanim,"gun_axes")and aZ(dA,a6)then
local jx,kH,kI,kJ,kK,kM=OF.wpnanim.gun_axes(a6)
if jx~=nil then
return x+jx*ahead+kJ*up,y+kH*ahead+kK*up,z+kI*ahead+kM*up
end
end
return x+iq*ahead,y+up,z+ir*ahead
end
function shooter.forget_the_handles()
local bX=0
for gd,hH in pairs(aI)do
if aZ(hH,gd)then
OF.util.optional("obj_mark_for_deletion",nil,hH)
end
aI[gd]=nil
bX=bX+1
end
for iu in pairs(aN)do aN[iu]=nil end
for iv in pairs(ay)do aQ(iv)end
for iw in pairs(aO)do aO[iw]=nil end
for ix in pairs(aY)do aY[ix]=nil end
for at=#ah,1,-1 do
if not shooter.still_ours(ah[at],id_bhvBobomb,
E_MODEL_BLACK_BOBOMB)then
table.remove(ah,at)
bX=bX+1
end
end
local kept={}
for _,ge in ipairs(ah)do kept[ge]=marks[ge]end
marks=kept
P.mark=nil
ag=nil
return bX
end
OF.gamemodes.hook(nil,HOOK_UPDATE,function()shooter.carry_the_rifles()end)
OF.gamemodes.hook(nil,HOOK_MARIO_UPDATE,shooter.hold_the_weapon)
OF.gamemodes.hook(nil,HOOK_ON_LEVEL_INIT,function()shooter.forget_the_handles()end)
OF.gamemodes.hook(nil,HOOK_ON_WARP,function()shooter.forget_the_handles()end)
function shooter.free_only(fn)
return function(...)
if OF.group_member("FREE")then return fn(...)end
end
end
hook_event(HOOK_MARIO_UPDATE,shooter.free_only(shooter.hold_the_weapon),{group="FREE"})
local bY=20000
local function dc(d5)
local row=gPlayerSyncTable[d5]
local dB=row~=nil and row[bG]or 0
if type(dB)~="number"or dB~=dB or dB<0 then return 0 end
if dB>bY then return bY end
return dB
end
function shooter.note_the_range(dn)
aG=nil
local me=gMarioStates[0]
if me==nil or me.pos==nil then return nil end
local gf=aW(dn)
if gf==nil then return nil end
local them=gMarioStates[gf.localIndex]
if them==nil or them.pos==nil then return nil end
local dx=them.pos.x-me.pos.x
local dy=them.pos.y-me.pos.y
local dz=them.pos.z-me.pos.z
aG=math.sqrt(dx*dx+dy*dy+dz*dz)
return aG
end
function shooter.keep_the_longest()
if aG==nil then return false end
local hI=math.floor(math.min(aG,bY))
aG=nil
if hI<=dc(0)then return false end
OF.util.publish_row(0,bG,hI)
return true
end
function shooter.longest_shot()
local best,who=0,nil
for _,entry in ipairs(OF.util.connected_players())do
local hJ=dc(entry.localIndex)
if hJ>best then best,who=hJ,entry.np end
end
if who==nil then return nil end
return who.name,best
end
function shooter.most_kills()
local best,who=0,nil
for _,entry in ipairs(OF.util.connected_players())do
local fs=bI(entry.localIndex)
if fs>best then best,who=fs,entry.np end
end
if who==nil then return nil end
return who.name,best
end
function shooter.tally_lines()
local lines={}
local hK,range=shooter.longest_shot()
if hK~=nil and range>0 then
table.insert(lines,OF.lang.fill("Longest shot: @ at @",
OF.util.shorten(OF.util.plain(hK),14),
tostring(math.floor(range))))
end
local top,ft=shooter.most_kills()
if top~=nil and ft>0 then
table.insert(lines,OF.lang.fill("Most kills: @ with @",
OF.util.shorten(OF.util.plain(top),14),tostring(ft)))
end
return lines
end
function shooter.draw_tally()
if OF.gamemodes.current()~=mode then return false end
local fu=OF.gamemodes.state()
if fu~=OF.gamemodes.MOMENT and fu~=OF.gamemodes.RESULTS then
return false
end
if OF.util.menu_has_screen()then return false end
local lines=shooter.tally_lines()
if#lines==0 then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local iy=table.remove(lines,1)
local gg={accent=OF.GOLD}
if#lines>0 then
local under={}
for _,line in ipairs(lines)do
table.insert(under,{text=line})
end
gg.under=under
end
OF.util.round_line_low(iy,"line","gold",gg)
return true
end
function shooter.controls_lines()
local shape=shooter.weapon_of(0)
if OF.util.asks(OF.arms,"gun_moves")and not OF.arms.gun_moves()then return{}end
if shape==nil then return{}end
local here=OF.gamemodes.is_running()and shooter.kit_here()
local d6=here and aR()
local dd=here and ak()
local lines={}
local cF,cd=nil,nil
if OF.util.asks(OF.arms,"trigger_lines")then cF,cd=OF.arms.trigger_lines(nil,nil)end
if cF~=nil then
table.insert(lines,cF)
elseif d6 or dd then
table.insert(lines,OF.lang.t("Hold L - aim down the sights (throws land at the crosshair)"))
else
table.insert(lines,OF.lang.t("Hold L - aim down the sights"))
end
if cd~=nil then
table.insert(lines,cd)
elseif shape=="launcher"then
table.insert(lines,OF.lang.t("R - fire a rocket"))
table.insert(lines,OF.lang.t("R at your feet - rocket jump"))
else
table.insert(lines,OF.lang.t("R - fire, from the hip too"))
end
if OF.gamemodes.is_running()then
table.insert(lines,OF.lang.t("Z - crouch, hold: prone"))
end
local hn=d6 and OF.util.asks(OF.warheads,"y_line")and OF.warheads.y_line()or nil
local ho=dd and OF.util.asks(OF.warheads,"b_line")and OF.warheads.b_line()or nil
if d6 then
table.insert(lines,hn or OF.lang.t("Y - hold for a longer throw, let go to throw"))
end
if dd then
table.insert(lines,ho or OF.lang.t("B - throw a flash bang"))
end
if OF.gamemodes.is_running()and OF.util.asks(OF.arms,"legend_lines")then
for _,line in ipairs(OF.arms.legend_lines())do table.insert(lines,line)end
end
if OF.gamemodes.is_running()and bS()then
table.insert(lines,OF.lang.t("Hold X on the run - sprint, and the gun waits"))
end
local fv=OF.gamemodes.current()
local moves=OF.gamemodes.is_running()and OF.util.asks(OF.shootmove,"mode_on")
and OF.shootmove.mode_on(fv)
if moves then
if fv.knifeOff~=true then
if dd then
table.insert(lines,OF.lang.t("Tap B - knife (middle mouse too)"))
else
table.insert(lines,OF.lang.t("B - knife (middle mouse too)"))
end
end
table.insert(lines,OF.lang.t("A at a ledge - climb onto it or over it"))
table.insert(lines,OF.lang.t("Z on the sprint - dive to prone"))
elseif(fv==nil or fv.may_attack==nil)and not dd then
table.insert(lines,OF.lang.t("B - punch"))
end
return lines
end
function shooter.draw_controls()
local m=gMarioStates[0]
if m==nil or m.controller==nil then return false end
if not OF.util.can_play(0)then return false end
local fI=OF.gamemodes.state()==OF.gamemodes.ACTIVE
if not fI and not OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG)then
return false
end
return OF.util.legend(shooter.controls_lines())==true
end
do
shooter.VIEW={
pistol={x=0.13,y=0.11,depth=22,yaw=2,pitch=1,roll=-10,k=0.42},
mpistol={x=0.14,y=0.11,depth=24,yaw=2,pitch=1,roll=-12,k=0.38},
smg={x=0.15,y=0.11,depth=30,yaw=1,pitch=1,roll=-14,k=0.32},
ar={x=0.15,y=0.09,depth=36,yaw=1,pitch=1,roll=-15,k=0.26},
lmg={x=0.16,y=0.11,depth=38,yaw=1,pitch=1,roll=-12,k=0.24},
hmg={x=0.17,y=0.13,depth=40,yaw=1,pitch=1,roll=-8,k=0.24},
shotgun={x=0.15,y=0.09,depth=36,yaw=1,pitch=1,roll=-15,k=0.26},
sniper={x=0.16,y=0.09,depth=40,yaw=1,pitch=1,roll=-12,k=0.22},
launcher={x=0.27,y=0.06,depth=40,yaw=3,pitch=1,roll=-4,k=0.20},
blaster={x=0.14,y=0.11,depth=28,yaw=2,pitch=1,roll=-12,k=0.34},
revolver={x=0.13,y=0.11,depth=23,yaw=2,pitch=1,roll=-10,k=0.40},
starshot={x=0.13,y=0.11,depth=23,yaw=2,pitch=1,roll=-10,k=0.40},
warp={x=0.13,y=0.11,depth=23,yaw=2,pitch=1,roll=-10,k=0.40},
paint={x=0.14,y=0.11,depth=28,yaw=2,pitch=1,roll=-12,k=0.34},
drumsmg={x=0.15,y=0.12,depth=30,yaw=1,pitch=1,roll=-14,k=0.32},
burst={x=0.15,y=0.09,depth=36,yaw=1,pitch=1,roll=-15,k=0.26},
autoshot={x=0.15,y=0.10,depth=36,yaw=1,pitch=1,roll=-14,k=0.26},
arc={x=0.15,y=0.10,depth=36,yaw=1,pitch=1,roll=-12,k=0.26},
dbarrel={x=0.15,y=0.09,depth=36,yaw=1,pitch=1,roll=-15,k=0.26},
dmr={x=0.16,y=0.09,depth=38,yaw=1,pitch=1,roll=-12,k=0.23},
gale={x=0.17,y=0.12,depth=40,yaw=1,pitch=1,roll=-8,k=0.24},
pike={x=0.16,y=0.09,depth=39,yaw=1,pitch=1,roll=-12,k=0.23},
quarrel={x=0.15,y=0.10,depth=36,yaw=1,pitch=1,roll=-10,k=0.26},
mortar={x=0.16,y=0.11,depth=34,yaw=1,pitch=1,roll=-12,k=0.27},
rime={x=0.17,y=0.12,depth=40,yaw=1,pitch=1,roll=-8,k=0.24},
}
shooter.VIEW_ANIM={bobX=0.010,bobY=0.008,bobRate=0.012,kickBack=3,
kickPitch=5,kickUp=0.012,kickFade=0.6,raiseFrames=8,raiseDrop=0.30,
raisePitch=20}
local J={obj=nil,fx=nil,fy=nil,w=1280,h=720,live=false,
model=nil,row=nil,phase=0,bob=0,kick=0,raise=0,lastShape=nil}
local a0={x=0,y=0,z=0,ok=false}
function shooter.fps_on()
if not OF.gamemodes.is_running()then return shooter.cheat_fps_on()end
local dC=OF.gamemodes.current()
if dC~=nil and type(dC.fpsOn)=="function"then
local ok,yes=pcall(dC.fpsOn,0)
return ok and yes==true and gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true
and OF.util.can_play(0)
end
if dC==nil or OF.gamemodes.FIRSTPERSON_MODES==nil
or not OF.gamemodes.FIRSTPERSON_MODES[dC.key]then
return false
end
if dC.forcedFirstPerson~=true and OF.gamemodes.option_now("fps")~=(OF.gamemodes.FIRSTPERSON_ON or"first")then
return false
end
if gFirstPersonCamera==nil or gFirstPersonCamera.enabled~=true then
return false
end
return OF.util.can_play(0)
end
shooter.EYES_LOW={prone=0.32,dive=0.50,slide=0.32}
function shooter.eyes_low(m)
if m==nil or m.playerIndex~=0 then return nil end
local gh=shooter.death_share~=nil and shooter.death_share()or 0
if gh>0 then return 1-shooter.DEATH.drop*gh end
if not shooter.fps_on()then return nil end
local L=shooter.EYES_LOW
if OF.arms~=nil and OF.act.of(m)==OF.arms.ACT_PRONE then return L.prone end
if m.action==ACT_DIVE then return L.dive end
if m.action==ACT_DIVE_SLIDE or m.action==ACT_STOMACH_SLIDE then return L.slide end
return nil
end
function shooter.cheat_fps_on()
if shooter.cheat_weapon(0)==nil then return false end
if gFirstPersonCamera==nil or gFirstPersonCamera.enabled~=true then
return false
end
return OF.util.can_play(0)
end
local function cX()
local jy,kN,kO,iz,gi,iA=OF.util.view_axis()
if jy==nil then return nil end
local gj,gk=-iA,iz
local iB=math.sqrt(gj*gj+gk*gk)
if iB<0.0001 then return nil end
gj,gk=gj/iB,gk/iB
local ux,uy,uz=-gi*iz,1-gi*gi,-gi*iA
local un=math.sqrt(ux*ux+uy*uy+uz*uz)
return jy,kN,kO,iz,gi,iA,gj,gk,ux/un,uy/un,uz/un
end
local function bo(kP,kQ,depth)
if J.fx==nil then return nil end
local jz,kS,kT,kU,kV,kW,kX,kY,kZ,k_,k0=cX()
if jz==nil then return nil end
local a=(kP-J.w/2)*depth/J.fx
local b=(kQ-J.h/2)*depth/J.fy
return jz+kU*depth+kX*a+kZ*b,
kS+kV*depth+k_*b,
kT+kW*depth+kY*a+k0*b
end
function shooter.fps_pov()
if OF.util.asks(OF.replay,"pov_hands")then
local gl=OF.replay.pov_hands()
if gl~=nil then return gl end
end
local S=OF.spectate
if S==nil or type(S.pov_first_person)~="function"or not S.pov_first_person()then return nil end
local li=OF.util.local_from_global(S.target)
if li==nil or li==0 then return nil end
return li
end
function shooter.fps_calibrate()
J.fx=nil
if djui_hud_world_pos_to_screen_pos==nil then return false end
if not shooter.fps_on()and shooter.fps_pov()==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
J.w,J.h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local jA,k1,k3,k4,k5,k6,k7,k8,k9,la,lb=cX()
if jA==nil then return false end
local d=100
local jB,jC,jD=jA+k4*d,k1+k5*d,k3+k6*d
local a,b={x=0,y=0,z=0},{x=0,y=0,z=0}
if not OF.util.world_screen(
{x=jB+k7*d,y=jC,z=jD+k8*d},a)then return false end
if not OF.util.world_screen(
{x=jB+k9*d,y=jC+la*d,z=jD+lb*d},b)then return false end
local kx,ky=a.x-J.w/2,b.y-J.h/2
if math.abs(kx)<1 or math.abs(ky)<1 then return false end
J.fx,J.fy=kx,ky
return true
end
function shooter.view_offsets(phase,bob,e_,raise)
local A=shooter.VIEW_ANIM
local dx=A.bobX*bob*math.sin(phase)
local dy=A.bobY*bob*math.abs(math.cos(phase))-A.kickUp*e_
+A.raiseDrop*raise*raise
return dx,dy,-A.kickBack*e_,A.kickPitch*e_-A.raisePitch*raise
end
function shooter.view_axes(v,gm,lc,ld,le,lf,lg,iC,iD,iE)
local yaw,pitch=math.rad(v.yaw),math.rad(v.pitch+(gm or 0))
local gn=math.rad(v.roll)
local a,b,c=-math.sin(yaw)*math.cos(pitch),math.sin(pitch),math.cos(yaw)*math.cos(pitch)
local gp,gq,gr=a*lf+b*iC+c*lc,b*iD+c*ld,a*lg+b*iE+c*le
local d=gp*iC+gq*iD+gr*iE
local e0,e1,e2=iC-d*gp,iD-d*gq,iE-d*gr
local n=math.sqrt(e0*e0+e1*e1+e2*e2)
e0,e1,e2=e0/n,e1/n,e2/n
local Rx,Ry,Rz=gq*e2-gr*e1,gr*e0-gp*e2,gp*e1-gq*e0
local iF,sr=math.cos(gn),math.sin(gn)
return gp,gq,gr,e0*iF-Rx*sr,e1*iF-Ry*sr,e2*iF-Rz*sr
end
local function a8(jE)
return math.floor(jE*0x8000/math.pi+0.5)&0xFFFF
end
function shooter.view_pose(row,iG,iH,iI,gs,jF,gt,jG,jH,jI,k)
local hp=math.sqrt(gs*gs+gt*gt)
local Xy=jI*gs-jG*gt
local ahead,up=k*row.muzzleZ,k*row.muzzleY
return iG-gs*ahead-jG*up,iH-jF*ahead-jH*up,
iI-gt*ahead-jI*up,k*shooter.MODEL_SCALE,
a8(math.atan(gs,gt)),a8(math.atan(-jF,hp)),a8(math.atan(Xy,jH))
end
local function stand(o,x,y,z,yaw,pitch,gu)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=pitch,gu
local cq=o.header~=nil and o.header.gfx or nil
if cq~=nil and cq.pos~=nil then
cq.pos.x,cq.pos.y,cq.pos.z=x,y,z
if cq.angle~=nil then
cq.angle.x,cq.angle.y,cq.angle.z=pitch,yaw,gu
end
end
end
local function place(o)
if o==J.objL and J.objL~=nil then return end
if o~=J.obj then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local shape=J.shape
local spec=shape~=nil and shooter.SHAPES[shape]or nil
if not J.live or spec==nil or J.fx==nil then
a0.ok=false
OF.util.optional("obj_mark_for_deletion",nil,o)
J.obj=nil
return
end
local v=shooter.VIEW[shooter.MODEL_OF[shape]or shape]or shooter.VIEW.ar
local cU=OF.util.asks(OF.wpnanim,"view_pose")
and OF.wpnanim.view_pose(shape,v,J.fy,J.h)or nil
if cU~=nil then
local r=J.posed or{}
J.posed=r
r.x,r.y,r.depth,r.yaw,r.pitch,r.roll,r.k=cU.x,cU.y,cU.depth,cU.yaw,cU.pitch,cU.roll,v.k
v=r
local fw=OF.util.asks(shooter,"fp_hands_dip")and shooter.fp_hands_dip(J.objL~=nil)or 0
if fw>0 then
local D=shooter.FP_HANDS.dip
r.y,r.pitch,r.roll=r.y+D.y*fw,r.pitch+D.pitch*fw,r.roll+D.roll*fw
end
local hq=shooter.throw_stow()
if hq>0 then
local e=hq*hq*(3-2*hq)
local S=shooter.FP_HANDS.stow
r.y,r.pitch,r.roll=r.y+S.y*e,r.pitch+S.pitch*e,r.roll+S.roll*e
end
end
local hr,hs,ev,cr=shooter.view_offsets(J.phase,J.bob*(cU~=nil and cU.bob or 1),
J.kick*(cU~=nil and cU.kick or 1),J.raise)
local d7=shooter.death_share~=nil and shooter.death_share()or 0
if d7>0 then
hs=hs+shooter.DEATH_GUN.y*d7
cr=cr-shooter.DEATH_GUN.pitch*d7
hr=hr+shooter.DEATH_GUN.x*d7
end
local h=J.h
local depth=v.depth+ev
local d8,e3,e4=bo(J.w/2+(v.x+hr)*h,
h/2+(v.y+hs)*h,depth)
if d8==nil then a0.ok=false return end
local _,_,_,jJ,jK,jL,jM,jN,jO,jP,jQ=cX()
local fJ,ht,fK,iJ,iK,iL=shooter.view_axes(v,cr,jJ,jK,jL,jM,jN,jO,jP,jQ)
a0.x,a0.y,a0.z,a0.ok=d8,e3,e4,true
if J.row~=nil then
local x,y,z,k,yaw,pitch,gv=shooter.view_pose(J.row,
d8,e3,e4,fJ,ht,fK,iJ,iK,iL,v.k)
if J.scaled~=k then
OF.util.optional("obj_scale_xyz",nil,o,k,k,k)
J.scaled=k
end
stand(o,x,y,z,yaw,pitch,gv)
o.oAnimState=J.camo and 1 or 0
local d9=o.header.gfx.node
local de=shooter.throw_stow()>=shooter.FP_HANDS.stow.gone
if(cU~=nil and cU.hide)or de then d9.flags=d9.flags&~GRAPH_RENDER_ACTIVE
else d9.flags=d9.flags|GRAPH_RENDER_ACTIVE end
shooter.pairLeft=nil
local L=J.objL
if L~=nil and L.activeFlags~=0 then
local vm=J.mirror or{}
J.mirror=vm
vm.x,vm.y,vm.depth,vm.yaw,vm.pitch,vm.roll,vm.k=-v.x,v.y,v.depth,-v.yaw,v.pitch,-v.roll,v.k
local lo=cU~=nil and cU.left or nil
local kR=J.kick*(cU~=nil and cU.kick or 1)
local kL=(J.kickL or 0)*(cU~=nil and cU.kick or 1)
local A=shooter.VIEW_ANIM
local jR,jS,df,gw=hr,hs-A.kickUp*(kL-kR),ev+A.kickBack*(kR-kL),
cr+A.kickPitch*(kL-kR)
if lo~=nil then
vm.y,vm.pitch,vm.roll=vm.y+lo.y,vm.pitch+lo.pitch,vm.roll-lo.roll
df=df+lo.depth
end
local lX,lY,lZ=bo(J.w/2-(v.x+jR)*h,h/2+(vm.y+jS)*h,v.depth+df)
if lX~=nil then
J.tipL=J.tipL or{}
J.tipL.x,J.tipL.y,J.tipL.z=lX,lY,lZ
local hL,hM,hN,hO,hP,hQ=shooter.view_axes(vm,gw,jJ,jK,jL,jM,jN,jO,jP,jQ)
local x2,y2,z2,k2,gx,ew,fx=shooter.view_pose(J.row,
lX,lY,lZ,hL,hM,hN,hO,hP,hQ,v.k)
OF.util.optional("obj_scale_xyz",nil,L,k2,k2,k2)
stand(L,x2,y2,z2,gx,ew,fx)
L.oAnimState=J.camo and 1 or 0
local ln=L.header.gfx.node
ln.flags=((cU~=nil and cU.hide)or de)and(ln.flags&~GRAPH_RENDER_ACTIVE)or(ln.flags|GRAPH_RENDER_ACTIVE)
local cs=J.pairAt or{}
J.pairAt=cs
cs.x,cs.y,cs.z,cs.Fx,cs.Fy,cs.Fz,cs.Ux,cs.Uy,cs.Uz=x2,y2,z2,hL,hM,hN,hO,hP,hQ
cs.yaw,cs.pitch,cs.roll=gx,ew,fx
shooter.pairLeft=cs
end
end
shooter.glove_targets(shape,x,y,z,fJ,ht,fK,iJ,iK,iL,v.k,yaw,pitch,gv,
cU~=nil and cU.glove or 0,(cU~=nil and cU.hide)or de)
if OF.util.asks(shooter,"fp_hands_place")then shooter.fp_hands_place()end
return
end
local long=spec.long*v.k
local thick=spec.thick*v.k
if J.scaled~=long then
OF.util.optional("obj_scale_xyz",nil,o,thick,thick,long)
J.scaled=long
end
local half=150*long
stand(o,d8-fJ*half-iJ*150*thick,e3-ht*half-iK*150*thick,
e4-fK*half-iL*150*thick,
a8(math.atan(fJ,fK)),a8(math.atan(-ht,math.sqrt(fJ*fJ+fK*fK))),0)
end
if type(hook_behavior)=="function"then
shooter.VIEWMODEL=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,
function(o)o.oFlags=o.oFlags|OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE end,
place,"of view model")
end
local U={r=nil,l=nil,model=nil,at={r={},l={}},live=false}
local b7={"r","l"}
function shooter.glove_targets(shape,x,y,z,gy,gz,gA,gB,gC,gD,kv,yaw,pitch,iM,ex,hide)
local W=OF.wpnanim
local hR=W~=nil and W.family_of~=nil and W.family_of(shooter.MODEL_OF[shape]or shape)or nil
local gE=hR~=nil and W.DATA~=nil and W.DATA.points[hR]or nil
if gE==nil or hide then U.live=false return false end
local Lx,Ly,Lz=gC*gA-gD*gz,gD*gy-gB*gA,gB*gz-gC*gy
local iN=kv/math.max(0.1,gE.k)
local function at(p,t)
local s0,s1=kv,iN
t.x=x+s0*(p[1]*Lx+p[2]*gB+p[3]*gy)+s1*((p[4]or 0)*Lx+(p[5]or 0)*gB+(p[6]or 0)*gy)
t.y=y+s0*(p[1]*Ly+p[2]*gC+p[3]*gz)+s1*((p[4]or 0)*Ly+(p[5]or 0)*gC+(p[6]or 0)*gz)
t.z=z+s0*(p[1]*Lz+p[2]*gD+p[3]*gA)+s1*((p[4]or 0)*Lz+(p[5]or 0)*gD+(p[6]or 0)*gA)
end
at({0,-1.5,-0.5},U.at.r)
at(gE.at.support or{0,-3,20},U.at.l)
local pl=shooter.pairLeft
if pl~=nil then
local jT,jU,jV=pl.Uy*pl.Fz-pl.Uz*pl.Fy,pl.Uz*pl.Fx-pl.Ux*pl.Fz,pl.Ux*pl.Fy-pl.Uy*pl.Fx
local l=U.at.l
l.x=pl.x+kv*(-1.5*pl.Ux-0.5*pl.Fx)+0*jT
l.y=pl.y+kv*(-1.5*pl.Uy-0.5*pl.Fy)+0*jU
l.z=pl.z+kv*(-1.5*pl.Uz-0.5*pl.Fz)+0*jV
end
if ex>0 then
local l=U.at.l
local d=26*iN*ex
l.x,l.y,l.z=l.x-gB*d-gy*d*0.6,l.y-gC*d-gz*d*0.6,l.z-gD*d-gA*d*0.6
end
for _,t in pairs(U.at)do t.yaw,t.pitch,t.roll,t.k=yaw,pitch,iM,iN*shooter.MODEL_SCALE end
if pl~=nil then U.at.l.yaw,U.at.l.pitch,U.at.l.roll=pl.yaw,pl.pitch,pl.roll end
U.live=true
for _,side in ipairs(b7)do
local o=U[side]
if o~=nil and o.activeFlags~=0 then
local t=U.at[side]
OF.util.optional("obj_scale_xyz",nil,o,t.k,t.k,t.k)
stand(o,t.x,t.y,t.z,t.yaw,t.pitch,t.roll)
local gF=o.header.gfx.node
gF.flags=gF.flags|GRAPH_RENDER_ACTIVE
end
end
return true
end
local function dp(o)
local side=o==U.r and"r"or(o==U.l and"l"or nil)
if side==nil or not U.live or not J.live then
if side==nil then OF.util.optional("obj_mark_for_deletion",nil,o)end
local gG=o.header.gfx.node
gG.flags=gG.flags&~GRAPH_RENDER_ACTIVE
return
end
local t=U.at[side]
if t.k==nil then return end
local gH=o.header.gfx.node
gH.flags=gH.flags|GRAPH_RENDER_ACTIVE
OF.util.optional("obj_scale_xyz",nil,o,t.k,t.k,t.k)
stand(o,t.x,t.y,t.z,t.yaw,t.pitch,t.roll)
end
if type(hook_behavior)=="function"then
shooter.VIEWGLOVE=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,
function(o)o.oFlags=o.oFlags|OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE end,
dp,"of view glove")
end
function shooter.sync_gloves(m,want)
if U.model==nil then
U.model=false
if OF.util.optional("mod_file_exists",false,"actors/of_wpn_glove_geo.bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,"of_wpn_glove_geo")
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then U.model=id end
end
end
for _,side in ipairs(b7)do
local o=U[side]
local gI=o~=nil and U.model and shooter.still_ours(o,shooter.VIEWGLOVE,U.model)
if want and U.model and shooter.VIEWGLOVE~=nil then
if not gI then
o=OF.slots.spawn_non_sync(shooter.VIEWGLOVE,U.model,
m.pos.x,m.pos.y,m.pos.z,nil)
shooter.mark_ours(o,U.model)
U[side]=o
end
else
if gI then OF.util.optional("obj_mark_for_deletion",nil,o)end
U[side]=nil
end
end
return U.r~=nil
end
function shooter.view_gloves()
return U.r,U.l,U.at,U.live
end
shooter.FP_HANDS={
handK=0.40,NEAR=16,
dip={y=0.30,pitch=22,roll=-26},
stow={y=0.75,pitch=-35,roll=-20,gone=0.95,down=0.25,up=0.16},
knifeDip=0.5,
knife={{0.00,-0.30,0.46,20,0.0,35},{0.20,-0.17,0.15,19,0.25,25},
{0.33,-0.04,0.05,31,1.0,5},{0.48,0.05,0.09,32,1.0,-25},
{0.72,-0.12,0.24,24,0.5,0},{1.00,-0.32,0.48,20,0.0,30}},
cockFrom={-0.30,0.50,19},cock={-0.21,0.04,21},cockIn=6,
throw={{0.0,-0.21,0.04,21},{0.35,-0.03,0.01,40},{1.0,-0.16,0.52,24}},
throwFrames=9,
carry={-0.15,0.20,24},
props={frag={model="E_MODEL_BLACK_BOBOMB",scale=0.30,up=-1.5},
flash={geo="of_wpn_flashbang_geo",scale=0.25,up=2.0},
mine={geo="of_wpn_mine_geo",scale=0.25,up=1.0,flat=true}},
mantleOn={high=7,low=3},mantleOff={high=19,low=10},
mantleWide=13,
}
local T={busy=0,state=nil,t=0,prop=nil,propKey=nil,models={},
throwAt=nil,mantleT=0,wasMantle=false}
shooter.fp_hands_state=T
local function ea(t)t=math.max(0,math.min(1,t))return t*t*(3-2*t)end
local function keyed(path,u)
for i=1,#path-1 do
local a,b=path[i],path[i+1]
if u>=a[1]and u<=b[1]then
local t=ea((u-a[1])/math.max(0.0001,b[1]-a[1]))
local out=T.key or{}
T.key=out
for j=2,#a do out[j-1]=a[j]+(b[j]-a[j])*t end
return out
end
end
local last,out=path[#path],T.key or{}
T.key=out
for j=2,#last do out[j-1]=last[j]end
return out
end
function shooter.throw_busy()
if shooter.charge_share()~=nil or shooter.nut_share()~=nil then return true end
local m=gMarioStates[0]
local fL=OF.throws
if m~=nil and fL~=nil and fL.ACT_GROUND~=nil and(OF.act.of(m)==fL.ACT_GROUND or OF.act.of(m)==fL.ACT_AIR)
and fL.unpack~=nil then
local kind=fL.unpack(m.actionArg)
local spec=fL.KINDS~=nil and fL.KINDS[kind]or nil
if spec~=nil and string.find(spec.key or"","nade",1,true)==1 then
local row=fL.row~=nil and fL.row(fL.cut(m,OF.act.of(m)==fL.ACT_AIR and spec.air or spec.clip))or nil
local f=fL.frame(m,spec,row)
return row==nil or row.release==nil or f<row.release
end
end
return false
end
local ey,bB=-1,0
function shooter.throw_stow()
local tick=O()
if ey~=tick then
ey=tick
local S=shooter.FP_HANDS.stow
if shooter.throw_busy()then bB=math.min(1,bB+S.down)
else bB=math.max(0,bB-S.up)end
end
return bB
end
function shooter.fp_hands_now(m)
local K=OF.shootmove
if m~=nil and K~=nil and K.stows~=nil and K.stows(m)then return"mantle"end
if K~=nil and K.knife_frame~=nil and K.knife_frame()~=nil then return"knife"end
if OF.util.asks(OF.turncoatgear,"placing_now")and OF.turncoatgear.placing_now()=="mine"then return"carry","mine"end
return nil
end
function shooter.fp_hands_dip(pair)
local m=gMarioStates[0]
local now,iO=shooter.fp_hands_now(m)
local H=shooter.FP_HANDS
if now~=T.state then
if(T.state=="cock"or T.state=="carry")and now==nil then T.throwAt=O()end
if T.state=="mantle"then J.raise=1 end
T.state,T.t=now,0
else
T.t=T.t+1
end
T.propKey=(now=="cock"or now=="carry")and iO or nil
local want=0
if now=="mantle"then want=1
elseif now=="knife"then want=pair and 1 or H.knifeDip
elseif now~=nil then want=pair and 1 or 0.6
elseif T.throwAt~=nil and O()-T.throwAt<H.throwFrames then want=pair and 1 or 0.6 end
T.busy=T.busy+(want-T.busy)*0.35
if T.busy<0.01 then T.busy=0 end
return T.busy
end
local function eb(key)
local spec=shooter.FP_HANDS.props[key or""]
if spec==nil then return nil end
if T.models[key]==nil then
local id=nil
if spec.geo~=nil then
id=OF.util.optional("smlua_model_util_get_id",nil,spec.geo)
else
id=_G[spec.model]
end
T.models[key]=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
end
return T.models[key]or nil
end
local function bZ()
if OF.util.owns(T.prop)then
OF.util.optional("obj_mark_for_deletion",nil,T.prop)
end
T.prop,T.propOf=nil,nil
end
shooter.fp_hands_drop=bZ
local function cN(lh,lj,depth,gJ,gK)
local h=J.h
depth=math.max(shooter.FP_HANDS.NEAR,depth)
local x,y,z=bo(J.w/2+lh*h,h/2+lj*h,depth)
if x==nil then return nil end
local lk,ll,lm,iP,iQ,iR,lp,lq,iS,iT,iU=cX()
local gL,gM,gN=lk+iP*600-x,ll+iQ*600-y,lm+iR*600-z
local tn=math.sqrt(gL*gL+gM*gM+gN*gN)
gL,gM,gN=gL/tn,gM/tn,gN/tn
local px,py,pz=iP*0.5+iS*0.85+lp*0.15,iQ*0.5+iT*0.85,iR*0.5+iU*0.85+lq*0.15
local Fx,Fy,Fz=px+(gL-px)*gJ,py+(gM-py)*gJ,pz+(gN-pz)*gJ
local n=math.sqrt(Fx*Fx+Fy*Fy+Fz*Fz)
Fx,Fy,Fz=Fx/n,Fy/n,Fz/n
local d=Fx*iS+Fy*iT+Fz*iU
local Ux,Uy,Uz=iS-d*Fx,iT-d*Fy,iU-d*Fz
n=math.sqrt(Ux*Ux+Uy*Uy+Uz*Uz)
if n<0.001 then Ux,Uy,Uz=-iP,-iQ,-iR else Ux,Uy,Uz=Ux/n,Uy/n,Uz/n end
local lr,lt,lu=Fy*Uz-Fz*Uy,Fz*Ux-Fx*Uz,Fx*Uy-Fy*Ux
local iV,iW=math.cos(math.rad(gK)),math.sin(math.rad(gK))
Ux,Uy,Uz=Ux*iV-lr*iW,Uy*iV-lt*iW,Uz*iV-lu*iW
local lv=Uz*Fx-Ux*Fz
return x,y,z,a8(math.atan(Fx,Fz)),a8(math.atan(-Fy,math.sqrt(Fx*Fx+Fz*Fz))),
a8(math.atan(lv,Uy)),Ux,Uy,Uz
end
local function bx(side,x,y,z,yaw,pitch,gO,k)
local o=U[side]
if o==nil or o.activeFlags==0 then return end
local t=U.at[side]
t.x,t.y,t.z,t.yaw,t.pitch,t.roll,t.k=x,y,z,yaw,pitch,gO,k
OF.util.optional("obj_scale_xyz",nil,o,k,k,k)
stand(o,x,y,z,yaw,pitch,gO)
local gP=o.header.gfx.node
gP.flags=gP.flags|GRAPH_RENDER_ACTIVE
end
local function a9(side)
local o=U[side]
if o==nil or o.activeFlags==0 then return end
local gQ=o.header.gfx.node
gQ.flags=gQ.flags&~GRAPH_RENDER_ACTIVE
U.at[side].k=nil
end
function shooter.fp_hands_place()
local H=shooter.FP_HANDS
local m=gMarioStates[0]
local k=H.handK*shooter.MODEL_SCALE
local bp=T.state
local want=(bp=="cock"or bp=="carry")and T.propKey or nil
if want~=T.propOf then bZ()end
if bp=="knife"then
local K=OF.shootmove
local f=K.knife_frame()or 0
local jW=keyed(H.knife,f/math.max(1,K.KNIFE_FRAMES))
local x,y,z,yaw,pitch,gR=cN(jW[1],jW[2],jW[3],jW[4],jW[5])
if x==nil then return false end
bx("l",x,y,z,yaw,pitch,gR,k)
local cY=K.state~=nil and K.state.objs~=nil and K.state.objs[0]or nil
if cY~=nil and cY.activeFlags~=0 then
local sharp=K.knife_sharp~=nil and K.knife_sharp()and K.SHARP_SCALE or 1
OF.util.optional("obj_scale",nil,cY,k*sharp)
stand(cY,x,y,z,yaw,pitch,gR)
end
return true
end
if bp=="mantle"then
local K=OF.shootmove
local ml=K.state~=nil and K.state.mantle or nil
if ml==nil or m==nil then a9("l")a9("r")return false end
local which=ml.low and"low"or"high"
local f=m.actionTimer or 0
local on,off=H.mantleOn[which],H.mantleOff[which]
if f>off then a9("l")a9("r")return true end
local dx,dz=math.sin(ml.yaw*math.pi/0x8000),math.cos(ml.yaw*math.pi/0x8000)
local lw,lA=dz,-dx
local onto=(K.MANTLE_ONTO or 30)-4
local lB,lC=ml.x-dx*onto,ml.z-dz*onto
local yaw=a8(math.atan(dx,dz))
local reach=ea(f/math.max(1,on))
for _,side in ipairs({"l","r"})do
local s=side=="l"and-1 or 1
local wx,wy,wz=lB+lw*s*H.mantleWide,ml.y+2,lC+lA*s*H.mantleWide
if reach<1 then
local lD,lE,sd=0.18*s,0.55,22
local lx,ly,lz=bo(J.w/2+lD*J.h,J.h/2+lE*J.h,sd)
if lx~=nil then
wx,wy,wz=lx+(wx-lx)*reach,ly+(wy-ly)*reach,lz+(wz-lz)*reach
end
end
bx(side,wx,wy,wz,yaw,0,0,shooter.MODEL_SCALE)
end
return true
end
local fy=nil
if bp=="cock"or bp=="carry"then
local to=bp=="carry"and H.carry or H.cock
local e=ea(T.t/H.cockIn)
local a=H.cockFrom
fy=T.key or{}
T.key=fy
fy[1],fy[2],fy[3]=a[1]+(to[1]-a[1])*e,a[2]+(to[2]-a[2])*e,a[3]+(to[3]-a[3])*e
if bp=="cock"then
local share=shooter.charge_share()or shooter.nut_share()or 0
fy[2],fy[3]=fy[2]-0.03*share,fy[3]-2*share
end
elseif T.throwAt~=nil and O()-T.throwAt<H.throwFrames then
fy=keyed(H.throw,(O()-T.throwAt)/H.throwFrames)
end
if fy==nil then
if T.prop~=nil then bZ()end
return false
end
local x,y,z,yaw,pitch,gS,jX,jY,jZ=cN(fy[1],fy[2],fy[3],0.6,20)
if x==nil then return false end
bx("l",x,y,z,yaw,pitch,gS,k)
if want~=nil then
local spec=H.props[want]
local model=eb(want)
if model~=nil and(T.prop==nil or T.prop.activeFlags==0)then
T.prop=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
T.propOf=want
end
local o=T.prop
if o~=nil and o.activeFlags~=0 then
local up=spec.up*H.handK
local s=spec.scale*H.handK
OF.util.optional("obj_scale",nil,o,s)
if spec.flat then
stand(o,x+jX*up,y+jY*up,z+jZ*up,yaw,0,0)
else
stand(o,x+jX*up,y+jY*up,z+jZ*up,yaw,pitch,gS)
end
end
end
return true
end
function shooter.view_live()
return J.live==true and J.obj~=nil
end
function shooter.fps_weapon_sync()
local m=gMarioStates[0]
local own=shooter.fps_on()
local b_=(not own)and shooter.fps_pov()or nil
local mw=b_~=nil and gMarioStates[b_]or m
local want=shooter.VIEWMODEL~=nil and(own or b_~=nil)and mw~=nil
and(OF.gamemodes.state()==OF.gamemodes.ACTIVE or not OF.gamemodes.is_running())
and mw.health>0xFF
and not OF.util.menu_has_screen()
J.shape=want and shooter.weapon_of(b_ or 0)or nil
local ec,ez=nil,nil
if b_~=nil and OF.util.asks(OF.replay,"pov_hands")then ec,ez=OF.replay.pov_hands()end
if ec~=nil and want then J.shape=ez end
J.live=J.shape~=nil
if OF.util.asks(OF.wpnanim,"view_step")then
OF.wpnanim.view_step(m,J.shape,J.live,b_)
end
if b_~=nil and J.live then
local A=OF.arms
local at=A~=nil and A.lastShotAt~=nil and A.lastShotAt[b_]or nil
if ec~=nil then at=OF.replay.play.shotShown end
if at~=nil and at~=J.povShotAt then
if J.povShotAt~=nil then
if J.objL~=nil and OF.util.asks(OF.arms,"akimbo_left")and OF.arms.akimbo_left(b_)then
J.kickL=1
else
J.kick=1
end
end
J.povShotAt=at
end
elseif b_==nil then
J.povShotAt=nil
end
shooter.sync_gloves(m,J.live)
m=mw
if not J.live then
J.lastShape,J.kick,J.bob=nil,0,0
local lM=OF.wpnanim~=nil and OF.wpnanim.fp_pose or nil
if lM~=nil then lM.hide=false end
if J.objL~=nil then
if shooter.still_ours(J.objL,shooter.VIEWMODEL,J.model)then
OF.util.optional("obj_mark_for_deletion",nil,J.objL)
end
J.objL,shooter.pairLeft=nil,nil
end
return false
end
shooter.view_animate(m,J.shape)
local row,fM=shooter.model_spec(J.shape)
local model=fM or E_MODEL_METAL_BOX
if J.obj~=nil and J.model~=model
and shooter.still_ours(J.obj,shooter.VIEWMODEL,J.model)then
OF.util.optional("obj_mark_for_deletion",nil,J.obj)
J.obj=nil
end
J.row=row
if J.obj==nil or J.model~=model
or not shooter.still_ours(J.obj,shooter.VIEWMODEL,model)then
J.obj=OF.slots.spawn_non_sync(shooter.VIEWMODEL,
model,m.pos.x,m.pos.y,m.pos.z,nil)
shooter.mark_ours(J.obj,model)
J.model=model
J.scaled=nil
end
J.camo=OF.util.asks(OF.arms,"upgraded_of")and OF.arms.upgraded_of(b_ or 0)or false
local pair=row~=nil and OF.util.asks(OF.arms,"pair_of")and OF.arms.pair_of(J.shape)
local hS=J.objL~=nil and shooter.still_ours(J.objL,shooter.VIEWMODEL,model)
if pair and not hS then
J.objL=OF.slots.spawn_non_sync(shooter.VIEWMODEL,
model,m.pos.x,m.pos.y,m.pos.z,nil)
shooter.mark_ours(J.objL,model)
elseif not pair and J.objL~=nil then
if hS then OF.util.optional("obj_mark_for_deletion",nil,J.objL)end
J.objL=nil
shooter.pairLeft=nil
end
return J.obj~=nil
end
function shooter.view_animate(m,shape)
local A=shooter.VIEW_ANIM
if J.lastShape~=shape then
J.raise=J.lastShape~=nil and 1 or J.raise
J.lastShape=shape
end
J.raise=math.max(0,J.raise-1/A.raiseFrames)
J.kick=J.kick*A.kickFade
if J.kick<0.02 then J.kick=0 end
J.kickL=(J.kickL or 0)*A.kickFade
if J.kickL<0.02 then J.kickL=0 end
local speed=0
if m~=nil and(m.action&ACT_FLAG_AIR)==0 then
speed=math.min(math.abs(m.forwardVel or 0),48)
end
J.bob=J.bob+(speed/32-J.bob)*0.2
J.phase=(J.phase+A.bobRate*speed)%(2*math.pi)
return J.raise,J.kick,J.bob
end
function shooter.view_obj()
return J.obj,J.raise,J.kick,J.bob
end
function shooter.view_kick()
if J.objL~=nil and OF.util.asks(OF.arms,"akimbo_left")and OF.arms.akimbo_left(0)then
J.kickL=1
else
J.kick=1
end
return J.live
end
function shooter.fps_tip_world()
if not a0.ok or not J.live then return nil end
if shooter.pairLeft~=nil and J.tipL~=nil and OF.util.asks(OF.arms,"akimbo_left")
and OF.arms.akimbo_left(0)then
return J.tipL.x,J.tipL.y,J.tipL.z
end
return a0.x,a0.y,a0.z
end
end
shooter.DEATH={drop=0.84,fall=15,bounce=4,roll=0x1C00,pitch=0x1200,
flash=10,fadeFrom=18,fadeTo=55,fadeMost=215}
shooter.DEATH_GUN={y=0.55,x=0.06,pitch=40}
do
local hu={}
local dv={at=nil,rollSign=1,pitch0=0,held=nil,share=0}
function shooter.death_share()
return dv.at~=nil and dv.share or 0
end
local function eA(u)
if u<1 then return u*u end
return 1
end
local function aV(m)
local A=OF.arms
local e5=(type(A)=="table"and type(A.state)=="table")and A.state.dirs or nil
local d=e5~=nil and e5[#e5]or nil
if d~=nil and d.x~=nil and m.pos~=nil and O()-(d.at or-999)<=45 then
local dx,dz=d.x-m.pos.x,d.z-m.pos.z
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local lF,lG=dG(yaw),dF(yaw)
return dx*lF+dz*lG>=0
end
return((m.playerIndex or 0)+O())%2==0
end
shooter.shot_from_front=aV
function shooter.death_fall(m)
if m==nil or m.playerIndex~=0 then return false end
if type(ACT_STANDING_DEATH)~="number"or m.action~=ACT_STANDING_DEATH then return false end
if(m.actionTimer or 0)>1 or not OF.gamemodes.is_running()then return false end
if shooter.weapon_of(0)==nil and not(OF.util.asks(OF.arms,"live")and OF.arms.live())then
return false
end
local to=aV(m)and ACT_DEATH_ON_BACK or ACT_DEATH_ON_STOMACH
if type(to)~="number"then return false end
set_mario_action(m,to,0)
return true
end
local function bq()
local iX=gFirstPersonCamera
if dv.held~=nil and iX~=nil then
OF.util.look_free("shooterDeath")
iX.forceRoll=dv.held.roll
iX.pitch=dv.pitch0
end
if gLakituState~=nil then gLakituState.roll=0 end
dv.held,dv.at,dv.share=nil,nil,0
end
function shooter.death_step()
local m=gMarioStates[0]
if m==nil then return false end
shooter.death_fall(m)
local fN=gFirstPersonCamera
local hv=shooter.death_action(m)
local inside=fN~=nil and fN.enabled==true and OF.gamemodes.is_running()
and(shooter.weapon_of(0)~=nil or dv.at~=nil)
if not(hv and inside)then
if dv.at~=nil then bq()end
return false
end
local D=shooter.DEATH
local now=O()
if dv.at==nil then
dv.at=now
dv.rollSign=aV(m)and-1 or 1
dv.pitch0=fN.pitch or 0
dv.held={roll=fN.forceRoll==true}
end
local t=now-dv.at
local u=math.min(1,t/D.fall)
local share=eA(u)
if t>D.fall and t<=D.fall+D.bounce then
share=1-0.06*math.sin((t-D.fall)/D.bounce*math.pi)
end
dv.share=share
OF.util.look_hold("shooterDeath",false,true)
fN.forceRoll=false
local eB=math.min(1,t/(D.fall+D.bounce))
eB=1-(1-eB)*(1-eB)
fN.pitch=math.floor(dv.pitch0+(D.pitch-dv.pitch0)*eB)
if gLakituState~=nil then gLakituState.roll=math.floor(dv.rollSign*D.roll*eB)end
return true
end
function shooter.death_forget()
if dv.at==nil and dv.held==nil then return false end
bq()
return true
end
function shooter.draw_death()
if dv.at==nil or OF.hud==nil then return false end
if not OF.gamemodes.is_running()then bq()return false end
if not shooter.death_action(gMarioStates[0])then bq()return false end
local D=shooter.DEATH
local t=O()-dv.at
local sw,sh=OF.hud.screen()
if t<D.flash then
OF.hud.rect(0,0,sw,sh,"bad",110*(1-t/D.flash))
end
if t>D.fadeFrom then
local k=math.min(1,(t-D.fadeFrom)/(D.fadeTo-D.fadeFrom))
OF.hud.rect(0,0,sw,sh,"shade",D.fadeMost*k*k)
end
return true
end
end
shooter.DROP={gravity=2.4,out=5,up=8,reach=100,tall=120,
stay=900,settle=8,claimKeep=90}
do
local av={}
local e6,a2=0,false
local fz={}
local aF=nil
local function eC(iY)
local sync=gPlayerSyncTable[iY]
local text=sync~=nil and sync.ofGunDrop or""
if type(text)~="string"then return nil end
local n,key,j_,hw=string.match(text,"^(%d+) (%S+) (%d+) (%d+)$")
if n==nil then return nil end
return{n=tonumber(n),key=key,mag=tonumber(j_),spare=tonumber(hw)}
end
function shooter.announce_drop(shape)
if a2 or shape==nil then return false end
a2=true
e6=(e6%9000)+1
local hT,fB=0,0
if OF.util.asks(OF.arms,"ammo_now")then hT,fB=OF.arms.ammo_now()end
OF.util.publish_row(0,"ofGunDrop",string.format("%.0f %s %.0f %.0f",e6,shape,
math.floor(hT),math.floor(fB)))
return true
end
function shooter.reset_drop_announce()a2=false end
local function remove(d)
if d.o~=nil then
if OF.util.owns(d.o)then OF.util.optional("obj_mark_for_deletion",nil,d.o)end
d.o=nil
end
end
function shooter.gun_in_reach()
local m=gMarioStates[0]
if m==nil or m.pos==nil or shooter.death_action(m)or not OF.util.can_play(0)then return nil end
if not OF.util.asks(OF.arms,"take_up")or not OF.arms.on()then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local lH=shooter.DROP
for gT,d in pairs(av)do
local o=d.o
if gT~=0 and o~=nil and d.down and not d.taken and d.n~=nil then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<=lH.reach*lH.reach and math.abs(m.pos.y-o.oPosY)<=lH.tall then
return gT,d
end
end
end
return nil
end
local function ct(iZ,d)
local j0=gNetworkPlayers[iZ]
if j0==nil then return nil end
return string.format("%.0f %.0f",j0.globalIndex,d.n)
end
local function ed()
for i_,d in pairs(av)do
if d.n~=nil and not d.taken then
local want=ct(i_,d)
for i=0,MAX_PLAYERS-1 do
local j1=gNetworkPlayers[i]
if j1~=nil and j1.connected and OF.groups.same(i)and gPlayerSyncTable[i].ofGunTake==want then
d.taken=true
remove(d)
break
end
end
end
end
end
local function gU()
if aF==nil then return end
local now=O()
if not aF.done and now-aF.at>=shooter.DROP.settle then
aF.done=true
local mine,eD=network_global_index_from_local(0),true
for i=1,MAX_PLAYERS-1 do
local i0=gNetworkPlayers[i]
if i0~=nil and i0.connected and OF.groups.same(i)and gPlayerSyncTable[i].ofGunTake==aF.text
and i0.globalIndex<mine then eD=false end
end
local m=gMarioStates[0]
if eD and m~=nil and not shooter.death_action(m)
and OF.util.asks(OF.arms,"take_dropped")then
local did=OF.arms.take_dropped(aF.key,aF.rounds)
local gV=did and OF.util.asks(OF.arms,"name_of")and OF.arms.name_of(aF.key)or nil
if gV~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("Picked up the @",gV),"info",2)
end
end
end
if now-aF.at>=shooter.DROP.claimKeep then
OF.util.publish_row(0,"ofGunTake","")
aF=nil
end
end
function shooter.tend_drops()
local now=O()
for ee,d in pairs(av)do
local j2=gNetworkPlayers[ee]
local o=d.o
if d.taken or o==nil or not shooter.still_ours(o,id_bhvStaticObject,d.model)
or j2==nil or not j2.connected or now-d.born>shooter.DROP.stay then
remove(d)
av[ee]=nil
else
if d.n==nil then
local r=eC(ee)
if r~=nil and r.n~=d.n0 then d.n,d.row,fz[ee]=r.n,r,r.n end
end
if not d.down then
d.vy=d.vy-shooter.DROP.gravity
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+d.vx,o.oPosY+d.vy,o.oPosZ+d.vz
if o.oPosY<=d.floor then o.oPosY,d.down=d.floor,true end
end
o.oFaceAngleYaw,o.oMoveAngleYaw=d.yaw,d.yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0x4000
end
end
ed()
gU()
if aF==nil then
local m=gMarioStates[0]
local gW,d=shooter.gun_in_reach()
if gW~=nil and m~=nil and OF.util.asks(OF.arms,"pad_edge")
and OF.arms.pad_edge(bz)and d.row~=nil then
local text=ct(gW,d)
if text~=nil then
aF={text=text,at=now,key=d.row.key,
rounds=(d.row.mag or 0)+(d.row.spare or 0)}
OF.util.publish_row(0,"ofGunTake",text)
end
end
end
end
function shooter.draw_gun_prompt()
local i1,d=shooter.gun_in_reach()
if i1==nil or d.row==nil or aF~=nil or OF.util.menu_has_screen()then return false end
local gX=OF.hud
if gX==nil or type(gX.prompt)~="function"then return false end
local name=OF.util.asks(OF.arms,"name_of")and OF.arms.name_of(d.row.key)or nil
gX.prompt("use",OF.lang.fill("Pick up @",name or OF.lang.t("weapon")),nil,{tone="target"})
return true
end
function shooter.drop_the_gun(cG,m,i2,i3,j3,shape)
local d=av[cG]
if d~=nil and not d.released then return true end
if i2==nil or type(id_bhvStaticObject)~="number"then return false end
if d~=nil then remove(d)av[cG]=nil end
local row,fO=shooter.model_spec(shape)
local model=fO or E_MODEL_METAL_BOX
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,i2,i3,j3,nil)
if o==nil then return false end
shooter.mark_ours(o,model)
if OF.util.asks(OF.replay,"track")then OF.replay.track(o,model,true)end
if row~=nil then
local k=shooter.MODEL_SCALE*shooter.hold_of(shape).k
OF.util.optional("obj_scale_xyz",nil,o,k,k,k)
else
local spec=shooter.SHAPES[shape]
OF.util.optional("obj_scale_xyz",nil,o,spec.thick,spec.thick,spec.long)
end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local side=(cG%2==0)and 0x4000 or-0x4000
local cu=OF.util.optional("find_floor_height",nil,i2,i3+80,j3)
if type(cu)~="number"or cu<i3-600 then cu=m.pos.y end
local before=eC(cG)
local n0=(before~=nil and fz[cG]==before.n)and before.n or-1
av[cG]={o=o,model=model,vx=dG(yaw+side)*shooter.DROP.out*0.5+dG(yaw)*shooter.DROP.out*0.5,
vy=shooter.DROP.up,vz=dF(yaw+side)*shooter.DROP.out*0.5+dF(yaw)*shooter.DROP.out*0.5,
yaw=yaw,floor=cu+4,down=false,born=O(),
n0=n0,released=false}
return true
end
function shooter.pick_the_gun_up(gY)
local d=av[gY]
if d~=nil then d.released=true end
if gY==0 then a2=false end
return d~=nil
end
function shooter.dropped_gun(i4)
local d=av[i4]
return d~=nil and d.o or nil,d
end
function shooter.forget_dropped()
for _,d in pairs(av)do remove(d)end
av={}
aF=nil
a2=false
return true
end
end
shooter.DIM_WATCH=10
do
local cZ=0
function shooter.in_plain_play(m)
if m==nil or(m.health or 0)<=0xFF or shooter.dying(m)then return false end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then return false end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then return false end
if OF.util.menu_has_screen()then return false end
return true
end
function shooter.dim_watch()
local m=gMarioStates[0]
if not shooter.in_plain_play(m)then cZ=0 return false end
cZ=cZ+1
if cZ<shooter.DIM_WATCH then return false end
local eE=nil
if shooter.death_forget()then eE="death fade"end
local lI=OF.wpnanim~=nil and OF.wpnanim.fp_pose or nil
if lI~=nil and lI.hide and not shooter.view_live()then
lI.hide=false
eE="scope"
end
if eE~=nil then
shooter.dimWatchLet=(shooter.dimWatchLet or 0)+1
OF.util.optional("log_to_console",nil,"Oldfart dim watch: let go of a leftover "..eE)
end
return eE~=nil
end
end
OF.gamemodes.hook(nil,HOOK_UPDATE,function()
shooter.fps_weapon_sync()
shooter.death_step()
shooter.dim_watch()
shooter.tend_drops()
end)
function shooter.draw_stamina()
local st=OF.moves~=nil and OF.moves.codState or nil
if st==nil or st.share==nil or st.share>=1 then return false end
if not OF.gamemodes.is_running()or shooter.weapon_of(0)==nil then return false end
if OF.util.menu_has_screen()then return false end
local dD=OF.hud
if dD==nil or type(dD.prompt)~="function"then return false end
local other=dD.state~=nil and dD.state.prompt or nil
if other~=nil and other.action~="sprint"and dD.now()-(other.at or-100)<=1 then return false end
dD.prompt("sprint",st.spent and OF.lang.t("Out of breath")or OF.lang.t("Sprint"),st.share,
{tone=st.spent and"bad"or"target"})
return true
end
function shooter.draw_scope()
local W=OF.wpnanim
if W==nil or W.fp_pose==nil or not W.fp_pose.hide or not(shooter.fps_on()or shooter.fps_pov()~=nil)then
return false
end
if OF.util.asks(shooter,"view_live")and not shooter.view_live()then return false end
local br=OF.hud
if br==nil or type(br.scope_mask)~="function"or type(br.screen)~="function"then return false end
local w,h=br.screen()
local eF,eG,r=w/2,h/2,h*0.46
if type(br.scope_frame)=="function"then eF,eG,r=br.scope_frame(w,h,0.46)end
br.scope_mask(eF,eG,r,"shade",255)
br.rect(eF-r,eG-1,2*r,2,"shade",255)
br.rect(eF-1,eG-r,2,2*r,"shade",255)
br.rect(eF-r,eG-3,r*0.45,6,"shade",255)
br.rect(eF+r*0.55,eG-3,r*0.45,6,"shade",255)
br.rect(eF-3,eG+r*0.55,6,r*0.45,"shade",255)
if type(br.arc)=="function"then br.arc(eF,eG,r-1,1,3,"shade",200,96)end
return true
end
local function dq()
shooter.fps_calibrate()
shooter.draw_tally()
shooter.draw_controls()
shooter.draw_stamina()
shooter.draw_gun_prompt()
shooter.draw_scope()
shooter.draw_death()
end
OF.gamemodes.hook(nil,HOOK_ON_HUD_RENDER,dq)
local function cV()
shooter.fps_calibrate()
shooter.draw_scope()
end
hook_event(HOOK_ON_HUD_RENDER,shooter.free_only(cV),{group="FREE"})
function shooter.watch_the_bolt()
local e7=0
if OF.util.asks(OF.cheats,"rifle_cooldown")then
e7=OF.cheats.rifle_cooldown()
end
local hA=e7>0 and b1<=0
b1=e7
return hA
end
local ef=4
local cO=3000
local bL=3
local cv=nil
local aK=cO
local aP=false
function shooter.mark_world(j4,j5,j6,dx,dy,dz,reach)
if type(j4)~="number"or type(j5)~="number"
or type(j6)~="number"then
return nil
end
if type(dx)~="number"or type(dy)~="number"
or type(dz)~="number"then
return nil
end
if type(reach)~="number"or reach<=0 then return nil end
return{x=j4+dx*reach,y=j5+dy*reach,z=j6+dz*reach}
end
function shooter.mark_reach(j7,j8,j9,dx,dy,dz)
local now=O()
if cv~=nil and now>=cv and now-cv<ef then
return aK,aP
end
cv=now
aK,aP=cO,false
if not OF.util.asks(OF.cheats,"rifle_target")then
return aK,aP
end
local hit,along=OF.cheats.rifle_target(j7,j8,j9,dx,dy,dz)
if hit~=nil and type(along)=="number"and along>0 then
aK,aP=along,true
return aK,aP
end
if OF.util.asks(OF.cheats,"shot_reaches")then
local gZ=OF.cheats.shot_reaches(j7,j8,j9,dx,dy,dz,nil)
if type(gZ)=="number"and gZ>0 then aK=gZ end
end
return aK,aP
end
function shooter.crosshair_world(i5,ka,kb)
if not shooter.kit_here()then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if not OF.util.can_play(0)then return nil end
if not OF.util.asks(OF.cheats,"rifle_is_aimed")then return nil end
if not OF.cheats.rifle_is_aimed()then return nil end
if not OF.util.asks(OF.util,"view_axis")then return nil end
local i6,kc,kd,dx,dy,dz=OF.util.view_axis()
if i6==nil then return nil end
local reach,g_=shooter.mark_reach(i6,kc,kd,dx,dy,dz)
if type(i5)~="number"then i5,ka,kb=i6,kc,kd end
return shooter.mark_world(i5,ka,kb,dx,dy,dz,reach),g_
end
function shooter.draw_crosshair(lJ,lK,lL)
if djui_hud_render_rect==nil or djui_hud_set_color==nil then
return false
end
if OF.util.asks(OF.wpnanim,"ads_hides_cross")and OF.wpnanim.ads_hides_cross()then return false end
local at,g0=shooter.crosshair_world(lJ,lK,lL)
if at==nil then return false end
if not OF.util.asks(OF.util,"world_screen")then return false end
local out={x=0,y=0,z=0}
if not OF.util.world_screen(at,out)then return false end
local i7=OF.util.asks(OF.cheats,"rifle_cooldown")
and OF.cheats.rifle_cooldown()>0
local red,green,e8=255,255,255
if i7 then
red,green,e8=230,90,70
elseif g0 then
red,green,e8=90,255,90
end
djui_hud_set_color(red,green,e8,215)
djui_hud_render_rect(out.x-bL/2,out.y-bL/2,
bL,bL)
return true
end
local cP=300
local function ce(m)
if not(OF.util.asks(OF.cheats,"rifle_is_aimed")
and OF.cheats.rifle_is_aimed())then
return false
end
local eH=gLakituState
if eH==nil or eH.pos==nil or m.marioBodyState==nil then
return false
end
local dx=eH.pos.x-m.pos.x
local dy=eH.pos.y-m.pos.y
local dz=eH.pos.z-m.pos.z
if dx*dx+dy*dy+dz*dz>=cP*cP then return false end
m.marioBodyState.modelState=
(m.marioBodyState.modelState or 0)|MODEL_STATE_NOISE_ALPHA
return true
end
local eI=0.75
function shooter.shot_feedback(m)
OF.gamemodes.round_sound(SOUND_OBJ_SNUFIT_SHOOT)
OF.util.optional("set_camera_shake_from_point",nil,
SHAKE_POS_BOWLING_BALL,m.pos.x,m.pos.y,m.pos.z)
end
function shooter.kit_controls(owner,e9)
local here=OF.gamemodes.current()==owner and shooter.kit_here()
local dE=owner~=nil and OF.input~=nil and type(OF.input.SPACE_JUMP_MODES)=="table"
and OF.input.SPACE_JUMP_MODES[owner.key]==true
local g1=here and bS()
local g2=here and(aR()or ak())
local dg="Jump"
if dE and OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set()=="kbm"then
dg="Jump - the middle mouse button pauses"
end
local list={{dE and"spacejump"or"jump",dg},
{"shoot",e9 or"Fire - from the hip too"},
{"ads",g2 and"Aim down the sights - throws too"or"Aim down the sights"},
{"crouch","Crouch - hold: prone"}}
if g1 or owner==nil or not here then list[#list+1]={"sprint","Sprint (hold, on the run)"}end
if OF.gamemodes.current()==owner and OF.util.asks(OF.arms,"on")and OF.arms.on()then
list[#list+1]={OF.arms.bind_action("swap"),"Switch weapon"}
list[#list+1]={OF.arms.bind_action("reload"),"Reload"}
end
if here and aR()then list[#list+1]={"grenade","Grenade - hold: farther"}end
if here and ak()then list[#list+1]={"flash","Flash bang - hold: farther"}end
local moves=owner~=nil and OF.util.asks(OF.shootmove,"mode_on")and OF.shootmove.mode_on(owner)
if moves and owner.knifeOff~=true then
list[#list+1]={"attack",(here and ak())and"Knife - tap"or"Knife"}
elseif not moves and(owner==nil or owner.may_attack==nil)and not(here and ak())then
list[#list+1]={"attack","Punch"}
end
return list
end
function mode.pauseControls()
return shooter.kit_controls(mode)
end
function mode.pauseRows()
if OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
function shooter.end_round_protection()
if OF.util.asks(OF.gamemodes,"end_protection")then OF.gamemodes.end_protection()end
end
function shooter.work_the_kit(m)
if ao then
local group=OF.util.action_group(m.action)
if group~=OF.util.action_group(ACT_GROUP_CUTSCENE)then
ao=false
m.invincTimer=cx
end
end
shooter.work_the_sprint(m)
ce(m)
local fC=shooter.watch_the_bolt()
if fC and OF.util.asks(OF.wpnanim,"kick")then OF.wpnanim.kick(0,shooter.weapon_of(0))end
if fC then
shooter.shot_feedback(m)
m.invincTimer=0
shooter.end_round_protection()
if OF.util.optional("mario_is_in_air_action",0,m)==0 then
m.forwardVel=(m.forwardVel or 0)*eI
end
end
shooter.throw_flash(m)
shooter.hear_the_grenades(m)
shooter.work_the_fuse(m)
return shooter.watch_the_air()
end
function mode.lobby_update()
local m=gMarioStates[0]
if m==nil then return end
if shooter.watch_the_bolt()then shooter.shot_feedback(m)end
end
function mode.may_attack(fa,g3)
local _=fa
local _v=g3
return false
end
function mode.update()
local m=gMarioStates[0]
if m==nil then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
shooter.work_the_kit(m)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
P.host(O())
local target=ap()
if OF.teams.in_play()then
local top=0
for _,i8 in ipairs(OF.teams.LIST)do
top=math.max(top,OF.teams.score(i8.key)or 0)
end
if top>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
end
return
end
local g4=OF.gamemodes.first_home(OF.gamemodes.with_role(ab),
function(entry)return bI(entry.localIndex)>=target end)
if g4~=nil then
OF.gamemodes.finish_home(g4,"@ won with @ kills.",
"@ players reached @ kills at once and share the win.",tostring(target))
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(ab)>=2
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
return
end
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(ab),
function(entry)return bI(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody landed a shot.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"Time - a draw at 1 kill."or"Time - a draw at @ kills."),nil,tostring(best))
else
OF.gamemodes.finish((best==1 and"@ won with 1 kill."or"@ won with @ kills."),names[1],names[1],
tostring(best))
end
end
function mode.terms()
local cH=OF.gamemodes.option_showing(mode.key,"loadout")
if cH~=nil and cH~="rifle"then
return OF.lang.fill("first to @ kills - @",
tostring(ap()),cH=="marksman"and"snipers only, 100 health"
or"five classes, 100 health")
end
if OF.gamemodes.option_showing(mode.key,"nade")=="none"then
return OF.lang.fill("first to @ kills - one shot, one kill, no grenades",
tostring(ap()))
end
return OF.lang.fill("first to @ kills - one shot, one kill",
tostring(ap()))
end
function shooter.kit_stop()
shooter.drop_the_rifles()
shooter.forget_dropped()
for at=#ah,1,-1 do
local g5=ah[at]
if shooter.still_ours(g5,id_bhvBobomb,E_MODEL_BLACK_BOBOMB)then
OF.util.optional("obj_mark_for_deletion",nil,g5)
end
ah[at]=nil
end
ag=nil
ad=-9999
aj=false
b1=0
ae=false
ao=false
bd=false
aa=nil
bH=false
end
function mode.cleanup()
shooter.kit_stop()
if OF.util.is_host()then
OF.util.publish(bC,nil)
OF.util.publish(ai,nil)
OF.util.publish(P.key,nil)
end
P.forget()
OF.util.publish_row(0,bG,nil)
return true
end
local bs,bM=120,8
function shooter.draw_throw_bar()
local share=shooter.charge_share()
if share==nil then share=shooter.nut_share()end
if share==nil then return false end
local m=gMarioStates[0]
if co(m)then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local x=djui_hud_get_screen_width()*0.5-bs*0.5
local y=djui_hud_get_screen_height()*0.86
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,bs,share,"target",OF.lang.t("Throw"),{h=bM})
return true
end
OF.util.round_plate(x-5,y-5,bs+10,bM+10)
OF.util.meter(x,y,bs,bM,share,
OF.util.gold(),{r=40,g=40,b=40})
return true
end
function shooter.kit_hud()
shooter.draw_crosshair()
shooter.draw_throw_bar()
if OF.util.asks(OF.warheads,"hud")then OF.warheads.hud()end
end
function mode.hud()
shooter.draw_crosshair()
shooter.draw_throw_bar()
if OF.util.asks(OF.warheads,"hud")then OF.warheads.hud()end
local eg=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if P.mine()then
eg("quad",OF.lang.t("Quad"),{prio=60,tone="target",
figure=math.ceil((P.mineUntil-O())/30)})
elseif P.on()then
local line=P.read(gGlobalSyncTable[P.key])
local g6=line and line.holder~=-1 and aW(line.holder)
if g6 and g6.np then
eg("quad",OF.lang.t("Quad taken"),{prio=50,tone="warn"})
end
end
if aR()and shooter.grenade_cooldown()>0 and shooter.charge_share()==nil then
eg("nade",OF.lang.t("No grenade"),{prio=20,tone="dim"})
end
end
function shooter.alive_pips(side)
local eh,total=0,0
for _,entry in ipairs(OF.gamemodes.participants())do
if OF.teams.of(entry.localIndex)==side then
total=total+1
local m=gMarioStates[entry.localIndex]
if OF.util.can_play(entry.localIndex)and m~=nil and not shooter.dying(m)
and not OF.gamemodes.is_out(entry.localIndex)then
eh=eh+1
end
end
end
return{alive=eh,total=total}
end
function shooter.with_pips(out)
if out==nil then return nil end
for _,side in ipairs({out.left,out.right})do
if side~=nil and OF.teams.find(side.key)~=nil then
side.pips=shooter.alive_pips(side.key)
end
end
return out
end
function mode.cluster()
return shooter.with_pips(OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,
ap()))
end
shooter.KIT_ROWS=ax
shooter.bolt_stop=bQ
function shooter.lend_kit(other)
if type(other)~="table"or other==mode then return end
if other.kitKeepsMaps~=true then
other.maps="surveyed"
other.surveyKeys=mode.surveyKeys
other.surveyOut=mode.surveyOut
end
if other.mapsFrom==mode.key then
other.roomsOut=mode.roomsOut
other.spreadOpening=mode.spreadOpening
end
other.cheatsGiven=other.cheatsGiven or{}
other.cheatsGiven.sniper=bQ
other.options=other.options or{}
for _,row in ipairs(other.options)do
if row==ax[1]then return end
end
for n=#ax,1,-1 do table.insert(other.options,1,ax[n])end
OF.gamemodes.options_changed()
if type(other.kit_lent)=="function"then pcall(other.kit_lent)end
if OF.gamemodes.attach_firstperson~=nil then OF.gamemodes.attach_firstperson(other)end
end
shooter.FP_GUARD=150
do
local b0,a3,cf=nil,0,false
local function fc()
local modes=OF.gamemodes
if modes==nil or not modes.is_running()then return false end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then
return false
end
local hU=modes.current()
return hU~=nil and modes.FIRSTPERSON_MODES~=nil and modes.FIRSTPERSON_MODES[hU.key]==true
end
local function cg()
local mods=OF.modifiers
return mods~=nil and type(mods.setting)=="function"and mods.setting("view","eyes",false)==true
end
function shooter.guard_first_person()
local hB=gFirstPersonCamera
if hB==nil then return false end
local fP=fc()
if fP then
cf,a3=true,0
return false
end
if cf then
cf,a3=false,shooter.FP_GUARD
end
if a3>0 then
a3=a3-1
local want=b0==true or cg()
if hB.enabled==true and not want then
if OF.util.asks(OF.modifiers,"wear_eyes")then OF.modifiers.wear_eyes(false)end
if hB.enabled==true then
OF.util.optional("set_first_person_enabled",nil,false)
end
if OF.util.asks(OF.modifiers,"ads_fov")then OF.modifiers.ads_fov(nil)end
return true
end
return false
end
b0=hB.enabled==true
return false
end
function shooter.fp_outside()
return b0
end
end
OF.gamemodes.hook(nil,HOOK_UPDATE,function()shooter.guard_first_person()end)
OF.shooter=shooter
if OF.gamemodes.BY_KEY~=nil then
for _,other in pairs(OF.gamemodes.BY_KEY)do
if type(other)=="table"and other.kitFrom=="shooter"then shooter.lend_kit(other)end
end
end
mode.target_now=ap
mode.contract={
syncKeys={"ofM_DmQuad","ofM_ShootAt","ofM_ShootTo"},
death="fake",
respawn="team",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Kills","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
{button="B",text="Flash bang"},
{button="X",text="Sprint"},
},
rules="Everybody against everybody (or side against side). Every kill scores; first to the count wins, on the clock the most kills.",
}
function mode.end_stat(key,i)
if key=="Kills"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
