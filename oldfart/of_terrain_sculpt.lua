OF=OF or{}
OF.terrain=OF.terrain or{}
local J=OF.terrain
J._=J._ or{}
local ab=J._
ab.sculptx=ab.sculptx or{}
local S=ab.sculptx
local ah=ab.opsx
local ae=ab.round
S.STAMP_N=16
S.LEVELS=7
S.PER_INT=8
S.STAMP_R_MIN,S.STAMP_R_MAX=80,1400
S.STAMP_DY_MAX=2000
S.SOFT_MAX=4
S.BRUSH_R_MIN,S.BRUSH_R_MAX=48,900
S.BRUSH_PTS_MAX=16
S.BRUSH_REACH=2
S.KINDS={raise=0,lower=1,smooth=2,flatten=3,sharpen=4,noise=5}S.KIND_NAMES={[0]="raise","lower","smooth","flatten","sharpen","noise"}S.ADDITIVE={[0]=true,[1]=true,[5]=true}S.FALLOFFS={smooth=0,linear=1,hard=2,sharp=3,dome=4}
local function G(v,lo,hi)return math.type(v)=="integer"and v>=lo and v<=hi end
function S.pack_cells(cells,n)n=n or S.STAMP_N
local out={}for i=0,n*n-1,S.PER_INT do
local v=0
for k=S.PER_INT-1,0,-1 do
local c=math.floor(tonumber(cells[i+k+1])or 0)if c<0 then c=0 elseif c>S.LEVELS then c=S.LEVELS end
v=v*8+c
end
out[#out+1]=v
end
return out
end
function S.unpack_cells(list,n)n=n or S.STAMP_N
if type(list)~="table"or#list*S.PER_INT~=n*n then return nil end
local out={}for i,v in ipairs(list)do
if not G(v,0,0xFFFFFF)then return nil end
for k=0,S.PER_INT-1 do
out[(i-1)*S.PER_INT+k+1]=v%8
v=v//8
end
end
return out
end
function S.fall(kind,t)if t>=1 then return 0 end
if t<0 then t=0 end
if kind==1 then return 1-t end
if kind==2 then return 1 end
if kind==3 then local u=1-t;return u*u end
if kind==4 then return math.sqrt(1-t*t)end
local u=1-t
return u*u*(3-2*u)end
local function ad(bN,n,b,aF)
local out={}
local w=2*b+1
for j=1,n do
for i=1,n do
local s=0
for k=-b,b do
local ii,jj=i,j
if aF then ii=i+k else jj=j+k end
if ii>=1 and ii<=n and jj>=1 and jj<=n then s=s+bN[(jj-1)*n+ii]end
end
out[(j-1)*n+i]=s/w
end
end
return out
end
function S.stamp_grid(aU)
local n=aU.n or S.STAMP_N
local cells=S.unpack_cells(aU.cells,n)if cells==nil then return nil end
local a5={}for i=1,n*n do a5[i]=cells[i]/S.LEVELS end
local b=aU.soft or 0
if b>0 then
for _=1,2 do
a5=ad(a5,n,b,true)a5=ad(a5,n,b,false)end
end
return a5,n
end
function S.to_stamp(aO,x,z)
local c,s=ah.cos16(aO.yaw or 0),ah.sin16(aO.yaw or 0)
local dx,dz=x-aO.x,z-aO.z
return dx*c-dz*s,dx*s+dz*c
end
function S.from_stamp(aP,u,v)
local c,s=ah.cos16(aP.yaw or 0),ah.sin16(aP.yaw or 0)return aP.x+u*c+v*s,aP.z-u*s+v*c
end
function S.stamp_field(ao)
local bJ,n=S.stamp_grid(ao)if bJ==nil then return nil end
local r,dy=ao.r,ao.dy
local a6=2*r/n
local c,s=ah.cos16(ao.yaw or 0),ah.sin16(ao.yaw or 0)
local hard=(ao.soft or 0)==0
local function at(i,j)if i<1 or j<1 or i>n or j>n then return 0 end
return bJ[(j-1)*n+i]end
return function(p)
local dx,dz=ae(p.x)-ao.x,ae(p.z)-ao.z
local u,v=dx*c-dz*s,dx*s+dz*c
if u<=-r or u>=r or v<=-r or v>=r then return 0 end
local gx,gz=(u+r)/a6,(v+r)/a6
local w
if hard then
w=at(math.floor(gx)+1,math.floor(gz)+1)else
local fx,fz=gx+0.5,gz+0.5
local i0,j0=math.floor(fx),math.floor(fz)
local tx,tz=fx-i0,fz-j0
local a=at(i0,j0)+(at(i0+1,j0)-at(i0,j0))*tx
local b=at(i0,j0+1)+(at(i0+1,j0+1)-at(i0,j0+1))*tx
w=a+(b-a)*tz
end
if w==0 then return 0 end
return dy*w
end
end
function S.grain_for(bK,want,most)
local floor=math.sqrt(8*math.pi*bK*bK/most)return math.max(48,want,floor)end
function S.dabs_of(aG)
local out={{x=aG.x,z=aG.z}}for _,v in ipairs(aG.pts or{})do
out[#out+1]={x=aG.x+(v//4096)-2048,z=aG.z+(v%4096)-2048}end
return out
end
function S.pack_pts(first,list)
local out={}for i=1,#list do
local dx=ab.clamp(ae(list[i].x-first.x),-2047,2047)
local dz=ab.clamp(ae(list[i].z-first.z),-2047,2047)out[#out+1]=(dx+2048)*4096+(dz+2048)end
return out
end
function S.brush_column(a7)
local ax=S.dabs_of(a7)
local aV,z0,x1,z1=math.huge,math.huge,-math.huge,-math.huge
for _,d in ipairs(ax)do
if d.x<aV then aV=d.x end
if d.x>x1 then x1=d.x end
if d.z<z0 then z0=d.z end
if d.z>z1 then z1=d.z end
end
local a8,a9=(aV+x1)/2,(z0+z1)/2
local aH=0
for _,d in ipairs(ax)do
local dd=math.sqrt((d.x-a8)^2+(d.z-a9)^2)if dd>aH then aH=dd end
end
return a8,a9,aH+a7.r,ax
end
function S.sample_heights(A,x0,z0,g,aW,nz,aX)
local bL,best={},{}
local bp,bq=x0+(aW-1)*g,z0+(nz-1)*g
for _,ap in ipairs(ab.col.recs_in_box(A,x0,-32768,z0,bp,32767,bq))do
if not ap.hidden and ap.n.y>0.2 then
local a,b,c=ap.a,ap.b,ap.c
local ba,bb=math.min(a.x,b.x,c.x),math.max(a.x,b.x,c.x)
local bd,bf=math.min(a.z,b.z,c.z),math.max(a.z,b.z,c.z)
local br=math.max(1,math.ceil((ba-x0)/g)+1)
local i1=math.min(aW,math.floor((bb-x0)/g)+1)
local bs=math.max(1,math.ceil((bd-z0)/g)+1)
local j1=math.min(nz,math.floor((bf-z0)/g)+1)
local aI=(b.z-c.z)*(a.x-c.x)+(c.x-b.x)*(a.z-c.z)if aI~=0 then
for j=bs,j1 do
local pz=z0+(j-1)*g
for i=br,i1 do
local px=x0+(i-1)*g
local l1=((b.z-c.z)*(px-c.x)+(c.x-b.x)*(pz-c.z))/aI
local l2=((c.z-a.z)*(px-c.x)+(a.x-c.x)*(pz-c.z))/aI
local l3=1-l1-l2
if l1>=-1e-9 and l2>=-1e-9 and l3>=-1e-9 then
local y=l1*a.y+l2*b.y+l3*c.y
local k=(j-1)*aW+i
local d=math.abs(y-aX)if best[k]==nil or d<best[k]then best[k],bL[k]=d,y end
end
end
end
end
end
end
return bL
end
local function aj(bM,nx,bg)
local aD=bM
for _=1,2 do
local out={}for j=1,bg do
for i=1,nx do
local k=(j-1)*nx+i
if aD[k]~=nil then
local s,n=0,0
for dj=-1,1 do
for di=-1,1 do
local aY,aZ=i+di,j+dj
if aY>=1 and aY<=nx and aZ>=1 and aZ<=bg then
local v=aD[(aZ-1)*nx+aY]if v~=nil then s,n=s+v,n+1 end
end
end
end
out[k]=s/n
end
end
end
aD=out
end
local D={}for k,v in pairs(bM)do D[k]=aD[k]-v end
return D
end
function S.brush_field(A,ak)
local cx,cz,Rc,aJ=S.brush_column(ak)
local r,kind,fk=ak.r,ak.kind or 0,ak.fall or 0
local function W(p)
local w=0
local bt,bu=ae(p.x),ae(p.z)for i=1,#aJ do
local d=aJ[i]
local dx,dz=bt-d.x,bu-d.z
local bh=dx*dx+dz*dz
if bh<r*r then
local f=S.fall(fk,math.sqrt(bh)/r)if f>w then w=f end
end
end
return w
end
local s=ak.s or 0
if kind==0 or kind==1 then
local aK=kind==0 and s or-s
return function(p)
local w=W(p)if w==0 then return 0 end
return aK*w
end,cx,cz,Rc
elseif kind==5 then
local seed=ak.seed or 0
local scale=math.max(24,r/3)return function(p)
local w=W(p)if w==0 then return 0 end
return s*w*(2*ah.lumpy({x=ae(p.x),y=0,z=ae(p.z)},seed,scale)-1)end,cx,cz,Rc
elseif kind==3 then
local k=ab.clamp(s,0,100)/100
local target=ak.h or ak.y
return function(p)
local w=W(p)if w==0 then return 0 end
return(target-p.y)*w*k
end,cx,cz,Rc
end
local g=math.max(32,r/4)
local n=math.min(33,math.floor(2*Rc/g)+2)g=2*Rc/(n-1)
local bi,z0=cx-Rc,cz-Rc
local D=aj(S.sample_heights(A,bi,z0,g,n,n,ak.y),n,n)
local k=ab.clamp(s,0,100)/100
if kind==4 then k=-k end
local most=r*0.5
local function at(i,j)if i<1 or j<1 or i>n or j>n then return 0 end
return D[(j-1)*n+i]or 0
end
return function(p)
local w=W(p)if w==0 then return 0 end
local bj,bk=(p.x-bi)/g+1,(p.z-z0)/g+1
local ay,az=math.floor(bj),math.floor(bk)
local bl,bw=bj-ay,bk-az
local a=at(ay,az)+(at(ay+1,az)-at(ay,az))*bl
local b=at(ay,az+1)+(at(ay+1,az+1)-at(ay,az+1))*bl
local d=(a+(b-a)*bw)*w*k
if d>most then d=most elseif d<-most then d=-most end
return d
end,cx,cz,Rc
end
local ops=ab.ops
ops.stamp={collision=true,reach=function(bx)return(bx.r or 0)*1.42 end,validate=function(aA)if not G(aA.r,S.STAMP_R_MIN,S.STAMP_R_MAX)then return false,"size"end
if not G(aA.dy,-S.STAMP_DY_MAX,S.STAMP_DY_MAX)then return false,"size"end
if not G(aA.yaw or 0,0,65535)or not G(aA.soft or 0,0,S.SOFT_MAX)then return false,"size"end
if aA.n~=S.STAMP_N or S.unpack_cells(aA.cells,aA.n)==nil then return false,"size"end
return true
end,apply=function(A,ev)
local aQ=ev.r*1.42
if ah.protected(A,ev.x,ev.y,ev.z,aQ)then
ah.protectedSkips=(ah.protectedSkips or 0)+1
return{chunks=0,surfaces=0,protected=true}end
local h=S.stamp_field(ev)if h==nil then return{chunks=0,surfaces=0}end
local cs=2*ev.r/ev.n
local want=(ev.soft or 0)==0 and cs/2 or cs
return ah.relief(A,ev,h,{x=ev.x,z=ev.z,R=aQ,tag="stamp",len=S.grain_for(aQ,want,ah.RENDER_TRIS_MAX),depth=5,step=S.grain_for(aQ,math.min(128,cs),ah.COL_TRIS_MAX*0.85)})end}ops.brush={collision=true,reach=function(a_)
local bz,bA,bB=S.brush_column(a_)return math.sqrt((bz-a_.x)^2+(bA-a_.z)^2)+bB
end,validate=function(ag)if not G(ag.r,S.BRUSH_R_MIN,S.BRUSH_R_MAX)then return false,"size"end
if not G(ag.kind,0,5)or not G(ag.fall or 0,0,4)then return false,"size"end
if not G(ag.s,-400,400)then return false,"size"end
if ag.kind~=5 and ag.s<0 then return false,"size"end
if not G(ag.h or 0,-32768,32767)or not G(ag.seed or 0,0,0xFFFF)then return false,"size"end
local aS=ag.pts or{}if#aS>S.BRUSH_PTS_MAX then return false,"size"end
for _,v in ipairs(aS)do
if not G(v,0,0xFFFFFF)then return false,"size"end
local dx,dz=(v//4096)-2048,(v%4096)-2048
if dx*dx+dz*dz>(S.BRUSH_REACH*ag.r)^2 then return false,"size"end
end
return true
end,apply=function(A,aL)
local h,bn,bo,aR=S.brush_field(A,aL)if ah.protected(A,bn,aL.y,bo,aR)then
ah.protectedSkips=(ah.protectedSkips or 0)+1
return{chunks=0,surfaces=0,protected=true}end
return ah.relief(A,aL,h,{x=bn,z=bo,R=aR,tag="brush",len=S.grain_for(aR,aL.r/4,ah.RENDER_TRIS_MAX),step=S.grain_for(aR,ab.clamp(aL.r/2,64,160),ah.COL_TRIS_MAX*0.85)})end}ops.unq={collision=true,validate=function(bC)
local qs=bC.qs
if type(qs)~="table"or#qs<1 or#qs>250 then return false,"size"end
for _,q in ipairs(qs)do if not G(q,1,1<<30)then return false,"size"end end
return true
end,apply=function()return{chunks=0,surfaces=0}end}
local function O(aB)if aB~=nil and aB.owner~=nil then return aB.owner end
if network_global_index_from_local~=nil then return network_global_index_from_local(0)end
return 0
end
S.sid=S.sid or 0
function J.new_stroke()S.sid=S.sid%4095+1
return S.sid
end
function J.stamp(x,y,z,r,cells,R)R=R or{}return J.submit({op="stamp",x=ae(x),y=ae(y),z=ae(z),r=ae(r),yaw=ae(R.yaw or 0)%65536,dy=ae(R.dy or 200),soft=ab.clamp(ae(R.soft or 1),0,S.SOFT_MAX),n=S.STAMP_N,sid=ae(R.sid or J.new_stroke()),owner=O(R),cells=S.pack_cells(cells,S.STAMP_N)},R)end
function J.brush(kind,aq,y,r,s,P)P=P or{}if type(aq)~="table"or aq[1]==nil then return J.refuse({op="brush"},"size")end
local first=aq[1]
local rest={}for i=2,math.min(#aq,S.BRUSH_PTS_MAX+1)do rest[#rest+1]=aq[i]end
return J.submit({op="brush",x=ae(first.x),y=ae(y),z=ae(first.z),r=ae(r),kind=S.KINDS[kind]or tonumber(kind)or 0,s=ae(s or 20),h=ab.clamp(ae(P.h or y),-32768,32767),fall=S.FALLOFFS[P.fall]or tonumber(P.fall)or 0,seed=ae(P.seed or 0)%65536,sid=ae(P.sid or 0),owner=O(P),pts=S.pack_pts(first,rest)},P)end
ab.undo=ab.undo or{}
local U=ab.undo
U.MAX=32
U.JOIN=45
U.INVERSE_MAX=48
U.UNDOABLE={sculpt=true,paint=true,stamp=true,brush=true}U.books=U.books or{}U.counts=U.counts or{undo=0,redo=0}
function U.book(key,owner)
local K=U.books[key]if K==nil then K={};U.books[key]=K end
local B=K[owner or 0]if B==nil then B={done={},redo={}};K[owner or 0]=B end
return B
end
function U.additive(aE)if aE.op=="sculpt"then return((aE.flat or 0)&1)==0 and(aE.type or-1)<0 end
if aE.op=="stamp"then return true end
if aE.op=="brush"then return S.ADDITIVE[aE.kind or-1]==true end
return false
end
function U.inverse(bD)
local copy=ab.net.unpack(bD.wire)if copy==nil then return nil end
if copy.op=="brush"then
if copy.kind==0 then copy.kind=1 elseif copy.kind==1 then copy.kind=0 else copy.s=-copy.s end
copy.sid=0
elseif copy.op=="stamp"then
copy.dy,copy.sid=-copy.dy,0
else
copy.dy=-copy.dy
end
return copy
end
function U.note(key,al)if U.busy or type(al)~="table"or not U.UNDOABLE[al.op]or string.sub(tostring(key),1,2)~="w|"then return end
local B=U.book(key,al.owner)
local N=B.done[#B.done]
local av=al.sid
local join=N~=nil and not N.closed and N.op==al.op
and((av~=nil and av~=0 and N.sid==av)or(av==nil and al.op=="paint"and ab.frame-N.at<=U.JOIN))if join then
N.evs[#N.evs+1]=al
N.at=ab.frame
else
if N~=nil then N.closed=true end
B.done[#B.done+1]={op=al.op,sid=av,at=ab.frame,evs={al}}if#B.done>U.MAX then table.remove(B.done,1)end
B.redo={}end
end
local function aC(key,bE)
local L=ab.net.logs[key]if L==nil then return false end
for _,a0 in ipairs(bE.evs)do
if a0.q==nil or L.ev[a0.q]~=a0 then return false end
end
return true
end
function U.remap(key,moved)
local K=U.books[key]if K==nil then return end
for _,B in pairs(K)do
local keep={}for _,a1 in ipairs(B.done)do
local aM,whole={},true
for _,bF in ipairs(a1.evs)do
local a=moved[bF]if a==nil then whole=false;break end
aM[#aM+1]=a
end
if whole then a1.evs=aM;keep[#keep+1]=a1 end
end
B.done=keep
end
end
function U.left(key,owner)
local K=U.books[key]
local B=K~=nil and K[owner or 0]or nil
if B==nil then return 0,0 end
return#B.done,#B.redo
end
function U.host_ask(key,owner,dir)
local T=ab.net
local B=U.book(key,owner)
local from,to=B.done,B.redo
if dir==1 then from,to=B.redo,B.done end
local st=from[#from]if st==nil then return false,dir==1 and"Nothing to redo."or"Nothing to undo."end
if dir~=1 and not aC(key,st)then
B.done,B.redo={},{}return false,"The log was renewed - nothing to undo."end
from[#from]=nil
U.busy=true
local made,X={},T.heals
if dir==1 then
for _,bG in ipairs(st.evs)do
local copy=T.unpack(bG.wire)if copy~=nil then
copy.owner=owner
local a=T.host_number(key,copy,true)if T.heals~=X then made,X={},T.heals end
if a~=nil then made[#made+1]=a end
end
end
to[#to+1]={op=st.op,sid=st.sid,at=ab.frame,evs=made,closed=true}else
local ai=#st.evs<=U.INVERSE_MAX
for _,bH in ipairs(st.evs)do if not U.additive(bH)then ai=false end end
if ai then
for i=#st.evs,1,-1 do
local aN=U.inverse(st.evs[i])if aN~=nil then
aN.owner=owner
local a=T.host_number(key,aN,true)if T.heals~=X then made,X={},T.heals end
if a~=nil then made[#made+1]=a end
end
end
else
local a2={}for _,bI in ipairs(st.evs)do a2[#a2+1]=bI.q end
local a=T.host_number(key,{op="unq",owner=owner,qs=a2},true)if a~=nil then made[1]=a end
end
st.closed=true
to[#to+1]=st
end
if#to>U.MAX then table.remove(to,1)end
U.busy=false
if#made==0 then return false,"The ground refused that step."end
T.host_send(key,made)T.after_store(key)U.lastWay=(#made>0 and made[1].op=="unq")and"replay"or(dir==1 and"redo"or"inverse")return true,#made
end
function J.undo_step(dir)
local aw=ab.net
local A=ab.current
if aw==nil or A==nil then return false,"The ground cannot be changed here."end
if not J.door_open()then return false,"The ground can be changed in the free-play world only."end
local key=aw.my_key(A)
local me=O(nil)if OF.util==nil or OF.util.is_host()then
local ok,why=U.host_ask(key,me,dir==1 and 1 or 0)U.counts.undo,U.counts.redo=U.left(key,me)U.counts.key=key
return ok,why
end
local a3=aw.pack({op="undo",dir=dir==1 and 1 or 0,owner=me})
local a4=OF.util.send_to_host({ofp=aw.PACKET,k="a",s=key,e1=a3,r=aw.round})if not a4 then return false,"The host did not hear it."end
return true,nil
end
function U.on_reply(data)U.counts.undo=math.max(0,tonumber(data.q)or 0)U.counts.redo=math.max(0,tonumber(data.t)or 0)U.counts.key=data.s
if tonumber(data.w)==0 and OF.util.asks(OF.notify,"show")then
OF.notify.show(tonumber(data.h)==1 and"Nothing to redo."or"Nothing to undo.","info",2)end
end
function U.client_ask(key,am,aa,dir)if not OF.util.is_host()then return false end
local ok=U.host_ask(key,aa,dir==1 and 1 or 0)
local u,r=U.left(key,aa)if OF.util.asks(OF.util,"send_to_player")then
OF.util.send_to_player(am,{ofp=ab.net.PACKET,k="h",s=key,q=u,t=r,w=ok and 1 or 0,h=dir==1 and 1 or 0})end
return ok
end
function J.undo_left()
local aT,A=ab.net,ab.current
if aT==nil or A==nil then return 0,0 end
local key=aT.my_key(A)if OF.util==nil or OF.util.is_host()then return U.left(key,O(nil))end
if U.counts.key~=key then return 0,0 end
return U.counts.undo,U.counts.redo
end
function J.sculpt_ready()return type(ops.stamp)=="table"and type(ops.brush)=="table"and type(ah.relief)=="function"end
