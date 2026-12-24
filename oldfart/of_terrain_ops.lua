OF=OF or{}
OF.terrain=OF.terrain or{}
local U=OF.terrain
U._=U._ or{}
local T=U._
T.opsx=T.opsx or{}
local X=T.opsx
local geo=T.geo
X.RENDER_TRIS_MAX=4000
X.COL_TRIS_MAX=700
X.SUBDIV_DEPTH=5
X.RIM_THICK=42
X.DAMAGE_CELL=128
local function bl(a5)
local c={x=a5.x,y=a5.y,z=a5.z}
local r=math.max(8,a5.r or 100)
local S={c=c,r=r,kind=a5.shape or 0}if S.kind==1 or(S.kind==3 and a5.brush==1)then
local hx,hy,hz=math.max(8,a5.hx or r),math.max(8,a5.hy or r),math.max(8,a5.hz or r)if S.kind==3 then
local g=100
c.x,c.y,c.z=math.floor(c.x/g+0.5)*g,math.floor(c.y/g+0.5)*g,math.floor(c.z/g+0.5)*g
hx,hy,hz=math.ceil(r/g)*g,math.ceil(r/g)*g,math.ceil(r/g)*g
end
local ir,iu=X.cos16(a5.yaw or 0),X.sin16(a5.yaw or 0)S.box={hx,hy,hz}S.bound=math.sqrt(hx*hx+hy*hy+hz*hz)
function S.sd(p)
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
local kt,ku=dx*ir-dz*iu,dx*iu+dz*ir
local iv,iw,ix=math.abs(kt)-hx,math.abs(dy)-hy,math.abs(ku)-hz
local iy,oy,iz=math.max(iv,0),math.max(iw,0),math.max(ix,0)return math.sqrt(iy*iy+oy*oy+iz*iz)+math.min(math.max(iv,iw,ix),0)end
elseif S.kind==2 then
local h=math.max(8,a5.hy or r)S.bound=math.sqrt(r*r+h*h)
function S.sd(p)
local dx,dz=p.x-c.x,p.z-c.z
local qr=math.sqrt(dx*dx+dz*dz)-r
local iA=math.abs(p.y-c.y)-h
local iB,iC=math.max(qr,0),math.max(iA,0)return math.sqrt(iB*iB+iC*iC)+math.min(math.max(qr,iA),0)end
elseif S.kind==3 and a5.brush==2 then
local iD,iE=X.cos16(a5.yaw or 0),X.sin16(a5.yaw or 0)
local g8,g9,ha=r,math.max(8,a5.hy or r*0.35),math.max(8,a5.hz or r*0.12)S.bound=math.sqrt(g8*g8+g9*g9+ha*ha)
function S.sd(p)
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
local kv,kw=dx*iD-dz*iE,dx*iE+dz*iD
local iF,iG,iH=math.abs(kv)-g8,math.abs(dy)-g9,math.abs(kw)-ha
local iI,iJ,iK=math.max(iF,0),math.max(iG,0),math.max(iH,0)return math.sqrt(iI*iI+iJ*iJ+iK*iK)+math.min(math.max(iF,iG,iH),0)end
else
S.bound=r
S.sphere=true
function S.sd(p)
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
return math.sqrt(dx*dx+dy*dy+dz*dz)-r
end
end
return S
end
X.shape_of=bl
local function c1(p,seed)
local h=T.fnv(T.fnv(T.fnv(seed or 0,math.floor(p.x*8+0.5)),math.floor(p.y*8+0.5)),math.floor(p.z*8+0.5))return(h&0xFFFF)/65535
end
local function bD(p,seed,scale)scale=scale or 48
local iL,iM,iN=p.x/scale,p.y/scale,p.z/scale
local x0,y0,z0=math.floor(iL),math.floor(iM),math.floor(iN)
local fx,fy,fz=iL-x0,iM-y0,iN-z0
fx,fy,fz=fx*fx*(3-2*fx),fy*fy*(3-2*fy),fz*fz*(3-2*fz)
local s0=math.floor(seed or 0)
local function at(i,j,k)
local h=s0~((x0+i)*73856093)~((y0+j)*19349663)~((z0+k)*83492791)h=(h~(h>>15))*0x2C1B3C6D
h=h~(h>>12)return(h&0xFFFF)/65535
end
local function bn(a,b,t)return a+(b-a)*t end
local iO=bn(at(0,0,0),at(1,0,0),fx)
local iP=bn(at(0,1,0),at(1,1,0),fx)
local iQ=bn(at(0,0,1),at(1,0,1),fx)
local iR=bn(at(0,1,1),at(1,1,1),fx)return bn(bn(iO,iP,fy),bn(iQ,iR,fy),fz)end
X.lumpy=bD
local function aA(a,b,t)
local v={x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t,z=a.z+(b.z-a.z)*t,tu=math.floor((a.tu or 0)+((b.tu or 0)-(a.tu or 0))*t+0.5),tv=math.floor((a.tv or 0)+((b.tv or 0)-(a.tv or 0))*t+0.5),r=math.floor((a.r or 255)+((b.r or 255)-(a.r or 255))*t+0.5),g=math.floor((a.g or 255)+((b.g or 255)-(a.g or 255))*t+0.5),b=math.floor((a.b or 255)+((b.b or 255)-(a.b or 255))*t+0.5),a=math.floor((a.a or 255)+((b.a or 255)-(a.a or 255))*t+0.5),lit=a.lit}if a.lit then
local eI,any,eJ=a.nx or 0,a.ny or 1,a.nz or 0
local iS,iT,iU=b.nx or eI,b.ny or any,b.nz or eJ
local fV,fW,fX=eI+(iS-eI)*t,any+(iT-any)*t,eJ+(iU-eJ)*t
local l=math.sqrt(fV*fV+fW*fW+fX*fX)if l<1e-6 then fV,fW,fX,l=0,1,0,1 end
v.nx,v.ny,v.nz=fV/l,fW/l,fX/l
end
if a.base~=nil and b.base~=nil then
v.base={math.floor(a.base[1]+(b.base[1]-a.base[1])*t+0.5),math.floor(a.base[2]+(b.base[2]-a.base[2])*t+0.5),math.floor(a.base[3]+(b.base[3]-a.base[3])*t+0.5)}end
return v
end
X.vlerp=aA
local function aB(a)
local v={}for k,iV in pairs(a)do
if k~="slots"and k~="spring"and k~="dx"and k~="dy"and k~="dz"and k~="pkey"then v[k]=iV end
end
if a.base~=nil then v.base={a.base[1],a.base[2],a.base[3]}end
return v
end
local function bE(v)return string.format("%.0f,%.0f,%.0f",math.floor(v.x*8+0.5),math.floor(v.y*8+0.5),math.floor(v.z*8+0.5))end
local function aV(v)return string.format("%s/%.0f,%.0f/%.0f,%.0f,%.0f,%.0f/%.0f,%.0f,%.0f",bE(v),v.tu or 0,v.tv or 0,v.r or 255,v.g or 255,v.b or 255,v.a or 255,math.floor((v.nx or 0)*100+0.5),math.floor((v.ny or 0)*100+0.5),math.floor((v.nz or 0)*100+0.5))end
X.full_key=aV
local function bo(cache,a,b,t)t=t or 0.5
local cK
if a.x~=b.x then cK=b.x<a.x elseif a.y~=b.y then cK=b.y<a.y else cK=b.z<a.z end
if cK then a,b,t=b,a,1-t end
local row=cache[a]if row==nil then row={};cache[a]=row end
local m=row[b]if m==nil then
m=aA(a,b,t)row[b]=m
end
return m
end
local function aH(a,b)
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
return dx*dx+dy*dy+dz*dz
end
local function a6(c,p,q)
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
local l2=dx*dx+dy*dy+dz*dz
local t=0
if l2>0 then t=T.clamp(((c.x-p.x)*dx+(c.y-p.y)*dy+(c.z-p.z)*dz)/l2,0,1)end
local x,y,z=p.x+dx*t-c.x,p.y+dy*t-c.y,p.z+dz*t-c.z
return x*x+y*y+z*z
end
X.seg_dist2=a6
local function cL(a,b,c,u,v,w)if u+v<1e-9 then return aB(c)end
local ky=aA(a,b,v/(u+v))return aA(ky,c,w)end
local function aP(a,b,c,q)
local dX,dY,dZ=b.x-a.x,b.y-a.y,b.z-a.z
local d_,d0,d1=c.x-a.x,c.y-a.y,c.z-a.z
local gI,gJ,gK=q.x-a.x,q.y-a.y,q.z-a.z
local gL=dX*dX+dY*dY+dZ*dZ
local d2=dX*d_+dY*d0+dZ*d1
local gM=d_*d_+d0*d0+d1*d1
local gN=gI*dX+gJ*dY+gK*dZ
local gO=gI*d_+gJ*d0+gK*d1
local eK=gL*gM-d2*d2
if math.abs(eK)<1e-9 then return nil end
local v=(gM*gN-d2*gO)/eK
local w=(gL*gO-d2*gN)/eK
return 1-v-w,v,w
end
X.DENT_SIDES=6
function X.dent_patch(a,b,c,hb,eM,out)
local n=geo.normal(a,b,c)if n==nil then return false end
local u0,v0,w0=aP(a,b,c,hb)if u0==nil or u0<0 or v0<0 or w0<0 then return false end
local ex,ey,ez=b.x-a.x,b.y-a.y,b.z-a.z
local fY=math.sqrt(ex*ex+ey*ey+ez*ez)if fY<1e-6 then return false end
ex,ey,ez=ex/fY,ey/fY,ez/fY
local eN,eO,eP=n.y*ez-n.z*ey,n.z*ex-n.x*ez,n.x*ey-n.y*ex
local aK={}for i=1,X.DENT_SIDES do
local iW=(i-1)*2*math.pi/X.DENT_SIDES
local turn=(i-1)*65536/X.DENT_SIDES
local hc,sa=X.cos16(turn),X.sin16(turn)
local q={x=hb.x+(ex*hc+eN*sa)*eM,y=hb.y+(ey*hc+eO*sa)*eM,z=hb.z+(ez*hc+eP*sa)*eM}
local u,v,w=aP(a,b,c,q)if u==nil or u<0.02 or v<0.02 or w<0.02 then return false end
aK[i]={v=cL(a,b,c,u,v,w),ang=iW}end
local eQ=cL(a,b,c,u0,v0,w0)
local aD={a,b,c}
local function bp(p)
local dx,dy,dz=p.x-hb.x,p.y-hb.y,p.z-hb.z
return math.atan(dx*eN+dy*eO+dz*eP,dx*ex+dy*ey+dz*ez)%(2*math.pi)end
local function cg(iX)
local best,d3=1,math.huge
for i,r in ipairs(aK)do
local iY=math.abs(((r.ang-iX+math.pi)%(2*math.pi))-math.pi)if iY<d3 then best,d3=i,iY end
end
return best
end
local hd=(eN*n.x+eO*n.y+eP*n.z)
local kA=ey*eP-ez*eO
local kB=ez*eN-ex*eP
local kC=ex*eO-ey*eN
local iZ=(kA*n.x+kB*n.y+kC*n.z)>0
local _=hd
local function eR(p,q,r)if iZ then out[#out+1]={p,q,r}else out[#out+1]={p,r,q}end end
for i=1,#aK do eR(eQ,aK[i].v,aK[i%#aK+1].v)end
local he={}for k=1,3 do he[k]=cg(bp(aD[k]))end
local order={1,2,3}table.sort(order,function(kD,kE)return bp(aD[kD])<bp(aD[kE])end)for k=1,3 do
local hf,i_=order[k],order[k%3+1]
local i=he[hf]
local eS=he[i_]
local guard=0
while i~=eS and guard<12 do
guard=guard+1
local j=i%#aK+1
eR(aD[hf],aK[i].v,aK[j].v)i=j
end
eR(aD[hf],aK[eS].v,aD[i_])end
return true
end
local function ch(a,b,c)
local kF=aA(a,b,0.5)return aA(c,kF,2/3)end
local function G(a,b,c,d4,out,cache,want,O)if d4<=0 then out[#out+1]={a,b,c};return end
local eT,eU,eV=want(a,b),want(b,c),want(c,a)
local aE=eT and bo(cache,a,b,type(eT)=="number"and eT or nil)or nil
local aF=eU and bo(cache,b,c,type(eU)=="number"and eU or nil)or nil
local aI=eV and bo(cache,c,a,type(eV)=="number"and eV or nil)or nil
local d=d4-1
if aE==nil and aF==nil and aI==nil then
if O~=nil then
local yes,lS,i0=O(a,b,c)if yes and lS~=nil and X.dent_patch(a,b,c,lS,i0,out)then return end
if yes then
local m=ch(a,b,c)G(a,b,m,d,out,cache,want,O)G(b,c,m,d,out,cache,want,O)G(c,a,m,d,out,cache,want,O)return
end
end
out[#out+1]={a,b,c}elseif aE~=nil and aF~=nil and aI~=nil then
G(a,aE,aI,d,out,cache,want,O)G(aE,b,aF,d,out,cache,want,O)G(aI,aF,c,d,out,cache,want,O)G(aE,aF,aI,d,out,cache,want,O)elseif aE~=nil and aF~=nil then
G(aE,b,aF,d,out,cache,want,O)G(a,aE,aF,d,out,cache,want,O)G(a,aF,c,d,out,cache,want,O)elseif aF~=nil and aI~=nil then
G(aF,c,aI,d,out,cache,want,O)G(b,aF,aI,d,out,cache,want,O)G(b,aI,a,d,out,cache,want,O)elseif aI~=nil and aE~=nil then
G(aI,a,aE,d,out,cache,want,O)G(c,aI,aE,d,out,cache,want,O)G(c,aE,b,d,out,cache,want,O)elseif aE~=nil then
G(a,aE,c,d,out,cache,want,O)G(aE,b,c,d,out,cache,want,O)elseif aF~=nil then
G(a,b,aF,d,out,cache,want,O)G(a,aF,c,d,out,cache,want,O)else
G(a,b,aI,d,out,cache,want,O)G(aI,b,c,d,out,cache,want,O)end
end
X.split_tri=G
local function ah(S,d5)
local eW=(S.bound+d5)*(S.bound+d5)
local hg=d5*d5
local r2=S.bound*S.bound
return function(p,q)
local i1=aH(p,q)if i1<=hg then return false end
local i2=a6(S.c,p,q)if i2>eW then return false end
if i2<=r2 then
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
local t=((S.c.x-p.x)*dx+(S.c.y-p.y)*dy+(S.c.z-p.z)*dz)/i1
if t>0.12 and t<0.88 then
return t
end
end
return 0.5
end
end
X.want_near=ah
local function am(S,gP)
local du=gP*gP
return function(a,b,c)if aH(a,b)<=du and aH(b,c)<=du and aH(c,a)<=du then return false end
local x,y,z=geo.closest_on_tri(S.c,a,b,c)
local dx,dy,dz=x-S.c.x,y-S.c.y,z-S.c.z
local i3=dx*dx+dy*dy+dz*dz
local r=S.bound
if i3>r*r then return false end
return true,{x=x,y=y,z=z},0.75*math.sqrt(r*r-i3)end
end
X.want_tri_near=am
local function refine(S,a,b,c,gQ,fZ,out,cache,want,eA)G(a,b,c,fZ,out,cache,want or ah(S,gQ),eA or am(S,gQ))end
X.refine=refine
local function aL(S,p,seed,f_)
local d=S.sd(p)if d>=0 then return nil end
local c=S.c
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
local l=math.sqrt(dx*dx+dy*dy+dz*dz)if l<1e-3 then dx,dy,dz,l=0,-1,0,1 end
local ux,uy,uz=dx/l,dy/l,dz/l
local dv
if S.kind==0 then
dv=S.r
else
local hh,hj=l,l+S.bound*2
for _=1,14 do
local c2=(hh+hj)/2
if S.sd({x=c.x+ux*c2,y=c.y+uy*c2,z=c.z+uz*c2})<0 then hh=c2 else hj=c2 end
end
dv=(hh+hj)/2
end
local f0=1+(f_ or 0)*(bD(p,seed,math.max(24,S.r*0.35))-0.5)
local target=dv*f0
if target<l then target=l end
local f1=T.clamp((target-l)/math.max(1,S.r),0,1)
local hk=c.y+uy*target
if hk>p.y then hk=p.y end
return c.x+ux*target,hk,c.z+uz*target,f1,-ux,-uy,-uz
end
X.crater_move=aL
X.KEEP_TYPES={}for name,v in pairs(_G)do
if type(name)=="string"and type(v)=="number"and name:sub(1,8)=="SURFACE_"and(name:find("WARP",1,true)or name:find("DEATH",1,true)or name:find("TIMER",1,true)or name:find("INSTANT",1,true)or name:find("INTANGIBLE",1,true))then
X.KEEP_TYPES[v]=true
end
end
X.PROTECT_RADIUS=320
function X.protect_points(A)if A.protect~=nil then return A.protect end
local list={}if type(obj_get_first)=="function"and type(get_id_from_behavior)=="function"then
local d6={}for name,v in pairs(_G)do
if type(name)=="string"and name:sub(1,6)=="id_bhv"and name:find("Warp",1,true)then d6[v]=true end
end
local hl=COOP_OBJ_FLAG_LUA or 0x2
for c3=0,(NUM_OBJ_LISTS or 13)-1 do
local o=obj_get_first(c3)
local guard=0
while o~=nil and guard<2000 do
guard=guard+1
local ok,id=pcall(get_id_from_behavior,o.behavior)if ok and d6[id]and(tonumber(o.coopFlags)or 0)&hl==0 then
list[#list+1]={x=o.oPosX,y=o.oPosY,z=o.oPosZ}end
o=obj_get_next(o)end
end
if#list==0 and(T.frame-(A.born or T.frame))<60 then return list end
end
A.protect=list
return list
end
function X.protected(A,x,y,z,r)for _,p in ipairs(X.protect_points(A))do
local cM=r+X.PROTECT_RADIUS
if(p.x-x)^2+(p.z-z)^2<=cM*cM and math.abs(p.y-y)<=cM+400 then return true end
end
return false
end
function X.clean_tri(a,b,c,bq)
local kG,kH,kI=T.round(a.x),T.round(a.y),T.round(a.z)
local i4,by,i5=T.round(b.x),T.round(b.y),T.round(b.z)
local kJ,kK,kL=T.round(c.x),T.round(c.y),T.round(c.z)
local i6,i7,i8=i4-kG,by-kH,i5-kI
local vx,vy,vz=kJ-i4,kK-by,kL-i5
local i9,f2,ja=i7*vz-i8*vy,i8*vx-i6*vz,i6*vy-i7*vx
local l=math.sqrt(i9*i9+f2*f2+ja*ja)if l<8 then return false end
if bq and f2/l<0.08 and l<6000 then return false end
if type(bq)=="number"and bq>0.3 and f2/l<0.012 then return false end
return true
end
local function c4(v,f3,eX)if not eX then return end
local k=1-0.62*T.clamp(f3*2.2,0,1)if v.lit then
local s=math.floor(255*k+0.5)v.r,v.g,v.b=math.min(v.r or 255,s),math.min(v.g or 255,s),math.min(v.b or 255,s)else
v.r=math.floor((v.r or 255)*k+0.5)v.g=math.floor((v.g or 255)*k+0.5)v.b=math.floor((v.b or 255)*k+0.5)end
end
local function moved(cache,S,v,seed,f4,eY)
local k=aV(v)
local m=cache[k]if m~=nil then return m end
local x,y,z,d7,kM,kN,kO=aL(S,v,seed,f4)if x==nil then
m=v
else
m=aB(v)m.x,m.y,m.z=x,y,z
m.depth=d7
if m.lit then m.nx,m.ny,m.nz=kM,kN,kO end
c4(m,d7,eY)end
cache[k]=m
return m
end
local function cN(S,a,b,seed)
local hm,hn=0,1
for _=1,12 do
local t=(hm+hn)/2
local p=aA(a,b,t)
local jb=(bD(p,seed,30)-0.5)*S.r*0.18
if S.sd(p)+jb>=0 then hm=t else hn=t end
end
return(hm+hn)/2
end
local function ci(S,d8,seed,cache)
local inside={}
local d9=0
for k=1,3 do
local v=d8[k]
local jc=(bD(v,seed,30)-0.5)*S.r*0.18
inside[k]=S.sd(v)+jc<0
if inside[k]then d9=d9+1 end
end
if d9==0 then return{d8},{}end
if d9==3 then return{},{}end
local a7,cj={},{}for k=1,3 do
local a,b=d8[k],d8[k%3+1]
local ho,kP=inside[k],inside[k%3+1]if not ho then a7[#a7+1]=a end
if ho~=kP then
local out,ea=a,b
if ho then out,ea=b,a end
local jd=aV(out)..">"..aV(ea)
local p=cache[jd]if p==nil then
p=aA(out,ea,cN(S,out,ea,seed))cache[jd]=p
end
a7[#a7+1]=p
cj[#cj+1]=p
end
end
local kept={}for k=2,#a7-1 do kept[#kept+1]={a7[1],a7[k],a7[k+1]}end
local eZ={}if#cj==2 then eZ[1]={cj[1],cj[2]}end
return kept,eZ
end
local function aq(e_,p,n,eb)if e_==nil then return eb end
local o={x=p.x-n.x*0.5,y=p.y-n.y*0.5,z=p.z-n.z*0.5}
local d={x=-n.x,y=-n.y,z=-n.z}
local best=eb
for _,e0 in ipairs(e_)do
local t=geo.ray_tri(o,d,e0.a,e0.b,e0.c)if t~=nil and t>1.5 and t<best then best=t end
end
return best
end
X.solid_depth=aq
local function b3(hp,n,ec,out,e1)for _,gR in ipairs(hp)do
local p,q=gR[1],gR[2]
local tp,tq=aq(e1,p,n,ec),aq(e1,q,n,ec)if tp<2 and tq<2 then goto continue end
local p2,q2=aB(p),aB(q)p2.x,p2.y,p2.z=p.x-n.x*tp,p.y-n.y*tp,p.z-n.z*tp
q2.x,q2.y,q2.z=q.x-n.x*tq,q.y-n.y*tq,q.z-n.z*tq
p2.tv,q2.tv=(p.tv or 0)+math.floor(tp*8),(q.tv or 0)+math.floor(tq*8)for _,v in ipairs({p2,q2})do
if v.lit then
v.r,v.g,v.b=150,140,130
else
v.r,v.g,v.b=math.floor((v.r or 255)*0.45),math.floor((v.g or 255)*0.42),math.floor((v.b or 255)*0.4)end
end
out[#out+1]={q,p,p2}out[#out+1]={q,p2,q2}::continue::end
end
X.rim_quads=b3
local bF=1e-4
X.CARVE_ARC_DEPTH=4
X.CARVE_EDGE_PIECES=16
local function bi(p,q)if p.x~=q.x then return p.x<q.x end
if p.y~=q.y then return p.y<q.y end
return p.z<q.z
end
local function bj(S,p,q)
local c=S.c
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
local hq,hr,ht=p.x-c.x,p.y-c.y,p.z-c.z
local a=dx*dx+dy*dy+dz*dz
if a<1e-12 then return nil end
local b=2*(hq*dx+hr*dy+ht*dz)
local kQ=hq*hq+hr*hr+ht*ht-S.r*S.r
local e3=b*b-4*a*kQ
if e3<=0 then return nil end
local sq=math.sqrt(e3)
local f5,f6=(-b-sq)/(2*a),(-b+sq)/(2*a)if f5<0 then f5=0 end
if f6>1 then f6=1 end
if f6-f5<2*bF then return nil end
return f5,f6
end
X.edge_inside=bj
local function av(K,S,p,q)
local kp,kq=K.key(p),K.key(q)
local row=K.edges[kp]if row==nil then row={};K.edges[kp]=row end
local e=row[kq]if e~=nil then return e end
local lo,hi=bj(S,p,q)if lo==nil then
e=false
else
local ck={}if lo>bF then ck[#ck+1]=K.lerp(p,q,lo)end
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
local inside=math.sqrt(dx*dx+dy*dy+dz*dz)*(hi-lo)
local k=math.ceil(inside/K.len)if k>X.CARVE_EDGE_PIECES then k=X.CARVE_EDGE_PIECES end
for i=1,k-1 do ck[#ck+1]=K.lerp(p,q,lo+(hi-lo)*i/k)end
if hi<1-bF then ck[#ck+1]=K.lerp(p,q,hi)end
e={lo=lo,hi=hi,pts=ck}end
row[kq]=e
return e
end
local function aw(K,o,n,ed,p,q,cl,cO,out,src,c5)
local e4,e5,e6=p.x-o.x,p.y-o.y,p.z-o.z
local sx,sy,sz=q.x-o.x,q.y-o.y,q.z-o.z
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
local cross=n.x*(e5*sz-e6*sy)+n.y*(e6*sx-e4*sz)+n.z*(e4*sy-e5*sx)if cO<=0 or(cross>0 and dx*dx+dy*dy+dz*dz<=cl)then return end
local mx,my,b4=e4+sx,e5+sy,e6+sz
local l=math.sqrt(mx*mx+my*my+b4*b4)if l<ed*0.05 then
mx,my,b4=n.y*e6-n.z*e5,n.z*e4-n.x*e6,n.x*e5-n.y*e4
l=math.sqrt(mx*mx+my*my+b4*b4)if l<1e-9 then return end
elseif cross<0 then
mx,my,b4=-mx,-my,-b4
end
local k=ed/l
local m=K.at(src,o.x+mx*k,o.y+my*k,o.z+b4*k)aw(K,o,n,ed,p,m,cl,cO-1,out,src,c5)out[#out+1]=m
aw(K,o,n,ed,m,q,cl,cO-1,out,src,c5)end
local function br(bG,us,vs,out,cA)
local aQ={}for i=1,#bG do aQ[i]=i end
local made={}while#aQ>3 do
local m=#aQ
local bQ=false
for i=1,m do
if i%16==0 then T.breath(0,"ops.ear")end
local ia,f7,ic=aQ[(i-2)%m+1],aQ[i],aQ[i%m+1]
local e7,e8,eB,by,e9,fa=us[ia],vs[ia],us[f7],vs[f7],us[ic],vs[ic]
local turn=(eB-e7)*(fa-by)-(by-e8)*(e9-eB)if turn>cA then
local free=true
for j=1,m do
local k=aQ[j]if k~=ia and k~=f7 and k~=ic then
local px,py=us[k],vs[k]if not((px==e7 and py==e8)or(px==eB and py==by)or(px==e9 and py==fa))then
if(eB-e7)*(py-e8)-(by-e8)*(px-e7)>-cA
and(e9-eB)*(py-by)-(fa-by)*(px-eB)>-cA
and(e7-e9)*(py-fa)-(e8-fa)*(px-e9)>-cA then
free=false
break
end
end
end
end
if free then
made[#made+1]={bG[ia],bG[f7],bG[ic]}table.remove(aQ,i)bQ=true
break
end
elseif turn>-cA and bG[ia]==bG[ic]then
table.remove(aQ,i)bQ=true
break
end
end
if not bQ then return false end
end
if#aQ==3 then
local hu,ib,hw=aQ[1],aQ[2],aQ[3]if(us[ib]-us[hu])*(vs[hw]-vs[ib])-(vs[ib]-vs[hu])*(us[hw]-us[ib])>cA then
made[#made+1]={bG[hu],bG[ib],bG[hw]}end
end
for _,t in ipairs(made)do out[#out+1]=t end
return true
end
X.ear_clip=br
local function aM(K,dw,out)
local n=#dw
if n<3 then return end
local f8,f9,ga=0,0,0
local rim=0
local p1=dw[1]for i=1,n do
local p,q=dw[i],dw[i%n+1]
local dx,dy,dz=q.x-p.x,q.y-p.y,q.z-p.z
rim=rim+math.sqrt(dx*dx+dy*dy+dz*dz)if i>1 and i<n then
local je,jf,jg=p.x-p1.x,p.y-p1.y,p.z-p1.z
local jh,ji,jj=q.x-p1.x,q.y-p1.y,q.z-p1.z
f8,f9,ga=f8+jf*jj-jg*ji,f9+jg*jh-je*jj,ga+je*ji-jf*jh
end
end
local ee=rim>0 and math.sqrt(f8*f8+f9*f9+ga*ga)/rim or 0
if ee<K.len*0.35 then
for i=2,n-1 do out[#out+1]={dw[1],dw[i],dw[i+1]}end
return
end
local hub=dw[1]for i=2,n do hub=K.lerp(hub,dw[i],1/i)end
if K.ring and ee>=K.len*0.7 then
local cB={}for i=1,n do cB[i]=K.lerp(hub,dw[i],0.55)end
for i=1,n do
local j=i%n+1
out[#out+1]={hub,cB[i],cB[j]}out[#out+1]={cB[i],dw[i],dw[j]}out[#out+1]={cB[i],dw[j],cB[j]}end
else
for i=1,n do out[#out+1]={hub,dw[i],dw[i%n+1]}end
end
end
function X.carve_tri(K,S,cC)
local a,b,c=cC[1],cC[2],cC[3]
local n=geo.normal(a,b,c)if n==nil then return nil end
local C=S.c
local d=n.x*(C.x-a.x)+n.y*(C.y-a.y)+n.z*(C.z-a.z)
local fc=S.r*S.r-d*d
if fc<=1 then return nil end
local jk,jl,jm=geo.closest_on_tri(C,a,b,c)if(jk-C.x)*(jk-C.x)+(jl-C.y)*(jl-C.y)+(jm-C.z)*(jm-C.z)>=S.r*S.r then return nil end
local cP,cQ={},{false,false,false}
local any=false
for k=1,3 do
local p,q=cC[k],cC[k%3+1]
local fd=bi(p,q)
local e=fd and av(K,S,p,q)or av(K,S,q,p)cP[k]=e
if e then
any=true
local jn,jo=e.lo,e.hi
if not fd then jn,jo=1-e.hi,1-e.lo end
if jn<=bF then cQ[k]=true end
if jo>=1-bF then cQ[k%3+1]=true end
cP[k]={e=e,fwd=fd}end
end
T.breath(0,"ops.edges")
local a2=math.sqrt(fc)
local o={x=C.x-n.x*d,y=C.y-n.y*d,z=C.z-n.z*d}
local ef=math.max(K.len*0.9,a2*(K.arc or 0.45),10)
local c6=ef*ef
local outside,inside,bR={},{},{}if not any then
local hA,jp,jq=aP(a,b,c,o)if hA==nil or hA<=0 or jp<=0 or jq<=0 then return nil end
local cR,cS,cT=b.x-a.x,b.y-a.y,b.z-a.z
local eC=math.sqrt(cR*cR+cS*cS+cT*cT)if eC<1e-6 then return nil end
cR,cS,cT=cR/eC*a2,cS/eC*a2,cT/eC*a2
local hB,hC,hD=n.y*cT-n.z*cS,n.z*cR-n.x*cT,n.x*cS-n.y*cR
local src=K.at_bary(a,b,c,hA,jp,jq)
local dA={K.at(src,o.x+cR,o.y+cS,o.z+cT),K.at(src,o.x+hB,o.y+hC,o.z+hD),K.at(src,o.x-cR,o.y-cS,o.z-cT),K.at(src,o.x-hB,o.y-hC,o.z-hD)}
local ay={}for i=1,4 do
ay[#ay+1]=dA[i]aw(K,o,n,a2,dA[i],dA[i%4+1],c6,X.CARVE_ARC_DEPTH-2,ay,src)end
for _,p in ipairs(ay)do
local u,v,w=aP(a,b,c,p)if u==nil or u<1e-5 or v<1e-5 or w<1e-5 then return nil end
K.fit(p,a,b,c,u,v,w)end
local best,eg=1,math.huge
for i,p in ipairs(ay)do
local jr=(p.x-a.x)*(p.x-a.x)+(p.y-a.y)*(p.y-a.y)+(p.z-a.z)*(p.z-a.z)if jr<eg then best,eg=i,jr end
end
local cU={a,b,c,a}
local m=#ay
for i=0,m do cU[#cU+1]=ay[(best-1-i)%m+1]end
local kR,kS,kT=cR/a2,cS/a2,cT/a2
local kU,kV,kW=hB/a2,hC/a2,hD/a2
local us,js={},{}for i,p in ipairs(cU)do
local jt,py,ju=p.x-a.x,p.y-a.y,p.z-a.z
us[i],js[i]=jt*kR+py*kS+ju*kT,jt*kU+py*kV+ju*kW
end
T.breath(0,"ops.ring")if not br(cU,us,js,outside,1e-10*eC*eC)then return nil end
T.breath(0,"ops.ears")aM(K,ay,inside)ay[#ay+1]=ay[1]bR[1]=ay
return outside,inside,bR,n
end
local B,bS={},{}for k=1,3 do
B[#B+1]=cC[k]bS[#B]=cQ[k]
local E=cP[k]if E then
local eh=E.e.pts
if E.fwd then
for i=1,#eh do B[#B+1]=eh[i];bS[#B]=true end
else
for i=#eh,1,-1 do B[#B+1]=eh[i];bS[#B]=true end
end
end
end
local nb=#B
local bs=nil
for i=1,nb do if not bS[i]then bs=i;break end end
if bs==nil then
if nb==3 then
inside[1]={a,b,c}else
aM(K,B,inside)end
return outside,inside,bR,n
end
local runs={}
local i=0
while i<nb do
local at=(bs+i-1)%nb+1
if bS[at]then
local from=at
local cD=1
while cD<nb and bS[(from+cD-1)%nb+1]do cD=cD+1 end
runs[#runs+1]={from=from,len=cD}i=i+cD
else
i=i+1
end
end
if#runs==0 or(#runs==1 and runs[1].len<2)then return nil end
local hE,hF,hG=b.x-a.x,b.y-a.y,b.z-a.z
local eD=math.sqrt(hE*hE+hF*hF+hG*hG)if eD<1e-6 then return nil end
local hH,hI,hJ=hE/eD,hF/eD,hG/eD
local kX,kY,kZ=n.y*hJ-n.z*hI,n.z*hH-n.x*hJ,n.x*hI-n.y*hH
local jv=1e-10*eD*eD
local jw={}
local bT={}for r=1,#runs do
local run=runs[r]
local gS=runs[r%#runs+1]for k=0,run.len-1 do jw[#jw+1]=B[(run.from+k-1)%nb+1]end
local c7=(run.from+run.len-2)%nb+1
local E,Sx=B[c7],B[gS.from]
local arc={E}if E~=Sx then
aw(K,o,n,a2,E,Sx,c6,X.CARVE_ARC_DEPTH,arc,E)end
for k=2,#arc do
local p=arc[k]
local u,v,w=aP(a,b,c,p)if u==nil or u<-1e-4 or v<-1e-4 or w<-1e-4 then return nil end
K.fit(p,a,b,c,u,v,w)jw[#jw+1]=p
end
arc[#arc+1]=Sx
bR[#bR+1]=arc
T.breath(0,"ops.arc")
local bU={E}
local at=c7%nb+1
local guard=0
while at~=gS.from and guard<=nb do
bU[#bU+1]=B[at]at=at%nb+1
guard=guard+1
end
for k=#arc,2,-1 do bU[#bU+1]=arc[k]end
if#bU>=3 then bT[#bT+1]=bU end
end
for _,fe in ipairs(bT)do
T.breath(0,"ops.pocket")
local us,jx={},{}for k,p in ipairs(fe)do
local jy,py,jz=p.x-a.x,p.y-a.y,p.z-a.z
us[k],jx[k]=jy*hH+py*hI+jz*hJ,jy*kX+py*kY+jz*kZ
end
if not br(fe,us,jx,outside,jv)then return nil end
end
T.breath(0,"ops.ears")aM(K,jw,inside)return outside,inside,bR,n
end
function X.dent_move(S,p,seed,ei,cb)if S.smooth then return X.smooth_move(S,p,cb)end
local c=S.c
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
local jA=dx*dx+dy*dy+dz*dz
local r=S.r
if jA>=r*r then return nil end
local l=math.sqrt(jA)if l<1e-3 then dx,dy,dz,l=0,-1,0,1e-3 end
local jB,jC,jD=dx/l,dy/l,dz/l
local aC=r-l
if(ei or 0)>0 then
aC=aC*(1+ei*(bD(p,seed,math.max(24,r*0.35))-0.5))end
if cb~=nil and aC>cb then aC=cb end
if aC<=0 then return nil end
local hK=p.y+jC*aC
if hK>p.y then hK=p.y end
return p.x+jB*aC,hK,p.z+jD*aC,T.clamp(aC/r,0,1),-jB,-jC,-jD
end
X.SMOOTH_DEPTH=0.36
X.SMOOTH_SKIN=0.2
function X.smooth_move(S,p,cV)
local c,n,r=S.c,S.n,S.r
local dx,dy,dz=p.x-c.x,p.y-c.y,p.z-c.z
local jE=dx*dx+dy*dy+dz*dz
if jE>=r*r then return nil end
local cW=dx*n.x+dy*n.y+dz*n.z
local hL,py,pz=dx-cW*n.x,dy-cW*n.y,dz-cW*n.z
local hM=hL*hL+py*py+pz*pz
local dB=S.rim*S.rim
if hM>=dB then return nil end
local q=hM/dB
local k=(r-math.sqrt(jE))/(r*X.SMOOTH_SKIN)if k>1 then k=1 end
local aW=S.depth*(1-q)*(1-q)*k
if cV~=nil and aW>cV then aW=cV end
if aW<=0.05 then return nil end
local d=math.sqrt(hM)
local cX=4*S.depth*k*d*(1-q)/dB
local nx,ny,nz=n.x,n.y,n.z
if d>1e-3 then
nx,ny,nz=nx-cX*hL/d,ny-cX*py/d,nz-cX*pz/d
local ln=math.sqrt(nx*nx+ny*ny+nz*nz)nx,ny,nz=nx/ln,ny/ln,nz/ln
end
return p.x-n.x*aW,p.y-n.y*aW,p.z-n.z*aW,T.clamp(aW/r,0,1),nx,ny,nz
end
X.SHADE_LIGHT={x=0.55,y=0.78,z=0.30}X.SHADE_GAIN=1.1
X.SHADE_RANGE={0.72,1.28}
function X.smooth_shade(v,S,k_,k0,k1)
local L,n=X.SHADE_LIGHT,S.n
local k=1+X.SHADE_GAIN*((k_*L.x+k0*L.y+k1*L.z)-(n.x*L.x+n.y*L.y+n.z*L.z))k=T.clamp(k,X.SHADE_RANGE[1],X.SHADE_RANGE[2])v.r=math.min(255,math.floor((v.r or 255)*k+0.5))v.g=math.min(255,math.floor((v.g or 255)*k+0.5))v.b=math.min(255,math.floor((v.b or 255)*k+0.5))return k
end
local function ff(v)return((math.floor(v.x*8+0.5)+0x100000)<<42)|((math.floor(v.y*8+0.5)+0x100000)<<21)|(math.floor(v.z*8+0.5)+0x100000)end
X.pkey=ff
local function dC(v)return v end
function X.kit_render(jF,hN)return{len=jF,ring=hN,edges={},key=dC,lerp=aA,at=function(src,x,y,z)
local v=aB(src)v.x,v.y,v.z=x,y,z
return v
end,at_bary=function(a,b,c,u,v,w)return cL(a,b,c,u,v,w)end,fit=function(p,a,b,c,u,v,w)
local x,y,z=p.x,p.y,p.z
local f=cL(a,b,c,u,v,w)for k,jG in pairs(f)do p[k]=jG end
p.x,p.y,p.z=x,y,z
end}end
function X.kit_col(jH,hO)return{len=jH,ring=hO,edges={},key=ff,lerp=function(a,b,t)return{x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t,z=a.z+(b.z-a.z)*t}end,at=function(_,x,y,z)return{x=x,y=y,z=z}end,at_bary=function(a)return a end,fit=function()end}end
local function aX(t)return geo.normal(t[1],t[2],t[3])or{x=0,y=1,z=0}end
local function c8(A,c,S,aa,budget)T.dl.own_chunk(A,c)
local cY=c.verts
local a8={}for _,t in ipairs(c.mtris)do a8[#a8+1]={cY[t[1]],cY[t[2]],cY[t[3]]}end
local c9=math.max(aa.minEdge or 24,S.r/3)
local aj,cm={},{}aa.vcache,aa.ccache={},{}
local want=ah(S,c9)
local gb=am(S,c9)
local bd=S.bound+c9
local gT,gU,gV=S.c.x,S.c.y,S.c.z
for _,t in ipairs(a8)do
local a,b,c=t[1],t[2],t[3]if math.min(a.x,b.x,c.x)>gT+bd or math.max(a.x,b.x,c.x)<gT-bd
or math.min(a.y,b.y,c.y)>gU+bd or math.max(a.y,b.y,c.y)<gU-bd
or math.min(a.z,b.z,c.z)>gV+bd or math.max(a.z,b.z,c.z)<gV-bd then
aj[#aj+1]=t
else
refine(S,a,b,c,c9,X.SUBDIV_DEPTH,aj,cm,want,gb)end
end
local tries=0
while#aj-#a8>budget.render and tries<3 do
tries=tries+1
local jI=c9*(2^tries)aj,cm={},{}
local w2=ah(S,jI)for _,t in ipairs(a8)do refine(S,t[1],t[2],t[3],jI,X.SUBDIV_DEPTH,aj,cm,w2)end
end
local out={}
local changed=0
if aa.through then
local fg={}
local gc=S.bound*1.12
for _,t in ipairs(aj)do
if not geo.tri_sphere(t[1],t[2],t[3],S.c,gc)or(aa.wallsOnly and aX(t).y>0.5)then
out[#out+1]=t
goto nextThrough
end
local n=aX(t)
local kept,fh=ci(S,t,aa.seed,aa.ccache)if#kept~=1 or kept[1]~=t then changed=changed+1 end
for _,k in ipairs(kept)do out[#out+1]=k end
if aa.rim and#fh>0 then
local gd=math.min(X.RIM_THICK,S.r*0.4)if aa.rimRecs==nil then
aa.rimRecs=T.col.recs_in_sphere(A,S.c.x,S.c.y,S.c.z,S.bound+X.RIM_THICK+8,nil,true)end
b3(fh,n,gd,fg,aa.rimRecs)end::nextThrough::end
for _,r in ipairs(fg)do out[#out+1]=r end
else
for _,t in ipairs(aj)do
local n=aX(t)
local k2=(t[1].x+t[2].x+t[3].x)/3-S.c.x
local k3=(t[1].y+t[2].y+t[3].y)/3-S.c.y
local k4=(t[1].z+t[2].z+t[3].z)/3-S.c.z
if k2*n.x+k3*n.y+k4*n.z>S.r*0.05 or not geo.tri_sphere(t[1],t[2],t[3],S.c,S.bound)or(aa.wallsOnly and n.y>0.5)then
out[#out+1]=t
else
local a=moved(aa.vcache,S,t[1],aa.seed,aa.rough,aa.scorch)
local b=moved(aa.vcache,S,t[2],aa.seed,aa.rough,aa.scorch)
local jJ=moved(aa.vcache,S,t[3],aa.seed,aa.rough,aa.scorch)if a~=t[1]or b~=t[2]or jJ~=t[3]then changed=changed+1 end
out[#out+1]={a,b,jJ}end
end
end
if changed==0 and#aj==#a8 then return 0 end
if#out-#a8>budget.render then
X.budgetSkips=(X.budgetSkips or 0)+1
return 0
end
budget.render=budget.render-math.max(0,#out-#a8)
local ge,map,gf={},{},{}for _,t in ipairs(out)do
local tt={}for k=1,3 do
local v=t[k]
local i=map[v]if i==nil then ge[#ge+1]=v;i=#ge;map[v]=i end
tt[k]=i
end
if tt[1]~=tt[2]and tt[2]~=tt[3]and tt[1]~=tt[3]then gf[#gf+1]=tt end
end
c.verts,c.mtris=ge,gf
if#gf==0 then c.removed=true end
if aa.scorch and c.lit then c.paint=true end
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)return changed
end
local function a3(A,S,aY,budget)
local col=T.col
local hP=col.recs_in_sphere(A,S.c.x,S.c.y,S.c.z,S.bound+4)
local da=math.max(aY.minColEdge or 80,S.r/2)if aY.through then da=math.max(aY.minColEdge or 48,S.r/4)end
local db,fi,fj={},{},{}
local eE=ah(S,da)
local made=0
for _,ai in ipairs(hP)do
if not ai.hidden and not X.KEEP_TYPES[ai.type]and not(aY.wallsOnly and ai.n.y>0.5)then
local a={x=ai.a.x,y=ai.a.y,z=ai.a.z}
local b={x=ai.b.x,y=ai.b.y,z=ai.b.z}
local c={x=ai.c.x,y=ai.c.y,z=ai.c.z}
local aR={}refine(S,a,b,c,da,4,aR,fi,eE)
local tries=0
while made+#aR>budget.col and tries<3 do
tries=tries+1
aR={}refine(S,a,b,c,da*(2^tries),4,aR,{},ah(S,da*(2^tries)))end
local out={}
local changed=false
for _,t in ipairs(aR)do
if aY.through then
local kept=ci(S,t,aY.seed,fj)if#kept~=1 or kept[1]~=t then changed=true end
for _,k in ipairs(kept)do out[#out+1]=k end
else
local n=ai.n
local k5=(t[1].x+t[2].x+t[3].x)/3-S.c.x
local k6=(t[1].y+t[2].y+t[3].y)/3-S.c.y
local k7=(t[1].z+t[2].z+t[3].z)/3-S.c.z
if k5*n.x+k6*n.y+k7*n.z>S.r*0.05 then
out[#out+1]=t
else
local function mv(v)
local k=bE(v)
local m=db[k]if m==nil then
local x,y,z=aL(S,v,aY.seed,aY.rough)if x==nil then m=v else m={x=x,y=y,z=z}end
db[k]=m
end
return m
end
local ma,mb,mc=mv(t[1]),mv(t[2]),mv(t[3])if ma~=t[1]or mb~=t[2]or mc~=t[3]then changed=true end
out[#out+1]={ma,mb,mc}end
end
end
if changed and made+#out<=budget.col then
local gg,force=ai.type,ai.force
if not ai.own and ai.s~=nil then force=ai.s.force end
local dD=ai.n.y>0.01
local hQ=ai.own and col.remove_rec(A,ai)or col.hide(A,ai)if hQ then
for _,t in ipairs(out)do
if X.clean_tri(t[1],t[2],t[3],dD)and col.add(A,gg,t[1],t[2],t[3],{tag=aY.tag,force=force,room=ai.room})then
made=made+1
end
end
end
end
end
end
budget.col=budget.col-made
return made
end
X.cut_collision=a3
X.COL_MIN_R=40
X.SMOOTH_EDGE=14
local function cn(cache,S,v,seed,gh,fk,gi)
local m=cache[v]if m~=nil then return m end
local pk=S.moves~=nil and bE(v)or nil
local x,y,z,bH,fl,fm,fo
local was=pk~=nil and S.moves[pk]or nil
if was~=nil then
if was.none then x=nil else x,y,z,bH,fl,fm,fo=was[1],was[2],was[3],was[4],was[5],was[6],was[7]end
else
x,y,z,bH,fl,fm,fo=X.dent_move(S,v,seed,gh,gi)if pk~=nil then S.moves[pk]=x==nil and{none=true}or{x,y,z,bH,fl,fm,fo}end
end
if x==nil then
m=v
else
m=aB(v)m.x,m.y,m.z=x,y,z
m.depth=bH
if m.lit then m.nx,m.ny,m.nz=fl,fm,fo
elseif S.smooth then X.smooth_shade(m,S,fl,fm,fo)end
c4(m,bH,fk)end
cache[v]=m
return m
end
local function dc(arc,n,ej,out,fp)
local cc={}for i,p in ipairs(arc)do cc[i]=fp~=nil and aq(fp,p,n,ej)or ej end
local back={}for i,p in ipairs(arc)do
local t=cc[i]
local v=aB(p)v.x,v.y,v.z=p.x-n.x*t,p.y-n.y*t,p.z-n.z*t
v.tv=(p.tv or 0)+math.floor(t*8)if v.lit then
v.r,v.g,v.b=150,140,130
else
v.r,v.g,v.b=math.floor((v.r or 255)*0.45),math.floor((v.g or 255)*0.42),math.floor((v.b or 255)*0.4)end
back[i]=v
end
for i=1,#arc-1 do
if cc[i]>=2 or cc[i+1]>=2 then
local p,q=arc[i],arc[i+1]out[#out+1]={p,q,back[i+1]}out[#out+1]={p,back[i+1],back[i]}end
end
end
local function aZ(A,S,fq,n,a)if n.y>0.5 or n.y<-0.5 then return nil end
local cache=fq.limits
if cache==nil then cache={};fq.limits=cache end
local key=(math.floor(n.x*4+0.5)+8)*256+(math.floor(n.y*4+0.5)+8)*16+(math.floor(n.z*4+0.5)+8)
local got=cache[key]if got==nil then
local d=n.x*(S.c.x-a.x)+n.y*(S.c.y-a.y)+n.z*(S.c.z-a.z)
local ek=X.thickness(A,{x=S.c.x-n.x*d,y=S.c.y-n.y*d,z=S.c.z-n.z*d,n=n},S.r+4)got=ek~=nil and math.max(4,(ek-2)*0.45)or false
cache[key]=got
end
return got or nil
end
function X.conform(A,S,r)
local moves=S.moves
if moves==nil or next(moves)==nil then return 0 end
local fixed=0
for _,c in ipairs(T.dl.chunks_in_box(A,S.c.x-r,S.c.y-r,S.c.z-r,S.c.x+r,S.c.y+r,S.c.z+r))do
local bI=c.verts
if bI~=nil and not c.removed and not c.node.locked then
local bV=nil
for i=1,#bI do
local v=bI[i]
local m=moves[bE(v)]if m~=nil and not m.none and(v.x~=m[1]or v.y~=m[2]or v.z~=m[3])then
local w=aB(v)w.x,w.y,w.z,w.depth=m[1],m[2],m[3],m[4]if w.lit then w.nx,w.ny,w.nz=m[5],m[6],m[7]elseif S.smooth then X.smooth_shade(w,S,m[5],m[6],m[7])end
bV=bV or{}bV[i]=w
end
end
if bV~=nil then
local hR={}for i=1,#bI do hR[i]=bV[i]or bI[i]end
c.verts=hR
for _ in pairs(bV)do fixed=fixed+1 end
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)T.breath(4+#hR//8,"ops.conform")end
end
end
X.conformed=(X.conformed or 0)+fixed
return fixed
end
local function aS(K,S,a,b,c)
local aN,any={},false
for _,pq in ipairs({{a,b},{b,c},{c,a}})do
local p,q=pq[1],pq[2]aN[#aN+1]=p
local gW=bi(p,q)
local e=gW and av(K,S,p,q)or av(K,S,q,p)if e and#e.pts>0 then
any=true
if gW then
for i=1,#e.pts do aN[#aN+1]=e.pts[i]end
else
for i=#e.pts,1,-1 do aN[#aN+1]=e.pts[i]end
end
end
end
if not any then return nil end
local g=ch(a,b,c)
local out={}for i=1,#aN do out[#out+1]={g,aN[i],aN[i%#aN+1]}end
return out
end
X.split_on_edges=aS
local function bk(A,c,S,ae,budget)T.dl.own_chunk(A,c)T.breath(0,"ops.owned")
local cd,el=c.verts,c.mtris
local r=S.r
local dd,de,df=S.c.x,S.c.y,S.c.z
local K=S.smooth and X.kit_render(math.max(X.SMOOTH_EDGE,r/3.5),true)or X.kit_render(math.max(ae.minEdge or 24,r/2.5),r>=30)K.arc=r<40 and 0.8 or(ae.through and 0.4 or 0.45)
local cache={}
local kept,ak={},{}
local changed=0
local eo={}for i=1,#el do
if i%16==0 then T.breath(0,"ops.scan")end
local t=el[i]
local a,b,dE=cd[t[1]],cd[t[2]],cd[t[3]]
local done=false
local jK,jL,dx=a.x,b.x,dE.x
local near=not((jK>dd+r and jL>dd+r and dx>dd+r)or(jK<dd-r and jL<dd-r and dx<dd-r)or(a.y>de+r and b.y>de+r and dE.y>de+r)or(a.y<de-r and b.y<de-r and dE.y<de-r)or(a.z>df+r and b.z>df+r and dE.z>df+r)or(a.z<df-r and b.z<df-r and dE.z<df-r))if near then
eo[1],eo[2],eo[3]=a,b,dE
local outside,inside,hS,n=X.carve_tri(K,S,eo)if outside~=nil then T.breath(0,"ops.tri")end
if outside~=nil and not(ae.wallsOnly and n.y>0.5)then
if ae.through then
for k=1,#outside do ak[#ak+1]=outside[k]end
if ae.rim then
local ep=ae.thick or math.min(X.RIM_THICK,r*0.4)if ae.thick==nil and ae.rimRecs==nil then
ae.rimRecs=T.col.recs_in_sphere(A,dd,de,df,S.bound+ep+8,nil,true)end
for _,arc in ipairs(hS)do dc(arc,n,ep,ak,ae.rimRecs)end
T.breath(0,"ops.rim")end
done=true
elseif n.x*(dd-a.x)+n.y*(de-a.y)+n.z*(df-a.z)>-r*0.05
or S.smooth then
local bJ
if S.smooth then bJ=S.limit else bJ=aZ(A,S,ae,n,a)end
T.breath(0,"ops.limit")for k=1,#outside do ak[#ak+1]=outside[k]end
for k=1,#inside do
if k%32==0 then T.breath(0,"ops.dent")end
local it=inside[k]ak[#ak+1]={cn(cache,S,it[1],ae.seed,ae.rough,ae.scorch,bJ),cn(cache,S,it[2],ae.seed,ae.rough,ae.scorch,bJ),cn(cache,S,it[3],ae.seed,ae.rough,ae.scorch,bJ)}end
done=true
end
end
end
if not done and not ae.through and near then
local pieces=aS(K,S,a,b,dE)if pieces~=nil then
for k=1,#pieces do ak[#ak+1]=pieces[k]end
done=true
end
end
if done then
changed=changed+1
T.breath(14,"ops1502")else
kept[#kept+1]=t
end
end
if changed==0 then return 0 end
if#ak>budget.render then
X.budgetSkips=(X.budgetSkips or 0)+1
return 0
end
budget.render=budget.render-#ak
local hT,map,mt={},{},{}
local dg=0
for i=1,#kept do
if i%256==0 then T.breath(12,"ops.rebuild")end
local t=kept[i]
local jM={}for k=1,3 do
local v=cd[t[k]]
local at=map[v]if at==nil then dg=dg+1;hT[dg]=v;at=dg;map[v]=at end
jM[k]=at
end
mt[#mt+1]=jM
end
for i=1,#ak do
if i%256==0 then T.breath(0,"ops.fresh")end
local t=ak[i]
local dh={}for k=1,3 do
local v=t[k]
local at=map[v]if at==nil then dg=dg+1;hT[dg]=v;at=dg;map[v]=at end
dh[k]=at
end
if dh[1]~=dh[2]and dh[2]~=dh[3]and dh[1]~=dh[3]then mt[#mt+1]=dh end
end
c.verts,c.mtris=hT,mt
if#mt==0 then c.removed=true end
if ae.scorch and c.lit then c.paint=true end
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)return changed
end
local function aJ(A,S,ap,budget)
local col=T.col
local r=S.r
if not ap.through and r<X.COL_MIN_R then return 0 end
local jN,jO,jP=S.c.x,S.c.y,S.c.z
local hU=col.recs_in_sphere(A,jN,jO,jP,S.bound+2)
local di=ap.through and math.max(ap.minColEdge or 40,r/3)or math.max(ap.minColEdge or 70,r/1.6)
local cE=(not ap.through)and r>=200
if S.smooth and not ap.through then di,cE=math.max(20,r/2.2),true end
local K=X.kit_col(di,cE)K.arc=ap.through and 0.5 or 0.8
local cache={}
local cZ=nil
local function hV(v)
local k=X.pkey(v)
local m=cache[k]if m==nil then
local x,y,z=X.dent_move(S,v,ap.seed,ap.rough,cZ)if x==nil then m=v else m={x=x,y=y,z=z}end
cache[k]=m
end
return m
end
local made=0
for ri,ag in ipairs(hU)do
if ri%4==0 then T.breath(0,"ops.colscan")end
if not ag.hidden and not X.KEEP_TYPES[ag.type]and not(ap.wallsOnly and ag.n.y>0.5)then
local n0=ag.n
local gj=n0.x*(jN-ag.a.x)+n0.y*(jO-ag.a.y)+n0.z*(jP-ag.a.z)>-r*0.05
or S.smooth
if ap.through or gj then
local jQ={{x=ag.a.x,y=ag.a.y,z=ag.a.z},{x=ag.b.x,y=ag.b.y,z=ag.b.z},{x=ag.c.x,y=ag.c.y,z=ag.c.z}}
local outside,inside=X.carve_tri(K,S,jQ)if outside~=nil then
local out=outside
if not ap.through then
if S.smooth then cZ=S.limit else cZ=aZ(A,S,ap,n0,ag.a)end
for k=1,#inside do
local it=inside[k]out[#out+1]={hV(it[1]),hV(it[2]),hV(it[3])}end
end
if made+#out<=budget.col then
local gk,force=ag.type,ag.force
if not ag.own and ag.s~=nil then force=ag.s.force end
local dF=ag.n.y>0.01 and ag.n.y or false
if col.may_take(A,ag)then
local added={}for k,t in ipairs(out)do
if X.clean_tri(t[1],t[2],t[3],dF)then
local nr=col.add(A,gk,t[1],t[2],t[3],{tag=ap.tag,force=force,room=ag.room})if nr then made=made+1;added[#added+1]=nr end
end
if k%6==0 then T.breath(6*8,"ops.pieces")end
end
local hW=ag.own and col.remove_rec(A,ag)or col.hide(A,ag)if not hW then
for _,jR in ipairs(added)do
if type(jR)=="table"then col.remove_rec(A,jR)end
end
made=made-#added
end
T.breath(10+(#out%6)*8,"ops1604")end
else
X.budgetSkips=(X.budgetSkips or 0)+1
end
end
end
end
end
budget.col=budget.col-made
return made
end
X.carve_chunk,X.carve_collision=bk,aJ
X.MAX_THICK=260
function X.snap(A,x,y,z,gl,dj)
local p={x=x,y=y,z=z}
local best,hX,jS,by,jT=nil,math.huge,0,0,0
for i,co in ipairs(T.col.recs_in_sphere(A,x,y,z,gl))do
if i%32==0 then T.breath(0,"ops.snap")end
if not co.hidden and not X.KEEP_TYPES[co.type]and not(dj and co.n.y>0.5)then
local qx,hY,qz=geo.closest_on_tri(p,co.a,co.b,co.c)
local d=(qx-x)*(qx-x)+(hY-y)*(hY-y)+(qz-z)*(qz-z)if d<hX-1e-6 then best,hX,jS,by,jT=co,d,qx,hY,qz end
end
end
if best==nil then return nil end
return{x=jS,y=by,z=jT,n=best.n,rec=best,d=math.sqrt(hX)}end
function X.thickness(A,b5,most)most=most or X.MAX_THICK
local n=b5.n
local o={x=b5.x-n.x*2,y=b5.y-n.y*2,z=b5.z-n.z*2}
local d={x=-n.x,y=-n.y,z=-n.z}
local best=nil
for i,b6 in ipairs(T.col.recs_in_sphere(A,b5.x,b5.y,b5.z,most+4))do
if i%32==0 then T.breath(0,"ops.thick")end
if b6~=b5.rec and not b6.hidden and b6.n.x*n.x+b6.n.y*n.y+b6.n.z*n.z<-0.2 then
local t=geo.ray_tri(o,d,b6.a,b6.b,b6.c)if t~=nil and t<=most and(best==nil or t<best)then best=t end
end
end
if best==nil then return nil end
return best+2
end
local ops=T.ops
X.FLAG_SNAP=64
X.FLAG_PICTURE=128
X.FLAG_SMOOTH=256
function X.picture_only_floor(flags,S,bW,through)if through or bW==nil or bW.n==nil or bW.n.y<=0.5 then return false end
if(flags&X.FLAG_PICTURE)~=0 then return true end
return S.sphere==true and(S.r or 0)<X.COL_MIN_R
end
local function a9(A,bK,gX,ce)
local flags=bK.flags or 0
local seed=gX:u32()
local through=(flags&4)~=0
local b7=(flags&32)~=0
local J,bL=nil,nil
if(flags&X.FLAG_SNAP)~=0 and(bK.shape or 0)==0 then
local r=math.max(8,bK.r or 40)J=X.snap(A,bK.x,bK.y,bK.z,math.max(48,r*0.75),b7)if J==nil then
return{tris=0,surfaces=0,missed=true,x=bK.x,y=bK.y,z=bK.z,r=r}end
local n=J.n
local e2={}for k,v in pairs(bK)do e2[k]=v end
if through then bL=X.thickness(A,J)end
if not through and(flags&1)~=0 and(flags&8)==0 and math.abs(n.y)<0.5 then
local t2=X.thickness(A,J,math.min(X.MAX_THICK,r*0.5+8))if t2~=nil then through,bL=true,t2 end
end
if through and bL~=nil then
local half=bL*0.5
e2.x,e2.y,e2.z=J.x-n.x*half,J.y-n.y*half,J.z-n.z*half
e2.r=math.sqrt(r*r+half*half)elseif through and ce~=nil and ce.onlyThrough then
return{tris=0,surfaces=0,solid=true,x=J.x,y=J.y,z=J.z,r=r}else
if through then r=r*1.15 end
through=false
e2.r=r
e2.x,e2.y,e2.z=J.x+n.x*r*0.5,J.y+n.y*r*0.5,J.z+n.z*r*0.5
end
bK=e2
T.breath(0,"ops.snapped")end
local S=bl(bK)S.moves={}if(flags&X.FLAG_SMOOTH)~=0 and J~=nil and not through and S.sphere then
local sn=J.n
if math.abs(sn.y)>0.5 then
S.n={x=0,y=sn.y>0 and 1 or-1,z=0}else
local h=math.sqrt(sn.x*sn.x+sn.z*sn.z)S.n={x=sn.x/h,y=0,z=sn.z/h}end
S.smooth=true
S.rim=math.sqrt(S.r*S.r-(S.r*0.5)*(S.r*0.5))S.depth=S.r*X.SMOOTH_DEPTH
S.limit=nil
if S.n.y==0 then
S.limit=aZ(A,S,{},S.n,{x=J.x,y=J.y,z=J.z})end
end
if X.protected(A,S.c.x,S.c.y,S.c.z,S.bound)then
X.protectedSkips=(X.protectedSkips or 0)+1
return{tris=0,surfaces=0,protected=true,x=S.c.x,y=S.c.y,z=S.c.z,r=S.r}end
if X.picture_only_floor(flags,S,J,through)then
X.floorKept=(X.floorKept or 0)+1
return{tris=0,surfaces=0,floorKept=true,x=S.c.x,y=S.c.y,z=S.c.z,r=S.r}end
T.breath(0,"ops.shape")
local a_={seed=seed,rough=(through or S.smooth)and 0 or 0.35,scorch=false,rim=(flags&1)~=0,through=through,wallsOnly=b7,vcache={},mcache={},ccache={},thick=bL,tag="cut"..tostring(bK.q or 0)}if ce~=nil then for k,v in pairs(ce)do a_[k]=v end end
local budget={render=X.RENDER_TRIS_MAX,col=X.COL_TRIS_MAX}
local b=S.bound+math.max(24,S.r/3)+8
local al=0
local t0=T.now()if T.dl.decoded(A)and S.sphere then
local r=S.bound
local gm=T.dl.chunks_in_box(A,S.c.x-r,S.c.y-r,S.c.z-r,S.c.x+r,S.c.y+r,S.c.z+r)T.breath(0,"ops.box")for _,c in ipairs(gm)do
if not c.removed and not c.node.locked and T.dl.chunk_touches(c,S.c,r)then
al=al+bk(A,c,S,a_,budget)T.breath(10+#(c.mtris or{})//4,"ops1728")end
end
if not a_.through then X.conform(A,S,r)end
elseif T.dl.decoded(A)then
for _,c in ipairs(T.dl.chunks_in_box(A,S.c.x-b,S.c.y-b,S.c.z-b,S.c.x+b,S.c.y+b,S.c.z+b))do
if not c.removed and not c.node.locked
and T.dl.chunk_touches(c,S.c,S.bound+math.max(a_.minEdge or 24,S.r/3))then
al=al+c8(A,c,S,a_,budget)end
end
end
local t1=T.now()T.breath(0,"ops.picture")
local made=0
if(flags&X.FLAG_PICTURE)==0 then
made=S.sphere and aJ(A,S,a_,budget)or a3(A,S,a_,budget)end
T.breath(0,"ops.collision")
local jU=T.now()T.dl.commit(A)T.lastCost={render=(t1-t0)*1000,collision=(jU-t1)*1000,emit=(T.now()-jU)*1000}
local result={tris=al,surfaces=made,x=S.c.x,y=S.c.y,z=S.c.z,r=S.r,through=a_.through,material=a_.material or T.dl.material_at(J and J.x or S.c.x,J and J.y or S.c.y,J and J.z or S.c.z,J and 40 or S.r)}if J~=nil then
result.sx,result.sy,result.sz=J.x,J.y,J.z
result.nx,result.ny,result.nz=J.n.x,J.n.y,J.n.z
end
if T.fx~=nil and T.fx.after_cut~=nil and(flags&8)==0 then
pcall(T.fx.after_cut,A,bK,result,gX)end
return result
end
X.cut_apply=a9
local function N(v,k8,k9)return type(v)=="number"and v>=k8 and v<=k9 end
ops.cut={collision=true,validate=function(dl)if not N(dl.r,8,U.R_MAX)then return false,"size"end
if not N(dl.hx or 0,0,U.R_MAX)or not N(dl.hy or 0,0,U.R_MAX)or not N(dl.hz or 0,0,U.R_MAX)then return false,"size"end
if not N(dl.shape or 0,0,3)or not N(dl.brush or 0,0,2)then return false,"size"end
if not N(dl.debris or 0,0,12)or not N(dl.flags or 0,0,511)then return false,"size"end
return true
end,apply=function(A,la,jV)return a9(A,la,jV)end}X.BREACH_MAX=3
X.BREACH_NEED=1.0
X.THRESHOLDS=nil
ops.damage={collision=true,validate=function(lb)if not N(lb.r,8,800)then return false,"size"end
return true
end,apply=function(A,aO,gY)
local cp=(aO.p or 16)/16
local r=aO.r
local flags=aO.flags or 0
local dm=(flags&64)~=0 and(flags&32)==0
local p={x=aO.x,y=aO.y,z=aO.z}
local bM={}for _,cq in ipairs(T.col.recs_in_sphere(A,aO.x,aO.y,aO.z,r))do
if not cq.hidden and not X.KEEP_TYPES[cq.type]and(dm or(cq.n.y<0.5 and cq.n.y>-0.5))then
local hZ,h_,h0=geo.closest_on_tri(p,cq.a,cq.b,cq.c)
local d=math.sqrt((hZ-aO.x)*(hZ-aO.x)+(h_-aO.y)*(h_-aO.y)+(h0-aO.z)*(h0-aO.z))if cp*(1-d/r)>=X.BREACH_NEED then
bM[#bM+1]={x=hZ,y=h_,z=h0,d=d,i=#bM}end
end
end
table.sort(bM,function(a,b)if a.d~=b.d then return a.d<b.d end return a.i<b.i end)
local dG=T.clamp(T.round(r*0.3*math.sqrt(cp)),50,200)
local aG={}
local bt=nil
for _,c in ipairs(bM)do
if#aG>=X.BREACH_MAX then break end
local clear=true
for _,o in ipairs(aG)do
if(o.x-c.x)*(o.x-c.x)+(o.y-c.y)*(o.y-c.y)+(o.z-c.z)*(o.z-c.z)<dG*dG*2.25 then
clear=false
break
end
end
if clear then
local dn=a9(A,{op="cut",shape=0,x=T.round(c.x),y=T.round(c.y),z=T.round(c.z),r=dG,q=aO.q,flags=1|2|4|X.FLAG_SNAP|(flags&(8|32)),debris=8},gY,{onlyThrough=true})if dn~=nil and dn.through and(dn.tris>0 or dn.surfaces>0)then
aG[#aG+1]=c
bt=bt or dn.material
end
end
end
local out={stage=#aG>0 and 3 or 0,holes=#aG,material=bt or"plain",x=aO.x,y=aO.y,z=aO.z,r=aO.r}if T.fx~=nil and T.fx.after_damage~=nil and#aG==0 then pcall(T.fx.after_damage,A,aO,out,gY)end
return out
end}X.PAINT_GRAINS={48,96,192,384,768}
function X.paint_grain(r)
local g=X.PAINT_GRAINS[1]for _,one in ipairs(X.PAINT_GRAINS)do if one*2.7<=r then g=one end end
return g
end
local function jW(r,g,b)return(r*0.3+g*0.59+b*0.11)/255 end
ops.paint={collision=false,validate=function(dH)if not N(dH.r,4,U.R_MAX)then return false,"size"end
if not N(dH.fade or 0,0,65535)or not N(dH.mix or 255,0,255)or not N(dH.soft or 90,0,255)or not N(dH.mode or 0,0,2)or not N(dH.rgb or 0,0,0xFFFFFF)or not N(dH.team or 0,0,255)then
return false,"size"end
return true
end,apply=function(A,ev,lT)
local pr,pg,pb=(ev.rgb>>16)&0xFF,(ev.rgb>>8)&0xFF,ev.rgb&0xFF
local jX=(ev.mix or 255)/255
local h1=T.clamp((ev.soft or 90)/255,0.02,1)
local S=bl({shape=0,x=ev.x,y=ev.y,z=ev.z,r=ev.r})
local r=S.r
local bX=0
local cache={}
local list={}if not T.dl.decoded(A)then return{painted=0}end
local bu=math.max(ev.grainMin or 40,r/(ev.grain or 3))if ev.grain==nil then bu=X.paint_grain(r)end
local c_=bu*bu
local want=ah(S,bu)
local gn=am(S,bu)
local gp=ev.grain==nil and 6 or 4
local ab=r+bu
local dI,dJ,dK=ev.x,ev.y,ev.z
for _,c in ipairs(T.dl.chunks_in_box(A,ev.x-r,ev.y-r,ev.z-r,ev.x+r,ev.y+r,ev.z+r))do
if not c.removed and not c.node.locked and T.dl.chunk_touches(c,S.c,r)then
T.dl.own_chunk(A,c)
local bf,eq=c.verts,c.mtris
local cr=c.lit
local kept,pieces={},{}cache={}
local piece={}for i=1,#eq do
local t=eq[i]
local a,b,cy=bf[t[1]],bf[t[2]],bf[t[3]]
local jY=(a.x>dI+ab and b.x>dI+ab and cy.x>dI+ab)or(a.x<dI-ab and b.x<dI-ab and cy.x<dI-ab)or(a.y>dJ+ab and b.y>dJ+ab and cy.y>dJ+ab)or(a.y<dJ-ab and b.y<dJ-ab and cy.y<dJ-ab)or(a.z>dK+ab and b.z>dK+ab and cy.z>dK+ab)or(a.z<dK-ab and b.z<dK-ab and cy.z<dK-ab)if jY or(aH(a,b)<=c_ and aH(b,cy)<=c_ and aH(cy,a)<=c_)or not geo.tri_sphere(a,b,cy,S.c,ab)then
kept[#kept+1]=t
else
for k=#piece,1,-1 do piece[k]=nil end
refine(S,a,b,cy,bu,gp,piece,cache,want,gn)if#piece<=1 then
kept[#kept+1]=t
else
for k=1,#piece do pieces[#pieces+1]=piece[k]end
end
end
end
local changed=#pieces>0
local painted={}
local function dp(v)
local dx,dy,dz=v.x-dI,v.y-dJ,v.z-dK
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d>=r then return end
local edge=r*h1
local w=d<r-edge and 1 or(r-d)/edge
w=T.clamp(w*(0.85+0.3*c1(v,ev.q or 0)),0,1)*jX
if v.base==nil then v.base={v.r or 255,v.g or 255,v.b or 255}end
local fs,ft,fu=v.base[1],v.base[2],v.base[3]
local tr,tg,tb
if cr then
tr,tg,tb=pr,pg,pb
fs,ft,fu=255,255,255
elseif ev.mode==2 then
tr,tg,tb=fs*pr/255,ft*pg/255,fu*pb/255
else
local s=jW(fs,ft,fu)*1.25
tr,tg,tb=math.min(255,pr*s),math.min(255,pg*s),math.min(255,pb*s)end
v.r=math.floor((v.r or fs)+(tr-(v.r or fs))*w+0.5)v.g=math.floor((v.g or ft)+(tg-(v.g or ft))*w+0.5)v.b=math.floor((v.b or fu)+(tb-(v.b or fu))*w+0.5)v.team=ev.team
bX=bX+1
list[#list+1]=v
painted[#painted+1]=v
end
if changed then
local gq,map,fv={},{},{}
local nn=0
for i=1,#kept do
local t=kept[i]
local jZ={}for k=1,3 do
local v=bf[t[k]]
local at=map[v]if at==nil then nn=nn+1;gq[nn]=v;at=nn;map[v]=at end
jZ[k]=at
end
fv[#fv+1]=jZ
end
for i=1,#pieces do
local t=pieces[i]
local j_={}for k=1,3 do
local v=t[k]
local at=map[v]if at==nil then nn=nn+1;gq[nn]=v;at=nn;map[v]=at end
j_[k]=at
end
fv[#fv+1]=j_
end
for i=1,nn do dp(gq[i])end
if cr then c.paint=true end
c.verts,c.mtris=gq,fv
T.dl.touch(A,c.node,c)T.dl.rebox(A,c)else
for i=1,#bf do dp(bf[i])end
if cr and not c.paint then
c.paint=true
T.dl.touch(A,c.node,c)elseif not c.dirty and#painted>0 then
T.dl.recolor_vertices(c,painted)end
end
T.breath(6+#painted+#pieces*2,"ops1990")end
end
if not ev.nocommit then T.dl.commit(A)end
if ev.team~=nil and ev.team>0 then
A.cover=A.cover or{cells={},teams={}}
local bY=128
for j0=math.floor((ev.x-r)/bY),math.floor((ev.x+r)/bY)do
for j1=math.floor((ev.z-r)/bY),math.floor((ev.z+r)/bY)do
local j2,j3=(j0+0.5)*bY-ev.x,(j1+0.5)*bY-ev.z
if j2*j2+j3*j3<=r*r then
local key=j0*65536+j1
local was=A.cover.cells[key]if was~=ev.team then
if was~=nil then A.cover.teams[was]=(A.cover.teams[was]or 1)-1 end
A.cover.cells[key]=ev.team
A.cover.teams[ev.team]=(A.cover.teams[ev.team]or 0)+1
end
end
end
end
end
if(ev.fade or 0)>0 and T.fx~=nil and T.fx.fade_paint~=nil then T.fx.fade_paint(A,list,ev.fade)end
return{painted=bX,verts=ev.keep and list or nil}end}
function X.paint_cover(h2)
local A=T.current
if A==nil or A.cover==nil then return{area=0,share=0}end
local n=A.cover.teams[h2]or 0
local all=0
for _,v in pairs(A.cover.teams)do all=all+v end
return{area=n*128*128,share=all>0 and n/all or 0}end
local aT=16384
local h3=math.pi/32768
local function ax(r)
local x=r*h3
local x2=x*x
return x*(1+x2*(-1/6+x2*(1/120+x2*(-1/5040+x2*(1/362880+x2*(-1/39916800+x2*(1/6227020800+x2*(-1/1307674368000))))))))end
function X.sin16(a)a=a%65536
local q=a//aT
local r=a-q*aT
if q==0 then return r==0 and 0 or ax(r)end
if q==1 then return r==0 and 1 or ax(aT-r)end
if q==2 then return r==0 and 0 or-ax(r)end
return r==0 and-1 or-ax(aT-r)end
function X.cos16(a)return X.sin16(a+aT)end
local function eF(kind,t)t=T.clamp(t,0,1)if kind==1 then return 1-t end
if kind==2 then return t<1 and 1 or 0 end
local u=1-t
return u*u*(3-2*u)end
local function b8(dL)
local r=dL.r
return function(p)
local dx,dz=p.x-dL.x,p.z-dL.z
local d=math.sqrt(dx*dx+dz*dz)if d>=r then return 0 end
local w=eF(dL.falloff or 0,d/r)if dL.flat==1 then return(dL.dy-p.y)*w end
return dL.dy*w
end
end
local function bg(p,q)
local dx,dz=p.x-q.x,p.z-q.z
return dx*dx+dz*dz
end
local function b9(frame)
local M=OF.gravaxes
if frame==nil or frame==0 or M==nil or not M.valid(frame)then return nil end
local function L(v)
local x,y,z=M.to_local(frame,v.x,v.y,v.z)return{x=x,y=y,z=z}end
local lc,ld,le=M.to_world(frame,0,1,0)return L,lc,ld,le,M
end
X.frame_fns=b9
X.FRAME_BAND=256
function X.frame_band(o)if o.frame==nil or o.frame==0 or o.y==nil then return nil end
return math.max(X.FRAME_BAND,o.R or 0)+math.abs(o.dy or 0)end
local function bZ(o,band,y)return band==nil or math.abs(y-o.y)<=band
end
local function a0(o,frame)
local M=OF.gravaxes
if frame==nil or frame==0 or M==nil then
return o.x-o.R,-32768,o.z-o.R,o.x+o.R,32767,o.z+o.R
end
local band=X.frame_band(o)
local j4,y1=-32768,32767
if band~=nil then j4,y1=o.y-band,o.y+band end
local j5,j6,j7=M.to_world(frame,o.x-o.R,j4,o.z-o.R)
local j8,by,j9=M.to_world(frame,o.x+o.R,y1,o.z+o.R)return math.min(j5,j8),math.min(j6,by),math.min(j7,j9),math.max(j5,j8),math.max(j6,by),math.max(j7,j9)end
X.column_box=a0
function X.clean_tri_in(L,a,b,c,dM)if L~=nil then a,b,c=L(a),L(b),L(c)end
return X.clean_tri(a,b,c,dM)end
function X.relief(A,ka,h,o)
local step=o.step or 128
local cs,bN={},{}
local L,lf,lg,lh=b9(o.frame)
local band=L~=nil and X.frame_band(o)or nil
local function bw(v)
local m=bN[v]if m~=nil then return m end
local lv=L~=nil and L(v)or v
local dy=bZ(o,band,lv.y)and h(lv)or 0
if dy==0 then
m=v
else
m=aB(v)if L==nil then m.y=v.y+dy else m.x,m.y,m.z=v.x+lf*dy,v.y+lg*dy,v.z+lh*dy end
end
bN[v]=m
return m
end
local function dN(er)
local h4=er*er
local fw=(o.R+er)*(o.R+er)
local kb={x=o.x,y=0,z=o.z}return function(p,q)if L~=nil then p,q=L(p),L(q)end
if bg(p,q)<=h4 then return false end
return a6(kb,{x=p.x,y=0,z=p.z},{x=q.x,y=0,z=q.z})<=fw
end
end
local gr={x=o.x,y=0,z=o.z}
local function ct(gZ)
local dO=gZ*gZ
return function(a,b,c)if L~=nil then a,b,c=L(a),L(b),L(c)end
if bg(a,b)<=dO and bg(b,c)<=dO and bg(c,a)<=dO then return false end
return geo.tri_sphere({x=a.x,y=0,z=a.z},{x=b.x,y=0,z=b.z},{x=c.x,y=0,z=c.z},gr,o.R)end
end
local wants,cu={},{}
local function bO(a,b,c,cF,gs,out)
local w=wants[cF]if w==nil then w=dN(cF);wants[cF]=w;cu[cF]=ct(cF)end
G(a,b,c,gs,out,cs,w,cu[cF])end
local changed=0
if T.dl.decoded(A)then
for _,c in ipairs(T.dl.chunks_in_box(A,a0(o,o.frame)))do
local g_=false
if not c.removed and not c.node.locked then
for _,t in ipairs(T.dl.chunk_world_tris(c))do
if L~=nil then t={a=L(t.a),b=L(t.b),c=L(t.c)}end
local n=geo.normal(t.a,t.b,t.c)if n~=nil and n.y>0.3 and bZ(o,band,(t.a.y+t.b.y+t.c.y)/3)then
local li,_,lj=geo.closest_on_tri({x=o.x,y=(t.a.y+t.b.y+t.c.y)/3,z=o.z},t.a,t.b,t.c)if(li-o.x)^2+(lj-o.z)^2<o.R*o.R then g_=true;break end
end
end
end
if g_ then
T.dl.own_chunk(A,c)cs,bN={},{}
local bh={}
local was=0
for _,t in ipairs(c.mtris)do
bO(c.verts[t[1]],c.verts[t[2]],c.verts[t[3]],o.len or math.max(48,o.R/4),o.depth or 4,bh)T.breath(2+(#bh-was)*2,"ops.sculpt")was=#bh
end
local nv,map,gt={},{},{}for _,t in ipairs(bh)do
local kc={}for k=1,3 do
local v=bw(t[k])
local i=map[v]if i==nil then nv[#nv+1]=v;i=#nv;map[v]=i end
kc[k]=i
end
gt[#gt+1]=kc
end
c.verts,c.mtris=nv,gt
if c.lit and L==nil then
local e=8
for _,v in ipairs(nv)do
if v.ny~=nil and v.ny>0.5 then
local lk=h({x=v.x+e,y=v.y,z=v.z})-h({x=v.x-e,y=v.y,z=v.z})
local ll=h({x=v.x,y=v.y,z=v.z+e})-h({x=v.x,y=v.y,z=v.z-e})
local h5,h6,h7=-lk/(2*e),1,-ll/(2*e)
local l=math.sqrt(h5*h5+h6*h6+h7*h7)v.nx,v.ny,v.nz=h5/l,h6/l,h7/l
end
end
end
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)changed=changed+1
T.breath(20+#gt,"ops2463")end
end
end
local col=T.col
local made,moved=0,0
cs,bN={},{}
local h8=col.recs_in_box(A,a0(o,o.frame))for _,P in ipairs(h8)do
local g0=P.n.y
local near=true
if L~=nil then
g0=L(P.n).y
if band~=nil then
local lm,lp,lq=L(P.a),L(P.b),L(P.c)near=bZ(o,band,(lm.y+lp.y+lq.y)/3)end
end
if near and not P.hidden and g0>0.2 and not X.KEEP_TYPES[P.type]then
local cG={}bO({x=P.a.x,y=P.a.y,z=P.a.z},{x=P.b.x,y=P.b.y,z=P.b.z},{x=P.c.x,y=P.c.y,z=P.c.z},step,5,cG)
local out,moves={},false
for _,t in ipairs(cG)do
local a,b,c=bw(t[1]),bw(t[2]),bw(t[3])if a~=t[1]or b~=t[2]or c~=t[3]then moves=true end
out[#out+1]={a,b,c}end
local cf=o.stype~=nil and o.stype>=0 and o.stype or P.type
if moves and P.own and#out==1 and not P.removing
and X.clean_tri_in(L,out[1][1],out[1][2],out[1][3],true)and col.reshape(A,P,out[1][1],out[1][2],out[1][3],cf)then
moved=moved+1
T.breath(12,"ops.move")elseif moves and made+#out<=X.COL_TRIS_MAX then
local h9=P.own and col.remove_rec(A,P)or col.hide(A,P)if h9 then
for _,t in ipairs(out)do
if X.clean_tri_in(L,t[1],t[2],t[3],true)and col.add(A,cf,t[1],t[2],t[3],{tag=(o.tag or"sculpt")..tostring(ka.q or 0),force=P.force,room=P.room})then
made=made+1
end
end
T.breath(10+#out*8,"ops2493")end
elseif moves then
local a=bw({x=P.a.x,y=P.a.y,z=P.a.z})
local b=bw({x=P.b.x,y=P.b.y,z=P.b.z})
local c=bw({x=P.c.x,y=P.c.y,z=P.c.z})if X.clean_tri_in(L,a,b,c,true)then
if P.own and not P.removing and col.reshape(A,P,a,b,c,cf)then
moved=moved+1
else
local ie=P.own and col.remove_rec(A,P)or col.hide(A,P)if ie and col.add(A,cf,a,b,c,{tag=(o.tag or"sculpt")..tostring(ka.q or 0),force=P.force,room=P.room})then
made=made+1
end
end
X.coarseLifts=(X.coarseLifts or 0)+1
T.breath(12,"ops.coarse")end
end
end
end
T.dl.commit(A)return{chunks=changed,surfaces=made,moved=moved}end
ops.sculpt={collision=true,validate=function(eG)if not N(eG.r,16,U.R_MAX)then return false,"size"end
if not N(math.abs(eG.dy or 0),0,8000)then return false,"size"end
if not N(eG.step or 128,48,512)then return false,"size"end
if not N(eG.falloff or 0,0,2)or not N(eG.flat or 0,0,11)then return false,"size"end
if not N(eG.type or-1,-1,255)then return false,"size"end
return true
end,apply=function(A,az,lU)if X.protected(A,az.x,az.y,az.z,az.r)then
X.protectedSkips=(X.protectedSkips or 0)+1
return{chunks=0,surfaces=0,protected=true}end
local frame=(az.flat or 0)>>1
if frame~=0 then
local M=OF.gravaxes
local lx,ly,lz=M.to_local(frame,az.x,az.y,az.z)
local es={x=lx,y=ly,z=lz,r=az.r,dy=az.dy,falloff=az.falloff,flat=(az.flat or 0)&1,q=az.q}if es.flat==1 then es.dy=ly end
return X.relief(A,az,b8(es),{x=lx,y=ly,z=lz,R=az.r,step=az.step or 128,stype=az.type,frame=frame,dy=es.flat==1 and 0 or az.dy})end
return X.relief(A,az,b8(az),{x=az.x,z=az.z,R=az.r,step=az.step or 128,stype=az.type})end}X.WALL_SEGMENTS_MAX=480
X.WALL_THICK=24
X.WALL_VERTS=8
X.WALL_HEAD_LEGS=2
X.WALL_HEAD_SLOT=X.WALL_SEGMENTS_MAX*X.WALL_VERTS
local function bx(W,dP)
local g=T.dl.first_cmd(W.dl.ptr)
local fB={{"gsDPPipeSync()"},{"gsSPClearGeometryMode(%i)",0x00020000|0x00000400|0x00010000|0x00040000},{"gsSPSetGeometryMode(%i)",0x00000004|0x00200000},{"gsDPSetCombineMode(G_CC_SHADE, G_CC_SHADE)"},{dP<255 and"gsDPSetRenderMode(G_RM_AA_ZB_XLU_SURF, G_RM_AA_ZB_XLU_SURF2)"or"gsDPSetRenderMode(G_RM_AA_ZB_OPA_SURF, G_RM_AA_ZB_OPA_SURF2)"},}
local cH=g
for _,cmd in ipairs(fB)do
if cmd[2]~=nil then gfx_set_command(cH,cmd[1],cmd[2])else gfx_set_command(cH,cmd[1])end
cH=gfx_get_next_command(cH)end
W.head=#fB
W.cur=cH
gfx_set_command(cH,"gsSPEndDisplayList()")end
local function ad(h,x,y,z,r,g,b,a,host)if host~=nil and host.T~=nil and(host.T[1]~=0 or host.T[2]~=0 or host.T[3]~=0)then
x,y,z=T.dl.to_local(host,x,y,z)end
h.x,h.y,h.z=x,y,z
h.tu,h.tv,h.flag=0,0,0
h.r,h.g,h.b,h.a=r,g,b,a
end
local function bz(hv,base,W,p,py,q,qy)
local r,g,b=(W.rgb>>16)&0xFF,(W.rgb>>8)&0xFF,W.rgb&0xFF
local a=W.alpha
local gu,gv,gw=math.min(255,r+40),math.min(255,g+40),math.min(255,b+40)
local sr,sg,sb=math.floor(r*0.7),math.floor(g*0.7),math.floor(b*0.7)
local dx,dz=q.x-p.x,q.z-p.z
local fC=math.sqrt(dx*dx+dz*dz)
local half=X.WALL_THICK*0.5
local ox,oz=0,0
if fC>0 then ox,oz=-dz/fC*half,dx/fC*half end
local top=W.height
local host=W.host
ad(hv(base),p.x+ox,py,p.z+oz,sr,sg,sb,a,host)ad(hv(base+1),q.x+ox,qy,q.z+oz,sr,sg,sb,a,host)ad(hv(base+2),q.x-ox,qy,q.z-oz,sr,sg,sb,a,host)ad(hv(base+3),p.x-ox,py,p.z-oz,sr,sg,sb,a,host)ad(hv(base+4),p.x+ox,py+top,p.z+oz,gu,gv,gw,a,host)ad(hv(base+5),q.x+ox,qy+top,q.z+oz,gu,gv,gw,a,host)ad(hv(base+6),q.x-ox,qy+top,q.z-oz,gu,gv,gw,a,host)ad(hv(base+7),p.x-ox,py+top,p.z-oz,gu,gv,gw,a,host)end
X.wall_box=bz
local function a4(ba,first)gfx_set_command(ba,"gsSPVertex(%v, %i, %i)",first,X.WALL_VERTS,0)ba=gfx_get_next_command(ba)gfx_set_command(ba,"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",0,1,5,0,0,5,4,0)ba=gfx_get_next_command(ba)gfx_set_command(ba,"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",3,7,6,0,3,6,2,0)ba=gfx_get_next_command(ba)gfx_set_command(ba,"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",4,5,6,0,4,6,7,0)return gfx_get_next_command(ba)end
local function cv(A,W,p,q)if W.n>=X.WALL_SEGMENTS_MAX then return false end
local dx,dz=q.x-p.x,q.z-p.z
if dx*dx+dz*dz<4 then return false end
if W.dl~=nil and W.vtx~=nil and W.cur~=nil then
local base=W.n*X.WALL_VERTS
local hs=W.vh
local function ig(i)
local h=hs[i]if h~=nil then return h end
local k=i-1
while hs[k]==nil and k>0 do k=k-1 end
local et=hs[k]while k<i do et=vtx_get_next_vertex(et);k=k+1;hs[k]=et end
return et
end
bz(ig,base,W,p,p.y,q,q.y)ig(base+X.WALL_VERTS-1)
local g1=a4(W.cur,ig(base))gfx_set_command(g1,"gsSPEndDisplayList()")W.cur=g1
W.headLegs=nil
end
W.n=W.n+1
if W.solid then
local col=T.col
local gx={x=p.x,y=p.y,z=p.z}
local kd={x=q.x,y=q.y,z=q.z}
local gy={x=q.x,y=p.y+W.height,z=q.z}
local ke={x=p.x,y=p.y+W.height,z=p.z}col.add(A,0,gx,kd,gy,{tag=W.tag})col.add(A,0,gx,gy,ke,{tag=W.tag})col.add(A,0,gy,kd,gx,{tag=W.tag})col.add(A,0,ke,gy,gx,{tag=W.tag})end
W.segs[#W.segs+1]={p.x,p.y,p.z,q.x,q.y,q.z}return true
end
local function ao(h)return math.type(h)=="integer"and h>=0 and h<65536 end
X.handle_ok=ao
ops.wall={collision=true,stream=true,validate=function(fD)if not ao(fD.h)then return false,"size"end
if not N(fD.height or 160,8,2000)or not N(fD.alpha or 220,0,255)or not N(fD.solid or 1,0,1)or not N(fD.rgb or 0,0,0xFFFFFF)then
return false,"size"end
return true
end,apply=function(A,b_)A.walls=A.walls or{}if A.walls[b_.h]~=nil then return{dup=true}end
local W={h=b_.h,height=b_.height or 160,rgb=b_.rgb or 0xFFFFFF,alpha=b_.alpha or 220,solid=b_.solid~=0,n=0,segs={},tag="wall"..b_.h,last={x=b_.x,y=b_.y,z=b_.z},owner=b_.owner}W.dl=T.page_new("dl")W.vtx=W.dl~=nil and T.page_new("vtx")or nil
if W.dl~=nil and W.vtx~=nil then
W.vh={[0]=W.vtx.ptr}bx(W,W.alpha)
local host=T.dl.extra_set(A,W.tag,W.alpha<255 and 5 or 1,W.dl.ptr,true)if type(host)=="table"then W.host=host end
T.dl.commit(A)end
A.walls[b_.h]=W
return{handle=b_.h}end}ops.wallx={collision=true,stream=true,validate=function(lr)return ao(lr.h),"size"end,apply=function(A,gz)
local W=A.walls and A.walls[gz.h]if W==nil then return{missing=true}end
local q={x=gz.x,y=gz.y,z=gz.z}
local ok=cv(A,W,W.last,q)if ok then W.last=q end
return{segments=W.n}end}
function X.wall_head(h,points)
local A=T.current
local W=A~=nil and A.walls~=nil and A.walls[h]or nil
if W==nil or W.dl==nil or W.vtx==nil or W.cur==nil or W.vh==nil then return false end
local bA={}
local from=W.last
for i=1,math.min(#(points or{}),X.WALL_HEAD_LEGS)do
local p=points[i]if type(p)=="table"and type(p.x)=="number"and type(p.z)=="number"then
local dx,dz=p.x-from.x,p.z-from.z
if dx*dx+dz*dz>=4 then
bA[#bA+1]={from,p}from=p
end
end
end
local gA=W.vh
local function ih(i)
local g2=gA[i]if g2~=nil then return g2 end
local k=i-1
while gA[k]==nil and k>0 do k=k-1 end
local eu=gA[k]while k<i do eu=vtx_get_next_vertex(eu);k=k+1;gA[k]=eu end
return eu
end
if W.headLegs~=#bA then
local fE=W.cur
for k=1,#bA do
local base=X.WALL_HEAD_SLOT+(k-1)*X.WALL_VERTS
ih(base+X.WALL_VERTS-1)fE=a4(fE,ih(base))end
gfx_set_command(fE,"gsSPEndDisplayList()")W.headLegs=#bA
end
for k,g3 in ipairs(bA)do
local p,q=g3[1],g3[2]
local py,lt=p.y or W.last.y,q.y or p.y or W.last.y
bz(ih,X.WALL_HEAD_SLOT+(k-1)*X.WALL_VERTS,W,p,py,q,lt)end
return#bA>0
end
function X.wall_list()
local A=T.current
local list={}if A==nil or A.walls==nil then return list end
for h,W in pairs(A.walls)do list[#list+1]={h=h,owner=W.owner}end
table.sort(list,function(a,b)return a.h<b.h end)return list
end
function X.wall_info(h)
local A=T.current
local W=A~=nil and A.walls~=nil and A.walls[h]or nil
if W==nil then return nil end
return{owner=W.owner,n=W.n,last=W.last,height=W.height,segs=W.segs}end
function X.wall_touch(x,y,z,r,skip)
local A=T.current
if A==nil or A.walls==nil then return nil end
for h,W in pairs(A.walls)do
for i,s in ipairs(W.segs)do
local ii,ij,lu,lw=s[1],s[3],s[4],s[6]
local dx,dz=lu-ii,lw-ij
local kf=dx*dx+dz*dz
local t=kf>0 and T.clamp(((x-ii)*dx+(z-ij)*dz)/kf,0,1)or 0
local lA,lB=ii+dx*t,ij+dz*t
local by=s[2]+(s[5]-s[2])*t
if(x-lA)^2+(z-lB)^2<=r*r and(y==nil or(y>=by-r and y<=by+W.height+r))and not(skip~=nil and skip(h,W.owner,i))then
return h,W.owner,i
end
end
end
return nil
end
local function aU(id)if type(get_sync_object)=="function"then
local ok,so=pcall(get_sync_object,id)if ok and so~=nil and so.o~=nil then return so.o end
end
if type(sync_object_get_object)=="function"then
local ok,o=pcall(sync_object_get_object,id)if ok and o~=nil then return o end
end
return nil
end
X.object_by_sync=aU
ops.freeze={collision=true,validate=function(gB)if type(gB.ids)~="table"or#gB.ids==0 or#gB.ids>96 or not ao(gB.h)then return false,"size"end
return true
end,apply=function(A,fF)A.frozen=A.frozen or{}if A.frozen[fF.h]~=nil then return{dup=true}end
local F={h=fF.h,objects={},tag="freeze"..fF.h,pages={}}A.frozen[fF.h]=F
local dQ=0
for _,id in ipairs(fF.ids)do
local o=aU(id)if o~=nil and T.dl.bake_object~=nil then
local ok,n=pcall(T.dl.bake_object,A,F,o)if ok then dQ=dQ+(n or 0)end
local b0=o.header.gfx.node
F.objects[#F.objects+1]={o=o,flags=b0.flags,dist=o.oCollisionDistance}b0.flags=b0.flags|(GRAPH_RENDER_INVISIBLE or 0x10)o.oCollisionDistance=0
end
end
T.dl.commit(A)return{tris=dQ,objects=#F.objects}end}
local function dR(A,F)for _,e in ipairs(F.objects)do
local o=e.o
if o~=nil and not T.col.is_dead(o)then
pcall(function()o.header.gfx.node.flags=e.flags
o.oCollisionDistance=e.dist
end)end
end
T.dl.unbake(A,F)T.col.remove_tag(A,F.tag)end
ops.remove={collision=true,stream=true,validate=function(lC)return ao(lC.h),"size"end,apply=function(A,cz)if A.walls~=nil and A.walls[cz.h]~=nil then
local W=A.walls[cz.h]T.dl.extra_drop(A,W.tag)T.dl.commit(A)if W.dl then T.page_free(W.dl)end
if W.vtx then T.page_free(W.vtx)end
T.col.remove_tag(A,W.tag)A.walls[cz.h]=nil
return{removed="wall"}end
if A.frozen~=nil and A.frozen[cz.h]~=nil then
dR(A,A.frozen[cz.h])A.frozen[cz.h]=nil
T.dl.commit(A)return{removed="freeze"}end
if X.unmelt(A,cz.h)then
T.dl.commit(A)return{removed="melt"}end
if A.drops~=nil and A.drops[cz.h]~=nil then
X.undrop(A,A.drops[cz.h])A.drops[cz.h]=nil
T.dl.commit(A)return{removed="drop"}end
return{removed=false}end}X.DROP_FLOOR_NY=0.3
X.DROP_LEN=90
X.DROP_DEPTH=7
function X.drop_region(ca,A)
local keep={}
local list=ca.keep or{}for i=1,#list-2,3 do keep[#keep+1]={x=list[i],z=list[i+1],r=list[i+2]}end
if A~=nil then
for _,p in ipairs(X.protect_points(A))do keep[#keep+1]={x=p.x,z=p.z,r=X.PROTECT_RADIUS}end
end
local R2,lD=ca.R*ca.R,(ca.r or 0)*(ca.r or 0)return function(p)
local dx,dz=p.x-ca.x,p.z-ca.z
local kg=dx*dx+dz*dz
if kg>=R2 or kg<lD then return false end
if ca.y1~=nil and ca.y1>ca.y0 and(p.y<ca.y0 or p.y>ca.y1)then return false end
for _,k in ipairs(keep)do
local kx,kz=p.x-k.x,p.z-k.z
if kx*kx+kz*kz<k.r*k.r then return false end
end
return true
end
end
function X.drop_want(inside,fG)
local ik=fG*fG
local function at(p,q,t)return{x=p.x+(q.x-p.x)*t,y=p.y+(q.y-p.y)*t,z=p.z+(q.z-p.z)*t}end
return function(p,q)
local kh=aH(p,q)if kh<=ik then return false end
local ki=inside(p)
local steps=math.min(64,math.ceil(math.sqrt(kh)/(fG*0.5)))
local fH=0
for k=1,steps do
local t=k/steps
if inside(at(p,q,t))~=ki then
local il,im=fH,t
for _=1,10 do
local fI=(il+im)/2
if inside(at(p,q,fI))==ki then il=fI else im=fI end
end
local tc=(il+im)/2
if tc<0.04 or tc>0.96 then return 0.5 end
return tc
end
fH=t
end
return false
end
end
local function bB(a,b,c)
local n=geo.normal(a,b,c)return n~=nil and n.y>X.DROP_FLOOR_NY
end
function X.drop_reaches(fJ,a,b,c)
local fK,fL=fJ.x,fJ.z
local lE,fb,lF={x=a.x,y=0,z=a.z},{x=b.x,y=0,z=b.z},{x=c.x,y=0,z=c.z}
local lG,_,lH=geo.closest_on_tri({x=fK,y=0,z=fL},lE,fb,lF)if(lG-fK)^2+(lH-fL)^2>=fJ.R*fJ.R then return false end
local kj=math.max((a.x-fK)^2+(a.z-fL)^2,(b.x-fK)^2+(b.z-fL)^2,(c.x-fK)^2+(c.z-fL)^2)return kj>=(fJ.r or 0)^2
end
local function a1(inside,a,b,c)return inside({x=(a.x+b.x+c.x)/3,y=(a.y+b.y+c.y)/3,z=(a.z+b.z+c.z)/3})end
ops.drop={collision=true,validate=function(fM)if type(fM.R)~="number"or fM.R<16 or fM.R>40000 then return false,"size"end
if type(fM.keep)=="table"and#fM.keep>96 then return false,"size"end
return true
end,apply=function(A,bb)A.drops=A.drops or{}if A.drops[bb.h]~=nil then return{dup=true}end
local D={h=bb.h,chunks={},hidden={},pieces={},tag="drop"..bb.h}A.drops[bb.h]=D
local ks=bb.R
local g4,g5=-32768,32767
if bb.y1~=nil and bb.y1>bb.y0 then g4,g5=bb.y0,bb.y1 end
local cI=X.drop_into(A,D,X.drop_region(bb,A),function(a,b,c)return X.drop_reaches(bb,a,b,c)end,{bb.x-ks,g4,bb.z-ks,bb.x+ks,g5,bb.z+ks})T.dl.commit(A)if T.fx~=nil and T.fx.after_drop~=nil then pcall(T.fx.after_drop,A,bb,cI)end
return{dropped=cI,hidden=#D.hidden,pieces=#D.pieces}end}
function X.drop_into(A,D,inside,b1,B,bP)D.colGone=D.colGone or{}
local g6,g7=B[2],B[5]
local b2=0
if T.dl.decoded(A)then
local want=bP~=nil and bP()or X.drop_want(inside,X.DROP_LEN)for _,c in ipairs(T.dl.chunks_in_box(A,B[1],g6,B[3],B[4],g7,B[6]))do
if not c.removed and not c.node.locked then
local cJ=false
for _,t in ipairs(T.dl.chunk_world_tris(c))do
if bB(t.a,t.b,t.c)and b1(t.a,t.b,t.c)then cJ=true;break end
end
if cJ then
T.dl.own_chunk(A,c)
local out,cache={},{}for _,t in ipairs(c.mtris)do
local a,b,gC=c.verts[t[1]],c.verts[t[2]],c.verts[t[3]]if bB(a,b,gC)and b1(a,b,gC)then
G(a,b,gC,X.DROP_DEPTH,out,cache,want)else
out[#out+1]={a,b,gC}end
end
local c0,cw={},{}for _,t in ipairs(out)do
if bB(t[1],t[2],t[3])and a1(inside,t[1],t[2],t[3])then
cw[#cw+1]=t
else
c0[#c0+1]=t
end
end
if#cw>0 then
local gD,map,io={},{},{}for _,t in ipairs(c0)do
local dq={}for k=1,3 do
local v=t[k]
local i=map[v]if i==nil then gD[#gD+1]=v;i=#gD;map[v]=i end
dq[k]=i
end
if dq[1]~=dq[2]and dq[2]~=dq[3]and dq[1]~=dq[3]then io[#io+1]=dq end
end
c.verts,c.mtris=gD,io
D.chunks[#D.chunks+1]={c=c,tris=cw}b2=b2+#cw
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)end
end
end
end
end
local col=T.col
local gE=bP~=nil and bP()or X.drop_want(inside,X.DROP_LEN*1.5)for _,R in ipairs(col.recs_in_box(A,B[1],g6,B[3],B[4],g7,B[6]))do
if not R.hidden and not R.gone and not R.removing and R.n.y>X.DROP_FLOOR_NY
and not X.KEEP_TYPES[R.type]then
local a={x=R.a.x,y=R.a.y,z=R.a.z}
local b={x=R.b.x,y=R.b.y,z=R.b.z}
local c={x=R.c.x,y=R.c.y,z=R.c.z}
local lI,lJ,lK,lL=inside(a),inside(b),inside(c),a1(inside,a,b,c)if lI and lJ and lK and lL then
local was=R.s~=nil and{type=R.s.type,flags=R.s.flags,force=R.s.force,lowerY=R.s.lowerY,upperY=R.s.upperY}or nil
if col.hide(A,R)then
D.hidden[#D.hidden+1]={rec=R,was=was}D.colGone[#D.colGone+1]={a,b,c}end
elseif b1(a,b,c)then
local out={}G(a,b,c,X.DROP_DEPTH,out,{},gE)
local stay,go={},{}for _,t in ipairs(out)do
if a1(inside,t[1],t[2],t[3])then go[#go+1]=t else stay[#stay+1]=t end
end
if#go>0 then
local ew,force=R.type,R.force
if not R.own and R.s~=nil then force=R.s.force end
local was=(not R.own and R.s~=nil)and{type=R.s.type,flags=R.s.flags,force=R.s.force,lowerY=R.s.lowerY,upperY=R.s.upperY}or nil
local fN
if R.own then fN=col.remove_rec(A,R)else fN=col.hide(A,R)end
if fN then
for _,t in ipairs(go)do D.colGone[#D.colGone+1]=t end
local tag=R.own and(D.tag.."o")or(D.tag.."l")for _,t in ipairs(stay)do
if X.clean_tri(t[1],t[2],t[3],true)then
col.add(A,ew,t[1],t[2],t[3],{tag=tag,force=force,room=R.room})end
end
if R.own then
for _,t in ipairs(go)do
D.pieces[#D.pieces+1]={t=t,type=ew,force=force,room=R.room}end
else
D.hidden[#D.hidden+1]={rec=R,was=was}end
end
end
end
end
end
return b2
end
X.TILE_BAND=120
function X.tile_region(gF)
local s,band=gF.s,X.TILE_BAND
return function(p)return math.abs(p.x-gF.x)<s and math.abs(p.z-gF.z)<s and math.abs(p.y-gF.y)<=band
end
end
function X.tile_reaches(dS)
local s=dS.s
local lM,x1,z0,z1=dS.x-s,dS.x+s,dS.z-s,dS.z+s
local lN,lO=dS.y-X.TILE_BAND,dS.y+X.TILE_BAND
return function(a,b,c)if math.max(a.x,b.x,c.x)<=lM or math.min(a.x,b.x,c.x)>=x1 then return false end
if math.max(a.z,b.z,c.z)<=z0 or math.min(a.z,b.z,c.z)>=z1 then return false end
return math.max(a.y,b.y,c.y)>=lN and math.min(a.y,b.y,c.y)<=lO
end
end
X.TILE_SLIVER=0.02
function X.tile_want(dT)
local s,band=dT.s,X.TILE_BAND
local dr={{"x",dT.x-s},{"x",dT.x+s},{"z",dT.z-s},{"z",dT.z+s},{"y",dT.y-band},{"y",dT.y+band}}return function()return function(p,q)
local cx
if p.x~=q.x then cx=q.x<p.x elseif p.y~=q.y then cx=q.y<p.y else cx=q.z<p.z end
local a,b=p,q
if cx then a,b=q,p end
local best=nil
for i=1,6 do
local f,v=dr[i][1],dr[i][2]
local gG,ip=a[f]-v,b[f]-v
if(gG<0 and ip>0)or(gG>0 and ip<0)then
local t=gG/(gG-ip)if t>X.TILE_SLIVER and t<1-X.TILE_SLIVER and(best==nil or t<best)then best=t end
end
end
if best==nil then return false end
return cx and(1-best)or best
end
end
end
ops.tile={collision=true,stream=true,validate=function(fO)if type(fO.s)~="number"or fO.s<50 or fO.s>400 then return false,"size"end
if type(fO.h)~="number"or type(fO.t)~="number"then return false,"size"end
return true
end,apply=function(A,bC)A.tiles=A.tiles or{}if A.tiles[bC.h]~=nil then return{dup=true}end
local D={h=bC.h,chunks={},hidden={},pieces={},tag="tile"..bC.h}A.tiles[bC.h]=true
local s,band=bC.s,X.TILE_BAND
local eH=X.drop_into(A,D,X.tile_region(bC),X.tile_reaches(bC),{bC.x-s,bC.y-band,bC.z-s,bC.x+s,bC.y+band,bC.z+s},X.tile_want(bC))if type(T.on_tile)=="function"then
local ok,kk=pcall(T.on_tile,A,bC,D)if not ok then T.stats.faults=T.stats.faults+1;T.lastFault="tile: "..tostring(kk)end
end
T.dl.commit(A)return{dropped=eH,hidden=#D.hidden,pieces=#D.pieces}end}
function X.undrop(A,D)
local col=T.col
for _,e in ipairs(D.chunks)do
local c=e.c
if c.verts~=nil and not c.removed then
local map={}for i,v in ipairs(c.verts)do map[v]=i end
for _,t in ipairs(e.tris)do
local kl={}for k=1,3 do
local v=t[k]
local i=map[v]if i==nil then c.verts[#c.verts+1]=v;i=#c.verts;map[v]=i end
kl[k]=i
end
c.mtris[#c.mtris+1]=kl
end
T.dl.rebox(A,c)T.dl.touch(A,c.node,c)end
end
for _,h in ipairs(D.hidden)do col.unhide(A,h.rec,h.was or h.rec.wasHidden)end
col.remove_tag(A,D.tag.."l")for _,p in ipairs(D.pieces)do
if X.clean_tri(p.t[1],p.t[2],p.t[3],true)then
col.add(A,p.type,p.t[1],p.t[2],p.t[3],{tag=D.tag.."o",force=p.force,room=p.room})end
end
D.chunks,D.hidden,D.pieces={},{},{}end
ops.blast={collision=true,apply=function()return{converted=true}end}ops.nop={collision=false,apply=function()return{nop=true}end}X.LIFT_REACH=160
X.floorBefore=nil
function X.floor_over_feet()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil or type(find_floor_height)~="function"then return nil end
return find_floor_height(m.pos.x,m.pos.y+X.LIFT_REACH,m.pos.z)end
function X.keep_player_safe()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil or type(find_floor_height)~="function"then return false end
local p=m.pos
local before=X.floorBefore
X.floorBefore=nil
local floor=find_floor_height(p.x,p.y+X.LIFT_REACH,p.z)if before~=nil and floor>before+1 and floor>p.y+1 and floor<=p.y+X.LIFT_REACH then
p.y=floor
if m.floorHeight~=nil then m.floorHeight=floor end
X.lifted=(X.lifted or 0)+1
return true
end
return false
end
U.on("pre_op",function()
local ok,f=pcall(X.floor_over_feet)X.floorBefore=ok and f or nil
end)U.on("op",function(lP,result)
local op=T.ops[lP.op]if op~=nil and op.collision and type(result)=="table"and not result.protected then
pcall(X.keep_player_safe)end
end)X.MELT_SHAPE,X.MELT_ODDSCALE,X.MELT_SOLID,X.MELT_ICE=1,2,4,8
X.MELT_REACH=131072
X.MELT_ROWS_MAX=26
function X.melt_put(out,r,km,kn,ko)
local fU=T.round
local fP=function(a)a=fU(a or 0)%65536;if a>=32768 then a=a-65536 end;return a end
out[#out+1]=fU(r.code)out[#out+1]=fU(r.x-km);out[#out+1]=fU(r.y-kn);out[#out+1]=fU(r.z-ko)out[#out+1]=fP(r.ax);out[#out+1]=fP(r.ay);out[#out+1]=fP(r.az)out[#out+1]=fU((r.s or 1)*1000)out[#out+1]=fU(r.flags or 0)out[#out+1]=fU(r.params or 0)if(r.flags or 0)&X.MELT_ODDSCALE~=0 then
out[#out+1]=fU((r.sy or 1)*1000);out[#out+1]=fU((r.sz or 1)*1000)end
return out
end
function X.melt_read(dU)
local L,i,rows=dU.rows,1,{}if type(L)~="table"then return nil end
while i<=#L do
if i+9>#L then return nil end
local r={code=L[i],x=(dU.x or 0)+L[i+1],y=(dU.y or 0)+L[i+2],z=(dU.z or 0)+L[i+3],ax=L[i+4],ay=L[i+5],az=L[i+6],s=L[i+7]/1000,flags=L[i+8],params=L[i+9]}i=i+10
r.sy,r.sz=r.s,r.s
if r.flags&X.MELT_ODDSCALE~=0 then
if i+1>#L then return nil end
r.sy,r.sz=L[i]/1000,L[i+1]/1000
i=i+2
end
if r.s<=0 or r.s>64 or r.sy<=0 or r.sy>64 or r.sz<=0 or r.sz>64 then return nil end
if math.abs(r.x-(dU.x or 0))>X.MELT_REACH or math.abs(r.y-(dU.y or 0))>X.MELT_REACH
or math.abs(r.z-(dU.z or 0))>X.MELT_REACH or#rows>=X.MELT_ROWS_MAX then return nil end
rows[#rows+1]=r
end
return rows
end
function X.melt_entry(code)
local S=OF.spawner
if S==nil or type(code)~="number"or code==0 then return nil end
if code>0 then return S.LIST~=nil and S.LIST[code]or nil end
return S.BUILD_LIST~=nil and S.BUILD_LIST[-code]or nil
end
function X.melt_bake(A,F,r)
local S=OF.spawner
local entry=X.melt_entry(r.code)if entry==nil or S==nil then return 0 end
local shape=r.flags&X.MELT_SHAPE~=0
local model
if shape then model=S.SHAPE_MODEL_ID
elseif type(S.look_of)=="function"then model=S.look_of(entry,nil)end
if type(model)~="number"or OF.slots==nil or id_bhvStaticObject==nil then return 0 end
local list,dt=nil,nil
if shape then
if OF.stretch==nil or type(OF.stretch.hold_list)~="function"then return 0 end
list,dt=OF.stretch.hold_list(r.params,r.ay)if list==nil then X.meltMissed=(X.meltMissed or 0)+1;return 0 end
F.holds[#F.holds+1]=dt
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,r.x,r.y,r.z,function(fQ)fQ.oFlags=0
fQ.oBehParams=r.params
fQ.header.gfx.shadowInvisible=true
end)if o==nil then X.meltMissed=(X.meltMissed or 0)+1;return 0 end
local fR=0
local ok,kr=pcall(function()
local g=o.header.gfx
g.node.flags=g.node.flags|(GRAPH_RENDER_INVISIBLE or 0x10)g.pos.x,g.pos.y,g.pos.z=r.x,r.y,r.z
g.angle.x,g.angle.y,g.angle.z=r.ax,r.ay,r.az
g.scale.x,g.scale.y,g.scale.z=r.s,r.sy,r.sz
fR=T.dl.bake_into(A,F,o,{shapeList=list,solid=r.flags&X.MELT_SOLID~=0,stype=r.flags&X.MELT_ICE~=0 and(SURFACE_ICE or 0x2E)or(SURFACE_DEFAULT or 0)})or 0
end)if not ok then T.lastFault="melt: "..tostring(kr)end
pcall(obj_mark_for_deletion,o)return fR
end
ops.melt={collision=true,validate=function(lQ)
local rows=X.melt_read(lQ)if rows==nil or#rows==0 then return false,"size"end
return true
end,apply=function(A,dV)A.melted=A.melted or{}if A.melted[dV.h]~=nil then return{dup=true,melt=dV.h}end
local F={h=dV.h,tag="melt"..dV.h,holds={},nodes={},merged={}}A.melted[dV.h]=F
local dW,n=0,0
for _,r in ipairs(X.melt_read(dV)or{})do
local t=X.melt_bake(A,F,r)if t>0 then n=n+1 end
dW=dW+t
end
T.dl.commit(A)return{melt=dV.h,tris=dW,objects=n}end}
function X.unmelt(A,h)
local F=A.melted~=nil and A.melted[h]or nil
if F==nil then return false end
T.dl.unbake(A,F)T.col.remove_tag(A,F.tag)for _,fS in ipairs(F.holds)do
if OF.util.asks(OF.stretch,"drop_held")then OF.stretch.drop_held(fS)end
end
A.melted[h]=nil
return true
end
ops.unmelt={collision=true,validate=function(gH)if type(gH.hs)~="table"or#gH.hs==0 or#gH.hs>50 then return false,"size"end
for _,h in ipairs(gH.hs)do if not ao(h)then return false,"size"end end
return true
end,apply=function(A,lR)
local n=0
for _,h in ipairs(lR.hs or{})do if X.unmelt(A,h)then n=n+1 end end
T.dl.commit(A)return{unmelted=n}end}T.add_restorer("ops",function(A)if A==nil then return 0 end
local n=0
for _,W in pairs(A.walls or{})do
if W.dl then T.page_free(W.dl)end
if W.vtx then T.page_free(W.vtx)end
n=n+1
end
for _,F in pairs(A.frozen or{})do
for _,e in ipairs(F.objects)do
local o=e.o
if o~=nil and not T.col.is_dead(o)then
pcall(function()o.header.gfx.node.flags=e.flags
o.oCollisionDistance=e.dist
end)end
end
for _,page in ipairs(F.pages)do T.page_free(page)end
n=n+1
end
for _,F in pairs(A.melted or{})do
for _,fT in ipairs(F.holds)do
if OF.util.asks(OF.stretch,"drop_held")then OF.stretch.drop_held(fT)end
end
n=n+1
end
A.melted={}A.walls,A.frozen,A.damage,A.cover,A.drops={},{},{},nil,{}return n
end)U.wall_touch=function(x,y,z,r,skip)return X.wall_touch(x,y,z,r,skip)end
U.wall_head=function(h,points)return X.wall_head(h,points)end
U.wall_info=function(h)return X.wall_info(h)end
U.wall_list=function()return X.wall_list()end
U.paint_cover=function(iq)return X.paint_cover(iq)end
function U.ops_ready()return true
end
