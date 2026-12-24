OF=OF or{}
local X="in the fight"
local a7=4
local cs={four=4,two=2,six=6}
local a2=120
local cC={two=120,ninety=90,three=180,fast=90}
local ab=5
local az=4
local aR=30
local aA=160
local am=160
local bO=250
local bB=15
local aH=bB*30
local bP=15
local bI=30
local bQ=2
local bR=120
local bJ=0.4
local T=-1
local av=-2
local ap="ofM_OfFlag"
local aq="ofM_OfDrop"
local aS="ofM_OfHome"
local aZ="ofM_OfBase"
local aU="ofM_OfLevel"
local a_="ofM_OfArea"
local bC="ofM_OfRed"
local bl="ofM_OfBlue"
local a0="ofM_OfTarget"
local a8="ofM_OfRound"
local ca={"ofM_OfFlag","ofM_OfDrop","ofM_OfHome","ofM_OfBase","ofM_OfLevel",
"ofM_OfArea","ofM_OfRed","ofM_OfBlue","ofM_OfTarget","ofM_OfRound"}
local c9={"red","blue"}
local bp={red="blue",blue="red"}
local bS=2
local a9=nil
local function bT()
if a9~=nil and a9.here()then return 1 end
return bS
end
local function a1(key,fallback)
local value=gGlobalSyncTable[key]
if type(value)~="number"then return fallback end
return value
end
local function G()return a1(ap,T)end
local function P(dd)
return a1(dd=="red"and bC or bl,0)
end
local function ba()
local value=a1(a0,a7)
if value<=0 then return a7 end
return value
end
local function now()
return OF.gamemodes.since_start()
end
local R,aK,aL="count","live","over"
local bb,aV=nil,nil
local function aa()
local text=gGlobalSyncTable[a8]
if type(text)~="string"or text==""then return nil end
if text==bb then return aV end
local f={}
for word in string.gmatch(text,"%S+")do f[#f+1]=word end
if#f<10 then return nil end
bb=text
aV={round=tonumber(f[1])or 1,rounds=tonumber(f[2])or a7,phase=f[3],
ends=tonumber(f[4])or 0,started=tonumber(f[5])or 0,
capT={red=tonumber(f[6])or 0,blue=tonumber(f[7])or 0},
winner=f[8],reason=f[9],extra=tonumber(f[10])or 0}
return aV
end
local function cb(r)
return string.format("%.0f %.0f %s %.2f %.2f %.2f %.2f %s %s %.0f",r.round,r.rounds,r.phase,
r.ends,r.started,r.capT.red,r.capT.blue,r.winner or"-",r.reason or"-",r.extra or 0)
end
local bq={}
local function bd(key,index)
local text=gGlobalSyncTable[key]
if type(text)~="string"or text==""then return nil end
local kept=bq[key]
if kept==nil then kept={};bq[key]=kept end
if kept.text~=text then kept.text,kept.list=text,OF.gamemodes.unpack_points(text)end
return kept.list[index or 1]
end
local function cc()return bd(aS)end
local function aw(de)return bd(aZ,de=="blue"and 2 or 1)end
local function bf()return bd(aq)end
local function ct(a,b)
return a~=nil and b~=nil and math.abs(a.x-b.x)<1 and math.abs(a.y-b.y)<1
and math.abs(a.z-b.z)<1
end
local function O()
local at=cc()
if at==nil then return nil end
for _,cQ in ipairs(c9)do
if ct(at,aw(cQ))then return cQ end
end
return nil
end
local function ag()
local cR=O()
return cR~=nil and bp[cR]or nil
end
local function a3(cS)
if OF.gamemodes.option_now("comeback")~="on"then return 1 end
if P(bp[cS])-P(cS)>=bQ then return 2 end
return 1
end
local function ad(cd)
if not OF.util.asks(OF.teams,"of")then return nil end
local key=OF.teams.of(cd)
if key~="red"and key~="blue"then return nil end
return key
end
local function ae()return ad(0)end
local function bn()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
local function N(ce)
local np=gNetworkPlayers[ce or 0]
if np==nil or not np.connected then return false end
local level=gGlobalSyncTable[aU]
local area=gGlobalSyncTable[a_]
if type(level)~="number"or np.currLevelNum~=level then return false end
if type(area)=="number"and np.currAreaIndex~=area then return false end
return true
end
local function within(br,cf,cg)
local cK=OF.gamemodes.judge_pos(br)
if cK==nil or cf==nil then return nil end
cg=OF.gamemodes.reach_for(br,cg)
local cT,over=OF.util.place_gap(cK.x,cK.y,cK.z,cf.x,cf.y,cf.z)
if cT>=cg then return nil end
if math.abs(over)>=bO then return nil end
return cT
end
local cu={}
for _,cv in ipairs({ACT_BUBBLED,ACT_DROWNING,ACT_WATER_DEATH,
ACT_STANDING_DEATH,ACT_QUICKSAND_DEATH,ACT_ELECTROCUTION,ACT_SUFFOCATION,
ACT_DEATH_ON_STOMACH,ACT_DEATH_ON_BACK,ACT_EATEN_BY_BUBBA})do
if cv~=nil then cu[cv]=true end
end
local function b3(bs)
local m=gMarioStates[bs]
if a9~=nil and a9.down(bs)then return true end
return m~=nil and cu[m.action]==true
end
local function cw(bt)
local m=gMarioStates[bt]
if m==nil or b3(bt)then return false end
return OF.util.action_group(m.action)~=OF.util.action_group(ACT_GROUP_CUTSCENE)
end
local function aE()
local ch=G()
if ch==T then return cc()end
if ch==av then return bf()end
local b4=OF.util.local_from_global(ch)
local m=b4~=nil and gMarioStates[b4]or nil
if m==nil or m.pos==nil then return nil end
local dw,dA,dB=OF.util.lift_point(m.pos.x,m.pos.y,m.pos.z,bR)
return{x=dw,y=dA,z=dB}
end
local function bU()
local cL=G()
if cL<0 then return nil end
local b5=OF.util.local_from_global(cL)
if b5==nil then return nil end
return ad(b5)
end
local ah=0
local aM=0
local U=nil
local aW=nil
local ai=0
local aB=0
local aF=T
local al=nil
local aP,ax=nil,nil
local cD=30
local aT=0
local aN=false
local bg,ay,aO=nil,nil,nil
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
key="oneflag",
name="One Flag CTF",
blurb="timed rounds: one side defends the flag, the other steals it home",
blurbTeams="timed rounds: one side defends the flag, the other steals it home",
how="Timed rounds: each side attacks in half of them.\n"
.."One flag stands at the defending side's base.\n"
.."Attackers carry it into THEIR OWN base: a capture ends the round.\n"
.."A hit knocks it off the carrier - who cannot hit back.\n"
.."A defender's touch sends a loose flag home; the attack goes on.\n"
.."Fifteen seconds loose and it goes home by itself.\n"
.."The clock runs out: the defence held the round.\n"
.."A carrier takes double damage.\n"
.."Most captures after the last round wins; level, the faster ones.",
aims={[X]="Attack: steal the flag home. Defend: hold it until the clock runs out."},
minPlayers=2,
sidesFrom=2,
pinsOnPlayers=false,
hackOk=true,
maps={},
ownMapsOnly=true,
ownMapsShare={ctf=true},
spawnZones=true,
room={sweep={"cannons"},rules={waterheal=1}},
surveyKeys={"ctfRed","ctfBlue"},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=a7*(a2+aR+ab+az)+60,
noClockCalls=true,
teams="always",
symmetric=true,
pointBanner="CAPTURED",
noMatchPoint=true,
rolesDiffer=true,
roleNoun=function()
local mine,cx=ae(),ag()
if mine==nil or cx==nil then return nil end
return mine==cx and"Attack"or"Defend"
end,
options={
{key="rounds",name="Rounds",
help="each side attacks in half of them",
choices={
{key="four",name="four rounds",help="each side attacks twice"},
{key="two",name="two rounds",help="each side attacks once"},
{key="six",name="six rounds",help="each side attacks three times"},
}},
{key="round",name="How long a round runs",
help="the attack's clock; it cannot run out under a carrier",
choices={
{key="two",name="two minutes",help="the standard round"},
{key="ninety",name="ninety seconds",help="a quicker attack"},
{key="three",name="three minutes",help="a slow, careful attack"},
{key="fast",name="fast",help="ninety seconds; a loose flag only goes home by itself"},
}},
{key="tie",name="A level match",
help="when both sides captured as often",
choices={
{key="time",name="the faster captures win",
help="the side whose captures took less time in all; else a draw"},
{key="sudden",name="two more rounds",
help="each side attacks once more, then the faster captures"},
}},
{key="comeback",name="Comeback captures",
help="two captures behind, a capture counts double",
choices={
{key="off",name="off",help="every capture counts one"},
{key="on",name="on",help="two behind, captures count double"},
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
return OF.lang.fill("@ rounds - steal it home, or hold it until the clock runs out",
string.format("%.0f",ba()))
end
local function a4()
return cs[OF.gamemodes.option_now("rounds")or"four"]or a7
end
local function aI()
return cC[OF.gamemodes.option_now("round")or"two"]or a2
end
local function a5()
return OF.gamemodes.option_now("round")~="fast"
end
local function bG()
return a5()and"Return it"or"Guard it"
end
function mode.backstop(rounds,seconds)
return(rounds+2)*(seconds+aR+ab+az)+60
end
function mode.setup(players,b6)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,X)
end
OF.util.publish(a0,a4())
OF.util.publish(a8,nil)
if b6==nil or tonumber(b6.limit)==nil then
OF.gamemodes.set_round_clock(mode.backstop(a4(),aI()))
end
OF.util.publish(bC,0)
OF.util.publish(bl,0)
OF.util.publish(ap,T)
OF.util.publish(aq,nil)
OF.util.report(OF.rules.lend("interactions","oneflag",
PLAYER_INTERACTIONS_PVP))
end
local function df(a,b)
local dx,dz=a.x-b.x,a.z-b.z
return math.sqrt(dx*dx+dz*dz)
end
local function cy(here)
local red=OF.gamemodes.surveyed(here,"ctfRed")
local cU=OF.gamemodes.surveyed(here,"ctfBlue")
if red~=nil and cU~=nil then return red,cU end
if a9~=nil and a9.here()then
local a,b=a9.far_pair(here)
if a~=nil and b~=nil then return a,b end
end
local list=OF.gamemodes.surveyed_list(here,"points",2)
if list~=nil and#list>=2 then return list[1],list[2]end
local spots=OF.gamemodes.derived_spots(here,16)or{}
local best,a,b=-1,nil,nil
for i=1,#spots do
for j=i+1,#spots do
local d=df(spots[i],spots[j])
if d>best then best,a,b=d,spots[i],spots[j]end
end
end
return a,b
end
function mode.pin()
if not(OF.util.is_host()or OF.util.publishHeld~=nil)then return end
local here=OF.gamemodes.here_place(0)
if here==nil then return end
OF.util.publish(aU,here.level)
OF.util.publish(a_,here.area)
local red,cE=cy(here)
if red==nil or cE==nil then
OF.util.publish(aZ,nil)
OF.util.publish(aS,nil)
return
end
OF.util.publish(aZ,OF.gamemodes.pack_points({red,cE}))
local first=OF.gamemodes.state()==OF.gamemodes.ACTIVE and O()or nil
if first~="red"and first~="blue"then first=math.random(2)==1 and"red"or"blue"end
OF.util.publish(aS,OF.gamemodes.pack_points({first=="red"and red or cE}))
OF.util.publish(ap,T)
OF.util.publish(aq,nil)
ah,aM,U=0,0,nil
end
mode.leadPin={
keys=function()return{aU,a_,aZ,aS,ap,aq}end,
take=function()ah,aM,U=0,0,nil end,
}
function mode.side_place(cF)
if cF~="red"and cF~="blue"then return nil end
local at=aw(cF)
local level=gGlobalSyncTable[aU]
if at==nil or type(level)~="number"then return nil end
return{x=at.x,y=at.y,z=at.z,level=level,
area=gGlobalSyncTable[a_]}
end
function mode.death_place(from)
local ci=ae()
if ci~="red"and ci~="blue"then return mode.side_place(ci)end
return OF.gamemodes.team_respawn(ci,from,mode)
end
function mode.spawn_focus(cV)
if cV~="red"and cV~="blue"then return nil end
if G()==T then return nil end
return aE()
end
function mode.late_join(da)
return X
end
local function cj()
if not OF.util.is_host()then return end
ah,aM,U=0,0,nil
aW,ai=nil,0
end
local function aJ()
cj()
aF,aT=T,0
aP,ax=nil,nil
local m=gMarioStates[0]
aB=m~=nil and(m.hurtCounter or 0)or 0
end
function mode.on_start()
aJ()
al=O()
aN=false
bg,ay,aO,bb,aV=nil,nil,nil,nil,nil
end
function mode.cleanup()
OF.rules.give_back("interactions","oneflag")
OF.gamemodes.hide_token("oneflag")
aJ()
aB,al=0,nil
if OF.util.is_host()then
for _,key in ipairs(ca)do OF.util.publish(key,nil)end
end
end
local function aG(text)
if not OF.util.is_host()then return end
OF.util.publish(ap,T)
OF.util.publish(aq,nil)
ah,aM,U=0,0,nil
aW,ai=nil,0
if text~=nil then OF.groups.toast("MODE",text,"info",3)end
end
local function ao(r)OF.util.publish(a8,cb(r))end
local function bH(r,cW,reason)
r.phase,r.ends=aL,now()+az
r.winner,r.reason=cW,reason
ao(r)
aG(nil)
end
local function cz(r)
local red,cG=P("red"),P("blue")
if red~=cG then
OF.gamemodes.finish(OF.teams.result_text(red,cG),
OF.gamemodes.team_winner(OF.teams.find(red>cG and"red"or"blue")))
return true
end
if OF.gamemodes.option_now("tie")=="sudden"and(r.extra or 0)==0 then
r.rounds,r.extra=r.rounds+2,1
OF.util.publish(a0,r.rounds)
return false
end
if red>0 and math.abs(r.capT.red-r.capT.blue)>=0.5 then
local dg=r.capT.red<r.capT.blue and"red"or"blue"
OF.gamemodes.finish(OF.lang.fill("Level at @ each - the faster captures win.",tostring(red)),
OF.gamemodes.team_winner(OF.teams.find(dg)))
return true
end
OF.gamemodes.finish("A draw at @ each.",nil,red)
return true
end
local function ck(r)
if r.round>=r.rounds and cz(r)then return end
local bj=ag()
local at=bj~=nil and aw(bj)or nil
if at~=nil then OF.util.publish(aS,OF.gamemodes.pack_points({at}))end
r.round=r.round+1
r.phase,r.ends,r.started=R,now()+ab,now()
r.winner,r.reason="-","-"
ao(r)
aG(nil)
end
local function cN(r,bD)
if not OF.util.is_host()then return end
OF.gamemodes.publish(bD=="red"and bC or bl,P(bD)+a3(bD))
r.capT[bD]=(r.capT[bD]or 0)+math.max(0,now()-r.started)
bH(r,bD,"captured")
end
local function b7(bV)
if not OF.util.is_host()then return end
local cM=G()
if cM>=0 then aW,ai=cM,0 end
U=nil
if bV~=nil and N(0)then bV=OF.gamemodes.reachable_drop(bV)end
if bV==nil then
aG(nil)
return
end
OF.util.publish(aq,OF.gamemodes.pack_points({bV}))
OF.util.publish(ap,av)
ah=0
end
local function bh(aj)
if aj==nil then return false end
if OF.gamemodes.role(aj)~=X then return false end
if not OF.gamemodes.can_play(aj)then return false end
if not N(aj)then return false end
if b3(aj)then return false end
return ad(aj)~=nil
end
local function a6(dh,di)
if not OF.util.is_host()then return nil end
local best,bW=nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(X))do
local index=entry.localIndex
local dm=gNetworkPlayers[index]
local cX=dm~=nil and dm.globalIndex==aW
and ai<bI
if OF.gamemodes.can_play(index)and ad(index)==di
and N(index)and cw(index)and not cX then
local d=within(index,dh,aA)
if d~=nil and(bW==nil or d<bW)then best,bW=index,d end
end
end
return best
end
local function cl(bX,aY)
if not OF.util.is_host()then return end
if bX==nil or aY==nil then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="oneflag"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if a9~=nil and a9.here()then return end
local dn=gNetworkPlayers[aY.playerIndex]
if dn==nil or G()~=dn.globalIndex or aM>0 then return end
local a,v=ad(bX.playerIndex),ad(aY.playerIndex)
if a==nil or v==nil or a==v then return end
b7({x=aY.pos.x,y=aY.pos.y,z=aY.pos.z})
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not bn()then return end
if cc()==nil then return end
local bE,bY=O(),ag()
if bE==nil then return end
local r=aa()
if r==nil then
r={round=1,rounds=ba(),phase=aK,ends=now()+aI(),
started=now(),capT={red=0,blue=0},winner="-",reason="-",extra=0}
ao(r)
end
if r.phase==R then
if now()>=r.ends then
r.phase,r.started,r.ends=aK,now(),now()+aI()
ao(r)
end
return
end
if r.phase==aL then
if now()>=r.ends then ck(r)end
return
end
if aM>0 then aM=aM-1 end
ai=ai+1
local bu=G()
if now()>=r.ends then
local cO=bu>=0
if not cO or now()>=r.ends+aR then
bH(r,bE,"held")
return
end
end
if bu>=0 then
local bi=OF.util.local_from_global(bu)
if not bh(bi)then
b7(U)
return
end
local m=gMarioStates[bi]
U={x=m.pos.x,y=m.pos.y,z=m.pos.z}
local cY=ad(bi)
local cZ=cY==bY and aw(bY)or nil
if cZ~=nil and within(bi,cZ,am)~=nil then
cN(r,cY)
end
return
end
if bu==av then
ah=ah+1
if ah>=aH then
aG(nil)
return
end
local c_=bf()
local back=(c_~=nil and a5())and a6(c_,bE)or nil
if back~=nil then
aG(nil)
return
end
end
local c0=bu==av and bf()or cc()
if c0==nil then return end
local cm=a6(c0,bY)
if cm~=nil then
local dC=gNetworkPlayers[cm]
OF.util.publish(ap,dC.globalIndex)
OF.util.publish(aq,nil)
aM,ah=bP,0
local m=gMarioStates[cm]
U={x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
function mode.overtime()
return false
end
function mode.still_winnable()
return bn()
end
function mode.on_timeout()
if not bn()then
OF.gamemodes.finish("Nobody had a side to carry for.")
return
end
local r=aa()
if r~=nil then
r.extra=1
cz(r)
return
end
OF.gamemodes.finish("Time - a draw at @ each.",nil,P("red"))
end
function mode.standing(bw)
local dj=ad(bw)
if dj==nil then return nil end
return tostring(OF.util.score(bw))
end
function mode.say_near_if()
if not N(0)then return false end
local dp=gNetworkPlayers[0]
if dp==nil then return false end
local c1=aE()
if G()<0 and c1~=nil and within(0,c1,aA)~=nil then
return OF.gamemodes.say_near()
end
local bZ=ag()
if G()==dp.globalIndex and bZ~=nil and ae()==bZ
and within(0,aw(bZ),am)~=nil then
return OF.gamemodes.say_near()
end
return false
end
local function cn()
local co=ae()
if co==nil then return nil end
local spots=OF.gamemodes.zone_spawns(co,mode)
if spots==nil or spots[1]==nil then return nil end
local bL,me,k={},gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex,0
for _,entry in ipairs(OF.util.connected_players())do
if ad(entry.localIndex)==co then bL[#bL+1]=gNetworkPlayers[entry.localIndex].globalIndex end
end
table.sort(bL)
for i,g in ipairs(bL)do if g==me then k=i-1 end end
local cp=spots[(k%#spots)+1]
local x,y,z=cp.x,cp.y,cp.z
local dc=math.floor(k/#spots)
if dc>0 and not OF.util.on_planet()then
local a=dc*math.pi/3
local tx,tz=x+math.sin(a)*160,z+math.cos(a)*160
local ty=OF.util.optional("find_floor_height",nil,tx,y+160,tz)
if type(ty)=="number"and math.abs(ty-y)<120 then x,y,z=tx,ty,tz end
end
local yaw=cp.faceYaw
if yaw==nil then
local other=aw(bp[co])
if other~=nil then yaw=OF.util.yaw_toward(x,y,z,other.x,other.y,other.z)end
end
return x,y,z,yaw or 0
end
local function bF()
local role=OF.gamemodes.role(0)
if ae()==nil or role~=X or not N(0)then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then OF.spectate.stop()end
local m=gMarioStates[0]
if m~=nil then
m.health=0x880
m.hurtCounter=0
end
aB=0
local x,y,z,yaw=cn()
if x~=nil and OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(x,y+60,z,yaw)
if m~=nil then m.intendedYaw=yaw end
OF.util.camera_behind_soon()
end
return true
end
local function bK()
local r=aa()
if r==nil then return end
if r.round~=bg then
bg=r.round
if ay~=nil then ay=""end
end
if r.phase~=ay then
local was=ay
ay=r.phase
if r.phase==R then
bF()
elseif r.phase==aK and was==R then
OF.gamemodes.sound_go()
elseif r.phase==aL and r.reason=="held"and was~=nil
and OF.util.asks(OF.hud,"banner")then
local mine=ae()
OF.hud.banner("point",OF.lang.t("HELD"),
OF.lang.fill("Round @ to the defence",tostring(r.round)),
{side=mine~=nil and(mine==r.winner and"us"or"them")or nil})
end
end
if r.phase==R then
local left=math.ceil(r.ends-now())
if left>=1 and left<=ab and left~=aO then
aO=left
OF.gamemodes.round_sound(OF.gamemodes.count_sound(left))
end
else
aO=nil
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local r=aa()
if r~=nil and r.phase==R and OF.gamemodes.role(0)==X
and OF.util.asks(OF.input,"hold")then
OF.input.hold(m)
end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
bK()
mode.say_near_if()
local db=gNetworkPlayers[0]
local m=gMarioStates[0]
if db==nil or m==nil then return end
local aX=G()
local mine=ae()
local aQ=O()
if aQ~=al then
if aQ~=nil and al~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("sideswitch",nil,mine~=nil
and(mine==bp[aQ]and OF.lang.t("You attack now")or OF.lang.t("You defend now"))
or nil)
end
if aQ~=nil then
OF.gamemodes.cue(mine==bp[aQ]and"good"or"hazard")
end
al=aQ
end
if aX~=aF then
if aX==db.globalIndex then
OF.gamemodes.cue("good")
aP=mine~=nil and P(mine)or nil
elseif aF==db.globalIndex and aX==T then
ax=(OF.util.optional("get_global_timer",0)or 0)+cD
elseif aX>=0 and mine~=nil and aF<0 then
local b8=OF.util.local_from_global(aX)
local cA=b8~=nil and ad(b8)~=mine
if cA then OF.gamemodes.cue("hazard")end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("FLAG TAKEN"),nil,
{side=cA and"them"or"us",quiet=true})
end
end
aF=aX
end
if ax~=nil then
local c2=mine~=nil and P(mine)or nil
if c2~=nil and aP~=nil and c2>aP then
local row=gPlayerSyncTable[0]
OF.util.publish_row(0,"ofScore",OF.util.row_score(row)+1)
ax,aP=nil,nil
elseif(OF.util.optional("get_global_timer",0)or 0)>=ax then
ax,aP=nil,nil
end
end
if aX==av then aT=aT+1 else aT=0 end
local b_=m.hurtCounter or 0
if aX==db.globalIndex and m.action~=ACT_SHOT_FROM_CANNON then
local again=bT()-1
if b_>aB and again>0 then
m.hurtCounter=b_+(b_-aB)*again
b_=m.hurtCounter
end
end
aB=b_
end
local function aD(dl)
local cq=OF.util.asks(OF.teams,"find")and OF.teams.find(dl)or nil
if cq==nil then return 230,230,230 end
return cq.r,cq.g,cq.b
end
local J={id="flag",label="the flag",priority=90,
compass="offscreen"}
local ak={id="goal",ring={radius=am}}
local aC={}
function mode.targets(c3)
local _=c3
for i=#aC,1,-1 do aC[i]=nil end
if not N(0)then return nil end
local dq=gNetworkPlayers[0]
if dq==nil then return nil end
local mine=ae()
local bM=G()
local bo=bM==dq.globalIndex
if not bo then
local r,g,b=aD(O())
J.tone={r,g,b}
J.pos,J.player,J.ring=nil,nil,nil
if type(bM)=="number"and bM>=0 then
J.player=OF.util.local_from_global(bM)
else
J.pos=aE()
J.ring={radius=aA}
end
if J.pos~=nil or J.player~=nil then
aC[#aC+1]=J
end
end
local bx=ag()
local c4=bx~=nil and aw(bx)or nil
if c4~=nil then
local r,g,b=aD(bx)
ak.pos=c4
ak.tone={r,g,b}
ak.label=(mine==bx)and"your base"or"their goal"
ak.priority=bo and 95 or 40
ak.compass=bo and"offscreen"or"never"
aC[#aC+1]=ak
end
return aC
end
function mode.flag_side()
return bU()or"neutral"
end
function mode.scenery()
OF.gamemodes.hear_sides(P("red"),P("blue"))
local at=aE()
if at==nil or not N(0)then
OF.gamemodes.hide_token("oneflag")
return
end
local token=OF.gamemodes.mark_flag("oneflag",at,nil,mode.flag_side())
if token~=nil then
local dr=gNetworkPlayers[0]
local scale=1.0
if dr~=nil and G()==dr.globalIndex then scale=bJ end
OF.util.optional("obj_scale",nil,token,scale)
end
end
function mode.draw_rings()
if OF.util.asks(OF.markers,"ring")then return 0 end
if not N(0)or not OF.util.asks(OF.markers,"place_ring")then return 0 end
local dt=gNetworkPlayers[0]
local m=gMarioStates[0]
if dt==nil then return 0 end
local function b0(at)
if m==nil or m.pos==nil then return nil end
return(OF.util.place_gap(m.pos.x,m.pos.y,m.pos.z,at.x,at.y or m.pos.y,at.z))
end
local drawn=0
local mine=ae()
local b1=ag()
local at=aE()
if at~=nil and G()~=dt.globalIndex then
local r,g,b=aD(O())
OF.markers.place_ring(at,aA,{r=r,g=g,b=b,
distance=b0(at)})
drawn=drawn+1
end
local cH=b1~=nil and aw(b1)or nil
if cH~=nil then
local r,g,b=aD(b1)
OF.markers.place_ring(cH,am,{r=r,g=g,b=b,
distance=b0(cH)})
drawn=drawn+1
end
return drawn
end
local cB={round=nil,rounds=nil,lang=nil,text=nil}
local function bk(r)
local k,c5=cB,OF.lang.current()
if k.text==nil or k.round~=r.round or k.rounds~=r.rounds or k.lang~=c5 then
k.round,k.rounds,k.lang=r.round,r.rounds,c5
k.text=OF.lang.fill("Round @ of @",tostring(r.round),tostring(r.rounds))
end
return k.text
end
function mode.hud()
local mine=ae()
mode.draw_rings()
local bN=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local r=aa()
if r~=nil and r.phase==R then
local left=math.max(1,math.ceil(r.ends-now()))
local bottom=OF.gamemodes.draw_count_title(bk(r))
OF.gamemodes.draw_count_digit(left,0,bottom)
elseif r~=nil then
bN("round",bk(r),{prio=20,tone="info"})
end
local du=gNetworkPlayers[0]
local cI=G()
local cP=O()
if du~=nil and cI==du.globalIndex then
bN("carry",OF.lang.t("You have the flag"),{prio=60,tone="target"})
elseif mine~=nil and mine==cP then
if cI==av then
bN("return",OF.lang.t(bG()),{prio=70,tone="warn",
figure=math.max(0,math.ceil((aH-aT)/30))})
elseif cI>=0 then
bN("taken",OF.lang.t("Flag taken"),{prio=65,tone="bad",colour=true})
end
end
if mine~=nil and a3(mine)>1 then
if not aN and OF.util.asks(OF.hud,"banner")then
aN=true
OF.hud.banner("objective",OF.lang.t("DOUBLE POINTS"),OF.lang.t("Two behind"),
{side="us"})
end
else
aN=false
end
end
function mode.flag_icon()
local c6=G()
local b9=O()
if c6==T then return{icon="flag",tone=b9 or"ink",state="home"}end
if c6==av then return{icon="flag",tone=b9 or"ink",dim=true,state="dropped"}end
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
return{icon="flag",tone="warn",dim=math.floor(now/15)%2==1,state="carried"}
end
mode.AT_HOME=T
mode.read_round,mode.OVER_SECONDS,mode.COUNT_SECONDS=aa,az,ab
mode.DROPPED=av
mode.RETURN_FRAMES=aH
mode.defending=O
mode.on_tag=function(a,v)
return cl(gMarioStates[a],gMarioStates[v])
end
function mode.carries(bz)
local dv=bz~=nil and gNetworkPlayers[bz]or nil
return dv~=nil and G()==dv.globalIndex
end
function mode.may_attack(b2,c7)
if b2==nil or c7==nil then return false end
return not mode.carries(b2.playerIndex)
end
function mode.cluster()
local out=OF.gamemodes.side_cluster(P,nil)
if out==nil then return nil end
local c8=ag()
for _,cr in ipairs({out.left,out.right})do
if cr~=nil and cr.key~=nil and cr.key==c8 then
cr.icon=mode.flag_icon()
end
end
return out
end
function mode.clock_face()
local r=aa()
if r==nil then return nil end
if r.phase==aL then return{timer=0}end
local left=r.ends-now()
if r.phase==aK and left<=0 and G()>=0 then
return{text=OF.lang.t("OVERTIME")}
end
return{timer=math.max(0,left)}
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch the flag carrier - it drops")})
end
function mode.glows(bA)
if not mode.carries(bA)then return nil end
local cJ=OF.teams.of(bA)
return(cJ=="red"or cJ=="blue")and cJ or"target"
end
mode.contract={
syncKeys={"ofM_OfArea","ofM_OfBase","ofM_OfBlue","ofM_OfDrop","ofM_OfFlag",
"ofM_OfHome","ofM_OfLevel","ofM_OfRed","ofM_OfRound","ofM_OfTarget"},
death="fake",
respawn="base",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Captures","Deaths"},
controls={
{button="B",text="Punch"},
{button="A",text="Jump"},
},
rules="Timed rounds: one side defends the flag, the other carries it into their own base. "
.."A capture wins the round, the clock running out is the defence's. The sides swap every round.",
}
function mode.end_stat(key,i)
if key=="Captures"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
a9=OF.gm_ctf_kit(mode,{
classic={how=mode.how,blurb=mode.blurb,controls=mode.contract.controls,
endStats=mode.contract.endStats},
kit={
how="Timed rounds: each side attacks in half of them.\n"
.."One flag stands at the defending side's base.\n"
.."Attackers carry it into THEIR OWN base: a capture ends the round.\n"
.."What the carrier may fight with is set below.\n"
.."A carrier who goes down drops the flag.\n"
.."A defender's touch sends a loose flag home; the attack goes on.\n"
.."The clock runs out: the defence held the round.\n"
.."Pick a class; R fires, L aims, Y grenade, B flash bang.\n"
.."Only weapons hurt; kills and captures are your score.\n"
.."Most captures after the last round wins; level, the faster ones.",
blurb="timed rounds: one side defends the flag, the other steals it home - guns drawn",
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
},
endStats={"Score","Deaths"},
},
spawn={family="flag",wait=3,protect=0,own=false,
why="Capture the Flag's shooter numbers: three seconds at the base, held and untouchable, "
.."so the defence can stop a run; then three seconds of protection, broken by firing."},
hide={},
carrying=function()return mode.carries(0)end,
})
OF.gm_oneflag=a9
mode.drop_line=bG
OF.gamemodes.register(mode)
