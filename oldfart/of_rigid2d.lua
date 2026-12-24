OF=OF or{}
OF.rigid2d=OF.rigid2d or{}
local X=OF.rigid2d
local b6,G,a3,a4,a5,min=math.sqrt,math.abs,math.cos,math.sin,math.max,math.min
X.K={G=1800,ITER=8,BETA=0.2,SLOP=1.0,MAX_PUSH=300,MU=0.6,MU_GROUND=0.8,LIN_SLEEP=3,ANG_SLEEP=0.04,TIME_TO_SLEEP=0.5,LIN_DAMP=0.02,ANG_DAMP=0.05,DENSITY=1/10000,WARM_MATCH=6,MARGIN=2,}
local K=X.K
function X.world(aQ)aQ=aQ or{}return{bodies={},contacts={},prev={},spare={},asleep=false,still=0,g=aQ.g or K.G,steps=0,rows=0,nextId=0}end
local function refresh(b)b.c,b.s=a3(b.a),a4(b.a)end
local function ah(b)
local m,mx,my=0,0,0
for _,r in ipairs(b.rects)do
local rm=4*r.hw*r.hh*K.DENSITY
r.m=rm
m,mx,my=m+rm,mx+rm*r.lx,my+rm*r.ly
end
if m<=0 then m=1 end
mx,my=mx/m,my/m
local I=0
for _,r in ipairs(b.rects)do
r.lx,r.ly=r.lx-mx,r.ly-my
I=I+r.m*((4*r.hw*r.hw+4*r.hh*r.hh)/12+r.lx*r.lx+r.ly*r.ly)end
for _,p in ipairs(b.parts)do p.ox,p.oy=p.ox-mx,p.oy-my end
b.x,b.y=b.x+b.c*mx-b.s*my,b.y+b.s*mx+b.c*my
b.m,b.I=m,I
if b.fixed then
b.invM,b.invI=0,0
else
b.invM,b.invI=1/m,(I>0)and 1/I or 0
end
end
function X.add(W,bf,x,y,a,tag,fixed,vx,vy)W.nextId=W.nextId%4095+1
local b={id=W.nextId,x=x,y=y,a=a or 0,vx=vx or 0,vy=vy or 0,w=0,rects={},parts={{tag=tag,ox=0,oy=0,oa=0}},fixed=fixed==true}refresh(b)for _,q in ipairs(bf)do
b.rects[#b.rects+1]={lx=(q[1]+q[3])/2,ly=(q[2]+q[4])/2,hw=G(q[3]-q[1])/2,hh=G(q[4]-q[2])/2,la=0}end
ah(b)W.bodies[#W.bodies+1]=b
if not b.fixed then X.wake(W)end
return b
end
function X.weld(W,A,B)if A==nil or B==nil or A==B then return A end
local b7,py=A.vx*A.m+B.vx*B.m,A.vy*A.m+B.vy*B.m
local aM=A.m+B.m
local function aN(lx,ly,owner)
local wx=owner.x+owner.c*lx-owner.s*ly
local wy=owner.y+owner.s*lx+owner.c*ly
local dx,dy=wx-A.x,wy-A.y
return A.c*dx+A.s*dy,-A.s*dx+A.c*dy
end
local da=B.a-A.a
for _,r in ipairs(B.rects)do
local b8,b9=aN(r.lx,r.ly,B)A.rects[#A.rects+1]={lx=b8,ly=b9,hw=r.hw,hh=r.hh,la=r.la+da}end
for _,p in ipairs(B.parts)do
local ox,oy=aN(p.ox,p.oy,B)A.parts[#A.parts+1]={tag=p.tag,ox=ox,oy=oy,oa=p.oa+da}end
A.fixed=A.fixed or B.fixed
ah(A)if not A.fixed then
A.vx,A.vy=b7/aM,py/aM
end
X.remove(W,B)X.wake(W)return A
end
function X.remove(W,b)for i,o in ipairs(W.bodies)do
if o==b then
table.remove(W.bodies,i)X.wake(W)return true
end
end
return false
end
function X.wake(W)W.asleep,W.still=false,0
end
function X.pose(b,part)part=part or b.parts[1]return b.x+b.c*part.ox-b.s*part.oy,b.y+b.s*part.ox+b.c*part.oy,b.a+part.oa
end
local function aO(b)
local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
for _,r in ipairs(b.rects)do
local cx=b.x+b.c*r.lx-b.s*r.ly
local cy=b.y+b.s*r.lx+b.c*r.ly
local ra=b.a+r.la
local ca,sa=G(a3(ra)),G(a4(ra))
local ex,ey=ca*r.hw+sa*r.hh,sa*r.hw+ca*r.hh
if cx-ex<x0 then x0=cx-ex end
if cx+ex>x1 then x1=cx+ex end
if cy-ey<y0 then y0=cy-ey end
if cy+ey>y1 then y1=cy+ey end
end
b.bx0,b.by0,b.bx1,b.by1=x0,y0,x1,y1
end
X.bounds=aO
local function a6(out,bg,bh,bN,bI,by,bid,bO,bP,off,a7)
local n=0
local d0=bO*bg+bP*bh-off
local d1=bO*bI+bP*by-off
if d0<=0 then n=n+1;out[n*3-2],out[n*3-1],out[n*3]=bg,bh,bN end
if d1<=0 then n=n+1;out[n*3-2],out[n*3-1],out[n*3]=bI,by,bid end
if d0*d1<0 then
local u=d0/(d0-d1)n=n+1
out[n*3-2],out[n*3-1],out[n*3]=bg+u*(bI-bg),bh+u*(by-bh),a7
end
return n
end
local C1,C2={},{}
local function aG(aR,aS,ac,as,aw,ai,bx,by,bc,bs,aj,ak,bJ)
local dpx,aV=bx-aR,by-aS
local bk,bl=ac*dpx+as*aV,-as*dpx+ac*aV
local bn,bo=bc*dpx+bs*aV,-bs*dpx+bc*aV
local bQ,bR=ac*bc+as*bs,-ac*bs+as*bc
local bS,bT=-as*bc+ac*bs,as*bs+ac*bc
local bp,bq,br,bt=G(bQ),G(bR),G(bS),G(bT)
local aP=G(bk)-aw-(bp*aj+bq*ak)
local aC=G(bl)-ai-(br*aj+bt*ak)
local M=K.MARGIN
if aP>M or aC>M then return end
local aD=G(bn)-(bp*aw+br*ai)-aj
local aE=G(bo)-(bq*aw+bt*ai)-ak
if aD>M or aE>M then return end
local a8,aT=0.95,0.01
local axis,aH=1,aP
local nx,ny
if bk>0 then nx,ny=ac,as else nx,ny=-ac,-as end
if aC>a8*aH+aT*ai then
axis,aH=2,aC
if bl>0 then nx,ny=-as,ac else nx,ny=as,-ac end
end
if aD>a8*aH+aT*aj then
axis,aH=3,aD
if bn>0 then nx,ny=bc,bs else nx,ny=-bc,-bs end
end
if aE>a8*aH+aT*ak then
axis,aH=4,aE
if bo>0 then nx,ny=-bs,bc else nx,ny=bs,-bc end
end
local P,R,al,ad,ae,J,N,O
local ix,iy,ic,is,T,U
if axis==1 then
P,R=nx,ny
al=aR*P+aS*R+aw
ad,ae=-as,ac
J=aR*ad+aS*ae
N,O=-J+ai,J+ai
ix,iy,ic,is,T,U=bx,by,bc,bs,aj,ak
elseif axis==2 then
P,R=nx,ny
al=aR*P+aS*R+ai
ad,ae=ac,as
J=aR*ad+aS*ae
N,O=-J+aw,J+aw
ix,iy,ic,is,T,U=bx,by,bc,bs,aj,ak
elseif axis==3 then
P,R=-nx,-ny
al=bx*P+by*R+aj
ad,ae=-bs,bc
J=bx*ad+by*ae
N,O=-J+ak,J+ak
ix,iy,ic,is,T,U=aR,aS,ac,as,aw,ai
else
P,R=-nx,-ny
al=bx*P+by*R+ak
ad,ae=bc,bs
J=bx*ad+by*ae
N,O=-J+aj,J+aj
ix,iy,ic,is,T,U=aR,aS,ac,as,aw,ai
end
local bu,bw=-(ic*P+is*R),-(-is*P+ic*R)
local aI,aJ,aK,aL,e
if G(bu)>G(bw)then
if bu>0 then aI,aJ,aK,aL,e=T,-U,T,U,1
else aI,aJ,aK,aL,e=-T,U,-T,-U,3 end
else
if bw>0 then aI,aJ,aK,aL,e=T,U,-T,U,2
else aI,aJ,aK,aL,e=-T,-U,T,-U,4 end
end
local bU,bV=ix+ic*aI-is*aJ,iy+is*aI+ic*aJ
local bW,bX=ix+ic*aK-is*aL,iy+is*aK+ic*aL
local n1=a6(C1,bU,bV,e*2,bW,bX,e*2+1,-ad,-ae,N+M,20)if n1<2 then return end
local n2=a6(C2,C1[1],C1[2],C1[3],C1[4],C1[5],C1[6],ad,ae,O+M,30)if n2<2 then return end
for i=1,2 do
local px,py,id=C2[i*3-2],C2[i*3-1],C2[i*3]
local s=P*px+R*py-al
if s<=M then
bJ(px-s*P,py-s*R,nx,ny,s,axis*64+id)end
end
end
X.collide=aG
local W_,A_,B_,bz,bA,bB
local function bK(cb,py,cc,cd,bY,a2)
local W=W_
local n=#W.contacts+1
local c=W.spare[#W.spare]if c~=nil then W.spare[#W.spare]=nil else c={}end
c.a,c.b,c.px,c.py,c.nx,c.ny,c.sep,c.mu=A_,B_,cb,py,cc,cd,bY,bB
c.key=((min(A_.id,B_.id)*4096+a5(A_.id,B_.id))*1024+(bz%32)*32+bA%32)*512+a2
c.pn,c.pt=0,0
W.contacts[n]=c
end
local function am(b,r)
local bZ=b.x+b.c*r.lx-b.s*r.ly
local b_=b.y+b.s*r.lx+b.c*r.ly
local b0=b.a+r.la
if r.la==0 then return bZ,b_,b.c,b.s end
return bZ,b_,a3(b0),a4(b0)end
local function aB(W)
local aq=W.prev
for k in pairs(aq)do aq[k]=nil end
for i,c in ipairs(W.contacts)do
aq[c.key]=c
W.contacts[i]=nil
end
local aa=W.bodies
for _,b in ipairs(aa)do aO(b)end
W_=W
for i=1,#aa do
local A=aa[i]for j=i+1,#aa do
local B=aa[j]if not(A.fixed and B.fixed)and A.bx0<=B.bx1+1 and B.bx0<=A.bx1+1
and A.by0<=B.by1+1 and B.by0<=A.by1+1 then
A_,B_=A,B
bB=(A.fixed or B.fixed)and K.MU_GROUND or K.MU
for ce,r in ipairs(A.rects)do
local cf,cg,ac,as=am(A,r)for rb,q in ipairs(B.rects)do
bz,bA=ce,rb
local ch,by,bc,ci=am(B,q)aG(cf,cg,ac,as,r.hw,r.hh,ch,by,bc,ci,q.hw,q.hh,bK)end
end
end
end
end
for _,c in ipairs(W.contacts)do
local o=aq[c.key]if o~=nil and G(o.px-c.px)+G(o.py-c.py)<K.WARM_MATCH then
c.pn,c.pt=o.pn,o.pt
end
end
for k,o in pairs(aq)do
W.spare[#W.spare+1]=o
aq[k]=nil
end
table.sort(W.contacts,function(p,q)return p.py<q.py end)end
local function apply(b,b1,py,rx,ry,aU)if b.invM==0 then return end
b.vx=b.vx+aU*b.invM*b1
b.vy=b.vy+aU*b.invM*py
b.w=b.w+aU*b.invI*(rx*py-ry*b1)end
function X.step(W,dt,ao)if W.asleep then return end
W.steps=W.steps+1
local g=W.g
local aF=W.bodies
local ld,cj=1-K.LIN_DAMP*dt,1-K.ANG_DAMP*dt
for _,b in ipairs(aF)do
if b.invM>0 then
b.vy=b.vy-g*dt
b.vx,b.vy,b.w=b.vx*ld,b.vy*ld,b.w*cj
end
end
aB(W)
local ag=W.contacts
local aW=1/dt
for _,c in ipairs(ag)do
local A,B=c.a,c.b
local ax,ay=c.px-A.x,c.py-A.y
local az,aA=c.px-B.x,c.py-B.y
c.r1x,c.r1y,c.r2x,c.r2y=ax,ay,az,aA
local bi,bj=c.nx,c.ny
local bC,bD=ax*bi+ay*bj,az*bi+aA*bj
local kn=A.invM+B.invM+A.invI*(ax*ax+ay*ay-bC*bC)+B.invI*(az*az+aA*aA-bD*bD)c.mn=kn>0 and 1/kn or 0
local tx,ty=bj,-bi
local bE,bF=ax*tx+ay*ty,az*tx+aA*ty
local kt=A.invM+B.invM+A.invI*(ax*ax+ay*ay-bE*bE)+B.invI*(az*az+aA*aA-bF*bF)c.mt=kt>0 and 1/kt or 0
if c.sep>0 then
c.bias=-c.sep*aW
else
c.bias=min(K.MAX_PUSH,K.BETA*aW*a5(0,-c.sep-K.SLOP))end
local b2,b3=c.pn*bi+c.pt*tx,c.pn*bj+c.pt*ty
apply(A,b2,b3,ax,ay,-1)apply(B,b2,b3,az,aA,1)end
for _=1,ao or K.ITER do
for _,c in ipairs(ag)do
local A,B=c.a,c.b
local aX,aY,aZ,a_=c.r1x,c.r1y,c.r2x,c.r2y
local bL,bM=c.nx,c.ny
local a9=B.vx-B.w*a_-A.vx+A.w*aY
local ba=B.vy+B.w*aZ-A.vy-A.w*aX
local vn=a9*bL+ba*bM
local a0=c.mn*(-vn+c.bias)
local bG=c.pn
c.pn=a5(bG+a0,0)a0=c.pn-bG
local Px,Py=a0*bL,a0*bM
apply(A,Px,Py,aX,aY,-1)apply(B,Px,Py,aZ,a_,1)a9=B.vx-B.w*a_-A.vx+A.w*aY
ba=B.vy+B.w*aZ-A.vy-A.w*aX
local b4,b5=bM,-bL
local vt=a9*b4+ba*b5
local a1=c.mt*(-vt)
local most=c.mu*c.pn
local bH=c.pt
local pt=bH+a1
if pt>most then pt=most elseif pt<-most then pt=-most end
c.pt=pt
a1=pt-bH
Px,Py=a1*b4,a1*b5
apply(A,Px,Py,aX,aY,-1)apply(B,Px,Py,aZ,a_,1)end
end
local av,spin=0,0
for _,b in ipairs(aF)do
if b.invM>0 then
b.x,b.y=b.x+dt*b.vx,b.y+dt*b.vy
b.a=b.a+dt*b.w
refresh(b)
local v=G(b.vx)+G(b.vy)if v>av then av=v end
if G(b.w)>spin then spin=G(b.w)end
end
end
W.rows=W.rows+#ag*(ao or K.ITER)if av<K.LIN_SLEEP and spin<K.ANG_SLEEP then
W.still=W.still+dt
if W.still>=K.TIME_TO_SLEEP then
W.asleep=true
for _,b in ipairs(aF)do b.vx,b.vy,b.w=0,0,0 end
end
else
W.still=0
end
end
function X.rects_of_cells(cells,h0,bb,half,bd)
local at={}
local rows={}for _,c in ipairs(cells)do
at[c[2]*4096+c[1]]=true
rows[c[2]]=true
end
local runs={}
local ab={}for r in pairs(rows)do ab[#ab+1]=r end
table.sort(ab)for _,r in ipairs(ab)do
local hs={}for _,c in ipairs(cells)do if c[2]==r then hs[#hs+1]=c[1]end end
table.sort(hs)
local i=1
while i<=#hs do
local s,e=hs[i],hs[i]while hs[i+1]~=nil and hs[i+1]==e+2 do i=i+1;e=hs[i]end
runs[#runs+1]={s=s,e=e,r0=r,r1=r}i=i+1
end
end
local ap=true
while ap do
ap=false
for i=1,#runs do
for j=1,#runs do
local p,q=runs[i],runs[j]if i~=j and p~=nil and q~=nil and p.s==q.s and p.e==q.e and q.r0==p.r1+1 then
p.r1=q.r1
table.remove(runs,j)ap=true
break
end
end
if ap then break end
end
end
local out={}for _,q in ipairs(runs)do
out[#out+1]={(q.s-h0)*half,(q.r0-bb)*bd,(q.e+2-h0)*half,(q.r1+1-bb)*bd}end
return out
end
function X.ready()return true
end
