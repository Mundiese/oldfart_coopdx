OF=OF or{}
OF.camohunt=OF.camohunt or{}
local G=OF.camohunt
G.W,G.H,G.D=96,180,18
G.DETAIL={fine=6,finest=4,normal=12,superfine=3,pixel=2}
G.LOD_SPACING=12
G.LOD_FAR=1500
G.LOAD_MOST=64
G.STRIP_MOST=32
local function dm(W,H,D)
return{
{key="front",n={0,0,1},r={1,0,0},u={0,1,0},lr=W,lu=H,c={0,H/2,D/2}},
{key="back",n={0,0,-1},r={-1,0,0},u={0,1,0},lr=W,lu=H,c={0,H/2,-D/2}},
{key="right",n={1,0,0},r={0,0,-1},u={0,1,0},lr=D,lu=H,c={W/2,H/2,0}},
{key="left",n={-1,0,0},r={0,0,1},u={0,1,0},lr=D,lu=H,c={-W/2,H/2,0}},
{key="top",n={0,1,0},r={1,0,0},u={0,0,-1},lr=W,lu=D,c={0,H,0}},
{key="bottom",n={0,-1,0},r={1,0,0},u={0,0,1},lr=W,lu=D,c={0,0,0}},
}
end
G.faces_of=dm
local dn={}
function G.mesh(S)
if dn[S]~=nil then return dn[S]end
local M={S=S,verts={},faces={},loads={},faceOf={},slot={},slotsOf={}}
for _,f in ipairs(dm(G.W,G.H,G.D))do
local b0=math.max(2,math.floor(f.lr/S+0.5)+1)
local rows=math.max(2,math.floor(f.lu/S+0.5)+1)
local sr,su=f.lr/(b0-1),f.lu/(rows-1)
local first=#M.verts
local mQ=f.c[1]-f.r[1]*f.lr/2-f.u[1]*f.lu/2
local mR=f.c[2]-f.r[2]*f.lr/2-f.u[2]*f.lu/2
local mS=f.c[3]-f.r[3]*f.lr/2-f.u[3]*f.lu/2
local face={key=f.key,first=first,cols=b0,rows=rows,f=f,sr=sr,su=su,
origin={mQ,mR,mS},index=#M.faces+1}
for j=0,rows-1 do
for i=0,b0-1 do
M.verts[#M.verts+1]={
mQ+f.r[1]*i*sr+f.u[1]*j*su,
mR+f.r[2]*i*sr+f.u[2]*j*su,
mS+f.r[3]*i*sr+f.u[3]*j*su,
}
M.faceOf[#M.verts]=face
end
end
M.faces[#M.faces+1]=face
local dp=math.max(1,math.ceil((b0-1)/(G.STRIP_MOST-1)))
for hv=0,dp-1 do
local mT=math.floor(hv*(b0-1)/dp+0.5)
local mU=math.floor((hv+1)*(b0-1)/dp+0.5)
local w=mU-mT+1
local base=#M.slot
for j=0,rows-1 do
for i=mT,mU do
local hw=first+j*b0+i+1
M.slot[#M.slot+1]=hw
local list=M.slotsOf[hw]
if list==nil then list={};M.slotsOf[hw]=list end
list[#list+1]=#M.slot-1
end
end
local per=math.max(2,math.floor(G.LOAD_MOST/w))
local j0=0
while j0<rows-1 do
local k=math.min(per,rows-j0)
M.loads[#M.loads+1]={first=base+j0*w,count=w*k,cols=w,k=k}
j0=j0+k-1
end
end
end
M.grid=#M.verts
M.count=#M.slot
M.triangles=0
for _,l in ipairs(M.loads)do M.triangles=M.triangles+2*(l.cols-1)*(l.k-1)end
dn[S]=M
return M
end
function G.load_triangles(ek,k)
local out={}
for j=0,k-2 do
for i=0,ek-2 do
local a=j*ek+i
local b,c,d=a+1,a+ek+1,a+ek
out[#out+1]={a,b,c}
out[#out+1]={a,c,d}
end
end
return out
end
local function hi(v)
return string.format("%.0f,%.0f,%.0f",math.floor(v[1]*4+0.5),math.floor(v[2]*4+0.5),
math.floor(v[3]*4+0.5))
end
function G.neighbours(M)
if M.nbr~=nil then return M.nbr end
local ff={}
local at={}
for hx=1,M.grid do
ff[hx]={}
local key=hi(M.verts[hx])
local list=at[key]
if list==nil then
list={}
at[key]=list
end
list[#list+1]=hx
end
for _,face in ipairs(M.faces)do
for j=0,face.rows-1 do
for i=0,face.cols-1 do
local fg=face.first+j*face.cols+i+1
local list=ff[fg]
if i>0 then list[#list+1]=fg-1 end
if i<face.cols-1 then list[#list+1]=fg+1 end
if j>0 then list[#list+1]=fg-face.cols end
if j<face.rows-1 then list[#list+1]=fg+face.cols end
end
end
end
for _,list in pairs(at)do
if#list>1 then
for _,a in ipairs(list)do
for _,b in ipairs(list)do
if a~=b then table.insert(ff[a],b)end
end
end
end
end
M.nbr=ff
return ff
end
function G.vertex_at(M,hj,x,y,z)
for _,face in ipairs(M.faces)do
if face.key==hj then
local f,o=face.f,face.origin
local mV,py,mW=x-o[1],y-o[2],z-o[3]
local i=math.floor((mV*f.r[1]+py*f.r[2]+mW*f.r[3])/face.sr+0.5)
local j=math.floor((mV*f.u[1]+py*f.u[2]+mW*f.u[3])/face.su+0.5)
i=math.max(0,math.min(face.cols-1,i))
j=math.max(0,math.min(face.rows-1,j))
return face.first+j*face.cols+i+1
end
end
return nil
end
function G.lod_map(M)
if M.lodMap~=nil then return M.lodMap end
local L=G.mesh(G.LOD_SPACING)
local map={}
for hy=1,L.grid do
local v=L.verts[hy]
map[hy]=G.vertex_at(M,L.faceOf[hy].key,v[1],v[2],v[3])or 1
end
M.lodMap=map
return map
end
function G.pack(r,g,b)
local function fX(v)return math.max(0,math.min(31,math.floor((v or 0)*31/255+0.5)))end
return fX(r)*1024+fX(g)*32+fX(b)
end
function G.unpack(c)
c=math.floor(c or 0)
local r5,p0,p1=c//1024,(c//32)%32,c%32
return r5*255//31,p0*255//31,p1*255//31
end
function G.distance(a,b)
local p2=math.abs(a//1024-b//1024)
local p3=math.abs((a//32)%32-(b//32)%32)
local p4=math.abs(a%32-b%32)
return math.max(p2,p3,p4)
end
function G.hsv(h,s,v)
h=(h%1)*6
local i=math.floor(h)
local f=h-i
local p,q,t=v*(1-s),v*(1-s*f),v*(1-s*(1-f))
local r,g,b
if i==0 then r,g,b=v,t,p
elseif i==1 then r,g,b=q,v,p
elseif i==2 then r,g,b=p,v,t
elseif i==3 then r,g,b=p,q,v
elseif i==4 then r,g,b=t,p,v
else r,g,b=v,p,q end
return r*255,g*255,b*255
end
function G.to_hsv(r,g,b)
r,g,b=r/255,g/255,b/255
local hk,p5=math.max(r,g,b),math.min(r,g,b)
local d=hk-p5
local h=0
if d>0 then
if hk==r then h=((g-b)/d)%6
elseif hk==g then h=(b-r)/d+2
else h=(r-g)/d+4 end
h=h/6
end
return h,hk>0 and d/hk or 0,hk
end
function G.blank(M)
local gF={}
for kx=1,M.grid do
local v=M.verts[kx]
local h=(math.floor(v[1]*7+v[2]*13+v[3]*29)*2654435761)%997
local jt=(h%9)-4
local base=226+math.floor((v[2]/G.H)*22)+jt
gF[kx]=G.pack(base,base,base+4)
end
return gF
end
local dq={}
function G.blank_of(M)
if dq[M.S]==nil then dq[M.S]=G.blank(M)end
return dq[M.S]
end
function G.brush(gG,M,x,y,z,a1,fh)
local changed={}
local mX=a1*a1
local ju=M.verts
for _,face in ipairs(M.faces)do
local f,o=face.f,face.origin
local px,py,pz=x-o[1],y-o[2],z-o[3]
local mY=px*f.n[1]+py*f.n[2]+pz*f.n[3]
if mY*mY<=mX then
local ar=px*f.r[1]+py*f.r[2]+pz*f.r[3]
local au=px*f.u[1]+py*f.u[2]+pz*f.u[3]
local p6=math.max(0,math.floor((ar-a1)/face.sr))
local p7=math.min(face.cols-1,math.ceil((ar+a1)/face.sr))
local p8=math.max(0,math.floor((au-a1)/face.su))
local p9=math.min(face.rows-1,math.ceil((au+a1)/face.su))
for j=p8,p9 do
local row=face.first+j*face.cols
for i=p6,p7 do
local gH=row+i+1
local v=ju[gH]
local dx,dy,dz=v[1]-x,v[2]-y,v[3]-z
if dx*dx+dy*dy+dz*dz<=mX and gG[gH]~=fh then
gG[gH]=fh
changed[#changed+1]=gH
end
end
end
end
end
return changed
end
G.FILL_TOLERANCE=3
function G.fill(el,M,start,fi,bp)
bp=bp or G.FILL_TOLERANCE
local from=el[start]
if from==nil or from==fi then return{}end
local mZ=G.neighbours(M)
local hz={[start]=true}
local c8={start}
local eo=1
local changed={}
while eo<=#c8 do
local ky=c8[eo]
eo=eo+1
changed[#changed+1]=ky
for _,n in ipairs(mZ[ky])do
if not hz[n]and G.distance(el[n],from)<=bp then
hz[n]=true
c8[#c8+1]=n
end
end
end
for _,m_ in ipairs(changed)do el[m_]=fi end
return changed
end
G.UNDO_MOST=24
function G.push_undo(b9,gI,hA)
local copy={}
for i=1,#gI do copy[i]=gI[i]end
if hA~=nil and OF.util.asks(OF.canvas,"snap_push")then
OF.canvas.snap_push(b9,hA,copy,G.UNDO_MOST)
return
end
b9[#b9+1]=copy
while#b9>G.UNDO_MOST do table.remove(b9,1)end
end
function G.pop_undo(c9)
local top=c9[#c9]
if top==nil then return nil end
c9[#c9]=nil
return top
end
local kz="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local fj={}
for i=1,64 do fj[kz:sub(i,i)]=i-1 end
local function digits(n,width)
local out={}
for k=width-1,0,-1 do
local d=(n//(64^k))%64
out[#out+1]=kz:sub(d+1,d+1)
end
return table.concat(out)
end
local function ao(text,at,width)
local n=0
for k=0,width-1 do
local d=fj[text:sub(at+k,at+k)]
if d==nil then return nil end
n=n*64+d
end
return math.floor(n)
end
G.PALETTE_MOST=4096
function G.encode(da,S,M)
M=M or G.mesh(S)
local gJ=G.blank_of(M)
local index,ah={},{}
local count={}
for i=1,#da do
local c=da[i]
if c~=gJ[i]then
if index[c]==nil then
ah[#ah+1]=c
index[c]=#ah
end
count[c]=(count[c]or 0)+1
end
end
if#ah>G.PALETTE_MOST-1 then
table.sort(ah,function(a,b)
if count[a]~=count[b]then return count[a]>count[b]end
return a<b
end)
local kept={}
for i=1,G.PALETTE_MOST-1 do kept[i]=ah[i]end
index={}
for i,c in ipairs(kept)do index[c]=i end
for _,c in ipairs(ah)do
if index[c]==nil then
local best,gK=1,math.huge
for i,k in ipairs(kept)do
local d=G.distance(c,k)
if d<gK then best,gK=i,d end
end
index[c]=best
end
end
ah=kept
end
local wide=#ah+1>64
local out={"C2",digits(S,1),digits(#ah,2)}
for _,c in ipairs(ah)do out[#out+1]=digits(c,3)end
local function kA(i)
local c=da[i]
if c==gJ[i]then return 0 end
return index[c]
end
local i=1
local n=#da
while i<=n do
local c=kA(i)
local run=1
while i+run<=n and run<64 and kA(i+run)==c do run=run+1 end
out[#out+1]=digits(c,wide and 2 or 1)
out[#out+1]=digits(run-1,1)
i=i+run
end
return table.concat(out)
end
function G.decode(text,M)
if type(text)~="string"or text:sub(1,2)~="C2"then return nil,"not a paint"end
local S=ao(text,3,1)
if S==nil or M==nil or S~=M.S then return nil,"another grid"end
local count=ao(text,4,2)
if count==nil then return nil,"a broken head"end
local bL={}
local at=6
for k=1,count do
bL[k]=ao(text,at,3)
if bL[k]==nil then return nil,"a broken palette"end
at=at+3
end
local jv=G.blank_of(M)
local wide=count+1>64
local db={}
while at<=#text do
local c=ao(text,at,wide and 2 or 1)
at=at+(wide and 2 or 1)
local run=ao(text,at,1)
at=at+1
if c==nil or run==nil or(c>0 and bL[c]==nil)then return nil,"a broken run"end
for _=0,run do
local i=#db+1
if i>M.grid then return nil,"too long"end
db[i]=c==0 and jv[i]or bL[c]
end
end
if#db~=M.grid then return nil,"too short"end
return db,S
end
G.PART=240
function G.parts(text)
local out={}
for i=1,#text,G.PART do out[#out+1]=text:sub(i,i+G.PART-1)end
return out
end
local function ae(a,b)return a.x*b.x+a.y*b.y+a.z*b.z end
local function cross(a,b)
return{x=a.y*b.z-a.z*b.y,y=a.z*b.x-a.x*b.z,z=a.x*b.y-a.y*b.x}
end
local function scale(a,k)return{x=a.x*k,y=a.y*k,z=a.z*k}end
local function add(a,b)return{x=a.x+b.x,y=a.y+b.y,z=a.z+b.z}end
local function sub(a,b)return{x=a.x-b.x,y=a.y-b.y,z=a.z-b.z}end
local function d3(a)return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z)end
local function U(a)
local l=d3(a)
if l<1e-6 then return nil end
return{x=a.x/l,y=a.y/l,z=a.z/l}
end
G.v={dot=ae,cross=cross,scale=scale,add=add,sub=sub,len=d3,unit=U}
local ep=0x8000/math.pi
function G.basis_of(gL,yaw,hB)
local k=1/ep
local hC,jw=math.sin((gL or 0)*k),math.cos((gL or 0)*k)
local hD,hE=math.sin((yaw or 0)*k),math.cos((yaw or 0)*k)
local sz,hF=math.sin((hB or 0)*k),math.cos((hB or 0)*k)
local s8={x=hE*hF+hC*hD*sz,y=jw*sz,z=-hD*hF+hC*hE*sz}
local s9={x=-hE*sz+hC*hD*hF,y=jw*hF,z=hD*sz+hC*hE*hF}
local td={x=jw*hD,y=-hC,z=jw*hE}
return s8,s9,td
end
function G.euler_of(qa,te,qb)
local lc=math.max(-1,math.min(1,-qb.y))
local jx=math.asin(lc)
local qc=math.sqrt(math.max(0,1-lc*lc))
local yaw,fY
if qc>1e-3 then
yaw=math.atan(qb.x,qb.z)
fY=math.atan(qa.y,te.y)
else
fY=0
yaw=math.atan(-qa.z,qa.x)
end
local function hG(a)return math.floor(a*ep+0.5)%0x10000 end
return hG(jx),hG(yaw),hG(fY)
end
function G.pose_from(x,y,z,jy,yaw,ld)
local tf,ti,tj=G.basis_of(jy,yaw,ld)
return{x=x,y=y,z=z,R=tf,U=ti,N=tj}
end
function G.to_local(cH,wx,wy,wz)
local dx,dy,dz=wx-cH.x,wy-cH.y,wz-cH.z
local qd,qe,qf=cH.R,cH.U,cH.N
return dx*qd.x+dy*qd.y+dz*qd.z,dx*qe.x+dy*qe.y+dz*qe.z,dx*qf.x+dy*qf.y+dz*qf.z
end
function G.dir_to_local(fZ,dx,dy,dz)
local qg,qh,qi=fZ.R,fZ.U,fZ.N
return dx*qg.x+dy*qg.y+dz*qg.z,dx*qh.x+dy*qh.y+dz*qh.z,dx*qi.x+dy*qi.y+dz*qi.z
end
function G.to_world(cI,le,lf,lg)
local qj,qk,ql=cI.R,cI.U,cI.N
return cI.x+qj.x*le+qk.x*lf+ql.x*lg,
cI.y+qj.y*le+qk.y*lf+ql.y*lg,
cI.z+qj.z*le+qk.z*lf+ql.z*lg
end
local jz,jA,lh,lj={},{},{},{}
local f_={{"left","right"},{"bottom","top"},{"back","front"}}
function G.ray_box(m0,m1,m2,dx,dy,dz,pad)
pad=pad or 0
local lo,hH,o,d=jz,jA,lh,lj
lo[1],lo[2],lo[3]=-G.W/2-pad,-pad,-G.D/2-pad
hH[1],hH[2],hH[3]=G.W/2+pad,G.H+pad,G.D/2+pad
o[1],o[2],o[3]=m0,m1,m2
d[1],d[2],d[3]=dx,dy,dz
local eq,er=-math.huge,math.huge
local dr,d4=nil,nil
for k=1,3 do
if math.abs(d[k])<1e-9 then
if o[k]<lo[k]or o[k]>hH[k]then return nil end
else
local t1,t2=(lo[k]-o[k])/d[k],(hH[k]-o[k])/d[k]
local fk=true
if t1>t2 then t1,t2,fk=t2,t1,false end
if t1>eq then
eq=t1
dr,d4=k,fk
end
if t2<er then er=t2 end
if eq>er then return nil end
end
end
if er<0 or dr==nil then return nil end
local t=math.max(0,eq)
local face=f_[dr][d4 and 1 or 2]
return t,face,m0+dx*t,m1+dy*t,m2+dz*t
end
function G.ray_body(hI,qm,qn,qo,dx,dy,dz,pad)
local qp,qq,qr=G.to_local(hI,qm,qn,qo)
local m3,m4,m5=G.dir_to_local(hI,dx,dy,dz)
return G.ray_box(qp,qq,qr,m3,m4,m5,pad)
end
G.WALK=32
G.ACCEL=4
G.JUMP=42
G.LONG_UP=26
G.LONG_PUSH=46
G.GRAVITY=3.2
G.FALL_MOST=70
G.TURN_SPEED=0.07
G.TILT_SPEED=0.05
G.STICK_GAP=1.5
G.FLOOR_LIMIT=-10500
G.CHARGE_TAP=6
G.CHARGE_FULL=27
G.LET_GO=3
G.CLING_DROP=12
G.CLING_HOLD=0.5
G.CLING_SAME=0.7
G.CLING_PUSH=6
local function aJ(v,axis,gM)
local c,s=math.cos(gM),math.sin(gM)
local d=ae(axis,v)
local x=cross(axis,v)
return{
x=v.x*c+x.x*s+axis.x*d*(1-c),
y=v.y*c+x.y*s+axis.y*d*(1-c),
z=v.z*c+x.z*s+axis.z*d*(1-c),
}
end
G.turn_about=aJ
local function X(f,n)
local p=U(sub(f,scale(n,ae(f,n))))
if p~=nil then return p end
local other=math.abs(n.y)<0.9 and{x=0,y=1,z=0}or{x=1,y=0,z=0}
return U(cross(n,other))
end
G.in_plane=X
function G.transfer(K,n2)
local n=K.n
local axis=cross(n,n2)
local f0=d3(axis)
local lk=ae(n,n2)
if f0>1e-5 then
K.f=aJ(K.f,scale(axis,1/f0),math.atan(f0,lk))
end
K.n=n2
K.f=X(K.f,n2)
end
function G.body_basis(n,f,hJ)
local c,s=math.cos(hJ),math.sin(hJ)
local sZ=U(add(scale(f,c),scale(n,s)))or n
local s1=U(sub(scale(n,c),scale(f,s)))or n
local tk=cross(sZ,s1)
return tk,sZ,s1
end
function G.body_origin(a,n,tl,hK)
local c,s=math.cos(hK),math.sin(hK)
return add(add(a,scale(n,(G.D/2)*c)),scale(tl,-(G.H/2)*(1-s)))
end
G.NO_STAND={[SURFACE_DEATH_PLANE or 0x0A]=true}
local function bq(m6,p,d)
local m7,qs,qt,qu,qv,qw,kind=m6(p.x,p.y,p.z,d.x,d.y,d.z)
if m7==nil then return nil end
if kind~=nil and G.NO_STAND[kind]then return nil,nil,true end
local n=U({x=qu,y=qv,z=qw})
if n==nil then return nil end
return{x=m7,y=qs,z=qt},n
end
local function a2(K,at,n)
G.transfer(K,n)
K.a=add(at,scale(n,G.STICK_GAP))
K.air=nil
if math.abs(n.y or 0)>=G.WALL_NY then K.spin=nil end
end
local function ad(K)
K.home={x=K.a.x,y=K.a.y,z=K.a.z}
K.homeN={x=K.n.x,y=K.n.y,z=K.n.z}
end
function G.kin_step(K,input,fl)
input=input or{}
if K.air~=nil then
K.air.y=math.max(-G.FALL_MOST,K.air.y-G.GRAVITY)
local at,n,ll=bq(fl,K.a,scale(K.air,1.2))
if at~=nil then
a2(K,at,n)
K.speed=0
return"land"
end
K.a=add(K.a,K.air)
if(ll or K.a.y<G.FLOOR_LIMIT)and K.home~=nil then
K.a={x=K.home.x,y=K.home.y,z=K.home.z}
K.n={x=K.homeN.x,y=K.homeN.y,z=K.homeN.z}
K.f=X(K.f,K.n)
K.air=nil
return"land"
end
return"fly"
end
if(input.turn or 0)~=0 or(input.tilt or 0)~=0 then
K.tiltTo,K.rollTo=nil,nil
if G.on_wall(K)then
K.spin=((K.spin or 0)+(input.turn or 0)*G.TURN_SPEED)%(2*math.pi)
end
K.f=X(aJ(K.f,K.n,(input.turn or 0)*G.TURN_SPEED),K.n)
K.tilt=math.max(0,math.min(math.pi/2,(K.tilt or 0)+(input.tilt or 0)*G.TILT_SPEED))
K.speed=0
return"still"
end
local ba=K.cling
if ba~=nil then
local f1=input.stick
local m8=f1~=nil and math.sqrt(f1.x*f1.x+f1.y*f1.y)or 0
if m8<G.CLING_HOLD or(f1.x*ba.sx+f1.y*ba.sy)<G.CLING_SAME*m8
or input.jump or input.letGo then
K.cling=nil
else
ba.frames=ba.frames+1
K.speed=0
if ba.frames<G.CLING_DROP then return"still"end
K.cling=nil
K.air=add(scale(K.n,G.LET_GO),scale(ba.dir,G.CLING_PUSH))
K.a=add(K.a,scale(K.n,4))
ad(K)
return"fall"
end
end
local move=input.move or{x=0,y=0,z=0}
local dir=U(sub(move,scale(K.n,ae(move,K.n))))
local fm=math.min(1,d3(move))
if input.letGo then
K.air=scale(K.n,G.LET_GO)
K.a=add(K.a,scale(K.n,4))
K.speed=0
ad(K)
return"jump"
end
if input.jump then
local es=dir~=nil and scale(dir,(K.speed or 0)+G.WALK*0.4*fm)or{x=0,y=0,z=0}
local up=G.JUMP
if input.long and dir~=nil and fm>=0.3 then
es=scale(dir,G.LONG_PUSH*fm)
up=G.LONG_UP
end
local share=input.jumpShare
if share~=nil then
share=math.max(0,math.min(1,share))
es=scale(es,share)
up=math.max(G.LET_GO,up*share)
end
K.air=add(scale(K.n,up),es)
K.a=add(K.a,scale(K.n,4))
ad(K)
return"jump"
end
if dir==nil or fm<0.08 then
K.speed=math.max(0,(K.speed or 0)-G.ACCEL*2)
if K.speed<=0 then return"still"end
dir=K.lastDir
if dir==nil then return"still"end
else
K.speed=math.min(G.WALK*fm,(K.speed or 0)+G.ACCEL)
K.lastDir=dir
end
local step=K.speed
local at,n=bq(fl,add(K.a,scale(K.n,12)),scale(dir,step+24))
if at~=nil and ae(n,K.n)<0.8 then
a2(K,at,n)
K.lastDir=X(dir,n)
return"wall"
end
local p=add(K.a,scale(dir,step))
at,n=bq(fl,add(p,scale(K.n,30)),scale(K.n,-70))
if at~=nil and ae(n,K.n)>0.2 then
a2(K,at,n)
return"drive"
end
at,n=G.round_the_edge(K,fl,p,dir,step)
if at~=nil then
a2(K,at,n)
K.lastDir=X(scale(K.n,-1),n)
G.cling_to(K,input,dir)
return"edge"
end
at,n=G.round_the_lip(K,fl,p,dir,step)
if at~=nil then
a2(K,at,n)
K.lastDir=X(dir,n)
G.cling_to(K,input,dir)
return"edge"
end
if math.abs(K.n.y or 0)<G.WALL_NY and(dir.y or 0)>0.3 then
K.speed=0
G.cling_to(K,input,dir,true)
return"still"
end
ad(K)
K.air=scale(dir,step)
K.a=p
return"fall"
end
function G.cling_to(K,input,dir,hl)
local f2=input~=nil and input.stick or nil
if f2==nil or dir==nil then return false end
if not hl and(K.n.y or 0)>=G.WALL_NY then return false end
local lm=math.sqrt(f2.x*f2.x+f2.y*f2.y)
if lm<G.CLING_HOLD then return false end
if K.cling~=nil then return true end
K.cling={sx=f2.x/lm,sy=f2.y/lm,frames=0,dir=dir}
return true
end
G.EDGE_DEPTHS={6,14,30}
function G.round_the_edge(K,m9,p,dir,step)
local jB=step+90
for _,jC in ipairs(G.EDGE_DEPTHS)do
local at,n=bq(m9,sub(p,scale(K.n,jC)),scale(dir,-jB))
if at~=nil and ae(n,K.n)<0.8 and ae(n,K.n)>-0.8 then return at,n end
end
return nil
end
G.LIP_RAYS=6
function G.round_the_lip(K,na,p,dir,step)
local from=add(p,scale(K.n,30))
local jD=60+step
for k=1,G.LIP_RAYS do
local a=(k/G.LIP_RAYS)*(math.pi/2)
local d=add(scale(K.n,-math.cos(a)),scale(dir,-math.sin(a)))
local at,n=bq(na,from,scale(d,jD))
if at~=nil and ae(n,K.n)>-0.5 and ae(n,K.n)<0.98 then return at,n end
end
return nil
end
G.WALL_NY=0.7
function G.on_wall(K)
return K~=nil and K.n~=nil and math.abs(K.n.y or 0)<G.WALL_NY
end
local hm={n=0}
local function same(a,b)
return a==b and math.type(a)==math.type(b)and(a~=0 or 1/a==1/b)
end
local br
function G.kin_pose(K)
local n,f,a=K.n,K.f,K.a
if n==nil or f==nil or a==nil then return br(K)end
local h=hm
if h.n>0 and h.basis==G.body_basis and h.origin==G.body_origin
and h.nT==n and h.fT==f and h.aT==a
and same(h[1],n.x)and same(h[2],n.y)and same(h[3],n.z)
and same(h[4],f.x)and same(h[5],f.y)and same(h[6],f.z)
and same(h[7],a.x)and same(h[8],a.y)and same(h[9],a.z)
and same(h[10],K.tilt)and same(h[11],K.spin)and same(h[12],K.roll)
and same(h[13],G.D)and same(h[14],G.H)and same(h[15],G.WALL_NY)then
return h.pose
end
local hL=br(K)
h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8],h[9]=n.x,n.y,n.z,f.x,f.y,f.z,a.x,a.y,a.z
h[10],h[11],h[12],h[13],h[14],h[15]=K.tilt,K.spin,K.roll,G.D,G.H,G.WALL_NY
h.basis,h.origin,h.pose,h.n=G.body_basis,G.body_origin,hL,1
h.nT,h.fT,h.aT=n,f,a
return hL
end
br=function(K)
local n,f,et=K.n,K.f,K.tilt or 0
if n~=nil and math.abs(n.y or 0)<G.WALL_NY then
et=0
f=X({x=0,y=1,z=0},n)or f
if(K.spin or 0)~=0 then f=X(aJ(f,n,K.spin),n)or f end
elseif n~=nil and(n.y or 0)<=-G.WALL_NY then
et=0
end
local pW,nb,tm=G.body_basis(n,f,et)
local f3=K.roll or 0
if f3~=0 then
local c,s=math.cos(f3),math.sin(f3)
pW,nb=add(scale(pW,c),scale(nb,s)),sub(scale(nb,c),scale(pW,s))
end
local o=G.body_origin(K.a,n,nb,et)
return{x=o.x,y=o.y,z=o.z,R=pW,U=nb,N=tm}
end
local aa="a seeker"
local aq="a hider"
local function N()return aa end
local function J()return aq end
local bb="ofChPose"
G.PACKET_PAINT,G.PACKET_ASK,G.PACKET_HIT="chpaint","chpaintask","chhit"
G.PACKET_SHOT="chshot"
G.PACKET_SEE,G.PACKET_TAUNT_ASK,G.PACKET_TAUNT="chsee","chtauntask","chtaunt"
G.MODEL="of_ch_body_geo"
G.LIST_HEAD,G.LIST_TAIL_AT,G.LIST_TAIL=5,12,3
G.FOG_HEAD,G.FOG_TAIL=5,4
G.FOG={key=nil,queue=nil,at=1,tally={},total=0,value=nil,done=false,ver=0}
G.SHOTS=6
G.SHOT_BACK=75
G.SHOT_GAP=10
G.SHOT_RANGE=8000
G.PICK_RANGE=24000
G.HIT_SLACK=30
G.COPY_TIE=60
G.BRUSHES={1,2,4,8,14,24,40}
G.BRUSH_START=5
G.RECENT=8
G.SHOT_BUDGETS={six=6,three=3}
G.EMPTY_HOLD=60
G.REVEAL_FRAMES=15*30
G.REVEAL_TINT={red={255,40,40},blue={50,120,255},copy={255,190,40}}
G.REVEAL_MIX=0.6
G.BRAVE_EVERY=30
G.BRAVE_RANGE=3000
G.BRAVE_CONE=0.77
G.BRAVE_STILL=40
G.BRAVE_SLACK=30
G.BRAVE_FAR=1000
G.TAUNT_GAP=8*30
G.TAUNT_POINTS=3
G.TAUNT_NEAR=2500
G.TAUNT_SHOW=45
G.TAUNT_SELF=90
function G.taunt_sound()return SOUND_OBJ_UKIKI_CHATTER_SHORT or SOUND_GENERAL_BOING1 or 0 end
function G.taunt_noise(x,y,z)
local sound=G.taunt_sound()
if sound==nil or sound==0 or not OF.gamemodes.hears_round()then return false end
if x==nil or OF.slots==nil or id_bhvSoundSpawner==nil then
OF.gamemodes.round_sound(sound)
return true
end
local o=OF.slots.spawn_non_sync(id_bhvSoundSpawner,E_MODEL_NONE,x,y,z,
function(nc)nc.oSoundEffectUnkF4=sound end)
if o==nil then OF.gamemodes.round_sound(sound)end
G.tauntHeard=(G.tauntHeard or 0)+1
return true
end
G.SPAWN_PER_FRAME=2
G.SHOT_GAPS={two=60,one=30,quick=10}
G.FORCE_TAUNTS={sixty=60,fortyfive=45,ninety=90}
G.REVEALS={fifteen=15,six=6,thirty=30}
G.DECOY_COUNTS={two=2,one=1,off=0}
G.DECOY_GAP=5*30
G.FORCE_STAGGER=2
G.DECOY_POP=9
G.LOOK_OWNER="camohunt"
G.DECOY_KEY="ofChDecoy"
G.PACKET_LIKE="chlike"
G.PACKET_FOUND="chfound"
G.PACKET_HIT_OK="chhitok"
G.HIT_WAIT=3*30
G.FIND_POINTS=10
G.LIKE_REACH=110
local function aC(key)
if OF.gamemodes==nil or OF.gamemodes.option_now==nil then return nil end
return OF.gamemodes.option_now(key)
end
G.option=aC
function G.detail()return G.DETAIL.fine end
function G.detail_known(S)
for _,v in pairs(G.DETAIL)do if v==S then return true end end
return false
end
function G.shots_rule()
local k=aC("shots")or"six"
if k~="refill"and G.SHOT_BUDGETS[k]==nil then k="six"end
return k
end
function G.budget()return G.shots_rule()~="refill"end
function G.shots_start()return G.SHOT_BUDGETS[G.shots_rule()]or G.SHOTS end
function G.brave_on()return(aC("brave")or"on")~="off"end
function G.taunt_rule()
local k=aC("taunts")or"points"
if k~="on"and k~="off"then k="points"end
return k
end
function G.shot_gap()return G.SHOT_GAPS[aC("shotgap")or"two"]or G.SHOT_GAPS.two end
function G.force_every()
local k=aC("forcetaunt")or"sixty"
if k=="off"then return nil end
return G.FORCE_TAUNTS[k]or G.FORCE_TAUNTS.sixty
end
function G.reveal_frames()return(G.REVEALS[aC("reveal")or"fifteen"]or 15)*30 end
function G.decoy_most()
local n=G.DECOY_COUNTS[aC("decoys")or"two"]
if n==nil then n=2 end
return n
end
local S={}
G.S=S
function G.clings(K)
return K~=nil and K.air==nil and K.n~=nil and(K.n.y or 0)<G.WALL_NY
end
function G.charge_step(K,input,ln,hn)
local A=A_BUTTON or 0x8000
local lp=OF.util.has_flag(ln or 0,A)
if S.charge==nil then
if not OF.util.has_flag(hn or 0,A)then return nil end
if not G.clings(K)then
input.jump=true
return nil
end
input.jump,input.long=false,false
S.charge=0
end
if not G.clings(K)then
S.charge=nil
return nil
end
input.jump,input.long=false,false
if lp then
S.charge=math.min(G.CHARGE_FULL,S.charge+1)
return G.charge_share()
end
local frames=S.charge
S.charge=nil
if frames<G.CHARGE_TAP then
input.letGo=true
else
input.jump=true
input.jumpShare=(frames-G.CHARGE_TAP)/math.max(1,G.CHARGE_FULL-G.CHARGE_TAP)
end
return nil
end
function G.charge_share()
local f=S.charge
if f==nil or f<G.CHARGE_TAP then return nil end
return math.max(0,math.min(1,(f-G.CHARGE_TAP)/math.max(1,G.CHARGE_FULL-G.CHARGE_TAP)))
end
local function av()
S.frame=0
S.ammo=G.SHOTS
S.ammoAt=0
S.lastShot=-100
S.shotN=0
S.hitMark=-100
S.hitAsk=nil
S.missMark=-100
S.painting=false
S.yLatch=false
S.wheel=false
S.brush=G.BRUSH_START
S.colour=G.pack(120,120,120)
S.recent={}
S.cursor=nil
S.stroke=false
S.undo={}
S.redo={}
S.paint=nil
S.paintSeq=0
S.paintDirty=false
S.hue,S.sat,S.val=0,0,0.5
S.wheelAt={0,0}
S.mouseWas=0
S.mouseAt=nil
S.sampleFlash=-100
S.sampleAt=nil
S.tracers={}
S.shotSeen={}
S.K=nil
S.moved=-100
S.toldStart=false
S.seekerWas=false
S.refundMark=-100
S.foundAt=nil
S.reveal=0
S.revealArgs=nil
S.revealAt=nil
S.revealSeen=nil
S.emptyFor=0
S.hostBrave={}
S.hostTaunt={}
S.hostFound={}
S.tauntAt=-10000
S.tauntN=0
S.taunts={}
S.tauntSeen={}
S.tauntSelfAt=nil
S.charge=nil
S.scoreWas=nil
S.scoreAt=-100
S.scoreGain=0
S.look=nil
S.lookEnded=-100
S.decoys={}
S.decoyAt=-10000
S.decoyText=""
S.huntAt=nil
S.forceRound=0
S.forceQueue={}
S.earlyMark=-100
S.readyMark=-100
S.liked=nil
S.likeMark=-100
S.hostLikes={}
S.hostLiked={}
S.fireHeld=false
S.trail={}
S.killCam=nil
end
av()
local bs,aT={},0
local function jE(text)
text=tostring(text or"")
local hM=bs[text]
if hM~=nil then return hM end
local out={}
for w in text:gmatch("%S+")do out[#out+1]=w end
if aT>=128 then bs,aT={},0 end
bs[text],aT=out,aT+1
return out
end
local function a3(v,d)
local n=tonumber(v)
if n==nil then return d end
return n
end
local function aK()
local nd=gNetworkPlayers[0]
return nd~=nil and nd.globalIndex or 0
end
local function am(i)
local ne=gNetworkPlayers[i]
return ne~=nil and ne.globalIndex or-1
end
local function ag(name)
local fn=_G[name]
if type(fn)=="function"then return fn end
return nil
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
function G.running()
if OF.gamemodes==nil or OF.gamemodes.current==nil then return false end
local kB=OF.gamemodes.current()
return kB~=nil and kB.key=="camohunt"and OF.gamemodes.is_running()
end
function G.paint_left()
if OF.util.asks(OF.hunt,"head_start_left")then return OF.hunt.head_start_left()end
return 0
end
function G.has_body(ca)
if not G.running()then return false end
local jF,me=gNetworkPlayers[ca],gNetworkPlayers[0]
if jF==nil or not jF.connected or me==nil then return false end
if jF.currLevelNum~=me.currLevelNum or jF.currAreaIndex~=me.currAreaIndex then return false end
return OF.gamemodes.role(ca)==J()
end
function G.pose_of(eu)
local row=gPlayerSyncTable[eu]
local w=jE(row~=nil and row[bb]or nil)
if#w<2 then return nil end
local found=nil
if w[5]~=nil and w[5]~="-"then
local f={}
for n in w[5]:gmatch("[^,]+")do f[#f+1]=tonumber(n)end
if#f==8 then found=f end
end
local ev=nil
if w[6]~=nil and w[6]~="-"then
ev={}
for g,n in w[6]:gmatch("(%d+):(%d+)")do ev[tonumber(g)]=tonumber(n)end
end
local detail=a3(w[2],G.DETAIL.fine)
if not G.detail_known(detail)then detail=G.DETAIL.fine end
return{seq=a3(w[1],0),detail=detail,ammo=a3(w[3],-1),
reveal=a3(w[4],0),found=found,likes=ev}
end
local function ew()
if not G.budget()then return-1 end
if OF.gamemodes==nil or OF.gamemodes.role(0)~=aa then return-1 end
return S.ammo
end
local function ex()
local keys={}
for qx in pairs(S.hostLikes)do keys[#keys+1]=qx end
if#keys==0 then return"-"end
table.sort(keys)
local out={}
for _,nf in ipairs(keys)do out[#out+1]=string.format("%.0f:%.0f",nf,S.hostLikes[nf])end
return table.concat(out,",")
end
local function ab()
local text=string.format("%.0f %.0f %.0f %.0f %s %s",S.paintSeq,G.detail(),ew(),S.reveal or 0,
S.foundAt or"-",ex())
local row=gPlayerSyncTable[0]
if row~=nil and row[bb]~=text then OF.util.publish_row(0,bb,text)end
end
G.publish_pose=ab
function G.found_pose(ey)
local p=G.pose_of(ey)
local f=p~=nil and p.found or nil
local me=gNetworkPlayers[0]
if f==nil or me==nil or f[7]~=me.currLevelNum or f[8]~=me.currAreaIndex then return nil end
return G.pose_from(f[1],f[2],f[3],f[4],f[5],f[6])
end
function G.found_text(f4)
local me=gNetworkPlayers[0]
if f4==nil or me==nil then return nil end
local jG,yaw,lq=G.euler_of(f4.R,f4.U,f4.N)
return string.format("%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f",f4.x,f4.y,f4.z,jG,yaw,lq,
me.currLevelNum or 0,me.currAreaIndex or 0)
end
function G.reveal_stamp()
return(OF.packet_round()%1000000)+1
end
function G.reveal_on()
if not G.running()then return false end
if OF.util.is_host()then return S.revealArgs~=nil end
local cU=OF.util.local_from_global(0)
local p=cU~=nil and G.pose_of(cU)or nil
return p~=nil and p.reveal~=0 and p.reveal==G.reveal_stamp()
end
local dt={}
function G.world_pose(aL)
if aL==0 and S.K~=nil then return G.kin_pose(S.K)end
local m=gMarioStates[aL]
if m==nil or m.pos==nil then return nil end
local a=m.faceAngle
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local lr,lt,lu=a.x or 0,a.y or 0,a.z or 0
local aj=dt[aL]
if aj~=nil and aj[1]==x and aj[2]==y and aj[3]==z and aj[4]==lr
and aj[5]==lt and aj[6]==lu then
return aj[7]
end
local hN=G.pose_from(x,y,z,lr,lt,lu)
if aj==nil then aj={};dt[aL]=aj end
aj[1],aj[2],aj[3],aj[4],aj[5],aj[6],aj[7]=x,y,z,lr,lt,lu,hN
return hN
end
G.ACT_BODY=at_load("allocate_shared_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INVULNERABLE or 0)
|(ACT_FLAG_INTANGIBLE or 0))
function G.ray(qy,qz,qA,dx,dy,dz)
if ag("collision_find_surface_on_ray")==nil then return nil end
local bd=collision_find_surface_on_ray(qy,qz,qA,dx,dy,dz)
if bd==nil or bd.surface==nil or bd.surface.normal==nil then return nil end
local n=bd.surface.normal
return bd.hitPos.x,bd.hitPos.y,bd.hitPos.z,n.x,n.y,n.z,bd.surface.type,bd.surface.object
end
function G.move_vector(hO,hP)
local sx,sy=(hO or 0)/64,(hP or 0)/64
if math.abs(sx)<0.1 then sx=0 end
if math.abs(sy)<0.1 then sy=0 end
if sx==0 and sy==0 then return{x=0,y=0,z=0}end
local cb=gLakituState
local F={x=0,y=0,z=1}
if cb~=nil and cb.pos~=nil and cb.focus~=nil then
F=U({x=cb.focus.x-cb.pos.x,y=cb.focus.y-cb.pos.y,z=cb.focus.z-cb.pos.z})or F
end
local f5=U({x=F.x,y=0,z=F.z})or{x=0,y=0,z=1}
local gN={x=-f5.z,y=0,z=f5.x}
local up=U(cross(gN,F))or{x=0,y=1,z=0}
if up.y<0 then up=scale(up,-1)end
local f6=U(add(F,up))or f5
local v=add(scale(gN,sx),scale(f6,sy))
local ng=math.min(1,math.sqrt(sx*sx+sy*sy))
local u=U(v)
if u==nil then return{x=0,y=0,z=0}end
return scale(u,ng)
end
function G.body_to_mario(m)
local K=S.K
if K==nil or m==nil then return end
local p=G.kin_pose(K)
m.pos.x,m.pos.y,m.pos.z=p.x,p.y,p.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
local jH,yaw,lv=G.euler_of(p.R,p.U,p.N)
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=jH,yaw,lv
m.health=0x880
end
function G.enter_body(m)
if m==nil or G.ACT_BODY==nil then return false end
local K={tilt=math.pi/2,speed=0}
local jI,qB,qC,qD,qE,qF,kind=G.ray(m.pos.x,m.pos.y+60,m.pos.z,0,-400,0)
if jI~=nil and kind~=nil and G.NO_STAND[kind]then return false end
if jI==nil then
local qG,_,_,_,_,_,gO=G.ray(m.pos.x,m.pos.y,m.pos.z,0,-20000,0)
if qG==nil or(gO~=nil and G.NO_STAND[gO])then return false end
end
if jI~=nil then
K.a={x=jI,y=qB+G.STICK_GAP,z=qC}
K.n=U({x=qD,y=qE,z=qF})or{x=0,y=1,z=0}
else
K.a={x=m.pos.x,y=m.pos.y,z=m.pos.z}
K.n={x=0,y=1,z=0}
end
local yaw=(m.faceAngle.y or 0)/ep
K.f=X({x=math.sin(yaw),y=0,z=math.cos(yaw)},K.n)
ad(K)
S.K=K
OF.util.optional("set_mario_action",nil,m,G.ACT_BODY,0)
G.body_to_mario(m)
return true
end
function G.leave_body(m)
local K=S.K
S.K=nil
if m==nil then return false end
if K~=nil then
local out=add(K.a,scale(K.n,40))
m.pos.x,m.pos.y,m.pos.z=out.x,out.y-(K.n.y<-0.5 and 160 or 0),out.z
end
m.faceAngle.x,m.faceAngle.z=0,0
if G.ACT_BODY~=nil and OF.act.of(m)==G.ACT_BODY then
OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL or 0x0100088C,0)
end
return true
end
function G.drive(m)
local K=S.K
if K==nil then return nil end
local c=m.controller
local du,dv=c~=nil and c.stickX or 0,c~=nil and c.stickY or 0
local dw=c~=nil and(c.buttonDown or 0)or 0
local aO=c~=nil and(c.buttonPressed or 0)or 0
local input={}
local dA=S.painting or G.reveal_on()or S.look~=nil or S.frame-S.lookEnded<2
local turning=OF.util.has_flag(dw,L_TRIG or 0x0020)
if c~=nil and turning then OF.input.take(m,L_TRIG or 0x0020)end
if dA then
input.move={x=0,y=0,z=0}
elseif turning then
local tx,ty=du/64,dv/64
if math.abs(tx)<0.15 then tx=0 end
if math.abs(ty)<0.15 then ty=0 end
input.turn,input.tilt=-tx,ty
local cJ=0
if OF.util.has_flag(dw,L_CBUTTONS or 0x0002)then cJ=cJ-1 end
if OF.util.has_flag(dw,R_CBUTTONS or 0x0001)then cJ=cJ+1 end
if cJ~=0 then
K.roll=math.max(-math.pi/2,math.min(math.pi/2,(K.roll or 0)+cJ*G.TILT_SPEED))
end
if c~=nil then
OF.input.take(m,L_CBUTTONS or 0x0002)
OF.input.take(m,R_CBUTTONS or 0x0001)
end
if OF.util.has_flag(aO,X_BUTTON or 0x0040)then
G.stand_to(K,math.pi/2)
aO=aO&~(X_BUTTON or 0x0040)
end
else
input.move=G.move_vector(du,dv)
input.stick={x=du/64,y=dv/64}
input.jump=OF.util.has_flag(aO,A_BUTTON or 0x8000)
input.long=input.jump and OF.util.has_flag(dw,Z_TRIG or 0x2000)
G.charge_step(K,input,dw,aO)
end
if dA or turning then S.charge=nil end
if not dA and OF.util.has_flag(aO,X_BUTTON or 0x0040)then
G.x_press(K)
end
G.ease_stance(K)
local what=G.kin_step(K,input,G.ray)
if what=="drive"or what=="wall"or what=="edge"or what=="fly"then S.moved=S.frame end
G.body_to_mario(m)
return what
end
function G.stand_to(K,lw)
K.tiltTo,K.rollTo=lw,0
end
function G.x_press(K)
local square=(K.tiltTo or K.tilt or 0)>math.pi/2-0.05 and math.abs(K.rollTo or K.roll or 0)<0.05
G.stand_to(K,square and 0 or math.pi/2)
return not square
end
G.STANCE_EASE=0.3
function G.ease_stance(K)
if K.tiltTo==nil then return false end
local t,r=K.tilt or 0,K.roll or 0
t=t+(K.tiltTo-t)*G.STANCE_EASE
r=r+((K.rollTo or 0)-r)*G.STANCE_EASE
if math.abs(K.tiltTo-t)<0.01 and math.abs((K.rollTo or 0)-r)<0.01 then
t,r=K.tiltTo,K.rollTo or 0
K.tiltTo,K.rollTo=nil,nil
end
K.tilt,K.roll=t,r
return true
end
local function dB(m)
if m==nil then return 0 end
if m.playerIndex==0 then G.drive(m)end
return 0
end
G.act_body=dB
if G.ACT_BODY~=nil then
at_load("hook_mario_action",G.ACT_BODY,{every_frame=dB})
end
function G.geometry_allowed(m)
if m==nil or G.ACT_BODY==nil then return nil end
if OF.act.of(m)==G.ACT_BODY then return false end
if G.ACT_CLIMB~=nil and OF.act.of(m)==G.ACT_CLIMB then return false end
return nil
end
OF.gamemodes.hook("camohunt",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)
local T={}
local aU={}
local bf={}
local bM=nil
G.bodies=T
local function model()
if bM~=nil then return bM end
if not OF.util.optional("mod_file_exists",false,"actors/"..G.MODEL..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,G.MODEL)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
bM=id
return id
end
local function dC(name,count)
if ag("vtx_get_from_name")==nil or ag("vtx_create")==nil then return nil end
local found,have=vtx_get_from_name(name)
if found~=nil then
if have~=count and ag("vtx_resize")~=nil then vtx_resize(found,count)end
return found
end
local budget=OF.terrain~=nil and OF.terrain.budget or nil
if budget~=nil and not budget.take("camo","vtx",1)then return nil end
return vtx_create(name,count)
end
local function dD(name,length)
if ag("gfx_get_from_name")==nil or ag("gfx_create")==nil then return nil end
local found,have=gfx_get_from_name(name)
if found~=nil then
if have~=length and ag("gfx_resize")~=nil then gfx_resize(found,length)end
return found
end
local budget=OF.terrain~=nil and OF.terrain.budget or nil
if budget~=nil and not budget.take("camo","dl",1)then return nil end
return gfx_create(name,length)
end
local function f7(key,ez)
if bf[key]~=nil then return bf[key]end
local length=(#ez+1)//2+1
local d5=dD("of_ch_tri_"..key,length)
if d5==nil then return nil end
local at=0
for k=1,#ez,2 do
local a,c=ez[k],ez[k+1]
if c~=nil then
gfx_set_command(gfx_get_command(d5,at),"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",
a[1],a[2],a[3],0,c[1],c[2],c[3],0)
else
gfx_set_command(gfx_get_command(d5,at),"gsSP1Triangle(%i, %i, %i, %i)",a[1],a[2],a[3],0)
end
at=at+1
end
gfx_set_command(gfx_get_command(d5,at),"gsSPEndDisplayList()")
bf[key]=d5
return d5
end
local function cc(name,M,nh)
local template=OF.util.optional("gfx_get_from_name",nil,"of_ch_body_dl")
if template==nil then return nil end
local length=G.LIST_HEAD+G.FOG_HEAD+2*#M.loads+G.FOG_TAIL+G.LIST_TAIL+1
local cV=dD(name,length)
if cV==nil then return nil end
gfx_copy(cV,template,G.LIST_HEAD)
local at=G.LIST_HEAD+G.FOG_HEAD
for _,l in ipairs(M.loads)do
local hQ=f7(l.cols.."_"..l.k,G.load_triangles(l.cols,l.k))
if hQ==nil then return nil end
gfx_set_command(gfx_get_command(cV,at),"gsSPVertex(%v, %i, 0)",vtx_get_vertex(nh,l.first),l.count)
gfx_set_command(gfx_get_command(cV,at+1),"gsSPDisplayList(%g)",hQ)
at=at+2
end
local fo=at
at=at+G.FOG_TAIL
gfx_copy(gfx_get_command(cV,at),gfx_get_command(template,G.LIST_TAIL_AT),G.LIST_TAIL)
at=at+G.LIST_TAIL
gfx_set_command(gfx_get_command(cV,at),"gsSPEndDisplayList()")
G.fog_words(cV,fo,G.FOG.value)
return cV,fo
end
local hR=0x00552078
local hS=0xC8112078
function G.fog_words(kC,a4,dE)
if kC==nil or a4==nil or ag("gfx_get_command")==nil then return false end
local function at(i)return gfx_get_command(kC,i)end
local cK=G.LIST_HEAD
if dE==nil then
for i=0,G.FOG_HEAD-1 do gfx_set_command(at(cK+i),"gsDPPipeSync()")end
for i=0,G.FOG_TAIL-1 do gfx_set_command(at(a4+i),"gsDPPipeSync()")end
return true
end
gfx_set_command(at(cK),"gsSPSetOtherMode(%i, %i, %i, %i)",0xE3,20,2,0x00100000)
gfx_set_command(at(cK+1),"gsSPSetOtherMode(%i, %i, %i, %i)",0xE2,3,29,hS)
gfx_set_command(at(cK+2),"gsDPSetFogColor(%i, %i, %i, %i)",dE.r,dE.g,dE.b,dE.a)
gfx_set_command(at(cK+3),"gsSPFogFactor(%i, %i)",dE.mul,dE.off)
gfx_set_command(at(cK+4),"gsSPGeometryMode(%i, %i)",0,0x00010000)
gfx_set_command(at(a4),"gsDPPipeSync()")
gfx_set_command(at(a4+1),"gsSPSetOtherMode(%i, %i, %i, %i)",0xE3,20,2,0)
gfx_set_command(at(a4+2),"gsSPSetOtherMode(%i, %i, %i, %i)",0xE2,3,29,hR)
gfx_set_command(at(a4+3),"gsSPGeometryMode(%i, %i)",0x00010000,0)
return true
end
function G.refog(cd)
if cd==nil or cd.fogVer==G.FOG.ver then return false end
cd.fogVer=G.FOG.ver
if cd.gfx~=nil then G.fog_words(cd.gfx,cd.gfxTail,G.FOG.value)end
if cd.lodGfx~=nil then G.fog_words(cd.lodGfx,cd.lodTail,G.FOG.value)end
return true
end
local function put(ni,index,v,c)
local out=vtx_get_vertex(ni,index)
if out==nil then return end
out.x,out.y,out.z=v[1],v[2],v[3]
out.flag=0
out.tu,out.tv=0,0
local r,g,b=G.unpack(c)
out.r,out.g,out.b,out.a=r,g,b,255
end
local function ce(nj,index,c)
local out=vtx_get_vertex(nj,index)
if out==nil then return end
local r,g,b=G.unpack(c)
out.r,out.g,out.b=r,g,b
end
function G.square_on(c,k)
if c==nil or k==nil or k<=0 then return c end
return G.lit_paint(c,1/k)
end
function G.lit_paint(c,k)
if c==nil or k==nil or k==1 then return c end
local r,g,b=G.unpack(c)
return G.pack(math.min(255,r*k),math.min(255,g*k),math.min(255,b*k))
end
local function cf(nl,M,nm)
local K=nl.faceK
if K==nil then return 1 end
local f=M.faceOf[nm]
return f~=nil and K[f.index]or 1
end
function G.shade(hT,c)
local to=hT~=nil and G.REVEAL_TINT[hT]or nil
if to==nil or c==nil then return c end
local r,g,b=G.unpack(c)
local k=G.REVEAL_MIX
return G.pack(math.floor(r+(to[1]-r)*k+0.5),math.floor(g+(to[2]-g)*k+0.5),
math.floor(b+(to[3]-b)*k+0.5))
end
local function ak(bt)
local M=bt.M
if bt.vtx==nil then return end
bt.stale=nil
local hU=bt.tint
for gP=1,M.grid do
local c=G.lit_paint(G.shade(hU,bt.paint[gP]),cf(bt,M,gP))
for _,at in ipairs(M.slotsOf[gP])do put(bt.vtx,at,M.verts[gP],c)end
end
if bt.lodVtx~=nil then
local L=G.mesh(G.LOD_SPACING)
local map=G.lod_map(M)
for gQ=1,L.grid do
local c=G.lit_paint(G.shade(hU,bt.paint[map[gQ]]),cf(bt,L,gQ))
for _,at in ipairs(L.slotsOf[gQ])do put(bt.lodVtx,at,L.verts[gQ],c)end
end
end
end
G.write_all=ak
local function c3(aH,changed)
if aH.vtx==nil then return end
local M=aH.M
for _,hV in ipairs(changed)do
local c=G.lit_paint(aH.paint[hV],cf(aH,M,hV))
for _,at in ipairs(M.slotsOf[hV])do ce(aH.vtx,at,c)end
end
if aH.lodVtx~=nil then
local map=G.lod_map(aH.M)
local L=G.mesh(G.LOD_SPACING)
aH.lodBack=aH.lodBack or{}
if aH.lodBackOf~=map then
for k,lA in ipairs(map)do aH.lodBack[lA]=k end
aH.lodBackOf=map
end
for _,kD in ipairs(changed)do
local k=aH.lodBack[kD]
if k~=nil then
local c=G.lit_paint(aH.paint[kD],cf(aH,L,k))
for _,at in ipairs(L.slotsOf[k])do ce(aH.lodVtx,at,c)end
end
end
end
end
local function prepare(ax)
local M=ax.M
ax.vtx=dC("of_ch_vx_"..ax.gi,M.count)
if ax.vtx==nil then return false end
ax.gfx,ax.gfxTail=cc("of_ch_dl_"..ax.gi,M,ax.vtx)
if M.S~=G.LOD_SPACING then
local L=G.mesh(G.LOD_SPACING)
ax.lodVtx=dC("of_ch_lx_"..ax.gi,L.count)
if ax.lodVtx~=nil then ax.lodGfx,ax.lodTail=cc("of_ch_ld_"..ax.gi,L,ax.lodVtx)end
end
ax.fogVer=G.FOG.ver
ak(ax)
return ax.gfx~=nil
end
local function b1(o)
local fp=aU[o]
if fp==nil or fp.gfx==nil then return nil end
local kE=fp.gfx
if fp.lodGfx~=nil and gLakituState~=nil and gLakituState.pos~=nil then
local dx,dy,dz=gLakituState.pos.x-o.oPosX,gLakituState.pos.y-o.oPosY,gLakituState.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz>G.LOD_FAR*G.LOD_FAR then kE=fp.lodGfx end
end
return kE
end
OF.stretch=OF.stretch or{}
OF.stretch.handBy=OF.stretch.handBy or{}
OF.stretch.handBy[0x48]=b1
function geo_camohunt_body(dF,hu)
if dF==nil or dF.next==nil then return end
if dF.next.type~=(GRAPH_NODE_TYPE_DISPLAY_LIST or 0x01B)then return end
local S=OF.stretch
if S~=nil and S.geo_hand_over~=nil then S.geo_hand_over(dF,S.MARK_CAMO or 0x48,b1)end
local o=ag("geo_get_current_object")and geo_get_current_object()or nil
local kF=o~=nil and b1(o)or nil
if kF==nil then return end
local fq=cast_graph_node(dF.next)
if fq~=nil then fq.displayList=kF end
end
OF.publish_geo("geo_camohunt_body",geo_camohunt_body)
local function fs(o)
o.oFlags=OF.util.add_flag(o.oFlags or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0x8)
o.oDrawingDistance=20000
end
local function ft(o)end
G.BODY_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,fs,ft,"of camo body")
function G.on_object_unload(o)
if o==nil then return end
local fu=aU[o]
if fu==nil then return end
aU[o]=nil
if fu.obj==o then fu.obj,fu.vtx,fu.h=nil,nil,nil end
end
function G.obj_of(bu)
if bu==nil or bu.obj==nil then return nil end
if bu.h~=nil and OF.util.handle_alive(bu.h)then return bu.obj end
if aU[bu.obj]==bu then aU[bu.obj]=nil end
bu.obj,bu.vtx,bu.h=nil,nil,nil
return nil
end
OF.gamemodes.hook("camohunt",HOOK_ON_OBJECT_UNLOAD,function(o)G.on_object_unload(o)end)
local function record(lB,nn)
local cg=T[lB]
if cg~=nil and cg.M.S==nn then return cg end
if cg~=nil and G.obj_of(cg)~=nil then cg.obj.activeFlags=0 end
local M=G.mesh(nn)
cg={gi=lB,M=M,paint=G.blank(M),seq=-1,asked=-100,parts=nil}
T[lB]=cg
return cg
end
G.record=record
local kept={}
G.kept=kept
local function cW(key)
local dG=T[key]
if dG==nil then return end
if G.obj_of(dG)~=nil then dG.obj.activeFlags=0 end
if dG.obj~=nil then aU[dG.obj]=nil end
if type(key)=="number"then kept[key]={S=dG.M.S,paint=dG.paint}end
T[key]=nil
end
function G.clear_bodies()
for key in pairs(T)do cW(key)end
for qH in pairs(kept)do kept[qH]=nil end
end
function G.sees_block(eA)
if eA==0 then return true end
if G.reveal_on()then return true end
return OF.gamemodes.role(0)~=J()
end
local aV={}
function G.decoys_of(eB)
local row=gPlayerSyncTable[eB]
local text=row~=nil and row[G.DECOY_KEY]or nil
if type(text)~="string"or text==""then return{}end
local me=gNetworkPlayers[0]
local key=text.."@"..tostring(me~=nil and me.currLevelNum)..":"..tostring(me~=nil and me.currAreaIndex)
local hW=aV[key]
if hW~=nil then return hW end
local out={}
local k=0
for part in text:gmatch("[^;]+")do
k=k+1
local f={}
for n in part:gmatch("[^,]+")do f[#f+1]=tonumber(n)end
if#f==8 and me~=nil and f[7]==me.currLevelNum and f[8]==me.currAreaIndex then
out[#out+1]={k=k,pose=G.pose_from(f[1],f[2],f[3],f[4],f[5],f[6])}
end
if k>=2 then break end
end
local count=0
for _ in pairs(aV)do count=count+1 end
if count>=64 then aV={}end
aV[key]=out
return out
end
function G.sync_bodies()
local want,order={},{}
local fv=G.reveal_on()
for i=0,MAX_PLAYERS-1 do
local gi=am(i)
if G.has_body(i)and OF.groups.same(i)then
local hX=G.sees_block(i)
want[gi]={i=i,hidden=not hX}
order[#order+1]=gi
if hX then
for _,d in ipairs(G.decoys_of(i))do
local key="d"..gi.."_"..d.k
want[key]={i=i,decoy=d.pose,gi=gi}
order[#order+1]=key
end
end
elseif fv and gi>=0 then
local nq=G.found_pose(i)
if nq~=nil then
local key="f"..gi
want[key]={i=i,found=nq,gi=gi}
order[#order+1]=key
end
end
end
for key in pairs(T)do
if want[key]==nil then cW(key)end
end
local id=model()
local budget=G.SPAWN_PER_FRAME
local a_=G.RELIGHT_PER_FRAME
for _,key in ipairs(order)do
local w=want[key]
local i=w.i
local p=G.pose_of(i)
local S_=(i==0)and G.detail()or(p~=nil and p.detail or G.detail())
local P=T[key]
if P==nil or P.M.S~=S_ then
P=record(key,S_)
local k=w.found~=nil and kept[w.gi]or nil
if k~=nil and k.S==S_ and k.paint~=nil and#k.paint==P.M.grid then P.paint=k.paint end
end
P.owner=i
P.decoy=w.decoy~=nil
if i==0 and w.found==nil and w.decoy==nil and S.paint~=nil and#S.paint==P.M.grid then
P.paint=S.paint
end
if w.hidden then
if G.obj_of(P)~=nil then P.obj.activeFlags=0 end
if P.obj~=nil then aU[P.obj]=nil end
P.obj,P.vtx,P.h=nil,nil,nil
else
local f8=w.found or w.decoy or G.world_pose(i)
if f8~=nil then
if G.obj_of(P)==nil and id~=nil and G.BODY_BHV~=nil
and OF.slots~=nil and budget>0 then
budget=budget-1
P.obj=OF.slots.spawn_non_sync(G.BODY_BHV,id,f8.x,f8.y,f8.z,nil)
if P.obj~=nil then
P.h=OF.util.handle(P.obj,G.BODY_BHV)
aU[P.obj]=P
P.vtx=nil
P.born=S.frame
end
end
if w.decoy~=nil then
local src=(i==0)and S.paint or(T[w.gi]~=nil and T[w.gi].paint or nil)
local from=(i==0)and S.paintSeq or(T[w.gi]~=nil and T[w.gi].seq or-1)
if src~=nil and#src==P.M.grid and P.drawnFrom~=from and(P.vtx==nil or budget>0)then
if P.vtx~=nil then budget=budget-1 end
P.paint,P.drawnFrom=src,from
ak(P)
end
end
local f9=fv and(w.found~=nil and"blue"or(w.decoy~=nil and"copy"or"red"))or nil
if P.vtx==nil and P.obj~=nil then
P.tint=f9
prepare(P)
elseif P.vtx~=nil and P.tint~=f9 and budget>0 then
budget=budget-1
P.tint=f9
ak(P)
end
if P.vtx~=nil then G.refog(P)end
if P.vtx~=nil and a_>0 and G.relight(P,f8)then a_=a_-1 end
if P.stale~=nil then G.catch_up(P,f8)end
G.place_body(P,i,f8)
end
end
if w.found==nil and w.decoy==nil and i~=0 and p~=nil and p.seq~=P.seq then
G.want_paint(P,i,p.seq)
end
end
end
local fw={{"N",1},{"N",-1},{"R",1},{"R",-1},{"U",1},{"U",-1}}
function G.face_factors(qI,nr)
local out={}
for k,a in ipairs(fw)do
local v=qI[a[1]]
if v==nil or nr==nil then out[k]=1
else out[k]=G.light_factor(v.x*a[2],v.y*a[2],v.z*a[2],nr)end
end
return out
end
local function bw(M)
if M.byFace~=nil then return M.byFace end
local by={}
for kG=1,M.grid do
local k=M.faceOf[kG].index
local l=by[k]
if l==nil then l={};by[k]=l end
l[#l+1]=kG
end
M.byFace=by
return by
end
G.face_indices=bw
function G.relight_grid(dH,hY,moved)
local M=hY and G.mesh(G.LOD_SPACING)or dH.M
local kH=hY and dH.lodVtx or dH.vtx
if kH==nil or M==nil then return 0 end
local map=hY and G.lod_map(dH.M)or nil
local lC,K,jJ=dH.tint,dH.faceK,dH.paint
local by=bw(M)
local n=0
for k=1,6 do
if moved==nil or moved[k]then
local qJ=K~=nil and K[k]or 1
for _,hZ in ipairs(by[k]or{})do
local c=G.lit_paint(G.shade(lC,jJ[map~=nil and map[hZ]or hZ]),qJ)
local r,g,b=G.unpack(c)
for _,at in ipairs(M.slotsOf[hZ])do
local out=vtx_get_vertex(kH,at)
if out~=nil then
out.r,out.g,out.b=r,g,b
n=n+1
end
end
end
end
end
return n
end
function G.drawn_far(ns,jK)
if ns.lodGfx==nil or gLakituState==nil or gLakituState.pos==nil or jK==nil then return false end
local dx,dy,dz=gLakituState.pos.x-jK.x,gLakituState.pos.y-jK.y,gLakituState.pos.z-jK.z
return dx*dx+dy*dy+dz*dz>G.LOD_FAR*G.LOD_FAR
end
function G.catch_up(bU,qK)
if bU.stale==nil then return false end
local h_=G.drawn_far(bU,qK)
local moved=h_ and bU.stale.far or bU.stale.near
if moved==nil then return false end
G.relight_grid(bU,h_,moved)
if h_ then bU.stale.far=nil else bU.stale.near=nil end
if bU.stale.far==nil and bU.stale.near==nil then bU.stale=nil end
return true
end
function G.relight(bx,nu)
local new=G.face_factors(nu,S.lightView)
local old=bx.faceK
local moved=nil
if old~=nil then
for k=1,6 do
if math.abs((old[k]or 1)-new[k])>=G.RELIGHT_STEP then
moved=moved or{}
moved[k]=true
end
end
if moved==nil then return false end
for k in pairs(moved)do old[k]=new[k]end
elseif S.lightView==nil then
return false
else
bx.faceK=new
end
local gR=G.drawn_far(bx,nu)
G.relight_grid(bx,gR,moved)
if(gR and bx.vtx~=nil)or(not gR and bx.lodVtx~=nil)then
bx.stale=bx.stale or{}
local key=gR and"near"or"far"
if moved==nil then
bx.stale[key]={true,true,true,true,true,true}
else
local h0=bx.stale[key]or{}
for k in pairs(moved)do h0[k]=true end
bx.stale[key]=h0
end
end
return true
end
function G.place_body(fx,i,wp)
local o=G.obj_of(fx)
if o==nil then return end
local gS,yaw,h1=G.euler_of(wp.R,wp.U,wp.N)
o.oPosX,o.oPosY,o.oPosZ=wp.x,wp.y,wp.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=gS,yaw,h1
local aI=o.header~=nil and o.header.gfx or nil
if aI~=nil then
if aI.pos~=nil then aI.pos.x,aI.pos.y,aI.pos.z=wp.x,wp.y,wp.z end
if aI.angle~=nil then aI.angle.x,aI.angle.y,aI.angle.z=gS,yaw,h1 end
if aI.node~=nil then
aI.node.flags=OF.util.add_flag(aI.node.flags or 0,GRAPH_RENDER_ACTIVE or 1)
end
if aI.scale~=nil then
local k=1
if fx.decoy and fx.born~=nil and S.frame-fx.born<G.DECOY_POP then
local t=(S.frame-fx.born)/G.DECOY_POP
local nv=1.70158
local e=1+(nv+1)*(t-1)^3+nv*(t-1)^2
k=0.55+0.45*e
end
aI.scale.x,aI.scale.y,aI.scale.z=k,k,k
end
end
end
function G.mario_update(m)
if m==nil or not G.running()then return end
if not G.has_body(m.playerIndex)then return end
local ga=m.marioObj~=nil and m.marioObj.header.gfx.node or nil
if ga~=nil then ga.flags=OF.util.add_flag(ga.flags or 0,GRAPH_RENDER_INVISIBLE or 16)end
end
OF.gamemodes.hook("camohunt",HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
function G.send_paint(d6)
if S.paint==nil then return false end
local text=G.encode(S.paint,G.detail(),G.mesh(G.detail()))
local parts=G.parts(text)
local count=math.ceil(#parts/8)
for k=1,count do
local data={ofp=G.PACKET_PAINT,g=aK(),q=S.paintSeq,k=k,n=count,s=G.detail()}
for j=1,8 do
local part=parts[(k-1)*8+j]
if part~=nil then data["p"..j]=part end
end
if d6~=nil then OF.util.send_to_player(d6,data)else OF.groups.send("MODE",data)end
end
return true,#text
end
function G.commit_paint()
if not S.paintDirty then return false end
S.paintDirty=false
S.paintSeq=S.paintSeq+1
ab()
G.send_paint(nil)
return true
end
function G.want_paint(d7,eC,seq)
if S.frame-d7.asked<60 then return end
d7.asked=S.frame
if seq<=0 then
d7.paint=G.blank(d7.M)
d7.seq=seq
ak(d7)
return
end
OF.util.send_to_player(eC,{ofp=G.PACKET_ASK,g=aK(),q=seq})
end
function G.receive_paint(data)
local lD=tonumber(data.g)
local seq=tonumber(data.q)
local k,n,lE=tonumber(data.k),tonumber(data.n),tonumber(data.s)
if lD==nil or seq==nil or k==nil or n==nil or lE==nil or lD==aK()then return false end
if not G.detail_known(lE)then return false end
local bl=record(lD,lE)
if bl.seq==seq then return true end
if bl.parts==nil or bl.parts.seq~=seq then bl.parts={seq=seq,got={},n=n}end
local eD={}
for j=1,8 do
if type(data["p"..j])=="string"then eD[#eD+1]=data["p"..j]end
end
bl.parts.got[k]=table.concat(eD)
for i=1,n do
if bl.parts.got[i]==nil then return true end
end
local text=table.concat(bl.parts.got)
local gT=G.decode(text,bl.M)
bl.parts=nil
if gT==nil then return false end
bl.paint,bl.seq=gT,seq
ak(bl)
return true
end
function G.take_shot(R,h2,jL,jM,dx,dy,dz,copy,gU)
if not G.running()or R==nil or R==0 or h2==nil or dx==nil then
return false
end
if OF.gamemodes.role(0)~=J()then return false end
if OF.gamemodes.role(R)~=N()then return false end
if G.paint_left()>0 then return false end
local d=U({x=dx,y=dy,z=dz})
if d==nil then return false end
local jN=G.world_pose(0)
if jN==nil then return false end
local target=jN
if copy~=nil then
target=nil
local eE=nil
for _,lF in ipairs(G.decoys_of(0))do
local lG=G.ray_body(lF.pose,h2,jL,jM,d.x,d.y,d.z,G.HIT_SLACK)
if lG~=nil and(eE==nil or lG<eE)then target,eE,copy=lF.pose,lG,lF.k end
end
if target==nil then return false end
end
local t=G.ray_body(target,h2,jL,jM,d.x,d.y,d.z,G.HIT_SLACK)
if t==nil and copy==nil then
local back=G.rewind(R)
for f=1,back do
local was=G.trail_at(f)
if was~=nil then
t=G.ray_body(was,h2,jL,jM,d.x,d.y,d.z,G.HIT_SLACK)
if t~=nil then break end
end
end
end
if t==nil or t>G.SHOT_RANGE+200 then return false end
if copy==nil then
for _,nA in ipairs(G.decoys_of(0))do
local nB=G.ray_body(nA.pose,h2,jL,jM,d.x,d.y,d.z,G.HIT_SLACK)
if nB~=nil and nB<=t+G.COPY_TIE then return G.lose_copy(nA.k,R)end
end
end
if copy~=nil then return G.lose_copy(copy,R)end
S.foundAt=G.found_text(jN)
ab()
G.clear_decoys()
local nC=gNetworkPlayers[R]
G.kill_cam(R,jN)
G.report_find(R)
if gU~=nil then
OF.util.send_to_player(R,OF.packet_stamp({ofp=G.PACKET_HIT_OK,g=aK(),n=gU}))
end
if OF.util.asks(OF.hunt,"turn")then
OF.hunt.turn("Shot by @",nC~=nil and nC.name or"?")
end
if OF.util.asks(OF.lobbytalk,"feed")then OF.lobbytalk.feed(R,0)end
return true
end
function G.lose_copy(copy,bz)
if S.decoys[copy]==nil then return false end
table.remove(S.decoys,copy)
G.publish_decoys()
local nD=bz~=nil and gNetworkPlayers[bz]or nil
OF.gamemodes.cue("bad",nil,"chcopyshot")
if OF.util.asks(OF.hud,"callout")then
OF.hud.callout(OF.lang.fill("Your copy was shot by @",nD~=nil and nD.name or"?"),"bad")
end
return true
end
G.KILL_OWNER="camokill"
G.KILL_TRAVEL,G.KILL_HOLD=45,30
function G.kill_cam(bA,fy)
local D=OF.director
if not OF.util.asks(D,"play")then return false end
local sm=gMarioStates[bA or-1]
if sm==nil or sm.pos==nil or fy==nil then return false end
if S.look~=nil then G.cam_off("found")end
local nE,nF,nG=sm.pos.x,sm.pos.y+110,sm.pos.z
local jO,jP,jQ=fy.x+(fy.N~=nil and fy.N.x*60 or 0),fy.y+150,fy.z+(fy.N~=nil and fy.N.z*60 or 0)
local qL,by,qM=jO+(nE-jO)*0.35,jP+(nF-jP)*0.35+40,jQ+(nG-jQ)*0.35
local lH=type(D.ease)=="function"and D.ease or function(u)return u end
local lI={kind=G.KILL_OWNER,frames=G.KILL_TRAVEL+G.KILL_HOLD,still=1,bars=true,
pose=function(t)
local k=lH(math.min(1,t/G.KILL_TRAVEL))
return jO+(qL-jO)*k,jP+(by-jP)*k,jQ+(qM-jQ)*k,nE,nF,nG,t==0
end}
local ok=D.play(lI,true)
if not ok then return false end
S.killCam={since=S.frame,by=bA}
return true
end
function G.kill_cam_off()
if S.killCam==nil then return false end
S.killCam=nil
if OF.util.asks(OF.director,"playing")and OF.director.playing(G.KILL_OWNER)then OF.director.stop()end
return true
end
function G.kill_cam_step()
if S.killCam==nil then return false end
local h3=OF.util.asks(OF.director,"playing")and OF.director.playing(G.KILL_OWNER)
if not h3 or not G.running()or S.frame-S.killCam.since>G.KILL_TRAVEL+G.KILL_HOLD+30 then
return G.kill_cam_off()
end
return false
end
function G.kill_cam_input(m)
if S.killCam==nil or m==nil or m.controller==nil then return false end
local p=m.controller.buttonPressed or 0
if S.frame-S.killCam.since>6 and(OF.util.has_flag(p,A_BUTTON or 0x8000)or OF.util.has_flag(p,B_BUTTON or 0x4000))then
G.kill_cam_off()
end
if OF.util.asks(OF.input,"claim")then
OF.input.claim(m,{A_BUTTON or 0x8000,B_BUTTON or 0x4000,Z_TRIG or 0x2000},"dead")
end
return true
end
function G.keep_trail()
if not G.has_body(0)then
if next(S.trail)~=nil then S.trail={}end
return false
end
local nH=G.world_pose(0)
if nH==nil then return false end
S.trail[S.frame%32]={at=S.frame,pose=nH}
return true
end
function G.trail_at(frames)
local at=S.frame-math.max(0,math.floor(frames))
local t=S.trail[at%32]
if t==nil or t.at~=at then return nil end
return t.pose
end
function G.rewind(dI)
local nI,me=gNetworkPlayers[dI or 0],gNetworkPlayers[0]
local lJ=nI~=nil and tonumber(nI.ping)or 0
local mine=me~=nil and tonumber(me.ping)or 0
if OF.util.asks(OF.arms,"rewind_frames")then
return math.min(31,OF.arms.rewind_frames(math.max(0,lJ or 0),math.max(0,mine or 0)))
end
return 10
end
function G.receive(data)
if type(data)~="table"then return false end
if data.ofp==G.PACKET_PAINT then return G.receive_paint(data)end
if data.ofp==G.PACKET_ASK then
local lK=OF.util.local_from_global(tonumber(data.g)or-1)
if lK~=nil and lK>0 and tonumber(data.q)==S.paintSeq then G.send_paint(lK)end
return true
end
if data.ofp==G.PACKET_SHOT then
if data.r~=OF.packet_round()then return false end
if tonumber(data.g)==aK()then return false end
return G.take_tracer(data)
end
if data.ofp==G.PACKET_SEE then
return G.credit_sightings(OF.util.asked_by~=nil and OF.util.asked_by(data)or nil,data)
end
if data.ofp==G.PACKET_TAUNT_ASK then
return G.host_taunt(OF.util.asked_by~=nil and OF.util.asked_by(data)or nil,data)
end
if data.ofp==G.PACKET_TAUNT then
if not OF.util.from_host_effect(data)then return false end
return G.show_taunt(data)
end
if data.ofp==G.PACKET_LIKE then
return G.host_like(OF.util.asked_by~=nil and OF.util.asked_by(data)or nil,data)
end
if data.ofp==G.PACKET_FOUND then
return G.credit_find(OF.util.asked_by~=nil and OF.util.asked_by(data)or nil,data)
end
if data.ofp==G.PACKET_HIT then
if tonumber(data.v)~=aK()then return false end
local from=OF.util.asked_by~=nil and OF.util.asked_by(data)or nil
if from==nil then from=OF.util.local_from_global(tonumber(data.g)or-1)end
return G.take_shot(from,tonumber(data.ox),tonumber(data.oy),tonumber(data.oz),
tonumber(data.dx),tonumber(data.dy),tonumber(data.dz),tonumber(data.c),tonumber(data.n))
end
if data.ofp==G.PACKET_HIT_OK then
if data.r~=OF.packet_round()then return false end
return G.hit_confirmed(tonumber(data.g),tonumber(data.n))
end
return false
end
OF.gamemodes.hook("camohunt",HOOK_ON_PACKET_RECEIVE,function(data)G.receive(data)end)
G.CELL=320
G.TRI_CELLS_MOST=400
G.PLANE_SLACK=12
G.TEXELS_A_FRAME=1024
G.SEE_THROUGH=77
G.FILTER=2
G.LIGHT={amb={0x66,0x66,0x66},col={0xFF,0xFF,0xFF},dir={0x28,0x28,0x28}}
G.OUR_LIGHTS={
level_desert_cage_entry={0x7F7F7F,0xFFFFFF,0x494949},
level_empty_entry={0xBCBCBC,0xFFFFFF,0x494949},
level_ice_donut_entry={0x7F7F7F,0xFFFFFF,0x494949},
level_of_tiles_grass_entry={0xBCBCBC,0xFFFFFF,0x494949},
level_of_tiles_sand_entry={0xBCBCBC,0xFFFFFF,0x494949},
level_of_tiles_snow_entry={0xBCBCBC,0xFFFFFF,0x494949},
level_of_tiles_stone_entry={0xBCBCBC,0xFFFFFF,0x494949},
level_the_plate_entry={0x7F7F7F,0xFFFFFF,0x494949},
level_the_stadium2_entry={0x7F7F7F,0xFFFFFF,0x494949},
level_the_stadium_entry={0x7F7F7F,0xFFFFFF,0x494949},
}
G.VANILLA_LIGHTS={
BBH={[1]={0x666666,0xFFFFFF,0x282828}},
BITFS={[1]={0x627F7F,0xC4FFFF,0x282828}},
BITS={[1]={0x59327F,0xB265FF,0x282828}},
BOB={[1]={0x666666,0xFFFFFF,0x282828}},
BOWSER_1={[1]={0x3F3F3F,0xFFFFFF,0x282828}},
BOWSER_3={[1]={0x3F3F3F,0xFFFFFF,0x282828}},
CASTLE={[1]={0x5F5F5F,0xFFFFFF,0x282828},[2]={0x5F5F5F,0xFFFFFF,0x282828},[3]={0x5F5F5F,0xFFFFFF,0x282828}},
CASTLE_GROUNDS={[1]={0x666666,0xFFFFFF,0x282828}},
CCM={[1]={0x7F7F7F,0xFFFFFF,0x282828},[2]={0x3F3F3F,0xFFFFFF,0x282828}},
COTMC={[1]={0x7F7F7F,0xFFFFFF,0x282828}},
DDD={[1]={0x3F3F3F,0xFFFFFF,0x282828},[2]={0x666666,0xFFFFFF,0x282828}},
HMC={[1]={0x797979,0xFFFFFF,0x282828}},
JRB={[1]={0x3F3F3F,0xFFFFFF,0x282828},[2]={0x506658,0xC8FFDC,0x282828}},
LLL={[1]={0x3F3F3F,0xFFFFFF,0x282828},[2]={0x666666,0xFFFFFF,0x282828}},
PSS={[1]={0x3F3F3F,0xFFFFFF,0x282828}},
SA={[1]={0x007F99,0x00D4FF,0x282828}},
SL={[1]={0x7F7F7F,0xFFFFFF,0x282828},[2]={0x7F7F7F,0xFFFFFF,0x282828}},
SSL={[1]={0x3F3F3F,0xFFFFFF,0x282828},[2]={0x7F7F7F,0xFFFFFF,0x282828},[3]={0x7F7F7F,0xFFFFFF,0x282828}},
THI={[1]={0x7F7F7F,0xFFFFFF,0x282828},[3]={0x333333,0x666666,0x282828}},
TTC={[1]={0x3F3F3F,0xFFFFFF,0x282828}},
TTM={[1]={0x7F7F7F,0xFFFFFF,0x282828},[2]={0x3F3F3F,0xFFFFFF,0x282828},[3]={0x3F3F3F,0xFFFFFF,0x282828},[4]={0x3F3F3F,0xFFFFFF,0x282828}},
VCUTM={[1]={0x3F3F3F,0xFFFFFF,0x282828}},
WDW={[1]={0x999999,0xFFFFFF,0x282828},[2]={0x999999,0xFFFFFF,0x282828}},
WF={[1]={0x666666,0xFFFFFF,0x282828}},
WMOTR={[1]={0xBFBFBF,0xFFFFFF,0x282828}},
}
G.LIGHT_SET={
{0x000000,0x000000,0x282828},
{0x001F5F,0x0055FF,0x282828},
{0x003C3C,0x007878,0x282828},
{0x005F5F,0x00FFFF,0x282828},
{0x070707,0x131313,0x282828},
{0x080808,0x222222,0x282828},
{0x0B2353,0x1F5FDF,0x282828},
{0x0C0C0C,0x323232,0x282828},
{0x0C0C0C,0x333333,0x282828},
{0x0F0F0F,0x292929,0x282828},
{0x101116,0x2A2C37,0x282828},
{0x10251E,0x419678,0x282828},
{0x111111,0x444444,0x282828},
{0x130900,0x351A00,0x282828},
{0x141414,0x646464,0x282828},
{0x142F29,0x50BFA7,0x282828},
{0x14302C,0x32786E,0x282828},
{0x151515,0x555555,0x282828},
{0x172747,0x3F6ABF,0x282828},
{0x190C00,0x432100,0x282828},
{0x191919,0x444444,0x282828},
{0x191919,0x646464,0x282828},
{0x191919,0x666666,0x282828},
{0x1A1A3F,0x6969FE,0x282828},
{0x1B1B1B,0x444444,0x282828},
{0x1D1D1D,0x777777,0x282828},
{0x1E273A,0x799FEB,0x282828},
{0x1E2A40,0x5270AC,0x282828},
{0x1E3540,0x528EAC,0x282828},
{0x1F1F1F,0x555555,0x282828},
{0x202020,0x505050,0x282828},
{0x221700,0x442F00,0x282828},
{0x222222,0x888888,0x282828},
{0x222222,0x89898A,0x282828},
{0x232323,0x8C8C8C,0x282828},
{0x232327,0x585862,0x282828},
{0x232B14,0x8EAC52,0x282828},
{0x240700,0x5A1300,0x282828},
{0x24110B,0x5A2C1D,0x282828},
{0x25395F,0x6598FF,0x282828},
{0x262626,0x666666,0x282828},
{0x262626,0x999999,0x282828},
{0x26263F,0x9B9BFF,0x282828},
{0x29292A,0x676769,0x282828},
{0x2A2A2A,0xAAAAAA,0x282828},
{0x2C2C2C,0x777777,0x282828},
{0x2D1600,0x783C00,0x282828},
{0x2D2D38,0x72728C,0x282828},
{0x2D3B58,0x799FEB,0x282828},
{0x2E2E2E,0xBBBBBB,0x282828},
{0x2F2F2F,0x777777,0x282828},
{0x323232,0x646464,0x282828},
{0x32323F,0xC8C8FF,0x282828},
{0x323F37,0xC8FFDC,0x282828},
{0x327F59,0x65FFB2,0x282828},
{0x332C20,0x807052,0x282828},
{0x333333,0x666666,0x282828},
{0x333333,0x888888,0x282828},
{0x333333,0xCCCCCC,0x282828},
{0x333333,0xFFFFFF,0x282828},
{0x363637,0x89898A,0x282828},
{0x372922,0x6E5244,0x282828},
{0x373737,0xDDDDDD,0x282828},
{0x383C4C,0x97A0CD,0x282828},
{0x384C3C,0x97CDA0,0x282828},
{0x393939,0x999999,0x282828},
{0x3B3B3B,0x777777,0x282828},
{0x3B3B3B,0xEEEEEE,0x282828},
{0x3C3C3C,0x646464,0x282828},
{0x3C3C3C,0x969696,0x282828},
{0x3C524A,0x97CDBB,0x282828},
{0x3C6666,0x96FFFF,0x282828},
{0x3D3D3F,0xF5F5FF,0x282828},
{0x3D3D44,0x9999AC,0x282828},
{0x3F3F3F,0xAAAAAA,0x282828},
{0x3F3F3F,0xFEFFFF,0x282828},
{0x3F3F3F,0xFFFFFF,0x282828},
{0x3F5166,0x9ECCFF,0x282828},
{0x401E2F,0xAC527F,0x282828},
{0x40241E,0xAC6152,0x282828},
{0x402F1E,0xAC7F52,0x282828},
{0x403A1E,0xAC9D52,0x282828},
{0x441C0C,0xAA461E,0x282828},
{0x444444,0x888888,0x282828},
{0x444444,0xAAAAAA,0x282828},
{0x45454B,0xADADBC,0x282828},
{0x464646,0x8C8C8C,0x282828},
{0x464646,0xBBBBBB,0x282828},
{0x473F17,0xBFAA3F,0x282828},
{0x484848,0x999999,0x282828},
{0x4B4B4B,0x969696,0x282828},
{0x4B7870,0x96F0E1,0x282828},
{0x4C4238,0xCDB297,0x282828},
{0x4C466C,0x988CD8,0x282828},
{0x4C4C4C,0x999999,0x282828},
{0x4C4C4C,0xCCCCCC,0x282828},
{0x4E4E53,0xC4C4D0,0x282828},
{0x505050,0xAAAAAA,0x282828},
{0x506658,0xC8FFDC,0x282828},
{0x513442,0xD88CB2,0x282828},
{0x514326,0xAC8E52,0x282828},
{0x525252,0xDDDDDD,0x282828},
{0x549088,0x8DF0E3,0x282828},
{0x555555,0xFFFFFF,0x282828},
{0x565656,0xD8D8D8,0x282828},
{0x56578E,0x9092EE,0x282828},
{0x58585A,0xDCDCE3,0x282828},
{0x585F7D,0xB1BFFA,0x282828},
{0x59327F,0xB265FF,0x282828},
{0x595959,0xEEEEEE,0x282828},
{0x595959,0xFFFFFF,0x282828},
{0x5A461D,0xBF943F,0x282828},
{0x5D5D5D,0xBBBBBB,0x282828},
{0x5F5F5F,0xFFFFFF,0x282828},
{0x627F7F,0xC4FFFF,0x282828},
{0x646464,0xC8C8C8,0x282828},
{0x656538,0xFEFE8C,0x282828},
{0x660000,0xFF0000,0x282828},
{0x666666,0xCCCCCC,0x282828},
{0x666666,0xFFFFFF,0x282828},
{0x727272,0x999999,0x282828},
{0x790000,0xFF0000,0x282828},
{0x797979,0xFFFFFF,0x282828},
{0x7B0D1F,0xCE1635,0x282828},
{0x7F7F3C,0xFFFF78,0x282828},
{0x7F7F7F,0xFFFFFF,0x282828},
{0x999982,0xFFFFD9,0x282828},
{0x999999,0xFFFFFF,0x282828},
{0xBFBFBF,0xFFFFFF,0x282828},
{0xCCCCCC,0xFFFFFF,0x282828},
}
G.LIST_LIGHTS={
bbh_seg7_dl_070075A8="d31a31d120a120",
bbh_seg7_dl_07007B90="d78a78d120a120",
bbh_seg7_dl_0700AFF0="d31a31d70a70d120a120",
bbh_seg7_dl_0700B1C8="d78a78",
bbh_seg7_dl_0700D080="d31a31d120a120",
bbh_seg7_dl_0700D490="d78a78",
bbh_seg7_dl_0700F510="d31a31d70a70d120a120",
bbh_seg7_dl_07011120="d117a117d31a31d120a120d117a117d120a120d56a56d117a117d120a120",
bbh_seg7_dl_07012220="d120a120",
bbh_seg7_dl_07012510="d120a120",
bbh_seg7_dl_070139A8="d70a70d120a120",
bbh_seg7_dl_07014FD8="d31a31d120a120d31a31d120a120",
bbh_seg7_dl_07017378="d120a120",
bbh_seg7_dl_07017570="d120a120",
bbh_seg7_dl_07019EF8="d120a120d1a1",
bbh_seg7_dl_0701A850="d31a31d120a120",
bbh_seg7_dl_0701B6D0="d11a11d70a70d120a120",
bbh_seg7_dl_0701E4E0="d39a39d31a31d70a70d120a120d39a39d38a38d120a120d83a83d31a31d120a120d70a70d120a120d1a1",
bbh_seg7_dl_0701E8D8="d126a126",
bbh_seg7_dl_0701ED18="d39a39d70a70",
bitfs_seg7_dl_0700EC78="d87a87d116a116d126a126d52a52d115a115d55a55",
bits_seg7_dl_070135A0="d108a108d94a94d109a109",
bits_seg7_dl_07013C78="d16a16",
bob_seg7_dl_07004390="d120a120",
bob_seg7_dl_07009D80="d120a120",
bob_seg7_dl_0700DD18="d60a60d15a15d60a60",
bob_seg7_dl_0700E338="d60a60",
bowser_3_seg7_dl_070046B0="d34a34d77a77",
bowser_3_seg7_dl_07004958="d77a77",
castle_grounds_seg7_dl_070095F0="d120a120d97a97d120a120d61a61d120a120d61a61d120a120d48a48d120a120d44a44d105a105d120a120d36a36d61a61d120a120d104a104d44a44d61a61",
castle_grounds_seg7_dl_0700C210="d74a74d107a107d120a120d97a97d86a86d107a107",
castle_grounds_seg7_dl_0700C670="d118a118",
castle_grounds_seg7_dl_0700C6A8="d118a118",
castle_grounds_seg7_dl_0700C6E8="d118a118",
castle_grounds_seg7_dl_0700C728="d118a118",
castle_grounds_seg7_dl_0700C768="d120a120d118a118",
ccm_seg7_dl_0700B090="d126a126d95a95d126a126d113a113d126a126d95a95d113a113d126a126d57a57d95a95d113a113d126a126d95a95d113a113d126a126",
ccm_seg7_dl_0700B1D8="d126a126",
ccm_seg7_dl_0700C380="d126a126d95a95d113a113d126a126d1a1",
ccm_seg7_dl_0700FB00="d126a126",
ccm_seg7_dl_0700FD08="d126a126",
ccm_seg7_dl_0701CE30="d77a77",
ccm_seg7_dl_0701E558="d18a18d42a42d59a59d77a77d42a42d77a77",
ccm_seg7_dl_0701E6B0="d77a77",
ccm_seg7_dl_0701FC78="d126a126",
ccm_seg7_dl_0701FD78="d77a77",
ccm_seg7_dl_070207F0="d1a1d77a77",
cotmc_seg7_dl_07007D48="d92a92d84a84d126a126d3a3d67a67d84a84d126a126d84a84d126a126d3a3d126a126d92a92d67a67d84a84d95a95d1a1d84a84d126a126d1a1d126a126",
cotmc_seg7_dl_0700A160="d126a126",
ddd_seg7_dl_07004D48="d77a77d24a24d43a43d53a53",
ddd_seg7_dl_070057E8="d77a77",
ddd_seg7_dl_07005C40="d120a120",
ddd_seg7_dl_07007408="d1a1d25a25d51a51d85a85d25a25d51a51d85a85d120a120d25a25d51a51d85a85d120a120",
ddd_seg7_dl_07007CB8="d77a77",
ddd_seg7_dl_07008C48="d120a120",
ddd_seg7_dl_0700BAE0="d77a77",
ddd_seg7_dl_0700CE48="d120a120",
hmc_seg7_dl_070078B0="d90a90d122a122d123a123",
hmc_seg7_dl_0700E448="d123a123d122a122d98a98d123a123",
hmc_seg7_dl_07010070="d123a123",
hmc_seg7_dl_07013CA8="d1a1d123a123d1a1",
hmc_seg7_dl_07014E48="d37a37",
hmc_seg7_dl_070173A8="d123a123d122a122d123a123",
hmc_seg7_dl_0701A080="d123a123",
hmc_seg7_dl_0701E820="d1a1d123a123d122a122d101a101d112a112d1a1d123a123",
hmc_seg7_dl_07020FD0="d123a123",
hmc_seg7_dl_07021760="d123a123",
inside_castle_seg7_dl_07028FD0="d102a102d114a114d46a46d114a114d46a46d114a114",
inside_castle_seg7_dl_0702A650="d41a41d58a58d114a114d30a30d41a41d58a58d75a75d96a96d114a114",
inside_castle_seg7_dl_0702AA10="d114a114",
inside_castle_seg7_dl_0702AB20="d114a114",
inside_castle_seg7_dl_0702E408="d88a88d114a114",
inside_castle_seg7_dl_0702FD30="d102a102d114a114d1a1d5a5d10a10",
inside_castle_seg7_dl_07031588="d114a114",
inside_castle_seg7_dl_07031830="d114a114",
inside_castle_seg7_dl_07032FC0="d102a102d114a114",
inside_castle_seg7_dl_07033158="d114a114",
inside_castle_seg7_dl_07034D88="d102a102d114a114",
inside_castle_seg7_dl_07035288="d114a114",
inside_castle_seg7_dl_07036D88="d21a21d41a41d30a30d41a41d30a30d41a41d1a1",
inside_castle_seg7_dl_07037988="d130a130",
inside_castle_seg7_dl_07037BF8="d114a114",
inside_castle_seg7_dl_07037DE8="d63a63",
inside_castle_seg7_dl_07038350="d114a114",
inside_castle_seg7_dl_0703A6C8="d102a102d114a114d88a88",
inside_castle_seg7_dl_0703A808="d114a114",
inside_castle_seg7_dl_0703BA08="d96a96d114a114",
inside_castle_seg7_dl_0703E6F0="d96a96d114a114",
inside_castle_seg7_dl_07043028="d114a114",
inside_castle_seg7_dl_07043B48="d114a114d82a82d114a114",
inside_castle_seg7_dl_07043CD8="d114a114",
inside_castle_seg7_dl_0704A2E0="d73a73",
inside_castle_seg7_dl_0704C7D8="d64a64d114a114d102a102d114a114",
inside_castle_seg7_dl_07050938="d49a49d40a40d28a28d19a19d7a7d2a2d114a114d96a96d114a114d14a14d20a20d47a47d114a114",
inside_castle_seg7_dl_070512F8="d81a81d82a82",
inside_castle_seg7_dl_07051B60="d89a89",
inside_castle_seg7_dl_070558D0="d100a100d79a79d100a100d1a1",
inside_castle_seg7_dl_070572A0="d80a80d114a114d80a80d114a114d80a80d114a114d80a80d114a114d80a80",
inside_castle_seg7_dl_07057F00="d100a100d80a80d100a100",
inside_castle_seg7_dl_0705E088="d58a58d66a66d75a75d88a88d96a96d102a102d110a110d114a114d88a88d114a114",
inside_castle_seg7_dl_0705E450="d4a4",
inside_castle_seg7_dl_070616E8="d29a29d114a114d41a41d58a58d114a114d65a65d58a58d114a114",
inside_castle_seg7_dl_07064B78="d114a114d102a102d114a114d1a1",
inside_castle_seg7_dl_07066CE0="d114a114",
inside_castle_seg7_dl_07066FA0="d114a114",
inside_castle_seg7_dl_07068850="d66a66d114a114d93a93d114a114d1a1",
jrb_seg7_dl_07004940="d12a12d77a77d27a27d77a77",
jrb_seg7_dl_07004C78="d27a27d77a77",
jrb_seg7_dl_070058C8="d1a1d77a77",
jrb_seg7_dl_070069B0="d77a77d42a42d77a77d1a1",
jrb_seg7_dl_07007570="d77a77",
jrb_seg7_dl_0700EF00="d17a17d71a71d17a17d71a71d120a120d99a99d17a17d120a120d99a99",
jrb_seg7_dl_0700FE48="d72a72",
jrb_seg7_dl_07010548="d99a99",
lll_seg7_dl_070137C0="d77a77",
lll_seg7_dl_07016B00="d77a77",
lll_seg7_dl_070178A8="d76a76",
pss_seg7_dl_0700A7C0="d35a35d77a77",
pss_seg7_dl_0700E3E8="d77a77",
sl_seg7_dl_07005478="d111a111d1a1d111a111",
sl_seg7_dl_070056B0="d126a126",
sl_seg7_dl_070073D0="d126a126d1a1d126a126",
sl_seg7_dl_070088B0="d126a126",
sl_seg7_dl_07008D58="d126a126d32a32",
sl_seg7_dl_0700A5A0="d126a126",
sl_seg7_dl_0700BAE8="d126a126d1a1d126a126",
sl_seg7_dl_0700BCF8="d126a126",
sl_seg7_dl_0700C9E8="d126a126",
sl_seg7_dl_0700CB58="d126a126",
ssl_dl_pyramid_quicksand_pit_begin="d77a77",
ssl_dl_pyramid_quicksand_pit_static="d77a77",
ssl_dl_quicksand_pit_begin="d77a77",
ssl_seg7_dl_07009F48="d1a1d77a77d8a8d22a22d77a77d8a8d77a77",
ssl_seg7_dl_0700BA78="d77a77",
ssl_seg7_dl_0700BC18="d77a77",
ssl_seg7_dl_0701EE80="d126a126d87a87d126a126d57a57d91a91d126a126d57a57d116a116d91a91d126a126",
ssl_seg7_dl_07021A08="d87a87d126a126d87a87d126a126d87a87d126a126",
ssl_seg7_dl_07021DE8="d87a87",
thi_seg7_dl_07005260="d126a126d95a95d126a126d95a95d113a113d126a126d95a95d113a113d126a126d95a95d126a126d95a95d126a126d125a125",
thi_seg7_dl_07006968="d126a126d95a95d126a126d57a57d95a95d1a1",
thi_seg7_dl_070072E8="d125a125",
thi_seg7_dl_07007648="d126a126",
thi_seg7_dl_07007930="d126a126d95a95",
thi_seg7_dl_07009670="d1a1d126a126d95a95d126a126d57a57d119a119d95a95d1a1",
ttc_seg7_dl_0700AD38="d77a77d23a23d77a77d42a42d77a77d77a77d1a1",
ttc_seg7_dl_0700B1D8="d126a126",
ttm_seg7_dl_0700A120="d126a126d95a95d113a113d126a126d95a95d113a113d126a126d62a62",
ttm_seg7_dl_0700A2E0="d126a126",
ttm_seg7_dl_0700BE20="d126a126d113a113",
ttm_seg7_dl_0700C070="d95a95d113a113",
ttm_seg7_dl_0700C408="d126a126d95a95d1a1",
ttm_seg7_dl_0700CAE0="d126a126d95a95d113a113d126a126d113a113d126a126",
ttm_seg7_dl_0700CD10="d126a126d113a113d126a126",
ttm_seg7_dl_0700D1D8="d126a126d95a95d113a113d126a126",
ttm_seg7_dl_0700D688="d126a126d95a95d113a113d126a126",
ttm_seg7_dl_0700DF78="d126a126d95a95d113a113d126a126",
ttm_seg7_dl_0700E308="d95a95",
ttm_seg7_dl_07011128="d95a95d113a113d126a126d95a95d126a126",
ttm_seg7_dl_07011608="d126a126d95a95d113a113d126a126",
ttm_seg7_dl_0701D798="d6a6d9a9d13a13d18a18d23a23d26a26d45a45d50a50d59a59d63a63d77a77d59a59d77a77d13a13d18a18d23a23d26a26d33a33d45a45d50a50d59a59d77a77d1a1",
ttm_seg7_dl_0701DBB8="d77a77",
ttm_seg7_dl_070249A0="d6a6d9a9d13a13d18a18d23a23d77a77d18a18d23a23d26a26d33a33d42a42d45a45d50a50d59a59d63a63d77a77d13a13d18a18d23a23d26a26d33a33d42a42d45a45d50a50d59a59d63a63d68a68d77a77d1a1",
ttm_seg7_dl_07025F48="d77a77",
ttm_seg7_dl_0702A1B8="d18a18d23a23d26a26d33a33d42a42d45a45d50a50d59a59d63a63d77a77d50a50d13a13d18a18d23a23d26a26d33a33d42a42d45a45d50a50d59a59d63a63d68a68d77a77d1a1",
ttm_seg7_dl_0702A8A0="d77a77",
vcutm_seg7_dl_07007E88="d77a77d54a54d77a77d45a45d77a77d45a45d77a77d45a45",
vcutm_seg7_dl_070080D0="d77a77",
wdw_seg7_dl_07009AB0="d128a128d69a69d128a128d69a69d128a128d69a69d128a128d69a69",
wdw_seg7_dl_0700A138="d128a128",
wdw_seg7_dl_07011E48="d127a127d128a128d69a69d124a124d128a128d69a69d128a128",
wdw_seg7_dl_07012258="d103a103d106a106d128a128",
wmotr_seg7_dl_0700C1F8="d129a129d121a121d129a129",
wmotr_seg7_dl_0700EFD8="d77a77",
}
local function bB(row)
local function h4(v)return{(v//65536)%256,(v//256)%256,v%256}end
local function h5(b)return b>=128 and b-256 or b end
local d=h4(row[3])
return{amb=h4(row[1]),col=h4(row[2]),dir={h5(d[1]),h5(d[2]),h5(d[3])}}
end
function G.level_light(b2,fz)
if b2==nil then return nil end
local gb=OF.util.optional("smlua_level_util_get_info",nil,b2)
if gb~=nil then
local row=type(gb.scriptEntryName)=="string"and G.OUR_LIGHTS[gb.scriptEntryName]or nil
return row~=nil and bB(row)or nil
end
for name,jR in pairs(G.VANILLA_LIGHTS)do
if rawget(_G,"LEVEL_"..name)==b2 then
local row=jR[fz or 1]
return row~=nil and bB(row)or nil
end
end
return nil
end
G.LIGHT_AMBIENT,G.LIGHT_DIFFUSE=0.55,0.45
G.LIGHT_DIR={x=0.57735,y=0.57735,z=0.57735}
local dJ={
[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true,
}
local ch,h6,eF=0xFD,0x01,0x11
local bN,d8,d9=0x05,0x06,0x07
local ci,az,a0=0xD7,0xD9,0xDB
local aW,cX=0xE2,0xE3
local cj,bV,bC,bW=0xF5,0xF2,0xF3,0xF4
local ck,fB,ea=0xFC,0xFB,0xFA
local cl,eG=0xDC,0x0A
local cm,c4=0x00020000,0x00040000
local fC={
[ch]=true,[bC]=true,[bW]=true,[cj]=true,
[bV]=true,[ci]=true,[az]=true,[a0]=true,
[ck]=true,[cX]=true,[aW]=true,[ea]=true,[fB]=true,
[cl]=true,
}
local c5,c6=0x02,0x0A
local dK=(2<<12)
local a5=cm+0x00200000+0x400+0x4+0x1
local bD,bX,c7=0x200,0x400,0x100
local O={lvl=nil,area=nil,cells={},big={},queue=nil,tex={},texq={},tris=0,done=false}
G.PAL=O
function G.forget_palette(all)
O.lvl,O.area,O.cells,O.big,O.queue,O.tris,O.done=nil,nil,{},{},nil,0,false
O.texq,O.order,O.light,O.objAt={},0,nil,nil
if all then
O.tex={}
G.OBJECT_MODELS={}
end
end
local function word(x)
x=tonumber(x)or 0
return math.tointeger(x)or math.floor(x)
end
local function bits(w,nJ,width)
return(w//(1<<nJ))%(1<<width)
end
function G.texture_rec(tex)
if tex==nil then return nil end
local name=OF.util.optional("get_texture_name",nil,tex)
local key=type(name)=="string"and name or tostring(tex)
local cY=O.tex[key]
if cY==nil then
cY={tex=tex,name=type(name)=="string"and name or nil,px=nil}
O.tex[key]=cY
end
if cY.px==nil and not cY.queued then
cY.queued=true
O.texq[#O.texq+1]=cY
end
return cY
end
function G.texture_fill(a6)
a6.queued=false
local cn=OF.util.optional("texture_to_lua_table",nil,a6.tex)
if type(cn)~="table"or#cn==0 then
a6.px=false
return 1
end
local n=#cn
local w=nil
local cL=a6.name~=nil and OF.util.optional("get_texture_info",nil,a6.name)or nil
if type(cL)=="table"and tonumber(cL.width)and tonumber(cL.height)
and cL.width*cL.height==n then
w=math.floor(cL.width)
elseif a6.hintW~=nil and a6.hintW>0 and n%a6.hintW==0 then
w=a6.hintW
else
local gc=math.floor(math.sqrt(n)+0.5)
w=gc*gc==n and gc or n
end
local nK={}
local r,g,b,wt=0,0,0,0
for i=1,n do
local p=cn[i]
local pr,pg,pb,pa=p.r or 0,p.g or 0,p.b or 0,p.a or 255
nK[i]=((pa*256+pr)*256+pg)*256+pb
if pa>12 then
local a=pa/255
r,g,b,wt=r+pr*a,g+pg*a,b+pb*a,wt+a
end
end
a6.px,a6.w,a6.h=nK,w,n//w
a6.mean=wt>0 and{r/wt,g/wt,b/wt}or nil
return n
end
function G.texture_mean(tex)
local gV=type(tex)=="table"and tex or G.texture_rec(tex)
if gV==nil then return nil end
if gV.px==nil then G.texture_fill(gV)end
return gV.mean
end
local function h7(i,n,nL)
if nL%4>=2 then
return i<0 and 0 or(i>=n and n-1 or i)
end
if nL%2==1 then
local m=i%(2*n)
return m>=n and 2*n-1-m or m
end
return i%n
end
local function aX(gW,kI,x,y)
local v=gW.px[h7(y,gW.h,kI.cmt)*gW.w+h7(x,gW.w,kI.cms)+1]or 0
return(v//65536)%256,(v//256)%256,v%256,v//16777216
end
function G.filter_at(bY,bn,s,t)
local lL,lM=s*bY.w/bn.tw,t*bY.h/bn.th
if not bn.bilerp or G.FILTER==0 then
local gX=bn.bilerp and 0.5 or 0
return aX(bY,bn,math.floor(lL+gX),math.floor(lM+gX))
end
local x0,gd=math.floor(lL),math.floor(lM)
local ge,h8=lL-x0,lM-gd
if G.FILTER==1 then
local nM,nN,nO,nP=aX(bY,bn,x0,gd)
local nQ,nR,nS,nT=aX(bY,bn,x0+1,gd)
local nU,nV,nW,nX=aX(bY,bn,x0,gd+1)
local nY,nZ,n_,n0=aX(bY,bn,x0+1,gd+1)
local function gY(n1,n3,n4,n5)
return(n1*(1-ge)+n3*ge)*(1-h8)+(n4*(1-ge)+n5*ge)*h8
end
return gY(nM,nQ,nU,nY),gY(nN,nR,nV,nZ),gY(nO,nS,nW,n_),gY(nP,nT,nX,n0)
end
local h9,jS,ia,ib=x0,gd,ge,h8
if ge+h8>=1 then h9,jS,ia,ib=x0+1,gd+1,1-ge,1-h8 end
local dx=h9==x0 and 1 or-1
local r0,lN,lO,lP=aX(bY,bn,h9,jS)
local r1,qN,qO,qP=aX(bY,bn,h9+dx,jS)
local qQ,qR,qS,qT=aX(bY,bn,h9,jS+dx)
return r0+ia*(r1-r0)+ib*(qQ-r0),lN+ia*(qN-lN)+ib*(qR-lN),
lO+ia*(qO-lO)+ib*(qS-lO),lP+ia*(qP-lP)+ib*(qT-lP)
end
local bg,gf,ic,ie,ig,ih,gg=0,1,2,3,4,5,6
local eH,eI,eJ,eK,dc,dL=7,8,9,10,11,12
local function aD(eM,v,gZ)
if v==0 then return gZ==1 and gg or bg end
if v==1 or v==2 then return ic end
if v==3 then return ig end
if v==4 then return ie end
if v==5 then return ih end
if v==6 then return(eM==1 or eM==4)and gf or bg end
if v==7 then
if eM==4 then return bg end
if gZ==1 then return dc end
return eM==1 and dL or bg
end
if v==8 or v==9 then return eH end
if v==10 then return eJ end
if v==11 then return eI end
if v==12 then return eK end
return bg
end
local function al(ii,v,jT)
if v==0 then return(ii~=3 and jT==1)and dc or bg end
if v==1 or v==2 then return eH end
if v==3 then return eJ end
if v==4 then return eI end
if v==5 then return eK end
if v==6 then return ii~=3 and gf or bg end
return bg
end
local cZ={}
function G.combiner(gh,dM)
local key=gh*4294967296+dM
local ij=cZ[key]
if ij~=nil then return ij end
ij={
{aD(1,bits(gh,20,4),0),aD(2,bits(dM,28,4),0),aD(3,bits(gh,15,5),0),aD(4,bits(dM,15,3),0)},
{al(1,bits(gh,12,3),0),al(2,bits(dM,12,3),0),al(3,bits(gh,9,3),0),al(4,bits(dM,9,3),0)},
{aD(1,bits(gh,5,4),1),aD(2,bits(dM,24,4),1),aD(3,bits(gh,0,5),1),aD(4,bits(dM,6,3),1)},
{al(1,bits(dM,21,3),1),al(2,bits(dM,3,3),1),al(3,bits(dM,18,3),1),al(4,bits(dM,0,3),1)},
}
cZ[key]=ij
return ij
end
local function dN(g_,dd,I)
local function col(code,k)
local v=I[code]
if type(v)=="table"then return v[k]end
return v or 0
end
local function g0(code)
local v=I[code]
if type(v)=="table"then return 0 end
return v or 0
end
local out={}
for k=1,3 do
out[k]=(col(g_[1],k)-col(g_[2],k))*col(g_[3],k)+col(g_[4],k)
end
return out,(g0(dd[1])-g0(dd[2]))*g0(dd[3])+g0(dd[4])
end
function G.combine(g1,tr,tg,tb,ta,lQ,sg,sb)
local ik=g1.cc
if ik==nil then
if tr==nil then return lQ,sg,sb,255 end
return tr*lQ/255,tg*sg/255,tb*sb/255,ta
end
tr,tg,tb,ta=tr or 0,tg or 0,tb or 0,ta or 255
local pX,E=g1.prim or{255,255,255,255},g1.env or{255,255,255,255}
local I={
[bg]=0,[gf]=1,[dL]=0.5,
[ic]={tr/255,tg/255,tb/255},[eH]=ta/255,
[ie]={lQ/255,sg/255,sb/255},[eI]=1,
[ig]={pX[1]/255,pX[2]/255,pX[3]/255},[eJ]=pX[4]/255,
[ih]={E[1]/255,E[2]/255,E[3]/255},[eK]=E[4]/255,
[gg]=0,[dc]=0,
}
local fD,a=dN(ik[1],ik[2],I)
if g1.twoCycle then
I[gg],I[dc]=fD,a
fD,a=dN(ik[3],ik[4],I)
end
local function out(v)return math.max(0,math.min(1,v))*255 end
return out(fD[1]),out(fD[2]),out(fD[3]),out(a)
end
function G.camera_axes()
local co=gLakituState
if co==nil or co.pos==nil or co.focus==nil then return nil end
local Z=U({x=co.pos.x-co.focus.x,y=co.pos.y-co.focus.y,z=co.pos.z-co.focus.z})
if Z==nil then return nil end
local s2=U({x=Z.z,y=0,z=-Z.x})or{x=1,y=0,z=0}
local Y=U(cross(Z,s2))or{x=0,y=1,z=0}
return s2,Y,Z
end
local function bZ(dir,qU,Y,Z,eN)
local lR,lS,lT=dir[1]/127+eN[1],dir[2]/127+eN[2],dir[3]/127+eN[3]
return U({x=lR*qU.x+lS*Y.x+lT*Z.x,y=lR*qU.y+lS*Y.y+lT*Z.y,
z=lR*qU.z+lS*Y.z+lT*Z.z})
end
local function aw(b)return b>=128 and b-256 or b end
function G.lit_vertex(v,bh)
local L=v.L
local n6,n7,n8=aw(v.c1 or 0),aw(v.c2 or 0),aw(v.c3 or 0)
if bh==nil then
local n=U({x=n6,y=n7,z=n8})or{x=0,y=1,z=0}
local il=G.LIGHT_AMBIENT+G.LIGHT_DIFFUSE*math.max(0,ae(n,G.LIGHT_DIR))
return 255*il,255*il,255*il
end
local im,io=bh.lightAmb,bh.lightCol
local r,g,b=L.amb[1]*im[1]/255,L.amb[2]*im[2]/255,L.amb[3]*im[3]/255
for _,light in ipairs(L.dirs)do
local d=bh.dirs[light.dir]
if d==nil then
d=bZ(light.dir,bh.X,bh.Y,bh.Z,bh.extra)or{x=0,y=1,z=0}
bh.dirs[light.dir]=d
end
local k=(n6*d.x+n7*d.y+n8*d.z)/127
if k>0 then
r=r+k*light.col[1]*io[1]/255
g=g+k*light.col[2]*io[2]/255
b=b+k*light.col[3]*io[3]/255
end
end
return math.floor(math.min(255,r)),math.floor(math.min(255,g)),math.floor(math.min(255,b))
end
function G.view()
local s3,Y,Z=G.camera_axes()
if s3==nil then return nil end
local function aF(name,i,default)
local v=tonumber(OF.util.optional(name,nil,i))
return v~=nil and v or default
end
return{
X=s3,Y=Y,Z=Z,dirs={},
extra={aF("get_lighting_dir",0,0),aF("get_lighting_dir",1,0),aF("get_lighting_dir",2,0)},
lightCol={aF("get_lighting_color",0,255),aF("get_lighting_color",1,255),aF("get_lighting_color",2,255)},
lightAmb={aF("get_lighting_color_ambient",0,255),aF("get_lighting_color_ambient",1,255),
aF("get_lighting_color_ambient",2,255)},
vertex={aF("get_vertex_color",0,255),aF("get_vertex_color",1,255),aF("get_vertex_color",2,255)},
}
end
G.LIGHT_REF=0.57735
G.LIGHT_LOW,G.LIGHT_HIGH=0.5,1.5
G.RELIGHT_STEP,G.RELIGHT_PER_FRAME=0.04,1
function G.light_view()
local me=gNetworkPlayers[0]
local L=me~=nil and G.level_light(me.currLevelNum,me.currAreaIndex)or nil
if L==nil then return nil end
local s4,Y,Z=G.camera_axes()
if s4==nil then return nil end
local function gj(i)
local v=tonumber(OF.util.optional("get_lighting_dir",nil,i))
return v~=nil and v or 0
end
local d=bZ(L.dir,s4,Y,Z,{gj(0),gj(1),gj(2)})
if d==nil then return nil end
local kJ=(L.amb[1]+L.amb[2]+L.amb[3])/3
local col=(L.col[1]+L.col[2]+L.col[3])/3
if kJ+col*G.LIGHT_REF<=0 then return nil end
return{d=d,amb=kJ,col=col}
end
function G.light_factor(qV,qW,qX,LV)
if LV==nil then return 1 end
local k=(LV.amb+LV.col*math.max(0,qV*LV.d.x+qW*LV.d.y+qX*LV.d.z))/(LV.amb+LV.col*G.LIGHT_REF)
return math.max(G.LIGHT_LOW,math.min(G.LIGHT_HIGH,k))
end
local function aP(v,gk)
if v.L~=nil then return G.lit_vertex(v,gk)end
local k=gk~=nil and gk.vertex or{255,255,255}
return math.floor((v.c1 or 255)*k[1]/255),math.floor((v.c2 or 255)*k[2]/255),
math.floor((v.c3 or 255)*k[3]/255)
end
local function aQ(v,b3)
if b3==nil then return nil end
local n9,oa,ob=aw(v.c1 or 0),aw(v.c2 or 0),aw(v.c3 or 0)
local dx=n9*b3.Y.x+oa*b3.Y.y+ob*b3.Y.z
local dy=n9*b3.X.x+oa*b3.X.y+ob*b3.X.z
return math.tointeger(math.floor((dx/127+1)/4*v.gen[1]))or 0,
math.tointeger(math.floor((dy/127+1)/4*v.gen[2]))or 0
end
function G.palette_tri(a,b,c,fE)
local n=U(cross(sub(b,a),sub(c,a)))
if n==nil or fE==nil then return false end
if fE[1]~=nil then fE={flat=fE}end
O.order=(O.order or 0)+1
local kK={a=a,b=b,c=c,n=n,mat=fE,k=O.order}
local C=G.CELL
local oc,x1=math.floor(math.min(a.x,b.x,c.x)/C),math.floor(math.max(a.x,b.x,c.x)/C)
local od,y1=math.floor(math.min(a.y,b.y,c.y)/C),math.floor(math.max(a.y,b.y,c.y)/C)
local z0,z1=math.floor(math.min(a.z,b.z,c.z)/C),math.floor(math.max(a.z,b.z,c.z)/C)
if(x1-oc+1)*(y1-od+1)*(z1-z0+1)>G.TRI_CELLS_MOST then
O.big[#O.big+1]=kK
O.tris=O.tris+1
return true
end
for i=oc,x1 do
for j=od,y1 do
for k=z0,z1 do
local key=i..","..j..","..k
local list=O.cells[key]
if list==nil then
list={}
O.cells[key]=list
end
list[#list+1]=kK
end
end
end
O.tris=O.tris+1
return true
end
local b4={m={{1,0,0},{0,1,0},{0,0,1}},t={0,0,0},plain=true}
G.IDENTITY=b4
local function eb(rx,ry,rz)
local function ec(v)return(tonumber(v)or 0)*math.pi/32768 end
local ip,jU=math.sin(ec(rx)),math.cos(ec(rx))
local iq,ir=math.sin(ec(ry)),math.cos(ec(ry))
local iu,iv=math.sin(ec(rz)),math.cos(ec(rz))
return{
{ir*iv+ip*iq*iu,jU*iu,-iq*iv+ip*ir*iu},
{-ir*iu+ip*iq*iv,jU*iv,iq*iu+ip*ir*iv},
{jU*iq,-ip,jU*ir},
}
end
function G.xf_compose(L,lU)
local m={}
for i=1,3 do
m[i]={}
for j=1,3 do
m[i][j]=L.m[i][1]*lU.m[1][j]+L.m[i][2]*lU.m[2][j]+L.m[i][3]*lU.m[3][j]
end
end
local t={}
for j=1,3 do
t[j]=L.t[1]*lU.m[1][j]+L.t[2]*lU.m[2][j]+L.t[3]*lU.m[3][j]+lU.t[j]
end
local eO=true
for i=1,3 do
for j=1,3 do
if math.abs(m[i][j]-(i==j and 1 or 0))>1e-9 then eO=false end
end
if t[i]~=0 then eO=false end
end
return{m=m,t=t,plain=eO}
end
function G.xf_point(xf,x,y,z)
if xf==nil or xf.plain then return x,y,z end
local m,t=xf.m,xf.t
return x*m[1][1]+y*m[2][1]+z*m[3][1]+t[1],
x*m[1][2]+y*m[2][2]+z*m[3][2]+t[2],
x*m[1][3]+y*m[2][3]+z*m[3][3]+t[3]
end
local dO={[0x015]=true,[0x016]=true,[0x017]=true,[0x01C]=true,[0x01D]=true}
function G.node_xf(aR,kind)
if aR==nil then return nil end
local function v3(v)return{tonumber(v and v.x)or 0,tonumber(v and v.y)or 0,tonumber(v and v.z)or 0}end
if kind==0x016 then
return{m=b4.m,t=v3(aR.translation)}
elseif kind==0x015 then
local r=aR.rotation
return{m=eb(r and r.x,r and r.y,r and r.z),t=v3(aR.translation)}
elseif kind==0x017 then
local r=aR.rotation
return{m=eb(r and r.x,r and r.y,r and r.z),t={0,0,0}}
elseif kind==0x01C then
local k=tonumber(aR.scale)or 1
return{m={{k,0,0},{0,k,0},{0,0,k}},t={0,0,0}}
elseif kind==0x01D then
local k=v3(aR.scale)
return{m={{k[1],0,0},{0,k[2],0},{0,0,k[3]}},t={0,0,0}}
end
return nil
end
local function ap(first,out,budget,jV)
if first==nil or budget<=0 then return budget end
jV=jV or b4
local bE=first
repeat
budget=budget-1
if budget<=0 then return 0 end
local kind=bE.type or-1
local here=jV
if(dJ[kind]or dO[kind])and ag("cast_graph_node")~=nil then
local cp=cast_graph_node(bE)
local own=dO[kind]and G.node_xf(cp,kind)or nil
if own~=nil then here=G.xf_compose(own,jV)end
if kind==0x01A then
here={m=here.m,t=here.t,plain=here.plain,bill=true}
elseif kind==0x019 then
out.animated=true
end
if cp~=nil and dJ[kind]and cp.displayList~=nil then
out[#out+1]={gfx=cp.displayList,layer=(word(bE.flags)//256)%256,xf=here}
end
end
budget=ap(bE.children,out,budget,here)
bE=bE.next
until bE==nil or bE==first or budget<=0
return budget
end
G.queue_lists=ap
local function cM(w,jW)
return bits(word(w),jW,8)
end
G.LIST_LIGHT_LOADS={}
function G.list_light_loads(name)
if type(name)~="string"or G.LIST_LIGHTS==nil then return nil end
local done=G.LIST_LIGHT_LOADS[name]
if done~=nil then return done or nil end
local text=G.LIST_LIGHTS[name]
if type(text)~="string"then
G.LIST_LIGHT_LOADS[name]=false
return nil
end
local out={}
for part,k in text:gmatch("([ad])(%d+)")do
local row=G.LIGHT_SET[tonumber(k)]
if row~=nil then
local L=bB(row)
out[#out+1]={ambient=part=="a",amb=L.amb,col=L.col,dir=L.dir}
end
end
G.LIST_LIGHT_LOADS[name]=out
return out
end
local aY=nil
local function eP(cmd,op)return aY(cmd,op)end
local function bo(oe,lV)
local was=aY
aY=lV
gfx_parse(oe,eP)
aY=was
end
function G.palette_read(iw,g2,jX,gl)
gl=gl or G.palette_tri
if iw==nil or ag("gfx_parse")==nil then return 0 end
local st={
rec=nil,loading=nil,texLoaded=false,scaleS=0xFFFF,scaleT=0xFFFF,geo=a5,
modeH=dK,modeL=nil,cc=nil,prim=nil,env=nil,
tiles={},lights=nil,numLights=2,
}
local fF=nil
local de={}
local filed=0
local loads=G.list_light_loads(OF.util.optional("gfx_get_name",nil,iw))
local moves=0
local function changed()fF=nil end
local function gm(n)
local t=st.tiles[n]
if t==nil then
t={cms=0,cmt=0,shifts=0,shiftt=0,uls=0,ult=0,lrs=nil,lrt=nil,line=0,siz=2}
st.tiles[n]=t
end
return t
end
local function dP()
if st.lights==nil then
local L=O.light or G.LIGHT
st.lights={amb=L.amb,dirs={{col=L.col,dir=L.dir}}}
end
return st.lights
end
local function snapshot()
if fF~=nil then return fF end
local t=gm(0)
local c_=st.rec
local tw=t.lrs~=nil and(t.lrs-t.uls+4)//4 or(c_~=nil and c_.w)or 32
local th=t.lrt~=nil and(t.lrt-t.ult+4)//4 or(c_~=nil and c_.h)or 32
if c_~=nil and c_.hintW==nil and t.lrs~=nil then c_.hintW=tw end
fF={
rec=c_,cms=t.cms,cmt=t.cmt,shifts=t.shifts,shiftt=t.shiftt,
uls=t.uls,ult=t.ult,tw=math.max(1,tw),th=math.max(1,th),
cc=st.cc,twoCycle=bits(st.modeH,20,2)==1,
bilerp=bits(st.modeH,12,2)~=0,
prim=st.prim,env=st.env,layer=g2 or 1,
cull=(function()
local both=st.geo&(bD|bX)
local gn=both==bX and 1 or(both==bD and-1 or 0)
if st.geo&c7~=0 then gn=-gn end
return gn
end)(),
clear=(g2 or 1)>=4 or(st.modeL~=nil and(bits(st.modeL,18,1)==0 or bits(st.modeL,12,1)==1)),
}
return fF
end
local function kL(w,eQ)
local i,j,k=cM(w,eQ+16)//2,cM(w,eQ+8)//2,cM(w,eQ)//2
local a,b,c=de[i],de[j],de[k]
if a==nil or b==nil or c==nil then return end
if gl(a,b,c,snapshot())then filed=filed+1 end
end
local function cq(old,og,qY)
local ix=bits(og,0,8)+1
local g3=32-bits(og,8,8)-ix
if g3<0 or ix>32 then return old end
local iy=((1<<ix)-1)<<g3
return((old or 0)&~iy&0xFFFFFFFF)|(qY&iy)
end
bo(iw,function(cmd,op)
if op==h6 or op==eF then
local v=OF.util.optional("gfx_get_vertex_buffer",nil,cmd)
local count=OF.util.optional("gfx_get_vertex_count",0,cmd)or 0
local first=math.max(0,bits(word(cmd.w0),0,8)//2-count)
local kM=(st.geo//cm)%2==1
local oh=kM and(st.geo//c4)%2==1
local L=kM and dP()or nil
for i=0,count-1 do
if v==nil then break end
local tu,tv=math.tointeger(v.tu or 0)or 0,math.tointeger(v.tv or 0)or 0
local qZ,py,q_=G.xf_point(jX,v.x,v.y,v.z)
local lW,lX,lY=v.r,v.g,v.b
if L~=nil and jX~=nil and not jX.plain then
local nx,ny,nz=aw(lW or 0),aw(lX or 0),aw(lY or 0)
local m=jX.m
local lZ,l_,tz=nx*m[1][1]+ny*m[2][1]+nz*m[3][1],nx*m[1][2]+ny*m[2][2]+nz*m[3][2],
nx*m[1][3]+ny*m[2][3]+nz*m[3][3]
local k=math.sqrt(lZ*lZ+l_*l_+tz*tz)
if k>1e-6 then
local function byte(c)local b=math.floor(c*127/k+0.5)return b<0 and b+256 or b end
lW,lX,lY=byte(lZ),byte(l_),byte(tz)
end
end
de[first+i]={x=qZ,y=py,z=q_,
u=(tu*st.scaleS)//65536,v=(tv*st.scaleT)//65536,
hasTc=v.tu~=nil or nil,c1=lW,c2=lX,c3=lY,L=L,
gen=oh and{st.scaleS,st.scaleT}or nil}
if i<count-1 then v=OF.util.optional("vtx_get_next_vertex",nil,v)end
end
return
end
if op==bN or op==d8 or op==d9 then
local q0,q1=word(cmd.w0),word(cmd.w1)
kL(q0,0)
if op~=bN then kL(q1,0)end
return
end
if not fC[op]then return end
local w0,w1=word(cmd.w0),word(cmd.w1)
if op==ch then
st.loading=G.texture_rec(OF.util.optional("gfx_get_texture",nil,cmd))
if not st.texLoaded then st.rec=st.loading end
elseif op==bC or op==bW then
st.texLoaded=true
st.rec=st.loading
elseif op==cj then
local t=gm(bits(w1,24,3))
t.siz,t.line=bits(w0,19,2),bits(w0,9,9)
t.cmt,t.shiftt=bits(w1,18,2),bits(w1,10,4)
t.cms,t.shifts=bits(w1,8,2),bits(w1,0,4)
elseif op==bV then
local t=gm(bits(w1,24,3))
t.uls,t.ult,t.lrs,t.lrt=bits(w0,12,12),bits(w0,0,12),bits(w1,12,12),bits(w1,0,12)
elseif op==ci then
st.scaleS,st.scaleT=bits(w1,16,16),bits(w1,0,16)
elseif op==az then
st.geo=(st.geo&bits(w0,0,24))|(w1&0xFFFFFFFF)
elseif op==a0 then
local index,offset=bits(w0,16,8),bits(w0,0,16)
if index==c5 then
st.numLights=w1//24+1
elseif index==c6 then
local L=dP()
local n=offset//24
local col={bits(w1,24,8),bits(w1,16,8),bits(w1,8,8)}
local copy={amb=L.amb,dirs={}}
for d,light in ipairs(L.dirs)do copy.dirs[d]=light end
if n+1>=st.numLights then
copy.amb=col
elseif copy.dirs[n+1]~=nil then
copy.dirs[n+1]={col=col,dir=copy.dirs[n+1].dir}
end
st.lights=copy
end
elseif op==cl then
if bits(w0,0,8)~=eG then return end
moves=moves+1
local load=loads~=nil and loads[moves]or nil
if load==nil then return end
local L=dP()
local copy={amb=L.amb,dirs={}}
for d,light in ipairs(L.dirs)do copy.dirs[d]=light end
if load.ambient then
copy.amb=load.amb
else
copy.dirs[1]={col=load.col,dir=load.dir}
end
st.lights=copy
elseif op==ck then
st.cc=G.combiner(w0,w1)
elseif op==cX then
st.modeH=cq(st.modeH,w0,w1)
elseif op==aW then
st.modeL=cq(st.modeL,w0,w1)
elseif op==ea then
st.prim={bits(w1,24,8),bits(w1,16,8),bits(w1,8,8),bits(w1,0,8)}
elseif op==fB then
st.env={bits(w1,24,8),bits(w1,16,8),bits(w1,8,8),bits(w1,0,8)}
else
return
end
changed()
end)
return filed
end
function G.palette_step(lists)
local np=gNetworkPlayers[0]
local m=gMarioStates[0]
if np==nil or m==nil then return false end
local level,bF=np.currLevelNum,np.currAreaIndex
if O.lvl~=level or O.area~=bF then
G.forget_palette()
O.lvl,O.area=level,bF
end
if O.done then return true end
if O.queue==nil then
local area=m.area
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top==nil or not np.currAreaSyncValid
or(type(area.index)=="number"and area.index~=bF)then
return false
end
O.queue={}
O.light=G.level_light(np.currLevelNum,np.currAreaIndex)
ap(top.children,O.queue,4096)
O.at=1
end
if O.at<=#O.queue then
for _=1,lists or 2 do
local one=O.queue[O.at]
if one==nil then break end
O.at=O.at+1
G.palette_read(one.gfx,one.layer,one.xf)
end
return false
end
local eR=0
while eR<G.TEXELS_A_FRAME do
local iz=table.remove(O.texq)
if iz==nil then
if not G.prefetch_objects(4)then return false end
if#O.texq>0 then return false end
O.done=true
return true
end
if iz.px==nil then eR=eR+G.texture_fill(iz)end
end
return false
end
local b_,gp,fG=0xF8,0x08,0x00010000
G.FOG_SHARE=0.25
function G.fog_read(kN,F)
if kN==nil or ag("gfx_parse")==nil then return 0 end
local geo,eS=a5,0
local eT=0
bo(kN,function(cmd,op)
if op==bN or op==d8 or op==d9 then
local n=op==bN and 1 or 2
eT=eT+n
if geo&fG~=0 and eS>>30==3 and F.colour~=nil and F.factor~=nil then
local key=F.colour.."/"..F.factor
F.tally[key]=(F.tally[key]or 0)+n
end
return
end
if op~=az and op~=aW and op~=b_ and op~=a0 then return end
local jY,jZ=word(cmd.w0),word(cmd.w1)
if op==az then
geo=(geo&bits(jY,0,24))|(jZ&0xFFFFFFFF)
elseif op==aW then
local iA=bits(jY,0,8)+1
local g4=32-bits(jY,8,8)-iA
if g4>=0 and iA<=32 then
local iB=((1<<iA)-1)<<g4
eS=(eS&~iB&0xFFFFFFFF)|(jZ&iB)
end
elseif op==b_ then
F.colour=jZ&0xFFFFFFFF
elseif bits(jY,16,8)==gp then
F.factor=jZ&0xFFFFFFFF
end
end)
F.total=F.total+eT
return eT
end
function G.forget_fog()
local F=G.FOG
F.key,F.queue,F.at,F.tally,F.total,F.done=nil,nil,1,{},0,false
F.colour,F.factor,F.value=nil,nil,nil
F.ver=F.ver+1
end
function G.fog_of(F)
local best,most=nil,0
for key,n in pairs(F.tally)do
if n>most or(n==most and best~=nil and key<best)then best,most=key,n end
end
if best==nil or F.total<=0 or most<F.total*G.FOG_SHARE then return nil end
local c,f=best:match("^(%d+)/(%d+)$")
c,f=tonumber(c),tonumber(f)
if c==nil or f==nil then return nil end
local function kO(v)return v>=0x8000 and v-0x10000 or v end
return{r=(c>>24)&0xFF,g=(c>>16)&0xFF,b=(c>>8)&0xFF,a=c&0xFF,
mul=kO((f>>16)&0xFFFF),off=kO(f&0xFFFF)}
end
function G.fog_step(lists)
local F=G.FOG
local iC,m=gNetworkPlayers[0],gMarioStates[0]
if iC==nil or m==nil then return false end
local key=tostring(iC.currLevelNum)..":"..tostring(iC.currAreaIndex)
if F.key~=key then
F.key,F.queue,F.at,F.tally,F.total,F.done=key,nil,1,{},0,false
F.colour,F.factor=nil,nil
end
if F.done then return true end
if F.queue==nil then
local area=m.area
local top=area~=nil and area.root~=nil and area.root.node or nil
if top==nil or not iC.currAreaSyncValid
or(type(area.index)=="number"and area.index~=iC.currAreaIndex)then
return false
end
F.queue={}
ap(top.children,F.queue,4096)
end
for _=1,lists or 4 do
local one=F.queue[F.at]
if one==nil then break end
F.at=F.at+1
G.fog_read(one.gfx,F)
end
if F.at<=#F.queue then return false end
F.done=true
local value=G.fog_of(F)
local same=(value==nil and F.value==nil)or(value~=nil and F.value~=nil
and value.r==F.value.r and value.g==F.value.g and value.b==F.value.b
and value.mul==F.value.mul and value.off==F.value.off)
if not same then
F.value=value
F.ver=F.ver+1
end
return true
end
local function inside(t,p)
local j_=4
for _,e in ipairs({{t.a,t.b},{t.b,t.c},{t.c,t.a}})do
local edge=sub(e[2],e[1])
local l0=ae(cross(edge,sub(p,e[1])),t.n)
if l0<-j_*d3(edge)then return false end
end
return true
end
function G.barycentric(t,p)
local v0,v1,v2=sub(t.b,t.a),sub(t.c,t.a),sub(p,t.a)
local kP,g5,kQ=ae(v0,v0),ae(v0,v1),ae(v1,v1)
local kR,kS=ae(v2,v0),ae(v2,v1)
local iD=kP*kQ-g5*g5
if math.abs(iD)<1e-9 then return 1/3,1/3,1/3 end
local wb=(kQ*kR-g5*kS)/iD
local wc=(kP*kS-g5*kR)/iD
local wa=1-wb-wc
if wa<0 or wb<0 or wc<0 then
wa,wb,wc=math.max(0,wa),math.max(0,wb),math.max(0,wc)
local s=wa+wb+wc
if s<=0 then return 1/3,1/3,1/3 end
wa,wb,wc=wa/s,wb/s,wc/s
end
return wa,wb,wc
end
function G.shade_at(t,p,cN)
local aE=t.mat
if aE.flat~=nil then
local iE=G.LIGHT_AMBIENT+G.LIGHT_DIFFUSE*math.max(0,ae(t.n,G.LIGHT_DIR))
return aE.flat[1]*iE,aE.flat[2]*iE,aE.flat[3]*iE,255
end
local iF,wb,iG=G.barycentric(t,p)
local a,b,c=t.a,t.b,t.c
local ar,q2,q3=aP(a,cN)
local q4,q5,q6=aP(b,cN)
local q7,q8,q9=aP(c,cN)
local ra,rc,rd=ar*iF+q4*wb+q7*iG,q2*iF+q5*wb+q8*iG,q3*iF+q6*wb+q9*iG
local l1,l2,l3,l4=nil,nil,nil,nil
local ed=aE.rec
if ed~=nil then
if ed.px==nil then G.texture_fill(ed)end
local au,oi,l5,bv,l6,oj=a.u,a.v,b.u,b.v,c.u,c.v
if a.gen~=nil then
au,oi=aQ(a,cN)
l5,bv=aQ(b,cN)
l6,oj=aQ(c,cN)
end
if ed.px and au~=nil and l5~=nil and l6~=nil and a.hasTc and b.hasTc and c.hasTc then
local s=(au*iF+l5*wb+l6*iG-aE.uls*8)/32
local tt=(oi*iF+bv*wb+oj*iG-aE.ult*8)/32
if aE.shifts~=0 then s=aE.shifts<=10 and s/(1<<aE.shifts)or s*(1<<(16-aE.shifts))end
if aE.shiftt~=0 then tt=aE.shiftt<=10 and tt/(1<<aE.shiftt)or tt*(1<<(16-aE.shiftt))end
l1,l2,l3,l4=G.filter_at(ed,aE,s,tt)
else
local eU=G.texture_mean(ed)
if eU~=nil then l1,l2,l3,l4=eU[1],eU[2],eU[3],255 end
end
end
return G.combine(aE,l1,l2,l3,l4,ra,rc,rd)
end
function G.cells_near(x,y,z,r)
local C=G.CELL
local out,iH={},{}
for i=math.floor((x-r)/C),math.floor((x+r)/C)do
for j=math.floor((y-r)/C),math.floor((y+r)/C)do
for k=math.floor((z-r)/C),math.floor((z+r)/C)do
local list=O.cells[i..","..j..","..k]
if list~=nil then
for _,t in ipairs(list)do
if not iH[t]then
iH[t]=true
out[#out+1]=t
end
end
end
end
end
end
return out
end
local function bG(o,d,t,ol)
local om,oo=sub(t.b,t.a),sub(t.c,t.a)
local h=cross(d,oo)
local a=ae(om,h)
if a>-1e-7 and a<1e-7 then return nil end
local f=1/a
local s0=sub(o,t.a)
local u=f*ae(s0,h)
if u<-1e-6 or u>1+1e-6 then return nil end
local q=cross(s0,om)
local v=f*ae(d,q)
if v<-1e-6 or u+v>1+1e-6 then return nil end
local gq=f*ae(oo,q)
if gq<=1e-3 or gq>ol then return nil end
return gq
end
function G.drawn_colour(oq,ot,ou,dx,dy,dz,kT)
if O.tris==0 then return nil end
local o,d={x=oq,y=ot,z=ou},{x=dx,y=dy,z=dz}
local C=G.CELL
local iI,hits={},{}
local function test(list)
for _,t in ipairs(list or{})do
if not iI[t]then
iI[t]=true
local gr=t.mat.cull or 0
local fH=ae(t.n,d)
if gr==0 or(gr==1 and fH<0)or(gr==-1 and fH>0)then
local gs=bG(o,d,t,kT)
if gs~=nil then hits[#hits+1]={t=t,depth=gs,q=add(o,scale(d,gs))}end
end
end
end
end
test(O.big)
local step=C/2
local cO=math.huge
local k=0
while k*step<=kT+step do
local rf,py,rg=oq+dx*k*step,ot+dy*k*step,ou+dz*k*step
local i,j,l=math.floor(rf/C),math.floor(py/C),math.floor(rg/C)
for _,c in ipairs({{0,0,0},{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}})do
test(O.cells[(i+c[1])..","..(j+c[2])..","..(l+c[3])])
end
for _,h in ipairs(hits)do
if h.depth<cO then cO=h.depth end
end
if cO<k*step-C then break end
k=k+1
end
if#hits==0 then return nil end
local l7=G.view()
local function iJ(j1,j2)
if math.abs(j1.depth-j2.depth)>1 then return j1.depth<j2.depth end
local ov,ow=j1.t.mat.layer or 1,j2.t.mat.layer or 1
if ov~=ow then return ov>ow end
return j1.t.k>j2.t.k
end
local first,fI=nil,nil
while#hits>0 do
local best=1
for i=2,#hits do
if iJ(hits[i],hits[best])then best=i end
end
local h=table.remove(hits,best)
local r,g,b,a=G.shade_at(h.t,h.q,l7)
local c=G.pack(math.min(255,r),math.min(255,g),math.min(255,b))
if first==nil then first,fI=c,h.depth end
if not h.t.mat.clear or a>G.SEE_THROUGH then return c,h.depth,G.tri_light(h.t)end
end
return first,fI
end
function G.tri_light(t)
if t==nil or t.a==nil or t.a.L==nil or t.n==nil or S.lightView==nil then return nil end
return G.light_factor(t.n.x,t.n.y,t.n.z,S.lightView)
end
function G.level_colour(x,y,z,rh,ri,rj,oA,rk,rl,dx,dy,dz)
local p={x=x,y=y,z=z}
local n={x=rh,y=ri,z=rj}
local o=oA~=nil and{x=oA,y=rk,z=rl}or nil
local d=dx~=nil and{x=dx,y=dy,z=dz}or nil
local hits,near,g6={},nil,math.huge
local function iK(ts)
for _,t in ipairs(ts or{})do
if math.abs(ae(t.n,n))>0.8 and math.abs(ae(t.n,sub(p,t.a)))<=G.PLANE_SLACK then
local q,eV=p,0
if o~=nil then
local kU=ae(t.n,d)
if math.abs(kU)>1e-6 then
eV=ae(t.n,sub(t.a,o))/kU
q=add(o,scale(d,eV))
end
end
if inside(t,q)or inside({a=t.a,b=t.c,c=t.b,n=scale(t.n,-1)},q)then
hits[#hits+1]={t=t,q=q,depth=eV}
else
local oB=scale(add(add(t.a,t.b),t.c),1/3)
local oC=d3(sub(oB,p))
if oC<g6 then near,g6={t=t,q=q},oC end
end
end
end
end
iK(G.cells_near(x,y,z,G.PLANE_SLACK))
iK(O.big)
local l8=G.view()
local function fJ(h)
local r,g,b,a=G.shade_at(h.t,h.q,l8)
return G.pack(math.min(255,r),math.min(255,g),math.min(255,b)),a
end
if#hits==0 then
if near==nil then return nil end
return(fJ(near))
end
local function iL(j3,j4)
if math.abs(j3.depth-j4.depth)>1 then return j3.depth<j4.depth end
local oD,oE=j3.t.mat.layer or 1,j4.t.mat.layer or 1
if oD~=oE then return oD>oE end
return j3.t.k>j4.t.k
end
local first=nil
while#hits>0 do
local best=1
for i=2,#hits do
if iL(hits[i],hits[best])then best=i end
end
local h=table.remove(hits,best)
local c,a=fJ(h)
if first==nil then first=c end
if not h.t.mat.clear or a>G.SEE_THROUGH then return c end
end
return first
end
local b5={
{"SURFACE_BURNING","texture_waterbox_lava"},
{"SURFACE_SHALLOW_QUICKSAND","ssl_quicksand"},{"SURFACE_DEEP_QUICKSAND","ssl_quicksand"},
{"SURFACE_INSTANT_QUICKSAND","ssl_quicksand"},{"SURFACE_DEEP_MOVING_QUICKSAND","ssl_quicksand"},
{"SURFACE_SHALLOW_MOVING_QUICKSAND","ssl_quicksand"},{"SURFACE_QUICKSAND","ssl_quicksand"},
{"SURFACE_MOVING_QUICKSAND","ssl_quicksand"},{"SURFACE_INSTANT_MOVING_QUICKSAND","ssl_quicksand"},
}
function G.surface_colour(g7)
if g7==nil then return nil end
for _,row in ipairs(b5)do
if rawget(_G,row[1])==g7 then
local iM=OF.util.optional("get_texture_info",nil,row[2])
local tex=type(iM)~="nil"and iM.texture or nil
local eW=tex~=nil and G.texture_mean(tex)or nil
if eW~=nil then return G.pack(eW[1],eW[2],eW[3])end
return nil
end
end
return nil
end
G.OBJECT_MODELS={}
function G.object_model(o)
local kV=o~=nil and o.header~=nil and o.header.gfx or nil
local root=kV~=nil and kV.sharedChild or nil
if root==nil then return nil end
local key=tostring(root._pointer or root)
local model=G.OBJECT_MODELS[key]
if model~=nil then return model end
model={}
local lists={}
ap(root,lists,512)
local order=0
local function l9(a,b,c,oF)
local n=U(cross(sub(b,a),sub(c,a)))
if n==nil then return false end
order=order+1
model[#model+1]={a=a,b=b,c=c,n=n,mat=oF,k=order}
return true
end
model.animated=lists.animated
for _,one in ipairs(lists)do
local first=#model+1
G.palette_read(one.gfx,one.layer,one.xf,l9)
if one.xf~=nil and one.xf.bill then
for k=first,#model do model[k].bill=true end
end
end
local r2=0
for _,t in ipairs(model)do
for _,v in ipairs({t.a,t.b,t.c})do r2=math.max(r2,v.x*v.x+v.y*v.y+v.z*v.z)end
end
model.radius=math.sqrt(r2)
G.OBJECT_MODELS[key]=model
return model
end
local function bH()
return{OBJ_LIST_SURFACE,OBJ_LIST_LEVEL,OBJ_LIST_POLELIKE,OBJ_LIST_DEFAULT}
end
function G.prefetch_objects(n)
if ag("obj_get_first")==nil or OBJ_LIST_SURFACE==nil then return true end
local read=0
for _,list in ipairs(bH())do
local o=list~=nil and obj_get_first(list)or nil
local guard=0
while o~=nil and guard<600 do
guard=guard+1
local g=o.header~=nil and o.header.gfx or nil
local root=g~=nil and g.sharedChild or nil
if root~=nil and G.OBJECT_MODELS[tostring(root._pointer or root)]==nil then
if read>=n then return false end
G.object_model(o)
read=read+1
end
o=obj_get_next(o)
end
end
return true
end
function G.object_colour(o,rm,rn,ro,dx,dy,dz,oG)
local model=G.object_model(o)
if model==nil or#model==0 then return nil end
local g=o.header.gfx
local sc,an,ps=g.scale,g.angle,g.pos
local rp=G.xf_compose({m={{sc.x,0,0},{0,sc.y,0},{0,0,sc.z}},t={0,0,0}},
G.node_xf({rotation=an,translation={x=ps.x,y=ps.y,z=ps.z}},0x015))
local o3,ma={x=rm,y=rn,z=ro},{x=dx,y=dy,z=dz}
local best,df=nil,oG
local pY,Y,Z=G.camera_axes()
local gt=nil
if pY~=nil then
gt={m={{pY.x*sc.x,pY.y*sc.x,pY.z*sc.x},{Y.x*sc.y,Y.y*sc.y,Y.z*sc.y},
{Z.x*sc.z,Z.y*sc.z,Z.z*sc.z}},t={ps.x,ps.y,ps.z}}
end
local kW=string.format("%.2f,%.2f,%.2f,%.0f,%.0f,%.0f,%.3f,%.3f,%.3f",ps.x,ps.y,ps.z,an.x,an.y,an.z,sc.x,sc.y,sc.z)
local aS=model.placed
if aS==nil or aS.sig~=kW or aS.obj~=o or model.hasBill then
aS={sig=kW,obj=o}
model.placed=aS
end
for i,t in ipairs(model)do
if t.bill then model.hasBill=true end
local use=(t.bill and gt~=nil)and gt or rp
local w=aS[i]
if w==nil then
local rq,rs,rt=G.xf_point(use,t.a.x,t.a.y,t.a.z)
local ru,by,rv=G.xf_point(use,t.b.x,t.b.y,t.b.z)
local rw,rA,rB=G.xf_point(use,t.c.x,t.c.y,t.c.z)
w={a={x=rq,y=rs,z=rt},b={x=ru,y=by,z=rv},c={x=rw,y=rA,z=rB}}
w.n=U(cross(sub(w.b,w.a),sub(w.c,w.a)))
aS[i]=w
end
local n=w.n
if n~=nil then
local gu=t.mat.cull or 0
local fK=ae(n,ma)
if gu==0 or(gu==1 and fK<0)or(gu==-1 and fK>0)then
local iN=bG(o3,ma,w,df)
if iN~=nil then
if w.mat==nil then
for key,v in pairs(t.a)do if w.a[key]==nil then w.a[key]=v end end
for key,v in pairs(t.b)do if w.b[key]==nil then w.b[key]=v end end
for key,v in pairs(t.c)do if w.c[key]==nil then w.c[key]=v end end
w.mat=t.mat
end
best,df=w,iN
end
end
end
end
if best==nil then return nil end
local r,rC,b=G.shade_at(best,add(o3,scale(ma,df)),G.view())
return G.pack(math.min(255,r),math.min(255,rC),math.min(255,b)),df
end
function G.objects_colour(oH,oI,oJ,dx,dy,dz,oK)
if ag("obj_get_first")==nil or OBJ_LIST_SURFACE==nil then return nil end
local best,cr=nil,oK
local blocks={}
for _,kX in pairs(T)do if G.obj_of(kX)~=nil then blocks[kX.obj]=true end end
local guard=0
for _,list in ipairs(bH())do
local o=list~=nil and obj_get_first(list)or nil
while o~=nil and guard<600 do
guard=guard+1
local g=o.header~=nil and o.header.gfx or nil
local flags=g~=nil and(g.node.flags or 0)or 0
if g~=nil and g.sharedChild~=nil and not blocks[o]and flags&(GRAPH_RENDER_ACTIVE or 1)~=0
and flags&(GRAPH_RENDER_INVISIBLE or 0x10)==0 then
local model=G.object_model(o)
if model~=nil and#model>0 and not model.animated then
local k=math.max(math.abs(g.scale.x),math.abs(g.scale.y),math.abs(g.scale.z))
local pZ=model.radius*k
local mb,mc,md=g.pos.x-oH,g.pos.y-oI,g.pos.z-oJ
local dg=mb*dx+mc*dy+md*dz
local rD=mb*mb+mc*mc+md*md-dg*dg
if dg+pZ>0 and dg-pZ<cr and rD<=pZ*pZ then
local c,iO=G.object_colour(o,oH,oI,oJ,dx,dy,dz,cr)
if c~=nil and iO<cr then best,cr=c,iO end
end
end
end
o=obj_get_next(o)
end
end
if best==nil then return nil end
return best,cr
end
function G.sample(oM,oN,oO,dx,dy,dz,mine)
local c,kind,t=G.sample_dry(oM,oN,oO,dx,dy,dz,mine)
if c==nil then return nil end
local oP=G.through_water(oM,oN,oO,dx,dy,dz,t,c)
if oP~=nil then return oP,kind,t end
return c,kind,t
end
function G.sample_dry(ox,oy,oz,dx,dy,dz,mine)
local aA,cs=math.huge,nil
for i=0,MAX_PLAYERS-1 do
if G.has_body(i)and(mine or i~=0)and OF.groups.same(i)then
local iP=T[am(i)]
local oQ=G.world_pose(i)
if iP~=nil and oQ~=nil then
local t,face,rE,rF,rG=G.ray_body(oQ,ox,oy,oz,dx,dy,dz,0)
if t~=nil and t<aA then
local kY=G.vertex_at(iP.M,face,rE,rF,rG)
if kY~=nil then aA,cs=t,iP.paint[kY]end
end
end
end
end
local kind=cs~=nil and"body"or nil
local ct=G.PICK_RANGE
local j5,oR,oS,rH,rI,rJ,j6,iQ=G.ray(ox,oy,oz,dx*ct,dy*ct,dz*ct)
local iR=j5~=nil and math.sqrt((j5-ox)^2+(oR-oy)^2+(oS-oz)^2)or math.huge
local oT,iS,dk=G.drawn_colour(ox,oy,oz,dx,dy,dz,math.min(ct,aA))
S.pickK=nil
if iQ~=nil and iR<aA and(iS==nil or iR<iS-2)then
local oU,oV=G.object_colour(iQ,ox,oy,oz,dx,dy,dz,iR+40)
if oU~=nil and oV<aA then return oU,"world",oV end
end
local kZ,oW=G.objects_colour(ox,oy,oz,dx,dy,dz,math.min(ct,aA,iS or math.huge))
if kZ~=nil then return kZ,"world",oW end
if oT~=nil and iS<aA then
S.pickK=dk
return oT,"world",iS
end
if j5~=nil and iR<aA then
local c=G.level_colour(j5,oR,oS,rH,rI,rJ,ox,oy,oz,dx,dy,dz)
if c==nil then c=G.surface_colour(j6)end
if c~=nil then aA,cs,kind=iR,c,"world"end
end
if cs==nil then return nil end
return cs,kind,aA
end
G.WATER_STEP=96
G.WATER_LOOKS={}
do
local j7={"texture_waterbox_water",0x96}
for _,name in ipairs({"LEVEL_BBH","LEVEL_CASTLE_COURTYARD","LEVEL_CASTLE_GROUNDS","LEVEL_CASTLE",
"LEVEL_CCM","LEVEL_HMC","LEVEL_SL","LEVEL_SSL","LEVEL_THI","LEVEL_TTM",
"LEVEL_WDW","LEVEL_COTMC","LEVEL_SA"})do
local level=rawget(_G,name)
if level~=nil then G.WATER_LOOKS[level]=j7 end
end
local function own(name,tex,j8)
local level=rawget(_G,name)
if level~=nil then G.WATER_LOOKS[level]={tex,j8}end
end
own("LEVEL_DDD","texture_waterbox_water",0xA0)
own("LEVEL_WF","texture_waterbox_water",0x78)
own("LEVEL_JRB","texture_waterbox_jrb_water",0xB4)
end
function G.water_look()
local oX=gNetworkPlayers[0]
local level=oX~=nil and oX.currLevelNum or nil
local gv=level~=nil and G.WATER_LOOKS[level]or nil
if gv==nil then return nil end
if OF.util.asks(OF.romhack,"place_ok")and OF.romhack.place_ok(level)~=true then return nil end
local iT=OF.util.optional("get_texture_info",nil,gv[1])
local tex=type(iT)~="nil"and iT.texture or nil
local iU=tex~=nil and G.texture_mean(tex)or nil
if iU==nil then return nil end
return iU,gv[2]/255
end
function G.through_water(oY,mf,oZ,dx,dy,dz,k_,under)
if dy>=0 or ag("find_water_level")==nil then return nil end
local function dQ(x,z)return tonumber(find_water_level(x,z))or-11000 end
if mf<dQ(oY,oZ)then return nil end
local step=G.WATER_STEP
local t=0
while t<k_ do
local nt=math.min(k_,t+step)
local x,y,z=oY+dx*nt,mf+dy*nt,oZ+dz*nt
local w=dQ(x,z)
if y<w then
local g8=(mf-w)/-dy
if g8<t-1 or g8>nt+1 then g8=nt end
local eX,a=G.water_look()
if eX==nil then return nil end
local r,g,b=eX[1],eX[2],eX[3]
if under~=nil then
local ur,ug,ub=G.unpack(under)
r,g,b=r*a+ur*(1-a),g*a+ug*(1-a),b*a+ub*(1-a)
end
local function byte(v)return math.max(0,math.min(255,math.floor(v+0.5)))end
return G.pack(byte(r),byte(g),byte(b)),g8
end
t=nt
end
return nil
end
local function ai()
return S.sw or 1920,S.sh or 1080
end
function G.cursor_ray()
local o_,o0=ai()
local rK,rL=S.cursor~=nil and S.cursor[1]or o_/2,S.cursor~=nil and S.cursor[2]or o0/2
if OF.forge==nil or OF.forge.screen_ray==nil then return nil end
return OF.forge.screen_ray(rK,rL,o_,o0)
end
G.PICK_SLACK=1.5
function G.sample_cursor()
local o1,o2=ai()
local o4,o5=S.cursor~=nil and S.cursor[1]or o1/2,S.cursor~=nil and S.cursor[2]or o2/2
if OF.forge==nil or OF.forge.screen_ray==nil then return nil end
local function at(x,y)
local o6,rM,rN,dx,dy,dz=OF.forge.screen_ray(x,y,o1,o2)
if o6==nil then return nil end
return G.sample(o6,rM,rN,dx,dy,dz,false)
end
local c,kind,t=at(o4,o5)
if c~=nil then return c,kind,t end
local k=G.PICK_SLACK
local best,b6,eY=nil,nil,math.huge
for _,o in ipairs({{k,0},{-k,0},{0,k},{0,-k}})do
local j9,g9,o7=at(o4+o[1],o5+o[2])
if j9~=nil and(o7 or math.huge)<eY then best,b6,eY=j9,g9,o7 or math.huge end
if j9~=nil and best==nil then best,b6=j9,g9 end
end
return best,b6,best~=nil and eY or nil
end
function G.cursor_target(ho,ka,kb,dx,dy,dz,kc,iV)
if ho==nil then ho,ka,kb,dx,dy,dz=G.cursor_ray()end
if ho==nil then return nil end
kc=kc or G.world_pose(0)
if kc==nil then return nil end
local t,face,lx,ly,lz=G.ray_body(kc,ho,ka,kb,dx,dy,dz,0)
if t==nil then
if iV then return nil end
return{ray={ho,ka,kb,dx,dy,dz}}
end
local M=G.mesh(G.detail())
if iV then
return{face=face,x=lx,y=ly,z=lz,vertex=G.vertex_at(M,face,lx,ly,lz),t=t}
end
return{ray={ho,ka,kb,dx,dy,dz},face=face,x=lx,y=ly,z=lz,
vertex=G.vertex_at(M,face,lx,ly,lz),t=t}
end
local function fL()
return T[aK()]
end
local function aG(changed)
if changed==nil or#changed==0 then return end
S.paintDirty=true
local iW=fL()
if iW~=nil and iW.vtx~=nil then c3(iW,changed)end
end
function G.ensure_paint()
local M=G.mesh(G.detail())
if S.paint==nil or#S.paint~=M.grid then
S.paint=G.blank(M)
S.undo={}
S.redo={}
end
end
function G.dab(target)
if target==nil or target.vertex==nil then
S.lastDab=nil
return 0
end
G.ensure_paint()
local M=G.mesh(G.detail())
local fM=G.BRUSHES[S.brush]or 14
local points={{target.x,target.y,target.z}}
if S.lastDab~=nil then
local a=S.lastDab
local d=math.sqrt((target.x-a[1])^2+(target.y-a[2])^2+(target.z-a[3])^2)
local steps=math.min(24,math.floor(d/math.max(2,fM*0.5)))
for k=1,steps do
local f=k/(steps+1)
points[#points+1]={a[1]+(target.x-a[1])*f,a[2]+(target.y-a[2])*f,
a[3]+(target.z-a[3])*f}
end
end
local all={}
local cu=S.erasing and G.blank_of(M)or nil
for _,p in ipairs(points)do
for _,iX in ipairs(G.brush(S.paint,M,p[1],p[2],p[3],fM,cu~=nil and-1 or S.colour))do
if cu~=nil then S.paint[iX]=cu[iX]end
all[#all+1]=iX
end
end
local k0=cu~=nil and type(target.vertex)=="number"and cu[target.vertex]or S.colour
if#all==0 and type(target.vertex)=="number"and S.paint[target.vertex]~=k0 then
S.paint[target.vertex]=k0
all[1]=target.vertex
end
S.lastDab={target.x,target.y,target.z}
aG(all)
return#all
end
G.STROKE_STEP=1.5
G.STROKE_MOST=96
function G.stroke(target)
local ee=S.cursor
local from=S.strokeFrom
S.strokeFrom=ee~=nil and{ee[1],ee[2]}or nil
local list={}
if from~=nil and ee~=nil and OF.util.asks(OF.forge,"screen_ray")then
local rO,rP=ai()
local dx,dy=ee[1]-from[1],ee[2]-from[2]
local n=math.min(G.STROKE_MOST,math.floor(math.sqrt(dx*dx+dy*dy)/G.STROKE_STEP))
local mg,ha=nil,false
for k=1,n do
local f=k/(n+1)
local o8,rQ,rR,rS,rT,rU=OF.forge.screen_ray(from[1]+dx*f,from[2]+dy*f,rO,rP)
if o8~=nil then
if not ha then mg,ha=G.world_pose(0),true end
if mg~=nil then list[#list+1]=G.cursor_target(o8,rQ,rR,rS,rT,rU,mg,true)end
end
end
end
list[#list+1]=target
return G.dab_points(list)
end
function G.dab_points(list)
G.ensure_paint()
local M=G.mesh(G.detail())
local dR=G.BRUSHES[S.brush]or 14
local mh=dR<(M.S or 6)
local k1=math.max(0.5,math.min(dR,M.S or 6)*0.5)
local all={}
local bi=S.lastDab
local own=false
for _,p in ipairs(list)do
if p~=nil and p.vertex~=nil then
local o9=bi==nil
or(p.x-bi[1])^2+(p.y-bi[2])^2+(p.z-bi[3])^2>=k1*k1
if o9 then
for _,pc in ipairs(G.brush(S.paint,M,p.x,p.y,p.z,dR,S.colour))do all[#all+1]=pc end
if mh and type(p.vertex)=="number"and S.paint[p.vertex]~=S.colour then
S.paint[p.vertex]=S.colour
all[#all+1]=p.vertex
end
if own then
bi[1],bi[2],bi[3]=p.x,p.y,p.z
else
bi,own={p.x,p.y,p.z},true
end
end
end
end
S.lastDab=bi
aG(all)
return#all
end
function G.remember_colour(c,W)
local a7=(W or S).recent
for i=#a7,1,-1 do
if a7[i]==c then table.remove(a7,i)end
end
table.insert(a7,1,c)
while#a7>G.RECENT do table.remove(a7)end
end
local function d1(h,s)
local a=h*2*math.pi
return math.cos(a)*s,math.sin(a)*s
end
function G.take_colour(c)
if c==nil then return false end
S.colour=c
local r,g,b=G.unpack(c)
S.hue,S.sat,S.val=G.to_hsv(r,g,b)
S.wheelAt={d1(S.hue,S.sat)}
G.remember_colour(c)
S.sampleFlash=S.frame
S.sampleAt=S.cursor~=nil and{S.cursor[1],S.cursor[2]}or nil
return true
end
function G.pick_under_cursor()
local rV=G.cursor_ray()
if rV==nil then return false end
S.pickK=nil
local c=G.sample_cursor()
if c==nil then
if OF.hud~=nil then
OF.hud.callout(O.done and OF.lang.t("No colour there")or OF.lang.t("Still reading the level"),"warn")
end
return false
end
c=G.square_on(c,S.pickK)
return G.take_colour(c)
end
G.PREVIEW_EVERY=6
function G.preview_frame()
S.previewAge=(S.previewAge or G.PREVIEW_EVERY)+1
if S.previewAge<G.PREVIEW_EVERY then return S.preview end
S.previewAge=0
S.preview=G.sample_cursor()
return S.preview
end
function G.fill_under_cursor(target)
if target==nil or target.vertex==nil then return false end
G.ensure_paint()
G.push_undo(S.undo,S.paint,S.redo)
aG(G.fill(S.paint,G.mesh(G.detail()),target.vertex,S.colour))
return true
end
local function cv(hb)
if hb==nil then return false end
S.paint=hb
S.paintDirty=true
local iY=fL()
if iY~=nil then
iY.paint=S.paint
ak(iY)
end
return true
end
function G.undo_once()
if S.paint==nil then return false end
S.redo=S.redo or{}
return cv(OF.canvas.snap_step(S.undo,S.redo,S.paint))
end
function G.redo_once()
if S.paint==nil or S.redo==nil then return false end
return cv(OF.canvas.snap_step(S.redo,S.undo,S.paint))
end
function G.open_paint(on)
if on==S.painting then return end
S.painting=on
S.wheel=false
S.stroke=false
S.lastDab=nil
S.strokeFrom=nil
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("camohunt",on)end
if on then
G.ensure_paint()
local rW,rX=ai()
S.cursor={rW/2,rX*0.45}
else
G.commit_paint()
end
end
local function d2()
local gw=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local cP=0
for _,b in ipairs({L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2})do
if OF.util.has_flag(gw,b)and not OF.util.has_flag(S.mouseWas,b)then cP=cP+b end
end
S.mouseWas=gw
return gw,cP
end
local function aM(by)
S.brush=(S.brush-1+by)%#G.BRUSHES+1
end
function G.paint_input(m)
local c=m.controller
local ef,gx=c.buttonPressed or 0,c.buttonDown or 0
local kd,ke=c.stickX or 0,c.stickY or 0
if S.yLatch and not OF.util.has_flag(gx,Y_BUTTON)then S.yLatch=false end
local dh,cw=d2()
local fN=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
local function aZ(button)return OF.util.has_flag(ef,button)end
if S.wheel then OF.input.claim_camera(m)end
if not S.wheel then
if aZ(L_JPAD or 0x0200)then aM(-1)end
if aZ(R_JPAD or 0x0100)then aM(1)end
if fN>0 then aM(1)elseif fN<0 then aM(-1)end
end
OF.input.lock_movement(m)
for _,b in ipairs({X_BUTTON,Y_BUTTON,L_TRIG,Z_TRIG,L_JPAD or 0x0200,R_JPAD or 0x0100})do OF.input.take(m,b)end
local bO=G.redo_button()
if bO~=nil then OF.input.take(m,bO)end
if S.wheel then
G.wheel_input(m,ef,gx,dh,cw,c,kd,ke)
return
end
local rY,rZ=ai()
if math.abs(kd)>6 or math.abs(ke)>6 then
local k=0.18+0.0035*math.max(math.abs(kd),math.abs(ke))
S.cursor[1]=math.max(0,math.min(rY,S.cursor[1]+kd*k))
S.cursor[2]=math.max(0,math.min(rZ,S.cursor[2]-ke*k))
end
if S.mouseAt~=nil and S.mouseMoved then
S.cursor[1],S.cursor[2]=S.mouseAt[1],S.mouseAt[2]
end
local target=G.cursor_target()
S.target=target
G.preview_frame()
local cQ,gy=L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4
if OF.util.has_flag(cw,cQ)and S.mouseAt~=nil then
local c0=G.paint_box_hit(S.mouseAt[1],S.mouseAt[2])
if c0~=nil then
S.boxHeld=true
if c0.kind=="recent"and S.recent[c0.k]~=nil then
G.take_colour(S.recent[c0.k])
elseif c0.kind=="brush"then
S.brush=c0.k
elseif c0.kind=="undo"then
G.undo_once()
elseif c0.kind=="redo"then
G.redo_once()
end
end
end
if S.boxHeld and not OF.util.has_flag(dh,cQ)then S.boxHeld=false end
local cR=OF.util.has_flag(dh,gy)
if cR~=(S.erasing==true)then S.stroke,S.lastDab,S.strokeFrom=false,nil,nil end
S.erasing=cR
local painting=OF.util.has_flag(gx,A_BUTTON)or cR
or(OF.util.has_flag(dh,cQ)and not S.boxHeld)
if painting then
if not S.stroke then
G.ensure_paint()
G.push_undo(S.undo,S.paint,S.redo)
S.stroke=true
S.lastDab=nil
S.strokeFrom=nil
end
G.stroke(target)
else
S.stroke=false
S.lastDab=nil
S.strokeFrom=nil
end
local aN=cw~=0
if(aZ(B_BUTTON)and not aN)or OF.util.has_flag(cw,M_MOUSE_BUTTON or 2)then
G.pick_under_cursor()
end
if aZ(X_BUTTON)and not aN then G.fill_under_cursor(target)end
if aZ(L_TRIG)and not aN then G.undo_once()end
if bO~=nil and aZ(bO)and not aN then G.redo_once()end
if aZ(Z_TRIG)then G.open_wheel()end
if aZ(Y_BUTTON)and not S.yLatch then
G.open_paint(false)
S.yLatch=true
end
end
function G.open_wheel()
S.wheel=true
S.wheelFrom=S.colour
S.recentAt=nil
local r,g,b=G.unpack(S.colour)
OF.cwheel.start(S,r,g,b,{title=OF.lang.t("COLOUR WHEEL"),recent=S.recent,unpack=G.unpack})
return true
end
function G.wheel_input(m,hp,mi,p_,pd,c,r_,r3,W)
W=W or S
if W.kind~="wheel"or W.recent==nil then
local r,g,b=G.hsv(W.hue or 0,W.sat or 0,W.val or 1)
local pe,pf,ph,at=W.hue,W.sat,W.val,W.wheelAt
OF.cwheel.start(W,r,g,b,{title=OF.lang.t("COLOUR WHEEL"),recent=W.recent or{},unpack=G.unpack})
W.hue,W.sat,W.val,W.wheelAt=pe or W.hue,pf or W.sat,ph or W.val,at or W.wheelAt
W.latch=false
end
local fO=OF.cwheel.input(W,m,{pressed=hp,down=mi,sx=r_,sy=r3})
W.colour=G.pack(G.hsv(W.hue,W.sat,W.val))
if fO=="keep"then
G.remember_colour(W.colour,W)
OF.cwheel.remember(G.unpack(W.colour))
W.took=true
W.wheel=false
elseif fO=="back"then
if W.wheelFrom~=nil then W.colour=W.wheelFrom end
W.took=false
W.wheel=false
end
end
function G.can_shoot()
if not G.running()then return false end
if OF.gamemodes.role(0)~=N()then return false end
if G.reveal_on()then return false end
return G.paint_left()<=0
end
function G.shot_ray()
local cz=gLakituState
local m=gMarioStates[0]
if cz==nil or cz.pos==nil or cz.focus==nil or m==nil then return nil end
local mj,mk,ml=cz.pos.x,cz.pos.y,cz.pos.z
local dx,dy,dz=cz.focus.x-mj,cz.focus.y-mk,cz.focus.z-ml
local l=math.sqrt(dx*dx+dy*dy+dz*dz)
if l<1 then return nil end
dx,dy,dz=dx/l,dy/l,dz/l
local t0=math.max(0,(m.pos.x-mj)*dx+(m.pos.y+80-mk)*dy+(m.pos.z-ml)*dz-60)
return mj+dx*t0,mk+dy*t0,ml+dz*t0,dx,dy,dz
end
function G.trace(iZ,i_,i0,dx,dy,dz)
local aB,cA,copy=G.SHOT_RANGE,nil,nil
local r=G.SHOT_RANGE
local pi,r4,r6=G.ray(iZ,i_,i0,dx*r,dy*r,dz*r)
if pi~=nil then aB=math.sqrt((pi-iZ)^2+(r4-i_)^2+(r6-i0)^2)end
for i=1,MAX_PLAYERS-1 do
if G.has_body(i)and OF.groups.same(i)then
local pj=G.world_pose(i)
local t=pj~=nil and G.ray_body(pj,iZ,i_,i0,dx,dy,dz,0)or nil
if t~=nil and t<aB then aB,cA,copy=t,i,nil end
for _,d in ipairs(G.decoys_of(i))do
local tc=G.ray_body(d.pose,iZ,i_,i0,dx,dy,dz,0)
if tc~=nil and(tc<aB or(cA==i and copy==nil and tc<=aB+G.COPY_TIE))then
aB,cA,copy=math.min(tc,aB),i,d.k
end
end
end
end
return cA,iZ+dx*aB,i_+dy*aB,i0+dz*aB,copy
end
function G.fire(m)
if S.ammo<=0 or S.frame-S.lastShot<G.shot_gap()then
if S.ammo<=0 then OF.gamemodes.cue("bad",nil,"chempty")else S.earlyMark=S.frame end
return false
end
local mm,pk,pl,dx,dy,dz=G.shot_ray()
if mm==nil then return false end
S.ammo=S.ammo-1
if not G.budget()and S.ammo==G.SHOTS-1 then S.ammoAt=S.frame end
S.lastShot=S.frame
local a8,r7,r8,r9,copy=G.trace(mm,pk,pl,dx,dy,dz)
S.shotN=S.shotN+1
local i1={ofp=G.PACKET_SHOT,g=aK(),n=S.shotN,x=math.floor(r7),
y=math.floor(r8),z=math.floor(r9),h=a8~=nil and 1 or 0}
G.take_tracer(i1)
OF.groups.send("MODE",OF.packet_stamp(i1),true)
OF.gamemodes.round_sound(SOUND_OBJ_SNUFIT_SHOOT or SOUND_GENERAL_SHORT_STAR)
if OF.util.asks(OF.wpnanim,"kick")then pcall(OF.wpnanim.kick,0,"blaster")end
if OF.util.asks(OF.shooter,"view_kick")then OF.shooter.view_kick()end
if a8~=nil then
local data={ofp=G.PACKET_HIT,v=am(a8),g=aK(),ox=mm,oy=pk,oz=pl,
dx=dx,dy=dy,dz=dz,c=copy,n=S.shotN}
if OF.packet_stamp~=nil then data=OF.packet_stamp(data)end
OF.util.send_to_player(a8,data)
if copy~=nil then
S.missMark=S.frame
if OF.util.asks(OF.hud,"callout")then OF.hud.callout(OF.lang.t("Only a copy"),"bad")end
return true,nil
end
S.hitAsk={v=am(a8),n=S.shotN,at=S.frame}
else
S.missMark=S.frame
end
return true,a8
end
function G.hit_confirmed(bI,kf)
local fP=S.hitAsk
if fP==nil or bI==nil or bI~=fP.v or kf~=fP.n then return false end
S.hitAsk=nil
if S.frame-fP.at>G.HIT_WAIT or S.frame<fP.at then return false end
S.hitMark=S.frame
if OF.util.asks(OF.hud,"callout")then OF.hud.callout(OF.lang.t("HIT!"),"good")end
if G.budget()then
S.ammo=math.min(G.shots_start(),S.ammo+1)
S.refundMark=S.frame
end
return true
end
function G.take_tracer(data)
if type(data)~="table"then return false end
local i2,n=tonumber(data.g),tonumber(data.n)
if i2==nil or n==nil then return false end
local i3=S.shotSeen[i2]
if i3~=nil and n<=i3 then return false end
S.shotSeen[i2]=n
local i=OF.util.local_from_global(i2)
local pm=i~=nil and gNetworkPlayers[i]or nil
local m=i~=nil and gMarioStates[i]or nil
if pm==nil or not pm.connected or m==nil then return false end
local pn,po,pp=G.shot_from(m,i)
S.tracers[#S.tracers+1]={from={pn,po,pp},
to={a3(data.x,0),a3(data.y,0),a3(data.z,0)},hit=tonumber(data.h)==1,
born=S.frame,mine=i==0}
if i~=0 then OF.gamemodes.round_sound_from(m.marioObj,SOUND_OBJ_SNUFIT_SHOOT or 0)end
if tonumber(data.h)~=1 then G.miss_splat(i2,pn,po,pp,a3(data.x,0),a3(data.y,0),a3(data.z,0))end
return true
end
function G.shot_from(m,i)
local sh=OF.shooter
if i==0 and OF.util.asks(sh,"fps_tip_world")then
local x,y,z=sh.fps_tip_world()
if x~=nil then return x,y,z end
end
if OF.util.asks(sh,"muzzle_tip")then
local ok,x,y,z=pcall(sh.muzzle_tip,m)
if ok and x~=nil then return x,y,z end
end
if i==0 and gLakituState~=nil and gLakituState.pos~=nil and S.eyes then
local pq,sd,se,dx,dy,dz=G.shot_ray()
if pq~=nil then return pq+dx*40,sd+dy*40-14,se+dz*40 end
end
return m.pos.x,m.pos.y+120,m.pos.z
end
G.SPLAT_COLOURS={{255,70,90},{70,200,255},{255,210,50},{120,255,110},
{230,110,255},{255,150,60}}
function G.miss_splat(pt,sf,si,sj,x,y,z)
if not OF.util.asks(OF.terrain,"decal")or not OF.util.asks(OF.terrain,"ray")then return false end
local dx,dy,dz=x-sf,y-si,z-sj
local fQ=math.sqrt(dx*dx+dy*dy+dz*dz)
if fQ<1 then return false end
dx,dy,dz=dx/fQ,dy/fQ,dz/fQ
local dS=OF.terrain.ray(x-dx*40,y-dy*40,z-dz*40,dx*80,dy*80,dz*80)
if dS==nil then return false end
local col=G.SPLAT_COLOURS[((pt or 0)%#G.SPLAT_COLOURS)+1]
return OF.terrain.decal("splat",dS.x,dS.y,dS.z,{nx=dS.nx,ny=dS.ny,nz=dS.nz,
size=110,color=col,yaw=(pt or 0)*1.3+fQ,life=2400,fade=150})
end
function G.read_shots()
for k=#S.tracers,1,-1 do
if S.frame-S.tracers[k].born>10 then table.remove(S.tracers,k)end
end
end
function G.begin_reveal(text,i4,a,b)
if not OF.util.is_host()or S.revealArgs~=nil then return false end
S.revealArgs={text=text,winner=i4,a=a,b=b}
S.revealAt=S.frame
S.reveal=G.reveal_stamp()
ab()
return true
end
function G.holding(fn,...)
local mn=OF.gamemodes
local real=mn.finish
mn.finish=function(text,i5,a,b)return G.begin_reveal(text,i5,a,b)end
local ok,pu=pcall(fn,...)
mn.finish=real
if not ok then error(pu,0)end
return true
end
function G.reveal_step()
local pv=S.revealArgs
if pv==nil then return false end
if S.frame-(S.revealAt or S.frame)>=G.reveal_frames()then
OF.gamemodes.finish(pv.text,pv.winner,pv.a,pv.b)
end
return true
end
function G.host_empty_step()
if not G.budget()or G.paint_left()>0 then
S.emptyFor=0
return false
end
local eg=OF.gamemodes.with_role(aa)
if#eg==0 then
S.emptyFor=0
return false
end
for _,e in ipairs(eg)do
local p=G.pose_of(e.localIndex)
if p==nil or p.ammo~=0 then
S.emptyFor=0
return false
end
end
S.emptyFor=S.emptyFor+1
if S.emptyFor<G.EMPTY_HOLD then return false end
local names={}
for _,e in ipairs(OF.gamemodes.with_role(aq))do
if e.np~=nil and e.np.name~=nil then names[#names+1]=e.np.name end
end
if#names==0 then return false end
return G.begin_reveal("Out of shots - the hiders win, @ never found.",{names=names},#names)
end
local function bj(i,j)
local a,b=gNetworkPlayers[i],gNetworkPlayers[j]
if a==nil or b==nil or not a.connected or not b.connected then return nil end
return OF.gamemodes.distance(i,j)
end
G.apart=bj
function G.sightings()
local cB=gLakituState
if cB==nil or cB.pos==nil or cB.focus==nil then return{}end
local kg,kh,ki=cB.pos.x,cB.pos.y,cB.pos.z
local eZ=U({x=cB.focus.x-kg,y=cB.focus.y-kh,z=cB.focus.z-ki})
if eZ==nil then return{}end
local out={}
for i=1,MAX_PLAYERS-1 do
local pA=G.has_body(i)and OF.groups.same(i)and G.world_pose(i)or nil
if pA~=nil then
local sk,sn,sp=G.to_world(pA,0,G.H/2,0)
local dx,dy,dz=sk-kg,sn-kh,sp-ki
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d>1 and d<=G.BRAVE_RANGE and(dx*eZ.x+dy*eZ.y+dz*eZ.z)/d>=G.BRAVE_CONE then
local pB,sq,ss=G.ray(kg,kh,ki,dx,dy,dz)
local clear=pB==nil
or math.sqrt((pB-kg)^2+(sq-kh)^2+(ss-ki)^2)>=d-G.BRAVE_SLACK
if clear then out[#out+1]=am(i)end
end
end
end
return out
end
function G.report_sightings()
local list=G.sightings()
if#list==0 then return false end
local data=OF.packet_stamp({ofp=G.PACKET_SEE,s=table.concat(list,",")})
if OF.util.is_host()then return G.credit_sightings(0,data)end
return OF.util.send_to_host(data,true)
end
function G.credit_sightings(from,data)
if not OF.util.is_host()or not G.running()or not G.brave_on()or G.reveal_on()then return 0 end
if type(data)~="table"or from==nil or data.r~=OF.packet_round()then return 0 end
if OF.gamemodes.role(from)~=N()or G.paint_left()>0 then return 0 end
local gz=0
for text in tostring(data.s or""):gmatch("%d+")do
local kj=tonumber(text)
local kk=OF.util.local_from_global(kj)
local d=kk~=nil and bj(from,kk)or nil
if d~=nil and d<=G.BRAVE_RANGE+800 and OF.gamemodes.role(kk)==J()then
local m=gMarioStates[kk]
local was=S.hostBrave[kj]
local kl=was~=nil and math.abs(m.pos.x-was.x)+math.abs(m.pos.y-was.y)
+math.abs(m.pos.z-was.z)<=G.BRAVE_STILL
if not kl then
S.hostBrave[kj]={x=m.pos.x,y=m.pos.y,z=m.pos.z,at=S.frame}
elseif S.frame-was.at>=G.BRAVE_EVERY-5 then
was.at=S.frame
OF.gamemodes.pay_escrow(kj,1+math.min(2,math.floor(d/G.BRAVE_FAR)))
gz=gz+1
end
end
end
return gz
end
function G.report_find(dT)
local mo=am(dT)
if mo==nil or mo<0 then return false end
local data=OF.packet_stamp({ofp=G.PACKET_FOUND,s=mo})
if OF.util.is_host()then return G.credit_find(0,data)end
return OF.util.send_to_host(data)
end
G.FIND_AGAIN=10*30
function G.credit_find(from,data)
if not OF.util.is_host()or not G.running()then return false end
if type(data)~="table"or from==nil or data.r~=OF.packet_round()then return false end
local dU=OF.util.local_from_global(tonumber(data.s)or-1)
if dU==nil or dU==from then return false end
if OF.gamemodes.role(dU)~=N()then return false end
local was=OF.gamemodes.role(from)
if was==""or was==OF.gamemodes.WAITING then return false end
local km=am(from)
if km==nil or km<0 then return false end
S.hostFound=S.hostFound or{}
local gA=S.hostFound[km]
if gA~=nil and S.frame-gA<G.FIND_AGAIN and S.frame>=gA then return false end
S.hostFound[km]=S.frame
return OF.gamemodes.pay_escrow(tonumber(data.s),G.FIND_POINTS)==true
end
function G.can_taunt()
return G.running()and G.taunt_rule()~="off"and OF.gamemodes.role(0)==J()
and S.K~=nil and not S.painting and G.paint_left()<=0 and not G.reveal_on()
end
function G.taunt_left()
return math.max(0,G.TAUNT_GAP-(S.frame-S.tauntAt))
end
function G.ask_taunt()
if not G.can_taunt()or G.taunt_left()>0 then return false end
S.tauntAt=S.frame
S.tauntSelfAt=S.frame
local pC=G.world_pose(0)
if pC~=nil then
G.taunt_noise(G.to_world(pC,0,G.H+30,0))
else
G.taunt_noise(nil)
end
local data=OF.packet_stamp({ofp=G.PACKET_TAUNT_ASK})
if OF.util.is_host()then return G.host_taunt(0,data)end
return OF.util.send_to_host(data)
end
function G.seeker_near(e_,kn)
for _,e in ipairs(OF.gamemodes.with_role(aa))do
local d=bj(e_,e.localIndex)
if d~=nil and d<=kn then return true end
end
return false
end
function G.host_taunt(from,data)
if not OF.util.is_host()or not G.running()or G.reveal_on()then return false end
if type(data)~="table"or from==nil or data.r~=OF.packet_round()then return false end
if G.taunt_rule()=="off"or G.paint_left()>1 then return false end
if OF.gamemodes.role(from)~=J()then return false end
local mp=am(from)
local i6=S.hostTaunt[mp]
if i6~=nil and S.frame-i6<G.TAUNT_GAP-15 then return false end
if not G.tell_taunt(from)then return false end
S.hostTaunt[mp]=S.frame
if G.taunt_rule()=="points"and G.seeker_near(from,G.TAUNT_NEAR)then
OF.gamemodes.pay_escrow(mp,G.TAUNT_POINTS)
end
return true
end
function G.tell_taunt(from)
if not OF.util.is_host()then return false end
local pD=G.world_pose(from)
if pD==nil then return false end
local x,y,z=G.to_world(pD,0,G.H+30,0)
S.tauntN=S.tauntN+1
local out=OF.packet_stamp({ofp=G.PACKET_TAUNT,g=am(from),n=S.tauntN,
x=math.floor(x),y=math.floor(y),z=math.floor(z)})
OF.groups.send("MODE",out)
G.show_taunt(out)
return true
end
function G.hunt_seconds()
local a9=OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed
a9=tonumber(a9)or 0
local left=G.paint_left()
if left>0 then
S.huntAt=a9+left
return nil
end
if S.huntAt==nil then S.huntAt=a9 end
return math.max(0,a9-S.huntAt)
end
function G.force_left()
local every=G.force_every()
local pE=G.hunt_seconds()
if every==nil or pE==nil or G.reveal_on()then return nil end
return every-pE%every
end
function G.host_force_step()
if not OF.util.is_host()or not G.running()or G.reveal_on()then
S.forceQueue={}
return 0
end
local every=G.force_every()
local pF=G.hunt_seconds()
if every==nil or pF==nil then return 0 end
local n=math.floor(pF/every)
if n>S.forceRound then
S.forceRound=n
local k=0
for _,e in ipairs(OF.gamemodes.with_role(aq))do
S.forceQueue[#S.forceQueue+1]={gi=am(e.localIndex),at=S.frame+k*G.FORCE_STAGGER}
k=k+1
end
end
local gB=0
for q=#S.forceQueue,1,-1 do
local e=S.forceQueue[q]
if S.frame>=e.at then
table.remove(S.forceQueue,q)
local mq=OF.util.local_from_global(e.gi)
if mq~=nil and OF.gamemodes.role(mq)==J()and G.tell_taunt(mq)then gB=gB+1 end
end
end
return gB
end
function G.decoy_text()
return table.concat(S.decoys,";")
end
local function ay()
local text=G.decoy_text()
if S.decoyText==text then return end
S.decoyText=text
OF.util.publish_row(0,G.DECOY_KEY,text)
end
G.publish_decoys=ay
function G.clear_decoys()
S.decoys={}
ay()
end
function G.decoy_left()
return math.max(0,G.DECOY_GAP-(S.frame-S.decoyAt))
end
function G.can_decoy()
return G.running()and G.decoy_most()>0 and OF.gamemodes.role(0)==J()
and OF.gamemodes.state()==OF.gamemodes.ACTIVE and S.K~=nil and not S.painting
and S.look==nil and not G.reveal_on()
end
function G.place_decoy()
if not G.can_decoy()or G.decoy_left()>0 then return false end
local pG=G.world_pose(0)
local text=pG~=nil and G.found_text(pG)or nil
if text==nil then return false end
while#S.decoys>=G.decoy_most()do table.remove(S.decoys,1)end
S.decoys[#S.decoys+1]=text
S.decoyAt=S.frame
ay()
OF.gamemodes.cue("good",nil,"chdecoy")
return true
end
function G.like_target()
if not G.reveal_on()or S.liked~=nil or OF.util.world_screen==nil or OF.hud==nil then return nil end
local sv,sA=OF.hud.screen()
local best,hc=nil,G.LIKE_REACH
for key,fR in pairs(T)do
local o=G.obj_of(fR)
if not fR.decoy and fR.owner~=nil and fR.owner~=0 and o~=nil then
local at={x=0,y=0,z=0}
if OF.util.world_screen({x=o.oPosX,y=o.oPosY+G.H+40,z=o.oPosZ},at)then
local d=math.sqrt((at.x-sv/2)^2+(at.y-sA/2)^2)
if d<hc then best,hc=fR.owner,d end
end
end
end
return best
end
function G.send_like()
local pH=G.like_target()
if pH==nil then return false end
local pI=am(pH)
S.liked=pI
S.likeMark=S.frame
local data=OF.packet_stamp({ofp=G.PACKET_LIKE,t=pI})
OF.gamemodes.cue("good",nil,"chlike")
if OF.util.is_host()then return G.host_like(0,data)end
return OF.util.send_to_host(data)
end
function G.host_like(from,data)
if not OF.util.is_host()or not G.reveal_on()or from==nil then return false end
if type(data)~="table"or data.r~=OF.packet_round()then return false end
local dV,to=am(from),tonumber(data.t)
if to==nil or to==dV or S.hostLiked[dV]then return false end
local sB=OF.util.local_from_global(to)
if sB==nil then return false end
S.hostLiked[dV]=true
S.hostLikes[to]=(S.hostLikes[to]or 0)+1
ab()
return true
end
function G.likes_of(sC)
local c1=OF.util.local_from_global(0)
local p=c1~=nil and G.pose_of(c1)or nil
return p~=nil and p.likes~=nil and p.likes[sC]or 0
end
local b7,bk={},0
local function b8(template,a,b)
local key=template.."\0"..tostring(a).."\0"..tostring(b)
local dW=b7[key]
if dW~=nil then return dW end
if bk>=64 then b7,bk={},0 end
dW=OF.lang.fill(template,a,b)
b7[key],bk=dW,bk+1
return dW
end
function G.hider_buttons()
local fS=nil
if OF.util.asks(OF.input,"opener")then
local ok,b=pcall(OF.input.opener)
if ok then fS=b end
end
local free={}
for _,b in ipairs({U_JPAD or 0x0800,R_JPAD or 0x0100,D_JPAD or 0x0400})do
if b~=fS then free[#free+1]=b end
end
return free[1],free[2]
end
local dX,eh=nil,nil
function G.redo_button()
if dX~=S.frame or dX==nil then
dX=S.frame
eh=G.hider_buttons()
end
return eh
end
function G.dpad_name(button)
return button==(U_JPAD or 0x0800)and"dpadup"or(button==(R_JPAD or 0x0100)and"dpadright"
or"dpaddown")
end
function G.dpad_chip(button)
local A=OF.hud~=nil and OF.hud.ACTIONS or nil
return A~=nil and A[G.dpad_name(button)]or{pad="DPAD",padText="^",key="D^"}
end
function G.dpad_words(button)
return button==(U_JPAD or 0x0800)and"D-pad up"or(button==(R_JPAD or 0x0100)and"D-pad right"
or"D-pad down")
end
function G.can_look()
return G.running()and OF.gamemodes.role(0)==J()and S.K~=nil and not S.painting
and OF.gamemodes.state()==OF.gamemodes.ACTIVE and OF.util.asks(OF.camera,"lend")
end
function G.seekers_here()
local out={}
for _,e in ipairs(OF.gamemodes.with_role(aa))do
if e.localIndex~=0 and bj(0,e.localIndex)~=nil then out[#out+1]=e.localIndex end
end
table.sort(out)
return out
end
function G.nearest_seeker()
local best,hd=nil,math.huge
for _,i in ipairs(G.seekers_here())do
local d=bj(0,i)
if d~=nil and d<hd then best,hd=i,d end
end
return best
end
local function c2()
local ms=gNetworkPlayers[0]
return ms~=nil and(tostring(ms.currLevelNum)..":"..tostring(ms.currAreaIndex))or"?"
end
function G.look_on()
if S.look~=nil or not G.can_look()then return false end
if not OF.camera.lend(G.LOOK_OWNER)then return false end
S.look={since=S.frame,where=c2()}
local s=G.nearest_seeker()
if s~=nil then OF.camera.lend_follow(s)end
return true
end
function G.cam_off(reason)
if S.look==nil then return false end
S.look=nil
S.lookEnded=S.frame
if OF.util.asks(OF.camera,"unlend")then OF.camera.unlend(G.LOOK_OWNER)end
return true,reason
end
function G.look_left()
if S.look==nil or OF.groups==nil or OF.groups.in_mode()then return false end
return G.cam_off("left")==true
end
hook_event(HOOK_UPDATE,function()G.look_left()end,{group="any"})
function G.look_following()
if S.look==nil or not OF.util.asks(OF.camera,"lend_following")then return nil end
return OF.camera.lend_following()
end
function G.look_switch()
if S.look==nil then return false end
if G.look_following()~=nil then return OF.camera.lend_follow(nil)end
local s=G.nearest_seeker()
if s==nil then
S.look.none=S.frame
return false
end
return OF.camera.lend_follow(s)
end
function G.look_cycle(by)
local list=G.seekers_here()
if S.look==nil or#list==0 then return false end
local now=G.look_following()
local at=0
for k,i in ipairs(list)do if i==now then at=k end end
local fT=((at-1+by)%#list)+1
if at==0 then fT=by>0 and 1 or#list end
return OF.camera.lend_follow(list[fT])
end
function G.look_step()
if S.look==nil then return false end
local i7=OF.util.asks(OF.camera,"lent_to")and OF.camera.lent_to()or nil
if not G.can_look()or c2()~=S.look.where or i7~=G.LOOK_OWNER then
return G.cam_off("rules")
end
return false
end
function G.look_input(m,i8)
local c=m.controller
OF.camera.lend_input(m)
local hq=c.buttonPressed or 0
local function bP(b)return b~=nil and OF.util.has_flag(hq,b)end
if bP(i8)then
G.cam_off("button")
elseif bP(Y_BUTTON or 0x0080)and not G.reveal_on()then
G.cam_off("paint")
G.open_paint(true)
S.yLatch=true
else
if bP(X_BUTTON or 0x0040)then G.look_switch()end
if G.look_following()~=nil then
if bP(L_TRIG or 0x0020)then G.look_cycle(-1)end
if bP(R_TRIG or 0x0010)then G.look_cycle(1)end
end
end
if bP(B_BUTTON or 0x4000)then G.ask_taunt()end
OF.input.claim(m,{A_BUTTON,B_BUTTON,Z_TRIG,L_TRIG,R_TRIG,X_BUTTON,Y_BUTTON,i8},"dead")
OF.input.claim_camera(m)
end
function G.show_taunt(data)
if type(data)~="table"or data.r~=OF.packet_round()then return false end
local i9,n=tonumber(data.g),tonumber(data.n)
if i9==nil or n==nil then return false end
if S.tauntSeen[i9]~=nil and n<=S.tauntSeen[i9]then return false end
S.tauntSeen[i9]=n
local li=OF.util.local_from_global(i9)
if li==nil or(li~=0 and bj(0,li)==nil)then return false end
local x,y,z=a3(data.x,0),a3(data.y,0),a3(data.z,0)
S.taunts[#S.taunts+1]={x=x,y=y,z=z,born=S.frame,owner=li}
if G.TAUNT_MARK and OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(x,y,z)end
local m=gMarioStates[li]
if li==0 and S.tauntSelfAt~=nil and S.frame-S.tauntSelfAt<=G.TAUNT_SELF then return true end
if m~=nil then G.taunt_noise(x,y,z)end
return true
end
function G.read_taunts()
for k=#S.taunts,1,-1 do
if S.frame-S.taunts[k].born>G.TAUNT_SHOW then table.remove(S.taunts,k)end
end
end
local function bJ(e0)
local row=gPlayerSyncTable[e0]
return tonumber(OF.util.row_score(row))or 0
end
G.points_of=bJ
function G.draw_blaster()
local H_=OF.hud
local sD,pJ=H_.screen()
local cx,cy=sD/2,pJ/2
local k2=S.frame-S.hitMark<14
local mt=S.frame-S.missMark<10
local cC=9+math.max(0,8-(S.frame-S.lastShot))*1.4
local ja=k2 and"good"or(mt and"bad"or"ink")
for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
H_.rect(cx+d[1]*cC-(d[1]==0 and 1 or(d[1]>0 and 0 or 9)),
cy+d[2]*cC-(d[2]==0 and 1 or(d[2]>0 and 0 or 9)),
d[1]==0 and 3 or 10,d[2]==0 and 3 or 10,"outline",160)
H_.rect(cx+d[1]*cC-(d[1]==0 and 0 or(d[1]>0 and 0 or 8)),
cy+d[2]*cC-(d[2]==0 and 0 or(d[2]>0 and 0 or 8)),
d[1]==0 and 1 or 8,d[2]==0 and 1 or 8,ja,240)
end
H_.rect(cx-1,cy-1,3,3,ja,255)
local jb,k3=G.shot_gap(),S.frame-S.lastShot
if k3<jb and H_.arc~=nil then
H_.arc(cx,cy,24,1,5,"outline",110,40)
H_.arc(cx,cy,24,k3/jb,3,"hunter",230,40)
S.readyMark=S.lastShot+jb
elseif S.frame-S.readyMark<10 and H_.arc~=nil then
local k=(S.frame-S.readyMark)/10
H_.arc(cx,cy,24+10*k,1,2,"good",220*(1-k),40)
end
local early=S.frame-S.earlyMark
if early<10 and H_.arc~=nil then
local ko=math.sin(early*2.4)*3*(1-early/10)
H_.arc(cx+ko,cy,30,1,2,"bad",220*(1-early/10),40)
end
if k2 then
local k=1-(S.frame-S.hitMark)/14
local o=7+(1-k)*6
H_.line(cx-o-9,cy-o-9,cx-o,cy-o,3,"good",255*k)
H_.line(cx+o+9,cy-o-9,cx+o,cy-o,3,"good",255*k)
H_.line(cx-o-9,cy+o+9,cx-o,cy+o,3,"good",255*k)
H_.line(cx+o+9,cy+o+9,cx+o,cy+o,3,"good",255*k)
end
local budget=G.budget()
local most=budget and G.shots_start()or G.SHOTS
local pw,k4=16,6
local total=most*pw+(most-1)*k4
local wide=math.max(total,budget and 300 or 0)
local pK,y0=cx-total/2,pJ-104
H_.plate(cx-wide/2-16,y0-26,wide+32,budget and 72 or 54,{alpha=0.88,strip="hunter"})
H_.text_centred(budget and OF.lang.t("SHOTS")or OF.lang.t("BLASTER"),cx,y0-22,"body","hunter",230)
for k=1,most do
local x=pK+(k-1)*(pw+k4)
if k<=S.ammo then
H_.rect(x,y0,pw,18,"hunter",255)
H_.rect(x,y0,pw,4,"ink",90)
else
H_.rect(x,y0,pw,18,"plateHi",220)
if not budget and k==S.ammo+1 then
local f=math.min(1,(S.frame-S.ammoAt)/G.SHOT_BACK)
H_.rect(x,y0+18*(1-f),pw,18*f,"hunter",120)
end
end
end
if budget then
local line=S.ammo<=0 and OF.lang.t("Out of shots")
or OF.lang.t("A miss costs a shot - a find gives it back")
H_.text_centred(line,cx,y0+24,"body",S.ammo<=0 and"bad"or"mute",220)
local back=S.frame-S.refundMark
if back<24 then
H_.text_centred("+1",pK+total+22,y0-4-back,"heading","good",255*(1-back/24))
end
end
end
G.TAUNT_MARK=false
G.CHARGE_BAR_W=120
function G.draw_charge()
local share=G.charge_share()
if share==nil or not OF.util.asks(OF.hud,"labelled_bar")then return false end
local sE,sF=OF.hud.screen()
OF.hud.labelled_bar(sE*0.5-G.CHARGE_BAR_W*0.5,sF*0.78,G.CHARGE_BAR_W,share,"target",
OF.lang.t("Jump"),{h=8})
return true
end
function G.draw_taunts()
local pL=OF.hud
if not G.TAUNT_MARK then return end
if OF.util.world_screen==nil then return end
for _,t in ipairs(S.taunts)do
local at={x=0,y=0,z=0}
local k=1-(S.frame-t.born)/G.TAUNT_SHOW
if k>0 and OF.util.world_screen({x=t.x,y=t.y+(1-k)*40,z=t.z},at)then
pL.diamond(at.x,at.y,26,"accent",200*k)
pL.text_centred("!",at.x,at.y-12,"heading","ink",255*k)
end
end
end
function G.draw_reveal()
local cS=OF.hud
local sw,tn=cS.screen()
local e1=0.75+0.25*math.sin(S.frame*0.3)
local fU=G.like_target()
if OF.util.world_screen~=nil then
for key,ei in pairs(T)do
local o=G.obj_of(ei)
local pM=ei.owner~=nil and gNetworkPlayers[ei.owner]or nil
if o~=nil and pM~=nil then
local at={x=0,y=0,z=0}
if OF.util.world_screen({x=o.oPosX,y=o.oPosY+G.H+40,z=o.oPosZ},at)then
local found=type(key)=="string"and key:sub(1,1)=="f"
if ei.decoy then
local jc={255,190,40}
cS.diamond(at.x,at.y,14,jc,200*e1)
cS.text_centred(OF.lang.t("copy"),at.x,at.y-26,"caption",jc,220)
else
local jd=found and{50,120,255}or{255,60,60}
local he=ei.owner==fU
cS.diamond(at.x,at.y,he and 30 or 22,jd,230*e1)
if he then cS.diamond(at.x,at.y,38,"accent",200*e1)end
local e2=G.likes_of(am(ei.owner))
local name=OF.util.display_name(pM.name or"?")
if e2>0 then name=OF.lang.fill("@ - @",name,e2==1 and OF.lang.t("1 like")
or OF.lang.fill("@ likes",tostring(e2)))end
cS.text_centred(name,at.x,at.y-34,"body",jd,255)
end
end
end
end
end
local w,x,y=420,sw/2-210,70
cS.plate(x,y,w,64,{alpha=0.92,strip="accent"})
cS.text_centred(OF.lang.t("THE REVEAL"),sw/2,y+8,"heading","accent",255)
cS.text_centred(OF.lang.t("red: never found - blue: found"),sw/2,y+38,"body","ink2",235)
G.draw_reveal_hints(fU)
local rows={}
for i=0,MAX_PLAYERS-1 do
local mu=gNetworkPlayers[i]
local k5=bJ(i)
local je=G.pose_of(i)
local pN=OF.gamemodes.role(i)~=N()or(je~=nil and je.found~=nil)
if mu~=nil and mu.connected and k5>0 and pN and OF.groups.same(i)then
rows[#rows+1]={name=OF.util.display_name(mu.name or"?"),pts=k5}
end
end
table.sort(rows,function(a,b)
if a.pts~=b.pts then return a.pts>b.pts end
return a.name<b.name
end)
if#rows>0 then
local n=math.min(5,#rows)
local py=y+74
cS.plate(x,py,w,34+n*26,{alpha=0.9,strip="runner"})
cS.text(OF.lang.t("IN PLAIN SIGHT"),x+16,py+8,"body","runner",255)
for k=1,n do
cS.text(rows[k].name,x+16,py+8+k*26,"body","ink",240)
cS.text(tostring(rows[k].pts),x+w-16,py+8+k*26,"body","good",240,"right")
end
end
end
function G.draw_reveal_hints(jf)
local mv,like=G.hider_buttons()
local rows={}
if OF.gamemodes.role(0)==J()and S.K~=nil then
rows[#rows+1]={G.dpad_chip(mv),S.look~=nil and OF.lang.t("Back to your block")
or OF.lang.t("Look around")}
end
if S.liked==nil then
rows[#rows+1]={G.dpad_chip(like),jf~=nil and OF.lang.t("Like this one")
or OF.lang.t("Aim at a block to like it")}
elseif S.frame-S.likeMark<60 then
rows[#rows+1]={G.dpad_chip(like),OF.lang.t("Liked!")}
end
if S.look~=nil then
for _,r in ipairs(G.legend_rows("look"))do
if r[2]~=OF.lang.t("Back to your block")then rows[#rows+1]=r end
end
end
if#rows>0 then G.draw_legend(OF.lang.t("THE REVEAL"),rows,"accent")end
end
function G.draw_look()
local fV=OF.hud
if S.look==nil or fV==nil then return end
local mw=fV.screen()
local pO=S.frame-S.look.since
local k=fV.envelope~=nil and fV.envelope(pO,8)or 1
local follow=G.look_following()
local line
if follow~=nil then
local pP=gNetworkPlayers[follow]
local d=bj(0,follow)
local name=pP~=nil and OF.util.display_name(pP.name or"?")or"?"
local k6=d~=nil and((d<600 and"right by")or(d<2000 and"near")or"far from")or nil
line=k6~=nil and b8("@ - @ your block",name,k6)or name
elseif S.look.none~=nil and S.frame-S.look.none<60 then
line=OF.lang.t("No seeker here - flying free")
else
line=OF.lang.t("Flying free - your block stays put")
end
local w=math.max(300,fV.ink_width(line,"body")+48)
local y=70-(1-k)*18
fV.plate(mw/2-w/2,y,w,62,{alpha=0.9*k,strip="runner"})
fV.text_centred(OF.lang.t("LOOKING AROUND"),mw/2,y+8,"heading","runner",255*k)
fV.text_centred(line,mw/2,y+36,"body",follow~=nil and"hunter"or"ink2",235*k)
end
function G.draw_tracers()
local mz=OF.hud
if OF.util.world_screen==nil then return end
for _,t in ipairs(S.tracers)do
local jg={x=0,y=0,z=0}
local fb={x=0,y=0,z=0}
local pQ=OF.util.world_screen({x=t.from[1],y=t.from[2],z=t.from[3]},jg)
local k7=OF.util.world_screen({x=t.to[1],y=t.to[2],z=t.to[3]},fb)
local k=1-(S.frame-t.born)/10
if pQ and k7 then
mz.line(jg.x,jg.y,fb.x,fb.y,3,t.hit and"good"or"hunter",200*k)
mz.line(jg.x,jg.y,fb.x,fb.y,1,"ink",230*k)
end
if k7 then mz.diamond(fb.x,fb.y,10+(1-k)*14,t.hit and"good"or"hunter",220*k)end
end
end
local function swatch(mA,x,y,w,c,k8)
local r,g,b=G.unpack(c)
mA.rect(x-2,y-2,w+4,w+4,k8 and"accent"or"outline",k8 and 255 or 200)
mA.rect(x,y,w,w,{r,g,b},255)
mA.rect(x,y,w,math.max(2,math.floor(w/6)),"ink",40)
end
function G.paint_box_rect(sG)
local w,h=344,156
return 28,sG-h-28,w,h
end
function G.paint_box_hit(mx,my)
local _,sH=ai()
local x,y,w,h=G.paint_box_rect(sH)
if mx<x or mx>x+w or my<y or my>y+h then return nil end
for k=1,math.min(G.RECENT,#S.recent)do
local pR=x+206+((k-1)%4)*32
local pS=y+48+math.floor((k-1)/4)*32
if mx>=pR-3 and mx<=pR+29 and my>=pS-3 and my<=pS+29 then return{kind="recent",k=k}end
end
local sI=x+150
for k=1,#G.BRUSHES do
local dx=sI-30+(k-1)*12
if mx>=dx-6 and mx<dx+6 and my>=y+32 and my<=y+52 then return{kind="brush",k=k}end
end
for _,b in ipairs(G.BOX_BUTTONS)do
if mx>=x+b.x and mx<x+b.x+b.w and my>=y+b.y and my<y+b.y+b.h then return{kind=b.kind}end
end
return{kind="box"}
end
G.BOX_BUTTONS={{kind="undo",word="Undo",x=206,y=118,w=62,h=28},
{kind="redo",word="Redo",x=272,y=118,w=62,h=28}}
function G.draw_paint_box()
local bT=OF.hud
local tp,sJ=bT.screen()
local x,y,w,h=G.paint_box_rect(sJ)
OF.canvas.dark_card(x,y,w,h,"Paint")
local E=OF.edge
local r,g,b=G.unpack(S.colour)
local bQ=math.max(0,1-(S.frame-S.sampleFlash)/14)
swatch(bT,x+16,y+48,80,S.colour,bQ>0)
if bQ>0 then bT.rect(x+10,y+42,92,92,"ink",110*bQ)end
local dY=G.BRUSHES[S.brush]or 14
local kp,by=x+150,y+88
bT.arc(kp,by,38,1,2,"plateHi",200,32)
bT.arc(kp,by,6+dY*0.75,1,3,{r,g,b},255,32)
bT.text_centred(OF.lang.fill("Brush @",tostring(dY)),kp,y+132,"body",E.PAPER,235)
for k=1,#G.BRUSHES do
local dx=kp-30+(k-1)*12
bT.rect(dx-2,y+40,5,5,k==S.brush and"accent"or"mute",230)
end
for k=1,math.min(G.RECENT,#S.recent)do
local sK=x+206+((k-1)%4)*32
local sL=y+48+math.floor((k-1)/4)*32
swatch(bT,sK,sL,26,S.recent[k],S.recent[k]==S.colour)
end
for _,b in ipairs(G.BOX_BUTTONS)do
local can=(b.kind=="undo"and#(S.undo or{})>0)or(b.kind=="redo"and#(S.redo or{})>0)
bT.rect(x+b.x,y+b.y,b.w,b.h,E.CELL,255)
bT.text_in(OF.lang.t(b.word),x+b.x,y+b.y,b.w,b.h,"body",can and E.PAPER or E.MUTE,255)
end
if not S.wheel then G.draw_legend("Keys",G.legend_rows("paint"),"dark")end
if S.cursor~=nil and not S.wheel then
local jh,ji=S.cursor[1],S.cursor[2]
local on=S.target~=nil and S.target.vertex~=nil
local cT=10+dY*1.2
bT.arc(jh,ji,cT+1,1,4,"outline",170,28)
bT.arc(jh,ji,cT,1,2,on and{r,g,b}or"ink",255,28)
bT.rect(jh-1,ji-1,3,3,"ink",255)
if S.preview~=nil then
local sM,sN,sO=G.unpack(S.preview)
bT.rect(jh+cT+5,ji-cT-13,16,16,"outline",200)
bT.rect(jh+cT+6,ji-cT-12,14,14,{sM,sN,sO},255)
end
if bQ>0 and S.sampleAt~=nil then
bT.arc(S.sampleAt[1],S.sampleAt[2],18+(1-bQ)*30,1,4,{r,g,b},255*bQ,28)
end
end
end
G.WHEEL_ART="of_hud_wheel"
function G.draw_ring(sP,sQ,sR,pT,mB,c,kq)
return OF.cwheel.ring_rows(sP,sQ,sR,pT,mB,c,kq)
end
function G.draw_wheel(W,title)
W=W or S
if title~=nil then W.title=title end
return OF.cwheel.draw(W)
end
G.LEGEND_FULL_SECS=12
function G.hider_legend_rows()
local rows=G.legend_rows("drive")
local t=OF.util.asks(OF.gamemodes,"since_start")and OF.gamemodes.since_start()or 0
if t<G.LEGEND_FULL_SECS then return rows end
local short={rows[1]}
for i=6,#rows do short[#short+1]=rows[i]end
return short
end
function G.draw_hider_hints()
G.draw_legend(OF.lang.t("HIDER"),G.hider_legend_rows(),"runner")
end
function G.brush_chips()
local jj=OF.hud
local A=jj~=nil and jj.ACTIONS or{}
if jj~=nil and type(jj.glyph_set)=="function"and jj.glyph_set()=="kbm"then
return{pad="DPAD",padText="<",mouse="scroll",key="D<"}
end
return{A.dpadleft or{pad="DPAD",padText="<",key="D<"},
A.dpadright or{pad="DPAD",padText=">",key="D>"}}
end
function G.legend_rows(which)
if which=="paint"then
if OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"then
return{
{{pad="A",mouse="left"},OF.lang.t("Paint - click a colour in the box to take it")},
{{pad="B",mouse="right"},OF.lang.t("Erase")},
{{pad="B",mouse="middle"},OF.lang.t("Take a colour")},
{"X",OF.lang.t("Fill")},
{G.brush_chips(),OF.lang.t("Brush size")},
{"L",OF.lang.t("Undo")},
{G.dpad_chip(G.redo_button()),OF.lang.t("Redo")},
{"Z",OF.lang.t("Colour wheel")},
{"Y",OF.lang.t("Done")},
}
end
return{
{{pad="A",mouse="left"},OF.lang.t("Paint")},
{{pad="B",mouse="right"},OF.lang.t("Take a colour")},
{"X",OF.lang.t("Fill")},
{G.brush_chips(),OF.lang.t("Brush size")},
{"L",OF.lang.t("Undo")},
{G.dpad_chip(G.redo_button()),OF.lang.t("Redo")},
{"Z",OF.lang.t("Colour wheel")},
{"Y",OF.lang.t("Done")},
}
elseif which=="wheel"then
return OF.cwheel.legend_rows("wheel")
end
local jk,copy=G.hider_buttons()
if which=="look"then
local rows={{G.dpad_chip(jk),OF.lang.t("Back to your block")}}
if G.look_following()~=nil then
rows[#rows+1]={"X",OF.lang.t("Fly free")}
rows[#rows+1]={{"L","R"},OF.lang.t("Other seeker")}
rows[#rows+1]={OF.hud.ACTIONS.camera,OF.lang.t("Turn round them")}
else
rows[#rows+1]={"X",OF.lang.t("Follow a seeker")}
rows[#rows+1]={OF.hud.ACTIONS.move,OF.lang.t("Fly")}
rows[#rows+1]={OF.hud.ACTIONS.camera,OF.lang.t("Look")}
rows[#rows+1]={{"R","L"},OF.lang.t("Up / down")}
rows[#rows+1]={"A",OF.lang.t("Hold: faster")}
end
if not G.reveal_on()then rows[#rows+1]={"Y",OF.lang.t("Paint")}end
if G.can_taunt()then
local left=G.taunt_left()
rows[#rows+1]={{pad="B",key="Punch"},left>0
and OF.lang.fill("Taunt in @",tostring(math.ceil(left/30)))or OF.lang.t("Taunt")}
end
return rows
end
local rows={
{"Y",OF.lang.t("Paint")},
{"A",OF.lang.t("Jump and stick to walls")},
{"X",OF.lang.t("Flat / upright")},
{{pad="L",key="L"},OF.lang.t("+ stick: turn/tilt")},
{G.dpad_chip(jk),OF.lang.t("Look around")},
}
if G.decoy_most()>0 then
local left=G.decoy_left()
rows[#rows+1]={G.dpad_chip(copy),left>0
and b8("Copy in @",math.ceil(left/30))
or b8("Copy (@)",#S.decoys.."/"..G.decoy_most())}
end
if G.taunt_rule()~="off"and G.paint_left()<=0 then
local left=G.taunt_left()
rows[#rows+1]={{pad="B",key="Punch"},left>0
and OF.lang.fill("Taunt in @",tostring(math.ceil(left/30)))or OF.lang.t("Taunt")}
end
return rows
end
G.LEGEND_LINE=25
function G.draw_legend(title,rows,gC)
local bK=OF.hud
if bK==nil or rows==nil or#rows==0 then return nil end
local pU,mC=bK.screen()
local size=bK.HINT_SIZE
local k9=bK.glyph_set()
local pad,la=bK.S.s3,bK.S.s2
local function hf(g)
if type(g)=="table"and g[1]~=nil and g.pad==nil then return g end
return{g}
end
local di,e3=0,0
for _,row in ipairs(rows)do
local w=0
for i,g in ipairs(hf(row[1]))do
if i>1 then w=w+bK.S.s1 end
w=w+bK.glyph_width(g,size,k9)
end
if w>di then di=w end
local ww=bK.ink_width(row[2],"caption")
if ww>e3 then e3=ww end
end
local dark=gC=="dark"
local cD=title~=nil and 26 or 0
if dark then cD=math.floor((OF.canvas.CARD.band+OF.canvas.CARD.kick)*OF.edge.unit())-pad end
local w=math.floor(pad*2+di+la+e3+3)
w=math.max(w,title~=nil and math.floor(bK.ink_width(title,"body")+pad*2+3)or 0)
local h=math.floor(pad*2+cD+#rows*G.LEGEND_LINE-(G.LEGEND_LINE-size))
local x=math.floor(pU-bK.MARGIN-w)
local y=math.floor(mC/2-h/2)
if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local _,top=OF.util.round_meter_box(pU,mC)
y=math.max(bK.MARGIN,math.floor(top-2*mC/240-h-2))
end
local e4=y+pad
if dark then
OF.canvas.dark_card(x,y,w,h,title)
e4=e4+cD
else
bK.plate(x,y,w,h,{alpha=0.93,strip=gC or"runner",right=true})
if title~=nil then
bK.text(title,x+pad,e4-2,"body",gC or"runner",255)
e4=e4+cD
end
end
for _,row in ipairs(rows)do
local jl=x+pad
for i,g in ipairs(hf(row[1]))do
if i>1 then jl=jl+bK.S.s1 end
jl=jl+bK.glyph(g,jl,e4,size,255,k9)
end
bK.text_mid(row[2],x+pad+di+la,e4+size/2,"caption",dark and OF.edge.PAPER or"ink2",240,
"left")
e4=e4+G.LEGEND_LINE
end
G.legendBox={x=x,y=y,w=w,h=h}
return x,y,w,h
end
local mode={
key="camohunt",
ownBody=function(sS)local r=OF.gamemodes.role(sS)return r~=nil and r~="a seeker"end,
contract={
nameTag="off",
late="play",
afk=false,
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Hiders are painted blocks: paint yourself into the level and stay unseen. Seekers shoot the blocks - a shot copy only pops.",
},
enemiesIgnore=true,
marking={players=false},
noNametags=true,
allActs=true,
catchers={[aa]=true},
shotsOnly=true,
catchChime=true,
seekerMetal=true,
sideLists=true,
name="Camo Hunt",
blurb="paint your block to vanish into the level - the seekers shoot whatever looks wrong",
aims={
[aa]="Shoot what looks wrong. A miss costs a shot, a find gives it back and scores.",
[aq]="Paint your block like the level and hide where they look - that scores.",
["out"]="You were found - watch the rest of it.",
},
how="Hiders are thin blocks painted in the level's colours.\n"
.."Y opens the paint box; B there picks up a colour.\n"
.."Your block climbs walls and ceilings; A jumps and sticks.\n"
.."On a wall hold A to charge the jump; a tap lets go.\n"
.."Crouch + stick turns and tilts it; X lays it flat or up.\n"
.."B taunts: a sound from your block.\n"
.."A D-pad button looks around while your block stays put,\n"
.."another leaves a copy: a shot into it only pops it.\n"
.."Hiders do not see each other's blocks until the end.\n"
.."Seen by a seeker, not found: you score every second.\n"
.."Seekers wait while the hiders paint, then shoot with R.\n"
.."Seekers stick to walls too, always; L aims, X their view.\n"
.."A miss costs a shot; a find gives it back and scores.\n"
.."At the end the blocks light up: red unfound, blue found.",
minPlayers=2,
hackOk=true,
maps="anywhere",
roomsOut=setmetatable({},{
__index=function(_,i)
if G.roomsOutList==nil and OF.gm_single_level_rooms_out~=nil then
G.roomsOutList=OF.gm_single_level_rooms_out({
"bowser1","bowser2","bowser3","the_plate","ice_donut",
"desert_cage","tower","wmotr","aquarium",
{level=LEVEL_CCM,area=2},{level=LEVEL_TTM,area=2},
{level=LEVEL_PSS,area=1},
{level=LEVEL_DDD,area=1},
})
end
return G.roomsOutList~=nil and G.roomsOutList[i]or nil
end,
__len=function(self)
if G.roomsOutList==nil then local _=self[1]end
return G.roomsOutList~=nil and#G.roomsOutList or 0
end,
}),
mainCourses=true,
vanillaOnly=true,
cheatsGiven=type(OF.gamemodes.water_rule)=="function"and OF.gamemodes.water_rule("hide")or nil,
noDozing=true,
room={sweep={"cannons"},rules={interactions=0}},
music=SEQ_LEVEL_UNDERGROUND,
defaultLimit=4*60,
target={name="seconds on the clock",
asks="How long the round runs",
help="the painting time is part of it",
clock=true,
default=4*60,
min=120,max=600,step=30},
caps={tiebreak=false,noTags=true},
outWord="FOUND",
lastWord="LAST BLOCK",
options={
{key="seekers",name="How many of you seek",
help="the share of the lobby with a blaster",
choices={
{key="sized",name="by the size of the lobby",
help="1 seeker to 4 players, 2 from 5, 3 from 8"},
{key="quarter",name="one in four",
help="about a quarter - never more than three"},
{key="third",name="one in three",
help="a faster search"},
{key="half",name="one in two",
help="half the lobby shooting"},
{key="one",name="one, however many are playing",
help="one seeker against the whole level"},
}},
{key="scatter",name="Painting time",
help="the seekers wait and cannot see out",
choices={
{key="sixty",name="a minute",
help="time for a careful coat and a good wall"},
{key="forty",name="forty seconds",
help="quick hands"},
{key="twenty",name="twenty seconds",
help="one colour and run"},
}},
{key="caught",name="A hider who is found",
help="what being shot costs you",
choices={
{key="seeks",name="seeks with them",
help="infection: the hunt grows with every find"},
{key="out",name="is out, and the last one hiding wins",
help="the last block left takes the round"},
}},
{key="shots",name="The seekers' shots",
help="how the blaster is loaded",
choices={
{key="six",name="six - a miss costs one, a find gives it back",
help="nothing refills; every seeker empty and the hiders win"},
{key="three",name="three - a miss costs one, a find gives it back",
help="every shot a decision"},
{key="refill",name="six, one back every few seconds",
help="the old blaster: misses cost nothing for long"},
}},
{key="brave",name="Points for hiding in plain sight",
help="a block seen but not found scores every second",
choices={
{key="on",name="on",help="the farther the seeker, the more; moving scores nothing"},
{key="off",name="off",help="hide anywhere, no points"},
}},
{key="taunts",name="Taunts",
help="B makes a hider's block call out and puff",
choices={
{key="points",name="on, and they score",
help="a taunt with a seeker near scores three"},
{key="on",name="on, just to tease",help="no points"},
{key="off",name="off",help="nobody taunts"},
}},
{key="forcetaunt",name="Forced taunts",
help="every block calls out on its own, sound only",
choices={
{key="sixty",name="every minute",help="a lead for the seekers, no marker"},
{key="fortyfive",name="every 45 seconds",help="good with found hiders seeking"},
{key="ninety",name="every 90 seconds",help="for quiet, careful rounds"},
{key="off",name="off",help="a block calls out only when its hider taunts"},
}},
{key="shotgap",name="Time between shots",
help="how long the blaster takes to fire again",
choices={
{key="two",name="two seconds",help="every shot a decision"},
{key="one",name="one second",help="a quicker hunt"},
{key="quick",name="a third of a second",help="the old blaster"},
}},
{key="decoys",name="Decoy copies",
help="a hider leaves copies; a shot into one only pops it",
choices={
{key="two",name="two each",help="five seconds between two"},
{key="one",name="one each",help="one copy out at a time"},
{key="off",name="off",help="no copies"},
}},
{key="reveal",name="The reveal",
help="how long everybody walks round the spots at the end",
choices={
{key="fifteen",name="fifteen seconds",help="time to walk past a few and like one"},
{key="six",name="six seconds",help="a quick look"},
{key="thirty",name="thirty seconds",help="a long walk round"},
}},
},
}
G.mode=mode
function mode.weapon(mD)
if OF.gamemodes.role(mD)==N()then return"blaster"end
return nil
end
mode.gunMoves=false
G.VIEW_KEY="ofChSeekView"
function G.seeker_third()
if S.third==nil then
local v=OF.util.asks(OF.util,"stored_integer")and OF.util.stored_integer(G.VIEW_KEY,0)or 0
S.third=v==1
end
return S.third==true
end
function G.toggle_view()
S.third=not G.seeker_third()
if OF.util.asks(OF.util,"store_integer")then OF.util.store_integer(G.VIEW_KEY,S.third and 1 or 2)end
return S.third
end
function G.wants_eyes(jm)
if not G.running()then return false end
if(jm or 0)==0 and G.seeker_third()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(jm or 0)~=N()then return false end
if G.reveal_on()or S.killCam~=nil then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
return true
end
mode.fpsOn=function(mE)return G.wants_eyes(mE)end
mode.climbViewAside=function(m)return G.climb_view_aside(m)end
function G.eyes_step()
local want=G.wants_eyes(0)
if want==(S.eyes==true)then return false end
if not OF.util.asks(OF.modifiers,"wear_eyes")then return false end
OF.modifiers.wear_eyes(want)
S.eyes=want or nil
return true
end
function G.eyes_off()
if S.eyes and OF.util.asks(OF.modifiers,"wear_eyes")then OF.modifiers.wear_eyes(false)end
S.eyes=nil
end
function mode.glows(e5)
if OF.gamemodes.role(e5)==N()then return"hunter"end
return nil
end
mode.target.auto=function(n)
return n>=9 and 300 or 240
end
function mode.setup(players,bR)
if bR~=nil and OF.gamemodes.auto_target~=nil then
bR.target=OF.gamemodes.auto_target(mode,players,bR)
end
OF.hunt.setup(players,bR,mode)
end
function mode.on_start()
OF.hunt.on_start()
G.cam_off("start")
av()
G.clear_bodies()
S.paint=nil
G.ensure_paint()
ab()
if OF.util.asks(OF.markers,"set_hide_veto")then
OF.markers.set_hide_veto(function(i)return G.has_body(i)end)
end
end
mode.seat={
take=function(e6)
local g=OF.gamemodes.global_of(e6)
if g==nil then return nil end
local kept={likes=S.hostLikes[g],liked=S.hostLiked[g]}
S.shotSeen[g],S.tauntSeen[g],S.hostBrave[g],S.hostTaunt[g]=nil,nil,nil,nil
if S.hostFound~=nil then S.hostFound[g]=nil end
S.hostLikes[g],S.hostLiked[g]=nil,nil
return kept
end,
give=function(e7,kept,mF)
local g=OF.gamemodes.global_of(e7)
if g==nil or mF~="back"or type(kept)~="table"then return end
S.hostLikes[g],S.hostLiked[g]=kept.likes,kept.liked
end,
}
function mode.late_join(e8)
return OF.hunt.late_join(e8)
end
function mode.caught_role(e9)
if OF.hunt==nil or OF.hunt.caught_role==nil then return nil end
return OF.hunt.caught_role(e9)
end
function mode.caught_out()
if OF.hunt==nil or OF.hunt.caught_out==nil then return false end
return OF.hunt.caught_out()
end
function G.keep_body(m)
if m==nil then return end
local want=G.running()and OF.gamemodes.role(0)==J()
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
if want and(S.K==nil or(G.ACT_BODY~=nil and OF.act.of(m)~=G.ACT_BODY))then
G.enter_body(m)
elseif not want and S.K~=nil then
G.leave_body(m)
G.open_paint(false)
end
end
function mode.update()
OF.hunt.update()
local m=gMarioStates[0]
if m==nil then return end
G.keep_body(m)
local role=OF.gamemodes.role(0)
local dZ=role==N()
if dZ and not S.seekerWas then
S.ammo=G.budget()and G.shots_start()or G.SHOTS
S.ammoAt=S.frame
end
S.seekerWas=dZ
if not G.budget()and S.ammo<G.SHOTS and S.frame-S.ammoAt>=G.SHOT_BACK then
S.ammo=S.ammo+1
S.ammoAt=S.frame
end
if dZ and G.brave_on()and G.can_shoot()and S.frame%G.BRAVE_EVERY==0 then
G.report_sightings()
end
local jn=G.points_of(0)
if S.scoreWas~=nil and jn>S.scoreWas then
S.scoreAt=S.frame
S.scoreGain=jn-S.scoreWas
end
S.scoreWas=jn
if S.painting and(role~=J()or G.reveal_on())then G.open_paint(false)end
G.look_step()
if role~=J()and#S.decoys>0 then G.clear_decoys()end
G.hunt_seconds()
ab()
G.keep_trail()
G.kill_cam_step()
G.eyes_step()
end
function mode.before_mario_update(m)
OF.hunt.before_mario_update(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return end
if G.kill_cam_input(m)then return end
local role=OF.gamemodes.role(0)
local c=m.controller
local gD,bS=G.hider_buttons()
local function cE(b)return b~=nil and OF.util.has_flag(c.buttonPressed or 0,b)end
if G.reveal_on()and not(role==J()and S.K~=nil)then
if cE(bS)and not(OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active())then
G.send_like()
OF.input.take(m,bS)
end
end
if role==J()and S.K~=nil then
if S.painting then
G.paint_input(m)
return
end
if S.look~=nil then
G.look_input(m,gD)
return
end
if cE(gD)then
OF.input.take(m,gD)
if G.look_on()then
OF.input.claim(m,{},"dead")
return
end
end
if G.reveal_on()then
if cE(bS)then
G.send_like()
OF.input.take(m,bS)
end
return
end
if cE(bS)then
G.place_decoy()
OF.input.take(m,bS)
end
if S.yLatch and not OF.util.has_flag(c.buttonDown or 0,Y_BUTTON or 0)then S.yLatch=false end
if OF.util.has_flag(c.buttonPressed or 0,Y_BUTTON or 0)and not S.yLatch then
G.open_paint(true)
S.yLatch=true
OF.input.take(m,Y_BUTTON)
end
if OF.util.has_flag(c.buttonPressed or 0,B_BUTTON or 0)then
G.ask_taunt()
OF.input.take(m,B_BUTTON)
end
return
end
if role==N()then
local jo=G.trigger_held(c)
local hr=jo and not S.fireHeld
S.fireHeld=jo
if hr and G.can_shoot()then G.fire(m)end
OF.input.take(m,B_BUTTON)
if cE(X_BUTTON or 0x0040)then
OF.input.take(m,X_BUTTON or 0x0040)
G.toggle_view()
end
G.seeker_stick(m)
G.aim_step(m)
else
if G.climbing(m)then G.climb_off(m)end
G.aim_off()
end
end
function G.seeker_should_stick(m)
if m==nil or G.ACT_CLIMB==nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or G.reveal_on()then return false end
if G.paint_left()>0 then return false end
local a=OF.act.of(m)or 0
if a==G.ACT_CLIMB then return true end
if(a&(ACT_GROUP_MASK or 0x1C0))==(ACT_GROUP_CUTSCENE or 0x100)then return false end
if(m.health or 0x880)<0x100 then return false end
return true
end
function G.seeker_stick(m)
if G.seeker_should_stick(m)then
if not G.climbing(m)then G.climb_on(m)end
elseif G.climbing(m)then
G.climb_off(m)
end
end
G.AIM_ZOOM,G.AIM_FRAMES=1.8,8
function G.aim_step(m)
local c=m~=nil and m.controller or nil
local L=L_TRIG or 0x0020
local fa=c~=nil and OF.util.has_flag(c.buttonDown or 0,L)
local A=OF.arms
if not fa and A~=nil and A.pad~=nil and OF.util.asks(A,"pad_fresh")and A.pad_fresh()then
fa=OF.util.has_flag(A.pad.raw or 0,L)
end
if fa and c~=nil then OF.input.take(m,L)end
local mG=G.wants_eyes(0)
local want=(fa and mG)and 1 or 0
local u=S.aimU or 0
if want>u then u=math.min(1,u+1/G.AIM_FRAMES)
elseif want<u then u=math.max(0,u-1/G.AIM_FRAMES)end
S.aimU=u
local dj=1-(1-u)*(1-u)
if not OF.util.asks(OF.modifiers,"ads_fov")then return dj end
if dj>0.001 then
OF.modifiers.ads_fov(1+(G.AIM_ZOOM-1)*dj)
S.aimZoomed=true
elseif S.aimZoomed then
OF.modifiers.ads_fov(nil)
S.aimZoomed=false
end
return dj
end
function G.aim_off()
S.aimU=0
if S.aimZoomed and OF.util.asks(OF.modifiers,"ads_fov")then OF.modifiers.ads_fov(nil)end
S.aimZoomed=false
end
function G.aiming()
return(S.aimU or 0)>0
end
G.ACT_CLIMB=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_MOVING or 0))
function G.climbing(m)
return m~=nil and G.ACT_CLIMB~=nil and OF.act.of(m)==G.ACT_CLIMB
end
function G.climb_on(m)
if m==nil or G.ACT_CLIMB==nil then return false end
local K={tilt=math.pi/2,speed=0}
local kr,sT,sU,sV,sW,sX,kind=G.ray(m.pos.x,m.pos.y+60,m.pos.z,0,-400,0)
if kr~=nil and kind~=nil and G.NO_STAND[kind]then return false end
if kr==nil then
local sY,_,_,_,_,_,hg=G.ray(m.pos.x,m.pos.y,m.pos.z,0,-20000,0)
if sY==nil or(hg~=nil and G.NO_STAND[hg])then return false end
end
if kr~=nil then
K.a={x=kr,y=sT+G.STICK_GAP,z=sU}
K.n=U({x=sV,y=sW,z=sX})or{x=0,y=1,z=0}
else
K.a={x=m.pos.x,y=m.pos.y,z=m.pos.z}
K.n={x=0,y=1,z=0}
K.air={x=0,y=0,z=0}
end
local yaw=(m.faceAngle.y or 0)/ep
K.f=X({x=math.sin(yaw),y=0,z=math.cos(yaw)},K.n)
ad(K)
S.SK=K
OF.util.optional("set_mario_action",nil,m,G.ACT_CLIMB,0)
G.climb_to_mario(m)
return true
end
function G.climb_off(m)
local K=S.SK
S.SK=nil
if m==nil then return false end
if K~=nil and K.n~=nil then
local out=add(K.a,scale(K.n,30))
m.pos.x,m.pos.y,m.pos.z=out.x,out.y-(K.n.y<-0.5 and 160 or 0),out.z
end
m.faceAngle.x,m.faceAngle.z=0,0
if G.climbing(m)then OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL or 0x0100088C,0)end
return true
end
G.CLIMB_OUT,G.HANG_DROP=34,170
function G.climb_pose(K)
local n=K.n or{x=0,y=1,z=0}
local a=K.a or{x=0,y=0,z=0}
if math.abs(n.y or 0)<G.WALL_NY then
local s5=X({x=0,y=1,z=0},n)or{x=0,y=1,z=0}
local F=scale(n,-1)
local ks,yaw,mH=G.euler_of(cross(s5,F),s5,F)
return ks,yaw,mH,add(a,scale(n,G.CLIMB_OUT)),"wall"
elseif(n.y or 0)<=-G.WALL_NY then
local f=K.f or{x=0,y=0,z=1}
local F=U({x=f.x,y=0,z=f.z})or{x=0,y=0,z=1}
local s6={x=0,y=1,z=0}
local kt,yaw,mI=G.euler_of(cross(s6,F),s6,F)
return kt,yaw,mI,{x=a.x,y=a.y-G.HANG_DROP,z=a.z},"ceiling"
end
local F=U({x=(K.f or{}).x or 0,y=0,z=(K.f or{}).z or 1})or{x=0,y=0,z=1}
local s7={x=0,y=1,z=0}
local ku,yaw,mJ=G.euler_of(cross(s7,F),s7,F)
return ku,yaw,mJ,a,"floor"
end
function G.climb_to_mario(m)
local K=S.SK
if K==nil or m==nil then return end
local kv,yaw,mK,at,kind=G.climb_pose(K)
m.pos.x,m.pos.y,m.pos.z=at.x,at.y,at.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=K.speed or 0
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=kv,yaw,mK
m.actionState=(kind=="wall"and 1)or(kind=="ceiling"and 2)or 0
m.peakHeight=m.pos.y
end
function G.act_climb(m)
if m==nil then return 0 end
if m.playerIndex==0 then
local K=S.SK
if K==nil then
OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL or 0x0100088C,0)
return 0
end
local c=m.controller
local input={move=G.move_vector(c~=nil and c.stickX or 0,c~=nil and c.stickY or 0),
stick={x=(c~=nil and c.stickX or 0)/64,y=(c~=nil and c.stickY or 0)/64},
jump=c~=nil and OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)}
G.charge_step(K,input,c~=nil and c.buttonDown or 0,c~=nil and c.buttonPressed or 0)
local cF=gLakituState
if cF~=nil and cF.pos~=nil and cF.focus~=nil and K.n~=nil then
local mL=input.move.x==0 and input.move.y==0 and input.move.z==0
local jp=G.wants_eyes(0)
if jp or mL then
local d_=X({x=cF.focus.x-cF.pos.x,y=cF.focus.y-cF.pos.y,
z=cF.focus.z-cF.pos.z},K.n)
if d_~=nil then
if jp then K.f=d_
else K.f=U(add(scale(K.f or d_,0.8),scale(d_,0.2)))or d_ end
end
end
end
G.kin_step(K,input,G.ray)
G.climb_to_mario(m)
end
local speed=math.abs(m.forwardVel or 0)
local kw=math.floor(math.max(0x8000,speed/32*0x10000))
local mM=G.climb_anim(m,speed,kw)
local o=m.marioObj
if o~=nil then
local ej=o.header.gfx
ej.pos.x,ej.pos.y,ej.pos.z=m.pos.x,m.pos.y,m.pos.z
if mM~="walk"then ej.angle.x=m.faceAngle.x end
ej.angle.y,ej.angle.z=m.faceAngle.y,m.faceAngle.z
end
return 0
end
G.idleStage={}
G.IDLE_CLIPS={MARIO_ANIM_IDLE_HEAD_LEFT or 0xC3,MARIO_ANIM_IDLE_HEAD_RIGHT or 0xC4,
MARIO_ANIM_IDLE_HEAD_CENTER or 0xC5}
function G.climb_anim(m,speed,hh)
local fc=m.playerIndex or 0
if m.actionState~=1 and m.actionState~=2 then
if speed>0.5 and ag("anim_and_audio_for_walk")~=nil then
G.idleStage[fc]=nil
anim_and_audio_for_walk(m)
return"walk"
end
m.actionTimer=0
local stage=G.idleStage[fc]or 1
OF.util.optional("set_mario_animation",nil,m,G.IDLE_CLIPS[stage])
if OF.util.optional("is_anim_at_end",false,m)==true then
stage=stage%3+1
end
G.idleStage[fc]=stage
return"idle"
end
G.idleStage[fc]=nil
m.actionTimer=0
if m.actionState==1 then
if speed>2 then
OF.util.optional("set_mario_anim_with_accel",nil,m,MARIO_ANIM_CLIMB_UP_POLE or 0x05,hh)
else
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_IDLE_ON_POLE or 0x0D)
end
elseif m.actionState==2 then
if speed>2 then
OF.util.optional("set_mario_anim_with_accel",nil,m,MARIO_ANIM_MOVE_ON_WIRE_NET_RIGHT or 0x5C,hh)
else
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_HANG_ON_CEILING or 0x35)
end
end
return"climb"
end
if G.ACT_CLIMB~=nil then
at_load("hook_mario_action",G.ACT_CLIMB,{every_frame=G.act_climb})
end
function G.climb_view_aside(m)
return m~=nil and G.climbing(m)and m.actionState==2
end
function G.trigger_held(c)
if OF.util.asks(OF.arms,"fire_held")then
local ok,yes=pcall(OF.arms.fire_held)
if ok and yes==true then return true end
end
return c~=nil and OF.util.has_flag(c.buttonDown or 0,R_TRIG or 0x0010)
end
function mode.host_update()
if G.reveal_step()then return end
G.holding(OF.hunt.host_update)
if S.revealArgs==nil then G.host_empty_step()end
if S.revealArgs==nil then G.host_force_step()end
end
mode.clockCalls=true
function mode.clock_face()
if S.revealLeft~=nil then return{timer=S.revealLeft}end
end
function mode.on_timeout()
if S.revealArgs~=nil then return end
G.holding(OF.hunt.on_timeout)
end
function mode.scenery()
S.frame=S.frame+1
if OF.util.asks(OF.hunt,"grace_step")then OF.hunt.grace_step()end
if not G.running()then
G.clear_bodies()
return
end
if OF.gamemodes.role(0)==J()then G.palette_step(2)end
G.fog_step(4)
S.lightView=G.light_view()
if G.reveal_on()then
if S.revealSeen==nil then
S.revealSeen=S.frame
S.revealLeft=OF.gamemodes.time_left()
if S.painting then G.open_paint(false)end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("THE REVEAL"),OF.lang.t("red: never found - blue: found"),
{tone="accent"})
end
end
else
S.revealSeen,S.revealLeft=nil,nil
end
G.read_shots()
G.read_taunts()
G.sync_bodies()
end
function mode.cleanup()
OF.hunt.cleanup()
if OF.groups.was_in("MODE")and OF.util.asks(OF.terrain,"decal_clear")then OF.terrain.decal_clear("splat")end
G.cam_off("cleanup")
G.kill_cam_off()
G.eyes_off()
G.open_paint(false)
local m=gMarioStates[0]
if S.K~=nil then G.leave_body(m)end
if S.SK~=nil or G.climbing(m)then G.climb_off(m)end
G.aim_off()
G.clear_bodies()
OF.util.publish_row(0,bb,nil)
OF.util.publish_row(0,G.DECOY_KEY,nil)
if OF.util.asks(OF.markers,"set_hide_veto")then OF.markers.set_hide_veto(nil)end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("camohunt",false)end
G.forget_palette(true)
G.forget_fog()
if m~=nil and m.marioObj~=nil then
local gE=m.marioObj.header.gfx.node
if OF.util.has_flag(gE.flags or 0,GRAPH_RENDER_INVISIBLE or 16)then
gE.flags=gE.flags-(GRAPH_RENDER_INVISIBLE or 16)
end
end
av()
end
function mode.paint(fd)
return OF.hunt.side_colour(OF.gamemodes.role(fd))
end
function mode.side_points(fe,role)
local jq=bJ(fe)
if role==J()then
if OF.gamemodes.role(0)==N()then return nil end
return jq
end
if jq>0 then return jq end
return nil
end
function mode.terms()
local hs=OF.gamemodes.option_showing(mode.key,"caught")
if hs=="out"then
return OF.lang.t("every block found, one block left, or the clock")
end
return OF.lang.t("every block found, or the paint beats the clock")
end
function mode.hud()
local ht=OF.hud
if ht==nil or not OF.gamemodes.is_running()then return end
S.sw,S.sh=ht.screen()
local mN=OF.util.optional("djui_hud_get_mouse_x",nil)
local mO=OF.util.optional("djui_hud_get_mouse_y",nil)
if type(mN)=="number"and type(mO)=="number"then
S.mouseMoved=S.mouseAt==nil or math.abs(mN-S.mouseAt[1])+math.abs(mO-S.mouseAt[2])>0.5
S.mouseAt={mN,mO}
end
if OF.util.asks(OF.hunt,"hud")then OF.hunt.hud()end
if G.reveal_on()then
G.draw_reveal()
return
end
local role=OF.gamemodes.role(0)
if role==N()and G.paint_left()>0 then return end
G.draw_tracers()
G.draw_taunts()
G.draw_charge()
local dl=OF.util.asks(ht,"state_line")and ht.state_line or function()end
if role==N()then
G.draw_blaster()
elseif role==J()then
if not S.toldStart and OF.util.asks(ht,"banner")then
S.toldStart=true
ht.banner("role",OF.lang.t("PAINT YOURSELF IN"),OF.lang.t("Y opens the paint box"),{tone="runner"})
end
local d0=G.force_left()
if S.painting then
G.draw_paint_box()
if S.wheel then G.draw_wheel()end
elseif S.look~=nil then
G.draw_look()
G.draw_legend(OF.lang.t("LOOKING AROUND"),G.legend_rows("look"),"runner")
else
G.draw_hider_hints()
if G.paint_left()<=0 and S.frame-S.moved<6 then
dl("chmoving",OF.lang.t("Moving"),{prio=60,tone="warn",urgent=true})
elseif S.frame-S.scoreAt<40 then
dl("chseen",OF.lang.fill("Seen and not found - +@",tostring(S.scoreGain)),
{prio=50,tone="good"})
end
end
if d0~=nil and d0<=5 then
dl("chforced",b8("Your block calls out in @",math.ceil(d0)),
{prio=55,tone="warn"})
end
if not O.done then
dl("chreading",OF.lang.t("Reading the level's colours"),{prio=10,tone="dim"})
end
end
OF.util.legend(G.controls_lines())
end
function G.controls_lines()
local role=OF.gamemodes.role(0)
if role==N()then
local walls=OF.lang.t("Stick - run on any surface, walls and ceilings too; A - jump and stick")
local lb=OF.lang.t("L - aim (your eyes close in)")
local jr=OF.lang.t("X - your eyes or the camera behind you")
local fW=OF.lang.t("On a wall or a ceiling: hold A to charge the jump, tap A to let go")
if G.budget()then
return{OF.lang.t("R - shoot (a miss costs a shot, a find gives it back)"),lb,
OF.lang.t("Camera - look around"),walls,fW,jr}
end
return{OF.lang.t("R - shoot (six shots, they come back)"),lb,OF.lang.t("Camera - look around"),walls,
fW,jr}
end
if role~=J()then return{}end
local js,copy=G.hider_buttons()
if S.look~=nil then
local lines={
b8("@ - back to your block; Y - back and paint",G.dpad_words(js)),
OF.lang.t("X - follow a seeker or fly free; L / R - the other seeker while following"),
OF.lang.t("Flying: stick moves, camera or mouse looks, R up, L down, hold A for faster"),
}
if G.taunt_rule()~="off"then lines[#lines+1]=OF.lang.t("B - taunt from your block")end
return lines
end
local pV=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
local lines={
pV and OF.lang.t("Y - the paint box: left click paint, right click erase, middle click take a colour, X fill, L undo")
or OF.lang.t("Y - the paint box: A paint, B take a colour, X fill, L undo"),
OF.lang.t("Stick - drive on any surface; A - jump and stick; Z + A - a long jump"),
OF.lang.t("On a wall or a ceiling: hold A to charge the jump, tap A to let go"),
OF.lang.t("Hold L - stick turns and tilts, C-left/right lean; X - stand up or lie flat"),
b8("@ - look around; your block stays put",G.dpad_words(js)),
}
if G.decoy_most()>0 then
lines[#lines+1]=b8("@ - a copy of your block to draw their shots",G.dpad_words(copy))
end
if G.taunt_rule()~="off"then lines[#lines+1]=OF.lang.t("B - taunt: a sound from your block")end
return lines
end
mode.controls_lines=G.controls_lines
function mode.pauseControls()
if OF.gamemodes.role(0)==J()then
local list={
{"move",OF.lang.t("Drive on any surface")},
{"jump",OF.lang.t("Jump, then stick; hold on a wall, Z long")},
{"L",OF.lang.t("Hold: turn and tilt")},
{"sprint",OF.lang.t("Stand up, or lie flat")},
{"grenade",OF.lang.t("The paint box")},
}
local mP,copy=G.hider_buttons()
list[#list+1]={G.dpad_name(mP),OF.lang.t("Look, block stays")}
if G.decoy_most()>0 then list[#list+1]={G.dpad_name(copy),OF.lang.t("A copy of your block")}end
if G.taunt_rule()~="off"then list[#list+1]={"attack",OF.lang.t("Taunt")}end
list[#list+1]={"camera",OF.lang.t("Camera")}
return list
end
return OF.pause.walking({attack=false,crouch=false,move=OF.lang.t("Run on any surface, walls too"),
jump=OF.lang.t("Jump, then stick")},{{"shoot",OF.lang.t("Shoot the blaster")},
{"L",OF.lang.t("Aim")},{"sprint",OF.lang.t("Your eyes or behind you")}})
end
function mode.cluster()
if OF.util.asks(OF.hunt,"cluster")then return OF.hunt.cluster()end
return nil
end
function mode.blind()
return OF.util.asks(OF.hunt,"blind")and OF.hunt.blind()==true
end
function G.debug()
return{S=S,bodies=T,PAL=O}
end
function G.forget_for_suite()
G.cam_off("suite")
G.kill_cam_off()
G.eyes_off()
av()
G.clear_bodies()
G.forget_palette(true)
G.forget_fog()
bM=nil
bf={}
end
mode.seekerCap=3
mode.headStart={role=aa,from=aq,
left=function()return OF.hunt.head_start_left()end,
said="@ left before the search began - @ seeks instead."}
function mode.may_bank(cG)
if not G.budget()or OF.gamemodes.role(cG)~=N()then return true end
local p=G.pose_of(cG)
if p~=nil and type(p.ammo)=="number"and p.ammo>=0 and p.ammo<G.shots_start()then return false end
return true
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
