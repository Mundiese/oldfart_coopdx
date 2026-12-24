local aD=OF.bind("get_network_area_timer",0)
OF=OF or{}
OF.scaler=OF.scaler or{}
local G=OF.scaler
local N,J,O,P=math.floor,math.abs,math.max,math.min
local ag,a_,a0,ay=math.log,math.exp,math.cos,math.pi
G.S16=32767
G.EDGE=32000
G.FRAMES=45
G.MAX_FRAMES=300
G.MAX_STEP=1.06
G.BAKE_PER_FRAME=400
G.TRASH_PER_FRAME=12
G.READ_PER_FRAME=300
G.SWEEP_PER_FRAME=150
G.BUDGET_MS=1.5
G.PREFETCH_MS=3
G.PREFETCH_FRAMES=12
G.CATCHUP_MS=3
G.CHUNK=4000
G.LEAST=0.25
G.PACKET="ofScale"
local aK=SURFACE_FLAG_INTANGIBLE or 8
local bu=SURFACE_POOL_STATIC or 0
local bj=SURFACE_POOL_SOC or 2
G.recs={}G.read=0
G.fresh=true
G.where=nil
G.live={x=1.0,y=1.0,z=1.0}G.total={x=1.0,y=1.0,z=1.0}G.move=nil
G.copies=nil
G.baking=nil
G.trash={}G.aside=false
G.carriers={}G.blobs=nil
G.adding=false
G.door={s=1.0,frames=0,start=0,level=nil,area=nil,round=0}G.lavaDy=0
G.lavaMove=nil
G.why=nil
G.stats={moves=0,bakes=0,restores=0,deleted=0,refused=0,carried=0,blobs=0,lastBlobMs=0}G.listeners={}
local function U(name)
local fn=_G[name]if type(fn)=="function"then return fn end
return nil
end
local function T()
local c=U("clock_elapsed_f64")or U("clock_elapsed")if c==nil then return nil end
local ok,v=pcall(c)if not ok or type(v)~="number"then return nil end
return v*1000
end
G.ms_now=T
local a1=nil
local function aY()a1=T()end
local function aq()if a1==nil then return false end
local t=T()if t==nil then return false end
return t-a1>=G.BUDGET_MS
end
G.budget_open,G.over_budget=aY,aq
G.perf={frames=0,last={},worst={},sum={},since=nil}
local function aU(phase,d)
local p=G.perf
p.last[phase]=d
if d>(p.worst[phase]or 0)then p.worst[phase]=d end
p.sum[phase]=(p.sum[phase]or 0)+d
end
local function ad(phase,t0)if t0==nil then return end
local t=T()if t==nil then return end
aU(phase,t-t0)end
G.perf_add,G.perf_ms=ad,aU
local function b7(h)return~h end
function G.dead(h)if h==nil then return true end
if type(h)=="table"then return h.freed==true end
local ok,dl=pcall(b7,h)if not ok then return false end
return dl==true
end
local function ba(cD)
local bb=OF.terrain
if type(bb)=="table"and type(bb.is_own)=="function"then
local ok,own=pcall(bb.is_own,cD)if ok and own then return true end
end
return false
end
function G.ease(u)if u<=0 then return 0 end
if u>=1 then return 1 end
return 0.5-0.5*a0(ay*u)end
function G.factor_at(from,to,start,frames,now)if frames==nil or frames<=0 then return to end
local u=(now-start)/frames
if u>=1 then return to end
if u<=0 then return from end
if from==0 or to==0 then
return from+(to-from)*G.ease(u)end
local e=G.ease(u)if(from>0)==(to>0)then
local dm=from>0 and 1 or-1
local a,b=ag(J(from)),ag(J(to))return dm*a_(a+(b-a)*e)end
local bB=G.flat()
local a,b=ag(J(from)/bB),ag(J(to)/bB)
local total=a+b
if total<=0 then return e<0.5 and from or to end
local at=e*total
if at<=a then
return(from>0 and 1 or-1)*bB*a_(a-at)end
return(to>0 and 1 or-1)*bB*a_(at-a)end
function G.flat()
local bC=OF.warp
if type(bC)=="table"and type(bC.FLAT)=="number"and bC.FLAT>0 then
return bC.FLAT
end
return 1/128
end
function G.least_frames(from,to)
local most=0
for _,axis in ipairs({"x","y","z"})do
local a,b=from[axis],to[axis]if a~=0 and b~=0 then
if(a>0)==(b>0)then
most=O(most,J(ag(b/a)))else
local cK=G.flat()most=O(most,ag(J(a)/cK)+ag(J(b)/cK))end
end
end
if most==0 then return 0 end
return math.ceil(most*(ay/2)/ag(G.MAX_STEP))end
local function scaled(v,f)return N(v*f+0.5)end
G.scaled=scaled
G.limitWalk=0
local function aE(C,r)
local e=r.soc and C.soc or C.ext
local cE,cF,cG=J(r.x1),J(r.y1),J(r.z1)
local v=J(r.x2);if v>cE then cE=v end
v=J(r.x3);if v>cE then cE=v end
v=J(r.y2);if v>cF then cF=v end
v=J(r.y3);if v>cF then cF=v end
v=J(r.z2);if v>cG then cG=v end
v=J(r.z3);if v>cG then cG=v end
if cE>e.x then e.x=cE end
if cF>e.y then e.y=cF end
if cG>e.z then e.z=cG end
end
local function aL(e,s,b)
local most=math.huge
if e>0 then most=G.EDGE/e end
if s>0 then most=P(most,J(b)*G.EDGE/s)end
if most==math.huge then most=G.EDGE/8192 end
return most
end
function G.limits()
local bk=G.recs
local C=G.limitCache
if C==nil or C.recs~=bk or C.n>#bk then
C={recs=bk,n=0,ext={x=0,y=0,z=0},soc={x=0,y=0,z=0},late={},x=0,y=0,z=0}G.limitCache=C
end
local late=C.late
if#late>0 then
for i=#late,1,-1 do
local r=late[i]if r.x1~=nil then
aE(C,r)late[i]=late[#late]late[#late]=nil
end
end
end
local n=#bk
if C.n<n then
for i=C.n+1,n do
local r=bk[i]if r~=nil then
if r.x1~=nil then aE(C,r)else late[#late+1]=r end
end
end
G.limitWalk=G.limitWalk+(n-C.n)C.n=n
end
local ext,a3=C.ext,C.soc
local dn,by,dp=G.base_xyz()if C.ex==ext.x and C.ey==ext.y and C.ez==ext.z and C.sx==a3.x and C.sy==a3.y and C.sz==a3.z
and C.bx==dn and C.by==by and C.bz==dp then
return C.x,C.y,C.z
end
C.x,C.y,C.z=aL(ext.x,a3.x,dn),aL(ext.y,a3.y,by),aL(ext.z,a3.z,dp)C.ex,C.ey,C.ez,C.sx,C.sy,C.sz=ext.x,ext.y,ext.z,a3.x,a3.y,a3.z
C.bx,C.by,C.bz=dn,by,dp
return C.x,C.y,C.z
end
function G.base_xyz()
local b8=OF.warp
if type(b8)=="table"and type(b8.land_loaded)=="function"then
return b8.land_loaded()end
return 1,1,1
end
function G.base()
local x,y,z=G.base_xyz()return{x=x,y=y,z=z}end
function G.clamp(want)
local dH,ly,dI=G.limits()
local got={x=want.x,y=want.y,z=want.z}
local cL=false
for axis,most in pairs({x=dH,y=ly,z=dI})do
if J(got[axis])>most then
got[axis]=got[axis]<0 and-most or most
cL=true
end
end
if cL then
return got,"the course would pass the edge of the world - it stops where it still fits"end
return got,nil
end
local a4,bh,aP=nil,nil,nil
local function X()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
local level,area=np.currLevelNum,np.currAreaIndex
if level~=a4 or area~=bh or aP==nil then
a4,bh=level,area
aP=tostring(level)..":"..tostring(area)end
return aP
end
local function av()G.recs={}G.read=0
G.fresh=true
G.live={x=1.0,y=1.0,z=1.0}G.total=G.base()G.move=nil
G.copies=nil
G.baking=nil
G.trash={}G.aside=false
G.carriers={}G.blobs=nil
G.lavaDy=0
G.lavaMove=nil
G.lavaBox=nil
G.byPtr=nil
G.sheets=nil
G.lavaNodes=nil
G.lavaShown=false
G.sheetObjs={}G.sweepAt=1
G.limitCache=nil
G.refusedFor=nil
end
G.forget_course=av
local function aQ(r,h)
local a,b,c=h.vertex1,h.vertex2,h.vertex3
if a==nil or b==nil or c==nil then return false end
r.x1,r.y1,r.z1=a.x or 0,a.y or 0,a.z or 0
r.x2,r.y2,r.z2=b.x or 0,b.y or 0,b.z or 0
r.x3,r.y3,r.z3=c.x or 0,c.y or 0,c.z or 0
return true
end
function G.on_add_surface(am,cH)if cH or G.adding or am==nil then return end
if ba(am)then return end
if OF.gravplanet~=nil and OF.gravplanet.loadingCollision then return end
local bD=am.poolType
if bD~=nil and bD~=bu and bD~=bj then return end
local first=G.recs[1]if first~=nil and G.dead(first.h)then
local aV=G.live
av()G.lavaTries,G.lavaTryAt=0,0
if aV~=nil and(aV.x~=1 or aV.y~=1 or aV.z~=1)and type(OF.warp)=="table"and OF.warp.landLive~=nil then
OF.warp.landLive={x=1.0,y=1.0,z=1.0}end
end
local t=am.type
local r={h=am,ready=false,lava=t==(SURFACE_BURNING or 1),soc=bD==bj,terrain=G.fresh,fl0=am.flags or 0,}aQ(r,am)
local bl=G.recs
bl[#bl+1]=r
local C=G.limitCache
if C~=nil and C.recs==bl and C.n==#bl-1 then
if r.x1~=nil then aE(C,r)else C.late[#C.late+1]=r end
C.n=#bl
else
G.limits()end
end
local function b9(r)
local h=r.h
if G.dead(h)then r.gone=true;r.ready=true;return false end
if r.x1==nil and not aQ(r,h)then r.gone=true;r.ready=true;return false end
if r.fl0==nil then r.fl0=h.flags or 0 end
r.t,r.f,r.fl,r.rm=h.type or 0,h.force or 0,h.flags or 0,h.room or 0
r.lo,r.hi=h.lowerY or 0,h.upperY or 0
r.own=r.soc and h.object or nil
r.ready=true
return true
end
function G.prepare(budget)
local ca=G.recs
local cb=#ca
if budget~=nil then cb=P(cb,G.read+budget)end
for i=G.read+1,cb do
b9(ca[i])G.read=i
end
return G.read>=#ca
end
G.COVERED_READ_MS=12
function G.prepare_for(ms)
local dr=T()
local most=math.ceil(#G.recs/math.max(1,G.READ_PER_FRAME))+1
local guard=0
repeat
guard=guard+1
if G.prepare(G.READ_PER_FRAME)then return true end
local t=T()until dr==nil or t==nil or t-dr>=ms or not(guard<most)return G.read>=#G.recs
end
function G.covered()
local d3=OF.transition
return type(d3)=="table"and d3.phase=="hold"end
function G.course_read()return G.read>=#G.recs
end
local function aa(r)if not r.ready or r.gone then return false end
if r.h~=nil and G.dead(r.h)then r.gone=true;return false end
if OF.util.has_flag(r.fl0 or r.fl or 0,aK)then return false end
local bd=OF.terrain
if type(bd)=="table"and type(bd.is_hidden)=="function"then
local ok,hidden=pcall(bd.is_hidden,r.h)if ok and hidden then return false end
end
return true
end
G.rec_counts=aa
local function ax(h,r)if h==nil or G.dead(h)then return false end
h.flags=OF.util.add_flag(r~=nil and r.fl or(h.flags or 0),aK)h.lowerY=32767
h.upperY=-32768
return true
end
local function bW(r)if r==nil or r.h==nil or G.dead(r.h)then return false end
r.h.flags=r.fl
r.h.lowerY=r.lo
r.h.upperY=r.hi
return true
end
local function aR(on)if G.aside==on then return end
for _,r in ipairs(G.recs)do
if aa(r)then
if on then ax(r.h,r)else bW(r)end
end
end
G.aside=on
end
G.set_aside=aR
local function ae(list)if list==nil then return end
for _,c in ipairs(list)do
if ax(c.h,nil)then G.trash[#G.trash+1]=c.h end
end
end
function G.streams(bX)
local bn,aO={},nil
local function open()aO={verts={},map={},groups={},order={},recs=0}bn[#bn+1]=aO
end
open()for _,r in ipairs(G.recs)do
if aa(r)and(bX==nil or bX(r))then
if#aO.verts//3+3>G.CHUNK then open()end
local cs={}
local cM={r.x1,r.y1,r.z1,r.x2,r.y2,r.z2,r.x3,r.y3,r.z3}for k=0,2 do
local x,y,z=cM[k*3+1],cM[k*3+2],cM[k*3+3]
local key=x..","..y..","..z
local i=aO.map[key]if i==nil then
local v=aO.verts
v[#v+1]=x;v[#v+1]=y;v[#v+1]=z
i=#v//3-1
aO.map[key]=i
end
cs[k+1]=i
end
local g=aO.groups[r.t]if g==nil then
g={t=r.t,tris={}}aO.groups[r.t]=g
aO.order[#aO.order+1]=r.t
end
local aS=g.tris
aS[#aS+1]=cs[1];aS[#aS+1]=cs[2];aS[#aS+1]=cs[3]aS[#aS+1]=r.f or 0
aO.recs=aO.recs+1
end
end
local out={}for _,c in ipairs(bn)do
if c.recs>0 then
local s={0x40,#c.verts//3}for i=1,#c.verts do s[#s+1]=c.verts[i]end
for _,t in ipairs(c.order)do
local g=c.groups[t]
local force=OF.util.optional("surface_has_force",false,t)==true
s[#s+1]=t
s[#s+1]=#g.tris//4
for i=1,#g.tris,4 do
s[#s+1]=g.tris[i];s[#s+1]=g.tris[i+1];s[#s+1]=g.tris[i+2]if force then s[#s+1]=g.tris[i+3]end
end
end
s[#s+1]=0x41
s[#s+1]=0x42
out[#out+1]=s
end
end
return out
end
function G.stream_hash(s)
local h=5381
for i=1,#s do h=(h*33+(s[i]%65536))%4294967291 end
return h
end
function G.col_bytes(name,s)
local out={string.pack("<BB",0x0B,#name),name,string.pack("<I4",#s)}for i=1,#s,2048 do
local j=P(#s,i+2047)out[#out+1]=string.pack("<"..string.rep("h",j-i+1),table.unpack(s,i,j))end
return table.concat(out)end
function G.load_stream(s)
local name=string.format("of_scaler_%08x.col",G.stream_hash(s))
local fs=OF.fsb.fs(true)if fs==nil then return nil,"this build cannot write the course for its carrier"end
local file=OF.util.optional("mod_fs_get_file",nil,fs,name)or OF.util.optional("mod_fs_create_file",nil,fs,name,false)if file==nil then return nil,"the course could not be written for its carrier"end
if(file.size or 0)>0 then OF.util.optional("mod_fs_file_erase",nil,file,file.size)end
OF.util.optional("mod_fs_file_write_bytes",nil,file,G.col_bytes(name,s))
local dt=string.format(MOD_FS_URI_FORMAT or"modfs:/%s/%s",fs.modPath or"",name)
local col=OF.util.optional("smlua_collision_util_get",nil,dt)
OF.util.optional("mod_fs_delete_file",nil,fs,name)if col==nil then return nil,"the engine did not take the course for its carrier"end
return col,nil
end
G.blobCache={}
function G.blob_key(cc)
local n,a,b=0,0,0
local M=4294967291
for i,r in ipairs(G.recs)do
if aa(r)then
n=n+1
local c=((r.x1 or 0)*3+(r.y1 or 0)*5+(r.z1 or 0)*7+(r.x2 or 0)*11+(r.y2 or 0)*13+(r.z2 or 0)*17+(r.x3 or 0)*19+(r.y3 or 0)*23+(r.z3 or 0)*29+(r.t or 0)*31+(r.f or 0)*37)%M
if r.soc then c=c+41 end
if r.lava then c=c+43 end
a=(a*33+c+i)%M
b=(b+c*(i%65521+1))%M
end
end
return string.format("%s|%.0f|%.0f|%.0f|%s",tostring(X()),n,a,b,cc and"l"or"-")end
local function aZ()
local dJ=OF.util.optional("clock_elapsed_f64",0)
local aA={}
local a2=G.lavaDy~=0 or G.lavaMove~=nil
local ao={{lava=false,soc=true,fn=function(r)return r.soc end},}if a2 then
ao[#ao+1]={lava=false,fn=function(r)return not r.soc and not r.lava end}ao[#ao+1]={lava=true,fn=function(r)return not r.soc and r.lava end}else
ao[#ao+1]={lava=false,fn=function(r)return not r.soc end}end
local key=G.blob_key(a2)
local kept=G.blobCache[key]if kept~=nil then
G.stats.blobHits=(G.stats.blobHits or 0)+1
for i=1,#kept do
local b=kept[i]aA[i]={col=b.col,lava=b.lava,soc=b.soc}end
else
for _,f in ipairs(ao)do
for _,s in ipairs(G.streams(f.fn))do
local col,why=G.load_stream(s)if col==nil then return nil,why end
aA[#aA+1]={col=col,lava=f.lava,soc=f.soc==true}end
end
local copy={}for i=1,#aA do
local b=aA[i]copy[i]={col=b.col,lava=b.lava,soc=b.soc}end
G.blobCache[key]=copy
G.blobCacheN=(G.blobCacheN or 0)+1
end
G.stats.blobs=G.stats.blobs+#aA
G.stats.lastBlobMs=((OF.util.optional("clock_elapsed_f64",0)or 0)-(dJ or 0))*1000
G.blobs=aA
G.blobsLava=a2
G.blobsSig=G.recs_sig()return aA,nil
end
G.build_blobs=aZ
function G.recs_sig()
local n,cN=0,0
for i,r in ipairs(G.recs)do
if aa(r)then n=n+1;cN=(cN+i*2654435761+(r.t or 0)*40503*i)%4294967296 end
end
return n*4294967296+cN
end
G.CARRIER=nil
local function bo(o)o.oFlags=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
o.oCollisionDistance=100000
o.oDrawingDistance=100000
end
local function bp(o)
local dq=N(tonumber(o.oBehParams2ndByte)or 0)
local bE=G.blobs~=nil and G.blobs[dq+1]or nil
if bE==nil or not G.carrying()then
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local live=bE.soc and G.live or G.total
o.collisionData=bE.col
o.oPosX,o.oPosZ=0,0
o.oPosY=bE.lava and G.lavaDy or 0
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oCollisionDistance=100000
OF.util.optional("obj_scale_xyz",nil,o,live.x,live.y,live.z)
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 0x06,O_FACE_ANGLE_INDEX or 0x12)
local load=U("load_object_collision_model")if load~=nil then load()end
G.stats.carried=G.stats.carried+1
end
if type(hook_behavior)=="function"then
G.CARRIER=hook_behavior(nil,OBJ_LIST_SURFACE,true,bo,bp,"bhvOfScalerCarrier")end
function G.kept(o)if o~=nil and OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
return o
end
function G.carrying()return G.move~=nil or G.baking~=nil or G.lavaMove~=nil
end
local function ap()
local n=0
for _,o in ipairs(G.carriers)do
if OF.util.alive(o)and(o.activeFlags or 0)~=0
and(G.CARRIER==nil
or OF.util.optional("obj_has_behavior_id",0,o,G.CARRIER)~=0)then
n=n+1
end
end
return n
end
G.carriers_alive=ap
local function ai()if G.blobs==nil then
local _,why=aZ()if G.blobs==nil then return false,why end
end
if G.CARRIER==nil then return false,"this build has no carrier"end
if G.blobs~=nil and ap()==#G.blobs then return true end
G.carriers={}for i=1,#G.blobs do
local o=nil
if OF.util.asks(OF.slots,"spawn_non_sync")then
o=G.kept(OF.slots.spawn_non_sync(G.CARRIER,E_MODEL_NONE or 0,0,0,0,nil,true))end
if o==nil then return false,"no object slot was free for the carrier"end
o.oBehParams2ndByte=i-1
G.carriers[#G.carriers+1]=o
end
return true
end
G.spawn_carriers=ai
local function cd(r,b,kind)
local add=U("smlua_collision_add_surface")if add==nil then return nil end
local ok,h
G.adding=true
if r.soc then
local f=b.live
ok,h=pcall(add,false,kind or r.t,{x=scaled(r.x1,f.x),y=scaled(r.y1,f.y),z=scaled(r.z1,f.z)},{x=scaled(r.x2,f.x),y=scaled(r.y2,f.y),z=scaled(r.z2,f.z)},{x=scaled(r.x3,f.x),y=scaled(r.y3,f.y),z=scaled(r.z3,f.z)})else
local bF=0
if r.lava and b.dy~=0 and b.total.y~=0 then bF=N(b.dy/b.total.y+0.5)end
G.shaping=true
ok,h=pcall(add,false,kind or r.t,{x=r.x1,y=r.y1+bF,z=r.z1},{x=r.x2,y=r.y2+bF,z=r.z2},{x=r.x3,y=r.y3+bF,z=r.z3})G.shaping=false
end
G.adding=false
if not ok or h==nil then return nil end
h.force=r.f or 0
if not OF.util.has_flag(h.flags or 0,aK)then h.flags=r.fl0 or r.fl or 0 end
h.room=r.rm or 0
if r.own~=nil then h.object=r.own end
return h
end
local function a5()if G.baking~=nil then
ae(G.baking.list)G.baking=nil
end
G.baking={at=1,list={},live={x=G.live.x,y=G.live.y,z=G.live.z},total={x=G.total.x,y=G.total.y,z=G.total.z},dy=G.lavaDy}end
G.bake_start=a5
function G.bake_step(budget)
local b=G.baking
if b==nil then return true end
local bG=G.recs
local ce=P(#bG,b.at+(budget or#bG)-1)
local done=ce
for i=b.at,ce do
local r=bG[i]if aa(r)then
local kind=G.submerged(r,b)and(SURFACE_BURNING or 1)or nil
local h=cd(r,b,kind)if h~=nil then b.list[#b.list+1]={h=h,rec=r}end
end
if i<ce and(i-b.at)%16==15 and aq()then done=i;break end
end
b.at=done+1
return b.at>#bG
end
function G.submerged(r,b)
local dy=b~=nil and b.dy or G.lavaDy
if dy<=0 or r.lava then return false end
local a6=G.sheets
if a6==nil and G.lavaBox~=nil then a6={G.lavaBox}end
if a6==nil or#a6==0 then return false end
local fy=G.total.y
if b~=nil and b.total~=nil then fy=b.total.y end
local hi=O(r.y1,r.y2,r.y3)*fy
local du=(r.x1+r.x2+r.x3)/3
local dv=(r.z1+r.z2+r.z3)/3
local under=false
for _,box in ipairs(a6)do
if hi<box.top*fy+dy and du>=box.x1 and du<=box.x2
and dv>=box.z1 and dv<=box.z2 then
under=true
break
end
end
if not under then return false end
local nx=(r.y2-r.y1)*(r.z3-r.z2)-(r.z2-r.z1)*(r.y3-r.y2)
local ny=(r.z2-r.z1)*(r.x3-r.x2)-(r.x2-r.x1)*(r.z3-r.z2)
local nz=(r.x2-r.x1)*(r.y3-r.y2)-(r.y2-r.y1)*(r.x3-r.x2)
local db=math.sqrt(nx*nx+ny*ny+nz*nz)if db<=0 then return false end
return ny/db>0.7
end
local aB={}for _,name in ipairs({"OBJ_LIST_SURFACE","OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_LEVEL","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_POLELIKE","OBJ_LIST_DEFAULT","OBJ_LIST_SPAWNER"})do
local id=_G[name]if type(id)=="number"then aB[#aB+1]=id end
end
G.OBJ_LISTS=aB
local function R(v,f)if v==nil or v.x==nil then return end
v.x,v.y,v.z=v.x*f.x,v.y*f.y,v.z*f.z
end
local function bq(o,r)if o.oPosX==nil then return end
o.oPosX,o.oPosY,o.oPosZ=o.oPosX*r.x,o.oPosY*r.y,o.oPosZ*r.z
if o.oHomeX~=nil then
o.oHomeX,o.oHomeY,o.oHomeZ=o.oHomeX*r.x,o.oHomeY*r.y,o.oHomeZ*r.z
end
local ct=o.header~=nil and o.header.gfx or nil
if ct~=nil then
R(ct.pos,r)
local S=OF.spawner
if o.collisionData~=nil and ct.scale~=nil
and not(S~=nil and type(S.scaler_keeps_size)=="function"and S.scaler_keeps_size(o))then
local s=ct.scale
OF.util.optional("obj_scale_xyz",nil,o,(s.x or 1)*r.x,(s.y or 1)*r.y,(s.z or 1)*r.z)end
end
end
local function bH(o)
local F=OF.forge
if F~=nil and type(F.is_picture)=="function"and F.is_picture(o)then return true end
if G.CARRIER==nil then return false end
return OF.util.optional("obj_has_behavior_id",0,o,G.CARRIER)~=0
end
function G.carry_all(r,was,now)if r.x==1 and r.y==1 and r.z==1 then return 0 end
if OF.util.asks(OF.spawner,"wake_all")then OF.spawner.wake_all()end
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates~=nil and gMarioStates[i]or nil
if m~=nil and m.pos~=nil then
R(m.pos,r)if m.floorHeight~=nil then m.floorHeight=m.floorHeight*r.y end
if m.ceilHeight~=nil then m.ceilHeight=m.ceilHeight*r.y end
local mo=m.marioObj
if mo~=nil then
mo.oPosX,mo.oPosY,mo.oPosZ=m.pos.x,m.pos.y,m.pos.z
local dc=mo.header~=nil and mo.header.gfx or nil
if dc~=nil then R(dc.pos,r)end
end
n=n+1
end
end
local cf=OF.warp
if type(cf)=="table"and type(cf.land_live_objects)=="function"then
n=n+(cf.land_live_objects(r.x,r.y,r.z,was,now)or 0)
local br=gLakituState
if br~=nil then
R(br.pos,r);R(br.focus,r)R(br.goalPos,r);R(br.goalFocus,r)R(br.curPos,r);R(br.curFocus,r)end
local cg=gMarioStates~=nil and gMarioStates[0]~=nil and gMarioStates[0].area~=nil
and gMarioStates[0].area.camera or nil
if cg~=nil then R(cg.pos,r);R(cg.focus,r)end
return n
end
local first,bY=U("obj_get_first"),U("obj_get_next")if first~=nil and bY~=nil then
for _,list in ipairs(aB)do
local o=first(list)
local ch=0
while o~=nil and ch<1500 do
if not bH(o)then bq(o,r);n=n+1 end
ch=ch+1
o=bY(o)end
end
end
local bs=gLakituState
if bs~=nil then
R(bs.pos,r);R(bs.focus,r)R(bs.goalPos,r);R(bs.goalFocus,r)R(bs.curPos,r);R(bs.curFocus,r)end
local cO=gMarioStates~=nil and gMarioStates[0]~=nil and gMarioStates[0].area~=nil
and gMarioStates[0].area.camera or nil
if cO~=nil then R(cO.pos,r);R(cO.focus,r)end
return n
end
local ci,aW={x=1,y=1,z=1},{x=1,y=1,z=1}
local function bt()
local cj=OF.warp
if type(cj)~="table"or type(cj.land_live_target)~="function"then
return ci,nil
end
local ok,mx,my,mz,why=cj.land_live_target()if not ok then return nil,why end
aW.x,aW.y,aW.z=mx,my,mz
return aW,nil
end
G.DOOR_WAIT=300
local function aw(d)
local now=OF.util.asks(OF,"packet_round")and OF.packet_round()or 0
if d.round==now then return true end
local c8=tonumber(OF.util.optional("get_network_area_timer",0))or 0
if d.heardIn~=nil and d.heardIn==now and(c8-(d.heardAt or 0))<G.DOOR_WAIT then
return false,true
end
return false,false
end
G.door_round_ok=aw
local function aF(now)
local d=G.door
if d.s==1.0 and d.frames==0 then return 1.0 end
local ok,cI=aw(d)if not ok then
if not cI then G.door={s=1.0,frames=0,start=0,round=0}end
return 1.0
end
if d.where~=nil and d.where~=X()then return 1.0 end
return G.factor_at(d.from or 1.0,d.s,d.start,d.frames,now)end
G.door_factor=aF
local function bi()
local d=G.door
if d.s==1.0 and d.frames==0 then return 1.0 end
if not aw(d)then return 1.0 end
if d.where~=nil and d.where~=X()then return 1.0 end
return d.s
end
G.door_goal=bi
function G.door_frames_left(now)
local d=G.door
if d.frames==nil or d.frames<=0 or d.s==1.0 then return nil end
local left=d.frames-(now-(d.start or now))if left<=0 then return nil end
return left
end
local bI={lx=nil,ly=nil,lz=nil,d=nil,limits=nil,got=nil,why=nil}
function G.target(now)
local lobby,why=bt()if lobby==nil then return nil,why end
aF(now)
local d=bi()
local M=bI
local dK,dL,dM=G.limits()
local bZ=dK*1e12+dL*1e6+dM
if M.got~=nil and M.lx==lobby.x and M.ly==lobby.y and M.lz==lobby.z and M.d==d
and M.limits==bZ then
return M.got,M.why
end
local want={x=lobby.x*d,y=lobby.y*d,z=lobby.z*d}if want.x==0 or want.y==0 or want.z==0 then return nil,"a size of nothing"end
local got,cP=G.clamp(want)M.lx,M.ly,M.lz,M.d,M.limits,M.got,M.why=lobby.x,lobby.y,lobby.z,d,bZ,got,cP
return got,cP
end
local function same(a,b)return J(a.x-b.x)<1e-6 and J(a.y-b.y)<1e-6 and J(a.z-b.z)<1e-6
end
G.same=same
local function aH(a)return J(a.x-1)<1e-6 and J(a.y-1)<1e-6 and J(a.z-1)<1e-6
end
local function aj()return tonumber(aD())or 0
end
local function bJ(c9,a,b)for _,fn in ipairs(G.listeners)do pcall(fn,c9,a,b)end
end
function G.listen(fn)if type(fn)~="function"then return false end
G.listeners[#G.listeners+1]=fn
return true
end
local cQ,cR,cS,ck,a7=nil,nil,nil,nil,0
local function ak()
local cl=OF.warp
if type(cl)=="table"and type(cl.land_live)=="function"then
local l=G.live
cQ,cR,cS,ck,a7=l.x,l.y,l.z,#G.recs,0
cl.land_live(l.x,l.y,l.z,ck)end
end
local function bf()
local l=G.live
a7=a7+1
if l.x~=cQ or l.y~=cR or l.z~=cS or#G.recs~=ck or a7>=30 then
ak()end
end
local function bg(size)
local base=G.base()
local m={x=size.x/base.x,y=size.y/base.y,z=size.z/base.z}
local was=G.live
local r={x=m.x/was.x,y=m.y/was.y,z=m.z/was.z}
local cm=G.total
G.total={x=size.x,y=size.y,z=size.z}if aH(r)then return false end
local bK=OF.warp
local cT=type(bK)=="table"and bK.liveSizedMs or 0
local dw=T()G.carry_all(r,cm,G.total)
local t1=T()G.live=m
ak()if dw~=nil and t1~=nil then
local cu=(type(bK)=="table"and bK.liveSizedMs or 0)-(cT or 0)aU("carry",(t1-dw)-cu)aU("size",cu)ad("pub",t1)end
bJ("ratio",r)return true
end
G.step_to=bg
local function aM(to,frames,now)if G.baking~=nil then
ae(G.baking.list)G.baking=nil
end
local from={x=G.total.x,y=G.total.y,z=G.total.z}if aH(G.live)then pcall(G.rooms_keep)end
local least=G.least_frames(from,to)frames=O(frames or G.FRAMES,least)frames=P(frames,G.MAX_FRAMES)G.prepare(nil)
local cn=G.lavaDy~=0 or G.lavaMove~=nil
if G.blobs~=nil and G.blobsLava~=cn then G.blobs=nil end
if G.blobs~=nil and G.blobsSig~=G.recs_sig()then
G.blobs=nil
G.stats.reblobs=(G.stats.reblobs or 0)+1
for _,o in ipairs(G.carriers)do
if OF.util.alive(o)and(o.activeFlags or 0)~=0 and G.CARRIER~=nil
and OF.util.optional("obj_has_behavior_id",0,o,G.CARRIER)~=0 then
OF.util.optional("obj_mark_for_deletion",nil,o)end
end
G.carriers={}end
local ok,why=ai()if not ok then
G.why=why
G.refusedFor={x=to.x,y=to.y,z=to.z}G.stats.refused=G.stats.refused+1
return false
end
G.refusedFor=nil
G.move={from=from,to={x=to.x,y=to.y,z=to.z},start=now,frames=frames,pending=true,mark=G.stats.carried}G.stats.moves=G.stats.moves+1
return true
end
G.begin_move=aM
local function ab(mark)return G.stats.carried-mark>=#G.carriers and#G.carriers>0
end
G.carriers_ready=ab
local function aC()bJ("begin")aR(true)if G.copies~=nil then
ae(G.copies)G.copies=nil
end
end
G.take_over=aC
local function b_()G.move=nil
if OF.util.asks(OF.spawner,"wake_all")then OF.spawner.wake_all()end
if aH(G.live)and G.lavaDy==0 then
aR(false)ae(G.copies)G.copies=nil
G.stats.restores=G.stats.restores+1
ak()bJ("restored")return
end
a5()end
local function bL()if G.baking==nil then return end
if G.bake_step(G.BAKE_PER_FRAME)then
ae(G.copies)G.copies=G.baking.list
G.baking=nil
G.stats.bakes=G.stats.bakes+1
bJ("settled",G.live)end
end
local function bw()
local dd=U("smlua_collision_delete_surface")if dd==nil then
if next(G.trash)~=nil then G.trash={}end
return
end
local n=0
while#G.trash>0 and n<G.TRASH_PER_FRAME do
if n>0 and aq()then break end
local h=table.remove(G.trash)if h~=nil and not G.dead(h)then
pcall(dd,h)G.stats.deleted=G.stats.deleted+1
end
n=n+1
end
end
function G.sweep(budget,whole)
local list=G.copies
if list==nil or#list==0 then return 0 end
local co=G.dead
local at=G.sweepAt or 1
local n=0
for k=1,P(budget or#list,#list)do
if not whole and k%16==0 and aq()then break end
if at>#list then at=1 end
local c=list[at]
local r=c.rec
local cp=c.h
if cp~=nil then
local rh=r.h
if rh==nil or co(rh)then
if not co(cp)then
if ax(cp,nil)then G.trash[#G.trash+1]=cp end
c.h=nil
end
else
local t,f=rh.type,rh.force
local cU=t~=nil and t~=r.t
local cV=f~=nil and f~=r.f
if(cU or cV)and not co(cp)then
if cU then
r.t=t
if not G.submerged(r,nil)then cp.type=t end
end
if cV then r.f=f;cp.force=f end
end
end
end
at=at+1
n=n+1
end
G.sweepAt=at
return n
end
function G.follow_now()
local list=G.copies
if list==nil then return 0 end
return G.sweep(#list,true)end
G.REROOM_EVERY=15
G.REROOM_DOORS={"id_bhvDoor","id_bhvDoorWarp","id_bhvStarDoor"}
function G.room_at(x,y,z)
local ff=U("find_floor")if ff==nil then return nil end
local ok,h,floor=pcall(ff,x,y,z)if not ok or floor==nil then return nil end
local room=tonumber(floor.room)or 0
if room==0 and type(h)=="number"then
local dA,_,under=pcall(ff,x,h-100,z)if dA and under~=nil then room=tonumber(under.room)or 0 end
end
return room
end
G.doorRooms=setmetatable({},{__mode="k"})
function G.rooms_back(only)
local first,b0=U("obj_get_first_with_behavior_id"),U("obj_get_next_with_same_behavior_id")if first==nil or b0==nil then return 0 end
local here,n=X(),0
for k,name in ipairs(G.REROOM_DOORS)do
local id=(only==nil or only==k)and _G[name]or nil
local o=id~=nil and first(id)or nil
local guard=0
while o~=nil and guard<64 do
guard=guard+1
local b1=G.doorRooms[o]if b1~=nil then
if b1.where==here then
o.oDoorUnkF8,o.oDoorUnkFC,o.oDoorUnk100=b1[1],b1[2],b1[3]n=n+1
end
G.doorRooms[o]=nil
end
o=b0(o)end
end
return n
end
function G.rooms_keep()
local first,b2=U("obj_get_first_with_behavior_id"),U("obj_get_next_with_same_behavior_id")if first==nil or b2==nil then return 0 end
local here,n=X(),0
for _,name in ipairs(G.REROOM_DOORS)do
local id=_G[name]
local o=id~=nil and first(id)or nil
local guard=0
while o~=nil and guard<64 do
guard=guard+1
local de=G.doorRooms[o]
local a,b,c=tonumber(o.oDoorUnkF8)or 0,tonumber(o.oDoorUnkFC)or 0,tonumber(o.oDoorUnk100)or 0
if(de==nil or de.where~=here)and(a~=0 or b~=0 or c~=0)then
G.doorRooms[o]={a,b,c,where=here}n=n+1
end
o=b2(o)end
end
return n
end
function G.reroom(force,only)if not force then
local t=G.total
if t==nil or aH(t)then return G.rooms_back(only)end
if G.move~=nil or G.baking~=nil then return 0 end
end
local first,b3=U("obj_get_first_with_behavior_id"),U("obj_get_next_with_same_behavior_id")if first==nil or b3==nil then return 0 end
local fixed=0
local here=X()for k,name in ipairs(G.REROOM_DOORS)do
local id=(only==nil or only==k)and _G[name]or nil
local o=id~=nil and first(id)or nil
local guard=0
while o~=nil and guard<64 do
guard=guard+1
local df=G.doorRooms[o]if df==nil or df.where~=here then
local a,b,c=tonumber(o.oDoorUnkF8)or 0,tonumber(o.oDoorUnkFC)or 0,tonumber(o.oDoorUnk100)or 0
if a~=0 or b~=0 or c~=0 then
G.doorRooms[o]={a,b,c,where=here}end
end
do
local t=G.total or{x=1,z=1}
local lx,_,lz=1,1,1
if OF.util.asks(OF.warp,"land_loaded")then lx,_,lz=OF.warp.land_loaded()end
local dN=J((t.x or 1)*(lx or 1))
local dO=J((t.z or 1)*(lz or 1))
local cv=200*O(0.25,P(4,(dN+dO)/2))
local yaw=(tonumber(o.oMoveAngleYaw)or 0)*ay/0x8000
local sx,dB=math.sin(yaw)*cv,math.cos(yaw)*cv
local here=G.room_at(o.oPosX,o.oPosY,o.oPosZ)
local bM=G.room_at(o.oPosX+sx,o.oPosY,o.oPosZ+dB)
local back=G.room_at(o.oPosX-sx,o.oPosY,o.oPosZ-dB)
local changed=false
if(here or 0)~=0 and o.oDoorUnkF8~=here then o.oDoorUnkF8=here;changed=true end
if(bM or 0)~=0 and o.oDoorUnkFC~=bM then o.oDoorUnkFC=bM;changed=true end
if(back or 0)~=0 and o.oDoorUnk100~=back then o.oDoorUnk100=back;changed=true end
if changed then fixed=fixed+1 end
end
o=b3(o)end
end
return fixed
end
G.SIGHTS={bhvBowserBomb=7000,bhvBowlingBall=4000,bhvPitBowlingBall=3000,bhvSnowmansBottom=8000,bhvButterfly=3000,bhvSmallBully=3000,bhvBigBully=3000,bhvBigBullyWithMinions=3000,bhvSmallChillBully=3000,bhvBigChillBully=3000,bhv1upWalking=3000,bhv1upRunningAway=3000,bhv1Up=3000,bhv1upJumpOnApproach=3000,bhvHoot=2000,bhvBobombBuddy=3000,bhvBobombBuddyOpensCannon=3000,}
local bx={bhvButterfly="OBJ_LIST_DEFAULT",bhv1upWalking="OBJ_LIST_LEVEL",bhv1upRunningAway="OBJ_LIST_LEVEL",bhv1Up="OBJ_LIST_LEVEL",bhv1upJumpOnApproach="OBJ_LIST_LEVEL",bhvHoot="OBJ_LIST_POLELIKE"}G.sightK=0
function G.sight_factor()
local dg=U("draw_distance_scalar_is_infinite")if dg==nil or dg()then return 0 end
if not OF.util.asks(OF.warp,"picture_scaled")then return 0 end
local on,dP,dQ,dR=OF.warp.picture_scaled()if not on then return 0 end
local f=O(J(dP),J(dQ),J(dR))if f<=1 then return 0 end
local b4=U("draw_distance_scalar")return b4~=nil and b4()*f or 0
end
function G.sight_one(o,d)
local k=G.sightK
if k<=0 or o==nil then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local me=m~=nil and m.marioObj or nil
if me==nil then return end
local bN=o.header.gfx.node
local dh=GRAPH_RENDER_INVISIBLE or 16
local dx,dy,dz=o.oPosX-me.oPosX,o.oPosY-me.oPosY,o.oPosZ-me.oPosZ
if math.sqrt(dx*dx+dy*dy+dz*dz)<d*k then
bN.flags=bN.flags&~dh
else
bN.flags=bN.flags|dh
end
end
if type(hook_behavior)=="function"then
for name,d in pairs(G.SIGHTS)do
local id=_G["id_"..name]
local list=_G[bx[name]or"OBJ_LIST_GENACTOR"]if id~=nil and list~=nil then
hook_behavior(id,list,false,nil,function(o)G.sight_one(o,d)end)end
end
end
function G.update()G.perf.frames=G.perf.frames+1
if(G.reroomTick or 0)<=0 then
local cw=#G.REROOM_DOORS
G.reroomTick=O(1,N(G.REROOM_EVERY/cw))G.reroomKind=(G.reroomKind or 0)%cw+1
local dS=T()pcall(G.reroom,false,G.reroomKind)ad("reroom",dS)end
G.reroomTick=G.reroomTick-1
do
local ok,k=pcall(G.sight_factor)G.sightK=(ok and type(k)=="number")and k or 0
end
local where=X()if where~=G.where then
if G.where~=nil then
local keep=G.recs
av()if keep[1]~=nil and not G.dead(keep[1].h)then G.recs=keep end
end
G.where=where
G.lavaTries,G.lavaTryAt=0,0
ak()end
if G.lavaWant~=nil then G.lava_again(aj())end
G.fresh=false
if G.move==nil and G.baking==nil and G.copies==nil
and G.lavaMove==nil and aH(G.live)then
local dC,by,dD=G.base_xyz()
local t=G.total
if t==nil or t.x~=dC or t.y~=by or t.z~=dD then G.total={x=dC,y=by,z=dD}end
end
if G.read<#G.recs then
if G.covered()then
G.prepare_for(G.COVERED_READ_MS)else
G.prepare(G.READ_PER_FRAME)end
end
local now=aj()
local want,why=G.target(now)G.why=why
if want==nil then
want=G.move~=nil and G.move.to or G.total
end
G.lava_frame(now)if G.move~=nil then
if not same(want,G.move.to)then
local frames=G.door_frames_left(now)
local bO=G.move.pending
if aM(want,frames,now)and not bO then
G.move.pending=false
end
end
local m=G.move
if m~=nil and m.pending then
local b5=true
local cW=OF.warp
if OF.util.asks(cW,"land_live_prefetch")then
local dT=T()
local ok,done=pcall(cW.land_live_prefetch,G.PREFETCH_MS)ad("seat",dT)m.pre=(m.pre or 0)+1
b5=(not ok)or done or m.pre>=G.PREFETCH_FRAMES
end
if b5 and ab(m.mark)then
aC()m.pending=false
m.start=now
else
m=nil
end
end
if m~=nil then
local dU=T()
local size={x=G.factor_at(m.from.x,m.to.x,m.start,m.frames,now),y=G.factor_at(m.from.y,m.to.y,m.start,m.frames,now),z=G.factor_at(m.from.z,m.to.z,m.start,m.frames,now),}bg(size)if now-m.start>=m.frames then
bg(m.to)b_()end
ad("move",dU)end
elseif not same(want,G.total)and(G.refusedFor==nil or not same(want,G.refusedFor))then
aM(want,G.door_frames_left(now),now)end
if G.move==nil and OF.util.asks(OF.warp,"land_live_catchup")and(OF.warp.liveOwed or 0)>0 then
local dV=T()pcall(OF.warp.land_live_catchup,G.CATCHUP_MS)ad("size",dV)end
aY()if G.move==nil and G.baking~=nil then
local dW=T()bL()ad("bake",dW)end
if G.move==nil and G.baking==nil then
if#G.trash>0 then
local dX=T()bw()ad("trash",dX)end
if G.copies~=nil then
local dY=T()G.sweep(G.SWEEP_PER_FRAME)ad("sweep",dY)end
end
if not aH(G.live)then bf()end
end
function G.perf_lines()
local p=G.perf
local n=O(1,p.frames)
local out={}
local parts={}for _,phase in ipairs({"seat","move","carry","size","pub","bake","trash","sweep","reroom"})do
if p.sum[phase]~=nil then
parts[#parts+1]=string.format("%s %.2f/%.1f",phase,p.sum[phase]/n,p.worst[phase]or 0)end
end
out[#out+1]=string.format("Scaler (%s, %.0f frames, ms avg/worst): %s",G.state(),p.frames,#parts>0 and table.concat(parts,", ")or"nothing ran")out[#out+1]=string.format("Copies %.0f, waiting to be deleted %.0f, deleted %.0f, moves %.0f, objects still to size %.0f.",G.copies~=nil and#G.copies or 0,#G.trash,G.stats.deleted or 0,G.stats.moves or 0,
OF.warp~=nil and OF.warp.liveOwed or 0)p.frames,p.last,p.worst,p.sum=0,{},{},{}return out
end
function G.set(scale,seconds)if not OF.util.is_host()then return false,"Only the host moves the world."end
if type(scale)~="number"or scale~=scale or scale<=0 then
return false,"That is not a size."end
local frames=seconds~=nil and N(seconds*30+0.5)or G.FRAMES
frames=O(0,P(frames,G.MAX_FRAMES))
local now=aj()
local d=G.door
local from=aF(now)scale=N(scale*1000+0.5)/1000
from=N(from*1000+0.5)/1000
G.door={s=scale,from=from,frames=frames,start=now,where=X(),round=OF.util.asks(OF,"packet_round")and OF.packet_round()or 0}
local data={ofp=G.PACKET,s=N(scale*1000+0.5),a=N(from*1000+0.5),f=frames,t=now,w=X()}
OF.packet_stamp(data)
OF.util.tell_all(data)return true,d
end
function G.hear(data)if not OF.util.from_host(data)then return false end
if type(data.r)~="number"then return false end
G.door={s=data.s/1000,from=data.a/1000,frames=data.f,start=data.t,where=data.w,round=data.r,heardIn=OF.util.asks(OF,"packet_round")and OF.packet_round()or 0,heardAt=aj()}return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET,{round=false,fields={s="int",a="int",f="int",t="int",w="str",r="finite"}},G.hear)end
function G.tell_late(bP)if not OF.util.is_host()then return false end
local d=G.door
if d.s==1.0 and d.frames==0 then return false end
local data={ofp=G.PACKET,s=N(d.s*1000+0.5),a=N((d.from or 1)*1000+0.5),f=d.frames,t=d.start,w=d.where or""}
OF.packet_stamp(data)return OF.util.send_to_player(bP,data)end
function G.point(x,y,z)
local cq=OF.warp
if type(cq)=="table"and type(cq.land_point)=="function"then
return cq.land_point(x,y,z)end
local l=G.total
return x*l.x,y*l.y,z*l.z
end
function G.shrink(scale,seconds)return G.set(scale,seconds or 20)end
function G.lava_box()
local box=nil
for _,r in ipairs(G.recs)do
if r.lava and aa(r)then
box=box or{x1=1e9,x2=-1e9,z1=1e9,z2=-1e9,top=-1e9,n=0}box.x1=P(box.x1,r.x1,r.x2,r.x3)box.x2=O(box.x2,r.x1,r.x2,r.x3)box.z1=P(box.z1,r.z1,r.z2,r.z3)box.z2=O(box.z2,r.z1,r.z2,r.z3)box.top=O(box.top,r.y1,r.y2,r.y3)box.n=box.n+1
end
end
return box
end
function G.lava_to(dy,frames)G.prepare(nil)if G.lavaBox==nil then G.lavaBox=G.lava_box()end
if G.lavaBox==nil then
if G.tide==nil then
local d=N(dy or 0)G.lavaWant=d~=0 and{dy=d,frames=frames}or nil
end
return false,"There is no lava in this course."end
G.lava_sheets()dy=N(dy or 0)if G.tide==nil then G.lavaWant=dy~=0 and{dy=dy,frames=frames}or nil end
if dy==G.lavaDy and G.lavaMove==nil then return true end
G.lavaMove={from=G.lavaDy,to=dy,start=aj(),frames=frames or 90}if G.move==nil and G.baking==nil then
G.blobs=nil
local ok,why=ai()if not ok then G.lavaMove=nil;return false,why end
G.lavaMove.pending=true
G.lavaMove.mark=G.stats.carried
end
return true
end
function G.lava_tide(amp,cX)if amp==nil then
G.tide=nil
if G.lavaWant~=nil and G.lavaWant.tide then G.lavaWant=nil end
return true
end
G.tide={amp=amp,period=O(60,cX or 1200),start=aj()}G.lavaWant={tide=true}return G.lava_to(0,1)end
G.TIDE_EASE_FRAMES=90
function G.tide_height(bQ,now)
local phase=(now%bQ.period)/bQ.period
local h=bQ.amp*0.5*(1-a0(2*ay*phase))
local bR=now-(bQ.start or now)if bR>=0 and bR<G.TIDE_EASE_FRAMES then h=h*bR/G.TIDE_EASE_FRAMES end
return N(h+0.5)end
G.LAVA_TRIES,G.LAVA_TRY_EVERY=8,15
function G.lava_again(now)
local want=G.lavaWant
if want==nil or G.lavaMove~=nil or G.move~=nil or G.baking~=nil then return false end
if want.tide then
if G.tide==nil or G.lavaBox~=nil then return false end
elseif(want.dy or 0)==G.lavaDy then
return false
end
local tries=G.lavaTries or 0
if tries>=G.LAVA_TRIES or now<(G.lavaTryAt or 0)then return false end
G.lavaTries,G.lavaTryAt=tries+1,now+G.LAVA_TRY_EVERY
if G.recs[1]==nil then return false end
local was=G.lavaWant
local ok
if want.tide then ok=G.lava_to(0,1)else ok=G.lava_to(want.dy,want.frames or 90)end
G.lavaWant=was
return ok==true
end
function G.lava_frame(now)
local cr=G.tide
if cr~=nil and G.lavaMove==nil and G.lavaBox~=nil then
G.lavaMove={from=G.lavaDy,to=G.lavaDy,start=now,frames=1,tide=true,pending=not ab(G.stats.carried),mark=G.stats.carried}if ap()==0 then
G.blobs=nil
ai()end
end
local lm=G.lavaMove
if lm==nil then return end
if lm.tide then
if cr==nil then
G.lavaMove=nil
G.lava_to(0,45)return
end
if lm.pending then
if not ab(lm.mark)then return end
aC()lm.pending=false
end
G.lavaDy=G.tide_height(cr,now)if OF.util.asks(OF,"scaler_lava_picture")then OF.scaler_lava_picture(G.lavaDy)end
return
end
if lm.pending then
if not ab(lm.mark)then return end
aC()lm.pending=false
lm.start=now
end
local u=lm.frames>0 and(now-lm.start)/lm.frames or 1
local dy=lm.from+(lm.to-lm.from)*G.ease(u)G.lavaDy=N(dy+0.5)if OF.util.asks(OF,"scaler_lava_picture")then OF.scaler_lava_picture(G.lavaDy)end
if u>=1 then
G.lavaDy=lm.to
G.lavaMove=nil
if OF.util.asks(OF,"scaler_lava_picture")then OF.scaler_lava_picture(G.lavaDy)end
if G.move==nil then b_()end
end
end
function G.lava_sheets()if G.sheets~=nil then return G.sheets end
local cx,list={},{}for _,r in ipairs(G.recs)do
if r.lava and aa(r)then
local top=O(r.y1,r.y2,r.y3)
local key=N(top/64)
local b=cx[key]if b==nil then
b={top=top,x1=1e9,x2=-1e9,z1=1e9,z2=-1e9,n=0}cx[key]=b
list[#list+1]=b
end
b.top=O(b.top,top)b.x1=P(b.x1,r.x1,r.x2,r.x3)b.x2=O(b.x2,r.x1,r.x2,r.x3)b.z1=P(b.z1,r.z1,r.z2,r.z3)b.z2=O(b.z2,r.z1,r.z2,r.z3)b.n=b.n+1
end
end
table.sort(list,function(a,b)if a.n~=b.n then return a.n>b.n end
return a.top<b.top
end)while#list>6 do table.remove(list)end
G.sheets=list
return list
end
G.PLANE_SIZE=16000
G.PLANE_GEO="of_lava_plane_geo"G.PLANE_VTX="of_lava_plane_Plane_mesh_layer_5_vtx_0"
function G.lava_model()if G.planeAsked then return G.planeModel end
G.planeAsked=true
if OF.util.optional("mod_file_exists",false,"actors/"..G.PLANE_GEO..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.PLANE_GEO)if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then G.planeModel=id end
end
return G.planeModel
end
function G.lava_flow()
local list=G.planeUv
if list==nil then
list={}
local v=OF.util.optional("vtx_get_from_name",nil,G.PLANE_VTX)while v~=nil do
list[#list+1]={vtx=v,tu=v.tu,tv=v.tv}v=OF.util.optional("vtx_get_next_vertex",nil,v)end
G.planeUv=list
end
G.planeTick=((G.planeTick or 0)+1)%4096
for _,one in ipairs(list)do
one.vtx.tu=one.tu+G.planeTick*3
one.vtx.tv=one.tv+G.planeTick*2
end
end
G.LAVA_MOVTEX={[0x2201]=true,[0x1901]=true,[0x1902]=true,[0x1903]=true}G.SHEET=nil
local function a8(o)o.oFlags=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
o.oDrawingDistance=100000
end
local function bS(o)
local i=N(tonumber(o.oBehParams2ndByte)or 0)+1
local list=G.sheets
local b=list~=nil and list[i]or nil
if b==nil or G.lavaDy==0 then
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local l=G.total
o.oPosX=(b.x1+b.x2)/2*l.x
o.oPosZ=(b.z1+b.z2)/2*l.z
o.oPosY=b.top*l.y+G.lavaDy+2
OF.util.optional("obj_scale_xyz",nil,o,O(0.05,(b.x2-b.x1)/G.PLANE_SIZE*l.x),1,O(0.05,(b.z2-b.z1)/G.PLANE_SIZE*l.z))
local di=o.header~=nil and o.header.gfx or nil
if di~=nil then di.skipInViewCheck=true end
end
if type(hook_behavior)=="function"then
G.SHEET=hook_behavior(nil,OBJ_LIST_LEVEL,true,a8,bS,"bhvOfScalerLavaSheet")end
G.MOVTEX=nil
local ah={}
local function aT(aX)if ah[aX]~=nil then return ah[aX]or nil end
ah[aX]=false
local name="of_lava_mt_"..string.format("%04x",aX).."_geo"if OF.util.optional("mod_file_exists",false,"actors/"..name..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,name)if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then ah[aX]=id end
end
return ah[aX]or nil
end
G.movtex_model=aT
local function bz(o)if G.lavaDy==0 then
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local t=G.total
o.oPosX,o.oPosY,o.oPosZ=0,G.lavaDy,0
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
OF.util.optional("obj_scale_xyz",nil,o,t.x,t.y,t.z)
local dj=o.header~=nil and o.header.gfx or nil
if dj~=nil then dj.skipInViewCheck=true end
end
if type(hook_behavior)=="function"then
G.MOVTEX=hook_behavior(nil,OBJ_LIST_LEVEL,true,a8,bz,"bhvOfScalerLavaMovtex")end
local function aN()if G.lavaNodes~=nil then return G.lavaNodes end
local found={}
local me=gMarioStates~=nil and gMarioStates[0]or nil
local root=me~=nil and me.area~=nil and me.area.root or nil
local top=root~=nil and root.node or nil
local cY=U("cast_graph_node")
local kind=GRAPH_NODE_TYPE_GENERATED_LIST
if top==nil or cY==nil or kind==nil then G.lavaNodes=found;return found end
local budget=600
local function walk(first)
local aG=first
while aG~=nil and budget>0 do
budget=budget-1
if aG.type==kind then
local ok,cy=pcall(cY,aG)
local cz=ok and cy~=nil and cy.parameter or nil
if cz~=nil and G.LAVA_MOVTEX[cz]then
found[#found+1]={node=aG,flags=aG.flags}end
end
if aG.children~=nil then walk(aG.children)end
aG=aG.next
if aG==first then break end
end
end
walk(top.children)G.lavaNodes=found
return found
end
G.lava_nodes=aN
local function al(on)for _,entry in ipairs(aN())do
if not G.dead(entry.node)then
if on then
entry.node.flags=entry.flags
else
local b6=GRAPH_RENDER_ACTIVE or 1
if OF.util.has_flag(entry.flags,b6)then
entry.node.flags=entry.flags-b6
end
end
end
end
end
function G.lava_picture(dy)if dy==0 then
if G.lavaShown then
al(true)G.lavaShown=false
end
return
end
local nodes=aN()
local aI={}for _,entry in ipairs(nodes)do
local ok,cA=pcall(OF.util.binding("cast_graph_node")or function()return nil end,entry.node)
local cB=ok and cA~=nil and cA.parameter or nil
local model=cB~=nil and aT(cB)or nil
if model~=nil then aI[#aI+1]=model end
end
if#aI>0 and G.MOVTEX~=nil then
if not G.lavaShown then
al(false)G.lavaShown=true
G.sheetObjs={}end
local bT=0
for _,o in ipairs(G.sheetObjs or{})do
if OF.util.alive(o)and(o.activeFlags or 0)~=0 then bT=bT+1 end
end
if bT<#aI and OF.util.asks(OF.slots,"spawn_non_sync")then
G.sheetObjs={}for i=1,#aI do
local o=G.kept(OF.slots.spawn_non_sync(G.MOVTEX,aI[i],0,dy,0,nil,true))if o~=nil then G.sheetObjs[#G.sheetObjs+1]=o end
end
end
return
end
local model=G.lava_model()if model==nil or G.SHEET==nil then return end
local sheets=G.lava_sheets()if not G.lavaShown then
al(false)G.lavaShown=true
G.sheetObjs={}end
local bU=0
for _,o in ipairs(G.sheetObjs or{})do
if OF.util.alive(o)and(o.activeFlags or 0)~=0 then bU=bU+1 end
end
if bU<#sheets and OF.util.asks(OF.slots,"spawn_non_sync")then
G.sheetObjs={}for i=1,#sheets do
local o=G.kept(OF.slots.spawn_non_sync(G.SHEET,model,0,sheets[i].top+dy,0,nil,true))if o~=nil then
o.oBehParams2ndByte=i-1
G.sheetObjs[#G.sheetObjs+1]=o
end
end
end
G.lava_flow()end
OF.scaler_lava_picture=G.lava_picture
local function cZ(h)if h==nil then return nil end
local ok,p=pcall(function()return h._pointer end)if ok and p~=nil then return p end
return h
end
G.ptr=cZ
local function a9(h)
local key=cZ(h)if key==nil then return nil end
if G.byPtr==nil or G.byPtrN~=#G.recs then
local map={}for _,r in ipairs(G.recs)do
local k=cZ(r.h)if k~=nil then map[k]=r end
end
G.byPtr,G.byPtrN=map,#G.recs
end
return G.byPtr[key]end
G.rec_of=a9
function G.true_fields(h)if not G.aside then return nil end
local r=a9(h)if r==nil or not r.ready or r.fl==nil then return nil end
return r.fl,r.lo,r.hi
end
function G.set_true_fields(h,flags,c_,c0)if not G.aside then return false end
local r=a9(h)if r==nil then return false end
r.fl,r.lo,r.hi=flags,c_,c0
return true
end
function G.hide_copy_of(h)
local r=a9(h)if r==nil or G.copies==nil then return nil end
for _,c in ipairs(G.copies)do
if c.rec==r and c.h~=nil and not G.dead(c.h)then
local was={flags=c.h.flags,lo=c.h.lowerY,hi=c.h.upperY}ax(c.h,nil)c.cut=was
return c
end
end
return nil
end
function G.bring_copy_back(c)if c==nil or c.h==nil or G.dead(c.h)or c.cut==nil then return false end
c.h.flags,c.h.lowerY,c.h.upperY=c.cut.flags,c.cut.lo,c.cut.hi
c.cut=nil
return true
end
function G.to_base(x,y,z)
local l=G.live
return x/l.x,y/l.y,z/l.z
end
function G.from_base(x,y,z)
local l=G.live
return x*l.x,y*l.y,z*l.z
end
function G.length_to_base(r)
local l=G.live
return r/((J(l.x)+J(l.y)+J(l.z))/3)end
local function c1(v)v=N(v+0.5)%0x10000
if v>=0x8000 then v=v-0x10000 end
return v
end
G.s16w=c1
function G.yaw_rule(yaw,fx,fz,axis)if fx==fz then return yaw,fx,fz end
local turn=yaw%0x10000
if turn==0 or turn==0x8000 then return yaw,fx,fz end
if turn==0x4000 or turn==0xC000 then return yaw,fz,fx end
local a=yaw*ay/0x8000
local s,c=math.sin(a),a0(a)
local dZ=math.sqrt((fx*c)^2+(fz*s)^2)
local d_=math.sqrt((fx*s)^2+(fz*c)^2)
local c2
if axis=="x"then c2=math.atan(fz*s,fx*c)else c2=math.atan(fx*s,fz*c)end
local want=c2*0x8000/ay
return yaw+c1(want-yaw),dZ,d_
end
function G.mesh_at(aJ,F)
local c3,da=J(F.x),J(F.z)if aJ.turning then
local c4=(c3==da)and c3 or math.sqrt(c3*da)return aJ.sx*c4,aJ.sy*F.y,aJ.sz*c4,aJ.face,aJ.move
end
local face,d0,d1=G.yaw_rule(aJ.face,c3,da,aJ.axis)
local move=aJ.move
if move~=nil then move=G.yaw_rule(move,c3,da,aJ.axis)end
return aJ.sx*d0,aJ.sy*F.y,aJ.sz*d1,face,move
end
function G.reach_x(yaw,F)
local _,d2=G.yaw_rule(yaw,J(F.x),J(F.z),"x")return d2
end
function G.exact_axis(cC,k,c5,r,F,from)
local w,v=cC["w"..k],cC["v"..k]if w~=nil and v~=nil and c5==w then return v*F end
if from~=0 then cC["v"..k]=c5/from else cC["v"..k]=nil end
return c5*r
end
function G.billboard_axis(dE,dF,dG,a,b,c,floor)
local c6=J(dE)*a*a+J(dF)*b*b+J(dG)*c*c
if c6<(floor or 0.0001)then return 1.0 end
local c7=dE*a*a+dF*b*b+dG*c*c
if c7<0 then return-1.0/c6 end
return 1.0/c6
end
function G.hash()
local h=7
local function az(v)h=(h*31+N(v or 0)%65536)%2147483647 end
for _,r in ipairs(G.recs)do
local s=r.h
if s~=nil and not G.dead(s)then
local a,b,c=s.vertex1,s.vertex2,s.vertex3
az(a.x);az(a.y);az(a.z);az(b.x);az(b.y);az(b.z)az(c.x);az(c.y);az(c.z)az(s.type);az(s.force);az(s.flags);az(s.room)az(s.lowerY);az(s.upperY)end
end
return h
end
function G.state()if G.move~=nil then return"moving"end
if G.baking~=nil then return"settling"end
if G.lavaMove~=nil then return"lava"end
if G.copies~=nil then return"scaled"end
return"as loaded"end
function G.moving()return G.move~=nil or G.baking~=nil or G.lavaMove~=nil
end
hook_event(HOOK_ON_ADD_SURFACE,function(cJ,bA)if bA then return end
G.on_add_surface(cJ,bA)end,{group="FREE",route="static"})hook_event(HOOK_UPDATE,function()G.update()end,{group="FREE"})if OF.net~=nil and type(OF.net.on_joiner)=="function"then
OF.net.on_joiner("level scaler",function(_,bV)G.tell_late(bV)end)end
function G.ready()return type(G.moving)=="function"end
