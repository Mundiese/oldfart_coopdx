OF=OF or{}
OF.ballsim=OF.ballsim or{}
local G=OF.ballsim
local J,floor,N=math.sqrt,math.floor,math.abs
G.DT=1/240
G.STEPS=8
G.MOST=240*30
G.ALPHA="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local ag={}for k=1,64 do ag[string.sub(G.ALPHA,k,k)]=k-1 end
function G.enc2(v)v=floor(v+0.5)if v<0 then v=0 elseif v>4095 then v=4095 end
local hi,lo=floor(v/64),v%64
return string.sub(G.ALPHA,hi+1,hi+1)..string.sub(G.ALPHA,lo+1,lo+1)end
function G.dec2(s,at)
local a2,a3=ag[string.sub(s,at,at)],ag[string.sub(s,at+1,at+1)]if a2==nil or a3==nil then return nil end
return a2*64+a3
end
G.POOL={G=1158,MU_S=0.2,MU_R=0.022,SIDE_DECEL=70,STOP=2.5,E_BALL=0.95,E_RAIL=0.8,MU_C=0.2,TIP=0.5,QUANT=8,}
local X=G.POOL
function G.pockets(D)
local aJ,hw=D.halfL,D.halfW
return{{-aJ-2,-hw-2,D.capC},{aJ+2,-hw-2,D.capC},{-aJ-2,hw+2,D.capC},{aJ+2,hw+2,D.capC},{0,-hw-3,D.capS},{0,hw+3,D.capS},}end
local ae=setmetatable({},{__mode="k"})
local function ao(D)
local list=ae[D]if list~=nil then return list end
local a4,aK,mc,ms=D.halfL,D.halfW,D.mouthC,D.mouthS
list={}for _,sx in ipairs({-1,1})do
for _,sz in ipairs({-1,1})do
list[#list+1]={sx*(a4-mc),sz*aK}list[#list+1]={sx*a4,sz*(aK-mc)}end
list[#list+1]={sx*ms,-aK}list[#list+1]={sx*ms,aK}end
ae[D]=list
return list
end
G.noses=ao
function G.pool_world(D,a5)
local W={D=D,b={},steps=0,moving=false,pockets=G.pockets(D),ev={},hit=nil,potted={},rails=0,shotV=0,sx=0,sz=0}for k=1,16 do
local p=a5[k]W.b[k]={on=p~=false and p~=nil,x=p and p[1]or 0,z=p and p[2]or 0,vx=0,vz=0,wx=0,wz=0,sw=0,roll=0,dir=0}end
return W
end
function G.pool_shot(W,dx,dz,speed,spin,a6)
local L=J(dx*dx+dz*dz)if L<=0 then return false end
local c=W.b[1]if not c.on then return false end
W.sx,W.sz=dx/L,dz/L
c.vx,c.vz=W.sx*speed,W.sz*speed
local follow=2.5*(spin or 0)*X.TIP
c.wx,c.wz=c.vx*follow,c.vz*follow
c.sw=2.5*(a6 or 0)*X.TIP*speed
W.shotV=speed
W.moving=true
W.steps=0
W.hit,W.potted,W.rails,W.ev=nil,{},0,{}return true
end
local function ev(W,name,k,power)W.ev[#W.ev+1]={name,k,power or 0}end
local function a7(W,k)
local b=W.b[k]b.on,b.vx,b.vz,b.wx,b.wz,b.sw=false,0,0,0,0,0
W.potted[#W.potted+1]=k
ev(W,"pocket",k)end
local function aL(b,aR)
local aM,aN=b.vx-b.wx,b.vz-b.wz
local u2=aM*aM+aN*aN
local moving=false
if u2>1e-6 then
local u=J(u2)
local aS=X.MU_S*X.G*aR
if 3.5*aS>=u then
b.vx,b.vz=b.vx-aM/3.5,b.vz-aN/3.5
b.wx,b.wz=b.vx,b.vz
else
local fx,fz=aM/u*aS,aN/u*aS
b.vx,b.vz=b.vx-fx,b.vz-fz
b.wx,b.wz=b.wx+2.5*fx,b.wz+2.5*fz
end
moving=true
else
local s2=b.vx*b.vx+b.vz*b.vz
if s2>0 then
local s=J(s2)
local ns=s-X.MU_R*X.G*aR
if ns<=X.STOP then
b.vx,b.vz=0,0
else
b.vx,b.vz=b.vx*ns/s,b.vz*ns/s
moving=true
end
b.wx,b.wz=b.vx,b.vz
end
end
if b.sw~=0 then
local d=X.SIDE_DECEL*aR
if N(b.sw)<=d then b.sw=0 elseif b.sw>0 then b.sw=b.sw-d else b.sw=b.sw+d end
end
return moving
end
local function aa(W,k,b,aA,aB)
local vn=b.vx*aA+b.vz*aB
if vn>=0 then return end
ev(W,"rail",k,-vn)W.rails=W.rails+1
local bg=-(1+X.E_RAIL)*vn
b.vx,b.vz=b.vx+aA*bg,b.vz+aB*bg
local tx,tz=-aB,aA
local c=b.vx*tx+b.vz*tz+b.sw
local most=X.MU_C*bg
local dv=-c/3.5
if dv>most then dv=most elseif dv<-most then dv=-most end
b.vx,b.vz=b.vx+tx*dv,b.vz+tz*dv
b.sw=b.sw+2.5*dv
local wn=b.wx*aA+b.wz*aB
b.wx,b.wz=b.wx-aA*wn,b.wz-aB*wn
end
function G.pool_step(W)if not W.moving then return false end
local D,aO=W.D,G.DT
local ap=D.ballR
local hl,aC=D.halfL,D.halfW
local any=false
for k=1,16 do
local b=W.b[k]if b.on and(b.vx~=0 or b.vz~=0 or b.wx~=0 or b.wz~=0)then
if aL(b,aO)then any=true end
b.x,b.z=b.x+b.vx*aO,b.z+b.vz*aO
b.roll=b.roll+J(b.wx*b.wx+b.wz*b.wz)*aO
end
end
for k=1,16 do
local b=W.b[k]if b.on then
local U=false
for _,p in ipairs(W.pockets)do
local a8,a9=b.x-p[1],b.z-p[2]if a8*a8+a9*a9<p[3]*p[3]then U=true break end
end
if not U and(N(b.x)>hl+ap or N(b.z)>aC+ap)then U=true end
if U then
a7(W,k)else
local aD,aT=N(b.x),N(b.z)if aD>hl-ap and aT<aC-D.mouthC then
local ba=b.x>0 and 1 or-1
b.x=ba*(hl-ap)aa(W,k,b,-ba,0)end
if aT>aC-ap and aD<hl-D.mouthC and aD>D.mouthS then
local bb=b.z>0 and 1 or-1
b.z=bb*(aC-ap)aa(W,k,b,0,-bb)end
if aD>hl-D.mouthC-ap or aT>aC-D.mouthC-ap or aD<D.mouthS+ap then
for _,q in ipairs(ao(D))do
local ex,ez=b.x-q[1],b.z-q[2]
local e2=ex*ex+ez*ez
if e2<ap*ap and e2>1e-9 then
local e=J(e2)b.x,b.z=q[1]+ex/e*ap,q[2]+ez/e*ap
aa(W,k,b,ex/e,ez/e)end
end
end
end
end
end
local ad=2*ap
for i=1,15 do
local a=W.b[i]if a.on then
for j=i+1,16 do
local c=W.b[j]if c.on then
local dx,dz=c.x-a.x,c.z-a.z
if N(dx)<ad and N(dz)<ad then
local d2=dx*dx+dz*dz
if d2<ad*ad and d2>0 then
local d=J(d2)
local aE,aF=dx/d,dz/d
local aG=(a.vx-c.vx)*aE+(a.vz-c.vz)*aF
if aG>0 then
local aq=aG*(1+X.E_BALL)/2
a.vx,a.vz=a.vx-aq*aE,a.vz-aq*aF
c.vx,c.vz=c.vx+aq*aE,c.vz+aq*aF
ev(W,"click",i,aG)any=true
if i==1 and W.hit==nil then W.hit=j end
end
local ah=(ad-d)/2+0.001
a.x,a.z=a.x-aE*ah,a.z-aF*ah
c.x,c.z=c.x+aE*ah,c.z+aF*ah
end
end
end
end
end
end
W.steps=W.steps+1
if not any or W.steps>=G.MOST then
W.moving=false
for k=1,16 do local b=W.b[k]b.vx,b.vz,b.wx,b.wz,b.sw=0,0,0,0,0 end
end
return W.moving
end
function G.pool_frame(W)for _=1,G.STEPS do
if not G.pool_step(W)then return false end
end
return true
end
function G.pool_pack(W)
local D,q=W.D,X.QUANT
local parts={}for k=1,16 do
local b=W.b[k]if b.on then
parts[k]=G.enc2((b.x+D.halfL)*q)..G.enc2((b.z+D.halfW)*q)else
parts[k]="~~~~"end
end
return table.concat(parts)end
function G.pool_unpack(D,s)
local q=X.QUANT
local out={}if type(s)~="string"or#s~=64 then return nil end
for k=1,16 do
local at=(k-1)*4+1
if string.sub(s,at,at)=="~"then
out[k]=false
else
local x,z=G.dec2(s,at),G.dec2(s,at+2)if x==nil or z==nil then return nil end
out[k]={x/q-D.halfL,z/q-D.halfW}end
end
return out
end
G.RACK={1,9,2,10,8,3,11,4,12,5,13,6,14,7,15}
function G.rack(D)
local aQ={{-D.halfL/2,0}}
local bj=D.ballR+0.05
local k=0
local bh=D.halfL/2
for row=0,4 do
for i=0,row do
k=k+1
local n=G.RACK[k]aQ[n+1]={bh+row*bj*1.7320508,(i-row/2)*2*bj}end
end
return aQ
end
function G.free_at(D,bd,x,z,skip)
local bi=D.ballR
if N(x)>D.halfL-bi or N(z)>D.halfW-bi then return false end
for k=1,16 do
local p=bd[k]if k~=skip and p then
local dx,dz=p[1]-x,p[2]-z
if dx*dx+dz*dz<(2*bi+0.2)^2 then return false end
end
end
return true
end
function G.pool_ray(D,av,ux,uz)
local c=av[1]if not c then return 0,nil end
local a1=D.ballR
local best,ab=1e9,nil
for k=2,16 do
local p=av[k]if p then
local aU,aV=p[1]-c[1],p[2]-c[2]
local t=aU*ux+aV*uz
if t>0 then
local aw=aU*aU+aV*aV-t*t
local r2=4*a1*a1
if aw<r2 then
local back=J(r2-aw)if t-back<best then best,ab=t-back,k end
end
end
end
end
local lx,lz=D.halfL-a1,D.halfW-a1
if ux>0 then best=math.min(best,(lx-c[1])/ux)elseif ux<0 then best=math.min(best,(-lx-c[1])/ux)end
if uz>0 then best=math.min(best,(lz-c[2])/uz)elseif uz<0 then best=math.min(best,(-lz-c[2])/uz)end
if ab~=nil then
local aW,aX=av[ab][1]-c[1],av[ab][2]-c[2]
local t=aW*ux+aX*uz
local back=J(math.max(0,4*a1*a1-(aW*aW+aX*aX-t*t)))if t-back>best+0.01 then ab=nil end
end
return math.max(0,best),ab
end
G.LANE={DECEL=22,PIN_DECEL=240,BALL_M=7,PIN_M=1.5,E_PIN=0.62,KNOCK=26,HOOK=95,STOP=3,}
local T=G.LANE
function G.pin_spots(D)
local out={}for row=0,3 do
for i=0,row do
out[#out+1]={(i-row/2)*D.pinGap,D.headZ-row*D.rowGap}end
end
return out
end
function G.lane_world(D,aY)
local W={D=D,steps=0,moving=false,ev={},pins={},gutter=false,ball={x=0,z=0,vx=0,vz=0,roll=0,on=false}}for k,s in ipairs(G.pin_spots(D))do
local up=floor(aY/(2^(k-1)))%2==1
W.pins[k]={x=s[1],z=s[2],vx=0,vz=0,stood=up,up=up,gone=not up,tip=0,tx=0,tz=0}end
return W
end
function G.lane_roll(W,x,ai,speed,aP)
local L=J(ai*ai+1)
local b=W.ball
b.x,b.z,b.on=x,-2,true
b.vx,b.vz=ai/L*speed,-1/L*speed
W.curve=aP or 0
W.moving,W.steps,W.ev,W.gutter=true,0,{},false
return true
end
local function P(W,name,k,power)W.ev[#W.ev+1]={name,k,power or 0}end
local function aj(W,p,k,vx,vz)if p.up then
p.up=false
P(W,"pin",k,J(vx*vx+vz*vz))end
end
function G.lane_step(W)if not W.moving then return false end
local D,dt=W.D,G.DT
local b=W.ball
local any=false
if b.on then
local s=J(b.vx*b.vx+b.vz*b.vz)
local aZ=s-T.DECEL*dt
if aZ<=T.STOP then
b.vx,b.vz=0,0
else
local f=aZ/s
b.vx,b.vz=b.vx*f,b.vz*f
if not W.gutter and b.z<D.hookZ then b.vx=b.vx+W.curve*T.HOOK*dt end
b.x,b.z=b.x+b.vx*dt,b.z+b.vz*dt
b.roll=b.roll+aZ*dt
any=true
end
if not W.gutter and N(b.x)>D.halfW-D.ballR*0.35 and b.z>D.headZ+D.ballR then
W.gutter=true
P(W,"gutter",0)end
if W.gutter then
b.x=(b.x>0 and 1 or-1)*(D.halfW+D.gutter/2)b.vx=0
end
if b.z<D.pitZ or b.vz>=0 and not any then
if b.z<D.pitZ then P(W,"pit",0)end
b.on=false
end
end
for _,p in ipairs(W.pins)do
if not p.gone and(p.vx~=0 or p.vz~=0)then
local s=J(p.vx*p.vx+p.vz*p.vz)
local bf=s-T.PIN_DECEL*dt
if bf<=T.STOP then
p.vx,p.vz=0,0
else
local f=bf/s
p.vx,p.vz=p.vx*f,p.vz*f
p.x,p.z=p.x+p.vx*dt,p.z+p.vz*dt
p.tip=math.min(1,p.tip+dt*4)any=true
end
if p.z<D.deckZ or N(p.x)>D.halfW+D.gutter then
p.gone,p.up,p.vx,p.vz=true,false,0,0
end
end
if not p.up and not p.gone and p.tip<1 then p.tip=math.min(1,p.tip+dt*3)any=true end
end
local rb,rp=D.ballR,D.pinR
if b.on and not W.gutter then
for k,p in ipairs(W.pins)do
if not p.gone then
local dx,dz=p.x-b.x,p.z-b.z
local O=rb+rp
if N(dx)<O and N(dz)<O then
local a_=dx*dx+dz*dz
if a_<O*O and a_>0 then
local d=J(a_)
local ay,az=dx/d,dz/d
local aH=(b.vx-p.vx)*ay+(b.vz-p.vz)*az
if aH>0 then
local j=(1+T.E_PIN)*aH/(1/T.BALL_M+1/T.PIN_M)b.vx,b.vz=b.vx-j/T.BALL_M*ay,b.vz-j/T.BALL_M*az
p.vx,p.vz=p.vx+j/T.PIN_M*ay,p.vz+j/T.PIN_M*az
if aH>T.KNOCK*0.3 then aj(W,p,k,p.vx,p.vz)end
p.tx,p.tz=ay,az
any=true
end
b.x,b.z=b.x-ay*(O-d)*0.2,b.z-az*(O-d)*0.2
p.x,p.z=p.x+ay*(O-d)*0.8,p.z+az*(O-d)*0.8
end
end
end
end
end
for i=1,9 do
local a=W.pins[i]if not a.gone then
for j=i+1,10 do
local c=W.pins[j]if not c.gone then
local dx,dz=c.x-a.x,c.z-a.z
local R=2*rp
if a.up==false or c.up==false then R=rp*2.6 end
if N(dx)<R and N(dz)<R then
local a0=dx*dx+dz*dz
if a0<R*R and a0>0 then
local d=J(a0)
local nx,nz=dx/d,dz/d
local aI=(a.vx-c.vx)*nx+(a.vz-c.vz)*nz
if aI>0 then
local ax=aI*(1+T.E_PIN)/2
a.vx,a.vz=a.vx-ax*nx,a.vz-ax*nz
c.vx,c.vz=c.vx+ax*nx,c.vz+ax*nz
if aI>T.KNOCK then
aj(W,a,i,a.vx,a.vz)aj(W,c,j,c.vx,c.vz)if c.tx==0 and c.tz==0 then c.tx,c.tz=nx,nz end
if a.tx==0 and a.tz==0 then a.tx,a.tz=-nx,-nz end
end
any=true
end
local ak=(R-d)/2+0.001
a.x,a.z=a.x-nx*ak,a.z-nz*ak
c.x,c.z=c.x+nx*ak,c.z+nz*ak
end
end
end
end
end
end
for _,p in ipairs(W.pins)do
if p.up and(p.vx~=0 or p.vz~=0)then
local s=J(p.vx*p.vx+p.vz*p.vz)if s>T.KNOCK*0.5 then
p.up=false
P(W,"pin",0,s)end
end
end
W.steps=W.steps+1
if(not any and not b.on)or W.steps>=G.MOST then
W.moving=false
b.on=false
for _,p in ipairs(W.pins)do p.vx,p.vz=0,0 end
end
return W.moving
end
function G.lane_frame(W)for _=1,G.STEPS do
if not G.lane_step(W)then return false end
end
return true
end
function G.lane_result(W)
local al,am=0,0
for k,p in ipairs(W.pins)do
if p.up and not p.gone then
al=al+2^(k-1)elseif p.stood then
am=am+1
end
end
return floor(al),am
end
function G.ready()return true
end
