OF=OF or{}
OF.tumble=OF.tumble or{}
local TB=OF.tumble
local J,X,ap,aK,floor=math.sqrt,math.sin,math.cos,math.abs,math.floor
local min,P=math.min,math.max
TB.K={
R=120,
G=3.0,
TILT=math.rad(22),
DEAD=0.10,
CURVE=1.35,
FOLLOW=0.20,
RATE=math.rad(2.6),
STEER=0.004,
ROLL_K=5/7,
CAP=62,
ROLL=0.998,
AIR=0.998,
BOUNCE=0.42,
BOUNCE_MIN=9,
SUB=36,
SNAP=30,
FLOOR_UP=0.3,
LEAVE=3.0,
FALL=1800,
BUMP=0.9,
GATE_R=700,
GATE_H=600,
END_KEEP=0.86,
END_REST=2.0,
}
local K=TB.K
local function G(x,y,z)return J(x*x+y*y+z*z)end
TB.len3=G
function TB.stick_target(aL,sy,fx,fz)
aL,sy=aL or 0,sy or 0
local m=J(aL*aL+sy*sy)
if m<=K.DEAD then return 0,0 end
local fl=J((fx or 0)^2+(fz or 0)^2)
if fl<1e-6 then fx,fz,fl=0,-1,1 end
fx,fz=fx/fl,fz/fl
local share=min(1,(m-K.DEAD)/(1-K.DEAD))^K.CURVE
local ux,uy=aL/m,sy/m
local wx=fx*uy+(-fz)*ux
local wz=fz*uy+fx*ux
return wx*share*K.TILT,wz*share*K.TILT
end
function TB.tilt_step(t,cg,ch)
local dx,dz=cg-t.x,ch-t.z
local sx,sz=dx*K.FOLLOW,dz*K.FOLLOW
local s=J(sx*sx+sz*sz)
if s>K.RATE then sx,sz=sx/s*K.RATE,sz/s*K.RATE end
if dx*dx+dz*dz<1e-8 then sx,sz=dx,dz end
t.x,t.z=t.x+sx,t.z+sz
local a=J(t.x*t.x+t.z*t.z)
if a>K.TILT then t.x,t.z=t.x/a*K.TILT,t.z/a*K.TILT end
return t
end
function TB.gravity(tx,tz)
local a=J(tx*tx+tz*tz)
if a<1e-9 then return 0,-K.G,0 end
local s=X(a)*K.G/a
return tx*s,-ap(a)*K.G,tz*s
end
function TB.turn(bk,bn,x,y,z)
local a=J(bk*bk+bn*bn)
if a<1e-9 then return x,y,z end
local kx,kz=-bn/a,bk/a
local c,s=ap(a),X(a)
local ba=kx*x+kz*z
local ci,cj,ck=-kz*y,kz*x-kx*z,kx*y
return x*c+ci*s+kx*ba*(1-c),
y*c+cj*s,
z*c+ck*s+kz*ba*(1-c)
end
function TB.roll_for_up(cl,cm,cn,co,ty,cq,bb,bd,bf)
local bx,by,bz=cl-co,cm-ty,cn-cq
local bl=G(bx,by,bz)
if bl<1e-9 then return 0 end
bx,by,bz=bx/bl,by/bl,bz/bl
local rx,ry,rz=bz,0,-bx
local rl=G(rx,ry,rz)
if rl<1e-9 then return 0 end
rx,rz=rx/rl,rz/rl
local cr,cs,uz=by*rz-bz*ry,bz*rx-bx*rz,bx*ry-by*rx
local a=bb*rx+bd*ry+bf*rz
local b=bb*cr+bd*cs+bf*uz
if a*a+b*b<1e-12 then return 0 end
return floor(math.atan(a,b)*32768/math.pi+0.5)
end
function TB.new_ball(x,y,z)
return{x=x,y=y,z=z,vx=0,vy=0,vz=0,grounded=false,nx=0,ny=1,nz=0,
turn=0,travel=0}
end
function TB.place(b,x,y,z)
b.x,b.y,b.z=x,y,z
b.vx,b.vy,b.vz=0,0,0
b.grounded,b.nx,b.ny,b.nz=false,0,1,0
b.rest=nil
return b
end
local function bN(b)
local s=G(b.vx,b.vy,b.vz)
if s>K.CAP then
local k=K.CAP/s
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
return s
end
K.SEAM=0.82
local function aa(b,bo,bp,bq)
local vn=b.vx*bo+b.vy*bp+b.vz*bq
if vn>=0 then return 0 end
local br=b.grounded and(bo*b.nx+bp*b.ny+bq*b.nz)>=K.SEAM
local k=(-vn>K.BOUNCE_MIN and not br)and(1+K.BOUNCE)or 1
b.vx,b.vy,b.vz=b.vx-k*vn*bo,b.vy-k*vn*bp,b.vz-k*vn*bq
return-vn
end
TB.meet=aa
local O={}
do
local c=1/J(3)
for _,d in ipairs({{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}})do
O[#O+1]=d
end
for _,ct in ipairs({-1,1})do
for _,cu in ipairs({-1,1})do
for _,cv in ipairs({-1,1})do O[#O+1]={ct*c,cu*c,cv*c}end
end
end
end
TB.FEEL=O
function TB.settle(b,world,bO,bP,bQ,a4)
local r=K.R
local moved=false
for _=1,3 do
local ab,R=0.5,nil
local bs={-b.nx,-b.ny,-b.nz}
for i=1,#O+1 do
local d=O[i]or bs
local L=r*1.4
local bR,cw,cA,aM,aN,aO=world.ray(b.x,b.y,b.z,d[1]*L,d[2]*L,d[3]*L)
if bR~=nil then
if aM*d[1]+aN*d[2]+aO*d[3]>0 then aM,aN,aO=-aM,-aN,-aO end
local bg=r-((b.x-bR)*aM+(b.y-cw)*aN+(b.z-cA)*aO)
if bg>ab then ab,R=bg,{aM,aN,aO}end
end
end
if R==nil then break end
b.x,b.y,b.z=b.x+R[1]*ab,b.y+R[2]*ab,b.z+R[3]*ab
local into=aa(b,R[1],R[2],R[3])
if(R[1]*bO+R[2]*bP+R[3]*bQ)>=K.FLOOR_UP then
if into>(a4.land or 0)and not b.grounded then a4.land=into end
b.grounded,b.nx,b.ny,b.nz=true,R[1],R[2],R[3]
elseif into>(a4.wall or 0)then
a4.wall=into
end
moved=true
end
return moved
end
function TB.step(b,gx,gy,gz,world)
local ev={}
local cB=G(gx,gy,gz)
local aC,aD,aE=-gx/cB,-gy/cB,-gz/cB
if b.grounded then
local gn=gx*b.nx+gy*b.ny+gz*b.nz
local cC,cD,cE=gx-gn*b.nx,gy-gn*b.ny,gz-gn*b.nz
b.vx,b.vy,b.vz=b.vx+cC*K.ROLL_K,b.vy+cD*K.ROLL_K,b.vz+cE*K.ROLL_K
if gn>0 then b.grounded=false end
local lh=J(gx*gx+gz*gz)
if lh>1e-6 then
local bt,bu=gx/lh,gz/lh
local T=b.vx*bt+b.vz*bu
local bw,bA=b.vx-T*bt,b.vz-T*bu
if T>=0 then
local k=K.STEER*min(1,(lh/K.G)/X(K.TILT))
local aJ=bw*bw+bA*bA
local keep=1-k
local aq=J(T*T+aJ*(1-keep*keep))
b.vx,b.vz=bw*keep+bt*aq,bA*keep+bu*aq
end
end
else
b.vx,b.vy,b.vz=b.vx+gx,b.vy+gy,b.vz+gz
end
local speed=bN(b)
local r=K.R
local steps=P(1,math.ceil(speed/K.SUB))
local ad=false
for _=1,steps do
local dx,dy,dz=b.vx/steps,b.vy/steps,b.vz/steps
local d=G(dx,dy,dz)
local moved=false
if d>1e-4 then
local ak=(d+r)/d
local bS,cF,cG,av,aw,ax=world.ray(b.x,b.y,b.z,dx*ak,dy*ak,dz*ak)
if bS~=nil then
if av*dx+aw*dy+ax*dz>0 then av,aw,ax=-av,-aw,-ax end
local ae=(av*aC+aw*aD+ax*aE)>=K.FLOOR_UP
if not(b.grounded and ae)then
b.x,b.y,b.z=bS+av*r,cF+aw*r,cG+ax*r
local into=aa(b,av,aw,ax)
if ae then
if into>(ev.land or 0)then ev.land=into end
b.grounded,b.nx,b.ny,b.nz=true,av,aw,ax
elseif into>(ev.wall or 0)then
ev.wall=into
end
moved,ad=true,true
end
end
if not moved then b.x,b.y,b.z=b.x+dx,b.y+dy,b.z+dz end
end
local aP=TB.settle(b,world,aC,aD,aE,ev)
if aP then ad=true end
if world.walls~=nil then
local bT,cH,bU,bV=world.walls(b.x,b.y,b.z,r)
if bT~=nil then
b.x,b.z=bT,cH
local into=aa(b,bU,0,bV)
if into>(ev.wall or 0)then ev.wall=into end
end
end
end
local px,py,pz=aC,aD,aE
if b.grounded then px,py,pz=b.nx,b.ny,b.nz end
local U=(b.vx*px+b.vy*py+b.vz*pz)>K.LEAVE
local al=r+((b.grounded and not U)and K.SNAP or 2)
local hx,cI,cJ,nx,ny,nz=world.ray(b.x,b.y,b.z,-px*al,-py*al,-pz*al)
if hx~=nil and(nx*px+ny*py+nz*pz)<0 then nx,ny,nz=-nx,-ny,-nz end
if hx~=nil and(nx*aC+ny*aD+nz*aE)>=K.FLOOR_UP and not U then
if not b.grounded then
local into=aa(b,nx,ny,nz)
if into>(ev.land or 0)then ev.land=into end
else
local vn=b.vx*nx+b.vy*ny+b.vz*nz
if vn<0 then b.vx,b.vy,b.vz=b.vx-vn*nx,b.vy-vn*ny,b.vz-vn*nz end
end
b.x,b.y,b.z=hx+nx*r,cI+ny*r,cJ+nz*r
b.grounded,b.nx,b.ny,b.nz=true,nx,ny,nz
elseif not ad or U then
b.grounded=false
end
local keep=b.grounded and K.ROLL or K.AIR
b.vx,b.vy,b.vz=b.vx*keep,b.vy*keep,b.vz*keep
local flat=J(b.vx*b.vx+b.vz*b.vz)
b.turn=(b.turn+G(b.vx,b.vy,b.vz)/r)%(2*math.pi)
if flat>0.5 then b.travel=math.atan(b.vx,b.vz)end
return ev
end
function TB.wind_down(b,world)
if b.rest then return true end
if b.grounded and(b.ny or 0)>K.FLOOR_UP then
TB.step(b,-b.nx*K.G,-b.ny*K.G,-b.nz*K.G,world)
else
TB.step(b,0,-K.G,0,world)
end
if b.grounded then
b.vx,b.vy,b.vz=b.vx*K.END_KEEP,b.vy*K.END_KEEP,b.vz*K.END_KEEP
if G(b.vx,b.vy,b.vz)<K.END_REST then
b.vx,b.vy,b.vz=0,0,0
b.rest=true
end
end
return b.rest==true
end
function TB.bump(a,cK,cL,cM,bW,bX,bY)
local dx,dy,dz=a.x-cK,a.y-cL,a.z-cM
local d=G(dx,dy,dz)
local aF=2*K.R
if d>=aF or d<1e-6 then return 0 end
local aQ,aR,aS=dx/d,dy/d,dz/d
local am=(aF-d)/2
a.x,a.y,a.z=a.x+aQ*am,a.y+aR*am,a.z+aS*am
local aT=(a.vx-(bW or 0))*aQ+(a.vy-(bX or 0))*aR+(a.vz-(bY or 0))*aS
if aT>=0 then return 0 end
local j=-(1+K.BUMP)*aT/2
a.vx,a.vy,a.vz=a.vx+j*aQ,a.vy+j*aR,a.vz+j*aS
return-aT,j*aQ,j*aR,j*aS,aQ,aR,aS,am
end
function TB.ease(e,x,y,z,vx,vy,vz,k)
k=k or 0.35
if e.x==nil or(x-e.x)^2+(y-e.y)^2+(z-e.z)^2>1200*1200 then
e.x,e.y,e.z=x,y,z
else
e.x=e.x+(vx or 0)+(x-e.x)*k
e.y=e.y+(vy or 0)+(y-e.y)*k
e.z=e.z+(vz or 0)+(z-e.z)*k
end
e.vx,e.vy,e.vz=vx or 0,vy or 0,vz or 0
return e
end
TB.PARTS={
disc={key="tbDisc",r=1700,hole=1000,h=120,rib=60,rate=8,geo="of_tb_disc_geo",
col="of_tb_disc_col"},
arm={key="tbArm",half=1400,w=90,h=160,hub=230,hubH=260,rate=10,geo="of_tb_arm_geo"},
rock={key="tbRock",len=1800,wide=900,h=120,amp=9,period=6,step=2,
geo="of_tb_rock_geo",col="of_tb_rock_col"},
lift={key="tbLift",r=450,h=3000,amp=500,period=4,step=0.45,
geo="of_tb_lift_geo",col="of_tb_lift_col"},
}
TB.PART_ORDER={"disc","arm","rock","lift"}
function TB.part_pose(kind,n,row,t)
local bh=TB.PARTS[kind]
local yaw=math.rad(row[4]or 0)
local ag={x=row[1],y=row[2],z=row[3],pitch=0,yaw=yaw,roll=0}
if bh==nil then return ag end
if kind=="disc"or kind=="arm"then
local dir=(n%2==1)and 1 or-1
ag.yaw=yaw+dir*math.rad(bh.rate)*t
elseif kind=="rock"then
ag.roll=math.rad(bh.amp)*X(2*math.pi*(t+(n-1)*bh.step)/bh.period)
elseif kind=="lift"then
ag.y=row[2]+bh.amp*X(2*math.pi*(t+(n-1)*bh.step)/bh.period)
end
return ag
end
function TB.pose_rows(p)
local aU,cx=X(p.pitch or 0),ap(p.pitch or 0)
local aV,cy=X(p.yaw or 0),ap(p.yaw or 0)
local aW,cz=X(p.roll or 0),ap(p.roll or 0)
return{cy*cz+aU*aV*aW,cx*aW,-aV*cz+aU*cy*aW},
{-cy*aW+aU*aV*cz,cx*cz,aV*aW+aU*cy*cz},
{cx*aV,-aU,cx*cy}
end
function TB.to_local(p,x,y,z)
local a,b,c=TB.pose_rows(p)
local dx,dy,dz=x-p.x,y-p.y,z-p.z
return dx*a[1]+dy*a[2]+dz*a[3],dx*b[1]+dy*b[2]+dz*b[3],dx*c[1]+dy*c[2]+dz*c[3]
end
function TB.to_world(p,bB,bC,bD)
local a,b,c=TB.pose_rows(p)
return p.x+bB*a[1]+bC*b[1]+bD*c[1],p.y+bB*a[2]+bC*b[2]+bD*c[2],
p.z+bB*a[3]+bC*b[3]+bD*c[3]
end
function TB.carry_point(bE,now,x,y,z)
local cN,cO,cP=TB.to_local(bE,x,y,z)
return TB.to_world(now,cN,cO,cP)
end
function TB.arm_push(b,a5,bF,now)
local r=K.R
local lx,ly,lz=TB.to_local(now,b.x,b.y,b.z)
local best,aX,by,aY=nil,0,0,0
local bZ,b_,b0=P(-a5.half,min(a5.half,lx)),P(0,min(a5.h,ly)),P(-a5.w,min(a5.w,lz))
local d=G(lx-bZ,ly-b_,lz-b0)
if d<r then best,aX,by,aY=d,bZ,b_,b0 end
local hr=J(lx*lx+lz*lz)
local bG,hz=lx,lz
if hr>a5.hub then bG,hz=lx*a5.hub/hr,lz*a5.hub/hr end
local hy=P(0,min(a5.hubH,ly))
local dh=G(lx-bG,ly-hy,lz-hz)
if dh<r and(best==nil or dh<best)then best,aX,by,aY=dh,bG,hy,hz end
if best==nil then return 0 end
local turn={x=0,y=0,z=0,pitch=now.pitch,yaw=now.yaw,roll=now.roll}
local ox,oy,oz
if best>1e-3 then
ox,oy,oz=TB.to_world(turn,(lx-aX)/best,(ly-by)/best,(lz-aY)/best)
else
ox,oy,oz=TB.to_world(turn,0,0,lz>=0 and 1 or-1)
end
local ay=r-best
b.x,b.y,b.z=b.x+ox*ay,b.y+oy*ay,b.z+oz*ay
local b1,b2,b3=TB.to_world(now,aX,by,aY)
local b4,b5,b6=TB.to_world(bF,aX,by,aY)
local b7,b8,b9=b1-b4,b2-b5,b3-b6
local aj=(b.vx-b7)*ox+(b.vy-b8)*oy+(b.vz-b9)*oz
if aj>=0 then return 0 end
local k=(-aj>K.BOUNCE_MIN)and(1+K.BOUNCE)or 1
b.vx,b.vy,b.vz=b.vx-k*aj*ox,b.vy-k*aj*oy,b.vz-k*aj*oz
return-aj
end
function TB.course(starts,gates,goal,a6)
if type(starts)~="table"or#starts==0 or type(goal)~="table"or#goal==0 then return nil end
local c={starts={},gates={},floor=math.huge}
for _,s in ipairs(starts)do
c.starts[#c.starts+1]={x=s[1],y=s[2],z=s[3],yaw=s[4]or 0}
c.floor=min(c.floor,s[2])
end
local function gate(p)
c.gates[#c.gates+1]={x=p[1],y=p[2],z=p[3],yaw=p[4]or 0,r=a6 or K.GATE_R}
c.floor=min(c.floor,p[2])
end
for _,p in ipairs(gates or{})do gate(p)end
gate(goal[1])
return c
end
function TB.in_gate(g,x,y,z)
if aK(y-g.y)>K.GATE_H then return false end
local dx,dz=x-g.x,z-g.z
if g.hx~=nil and g.left~=nil and g.right~=nil then
local a7=dx*g.hx+dz*g.hz
local across=-dx*g.hz+dz*g.hx
return aK(a7)<=K.GATE_R and across>=-(g.left+K.R)and across<=g.right+K.R
end
return dx*dx+dz*dz<=g.r*g.r
end
function TB.respawn(c,ah,bH)
if ah<=0 then
local s=c.starts[((bH or 1)-1)%#c.starts+1]
return s.x,s.y+K.R+10,s.z,s.yaw
end
local g=c.gates[min(ah,#c.gates)]
local n=c.gates[min(ah+1,#c.gates)]
local yaw=g.yaw
if n~=g then yaw=floor(math.deg(math.atan(n.x-g.x,n.z-g.z))+0.5)%360 end
return g.x,g.y+K.R+10,g.z,yaw
end
TB.SAFE_GAP=140
TB.SAFE_RING={{0,0},{-300,0},{0,300},{0,-300},{-600,0},{-300,300},{-300,-300},
{0,600},{0,-600},{-900,0},{-600,450},{-600,-450},{300,0},{-1200,0}}
function TB.safe_spot(x,y,z,ca,cb,hazards,ai)
for _,o in ipairs(TB.SAFE_RING)do
local aG,across=o[1],o[2]
local bI,bJ=x+ca*aG-cb*across,z+cb*aG+ca*across
local clear=true
for _,h in ipairs(hazards or{})do
local aH=(h.r or 0)+K.R+TB.SAFE_GAP
local dx,dz=bI-h.x,bJ-h.z
if dx*dx+dz*dz<aH*aH and aK((h.y or y)-y)<600 then clear=false break end
end
if clear then
local fy=ai==nil and y or ai(bI,y,bJ)
if fy~=nil then return bI,fy,bJ end
end
end
return nil
end
function TB.fell(c,y,a8)
return y<(a8 or(c.floor-K.FALL))
end
function TB.progress(c,N,x,y,z)
local n=#c.gates
if N>=n then return n end
local a
if N<=0 then a=c.starts[1]else a=c.gates[N]end
local g=c.gates[N+1]
local whole=G(g.x-a.x,g.y-a.y,g.z-a.z)
local left=G(g.x-x,g.y-y,g.z-z)
local share=whole>1 and P(0,min(0.999,1-left/whole))or 0
return N+share
end
function TB.order(list)
table.sort(list,function(a,b)
if(a.fin~=nil)~=(b.fin~=nil)then return a.fin~=nil end
if a.fin~=nil and(a.prov==true)~=(b.prov==true)then return b.prov==true end
if a.fin~=nil and a.fin~=b.fin then return a.fin<b.fin end
if a.fin==nil and(a.prog or 0)~=(b.prog or 0)then return(a.prog or 0)>(b.prog or 0)end
return a.id<b.id
end)
return list
end
function TB.points(place,n,az)
return(n-place+1)+((place==1 and az)and 2 or 0)
end
local bi="0123456789abcdefghijklmnopqrstuvwxyz"
local function aI(v,width)
v=P(0,floor(v))
local s=""
for _=1,width do
local d=v%36
s=bi:sub(d+1,d+1)..s
v=floor(v/36)
end
return s
end
local function ao(s)
local v=0
for i=1,#s do
local d=bi:find(s:sub(i,i),1,true)
if d==nil then return nil end
v=v*36+d-1
end
return v
end
TB.b36,TB.un36=aI,ao
TB.FIN_MAX=36^4-1
function TB.pack_runs(runs)
local out={}
for g=0,15 do
local r=runs[g]
out[#out+1]=aI(r~=nil and min(35,r.cp or 0)or 0,1)
..aI(r~=nil and r.fin~=nil and min(TB.FIN_MAX,r.fin+1)or 0,4)
end
return table.concat(out)
end
function TB.read_runs(text)
local runs={}
text=tostring(text or"")
if#text~=80 then return runs end
for g=0,15 do
local aZ=text:sub(g*5+1,g*5+5)
local cp,a_=ao(aZ:sub(1,1)),ao(aZ:sub(2,5))
if cp~=nil and a_~=nil then
runs[g]={cp=cp,fin=a_>0 and a_-1 or nil}
end
end
return runs
end
function TB.pack_points(cc)
local out={}
for g=0,15 do out[#out+1]=aI(min(1295,cc[g]or 0),2)end
return table.concat(out)
end
function TB.read_points(text)
local a2={}
text=tostring(text or"")
if#text~=32 then return a2 end
for g=0,15 do a2[g]=ao(text:sub(g*2+1,g*2+2))or 0 end
return a2
end
function TB.pack_game(s)
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f",s.phase or 0,s.stage or 0,s.of or 0,s.course or 0,
s.seq or 0,P(0,floor(s.left or 0)))
end
function TB.read_game(text)
local p={}
for w in string.gmatch(tostring(text or""),"%-?%d+")do p[#p+1]=tonumber(w)end
if#p<6 then return nil end
return{phase=p[1],stage=p[2],of=p[3],course=p[4],seq=p[5],left=p[6]}
end
TB.INTRO,TB.COUNT,TB.RACE,TB.RESULT,TB.DONE=1,2,3,4,5
TB.CLOSE=30*30
function TB.stage(cd,a9)
local bK={runs={},racers={},now=0,limit=a9 or 3*60*30,first=nil}
for _,g in ipairs(cd or{})do bK.racers[g]=true;bK.runs[g]={cp=0}end
return bK
end
function TB.report(aA,g,ce,bj)
if not aA.racers[g]then return false end
local r=aA.runs[g]
local changed=false
if(ce or 0)>r.cp then r.cp,changed=ce,true end
if bj~=nil and r.fin==nil then
r.fin,changed=P(0,floor(bj),(aA.lastFin or-1)+1),true
aA.lastFin=r.fin
if aA.first==nil then aA.first=aA.now end
end
return changed
end
function TB.join(bL,g)
if bL.racers[g]then return false end
bL.racers[g],bL.runs[g]=true,{cp=0}
return true
end
function TB.left(bM,g)
if not bM.racers[g]then return false end
bM.racers[g],bM.runs[g]=nil,nil
return true
end
function TB.tick(st)
st.now=st.now+1
local any,aB,out=false,0,0
for g in pairs(st.racers)do
any=true
if st.runs[g].fin==nil then out=out+1 else aB=aB+1 end
end
if not any or out==0 or(aB>0 and out<=1)then return true end
if st.now>=st.limit then return true end
return st.first~=nil and st.now-st.first>=TB.CLOSE
end
function TB.result(cf,a3)
local list={}
for g in pairs(cf.racers)do
local r=cf.runs[g]
list[#list+1]={id=g,fin=r.fin,prog=r.fin~=nil and 99 or(a3~=nil and a3(g)or r.cp)}
end
TB.order(list)
for i,e in ipairs(list)do
e.place=i
e.pts=TB.points(i,#list,e.fin~=nil)
end
return list
end
function TB.ready()return true end
