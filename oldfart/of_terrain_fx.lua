OF=OF or{}
OF.terrain=OF.terrain or{}
local J=OF.terrain
J._=J._ or{}
local T=J._
T.fx=T.fx or{}
local G=T.fx
local geo=T.geo
G.KINDS={bullet={slots=96,tex="of_tr_bullet",tint={255,255,255},alpha=255,size=26},footprint={slots=96,tex="of_tr_foot",tint={60,50,40},alpha=170,size=34},splat={slots=64,tex="of_tr_splat",tint={255,255,255},alpha=240,size=120},crack={slots=48,tex="of_tr_crack",tint={255,255,255},alpha=240,size=150},frost={slots=48,tex="of_tr_frost",tint={255,255,255},alpha=220,size=140},claw={slots=48,tex="of_tr_claw",tint={255,255,255},alpha=235,size=90},}G.KIND_IDS={"scorch","bullet","track","footprint","splat","crack","frost","claw"}G.KIND_OF={}for i,k in ipairs(G.KIND_IDS)do G.KIND_OF[k]=i end
G.SLOT_VERTS=20
G.SLOT_CMDS=8
G.HEAD_CMDS=9
G.TEX_UNITS=64*32
local function aO(cd,tex)
local bK={{"gsDPPipeSync()"},{"gsSPClearGeometryMode(%i)",0x00020000|0x00010000|0x00040000},{"gsSPSetGeometryMode(%i)",0x00000004|0x00200000|0x00000400},{"gsDPSetCombineMode(G_CC_MODULATERGBA, G_CC_MODULATERGBA)"},{"gsDPSetRenderMode(G_RM_AA_ZB_XLU_DECAL, G_RM_AA_ZB_XLU_DECAL2)"},{"gsSPTexture(%i, %i, %i, %i, %i)",0xFFFF,0xFFFF,0,0,1},{"gsDPSetTextureImage(%i, %i, %i, %t)",0,3,1,tex},{"gsDPSetTile(%i, %i, %i, %i, %i, %i, %i, %i, %i, %i, %i, %i)",0,3,0,0,7,0,2,6,0,2,6,0},{"gsDPLoadSync()"},{"gsDPLoadBlock(%i, %i, %i, %i, %i)",7,0,0,64*64-1,64},{"gsDPPipeSync()"},{"gsDPSetTile(%i, %i, %i, %i, %i, %i, %i, %i, %i, %i, %i, %i)",0,3,16,0,0,0,2,6,0,2,6,0},{"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,0,0,63*4,63*4},{"gsDPSetTextureFilter(G_TF_BILERP)"},{"gsDPPipeSync()"},}
local aw=T.dl.first_cmd(cd.dl.ptr)for _,c in ipairs(bK)do
local ok=pcall(gfx_set_command,aw,c[1],table.unpack(c,2))if not ok then gfx_set_command(aw,"gsDPNoOp()")end
aw=gfx_get_next_command(aw)end
cd.slotCmd={}for i=1,cd.slots do
cd.slotCmd[i]=aw
for _=1,G.SLOT_CMDS do
gfx_set_command(aw,"gsDPNoOp()")aw=gfx_get_next_command(aw)end
end
gfx_set_command(aw,"gsSPEndDisplayList()")end
local function ay(cn,i)
local h=cn.vh
if h[i]~=nil then return h[i]end
local k=i-1
while h[k]==nil and k>0 do k=k-1 end
local bd=h[k]while k<i do bd=vtx_get_next_vertex(bd);k=k+1;h[k]=bd end
return bd
end
local function bh(A,kind)A.rings=A.rings or{}
local aV=A.rings[kind]if aV~=nil then return aV end
local spec=G.KINDS[kind]if spec==nil then return nil end
local a2=T.bound("get_texture_info")and get_texture_info(spec.tex)or nil
if a2==nil or a2.texture==nil then return nil end
aV={kind=kind,slots=spec.slots,next=1,live={}}aV.dl=T.page_new("dl")aV.vtx=aV.dl~=nil and T.page_new("vtx")or nil
if aV.dl==nil or aV.vtx==nil then
if aV.dl then T.page_free(aV.dl)end
return nil
end
aV.vh={[0]=aV.vtx.ptr}aO(aV,a2.texture)if not T.dl.extra_set(A,"decal:"..kind,6,aV.dl.ptr)then
T.page_free(aV.dl);T.page_free(aV.vtx)return nil
end
T.dl.commit(A)A.rings[kind]=aV
return aV
end
local function aR(a3,axis,bk,half)
local out={}
local n=#a3
for i=1,n do
local a,b=a3[i],a3[i%n+1]
local da,db=a[axis]*bk-half,b[axis]*bk-half
if da<=0 then out[#out+1]=a end
if(da<0)~=(db<0)and da~=db then
local t=da/(da-db)out[#out+1]={x=a.x+(b.x-a.x)*t,y=a.y+(b.y-a.y)*t,z=a.z+(b.z-a.z)*t,u=a.u+(b.u-a.u)*t,v=a.v+(b.v-a.v)*t}end
end
return out
end
local function bz(nx,ny,nz,yaw)
local bL,bM,bN=0,1,0
if math.abs(ny)>0.9 then bL,bM,bN=1,0,0 end
local ux,uy,uz=bM*nz-bN*ny,bN*nx-bL*nz,bL*ny-bM*nx
local l=math.sqrt(ux*ux+uy*uy+uz*uz)ux,uy,uz=ux/l,uy/l,uz/l
local vx,vy,vz=ny*uz-nz*uy,nz*ux-nx*uz,nx*uy-ny*ux
if yaw~=nil and yaw~=0 then
local c,s=math.cos(yaw),math.sin(yaw)ux,uy,uz,vx,vy,vz=ux*c+vx*s,uy*c+vy*s,uz*c+vz*s,vx*c-ux*s,vy*c-uy*s,vz*c-uz*s
end
return ux,uy,uz,vx,vy,vz
end
function G.decal_polys(x,y,z,bO,bP,bQ,size,yaw,length)
local half=size/2
local aS=(length or size)/2
local b1,b2,b3,b4,b5,b6=bz(bO,bP,bQ,yaw)
local ad={}
local bR=J.tris_in_sphere(x,y,z,math.max(size,length or size)*0.75,48)for _,t in ipairs(bR)do
if t.nx*bO+t.ny*bP+t.nz*bQ>0.35 then
local R={}for _,p in ipairs({t.a,t.b,t.c})do
local dx,dy,dz=p.x-x,p.y-y,p.z-z
R[#R+1]={x=p.x+t.nx*0.6,y=p.y+t.ny*0.6,z=p.z+t.nz*0.6,u=dx*b1+dy*b2+dz*b3,v=dx*b4+dy*b5+dz*b6}end
R=aR(R,"u",1,half)R=aR(R,"u",-1,half)R=aR(R,"v",1,aS)R=aR(R,"v",-1,aS)if#R>=3 then ad[#ad+1]=R end
end
end
if#ad==0 and T.current~=nil and T.dl.decoded(T.current)then
return ad
end
if#ad==0 then
local a4={}for _,c in ipairs({{-1,-1},{1,-1},{1,1},{-1,1}})do
local du,dv=c[1]*half,c[2]*half
a4[#a4+1]={x=x+b1*du+b4*dv+bO,y=y+b2*du+b5*dv+bP,z=z+b3*du+b6*dv+bQ,u=du,v=dv}end
ad[1]=a4
end
for _,bS in ipairs(ad)do
for _,p in ipairs(bS)do p.u=p.u/size+0.5;p.v=p.v/(aS*2)+0.5 end
end
return ad
end
function G.decal_put(A,kind,x,y,z,U)U=U or{}
local spec=G.KINDS[kind]if spec==nil then return nil end
local bA=bh(A,kind)if bA==nil then return nil end
local cf,cg,ch=U.nx or 0,U.ny or 1,U.nz or 0
local size=U.size or spec.size
local bB=G.decal_polys(x,y,z,cf,cg,ch,size,U.yaw,U.length)
local aT=bA.next
bA.next=bA.next%bA.slots+1
local base=(aT-1)*G.SLOT_VERTS
local ae,az={},{}
local aA=U.color or spec.tint
local bf=U.alpha or spec.alpha
for _,a5 in ipairs(bB)do
if#ae+#a5>G.SLOT_VERTS then break end
local first=#ae
for _,p in ipairs(a5)do ae[#ae+1]=p end
for k=2,#a5-1 do
if#az<(G.SLOT_CMDS-1)*2 then az[#az+1]={first,first+k-1,first+k}end
end
end
for i,p in ipairs(ae)do
local h=ay(bA,base+i-1)h.x,h.y,h.z=p.x,p.y,p.z
h.tu=math.floor(T.clamp(p.u,0,1)*G.TEX_UNITS+0.5)h.tv=math.floor(T.clamp(p.v,0,1)*G.TEX_UNITS+0.5)h.r,h.g,h.b,h.a,h.flag=aA[1]or aA.r or 255,aA[2]or aA.g or 255,aA[3]or aA.b or 255,bf,0
end
local av=bA.slotCmd[aT]
local written=0
if#ae>=3 then
gfx_set_command(av,"gsSPVertex(%v, %i, %i)",ay(bA,base),#ae,0)av=gfx_get_next_command(av)written=1
local k=1
while k<=#az and written<G.SLOT_CMDS do
local a,b=az[k],az[k+1]if b~=nil then
gfx_set_command(av,"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",a[1],a[2],a[3],0,b[1],b[2],b[3],0)k=k+2
else
gfx_set_command(av,"gsSP1Triangle(%i, %i, %i, %i)",a[1],a[2],a[3],0)k=k+1
end
av=gfx_get_next_command(av)written=written+1
end
end
while written<G.SLOT_CMDS do
gfx_set_command(av,"gsDPNoOp()")av=gfx_get_next_command(av)written=written+1
end
bA.live[aT]={born=T.frame,life=U.life or 0,fade=U.fade or 45,n=#ae,base=base,alpha=bf}return aT
end
function G.decal_tick(A)if A==nil or A.rings==nil then return end
for _,ce in pairs(A.rings)do
for bl,d in pairs(ce.live)do
if d.life>0 then
local bn=T.frame-d.born
if bn>d.life then
local k=1-(bn-d.life)/math.max(1,d.fade)if k<=0 then
local bo=ce.slotCmd[bl]for _=1,G.SLOT_CMDS do gfx_set_command(bo,"gsDPNoOp()");bo=gfx_get_next_command(bo)end
ce.live[bl]=nil
elseif(bn%2)==0 then
local a=math.floor(d.alpha*k+0.5)for i=0,d.n-1 do ay(ce,d.base+i).a=a end
end
end
end
end
end
end
function G.decal(kind,x,y,z,X)X=X or{}if X.sync then
return J.submit({op="decal",kind=G.KIND_OF[kind]or 1,x=T.round(x),y=T.round(y),z=T.round(z),nx=T.round((X.nx or 0)*127),ny=T.round((X.ny or 1)*127),nz=T.round((X.nz or 0)*127),size=T.round(X.size or 0),yaw=T.round((X.yaw or 0)*10430.38)&0xFFFF,rgb=T.rgb24(X.color),life=T.round(X.life or 0),owner=0},X)end
if not J.ready()then return false,"engine"end
local A=T.area()if A.decode==nil then J.arm("decals")end
local bp=G.decal_put(A,kind,x,y,z,X)return bp~=nil,bp
end
G.paths=G.paths or{}
function G.decal_path(kind,id,x,y,z,aB)aB=aB or{}
local key=kind..":"..tostring(id)
local ak=G.paths[key]G.paths[key]={x=x,y=y,z=z,at=T.frame}if ak==nil or T.frame-ak.at>30 then return false,"start"end
local dx,dz=x-ak.x,z-ak.z
local bH=math.sqrt(dx*dx+dz*dz)if bH<(aB.width or 40)*0.6 then G.paths[key]=ak;return false,"short"end
local yaw=math.atan(dx,dz)
local o={}for k,v in pairs(aB)do o[k]=v end
o.size=aB.width or 40
o.length=bH+(aB.width or 40)*0.25
o.yaw=yaw
return G.decal(kind,(x+ak.x)/2,(y+ak.y)/2,(z+ak.z)/2,o)end
function G.decal_clear(kind)
local A=T.current
if A==nil or A.rings==nil then return end
for k,ci in pairs(A.rings)do
if kind==nil or k==kind then
for bT in pairs(ci.live)do
local bq=ci.slotCmd[bT]for _=1,G.SLOT_CMDS do gfx_set_command(bq,"gsDPNoOp()");bq=gfx_get_next_command(bq)end
end
ci.live={}end
end
end
T.ops.decal={collision=false,validate=function(aW)if type(aW.size)~="number"or aW.size<0 or aW.size>3000 then return false,"size"end
if type(aW.kind)~="number"or G.KIND_IDS[aW.kind]==nil then return false,"size"end
if type(aW.life)~="number"or aW.life<0 or aW.life>65535 then return false,"size"end
return true
end,apply=function(A,al)
local kind=G.KIND_IDS[al.kind]or"scorch"
local x,y,z,bU,bV,bW=al.x,al.y,al.z,al.nx/127,al.ny/127,al.nz/127
if al.nx==0 and al.ny==0 and al.nz==0 then
bU,bV,bW=0,1,0
local aG=T.opsx~=nil and T.opsx.snap~=nil and T.opsx.snap(A,x,y,z,80)or nil
if aG~=nil then x,y,z,bU,bV,bW=aG.x,aG.y,aG.z,aG.n.x,aG.n.y,aG.n.z end
end
local bX=G.decal_put(A,kind,x,y,z,{nx=bU,ny=bV,nz=bW,size=al.size>0 and al.size or nil,yaw=al.yaw/10430.38,color={(al.rgb>>16)&0xFF,(al.rgb>>8)&0xFF,al.rgb&0xFF},life=al.life})return{slot=bX}end}G.debris=G.debris or{}
local aH={stone=4,brick=4,plain=4,metal=4,wood=4,glass=2,ice=2,grass=1,dirt=4,sand=4,snow=2,water=2,lava=0}
function G.spawn_debris(x,y,z,n,a6,power)if n<=0 or id_bhvBreakBoxTriangle==nil or E_MODEL_DIRT_ANIMATION==nil then return 0 end
if OF.slots==nil or OF.slots.spawn_non_sync==nil then return 0 end
local live={}for _,d in ipairs(G.debris)do
if T.frame-d.at<18 then live[#live+1]=d end
end
G.debris=live
n=math.min(n,J.DEBRIS_MAX-#live)
local made=0
local bC=aH[a6]or 4
local aQ=J.rng(T.fnv(T.fnv(T.FNV_START,x),z)~T.frame)for _=1,n do
local o=OF.slots.spawn_non_sync(id_bhvBreakBoxTriangle,E_MODEL_DIRT_ANIMATION,x,y+20,z,function(aD)aD.oMoveAngleYaw=aQ:int(0,65535)aD.oForwardVel=aQ:range(8,22)*(power or 1)aD.oVelY=aQ:range(18,42)*(power or 1)aD.oAngleVelPitch=aQ:int(-0x1800,0x1800)aD.oAngleVelRoll=aQ:int(-0x1800,0x1800)aD.oAnimState=bC
aD.oGravity=-3
local s=aQ:range(1.2,3.0)obj_scale(aD,s)end)if o~=nil then
made=made+1
G.debris[#G.debris+1]={o=o,at=T.frame}end
end
return made
end
local function ag(x,y,z,bD)
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil then return false,0 end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)return d<=(bD or 4000),d
end
G.near_me=ag
local function ab(x,y,z,bI)
local ok=ag(x,y,z,3500)if not ok or bI==nil or play_sound==nil then return end
local m=gMarioStates[0]if m.marioObj==nil then return end
pcall(T.on_main,play_sound,bI,m.marioObj.header.gfx.cameraToObject)end
function G.after_cut(A,ev,result)
local aI=result.material or"plain"
local power=T.clamp((ev.r or 100)/250,0.5,2.2)
local bE=T.jobQuiet==true and T.job~=nil and coroutine.running()==T.job
if bE then return end
if(ev.flags or 0)&16~=0 and OF.kit~=nil and type(OF.kit.boom)=="function"and ag(ev.x,ev.y,ev.z,5000)then
pcall(OF.kit.boom,ev.x,ev.y-40,ev.z)end
if(ev.debris or 0)>0 then
G.spawn_debris(result.sx or ev.x,result.sy or ev.y,result.sz or ev.z,ev.debris,aI,power)end
if result.tris>0 or result.surfaces>0 then
if(ev.flags or 0)&T.opsx.FLAG_SMOOTH~=0 then
if ev.owner~=nil and ev.owner~=OF.util.optional("network_global_index_from_local",0,0)then
ab(ev.x,ev.y,ev.z,SOUND_OBJ_POUNDING1)end
return
end
if aI=="glass"then
ab(ev.x,ev.y,ev.z,SOUND_GENERAL_BREAK_BOX)else
ab(ev.x,ev.y,ev.z,SOUND_GENERAL_WALL_EXPLOSION)end
end
end
G.PROTECTED_GAP=90
G.PROTECTED_FRESH=45
G.protectedPingAt=-1000
function G.protected_ping(aX,result)if type(result)~="table"or result.protected~=true or type(aX)~="table"then return false end
if T.jobQuiet==true and T.job~=nil and coroutine.running()==T.job then return false end
if aX.owner==nil or aX.owner~=OF.util.optional("network_global_index_from_local",0,0)then return false end
local now=T.frame or 0
local br=aX.op=="cut"and((aX.flags or 0)&T.opsx.FLAG_SMOOTH)~=0
local aU=false
if br then
local st=T.tricks~=nil and T.tricks.heavy or nil
aU=st~=nil and st.last~=nil and now-(st.last.at or-1000)<=G.PROTECTED_FRESH
elseif aX.op=="sculpt"or aX.op=="paint"or aX.op=="cut"then
local zw=OF.zoneworld
aU=zw~=nil and type(zw.strokeAt)=="number"and now-zw.strokeAt<=G.PROTECTED_FRESH
end
if not aU or now-G.protectedPingAt<G.PROTECTED_GAP then return false end
G.protectedPingAt=now
if OF.util.asks(OF.notify,"show")then pcall(T.on_main,OF.notify.show,"This spot is protected.","warn",2)end
return true
end
J.on("op",function(cj,result)pcall(G.protected_ping,cj,result)end)G.samples=G.samples or{}
function G.sample_at(path,x,y,z,bs)
local aJ=G.samples[path]
local b7=OF.mappacks
if aJ==nil then
if b7==nil or type(b7.audio)~="function"then return false end
local aY,bF=OF.mappacks.audio(path,false)if aY==nil then
if bF~="pending"then G.samples[path]=false return false end
return OF.mappacks.play(path,{x=x,y=y,z=z},bs or 1)==true
end
aJ=aY
G.samples[path]=aJ
end
if aJ==false or type(audio_sample_play)~="function"then return false end
return(pcall(audio_sample_play,aJ,{x=x,y=y,z=z},bs or 1))end
G.GLASS_SHARDS=18
G.GLASS_SOUND="sound/of_glass_shatter.ogg"G.GLASS_SOUNDS={G.GLASS_SOUND}
function G.glass_ahead()
local mp=OF.mappacks
return mp~=nil and type(mp.prefetch_rows)=="function"and mp.prefetch_rows(G.GLASS_SOUNDS)or false
end
function G.shatter_glass(x,y,z,width,bG,model)if OF.slots==nil or OF.slots.spawn_non_sync==nil or id_bhvBreakBoxTriangle==nil then return 0 end
local aj=J.rng(T.fnv(T.fnv(T.FNV_START,T.round(x)),T.round(z))~T.frame)
local made=0
model=model or E_MODEL_DIRT_ANIMATION
for _=1,G.GLASS_SHARDS do
local px=x+aj:range(-0.45,0.45)*(width or 300)
local pz=z+aj:range(-0.45,0.45)*(bG or 200)
local o=OF.slots.spawn_non_sync(id_bhvBreakBoxTriangle,model,px,y,pz,function(am)am.oMoveAngleYaw=aj:int(0,65535)am.oForwardVel=aj:range(2,9)am.oVelY=aj:range(-6,10)am.oGravity=-2.6
am.oFaceAnglePitch=aj:int(0,65535)am.oFaceAngleRoll=aj:int(0,65535)am.oAngleVelPitch=aj:int(-0x1400,0x1400)am.oAngleVelRoll=aj:int(-0x1400,0x1400)am.oAnimState=2
if model~=E_MODEL_DIRT_ANIMATION then
OF.util.optional("obj_scale_xyz",nil,am,aj:range(0.1,0.24),1,aj:range(0.07,0.17))else
obj_scale(am,aj:range(0.8,1.6))end
end)if o~=nil then made=made+1 end
end
if id_bhvSparkleSpawn~=nil and E_MODEL_SPARKLES~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES,x,y+30,z,nil)end
G.sample_at(G.GLASS_SOUND,x,y,z,1)return made
end
J.shatter_glass=function(...)return G.shatter_glass(...)end
G.DROP_DEBRIS_POINTS=5
function G.after_drop(A,a7,bi)if(bi or 0)<=0 then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return end
local edge=(a7.r or 0)>0 and a7.r or a7.R
local dx,dz=m.pos.x-a7.x,m.pos.z-a7.z
local base=math.atan(dz,dx)for i=1,G.DROP_DEBRIS_POINTS do
local a=base+(i-(G.DROP_DEBRIS_POINTS+1)/2)*(420/math.max(400,edge))
local x,z=a7.x+math.cos(a)*edge,a7.z+math.sin(a)*edge
local y=type(find_floor_height)=="function"and find_floor_height(x,m.pos.y+600,z)or m.pos.y
if y>-10000 and ag(x,y,z,3000)then G.spawn_debris(x,y,z,2,"stone",0.8)end
end
ab(m.pos.x,m.pos.y,m.pos.z,SOUND_GENERAL_WALL_EXPLOSION)end
function G.after_damage(A,bY,out)if out.stage>=1 then ab(bY.x,bY.y,bY.z,SOUND_GENERAL_WALL_EXPLOSION)end
end
G.fades=G.fades or{}
function G.fade_paint(A,list,frames)
local e={A=A,verts={},from={},at=T.frame,dur=math.max(1,frames)}for _,v in ipairs(list)do
if v.base~=nil then
e.verts[#e.verts+1]=v
e.from[#e.from+1]={v.r,v.g,v.b}end
end
G.fades[#G.fades+1]=e
end
local function aZ(A)if#G.fades==0 or A==nil then return end
local keep={}for _,e in ipairs(G.fades)do
if e.A==A then
local k=T.clamp((T.frame-e.at)/e.dur,0,1)if(T.frame-e.at)%3==0 or k>=1 then
for i,v in ipairs(e.verts)do
local f,b=e.from[i],v.base
v.r=math.floor(f[1]+(b[1]-f[1])*k+0.5)v.g=math.floor(f[2]+(b[2]-f[2])*k+0.5)v.b=math.floor(f[3]+(b[3]-f[3])*k+0.5)if v.slots~=nil then
for _,h in ipairs(v.slots)do h.r,h.g,h.b=v.r,v.g,v.b end
end
end
end
if k<1 then keep[#keep+1]=e end
end
end
G.fades=keep
end
local function a_(key)
local mods=OF.modifiers
if mods==nil or type(mods.level)~="function"then return 0 end
local ok,v=pcall(mods.level,key)if ok and type(v)=="number"then return v end
return 0
end
G.mod_level=a_
function G.parts_open()return T.blastFilter~=nil and J.mode_level("parts")>0
end
function G.round_marks()
local ck=OF.gamemodes
local running=ck~=nil and type(ck.is_running)=="function"and ck.is_running()==true
if not running then T.marksShut=false return false end
return not T.marksShut
end
function G.destruct_level()if J.mode_level("marks")>0 or G.parts_open()or G.round_marks()then return 1 end
return 0
end
G.FREE_MARKS=true
G.FREE_MARKS_SETTING="freeMarks"
function G.free_marks()
local S=OF.settings
local v=type(S)=="table"and rawget(S,G.FREE_MARKS_SETTING)or nil
if type(v)=="boolean"then return v end
return G.FREE_MARKS==true
end
function G.impact_level(key)
local aE=nil
if type(key)=="string"then aE=string.match(key,"^([wrp])|")else aE=J.scope()end
if aE=="p"then return 0 end
if aE=="w"then return G.free_marks()and 1 or 0 end
return G.destruct_level()end
function G.round_door()return G.destruct_level()>0
end
G.DESTRUCT={{name="scratches",crater=0,damage=0,debris=0,bullet=0,pound=0},{name="dents",crater=0.45,damage=0,debris=3,bullet=1,pound=70,bulletCrater=true},{name="demolition",crater=1.0,damage=4.0,debris=10,bullet=1,pound=95,through=true,bulletCrater=true,breach=true},}G.PARTS_STOP=G.DESTRUCT[3]G.COVER={name="cover breaks",crater=0,damage=3.0,debris=6,bullet=0,pound=0,through=false,breach=true,wallsOnly=true}
function G.destruct_stop(level)if level<=0 then return nil end
return G.DESTRUCT[1]end
function G.mode_fire(choice)
local level=choice=="none"and 0 or 1
T.marksShut=level==0
J.mode_preset("marks",level)return level
end
J.mode_fire=function(choice)return G.mode_fire(choice)end
local function aK(kind,x,y,z,size,bZ)return{op="decal",kind=G.KIND_OF[kind],x=x,y=y,z=z,nx=0,ny=0,nz=0,size=T.round(size),yaw=0,rgb=0xFFFFFF,life=bZ or 0}end
G.CELL=96
G.CHIPS=3
G.MATERIALS={"plain","stone","brick","wood","glass","metal","grass","dirt","sand","snow","ice","water","lava"}G.MATERIAL_ID={}for i,name in ipairs(G.MATERIALS)do G.MATERIAL_ID[name]=i-1 end
G.BULLET_STAGES={plain={1,6,14},stone={1,7,16},brick={1,6,14},wood={1,4,9},glass={0.2,0.2,0.2},metal={3,14,30},ice={1,3,7},grass={1,5,false},dirt={1,5,false},sand={1,4,false},snow={1,4,false},water={false,false,false},lava={false,false,false},}G.CHIP_R={least=18,most=32,per=6}G.CRATER_R=54
G.BREACH_R=64
G.CELL_DEEP=384
local function O(x,y,z,axis)
local c=G.CELL
local cx,cy,cz=c,c,c
if axis==1 then cx=G.CELL_DEEP elseif axis==2 then cy=G.CELL_DEEP elseif axis==3 then cz=G.CELL_DEEP end
return((axis or 0)<<60)|((math.floor(x/cx)+0x8000)<<40)|((math.floor(y/cy)+0x8000)<<20)|(math.floor(z/cz)+0x8000)end
local function bj(L,x,y,z,axis)L.cells=L.cells or{}
local k=O(x,y,z,axis)
local ao=L.cells[k]if ao==nil and axis~=nil and axis>0 then
local c=G.CELL
local ox,oy,oz=axis==1 and c or 0,axis==2 and c or 0,axis==3 and c or 0
ao=L.cells[O(x-ox,y-oy,z-oz,axis)]or L.cells[O(x+ox,y+oy,z+oz,axis)]if ao~=nil then return ao end
end
if ao==nil then
if(L.cellCount or 0)>=G.CELLS_MAX then G.sweep_cells(L)end
ao={v=0,stage=0,chips=0,sx=0,sy=0,sz=0,w=0}L.cells[k]=ao
L.cellCount=(L.cellCount or 0)+1
end
return ao
end
G.CELLS_MAX=2048
function G.sweep_cells(L)if L.cells==nil then return 0 end
local n,a8=0,0
for k,a9 in pairs(L.cells)do
if a9.stage==0 and a9.chips==0 and not a9.done then
L.cells[k]=nil
a8=a8+1
else
n=n+1
end
end
L.cellCount=n
return a8
end
local function ah(x,y,z,r,flags,bt)return{op="cut",shape=0,x=T.round(x),y=T.round(y),z=T.round(z),r=T.round(r),hx=0,hy=0,hz=0,yaw=0,brush=0,flags=flags,debris=bt or 0}end
function G.bullet_events(key,ap,b8,ba,aq)
local list={aK("bullet",ap.x,ap.y,ap.z,30,1800)}
local P=G.BULLET_STAGES[ba]or G.BULLET_STAGES.plain
local power=T.clamp((ap.p or 16)/16,0.05,16)
local L=T.net~=nil and T.net.log_of~=nil and T.net.log_of(key)or nil
if L==nil then return list end
local axis=((ap.kind or 0)//128)%4
local N=bj(L,ap.x,ap.y,ap.z,axis)if N.done then return list end
N.v=N.v+power
N.sx,N.sy,N.sz,N.w=N.sx+ap.x*power,N.sy+ap.y*power,N.sz+ap.z*power,N.w+power
local bb=T.opsx.FLAG_SNAP
local walls=b8.wallsOnly and 32 or 0
local want=N.stage
if b8.breach and P[3]and N.v>=P[3]then want=3
elseif b8.bulletCrater and P[2]and N.v>=P[2]then want=math.max(want,2)end
if want>N.stage then
if aq~=nil and not aq()then return list end
local mx,my,bJ=N.sx/N.w,N.sy/N.w,N.sz/N.w
if want==3 then
list[#list+1]=ah(mx,my,bJ,G.BREACH_R,1|2|4|bb|walls,8)
local c=G.CELL
for _,o in ipairs({{c,0,0},{-c,0,0},{0,c,0},{0,-c,0},{0,0,c},{0,0,-c}})do
local near=L.cells[O(ap.x+o[1],ap.y+o[2],ap.z+o[3],axis)]if near~=nil and not near.done then near.v=near.v+P[3]*0.25 end
end
else
list[#list+1]=ah(mx,my,bJ,G.CRATER_R,1|2|bb|walls,4)end
N.stage=want
if want==3 or not(b8.breach and P[3])then N.done=true end
return list
end
if(b8.bullet or 0)>0 and P[1]and N.stage<2 and N.chips<G.CHIPS
and N.v>=P[1]*(N.chips+1)then
if aq==nil or aq()then
N.chips=N.chips+1
N.stage=math.max(N.stage,1)
local r=T.clamp(G.CHIP_R.least+G.CHIP_R.per*power,G.CHIP_R.least,G.CHIP_R.most)list[#list+1]=ah(ap.x,ap.y,ap.z,r,2|8|bb|walls,0)end
end
return list
end
G.HEAVY_KIND=3
G.HEAVY={STAGES=3,DEEPEN=0.85,COL_MAX=40,CELLS_MAX=1024,R_LEAST=24,R_MOST=120,}
function G.heavy_col_count(L)if L.dentCol~=nil then return L.dentCol end
local n=0
local cl=T.opsx
for q=1,L.top or 0 do
local bu=L.ev[q]if bu~=nil and bu.op=="cut"and(bu.flags or 0)&cl.FLAG_SMOOTH~=0
and(bu.flags or 0)&cl.FLAG_PICTURE==0 and(bu.r or 0)>=cl.COL_MIN_R then n=n+1 end
end
L.dentCol=n
return n
end
function G.heavy_events(key,ax)
local L=T.net~=nil and T.net.log_of~=nil and T.net.log_of(key)or nil
if L==nil then return{}end
local H,b9=G.HEAVY,T.opsx
local axis=((ax.kind or 0)//128)%4
L.dents=L.dents or{}
local k=O(ax.x,ax.y,ax.z,axis)
local aa=L.dents[k]if aa==nil and axis>0 then
local c=G.CELL
local ca,cb,cc=axis==1 and c or 0,axis==2 and c or 0,axis==3 and c or 0
local k2=O(ax.x+ca,ax.y+cb,ax.z+cc,axis)aa=L.dents[k2]if aa==nil then
k2=O(ax.x-ca,ax.y-cb,ax.z-cc,axis)aa=L.dents[k2]end
end
if aa==nil then
if(L.dentCells or 0)>=H.CELLS_MAX then
local n=0
for b_,c2 in pairs(L.dents)do
if c2.n>=H.STAGES then L.dents[b_]=nil else n=n+1 end
end
L.dentCells=n
if n>=H.CELLS_MAX then return{}end
end
aa={n=0}L.dents[k]=aa
L.dentCells=(L.dentCells or 0)+1
end
if aa.n>=H.STAGES then return{}end
aa.n=aa.n+1
local r=T.clamp(ax.r or 50,H.R_LEAST,H.R_MOST)*H.DEEPEN^(aa.n-1)r=math.max(H.R_LEAST,T.round(r))if axis==2 then r=math.max(r,b9.COL_MIN_R)end
local flags=b9.FLAG_SNAP|b9.FLAG_SMOOTH|(axis~=2 and 32 or 0)if r>=b9.COL_MIN_R then
if G.heavy_col_count(L)<H.COL_MAX then
L.dentCol=L.dentCol+1
elseif axis==2 then
aa.n=H.STAGES
return{}else
flags=flags|b9.FLAG_PICTURE
end
end
return{ah(ax.x,ax.y,ax.z,r,flags,0)}end
function G.preset_blast(key,ai,aC)if((ai.kind or 0)%8)==G.HEAVY_KIND then return G.heavy_events(key,ai)end
if type(key)=="string"and string.sub(key,1,2)=="w|"and not(T.blastFilter~=nil and G.parts_open())then
if G.impact_level(key)<=0 or((ai.kind or 0)%8)~=2 then return nil end
return G.bullet_events(key,ai,G.DESTRUCT[1],G.MATERIALS[(((ai.kind or 0)//8)%16)+1]or"plain",aC)end
local bw=G.destruct_stop(G.destruct_level())if bw==nil then return nil end
local power=(ai.p or 16)/16
local r=ai.r or 300
local kind=(ai.kind or 0)%8
local aL=G.MATERIALS[(((ai.kind or 0)//8)%16)+1]or"plain"
local bx=T.opsx.FLAG_SNAP
local walls=bw.wallsOnly and 32 or 0
local a0=T.blastFilter
if a0~=nil and G.parts_open()then
local ok,own=pcall(a0,key,ai,{P=G.PARTS_STOP,material=aL,shaping=aC,kind=kind,bullet_events=G.bullet_events,decal=aK})if ok and type(own)=="table"then return own end
end
if kind==2 then return G.bullet_events(key,ai,bw,aL,aC)end
local list={}if kind==1 then
if bw.pound>0 then list[#list+1]=ah(ai.x,ai.y,ai.z,bw.pound,1|2|bx,3)end
return list
end
if bw.damage>0 then
list[#list+1]={op="damage",x=ai.x,y=ai.y,z=ai.z,r=T.clamp(T.round(r*1.1),8,800),p=T.clamp(T.round(16*bw.damage*power),0,4095),flags=walls|((bw.through and power>=1.5)and 64 or 0)}end
if bw.crater>0 then
local cr=T.clamp(T.round(r*bw.crater*math.sqrt(math.max(0.25,power))),40,J.R_MAX)list[#list+1]=ah(ai.x,ai.y,ai.z,cr,1|2|bx,bw.debris)end
return list
end
G.pendingBlasts=G.pendingBlasts or{}G.BLAST_BEHAVIORS={"id_bhvExplosion","id_bhvBowserBombExplosion"}
function G.is_blast_object(o)if o==nil or o.behavior==nil or type(get_id_from_behavior)~="function"then return false end
local ok,id=pcall(get_id_from_behavior,o.behavior)if not ok or id==nil then return false end
for _,name in ipairs(G.BLAST_BEHAVIORS)do
local want=rawget(_G,name)if want~=nil and id==want then return true end
end
return false
end
function G.on_set_model(o,b0,bg)if bg==nil or E_MODEL_EXPLOSION==nil or bg~=E_MODEL_EXPLOSION then return end
if not G.parts_open()then return end
if not G.is_blast_object(o)then return end
if#G.pendingBlasts<16 then G.pendingBlasts[#G.pendingBlasts+1]={o=o,at=T.frame}end
end
local function aP(A)if#G.pendingBlasts>0 then
local list=G.pendingBlasts
G.pendingBlasts={}for _,b in ipairs(list)do
local o=b.o
if o~=nil and not T.col.is_dead(o)then
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
if ag(x,y,z,2500)then
local s=o.header.gfx.scale
local scale=s~=nil and math.max(s.x,s.y,s.z)or 1
J.on_blast(x,y,z,T.clamp(250*scale,120,1400),T.clamp(scale,0.5,4),{kind=0})end
end
end
end
end
local function a1(i)
local np,me=gNetworkPlayers[i],gNetworkPlayers[0]return np~=nil and me~=nil and np.connected and np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex
end
function G.marks_tick()if gMarioStates==nil or gNetworkPlayers==nil then return end
local aF=OF.boardride
if aF~=nil and type(aF.on_board)=="function"and aF.GRIND~=nil
and id_bhvSparkleSpawn~=nil and OF.slots~=nil then
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.action==aF.GRIND and a1(i)and T.frame%3==i%3
and G.near_me(m.pos.x,m.pos.y,m.pos.z,3000)then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES,m.pos.x,m.pos.y+5,m.pos.z,nil)end
end
end
end
local function aM()if T.frame%600~=0 then return end
for key,p in pairs(G.paths)do
if T.frame-(p.at or 0)>600 then G.paths[key]=nil end
end
end
T.add_ticker("fx",function(A)aM()aP(A)if A==nil then return end
G.marks_tick()G.decal_tick(A)aZ(A)end)T.add_restorer("fx",function(A)
local n=0
if A~=nil and A.rings~=nil then
for _,cm in pairs(A.rings)do
T.page_free(cm.dl);T.page_free(cm.vtx)n=n+1
end
A.rings={}end
G.fades,G.paths,G.pendingBlasts={},{},{}return n
end)
function G.stats(A)
local aN=0
if A~=nil and A.rings~=nil then
for _,co in pairs(A.rings)do for _ in pairs(co.live)do aN=aN+1 end end
end
return{decals=aN,debris=#G.debris,destruct=G.destruct_level()}end
if hook_event~=nil and HOOK_OBJECT_SET_MODEL~=nil then
hook_event(HOOK_OBJECT_SET_MODEL,G.on_set_model)end
for _,name in ipairs({"decal","decal_path","decal_clear","sample_at"})do
J[name]=G[name]end
function J.fx_ready()return true
end
