OF=OF or{}
OF.gravaxes=OF.gravaxes or{}
local M=OF.gravaxes
local N,aN,floor=math.sqrt,math.abs,math.floor
local P,U,R,aT=math.sin,math.cos,math.atan,math.asin
local PI=math.pi
M.DOWN,M.UP,M.NORTH,M.EAST,M.SOUTH,M.WEST=0,1,2,3,4,5
M.COUNT=6
M.NAMES={[0]="Down","Up","North","East","South","West"}M.KEYS={[0]="down","up","north","east","south","west"}M.GRAVITY={[0]={0,-1,0},{0,1,0},{0,0,-1},{1,0,0},{0,0,1},{-1,0,0},}M.AXES={[0]={{1,0,0},{0,1,0},{0,0,1}},{{1,0,0},{0,-1,0},{0,0,-1}},{{1,0,0},{0,0,1},{0,-1,0}},{{0,1,0},{-1,0,0},{0,0,1}},{{1,0,0},{0,0,-1},{0,1,0}},{{0,-1,0},{1,0,0},{0,0,1}},}
function M.valid(dir)return type(dir)=="number"and dir>=0 and dir<M.COUNT and dir==floor(dir)end
function M.key_to_dir(key)if type(key)~="string"then return nil end
key=key:lower()for i=0,M.COUNT-1 do
if M.KEYS[i]==key then return i end
end
if key=="normal"then return M.DOWN end
if key=="n"then return M.NORTH end
if key=="e"then return M.EAST end
if key=="s"then return M.SOUTH end
if key=="w"then return M.WEST end
return nil
end
function M.dot(bQ,bR,bS,bT,by,bU)return bQ*bT+bR*by+bS*bU end
function M.cross(bi,bj,bk,bl,by,bn)return bj*bn-bk*by,bk*bl-bi*bn,bi*by-bj*bl
end
function M.len(x,y,z)return N(x*x+y*y+z*z)end
function M.norm(x,y,z)
local l=N(x*x+y*y+z*z)if l<1e-9 then return 0,0,0,0 end
return x/l,y/l,z/l,l
end
function M.to_local(dir,x,y,z)
local a=M.AXES[dir]
local ex,ey,ez=a[1],a[2],a[3]return ex[1]*x+ex[2]*y+ex[3]*z,ey[1]*x+ey[2]*y+ey[3]*z,ez[1]*x+ez[2]*y+ez[3]*z
end
function M.to_world(dir,x,y,z)
local a=M.AXES[dir]
local aU,aV,aW=a[1],a[2],a[3]return aU[1]*x+aV[1]*y+aW[1]*z,aU[2]*x+aV[2]*y+aW[2]*z,aU[3]*x+aV[3]*y+aW[3]*z
end
function M.reframe(aw,aE,x,y,z)
local wx,wy,wz=M.to_world(aw,x,y,z)return M.to_local(aE,wx,wy,wz)end
local O=32768/PI
function M.s16(v)if v~=v or v==math.huge or v==-math.huge then return 0 end
v=floor((v+0.5)%65536)&0xFFFF
if v>=0x8000 then v=v-0x10000 end
return v
end
function M.rad_to_s16(r)return M.s16(r*O)end
function M.s16_to_rad(a)return a/O end
function M.yaw_of(x,z)if x*x+z*z<1e-12 then return nil end
return M.rad_to_s16(R(x,z))end
function M.yaw_dir(yaw)
local r=M.s16_to_rad(yaw)return P(r),U(r)end
function M.reframe_yaw(ax,aF,yaw)
local bV,bW=M.yaw_dir(yaw)
local lx,_,lz=M.reframe(ax,aF,bV,0,bW)return M.yaw_of(lx,lz)or yaw
end
function M.angle_diff(a,b)return M.s16(b-a)end
function M.euler_to_basis(aG,yaw,aX)
local px,py,pz=M.s16_to_rad(aG),M.s16_to_rad(yaw),M.s16_to_rad(aX)
local ay,aH=P(px),U(px)
local sy,cy=P(py),U(py)
local sz,cz=P(pz),U(pz)return
cy*cz+ay*sy*sz,aH*sz,-sy*cz+ay*cy*sz,-cy*sz+ay*sy*cz,aH*cz,sy*sz+ay*cy*cz,aH*sy,-ay,aH*cy
end
function M.basis_to_euler(xx,xy,xz,c1,yy,c2,zx,zy,zz)
local sx=-zy
if sx>1 then sx=1 elseif sx<-1 then sx=-1 end
local ak=aT(sx)
local bX=U(ak)
local yaw,ai
if bX>1e-4 then
yaw=R(zx,zz)ai=R(xy,yy)else
yaw=0
ai=R(xz*sx,xx)end
return M.rad_to_s16(ak),M.rad_to_s16(yaw),M.rad_to_s16(ai)end
function M.quat_from_axes(bY,bZ,b_,b0,by,b1,b2,b3,b4)
local X,al,am=bY,b0,b2
local ao,aa,ap=bZ,by,b3
local aq,av,ab=b_,b1,b4
local tr=X+aa+ab
local w,x,y,z
if tr>0 then
local s=N(tr+1.0)*2
w=0.25*s
x=(av-ap)/s
y=(am-aq)/s
z=(ao-al)/s
elseif X>aa and X>ab then
local s=N(1.0+X-aa-ab)*2
w=(av-ap)/s
x=0.25*s
y=(al+ao)/s
z=(am+aq)/s
elseif aa>ab then
local s=N(1.0+aa-X-ab)*2
w=(am-aq)/s
x=(al+ao)/s
y=0.25*s
z=(ap+av)/s
else
local s=N(1.0+ab-X-aa)*2
w=(ao-al)/s
x=(am+aq)/s
y=(ap+av)/s
z=0.25*s
end
return M.quat_norm(w,x,y,z)end
function M.quat_of_dir(dir)
local a=M.AXES[dir]return M.quat_from_axes(a[1][1],a[1][2],a[1][3],a[2][1],a[2][2],a[2][3],a[3][1],a[3][2],a[3][3])end
function M.quat_norm(w,x,y,z)
local l=N(w*w+x*x+y*y+z*z)if l<1e-12 then return 1,0,0,0 end
return w/l,x/l,y/l,z/l
end
function M.quat_rotate(w,x,y,z,aY,aZ,a_)
local tx=2*(y*a_-z*aZ)
local ty=2*(z*aY-x*a_)
local tz=2*(x*aZ-y*aY)return aY+w*tx+(y*tz-z*ty),aZ+w*ty+(z*tx-x*tz),a_+w*tz+(x*ty-y*tx)end
function M.quat_axes(w,x,y,z)
local b5,b6,b7=M.quat_rotate(w,x,y,z,1,0,0)
local b8,by,b9=M.quat_rotate(w,x,y,z,0,1,0)
local ca,cb,cc=M.quat_rotate(w,x,y,z,0,0,1)return b5,b6,b7,b8,by,b9,ca,cb,cc
end
function M.quat_angle(cd,ce,cf,cg,ch,ci,by,cj)
local d=aN(cd*ch+ce*ci+cf*by+cg*cj)if d>1 then d=1 end
return 2*math.acos(d)end
function M.quat_slerp(aI,aJ,aK,aL,bw,bx,by,bz,t)
local d=aI*bw+aJ*bx+aK*by+aL*bz
if d<0 then
bw,bx,by,bz,d=-bw,-bx,-by,-bz,-d
end
if d>0.9995 then
return M.quat_norm(aI+(bw-aI)*t,aJ+(bx-aJ)*t,aK+(by-aK)*t,aL+(bz-aL)*t)end
local th=math.acos(d)
local s=P(th)
local wa=P((1-t)*th)/s
local wb=P(t*th)/s
return aI*wa+bw*wb,aJ*wa+bx*wb,aK*wa+by*wb,aL*wa+bz*wb
end
function M.quat_step(bo,bp,bq,br,a0,a1,by,a2,ad)
local az=M.quat_angle(bo,bp,bq,br,a0,a1,by,a2)if az<=ad or az<1e-4 then
return a0,a1,by,a2,true
end
local w,x,y,z=M.quat_slerp(bo,bp,bq,br,a0,a1,by,a2,ad/az)return w,x,y,z,false
end
function M.world_euler(a3,a4,a5,aM,yaw,a6)
local ck,cl,cm,yx,cn,yz,co,cp,cq=M.euler_to_basis(aM,yaw,a6)
local function map(a,b,c)return a3[1]*a+a4[1]*b+a5[1]*c,a3[2]*a+a4[2]*b+a5[2]*c,a3[3]*a+a4[3]*b+a5[3]*c
end
local Xx,Xy,Xz=map(ck,cl,cm)
local Yx,Yy,Yz=map(yx,cn,yz)
local Zx,Zy,Zz=map(co,cp,cq)return M.basis_to_euler(Xx,Xy,Xz,Yx,Yy,Yz,Zx,Zy,Zz)end
local function T(bs,bt,bu,bA,bB,bC)
local d=bs*bA+bt*bB+bu*bC
return bs-d*bA,bt-d*bB,bu-d*bC
end
M.proj=T
function M.stick_dir(aA,aB,r,u,f,aj,n,G)G=G or 1
if aA*aA+aB*aB<1e-6 then return nil,G end
local nx,ny,nz=n[1],n[2],n[3]
local ae,ag,ah=T(f[1],f[2],f[3],aj[1],aj[2],aj[3])ae,ag,ah=M.norm(ae,ag,ah)if ae==0 and ag==0 and ah==0 then
ae,ag,ah=u[1],u[2],u[3]end
local bD,bE,bF=T(ae,ag,ah,nx,ny,nz)
local la=M.len(bD,bE,bF)if la>1 then la=1 end
local cr,by,cs=T(u[1],u[2],u[3],nx,ny,nz)
local w=1-la
local Fx,Fy,Fz=M.norm(bD+cr*w,bE+by*w,bF+cs*w)if Fx==0 and Fy==0 and Fz==0 then return nil,G end
local a7,a8,a9=T(r[1],r[2],r[3],nx,ny,nz)
local lr=M.len(a7,a8,a9)if lr>1 then lr=1 end
local cx,aC,aD=M.cross(Fx,Fy,Fz,nx,ny,nz)
local J=G
local bG,bH=M.dot(Fx,Fy,Fz,r[1],r[2],r[3]),M.dot(Fx,Fy,Fz,u[1],u[2],u[3])
local bI,bJ=M.dot(cx,aC,aD,r[1],r[2],r[3]),M.dot(cx,aC,aD,u[1],u[2],u[3])
local cw=bI*bH-bJ*bG
if aN(cw)>0.05 then
J=cw>0 and 1 or-1
elseif lr>0.3 then
J=M.dot(cx,aC,aD,a7,a8,a9)>=0 and 1 or-1
end
local wr=1-lr
local Rx,Ry,Rz=a7+cx*J*wr,a8+aC*J*wr,a9+aD*J*wr
local d=M.dot(Rx,Ry,Rz,Fx,Fy,Fz)Rx,Ry,Rz=M.norm(Rx-d*Fx,Ry-d*Fy,Rz-d*Fz)if Rx==0 and Ry==0 and Rz==0 then
Rx,Ry,Rz=cx*J,aC*J,aD*J
end
local dx,dy,dz=M.norm(Rx*aA+Fx*aB,Ry*aA+Fy*aB,Rz*aA+Fz*aB)if dx==0 and dy==0 and dz==0 then return nil,J end
return{dx,dy,dz},J
end
function M.lookat_basis(ct,fy,cu,cv,cA,cB)
local ba,by,bb=M.norm(ct-cv,fy-cA,cu-cB)
local rx,ry,rz=M.cross(0,1,0,ba,by,bb)rx,ry,rz=M.norm(rx,ry,rz)if rx==0 and ry==0 and rz==0 then return nil end
local ux,uy,uz=M.cross(ba,by,bb,rx,ry,rz)return rx,ry,rz,ux,uy,uz,-ba,-by,-bb
end
function M.roll_for_up(cC,cD,cE,cF,cG,cH,aO,aP,aQ)
local bK,cI,cJ,cK,cL,cM=M.lookat_basis(cC,cD,cE,cF,cG,cH)if bK==nil then return 0 end
local a=M.dot(aO,aP,aQ,bK,cI,cJ)
local b=M.dot(aO,aP,aQ,cK,cL,cM)if a*a+b*b<1e-12 then return 0 end
return M.rad_to_s16(R(a,b))end
function M.lookat_up(fx,cN,fz,bL,cO,bM,bd)
local bN,by,bO=M.norm(fx-bL,cN-cO,fz-bM)
local dx,dz=bL-fx,bM-fz
local h=dx*dx+dz*dz
if h==0 then return nil end
h=-1/N(h)dx,dz=dx*h,dz*h
local r=M.s16_to_rad(bd)
local hx,hy,hz=P(r)*dz,U(r),-P(r)*dx
local bf,bg,bh=M.norm(M.cross(hx,hy,hz,bN,by,bO))if bf==0 and bg==0 and bh==0 then return nil end
local cP,cQ,cR=M.cross(bN,by,bO,bf,bg,bh)return cP,cQ,cR,bf,bg,bh
end
function M.lookat_roll_for_up(cS,cT,cU,cV,cW,cX,aR,bP,aS)
local vx,vy,vz=M.norm(cV-cS,cW-cT,cX-cU)
local run=N(vx*vx+vz*vz)if run<1e-6 then return nil end
local cY,cZ=-vz/run,vx/run
local c_,py,c0=M.norm(-vy*vx,1-vy*vy,-vy*vz)
local a=aR*c_+bP*py+aS*c0
local b=aR*cY+aS*cZ
if a*a+b*b<1e-12 then return 0 end
return M.rad_to_s16(R(b*run,a))end
function M.ready()return type(M.stick_dir)=="function"end
