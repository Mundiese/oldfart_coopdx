OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local K={
CELL=400,COLS=4,ROWS=3,
DECK_LIFT=700,DECK_THICK=200,STAND_LIFT=60,FOOT_REACH=40,
FIRST_HOLD=2.5,
TIP_PACE=30,TIP_LEAD=5,
GAP=0.5,LIE=0.2,
STAND_SHARE=0.15,RISE=0.3,GLOW_LAST=0.4,
RUN_SPEED=32,READ_SHARE=1.06,FPS=30,
INSET=10,
DASH_SPEED=60,DASH_FRAMES=8,DASH_COOL=10,DASH_LATE=0.15,DASH_LIP=40,
PLACE_GRACE=1.0,
WALL_COLOURS={"cyan","pink","amber"},
LIGHT={110,100,160},
GLOW_RADIUS=650,GLOW_POWER=1.4,GLOW_LIFT=60,GLOW_EVERY=15,
GLASS_GEO="of_glass_pane_geo",GLASS_W=511,GLASS_D=307,GLASS_Y=0.25,
FLOOR="blkmarbleblack",PYLON="blkobsidian",RING="blkglowpink",
MESH="breakable_box_seg8_collision_08012D70",
}
K.HX,K.HZ=K.COLS*K.CELL/2,K.ROWS*K.CELL/2
K.CELLS=K.COLS*K.ROWS
K.SHAPES={"circle","square","diamond","plus"}
K.SIZE={
circle={130,85},square={115,75},diamond={150,100},
plus={145,105},plusw={60,42},
}
local am={
{upto=2,holes=3,small=1},
{upto=4,holes=3,small=2,word="Smaller holes",sub="Two of the three holes are small"},
{upto=6,holes=3,small=3},
{upto=8,holes=2,small=0,word="Two holes",sub="Two holes in every wall now"},
{upto=10,holes=2,small=1},
{upto=12,holes=2,small=2},
{upto=14,holes=1,small=0,word="One hole",sub="One hole left in every wall"},
{upto=math.huge,holes=1,small=1,word="One small hole",sub="Read it fast"},
}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local aV=ACT_WALL_KICK_AIR or 0x03000886
local aZ=ACT_FREEFALL or 0x0100088C
local aK=GRAPH_RENDER_INVISIBLE or 0x10
local a_=-1
local aH="out"
local S={
built=nil,noBlock=false,noRoom=false,told=false,
groups={},
placed=false,footing=nil,walls=0,judged=0,heard={},
dashAt=-100,readyAt=nil,
plans={},planKey=nil,planState=0,
poseN=nil,poseA=nil,poseL=nil,poseC=nil,layout=nil,
flash=false,scrolls={},
}
local function ao()
local bU=K.CELL*math.sqrt((K.COLS-1)^2+(K.ROWS-1)^2)
return math.ceil(K.READ_SHARE*bU/K.RUN_SPEED)
end
local function O()
return ao()/K.FPS
end
local function P(n)
return math.max(O(),K.TIP_PACE/(K.TIP_LEAD+n))
end
local N={K.FIRST_HOLD}
for n=1,2000 do N[n+1]=N[n]+P(n)+K.GAP end
local function R(n)
if n<=1 then return K.FIRST_HOLD end
if N[n]~=nil then return N[n]end
return N[#N]+(n-#N)*(O()+K.GAP)
end
local function U(t)
t=type(t)=="number"and t or 0
if t<K.FIRST_HOLD then return 0,t-K.FIRST_HOLD,P(1)end
local lo,hi=1,#N
if t>=N[hi]then
lo=hi+math.floor((t-N[hi])/(O()+K.GAP))
else
while hi-lo>1 do
local bF=math.floor((lo+hi)/2)
if N[bF]<=t then lo=bF else hi=bF end
end
end
local n=math.max(1,lo)
while R(n+1)<=t do n=n+1 end
while n>1 and R(n)>t do n=n-1 end
return n,t-R(n),P(n)
end
local function ai(n)
for i,cp in ipairs(am)do
if n<=cp.upto then return cp,i end
end
return am[#am],#am
end
local function ce(seed)
return(seed*1103515245+12345)%2147483648
end
local function pick()
S.planState=ce(S.planState)
return math.floor(S.planState/65536)
end
local bG={[1]=true,[K.COLS]=true,[K.CELLS-K.COLS+1]=true,[K.CELLS]=true}
local function ad(at,n)
if at==nil or n<1 then return nil end
local seed=OF.gamemodes.round_seed()
local key=math.floor(at.x)..":"..math.floor(at.z)..":"..seed
if S.planKey~=key then
S.plans,S.planKey={},key
S.planState=(math.floor(at.x)+math.floor(at.z)*7919+seed*104729)%2147483648
end
for w=#S.plans+1,n do
local cq=ai(w)
local before={}
for _,h in ipairs(S.plans[w-1]~=nil and S.plans[w-1].holes or{})do before[h.cell]=true end
local free={}
for c=1,K.CELLS do
if not before[c]then free[#free+1]=c end
end
local a6={}
local aL={}
if P(w)<1.9-1e-9 then
for i,c in ipairs(free)do
if not bG[c]then aL[#aL+1]=i end
end
end
for i=1,math.min(cq.holes,#free)do
local bo=(pick()%#free)+1
if i==1 and#aL>0 then bo=aL[(bo-1)%#aL+1]end
local cf=table.remove(free,bo)
a6[#a6+1]={cell=cf,shape=K.SHAPES[(pick()%#K.SHAPES)+1],small=i<=cq.small}
end
S.plans[w]={n=w,side=pick()%4,colour=K.WALL_COLOURS[((w-1)%#K.WALL_COLOURS)+1],
holes=a6}
end
return S.plans[n]
end
local function G(at)return at.y+K.DECK_LIFT end
local function J(at,bH)
local col=(bH-1)%K.COLS+1
local row=math.floor((bH-1)/K.COLS)+1
return at.x-K.HX+(col-0.5)*K.CELL,at.z-K.HZ+(row-0.5)*K.CELL
end
local function T(at,x,z,ae)
ae=ae or 0
return x>=at.x-K.HX+ae and x<=at.x+K.HX-ae
and z>=at.z-K.HZ+ae and z<=at.z+K.HZ-ae
end
local function inside(shape,bV,dx,dz,bu)
local k=bV and 2 or 1
local s=K.SIZE[shape][k]-bu
if s<=0 then return false end
local bW,bX=math.abs(dx),math.abs(dz)
if shape=="circle"then return dx*dx+dz*dz<=s*s end
if shape=="square"then return bW<=s and bX<=s end
if shape=="diamond"then return bW+bX<=s end
local w=K.SIZE.plusw[k]-bu
return(bW<=w and bX<=s)or(bX<=w and bW<=s)
end
local function a4(at,n,x,z)
local plan=ad(at,n)
if plan==nil then return true end
for _,h in ipairs(plan.holes)do
local cJ,cK=J(at,h.cell)
if inside(h.shape,h.small,x-cJ,z-cK,K.INSET)then return true end
end
return false
end
local function kit()return OF.neonkit end
local function a0(geo)
return OF.util.asks(kit(),"model")and kit().model(geo)or nil
end
local function aE(aM)
if not OF.util.asks(kit(),"strip_geo")then return nil end
local id=a0(kit().strip_geo(aM))
if id~=nil and not S.scrolls[aM]and OF.util.asks(OF.texscroll,"own")then
OF.texscroll.own(kit().strip_list(aM),kit().STRIP_PACE or 2,0,"gapdash")
S.scrolls[aM]=true
end
return id
end
local function block_model(cg)
return OF.util.asks(OF.mgkit,"block_model")and OF.mgkit.block_model(cg)or nil
end
local function bp(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function aN(o,hide)
local aU=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aU==nil then return end
local has=OF.util.has_flag(aU.flags or 0,aK)
if hide and not has then aU.flags=(aU.flags or 0)+aK end
if not hide and has then aU.flags=aU.flags-aK end
end
local function group(name)
local g=S.groups[name]
if g==nil then
g={objs={},models={},used=0}
S.groups[name]=g
end
return g
end
local function ag(name)group(name).used=0 end
local function X(name,model,x,y,z,yaw,bY,bZ,sx,cL,sz,jump)
if model==nil then return nil end
local g=group(name)
g.used=g.used+1
local i=g.used
local o=g.objs[i]
if bp(o)then
local bhv=(OF.mgkit~=nil and OF.mgkit.PROP_BHV)or id_bhvStaticObject
o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(n)
n.oOpacity=255
end)
g.objs[i],g.models[i]=o,model
if o==nil then return nil end
jump=true
elseif g.models[i]~=model then
OF.slots.set_model(o,model)
g.models[i]=model
end
aN(o,false)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,bY,bZ
o.oMoveAngleYaw=yaw
OF.util.optional("obj_scale_xyz",nil,o,sx,cL,sz)
if jump then OF.util.skip_interpolation(o)end
return o
end
local function aa(name)
local g=group(name)
for i=g.used+1,#g.objs do
if not bp(g.objs[i])then aN(g.objs[i],true)end
end
end
local function bI(name)
local g=S.groups[name]
if g==nil then return end
for i,o in pairs(g.objs)do
if not bp(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
g.objs[i]=nil
end
S.groups[name]=nil
end
local function bw(cr)return math.floor(cr*32768/math.pi+0.5)%65536 end
local function line(name,bJ,b_,z0,ch,ci,y,most,bD)
local bK=math.abs(ch-b_)+math.abs(ci-z0)
local pieces=math.max(1,math.ceil(bK/most))
local bf=math.abs(ch-b_)>=math.abs(ci-z0)
local model=aE(bJ)
for k=0,pieces-1 do
local t=(k+0.5)/pieces
local x,z=b_+(ch-b_)*t,z0+(ci-z0)*t
if bD then
X(name,model,x,y,z,bf and 0 or 0x4000,0,0,bK/pieces/400,1,1)
else
X(name,model,x,y,z,0,0x4000,bf and 0 or 0x4000,bK/pieces/400,1,1)
end
end
end
local function aO(at,bg)
local y=G(at)+3
local cj,cM,z0,cN=at.x-K.HX,at.x+K.HX,at.z-K.HZ,at.z+K.HZ
ag("grid")
for c=1,K.COLS-1 do
line("grid",bg,cj+c*K.CELL,z0,cj+c*K.CELL,cN,y,800)
end
for r=1,K.ROWS-1 do
line("grid",bg,cj,z0+r*K.CELL,cM,z0+r*K.CELL,y,800)
end
aa("grid")
end
local function build(at)
local key=table.concat({at.level or 0,at.area or 0,math.floor(at.x+0.5),
math.floor(at.y+0.5),math.floor(at.z+0.5)},":")
if S.built==key then return true end
local aP=block_model(K.FLOOR)or E_MODEL_BREAKABLE_BOX
local data=_G["gGlobalObjectCollisionData"]
local mesh=data~=nil and data[K.MESH]or nil
if aP==nil then
S.noBlock=true
return false
end
local top=G(at)
ag("cube")
for ck=1,K.CELLS do
local x,z=J(at,ck)
local o=X("cube",aP,x,top-K.DECK_THICK,z,0,0,0,
K.CELL/200,K.DECK_THICK/200,K.CELL/200)
if o~=nil and mesh~=nil then
o.collisionData=mesh
o.oCollisionDistance=2*K.CELL
end
end
aa("cube")
S.built=key
aO(at,"blue")
S.flash=false
local x0,x1,z0,z1=at.x-K.HX,at.x+K.HX,at.z-K.HZ,at.z+K.HZ
ag("deck")
local rim,aY=top+3,top-40
line("deck","cyan",x0,z0+8,x1,z0+8,rim,800)
line("deck","cyan",x0,z1-8,x1,z1-8,rim,800)
line("deck","cyan",x0+8,z0,x0+8,z1,rim,800)
line("deck","cyan",x1-8,z0,x1-8,z1,rim,800)
line("deck","pink",x0,z0-6,x1,z0-6,aY,800,true)
line("deck","pink",x0,z1+6,x1,z1+6,aY,800,true)
line("deck","pink",x0-6,z0,x0-6,z1,aY,800,true)
line("deck","pink",x1+6,z0,x1+6,z1,aY,800,true)
local b0,bL=block_model(K.PYLON),block_model(K.RING)
local cs=OF.util.asks(kit(),"orb_model")and kit().orb_model("pink")or nil
local off=900
for _,c in ipairs({{x0-off,z0-off},{x1+off,z0-off},
{x0-off,z1+off},{x1+off,z1+off}})do
X("deck",b0,c[1],top-600,c[2],0,0,0,0.5,5.5,0.5)
X("deck",bL,c[1],top+100,c[2],0,0,0,0.75,0.12,0.75)
X("deck",bL,c[1],top+350,c[2],0,0,0,0.75,0.12,0.75)
X("deck",cs,c[1],top+560,c[2],0,0,0,1,1,1)
end
aa("deck")
return true
end
local function bq(at,br)
local b8=br*math.pi/2
local sy,cy=math.sin(b8),math.cos(b8)
local half=(br%2==0)and K.HZ or K.HX
return{yaw=br*0x4000,ux=cy,uz=-sy,dx=sy,dz=cy,
hx=at.x-sy*half,hz=at.z-cy*half,depth=2*half}
end
local function aD(f,x,z)
local px,pz=x-f.hx,z-f.hz
return px*f.ux+pz*f.uz,px*f.dx+pz*f.dz
end
local function ap(shape,b1)
local k=b1 and 2 or 1
local s=K.SIZE[shape][k]
if shape=="square"then return{{-s,-s},{s,-s},{s,s},{-s,s}}end
if shape=="diamond"then return{{s,0},{0,s},{-s,0},{0,-s}}end
if shape=="circle"then
local bM={}
for i=0,9 do
local a=i*2*math.pi/10
bM[#bM+1]={s*math.cos(a),s*math.sin(a)}
end
return bM
end
local w=K.SIZE.plusw[k]
return{{-w,s},{w,s},{w,w},{s,w},{s,-w},{w,-w},
{w,-s},{-w,-s},{-w,-w},{-s,-w},{-s,w},{-w,w}}
end
local function aQ(shape,b2)
local k=b2 and 2 or 1
local c=K.CELL/2
local b=math.min(K.SIZE[shape][k],c-10)
local out={{-c,-b,-c,c},{b,c,-c,c},{-b,b,-c,-b},{-b,b,b,c}}
local aj=nil
if shape=="circle"then aj=K.SIZE.circle[k]/math.sqrt(2)end
if shape=="diamond"then aj=K.SIZE.diamond[k]/2 end
if shape=="plus"then aj=K.SIZE.plusw[k]end
if aj~=nil and aj<b then
for _,q in ipairs({{1,1},{-1,1},{1,-1},{-1,-1}})do
local ct,cu,c0,c1=aj*q[1],b*q[1],aj*q[2],b*q[2]
out[#out+1]={math.min(ct,cu),math.max(ct,cu),math.min(c0,c1),math.max(c0,c1)}
end
end
return out
end
local function a3(at,plan)
local f=bq(at,plan.side)
local L={n=plan.n,frame=f,glass={},strips={}}
local bx={}
for _,h in ipairs(plan.holes)do bx[h.cell]=h end
local function bN(cO,cP,z0,cQ)
local ua,wa=aD(f,cO,z0)
local ub,wb=aD(f,cP,cQ)
L.glass[#L.glass+1]={u=(ua+ub)/2,w=(wa+wb)/2,
us=math.abs(ub-ua),ws=math.abs(wb-wa)}
end
local function b9(xa,za,xb,zb,kind)
local cv,cw=aD(f,xa,za)
local cA,wb=aD(f,xb,zb)
local du,dw=cA-cv,wb-cw
local ca=math.sqrt(du*du+dw*dw)
if ca<1 then return end
L.strips[#L.strips+1]={u=(cv+cA)/2,w=(cw+wb)/2,len=ca,
roll=bw(math.atan(dw,du)),kind=kind}
end
for bO=1,K.CELLS do
local cx,cz=J(at,bO)
local h=bx[bO]
if h==nil then
bN(cx-K.CELL/2,cx+K.CELL/2,cz-K.CELL/2,cz+K.CELL/2)
else
for _,r in ipairs(aQ(h.shape,h.small))do
bN(cx+r[1],cx+r[2],cz+r[3],cz+r[4])
end
local bz=ap(h.shape,h.small)
for i=1,#bz do
local p,q=bz[i],bz[i%#bz+1]
b9(cx+p[1],cz+p[2],cx+q[1],cz+q[2],"hole")
end
end
end
local b3,b4,z0,b5=at.x-K.HX,at.x+K.HX,at.z-K.HZ,at.z+K.HZ
for _,e in ipairs({{b3,z0,b4,z0},{b4,z0,b4,b5},{b4,b5,b3,b5},{b3,b5,b3,z0}})do
local cB=math.abs(e[3]-e[1])+math.abs(e[4]-e[2])
local n=math.max(1,math.ceil(cB/800))
for k=0,n-1 do
local a,b=k/n,(k+1)/n
b9(e[1]+(e[3]-e[1])*a,e[2]+(e[4]-e[2])*a,
e[1]+(e[3]-e[1])*b,e[2]+(e[4]-e[2])*b,"rim")
end
end
return L
end
local function aW(a5,cH)
if a5<0 then return nil end
local stand=K.STAND_SHARE*cH
if a5<stand then
local k=math.min(1,a5/K.RISE)
return math.pi/2,-(1-k)*(1-k)
end
if a5<cH then
local f=(a5-stand)/(cH-stand)
return math.pi/2*(1-f^1.4),0
end
local after=a5-cH
if after<K.LIE then return 0,0 end
if after<K.GAP then
local k=(after-K.LIE)/(K.GAP-K.LIE)
return 0,k*k*3
end
return nil
end
local function world(f,base,u,w,a,cl,out)
local cm,sa=math.cos(a),math.sin(a)
local x=f.hx+u*f.ux+w*f.dx*cm-out*sa*f.dx
local z=f.hz+u*f.uz+w*f.dz*cm-out*sa*f.dz
local y=base+w*sa+out*cm+cl*f.depth
return x,y,z
end
S.glowAt,S.glowKeys=-1000,{}
local function aI(key,x,y,z,bP)
if not OF.util.asks(OF.neonkit,"glow")then return false end
S.glowKeys[key]=true
local cb=OF.neonkit.COLOURS~=nil and OF.neonkit.COLOURS[bP]or nil
if x==nil or cb==nil then return OF.neonkit.glow(key,nil)end
return OF.neonkit.glow(key,x,y,z,cb,K.GLOW_RADIUS,K.GLOW_POWER)
end
local function bs()
for key in pairs(S.glowKeys)do
if OF.util.asks(OF.neonkit,"glow")then OF.neonkit.glow(key,nil)end
end
S.glowKeys,S.glowAt={},-1000
end
local function bh(at,ak,frame)
if frame-S.glowAt<K.GLOW_EVERY and S.glowGrid==ak then return end
S.glowAt,S.glowGrid=frame,ak
local y=G(at)+K.GLOW_LIFT
local cC,z0=at.x-K.HX,at.z-K.HZ
local k=0
for c=1,K.COLS-1 do
for r=1,K.ROWS-1 do
k=k+1
aI("gdg"..k,cC+c*K.CELL,y,z0+r*K.CELL,ak)
end
end
local sides={{at.x,z0},{at.x,at.z+K.HZ},{cC,at.z},{at.x+K.HX,at.z}}
for i,p in ipairs(sides)do aI("gdr"..i,p[1],y,p[2],i%2==0 and"pink"or"cyan")end
end
OF.gm_gapdash_glow_keys=function()return S.glowKeys end
local function bi(at,n,bj,cD)
local plan=ad(at,n)
local a,a1=aW(bj,cD)
local hot=bj>=cD-K.GLOW_LAST and bj<cD+K.LIE
local aq=hot and"white"or plan.colour
if S.poseN==n and S.poseA==a and S.poseL==a1 and S.poseC==aq then return end
local jump=S.poseN~=n
S.poseN,S.poseA,S.poseL,S.poseC=n,a,a1,aq
ag("wall")
ag("floor")
if a~=nil then
if S.layout==nil or S.layout.n~=n then S.layout=a3(at,plan)end
local L=S.layout
local f=L.frame
local base=G(at)+4
local bA=bw(-a)
local a7=a0(K.GLASS_GEO)
for _,r in ipairs(L.glass)do
local x,y,z=world(f,base,r.u,r.w,a,a1,0)
X("wall",a7,x,y,z,f.yaw,bA,0,
r.us/K.GLASS_W,K.GLASS_Y,r.ws/K.GLASS_D,jump)
end
local a8=(bA+0x4000)%65536
local model=aE(aq)
local su,sw,sn=0,0,0
for _,s in ipairs(L.strips)do
local x,y,z=world(f,base,s.u,s.w,a,a1,14)
X("wall",model,x,y,z,f.yaw,a8,s.roll,s.len/400,1,1,jump)
if s.kind=="hole"then su,sw,sn=su+s.u,sw+s.w,sn+1 end
end
if sn>0 then
local x,y,z=world(f,base,su/sn,sw/sn,a,a1,14+K.GLOW_LIFT)
aI("gdw",x,y,z,aq)
if bj<cD+K.LIE then
x,y,z=world(f,G(at)-1,su/sn,sw/sn,0,0,K.GLOW_LIFT)
aI("gdf",x,y,z,aq)
else
aI("gdf",nil)
end
end
if bj<cD+K.LIE then
for _,s in ipairs(L.strips)do
if s.kind=="hole"then
local x,y,z=world(f,G(at)-1,s.u,s.w,0,0,0)
X("floor",model,x,y,z,f.yaw,0x4000,s.roll,s.len/400,1,1,jump)
end
end
end
end
if a==nil then
aI("gdw",nil)
aI("gdf",nil)
end
aa("wall")
aa("floor")
end
local function av()
S.groups,S.scrolls={},{}
S.glowKeys,S.glowAt,S.glowGrid={},-1000,nil
S.built,S.layout,S.flash=nil,nil,false
S.poseN,S.poseA,S.poseL,S.poseC=nil,nil,nil,nil
end
local function aw()
bs()
for name in pairs(S.groups)do bI(name)end
if OF.util.asks(OF.texscroll,"own_release")then OF.texscroll.own_release("gapdash")end
if OF.util.asks(OF.neonkit,"light_off")then OF.neonkit.light_off("gapdash")end
av()
end
OF.gamemodes.hook("booksquirm",HOOK_ON_LEVEL_INIT,av)
function OF.gm_booksquirm_forget()
S.plans,S.planKey,S.planState={},nil,0
end
local function aR()
if S.built==nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.ring.am_out()then return false end
return true
end
local function ax(m)
if m==nil or m.playerIndex~=0 then return a_ end
if not aR()then return a_ end
if m.vel~=nil and(m.vel.y or 0)>0 then m.vel.y=0 end
OF.util.optional("set_mario_action",nil,m,aZ,0)
return 1
end
at_load("hook_mario_action",aV,{every_frame=ax})
local function aJ(m,at)
if m==nil or m.pos==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false end
local bQ=G(at)
if m.pos.y>bQ+K.FOOT_REACH or m.pos.y<bQ-K.FOOT_REACH then return false end
if not T(at,m.pos.x,m.pos.z)then return false end
S.footing={x=m.pos.x,y=m.pos.y,z=m.pos.z}
return true
end
local function aX(at)
local plan=ad(at,math.max(1,(U(OF.gamemodes.since_start()))))
local h=plan~=nil and plan.holes[1]or nil
if h==nil then return{x=at.x,y=G(at),z=at.z}end
local x,z=J(at,h.cell)
return{x=x,y=G(at),z=z}
end
local ah={}
for _,name in ipairs({"ACT_LEDGE_GRAB","ACT_LEDGE_CLIMB_SLOW_1",
"ACT_LEDGE_CLIMB_SLOW_2","ACT_LEDGE_CLIMB_DOWN","ACT_LEDGE_CLIMB_FAST",
"ACT_HANGING","ACT_HANG_MOVING","ACT_START_HANGING"})do
if type(_G[name])=="number"then ah[_G[name]]=true end
end
OF.gm_booksquirm_hanging=ah
local function aF(m,back)
if m==nil or m.pos==nil or back==nil then return false end
if ah[OF.act.of(m)or 0]then
OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL,0)
end
m.pos.x,m.pos.y,m.pos.z=back.x,back.y,back.z
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.forwardVel=0
m.peakHeight=back.y
local ab=m.marioObj
if ab~=nil then
ab.oPosX,ab.oPosY,ab.oPosZ=back.x,back.y,back.z
ab.oVelX,ab.oVelY,ab.oVelZ=0,0,0
if ab.header~=nil and ab.header.gfx~=nil
and ab.header.gfx.pos~=nil then
ab.header.gfx.pos.x=back.x
ab.header.gfx.pos.y=back.y
ab.header.gfx.pos.z=back.z
end
OF.util.skip_interpolation(ab)
end
return true
end
local function a9(m,at)
if m==nil or m.pos==nil then return false end
if ah[OF.act.of(m)or 0]then
return aF(m,S.footing or aX(at))
end
if T(at,m.pos.x,m.pos.z)and m.pos.y>=G(at)-K.FOOT_REACH then
aJ(m,at)
return false
end
return aF(m,S.footing or aX(at))
end
local ay=at_load("allocate_shared_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
local function bt(m)
if OF.util.asks(OF.moves,"dash_yaw")then return OF.moves.dash_yaw(m)end
return m.faceAngle.y
end
local function az(m)
if m==nil then return false end
m.actionTimer=m.actionTimer+1
if m.actionTimer>K.DASH_FRAMES then
OF.util.optional("mario_set_forward_vel",nil,m,K.RUN_SPEED)
OF.util.optional("set_mario_action",nil,m,ACT_WALKING,0)
return false
end
local at=OF.ring.at()
local s=m.faceAngle.y*math.pi/32768
local nx=m.pos.x+math.sin(s)*K.DASH_SPEED
local nz=m.pos.z+math.cos(s)*K.DASH_SPEED
if at~=nil and not T(at,nx,nz,K.DASH_LIP)then
m.pos.x=math.max(at.x-K.HX+K.DASH_LIP,math.min(at.x+K.HX-K.DASH_LIP,nx))
m.pos.z=math.max(at.z-K.HZ+K.DASH_LIP,math.min(at.z+K.HZ-K.DASH_LIP,nz))
OF.util.optional("mario_set_forward_vel",nil,m,0)
OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)
return false
end
OF.util.optional("mario_set_forward_vel",nil,m,K.DASH_SPEED)
OF.util.optional("set_character_anim_with_accel",nil,m,CHAR_ANIM_RUNNING or 114,0x40000)
local step=OF.util.optional("perform_ground_step",nil,m)
if m.actionTimer%2==1 and PARTICLE_DUST~=nil then
m.particleFlags=(m.particleFlags or 0)|PARTICLE_DUST
end
if step==nil then return false end
if step==GROUND_STEP_LEFT_GROUND then
OF.util.optional("set_mario_action",nil,m,aZ,0)
elseif step==GROUND_STEP_HIT_WALL then
OF.util.optional("mario_set_forward_vel",nil,m,0)
OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)
end
return false
end
if ay~=nil then at_load("hook_mario_action",ay,{every_frame=az})end
local function aA()
return math.max(0,S.dashAt+K.DASH_COOL-OF.gamemodes.since_start())
end
local function aS(t)
local n,cc,cR=U(t)
if n==0 then return K.FIRST_HOLD-t+P(1)end
if cc<cR then return cR-cc end
return R(n+1)-t+P(n+1)
end
local function a2(m,at)
if ay==nil or m==nil or m.playerIndex~=0 or at==nil then return false end
local pad=m.controller
if pad==nil or not OF.util.has_flag(pad.buttonPressed or 0,X_BUTTON or 0x0040)then return false end
if not aR()or not S.placed then return false end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return false end
local aB=OF.act.of(m)or 0
if aB==ay or ah[aB]then return false end
local cd=OF.util.action_group(aB)
if cd~=OF.util.action_group(ACT_GROUP_MOVING or 0x40)
and cd~=OF.util.action_group(ACT_GROUP_STATIONARY or 0)then
return false
end
if OF.util.has_flag(aB,ACT_FLAG_AIR)or OF.util.has_flag(aB,ACT_FLAG_SWIMMING)then return false end
if not T(at,m.pos.x,m.pos.z)or math.abs(m.pos.y-G(at))>K.FOOT_REACH then return false end
local t=OF.gamemodes.since_start()
if aA()>0 or aS(t)<K.DASH_LATE then return false end
m.faceAngle.y=bt(m)
OF.util.optional("set_mario_action",nil,m,ay,0)
if OF.act.of(m)~=ay then return false end
S.dashAt=t
OF.gamemodes.round_sound_throttled("gddash",5,SOUND_ACTION_SPIN,m.marioObj)
return true
end
local mode={
key="booksquirm",
resultsBy="survival",
name="Gap Dash",
blurb="neon glass walls tip over - be in a hole when they land",
how="A neon deck four cells by three, high over the arena.\n"
.."A glass wall stands up at one edge and tips over onto it.\n"
.."Its holes come round, square, diamond and plus shaped.\n"
.."The holes glow on the floor before the wall lands.\n"
.."Be inside a hole when it lands, or you are flattened.\n"
.."Three holes first, then two, then one, and smaller.\n"
.."The walls tip faster as the round goes on.\n"
.."X: a short dash on the ground, ready every 10 seconds.\n"
.."Jumping does not save you. Walk off and you are set back.\n"
.."Last one standing wins; at the buzzer, the most walls.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=120,
saysOut=true,
lensRole=aH,
music=SEQ_LEVEL_SLIDE,
scorePops=false,
}
function mode.setup(players,bE)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
if bE==nil then return end
end
function mode.pin()
OF.ring.pin()
local at=OF.ring.at()
if at==nil then return end
local bB=OF.util.optional("find_ceil_height",nil,at.x,at.y+100,at.z)
if type(bB)=="number"and bB-at.y<K.DECK_LIFT+400 then
S.noRoom=true
end
end
mode.leadPin={
keys=function()return OF.ring.PLACE_KEYS end,
facts=function()
local cn={noroom=S.noRoom and 1 or nil}
S.noRoom=false
return cn
end,
take=function(b6)
OF.ring.host_half()
S.noRoom=b6.noroom~=nil
end,
heard=function(tag)
if tag=="noblock"then S.noBlock=true end
end,
}
function mode.on_start()
OF.ring.on_start()
S.placed,S.footing,S.walls,S.judged=false,nil,0,0
S.heard={}
S.told=false
S.dashAt,S.readyAt=-100,nil
aw()
end
local function aG(at)
if S.placed then return end
if not OF.util.asks(OF.net,"snap_to")then return end
local np=gNetworkPlayers[0]
if np==nil then return end
local t=OF.gamemodes.since_start()
local turn=OF.gamemodes.round_seed()
local bR=((np.globalIndex+turn)%K.CELLS)+1
if t>=K.PLACE_GRACE then
local n,cE,cS=U(t)
local plan=ad(at,math.max(1,n))
if plan~=nil and#plan.holes>0 then
bR=plan.holes[((np.globalIndex+turn)%#plan.holes)+1].cell
end
local bk=(cE>=cS)and n or n-1
if bk>S.judged then S.judged=bk end
end
local x,z=J(at,bR)
OF.net.snap_to(x,G(at)+K.STAND_LIFT,z,0)
OF.util.camera_behind_soon()
S.placed=true
end
function mode.before_mario_update(m)
local at=OF.ring.at()
if at==nil then return end
local co=gNetworkPlayers[0]
local here=co~=nil and co.currLevelNum==at.level and co.currAreaIndex==at.area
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
aG(at)
a2(m,at)
end
end
local function bl(n,cF,cT)
if not S.heard["s"..n]then
S.heard["s"..n]=true
if not OF.ring.am_out()and OF.util.can_play(0)then
OF.gamemodes.cue("hazard",nil,"gdwall")
local st,i=ai(n)
local _,before=ai(math.max(1,n-1))
if i~=before and st.word~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t(st.word),OF.lang.t(st.sub),{hold=45})
end
end
end
if cF>=cT and not S.heard["d"..n]then
S.heard["d"..n]=true
OF.gamemodes.round_sound_throttled("gdland",10,SOUND_OBJ_THWOMP,nil)
end
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.round_screen()then
aw()
return
end
local at=OF.ring.at()
if at==nil or S.built==nil then return end
if OF.util.asks(OF.neonkit,"light")then OF.neonkit.light("gapdash",K.LIGHT)end
S.glowFrame=(S.glowFrame or 0)+1
bh(at,S.flash and"amber"or"blue",S.glowFrame)
local n,bC,cI=U(OF.gamemodes.since_start())
if n<1 then return end
bi(at,n,bC,cI)
bl(n,bC,cI)
local ba=bC>=cI and bC<cI+K.LIE+0.1
if ba~=S.flash then
S.flash=ba
aO(at,ba and"amber"or"blue")
end
end
local function judge(at,m)
local n,cG,cU=U(OF.gamemodes.since_start())
local aC=(cG>=cU)and n or n-1
if aC<1 or aC<=S.judged then return end
S.judged=aC
if not a4(at,aC,m.pos.x,m.pos.z)then
OF.ring.go_out("Flattened by the wall")
return
end
S.walls=aC
OF.util.publish_row(0,"ofScore",S.walls)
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
a9(m,at)
if OF.gamemodes.since_start()<K.PLACE_GRACE then return end
judge(at,m)
end
function mode.host_update()
if S.noRoom then
S.noRoom=false
OF.gamemodes.abandon("There is no air over this floor for the deck.")
return
end
if S.noBlock then
S.noBlock=false
OF.gamemodes.abandon("This build has no blocks to build the deck.")
return
end
local ending,bS=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",bS.np.name,bS.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the deck.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("The last wall took everybody.")
end
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(OF.ring.ROLE_IN),
function(entry)
local row=gPlayerSyncTable[entry.localIndex]
if row==nil then return nil end
return OF.util.row_score(row)
end,
false)
if best==nil then
OF.gamemodes.finish("Time - nobody got through a single wall.")
elseif#names>1 then
OF.gamemodes.finish(#names==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#names))
else
OF.gamemodes.finish("@ won - the most walls.",names[1],names[1])
end
end
function mode.cleanup()
aw()
S.noBlock,S.noRoom,S.told=false,false,false
S.placed,S.footing,S.walls,S.judged=false,nil,0,0
S.heard={}
S.dashAt=-100
OF.ring.let_go()
end
function mode.out_cause()return OF.ring.cause and OF.ring.cause()or nil end
function mode.terms()
return OF.lang.fill("@ cells, three holes in a wall at first and one at the end",tostring(K.CELLS))
end
function mode.sky_dome()
return"galaxie"
end
function mode.pauseControls()
return OF.pause.walking(nil,{{"sprint",OF.lang.t("Dash - a short burst on the ground, every 10 s")}})
end
function mode.standing(aT)
if OF.gamemodes.role(aT)==aH then return"OUT"end
if not OF.util.can_play(aT)then return"AWAY"end
return nil
end
function mode.hud()
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
if S.built==nil then
OF.hud.state_line("box",OF.lang.t("Waiting"),{prio=20,tone="mute"})
return
end
local now=OF.gamemodes.since_start()
OF.hud.state_line("wall",OF.lang.t("Wall"),{prio=20,figure=math.max(1,(U(now)))})
if not S.placed or ay==nil or not OF.util.asks(OF.hud,"labelled_bar")then return end
if OF.util.menu_has_screen()or djui_hud_get_screen_width==nil then return end
local left=aA()
if left>0 then S.readyAt=nil elseif S.readyAt==nil then S.readyAt=now end
local b7=S.readyAt~=nil and S.dashAt>0 and now-S.readyAt<1
djui_hud_set_resolution(RESOLUTION_DJUI)
local w,h=120,8
local x=djui_hud_get_screen_width()*0.5-w*0.5
local y=djui_hud_get_screen_height()*0.84
local key=OF.util.asks(OF.input,"key_label")and OF.input.key_label("X")or"X"
OF.hud.labelled_bar(x,y+14,w,1-left/K.DASH_COOL,b7 and"accent"or"target",
OF.lang.t("Dash"),{h=h,figure=left>0 and OF.lang.fill("@s",tostring(math.ceil(left)))or key})
end
function mode.vanished(al)
if al==nil or al==0 then return false end
local current=OF.gamemodes.current()
if current==nil or current.key~=mode.key then return false end
local bb=OF.gamemodes.state()
if bb~=OF.gamemodes.ACTIVE and bb~=OF.gamemodes.MOMENT
and bb~=OF.gamemodes.RESULTS then
return false
end
return OF.gamemodes.role(al)==aH
end
function mode.hide_the_crushed(m)
if m==nil or not mode.vanished(m.playerIndex)then return false end
local bn=m.marioObj
if bn==nil or bn.header==nil or bn.header.gfx==nil
or bn.header.gfx.node==nil then
return false
end
local bT=bn.header.gfx.node
bT.flags=OF.util.add_flag(bT.flags or 0,aK)
return true
end
OF.gamemodes.hook("booksquirm",HOOK_MARIO_UPDATE,mode.hide_the_crushed)
mode.K=K
mode.STAGES=am
mode.DASH=ay
mode.wall_at=U
mode.wall_start=R
mode.tip_time=P
mode.floor_seconds=O
mode.floor_frames=ao
mode.stage_of=ai
mode.inside=inside
mode.wall_pose=aW
mode.landing_in=aS
mode.try_dash=a2
mode.stand_me_up=aG
mode.dash_left=aA
mode.act_gap_dash=az
mode.hole_glass=aQ
mode.hole_outline=ap
function mode.plan_of(n)return ad(OF.ring.at(),n)end
function mode.safe_at(n,x,z)
local at=OF.ring.at()
if at==nil then return nil end
return a4(at,n,x,z)
end
function mode.first_hold()return K.FIRST_HOLD end
function mode.foot_reach()return K.FOOT_REACH end
function mode.wall_kick_action()return aV end
function mode.refuse_wall_kick(m)return ax(m)end
function mode.floor_shape()return K.COLS,K.ROWS,K.CELL end
function mode.built()return S.built~=nil end
function mode.walls_lived()return S.walls end
function mode.deck_top()
local at=OF.ring.at()
if at==nil then return nil end
return G(at)
end
function mode.cell_spot(bd)
local at=OF.ring.at()
if at==nil or bd==nil or bd<1 or bd>K.CELLS then return nil end
local x,z=J(at,bd)
return x,G(at),z
end
function mode.footing()
if S.footing==nil then return nil end
return S.footing.x,S.footing.y,S.footing.z
end
function mode.drawn()
local out={}
for name,g in pairs(S.groups)do out[name]=g.used end
return out
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
{button="X",text="dash"},
},
rules="Be inside a hole of the glass wall when it lands - flattened and you are out. The last one standing wins.",
}
OF.gamemodes.register(mode)
