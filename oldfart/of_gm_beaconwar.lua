local am=OF.bind("get_global_timer",0)
local G=OF.bwcore
local bz="beaconwar"
local J="fighter"
local ae="out"
local bs="ofM_BwBeacon"
local bI="ofM_BwItems"
local bO="ofM_BwBuff"
local bP="ofM_BwStat"
local bQ="ofM_BwSd"
local al,aq,aZ,bi="bwtake","bwhit","bwdie","bwgive"
local aK,a_,aV=240,-120,400
local a0,bj=170,220
local bJ,bK=20,9
local bt=20
local C={}
local H={}
local function X()
C.origin,C.texts,C.beacons,C.items,C.buffs,C.stats=nil,{},{},{},{},{}
C.died,C.diedAt,C.lastHitBy,C.lastHitAt,C.lastAction=false,-9999,nil,-9999,nil
C.askAt,C.hitAt,C.seenBroken,C.sdSaid,C.scoreSaid=-9999,-9999,{},false,nil
C.seenHp,C.seenShield,C.wardSaid={},{},-9999
end
X()
local function aa()
return am()or 0
end
local function R()
local cg=gNetworkPlayers[0]
return cg~=nil and cg.globalIndex or 0
end
local function aE(a1)
local ch=gNetworkPlayers[a1]
return ch~=nil and ch.globalIndex or nil
end
local function P()
return OF.gamemodes.since_start()or 0
end
local function O(b8)
return G.BASE_OF[b8 or""]
end
function G.origin()
if C.origin~=nil then return C.origin end
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
if here==nil then return nil end
local c=modes.surveyed(here,"bwCentre",true)
if c==nil then return nil end
C.origin={x=c.x or 0,z=c.z or 0,level=here.level,area=here.area or 1}
return C.origin
end
local function world(p)
local o=G.origin()
if o==nil or p==nil then return nil end
return{x=o.x+p.x,y=p.y,z=o.z+p.z,yaw=p.yaw,level=o.level,area=o.area}
end
local function aF()
local t=C.texts
local b,i,f,s=gGlobalSyncTable[bs],gGlobalSyncTable[bI],gGlobalSyncTable[bO],
gGlobalSyncTable[bP]
if b~=t.b then t.b,C.beacons=b,G.read_beacons(b)end
if i~=t.i then t.i,C.items=i,G.read_items(i)end
if f~=t.f then t.f,C.buffs=f,G.read_buffs(f)end
if s~=t.s then
t.s,C.stats=s,G.read_stats(s)
local mine=C.stats[R()]
if mine~=nil and mine.k~=C.scoreSaid then
C.scoreSaid=mine.k
OF.util.publish_row(0,"ofScore",mine.k)
end
end
end
local function T(b9)
local k=O(b9)
return k~=nil and C.beacons[k]or nil
end
function G.my_beacon_up()
local b=T(OF.teams.of(0))
return b~=nil and b.hp>0
end
local function aJ(av)
return OF.gamemodes.role(av)==J and OF.gamemodes.in_contention(av)
end
local function aw(key)
local n=0
for _,entry in ipairs(OF.teams.members(key))do
if aJ(entry.localIndex)then n=n+1 end
end
return n
end
local function N(force)
local st=H.st
if st==nil then return end
local b,i,f,s=G.pack_beacons(st),G.pack_items(st),G.pack_buffs(st),G.pack_stats(st)
if force or b~=H.b then H.b=b;OF.util.publish("ofM_BwBeacon",b)end
if force or i~=H.i then H.i=i;OF.util.publish("ofM_BwItems",i)end
if force or f~=H.f then H.f=f;OF.util.publish("ofM_BwBuff",f)end
if force or s~=H.s then H.s=s;OF.util.publish("ofM_BwStat",s)end
local sd=st.sd and 1 or 0
if force or sd~=H.sd then H.sd=sd;OF.util.publish("ofM_BwSd",sd)end
end
function G.seat_gone(ag,why)
local np=ag~=nil and gNetworkPlayers[ag]or nil
local ca=H.st
if(why=="disconnect"or why=="kick")and ca~=nil and np~=nil and type(np.globalIndex)=="number"then
ca.stat[np.globalIndex],ca.buff[np.globalIndex]=nil,nil
N(false)
end
return ag,why
end
function G.host_state_set(cm)H.st=cm end
local function a2()
local pick=tonumber(OF.gamemodes.option_now("sd")or"")or G.SD_CHOICES[1]
return pick*60
end
local function a3()
local sides={}
for _,cb in ipairs(OF.teams.LIST)do sides[#sides+1]=cb.key end
local ci=a2()
H.st=G.new(sides,{sd=ci,seed=(tonumber(gGlobalSyncTable.ofGmSeed)or 1)+7})
OF.gamemodes.set_round_clock(ci+G.SD_TAIL)
N(true)
end
local function a4(data)
local bR=data~=nil and data.ofp or"bw"
if not OF.util.is_host()then return nil end
if H.st==nil then OF.packet_refuse(bR,"no round state")return nil end
if OF.gamemodes.current()~=G.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
OF.packet_refuse(bR,"round not live")return nil
end
local ax,aL=OF.util.asked_by(data)
if aL==nil or ax==nil then return nil end
if aL~=data.g then OF.packet_refuse(bR,"sender not g")return nil end
return aL,ax
end
local function give(ay,bL)
if not OF.util.is_host()then return end
local kind=G.KIND[bL]
if kind==nil then return end
if ay==0 then
G.got(kind.index)
else
OF.util.send_to_player(ay,OF.packet_stamp({ofp=bi,k=kind.index}))
end
end
function G.host_take(g,ah,place)
if not aJ(ah)then return OF.packet_refuse(al,"not alive")end
local got,why=G.take(H.st,g,OF.teams.of(ah),place,P())
if got==nil then return OF.packet_refuse(al,why or"refused")end
give(ah,got)
N(false)
return true
end
function G.host_hit(g,az,k)
if not aJ(az)then return OF.packet_refuse(aq,"not alive")end
local cc,why=G.hit(H.st,g,OF.teams.of(az),k,P())
if cc==nil then return OF.packet_refuse(aq,why or"refused")end
N(false)
return true
end
function G.host_state()return H.st end
function G.host_died(g,aA,bA)
if H.st==nil then return false end
local li=OF.util.local_from_global(g)
local aM=li~=nil and OF.teams.of(li)or nil
if aM~=nil and G.BASE_OF[aM]~=nil and not G.beacon_up(H.st,aM)then
bA=true
if OF.gamemodes.role(li)==J then OF.gamemodes.set_role(li,ae)end
end
local b7=type(aA)=="number"and OF.util.local_from_global(aA)or nil
if aM~=nil and b7~=nil and OF.teams.of(b7)==aM then aA=nil end
G.died(H.st,g,aA,bA)
N(false)
return true
end
OF.packet_kind(al,{round=true,fields={g="gi",s="int"}},function(data)
local g,cn=a4(data)
if g~=nil then G.host_take(g,cn,data.s)end
end)
OF.packet_kind(aq,{round=true,fields={g="gi",b="int"}},function(data)
local g,co=a4(data)
if g~=nil then G.host_hit(g,co,data.b)end
end)
OF.packet_kind(aZ,{round=true,fields={g="gi",k="int",f="int"}},function(data)
local g=a4(data)
if g~=nil then G.host_died(g,(data.k>=0 and data.k<16)and data.k or nil,data.f==1)end
end)
OF.packet_kind(bi,{round=true,fields={k="int"}},function(data)
if not OF.util.from_host_effect(data)then return end
if OF.gamemodes.current()~=G.mode then return end
G.got(data.k)
end)
local function bS(kind,fields)
fields.ofp,fields.g=kind,R()
if OF.util.is_host()then
if H.st==nil then return false end
if kind==al then return G.host_take(fields.g,0,fields.s)end
if kind==aq then return G.host_hit(fields.g,0,fields.b)end
if kind==aZ then return G.host_died(fields.g,fields.k>=0 and fields.k or nil,fields.f==1)end
return false
end
return OF.util.send_to_host(OF.packet_stamp(fields))
end
local function ab(text,cd,value)
if OF.util.asks(OF.notify,"show")then OF.notify.show(text,cd or"info",3,value)end
end
function G.got(index)
local kind=G.KINDS[tonumber(index)or 0]
if kind==nil then return end
if kind.key=="heart"then
local m=gMarioStates[0]
if m~=nil and(m.health or 0)>0xFF then
m.health,m.hurtCounter=0x880,0
end
end
OF.gamemodes.cue("good")
if kind.key=="heart"then
ab("Heart - full health","good")
elseif kind.key=="anchor"then
ab("Anchor - hits barely move you for @ s","good",tostring(kind.secs))
elseif kind.key=="fury"then
ab("Fury - your hits throw further for @ s","good",tostring(kind.secs))
else
ab("Ward - your beacon takes a shield","good")
end
end
local aG=ACT_FLAG_ATTACKING or 0x00800000
local KB={}
for _,a in ipairs({ACT_BACKWARD_GROUND_KB,ACT_FORWARD_GROUND_KB,ACT_HARD_BACKWARD_GROUND_KB,
ACT_HARD_FORWARD_GROUND_KB,ACT_SOFT_BACKWARD_GROUND_KB,ACT_SOFT_FORWARD_GROUND_KB,ACT_BACKWARD_AIR_KB,
ACT_FORWARD_AIR_KB,ACT_HARD_BACKWARD_AIR_KB,ACT_HARD_FORWARD_AIR_KB})do
if a~=nil then KB[a]=true end
end
G.KB_ACTIONS=KB
G.DEATH_ACTIONS={}
for _,a in ipairs({ACT_DEATH_ON_BACK,ACT_DEATH_ON_STOMACH,ACT_STANDING_DEATH,ACT_QUICKSAND_DEATH,
ACT_ELECTROCUTION,ACT_SUFFOCATION,ACT_DROWNING,ACT_WATER_DEATH,ACT_BUBBLED})do
if a~=nil then G.DEATH_ACTIONS[a]=true end
end
local function bu(a,b)
local dx,dz=a.x-b.x,a.z-b.z
return math.sqrt(dx*dx+dz*dz)
end
local function bM(m,now)
if C.lastHitBy~=nil and now-C.lastHitAt<=bt then return C.lastHitBy end
local best,bB=nil,450
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local i=entry.localIndex
local cj,o=gNetworkPlayers[i],gMarioStates[i]
if i~=0 and cj~=nil and o~=nil and not OF.teams.same(0,i)
and OF.util.has_flag(o.action or 0,aG)then
local d=bu(o.pos,m.pos)
if d<bB then best,bB=cj.globalIndex,d end
end
end
return best
end
local function aN(m,now)
local g=bM(m,now)
local bT=P()
local f=1
if g~=nil and G.buffed(C.buffs,g,"fury",bT)then f=f*G.FURY_THROW end
if G.buffed(C.buffs,R(),"anchor",bT)then f=f*G.ANCHOR_THROW end
if f~=1 then
m.forwardVel=m.forwardVel*f
if f>1 and m.vel~=nil then m.vel.y=math.max(m.vel.y,0)+12*(f-1)end
end
if g~=nil then C.lastHitBy,C.lastHitAt=g,now end
end
local aO=150
function G.ward_refusal(aP)
if aP==nil or aP.hp<=0 then return"Ward - your beacon is broken, it cannot take a shield"end
if(aP.shield or 0)>=G.SHIELD_MOST then return"Ward - your beacon's shield is already full"end
return nil
end
local function aH(m,now)
if now-C.askAt<bJ then return end
for i,place in ipairs(G.PLACES)do
if C.items[i]~=nil then
local at=world(place)
if at~=nil and bu(at,m.pos)<a0 and math.abs(m.pos.y-at.y)<bj then
C.askAt=now
local why=C.items[i]=="ward"and G.ward_refusal(T(OF.teams.of(0)))or nil
if why~=nil then
if now-C.wardSaid>=aO then
C.wardSaid=now
ab(why,"warn")
end
return
end
bS(al,{s=i})
return
end
end
end
end
local function aI(m,now)
if not OF.util.has_flag(m.action or 0,aG)then return end
if now-C.hitAt<bK then return end
local mine=O(OF.teams.of(0))
for k,b in pairs(C.beacons)do
if k~=mine and b.hp>0 then
local at=world(G.beacon_at(k))
if at~=nil and bu(at,m.pos)<aK and m.pos.y-at.y>a_
and m.pos.y-at.y<aV then
C.hitAt=now
bS(aq,{b=k})
return
end
end
end
end
local function bN()
OF.gamemodes.set_role(0,ae)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
function G.on_my_death()
if C.died then return end
if OF.gamemodes.role(0)~=J or not OF.util.can_play(0)then return end
C.died=true
local now=aa()
C.diedAt=now
local bk=-1
if C.lastHitBy~=nil and now-C.lastHitAt<=G.CREDIT*30 then bk=C.lastHitBy end
local bC=not G.my_beacon_up()
bS(aZ,{k=bk,f=bC and 1 or 0})
C.lastHitBy=nil
if bC then
bN()
G.lastCause="Your beacon was gone - that was your last life"
else
G.lastCause=nil
end
end
OF.gamemodes.hook(bz,HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=G.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.on_my_death()
end)
OF.gamemodes.hook(bz,HOOK_ON_PVP_ATTACK,function(aQ,bl)
if aQ==nil or bl==nil or bl.playerIndex~=0 then return end
if OF.gamemodes.current()~=G.mode then return end
local g=aE(aQ.playerIndex)
if g~=nil then C.lastHitBy,C.lastHitAt=g,aa()end
end)
G.ORE={red="of_blk_oreruby_geo",blue="of_blk_oresapphire_geo",green="of_blk_oreemerald_geo",
yellow="of_blk_oregold_geo"}
local aD={}
local function bn(a5)
if aD[a5]==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.ORE[a5]or"")
local ck=id==nil or id==(E_MODEL_ERROR_MODEL or-1)
aD[a5]=ck and(E_MODEL_STAR or 0)or id
end
return aD[a5]
end
G.ITEM_MODEL={heart=E_MODEL_HEART,anchor=E_MODEL_MARIOS_METAL_CAP,fury=E_MODEL_BOWLING_BALL,
ward=E_MODEL_STAR}
local a6={heart=1.6,anchor=2.0,fury=0.7,ward=1.2}
local function ao(o,s)
if o~=nil and OF.util.binding("obj_scale")~=nil then obj_scale(o,s)end
end
local aR=1.3
local ai=nil
local function aW()
if ai==nil then
ai=OF.util.optional("smlua_collision_util_get",nil,"of_ak_box_col")or false
end
return ai or nil
end
local function aX(o)
if o==nil then return end
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
o.oCollisionDistance,o.oDrawingDistance=1200,20000
end
local function aY(o)
if o==nil or o.activeFlags==0 then return end
local mesh=aW()
if mesh==nil then return end
o.collisionData=mesh
OF.util.optional("load_object_collision_model",nil)
end
G.BEACON_BHV=nil
if type(hook_behavior)=="function"then
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE or 9,false,aX,aY,
"of beacon war beacon")
if ok then G.BEACON_BHV=id end
end
local function aS(k,b,core)
local hp,bo=b.hp,b.shield or 0
local bD,bp=C.seenHp[k],C.seenShield[k]
C.seenHp[k],C.seenShield[k]=hp,bo
if bD==nil or core==nil then return end
if(hp<bD or bo<(bp or 0))and OF.util.asks(OF.looks,"flash")then
OF.looks.flash(core)
end
end
local function a7(now)
local modes=OF.gamemodes
for k=0,3 do
local bU,b=G.SIDE_AT[k],C.beacons[k]
if b~=nil and b.hp>0 then
local at=world(G.beacon_at(k))
local core=at~=nil and modes.show_token("bwBeacon"..k,bn(bU),
{x=at.x,y=at.y,z=at.z},0x180,G.BEACON_BHV)or nil
ao(core,aR)
aS(k,b,core)
if at~=nil then modes.team_flag("bwFlag"..k,{x=at.x,y=at.y+380,z=at.z},bU)end
if b.shield>0 and at~=nil then
ao(modes.show_token("bwShield"..k,E_MODEL_BUBBLE or E_MODEL_STAR,
{x=at.x,y=at.y-20,z=at.z},0x80),5.5)
else
modes.hide_token("bwShield"..k)
end
else
C.seenHp[k],C.seenShield[k]=nil,nil
modes.hide_token("bwBeacon"..k)
modes.hide_token("bwFlag"..k)
modes.hide_token("bwShield"..k)
end
end
for i,place in ipairs(G.PLACES)do
local kind=C.items[i]
local at=world(place)
if kind~=nil and at~=nil then
local o=modes.show_token("bwItem"..i,G.ITEM_MODEL[kind]or E_MODEL_STAR,
{x=at.x,y=at.y+80+18*math.sin((now+i*13)/18),z=at.z},0x300)
ao(o,a6[kind]or 1)
if o~=nil then o.oOpacity=255 end
else
modes.hide_token("bwItem"..i)
end
end
end
local function bq()
for k,b in pairs(C.beacons)do
if b.hp<=0 and not C.seenBroken[k]then
C.seenBroken[k]=true
local bV=G.SIDE_AT[k]
local name=OF.teams.side_name(bV)
if bV==OF.teams.of(0)then
OF.gamemodes.cue("bad")
if b.by~="crumbled"then
ab("Your beacon is broken - your next death is your last","bad")
end
elseif type(b.by)=="number"then
OF.gamemodes.cue("good")
ab("@'s beacon is broken","warn",name)
end
end
end
if(tonumber(gGlobalSyncTable[bQ])or 0)==1 and not C.sdSaid then
C.sdSaid=true
ab("Sudden death - every beacon crumbles","bad")
end
end
local mode={
key="beaconwar",
name="Beacon War",
blurb="throw the other sides off the sky islands - break their beacon and they stop coming back",
blurbTeams="throw the other sides off the sky islands - break their beacon and they stop coming back",
how="Two to four sides, a base island each, a beacon in every base's shrine.\n"
.."Fight with Mario's own moves - hits throw far, the void below is death.\n"
.."While your beacon stands, you come back at your base.\n"
.."Punch, kick or dive into an enemy beacon: its side is out on its next death.\n"
.."Side islands and the plateau grow pickups: Heart, Anchor, Fury, Ward.\n"
.."At sudden death every beacon crumbles. The last side standing wins.",
aims={[J]="Break the other beacons and throw their players into the void."},
minPlayers=2,
sidesFrom=2,
teams="always",
symmetric=true,
fourSides=true,
sidesStages={halcyon=4},
maps={},
resultsBy="survival",
tagHealth=true,
tagRule="team",
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_PVP,knockback=60}},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=G.SD_CHOICES[1]*60+G.SD_TAIL,
contract={
syncKeys={"ofM_BwBeacon","ofM_BwItems","ofM_BwBuff","ofM_BwStat","ofM_BwSd"},
late="watch",
leaves=function(a8,why)return G.seat_gone(a8,why)end,
death="fake",
respawn="own",
emotes="wheel",
victory="stand",
endStats={"Finals","Beacons","Knock-outs"},
teamScore=false,
controls={
{button="B",text="Punch, kick, dive - a hit throws, an enemy beacon breaks"},
{button="Z",text="Ground pound, slide kick"},
{button="Stick",text="Walk onto a pedestal to take its pickup"},
},
rules="Two to four sides on Halcyon Reach. While a side's beacon stands its players come back at the "
.."base; a broken beacon makes the next death final. Pickups grow on the side islands and the centre "
.."plateau. At sudden death every beacon crumbles; the last side with anybody standing wins, and at "
.."the clock the side with the most players left.",
},
options={
{key="sd",name="Sudden death after",
help="when every beacon crumbles - the round ends four minutes later",
choices={
{key="12",name="twelve minutes",help="a full war"},
{key="8",name="eight minutes",help="a quick war"},
{key="16",name="sixteen minutes",help="a long war"},
}},
},
}
G.mode=mode
function mode.setup(players)
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,J)end
H.st,H.b,H.i,H.f,H.s,H.sd=nil,nil,nil,nil,nil,nil
return true
end
function mode.on_start()
X()
end
function mode.terms()
return OF.lang.fill("break their beacons - sudden death at @ minutes",
tostring(OF.gamemodes.option_showing(bz,"sd")or G.SD_CHOICES[1]))
end
function mode.side_place(ce)
local k=O(ce)
if k==nil then return nil end
return world(G.spawn(k,0))
end
local ak=1400
local function aB(cf,k)
local bE=world({x=0,y=0,z=0})
local b=C.beacons[k]
local at=world(G.beacon_at(k))
if b==nil or b.hp<=0 or at==nil then return bE end
local modes=OF.gamemodes
if not OF.util.asks(modes,"spawn_bodies")then return bE end
local ok,enemies=pcall(modes.spawn_bodies,cf,nil)
if not ok or type(enemies)~="table"then return bE end
for _,e in ipairs(enemies)do
local dx,dz=e.x-at.x,e.z-at.z
if dx*dx+dz*dz<=ak*ak then return at end
end
return bE
end
local function bW(from,to)
if from==nil or to==nil or atan2s==nil then return from~=nil and from.yaw or nil end
return atan2s(to.z-from.z,to.x-from.x)%0x10000
end
function mode.side_slot(bX,place,count)
local _=count
local k=O(bX)
if k==nil then return nil end
local at=world(G.spawn(k,(place or 1)-1))
local bw=aB(bX,k)
if at==nil or bw==nil then return nil end
return{x=at.x,y=at.y,z=at.z,faceX=bw.x,faceZ=bw.z}
end
function mode.death_place(from)
local _=from
if OF.gamemodes.role(0)==ae then return world(G.WATCH)end
local bY=OF.teams.of(0)
local k=O(bY)
if k==nil then return world(G.WATCH)end
local at=world(G.spawn(k,R()))
if at~=nil then at.faceYaw=bW(at,aB(bY,k))end
return at
end
function mode.may_attack(ap,aT)
if ap==nil or aT==nil then return false end
if OF.gamemodes.role(ap.playerIndex)~=J then return false end
if OF.gamemodes.role(aT.playerIndex)~=J then return false end
return not OF.teams.same(ap.playerIndex,aT.playerIndex)
end
function mode.scenery()
local a9=OF.gamemodes.state()
if a9~=OF.gamemodes.ACTIVE and a9~=OF.gamemodes.COUNTDOWN then return end
aF()
a7(aa())
if a9==OF.gamemodes.ACTIVE then bq()end
end
function mode.update()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local now=aa()
if m.action~=C.lastAction then
if KB[m.action]then aN(m,now)end
C.lastAction=m.action
end
if OF.gamemodes.role(0)~=J then return end
if C.died and now-C.diedAt>45 and(m.health or 0)>0xFF and not G.DEATH_ACTIONS[m.action]
and m.floor~=nil and m.pos.y>G.GEO.sideY-800 and m.pos.y-m.floorHeight<4 then
C.died=false
end
if C.died then return end
aH(m,now)
aI(m,now)
end
function mode.host_update()
if H.st==nil then a3()end
local changed=G.tick(H.st,P())
if changed.items or changed.beacons or changed.sd then N(false)end
local bx=OF.teams.last_side_standing(function(ba)return aJ(ba)end)
if bx~=nil then
OF.gamemodes.finish(OF.teams.survival_text(bx),OF.gamemodes.team_winner(bx))
end
end
function mode.on_timeout()
if not OF.util.is_host()then return end
local best,aC,bZ=nil,-1,false
for _,b_ in ipairs(OF.teams.LIST)do
local n=aw(b_.key)
if n>aC then best,aC,bZ=b_,n,false
elseif n==aC then bZ=true end
end
if best==nil or aC<=0 then
OF.gamemodes.finish("Nobody was left standing.")
elseif bZ then
OF.gamemodes.finish("Time - a draw at @ standing each.",nil,tostring(aC))
else
OF.gamemodes.finish(OF.teams.survival_text(best),OF.gamemodes.team_winner(best))
end
end
function mode.out_cause()return G.lastCause end
function mode.standing(aj)
if not OF.util.can_play(aj)then return"AWAY"end
if OF.gamemodes.role(aj)==ae then return"OUT"end
local b=T(OF.teams.of(aj))
return(b~=nil and b.hp>0)and"UP"or"LAST LIFE"
end
function mode.end_stat(key,bb)
aF()
local g=aE(bb)
local s=g~=nil and C.stats[g]or nil
if s==nil then return 0 end
if key=="Finals"then return s.f end
if key=="Beacons"then return s.b end
if key=="Knock-outs"then return s.k end
return nil
end
function mode.pauseControls()
return{
{"move","Run, jump - walk onto a pedestal for its pickup"},
{"attack","Punch, kick, dive: a hit throws far; an enemy beacon breaks"},
{"crouch","Ground pound, slide kick"},
}
end
function mode.targets(b0)
local _=b0
local out={}
for i,place in ipairs(G.PLACES)do
local kind=C.items[i]
local at=world(place)
if kind~=nil and at~=nil then
out[#out+1]={id="bwItem"..i,pos={x=at.x,y=at.y+120,z=at.z},
label=G.KIND[kind].name,tone="target",priority=place.centre and 60 or 40,
compass="offscreen"}
end
end
return out
end
function mode.hud()
local ad=OF.hud
if ad==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE or ad.blocked()then return end
local sw=ad.screen()
local list=OF.teams.LIST
local _,_,b1=ad.cap("caption",nil,"0")
local b2,cl,bF,SH=6,5,5,2
local b3=b2+b1/2
local bd=b2+b1+cl
local bG=bd+bF+2+SH+b2
local bf,U={},92
for i,b4 in ipairs(list)do
local b=T(b4.key)
local n=aw(b4.key)
local up=b~=nil and b.hp>0
bf[i]=up and OF.lang.plural(n,"@ fighter - beacon up","@ fighters - beacon up")
or OF.lang.plural(n,"@ fighter - last life","@ fighters - last life")
U=math.max(U,math.ceil(ad.measure(bf[i],"caption"))+20)
end
local b5=8
local x=sw/2-(#list*U+(#list-1)*b5)/2
local y=34
local bH=type(ad.cluster_clear)=="function"
and ad.cluster_clear(sw/2,(#list*U+(#list-1)*b5)/2)or nil
if bH~=nil then y=math.max(y,math.floor(bH))end
for i,bg in ipairs(list)do
local b=T(bg.key)
local br={r=bg.r,g=bg.g,b=bg.b}
ad.rect(x,y,U,bG,"plate",190)
ad.rect(x,y,4,bG,br,255)
local share=b~=nil and math.max(0,b.hp)/G.BEACON_HP or 0
ad.rect(x+10,y+bd,U-16,bF,"shade",220)
if share>0 then ad.rect(x+10,y+bd,(U-16)*share,bF,br,255)end
if b~=nil and b.shield>0 then
ad.rect(x+10,y+bd+bF+2,(U-16)*b.shield/G.SHIELD_MOST,SH,
{r=170,g=220,b=255},255)
end
ad.text_mid(bf[i],x+10,y+b3,"caption",share>0 and"ink"or"bad",255,"left")
x=x+U+b5
end
local bh=P()
local text,aU=nil,nil
if OF.gamemodes.role(0)==J then
if(tonumber(gGlobalSyncTable[bQ])or 0)==1 then
text,aU=OF.lang.t("Sudden death - no beacon stands"),"bad"
elseif G.my_beacon_up()then
text=OF.lang.t("Your beacon stands - you come back")
else
text,aU=OF.lang.t("Your beacon is broken - this is your last life"),"bad"
end
local g=R()
local b6=C.buffs[g]~=nil and(C.buffs[g].fury or 0)-bh or 0
local anchor=C.buffs[g]~=nil and(C.buffs[g].anchor or 0)-bh or 0
if b6>0 then
text,aU=OF.lang.fill("Fury - your hits throw further: @ s",tostring(math.ceil(b6))),"accent"
elseif anchor>0 then
text,aU=OF.lang.fill("Anchor - hits barely move you: @ s",tostring(math.ceil(anchor))),"accent"
elseif bh<G.WAKE then
text=OF.lang.fill("The beacons wake in @ s",tostring(math.ceil(G.WAKE-bh)))
end
end
if text~=nil then ad.state_line(bz,text,{prio=60,tone=aU})end
end
function mode.cleanup()
local modes=OF.gamemodes
for k=0,3 do
modes.hide_token("bwBeacon"..k)
modes.hide_token("bwFlag"..k)
modes.hide_token("bwShield"..k)
end
for i=1,#G.PLACES do modes.hide_token("bwItem"..i)end
if OF.util.is_host()then
OF.util.publish("ofM_BwBeacon",nil)
OF.util.publish("ofM_BwItems",nil)
OF.util.publish("ofM_BwBuff",nil)
OF.util.publish("ofM_BwStat",nil)
OF.util.publish("ofM_BwSd",nil)
end
H.st=nil
X()
return true
end
OF.gamemodes.register(mode)
