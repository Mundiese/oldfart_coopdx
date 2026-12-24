OF=OF or{}
OF.tethertower=OF.tethertower or{}
local G=OF.tethertower
local K={
KEY="tethertower",
ROLE="climbing",
AT_KEY="ofM_TwAt",
SEAT_KEY="ofM_TwSeat",
CP_KEY="ofM_TwCp",
ME_KEY="ofTwMe",
RANK_KEY="ofM_TwRank",
MAX_CHAINS={[2]=8,[3]=5,[4]=4},
CRATE=200,METAL=307,BOARD_TOP=26,
RADIUS=1400,RADIUS_LEAST=1000,EDGE_KEEP=700,
WIDE_FROM=9,THREE_LANES_FROM=5,
SECTIONS={normal=10,short=6,tall=14},
CLOCKS={normal=360,short=240,tall=480},
CHAIN_SIZE={two=2,three=3,four=4},
CP_EVERY=2,
CROWN_REACH=230,
VOID=500,
SQUISH_UNDER=260,
BELOW_CP=560,
ROW_EVERY=3,
RESET_HUSH=45,
RESET_GAP=3,
COLOURS={
{r=255,g=92,b=76},{r=78,g=140,b=255},
{r=84,g=220,b=110},{r=255,g=214,b=64},
{r=190,g=110,b=255},{r=60,g=225,b=230},
{r=255,g=120,b=205},{r=255,g=150,b=40},
},
COLOUR_NAMES={"Red chain","Blue chain","Green chain","Gold chain",
"Violet chain","Cyan chain","Pink chain","Orange chain"},
LENS_SPREAD=0.6,LENS_MOST=1400,LENS_HANG_UP=0.25,LENS_EASE=0.15,
LENS_FOCUS=0.35,
}
G.K=K
local S={placed=false,best=0,stood=0,crown=false,resetSeen={},cpSeen={},
rowAt=0,sent=nil,lens=nil,frame=0}
G.S=S
local built,ax={},nil
local ae,N=nil,nil
G.resetAt={}
OF.gamemodes.hook("tethertower",HOOK_ON_LEVEL_INIT,function()
built,ax={},nil
end)
local bG,bb=nil,nil
function G.field()
local at=gGlobalSyncTable[K.AT_KEY]
if type(at)~="string"then return nil end
if at~=bG then bG,bb=at,G.field_read(at)end
return bb
end
function G.field_read(at)
local place,level,area,seed,n,wide,e4,x,y,z,e5=string.match(at,
"^(%S+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%d) (%d) (%-?%d+) (%-?%d+) (%-?%d+) (%d+)$")
if place==nil then return nil end
return{key=at,place=place,level=tonumber(level),area=tonumber(area),seed=tonumber(seed),
n=tonumber(n),lanes=math.max(1,math.min(3,tonumber(wide))),wide=tonumber(wide)>=2,
cps=tonumber(e4)==1,
x=tonumber(x),y=tonumber(y),z=tonumber(z),rad=tonumber(e5)}
end
function G.here_ok(f,bS)
local ek=gNetworkPlayers[bS or 0]
return f~=nil and ek~=nil and ek.currLevelNum==f.level and ek.currAreaIndex==f.area
end
function G.fit_radius(dT)
return math.floor(math.max(K.RADIUS_LEAST,math.min(K.RADIUS,(dT or K.RADIUS)-K.EDGE_KEEP)))
end
G.KINDS={"beam","gap","lift","turntable","pillars","ledge"}
G.KIND_NAMES={stairs="Stairs",beam="Girder",gap="Swing gap",lift="Lift",
turntable="Turntable",pillars="Pillars",ledge="Ledge"}
function G.sequence(seed,n)
local e6=OF.rng.new("tethertower",seed or 1)
local out,ai,cr={"stairs"},{},"stairs"
while#out<n do
if#ai==0 then
for _,k in ipairs(G.KINDS)do ai[#ai+1]=k end
e6:shuffle(ai)
if ai[1]==cr then ai[1],ai[#ai]=ai[#ai],ai[1]end
end
cr=table.remove(ai,1)
out[#out+1]=cr
end
return out
end
local function X(dx,dz)return math.floor(math.atan(dx,dz)*32768/math.pi+0.5)%65536 end
function G.layout(f)
if f==nil then return nil end
if ae==f.key and N~=nil then return N end
local style=G.style_of(f)
if style~="classic"and G.STYLES[style]~=nil then
ae,N=f.key,G.layout_style(f,style)
return N
end
local gJ=f.rad
local w=f.lanes or(f.wide and 2 or 1)
local L={pieces={},cps={},sections={},kinds=G.sequence(f.seed,f.n),n=f.n}
local a=0.0
local h=0
local function U(dU)
a=a+dU/gJ
return f.x+math.sin(a)*gJ,f.z+math.cos(a)*gJ,a
end
local function ak(at)return X(math.cos(at),-math.sin(at))end
local function piece(p)
L.pieces[#L.pieces+1]=p
return p
end
local bH=0
local function ay(x,z,at,top,aY,el)
local s=aY/K.CRATE
for bT=0,(el and w or 1)-1 do
local d=bT==0 and 0 or(bT==1 and 1 or-1)*(aY+30)
local e7,e8=x+math.sin(at)*d,z+math.cos(at)*d
piece({model=E_MODEL_BREAKABLE_BOX,shape=2,motion=0,x=e7,
y=f.y+top-aY,z=e8,sx=s,sy=s,sz=s,yaw=ak(at),
top=top,section=bH,lane=bT})
local under=top-aY
while under>0 and under<K.SQUISH_UNDER do
piece({model=E_MODEL_BREAKABLE_BOX,shape=2,motion=0,x=e7,
y=f.y+under-aY,z=e8,sx=s,sy=s,sz=s,yaw=ak(at),
top=under,section=bH,lane=bT,filler=true})
under=under-aY
end
end
end
local function block(x,z,top,across,dd,long,yaw,de)
return piece({model=E_MODEL_METAL_BOX,shape=1,motion=de or 0,x=x,y=f.y+top-dd,z=z,
sx=across/K.METAL,sy=dd/K.METAL,sz=long/K.METAL,yaw=yaw,top=top,
section=bH})
end
local function aL(x,z,at,top,scale,df)
return piece({model=E_MODEL_CHECKERBOARD_PLATFORM,shape=0,motion=df or 0,x=x,
y=f.y+top-K.BOARD_TOP*scale,z=z,sx=scale,sy=scale,sz=scale,
yaw=ak(at),top=top,section=bH,board=true})
end
local big=({1,1.25,1.5})[w]or 1
for i,kind in ipairs(L.kinds)do
bH=i
L.sections[i]={kind=kind,base=h}
if kind=="stairs"then
for j=1,4 do
local x,z,at=U(j==1 and 520 or 420)
ay(x,z,at,h+150*j,320,true)
end
h=h+600
elseif kind=="beam"then
local x,z,at=U(430)
ay(x,z,at,h+150,320,true)
h=h+150
local long=1400
local x1,z1=U(260)
local x2,z2,hS=U(long)
local gK,gL=(x1+x2)/2,(z1+z2)/2
block(gK,gL,h,130*w,80,math.sqrt((x2-x1)^2+(z2-z1)^2),X(x2-x1,z2-z1))
local x3,z3,e9=U(330)
ay(x3,z3,e9,h+150,360*big,false)
h=h+150
elseif kind=="gap"then
local x,z,at=U(470)
ay(x,z,at,h+100,400*big,false)
local d9,half=760,200*big
local xn,zn,an=U(half+d9/2)
aL(xn,zn,an,h-180,2.0*big)
local xb,zb,gM=U(d9/2+half)
ay(xb,zb,gM,h+100,400*big,false)
h=h+100
elseif kind=="lift"then
local x,z,at=U(640)
aL(x,z,at,h+560,1.5*big,OF.spawner.STAGE_LIFT)
local gN,gO,fa=U(660)
ay(gN,gO,fa,h+1000,400*big,false)
h=h+1000
elseif kind=="turntable"then
local x,z,at=U(720+220*(big-1))
aL(x,z,at,h+80,1.3,OF.spawner.STAGE_SPIN)
local gP,gQ,fc=U(720+220*(big-1))
ay(gP,gQ,fc,h+160,400*big,false)
h=h+160
elseif kind=="pillars"then
for j=1,5 do
local x,z,at=U(j==1 and 480 or 430)
for cs=0,w-1 do
local d=cs==0 and 0 or(cs==1 and 240 or-240)
block(x+math.sin(at)*d,z+math.cos(at)*d,h+70*j,170,900,170,ak(at)).lane=cs
end
end
h=h+350
elseif kind=="ledge"then
local x,z,at=U(540)
block(x,z,h+380,620*big,640,480,ak(at))
h=h+380
end
L.sections[i].top=h
if f.cps and i%K.CP_EVERY==0 and i<f.n then
local x,z,at=U(820)
local p=aL(x,z,at,h+150,2.2*math.min(big,1.15))
p.cp=#L.cps+1
h=h+150
L.cps[#L.cps+1]={x=x,y=f.y+h,z=z,a=at,yaw=ak(at),piece=#L.pieces,section=i}
end
end
bH=f.n+1
local x,z,at=U(860)
local top=aL(x,z,at,h+150,2.6*big)
top.crownPad=true
h=h+150
L.crown={x=x,y=f.y+h+160,z=z}
L.tall=h
L.startA=0
for _,p in ipairs(L.pieces)do
if p.board then
p.w,p.len,p.hgt=512*p.sx,307*p.sz,50*p.sy
elseif p.model==E_MODEL_METAL_BOX then
p.w,p.len,p.hgt,p.unit=p.sx*K.METAL,p.sz*K.METAL,p.sy*K.METAL,K.METAL
else
p.w,p.len,p.hgt,p.unit=p.sx*K.CRATE,p.sz*K.CRATE,p.sy*K.CRATE,K.CRATE
end
if p.motion~=0 then p.mot={k="classic"}end
end
for i=1,#L.pieces do G.settle(L,i)end
for i=1,#L.pieces do
local p=L.pieces[i]
if not p.board and p.mot==nil then
for j=1,#L.pieces do
local q=L.pieces[j]
if q.mot~=nil then
local eo,ep=G.extent(L,p),G.extent(L,q)
local dg=eo.bottom-ep.top
if dg>-p.hgt+60 and dg<G.PHYS.CLEAR_STILL and eo.bottom>ep.bottom and G.overlap(eo,ep,40)then
local cut=G.PHYS.CLEAR_STILL+10-dg
p.hgt,p.y,p._ext=p.hgt-cut,p.y+cut,nil
p.sy=p.hgt/(p.unit or K.CRATE)
end
end
end
end
end
for _=1,3 do
local moved=false
for i=1,#L.pieces do
local p=L.pieces[i]
if p.board and p.mot==nil then
for j=1,#L.pieces do
local q=L.pieces[j]
if j~=i and q.mot==nil then
local fd,fe=G.extent(L,p),G.extent(L,q)
local cI=fd.bottom-fe.top
if cI>1 and cI<G.PHYS.CLEAR_STILL and G.overlap(fd,fe,10)then
p.y,p.top,p._ext=p.y-cI-2,p.top-cI-2,nil
moved=true
end
end
end
end
end
if not moved then break end
end
ae,N=f.key,L
return L
end
G.STYLE_ORDER={"cogwork","ember","gale","frost"}
G.STYLES={
cogwork={
name="Cogwork Spire",key="tw_cogwork",base="bowser1",
blurb="a brass clockwork tower - turned blocks, sweepers, belts and rolling iron",
look={step="rivetedplate",walk="diamondplate",accent="brasspipes",trim="hazardstripes",
belt="@of_twbelt_geo",pad="copperplate",crown="goldplate",post="steeldark"},
deck={"diamonds","conveyor","sweeper","rollers","seesaw"},
ball="iron",
},
ember={
name="Ember Keep",key="tw_ember",base="bowser2",
blurb="a basalt keep over the fire sea - flame bars, sinking stone, Amps on rails",
look={step="basaltbrick",walk="obsidianbrick",accent="magmacrust",trim="brickscorched",
belt="@of_twbelt_geo",pad="basalttop",crown="goldplate",post="obsidian"},
deck={"diamonds","bridge","sinkers","firebar","amps"},
},
gale={
name="Gale Peak",key="tw_gale",base="bowser3",
blurb="white marble in the open sky - see-saws, gusts on narrow bridges",
look={step="marblewhitecalm",walk="cutlight",accent="cutfluted",trim="starpanel",
belt="@of_twbelt_geo",pad="whitestonebrick",crown="goldplate",post="cutpanel"},
deck={"seesaw","bridge","diamonds","sinkers","sweeper"},
gusts=true,
},
frost={
name="Frost Bastion",key="tw_frost",base="the_plate",
blurb="an ice bastion - tumbling ice, floes that sink, Amps and frozen belts",
look={step="icebrick",walk="icepacked",accent="crystalblue",trim="snowbrick",
belt="@of_twbelt_geo",pad="snowpacked",crown="goldplate",post="frostedrock"},
deck={"conveyor","sinkers","seesaw","rollers","amps"},
ball="ice",
},
}
G.STYLE_PLACES={}
for _,id in ipairs(G.STYLE_ORDER)do G.STYLE_PLACES[G.STYLES[id].key]=id end
for k,v in pairs({diamonds="Diamond steps",sweeper="Sweeper",conveyor="Conveyor belts",
sinkers="Sinking blocks",seesaw="See-saws",bridge="Narrow bridge",
firebar="Fire bars",amps="Amp rail",rollers="Rolling balls",steps="Steps"})do
G.KIND_NAMES[k]=v
end
function G.style_of(f)
return f~=nil and G.STYLE_PLACES[f.place]or"classic"
end
function G.geo_of(key)
if key:sub(1,1)=="@"then return key:sub(2)end
return"of_blk_"..key.."_geo"
end
G.GEOS={}
for _,id in ipairs(G.STYLE_ORDER)do
for _,key in pairs(G.STYLES[id].look)do G.GEOS[#G.GEOS+1]=G.geo_of(key)end
end
pcall(function()
if OF.ball~=nil and type(OF.ball.resolve_at_load)=="function"then OF.ball.resolve_at_load(G.GEOS)end
end)
G.STYLE_ROWS={}
pcall(function()
local A=OF.arena
if A==nil or type(A.PLACES)~="table"or type(A.find)~="function"then return end
for _,id in ipairs(G.STYLE_ORDER)do
local st=G.STYLES[id]
local base=A.find(st.base)
if base~=nil and A.find(st.key)==nil then
local row={}
for k,v in pairs(base)do
if type(v)~="table"and type(v)~="function"then row[k]=v end
end
row.key,row.name,row.blurb=st.key,st.name,st.blurb
row.note="a Tether Tower style, built where "..(base.name or st.base).." stands"
row.suits,row.onlyFor,row.noTravel,row.twStyle={"tethertower"},{"tethertower"},true,id
row.sweep=base.sweep
table.insert(A.PLACES,row)
G.STYLE_ROWS[#G.STYLE_ROWS+1]=row
end
end
end)
G.PHYS={RUN=24,VY=48,G=4,VMIN=-75,UP=250,LINK=470,HOLD=55,MARGIN=10,LAG=12,
NMAX=4,MARIO_R=37,BODY=160,CLEAR=300,CLEAR_STILL=220,SPAN=720,STEP=3,SLOPE=0.34}
local az=G.PHYS
function G.jump_ok(D,dz)
if D<=0 and dz<=30 then
return true,math.max(1,math.floor(math.max(0,-D)/az.RUN))
end
if dz>az.UP then return false,0 end
local x,y,dV,ct=0,0,az.VY+az.RUN*0.25-6,0
for frame=1,90 do
x=x+az.RUN
y=y+dV
if y>ct then ct=y end
dV=math.max(dV-az.G,az.VMIN)
if dV<0 and y<=dz then
return x>=D and ct>=dz+30,frame
end
end
return false,0
end
local bk=2*math.pi
local function phase(t,per,gR)return((t+(gR or 0))%per)/per end
local function eq(u)return(1-math.cos(bk*u))/2 end
function G.pose(p,t)
local m=p.mot
local dx,dy,dz,yaw,bU,dh,ca=0,0,0,p.yaw or 0,p.pitch or 0,0,0
if m~=nil then
if m.k=="tilt"then
local u=phase(t,m.per,m.ph)
bU=bU+m.amp*math.sin(bk*u)
ca=m.amp*bk/m.per*math.cos(bk*u)
elseif m.k=="spin"then
local step=65536/m.per
yaw=(yaw+step*((t+(m.ph or 0))%m.per))%65536
dh=step
end
end
return dx,dy,dz,yaw,bU,dh,ca
end
function G.hz_at(hz,t)
if hz.k=="flame"then
local a=hz.a0+hz.dir*bk*phase(t,hz.per,hz.ph)
return hz.px+math.sin(a)*hz.r,hz.py,hz.pz+math.cos(a)*hz.r
end
local u=phase(t,hz.per,hz.ph)
local s=hz.k=="amp"and(1-math.abs(2*u-1))or eq(u)
if hz.arc~=nil then
local an=hz.arc.a0+(hz.arc.a1-hz.arc.a0)*s
return hz.arc.x+math.sin(an)*hz.arc.r,hz.y,hz.arc.z+math.cos(an)*hz.arc.r
end
return hz.ax+(hz.bx-hz.ax)*s,hz.y,hz.az+(hz.bz-hz.az)*s
end
function G.gust_state(g,t)
local u=(t+g.ph)%g.per
if u<g.on then return 2 end
if u>=g.per-g.warn then return 1 end
return 0
end
function G.zone_at(L,z,t,from,ff)
if z.lift~=nil then
return z.x,z.top+z.lift.range*math.sin(bk*phase(t,z.lift.per,0)),z.z
end
local p=type(z.piece)=="number"and L.pieces[z.piece]or nil
if p==nil or p.mot==nil then return z.x,z.top,z.z end
if p.mot.k=="sink"then return z.x,from and(z.top-p.mot.depth)or z.top,z.z end
if p.mot.k=="tilt"then
local _,_,_,_,dW=G.pose(p,t)
local th=(dW-(p.pitch or 0))*math.pi/32768*(ff or 1)
local lz=z.lz or 0
local yaw=p.yaw*math.pi/32768
local cJ=lz*math.cos(th)
return p.x+math.sin(yaw)*cJ,p.top-lz*math.sin(th),p.z+math.cos(yaw)*cJ
end
if z.lift~=nil then
return z.x,z.top+z.lift.range*math.sin(bk*phase(t,z.lift.per,0)),z.z
end
return z.x,z.top,z.z
end
local function bI(L,list,cK,x,y,z,t,pad)
for i=1,#list do
local fg=list[i]
local gS,hy,fh=G.hz_at(fg,t)
local dx,dz=gS-x,fh-z
local dy=0
if hy<y then dy=y-hy elseif hy>y+az.BODY then dy=hy-y-az.BODY end
local cL=fg.rad+az.MARIO_R+(pad or 30)
if dx*dx+dz*dz+dy*dy<cL*cL then return true end
end
for i=1,#cK do
local g=cK[i]
if G.gust_state(g,t)==2 then
local rx,rz=x-g.x,z-g.z
local dX=rx*g.tx+rz*g.tz
local across=rx*g.rx+rz*g.rz
if math.abs(dX)<g.hl and math.abs(across)<g.hw and y>g.y0-40 and y<g.y1 then return true end
end
end
return false
end
local function near(L,fi,fj,fl,fm,fo)
local er,gs={},{}
local mx,mz=(fi+fl)/2,(fj+fm)/2
local half=math.sqrt((fl-fi)^2+(fm-fj)^2)/2+fo
for _,h in ipairs(L.hazards)do
local gT,gU=h.cx,h.cz
if(gT-mx)^2+(gU-mz)^2<(half+h.reach)^2 then er[#er+1]=h end
end
for _,g in ipairs(L.gusts)do
if(g.x-mx)^2+(g.z-mz)^2<(half+g.hl+g.hw)^2 then gs[#gs+1]=g end
end
return er,gs
end
function G.check_move(L,a,b,di)
local function moves(z)
local p=type(z.piece)=="number"and L.pieces[z.piece]or nil
return z.lift~=nil or(p~=nil and p.mot~=nil)
end
local moving=moves(a)or moves(b)
local es,et=near(L,a.x,a.z,b.x,b.z,400)
local walk=b.mv=="walk"
local function try(t0)
local c2,aA,c3=G.zone_at(L,a,t0,true,di)
local c4,aH,c5=G.zone_at(L,b,t0,false,di)
local dx,dz=c4-c2,c5-c3
local d=math.sqrt(dx*dx+dz*dz)
if d<1 then d=1 end
local fp,fq=dx/d,dz/d
local frames,D,aB
local path=nil
if walk then
local speed=az.RUN-(b.against or 0)
if speed<12 then return false,"belt"end
local cM=d
if b.via~=nil then
path={{c2,c3}}
for _,v in ipairs(b.via)do path[#path+1]=v end
path[#path+1]={c4,c5}
cM=0
for q=2,#path do cM=cM+math.sqrt((path[q][1]-path[q-1][1])^2+(path[q][2]-path[q-1][2])^2)end
end
frames=math.floor(cM/speed)+1
D,aB=0,aH-aA
if math.abs(aB)>d*az.SLOPE+30 then return false,"steep"end
else
D=d-math.max(0,a.r-20)-math.max(0,b.r-30)
aB=aH-aA
local ok
ok,frames=G.jump_ok(D,aB)
if not ok and b.climb and aB<=420 and D<=360 then ok,frames=true,30 end
if not ok then
G.lastMove=string.format("D%.0f rise%.0f",D,aB)
return false,(aB>az.UP and"high"or"far")
end
if moving then
c4,aH,c5=G.zone_at(L,b,t0+frames,false,di)
local fs=G.jump_ok(math.sqrt((c4-c2)^2+(c5-c3)^2)-math.max(0,a.r-20)
-math.max(0,b.r-30),aH-aA)
if not fs then return false,"moving"end
end
local gV=c2+fp*math.max(0,a.r-20)
local gW=c3+fq*math.max(0,a.r-20)
local gX=c4-fp*math.max(0,b.r-30)
local gY=c5-fq*math.max(0,b.r-30)
G.lastMove=string.format("D%.0f rise%.0f",D,aB)
if math.sqrt((gX-gV)^2+(gY-gW)^2+(aH-aA)^2)>az.LINK and not b.climb then
return false,"leash"
end
end
if#es>0 or#et>0 then
local y,vy=aA,az.VY+az.RUN*0.25-6
for k=0,frames,2 do
if k>0 and not walk then y=y+vy vy=math.max(vy-az.G,az.VMIN)y=y+vy vy=math.max(vy-az.G,az.VMIN)end
local s=k/math.max(1,frames)
local ft,fu=c2+(c4-c2)*s,c3+(c5-c3)*s
if path~=nil then ft,fu=G.along_path(path,s)end
local py
if walk then py=aA+(aH-aA)*s else py=math.max(y,math.min(aA,aH))end
if bI(L,es,et,ft,py,fu,t0+k)then return false,"hazard"end
end
end
return true,frames,d
end
if not moving and#es==0 and#et==0 then
local ok,why,d=try(0)
if not ok then return false,why,0 end
return true,"ok",9999
end
local need=nil
local run,best,first,cu,bJ=0,0,true,0,"window"
for gZ=0,az.SPAN-1,az.STEP do
local ok,frames,d=try(gZ)
if ok then
if need==nil then
need=frames+az.MARGIN
if(d or 0)>az.LINK and walk then need=need+(az.NMAX-1)*az.LAG end
end
run=run+az.STEP
if run>best then best=run end
if best>=need then return true,"ok",best end
else
bJ=frames
if first then cu=run first=false end
run=0
end
end
if first then best=az.SPAN end
if need==nil then return false,bJ,0 end
if best<need then return false,"window",best end
return true,"ok",best
end
function G.along_path(path,s)
local total,aZ=0,{}
for q=2,#path do
aZ[q]=math.sqrt((path[q][1]-path[q-1][1])^2+(path[q][2]-path[q-1][2])^2)
total=total+aZ[q]
end
local want=s*total
for q=2,#path do
if want<=aZ[q]or q==#path then
local k=aZ[q]>0 and math.min(1,want/aZ[q])or 1
return path[q-1][1]+(path[q][1]-path[q-1][1])*k,path[q-1][2]+(path[q][2]-path[q-1][2])*k
end
want=want-aZ[q]
end
return path[#path][1],path[#path][2]
end
function G.check_zone(L,z)
if z.r<az.HOLD then return false,"small"end
local fv,fw=near(L,z.x,z.z,z.x,z.z,z.r+200)
if#fv==0 and#fw==0 then return true end
for t=0,az.SPAN-1,3 do
local x,top,g_=G.zone_at(L,z,t,false,1)
if bI(L,fv,fw,x,top,g_,t,z.r*0.6)then return false,"unsafe"end
end
return true
end
local function ag(L,p)
if p._ext~=nil then return p._ext end
local w,l=(p.w or 200)/2,(p.len or 200)/2
local top,bottom=p.top,p.top-(p.hgt or 200)
local m=p.mot
if(p.pitch or 0)~=0 then
local pt=p.pitch>32768 and p.pitch-65536 or p.pitch
local s=math.abs(math.sin(pt*math.pi/32768))
top,bottom=top+l*s,bottom-l*s
end
if m~=nil and m.k=="classic"then
if p.motion==(OF.spawner and OF.spawner.STAGE_LIFT)then top,bottom=top+500,bottom-500
else m={k="spin"}end
end
if m~=nil and m.k=="tilt"then
local s=math.abs(math.sin(m.amp*math.pi/32768))
top,bottom=top+l*s,bottom-l*s
elseif m~=nil and m.k=="sink"then
bottom=bottom-m.depth
elseif m~=nil and m.k=="spin"then
local r=math.sqrt(w*w+l*l)
w,l=r,r
end
local yaw=(p.yaw or 0)*math.pi/32768
p._ext={x=p.x,z=p.z,c=math.cos(yaw),s=math.sin(yaw),w=w,l=l,top=top,bottom=bottom,
round=m~=nil and m.k=="spin",moves=m~=nil}
return p._ext
end
G.extent=ag
G.overlap=function(a,b,pad)return G.overlap_fn(a,b,pad)end
local function a_(a,b,pad)
local dx,dz=b.x-a.x,b.z-a.z
local ra=a.round and a.w or math.sqrt(a.w^2+a.l^2)
local rb=b.round and b.w or math.sqrt(b.w^2+b.l^2)
if dx*dx+dz*dz>(ra+rb+2*pad)^2 then return false end
if a.round and b.round then return true end
if a.round or b.round then
local c,box=a.round and a or b,a.round and b or a
local fB,fC=c.x-box.x,c.z-box.z
local dj=fB*box.s+fC*box.c
local ac=fB*box.c-fC*box.s
dj=math.max(-box.l,math.min(box.l,dj))-dj
ac=math.max(-box.w,math.min(box.w,ac))-ac
return dj*dj+ac*ac<(c.w+pad)^2
end
for _,box in ipairs({a,b})do
for _,c6 in ipairs({{box.s,box.c},{box.c,-box.s}})do
local function dl(o)
local fD=math.abs(o.s*c6[1]+o.c*c6[2])*o.l+math.abs(o.c*c6[1]-o.s*c6[2])*o.w
local ea=o.x*c6[1]+o.z*c6[2]
return ea-fD-pad,ea+fD+pad
end
local g0,g1=dl(a)
local g2,g3=dl(b)
if g1<g2 or g3<g0 then return false end
end
end
return true
end
function G.settle(L,i)
local p=L.pieces[i]
local function cv(q,eb,eu)
q.hgt=q.hgt+eb
q.y,q._ext=q.y-eb,nil
q.sy=q.hgt/eu
end
local function bK(q)return q.solid~=false and not q.hz and q.mot==nil and q.group==nil and q.hgt~=nil
and not q.board end
if not bK(p)then return end
local ev=p.top-p.hgt
if ev>1 and ev<az.CLEAR_STILL then cv(p,ev+20,p.unit or 200)end
for _=1,4 do
local moved=false
local ew=ag(L,p)
for j=1,#L.pieces do
local q=L.pieces[j]
if j~=i and q.solid~=false and not q.hz and q.mot==nil and q.hgt~=nil then
local ex=ag(L,q)
if a_(ew,ex,10)then
local dm=ew.bottom-ex.top
if dm>1 and dm<az.CLEAR_STILL then
cv(p,dm,p.unit or 200)
moved=true
break
end
local cw=ex.bottom-ew.top
if cw>1 and cw<az.CLEAR_STILL and bK(q)then
cv(q,cw,q.unit or 200)
moved=true
break
end
end
end
end
if not moved then break end
end
end
G.overlap_fn=a_
function G.check_squish(L,from,to)
for i=from,to do
local p=L.pieces[i]
if p.solid~=false and not p.hz then
local a=ag(L,p)
local aI=a.bottom>1 and a.bottom<az.CLEAR_STILL
for j=1,#L.pieces do
local q=L.pieces[j]
if j~=i and q.solid~=false and not q.hz and(p.group==nil or p.group~=q.group)then
local b=ag(L,q)
local clear=az.CLEAR_STILL
if a_(a,b,10)then
if aI and b.top>=a.bottom-2 and b.bottom<a.bottom then aI=false end
local cy=a.bottom-b.top
local cz=b.bottom-a.top
if(cy>1 and cy<clear)or(cz>1 and cz<clear)then
return false,"squish",i,j
end
if(a.round or b.round)and cy<-1 and cz<-1 then
return false,"sweep",i,j
end
end
end
end
if aI then return false,"floor",i end
end
end
return true
end
local function cN(a,b)return math.min(a.top,b.top)-math.max(a.bottom,b.bottom)end
function G.intersect(a,b)return G.overlap_fn(a,b,-3)and cN(a,b)>3 end
function G.touching(a,b)
if G.intersect(a,b)then return false end
return G.overlap_fn(a,b,3)and cN(a,b)>=-3
end
function G.check_clean(L,from,to)
for i=from,to do
local p=L.pieces[i]
if p.own and not p.hz and not p.streak then
local a=ag(L,p)
for j=1,#L.pieces do
local q=L.pieces[j]
if j~=i and q.own and not q.hz and not q.streak
and not(p.group~=nil and p.group==q.group and(p.attach or q.attach))then
if G.intersect(a,ag(L,q))then return false,"overlap",i,j end
end
end
for _,j in ipairs(p.touch or{})do
if L.pieces[j]==nil or not G.touching(a,ag(L,L.pieces[j]))then return false,"joint",i,j end
end
end
end
return true
end
function G.swing_ok(a,b)
local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)-a.r-b.r
return d<2*520-200 and math.abs(b.top-a.top)<=120
end
function G.validate(L)
local faults={}
for i,z in ipairs(L.zones)do
local ok,why=G.check_zone(L,z)
if not ok then faults[#faults+1]=string.format("zone %.0f (sec %.0f %s): %s",i,z.sec,z.kind or"",why)end
if i>1 then
for _,fE in ipairs({1,-1})do
local fF,ey=G.check_move(L,L.zones[i-1],z,fE)
if not fF and not(z.swing and G.swing_ok(L.zones[i-1],z))then
faults[#faults+1]=string.format("move %.0f->%.0f (sec %.0f %s): %s %s",i-1,i,z.sec,z.kind or"",
ey,tostring(G.lastMove))
break
end
end
end
end
local ok,why,a,b=G.check_squish(L,1,#L.pieces)
if ok and L.style~=nil then ok,why,a,b=G.check_clean(L,1,#L.pieces)end
if not ok then
local pa,pb=L.pieces[a],b and L.pieces[b]
faults[#faults+1]=string.format("pieces %s(%s sec %s top %.0f)/%s(%s sec %s top %.0f): %s",tostring(a),
tostring(pa and pa.geo or pa and pa.model),tostring(pa and pa.section),pa and pa.top or 0,tostring(b),
tostring(pb and pb.geo or pb and pb.model),tostring(pb and pb.section),pb and pb.top or 0,why)
end
return#faults==0,faults
end
function G.classic_zones(L)
if L.zones~=nil then return L.zones end
local aD={}
L.zones,L.hazards,L.gusts=aD,{},{}
local aC=false
for i,p in ipairs(L.pieces)do
local kind=L.kinds[p.section]or"crown"
if p.filler or(p.lane or 0)~=0 then goto continue end
if p.board and kind=="gap"and not p.cp and p.top<(L.sections[p.section].base or 0)then
aC=true
goto continue
end
do
local ez=p.board and 400*p.sx or(p.model==E_MODEL_METAL_BOX and math.min(p.sx,p.sz)*K.METAL
or p.sx*K.CRATE)
local z={x=p.x,z=p.z,top=p.top,r=math.max(az.HOLD,ez/2-30),piece=i,sec=p.section,
kind=kind}
if p.motion==(OF.spawner and OF.spawner.STAGE_LIFT)then z.lift={range=500,per=300}end
if aC then z.swing,aC=true,false end
if kind=="ledge"and not p.board then z.climb=true end
if kind=="beam"and p.model==E_MODEL_METAL_BOX then
local yaw=p.yaw*math.pi/32768
local half=p.sz*K.METAL/2-70
local w=math.max(az.HOLD,p.sx*K.METAL/2)
aD[#aD+1]={x=p.x-math.sin(yaw)*half,z=p.z-math.cos(yaw)*half,top=p.top,
r=w,piece=i,sec=p.section,kind=kind}
z={x=p.x+math.sin(yaw)*half,z=p.z+math.cos(yaw)*half,top=p.top,r=w,piece=i,
sec=p.section,kind=kind,mv="walk"}
end
aD[#aD+1]=z
end
::continue::
end
return aD
end
function G.layout_style(f,id)
local dn=G.STYLES[id]
local gI=f.rad
local w=f.lanes or 1
local big=({1,1.25,1.5})[w]or 1
local fG=OF.rng.new("twstyle:"..id,f.seed or 1)
local L={pieces={},cps={},sections={},kinds={},n=f.n,zones={},hazards={},gusts={},
style=id,stats={sections=0,redraws=0,safe=0,steps=0,unfixed=0,faults={}}}
local a,h,bl=0.0,0,0
local J=0
local bV=dn.look
local pick,k=nil,0
local function cb(_)return gI end
local function aj(dY)
a=a+dY/gI
return f.x+math.sin(a)*gI,f.z+math.cos(a)*gI,a
end
local function P(at)return X(math.cos(at),-math.sin(at))end
local function piece(p)
p.section=bl
L.pieces[#L.pieces+1]=p
return#L.pieces,p
end
local function block(key,x,z,top,wide,cA,long,yaw,dZ)
local p={own=true,geo=G.geo_of(bV[key]or key),solid=true,
x=x,y=f.y+top-cA,z=z,w=wide,hgt=cA,len=long,
sx=wide/200,sy=cA/200,sz=long/200,yaw=math.floor(yaw)%65536,top=top}
for kk,v in pairs(dZ or{})do p[kk]=v end
return piece(p)
end
local function R(x,z,top,r,g4,d_)
local zz={x=x,z=z,top=top,r=r,piece=g4,sec=bl,kind=L.kinds[bl]}
for g5,v in pairs(d_ or{})do zz[g5]=v end
L.zones[#L.zones+1]=zz
return zz
end
local function bn(al,model,scale,d0)
al.cx=al.px or(al.ax+al.bx)/2
al.cz=al.pz or(al.az+al.bz)/2
al.reach=(al.r or math.sqrt((al.bx-al.ax)^2+(al.bz-al.az)^2)/2)+al.rad+60
L.hazards[#L.hazards+1]=al
local p={own=true,model=model,solid=false,hz=al,x=al.cx,y=f.y+(al.py or al.y),
z=al.cz,sx=scale,sy=scale,sz=scale,yaw=0,top=al.py or al.y}
for g6,v in pairs(d0 or{})do p[g6]=v end
return piece(p)
end
local function O(key,x,z,top,wide,long,yaw,bo,d1)
bo=bo or 200
if top-bo<az.CLEAR_STILL+40 then bo=top+20 end
return block(key,x,z,top,wide,bo,long,yaw,d1)
end
local function bW(fH,dp)
local fI,z0=aj(J+fH)
local g7,g8=aj(2*cb(a)*math.asin(math.min(1,dp/(2*cb(a)))))
local ux,uz=(g7-fI)/dp,(g8-z0)/dp
local n=math.sqrt(ux*ux+uz*uz)
ux,uz=ux/n,uz/n
J=0
return function(d,o)return fI+ux*d+uz*o,z0+uz*d-ux*o end,X(ux,uz)
end
local function c7(at,yaw,fJ,wide,segs)
local sl=fJ/segs
local first=nil
for s=0,segs-1 do
local g9,ha=at(sl*(s+0.5),0)
local i=O(s%2==0 and"walk"or"trim",g9,ha,h,wide,sl,yaw,160)
if first~=nil then L.pieces[i].touch={i-1}end
first=first or i
end
return first,sl
end
local function rest(fK,up,size)
size=size or 340
up=math.min(140,up+60)
local x,z,at=aj(J+fK+size/2)
local i=O("step",x,z,h+up,size,size,P(at),220)
h=h+up
R(x,z,h,size/2-40,i)
J=size/2
end
local function count(lo,hi)return math.floor(lo+(hi-lo)*k+0.5)end
local c8={}
function c8.steps()
for j=1,4 do
local x,z,at=aj(J+pick(110,150)+150)
local i=O("step",x,z,h+140,300*big,300,P(at),240)
h=h+140
R(x,z,h,110,i)
J=150
end
end
function c8.diamonds()
local s=pick(240,200)
local half=s*0.707*big
for j=1,count(4,6)do
local x,z,at=aj(J+pick(130,210)+half)
local up=pick(50,130)
local i=O(j%2==0 and"accent"or"step",x,z,h+up,s*big,s*big,
P(at)+0x2000,260)
h=h+up
R(x,z,h,s/2*big-25,i)
J=half
end
rest(pick(140,200),50)
end
function c8.conveyor()
for j=1,count(2,3)do
local long=pick(420,540)
local xm,zm,hb=aj(J+pick(130,190)+long/2)
local up=pick(30,90)
local back=pick(5,10)
local yaw=P(hb)
local i,p=O("belt",xm,zm,h+up,260*big,long,(yaw+0x8000)%65536,180)
h=h+up
local by=p.yaw*math.pi/32768
p.belt={x=math.sin(by)*back,z=math.cos(by)*back}
local tx,tz=-math.sin(by),-math.cos(by)
R(xm-tx*(long/2-90),zm-tz*(long/2-90),h,85*big,i)
R(xm+tx*(long/2-90),zm+tz*(long/2-90),h,85*big,i,{mv="walk",against=back})
J=long/2
end
rest(pick(140,190),50)
end
function c8.sinkers()
if h<640 then rest(150,140)end
local s=pick(260,210)*big
local d2=pick(100,150)
for j=1,count(4,6)do
local x,z,at=aj(J+pick(120,200)+s/2)
local up=pick(0,50)
local i=block(j%2==0 and"accent"or"trim",x,z,h+up,s,160,s,P(at),
{mot={k="sink",depth=d2,down=pick(3,5),up=2}})
h=h+up
R(x,z,h,s/2-30,i)
J=s/2
end
rest(pick(140,190),50)
end
function c8.seesaw()
local amp=pick(8,13)*182
local per=pick(230,170)
for j=1,count(3,4)do
local long=pick(540,460)
local x,z,at=aj(J+pick(110,170)+long/2)
local up=pick(20,70)
local i=block(j%2==0 and"accent"or"walk",x,z,h+up,230*big,50,long,P(at),
{mot={k="tilt",amp=amp,per=per,ph=(j%2)*per/2}})
h=h+up
local hc=R(0,0,h,85,i,{lz=-(long/2-100)})
local hd=R(0,0,h,85,i,{lz=long/2-100,mv="walk"})
for _,eA in ipairs({hc,hd})do
local zx,_,fL=G.zone_at(L,eA,0,false,1)
eA.x,eA.z=zx,fL
end
J=long/2
end
rest(pick(130,170),40)
end
function c8.sweeper()
local rd=pick(240,290)
local x,z,at=aj(J+pick(140,170)+150+rd)
local yaw=P(at)
local fM,fN=math.sin(yaw*math.pi/32768),math.cos(yaw*math.pi/32768)
local base=h
local dq="sw"..bl.."."..#L.pieces
local dr=block("walk",x,z,base,2*rd,120,2*rd,yaw,{group=dq})
local hub=block("trim",x,z,base+300,100,300,100,yaw,{group=dq,touch={dr}})
local per=pick(150,110)*2
local cc=rd-15
local fO={k="flame",px=x,pz=z,py=base+35,r=cc,a0=0,dir=1,per=per,ph=0}
piece({own=true,geo=G.geo_of(bV.accent),solid=false,group=dq,attach=true,
rod={px=x,pz=z,hz=fO},x=x,y=f.y+base,z=z,sx=80/200,sy=70/200,
sz=cc/200,yaw=0,top=base+70,w=80,hgt=70,len=cc})
for _,rr in ipairs({90,(cc+90)/2,cc-30})do
L.hazards[#L.hazards+1]={k="flame",px=x,pz=z,py=base+35,r=rr,a0=0,dir=1,
per=per,ph=0,rad=45,cx=x,cz=z,reach=rr+120}
end
local o=115
local function cO(dt)
local lx=x+fM*dt*(rd+75)+fN*o
local fP=z+fN*dt*(rd+75)-fM*o
return block("step",lx,fP,base,150,120,150,yaw,{touch={dr}}),lx,fP
end
local l1,fQ,fR=cO(-1)
R(fQ,fR,base,60,l1)
local l2,fS,fT=cO(1)
R(fS,fT,base,60,l2,{mv="walk"})
h=base
J=rd+150
rest(pick(140,180),40)
end
function c8.bridge()
local bX=count(2,3)
local a0=pick(300,420)
local aE=150
local total=bX*a0+(bX+1)*aE
local at,yaw=bW(pick(140,180),total)
local he=pick(100,70)*(w>1 and 1.3 or 1)
local bf,ad=nil,h
for j=0,bX do
local d3,d4=at(aE/2+j*(aE+a0),0)
local top=j==0 and h or(ad+pick(0,60))
if j>0 then
local fU,fV=at(aE+(j-1)*(aE+a0)+a0/2,0)
local hf=block("walk",fU,fV,ad,he,60,a0,yaw,{touch={bf}})
if dn.gusts then
local g={x=fU,z=fV,y0=ad-20,y1=ad+260,hl=a0/2-30,hw=240,
per=pick(260,200),on=pick(45,60),warn=30,ph=pick(0,150),
push=pick(10,14)*((j%2==0)and 1 or-1)}
g.tx,g.tz=math.sin(yaw*math.pi/32768),math.cos(yaw*math.pi/32768)
g.rx,g.rz=g.tz,-g.tx
L.gusts[#L.gusts+1]=g
for s=1,6 do
piece({own=true,model=E_MODEL_MIST or E_MODEL_SMOKE,solid=false,billboard=true,
streak={g=#L.gusts,s=s},x=g.x,y=f.y+g.y0,z=g.z,sx=1.6,
sy=1.6,sz=1.6,yaw=0,top=ad})
end
end
local ii=O("post",d3,d4,top,aE,aE,yaw,220)
L.pieces[hf].touch[2]=ii
R(d3,d4,top,60,ii,{mv="walk"})
bf,ad=ii,top
else
bf=O("post",d3,d4,top,aE,aE,yaw,220)
R(d3,d4,top,60,bf)
end
end
h=ad
J=aE/2
rest(pick(140,180),50)
end
function c8.firebar()
local nf=3+(k>0.5 and 1 or 0)
local rb=30+nf*50
local per=pick(300,230)
local wide=300*big
local cP=rb+38+37+45+15
local cd=140+4*cP
local at,yaw=bW(pick(140,180),cd)
local first=c7(at,yaw,cd,wide,math.max(2,math.floor(cd/300+0.5)))
local token="ww"..#L.pieces
local du=110*big
local hg,hh=at(70,du)
R(hg,hh,h,60,token)
for b,pd in ipairs({70+cP,70+3*cP})do
local px,pz=at(pd,0)
local ec="fb"..bl.."."..b
local fW=first+math.floor(pd/(cd/math.max(2,math.floor(cd/300+0.5))))
local hj=block("post",px,pz,h+200,60,200,60,yaw,{group=ec,touch={fW}})
local ph=b==1 and 0 or pick(30,per-30)
local dir=b==1 and 1 or-1
for q=1,nf do
L.hazards[#L.hazards+1]={k="flame",px=px,pz=pz,py=h+70,r=30+q*50,a0=0,
dir=dir,per=per,ph=ph,rad=38,cx=px,cz=pz,reach=30+q*50+38+60}
end
local cQ=rb+20
piece({own=true,geo=G.geo_of(bV.post),solid=false,group=ec,attach=true,
rod={px=px,pz=pz,hz={k="flame",px=px,pz=pz,py=h+70,r=cQ,a0=0,
dir=dir,per=per,ph=ph}},x=px,y=f.y+h+64,z=pz,sx=22/200,sy=20/200,
sz=cQ/200,yaw=0,top=h+84,w=22,hgt=20,len=cQ})
local fk=0
for r=46,cQ,19 do
fk=fk+1
piece({own=true,model=E_MODEL_RED_FLAME,solid=false,billboard=true,frame=fk,
hz={k="flame",px=px,pz=pz,py=h+92,r=r,a0=0,dir=dir,per=per,
ph=ph,rad=0},x=px,y=f.y+h+92,z=pz,sx=1.35,sy=1.35,
sz=1.35,yaw=0,top=h+92})
end
local kx,kz=at(pd+cP,du)
R(kx,kz,h,60,token,{mv="walk"})
end
J=0
rest(pick(140,180),60)
end
local function bL(kind)
local bg=count(2,3)
local bp=pick(440,400)
local wide=(kind=="amps"and 220 or 300)*big
local ed=100+bg*bp
local at,yaw=bW(pick(140,180),ed)
local first=nil
for j=1,bg do
local fX=j==1 and 0 or(50+(j-1)*bp)
local fY=j==bg and ed or(50+j*bp)
local hk,hl=at((fX+fY)/2,0)
local i=O(j%2==1 and"walk"or"trim",hk,hl,h,wide,fY-fX,yaw,160)
if first~=nil then L.pieces[i].touch={i-1}end
first=first or i
end
local token="ww"..#L.pieces
local sx,sz=at(50,0)
R(sx,sz,h,60,token)
for j=1,bg do
local eB=50+(j-0.5)*bp
local aM=wide/2+pick(260,220)+(kind=="amps"and 0 or 200)
local fZ,f_=at(eB,-aM)
local f0,f1=at(eB,aM)
if kind=="amps"then
local speed=pick(7,10)
local per=math.floor(4*aM/speed)
bn({k="amp",ax=fZ,az=f_,bx=f0,bz=f1,y=h+90,per=per,ph=pick(0,per-1),
rad=75},E_MODEL_AMP,1.0,{face=true})
local hm,hn=at(eB,0)
block("post",hm,hn,h+12,22,12,2*aM+80,yaw+0x4000,{touch={first+j-1}})
else
local cR=pick(70,85)
local per=pick(240,190)
local f2={k="roll",ax=fZ,az=f_,bx=f0,bz=f1,y=h+cR,per=per,
ph=pick(0,per-1),rad=cR}
if dn.ball=="ice"then
bn(f2,nil,cR/100,{geo="of_blk_"..bV.accent.."_geo",tumble=true})
else
bn(f2,E_MODEL_BOWLING_BALL,cR/140,{tumble=true})
end
end
local ho,hp=at(50+j*bp,0)
R(ho,hp,h,60,token,{mv="walk"})
end
J=0
rest(pick(140,180),60)
end
function c8.amps()bL("amps")end
function c8.rollers()bL("rollers")end
for i=1,f.n do
L.kinds[i]=i==1 and"steps"or dn.deck[(i-2)%#dn.deck+1]
end
local function mark()
return{a=a,h=h,last=J,p=#L.pieces,z=#L.zones,hz=#L.hazards,g=#L.gusts}
end
local function back(m)
a,h,J=m.a,m.h,m.last
for i=#L.pieces,m.p+1,-1 do L.pieces[i]=nil end
for i=#L.zones,m.z+1,-1 do L.zones[i]=nil end
for i=#L.hazards,m.hz+1,-1 do L.hazards[i]=nil end
for i=#L.gusts,m.g+1,-1 do L.gusts[i]=nil end
end
local function check(m)
for i=m.z+1,#L.zones do
local ok,why=G.check_zone(L,L.zones[i])
if not ok then return false,"zone "..tostring(why)end
if i>=2 then
for _,f3 in ipairs({1,-1})do
local f4,eC=G.check_move(L,L.zones[i-1],L.zones[i],f3)
if not f4 then return false,"move "..tostring(eC)end
end
end
end
for i=2,m.z do
local zi=L.zones[i]
local dv=false
for q=m.hz+1,#L.hazards do
local dw=L.hazards[q]
if math.abs((dw.py or dw.y)-zi.top)<700 and(dw.cx-zi.x)^2+(dw.cz-zi.z)^2<(dw.reach+900)^2 then
dv=true
end
end
for q=m.g+1,#L.gusts do
local g=L.gusts[q]
if math.abs(g.y0-zi.top)<700 and(g.x-zi.x)^2+(g.z-zi.z)^2<(g.hl+g.hw+900)^2 then
dv=true
end
end
if dv then
if not G.check_zone(L,zi)then return false,"zone below"end
for _,f5 in ipairs({1,-1})do
if not G.check_move(L,L.zones[i-1],zi,f5)then return false,"move below"end
end
end
end
local ok,why,i1,j1=G.check_squish(L,m.p+1,#L.pieces)
if ok then ok,why,i1,j1=G.check_clean(L,m.p+1,#L.pieces)end
if not ok then
local p1,q1=L.pieces[i1],j1 and L.pieces[j1]
return false,string.format("%s %s/%s (sec %s/%s top %.0f/%.0f)",why,
tostring(p1 and(p1.geo or"m"):sub(8,14)),tostring(q1 and(q1.geo or"m"):sub(8,14)),
tostring(p1 and p1.section),tostring(q1 and q1.section),p1 and p1.top or 0,q1 and q1.top or 0)
end
return true
end
local function ce(hq)return hq end
local function drawn(f6,hr)
local u=math.min(1,k*0.7+fG:float()*0.3)
return math.floor(f6+(hr-f6)*u+0.5)
end
local bh=8
for i,kind in ipairs(L.kinds)do
bl=i
k=(i-1)/math.max(1,f.n-1)
L.sections[i]={kind=kind,base=h}
local m=mark()
local done=false
for try=1,bh do
pick=try==bh and ce or drawn
if try==bh then L.stats.safe=L.stats.safe+1 end
c8[kind]()
local ok,why=check(m)
if ok then done=true break end
if#L.stats.faults<40 then L.stats.faults[#L.stats.faults+1]=kind..": "..tostring(why)end
back(m)
if try<bh then L.stats.redraws=L.stats.redraws+1 end
end
if not done then
L.stats.steps=L.stats.steps+1
L.kinds[i]="steps"
L.sections[i].kind="steps"
local fixed=false
for more=1,30 do
pick=drawn
aj((more%10)*150)
for _=1,math.floor(more/10)do rest(150,140)end
c8.steps()
if check(m)then fixed=true break end
back(m)
end
if not fixed then
pick=ce
c8.steps()
L.stats.unfixed=L.stats.unfixed+1
end
end
L.stats.sections=L.stats.sections+1
L.sections[i].top=h
if f.cps and i%K.CP_EVERY==0 and i<f.n then
local x,z,at,pi
local m2=mark()
for more=0,12 do
back(m2)
for _=1,more do rest(150,120)end
local ps=700*math.min(big,1.1)
x,z,at=aj(J+160+ps/2)
pi=O("pad",x,z,h+120,ps,ps,P(at),140)
R(x,z,h+120,ps/2-100,pi,{cp=true})
if check(m2)then break end
if more==12 then L.stats.unfixed=L.stats.unfixed+1 end
end
L.pieces[pi].cp=#L.cps+1
h=h+120
L.cps[#L.cps+1]={x=x,y=f.y+h,z=z,a=at,yaw=P(at),piece=pi,section=i}
J=700*math.min(big,1.1)*0.66
end
end
bl=f.n+1
local x,z,at,eD
local f7=mark()
for more=0,12 do
back(f7)
for _=1,more do rest(150,120)end
local d5=800*math.min(big,1.1)
x,z,at=aj(J+160+d5/2)
eD=O("crown",x,z,h+120,d5,d5,P(at),140)
R(x,z,h+120,d5/2-120,eD,{crown=true})
if check(f7)then break end
if more==12 then L.stats.unfixed=L.stats.unfixed+1 end
end
L.pieces[eD].crownPad=true
h=h+120
L.crown={x=x,y=f.y+h+160,z=z}
L.tall=h
L.startA=0
return L
end
function G.spot(f,eE,k,cB)
local L=G.layout(f)
if L==nil then return f.x,f.y,f.z,0 end
local c=eE~=nil and eE>0 and L.cps[eE]or nil
if c==nil then
local a=L.startA-0.05-(k-1)*0.2
local d=f.rad-520-(cB-1)*150
local x,z=f.x+math.sin(a)*d,f.z+math.cos(a)*d
local first=L.pieces[1]
return x,f.y+10,z,X(first.x-x,first.z-z)
end
local f8,f9=math.cos(c.a),-math.sin(c.a)
local hs,ht=math.sin(c.a),math.cos(c.a)
local bi,out
if G.chain_count()<=4 then
bi=((k-1)-1.5)*200
out=((cB-1)-1.5)*110
else
local col,row=(k-1)%4,math.floor((k-1)/4)
bi=(col-1.5)*230
out=(row-0.5)*380+((cB-1)-1)*110
end
return c.x+f8*bi+hs*out,c.y+10,c.z+f9*bi+ht*out,X(f8,f9)
end
local eF="breakable_box_seg8_collision_08012D70"
G.sink={}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function aN()
return math.floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
end
local function aO(o)
local L=G.liveL
if L==nil or o==nil then return nil end
return L.pieces[math.floor(tonumber(o.oBehParams)or 0)]
end
local function bY(o)
local p=aO(o)
if p==nil then return end
if p.solid then
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[eF]or nil
end
o.oCollisionDistance=2600
o.oDrawingDistance=30000
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
o.oFaceAnglePitch,o.oMoveAnglePitch=p.pitch or 0,p.pitch or 0
if p.billboard then OF.util.optional("obj_set_billboard",nil,o)end
if p.model==E_MODEL_AMP and gObjectAnimations~=nil and gObjectAnimations.amp_seg8_anims_08004034~=nil then
o.oAnimations=gObjectAnimations.amp_seg8_anims_08004034
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)
end
end
local function cf(p,top)
for i=0,(MAX_PLAYERS or 16)-1 do
local m,ga=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and ga~=nil and ga.connected and m.pos~=nil and not OF.chain.air(m)then
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
if math.abs(m.pos.y-top)<24 and dx*dx+dz*dz<(p.w/2+20)^2 then return true end
end
end
return false
end
local function bZ(o)
local p=aO(o)
if p==nil then return end
local t=aN()
o.oAngleVelYaw,o.oAngleVelPitch,o.oVelX,o.oVelY,o.oVelZ=0,0,0,0,0
local f=G.liveF
local eG=f~=nil and f.y or 0
if p.hz~=nil then
local x,y,z=G.hz_at(p.hz,t)
y=y+eG
if p.hz.k=="roll"and p.geo~=nil then y=y-p.hz.rad end
if p.face or p.tumble then
local eH,_,eI=G.hz_at(p.hz,t+1)
local yaw=X(eH-x,eI-z)
if p.face then yaw=X(x-eH,z-eI)end
if math.abs(eH-x)+math.abs(eI-z)>0.01 then o.oFaceAngleYaw=yaw end
if p.tumble then
local s=math.sqrt((x-p.hz.ax)^2+(z-p.hz.az)^2)
o.oFaceAnglePitch=math.floor(s/p.hz.rad*32768/math.pi)%65536
end
end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if p.billboard then o.oAnimState=(math.floor(t/2)+(p.frame or 0)*3)%8 end
return
end
if p.rod~=nil then
local gb,_,gc=G.hz_at(p.rod.hz,t)
o.oPosX,o.oPosZ=(p.rod.px+gb)/2,(p.rod.pz+gc)/2
local yaw=X(gb-p.rod.px,gc-p.rod.pz)
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
return
end
if p.streak~=nil then
local g=G.liveL.gusts[p.streak.g]
local gd=g~=nil and G.gust_state(g,t)or 0
if gd==0 then
OF.util.optional("cur_obj_hide",nil)
return
end
OF.util.optional("cur_obj_unhide",nil)
local u=((t+g.ph)%g.per)/g.on
if gd==1 then u=(((t+g.ph)%g.per)-(g.per-g.warn))/g.warn*0.3 end
local k=p.streak.s
local cS=((k-3.5)/3)*g.hl
local across=(-1+2*((u+k*0.17)%1))*g.hw*(g.push>0 and 1 or-1)
o.oPosX=g.x+g.tx*cS+g.rx*across
o.oPosZ=g.z+g.tz*cS+g.rz*across
o.oPosY=eG+g.y0+60+(k%3)*55
return
end
local m=p.mot
if m~=nil and(m.k=="tilt"or m.k=="spin")then
local _,_,_,yaw,cT,eJ,dA=G.pose(p,t)
o.oFaceAngleYaw,o.oMoveAngleYaw=math.floor(yaw)%65536,math.floor(yaw)%65536
o.oFaceAnglePitch,o.oMoveAnglePitch=math.floor(cT)%65536,math.floor(cT)%65536
o.oAngleVelYaw,o.oAngleVelPitch=math.floor(eJ+0.5),math.floor(dA+0.5)
elseif m~=nil and m.k=="sink"then
local ee=math.floor(tonumber(o.oBehParams)or 0)
local d=G.sink[ee]or 0
local was=d
if cf(p,eG+p.top-d)then d=math.min(m.depth,d+m.down)else d=math.max(0,d-m.up)end
G.sink[ee]=d
o.oPosY=o.oHomeY-d
o.oVelY=was-d
end
if p.solid and type(load_object_collision_model)=="function"then load_object_collision_model()end
end
G.PIECE_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE,false,bY,bZ,"of tower piece")
local cg={}
local function ch(geo)
local id=cg[geo]
if id==nil then
id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then id=E_MODEL_METAL_BOX end
cg[geo]=id
end
return id
end
local function ci(p,index)
if G.PIECE_BHV==nil then return nil end
local model=p.geo~=nil and ch(p.geo)or p.model
if model==nil then return nil end
local o=OF.slots.spawn_non_sync(G.PIECE_BHV,model,p.x,p.y,p.z,function(dB)
dB.oBehParams=index
dB.oMoveAngleYaw,dB.oFaceAngleYaw=p.yaw or 0,p.yaw or 0
end)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,p.sx or 1,p.sy or 1,p.sz or 1)
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.shadowInvisible=true end
end
return o
end
local function bF(p,index)
if p.own then return ci(p,index)end
local bhv=OF.spawner~=nil and OF.spawner.STAGE or nil
if bhv==nil or p.model==nil then return nil end
local params=((p.motion or 0)%256)*16777216+(p.shape or 0)*65536
local o=OF.slots.spawn_non_sync(bhv,p.model,p.x,p.y,p.z,function(cU)
cU.oBehParams=params
cU.oBehParams2ndByte=p.shape or 0
cU.oMoveAngleYaw=p.yaw or 0
cU.oFaceAngleYaw=p.yaw or 0
end)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,p.sx or 1,p.sy or 1,p.sz or 1)
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.shadowInvisible=true end
end
return o
end
function G.clear_world()
for _,o in ipairs(built)do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
built,ax={},nil
G.liveL,G.liveF=nil,nil
if OF.util.asks(OF.gamemodes,"hide_token")then
OF.gamemodes.hide_token("twcrown")
for c=1,8 do OF.gamemodes.hide_token("twflag"..c)end
end
end
function G.builtList()return built end
function G.build(f)
if ax==f.key then return#built end
G.clear_world()
local L=G.layout(f)
G.liveL,G.liveF,G.sink=L,f,{}
for i,p in ipairs(L.pieces)do built[i]=bF(p,i)or false end
ax=f.key
return#built
end
local function T(hu)
local li=OF.util.optional("network_local_index_from_global",nil,hu)
if li==nil or li<0 then return nil end
return li
end
local function a1(list)
local parts={}
for k=1,#list do parts[k]=string.format("%.0f.%.0f",list[k][1],list[k][2])end
return table.concat(parts," ")
end
function G.seat_of(dC)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 or dC==nil or dC<0 or dC>15 then return nil end
return tonumber(s:sub(dC+1,dC+1))
end
function G.chain_sizes(n,size)
size=(size==3 or size==4)and size or 2
n=math.max(0,math.floor(n or 0))
if n==0 then return 0,{}end
local count
if size==2 then
count=math.floor(n/2)
elseif size==3 then
count=math.floor((n+1)/3)
else
count=math.ceil(n/4)
end
count=math.max(1,math.min(K.MAX_CHAINS[size],count))
local bM={}
for k=1,count do bM[k]=math.floor(n/count)+(k<=n%count and 1 or 0)end
return count,bM
end
function G.size_now()
return K.CHAIN_SIZE[OF.gamemodes.option_now("size")or"two"]or 2
end
function G.deal(dD,size)
table.sort(dD)
local count=G.chain_sizes(#dD,size)
count=math.max(1,count)
local b_={}
for hv=0,15 do b_[hv+1]="-"end
for i,eK in ipairs(dD)do
if eK>=0 and eK<16 then b_[eK+1]=tostring(((i-1)%count)+1)end
end
return table.concat(b_),count
end
local bN,bd=nil,0
function G.chain_count()
local s=gGlobalSyncTable[K.SEAT_KEY]
local most=0
if type(s)~="string"then return 0 end
if s==bN then return bd end
for k in s:gmatch("%d")do most=math.max(most,tonumber(k))end
bN,bd=s,most
return most
end
local function b0(k)
local hw=G.cp_of(k)
local low=G.chain_heights(k)
return hw*100000+low
end
local function bq(s,ge,k)
return s:sub(1,ge)..(k==nil and"-"or tostring(k))..s:sub(ge+2)
end
function G.seat_arrival(gi)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 or gi==nil or gi<0 or gi>15 then return nil end
if G.seat_of(gi)~=nil then return G.seat_of(gi)end
local count=math.max(1,G.chain_count())
local size=G.size_now()
local cj,few,b1,br,three,a2,aF=math.huge,1,nil,nil,nil,nil,nil
for k=1,count do
local n=#G.members(k)
local b2=b0(k)
if n<cj then cj,few=n,k end
if n==1 and(b1==nil or b2<br)then b1,br=k,b2 end
if n>=3 and three==nil then three=k end
if n==2 and(a2==nil or b2<aF)then a2,aF=k,b2 end
end
local at=few
if size==2 then
if b1~=nil then
at=b1
elseif three==nil then
at=a2 or few
else
local am=nil
for k=1,count do
if#G.members(k)==0 then am=k break end
end
if am==nil and count<K.MAX_CHAINS[2]then am=count+1 end
if am==nil then
at=few
else
local aP,bO=nil,nil
for _,g in ipairs(G.members(three))do
local gf=T(g)
local h=gf~=nil and select(3,G.row_of(gf))or 0
if aP==nil or h<bO then aP,bO=g,h end
end
if aP~=nil then s=bq(s,aP,am)end
local list={}
for k=1,math.max(count,am)do
local hA,dE=G.cp_of(k)
list[k]={hA,dE}
end
list[am][1]=G.cp_of(three)
OF.util.publish(K.CP_KEY,a1(list))
at=am
end
end
end
OF.util.publish(K.SEAT_KEY,bq(s,gi,at))
return at
end
function G.members(k)
local out={}
for gg=0,(MAX_PLAYERS or 16)-1 do
local d6=gNetworkPlayers[gg]
if d6~=nil and d6.connected and G.seat_of(d6.globalIndex)==k
and OF.gamemodes.role(gg)==K.ROLE then
out[#out+1]=d6.globalIndex
end
end
table.sort(out)
return out
end
local ao,bs={},-1
function G.chains()
local now=OF.util.optional("get_global_timer",0)or 0
if bs==now then return ao end
bs=now
ao={}
for k=1,G.chain_count()do
local c=G.members(k)
c.colour=K.COLOURS[k]
c.k=k
ao[k]=c
end
return ao
end
local function cV()return gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or 0 end
function G.my_chain()return G.seat_of(cV())end
function G.names_of(k)
local out={}
for _,hB in ipairs(G.members(k))do
local gh=T(hB)
local gj=gh~=nil and gNetworkPlayers[gh]or nil
if gj~=nil then out[#out+1]=gj.name end
end
return out
end
function G.chain_name(k)
local names=G.names_of(k)
if#names==0 then return OF.lang.t(K.COLOUR_NAMES[k]or"Chain")end
return table.concat(names," & ")
end
local dF,dG,bt=nil,{},{}
function G.cp_of(k)
local s=gGlobalSyncTable[K.CP_KEY]
if type(s)~="string"then return 0,0 end
if s~=dF then
local at,bu={},{}
for hC,n in s:gmatch("(%d+)%.(%d+)")do
at[#at+1],bu[#bu+1]=tonumber(hC),tonumber(n)
end
dF,dG,bt=s,at,bu
end
local gk=dG[k]
if gk==nil then return 0,0 end
return gk,bt[k]
end
function G.row_of(hD)
local row=gPlayerSyncTable[hD]
local text=row~=nil and row[K.ME_KEY]or nil
if type(text)~="string"then return 0,0,0 end
local stood,flags,eM=string.match(text,"^(%d+) (%d+) (%d+)$")
return tonumber(stood)or 0,tonumber(flags)or 0,tonumber(eM)or 0
end
function G.chain_heights(k)
local low,high=nil,0
for _,hE in ipairs(G.members(k))do
local gl=T(hE)
if gl~=nil then
local _,_,eN=G.row_of(gl)
local cW=eN*10
if low==nil or cW<low then low=cW end
if cW>high then high=cW end
end
end
return low or 0,high
end
function G.section_at(f,height)
local L=G.layout(f)
if L==nil then return 0 end
local s=0
for i,gm in ipairs(L.sections)do
if height>=gm.base+40 then s=i end
end
return s
end
local function cC()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=K.ROLE or S.crown then return false end
local f=G.field()
return f~=nil and G.here_ok(f)and G.my_chain()~=nil
end
local source={
chains=function()return G.chains()end,
live=cC,
drawn=function()
local f=G.field()
return f~=nil and G.here_ok(f)and OF.gamemodes.state()~=OF.gamemodes.OFF
and OF.util.round_screen()
end,
length=520,
}
G.source=source
local av=OF.PARTY_ARENAS or{"bowser1","bowser2","bowser3","the_plate"}
G.PLACE_ORDER=av
local mode={
chainRound=true,
key="tethertower",
contract={
syncKeys={"ofM_TwAt","ofM_TwCp","ofM_TwRank","ofM_TwSeat"},
late="play",
death="engine",
leaves=function(_,_)
end,
endStats={"Place","Section","Checkpoint"},
controls={},
rules="Climb the tower chained to your partners - brace to hold them when they fall. The first chain with everybody at the crown wins.",
},
name="Tether Tower",
blurb="chained together, climb a tower - every fall drags the others",
how="You are chained in pairs - or threes or fours, as the host picks.\n"
.."Climb the tower together: a fall drags the others down.\n"
.."Hold Z to brace and hold a falling partner.\n"
.."Hanging, the stick swings you and A lets go.\n"
.."The whole chain on a checkpoint keeps it.\n"
.."First chain with everybody at the crown wins.",
aims={[K.ROLE]="Climb the tower with your chain - all of you to the crown."},
minPlayers=2,
maps=(function()
local list={}
for _,k in ipairs(av)do list[#list+1]=k end
for _,id in ipairs(G.STYLE_ORDER)do list[#list+1]=G.STYLES[id].key end
return list
end)(),
mapCourse={need={"twTower"},also={"twEdge"}},
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=360,
music=SEQ_LEVEL_KOOPA_ROAD,
teams=false,
studio={tint={190,205,230}},
options={
{key="size",name="Chain",
help="how many players one chain links together",
choices={
{key="two",name="pairs",
help="two to a chain, up to eight chains - an odd one out makes one chain of three"},
{key="three",name="three to a chain",help="one in the middle holds both ends - up to five chains"},
{key="four",name="four to a chain",help="the full climb - up to four chains, everybody carries everybody"},
}},
{key="height",name="Tower",
help="how many sections to the crown - the clock grows with it",
choices={
{key="normal",name="ten sections",help="four checkpoints on the way - 6:00"},
{key="short",name="six sections",help="a quick climb - 4:00"},
{key="tall",name="fourteen sections",help="a long way to fall - 8:00"},
}},
{key="checkpoints",name="Checkpoints",
help="where a chain that falls to the floor starts again",
choices={
{key="on",name="on",help="a fall to the floor sends the chain back to its checkpoint"},
{key="off",name="off",help="no checkpoints - a fall is a fall, all the way down"},
}},
},
}
G.mode=mode
function mode.clock_for(eO)return K.CLOCKS[eO or"normal"]or K.CLOCKS.normal end
function mode.setup(players,bP)
local dH={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
if entry.np~=nil then dH[#dH+1]=entry.np.globalIndex end
end
local d7,count=G.deal(dH,G.size_now())
OF.util.publish(K.SEAT_KEY,d7)
local ef={}
for k=1,count do ef[k]={0,0}end
OF.util.publish(K.CP_KEY,a1(ef))
OF.util.publish(K.RANK_KEY,nil)
if bP==nil or tonumber(bP.limit)==nil then
OF.gamemodes.set_round_clock(mode.clock_for(OF.gamemodes.option_now("height")))
end
return true
end
local function b3()
if not OF.util.asks(OF.arena,"find")then return nil end
local np=gNetworkPlayers[0]
if np==nil then return nil end
local aQ=gGlobalSyncTable.ofArenaPlace
if type(aQ)=="string"and G.STYLE_PLACES[aQ]~=nil then
local place=OF.arena.find(aQ)
if place~=nil and place.level==np.currLevelNum and(place.area or 1)==(np.currAreaIndex or 1)then
return aQ
end
end
for _,key in ipairs(av)do
local place=OF.arena.find(key)
if place~=nil and place.level==np.currLevelNum and(place.area or 1)==(np.currAreaIndex or 1)then
return key
end
end
return nil
end
function G.good_seed(key,n,cX,gn,at,gp)
local seed=math.random(1,999999)
for try=1,200 do
local f={key="try"..try..":"..seed,place=key,level=0,area=0,seed=seed,n=n,lanes=cX,
wide=cX>=2,cps=gn,x=at.x,y=at.y,z=at.z,rad=gp}
local L=G.layout(f)
if G.style_of(f)=="classic"then G.classic_zones(L)end
local ok=G.validate(L)
G.seedTries=try
if ok then break end
seed=math.random(1,999999)
end
ae,N=nil,nil
return seed
end
function G.map_spot()
local modes=OF.gamemodes
local here=OF.util.asks(modes,"here_place")and modes.here_place(0)or nil
if here==nil then return nil end
local b4=modes.surveyed(here,"twTower",true)
if b4==nil then return nil end
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(here.level,here.area or 1)or nil
local at={x=b4.x,y=b4.y,z=b4.z,level=here.level,area=here.area}
local edge=modes.surveyed(here,"twEdge",true)
if edge~=nil then
at.reach=math.sqrt((edge.x-at.x)^2+(edge.z-at.z)^2)
elseif OF.util.asks(OF.mgkit,"arena_reach")then
at.reach=OF.mgkit.arena_reach(at)
else
at.reach=K.RADIUS+K.EDGE_KEEP
end
return key or"map",at
end
function mode.pin()
local key,at=G.map_spot()
if key==nil then
key=b3()
at=key~=nil and OF.util.asks(OF.mgkit,"arena_measure")and OF.mgkit.arena_measure()or nil
end
if key==nil or at==nil or at.reach<=0 then
G.noRoom=true
return
end
G.noRoom=false
local gq=gNetworkPlayers[0]
local players=#OF.gamemodes.with_role(K.ROLE)
local dI=math.max(G.chain_count(),(G.chain_sizes(players,G.size_now())))
local cY=dI>=K.THREE_LANES_FROM and 3 or(players>=K.WIDE_FROM and 2 or 1)
local n=K.SECTIONS[OF.gamemodes.option_now("height")or"normal"]or K.SECTIONS.normal
local eg=OF.gamemodes.option_now("checkpoints")=="off"and 0 or 1
local seed=G.good_seed(key,n,cY,eg==1,at,G.fit_radius(at.reach))
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",key,
gq.currLevelNum,gq.currAreaIndex,seed,n,cY,eg,
at.x,at.y,at.z,G.fit_radius(at.reach)))
end
mode.leadPin={
keys=function()return{K.AT_KEY}end,
facts=function()
local eP={noroom=G.noRoom and 1 or nil}
G.noRoom=false
return eP
end,
take=function(f)G.noRoom=f.noroom~=nil end,
}
function mode.rejoin_fresh()
S.best,S.stood,S.crown=0,0,false
end
function mode.on_start()
S.placed,S.best,S.stood,S.crown,S.chainK=false,0,0,false,nil
S.resetSeen,S.cpSeen,S.sent,S.lens={},{},nil,nil
if OF.util.asks(OF.chain,"use")then OF.chain.use(source)end
if OF.mappacks~=nil and type(OF.mappacks.prefetch_rows)=="function"then OF.mappacks.prefetch_rows(G.CHIME_SOUNDS)end
end
function mode.late_join(aR)
OF.gamemodes.set_role(aR,K.ROLE)
local gr=gNetworkPlayers[aR]
if gr~=nil and OF.util.is_host()then G.seat_arrival(gr.globalIndex)end
return K.ROLE
end
mode.seat={
take=function(b5)
local g=OF.gamemodes.global_of(b5)
if g==nil or g<0 or g>15 then return nil end
local k=G.seat_of(g)
local s=gGlobalSyncTable[K.SEAT_KEY]
if OF.util.is_host()and k~=nil and type(s)=="string"and#s==16 then
OF.util.publish(K.SEAT_KEY,s:sub(1,g).."-"..s:sub(g+2))
end
return k
end,
give=function(b6,kept,eQ)
if eQ~="back"then return end
local g=OF.gamemodes.global_of(b6)
local s=gGlobalSyncTable[K.SEAT_KEY]
if g==nil or g<0 or g>15 or type(s)~="string"or#s~=16 then return end
local k=tonumber(kept)
if k~=nil and G.size_now()==2 and#G.members(math.floor(k))>=2 then k=nil end
if k~=nil and k>=1 and k<=math.max(1,G.chain_count())then
OF.util.publish(K.SEAT_KEY,s:sub(1,g)..tostring(math.floor(k))..s:sub(g+2))
else
G.seat_arrival(g)
end
end,
}
local function c9(k)
for i,hF in ipairs(G.members(k))do
if hF==cV()then return i end
end
return 1
end
function G.put_back(f,k)
local gt=G.cp_of(k)
local x,y,z,yaw=G.spot(f,gt,k,c9(k))
local m=gMarioStates[0]
if m~=nil then
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if OF.act.of(m)==OF.chain.HANG or OF.act.of(m)==OF.chain.DRAG then set_mario_action(m,ACT_IDLE,0)end
end
if OF.util.asks(OF.mgkit,"snap")then
OF.mgkit.snap(x,y,z,yaw*math.pi/32768)
else
OF.net.snap_to(x,y,z,yaw)
end
if OF.util.asks(OF.chain,"hush")then OF.chain.hush(K.RESET_HUSH)end
S.stood=gt
end
local function cD(f)
if S.placed then return end
local k=G.my_chain()
if k==nil then return end
S.placed=true
G.put_back(f,k)
end
function mode.scenery()
S.frame=S.frame+1
local f=G.field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or not G.here_ok(f)
or not OF.util.round_screen()then
G.clear_world()
return
end
G.build(f)
if OF.util.asks(OF.chain,"use")and not OF.chain.active()then OF.chain.use(source)end
local L=G.layout(f)
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and OF.gamemodes.role(0)==K.ROLE then cD(f)end
OF.gamemodes.show_token("twcrown",E_MODEL_STAR,L.crown,0x700)
G.flags(f,L)
end
local ap=nil
function G.flags(f,L)
if ap==nil then
ap=OF.util.optional("smlua_model_util_get_id",nil,"of_ckflag_geo")or false
end
if not ap then return end
local k=G.my_chain()
local mine=k~=nil and G.cp_of(k)or 0
local now=OF.util.optional("get_global_timer",0)or 0
for c,cE in ipairs(L.cps)do
local hG,hH=math.sin(cE.a),math.cos(cE.a)
local at={x=cE.x+hG*300,y=cE.y,z=cE.z+hH*300}
local token=OF.gamemodes.show_token("twflag"..c,ap,at,nil)
if token~=nil then
token.oFaceAngleYaw,token.oMoveAngleYaw=cE.yaw,cE.yaw
local dJ=S.cpSeen[c]~=nil and(now-S.cpSeen[c])or nil
if c<=mine and dJ==nil then S.cpSeen[c]=now-100 dJ=100 end
local case=0
if c<=mine and OF.util.asks(OF.forge,"flag_case")then case=OF.forge.flag_case(dJ,c)end
token.oAnimState=case
end
end
end
local function a3(m,L)
if m==nil or OF.chain.air(m)or m.floor==nil then return 0 end
local eh=m.floor.object
if eh==nil then return 0 end
for c,hI in ipairs(L.cps)do
if built[hI.piece]==eh then return c end
end
return 0
end
local function eR(f,m)
if OF.chain.air(m)then return false end
if m.pos.y<f.y+60 then return true end
local L=G.layout(f)
local c=L~=nil and S.cpMine~=nil and S.cpMine>0 and L.cps[S.cpMine]or nil
return c~=nil and m.pos.y<c.y-K.BELOW_CP
end
local function b7(f,m)
local flags=0
if eR(f,m)then flags=flags+1 end
if S.crown then flags=flags+2 end
local eS=math.max(0,math.floor((m.pos.y-f.y)/10))
local text=string.format("%.0f %.0f %.0f",S.stood,flags,eS)
if text==S.sent then return end
if S.sent~=nil and S.frame-S.rowAt<K.ROW_EVERY and text:match("^%d+ %d+")==S.sent:match("^%d+ %d+")then
return
end
S.sent,S.rowAt=text,S.frame
OF.util.publish_row(0,"ofTwMe",text)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
G.lens_off()
return
end
local f=G.field()
local m=gMarioStates[0]
local k=G.my_chain()
if f==nil or m==nil or m.pos==nil or not G.here_ok(f)or OF.gamemodes.role(0)~=K.ROLE or k==nil then
G.lens_off()
return
end
local L=G.layout(f)
if S.chainK~=nil and S.chainK~=k and S.placed then
S.resetSeen[k]=select(2,G.cp_of(k))
S.cpMine=G.cp_of(k)
G.put_back(f,k)
end
S.chainK=k
local da,bw=G.cp_of(k)
if S.resetSeen[k]==nil then S.resetSeen[k]=bw end
if bw~=S.resetSeen[k]then
S.resetSeen[k]=bw
G.put_back(f,k)
OF.gamemodes.cue("bad")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("BACK TO THE CHECKPOINT"),
OF.lang.t("your chain fell below it"),{quiet=true})
end
end
S.cpMine=S.cpMine or 0
if da>S.cpMine then
S.cpMine=da
local now=OF.util.optional("get_global_timer",0)or 0
S.cpSeen[da]=now
G.chime(m)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("CHECKPOINT"),
OF.lang.fill("@ of @ - the chain starts here now",tostring(da),tostring(#L.cps)))
end
elseif da<S.cpMine then
S.cpMine=da
end
if m.pos.y<f.y-K.VOID then
G.put_back(f,k)
end
local on=a3(m,L)
if on>S.stood then S.stood=on end
if not S.crown then
local c=L.crown
if(m.pos.x-c.x)^2+(m.pos.z-c.z)^2+(m.pos.y+80-c.y)^2<K.CROWN_REACH^2 then
S.crown=true
OF.util.publish_row(0,"ofScore",f.n+1)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("TOP"),OF.lang.t("wait here for your chain"),{quiet=true})
end
end
end
if not OF.chain.air(m)and not S.crown then
local dK=G.section_at(f,m.pos.y-f.y)
if dK>S.best then
S.best=dK
OF.util.publish_row(0,"ofScore",dK)
end
end
S.inGust=false
if L.style~=nil then G.styled_touch(m,f,L)end
b7(f,m)
G.lens(m,f)
end
G.CHIME_SOUNDS={"sound/of_ckflag.aiff"}
function G.chime(m)
local mp=OF.mappacks
if m~=nil and m.pos~=nil and mp~=nil and type(mp.play)=="function"
and mp.play(G.CHIME_SOUNDS[1],{x=m.pos.x,y=m.pos.y,z=m.pos.z},1)then
return
end
OF.gamemodes.cue("good")
end
G.KNOCK_GAP=24
function G.styled_touch(m,f,L)
if L.hazards==nil or#L.hazards==0 and#L.gusts==0 and L.style==nil then return end
local t=aN()
local my=m.pos.y-f.y
S.knockIn=math.max(0,(S.knockIn or 0)-1)
if S.knockIn==0 then
for _,cl in ipairs(L.hazards)do
if not cl.ghost and(cl.cx-m.pos.x)^2+(cl.cz-m.pos.z)^2<(cl.reach+100)^2 then
local hJ,d8,gu=G.hz_at(cl,t)
local dx,dz=m.pos.x-hJ,m.pos.z-gu
local dy=0
if d8<my then dy=my-d8 elseif d8>my+160 then dy=d8-my-160 end
local cZ=cl.rad+37
if dx*dx+dz*dz+dy*dy<cZ*cZ then
S.knockIn=G.KNOCK_GAP
m.faceAngle.y=X(-dx,-dz)
set_mario_action(m,ACT_BACKWARD_AIR_KB or ACT_FREEFALL,0)
m.vel.y,m.forwardVel=30,-32
m.hurtCounter=0
local sound=cl.k=="flame"and SOUND_MARIO_ON_FIRE or(cl.k=="amp"and SOUND_AIR_AMP_BUZZ
or SOUND_ACTION_BOUNCE_OFF_OBJECT)
if OF.util.asks(OF.gamemodes,"round_sound_throttled")then
OF.gamemodes.round_sound_throttled("twhit",10,sound,m.marioObj)
end
G.hits=(G.hits or 0)+1
break
end
end
end
end
local floor=m.floor~=nil and m.floor.object or nil
if floor~=nil and not OF.chain.air(m)then
for i,o in ipairs(built)do
if o==floor then
local p=L.pieces[i]
if p~=nil and p.belt~=nil then
m.pos.x,m.pos.z=m.pos.x+p.belt.x,m.pos.z+p.belt.z
end
break
end
end
end
for _,g in ipairs(L.gusts)do
if G.gust_state(g,t)==2 then
local gv,gw=m.pos.x-g.x,m.pos.z-g.z
if math.abs(gv*g.tx+gw*g.tz)<g.hl+60 and math.abs(gv*g.rx+gw*g.rz)<g.hw+120
and my>g.y0-40 and my<g.y1 then
local dL=OF.util.asks(OF.chain,"braced")and OF.chain.braced(m)
if not dL then
m.pos.x,m.pos.z=m.pos.x+g.rx*g.push,m.pos.z+g.rz*g.push
end
S.inGust=true
end
end
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.util.asks(OF.chain,"before")then OF.chain.before(m)end
end
function G.lens(m,f)
local s=gLakituState
if s==nil or s.pos==nil or s.focus==nil then return G.lens_off()end
if(OF.util.asks(OF.camset,"camera_owned")and OF.camset.camera_owned())
or OF.util.optional("get_first_person_enabled",false)==true
or OF.util.optional("camera_is_frozen",false)==true then
return G.lens_off()
end
local c,i=OF.chain.my_chain()
local wx,wy,wz,bx=m.pos.x*2,m.pos.y*2,m.pos.z*2,2
local bz=0
if c~=nil then
for _,j in ipairs({i-1,i+1})do
local n=OF.chain.body(c[j])
if n~=nil then
wx,wy,wz,bx=wx+n.pos.x,wy+n.pos.y,wz+n.pos.z,bx+1
bz=math.max(bz,math.sqrt((n.pos.x-m.pos.x)^2+(n.pos.y-m.pos.y)^2
+(n.pos.z-m.pos.z)^2))
end
end
end
local want={
fx=(wx/bx-m.pos.x)*K.LENS_FOCUS,fy=(wy/bx-m.pos.y)*K.LENS_FOCUS,
fz=(wz/bx-m.pos.z)*K.LENS_FOCUS,
back=math.min(K.LENS_MOST,bz*K.LENS_SPREAD),
up=OF.chain.view.hanging and K.LENS_HANG_UP or 0,
}
local at=S.lens
if at==nil then
at={fx=0,fy=0,fz=0,back=0,up=0}
S.lens=at
end
for key,v in pairs(want)do at[key]=at[key]+(v-at[key])*K.LENS_EASE end
local fx,fy,fz=s.focus.x+at.fx,s.focus.y+at.fy,s.focus.z+at.fz
local dx,dy,dz=s.pos.x-s.focus.x,s.pos.y-s.focus.y,s.pos.z-s.focus.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<1 then return end
local aq=d+at.back
local db,uy,dc=dx/d,dy/d+at.up,dz/d
local n=math.sqrt(db*db+uy*uy+dc*dc)
db,uy,dc=db/n,uy/n,dc/n
local bQ=OF.util.optional("collision_find_surface_on_ray",nil,fx,fy,fz,db*(aq+60),
uy*(aq+60),dc*(aq+60))
if bQ~=nil and bQ.surface~=nil and bQ.hitPos~=nil then
local hx,gx,gy=bQ.hitPos.x-fx,bQ.hitPos.y-fy,bQ.hitPos.z-fz
aq=math.max(200,math.min(aq,math.sqrt(hx*hx+gx*gx+gy*gy)-60))
end
s.focus.x,s.focus.y,s.focus.z=fx,fy,fz
s.pos.x,s.pos.y,s.pos.z=fx+db*aq,fy+uy*aq,fz+dc*aq
end
function G.lens_off()
S.lens=nil
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.noRoom then
OF.gamemodes.abandon("Tether Tower is played in a round arena.")
return
end
local f=G.field()
if f==nil then return end
local count=G.chain_count()
local list,changed={},false
local now=OF.gamemodes.since_start()
local first,a4=nil,nil
for k=1,count do
local eT,cm=G.cp_of(k)
list[k]={eT,cm}
local a5=G.members(k)
if#a5>0 then
local least,floor,a6,aS=nil,false,0,0
for _,hK in ipairs(a5)do
local eU=T(hK)
if eU~=nil then
local stood,flags=G.row_of(eU)
if least==nil or stood<least then least=stood end
if flags%2==1 then floor=true end
if flags>=2 then
a6=a6+1
local row=gPlayerSyncTable[eU]
aS=math.max(aS,tonumber(row~=nil and row.ofGmTime)or 0)
end
end
end
if least~=nil and least>eT then
list[k][1]=least
changed=true
elseif f.cps and eT>0 and floor and now>=(G.resetAt[k]or-99)+K.RESET_GAP then
list[k][2]=(cm+1)%1000
G.resetAt[k]=now
changed=true
end
if a6==#a5 and(first==nil or aS<a4)then first,a4=k,aS end
end
end
if changed then OF.util.publish(K.CP_KEY,a1(list))end
if first~=nil and now>=a4+OF.gamemodes.CONTEST_REWIND then
G.snapshot()
OF.gamemodes.finish("@ won - the whole chain at the crown.",{names=G.names_of(first)},
G.chain_name(first))
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)>=1
end
function mode.terms()
return OF.lang.t("the first whole chain at the crown")
end
local function aG(a,b)
if a.crown~=b.crown then return a.crown>b.crown end
if a.crown==1 and a.at~=b.at then return a.at<b.at end
if a.cp~=b.cp then return a.cp>b.cp end
if a.low~=b.low then return a.low>b.low end
return a.k<b.k
end
local function aT(a,b)
return a.crown==b.crown and(a.crown==0 or a.at==b.at)and a.cp==b.cp and a.low==b.low
end
G.rank_before,G.rank_level=aG,aT
function G.rank_places(list)
for i,c in ipairs(list)do
c.place=(i>1 and aT(list[i-1],c))and list[i-1].place or i
end
return list
end
function G.rank_live()
local out={}
for k=1,G.chain_count()do
local a7=G.members(k)
if#a7>0 then
local a8,at,low,rows=0,0,nil,{}
for _,gz in ipairs(a7)do
local eV=T(gz)
local flags,b8=0,0
if eV~=nil then
local _
_,flags,b8=G.row_of(eV)
if flags>=2 then
a8=a8+1
local row=gPlayerSyncTable[eV]
at=math.max(at,tonumber(row~=nil and row.ofGmTime)or 0)
end
end
if low==nil or b8<low then low=b8 end
rows[#rows+1]={gi=gz,tens=b8,crown=flags>=2}
end
local whole=a8==#a7
out[#out+1]={k=k,crown=whole and 1 or 0,at=whole and math.floor(at*10)or 0,
cp=(G.cp_of(k)),low=(low or 0)*10,members=rows}
end
end
table.sort(out,aG)
return G.rank_places(out)
end
function G.rank_pack(list)
local parts={}
for i,c in ipairs(list)do
local ms={}
for j,m in ipairs(c.members)do
ms[j]=string.format("%.0f-%.0f-%.0f",m.gi,math.min(9999,m.tens),m.crown and 1 or 0)
end
parts[i]=string.format("%.0f.%.0f.%.0f:%s",c.k,math.min(9,c.cp),c.place,table.concat(ms,","))
end
return table.concat(parts," ")
end
function G.rank_unpack(text)
if type(text)~="string"or text==""then return nil end
local out={}
for k,hL,place,hM in text:gmatch("(%d+)%.(%d+)%.(%d+):(%S*)")do
local c={k=tonumber(k),cp=tonumber(hL),place=tonumber(place),at=0,members={}}
local low,all=nil,true
for hN,cF,gA in hM:gmatch("(%d+)%-(%d+)%-(%d)")do
c.members[#c.members+1]={gi=tonumber(hN),tens=tonumber(cF),crown=gA=="1"}
if low==nil or tonumber(cF)<low then low=tonumber(cF)end
if gA~="1"then all=false end
end
c.low,c.crown=(low or 0)*10,(all and#c.members>0)and 1 or 0
out[#out+1]=c
end
return#out>0 and out or nil
end
function G.snapshot()
if not OF.util.is_host()then return end
OF.util.publish(K.RANK_KEY,G.rank_pack(G.rank_live()))
end
local cn,aJ=-1,{}
function G.ranking()
local now=OF.util.optional("get_global_timer",0)or 0
if now==cn then return aJ end
cn=now
aJ=G.rank_unpack(gGlobalSyncTable[K.RANK_KEY])or G.rank_live()
return aJ
end
function G.section_word(f,height,crown)
if crown then return OF.lang.t("Crown")end
if f==nil then return""end
return OF.lang.fill("@/@",tostring(G.section_at(f,height)),tostring(f.n))
end
function mode.on_timeout()
local list=G.rank_live()
G.snapshot()
local best=list[1]
if best==nil or(best.crown==0 and best.cp<=0 and best.low<=0)then
OF.gamemodes.finish("No chain got off the floor.")
elseif list[2]~=nil and list[2].place==1 then
OF.gamemodes.finish("Time - a draw between the chains.")
else
OF.gamemodes.finish("@ won - the highest chain.",{names=G.names_of(best.k)},G.chain_name(best.k))
end
end
local ah,bR={},-1
function G.board()
local now=OF.util.optional("get_global_timer",0)or 0
if now==bR then return ah end
bR=now
ah={}
local f=G.field()
for _,c in ipairs(G.ranking())do
local co=G.section_word(f,c.low,c.crown==1)
for _,m in ipairs(c.members)do
local eW=T(m.gi)
local eX=eW~=nil and gNetworkPlayers[eW]or nil
if eX~=nil and eX.connected then
ah[#ah+1]={localIndex=eW,name=eX.name,place=c.place,
score=m.crown and(f~=nil and f.n+1 or 0)or(f~=nil and G.section_at(f,m.tens*10)or 0),
right=co,chain=c.k}
end
end
end
return ah
end
function G.end_stat(key,aU)
local gB=aU~=nil and gNetworkPlayers[aU]or nil
if gB==nil then return nil end
local f=G.field()
for _,c in ipairs(G.ranking())do
for _,m in ipairs(c.members)do
if m.gi==gB.globalIndex then
if key=="Place"then return"#"..tostring(c.place)end
if key=="Section"then return G.section_word(f,m.tens*10,m.crown)end
if key=="Checkpoint"then return tostring(c.cp)end
return nil
end
end
end
return nil
end
local dM={"st","nd","rd"}
function G.results_card(eY,bA)
local E,C,H=OF.edgeend,OF.edge,OF.hud
if E==nil or C==nil or H==nil or type(E.result_chrome)~="function"then return false end
if OF.util.asks(H,"blocked")and H.blocked()then return false end
local list=G.ranking()
if#list==0 then return false end
local f=G.field()
local u,sw,sh=C.unit()
bA=bA or 0
C.begin(E.arrive(bA,0,9),u)
local sub=""
if list[2]~=nil and list[2].place==1 then
sub=OF.lang.t("A tie - first place is shared")
elseif OF.util.asks(OF.gamemodes,"board_sub")then
sub=OF.gamemodes.board_sub()
end
E.result_chrome({title=OF.lang.t(mode.name),sub=sub,key="twrank"..tostring(gGlobalSyncTable[K.RANK_KEY])},
bA,nil,u,sw,sh)
local n=#list
local a9=n>4 and 2 or 1
local left=math.max(120*u,(eY or 0)+24*u)
local c_=1240*u
local dN=32*u
local aw=math.min(760*u,(c_-left-(a9-1)*dN)/a9)
left=math.max(left,(left+c_)/2-(a9*aw+(a9-1)*dN)/2)
local top,bottom=380*u,sh-70*u
local aV=math.ceil(n/a9)
local need=0
for c=1,a9 do
local h=0
for i=(c-1)*aV+1,math.min(n,c*aV)do h=h+64+#list[i].members*44+18 end
need=math.max(need,h)
end
local s=math.min(1,(bottom-top)/math.max(1,need*u))
local aW,cG,eZ=64*u*s,44*u*s,18*u*s
local bB=H.TEAM_LAND~=nil and H.TEAM_LAND[2]or 39
local dO=H.TEAM_LAND~=nil and H.TEAM_LAND[1]or 15
local bC=H.MOTION~=nil and H.MOTION.reveal or{row=8,start=0}
for i,c in ipairs(list)do
local col=math.floor((i-1)/aV)
local cx=left+col*(aw+dN)
local y=top
for j=col*aV+1,i-1 do y=y+aW+#list[j].members*cG+eZ end
local won=c.place==1 and(list[2]==nil or list[2].place~=1)
local bD=(won and bB or dO)+(n-i)*2
local ck=H.ease.out_cubic(H.progress(bA,bD,bC.row))
if ck>0.01 then
if won and bA>=bD then H.cue_once("twrank:win","stinger")end
local cH=K.COLOURS[c.k]or K.COLOURS[1]
local cp={cH.r,cH.g,cH.b}
local bj=(1-ck)*30*u
if won then C.hl_A(cx,y+bj,aw,aW,16*u,ck)end
C.para(cx,y+bj,aw,aW,16*u,cp,ck)
local c0=y+bj+aW/2
local pw=C.text_cap(tostring(c.place)..(dM[c.place]or"th"),cx+28*u,c0,0.62*u*s,C.PAPER,ck)
local dP=G.section_word(f,c.low,c.crown==1)
local gC=C.text_cap_right(dP,cx+aw-32*u,c0,0.62*u*s,C.PAPER,ck)
local cq=(f~=nil and f.cps and c.crown==0)and OF.lang.fill("CP @",tostring(c.cp))or""
local gD=0
if cq~=""then
gD=C.text_cap_right(cq,cx+aw-32*u-gC-24*u,c0,0.42*u*s,C.PAPER,0.85*ck)+24*u
end
local c1=cx+40*u+pw
C.text_cap(C.fit(string.upper(OF.lang.t(K.COLOUR_NAMES[c.k]or"Chain")),0.56*u*s,
aw-(c1-cx)-gC-gD-56*u),c1,c0,0.56*u*s,C.PAPER,ck)
local ry=y+bj+aW
for j,m in ipairs(c.members)do
local at=bD+(H.reveal_delay~=nil and H.reveal_delay(j,#c.members)or j*3)-(bC.start or 0)
local rk=H.ease.out_cubic(H.progress(bA,at,bC.row))*ck
local e_=T(m.gi)
local e0=e_~=nil and gNetworkPlayers[e_]or nil
if rk>0.01 and e0~=nil then
local rh=cG-6*u*s
local dQ=ry+3*u*s+rh/2
local you=e_==0
C.para(cx+24*u,ry+3*u*s,aw-32*u,rh,12*u,you and C.LIT or C.INK,0.9*rk)
C.rect(cx+24*u+6*u,ry+3*u*s,6*u,rh,cp,rk)
local ei=you and C.ACC or C.PAPER
local gE=G.section_word(f,m.tens*10,m.crown)
local mw=C.text_cap_right(gE,cx+aw-40*u,dQ,0.44*u*s,ei,rk)
C.name_cap(E.SHOWN~=nil and E.SHOWN(e0.name)or e0.name,cx+52*u,dQ,0.44*u*s,ei,rk,
aw-120*u-mw,"twrank"..tostring(m.gi))
end
ry=ry+cG
end
end
end
C.finish()
G.cardDrawn=(G.cardDrawn or 0)+1
return true
end
function mode.controls_lines()
return{OF.lang.t("Z - brace, and hold a partner who falls"),
OF.lang.t("Hanging: stick - swing   A - let go")}
end
function mode.pauseControls()
return OF.pause.walking({crouch=OF.lang.t("Brace - hold a falling partner")},
{{"move",OF.lang.t("Hanging: swing on the chain")},{"jump",OF.lang.t("Hanging: let go")}})
end
function G.draw_strip(f,L)
local H=OF.hud
local hO,gF=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local n=math.max(1,G.chain_count())
local aK,dR=n>4 and 16 or 22,n>4 and 7 or 10
local h=math.floor(gF*0.24)
local wide=n*(aK+dR)-dR
local x0=hO-(H~=nil and H.MARGIN or 24)-10-wide
local y0=gF*0.30
G.stripAt=G.stripAt or{}
G.stripAt.x,G.stripAt.y,G.stripAt.w,G.stripAt.h=x0-10,y0-8,wide+20,h+16
if OF.util.asks(OF.util,"note_board")then OF.util.note_board(x0-10,y0-8,wide+20,h+16)end
if H~=nil and OF.util.asks(H,"plate")then
H.plate(x0-10,y0-8,wide+20,h+16,{})
end
local mine=G.my_chain()
local top=math.max(1,L.tall)
for k=1,n do
local ba=K.COLOURS[k]
local x=x0+(k-1)*(aK+dR)
local low,high=G.chain_heights(k)
local empty=#G.members(k)==0
if k==mine then
djui_hud_set_color(255,255,255,230)
djui_hud_render_rect(x-2,y0-2,aK+4,h+4)
end
djui_hud_set_color(40,44,58,230)
djui_hud_render_rect(x,y0,aK,h)
local dS=math.min(1,low/top)*h
djui_hud_set_color(ba.r,ba.g,ba.b,empty and 70 or 240)
djui_hud_render_rect(x,y0+h-dS,aK,dS)
local tick=math.min(1,high/top)*h
djui_hud_set_color(ba.r,ba.g,ba.b,empty and 50 or 160)
djui_hud_render_rect(x,y0+h-tick,aK,2)
local hP=G.cp_of(k)
for c,mark in ipairs(L.cps)do
local y=y0+h-(mark.y-f.y)/top*h
if c<=hP then djui_hud_set_color(255,255,255,230)else djui_hud_set_color(150,160,185,170)end
djui_hud_render_rect(x-3,y,aK+6,2)
end
end
djui_hud_set_color(246,204,70,255)
djui_hud_render_rect(x0-6,y0-1,wide+12,2)
end
function G.my_state(f,L)
local v=OF.chain.view
local k=G.my_chain()
if S.crown then return OF.lang.t("At the crown - wait for your chain"),"good"end
if v.hanging then return OF.lang.t("Hanging on the chain - swing, or wait to be pulled"),"warn"end
if v.weight>=2 then return OF.lang.t("Two below - they are dragging you"),"bad"end
if v.weight==1 and not v.braced then return OF.lang.t("A partner fell - brace!"),"bad"end
if v.weight==1 then return OF.lang.t("Holding your partner"),"warn"end
if S.inGust then return OF.lang.t("A gust - hold Z to brace"),"warn"end
local hQ=k~=nil and G.cp_of(k)or 0
local ej=math.max(1,G.section_at(f,(gMarioStates[0].pos.y or f.y)-f.y))
local kind=L.kinds[math.min(ej,#L.kinds)]
local line=OF.lang.fill("Section @/@",tostring(ej),tostring(f.n)).."   "
..OF.lang.t(G.KIND_NAMES[kind]or"")
if f.cps and#L.cps>0 then
line=line.."   "..OF.lang.fill("Checkpoint @/@",tostring(hQ),tostring(#L.cps))
end
return line,"cold"
end
function mode.hud()
local f=G.field()
if f==nil then return end
if not G.here_ok(f)then
OF.gamemodes.away_banner("The tower is somewhere else")
return
end
local L=G.layout(f)
G.draw_strip(f,L)
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if OF.gamemodes.role(0)==K.ROLE and G.my_chain()~=nil and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
local line,e1=G.my_state(f,L)
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("twstate",line,{prio=40,tone=e1})
end
local v=OF.chain.view
if OF.util.asks(OF.hud,"prompt")then
if v.hanging then
OF.hud.prompt("jump",OF.lang.t("Let go"),nil,{id="twhang"})
elseif v.weight==1 and not v.braced then
OF.hud.prompt("crouch",OF.lang.t("Hold to brace"),nil,{id="twbrace",tone="warn"})
end
end
end
G.draw_board(f)
end
local ab={r=255,g=255,b=255}
local function bE()return ab.r,ab.g,ab.b end
local aa={colour=bE}
function G.draw_board(f)
local order=G.rank_live()
local x=djui_hud_get_screen_width()*0.03
local y=djui_hud_get_screen_height()*0.24
for _,c in ipairs(order)do
local rows={}
for _,hR in ipairs(G.members(c.k))do
local e2=T(hR)
local gG=e2~=nil and gNetworkPlayers[e2]or nil
if gG~=nil then rows[#rows+1]={name=gG.name,localIndex=e2,right=""}end
end
if#rows>0 then
local aX=K.COLOURS[c.k]or K.COLOURS[1]
ab.r,ab.g,ab.b=aX.r,aX.g,aX.b
aa.titleColour=aX
aa.titleRight=OF.lang.fill("@/@",tostring(G.section_at(f,G.chain_heights(c.k))),
tostring(f.n))
y=OF.util.board(x,y,OF.lang.t(K.COLOUR_NAMES[c.k]or"Chain"),rows,aa)+8
end
end
aa.titleColour,aa.titleRight=nil,nil
end
function mode.cleanup()
G.clear_world()
G.lens_off()
if OF.util.asks(OF.chain,"release")then OF.chain.release()end
OF.util.publish_row(0,"ofTwMe","")
if OF.util.is_host()then
OF.util.publish(K.AT_KEY,nil)
OF.util.publish(K.SEAT_KEY,nil)
OF.util.publish(K.CP_KEY,nil)
OF.util.publish(K.RANK_KEY,nil)
end
S.placed,S.best,S.stood,S.crown,S.cpMine,S.chainK=false,0,0,false,0,nil
S.resetSeen,S.cpSeen,S.sent={},{},nil
G.noRoom=false
G.resetAt={}
ae,N=nil,nil
return true
end
mode.boardOwn=true
mode.board=function()return G.board()end
mode.results_card=function(e3,gH)return G.results_card(e3,gH)end
mode.end_stat=function(key,b9)return G.end_stat(key,b9)end
OF.gamemodes.register(mode)
