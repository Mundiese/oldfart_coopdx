OF=OF or{}
local bg="ofM_SdState"
local aj="ofM_SdBomb"
local aN="ofM_SdSpots"
local J="fighting"
local ad="out"
local aQ=4
local bh=2
local aE=30
local az=3
local aU=5
local ao=2
local bi=5*30
local ba=math.floor(7.5*30)
local ab={two=120,twohalf=150,three=180}
local aa=330
local ci=300
local aF=170
local aM=500
local aR=1100
local bK,b5=1600,70
local bC=4500
local bD=0.5
local cH=140
local cR="metal_box_seg8_collision_08024C28"
local ai,R,O,ap="count","live","planted","over"
local cu,cI=0.5,1.5
local b1=1500
local bL,cJ=120,1.5
local bj="blue"
local function ag()return aQ end
local function bk()return aE end
local function aG()return bi end
local function aA()return ba end
local function d4(dX)
return dX~=nil and dX.key=="snd"
end
local G={round=nil,phase=nil,killSeq=0,nade=false,flash=false,
bar=0,defusing=false,asked=nil,watchAt=-1,heard=nil,
boomSeen=nil,credited=nil}
local host={scores={},lastKill={},defuseFrom=nil,plantFrom=nil,safe=nil,away={},hand={}}
local bl=1.0
function OF.gm_snd_defuse_grace(bb)
local er=bb~=nil and OF.util.local_from_global(bb)or nil
local es=er~=nil and gNetworkPlayers[er]or nil
local d5=es~=nil and tonumber(es.ping)or 0
return math.min(1.0,d5/1000+2/30)
end
local aB={objs={},soc={}}
local function a6()
if G.viewWas~=nil and OF.spectate~=nil then OF.spectate.view=G.viewWas end
G.viewWas=nil
end
local function now()
return OF.gamemodes.since_start()
end
local function other(d6)
return d6=="red"and"blue"or"red"
end
local function U(cv)
local key=OF.util.asks(OF.teams,"of")and OF.teams.of(cv)or nil
if key=="red"or key=="blue"then return key end
return nil
end
local function P(cw)
local et=gNetworkPlayers[cw]
return et~=nil and et.globalIndex or-1
end
local function aI(a1)
if type(a1)~="number"or a1<0 then return nil end
return OF.util.local_from_global(a1)
end
local bn,aV=nil,nil
local function N()
local text=gGlobalSyncTable[bg]
if type(text)~="string"or text==""then return nil end
if text==bn then return aV end
local f={}
for word in string.gmatch(text,"%S+")do f[#f+1]=word end
if#f<10 then return nil end
bn=text
aV={round=tonumber(f[1]),phase=f[2],at=tonumber(f[3]),
ends=tonumber(f[4]),wins={red=tonumber(f[5])or 0,blue=tonumber(f[6])or 0},
first=f[7],winner=f[8],reason=f[9],decider=tonumber(f[10])or-1}
return aV
end
local function cx(s)
return string.format("%.0f %s %.2f %.2f %.0f %.0f %s %s %s %.0f",s.round,s.phase,s.at,
s.ends,s.wins.red,s.wins.blue,s.first,s.winner or"-",s.reason or"-",
s.decider or-1)
end
local function X(round,first)
local block=math.floor(((round or 1)-1)/bh)
if block%2==0 then return first end
return other(first)
end
local function aJ(round)
return(round or 1)%bh==0
end
local function ae(dj)
dj=dj or N()
local dl=U(0)
if dj==nil or dl==nil then return nil end
return dl==X(dj.round,dj.first)and"attack"or"defend"
end
local bE=2500
local bG,a7=nil,nil
local function T()
local text=gGlobalSyncTable[aj]
if type(text)~="string"or text==""then return nil end
if text==bG then return a7 end
local f={}
for word in string.gmatch(text,"%S+")do f[#f+1]=word end
if#f<9 then return nil end
local bS={}
if f[10]~=nil and f[10]~="-"then
for g in string.gmatch(f[10],"%-?%d+")do bS[#bS+1]=tonumber(g)end
end
bG=text
a7={state=f[1],x=tonumber(f[2]),y=tonumber(f[3]),z=tonumber(f[4]),
carrier=tonumber(f[5])or-1,planter=tonumber(f[6])or-1,
defuser=tonumber(f[7])or-1,site=f[8],serial=tonumber(f[9])or 0,
victims=bS}
return a7
end
local function ah(b)
local dd=(b.victims~=nil and#b.victims>0)and table.concat(b.victims,",")or"-"
return string.format("%s %.0f %.0f %.0f %.0f %.0f %.0f %s %.0f %s",b.state,b.x or 0,b.y or 0,
b.z or 0,b.carrier or-1,b.planter or-1,b.defuser or-1,b.site or"-",
b.serial or 0,dd)
end
local bo,bp=nil,nil
local function spots()
local text=gGlobalSyncTable[aN]
if type(text)~="string"or text==""then return nil end
if text==bo then return bp end
local parts={}
for part in string.gmatch(text,"[^;]+")do parts[#parts+1]=part end
if#parts<5 then return nil end
local level,area=string.match(parts[1],"^(%-?%d+) (%-?%d+)$")
local function point(t)
local x,y,z=string.match(t or"","^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),
level=tonumber(level),area=tonumber(area)}
end
local out={defend=point(parts[2]),attack=point(parts[3]),
A=point(parts[4]),B=point(parts[5])}
if out.defend==nil or out.attack==nil or out.A==nil or out.B==nil then return nil end
bo,bp=text,out
return out
end
local function aS(a,b)
if a.y~=nil and b.y~=nil and OF.util.on_planet()then
return OF.util.place_gap(a.x,a.y,a.z,b.x,b.y,b.z)^2
end
return(a.x-b.x)^2+(a.z-b.z)^2
end
local function bq(px,py,pz,q)
if OF.util.on_planet()then
return OF.util.place_gap(px,py,pz,q.x,q.y or py,q.z)^2
end
return(px-q.x)^2+(pz-q.z)^2
end
local function ak(x,y,z)
local s=spots()
if s~=nil and not OF.gamemodes.in_place_room(s.A)then return nil end
local f=OF.util.optional("find_floor_height",nil,x,y+400,z)
if type(f)~="number"or f<y-800 then return nil end
return f
end
local cK={}
for _,name in ipairs({"SURFACE_DEATH_PLANE","SURFACE_BURNING","SURFACE_INSTANT_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_QUICKSAND","SURFACE_DEEP_MOVING_QUICKSAND",
"SURFACE_QUICKSAND","SURFACE_MOVING_QUICKSAND","SURFACE_VERTICAL_WIND"})do
if _G[name]~=nil then cK[_G[name]]=true end
end
local function aq(x,y,z)
local f=ak(x,y,z)
if f==nil or y-f>300 then return nil end
local dm=OF.util.optional("collision_find_floor",nil,x,y+80,z)
if dm~=nil and cK[dm.type]then return nil end
return f
end
local function br(a2,red,dn)
if(red==nil or dn==nil)and(a2==nil or#a2<2)then return nil end
local bd,b2=red,dn
if bd==nil or b2==nil then
local best=-1
for i=1,#a2 do
for j=i+1,#a2 do
local d=aS(a2[i],a2[j])
if d>best then best,bd,b2=d,a2[i],a2[j]end
end
end
end
local D=math.sqrt(aS(bd,b2))
local aW={}
for _,p in ipairs(a2 or{})do
local eu,eQ=math.sqrt(aS(p,bd)),math.sqrt(aS(p,b2))
if eu>=0.15*D and eu<=0.55*D and eQ>=0.5*D then aW[#aW+1]=p end
end
local A,B,cy=nil,nil,-1
for i=1,#aW do
for j=i+1,#aW do
local d=aS(aW[i],aW[j])
if d>cy then cy,A,B=d,aW[i],aW[j]end
end
end
if A==nil or math.sqrt(cy)<0.2*D then
local ux,uz=(b2.x-bd.x)/math.max(D,1),(b2.z-bd.z)/math.max(D,1)
local ev,ew=bd.x+ux*D*0.3,bd.z+uz*D*0.3
local half=math.max(400,D*0.25)
local made={}
for k,dp in ipairs({1,-1})do
local x,z=ev-uz*half*dp,ew+ux*half*dp
local y=ak(x,bd.y,z)
if y==nil then
local cn,nd=nil,nil
for _,p in ipairs(a2 or{})do
local d=(p.x-x)^2+(p.z-z)^2
if p~=bd and p~=b2 and(nd==nil or d<nd)then cn,nd=p,d end
end
made[k]=cn or{x=ev,y=bd.y,z=ew}
else
made[k]={x=x,y=y,z=z}
end
end
A,B=made[1],made[2]
end
return{defend=bd,attack=b2,A=A,B=B}
end
local bT=120
local b3=700
local cS=260
local function cL(p)
local half=400
for _,d in ipairs({{half,half},{-half,half},{half,-half},{-half,-half},
{half,0},{-half,0},{0,half},{0,-half}})do
local y=ak(p.x+d[1],p.y,p.z+d[2])
if y==nil or math.abs(y-p.y)>bT then return false end
end
return true
end
local function b6(p)
local open={}
for k=0,7 do
local a=k*math.pi/4
local x,z=p.x+math.sin(a)*b3,p.z+math.cos(a)*b3
local y=ak(x,p.y,z)
open[k]=y~=nil and math.abs(y-p.y)<=cS
end
local ways,all=0,true
for k=0,7 do
if not open[k]then all=false end
if open[k]and not open[(k+7)%8]then ways=ways+1 end
end
if all then return 8 end
return ways
end
local function bH(p)
local b7=0
if cL(p)then b7=b7+2 end
local ways=b6(p)
if ways>=2 then b7=b7+2 end
if ways>=2 and ways<=3 then b7=b7+1 end
return b7
end
local function aP(b8)
if b8==nil or b8[1]==nil or b8[2]==nil or b8[3]==nil then return nil end
local three={b8[1],b8[2],b8[3]}
local fits={bH(three[1]),bH(three[2]),bH(three[3])}
local best,bU,co=nil,-1,-1
for k=1,3 do
local i,j=(k%3)+1,((k+1)%3)+1
if i>j then i,j=j,i end
local dq=fits[i]+fits[j]
local dY=math.min(aS(three[k],three[i]),aS(three[k],three[j]))
if dq>bU or(dq==bU and dY>co)then
best,bU,co={atk=k,A=i,B=j},dq,dY
end
end
local dr,A,B=three[best.atk],three[best.A],three[best.B]
local cT,cU=(A.x+B.x)/2,(A.z+B.z)/2
local d7=(A.y+B.y)/2
local dx,dz=cT-dr.x,cU-dr.z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local back=OF.util.clamp(d*0.3,400,1500)
local c7=nil
for _,c in ipairs({{cT+dx/d*back,cU+dz/d*back},{cT,cU},
{A.x+dx/d*400,A.z+dz/d*400},
{B.x+dx/d*400,B.z+dz/d*400}})do
local y=ak(c[1],d7,c[2])
local clear=aS({x=c[1],z=c[2]},A)>aa*aa*2
and aS({x=c[1],z=c[2]},B)>aa*aa*2
if y~=nil and clear then c7={x=c[1],y=y,z=c[2]};break end
end
c7=c7 or{x=A.x,y=A.y,z=A.z}
return{defend=c7,attack=dr,A=A,B=B,from={best.A,best.B,best.atk}}
end
local function cz(level,area,s)
local function p(v)return string.format("%.0f %.0f %.0f",v.x,v.y,v.z)end
return string.format("%.0f %.0f;%s;%s;%s;%s",level or 0,area or 1,p(s.defend),p(s.attack),
p(s.A),p(s.B))
end
local function aX(s)
if OF.util.on_planet()then
return OF.gravplanet.toward(s.attack.x,s.attack.y,s.attack.z,s.defend.x,s.defend.y,s.defend.z,250,2)
end
local dx,dz=s.defend.x-s.attack.x,s.defend.z-s.attack.z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local x,z=s.attack.x+dx/d*250,s.attack.z+dz/d*250
return x,ak(x,s.attack.y,z)or s.attack.y,z
end
local function bs(bM,d8)
local s=spots()
local cV=U(bM)
if s==nil or cV==nil or d8==nil then return nil end
local dZ=cV==X(d8.round,d8.first)and"attack"or"defend"
local ax=dZ=="attack"and s.attack or s.defend
local bt=dZ=="attack"and s.defend or s.attack
local bw={}
for _,entry in ipairs(OF.util.connected_players())do
if U(entry.localIndex)==cV then bw[#bw+1]=P(entry.localIndex)end
end
table.sort(bw)
bw=OF.gamemodes.turned(bw)
local k=0
for i,g in ipairs(bw)do if g==P(bM)then k=i-1 end end
local x,y,z=ax.x,ax.y,ax.z
if k>0 then
local b4=math.floor((k-1)/6)
local a=(k-1)*math.pi/3+b4*0.5
local r=180+140*b4
if OF.util.on_planet()then
x,y,z=OF.gravplanet.around(ax.x,ax.y,ax.z,a,r,2)
else
local tx,tz=ax.x+math.sin(a)*r,ax.z+math.cos(a)*r
local ty=ak(tx,ax.y,tz)
if ty~=nil and math.abs(ty-ax.y)<300 then x,y,z=tx,ty,tz end
end
end
local yaw=OF.util.yaw_toward(x,y,z,bt.x,bt.y,bt.z)
or(atan2s~=nil and atan2s(bt.z-z,bt.x-x))or 0
return x,y,z,yaw
end
local cW=3
local function aK(d9)
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
if U(entry.localIndex)==d9 then
out[#out+1]=entry
end
end
return out
end
local function bx(ea)
local out={}
for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)
if(role==J or role==ad)and U(entry.localIndex)==ea then
out[#out+1]=entry
end
end
return out
end
local function aC(count)
local pick=OF.gamemodes.option_now("round")or"auto"
if ab[pick]~=nil then return ab[pick]end
return(count or 0)>=9 and ab.twohalf or ab.two
end
local function a8(cA)
local row=gPlayerSyncTable[cA]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local mode={
key="snd",
ownRounds=true,
tagRule="shooter",
spectate_rules={deadViews={eyes=true},deadEyes=true},
name="Search and Destroy",
blurb="plant the bomb or stop it - one life a round, first to four",
blurbTeams="plant the bomb or stop it - one life a round, first to four",
how="One side attacks, one defends; swap every two rounds.\n"
.."Attackers carry the bomb to site A or B.\n"
.."Hold B at the box 5 seconds to plant; letting go resets it.\n"
.."A planted bomb beeps faster; it goes off in 30 seconds.\n"
.."One at a time, defenders hold B 7.5 seconds to defuse.\n"
.."Down is out until the next round; watch your side.\n"
.."Hold D-pad left to drop the bomb for a teammate; a tap pings.\n"
.."Wipe them out, or defend until the clock runs out.\n"
.."One grenade (Y), one flash bang (B) a round.\n"
.."Pick a class; 100 health that comes back between hits.\n"
.."No friendly fire. First side to four rounds wins.",
aims={[J]="Plant the bomb, or stop them planting it."},
minPlayers=2,
sidesFrom=2,
teams="always",
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
spotKeys={"sdDefend","sdAttack","sdSiteA","sdSiteB"},
venueFamily="objective",
venueNeeds={
keys={sdDefend=8,sdAttack=8,sdSiteA=1,sdSiteB=1},
attackToSiteSeconds={12,18},siteGapShare=0.10,
defendToSiteSeconds={4,7},rotationShare=0.70,
siteFlat=800,siteWaysIn={2,3},siteCover={150,300,400,800},
siteHiddenFromAttack=true,sightlineMost=6000,lanes=3,
},
surveyOut=OF.gamemodes.BY_KEY~=nil and OF.gamemodes.BY_KEY.domination~=nil
and OF.gamemodes.BY_KEY.domination.surveyOut or nil,
room={sweep={"cannons"},rules={bubble=0}},
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
shooterKit=true,
noFriendlyFire=true,
noNametags=true,
symmetric=true,
caps={tiebreak=false},
outWord="Down",
rolesDiffer=true,
roleNoun=function()
local d_=ae(N())
if d_=="attack"then return"Attack"end
if d_=="defend"then return"Defend"end
return nil
end,
defaultLimit=(aQ*2-1)
*(ab.three+aE+az+aU+ao)+60,
music=SEQ_LEVEL_KOOPA_ROAD,
options={
OF.arms~=nil and OF.arms.LOADOUT_ROW or nil,
{key="round",name="How long a round runs",
help="the clock each round is played against",
choices={
{key="auto",name="for the lobby",
help="two minutes, two and a half from nine players"},
{key="two",name="two minutes",
help="most fights are settled inside a minute"},
{key="twohalf",name="two and a half minutes",
help="more time to work round to a site"},
{key="three",name="three minutes",
help="a slow, careful attack"},
}},
{key="replay",name="Replay at each round's end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played while the next round waits"},
{key="long",name="the last six seconds",
help="a longer look at how it was won"},
{key="off",name="no replay",
help="straight on to the next round"},
}},
},
}
mode.ROLE_FIGHT,mode.ROLE_OUT=J,ad
mode.WIN_ROUNDS,mode.BOMB_SECONDS=aQ,aE
mode.PLANT_FRAMES,mode.DEFUSE_FRAMES=bi,ba
mode.BOX_TOP=307*bD
mode.HOVER_GAP,mode.HOVER_BOB,mode.HOVER_SPIN=45,10,0x200
function mode.hover_y(top,frame)
return top+mode.HOVER_GAP+mode.HOVER_BOB*math.sin((frame or 0)/8)
end
mode.SITE_REACH,mode.CLAIM_SLACK=aa,aM
mode.crates=aB
mode.read_state,mode.read_bomb,mode.spots=N,T,spots
mode.attack_side,mode.derive_spots,mode.round_seconds=X,br,aC
mode.sites_from_points=aP
mode.my_job,mode.spawn_for=ae,bs
function mode.backstop(seconds)
local rounds=aQ*2-1
return rounds*(seconds+aE+az+aU+ao)+60
end
function mode.setup(players,cp)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,J)
end
if cp==nil or tonumber(cp.limit)==nil then
OF.gamemodes.set_round_clock(mode.backstop(aC(math.max(#players,9))))
end
host.scores,host.lastKill={},{}
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local function one(key)
local list=OF.gamemodes.surveyed_list(here,key)
return list~=nil and list[1]or nil
end
local own={defend=one("sdDefend"),attack=one("sdAttack"),
A=one("sdSiteA"),B=one("sdSiteB")}
local s=own
if own.defend==nil or own.attack==nil or own.A==nil or own.B==nil then
s=aP(OF.gamemodes.surveyed_list(here,"points"))
if s==nil then
s=br(OF.gamemodes.surveyed_list(here,"points",16),
one("ctfRed"),one("ctfBlue"))
end
end
if s==nil then
OF.util.publish(aN,nil)
return
end
OF.util.publish(aN,cz(here.level,here.area,s))
end
local bV,bz=nil,0
mode.leadPin={
keys=function()return{aN}end,
eye=function()
bz=bz+1
if bz<15 then return end
bz=0
local b=T()
if b==nil or b.state~="dropped"or OF.util.on_planet()then
bV=nil
return
end
local at=ah(b)
if at==bV then return end
bV=at
local f=aq(b.x,b.y,b.z)
local s=spots()
if f==nil or(s~=nil and f<s.attack.y-b1)then
OF.gamemodes.lead_tell("home",{at=at})
elseif math.abs(f-b.y)>4 then
OF.gamemodes.lead_tell("lay",{at=at,y=math.floor(f)})
end
end,
heard=function(tag,f)
local b=T()
if b==nil or b.state~="dropped"or ah(b)~=f.at then return end
b={state=b.state,x=b.x,y=b.y,z=b.z,carrier=b.carrier,planter=b.planter,
defuser=b.defuser,site=b.site,serial=b.serial,victims=b.victims}
if tag=="home"then
local s=spots()
if s==nil then return end
b.x,b.y,b.z=aX(s)
b.state="base"
elseif tag=="lay"and tonumber(f.y)~=nil then
b.y=tonumber(f.y)
else
return
end
OF.util.publish(aj,ah(b))
end,
}
function mode.late_join(a9)
if U(a9)==nil and OF.util.asks(OF.teams,"add_late")then
OF.teams.add_late(a9)
end
OF.gamemodes.set_role(a9,ad)
return ad
end
mode.seen=G
function mode.on_start()
for k in pairs(G)do G[k]=nil end
G.round,G.phase,G.killSeq=nil,nil,OF.shooter.kill_seq()
G.nade,G.flash,G.bar,G.defusing=false,false,0,false
G.asked,G.watchAt,G.heard,G.boomSeen,G.credited=nil,-1,nil,nil,nil
G.pickAt,G.droppedAt,G.fullAt,G.clutch,G.armBy,G.defBy=nil,nil,nil,nil,nil,nil
host.plantFrom,host.safe,host.away,host.hand=nil,nil,{},{}
OF.util.publish_row(0,"ofScore",0)
end
local function aD(s)OF.util.publish(bg,cx(s))end
local function cX(serial)
local s=spots()
local x,y,z=aX(s)
return{state="base",x=x,y=y,z=z,carrier=-1,planter=-1,defuser=-1,
site="-",serial=serial or 0,victims={}}
end
local function a3(b9)
host.lastKill={}
for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)
if U(entry.localIndex)~=nil and(role==J or role==ad)then
OF.gamemodes.set_role(entry.localIndex,J)
end
end
if b9.round==1 then
b9.phase,b9.at=R,now()
b9.ends=now()+aC(#OF.gamemodes.participants())
else
b9.phase,b9.at,b9.ends=ai,now(),now()+az
end
b9.winner,b9.reason,b9.decider="-","-",-1
aD(b9)
local b=T()
OF.util.publish(aj,ah(cX((b~=nil and b.serial or 0)+1)))
end
local function aO(cj,ca,reason,de)
cj.wins[ca]=(cj.wins[ca]or 0)+1
cj.phase,cj.at=ap,now()
cj.ends=now()+aU+(aJ(cj.round)and ao or 0)
cj.winner,cj.reason,cj.decider=ca,reason,de or-1
aD(cj)
end
local function bN()
for _,entry in ipairs(OF.gamemodes.participants())do
local g,k=P(entry.localIndex),a8(entry.localIndex)
local was=host.scores[g]
if was~=nil and k>was then
local dt=U(entry.localIndex)
if dt~=nil then host.lastKill[dt]=g end
end
host.scores[g]=k
end
end
local function aY()
local s=spots()
return s~=nil and OF.gamemodes.in_place_room(s.A)
end
local function aZ(b,x,y,z)
if OF.util.on_planet()then
if x==nil then
local s=spots()
if s==nil then return b.x,b.y,b.z,true end
local hx,hy,hz=aX(s)
return hx,hy,hz,true
end
local gx,gy,gz=OF.util.planet_ground(x,y,z,2)
return gx,gy,gz,false
end
if not aY()then
if x==nil then return b.x,b.y,b.z,false end
return x,y,z,false
end
local cb=host.safe
if(x==nil or aq(x,y,z)==nil)and cb~=nil and cb.serial==b.serial then
x,y,z=cb.x,cb.y,cb.z
end
local s=spots()
local f=x~=nil and aq(x,y,z)or nil
if f==nil or(s~=nil and f<s.attack.y-b1)then
if s==nil then return b.x,b.y,b.z,true end
local eR,eS,eT=aX(s)
return eR,eS,eT,true
end
return x,f,z,false
end
mode.land_bomb=aZ
local function eb(ec,b)
local bW={}
local ck=X(ec.round,ec.first)
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil
and(m.pos.x-b.x)^2+(m.pos.y-b.y)^2+(m.pos.z-b.z)^2
<aR*aR then
bW[#bW+1]=P(entry.localIndex)
end
end
b.state,b.victims,b.defuser="boom",bW,-1
OF.util.publish(aj,ah(b))
aO(ec,ck,"boom",b.planter)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if spots()==nil then
OF.gamemodes.abandon("There is no room here for two sides and two bomb sites.")
return
end
local st=N()
if st==nil then
st={round=1,wins={red=0,blue=0},first=bj}
a3(st)
return
end
st={round=st.round,phase=st.phase,at=st.at,ends=st.ends,
wins={red=st.wins.red,blue=st.wins.blue},first=st.first,
winner=st.winner,reason=st.reason,decider=st.decider}
bN()
local t=now()
local cc=X(st.round,st.first)
local cq=other(cc)
local b=T()
if st.phase==ai then
if t>=st.ends then
st.phase,st.at=R,t
st.ends=t+aC(#OF.gamemodes.participants())
aD(st)
end
return
end
if st.phase==ap then
if t<st.ends then return end
if st.wins.red>=ag()or st.wins.blue>=ag()then
local cB=st.wins.red>=ag()and"red"or"blue"
OF.gamemodes.finish(OF.lang.fill("@ won the match, @.",
OF.teams.side_name(cB),st.wins[cB].."-"..st.wins[other(cB)]),
OF.gamemodes.team_winner(OF.teams.find(cB)))
return
end
st.round=st.round+1
a3(st)
return
end
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local g=P(entry.localIndex)
if OF.util.can_play(entry.localIndex)then
host.away[g]=nil
elseif host.away[g]==nil then
host.away[g]=t
elseif t-host.away[g]>cW then
host.away[g]=nil
OF.gamemodes.set_role(entry.localIndex,ad)
end
end
if b~=nil then
local changed=false
if b.state=="carried"then
local li=aI(b.carrier)
local m=li~=nil and gMarioStates[li]or nil
if li==nil or OF.gamemodes.role(li)~=J or not OF.util.can_play(li)
or U(li)~=cc then
local x,y,z=nil,nil,nil
if li~=nil and m~=nil and m.pos~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
b.x,b.y,b.z=aZ(b,x,y,z)
b.state,b.carrier,b.planter="dropped",-1,-1
host.plantFrom=nil
changed=true
elseif m~=nil and m.pos~=nil and aY()and OF.util.on_planet()then
local eU,eV,eW=OF.util.planet_ground(m.pos.x,m.pos.y,m.pos.z,2)
host.safe={serial=b.serial,x=eU,y=eV,z=eW}
elseif m~=nil and m.pos~=nil and aY()then
local f=aq(m.pos.x,m.pos.y,m.pos.z)
if f~=nil and m.pos.y-f<120 then
host.safe={serial=b.serial,x=m.pos.x,y=f,z=m.pos.z}
end
end
elseif b.state=="dropped"and aY()and not OF.util.on_planet()
and aq(b.x,b.y,b.z)==nil then
b.x,b.y,b.z=aZ(b,nil,nil,nil)
b.state="base"
changed=true
elseif b.state=="planted"and b.defuser>=0 then
local du=aI(b.defuser)
local m=du~=nil and gMarioStates[du]or nil
if du==nil or OF.gamemodes.role(du)~=J or not OF.util.can_play(du)
or m==nil or m.pos==nil
or bq(m.pos.x,m.pos.y,m.pos.z,b)>aM*aM then
b.defuser=-1
changed=true
end
end
if changed then OF.util.publish(aj,ah(b))end
end
local bX=st.phase==O
if bX and t>=st.ends and b~=nil
and not(b.defuser>=0 and t<st.ends+OF.gm_snd_defuse_grace(b.defuser))then
eb(st,b)
return
end
if#aK(cq)==0 and#bx(cq)>0 then
aO(st,cc,"wipe",host.lastKill[cc])
return
end
if not bX and#aK(cc)==0 and#bx(cc)>0 then
aO(st,cq,"wipe",host.lastKill[cq])
return
end
if(not bX or b==nil)and t>=st.ends then
aO(st,cq,"time",host.lastKill[cq]or host.lastKill[cc])
end
end
function mode.claim_reach(kind)
return(kind=="pick"and aF or aa)+aM
end
local cC={defuse=true,release=true,["planting A"]=true,["planting B"]=true}
local function am(word)
local n=math.max((G.handLast or-1)+1,math.floor(OF.gamemodes.since_start()*1000))
G.handLast=n
return word.." @"..n
end
mode.hand_word=am
function mode.on_claim(al,what)
if not OF.util.is_host()then return false end
if type(what)~="string"then return false end
local word,stamp=string.match(what,"^(.-) @(%d+)$")
if word~=nil and cC[word]then
local gi=P(al)
local n=tonumber(stamp)
if gi==nil or n==nil then return false end
if host.hand[gi]~=nil and n<host.hand[gi]then return false end
host.hand[gi]=n
what=word
end
local a4,b,s=N(),T(),spots()
if a4==nil or b==nil or s==nil then return false end
if OF.gamemodes.role(al)~=J or not OF.util.can_play(al)then
return false
end
local m=gMarioStates[al]
if m==nil or m.pos==nil then return false end
local g=P(al)
local dv=X(a4.round,a4.first)
local mine=U(al)
local function near(p,c8)
return bq(m.pos.x,m.pos.y,m.pos.z,p)<=c8*c8
end
b={state=b.state,x=b.x,y=b.y,z=b.z,carrier=b.carrier,planter=b.planter,
defuser=b.defuser,site=b.site,serial=b.serial,victims={}}
if what=="pick"then
if a4.phase~=R or mine~=dv then return false end
if b.state~="base"and b.state~="dropped"then return false end
if not near(b,mode.claim_reach("pick"))then return false end
b.state,b.carrier,b.planter="carried",g,-1
host.safe={serial=b.serial,x=b.x,y=b.y,z=b.z}
elseif what=="drop"then
if a4.phase~=R or b.state~="carried"or b.carrier~=g then return false end
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)*math.pi/0x8000
local x,z=m.pos.x+math.sin(yaw)*bL,m.pos.z+math.cos(yaw)*bL
if OF.util.on_planet()or aq(x,m.pos.y,z)==nil then x,z=m.pos.x,m.pos.z end
b.x,b.y,b.z=aZ(b,x,m.pos.y,z)
b.state,b.carrier,b.planter="dropped",-1,-1
host.plantFrom=nil
elseif what=="planting A"or what=="planting B"then
local ed=what=="planting A"and"A"or"B"
if a4.phase~=R or b.state~="carried"or b.carrier~=g then return false end
if not near(s[ed],mode.claim_reach("plant"))then return false end
if b.planter~=g then host.plantFrom=now()end
b.planter=g
elseif what=="plant A"or what=="plant B"then
local cd=what=="plant A"and"A"or"B"
if a4.phase~=R or b.state~="carried"or b.carrier~=g then return false end
if not near(s[cd],mode.claim_reach("plant"))then return false end
if b.planter~=g or host.plantFrom==nil
or now()-host.plantFrom<aG()/30-bl then
return false
end
host.plantFrom=nil
b.state,b.carrier,b.planter,b.site="planted",-1,g,cd
b.x,b.y,b.z=OF.util.lift_point(s[cd].x,s[cd].y,s[cd].z,mode.BOX_TOP)
a4={round=a4.round,phase=O,at=now(),ends=now()+bk(),
wins=a4.wins,first=a4.first,winner="-",reason="-",decider=-1}
OF.util.publish(aj,ah(b))
aD(a4)
return true
elseif what=="defuse"then
if a4.phase~=O or mine==dv or b.state~="planted"then return false end
if b.defuser>=0 and b.defuser~=g then return false end
if not near(b,mode.claim_reach("defuse"))then return false end
if b.defuser~=g then host.defuseFrom=now()end
b.defuser=g
elseif what=="release"then
if b.defuser==g then
b.defuser=-1
elseif b.state=="carried"and b.planter==g then
b.planter,host.plantFrom=-1,nil
else
return false
end
elseif what=="defused"then
if a4.phase~=O or b.state~="planted"or b.defuser~=g then return false end
if host.defuseFrom==nil or now()-host.defuseFrom<aA()/30-bl then
return false
end
b.state,b.defuser="defused",-1
OF.util.publish(aj,ah(b))
local copy={round=a4.round,phase=a4.phase,at=a4.at,ends=a4.ends,
wins={red=a4.wins.red,blue=a4.wins.blue},first=a4.first}
aO(copy,other(dv),"defuse",g)
return true
else
return false
end
OF.util.publish(aj,ah(b))
return true
end
function mode.is_my_bomb()
local b=T()
return b~=nil and b.state=="carried"and b.carrier==P(0)
end
function mode.comms_hold()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local ex=N()
if ex==nil or ex.phase~=R then return false end
if OF.gamemodes.role(0)~=J or not mode.is_my_bomb()then return false end
G.droppedAt,G.dropLeft=now(),false
OF.gamemodes.claim("drop")
return true
end
function mode.kit_allows(kind)
local ee=N()
if ee==nil or(ee.phase~=R and ee.phase~=O)then return false end
if OF.gamemodes.role(0)~=J then return false end
if kind=="grenade"then return not G.nade end
if kind=="flash"then return not G.flash end
return true
end
function mode.kit_spent(kind)
if kind=="grenade"then G.nade=true end
if kind=="flash"then G.flash=true end
end
local function aL(m,ef)
local s=spots()
local p=s~=nil and s[ef]or nil
if p==nil or m==nil or m.pos==nil then return false end
local across,over=OF.util.place_gap(m.pos.x,m.pos.y,m.pos.z,p.x,p.y,p.z)
return across<=aa and math.abs(over)<ci
end
mode.at_site=aL
local function cr(m,dP,b)
if m==nil or m.controller==nil or dP==nil or b==nil then return nil end
if OF.gamemodes.role(0)~=J or not OF.util.can_play(0)then return nil end
local pad=m.controller
if not OF.util.has_flag(pad.buttonDown or 0,B_BUTTON)then return nil end
if OF.util.has_flag(pad.buttonDown or 0,L_TRIG)then return nil end
local me=P(0)
if dP.phase==R and b.state=="carried"and b.carrier==me then
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if aL(m,"A")then return"plant A"end
if aL(m,"B")then return"plant B"end
elseif dP.phase==O and b.state=="planted"and ae(dP)=="defend"
and aL(m,b.site)then
return"defuse"
end
return nil
end
mode.bar_job=cr
function mode.bar_share()
local d0=G.barJob
if d0==nil then return nil end
local full=d0=="defuse"and aA()or aG()
return OF.util.clamp(G.bar/full,0,1)
end
function mode.bar_words()
local dw=G.barJob
if dw==nil then return nil end
local full=dw=="defuse"and aA()or aG()
local left=string.format("%.1f",math.max(0,full-G.bar)/30)
return OF.lang.fill(dw=="defuse"and"Defusing... @ s"or"Planting... @ s",left)
end
function mode.prompt_now()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.gamemodes.role(0)~=J or not OF.util.can_play(0)then return nil end
local dQ,b,m=N(),T(),gMarioStates[0]
if dQ==nil or b==nil or m==nil then return nil end
local me=P(0)
local word=nil
if dQ.phase==R and b.state=="carried"and b.carrier==me
and(aL(m,"A")or aL(m,"B"))then
word="Plant"
elseif dQ.phase==O and b.state=="planted"and ae(dQ)=="defend"
and aL(m,b.site)and(b.defuser<0 or b.defuser==me)then
word="Defuse"
end
if word==nil then return nil end
local share=nil
if G.barJob~=nil then share=mode.bar_share()end
return"attack",word,share
end
function mode.b_claimed()
local ok,a=pcall(mode.prompt_now)
return ok and a~=nil
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
mode.follow_the_round(m)
local dR=N()
if dR==nil then return end
if dR.phase==ai and OF.gamemodes.role(0)==J then
OF.input.hold(m)
return
end
local b=T()
if dR.phase==R and b~=nil and b.state=="carried"and b.carrier==P(0)
and OF.gamemodes.role(0)==J and OF.util.asks(OF.input,"pressed")
and not OF.util.menu_has_screen()
and not(OF.util.asks(OF.quickchat,"side_may")and OF.quickchat.side_may())then
OF.input.poll(m)
if OF.input.pressed(L_JPAD)then
G.droppedAt,G.dropLeft=now(),false
OF.gamemodes.claim("drop")
end
end
local d1=cr(m,dR,b)
G.padJob=d1
if d1~=nil then
OF.input.hold(m)
OF.input.take(m,B_BUTTON)
end
end
local function bY(eX)
G.nade,G.flash,G.bar,G.barJob,G.defusing=false,false,0,nil,false
G.asked,G.watchAt,G.boomSeen=nil,-1,nil
G.pickAt,G.droppedAt,G.fullAt,G.clutch=nil,nil,nil,nil
local role=OF.gamemodes.role(0)
if U(0)==nil or(role~=J and role~=ad)then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then
OF.spectate.stop()
end
a6()
local m=gMarioStates[0]
if m~=nil then
m.health=0x880
m.hurtCounter=0
end
local x,y,z,yaw=bs(0,eX)
if x~=nil and OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(x,y+60,z,yaw)
OF.util.camera_behind_soon()
end
end
local function say(kind,word,sub,eg)
if not OF.util.asks(OF.hud,"banner")then return nil end
return OF.hud.banner(kind,word,sub,{side=eg})
end
mode.say=say
local function ce(dS)
if OF.util.asks(OF.gamemodes,"score_sub")then
return OF.gamemodes.score_sub(dS.wins.red or 0,dS.wins.blue or 0)
end
return tostring(dS.wins.red or 0).." - "..tostring(dS.wins.blue or 0)
end
local function bO(cM)
local ey=ae(cM)
local mine=U(0)
local won=mine==cM.winner
if mine=="red"or mine=="blue"then
say("point",won and OF.lang.t("ROUND WON")or OF.lang.t("ROUND LOST"),ce(cM),
won and"us"or"them")
else
say("point",OF.lang.fill("@ TAKE IT",string.upper(OF.lang.t(OF.teams.side_name(cM.winner)))),
ce(cM))
end
OF.gamemodes.cue(won and"good"or"bad")
if aJ(cM.round)and cM.wins.red<ag()and cM.wins.blue<ag()then
OF.gamemodes.round_sound(OF.sounds.CHIME)
end
if not OF.gamemodes.option_is("replay","off")and OF.util.asks(OF.replay,"start_ending")
and ey~=nil then
OF.replay.start_ending()
end
end
mode.BEEP_SOUND=SOUND_GENERAL_WATER_LEVEL_TRIG
mode.DEFUSE_SOUND=SOUND_GENERAL2_PURPLE_SWITCH
mode.BEEP_SLOW,mode.BEEP_FAST=1.0,0.3
mode.BEEP_RUSH,mode.BEEP_DOUBLE=15,3
mode.BEEP_ECHO=0.1
mode.ARM_SOUND=SOUND_GENERAL_DOOR_INSERT_KEY
mode.DEFUSE_START_SOUND=SOUND_GENERAL_DOOR_TURN_KEY
mode.DEFUSE_TICK_SOUND=SOUND_GENERAL2_ROTATING_BLOCK_CLICK
mode.CANCEL_SOUND=SOUND_GENERAL_BUTTON_PRESS
mode.LAST_SOUND=SOUND_GENERAL_BIG_CLOCK
mode.ARM_EVERY,mode.DEFUSE_EVERY,mode.BEEP_LAST=1.25,1.5,10
function mode.beep_gap(left)
if left<=mode.BEEP_DOUBLE then return mode.BEEP_FAST,true end
if left>=mode.BEEP_RUSH then return mode.BEEP_SLOW,false end
local share=(left-mode.BEEP_DOUBLE)/(mode.BEEP_RUSH-mode.BEEP_DOUBLE)
return mode.BEEP_FAST+(mode.BEEP_SLOW-mode.BEEP_FAST)*share,false
end
function mode.bomb_source()
local token=OF.gamemodes.tokens~=nil and OF.gamemodes.tokens.sdbomb or nil
if token==nil or token.activeFlags==0 then return nil end
return token
end
function mode.hear_the_bomb(b,eh)
if b==nil or eh==nil then return nil end
if b.state=="defused"then
if G.defuseHeard==b.serial then return nil end
G.defuseHeard,G.beepNext,G.beepEcho=b.serial,nil,nil
return OF.gamemodes.round_sound_from(mode.bomb_source(),mode.DEFUSE_SOUND)
end
if eh.phase~=O or b.state~="planted"then
G.beepNext,G.beepEcho=nil,nil
return nil
end
local t=now()
local left=eh.ends-t
if left<=0 then return nil end
if G.beepSerial~=b.serial then
G.beepSerial,G.beepNext,G.beepEcho=b.serial,t,nil
end
local dA=false
if G.beepEcho~=nil and t>=G.beepEcho then
G.beepEcho,dA=nil,true
end
if G.beepNext~=nil and t>=G.beepNext then
local ez,dB=mode.beep_gap(left)
G.beepNext=t+ez
if dB then G.beepEcho=t+mode.BEEP_ECHO end
dA=true
end
if not dA then return nil end
G.flashAt=t
if left<=mode.BEEP_LAST then
OF.gamemodes.round_sound_throttled("sdlast",2,mode.LAST_SOUND,mode.bomb_source())
end
return OF.gamemodes.round_sound_throttled("sdbeep",2,mode.BEEP_SOUND,
mode.bomb_source())
end
function mode.hear_the_hands(b)
if b==nil then return nil end
local t=now()
local played=nil
local bA=b.state=="carried"and b.planter>=0 and b.planter or nil
local cY=nil
local ei=aI(bA or b.carrier)
if ei~=nil and gMarioStates[ei]~=nil then cY=gMarioStates[ei].marioObj end
if bA~=nil then
if G.armBy~=bA or t>=(G.armNext or 0)then
G.armBy,G.armNext=bA,t+mode.ARM_EVERY
played=OF.gamemodes.round_sound_from(cY,mode.ARM_SOUND)
end
elseif G.armBy~=nil then
G.armBy=nil
if b.state=="carried"then played=OF.gamemodes.round_sound_from(cY,mode.CANCEL_SOUND)end
end
local bZ=b.state=="planted"and b.defuser>=0 and b.defuser or nil
if bZ~=nil then
if G.defBy~=bZ then
G.defBy,G.defNext=bZ,t+mode.DEFUSE_EVERY
played=OF.gamemodes.round_sound_from(mode.bomb_source(),mode.DEFUSE_START_SOUND)
elseif t>=(G.defNext or 0)then
G.defNext=t+mode.DEFUSE_EVERY
played=OF.gamemodes.round_sound_from(mode.bomb_source(),mode.DEFUSE_TICK_SOUND)
end
elseif G.defBy~=nil then
G.defBy=nil
if b.state=="planted"then
played=OF.gamemodes.round_sound_from(mode.bomb_source(),mode.CANCEL_SOUND)
end
end
return played
end
function mode.blast_takes_me(b)
local m=gMarioStates[0]
if b==nil or m==nil or m.pos==nil then return false end
if OF.gamemodes.role(0)~=J or not OF.util.can_play(0)then return false end
local dx,dy,dz=m.pos.x-b.x,m.pos.y-b.y,m.pos.z-b.z
local eA=dx*dx+dy*dy+dz*dz
if eA>=bK*bK then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
if eA>=aR*aR then
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
if OF.util.asks(OF.arms,"hurt_self")then OF.arms.hurt_self(b5,OF.lang.t("The bomb got you"))end
OF.util.optional("set_mario_action",nil,m,ACT_HARD_BACKWARD_AIR_KB or ACT_BACKWARD_AIR_KB,0)
m.vel.x,m.vel.z,m.vel.y=dx/d*45,dz/d*45,40
m.forwardVel=-45
return"hurt"
end
if not OF.util.asks(OF.powerups,"apply")then return false end
OF.powerups.apply("standing",{q=1})
return true
end
local av={}
OF.gamemodes.hook("snd",HOOK_ON_LEVEL_INIT,function()av={}end)
local function bF()
for i=#av,1,-1 do
local e=av[i]
e.age=e.age+1
local o=e.o
if e.age>10 or o==nil or o.activeFlags==0 then
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
table.remove(av,i)
else
o.oAnimState=e.age
OF.util.optional("obj_scale",nil,o,3+e.age*0.25)
end
end
return#av
end
mode.blast_frame=bF
local function b_(b,eB)
bF()
if b==nil or b.state~="boom"or G.boomSeen==b.serial then return end
G.boomSeen=b.serial
for k=0,4 do
local a=k*math.pi*2/5
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_EXPLOSION,
b.x+math.sin(a)*250*math.min(k,1),b.y+80,b.z+math.cos(a)*250*math.min(k,1),nil)
if o~=nil then
OF.util.optional("obj_scale",nil,o,3)
av[#av+1]={o=o,age=0}
end
end
OF.gamemodes.round_sound(SOUND_GENERAL2_BOBOMB_EXPLOSION)
mode.blast_takes_me(b)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil
and bq(m.pos.x,m.pos.y,m.pos.z,b)<bC*bC then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)
end
if b.planter==P(0)and G.credited~=b.serial then
G.credited=b.serial
local cZ=other(X(eB.round,eB.first))
local taken=0
for _,g in ipairs(b.victims)do
local eC=aI(g)
if eC~=nil and U(eC)==cZ then taken=taken+1 end
end
if taken>0 then
OF.util.publish_row(0,"ofScore",a8(0)+taken)
say("medal","+"..tostring(taken))
end
end
end
local cl=20
local function bP(m)
if not OF.util.asks(OF.spectate,"start")then return nil end
local dC=U(0)
local a_=dC~=nil and aK(dC)or{}
if#a_==0 then a_=OF.gamemodes.with_role(J)end
local frame=OF.util.optional("get_global_timer",0)or 0
local wanted=false
if OF.util.asks(OF.input,"pressed")and not OF.util.menu_has_screen()then
OF.input.poll(m)
wanted=OF.input.pressed(L_JPAD)
end
local target=OF.spectate.target
local c_=OF.spectate.is_active()
local a0=false
if c_ and type(target)=="number"then
for _,entry in ipairs(a_)do
if P(entry.localIndex)==target then a0=true break end
end
end
if#a_==0 then return nil end
if G.watchAt<0 then G.watchAt=frame+cl end
if(not a0 and frame>=G.watchAt)or wanted then
local pick=a_[1]
if wanted and a0 then
for i,entry in ipairs(a_)do
if P(entry.localIndex)==target then
pick=a_[(i%#a_)+1]
end
end
end
OF.spectate.start(P(pick.localIndex))
if G.viewWas==nil and OF.spectate.is_active()then
G.viewWas=OF.spectate.view or"chase"
if OF.util.asks(OF.spectate,"view_allowed")and OF.spectate.view_allowed("eyes")then
OF.spectate.view="eyes"
end
end
return P(pick.localIndex)
end
return a0 and target or nil
end
mode.watch_side=bP
function mode.follow_the_round(m)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local ay=N()
if ay==nil then return end
local b=T()
if ay.round~=G.round then
G.round=ay.round
G.phase=nil
end
if ay.phase~=G.phase then
local was=G.phase
G.phase=ay.phase
if ay.phase==ai then bY(ay)
elseif ay.phase==R and was==ai then OF.gamemodes.sound_go()
elseif ay.phase==O then
say("objective",OF.lang.t("BOMB PLANTED"),
OF.lang.fill("Site @",b~=nil and b.site or"?"),
ae(ay)=="attack"and"us"or(ae(ay)=="defend"and"them"or nil))
elseif ay.phase==ap then bO(ay)end
end
if b~=nil and b.state=="defused"and G.defusedSaid~=b.serial then
G.defusedSaid=b.serial
say("objective",OF.lang.t("DEFUSED"),nil,
ae(ay)=="defend"and"us"or(ae(ay)=="attack"and"them"or nil))
end
if ay.phase==ap and aJ(ay.round)
and ay.wins.red<ag()and ay.wins.blue<ag()
and now()>=ay.ends-ao-1 and G.switchSaid~=ay.round then
G.switchSaid=ay.round
local next=X(ay.round+1,ay.first)==U(0)
say("sideswitch",nil,U(0)~=nil
and(next and OF.lang.t("You attack now")or OF.lang.t("You defend now"))or nil)
end
b_(b,ay)
mode.hear_the_bomb(b,ay)
mode.hear_the_hands(b)
if b~=nil and b.serial==G.bombSerial and b.state=="base"and G.bombState=="dropped"
and ae(ay)=="attack"then
say("objective",OF.lang.t("BOMB RETURNED"),nil,"us")
end
if b~=nil then G.bombSerial,G.bombState=b.serial,b.state end
mode.clutch_now(ay)
if ay.phase==ai then
local left=math.ceil(ay.ends-now())
if left>=1 and left<=az and left~=G.heard then
G.heard=left
OF.gamemodes.round_sound(OF.gamemodes.count_sound(left))
end
return
end
G.heard=nil
if ay.phase==R then
OF.gamemodes.cue("tick",nil,"sdclock",math.ceil(ay.ends-now()))
end
if m~=nil and OF.gamemodes.role(0)==ad then
bP(m)
else
G.watchAt=-1
end
end
function mode.clutch_now(dD)
if dD==nil or(dD.phase~=R and dD.phase~=O)then return nil end
local found,cs=nil,nil
for _,bu in ipairs({"red","blue"})do
local cN=#aK(other(bu))
if#aK(bu)==1 and cN>=1 and#bx(bu)>1 then
G.clutch=G.clutch or{}
if G.clutch[bu]~=dD.round then
G.clutch[bu]=dD.round
OF.gamemodes.cue("hazard",nil,"sdclutch"..bu)
end
if found==nil or bu==U(0)then found,cs=bu,cN end
end
end
return found,cs
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local dE=N()
if dE==nil then return end
local b=T()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=J then return end
if not OF.util.can_play(0)then return end
if dE.phase~=R and dE.phase~=O then return end
local shooter=OF.shooter
shooter.work_the_sprint(m)
if shooter.watch_the_bolt()then
shooter.shot_feedback(m)
m.invincTimer=0
end
shooter.throw_flash(m)
shooter.hear_the_grenades(m)
shooter.work_the_fuse(m)
shooter.watch_the_air()
local seq=shooter.kill_seq()
if seq>G.killSeq then
OF.util.publish_row(0,"ofScore",a8(0)+(seq-G.killSeq))
G.killSeq=seq
end
if b==nil then return end
local me=P(0)
local t=now()
local near=bq(m.pos.x,m.pos.y,m.pos.z,b)<aF*aF
and math.abs(m.pos.y-b.y)<250
if G.droppedAt~=nil and not G.dropLeft and(not near or b.state~="dropped")then
G.dropLeft=true
end
if dE.phase==R and ae(dE)=="attack"
and(b.state=="base"or b.state=="dropped")and near
and(G.droppedAt==nil or G.dropLeft)and t-(G.droppedAt or-99)>=cJ
and t-(G.pickAt or-99)>=cu then
G.pickAt=t
OF.gamemodes.claim("pick")
end
local aH=G.padJob
G.padJob=nil
if aH~=G.barJob then
if G.barJob=="defuse"and b.defuser==me then OF.gamemodes.claim(am("release"))end
if G.barJob~=nil and G.barJob~="defuse"and b.state=="carried"and b.planter==me then
OF.gamemodes.claim(am("release"))
end
G.barJob,G.bar,G.fullAt,G.askAt,G.barAt=aH,0,nil,t,t-1/30
if aH=="defuse"then OF.gamemodes.claim(am("defuse"))end
if aH~=nil and aH~="defuse"then
OF.gamemodes.claim(am("planting "..string.sub(aH,-1)))
end
end
if aH==nil then return end
local df=(aH=="defuse"and b.defuser==me)or(aH~="defuse"and b.planter==me)
if not df and t-(G.askAt or-99)>=cu then
G.askAt=t
OF.gamemodes.claim(am(aH=="defuse"and"defuse"or("planting "..string.sub(aH,-1))))
end
if aH=="defuse"and b.defuser~=me then
G.bar,G.barAt=0,t
return
end
local full=aH=="defuse"and aA()or aG()
local word=aH=="defuse"and"defused"or aH
if G.fullAt~=nil then
if t-G.fullAt>=cI then
G.bar,G.fullAt,G.barAt=0,nil,t
if OF.util.asks(OF.notify,"show")then
OF.notify.show(aH=="defuse"and"Defuse not taken - try again"
or"Plant not taken - try again","bad")
end
OF.gamemodes.claim(am(aH=="defuse"and"defuse"or("planting "..string.sub(aH,-1))))
elseif t-(G.askAt or-99)>=cu then
G.askAt=t
OF.gamemodes.claim(word)
end
return
end
G.bar=math.min(full,math.floor((t-(G.barAt or t))*30+0.5))
OF.gamemodes.round_sound_throttled("sdbar",10,SOUND_GENERAL_SWITCH_TICK_FAST or OF.sounds.COUNT)
if G.bar>=full then
G.bar,G.fullAt,G.askAt=full,t,t
OF.gamemodes.claim(word)
end
end
OF.gamemodes.hook("snd",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if not d4(OF.gamemodes.current())then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local ej=N()
if ej==nil or(ej.phase~=R and ej.phase~=O)then return end
if OF.gamemodes.role(0)~=J then return end
mode.go_down()
end)
function mode.go_down()
OF.gamemodes.set_role(0,ad)
G.bar,G.barJob=0,nil
end
function mode.out_cause()
return"Until the next round"
end
function mode.may_attack(c0,dF)
local _,_=c0,dF
return false
end
function mode.side_place(c1)
local s=spots()
if s==nil or(c1~="red"and c1~="blue")then return nil end
local at=c1==bj and s.attack or s.defend
return{x=at.x,y=at.y,z=at.z,level=at.level,area=at.area}
end
function mode.death_place()
local x,y,z=bs(0,N())
if x==nil then return nil end
return{x=x,y=y,z=z}
end
function mode.fuse_stage(left)
left=tonumber(left)or 0
if left<=mode.BEEP_DOUBLE then return"last","bad"end
if left<mode.BEEP_RUSH then return"rush","bad"end
return"slow","warn"
end
function mode.fuse_share()
local dT=N()
if dT==nil or dT.phase~=O then return nil end
return OF.util.clamp((dT.ends-now())/bk(),0,1),dT.ends-now()
end
function mode.clock_face()
local dG=N()
if dG==nil then return nil end
if dG.phase==ap then return{timer=0}end
if dG.phase==O then
local _,ek=mode.fuse_stage(dG.ends-now())
return{text=mode.PLANTED_WORD,tint=OF.hud~=nil and OF.hud.C~=nil and OF.hud.C[ek]or nil}
end
return{timer=math.max(0,dG.ends-now())}
end
local function c2()
local H=OF.hud
if H==nil or type(H.cluster_layout)~="function"then return nil end
local c9=OF.gamemodes.stateLineY
if type(c9)~="number"then return nil end
local dU=type(H.state_line_height)=="function"and H.state_line_height()or 0
local top=nil
for _,c in ipairs(OF.util.hudClaims or{})do
if top==nil and math.abs(c.y+c.height-dU-c9)<2 then top=c.y end
end
if top==nil then return nil end
local L=H.cluster_layout({clockText=mode.PLANTED_WORD})
return L.chipX,top,L.chipW,H.CHIP_H
end
mode.PLANTED_WORD="PLANTED"
mode.FUSE_H=4
function mode.draw_fuse()
local share,left=mode.fuse_share()
if share==nil or not OF.util.asks(OF.hud,"rect")then return false end
local x,y,w,h=c2()
if x==nil then return false end
local H=OF.hud
local stage,el=mode.fuse_stage(left)
local da=255
if stage=="last"then da=255*(0.55+0.45*H.pulse(H.now(),12))end
local by,eo=y+h,mode.FUSE_H
H.rect(x,by,w,eo,H.C.shade,200)
H.rect(x,by,w*share,eo,el,da)
G.fuseDrawn={stage=stage,share=share,x=x,y=by,w=w,h=eo,chipY=y,chipH=h}
return true
end
function mode.cluster()
local dg=N()
local out=OF.gamemodes.side_cluster(function(key)
return dg~=nil and dg.wins[key]or 0
end,ag())
if out==nil then return nil end
local eD=dg~=nil and X(dg.round,dg.first)or nil
for _,bI in ipairs({out.left,out.right})do
if bI~=nil and bI.key~=nil then
bI.pips={alive=#aK(bI.key),total=#bx(bI.key)}
if bI.key==eD then bI.icon=mode.bomb_icon(dg)end
end
end
return out
end
function mode.bomb_icon(dh)
dh=dh or N()
local b=T()
if dh==nil or b==nil then return nil end
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
if b.state=="planted"then
return{icon="bomb",tone="bad",dim=math.floor(now/10)%2==1,state="planted"}
end
if ae(dh)~="attack"then return nil end
if b.state=="carried"then
local mine=b.carrier==P(0)
return{icon="bomb",tone=mine and"gold"or"warn",dim=(not mine)and math.floor(now/15)%2==1,
state=mine and"yours"or"carried"}
end
if b.state=="dropped"then return{icon="bomb",tone="warn",dim=true,state="dropped"}end
return{icon="bomb",tone=X(dh.round,dh.first),state="base"}
end
function mode.sideHeading(key)
local dV=N()
if dV==nil then return nil end
local eE=key==X(dV.round,dV.first)and"Attack"or"Defense"
return OF.lang.fill("@ - @",OF.lang.t(eE).." ("..OF.lang.t(OF.teams.side_name(key))..")",
tostring(dV.wins[key]or 0))
end
function mode.standing(bQ)
local db=tostring(a8(bQ))
if OF.gamemodes.role(bQ)==ad then
return OF.lang.fill("@ (down)",db)
end
return db
end
function mode.replayDecider()
local eF=N()
return eF~=nil and aI(eF.decider)or nil
end
local cm={A={id="site:A",label="Site A"},
B={id="site:B",label="Site B"}}
local cf={radius=aa}
local aT={id="bomb",label="Bomb",tone="target",
ring={radius=aF}}
local bf={id="bomb:planted",label="Bomb",tone={255,60,60},
urgent=true,priority=95,compass="offscreen",ring=cf,contested=true}
local aw={}
function mode.targets(dH)
local _=dH
for i=#aw,1,-1 do aw[i]=nil end
local s,b,eG=spots(),T(),N()
if s==nil or eG==nil then return nil end
local dc=ae(eG)
local live=b~=nil and b.state=="planted"
local c3=b~=nil and b.state=="carried"and b.carrier==P(0)
if live then
local at=s[b.site]or s.A
bf.pos={x=b.x,y=b.y,z=b.z,level=at.level,area=at.area}
aw[1]=bf
return aw
end
for _,dI in ipairs({"A","B"})do
local t=cm[dI]
t.pos=s[dI]
t.ring=cf
t.tone={235,210,120}
t.urgent=false
t.compass="offscreen"
if c3 then
t.priority=90
elseif dc=="defend"then
t.priority=60
else
t.priority=50
end
aw[#aw+1]=t
end
local m0=gMarioStates[0]
local near=m0~=nil and m0.pos~=nil and b~=nil
and bq(m0.pos.x,m0.pos.y,m0.pos.z,b)<bE*bE
if b~=nil and(b.state=="base"or b.state=="dropped")
and(dc=="attack"or(b.state=="dropped"and near))then
aT.pos={x=b.x,y=b.y,z=b.z,level=s.A.level,area=s.A.area}
aT.priority=dc=="attack"and 92 or 70
aT.compass=dc=="attack"and"offscreen"or"never"
aw[#aw+1]=aT
end
return aw
end
local function c4(o)
if o==nil then return end
if OF.util.on_planet()then
local GP=OF.gravplanet
GP.stand_on(o,o.oPosX,o.oPosY,o.oPosZ,0,0)
local g=o.header~=nil and o.header.gfx or nil
if g~=nil then g.angle.x,g.angle.y,g.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll end
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
end
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[cR]or nil
if o.collisionData~=nil then
local cO=OF.util.optional("load_static_object_collision",nil)
if cO~=nil then aB.soc[#aB.soc+1]=cO end
end
end
local b0=nil
do
local fn=(OF.shadowed~=nil and OF.shadowed.hook_behavior)or _G["hook_behavior"]
if type(fn)=="function"then
local ok,id=pcall(fn,nil,OBJ_LIST_SURFACE,false,c4,nil,"of snd box")
if ok then b0=id end
end
end
mode.BOX_PUSH=190
local function a5()
if OF.gravplanet~=nil and type(OF.gravplanet.round_prop)=="function"then
OF.gravplanet.round_prop("sdA")
OF.gravplanet.round_prop("sdB")
end
for k,dJ in pairs(aB.soc)do
OF.util.optional("remove_static_object_collision",nil,dJ)
aB.soc[k]=nil
end
for k,o in pairs(aB.objs)do
if OF.util.owns(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
aB.objs[k]=nil
end
end
OF.gamemodes.hook("snd",HOOK_ON_LEVEL_INIT,function()
aB.objs,aB.soc={},{}
end)
function mode.boxes_off(s)
for _,dK in ipairs({"A","B"})do
local o,p=aB.objs[dK],s[dK]
if o~=nil and o.activeFlags~=0 and p~=nil
and((o.oPosX-p.x)^2+(o.oPosY-p.y)^2+(o.oPosZ-p.z)^2)>1 then
return true
end
end
return false
end
local function cD(s)
if mode.boxes_off(s)then a5()end
for _,cg in ipairs({"A","B"})do
local o=aB.objs[cg]
if(o==nil or o.activeFlags==0)and b0~=nil and OF.gamemodes.in_place_room(s[cg])then
local p=s[cg]
aB.objs[cg]=OF.util.optional("spawn_non_sync_object",nil,b0,
E_MODEL_METAL_BOX,p.x,p.y,p.z,OF.util.spawn_setup(function(eH)
OF.util.optional("obj_scale_xyz",nil,eH,1,bD,1)
end))
if OF.util.on_planet()then
OF.gravplanet.round_prop("sd"..cg,p.x,p.y,p.z,mode.BOX_PUSH,mode.BOX_TOP)
end
end
end
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.round_screen()then
a5()
OF.gamemodes.hide_token("sdbomb")
return
end
local s,b,eI=spots(),T(),N()
if s==nil then return end
cD(s)
if b==nil or eI==nil then
OF.gamemodes.hide_token("sdbomb")
return
end
local at,bB,spin,c5=nil,nil,nil,OF.gamemodes.BOBOMB_WALK
if b.state=="carried"then
local dW=aI(b.carrier)
local m=dW~=nil and gMarioStates[dW]or nil
local np=dW~=nil and gNetworkPlayers[dW]or nil
if m~=nil and m.pos~=nil and np~=nil and ae(eI)=="attack"then
local eY,eZ,e_=OF.util.lift_point(m.pos.x,m.pos.y,m.pos.z,cH)
at={x=eY,y=eZ,z=e_,level=np.currLevelNum,area=np.currAreaIndex}
bB,c5=m,OF.gamemodes.BOBOMB_CARRIED
end
elseif b.state=="planted"then
local t=OF.util.optional("get_global_timer",0)or 0
local e0,e1,e2=OF.util.lift_point(b.x,b.y,b.z,mode.hover_y(0,t))
at={x=e0,y=e1,z=e2,level=s.A.level,area=s.A.area}
spin=mode.HOVER_SPIN
elseif b.state=="base"or b.state=="dropped"or b.state=="defused"then
at={x=b.x,y=b.y,z=b.z,level=s.A.level,area=s.A.area}
end
if at==nil then
OF.gamemodes.hide_token("sdbomb")
return
end
local token=OF.gamemodes.mark_place("sdbomb",E_MODEL_BLACK_BOBOMB,at,spin)
OF.gamemodes.pose_bobomb(token,c5,c5==OF.gamemodes.BOBOMB_CARRIED and 1.0 or 0.5)
if token~=nil and bB~=nil and bB.faceAngle~=nil then
token.oFaceAngleYaw=bB.faceAngle.y
end
end
mode.FLASH_FADE,mode.FLASH_LIGHT=0.35,{r=255,g=40,b=30,radius=700,intensity=3.0}
mode.BOMB_LIGHT_KEY="snd.bomb"
function mode.bomb_pulse(t)
if G.flashAt==nil then return 0 end
local eJ=(t or now())-G.flashAt
if eJ<0 then return 0 end
local k=1-eJ/mode.FLASH_FADE
if k<=0 then return 0 end
return k*k
end
function mode.bomb_light(b,eK)
local ct=b~=nil and eK~=nil and eK.phase==O and b.state=="planted"
local k=ct and mode.bomb_pulse()or 0
if not ct then
OF.util.le_let_go(mode.BOMB_LIGHT_KEY)
G.flashAt=nil
return k
end
local L=mode.FLASH_LIGHT
OF.util.le_hold(mode.BOMB_LIGHT_KEY,b.x,b.y+60,b.z,L.r,L.g,L.b,L.radius,0.05+L.intensity*k)
return k
end
function mode.draw_bomb_glow(b,e3)
local k=mode.bomb_light(b,e3)
if k<=0 or b==nil then return false end
local H=OF.hud
if H==nil or not OF.util.asks(OF.util,"world_screen")then return false end
local at,out={x=b.x,y=b.y+70,z=b.z},{x=0,y=0,z=0}
if not OF.util.world_screen(at,out)then return false end
local m=gMarioStates[0]
local d2=m~=nil and OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+120,m.pos.z,
b.x-m.pos.x,b.y+70-(m.pos.y+120),b.z-m.pos.z)or nil
if d2~=nil and d2.surface~=nil then return false end
H.diamond(out.x,out.y,40+30*k,"red",math.floor(70*k))
H.diamond(out.x,out.y,16+10*k,"red",math.floor(120+135*k))
return true
end
function mode.draw_carried_bomb()
local H=OF.hud
if H==nil or type(H.icon)~="function"then return false end
local eM=OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()
if not eM or OF.util.menu_has_screen()then return false end
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local size=math.floor(h*0.07)
local dL=0.5+0.5*math.sin(now()*2*math.pi/1.6)
local eN,eO=w-size*0.9,h*0.58
if type(H.rect)=="function"then
H.rect(eN-size*0.75,eO-size*0.75,size*1.5,size*1.5,"shade",120)
end
H.icon("bomb",eN,eO,size*(1+0.06*dL),"target",235)
return true
end
function mode.hud()
local cE,b,s=N(),T(),spots()
mode.draw_bomb_glow(b,cE)
if cE==nil then return end
local bJ=not OF.util.asks(OF.markers,"ring")
if bJ and b~=nil and(b.state=="base"or b.state=="dropped")and s~=nil then
OF.util.zone_ring({x=b.x,y=b.y+4,z=b.z},aF,32,3,
255,200,80,200)
end
if bJ and s~=nil and not(b~=nil and b.state=="planted")then
for _,ep in ipairs({"A","B"})do
OF.util.zone_ring(s[ep],aa,32,3,255,210,120,180)
end
elseif bJ and s~=nil and b~=nil and s[b.site]~=nil then
local dM=0.5+0.5*math.sin(now()*2*math.pi/3)
OF.util.zone_ring(s[b.site],aa,32,3,255,60,60,math.floor(200*(1-0.3*dM)))
end
if cE.phase==ai then
local left=math.max(1,math.ceil(cE.ends-now()))
local bottom=OF.gamemodes.draw_count_title(OF.lang.fill("Round @",tostring(cE.round)))
OF.gamemodes.draw_count_digit(left,0,bottom)
end
mode.draw_fuse()
if cE.phase==ap then return end
if OF.gamemodes.role(0)==ad then return end
local dN=ae(cE)
local me=P(0)
local bR=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if cE.phase==O and b~=nil then
bR("planted",OF.lang.fill("Bomb planted @",b.site),{prio=60,
tone=dN=="attack"and"good"or"bad",colour=dN=="defend"})
elseif b~=nil and b.state=="carried"and b.carrier==me then
bR("carry",OF.lang.t("You have the bomb"),{prio=50,tone="target"})
mode.draw_carried_bomb()
end
local cP,di=mode.clutch_now(cE)
if cP~=nil and cP==U(0)then
bR("clutch",OF.lang.fill("1 vs @",tostring(di)),{prio=55,tone="warn"})
end
local cQ,word,eq=mode.prompt_now()
local ch=cQ~=nil and OF.util.asks(OF.hud,"prompt")
if ch then
OF.hud.prompt(cQ,OF.lang.t(word),word=="Plant"and eq or nil,
{id="snd",tone="target"})
end
local share=mode.bar_share()
if share~=nil and G.barJob=="defuse"and b~=nil and b.defuser==me then
bR("defusing",OF.lang.t("Defusing"),{prio=80,tone="good",
figure=tostring(math.floor(share*100)).."%"})
mode.draw_defuse_bar(share)
elseif share~=nil and not ch then
local w,h=160,8
local x=djui_hud_get_screen_width()*0.5-w*0.5
local y=djui_hud_get_screen_height()*0.62
if OF.util.asks(OF.hud,"meter")then
OF.hud.meter(x,y,w,share,"target",{h=h})
end
elseif b~=nil and b.state=="planted"and dN=="defend"and b.defuser>=0
and b.defuser~=me then
bR("defusing",OF.lang.t("Defusing"),{prio=70,tone="good"})
end
if OF.util.asks(OF.shooter,"draw_crosshair")then OF.shooter.draw_crosshair()end
if OF.util.asks(OF.shooter,"draw_throw_bar")then OF.shooter.draw_throw_bar()end
end
function mode.draw_defuse_bar(share)
if not OF.util.asks(OF.hud,"meter")then return nil end
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local w,h=200,8
local x=sw*0.5-w/2
local eP=OF.hud.PROMPT
local y=sh*((eP~=nil and eP.y)or 0.64)+((eP~=nil and(eP.chip+eP.pad*2))or 44)+10
local e4,by,e5,e6=OF.hud.meter(x,y,w,share,"good",{h=h})
G.defuseBar={share=share,x=e4 or x,y=by or y,w=e5 or w,h=e6 or h}
return G.defuseBar
end
function mode.still_winnable()
return#bx("red")>0 and#bx("blue")>0
end
function mode.on_timeout()
local c6=N()
if c6==nil or c6.wins.red==c6.wins.blue then
OF.gamemodes.finish("Time - the match is drawn.")
return
end
local cF=c6.wins.red>c6.wins.blue and"red"or"blue"
OF.gamemodes.finish(OF.lang.fill("@ won the match, @.",OF.teams.side_name(cF),
c6.wins[cF].."-"..c6.wins[other(cF)]),
OF.gamemodes.team_winner(OF.teams.find(cF)))
end
function mode.terms()
local pick=OF.gamemodes.option_showing(mode.key,"round")or"auto"
local seconds=ab[pick]
if seconds==nil then
local count=#OF.gamemodes.participants()
if count==0 then count=#OF.util.connected_players()end
seconds=count>=9 and ab.twohalf or ab.two
end
return OF.lang.fill("first side to four rounds - @ a round",
OF.gamemodes.clock(seconds))
end
function mode.cleanup()
a5()
OF.gamemodes.hide_token("sdbomb")
if OF.util.is_host()then
OF.util.publish(bg,nil)
OF.util.publish(aj,nil)
OF.util.publish(aN,nil)
end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then
OF.spectate.stop()
end
a6()
for _,e in ipairs(av)do
if OF.util.owns(e.o)then OF.util.optional("obj_mark_for_deletion",nil,e.o)end
end
av={}
host.plantFrom,host.safe,host.away,host.hand=nil,nil,{},{}
G.round,G.phase,G.bar,G.barJob=nil,nil,0,nil
G.nade,G.flash,G.asked,G.boomSeen,G.credited=false,false,nil,nil,nil
host.scores,host.lastKill={},{}
bn,aV,bG,a7,bo,bp=nil,nil,nil,nil,nil,nil
return true
end
function mode.pauseRows()
if OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
function mode.pauseControls()
local list=OF.shooter.kit_controls(mode)
local out,b={},{}
for _,cG in ipairs(list)do
if cG[1]=="attack"or cG[1]=="flash"then
local word=tostring(cG[2])
if#b>0 then word=string.lower(string.sub(word,1,1))..string.sub(word,2)end
b[#b+1]=word
else
out[#out+1]=cG
end
end
b[#b+1]=#b>0 and OF.lang.t("plant or defuse at a site")or OF.lang.t("Plant or defuse at a site")
out[#out+1]={"attack",table.concat(b,", ")}
out[#out+1]={"watch",OF.lang.t("Hold with the bomb: drop it; when down, next teammate")}
return out
end
function mode.last_kill(dO,d3)
if d3~=nil then host.lastKill[dO]=d3 end
return host.lastKill[dO]
end
mode.start_round=a3
mode.contract={
syncKeys={"ofM_SdBomb","ofM_SdSpots","ofM_SdState"},
death="fake",
respawn="own",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Kills","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Hold B",text="Plant or defuse"},
{button="D-pad left",text="Drop the bomb"},
},
rules="Attackers plant the bomb at A or B, defenders stop or defuse it. One life a round; first side to four rounds wins.",
}
function mode.end_stat(key,i)
if key=="Kills"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
