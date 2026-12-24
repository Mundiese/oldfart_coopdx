OF=OF or{}
OF.gravplanet=OF.gravplanet or{}
local G=OF.gravplanet
local M=OF.gravaxes
local aw,T,floor=math.sqrt,math.abs,math.floor
function G.map_here(key)return OF.mappacks.has(key)end
G.KEY="littlemoon"
G.RADIUS=2400
G.CENTRE={0,-2400,0}
G.ROCKS={
{0.73707,-0.41120,0.53632,190},
{-0.24848,-0.58960,-0.76852,156},
{0.47557,-0.87966,0.00643,142},
{-0.70545,0.18120,0.68521,153},
{0.53927,0.46028,-0.70522,188},
{0.77829,-0.36753,-0.50911,140},
{-0.72679,0.38870,-0.56629,192},
{-0.13215,-0.08653,-0.98745,195},
{-0.02488,0.30936,0.95062,159},
{-0.82446,-0.31641,-0.46920,151},
{-0.89907,0.26578,-0.34790,133},
{-0.14134,-0.84029,-0.52339,181},
}
G.SPAWNS={
{836,-148,0,0},
{-1033,-448,946,0},
{152,-749,-1738,0},
{1208,-1049,1576,0},
{-2127,-1349,-376,0},
{1925,-1649,-1225,0},
{-613,-1950,2279,0},
{-1105,-2250,-2127,0},
{2252,-2550,822,0},
{-2181,-2850,900,0},
{967,-3151,-2067,0},
{646,-3451,2061,0},
{-1718,-3751,-996,0},
{1704,-4051,-375,0},
{-805,-4352,1146,0},
{-107,-4652,-829,0},
}
for _,aG in ipairs(G.ROCKS)do
local n=math.sqrt(aG[1]*aG[1]+aG[2]*aG[2]+aG[3]*aG[3])
aG[1],aG[2],aG[3]=aG[1]/n,aG[2]/n,aG[3]/n
end
G.LAYOUT={
level="empty2",budget=40,faults=0,
planet=true,
look={sky="BACKGROUND_HAUNTED",music="SEQ_LEVEL_WATER",sky_dome="mondhimmel"},
pieces={},
spawns=G.SPAWNS,
survey={points=G.SPAWNS},
}
G.SETS={
[G.KEY]={planets={{key="moon",name="Little Moon",c=G.CENTRE,r=G.RADIUS,
geo="of_moon_geo",col="of_moon_col"}},stars={}},
}
G.LIFT=16000
G.CHART_SWITCH=-0.5
G.ROCK_TALL=170
G.free_body=nil
function G.tube_up(p,x,y,z)
local dy,dz=y-p.c[2],z-p.c[3]
local r=math.sqrt(dy*dy+dz*dz)
if r<1e-6 then return 0,1,0,0 end
return 0,dy/r,dz/r,r
end
local bn=2*math.pi
function G.tube_turn(q)
local a=2*math.atan(q[2],q[1])
return a-bn*math.floor(a/bn)
end
function G.tube_local(p,q,x,y,z)
local dy,dz=y-p.c[2],z-p.c[3]
local r=math.sqrt(dy*dy+dz*dz)
local at=math.atan(dz,dy)
local near=G.tube_turn(q)
at=at+bn*math.floor((near-at)/bn+0.5)
return x,p.bench[1]+r-p.r,p.bench[2]+p.r*at
end
function G.tube_world(p,x,y,z)
local at=(z-p.bench[2])/p.r
local rr=p.r+(y-p.bench[1])
return x,p.c[2]+rr*math.cos(at),p.c[3]+rr*math.sin(at)
end
local function ap(p,q)
local at=G.tube_turn(q)
return 0,p.c[2]+p.r*math.cos(at),p.c[3]+p.r*math.sin(at),
0,p.bench[1],p.bench[2]+p.r*at
end
function G.cam_local(q,x,y,z,k)
local p=G.planet(k or 1)
if not p.tube then return G.to_local(q,x,y,z,k)end
local eo,ep,eq,er,es,et=ap(p,q)
local dx,dy,dz=M.quat_rotate(q[1],-q[2],-q[3],-q[4],x-eo,y-ep,z-eq)
return er+dx,es+dy,et+dz
end
function G.cam_world(q,x,y,z,k)
local p=G.planet(k or 1)
if not p.tube then return G.to_world(q,x,y,z,k)end
local eu,ev,ew,ex,ey,ez=ap(p,q)
local dx,dy,dz=M.quat_rotate(q[1],q[2],q[3],q[4],x-ex,y-ey,z-ez)
return eu+dx,ev+dy,ew+dz
end
function G.stand_tube(key,p)
G.take()
p.props=p.props or{}
G.SETS[key]={planets={p},stars={}}
G.set=key
G.on=true
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
G.standLevel=np~=nil and np.currLevelNum or nil
G.standArea=np~=nil and np.currAreaIndex or nil
return true
end
G.on=false
G.set=nil
G.FREE=G.FREE or{}
function G.flat()
if not G.on then return false end
local b2=OF.gamemodes
if b2==nil or type(b2.current)~="function"or type(b2.state)~="function"then return false end
local mode=b2.current()
if mode==nil or mode.flatWorld~=true then return false end
local s=b2.state()
if s==nil or s==b2.OFF or s==b2.LOBBY then return false end
if type(b2.hears_round)=="function"and not b2.hears_round()then return false end
return true
end
function G.live()
if G.on~=true then return false end
if G.standLevel~=nil then
local cB=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cB~=nil and(cB.currLevelNum~=G.standLevel or cB.currAreaIndex~=G.standArea)then
G.moonObject,G.moonHandle=nil,nil
for _,bK in pairs(G.slots)do bK.obj,bK.handle=nil,nil end
G.take()
return false
end
end
return not G.flat()
end
G.IDENTITY={1,0,0,0}
G.st={}
for i=0,MAX_PLAYERS-1 do
G.st[i]={open=false,q={1,0,0,0},up={0,1,0},la={0,0,0},lastWorld={0,0,0},
hit=nil,drawn=false,k=1}
end
function G.planets()
local s=G.SETS[G.set or G.KEY]
return s~=nil and s.planets or G.SETS[G.KEY].planets
end
function G.span()
if not G.on then return 0 end
local list,most=G.planets(),0
for i=1,#list do
for j=i,#list do
local a,b=list[i],list[j]
local d=math.sqrt((a.c[1]-b.c[1])^2+(a.c[2]-b.c[2])^2+(a.c[3]-b.c[3])^2)+a.r+b.r
if d>most then most=d end
end
end
return most
end
local function a9(b3,b4,b5,b6,b7,b8,by,b9)
return b3*b7-b4*b8-b5*by-b6*b9,
b3*b8+b4*b7+b5*b9-b6*by,
b3*by-b4*b9+b5*b7+b6*b8,
b3*b9+b4*by-b5*b8+b6*b7
end
G.qmul=a9
function G.chart(c9,cC,da)
if cC>=G.CHART_SWITCH then
return M.quat_norm(1+cC,da,0,-c9)
end
local w,x,y,z=M.quat_norm(1-cC,-da,0,c9)
return a9(w,x,y,z,0,1,0,0)
end
local function aj(q,x,y,z)
return M.quat_rotate(q[1],q[2],q[3],q[4],x,y,z)
end
local function aH(q,x,y,z)
return M.quat_rotate(q[1],-q[2],-q[3],-q[4],x,y,z)
end
function G.world_vec(i,x,y,z)
local ca=G.st[i]
if ca==nil or ca.q==nil or ca.free then return x,y,z end
return aj(ca.q,x,y,z)
end
local function O(k)
local list=G.planets()
return list[k]or list[1]
end
G.planet=O
function G.to_local(q,x,y,z,k)
local p=O(k or 1)
if p.tube then return G.tube_local(p,q,x,y,z)end
local c=p.c
local eA,eB,eC=aH(q,x-c[1],y-c[2],z-c[3])
return eA+c[1],eB+c[2]+G.LIFT,eC+c[3]
end
function G.to_world(q,x,y,z,k)
local p=O(k or 1)
if p.tube then return G.tube_world(p,x,y,z)end
local c=p.c
local eD,eE,eF=aj(q,x-c[1],y-c[2]-G.LIFT,z-c[3])
return eD+c[1],eE+c[2],eF+c[3]
end
function G.up_of(x,y,z,k)
local p=O(k or 1)
if p.tube then
local eG,eH,eI,r=G.tube_up(p,x,y,z)
return eG,eH,eI,r
end
local c=p.c
local eJ,eK,eM,r=M.norm(x-c[1],y-c[2],z-c[3])
if r==0 then return 0,1,0,0 end
return eJ,eK,eM,r
end
function G.planet_of(x,y,z)
local list=G.planets()
local best,db,co,cp,cq,dc=math.huge,1,0,1,0,0
for k,p in ipairs(list)do
local c=p.c
local cb,cc,cd,r
if p.tube then cb,cc,cd,r=G.tube_up(p,x,y,z)
else cb,cc,cd,r=M.norm(x-c[1],y-c[2],z-c[3])end
local cr=r-p.r
if cr<best then
best,db=cr,k
if r==0 then cb,cc,cd=0,1,0 end
co,cp,cq,dc=cb,cc,cd,r
end
end
return db,co,cp,cq,dc
end
local function P(from,to,yaw)
local eN,eO=M.yaw_dir(yaw)
local eP,eQ,eR=aj(from,eN,0,eO)
local eS,_,eT=aH(to,eP,eQ,eR)
return M.yaw_of(eS,eT)or yaw
end
G.reyaw=P
local function bo(from,to,x,y,z)
local eU,eV,eW=aj(from,x,y,z)
return aH(to,eU,eV,eW)
end
local function X(i)
if i==0 then return true end
local a,b=gNetworkPlayers[0],gNetworkPlayers[i]
return a~=nil and b~=nil and b.connected and a.currLevelNum==b.currLevelNum
and a.currAreaIndex==b.currAreaIndex
end
G.slots={}
local function bp(o)
return o~=nil and o~=false and OF.util.owns(o)
end
local function aq(o)
if o==nil then return end
local aB=G.slots[o.oBehParams]
if aB==nil or(aB.obj~=false and aB.obj~=o)then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local cs=o.header~=nil and o.header.gfx or nil
if cs~=nil then cs.skipInViewCheck=true end
if aB.handle==nil and o.collisionData~=nil and G.load_turn(o.oBehParams)then
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
G.loadingCollision=aB.bench and"bench"or"drawn"
aB.handle=OF.util.optional("load_static_object_collision",nil)or false
G.loadingCollision=false
end
end
G.loadingCollision=false
G.COL_PARTS={}
G.loadOrder={}
G.loadStamp=-1
function G.load_turn(n)
local order=G.loadOrder
local ba=nil
for _,k in ipairs(order)do
local bL=G.slots[k]
if bL~=nil and bL.handle==nil then ba=k break end
end
if ba~=nil and ba~=n then return false end
local now=G.tick or 0
if now==G.loadStamp then return false end
G.loadStamp=now
return true
end
function G.plan_loads()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local list=G.planets()
local near={}
for k,p in ipairs(list)do
local d=0
if m~=nil and m.pos~=nil then
local c=p.c
local dx,dy,dz=m.pos.x-c[1],m.pos.y-c[2],m.pos.z-c[3]
d=math.sqrt(dx*dx+dy*dy+dz*dz)-p.r
end
near[#near+1]={k=k,d=d}
end
table.sort(near,function(a,b)if a.d~=b.d then return a.d<b.d end return a.k<b.k end)
local order={}
for pass=1,2 do
for _,e in ipairs(near)do
for n,bb in ipairs(G.slots)do
if bb.k==e.k and bb.col~=nil and(bb.bench==true)==(pass==1)then
order[#order+1]=n
end
end
end
end
G.loadOrder=order
G.loadStamp=-1
return order
end
local function aO(o)
if o==nil then return end
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=32000
o.oCollisionDistance=32000
local bd=G.slots[o.oBehParams]
if bd~=nil and bd.col~=nil then
o.collisionData=OF.util.optional("smlua_collision_util_get",nil,bd.col)
end
aq(o)
end
if type(hook_behavior)=="function"then
G.MOON=hook_behavior(nil,OBJ_LIST_SURFACE,false,aO,aq,"of little moon")
end
G.moonObject,G.moonHandle=nil,nil
local function aa()
local s=G.slots[1]
G.moonObject=s~=nil and s.obj or nil
G.moonHandle=s~=nil and s.handle or nil
end
local function aT(n,model,x,y,z)
local bf=G.slots[n]
bf.obj=false
local o=OF.slots.spawn_non_sync(G.MOON,model,x,y,z,function(bq)
bq.oBehParams=n
bf.obj=bq
bq.oFaceAngleYaw,bq.oMoveAngleYaw=0,0
end)
bf.obj=o
return o
end
function G.stand(key)
G.take()
key=key or G.KEY
if not G.map_here(key)then return false end
if G.SETS[key]==nil then key=G.KEY end
G.set=key
G.on=true
local ce=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
G.standLevel=ce~=nil and ce.currLevelNum or nil
G.standArea=ce~=nil and ce.currAreaIndex or nil
if G.MOON==nil or type(smlua_model_util_get_id)~="function"then return false end
local all=true
local list={}
for k,p in ipairs(G.planets())do
local parts=G.COL_PARTS[p.col]or 1
local c=p.c
list[#list+1]={slot={k=k,col=parts==1 and p.col or nil,obj=nil,handle=nil},
model=smlua_model_util_get_id(p.geo),at={c[1],c[2],c[3]}}
for part=1,parts do
local col=parts==1 and p.col or(p.col.."_"..part)
if parts>1 then
list[#list+1]={slot={k=k,col=col,obj=nil,handle=nil,part=part},
model=E_MODEL_NONE or 0,at={c[1],c[2],c[3]}}
end
list[#list+1]={slot={k=k,col=col,obj=nil,handle=nil,bench=true,part=part},
model=E_MODEL_NONE or 0,at={c[1],c[2]+G.LIFT,c[3]}}
end
end
for n,e in ipairs(list)do G.slots[n]=e.slot end
G.plan_loads()
for n,e in ipairs(list)do
all=aT(n,e.model,e.at[1],e.at[2],e.at[3])~=nil and all
end
aa()
return all
end
function G.take()
for n,aC in pairs(G.slots)do
if aC.handle and OF.util.alive(aC.handle)then
OF.util.optional("remove_static_object_collision",nil,aC.handle)
end
if aC.obj and bp(aC.obj)then OF.util.optional("obj_mark_for_deletion",nil,aC.obj)end
G.slots[n]=nil
end
aa()
G.roundProps={}
G.on=false
G.set=nil
G.standLevel,G.standArea=nil,nil
G.cam_release()
for i=0,MAX_PLAYERS-1 do
local eX=G.st[i]
eX.open=false
G.untilt(i)
end
end
G.tick=0
function G.keep()
if not G.on then return end
G.tick=G.tick+1
if G.tick%30~=0 then return end
for _,cD in pairs(G.slots)do
if not bp(cD.obj)then
G.stand(G.set)
return
end
end
end
local function ag(m,d)
m.floorHeight=m.floorHeight+d
m.ceilHeight=m.ceilHeight+d
m.peakHeight=m.peakHeight+d
end
local ab=nil
local function aJ(o,q,k)
o.oPosX,o.oPosY,o.oPosZ=G.to_local(q,o.oPosX,o.oPosY,o.oPosZ,k)
end
local function aE(o,q,k)
o.oPosX,o.oPosY,o.oPosZ=G.to_world(q,o.oPosX,o.oPosY,o.oPosZ,k)
end
local function N()
local c=ab
if c==nil then return end
ab=nil
aE(c.o,c.q,c.k)
if c.mo~=nil and c.mo~=c.o then aE(c.mo,c.q,c.k)end
end
G.release_carried=N
G.window=nil
G.RELIEF_FULL=700
G.RELIEF_GONE=1700
local function ay(e0,e1,x)
if e1==e0 then return x>=e1 and 1 or 0 end
local t=(x-e0)/(e1-e0)
if t<0 then t=0 elseif t>1 then t=1 end
return t*t*(3-2*t)
end
function G.ground_h(k,eY,eZ,e_)
return G.relief_h(O(k),eY,eZ,e_)
end
function G.relief_h(p,e2,e3,e4)
local bM=p.relief
if bM==nil then return 0 end
local gR,h=p.r,0
for i=1,#bM do
local f=bM[i]
local dd=e2*f[1]+e3*f[2]+e4*f[3]
if dd>f.cosr then
local s=gR*math.acos(math.min(1,dd))
local kind,R,a,b,c=f[4],f[5],f[6],f[7],f[8]
if kind==1 then
local t=s/R
h=h+a*(1-t*t)^2
elseif kind==2 then
local x=(s-0.84*R)/(0.16*R)
local rim=0
if math.abs(x)<1 then rim=b*(1-x*x)^2 end
h=h-a*(1-ay(c*R,0.72*R,s))+rim
elseif kind==3 then
h=h+a*(1-ay(R-b,R,s))
elseif kind==4 then
h=h+a*(1-s/R)^1.6-c*(1-ay(0.45*b,b,s))
elseif kind==5 then
h=h+a*ay(b-c,b,s)*(1-ay(R-c,R,s))
end
end
end
return h
end
function G.world_alt(a,h)
if h==0 or a>=G.RELIEF_GONE then return a end
if a<=G.RELIEF_FULL then return a+h end
return a+h*(G.RELIEF_GONE-a)/(G.RELIEF_GONE-G.RELIEF_FULL)
end
function G.bench_alt(w,h)
if h==0 or w>=G.RELIEF_GONE then return w end
if w<=G.RELIEF_FULL+h then return w-h end
local D=G.RELIEF_GONE-G.RELIEF_FULL
return(w-h*G.RELIEF_GONE/D)/(1-h/D)
end
local function ah(m)
if not G.on then return end
N()
local i=m.playerIndex
local aK=G.st[i]
if aK==nil or not X(i)or OF.act.of(m)==0 then return end
if G.FREE[OF.ragdoll and OF.ragdoll.ACTION or-1]~=true and OF.ragdoll~=nil and OF.ragdoll.ACTION~=nil then
G.FREE[OF.ragdoll.ACTION]=true
end
if G.FREE[OF.act.of(m)]or G.flat()or(G.free_body~=nil and G.free_body(i))then
if not aK.free then
aK.free,aK.drawn=true,false
G.untilt(i)
local o=m.marioObj
if o~=nil then o.header.gfx.shadowInvisible=false end
end
if i==0 then
G.cam_release()
G.cam.lastAt=nil
end
return
end
local p=m.pos
local k,de,df,dg,r=G.planet_of(p.x,p.y,p.z)
if r<1 then return end
local w,x,y,z=G.chart(de,df,dg)
local q=aK.q
q[1],q[2],q[3],q[4]=w,x,y,z
if aK.free then
aK.free=false
local v=m.vel
v.x,v.y,v.z=aH(q,v.x,v.y,v.z)
m.faceAngle.y=P(G.IDENTITY,q,m.faceAngle.y)
m.intendedYaw=m.faceAngle.y
end
aK.k=k
local pl=O(k)
local c=pl.c
local h=G.ground_h(k,de,df,dg)
local rl=r
if h~=0 then rl=pl.r+G.bench_alt(r-pl.r,h)end
local lx,ly,lz=c[1],c[2]+G.LIFT+rl,c[3]
if pl.tube then lx,ly,lz=G.tube_local(pl,q,p.x,p.y,p.z)end
ag(m,ly-p.y)
p.x,p.y,p.z=lx,ly,lz
aK.open=true
aK.r=r
G.window=m
local o=m.marioObj
if o~=nil then
local aR=o.header.gfx
aR.pos.x,aR.pos.y,aR.pos.z=lx,ly,lz
local la=aK.la
aR.angle.x,aR.angle.y,aR.angle.z=la[1],la[2],la[3]
end
end
G.before_update=ah
G.roundProps={}
function G.round_prop(key,x,y,z,cf,cE)
if key==nil then return end
if x==nil then G.roundProps[key]=nil return end
local k,e5,e6,e7=G.planet_of(x,y,z)
G.roundProps[key]={e5,e6,e7,cf,cE,k=k}
end
local function bg(rk,cF,cG,cH,over,gS)
local d=cF*rk[1]+cG*rk[2]+cH*rk[3]
local want=rk[4]/gS
if over<=(rk[5]or G.ROCK_TALL)and d>math.cos(want)then
local tx,ty,tz=cF-rk[1]*d,cG-rk[2]*d,cH-rk[3]*d
local tl=aw(tx*tx+ty*ty+tz*tz)
if tl<1e-6 then tx,ty,tz,tl=rk[3],0,-rk[1],aw(rk[1]*rk[1]+rk[3]*rk[3])end
if tl<1e-6 then tx,ty,tz,tl=1,0,0,1 end
tx,ty,tz=tx/tl,ty/tl,tz/tl
local cI,sw=math.cos(want),math.sin(want)
return rk[1]*cI+tx*sw,rk[2]*cI+ty*sw,rk[3]*cI+tz*sw,true
end
return cF,cG,cH,false
end
function G.push_out_of_rocks(bD,bE,bF,r,k)
local p=O(k or 1)
local e8=p.r
local over=r-e8
local az=false
for _,dh in pairs(G.roundProps)do
if dh.k==(k or 1)then
local ct
bD,bE,bF,ct=bg(dh,bD,bE,bF,over,e8)
az=az or ct
end
end
for _,ak in ipairs(p.props or G.ROCKS)do
local d=bD*ak[1]+bE*ak[2]+bF*ak[3]
local want=ak[4]/e8
if over<=(ak[5]or G.ROCK_TALL)and d>math.cos(want)then
local bh,bi,bj=bD-ak[1]*d,bE-ak[2]*d,bF-ak[3]*d
local bk=aw(bh*bh+bi*bi+bj*bj)
if bk<1e-6 then bh,bi,bj,bk=ak[3],0,-ak[1],aw(ak[1]*ak[1]+ak[3]*ak[3])end
if bk<1e-6 then bh,bi,bj,bk=1,0,0,1 end
bh,bi,bj=bh/bk,bi/bk,bj/bk
local cJ,cK=math.cos(want),math.sin(want)
bD,bE,bF=ak[1]*cJ+bh*cK,ak[2]*cJ+bi*cK,ak[3]*cJ+bj*cK
az=true
end
end
return bD,bE,bF,az
end
local function aP(m,cL,cM)
local o=m.marioObj
if o==nil then return end
if cL.hit==nil then cL.hit={o.hitboxRadius,o.hitboxDownOffset}end
local h=o.hitboxHeight
local cN=aw(math.max(0,1-cM*cM))
o.hitboxRadius=cL.hit[1]+h*0.5*cN
o.hitboxDownOffset=h*0.5*(1-cM)
end
function G.untilt(i)
local bl=G.st[i]
local m=gMarioStates[i]
if bl==nil or bl.hit==nil or m==nil or m.marioObj==nil then
if bl~=nil then bl.hit=nil end
return
end
m.marioObj.hitboxRadius=bl.hit[1]
m.marioObj.hitboxDownOffset=bl.hit[2]
bl.hit=nil
end
local ax=0x1800
G.KEEP_SLIDE=G.KEEP_SLIDE or{}
local function al(m)
if not G.on then return end
N()
local i=m.playerIndex
local aD=G.st[i]
if aD==nil or not aD.open then return end
aD.open=false
if G.window==m then G.window=nil end
local q=aD.q
local p=m.pos
local di,cO,dj=p.x,p.y,p.z
local o=m.marioObj
local cu,cv,cw=0,0,0
if o~=nil then
local gp=o.header.gfx.pos
cu,cv,cw=aj(q,gp.x-di,gp.y-cO,gp.z-dj)
end
local wx,wy,wz=G.to_world(q,di,cO,dj,aD.k)
local k,bG,uy,bH,r=G.planet_of(wx,wy,wz)
local cP=O(k)
local ek=cP.r
local moved=false
if r<ek-40 and not cP.tube then r,moved=ek+2,true end
local a0
bG,uy,bH,a0=G.push_out_of_rocks(bG,uy,bH,r,k)
local h=G.ground_h(k,bG,uy,bH)
if a0 or moved or h~=0 then
local c=cP.c
local rw=ek+G.world_alt(r-ek,h)
wx,wy,wz=c[1]+bG*rw,c[2]+uy*rw,c[3]+bH*rw
end
p.x,p.y,p.z=wx,wy,wz
ag(m,wy-cO)
local nw,nx,ny,nz=G.chart(bG,uy,bH)
local nq={nw,nx,ny,nz}
local v=m.vel
v.x,v.y,v.z=bo(q,nq,v.x,v.y,v.z)
if not G.KEEP_SLIDE[OF.act.of(m)]then
local e9,_,fa=bo(q,nq,m.slideVelX,0,m.slideVelZ)
m.slideVelX,m.slideVelZ=e9,fa
end
m.slideYaw=P(q,nq,m.slideYaw)
m.faceAngle.y=P(q,nq,m.faceAngle.y)
m.intendedYaw=P(q,nq,m.intendedYaw)
if i==0 and gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then
gFirstPersonCamera.yaw=M.s16(P(q,nq,gFirstPersonCamera.yaw))
end
aD.up[1],aD.up[2],aD.up[3]=bG,uy,bH
aD.k=k
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=wx,wy,wz
local aF=o.header.gfx
aF.pos.x,aF.pos.y,aF.pos.z=wx+cu,wy+cv,wz+cw
if aF.throwMatrix~=nil then aF.throwMatrix=nil end
local a=aF.angle
local cQ=aD.la
cQ[1],cQ[2],cQ[3]=a.x,P(q,nq,a.y),a.z
local fc,fd,fe,ff,by,fg,fh,fi,fj=M.quat_axes(q[1],q[2],q[3],q[4])
local aI,yaw,aU=M.world_euler({fc,fd,fe},{ff,by,fg},{fh,fi,fj},a.x,a.y,a.z)
local lw=aD.lastWorld
if T(M.s16(yaw-lw[2]))>ax or T(M.s16(aU-lw[3]))>ax
or T(M.s16(aI-lw[1]))>ax then
local pa=aF.prevAngle
if pa~=nil then pa.x,pa.y,pa.z=aI,yaw,aU end
end
lw[1],lw[2],lw[3]=aI,yaw,aU
a.x,a.y,a.z=aI,yaw,aU
aF.shadowInvisible=uy<0.97
aP(m,aD,uy)
aD.drawn=true
end
if i==0 then
G.cam_follow(m,nq)
end
end
G.after_update=al
hook_event(HOOK_BEFORE_MARIO_UPDATE,ah)
local ad=nil
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE)or nil
if chain~=nil then ad=chain[#chain]end
end
hook_event(HOOK_MARIO_UPDATE,al)
local am=nil
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_MARIO_UPDATE)or nil
if chain~=nil then am=chain[#chain]end
end
G.hookLinks={before=ad,after=am}
function G.order_hooks()
local el=OF.gravplayer
if OF.hook_chain==nil or el==nil or type(el.move_link)~="function"then return false end
local a=el.move_link(OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE),ad,false)
local b=el.move_link(OF.hook_chain(HOOK_MARIO_UPDATE),am,true)
return a and b
end
hook_event(HOOK_ON_MODS_LOADED,function()G.order_hooks()end)
function G.allow_interact(m,o,bN)
if ab==nil and not G.on then return end
N()
local w=G.window
if w==nil or w~=m or o==nil then return end
local dl=G.st[m.playerIndex]
local q,k=dl.q,dl.k
aJ(o,q,k)
local mo=m.marioObj
if mo~=nil and mo~=o then aJ(mo,q,k)end
ab={o=o,mo=mo,q={q[1],q[2],q[3],q[4]},k=k}
end
function G.interacted()
if ab~=nil then N()end
end
function G.tag_up(i)
if not G.live()then return nil end
local cR=G.st[i]
if cR==nil or not cR.drawn or not X(i)then return nil end
local u=cR.up
if u[2]>0.9999 then return nil end
return u[1],u[2],u[3]
end
function G.body_up(i)
if not G.live()then return 0,1,0 end
local m=gMarioStates[i]
if m==nil or m.pos==nil or not X(i)then return 0,1,0 end
local cS=G.st[i]
if cS~=nil and cS.open then
local u=cS.up
return u[1],u[2],u[3]
end
local _,fk,fl,fm=G.planet_of(m.pos.x,m.pos.y,m.pos.z)
return fk,fl,fm
end
function G.lean_q(i)
if not G.on or i==nil then return nil end
local dm=G.st[i]
if dm==nil or dm.free or G.flat()then return nil end
local m=gMarioStates[i]
if m==nil or m.pos==nil or not X(i)then return nil end
local _,fo,dn,fp,r=G.planet_of(m.pos.x,m.pos.y,m.pos.z)
if r<1 or dn>0.99999 then return nil end
return G.chart(fo,dn,fp)
end
function G.lean_angles(i,br,yaw,bO)
local w,x,y,z=G.lean_q(i)
if w==nil then return br,yaw,bO end
local fq,fs,ft,fu,by,fv,fw,fB,fC=M.quat_axes(w,x,y,z)
return M.world_euler({fq,fs,ft},{fu,by,fv},{fw,fB,fC},br or 0,yaw or 0,bO or 0)
end
function G.lean_vec(i,vx,vy,vz)
local w,x,y,z=G.lean_q(i)
if w==nil then return vx,vy,vz end
return M.quat_rotate(w,x,y,z,vx,vy,vz)
end
function G.lean_point(i,dp,py,dq)
local w,x,y,z=G.lean_q(i)
if w==nil then return dp,py,dq end
local p=gMarioStates[i].pos
local dx,dy,dz=M.quat_rotate(w,x,y,z,dp-p.x,py-p.y,dq-p.z)
return p.x+dx,p.y+dy,p.z+dz
end
function G.down_at(x,y,z)
if not G.on or G.flat()then return 0,-1,0 end
local _,fD,fE,fF,r=G.planet_of(x,y,z)
if r<1 then return 0,-1,0 end
return-fD,-fE,-fF
end
G.flying=setmetatable({},{__mode="k"})
function G.fly_step(o,bI,a1,cT)
if o==nil or not G.on or G.flat()then return true end
local ai=G.flying[o]
local aV=tonumber(o.oTimer)or 0
if ai==nil or aV<(ai.t or 0)then
ai={yaw=tonumber(o.oMoveAngleYaw)or 0,vf=tonumber(o.oForwardVel)or 0,
vu=tonumber(o.oVelY)or 0,t=aV}
G.flying[o]=ai
end
ai.t=aV
o.oForwardVel,o.oVelY,o.oGravity=0,0,0
local x,y,z=o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0
local k,fG,fH,fI,r=G.planet_of(x,y,z)
if r<1 then return true end
local w,qx,qy,qz=G.chart(fG,fH,fI)
local dx,dy,dz=M.quat_rotate(w,qx,qy,qz,sins(ai.yaw)*ai.vf,ai.vu,coss(ai.yaw)*ai.vf)
x,y,z=x+dx,y+dy,z+dz
ai.vu=ai.vu-(bI or 4)
local nk,bP,bQ,bR,nr=G.planet_of(x,y,z)
local dr=O(nk)
local ground=dr.r+G.ground_h(nk,bP,bQ,bR)+(cT or 0)
if nr<ground then
if a1==nil and ai.vu<0 then return false end
local c=dr.c
x,y,z=c[1]+bP*ground,c[2]+bQ*ground,c[3]+bR*ground
if ai.vu<0 then ai.vu=math.max(-ai.vu*0.6,a1)end
end
local fJ={G.chart(bP,bQ,bR)}
ai.yaw=P({w,qx,qy,qz},fJ,ai.yaw)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
local a2=o.header~=nil and o.header.gfx or nil
if a2~=nil and a2.pos~=nil then a2.pos.x,a2.pos.y,a2.pos.z=x,y,z end
return true
end
function G.roll_step(st,bJ)
local k,fK,fL,fM,r=G.planet_of(st.x,st.y,st.z)
if r<1 then return 0,1,0 end
local w,dt,du,dv=G.chart(fK,fL,fM)
local dx,dy,dz=M.quat_rotate(w,dt,du,dv,sins(st.yaw)*st.speed,st.vy or 0,coss(st.yaw)*st.speed)
local x,y,z=st.x+dx,st.y+dy,st.z+dz
st.vy=(st.vy or 0)-(bJ or 4)
local nk,bs,bt,bu,fN=G.planet_of(x,y,z)
local dw=O(nk)
local ground=dw.r+G.ground_h(nk,bs,bt,bu)
if fN<=ground then
local c=dw.c
x,y,z=c[1]+bs*ground,c[2]+bt*ground,c[3]+bu*ground
st.vy=0
end
st.yaw=P({w,dt,du,dv},{G.chart(bs,bt,bu)},st.yaw)
st.x,st.y,st.z=x,y,z
return bs,bt,bu
end
local function ae(x,y,z)
if not G.on or G.flat()then return nil end
local _,fO,dA,fP,r=G.planet_of(x,y,z)
if r<1 or dA>0.99999 then return nil end
return G.chart(fO,dA,fP)
end
function G.up_at(x,y,z)
if not G.on or G.flat()then return 0,1,0 end
local _,fQ,fR,fS,r=G.planet_of(x,y,z)
if r<1 then return 0,1,0 end
return fQ,fR,fS
end
function G.chart_vec(x,y,z,dB,dC,dD)
local w,fT,fU,fV=ae(x,y,z)
if w==nil then return dB,dC,dD end
return M.quat_rotate(w,fT,fU,fV,dB,dC,dD)
end
function G.unchart_vec(x,y,z,dE,dF,dG)
local w,fW,fX,fY=ae(x,y,z)
if w==nil then return dE,dF,dG end
return M.quat_rotate(w,-fW,-fX,-fY,dE,dF,dG)
end
function G.reheading(x0,y0,z0,x1,y1,z1,yaw)
local a={ae(x0,y0,z0)}
local b={ae(x1,y1,z1)}
if a[1]==nil or b[1]==nil then return yaw end
return P(a,b,yaw)
end
function G.in_window(m)
if m==nil or G.window~=m then return false end
local dH=G.st[m.playerIndex or 0]
return dH~=nil and dH.open==true
end
function G.window_to_world(m,x,y,z)
if not G.in_window(m)then return x,y,z end
local dI=G.st[m.playerIndex or 0]
return G.to_world(dI.q,x,y,z,dI.k)
end
function G.window_point(m,x,y,z)
if m==nil or G.window~=m then return x,y,z end
local cg=G.st[m.playerIndex or 0]
if cg==nil or not cg.open then return x,y,z end
return G.to_local(cg.q,x,y,z,cg.k)
end
function G.stand_on(o,x,y,z,aW,yaw)
if o==nil then return end
if not G.live()then
o.oPosX,o.oPosY,o.oPosZ=x,y+aW,z
o.oFaceAngleYaw=yaw
return
end
local _,dJ,dK,dL=G.planet_of(x,y,z)
o.oPosX,o.oPosY,o.oPosZ=x+dJ*aW,y+dK*aW,z+dL*aW
local qw,fZ,f_,f0=G.chart(dJ,dK,dL)
local f1,f2,f3,f4,by,f5,f6,f7,f8=M.quat_axes(qw,fZ,f_,f0)
local ch,cU,cV=M.world_euler({f1,f2,f3},{f4,by,f5},{f6,f7,f8},0,M.s16(yaw),0)
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=ch,cU,cV
end
hook_event(HOOK_ON_WARP,function()
if not G.on then return end
N()
end)
G.cam={owned=false,q={1,0,0,0},k=1,vpos=nil,vfocus=nil,vroll=0,wrote=nil,
lastRoll=nil}
local J=G.cam
local a3=0x800
G.CAM_SWING=0.09
local function ao()
local cA=OF.gravcam
return cA~=nil and cA.lakitu_ok(gLakituState)
end
local function aL()
local bS=OF.gravcam
if bS==nil or type(bS.camera_free)~="function"then return false end
return bS.camera_free()
end
local function a4(fn)
local bT=OF.gravcam
if bT==nil or type(bT.state_vecs)~="function"then return end
for _,v in ipairs(bT.state_vecs())do
v.x,v.y,v.z=fn(v.x,v.y,v.z)
end
for _,v in pairs({J.vpos,J.vfocus})do
v[1],v[2],v[3]=fn(v[1],v[2],v[3])
end
end
local function aM()
local m=gMarioStates~=nil and gMarioStates[0]or nil
return m~=nil and m.area~=nil and m.area.camera or nil
end
local function U(q,k)
local c=aM()
if c==nil or c.areaCenX==nil then return end
local key=c._pointer or c
if J.cenKey~=key or J.cenW==nil then
J.cenKey,J.cenW=key,{c.areaCenX,c.areaCenY,c.areaCenZ}
end
local w=J.cenW
c.areaCenX,c.areaCenY,c.areaCenZ=G.cam_local(q,w[1],w[2],w[3],k)
local bU,L=OF.gravcam,gLakituState
if bU~=nil and type(bU.WORLD_MODES)=="table"and L~=nil and bU.WORLD_MODES[L.mode]then
local free=CAMERA_MODE_FREE_ROAM or 0x0A
L.mode=free
c.mode=free
end
end
local function av()
local c=aM()
local w=J.cenW
if c~=nil and w~=nil and(c._pointer or c)==J.cenKey then
c.areaCenX,c.areaCenY,c.areaCenZ=w[1],w[2],w[3]
end
J.cenKey,J.cenW=nil,nil
end
G.carry_centre,G.centre_back=U,av
local function aQ(q,k)
local L=gLakituState
J.q={q[1],q[2],q[3],q[4]}
J.k=k or 1
J.vpos={G.cam_local(J.q,L.pos.x,L.pos.y,L.pos.z,J.k)}
J.vfocus={G.cam_local(J.q,L.focus.x,L.focus.y,L.focus.z,J.k)}
J.vroll=0
local bV=OF.gravcam
if bV~=nil and type(bV.state_vecs)=="function"then
for _,v in ipairs(bV.state_vecs())do
v.x,v.y,v.z=G.cam_local(J.q,v.x,v.y,v.z,J.k)
end
end
J.wrote,J.lastRoll=nil,nil
J.cenKey,J.cenW=nil,nil
U(J.q,J.k)
J.owned=true
end
function G.cam_release()
if not J.owned then return end
local q,k=J.q,J.k
if gLakituState~=nil and ao()then
local bW=OF.gravcam
if bW~=nil and type(bW.state_vecs)=="function"then
for _,v in ipairs(bW.state_vecs())do
v.x,v.y,v.z=G.cam_world(q,v.x,v.y,v.z,k)
end
end
if J.wrote==nil and J.vpos~=nil then
local L=gLakituState
L.pos.x,L.pos.y,L.pos.z=G.cam_world(q,J.vpos[1],J.vpos[2],J.vpos[3],k)
L.focus.x,L.focus.y,L.focus.z=G.cam_world(q,J.vfocus[1],J.vfocus[2],J.vfocus[3],k)
end
gLakituState.roll=0
end
av()
J.owned=false
J.vpos,J.vfocus,J.wrote,J.lastRoll=nil,nil,nil,nil
J.q={1,0,0,0}
J.k=1
end
local function bw(dM,dN,dO,dP,by,dQ,most,ci,cj,ck)
local d=dM*dP+dN*by+dO*dQ
local cx,cy,cz=M.cross(dM,dN,dO,dP,by,dQ)
local s=aw(cx*cx+cy*cy+cz*cz)
local aX=math.atan(s,d)
if aX<1e-6 then return 1,0,0,0 end
if s<1e-6 then cx,cy,cz,s=ci,cj,ck,1 end
local a=math.min(aX,most or aX)
local h=math.sin(a*0.5)/s
return math.cos(a*0.5),cx*h,cy*h,cz*h
end
G.swing=bw
G.TELEPORT=600
function G.cam_follow(m,dR)
if not aL()or not ao()then
G.cam_release()
J.lastAt=nil
return
end
local bX=G.st[0]
local p=m.pos
local aY=J.lastAt
local a5=false
if aY~=nil then
local dx,dy,dz=p.x-aY[1],p.y-aY[2],p.z-aY[3]
a5=dx*dx+dy*dy+dz*dz>G.TELEPORT*G.TELEPORT
end
J.lastAt={p.x,p.y,p.z}
if a5 and J.owned then
G.cam_release()
J.lastAt={p.x,p.y,p.z}
if m.area~=nil and m.area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,m.area.camera)
end
if gLakituState~=nil and type(get_global_timer)=="function"then
gLakituState.skipCameraInterpolationTimestamp=get_global_timer()
end
end
if not J.owned then aQ(dR,bX.k)end
local q,cW=J.q,J.k
local dS,dT,dU=aj(q,0,1,0)
local f9,ga,gb=bX.up[1],bX.up[2],bX.up[3]
local rx,ry,rz=aj(q,1,0,0)
local gc,gd,ge,gf=bw(dS,dT,dU,f9,ga,gb,G.CAM_SWING,rx,ry,rz)
local nw,gg,gh,gi=M.quat_norm(a9(gc,gd,ge,gf,q[1],q[2],q[3],q[4]))
local old={q[1],q[2],q[3],q[4]}
local new={nw,gg,gh,gi}
local aZ=bX.k
a4(function(x,y,z)
local gj,gk,gl=G.cam_world(old,x,y,z,cW)
return G.cam_local(new,gj,gk,gl,aZ)
end)
J.q=new
J.k=aZ
U(new,aZ)
local L=gLakituState
local w=J.wrote
if w~=nil and J.vpos~=nil and T(L.pos.x-w[1])<0.5 and T(L.pos.y-w[2])<0.5
and T(L.pos.z-w[3])<0.5 then
L.pos.x,L.pos.y,L.pos.z=J.vpos[1],J.vpos[2],J.vpos[3]
L.focus.x,L.focus.y,L.focus.z=J.vfocus[1],J.vfocus[2],J.vfocus[3]
end
local s=m.statusForCamera
if s~=nil and s.pos~=nil and s.faceAngle~=nil then
s.pos.x,s.pos.y,s.pos.z=G.cam_local(new,m.pos.x,m.pos.y,m.pos.z,aZ)
s.faceAngle.y=P(dR,new,m.faceAngle.y)
end
J.ran=true
end
function G.steer(m)
if not J.owned or m.playerIndex~=0 or m.intendedMag<=0 then return end
local dV=G.st[0]
if not dV.open then return end
m.intendedYaw=P(J.q,dV.q,m.intendedYaw)
end
function G.cam_display()
if not J.owned then return end
local L=gLakituState
if not ao()then return end
local w=J.wrote
local same=w~=nil and T(L.pos.x-w[1])<0.5 and T(L.pos.y-w[2])<0.5 and T(L.pos.z-w[3])<0.5
and T(L.focus.x-w[4])<0.5 and T(L.focus.y-w[5])<0.5 and T(L.focus.z-w[6])<0.5
if same then return end
J.vpos={L.pos.x,L.pos.y,L.pos.z}
J.vfocus={L.focus.x,L.focus.y,L.focus.z}
J.vroll=L.roll or 0
local q,k=J.q,J.k
local px,py,pz=G.cam_world(q,L.pos.x,L.pos.y,L.pos.z,k)
local fx,fy,fz=G.cam_world(q,L.focus.x,L.focus.y,L.focus.z,k)
local ux,bY,uz=aj(q,0,1,0)
local dx,dz=fx-px,fz-pz
if dx*dx+dz*dz<1.0 then
local h=aw(ux*ux+uz*uz)
if h>1e-6 then px,pz=px+ux/h,pz+uz/h else px=px+1 end
end
local cX,by,cY=M.norm(px-fx,py-fy,pz-fz)
local d=ux*cX+bY*by+uz*cY
ux,bY,uz=M.norm(ux-d*cX,bY-d*by,uz-d*cY)
local aN=M.roll_for_up(px,py,pz,fx,fy,fz,ux,bY,uz)
local step=J.lastRoll~=nil and M.s16(aN-J.lastRoll)or 0
J.lastRoll=aN
local bx=aN
local bz=OF.gravcam
local bZ=bz~=nil and type(bz.node_now)=="function"and bz.node_now(J.wrote)or nil
if bZ~=nil and bz.prev_place(bZ,cX,by,cY,ux,bY,uz,aN)then
elseif T(step)>a3 then
L.skipCameraInterpolationTimestamp=get_global_timer()
else
bx=M.s16(aN-floor(step/4+0.5))
end
L.pos.x,L.pos.y,L.pos.z=px,py,pz
L.focus.x,L.focus.y,L.focus.z=fx,fy,fz
L.roll=M.s16(bx+(J.vroll or 0))
J.wrote={px,py,pz,fx,fy,fz}
end
G.fpWrote=nil
function G.fp_display()
if not G.live()or gFirstPersonCamera==nil or gFirstPersonCamera.enabled~=true then return false end
local m=gMarioStates[0]
local L=gLakituState
if m==nil or m.pos==nil or L==nil then return false end
local b_=G.st[0]
if b_==nil or not b_.drawn then return false end
local w=G.fpWrote
if w~=nil and T(L.pos.x-w[1])<0.5 and T(L.pos.y-w[2])<0.5 and T(L.pos.z-w[3])<0.5 then
return false
end
local mx,my,mz=m.pos.x,m.pos.y,m.pos.z
local dW,py,dX=L.pos.x,L.pos.y,L.pos.z
local dY,dZ,d_=L.focus.x,L.focus.y,L.focus.z
local cl,cm,cn=b_.up[1],b_.up[2],b_.up[3]
if not G.finite(mx,my,mz,dW,py,dX,dY,dZ,d_,cl,cm,cn)then
G.fpWrote=nil
return false
end
local gm,gn,gq,gr=G.chart(cl,cm,cn)
local d0={gm,gn,gq,gr}
local ox,oy,oz=aj(d0,dW-mx,py-my,dX-mz)
local gs,gt,gu=aj(d0,dY-mx,dZ-my,d_-mz)
local a6,a7,a8=mx+ox,my+oy,mz+oz
local bA,bB,bC=mx+gs,my+gt,mz+gu
local d1,by,d2=M.norm(a6-bA,a7-bB,a8-bC)
local d=cl*d1+cm*by+cn*d2
local d3,d4,d5=M.norm(cl-d*d1,cm-d*by,cn-d*d2)
if not G.finite(a6,a7,a8,bA,bB,bC,d3,d4,d5)then return false end
local b0=M.roll_for_up(a6,a7,a8,bA,bB,bC,d3,d4,d5)
if math.type(b0)~="integer"then return false end
L.pos.x,L.pos.y,L.pos.z=a6,a7,a8
L.focus.x,L.focus.y,L.focus.z=bA,bB,bC
L.roll=b0
G.fpWrote={a6,a7,a8}
return true
end
function G.finite(...)
for i=1,select("#",...)do
local v=select(i,...)
if type(v)~="number"or v~=v or v==math.huge or v==-math.huge then return false end
end
return true
end
hook_event(HOOK_ON_PLAY_MODE_UPDATE,function(cZ)
if G.live()and gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then
if J.owned then G.cam_release()end
G.fp_display()
return
end
if not J.owned then return end
if not G.live()or not aL()then
G.cam_release()
return
end
G.cam_display()
end)
hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)
if not G.live()or m.playerIndex~=0 then return end
G.steer(m)
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
G.moonObject,G.moonHandle=nil,nil
for _,b1 in pairs(G.slots)do b1.obj,b1.handle=nil,nil end
if G.on then G.take()end
J.owned=false
J.vpos,J.vfocus,J.wrote,J.lastRoll=nil,nil,nil,nil
J.lastAt=nil
G.fpWrote=nil
for i=0,MAX_PLAYERS-1 do
G.st[i].open=false
G.st[i].drawn=false
G.st[i].hit=nil
G.st[i].free=false
end
end)
hook_event(HOOK_UPDATE,function()
if not G.on then return end
G.keep()
end)
function G.ground_point(x,y,z,over)
local k,c_,c0,c1=G.planet_of(x,y,z)
local p=O(k)
local g=p.r+G.relief_h(p,c_,c0,c1)+(over or 0)
local c=p.c
if p.tube then c={x,c[2],c[3]}end
return c[1]+c_*g,c[2]+c0*g,c[3]+c1*g,k,c_,c0,c1
end
function G.lift_point(x,y,z,a_)
if not G.live()then return x,y+a_,z end
local _,gv,gw,gx=G.planet_of(x,y,z)
return x+gv*a_,y+gw*a_,z+gx*a_
end
function G.gap(d6,py,d7,sx,sy,sz)
local k=G.planet_of(sx,sy,sz)
local c=O(k).c
local d8,d9,ea,sr=M.norm(sx-c[1],sy-c[2],sz-c[3])
local eb,ec,ed,pr=M.norm(d6-c[1],py-c[2],d7-c[3])
if(G.planet_of(d6,py,d7))~=k then return math.huge,pr-sr end
local d=d8*eb+d9*ec+ea*ed
if d>1 then d=1 elseif d<-1 then d=-1 end
return math.acos(d)*sr,pr-sr
end
local function aA(k,gy,gz,gA,gB,gC,gD,s,over)
local p=O(k)
local th=s/p.r
local c2,sn=math.cos(th),math.sin(th)
local dx,dy,dz=M.norm(gy*c2+gB*sn,gz*c2+gC*sn,gA*c2+gD*sn)
local g=p.r+G.relief_h(p,dx,dy,dz)+(over or 0)
local c=p.c
return c[1]+dx*g,c[2]+dy*g,c[3]+dz*g
end
function G.toward(x,y,z,gE,gF,gG,c3,over)
local k,c4,c5,c6=G.planet_of(x,y,z)
local c=O(k).c
local ee,ef,eg=gE-c[1],gF-c[2],gG-c[3]
local d=ee*c4+ef*c5+eg*c6
local gH,gI,gJ,gK=M.norm(ee-d*c4,ef-d*c5,eg-d*c6)
if gK<1e-6 then return G.ground_point(x,y,z,over)end
return aA(k,c4,c5,c6,gH,gI,gJ,c3,over)
end
function G.around(x,y,z,aS,c7,over)
local k,eh,ei,ej=G.planet_of(x,y,z)
local gL,gM,gN,_,_,_,gO,gP,gQ=M.quat_axes(G.chart(eh,ei,ej))
local c8,sb=math.cos(aS),math.sin(aS)
return aA(k,eh,ei,ej,gL*c8+gO*sb,gM*c8+gP*sb,gN*c8+gQ*sb,c7,over)
end
function G.view_up()
if not G.live()then return 0,1,0 end
if J.owned then return aj(J.q,0,1,0)end
return G.body_up(0)
end
function G.ready()
return type(G.chart)=="function"and type(G.after_update)=="function"
end
