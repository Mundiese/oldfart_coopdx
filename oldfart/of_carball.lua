OF=OF or{}
OF.sscar=OF.sscar or{}
local P=OF.sscar
local J,N,min,ah,floor=math.sqrt,math.abs,math.min,math.max,math.floor
local bI,bJ,cb=math.sin,math.cos,(math.atan2 or math.atan)
local a6=J(2)
P.TICK=1/120
P.SUBSTEPS=4
P.FRAME=P.TICK*P.SUBSTEPS
P.GRAVITY=650
P.CAR_MASS=180
P.CAR_SIZE={len=120.507,wid=86.6994,hgt=38.6591}
P.CAR_OFFSET={f=13.8757,u=20.755}
P.WHEELS={
{51.25,25.90,20.755,12.5,38.755},{51.25,-25.90,20.755,12.5,38.755},
{-33.75,29.50,20.755,15.0,37.055},{-33.75,-29.50,20.755,15.0,37.055},
}
P.REST=17
P.TRAVEL=12
P.CAR_MAX_SPEED=2300
P.CAR_MAX_ANG=5.5
P.MAXSPEED=2200
P.MAXSPEED_KEEP=2100
P.MAXSPEED_KEEP_TIME=1
P.THROTTLE_ACCEL=1600
P.BRAKE_ACCEL=3500
P.COAST_ACCEL=525
P.STOP_SPEED=25
P.AIR_THROTTLE=200/3
P.CURVATURE={{0,0.0069},{500,0.00398},{1000,0.00235},
{1500,0.001375},{1750,0.0011},{2300,0.00088}}
P.STEER_ANGLE={{0,0.53356},{500,0.31930},{1000,0.18203},
{1500,0.10570},{1750,0.08507},{3000,0.03454}}
P.SLIDE_ANGLE={{0,0.39235},{2500,0.12610}}
P.SLIDE_RISE,P.SLIDE_FALL=5,2
P.GRIP=30
P.SLIDE_GRIP=0.1
P.BOOST_MAX=100
P.BOOST_USE=100/3
P.BOOST_MIN_TIME=0.1
P.BOOST_ACCEL_GROUND=2975/3
P.BOOST_ACCEL_AIR=3175/3
P.BOOST_START=100/3
P.JUMP_IMPULSE=875/3
P.JUMP_ACCEL=4375/3
P.JUMP_MIN_TIME=0.025
P.JUMP_MAX_TIME=0.2
P.JUMP_PRE_MIN=0.62
P.JUMP_RESET_PAD=1/40
P.DOUBLEJUMP_WINDOW=1.25
P.FLIP_DEADZONE=0.5
P.FLIP_INITIAL=500
P.FLIP_TORQUE_TIME=0.65
P.FLIP_TORQUE_ROLL=260
P.FLIP_TORQUE_PITCH=224
P.FLIP_PITCHLOCK_EXTRA=0.3
P.FLIP_Z_DAMP=0.35
P.FLIP_Z_DAMP_START,P.FLIP_Z_DAMP_END=0.15,0.21
P.FLIP_FORWARD_SCALE,P.FLIP_SIDE_SCALE,P.FLIP_BACK_SCALE=1,1.9,2.5
P.FLIP_BACK_X=16/15
P.AIR_TORQUE={130,95,400}
P.AIR_DAMP={30,20,50}
P.TORQUE_SCALE=2*math.pi/65536*1000
P.LAND_REACH=700
P.LAND_SPRING=60
P.LAND_DAMP=15
P.LAND_GIVE=0.7
P.LAND_TIME=1.0
P.LAND_INTENT={stick=0.5,fresh=0.25}
P.WHEEL_GATE=0.25
P.MIDDLE_GATE=0.35
P.SPRING_K=9000
P.SPRING_C=300
P.SETTLE_K=45
P.SETTLE_D=12
P.CORNER_SPIN=3
P.CORNER_HARD=600
P.CORNER_HARD_RESTITUTION=0.12
P.RIGHT_NEAR=130
P.RIGHT_SPEED=1400
P.RIGHT_TIME=0.4
P.RIGHT_LIFT=300
P.RIGHT_STICK_LIFT=200
P.AUTO_RIGHT=1.2
P.CAR_WORLD_RESTITUTION,P.CAR_WORLD_FRICTION=0.3,0.3
P.BALL_RADIUS=91.25
P.BALL_MASS=30
P.BALL_RESTITUTION=0.6
P.BALL_FRICTION=0.35
P.BALL_DRAG=0.03
P.BALL_MAX_SPEED=6000
P.BALL_MAX_ANG=6
P.BALL_REST_Y=93.15
P.CARBALL_RESTITUTION,P.CARBALL_FRICTION=0,2
P.EXTRA_UP=0.35
P.EXTRA_FORWARD=0.65
P.EXTRA_MAX_DELTA=4600
P.EXTRA_CURVE={{0,0.65},{500,0.65},{2300,0.55},{4600,0.30}}
P.BUMP_COOLDOWN=0.25
P.BUMP_FRONT=64.5
P.BUMP_GROUND={{0,5/6},{1400,1100},{2200,1530}}
P.BUMP_AIR={{0,5/6},{1400,1390},{2200,1945}}
P.BUMP_UP={{0,2/6},{1400,278},{2200,417}}
P.DEMO_RESPAWN=3
P.PAD_SMALL={radius=144,height=95,amount=12,cooldown=3}
P.PAD_BIG={radius=208,height=95,amount=100,cooldown=10}
P.PADS_SMALL={
{0,-4240},{-1792,-4184},{1792,-4184},{-940,-3308},{940,-3308},
{0,-2816},{-3584,-2484},{3584,-2484},{-1788,-2300},{1788,-2300},
{-2048,-1036},{0,-1024},{2048,-1036},{-1024,0},{1024,0},
{-2048,1036},{0,1024},{2048,1036},{-1788,2300},{1788,2300},
{-3584,2484},{3584,2484},{0,2816},{-940,3308},{940,3308},
{-1792,4184},{1792,4184},{0,4240},
}
P.PADS_BIG={{-3584,0},{3584,0},{-3072,4096},{3072,4096},
{-3072,-4096},{3072,-4096}}
P.KICKOFF={
{-2048,-2560,45},{2048,-2560,-45},{-256,-3840,0},{256,-3840,0},
{0,-4608,0},{-2304,-4608,0},{2304,-4608,0},{-2688,-4608,0},
}
P.RESPAWN={{-2304,-4608,0},{-2688,-4608,0},{2304,-4608,0},{2688,-4608,0}}
local function ai(points,x)
local n=#points
if n==0 then return 0 end
if x<=points[1][1]then return points[1][2]end
for i=2,n do
local a,b=points[i-1],points[i]
if x<=b[1]then
local t=(x-a[1])/(b[1]-a[1])
return a[2]+(b[2]-a[2])*t
end
end
return points[n][2]
end
P.curve=ai
local function X(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
P.clamp=X
local function aA(v)
if v>0 then return 1 elseif v<0 then return-1 end
return 0
end
local function G(iP,iQ,iR,iS,by,iT)return iP*iS+iQ*by+iR*iT end
local function cross(gi,gj,gk,gl,by,gm)
return gj*gm-gk*by,gk*gl-gi*gm,gi*by-gj*gl
end
P.cross=cross
local function U(x,y,z)
local l=J(x*x+y*y+z*z)
if l<1e-9 then return 0,0,0,0 end
return x/l,y/l,z/l,l
end
P.norm=U
local function a8(x,y,z,et,ev,ew,cc)
local c,s=bJ(cc),bI(cc)
local iU,iV,iW=cross(et,ev,ew,x,y,z)
local d=G(et,ev,ew,x,y,z)*(1-c)
return x*c+iU*s+et*d,y*c+iV*s+ev*d,z*c+iW*s+ew*d
end
P.rotate=a8
P.FIELD={W=4096,L=5120,H=2044,D=8064,R=320,
GW=892.755,GH=642.775,GD=880}
function P.arena(scale,kind)
scale=scale or 1
local F=P.FIELD
local K=kind~=nil and P.KINDS[kind]or nil
if K~=nil then F=K.field end
local A={
scale=scale,kind=K~=nil and kind or"soccer",
W=F.W*scale,L=F.L*scale,H=F.H,D=F.D*scale,R=F.R,
GW=F.GW,GH=F.GH,GD=F.GD,
}
A.a=A.W-A.R
A.b=A.L-A.R
A.c=A.D-A.R*a6
A.yLo,A.yHi=A.R,A.H-A.R
A.zc=A.c-A.a
A.xc=A.c-A.b
A.goalLine=A.L+P.BALL_RADIUS
if K~=nil then
A.launch=K.launch
if K.setup~=nil then K.setup(A)end
end
return A
end
local function ae(iX,iY,dm,dn,iZ,i_)
local dx,dz=iZ-dm,i_-dn
local ll=dx*dx+dz*dz
if ll<1e-9 then return dm,dn end
local t=((iX-dm)*dx+(iY-dn)*dz)/ll
t=X(t,0,1)
return dm+dx*t,dn+dz*t
end
local function aH(A,cE,cF)
local best,gn,gp=nil,0,0
local function try(ez,eA)
local d=(cE-ez)*(cE-ez)+(cF-eA)*(cF-eA)
if best==nil or d<best then best,gn,gp=d,ez,eA end
end
try(ae(cE,cF,A.a,0,A.a,A.zc))
try(ae(cE,cF,A.a,A.zc,A.xc,A.b))
try(ae(cE,cF,A.xc,A.b,0,A.b))
return gn,gp
end
function P.arena_sdf(A,x,y,z)
local cz,cA=N(x),N(z)
local eB,eC=(x<0)and-1 or 1,(z<0)and-1 or 1
local bj=cz<=A.a and cA<=A.b and(cz+cA)<=A.c
if bj and y>=A.yLo and y<=A.yHi then
local d,cG,cH,cI=A.a-cz,-eB,0,0
local e=A.b-cA
if e<d then d,cG,cH,cI=e,0,0,-eC end
e=(A.c-cz-cA)/a6
if e<d then d,cG,cH,cI=e,-eB/a6,0,-eC/a6 end
e=y-A.yLo
if e<d then d,cG,cH,cI=e,0,1,0 end
e=A.yHi-y
if e<d then d,cG,cH,cI=e,0,-1,0 end
return A.R+d,cG,cH,cI
end
local eD,eE
if bj then
eD,eE=cz,cA
else
eD,eE=aH(A,cz,cA)
end
local i0=X(y,A.yLo,A.yHi)
local dx,dy,dz=eD*eB-x,i0-y,eE*eC-z
local i1,i2,i3,cJ=U(dx,dy,dz)
if cJ<1e-6 then return A.R,0,1,0 end
return A.R-cJ,i1,i2,i3
end
P.GOAL_ROUND=170
function P.goal_back(A)return A.GH/2 end
function P.goal_sdf(A,x,y,z)
local s=(z<0)and-1 or 1
local dp=z*s
local rb=P.goal_back(A)
local r=min(P.GOAL_ROUND,rb)
local cK=rb-r
local eF=A.GW-r
local ya,yb,zc=rb,A.GH-rb,A.L+A.GD-rb
local i4=N(x)
local gq,gr=X(y,ya,yb),min(dp,zc)
local qy,qz=y-gq,dp-gr
local l2=J(qy*qy+qz*qz)
local dx,e2=i4-eF,l2-cK
if dx<=0 and e2<=0 then
if-dx<-e2 then return r-dx,(x<0)and 1 or-1,0,0 end
if l2<1e-6 then return r-e2,0,1,0 end
return r-e2,0,-qy/l2,-qz/l2*s
end
local i5=X(x,-eF,eF)
local py,gs=y,dp
if e2>0 then py,gs=gq+qy/l2*cK,gr+qz/l2*cK end
local i6,i7,i8,cL=U(i5-x,py-y,(gs-dp)*s)
if cL<1e-6 then return r,0,1,0 end
return r-cL,i6,i7,i8
end
function P.sdf(A,x,y,z)
if A.sdfFn~=nil then return A.sdfFn(x,y,z)end
local d,gt,gu,gv=P.arena_sdf(A,x,y,z)
if A.carSdf~=nil then return A.carSdf(A,d,gt,gu,gv,x,y,z)end
if A.GW>0 and N(x)<A.GW+A.R and N(z)>A.L-A.R-400 and y<A.GH+A.R then
local g,i9,ja,jb=P.goal_sdf(A,x,y,z)
if g>d then return g,i9,ja,jb end
end
return d,gt,gu,gv
end
function P.scored(A,jc,by,eG)
if A.scoredFn~=nil then return A.scoredFn(A,jc,by,eG)end
if eG>=A.goalLine then return 1 end
if eG<=-A.goalLine then return-1 end
return nil
end
P.BALLS={
soccer={radius=91.25,rest=93.15,mass=30,restitution=0.6,friction=0.35,
drag=0.03,up=0.35},
breakthrough={radius=100.2565,rest=102.15,mass=30,restitution=0.6,friction=0.35,
drag=0.03,up=0.35},
rimrush={radius=96.3831,rest=98.3,mass=30,restitution=0.6,friction=0.35,
drag=0.03,up=0.35,upGround=0.35*1.55},
puck={radius=114.25,rest=31.25,mass=50,restitution=0.8,friction=0.1,
drag=0.06,up=0.35,flat=true,half=31.25,slide=220},
}
function P.use_ball(kind)
local B=P.BALLS[kind or"soccer"]or P.BALLS.soccer
P.BALL_RADIUS,P.BALL_REST_Y,P.BALL_MASS=B.radius,B.rest,B.mass
P.BALL_RESTITUTION,P.BALL_FRICTION,P.BALL_DRAG=B.restitution,B.friction,B.drag
P.EXTRA_UP,P.EXTRA_UP_GROUND=B.up,B.upGround
P.BALL_FLAT,P.PUCK_HALF,P.PUCK_SLIDE=B.flat==true,B.half,B.slide
P.BALL_KIND=kind or"soccer"
return B
end
P.TILE={s=442.5,w=766.4,row=663.75,z0=442.5,first=13,rows=7}
P.TILE.inr=P.TILE.w/2
P.TILE_PER_SIDE=70
function P.tile_list()
if P.tileList~=nil then return P.tileList end
local gw,out,starts=P.TILE,{},{}
for _,side in ipairs({-1,1})do
local at=0
for k=0,gw.rows-1 do
local n=gw.first-k
starts[k]=at
for j=0,n-1 do
out[#out+1]={x=(j-(n-1)/2)*gw.w,z=side*(gw.z0+k*gw.row),
side=side,row=k,col=j}
at=at+1
end
end
end
P.tileList,P.tileStarts=out,starts
return out
end
function P.tile_at(x,z)
local list=P.tile_list()
local eH=P.TILE
local side=z<0 and-1 or 1
local jd=N(z)
local k0=floor((jd-eH.z0)/eH.row+0.5)
local best,bu=nil,nil
for k=k0-1,k0+1 do
if k>=0 and k<eH.rows then
local n=eH.first-k
local j0=floor(x/eH.w+(n-1)/2+0.5)
for j=j0-1,j0+1 do
if j>=0 and j<n then
local i=(side<0 and 0 or P.TILE_PER_SIDE)+P.tileStarts[k]+j+1
local t=list[i]
local dx,dz=x-t.x,z-t.z
local d=dx*dx+dz*dz
if bu==nil or d<bu then best,bu=i,d end
end
end
end
end
if best==nil then return nil end
local t=list[best]
local dx,dz=N(x-t.x),N(z-t.z)
if dx>eH.inr or dz>eH.s-dx/math.sqrt(3)then return nil end
return best
end
function P.tiles_round(i,rings)
local list=P.tile_list()
local t=list[i]
local out={}
if t==nil then return out end
local cd=rings*P.TILE.w*1.05
for j,u in ipairs(list)do
if u.side==t.side then
local dx,dz=u.x-t.x,u.z-t.z
if dx*dx+dz*dz<=cd*cd+1 then out[#out+1]=j end
end
end
return out
end
local function a_(A,i)
return i~=nil and A.tileState~=nil and A.tileState[i]==2
end
local dq=math.sqrt(3)
function P.hole_edge(A,i,x,z)
local gh=P.TILE
local t=P.tile_list()[i]
local best,eI,eJ=nil,0,0
for e=0,5 do
local ce=math.rad(60-60*e)
local gy,gA=t.x+math.cos(ce)*2*gh.inr,t.z+math.sin(ce)*2*gh.inr
if not a_(A,P.tile_at(gy,gA))then
local gB,gC=math.rad(90-60*e),math.rad(30-60*e)
local je,jf=t.x+math.cos(gB)*gh.s,t.z+math.sin(gB)*gh.s
local jg,jh=t.x+math.cos(gC)*gh.s,t.z+math.sin(gC)*gh.s
local eK,eM=ae(x,z,je,jf,jg,jh)
local d=J((x-eK)*(x-eK)+(z-eM)*(z-eM))
if best==nil or d<best then
best=d
if d>1e-6 then
eI,eJ=(x-eK)/d,(z-eM)/d
else
eI,eJ=-math.cos(ce),-math.sin(ce)
end
end
end
end
return best,eI,eJ
end
local _=dq
local function ap(A,x,y,z)
local i=(y<3*P.BALL_RADIUS)and P.tile_at(x,z)or nil
if not a_(A,i)then
if y>=0 then return P.sdf(A,x,y,z)end
local d,ji,lK,jj=P.arena_sdf(A,x,A.H*0.5,z)
return d,ji,0,jj
end
local d,jk,gD,jl=P.arena_sdf(A,x,A.H*0.5,z)
gD=0
local h,jm,jn=P.hole_edge(A,i,x,z)
if h~=nil then
local aQ=J(h*h+y*y)
if aQ<d then
if aQ<1e-6 then return 0,0,1,0 end
return aQ,jm*h/aQ,y/aQ,jn*h/aQ
end
end
return d,jk,gD,jl
end
local function az(A,lL,by,jo)
if by<-1.5*P.BALL_RADIUS then return jo<0 and-1 or 1 end
return nil
end
P.HOOP={r=720,oval=0.9,back=500,rim=400,tube=34,net=8,score=270,ramp=520}
local function aj(A,x,z)
local H=P.HOOP
local s=z<0 and-1 or 1
local a,b=H.r,H.r/H.oval
local dx,dz=x,z-s*(A.L-H.back)
if dz*s>=0 then
return N(dx)-a,(dx<0)and-1 or 1,0
end
local dr,du=N(dx),N(dz)
local tx,tz=0.70710678,0.70710678
for _=1,4 do
local eN=(a*a-b*b)*tx*tx*tx/a
local eO=(b*b-a*a)*tz*tz*tz/b
local gE,gF=a*tx-eN,b*tz-eO
local qx,eP=dr-eN,du-eO
local r,q=J(gE*gE+gF*gF),J(qx*qx+eP*eP)
if q<1e-9 then break end
tx=min(1,ah(0,(qx*r/q+eN)/a))
tz=min(1,ah(0,(eP*r/q+eO)/b))
local t=J(tx*tx+tz*tz)
tx,tz=tx/t,tz/t
end
local gG,gH=a*tx,b*tz
local gx,gz=gG/(a*a),gH/(b*b)
local gI=J(gx*gx+gz*gz)
local gJ,gK=gx/gI,gz/gI
local gL,gM=dr-gG,du-gH
local bU=J(gL*gL+gM*gM)
if(dr/a)*(dr/a)+(du/b)*(du/b)<1 then bU=-bU end
return bU,(dx<0)and-gJ or gJ,(dz<0)and-gK or gK
end
P.hoop_frame=aj
local function bw(A,x,y,z)
local H=P.HOOP
local q,eQ,eR=aj(A,x,z)
local eS=y-H.rim
local rl=J(q*q+eS*eS)
local rim,d2,d3,d4=rl-H.tube,0,1,0
if rl>1e-6 then d2,d3,d4=eQ*q/rl,eS/rl,eR*q/rl end
local vy=ah(0,y-H.rim)
local nl=J(q*q+vy*vy)
local net,cM,cN,cO=nl-H.net,0,1,0
if nl>1e-6 then
cM,cN,cO=eQ*q/nl,vy/nl,eR*q/nl
else
cM,cN,cO=-eQ,0,-eR
end
return rim,d2,d3,d4,net,cM,cN,cO
end
local function aI(A,d,gN,gO,gP,x,y,z)
if N(z)<A.L-P.HOOP.back-P.HOOP.r/P.HOOP.oval-200 then return d,gN,gO,gP end
local rim,jp,jq,jr=bw(A,x,y,z)
if rim<d then return rim,jp,jq,jr end
return d,gN,gO,gP
end
local function bV(eT,py,eU,eV,js,by)
local ex,ey=js-eU,by-eV
local t=((eT-eU)*ex+(py-eV)*ey)/(ex*ex+ey*ey)
if t<0 then t=0 elseif t>1 then t=1 end
local eW,eX=eU+ex*t,eV+ey*t
return J((eT-eW)*(eT-eW)+(py-eX)*(py-eX)),eW,eX
end
function P.hoop_skirt(q,y)
local H=P.HOOP
local W,Ht=H.ramp,H.rim+H.tube
local best,eY,eZ=bV(q,y,0,0,W,0)
local gQ,gR,gS=bV(q,y,W,0,0,Ht)
if gQ<best then best,eY,eZ=gQ,gR,gS end
local gT,gU,gV=bV(q,y,0,Ht,0,0)
if gT<best then best,eY,eZ=gT,gU,gV end
local inside=q>0 and y>0 and q/W+y/Ht<1
if best<1e-6 then return 0,(q<0)and-1 or 0,(q<0)and 0 or 1 end
local nq,gW=(q-eY)/best,(y-eZ)/best
if inside then return-best,-nq,-gW end
return best,nq,gW
end
local function aE(A,x,y,z)
local d,gX,gY,gZ=P.sdf(A,x,y,z)
local H=P.HOOP
if N(z)<A.L-H.back-H.r/H.oval-H.ramp-200 then return d,gX,gY,gZ end
local q,ju,jv=aj(A,x,z)
local k,kq,jw=P.hoop_skirt(q,y)
if k<d then return k,ju*kq,jw,jv*kq end
return d,gX,gY,gZ
end
local function aR(A,jA,by,g_)
local H=P.HOOP
if by>=H.score then return nil end
if aj(A,jA,g_)<-H.net then return g_<0 and-1 or 1 end
return nil
end
P.PUCK_BANK,P.PUCK_BANK_MIN,P.PUCK_REST,P.PUCK_LAND=0.8,300,18,0.15
P.PUCK_LIFT={share=0.16,min=140,low=0.3,nose=0.15,edge=0.6}
P.PUCK_STICK=1100
P.PUCK_WEIGHT=1.8
function P.puck_tick(b,A,bK)
local half=P.PUCK_HALF or 31.25
local bx=math.max(0,P.BALL_RADIUS-half)
local ux,uy,uz=b.ux or 0,b.uy or 1,b.uz or 0
b.vy=b.vy-P.GRAVITY*(P.PUCK_WEIGHT or 1)*bK
if b.onSurf and uy>0.995 and b.vy<400 then b.vy=b.vy-P.PUCK_STICK*bK end
local bW=(1-P.BALL_DRAG)^bK
b.vx,b.vy,b.vz=b.vx*bW,b.vy*bW,b.vz*bW
local sp=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if sp>P.BALL_MAX_SPEED then
local k=P.BALL_MAX_SPEED/sp
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
b.wx,b.wz=0,0
b.wy=X((b.wy or 0)*(0.5^bK),-P.BALL_MAX_ANG*4,P.BALL_MAX_ANG*4)
b.x,b.y,b.z=b.x+b.vx*bK,b.y+b.vy*bK,b.z+b.vz*bK
b.bounced,b.onSurf=nil,false
local field=A.ballSdf or P.sdf
local ak=0
for _=1,2 do
local d,nx,aJ,nz=field(A,b.x,b.y,b.z)
local k=nx*ux+aJ*uy+nz*uz
local jB,jC,jD,jE=U(-(nx-ux*k),-(aJ-uy*k),-(nz-uz*k))
local g0,py,g1=b.x,b.y,b.z
if jE>1e-6 and d<P.BALL_RADIUS+half then
g0,py,g1=b.x+jB*bx,b.y+jC*bx,b.z+jD*bx
d,nx,aJ,nz=field(A,g0,py,g1)
end
local cf=half-d
if cf>0 then
b.x,b.y,b.z=b.x+nx*cf,b.y+aJ*cf,b.z+nz*cf
local vn=G(b.vx,b.vy,b.vz,nx,aJ,nz)
sp=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if vn<0 then
if-vn>ah(P.PUCK_BANK_MIN,sp*P.PUCK_BANK)then
local jF,_,jG,jH=U(nx,0,nz)
local mx,my,mz=nx,aJ,nz
if jH>1e-6 and aJ<0.8 then mx,my,mz=jF,0,jG end
local vm=G(b.vx,b.vy,b.vz,mx,my,mz)
if vm<0 then
local e=my>0.8 and P.PUCK_LAND or P.BALL_RESTITUTION
local a9=-(1+e)*vm
b.vx,b.vy,b.vz=b.vx+mx*a9,b.vy+my*a9,b.vz+mz*a9
if a9>250 then b.bounced=a9 end
local vt=b.vx*-mz+b.vz*mx
local jt=X(vt,-P.BALL_FRICTION*a9,P.BALL_FRICTION*a9)
b.vx,b.vz=b.vx+mz*jt,b.vz-mx*jt
b.wy=(b.wy or 0)+jt/P.BALL_RADIUS*2
end
vn=G(b.vx,b.vy,b.vz,nx,aJ,nz)
end
if vn<0 then
local e_,e0,e1,jI=U(-nz,0,nx)
if-vn>30 and jI>0.1 then
local ve=G(b.vx,b.vy,b.vz,e_,e0,e1)
local px,py,pz=b.vx-e_*ve,b.vy-e0*ve,b.vz-e1*ve
local was=J(px*px+py*py+pz*pz)
local pn=G(px,py,pz,nx,aJ,nz)
px,py,pz=px-nx*pn,py-aJ*pn,pz-nz*pn
local now=J(px*px+py*py+pz*pz)
if now>1e-6 then px,py,pz=px*was/now,py*was/now,pz*was/now end
b.vx,b.vy,b.vz=e_*ve+px,e0*ve+py,e1*ve+pz
else
b.vx,b.vy,b.vz=b.vx-nx*vn,b.vy-aJ*vn,b.vz-nz*vn
end
end
end
if N(G(nx,aJ,nz,ux,uy,uz))>0.25 or-vn<=P.PUCK_BANK_MIN then
ux,uy,uz=nx,aJ,nz
end
b.onSurf=true
ak=ah(ak,aJ)
end
end
local cg=P.PUCK_SLIDE or 0
if b.onSurf and cg>0 then
local cP=cg*(0.7+0.3*ah(0,ak))*bK
sp=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if sp<=cP then
b.vx,b.vy,b.vz=0,0,0
else
local k=(sp-cP)/sp
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
sp=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if sp<P.PUCK_REST and ak>0.9 then b.vx,b.vy,b.vz,b.wy=0,0,0,0 end
end
b.ux,b.uy,b.uz=ux,uy,uz
return b
end
P.KINDS={
breakthrough={
field={W=5400,L=5300,H=2044,D=7903,R=320,GW=0,GH=0,GD=0},
launch={tick=31,vy=985},
kickoff={{-1867,-2380,45},{1867,-2380,-45},{-256,-3576,0},{256,-3576,0},
{0,-4088,0},{-2176,-3410,0},{2176,-3410,0},{-1152,-4300,0}},
respawn={{-2176,-3410,0},{-1152,-3100,0},{2176,-3410,0},{1152,-3100,0}},
pads={big={},small={}},
setup=function(A)
A.ballSdf,A.scoredFn=ap,az
A.tileState=A.tileState or{}
end,
},
rimrush={
field={W=3200,L=4000,H=1820,D=6200,R=320,GW=0,GH=0,GD=0},
launch={tick=32,vy=1000},
kickoff={{-1536,-3431,0},{1536,-3431,0},{-256,-3145,0},{256,-3145,0},
{0,-3574,0},{-2100,-3431,0},{2100,-3431,0},{-1152,-3600,0}},
respawn={{-2100,-3431,0},{-1250,-3431,0},{2100,-3431,0},{1250,-3431,0}},
pads={
big={{-2347,3288},{2347,-3288},{-2347,-3288},{-2623,0},{2623,0},{2347,3288}},
small={{1657,-1144},{-1380,-2573},{0,-3145},{-1657,-1144},{1380,-2573},
{-552,572},{-1657,1144},{1657,1144},{1380,2573},{0,3145},
{552,572},{552,-572},{-552,-572},{-1380,2573}},
},
setup=function(A)
A.carSdf,A.ballSdf,A.scoredFn=aI,aE,aR
end,
},
puck={
field={W=3000,L=5000,H=1500,D=7000,R=120,GW=640,GH=300,GD=560},
kickoff={{-1500,-2500,45},{1500,-2500,-45},{-187,-3750,0},{187,-3750,0},
{0,-4400,0},{-1690,-4400,0},{1690,-4400,0},{-1000,-4400,0}},
respawn={{-1690,-4400,0},{-1970,-4400,0},{1690,-4400,0},{1970,-4400,0}},
padScale={3000/4096,5000/5120},
},
}
function P.euler(f,u)
return P.euler6(f.x,f.y,f.z,u.x,u.y,u.z)
end
function P.euler6(g2,g3,g4,jJ,g5,jK)
local dv=math.asin(X(-g3,-1,1))
local yaw=cb(g2,g4)
local xx,xy,xz=cross(jJ,g5,jK,g2,g3,g4)
local e3=cb(xy,g5)
local k=0x8000/math.pi
return floor(dv*k+0.5),floor(yaw*k+0.5),floor(e3*k+0.5)
end
function P.frame_of(dw,yaw,e4)
return P.frame_into(dw,yaw,e4,{},{})
end
function P.frame_into(ch,yaw,cQ,f,u)
local k=math.pi/0x8000
local e5,e6=bI(ch*k),bJ(ch*k)
local e7,e8=bI(yaw*k),bJ(yaw*k)
local g6,e9=bI(cQ*k),bJ(cQ*k)
f.x,f.y,f.z=e6*e7,-e5,e6*e8
u.x,u.y,u.z=-e8*g6+e5*e7*e9,e6*e9,e7*g6+e5*e8*e9
return f,u
end
function P.upright(cR)
local r=(cR or 0)*math.pi/180
return{x=bI(r),y=0,z=bJ(r)},{x=0,y=1,z=0}
end
local function aa(c)
local jL,jM,jN=cross(c.f.x,c.f.y,c.f.z,c.u.x,c.u.y,c.u.z)
return jL,jM,jN
end
P.right_of=aa
function P.point(c,fw,rt,up)
local jO,jP,jQ=aa(c)
return c.x+c.f.x*fw+jO*rt+c.u.x*up,
c.y+c.f.y*fw+jP*rt+c.u.y*up,
c.z+c.f.z*fw+jQ*rt+c.u.z*up
end
local function bh(c)
local fx,fy,fz=U(c.f.x,c.f.y,c.f.z)
local d=G(c.u.x,c.u.y,c.u.z,fx,fy,fz)
local fa,fc,fd=U(c.u.x-fx*d,c.u.y-fy*d,c.u.z-fz*d)
if fa==0 and fc==0 and fd==0 then fa,fc,fd=0,1,0 end
c.f.x,c.f.y,c.f.z=fx,fy,fz
c.u.x,c.u.y,c.u.z=fa,fc,fd
end
function P.new_car(x,y,z,cS,dA)
local f,u=P.upright(cS)
return{
x=x or 0,y=y or P.REST,z=z or 0,
vx=0,vy=0,vz=0,wx=0,wy=0,wz=0,
f=f,u=u,
boost=dA or P.BOOST_START,
wheels=0,onGround=true,groundN={x=0,y=1,z=0},
handbrake=0,
isJumping=false,hasJumped=false,jumpTime=0,
hasDoubleJumped=false,hasFlipped=false,isFlipping=false,
flipTime=0,airTime=0,airTimeSinceJump=0,flipRoll=0,flipPitch=0,
boosting=false,boostingTime=0,
maxspeed=false,maxspeedTime=0,
autoFlip=0,autoFlipDir=0,righting=0,lastStick=false,
lastJump=false,flipResetGot=false,ballWheels=0,
ticks=0,lastExtra=-10,
}
end
function P.speed(c)return J(c.vx*c.vx+c.vy*c.vy+c.vz*c.vz)end
function P.forward_speed(c)return G(c.vx,c.vy,c.vz,c.f.x,c.f.y,c.f.z)end
function P.place_car(c,x,z,cT,dB)
local f,u=P.upright(cT)
c.x,c.y,c.z=x,P.REST,z
c.vx,c.vy,c.vz,c.wx,c.wy,c.wz=0,0,0,0,0,0
c.f,c.u=f,u
c.boost=dB or P.BOOST_START
c.wheels,c.onGround=4,true
c.isJumping,c.hasJumped,c.jumpTime=false,false,0
c.hasDoubleJumped,c.hasFlipped,c.isFlipping=false,false,false
c.flipTime,c.airTime,c.airTimeSinceJump=0,0,0
c.boosting,c.boostingTime,c.maxspeed,c.maxspeedTime=false,0,false,0
c.handbrake,c.autoFlip,c.righting=0,0,0
c.lastExtra=-10
return c
end
local function aq(c,A,ball)
local n,bX,cU,cV,cW=0,0,0,0,0
local ba=0
for i=1,4 do
local w=P.WHEELS[i]
local g7,py,g8=P.point(c,w[1],w[2],w[3])
local d,g9,fe,ha=P.sdf(A,g7,py,g8)
local dC=w[3]+P.REST+P.TRAVEL
if d<=dC and G(g9,fe,ha,c.u.x,c.u.y,c.u.z)>P.WHEEL_GATE
and(A.groundMinY==nil or fe>=A.groundMinY)then
n=n+1
bX=bX+(d-w[3])
cU,cV,cW=cU+g9,cV+fe,cW+ha
end
if ball~=nil then
local ff,fg,fh=g7-ball.x,py-ball.y,g8-ball.z
local bz=G(ff,fg,fh,c.u.x,c.u.y,c.u.z)
local jR=ff*ff+fg*fg+fh*fh-P.BALL_RADIUS*P.BALL_RADIUS
local cX=bz*bz-jR
if cX>=0 then
local t=bz-J(cX)
if t>=-w[3]and t<=w[5]+w[4]+2 then ba=ba+1 end
end
end
end
if n>0 then
cU,cV,cW=U(cU,cV,cW)
end
return n,(n>0)and(bX/n)or 0,cU,cV,cW,ba
end
P.wheel_contacts=aq
function P.car_tick(c,am,A,dt,ball)
dt=dt or P.TICK
c.ticks=(c.ticks or 0)+1
if c.demolished then return c end
local ab=am.jump and not c.lastJump
c.lastJump=am.jump and true or false
local wheels,aB,aK,ny,aL,bb=aq(c,A,ball)
do
local hb,fi,oy,fj=P.sdf(A,c.x,c.y,c.z)
if hb<=P.REST+P.TRAVEL and G(fi,oy,fj,c.u.x,c.u.y,c.u.z)>P.MIDDLE_GATE
and G(c.vx,c.vy,c.vz,fi,oy,fj)<150
and(A.groundMinY==nil or oy>=A.groundMinY)then
wheels=math.max(wheels,3)
aB,aK,ny,aL=hb,fi,oy,fj
end
end
if wheels==0 and c.onGround and not c.isJumping and not c.hasJumped then
local d,fk,dD,fl=P.sdf(A,c.x,c.y,c.z)
local away=G(c.vx,c.vy,c.vz,fk,dD,fl)
if d<P.REST+45 and away<400 and G(fk,dD,fl,c.u.x,c.u.y,c.u.z)>0.3
and(A.groundMinY==nil or dD>=A.groundMinY)then
wheels,aB,aK,ny,aL=4,d,fk,dD,fl
end
end
if c.isFlipping and c.flipTime<P.FLIP_TORQUE_TIME and wheels<3 then wheels,aB=0,0 end
c.wheels=wheels
c.onGround=wheels>=3
c.ballWheels=bb
if wheels>0 then c.groundN.x,c.groundN.y,c.groundN.z=aK,ny,aL end
local ci=c.onGround or bb>=3
c.flipResetGot=(not c.onGround)and bb>=3 and(c.hasFlipped or c.hasDoubleJumped
or(c.hasJumped and not c.isJumping))
if am.handbrake then
c.handbrake=min(1,c.handbrake+P.SLIDE_RISE*dt)
else
c.handbrake=ah(0,c.handbrake-P.SLIDE_FALL*dt)
end
local a0=P.forward_speed(c)
local ad=N(a0)
local O=am.throttle or 0
if am.boost and c.boost>0 then O=1 end
local aS,aT,aU=0,-P.GRAVITY,0
local hc,hd,he=aa(c)
if wheels>0 then
if aB<P.REST then
local bY=P.REST-aB
c.x,c.y,c.z=c.x+aK*bY,c.y+ny*bY,c.z+aL*bY
elseif wheels>=3 and not c.isJumping and aB>P.REST+2
and G(c.vx,c.vy,c.vz,aK,ny,aL)<150 then
local bZ=(aB-P.REST)*0.5
c.x,c.y,c.z=c.x-aK*bZ,c.y-ny*bZ,c.z-aL*bZ
end
local vn=G(c.vx,c.vy,c.vz,aK,ny,aL)
if vn<0 and not c.isJumping and(wheels>=3 or aB<P.REST+2)then
c.vx,c.vy,c.vz=c.vx-aK*vn,c.vy-ny*vn,c.vz-aL*vn
end
local scale=(wheels<3)and 0.25 or 1
local ag=0
if c.handbrake>0 and am.handbrake then
ag=O*P.THROTTLE_ACCEL*ai({{0,1},{1400,0.1},{1410,0}},ad)
elseif N(O)>=0.001 then
if ad>P.STOP_SPEED and aA(O)~=aA(a0)then
ag=-aA(a0)*P.BRAKE_ACCEL
else
ag=O*P.THROTTLE_ACCEL*ai({{0,1},{1400,0.1},{1410,0}},ad)
end
else
if ad<P.STOP_SPEED then
ag=-a0/dt*0.5
else
ag=-aA(a0)*P.COAST_ACCEL
end
end
ag=ag*scale
aS,aT,aU=aS+c.f.x*ag,aT+c.f.y*ag,aU+c.f.z*ag
local a1=O~=0 or ad>P.STOP_SPEED
local aM=0.5
if a1 then aM=aM+(1-N(ny))end
aS,aT,aU=aS-aK*aM*P.GRAVITY,aT-ny*aM*P.GRAVITY,
aU-aL*aM*P.GRAVITY
local hf=G(c.vx,c.vy,c.vz,hc,hd,he)
local b_=P.GRIP*(1-(1-P.SLIDE_GRIP)*c.handbrake)
if O==0 and not a1 then b_=b_*0.5 end
local b0=hf*min(1,b_*dt)*scale
c.vx,c.vy,c.vz=c.vx-hc*b0,c.vy-hd*b0,c.vz-he*b0
if c.onGround then
local k=ai(P.CURVATURE,ad)
if c.handbrake>0 then
local base=ai(P.STEER_ANGLE,ad)
local dE=ai(P.SLIDE_ANGLE,ad)
k=k*(1+(dE/base-1)*c.handbrake)
end
local bk=a0
if A.kartTurn~=nil and ad<A.kartTurn and O~=0 then
bk=(ad>P.STOP_SPEED*2 and aA(a0)or aA(O))*A.kartTurn
end
local aV=(am.steer or 0)*k*bk
local jS,jT,jU=cross(c.u.x,c.u.y,c.u.z,aK,ny,aL)
local bA=18
c.wx=-aK*aV+jS*bA
c.wy=-ny*aV+jT*bA
c.wz=-aL*aV+jU*bA
c.isFlipping=false
else
local jV,jW,jX=cross(c.u.x,c.u.y,c.u.z,aK,ny,aL)
if O~=0 then
c.wx,c.wy,c.wz=c.wx+jV*80*dt*10,c.wy+jW*80*dt*10,
c.wz+jX*80*dt*10
aS,aT,aU=aS-aK*100,aT-ny*100,aU-aL*100
end
P.contact_settle(c,A,aK,ny,aL,dt)
end
end
if wheels<3 then
P.air_torque(c,am,dt,wheels==0)
if wheels==0 then P.land_assist(c,am,A,dt)end
if O~=0 and wheels==0 then
local t=(am.throttle or 0)*P.AIR_THROTTLE
aS,aT,aU=aS+c.f.x*t,aT+c.f.y*t,aU+c.f.z*t
end
end
if ci and not c.isJumping then
if c.hasJumped and c.jumpTime<P.JUMP_MIN_TIME+P.JUMP_RESET_PAD then
else
c.hasJumped,c.jumpTime=false,0
end
end
if c.isJumping then
c.isJumping=c.jumpTime<P.JUMP_MIN_TIME or(am.jump and c.jumpTime<P.JUMP_MAX_TIME)
elseif c.onGround and ab then
c.isJumping=true
c.jumpTime=0
c.vx,c.vy,c.vz=c.vx+c.u.x*P.JUMP_IMPULSE,c.vy+c.u.y*P.JUMP_IMPULSE,
c.vz+c.u.z*P.JUMP_IMPULSE
c.jumpedNow=true
ab=false
end
if c.isJumping then
c.hasJumped=true
local j=P.JUMP_ACCEL
if c.jumpTime<P.JUMP_MIN_TIME then j=j*P.JUMP_PRE_MIN end
aS,aT,aU=aS+c.u.x*j,aT+c.u.y*j,aU+c.u.z*j
end
if c.isJumping or c.hasJumped then c.jumpTime=c.jumpTime+dt end
if P.self_right(c,am,A,ab,wheels)then ab=false end
if(c.righting or 0)>0 then P.righting_tick(c,A,dt)end
if ci then
c.hasDoubleJumped,c.hasFlipped=false,false
c.airTime,c.airTimeSinceJump,c.flipTime=0,0,0
if c.onGround then c.isFlipping=false end
else
c.airTime=c.airTime+dt
if c.hasJumped and not c.isJumping then
c.airTimeSinceJump=c.airTimeSinceJump+dt
else
c.airTimeSinceJump=0
end
if ab and c.airTimeSinceJump<P.DOUBLEJUMP_WINDOW
and not c.hasDoubleJumped and not c.hasFlipped and c.autoFlip<=0 then
P.dodge(c,am,a0)
end
end
if c.isFlipping then
c.flipTime=c.flipTime+dt
if c.flipTime<=P.FLIP_TORQUE_TIME then
if c.flipTime>=P.FLIP_Z_DAMP_START and(c.vy<0 or c.flipTime<P.FLIP_Z_DAMP_END)then
c.vy=c.vy*(1-P.FLIP_Z_DAMP)^(dt*120)
end
end
elseif c.hasFlipped then
c.flipTime=c.flipTime+dt
end
if c.boost>0 then
if c.boosting then
c.boosting=am.boost or c.boostingTime<P.BOOST_MIN_TIME
else
c.boosting=am.boost and true or false
end
else
c.boosting=false
end
if c.boosting then
c.boostingTime=c.boostingTime+dt
c.boost=ah(0,c.boost-P.BOOST_USE*dt)
local b=c.onGround and P.BOOST_ACCEL_GROUND or P.BOOST_ACCEL_AIR
aS,aT,aU=aS+c.f.x*b,aT+c.f.y*b,aU+c.f.z*b
else
c.boostingTime=0
end
c.vx,c.vy,c.vz=c.vx+aS*dt,c.vy+aT*dt,c.vz+aU*dt
local cY=J(c.vx*c.vx+c.vy*c.vy+c.vz*c.vz)
if cY>P.CAR_MAX_SPEED then
local k=P.CAR_MAX_SPEED/cY
c.vx,c.vy,c.vz=c.vx*k,c.vy*k,c.vz*k
cY=P.CAR_MAX_SPEED
end
local wl=J(c.wx*c.wx+c.wy*c.wy+c.wz*c.wz)
if wl>P.CAR_MAX_ANG and not c.onGround then
local k=P.CAR_MAX_ANG/wl
c.wx,c.wy,c.wz=c.wx*k,c.wy*k,c.wz*k
wl=P.CAR_MAX_ANG
end
c.x,c.y,c.z=c.x+c.vx*dt,c.y+c.vy*dt,c.z+c.vz*dt
if wl>1e-9 then
local hg,ky,hh=c.wx/wl,c.wy/wl,c.wz/wl
local cj=wl*dt
c.f.x,c.f.y,c.f.z=a8(c.f.x,c.f.y,c.f.z,hg,ky,hh,cj)
c.u.x,c.u.y,c.u.z=a8(c.u.x,c.u.y,c.u.z,hg,ky,hh,cj)
bh(c)
end
P.car_world(c,A)
if c.maxspeed and c.maxspeedTime<P.MAXSPEED_KEEP_TIME then
c.maxspeed=cY>=P.MAXSPEED_KEEP
else
c.maxspeed=cY>=P.MAXSPEED
end
c.maxspeedTime=c.maxspeed and(c.maxspeedTime+dt)or 0
P.land_watch(c,wheels,dt,A)
return c
end
P.LAND_AIR=0.3
P.LAND_HOLD=0.15
P.LAND_GIVEUP=1.5
P.LAND_KEEP=64
P.LAND_NEAR=75
function P.land_watch(c,wheels,dF,A)
local T=c.landLog
if T==nil then
T={landings=0,wheels=0,off=0,rocks=0,settle={},next=1,air=0}
c.landLog=T
end
local L=T.open
local aF=wheels>0 or(A~=nil and P.sdf(A,c.x,c.y,c.z)<P.LAND_NEAR)
if L==nil then
if not aF then
T.air=T.air+dF
T.vn=G(c.vx,c.vy,c.vz,c.groundN.x,c.groundN.y,c.groundN.z)
return
end
if T.air>=P.LAND_AIR then
local n=c.groundN
local cZ=-G(c.vx,c.vy,c.vz,n.x,n.y,n.z)
L={t=0,held=0,stood=c.onGround,drops=0,impact=ah(cZ,-(T.vn or 0))}
T.open=L
T.landings=T.landings+1
c.landImpact=L.impact
c.landedAt=c.ticks
end
T.air=0
if L==nil then return end
end
L.t=L.t+dF
if c.onGround then
L.held=L.held+dF
if L.held>=P.LAND_HOLD then
T.wheels=T.wheels+1
if L.drops>0 then T.rocks=T.rocks+1 end
T.settle[T.next]=ah(0,L.t-L.held)
T.next=T.next%P.LAND_KEEP+1
T.open=nil
end
else
if L.held>0 then L.drops=L.drops+1 end
L.held=0
if not aF then L.away=(L.away or 0)+dF else L.away=0 end
if L.t>=P.LAND_GIVEUP or L.away>P.LAND_AIR then
T.off=T.off+1
if L.drops>0 then T.rocks=T.rocks+1 end
T.open=nil
T.air=aF and 0 or L.away
end
end
end
function P.land_report(c)
local aN=c~=nil and c.landLog or nil
if aN==nil then return{landings=0,wheels=0,share=0,median=0,rocks=0,off=0}end
local list={}
for _,v in pairs(aN.settle)do list[#list+1]=v end
table.sort(list)
local c_=#list>0 and list[math.floor((#list+1)/2)]or 0
local done=aN.wheels+aN.off
return{landings=aN.landings,wheels=aN.wheels,off=aN.off,rocks=aN.rocks,
share=done>0 and aN.wheels/done or 0,median=c_}
end
function P.contact_settle(c,A,cB,cC,cD,c0)
local hj=P.inv_inertia(c)
local jY,by,jZ=P.box(c)
local fm,ty,fo=0,0,0
for i=1,4 do
local w=P.WHEELS[i]
local hk,py,hm=P.point(c,w[1],w[2],w[3])
local d,fp,dG,fq=P.sdf(A,hk,py,hm)
local ck=w[3]+P.REST+P.TRAVEL
if d<=ck and G(fp,dG,fq,c.u.x,c.u.y,c.u.z)>P.WHEEL_GATE
and(A.groundMinY==nil or dG>=A.groundMinY)then
local x=min(P.TRAVEL*2,ck-d)
local hn,ho,hp=hk-jY,py-by,hm-jZ
local j_,j1,j2=cross(c.wx,c.wy,c.wz,hn,ho,hp)
local vn=G(c.vx+j_,c.vy+j1,c.vz+j2,fp,dG,fq)
local f=ah(0,P.SPRING_K*x-P.SPRING_C*vn)
local j3,j4,j5=cross(hn,ho,hp,fp*f,dG*f,fq*f)
fm,ty,fo=fm+j3,ty+j4,fo+j5
end
end
local dH,dI,dJ=hj(fm,ty,fo)
local an=G(dH,dI,dJ,cB,cC,cD)
dH,dI,dJ=dH-cB*an,dI-cC*an,dJ-cD*an
local c1,c2,c3=cross(c.u.x,c.u.y,c.u.z,cB,cC,cD)
local l=J(c1*c1+c2*c2+c3*c3)
local dK=math.atan(l,G(c.u.x,c.u.y,c.u.z,cB,cC,cD))
if l>1e-6 then c1,c2,c3=c1/l,c2/l,c3/l end
local wn=G(c.wx,c.wy,c.wz,cB,cC,cD)
local j6,j7,j8=c.wx-cB*wn,c.wy-cC*wn,c.wz-cD*wn
local b1=min(1,P.SETTLE_D*c0)
local b2=P.SETTLE_K*dK*c0
c.wx=c.wx+dH*c0+c1*b2-j6*b1
c.wy=c.wy+dI*c0+c2*b2-j7*b1
c.wz=c.wz+dJ*c0+c3*b2-j8*b1
return true
end
local function ax(c,A)
return P.sdf(A,c.x,c.y,c.z)
end
function P.land_intent(c,d5)
local I=P.LAND_INTENT
local c4=N(d5.roll or 0)
if c4>0.1 then return min(1,c4)end
local a7=N(d5.pitch or 0)
local fs=c.lastPitchIn or 0
if N(a7-fs)>0.2 then c.pitchMovedAt=c.ticks or 0 end
c.lastPitchIn=a7
if a7<=I.stick then return 0 end
local dL=((c.ticks or 0)-(c.pitchMovedAt or-1e9))*P.TICK
if dL>I.fresh then return 0 end
return min(1,a7)
end
function P.land_assist(c,hq,A,hr)
if c.isFlipping or(c.autoFlip or 0)>0 or(c.righting or 0)>0 then return false end
local d,sx,sy,sz=ax(c,A)
if d>P.LAND_REACH then return false end
if d<P.RIGHT_NEAR and G(c.u.x,c.u.y,c.u.z,sx,sy,sz)<-0.7 then return false end
local bl=-G(c.vx,c.vy,c.vz,sx,sy,sz)
if bl<0 and d>P.RIGHT_NEAR+40 then return false end
local ft=ah(0,d-P.REST)/ah(bl,200)
local near=X(1-ft/P.LAND_TIME,0,1)
local k=near*(1-P.LAND_GIVE*P.land_intent(c,hq))*(c.assist or 1)
if k<=0 then return false end
local b3,b4,b5=cross(c.u.x,c.u.y,c.u.z,sx,sy,sz)
local l=J(b3*b3+b4*b4+b5*b5)
local c5=G(c.u.x,c.u.y,c.u.z,sx,sy,sz)
if l<1e-4 then
if c5>0 then l,b3,b4,b5=0,0,0,0 else b3,b4,b5,l=c.f.x,c.f.y,c.f.z,1 end
end
local dM=math.atan(l,c5)
if l>0 then b3,b4,b5=b3/l,b4/l,b5/l end
local fu=G(c.wx,c.wy,c.wz,sx,sy,sz)
local j9,ka,kb=c.wx-sx*fu,c.wy-sy*fu,c.wz-sz*fu
local bd=P.LAND_SPRING*dM*k*hr
local b6=min(1,P.LAND_DAMP*k*hr)
c.wx=c.wx+b3*bd-j9*b6
c.wy=c.wy+b4*bd-ka*b6
c.wz=c.wz+b5*bd-kb*b6
return true
end
function P.self_right(c,cl,A,ao,wheels)
local bB=N(cl.pitch or 0)>0.6 or N(cl.yaw or 0)>0.6 or N(cl.roll or 0)>0.6
local bC=bB and not c.lastStick
c.lastStick=bB
if wheels>=3 or c.isFlipping or(c.righting or 0)>0 then
c.lying=0
return false
end
local fv=not bB and not cl.jump
local auto=false
if fv and P.speed(c)<120 and(c.assist or 1)>0 then
local d,kc,kd,ke=ax(c,A)
if d<=P.RIGHT_NEAR and G(c.u.x,c.u.y,c.u.z,kc,kd,ke)<=0.55 then
c.lying=(c.lying or 0)+P.TICK
auto=c.lying>=P.AUTO_RIGHT
else
c.lying=0
end
else
c.lying=0
end
if not(ao or bC or auto)then return false end
local d,fB,fC,fD=ax(c,A)
if d>P.RIGHT_NEAR or G(c.u.x,c.u.y,c.u.z,fB,fC,fD)>0.55 then return false end
if P.speed(c)>P.RIGHT_SPEED then return false end
c.righting=P.RIGHT_TIME
c.lying=0
c.rightN={x=fB,y=fC,z=fD}
local b7=ao and P.RIGHT_LIFT or P.RIGHT_STICK_LIFT
c.vx,c.vy,c.vz=c.vx+fB*b7,c.vy+fC*b7,c.vz+fD*b7
c.isFlipping,c.autoFlip=false,0
return ao
end
function P.righting_tick(c,A,kf)
c.righting=c.righting-kf
local n=c.rightN or{x=0,y=1,z=0}
local dN,dO,dP=cross(c.u.x,c.u.y,c.u.z,n.x,n.y,n.z)
local l=J(dN*dN+dO*dO+dP*dP)
local c6=G(c.u.x,c.u.y,c.u.z,n.x,n.y,n.z)
if l<1e-4 then
if c6>0 then c.wx,c.wy,c.wz=0,0,0 return end
dN,dO,dP,l=c.f.x,c.f.y,c.f.z,1
end
local cm=math.atan(l,c6)
local rate=cm/ah(c.righting,0.08)
c.wx,c.wy,c.wz=dN/l*rate,dO/l*rate,dP/l*rate
if c.righting<=0 or cm<0.05 then c.righting=0 end
end
function P.air_torque(c,c7,c8,bn)
local dQ,dR,dS=aa(c)
local av,cn,bf=c7.pitch or 0,c7.yaw or 0,c7.roll or 0
local aO=true
if c.isFlipping then
c.isFlipping=c.hasFlipped and c.flipTime<P.FLIP_TORQUE_TIME
end
if c.isFlipping then
local c9,aD=c.flipRoll,c.flipPitch
if c9~=0 or aD~=0 then
aO=false
local bL=1
if aD~=0 and av~=0 and aA(aD)==-aA(av)then
bL=1-min(N(av),1)
aO=true
end
aD=aD*bL
local tr=aD*P.FLIP_TORQUE_PITCH
local tf=c9*P.FLIP_TORQUE_ROLL
c.wx=c.wx+(dQ*tr+c.f.x*tf)*c8
c.wy=c.wy+(dR*tr+c.f.y*tf)*c8
c.wz=c.wz+(dS*tr+c.f.z*tf)*c8
end
end
if c.autoFlip>0 then aO=false end
if(c.righting or 0)>0 then return end
if aO and not bn then
local D=P.AIR_DAMP
local hs,ht,hu=c.f.x,c.f.y,c.f.z
local wp=G(c.wx,c.wy,c.wz,dQ,dR,dS)
local wy=G(c.wx,c.wy,c.wz,-c.u.x,-c.u.y,-c.u.z)
local wr=G(c.wx,c.wy,c.wz,hs,ht,hu)
local kg=bf*P.AIR_TORQUE[3]*0.5
local k=P.TORQUE_SCALE*c8
local fE,dy,fF=-wp*D[1],-wy*D[2],kg-wr*D[3]*(1-min(1,N(bf))*0.5)
c.wx=c.wx+(fE*dQ-dy*c.u.x+fF*hs)*k
c.wy=c.wy+(fE*dR-dy*c.u.y+fF*ht)*k
c.wz=c.wz+(fE*dS-dy*c.u.z+fF*hu)*k
return
end
if not(aO and bn)then return end
local aP=1
if c.isFlipping then
aP=0
elseif c.hasFlipped and c.flipTime<P.FLIP_TORQUE_TIME+P.FLIP_PITCHLOCK_EXTRA then
aP=0
end
local kh,D=P.AIR_TORQUE,P.AIR_DAMP
local hv,py,hw=dQ,dR,dS
local yx,yy,yz=-c.u.x,-c.u.y,-c.u.z
local hA,hB,hC=c.f.x,c.f.y,c.f.z
local tp=av*kh[1]*aP
local fG=cn*kh[2]
local fH=bf*kh[3]
local ki=G(c.wx,c.wy,c.wz,hv,py,hw)
local kj=G(c.wx,c.wy,c.wz,yx,yy,yz)
local kk=G(c.wx,c.wy,c.wz,hA,hB,hC)
local fI=ki*D[1]*(1-N(av*aP))
local dy=kj*D[2]*(1-N(cn))
local fJ=kk*D[3]
local k=P.TORQUE_SCALE*c8
c.wx=c.wx+((tp-fI)*hv+(fG-dy)*yx+(fH-fJ)*hA)*k
c.wy=c.wy+((tp-fI)*py+(fG-dy)*yy+(fH-fJ)*hB)*k
c.wz=c.wz+((tp-fI)*hw+(fG-dy)*yz+(fH-fJ)*hC)*k
end
function P.dodge(c,da,db)
local bo,co,bM=da.pitch or 0,da.yaw or 0,da.roll or 0
local hD=N(bo)+N(co)+N(bM)
if hD>=P.FLIP_DEADZONE then
c.flipTime=0
c.hasFlipped=true
c.isFlipping=true
local aw,aC=-bo,co+bM
if N(aC)<0.1 and N(aw)<0.1 then
aw,aC=0,0
else
local l=J(aw*aw+aC*aC)
aw,aC=aw/l,aC/l
end
c.flipPitch=-aw
c.flipRoll=aC
if N(aw)<0.1 then aw=0 end
if N(aC)<0.1 then aC=0 end
if aw~=0 or aC~=0 then
local back
if N(db)<100 then
back=aw<0
else
back=(aw>=0)~=(db>=0)
end
local cp=N(db)/P.CAR_MAX_SPEED
local vf=aw*P.FLIP_INITIAL
local vr=aC*P.FLIP_INITIAL
local fK=back and P.FLIP_BACK_SCALE or P.FLIP_FORWARD_SCALE
vf=vf*((fK-1)*cp+1)
vr=vr*((P.FLIP_SIDE_SCALE-1)*cp+1)
if back then vf=vf*P.FLIP_BACK_X end
local hx,hz=c.f.x,c.f.z
local hl=J(hx*hx+hz*hz)
if hl<1e-6 then hx,hz,hl=c.u.x,c.u.z,J(c.u.x*c.u.x+c.u.z*c.u.z)end
if hl>1e-6 then
hx,hz=hx/hl,hz/hl
local kl,km=-hz,hx
c.vx=c.vx+hx*vf+kl*vr
c.vz=c.vz+hz*vf+km*vr
end
end
c.dodgedNow=true
else
c.vx,c.vy,c.vz=c.vx+c.u.x*P.JUMP_IMPULSE,c.vy+c.u.y*P.JUMP_IMPULSE,
c.vz+c.u.z*P.JUMP_IMPULSE
c.hasDoubleJumped=true
c.doubleJumpedNow=true
end
end
function P.box(c)
local kn,ko,kp=P.point(c,P.CAR_OFFSET.f,0,P.CAR_OFFSET.u)
return kn,ko,kp,P.CAR_SIZE.len/2,P.CAR_SIZE.wid/2,P.CAR_SIZE.hgt/2
end
P.CORNERS={}
for _,kr in ipairs({-1,1})do
for _,ks in ipairs({-1,1})do
for _,up in ipairs({-1,1})do
P.CORNERS[#P.CORNERS+1]={kr,ks,up}
end
end
end
function P.car_world(c,A)
local kt,ku,kv=P.CAR_SIZE.len/2,P.CAR_SIZE.wid/2,P.CAR_SIZE.hgt/2
local al,a2,a3,a4,hE,py,hF=0,0,0,0,0,0,0
for _,k in ipairs(P.CORNERS)do
if not(k[3]<0 and c.wheels>0)then
local hG,hH,hI=P.point(c,P.CAR_OFFSET.f+k[1]*kt,k[2]*ku,P.CAR_OFFSET.u+k[3]*kv)
local d,hJ,hK,hL=P.sdf(A,hG,hH,hI)
if c.wheels>0 and G(hJ,hK,hL,c.u.x,c.u.y,c.u.z)>0.3 then d=0 end
if d<al then
al,a2,a3,a4,hE,py,hF=d,hJ,hK,hL,hG,hH,hI
end
end
end
if al>=0 then return false end
c.x,c.y,c.z=c.x-a2*al,c.y-a3*al,c.z-a4*al
local kw,by,kA=P.box(c)
local rx,ry,rz=hE-kw,py-by,hF-kA
local kB,kC,kD=cross(c.wx,c.wy,c.wz,rx,ry,rz)
local vx,hM,vz=c.vx+kB,c.vy+kC,c.vz+kD
local vn=G(vx,hM,vz,a2,a3,a4)
if vn>=0 then return true end
local dc=P.inv_inertia(c)
local kE,kF,kG=cross(rx,ry,rz,a2,a3,a4)
local kH,kI,kJ=dc(kE,kF,kG)
local kK,kL,kM=cross(kH,kI,kJ,rx,ry,rz)
local dT=1/P.CAR_MASS+G(kK,kL,kM,a2,a3,a4)
local e=P.CAR_WORLD_RESTITUTION
local bg=P.CAR_WORLD_FRICTION
if G(a2,a3,a4,c.u.x,c.u.y,c.u.z)>0 then
e,bg=0,0.6
elseif-vn>P.CORNER_HARD then
e=P.CORNER_HARD_RESTITUTION
end
local d6,d7,d8=c.wx,c.wy,c.wz
local j=-(1+e)*vn/dT
P.apply_impulse(c,a2*j,a3*j,a4*j,rx,ry,rz,dc)
local hN,hO,hP=vx-a2*vn,hM-a3*vn,vz-a4*vn
local hQ,hR,hS,tl=U(hN,hO,hP)
if tl>1e-6 then
local fL=min(bg*j,tl*P.CAR_MASS)
P.apply_impulse(c,-hQ*fL,-hR*fL,-hS*fL,rx,ry,rz,dc)
end
local dd,de,df=c.wx-d6,c.wy-d7,c.wz-d8
local added=J(dd*dd+de*de+df*df)
if added>P.CORNER_SPIN then
local k=P.CORNER_SPIN/added
c.wx,c.wy,c.wz=d6+dd*k,d7+de*k,d8+df*k
end
return true
end
function P.inv_inertia(c)
local L,W,H=P.CAR_SIZE.len,P.CAR_SIZE.wid,P.CAR_SIZE.hgt
local m=P.CAR_MASS/12
local kN=1/(m*(W*W+H*H))
local kO=1/(m*(L*L+H*H))
local kP=1/(m*(L*L+W*W))
local fM,fN,fO=c.f.x,c.f.y,c.f.z
local fP,fQ,fR=c.u.x,c.u.y,c.u.z
local hT,hU,hV=cross(fM,fN,fO,fP,fQ,fR)
return function(x,y,z)
local a=G(x,y,z,fM,fN,fO)*kN
local b=G(x,y,z,hT,hU,hV)*kO
local d=G(x,y,z,fP,fQ,fR)*kP
return fM*a+hT*b+fP*d,fN*a+hU*b+fQ*d,fO*a+hV*b+fR*d
end
end
function P.apply_impulse(c,hW,hX,hY,kQ,kR,kS,hZ)
c.vx,c.vy,c.vz=c.vx+hW/P.CAR_MASS,c.vy+hX/P.CAR_MASS,c.vz+hY/P.CAR_MASS
local kT,kU,kV=cross(kQ,kR,kS,hW,hX,hY)
local kW,kX,kY=hZ(kT,kU,kV)
c.wx,c.wy,c.wz=c.wx+kW,c.wy+kX,c.wz+kY
end
function P.new_ball(x,y,z)
return{x=x or 0,y=y or P.BALL_REST_Y,z=z or 0,
vx=0,vy=0,vz=0,wx=0,wy=0,wz=0,step=0}
end
function P.ball_tick(b,A,bD)
bD=bD or P.TICK
b.step=(b.step or 0)+1
local L=A.launch
if L~=nil and b.step==L.tick and N(b.vy)<1 and N(b.x)<1 and N(b.z)<1 then
b.vy=L.vy
end
if P.BALL_FLAT then return P.puck_tick(b,A,bD)end
if b.heat~=nil and P.heat_steer~=nil then P.heat_steer(b,A,bD)end
b.vy=b.vy-P.GRAVITY*bD
local b8=(1-P.BALL_DRAG)^bD
b.vx,b.vy,b.vz=b.vx*b8,b.vy*b8,b.vz*b8
local h_=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if h_>P.BALL_MAX_SPEED then
local k=P.BALL_MAX_SPEED/h_
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
local h0=J(b.wx*b.wx+b.wy*b.wy+b.wz*b.wz)
if h0>P.BALL_MAX_ANG then
local k=P.BALL_MAX_ANG/h0
b.wx,b.wy,b.wz=b.wx*k,b.wy*k,b.wz*k
end
b.x,b.y,b.z=b.x+b.vx*bD,b.y+b.vy*bD,b.z+b.vz*bD
b.bounced=nil
local d,bE,bi,bF
if A.ballSdf~=nil then
d,bE,bi,bF=A.ballSdf(A,b.x,b.y,b.z)
else
d,bE,bi,bF=P.sdf(A,b.x,b.y,b.z)
end
local cq=P.BALL_RADIUS-d
if cq>0 then
b.x,b.y,b.z=b.x+bE*cq,b.y+bi*cq,b.z+bF*cq
local r=P.BALL_RADIUS
local kZ,k_,k1=cross(b.wx,b.wy,b.wz,-bE*r,-bi*r,-bF*r)
local d9,ea,eb=b.vx+kZ,b.vy+k_,b.vz+k1
local vn=G(b.vx,b.vy,b.vz,bE,bi,bF)
if vn<0 then
local e=P.BALL_RESTITUTION
if vn>-60 then e=0 end
local bp=-(1+e)*vn
b.vx,b.vy,b.vz=b.vx+bE*bp,b.vy+bi*bp,b.vz+bF*bp
if bp>250 then b.bounced=bp end
if A.onLand~=nil and bi>0.7 then A.onLand(A,b,-vn)end
local fS=G(d9,ea,eb,bE,bi,bF)
local k2,k3,k4,h1=U(d9-bE*fS,ea-bi*fS,eb-bF*fS)
if h1>1e-6 then
local fT=min(P.BALL_FRICTION*bp,h1*2/7)
local h2,h3,h4=-k2*fT,-k3*fT,-k4*fT
b.vx,b.vy,b.vz=b.vx+h2,b.vy+h3,b.vz+h4
local k5,k6,k7=cross(-bE*r,-bi*r,-bF*r,h2,h3,h4)
local k=1/(0.4*r*r)
b.wx,b.wy,b.wz=b.wx+k5*k,b.wy+k6*k,b.wz+k7*k
end
end
end
return b
end
function P.car_ball(c,b,tick)
if c.demolished then return nil end
local fU,by,fV,h5,h6,h7=P.box(c)
local h8,h9,ia=aa(c)
local function bq(k8,k9,la)
local dx,dy,dz=k8-fU,k9-by,la-fV
local lf=X(G(dx,dy,dz,c.f.x,c.f.y,c.f.z),-h5,h5)
local lr=X(G(dx,dy,dz,h8,h9,ia),-h6,h6)
local lu=X(G(dx,dy,dz,c.u.x,c.u.y,c.u.z),-h7,h7)
return fU+c.f.x*lf+h8*lr+c.u.x*lu,by+c.f.y*lf+h9*lr+c.u.y*lu,
fV+c.f.z*lf+ia*lr+c.u.z*lu
end
local ox,dU,oz,bN=b.x,b.y,b.z,P.BALL_RADIUS
local dV,py,dW=bq(ox,dU,oz)
if P.BALL_FLAT then
bN=P.PUCK_HALF
local bG=P.BALL_RADIUS-bN
for _=1,2 do
local bO,bP=dV-b.x,dW-b.z
local l=J(bO*bO+bP*bP)
if l>bG then bO,bP=bO/l*bG,bP/l*bG end
ox,dU,oz=b.x+bO,b.y,b.z+bP
dV,py,dW=bq(ox,dU,oz)
end
end
local aW,aX,aY,b9=U(ox-dV,dU-py,oz-dW)
if b9>=bN then return nil end
if b9<1e-6 then
aW,aX,aY=c.u.x,c.u.y,c.u.z
end
local br=bN-b9
if P.BALL_FLAT then
local ib,ic,ie=b.ux or 0,b.uy or 1,b.uz or 0
local k=G(aW,aX,aY,ib,ic,ie)
local fW,fX,fY=U(aW-ib*k,aX-ic*k,aY-ie*k)
if fW==0 and fX==0 and fY==0 then fW,fX,fY=aW,aX,aY end
b.x,b.y,b.z=b.x+fW*br,b.y+fX*br,b.z+fY*br
else
b.x,b.y,b.z=b.x+aW*br,b.y+aX*br,b.z+aY*br
end
local cr,cs,ct=b.vx-c.vx,b.vy-c.vy,b.vz-c.vz
local bQ,bR,bS=dV-fU,py-by,dW-fV
local dg=P.inv_inertia(c)
local lb,lc,ld=cross(c.wx,c.wy,c.wz,bQ,bR,bS)
local r=bN
local ig,ih,ii=cross(b.wx,b.wy,b.wz,-aW*r,-aX*r,-aY*r)
local ec=(b.vx+ig)-(c.vx+lb)
local ed=(b.vy+ih)-(c.vy+lc)
local ee=(b.vz+ii)-(c.vz+ld)
local vn=G(ec,ed,ee,aW,aX,aY)
local bs=0
if vn<0 then
local le,lg,lh=cross(bQ,bR,bS,aW,aX,aY)
local li,lj,lk=dg(le,lg,lh)
local lm,ln,lp=cross(li,lj,lk,bQ,bR,bS)
local dX=1/P.BALL_MASS+1/P.CAR_MASS+G(lm,ln,lp,aW,aX,aY)
local j=-(1+P.CARBALL_RESTITUTION)*vn/dX
b.vx,b.vy,b.vz=b.vx+aW*j/P.BALL_MASS,b.vy+aX*j/P.BALL_MASS,
b.vz+aY*j/P.BALL_MASS
P.apply_impulse(c,-aW*j,-aX*j,-aY*j,bQ,bR,bS,dg)
bs=-vn
local ij,ik,il=ec-aW*vn,ed-aX*vn,ee-aY*vn
local im,io,ip,iq=U(ij,ik,il)
if iq>1e-6 then
local fZ=min(P.CARBALL_FRICTION*j,iq/(1/P.BALL_MASS+1/P.CAR_MASS)*2/7)
local jx,jy,jz=-im*fZ,-io*fZ,-ip*fZ
b.vx,b.vy,b.vz=b.vx+jx/P.BALL_MASS,b.vy+jy/P.BALL_MASS,b.vz+jz/P.BALL_MASS
local lq,lt,lv=cross(-aW*r,-aX*r,-aY*r,jx,jy,jz)
local k=1/(0.4*P.BALL_MASS*r*r)
b.wx,b.wy,b.wz=b.wx+lq*k,b.wy+lt*k,b.wz+lv*k
P.apply_impulse(c,-jx,-jy,-jz,bQ,bR,bS,dg)
end
end
tick=tick or c.ticks or 0
if tick<(c.lastExtra or-10)-1 then c.lastExtra=-10 end
if tick>(c.lastExtra or-10)+1 then
c.lastExtra=tick
local ay=min(J(cr*cr+cs*cs+ct*ct),P.EXTRA_MAX_DELTA)
if ay>0 then
local up=P.EXTRA_UP
if P.EXTRA_UP_GROUND~=nil and c.onGround and c.u.y>0.1 then up=P.EXTRA_UP_GROUND end
local cu,cv,cw=U(b.x-c.x,(b.y-c.y)*up,b.z-c.z)
local bH=G(cu,cv,cw,c.f.x,c.f.y,c.f.z)*(1-P.EXTRA_FORWARD)
cu,cv,cw=U(cu-c.f.x*bH,cv-c.f.y*bH,cw-c.f.z*bH)
local add=ay*ai(P.EXTRA_CURVE,ay)
b.vx,b.vy,b.vz=b.vx+cu*add,b.vy+cv*add,b.vz+cw*add
bs=ah(bs,ay)
end
end
if P.BALL_FLAT then
local f_,f0,f1=b.ux or 0,b.uy or 1,b.uz or 0
local L=P.PUCK_LIFT
if bs>0 and(py<b.y-P.PUCK_HALF*L.low or c.f.y>L.nose)then
local add=min(bs,P.EXTRA_MAX_DELTA)*L.edge
b.vx,b.vy,b.vz=b.vx+f_*add,b.vy+f0*add,b.vz+f1*add
end
local off=G(b.vx,b.vy,b.vz,f_,f0,f1)
local ir=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if off>0 and off<ah(L.min,ir*L.share)then
b.vx,b.vy,b.vz=b.vx-f_*off,b.vy-f0*off,b.vz-f1*off
end
b.wx,b.wz=0,0
end
local iu=J(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if iu>P.BALL_MAX_SPEED then
local k=P.BALL_MAX_SPEED/iu
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
return bs
end
function P.push_out(c,x,y,z)
if c==nil or c.f==nil or c.u==nil or c.demolished then return nil end
local f2,by,f3,dh,hy,di=P.box(c)
local f4,f5,f6=aa(c)
local dx,dy,dz=x-f2,y-by,z-f3
local ef,er,eu=G(dx,dy,dz,c.f.x,c.f.y,c.f.z),G(dx,dy,dz,f4,f5,f6),
G(dx,dy,dz,c.u.x,c.u.y,c.u.z)
local r=P.BALL_RADIUS+0.5
if N(ef)<=dh and N(er)<=hy and N(eu)<=di then
local iv,iw,ix=dh-N(ef),hy-N(er),di-N(eu)
if ix<=iv and ix<=iw then
eu=(eu>=0 and 1 or-1)*(di+r)
elseif iv<=iw then
ef=(ef>=0 and 1 or-1)*(dh+r)
else
er=(er>=0 and 1 or-1)*(hy+r)
end
return f2+c.f.x*ef+f4*er+c.u.x*eu,by+c.f.y*ef+f5*er+c.u.y*eu,
f3+c.f.z*ef+f6*er+c.u.z*eu
end
local f7,f8,f9=X(ef,-dh,dh),X(er,-hy,hy),X(eu,-di,di)
local iy=f2+c.f.x*f7+f4*f8+c.u.x*f9
local py=by+c.f.y*f7+f5*f8+c.u.y*f9
local iz=f3+c.f.z*f7+f6*f8+c.u.z*f9
local lw,lx,ly,ga=U(x-iy,y-py,z-iz)
if ga>=P.BALL_RADIUS then return nil end
return iy+lw*r,py+lx*r,iz+ly*r
end
function P.boxes_overlap(a,b)
local lz,lA,lB,iA,iB,iC=P.box(a)
local lC,by,lD,iD,iE,iF=P.box(b)
local gb,gc,gd=lC-lz,by-lA,lD-lB
if gb*gb+gc*gc+gd*gd>300*300 then return nil end
local iG,iH,iI=aa(a)
local iJ,iK,iL=aa(b)
local A={{a.f.x,a.f.y,a.f.z,iA},{iG,iH,iI,iB},{a.u.x,a.u.y,a.u.z,iC}}
local B={{b.f.x,b.f.y,b.f.z,iD},{iJ,iK,iL,iE},{b.u.x,b.u.y,b.u.z,iF}}
local aG={}
for i=1,3 do aG[#aG+1]=A[i]end
for i=1,3 do aG[#aG+1]=B[i]end
for i=1,3 do
for j=1,3 do
local x,y,z=cross(A[i][1],A[i][2],A[i][3],B[j][1],B[j][2],B[j][3])
local lE,lF,lG,l=U(x,y,z)
if l>1e-4 then aG[#aG+1]={lE,lF,lG}end
end
end
local best,eg,eh,ei=nil,0,0,0
for _,dj in ipairs(aG)do
local dY,dZ,d0=dj[1],dj[2],dj[3]
local ra,rb=0,0
for i=1,3 do
ra=ra+A[i][4]*N(G(A[i][1],A[i][2],A[i][3],dY,dZ,d0))
rb=rb+B[i][4]*N(G(B[i][1],B[i][2],B[i][3],dY,dZ,d0))
end
local dl=G(gb,gc,gd,dY,dZ,d0)
local over=ra+rb-N(dl)
if over<=0 then return nil end
if best==nil or over<best then
best=over
local s=(dl<0)and-1 or 1
eg,eh,ei=dY*s,dZ*s,d0*s
end
end
return best,eg,eh,ei
end
function P.car_car(me,other,a5,ca,cx)
if me.demolished or other.demolished then return nil end
local depth,ge,gf,gg=P.boxes_overlap(other,me)
if depth==nil then return nil end
me.x,me.y,me.z=me.x+ge*depth*0.5,me.y+gf*depth*0.5,me.z+gg*depth*0.5
local ej=G(other.vx-me.vx,other.vy-me.vy,other.vz-me.vz,ge,gf,gg)
if ej>0 then
local j=ej*(1+0.1)*0.5
me.vx,me.vy,me.vz=me.vx+ge*j,me.vy+gf*j,me.vz+gg*j
end
local dx,dy,dz=me.x-other.x,me.y-other.y,me.z-other.z
if G(other.vx,other.vy,other.vz,dx,dy,dz)<=0 then return"touch"end
local ek,el,eo,vl=U(other.vx,other.vy,other.vz)
local iM,iN,iO=U(dx,dy,dz)
local aZ=G(other.vx,other.vy,other.vz,iM,iN,iO)
local away=G(me.vx,me.vy,me.vz,ek,el,eo)
if aZ<=away then return"touch"end
local lH,lI,lJ=P.box(me)
local d1=G(lH-other.x,lI-other.y,lJ-other.z,other.f.x,other.f.y,other.f.z)
-P.CAR_SIZE.len/2
if d1<P.BUMP_FRONT-P.CAR_SIZE.len/2 then return"touch"end
if(me.bumpCool or 0)>0 then return"touch"end
me.bumpCool=P.BUMP_COOLDOWN
if a5 and(not ca or cx=="all")and cx~="off"then
me.demolished=true
return"demo"
end
local bT=me.onGround
local base=ai(bT and P.BUMP_GROUND or P.BUMP_AIR,aZ)
local ep,eq,es=0,1,0
if me.onGround then ep,eq,es=me.u.x,me.u.y,me.u.z end
local up=ai(P.BUMP_UP,aZ)
me.vx=me.vx+ek*base+ep*up
me.vy=me.vy+el*base+eq*up
me.vz=me.vz+eo*base+es*up
return"bump"
end
function P.pads(A)
local list={}
local K=P.KINDS[A.kind or"soccer"]
local big,cy,kx,kz=P.PADS_BIG,P.PADS_SMALL,A.scale,A.scale
if K~=nil and K.pads~=nil then
big,cy=K.pads.big,K.pads.small
elseif K~=nil and K.padScale~=nil then
kx,kz=K.padScale[1],K.padScale[2]
end
for i,p in ipairs(big)do
list[#list+1]={x=p[1]*kx,z=p[2]*kz,big=true,index=#list+1}
end
for i,p in ipairs(cy)do
list[#list+1]={x=p[1]*kx,z=p[2]*kz,big=false,index=#list+1}
end
return list
end
function P.on_pad(c,pad)
local spec=pad.big and P.PAD_BIG or P.PAD_SMALL
local dx,dz=c.x-pad.x,c.z-pad.z
return dx*dx+dz*dz<=spec.radius*spec.radius and c.y<=spec.height+P.REST
end
function P.kickoff_spots(A,side,count,bt)
local order={1,2,3,4,5,6,7,8}
if count<5 and bt~=nil then
local s=(floor(bt)%4)
if count==1 then
order=({{1},{2},{5},{3}})[s+1]
elseif count==2 then
order=({{1,2},{1,5},{2,3},{3,4}})[s+1]
elseif count==3 then
order=({{1,2,5},{1,2,3},{1,2,4},{1,3,4}})[s+1]
else
order=({{1,2,3,4},{1,2,5,3},{1,2,5,4},{1,2,3,4}})[s+1]
end
end
local out={}
local K=P.KINDS[A.kind or"soccer"]
local spots,scale=P.KICKOFF,A.scale
if K~=nil then spots,scale=K.kickoff,1 end
for i=1,min(count,#spots)do
local k=spots[order[i]or i]
local x,z,yaw=k[1]*scale,k[2]*scale,k[3]
if side>0 then x,z,yaw=-x,-z,yaw+180 end
out[i]={x=x,z=z,yaw=yaw}
end
return out
end
function P.respawn_spot(A,side,n)
local K=P.KINDS[A.kind or"soccer"]
local list,scale=P.RESPAWN,A.scale
if K~=nil then list,scale=K.respawn,1 end
local k=list[((n or 0)%#list)+1]
local x,z,yaw=k[1]*scale,k[2]*scale,k[3]
if side>0 then x,z,yaw=-x,-z,yaw+180 end
return{x=x,z=z,yaw=yaw}
end
