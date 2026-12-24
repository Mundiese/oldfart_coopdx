OF=OF or{}
OF.pinball=OF.pinball or{}
local G=OF.pinball
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local ab,X,ah,min,floor=math.sqrt,math.abs,math.max,math.min,math.floor
local function az(v,cB,cC)if v<cB then return cB elseif v>cC then return cC end return v end
G.K=4
G.S=0.6
G.TOP=110
G.SHOW=0.5
G.W,G.L=510,1070
G.R=13.5
G.G_SLOPE=9810*math.sin(math.rad(6.5))G.FRONT=60
G.REACH=170
G.BALLS=3
G.SAVE=8*30
G.SAVE_MULTI=15*30
G.STREAM_EVERY=3
G.HI_KEY="ofPbHi"G.PACKET_STREAM="pbS"G.PACKET_HI="pbHi"G.HI_RATE=4000
G.HI_MOST=5
local L={}G.LAYOUT=L
L.walls={{0,0,0,815},{510,0,510,815},{475,16,475,760},{475,16,510,16},{38,340,38,215},{38,215,140,152},{437,355,437,230},{437,230,335,152},}L.ARC={cx=255,cy=815,r=255,n=18}L.posts={{196,1008,7},{284,1008,7},{38,340,6},{437,355,6},}L.bumpers={{160,715,28},{310,715,28},{235,845,28}}L.slings={{80,230,80,330,130,190},{395,245,395,345,345,205},}L.inlanes={{59,262},{416,277}}L.outlanes={{19,200},{456,215}}L.targets={{14,520,14,560},{14,575,14,615},{14,630,14,670}}L.lanes={{152,985},{240,1010},{328,985}}L.scoop={380,610,18}L.flippers={{150,130,1},{325,130,-1}}L.launch={492,30}L.gate={448,776,510,822}L.ramp={{87,760,0},{87,830,14},{100,890,26},{150,925,34},{235,935,38},{320,925,38},{400,895,37},{440,840,34},{440,700,28},{440,540,18},{428,430,10},{416,335,0},}L.RAMP_W=52
L.RAMP_FLAP=70
L.spinner={340,770,408,770}G.SPIN_AXLE=20
G.FL_LEN,G.FL_R0,G.FL_R1=72,11,6
G.FL_REST,G.FL_UP=math.rad(-30),math.rad(28)G.FL_W_UP,G.FL_W_DOWN=32,14
G.FL_ACC,G.FL_ACC_DOWN=2400,900
G.E_WALL,G.E_POST,G.E_FLIP,G.FALLOFF,G.V_REF=0.45,0.7,0.88,0.3,1000
G.MU_WALL,G.MU_FLIP=0.15,0.3
G.ROLL_LOSS=140
G.V_ROLL=120
G.KICK_BUMPER,G.KICK_SLING,G.SLING_MIN=1700,1400,250
G.SLING_ADD,G.BUMPER_ADD=600,900
G.SLING_REST,G.SLING_RUN=10,4
G.KICKBACK_V=1900
G.PLUNGE_MIN,G.PLUNGE_MAX=900,2700
G.NUDGE_V=260
G.SCORE={bumper=100,sling=10,target=500,bank=5000,lane=300,lanes=3000,skill=5000,scoop=2000,lock=2500,jackpot=10000,bonusLane=1000,ramp=2500,spin=100,inlane=500,inlanes=2500,outlane=2000,kickback=1000}G.RAMP_EXTRA=3
G.RAMP_OUT=1150
G.RAMP_DRAG=0.2
G.SPIN_PER=0.014
G.SPIN_DECAY=1.1
local ad={}for _,w in ipairs(L.walls)do ad[#ad+1]={w[1],w[2],w[3],w[4],G.E_WALL}end
do
local A=L.ARC
for i=0,A.n-1 do
local cD,cE=math.pi*i/A.n,math.pi*(i+1)/A.n
ad[#ad+1]={A.cx+A.r*math.cos(cD),A.cy+A.r*math.sin(cD),A.cx+A.r*math.cos(cE),A.cy+A.r*math.sin(cE),G.E_WALL,arc=true}end
local r0,r1=L.ramp[1],L.ramp[2]
local dx,dy=r1[1]-r0[1],r1[2]-r0[2]
local n=ab(dx*dx+dy*dy)
local ux,uy=dx/n,dy/n
local cF=L.RAMP_W/2
for _,bp in ipairs({-1,1})do
local ox,oy=-uy*cF*bp,ux*cF*bp
ad[#ad+1]={r0[1]+ox,r0[2]+oy,r0[1]+ox+ux*L.RAMP_FLAP,r0[2]+oy+uy*L.RAMP_FLAP,G.E_WALL}end
for _,s in ipairs(L.slings)do
ad[#ad+1]={s[1],s[2],s[3],s[4],G.E_WALL}ad[#ad+1]={s[5],s[6],s[1],s[2],G.E_WALL}end
end
G.SEGS=ad
L.RAMP_SUB=6
local function aE(aa,sub)
local out={}
local n=#aa
local function at(i)if i<1 then return{2*aa[1][1]-aa[2][1],2*aa[1][2]-aa[2][2],2*aa[1][3]-aa[2][3]}end
if i>n then return{2*aa[n][1]-aa[n-1][1],2*aa[n][2]-aa[n-1][2],2*aa[n][3]-aa[n-1][3]}end
return aa[i]end
for i=1,n-1 do
local p0,p1,p2,p3=at(i-1),at(i),at(i+1),at(i+2)for k=0,sub-1 do
local t=k/sub
local t2,t3=t*t,t*t*t
local q={}for c=1,3 do
q[c]=0.5*(2*p1[c]+(p2[c]-p0[c])*t+(2*p0[c]-5*p1[c]+4*p2[c]-p3[c])*t2+(3*p1[c]-p0[c]-3*p2[c]+p3[c])*t3)end
out[#out+1]=q
end
end
out[#out+1]={aa[n][1],aa[n][2],aa[n][3]}return out
end
G.ramp_path=aE
L.rampPath=aE(L.ramp,L.RAMP_SUB)do
local dC=L.rampPath
local b0={}for i=1,#dC do
local bq,br,k=0,0,0
for _,pair in ipairs({{i-1,i},{i,i+1}})do
local a,b=dC[pair[1]],dC[pair[2]]if a~=nil and b~=nil then
local dx,dy=b[1]-a[1],b[2]-a[2]
local cd=ab(dx*dx+dy*dy)if cd>1e-6 then bq,br,k=bq+dx/cd,br+dy/cd,k+1 end
end
end
local nn=ab(bq*bq+br*br)if nn<1e-6 then nn=1 end
b0[i]={-br/nn,bq/nn}end
L.rampAcross=b0
end
local ai={len=0,legs={}}for i=1,#L.rampPath-1 do
local a,b=L.rampPath[i],L.rampPath[i+1]
local dx,dy=b[1]-a[1],b[2]-a[2]
local n=ab(dx*dx+dy*dy)ai.legs[i]={x=a[1],y=a[2],h=a[3],ux=dx/n,uy=dy/n,dh=(b[3]-a[3])/G.S/n,len=n,from=ai.len,h1=b[3]}ai.len=ai.len+n
end
G.RAMP=ai
function G.ramp_at(s)
local a5=ai.legs
local aq=a5[#a5]for _,l in ipairs(a5)do
if s<l.from+l.len then aq=l break end
end
local u=az(s-aq.from,0,aq.len)return aq.x+aq.ux*u,aq.y+aq.uy*u,aq.h+(aq.h1-aq.h)*u/aq.len,aq
end
function G.to_local(dD,dE)return(dD-G.W/2)*G.S*G.SHOW,(G.L/2-dE)*G.S*G.SHOW
end
function G.to_world(t,lx,ly,lz)
local c,s=math.cos(t.yaw*math.pi/0x8000),math.sin(t.yaw*math.pi/0x8000)return t.x+lx*c+lz*s,t.y+ly,t.z-lx*s+lz*c
end
local function ae(x,y,vx,vy)return{x=x,y=y,vx=vx or 0,vy=vy or 0,held=0,h=0}end
function G.new_game(id)return{id=id,balls={ae(L.launch[1],L.launch[2])},score=0,ball=1,phi={G.FL_REST,G.FL_REST},w={0,0},up={false,false},pull=0,tilt=0,tilted=false,warned=0,save=0,saveArmed=true,targets={true,true,true},lanes={false,false,false},mult=1,skill=1,skillLive=true,lockLit=false,locks=0,multi=false,flash={0,0,0},slingFlash={0,0},msg=nil,msgT=0,over=false,frames=0,held=nil,heldT=0,sx=0,spinA=0,spinW=0,spinHalf=0,ramps=0,extra=0,lastRamp=-1000,slingRun=0,inlanes={false,false},kickback=false,sounds=0}end
local function say(ei,text,frames)ei.msg,ei.msgT=text,frames or 60
end
local function P(dw,name)dw.sound=name
dw.heard=dw.heard or{}dw.heard[name]=true
end
G.hear=P
local function add(dA,points)if dA.tilted then return end
dA.score=dA.score+points*(dA.multi and 2 or 1)end
function G.flipper_at(ej,k)
local f=L.flippers[k]
local bs=f[3]
local a=bs==1 and ej.phi[k]or(math.pi-ej.phi[k])return f[1],f[2],f[1]+G.FL_LEN*math.cos(a),f[2]+G.FL_LEN*math.sin(a),a,bs
end
local function aj(b,nx,ny,b1,e,bt,add)b.x,b.y=b.x+nx*b1,b.y+ny*b1
local vn=b.vx*nx+b.vy*ny
if vn<0 then
if-vn<G.V_ROLL then e=0 end
b.vx,b.vy=b.vx-(1+e)*vn*nx,b.vy-(1+e)*vn*ny
local cG,cH=-ny,nx
local vt=b.vx*cG+b.vy*cH
local jt=min(X(vt),G.MU_WALL*(1+e)*-vn)if vt<0 then jt=-jt end
b.vx,b.vy=b.vx-jt*cG,b.vy-jt*cH
end
if bt~=nil then
local out=b.vx*nx+b.vy*ny
local want=min(bt,e*ah(0,-vn)+(add or 0))if out<want then b.vx,b.vy=b.vx+(want-out)*nx,b.vy+(want-out)*ny end
end
return vn
end
local function ak(b,ce,cf,dF,dG,r)
local dx,dy=dF-ce,dG-cf
local a6=dx*dx+dy*dy
local u=a6>0 and az(((b.x-ce)*dx+(b.y-cf)*dy)/a6,0,1)or 0
local qx,qy=ce+u*dx,cf+u*dy
local ex,ey=b.x-qx,b.y-qy
local cI=ex*ex+ey*ey
local aG=G.R+(r or 0)if cI>=aG*aG then return nil end
local d=ab(cI)if d<1e-6 then
local l=ab(a6)return-dy/l,dx/l,aG,u
end
return ex/d,ey/d,aG-d,u
end
local function aA(b,dH,dI,r)
local cg,ci=b.x-dH,b.y-dI
local cJ=cg*cg+ci*ci
local aH=G.R+r
if cJ>=aH*aH then return nil end
local d=ab(cJ)if d<1e-6 then return 0,1,aH end
return cg/d,ci/d,aH-d
end
local function aO(dB,b,k)
local bN,bO,x1,y1,a,cj=G.flipper_at(dB,k)
local dx,dy=x1-bN,y1-bO
local ck=dx*dx+dy*dy
local u=az(((b.x-bN)*dx+(b.y-bO)*dy)/ck,0,1)
local r=G.FL_R0+u*(G.FL_R1-G.FL_R0)
local bi,bu,b2=ak(b,bN,bO,x1,y1,r)if bi==nil then return end
dB.slingRun=0
local ba=cj==1 and dB.w[k]or-dB.w[k]
local dJ,dK=b.x-bi*G.R-bN,b.y-bu*G.R-bO
local b3,b4=-ba*dK,ba*dJ
b.x,b.y=b.x+bi*b2,b.y+bu*b2
local aI,aJ=b.vx-b3,b.vy-b4
local vn=aI*bi+aJ*bu
if vn<0 then
local e=G.E_FLIP/(1+G.FALLOFF*X(vn)/G.V_REF)if-vn<G.V_ROLL then e=0 end
aI,aJ=aI-(1+e)*vn*bi,aJ-(1+e)*vn*bu
local cK,cL=-bu,bi
local cM=aI*cK+aJ*cL
local bP=min(X(cM),G.MU_FLIP*(1+e)*-vn)if cM<0 then bP=-bP end
aI,aJ=aI-bP*cK,aJ-bP*cL
b.vx,b.vy=aI+b3,aJ+b4
end
end
local function aY(el,i)table.remove(el.balls,i)end
local function step(N,h)for k=1,2 do
local want=N.up[k]and not N.tilted
local w=N.w[k]if want then
w=min(G.FL_W_UP,ah(w,0)+G.FL_ACC*h)else
w=ah(-G.FL_W_DOWN,min(w,0)-G.FL_ACC_DOWN*h)end
local aZ=N.phi[k]+w*h
if aZ>=G.FL_UP then aZ,w=G.FL_UP,0 end
if aZ<=G.FL_REST then aZ,w=G.FL_REST,0 end
N.phi[k],N.w[k]=aZ,w
end
local i=1
while i<=#N.balls do
local b=N.balls[i]
local a7=false
if b.held>0 then
elseif b.ramp~=nil then
local _,_,_,b5=G.ramp_at(b.ramp)b.rv=b.rv+(-9810*b5.dh-G.G_SLOPE*b5.uy-G.RAMP_DRAG*b.rv)*h
b.ramp=b.ramp+b.rv*h
if b.ramp<=0 and b.rv<0 then
local m=L.ramp[1]b.x,b.y,b.h,b.vx,b.vy=m[1],m[2]-1,0,0,b.rv
b.ramp,b.rv=nil,nil
elseif b.ramp>=ai.len then
local bw=ai.legs[#ai.legs]
local v=min(b.rv,G.RAMP_OUT)
local e=L.ramp[#L.ramp]b.x,b.y,b.h,b.vx,b.vy=e[1],e[2],0,bw.ux*v,bw.uy*v
b.ramp,b.rv=nil,nil
N.ramps=N.ramps+1
local bb=(N.frames-N.lastRamp)<150
N.lastRamp=N.frames
add(N,G.SCORE.ramp*min(3,N.ramps)*(bb and 2 or 1))P(N,"ramp")if N.ramps==G.RAMP_EXTRA then
N.extra=N.extra+1
say(N,"Extra ball!",90)P(N,"skill")elseif bb then
say(N,"Ramp combo!")else
say(N,OF.lang.fill("Ramp @ of @",tostring(N.ramps),tostring(G.RAMP_EXTRA)))end
else
b.x,b.y,b.h=G.ramp_at(b.ramp)end
else
b.vy=b.vy-G.G_SLOPE*h
local cN=ab(b.vx*b.vx+b.vy*b.vy)if cN>1 then
local k=ah(0,1-G.ROLL_LOSS*h/cN)b.vx,b.vy=b.vx*k,b.vy*k
end
local cl,aU=b.x,b.y
b.x,b.y=b.x+b.vx*h,b.y+b.vy*h
local g=L.gate
local a_,a0=-(g[4]-g[2]),g[3]-g[1]
local gn=ab(a_*a_+a0*a0)a_,a0=a_/gn,a0/gn
if(cl-g[1])*a_+(aU-g[2])*a0>0 then
local cO,dL,cP=ak(b,g[1],g[2],g[3],g[4])if cO~=nil then aj(b,cO,dL,cP,G.E_WALL)end
end
local m,dM=L.ramp[1],L.RAMP_W/2-G.R*0.4
local bx=ai.legs[1]
local bd=b.vx*bx.ux+b.vy*bx.uy
if bd>0 and X(b.x-m[1])<dM and aU<m[2]and b.y>=m[2]then
b.ramp,b.rv=b.y-m[2],bd
b.vx,b.vy=0,0
P(N,"rampIn")end
local bQ=L.spinner
if b.ramp==nil and(aU-bQ[2])*(b.y-bQ[2])<=0 and aU~=b.y
and b.x>bQ[1]and b.x<bQ[3]then
N.spinW=ah(N.spinW,X(b.vy)*G.SPIN_PER)b.vx,b.vy=b.vx*0.97,b.vy*0.97
end
if b.ramp==nil then
for _,s in ipairs(ad)do
local cQ,dN,cR=ak(b,s[1],s[2],s[3],s[4])if cQ~=nil then aj(b,cQ,dN,cR,s[5])end
end
for _,p in ipairs(L.posts)do
local cS,dO,cT=aA(b,p[1],p[2],p[3])if cS~=nil then aj(b,cS,dO,cT,G.E_POST)end
end
for k,p in ipairs(L.bumpers)do
local cU,dP,cV=aA(b,p[1],p[2],p[3])if cU~=nil then
aj(b,cU,dP,cV,0.5,G.KICK_BUMPER,G.BUMPER_ADD)N.slingRun=0
if N.flash[k]<=0 then
add(N,G.SCORE.bumper)P(N,"bumper")end
N.flash[k]=6
end
end
for k,s in ipairs(L.slings)do
local cm,cW,cX=ak(b,s[3],s[4],s[5],s[6])if cm~=nil then
local vn=-(b.vx*cm+b.vy*cW)
local live=vn>G.SLING_MIN and N.slingFlash[k]<=0 and N.slingRun<G.SLING_RUN
aj(b,cm,cW,cX,live and G.E_POST or 0.5,live and G.KICK_SLING or nil,G.SLING_ADD)if live then
N.slingFlash[k]=G.SLING_REST
N.slingRun=N.slingRun+1
add(N,G.SCORE.sling)P(N,"sling")end
end
end
for k,t in ipairs(L.targets)do
if N.targets[k]then
local cY,dQ,cZ=ak(b,t[1],t[2],t[3],t[4],3)if cY~=nil then
aj(b,cY,dQ,cZ,G.E_WALL)N.targets[k]=false
add(N,G.SCORE.target)P(N,"target")if not N.targets[1]and not N.targets[2]and not N.targets[3]then
add(N,G.SCORE.bank)N.lockLit=true
N.kickback=true
say(N,"Lock is lit")end
end
end
end
for k=1,2 do aO(N,b,k)end
for k,c_ in ipairs(L.lanes)do
local dx,dy=b.x-c_[1],b.y-c_[2]if dx*dx+dy*dy<14*14 and not b["lane"..k]then
b["lane"..k]=true
if N.skillLive and k==N.skill then
add(N,G.SCORE.skill)say(N,"Skill shot!")P(N,"skill")end
N.skillLive=false
if not N.lanes[k]then
N.lanes[k]=true
add(N,G.SCORE.lane)if N.lanes[1]and N.lanes[2]and N.lanes[3]then
N.lanes={false,false,false}N.mult=min(5,N.mult+1)add(N,G.SCORE.lanes)say(N,OF.lang.fill("Bonus x@",tostring(N.mult)))end
end
elseif dx*dx+dy*dy>30*30 then
b["lane"..k]=nil
end
end
for k,c0 in ipairs(L.inlanes)do
local dx,dy=b.x-c0[1],b.y-c0[2]
local key="inl"..k
if dx*dx+dy*dy<16*16 and not b[key]then
b[key]=true
add(N,G.SCORE.inlane)P(N,"lane")N.inlanes[k]=true
if N.inlanes[1]and N.inlanes[2]then
N.inlanes={false,false}add(N,G.SCORE.inlanes)if not N.kickback then
N.kickback=true
say(N,"Kickback lit")end
end
elseif dx*dx+dy*dy>40*40 then
b[key]=nil
end
end
for k,cn in ipairs(L.outlanes)do
local dx,dy=b.x-cn[1],b.y-cn[2]
local key="out"..k
if X(dx)<18 and X(dy)<20 and not b[key]then
b[key]=true
if k==1 and N.kickback and not N.tilted then
N.kickback=false
b.x,b.vx,b.vy=cn[1],0,G.KICKBACK_V
add(N,G.SCORE.kickback)say(N,"Kickback!")P(N,"kick")else
add(N,G.SCORE.outlane)P(N,"outlane")end
elseif X(dy)>60 then
b[key]=nil
end
end
local sc=L.scoop
local dx,dy=b.x-sc[1],b.y-sc[2]if dx*dx+dy*dy<sc[3]*sc[3]and b.vx*b.vx+b.vy*b.vy<1300*1300 then
b.x,b.y,b.vx,b.vy,b.held=sc[1],sc[2],0,0,30
P(N,"scoop")if N.multi then
add(N,G.SCORE.jackpot)say(N,"Jackpot!")elseif N.lockLit then
N.locks=N.locks+1
N.lockLit=false
N.targets={true,true,true}add(N,G.SCORE.lock)if N.locks>=2 then
N.locks=0
N.multi=true
N.save=G.SAVE_MULTI
say(N,"Multiball!",90)N.balls[#N.balls+1]=ae(sc[1]-30,sc[2]-10,-700,-500)N.balls[#N.balls+1]=ae(sc[1]+20,sc[2]-30,300,-900)else
say(N,OF.lang.fill("Ball @ locked",tostring(N.locks)))end
else
add(N,G.SCORE.scoop)end
end
if b.y<-30 or b.x<-60 or b.x>G.W+60 or b.y>G.L+60 then a7=true end
if b.y<60 and b.x<L.walls[3][1]-G.R then a7=true end
end
end
if a7 then aY(N,i)else i=i+1 end
end
for p=1,#N.balls do
for q=p+1,#N.balls do
local a,b=N.balls[p],N.balls[q]
local dx,dy=b.x-a.x,b.y-a.y
local d2=dx*dx+dy*dy
if a.ramp==nil and b.ramp==nil and a.held<=0 and b.held<=0
and d2<(2*G.R)^2 and d2>1e-6 then
local d=ab(d2)
local bz,bA=dx/d,dy/d
local bf=2*G.R-d
a.x,a.y,b.x,b.y=a.x-bz*bf/2,a.y-bA*bf/2,b.x+bz*bf/2,b.y+bA*bf/2
local vn=(b.vx-a.vx)*bz+(b.vy-a.vy)*bA
if vn<0 then
local j=-(1+0.9)*vn/2
a.vx,a.vy=a.vx-j*bz,a.vy-j*bA
b.vx,b.vy=b.vx+j*bz,b.vy+j*bA
end
end
end
end
end
G.step=step
local function aQ(b)return b.x>475 and b.y<90 end
function G.frame(O,input)O.frames=O.frames+1
O.sound=nil
if O.heard~=nil then for k in pairs(O.heard)do O.heard[k]=nil end end
if O.msgT>0 then O.msgT=O.msgT-1 end
if O.over then return end
O.up[1],O.up[2]=input.left==true,input.right==true
local al=nil
for _,b in ipairs(O.balls)do if aQ(b)and X(b.vy)<60 then al=b end end
if input.plunge then
O.pull=min(1,O.pull+1/24)elseif O.pull>0 then
if al~=nil then
al.vy=G.PLUNGE_MIN+(G.PLUNGE_MAX-G.PLUNGE_MIN)*O.pull
al.vx=0
P(O,"plunge")if O.saveArmed then
O.save,O.saveArmed=G.SAVE,false
end
end
O.pull=0
end
if O.skillLive and al~=nil and O.frames%18==0 then O.skill=O.skill%3+1 end
if(input.nudgeX or 0)~=0 or(input.nudgeY or 0)~=0 then
for _,b in ipairs(O.balls)do
if b.held<=0 and not aQ(b)then
b.vx=b.vx-(input.nudgeX or 0)*G.NUDGE_V
b.vy=b.vy+(input.nudgeY or 0)*G.NUDGE_V*0.6
end
end
O.tilt=O.tilt+1
if O.tilt>3.2 and not O.tilted then
O.tilted=true
say(O,"TILT",120)P(O,"tilt")elseif O.tilt>2.2 then
say(O,"Danger",30)P(O,"warn")end
end
O.tilt=ah(0,O.tilt-0.35/30)
local aC=0
for _,b in ipairs(O.balls)do aC=ah(aC,X(b.vx)+X(b.vy))end
local n=az(math.ceil(aC/30/(0.4*G.R)),8,32)if O.w[1]~=0 or O.w[2]~=0 or O.up[1]~=(O.phi[1]>G.FL_REST)or O.up[2]~=(O.phi[2]>G.FL_REST)then
n=ah(n,16)end
for _=1,n do step(O,1/30/n)end
if O.spinW>0 then
O.spinA=O.spinA+O.spinW/30
O.spinW=O.spinW*math.exp(-G.SPIN_DECAY/30)-0.05
while O.spinA>=math.pi do
O.spinA=O.spinA-math.pi
add(O,G.SCORE.spin)P(O,"spin")end
if O.spinW<0.8 then
O.spinW=0
end
elseif O.spinA>0 then
O.spinA=O.spinA<math.pi/2 and ah(0,O.spinA-0.15)or min(math.pi,O.spinA+0.15)if O.spinA>=math.pi then O.spinA=0 end
end
for k=1,3 do O.flash[k]=ah(0,O.flash[k]-1)end
for k=1,2 do O.slingFlash[k]=ah(0,O.slingFlash[k]-1)end
if O.save>0 then O.save=O.save-1 end
for _,b in ipairs(O.balls)do
if b.held>0 then
b.held=b.held-1
if b.held==0 then
b.vx,b.vy=-650,-650
b.x,b.y=b.x-24,b.y-24
P(O,"kick")end
end
end
if#O.balls==0 then
if O.save>0 and not O.tilted then
O.balls[1]=ae(L.launch[1],L.launch[2])say(O,"Ball saved",60)P(O,"save")O.save=0
O.saveArmed=false
else
if not O.tilted then add(O,G.SCORE.bonusLane*O.mult)end
if O.extra>0 then
O.extra=O.extra-1
O.ball=O.ball-1
say(O,"Shoot again",90)end
O.ball=O.ball+1
O.ramps=0
O.multi,O.tilted,O.tilt,O.mult=false,false,0,1
O.lanes={false,false,false}if O.ball>G.BALLS then
O.over=true
say(O,"Game over",150)P(O,"over")return
end
O.balls[1]=ae(L.launch[1],L.launch[2])O.skillLive,O.saveArmed=true,true
if O.msg~="Shoot again"then say(O,OF.lang.fill("Ball @",tostring(O.ball)),60)end
end
elseif O.multi and#O.balls==1 then
O.multi=false
end
end
G.MODEL={}
function G.model(geo)if G.MODEL[geo]==nil then G.MODEL[geo]=at_load("smlua_model_util_get_id",geo)or false end
return G.MODEL[geo]or nil
end
G.COL="of_pb_table_col"
local function bj(o)if o==nil then return end
OF.util.optional("obj_scale",nil,o,G.SHOW/G.K)o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=1500
o.collisionData=at_load("smlua_collision_util_get",G.COL)end
G.SOLID_NEAR=1200
G.BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,bj,nil,"of pinball")if type(OF.cabinet)=="table"and type(OF.cabinet.solid_kind)=="function"then
OF.cabinet.solid_kind(G.BHV,G.SOLID_NEAR,G.COL,nil,G.SHOW/G.K)end
G.ACT=type(OF.cabinet)=="table"and type(OF.cabinet.new_action)=="function"and OF.cabinet.new_action()or at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0))if G.ACT~=nil and type(OF.cabinet)=="table"and type(OF.cabinet.register)=="function"then
OF.cabinet.register({key="pinball",act=G.ACT,name="Pinball table"})end
G.HALL_FROM=99999
local av,aB={},-100
function G.tables()
local frame=get_global_timer~=nil and get_global_timer()or 0
if frame-aB<10 and frame>=aB then return av end
aB=frame
av={}if G.BHV==nil then return av end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,G.BHV)while o~=nil do
if o.activeFlags~=0 then
local id=tonumber(o.oSyncID)or 0
if id==0 and(o.oBehParams or 0)>G.HALL_FROM then id=o.oBehParams end
av[#av+1]={o=o,id=id,x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw or 0}end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
return av
end
function G.forget_scans()aB=-100 end
local function R(id)for _,t in ipairs(G.tables())do if t.id==id then return t end end
return nil
end
G.table_by_id=R
local function T(i,w)
local bB=OF.machines
return bB~=nil and type(bB.is_dropped)=="function"and bB.is_dropped(i,w)end
function G.player_of(id)if id==nil or id==0 or G.ACT==nil then return nil end
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and OF.act.of(m)==G.ACT and(m.actionArg or 0)==id
and not T(i,"p"..tostring(id))then
if i==0 or(np.currLevelNum==gNetworkPlayers[0].currLevelNum
and np.currAreaIndex==gNetworkPlayers[0].currAreaIndex)then
return i
end
end
end
return nil
end
function G.front_of(t)
local x,y,z=G.to_world(t,0,0,G.L/2*G.S*G.SHOW+G.FRONT)return x,y,z,(t.yaw+0x8000)%0x10000
end
local function aK()return OF.groups.plays(0)==true
end
function G.table_in_reach(m)if m==nil or G.ACT==nil or G.BHV==nil or aK()then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if OF.util.action_group(m.action or 0)==OF.util.action_group(ACT_GROUP_AUTOMATIC or 0)then return nil end
if m.heldObj~=nil then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
local best,c1=nil,G.REACH*G.REACH
for _,t in ipairs(G.tables())do
local fx,fy,fz=G.front_of(t)if X(m.pos.y-fy)<120 and G.player_of(t.id)==nil then
local d=(m.pos.x-fx)^2+(m.pos.z-fz)^2
if d<c1 then best,c1=t,d end
end
end
return best
end
local me=nil
G.me=function()return me end
function G.start(m,t)me={id=t.id,G=G.new_game(t.id),from={x=m.pos.x,z=m.pos.z},ease=0,sentAt=0,stick={x=0,y=0},reported=false,pending={},openAt=0}set_mario_action(m,G.ACT,t.id)G.play("kick",t)return true
end
local function U()if me==nil or me.reported or me.G.score<=0 then return end
me.reported=true
local data={ofp=G.PACKET_HI,id=me.id,score=me.G.score,secs=math.floor(me.G.frames/30)}if OF.util.is_host()then
G.hear_hi(data,0)else
OF.util.send_to_host(data)end
if OF.util.asks(OF.cabinet,"report")then OF.cabinet.report("pinball",me.G.score,data.secs)end
end
function G.stop(m,why)if me==nil then return false end
U()me=nil
if m~=nil and G.ACT~=nil and OF.act.of(m)==G.ACT then
if OF.util.asks(OF.cabinet,"let")then OF.cabinet.let(set_mario_action,m,ACT_IDLE or 0x0C400201,0)else set_mario_action(m,ACT_IDLE or 0x0C400201,0)end
end
if why=="idle"and OF.util.asks(OF.notify,"show")then
OF.notify.show("Stepped off the table - a minute without input","info",5)end
G.send_stream(nil)return true
end
G.SOUNDS={bumper={file="sound/of_pb_bumper.ogg",gain=1.0,fallback="SOUND_GENERAL_BOING1"},sling={file="sound/of_pb_sling.ogg",gain=0.9,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},flip={file="sound/of_pb_flip.ogg",gain=0.7,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},target={file="sound/of_pb_target.ogg",gain=0.9,fallback="SOUND_GENERAL_BOX_LANDING"},lane={file="sound/of_pb_lane.ogg",gain=0.7,fallback="SOUND_MENU_CHANGE_SELECT"},skill={file="sound/of_pb_skill.ogg",gain=0.9,fallback="SOUND_GENERAL_STAR_APPEARS"},scoop={file="sound/of_pb_scoop.ogg",gain=0.9,fallback="SOUND_GENERAL_COLLECT_1UP"},plunge={file="sound/of_pb_plunge.ogg",gain=0.9,fallback="SOUND_ACTION_SPIN"},kick={file="sound/of_pb_kick.ogg",gain=1.0,fallback="SOUND_GENERAL_BOING2"},ramp={file="sound/of_pb_ramp.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN_SPURT"},rampIn={file="sound/of_pb_rampin.ogg",gain=0.7,fallback="SOUND_ACTION_METAL_STEP"},spin={file="sound/of_pb_spin.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},outlane={file="sound/of_pb_outlane.ogg",gain=0.8,fallback="SOUND_MENU_CAMERA_BUZZ"},tilt={file="sound/of_pb_tilt.ogg",gain=1.0,fallback="SOUND_MENU_CAMERA_BUZZ"},warn={file="sound/of_pb_warn.ogg",gain=0.9,fallback="SOUND_MENU_CAMERA_BUZZ"},over={file="sound/of_pb_over.ogg",gain=0.9,fallback="SOUND_MENU_BOWSER_LAUGH"},save={file="sound/of_pb_save.ogg",gain=0.8,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"bumper","sling","flip","target","lane","skill","scoop","plunge","kick","ramp","rampIn","spin","outlane","tilt","warn","over","save"}
local function play(name,t)
local row=name~=nil and G.SOUNDS[name]or nil
if row==nil or t==nil then return false end
if not OF.util.asks(OF.cabinet,"play_at")then return false end
return OF.cabinet.play_at(row,t.x,t.y+G.TOP*G.SHOW,t.z,t.o)end
G.play=play
function G.mario_frame(m)if m==nil or m.playerIndex~=0 then return false end
local c=m.controller
if c==nil then return false end
local aV=Y_BUTTON or 0x0080
if me==nil then
if G.ACT==nil or not OF.util.has_flag(c.buttonPressed or 0,aV)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local t=G.table_in_reach(m)if t==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,aV)end
return G.start(m,t)end
if OF.act.of(m)~=G.ACT then
U()me=nil
return false
end
local t=R(me.id)if t==nil or aK()then return G.stop(m,"gone")end
for i=1,(MAX_PLAYERS or 16)-1 do
local o,co=gMarioStates[i],gNetworkPlayers[i]if o~=nil and co~=nil and co.connected and OF.act.of(o)==G.ACT and(o.actionArg or 0)==me.id
and not T(i,"p"..tostring(me.id))and co.globalIndex<(gNetworkPlayers[0].globalIndex or 0)then
return G.stop(m,"taken")end
end
local aD,aL=c.buttonPressed or 0,c.buttonDown or 0
if OF.util.has_flag(aD,aV)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aV)end
return G.stop(m,"y")end
if OF.util.asks(OF.cabinet,"moderated")and OF.cabinet.moderated(0)then return G.stop(m,"moderation")end
if OF.util.asks(OF.cabinet,"idle_tick")and OF.cabinet.idle_tick(me,aL~=0 or X(c.stickX or 0)>10 or X(c.stickY or 0)>10)then
return G.stop(m,"idle")end
local bo=me.G
if bo.over and(OF.util.has_flag(aD,A_BUTTON or 0x8000)or OF.util.has_flag(aD,START_BUTTON or 0x1000))then
U()me.G,me.reported=G.new_game(me.id),false
bo=me.G
end
local cp,c2=(c.stickX or 0),(c.stickY or 0)
local c3,c4=0,0
if X(cp)>60 and X(me.stick.x)<25 then c3=cp>0 and 1 or-1 end
if c2>60 and X(me.stick.y)<25 then c4=1 end
me.stick.x,me.stick.y=cp,c2
local input={left=OF.util.has_flag(aL,L_TRIG or 0x20)or OF.util.has_flag(aL,Z_TRIG or 0x2000),right=OF.util.has_flag(aL,R_TRIG or 0x10),plunge=OF.util.has_flag(aL,A_BUTTON or 0x8000),nudgeX=c3,nudgeY=c4,}
local bC,bD=bo.up[1],bo.up[2]G.frame(bo,input)if(bo.up[1]and not bC)or(bo.up[2]and not bD)then P(bo,"flip")end
me.pending=me.pending or{}for name in pairs(bo.heard or{})do
play(name,t)me.pending[name]=true
end
local dR,dS,dT,face=G.front_of(t)me.ease=min(1,me.ease+0.2)m.pos.x=me.from.x+(dR-me.from.x)*me.ease
m.pos.z=me.from.z+(dT-me.from.z)*me.ease
m.pos.y=dS
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
m.actionArg=me.id
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,L_TRIG,R_TRIG,Z_TRIG,X_BUTTON,START_BUTTON})do
if b~=nil and b~=START_BUTTON then OF.input.take(m,b)end
end
end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
c.stickX,c.stickY,c.stickMag=0,0,0
if bo.frames%G.STREAM_EVERY==0 then G.send_stream(bo)end
if bo.over then U()end
return true
end
local function ax(m)if m==nil then return 0 end
if m.playerIndex~=0 then
local t=R(m.actionArg or 0)if t~=nil then
local dU,dV,dW,face=G.front_of(t)m.pos.x,m.pos.y,m.pos.z=dU,dV,dW
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
OF.util.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local aR=o.header.gfx
aR.pos.x,aR.pos.y,aR.pos.z=m.pos.x,m.pos.y,m.pos.z
aR.angle.x,aR.angle.y,aR.angle.z=0,m.faceAngle.y,0
end
return 0
end
G.act_pinball=ax
if G.ACT~=nil then at_load("hook_mario_action",G.ACT,{every_frame=ax})end
function G.geometry_allowed(m)if m==nil or G.ACT==nil then return nil end
if OF.act.of(m)==G.ACT then return false end
return nil
end
at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)
local function a1(eo)
local out={}for i,b in ipairs(eo.balls)do
if i>6 then break end
if(b.h or 0)>0.5 then
out[#out+1]=string.format("%.0f,%.0f,%.0f",floor(b.x+0.5),floor(b.y+0.5),floor(b.h+0.5))else
out[#out+1]=string.format("%.0f,%.0f",floor(b.x+0.5),floor(b.y+0.5))end
end
return#out>0 and table.concat(out,";")or"-"end
local function bits(list)
local v=0
for k,on in ipairs(list)do if on then v=v+(1<<(k-1))end end
return v
end
function G.send_stream(aN)if me==nil and aN~=nil then return end
local data
if aN==nil then
data={ofp=G.PACKET_STREAM,id=0,b="-",f1=0,f2=0,sc=0,bn=0,st=0,from=0}else
local sn=OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,me.pending or{})or 0
for k in pairs(me.pending or{})do me.pending[k]=nil end
data={ofp=G.PACKET_STREAM,id=me.id,b=a1(aN),f1=floor(aN.phi[1]*100+0.5),f2=floor(aN.phi[2]*100+0.5),sc=aN.score,bn=aN.ball,pl=floor(aN.pull*100),sp=floor(aN.spinA*100),sn=sn,lt=bits(aN.inlanes)+((aN.kickback and 1 or 0)<<2)+((aN.lockLit and 1 or 0)<<3),st=bits(aN.targets)+(bits(aN.lanes)<<3)+((aN.multi and 1 or 0)<<6)+((aN.tilted and 1 or 0)<<7)+((aN.over and 1 or 0)<<8)+(bits({aN.flash[1]>0,aN.flash[2]>0,aN.flash[3]>0})<<9)+((aN.skillLive and aN.skill or 0)<<12)}end
local c5=gNetworkPlayers[0]data.from=c5~=nil and c5.globalIndex or 0
data.t=(get_global_timer~=nil and get_global_timer()or 0)%1000000
if OF.util.asks(OF.util,"send_area_unreliable")then OF.util.send_area_unreliable(data)end
end
G.TRACK_CUT=400
function G.view_track(id,v,balls,t)
local MC=OF.machines
if MC==nil or type(MC.track_put)~="function"then return false end
local was=v.tracked or 0
for i=1,ah(was,#balls)do
local key="pb"..id..":"..i
local q,old=balls[i],v.target~=nil and v.target[i]or nil
if q==nil or#balls~=was or old==nil or(q.x-old.x)^2+(q.y-old.y)^2>G.TRACK_CUT*G.TRACK_CUT then
MC.track_drop(key)end
if q~=nil then MC.track_put(key,t,q.x,q.y,q.h or 0,0)end
end
MC.track_put("pbf"..id,t,v.phi[1],v.phi[2],0,0)v.tracked=#balls
return true
end
function G.view_untrack(id,v)
local bR=OF.machines
if bR==nil or type(bR.track_drop)~="function"then return end
for i=1,ah(6,v~=nil and v.tracked or 0)do bR.track_drop("pb"..id..":"..i)end
bR.track_drop("pbf"..id)if v~=nil then v.tracked=0 end
end
G.views={}
function G.hear_stream(data)
local li=OF.util.local_from_global(data.from)if li==nil or li==0 then return end
local m=gMarioStates[li]if data.id==0 then
for id,v in pairs(G.views)do if v.who==li then G.view_untrack(id,v);G.views[id]=nil end end
return
end
if m==nil or OF.act.of(m)~=G.ACT or(m.actionArg or 0)~=data.id then return end
if T(li,"p"..tostring(data.id))then return end
local v=G.views[data.id]or{balls={}}G.views[data.id]=v
local aS=get_global_timer~=nil and get_global_timer()or 0
if v.who~=li or aS-(v.at or 0)>45 then G.view_untrack(data.id,v);v.target=nil end
v.who,v.at=li,aS
local balls={}for one in string.gmatch(data.b or"","[^;]+")do
local x,y,h=string.match(one,"^(%-?%d+),(%-?%d+),?(%d*)$")if x~=nil then balls[#balls+1]={x=tonumber(x),y=tonumber(y),h=tonumber(h)or 0}end
end
v.phi={(data.f1 or 0)/100,(data.f2 or 0)/100}G.view_track(data.id,v,balls,data.t~=nil and floor(data.t)or nil)v.target=balls
v.score,v.ball,v.pull=data.sc or 0,data.bn or 1,(data.pl or 0)/100
v.spin=(data.sp or 0)/100
local st=data.st or 0
v.targets={st&1~=0,st&2~=0,st&4~=0}v.lanes={st&8~=0,st&16~=0,st&32~=0}v.multi,v.tilted,v.over=st&64~=0,st&128~=0,st&256~=0
v.flash={(st>>9)&1==1,(st>>10)&1==1,(st>>11)&1==1}v.skill=(st>>12)&3
local lt=data.lt or 0
v.inlanes={lt&1~=0,lt&2~=0}v.kickback,v.lockLit=lt&4~=0,lt&8~=0
if(data.sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
local t=R(data.id)if t~=nil then OF.cabinet.each_sound(G.SOUND_NAMES,data.sn,function(name)play(name,t)end)end
end
end
function G.hear_hi(data,bS)if not OF.util.is_host()then return end
local bT=bS
if bT==nil then bT=OF.util.asked_by(data)end
if bT==nil then return end
local c6=gNetworkPlayers[bT]if c6==nil then return end
local score,cq,id=math.floor(data.score or 0),math.floor(data.secs or 0),math.floor(data.id or 0)score=math.min(score,999999999)if id>=(1<<17)then return end
if score<=0 or id<=0 or score>(cq+5)*G.HI_RATE then return end
local list=G.hi_list()
local found=nil
for _,e in ipairs(list)do if e.id==id then found=e end end
if found~=nil and found.score>=score then return end
local name=(c6.name or"?"):gsub("[|:;]",""):sub(1,20)if found~=nil then
found.score,found.name=score,name
else
list[#list+1]={id=id,score=score,name=name}end
table.sort(list,function(a,b)return a.score>b.score end)while#list>G.HI_MOST do table.remove(list)end
local out={}for _,e in ipairs(list)do out[#out+1]=string.format("%.0f:%.0f:%s",e.id,e.score,e.name)end
OF.util.publish(G.HI_KEY,table.concat(out,"|"))end
function G.hi_list()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.HI_KEY]or nil
local out={}if type(text)~="string"then return out end
for id,score,name in string.gmatch(text,"(%d+):(%d+):([^|]*)")do
out[#out+1]={id=tonumber(id),score=tonumber(score),name=name}end
return out
end
function G.best_of(id)for _,e in ipairs(G.hi_list())do if e.id==id then return e end end
return nil
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_STREAM,{fields={id="int",b="str",f1="int",f2="int",sc="int",bn="int",st="int",from="gi",pl="int?",sp="int?",sn="int?",lt="int?",t="int?"}},G.hear_stream)
OF.packet_kind(G.PACKET_HI,{fields={id="int",score="int",secs="int"}},
function(data)G.hear_hi(data,nil)end)end
G.parts={}
local function ag(o)return o==nil or o.activeFlags==0 end
local function aW(o)if o~=nil then OF.util.drop_own(o)end end
local function piece(name,x,y,z)
local id=G.model(name)if id==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,id,x,y,z,nil)if o~=nil then
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=0,0,0
OF.util.optional("obj_scale",nil,o,G.SHOW/G.K)end
return o
end
local function place(o,t,dX,dY,up,a2)if ag(o)then return end
local dZ,d_=G.to_local(dX,dY)o.oPosX,o.oPosY,o.oPosZ=G.to_world(t,dZ,(up or 0)*G.SHOW,d_)o.oFaceAngleYaw=math.floor(t.yaw+(a2 or 0))%0x10000
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,o.header.gfx.angle,0,o.oFaceAngleYaw,0)end
end
local function hide(o)if ag(o)then return end
OF.util.optional("obj_scale",nil,o,0.0001)end
local function show(o,k)if ag(o)then return end
OF.util.optional("obj_scale",nil,o,(k or 1)*G.SHOW/G.K)end
local function aw(t)if me~=nil and me.id==t.id then
local aF=me.G
local balls={}for i,b in ipairs(aF.balls)do balls[i]={x=b.x,y=b.y,h=b.h or 0}end
return{balls=balls,phi=aF.phi,targets=aF.targets,lanes=aF.lanes,flash={aF.flash[1]>0,aF.flash[2]>0,aF.flash[3]>0},pull=aF.pull,skill=aF.skillLive and aF.skill or 0,spin=aF.spinA,inlanes=aF.inlanes,kickback=aF.kickback,lockLit=aF.lockLit,score=aF.score,ball=aF.ball,multi=aF.multi,tilted=aF.tilted,over=aF.over,slings={aF.slingFlash[1]>4,aF.slingFlash[2]>4},mult=aF.mult,save=aF.save>0,msg=aF.msgT>0 and aF.msg or nil,tilt=aF.tilt,mine=true}end
local v=G.views[t.id]
local now=get_global_timer~=nil and get_global_timer()or 0
if v~=nil and now-(v.at or 0)<45 and G.player_of(t.id)~=nil then
local bU=OF.machines
local track=bU~=nil and type(bU.track_at)=="function"v.balls=v.balls or{}for i,q in ipairs(v.target or{})do
local b=v.balls[i]if b==nil then b={}v.balls[i]=b end
local x,y,h=nil,nil,nil
if track then x,y,h=bU.track_at("pb"..t.id..":"..i)end
if x~=nil then b.x,b.y,b.h=x,y,h else b.x,b.y,b.h=q.x,q.y,q.h or 0 end
end
for i=#(v.target or{})+1,#v.balls do v.balls[i]=nil end
local f1,f2=nil,nil
if track then f1,f2=bU.track_at("pbf"..t.id)end
if f1~=nil then v.drawnPhi=v.drawnPhi or{}v.drawnPhi[1],v.drawnPhi[2]=f1,f2 end
return v
end
return{balls={{x=L.launch[1],y=L.launch[2]}},phi={G.FL_REST,G.FL_REST},targets={true,true,true},lanes={false,false,false},flash={false,false,false},pull=0,skill=0,spin=0}end
G.view_of=aw
G.PARTS_NEAR=1600
G.PARTS_MOST=6
local near={}G.NEAR_EVERY=5
G.IDLE_EVERY=15
local aM=-100
local function aP()
local f=get_global_timer~=nil and get_global_timer()or 0
if me==nil and f-aM<G.NEAR_EVERY and f>=aM then return near end
aM=f
for i=#near,1,-1 do near[i]=nil end
local bg=gLakituState
local cx,cz=0,0
if bg~=nil and bg.pos~=nil then cx,cz=bg.pos.x,bg.pos.z
elseif gMarioStates[0]~=nil then cx,cz=gMarioStates[0].pos.x,gMarioStates[0].pos.z end
local aT={}if G.ACT~=nil then
for i=0,(MAX_PLAYERS or 16)-1 do
local pm,c7=gMarioStates[i],gNetworkPlayers[i]if pm~=nil and c7~=nil and c7.connected and OF.act.of(pm)==G.ACT
and not T(i,"p"..tostring(pm.actionArg or 0))then aT[pm.actionArg or 0]=true end
end
end
local all=G.tables()if#all>0 and OF.util.asks(OF.cabinet,"prefetch")then OF.cabinet.prefetch(G.SOUNDS)end
for _,t in ipairs(all)do
local d=(t.x-cx)^2+(t.z-cz)^2
local played=(me~=nil and me.id==t.id)or aT[t.id]==true
local mine=me~=nil and me.id==t.id
if mine or(played and d<=G.PARTS_NEAR*G.PARTS_NEAR)then
near[#near+1]={t=t,d=-1}end
end
table.sort(near,function(a,b)return a.d<b.d end)for i=#near,G.PARTS_MOST+1,-1 do
if near[i].d>=0 then near[i]=nil end
end
return near
end
function G.draw()
local bE={}for _,e in ipairs(aP())do
local t=e.t
bE[t.id]=true
local am=G.parts[t.id]if am==nil then
am={balls={},fl={},bumpers={},targets={},lamps={}}G.parts[t.id]=am
end
local now=get_global_timer~=nil and get_global_timer()or 0
local bF=e.d>=0 and not(me~=nil and me.id==t.id)if bF and am.idleAt~=nil and now-am.idleAt<G.IDLE_EVERY and now>=am.idleAt then goto next_table end
am.idleAt=bF and now or nil
local v=aw(t)for i=1,ah(#v.balls,#am.balls)do
local b=v.balls[i]if b==nil then
aW(am.balls[i])am.balls[i]=nil
else
if ag(am.balls[i])then am.balls[i]=piece("of_pb_ball_geo",t.x,t.y,t.z)end
place(am.balls[i],t,b.x,b.y,b.h or 0)end
end
for k=1,2 do
if ag(am.fl[k])then am.fl[k]=piece("of_pb_flipper_geo",t.x,t.y,t.z)end
local f=L.flippers[k]
local ph=(v.drawnPhi or v.phi)[k]
local a=f[3]==1 and ph or(math.pi-ph)place(am.fl[k],t,f[1],f[2],0,a*0x8000/math.pi)end
for k,c8 in ipairs(L.bumpers)do
if ag(am.bumpers[k])then am.bumpers[k]=piece("of_pb_bumper_geo",t.x,t.y,t.z)end
place(am.bumpers[k],t,c8[1],c8[2],0)show(am.bumpers[k],v.flash[k]and 1.12 or 1)end
for k,tg in ipairs(L.targets)do
if ag(am.targets[k])then am.targets[k]=piece("of_pb_target_geo",t.x,t.y,t.z)end
place(am.targets[k],t,(tg[1]+tg[3])/2,(tg[2]+tg[4])/2,v.targets[k]and 0 or-16)end
for k,c9 in ipairs(L.lanes)do
if ag(am.lamps[k])then am.lamps[k]=piece("of_pb_lamp_geo",t.x,t.y,t.z)end
place(am.lamps[k],t,c9[1],c9[2]-26,0.5)
local bV=v.skill==k and(math.floor((get_global_timer~=nil and get_global_timer()or 0)/6)%2==0)if v.lanes[k]or bV then show(am.lamps[k])else hide(am.lamps[k])end
end
if ag(am.spinner)then am.spinner=piece("of_pb_spinner_geo",t.x,t.y,t.z)end
local cr=L.spinner
place(am.spinner,t,(cr[1]+cr[3])/2,cr[2],G.TOP+G.SPIN_AXLE)if not ag(am.spinner)then
am.spinner.oFaceAnglePitch=floor((v.spin or 0)*0x8000/math.pi)%0x10000
if am.spinner.header~=nil and am.spinner.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,am.spinner.header.gfx.angle,am.spinner.oFaceAnglePitch,am.spinner.oFaceAngleYaw,0)end
end
if ag(am.plunger)then am.plunger=piece("of_pb_plunger_geo",t.x,t.y,t.z)end
place(am.plunger,t,L.launch[1],L.launch[2]-G.R-4-40*(v.pull or 0),0)::next_table::end
for id,cs in pairs(G.parts)do
if not bE[id]then
for _,list in ipairs({cs.balls,cs.fl,cs.bumpers,cs.targets,cs.lamps})do
for _,o in pairs(list)do aW(o)end
end
aW(cs.plunger)aW(cs.spinner)G.parts[id]=nil
end
end
end
G.VIEW={margin=64,side=380,gap=44,top=92}G.WATCH_NEAR=900
G.INK={field0={18,20,58},field1={58,22,92},chrome={214,220,232},shade={6,6,16},rubber={244,244,248},red={236,56,64},amber={255,170,40},amberDim={92,58,20},cap={255,120,70},capLit={255,236,170},metal={196,204,216},target={246,200,48},ramp={90,176,236},star={255,244,200},green={80,240,140},cabinet={24,20,40},}
local bW={{60,470},{120,560},{200,450},{270,520},{350,470},{420,540},{100,880},{390,900},{240,650},{60,960},{430,1000},{300,380},{170,360},{230,260}}
local function sx(V,x)return V.x0+x*V.k end
local function sy(V,y)return V.y0+(G.L-y)*V.k end
local function line(C,ct,cu,d0,d1,w,c,a)
local dx,dy=d0-ct,d1-cu
local b6=ab(dx*dx+dy*dy)if b6<0.5 then return end
C.rotate(-math.deg(math.atan(dy,dx)),ct,cu)C.rect(ct,cu-w/2,b6,w,c,a)C.unrotate()end
local function ay(C,V,d3,d4,d5,d6,w,c,a)line(C,sx(V,d3),sy(V,d4),sx(V,d5),sy(V,d6),w,c,a)end
local function J(C,V,x,y,r,c,a,tex)
local d7,py,pr=sx(V,x),sy(V,y),r*V.k
C.quad(tex or"disc",d7-pr,py-pr,2*pr,2*pr,c,a)end
local function da(C,V,p,c,a)
local a3={{sx(V,p[1]),sy(V,p[2])},{sx(V,p[3]),sy(V,p[4])},{sx(V,p[5]),sy(V,p[6])}}table.sort(a3,function(m,n)return m[2]<n[2]end)
local top,b7=a3[1][2],a3[3][2]
local n=math.max(4,math.floor((b7-top)/3))
local step=(b7-top)/n
for i=0,n-1 do
local y=top+(i+0.5)*step
local lo,hi=nil,nil
for e=1,3 do
local m,q=a3[e],a3[e%3+1]if(y-m[2])*(y-q[2])<=0 and m[2]~=q[2]then
local x=m[1]+(q[1]-m[1])*(y-m[2])/(q[2]-m[2])lo=lo==nil and x or math.min(lo,x)hi=hi==nil and x or math.max(hi,x)end
end
if lo~=nil then C.rect(lo,top+i*step,hi-lo,step+0.6,c,a)end
end
end
function G.draw_table(C,v,bk,cv,k,a)
local V={x0=bk,y0=cv,k=k}
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
local px=math.max(1,k)C.rect(bk-14*px,cv-14*px,G.W*k+28*px,G.L*k+28*px,I.cabinet,a)
local aX=12
local h=815*k/aX
for i=0,aX-1 do
local t=i/(aX-1)
local c={I.field0[1]+(I.field1[1]-I.field0[1])*t,I.field0[2]+(I.field1[2]-I.field0[2])*t,I.field0[3]+(I.field1[3]-I.field0[3])*t}C.rect(bk,sy(V,0)-(i+1)*h,G.W*k,h+0.6,c,a)end
J(C,V,L.ARC.cx,L.ARC.cy,L.ARC.r,I.field1,a)for i,s in ipairs(bW)do
local tw=0.6+0.4*math.sin(now*0.08+i*1.7)J(C,V,s[1],s[2],7+(i%3)*2,I.star,0.35*tw*a,"glow")J(C,V,s[1],s[2],1.6+(i%3)*0.5,I.star,0.9*a)end
J(C,V,235,520,120,{120,80,220},0.18*a,"ring")J(C,V,235,520,90,{255,200,90},0.10*a,"glow")
local bG="STAR GATE"
local ls=0.62*k
C.text(bG,sx(V,235)-C.width(bG,ls)/2,sy(V,545),ls,I.star,0.16*a)for _,b in ipairs(L.bumpers)do J(C,V,b[1],b[2],b[3]+16,{80,120,230},0.55*a,"ring")end
do
local d8=L.rampPath
for i=1,#d8-1 do
local p,q=d8[i],d8[i+1]
local my=(p[2]+q[2])/2
local f
if my>=L.ARC.cy then f=I.field1 else
local t=az(my/L.ARC.cy,0,1)f={I.field0[1]+(I.field1[1]-I.field0[1])*t,I.field0[2]+(I.field1[2]-I.field0[2])*t,I.field0[3]+(I.field1[3]-I.field0[3])*t}end
local c={f[1]+(I.ramp[1]-f[1])*0.22,f[2]+(I.ramp[2]-f[2])*0.22,f[3]+(I.ramp[3]-f[3])*0.22}
local dx,dy=q[1]-p[1],q[2]-p[2]
local dl=ab(dx*dx+dy*dy)
local db,dc=dl>0 and dx/dl*1.5 or 0,dl>0 and dy/dl*1.5 or 0
ay(C,V,p[1]-db,p[2]-dc,q[1]+db,q[2]+dc,L.RAMP_W*k,c,a)end
end
local bl=L.scoop
J(C,V,bl[1],bl[2],bl[3]+9,I.amber,(v.lockLit and(0.6+0.4*math.sin(now*0.3))or 0.25)*a,"ring")J(C,V,bl[1],bl[2],bl[3],I.shade,a)for kk,ln in ipairs(L.lanes)do
local b8=(v.lanes~=nil and v.lanes[kk])or(v.skill==kk and math.floor(now/6)%2==0)if b8 then J(C,V,ln[1],ln[2]-26,22,I.amber,0.7*a,"glow")end
J(C,V,ln[1],ln[2]-26,8,b8 and I.amber or I.amberDim,a)end
for d9,bX in ipairs(L.inlanes)do
local b9=v.inlanes~=nil and v.inlanes[d9]if b9 then J(C,V,bX[1],bX[2]-34,20,I.amber,0.7*a,"glow")end
J(C,V,bX[1],bX[2]-34,7,b9 and I.amber or I.amberDim,a)end
local ko=L.outlanes[1]if v.kickback then J(C,V,ko[1],ko[2]+40,22,I.green,0.7*a,"glow")end
J(C,V,ko[1],ko[2]+40,7,v.kickback and I.green or{20,70,40},a)for ea,t in ipairs(L.targets)do
local up=v.targets==nil or v.targets[ea]ay(C,V,t[1],t[2],t[3],t[4],(up and 7 or 3)*k,up and I.target or{70,60,20},a)end
for _,s in ipairs(G.SEGS)do
if not s.arc then
ay(C,V,s[1]+1.5,s[2]-2,s[3]+1.5,s[4]-2,math.max(2,5*k),I.shade,0.6*a)ay(C,V,s[1],s[2],s[3],s[4],math.max(2,4*k),I.chrome,a)end
end
do
local A,steps=L.ARC,54
for pass=1,2 do
local dd,de=pass==1 and 1.5 or 0,pass==1 and-2 or 0
local w=pass==1 and math.max(2,5*k)or math.max(2,4*k)
local c,eb=pass==1 and I.shade or I.chrome,pass==1 and 0.6*a or a
for i=0,steps-1 do
local df,dg=math.pi*i/steps,math.pi*(i+1)/steps
ay(C,V,A.cx+A.r*math.cos(df)+dd,A.cy+A.r*math.sin(df)+de,A.cx+A.r*math.cos(dg)+dd,A.cy+A.r*math.sin(dg)+de,w,c,eb)end
end
end
local g=L.gate
ay(C,V,g[1],g[2],g[3],g[4],math.max(2,4*k),I.metal,a)for ec,s in ipairs(L.slings)do
da(C,V,s,I.rubber,0.92*a)
local ca=v.slings~=nil and v.slings[ec]ay(C,V,s[3],s[4],s[5],s[6],(ca and 9 or 6)*k,ca and{255,220,120}or I.red,a)end
for _,p in ipairs(L.posts)do
J(C,V,p[1],p[2],p[3]+2,I.red,a)J(C,V,p[1],p[2],p[3]-1,I.rubber,a)end
for ed,b in ipairs(L.bumpers)do
local bH=v.flash~=nil and v.flash[ed]if bH then J(C,V,b[1],b[2],b[3]+30,I.cap,0.8*a,"glow")end
J(C,V,b[1],b[2],b[3],I.rubber,a)J(C,V,b[1],b[2],b[3]*0.82,I.metal,a)J(C,V,b[1],b[2],b[3]*0.62,bH and I.capLit or I.cap,a)J(C,V,b[1],b[2],b[3]*0.26,bH and{255,255,255}or I.capLit,a)end
local sp=L.spinner
local th=math.max(1.5,12*math.abs(math.cos(v.spin or 0)))*k
C.rect(sx(V,sp[1]),sy(V,sp[2])-th/2,(sp[3]-sp[1])*k,th,I.metal,a)C.rect(sx(V,sp[1]+8),sy(V,sp[2])-th/4,(sp[3]-sp[1]-16)*k,th/2,I.target,a)do
local ee,ek,hw=L.rampPath,L.rampAcross,L.RAMP_W/2
for i=1,#ee-1 do
local p,q,u,w=ee[i],ee[i+1],ek[i],ek[i+1]for _,bh in ipairs({1,-1})do
ay(C,V,p[1]+bh*u[1]*hw,p[2]+bh*u[2]*hw,q[1]+bh*w[1]*hw,q[2]+bh*w[2]*hw,math.max(1.5,3*k),{170,220,255},0.75*a)end
end
end
for dh=1,2 do
local f=L.flippers[dh]
local cb=(v.drawnPhi or v.phi)~=nil and(v.drawnPhi or v.phi)[dh]or G.FL_REST
local cc=f[3]==1 and cb or(math.pi-cb)
local tx,ty=f[1]+G.FL_LEN*math.cos(cc),f[2]+G.FL_LEN*math.sin(cc)ay(C,V,f[1],f[2],tx,ty,(G.FL_R0+G.FL_R1)*k,I.red,a)J(C,V,f[1],f[2],G.FL_R0,I.red,a)J(C,V,tx,ty,G.FL_R1,I.red,a)ay(C,V,f[1],f[2],tx,ty,(G.FL_R0+G.FL_R1-5)*k,I.rubber,a)J(C,V,f[1],f[2],G.FL_R0-2.5,I.rubber,a)J(C,V,f[1],f[2],3.5,I.metal,a)end
local ao=64
C.rect(bk,sy(V,ao),475*k,ao*k,I.cabinet,a)C.rect(bk,sy(V,ao),475*k,math.max(2,3*k),C.ACC,a)
local cy=v.pull or 0
local ky=L.launch[2]-G.R-4-40*cy
C.rect(sx(V,L.launch[1]-4),sy(V,ky),8*k,math.max(0,ky+14)*k,I.metal,a)C.rect(sx(V,L.launch[1]-12),sy(V,ky-8),24*k,12*k,I.red,a)
local an="STAR GATE"
local as=0.36*k
C.text(an,sx(V,237)-C.width(an,as)/2,sy(V,ao)+12*k,as,C.HOT,a)
local bY={{"RAMP",L.ramp[1][1],L.ramp[1][2]-44},{"LOCK",L.scoop[1],L.scoop[2]-40},{"KICK",L.outlanes[1][1]+2,L.outlanes[1][2]+66}}for _,w in ipairs(bY)do
local ws=0.24*k
C.text(w[1],sx(V,w[2])-C.width(w[1],ws)/2,sy(V,w[3]),ws,I.star,0.55*a)end
for _,b in ipairs(v.balls or{})do
local up=(b.h or 0)/50
local r=G.R*(1+0.3*up)J(C,V,b.x+3+10*up,b.y-4-14*up,G.R,I.shade,0.45*a)J(C,V,b.x,b.y,r,{150,156,170},a)J(C,V,b.x-r*0.12,b.y+r*0.12,r*0.78,{214,220,232},a)J(C,V,b.x-r*0.38,b.y+r*0.38,r*0.3,{255,255,255},0.95*a)end
if v.tilted then C.rect(bk,cv,G.W*k,G.L*k,{200,20,40},0.28*a)end
C.rotate(-58,sx(V,40),sy(V,1000))C.rect(sx(V,40),sy(V,1000),520*k,46*k,{255,255,255},0.05*a)C.rect(sx(V,40),sy(V,1000)+60*k,520*k,14*k,{255,255,255},0.04*a)C.unrotate()return V
end
local function bn(C,u,x,y,w,v,a)
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
C.rect(x,y,w,520*u,I.cabinet,0.96*a)C.rect(x,y,w,10*u,C.HOT,a)
local title="STAR GATE"
local ts=C.fit_scale(title,1.1*u,w-48*u,0.5*u)C.text(title,x+24*u+4*u,y+34*u+4*u,ts,C.HOT,a)C.text(title,x+24*u,y+34*u,ts,C.ACC,a)
local gy=y+140*u
C.rect(x+20*u,gy,w-40*u,120*u,{10,6,4},a)C.quad("halftone",x+20*u,gy,w-40*u,120*u,I.amber,0.10*a)
local score=G.fmt(v.score or 0)
local ss=C.fit_scale(score,1.25*u,w-80*u,0.4*u)C.text(score,x+w/2-C.width(score,ss)/2,gy+26*u,ss,I.amber,a)
local a8=v.over and OF.lang.t("GAME OVER")or OF.lang.fill("BALL @",tostring(math.min(v.ball or 1,G.BALLS)).."/"..G.BALLS)C.text_cap(a8,x+36*u,gy+150*u,0.42*u,C.PAPER,a)if(v.mult or 1)>1 then
C.text_cap_right(OF.lang.fill("BONUS x@",tostring(v.mult)),x+w-36*u,gy+150*u,0.42*u,C.ACC,a)end
local chips={{word="MULTIBALL",on=v.multi,c=C.HOT},{word="LOCK",on=v.lockLit,c=I.amber},{word="KICKBACK",on=v.kickback,c=I.green},}
local di=gy+190*u
for i,ch in ipairs(chips)do
local cw=(w-40*u-2*12*u)/3
local dj=x+20*u+(i-1)*(cw+12*u)
local on=ch.on and(ch.word~="MULTIBALL"or math.floor(now/8)%2==0)C.para(dj,di,cw,44*u,10*u,on and ch.c or{40,36,52},a)
local ws=C.fit_scale(OF.lang.t(ch.word),0.34*u,cw-28*u,0.2*u)
local word=OF.lang.t(ch.word)
local dm=on and(type(C.readable)=="function"and C.readable(C.PAPER,ch.c)or C.INK)or C.MUTE
C.text_cap(word,dj+cw/2-C.width(word,ws)/2,di+22*u,ws,dm,a)end
if v.msg~=nil and v.msg~=""then
local word=string.upper(OF.lang.t(v.msg))
local dn=gy+270*u
local bI=v.tilted and C.HOT or C.ACC
C.para(x+12*u,dn,w-24*u,70*u,18*u,bI,a)
local ms=C.fit_scale(word,0.7*u,w-80*u,0.3*u)
local dp=type(C.readable)=="function"and C.readable(C.PAPER,bI)or C.INK
C.text_cap(word,x+w/2-C.width(word,ms)/2,dn+35*u,ms,dp,a)end
end
local function a9(C,u,x,y,w,v,id,a)
local I=G.INK
C.rect(x,y,w,300*u,I.cabinet,0.96*a)C.rect(x,y,w,10*u,C.ACC,a)C.text_cap(OF.lang.t("TABLE BEST"),x+24*u,y+48*u,0.42*u,C.ACC,a)
local best=G.best_of(id)if best~=nil then
local s=G.fmt(best.score)C.text_cap(s,x+24*u,y+104*u,0.7*u,I.amber,a)C.name_cap(best.name,x+24*u,y+150*u,0.42*u,C.PAPER,a,w-48*u,"pb:best")else
C.text_cap(OF.lang.t("No game yet"),x+24*u,y+104*u,0.42*u,C.MUTE,a)end
local bJ=math.min(1,(v.tilt or 0)/3.2)C.text_cap(OF.lang.t("TILT"),x+24*u,y+206*u,0.36*u,C.PAPER,a)C.rect(x+110*u,y+194*u,w-134*u,22*u,{40,36,52},a)C.rect(x+110*u,y+194*u,(w-134*u)*bJ,22*u,bJ>0.68 and C.HOT or C.ACC,a)C.text_cap(OF.lang.t("PLUNGER"),x+24*u,y+256*u,0.36*u,C.PAPER,a)C.rect(x+160*u,y+244*u,w-184*u,22*u,{40,36,52},a)C.rect(x+160*u,y+244*u,(w-184*u)*(v.pull or 0),22*u,I.amber,a)end
G.HINTS={{key="L",label="Left flipper"},{key="R",label="Right flipper"},{key="A",label="Plunger"},{key="Stick",label="Nudge"},{key="Y",label="Step off"}}G.overlayLog={}
function G.overlay()if me==nil then return false end
if OF.util.menu_has_screen()then return false end
local C=OF.edge
if C==nil or type(C.unit)~="function"then return false end
local t=R(me.id)if t==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local u,sw,ef=C.unit()
local eg=me.G
me.openAt=(me.openAt or 0)+1
local a=math.min(1,me.openAt/8)
local VW=G.VIEW
local bZ=ef-(VW.top+76+40)*u
local k=bZ/G.L
local fw=G.W*k
local x0=sw/2-fw/2
local y0=VW.top*u+(1-a)*30*u
C.begin(a,u)if OF.util.asks(OF.cabinet,"frame")then OF.cabinet.frame(x0,y0,fw,G.L*k,OF.lang.t("PINBALL"),G.HINTS,0.55)end
local v=aw(t)G.draw_table(C,v,x0,y0,k,1)
local ap=math.min(VW.side*u,x0-VW.gap*u-VW.margin*u)if ap>180*u then
bn(C,u,x0-VW.gap*u-ap,y0,ap,v,1)a9(C,u,x0+fw+VW.gap*u,y0,ap,v,me.id,1)end
local K=OF.cabinet
if OF.util.asks(K,"strip")then
local dq=ap>180*u and(x0-VW.gap*u-ap)or x0
local dr=ap>180*u and ap or fw
K.strip(C,u,"pinball",eg.score or 0,dq,y0+G.L*k-40*u,dr,a)if eg.over and OF.util.asks(K,"board")then
local b_,dt=math.min(fw*0.9,520*u),G.L*k*0.62
local cA,by=x0+fw/2-b_/2,y0+G.L*k*0.18
K.plate(C,cA-8*u,by-56*u,b_+16*u,dt+64*u,a)K.say(OF.lang.t("TABLE BEST"),cA+b_/2,by-28*u,0.5*u,G.INK.amber,a,"center")
local name=(OF.util.plain and OF.util.plain(gNetworkPlayers[0].name or"")or""):gsub("[|:#]","")K.board(C,u,"pinball",cA,by,b_,dt,a,(math.floor((get_global_timer()or 0)/150)%2)+1,{score=eg.score,name=name:sub(1,K.HI_NAME or 12)})end
end
C.finish()
local a4=G.overlayLog
a4.x0,a4.y0,a4.k,a4.side,a4.balls=x0,y0,k,ap,#(v.balls or{})return true
end
function G.watch_overlay()if me~=nil or OF.util.menu_has_screen()then return false end
local C=OF.edge
if C==nil or type(C.unit)~="function"then return false end
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local best,du=nil,G.WATCH_NEAR*G.WATCH_NEAR
for _,t in ipairs(G.tables())do
local d=(t.x-m.pos.x)^2+(t.z-m.pos.z)^2
local v=G.views[t.id]if d<du and v~=nil and G.player_of(t.id)~=nil then best,du=t,d end
end
if best==nil then return false end
local v=aw(best)if v==nil or v.score==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local u,eh,sh=C.unit()
local k=0.40*sh/G.L
local bK=G.W*k
local bL=eh-bK-60*u
local bM=sh*0.30
C.begin(1,u)
local who=G.player_of(best.id)
local dv=who~=nil and gNetworkPlayers[who]or nil
C.rect(bL-16*u,bM-70*u,bK+32*u,56*u,G.INK.cabinet,0.94)C.rect(bL-16*u,bM-70*u,bK+32*u,6*u,C.ACC,1)if dv~=nil then C.name_cap(dv.name or"?",bL,bM-40*u,0.36*u,C.PAPER,1,bK*0.6,"pb:watch")end
C.text_cap_right(G.fmt(v.score or 0),bL+bK,bM-40*u,0.4*u,G.INK.amber,1)G.draw_table(C,v,bL,bM,k,0.95)C.finish()return true
end
function G.use_label(m)
local t=G.table_in_reach(m)if t==nil or me~=nil then return nil end
return{x=t.x,y=t.y,z=t.z,word="Play"}end
local function fmt(n)
local s=tostring(math.floor(n))
local out=s:reverse():gsub("(%d%d%d)","%1,"):reverse()if out:sub(1,1)==","then out=out:sub(2)end
return out
end
G.fmt=fmt
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.mario_frame(m)end,OF.LOCAL_MARIO)hook_event(HOOK_UPDATE,function()G.draw()end)if type(OF.cabinet)=="table"and type(OF.cabinet.hud_share)=="function"then OF.cabinet.hud_share(function()if not G.overlay()then G.watch_overlay()end
end)end
function G.forget()G.parts,G.views={},{}G.forget_scans()me=nil
return true
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end)
function G.ready()return true
end
