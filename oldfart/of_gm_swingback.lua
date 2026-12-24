OF=OF or{}
OF.swingback=OF.swingback or{}
local G=OF.swingback
local K={
KEY="swingback",
ROLE_IN="in",ROLE_OUT="out",
AT_KEY="ofM_SgAt",SEAT_KEY="ofM_SgSeat",SET_KEY="ofM_SgSet",PTS_KEY="ofM_SgPts",
BALL_KEY="ofSgBall",SWING_ROW="ofSgSwing",HIT_ROW="ofSgHit",LIVES_ROW="ofSgLives",
STREAM_ID=11,
MAX_COURTS=4,PER_COURT=4,
W=2400,H=1200,DEEP=400,LIFT=1500,GRID_X=3600,GRID_Y=2800,
BENCH_DROP=1000,
LENS_BACK=2650,LENS_UP=170,
SERVE_Y=400,
R=48,TOP=380,BUNT_SPEED=14,
SERVE={normal=30,gentle=24,fierce=40},
GAIN={normal={1.10,3},gentle={1.06,2},steep={1.16,4}},
SMASH={1.5,1.35,1.22,1.12},
AIM_UP=455,SMASH_DOWN=398,BUNT_LEAN=137,
HAND_AHEAD=60,HAND_UP=70,REACH=150,
BODY_LOW=25,BODY_HIGH=145,BODY_R=38,
KICK_FRAMES=6,KICK_MOST=16,
SWING_LIVE=8,LAG_MIN=8,LAG_MAX=26,LAG_PER=14,AIM_LEAD=6,
CLASH=4,REWIND=15,AHEAD=6,ACK=24,CONFIRM=8,POP=36,
SERVE_WAIT=150,SET_READY=75,BETWEEN=150,RESEND=6,MIN_AHEAD=4,
HAND_SLACK=520,
HOT=100,HOTTER=200,HOTTEST=300,
DAMAGE_2=150,DAMAGE_3=300,
SETS={four=4,three=3,six=6},
TIE_SETS=2,
TRAIL=6,TRAIL_FROM=150,
LAYOUTS="BSP",
}
G.K=K
local ab,P,ae,aM,ak=0,1,2,3,4
G.KINDS={HOVER=ab,FLY=P,LAG=ae,POP=aM,DONE=ak}
local J,a5=-1,-2
local eb=2*math.pi
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(K.BALL_KEY,K.STREAM_ID,{rows=";",fields=" "})
end
local S={
frame=0,placedFor=nil,lives=1,outCause=nil,wasRole=nil,
swingAt=nil,swingBunt=false,lastAction=0,rawY=0,holdAt=nil,
claim=nil,
hitSent={},
popSeen={},
soundSerial={},kindSeen={},heardText=nil,lightOn=false,built=nil,
tintNow={},lastBounce={},trail={},
}
G.S=S
local H={
seg={},sent=0,must=false,era=0,rows={},hitRows={},pend={},
lastClaim={},order={},wasIn={},ledger=nil,setAt=0,between=nil,
}
G.H=H
for c=1,K.MAX_COURTS do
H.seg[c]={serial=0,kind=ak,owner=J,x=0,y=0,ang=0,spd=0,
t0=0,t1=0,power=0,pend=J,run=0}
end
local aE={}
for c=1,K.MAX_COURTS do
aE[c]={serial=-1,kind=ak,owner=J,x=0,y=0,ang=0,spd=0,
t0=0,t1=0,power=0,pend=J,run=0}
end
G.heard=aE
local function ledger()
if H.ledger==nil and OF.util.asks(OF.mgkit,"ledger")then H.ledger=OF.mgkit.ledger(K.PTS_KEY,2)end
return H.ledger
end
local function R()
local ec=gNetworkPlayers[0]
return ec~=nil and ec.globalIndex or 0
end
local function aK(g)
if g==nil or g<0 then return nil end
local li=network_local_index_from_global~=nil and network_local_index_from_global(g)or nil
if li==nil or li<0 then return nil end
local ed=gNetworkPlayers[li]
if ed==nil or not ed.connected then return nil end
return li
end
function G.now()
local t=OF.util.asks(OF.gamemodes,"hazard_time")and OF.gamemodes.hazard_time()or OF.gamemodes.since_start()
return(t or 0)*30
end
local function aF()return math.floor(G.now())end
local ay,aL=nil,nil
function G.field()
local text=gGlobalSyncTable[K.AT_KEY]
if type(text)~="string"or text==""then return nil end
if text~=ay then
ay=text
local place,level,area,x,y,z=string.match(text,"^(%S+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$")
aL=place~=nil and{place=place,level=tonumber(level),area=tonumber(area),
x=tonumber(x),y=tonumber(y),z=tonumber(z)}or nil
end
return aL
end
function G.here_ok(f,bG)
local dD=gNetworkPlayers[bG or 0]
return f~=nil and dD~=nil and dD.currLevelNum==f.level and dD.currAreaIndex==f.area
end
local am,a6=nil,nil
function G.set()
local text=gGlobalSyncTable[K.SET_KEY]
if type(text)~="string"or text==""then return nil end
if text~=am then
am=text
local dr,dE,phase,ee,cK,ef,start=string.match(text,
"^(%d+) (%d+) (%d) (%d) (%d) (%a+) (%-?%d+)$")
a6=dr~=nil and{n=tonumber(dr),sets=tonumber(dE),phase=tonumber(phase),
tie=tonumber(ee),courts=tonumber(cK),layouts=ef,start=tonumber(start)}or nil
end
return a6
end
function G.court_of(g)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 or g==nil or g<0 or g>15 then return nil end
return tonumber(s:sub(g+1,g+1))
end
local aN={}
function G.members(c)
local out=aN[c]or{}
aN[c]=out
for i=#out,1,-1 do out[i]=nil end
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 then return out end
for g=0,15 do
if tonumber(s:sub(g+1,g+1))==c then out[#out+1]=g end
end
return out
end
function G.seat_slot(g)
local c=G.court_of(g)
if c==nil then return nil,nil end
for i,other in ipairs(G.members(c))do
if other==g then return c,i end
end
return c,nil
end
function G.colour_of(g)
local _,dF=G.seat_slot(g)
local co=OF.neonkit.SEATS
return co[((dF or 1)-1)%#co+1]
end
function G.alive(g)
local dG=aK(g)
if dG==nil then return false end
if OF.gamemodes.role(dG)~=K.ROLE_IN then return false end
return OF.util.can_play(dG)~=false
end
function G.court_at(f,c,cL)
local n=math.max(1,cL or 1)
local col=(c-1)%2
local row=math.floor((c-1)/2)
local dH=n>=2 and 2 or 1
local x=f.x+(dH==2 and(col==0 and-K.GRID_X/2 or K.GRID_X/2)or 0)
return x,f.y+K.LIFT+row*K.GRID_Y,f.z
end
G.INNER={
B={},
S={{-300,300,520,600}},
P={{-800,-620,0,420},{620,800,0,420}},
}
function G.layout_of(c)
local eg=G.set()
local letters=eg~=nil and eg.layouts or"B"
local l=letters:sub(c,c)
if G.INNER[l]==nil then l="B"end
return l
end
function G.rects(l)
return G.INNER[l]or{}
end
local function av(r,x,y,dx,dy,best)
local d9=K.R
local t,cx,cy=nil,0,0
if dx>0 then
local cM=(r[1]-d9-x)/dx
local eh=y+dy*cM
if cM>=0 and cM<best and eh>=r[3]and eh<=r[4]then t,cx,cy,best=cM,-1,0,cM end
elseif dx<0 then
local cN=(r[2]+d9-x)/dx
local ei=y+dy*cN
if cN>=0 and cN<best and ei>=r[3]and ei<=r[4]then t,cx,cy,best=cN,1,0,cN end
end
if dy>0 then
local cO=(r[3]-d9-y)/dy
local xx=x+dx*cO
if cO>=0 and cO<best and xx>=r[1]and xx<=r[2]then t,cx,cy,best=cO,0,-1,cO end
elseif dy<0 then
local cP=(r[4]+d9-y)/dy
local ej=x+dx*cP
if cP>=0 and cP<best and ej>=r[1]and ej<=r[2]then t,cx,cy,best=cP,0,1,cP end
end
local a=dx*dx+dy*dy
if a>0 then
for k=1,4 do
local ek=(k==1 or k==3)and r[1]or r[2]
local el=(k<=2)and r[3]or r[4]
local ox,oy=x-ek,y-el
local b=ox*dx+oy*dy
if b<0 then
local c=ox*ox+oy*oy-d9*d9
local cQ=b*b-a*c
if cQ>=0 then
local tt=(-b-math.sqrt(cQ))/a
if tt>=0 and tt<best then
local hx,c9=ox+dx*tt,oy+dy*tt
if(hx<=0)==(ek==r[1])and(c9<=0)==(el==r[3])then
local l=math.sqrt(hx*hx+c9*c9)
if l>0 then t,cx,cy,best=tt,hx/l,c9/l,tt end
end
end
end
end
end
end
return t,cx,cy
end
G.round_box_hit=av
local a7=K.W/2-K.R
local bX,bY=K.R,K.H-K.R
local eo=0.01
function G.step(st,cp,dI)
local left=dI
local bz=false
st.bends=0
for _=1,8 do
if left<=eo then break end
local best,nx,ny=left,0,0
local x,y,dx,dy=st.x,st.y,st.dx,st.dy
if dx>0 then
local t=(a7-x)/dx
if t<best then best,nx,ny=math.max(t,0),1,0 end
elseif dx<0 then
local t=(-a7-x)/dx
if t<best then best,nx,ny=math.max(t,0),1,0 end
end
if dy>0 then
local t=(bY-y)/dy
if t<best then best,nx,ny=math.max(t,0),0,1 end
elseif dy<0 then
local t=(bX-y)/dy
if t<best then best,nx,ny=math.max(t,0),0,1 end
end
for i=1,#cp do
local t,e9,fa=av(cp[i],x,y,dx,dy,best)
if t~=nil then best,nx,ny=t,e9,fa end
end
st.x,st.y=x+dx*best,y+dy*best
left=left-best
if nx==0 and ny==0 then break end
local dt=dx*nx+dy*ny
st.dx,st.dy=dx-2*dt*nx,dy-2*dt*ny
bz=true
if st.bends<3 then
st.bends=st.bends+1
st.bx[st.bends],st.by[st.bends]=st.x,st.y
end
end
return bz
end
local aZ=32
local az={}
for c=1,K.MAX_COURTS do
local ep={serial=-1,t0=0,f=0,x=0,y=0,dx=1,dy=0,touched=false,
bends=0,bx={},by={},ring={}}
for k=0,aZ-1 do ep.ring[k]={x0=0,y0=0,x1=0,y1=0,n=0,bx={},by={},f=-1}end
az[c]=ep
end
G.sims=az
function G.dir_of(eq)
local a=(eq or 0)/4096*eb
return math.cos(a),math.sin(a)
end
local function bZ(bH,bA)
bH.serial,bH.t0,bH.f=bA.serial,bA.t0,bA.t0
bH.x,bH.y=bA.x,bA.y
bH.dx,bH.dy=G.dir_of(bA.ang)
bH.touched=false
for k=0,aZ-1 do bH.ring[k].f=-1 end
end
function G.sim_to(c,aw,F)
local sm=az[c]
if aw.kind~=P then return aw.x,aw.y,nil end
if F<=aw.t0 then return aw.x,aw.y,nil end
if sm.serial==aw.serial and sm.t0==aw.t0 and F<sm.f and F>sm.f-aZ then
local e=sm.ring[F%aZ]
if e.f==F then return e.x1,e.y1,sm end
end
if sm.serial~=aw.serial or sm.t0~=aw.t0 or F<sm.f then bZ(sm,aw)end
local da=G.rects(G.layout_of(c))
local er=aw.spd
local guard=0
while sm.f<F and guard<18000 do
guard=guard+1
local e=sm.ring[(sm.f+1)%aZ]
e.x0,e.y0=sm.x,sm.y
if G.step(sm,da,er)then sm.touched=true end
sm.f=sm.f+1
e.f,e.x1,e.y1,e.n=sm.f,sm.x,sm.y,sm.bends
for k=1,sm.bends do e.bx[k],e.by[k]=sm.bx[k],sm.by[k]end
end
return sm.x,sm.y,sm
end
function G.path(c,F)
local e=az[c].ring[F%aZ]
if e==nil or e.f~=F then return nil end
return e
end
function G.owner_now(c,a8)
if a8.kind~=P then return a8.owner end
if a8.owner==J and a8.pend~=J then
local es=az[c]
if es.serial==a8.serial and es.touched then return a8.pend end
end
return a8.owner
end
local function T(px,py,dJ,dK,fc,by)
local vx,vy=fc-dJ,by-dK
local l2=vx*vx+vy*vy
local t=0
if l2>0 then t=math.max(0,math.min(1,((px-dJ)*vx+(py-dK)*vy)/l2))end
local et,eu=dJ+vx*t,dK+vy*t
return math.sqrt((px-et)^2+(py-eu)^2),et,eu
end
local function bB(cz,cA,cB,by,cC,cD,dx,dy)
local function cross(ev,ew,fd,py,fe,ff)return(fd-ev)*(ff-ew)-(py-ew)*(fe-ev)end
local ex,ey=cross(cC,cD,dx,dy,cz,cA),cross(cC,cD,dx,dy,cB,by)
local ez,eA=cross(cz,cA,cB,by,cC,cD),cross(cz,cA,cB,by,dx,dy)
if((ex>0 and ey<0)or(ex<0 and ey>0))and((ez>0 and eA<0)or(ez<0 and eA>0))then
return 0
end
return math.min(T(cz,cA,cC,cD,dx,dy),T(cB,by,cC,cD,dx,dy),
T(cC,cD,cz,cA,cB,by),(T(dx,dy,cz,cA,cB,by)))
end
G.seg_seg,G.point_seg=bB,T
function G.path_near(e,fg,py)
local best,eB,by=math.huge,e.x1,e.y1
local eC,eD=e.x0,e.y0
for k=1,e.n+1 do
local qx,qy=e.x1,e.y1
if k<=e.n then qx,qy=e.bx[k],e.by[k]end
local d,fh,fi=T(fg,py,eC,eD,qx,qy)
if d<best then best,eB,by=d,fh,fi end
eC,eD=qx,qy
end
return best,eB,by
end
function G.path_body(e,eE,lo,hi)
local best=math.huge
local eF,eG=e.x0,e.y0
for k=1,e.n+1 do
local dL,dM=e.x1,e.y1
if k<=e.n then dL,dM=e.bx[k],e.by[k]end
local d=bB(eF,eG,dL,dM,eE,lo,eE,hi)
if d<best then best=d end
eF,eG=dL,dM
end
return best
end
local function cE()
return K.GAIN[OF.gamemodes.option_now("gain")or"normal"]or K.GAIN.normal
end
function G.serve_speed()
return K.SERVE[OF.gamemodes.option_now("speed")or"normal"]or K.SERVE.normal
end
function G.lives_dealt()
return OF.gamemodes.option_now("lives")=="three"and 3 or 1
end
function G.lag_for(power,cR)
if cR then return K.LAG_MIN end
return math.max(K.LAG_MIN,math.min(K.LAG_MAX,K.LAG_MIN+math.floor((power or 0)/K.LAG_PER)))
end
function G.damage(power)
if G.lives_dealt()<=1 then return 1 end
if(power or 0)>=K.DAMAGE_3 then return 3 end
if(power or 0)>=K.DAMAGE_2 then return 2 end
return 1
end
function G.flight(cq,cS,face,dN,b_,bC)
face=(face or 1)<0 and-1 or 1
local power=cq.power
if dN then
local eH=(1024-face*K.BUNT_LEAN)%4096
return eH,K.BUNT_SPEED,power,0,cq.owner,J
end
local g=cE()
local run=0
local cr
if cS==4 then
run=(b_==cq.owner and(bC or 0)>0)and bC+1 or 1
local k=K.SMASH[math.min(run,#K.SMASH)]
power=math.min(K.TOP,math.max(power*k,power*g[1]+g[2]))
cr=-K.SMASH_DOWN
else
power=math.min(K.TOP,power*g[1]+g[2])
cr=cS==1 and K.AIM_UP or(cS==3 and-K.AIM_UP or 0)
end
local eI=face>0 and cr%4096 or(2048-cr)%4096
power=math.floor(power+0.5)
return eI,power,power,run,J,cq.owner
end
local a9=12
local function ba(s)
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
s.serial,s.kind,s.owner,s.x,s.y,s.ang,s.spd,s.t0,s.t1,s.power,s.pend,s.run)
end
G.seg_text=ba
local ad={}
function G.pack(cT)
for i=#ad,1,-1 do ad[i]=nil end
for c=1,cT do ad[#ad+1]=ba(H.seg[c])end
return table.concat(ad,";")
end
local function bb()
local eJ=G.set()
local cU=eJ~=nil and eJ.courts or 1
OF.gamemodes.stream_send(K.BALL_KEY,G.pack(cU))
H.sent,H.must=0,false
end
local cV="(%-?%d+)"
local cF="^"..string.rep(cV.." ",a9-1)..cV.."$"
local dO={"serial","kind","owner","x","y","ang","spd","t0","t1","power","pend","run"}
function G.hear(text)
S.heardText=text
local c=0
for row in string.gmatch(text,"[^;]+")do
c=c+1
if c>K.MAX_COURTS then break end
local v={string.match(row,cF)}
if#v==a9 then
local h=aE[c]
for i=1,a9 do h[dO[i]]=tonumber(v[i])end
end
end
end
function G.seg(c)
if OF.util.is_host()then return H.seg[c]end
return aE[c]
end
local al=OF.PARTY_ARENAS or{"bowser1","bowser2","bowser3","the_plate"}
G.PLACE_ORDER=al
local mode={
key="swingback",
resultsBy="score",
name="Swingback",
blurb="one ball, every hit faster - the ball takes whoever it touches",
how="One ball in a small court, seen from the side.\n"
.."Hit it with B: it is yours and faster, and it takes anybody else.\n"
.."The stick when the freeze ends aims it: up, straight or down.\n"
.."Stick down in the air smashes. Hold Z as you hit to bunt it up.\n"
.."Last one on a court wins the set. Most points after the sets wins.",
aims={
[K.ROLE_IN]="Hit the ball back faster - never let it touch you.",
},
minPlayers=2,
maps=al,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
hearsAll=true,
noNametags=true,
defaultLimit=600,
teams=false,
lensRole=K.ROLE_OUT,
music=SEQ_LEVEL_BOSS_KOOPA_FINAL,
studio={tint={150,160,230}},
options={
{key="lives",name="Lives",
help="how many touches of the ball put you out of a set",
choices={
{key="one",name="one life",help="one touch and you are out of the set"},
{key="three",name="three lives",help="a fast ball takes two, a blur takes all three"},
}},
{key="sets",name="Sets",
help="how many sets before the points are counted",
choices={
{key="four",name="four sets",help="the courts are dealt again after every set"},
{key="three",name="three sets",help="a quicker evening"},
{key="six",name="six sets",help="a long one - the leaders meet more often"},
}},
{key="speed",name="Serve speed",
help="how fast the ball starts every rally",
choices={
{key="normal",name="normal",help="a little slower than Mario at a run"},
{key="gentle",name="gentle",help="a slow start, for a first evening"},
{key="fierce",name="fierce",help="faster than a run from the first hit"},
}},
{key="gain",name="Speed-up per hit",
help="how much faster every hit makes the ball",
choices={
{key="normal",name="normal",help="a tenth faster and a little more each hit"},
{key="gentle",name="gentle",help="long rallies stay readable"},
{key="steep",name="steep",help="a blur in a dozen hits"},
}},
{key="layout",name="Courts",
help="what stands inside a court",
choices={
{key="mixed",name="mixed",help="a different court every set"},
{key="box",name="empty box",help="four walls and the ball"},
{key="shelf",name="shelf",help="a floating shelf in the middle"},
{key="pillars",name="pillars",help="two low posts to bank shots off"},
}},
},
presets={
{key="classic",name="Classic",help="the usual session",sets={}},
{key="beginner",name="Beginner",help="a gentle ball, three lives",
sets={speed="gentle",gain="gentle",lives="three"}},
{key="pro",name="Pro",help="a fierce serve and a steep climb",
sets={speed="fierce",gain="steep"}},
},
}
G.mode=mode
mode.seat={
take=function(bI)
local g=OF.gamemodes.global_of(bI)
if g==nil then return nil end
H.rows[g],H.hitRows[g],H.wasIn[g]=nil,nil,nil
local L=OF.util.is_host()and ledger()or nil
local had=L~=nil and L.host[g]or nil
if had~=nil and had>0 then
L:set(g,0)
return had
end
return nil
end,
give=function(bJ,kept,dP)
if dP~="back"or type(kept)~="number"or kept<=0 then return end
local g=OF.gamemodes.global_of(bJ)
local L=OF.util.is_host()and ledger()or nil
if g~=nil and L~=nil then L:set(g,kept)end
end,
}
function mode.subround()
local dQ=G.set()
return dQ~=nil and(dQ.n*10+dQ.tie)or 0
end
function G.deal(eK,points)
local list={}
for _,g in ipairs(eK)do list[#list+1]=g end
list=OF.gamemodes.turned(list)or list
local cb={}
for i,g in ipairs(list)do cb[g]=i end
table.sort(list,function(a,b)
local pa,pb=points~=nil and points(a)or 0,points~=nil and points(b)or 0
if pa~=pb then return pa>pb end
return cb[a]<cb[b]
end)
local n=#list
local aO=math.max(1,math.min(K.MAX_COURTS,math.ceil(n/K.PER_COURT)))
local bK={}
for g=0,15 do bK[g+1]="-"end
local base,db=math.floor(n/aO),n%aO
local at=1
for c=1,aO do
local size=base+(c<=db and 1 or 0)
for _=1,size do
local g=list[at]
if g~=nil and g>=0 and g<=15 then bK[g+1]=tostring(c)end
at=at+1
end
end
return table.concat(bK),aO
end
function G.layouts(cW,eM)
local pick=OF.gamemodes.option_now("layout")or"mixed"
local fixed=({box="B",shelf="S",pillars="P"})[pick]
local out={}
for c=1,cW do
if fixed~=nil then
out[c]=fixed
else
local k=((eM or 1)+c*2)%#K.LAYOUTS+1
out[c]=K.LAYOUTS:sub(k,k)
end
end
return table.concat(out)
end
local function aa()
local out={}
for _,role in ipairs({K.ROLE_IN,K.ROLE_OUT})do
for _,entry in ipairs(OF.gamemodes.with_role(role))do
local dR=entry.np or gNetworkPlayers[entry.localIndex]
if dR~=nil and dR.connected and OF.util.can_play(entry.localIndex)~=false then
out[#out+1]=dR.globalIndex
end
end
end
table.sort(out)
return out
end
local function aP(c,F,b0)
local s=H.seg[c]
s.serial=s.serial+1
s.kind,s.owner,s.pend,s.run=ab,J,J,0
s.x,s.y,s.ang,s.spd=0,K.SERVE_Y,0,0
s.t0,s.t1=F,F+K.SERVE_WAIT
s.power=b0 or G.serve_speed()
H.must=true
end
local function a0(c,F)
local s=H.seg[c]
s.serial=s.serial+1
s.kind,s.t0,s.t1=ak,F,F
H.must=true
end
function G.start_set(n,dS,eN,du)
local L=ledger()
local dc,bd=G.deal(du,L~=nil and function(g)return L:of(g)end or nil)
OF.util.publish(K.SEAT_KEY,dc)
local F=aF()
OF.util.publish(K.SET_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %s %.0f",n,dS,0,eN,bd,
G.layouts(bd,n),F))
am=nil
H.setAt=F
H.between=nil
H.order={}
H.pend={}
H.lastClaim={}
H.rows,H.hitRows={},{}
for c=1,K.MAX_COURTS do
H.order[c]={}
if c<=bd then
aP(c,F+K.SET_READY)
H.seg[c].t0=F+K.SET_READY
H.seg[c].t1=F+K.SET_READY+K.SERVE_WAIT
else
a0(c,F)
end
end
local cs={}
for _,g in ipairs(du)do cs[g]=true end
for _,entry in ipairs(OF.util.connected_players())do
local np=gNetworkPlayers[entry.localIndex]
if np~=nil then
local role=(cs[np.globalIndex]and G.court_of(np.globalIndex)~=nil)and K.ROLE_IN or K.ROLE_OUT
local was=OF.gamemodes.role(entry.localIndex)
if was==K.ROLE_IN or was==K.ROLE_OUT then
OF.gamemodes.set_role(entry.localIndex,role)
end
H.wasIn[np.globalIndex]=role==K.ROLE_IN
end
end
bb()
end
function mode.setup(players,ea)
local cX={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_IN)
if entry.np~=nil then cX[#cX+1]=entry.np.globalIndex end
end
local dd,b1=G.deal(cX,nil)
OF.util.publish(K.SEAT_KEY,dd)
local dT=K.SETS[OF.gamemodes.option_now("sets")or"four"]or 4
OF.util.publish(K.SET_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %s %.0f",1,dT,0,0,b1,G.layouts(b1,1),0))
local L=ledger()
if L~=nil then L:reset()L:publish()end
return true
end
function mode.pin()
local key=OF.util.asks(OF.mgkit,"place_here")and OF.mgkit.place_here(al)or nil
local at=key~=nil and OF.util.asks(OF.mgkit,"arena_measure")and OF.mgkit.arena_measure()or nil
local dU=gNetworkPlayers[0]
if key==nil or at==nil or dU==nil then
G.noRoom=true
return
end
G.noRoom=false
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f %.0f",key,dU.currLevelNum,
dU.currAreaIndex,at.x,at.y,at.z))
end
mode.leadPin={
keys={K.AT_KEY},
facts=function()return{noroom=G.noRoom and 1 or nil}end,
take=function(f)G.noRoom=f.noroom~=nil end,
}
local function aQ()
OF.util.publish_row(0,K.SWING_ROW,"0 0 0 0 0 0 0")
OF.util.publish_row(0,K.HIT_ROW,"0 0")
end
function mode.on_start()
S.placedFor,S.claim,S.swingAt,S.holdAt,S.place=nil,nil,nil,nil,nil
S.hitSent,S.popSeen,S.soundSerial,S.kindSeen,S.tintNow,S.trail={},{},{},{},{},{}
S.heardText,S.outCause,S.wasRole,S.livesFor=nil,nil,nil,nil
S.lives=G.lives_dealt()
aQ()
OF.util.publish_row(0,K.LIVES_ROW,S.lives)
OF.util.publish_row(0,"ofScore",0)
for c=1,K.MAX_COURTS do aE[c].serial,aE[c].kind=-1,ak end
if OF.util.is_host()then
H.era=(H.era+1000)%900000
for c=1,K.MAX_COURTS do H.seg[c].serial=H.era end
H.wasIn={}
local eO=G.set()
G.start_set(1,eO~=nil and eO.sets or 4,0,aa())
end
end
function mode.late_join(bL)
OF.gamemodes.set_role(bL,K.ROLE_OUT)
return K.ROLE_OUT
end
function mode.may_bank(bM)
local row=gPlayerSyncTable[bM]
local left=row~=nil and tonumber(row[K.LIVES_ROW])or nil
if left~=nil and left<G.lives_dealt()then return false end
return true
end
function G.spot(f,g)
local eP=G.set()
local c,cY=G.seat_slot(g)
if eP==nil or c==nil or cY==nil then return nil end
local n=#G.members(c)
local fj,fk,fl=G.court_at(f,c,eP.courts)
local b2=n<=1 and 0 or(n==2 and 1800 or 2000)
local x=n<=1 and 0 or(-b2/2+(cY-1)*b2/(n-1))
return fj+x,fk+5,fl,x<=0 and 0x4000 or 0xC000
end
function G.bench(f)
local eQ=G.set()
local c=G.court_of(R())or 1
local fm,fo,fp=G.court_at(f,c,eQ~=nil and eQ.courts or 1)
return fm,fo-K.BENCH_DROP+5,fp
end
local function cc(x,y,z,yaw)
local m=gMarioStates[0]
if m~=nil then
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
end
if OF.util.asks(OF.net,"snap_to")then OF.net.snap_to(x,y,z,yaw)end
end
local function ap()
if OF.gamemodes.role(0)~=K.ROLE_IN then return nil end
return G.court_of(R())
end
function G.view_court()
local c=G.court_of(R())
if c~=nil then return c end
local eR=G.set()
return eR~=nil and math.min(eR.courts,1)or 1
end
local aR,aG=nil,nil
local function de(m)
if aR==nil then
aR,aG={},{}
for _,dv in ipairs({ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,ACT_DIVE,ACT_SLIDE_KICK})do
if dv~=nil then aR[dv]=true end
end
if ACT_PUNCHING~=nil then aG[ACT_PUNCHING]=true end
if ACT_MOVE_PUNCHING~=nil then aG[ACT_MOVE_PUNCHING]=true end
end
local ct=m.action
local cG=aR[ct]==true and ct~=S.lastAction
local again=aG[ct]==true and m.controller~=nil
and OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON)
S.lastAction=ct
return cG or again
end
local function bf(m)
local s=math.sin((m.faceAngle.y or 0)/32768*math.pi)
return s<0 and-1 or 1
end
local function cH(m,fq,fs)
return m.pos.x-fq+bf(m)*K.HAND_AHEAD,m.pos.y-fs+K.HAND_UP
end
local function ax(cd)
OF.util.publish_row(0,K.SWING_ROW,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f",
cd.serial,cd.frame,cd.x,cd.y,cd.bunt and 1 or 0,cd.aim or 0,cd.face or 1))
end
local function cI(m)
local y=S.rawY or 0
local eS=m.action~=nil and OF.util.has_flag(m.action,ACT_FLAG_AIR)
if y<-24 then return eS and 4 or 3 end
if y>24 then return 1 end
return 2
end
local function ce(m)
local x=m.controller~=nil and tonumber(m.controller.stickX)or 0
if x>16 then return 1 elseif x<-16 then return-1 end
return bf(m)
end
local N={serial=0,kind=ae,owner=0,x=0,y=0,ang=0,spd=0,t0=0,t1=0,
power=0,pend=J,run=0}
local O={serial=0,kind=P,owner=0,x=0,y=0,ang=0,spd=0,t0=0,t1=0,
power=0,pend=J,run=0}
local function bs(c,F)
local cf=S.claim
if cf==nil or cf.court~=c then return nil end
local h=G.seg(c)
if h.serial==cf.serial+1 and h.kind==ae and h.owner==R()then
cf.t1=h.t1
N.t1=h.t1
if S.holdAt~=nil then S.holdAt.untilF=h.t1 end
return nil
end
if h.serial>cf.serial then
S.claim=nil
return nil
end
if F>cf.t1+K.ACK then
S.claim=nil
return nil
end
if OF.util.is_host()then return nil end
if(cf.aim or 0)==0 then return N end
return O
end
local bg={}
function G.seg_now(c,F)
local p=bs(c,F)
local dw=p or G.seg(c)
bg[c]=dw
return dw
end
function G.seg_drawn(c)return bg[c]or G.seg(c)end
local function df(c,aA,F,ft,fu,fv,by,dV,m)
local cu=G.lag_for(aA.power,aA.kind==P and aA.owner==J and aA.pend~=J)
local eT={court=c,serial=aA.serial,frame=F,x=math.floor(ft+0.5),y=math.floor(fu+0.5),
bunt=dV,aim=0,face=bf(m),lag=cu,prevOwner=G.owner_now(c,aA),
prevRun=aA.run or 0,power=aA.power,t1=F+cu}
S.claim=eT
N.serial,N.owner=aA.serial+1,R()
N.x,N.y=math.floor(fv+0.5),math.floor(by+0.5)
N.t0,N.t1,N.power,N.run=F,F+cu,aA.power,aA.run or 0
S.holdAt={x=m.pos.x,y=m.pos.y,z=m.pos.z,untilF=F+cu}
ax(eT)
OF.gamemodes.round_sound(SOUND_ACTION_HIT_3)
end
local function cg(m,F)
local cl=S.claim
if cl==nil or(cl.aim or 0)~=0 then return end
if F<cl.t1-K.AIM_LEAD then return end
cl.aim,cl.face=cI(m),ce(m)
ax(cl)
local eU,eV,power,run,dW,owner=G.flight(N,cl.aim,cl.face,cl.bunt,cl.prevOwner,cl.prevRun)
O.serial,O.kind=N.serial+1,P
O.owner,O.pend,O.run=owner,dW,run
O.x,O.y,O.ang,O.spd=N.x,N.y,eU,eV
O.t0,O.t1,O.power=cl.t1,cl.frame,power
end
local function aS(c,bD,F,m,fw,eW)
if bD.kind~=P or F<=bD.t0 then return end
local owner=G.owner_now(c,bD)
if owner==J or owner==R()then return end
if owner>=0 and OF.util.local_from_global(owner)==nil then return end
if S.hitSent[c]==bD.serial then return end
local e=G.path(c,F)
if e==nil then return end
local fx=m.pos.x-fw
local fy,fz=m.pos.y-eW+K.BODY_LOW,m.pos.y-eW+K.BODY_HIGH
if G.path_body(e,fx,fy,fz)<=K.BODY_R+K.R then
S.hitSent[c]=bD.serial
OF.util.publish_row(0,K.HIT_ROW,string.format("%.0f %.0f",bD.serial,F))
end
end
G.body_check=aS
local function ch(dA)
S.lives=math.max(0,S.lives-G.damage(dA.power))
OF.util.publish_row(0,K.LIVES_ROW,S.lives)
if S.lives<=0 then
S.outCause=OF.lang.fill("The ball got you at @",tostring(dA.power))
OF.gamemodes.set_role(0,K.ROLE_OUT)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
else
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("HIT"),
OF.lang.plural(S.lives,"1 life left","@ lives left"),{quiet=true})
end
OF.gamemodes.cue("bad")
end
end
local ag,aI,aJ=250,15,40
G.PLACE_NEAR,G.PLACE_EVERY,G.PLACE_TRIES=ag,aI,aJ
local function bh(f,cZ)
if cZ then return G.spot(f,R())end
local x,y,z=G.bench(f)
return x,y,z,0
end
local function bi(f)
local ci=G.set()
if ci==nil then return end
local role=OF.gamemodes.role(0)
local key=tostring(ci.n)..":"..tostring(ci.tie)..":"..tostring(role)..":"..tostring(gGlobalSyncTable[K.SEAT_KEY])
local aT=role==K.ROLE_IN and G.court_of(R())~=nil
if S.placedFor~=key then
S.placedFor=key
S.place={key=key,at=nil,tries=0,ok=false}
if aT then
local b3=tostring(ci.n)..":"..tostring(ci.tie)
if S.livesFor~=b3 then
S.livesFor=b3
S.lives=G.lives_dealt()
OF.util.publish_row(0,K.LIVES_ROW,S.lives)
end
end
S.wasRole=role
end
local ca=S.place
if ca==nil or ca.ok then return end
ca.frames=(ca.frames or 0)+1
local stage=OF.neonkit.stage("swingback"..tostring(G.court_of(R())or 1))
if not stage:built()then return end
local x,y,z,yaw=bh(f,aT)
if x==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local c_,across=x,ag
if aT then
c_,across=G.court_at(f,G.court_of(R()),ci.courts),K.W/2
end
if ca.at~=nil and math.abs(m.pos.x-c_)<across
and math.abs(m.pos.y-y)<ag and math.abs(m.pos.z-z)<ag
and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
ca.ok=true
return
end
if aT and ca.at~=nil and aF()>=ci.start+K.SET_READY then
ca.ok=true
return
end
if ca.tries>=aJ then return end
if ca.at==nil or ca.frames-ca.at>=aI then
ca.at,ca.tries=ca.frames,ca.tries+1
cc(x,y,z,yaw)
end
end
G.place_me=bi
function mode.update()
local f=G.field()
local m=gMarioStates[0]
if f==nil or m==nil or m.pos==nil or not G.here_ok(f)then return end
local L=ledger()
if L~=nil then L:to_score()end
bi(f)
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
local dg=G.set()
local c=ap()
if dg==nil then return end
if c==nil and S.place~=nil and S.place.ok then
local fB,by,fC=G.bench(f)
if m.pos.y<by-400 then cc(fB,by,fC,0)end
end
if dg.phase~=0 then return end
if c==nil then return end
local F=aF()
local dX,dh=G.court_at(f,c,dg.courts)
if m.pos.y<dh-400 or m.pos.y>dh+K.H+400 or math.abs(m.pos.x-dX)>K.W/2+400 then
local x,y,z,yaw=G.spot(f,R())
if x~=nil then cc(x,y,z,yaw)end
end
local aj=G.seg_now(c,F)
if aj.kind==P then G.sim_to(c,aj,F)end
local h=G.seg(c)
if h.kind==aM and h.pend==R()and S.popSeen[c]~=h.serial then
S.popSeen[c]=h.serial
ch(h)
if OF.gamemodes.role(0)~=K.ROLE_IN then return end
end
cg(m,F)
if de(m)and S.claim==nil then
S.swingAt=F
S.swingBunt=m.controller~=nil and OF.util.has_flag(m.controller.buttonDown or 0,Z_TRIG)
end
local live=S.swingAt~=nil and F-S.swingAt<=K.SWING_LIVE and F>=S.swingAt
if live and S.claim==nil and F>=dg.start+K.SET_READY then
local dY,dZ=cH(m,dX,dh)
local bN,d_,by=math.huge,0,0
if aj.kind==ab and F>=aj.t0 then
bN=T(dY,dZ,aj.x,aj.y,aj.x,aj.y)
d_,by=aj.x,aj.y
elseif aj.kind==P and F>aj.t0 then
local e=G.path(c,F)
if e~=nil then bN,d_,by=G.path_near(e,dY,dZ)end
end
if bN<=K.REACH+K.R then
df(c,aj,F,dY,dZ,d_,by,S.swingBunt,m)
S.swingAt=nil
return
end
end
if S.claim==nil then aS(c,aj,F,m,dX,dh)end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
local f=G.field()
if f==nil or not G.here_ok(f)then return end
OF.neonkit.stick_to_picture(m)
S.rawY=OF.neonkit.flat_stick(m)
if ap()~=nil and m.controller~=nil then
local dB=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)
if not dB then S.airJump=true end
if dB and S.airJump and OF.util.has_flag(m.controller.buttonPressed or 0,A_BUTTON)
and m.action~=ACT_DOUBLE_JUMP and m.action~=ACT_DIVE then
S.airJump=false
set_mario_action(m,ACT_DOUBLE_JUMP,0)
end
end
end
function G.after_mario(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()==OF.gamemodes.OFF then return end
local f=G.field()
if f==nil or not G.here_ok(f)then return end
local eX=G.set()
if eX==nil then return end
local c=G.court_of(R())or 1
local _,_,fD=G.court_at(f,c,eX.courts)
local bO=S.holdAt
if bO~=nil then
if aF()>=bO.untilF then
S.holdAt=nil
else
m.pos.x,m.pos.y=bO.x,bO.y
m.vel.x,m.vel.y,m.forwardVel=0,0,0
end
end
OF.neonkit.hold_line(m,fD)
end
OF.gamemodes.hook("swingback",HOOK_MARIO_UPDATE,function(m)G.after_mario(m)end,OF.LOCAL_MARIO)
local bj=nil
function G.swap(m,c0)
if m==nil or m.playerIndex~=0 then return nil end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if ap()==nil then return nil end
if bj==nil then
bj={}
for _,a in ipairs({ACT_TRIPLE_JUMP,ACT_SPECIAL_TRIPLE_JUMP,ACT_FLYING_TRIPLE_JUMP,ACT_LONG_JUMP})do
if a~=nil then bj[a]=ACT_JUMP end
end
for _,a in ipairs({ACT_GROUND_POUND,ACT_FLYING})do
if a~=nil then bj[a]=1 end
end
end
return bj[c0]
end
OF.gamemodes.hook("swingback",HOOK_BEFORE_SET_MARIO_ACTION,function(m,c1)return G.swap(m,c1)end)
local function bk(text,out)
local n=0
for v in string.gmatch(text or"","%-?%d+")do
n=n+1
out[n]=tonumber(v)
end
return n
end
local U,aH={},{}
local function bP(g,eY,F)
local row=gPlayerSyncTable[eY]
local text=row~=nil and row[K.SWING_ROW]or nil
if type(text)~="string"then return end
local was=H.rows[g]
if was==text then return end
H.rows[g]=text
if bk(text,U)<7 then return end
local serial,frame,di,hy,d0,cv,face=U[1],U[2],U[3],U[4],
U[5]==1,U[6],U[7]
local c=G.court_of(g)
if c==nil or not G.alive(g)then return end
local s=H.seg[c]
local d1=G.set()
if d1==nil or d1.phase~=0 then return end
if s.kind==ae and s.owner==g and serial==s.serial-1 and cv>0 and H.lastClaim[c]~=nil then
local eZ=H.lastClaim[c]
eZ.aim,eZ.face=cv,face
return
end
local dj=H.lastClaim[c]
if dj~=nil and s.kind==ae and serial==dj.serial and g~=dj.g and math.abs(frame-dj.frame)<=K.CLASH
and F<s.t1 then
local x,y,power=s.x,s.y,s.power
s.serial=s.serial+1
s.kind,s.owner,s.pend,s.run=P,J,J,0
s.x,s.y,s.ang,s.spd,s.t0,s.t1,s.power=x,y,1024,K.BUNT_SPEED,F,F,power
H.lastClaim[c]=nil
H.clashAt={c=c,F=F}
H.must=true
return
end
if serial~=s.serial then return end
if s.kind~=P and s.kind~=ab then return end
if frame<F-K.REWIND or frame>F+K.AHEAD then return end
if s.kind==P and frame<=s.t0 then return end
if frame<H.setAt+K.SET_READY then return end
local f=G.field()
local m=gMarioStates[eY]
local fE,fF=G.court_at(f,c,d1.courts)
if OF.gamemodes.host_outside_room()then
if math.abs(di)>K.W/2+K.REACH or hy<-K.REACH or hy>K.H+K.REACH then return end
elseif m~=nil and m.pos~=nil then
local dx,dy=(m.pos.x-fE)-di,(m.pos.y-fF)-hy
if dx*dx+dy*dy>K.HAND_SLACK*K.HAND_SLACK then return end
end
local dl,by
local bQ=math.huge
if s.kind==ab then
bQ,dl,by=T(di,hy,s.x,s.y,s.x,s.y)
dl,by=s.x,s.y
else
G.sim_to(c,s,frame)
local e=G.path(c,frame)
if e~=nil then bQ,dl,by=G.path_near(e,di,hy)end
end
if bQ>K.REACH+K.R+40 then return end
local c2=s.kind==P and s.owner==J and s.pend~=J
local b4,bE,power=G.owner_now(c,s),s.run or 0,s.power
local e_=G.lag_for(power,c2)
s.serial=s.serial+1
s.kind,s.owner,s.pend=ae,g,J
s.x,s.y=math.floor(dl+0.5),math.floor(by+0.5)
s.ang,s.spd=0,0
s.t0=frame
s.t1=math.max(frame+e_,F+K.MIN_AHEAD)
s.power,s.run=power,bE
H.lastClaim[c]={serial=serial,frame=frame,g=g,bunt=d0,aim=cv>0 and cv or 0,
face=face,prevOwner=b4,prevRun=bE}
H.must=true
end
local function bt(c,F)
local s=H.seg[c]
local lc=H.lastClaim[c]
if s.kind~=ae or lc==nil then return end
if(lc.aim or 0)==0 and F<s.t1 then return end
if F<s.t1-K.AIM_LEAD then return end
local e0,e1,power,run,d2,owner=G.flight(s,lc.aim~=0 and lc.aim or 2,lc.face,lc.bunt,
lc.prevOwner,lc.prevRun)
local t1,from=s.t1,s.t0
s.serial=s.serial+1
s.kind,s.owner,s.pend,s.run=P,owner,d2,run
s.ang,s.spd,s.power=e0,e1,power
s.t0,s.t1=t1,from
H.lastClaim[c]=nil
H.must=true
end
local function cj(g,fG)
local row=gPlayerSyncTable[fG]
local text=row~=nil and row[K.HIT_ROW]or nil
if type(text)~="string"or H.hitRows[g]==text then return end
H.hitRows[g]=text
if bk(text,aH)<2 then return end
local c=G.court_of(g)
if c==nil then return end
local s=H.seg[c]
if aH[1]~=s.serial or s.kind~=P then return end
H.pend[#H.pend+1]={c=c,serial=aH[1],frame=aH[2],g=g}
end
local function bl(F)
for i=#H.pend,1,-1 do
local p=H.pend[i]
local s=H.seg[p.c]
if s.serial~=p.serial or s.kind~=P then
table.remove(H.pend,i)
elseif F>=p.frame+K.CONFIRM then
table.remove(H.pend,i)
local x,y=G.sim_to(p.c,s,math.max(p.frame,s.t0))
s.serial=s.serial+1
s.kind,s.pend=aM,p.g
s.x,s.y=math.floor(x+0.5),math.floor(y+0.5)
s.t0,s.t1=F,F+K.POP
H.must=true
end
end
end
local function a_()
for g,dm in pairs(H.wasIn)do
if dm and not G.alive(g)then
H.wasIn[g]=false
local c=G.court_of(g)
if c~=nil and H.order[c]~=nil then table.insert(H.order[c],g)end
end
end
end
local bn={3,2,1}
local function ao(c,F)
local s=H.seg[c]
if s.kind==ak then return true end
if s.kind==aM and F<s.t1 then return false end
local left={}
local b5=G.members(c)
for _,g in ipairs(b5)do
if G.alive(g)then left[#left+1]=g end
end
if#left>1 then return false end
if#b5<=1 and#left==1 then return false end
local L=ledger()
local place={}
if left[1]~=nil then place[1]=left[1]end
local order=H.order[c]or{}
for i=#order,1,-1 do place[#place+1]=order[i]end
if L~=nil then
for i,g in ipairs(place)do
local dC=bn[i]or 0
if dC>0 then L:add(g,dC)end
end
end
H.winners=H.winners or{}
H.winners[c]=left[1]
a0(c,F)
return true
end
local function bF(e2)
local L=ledger()
local best,top=-1,{}
for _,g in ipairs(e2)do
local p=L~=nil and L:of(g)or 0
if p>best then best,top=p,{g}elseif p==best then top[#top+1]=g end
end
return top,best
end
local function ah(g)
local e3=aK(g)
local e4=e3~=nil and gNetworkPlayers[e3]or nil
return e4~=nil and e4.name or"?"
end
local function b6(F)
local bR=G.set()
local b7=aa()
if#b7<2 then
if#b7==1 then
local name=ah(b7[1])
OF.gamemodes.finish("@ won.",name,name)
else
OF.gamemodes.abandon("Nobody left to play Swingback.")
end
return
end
if bR.n<bR.sets and bR.tie==0 then
G.start_set(bR.n+1,bR.sets,0,b7)
return
end
local top,best=bF(b7)
if#top==1 then
local name=ah(top[1])
OF.gamemodes.finish((best==1 and"@ won with 1 point."or"@ won with @ points."),name,name,tostring(best))
return
end
if bR.tie>=K.TIE_SETS then
OF.gamemodes.finish((best==1 and"A draw at 1 point."or"A draw at @ points."),nil,tostring(best))
return
end
G.start_set(bR.n,bR.sets,bR.tie+1,top)
end
function mode.host_update()
if G.noRoom and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
G.noRoom=false
OF.gamemodes.abandon("Swingback is played in a round arena.")
return
end
local f=G.field()
local bu=G.set()
if f==nil or bu==nil then return end
local F=aF()
for _,entry in ipairs(OF.util.connected_players())do
local d3=gNetworkPlayers[entry.localIndex]
if d3~=nil then
bP(d3.globalIndex,entry.localIndex,F)
cj(d3.globalIndex,entry.localIndex)
end
end
bl(F)
a_()
if bu.phase==0 then
local done=0
for c=1,bu.courts do
local s=H.seg[c]
bt(c,F)
if s.kind==ab and F>=s.t1 then
s.serial=s.serial+1
s.kind,s.owner,s.pend,s.run=P,a5,J,0
s.ang=(s.serial%2==0)and 512 or 1536
s.spd=s.power
s.t0,s.t1=F,F
H.must=true
elseif s.kind==P and s.owner==J and s.pend==J and F-s.t0>K.SERVE_WAIT then
local x,y=G.sim_to(c,s,F)
local dx=az[c].dx
s.serial=s.serial+1
s.owner=a5
s.x,s.y=math.floor(x+0.5),math.floor(y+0.5)
s.ang=dx>=0 and 3584 or 2560
s.spd=math.max(s.power,G.serve_speed())
s.t0,s.t1=F,F
H.must=true
elseif s.kind==aM and F>=s.t1 then
if not ao(c,F)then aP(c,F)end
elseif s.kind==P or s.kind==ab or s.kind==ae then
ao(c,F)
end
if H.seg[c].kind==ak then done=done+1 end
end
if done>=bu.courts then
OF.util.publish(K.SET_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %s %.0f",bu.n,bu.sets,1,bu.tie,
bu.courts,bu.layouts,bu.start))
am=nil
H.between=F+K.BETWEEN
end
elseif H.between~=nil and F>=H.between then
H.between=nil
b6(F)
return
end
H.sent=H.sent+1
if H.must or H.sent>=K.RESEND then bb()end
end
function mode.on_timeout()
local e5=aa()
local top,best=bF(e5)
if#top==1 then
local name=ah(top[1])
OF.gamemodes.finish((best==1 and"Time - @ won with 1 point."or"Time - @ won with @ points."),name,name,tostring(best))
elseif#top>1 then
OF.gamemodes.finish((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),nil,tostring(best))
else
OF.gamemodes.finish("Time - nobody scored.")
end
end
function mode.still_winnable()
return#aa()>=2
end
local bS={}
local function ck(c,aU)
local o=bS[c]
local model=OF.neonkit.orb_model(aU)
if o~=nil and o.activeFlags==0 then o=nil end
if model==nil then return nil end
if o==nil then
local bhv=OF.mgkit.PROP_BHV or id_bhvStaticObject
o=OF.slots.spawn_non_sync(bhv,model,0,0,0,function(n)n.oOpacity=255 end)
bS[c]=o
S.ballModel=S.ballModel or{}
S.ballModel[c]=aU
elseif S.ballModel~=nil and S.ballModel[c]~=aU then
OF.slots.set_model(o,model)
S.ballModel[c]=aU
end
return o
end
local function aB(c)
local o=bS[c]
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
bS[c]=nil
OF.neonkit.glow("sbball"..c,nil)
end
function G.ball_colour(c,c3)
local owner=G.owner_now(c,c3)
if c3.kind==ae then owner=c3.owner end
if owner==a5 then return"red"end
if owner==J or owner==nil then return"white"end
return G.colour_of(owner)
end
local function cJ(power)
if power>=K.HOTTER then return"pink","red"end
if power>=K.HOT then return"pink","pink"end
return"blue","cyan"
end
local function build(f,c4)
local key=string.format("%.0f:%.0f:%s:%.0f:%.0f",c4.courts,f.level,c4.layouts,f.x,f.y)
for c=1,K.MAX_COURTS do
local stage=OF.neonkit.stage("swingback"..c)
if c<=c4.courts and stage.key~=nil and stage.key==key..":"..c then
S.tintNow[c]="blue"
elseif c<=c4.courts then
local fH,fI,fJ=G.court_at(f,c,c4.courts)
local a2={}
for i,b in ipairs(G.INNER[G.layout_of(c)]or{})do
a2[i]={b[1],b[2],b[3],b[4],look="amber",tag="inner"}
end
a2[#a2+1]={-300,300,-K.BENCH_DROP-200,-K.BENCH_DROP,look="blkcastledark",tag="inner"}
local spec=OF.neonkit.court(fH,fI,fJ,K.W,K.H,K.DEEP,"blue","cyan","frame",a2)
if stage:build(key..":"..c,spec)then S.tintNow[c]="blue"end
else
stage:clear()
end
end
end
local function ai()
for c=1,K.MAX_COURTS do
OF.neonkit.stage("swingback"..c):clear()
aB(c)
end
OF.neonkit.light_off(K.KEY)
OF.neonkit.lens_off(K.KEY)
end
G.clear_courts=ai
local aq={}
for c=1,K.MAX_COURTS do
aq[c]={n=0,x={},y={}}
end
local function bT(c,x,y)
local t=aq[c]
for k=math.min(t.n,K.TRAIL-1),1,-1 do t.x[k+1],t.y[k+1]=t.x[k],t.y[k]end
t.x[1],t.y[1]=x,y
t.n=math.min(t.n+1,K.TRAIL)
end
local function bo(c,aC)
local was=S.soundSerial[c]
if was==aC.serial then return end
S.soundSerial[c]=aC.serial
if was==nil then return end
if aC.kind==ae then
if aC.owner~=R()then OF.gamemodes.round_sound(SOUND_ACTION_HIT_3)end
elseif aC.kind==P then
if aC.run>0 then
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_POUND)
elseif aC.owner==a5 then
OF.gamemodes.round_sound(SOUND_OBJ_BOO_LAUGH_SHORT)
elseif aC.owner==J and aC.pend==J then
OF.gamemodes.round_sound(SOUND_GENERAL_METAL_POUND)
else
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
end
elseif aC.kind==aM then
OF.gamemodes.round_sound(SOUND_GENERAL_EXPLOSION6)
elseif aC.kind==ab then
OF.gamemodes.round_sound(SOUND_GENERAL_SHORT_STAR)
end
end
local bp={}
function G.hold_poses(fK,d4)
for i=0,MAX_PLAYERS-1 do
local dn,m=gNetworkPlayers[i],gMarioStates[i]
local o=m~=nil and m.marioObj or nil
local bq=nil
if dn~=nil and dn.connected and o~=nil and OF.groups.same_world(i)then
local c=G.court_of(dn.globalIndex)
local aV=(c~=nil and c<=fK.courts)and G.seg_drawn(c)or nil
local g=dn.globalIndex
local c5=aV~=nil and((aV.kind==ae and aV.owner==g and d4>=aV.t0 and d4<aV.t1)
or(aV.kind==P and d4<aV.t0 and(aV.owner==g or aV.pend==g)))
if c5 then
bq=bp[i]
if bq==nil then bq={frame=o.header.gfx.animInfo.animFrame}end
o.header.gfx.animInfo.animFrame=bq.frame
end
end
bp[i]=bq
end
end
function G.kick(c,fL)
local a1=G.seg_drawn(c)
if a1==nil or(a1.kind~=ae and a1.kind~=aM)then return end
local b8=fL-a1.t0
if b8<0 or b8>=K.KICK_FRAMES then return end
local amp=math.min(K.KICK_MOST,4+(a1.power or 0)/15)*(a1.kind==aM and 1.6 or 1)
amp=amp*(1-b8/K.KICK_FRAMES)
local fM,fN=amp*math.sin(b8*2.1+a1.serial),amp*0.6*math.cos(b8*2.9+a1.serial)
local s=gLakituState
for _,v in ipairs({s.pos,s.curPos,s.goalPos,s.focus,s.curFocus,s.goalFocus})do
v.x,v.y=v.x+fM,v.y+fN
end
end
function mode.scenery()
S.frame=S.frame+1
local f=G.field()
local cm=G.set()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or cm==nil or not G.here_ok(f)
or not OF.util.round_screen()then
ai()
return
end
local text=OF.gamemodes.stream_read(K.BALL_KEY)
if not OF.util.is_host()and type(text)=="string"and text~=S.heardText then G.hear(text)end
build(f,cm)
OF.neonkit.light(K.KEY,{150,140,200})
local F=G.now()
local Fi=math.floor(F)
local c6=F-Fi
for c=1,K.MAX_COURTS do
if c>cm.courts then
aB(c)
else
local X=G.seg_now(c,Fi)
local fO,fP,e6=G.court_at(f,c,cm.courts)
local bU,strip=cJ(X.power or 0)
if X.kind==ab or X.kind==ak then bU,strip="blue","cyan"end
if S.tintNow[c]~=bU..strip then
S.tintNow[c]=bU..strip
local stage=OF.neonkit.stage("swingback"..c)
stage:tint("frame",bU,strip)
stage:pace((X.power or 0)>=K.HOTTEST and 6 or((X.power or 0)>=K.HOT and 4 or 2))
end
if X.kind==ak or Fi<cm.start+K.SET_READY-20 then
aB(c)
else
local x,y=G.sim_to(c,X,Fi)
if X.kind==P and Fi>=X.t0 then
local x2,y2=G.sim_to(c,X,Fi+1)
x,y=x+(x2-x)*c6,y+(y2-y)*c6
end
local b9=G.ball_colour(c,X)
local o=ck(c,b9)
if o~=nil then
local wx,wy=fO+x,fP+y
o.oPosX,o.oPosY,o.oPosZ=wx,wy,e6
local a3=1
if X.kind==ae and Fi-X.t0<K.KICK_FRAMES then
a3=1.45-0.45*math.max(0,Fi-X.t0)/K.KICK_FRAMES
elseif X.kind==ab or X.kind==ae then
a3=1+0.12*math.sin(S.frame*0.5)
elseif X.kind==aM then
a3=1+math.min(1,(Fi-X.t0)/10)*0.8
end
OF.util.optional("obj_scale",nil,o,a3)
if c==G.view_court()then
OF.neonkit.glow("sbball"..c,wx,wy,e6+120,OF.neonkit.COLOURS[b9],1100,1.8)
else
OF.neonkit.glow("sbball"..c,nil)
end
if X.kind==P and(X.power or 0)>=K.TRAIL_FROM then
bT(c,wx,wy)
else
aq[c].n=0
end
end
end
bo(c,X)
local fQ=az[c]
if c==G.view_court()and X.kind==P and fQ.serial==X.serial then
local e=G.path(c,Fi)
if e~=nil and e.n>0 and S.lastBounce[c]~=Fi then
S.lastBounce[c]=Fi
OF.gamemodes.round_sound_throttled("sbwall",3,SOUND_ACTION_BOUNCE_OFF_OBJECT)
end
end
end
end
local vc=G.view_court()
local fR,fS,fT=G.court_at(f,vc,cm.courts)
if OF.neonkit.lens(K.KEY,fR,fS+K.H/2-30,fT,K.LENS_BACK,K.LENS_UP)then G.kick(vc,Fi)end
G.hold_poses(cm,Fi)
end
local function aW(word)
local c=OF.neonkit.COLOURS[word]or OF.neonkit.COLOURS.white
return{c[1],c[2],c[3]}
end
local function bV(f,fU,c,br,fV)
local fW,fX,dp=G.court_at(f,c,fU.courts)
if br.kind==P and fV<br.t0 then
local e7=br.ang
do
local dx,dy=G.dir_of(e7)
local from={x=fW+br.x,y=fX+br.y,z=dp}
local to={x=from.x+dx*520,y=from.y+dy*520,z=dp}
local col=aW(G.ball_colour(c,br))
OF.util.world_line(from,to,3,col[1],col[2],col[3],220)
end
end
local t=aq[c]
if t.n>=2 then
local col=aW(G.ball_colour(c,br))
for k=1,t.n-1 do
local a=200-k*30
OF.util.world_line({x=t.x[k],y=t.y[k],z=dp},{x=t.x[k+1],y=t.y[k+1],z=dp},
math.max(1,4-k),col[1],col[2],col[3],math.max(40,a))
end
end
end
local function bW(c,aD,d5)
local Hh=OF.hud
if Hh==nil then return end
local _,sh=Hh.screen()
local w0=160
local cw=Hh.MARGIN+6-8+w0/2
local y=sh*0.30-104
local col=aW(G.ball_colour(c,aD))
local word=tostring(math.floor(aD.power or 0))
local w=math.max(w0,Hh.digits_width(word,"title")+40)
Hh.plate(cw-w/2,y-6,w,86,{})
Hh.digits(word,cw,y,"title",col,255,"center")
Hh.text(OF.lang.t("SPEED"),cw,y+52,"body","ink2",220,"center")
local k=nil
if aD.kind==ae then
k=(d5-aD.t0)/math.max(1,aD.t1-aD.t0)
elseif aD.kind==P and d5<aD.t0 then
k=(d5-aD.t1)/math.max(1,aD.t0-aD.t1)
end
if k~=nil then
Hh.rect(cw-w/2+8,y+76,(w-16)*math.max(0,math.min(1,k)),4,col,240)
end
end
local function bw(c)
local cn=OF.hud
if cn==nil then return end
local fY=djui_hud_get_screen_height()
local x,y=cn.MARGIN+6,fY*0.30
local list=G.members(c)
local c7=30
cn.plate(x-8,y-8,250,#list*c7+16,{})
for i,g in ipairs(list)do
local yy=y+(i-1)*c7
local a4=G.alive(g)
local col=aW(G.colour_of(g))
cn.rect(x,yy+4,14,14,col,a4 and 255 or 80)
cn.name(ah(g),x+22,yy,"body",a4 and"ink"or"mute",a4 and 255 or 150,"left",150)
local e8=aK(g)
local row=e8~=nil and gPlayerSyncTable[e8]or nil
local dq=row~=nil and tonumber(row[K.LIVES_ROW])or 0
if not a4 then
cn.text(OF.lang.t("OUT"),x+234,yy,"body","bad",220,"right")
elseif G.lives_dealt()>1 then
for k=1,G.lives_dealt()do
cn.rect(x+234-k*14,yy+7,9,9,k<=dq and col or{70,74,90},230)
end
end
end
end
local function bx(d6)
local L=ledger()
if L==nil then return end
local rows={}
for _,g in ipairs(aa())do
rows[#rows+1]={name=ah(g),score=L:of(g),right=tostring(L:of(g))}
end
table.sort(rows,function(a,b)return a.score>b.score end)
local title=d6.tie>0 and OF.lang.t("Tie-break")or OF.lang.fill("Set @/@",tostring(d6.n),tostring(d6.sets))
OF.util.board(djui_hud_get_screen_width()*0.80,djui_hud_get_screen_height()*0.30,title,rows,
{width=220,column=170})
end
function mode.controls_lines()
return{OF.lang.t("B - hit the ball (stick up / down aims it)"),
OF.lang.t("In the air: stick down + B smashes"),
OF.lang.t("Hold Z + B - bunt it up")}
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Hit the ball - the stick aims it"),
crouch=OF.lang.t("Hold while you hit: bunt")},
{{"move",OF.lang.t("Up / down at the end of the freeze: aim")}})
end
function mode.hud()
local f=G.field()
local c8=G.set()
if f==nil or c8==nil then return end
if not G.here_ok(f)then
OF.gamemodes.away_banner("The courts are somewhere else")
return
end
local c=G.view_court()
local d7=aF()
local aX=G.seg_drawn(c)
bV(f,c8,c,aX,d7)
bW(c,aX,d7)
bw(c)
bx(c8)
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if not OF.util.asks(OF.hud,"state_line")then return end
local mine=ap()~=nil
if c8.phase==1 then
local w=nil
for _,g in ipairs(G.members(c))do
if G.alive(g)then w=g end
end
OF.hud.state_line("sbset",OF.lang.t("Set over - the courts are dealt again"),{prio=50,tone="good"})
if w~=nil then
OF.hud.state_line("sbwin",OF.lang.fill("@ won this court",ah(w)),{prio=45,tone="good"})
end
elseif not mine then
OF.hud.state_line("sbout",OF.lang.t("Out of this set - watching your court"),{prio=40,tone="cold"})
elseif d7<c8.start+K.SET_READY then
OF.hud.state_line("sbready",OF.lang.t("Get ready"),{prio=50,tone="warn"})
elseif aX.kind==ae and aX.owner==R()then
OF.hud.state_line("sbaim",OF.lang.t("Aim: stick up, straight or down"),{prio=60,tone="good"})
elseif aX.kind==ab then
OF.hud.state_line("sbserve",OF.lang.t("Hit the ball to serve"),{prio=50,tone="warn"})
elseif aX.kind==P and G.owner_now(c,aX)==a5 then
OF.hud.state_line("sbwild",OF.lang.t("Wild ball - it takes anybody"),{prio=55,tone="bad",urgent=true})
elseif aX.kind==P and G.owner_now(c,aX)==R()then
OF.hud.state_line("sbyours",OF.lang.t("Your ball"),{prio=40,tone="good"})
end
end
function mode.out_cause()return S.outCause end
function mode.terms()
local pick=OF.gamemodes.option_showing(K.KEY,"lives")or"one"
local d8=K.SETS[OF.gamemodes.option_showing(K.KEY,"sets")or"four"]or 4
return OF.lang.fill("@ sets, @",tostring(d8),pick=="three"and"three lives"or"one life")
end
function mode.standing(aY)
if OF.gamemodes.role(aY)==K.ROLE_OUT then return"OUT"end
if not OF.util.can_play(aY)then return"AWAY"end
return nil
end
function mode.cleanup()
ai()
aQ()
OF.util.publish_row(0,K.LIVES_ROW,0)
if OF.util.is_host()then
OF.util.publish(K.AT_KEY,nil)
OF.util.publish(K.SEAT_KEY,nil)
OF.util.publish(K.SET_KEY,nil)
OF.util.publish(K.PTS_KEY,nil)
OF.gamemodes.stream_send(K.BALL_KEY,nil)
for c=1,K.MAX_COURTS do H.seg[c].kind=ak end
H.pend,H.lastClaim,H.rows,H.hitRows,H.wasIn,H.winners={},{},{},{},{},nil
if H.ledger~=nil then H.ledger:reset()end
end
S.claim,S.holdAt,S.placedFor,S.heardText,S.place=nil,nil,nil,nil,nil
ay,aL,am,a6=nil,nil,nil,nil
for c=1,K.MAX_COURTS do az[c].serial=-1 end
return true
end
mode.contract={
syncKeys={"ofM_SgAt","ofM_SgPts","ofM_SgSeat","ofM_SgSet"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Hit the ball with B - it is yours and faster, and it takes anybody else it touches. The last one standing wins.",
}
OF.gamemodes.register(mode)
