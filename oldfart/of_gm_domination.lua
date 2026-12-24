OF=OF or{}
local ay="holding the points"
local a5=3
local NAMES={"A","B","C","D","E"}
local function G()
local n=OF.util.asks(OF.teams,"count")and OF.teams.count()or 2
if n>2 and OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return n+1 end
return a5
end
OF.gm_dom_npoints=G
local aw="ofM_DomAt"
local az="ofM_DomLevel"
local aF="ofM_DomArea"
local aq="ofM_DomCap"
local bX="ofM_DomRed"
local bD="ofM_DomBlue"
local aa={red=bX,blue=bD,green="ofM_DomGreen",yellow="ofM_DomYellow"}
local aG="ofM_DomTarget"
local ag="ofM_DomLost"
local am=400
local a3=100
local aZ={red=1,blue=2,green=3,yellow=4}
local cC={"red","blue","green","yellow"}
local function bE()
return OF.util.asks(OF.teams,"count")and OF.teams.count()>2
end
local function bi(ao)
ao=ao or 0
if bE()then
if ao<1000 then return nil,0 end
return cC[math.floor(ao/1000)],ao%1000
end
if ao>0 then return"red",ao end
if ao<0 then return"blue",-ao end
return nil,0
end
local function aH(side,a6)
if a6<=0 or side==nil then return 0 end
if bE()then return(aZ[side]or 0)*1000+a6 end
return side=="blue"and-a6 or a6
end
local bF=a3/(5*30)
local bj={normal=1,quick=5/3,slow=5/8}
local bx=1
local a7=0.5
local J=500
local bA={[0]=0,1,3,7,12,18}
local bV=0.25
local bk=1.5
local a8=5*30
local bl={1100,860,660}
local STOREY=700
local function ah(list)
local parts={}
for _,cm in ipairs(list)do
table.insert(parts,string.format("%.0f %.0f %.0f",cm.x,cm.y,cm.z))
end
return table.concat(parts,"|")
end
local a9,aQ,a2,bs=nil,nil,0,nil
local function bz(text)
if text~=a9 or bs~=G()then
bs=G()
local flat,count={},0
for part in string.gmatch(text,"[^|]+")do
local x,y,z=string.match(part,
"^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
x,y,z=tonumber(x),tonumber(y),tonumber(z)
if x~=nil and y~=nil and z~=nil and count<G()then
local at=count*3
flat[at+1],flat[at+2],flat[at+3]=x,y,z
count=count+1
end
end
a9,aQ,a2=text,flat,count
end
return aQ,a2
end
local function points()
local text=gGlobalSyncTable[aw]
if type(text)~="string"or text==""then return{}end
local level=gGlobalSyncTable[az]
local area=gGlobalSyncTable[aF]
local flat,count=bz(text)
local list={}
for index=1,count do
local at=(index-1)*3
list[index]={
x=flat[at+1],y=flat[at+2],z=flat[at+3],
level=level,area=area,
index=index,name=NAMES[index]or"?",
}
end
return list
end
local bB=5
local function aD(cI)
local parts={}
for index=1,G()do
local value=cI[index]or 0
if bE()then
local side,cJ=bi(value)
value=aH(side,math.floor(cJ/bB)*bB)
end
local size=math.floor(math.abs(value)/bB)*bB
if bE()then size=math.abs(value)end
if size==0 then
parts[index]="0"
elseif value<0 then
parts[index]=string.format("%.0f",-size)
else
parts[index]=string.format("%.0f",size)
end
end
return table.concat(parts,"|")
end
local ba,aR,bt=nil,nil,nil
local function ad()
local out={}
for index=1,G()do out[index]=0 end
local text=gGlobalSyncTable[aq]
if type(text)~="string"or text==""then return out end
if text~=ba or bt~=G()then
bt=G()
local bG={}
for index=1,G()do bG[index]=0 end
local index=1
for part in string.gmatch(text,"[^|]+")do
if index>G()then break end
bG[index]=tonumber(part)or 0
index=index+1
end
ba,aR=text,bG
end
for index=1,G()do out[index]=aR[index]end
return out
end
local function P(c2)
local side,cK=bi(c2)
if cK>=a3 then return side end
return nil
end
local function R()
local value=gGlobalSyncTable[aG]
if type(value)~="number"or value<=0 then return am end
return value
end
local function ax(side)
local key=aa[side]
if key==nil then return 0 end
local value=gGlobalSyncTable[key]
if type(value)~="number"then return 0 end
return value
end
local function cD(side,list)
list=list or ad()
local count=0
for index=1,G()do
if P(list[index]or 0)==side then count=count+1 end
end
return count
end
local function bn(b3)
if not OF.util.asks(OF.teams,"of")then return nil end
local key=OF.teams.of(b3)
if aa[key]==nil or OF.teams.find(key)==nil then return nil end
return key
end
local function a_()
return bn(0)
end
local function aI()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
local function aS()
local value=gGlobalSyncTable[ag]
if type(value)~="number"or value<0 then return 0 end
return math.floor(value)
end
local function bH(side)
local mine=ax(side)
local bI=0
for _,team in ipairs(OF.teams.LIST)do
if team.key~=side then bI=math.max(bI,ax(team.key))end
end
if bI-mine>=R()*bV then return bk end
return 1
end
local held={}
local ab=nil
local N=0
local av={}
local aA={}
local aT=nil
local bb=0
local aB={}
local aJ=false
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
target={name="points to win",
asks="How many points win the round",
default=am,
min=50,max=600,step=25},
key="domination",
name="Domination",
blurb="three points - hold two to pull ahead, all three to run away with it",
blurbTeams="three points - hold two to pull ahead, all three to run away with it",
how="Three points, A B and C, around where you land.\n"
.."Stand in one and it swings to your side.\n"
.."One they hold is dragged back through the middle.\n"
.."One point pays 1 a second, two pays 3, all three 7.\n"
.."Equal numbers inside and it does not move at all.\n"
.."Pick a class; R fires, L aims, Y grenade, B flash bang.\n"
.."Only weapons hurt; kills and captures are your score.\n"
.."You come back near a point your side holds.\n"
.."A side well behind takes points half again faster.\n"
.."First side to the target wins; then the clock.\n"
.."More sides bring more points: D, then E.",
minPlayers=2,
sidesFrom=2,
pinsOnPlayers=false,
hackOk=true,
maps={},
ownMapsOnly=true,
spawnZones=true,
room={sweep={"cannons"},rules={waterheal=1}},
surveyKeys={"points"},
music=SEQ_LEVEL_GRASS,
defaultLimit=300,
teams="always",
fourSides=true,
minPerSide=3,
symmetric=true,
noMatchPoint=true,
overtimeSub="A point is being taken",
boardTitle="Points",
kitFrom="shooter",
kitKeepsMaps=true,
options={
{key="capture",name="Capture speed",
help="how long one player takes to turn a point",
choices={
{key="normal",name="normal",help="about five seconds"},
{key="quick",name="quick",help="about three seconds"},
{key="slow",name="slow",help="about eight seconds"},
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
},
}
function mode.terms()
local held,cL={},{}
for n=1,G()do
held[n],cL[n]=tostring(n),tostring(bA[n]or bA[#bA])
end
return OF.lang.fill("first to @ - @ a second",string.format("%.0f",R()),
OF.lang.fill("@ points pay @",table.concat(held,"/"),table.concat(cL,"/")))
end
local X={}
OF.gm_domination=X
local dm,bo="kit","classic"
mode.KIT_ROW={
key="style",name="Game style",
help="with the shooter's weapons, or the round without them",
choices={
{key=dm,name="shooter",
help="classes, grenades, flash bangs and sprint - only weapons hurt"},
{key=bo,name="Classic (no weapons)",
help="no guns: stand in the points and fight for them with your fists"},
},
}
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
local cE=mode.how
local bW="Three points, A B and C, around where you land.\n"
.."Stand in one and it swings to your side.\n"
.."One they hold is dragged back through the middle.\n"
.."One point pays 1 a second, two pays 3, all three 7.\n"
.."Equal numbers inside and it does not move at all.\n"
.."A side well behind takes points half again faster.\n"
.."First side to the target wins; then the clock.\n"
.."More sides bring more points: D, then E."
X.SPAWN_KIT={family="zones",wait=0,protect=0,own=true,
why="Military shooters' Domination: back at once near a held point, ranked away "
.."from the enemy; the kit's 2 s protection, broken by firing."}
X.SPAWN_CLASSIC=nil
local bJ=mode.room
local cn={sweep={"cannons"},rules={bubble=0,waterheal=1}}
local ai={sniper=function()return 2 end}
function X.kit_on()
local modes=OF.gamemodes
if modes==nil or type(modes.option_showing)~="function"then return true end
return modes.option_showing(mode.key,"style")~=bo
end
local function aU(set,on)
if type(set)=="table"then set[mode.key]=on and true or nil end
end
local b4=nil
function X.wear_variant(on)
if on==nil then on=X.kit_on()end
if on==b4 then return on end
b4=on
mode.shooterKit=on
mode.roundKills=on
mode.noFriendlyFire=on
mode.noLeaderMark=on
mode.tagRule=on and"shooter"or nil
mode.shooterMoves=on
mode.cheatsGiven=on and ai or nil
mode.room=on and cn or bJ
mode.how=on and cE or bW
if type(mode.contract)=="table"then
X.KIT_CONTROLS=X.KIT_CONTROLS or mode.contract.controls
mode.contract.controls=on and X.KIT_CONTROLS or{}
end
local modes=OF.gamemodes
if modes~=nil then
aU(modes.FIRSTPERSON_MODES,on)
aU(modes.AIM_ON_L,on)
if type(modes.SPAWN_RULES)=="table"then
if X.SPAWN_CLASSIC==nil then X.SPAWN_CLASSIC=modes.SPAWN_RULES[mode.key]end
modes.SPAWN_RULES[mode.key]=on and X.SPAWN_KIT or X.SPAWN_CLASSIC
end
end
if OF.arms~=nil then aU(OF.arms.MODES,on)end
if OF.input~=nil then aU(OF.input.SPACE_JUMP_MODES,on)end
if OF.markers~=nil and type(OF.markers.MAP)=="table"then aU(OF.markers.MAP.FIXED,on)end
return on
end
local function O()
return b4==true and OF.shooter~=nil
end
function mode.row_shown(b7,pick)
if pick("style")~=bo then return true end
if b7==OF.gamemodes.FIRSTPERSON_ROW then return false end
local rows=OF.shooter~=nil and OF.shooter.KIT_ROWS or nil
for _,row in ipairs(rows or{})do
if row==b7 then return false end
end
return true
end
function mode.kit_lent()
for at,row in ipairs(mode.options)do
if row==mode.KIT_ROW then table.remove(mode.options,at)break end
end
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
if type(mode.cheatsGiven)=="table"and mode.cheatsGiven~=ai then
ai.sniper=mode.cheatsGiven.sniper or ai.sniper
end
mode.cheatsGiven=b4~=false and ai or nil
end
OF.gamemodes.hook("domination",HOOK_UPDATE,function()X.wear_variant()end)
X.wear_variant(true)
function mode.setup(players,cF)
X.wear_variant()
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ay)
end
OF.util.publish(aG,cF.target or am)
for _,team in ipairs(OF.teams.LIST)do OF.util.publish(aa[team.key],0)end
OF.util.publish(aq,aD({}))
OF.util.report(OF.rules.lend("interactions","domination",
PLAYER_INTERACTIONS_PVP))
end
local function U(x,z,from)
local found=OF.util.optional("find_floor_height",nil,x,from+400,z)
if type(found)~="number"then return nil end
if math.abs(found-from)>STOREY then return nil end
return found
end
function mode.side_place(side)
if aZ[side]==nil or OF.teams.find(side)==nil then return nil end
local list=points()
local at=list[aZ[side]]
if at==nil then return nil end
return{x=at.x,y=at.y,z=at.z,level=at.level,area=at.area}
end
mode.NEAR_FLAG={off=450,reach=2600,clear=150}
function mode.near_held(held,b8)
local out={}
local here=OF.gamemodes.here_place(0)
if here==nil or not OF.util.asks(OF.gamemodes,"surveyed_list")then return out end
local ok,list=pcall(OF.gamemodes.surveyed_list,here,"points",16)
if not ok or type(list)~="table"then return out end
local dc,cM=mode.NEAR_FLAG.off^2,mode.NEAR_FLAG.reach^2
local function b9(a,b)
local d=OF.util.place_gap(a.x,a.y,a.z,b.x,b.y,b.z)
return d*d
end
for _,p in ipairs(list)do
local nearest=math.huge
for _,h in ipairs(held)do
local d=b9(p,h)
if d<nearest then nearest=d end
end
local clear=true
if b8~=nil then
local c3=(J+mode.NEAR_FLAG.clear)^2
for _,o in ipairs(b8)do
if b9(p,o)<c3 then clear=false break end
end
end
if clear and nearest>=dc and nearest<=cM then
out[#out+1]={x=p.x,y=p.y,z=p.z,level=here.level,area=here.area}
end
end
return out
end
function mode.death_place(from)
local side=a_()
if side==nil then return nil end
local list=points()
local cN=ad()
local measure=nil
local room=list[1]
if room~=nil and type(from)=="table"
and type(from.x)=="number"and type(from.y)=="number"
and type(from.z)=="number"
and from.level==room.level and from.area==room.area then
measure=from
end
local held,ca={},{}
for index=1,G()do
local at=list[index]
if at~=nil and P(cN[index]or 0)==side then
table.insert(held,at)
elseif at~=nil then
table.insert(ca,at)
end
end
if held[1]==nil then
local aV=O()and list[aZ[side]or 0]or nil
if aV==nil then return nil end
local all={}
for index=1,G()do if list[index]~=nil then all[#all+1]=list[index]end end
local near={}
for _,p in ipairs(mode.near_held({aV},all))do
local y=OF.util.on_planet()and p.y or(U(p.x,p.z,p.y)or U(p.x,p.z,aV.y))
if y~=nil then
p.y=y
near[#near+1]=p
end
end
if near[1]==nil and not OF.util.on_planet()then
local reach=J+mode.NEAR_FLAG.off
local c4=(J+mode.NEAR_FLAG.clear)^2
for k=0,7 do
local a=k*math.pi/4
local x,z=aV.x+math.cos(a)*reach,aV.z+math.sin(a)*reach
local y=U(x,z,aV.y)
local clear=y~=nil
for _,p in ipairs(all)do
if clear and(p.x-x)^2+(p.z-z)^2<c4 then clear=false end
end
if clear then
near[#near+1]={x=x,y=y,z=z,level=aV.level,area=aV.area}
end
end
end
if near[1]==nil then return nil end
local da=OF.gamemodes.spawn_context(side,measure,mode,room)
da.noDeath=true
local best=OF.gamemodes.pick_spawn(near,da)
if best==nil then return nil end
return{x=best.x,y=best.y,z=best.z,level=best.level,area=best.area}
end
local near=mode.near_held(held,ca)
local candidates={}
local dd,cO=mode.NEAR_FLAG.off^2,mode.NEAR_FLAG.reach^2
for _,h in ipairs(held)do
local has=false
for _,p in ipairs(near)do
local d=OF.util.place_gap(p.x,p.y,p.z,h.x,h.y,h.z)^2
if d>=dd and d<=cO then has=true break end
end
if not has then candidates[#candidates+1]=h end
end
for _,p in ipairs(near)do candidates[#candidates+1]=p end
local db=OF.gamemodes.spawn_context(side,measure,mode,room)
db.noDeath=true
local best=OF.gamemodes.pick_spawn(candidates,db,function(at)
if measure==nil then return 0 end
local dx=at.x-measure.x
local dy=at.y-measure.y
local dz=at.z-measure.z
return-(dx*dx+dy*dy+dz*dz)
end)
if best==nil then return nil end
return{x=best.x,y=best.y,z=best.z,
level=best.level,area=best.area}
end
local bp=mode.death_place
function mode.death_place(from)
local at=bp(from)
if type(at)~="table"or atan2s==nil then return at end
local list,sx,sz,n=points(),0,0,0
for index=1,G()do
local p=list[index]
if p~=nil then sx,sz,n=sx+p.x,sz+p.z,n+1 end
end
if n==0 then return at end
local mx,mz=sx/n,sz/n
if math.abs(mx-at.x)>1 or math.abs(mz-at.z)>1 then at.faceYaw=atan2s(mz-at.z,mx-at.x)end
return at
end
local bu=0.35
function mode.homes_points(here)
if not bE()or not aI()or here==nil then return nil end
local aK,spots={},{}
for index,team in ipairs(OF.teams.LIST)do
local b5=OF.teams.side_spots(team.key,here)
if b5==nil or b5[1]==nil then return nil end
aK[index]=b5[1]
for _,de in ipairs(b5)do spots[#spots+1]=de end
end
local cx,cP,cz=0,0,0
for _,h in ipairs(aK)do cx,cP,cz=cx+h.x,cP+h.y,cz+h.z end
cx,cP,cz=cx/#aK,cP/#aK,cz/#aK
local list={}
for index,h in ipairs(aK)do
local x=h.x+(cx-h.x)*bu
local z=h.z+(cz-h.z)*bu
local y=U(x,z,h.y)
if y==nil then x,y,z=h.x,h.y,h.z end
list[index]={x=x,y=y,z=z}
end
local y=U(cx,cz,cP)
if y==nil then
local best,gap=spots[1],math.huge
for _,co in ipairs(spots)do
local dx,dz=co.x-cx,co.z-cz
if dx*dx+dz*dz<gap then best,gap=co,dx*dx+dz*dz end
end
cx,y,cz=best.x,best.y,best.z
end
list[#aK+1]={x=cx,y=y,z=cz}
return list
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
held={}
for index=1,G()do held[index]=0 end
OF.util.publish(aq,aD(held))
OF.util.publish(az,here.level)
OF.util.publish(aF,here.area)
local cp,cq,count=0,0,0
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.with_role(ay)))do
local np=gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]
if np~=nil and m~=nil and m.pos~=nil
and np.currLevelNum==here.level
and np.currAreaIndex==here.area then
cp=cp+m.pos.x
cq=cq+m.pos.z
count=count+1
end
end
local bY,bZ=here.x,here.z
if count>0 then
bY=cp/count
bZ=cq/count
end
local bq=OF.gamemodes.surveyed_list(here,"domPoints"..G())
if bq==nil or#bq<G()then
bq=OF.gamemodes.surveyed_list(here,"domPoints")
end
if bq~=nil and#bq>=G()then
local set={}
for index=1,G()do set[index]=bq[index]end
OF.util.publish(aw,ah(set))
return
end
local cv=mode.homes_points(here)
if cv~=nil then
OF.util.publish(aw,ah(cv))
return
end
local surveyed=OF.gamemodes.surveyed_list(here,"points",a5)
if G()==a5 and surveyed~=nil and#surveyed>=a5 then
local set={}
for index=1,G()do set[index]=surveyed[index]end
OF.util.publish(aw,ah(set))
return
end
local turn=math.random()*2*math.pi
local function b_(reach,c5)
local list={}
for step=1,G()do
local cw=turn+(step-1)*(2*math.pi/G())
local x=bY+math.cos(cw)*reach
local z=bZ+math.sin(cw)*reach
local y=here.y
if c5 then
y=U(x,z,here.y)
if y==nil then return nil end
end
list[step]={x=x,y=y,z=z}
end
return list
end
local chosen=nil
for _,reach in ipairs(bl)do
chosen=b_(reach,true)
if chosen~=nil then break end
end
if chosen==nil then
chosen=b_(bl[#bl],false)
end
OF.util.publish(aw,ah(chosen))
end
mode.leadPin={
keys=function()return{aq,az,aF,aw}end,
take=function()
held={}
for index=1,G()do held[index]=0 end
end,
}
function mode.late_join(c6)
return ay
end
local a0=0
function mode.on_start()
X.forget_respawn()
X.wear_variant()
if O()then
a0=OF.shooter.kill_seq()
OF.shooter.kit_start()
end
held={}
for index=1,G()do held[index]=0 end
ab=nil
av={}
aA,aT={},nil
bb=0
N=0
aB={}
aJ=false
if OF.util.is_host()then OF.util.publish(ag,0)end
end
function mode.cleanup()
X.forget_respawn()
OF.rules.give_back("interactions","domination")
if O()then OF.shooter.kit_stop()end
held={}
ab=nil
av={}
aA,aT={},nil
bb=0
if OF.util.is_host()then
OF.util.publish(aG,nil)
OF.util.publish(az,nil)
OF.util.publish(aF,nil)
OF.util.publish(aw,nil)
OF.util.publish(aq,nil)
OF.util.publish(bX,nil)
OF.util.publish(bD,nil)
OF.util.publish(aa.green,nil)
OF.util.publish(aa.yellow,nil)
OF.util.publish(ag,nil)
end
end
local function aC(df)
local red,blue=0,0
local by={}
for _,entry in ipairs(OF.gamemodes.with_role(ay))do
local m=gMarioStates[entry.localIndex]
local dg=O()and m~=nil
and((m.health or 0)<0x100 or(OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)))
if OF.gamemodes.can_play(entry.localIndex)and not dg then
local bK=OF.gamemodes.distance_to_place(df,entry.localIndex)
if bK~=nil and bK<=J then
local side=bn(entry.localIndex)
if side=="red"then red=red+1
elseif side=="blue"then blue=blue+1 end
if side~=nil then by[side]=(by[side]or 0)+1 end
end
end
end
return red,blue,by
end
local function aL(by)
local top,br,aW=0,nil,0
for _,team in ipairs(OF.teams.LIST)do
local n=by[team.key]or 0
if n>top then aW,top,br=top,n,team.key
elseif n>aW then aW=n end
end
if br==nil or top==aW then return nil,0 end
return br,top-aW
end
OF.gm_dom_mover_on=aL
local function dn(list)
local bd={}
for _,team in ipairs(OF.teams.LIST)do
local total=ax(team.key)+(bA[cD(team.key,list)]or 0)
OF.util.publish(aa[team.key],total)
bd[team.key]=total
end
return bd.red or 0,bd.blue or 0,bd
end
function mode.host_update()
if not aI()then
N=N+1
OF.util.publish(ag,
math.max(0,math.ceil((a8-N)/30)))
if N>=a8 then
N=0
OF.util.publish(ag,0)
OF.gamemodes.abandon("Domination lost its sides.")
end
return
end
if N>0 then
N=0
OF.util.publish(ag,0)
end
local list=points()
if#list<G()then return end
local cb=ad()
av={}
for index,dh in ipairs(list)do
local _,_,by=aC(dh)
local mover,cc=aL(by)
local now=held[index]or 0
if mover~=nil then
local c7=math.min(cc-1,bx)
local speed=bF*(1+c7*a7)
*bH(mover)*mode.capture_speed()
local side,cd=bi(now)
if side==nil or side==mover then
now=aH(mover,math.min(a3,cd+speed))
else
now=aH(side,math.max(0,cd-speed))
end
if P(cb[index]or 0)~=mover then
av[mover]=true
end
end
held[index]=now
end
OF.util.publish(aq,aD(held))
local bL=(OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed)or 0
if ab==nil then
ab=bL
return
end
if bL==ab then return end
ab=bL
local red,blue,ce=dn(ad())
local target=R()
local _,_=red,blue
local cQ=OF.teams.leader(ce)
X.at_target(ce,target,cQ)
end
function X.at_target(cf,target,cg)
local top=0
for _,total in pairs(cf)do
if type(total)=="number"and total>top then top=total end
end
if top<target then return false end
if cg==nil then
OF.gamemodes.finish("A draw at @ each.",nil,top)
return true
end
OF.gamemodes.finish(OF.teams.result_text(cf),
OF.gamemodes.team_winner(cg))
return true
end
local function bf()
local out={}
for _,team in ipairs(OF.teams.LIST)do out[team.key]=ax(team.key)end
return out
end
function mode.overtime()
if not aI()then return false end
local aE=OF.teams.ranking(bf())
if aE[2]==nil then return false end
if aE[1].score==aE[2].score then
for _,entry in ipairs(aE)do
if entry.score==aE[1].score and av[entry.team.key]==true then return true end
end
return false
end
return av[aE[2].team.key]==true
end
function mode.on_timeout()
if not aI()then
OF.gamemodes.abandon("Nobody had a side to hold the points for.")
return
end
local ch=bf()
local ci,top=OF.teams.leader(ch)
if ci==nil then
OF.gamemodes.finish("Time - a draw at @ each.",nil,top)
return
end
OF.gamemodes.finish(OF.teams.result_text(ch),
OF.gamemodes.team_winner(ci))
end
local aj,aM=nil,false
local function aP(m)
local modes=OF.gamemodes
local cr=modes.died_inside()
if cr and not aM then
local ok,at=pcall(mode.death_place,modes.died_at())
aj=(ok and type(at)=="table"and type(at.x)=="number")and at or nil
end
aM=cr
if cr or aj==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
local at=aj
aj=nil
local di=gNetworkPlayers[0]
if di==nil or(at.level~=nil and di.currLevelNum~=at.level)
or(at.area~=nil and di.currAreaIndex~=at.area)then
return false
end
if not OF.util.asks(OF.doorways,"put_at")then return false end
local put=OF.doorways.put_at(m,at.x,at.y,at.z)==true
if put then
OF.util.camera_behind_soon()
OF.gamemodes.put_back_body(m,true)
end
return put
end
X.place_respawn=aP
function X.forget_respawn()
aj,aM=nil,false
end
local function cs()
if not O()or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local m=gMarioStates[0]
if m==nil then return end
aP(m)
if not OF.util.can_play(0)then return end
OF.shooter.work_the_kit(m)
local seq=OF.shooter.kill_seq()
if seq>a0 then
OF.util.publish_row(0,"ofScore",OF.util.row_score(gPlayerSyncTable[0])+(seq-a0))
a0=seq
end
end
function mode.update()
cs()
local mine=a_()
local list=points()
local cR=ad()
if aS()>0 then OF.gamemodes.tick_down(aS())end
local frame=OF.util.optional("get_global_timer",0)or 0
local c8=aT==nil or frame-aT>2
aT=frame
for index=1,G()do
local now=P(cR[index]or 0)
local was=aA[index]
aA[index]=now
if c8 then
was=now
if now~=nil then aB[index]=now end
end
if was~=nil and was==mine and now==nil and list[index]~=nil then
OF.gamemodes.cue("hazard")
end
if was~=now and now~=nil and list[index]~=nil then
local name=list[index].name
local before=aB[index]
if now==mine then
local bM=OF.gamemodes.distance_to_place(list[index])
if bM~=nil and bM<=J then
local row=gPlayerSyncTable[0]
OF.util.publish_row(0,"ofScore",
(OF.util.row_score(row))+1)
end
mode.say_point(name,"us")
elseif mine~=nil and before==mine then
mode.say_point(name,"them")
end
end
if now~=nil then aB[index]=now end
end
end
function mode.capture_speed()
local pick=OF.util.asks(OF.gamemodes,"option_now")and OF.gamemodes.option_now("capture")or nil
return bj[pick or"normal"]or 1
end
function mode.say_point(name,side)
if not OF.util.asks(OF.hud,"banner")then return nil end
local word=side=="us"and OF.lang.fill("@ CAPTURED",name)or OF.lang.fill("@ LOST",name)
return OF.hud.banner("objective",word,nil,{side=side})
end
local function bN()
local mine=a_()
local list=points()
if#list==0 then return nil end
local cS=ad()
local best,bO,fallback,aN=nil,nil,nil,nil
local me=gMarioStates[0]
for index,a4 in ipairs(list)do
local ae=OF.gamemodes.distance_to_place(a4)
if ae==nil and OF.util.on_planet()and me~=nil and me.pos~=nil
and OF.gamemodes.in_place_room(a4)then
ae=math.sqrt((a4.x-me.pos.x)^2+(a4.y-me.pos.y)^2+(a4.z-me.pos.z)^2)
end
if ae~=nil then
if aN==nil or ae<aN then
fallback,aN=a4,ae
end
if P(cS[index]or 0)~=mine then
if bO==nil or ae<bO then
best,bO=a4,ae
end
end
end
end
local bP=best or fallback
if bP==nil then return nil end
return{x=bP.x,y=bP.y,z=bP.z,
label=OF.lang.fill("point @",bP.name)}
end
function mode.standing(bg)
local side=bn(bg)
if side==nil then return nil end
return tostring(OF.util.score(bg))
end
function mode.scenery()
local list=points()
local cT=ad()
for index,dj in ipairs(list)do
OF.gamemodes.mark_flag("dom"..index,dj,nil,P(cT[index]or 0)or"neutral")
end
for index=#list+1,5 do
OF.gamemodes.hide_token("dom"..index)
end
end
local b0={r=200,g=200,b=200}
local b1={r=255,g=230,b=120}
local function bw(c9)
local side=P(c9)
if side==nil then return b0 end
local team=OF.util.asks(OF.teams,"find")and OF.teams.find(side)or nil
if team==nil then return b0 end
return team
end
local aX={}
local ak={}
function mode.targets(cU)
local _=cU
for i=#ak,1,-1 do ak[i]=nil end
local list=points()
if#list==0 then return nil end
local mine=a_()
local cV=ad()
local cW=bN()
for index,aO in ipairs(list)do
if OF.gamemodes.in_place_room(aO)then
local bC=cV[index]or 0
local _,_,bQ=aC(aO)
local mover=aL(bQ)
local cG=next(bQ)~=nil
local cj=cG and mover==nil
local _,ck=bi(bC)
local a1=ck>0 and ck<a3
local bR=(a1 or cj)and b1 or bw(bC)
local owner=P(bC)
local cX=mine~=nil and owner==mine
local t=aX[index]or{}
aX[index]=t
t.id="point:"..tostring(aO.name)
t.pos=aO
t.label=aO.name
t.tone={bR.r,bR.g,bR.b}
local ct=mode.point_icon(index,aO,bC,bQ)
t.icon=t.icon or{}
t.icon.name,t.icon.text,t.icon.fill="letter",aO.name,ct.fill
t.icon.ring,t.icon.ringTone=ct.ring,ct.ringTone
t.ring=t.ring or{}
t.ring.radius=J
t.contested=a1 or cj
t.urgent=cX and a1
if cW~=nil and cW.x==aO.x and cW.z==aO.z then
t.priority,t.compass=90,"offscreen"
elseif not cX then
t.priority,t.compass=80,"offscreen"
elseif a1 then
t.priority,t.compass=85,"offscreen"
else
t.priority,t.compass=30,"never"
end
ak[#ak+1]=t
end
end
return ak
end
local al={}
function mode.point_icon(index,cY,cy,bS)
local owner=P(cy)
local side,bT=bi(cy)
local b2=bT>0 and bT<a3
if bS==nil then
local _
_,_,bS=aC(cY)
end
local aY=0
for _ in pairs(bS)do aY=aY+1 end
return{
icon="letter",text=cY.name,
fill=owner,
ring=b2 and bT/a3 or nil,
ringTone=b2 and side or nil,
blink=aY>1,
}
end
function mode.state_icons(counted)
for i=#al,1,-1 do al[i]=nil end
local list=points()
local cZ=ad()
for index,dl in ipairs(list)do
al[#al+1]=mode.point_icon(index,dl,cZ[index]or 0,
counted~=nil and counted[index]or nil)
end
return al
end
local ap={}
function mode.hud()
bb=bb+1
local list=points()
local c_=ad()
for i=#ap,1,-1 do ap[i]=nil end
for index,b6 in ipairs(list)do
local cA=c_[index]or 0
local _,_,bU=aC(b6)
ap[index]=bU
local c0=next(bU)~=nil and aL(bU)==nil
if OF.gamemodes.in_place_room(b6)and OF.util.asks(OF.markers,"place_ring")
and not OF.util.asks(OF.markers,"ring")then
local bh=bw(cA)
local size,cB=3,200
local _,cl=bi(cA)
local cH=cl>0 and cl<a3
if cH or c0 then
bh=b1
size=5
cB=170+math.floor(70*(0.5+0.5*math.sin(bb*0.12)))
end
OF.markers.place_ring(b6,J,{
r=bh.r,g=bh.g,b=bh.b,
alpha=cB,size=size,segments=40,style="edge",
distance=OF.gamemodes.distance_to_place(b6),
})
end
end
if#list>0 and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("points",nil,{prio=50,icons=mode.state_icons(ap)})
end
local left=aS()
if left>0 then
if not aJ and OF.util.asks(OF.hud,"banner")then
aJ=true
OF.hud.banner("roundstate",OF.lang.t("NO SIDES LEFT"),
OF.lang.fill("Ending in @",string.format("%.0f",left)),
{hold=left*30})
end
else
aJ=false
end
if O()then OF.shooter.kit_hud()end
end
function mode.cluster()
local out=OF.gamemodes.side_cluster(ax,R())
if O()and OF.util.asks(OF.shooter,"with_pips")then return OF.shooter.with_pips(out)end
return out
end
function mode.may_attack(cu,c1)
local _,_=cu,c1
return not O()
end
function mode.pauseControls()
if not O()then return nil end
return OF.shooter.kit_controls(mode)
end
function mode.pauseRows()
if O()and OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
mode.target_now=R
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.contract={
syncKeys={"ofM_DomArea","ofM_DomAt","ofM_DomBlue","ofM_DomCap","ofM_DomGreen",
"ofM_DomLevel","ofM_DomLost","ofM_DomRed","ofM_DomTarget","ofM_DomYellow"},
death="fake",
respawn="base",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Score","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
},
rules="Three points, A B and C. Stand in one to take it for your side; held points score. First side to the target wins.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
