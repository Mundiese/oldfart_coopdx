OF=OF or{}
OF.forgecoins=OF.forgecoins or{}
local G=OF.forgecoins
local floor,cl,cm,cg,cn=math.floor,math.sin,math.cos,math.sqrt,math.pi
local floor,aK,aR,pi=math.floor,math.sin,math.cos,math.pi
G.CELL=200.0
G.KEYCOIN_R=30.0
G.KEYCOIN_Y=42.0
G.DOOR_W=200.0
G.DOOR_H=400.0
G.DOOR_T=40.0
G.POLE_H=320.0
G.STAR_UP=160.0
G.COIN_UP=60
G.PATH_MOST=40
G.TOUCH=110
G.SETTLE=150
G.RECONCILE_EVERY=30
G.SYNC_KEY="ofFcCp"
G.MODELS={
keycoin="of_fc_keycoin_geo",key="of_fc_key_geo",
door="of_fc_door_geo",doorframe="of_fc_doorframe_geo",lock="of_fc_lock_geo",ckflag="of_ckflag_geo",
mark_star="of_fc_mark_star_geo",
mark_red="of_fc_mark_red_geo",mark_coin="of_fc_mark_coin_geo",
}
G.COLS={door="of_fc_door_col"}
G.SHAPES={[0]="line","arcl","arcr","wave","zig","spiral","ring","upring","arch"}
G.RISES={[0]=0,200,400,800,1600,-200,-400,-800,-1600}
G.SCHEMA={
path={
{id="shp",name="Shape",def=0,help="how the coins run from the handle",
steps={{0,"Line"},{1,"Arc left"},{2,"Arc right"},{3,"Wave"},{4,"Zigzag"},
{5,"Spiral up"},{6,"Ring"},{7,"Upright ring"},{8,"Arch"}}},
{id="n",name="Coins",def=8,help="how many coins it lays",
steps={{3,"3 coins"},{5,"5 coins"},{8,"8 coins"},{10,"10 coins"},{12,"12 coins"},
{16,"16 coins"},{20,"20 coins"},{24,"24 coins"},{30,"30 coins"},
{40,"40 coins"}}},
{id="len",name="Size",def=6,help="its length, or a ring's width",
steps={{2,"2 blocks"},{3,"3 blocks"},{4,"4 blocks"},{6,"6 blocks"},{8,"8 blocks"},
{10,"10 blocks"},{12,"12 blocks"},{16,"16 blocks"},{20,"20 blocks"}}},
{id="ri",name="Climb",def=0,help="how far it rises or drops from start to end",
steps={{0,"Level"},{1,"Up 1 block"},{2,"Up 2 blocks"},{3,"Up 4 blocks"},
{4,"Up 8 blocks"},{5,"Down 1 block"},{6,"Down 2 blocks"},{7,"Down 4 blocks"},
{8,"Down 8 blocks"}}},
{id="flr",name="Height",def=0,help="as laid, or every coin just over the ground under it",
steps={{0,"As laid"},{1,"Along the ground"}}},
},
keydoor={
{id="nd",name="Opens with",def=0,help="every key coin of this area, or a number of them",
steps={{0,"Every key coin here"},{1,"1 key coin"},{2,"2 key coins"},{3,"3 key coins"},
{4,"4 key coins"},{5,"5 key coins"},{6,"6 key coins"},{8,"8 key coins"},
{10,"10 key coins"}}},
},
}
function G.path_points(p)
local shape=G.SHAPES[p.shp or 0]or"line"
local n=math.max(1,math.min(G.PATH_MOST,floor(p.n or 8)))
local L=(p.len or 6)*G.CELL
local ch=G.RISES[p.ri or 0]or 0
local out={}
for i=0,n-1 do
local t=n>1 and i/(n-1)or 0
local x,y,z=0,ch*t,0
if shape=="line"then
z=L*t
elseif shape=="arcl"or shape=="arcr"then
local r=L/(pi/2)
local a=(pi/2)*t
x=(shape=="arcl"and 1 or-1)*(r-r*aR(a))
z=r*aK(a)
elseif shape=="wave"then
z=L*t
x=L*0.12*aK(t*4*pi)
elseif shape=="zig"then
z=L*t
local q=(t*4)%2
x=L*0.1*(q<1 and(q*2-1)or(3-q*2))
elseif shape=="spiral"then
local r=math.max(150,L/4)
local a=4*pi*t
x,z=r*aK(a),r-r*aR(a)
y=(ch~=0 and ch or 600)*t
else
local r=L/2
if shape=="ring"then
local a=2*pi*i/n
x,z,y=r*aK(a),r*aR(a),0
elseif shape=="upring"then
local a=2*pi*i/n
x,y=r*aK(a),r-r*aR(a)
else
local a=pi*t
x,y=r*aR(a),r*aK(a)
end
end
out[#out+1]={x,y,z}
end
return out
end
function G.path_world_points(x,y,z,yaw,bW,bC,aY)
local a=(yaw or 0)*math.pi/0x8000
local cy,b2=math.cos(a),math.sin(a)
local out={}
for _,p in ipairs(G.path_points(bC))do
local lx,lz=p[1]*bW,p[3]*bW
local wx=x+lz*b2+lx*cy
local wz=z+lz*cy-lx*b2
local wy=y+p[2]*bW+G.COIN_UP
if bC.flr==1 and aY~=nil then
local f=aY(wx,wy+400,wz)
if type(f)=="number"and f>-10000 then wy=f+G.COIN_UP end
end
out[#out+1]={wx,wy,wz}
end
return out
end
function G.props_of(kind,bD)
local out={}
for _,s in ipairs(G.SCHEMA[kind]or{})do
local v=type(bD)=="table"and tonumber(bD[s.id])or nil
out[s.id]=v or s.def
end
return out
end
function G.door_unlocked(got,all,need)
need=need or 0
if need==0 then need=all end
return all>0 and need>0 and got>=need
end
function G.door_pose(t)
local aF={standing=t<=40,lockLift=t>30 and(t-30)*9 or 0,
lockTurn=t>30 and(t-30)*0x1400 or 0,lockGone=t>50}
if t<=40 then
aF.keyY=330-math.min(t,30)*3
aF.keyTurn=t<=30 and t*0x800 or 0x4000
end
if t>40 then aF.sink=-math.min(G.DOOR_H,(t-40)*12)end
if t==30 then aF.sound="key"elseif t==42 then aF.sound="open"end
aF.done=t>40+G.DOOR_H/12
return aF
end
G.ROW_ICON=8
G.ROW_STEP=10
G.ROW_DOT=4
G.ROW_TOP=35
G.ROW_RIGHT=78
G.ROW_MOST=24
function G.key_row_marks(got,all,w,bX)
local x,y=w-G.ROW_RIGHT,G.ROW_TOP
local k=G.ROW_ICON/math.max(1,tonumber(bX)or 16)
local out={}
for i=1,math.min(all,G.ROW_MOST)do
local cx=x+(i-1)*G.ROW_STEP
if i<=got then
out[#out+1]={"coin",cx,y,k,255,128,206}
else
local d=G.ROW_DOT
out[#out+1]={"dot",cx+(G.ROW_ICON-d)/2,y+(G.ROW_ICON-d)/2,d,232,36,36}
end
end
return out
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function engine(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
return type(fn)=="function"and fn or nil
end
local aB=engine("get_global_timer")
local function J()return aB~=nil and(aB()or 0)or 0 end
local function bJ(a)return a*pi/0x8000 end
local aG={}
function G.model(key)
local id=aG[key]
if id~=nil then return id or nil end
if key=="path"and E_MODEL_YELLOW_COIN~=nil then
aG[key]=E_MODEL_YELLOW_COIN
return E_MODEL_YELLOW_COIN
end
local name=G.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
aG[key]=got
return got or nil
end
local a7={}
function G.col(key)
local c=a7[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",G.COLS[key])or false
a7[key]=c
return c or nil
end
local function aw()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function R(o,on)
if o==nil or o.header==nil then return end
local aZ=o.header.gfx.node
local has=OF.util.has_flag(aZ.flags or 0,aw())
if on and not has then aZ.flags=OF.util.add_flag(aZ.flags or 0,aw())
elseif not on and has then aZ.flags=aZ.flags-aw()end
end
local function O()return OF.forge~=nil and OF.forge.open==true end
local function play(sound,o)
if sound==nil then return end
if o~=nil and OF.util.asks(OF.sounds,"play_from")then OF.sounds.play_from(o,sound)else OF.sounds.play(sound)end
end
local function ba(text,a,b)
if OF.util.asks(OF.notify,"show")then OF.notify.show(text,"good",3,a,b)end
end
local function T(o)
local s=o~=nil and o.header~=nil and o.header.gfx.scale or nil
if s==nil then return 1,1 end
return tonumber(s.x)or 1,tonumber(s.y)or 1
end
local function aj()
local np=gNetworkPlayers[0]
return np~=nil and np.currLevelNum or 0,np~=nil and np.currAreaIndex or 0
end
local function ag()
local bY=OF.bonusstars
if bY~=nil and type(bY.free_here)=="function"then return bY.free_here()end
return true
end
local ax={}
G.recs=ax
G.BHV={}
local markers={}
G.markers=markers
local U={}
G.keycoins=U
local a_=0
local function br(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
end
local function bs(o)
local bE=ax[o.oBehParams]
local bZ=o.oBehParams2ndByte
if bE==nil or bE.kidTag==nil or bE.kidTag[bZ]~=o.oAction or J()-(bE.seen or-99)>4 then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
G.KID_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,br,bs,"of fc part")
local function bF(aa,ao,ak)
aa.kids=aa.kids or{}
aa.kidModel=aa.kidModel or{}
aa.kidTag=aa.kidTag or{}
local k=aa.kids[ao]
if k~=nil and(k.activeFlags==0 or obj_has_behavior_id(k,G.KID_BHV)==0 or k.oBehParams~=aa.id
or k.oBehParams2ndByte~=ao or k.oAction~=aa.kidTag[ao])then
aa.kids[ao],k=nil,nil
end
if k==nil then
local model=G.model(ak)
if model==nil or G.KID_BHV==nil then return nil end
a_=a_%0x7FFF0000+1
local tag=a_
k=OF.slots.spawn_non_sync(G.KID_BHV,model,aa.o.oPosX,aa.o.oPosY,aa.o.oPosZ,function(bK)
bK.oBehParams=aa.id
bK.oBehParams2ndByte=ao
bK.oAction=tag
end)
if k==nil then return nil end
aa.kids[ao],aa.kidModel[ao],aa.kidTag[ao]=k,ak,tag
elseif aa.kidModel[ao]~=ak then
local model=G.model(ak)
if model~=nil then OF.slots.set_model(k,model)aa.kidModel[ao]=ak end
end
return k
end
local function al(aL,bb)
local k=aL.kids~=nil and aL.kids[bb]or nil
if k~=nil and k.activeFlags~=0 and obj_has_behavior_id(k,G.KID_BHV)~=0 and k.oBehParams==aL.id
and aL.kidTag~=nil and k.oAction==aL.kidTag[bb]then
OF.util.optional("obj_mark_for_deletion",nil,k)
end
if aL.kids~=nil then aL.kids[bb]=nil end
if aL.kidTag~=nil then aL.kidTag[bb]=nil end
end
local function aq(o,kind)
local id=floor(tonumber(o.oSyncID)or 0)
if id==0 then return nil end
local av=ax[id]
if av==nil or av.kind~=kind then
av={kind=kind,id=id}
ax[id]=av
end
av.o=o
av.seen=J()
local a0=G.SCHEMA[kind]
if a0~=nil then
if OF.forgeprops~=nil then
av.fresh=OF.forgeprops.watch(o,av,a0)
elseif av.props==nil then
av.props={}
for _,s in ipairs(a0)do av.props[s.id]=s.def end
av.fresh=true
end
end
return av
end
G.rec_of=aq
local function ah(o,bS,key)
if bS.wore==key then return end
local id=G.model(key)
if id==nil then return end
OF.slots.set_model(o,id)
bS.wore=key
end
local function a8(x,y,z,aX,bL)
local m=gMarioStates[0]
if m==nil or m.marioObj==nil then return false end
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz>aX*aX then return false end
local dy=m.pos.y+80-y
return dy>-(bL or aX)and dy<(bL or aX)
end
local function bd(o,b3)
return G.path_world_points(o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw or 0,(T(o)),b3.props,
function(x,y,z)return OF.util.optional("find_floor_height",nil,x,y,z)end)
end
local function ai(c)
local bhv=c~=nil and(c.bhv or id_bhvYellowCoin)or nil
if c==nil or c.o==nil or c.o.activeFlags==0 or bhv==nil then return false end
if obj_has_behavior_id(c.o,bhv)==0 then return false end
return math.abs(c.o.oPosX-c.x)<2 and math.abs(c.o.oPosZ-c.z)<2
end
G.coin_alive=ai
local function bf(bT)
for _,c in pairs(bT.coins or{})do
if ai(c)then OF.util.optional("obj_mark_for_deletion",nil,c.o)end
end
bT.coins={}
end
local function bG(x,y,z)
if id_bhvYellowCoin==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvYellowCoin,E_MODEL_YELLOW_COIN,x,y,z,nil)
return o~=nil and{o=o,x=x,z=z}or nil
end
local function aO(b4,on)
for _,c in pairs(b4.coins or{})do
if ai(c)then c.o.oIntangibleTimer=on and 0 or-1 end
end
end
local function bg(o)
local ab=aq(o,"path")
if ab==nil then return end
ah(o,ab,"path")
local open=O()
if ab.open~=open then
ab.open=open
R(o,not open)
aO(ab,not open)
end
local ci=T(o)
local bU=string.format("%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.2f",floor(o.oPosX),floor(o.oPosY),floor(o.oPosZ),
floor(o.oFaceAngleYaw or 0),ab.props.shp or 0,ab.props.n or 0,ab.props.len or 0,ab.props.ri or 0,
ab.props.flr or 0,ci)
if ab.sig==bU then return end
if ab.sig~=nil and ab.sigAt~=nil and J()-ab.sigAt<8 then return end
ab.sig,ab.sigAt=bU,J()
bf(ab)
for i,p in ipairs(bd(o,ab))do
local c=bG(p[1],p[2],p[3])
if c~=nil then
ab.coins[i]=c
if open then c.o.oIntangibleTimer=-1 end
end
end
G.pathsLaid=(G.pathsLaid or 0)+1
end
local function BS()return OF.bonusstars end
G.STAND_KIND={star=1,red=2,hundred=3}
G.STAND_MODEL={star="mark_star",red="mark_red",hundred="mark_coin"}
local function ap(o,which)
local bn=aq(o,which)
if bn==nil then return end
ah(o,bn,G.STAND_MODEL[which])
local open=O()
if bn.open~=open then
bn.open=open
R(o,not open)
end
local co,cj=T(o)
markers[bn.id]={kind=G.STAND_KIND[which],x=o.oPosX,y=o.oPosY+G.STAR_UP*cj,z=o.oPosZ,
seen=J(),o=o}
end
local N={most=0,live=0,own=false}
G.reds=N
local function ay(bhv,most)
if bhv==nil then return 0 end
local n,o=0,obj_get_first_with_behavior_id(bhv)
while o~=nil and n<(most or 256)do
if o.activeFlags~=0 then n=n+1 end
o=obj_get_next_with_same_behavior_id(o)
end
return n
end
N.armed=false
local aA=nil
function G.red_born(o)
if N.armed or o==nil or o.behavior==nil then return false end
if aA==nil then
aA={}
for _,name in ipairs({"id_bhvRedCoin","id_bhvHiddenRedCoinStar","id_bhvBowserCourseRedCoinStar"})do
local id=rawget(_G,name)
if id~=nil then aA[id]=true end
end
end
local id=get_id_from_behavior~=nil and get_id_from_behavior(o.behavior)or nil
if id~=nil and aA[id]then N.armed=true end
return N.armed
end
local function aS()
if id_bhvRedCoin==nil or not N.armed then return end
N.own=ay(rawget(_G,"id_bhvHiddenRedCoinStar"),1)>0
or ay(rawget(_G,"id_bhvBowserCourseRedCoinStar"),1)>0
local live=ay(id_bhvRedCoin,64)
if live>N.most then N.most=live end
if live<N.live and N.most>0 and not N.own then
local got=N.most-live
if SOUND_MENU_COLLECT_RED_COIN~=nil then
OF.sounds.play(SOUND_MENU_COLLECT_RED_COIN+(math.max(0,math.min(7,got-1))<<16))
end
if G.stand_here(G.STAND_KIND.red)then ba("Red coins: @ of @",tostring(got),tostring(N.most))end
end
N.live=live
if live==0 then N.armed=false end
end
G.reds_step=aS
function G.reds_done()
return N.most>0 and N.live==0 and not N.own
end
function G.stand_here(kind)
local now=J()
for _,b_ in pairs(markers)do
if b_.kind==kind and now-b_.seen<10 then return b_ end
end
return nil
end
function G.stand_near(kind,x,z)
local now,same=J(),80
local B=BS()
if B~=nil and type(B.SAME)=="number"then same=B.SAME end
x,z=tonumber(x),tonumber(z)
if x==nil or z==nil then return nil end
for _,bM in pairs(markers)do
local o=bM.o
if bM.kind==kind and now-bM.seen<10 and o~=nil and o.activeFlags~=0
and math.abs(bM.x-x)<=same and math.abs(bM.z-z)<=same then
return o
end
end
return nil
end
local function aC()
local b5=gNetworkPlayers[0]
local course=b5~=nil and tonumber(OF.util.optional("get_level_course_num",0,b5.currLevelNum))or 0
return course>=1 and course<=15
end
local function bt(cq,cr)return G.reds_done()end
local function a1(b6,cs)
local m=gMarioStates[0]
if m==nil or(m.numCoins or 0)<100 then return false end
if aC()and BS().key_here()==b6 then return false end
local v=OF.venues
if v~=nil and OF.util.asks(v,"coin_star")and v.coin_star(b6)then return false end
return true
end
local function a2()
local bh=G.stand_here(G.STAND_KIND.hundred)
local bhv=rawget(_G,"id_bhvSpawnedStarNoLevelExit")
if bh==nil or bhv==nil or not aC()then return end
local o=obj_get_first_with_behavior_id(bhv)
while o~=nil do
local done=math.abs((o.oHomeX or 0)-bh.x)<1 and math.abs((o.oHomeZ or 0)-bh.z)<1
if o.activeFlags~=0 and not done and floor((tonumber(o.oBehParams)or 0)/0x1000000)%0x100==6 then
o.oPosX,o.oPosZ=bh.x,bh.z
o.oPosY=bh.y
o.oHomeX,o.oHomeY,o.oHomeZ=bh.x,bh.y,bh.z
o.oForwardVel=0
G.hundredMoved=(G.hundredMoved or 0)+1
end
o=obj_get_next_with_same_behavior_id(o)
end
end
local X={seenAt={},asked={},loadAt=0}
G.mend=X
local function a9(kind,x,y,z)
return kind..":"..floor(x/40)..":"..floor(y/40)..":"..floor(z/40)
end
local function bo()
local B=BS()
if B==nil or not O()or not ag()then return end
local now=J()
if now-X.loadAt<G.SETTLE or now%G.RECONCILE_EVERY~=0 then return end
if not B.may_edit(0)then return end
local lk=B.key_here()
if lk==nil then return end
local _,area=aj()
local b7=gNetworkPlayers[0].currActNum or 0
local course=B.course_of_key(lk)>0
local live={}
for id,mk in pairs(markers)do
if now-mk.seen>10 then
markers[id]=nil
else
live[#live+1]=mk
local found=B.star_at(lk,mk.kind,mk.x,mk.y,mk.z,area)
local key=a9(mk.kind,mk.x,mk.y,mk.z)
X.seenAt[key]={kind=mk.kind,x=mk.x,y=mk.y,z=mk.z}
if found==nil and(X.asked[key]==nil or now-X.asked[key]>120)then
X.asked[key]=now
local ok,why=B.place(mk.x,mk.y,mk.z,nil,area,"",lk,mk.kind)
G.placed=(G.placed or 0)+1
if ok==false then OF.util.report(false,why)end
end
end
end
local r=B.records[lk]
if r==nil then return end
local list={}
for n=1,B.count(lk)do list[#list+1]=B.star(lk,n)end
if r.hundred~=nil then list[#list+1]=r.hundred end
for _,st in ipairs(list)do
local k=st.k or 0
if k>0 and st.area==area and(not course or k==B.KIND_HUNDRED or st.act==b7)then
local a3=false
for _,bP in ipairs(live)do
if bP.kind==k and math.abs(bP.x-st.x)<=B.SAME and math.abs(bP.y-st.y)<=B.SAME
and math.abs(bP.z-st.z)<=B.SAME then
a3=true
end
end
local key=a9(k,st.x,st.y,st.z)
local bV=false
for _,s in pairs(X.seenAt)do
if s.kind==k and math.abs(s.x-st.x)<=B.SAME and math.abs(s.y-st.y)<=B.SAME
and math.abs(s.z-st.z)<=B.SAME then
bV=true
end
end
if not a3 and bV and(X.asked["-"..key]==nil or now-X.asked["-"..key]>120)then
X.asked["-"..key]=now
B.unplace(lk,k,st.x,st.y,st.z,area)
G.unplaced=(G.unplaced or 0)+1
for sk,s in pairs(X.seenAt)do
if s.kind==k and math.abs(s.x-st.x)<=B.SAME and math.abs(s.z-st.z)<=B.SAME then
X.seenAt[sk]=nil
end
end
end
end
end
end
local function a4()return OF.forgestate end
local function bu(o,aD)
local x,y,z=floor(o.oPosX+0.5),floor(o.oPosY+0.5),floor(o.oPosZ+0.5)
if aD.tx~=x or aD.ty~=y or aD.tz~=z or aD.token==nil then
aD.tx,aD.ty,aD.tz=x,y,z
local b8=a4()
aD.token=b8~=nil and b8.token(x,y,z)or nil
aD.localTaken=nil
end
return aD.token
end
local function bQ(bp)
local FS=a4()
if FS==nil or bp.token==nil then return bp.localTaken==true end
return FS.has(FS.flags(bp.token),FS.SPENT)or(bp.localTaken==true and J()-bp.takenAt<90)
end
function G.key_count()
local now,got,all=J(),0,0
for id,k in pairs(U)do
if now-k.seen>10 then
U[id]=nil
else
all=all+1
if k.spent then got=got+1 end
end
end
return got,all
end
local function aU(o)
local aE=aq(o,"keycoin")
if aE==nil then return end
ah(o,aE,"keycoin")
bu(o,aE)
local bw=bQ(aE)
U[aE.id]={spent=bw,seen=J()}
local open=O()
R(o,bw and not open)
o.oFaceAngleYaw=(o.oFaceAngleYaw+0x500)%0x10000
if bw or open or not ag()then return end
local ck,b9=T(o)
if a8(o.oPosX,o.oPosY+G.KEYCOIN_Y*b9,o.oPosZ,G.TOUCH*ck,120*b9)then
aE.localTaken,aE.takenAt=true,J()
local ca=a4()
if ca~=nil and aE.token~=nil then ca.ask(aE.token,"S")end
U[aE.id].spent=true
play(SOUND_GENERAL_COIN_SPURT or SOUND_GENERAL_COIN,o)
play(SOUND_MENU_COLLECT_SECRET,o)
local got,all=G.key_count()
ba("Key coins: @ of @",tostring(got),tostring(all))
G.keysTaken=(G.keysTaken or 0)+1
end
end
local function bx(o,ad,want)
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local cb,cc=T(o)
local same=ad.soc~=nil and OF.util.alive(ad.soc)and ad.sx==x and ad.sy==y and ad.sz==z
and ad.syaw==yaw and ad.ss==cb and ad.ssy==cc
if want and same then return end
if ad.soc~=nil then
if OF.util.alive(ad.soc)then at_load("remove_static_object_collision",ad.soc)end
ad.soc=nil
end
if not want then return end
local col=G.col("door")
if col==nil then return end
o.collisionData=col
ad.soc=OF.spawner.soc_build(at_load,"load_static_object_collision")
ad.sx,ad.sy,ad.sz,ad.syaw,ad.ss,ad.ssy=x,y,z,yaw,cb,cc
end
local function am(k,o,dx,dy,dz,bN)
local yaw=bJ(o.oFaceAngleYaw or 0)
local sx,sy=T(o)
k.oPosX=o.oPosX+(dz*aK(yaw)+dx*aR(yaw))*sx
k.oPosY=o.oPosY+dy*sy
k.oPosZ=o.oPosZ+(dz*aR(yaw)-dx*aK(yaw))*sx
k.oFaceAngleYaw=((o.oFaceAngleYaw or 0)+(bN or 0))%0x10000
k.oFaceAnglePitch,k.oFaceAngleRoll=0,0
local s=k.header.gfx.scale
if s.x~=sx or s.y~=sy then OF.util.optional("obj_scale_xyz",nil,k,sx,sy,sx)end
end
local function bi(o)
local P=aq(o,"keydoor")
if P==nil then return end
ah(o,P,"door")
local got,all=G.key_count()
local aH=G.door_unlocked(got,all,P.props.nd or 0)
local open=O()
local now=J()
if P.state==nil then
P.state=aH and"open"or"shut"
elseif P.state=="shut"and aH then
P.state,P.at="opening",now
play(SOUND_GENERAL2_RIGHT_ANSWER or SOUND_MENU_COLLECT_SECRET,o)
G.doorsOpened=(G.doorsOpened or 0)+1
elseif P.state~="shut"and not aH then
P.state="shut"
al(P,2)
al(P,3)
end
local frame=bF(P,0,"doorframe")
if frame~=nil then am(frame,o,0,0,0)end
local t=P.state=="opening"and(now-P.at)or 0
local ae=G.door_pose(t)
local a5=P.state=="shut"or(P.state=="opening"and ae.standing)
R(o,not(a5 or open))
bx(o,P,a5)
local bz=P.state~="open"and bF(P,1,"lock")or nil
if P.state=="open"then al(P,1)end
if bz~=nil then
am(bz,o,0,220+ae.lockLift,G.DOOR_T/2+12,ae.lockTurn)
R(bz,ae.lockGone)
end
if P.state=="opening"then
local key=ae.keyY~=nil and bF(P,2,"key")or nil
if key~=nil then
am(key,o,0,ae.keyY,G.DOOR_T/2+26,ae.keyTurn)
end
if ae.keyY==nil then al(P,2)end
if ae.sound=="key"then play(SOUND_GENERAL_DOOR_TURN_KEY,o)end
if ae.sound=="open"then play(SOUND_GENERAL_OPEN_IRON_DOOR or SOUND_GENERAL_OPEN_WOOD_DOOR,o)end
local bA=ae.sink~=nil and bF(P,3,"door")or nil
if bA~=nil then
am(bA,o,0,ae.sink,0)
R(bA,open)
end
if ae.done then
P.state="open"
al(P,3)
end
end
end
local function bq(cd,id)
local F=OF.forge
if F==nil or type(F.flag_case)~="function"then return nil end
return F.flag_case(cd,id%(F.FLAG_WAVE or 12))
end
local function bj()
local F=OF.forge
if F~=nil and type(F.flag_paint)=="function"then F.flag_paint()end
end
local function aM(value)OF.util.publish_row(0,G.SYNC_KEY,value)end
local function aP(o)
if OF.util.asks(OF.forgewithin,"touched")then OF.forgewithin.touched(o)end
end
local function aV()return(OF.util.asks(OF.groups,"round_here")and OF.groups.round_here())end
local function aI(name,fallback,...)return OF.util.optional(name,fallback,...)end
local function bB(value,b0)return OF.util.add_flag(value,b0)end
G.cp=nil
local aJ=nil
local function bH(o)
return floor(o.oPosX+0.5)..":"..floor(o.oPosZ+0.5)
end
local function bI(level,area,id)
local want=level..":"..area..":"..id
for i=1,(MAX_PLAYERS or 16)-1 do
local ce=gNetworkPlayers[i]
if ce~=nil and ce.connected and gPlayerSyncTable[i]~=nil and gPlayerSyncTable[i].ofFcCp==want then
return true
end
end
return false
end
local function aN(o)
local a6=aq(o,"flag")
if a6==nil then return end
ah(o,a6,"ckflag")
local level,area=aj()
local id=bH(o)
local mine=G.cp~=nil and G.cp.id==id and G.cp.level==level and G.cp.area==area
local now=J()
if mine then
if a6.reachedAt==nil then a6.reachedAt=now end
o.oAnimState=bq(now-a6.reachedAt,a6.id)or 1
bj()
else
a6.reachedAt=nil
o.oAnimState=0
end
if mine or O()or not ag()then return end
local b1,cf=T(o)
if a8(o.oPosX,o.oPosY+G.POLE_H*cf/2,o.oPosZ,90*b1,G.POLE_H*cf/2+40)then
local m=gMarioStates[0]
G.cp={level=level,area=area,x=o.oPosX+aK(bJ(o.oFaceAngleYaw or 0))*120*b1,
y=o.oPosY,z=o.oPosZ+aR(bJ(o.oFaceAngleYaw or 0))*120*b1,yaw=m.faceAngle.y,id=id}
aM(level..":"..area..":"..id)
play(SOUND_GENERAL2_RIGHT_ANSWER or SOUND_MENU_COLLECT_SECRET,o)
ba("Checkpoint")
G.flagsTaken=(G.flagsTaken or 0)+1
aP(o)
end
end
function G.catch_death(m)
if m==nil or m.playerIndex~=0 or G.cp==nil then return false end
local level,area=aj()
if G.cp.level~=level or G.cp.area~=area or not ag()then return false end
if aV()then return false end
aJ={frames=12}
return true
end
local function az()
if aJ==nil then return end
local m=gMarioStates[0]
aJ.frames=aJ.frames-1
if aJ.frames>0 or m==nil then return end
aJ=nil
local cp=G.cp
local level,area=aj()
if cp==nil or cp.level~=level or cp.area~=area then return end
local y=aI("find_floor_height",nil,cp.x,cp.y+300,cp.z)
m.pos.x,m.pos.y,m.pos.z=cp.x,(type(y)=="number"and y>-10000)and y or cp.y,cp.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
local yaw=floor(cp.yaw or 0)%0x10000
m.faceAngle.y=yaw>=0x8000 and yaw-0x10000 or yaw
m.health,m.hurtCounter,m.healCounter=0x880,0,0
m.quicksandDepth,m.squishTimer=0,0
if m.marioObj~=nil then
local bO=m.marioObj.header.gfx.node
bO.flags=bB(bO.flags,GRAPH_RENDER_ACTIVE or 1)
end
aI("set_mario_action",nil,m,ACT_IDLE,0)
m.invincTimer=math.max(m.invincTimer or 0,45)
aI("soft_reset_camera",nil,m.area~=nil and m.area.camera or nil)
play(SOUND_MENU_ENTER_PIPE or SOUND_MENU_STAR_SOUND)
G.respawns=(G.respawns or 0)+1
end
G.flag_frame,G.respawn_step=aN,az
function G.flags_fresh()
aJ=nil
local level,area=aj()
if G.cp~=nil and(G.cp.level~=level or G.cp.area~=area)then
G.cp=nil
aM("")
end
end
local function bk(o)
if o==nil then return end
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=1000
o.oDrawingDistance=20000
o.oOpacity=255
end
G.FRAMES={
path=bg,keycoin=aU,keydoor=bi,flag=aN,
star=function(o)ap(o,"star")end,red=function(o)ap(o,"red")end,
hundred=function(o)ap(o,"hundred")end,
}
for _,kind in ipairs({"path","keycoin","keydoor","flag","star","red","hundred"})do
local list=kind=="keydoor"and(OBJ_LIST_SURFACE or 9)or(OBJ_LIST_DEFAULT or 4)
local fn=G.FRAMES[kind]
G.BHV[kind]=at_load("hook_behavior",nil,list,false,bk,function(o)fn(o)end,"of fc "..kind)
end
G.ROWS={
{key="fcpath",name="Coin Path",kind="path",model="path",
tags="coin path line arc ring wave spiral trail",help="a run of coins - a line, arc, wave, ring or arch; shape and count on its sheet"},
{key="fcstar",name="Star",kind="star",model="mark_star",ground=true,
tags="star bonus named mission",help="a star of this level's own - name it with /ofstar name; it counts in the star select"},
{key="fcredstar",name="Red Coins' Star",kind="red",model="mark_red",ground=true,
tags="star red coins eight",help="the star appears here once every red coin of this area is collected"},
{key="fccoinstar",name="100-Coin Star",kind="hundred",model="mark_coin",ground=true,
tags="star hundred 100 coins",help="the star appears here for whoever holds 100 coins"},
{key="fckeycoin",name="Key Coin",kind="keycoin",model="keycoin",ground=true,
tags="key coin pink collect door",help="collect them all (or the door's number) and every key door here opens"},
{key="fckeydoor",name="Key Door",kind="keydoor",model="door",snap=true,
tags="key door lock gate",help="a locked door - it opens once enough key coins are in; how many on its sheet"},
{key="fcflag",name="Checkpoint Flag",kind="flag",model="ckflag",ground=true,
tags="checkpoint flag respawn save",help="touch it: a fall or a lost life in this area brings you back here"},
}
function G.ghost_look(entry)
local kind=entry~=nil and G.KIND_OF~=nil and G.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local parts={}
if kind=="keydoor"then
parts[1]={model=function()return G.model("doorframe")end}
parts[2]={model=function()return G.model("lock")end,y=220,z=G.DOOR_T/2+12}
end
return{parts=parts}
end
function G.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(G.ROWS)do
local bhv=G.BHV[r.kind]
local model=G.model(r.model)
if bhv~=nil and model~=nil then
local row={key=r.key,name=r.name,bhv=bhv,model=model,family="stars",tags=r.tags,
body="TH",help=r.help,props=G.SCHEMA[r.kind],ghost_look=G.ghost_look}
G.KIND_OF=G.KIND_OF or{}
G.KIND_OF[r.key]=r.kind
if r.snap then
row.square=true
row.snap=G.CELL
end
if r.ground then row.ground=true end
if S.add_row(row)then n=n+1 end
end
end
G.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if G.rowsAdded==nil then G.add_rows()end
local B=BS()
if B~=nil and type(B.COND)=="table"then
B.COND[B.KIND_RED]=bt
B.COND[B.KIND_HUNDRED]=a1
end
end,{group="FREE",lend="of_forgecoins.lua"})
hook_event(HOOK_UPDATE,function()
local now=J()
if now%5==0 then aS()end
a2()
bo()
az()
end,{group="FREE",lend="of_forgecoins.lua"})
function G.draw_key_row()
if not ag()or O()or OF.util.menu_has_screen()then return false end
if OF.util.optional("hud_is_hidden",false)==true then return false end
local got,all=G.key_count()
if got<=0 or all<=0 then return false end
local tex=gTextures~=nil and gTextures.coin or nil
if tex==nil or djui_hud_render_texture==nil then return false end
djui_hud_set_resolution(RESOLUTION_N64)
for _,aW in ipairs(G.key_row_marks(got,all,djui_hud_get_screen_width(),tex.width))do
djui_hud_set_color(aW[5],aW[6],aW[7],255)
if aW[1]=="coin"then
djui_hud_render_texture(tex,aW[2],aW[3],aW[4],aW[4])
else
djui_hud_render_rect(aW[2],aW[3],aW[4],aW[4])
end
end
djui_hud_set_color(255,255,255,255)
djui_hud_set_resolution(RESOLUTION_DJUI)
return true
end
hook_event(HOOK_ON_HUD_RENDER,function()G.draw_key_row()end,{group="FREE",lend="of_forgecoins.lua"})
hook_event(HOOK_ON_HUD_RENDER,function()
if not O()or next(markers)==nil then return end
local B=BS()
local bR=B~=nil and B.key_here()or nil
if bR==nil or OF.util.menu_has_screen()then return end
if djui_hud_set_resolution~=nil then djui_hud_set_resolution(RESOLUTION_DJUI)end
local _,area=aj()
local now=J()
local out={x=0,y=0,z=0}
for _,bl in pairs(markers)do
if now-bl.seen<10 then
local n=B.star_at(bR,bl.kind,bl.x,bl.y,bl.z,area)
local text
if n==B.HUNDRED then text="100-coin star"
elseif n~=nil then text=OF.lang.fill("Star @: @",tostring(B.base_count(bR)+n),B.name(bR,n))
else text="Star (waiting for the host)"end
if bl.kind==G.STAND_KIND.red and N.own then text="This level counts its red coins itself"end
if OF.util.world_screen({x=bl.x,y=bl.y+120,z=bl.z},out)then
OF.util.world_label(out.x,out.y,text,0.4,255,236,140,230)
end
end
end
end,{group="FREE",lend="of_forgecoins.lua"})
do
local aQ=0
hook_event(HOOK_UPDATE,function()
aQ=aQ+1
if aQ%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(ax,nil)end
end,{group="FREE",lend="of_forgecoins.lua"})
end
if HOOK_ON_OBJECT_LOAD~=nil then
hook_event(HOOK_ON_OBJECT_LOAD,G.red_born,{group="FREE",lend="of_forgecoins.lua"})
end
hook_event(HOOK_ON_LEVEL_INIT,function()
for id in pairs(ax)do ax[id]=nil end
for id in pairs(markers)do markers[id]=nil end
for id in pairs(U)do U[id]=nil end
N.most,N.live,N.own=0,0,false
X.seenAt,X.asked,X.loadAt={},{},J()
G.flags_fresh()
end,{group="FREE",lend="of_forgecoins.lua"})
function G.census()
local out={}
for id,aT in pairs(ax)do
if aT.o~=nil and aT.o.activeFlags~=0 and J()-(aT.seen or-99)<5 then
local coins=0
for _,c in pairs(aT.coins or{})do if ai(c)then coins=coins+1 end end
out[#out+1]={id=id,kind=aT.kind,props=aT.props,coins=coins,state=aT.state,
token=aT.token}
end
end
table.sort(out,function(a,b)return a.id<b.id end)
return out
end
function G.ready()
return G.BHV.path~=nil and G.KID_BHV~=nil and type(G.census)=="function"
end
