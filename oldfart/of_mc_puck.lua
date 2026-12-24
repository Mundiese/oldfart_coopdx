OF=OF or{}
OF.puckrush=OF.puckrush or{}
local G=OF.puckrush
local O=OF.machines
local floor,ap,min,ab,P=math.floor,math.max,math.min,math.sqrt,math.abs
G.DIM={halfW=110,halfL=200,top=78,rail=8,railH=10,goalW=88,puckR=16,puckH=4,malletR=16,cornerR=26}
local D=G.DIM
G.TS=5
G.WIN=7
G.MALLET_MAX=2700
G.MALLET_GRIP=0.65
G.HIT_E=0.85
G.GOAL_REST=50
G.OVER_REST=6*30
G.SEND_EVERY=2
G.PAY_WIN,G.PAY_STEP=6,3
G.RAIL_GRIP=0.03
G.LAG_MAX=8
G.MALLET_EASE=0.35
G.PUCK_EASE=0.8
G.ERR_MAX=1400
local TX,TZ=D.halfW*G.TS,D.halfL*G.TS
local aA=D.goalW/2*G.TS
local N,az,ad=D.puckR*G.TS,D.puckH/2*G.TS,D.malletR*G.TS
local GD,cq=140,55
local RC=D.cornerR*G.TS
local function ao(x,z,r)
local cx,cz=TX-RC,TZ-RC
if P(x)<=cx or P(z)<=cz then return nil end
local sx,b0=x>=0 and 1 or-1,z>=0 and 1 or-1
local dx,dz=x-sx*cx,z-b0*cz
local d=ab(dx*dx+dz*dz)
local room=RC-r
if d<=room then return nil end
return sx*cx+dx/d*room,b0*cz+dz/d*room,-dx/d,-dz/d
end
G.corner_out=ao
G.SOUNDS={hit={file="sound/of_cm_puckhit.ogg",gain=0.9,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},rail={file="sound/of_cm_rail.ogg",gain=0.7,fallback="SOUND_ACTION_METAL_STEP"},goal={file="sound/of_cm_goal.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},serve={file="sound/of_cm_serve.ogg",gain=0.6,fallback="SOUND_MENU_CHANGE_SELECT"},over={file="sound/of_cm_over.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"hit","rail","goal","serve","over"}G.AIR={SUB=4,DRAG=0.22,STOP=6,RAIL_E=0.9,POST_E=0.75,MALLET_E=0.92,MAX=4400,SQUIRT=0.9,RATTLE=8,RATTLE_E=0.3,PRESS=900,}
local aa=G.AIR
local J=N+ad
local function aI(b)
local bI=ab(b.vx*b.vx+b.vz*b.vz)if bI>aa.MAX then b.vx,b.vz=b.vx*aa.MAX/bI,b.vz*aa.MAX/bI end
end
function G.rails(b)
local a0=0
local function bank(b1,b2,e)
local vn=b.vx*b1+b.vz*b2
if vn>=0 then return end
b.sinceRail=0
local j=-(1+e)*vn
b.vx,b.vz=b.vx+b1*j,b.vz+b2*j
a0=ap(a0,j)end
local sz=b.z>=0 and 1 or-1
if P(b.z)>TZ then
if b.x>aA-N then b.x=aA-N bank(-1,0,aa.RAIL_E)end
if b.x<-aA+N then b.x=-aA+N bank(1,0,aa.RAIL_E)end
if P(b.z)>TZ+GD then b.z=sz*(TZ+GD)bank(0,-sz,aa.RAIL_E)end
else
if b.x>TX-N then b.x=TX-N bank(-1,0,aa.RAIL_E)end
if b.x<-TX+N then b.x=-TX+N bank(1,0,aa.RAIL_E)end
if P(b.z)>TZ-N and P(b.x)>=aA then b.z=sz*(TZ-N)bank(0,-sz,aa.RAIL_E)end
local qx,cr,cs,ct=ao(b.x,b.z,N)if qx~=nil then b.x,b.z=qx,cr bank(cs,ct,aa.RAIL_E)end
end
if P(b.z)>TZ-N and P(b.z)<TZ+N then
for _,b3 in ipairs({-aA,aA})do
local dx,dz=b.x-b3,b.z-sz*TZ
local d=ab(dx*dx+dz*dz)if d<N and d>1e-6 then
b.x,b.z=b3+dx/d*N,sz*TZ+dz/d*N
bank(dx/d,dz/d,aa.POST_E)end
end
end
if a0>250 then b.bounced=a0 end
return a0
end
local function aB(px,pz,wx,wz,r)
local a=wx*wx+wz*wz
local h=px*wx+pz*wz
if a<1e-9 or h>=0 then return nil end
local bf=h*h-a*(px*px+pz*pz-r*r)if bf<0 then return nil end
return ap(0,(-h-ab(bf))/a)end
G.first_touch=aB
local function aJ(b,cu,cv,bg,bh)
local dx,dz=b.x-cu,b.z-cv
local d=ab(dx*dx+dz*dz)
local nx,nz=0,b.z>=0 and-1 or 1
if d>1e-6 then nx,nz=dx/d,dz/d end
local bA=(b.vx-bg)*nx+(b.vz-bh)*nz
if bA>=0 then return 0 end
local e=aa.MALLET_E
if(b.sinceRail or 99)<aa.RATTLE and bg*bg+bh*bh<aa.PRESS*aa.PRESS then e=aa.RATTLE_E end
b.sinceHit=0
local j=-(1+e)*bA
b.vx,b.vz=b.vx+nx*j,b.vz+nz*j
aI(b)return j
end
function G.unpin(b,s,mx,mz,bi,bj)
local dx,dz=b.x-mx,b.z-mz
local d=ab(dx*dx+dz*dz)if d>=J-0.5 then return 0 end
local bJ,bK=0,b.z>=0 and-1 or 1
if d>1e-6 then bJ,bK=dx/d,dz/d else bJ,bK=0,(mz>=0)and-1 or 1 end
b.x,b.z=mx+bJ*J,mz+bK*J
local j=aJ(b,mx,mz,bi,bj)G.rails(b)dx,dz=b.x-mx,b.z-mz
if dx*dx+dz*dz>=(J-1)^2 then return j end
local bk=ab(bi*bi+bj*bj)*aa.SQUIRT
if P(P(b.x)-(TX-N))<1 and P(b.z)<=TZ then
local off=J*J-(b.x-mx)^2
local dir=(b.z-mz)>=0 and 1 or-1
if P(b.z-mz)<1 then dir=b.z>=0 and-1 or 1 end
local bB=mz+dir*ab(ap(0,off))if P(bB)<=TZ-N or P(b.x)<aA then
b.z=bB
b.vz=dir*ap(P(b.vz),bk)end
elseif P(P(b.z)-(TZ-N))<1 then
local off=J*J-(b.z-mz)^2
local dir=(b.x-mx)>=0 and 1 or-1
if P(b.x-mx)<1 then dir=b.x>=0 and 1 or-1 end
local bC=mx+dir*ab(ap(0,off))if P(bC)<=TX-N then
b.x=bC
b.vx=dir*ap(P(b.vx),bk)end
end
aI(b)G.rails(b)dx,dz=b.x-mx,b.z-mz
d=ab(dx*dx+dz*dz)if d<J-1 and s~=nil and s.own then
if d<1e-6 then dx,dz,d=0,(b.z>=0 and 1 or-1),1 end
s.x1,s.z1=b.x-dx/d*J,b.z-dz/d*J
s.blocked=true
end
return ap(j,1)end
function G.tick_puck(b,aq)
local hits={}
local n=aa.SUB
local bL=1/(30*n)aq=aq or{}b.bounced=nil
local aD=nil
b.y,b.vy,b.ux,b.uy,b.uz=az,0,0,1,0
for k=1,n do
b.sinceHit,b.sinceRail=(b.sinceHit or 99)+1,(b.sinceRail or 99)+1
local f0=(k-1)/n
local first,who=bL,nil
for i,s in ipairs(aq)do
s.mvx,s.mvz=(s.x1-s.x0)*30,(s.z1-s.z0)*30
local b4,b5=s.x0+(s.x1-s.x0)*f0,s.z0+(s.z1-s.z0)*f0
s.mx,s.mz=b4,b5
local bM,bN=b.x-b4,b.z-b5
if bM*bM+bN*bN>=J*J then
local t=aB(bM,bN,b.vx-s.mvx,b.vz-s.mvz,J)if t~=nil and t<first then first,who=t,i end
end
end
b.x,b.z=b.x+b.vx*first,b.z+b.vz*first
local rest=bL-first
if who~=nil then
local s=aq[who]hits[who]=ap(hits[who]or 0,aJ(b,s.mx+s.mvx*first,s.mz+s.mvz*first,s.mvx,s.mvz))b.x,b.z=b.x+b.vx*rest,b.z+b.vz*rest
end
aD=ap(aD or 0,G.rails(b))
local keep=1-aa.DRAG*bL
b.vx,b.vz=b.vx*keep,b.vz*keep
if b.vx*b.vx+b.vz*b.vz<aa.STOP*aa.STOP then b.vx,b.vz=0,0 end
for i,s in ipairs(aq)do
local f1=k/n
local cw,cy=s.x0+(s.x1-s.x0)*f1,s.z0+(s.z1-s.z0)*f1
local j=G.unpin(b,s,cw,cy,s.mvx,s.mvz)if j>0 then hits[i]=ap(hits[i]or 0,j)end
if s.blocked then
s.x0,s.z0=s.x1,s.z1
s.blocked=nil
end
end
end
if(aD or 0)>250 then b.bounced=aD end
return hits
end
local function sweep(bt,x0,z0,own)return{x0=x0,z0=z0,x1=bt.x,z1=bt.z,vx=(bt.x-x0)*30,vz=(bt.z-z0)*30,own=own}end
local function ah()return OF.util.optional("get_network_area_timer",0)or 0 end
function G.forward(q,b6)
local c={x=q.x,y=q.y,z=q.z,vx=q.vx,vy=q.vy,vz=q.vz,ux=0,uy=1,uz=0,wy=0}for _=1,O.clamp(floor(b6 or 0),0,G.LAG_MAX)do G.tick_puck(c)end
return c
end
G.EXTRAP={on=true,most=90,ease=0.8}G.xstat={starved=0,back=0,bigBack=0}
function G.watch_puck(n,v,cA,ty,cB)
local aK=v.carry or{}v.carry=aK
local x,y,z,aG=cA,ty,cB,false
local S=O.tracks["pb"..n]if G.EXTRAP.on and S~=nil and S.snaps~=nil and#S.snaps>=2 and S.rt~=nil and v.phase=="play"then
local av,aW=S.snaps[#S.snaps],S.snaps[#S.snaps-1]
local h=S.rt-av.t
local dt=av.t-aW.t
local q=v.pAt
local vx,vy,vz=nil,nil,nil
if q~=nil and q.vx~=nil and q.vz~=nil then vx,vy,vz=q.vx,q.vy or 0,q.vz
elseif dt>0 and dt<=20 then
vx,vy,vz=(av.x-aW.x)/dt*30,(av.y-aW.y)/dt*30,(av.z-aW.z)/dt*30
end
if h>O.TRACK.reach and vx~=nil then
aG=true
h=min(h,G.EXTRAP.most)
local c={x=av.x,y=av.y,z=av.z,vx=vx,vy=vy,vz=vz,ux=0,uy=1,uz=0,wy=0}
local whole=floor(h)
local bO,py,bP=c.x,c.y,c.z
for _=1,whole+1 do
bO,py,bP=c.x,c.y,c.z
G.tick_puck(c)end
local f=h-whole
x,y,z=bO+(c.x-bO)*f,py+(c.y-py)*f,bP+(c.z-bP)*f
G.xstat.starved=G.xstat.starved+1
end
end
if aK.was and not aG and aK.lx~=nil then
aK.ex,aK.ey,aK.ez=aK.lx-x,aK.ly-y,aK.lz-z
local d=ab(aK.ex*aK.ex+aK.ez*aK.ez)if d>2 then G.xstat.back=G.xstat.back+1 end
if d>15 then G.xstat.bigBack=G.xstat.bigBack+1 end
end
local k=G.EXTRAP.ease
aK.ex,aK.ey,aK.ez=(aK.ex or 0)*k,(aK.ey or 0)*k,(aK.ez or 0)*k
x,y,z=x+aK.ex,y+aK.ey,z+aK.ez
aK.lx,aK.ly,aK.lz,aK.was=x,y,z,aG
return x,y,z
end
function G.strike(b,bu)return G.unpin(b,nil,bu.x,bu.z,bu.vx or 0,bu.vz or 0)end
function G.nudge(b,bl)if b==nil or bl==nil then return false end
local dx,dz=b.x-bl.x,b.z-bl.z
local d=ab(dx*dx+dz*dz)
local aX=N+ad
if d>=aX then return false end
if d<1e-6 then dx,dz,d=0,(b.z>=0 and 1 or-1),1 end
b.x,b.z=bl.x+dx/d*aX,bl.z+dz/d*aX
b.x=O.clamp(b.x,-TX+N,TX-N)b.z=O.clamp(b.z,-TZ+N,TZ-N)return true
end
function G.serve_touch(b,s)if b==nil or s==nil then return false end
local dx,dz=s.x1-s.x0,s.z1-s.z0
local bn=dx*dx+dz*dz
if bn<0.25 then return false end
local u=O.clamp(((b.x-s.x0)*dx+(b.z-s.z0)*dz)/bn,0,1)
local b7,qz=s.x0+dx*u-b.x,s.z0+dz*u-b.z
return b7*b7+qz*qz<J*J
end
local function aw(M,cC,op)
local b=M.b
b.vx,b.vy,b.vz,b.y=0,0,0,az
G.nudge(b,cC)G.nudge(b,op)end
G.rest_puck=aw
local function aN(z)return{x=0,y=az,z=z or 0,vx=0,vy=0,vz=0,ux=0,uy=1,uz=0,wy=0}end
local function R(bQ)return bQ==1 and 1 or-1 end
G.side_of=R
local function U(b8,own)return{ser=b8 or 1,own=own or 1,b=aN(R(own or 1)*TZ*0.45),sa=0,sb=0,phase="play",rest=0,heard={}}end
G.new_match=U
local function ax(aS,bR)
local s=R(bR)aS.x=O.clamp(aS.x,-TX+ad,TX-ad)if s>0 then aS.z=O.clamp(aS.z,ad,TZ-ad)else aS.z=O.clamp(aS.z,-TZ+ad,-ad)end
local b9,cD=ao(aS.x,aS.z,ad)if b9~=nil then aS.x,aS.z=b9,cD end
end
G.LEVELS={{name="Easy",speed=0.42,shot=0.7,grip=0.16,react=9,err=170,bank=0.1},{name="Normal",speed=0.62,shot=0.85,grip=0.26,react=5,err=90,bank=0.25},{name="Hard",speed=0.82,shot=0.95,grip=0.38,react=2,err=40,bank=0.35},{name="Ace",speed=1.0,shot=1.0,grip=0.55,react=0,err=12,bank=0.45},}G.LEVEL_START=2
function G.cross_x(q,zl)if P(q.vz)<1 then return nil end
local t=(zl-q.z)/q.vz
if t<0 then return nil end
local w=TX-N
local x=(q.x+q.vx*t+w)%(4*w)if x>2*w then x=4*w-x end
return x-w,t
end
local function aT(x,z,s)return P(x)<=TX-ad and z*s>=ad and z*s<=TZ-ad
end
function G.bot(al,b,bo,level,T,bD)T=T or{}
local L=G.LEVELS[level or G.LEVEL_START]or G.LEVELS[G.LEVEL_START]
local s=R(bo)T.seen=T.seen or{}T.f=(T.f or 0)+1
T.seen[T.f%16]={x=b.x,z=b.z,vx=b.vx,vz=b.vz}
local q=T.seen[(T.f-L.react)%16]or T.seen[T.f%16]
local top=G.MALLET_MAX*L.speed
local aE=s*(TZ-ad*2.6)
local tx,tz,aY=q.x*0.3,aE,false
local bE=ab(q.vx*q.vx+q.vz*q.vz)
local a1=q.z*s>0
local bp=q.vz*s>120
if a1 and bE<260 then T.slow=(T.slow or 0)+1 else T.slow=0 end
local dx,dz=q.x-al.x,q.z-al.z
local near=dx*dx+dz*dz<(J+12)^2
if(T.back or 0)>0 then
T.back=T.back-1
tx,tz=al.x+(al.x>=q.x and 1 or-1)*60,aE
elseif bp and bE>700 then
local ca=G.cross_x(q,aE)if ca~=nil then
T.gerr=T.gerr or(math.random()-0.5)*L.err
tx,tz,aY=ca+T.gerr,aE,true
end
elseif a1 then
T.gerr=nil
if T.aim==nil then
local bank=math.random()<L.bank and(math.random()<0.5 and-1 or 1)or 0
local away=bD~=nil and(bD.x>=0 and-1 or 1)*(aA-N)*0.85 or 0
T.aim={x=away+(math.random()-0.5)*2*L.err*0.6,bank=bank}end
local gx,gz=T.aim.x,-s*TZ
if T.aim.bank~=0 then gx=T.aim.bank*2*(TX-N)-gx end
local ux,uz=gx-q.x,gz-q.z
local ul=ab(ux*ux+uz*uz)ux,uz=ux/ul,uz/ul
local cb,cc=q.x-ux*(J+30),q.z-uz*(J+30)
local rx,rz=al.x-q.x,al.z-q.z
local bb=rx*ux+rz*uz
local aU=rx*-uz+rz*ux
if not aT(cb,cc,s)or(T.slow or 0)>45 then
tx,tz,aY=q.x-(q.x>=0 and 1 or-1)*10,q.z-s*10,true
if near then T.back,T.aim,T.slow=14,nil,0 end
elseif bb<-J*0.55 and P(aU)<J*0.45 then
tx,tz,aY=q.x+ux*140,q.z+uz*140,true
top=G.MALLET_MAX*L.shot
if near then T.back,T.aim=10,nil end
elseif bb>-J*0.3 then
local sd=aU>=0 and 1 or-1
tx,tz=q.x-uz*sd*(J+70)-ux*50,q.z+ux*sd*(J+70)-uz*50
else
tx,tz=cb,cc
end
else
T.aim,T.gerr=nil,nil
tx,tz=O.clamp(q.x*0.4,-TX*0.5,TX*0.5),aE
end
tx=O.clamp(tx,-TX+ad,TX-ad)
local ex,ez=tx-al.x,tz-al.z
local d=ab(ex*ex+ez*ez)
local cd,ce=0,0
if d>1 then
local want=aY and top or min(top,d*7)cd,ce=ex/d*want,ez/d*want
end
al.vx=(al.vx or 0)+(cd-(al.vx or 0))*L.grip
al.vz=(al.vz or 0)+(ce-(al.vz or 0))*L.grip
al.x,al.z=al.x+al.vx/30,al.z+al.vz/30
ax(al,bo)return T
end
local ai={key="puck",name="Puck Rush",word="Play",body="of_cm_puck_geo",col="of_cm_puck_col",lights={"of_cm_puck_bulbs_a_geo","of_cm_puck_bulbs_b_geo"},seats={{0,D.halfL+D.rail+42,180},{0,-(D.halfL+D.rail+42),0}},labelUp=170,sounds=G.SOUNDS,}G.def=ai
local V={}G.V=V
local function other(bS)return bS==1 and 2 or 1 end
function ai.start(me)me.mine={x=0,z=R(me.seat)*TZ*0.7,vx=0,vz=0}me.opp={x=0,z=-R(me.seat)*TZ*0.7,vx=0,vz=0}me.oppLi=O.player_at(me.n,other(me.seat))me.hadOpp=me.oppLi~=nil
if me.seat==1 or not me.hadOpp then
me.M=U(1,me.seat)else
me.M=U(0,1)end
me.practice=not me.hadOpp
me.level=me.level or G.LEVEL_START
me.botS={}me.sent,me.force=0,0
me.reported=false
end
function ai.stop(me)O.stream("-",0,true)end
local function ae(M,name)M.heard[name]=true end
local function a7(me)
local v=V[me.n]if v==nil or v.m==nil then return nil end
return v
end
function ai.frame(m,me,bq)
local M=me.M
M.heard={}M.ex,M.ez=(M.ex or 0)*G.PUCK_EASE,(M.ez or 0)*G.PUCK_EASE
local aj,s=me.seat,R(me.seat)
local aZ=O.player_at(me.n,other(aj))
local aF=aZ~=nil
if aF~=me.hadOpp or aZ~=me.oppLi then
me.hadOpp,me.oppLi=aF,aZ
me.practice=not aF
if not aF then
me.M=U(M.ser+1,aj)elseif aj==1 then
me.M=U(M.ser+1,1)me.force=10
else
me.M=U(0,1)end
M=me.M
M.heard={}me.reported=false
end
local mt=me.mine
local cf,cg=mt.x,mt.z
local ch,ci=bq.stickX/64*G.MALLET_MAX*s,-bq.stickY/64*G.MALLET_MAX*s
mt.vx=mt.vx+(ch-mt.vx)*G.MALLET_GRIP
mt.vz=mt.vz+(ci-mt.vz)*G.MALLET_GRIP
mt.x,mt.z=mt.x+mt.vx/30,mt.z+mt.vz/30
ax(mt,aj)
local X=sweep(mt,cf,cg,true)mt.dx,mt.dz=X.vx,X.vz
if me.practice and OF.util.has_flag(bq.pressed,Z_TRIG or 0x2000)then
me.level=me.level%#G.LEVELS+1
me.botS={}end
local op=me.opp
local bF,bG=op.x,op.z
if me.practice then
me.botS=G.bot(op,M.b,other(aj),me.level,me.botS,mt)else
local v=a7(me)if v~=nil and v.m[other(aj)]~=nil then
local q=v.m[other(aj)]op.vx,op.vz=q.vx,q.vz
op.x=op.x+(q.x-op.x)*G.MALLET_EASE
op.z=op.z+(q.z-op.z)*G.MALLET_EASE
end
end
local ak=me.practice or M.own==aj
if M.phase=="goal"then
M.rest=M.rest-1
if ak and(M.rest<=0 or G.serve_touch(M.b,X))then
M.phase="play"M.ser=M.ser+1
M.rest=0
ae(M,"serve")me.force=10
else
aw(M,mt,op)end
end
if M.phase=="goal"then
elseif M.phase=="over"then
M.rest=M.rest-1
aw(M,mt,op)if not me.reported and not me.practice then
me.reported=true
O.ask("result",M.sa,M.sb)end
if M.rest<=0 and(aj==1 or me.practice)then
me.M=U(M.ser+1,1)me.force=10
me.reported=false
M=me.M
M.heard={}end
elseif ak and M.ser>0 then
local b=M.b
local hits=G.tick_puck(b,{X,sweep(op,bF,bG)})mt.x,mt.z=X.x1,X.z1
if b.bounced then ae(M,"rail")end
local j=hits[1]or 0
if j>0 then M.hitClk=ah()end
if me.practice then j=ap(j,hits[2]or 0)end
if j>400 then ae(M,"hit")end
if P(b.z)>TZ+N and P(b.x)<aA then
local aC=b.z>0 and 1 or 2
if aC==1 then M.sb=M.sb+1 else M.sa=M.sa+1 end
M.ser=M.ser+1
M.own=aC
ae(M,"goal")me.force=10
if M.sa>=G.WIN or M.sb>=G.WIN then
M.phase,M.rest="over",G.OVER_REST
ae(M,"over")else
M.phase,M.rest="goal",G.GOAL_REST
end
M.b=aN(R(aC)*TZ*0.45)elseif not me.practice and b.z*s<-40 then
M.own=other(aj)M.ser=M.ser+1
me.force=10
end
elseif not ak and M.ser>0 then
local b=M.b
local hits=G.tick_puck(b,{X,sweep(op,bF,bG)})mt.x,mt.z=X.x1,X.z1
if(hits[1]or 0)>0 and M.phase=="play"then
M.hitClk=ah()M.own=aj
M.ser=M.ser+1
me.force=10
if hits[1]>400 then ae(M,"hit")end
end
end
for name in pairs(M.heard)do O.sound(me.sp,name,M.b.x/G.TS,D.top,M.b.z/G.TS)end
me.heard=me.heard or{}for name in pairs(M.heard)do me.heard[name]=true end
local f=O.now()if f%G.SEND_EVERY==0 or(me.force or 0)>0 then
local d=string.format("%.0f,%.0f,%.0f,%.0f",floor(mt.x),floor(mt.z),floor(mt.dx or 0),floor(mt.dz or 0))if ak or(me.force or 0)>0 then
local b=M.b
d=d..string.format("|%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%s,%.0f",M.ser,M.own,floor(b.x),floor(b.y),floor(b.z),floor(b.vx),floor(b.vy),floor(b.vz),M.sa,M.sb,me.practice and string.upper(string.sub(M.phase,1,1))or string.sub(M.phase,1,1),ah()%10000)end
local cE=OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,me.heard)or 0
me.heard={}O.stream(d,cE,true)if(me.force or 0)>0 then me.force=me.force-1 end
end
end
local a2={p="play",g="goal",o="over"}
function ai.hear(a3,am,from,d,sn,t)
local v=V[a3.n]or{m={}}V[a3.n]=v
local pair=tostring(O.player_at(a3.n,1))..":"..tostring(O.player_at(a3.n,2))if v.pair~=pair then
v.pair,v.ser,v.own,v.b,v.dx,v.dz,v.sa,v.sb,v.phase=pair,nil,nil,nil,nil,nil,nil,nil,nil
end
if d=="-"then v.m[am]=nil return end
local a,rest=string.match(d,"^([^|]*)|?(.*)$")
local cj,cF,ck,cl=string.match(a or"","^(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+)$")if cj~=nil then
local q=v.m[am]or{}q.x,q.z,q.vx,q.vz=tonumber(cj),tonumber(cF),tonumber(ck),tonumber(cl)v.m[am]=q
O.track_put("pm"..a3.n..":"..am,t,q.x,0,q.z,0)end
if rest~=nil and rest~=""then
local ay,own,cG,py,cH,cI,cJ,cK,sa,cL,ph,a4=string.match(rest,"^(%d+),(%d),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+),(%a),?(%d*)$")ay=tonumber(ay)if ay~=nil and(v.ser==nil or ay>=v.ser)then
local aL=ph~=string.lower(ph)ph=string.lower(ph)v.ser,v.own,v.sa,v.sb,v.phase=ay,tonumber(own),tonumber(sa),tonumber(cL),a2[ph]or"play"
local q={x=tonumber(cG),y=tonumber(py),z=tonumber(cH),vx=tonumber(cI),vy=tonumber(cJ),vz=tonumber(cK)}
local br="pb"..a3.n
local a8=O.area_sent(a4,from)if tonumber(own)==am or a8==nil or aL then
if(a8==nil and v.pFrom~=am)or(a2[string.lower(ph or"p")]or"play")~="play"or(v.pAt~=nil and(q.x-v.pAt.x)^2+(q.z-v.pAt.z)^2>900*900)then
O.track_drop(br)end
v.pFrom,v.pAt=am,q
O.track_put(br,a8 or t,q.x,q.y,q.z,0)end
local aO=tonumber(a4)~=nil and O.area_lag(a4,from)or 0
if aO>G.LAG_MAX*4 or aO<0 then aO=0 end
v.lag=aO
if v.phase=="play"and aO>0 then q=G.forward(q,aO)end
v.b=q
v.at=O.now()v.from=am
local me=O.me()if me~=nil and me.n==a3.n and me.M~=nil and am~=me.seat and not me.practice and not aL then
local M=me.M
local bw=ay==M.ser and v.own~=me.seat and M.own~=me.seat and M.phase=="play"and v.phase=="play"if ay>M.ser and M.own==me.seat and v.own==am and M.phase=="play"and v.phase=="play"and M.hitClk~=nil and tonumber(a4)~=nil
and(M.hitClk-tonumber(a4)+aO+2)%10000<5000
and(ah()-M.hitClk)%10000<=G.LAG_MAX*2 then
M.ser=ay+1
me.force=10
elseif ay>M.ser or(ay==M.ser and v.own~=me.seat and M.own~=me.seat)then
M.ser,M.own,M.sa,M.sb=ay,v.own,v.sa,v.sb
local ag,aP=v.phase,M.phase
if ag~=M.phase and ag~="play"then
M.rest=ag=="over"and G.OVER_REST or G.GOAL_REST
end
M.phase=ag
local b,q=M.b,v.b
local k=1
if bw and(q.x-b.x)^2+(q.z-b.z)^2<300*300 then k=0.5 end
local a9=v.own==me.seat and aP=="play"and ag=="play"and b.z*R(me.seat)>0
if a9 then q=b k=0 end
local bT,bU=b.x,b.z
b.x,b.z=b.x+(q.x-b.x)*k,b.z+(q.z-b.z)*k
local bV,bW=(M.ex or 0)+bT-b.x,(M.ez or 0)+bU-b.z
if aP=="play"and ag=="play"and bV*bV+bW*bW<G.ERR_MAX*G.ERR_MAX then
M.ex,M.ez=bV,bW
else
M.ex,M.ez=0,0
end
b.y,b.vx,b.vy,b.vz=q.y,q.vx,q.vy,q.vz
b.ux,b.uy,b.uz=0,1,0
end
end
end
end
if(sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
local b=v.b or{x=0,z=0}
OF.cabinet.each_sound(G.SOUND_NAMES,sn,function(name)O.sound(a3,name,b.x/G.TS,D.top,b.z/G.TS)end)end
end
function ai.parts(a_)return{puck=O.piece("of_cm_puck_puck_geo",a_.x,a_.y,a_.z),m1=O.piece("of_cm_puck_mallet_geo",a_.x,a_.y,a_.z),m2=O.piece("of_cm_puck_mallet2_geo",a_.x,a_.y,a_.z),}end
function ai.unparts(cM)O.drop(cM.puck);O.drop(cM.m1);O.drop(cM.m2)end
local function put(cN,key,geo,bx,x,y,z,yaw)if O.gone(cN[key])then cN[key]=O.piece(geo,bx.x,bx.y,bx.z)end
O.place(cN[key],bx,x/G.TS,D.top+y/G.TS,z/G.TS,yaw or 0)end
function ai.draw(sp,cO,now)
local me=O.me()
local b,m1,m2=nil,nil,nil
if me~=nil and me.n==sp.n and me.M~=nil then
local M=me.M
b={x=M.b.x+(M.ex or 0),y=M.b.y,z=M.b.z+(M.ez or 0)}if me.seat==1 then m1,m2=me.mine,me.opp else m1,m2=me.opp,me.mine end
else
local v=V[sp.n]
local live=v~=nil and(O.view(sp.n,1)~=nil or O.view(sp.n,2)~=nil)if live then
if v.b~=nil then
local cm,cP,cQ=O.track_at("pb"..sp.n)if cm~=nil then
local cR,wy,cS=G.watch_puck(sp.n,v,cm,cP,cQ)b={x=cR,y=wy,z=cS}else
local bH=(now-(v.at or now))/30
v.dx=(v.dx or v.b.x)+((v.b.x+v.b.vx*bH)-(v.dx or v.b.x))*0.5
v.dz=(v.dz or v.b.z)+((v.b.z+v.b.vz*bH)-(v.dz or v.b.z))*0.5
b={x=v.dx,y=v.b.y,z=v.dz}end
end
local function a5(bs)
local q=v.m[bs]if q==nil then return nil end
local x,_,z=O.track_at("pm"..sp.n..":"..bs)return x~=nil and{x=x,z=z}or q
end
m1=a5(1)m2=a5(2)end
end
b=b or{x=0,y=az,z=0}m1=m1 or{x=0,z=TZ*0.75}m2=m2 or{x=0,z=-TZ*0.75}put(cO,"puck","of_cm_puck_puck_geo",sp,b.x,(b.y or az)-az,b.z,floor(now*300)%0x10000)put(cO,"m1","of_cm_puck_mallet_geo",sp,m1.x,0,m1.z)put(cO,"m2","of_cm_puck_mallet2_geo",sp,m2.x,0,m2.z)end
function ai.camera(me)
local cn,s=me.sp,R(me.seat)
local cT,py,cU=O.to_world(cn,0,330,s*(D.halfL+215))
local fx,fy,fz=O.to_world(cn,0,D.top-10,-s*25)return cT,py,cU,fx,fy,fz,0.2
end
function ai.pose(m,cY,cV)return CHAR_ANIM_IDLE_HEAD_CENTER
end
local function aH(n,bX)
local li=O.player_at(n,bX)
local np=li~=nil and gNetworkPlayers[li]or nil
return np~=nil and np.name or nil
end
function ai.hud(me)
local H,sw,sh=O.hud_begin()if H==nil then return end
local M=me.M
local aM=me.seat==1 and M.sa or M.sb
local a6=me.seat==1 and M.sb or M.sa
local aV=me.practice and OF.lang.t("House")or(aH(me.n,other(me.seat))or"?")
local bottom=O.top(H,{label=OF.lang.t("You"),score=aM},{label=aV,score=a6},
OF.lang.fill("To @",tostring(G.WIN)))
local aQ,aR=nil,"ink"if M.ser==0 then
aQ=OF.lang.t("Waiting for the other end's serve")elseif M.phase=="goal"then
aQ,aR=OF.lang.t("GOAL"),"gold"elseif M.phase=="over"then
local won=aM>a6
aQ=won and OF.lang.t("You win the match")or OF.lang.fill("@ wins the match",aV)aR=won and"gold"or"ink"elseif me.practice then
aQ,aR=OF.lang.fill("Practice against the house (@) - a second player takes the other end",
OF.lang.t((G.LEVELS[me.level or G.LEVEL_START]or G.LEVELS[1]).name)),"mute"end
O.line(H,sw,bottom+10,aQ,aR=="gold"and"gold"or"accent",aR)if me.paid~=nil and O.now()-me.paid.at<150 then
O.line(H,sw,bottom+54,OF.lang.fill("+@ coins",tostring(me.paid.coins)),"gold","gold")end
O.card(H,sw,sh,OF.lang.t("Coins for a match"),{{OF.lang.fill("Win: @ coins",tostring(G.PAY_WIN))},{OF.lang.t("Lose: 1 coin per 3 goals")},{OF.lang.t("Practice pays nothing"),"mute"},{OF.lang.t("Arcade coins: 50 a day at most"),"mute"}})
local bd={{"move",OF.lang.t("Mallet")},{"use",OF.lang.t("Step off")}}if me.practice then table.insert(bd,2,{"crouch",OF.lang.t("House level")})end
H.hints(bd)end
function ai.watch(bY,cp)
local v=V[bY.n]
local H,cW,cX=O.hud_begin()if H==nil or v==nil then return end
local a,b=aH(bY.n,1)or OF.lang.t("House"),aH(bY.n,2)or OF.lang.t("House")O.watch_plate(H,cW,cX,OF.lang.fill("@ - @",a,b),
OF.lang.fill("@ : @",tostring(v.sa or 0),tostring(v.sb or 0)))end
local Hs={said={}}G.Hs=Hs
function ai.host_ask(g,co,n,ba,bZ,a,b)if bZ~="result"then return false end
local sa,sb=floor(a),floor(b)if(sa~=G.WIN and sb~=G.WIN)or sa>G.WIN or sb>G.WIN or sa==sb then return false end
local f=O.now()
local was=Hs.said[n]if was==nil or was.seat==ba or f-was.at>15*30 then
Hs.said[n]={g=g,li=co,seat=ba,sa=sa,sb=sb,at=f}return true
end
Hs.said[n]=nil
if was.sa~=sa or was.sb~=sb then return false end
for _,who in ipairs({{g=g,li=co,seat=ba},{g=was.g,li=was.li,seat=was.seat}})do
local mine=who.seat==1 and sa or sb
local coins=mine>=G.WIN and G.PAY_WIN or floor(mine/G.PAY_STEP)
local bz=O.pay(OF.util.local_from_global(who.g)or who.li,coins)O.tell(who.g,n,"paid",bz,mine)end
return true
end
function ai.tell(n,b_,a,b)
local me=O.me()if b_=="paid"and me~=nil and me.n==n and a>0 then me.paid={coins=a,at=O.now()}end
end
O.register_kind(ai)
function G.ready()return true
end
