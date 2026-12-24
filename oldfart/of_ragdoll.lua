OF=OF or{}
OF.ragdoll=OF.ragdoll or{}
local G=OF.ragdoll
G.ROW="ragdoll"G.BUTTON=Y_BUTTON or 0x0080
G.BUTTON_NAME="Y"G.BUTTON_KEY="M"G.PACKET="rgp"G.GRAB_PACKET="rgg"G.FOLLOW_PACKET="rgf"G.ANIM="of_ragdoll_still"G.MARK=0x52
G.GRAVITY=4
G.TERMINAL=75
G.SUBSTEPS=2
G.ITERATIONS=4
G.FRICTION=0.12
G.STICK=0.8
G.BOUNCE=0.2
G.AIR_DRAG=0.998
G.LIMB_DRAG=0.965
G.SETTLE_SPEED=1.5
G.SETTLE_DAMP=0.55
G.SETTLE_CONTACTS=3
G.REST_SPEED=0.2
G.REST_TICKS=10
G.THROW_FORWARD=18
G.THROW_UP=14
G.HOP_FROM=6
G.HOP_BASE=10
G.HOP_PER_SPEED=0.3
G.HOP_MAX=24
G.KNOCK_TUMBLE=0.3
G.KNOCK_LIFT=12
G.SPIN_BASE=0.05
G.SPIN_PER_SPEED=0.006
G.SPIN_MAX=0.3
G.SPIN_YAW=0.06
G.FLAIL=7
G.INVULNERABLE=2
G.GRAB_REACH=160
G.GRAB_SLACK=1.6
G.GRAB_LOSE=4
G.HOLD_MAX=300
G.THROW_SPEED=30
G.THROW_LIFT=20
G.HAND_FORWARD=200
G.HAND_UP=420
G.GETUP_AFTER=15
G.GETUP_BUTTONS=(A_BUTTON or 0x8000)|(B_BUTTON or 0x4000)|(Z_TRIG or 0x2000)|(Y_BUTTON or 0x0080)|(X_BUTTON or 0x0040)G.GETUP_STICK=48
G.STICK_REST=16
G.SEND_EVERY=2
G.BONE_UNIT=0.25
G.POINTS={{name="pelvis",part=2,radius=45},{name="waist",part=3,radius=45},{name="neck",part=4,radius=30},{name="crown",radius=70},{name="lsh",part=6,radius=25},{name="lel",part=7,radius=22},{name="lwr",part=8,radius=25},{name="rsh",part=10,radius=25},{name="rel",part=11,radius=22},{name="rwr",part=12,radius=25},{name="lhip",part=14,radius=30},{name="lkn",part=15,radius=25},{name="lan",part=16,radius=25},{name="ltoe",radius=20},{name="rhip",part=18,radius=30},{name="rkn",part=19,radius=25},{name="ran",part=20,radius=25},{name="rtoe",radius=20},{name="lthumb",radius=10},{name="rthumb",radius=10},{name="lsole",radius=10},{name="rsole",radius=10},}G.P={}for i,point in ipairs(G.POINTS)do G.P[point.name]=i end
local X=G.P
local O=#G.POINTS
G.STANDING={pelvis={0,190,0},waist={0,258,0},neck={0,345,0},crown={0,425,8},lsh={79,325,-10},lel={79,260,-10},lwr={79,200,-10},rsh={-79,325,-10},rel={-79,260,-10},rwr={-79,200,-10},lhip={42,203,-8},lkn={42,114,-8},lan={42,47,-8},ltoe={42,20,40},rhip={-42,203,-8},rkn={-42,114,-8},ran={-42,47,-8},rtoe={-42,20,40},lthumb={99,200,-10},rthumb={-59,200,-10},lsole={62,47,-8},rsole={-22,47,-8},}
local aB=80
local aC=48
local a_=27
G.LINKS={{"pelvis","waist"},{"waist","neck"},{"neck","crown"},{"lsh","lel"},{"lel","lwr"},{"rsh","rel"},{"rel","rwr"},{"lhip","lkn"},{"lkn","lan"},{"lan","ltoe"},{"rhip","rkn"},{"rkn","ran"},{"ran","rtoe"},{"waist","lsh"},{"waist","rsh"},{"neck","lsh"},{"neck","rsh"},{"lsh","rsh"},{"pelvis","lhip"},{"pelvis","rhip"},{"lhip","rhip"},{"waist","lhip"},{"waist","rhip"},}G.RANGES={{"pelvis","neck",{"pelvis","waist","neck"},0.72,1.0},{"waist","crown",{"waist","neck","crown"},0.82,1.0},{"lsh","lwr",{"lsh","lel","lwr"},0.30,1.0},{"rsh","rwr",{"rsh","rel","rwr"},0.30,1.0},{"lhip","lan",{"lhip","lkn","lan"},0.45,1.0},{"rhip","ran",{"rhip","rkn","ran"},0.45,1.0},{"lkn","ltoe",{"lkn","lan","ltoe"},0.70,1.12},{"rkn","rtoe",{"rkn","ran","rtoe"},0.70,1.12},}G.HINGES={{"lsh","lel","lwr","torso",1},{"rsh","rel","rwr","torso",1},{"lhip","lkn","lan","pelvis",-1},{"rhip","rkn","ran","pelvis",-1},}G.TWISTS={{"lthumb","lwr","lel","lwr",{"lsh","lel","lwr"},"hinge",1.4},{"rthumb","rwr","rel","rwr",{"rsh","rel","rwr"},"hinge",1.4},{"lsole","lan","lan","ltoe",{"lhip","lkn","lan"},"leg",0.6},{"rsole","ran","ran","rtoe",{"rhip","rkn","ran"},"leg",0.6},}G.TWIST_REACH=20
local bD,a6,a7,aG={},{},{},{}for _,l in ipairs(G.LINKS)do bD[#bD+1]={X[l[1]],X[l[2]]}end
for _,r in ipairs(G.RANGES)do
local chain={}for _,name in ipairs(r[3])do chain[#chain+1]=X[name]end
a6[#a6+1]={X[r[1]],X[r[2]],chain,r[4],r[5]}end
for _,h in ipairs(G.HINGES)do
a7[#a7+1]={X[h[1]],X[h[2]],X[h[3]],h[4],h[5]}end
G.HINGES_AT=a7
for _,t in ipairs(G.TWISTS)do
aG[#aG+1]={X[t[1]],X[t[2]],X[t[3]],X[t[4]],{X[t[5][1]],X[t[5][2]],X[t[5][3]]},t[6],t[7]}end
local bo,aQ,aX,min=math.sqrt,math.abs,math.max,math.min
local function v(x,y,z)return{x=x,y=y,z=z}end
local function sub(a,b)return a.x-b.x,a.y-b.y,a.z-b.z end
local function R(x,y,z)return bo(x*x+y*y+z*z)end
local function ae(x,y,z)
local l=R(x,y,z)if l<0.000001 then return 0,0,0,0 end
return x/l,y/l,z/l,l
end
local function U(fF,fG,fH,fI,by,fJ)return fG*fJ-fH*by,fH*fI-fF*fJ,fF*by-fG*fI
end
local function bp(gF,gG,gH,gI,by,gJ)return gF*gI+gG*by+gH*gJ end
local function aR(fK,fL,fM,cV,xy,cW,fx,fN,fO)
local d=bp(fK,fL,fM,cV,xy,cW)
local ox,oy,oz,l=ae(fK-d*cV,fL-d*xy,fM-d*cW)if l<0.0001 and fx~=nil then
d=bp(fx,fN,fO,cV,xy,cW)ox,oy,oz,l=ae(fx-d*cV,fN-d*xy,fO-d*cW)end
if l<0.0001 then
if aQ(xy)<0.9 then return ae(U(cV,xy,cW,0,1,0))end
return ae(U(cV,xy,cW,1,0,0))end
return ox,oy,oz
end
function G.new_body(points,gK,gL,gM,eH)
local ab={p={},q={},r={},rest={},range={},unit=eH or G.BONE_UNIT,still=0,ticks=0,contacts=0,impact=0,touch={}}
local s=G.SUBSTEPS
for i=1,O do
local at=points[i]ab.p[i]=v(at.x,at.y,at.z)ab.q[i]=v(at.x-(gK or 0)/s,at.y-(gL or 0)/s,at.z-(gM or 0)/s)ab.r[i]=G.POINTS[i].radius*ab.unit
end
for k,l in ipairs(bD)do
ab.rest[k]=R(sub(ab.p[l[1]],ab.p[l[2]]))end
ab.twistLen={}for k,t in ipairs(aG)do
ab.twistLen[k]=aX(R(sub(ab.p[t[1]],ab.p[t[2]])),0.5*ab.unit)end
for k,r in ipairs(a6)do
local chain=0
for c=1,#r[3]-1 do
chain=chain+R(sub(ab.p[r[3][c]],ab.p[r[3][c+1]]))end
ab.range[k]={chain*r[4],chain*r[5]}end
return ab
end
local function c0(pa,pb,lo,hi)
local dx,dy,dz=pb.x-pa.x,pb.y-pa.y,pb.z-pa.z
local d=R(dx,dy,dz)if d<0.0001 then return end
local want
if d<lo then want=lo elseif d>hi then want=hi else return end
local k=(d-want)/d*0.5
pa.x,pa.y,pa.z=pa.x+dx*k,pa.y+dy*k,pa.z+dz*k
pb.x,pb.y,pb.z=pb.x-dx*k,pb.y-dy*k,pb.z-dz*k
end
local function ai(p,left,dM)return ae(sub(p[left],p[dM]))end
local function b5(p,from,to)return ae(sub(p[to],p[from]))end
local function a8(p,h)
local a,b,c=p[h[1]],p[h[2]],p[h[3]]
local eI,eJ,eK
if h[4]=="torso"then
eI,eJ,eK=ai(p,X.lsh,X.rsh)else
eI,eJ,eK=ai(p,X.lhip,X.rhip)end
local fP,fQ,fR=sub(b,a)
local fS,fT,fU=sub(c,b)
local fV,fW,fX=U(fS,fT,fU,fP,fQ,fR)
local n=R(fV,fW,fX)
local ul,ll=R(fP,fQ,fR),R(fS,fT,fU)if n<0.12*ul*ll then return false end
if bp(fV,fW,fX,eI,eJ,eK)*h[5]>=0 then return false end
local fY,fZ,f_=ae(sub(c,a))
local gN,by,gO=sub(b,a)
local b6=bp(gN,by,gO,fY,fZ,f_)b.x,b.y,b.z=a.x+fY*b6,a.y+fZ*b6,a.z+f_*b6
return true
end
G.keep_hinge=a8
local function a9(p,chain,kind)
local a,b,c=p[chain[1]],p[chain[2]],p[chain[3]]
local ux,uy,uz=sub(b,a)
local lx,ly,lz=sub(c,b)
local dN,dO,dP
if kind=="hinge"then
dN,dO,dP=U(lx,ly,lz,ux,uy,uz)else
dN,dO,dP=U(ux,uy,uz,lx,ly,lz)end
if R(dN,dO,dP)>0.2*R(ux,uy,uz)*R(lx,ly,lz)then
return dN,dO,dP
end
if kind=="hinge"then return ai(p,X.lsh,X.rsh)end
return ai(p,X.lhip,X.rhip)end
local function ba(c1,k)
local t=aG[k]
local p=c1.p
local o,b7=p[t[2]],p[t[1]]
local dQ,dR,dS,l=ae(sub(p[t[4]],p[t[3]]))if l<0.0001 then return false end
local hx,hy,gP=a9(p,t[5],t[6])
local rx,ry,rz=aR(hx,hy,gP,dQ,dR,dS)
local dx,dy,dz=sub(b7,o)
local sx,sy,sz=aR(dx,dy,dz,dQ,dR,dS,rx,ry,rz)
local c=bp(sx,sy,sz,rx,ry,rz)
local gQ,gR,gS=U(rx,ry,rz,sx,sy,sz)
local bb=math.atan(bp(gQ,gR,gS,dQ,dR,dS),c)
local bY=false
if aQ(bb)>t[7]then
bb=bb>0 and t[7]or-t[7]
local eM,sa=math.cos(bb),math.sin(bb)
local wx,wy,wz=U(dQ,dR,dS,rx,ry,rz)sx,sy,sz=rx*eM+wx*sa,ry*eM+wy*sa,rz*eM+wz*sa
bY=true
end
local d=c1.twistLen[k]b7.x,b7.y,b7.z=o.x+sx*d,o.y+sy*d,o.z+sz*d
return bY
end
G.keep_twist=ba
local function bF(out,eN)for _,t in ipairs(aG)do
local o=out[t[2]]
local gT,gU,gV=ae(sub(out[t[4]],out[t[3]]))
local gW,gX,gY=a9(out,t[5],t[6])
local gZ,g_,g0=aR(gW,gX,gY,gT,gU,gV)
local d=G.TWIST_REACH*eN
out[t[1]]=v(o.x+gZ*d,o.y+g_*d,o.z+g0*d)end
end
local aw=-10000
local aj=v(0,0,0)
local bW={k=1,cx=0,cy=0,cz=0,r=0}
function G.start_speed(m)
local f0,f1,f2=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local cX=OF.gravplanet
if cX~=nil and cX.on==true and type(cX.world_vec)=="function"and m.playerIndex~=nil
and not(type(cX.flat)=="function"and cX.flat())then
return cX.world_vec(m.playerIndex,f0,f1,f2)end
return f0,f1,f2
end
function G.planet_frame(eO)
local GP=OF.gravplanet
if GP==nil or GP.on~=true or type(GP.planet_of)~="function"or type(GP.planet)~="function"then
return nil
end
if type(GP.flat)=="function"and GP.flat()then return nil end
local c2=eO.p[X.pelvis]
local k=GP.planet_of(c2.x,c2.y,c2.z)
local pl=GP.planet(k)if pl==nil or pl.c==nil or pl.tube then return nil end
local f=bW
f.k,f.cx,f.cy,f.cz,f.r=k,pl.c[1],pl.c[2],pl.c[3],pl.r
return f
end
local function aY(f,g1,g2,g3)
local f3=OF.gravplanet
local h=0
if type(f3.ground_h)=="function"then h=f3.ground_h(f.k,g1,g2,g3)or 0 end
return f.r+h
end
local function bq(br,i,f)
local p,r=br.p[i],br.r[i]
local dx,dy,dz=p.x-f.cx,p.y-f.cy,p.z-f.cz
local d=bo(dx*dx+dy*dy+dz*dz)if d<1 then return false end
local nx,ny,nz=dx/d,dy/d,dz/d
local b8=aY(f,nx,ny,nz)if d-r>=b8 then return false end
local q=br.q[i]
local f4,f5,f6=p.x-q.x,p.y-q.y,p.z-q.z
local a0=-(f4*nx+f5*ny+f6*nz)p.x,p.y,p.z=f.cx+nx*(b8+r),f.cy+ny*(b8+r),f.cz+nz*(b8+r)br.touch[i]=true
local out=0
if a0>0 then
out=a0*G.BOUNCE
if a0>br.impact then br.impact=a0 end
end
local g4,g5,g6=f4+nx*a0,f5+ny*a0,f6+nz*a0
q.x,q.y,q.z=p.x-(g4+nx*out),p.y-(g5+ny*out),p.z-(g6+nz*out)return true
end
local function cY(aI,i)if aI.pf~=nil then return bq(aI,i,aI.pf)end
local p,r=aI.p[i],aI.r[i]aj.x,aj.y,aj.z=p.x,p.y,p.z
resolve_and_return_wall_collisions(aj,0,aX(r,5))p.x,p.z=aj.x,aj.z
local bZ=false
local floor=find_floor_height(p.x,p.y,p.z)if floor>aw and p.y-r<floor then
local q=aI.q[i]
local b9=q.y-p.y
p.y=floor+r
bZ=true
aI.touch[i]=true
if b9>0 then
q.y=p.y-b9*G.BOUNCE
if b9>aI.impact then aI.impact=b9 end
else
q.y=p.y
end
end
local ca=find_ceil_height(p.x,p.y,p.z)if ca~=nil and p.y+r>ca and ca>floor then
p.y=ca-r
end
return bZ
end
local function sweep(bs)if bs.pf~=nil then return end
local p,q=bs.p[X.pelvis],bs.q[X.pelvis]
local dx,dy,dz=p.x-q.x,p.y-q.y,p.z-q.z
local r=bs.r[X.pelvis]if dx*dx+dz*dz<r*r then return end
if collision_find_surface_on_ray==nil then return end
local b_=collision_find_surface_on_ray(q.x,q.y,q.z,dx,dy,dz,3)if b_==nil or b_.surface==nil or b_.hitPos==nil then return end
local g7,g8,g9=ae(dx,dy,dz)
local ha=b_.hitPos.x-g7*r-p.x
local hb=b_.hitPos.y-g8*r-p.y
local hc=b_.hitPos.z-g9*r-p.z
for i=1,O do
local b=bs.p[i]b.x,b.y,b.z=b.x+ha,b.y+hb,b.z+hc
local c=bs.q[i]c.x,c.y,c.z=b.x,b.y,b.z
end
end
local a1={}for _,name in ipairs({"crown","lel","lwr","rel","rwr","lkn","lan","ltoe","rkn","ran","rtoe","lthumb","rthumb","lsole","rsole"})do
a1[X[name]]=true
end
G.LIMB_END=a1
function G.step(N)N.ticks=N.ticks+1
N.impact=0
N.touch=N.touch or{}N.pf=G.planet_frame(N)
local pf=N.pf
local g=G.GRAVITY/(G.SUBSTEPS*G.SUBSTEPS)
local b0=G.TERMINAL/G.SUBSTEPS
local ah=0
local aD=0
for _=1,G.SUBSTEPS do
local bG=(N.contacts or 0)==0
local bd,bf,bg=0,0,0
local cQ=N.vel or{}N.vel=cQ
for i=1,O do
local p,q=N.p[i],N.q[i]
local bt=(bG and a1[i])and G.LIMB_DRAG or G.AIR_DRAG
local f7,f8,f9=p.x-q.x,p.y-q.y,p.z-q.z
if bG then
bd=bd+f7*(1-bt)bf=bf+f8*(1-bt)bg=bg+f9*(1-bt)end
local w=cQ[i]or{}w[1],w[2],w[3]=f7*bt,f8*bt,f9*bt
cQ[i]=w
end
bd,bf,bg=bd/O,bf/O,bg/O
for i=1,O do
local p,q,w=N.p[i],N.q[i],cQ[i]
local vx,vy,vz=w[1]+bd,w[2]+bf-g,w[3]+bg
if pf~=nil then
vy=vy+g
local dx,dy,dz=p.x-pf.cx,p.y-pf.cy,p.z-pf.cz
local d=bo(dx*dx+dy*dy+dz*dz)if d>1 then
local eP,eQ,eR=dx/d,dy/d,dz/d
vx,vy,vz=vx-eP*g,vy-eQ*g,vz-eR*g
local bh=vx*eP+vy*eQ+vz*eR
if bh<-b0 then
vx,vy,vz=vx-eP*(bh+b0),vy-eQ*(bh+b0),vz-eR*(bh+b0)end
else
vy=vy-g
end
elseif vy<-b0 then
vy=-b0
end
q.x,q.y,q.z=p.x,p.y,p.z
p.x,p.y,p.z=p.x+vx,p.y+vy,p.z+vz
N.touch[i]=false
end
sweep(N)ah=0
for it=1,G.ITERATIONS do
for k,l in ipairs(bD)do
local d=N.rest[k]c0(N.p[l[1]],N.p[l[2]],d,d)end
for k,r in ipairs(a6)do
c0(N.p[r[1]],N.p[r[2]],N.range[k][1],N.range[k][2])end
for _,h in ipairs(a7)do a8(N.p,h)end
for k=1,#aG do ba(N,k)end
local ck=N.pin
if ck~=nil then
local eS=N.p[ck.i]eS.x,eS.y,eS.z=ck.x,ck.y,ck.z
end
if it%2==0 then
ah=0
for i=1,O do
if cY(N,i)then ah=ah+1 end
end
end
end
N.contacts=ah
local keep=1-G.FRICTION
aD=0
for i=1,O do
local p,q=N.p[i],N.q[i]if N.touch[i]and pf~=nil then
local dx,dy,dz=p.x-pf.cx,p.y-pf.cy,p.z-pf.cz
local d=aX(1,bo(dx*dx+dy*dy+dz*dz))
local eT,eU,eV=dx/d,dy/d,dz/d
local ga,gb,gc=p.x-q.x,p.y-q.y,p.z-q.z
local rv=ga*eT+gb*eU+gc*eV
local eW,eX,eY=ga-eT*rv,gb-eU*rv,gc-eV*rv
local k2=(eW*eW+eX*eX+eY*eY<G.STICK*G.STICK)and 0 or keep
q.x,q.y,q.z=p.x-(eW*k2+eT*rv),p.y-(eX*k2+eU*rv),p.z-(eY*k2+eV*rv)elseif N.touch[i]then
local eZ,e_=p.x-q.x,p.z-q.z
if eZ*eZ+e_*e_<G.STICK*G.STICK then
q.x,q.z=p.x,p.z
else
q.x,q.z=p.x-eZ*keep,p.z-e_*keep
end
end
aD=aD+R(sub(p,q))end
aD=aD/O
if ah>=G.SETTLE_CONTACTS and aD<G.SETTLE_SPEED
and N.pin==nil then
local k=G.SETTLE_DAMP
for i=1,O do
local p,q=N.p[i],N.q[i]q.x=p.x-(p.x-q.x)*k
q.y=p.y-(p.y-q.y)*k
q.z=p.z-(p.z-q.z)*k
end
aD=aD*k
end
end
local bu=0
for i=1,O do
local s=R(sub(N.p[i],N.q[i]))if s>bu then bu=s end
end
N.fastest=bu
N.mean=aD
if aD<G.REST_SPEED and ah>0 then
N.still=N.still+1
else
N.still=0
end
return N
end
function G.velocity_of(c3,i)
local p,q=c3.p[i or X.pelvis],c3.q[i or X.pelvis]
local s=G.SUBSTEPS
return(p.x-q.x)*s,(p.y-q.y)*s,(p.z-q.z)*s
end
function G.set_velocity(c4,i,hd,he,hf)
local p,q=c4.p[i],c4.q[i]
local s=G.SUBSTEPS
q.x,q.y,q.z=p.x-hd/s,p.y-he/s,p.z-hf/s
end
function G.push(e0,i,hg,hh,hj)
local q=e0.q[i]
local s=G.SUBSTEPS
q.x,q.y,q.z=q.x-hg/s,q.y-hh/s,q.z-hj/s
end
G.RIDE_GAP=40
function G.carry(aE)if aE==nil or find_floor==nil then return false end
if G.planet_frame(aE)~=nil then aE.ride=nil return false end
local cR=aE.p[X.pelvis]
local h,floor=find_floor(cR.x,cR.y+50,cR.z)
local bC=nil
if floor~=nil and h~=nil and h>aw
and cR.y-aE.r[X.pelvis]-h<G.RIDE_GAP then
bC=floor.object
end
if bC==nil then aE.ride=nil return false end
local x,y,z=bC.oPosX or 0,bC.oPosY or 0,bC.oPosZ or 0
local yaw=bC.oFaceAngleYaw or 0
local bw=aE.ride
local moved=false
if bw~=nil and bw.obj==bC then
local dx,dy,dz=x-bw.x,y-bw.y,z-bw.z
local turn=(yaw-bw.yaw)%0x10000
if turn>=0x8000 then turn=turn-0x10000 end
if dx~=0 or dy~=0 or dz~=0 or turn~=0 then
local a=turn*math.pi/0x8000
local c,sn=math.cos(a),math.sin(a)for _,list in ipairs({aE.p,aE.q})do
for i=1,O do
local pt=list[i]
local gd,ge=pt.x+dx-x,pt.z+dz-z
pt.x=x+gd*c+ge*sn
pt.z=z-gd*sn+ge*c
pt.y=pt.y+dy
end
end
moved=true
end
end
aE.ride={obj=bC,x=x,y=y,z=z,yaw=yaw}return moved
end
function G.at_rest(c5)return c5~=nil and c5.still>=G.REST_TICKS
end
local e1={[2]={"pelvis","waist","pelvis"},[3]={"waist","neck","torso"},[4]={"neck","crown","torso"},[6]={"lsh","lel","hinge",{"lsh","lel","lwr"}},[7]={"lel","lwr","hinge",{"lsh","lel","lwr"}},[10]={"rsh","rel","hinge",{"rsh","rel","rwr"}},[11]={"rel","rwr","hinge",{"rsh","rel","rwr"}},[14]={"lhip","lkn","leg",{"lhip","lkn","lan"}},[15]={"lkn","lan","leg",{"lhip","lkn","lan"}},[16]={"lan","ltoe","leg",{"lhip","lkn","lan"}},[18]={"rhip","rkn","leg",{"rhip","rkn","ran"}},[19]={"rkn","ran","leg",{"rhip","rkn","ran"}},[20]={"ran","rtoe","leg",{"rhip","rkn","ran"}},}
local cZ={[1]=2,[5]=6,[9]=10,[13]=14,[17]=18}
local e2={[8]={7,"lwr"},[12]={11,"rwr"}}
local cu={[8]="lthumb",[12]="rthumb",[16]="lsole",[20]="rsole"}G.PARTS=20
function G.frames(p,keep)keep=keep or{}
local out={}
local ex,ey,ez=ai(p,X.lsh,X.rsh)
local eA,eB,eC=ai(p,X.lhip,X.rhip)for part=1,G.PARTS do
local aJ=e1[part]if aJ~=nil then
local o,to=p[X[aJ[1]]],p[X[aJ[2]]]
local xx,cv,xz,l=ae(sub(to,o))if l<0.0001 then xx,cv,xz=0,1,0 end
local zx,zy,zz
if aJ[3]=="torso"then
zx,zy,zz=aR(ex,ey,ez,xx,cv,xz)elseif aJ[3]=="pelvis"then
zx,zy,zz=aR(eA,eB,eC,xx,cv,xz)else
local chain=aJ[4]
local a,b,c=p[X[chain[1]]],p[X[chain[2]]],p[X[chain[3]]]
local e3,e4,e5=sub(b,a)
local e6,e7,e8=sub(c,b)
local dT,dU,dV
if aJ[3]=="hinge"then
dT,dU,dV=U(e6,e7,e8,e3,e4,e5)else
dT,dU,dV=U(e3,e4,e5,e6,e7,e8)end
local n=R(dT,dU,dV)
local ap,aq,av
if aJ[3]=="hinge"then
local kept=keep[chain[1]]if kept~=nil then
ap,aq,av=kept[1],kept[2],kept[3]else
ap,aq,av=ex,ey,ez
end
else
ap,aq,av=eA,eB,eC
end
if n>0.2*R(e3,e4,e5)*R(e6,e7,e8)then
zx,zy,zz=aR(dT,dU,dV,xx,cv,xz,ap,aq,av)if aJ[3]=="hinge"then keep[chain[1]]={zx,zy,zz}end
else
zx,zy,zz=aR(ap,aq,av,xx,cv,xz)end
end
local yx,yy,yz=U(zx,zy,zz,xx,cv,xz)out[part]={o.x,o.y,o.z,xx,cv,xz,yx,yy,yz,zx,zy,zz}end
end
for part,from in pairs(cZ)do
local f=out[from]out[part]={f[1],f[2],f[3],f[4],f[5],f[6],f[7],f[8],f[9],f[10],f[11],f[12]}end
for part,hand in pairs(e2)do
local f,w=out[hand[1]],p[X[hand[2]]]out[part]={w.x,w.y,w.z,f[4],f[5],f[6],f[7],f[8],f[9],f[10],f[11],f[12]}end
for part,e9 in pairs(cu)do
local f=out[part]
local s=p[X[e9]]if f~=nil and s~=nil then
local gf,gg,gh=aR(s.x-f[1],s.y-f[2],s.z-f[3],f[4],f[5],f[6],f[10],f[11],f[12])
local hk,hl,hm=U(gf,gg,gh,f[4],f[5],f[6])f[7],f[8],f[9],f[10],f[11],f[12]=hk,hl,hm,gf,gg,gh
end
end
return out
end
function G.compose(f,s,fa,fc,fd,V,al)
local x0,x1,x2=s*f[4],s*f[5],s*f[6]
local y0,y1,y2=s*f[7],s*f[8],s*f[9]
local z0,z1,z2=s*f[10],s*f[11],s*f[12]
local o0=f[1]-(fa*x0+fc*y0+fd*z0)
local o1=f[2]-(fa*x1+fc*y1+fd*z1)
local o2=f[3]-(fa*x2+fc*y2+fd*z2)
local dW,dX,dY=V[1],V[2],V[3]
local dZ,d_,d0=V[4],V[5],V[6]
local d1,d2,d3=V[7],V[8],V[9]al.m00=x0*dW+x1*dZ+x2*d1
al.m01=x0*dX+x1*d_+x2*d2
al.m02=x0*dY+x1*d0+x2*d3
al.m10=y0*dW+y1*dZ+y2*d1
al.m11=y0*dX+y1*d_+y2*d2
al.m12=y0*dY+y1*d0+y2*d3
al.m20=z0*dW+z1*dZ+z2*d1
al.m21=z0*dX+z1*d_+z2*d2
al.m22=z0*dY+z1*d0+z2*d3
al.m30=o0*dW+o1*dZ+o2*d1+V[10]al.m31=o0*dX+o1*d_+o2*d2+V[11]al.m32=o0*dY+o1*d0+o2*d3+V[12]return al
end
function G.compose_local(f,s,Li,V,am)
local d4,d5,d6=s*f[4],s*f[5],s*f[6]
local d7,d8,d9=s*f[7],s*f[8],s*f[9]
local z0,ea,eb=s*f[10],s*f[11],s*f[12]
local c6=Li[1]*d4+Li[2]*d7+Li[3]*z0
local c7=Li[1]*d5+Li[2]*d8+Li[3]*ea
local c8=Li[1]*d6+Li[2]*d9+Li[3]*eb
local c9=Li[4]*d4+Li[5]*d7+Li[6]*z0
local da=Li[4]*d5+Li[5]*d8+Li[6]*ea
local db=Li[4]*d6+Li[5]*d9+Li[6]*eb
local dc=Li[7]*d4+Li[8]*d7+Li[9]*z0
local dd=Li[7]*d5+Li[8]*d8+Li[9]*ea
local de=Li[7]*d6+Li[8]*d9+Li[9]*eb
local fe=Li[10]*d4+Li[11]*d7+Li[12]*z0+f[1]
local ff=Li[10]*d5+Li[11]*d8+Li[12]*ea+f[2]
local fg=Li[10]*d6+Li[11]*d9+Li[12]*eb+f[3]
local ec,ed,ee=V[1],V[2],V[3]
local ef,eg,eh=V[4],V[5],V[6]
local ei,ej,ek=V[7],V[8],V[9]am.m00=c6*ec+c7*ef+c8*ei
am.m01=c6*ed+c7*eg+c8*ej
am.m02=c6*ee+c7*eh+c8*ek
am.m10=c9*ec+da*ef+db*ei
am.m11=c9*ed+da*eg+db*ej
am.m12=c9*ee+da*eh+db*ek
am.m20=dc*ec+dd*ef+de*ei
am.m21=dc*ed+dd*eg+de*ej
am.m22=dc*ee+dd*eh+de*ek
am.m30=fe*ec+ff*ef+fg*ei+V[10]am.m31=fe*ed+ff*eg+fg*ej+V[11]am.m32=fe*ee+ff*eh+fg*ek+V[12]return am
end
local function ay(a)
local d=a[1]*(a[5]*a[9]-a[6]*a[8])-a[2]*(a[4]*a[9]-a[6]*a[7])+a[3]*(a[4]*a[8]-a[5]*a[7])if aQ(d)<1e-9 then return nil end
local k=1/d
local r={(a[5]*a[9]-a[6]*a[8])*k,(a[3]*a[8]-a[2]*a[9])*k,(a[2]*a[6]-a[3]*a[5])*k,(a[6]*a[7]-a[4]*a[9])*k,(a[1]*a[9]-a[3]*a[7])*k,(a[3]*a[4]-a[1]*a[6])*k,(a[4]*a[8]-a[5]*a[7])*k,(a[2]*a[7]-a[1]*a[8])*k,(a[1]*a[5]-a[2]*a[4])*k,}
local t0,t1,t2=a[10],a[11],a[12]r[10]=-(t0*r[1]+t1*r[4]+t2*r[7])r[11]=-(t0*r[2]+t1*r[5]+t2*r[8])r[12]=-(t0*r[3]+t1*r[6]+t2*r[9])return r,d
end
G.inverse12=ay
local function el(a,b)return{a[1]*b[1]+a[2]*b[4]+a[3]*b[7],a[1]*b[2]+a[2]*b[5]+a[3]*b[8],a[1]*b[3]+a[2]*b[6]+a[3]*b[9],a[4]*b[1]+a[5]*b[4]+a[6]*b[7],a[4]*b[2]+a[5]*b[5]+a[6]*b[8],a[4]*b[3]+a[5]*b[6]+a[6]*b[9],a[7]*b[1]+a[8]*b[4]+a[9]*b[7],a[7]*b[2]+a[8]*b[5]+a[9]*b[8],a[7]*b[3]+a[8]*b[6]+a[9]*b[9],a[10]*b[1]+a[11]*b[4]+a[12]*b[7]+b[10],a[10]*b[2]+a[11]*b[5]+a[12]*b[8]+b[11],a[10]*b[3]+a[11]*b[6]+a[12]*b[9]+b[12],}end
local function aK(yaw)
local s,c=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)return s,c,c,-s
end
function G.standing_points(m,cb,eo)
local hn,ho,hp,hq=aK(m.faceAngle.y or 0)
local out={}for i,point in ipairs(G.POINTS)do
local at=G.STANDING[point.name]
local df,up,cS=at[1]*cb,at[2]*cb,at[3]*cb
if eo then
up,cS=cS+45*cb,-up
end
out[i]=v(m.pos.x+hp*df+hn*cS,m.pos.y+up,m.pos.z+hq*df+ho*cS)end
return out
end
function G.unit_of(m)
local scale=1
local cl=m.marioObj~=nil and m.marioObj.header.gfx or nil
if cl~=nil and cl.scale~=nil then
scale=(aQ(cl.scale.x or 1)+aQ(cl.scale.y or 1)+aQ(cl.scale.z or 1))/3
end
if scale<0.05 then scale=0.05 end
return G.BONE_UNIT*scale
end
function G.live_points(m,aS)
local cw=m.marioBodyState
local ep=get_global_timer~=nil and get_global_timer()or 0
if cw==nil or cw.updateTorsoTime==nil
or ep-cw.updateTorsoTime>2 then
return nil
end
local out={}
local aL=v(0,0,0)for i,point in ipairs(G.POINTS)do
if point.part~=nil then
if not get_mario_anim_part_pos(m,point.part,aL)then return nil end
local dx,dy,dz=aL.x-m.pos.x,aL.y-m.pos.y,aL.z-m.pos.z
if R(dx,dy,dz)>600*aS*4 then return nil end
out[i]=v(aL.x,aL.y,aL.z)end
end
local hr,hs,ht=b5(out,X.waist,X.neck)
local n=out[X.neck]out[X.crown]=v(n.x+hr*aB*aS,n.y+hs*aB*aS,n.z+ht*aB*aS)
local hu,hv,hw=ai(out,X.lhip,X.rhip)
local px,py,pz=b5(out,X.pelvis,X.waist)
local hA,hB,hC=U(hu,hv,hw,px,py,pz)for _,dg in ipairs({{X.lan,X.ltoe},{X.ran,X.rtoe}})do
local a=out[dg[1]]out[dg[2]]=v(a.x+(hA*aC-px*a_)*aS,a.y+(hB*aC-py*a_)*aS,a.z+(hC*aC-pz*a_)*aS)end
bF(out,aS)return out
end
local aM="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local cc={}for i=1,#aM do cc[string.sub(aM,i,i)]=i-1 end
local dh=2048
function G.encode(points)
local di=points[X.pelvis]
local parts={}for i=1,O do
if i~=X.pelvis then
for _,axis in ipairs({"x","y","z"})do
local q=math.floor((points[i][axis]-di[axis])*2+0.5)+dh
if q<0 then q=0 elseif q>4095 then q=4095 end
local gi,gj=math.floor(q/64),q%64
parts[#parts+1]=string.sub(aM,gi+1,gi+1)..string.sub(aM,gj+1,gj+1)end
end
end
return table.concat(parts)end
function G.decode(text,gk,py,gl)if type(text)~="string"or#text~=(O-1)*6 then return nil end
local out={}out[X.pelvis]=v(gk,py,gl)
local at=1
for i=1,O do
if i~=X.pelvis then
local c={}for axis=1,3 do
local gm=cc[string.sub(text,at,at)]
local gn=cc[string.sub(text,at+1,at+1)]if gm==nil or gn==nil then return nil end
c[axis]=((gm*64+gn)-dh)/2
at=at+2
end
out[i]=v(gk+c[1],py+c[2],gl+c[3])end
end
return out
end
G.body=nil
G.downAt=0
G.drawn={}G.heard={}G.marked={}G.skeletons={}G.sent=0
G.posed=0
G.seq=0
G.carrying=nil
G.rejected=0
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local J=at_load("allocate_mario_action",ACT_GROUP_AUTOMATIC)G.ACTION=J
do
local index={}for _=1,3+G.PARTS*3 do
index[#index+1]=1
index[#index+1]=0
end
at_load("smlua_anim_util_register_animation",G.ANIM,0,0,0,0,1,{0},index)end
function G.switched_on()if OF.moves==nil or OF.moves.stop==nil then return false end
if G.in_boss_fight()then return false end
local dj=OF.moves.stop(G.ROW)return dj~=nil and dj.on==true
end
local function has(value,cx)return cx~=nil and cx~=0 and((value or 0)&cx)~=0
end
local bH={"ACT_FLAG_SWIMMING","ACT_FLAG_ON_POLE","ACT_FLAG_HANGING","ACT_FLAG_INTANGIBLE","ACT_FLAG_RIDING_SHELL","ACT_FLAG_METAL_WATER","ACT_FLAG_WATER_OR_TEXT"}G.KNOCK_NAMES={"ACT_BACKWARD_AIR_KB","ACT_FORWARD_AIR_KB","ACT_HARD_BACKWARD_AIR_KB","ACT_HARD_FORWARD_AIR_KB","ACT_HARD_BACKWARD_GROUND_KB","ACT_HARD_FORWARD_GROUND_KB","ACT_THROWN_BACKWARD","ACT_THROWN_FORWARD"}
local cd,bI={},{}for _,name in ipairs(G.KNOCK_NAMES)do
if _G[name]~=nil then cd[_G[name]]=true end
end
if ACT_THROWN_BACKWARD~=nil then bI[ACT_THROWN_BACKWARD]=true end
if ACT_THROWN_FORWARD~=nil then bI[ACT_THROWN_FORWARD]=true end
G.KNOCK=cd
function G.in_boss_fight()
local hz=OF.horde
if hz==nil or hz.guest==nil or type(hz.dealt)~="function"then return false end
return hz.dealt(0)==true
end
function G.knock_allowed()if G.in_boss_fight()then return false end
if OF.moves~=nil and OF.util.asks(OF.moves,"round_holds")and OF.moves.round_holds()then
if not(OF.util.asks(OF.groups,"in_mode")and OF.groups.in_mode())then return false end
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode==nil or type(mode.ragdollOnKnock)~="function"then return false end
local ok,yes=pcall(mode.ragdollOnKnock)return ok and yes==true
end
return G.switched_on()end
function G.still_allowed(dl)if dl~=nil and dl.forced then return G.knock_allowed()end
return G.switched_on()end
function G.on_set_action(m)if m==nil or m.playerIndex~=0 or J==nil then return end
if not cd[m.action]then return end
local dm=tonumber(m.hurtCounter)or 0
local gp=bI[m.action]or dm>0 or(tonumber(m.knockbackTimer)or 0)>0
if not gp then return end
if(m.health or 0x880)-0x40*dm<0x100 then
G.pending=nil
return
end
G.pending={action=m.action}end
function G.may_start(m,dn)if J==nil then return false,"this build cannot make the action"end
if m==nil or m.playerIndex~=0 then return false,"not this machine's"end
if dn then
if not G.knock_allowed()then return false,"knockback does not throw you limp here"end
elseif not G.switched_on()then
return false,"the ragdoll is off"end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return false,"watching"end
if m.action==J then return false,"already down"end
if OF.horde~=nil and OF.horde.ACT_DOWNED~=nil and m.action==OF.horde.ACT_DOWNED then return false,"down"end
if(m.health or 0x880)<0x100 then return false,"out of health"end
local group=(m.action or 0)&(ACT_GROUP_MASK or 0x1C0)if group==(ACT_GROUP_CUTSCENE or 0x1C0)or group==(ACT_GROUP_SUBMERGED or 0x0C0)or group==(ACT_GROUP_AUTOMATIC or 0x140)then
return false,"the game has him"end
for _,name in ipairs(bH)do
if has(m.action,_G[name])then return false,"the game has him"end
end
return true
end
local function bJ(p)
local hD,hE,hF=ai(p,X.lsh,X.rsh)
local gq,hG,gr=b5(p,X.waist,X.neck)
local fh,_,fz=U(hD,hE,hF,gq,hG,gr)if aQ(fh)+aQ(fz)<0.01 then
fh,fz=gq,gr
end
return math.floor(math.atan(fh,fz)*0x8000/math.pi+0.5)end
local function sound(m,name)
local id=_G[name]if id==nil or play_character_sound==nil then return end
pcall(play_character_sound,m,id)end
function G.launch(bx,m,bK)
local eq,fi,er=G.start_speed(m)
local fj,fk=aK(m.faceAngle.y or 0)
local ground=not has(m.action,ACT_FLAG_AIR or 0x800)
local speed=bo(eq*eq+er*er)
local dp=0
if not bK and ground and speed>=G.HOP_FROM then
dp=min(G.HOP_BASE+G.HOP_PER_SPEED*speed,G.HOP_MAX)end
for i=1,O do
local top=(i==X.waist or i==X.neck or i==X.crown or i==X.lsh
or i==X.rsh or i==X.lel or i==X.rel or i==X.lwr or i==X.rwr
or i==X.lthumb or i==X.rthumb)if bK then
local k=top and G.KNOCK_TUMBLE or 0
G.push(bx,i,eq*k,aQ(fi)*k*0.5+aX(0,G.KNOCK_LIFT-fi),er*k)else
local k=top and 1 or 0.15
G.push(bx,i,fj*G.THROW_FORWARD*k,G.THROW_UP*(top and 1 or 0.4)+dp,fk*G.THROW_FORWARD*k)end
end
local dx,dz=eq,er
if speed<1 then
dx,dz=fj,fk
if bK then dx,dz=-fj,-fk end
end
G.spin(bx,dx,dz,G.spin_rate(speed+aQ(fi)*0.5))G.flail(bx)bx.launched={speed=speed,hop=dp}return bx
end
function G.spin_rate(speed)return min(G.SPIN_BASE+G.SPIN_PER_SPEED*(speed or 0),G.SPIN_MAX)end
function G.spin(ce,dx,dz,rate)
local hH,_,hI,l=ae(dx,0,dz)if l<0.0001 then return false end
local dq,dr,dt=0,0,0
for i=1,O do
local p=ce.p[i]dq,dr,dt=dq+p.x,dr+p.y,dt+p.z
end
dq,dr,dt=dq/O,dr/O,dt/O
local hJ,gs,hK=hI*rate,0,-hH*rate
gs=(math.random()*2-1)*G.SPIN_YAW
for i=1,O do
local p=ce.p[i]
local hL,hM,hN=p.x-dq,p.y-dr,p.z-dt
local hO,hP,hQ=U(hJ,gs,hK,hL,hM,hN)G.push(ce,i,hO,hP,hQ)end
ce.spin=rate
return true
end
function G.flail(fl)
local f=G.FLAIL
for _,name in ipairs({"lwr","rwr","lan","ran"})do
local i=X[name]
local k=(name=="lwr"or name=="rwr")and 1 or 0.5
local x=(math.random()*2-1)*f*k
local y=(math.random()*0.7+0.3)*f*k
local z=(math.random()*2-1)*f*k
G.push(fl,i,x,y,z)end
end
function G.start(m,bL)
local ok,why=G.may_start(m,bL)if not ok then return false,why end
if m.heldObj~=nil and mario_drop_held_object~=nil then
mario_drop_held_object(m)end
if G.carrying~=nil then G.let_go(m,false)end
local cy=G.unit_of(m)
local points=G.live_points(m,cy)or G.standing_points(m,cy,false)
local hR,hS,hT=G.start_speed(m)
local cz=G.new_body(points,hR,hS,hT,cy)G.launch(cz,m,bL)cz.forced=bL==true
G.body=cz
G.downAt=0
G.stickRested=false
G.keep={}set_mario_action(m,J,0)if m.action~=J then
G.body=nil
return false,"the game said no"end
sound(m,"CHAR_SOUND_WAH2")return true
end
function G.is_corpse(gt)
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return false end
local mode=modes.current()if mode==nil or type(mode.keeps_body)~="function"then return false end
if type(modes.is_running)=="function"and not modes.is_running()then return false end
if gt==0 and OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then
return false
end
local ok,kept=pcall(mode.keeps_body,gt)return ok and kept==true
end
function G.lie_dead(m)if J==nil or m==nil or m.playerIndex~=0 or m.action==J then return false end
if m.heldObj~=nil and mario_drop_held_object~=nil then mario_drop_held_object(m)end
if G.carrying~=nil then G.let_go(m,false)end
local cA=G.unit_of(m)
local points=G.live_points(m,cA)or G.standing_points(m,cA,false)
local hU,hV,hW=G.start_speed(m)
local du=G.new_body(points,hU,hV,hW,cA)du.corpse=true
G.body=du
G.downAt=0
G.stickRested=false
G.keep={}set_mario_action(m,J,0)if m.action~=J then
G.body=nil
return false
end
return true
end
function G.finish()G.body=nil
G.downAt=0
G.drawn[0]=nil
end
function G.get_up(m)
local bM=G.body
if bM==nil or m==nil then G.finish()return false end
local p=bM.p[X.pelvis]
local cm=G.planet_frame(bM)if cm~=nil then
local dx,dy,dz=p.x-cm.cx,p.y-cm.cy,p.z-cm.cz
local d=aX(1,bo(dx*dx+dy*dy+dz*dz))
local gu,gv,gw=dx/d,dy/d,dz/d
local cf=aY(cm,gu,gv,gw)
local ground=d-cf<60
if ground then
m.pos.x,m.pos.y,m.pos.z=cm.cx+gu*cf,cm.cy+gv*cf,cm.cz+gw*cf
else
m.pos.x,m.pos.y,m.pos.z=p.x,p.y,p.z
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=bJ(bM.p)m.peakHeight=m.pos.y
G.finish()if ground then
set_mario_action(m,ACT_WAKING_UP or ACT_IDLE,1)else
set_mario_action(m,ACT_FREEFALL,0)end
return true
end
local floor=find_floor_height(p.x,p.y+60,p.z)
local ground=floor>aw and p.y-floor<60
m.pos.x,m.pos.z=p.x,p.z
m.pos.y=ground and floor or p.y
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=bJ(bM.p)m.peakHeight=m.pos.y
G.finish()if ground then
set_mario_action(m,ACT_WAKING_UP or ACT_IDLE,1)else
set_mario_action(m,ACT_FREEFALL,0)end
return true
end
local function aO(m)
local fm=m.marioBodyState
if fm~=nil then
fm.handState=MARIO_HAND_OPEN or 1
fm.eyeState=MARIO_EYES_HALF_CLOSED or 2
end
end
local function aZ(m)if m.playerIndex~=0 then
aO(m)m.marioObj.header.gfx.pos.x=m.pos.x
m.marioObj.header.gfx.pos.y=m.pos.y
m.marioObj.header.gfx.pos.z=m.pos.z
return
end
local aa=G.body
if aa==nil then
set_mario_action(m,ACT_FREEFALL,0)return
end
G.downAt=G.downAt+1
if not aa.corpse and(not G.still_allowed(aa)or(OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)))then
G.get_up(m)return
end
if(tonumber(m.invincTimer)or 0)<G.INVULNERABLE then
m.invincTimer=G.INVULNERABLE
end
if not aa.corpse and(m.health or 0x880)<0x100 then
G.finish()set_mario_action(m,ACT_DEATH_ON_BACK or ACT_FREEFALL,0)return
end
local was={}for i=1,O do
local p=aa.p[i]was[i]=v(p.x,p.y,p.z)end
G.hold_tick(m,aa)G.carry(aa)if not G.at_rest(aa)then
G.step(aa)else
aa.still=aa.still+1
aa.impact=0
end
local ad=aa.p[X.pelvis]
local fo=aa.pf
local floor=fo==nil and find_floor_height(ad.x,ad.y,ad.z)or ad.y
if fo==nil and floor<=aw and ad.y<-9000 then
G.finish()set_mario_action(m,ACT_FREEFALL,0)return
end
m.pos.x,m.pos.z=ad.x,ad.z
m.pos.y=fo~=nil and(ad.y-aa.r[X.pelvis])or aX(ad.y-aa.r[X.pelvis],floor>aw and floor or ad.y)m.vel.x,m.vel.y,m.vel.z=G.velocity_of(aa,X.pelvis)m.forwardVel=0
m.peakHeight=m.pos.y
local bN=m.marioObj.header.gfx
bN.pos.x,bN.pos.y,bN.pos.z=m.pos.x,m.pos.y,m.pos.z
bN.angle.x,bN.angle.y,bN.angle.z=0,m.faceAngle.y,0
aO(m)if aa.impact>12 and play_sound~=nil and SOUND_ACTION_TERRAIN_BODY_HIT_GROUND~=nil then
pcall(play_sound,SOUND_ACTION_TERRAIN_BODY_HIT_GROUND,bN.cameraToObject)end
local dv=G.drawn[0]G.keep=G.keep or{}
local gx=G.frames(aa.p,G.keep)G.drawn[0]={cur=gx,prev=dv~=nil and dv.cur or G.frames(was,{})}if G.downAt%G.SEND_EVERY==0 then G.send(m)end
end
G.act=aZ
function G.read_button(m)if m==nil or m.playerIndex~=0 then return false end
local pad=m.controller
if pad==nil then return false end
if J~=nil and m.action==J then
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
if G.body~=nil and G.body.corpse then return false end
if G.owner_wants_up(m)and G.downAt>=G.GETUP_AFTER then return G.get_up(m)end
return false
end
if G.ride_y(m)then return false end
if not has(pad.buttonPressed,G.BUTTON)then return false end
if OF.util.asks(OF.horde,"owns_y")and OF.horde.owns_y(m)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then
return false
end
return(G.start(m))end
G.rodeAt=-100
G.yRide=false
function G.ride_y(m)
local pad=m~=nil and m.controller or nil
if pad==nil then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
if has(pad.buttonPressed,G.BUTTON)and now-(G.rodeAt or-100)<=1 then G.yRide=true end
if G.yRide and not has(pad.buttonDown,G.BUTTON)then G.yRide=false end
return G.yRide
end
function G.note_ride(m)
local S=OF.spawner
if S==nil or type(S.ride_of)~="function"then return end
local ok,fp=pcall(S.ride_of,m)if ok and fp~=nil then G.rodeAt=get_global_timer~=nil and get_global_timer()or 0 end
end
function G.owner_wants_up(m)
local pad=m~=nil and m.controller or nil
if pad==nil then return false end
local eD=tonumber(pad.stickMag)or 0
if eD<G.STICK_REST then G.stickRested=true end
if(pad.buttonPressed or 0)&G.GETUP_BUTTONS~=0 then return true end
return G.stickRested==true and eD>=G.GETUP_STICK
end
local function aT(gy)if network_global_index_from_local==nil then return gy end
return network_global_index_from_local(gy)end
local function ak(hX)
local gz=gNetworkPlayers~=nil and gNetworkPlayers[hX]or nil
return gz~=nil and gz.connected~=false
end
local function aN(a,b)return R(a.x-b.x,a.y-b.y,a.z-b.z)end
function G.grab_target(m)if J==nil or m==nil or m.pos==nil then return nil end
local best,cT=nil,G.GRAB_REACH
for es=1,(MAX_PLAYERS or 16)-1 do
local other=gMarioStates[es]if other~=nil and(other.action==J or G.is_corpse(es))and ak(es)then
local d=aN(m.pos,other.pos)if d<cT then best,cT=es,d end
end
end
return best
end
function G.grab(m,et)if et==nil then return false end
local ok=OF.util.send_to_player(et,{ofp=G.GRAB_PACKET,g=aT(et),grab=1})if ok==false then return false end
G.carrying=et
G.carryRoom=G.room_of(0)G.followFor=0
G.carrierAt=nil
return true
end
function G.let_go(m,eu)
local fq=G.carrying
G.carrying=nil
if fq==nil then return false end
local fs,ft,fu=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
if eu then
local hY,hZ=aK(m.faceAngle.y or 0)fs,fu=fs+hY*G.THROW_SPEED,fu+hZ*G.THROW_SPEED
ft=aX(ft,0)+G.THROW_LIFT
end
OF.util.send_to_player(fq,{ofp=G.GRAB_PACKET,g=aT(fq),grab=0,vx=math.floor(fs+0.5),vy=math.floor(ft+0.5),vz=math.floor(fu+0.5)})return true
end
local function cn(pad,m)
OF.input.take(m,B_BUTTON or 0x4000)end
function G.before_update(m)if m==nil or m.playerIndex~=0 or J==nil then return end
local pad=m.controller
if pad==nil or not has(pad.buttonPressed,B_BUTTON or 0x4000)then return end
if m.action==J then return end
if G.carrying~=nil then
cn(pad,m)G.let_go(m,true)return
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return
end
if m.heldObj~=nil then return end
local fv=G.grab_target(m)if fv==nil then return end
if not G.switched_on()and not G.is_corpse(fv)then return end
cn(pad,m)G.grab(m,fv)end
function G.carrier_tick(m)
local li=G.carrying
if li==nil then return end
if not ak(li)then
G.carrying,G.followFor=nil,0
return
end
local here=G.room_of(0)if here==nil then return end
local was=G.carryRoom
if was~=nil and not G.same_room(here,was)then
G.carryRoom=here
G.followFor=G.FOLLOW_FRAMES
OF.util.send_to_player(li,{ofp=G.FOLLOW_PACKET,g=aT(li),lv=here.level,ar=here.area,ac=here.act})return
end
if was==nil then G.carryRoom=here end
local other=gMarioStates[li]
local dw=G.carrierAt
G.carrierAt={x=m.pos.x,y=m.pos.y,z=m.pos.z}if dw~=nil and aN(m.pos,dw)>G.JUMP_STEP then G.followFor=G.FOLLOW_FRAMES end
if(G.followFor or 0)>0 then
G.followFor=G.followFor-1
local back=other~=nil and other.action==J and G.same_room(G.room_of(li),here)if back and aN(m.pos,other.pos)<=G.GRAB_REACH*G.GRAB_LOSE then
G.followFor=0
elseif G.followFor>0 then
return
end
end
if other==nil or(other.action~=J and not G.is_corpse(li))or aN(m.pos,other.pos)>G.GRAB_REACH*G.GRAB_LOSE then
G.carrying=nil
end
end
G.FOLLOW_FRAMES=300
function G.room_of(gA)
local np=gNetworkPlayers~=nil and gNetworkPlayers[gA]or nil
if np==nil or np.currLevelNum==nil then return nil end
if gA==0 and np.currAreaSyncValid==false then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum or 0}end
function G.same_room(a,b)if a==nil or b==nil then return false end
return a.level==b.level and a.area==b.area and(a.act or 0)==(b.act or 0)end
function G.on_follow(data)
local cg=G.body
if cg==nil or cg.corpse then return false end
if network_global_index_from_local~=nil
and data.g~=network_global_index_from_local(0)then
return false
end
local dA=network_local_index_from_global~=nil
and network_local_index_from_global(tonumber(data.from)or-1)or nil
if dA==nil or dA<=0 or dA>=(MAX_PLAYERS or 16)or cg.held~=dA then return false end
local level,area,eE=tonumber(data.lv),tonumber(data.ar),tonumber(data.ac)if level==nil or area==nil then return false end
if not OF.groups.free_here()then return false end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then return false end
G.follow={li=dA,level=level,area=area,act=eE or 0,left=G.FOLLOW_FRAMES,ticks=cg.heldTicks or 0}
local here=G.room_of(0)if G.same_room(here,G.follow)then return true end
if not(OF.util.asks(OF.net,"warp_local")and OF.net.warp_local(level,area,eE or 0))then
G.follow=nil
return false
end
return true
end
function G.follow_tick(m)
local f=G.follow
if f==nil or m==nil or m.playerIndex~=0 then return false end
f.left=f.left-1
if f.left<=0 or not ak(f.li)then
G.follow=nil
return false
end
local here=G.room_of(0)if not G.same_room(here,f)or not G.same_room(G.room_of(f.li),f)then return false end
local aH=gMarioStates[f.li]if aH==nil or aH.pos==nil or aH.action==J then return false end
if m.action==J and G.body~=nil then
G.body.held,G.body.heldTicks=f.li,f.ticks
G.follow=nil
return true
end
local ch=G.unit_of(m)
local x,y,z=G.carry_pin(aH,ch)m.pos.x,m.pos.z=x,z
m.pos.y=math.max(aH.pos.y,y-G.STANDING.neck[2]*ch)m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
local points=G.standing_points(m,ch,false)
local cB=G.new_body(points,0,0,0,ch)cB.held,cB.heldTicks=f.li,f.ticks
G.body=cB
G.downAt=0
G.stickRested=false
G.keep={}set_mario_action(m,J,0)if m.action~=J then
G.body=nil
return false
end
G.follow=nil
return true
end
function G.hand_of(ao)
local fw=ao.marioBodyState
local ev=get_global_timer~=nil and get_global_timer()or 0
if fw~=nil and fw.updateTorsoTime~=nil and ev-fw.updateTorsoTime<=2 then
local bE=v(0,0,0)if get_mario_anim_part_pos(ao,MARIO_ANIM_PART_RIGHT_HAND or 12,bE)then
return bE.x,bE.y,bE.z
end
end
local cC=G.unit_of(ao)
local h_,h0=aK(ao.faceAngle.y or 0)return ao.pos.x+h_*G.HAND_FORWARD*cC,ao.pos.y+G.HAND_UP*cC,ao.pos.z+h0*G.HAND_FORWARD*cC
end
G.CARRY_CLEAR=60
function G.carry_pin(b1,cD)
local x,y,z=G.hand_of(b1)
local co=b1.pos.y+(G.STANDING.neck[2]+G.CARRY_CLEAR)*cD
if y<co then y=co end
return x,y,z
end
function G.at_hand(points,bz,cE)
local ci=points[X.neck]if ci==nil or bz==nil or bz.pos==nil then return points end
local x,y,z=G.carry_pin(bz,cE)
local dx,dy,dz=x-ci.x,y-ci.y,z-ci.z
local out={}for i,q in ipairs(points)do out[i]=v(q.x+dx,q.y+dy,q.z+dz)end
return out
end
G.JUMP_STEP=900
function G.move_body(cF,dx,dy,dz)for _,list in ipairs({cF.p,cF.q})do
for i=1,O do
local c_=list[i]c_.x,c_.y,c_.z=c_.x+dx,c_.y+dy,c_.z+dz
end
end
cF.still=0
end
function G.hold_tick(m,P)
local cG=P.held
if cG==nil then P.pin=nil return end
local T=gMarioStates[cG]P.heldTicks=(P.heldTicks or 0)+1
if ak(cG)and not P.corpse and not G.same_room(G.room_of(cG),G.room_of(0))then
P.awayTicks=(P.awayTicks or 0)+1
if P.awayTicks<=G.FOLLOW_FRAMES then return end
P.held,P.pin,P.awayTicks=nil,nil,0
return
end
P.awayTicks=0
local was=P.grabAt
if T~=nil and T.pos~=nil then
P.grabAt={x=T.pos.x,y=T.pos.y,z=T.pos.z}if was~=nil and was.li==cG then
local dx,dy,dz=T.pos.x-was.x,T.pos.y-was.y,T.pos.z-was.z
if R(dx,dy,dz)>G.JUMP_STEP
and aN(was,P.p[X.pelvis])<=G.GRAB_REACH*G.GRAB_LOSE then
G.move_body(P,dx,dy,dz)G.jumps=(G.jumps or 0)+1
end
end
P.grabAt.li=cG
end
if T==nil or not ak(cG)or T.action==J
or(P.heldTicks>G.HOLD_MAX and not P.corpse)or aN(T.pos,P.p[X.pelvis])>G.GRAB_REACH*G.GRAB_LOSE then
P.held,P.pin,P.grabAt=nil,nil,nil
return
end
local x,y,z=G.carry_pin(T,G.unit_of(m))P.pin={i=X.neck,x=x,y=y,z=z}P.still=0
end
local function aU(o)if o==nil then return nil end
for gB=0,(MAX_PLAYERS or 16)-1 do
local other=gMarioStates[gB]if other~=nil and other.marioObj==o then return gB end
end
return nil
end
function G.carried_pair(a,b)if a==nil or b==nil or a==b then return false end
local a2=G.carrying
if a2~=nil and((a==0 and b==a2)or(b==0 and a==a2))then
return true
end
local cH=G.body~=nil and G.body.held or nil
if cH~=nil and((a==0 and b==cH)or(b==0 and a==cH))then
return true
end
return false
end
function G.allow_interact(m,o,bO)if bO~=INTERACT_PLAYER or m==nil then return nil end
if G.carrying==nil and(G.body==nil or G.body.held==nil)then return nil end
if G.carried_pair(m.playerIndex,aU(o))then return false end
return nil
end
function G.on_grab(data)
local aF=G.body
if aF==nil then return false end
if network_global_index_from_local~=nil
and data.g~=network_global_index_from_local(0)then
return false
end
local cI=network_local_index_from_global~=nil
and network_local_index_from_global(tonumber(data.from)or-1)or nil
if cI==nil or cI<=0 or cI>=(MAX_PLAYERS or 16)then return false end
if tonumber(data.grab)==1 then
local bA=gMarioStates[cI]if bA==nil or bA.action==J or not ak(cI)or(not aF.corpse and OF.moves~=nil and OF.util.asks(OF.moves,"round_holds")and OF.moves.round_holds())or aN(bA.pos,aF.p[X.pelvis])>G.GRAB_REACH*G.GRAB_SLACK then
G.rejected=G.rejected+1
return false
end
aF.held,aF.heldTicks=cI,0
return true
end
if aF.held~=cI then return false end
aF.held,aF.pin=nil,nil
local fy,fB,fC=tonumber(data.vx)or 0,tonumber(data.vy)or 0,tonumber(data.vz)or 0
local b2=G.TERMINAL
fy,fB,fC=aX(-b2,min(b2,fy)),aX(-b2,min(b2,fB)),aX(-b2,min(b2,fC))for i=1,O do G.set_velocity(aF,i,fy,fB,fC)end
aF.still=0
return true
end
function G.send(m)
local cJ=G.body
if cJ==nil or OF.util==nil then return false end
local bP=cJ.p[X.pelvis]G.seq=(G.seq+1)%0x10000
local data={ofp=G.PACKET,n=G.seq,g=network_global_index_from_local~=nil and network_global_index_from_local(0)or 0,x=math.floor(bP.x+0.5),y=math.floor(bP.y+0.5),z=math.floor(bP.z+0.5),s=G.encode(cJ.p),}if OF.util.asks(OF.traffic,"send_form")then
OF.traffic.send_form("rag",data,false)else
OF.util.send_all_unreliable(data)end
G.sent=G.sent+1
return true
end
function G.on_packet(data)if type(data)~="table"then return end
if data.ofp==G.GRAB_PACKET then G.on_grab(data)return end
if data.ofp==G.FOLLOW_PACKET then G.on_follow(data)return end
if data.ofp~=G.PACKET then return end
if network_local_index_from_global==nil then return end
local g=tonumber(data.g)if g==nil or g~=g or g<0 or g>=(MAX_PLAYERS or 16)then return end
local dB=network_local_index_from_global(math.floor(g))if dB==nil or dB<=0 or dB>=(MAX_PLAYERS or 16)then return end
local points=G.decode(data.s,tonumber(data.x)or 0,tonumber(data.y)or 0,tonumber(data.z)or 0)if points==nil then return end
local az=G.heard[dB]or{}
local n=tonumber(data.n)if n~=nil and az.n~=nil then
local dC=(az.n-n)%0x10000
if dC<0x8000 then return end
end
az.n=n
az.older=az.newer
az.newer={points=points,at=get_global_timer~=nil and get_global_timer()or 0}az.fresh=true
G.heard[dB]=az
end
G.AHEAD_MAX=4
G.BLEND=0.5
function G.heard_points(h1,now)
local ag=G.heard[h1]if ag==nil or ag.newer==nil then return nil end
local b=ag.newer
local a=ag.older
local cK=a~=nil and(b.at-a.at)or 0
local bi=now-b.at
if bi<0 then bi=0 elseif bi>G.AHEAD_MAX then bi=G.AHEAD_MAX end
local k=(cK>0)and(bi/cK)or 0
local target={}for i=1,O do
local cL=b.points[i]
local fD=(cK>0)and a.points[i]or cL
target[i]=v(cL.x+(cL.x-fD.x)*k,cL.y+(cL.y-fD.y)*k,cL.z+(cL.z-fD.z)*k)end
if ag.fresh then
ag.fresh=false
local bj=ag.shown
ag.offset={}for i=1,O do
if bj~=nil and bj[i]~=nil then
ag.offset[i]={bj[i].x-target[i].x,bj[i].y-target[i].y,bj[i].z-target[i].z}else
ag.offset[i]={0,0,0}end
end
end
local out={}
local offset=ag.offset
for i=1,O do
local o=offset~=nil and offset[i]or nil
if o~=nil then
out[i]=v(target[i].x+o[1],target[i].y+o[2],target[i].z+o[3])o[1],o[2],o[3]=o[1]*G.BLEND,o[2]*G.BLEND,o[3]*G.BLEND
else
out[i]=target[i]end
end
ag.shown=out
return out
end
local aV=GRAPH_NODE_TYPE_ANIMATED_PART or 0x019
local aA=GRAPH_NODE_TYPE_BONE or 0x030
local bX=GRAPH_NODE_TYPE_SWITCH_CASE or 0x10C
local function bQ(x)if x==nil then return nil end
local ok,b3=pcall(function()return x._pointer end)if ok and b3~=nil then return b3 end
return x
end
local cp=800
local function walk(root,mark)
local count,bR,cj=0,0,0
local dD
local function one(cM,bS)bR=bR+1
if bR>cp then return end
local t=cM.type
if t==aV or t==aA then
if bS then count=count+1 end
if t==aA then cj=cj+1 end
if mark~=nil then mark(cM)end
end
local child=cM.children
if child~=nil then dD(child,bS,t==bX)end
end
dD=function(first,cN,cq)
local bT,n=first,0
repeat
one(bT,cN and(not cq or n==0))n=n+1
bT=bT.next
until bT==nil or bT==first or bR>cp
end
if root~=nil then one(root,true)end
return count,bR,cj
end
G.walk=walk
function G.skeleton_ok(shared)
local key=bQ(shared)if key==nil then return false end
local bk=G.skeletons[key]if bk~=nil then return bk end
local count,_,ew=walk(shared,nil)bk=(count==G.PARTS and ew==0)G.skeletons[key]=bk
return bk
end
G.markedModels={}
function G.mark(shared)
local key=bQ(shared)if key~=nil and G.markedModels[key]then return end
if key~=nil then G.markedModels[key]=true end
walk(shared,function(cO)if cO.hookProcess==0 then
cO.hookProcess=G.MARK
G.marked[cO]=true
end
end)end
function G.unmark()for dE in pairs(G.marked)do
if dE.hookProcess==G.MARK then dE.hookProcess=0 end
end
G.marked={}G.markedModels={}G.localInv={}end
local a3,bU,bB=-1,{},{}
local function bl(aP,into)into[1],into[2],into[3]=aP.m00,aP.m01,aP.m02
into[4],into[5],into[6]=aP.m10,aP.m11,aP.m12
into[7],into[8],into[9]=aP.m20,aP.m21,aP.m22
into[10],into[11],into[12]=aP.m30,aP.m31,aP.m32
end
local function camera()
local frame=get_global_timer()if a3==frame then return bU,bB end
local cr=geo_get_current_camera~=nil and geo_get_current_camera()or nil
if cr==nil or cr.matrixPtr==nil then return nil end
bl(cr.matrixPtr,bU)bl(cr.matrixPtrPrev or cr.matrixPtr,bB)a3=frame
return bU,bB
end
G.forget_camera=function()a3=-1 end
function G.world_scale(dF,V)
local dG,dH,dI=dF.m00 or 0,dF.m01 or 0,dF.m02 or 0
if V==nil then return R(dG,dH,dI)end
local Vi=ay(V)if Vi==nil then return R(dG,dH,dI)end
return R(dG*Vi[1]+dH*Vi[4]+dI*Vi[7],dG*Vi[2]+dH*Vi[5]+dI*Vi[8],dG*Vi[3]+dH*Vi[6]+dI*Vi[9])end
function G.before_geo(cP,index)if cP==nil then return end
local t=cP.type
if t~=aV and t~=aA then return end
local m=geo_get_mario_state()if m==nil then return end
local d=G.drawn[m.playerIndex]if d==nil then return end
if geo_get_current_object()~=m.marioObj then return end
local part=(m.marioBodyState.currAnimPart or 0)+1
local f=d.cur[part]if f==nil then return end
local V,Vp=camera()if V==nil then return end
local bV,ax=gMatStack[index],gMatStackPrev[index]if bV==nil or ax==nil then return end
if part==1 then
d.s,d.sp=G.world_scale(bV,V),G.world_scale(ax,Vp)end
if d.s==nil or d.s<=0 then return end
local s,sp=d.s,d.sp
if part>1 then
local here,a4=G.world_scale(bV,V),G.world_scale(ax,Vp)if here~=nil and here>0 then s=here end
if a4~=nil and a4>0 then sp=a4 end
end
if part==1 or d.key==nil then d.key=bQ(m.marioObj.header.gfx.sharedChild)end
local a5=d.key
local cU=a5~=nil and G.localInv[a5]or nil
local fE=cU~=nil and cU[part]or nil
local cs=cast_graph_node(cP)
local tr=cs~=nil and cs.translation or nil
local tx,ty,tz=0,0,0
if tr~=nil then tx,ty,tz=tr.x or 0,tr.y or 0,tr.z or 0 end
if fE~=nil then
G.compose_local(f,s,fE,V,bV)G.compose_local(d.prev[part]or f,sp or s,fE,Vp,ax)else
G.compose(f,s,tx,ty,tz,V,bV)G.compose(d.prev[part]or f,sp or s,tx,ty,tz,Vp,ax)end
G.measuring[index]={key=a5,part=part,t={tx,ty,tz}}G.posed=G.posed+1
end
G.localInv={}G.measuring={}G.measured=0
G.LOCAL_DRIFT=400
local function measure(index)if index==nil or index<1 then return end
local bn=G.measuring[index-1]if bn==nil then return end
G.measuring[index-1]=nil
local child,ct=gMatStack[index],gMatStack[index-1]if child==nil or ct==nil or bn.key==nil then return end
local eF,eG={},{}bl(ct,eF)bl(child,eG)
local dJ=ay(eF)if dJ==nil then return end
local L=el(eG,dJ)
local gC,gD=ay(L)if gC==nil or aQ(gD-1)>0.05 then return end
if bn.t~=nil then
local dx,dy,dz=L[10]-bn.t[1],L[11]-bn.t[2],L[12]-bn.t[3]if R(dx,dy,dz)>G.LOCAL_DRIFT then return end
end
local aW=G.localInv[bn.key]if aW==nil then
aW={}G.localInv[bn.key]=aW
end
aW[bn.part]=gC
G.measured=G.measured+1
end
function G.on_children(h2,index)measure(index)end
function G.on_geo(h3,index)measure(index)end
function G.update(m)if m==nil then return end
local i=m.playerIndex
if i==0 then
if G.body~=nil and m.action~=J then
G.finish()end
local b4=G.pending
G.pending=nil
if b4~=nil and m.action==b4.action then G.start(m,true)end
if G.follow~=nil then G.follow_tick(m)end
G.carrier_tick(m)G.read_button(m)G.note_ride(m)elseif J~=nil and m.action==J then
local now=get_global_timer()
local points=G.heard_points(i,now)or G.standing_points(m,G.unit_of(m),true)if G.carrying==i then
points=G.at_hand(points,gMarioStates[0],G.unit_of(m))end
local was=G.drawn[i]G.keepOf=G.keepOf or{}G.keepOf[i]=G.keepOf[i]or{}
local dK=G.frames(points,G.keepOf[i])if was~=nil then
was.prev,was.cur=was.cur,dK
else
G.drawn[i]={cur=dK,prev=dK}end
else
G.drawn[i]=nil
G.heard[i]=nil
if G.keepOf~=nil then G.keepOf[i]=nil end
end
local d=G.drawn[i]
local dL=m.marioObj
if d~=nil and dL~=nil then
local shared=dL.header.gfx.sharedChild
if shared~=nil and G.skeleton_ok(shared)then
if set_mario_animation~=nil and MARIO_ANIM_A_POSE~=nil then
set_mario_animation(m,MARIO_ANIM_A_POSE)end
smlua_anim_util_set_animation(dL,G.ANIM)G.mark(shared)else
G.drawn[i]=nil
end
end
if i==0 then G.tidy()end
end
function G.tidy()for j in pairs(G.drawn)do
if j~=0 then
local other=gMarioStates[j]
local gE=gNetworkPlayers~=nil and gNetworkPlayers[j]or nil
if other==nil or other.action~=J
or(gE~=nil and gE.connected==false)then
G.drawn[j]=nil
G.heard[j]=nil
end
end
end
if next(G.drawn)==nil and next(G.marked)~=nil then G.unmark()end
end
function G.on_level()G.heard={}for i in pairs(G.drawn)do if i~=0 then G.drawn[i]=nil end end
end
if J~=nil then
at_load("hook_mario_action",J,{every_frame=aZ})end
hook_event(HOOK_MARIO_UPDATE,G.update)hook_event(HOOK_BEFORE_GEO_PROCESS,G.before_geo,{route={types={aV,aA}}})hook_event(HOOK_ON_GEO_PROCESS,G.on_geo,{busyOf={G,"measuring"}})hook_event(HOOK_ON_GEO_PROCESS_CHILDREN,G.on_children)hook_event(HOOK_ON_PACKET_RECEIVE,G.on_packet)hook_event(HOOK_ON_LEVEL_INIT,G.on_level)hook_event(HOOK_ON_SET_MARIO_ACTION,G.on_set_action)hook_event(HOOK_ALLOW_INTERACT,G.allow_interact)hook_event(HOOK_BEFORE_MARIO_UPDATE,G.before_update,OF.LOCAL_MARIO)
function G.ready()return J~=nil
end
