OF=OF or{}
OF.terrain=OF.terrain or{}
local O=OF.terrain
O._=O._ or{}
local T=O._
T.col=T.col or{}
local col=T.col
col.CELL=512
col.FLAG_INTANGIBLE=4
col.FLAG_NO_CAM=2
T.geo=T.geo or{}
local geo=T.geo
function geo.sub(a,b)return{x=a.x-b.x,y=a.y-b.y,z=a.z-b.z}end
function geo.dot(a,b)return a.x*b.x+a.y*b.y+a.z*b.z end
function geo.cross(a,b)return{x=a.y*b.z-a.z*b.y,y=a.z*b.x-a.x*b.z,z=a.x*b.y-a.y*b.x}end
function geo.len(a)return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z)end
function geo.lerp(a,b,t)return{x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t,z=a.z+(b.z-a.z)*t}end
function geo.dist2(a,b)
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
return dx*dx+dy*dy+dz*dz
end
function geo.normal(a,b,c)
local n=geo.cross(geo.sub(b,a),geo.sub(c,b))
local l=geo.len(n)if l<1e-6 then return nil end
return{x=n.x/l,y=n.y/l,z=n.z/l}end
function geo.closest_on_tri(p,a,b,c)
local aF,aG,aH=b.x-a.x,b.y-a.y,b.z-a.z
local aI,aJ,aK=c.x-a.x,c.y-a.y,c.z-a.z
local bd,bf,bg=p.x-a.x,p.y-a.y,p.z-a.z
local d1=aF*bd+aG*bf+aH*bg
local d2=aI*bd+aJ*bf+aK*bg
if d1<=0 and d2<=0 then return a.x,a.y,a.z end
local bh,bi,bj=p.x-b.x,p.y-b.y,p.z-b.z
local d3=aF*bh+aG*bi+aH*bj
local d4=aI*bh+aJ*bi+aK*bj
if d3>=0 and d4<=d3 then return b.x,b.y,b.z end
local vc=d1*d4-d3*d2
if vc<=0 and d1>=0 and d3<=0 then
local v=d1/(d1-d3)return a.x+aF*v,a.y+aG*v,a.z+aH*v
end
local bk,bl,bn=p.x-c.x,p.y-c.y,p.z-c.z
local d5=aF*bk+aG*bl+aH*bn
local d6=aI*bk+aJ*bl+aK*bn
if d6>=0 and d5<=d6 then return c.x,c.y,c.z end
local vb=d5*d2-d1*d6
if vb<=0 and d2>=0 and d6<=0 then
local w=d2/(d2-d6)return a.x+aI*w,a.y+aJ*w,a.z+aK*w
end
local va=d3*d6-d5*d4
if va<=0 and(d4-d3)>=0 and(d5-d6)>=0 then
local w=(d4-d3)/((d4-d3)+(d5-d6))return b.x+(c.x-b.x)*w,b.y+(c.y-b.y)*w,b.z+(c.z-b.z)*w
end
local aR=1/(va+vb+vc)
local v,w=vb*aR,vc*aR
return a.x+aF*v+aI*w,a.y+aG*v+aJ*w,a.z+aH*v+aK*w
end
function geo.tri_sphere(a,b,c,p,r)
local x,y,z=geo.closest_on_tri(p,a,b,c)
local dx,dy,dz=x-p.x,y-p.y,z-p.z
return dx*dx+dy*dy+dz*dz<=r*r
end
function geo.ray_tri(o,d,a,b,c)
local aX,aY,aZ=b.x-a.x,b.y-a.y,b.z-a.z
local a_,a0,a1=c.x-a.x,c.y-a.y,c.z-a.z
local px,py,pz=d.y*a1-d.z*a0,d.z*a_-d.x*a1,d.x*a0-d.y*a_
local a2=aX*px+aY*py+aZ*pz
if a2>-1e-9 and a2<1e-9 then return nil end
local a3=1/a2
local tx,ty,tz=o.x-a.x,o.y-a.y,o.z-a.z
local u=(tx*px+ty*py+tz*pz)*a3
if u<0 or u>1 then return nil end
local qx,qy,qz=ty*aZ-tz*aY,tz*aX-tx*aZ,tx*aY-ty*aX
local v=(d.x*qx+d.y*qy+d.z*qz)*a3
if v<0 or u+v>1 then return nil end
local t=(a_*qx+a0*qy+a1*qz)*a3
if t<=1e-6 then return nil end
return t
end
local function J(aS)if aS==nil then return true end
if type(aS)=="table"then return aS._dead==true end
local ok,bs=pcall(function()return~aS end)if not ok then return true end
return bs==true
end
col.is_dead=J
T.staticList=T.staticList or{}col.recorded=col.recorded or 0
function col.note_static(al)if al==nil or al.poolType~=0 then return end
local list=T.staticList
local first=list[1]if first~=nil and J(first)then
list={}T.staticList=list
col.generation=(col.generation or 0)+1
T.ownSet={}T.deleteQueue={}end
list[#list+1]=al
col.recorded=col.recorded+1
end
local bt=col.CELL
local function ap(v)return{x=v.x,y=v.y,z=v.z}end
function col.record_of(U,own)
local a,b,c=ap(U.vertex1),ap(U.vertex2),ap(U.vertex3)
local n=U.normal
local bz={s=U,a=a,b=b,c=c,n={x=n.x,y=n.y,z=n.z},type=U.type,own=own==true,room=U.room,minX=math.min(a.x,b.x,c.x),maxX=math.max(a.x,b.x,c.x),minY=math.min(a.y,b.y,c.y),maxY=math.max(a.y,b.y,c.y),minZ=math.min(a.z,b.z,c.z),maxZ=math.max(a.z,b.z,c.z)}return bz
end
local function R(v)return math.floor(v/bt)end
local function X(A,aL)
local grid=A.colGrid
for cx=R(aL.minX),R(aL.maxX)do
for cz=R(aL.minZ),R(aL.maxZ)do
local key=cx*4096+cz
local list=grid[key]if list==nil then list={};grid[key]=list end
list[#list+1]=aL
end
end
end
function col.index(A)if A.colGrid~=nil and A.colGen==col.generation then return A.colGrid end
A.colGrid,A.colRecs,A.colGen={},{},col.generation
A.ownRecs=A.ownRecs or{}
local place=0
for _,s in ipairs(T.staticList)do
if not J(s)then
local ok,aM=pcall(col.record_of,s,false)if ok and aM~=nil and s.poolType==0 then
place=place+1
aM.kq,aM.ks=0,place
A.colRecs[#A.colRecs+1]=aM
X(A,aM)end
end
end
return A.colGrid
end
local aj=math.maxinteger
local function aN(a,b)
local qa,qb=a.kq or aj,b.kq or aj
if qa~=qb then return qa<qb end
return(a.ks or 0)<(b.ks or 0)end
col.by_key=aN
function col.recs_in_box(A,x0,y0,z0,x1,y1,z1,a4)
local grid=col.index(A)
local a5,out={},{}for bH=R(x0),R(x1)do
for bI=R(z0),R(z1)do
local list=grid[bH*4096+bI]if list~=nil then
for _,ai in ipairs(list)do
if not a5[ai]and not ai.gone and ai.maxX>=x0 and ai.minX<=x1
and ai.maxY>=y0 and ai.minY<=y1 and ai.maxZ>=z0 and ai.minZ<=z1 then
a5[ai]=true
out[#out+1]=ai
end
end
end
end
end
table.sort(out,aN)if a4~=nil and#out>a4 then
for i=#out,a4+1,-1 do out[i]=nil end
end
return out
end
function col.recs_in_sphere(A,x,y,z,r,bo,aB)
local p={x=x,y=y,z=z}
local out={}for i,aO in ipairs(col.recs_in_box(A,x-r,y-r,z-r,x+r,y+r,z+r))do
if i%64==0 then T.breath(0,"col.sphere")end
if(aB or not aO.hidden)and geo.tri_sphere(aO.a,aO.b,aO.c,p,r)then
out[#out+1]=aO
if bo~=nil and#out>=bo then break end
end
end
return out
end
function col.surfaces_in_sphere(x,y,z,r,bA)
local out={}for _,bB in ipairs(col.recs_in_sphere(T.area(),x,y,z,r,bA))do out[#out+1]=bB.s end
return out
end
function col.surfaces_in_box(bJ,bK,z0,bL,bM,bN,bC)
local out={}for _,bp in ipairs(col.recs_in_box(T.area(),bJ,bK,z0,bL,bM,bN,bC))do
if not bp.hidden then out[#out+1]=bp.s end
end
return out
end
function col.is_hidden(aw)
local A=T.current
if A==nil or A.hiddenSet==nil or aw==nil then return false end
return A.hiddenSet[T.ptr(aw)]==true
end
local function ae()
local S=OF.scaler
if type(S)=="table"and type(S.true_fields)=="function"then return S end
return nil
end
col.scaler=ae
local function am()
local S=ae()if S==nil or S.live==nil then return 1,1,1 end
return S.live.x,S.live.y,S.live.z
end
local function ledger(A,entry)A.ledger=A.ledger or{}A.ledger[#A.ledger+1]=entry
A.ledgerCount=(A.ledgerCount or 0)+1
end
function col.hide(A,ak)if ak.hidden or ak.gone then return false end
local s=ak.s
if J(s)then return false end
A.hiddenCount=A.hiddenCount or 0
if not ak.own and A.hiddenCount>=O.HIDDEN_SURFACES_MAX then
A.capRefused=(A.capRefused or 0)+1
return false
end
local was={type=s.type,flags=s.flags,force=s.force,lowerY=s.lowerY,upperY=s.upperY}
local S=(not ak.own)and ae()or nil
local copy=nil
if S~=nil then
local fl,lo,hi=S.true_fields(s)if fl~=nil then was.flags,was.lowerY,was.upperY=fl,lo,hi end
copy=S.hide_copy_of(s)end
s.flags=s.flags|col.FLAG_INTANGIBLE
s.lowerY,s.upperY=32767,-32768
ak.hidden=true
if not ak.own then
A.hiddenCount=A.hiddenCount+1
A.hiddenSet=A.hiddenSet or{}A.hiddenSet[T.ptr(s)]=true
ledger(A,{k="hide",rec=ak,was=was,copy=copy})else
ak.wasHidden=was
end
return true
end
function col.unhide(A,ax,was)
local s=ax.s
if J(s)then ax.hidden=false;return false end
was=was or ax.wasHidden
if was==nil then return false end
local S=(not ax.own)and ae()or nil
if S~=nil and S.set_true_fields(s,was.flags,was.lowerY,was.upperY)then
s.type,s.force=was.type,was.force
else
s.type,s.flags,s.force,s.lowerY,s.upperY=was.type,was.flags,was.force,was.lowerY,was.upperY
end
ax.hidden=false
if not ax.own and A.hiddenSet~=nil then
A.hiddenSet[T.ptr(s)]=nil
A.hiddenCount=math.max(0,(A.hiddenCount or 1)-1)end
return true
end
local aa={}for _,name in ipairs({"SURFACE_RAYCAST","SURFACE_NO_CAM_COLLISION","SURFACE_NO_CAM_COLLISION_77","SURFACE_NO_CAM_COL_VERY_SLIPPERY","SURFACE_VANISH_CAP_WALLS","SURFACE_SWITCH"})do
local v=_G[name]if type(v)=="number"then aa[v]=true end
end
local function G(v)v=T.round(v)if v>32767 then return 32767 end
if v<-32768 then return-32768 end
return v
end
function col.add(A,aT,a,b,c,ab)ab=ab or{}A.ownCount=A.ownCount or 0
if A.ownCount>=O.OWN_SURFACES_MAX then
A.capRefused=(A.capRefused or 0)+1
return nil
end
local add=T.bound("smlua_collision_add_surface")if add==nil then return nil end
local lx,ly,lz=am()
local bO={x=G(a.x*lx),y=G(a.y*ly),z=G(a.z*lz)}
local bP={x=G(b.x*lx),y=G(b.y*ly),z=G(b.z*lz)}
local bQ={x=G(c.x*lx),y=G(c.y*ly),z=G(c.z*lz)}T.adding=true
local ok,s=pcall(add,false,aT or 0,bO,bP,bQ)T.adding=false
T.ecalls=T.ecalls+6
if not ok or s==nil then return nil end
T.ownSet[T.ptr(s)]=true
if aa[aT]then s.flags=s.flags|col.FLAG_NO_CAM end
if ab.force~=nil then s.force=ab.force end
if type(ab.room)=="number"then s.room=ab.room end
local ag=col.record_of(s,true)if lx~=1 or ly~=1 or lz~=1 then col.rebase(ag,a,b,c)end
ag.tag=ab.tag
ag.force=ab.force
if ab.key~=nil then
ag.kq,ag.ks=ab.key[1],ab.key[2]else
T.applySeq=(T.applySeq or 0)+1
ag.kq,ag.ks=T.applyQ or aj-1,T.applySeq
end
col.index(A)A.colRecs[#A.colRecs+1]=ag
X(A,ag)A.ownRecs=A.ownRecs or{}A.ownRecs[#A.ownRecs+1]=ag
A.ownCount=A.ownCount+1
ledger(A,{k="add",rec=ag})return ag
end
function col.rebase(N,a,b,c)N.a={x=G(a.x),y=G(a.y),z=G(a.z)}N.b={x=G(b.x),y=G(b.y),z=G(b.z)}N.c={x=G(c.x),y=G(c.y),z=G(c.z)}N.minX,N.maxX=math.min(N.a.x,N.b.x,N.c.x),math.max(N.a.x,N.b.x,N.c.x)N.minY,N.maxY=math.min(N.a.y,N.b.y,N.c.y),math.max(N.a.y,N.b.y,N.c.y)N.minZ,N.maxZ=math.min(N.a.z,N.b.z,N.c.z),math.max(N.a.z,N.b.z,N.c.z)end
function col.live_step_aside(A)for _,ay in ipairs((A or{}).ownRecs or{})do
if not ay.gone and not ay.hidden and not J(ay.s)and ay.liveHeld==nil then
local s=ay.s
ay.liveHeld={flags=s.flags,lowerY=s.lowerY,upperY=s.upperY}s.flags=s.flags|col.FLAG_INTANGIBLE
s.lowerY,s.upperY=32767,-32768
end
end
end
function col.live_refit(A)
local mv=T.bound("smlua_collision_move_surface")
local bu,bw,bx=am()
local n=0
for _,ah in ipairs((A or{}).ownRecs or{})do
if not ah.gone and not J(ah.s)then
if mv~=nil then
local a,b,c=ah.a,ah.b,ah.c
pcall(mv,ah.s,{x=G(a.x*bu),y=G(a.y*bw),z=G(a.z*bx)},{x=G(b.x*bu),y=G(b.y*bw),z=G(b.z*bx)},{x=G(c.x*bu),y=G(c.y*bw),z=G(c.z*bx)})end
local aC=ah.liveHeld
if aC~=nil then
if not ah.hidden then
ah.s.flags=aC.flags
if mv==nil then ah.s.lowerY,ah.s.upperY=aC.lowerY,aC.upperY end
end
ah.liveHeld=nil
end
n=n+1
end
end
return n
end
function col.move(A,aq,a,b,c)if not aq.own or aq.gone or J(aq.s)then return false end
local bD=T.bound("smlua_collision_move_surface")if bD==nil then return false end
pcall(bD,aq.s,{x=G(a.x),y=G(a.y),z=G(a.z)},{x=G(b.x),y=G(b.y),z=G(b.z)},{x=G(c.x),y=G(c.y),z=G(c.z)})
local a7=col.record_of(aq.s,true)for k,v in pairs(a7)do if k~="tag"then aq[k]=v end end
X(A,aq)return true
end
function col.reshape(A,P,a,b,c,ao)if not P.own or P.gone or P.removing or P.hidden or J(P.s)then return false end
local bE=T.bound("smlua_collision_move_surface")if bE==nil then return false end
local a8,a9,ba=am()
local ok=pcall(bE,P.s,{x=G(a.x*a8),y=G(a.y*a9),z=G(a.z*ba)},{x=G(b.x*a8),y=G(b.y*a9),z=G(b.z*ba)},{x=G(c.x*a8),y=G(c.y*a9),z=G(c.z*ba)})if not ok then return false end
T.ecalls=T.ecalls+12
col.moves=(col.moves or 0)+1
col.goneCount=(col.goneCount or 0)+1
if ao~=nil and ao~=P.s.type then
P.s.type=ao
if aa[ao]then P.s.flags=P.s.flags|col.FLAG_NO_CAM end
end
local tag,force,kq,ks=P.tag,P.force,P.kq,P.ks
local bb=col.record_of(P.s,true)for k,v in pairs(bb)do P[k]=v end
P.tag,P.force,P.kq,P.ks=tag,force,kq,ks
if a8~=1 or a9~=1 or ba~=1 then col.rebase(P,a,b,c)end
X(A,P)return true
end
T.deleteQueue=T.deleteQueue or{}
local function aD(a6)if a6.gone then return end
a6.gone=true
col.goneCount=(col.goneCount or 0)+1
local s=a6.s
if s~=nil and not J(s)then
T.ownSet[T.ptr(s)]=nil
local bq=T.bound("smlua_collision_delete_surface")if bq~=nil then pcall(bq,s)end
end
end
function col.may_take(A,az)if az==nil or az.hidden or az.gone then return false end
if az.own then return not az.removing end
if J(az.s)then return false end
return(A.hiddenCount or 0)<O.HIDDEN_SURFACES_MAX
end
function col.remove_rec(A,av)if av==nil or not av.own or av.gone or av.removing then return false end
av.removing=true
col.hide(A,av)T.deleteQueue[#T.deleteQueue+1]=av
A.ownCount=math.max(0,(A.ownCount or 1)-1)return true
end
function col.remove_tag(A,tag)
local n=0
for _,aA in ipairs(A.ownRecs or{})do
if aA.tag==tag and not aA.gone and not aA.removing then
aA.removing=true
col.hide(A,aA)T.deleteQueue[#T.deleteQueue+1]=aA
A.ownCount=math.max(0,(A.ownCount or 1)-1)n=n+1
end
end
return n
end
function col.flush(aU)
local q=T.deleteQueue
local n=0
while#q>0 and(aU==nil or n<aU)do
aD(table.remove(q))n=n+1
end
return n
end
col.COMPACT_AT=512
function col.compact(A)if A==nil or A.colRecs==nil then return 0 end
local function live(list)
local out={}for _,br in ipairs(list or{})do
if not br.gone then out[#out+1]=br end
end
return out
end
local n=#A.colRecs
A.colRecs=live(A.colRecs)n=n-#A.colRecs
A.ownRecs=live(A.ownRecs)if A.ledger~=nil then
local kept={}for _,e in ipairs(A.ledger)do
if not(e.k=="add"and e.rec.gone)then kept[#kept+1]=e end
end
A.ledger=kept
A.ledgerCount=#kept
end
A.colGrid={}for _,bF in ipairs(A.colRecs)do X(A,bF)end
col.goneCount=0
col.compactions=(col.compactions or 0)+1
return n
end
T.add_ticker("col.deletes",function(A)if#T.deleteQueue>0 then col.flush(O.RESTORE_DELETES_PER_FRAME)end
if(col.goneCount or 0)>=col.COMPACT_AT and A~=nil then col.compact(A)end
end)T.add_restorer("col",function(A)if A==nil or A.ledger==nil then return 0 end
local n=0
for i=#A.ledger,1,-1 do
local e=A.ledger[i]if e.k=="add"then
if not e.rec.gone then
if not J(e.rec.s)then col.hide(A,e.rec)end
T.deleteQueue[#T.deleteQueue+1]=e.rec
end
elseif e.k=="hide"then
col.unhide(A,e.rec,e.was)
local S=ae()if e.copy~=nil and S~=nil then S.bring_copy_back(e.copy)end
end
n=n+1
end
if#T.deleteQueue<=O.RESTORE_DELETES_PER_FRAME then col.flush()end
A.ledger,A.ownRecs,A.ownCount,A.hiddenCount,A.hiddenSet={},{},0,0,{}A.colGrid=nil
return n
end)
local ad=T.fnv
table.insert(T.hashers,function(h)for _,s in ipairs(T.staticList)do
if not J(s)and s.poolType==0 and not T.ownSet[T.ptr(s)]then
local flags,aP,aQ=s.flags,s.lowerY,s.upperY
local S=ae()if S~=nil then
local bG,bR,bS=S.true_fields(s)if bG~=nil then flags,aP,aQ=bG,bR,bS end
end
h=ad(h,s.type);h=ad(h,flags);h=ad(h,s.force)h=ad(h,aP);h=ad(h,aQ)
local v1,v2,v3=s.vertex1,s.vertex2,s.vertex3
h=ad(h,v1.x);h=ad(h,v1.y);h=ad(h,v1.z)h=ad(h,v2.x);h=ad(h,v2.y);h=ad(h,v2.z)h=ad(h,v3.x);h=ad(h,v3.y);h=ad(h,v3.z)end
end
local own=0
for p in pairs(T.ownSet)do if p~=nil then own=own+1 end end
return ad(h,own)end)
function col.stats(A)return{surfaces={recorded=#T.staticList,own=A and A.ownCount or 0,hidden=A and A.hiddenCount or 0,queued=#T.deleteQueue}}end
function col.on_add_surface(aV,aW)if aW then return end
if T.adding then return end
if OF.scaler~=nil and OF.scaler.adding then return end
col.note_static(aV)end
if hook_event~=nil and HOOK_ON_ADD_SURFACE~=nil then
hook_event(HOOK_ON_ADD_SURFACE,col.on_add_surface,{route="static"})end
if OF.scaler~=nil and type(OF.scaler.listen)=="function"then
OF.scaler.listen(function(aE)
local A=T.current
if A==nil then return end
if aE=="begin"then
col.live_step_aside(A)elseif aE=="settled"or aE=="restored"then
col.live_refit(A)end
end)end
function O.col_ready()return true
end
