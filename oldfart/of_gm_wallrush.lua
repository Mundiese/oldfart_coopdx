OF=OF or{}
OF.ring=OF.ring or{}
local K={
LANES=16,LANE=200,LEN=3600,ROW=200,THICK=100,
LIFT=900,CEIL=560,START_S=900,FRONT_STOP=160,
BODY=25,FORGIVE=15,TALL=160,SHORT=100,
OUT_DROP=260,STAND_LIFT=40,FPS=30,
FIRST_HOLD=4.0,
BREATH=0.8,
V0=14,DV=2,V_CAP=36,
PACE=2.6,PACE_STEP=0.12,
PORTAL_LEAD=1.0,HOT=0.4,
WAVES=90,MOST_IN_WAVE=6,
LJ_WINDOW=8,
RUN=32,AIR_KEEP=0.8,GRAVITY=4,JUMP_VY=42,JUMP_LIFT=0.25,
LJ_VY=30,LJ_GRAVITY=2,LJ_FWD=48,
PLACE_GRACE=1.0,
LIGHT={175,170,215},
FADE_FRAMES=15,FADE_STEPS=16,
FADE_MARK=0x77,
CEIL_STEP=600,PANE_RGB=0x4c62d8,
GLASS_GEO="of_glass_pane_geo",GLASS_W=511,GLASS_D=307,GLASS_Y=0.25,
MESH="breakable_box_seg8_collision_08012D70",
BELT="blkdiamondplate",BELT_RGB=0x5866a8,
PILLAR="blkobsidian",
}
K.WIDE=K.LANES*K.LANE
K.SLOTS=K.LEN//K.ROW+2
K.TYPES={
hurdle={depth=60,lo=0,hi=140,colour="amber",rgb=0xffb020,slug="blkhazardstripes",
word="Jump",react=0.55,recover=0.5,from=1},
bar={depth=80,lo=120,hi=K.CEIL,colour="pink",rgb=0xff3cc8,slug="blkglassblock",
word="Duck",react=0.6,recover=0.35,from=1},
gap={colour="cyan",word="Long jump",react=1.0,recover=0.9,from=2},
slot={depth=80,lo=0,hi=360,colour="green",rgb=0x3cff5a,slug="blkglassblock",
word="High slot",react=0.8,recover=0.7,from=3},
}
K.ORDER={"hurdle","bar","gap","slot"}
K.COLOUR_IX={cyan=1,pink=2,amber=3,green=4,white=5,red=6,blue=7}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local aW=ACT_FREEFALL or 0x0100088C
local aA=GRAPH_RENDER_INVISIBLE or 0x10
local bd=ACT_FLAG_SHORT_HITBOX or 0x8000
local bl=(ACT_FLAG_DIVING or 0x80000)|(ACT_FLAG_BUTT_OR_STOMACH_SLIDE or 0x40000)
local ay="out"
local S={
built=nil,noBlock=false,noRoom=false,told=false,
groups={},rows={},
placed=false,lane=nil,cleared=0,heard={},pushed=false,
plan=nil,planKey=nil,cursor=1,scrolls={},spec=nil,strips={},
fadeFrom={},fading={},fadeNow=nil,fadeRoots={},fadeMarked={},fadeWraps={},fadeStash={},
fadeN=0,geoCalls=0,
}
local function J(n)
return math.min(K.V_CAP,K.V0+K.DV*(math.max(1,n)-1))
end
local function aO(n)
return math.max(0,K.PACE-K.PACE_STEP*(math.max(1,n)-1))
end
local function aP(n)
return math.min(K.MOST_IN_WAVE,3+(math.max(1,n)-1)//2)
end
local function ae(v)
local vy=K.JUMP_VY+K.JUMP_LIFT*K.RUN
return(2*vy/K.GRAVITY+1)*(K.RUN*K.AIR_KEEP+v)
end
local function ag(v,b4)
return(2*K.LJ_VY/K.LJ_GRAVITY+1-(b4 or 0))*(K.LJ_FWD+v)
end
local function aB(v)
local lo=math.floor(ae(v)/K.ROW+1)*K.ROW
local hi=math.floor(ag(v,K.LJ_WINDOW)/K.ROW)*K.ROW
local cG=K.ROW*math.floor((ae(v)+ag(v,K.LJ_WINDOW))/2/K.ROW+0.5)
return math.max(lo,math.min(hi,cG))
end
local function ai(b5,v)
return(b5+2*K.BODY)/(v*K.FPS)
end
local function R(bR,b6,kind,v)
if bR==nil then return K.TYPES[kind].react end
return ai(b6,v)+K.TYPES[bR].recover+K.TYPES[kind].react
end
local function ck(b7)
return(b7*1103515245+12345)%2147483648
end
local function N(cV,t)
local bB=cV.segs[1]
for i=#cV.segs,1,-1 do
if cV.segs[i].t0<=t then bB=cV.segs[i]break end
end
return bB.b0+bB.v*K.FPS*(t-bB.t0)
end
local function X(cW,b)
local bC=cW.segs[1]
for i=#cW.segs,1,-1 do
if cW.segs[i].b0<=b then bC=cW.segs[i]break end
end
return bC.t0+(b-bC.b0)/(bC.v*K.FPS)
end
local function cl(n,aS,aa)
local aT,out={},{}
for _,k in ipairs(K.ORDER)do
if K.TYPES[k].from<=n then aT[#aT+1]=k end
end
for i=1,aP(n)do
local kind
if n==1 and i==1 then
kind="hurdle"
else
repeat
aS=ck(aS)
kind=aT[(aS//65536)%#aT+1]
local h=#aa
until not(h>=2 and aa[h]==kind and aa[h-1]==kind)
end
aa[#aa+1]=kind
out[#out+1]=kind
end
return out,aS
end
local function aQ(seed)
local bx={seed=seed,segs={{t0=0,b0=0,v=J(1)}},obs={},waves={}}
local bD=(math.floor(seed)*104729+7919)%2147483648
local bK={}
local G=nil
for n=1,K.WAVES do
local v=J(n)
local W=0
if n>1 then
W=X(bx,G.b+G.depth+K.START_S+K.BODY)
bx.segs[#bx.segs+1]={t0=W,b0=N(bx,W),v=v}
end
local bE
bE,bD=cl(n,bD,bK)
bx.waves[n]={W=W,v=v,first=#bx.obs+1}
for i,kind in ipairs(bE)do
local cm
if G==nil then
cm=K.FIRST_HOLD
elseif i==1 then
cm=math.max(W+K.BREATH,G.T+R(G.kind,G.depth,kind,v))
else
cm=G.T+math.max(aO(n),R(G.kind,G.depth,kind,v))
end
local b8=kind=="gap"and aB(v)or K.TYPES[kind].depth
local b=N(bx,cm)
if G~=nil then
local least=G.b+R(G.kind,G.depth,kind,v)*v*K.FPS
if b<least then
b=least
cm=X(bx,b)
end
end
if kind=="gap"then
b=K.ROW*math.ceil(b/K.ROW-1e-9)
cm=X(bx,b)
end
G={k=#bx.obs+1,kind=kind,depth=b8,T=cm,b=b,wave=n,v=v}
bx.obs[#bx.obs+1]=G
end
bx.waves[n].last=#bx.obs
end
return bx
end
local function aq()
local seed=OF.gamemodes.round_seed()or 0
if S.planKey~=seed or S.plan==nil then
S.plan,S.planKey,S.cursor=aQ(seed),seed,1
end
return S.plan
end
local function aU()
local cY=OF.gamemodes
if OF.util.asks(cY,"hazard_time")then return cY.hazard_time()end
return cY.since_start()
end
local function aK(c9,t)
local n=1
for i=2,#c9.waves do
if c9.waves[i].W<=t then n=i else break end
end
return n
end
local function ab(o,B)return K.START_S+o.b-B end
local function aC(da,j)
local b=j*K.ROW
for k=S.cursor,#da.obs do
local o=da.obs[k]
if o.b>b then return false end
if o.kind=="gap"and b>=o.b and b<o.b+o.depth then return true end
end
return false
end
local function a9(cZ,B)
if S.cursor>1 and ab(cZ.obs[S.cursor],B)>K.LEN then S.cursor=1 end
while S.cursor<#cZ.obs do
local o=cZ.obs[S.cursor]
if ab(o,B)+o.depth>-2*K.ROW then break end
S.cursor=S.cursor+1
end
end
local function aj(at)return at.y+K.LIFT end
local function O(at)return at.z-K.LEN/2 end
local function bn(at,cn)return at.x-K.WIDE/2+(cn+0.5)*K.LANE end
local function bL()
local cH=gNetworkPlayers[0]
if cH==nil then return K.LANES//2 end
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(OF.ring.ROLE_IN or"in"))do
local p=gNetworkPlayers[entry.localIndex]
if p~=nil then list[#list+1]=p.globalIndex end
end
table.sort(list)
local bS=0
for i,g in ipairs(list)do
if g==cH.globalIndex then bS=i-1 end
end
local n=math.max(1,math.min(K.LANES,#list))
return math.max(0,math.min(K.LANES-1,(K.LANES-n)//2+bS))
end
local function kit()return OF.neonkit end
local function aX(geo)
return OF.util.asks(kit(),"model")and kit().model(geo)or nil
end
local function a7(aD)
if not OF.util.asks(kit(),"strip_geo")then return nil end
local id=aX(kit().strip_geo(aD))
if id~=nil and not S.scrolls[aD]and OF.util.asks(OF.texscroll,"own")then
OF.texscroll.own(kit().strip_list(aD),kit().STRIP_PACE or 2,0,"wallrush")
S.scrolls[aD]=true
end
return id
end
local function block_model(co)
return OF.util.asks(OF.mgkit,"block_model")and OF.mgkit.block_model(co)or nil
end
local function a8()
local id=OF.spawner~=nil and OF.spawner.SHAPE_MODEL_ID or nil
if id==nil then
id=OF.util.optional("smlua_model_util_get_id",nil,(OF.stretch and OF.stretch.SHAPE_MODEL)or"of_shape_geo")
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
local function aY(slug,w,h,d)
if not OF.util.asks(OF.spawner,"block_index")or not OF.util.asks(OF.stretch,"shape_encode")then return nil end
local tex=OF.spawner.block_index(slug)
if tex==nil then return nil end
return OF.stretch.shape_encode(0,tex,w,h,d)
end
local T={}
local function aZ(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function aE(o,hide)
local aL=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aL==nil then return end
local has=OF.util.has_flag(aL.flags or 0,aA)
if hide and not has then aL.flags=(aL.flags or 0)+aA end
if not hide and has then aL.flags=aL.flags-aA end
end
local function b9(o,model,ci)
if o==nil or ci==nil or not OF.util.asks(OF.retint,"forge_painter")then return end
local key=OF.retint.forge_painter(o,model,ci,true)
if key~=nil and OF.util.asks(OF.retint,"paint")then OF.retint.paint(o,key,true)end
end
local function group(name)
local g=S.groups[name]
if g==nil then
g={objs={},ids={},models={},used={}}
S.groups[name]=g
end
return g
end
local function put(name,ak,id,spec,x,y,z,yaw,ca,cb,c_,c0,c1)
if spec==nil or spec.model==nil then return nil end
local g=group(name)
local o=g.objs[ak]
local jump=g.ids[ak]~=id
if aZ(o)then
local bhv=(OF.mgkit~=nil and OF.mgkit.PROP_BHV)or id_bhvStaticObject
o=OF.slots.spawn_non_sync(bhv,spec.model,x,y,z,function(n)
n.oOpacity=255
n.oDrawingDistance=30000
if spec.params~=nil then n.oBehParams=spec.params end
end)
g.objs[ak],g.models[ak]=o,spec.model
if o==nil then return nil end
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
if spec.rgb~=nil then b9(o,spec.model,spec.rgb)end
jump=true
elseif g.models[ak]~=spec.model then
OF.slots.set_model(o,spec.model)
g.models[ak]=spec.model
end
g.ids[ak]=id
g.used[ak]=true
aE(o,spec.hidden==true)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw or 0,ca or 0,cb or 0
o.oMoveAngleYaw=yaw or 0
o.oVelX,o.oVelY,o.oVelZ=0,0,0
OF.util.optional("obj_scale_xyz",nil,o,c_ or 1,c0 or 1,c1 or 1)
if spec.mesh~=nil then
o.collisionData=spec.mesh
o.oCollisionDistance=spec.reach or 2400
else
o.collisionData=nil
end
if jump then OF.util.skip_interpolation(o)end
if S.fadeNow~=nil and not spec.hidden then
S.fading[o._pointer or o]=S.fadeNow
T.hook_model(o)
end
return o
end
local function sweep(name)
local g=group(name)
for bT,o in pairs(g.objs)do
if not g.used[bT]and not aZ(o)then
aE(o,true)
o.collisionData=nil
g.ids[bT]=nil
end
end
g.used={}
end
local function bU(name)
local g=S.groups[name]
if g==nil then return end
for cp,o in pairs(g.objs)do
if not aZ(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
g.objs[cp]=nil
end
S.groups[name]=nil
end
local function bf()
if S.spec~=nil then return S.spec end
local data=_G["gGlobalObjectCollisionData"]
local mesh=data~=nil and data[K.MESH]or nil
local cc=block_model(K.BELT)or E_MODEL_BREAKABLE_BOX
local shape=a8()
local cells=K.WIDE//200
local function a_(slug,w,h,d,cj)
local params=shape~=nil and aY(slug,w,h,d)or nil
if params~=nil then return{model=shape,params=params,rgb=cj,cells={w,h,d}}end
local m=block_model(slug)or E_MODEL_BREAKABLE_BOX
if m==nil then return nil end
return{model=m,rgb=cj,cells=nil}
end
S.spec={
mesh=mesh,
collider={model=cc,mesh=mesh,hidden=true},
row=a_(K.BELT,cells,1,1,K.BELT_RGB),
pillar=a_(K.PILLAR,1,3,1,nil),
hurdle=a_(K.TYPES.hurdle.slug,cells,1,1,K.TYPES.hurdle.rgb),
bar=a_(K.TYPES.bar.slug,cells,3,1,K.TYPES.bar.rgb),
slot=a_(K.TYPES.slot.slug,cells,2,1,K.TYPES.slot.rgb),
glass={model=aX(K.GLASS_GEO),rgb=K.PANE_RGB},
}
return S.spec
end
local function az(spec,w,h,d)
local c=spec.cells
if c==nil then return w/200,h/200,d/200 end
return w/(c[1]*200),h/(c[2]*200),d/(c[3]*200)
end
local function strip(name,cq,id,aF,x,y,z,cI,bF,bM)
local model=a7(aF)
if model==nil then return end
local yaw,bg,bh
if bM then
yaw,bg,bh=bF=="z"and 0x4000 or 0,0,0
else
yaw,bg,bh=0,0x4000,bF=="z"and 0x4000 or 0
end
local spec=S.strips[aF]
if spec==nil or spec.model~=model then
spec={model=model}
S.strips[aF]=spec
end
put(name,cq,id*8+(K.COLOUR_IX[aF]or 0),spec,x,y,z,yaw,bg,bh,cI/400,1,1)
end
local function across(name,base,id,bV,at,s,y,bN)
local n=math.ceil(K.WIDE/800)
for i=0,n-1 do
local x=at.x-K.WIDE/2+(i+0.5)*K.WIDE/n
strip(name,base+i,id,bV,x,y,O(at)+s,K.WIDE/n,"x",bN)
end
end
local function build(at)
local key=table.concat({at.level or 0,at.area or 0,math.floor(at.x+0.5),
math.floor(at.y+0.5),math.floor(at.z+0.5)},":")
if S.built==key then return true end
local sp=bf()
if sp.row==nil or sp.mesh==nil or sp.collider.model==nil then
S.noBlock=true
return false
end
local y0,z0=aj(at),O(at)
local zc=z0+K.LEN/2
for i=0,K.LANES do
local x=at.x-K.WIDE/2+i*K.LANE
if sp.glass.model~=nil then
put("walls",i,"w"..i,sp.glass,x,y0+K.CEIL/2,zc,0,0,0x4000,
K.CEIL/K.GLASS_W,K.GLASS_Y,K.LEN/K.GLASS_D)
end
strip("walls",100+i,2,(i==0 or i==K.LANES)and"cyan"or"blue",x,y0+3,zc,K.LEN,"z")
put("wallcol",i,"c"..i,sp.collider,x,y0,zc,0,0,0,20/200,K.CEIL/200,K.LEN/200)
end
sweep("walls")
sweep("wallcol")
local rows=math.floor(K.LEN/K.CEIL_STEP)
for r=1,rows do
across("ceiling",40+r*4,3,"blue",at,r*K.CEIL_STEP-K.CEIL_STEP/2,y0+K.CEIL)
end
local n=math.ceil(K.LEN/800)
for bW=0,1 do
local x=at.x+(bW==0 and-1 or 1)*K.WIDE/2
for i=0,n-1 do
strip("ceiling",10+bW*n+i,1,"cyan",x,y0+K.CEIL-10,z0+(i+0.5)*K.LEN/n,K.LEN/n,"z",true)
end
end
sweep("ceiling")
across("rear",0,1,"red",at,0,y0+3)
sweep("rear")
if sp.pillar~=nil then
local sx,sy,sz=az(sp.pillar,200,K.CEIL+200,200)
put("portal",0,"p0",sp.pillar,at.x-K.WIDE/2-100,y0-200,z0+K.LEN,0,0,0,sx,sy,sz)
put("portal",1,"p1",sp.pillar,at.x+K.WIDE/2+100,y0-200,z0+K.LEN,0,0,0,sx,sy,sz)
end
sweep("portal")
S.built=key
return true
end
local function bo(at,de,B)
local cr=bf()
local cJ,z0=aj(at),O(at)
local first=math.ceil((B-K.START_S-K.ROW)/K.ROW+1e-6)
local cs=math.floor((B+K.LEN-K.START_S)/K.ROW-1e-6)
local cK,cL,cM=az(cr.row,K.WIDE,K.THICK,K.ROW)
local cN,cO,cP=K.WIDE/200,K.THICK/200,K.ROW/200
for j=first,cs do
local s=K.START_S+j*K.ROW-B+K.ROW/2
local bX=j%K.SLOTS
local ct=aC(de,j)
if not ct then
put("belt",bX,j,cr.row,at.x,cJ-K.THICK,z0+s,0,0,0,cK,cL,cM)
put("beltcol",bX,j,cr.collider,at.x,cJ-K.THICK,z0+s,0,0,0,cN,cO,cP)
end
end
sweep("belt")
sweep("beltcol")
end
local function a0(df,o,s,t)
local b=o.b+K.START_S-s
return X(df,b)-t
end
local function bp(o,c2,mine)
return o.kind~="gap"and c2+(o.depth or 0)<mine-K.BODY
end
OF.gm_wallrush_passed=bp
local function aG(frames)
if frames<=0 then return 1 end
if frames>=K.FADE_FRAMES then return 0 end
local k=1-frames/K.FADE_FRAMES
return k*k*(3-2*k)
end
OF.gm_wallrush_fade_alpha=aG
local function aR(a)
if a<=0 then return nil end
return math.max(1,math.min(K.FADE_STEPS,math.ceil(a*K.FADE_STEPS)))
end
OF.gm_wallrush_fade_step=aR
local function bq()
return OF.util.optional("get_global_timer",0)or 0
end
local function aM(at,cX,B,t,mine)
local c3=bf()
local bO,z0=aj(at),O(at)
local ad=nil
local now=bq()
if next(S.fading)~=nil then S.fading={}end
for k=S.cursor,#cX.obs do
local o=cX.obs[k]
local s0=ab(o,B)
if s0>K.LEN then
ad=ad or o
break
end
local cF=K.TYPES[o.kind]
local d=a0(cX,o,mine,t)
local hot=d<=K.HOT and d>-ai(o.depth,o.v)
local aH=hot and"white"or cF.colour
local a1=k%8
if o.kind=="gap"then
across("glow",a1*8,k*4,aH,at,s0,bO+3)
across("glow",64+a1*8,k*4+1,aH,at,s0+o.depth,bO+3)
else
local spec=c3[o.kind]
local h=cF.hi-cF.lo
local from=S.fadeFrom[k]
if from==nil and bp(o,s0,mine)then
from=now
S.fadeFrom[k]=from
end
local step=from~=nil and aR(aG(now-from))or nil
local bi=from==nil or step~=nil
S.fadeNow=from~=nil and step or nil
if spec~=nil and bi then
local c4,c5,c6=az(spec,K.WIDE,h,o.depth)
put(o.kind,a1,k,spec,at.x,bO+cF.lo,z0+s0+o.depth/2,0,0,0,c4,c5,c6)
end
if bi and o.kind=="bar"then
across("glow",a1*8,k*4+2,aH,at,s0-3,bO+cF.lo+6,true)
elseif bi then
across("glow",a1*8,k*4+2,aH,at,s0+o.depth/2,bO+cF.hi+3)
end
S.fadeNow=nil
end
end
for k in pairs(S.fadeFrom)do
if k<S.cursor then S.fadeFrom[k]=nil end
end
for _,kind in ipairs({"hurdle","bar","slot"})do sweep(kind)end
sweep("glow")
local br="white"
if ad~=nil and a0(cX,ad,K.LEN,t)<=K.PORTAL_LEAD then
br=K.TYPES[ad.kind].colour
end
across("lintel",0,1,br,at,K.LEN,bO+K.CEIL-10,true)
sweep("lintel")
end
function T.hook_model(o)
local F=OF.forge
local root=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil or F==nil or F.GN_HAS_DISPLAY_LIST==nil then return end
local key=root._pointer or root
if S.fadeRoots[key]then return end
S.fadeRoots[key]=true
local aV,guard={root},0
while#aV>0 and guard<256 do
guard=guard+1
local a2=table.remove(aV)
if F.GN_HAS_DISPLAY_LIST[a2.type or-1]and(a2.hookProcess or 0)==0 then
a2.hookProcess=K.FADE_MARK
S.fadeMarked[#S.fadeMarked+1]=a2
end
local first=a2.children
local child,n=first,0
while child~=nil and n<64 do
aV[#aV+1]=child
child=child.next
n=n+1
if child==first then break end
end
end
end
function T.wrapper(cd,kind,bY,step)
local F=OF.forge
local al=S.fadeWraps[cd]
if al==nil then
al={}
S.fadeWraps[cd]=al
end
local key=kind..(bY and"+env"or"")..step
local w=al[key]
if w==false then return nil end
if w~=nil then return w end
if gfx_create==nil or gfx_get_command==nil or gfx_set_command==nil or F==nil
or F.ghost_pass==nil or F.GHOST_RENDER==nil then
al[key]=false
return nil
end
local RM=F.GHOST_RENDER
local bG=math.floor(127*step/K.FADE_STEPS+0.5)
local am={}
if kind=="decal"then
F.ghost_pass(am,cd,bG,RM.decal1,RM.decal2,bY)
else
F.ghost_pass(am,cd,bG,RM.xlu1,RM.xlu2,bY)
end
am[#am+1]={"gsSPClearGeometryMode(G_FRESNEL_ALPHA_EXT)"}
am[#am+1]={"gsSPEndDisplayList()"}
S.fadeN=S.fadeN+1
local ok,g=pcall(gfx_create,"of_wr_fade_"..S.fadeN,#am)
if not ok or g==nil then
al[key]=false
return nil
end
for i,c in ipairs(am)do
local bZ=gfx_get_command(g,i-1)
if bZ==nil or not pcall(gfx_set_command,bZ,table.unpack(c))then
if gfx_delete~=nil then pcall(gfx_delete,g)end
al[key]=false
return nil
end
end
al[key]=g
return g
end
function T.drop()
if#S.fadeMarked==0 and next(S.fadeWraps)==nil and next(S.fading)==nil and next(S.fadeRoots)==nil then
return
end
for _,b_ in ipairs(S.fadeMarked)do
if b_.hookProcess==K.FADE_MARK then b_.hookProcess=0 end
end
for _,cu in pairs(S.fadeWraps)do
for _,g in pairs(cu)do
if g~=false and gfx_delete~=nil then pcall(gfx_delete,g)end
end
end
S.fading,S.fadeNow,S.fadeRoots,S.fadeMarked,S.fadeWraps={},nil,{},{},{}
end
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
OF.gamemodes.hook("wallrush",HOOK_BEFORE_GEO_PROCESS,function(P)
S.geoCalls=S.geoCalls+1
if P==nil or next(S.fading)==nil or geo_get_current_object==nil or cast_graph_node==nil then return end
local F=OF.forge
local bH=geo_get_current_object()
local step=bH~=nil and S.fading[bH._pointer or bH]or nil
if step==nil or F==nil or S.fadeStash[P]~=nil or not F.GN_HAS_DISPLAY_LIST[P.type or-1]then
return
end
local St=OF.stretch
local shape=St~=nil and St.geo_wrap_first~=nil and St.geo_wrap_first(P)
local a3=cast_graph_node(P)
local own=a3~=nil and a3.displayList or nil
local RT=OF.retint
local dl=own
if own~=nil and RT~=nil and RT.painted_list~=nil then dl=RT.painted_list(P,a3,bH,own)end
local kind=F.GHOST_CLASS[(P.flags>>8)&0xFF]or"solid"
local cQ=dl~=nil and F.ghost_env_alpha~=nil and F.ghost_env_alpha(dl)or false
local w=dl~=nil and T.wrapper(dl,kind,cQ,step)or nil
if w==nil then
if shape then St.geo_unhold(P)end
return
end
S.fadeStash[P]={a3,own,P.flags,shape}
a3.displayList=w
P.flags=(P.flags&0xFF)|(F.GHOST_LAYER[kind]<<8)
end,nil,{busyOf={S,"fading"}})
OF.gamemodes.hook("wallrush",HOOK_ON_GEO_PROCESS,function(a4)
local s=a4~=nil and S.fadeStash[a4]or nil
if s==nil then return end
s[1].displayList=s[2]
a4.flags=s[3]
if s[4]then OF.stretch.geo_unhold(a4)end
S.fadeStash[a4]=nil
end,nil,{busyOf={S,"fadeStash"}})
end
function OF.gm_wallrush_obstacle_view(k)
local db=S.plan
local o=db~=nil and db.obs[k]or nil
local g=o~=nil and S.groups[o.kind]or nil
local ba=g~=nil and g.objs[k%8]or nil
if ba==nil or aZ(ba)or g.ids[k%8]~=k then return false,nil,nil end
local cv=ba.header.gfx.node
local ce=not OF.util.has_flag(cv.flags or 0,aA)
return ce,S.fading[ba._pointer or ba],ba.oPosZ
end
function OF.gm_wallrush_fade_debug()
local bz,steps=0,{}
for _,st in pairs(S.fading)do
bz=bz+1
steps[#steps+1]=st
end
local from={}
for k,f in pairs(S.fadeFrom)do from[#from+1]=k.."@"..f end
table.sort(from)
local bj=0
for _,cw in pairs(S.fadeWraps)do for _,g in pairs(cw)do if g then bj=bj+1 end end end
return bz,steps,from,bj,#S.fadeMarked,S.fadeN,S.geoCalls
end
local function ao()
S.groups,S.scrolls,S.spec,S.strips={},{},nil,{}
S.built=nil
T.drop()
end
local function U()
for name in pairs(S.groups)do bU(name)end
if OF.util.asks(OF.texscroll,"own_release")then OF.texscroll.own_release("wallrush")end
if OF.util.asks(OF.neonkit,"light_off")then OF.neonkit.light_off("wallrush")end
ao()
end
OF.gamemodes.hook("wallrush",HOOK_ON_LEVEL_INIT,ao)
function OF.gm_wallrush_forget()
S.plan,S.planKey,S.cursor=nil,nil,1
S.fadeFrom={}
end
local function a5()
if S.built==nil or not S.placed then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.ring.am_out()then return false end
return true
end
local aN={}
for _,name in ipairs({"ACT_LEDGE_GRAB","ACT_LEDGE_CLIMB_SLOW_1",
"ACT_LEDGE_CLIMB_SLOW_2","ACT_LEDGE_CLIMB_DOWN","ACT_LEDGE_CLIMB_FAST",
"ACT_HANGING","ACT_HANG_MOVING","ACT_START_HANGING"})do
if type(_G[name])=="number"then aN[_G[name]]=true end
end
local function av(bs)
if OF.util.has_flag(bs or 0,bd)or((bs or 0)&bl)~=0 then return K.SHORT end
return K.TALL
end
local function bI(kind,b0,cx)
local dc=K.TYPES[kind]
if kind=="bar"then return b0+cx>dc.lo+K.FORGIVE end
return b0<dc.hi-K.FORGIVE
end
local function bb(dd,B,s,cy,cz)
local bt=false
for k=S.cursor,#dd.obs do
local o=dd.obs[k]
local cf=ab(o,B)
if cf>s+K.BODY then break end
local s1=cf+o.depth
if o.kind~="gap"and s1>s-K.BODY and bI(o.kind,cy,cz)then
if s>=(cf+s1)/2 then
s=s1+K.BODY
else
s=cf-K.BODY
bt=true
end
end
end
return s,bt
end
local function bu(cg)
OF.ring.go_out(cg)
end
local function aI(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="wallrush"then return end
if not a5()then return end
local at=OF.ring.at()
if at==nil then return end
local c7=aq()
local t=aU()
local B=N(c7,t)
a9(c7,B)
local cA,z0=aj(at),O(at)
local a6=m.action or 0
if aN[a6]then
OF.util.optional("set_mario_action",nil,m,aW,0)
a6=m.action or aW
end
local bA=av(a6)
if m.pos.y+bA>cA+K.CEIL then
m.pos.y=cA+K.CEIL-bA
if m.vel~=nil and(m.vel.y or 0)>0 then m.vel.y=0 end
end
if S.lane~=nil then
local cR=bn(at,S.lane)
local half=K.LANE/2-12
m.pos.x=math.max(cR-half,math.min(cR+half,m.pos.x))
end
local s=m.pos.z-z0
if s>K.LEN-K.FRONT_STOP then s=K.LEN-K.FRONT_STOP end
local b1=m.pos.y-cA
local ap
s,ap=bb(c7,B,s,b1,bA)
if ap and(m.forwardVel or 0)>0 then m.forwardVel=0 end
if ap and not S.pushed and SOUND_ACTION_BONK~=nil then
OF.gamemodes.round_sound_throttled("wrpush",10,SOUND_ACTION_BONK,m.marioObj)
end
S.pushed=ap
m.pos.z=z0+s
local aw=m.marioObj
if aw~=nil then
aw.oPosX,aw.oPosY,aw.oPosZ=m.pos.x,m.pos.y,m.pos.z
if aw.header~=nil and aw.header.gfx~=nil and aw.header.gfx.pos~=nil then
aw.header.gfx.pos.x,aw.header.gfx.pos.y,aw.header.gfx.pos.z=m.pos.x,m.pos.y,m.pos.z
end
end
if OF.gamemodes.since_start()<K.PLACE_GRACE or not S.placed then return end
if s<0 then
bu(ap and"Pushed off the lane"or"Off the back of the lane")
elseif b1<-K.OUT_DROP then
bu("Fell through a gap")
end
end
OF.gamemodes.hook("wallrush",HOOK_MARIO_UPDATE,aI)
local function ax(at)
if S.placed then return end
if not OF.util.asks(OF.net,"snap_to")then return end
S.lane=bL()
local x,y,z=bn(at,S.lane),aj(at)+K.STAND_LIFT,O(at)+K.START_S
OF.net.snap_to(x,y,z,0)
local m=gMarioStates[0]
if m==nil or m.pos==nil or math.abs(m.pos.x-x)>2 or math.abs(m.pos.y-y)>2
or math.abs(m.pos.z-z)>2 then
return
end
OF.util.camera_behind_soon()
S.placed=true
end
OF.gm_wallrush_stand_me_up=ax
OF.gm_wallrush_S=S
local mode={
key="wallrush",
resultsBy="survival",
name="Wall Rush",
blurb="walls shaped for one move each rush down your lane - get through",
how="Sixteen lanes high over the arena, one each.\n"
.."Blocks slide down every lane at once, the same for all.\n"
.."Amber low wall: jump it. Pink bar: crouch or dive under.\n"
.."Cyan gap: long jump it. Green high slot: double jump,\n"
.."side flip or wall kick off the lane walls.\n"
.."The portal lights in the colour of the next one.\n"
.."A wall that catches you carries you back.\n"
.."Off the back or down a gap and you are out.\n"
.."Faster every wave. Last one standing wins.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","the_plate","ice_donut","desert_cage"},
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=180,
saysOut=true,
lensRole=ay,
music=SEQ_LEVEL_KOOPA_ROAD,
scorePops=false,
}
function mode.setup(players,bP)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
if bP==nil then return end
end
function mode.pin()
OF.ring.pin()
local at=OF.ring.at()
if at==nil then return end
local bJ=OF.util.optional("find_ceil_height",nil,at.x,at.y+100,at.z)
if type(bJ)=="number"and bJ-at.y<K.LIFT+K.CEIL+300 then
S.noRoom=true
end
end
mode.leadPin={
keys=function()return OF.ring.PLACE_KEYS end,
facts=function()
local cB={noroom=S.noRoom and 1 or nil}
S.noRoom=false
return cB
end,
take=function(ch)
OF.ring.host_half()
S.noRoom=ch.noroom~=nil
end,
heard=function(tag)
if tag=="noblock"then S.noBlock=true end
end,
}
function mode.on_start()
OF.ring.on_start()
S.placed,S.lane,S.cleared,S.pushed=false,nil,0,false
S.heard={}
S.told=false
S.cursor=1
S.fadeFrom={}
U()
end
function mode.before_mario_update(m)
local at=OF.ring.at()
if at==nil then return end
local np=gNetworkPlayers[0]
local here=np~=nil and np.currLevelNum==at.level and np.currAreaIndex==at.area
if here and OF.util.round_screen()then build(at)end
if S.noBlock and not S.told and not OF.util.is_host()and OF.gamemodes.asks_the_room()then
S.told,S.noBlock=true,false
OF.gamemodes.lead_tell("noblock")
end
if here and OF.util.asks(OF.modifiers,"round_camera_frame")then OF.modifiers.round_camera_frame()end
if OF.ring.am_out()then
OF.ring.watch_frame(m)
return
end
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and S.built~=nil then
ax(at)
end
end
local function bw(dg,t)
local n=aK(dg,t)
if n<2 or S.heard[n]then return end
S.heard[n]=true
if OF.ring.am_out()or not OF.util.can_play(0)then return end
OF.gamemodes.cue("hazard",nil,"wrwave")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.fill("Wave @",tostring(n)),
OF.lang.fill("Speed x@",string.format("%.1f",J(n)/K.V0)),{hold=45})
end
end
local function b2(at)
local m=gMarioStates[0]
if m==nil or m.pos==nil or OF.ring.am_out()then return K.START_S end
return m.pos.z-O(at)
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
if OF.gamemodes.sceneryGone then U()end
return
end
if not OF.util.round_screen()then
U()
return
end
local at=OF.ring.at()
if at==nil or S.built==nil then return end
if OF.util.asks(OF.neonkit,"light")then OF.neonkit.light("wallrush",K.LIGHT)end
local cS=aq()
local t=aU()
local B=N(cS,t)
a9(cS,B)
bo(at,cS,B)
aM(at,cS,B,t,b2(at))
bw(cS,t)
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil or S.built==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
m.peakHeight=m.pos.y
if not S.placed then return end
local c8=aq()
local B=N(c8,aU())
local s=m.pos.z-O(at)
local n=0
for k=1,#c8.obs do
local o=c8.obs[k]
if ab(o,B)+o.depth>=s-K.BODY then break end
n=k
end
if n~=S.cleared then
S.cleared=n
OF.util.publish_row(0,"ofScore",n)
end
end
function mode.host_update()
if S.noRoom then
S.noRoom=false
OF.gamemodes.abandon("There is no air over this floor for the lanes.")
return
end
if S.noBlock then
S.noBlock=false
OF.gamemodes.abandon("This build has no blocks to build the lanes.")
return
end
local ending,b3=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",b3.np.name,b3.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the lanes.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("The last wave took everybody.")
end
end
function mode.on_timeout()
local names={}
for _,entry in ipairs(OF.gamemodes.with_role(OF.ring.ROLE_IN))do
local cT=gNetworkPlayers[entry.localIndex]
if cT~=nil then names[#names+1]=cT.name end
end
if#names==0 then
OF.gamemodes.finish("Time - nobody made it to the buzzer.")
elseif#names==1 then
OF.gamemodes.finish("@ won - still on the lane.",names[1],names[1])
else
OF.gamemodes.finish("Time - @ players made it.",{names=names},tostring(#names))
end
end
function mode.cleanup()
U()
S.noBlock,S.noRoom,S.told=false,false,false
S.placed,S.lane,S.cleared,S.pushed=false,nil,0,false
S.heard={}
S.fadeFrom={}
OF.ring.let_go()
end
function mode.out_cause()return OF.ring.cause and OF.ring.cause()or nil end
function mode.terms()
return OF.lang.t("four kinds of wall, the same on every lane, faster every wave")
end
function mode.sky_dome()
return"galaxie"
end
function mode.pauseControls()
return OF.pause.walking({jump="Jump - low walls, high slots; with Crouch: long jump",
crouch="Crouch - under the bars",attack="Dive - under the bars"})
end
function mode.standing(aJ)
if OF.gamemodes.role(aJ)==ay then return"OUT"end
if not OF.util.can_play(aJ)then return"AWAY"end
return nil
end
function mode.hud()
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
if S.built==nil then
OF.hud.state_line("wrwait",OF.lang.t("Waiting"),{prio=20,tone="mute"})
return
end
local at=OF.ring.at()
if at==nil then return end
local cU=aq()
local t=aU()
local B=N(cU,t)
local s=b2(at)
for k=S.cursor,#cU.obs do
local o=cU.obs[k]
if ab(o,B)+o.depth>s-K.BODY then
local d=a0(cU,o,s,t)
OF.hud.state_line("wrnext",OF.lang.fill("Next: @",OF.lang.t(K.TYPES[o.kind].word)),
{prio=20,urgent=d<=K.HOT,
figure=d>0 and OF.lang.fill("@s",string.format("%.1f",d))or nil})
break
end
end
if not OF.util.asks(OF.hud,"labelled_bar")then return end
if OF.util.menu_has_screen()or djui_hud_get_screen_width==nil then return end
local v=J(aK(cU,t))
djui_hud_set_resolution(RESOLUTION_DJUI)
local w,h=120,8
local x=djui_hud_get_screen_width()*0.5-w*0.5
local y=djui_hud_get_screen_height()*0.84
OF.hud.labelled_bar(x,y+14,w,(v-K.V0)/(K.V_CAP-K.V0),v>=K.V_CAP and"accent"or"target",
OF.lang.t("Speed"),{h=h,figure="x"..string.format("%.1f",v/K.V0)})
end
function mode.vanished(ah)
if ah==nil or ah==0 then return false end
local current=OF.gamemodes.current()
if current==nil or current.key~=mode.key then return false end
local bk=OF.gamemodes.state()
if bk~=OF.gamemodes.ACTIVE and bk~=OF.gamemodes.MOMENT
and bk~=OF.gamemodes.RESULTS then
return false
end
return OF.gamemodes.role(ah)==ay
end
mode.K=K
mode.wave_speed=J
mode.wave_pace=aO
mode.wave_size=aP
mode.gap_length=aB
mode.jump_reach=ae
mode.long_reach=ag
mode.pass_time=ai
mode.floor_time=R
mode.make_plan=aQ
mode.belt_at=N
mode.time_at=X
mode.wave_at=aK
mode.meets=bI
mode.body_height=av
mode.hanging=aN
mode.push_frame=aI
function mode.push_at(dh,B,s,cC,cD)
S.cursor=1
return bb(dh,B,s,cC,cD)
end
function mode.row_is_gap(di,j)
S.cursor=1
return aC(di,j)
end
function mode.test_place(cE,built)S.placed,S.lane,S.built=true,cE,built end
function mode.built()return S.built~=nil end
function mode.debug()
local bQ=S.spec
if bQ==nil then return"nospec"end
return string.format("row=%s mesh=%s col=%s glass=%s",tostring(bQ.row and bQ.row.model),tostring(bQ.mesh~=nil),
tostring(bQ.collider.model),tostring(bQ.glass.model))
end
function mode.lane()return S.lane end
function mode.drawn()
local out={}
for name,g in pairs(S.groups)do
local n=0
for _,o in pairs(g.objs)do
if not aZ(o)then n=n+1 end
end
out[name]=n
end
return out
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump; twice for a double jump"},
{button="Z",text="crouch; Z then A while running: long jump"},
{button="B",text="dive under a bar"},
},
rules="Get through every wall on your lane: jump, duck, long jump or climb. Pushed off the back or down a gap and you are out. The last one standing wins.",
}
OF.gamemodes.register(mode)
