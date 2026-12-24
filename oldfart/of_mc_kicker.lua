OF=OF or{}
OF.kicker=OF.kicker or{}
local G=OF.kicker
local J=OF.machines
local floor,ad,min,ax,R,cH,cI,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.pi
G.DIM={halfL=120,halfW=68,top=82,rail=10,railH=14,goalW=40,ballR=3.5,footR=3.4,rodY=18}
local D=G.DIM
G.WIN=7
G.SUB=6
G.DRAG=0.35
G.STOP=4
G.WALL_E=0.72
G.FOOT_E=0.55
G.KICK_V=330
G.MAX_V=460
G.ROD_V=210
G.KICK_FRAMES=8
G.SWING=9
G.FOOT_ARM=16
G.DEAD_SECS=2
G.GOAL_REST=45
G.OVER_REST=6*30
G.PAY_WIN=4
G.LAG_MAX=8
G.HAND_FRAMES=30
G.ORPHAN_FRAMES=60
G.STAND_OUT=62
G.UP=32
G.SOUNDS={kick={file="sound/of_cm_puckhit.ogg",gain=0.8,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},wall={file="sound/of_cm_rail.ogg",gain=0.6,fallback="SOUND_ACTION_METAL_STEP"},goal={file="sound/of_cm_goal.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},serve={file="sound/of_cm_serve.ogg",gain=0.6,fallback="SOUND_MENU_CHANGE_SELECT"},over={file="sound/of_cm_over.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"kick","wall","goal","serve","over"}G.RODS={}do
local plan={{"a",1,0,"keep"},{"a",2,40,"back"},{"b",3,36,"front"},{"a",5,24,"mid"},{"b",5,24,"mid"},{"a",3,36,"front"},{"b",2,40,"back"},{"b",1,0,"keep"}}for k,p in ipairs(plan)do
local bw=p[2]==1 and(D.goalW/2+12)or(D.halfW-D.footR-(p[2]-1)/2*p[3])G.RODS[k]={k=k,x=-D.halfL+(k-0.5)*2*D.halfL/8,team=p[1],men=p[2],gap=p[3],role=p[4],reach=bw,dir=p[1]=="a"and 1 or-1}end
end
G.SEAT_TEAM={"a","a","b","b"}G.SEAT_ROLES={{keep=true,back=true},{mid=true,front=true},{keep=true,back=true},{mid=true,front=true}}G.HOUSE_LEVEL=2
G.LEVELS={{name="Easy",react=10,err=9,speed=0.55,aim=0.25,block=0.5,wait=0,shoot=0.6},{name="Normal",react=6,err=5,speed=0.8,aim=0.6,block=0.8,wait=6,shoot=0.85},{name="Hard",react=3,err=2,speed=1.0,aim=0.9,block=1.0,wait=12,shoot=1.0},}
local function ag(bN)return G.SEAT_TEAM[bN]end
local function a6(aV)return aV==1 and 2 or aV==2 and 1 or aV==3 and 4 or 3 end
local function ai(bg)return{x=0,z=0,vx=(bg or 1)*40,vz=0}end
function G.new_match(b6)
local M={ser=b6 or 1,own=0,b=ai(1),sa=0,sb=0,phase="play",rest=30,dead=0,rods={},heard={}}for k=1,8 do M.rods[k]={off=0,kick=0,voff=0}end
return M
end
function G.controller(n,k)
local a0=G.RODS[k]
local back,aL=a0.team=="a"and 1 or 3,a0.team=="a"and 2 or 4
local lb,lf=J.player_at(n,back),J.player_at(n,aL)
local aW=a0.role=="keep"or a0.role=="back"if lb~=nil and lf~=nil then return aW and back or aL end
if lb~=nil then return back end
if lf~=nil then return aL end
return nil
end
function G.lead(n)for s=1,4 do if J.player_at(n,s)~=nil then return s end end
return nil
end
local function runner(n,k)return G.controller(n,k)or G.lead(n)end
local function ae(bD,off,i)return off+(i-(bD.men+1)/2)*bD.gap end
local function aj(bh)if(bh or 0)<=0 then return 0 end
local t=G.KICK_FRAMES-bh
local half=G.KICK_FRAMES/2
return G.SWING*(t<half and(t+1)/half or(G.KICK_FRAMES-t-1)/half)end
local N=D.ballR+D.footR
local function walls(b,M)
local aP=false
local bx=D.ballR
if b.z>D.halfW-bx then b.z=D.halfW-bx if b.vz>0 then b.vz=-b.vz*G.WALL_E aP=true end end
if b.z<-D.halfW+bx then b.z=-D.halfW+bx if b.vz<0 then b.vz=-b.vz*G.WALL_E aP=true end end
local a7=R(b.z)<D.goalW/2-bx*0.5
if not a7 then
if b.x>D.halfL-bx then b.x=D.halfL-bx if b.vx>0 then b.vx=-b.vx*G.WALL_E aP=true end end
if b.x<-D.halfL+bx then b.x=-D.halfL+bx if b.vx<0 then b.vx=-b.vx*G.WALL_E aP=true end end
end
if aP then M.heard.wall=true end
end
local function ay(b,k,r,ch,ci,b7,bE)
local bi=G.RODS[k]
local nx,nz=b.x-ch,b.z-ci
local d=ax(nx*nx+nz*nz)if d>1e-6 then nx,nz=nx/d,nz/d else nx,nz=bi.dir,0 end
local a1=(b.vx-b7)*nx+(b.vz-bE)*nz
if a1>=0 then return 0 end
local aF=(r.kick or 0)>G.KICK_FRAMES/2
local e=aF and 1.0 or G.FOOT_E
b.vx,b.vz=b.vx-(1+e)*a1*nx,b.vz-(1+e)*a1*nz
if aF then
if b.vx*bi.dir<G.KICK_V then b.vx=bi.dir*G.KICK_V end
b.vz=b.vz+bE*0.5+nz*90
end
local bO=ax(b.vx*b.vx+b.vz*b.vz)if bO>G.MAX_V then b.vx,b.vz=b.vx*G.MAX_V/bO,b.vz*G.MAX_V/bO end
return-(1+e)*a1
end
G.strike=ay
function G.tick(M,cj)
local b=M.b
local n=G.SUB
local bP=1/(30*n)
local best,ao=0,nil
for step=1,n do
local f0,f1=(step-1)/n,step/n
local first,who=bP,nil
for k,aQ in ipairs(G.RODS)do
local r=cj[k]
local off=r.off0+(r.off-r.off0)*f0
local ck=r.sw0+(r.sw-r.sw0)*f0
local bQ=aQ.x+aQ.dir*ck
local bF=aQ.dir*(r.sw-r.sw0)*30
local bG=(r.off-r.off0)*30
if not r.up and R(b.x-bQ)<N+30 then
for i=1,aQ.men do
local b8=ae(aQ,off,i)
local bR,bS=b.x-bQ,b.z-b8
local wx,wz=b.vx-bF,b.vz-bG
local d2=bR*bR+bS*bS
if d2>=N*N then
local a=wx*wx+wz*wz
local h=bR*wx+bS*wz
if a>1e-9 and h<0 then
local bj=h*h-a*(d2-N*N)if bj>=0 then
local t=ad(0,(-h-ax(bj))/a)if t<first then first,who=t,{k=k,i=i,fx=bQ,fz=b8,fvx=bF,fvz=bG}end
end
end
end
end
end
end
b.x,b.z=b.x+b.vx*first,b.z+b.vz*first
if who~=nil then
local j=ay(b,who.k,cj[who.k],who.fx+who.fvx*first,who.fz+who.fvz*first,who.fvx,who.fvz)if j>best then best,ao=j,who.k end
local rest=bP-first
b.x,b.z=b.x+b.vx*rest,b.z+b.vz*rest
end
walls(b,M)for k,aG in ipairs(G.RODS)do
local r=cj[k]
local off=r.off0+(r.off-r.off0)*f1
local fx=aG.x+aG.dir*(r.sw0+(r.sw-r.sw0)*f1)if not r.up and R(b.x-fx)<N then
for i=1,aG.men do
local fz=ae(aG,off,i)
local px,pz=b.x-fx,b.z-fz
local d=ax(px*px+pz*pz)if d<N then
if d<1e-6 then px,pz,d=-aG.dir,0,1 end
b.x,b.z=fx+px/d*N,fz+pz/d*N
local j=ay(b,k,r,fx,fz,aG.dir*(r.sw-r.sw0)*30,(r.off-r.off0)*30)if j>best then best,ao=j,k end
walls(b,M)end
end
end
end
local keep=1-G.DRAG*bP
b.vx,b.vz=b.vx*keep,b.vz*keep
if b.vx*b.vx+b.vz*b.vz<G.STOP*G.STOP then b.vx,b.vz=0,0 end
end
return best,ao
end
function G.nearest_rod(b)
local best,b9=1,1e9
for k,ca in ipairs(G.RODS)do
local d=R(b.x-ca.x)if d<b9 then best,b9=k,d end
end
return best
end
local function aR(b)for _,az in ipairs(G.RODS)do
local a2=(b.x-az.x)*az.dir
if a2>-N and a2<N+G.SWING then
local lo,hi=-az.reach+ae(az,0,1)-D.footR,az.reach+ae(az,0,az.men)+D.footR
if b.z>lo-D.ballR and b.z<hi+D.ballR then return true end
end
end
return false
end
local function a8(b,rx)if R(b.vx)<1 then return b.z end
local t=(rx-b.x)/b.vx
if t<0 then return b.z end
local w=D.halfW-D.ballR
local z=(b.z+b.vz*t+w)%(4*w)if z>2*w then z=4*w-z end
return z-w
end
local function aA(M)M.r=((M.r or 7)*1103515245+12345)%2147483648
return M.r/2147483648
end
G.roll=aA
function G.house_rod(M,k,lvl,bT)
local O=G.RODS[k]
local r=M.rods[k]
local L=G.LEVELS[lvl]or G.LEVELS[2]
local b=bT or M.b
M.house=M.house or{}
local st=M.house[k]or{}M.house[k]=st
local ah=(b.x-O.x)*O.dir
local aX=N+G.SWING
local want
if ah>-1 and ah<aX then
if st.go==nil then
st.go=aA(M)<L.shoot
st.lined=aA(M)<L.aim
st.aimZ=G.pick_aim(M,k,b,L)st.hold=0
end
local a3=b.z
if st.lined then
local bU=ad(20,R(O.dir*D.halfL-b.x))
local bz=(st.aimZ-b.z)/bU
local cl=ad(-0.9,min(0.9,(G.KICK_V*bz)/90))a3=b.z-cl*N
end
local aH,bV=r.off,1e9
for i=1,O.men do
local w=ad(-O.reach,min(O.reach,a3-(i-(O.men+1)/2)*O.gap))if R(w-r.off)<bV then aH,bV=w,R(w-r.off)end
end
want=aH
st.hold=st.hold+1
if st.go and(r.kick or 0)<=0 then
local bA=bV<1.5
local bW=R(b.vx)<60
local a9=ah<2.5 or(b.vx*O.dir<0 and ah<N)if(bA and(not bW or st.hold>=L.wait))or a9 or st.hold>L.wait+20 then
for i=1,O.men do
if R(b.z-ae(O,r.off,i))<N then
r.kick=G.KICK_FRAMES
st.go=false
break
end
end
end
end
else
st.go,st.lined,st.aimZ=nil,nil,nil
local z
if ah>=aX then
z=a8(b,O.x)
local gx=-O.dir*D.halfL
local u=(O.x-b.x)/(gx-b.x)
local a4=R(gx-b.x)>1 and b.z*(1-ad(0,min(1,u)))or b.z
if b.vx*O.dir<-30 then a4=z end
z=z+(a4-z)*L.block*0.5+(M.errZ or 0)*L.err
else
z=r.off*0.9
end
local aI,cb=r.off,1e9
for i=1,O.men do
local w=ad(-O.reach,min(O.reach,z-(i-(O.men+1)/2)*O.gap))if R(w-r.off)<cb then aI,cb=w,R(w-r.off)end
end
want=ah>=aX and aI or z
end
local v=G.ROD_V*L.speed/30
r.off=ad(-O.reach,min(O.reach,r.off+ad(-v,min(v,want-r.off))))end
function G.pick_aim(M,k,b,L)
local bk=G.RODS[k]
local cm=bk.dir*D.halfL
local half=D.goalW/2-D.ballR-1
local best,bv=0,-1e9
for j=-2,2 do
local tz=j*half/2
local bl=99
for q=1,8 do
local fr=G.RODS[q]if fr.team~=bk.team and(fr.x-b.x)*bk.dir>0 then
local u=(fr.x-b.x)/(cm-b.x)
local lz=b.z+(tz-b.z)*u
local fo=M.rods[q].off
for i=1,fr.men do bl=min(bl,R(lz-ae(fr,fo,i)))end
end
end
local value=bl+(aA(M)-0.5)*(1-L.aim)*20
if value>bv then best,bv=tz,value end
end
return best
end
local P={key="kicker",name="Kicker",word="Play",body="of_cm_kick_geo",col="of_cm_kick_col",seats={{-40,D.halfW+D.rail+G.STAND_OUT,180},{40,D.halfW+D.rail+G.STAND_OUT,180},{40,-(D.halfW+D.rail+G.STAND_OUT),0},{-40,-(D.halfW+D.rail+G.STAND_OUT),0}},labelUp=150,sounds=G.SOUNDS,}G.def=P
local V={}G.V=V
local function aM()return OF.util.optional("get_network_area_timer",0)or 0 end
local function newer(a,b)local d=((a or 0)-(b or 0))%10000 return d>0 and d<5000 end
function P.start(me)me.M=G.new_match(1)me.level=G.HOUSE_LEVEL
me.pair=nil
me.reported=false
me.heard={}end
function P.stop(me)J.stream("-",0,true)end
local function ba(n)
local out={}for s=1,4 do out[s]=tostring(J.player_at(n,s))end
return table.concat(out,",")end
function P.frame(m,me,aS)
local n,T=me.n,me.seat
local M=me.M
M.heard={}
local who=ba(n)if who~=me.pair then
me.pair=who
me.M=G.new_match(((M.ser or 0)+1)%10000)M=me.M
M.heard={}M.own=G.lead(n)or T
me.reported=false
end
local bn=G.lead(n)or T
local aT=false
for k=1,8 do if G.controller(n,k)==nil then aT=true end end
me.runsHouse=aT and bn==T
if me.runsHouse then
if OF.util.has_flag(aS.pressed,Z_TRIG or 0x2000)then
me.level=(me.level or G.HOUSE_LEVEL)%#G.LEVELS+1
M.house=nil
end
else
local vv=V[n]me.level=vv~=nil and vv.level or G.HOUSE_LEVEL
end
local bX={}for k=1,8 do
local r=M.rods[k]bX[k]={off0=r.off,sw0=aj(r.kick),kick=r.kick}end
local bY=ag(T)=="a"and 1 or-1
local bo=-bY*aS.stickY/64
if R(aS.stickY)<8 then bo=0 end
local bb=OF.util.has_flag(aS.pressed,A_BUTTON or 0x8000)
local aJ=OF.util.has_flag(aS.down or 0,B_BUTTON or 0x4000)
local v=V[n]for k=1,8 do
local bH,r=G.RODS[k],M.rods[k]
local run=runner(n,k)if G.controller(n,k)==T then
r.off=ad(-bH.reach,min(bH.reach,r.off+bo*G.ROD_V/30))r.up=aJ
if bb and not aJ and(r.kick or 0)<=0 then r.kick=G.KICK_FRAMES end
elseif run==T then
r.up=false
me.seen=me.seen or{}
local lvl=G.LEVELS[me.level]or G.LEVELS[2]G.house_rod(M,k,me.level,me.seen[(J.now()-lvl.react)%16])elseif v~=nil and v.rods[k]~=nil then
r.off=r.off+(v.rods[k].off-r.off)*0.7
if(v.rods[k].kick or 0)>(r.kick or 0)then r.kick=v.rods[k].kick end
r.up=v.rods[k].up==true
end
if(r.kick or 0)>0 then r.kick=r.kick-1 end
bX[k].off,bX[k].sw,bX[k].up=r.off,aj(r.kick),r.up==true
bX[k].kick=ad(bX[k].kick or 0,r.kick+1)end
me.seen=me.seen or{}me.seen[J.now()%16]={x=M.b.x,z=M.b.z,vx=M.b.vx,vz=M.b.vz}if J.now()%45==0 then M.errZ=aA(M)*2-1 end
M.wordAt=M.wordAt or J.now()if M.own~=T and T==bn and J.now()-M.wordAt>G.ORPHAN_FRAMES then
M.own,M.ser,M.wordAt=T,(M.ser+1)%10000,J.now()end
local mine=M.own==T
if M.phase=="goal"or M.phase=="over"then
M.rest=M.rest-1
if M.phase=="over"and not me.reported then
me.reported=true
J.ask("result",M.sa,M.sb)end
if M.rest<=0 and mine then
if M.phase=="over"then
me.M=G.new_match((M.ser+1)%10000)me.M.own=T
M=me.M
M.heard={}me.reported=false
else
M.phase,M.rest="play",20
M.ser=(M.ser+1)%10000
end
M.heard.serve=true
end
else
if M.rest>0 then M.rest=M.rest-1 else
local j=G.tick(M,bX)if j>60 then M.heard.kick=true end
local b=M.b
if mine and R(b.x)>D.halfL+D.ballR and R(b.z)<D.goalW/2 then
if b.x<0 then M.sb=M.sb+1 else M.sa=M.sa+1 end
local bp=b.x<0 and-1 or 1
M.b=ai(bp)M.heard.goal=true
M.ser=(M.ser+1)%10000
if M.sa>=G.WIN or M.sb>=G.WIN then
M.phase,M.rest="over",G.OVER_REST
M.heard.over=true
else
M.phase,M.rest="goal",G.GOAL_REST
end
elseif not mine and R(b.x)>D.halfL+D.ballR then
b.x=(b.x>0 and 1 or-1)*(D.halfL+D.ballR)b.vx,b.vz=0,0
elseif mine then
if b.vx*b.vx+b.vz*b.vz<100 and not aR(b)then M.dead=M.dead+1 else M.dead=0 end
if M.dead>G.DEAD_SECS*30 then
M.b=ai(math.random()<0.5 and-1 or 1)M.dead=0
M.ser=(M.ser+1)%10000
M.heard.serve=true
end
local to=runner(n,G.nearest_rod(M.b))if to~=nil and to~=T then
M.own=to
M.ser=(M.ser+1)%10000
M.handTo,M.handAt,M.wordAt=to,J.now(),J.now()end
end
end
end
for name in pairs(M.heard)do J.sound(me.sp,name,M.b.x,D.top,M.b.z)end
for name in pairs(M.heard)do me.heard[name]=true end
local f=J.now()if f%2==0 then
local parts={}for k=1,8 do
if runner(n,k)==T then
local r=M.rods[k]parts[#parts+1]=string.format("%.0f:%.0f:%.0f",k,r.off*4,(r.kick or 0)+(r.up and G.UP or 0))end
end
if me.runsHouse then parts[#parts+1]="L"..tostring(me.level or G.HOUSE_LEVEL)end
local d=table.concat(parts,";")
local bd=M.handTo~=nil and M.handTo==M.own and J.now()-(M.handAt or 0)<G.HAND_FRAMES
if M.own==T or bd then
local b=M.b
d=d..string.format("|%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%s,%.0f,%.0f",M.ser,M.own,b.x*8,b.z*8,b.vx,b.vz,M.sa,M.sb,string.sub(M.phase,1,1),M.rest,aM()%10000)end
local cn=OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,me.heard)or 0
me.heard={}J.stream(d,cn,true)end
end
local bq={p="play",g="goal",o="over"}
function P.hear(bf,ab,from,d,sn,t)
local v=V[bf.n]or{rods={}}V[bf.n]=v
if d=="-"then return end
local a,rest=string.match(d,"^([^|]*)|?(.*)$")for k,off,bZ in string.gmatch(a or"","(%d+):(%-?%d+):(%d+)")do
local raw=tonumber(bZ)v.rods[tonumber(k)]={off=tonumber(off)/4,kick=raw%G.UP,up=raw>=G.UP,at=J.now()}
local key="kr"..bf.n..":"..k
if(v.rodFrom or{})[k]~=ab then J.track_drop(key)v.rodFrom=v.rodFrom or{}v.rodFrom[k]=ab end
J.track_put(key,t,tonumber(off)/4,0,0,0)end
local hl=tonumber(string.match(a or"","L(%d)"))if hl~=nil and G.LEVELS[hl]~=nil then v.level=hl end
if rest~=nil and rest~=""then
local ak,own,x,z,co,cp,sa,cq,ph,cc,bI=string.match(rest,"^(%d+),(%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+),(%a),(%-?%d+),(%d+)$")ak=tonumber(ak)if ak~=nil then
local q={x=tonumber(x)/8,z=tonumber(z)/8,vx=tonumber(co),vz=tonumber(cp)}v.b,v.sa,v.sb,v.phase,v.at=q,tonumber(sa),tonumber(cq),bq[ph]or"play",J.now()
local bkey="kb"..bf.n
local aY=J.area_sent(bI,from)if tonumber(own)==ab or aY==nil then
local a5=(aY==nil and v.ballFrom~=ab)or v.phase~="play"if v.ballAt~=nil and(q.x-v.ballAt.x)^2+(q.z-v.ballAt.z)^2>60*60 then a5=true end
if a5 then J.track_drop(bkey)end
v.ballFrom,v.ballAt=ab,q
J.track_put(bkey,aY or t,q.x,0,q.z,0)end
local me=J.me()if me~=nil and me.n==bf.n and me.M~=nil and ab~=me.seat then
local M=me.M
local by=tonumber(own)if by==ab and ak==M.ser and M.handTo==ab then M.handTo=nil end
if by==ab and(ak==M.ser or newer(ak,M.ser))then M.wordAt=J.now()end
if newer(ak,M.ser)or(ak==M.ser and M.own~=me.seat and by==ab)then
M.ser,M.own,M.sa,M.sb=ak,tonumber(own),v.sa,v.sb
local was=M.phase
M.phase,M.rest=v.phase,tonumber(cc)or 0
if M.phase=="over"and was~="over"then M.rest=ad(M.rest,1)end
M.b={x=q.x,z=q.z,vx=q.vx,vz=q.vz}
local br=J.area_lag(bI,from)if M.phase=="play"and M.rest<=0 and br>1 and br<=G.LAG_MAX then
local cJ={}for k=1,8 do
local r=M.rods[k]cJ[k]={off0=r.off,off=r.off,sw0=0,sw=0,kick=0,up=r.up==true}end
local keep=M.heard
M.heard={}for _=1,br-1 do G.tick(M,cJ)end
M.heard=keep
end
end
end
end
end
if(sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
local b=v.b or{x=0,z=0}
OF.cabinet.each_sound(G.SOUND_NAMES,sn,function(name)J.sound(bf,name,b.x,D.top,b.z)end)end
end
function P.parts(aN)
local cf={ball=J.piece("of_cm_kick_ball_geo",aN.x,aN.y,aN.z),men={},rods={}}for k,bJ in ipairs(G.RODS)do
cf.rods[k]=J.piece("of_cm_kick_rod_geo",aN.x,aN.y,aN.z)cf.men[k]={}for i=1,bJ.men do
cf.men[k][i]=J.piece(bJ.team=="a"and"of_cm_kick_red_geo"or"of_cm_kick_blue_geo",aN.x,aN.y,aN.z)end
end
return cf
end
function P.unparts(cr)J.drop(cr.ball)for k=1,8 do
J.drop(cr.rods[k])for _,o in ipairs(cr.men[k]or{})do J.drop(o)end
end
end
G.EXTRAP={on=true,most=90,ease=0.8}G.xstat={starved=0,back=0,bigBack=0}
function G.roll(x,z,vx,vz,h)
local bK=D.ballR
local keep=1-G.DRAG/30
local whole=floor(h)
local function step(f)x,z=x+vx*f,z+vz*f
if z>D.halfW-bK then z=2*(D.halfW-bK)-z vz=-vz*G.WALL_E end
if z<-D.halfW+bK then z=2*(-D.halfW+bK)-z vz=-vz*G.WALL_E end
if R(z)>=D.goalW/2 then
if x>D.halfL-bK then x=2*(D.halfL-bK)-x vx=-vx*G.WALL_E end
if x<-D.halfL+bK then x=2*(-D.halfL+bK)-x vx=-vx*G.WALL_E end
end
vx,vz=vx*(1-(1-keep)*f),vz*(1-(1-keep)*f)end
for _=1,whole do step(1)end
if h>whole then step(h-whole)end
return x,z
end
function G.watch_ball(n,v,cs,ct)
local aK=v.carry or{}v.carry=aK
local x,z,ap=cs,ct,false
local S=J.tracks["kb"..n]if G.EXTRAP.on and S~=nil and S.snaps~=nil and#S.snaps>=2 and S.rt~=nil and v.phase=="play"then
local aq,aZ=S.snaps[#S.snaps],S.snaps[#S.snaps-1]
local h=S.rt-aq.t
local dt=aq.t-aZ.t
local q=v.ballAt
local bB,b_=nil,nil
if q~=nil and q.vx~=nil and q.vz~=nil then bB,b_=q.vx/30,q.vz/30
elseif dt>0 and dt<=20 then bB,b_=(aq.x-aZ.x)/dt,(aq.z-aZ.z)/dt end
if h>J.TRACK.reach and bB~=nil then
ap=true
x,z=G.roll(aq.x,aq.z,bB,b_,min(h,G.EXTRAP.most))G.xstat.starved=G.xstat.starved+1
end
end
if aK.was and not ap and aK.lx~=nil then
aK.ex,aK.ez=aK.lx-x,aK.lz-z
local d=ax(aK.ex*aK.ex+aK.ez*aK.ez)if d>2 then G.xstat.back=G.xstat.back+1 end
if d>15 then G.xstat.bigBack=G.xstat.bigBack+1 end
end
aK.ex,aK.ez=(aK.ex or 0)*G.EXTRAP.ease,(aK.ez or 0)*G.EXTRAP.ease
x,z=x+aK.ex,z+aK.ez
aK.lx,aK.lz,aK.was=x,z,ap
return x,z
end
function P.draw(sp,bL,now)
local me=J.me()
local b,aB=nil,nil
if me~=nil and me.n==sp.n and me.M~=nil then
b,aB=me.M.b,me.M.rods
else
local v=V[sp.n]if v~=nil and v.b~=nil and now-(v.at or 0)<90 then
local tx,_,cu=J.track_at("kb"..sp.n)if tx~=nil then
local cv,cw=G.watch_ball(sp.n,v,tx,cu)b={x=cv,z=cw}else
local bM=(now-v.at)/30
b={x=v.b.x+v.b.vx*bM,z=v.b.z+v.b.vz*bM}end
b.x=ad(-D.halfL-6,min(D.halfL+6,b.x))b.z=ad(-D.halfW+D.ballR,min(D.halfW-D.ballR,b.z))end
aB={}for k=1,8 do
local r=v~=nil and v.rods[k]or nil
if r~=nil then
local off=J.track_at("kr"..sp.n..":"..k)aB[k]={off=off or r.off,kick=r.kick,up=r.up}else
aB[k]={off=0,kick=0}end
end
end
b=b or{x=0,z=0}if J.gone(bL.ball)then bL.ball=J.piece("of_cm_kick_ball_geo",sp.x,sp.y,sp.z)end
J.place(bL.ball,sp,b.x,D.top+D.ballR,b.z,0)for k,aC in ipairs(G.RODS)do
local r=aB[k]or{off=0,kick=0}
local cx=aj(r.kick)
local bs=floor(aC.dir*math.asin(min(1,cx/G.FOOT_ARM))*0x8000/math.pi)%0x10000
if r.up then bs=floor(-aC.dir*0x4000)%0x10000 end
if J.gone(bL.rods[k])then bL.rods[k]=J.piece("of_cm_kick_rod_geo",sp.x,sp.y,sp.z)end
J.place(bL.rods[k],sp,aC.x,D.top+D.rodY,r.off or 0,0)for i=1,aC.men do
local o=bL.men[k][i]if J.gone(o)then
o=J.piece(aC.team=="a"and"of_cm_kick_red_geo"or"of_cm_kick_blue_geo",sp.x,sp.y,sp.z)bL.men[k][i]=o
end
J.place(o,sp,aC.x,D.top+D.rodY,ae(aC,r.off or 0,i),0,0,bs)end
end
end
function P.camera(me)
local cd=me.sp
local s=ag(me.seat)=="a"and 1 or-1
local cy,py,cz=J.to_world(cd,0,D.top+210,s*(D.halfW+170))
local cA,fy,cB=J.to_world(cd,0,D.top,s*6)return cy,py,cz,cA,fy,cB,0.2
end
function P.pose(m,cK,cC)return CHAR_ANIM_IDLE_HEAD_CENTER end
local aa,X={},{}G.ghosted=aa
function G.unghost(i)
local GL=OF.ghostlook
if GL~=nil and GL.wear_body~=nil then GL.wear_body(i,false)end
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and X[i]~=nil then m.marioObj.hookRender=X[i]end
aa[i],X[i]=nil,nil
end
function G.ghost_table()
local b0=OF.ghostlook
local me=J.me()
local want={}if b0~=nil and b0.wear_body~=nil and me~=nil and me.def==P then
for s=1,#P.seats do
local i=J.player_at(me.n,s)
local m=i~=nil and gMarioStates[i]or nil
local o=m~=nil and m.marioObj or nil
if o~=nil then
want[i]=true
if X[i]==nil then X[i]=o.hookRender or 0 end
o.hookRender=1
b0.wear_body(i,true)aa[i]=true
end
end
end
for i in pairs(aa)do
if not want[i]then G.unghost(i)end
end
end
function P.forget()for i in pairs(aa)do G.unghost(i)end
end
function P.tick()if next(aa)==nil then
local me=J.me()if me==nil or me.def~=P then return end
end
G.ghost_table()end
local function a_(n,b1)
local out={}for s=1,4 do
if G.SEAT_TEAM[s]==b1 then
local li=J.player_at(n,s)
local np=li~=nil and gNetworkPlayers[li]or nil
if np~=nil then out[#out+1]=np.name end
end
end
return out
end
local aD,av,aw=nil,nil,nil
function P.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local M=me.M
local al=ag(me.seat)
local function label(b2)
local list=a_(me.n,b2)if#list==0 then
local L=G.LEVELS[me.level]or G.LEVELS[2]return OF.lang.fill("House (@)",OF.lang.t(L.name))end
return table.concat(list," & ")end
local mine=al=="a"and M.sa or M.sb
local aU=al=="a"and M.sb or M.sa
local bottom=J.top(H,{label=OF.lang.fill("@ (you)",label(al)),score=mine},{label=label(al=="a"and"b"or"a"),score=aU},OF.lang.fill("To @",tostring(G.WIN)))
local aO,aE=nil,"ink"if M.phase=="goal"then
aO,aE=OF.lang.t("GOAL"),"gold"elseif M.phase=="over"then
local won=mine>aU
aO=won and OF.lang.t("Your side wins the match")or OF.lang.t("The other side wins the match")aE=won and"gold"or"ink"else
local roles=J.player_at(me.n,a6(me.seat))~=nil
and((me.seat==1 or me.seat==3)and OF.lang.t("You: goalkeeper and defence")or OF.lang.t("You: midfield and attack"))or OF.lang.t("You: all four rods")aO,aE=roles,"mute"end
J.line(H,sw,bottom+10,aO,aE=="gold"and"gold"or"accent",aE)if me.paid~=nil and J.now()-me.paid.at<150 then
J.line(H,sw,bottom+54,OF.lang.fill("+@ coins",tostring(me.paid.coins)),"gold","gold")end
local now=OF.lang.current()if aD~=now then
aD,av=now,OF.lang.t("Kicker")aw={{OF.lang.t("Red: your goal is left on red's side")},{OF.lang.t("Two a side: back and front")},{OF.lang.fill("Win against people: @ coins each",tostring(G.PAY_WIN))},{OF.lang.t("Against the house: for fun"),"mute"}}end
J.card(H,sw,sh,av,aw)
local am={{"move",OF.lang.t("Rods")},{"jump",OF.lang.t("Kick")},{"attack",OF.lang.t("Lift")}}if me.runsHouse then am[#am+1]={"crouch",OF.lang.t("House level")}end
am[#am+1]={"use",OF.lang.t("Step off")}H.hints(am)end
function P.watch(cD,cg)
local v=V[cD.n]
local H,cE,cF=J.hud_begin()if H==nil or v==nil then return end
J.watch_plate(H,cE,cF,OF.lang.t("Kicker"),OF.lang.fill("@ : @",tostring(v.sa or 0),tostring(v.sb or 0)))end
local Hs={said={}}G.Hs=Hs
function P.host_ask(g,cG,n,b3,b4,a,b)if b4~="result"then return false end
local sa,sb=floor(a),floor(b)if(sa~=G.WIN and sb~=G.WIN)or sa>G.WIN or sb>G.WIN or sa==sb then return false end
local f=J.now()
local bt=ag(b3)
local U=Hs.said[n]if U==nil or f-U.at>15*30 or U.sa~=sa or U.sb~=sb then
U={sa=sa,sb=sb,at=f,teams={},who={}}Hs.said[n]=U
end
U.teams[bt]=true
U.who[#U.who+1]={g=g,li=cG,team=bt}if not(U.teams.a and U.teams.b)or U.paid then return true end
U.paid=true
local bu=sa>sb and"a"or"b"for s=1,4 do
if G.SEAT_TEAM[s]==bu then
local pl=J.player_at(n,s)if pl~=nil then
local ce=gNetworkPlayers[pl]
local bC=J.pay(pl,G.PAY_WIN)if ce~=nil then J.tell(ce.globalIndex,n,"paid",bC,0)end
end
end
end
return true
end
function P.tell(n,b5,a,b)
local me=J.me()if b5=="paid"and me~=nil and me.n==n and a>0 then me.paid={coins=a,at=J.now()}end
end
J.register_kind(P)
function G.ready()return true
end
