OF=OF or{}
OF.hordedress=OF.hordedress or{}
local G=OF.hordedress
local O=OF.hordeai
G.HAT_MARK=0x485A4854
G.JITTER={0.88,0.94,1.0,1.06,1.12}G.PACE={0.9,1.0,1.12}G.GAITS={"shamble","limp","lurch"}G.ARMS={"reach","down","hang"}G.MODEL_SCALE=0.25
G.METAL_LIGHT,G.METAL_SHADE={92,92,96},{18,18,22}G.MAPS={vespergrand={{name="staff",cap={150,40,56}},{name="guests",cap={222,212,186}},{name="kitchen",cap={238,238,242}},{name="stagehands",cap={74,70,68}},},gloamfield={{name="carnies",cap={172,70,60}},{name="townsfolk",cap={132,126,112}},{name="performers",cap={162,140,172}},},rimeholt={{name="skiers",cap={90,142,204}},{name="staff",cap={192,60,50}},{name="villagers",cap={142,120,96}},},default={{name="plain",cap={140,144,150}},{name="worn",cap={152,136,120}},{name="pale",cap={192,194,198}},},}G.GEO={puffcap="of_hz_part_puffcap_geo",throat="of_hz_part_throat_geo",hood="of_hz_part_hood_geo",held_hotel="of_hz_held_hotel_geo",held_booth="of_hz_held_booth_geo",held_skirack="of_hz_held_skirack_geo",}G.FIT={part_hood={[0]={53.0,5.3,1.0,0.945,0.618},[1]={53.2,3.8,1.0,0.783,0.574},[2]={55.0,-5.7,1.0,1.186,1.043},[3]={53.2,10.1,1.0,0.744,0.605},[4]={56.8,8.7,1.0,1.038,0.711}},part_puffcap={[0]={57.7,7.3,0.996,1.18,0.86},[1]={55.0,4.7,0.949,1.156,0.865},[2]={64.2,-3.9,1.118,1.088,0.919},[3]={55.0,11.5,0.974,1.111,0.9},[4]={62.5,12.1,1.078,1.16,0.862}},}G.THROAT={[0]={-3,6,1.0},[1]={-3,5,0.95},[2]={-2,2,1.3},[3]={-3,6,0.9},[4]={-3,8,1.2}}
local function aN(text)
local h=5381
for i=1,#(text or"")do h=(h*33+string.byte(text,i))%4294967296 end
return h
end
local cache={}
local ai=nil
function G.of(id,T)T=G.MAPS[T or""]~=nil and T or"default"if ai~=T then cache,ai={},T end
id=math.floor(tonumber(id)or 0)
local d=cache[id]if d~=nil then return d end
local h=(id*2654435761+aN(T))%4294967296
local aP=G.MAPS[T]
local aZ=aP[(h//401)%#aP+1]d={family=aZ.name,fam=aZ,jitter=(h//3001)%#G.JITTER+1,gait=G.GAITS[id%3+1],arms=G.ARMS[(h//7)%3+1],pace=G.PACE[(h//61)%3+1],}cache[id]=d
return d
end
function G.map_key()
local maps=OF.hordemaps
if maps~=nil and type(maps.authored_here)=="function"then
local _,key=maps.authored_here()if key~=nil and G.MAPS[key]~=nil then return key end
end
return"default"end
local ad={key="default",at=-99}
local function R()
local now=OF.util.optional("get_global_timer",0)or 0
if now-ad.at>30 then
ad.key,ad.at=G.map_key(),now
end
return ad.key
end
G.map_now=R
local aJ={}
function G.tint_of(al,id)
local kind=O.KIND_BY_ID[al or 1]
local d=G.of(id,R())
local key,L,D,av
if kind==nil or kind.key=="walker"then
key="w"..d.family..":"..d.jitter..":"..ai
L,D,av=G.METAL_LIGHT,G.METAL_SHADE,d.fam.cap
elseif kind.cap~=nil then
key="k"..(al or 1)..":"..d.jitter
L,D,av=G.METAL_LIGHT,G.METAL_SHADE,kind.cap
else
key="k"..(al or 1)..":"..d.jitter
L,D=kind.light or O.LIGHT,kind.shade or O.SHADE
end
local t=aJ[key]if t==nil then
local k=G.JITTER[d.jitter]
local function j(v)return math.max(0,math.min(255,math.floor(v*k+0.5)))end
t={{j(L[1]),j(L[2]),j(L[3])},{j(D[1]),j(D[2]),j(D[3])},av~=nil and{r=av[1],g=av[2],b=av[3]}or nil}aJ[key]=t
end
return t[1],t[2],t[3]end
function G.walk_clip(p)
local kind=O.KIND_BY_ID[p.kind or 1]
local am,ao
if kind~=nil and type(kind.walk_of)=="function"then
local name,n=kind.walk_of(p)if name~=nil then return name,n end
end
if kind==nil or kind.key=="walker"then
local d=G.of(p.id,R())am,ao=d.gait,d.arms
elseif kind.gait~=nil then
am,ao=kind.gait,kind.arms or"reach"else
return"of_hz_shamble",40
end
if am=="shamble"then
return ao=="reach"and"of_hz_shamble"or("of_hz_shamble_"..ao),40
end
return"of_hz_walk_"..am.."_"..ao,am=="lurch"and G.LURCH_BEAT or 40
end
G.LURCH_BEAT,G.LURCH_BURST=48,28
G.LURCH_FAST,G.LURCH_SLOW=1.7,0.3
G.LIMP_K=0.9
function G.lurch_k(f)f=f%G.LURCH_BEAT
local B=G.LURCH_BURST
local ay,az=G.LURCH_FAST,G.LURCH_SLOW
if f<4 then return az+(ay-az)*(f+0.5)/4 end
if f<B-4 then return ay end
if f<B then return ay-(ay-az)*(f-(B-4)+0.5)/4 end
return az
end
function G.lurch_frame(id,frame)return(math.floor(frame or 0)+(id or 0)*13)%G.LURCH_BEAT
end
function G.host_pace(N)if N==nil or N.state==O.DEAD then return end
if N.speed~=N.paceMine then
N.paceBase=N.speed
if not N.paceBanded then
N.paceBanded=true
N.paceBase=N.speed*G.of(N.id,R()).pace
end
end
local k=1
local kind=O.KINDS[N.kind]if not N.legless and(N.state==O.CHASE or N.state==O.APPROACH)then
local aQ=(kind==nil or kind.key=="walker")and G.of(N.id,R()).gait
or(kind~=nil and kind.gait or"shamble")if aQ=="limp"then
k=G.LIMP_K
elseif aQ=="lurch"then
k=G.lurch_k(G.lurch_frame(N.id,O.host.frame))end
end
if N.buffTo~=nil then
if O.host.frame<N.buffTo and O.host.byId[N.buffBy or-1]~=nil
and O.host.byId[N.buffBy].state~=O.DEAD then
k=k*(N.buffK or 1)else
N.buffTo,N.buffBy=nil,nil
end
end
N.speed=(N.paceBase or N.speed)*k
N.paceMine=N.speed
end
if O.KINDS.walker~=nil then
local own=O.KINDS.walker.think
O.KINDS.walker.think=function(a_,a6)G.host_pace(a_)if own~=nil then own(a_,a6)end
end
end
local models={}
local function model(key)
local m=models[key]if m==nil then
local name=G.GEO[key]
local ok,id=false,nil
if name~=nil and type(smlua_model_util_get_id)=="function"then ok,id=pcall(smlua_model_util_get_id,name)end
m=(ok and id~=nil)and id or false
models[key]=m
end
return m or nil
end
local function P(o)if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
function G.part_of(p)
local kind=O.KIND_BY_ID[p.kind or 1]if kind~=nil and kind.part~=nil then return kind.part end
return nil
end
local ag={}G.count={geo=0,head=0,placed=0,hidden=0,marked=0,found=0}G.heads=ag
function G.made(p)if p==nil or not P(p.o)then return end
p.o.oHealth=p.id
local key=G.part_of(p)p.hatKey=key
if key==nil or OF.slots==nil then return end
local m=model(key)if m==nil then return end
local id=p.id
p.hat=OF.slots.spawn_non_sync(id_bhvStaticObject,m,p.x,p.y-2000,p.z,function(o)o.oBehParams=G.HAT_MARK
o.oHealth=id
o.hookRender=1
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)if p.hat~=nil then OF.util.optional("obj_skip_interpolation",nil,p.hat)end
end
local function U(aF,aK,out)if aF==nil or aK>24 then return out end
local first,at=aF,aF
while at~=nil do
if at.type==GRAPH_NODE_TYPE_ROTATION then
local child=at.children
if child~=nil and child.type==GRAPH_NODE_TYPE_ANIMATED_PART then
local check=child.children
if check~=nil and check.type==GRAPH_NODE_TYPE_DISPLAY_LIST then check=check.next end
if check~=nil and check.type==GRAPH_NODE_TYPE_ANIMATED_PART then out[#out+1]=check end
end
end
if at.children~=nil then U(at.children,aK+1,out)end
at=at.next
if at==nil or at==first then break end
end
return out
end
G.find_heads=function(root)return U(root,0,{})end
local X={}
local aa={}G.LOOK_EVERY=30
function G.frame()
local aA=OF.hats
local now=OF.util.optional("get_global_timer",0)or 0
for _,p in pairs(O.puppets or{})do
if P(p.o)then
local want=G.part_of(p)if want~=p.hatKey or(want~=nil and not P(p.hat))then
if P(p.hat)then OF.util.optional("obj_mark_for_deletion",nil,p.hat)end
p.hat=nil
if p.hatRemadeAt==nil or now-p.hatRemadeAt>30 then
p.hatRemadeAt=now
G.made(p)end
end
local ap=G.held_of(p)if ap~=p.heldKey or(ap~=nil and not P(p.held))then
if P(p.held)then OF.util.optional("obj_mark_for_deletion",nil,p.held)end
p.held=nil
if p.heldMadeAt==nil or now-p.heldMadeAt>30 then
p.heldMadeAt=now
G.make_held(p)end
end
local m=p.hatKey~=nil and OF.util.optional("obj_get_model_id_extended",nil,p.o)or nil
if m~=nil and aA~=nil and aA.HEAD_MARK~=nil
and now-(aa[m]or-999)>=G.LOOK_EVERY then
aa[m]=now
for _,aB in ipairs(U(p.o.header.gfx.sharedChild,0,{}))do
G.count.found=G.count.found+1
G.count.byte=aB.hookProcess
if aB.hookProcess==0 then
aB.hookProcess=aA.HEAD_MARK
G.count.marked=G.count.marked+1
end
X[aA.node_key(aB)]=now
end
end
end
end
end
local function aj(aR,ak)if aR==nil then return end
local C=G.count
C.geo=C.geo+1
local aC=OF.hats
if aC==nil or X[aC.node_key(aR)]==nil then return end
C.node=(C.node or 0)+1
local o=geo_get_current_object~=nil and geo_get_current_object()or nil
C.last=o~=nil and string.format("%s/%s/%s",tostring(o.oBehParams),tostring(o.oHealth),tostring(get_id_from_behavior~=nil and o.behavior~=nil and get_id_from_behavior(o.behavior)))or"nil"if o==nil or o.oBehParams~=O.MARK then return end
local id=o.oHealth
local p=O.puppets~=nil and O.puppets[id]or nil
if p==nil or p.hatKey==nil then return end
C.head=C.head+1
local h=ag[id]if h==nil then
h={mat=gMat4Zero(),at=-1}ag[id]=h
end
local aw=aC.camera_inverse()if aw==nil then return end
mtxf_mul(h.mat,gMatStack[ak],aw)aC.unscale(h.mat)h.at=get_global_timer()end
local aO={}
local function hide(o)
local s=o.header.gfx.scale
s.x,s.y,s.z=0,0,0
end
function G.place(o)
local id=o.oHealth
local p=O.puppets~=nil and O.puppets[id]or nil
local h=ag[id]
local aG=OF.hats
if p==nil or h==nil or aG==nil or not P(p.o)or p.hatKey==nil
or get_global_timer()-h.at>1 then
G.count.hidden=G.count.hidden+1
hide(o)return false
end
G.count.placed=G.count.placed+1
local ah=aG.bone_to_model(h.mat,aO)
local aL,yaw,a1,scale=aG.angles_from(ah)if aL==nil then hide(o)return false end
local np=gNetworkPlayers[p.seat or 0]
local ct=np~=nil and(tonumber(np.overrideModelIndex)or tonumber(np.modelIndex))or 0
local aH,aS,size,sx,sz
if p.hatKey=="throat"then
local t=G.THROAT[ct]or G.THROAT[0]aH,aS,size,sx,sz=t[1],t[2],t[3],1,1
if p.state==O.SCREAM then size=size*(1.15+0.15*math.sin((p.t or 0)*0.9))end
else
local aT=G.FIT["part_"..p.hatKey]
local row=aT~=nil and(aT[ct]or aT[0])or nil
if row==nil then hide(o)return false end
aH,aS,size,sx,sz=row[1],row[2],row[3],row[4],row[5]end
local aX=p.o.header.gfx.scale
local aq=(aX.y~=0 and aX.y or 1)
local ab=o.header.gfx
local k1,k2=aH/scale*aq,aS/scale*aq
ab.pos.x=ah.m30+k1*ah.m10+k2*ah.m20
ab.pos.y=ah.m31+k1*ah.m11+k2*ah.m21
ab.pos.z=ah.m32+k1*ah.m12+k2*ah.m22
local function aI(v)return((math.floor(v)+0x8000)%0x10000)-0x8000 end
ab.angle.x=aI(aL)ab.angle.y=aI(yaw)ab.angle.z=aI(a1)
local s=G.MODEL_SCALE*size*aq
ab.scale.x,ab.scale.y,ab.scale.z=s*sx*(aX.x/aq),s,s*sz*(aX.z/aq)o.oPosX,o.oPosY,o.oPosZ=ab.pos.x,ab.pos.y,ab.pos.z
return true
end
G.HELD_MARK=0x485A4844
G.HELD_BY_MAP={gloamfield="held_booth",rimeholt="held_skirack"}G.HELD_FALL,G.HELD_FLING=14,60
G.HELD_SIZE={[0]=1.0,[1]=1.05,[2]=0.72,[3]=1.18,[4]=1.0}G.HELD_BOTTOM,G.HELD_CLEAR=72,4
function G.held_of(p)
local kind=O.KIND_BY_ID[p.kind or 1]if kind==nil or kind.held==nil or p.legless then return nil end
return G.HELD_BY_MAP[R()]or"held_hotel"end
function G.make_held(p)
local key=G.held_of(p)p.heldKey=key
if key==nil or OF.slots==nil or not P(p.o)then return end
local m=model(key)if m==nil then return end
local id=p.id
p.held=OF.slots.spawn_non_sync(id_bhvStaticObject,m,p.x,p.y-2000,p.z,function(o)o.oBehParams=G.HELD_MARK
o.oHealth=id
o.hookRender=1
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)if p.held~=nil then OF.util.optional("obj_skip_interpolation",nil,p.held)end
end
G.GRIP_EVERY=4
G.GRIP={[0]={{1.1,64.6,38.9,-1787},{0.9,65.1,39.5,-1465},{0.2,63.8,39.7,-520},{-0.7,61.8,39.5,702},{-2.1,61.1,39.4,1908},{-3.1,61.9,39.7,2750},{-2.9,63.1,39.5,2802},{-2.1,63.3,38.7,1953},{-1.0,62.5,38.5,832},{-0.1,63.1,38.6,-866}},[1]={{0.9,71.0,40.2,-1808},{0.7,71.5,40.7,-1502},{0.1,70.2,40.9,-559},{-0.7,68.1,40.6,671},{-1.9,67.3,40.5,1898},{-2.8,68.2,40.8,2767},{-2.6,69.5,40.6,2836},{-1.8,69.7,39.9,1989},{-0.9,68.8,39.7,860},{-0.2,69.4,39.8,-859}},[2]={{0.2,21.6,22.4,-1684},{0.0,21.8,22.7,-1353},{-0.4,21.0,22.8,-431},{-0.7,19.8,22.7,749},{-1.1,19.4,22.8,1904},{-1.3,19.7,23.1,2704},{-1.3,20.3,23.1,2747},{-1.0,20.6,22.7,1924},{-0.5,20.5,22.3,847},{-0.1,20.9,22.2,-802}},[3]={{1.4,111.4,66.5,-1812},{1.4,112.3,67.5,-1557},{0.8,110.2,67.8,-638},{-0.4,106.8,67.1,593},{-2.7,105.5,66.9,1854},{-4.4,106.9,67.3,2786},{-4.1,109.0,67.0,2907},{-3.0,109.3,65.8,2084},{-1.7,107.8,65.5,955},{-0.6,108.7,65.9,-800}},[4]={{0.4,66.4,52.7,-1740},{0.1,67.0,53.4,-1411},{-0.5,65.1,53.6,-478},{-1.2,62.4,53.2,723},{-2.3,61.4,53.2,1904},{-3.0,62.4,53.7,2723},{-2.8,64.0,53.6,2768},{-2.0,64.4,52.7,1930},{-1.1,63.6,52.2,831},{-0.6,64.4,52.2,-842}},}
function G.grip_at(a9,f)
local ba=G.GRIP
local rows=ba~=nil and(ba[a9]or ba[0])or nil
if rows==nil then return 0,90,40,0 end
local n=#rows
local every=G.GRIP_EVERY or 4
local at=(f%(n*every))/every
local i=math.floor(at)
local k=at-i
local a,b=rows[i+1],rows[(i+1)%n+1]return a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k,a[3]+(b[3]-a[3])*k,a[4]+(b[4]-a[4])*k
end
local function ae(v)return((math.floor(v)+0x8000)%0x10000)-0x8000 end
function G.place_held(o)
local p=O.puppets~=nil and O.puppets[o.oHealth]or nil
if p==nil or not P(p.o)or p.heldKey==nil then
hide(o)return false
end
local J=o.header.gfx
local now=get_global_timer()
local s=G.MODEL_SCALE*1.0
local bg=p.o.header.gfx
local ax=(p.mark or 0)~=0 or p.state==O.DEAD
if not ax and(p.state==O.RISE or(O.ENTRY~=nil and O.ENTRY[p.state]~=nil))then
hide(o)return false
end
if ax then
local f=p.heldFall
if f==nil then
f={x=J.pos.x,y=J.pos.y,z=J.pos.z,yaw=J.angle.y,at=now,floor=OF.util.optional("find_floor_height",p.dy or p.y,J.pos.x,J.pos.y+50,J.pos.z)}if p.lastHeldAt==nil or now-p.lastHeldAt>2 then
f.x,f.y,f.z,f.yaw=bg.pos.x,bg.pos.y+80,bg.pos.z,bg.angle.y
end
p.heldFall=f
OF.util.optional("play_sound",nil,SOUND_GENERAL_BIG_POUND,gGlobalSoundSource)end
local a0=now-f.at
local k=math.min(1,a0/G.HELD_FALL)
local aM=G.HELD_FLING*(1-(1-k)*(1-k))
local aU=(type(f.floor)=="number"and f.floor>-10000)and f.floor or(p.dy or p.y)J.pos.x=f.x+sins(f.yaw)*aM
J.pos.z=f.z+coss(f.yaw)*aM
J.pos.y=f.y+(aU+3-f.y)*k*k
J.angle.x=ae(-0x4000*k)J.angle.y=ae(f.yaw)J.angle.z=0
local left=150-a0
local a2=left<20 and math.max(0,left/20)or 1
local a3=1.15*(p.heldSize or 1)*a2
J.scale.x,J.scale.y,J.scale.z=s*a3,s*a3,s*a3
o.oPosX,o.oPosY,o.oPosZ=J.pos.x,J.pos.y,J.pos.z
return true
end
p.heldFall=nil
local a4=gNetworkPlayers[p.seat or 0]
local a7=a4~=nil and(tonumber(a4.overrideModelIndex)or tonumber(a4.modelIndex))or 0
local frame=bg.animInfo~=nil and(bg.animInfo.animFrame or 0)or 0
local gx,gy,gz,a5=G.grip_at(a7,frame)
local bs=bg.scale
local size=G.HELD_SIZE[a7]or 1
s=s*size
local aV=gy*bs.y-G.HELD_BOTTOM*size*bs.y
if aV<G.HELD_CLEAR then gy=gy+(G.HELD_CLEAR-aV)/math.max(0.01,bs.y)end
local yaw=bg.angle.y or 0
local sy,cy=sins(yaw),coss(yaw)
local a8,aY,aW=gx*bs.x,gy*bs.y,gz*bs.z
local aD=bg.angle.x or 0
local sp,cp=sins(aD),coss(aD)aY,aW=aY*cp-aW*sp,aY*sp+aW*cp
J.pos.x=bg.pos.x+aW*sy+a8*cy
J.pos.z=bg.pos.z+aW*cy-a8*sy
J.pos.y=bg.pos.y+aY
J.angle.x=ae(aD)J.angle.y=ae(yaw)J.angle.z=ae(a5)J.scale.x,J.scale.y,J.scale.z=s*bs.x,s*bs.y,s*bs.z
o.oPosX,o.oPosY,o.oPosZ=J.pos.x,J.pos.y,J.pos.z
p.lastHeldAt,p.heldSize=now,size
return true
end
local function aE(o)if o==nil then return end
if o.oBehParams==G.HAT_MARK then
G.place(o)elseif o.oBehParams==G.HELD_MARK then
G.place_held(o)end
end
function G.stand_down()for id in pairs(ag)do ag[id]=nil end
for k in pairs(X)do X[k]=nil end
for k in pairs(aa)do aa[k]=nil end
ad.at=-99
end
if OF.horde~=nil and type(OF.horde.plug)=="function"then
OF.horde.plug("dress",{frame=function()G.frame()end,stand_down=function()G.stand_down()end,})end
if OF.gamemodes~=nil and type(OF.gamemodes.hook)=="function"then
if HOOK_ON_GEO_PROCESS~=nil then OF.gamemodes.hook("horde",HOOK_ON_GEO_PROCESS,aj)end
if HOOK_ON_OBJECT_RENDER~=nil then OF.gamemodes.hook("horde",HOOK_ON_OBJECT_RENDER,aE)end
end
function G.ready()return type(G.of)=="function"and type(G.place)=="function"end
