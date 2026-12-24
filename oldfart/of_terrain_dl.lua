OF=OF or{}
OF.terrain=OF.terrain or{}
local aj=OF.terrain
aj._=aj._ or{}
local T=aj._
T.dl=T.dl or{}
local G=T.dl
local geo=T.geo
local bS={VTX=0x01,VTX_EXT=0x11,TRI1=0x05,TRI2=0x06,QUAD=0x07,DL=0xDE,ENDDL=0xDF,CULLDL=0x03,BRANCH_Z=0x04,MTX=0xDA,POPMTX=0xD8,GEOMETRYMODE=0xD9,SETTIMG=0xFD,SETOTHERMODE_L=0xE2,SETCOMBINE=0xFC,NOOP=0x00,RDPPIPESYNC=0xE7,RDPLOADSYNC=0xE6,RDPTILESYNC=0xE8,TEXRECT=0xE4,TEXRECTFLIP=0xE5,FILLRECT=0xF6,}G.G=bS
local aR=0x00020000
local ad=0x00000080
local bu=1
G.CHUNK_TRIS=24
G.BATCH_VERTS=62
G.PAGE_CMDS=2047
G.CELL=512
G.MAX_DEPTH=16
G.STATE_MASK=0x27F
local function aK(name)return T.bound(name)end
local function ak(cw)if cw==nil then return nil end
local get=aK("gfx_get_command")if get~=nil then
local ok,c=pcall(get,cw,0)if ok and c~=nil then return c end
end
return cw
end
G.first_cmd=ak
local function al(A,c)return T.dl.own_chunk(A,c)end
local aS={1,0,0,0,1,0,0,0,1}
local function av(A,B)
local C={}for r=0,2 do
for c=0,2 do
C[r*3+c+1]=A[r*3+1]*B[c+1]+A[r*3+2]*B[3+c+1]+A[r*3+3]*B[6+c+1]end
end
return C
end
local function ah(M,x,y,z)return x*M[1]+y*M[4]+z*M[7],x*M[2]+y*M[5]+z*M[8],x*M[3]+y*M[6]+z*M[9]end
local function bw(M)
local a,b,c,d,e,f,g,h,i=M[1],M[2],M[3],M[4],M[5],M[6],M[7],M[8],M[9]
local A=e*i-f*h
local B=-(d*i-f*g)
local C=d*h-e*g
local cx=a*A+b*B+c*C
if cx>-1e-12 and cx<1e-12 then return nil end
local aT=1/cx
return{A*aT,-(b*i-c*h)*aT,(b*f-c*e)*aT,B*aT,(a*i-c*g)*aT,-(a*f-c*d)*aT,C*aT,-(a*h-b*g)*aT,(a*e-b*d)*aT}end
local function bx(M)return M[1]==1 and M[2]==0 and M[3]==0 and M[4]==0 and M[5]==1
and M[6]==0 and M[7]==0 and M[8]==0 and M[9]==1
end
local function aw(rx,ry,rz)
local dJ=T.opsx
local sx,dP=dJ.sin16(rx),dJ.cos16(rx)
local sy,dQ=dJ.sin16(ry),dJ.cos16(ry)
local sz,dR=dJ.sin16(rz),dJ.cos16(rz)
local Mz={dR,sz,0,-sz,dR,0,0,0,1}
local Mx={1,0,0,0,dP,sx,0,-sx,dP}
local My={dQ,0,-sy,0,1,0,sy,0,dQ}return av(av(Mz,Mx),My)end
G.rot_zxy=aw
function G.to_world(c7,x,y,z)if c7.ident then return x+c7.T[1],y+c7.T[2],z+c7.T[3]end
local eh,ei,ej=ah(c7.M,x,y,z)return eh+c7.T[1],ei+c7.T[2],ej+c7.T[3]end
function G.to_local(dS,x,y,z)x,y,z=x-dS.T[1],y-dS.T[2],z-dS.T[3]if dS.ident then return x,y,z end
return ah(dS.inv,x,y,z)end
function G.dir_to_world(eU,x,y,z)if eU.ident then return x,y,z end
local wx,wy,wz=ah(eU.M,x,y,z)
local l=math.sqrt(wx*wx+wy*wy+wz*wz)if l<1e-9 then return x,y,z end
return wx/l,wy/l,wz/l
end
function G.dir_to_local(eV,x,y,z)if eV.ident then return x,y,z end
local lx,ly,lz=ah(eV.inv,x,y,z)
local l=math.sqrt(lx*lx+ly*ly+lz*lz)if l<1e-9 then return x,y,z end
return lx/l,ly/l,lz/l
end
local SKIP={}
local function aF()if next(SKIP)~=nil then return end
for _,name in ipairs({"GRAPH_NODE_TYPE_OBJECT_PARENT","GRAPH_NODE_TYPE_OBJECT","GRAPH_NODE_TYPE_BACKGROUND","GRAPH_NODE_TYPE_BILLBOARD","GRAPH_NODE_TYPE_HELD_OBJ","GRAPH_NODE_TYPE_SHADOW","GRAPH_NODE_TYPE_GENERATED_LIST","GRAPH_NODE_TYPE_BONE"})do
local v=_G[name]if type(v)=="number"then SKIP[v]=true end
end
end
local function J(name)return _G["GRAPH_NODE_TYPE_"..name]end
local function bk(dn)
local out={}
local first=dn.children
if first==nil then return out end
local b1=T.ptr(first)
local bV,guard=first,0
repeat
out[#out+1]=bV
bV=bV.next
guard=guard+1
until bV==nil or T.ptr(bV)==b1 or guard>4096
return out
end
local function ax(a_,M,Tr,out,bE,B,gated)if a_==nil or bE>64 then return end
local t=a_.type
if B~=nil and t==J("GENERATED_LIST")then
if B.shapeList~=nil then B.armed=true end
return
end
if SKIP[t]and not(B~=nil and t==J("SHADOW"))then return end
local U=aK("cast_graph_node")and cast_graph_node(a_)or nil
local list,L,LT=nil,nil,nil
if B~=nil and U~=nil then
if t==J("LEVEL_OF_DETAIL")and(tonumber(U.minDistance)or 0)>0 then return end
if t==J("SWITCH_CASE")then
local pick=(tonumber(U.selectedCase)or 0)+1
for i,child in ipairs(bk(a_))do
if i==pick then ax(child,M,Tr,out,bE+1,B,gated)end
end
return
end
end
if U~=nil then
if t==J("DISPLAY_LIST")then
list=U.displayList
if B~=nil and B.armed then list,B.armed=B.shapeList,false end
elseif t==J("TRANSLATION")then
LT,list=U.translation,U.displayList
elseif t==J("TRANSLATION_ROTATION")then
LT=U.translation
local r=U.rotation
if r~=nil and(r.x~=0 or r.y~=0 or r.z~=0)then L=aw(r.x,r.y,r.z)end
list=U.displayList
elseif t==J("ROTATION")then
local r=U.rotation
if r~=nil and(r.x~=0 or r.y~=0 or r.z~=0)then L=aw(r.x,r.y,r.z)end
list=U.displayList
elseif t==J("SCALE")then
local s=U.scale
if s~=nil and s~=1 then L={s,0,0,0,s,0,0,0,s}end
list=U.displayList
elseif t==J("ANIMATED_PART")then
LT,list=U.translation,U.displayList
end
end
if LT~=nil and(LT.x~=0 or LT.y~=0 or LT.z~=0)then
local x,y,z=ah(M,LT.x,LT.y,LT.z)Tr={x+Tr[1],y+Tr[2],z+Tr[3]}end
if L~=nil then M=av(L,M)end
if list~=nil then
local c8=bw(M)if c8~=nil then
local flags=a_.flags or 0x100
local entry={id=#out+1,node=U,orig=list,origPtr=T.ptr(list),M=M,T=Tr,inv=c8,ident=bx(M),layer=(flags>>8)&0xF,gated=gated==true or nil}
local ay=nil
if G.ALIAS~=false and entry.origPtr~=nil then
for _,o in ipairs(out)do
if o.origPtr==entry.origPtr and o.layer==entry.layer and o.T[1]==Tr[1]and o.T[2]==Tr[2]and o.T[3]==Tr[3]then
local same=true
for k=1,9 do if o.M[k]~=M[k]then same=false;break end end
if same then ay=o;break end
end
end
end
if ay~=nil then
ay.aliases=ay.aliases or{}ay.aliases[#ay.aliases+1]=U
else
out[#out+1]=entry
end
end
end
local cg=gated
if B==nil and(t==J("SWITCH_CASE")or t==J("LEVEL_OF_DETAIL"))then cg=true end
for _,child in ipairs(bk(a_))do ax(child,M,Tr,out,bE+1,B,cg)end
end
function G.area_root()
local me=gMarioStates~=nil and gMarioStates[0]or nil
local area=me~=nil and me.area or nil
local root=area~=nil and area.root or nil
if root==nil then return nil end
return root.node or root
end
local az={{"glass","glass"},{"window","glass"},{"ice","ice"},{"crystal","glass"},{"wood","wood"},{"plank","wood"},{"bridge","wood"},{"log","wood"},{"crate","wood"},{"metal","metal"},{"steel","metal"},{"iron","metal"},{"grate","metal"},{"mesh","metal"},{"brick","brick"},{"tile","brick"},{"grass","grass"},{"leaf","grass"},{"hedge","grass"},{"dirt","dirt"},{"soil","dirt"},{"mud","dirt"},{"sand","sand"},{"snow","snow"},{"water","water"},{"lava","lava"},{"fire","lava"},{"stone","stone"},{"rock","stone"},{"cliff","stone"},{"wall","stone"},{"cobble","stone"},}G.MATERIALS=az
local a4={}
function G.material_of_texture(tex)if tex==nil then return"plain"end
local key=T.ptr(tex)
local c9=a4[key]if c9~=nil then return c9 end
local name=nil
if aK("get_texture_name")then
local ok,n=pcall(get_texture_name,tex)if ok then name=n end
end
local class="plain"if type(name)=="string"then
local low=string.lower(name)for _,w in ipairs(az)do
if string.find(low,w[1],1,true)then class=w[2];break end
end
end
a4[key]=class
return class
end
local a0=0
local function bW(dT,n)
local da={}
local v=dT
for i=0,n-1 do
if v==nil then break end
da[i]={x=v.x,y=v.y,z=v.z,h=v}if i<n-1 then v=vtx_get_next_vertex(v)end
end
return da
end
local function a5(dp,cy)
local c={k="chunk",node=dp,seq={},pre={},preSet={},loaded={},tris={},lit=(cy.geom&aR)~=0,tex=cy.tex,layer=dp.layer,material=cy.material or"plain"}dp.items[#dp.items+1]=c
dp.chunks[#dp.chunks+1]=c
c.id=#dp.chunks
return c
end
local function ao(A,cp)cp.items,cp.chunks={},{}
local aG={geom=aR,tex=nil,material="plain",walked=0}
local cache={}
local N=nil
local failed=nil
local function cz(cmd,op,w0,w1)if op==bS.VTX or op==bS.VTX_EXT then
local cA=gfx_get_vertex_buffer(cmd)if cA==nil then failed="vertex load without buffer";return end
local n=(w0>>12)&0xFF
local v0=((w0>>1)&0x7F)-n
if n<=0 or v0<0 or v0+n>64 then failed="vertex load out of range";return end
if N==nil or#N.tris>=G.CHUNK_TRIS then N=a5(cp,aG)end
a0=a0+1
local load={id=a0,cmd=cmd,ptr=cA,n=n,v0=v0,pos=bW(cA,n)}for i=0,n-1 do
cache[v0+i]={load=load,i=i}N.loaded[v0+i]=true
end
N.seq[#N.seq+1]={"L",load}if op==bS.VTX_EXT then N.ext=true end
return
end
if op==bS.TRI1 or op==bS.TRI2 or op==bS.QUAD then
if N==nil then N=a5(cp,aG)end
local c_=(op==bS.TRI1)and{w0}or{w0,w1}for _,w in ipairs(c_)do
local s={((w>>16)&0xFF)//2,((w>>8)&0xFF)//2,(w&0xFF)//2}
local cB={}for k=1,3 do
local e=cache[s[k]]if e==nil then failed="triangle before its vertices";return end
if not N.loaded[s[k]]and not N.preSet[e.load]then
N.preSet[e.load]=true
N.pre[#N.pre+1]=e.load
end
cB[k]=e
end
N.tris[#N.tris+1]=cB
end
N.seq[#N.seq+1]={"T",cmd}return
end
if op==bS.MTX or op==bS.POPMTX or op==bS.BRANCH_Z or op==bS.CULLDL
or op==bS.TEXRECT or op==bS.TEXRECTFLIP then
failed=string.format("command 0x%02X",op)return
end
N=nil
if op==bS.GEOMETRYMODE then
local clear=(~w0)&0xFFFFFF
aG.geom=((aG.geom&~clear)|(w1&0xFFFFFFFF))&0xFFFFFFFF
elseif op==bS.SETTIMG then
aG.tex=aK("gfx_get_texture")and gfx_get_texture(cmd)or nil
aG.material=G.material_of_texture(aG.tex)end
cp.items[#cp.items+1]={k="raw",cmd=cmd,op=op}end
local function walk(dU,ch)if ch>G.MAX_DEPTH then failed="nested too deep";return end
local cmd=ak(dU)while cmd~=nil and failed==nil do
aG.walked=aG.walked+1
if aG.walked>60000 then failed="list too long";return end
local dq,ek=cmd.w0,cmd.w1
local op=(dq>>24)&0xFF
local bA=true
if op==bS.DL then
local target=gfx_get_display_list(cmd)if target~=nil then
if((dq>>16)&1)==bu then
cmd=ak(target)bA=false
else
N=nil
walk(target,ch+1)end
end
elseif op==bS.ENDDL then
return
else
cz(cmd,op,dq,ek)end
if bA and failed==nil then cmd=gfx_get_next_command(cmd)end
end
end
local ok,dV=pcall(walk,cp.orig,0)if not ok then failed=tostring(dV)end
cp.walked=aG.walked
if failed~=nil then
cp.locked=failed
cp.items,cp.chunks={},{}return false,failed
end
for _,c in ipairs(cp.chunks)do
table.sort(c.pre,function(a,b)return a.id<b.id end)c.preSet=nil
local x0,y0,z0,x1,y1,z1=math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
for _,cC in ipairs(c.tris)do
for k=1,3 do
local p=cC[k].load.pos[cC[k].i]if p~=nil then
local x,y,z=G.to_world(cp,p.x,p.y,p.z)if x<x0 then x0=x end;if x>x1 then x1=x end
if y<y0 then y0=y end;if y>y1 then y1=y end
if z<z0 then z0=z end;if z>z1 then z1=z end
end
end
end
c.box={x0,y0,z0,x1,y1,z1}c.box0=c.box
G.index_put(A,c)A.renderTris=(A.renderTris or 0)+#c.tris
end
return true
end
local function aa(v)return math.floor(v/G.CELL)end
function G.index_put(A,c)
local b=c.box
if b==nil or b[1]>b[4]then return end
A.rgrid=A.rgrid or{}for el=aa(b[1]),aa(b[4])do
for eo=aa(b[3]),aa(b[6])do
local key=el*4096+eo
local list=A.rgrid[key]if list==nil then list={};A.rgrid[key]=list end
if not(c.cells and c.cells[key])then
list[#list+1]=c
c.cells=c.cells or{}c.cells[key]=true
end
end
end
end
function G.start_decode(A)if A.decode~=nil then return end
aF()
local root=G.area_root()A.decode={nodes={},at=1,done=false}A.nodes=A.decode.nodes
if root==nil then A.decode.done=true;return end
ax(root,aS,{0,0,0},A.decode.nodes,0)A.decode.started=T.frame
end
function G.decode_step(A,budget)
local D=A.decode
if D==nil then G.start_decode(A);D=A.decode end
if D.done then return true end
local bF=0
while D.at<=#D.nodes do
local eW=D.nodes[D.at]D.at=D.at+1
ao(A,eW)bF=bF+(eW.walked or 0)if budget~=nil and bF>=budget then break end
end
if D.at>#D.nodes then
D.done=true
D.frames=T.frame-(D.started or T.frame)T.emit("area",A.key)end
return D.done
end
function G.decoded(A)return A.decode~=nil and A.decode.done==true
end
function G.finish(A)G.start_decode(A)return G.decode_step(A,nil)end
T.add_ticker("dl.decode",function(A)if A==nil or A.decode==nil then return end
if A.decode.done then
if A.colGrid==nil and T.col~=nil then T.col.index(A)end
return
end
G.decode_step(A,aj.DECODE_CMDS_PER_FRAME)end)T.add_ticker("dl.leftover",function(A)G.leftoverSeen=(G.leftoverSeen or 0)+1
if A==nil then return end
if T.job~=nil then
if A.dirtyNodes~=nil and#A.dirtyNodes>0 then G.leftoverJobWait=(G.leftoverJobWait or 0)+1 end
return
end
for _,cY in ipairs(A.nodes or{})do
if cY.emitting then
if cY.asideOld~=nil and G.aside_undo~=nil then pcall(G.aside_undo,cY,cY.asideOld)end
cY.emitting,cY.freshWrite,cY.touchedDuring=nil,nil,nil
cY.full=true
cY.dirty=true
A.dirtyNodes=A.dirtyNodes or{}A.dirtyNodes[#A.dirtyNodes+1]=cY
G.staleLayouts=(G.staleLayouts or 0)+1
end
end
if A.dirtyNodes==nil or#A.dirtyNodes==0 then return end
T.jobEv,T.jobArea,T.jobQuiet={op="commit"},A,true
T.job=coroutine.create(function()G.commit(A)end)G.leftoverCommits=(G.leftoverCommits or 0)+1
end)
local function aH(e1,db)
local p=db.load.pos[db.i]return G.to_world(e1,p.x,p.y,p.z)end
function G.chunk_world_tris(c)
local out={}
local ep=c.node
if c.verts~=nil then
if c.wownFor==c.mtris and c.wownVerts==c.verts and c.wown~=nil then return c.wown end
for i,t in ipairs(c.mtris)do
local a,b,eq=c.verts[t[1]],c.verts[t[2]],c.verts[t[3]]out[#out+1]={a=a,b=b,c=eq,i=i}end
c.wown,c.wownFor,c.wownVerts=out,c.mtris,c.verts
return out
end
if c.wtris~=nil then return c.wtris end
for i,b2 in ipairs(c.tris)do
local er,es,et=aH(ep,b2[1])
local eu,by,ev=aH(ep,b2[2])
local ew,ex,ey=aH(ep,b2[3])out[#out+1]={a={x=er,y=es,z=et},b={x=eu,y=by,z=ev},c={x=ew,y=ex,z=ey},i=i}end
c.wtris=out
return out
end
function G.chunk_touches(c,p,r)
local b=c.box
if b~=nil and(b[1]>p.x+r or b[4]<p.x-r or b[2]>p.y+r or b[5]<p.y-r
or b[3]>p.z+r or b[6]<p.z-r)then return false end
local px,py,pz=p.x,p.y,p.z
local aU=geo.tri_sphere
if c.verts~=nil then
local bG=c.verts
for i,t in ipairs(c.mtris)do
if i%64==0 then T.breath(0,"dl.touches")end
local a,b3,b4=bG[t[1]],bG[t[2]],bG[t[3]]if not((a.x>px+r and b3.x>px+r and b4.x>px+r)or(a.x<px-r and b3.x<px-r and b4.x<px-r)or(a.y>py+r and b3.y>py+r and b4.y>py+r)or(a.y<py-r and b3.y<py-r and b4.y<py-r)or(a.z>pz+r and b3.z>pz+r and b4.z>pz+r)or(a.z<pz-r and b3.z<pz-r and b4.z<pz-r))and aU(a,b3,b4,p,r)then
return true
end
end
return false
end
local wt=c.wtris
if wt==nil then wt=G.chunk_world_tris(c);c.wtris=wt end
for i=1,#wt do
if i%64==0 then T.breath(0,"dl.touches")end
local t=wt[i]
local a,b5,b6=t.a,t.b,t.c
if not((a.x>px+r and b5.x>px+r and b6.x>px+r)or(a.x<px-r and b5.x<px-r and b6.x<px-r)or(a.y>py+r and b5.y>py+r and b6.y>py+r)or(a.y<py-r and b5.y<py-r and b6.y<py-r)or(a.z>pz+r and b5.z>pz+r and b6.z>pz+r)or(a.z<pz-r and b5.z<pz-r and b6.z<pz-r))and aU(a,b5,b6,p,r)then
return true
end
end
return false
end
local function a6(c)
local root=c.root or c
local eX=c.node
return((eX~=nil and eX.id or 0)*65536+(root.id or 0))*65536+(c.kord or 0)end
local function bl(a,b)return a6(a)<a6(b)end
function G.chunks_in_box(A,dW,ez,z0,dX,eA,dY)
local out,cD={},{}if A.rgrid==nil then return out end
for eB=aa(dW),aa(dX)do
for eC=aa(z0),aa(dY)do
local list=A.rgrid[eB*4096+eC]if list~=nil then
for _,c in ipairs(list)do
local b=c.box
if not cD[c]and b[4]>=dW and b[1]<=dX and b[5]>=ez and b[2]<=eA
and b[6]>=z0 and b[3]<=dY then
cD[c]=true
out[#out+1]=c
end
end
end
end
end
if#out>1 then table.sort(out,bl)end
return out
end
local function aC(c,t)
local n=geo.normal(t.a,t.b,t.c)or{x=0,y=1,z=0}return{a=t.a,b=t.b,c=t.c,nx=n.x,ny=n.y,nz=n.z,node=c.node.id,chunk=c.id,i=t.i,material=c.material,layer=c.layer,lit=c.lit,ref=c}end
function G.tris_in_sphere(x,y,z,r,dc)
local A=T.area()
local p={x=x,y=y,z=z}
local out={partial=not G.decoded(A)}for _,c in ipairs(G.chunks_in_box(A,x-r,y-r,z-r,x+r,y+r,z+r))do
local list=G.chunk_world_tris(c)for i=1,#list do
local t=list[i]
local a,b,b7=t.a,t.b,t.c
if not((a.x>x+r and b.x>x+r and b7.x>x+r)or(a.x<x-r and b.x<x-r and b7.x<x-r)or(a.y>y+r and b.y>y+r and b7.y>y+r)or(a.y<y-r and b.y<y-r and b7.y<y-r)or(a.z>z+r and b.z>z+r and b7.z>z+r)or(a.z<z-r and b.z<z-r and b7.z<z-r))and geo.tri_sphere(a,b,b7,p,r)then
out[#out+1]=aC(c,t)if dc~=nil and#out>=dc then return out end
end
end
end
return out
end
function G.tris_in_box(dZ,d_,z0,d0,d1,d2,dd)
local A=T.area()
local out={partial=not G.decoded(A)}for _,c in ipairs(G.chunks_in_box(A,dZ,d_,z0,d0,d1,d2))do
for _,t in ipairs(G.chunk_world_tris(c))do
local a,b,cq=t.a,t.b,t.c
if math.max(a.x,b.x,cq.x)>=dZ and math.min(a.x,b.x,cq.x)<=d0
and math.max(a.y,b.y,cq.y)>=d_ and math.min(a.y,b.y,cq.y)<=d1
and math.max(a.z,b.z,cq.z)>=z0 and math.min(a.z,b.z,cq.z)<=d2 then
out[#out+1]=aC(c,t)if dd~=nil and#out>=dd then return out end
end
end
end
return out
end
function G.ray(x,y,z,dx,dy,dz)
local A=T.area()
local o,d={x=x,y=y,z=z},{x=dx,y=dy,z=dz}
local best,aL,ci=nil,1.0,nil
for _,c in ipairs(G.chunks_in_box(A,math.min(x,x+dx),math.min(y,y+dy),math.min(z,z+dz),math.max(x,x+dx),math.max(y,y+dy),math.max(z,z+dz)))do
for _,t in ipairs(G.chunk_world_tris(c))do
local tt=geo.ray_tri(o,d,t.a,t.b,t.c)if tt~=nil and tt<=aL then best,aL,ci=t,tt,c end
end
end
if best~=nil then
local bX=aC(ci,best)return{x=x+dx*aL,y=y+dy*aL,z=z+dz*aL,nx=bX.nx,ny=bX.ny,nz=bX.nz,t=aL,tri=bX,material=bX.material}end
if aK("collision_find_surface_on_ray")then
local ok,bH=pcall(collision_find_surface_on_ray,x,y,z,dx,dy,dz)if ok and bH~=nil and bH.surface~=nil then
local s,hp=bH.surface,bH.hitPos
local n=s.normal
return{x=hp.x,y=hp.y,z=hp.z,nx=n.x,ny=n.y,nz=n.z,surface=s,material=G.material_of_surface(s)}end
end
return nil
end
local O={}
local function ap()if next(O)~=nil then return O end
local map={SURFACE_BURNING="lava",SURFACE_ICE="ice",SURFACE_SNOW="snow",SURFACE_SAND="sand",SURFACE_GRASS="grass",SURFACE_DEEP_QUICKSAND="sand",SURFACE_SHALLOW_QUICKSAND="sand",SURFACE_QUICKSAND="sand",SURFACE_HARD="stone",SURFACE_HARD_NOT_SLIPPERY="stone",SURFACE_HARD_SLIPPERY="stone",SURFACE_NOISE_DEFAULT="metal"}for name,class in pairs(map)do
local v=_G[name]if type(v)=="number"then O[v]=class end
end
O[-1]="plain"return O
end
function G.material_of_surface(s)if s==nil then return"plain"end
return ap()[s.type]or"plain"end
function G.material_of(cE)if type(cE)=="table"and cE.material~=nil then return cE.material end
return"plain"end
function G.material_at(x,y,z,r)r=r or 40
local cF=G.tris_in_sphere(x,y,z,r,1)if cF[1]~=nil then return cF[1].material end
if aK("collision_find_floor")then
local ok,s=pcall(collision_find_floor,x,y+60,z)if ok and s~=nil then return G.material_of_surface(s)end
end
return"plain"end
function G.read_vertex(eY,h,de)T.ecalls=T.ecalls+1
local x,y,z=G.to_world(eY,h.x,h.y,h.z)
local v={x=x,y=y,z=z,tu=h.tu,tv=h.tv,a=h.a,lit=de}if de then
local eD,eE,eF=G.dir_to_world(eY,h.nx/127,h.ny/127,h.nz/127)v.nx,v.ny,v.nz=eD,eE,eF
v.r,v.g,v.b=255,255,255
else
v.r,v.g,v.b=h.r,h.g,h.b
end
return v
end
function G.own_chunk(A,c)if c.verts~=nil then return c end
local eZ=c.node
local bh,map={},{}
local bI={}for n,dr in ipairs(c.tris)do
if n%32==0 then T.breath(n%128==0 and 10 or 0,"dl.own")end
local t={}for k=1,3 do
local cj=dr[k]
local key=cj.load.id*64+cj.i
local ck=map[key]if ck==nil then
local p=cj.load.pos[cj.i]bh[#bh+1]=G.read_vertex(eZ,p.h,c.lit)ck=#bh
map[key]=ck
end
t[k]=ck
end
bI[#bI+1]=t
end
if c.verts~=nil then return c end
c.mtris=bI
c.verts=bh
G.touch(A,eZ,c)return c
end
function G.touch(A,cG,c,d3)if cG.locked then return false end
if T.snapTouch~=nil and type(c)=="table"then T.snapTouch(c)end
if cG.emitting then cG.touchedDuring=true end
if c=="tail"then
cG.tailDirty=true
elseif c~=nil then
if d3=="kids"then c.kidsDirty=true else c.dirty=true;c.gen=(c.gen or 0)+1 end
if not c.pending then
c.pending=true
local list=cG.dirtyChunks
if list==nil then list={};cG.dirtyChunks=list end
list[#list+1]=c
end
if c.root~=nil and c.oreg==nil then G.touch(A,cG,c.root,"kids")end
else
cG.full=true
end
if not cG.dirty then
cG.dirty=true
A.dirtyNodes=A.dirtyNodes or{}A.dirtyNodes[#A.dirtyNodes+1]=cG
end
return true
end
function G.rebox(A,c)
local dt,du,z0,dv,dw,dA=math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
for _,v in ipairs(c.verts or{})do
if v.x<dt then dt=v.x end;if v.x>dv then dv=v.x end
if v.y<du then du=v.y end;if v.y>dw then dw=v.y end
if v.z<z0 then z0=v.z end;if v.z>dA then dA=v.z end
end
c.box={dt,du,z0,dv,dw,dA}G.index_put(A,c)
local aM,at={c},1
while at<=#aM and at<=64 do
local one=aM[at]at=at+1
local cH=G.split_if_large(A,one)if cH~=nil then
aM[#aM+1]=one;aM[#aM+1]=cH
T.breath(4+#(one.mtris or{})+#(cH.mtris or{}),"dl.split")end
end
end
G.SPLIT_AT=56
function G.split_if_large(A,c)
local bi,aV=c.mtris,c.verts
if aV==nil or bi==nil or#bi<=G.SPLIT_AT or c.node==nil or c.node.locked then return nil end
local b=c.box
local axis="x"
local wide=b[4]-b[1]if b[5]-b[2]>wide then axis,wide="y",b[5]-b[2]end
if b[6]-b[3]>wide then axis,wide="z",b[6]-b[3]end
local bJ={}for i,t in ipairs(bi)do bJ[i]=aV[t[1]][axis]+aV[t[2]][axis]+aV[t[3]][axis]end
local sorted={}for i=1,#bJ do sorted[i]=bJ[i]end
table.sort(sorted)
local cut=sorted[#sorted//2+1]
local keep,move={},{}for i,t in ipairs(bi)do
if bJ[i]<cut then keep[#keep+1]=t else move[#move+1]=t end
end
if#keep==0 or#move==0 then return nil end
local function pack(list)
local nv,map,mt={},{},{}for _,t in ipairs(list)do
local d4={}for k=1,3 do
local v=aV[t[k]]
local at=map[v]if at==nil then nv[#nv+1]=v;at=#nv;map[v]=at end
d4[k]=at
end
mt[#mt+1]=d4
end
return nv,mt
end
local dK=c.node
local root=c.root or c
local aP={k="chunk",node=dK,root=root,seq={},pre={},loaded={},tris={},lit=c.lit,tex=c.tex,layer=c.layer,material=c.material,ext=c.ext,paint=c.paint}aP.verts,aP.mtris=pack(move)c.verts,c.mtris=pack(keep)dK.chunks[#dK.chunks+1]=aP
aP.id=#dK.chunks
root.kids=root.kids or{}root.kids[#root.kids+1]=aP
aP.kord=#root.kids
for _,one in ipairs({c,aP})do
local dB,dC,z0,dD,dE,dF=math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
for _,v in ipairs(one.verts)do
if v.x<dB then dB=v.x end;if v.x>dD then dD=v.x end
if v.y<dC then dC=v.y end;if v.y>dE then dE=v.y end
if v.z<z0 then z0=v.z end;if v.z>dF then dF=v.z end
end
one.box={dB,dC,z0,dD,dE,dF}G.index_put(A,one)end
G.touch(A,dK,c)G.touch(A,dK,aP)A.splits=(A.splits or 0)+1
T.emit("split",c,aP)return aP
end
local a1={[0]=1,[1]=1,[2]=1,[3]=1,[4]=1,[5]=6,[6]=5,[7]=6}
function G.host_for(A,aW,anywhere)
local cache=anywhere and"hostsAny"or"hosts"A[cache]=A[cache]or{}if A[cache][aW]~=nil then return A[cache][aW]end
local want={aW,a1[aW]or 1,1}for pass=1,3 do
for _,l in ipairs(want)do
for _,cZ in ipairs(A.nodes or{})do
if cZ.layer==l and cZ.ident and not cZ.locked and cZ.items~=nil
and(pass==3 or not cZ.gated)and((anywhere and pass>=2)or(cZ.T[1]==0 and cZ.T[2]==0 and cZ.T[3]==0))then
A[cache][aW]=cZ
return cZ
end
end
end
end
return nil
end
function G.extra_set(A,key,c0,d5,anywhere)
local cI=G.host_for(A,c0,anywhere)if cI==nil then return false end
cI.extras=cI.extras or{}cI.extraOrder=cI.extraOrder or{}if cI.extras[key]==nil then cI.extraOrder[#cI.extraOrder+1]=key end
cI.extras[key]=d5
G.touch(A,cI,"tail")return cI
end
function G.extra_drop(A,key)for _,dL in ipairs(A.nodes or{})do
if dL.extras~=nil and dL.extras[key]~=nil then
dL.extras[key]=nil
for i,k in ipairs(dL.extraOrder)do
if k==key then table.remove(dL.extraOrder,i);break end
end
G.touch(A,dL,"tail")end
end
end
local function X(page)
local mods=OF.modifiers
if mods==nil or type(mods.fog_forget_range)~="function"then return end
local lo=T.ptr(page.ptr)if type(lo)~="number"then return end
pcall(mods.fog_forget_range,lo,lo+(page.len+1)*16)end
local function aQ(page)
local mods=OF.modifiers
if mods==nil or type(mods.fog_repaint_list)~="function"then return end
pcall(mods.fog_repaint_list,page.ptr)end
G.USABLE=G.PAGE_CMDS-1
G.VEXT_MIN,G.VEXT_MAX=124,992
local function aD(page,i)
local h=page.cmdH
if h==nil then
h={[0]=ak(page.ptr)}page.cmdH,page.cmdTop=h,0
end
local c=h[i]if c~=nil then return c end
local k=page.cmdTop
c=h[k]while k<i do
c=gfx_get_next_command(c)if c==nil then return nil end
k=k+1
h[k]=c
end
T.ecalls=T.ecalls+(k-page.cmdTop)page.cmdTop=k
return c
end
local function R(dM,at,c1,fixed)dM.pages=dM.pages or{}
local aA=G.USABLE
local W={N=dM,L=at or 0,limit=c1,ok=true}
local function bB(pi)
local page=dM.pages[pi]if page~=nil then return page end
if fixed then W.ok=false;return nil end
page=T.page_new("dl")if page==nil then W.ok=false;return nil end
X(page)dM.pages[pi]=page
W.opened=true
if pi>1 then
local cJ=aD(dM.pages[pi-1],aA)if cJ==nil then W.ok=false;return nil end
gfx_set_command(cJ,"gsSPBranchList(%g)",page.ptr)end
return page
end
function W.slot()if not W.ok then return nil end
if W.limit~=nil and W.L>=W.limit then W.ok,W.over=false,true;return nil end
local page=bB(W.L//aA+1)if page==nil then return nil end
local s=aD(page,W.L%aA)if s==nil then W.ok=false;return nil end
W.L=W.L+1
return s
end
function W.flush()
local r=W.run
if r==nil then return end
W.run=nil
local src,n=r.first,r.n
while n>0 and W.ok do
local df=W.L%aA
local k=math.min(aA-df,n)if W.limit~=nil and W.L+k>W.limit then W.ok,W.over=false,true;return end
local page=bB(W.L//aA+1)if page==nil then return end
local dg=aD(page,df)if dg==nil then W.ok=false;return end
gfx_copy(dg,src,k)T.ecalls=T.ecalls+1
W.L=W.L+k
n=n-k
if n>0 then for _=1,k do src=gfx_get_next_command(src)end;T.ecalls=T.ecalls+k end
end
end
function W.raw(cmd)
local p=T.ptr(cmd)
local r=W.run
if r~=nil and type(p)=="number"and p==r.last+16 then
r.last,r.n=p,r.n+1
return
end
W.flush()if type(p)=="number"then
W.run={first=cmd,last=p,n=1}else
local s=W.slot()if s==nil then return end
gfx_copy(s,cmd,1)T.ecalls=T.ecalls+1
end
end
function W.cmd(fmt,...)W.flush()
local s=W.slot()if s==nil then return end
gfx_set_command(s,fmt,...)T.ecalls=T.ecalls+1
end
function W.pad(to)W.flush()while W.ok and W.L<to do
local s=W.slot()if s==nil then return end
gfx_set_command(s,"gsDPNoOp()")T.ecalls=T.ecalls+1
end
end
return W
end
G.dl_writer=R
local function aX(page,i)
local h=page.h
if h==nil then h={[0]=page.ptr};page.h,page.hTop=h,0 end
local c=h[i]if c~=nil then return c end
local k=page.hTop or 0
c=h[k]while k<i do
c=vtx_get_next_vertex(c)if c==nil then return nil end
k=k+1
h[k]=c
end
T.ecalls=T.ecalls+(k-(page.hTop or 0))page.hTop=k
return c
end
local function b8(dN,n)dN.vpages=dN.vpages or{}
local dh=T.terrain_vtx_len()-1
if n>dh then return nil end
local top=dN.vtop
if top==nil or top.at+n>dh then
local page=T.page_new("vtx")if page==nil then return nil end
dN.vpages[#dN.vpages+1]=page
top={page=page,at=0}dN.vtop=top
end
local e={page=top.page,first=top.at,n=n}top.at=top.at+n
return e
end
local function ae(e2,c)c.vext=c.vext or{}
local V={ok=true,ei=1,at=0}
function V.reserve(n)while V.ok do
local e=c.vext[V.ei]if e==nil then
local want=T.clamp(#(c.mtris or{})*2,G.VEXT_MIN,G.VEXT_MAX)e=b8(e2,math.max(n,want))if e==nil then V.ok=false;return nil end
c.vext[V.ei]=e
V.at=0
end
if V.at+n<=e.n then
local first=e.first+V.at
V.at=V.at+n
return e.page,first
end
V.ei,V.at=V.ei+1,0
end
return nil
end
return V
end
G.vtx_writer=ae
function T.terrain_vtx_len()return aj.budget.VTX_LEN end
function G.pack_normal(nx,dG,nz)
local s=math.abs(nx)+math.abs(dG)+math.abs(nz)if s<1e-9 then return 0x007F end
local eG,eH=math.abs(nx)/s*127,math.abs(dG)/s*127
local ix,iy=math.floor(eG+0.5),math.floor(eH+0.5)if ix+iy>127 then iy=127-ix end
local xo,yo
if nz>=0 then
xo,yo=ix,iy
else
xo,yo=127-ix,127-iy
if xo+yo<128 then yo=128-xo end
end
if nx<0 then xo=xo|0x80 end
if dG<0 then yo=yo|0x80 end
return((xo&0xFF)<<8)|(yo&0xFF)end
function G.write_vertex(e_,h,v,cK)T.ecalls=T.ecalls+1
local eI,eJ,eK=G.to_local(e_,v.x+(v.dx or 0),v.y+(v.dy or 0),v.z+(v.dz or 0))h.x,h.y,h.z=eI,eJ,eK
h.tu,h.tv=v.tu or 0,v.tv or 0
if v.lit then
local d6,d7,d8=G.dir_to_local(e_,v.nx or 0,v.ny or 1,v.nz or 0)if cK then
h.flag=G.pack_normal(d6,d7,d8)h.r,h.g,h.b=v.r or 255,v.g or 255,v.b or 255
else
h.nx=T.clamp(math.floor(d6*127+0.5),-127,127)h.ny=T.clamp(math.floor(d7*127+0.5),-127,127)h.nz=T.clamp(math.floor(d8*127+0.5),-127,127)h.flag=0
end
else
h.r,h.g,h.b=v.r or 255,v.g or 255,v.b or 255
h.flag=0
end
h.a=v.a or 255
end
local function ai(W,V,c)
local e3=c.node
local bn=c.lit and c.paint==true
local kept={}
local put=W.cmd
local cmd=function(...)kept[#kept+1]=table.pack(...)put(...)end
c.kept=nil
local d9=c.gen
if bn then cmd("gsSPGeometryMode(%i, %i)",0,ad)end
local bK=c.verts
for i=1,#bK do bK[i].slots=nil end
local bL=c.mtris
local total=#bL
local i=1
local dH=c.ext and"gsSPVertexNonGlobal(%v, %i, %i)"or"gsSPVertex(%v, %i, %i)"while i<=total do
local P,order,count={},{},0
local j=i
while j<=total do
local t=bL[j]
local t1,t2,t3=t[1],t[2],t[3]
local need=0
if P[t1]==nil then need=need+1 end
if P[t2]==nil and t2~=t1 then need=need+1 end
if P[t3]==nil and t3~=t1 and t3~=t2 then need=need+1 end
if count+need>G.BATCH_VERTS then break end
if P[t1]==nil then P[t1]=count;count=count+1;order[count]=t1 end
if P[t2]==nil then P[t2]=count;count=count+1;order[count]=t2 end
if P[t3]==nil then P[t3]=count;count=count+1;order[count]=t3 end
j=j+1
end
if count==0 then break end
local page,first=V.reserve(count)if page==nil then return false end
for cL=1,count do
local h=aX(page,first+cL-1)if h==nil then return false end
local v=bK[order[cL]]G.write_vertex(e3,h,v,bn)
local s=v.slots
if s==nil then v.slots={h}else s[#s+1]=h end
end
cmd(dH,aX(page,first),count,0)
local k=i
while k<j do
local a=bL[k]if k+1<j then
local b=bL[k+1]cmd("gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",P[a[1]],P[a[2]],P[a[3]],0,P[b[1]],P[b[2]],P[b[3]],0)k=k+2
else
cmd("gsSP1Triangle(%i, %i, %i, %i)",P[a[1]],P[a[2]],P[a[3]],0)k=k+1
end
end
if not W.ok then return false end
i=j
if W.fresh then T.breath(0,"dl.batch")end
end
if bn then cmd("gsSPGeometryMode(%i, %i)",ad,0)end
c.emitted=true
if W.ok then c.kept=kept;c.genOut=d9 end
return W.ok
end
local function bg(W,c)for _,load in ipairs(c.pre)do W.raw(load.cmd)end
for i,e in ipairs(c.seq)do
if e[1]=="L"then W.raw(e[2].cmd)else W.raw(e[2])end
if W.fresh and i%64==0 then W.flush();T.breath(0,"dl.copy")end
end
W.flush()return W.ok
end
local function am(root)
local parts={root}for _,ea in ipairs(root.kids or{})do parts[#parts+1]=ea end
return parts
end
local function bM(e0,root)
local c2=root.own
local W=R(c2,0,nil,false)W.fresh=c2.aside==true or(e0.freshWrite==true and not c2.laid)for _,part in ipairs(am(root))do
local at=W.L
if part.verts~=nil and not part.removed then
if part.dirty==false and part.kept~=nil then
for _,one in ipairs(part.kept)do W.cmd(table.unpack(one,1,one.n))end
elseif not ai(W,ae(e0,part),part)then
return false
end
end
if not W.ok then return false end
local used=W.L-at
local di=used+math.max(8,used//2)W.pad(at+di)part.oreg={at=at,used=used,cap=di}part.dirty,part.pending=false,false
end
c2.tail=W.L
W.cmd("gsSPEndDisplayList()")if not W.ok then return false end
local dI=(W.L-1)//G.USABLE+1
for k=#c2.pages,dI+1,-1 do
T.page_free(c2.pages[k])c2.pages[k]=nil
end
c2.laid,c2.waste=true,0
root.kidsDirty,root.ownStale=false,false
return true
end
local function aq(e4,root,part)
local ee=root.own
if ee.tail==nil then return false end
local W=R(ee,ee.tail,nil,false)
local at=W.L
if part.verts~=nil and not part.removed then
if not ai(W,ae(e4,part),part)then return false end
end
if not W.ok then return false end
local used=W.L-at
local dj=used+math.max(8,used//2)W.pad(at+dj)ee.tail=W.L
W.cmd("gsSPEndDisplayList()")if not W.ok then return false end
part.oreg={at=at,used=used,cap=dj}part.dirty,part.pending=false,false
return true
end
local function a7(e5,root,part)
local eM=root.own
local bC=part.oreg
local W=R(eM,bC.at,bC.at+bC.cap,true)W.pad(bC.at+bC.cap)if not W.ok then return false end
eM.waste=(eM.waste or 0)+bC.cap
part.oreg=nil
return aq(e5,root,part)end
local function a8(root)
local eN=root.own
return not eN.laid or root.ownStale or(eN.waste or 0)>math.max(256,(eN.tail or 0)//2)end
local function bo(e6,root,part)
local a9=part.oreg
if a9==nil then return false end
local W=R(root.own,a9.at,a9.at+a9.cap,true)if part.verts~=nil and not part.removed then
if not ai(W,ae(e6,part),part)then return false end
end
local used=W.L-a9.at
W.pad(a9.at+math.max(used,a9.used))if not W.ok then return false end
a9.used=used
part.dirty,part.pending=false,false
return true
end
local function ab(list)for _,page in ipairs(list or{})do X(page);T.page_free(page)end
end
local function ag(c)if c.own==nil then return end
for _,page in ipairs(c.own.pages)do T.page_free(page)end
c.own=nil
end
local function aE(W,dl,c)if c.kids~=nil and c.own==nil then c.own={pages={}}end
if c.own~=nil then
local bj=a8(c)if not bj then
for _,part in ipairs(am(c))do
local ok=true
if part.oreg==nil then
ok=aq(dl,c,part)elseif part.dirty~=false then
ok=bo(dl,c,part)or a7(dl,c,part)end
if not ok then bj=true;break end
end
end
local aI=nil
if bj and not dl.freshWrite and G.ASIDE~=false then
aI=c.own
c.own={pages={},aside=true}for _,part in ipairs(am(c))do
part.oreg=nil
if part.verts~=nil and(part.dirty~=false or part.kept==nil)then
for _,e in ipairs(part.vext or{})do dl.vwaste=(dl.vwaste or 0)+e.n end
part.vext,part.kept,part.dirty=nil,nil,true
end
end
end
if bj and not bM(dl,c)then
if aI~=nil then
ab(c.own.pages)c.own=aI
for _,part in ipairs(am(c))do
if part.verts~=nil then part.kept,part.dirty=nil,true end
end
c.ownStale=true
end
return false
end
c.kidsDirty=false
c.own.aside=nil
W.cmd("gsSPDisplayList(%g)",c.own.pages[1].ptr)if aI~=nil then
ab(aI.pages)end
return W.ok
end
if c.verts~=nil then
if c.removed then return true end
if c.dirty==false and c.kept~=nil then
for _,one in ipairs(c.kept)do W.cmd(table.unpack(one,1,one.n))end
return W.ok
end
return ai(W,ae(dl,c),c)end
if c.removed then return true end
return bg(W,c)end
local function a2(cM)return(cM+1)//2+(cM*3)//G.BATCH_VERTS+4
end
local function ba(W,ef)if ef.extraOrder~=nil and#ef.extraOrder>0 then
W.cmd("gsSPSaveState(%i)",G.STATE_MASK)for _,key in ipairs(ef.extraOrder)do
local g=ef.extras[key]if g~=nil then W.cmd("gsSPDisplayList(%g)",g)end
end
W.cmd("gsSPLoadState(%i)",G.STATE_MASK)end
return W.ok
end
local function bN(A,cl)if not cl.copied then
cl.copied=true
A.copiedNodes=(A.copiedNodes or 0)+1
end
if cl.extraKey~=nil then
if cl.extraPtr~=T.ptr(cl.pages[1].ptr)then
cl.extraPtr=T.ptr(cl.pages[1].ptr)G.extra_set(A,cl.extraKey,cl.layer,cl.pages[1].ptr)end
else
cl.node.displayList=cl.pages[1].ptr
for _,c3 in ipairs(cl.aliases or{})do c3.displayList=cl.pages[1].ptr end
end
end
local function bz(b9)if not b9.laid or b9.pages==nil or b9.pages[1]==nil or G.ASIDE==false then return nil end
local compact=(b9.vwaste or 0)>G.VWASTE_MAX
local old={pages=b9.pages,chunks={},compact=compact}b9.pages={}if compact then
old.vpages,old.vtop=b9.vpages,b9.vtop
b9.vpages,b9.vtop,b9.vwaste={},nil,0
end
for _,c in ipairs(b9.chunks or{})do
old.chunks[c]={vext=c.vext,kept=c.kept,own=c.own,oreg=c.oreg,dirty=c.dirty}c.oreg=nil
if c.own~=nil then c.own={pages={}}end
if c.verts~=nil then
local clean=not compact and c.dirty==false and c.kept~=nil
if not clean then
if not compact then for _,e in ipairs(c.vext or{})do b9.vwaste=(b9.vwaste or 0)+e.n end end
c.vext,c.kept,c.dirty=nil,nil,true
end
end
end
b9.asideOld=old
return old
end
local function aY(dO,old)ab(dO.pages)if old.compact then for _,page in ipairs(dO.vpages or{})do T.page_free(page)end end
for c,was in pairs(old.chunks)do
if c.own~=nil and c.own~=was.own then ab(c.own.pages)end
c.vext,c.kept,c.own,c.oreg=was.vext,was.kept,was.own,was.oreg
c.dirty=c.verts~=nil and true or was.dirty
if c.verts~=nil then c.kept=nil end
end
dO.pages=old.pages
if old.compact then dO.vpages,dO.vtop=old.vpages,old.vtop end
dO.asideOld=nil
end
G.aside_undo=aY
local function aJ(e7,old)ab(old.pages)if old.compact then for _,page in ipairs(old.vpages or{})do T.page_free(page)end end
for c,was in pairs(old.chunks)do
if was.own~=nil and was.own~=c.own then ab(was.own.pages)end
end
e7.asideOld=nil
end
G.aside_end=aJ
local function bb(A,aN,cr)
local old=(not cr)and bz(aN)or nil
local bO=not aN.laid or old~=nil
if old==nil then for _,page in ipairs(aN.pages or{})do X(page)end end
aN.dirtyChunks,aN.full=nil,false
aN.emitting,aN.touchedDuring=true,nil
aN.freshWrite=bO
local W=R(aN,0,nil,false)W.fresh=bO
for _,it in ipairs(aN.items)do
if it.k=="raw"then
W.raw(it.cmd)else
W.flush()
local at=W.L
if not aE(W,aN,it)then W.ok=false end
W.flush()if not W.ok then break end
local used=W.L-at
local bY
if it.removed then bY=used
elseif it.verts~=nil then bY=used+math.max(8,used//2)else bY=math.max(used,a2(#it.tris))+6 end
W.pad(at+bY)it.reg={at=at,used=used,cap=bY}it.dirty,it.kidsDirty,it.pending=false,false,false
if bO then T.breath(0,"dl.first")end
end
if not W.ok then break end
end
if W.ok then
W.flush()
local at=W.L
ba(W,aN)
local used=W.L-at
local dm=used+16
W.pad(at+dm)aN.tail={at=at,used=used,cap=dm}W.cmd("gsSPEndDisplayList()")end
aN.emitting,aN.freshWrite=nil,nil
if not W.ok then
if old~=nil then
aY(aN,old)A.asideRefused=(A.asideRefused or 0)+1
return bb(A,aN,true)end
G.release(A,aN)A.emitFailures=(A.emitFailures or 0)+1
return false
end
local ca=(W.L-1)//G.USABLE+1
for i=#aN.pages,ca+1,-1 do
X(aN.pages[i])T.page_free(aN.pages[i])aN.pages[i]=nil
end
aN.laid,aN.tailDirty=true,false
A.fullEmits=(A.fullEmits or 0)+1
bN(A,aN)if old~=nil then
aJ(aN,old)A.asideEmits=(A.asideEmits or 0)+1
end
for _,page in ipairs(aN.pages)do aQ(page)end
aN.dirty=false
if aN.touchedDuring or aN.full or aN.dirtyChunks~=nil then
aN.touchedDuring=nil
aN.dirty=true
A.dirtyNodes=A.dirtyNodes or{}A.dirtyNodes[#A.dirtyNodes+1]=aN
end
return true
end
local function bp(A,cb)
local list=cb.dirtyChunks
cb.dirtyChunks=nil
if list~=nil then
local bP,cN={},{}for _,c in ipairs(list)do
if c.pending then
local root=c.root or c
local e8=root.own
local done=false
if e8~=nil and not a8(root)then
if c.oreg==nil then
done=aq(cb,root,c)elseif c.dirty==false then
c.pending,done=false,true
else
done=bo(cb,root,c)or a7(cb,root,c)end
if done then
A.partialEmits=(A.partialEmits or 0)+1
T.breath(10+#(c.verts or{})*3,"dl1573")if c~=root and root.pending and root.dirty==false then
root.pending,root.kidsDirty=false,false
end
else
root.ownStale=true
end
end
if not done and not cN[root]then cN[root]=true;bP[#bP+1]=root end
end
end
for _,c in ipairs(bP)do
local aB=c.reg
if aB==nil then return false end
local W=R(cb,aB.at,aB.at+aB.cap,true)
local fits=aE(W,cb,c)W.flush()
local bq=false
if(not fits or not W.ok)and W.over and c.verts~=nil and c.own==nil and aB.cap>=1 then
bq=true
c.own={pages={}}W=R(cb,aB.at,aB.at+aB.cap,true)fits=aE(W,cb,c)if not fits then ag(c)end
end
if not fits or not W.ok then return false end
local used=W.L-aB.at
W.pad(aB.at+(bq and aB.cap or math.max(used,aB.used)))if not W.ok then return false end
aB.used=used
c.dirty,c.kidsDirty,c.pending=false,false,false
A.partialEmits=(A.partialEmits or 0)+1
T.breath(0,"dl.root")end
end
if cb.tailDirty then
local bd=cb.tail
if bd==nil then return false end
local W=R(cb,bd.at,bd.at+bd.cap,true)if not ba(W,cb)then return false end
local used=W.L-bd.at
W.pad(bd.at+math.max(used,bd.used))if not W.ok then return false end
bd.used=used
cb.tailDirty=false
end
cb.dirty=false
return true
end
G.VWASTE_MAX=4096
function G.emit(A,bZ)if bZ.locked or bZ.items==nil then return false end
if(bZ.vwaste or 0)>G.VWASTE_MAX then bZ.full=true end
if bZ.laid and not bZ.full and bZ.pages~=nil and bZ.pages[1]~=nil then
bZ.emitting,bZ.touchedDuring=true,nil
local ok=bp(A,bZ)bZ.emitting=nil
if ok then
if bZ.touchedDuring then
bZ.touchedDuring,bZ.dirty=nil,true
A.dirtyNodes=A.dirtyNodes or{}A.dirtyNodes[#A.dirtyNodes+1]=bZ
end
return true
end
end
return bb(A,bZ)end
function G.commit(A)
local n=0
for _=1,3 do
local list=A.dirtyNodes
if list==nil or#list==0 then break end
A.dirtyNodes={}for _,eg in ipairs(list)do
if eg.emitting then
eg.touchedDuring=true
elseif eg.dirty and G.emit(A,eg)then n=n+1 end
end
end
return n
end
function G.release(A,aZ)if aZ.extraKey~=nil then
G.extra_drop(A,aZ.extraKey)aZ.extraPtr=nil
elseif aZ.node~=nil and aZ.orig~=nil then
pcall(function()aZ.node.displayList=aZ.orig
for _,c4 in ipairs(aZ.aliases or{})do c4.displayList=aZ.orig end
end)end
for _,page in ipairs(aZ.pages or{})do X(page);T.page_free(page)end
for _,page in ipairs(aZ.vpages or{})do T.page_free(page)end
if aZ.asideOld~=nil then aJ(aZ,aZ.asideOld)end
aZ.emitting,aZ.freshWrite,aZ.touchedDuring=nil,nil,nil
aZ.pages,aZ.vpages={},{}aZ.vtop,aZ.laid,aZ.full,aZ.tail,aZ.tailDirty,aZ.dirtyChunks=nil,false,false,nil,false,nil
for _,c in ipairs(aZ.chunks or{})do
ag(c)c.reg,c.vext,c.dirty,c.kept,c.pending,c.kidsDirty,c.oreg,c.ownStale=nil,nil,nil,nil,nil,nil,nil,nil
if c.verts~=nil then
for _,v in ipairs(c.verts)do v.slots=nil end
end
end
if aZ.copied then A.copiedNodes=math.max(0,(A.copiedNodes or 1)-1)end
aZ.copied,aZ.dirty=false,false
end
G.KEEP=true
G.keptSets=G.keptSets or{}G.keepStats=G.keepStats or{kept=0,adopted=0,freed=0,shed=0}
local function cd(cu)if cu.extraKey~=nil or not cu.copied or not cu.laid or cu.emitting or cu.dirty or cu.asideOld~=nil then return false end
if cu.node==nil or cu.pages==nil or cu.pages[1]==nil then return false end
if cu.extraOrder~=nil and#cu.extraOrder>0 then return false end
for _,c in ipairs(cu.chunks or{})do if c.dirty or c.pending then return false end end
return true
end
local function br(e9)
local n=0
for _,c in ipairs(e9.chunks or{})do if c.root==nil then n=n+1 end end
return n
end
function G.keep_nodes(A)if G.KEEP==false or A==nil or A.nodes==nil then return nil end
local mods=OF.modifiers
if mods~=nil and type(mods.fog_painted)=="function"and(tonumber(mods.fog_painted())or 0)>0 then return nil end
local cm,any={nodes={},roots={}},false
for ni,bT in ipairs(A.nodes)do
if cd(bT)then
pcall(function()bT.node.displayList=bT.orig
for _,c5 in ipairs(bT.aliases or{})do c5.displayList=bT.orig end
end)for _,page in ipairs(bT.pages)do X(page)end
cm.nodes[ni],cm.roots[ni]=bT,br(bT)A.nodes[ni]={id=bT.id,node=bT.node,aliases=bT.aliases,orig=bT.orig,origPtr=bT.origPtr,layer=bT.layer,M=bT.M,T=bT.T,inv=bT.inv,ident=bT.ident,items={},chunks={},pages={},vpages={}}if A.decode~=nil and A.decode.nodes~=A.nodes then A.decode.nodes[ni]=A.nodes[ni]end
A.copiedNodes=math.max(0,(A.copiedNodes or 1)-1)any=true
G.keepStats.kept=G.keepStats.kept+1
end
end
if not any then return nil end
G.keptSets[cm]=true
return cm
end
local function bf(eb)for _,page in ipairs(eb.pages or{})do T.page_free(page)end
for _,page in ipairs(eb.vpages or{})do T.page_free(page)end
for _,c in ipairs(eb.chunks or{})do ag(c)end
eb.pages,eb.vpages={},{}G.keepStats.freed=G.keepStats.freed+1
end
function G.drop_kept(b_)if b_==nil or not G.keptSets[b_]then return end
G.keptSets[b_]=nil
for _,fa in pairs(b_.nodes)do bf(fa)end
b_.nodes={}end
function G.shed_kept()
local n=T.livePages.dl+T.livePages.vtx
for ec in pairs(G.keptSets)do G.drop_kept(ec);G.keepStats.shed=G.keepStats.shed+1 end
return n-(T.livePages.dl+T.livePages.vtx)end
function G.adopt_kept(A,bD)
local bQ={}if bD==nil or not G.keptSets[bD]then return bQ end
G.keptSets[bD]=nil
for cO,bU in pairs(bD.nodes)do
local D=A.nodes~=nil and A.nodes[cO]or nil
local same=D~=nil and D.extraKey==nil and D.node~=nil and D.origPtr~=nil and D.origPtr==bU.origPtr
and D.layer==bU.layer and#(D.aliases or{})==#(bU.aliases or{})and br(D)==bD.roots[cO]and D.T~=nil and bU.T~=nil and D.T[1]==bU.T[1]and D.T[2]==bU.T[2]and D.T[3]==bU.T[3]and not D.copied
if same then
bU.node,bU.aliases,bU.id=D.node,D.aliases,D.id
A.nodes[cO]=bU
if A.decode~=nil and A.decode.nodes~=A.nodes then A.decode.nodes[cO]=bU end
A.copiedNodes=(A.copiedNodes or 0)+1
bU.node.displayList=bU.pages[1].ptr
for _,c6 in ipairs(bU.aliases or{})do c6.displayList=bU.pages[1].ptr end
for _,page in ipairs(bU.pages)do aQ(page)end
bQ[cO]=true
G.keepStats.adopted=G.keepStats.adopted+1
else
bf(bU)end
end
bD.nodes={}if next(bQ)~=nil then
A.rgrid={}for _,fc in ipairs(A.nodes)do
for _,c in ipairs(fc.chunks or{})do c.cells=nil;G.index_put(A,c)end
end
end
return bQ
end
function G.rewrite_vertices(c,list)
local fd=c.node
local cP=c.lit and c.paint==true
for _,v in ipairs(list or c.verts or{})do
if v.slots~=nil then
for _,h in ipairs(v.slots)do G.write_vertex(fd,h,v,cP)end
end
end
end
function G.recolor_vertices(c,list)if T.snapTouch~=nil and type(c)=="table"then T.snapTouch(c)end
for i=1,#list do
local v=list[i]
local bR=v.slots
if bR~=nil then
local r,g,b=v.r or 255,v.g or 255,v.b or 255
for k=1,#bR do local h=bR[k];h.r,h.g,h.b=r,g,b end
end
end
end
T.add_restorer("dl",function(A)if A==nil or A.nodes==nil then return 0 end
local n=0
for _,b0 in ipairs(A.nodes)do
if b0.copied or(b0.pages~=nil and#b0.pages>0)then
G.release(A,b0)n=n+1
end
b0.extras,b0.extraOrder,b0.dirty=nil,nil,false
b0.laid,b0.full,b0.tail,b0.tailDirty,b0.dirtyChunks,b0.vtop=false,false,nil,false,nil,nil
if b0.chunks~=nil then
local own={}for _,c in ipairs(b0.chunks)do
c.verts,c.mtris,c.removed,c.paint,c.emitted=nil,nil,nil,nil,nil
c.reg,c.vext,c.dirty,c.kept,c.own=nil,nil,nil,nil,nil
c.kids,c.kidsDirty,c.pending,c.wown,c.wownFor,c.oreg,c.ownStale=nil,nil,nil,nil,nil,nil,nil
if c.root==nil then own[#own+1]=c;c.id=#own end
end
b0.chunks=own
end
end
A.dirtyNodes,A.hosts,A.hostsAny={},{},{}
local keep={}for _,eO in ipairs(A.nodes)do
if eO.extraKey==nil then keep[#keep+1]=eO;eO.id=#keep end
end
A.nodes=keep
if A.decode~=nil then A.decode.nodes=keep end
A.rgrid={}for _,fe in ipairs(A.nodes)do
for _,c in ipairs(fe.chunks or{})do
c.cells=nil
if c.box0~=nil then c.box=c.box0 end
G.index_put(A,c)end
end
return n
end)table.insert(T.hashers,function(h)
local A=T.current
if A==nil or A.nodes==nil then return h end
for _,eP in ipairs(A.nodes)do
for k=0,#(eP.aliases or{})do
local g=k==0 and eP.node or eP.aliases[k]
local ok,p=pcall(function()return T.ptr(g.displayList)end)if ok and type(p)=="number"then h=T.fnv(h,p);h=T.fnv(h,p>>32)elseif ok and p~=nil then h=T.fnv_text(h,tostring(p))end
end
end
return h
end)
function G.stats(A)if A==nil then return{}end
local bs=0
for _,ff in ipairs(A.nodes or{})do if ff.locked then bs=bs+1 end end
return{decode={done=G.decoded(A),nodes=#(A.nodes or{}),tris=A.renderTris or 0,locked=bs,frames=A.decode and A.decode.frames or nil},nodes=A.copiedNodes or 0,emitFailures=A.emitFailures or 0}end
G.BAKE_COLLISION_MAX=128
function G.bake_object(A,F,o)aF()
local cn=o.header.gfx
local root=cn.sharedChild
if root==nil then return 0 end
local s,cQ,cR=cn.scale,cn.angle,cn.pos
local M=av({s.x,0,0,0,s.y,0,0,0,s.z},aw(cQ.x,cQ.y,cQ.z))
local found={}ax(root,M,{cR.x,cR.y,cR.z},found,0)F.nodes=F.nodes or{}
local ce,a3=0,0
local solid=o.collisionData~=nil
for i,cs in ipairs(found)do
cs.node=nil
cs.extraKey=F.tag..":"..tostring(T.ptr(o))..":"..i
if ao(A,cs)then
for _,c in ipairs(cs.chunks)do
al(A,c)ce=ce+#c.mtris
if solid then
for _,t in ipairs(c.mtris)do
if a3<G.BAKE_COLLISION_MAX then
local a,b,eQ=c.verts[t[1]],c.verts[t[2]],c.verts[t[3]]if T.col.add(A,SURFACE_DEFAULT or 0,a,b,eQ,{tag=F.tag})then a3=a3+1 end
end
end
end
end
cs.M,cs.inv,cs.T,cs.ident=aS,aS,{0,0,0},true
cs.id=#A.nodes+1
A.nodes[#A.nodes+1]=cs
F.nodes[#F.nodes+1]=cs
cs.dirty=false
G.touch(A,cs)end
end
return ce
end
function G.bake_into(A,F,o,bt)bt=bt or{}aF()
local co=o.header.gfx
local root=co.sharedChild
if root==nil then return 0 end
local s,cS,cT=co.scale,co.angle,co.pos
local M=av({s.x,0,0,0,s.y,0,0,0,s.z},aw(cS.x,cS.y,cS.z))
local found={}ax(root,M,{cT.x,cT.y,cT.z},found,0,{shapeList=bt.shapeList})F.nodes,F.merged=F.nodes or{},F.merged or{}
local cf,aO=0,0
local mine={}for _,cv in ipairs(found)do
cv.node=nil
if ao(A,cv)then
local G2=F.merged[cv.layer]if G2==nil then
G2={items={},chunks={},M=aS,inv=aS,T={0,0,0},ident=true,layer=cv.layer,extraKey=F.tag..":L"..cv.layer,pages={},vpages={}}G2.id=#A.nodes+1
A.nodes[#A.nodes+1]=G2
F.nodes[#F.nodes+1]=G2
F.merged[cv.layer]=G2
end
for _,c in ipairs(cv.chunks)do
al(A,c)cf=cf+#c.mtris
if bt.solid then mine[#mine+1]=c end
end
for _,it in ipairs(cv.items)do
G2.items[#G2.items+1]=it
if it.k=="chunk"then
it.node=G2
G2.chunks[#G2.chunks+1]=it
it.id=#G2.chunks
end
end
cv.locked,cv.items,cv.chunks,cv.dirty="merged",nil,nil,false
G.touch(A,G2)end
end
local cU,cV,cW,ct=0,0,0,0
for _,c in ipairs(mine)do
for _,v in ipairs(c.verts)do cU,cV,cW,ct=cU+v.x,cV+v.y,cW+v.z,ct+1 end
end
if ct>0 then cU,cV,cW=cU/ct,cV/ct,cW/ct end
for _,c in ipairs(mine)do
for _,t in ipairs(c.mtris)do
if aO<G.BAKE_COLLISION_MAX then
local a,b,cc=c.verts[t[1]],c.verts[t[2]],c.verts[t[3]]
local ux,uy,uz=b.x-a.x,b.y-a.y,b.z-a.z
local vx,vy,vz=cc.x-b.x,cc.y-b.y,cc.z-b.z
local eR,ny,eS=uy*vz-uz*vy,uz*vx-ux*vz,ux*vy-uy*vx
local mx,my,cX
if a.lit and a.ny~=nil then
mx=(a.nx or 0)+(b.nx or 0)+(cc.nx or 0)my=(a.ny or 0)+(b.ny or 0)+(cc.ny or 0)cX=(a.nz or 0)+(b.nz or 0)+(cc.nz or 0)else
mx=(a.x+b.x+cc.x)/3-cU
my=(a.y+b.y+cc.y)/3-cV
cX=(a.z+b.z+cc.z)/3-cW
end
if eR*mx+ny*my+eS*cX<0 then b,cc=cc,b;ny=-ny end
a,b,cc=G.lead_vertex(a,b,cc,ny)if T.col.add(A,bt.stype or SURFACE_DEFAULT or 0,a,b,cc,{tag=F.tag})then
aO=aO+1
end
end
end
end
return cf,aO
end
function G.lead_vertex(a,b,c,ed)if ed>0 then
if b.y>a.y and b.y>=c.y then return b,c,a end
if c.y>a.y and c.y>b.y then return c,a,b end
elseif ed<0 then
if b.y<a.y and b.y<=c.y then return b,c,a end
if c.y<a.y and c.y<b.y then return c,a,b end
end
return a,b,c
end
function G.unbake(A,F)for _,eT in ipairs(F.nodes or{})do
G.release(A,eT)for _,c in ipairs(eT.chunks or{})do
c.removed=true
if c.cells~=nil and A.rgrid~=nil then
for key in pairs(c.cells)do
local list=A.rgrid[key]if list~=nil then
local n=0
for i=1,#list do
local one=list[i]if one~=c then n=n+1;list[n]=one end
end
for i=#list,n+1,-1 do list[i]=nil end
if n==0 then A.rgrid[key]=nil end
end
end
c.cells=nil
end
end
eT.locked="unfrozen"end
F.nodes={}end
function aj.dl_ready()return true
end
