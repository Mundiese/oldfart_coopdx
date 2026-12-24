OF=OF or{}
OF.noodlebrawl=OF.noodlebrawl or{}
local G=OF.noodlebrawl
local K={
KEY="noodlebrawl",
ROLE_IN="in",ROLE_OUT="out",
AT_KEY="ofM_NbAt",RND_KEY="ofM_NbRnd",TEAM_KEY="ofM_NbTeam",WINS_KEY="ofM_NbWins",
TW_KEY="ofM_NbTw",CRATE_KEY="ofM_NbCrate",GOT_KEY="ofM_NbGot",
HP_ROW="ofNbHp",GUN_ROW="ofNbGun",TAKE_ROW="ofNbTake",
PACKET_HIT="ofnbhit",PACKET_FX="ofnbfx",
LIFT=3000,DEEP=400,
VOID_DROP=1300,VOID_SIDE=1600,
HP=100,
PUNCH={dmg=12,power=34,reach=115,radius=62,live=8},
KICK={dmg=14,power=38},
THROW={dmg=55,power=58,speed=90,lift=14,gravity=1.6,life=150,boost=30,
rest=0.45,grip=0.7,bounces=4,still=12,hurt=34,spin=7000},
BODY_LOW=15,BODY_HIGH=150,BODY_R=40,
READY=75,BETWEEN=90,ROUND_TIME=1800,CORPSE_FADE=90,
AIM_EVERY=3,TAKE_WAIT=30,BAR_SHOWN=60,PULSE=10,HIT_SLACK=300,
DEAD=22,MOUSE_DEAD=24,
JUMP_UP=48,AIM_KEEP=20,WALL_REACH=60,CLING_SLIDE=-14,CLING_HOLD=40,
WALL_JUMP_UP=52,WALL_JUMP_OUT=30,
UPB_FLICK=6,
B_BUFFER=4,
JUMP_BOOST=1.2247,
LENS_MIN=1300,LENS_MAX=3400,LENS_UP=260,MARGIN_X=520,MARGIN_Y=360,
CRATE_FALL=26,CRATE_FROM=1800,CRATE_REACH=110,CRATE_SIZE=0.45,
TARGETS={five=5,three=3,seven=7},
CLOCKS={[3]=900,[5]=1500,[7]=2100},
TEAMS_FROM=9,
}
G.K=K
local W={
pistol={dmg=22,power=14,mag=9,pellets=1,fan=1.0,reach=3200,recoil=4,weight=5},
mpistol={dmg=9,power=6,mag=24,pellets=1,fan=5.0,reach=2400,recoil=1,weight=4},
revolver={dmg=46,power=30,mag=5,pellets=1,fan=0.5,reach=4000,recoil=14,weight=3},
shotgun={dmg=9,power=8,mag=4,pellets=7,fan=11,reach=1100,recoil=24,weight=4},
dbarrel={dmg=11,power=10,mag=2,pellets=8,fan=15,reach=900,recoil=38,weight=2},
drumsmg={dmg=8,power=5,mag=40,pellets=1,fan=5.5,reach=2600,recoil=2,weight=3},
sniper={dmg=85,power=46,mag=3,pellets=1,fan=0,reach=8000,recoil=22,weight=2},
}
G.W=W
G.ORDER={"pistol","mpistol","revolver","shotgun","dbarrel","drumsmg","sniper"}
local am={}
for i,key in ipairs(G.ORDER)do am[key]=i end
G.INDEX=am
local function ag(key)
local A=OF.arms
return A~=nil and type(A.WEAPONS)=="table"and A.WEAPONS[key]or nil
end
function G.weapon_name(key)
local a=ag(key)
return a~=nil and a.name or key
end
function G.gap(key)
local a=ag(key)
local d4=a~=nil and tonumber(a.rpm)or 300
return math.max(2,math.floor(1800/math.max(30,d4)+0.5))
end
function G.auto(key)
local a=ag(key)
return a~=nil and a.auto==true
end
G.STAGES={
{name="Gantry",tint={190,180,240},
boxes={
{-1600,1600,-200,0,"blue","cyan"},
{-1450,-550,380,460,"pink","pink"},
{550,1450,380,460,"pink","pink"},
{-1000,-600,760,840,"amber","amber"},
{600,1000,760,840,"amber","amber"},
},
spawns={{-1300,0},{1300,0},{-500,0},{500,0},{-1000,460},{1000,460},
{-800,840},{800,840}},
},
{name="Pillars",tint={230,190,170},
boxes={
{-2050,-1550,-1200,0,"amber","amber"},
{-1150,-650,-1200,300,"amber","amber"},
{-250,250,-1200,500,"pink","pink"},
{650,1150,-1200,300,"amber","amber"},
{1550,2050,-1200,0,"amber","amber"},
},
spawns={{-1800,0},{1800,0},{-900,300},{900,300},{0,500},{-1700,0},
{1700,0},{-800,300}},
},
{name="Spire",tint={170,230,200},
boxes={
{-1400,1400,-200,0,"green","green"},
{-1000,-500,350,430,"green","green"},
{500,1000,350,430,"green","green"},
{-1500,-1000,700,780,"green","green"},
{-250,250,700,780,"blue","cyan"},
{1000,1500,700,780,"green","green"},
{-800,-350,1100,1180,"green","green"},
{350,800,1100,1180,"green","green"},
{-250,250,1500,1580,"pink","pink"},
},
spawns={{-1100,0},{1100,0},{-400,0},{400,0},{-750,430},{750,430},
{-1250,780},{1250,780}},
high=true,
},
}
local aJ={}
function G.boxes(si,wide)
local key=si*2+(wide and 1 or 0)
local got=aJ[key]
if got~=nil then return got end
local eT=G.STAGES[si]or G.STAGES[1]
local k=wide and 1.5 or 1
got={}
for i,b in ipairs(eT.boxes)do
got[i]={b[1]*k,b[2]*k,b[3],b[4],look=b[5],strip=b[6]}
end
aJ[key]=got
return got
end
function G.extent(eU,wide)
local x0,x1,dq,dr=math.huge,-math.huge,math.huge,-math.huge
for _,b in ipairs(G.boxes(eU,wide))do
x0,x1=math.min(x0,b[1]),math.max(x1,b[2])
dq,dr=math.min(dq,b[4]),math.max(dr,b[4])
end
return x0,x1,dq,dr
end
function G.spawn(d5,wide,k)
local dt=G.STAGES[d5]or G.STAGES[1]
local s=dt.spawns[((k-1)%#dt.spawns)+1]
local bE=math.floor((k-1)/#dt.spawns)
local x=s[1]*(wide and 1.5 or 1)+(bE%2==0 and 1 or-1)*bE*90
local d6=s[1]*(wide and 1.5 or 1)
for _,b in ipairs(G.boxes(d5,wide))do
if b[4]==s[2]and d6>=b[1]and d6<=b[2]then
x=math.max(b[1]+70,math.min(b[2]-70,x))
break
end
end
return x,s[2]
end
function G.crate_spot(d7,wide,serial)
local aY=G.boxes(d7,wide)
local eV=G.STAGES[d7]or G.STAGES[1]
local pick=(serial*7+3)%#aY+1
if eV.high and serial%3~=0 then pick=#aY-(serial%4)end
local b=aY[math.max(1,math.min(#aY,pick))]
local t=((serial*37)%100)/100
local x=b[1]+80+(b[2]-b[1]-160)*t
return math.floor(x),b[4]
end
local S={
placedFor=nil,hp=K.HP,hpBy=-1,outAt=nil,outCause=nil,koFrame=nil,
gun=nil,ammo=0,aim=0,aimSent=nil,aimSentAt=-99,lastShot=-99,freshB=false,
swingHit={},struck={},struckFor=nil,upUsed=false,rawX=0,rawY=0,jumps=0,airJumpNow=false,
take=nil,takeAt=0,hidden={},fxSeq=0,serial=0,heardFx={},tracers={},
flights={},bars={},hpSeen={},lightOn=false,built=nil,crateObjs={},crateShown={},
roundSeen=nil,phaseSeen=nil,mouseAim=nil,frame=0,
}
G.S=S
local H={
crateSerial=0,crates={},nextCrate=nil,got={},takes={},ledger=nil,teamLedger=nil,
between=nil,roundAt=0,era=0,
}
G.H=H
local function ledger()
if H.ledger==nil and OF.util.asks(OF.mgkit,"ledger")then H.ledger=OF.mgkit.ledger(K.WINS_KEY,2)end
return H.ledger
end
local function ab()
if H.teamLedger==nil and OF.util.asks(OF.mgkit,"ledger")then H.teamLedger=OF.mgkit.ledger(K.TW_KEY,2)end
return H.teamLedger
end
local function ah()
local d8=gNetworkPlayers[0]
return d8~=nil and d8.globalIndex or 0
end
local function P(g)
if g==nil or g<0 then return nil end
local cR=network_local_index_from_global~=nil and network_local_index_from_global(g)or nil
if cR==nil or cR<0 then return nil end
local d9=gNetworkPlayers[cR]
if d9==nil or not d9.connected then return nil end
return cR
end
G.local_of=P
local function bt(eW)
local ea=gNetworkPlayers[eW]
return ea~=nil and ea.globalIndex or nil
end
function G.now()
local t=OF.util.asks(OF.gamemodes,"hazard_time")and OF.gamemodes.hazard_time()or OF.gamemodes.since_start()
return(t or 0)*30
end
local function N()return math.floor(G.now())end
local av,aE=nil,nil
function G.field()
local text=gGlobalSyncTable[K.AT_KEY]
if type(text)~="string"or text==""then return nil end
if text~=av then
av=text
local place,level,area,x,y,z=string.match(text,"^(%S+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$")
aE=place~=nil and{place=place,level=tonumber(level),area=tonumber(area),
x=tonumber(x),y=tonumber(y)+K.LIFT,z=tonumber(z)}or nil
end
return aE
end
function G.here_ok(f,bu)
local du=gNetworkPlayers[bu or 0]
return f~=nil and du~=nil and du.currLevelNum==f.level and du.currAreaIndex==f.area
end
local aP,a2=nil,nil
function G.round()
local text=gGlobalSyncTable[K.RND_KEY]
if type(text)~="string"or text==""then return nil end
if text~=aP then
aP=text
local n,target,phase,eX,wide,teams,start,ct=string.match(text,
"^(%d+) (%d+) (%d) (%d) (%d) (%d) (%-?%d+) (%-?%d+)$")
a2=n~=nil and{n=tonumber(n),target=tonumber(target),phase=tonumber(phase),
stage=tonumber(eX),wide=wide=="1",teams=teams=="1",start=tonumber(start),
winner=tonumber(ct)}or nil
end
return a2
end
local function ae(n,target,phase,eY,wide,teams,start,cu)
OF.util.publish(K.RND_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",n,target,phase,eY,
wide and 1 or 0,teams and 1 or 0,start,cu or-1))
end
function G.team_of(g)
local s=gGlobalSyncTable[K.TEAM_KEY]
if type(s)~="string"or#s~=16 or g==nil or g<0 or g>15 then return nil end
return tonumber(s:sub(g+1,g+1))
end
G.NEON={
{0,240,255},{255,40,200},{255,200,0},{60,255,90},
{255,90,30},{120,90,255},{255,255,255},{0,140,255},
{200,255,0},{255,0,80},{0,255,190},{255,150,220},
{160,0,255},{255,230,140},{0,200,90},{255,120,0},
}
G.TEAMS={{255,210,40},{40,140,255},{255,50,50},{60,230,90}}
G.TEAM_NAMES={"Yellow","Blue","Red","Green"}
function G.colour_of(g)
local t=G.team_of(g)
if t~=nil then return G.TEAMS[t]end
return G.NEON[((g or 0)%16)+1]
end
function G.alive(g)
local dv=P(g)
if dv==nil then return false end
if OF.gamemodes.role(dv)~=K.ROLE_IN then return false end
return OF.util.can_play(dv)~=false
end
local function bw(eZ)
local row=gPlayerSyncTable[eZ]
local text=row~=nil and row[K.HP_ROW]or nil
if type(text)~="string"then return K.HP,-1 end
local e_,by=string.match(text,"^(%-?%d+) (%-?%d+)$")
return tonumber(e_)or K.HP,tonumber(by)or-1
end
G.hp_of=bw
local function bF(e0)
local row=gPlayerSyncTable[e0]
local text=row~=nil and row[K.GUN_ROW]or nil
if type(text)~="string"then return nil,0,nil end
local w,dw,dg=string.match(text,"^(%d+) (%d+) (%d+)$")
local key=G.ORDER[tonumber(w)or 0]
return key,tonumber(dw)or 0,dg~=nil and(tonumber(dg)/256*2*math.pi)or nil
end
G.gun_of=bF
function G.ray_boxes(cS,e1,e2,dx,dy,cT)
local best=cT
for _,b in ipairs(cS)do
local t0,t1=0,best
local ok=true
for axis=1,2 do
local o,d,lo,hi
if axis==1 then o,d,lo,hi=e1,dx,b[1],b[2]else o,d,lo,hi=e2,dy,b[3],b[4]end
if math.abs(d)<1e-6 then
if o<lo or o>hi then ok=false end
else
local a,c=(lo-o)/d,(hi-o)/d
if a>c then a,c=c,a end
if a>t0 then t0=a end
if c<t1 then t1=c end
if t0>t1 then ok=false end
end
if not ok then break end
end
if ok and t0<best then best=t0 end
end
return best
end
function G.in_boxes(cU,x,y)
for _,b in ipairs(cU)do
if x>=b[1]and x<=b[2]and y>=b[3]and y<=b[4]then return true end
end
return false
end
function G.ray_body(dA,dB,dx,dy,dh,dC,by)
local best,at=math.huge,nil
local eb,ec=by+K.BODY_LOW,by+K.BODY_HIGH
if math.abs(dx)>1e-6 then
local t=(dC-dA)/dx
if t>=0 and t<=dh then
local y=dB+dy*t
local e3=math.max(eb,math.min(ec,y))
local d=math.abs(y-e3)
if d<best then best,at=d,t end
end
end
for _,py in ipairs({eb,ec})do
local t=(dC-dA)*dx+(py-dB)*dy
t=math.max(0,math.min(dh,t))
local x,y=dA+dx*t,dB+dy*t
local d=math.sqrt((x-dC)^2+(y-py)^2)
if d<best then best,at=d,t end
end
return at,best
end
function G.pellet(serial,k,aQ,cv)
if aQ<=1 then
if cv<=0 then return 0 end
local u=((serial*2654435761)%1000)/1000-0.5
return math.rad(u*cv)
end
local u=(k-0.5)/aQ-0.5
local ed=(((serial*7919+k*104729)%1000)/1000-0.5)/aQ
return math.rad((u+ed)*cv)
end
function G.flight_new(x,y,a,cV)
local e4=K.THROW
local v=e4.speed+math.max(0,math.min(e4.boost,cV or 0))
return{x=x,y=y,vx=math.cos(a)*v,vy=math.sin(a)*v+e4.lift,n=0,bounces=0,
stop=false,spin=0}
end
function G.flight_speed(cW)return math.sqrt(cW.vx*cW.vx+cW.vy*cW.vy)end
function G.flight_step(bx,R)
local cX=K.THROW
local px,py=R.x,R.y
if R.stop then return px,py end
R.n=R.n+1
if R.n>cX.life then R.stop=true return px,py end
local nx,ny=R.x+R.vx,R.y+R.vy
if G.in_boxes(bx,nx,ny)then
local aR,aS=G.in_boxes(bx,nx,R.y),G.in_boxes(bx,R.x,ny)
if not aR and not aS then aR,aS=true,true end
if aR then R.vx=-R.vx*cX.rest end
if aS then R.vy=-R.vy*cX.rest R.vx=R.vx*cX.grip end
R.bounces=R.bounces+1
if R.bounces>=cX.bounces or G.flight_speed(R)<cX.still then R.stop=true return px,py end
else
R.x,R.y=nx,ny
end
R.vy=R.vy-cX.gravity
local turn=cX.spin*math.min(1.5,G.flight_speed(R)/cX.speed)
R.spin=(R.spin+(R.vx<0 and-turn or turn))%65536
return px,py
end
function G.flight_hurts(ee)return not ee.stop and G.flight_speed(ee)>=K.THROW.hurt end
function G.flight_to(cY,cw,cZ,each)
while cw.n<cZ and not cw.stop do
local e5,py=G.flight_step(cY,cw)
if each~=nil then each(e5,py,cw)end
end
return cw
end
function G.flight_at(c_,x,y,a,c0,c1)
local dD=G.flight_to(c_,G.flight_new(x,y,a,c1),c0)
return dD.x,dD.y,dD.stop
end
function G.seg_body(dE,y0,e6,y1,ef,by,pad)
local left,c2=ef-K.BODY_R-pad,ef+K.BODY_R+pad
local low,high=by+K.BODY_LOW-pad,by+K.BODY_HIGH+pad
local dF,dG=0,1
local dx,dy=e6-dE,y1-y0
for _,e in ipairs({{-dx,dE-left},{dx,c2-dE},{-dy,y0-low},{dy,high-y0}})do
local p,q=e[1],e[2]
if p==0 then
if q<0 then return false end
else
local t=q/p
if p<0 then if t>dG then return false elseif t>dF then dF=t end
else if t<dF then return false elseif t<dG then dG=t end end
end
end
return true
end
local ak=OF.PARTY_ARENAS or{"bowser1","bowser2","bowser3","the_plate"}
G.PLACE_ORDER=ak
local mode={
key="noodlebrawl",
ownBody=function(e7)local r=OF.gamemodes.role(e7)return r==K.ROLE_IN or r==K.ROLE_OUT end,
resultsBy="score",
name="Noodle Brawl",
blurb="wobbly stick figures, crates of guns - the last one standing takes the round",
how="Everybody is a wobbly stick figure on neon platforms, seen from the side.\n"
.."A and the stick - jabs, kicks, air attacks. B and the stick - heavy strikes.\n"
.."Stick up, X or Y jumps - twice in one flight; up + B rises once more.\n"
.."In the air push into a wall to cling and slide; push away or up to jump off.\n"
.."The right stick or the mouse aims all round. R fires your gun, Z throws it.\n"
.."Crates of guns fall from the sky. Out of health or off the stage: you are out.\n"
.."Last one standing takes the round. First to three rounds wins.",
aims={
[K.ROLE_IN]="Be the last one standing - knock them off or knock them out.",
[K.ROLE_OUT]="Out of this round - watch the stage, you are back in the next.",
},
minPlayers=2,
maps=ak,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
hearsAll=true,
paintsSelf=true,
defaultLimit=900,
teams=false,
lensRole=K.ROLE_OUT,
music=SEQ_LEVEL_KOOPA_ROAD,
studio={tint={140,130,210}},
options={
{key="target",name="Rounds to win",
help="how many round wins take the brawl",
choices={
{key="three",name="three",help="the usual brawl"},
{key="five",name="five",help="a longer brawl"},
{key="seven",name="seven",help="a long evening"},
}},
{key="teams",name="Teams",
help="whether a big lobby plays in colour teams",
choices={
{key="auto",name="from nine players",help="four colour teams once nine or more play"},
{key="ffa",name="never",help="everybody for themselves, however many"},
}},
{key="crates",name="Weapon crates",
help="how often guns fall onto the stage",
choices={
{key="normal",name="normal",help="a crate every few seconds"},
{key="many",name="many",help="a rain of guns"},
{key="none",name="fists only",help="no crates at all"},
}},
{key="stages",name="Stages",
help="which stage each round is fought on",
choices={
{key="cycle",name="in turn",help="Gantry, Pillars, Spire, and round again"},
{key="gantry",name="Gantry",help="a long deck, two balconies, two perches"},
{key="pillars",name="Pillars",help="five columns over the void"},
{key="spire",name="Spire",help="a tower of ledges - the guns fall high"},
}},
},
presets={
{key="classic",name="Classic",help="first to three, crates on",sets={}},
{key="quick",name="Gun rain",help="first to three, a rain of guns",sets={target="three",crates="many"}},
{key="long",name="Long",help="first to five, crates on",sets={target="five"}},
{key="fists",name="Fists only",help="no guns at all",sets={crates="none"}},
},
}
G.mode=mode
function mode.subround()
local r=G.round()
return r~=nil and r.n or 0
end
function mode.ragdollOnKnock()return true end
local function J()
local out={}
for _,role in ipairs({K.ROLE_IN,K.ROLE_OUT})do
for _,entry in ipairs(OF.gamemodes.with_role(role))do
local dH=entry.np or gNetworkPlayers[entry.localIndex]
if dH~=nil and dH.connected and(OF.util.can_play(entry.localIndex)~=false
or(OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(entry.localIndex)))then
out[#out+1]=dH.globalIndex
end
end
end
table.sort(out)
return out
end
G.players_now=J
function G.stage_for(n)
local pick=OF.gamemodes.option_now("stages")or"cycle"
local fixed=({gantry=1,pillars=2,spire=3})[pick]
if fixed~=nil then return fixed end
return((n-1)%#G.STAGES)+1
end
function G.deal_teams(eg,keep)
local aZ,count={},{0,0,0,0}
for g=0,15 do aZ[g+1]="-"end
local list={}
for _,g in ipairs(eg)do
local t=keep~=nil and tonumber(keep:sub(g+1,g+1))or nil
if t~=nil then
aZ[g+1]=tostring(t)
count[t]=count[t]+1
else
list[#list+1]=g
end
end
list=OF.gamemodes.turned(list)or list
for _,g in ipairs(list)do
local best=1
for t=2,4 do if count[t]<count[best]then best=t end end
aZ[g+1]=tostring(best)
count[best]=count[best]+1
end
return table.concat(aZ)
end
function mode.setup(players,bj)
local bG={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_IN)
if entry.np~=nil then bG[#bG+1]=entry.np.globalIndex end
end
local target=K.TARGETS[OF.gamemodes.option_now("target")or"three"]or 3
local teams=(OF.gamemodes.option_now("teams")or"auto")=="auto"and#bG>=K.TEAMS_FROM
OF.util.publish(K.TEAM_KEY,teams and G.deal_teams(bG,nil)or nil)
ae(1,target,0,G.stage_for(1),#bG>=K.TEAMS_FROM,teams,0,-1)
if(bj==nil or tonumber(bj.limit)==nil)and K.CLOCKS[target]~=nil then
OF.gamemodes.set_round_clock(K.CLOCKS[target])
end
local L=ledger()
if L~=nil then L:reset()L:publish()end
local e8=ab()
if e8~=nil then e8:reset()e8:publish()end
return true
end
function mode.pin()
local key=OF.util.asks(OF.mgkit,"place_here")and OF.mgkit.place_here(ak)or nil
local at=key~=nil and OF.util.asks(OF.mgkit,"arena_measure")and OF.mgkit.arena_measure()or nil
local dI=gNetworkPlayers[0]
if key==nil or at==nil or dI==nil then
G.noRoom=true
return
end
G.noRoom=false
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f %.0f",key,dI.currLevelNum,
dI.currAreaIndex,at.x,at.y,at.z))
end
mode.leadPin={
keys={K.AT_KEY},
facts=function()return{noroom=G.noRoom and 1 or nil}end,
take=function(f)G.noRoom=f.noroom~=nil end,
}
local function aK()
OF.util.publish_row(0,K.HP_ROW,string.format("%.0f -1",K.HP))
OF.util.publish_row(0,K.GUN_ROW,"0 0 0")
OF.util.publish_row(0,K.TAKE_ROW,0)
end
function G.start_round(n)
local r=G.round()
local target=r~=nil and r.target or 3
local cx=J()
local bk=r~=nil and r.teams or false
if bk then OF.util.publish(K.TEAM_KEY,G.deal_teams(cx,gGlobalSyncTable[K.TEAM_KEY]))end
local F=N()
ae(n,target,0,G.stage_for(n),#cx>=K.TEAMS_FROM,bk,F,-1)
local cg={}
for _,g in ipairs(cx)do cg[g]=true end
for _,entry in ipairs(OF.util.connected_players())do
local eh=gNetworkPlayers[entry.localIndex]
local was=OF.gamemodes.role(entry.localIndex)
if eh~=nil and(was==K.ROLE_IN or was==K.ROLE_OUT)then
OF.gamemodes.set_role(entry.localIndex,cg[eh.globalIndex]and K.ROLE_IN or K.ROLE_OUT)
end
end
H.crates,H.got,H.takes={},{},{}
H.nextCrate=F+K.READY+75
H.between=nil
H.roundAt=F
OF.util.publish(K.CRATE_KEY,"")
OF.util.publish(K.GOT_KEY,"")
end
function mode.on_start()
S.placedFor,S.placedRole,S.roundSeen,S.phaseSeen,S.koFrame,S.outCause=nil,nil,nil,nil,nil,nil
S.gun,S.ammo,S.take,S.hidden,S.tracers,S.flights,S.bars,S.hpSeen=nil,0,nil,{},{},{},{},{}
S.heardFx,S.swingHit={},{}
S.hp,S.hpBy=K.HP,-1
aK()
OF.util.publish_row(0,"ofScore",0)
if OF.util.is_host()then
H.era=(H.era+1000)%900000
H.crateSerial=H.era
G.start_round(1)
end
end
function mode.late_join(aL)
OF.gamemodes.set_role(aL,K.ROLE_OUT)
local cy=gNetworkPlayers[aL]
local aM=gGlobalSyncTable[K.TEAM_KEY]
if OF.util.is_host()and cy~=nil and type(aM)=="string"and type(cy.globalIndex)=="number"
and cy.globalIndex>=0 and cy.globalIndex<#aM then
local at=cy.globalIndex+1
if aM:sub(at,at)~="-"then
OF.util.publish(K.TEAM_KEY,aM:sub(1,at-1).."-"..aM:sub(at+1))
end
end
return K.ROLE_OUT
end
function mode.dress(X)
local role=OF.gamemodes.role(X)
if role~=K.ROLE_IN and role~=K.ROLE_OUT then return nil end
if OF.util.can_play(X)==false
and not(OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(X))then
return nil
end
local f=G.field()
if f==nil or not G.here_ok(f,X)then return nil end
local g=bt(X)
if g==nil or not OF.util.asks(OF.noodle,"model_of_seat")then return nil end
return OF.noodle.model_of_seat(g)
end
local function bz(e9)
local g=bt(e9)
if g==nil or G.alive(g)then return false end
local cz=S.outSeen~=nil and S.outSeen[g]or nil
return cz~=nil and S.frame-cz>=K.CORPSE_FADE
end
G.faded=bz
function mode.paint(ao)
if mode.dress(ao)==nil then return nil end
local g=bt(ao)
local c=G.colour_of(g)
if bz(ao)then
return{key="nbdim"..tostring(g)..":"..tostring(G.team_of(g)),
r=math.floor(c[1]*0.4),g=math.floor(c[2]*0.4),b=math.floor(c[3]*0.4)}
end
return{key="nb"..tostring(g)..":"..tostring(G.team_of(g)),r=c[1],g=c[2],b=c[3]}
end
local function dJ(fa)
local m=gMarioStates[fa]
local fc=OF.ragdoll
return m~=nil and fc~=nil and fc.ACTION~=nil and OF.act.of(m)==fc.ACTION
end
local function bA(x,y,z,yaw)
local m=gMarioStates[0]
if m~=nil then m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0 end
if OF.util.asks(OF.net,"snap_to")then OF.net.snap_to(x,y,z,yaw)end
end
local function bX()
local out={}
for g=0,15 do
local ei=P(g)
if ei~=nil and OF.gamemodes.role(ei)==K.ROLE_IN then out[#out+1]=g end
end
return out
end
local function bl(f)
return f.x,f.y-K.VOID_DROP-400,f.z
end
local function az(key,dK)
S.gun,S.ammo=key,dK or 0
S.aimSent=nil
S.freshB=false
end
local function bY(f,r)
local role=OF.gamemodes.role(0)
local key=tostring(r.n)..":"..tostring(r.start)
if S.placedFor==key and not(role==K.ROLE_IN and S.placedRole~=K.ROLE_IN)then return end
S.placedFor,S.placedRole=key,role
local m=gMarioStates[0]
local ej=OF.ragdoll
if m~=nil and ej~=nil and ej.ACTION~=nil and OF.act.of(m)==ej.ACTION then
if OF.util.asks(ej,"finish")then ej.finish()end
set_mario_action(m,ACT_IDLE,0)
end
az(nil,0)
S.hp,S.hpBy,S.koFrame,S.outCause=K.HP,-1,nil,nil
OF.util.publish_row(0,K.HP_ROW,string.format("%.0f -1",K.HP))
OF.util.publish_row(0,K.GUN_ROW,"0 0 0")
if role==K.ROLE_IN then
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)
and OF.util.asks(OF.spectate,"stop")then
pcall(OF.spectate.stop)
end
local order=bX()
local k=1
for i,g in ipairs(order)do if g==ah()then k=i end end
local ek,fd=G.spawn(r.stage,r.wide,k)
S.spawnAt={x=f.x+ek,y=f.y+fd+5,z=f.z,yaw=ek<=0 and 0x4000 or 0xC000}
bA(S.spawnAt.x,S.spawnAt.y,S.spawnAt.z,S.spawnAt.yaw)
else
S.spawnAt=nil
local x,y,z=bl(f)
bA(x,y,z,0x4000)
end
end
local function ad(m)
return math.sin((m.faceAngle.y or 0)/32768*math.pi)<0 and-1 or 1
end
G.facing=ad
local function aT(m)
if S.mouseAim~=nil and OF.util.asks(OF.input,"mouse_driving")and OF.input.mouse_driving()then
return S.mouseAim
end
local x,y=S.aimX or 0,S.aimY or 0
if x*x+y*y>=K.DEAD*K.DEAD then
S.aimKept,S.aimKeptAt=math.atan(y,x),S.frame
return S.aimKept
end
if S.aimKept~=nil and S.frame-(S.aimKeptAt or-99)<=K.AIM_KEEP then return S.aimKept end
return ad(m)>0 and 0 or math.pi
end
G.aim_now=aT
local function bZ(a)
return math.floor(((a%(2*math.pi))/(2*math.pi))*256+0.5)%256
end
local function T(force)
local F=S.frame
local a=bZ(S.aim or 0)
local w=S.gun~=nil and am[S.gun]or 0
local text=string.format("%.0f %.0f %.0f",w,S.ammo or 0,w>0 and a or 0)
if text==S.aimSent then return end
if not force and S.aimSent~=nil and F-S.aimSentAt<K.AIM_EVERY then return end
S.aimSent,S.aimSentAt=text,F
OF.util.publish_row(0,K.GUN_ROW,text)
end
local function targets(d2)
local out={}
for cq=1,MAX_PLAYERS-1 do
local m=gMarioStates[cq]
local dL=gNetworkPlayers[cq]
if m~=nil and dL~=nil and dL.connected and OF.groups.same(cq)and OF.gamemodes.role(cq)~=nil then
local g=dL.globalIndex
local a_=G.alive(g)
local c3=not a_ and S.outSeen~=nil and S.outSeen[g]~=nil and not bz(cq)
if a_ or c3 then
local mine=G.team_of(ah())
if not(a_ and mine~=nil and G.team_of(g)==mine)then
out[#out+1]={li=cq,g=g,x=m.pos.x,y=m.pos.y,corpse=not a_}
end
end
end
end
return out
end
local function aF(t,el,cA,power,w,hx,hy,c4)
if t==nil then return end
local me=gNetworkPlayers[0]
if me==nil then return end
OF.util.send_to_player(t.li,OF.packet_stamp({ofp=K.PACKET_HIT,k=me.globalIndex,v=t.g,
d=math.floor(el+0.5),a=math.floor(cA/(2*math.pi)*4096+0.5)%4096,
p=math.floor(power+0.5),w=w or 0,x=math.floor(hx),y=math.floor(hy),
c=t.corpse and 1 or 0}),false,{plain=true})
if not t.corpse and OF.util.asks(OF.noodle,"hit")then
OF.noodle.hit(t.li,math.cos(cA),math.sin(cA),power/20)
end
if not t.corpse and not c4 then OF.gamemodes.round_sound(SOUND_ACTION_HIT_2)end
end
local function bn(kind,w,x,y,eo,ep,serial,count)
S.fxSeq=(S.fxSeq+1)%100000
local me=gNetworkPlayers[0]
if me==nil then return end
OF.groups.send("MODE",OF.packet_stamp({ofp=K.PACKET_FX,n=S.fxSeq,g=me.globalIndex,
k=kind,w=w or 0,x=math.floor(x),y=math.floor(y),
a=math.floor(eo/(2*math.pi)*4096+0.5)%4096,l=math.floor(ep or 0),
s=serial or 0,c=count or 1,t=N()}),true)
end
local function bH(fe,ff,fg,fh,z,col)
local t=S.tracers
t[#t+1]={x0=fe,y0=ff,x1=fg,y1=fh,z=z,col=col,at=S.frame}
while#t>40 do table.remove(t,1)end
end
local function dM(f,r,m)
local key=S.gun
local w=W[key]
if w==nil then return end
local c5=G.boxes(r.stage,r.wide)
local ox,oy=nil,nil
if OF.util.asks(OF.noodle,"muzzle")then ox,oy=OF.noodle.muzzle(0)end
if ox==nil then ox,oy=m.pos.x+math.cos(S.aim)*60,m.pos.y+95+math.sin(S.aim)*60 end
local lx,ly=ox-f.x,oy-f.y
S.serial=(S.serial+1)%100000
local list=targets()
local b_={}
local cB=0
local col=G.colour_of(ah())
for k=1,w.pellets do
local a=S.aim+G.pellet(S.serial,k,w.pellets,w.fan)
local dx,dy=math.cos(a),math.sin(a)
local eq=G.ray_boxes(c5,lx,ly,dx,dy,w.reach)
local bI,ai=nil,eq
for _,t in ipairs(list)do
local at,near=G.ray_body(ox,oy,dx,dy,ai,t.x,t.y)
if at~=nil and near<=K.BODY_R and at<ai then bI,ai=t,at end
end
if bI~=nil then
local s=b_[bI.li]or{t=bI,d=0,p=0,a=a,x=ox+dx*ai,y=oy+dy*ai}
s.d=s.d+w.dmg
s.p=s.p+w.power
b_[bI.li]=s
end
cB=math.max(cB,ai)
bH(ox,oy,ox+dx*ai,oy+dy*ai,m.pos.z+20,col)
end
for _,s in pairs(b_)do aF(s.t,s.d,s.a,math.min(80,s.p),am[key],s.x,s.y)end
bn(1,am[key],ox,oy,S.aim,cB,S.serial,w.pellets)
if OF.util.asks(OF.arms,"play")then
local a=ag(key)
OF.arms.play(a~=nil and a.sound or"pistol",nil,1)
end
if w.recoil>0 then
local kx=-math.cos(S.aim)*w.recoil
m.vel.x=m.vel.x+kx
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then
m.vel.y=m.vel.y-math.sin(S.aim)*w.recoil*0.6
end
m.forwardVel=m.forwardVel+kx*ad(m)
end
S.ammo=S.ammo-1
S.lastShot=S.frame
T(true)
end
local function c6(f,r,m)
local key=S.gun
if key==nil then return end
local er,es=m.pos.x+math.cos(S.aim)*40,m.pos.y+100+math.sin(S.aim)*40
S.serial=(S.serial+1)%100000
local ch=math.floor(math.max(0,math.min(K.THROW.boost,
(m.vel.x or 0)*math.cos(S.aim)+(m.vel.y or 0)*math.sin(S.aim))))
local fi={key=key,x=er-f.x,y=es-f.y,a=S.aim,t0=N(),mine=true,hit={},
z=m.pos.z+20,si=r.stage,wide=r.wide,boost=ch}
S.flights[#S.flights+1]=fi
bn(2,am[key],er,es,S.aim,ch,S.serial,1)
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
az(nil,0)
T(true)
end
local function bd(f)
local F=N()
local list=nil
local fj=K.THROW
for _,fl in ipairs(S.flights)do
if fl.mine and not fl.done then
local c7=G.boxes(fl.si,fl.wide)
fl.sim=fl.sim or G.flight_new(fl.x,fl.y,fl.a,fl.boost)
G.flight_to(c7,fl.sim,F-fl.t0,function(fk,py,st)
if fl.done or not G.flight_hurts(st)then return end
list=list or targets()
for _,t in ipairs(list)do
if not fl.hit[t.g]and G.seg_body(f.x+fk,f.y+py,f.x+st.x,f.y+st.y,t.x,t.y,30)then
fl.hit[t.g]=true
local power=fj.power*math.max(0.6,math.min(1.2,G.flight_speed(st)/fj.speed))
aF(t,fj.dmg,math.atan(st.vy,st.vx),power,am[fl.key],f.x+st.x,f.y+st.y)
fl.done=true
return
end
end
end)
if fl.sim.stop then fl.done=true end
end
end
end
G.ROW={
pop={5,3,10},poppop={5,3,10},snapheel={9,40,35},
tackle={12,46,50},tackle_late={8,34,55},
pivotkick={11,40,25},pivotkick_hi={11,40,40},pivotkick_lo={10,38,10},
arcswipe={10,40,80},shinsweep={10,36,65},
splitkick={11,40,35},splitkick_late={7,30,35},
hammerfist={15,44,-70},mulekick={12,42,30},mulekick_late={8,32,30},
wheelkick={10,40,80},wheelkick_late={6,28,60},
corkscrew={3,10,-50},corkscrew_late={3,10,-50},
swatback={14,46,40},
risingcut={5,30,75},risingcut_multi={2,10,85},risingcut_last={8,44,55},
topspin_multi={2,10,90},topspin_last={9,44,75},
}
G.CHAIN_STEP=14
function G.move_for(button,dN,sy,bJ,di,running,b0)
local c8=OF.kokit
if c8==nil then return nil end
if button=="A"then
if di then return c8.aerial_for(dN,sy,bJ)end
return c8.ground_for(dN,sy,false,false,running,b0)
end
local dir=c8.special_for(dN,sy)
if dir=="up"then return"risingcut"end
if di then return dir=="down"and"hammerfist"or"swatback_air"end
if dir=="down"then return"topspin"end
if dir=="side"then return"tackle"end
return"swatback"
end
local aA=nil
local function aU(m)
local fm=OF.kokit
local bo=OF.act.of(m)or 0
if aA==nil then
aA={}
for _,a in ipairs({ACT_BACKWARD_AIR_KB,ACT_FORWARD_AIR_KB,ACT_HARD_BACKWARD_AIR_KB,
ACT_HARD_FORWARD_AIR_KB,ACT_THROWN_BACKWARD,ACT_THROWN_FORWARD})do
if a~=nil then aA[a]=true end
end
end
if aA[bo]or S.hp<=0 then return false end
if OF.util.has_flag(bo,ACT_FLAG_AIR or 0x800)then
return fm.AIR_FROM[bo]==true or bo==ACT_FREEFALL
end
if OF.util.has_flag(bo,ACT_FLAG_CUSTOM_ACTION or(1<<30))then return false end
local group=bo&(ACT_GROUP_MASK or 0x1C0)
return group==(ACT_GROUP_STATIONARY or 0)or group==(ACT_GROUP_MOVING or 0x40)
end
local function O(c,b)
c.buttonPressed=(c.buttonPressed or 0)&~b
c.buttonDown=(c.buttonDown or 0)&~b
end
local function a0(m,button)
local KT=OF.kokit
if KT==nil or KT.ACT_GROUND==nil then return false end
local ci=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
if KT.mine(OF.act.of(m))then
local mv=KT.move_of(m)
local t=m.actionTimer or 0
if button=="A"and mv~=nil and mv.chain~=nil and t>=KT.CHAIN_FROM then
if KT.start(m,mv.chain,0)==nil then return false end
m.forwardVel=math.max(m.forwardVel or 0,G.CHAIN_STEP)
return true
end
if mv==nil or mv.iasa==nil or t<mv.iasa then return false end
elseif not aU(m)then
return false
end
local sx,et=S.rawX or 0,S.rawY or 0
local cj=ad(m)>0
local running=not ci and math.abs(m.forwardVel or 0)>=KT.DASH_SPEED
local b1=m.action==ACT_CROUCHING or m.action==ACT_START_CROUCHING
local key=G.move_for(button,sx,et,cj,ci,running,b1)
if key==nil then return false end
if key=="risingcut"then
if S.upUsed then return false end
S.upUsed=true
if S.flickAt~=nil and N()-S.flickAt<=K.UPB_FLICK and(S.jumps or 0)>0 then
S.jumps=S.jumps-1
end
S.flickAt=nil
end
if not ci and math.abs(sx)>=KT.STICK and math.abs(sx)>math.abs(et)and(sx>0)~=cj then
m.faceAngle.y=sx>0 and 0x4000 or 0xC000
m.forwardVel=-(m.forwardVel or 0)
end
return KT.start(m,key,0,(key=="topspin"and not ci)and 1 or 0)~=nil
end
G.press=a0
local function bp(f,r,m)
local KH,eu=OF.kohit,OF.kokit
if KH==nil or eu==nil or not eu.mine(OF.act.of(m))then return end
local bq,dO=KH.spheres_of(m)
if bq==nil or dO==nil then return end
local ck=tostring(dO.key)..":"..tostring(dO.seq)
if S.struckFor~=ck then S.struckFor,S.struck=ck,{}end
local list=nil
for _,s in ipairs(bq)do
local row=G.ROW[s.row or""]
if row~=nil then
list=list or targets()
for _,t in ipairs(list)do
local key=tostring(s.group)..":"..t.g
if not S.struck[key]then
local function cm(x,y)
local fo=math.max(t.y+K.BODY_LOW,math.min(t.y+K.BODY_HIGH,y))
return math.sqrt((t.x-x)^2+(fo-y)^2)<=s.r+K.BODY_R
end
local cr=cm(s.x,s.y)
or(s.px~=nil and cm((s.x+s.px)/2,(s.y+s.py)/2))
if cr then
S.struck[key]=true
local away=t.x>=m.pos.x and 1 or-1
if math.abs(t.x-m.pos.x)<8 then away=ad(m)end
local up=math.rad(row[3])
local ev=away>0 and up or(math.pi-up)
aF(t,row[1],ev,row[2],0,s.x,s.y,true)
if OF.util.asks(KH,"feel")then
KH.feel(gMarioStates[t.li],{x=s.x,y=s.y,z=s.z},row[1])
end
end
end
end
end
end
end
G.strikes=bp
function G.hear_hit(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
if OF.gamemodes.current()~=mode or not OF.gamemodes.is_running()then return false end
local bK=P(data.k)
if bK==nil or bK==0 then return false end
local f,r=G.field(),G.round()
if f==nil or r==nil or r.phase~=0 or N()<r.start+K.READY then return false end
local m=gMarioStates[0]
if m==nil then return false end
local dj=(tonumber(data.a)or 0)/4096*2*math.pi
local power=math.max(0,math.min(90,tonumber(data.p)or 0))
local dx,dy=math.cos(dj),math.sin(dj)
local near=math.abs((tonumber(data.x)or 0)-m.pos.x)<=K.HIT_SLACK
and(tonumber(data.y)or 0)>=m.pos.y-K.HIT_SLACK and(tonumber(data.y)or 0)<=m.pos.y+K.HIT_SLACK+160
if not near then return false end
if data.c==1 then
local d3=OF.ragdoll
if d3~=nil and d3.body~=nil and OF.util.asks(d3,"push")and S.koFrame~=nil
and S.frame-S.koFrame<K.CORPSE_FADE then
for i=1,#d3.body.p do d3.push(d3.body,i,dx*power*0.4,dy*power*0.4+4,0)end
end
return true
end
if OF.gamemodes.role(0)~=K.ROLE_IN or S.hp<=0 then return false end
local mine,cC=G.team_of(me.globalIndex),G.team_of(data.k)
if mine~=nil and mine==cC then return false end
local d=math.max(0,math.min(200,math.floor(tonumber(data.d)or 0)))
S.hp=math.max(0,S.hp-d)
S.hpBy=data.k
OF.util.publish_row(0,K.HP_ROW,string.format("%.0f %.0f",S.hp,S.hpBy))
S.hurtAt=S.frame
if OF.util.asks(OF.noodle,"hit")then OF.noodle.hit(0,dx,dy,power/20)end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if(tonumber(data.w)or 0)==0 then
if OF.util.asks(OF.kohit,"feel")then
OF.kohit.feel(m,{x=tonumber(data.x)or m.pos.x,y=tonumber(data.y)or m.pos.y+90,z=m.pos.z},d)
end
if d>=12 then OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_MED_DAMAGE or 4)end
end
local k=1+(K.HP-S.hp)/K.HP*0.8
local vx,vy=dx*power*k*0.9,math.max(dy*power*k,0)+power*0.35*k
if S.hp<=0 then
G.knock_out(m,vx,vy,"ko")
return true
end
m.vel.x,m.vel.y=vx,vy
if power>=20 and ACT_BACKWARD_AIR_KB~=nil then
local cD=vx>=0 and-1 or 1
m.faceAngle.y=cD>0 and 0x4000 or 0xC000
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
m.vel.y=vy
m.forwardVel=-math.abs(vx)
elseif power>0 then
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then set_mario_action(m,ACT_FREEFALL,0)end
m.vel.y=vy
m.forwardVel=vx*ad(m)
end
return true
end
function G.knock_out(m,fp,fq,bB)
S.koFrame=S.frame
S.outCause=bB
S.hp=0
OF.util.publish_row(0,K.HP_ROW,string.format("0 %.0f",S.hpBy or-1))
if S.gun~=nil then az(nil,0)T(true)end
if bB=="ko"then
m.vel.x,m.vel.y,m.vel.z=fp or 0,fq or 0,0
m.forwardVel=0
local dl=OF.ragdoll
local aG,why=false,nil
if dl~=nil and OF.util.asks(dl,"start")then
aG,why=dl.start(m,true)
aG=aG==true
if aG and dl.body~=nil then dl.body.corpse=true end
end
if not aG and dl~=nil and OF.util.asks(dl,"lie_dead")then aG=dl.lie_dead(m)==true end
S.limp,S.limpWhy=aG,why
OF.gamemodes.round_sound(SOUND_GENERAL_EXPLOSION6)
else
OF.gamemodes.round_sound(SOUND_MARIO_WAAAOOOW or SOUND_ACTION_HIT_3)
end
OF.gamemodes.set_role(0,K.ROLE_OUT)
if bB~="ko"then
local f=G.field()
if f~=nil then
local gx,gy,gz=bl(f)
bA(gx,gy,gz,0x4000)
end
end
end
local aw,ap=nil,{}
function G.crates()
local text=gGlobalSyncTable[K.CRATE_KEY]
if type(text)~="string"then text=""end
if text~=aw then
aw=text
ap={}
for s,k,x,y,fs in string.gmatch(text,"(%d+),(%d+),(%-?%d+),(%-?%d+),(%-?%d+)")do
ap[#ap+1]={serial=tonumber(s),kind=tonumber(k),x=tonumber(x),y=tonumber(y),
t0=tonumber(fs)}
end
end
return ap
end
function G.crate_drop(c,F)
return math.max(0,K.CRATE_FROM-K.CRATE_FALL*(F-c.t0))
end
local aV,a3=nil,{}
local function bL()
local text=gGlobalSyncTable[K.GOT_KEY]
if type(text)~="string"then text=""end
if text~=aV then
aV=text
a3={}
for s,g in string.gmatch(text,"(%d+):(%d+)")do a3[tonumber(s)]=tonumber(g)end
end
return a3
end
local function bf(f,m)
local F=N()
local cE=bL()
if S.take~=nil then
local g=cE[S.take.serial]
if g==ah()then
local key=G.ORDER[S.take.kind]
if key~=nil and S.gun==nil then
az(key,W[key].mag)
T(true)
OF.gamemodes.round_sound(SOUND_GENERAL_COIN)
if OF.util.asks(OF.hud,"callout")then OF.hud.callout(G.weapon_name(key),"good")end
end
S.take=nil
elseif g~=nil or S.frame-S.take.at>K.TAKE_WAIT then
S.hidden[S.take.serial]=nil
S.take=nil
end
return
end
if S.gun~=nil then return end
for _,c in ipairs(G.crates())do
if cE[c.serial]==nil and G.crate_drop(c,F)<=0 then
local ft,wy=f.x+c.x,f.y+c.y
if math.abs(m.pos.x-ft)<=K.CRATE_REACH and m.pos.y>wy-120 and m.pos.y<wy+180 then
S.take={serial=c.serial,kind=c.kind,at=S.frame}
S.hidden[c.serial]=true
OF.util.publish_row(0,K.TAKE_ROW,c.serial)
return
end
end
end
end
function mode.update()
S.frame=S.frame+1
local f,r=G.field(),G.round()
local m=gMarioStates[0]
if OF.util.asks(OF.noodle,"step")then OF.noodle.step(dJ)end
G.watch_rows()
if f==nil or r==nil or m==nil or m.pos==nil or not G.here_ok(f)then return end
local L=ledger()
if L~=nil then L:to_score()end
bY(f,r)
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
local F=N()
local role=OF.gamemodes.role(0)
S.aim=aT(m)
if role~=K.ROLE_IN then
if OF.util.asks(OF.noodle,"aim")then OF.noodle.aim(0,nil)end
return
end
if r.phase~=0 then return end
if F<r.start+K.READY then
local sp=S.spawnAt
if sp~=nil and(m.pos.y<sp.y-150 or math.abs(m.pos.x-sp.x)>400)then
bA(sp.x,sp.y,sp.z,sp.yaw)
end
return
end
local fu,fv,fw=G.extent(r.stage,r.wide)
if m.pos.y<f.y+fw-K.VOID_DROP or m.pos.x<f.x+fu-K.VOID_SIDE or m.pos.x>f.x+fv+K.VOID_SIDE then
G.knock_out(m,0,0,"void")
return
end
if OF.util.asks(OF.noodle,"aim")then OF.noodle.aim(0,S.gun~=nil and S.aim or nil)end
bd(f)
bf(f,m)
local aH,c9,b2=S.inB==true,S.inBHeld==true,S.inZ==true
S.inB,S.inZ=false,false
bp(f,r,m)
if OF.gm_ko_helpless~=nil and OF.gm_ko_helpless()then OF.gm_ko_set_helpless(false)end
if S.gun~=nil then
if aH then S.freshB=true end
if b2 or(aH and S.ammo<=0)then
c6(f,r,m)
elseif S.ammo>0 and S.frame-S.lastShot>=G.gap(S.gun)
and(aH or(c9 and S.freshB and G.auto(S.gun)))then
dM(f,r,m)
end
T(false)
end
end
function G.read_aim(m,c)
local x,y=tonumber(c.extStickX)or 0,tonumber(c.extStickY)or 0
if x*x+y*y<K.DEAD*K.DEAD then
x,y=0,0
local bC=c.buttonDown or 0
if OF.util.has_flag(bC,R_CBUTTONS or 0x1)then x=x+64 end
if OF.util.has_flag(bC,L_CBUTTONS or 0x2)then x=x-64 end
if OF.util.has_flag(bC,U_CBUTTONS or 0x8)then y=y+64 end
if OF.util.has_flag(bC,D_CBUTTONS or 0x4)then y=y-64 end
end
S.aimX,S.aimY=x,y
c.extStickX,c.extStickY=0,0
for _,b in ipairs({U_CBUTTONS or 0x8,D_CBUTTONS or 0x4,L_CBUTTONS or 0x2,R_CBUTTONS or 0x1})do
c.buttonPressed=(c.buttonPressed or 0)&~b
c.buttonDown=(c.buttonDown or 0)&~b
end
end
local function br(m,cF)
local r=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+70,m.pos.z,
cF*K.WALL_REACH,0,0)
local b3=r~=nil and r.surface or nil
if b3==nil or b3.normal==nil then return false end
return(b3.normal.x or 0)*cF<-0.5
end
function G.wall_step(m,c,da)
local ew=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local cs=OF.util.asks(OF.kokit,"mine")and OF.kokit.mine(OF.act.of(m))
if not ew or cs or(m.action==ACT_WALL_KICK_AIR and(m.actionTimer or 0)<6)then
S.cling=nil
return false
end
local x=S.rawX or 0
local ax=nil
if x>30 then ax=1 elseif x<-30 then ax=-1 end
local cl=S.cling
if cl==nil then
if ax==nil or(m.vel.y or 0)>8 or not br(m,ax)then return false end
cl={side=ax,at=S.frame,push=S.frame}
S.cling=cl
end
if not br(m,cl.side)then
S.cling=nil
return false
end
if da or(ax~=nil and ax~=cl.side)then
S.cling=nil
local yaw=cl.side>0 and 0xC000 or 0x4000
m.faceAngle.y=yaw
set_mario_action(m,ACT_WALL_KICK_AIR,0)
m.faceAngle.y=yaw
m.vel.y=K.WALL_JUMP_UP
m.forwardVel=K.WALL_JUMP_OUT
m.flags=m.flags&~(MARIO_UNKNOWN_08 or 0x8)
S.jumps=1
O(c,A_BUTTON)
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_TERRAIN_JUMP or SOUND_ACTION_SPIN)
return true
end
if ax==cl.side then cl.push=S.frame
elseif S.frame-cl.push>6 then
S.cling=nil
return false
end
if(ACT_AIR_HIT_WALL~=nil and m.action==ACT_AIR_HIT_WALL)
or(ACT_SOFT_BONK~=nil and m.action==ACT_SOFT_BONK)then
set_mario_action(m,ACT_FREEFALL,0)
end
if(m.vel.y or 0)<K.CLING_SLIDE then m.vel.y=K.CLING_SLIDE end
m.forwardVel,m.vel.x=0,0
m.faceAngle.y=cl.side>0 and 0x4000 or 0xC000
return false
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
local f,r=G.field(),G.round()
if f==nil or r==nil or not G.here_ok(f)then return end
OF.neonkit.stick_to_picture(m)
S.rawX=m.controller~=nil and tonumber(m.controller.stickX)or 0
S.rawY=OF.neonkit.flat_stick(m)
local c=m.controller
if c==nil or OF.gamemodes.role(0)~=K.ROLE_IN then return end
G.read_aim(m,c)
local bM=S.gun~=nil and OF.util.asks(OF.input,"mouse_driving")and OF.input.mouse_driving()
S.fireButtons=bM and(R_TRIG|B_BUTTON)or R_TRIG
if(c.buttonPressed or 0)&S.fireButtons~=0 then S.inB=true end
if OF.util.has_flag(c.buttonPressed or 0,Z_TRIG)then S.inZ=true end
S.inBHeld=(c.buttonDown or 0)&S.fireButtons~=0
S.upWas,S.upNow=S.upNow==true,(S.rawY or 0)>=K.JUMP_UP
if r.phase~=0 or N()<r.start+K.READY then
c.stickX,c.stickY,c.stickMag=0,0,0
OF.input.clear_pad(c)
S.inB,S.inZ,S.inBHeld=false,false,false
S.upNow,S.cling=true,nil
return
end
local b4=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
if not b4 then S.upUsed=false end
local pA=OF.util.has_flag(c.buttonPressed or 0,A_BUTTON)
local pB=OF.util.has_flag(c.buttonPressed or 0,B_BUTTON)and(S.fireButtons or 0)&B_BUTTON==0
local bN=(X_BUTTON or 0x40)|(Y_BUTTON or 0x80)
local dm=(c.buttonPressed or 0)&bN~=0
local ex=(c.buttonDown or 0)&bN~=0
local aB=(S.upNow and not S.upWas and not pB)or dm
local db=S.upNow or ex
O(c,A_BUTTON)
O(c,B_BUTTON)
O(c,R_TRIG)
O(c,X_BUTTON or 0x40)
O(c,Y_BUTTON or 0x80)
if S.gun~=nil then O(c,Z_TRIG)end
if pA then
a0(m,"A")
elseif pB then
S.bBuf=(not a0(m,"B"))and N()or nil
elseif S.bBuf~=nil then
if N()-S.bBuf>K.B_BUFFER or a0(m,"B")then S.bBuf=nil end
end
if G.wall_step(m,c,aB)then return end
if aB and OF.util.asks(OF.kokit,"mine")and OF.kokit.mine(OF.act.of(m))then
local dP=OF.kokit.move_of(m)
if dP~=nil and dP.iasa~=nil and(m.actionTimer or 0)>=dP.iasa then
set_mario_action(m,b4 and ACT_FREEFALL or ACT_IDLE,0)
end
end
if aB then c.buttonPressed=(c.buttonPressed or 0)|A_BUTTON end
if db then c.buttonDown=(c.buttonDown or 0)|A_BUTTON end
if S.gun~=nil then
local a=aT(m)
local dx=math.cos(a)
local running=math.abs(m.forwardVel or 0)>6 and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
if not running and math.abs(dx)>0.25 and(dx>0)~=(ad(m)>0)then
local yaw=dx>0 and 0x4000 or 0xC000
m.faceAngle.y=yaw
if m.marioObj~=nil then m.marioObj.oFaceAngleYaw=yaw end
end
end
local ey=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local cn=aB and not dm
if not b4 then S.jumps=0 end
if not ey then
if aB then S.jumps=1 S.flickAt=cn and N()or nil end
elseif aB and(S.jumps or 0)<2 and m.action~=ACT_DIVE and m.action~=ACT_WALL_KICK_AIR then
S.jumps=(S.jumps or 0)+1
S.flickAt=cn and N()or nil
S.airJumpNow=true
set_mario_action(m,ACT_DOUBLE_JUMP,0)
end
end
function G.jump_launch(m)
return(42+0.25*math.abs(m.forwardVel or 0))*K.JUMP_BOOST
end
function G.after_mario(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()==OF.gamemodes.OFF then return end
local f=G.field()
if f==nil or not G.here_ok(f)then return end
if OF.gamemodes.role(0)~=K.ROLE_IN and not S.limp then return end
OF.neonkit.hold_line(m,f.z)
local bO=OF.act.of(m)
if bO~=S.boostWas or S.airJumpNow then
S.boostWas=bO
if(bO==ACT_JUMP or bO==ACT_DOUBLE_JUMP)and((m.vel.y or 0)>0 or S.airJumpNow)then
m.vel.y=G.jump_launch(m)
m.flags=m.flags&~(MARIO_UNKNOWN_08 or 0x8)
end
S.airJumpNow=false
end
if OF.util.asks(OF.kokit,"mine")and OF.kokit.mine(bO)then
local ez=OF.kokit.move_of(m)
if ez~=nil and ez.key=="risingcut"then m.flags=m.flags&~(MARIO_UNKNOWN_08 or 0x8)end
end
if S.cling~=nil and MARIO_ANIM_START_WALLKICK~=nil then
set_mario_animation(m,MARIO_ANIM_START_WALLKICK)
end
if OF.util.asks(OF.kokit,"mine")and OF.kokit.mine(OF.act.of(m))then
local yaw=ad(m)>0 and 0x4000 or 0xC000
if m.faceAngle.y~=yaw then m.faceAngle.y=yaw end
end
end
OF.gamemodes.hook("noodlebrawl",HOOK_MARIO_UPDATE,function(m)G.after_mario(m)end,OF.LOCAL_MARIO)
local a4=nil
function G.swap(m,cG)
if m==nil or m.playerIndex~=0 then return nil end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.gamemodes.role(0)~=K.ROLE_IN then return nil end
if a4==nil then
a4={}
for _,a in ipairs({ACT_TRIPLE_JUMP,ACT_SPECIAL_TRIPLE_JUMP,ACT_FLYING_TRIPLE_JUMP,ACT_LONG_JUMP})do
if a~=nil then a4[a]=ACT_JUMP end
end
for _,a in ipairs({ACT_GROUND_POUND,ACT_FLYING})do
if a~=nil then a4[a]=1 end
end
end
return a4[cG]
end
OF.gamemodes.hook("noodlebrawl",HOOK_BEFORE_SET_MARIO_ACTION,function(m,cH)return G.swap(m,cH)end)
function G.watch_rows()
S.outSeen=S.outSeen or{}
for li=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[li]
if np~=nil and np.connected and OF.groups.same(li)then
local g=np.globalIndex
local row=gPlayerSyncTable[li]
local text=row~=nil and row[K.HP_ROW]or nil
if text~=S.hpSeen[g]then
local was=S.hpSeen[g]
S.hpSeen[g]=text
local eA,by=bw(li)
if was~=nil and eA<K.HP then S.bars[g]=S.frame end
if was~=nil and eA<=0 and string.sub(was,1,2)~="0 "then
local aN=P(by)
local dQ=OF.hud
if dQ~=nil and OF.util.asks(dQ,"feed_push")then
local c=G.colour_of(g)
local e={left=aN~=nil and gNetworkPlayers[aN].name or np.name,
icon="kill",mine=li==0 or aN==0}
if aN~=nil then e.right=np.name else e.left=np.name end
pcall(dQ.feed_push,e)
end
end
end
if S.frame%10==li%10 then
local want=mode.paint(li)
if want~=nil and SHIRT~=nil
and OF.util.optional("network_player_get_override_palette_color_channel",want.r,np,SHIRT,0)~=want.r
and OF.util.asks(OF.teams,"repaint")then
OF.teams.repaint(li)
end
end
local dc=G.alive(g)
if dc then S.outSeen[g]=nil
elseif S.outSeen[g]==nil and OF.gamemodes.role(li)==K.ROLE_OUT then S.outSeen[g]=S.frame end
end
end
end
function G.hear_fx(data)
local me=gNetworkPlayers[0]
if me==nil or data.g==me.globalIndex then return false end
if OF.gamemodes.current()~=mode or not OF.gamemodes.is_running()then return false end
local b5=S.heardFx[data.g]
if b5~=nil and data.n<=b5 and b5-data.n<50000 then return false end
S.heardFx[data.g]=data.n
local f,r=G.field(),G.round()
if f==nil or r==nil or not G.here_ok(f)then return false end
local key=G.ORDER[data.w or 0]
local dn=(data.a or 0)/4096*2*math.pi
local cI=P(data.g)
local z=(cI~=nil and gMarioStates[cI]~=nil)and gMarioStates[cI].pos.z+20 or f.z+20
if data.k==1 and key~=nil then
local w=W[key]
local col=G.colour_of(data.g)
local dd=G.boxes(r.stage,r.wide)
for k=1,math.min(w.pellets,data.c or 1)do
local a=dn+G.pellet(data.s or 0,k,w.pellets,w.fan)
local dx,dy=math.cos(a),math.sin(a)
local dp=G.ray_boxes(dd,data.x-f.x,data.y-f.y,dx,dy,math.min(w.reach,(data.l or w.reach)+40))
bH(data.x,data.y,data.x+dx*dp,data.y+dy*dp,z,col)
end
if OF.util.asks(OF.arms,"play")and cI~=nil then
local a=ag(key)
OF.arms.play(a~=nil and a.sound or"pistol",cI,1)
end
elseif data.k==2 and key~=nil then
S.flights[#S.flights+1]={key=key,x=data.x-f.x,y=data.y-f.y,a=dn,
t0=data.t or N(),mine=false,hit={},z=z,si=r.stage,wide=r.wide,boost=data.l or 0}
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
end
return true
end
OF.packet_kind(K.PACKET_HIT,{round=true,
fields={k="gi",v="gi",d="int",a="int",p="int",w="int",x="int",y="int",c="int"}},
G.hear_hit)
OF.packet_kind(K.PACKET_FX,{round=true,
fields={n="int",g="gi",k="int",w="int",x="int",y="int",a="int",l="int",
s="int",c="int",t="int"}},G.hear_fx)
local function b6(r)
local left,sides,cJ=0,{},nil
for _,g in ipairs(J())do
if G.alive(g)then
left=left+1
local b7=r.teams and(G.team_of(g)or 0)or g
if sides[b7]==nil then sides[b7]=true end
cJ=b7
end
end
local count=0
for _ in pairs(sides)do count=count+1 end
return count,cJ,left
end
local function aC(g)
local eB=P(g)
local eC=eB~=nil and gNetworkPlayers[eB]or nil
return eC~=nil and eC.name or"?"
end
local function a5(serial)
local total=0
for _,key in ipairs(G.ORDER)do total=total+W[key].weight end
local b8=(serial*2654435761)%total
for i,key in ipairs(G.ORDER)do
b8=b8-W[key].weight
if b8<0 then return i end
end
return 1
end
local function aa()
local parts={}
for _,c in ipairs(H.crates)do
parts[#parts+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",c.serial,c.kind,c.x,c.y,c.t0)
end
OF.util.publish(K.CRATE_KEY,table.concat(parts,";"))
end
local function bg()
local parts={}
for i=math.max(1,#H.got-7),#H.got do parts[#parts+1]=H.got[i]end
OF.util.publish(K.GOT_KEY,table.concat(parts," "))
end
local function bh(r,F)
local opt=OF.gamemodes.option_now("crates")or"normal"
if opt=="none"then return end
local n=#J()
local co=(n>=12 and 60 or(n>=6 and 105 or 150))
local cK=(n>=12 and 6 or(n>=6 and 4 or 2))
if opt=="many"then co,cK=math.floor(co/2),cK+2 end
for _,entry in ipairs(OF.util.connected_players())do
local dR=gNetworkPlayers[entry.localIndex]
local row=gPlayerSyncTable[entry.localIndex]
local serial=row~=nil and tonumber(row[K.TAKE_ROW])or nil
if dR~=nil and serial~=nil and serial>0 and G.alive(dR.globalIndex)then
for i,c in ipairs(H.crates)do
if c.serial==serial and G.crate_drop(c,F)<=0 then
table.remove(H.crates,i)
H.got[#H.got+1]=string.format("%.0f:%.0f",serial,dR.globalIndex)
bg()
aa()
break
end
end
end
end
if H.nextCrate~=nil and F>=H.nextCrate and#H.crates<cK then
H.crateSerial=H.crateSerial+1
local x,y=G.crate_spot(r.stage,r.wide,H.crateSerial)
H.crates[#H.crates+1]={serial=H.crateSerial,kind=a5(H.crateSerial),x=x,y=y,t0=F}
aa()
H.nextCrate=F+co
elseif H.nextCrate~=nil and F>=H.nextCrate then
H.nextCrate=F+co
end
end
local function aj(r,F,aW)
local a6=-1
if aW~=nil then
if r.teams then
a6=20+aW
local fH=ab()
if fH~=nil then fH:add(aW,1)end
local L=ledger()
for _,g in ipairs(J())do
if G.team_of(g)==aW and L~=nil then L:add(g,1)end
end
else
a6=aW
local L=ledger()
if L~=nil then L:add(aW,1)end
end
end
ae(r.n,r.target,1,r.stage,r.wide,r.teams,r.start,a6)
H.between=F+K.BETWEEN
H.crates={}
aa()
end
local function bP(r)
local best,who,a7=-1,nil,false
if r.teams then
local fI=ab()
for t=1,4 do
local w=fI~=nil and fI:of(t)or 0
if w>best then best,who,a7=w,t,false elseif w==best then a7=true end
end
else
local L=ledger()
for _,g in ipairs(J())do
local w=L~=nil and L:of(g)or 0
if w>best then best,who,a7=w,g,false elseif w==best then a7=true end
end
end
return who,best,a7
end
local function aD(r,a8)
local who,best,dS=bP(r)
if who==nil or dS or best<=0 then
OF.gamemodes.finish((a8 or"")..(math.max(0,best)==1 and"A draw at 1 round win."or"A draw at @ round wins."),nil,tostring(math.max(0,best)))
return
end
if r.teams then
local names={}
for _,entry in ipairs(OF.gamemodes.played())do
local dT=entry.np
if dT~=nil and G.team_of(dT.globalIndex)==who then names[#names+1]=dT.name end
end
OF.gamemodes.finish((a8 or"")..(best==1 and"Team @ won with 1 round win."or"Team @ won with @ round wins."),{names=names},G.TEAM_NAMES[who],
tostring(best))
else
local name=aC(who)
OF.gamemodes.finish((a8 or"")..(best==1 and"@ won with 1 round win."or"@ won with @ round wins."),name,name,tostring(best))
end
end
function mode.host_update()
if G.noRoom and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
G.noRoom=false
OF.gamemodes.abandon("Noodle Brawl is played in a round arena.")
return
end
local f,r=G.field(),G.round()
if f==nil or r==nil then return end
local F=N()
local cL=J()
if#cL<2 then
if#cL==1 then
local name=aC(cL[1])
OF.gamemodes.finish("@ won.",name,name)
else
OF.gamemodes.abandon("Nobody left to play Noodle Brawl.")
end
return
end
if r.phase==0 then
if F<r.start+K.READY then return end
bh(r,F)
local count,dU=b6(r)
if count<=1 then
aj(r,F,count==1 and dU or nil)
elseif F>=r.start+K.READY+K.ROUND_TIME then
aj(r,F,nil)
end
elseif H.between~=nil and F>=H.between then
H.between=nil
local who,best=bP(r)
if who~=nil and best>=r.target then
aD(r,nil)
return
end
G.start_round(r.n+1)
end
end
function mode.on_timeout()
local r=G.round()
if r==nil then
OF.gamemodes.finish("Time - nobody scored.")
return
end
aD(r,"Time - ")
end
function mode.still_winnable()
return#J()>=2
end
local function build(f,r)
local key=string.format("%.0f:%.0f:%.0f:%.0f:%.0f",r.stage,r.wide and 1 or 0,f.level,f.x,f.y)
local stage=OF.neonkit.stage(K.KEY)
if S.built==key and stage:built()then return end
local spec={boxes={},strips={},panels={}}
local z0,z1=f.z-K.DEEP/2,f.z+K.DEEP/2
for _,b in ipairs(G.boxes(r.stage,r.wide))do
spec.boxes[#spec.boxes+1]={f.x+b[1],f.x+b[2],f.y+b[3],f.y+b[4],z0,z1,look=b.look,tag="deck"}
for _,z in ipairs({z1+6,z0+6})do
spec.strips[#spec.strips+1]={f.x+b[1],f.y+b[4]+2,f.x+b[2],f.y+b[4]+2,z,colour=b.strip}
end
end
local eD,eE,eF,eG=G.extent(r.stage,r.wide)
local w,h=eE-eD+16000,(eG-eF)+12000
spec.panels[1]={f.x+(eD+eE)/2,f.y+(eF+eG)/2-600,z0-260,w,h}
if stage:build(key,spec)then S.built=key end
end
local function al()
OF.neonkit.stage(K.KEY):clear()
S.built=nil
for serial,o in pairs(S.crateObjs)do
if OF.util.owns(o.box)then OF.util.optional("obj_mark_for_deletion",nil,o.box)end
if OF.util.owns(o.gun)then OF.util.optional("obj_mark_for_deletion",nil,o.gun)end
S.crateObjs[serial]=nil
end
for _,eH in ipairs(S.flights)do
if OF.util.owns(eH.o)then OF.util.optional("obj_mark_for_deletion",nil,eH.o)end
end
S.flights={}
if OF.util.asks(OF.noodle,"guns_clear")then OF.noodle.guns_clear()end
OF.neonkit.light_off(K.KEY)
OF.neonkit.lens_off(K.KEY)
end
G.clear_stage=al
local function b9(model,x,y,z,scale)
if model==nil then return nil end
return OF.slots.spawn_non_sync(OF.mgkit.PROP_BHV or id_bhvStaticObject,model,x,y,z,function(n)
n.oOpacity=255
OF.util.optional("obj_scale",nil,n,scale or 1)
end)
end
local function bi(f)
local F=N()
local live={}
local dV=bL()
for _,c in ipairs(G.crates())do
if dV[c.serial]==nil and not S.hidden[c.serial]then
live[c.serial]=true
local o=S.crateObjs[c.serial]
if o==nil then
local key=G.ORDER[c.kind]or"pistol"
o={box=b9(OF.neonkit.block_model("amber"),0,0,0,K.CRATE_SIZE),
gun=b9(OF.neonkit.model("of_wpn_"..key.."_geo"),0,0,0,0.25*1.8)}
S.crateObjs[c.serial]=o
end
local ca=G.crate_drop(c,F)
local wx,eI=f.x+c.x,f.y+c.y+ca
if o.box~=nil then
o.box.oPosX,o.box.oPosY,o.box.oPosZ=wx,eI,f.z
o.box.oFaceAngleYaw=(o.box.oFaceAngleYaw+(ca>0 and 600 or 0))%65536
end
if o.gun~=nil then
o.gun.oPosX,o.gun.oPosY,o.gun.oPosZ=wx,eI+130+10*math.sin(S.frame*0.12),f.z
o.gun.oFaceAngleYaw=(S.frame*500)%65536
end
if ca<=0 and o.landed~=true then
o.landed=true
OF.gamemodes.round_sound_throttled("nbcrate",4,SOUND_GENERAL_BOX_LANDING or SOUND_ACTION_HIT_2)
end
end
end
for serial,o in pairs(S.crateObjs)do
if not live[serial]then
if OF.util.owns(o.box)then OF.util.optional("obj_mark_for_deletion",nil,o.box)end
if OF.util.owns(o.gun)then OF.util.optional("obj_mark_for_deletion",nil,o.gun)end
S.crateObjs[serial]=nil
end
end
end
local function a9(f)
local F=N()
local keep={}
for _,U in ipairs(S.flights)do
local de=G.boxes(U.si,U.wide)
U.view=G.flight_to(de,U.view or G.flight_new(U.x,U.y,U.a,U.boost),math.max(0,F-U.t0))
local x,y,dW=U.view.x,U.view.y,U.view.stop
if dW and(U.stopAt==nil)then U.stopAt=F end
if U.stopAt~=nil and F-U.stopAt>45 then
if OF.util.owns(U.o)then OF.util.optional("obj_mark_for_deletion",nil,U.o)end
else
if U.o==nil then U.o=b9(OF.neonkit.model("of_wpn_"..U.key.."_geo"),0,0,0,0.25*1.5)end
if U.o~=nil then
U.o.oPosX,U.o.oPosY,U.o.oPosZ=f.x+x,f.y+y,U.z
U.o.oFaceAngleYaw=0x4000
U.o.oFaceAnglePitch=U.stopAt==nil and math.floor(U.view.spin)or 0
end
keep[#keep+1]=U
end
end
S.flights=keep
end
local function bQ()
if not OF.util.asks(OF.noodle,"gun")then return end
for cb=0,MAX_PLAYERS-1 do
local dX=gNetworkPlayers[cb]
local key,cM=nil,nil
if dX~=nil and dX.connected and OF.groups.same(cb)and G.alive(dX.globalIndex)then
if cb==0 then key,cM=S.gun,S.aim else
local k,_,a=bF(cb)
key,cM=k,a
end
end
if cb~=0 and OF.util.asks(OF.noodle,"aim")then OF.noodle.aim(cb,key~=nil and cM or nil)end
local w=key~=nil and W[key]or nil
OF.noodle.gun(cb,key,w~=nil and(key=="sniper"and 70 or 45)or nil)
end
end
function G.lens_shot(f,r,aI)
local fx,fy,fz,fB=G.extent(r.stage,r.wide)
local bs,bR,bS,bT=nil,nil,nil,nil
if not aI then
for _,g in ipairs(J())do
local eJ=P(g)
if eJ~=nil and G.alive(g)then
local m=gMarioStates[eJ]
if m~=nil and m.pos~=nil then
bs=math.min(bs or m.pos.x,m.pos.x)
bR=math.max(bR or m.pos.x,m.pos.x)
bS=math.min(bS or m.pos.y,m.pos.y)
bT=math.max(bT or m.pos.y+160,m.pos.y+160)
end
end
end
end
if bs==nil then
bs,bR,bS,bT=f.x+fx,f.x+fy,f.y+fz-200,f.y+fB+300
end
local w=(bR-bs)/2+K.MARGIN_X
local h=(bT-bS)/2+K.MARGIN_Y
local back=math.max(w/0.72,h/0.40)
local dY,dZ=(bs+bR)/2,(bS+bT)/2
if not aI and back>K.LENS_MAX then
local m=gMarioStates[0]
if OF.gamemodes.role(0)==K.ROLE_IN and m~=nil then
dY=m.pos.x+(dY-m.pos.x)*0.35
dZ=m.pos.y+80+(dZ-m.pos.y-80)*0.35
end
back=K.LENS_MAX
end
if aI then back=math.max(back,K.LENS_MIN)else back=math.max(K.LENS_MIN,math.min(K.LENS_MAX,back))end
return dY,dZ,f.z,back,K.LENS_UP
end
function mode.spectate_shot()
local f,r=G.field(),G.round()
if f==nil or r==nil or not G.here_ok(f)then return nil end
local eK,eM,eN,back,up=G.lens_shot(f,r,true)
return eK,eM+up,eN+back,eK,eM,eN
end
function mode.scenery()
local f,r=G.field(),G.round()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or r==nil or not G.here_ok(f)
or not OF.util.round_screen()then
al()
return
end
build(f,r)
local d_=(G.STAGES[r.stage]or G.STAGES[1]).tint
OF.neonkit.light(K.KEY,d_)
bi(f)
a9(f)
bQ()
local cc=OF.gamemodes.role(0)~=K.ROLE_IN
local fC,fD,fE,back,up=G.lens_shot(f,r,cc)
OF.neonkit.lens(K.KEY,fC,fD,fE,back,up)
if S.roundSeen~=r.n or S.phaseSeen~=r.phase then
local first=S.roundSeen==nil
local cd=S.phaseSeen
S.roundSeen,S.phaseSeen=r.n,r.phase
if r.phase==0 then
S.tracers={}
for serial in pairs(S.hidden)do S.hidden[serial]=nil end
if S.bannerRound~=r.n and OF.util.asks(OF.hud,"banner")then
S.bannerRound=r.n
OF.hud.banner("round",OF.lang.fill("ROUND @",tostring(r.n)),
OF.lang.t((G.STAGES[r.stage]or G.STAGES[1]).name),{hold=50})
end
elseif r.phase==1 and cd==0 and not first then
G.say_round(r)
end
end
end
function G.say_round(r)
local cN=OF.hud
if cN==nil or not OF.util.asks(cN,"banner")then return end
if r.winner==nil or r.winner<0 then
cN.banner("roundend",OF.lang.t("NOBODY TAKES IT"),OF.lang.t("A round without a winner"))
return
end
local mine=G.team_of(ah())
if r.winner>=20 then
local t=r.winner-20
cN.banner("roundend",OF.lang.fill("TEAM @",string.upper(OF.lang.t(G.TEAM_NAMES[t]or"?"))),
OF.lang.t(mine==t and"Your team takes the round"or"takes the round"))
else
cN.banner("roundend",string.upper(aC(r.winner)),
OF.lang.t(r.winner==ah()and"You take the round"or"takes the round"))
end
OF.gamemodes.round_sound(SOUND_GENERAL_STAR_APPEARS or SOUND_MENU_STAR_SOUND)
end
local function bU(c)return{c[1],c[2],c[3]}end
local aq,ay={x=0,y=0,z=0},{x=0,y=0,z=0}
local function aX(x,y,z)
aq.x,aq.y,aq.z=x,y,z
if not OF.util.asks(OF.util,"world_screen")or not OF.util.world_screen(aq,ay)then return nil end
return ay.x,ay.y
end
G.to_screen=aX
local function bD()
S.mouseAim=nil
if not(OF.util.asks(OF.input,"mouse_driving")and OF.input.mouse_driving())then return end
local m=gMarioStates[0]
if m==nil then return end
local eO=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local eP=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if eO==nil or eP==nil then return end
local eQ,fF=aX(m.pos.x,m.pos.y+95,m.pos.z)
if eQ==nil then return end
local dx,dy=eO-eQ,fF-eP
if dx*dx+dy*dy<K.MOUSE_DEAD*K.MOUSE_DEAD then return end
S.mouseAim=math.atan(dy,dx)
end
local function ce()
if S.gun==nil or OF.gamemodes.role(0)~=K.ROLE_IN then return end
local m=gMarioStates[0]
local mx,my=nil,nil
if OF.util.asks(OF.noodle,"muzzle")then mx,my=OF.noodle.muzzle(0)end
local a=OF.util.asks(OF.noodle,"aim_drawn")and OF.noodle.aim_drawn(0)or nil
if mx==nil or a==nil or m==nil then return end
local c=G.colour_of(ah())
OF.util.world_line({x=mx,y=my,z=m.pos.z+18},
{x=mx+math.cos(a)*260,y=my+math.sin(a)*260,z=m.pos.z+18},2,c[1],c[2],c[3],90)
end
local function ba()
local keep={}
for _,t in ipairs(S.tracers)do
local cO=S.frame-t.at
if cO<=4 then
local a=math.max(40,255-cO*55)
OF.util.world_line({x=t.x0,y=t.y0,z=t.z},{x=t.x1,y=t.y1,z=t.z},
cO==0 and 4 or 2,t.col[1],t.col[2],t.col[3],a)
keep[#keep+1]=t
end
end
S.tracers=keep
end
function G.bar_of(d0,df,a1)
if not df or d0==nil or d0<=0 then return nil end
local cp=0
if a1~=nil and a1>=0 and a1<K.PULSE then cp=1-a1/K.PULSE end
return math.min(d0,K.HP)/K.HP,cp
end
mode.tagHealth=true
function mode.tag_health(eR)
local d1=gNetworkPlayers[eR]
if d1==nil or not d1.connected then return nil end
local g=d1.globalIndex
local at=S.bars[g]
if at~=nil and S.frame-at>K.BAR_SHOWN then S.bars[g],at=nil,nil end
return G.bar_of(bw(eR),G.alive(g),at~=nil and S.frame-at or nil)
end
local function bV()
local bb=OF.hud
local _,sh=bb.screen()
local x,y,w=bb.MARGIN+6,sh-150,250
bb.plate(x-8,y-8,w+16,86,{})
local c=G.colour_of(ah())
bb.rect(x,y+4,14,14,bU(c),255)
local hp=OF.gamemodes.role(0)==K.ROLE_IN and S.hp or 0
bb.text(OF.lang.t("HEALTH"),x+22,y,"body","ink2",220,"left")
bb.digits(tostring(math.max(0,hp)),x+w,y-2,"body",hp>35 and bU(c)or{255,80,70},255,"right")
bb.rect(x,y+28,w,6,{30,32,52},220)
bb.rect(x,y+28,w*math.max(0,hp)/K.HP,6,hp>35 and bU(c)or{255,80,70},255)
if S.gun~=nil then
bb.text(OF.lang.t(G.weapon_name(S.gun)),x,y+42,"body","ink",255,"left")
local most=W[S.gun].mag
local pip=math.min(9,math.floor((w-100)/most))
for k=1,most do
local fG=x+w-(most-k+1)*pip
bb.rect(fG,y+48,math.max(2,pip-2),12,k<=S.ammo and{255,210,90}or{60,62,80},240)
end
else
bb.text(OF.lang.t("Fists"),x,y+42,"body","ink2",220,"left")
end
end
local function bW(r)
local rows={}
if r.teams then
local fJ=ab()
for t=1,4 do
local cP=fJ~=nil and fJ:of(t)or 0
rows[#rows+1]={name=OF.lang.t(G.TEAM_NAMES[t]),score=cP,right=tostring(cP),
colour=bU(G.TEAMS[t])}
end
else
local L=ledger()
for _,g in ipairs(J())do
local cQ=L~=nil and L:of(g)or 0
rows[#rows+1]={name=aC(g),score=cQ,right=tostring(cQ),colour=bU(G.colour_of(g)),
dim=not G.alive(g)}
end
end
table.sort(rows,function(a,b)return a.score>b.score end)
OF.util.board(djui_hud_get_screen_width()*0.80,djui_hud_get_screen_height()*0.26,
OF.lang.fill("First to @",tostring(r.target)),rows,{width=230,column=180})
end
function mode.controls_lines()
return{OF.lang.t("Stick up, X or Y - jump (twice in the air); up + B - one more; into a wall - cling"),
OF.lang.t("A + Stick - jabs, kicks, air attacks"),
OF.lang.t("B + Stick - heavy strikes"),
OF.lang.t("R - fire the gun in hand; Z - throw it")}
end
function mode.pauseControls()
return OF.pause.walking({move=OF.lang.t("Run - up jumps (twice, then up + B), into a wall clings"),
jump=OF.lang.t("Jabs, kicks and air attacks with the stick"),
attack=OF.lang.t("Heavy strikes with the stick"),
crouch=OF.lang.t("Throw your gun")},
{{"shoot",OF.lang.t("Fire the gun in hand")},
{"camera",OF.lang.t("Aim, all the way round")}})
end
function mode.hud()
local f,r=G.field(),G.round()
if f==nil or r==nil then return end
if not G.here_ok(f)then
OF.gamemodes.away_banner("The stage is somewhere else")
return
end
bD()
local Hh=OF.hud
if Hh==nil then return end
ce()
ba()
bW(r)
bV()
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
local F=N()
local cf=Hh.state~=nil and Hh.state.banner~=nil and Hh.state.banner.kind=="round"
if r.phase==0 and F<r.start+K.READY and F>=r.start+15 and not cf then
local left=(r.start+K.READY-F)/30
if OF.util.asks(Hh,"countdown")then Hh.countdown(math.ceil(left),left-math.floor(left))end
elseif r.phase==0 and F>=r.start+K.READY and F<r.start+K.READY+24 then
if OF.util.asks(Hh,"go")then Hh.go(F-r.start-K.READY)end
end
if not OF.util.asks(Hh,"state_line")then return end
local role=OF.gamemodes.role(0)
if r.phase==1 then
Hh.state_line("nbover",OF.lang.t("Round over - the next stage is coming"),{prio=50,tone="good"})
elseif role~=K.ROLE_IN then
Hh.state_line("nbout",OF.lang.t(S.outCause=="void"and"Off the stage - watching the round"
or"Knocked out - watching the round"),{prio=40,tone="cold"})
elseif F<r.start+K.READY then
Hh.state_line("nbready",OF.lang.t("Get ready"),{prio=50,tone="warn"})
elseif S.gun~=nil and S.ammo<=0 then
Hh.state_line("nbempty",OF.lang.t("Empty - B or Z throws it"),{prio=55,tone="warn"})
elseif F>=r.start+K.READY+K.ROUND_TIME-300 then
Hh.state_line("nbtime",OF.lang.fill("@ s left in this round",
tostring(math.max(0,math.ceil((r.start+K.READY+K.ROUND_TIME-F)/30)))),{prio=45,tone="warn"})
elseif S.gun==nil and#G.crates()>0 then
Hh.state_line("nbcrate",OF.lang.t("A crate - walk into it for a gun"),{prio=35,tone="good"})
end
end
function mode.out_cause()return S.outCause end
function mode.terms()
local target=K.TARGETS[OF.gamemodes.option_showing(K.KEY,"target")or"three"]or 3
return OF.lang.fill("first to @ round wins",tostring(target))
end
function mode.standing(aO)
if OF.gamemodes.role(aO)==K.ROLE_OUT then return"OUT"end
if not OF.util.can_play(aO)then return"AWAY"end
return nil
end
function mode.cleanup()
al()
if OF.util.asks(OF.noodle,"rest")then OF.noodle.rest()end
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
local eS=OF.ragdoll
if m~=nil and eS~=nil and eS.ACTION~=nil and OF.act.of(m)==eS.ACTION then
if OF.util.asks(eS,"finish")then eS.finish()end
set_mario_action(m,ACT_IDLE,0)
end
aK()
if OF.util.is_host()then
OF.util.publish(K.AT_KEY,nil)
OF.util.publish(K.RND_KEY,nil)
OF.util.publish(K.TEAM_KEY,nil)
OF.util.publish(K.WINS_KEY,nil)
OF.util.publish(K.TW_KEY,nil)
OF.util.publish(K.CRATE_KEY,nil)
OF.util.publish(K.GOT_KEY,nil)
H.crates,H.got,H.takes,H.between={},{},{},nil
if H.ledger~=nil then H.ledger:reset()end
if H.teamLedger~=nil then H.teamLedger:reset()end
end
S.placedFor,S.placedRole,S.roundSeen,S.phaseSeen,S.limp,S.gun,S.bannerRound=nil,nil,nil,nil,false,nil,nil
av,aE,aP,a2,aw,aV=nil,nil,nil,nil,nil,nil
return true
end
mode.contract={
syncKeys={"ofM_NbAt","ofM_NbCrate","ofM_NbGot","ofM_NbRnd","ofM_NbTeam","ofM_NbTw",
"ofM_NbWins"},
death="fake",
respawn="world",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Rounds"},
controls={
{button="Stick up",text="Jump"},
{button="Right stick",text="Aim"},
{button="R",text="Shoot"},
{button="A",text="Attack"},
{button="Z",text="Throw the gun"},
},
rules="Wobbly stick figures on floating platforms. Knock the others out of health or off the stage; the last one standing takes the round.",
}
function mode.end_stat(key,i)
if key=="Rounds"then return OF.util.score(i)end
return nil
end
OF.gamemodes.register(mode)
