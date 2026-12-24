OF=OF or{}
OF.gravcollide=OF.gravcollide or{}
local C=OF.gravcollide
local M=OF.gravaxes
local aV,min,bS,bX=math.abs,math.min,math.max,math.sqrt
C.REACH=4000.0
C.VOID_DEPTH=3000.0
C.NO_CEIL=20000.0
C.NO_WATER=-32000
local ap=78.0
local aC=78.0
local al=0.01
local ah=5.0
local J=200.0
local ao=3.0
local U=8
local ai=1.0/math.cos(math.pi/U)+0.02
local aq={}for k=0,U-1 do
local a=k*2*math.pi/U
aq[k+1]={math.cos(a),math.sin(a)}end
C.W=nil
C.queries=0
function C.open(m,dir)if not C.findHooked then C.register_find_hooks()end
local a=M.AXES[dir]
local g=M.GRAVITY[dir]C.W={m=m,dir=dir,ex=a[1],ey=a[2],ez=a[3],gx=g[1],gy=g[2],gz=g[3],touched={},list={},data={},void=false,vanish=(m.flags&MARIO_VANISH_CAP)~=0,real=nil,}
local p=C.pseudo()if p~=nil then
local n=p.normal
C.W.pseudoSaved={n.x,n.y,n.z,p.type,p.force,p.room}end
return C.W
end
function C.close()
local W=C.W
if W==nil then return end
if W.verts~=nil then C.restore_verts(W)end
for i=#W.list,1,-1 do
local t=W.touched[W.list[i]]
local n=t.s.normal
n.x,n.y,n.z=t.nx,t.ny,t.nz
end
local p=C.pseudo()
local sv=W.pseudoSaved
if p~=nil and sv~=nil then
local n=p.normal
n.x,n.y,n.z=sv[1],sv[2],sv[3]p.type,p.force,p.room=sv[4],sv[5],sv[6]end
C.W=nil
end
function C.active_for(m)
local W=C.W
return W~=nil and W.m==m
end
local av=nil
function C.pseudo()if av==nil then av=get_water_surface_pseudo_floor()end
return av
end
local function aa(s)
local p=C.pseudo()return p~=nil and s~=nil and s._pointer==p._pointer
end
C.is_pseudo=aa
local function O(W,s)
local t=W and W.touched[s._pointer]if t then return t.nx,t.ny,t.nz end
local n=s.normal
return n.x,n.y,n.z
end
C.world_normal=O
function C.open_cam(m,dir,cj)if not C.findHooked then C.register_find_hooks()end
if not C.rayHooked then C.register_ray_hook()end
local a=M.AXES[dir]
local g=M.GRAVITY[dir]C.W={m=m,dir=dir,cam=true,T=cj,camq=true,ex=a[1],ey=a[2],ez=a[3],gx=g[1],gy=g[2],gz=g[3],touched={},list={},data={},verts={},vn=0,void=false,vanish=false,real=nil,wallRays={},answers={},}return C.W
end
local function aj()
local f=camera_get_checking_surfaces
if f==nil then return false end
local v=f()return v==true or(type(v)=="number"and v~=0)end
C.cam_flag=aj
local function ab()
local W=C.W
if W~=nil then
if W.cam then W.camq=aj()end
return W
end
local aW=OF.gravcam
if aW==nil or not aW.armed or not aj()then return nil end
return aW.open_window()end
C.window=ab
local am=32767
function C.localize_verts(s)
local W=C.W
if W==nil or not W.cam or s==nil or aa(s)then return end
local key=s._pointer
if W.verts[key]~=nil then return end
local bY=W.T
local ex,ey,ez=W.ex,W.ey,W.ez
local vs={s.vertex1,s.vertex2,s.vertex3}
local old,new={},{}for i=1,3 do
local v=vs[i]
local x,y,z=v.x,v.y,v.z
old[i]={x,y,z}
local lx=ex[1]*x+ex[2]*y+ex[3]*z+bY[1]
local ly=ey[1]*x+ey[2]*y+ey[3]*z+bY[2]
local lz=ez[1]*x+ez[2]*y+ez[3]*z+bY[3]if aV(lx)>am or aV(ly)>am or aV(lz)>am then return end
new[i]={lx,ly,lz}end
for i=1,3 do
local v,n=vs[i],new[i]v.x,v.y,v.z=n[1],n[2],n[3]end
W.verts[key]={s=s,old=old}W.vn=W.vn+1
end
function C.restore_verts(W)if W.vn==0 then return end
for _,t in pairs(W.verts)do
local s,old=t.s,t.old
local v1,v2,v3=s.vertex1,s.vertex2,s.vertex3
v1.x,v1.y,v1.z=old[1][1],old[1][2],old[1][3]v2.x,v2.y,v2.z=old[2][1],old[2][2],old[2][3]v3.x,v3.y,v3.z=old[3][1],old[3][2],old[3][3]end
W.verts={}W.vn=0
end
function C.localize(s)
local W=C.W
if W==nil or s==nil or aa(s)then return end
local key=s._pointer
if W.touched[key]then return end
local n=s.normal
local nx,ny,nz=n.x,n.y,n.z
W.touched[key]={s=s,nx=nx,ny=ny,nz=nz}W.list[#W.list+1]=key
local bd,bf,bg=W.ex,W.ey,W.ez
n.x=bd[1]*nx+bd[2]*ny+bd[3]*nz
n.y=bf[1]*nx+bf[2]*ny+bf[3]*nz
n.z=bg[1]*nx+bg[2]*ny+bg[3]*nz
end
local function aw(W,s)
local bh,bi,bj=O(W,s)
local bk,bl,bn=W.ex,W.ey,W.ez
return bk[1]*bh+bk[2]*bi+bk[3]*bj,bl[1]*bh+bl[2]*bi+bl[3]*bj,bn[1]*bh+bn[2]*bi+bn[3]*bj
end
C.local_normal=aw
C.surf=nil
local function P(W,x,y,z)
local bo,bp,bq=W.ex,W.ey,W.ez
return bo[1]*x+bp[1]*y+bq[1]*z,bo[2]*x+bp[2]*y+bq[2]*z,bo[3]*x+bp[3]*y+bq[3]*z
end
local function ax(W,x,y,z)
local br,bs,bt=W.ex,W.ey,W.ez
return br[1]*x+br[2]*y+br[3]*z,bs[1]*x+bs[2]*y+bs[3]*z,bt[1]*x+bt[2]*y+bt[3]*z
end
local function aD(W,s,key)key=key or s._pointer
local d=W.data[key]if d~=nil then return d end
local bu,bw,bx=O(W,s)
local bz,bA,bB=W.ex,W.ey,W.ez
d={s=s,nx=bz[1]*bu+bz[2]*bw+bz[3]*bx,ny=bA[1]*bu+bA[2]*bw+bA[3]*bx,nz=bB[1]*bu+bB[2]*bw+bB[3]*bx,}
local skip=(s.flags&SURFACE_FLAG_INTANGIBLE)~=0
if not skip then
local t=s.type
skip=t==SURFACE_CAMERA_BOUNDARY or t==SURFACE_RAYCAST or t==SURFACE_INTANGIBLE
or(t==SURFACE_VANISH_CAP_WALLS and W.vanish)end
d.skip=skip
d.camSkip=(s.flags&(SURFACE_FLAG_NO_CAM_COLLISION or 0x0002))~=0
W.data[key]=d
return d
end
local function ad(W,d)if d.x1~=nil then return d end
local s=d.s
local v1,bZ,b_=s.vertex1,s.vertex2,s.vertex3
local bC,bD,bE=W.ex,W.ey,W.ez
local function aX(v)
local x,y,z=v.x,v.y,v.z
return bC[1]*x+bC[2]*y+bC[3]*z,bD[1]*x+bD[2]*y+bD[3]*z,bE[1]*x+bE[2]*y+bE[3]*z
end
d.x1,d.y1,d.z1=aX(v1)d.x2,d.y2,d.z2=aX(bZ)d.x3,d.y3,d.z3=aX(b_)d.lowerY=min(d.y1,d.y2,d.y3)-ah
d.upperY=bS(d.y1,d.y2,d.y3)+ah
d.oo=s.originOffset
return d
end
C.surf=aD
C.wall_numbers=ad
C.casting=false
local function a7(b0,py,b1,dx,dy,dz)C.queries=C.queries+1
local W=C.W
if W~=nil and W.vn~=nil and W.vn>0 then C.restore_verts(W)end
C.casting=true
local bF=collision_find_surface_on_ray(b0,py,b1,dx,dy,dz,ao)C.casting=false
return bF
end
local function aL(b2,py,b3,dx,dy,dz)
local aM=a7(b2,py,b3,dx,dy,dz)if aM==nil then return nil end
local s=aM.surface
if s==nil then return nil end
local h=aM.hitPos
return s,h.x,h.y,h.z
end
C.cast=aL
local function ay(b4,py,b5,dx,dy,dz)
local aY=a7(b4,py,b5,dx,dy,dz)if aY==nil then return nil end
return aY.surface
end
function C.set_floor(m,fs,b6)
local W=C.W
local p=C.pseudo()W.real=fs
local bG,bH,bI,t,force,room=0,1,0,SURFACE_DEFAULT,0,nil
if fs~=nil then
local d=aD(W,fs)bG,bH,bI=d.nx,d.ny,d.nz
t,force,room=fs.type,fs.force,fs.room
end
W.fnx,W.fny,W.fnz=bG,bH,bI
local n=p.normal
n.x,n.y,n.z=bG,bH,bI
p.type,p.force=t,force
if room~=nil then p.room=room end
m.floor=p
m.floorHeight=b6
end
local R={}
local function aE()if next(R)~=nil then return end
for _,n in ipairs({"SURFACE_NOT_SLIPPERY","SURFACE_HARD_NOT_SLIPPERY","SURFACE_SWITCH"})do
if _G[n]then R[_G[n]]=SURFACE_CLASS_NOT_SLIPPERY end
end
for _,n in ipairs({"SURFACE_SLIPPERY","SURFACE_NOISE_SLIPPERY","SURFACE_HARD_SLIPPERY","SURFACE_NO_CAM_COL_SLIPPERY"})do
if _G[n]then R[_G[n]]=SURFACE_CLASS_SLIPPERY end
end
for _,n in ipairs({"SURFACE_VERY_SLIPPERY","SURFACE_ICE","SURFACE_HARD_VERY_SLIPPERY","SURFACE_NOISE_VERY_SLIPPERY_73","SURFACE_NOISE_VERY_SLIPPERY_74","SURFACE_NOISE_VERY_SLIPPERY","SURFACE_NO_CAM_COL_VERY_SLIPPERY"})do
if _G[n]then R[_G[n]]=SURFACE_CLASS_VERY_SLIPPERY end
end
end
function C.floor_class(m)
local W=C.W
aE()
local aH=SURFACE_CLASS_DEFAULT
local area=m.area
if area~=nil and(area.terrainType&TERRAIN_MASK)==TERRAIN_SLIDE then
aH=SURFACE_CLASS_VERY_SLIPPERY
end
if W.real~=nil then
local c=R[W.real.type]if c~=nil then aH=c end
end
if m.action==ACT_CRAWLING and(W.fny or 1)>0.5 and aH==SURFACE_CLASS_DEFAULT then
aH=SURFACE_CLASS_NOT_SLIPPERY
end
return aH
end
local function aS(W,x,y,z,aN,aI)
local ox,oy,oz=P(W,x,y,z)
local dx,dy,dz=W.gx*aN,W.gy*aN,W.gz*aN
local G=C.REACH
for _=1,8 do
local s,hx,hy,hz=aL(ox,oy,oz,dx*G,dy*G,dz*G)if s==nil then return nil end
local d=aD(W,s)
local a8=d.ny
local ok
if aI then ok=a8>al else ok=a8<-al end
local skip=d.skip
if W.cam and W.camq then skip=d.camSkip end
if ok and not skip then
local _,b7=ax(W,hx,hy,hz)return b7,s
end
local bJ=(hx-ox)*dx+(hy-oy)*dy+(hz-oz)*dz
G=G-bJ-0.5
if G<=1 then return nil end
ox,oy,oz=hx+dx*0.5,hy+dy*0.5,hz+dz*0.5
end
return nil
end
function C.floor_at(x,y,z)
local W=C.W
return aS(W,x,y+ap,z,1,true)end
function C.ceil_at(x,y,z)
local W=C.W
return aS(W,x,y-aC,z,-1,false)end
function C.walls(x,y,z,aU,T)
local W=C.W
if T>J then T=J end
local py=y+aU
local found,az,aO=nil,W.cam and W.wallRays or nil,nil
if az~=nil then
aO=x..","..py..","..z
found=az[aO]end
if found==nil then
local aT=(az~=nil and J or T)*ai+1.0
local wx,wy,wz=P(W,x,py,z)
local aZ={}found={}for k=1,U do
local d=aq[k]
local bT,bU,bV=P(W,d[1]*aT,0,d[2]*aT)
local s=ay(wx,wy,wz,bT,bU,bV)if s~=nil then
local key=s._pointer
if not aZ[key]then
aZ[key]=true
found[#found+1]=aD(W,s,key)end
end
end
if az~=nil then az[aO]=found end
end
local a_,a0=x,z
local walls={}
local count=0
for i=1,#found do
local d=found[i]
local aJ,a1,a2=d.nx,d.ny,d.nz
local skip=d.skip
if W.cam and W.camq then skip=d.camSkip end
if a1<=al and a1>=-al and not skip then
ad(W,d)if py>=d.lowerY and py<=d.upperY then
local offset=aJ*x+a1*py+a2*z+d.oo
if offset>=-T and offset<=T then
local y1,y2,y3=d.y1,d.y2,d.y3
local inside
if aJ<-0.707 or aJ>0.707 then
local w1,w2,w3=-d.z1,-d.z2,-d.z3
local pz=z
local a=(y1-py)*(w2-w1)-(w1- -pz)*(y2-y1)
local b=(y2-py)*(w3-w2)-(w2- -pz)*(y3-y2)
local c=(y3-py)*(w1-w3)-(w3- -pz)*(y1-y3)if aJ>0 then
inside=a<=0 and b<=0 and c<=0
else
inside=a>=0 and b>=0 and c>=0
end
else
local bK,bL,bM=d.x1,d.x2,d.x3
local px=x
local a=(y1-py)*(bL-bK)-(bK-px)*(y2-y1)
local b=(y2-py)*(bM-bL)-(bL-px)*(y3-y2)
local c=(y3-py)*(bK-bM)-(bM-px)*(y1-y3)if a2>0 then
inside=a<=0 and b<=0 and c<=0
else
inside=a>=0 and b>=0 and c>=0
end
end
if inside then
a_=a_+aJ*(T-offset)a0=a0+a2*(T-offset)count=count+1
if#walls<4 then walls[#walls+1]=d.s end
end
end
end
end
end
return a_,a0,walls,count
end
function C.geometry(m)
local W=C.W
local aK=m.pos
local x,y,z=aK.x,aK.y,aK.z
local walls
x,z=C.walls(x,y,z,60.0,50.0)x,z=C.walls(x,y,z,30.0,24.0)aK.x,aK.z=x,z
local fh,a3=C.floor_at(x,y,z)if a3==nil then
fh=y-C.VOID_DEPTH
W.void=true
else
W.void=false
end
C.set_floor(m,a3,fh)
local ch,cs=C.ceil_at(x,fh+80.0,z)if cs==nil then ch=y+C.NO_CEIL else C.localize(cs)end
m.ceil=cs
m.ceilHeight=ch
m.waterLevel=C.NO_WATER
if m.action==ACT_DEBUG_FREE_MOVE then return end
m.floorAngle=M.yaw_of(W.fnx,W.fnz)or 0
m.terrainSoundAddend=mario_get_terrain_sound_addend(m)
local ak=mario_floor_is_slippery(m)if ak==true or(type(ak)=="number"and ak~=0)then
m.input=m.input|INPUT_ABOVE_SLIDE
end
if(a3~=nil and(a3.flags&SURFACE_FLAG_DYNAMIC)~=0)or(cs~=nil and(cs.flags&SURFACE_FLAG_DYNAMIC)~=0)then
local a9=ch-fh
if a9>=0 and a9<=150 then
m.input=m.input|INPUT_SQUISHED
end
end
if y>fh+100.0 then
m.input=m.input|INPUT_OFF_FLOOR
end
end
local function X(x,y,z,floor,height)
local W=ab()if W==nil then return end
local ba=W.cam and W.T or nil
local aF,aP=nil,nil
if ba~=nil then
aF,aP=W.answers,(W.camq and"F"or"f")..x..","..y..","..z
local a=aF[aP]if a~=nil then
if a[2]==nil then return end
C.localize(a[2])return a[1],a[2]end
x,y,z=x-ba[1],y-ba[2],z-ba[3]end
local h,s=C.floor_at(x,y,z)if aF~=nil then aF[aP]={s~=nil and h+ba[2]or nil,s}end
if s==nil and ba~=nil then return end
if s==nil then
h,s=y-C.VOID_DEPTH,C.pseudo()else
C.localize(s)end
if ba~=nil then h=h+ba[2]end
return h,s
end
local function ae(x,y,z,b8,height)
local W=ab()if W==nil then return end
local bb=W.cam and W.T or nil
local aG,aQ=nil,nil
if bb~=nil then
aG,aQ=W.answers,(W.camq and"C"or"c")..x..","..y..","..z
local a=aG[aQ]if a~=nil then
if a[2]==nil then return end
C.localize(a[2])return a[1],a[2]end
x,y,z=x-bb[1],y-bb[2],z-bb[3]end
local h,s=C.ceil_at(x,y,z)if aG~=nil then aG[aQ]={s~=nil and h+bb[2]or nil,s}end
if s==nil and bb~=nil then return end
if s==nil then
h,s=y+C.NO_CEIL,C.pseudo()else
C.localize(s)end
if bb~=nil then h=h+bb[2]end
return h,s
end
local function ag(bN,py,bO,N)
local W=ab()if W==nil then return end
local a4=W.cam and W.T or nil
if a4~=nil then bN,py,bO=bN-a4[1],py-a4[2],bO-a4[3]end
local bP,bQ,walls,count=C.walls(bN,py,bO,N.offsetY,N.radius)if a4~=nil then bP,py,bQ=bP+a4[1],py+a4[2],bQ+a4[3]end
N.x,N.y,N.z=bP,py,bQ
N.numWalls=#walls
for i=1,#walls do
C.localize(walls[i])if a4~=nil then C.localize_verts(walls[i])end
N.walls[i]=walls[i]end
return count
end
local function aA(x,z,level)if ab()==nil then return end
return C.NO_WATER
end
local function aB(aR,dir,a5,bW)
local W=C.W
if W==nil or not W.cam or C.casting then return end
local bR=W.T
local b9,ca,cb=P(W,aR.x-bR[1],aR.y-bR[2],aR.z-bR[3])
local dx,dy,dz=P(W,dir.x,dir.y,dir.z)
local s,cc,cd,ce=aL(b9,ca,cb,dx,dy,dz)if s==nil then return end
C.localize(s)
local cf,cg,ci=ax(W,cc,cd,ce)return s,{x=cf+bR[1],y=cg+bR[2],z=ci+bR[3]}end
C.on_ray=aB
C.hooks={floor=X,ceil=ae,wall=ag,ray=aB}hook_event(HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,a6)if not C.active_for(m)then return end
return C.floor_class(m)end)C.findHooked=false
function C.register_find_hooks()if C.findHooked then return false end
C.findHooked=true
hook_event(HOOK_ON_FIND_FLOOR,X)hook_event(HOOK_ON_FIND_CEIL,ae)hook_event(HOOK_ON_FIND_WALL_COLLISION,ag)return true
end
C.rayHooked=false
function C.register_ray_hook()if C.rayHooked then return false end
C.rayHooked=true
if HOOK_ON_FIND_SURFACE_ON_RAY==nil then return false end
hook_event(HOOK_ON_FIND_SURFACE_ON_RAY,aB)return true
end
hook_event(HOOK_ON_FIND_WATER_LEVEL,aA)hook_event(HOOK_ON_FIND_POISON_GAS_LEVEL,aA)
function C.ready()return type(C.geometry)=="function"end
