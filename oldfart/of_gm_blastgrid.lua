OF=OF or{}
OF.blastgrid=OF.blastgrid or{}
local O=OF.blastgrid
local ab="in"
local ag="out"
local K={
CELL=200,
TALL_HARD=2,TALL_SOFT=1.5,TALL_DROP=2,
MIN_W=13,
MAX_W=31,
SOFT_SHARE=0.55,
FUSE=2.5,FUSE_HASTY=1.2,FUSE_LEISURE=4.0,
REMOTE_MOST=8,
FLAME_HOLD=0.5,
BURST_KEEP=1.2,
FLAME_DRAW_MAX=120,BOOMS_PER_FRAME=4,
START_BOMBS=1,START_FIRE=2,MOST_BOMBS=8,MOST_FIRE=8,
SPEED_STEPS=4,SPEED_STEP=0.08,
WALK_TARGET=32,
KICK_SPEED=5,
FLY_TIME=0.6,PUNCH_CELLS=3,LOB_CELLS=3,FLY_HIGH=300,
WIRE_MOST=64,
MISSING_GRACE=0.5,
ITEM_SHARE=0.30,
SD_AT=60,SD_LENGTH=60,SD_LEFT_W=9,SD_LEFT_H=7,
DROP_TIME=0.5,DROP_FROM=900,SHADOW=0.5,
SEATS=4,SEAT_TURN=15,REVENGE_FIRE=2,
CURSE_TIME=10,
ASK_SLACK=450,
TOP_ABOVE=120,
BLINK=0.6,
DIGITS="0123456789abcdefghijklmnopqrstuvwxyz",
BOMB_SCALE=1.4,BOOM_SCALE=3.0,BOOM_ONCE=1.0,
}
local PLACES={
empty={x=0,z=0,y=0},
}
local cI={"empty"}
local dS={
border={key="blkbrickdarkgrey"},
pillar={key="blkstone2"},
soft={key="blkwoodenplank1"},
drop={key="blktile2"},
}
pcall(function()
local dT={}
for _,role in ipairs({"border","pillar","soft","drop"})do
dT[#dT+1]="of_blk_"..dS[role].key:sub(4).."_geo"
end
OF.ball.resolve_at_load(dT)
end)
local eO="breakable_box_seg8_collision_08012D70"
local ak={
BOMB=1,FIRE=2,FULL=3,SPEED=4,KICK=5,GLOVE=6,
REMOTE=7,PIERCE=8,HEART=9,SKULL=10,
}
local aQ={
[1]={weight=30,word="Bomb +",model="E_MODEL_BOWSER_BOMB",scale=0.22},
[2]={weight=26,word="Fire +",model="E_MODEL_BLUE_FLAME",scale=3.0,flame=true},
[3]={weight=3,word="Full fire",model="E_MODEL_STAR",scale=0.6},
[4]={weight=12,word="Speed +",model="E_MODEL_MARIOS_WING_CAP",scale=1.6},
[5]={weight=7,word="Kick",model="E_MODEL_KOOPA_SHELL",scale=0.9},
[6]={weight=6,word="Glove",model="E_MODEL_MARIOS_METAL_CAP",scale=1.6},
[7]={weight=4,word="Remote",model="E_MODEL_PURPLE_SWITCH",scale=0.5},
[8]={weight=4,word="Pierce",model="E_MODEL_BLUE_COIN_SWITCH",scale=0.5},
[9]={weight=4,word="Heart",model="E_MODEL_HEART",scale=0.9},
[10]={weight=4,word="Skull",model="E_MODEL_BOO",scale=0.35},
}
local aC={
SLOW=1,FAST=2,DIARRHEA=3,INABILITY=4,LOWEST=5,HASTY=6,
LEISURE=7,REVERSE=8,INVISIBLE=9,NOSTOP=10,HICCUP=11,
}
local fD={
"Slow","Too fast","Bob-ombs on their own","No Bob-ombs","Fire 1",
"Short fuse","Long fuse","Controls reversed","Invisible","Cannot stop",
"Hiccups",
}
local eP=11
local a6={{1,0},{-1,0},{0,1},{0,-1}}
local bi={ordinary=32,big=40,small=26}
local bj={classic=30,more=45,fewer=15}
local al={
field="ofM_BmField",at="ofM_BmAt",board="ofM_BmBoard",got="ofM_BmGot",
loose="ofM_BmLoose",pow="ofM_BmPow",sd="ofM_BmSD",seats="ofM_BmSeats",
back="ofM_BmBack",
}
local aR={"ofM_BmBombs","ofM_BmBombs2","ofM_BmBombs3","ofM_BmBombs4",
"ofM_BmBombs5","ofM_BmBombs6"}
local aI={"ofM_BmBurst","ofM_BmBurst2","ofM_BmBurst3","ofM_BmBurst4"}
local cX={"ofM_BmBoard","ofM_BmGot","ofM_BmLoose","ofM_BmSD","ofM_BmSeats",
"ofM_BmBack"}
local dU={"ofM_BmField","ofM_BmAt","ofM_BmBoard","ofM_BmGot","ofM_BmLoose",
"ofM_BmPow","ofM_BmSD","ofM_BmSeats","ofM_BmBack"}
local bO=17
local cY=17*14
local bz=12
local cJ=12*20
local cm=10
local cT=46655
local aF={
lay="bglay",kick="bgkick",punch="bgpunch",boom="bgboom",
get="bgget",down="bgdown",curse="bgcurse",heart="bgheart",
lob="bglob",
}
local S={
fieldText=nil,
field=nil,
built=false,
blocks={},
soc={},
boardText=nil,gotText=nil,looseText=nil,powText=nil,
gone={},
got={},
loose={},
pow={},
bombs={},
bombsText=nil,
drawnBombs={},
lastSeen={},
bursts={},
burstText=nil,
flames={},
blasts={},
booms=0,
itemObjs={},
itemKinds={},
drops={},
sdAt=nil,
order=nil,
seats={},seatUntil=0,seatsText=nil,
backSeen=nil,
placedFor=nil,
lastFree=nil,
pendingLay=nil,
askedAt={},
heartUntil=0,
wasSeated=false,
hurryShown=nil,
hiccupAt=0,
}
local H={
bombs={},
nextId=1,
bursts={},
gone={},got={},loose={},
pow={},
revealedAt={},
dirtyBombs=false,dirtyBursts=false,dirtyBoard=false,
dirtyPow=false,dirtyLoose=false,
frame=0,
outOrder={},
downSeen={},
seats={},seatUntil=0,
sdStarted=false,sdApplied=0,
backSerial=0,
backPending={},
hiccupAt={},
noRoom=false,
}
local bf=1000003.0
local function ao(a,b,fR)
local n=(a*7919.0+b*104729.0+(fR or 0)*15485863.0)%bf
if n<0 then n=n+bf end
n=(n*n+7777.0)%bf
n=(n*1103.0+b*31.0+a)%bf
n=(n*n+12345.0)%bf
return n/bf
end
local function ae(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(K.DIGITS,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function J(text)
return tonumber(text,36)or 0
end
local function ay(t)
return math.floor((t or 0)*10+0.5)
end
local function bk(w,h)
return w*h-((w-1)/2)*((h-1)/2)
end
local function bP(players,dq)
local n=math.max(players or 0,1)
local want=(dq or bi.ordinary)*n
if n<=4 then want=math.min(want,bk(K.MIN_W,K.MIN_W-2))end
local w=K.MIN_W
while w<K.MAX_W and bk(w,w-2)<want do w=w+2 end
return w,w-2
end
local function a7(gr,n)
local out={}
for at=1,n,4 do
local v=0
for b=0,3 do
if gr[at+b]then v=v+2^b end
end
out[#out+1]=string.format("%x",math.floor(v))
end
return table.concat(out)
end
local function a8(text,n)
local eQ={}
if type(text)~="string"then return eQ end
for i=1,#text do
local v=tonumber(string.sub(text,i,i),16)or 0
for b=0,3 do
local index=(i-1)*4+b+1
if index<=n and math.floor(v/2^b)%2==1 then eQ[index]=true end
end
end
return eQ
end
local function N(f,gX,gY)
return gY*f.cols+gX
end
local function T(f,eR)
return eR%f.cols,math.floor(eR/f.cols)
end
local function G(f,fS)
local gZ,g_=T(f,fS)
return f.x+(gZ-(f.w+1)/2)*K.CELL,f.z+(g_-(f.h+1)/2)*K.CELL
end
local function aj(f,x,z)
if f==nil or x==nil or z==nil then return nil end
local fT=math.floor((x-f.x)/K.CELL+(f.w+1)/2+0.5)
local fU=math.floor((z-f.z)/K.CELL+(f.h+1)/2+0.5)
if fT<0 or fU<0 or fT>f.w+1 or fU>f.h+1 then return nil end
return N(f,fT,fU)
end
local function inside(f,gs,gt)
return gs>=1 and gt>=1 and gs<=f.w and gt<=f.h
end
local function ca(g0,g1)
return g0%2==0 and g1%2==0
end
local function dr(v,lo,hi)
v=math.floor(v+0.5)
if v%2==0 then v=v+1 end
if v>hi then v=v-2 end
if v<lo then v=lo end
return v
end
local function bE(f,n,seed)
local spots={}
if n<=4 then
local eC={{1,1},{f.w,f.h},{f.w,1},{1,f.h}}
for i=1,math.max(n,1)do spots[#spots+1]=eC[i]end
return spots
end
local cZ=math.ceil(math.sqrt(n))
local rows=math.ceil(n/cZ)
local all={}
for r=0,rows-1 do
for c=0,cZ-1 do
local g2=cZ==1 and(f.w+1)/2 or 1+c*(f.w-1)/(cZ-1)
local g3=rows==1 and(f.h+1)/2 or 1+r*(f.h-1)/(rows-1)
all[#all+1]={dr(g2,1,f.w),dr(g3,1,f.h)}
end
end
while#all>n do
local at=math.floor(ao(seed,#all,31)*#all)+1
table.remove(all,math.min(at,#all))
end
return all
end
local function aY(text,place)
if type(text)~="string"then return nil end
local seed,w,h,items,eS,starts=string.match(text,
"^(%d+) (%d+) (%d+) (%d+) (%d) (%x*)$")
seed,w,h=tonumber(seed),tonumber(w),tonumber(h)
if seed==nil or w==nil or h==nil or w<5 or h<5 then return nil end
local at=place or PLACES.empty
local f={seed=seed,w=w,h=h,cols=w+2,rows=h+2,
x=at.x,z=at.z,y=at.y,text=text,
items=tonumber(items)or bj.classic,
skulls=eS=="1",
hard={},softAt={},softCell={},item={},
starts={},startOf={},clear={}}
for fV=0,h+1 do
for fW=0,w+1 do
local eT=N(f,fW,fV)
if not inside(f,fW,fV)then
f.hard[eT]="border"
elseif ca(fW,fV)then
f.hard[eT]="pillar"
end
end
end
local bA={}
for i=1,#starts do bA[#bA+1]=tonumber(string.sub(starts,i,i),16)end
local spots=bE(f,#bA,seed)
for i,g in ipairs(bA)do
local dV=spots[i]
if dV~=nil then
local fE,fF=dV[1],dV[2]
local dW=N(f,fE,fF)
f.starts[i]=dW
f.startOf[g]=dW
f.clear[dW]=true
local g4=fE<(w+1)/2 and 1 or-1
local sz=fF<(h+1)/2 and 1 or-1
f.clear[N(f,fE+g4,fF)]=true
f.clear[N(f,fE,fF+sz)]=true
end
end
local total=0
for _,row in ipairs(aQ)do total=total+row.weight end
local cK=aQ[ak.SKULL].weight
for g5=1,h do
for g6=1,w do
local bJ=N(f,g6,g5)
if f.hard[bJ]==nil and not f.clear[bJ]
and ao(seed,bJ,1)<K.SOFT_SHARE then
local index=#f.softCell+1
f.softCell[index]=bJ
f.softAt[bJ]=index
if ao(seed,bJ,2)*100<f.items then
local fX=f.skulls and total or(total-cK)
local dX=ao(seed,bJ,3)*fX
for kind,row in ipairs(aQ)do
if kind~=ak.SKULL or f.skulls then
if dX<row.weight then
f.item[index]=kind
break
end
dX=dX-row.weight
end
end
end
end
end
end
f.softCount=#f.softCell
return f
end
local function bl(f,eU)
local order={}
local fG=math.max(math.min((f.w-K.SD_LEFT_W)/2,(f.h-K.SD_LEFT_H)/2),0)
for c_=0,fG-1 do
local x0,z0,x1,z1=1+c_,1+c_,f.w-c_,f.h-c_
local function add(gu,gv)
if not ca(gu,gv)then order[#order+1]=N(f,gu,gv)end
end
for g7=x0,x1 do add(g7,z0)end
for g8=z0+1,z1 do add(x1,g8)end
for g9=x1-1,x0,-1 do add(g9,z1)end
for ha=z1-1,z0+1,-1 do add(x0,ha)end
end
if eU then
for i=#order,2,-1 do
local j=math.floor(ao(f.seed,i,41)*i)+1
order[i],order[j]=order[j],order[i]
end
end
return order
end
local function az(f,order,k,at)
local step=K.SD_LENGTH/math.max(#order,1)
return at+k*step
end
local function aZ(key,default)
return OF.gamemodes.option_now(key)or default
end
local function aJ()
return aZ("revenge","off")
end
local function eD()
return aZ("sudden","spiral")
end
local function cb(b)
local flags=(b.pierce and 1 or 0)+(b.remote and 2 or 0)+(b.revenge and 4 or 0)
return ae(b.id%1296,2)..ae(b.owner,1)..ae(b.cell,2)
..ae(b.fuse~=nil and ay(b.fuse)or cT,3)
..ae(b.fire,1)..ae(flags,1)..ae(b.motion or 0,1)
..ae(b.dir or 0,1)..ae(ay(b.t0 or 0),3)..ae(b.to or b.cell,2)
end
local function bF(e)
if#e~=bO then return nil end
local flags=J(string.sub(e,10,10))
local eV=J(string.sub(e,6,8))
return{id=J(string.sub(e,1,2)),owner=J(string.sub(e,3,3)),
cell=J(string.sub(e,4,5)),
fuse=eV~=cT and eV/10 or nil,
fire=J(string.sub(e,9,9)),
pierce=flags%2==1,remote=math.floor(flags/2)%2==1,
revenge=math.floor(flags/4)%2==1,
motion=J(string.sub(e,11,11)),dir=J(string.sub(e,12,12)),
t0=J(string.sub(e,13,15))/10,to=J(string.sub(e,16,17))}
end
local function bQ(u)
return ae(u.id%1296,2)..ae(u.cell,2)..ae(ay(u.at),3)
..ae(u.arms[1],1)..ae(u.arms[2],1)..ae(u.arms[3],1)
..ae(u.arms[4],1)..ae(u.owner+(u.revenge and 16 or 0),1)
end
local function br(e)
if#e~=bz then return nil end
local owner=J(string.sub(e,12,12))
return{id=J(string.sub(e,1,2)),cell=J(string.sub(e,3,4)),
at=J(string.sub(e,5,7))/10,
arms={J(string.sub(e,8,8)),J(string.sub(e,9,9)),
J(string.sub(e,10,10)),J(string.sub(e,11,11))},
owner=owner%16,revenge=owner>=16}
end
local function aG()
return{bombs=K.START_BOMBS,fire=K.START_FIRE,speed=0,kick=false,
glove=false,remote=false,pierce=false,hearts=0,
curse=0,curseUntil=0,kills=0}
end
local function cr(p)
local eW=(p.kick and 1 or 0)+(p.glove and 2 or 0)+(p.remote and 4 or 0)
+(p.pierce and 8 or 0)
return ae(p.bombs,1)..ae(p.fire,1)..ae(p.speed,1)..ae(eW,1)
..ae(p.hearts,1)..ae(p.curse,1)..ae(ay(p.curseUntil),3)
..ae(math.min(p.kills,35),1)
end
local function bR(e)
if e==nil or#e~=cm then return nil end
local bS=J(string.sub(e,4,4))
return{bombs=J(string.sub(e,1,1)),fire=J(string.sub(e,2,2)),
speed=J(string.sub(e,3,3)),kick=bS%2==1,
glove=math.floor(bS/2)%2==1,
remote=math.floor(bS/4)%2==1,
pierce=math.floor(bS/8)%2==1,
hearts=J(string.sub(e,5,5)),curse=J(string.sub(e,6,6)),
curseUntil=J(string.sub(e,7,9))/10,
kills=J(string.sub(e,10,10))}
end
local function U()
local gw=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return gw~=nil and gw.globalIndex or 0
end
local function aA(c0)
local gx=gNetworkPlayers~=nil and gNetworkPlayers[c0]or nil
return gx~=nil and gx.globalIndex or nil
end
local function a_(cL)
return S.pow[cL]or aG()
end
local function av(p,kind,t)
return p~=nil and p.curse==kind and(t or 0)<(p.curseUntil or 0)
end
local function bT()
if not OF.util.asks(OF.arena,"find")then return nil,nil end
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil,nil end
for _,bK in ipairs(cI)do
local place=OF.arena.find(bK)
if place~=nil and place.level~=nil and place.level==np.currLevelNum
and(place.area or 1)==(np.currAreaIndex or 1)then
return bK,PLACES[bK]
end
end
return nil,nil
end
local function bg(c1)
local at=gGlobalSyncTable[al.at]
if type(at)~="string"then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)$")
local fY=gNetworkPlayers~=nil and gNetworkPlayers[c1 or 0]or nil
if fY==nil or level==nil then return false end
return fY.currLevelNum==tonumber(level)and fY.currAreaIndex==tonumber(area)
end
local function a0(fZ)
if S.sdAt==nil or S.order==nil or S.field==nil then return nil end
local k=S.orderAt~=nil and S.orderAt[fZ]or nil
if k==nil then return nil end
return az(S.field,S.order,k,S.sdAt)
end
local function solid(f,dY,t,f_)
if f.hard[dY]~=nil then return true end
local index=f.softAt[dY]
if index~=nil and not(f_ or S.gone)[index]then return true end
local lands=a0(dY)
if lands~=nil and t~=nil and t>=lands then return true end
return false
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function aN(o)
if not o or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function X(o)
if not aN(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function c2(o)
if o==nil then return end
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[eO]or nil
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=0,0,0
local f0=math.floor(tonumber(o.oBehParams)or 0)
if o.collisionData~=nil then
local dt=OF.util.optional("load_static_object_collision",nil)
if dt~=nil then S.soc[f0]=dt end
end
end
local function cc(o)
if o==nil then return end
local dZ=math.floor(tonumber(o.oBehParams)or 0)
local lands=a0(dZ)
if S.field==nil or lands==nil then return end
local t=OF.gamemodes.since_start()
local left=lands-t
local floor=S.field.y
if left>0 then
o.oPosY=floor+K.DROP_FROM*math.min(left/K.DROP_TIME,1)
return
end
o.oPosY=floor
if S.soc[dZ]==nil and o.collisionData~=nil then
local du=OF.util.optional("load_static_object_collision",nil)
if du~=nil then S.soc[dZ]=du end
OF.gamemodes.round_sound_throttled("bgthud",3,SOUND_OBJ_THWOMP,o)
end
end
local function dv(o)
if o==nil then return end
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[eO]or nil
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
cc(o)
end
O.BLOCK=at_load("hook_behavior",nil,OBJ_LIST_SURFACE,false,
c2,nil,"of blast block")
O.DROP=at_load("hook_behavior",nil,OBJ_LIST_SURFACE,false,
dv,cc,"of blast drop")
local function cs(d_)
if d_==nil then return nil end
local entry=OF.util.asks(OF.spawner,"block_entry")and OF.spawner.block_entry(d_.key)or nil
local id=entry~=nil and entry.model or nil
if id==nil then
local geo=OF.util.asks(OF.spawner,"block_geo")and OF.spawner.block_geo(d_.key)or nil
id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
local function ct(eX)
local dw=S.soc[eX]
S.soc[eX]=nil
if dw~=nil then
OF.util.optional("remove_static_object_collision",nil,dw)
end
end
local function a9(f,eY,f1,f2,bs)
local model=cs(dS[f1])
if model==nil or bs==nil then return nil end
local x,z=G(f,eY)
local y=f.y
if bs==O.DROP then y=f.y+K.DROP_FROM end
local er=1
if OF.util.asks(OF.spawner,"build_fit")then er=OF.spawner.build_fit(0)or 1 end
return OF.util.optional("spawn_non_sync_object",nil,bs,model,x,y,z,
OF.util.spawn_setup(function(o)
o.oBehParams=eY
OF.util.optional("obj_scale_xyz",nil,o,er,er*f2,er)
end))
end
local function aD()
for f3 in pairs(S.soc)do ct(f3)end
for f4,o in pairs(S.blocks)do X(o)S.blocks[f4]=nil end
for f5,o in pairs(S.drops)do X(o)S.drops[f5]=nil end
for id,o in pairs(S.drawnBombs)do X(o)S.drawnBombs[id]=nil end
for key,o in pairs(S.itemObjs)do X(o)S.itemObjs[key]=nil end
for _,fH in ipairs(S.flames)do X(fH.o)end
for _,blast in ipairs(S.blasts)do X(blast.o)end
S.flames,S.blasts={},{}
if S.pendingLay~=nil then X(S.pendingLay.o)S.pendingLay=nil end
S.built=false
end
OF.gamemodes.hook("blastgrid",HOOK_ON_LEVEL_INIT,function()
S.soc,S.blocks,S.drops,S.drawnBombs,S.itemObjs,S.flames={},{},{},{},{},{}
S.lastSeen={}
S.blasts={}
S.pendingLay=nil
S.built=false
S.placedFor=nil
end)
local function cM(f)
aD()
if O.BLOCK==nil then return false end
for eZ,kind in pairs(f.hard)do
S.blocks[eZ]=a9(f,eZ,kind,K.TALL_HARD,O.BLOCK)
end
for index,e_ in ipairs(f.softCell)do
if not S.gone[index]then
S.blocks[e_]=a9(f,e_,"soft",K.TALL_SOFT,O.BLOCK)
end
end
S.built=true
return true
end
local function bU(d0)
ct(d0)
X(S.blocks[d0])
S.blocks[d0]=nil
end
local function aa()
if S.field==nil then
local text=gGlobalSyncTable[al.field]
if type(text)=="string"then
S.field=aY(text,PLACES.empty)
S.fieldText=text
S.built=false
end
end
if S.field~=nil and S.order==nil then
S.order=bl(S.field,aZ("sudden","spiral")=="random")
S.orderAt={}
for k,f6 in ipairs(S.order)do S.orderAt[f6]=k end
end
return S.field
end
local function ah(ba)
if H.pow[ba]==nil then H.pow[ba]=aG()end
return H.pow[ba]
end
local function ai(e0,t)
for _,b in pairs(H.bombs)do
if b.motion==0 and b.cell==e0 then return b end
if b.motion==1 and b.cur==e0 then return b end
end
return nil
end
local function aK(f,e1,t)
local index=f.softAt[e1]
if index~=nil and H.gone[index]and f.item[index]~=nil and not H.got[index]then
return{soft=index,kind=f.item[index]}
end
for i,e2 in ipairs(H.loose)do
if e2.cell==e1 then return{loose=i,kind=e2.kind}end
end
return nil
end
local function bn(f,f7,t)
return solid(f,f7,t,H.gone)
end
local function aO(f,f8)
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and aj(f,m.pos.x,m.pos.z)==f8 then
return true
end
end
return false
end
local function bb(cu)
if cu==nil then return end
if cu.soft~=nil then
H.got[cu.soft]=true
H.dirtyBoard=true
elseif cu.loose~=nil then
table.remove(H.loose,cu.loose)
H.dirtyLoose=true
end
end
local function cf(f,b,t,f9)
local hb,hc=T(f,b.cell)
local d1,b3={0,0,0,0},{}
for d,dir in ipairs(a6)do
for step=1,f9 do
local cv=N(f,hb+dir[1]*step,hc+dir[2]*step)
if f.hard[cv]~=nil then break end
local lands=a0(cv)
if lands~=nil and t>=lands then break end
local index=f.softAt[cv]
if index~=nil and not H.gone[index]then
d1[d]=step
H.gone[index]=true
H.revealedAt[index]=t
H.dirtyBoard=true
if not b.pierce then break end
else
d1[d]=step
local other=ai(cv,t)
if other~=nil and other.id~=b.id then
b3[#b3+1]=other
break
end
local c3=aK(f,cv,t)
if c3~=nil then
local dA=c3.soft~=nil and H.revealedAt[c3.soft]or nil
if dA==nil or t-dA>K.FLAME_HOLD then
bb(c3)
break
end
end
end
end
end
return{id=b.id,cell=b.cell,at=t,arms=d1,owner=b.owner,
revenge=b.revenge==true},b3
end
local function aV(b,t)
local f=aa()
if f==nil or b==nil then return end
local cn={b}
while#cn>0 do
local next=table.remove(cn,1)
if H.bombs[next.id]~=nil and next.motion~=2 then
H.bombs[next.id]=nil
if next.motion==1 then next.cell=next.cur or next.cell end
local p=ah(next.owner)
local e3=next.fire
if av(p,aC.LOWEST,t)and not next.revenge then e3=1 end
local fI,eE=cf(f,next,t,e3)
H.bursts[#H.bursts+1]=fI
for _,other in ipairs(eE)do cn[#cn+1]=other end
H.dirtyBombs,H.dirtyBursts=true,true
end
end
end
local function bd(f,u)
local cells={[u.cell]=true}
local hd,he=T(f,u.cell)
for d,dir in ipairs(a6)do
for step=1,u.arms[d]or 0 do
cells[N(f,hd+dir[1]*step,he+dir[2]*step)]=true
end
end
return cells
end
local function a1(f,ga,t)
for _,u in ipairs(H.bursts)do
if t-u.at<=K.FLAME_HOLD then
if u.cells==nil then u.cells=bd(f,u)end
if u.cells[ga]then return true end
end
end
return false
end
local function bo(f,b,t)
local gy,gz=T(f,b.from or b.cell)
local hf,hg=T(f,b.to or b.cell)
local fP=math.abs(hf-gy)+math.abs(hg-gz)
local went=math.min(math.floor((t-b.t0)*K.KICK_SPEED+0.5),fP)
local dir=a6[(b.dir or 0)+1]or a6[1]
return N(f,gy+dir[1]*went,gz+dir[2]*went),went>=fP
end
local function aB(f,d2,t,self)
if bn(f,d2,t)then return false end
local other=ai(d2,t)
if other~=nil and other~=self then return false end
if aK(f,d2,t)~=nil then return false end
return true
end
local function cd(f,e4,dir,t,self,most)
local hh,hj=T(f,e4)
local step=a6[dir+1]
local e5=e4
for n=1,most or 99 do
local next=N(f,hh+step[1]*n,hj+step[2]*n)
if not aB(f,next,t,self)or aO(f,next)then break end
e5=next
end
return e5
end
local function b4(f,from,dir,cells,t,self)
local gA,gB=T(f,from)
local step=a6[dir+1]
for n=cells,math.max(f.w,f.h)do
local x,z=gA+step[1]*n,gB+step[2]*n
if not inside(f,x,z)then break end
local e6=N(f,x,z)
if aB(f,e6,t,self)then return e6 end
end
for n=cells-1,1,-1 do
local x,z=gA+step[1]*n,gB+step[2]*n
if inside(f,x,z)then
local e7=N(f,x,z)
if aB(f,e7,t,self)then return e7 end
end
end
return from
end
local function a2(owner,bG)
local n=0
for _,b in pairs(H.bombs)do
if b.owner==owner and(not bG or b.revenge)then
if bG or not b.revenge then n=n+1 end
end
end
return n
end
local function a4()
local n=0
for _ in pairs(H.bombs)do n=n+1 end
return n
end
local function dB()
for _=1,1296 do
local id=H.nextId%1296
H.nextId=H.nextId+1
if H.bombs[id]==nil and id~=0 then return id end
end
return nil
end
local function cw(f,owner,b5,t)
local hk,hl=T(f,b5)
if not inside(f,hk,hl)or bn(f,b5,t)then return false,"blocked"end
if ai(b5,t)~=nil then return false,"taken"end
local p=ah(owner)
if av(p,aC.INABILITY,t)then return false,"cursed"end
if a2(owner)>=p.bombs then return false,"cap"end
if a4()>=K.WIRE_MOST then return false,"wire"end
local id=dB()
if id==nil then return false,"wire"end
local d3=K.FUSE
if av(p,aC.HASTY,t)then d3=K.FUSE_HASTY end
if av(p,aC.LEISURE,t)then d3=K.FUSE_LEISURE end
H.bombs[id]={id=id,owner=owner,cell=b5,fire=p.fire,
fuse=(not p.remote)and(t+d3)or nil,
pierce=p.pierce,remote=p.remote,motion=0,dir=0,
t0=t,to=b5,laid=t}
H.dirtyBombs=true
if a1(f,b5,t)then aV(H.bombs[id],t)end
return true
end
local function bV(p,kind,t)
if kind~=ak.SKULL then p.curse,p.curseUntil=0,0 end
if kind==ak.BOMB then p.bombs=math.min(p.bombs+1,K.MOST_BOMBS)
elseif kind==ak.FIRE then p.fire=math.min(p.fire+1,K.MOST_FIRE)
elseif kind==ak.FULL then p.fire=K.MOST_FIRE
elseif kind==ak.SPEED then p.speed=math.min(p.speed+1,K.SPEED_STEPS)
elseif kind==ak.KICK then p.kick=true
elseif kind==ak.GLOVE then p.glove=true
elseif kind==ak.REMOTE then p.remote=true
elseif kind==ak.PIERCE then p.pierce=true
elseif kind==ak.HEART then p.hearts=math.min(p.hearts+1,1)
elseif kind==ak.SKULL then
p.curse=math.floor(ao(ay(t),p.bombs+p.fire,51)*eP)+1
p.curseUntil=t+K.CURSE_TIME
end
H.dirtyPow=true
end
local function b6(f,p,bH,t)
local ap={}
for _=1,p.bombs-K.START_BOMBS do ap[#ap+1]=ak.BOMB end
for _=1,p.fire-K.START_FIRE do ap[#ap+1]=ak.FIRE end
for _=1,p.speed do ap[#ap+1]=ak.SPEED end
if p.kick then ap[#ap+1]=ak.KICK end
if p.glove then ap[#ap+1]=ak.GLOVE end
if p.remote then ap[#ap+1]=ak.REMOTE end
if p.pierce then ap[#ap+1]=ak.PIERCE end
local bW=0
local tries=0
local room=f.w*f.h
for _,kind in ipairs(ap)do
if#H.loose>=80 then break end
while tries<room*2 do
tries=tries+1
local hm=math.floor(ao(bH*97+tries,ay(t),61)*f.w)+1
local hn=math.floor(ao(bH*89+tries,ay(t),62)*f.h)+1
local cx=N(f,hm,hn)
if aB(f,cx,t,nil)and not a1(f,cx,t)
and not aO(f,cx)and a0(cx)==nil then
H.loose[#H.loose+1]={cell=cx,kind=kind}
bW=bW+1
break
end
end
end
if bW>0 then H.dirtyLoose=true end
return bW
end
local function bX(gC)
local es={}
for id in pairs(gC)do es[#es+1]=id end
table.sort(es)
return es
end
local function cg()
local parts={}
for _,id in ipairs(bX(H.bombs))do parts[#parts+1]=cb(H.bombs[id])end
local e8=OF.util.chunk_parts(parts,cY)or{}
for index,key in ipairs(aR)do OF.util.publish(key,e8[index])end
end
local function b7()
local parts={}
for _,u in ipairs(H.bursts)do parts[#parts+1]=bQ(u)end
local e9=OF.util.chunk_parts(parts,cJ)or{}
for index,key in ipairs(aI)do OF.util.publish(key,e9[index])end
end
local function ch()
local f=aa()
if f==nil then return end
local any,dC=false,false
for _ in pairs(H.gone)do any=true break end
for _ in pairs(H.got)do dC=true break end
OF.util.publish(al.board,any and a7(H.gone,f.softCount)or nil)
OF.util.publish(al.got,dC and a7(H.got,f.softCount)or nil)
end
local function ci()
local parts={}
for _,fa in ipairs(H.loose)do
parts[#parts+1]=ae(fa.cell,2)..ae(fa.kind,1)
end
local text=table.concat(parts)
OF.util.publish(al.loose,text~=""and text or nil)
end
local function bI()
local parts={}
for g=0,15 do parts[#parts+1]=cr(H.pow[g]or aG())end
OF.util.publish(al.pow,table.concat(parts))
end
local function aS()
if#H.seats==0 then
OF.util.publish(al.seats,nil)
return
end
local digits={}
for _,g in ipairs(H.seats)do digits[#digits+1]=string.format("%x",g)end
OF.util.publish(al.seats,string.format("%s %.0f",table.concat(digits),
ay(H.seatUntil)))
end
local function P(force)
if H.dirtyBombs or force then H.dirtyBombs=false cg()end
if H.dirtyBursts or force then H.dirtyBursts=false b7()end
if H.dirtyBoard or force then H.dirtyBoard=false ch()end
if H.dirtyLoose or force then H.dirtyLoose=false ci()end
if H.dirtyPow or force then H.dirtyPow=false bI()end
end
local function bp(dD,fc,d4)
if not OF.util.is_host()then return nil end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="blastgrid"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return nil
end
local f=aa()
local li=tonumber(dD)
if f==nil or li==nil then return nil end
if OF.gamemodes.role(li)~=(d4 or ab)then return nil end
local m=gMarioStates[li]
local g=aA(li)
if m==nil or m.pos==nil or g==nil then return nil end
if fc~=nil then
local x,z=G(f,fc)
if(m.pos.x-x)^2+(m.pos.z-z)^2>K.ASK_SLACK*K.ASK_SLACK then
return nil
end
end
return m,g,f
end
local function whole(v,ho,hp)
local n=tonumber(v)
if n==nil then return nil end
n=math.tointeger(n)
if n==nil or n<ho or n>hp then return nil end
return n
end
local function aq(f,v)
if f==nil then return nil end
return whole(v,0,f.cols*(f.h+2)-1)
end
O.whole_cell=aq
local bY=false
local function aE()
if bY then return end
if not OF.util.asks(OF.net,"register_action")then return end
bY=true
local a5=function()return OF.gamemodes.since_start()end
OF.net.register_action(aF.lay,"round_move",function(dE,d5)
local c4=aq(aa(),d5)
if c4==nil then return false end
local _,g,f=bp(dE,c4)
if g==nil or c4==nil then return false end
cw(f,g,c4,a5())
P()
return true
end)
OF.net.register_action(aF.kick,"round_move",function(dF,d6,eF)
local bL,dir=aq(aa(),d6),whole(eF,0,3)
if bL==nil or dir==nil then return false end
local _,g,f=bp(dF,bL)
if g==nil or dir==nil or dir<0 or dir>3 then return false end
local t=a5()
local b=ai(bL,t)
if b==nil or b.motion~=0 or not ah(g).kick then return false end
local to=cd(f,bL,dir,t,b)
if to==bL then return false end
b.motion,b.dir,b.from,b.to,b.t0,b.cur=1,dir,bL,to,t,bL
H.dirtyBombs=true
P()
return true
end)
OF.net.register_action(aF.punch,"round_move",function(dG,d7,eG)
local d8,dir=aq(aa(),d7),whole(eG,0,3)
if d8==nil or dir==nil then return false end
local _,g,f=bp(dG,d8)
if g==nil or dir==nil or dir<0 or dir>3 then return false end
local t=a5()
local b=ai(d8,t)
if b==nil or not ah(g).glove then return false end
local from=b.motion==1 and(b.cur or b.cell)or b.cell
local to=b4(f,from,dir,K.PUNCH_CELLS,t,b)
b.motion,b.dir,b.from,b.to,b.t0,b.cell=2,dir,from,to,t,from
H.dirtyBombs=true
P()
return true
end)
OF.net.register_action(aF.boom,"round_move",function(dH)
local _,g=bp(dH,nil)
if g==nil then return false end
local t=a5()
local bt=nil
for _,b in pairs(H.bombs)do
if b.owner==g and b.fuse==nil and b.motion~=2
and(bt==nil or b.laid<bt.laid)then
bt=b
end
end
if bt==nil then return false end
aV(bt,t)
P()
return true
end)
OF.net.register_action(aF.get,"round_move",function(dI,d9)
local c5=aq(aa(),d9)
if c5==nil then return false end
local _,g,f=bp(dI,c5)
if g==nil or c5==nil then return false end
local t=a5()
local ea=aK(f,c5,t)
if ea==nil then return false end
bb(ea)
bV(ah(g),ea.kind,t)
P()
return true
end)
OF.net.register_action(aF.down,"round_move",function(dJ,dK)
if not OF.util.is_host()then return false end
local fJ=tonumber(dJ)
local g=fJ~=nil and aA(fJ)or nil
if g==nil or H.downSeen[g]then return false end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="blastgrid"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false
end
local was=OF.gamemodes.role(fJ)
if was~=ab and was~=ag then return false end
local f=aa()
if f==nil then return false end
local t=a5()
H.downSeen[g]=true
H.outOrder[#H.outOrder+1]=g
local owner=whole(dK,0,31)
if owner~=nil and owner>=0 and owner<32 then
local eH=owner>=16
owner=owner%16
if owner~=g then
local p=ah(owner)
p.kills=p.kills+1
H.dirtyPow=true
local bZ=OF.util.local_from_global(owner)
if eH and aJ()=="super"and not H.sdStarted
and bZ~=nil and OF.gamemodes.role(bZ)==ag then
local m=gMarioStates[fJ]
local eb=(m~=nil and m.pos~=nil)and aj(f,m.pos.x,m.pos.z)or nil
if eb~=nil and not bn(f,eb,t)then
H.backSerial=H.backSerial+1
OF.util.publish(al.back,string.format("%.0f %.0f %.0f",
H.backSerial,owner,eb))
H.downSeen[owner]=nil
H.backPending[owner]=t
H.pow[owner]=aG()
for i,fd in ipairs(H.seats)do
if fd==owner then table.remove(H.seats,i)break end
end
for i,out in ipairs(H.outOrder)do
if out==owner then table.remove(H.outOrder,i)break end
end
aS()
end
end
end
end
b6(f,ah(g),g,t)
H.pow[g]=aG()
H.dirtyPow=true
P()
return true
end)
OF.net.register_action(aF.curse,"round_move",function(dL,c6)
local _,g=bp(dL,nil)
local other=whole(c6,0,MAX_PLAYERS-1)
if g==nil or other==nil or other==g then return false end
local t=a5()
local from=ah(other)
if from.curse==0 or t>=from.curseUntil then return false end
local to=ah(g)
if to.curse~=0 and t<to.curseUntil then return false end
to.curse,to.curseUntil=from.curse,t+K.CURSE_TIME
from.curse,from.curseUntil=0,0
H.dirtyPow=true
P()
return true
end)
OF.net.register_action(aF.heart,"round_move",function(dM)
local _,g=bp(dM,nil)
if g==nil then return false end
local p=ah(g)
if p.hearts<=0 then return false end
p.hearts=p.hearts-1
H.dirtyPow=true
P()
return true
end)
OF.net.register_action(aF.lob,"round_move",function(dN,ec,c7)
local gb=tonumber(dN)
local g=gb~=nil and aA(gb)or nil
local f=aa()
local from,target=aq(f,ec),aq(f,c7)
if g==nil or f==nil or from==nil or target==nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(gb)~=ag or H.sdStarted then return false end
local dO=false
for _,s in ipairs(H.seats)do if s==g then dO=true end end
if not dO or a2(g,true)>0 then return false end
if a4()>=K.WIRE_MOST then return false end
local t=a5()
local tx,tz=T(f,target)
tx=math.max(1,math.min(f.w,tx))
tz=math.max(1,math.min(f.h,tz))
target=N(f,tx,tz)
if not aB(f,target,t,nil)then
local found=nil
for r=1,4 do
for dz=-r,r do
for dx=-r,r do
local x,z=tx+dx,tz+dz
if found==nil and inside(f,x,z)
and aB(f,N(f,x,z),t,nil)then
found=N(f,x,z)
end
end
end
end
if found==nil then return false end
target=found
end
local id=dB()
if id==nil then return false end
H.bombs[id]={id=id,owner=g,cell=from,fire=K.REVENGE_FIRE,
fuse=t+K.FLY_TIME+K.FUSE,revenge=true,motion=2,
dir=0,from=from,to=target,t0=t,laid=t}
H.dirtyBombs=true
P()
return true
end)
end
local function c8(t)
local before=table.concat(H.seats,",")
if aJ()=="off"or H.sdStarted then
H.seats={}
else
local aL={}
for _,g in ipairs(H.outOrder)do
local gD=OF.util.local_from_global(g)
if gD~=nil and OF.gamemodes.role(gD)==ag then aL[#aL+1]=g end
end
H.outOrder=aL
if#aL>K.SEATS and t>=H.seatUntil then
local bh={}
for i=K.SEATS+1,#aL do bh[#bh+1]=aL[i]end
for i=1,K.SEATS do bh[#bh+1]=aL[i]end
H.outOrder=bh
aL=bh
H.seatUntil=t+K.SEAT_TURN
elseif#aL<=K.SEATS then
H.seatUntil=t+K.SEAT_TURN
end
local et={}
for i=1,math.min(K.SEATS,#aL)do et[i]=aL[i]end
H.seats=et
end
if table.concat(H.seats,",")~=before then aS()end
end
local function cN(t)
local f=aa()
if f==nil or eD()=="off"then return end
if not H.sdStarted then
local left=OF.gamemodes.time_left()
if left==nil or left>K.SD_AT then return end
H.sdStarted=true
S.sdAt=ay(t)/10
OF.util.publish(al.sd,string.format("%.0f",ay(t)))
aS()
end
if S.order==nil then return end
while H.sdApplied<#S.order do
local k=H.sdApplied+1
local ed=S.order[k]
if az(f,S.order,k,S.sdAt)>t then break end
H.sdApplied=k
local b=ai(ed,t)
if b~=nil then H.bombs[b.id]=nil H.dirtyBombs=true end
local fe=aK(f,ed,t)
if fe~=nil then bb(fe)end
local index=f.softAt[ed]
if index~=nil and not H.gone[index]then
H.gone[index]=true
H.got[index]=true
H.dirtyBoard=true
end
end
end
local function bu(f,t)
for g,p in pairs(H.pow)do
if av(p,aC.HICCUP,t)and t>=(H.hiccupAt[g]or 0)then
H.hiccupAt[g]=t+3
local gE=OF.util.local_from_global(g)
local m=gE~=nil and gMarioStates[gE]or nil
local ff=(m~=nil and m.pos~=nil)and aj(f,m.pos.x,m.pos.z)or nil
local kind=nil
if ff~=nil and#H.loose<80 then
if p.bombs>K.START_BOMBS then kind=ak.BOMB p.bombs=p.bombs-1
elseif p.fire>K.START_FIRE then kind=ak.FIRE p.fire=p.fire-1
elseif p.speed>0 then kind=ak.SPEED p.speed=p.speed-1 end
end
if kind~=nil then
H.loose[#H.loose+1]={cell=ff,kind=kind}
H.dirtyLoose,H.dirtyPow=true,true
end
end
end
end
local function cj(b,t)
if t-(b.laid or b.t0 or t)>=K.REMOTE_MOST then return false end
local gF=OF.util.local_from_global(b.owner)
if gF==nil or OF.gamemodes.role(gF)~=ab then return false end
return ah(b.owner).remote==true
end
local function ce(t)
if not OF.util.is_host()then return end
local f=aa()
if f==nil then return end
H.frame=H.frame+1
for _,id in ipairs(bX(H.bombs))do
local b=H.bombs[id]
if b~=nil then
if b.motion==1 then
local cy,done=bo(f,b,t)
if cy~=b.cur then
b.cur=cy
H.dirtyBombs=true
end
local hq,hr=T(f,cy)
local step=a6[b.dir+1]
local eu=N(f,hq+step[1],hr+step[2])
if done or not aB(f,eu,t,b)or aO(f,eu)then
b.motion,b.cell,b.to,b.cur=0,cy,cy,nil
H.dirtyBombs=true
end
elseif b.motion==2 and t>=b.t0+K.FLY_TIME then
b.motion,b.cell=0,b.to
if ai(b.cell,t)~=nil and ai(b.cell,t)~=b then
b.cell=b4(f,b.cell,b.dir,1,t,b)
end
H.dirtyBombs=true
end
if H.bombs[id]~=nil and b.fuse==nil and not cj(b,t)then
b.fuse=t+((t-(b.laid or t)>=K.REMOTE_MOST)and 0.3 or K.FUSE)
H.dirtyBombs=true
end
if H.bombs[id]~=nil and b.motion~=2 then
local here=b.motion==1 and b.cur or b.cell
if(b.fuse~=nil and t>=b.fuse)or a1(f,here,t)then
aV(b,t)
end
end
end
end
local keep={}
for _,u in ipairs(H.bursts)do
if t-u.at<=K.BURST_KEEP then keep[#keep+1]=u else H.dirtyBursts=true end
end
H.bursts=keep
for _,p in pairs(H.pow)do
if p.curse~=0 and t>=p.curseUntil then
p.curse,p.curseUntil=0,0
H.dirtyPow=true
end
end
bu(f,t)
cN(t)
c8(t)
if H.dirtyBursts then P()elseif H.frame%3==0 then P()end
end
local function cz(p)
if p==nil then return 0 end
return p.bombs+p.fire+p.speed+p.hearts+(p.kick and 1 or 0)
+(p.glove and 1 or 0)+(p.remote and 1 or 0)+(p.pierce and 1 or 0)
end
local function ee(was,now,t)
if was==nil or now==nil or OF.gamemodes.role(0)~=ab then return end
if now.curse~=0 and now.curse~=was.curse and t<now.curseUntil then
OF.gamemodes.cue("bad",nil,"bgskull")
elseif cz(now)>cz(was)or now.kills>was.kills then
OF.gamemodes.cue("good",nil,"bggood")
end
end
local function fg(t)
local f=S.field
if f==nil then return end
local c9=gGlobalSyncTable[al.board]
if c9~=S.boardText then
S.boardText=c9
local now=a8(c9,f.softCount)
for index in pairs(now)do
if not S.gone[index]then
S.gone[index]=true
bU(f.softCell[index])
end
end
end
local got=gGlobalSyncTable[al.got]
if got~=S.gotText then
S.gotText=got
S.got=a8(got,f.softCount)
end
local co=gGlobalSyncTable[al.loose]
if co~=S.looseText then
S.looseText=co
S.loose={}
local text=type(co)=="string"and co or""
for i=1,#text-2,3 do
S.loose[#S.loose+1]={cell=J(string.sub(text,i,i+1)),
kind=J(string.sub(text,i+2,i+2))}
end
end
local ev=gGlobalSyncTable[al.pow]
if ev~=S.powText then
S.powText=ev
local was=S.pow[U()]
S.pow={}
local text=type(ev)=="string"and ev or""
for g=0,15 do
local p=bR(string.sub(text,g*cm+1,g*cm+cm))
if p~=nil then S.pow[g]=p end
end
ee(was,S.pow[U()],t)
end
local bombs=OF.util.joined(aR)
if bombs~=S.bombsText then
S.bombsText=bombs
local was=S.bombs or{}
S.bombs={}
for i=1,#bombs-bO+1,bO do
local b=bF(string.sub(bombs,i,i+bO-1))
if b~=nil then
local old=was[b.id]
if old~=nil and old.owner==b.owner then b.boomed,b.bornAt=old.boomed,old.bornAt end
S.bombs[b.id]=b
end
end
end
local b_=OF.util.joined(aI)
if b_~=S.burstText then
S.burstText=b_
for i=1,#b_-bz+1,bz do
local u=br(string.sub(b_,i,i+bz-1))
if u~=nil then
local key=u.id.."@"..ay(u.at)
if S.bursts[key]==nil then
u.heard=t
u.cells=bd(f,u)
u.fresh=true
S.bursts[key]=u
end
end
end
end
for key,u in pairs(S.bursts)do
if t-u.heard>K.BURST_KEEP+1 then S.bursts[key]=nil end
end
local sd=gGlobalSyncTable[al.sd]
S.sdAt=tonumber(sd)~=nil and tonumber(sd)/10 or nil
local da=gGlobalSyncTable[al.seats]
if da~=S.seatsText then
S.seatsText=da
S.seats={}
S.seatUntil=0
local digits,dP=string.match(tostring(da or""),"^(%x+) (%d+)$")
if digits~=nil then
for i=1,#digits do S.seats[#S.seats+1]=tonumber(string.sub(digits,i,i),16)end
S.seatUntil=(tonumber(dP)or 0)/10
end
end
end
local function eI(gc,t)
for _,u in pairs(S.bursts)do
if t-u.heard<=K.FLAME_HOLD and u.cells[gc]then return u end
end
return nil
end
local function cA(b,t)
if b.motion==1 and S.field~=nil then
local gd=bo(S.field,b,t)
return gd
end
if b.motion==2 then return nil end
return b.cell
end
local function aP(ge,t)
for _,b in pairs(S.bombs)do
if cA(b,t)==ge then return b end
end
return nil
end
local function eJ(f,fh)
local index=f.softAt[fh]
if index~=nil and S.gone[index]and f.item[index]~=nil and not S.got[index]then
return f.item[index]
end
for _,fi in ipairs(S.loose)do
if fi.cell==fh then return fi.kind end
end
return nil
end
local cB="bobomb_seg8_anims_0802396C"
local function fj(o,rate)
local ew=gObjectAnimations~=nil and gObjectAnimations[cB]or nil
if ew==nil then return end
o.oAnimations=ew
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,rate or 0.4)
end
local function db(f,b,t)
if b.motion==1 then
local hs,ht=G(f,b.from or b.cell)
local gG,gH=T(f,b.from or b.cell)
local hu,hv=T(f,b.to or b.cell)
local gI=math.abs(hu-gG)+math.abs(hv-gH)
local went=math.min(math.max(t-b.t0,0)*K.KICK_SPEED,gI)
local dir=a6[(b.dir or 0)+1]
return hs+dir[1]*went*K.CELL,f.y,ht+dir[2]*went*K.CELL
elseif b.motion==2 then
local gJ,gK=G(f,b.from or b.cell)
local hw,hx=G(f,b.to or b.cell)
local k=math.min(math.max((t-b.t0)/K.FLY_TIME,0),1)
local fk=0
if b.revenge then fk=(1-k)*K.CELL*K.TALL_HARD end
return gJ+(hw-gJ)*k,f.y+fk+math.sin(k*math.pi)*K.FLY_HIGH,
gK+(hx-gK)*k
end
local x,z=G(f,b.cell)
return x,f.y,z
end
local function dc(f,t)
S.booms=0
local m=gMarioStates[0]
for id,b in pairs(S.bombs)do
local o=S.drawnBombs[id]
local x,y,z=db(f,b,t)
if aN(o)then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_BLACK_BOBOMB,x,y,z,nil)
S.drawnBombs[id]=o
if o~=nil then
fj(o)
OF.gamemodes.round_sound_from(o,SOUND_OBJ_BOBOMB_WALK)
end
b.bornAt=t
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
local scale=1+0.05*math.sin(t*8)
local fl=b.fuse~=nil and b.fuse-t<1
if fl then
scale=scale*((math.floor(t*12)%2==0)and 1.25 or 1.0)
OF.gamemodes.round_sound_from(o,SOUND_AIR_BOBOMB_LIT_FUSE)
if m~=nil and m.pos~=nil and OF.gamemodes.role(0)==ab then
local dx,dz=m.pos.x-x,m.pos.z-z
local ex=(b.fire+1)*K.CELL
if(math.abs(dx)<K.CELL*0.5 and math.abs(dz)<ex)
or(math.abs(dz)<K.CELL*0.5 and math.abs(dx)<ex)then
OF.gamemodes.cue("hazard",nil,"bgline")
end
end
end
if o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,
fl and 3.0 or 0.4)
end
OF.util.optional("obj_scale",nil,o,scale*K.BOMB_SCALE)
if b.fuse~=nil and t>=b.fuse and not b.boomed and(b.motion or 0)~=2 then
if O.boom_at(f,x,z,b.cell,t,id)~=nil then b.boomed=true end
end
S.lastSeen[id]={x=x,z=z,cell=b.cell,b=b,at=t}
end
end
for id,o in pairs(S.drawnBombs)do
if S.bombs[id]==nil then
local bw=S.lastSeen[id]
if bw==nil or t-bw.at>=K.MISSING_GRACE then
if bw~=nil and not bw.b.boomed and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
bw.b.boomed=true
O.boom_at(f,bw.x,bw.z,bw.cell,t,id)
end
X(o)
S.drawnBombs[id]=nil
S.lastSeen[id]=nil
end
end
end
local aw=S.pendingLay
if aw~=nil then
if aP(aw.cell,t)~=nil or t-aw.at>1 then
X(aw.o)
S.pendingLay=nil
elseif aN(aw.o)then
local x,z=G(f,aw.cell)
aw.o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_BLACK_BOBOMB,
x,f.y,z,nil)
if aw.o~=nil then
fj(aw.o)
OF.util.optional("obj_scale",nil,aw.o,K.BOMB_SCALE)
end
end
end
end
function O.boom_at(f,x,z,gf,t,id)
S.boomed=S.boomed or{}
local key=id~=nil and("b"..tostring(id))or gf
local at=S.boomed[key]
if at~=nil and t-at<K.BOOM_ONCE then return false end
if(S.booms or 0)>=K.BOOMS_PER_FRAME then return nil end
S.booms=(S.booms or 0)+1
S.boomed[key]=t
local o=OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticObject,
E_MODEL_EXPLOSION,x,f.y+100,z,nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=0
S.blasts[#S.blasts+1]={o=o,frame=0}
end
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<1500*1500 then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)
end
OF.gamemodes.round_sound_throttled("bgboom",3,SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
return true
end
local function cO(f,t)
for _,u in pairs(S.bursts)do
local x,z=0,0
if u.fresh then x,z=G(f,u.cell)end
if u.fresh and O.boom_at(f,x,z,u.cell,t,u.id)~=nil then
u.fresh=false
for fm in pairs(u.cells)do
if#S.flames<K.FLAME_DRAW_MAX then
local hy,hz=G(f,fm)
local o=OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticObject,
E_MODEL_RED_FLAME,hy,f.y+20,hz,nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
OF.util.optional("obj_scale",nil,o,6)
o.oAnimState=(fm%8)
S.flames[#S.flames+1]={o=o,untilT=t+K.FLAME_HOLD}
end
end
end
end
end
local live={}
for _,blast in ipairs(S.blasts)do
blast.frame=blast.frame+1
if blast.frame>=9 or aN(blast.o)then
X(blast.o)
else
blast.o.oAnimState=blast.frame
OF.util.optional("obj_scale",nil,blast.o,(blast.frame/9+1)*K.BOOM_SCALE)
live[#live+1]=blast
end
end
S.blasts=live
local keep={}
for _,bB in ipairs(S.flames)do
if t>=bB.untilT or aN(bB.o)then
X(bB.o)
else
bB.o.oAnimState=((bB.o.oAnimState or 0)+1)%8
keep[#keep+1]=bB
end
end
S.flames=keep
end
local function dd(f,t)
local want={}
for index,kind in pairs(f.item)do
if S.gone[index]and not S.got[index]then want["h"..index]={f.softCell[index],kind}end
end
for _,ef in ipairs(S.loose)do want["l"..ef.cell]={ef.cell,ef.kind}end
for key,o in pairs(S.itemObjs)do
local w=want[key]
if w==nil or aN(o)or S.itemKinds[key]~=w[2]then
X(o)
S.itemObjs[key]=nil
end
end
for key,w in pairs(want)do
local o=S.itemObjs[key]
local row=aQ[w[2]]
if o==nil and row~=nil then
local x,z=G(f,w[1])
local model=_G[row.model]
if model~=nil then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,f.y+60,z,nil)
if o~=nil then
OF.util.optional("obj_scale",nil,o,row.scale)
if row.flame then OF.util.optional("obj_set_billboard",nil,o)end
S.itemKinds[key]=w[2]
S.itemObjs[key]=o
end
end
end
if o~=nil then
o.oFaceAngleYaw=math.floor(t*4000)%65536
o.oPosY=f.y+60+15*math.sin(t*3)
if row~=nil and row.flame then o.oAnimState=math.floor(t*20)%8 end
end
end
end
local function de(f,t)
if S.sdAt==nil or S.order==nil then return end
for k,cC in ipairs(S.order)do
local lands=az(f,S.order,k,S.sdAt)
if lands-K.DROP_TIME>t then break end
if S.drops[cC]==nil then
local index=f.softAt[cC]
if index~=nil and not S.gone[index]then
S.gone[index]=true
bU(cC)
end
S.drops[cC]=a9(f,cC,"drop",K.TALL_DROP,O.DROP)or false
end
end
end
local function aW()
return OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
local function b0()
return OF.gamemodes.role(0)==ab
end
local function dQ(cP)
for _,g in ipairs(S.seats)do if g==cP then return true end end
return false
end
local function b1(key,gL,t,name,x,y)
if t-(S.askedAt[key]or-99)<gL then return false end
S.askedAt[key]=t
aE()
if not OF.util.asks(OF.net,"host_does")then return false end
OF.net.host_does(name,x,y)
return true
end
local function cD(text,owner)
if not b0()then return end
OF.gamemodes.set_role(0,ag)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
aE()
if OF.util.asks(OF.net,"host_does")then
OF.net.host_does(aF.down,owner or-1)
end
S.outCause=text
end
local function df(m)
local yaw=(m.faceAngle.y or 0)/32768*math.pi
local sx,gM=math.sin(yaw),math.cos(yaw)
if math.abs(sx)>=math.abs(gM)then return sx>=0 and 0 or 1 end
return gM>=0 and 2 or 3
end
local function judge(f,t,m)
if not b0()or not aW()then return end
if not OF.util.can_play(0)or not bg(0)then return end
local eg=aj(f,m.pos.x,m.pos.z)
if eg==nil then return end
local lands=a0(eg)
if lands~=nil and t>=lands then
cD("Crushed by a pressure block",-1)
return
end
local u=eI(eg,t)
if u==nil or m.pos.y>f.y+K.CELL*K.TALL_HARD then return end
if t<S.heartUntil then return end
local p=a_(U())
if p.hearts>0 then
S.heartUntil=t+2
b1("heart",0.5,t,aF.heart)
OF.gamemodes.cue("bad",nil,"bgheart")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("HEART LOST"),nil,{quiet=true})
end
return
end
local owner=u.owner+(u.revenge and 16 or 0)
if u.owner==U()and not u.revenge then
cD("Caught in your own blast",owner)
else
cD("Caught in a blast",owner)
end
end
local function ck(f,t,m)
local cE=aj(f,m.pos.x,m.pos.z)
local eK=m.pos.y<=f.y+20
if cE~=nil and not solid(f,cE,t)and eK then
S.lastFree={x=m.pos.x,z=m.pos.z,cell=cE}
end
if cE==nil then return false end
if solid(f,cE,t)and m.pos.y>f.y+K.TOP_ABOVE and S.lastFree~=nil then
local x,z=G(f,S.lastFree.cell)
OF.util.place_player(0,x,f.y,z)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
return true
end
return false
end
local ad={x=0,z=0}
local function dg(f,t,m)
local b8=aj(f,m.pos.x,m.pos.z)
local refused=nil
if b8~=nil and aP(b8,t)~=nil then
local cU=aj(f,ad.x,ad.z)
if cU~=nil and cU~=b8 then
refused=b8
local dh=aj(f,m.pos.x,ad.z)
local di=aj(f,ad.x,m.pos.z)
if dh~=nil and dh~=b8 and aP(dh,t)==nil then
m.pos.z=ad.z
elseif di~=nil and di~=b8 and aP(di,t)==nil then
m.pos.x=ad.x
else
m.pos.x,m.pos.z=ad.x,ad.z
end
end
end
ad.x,ad.z=m.pos.x,m.pos.z
return refused
end
local am={x=0,y=64}
local function ey(m,p,t)
local pad=m.controller
if pad~=nil then
if av(p,aC.REVERSE,t)then
pad.stickX,pad.stickY=-(pad.stickX or 0),-(pad.stickY or 0)
end
if av(p,aC.NOSTOP,t)then
if(pad.stickMag or 0)<32 then
pad.stickX,pad.stickY,pad.stickMag=am.x,am.y,64
end
end
if(pad.stickMag or 0)>=32 then am.x,am.y=pad.stickX,pad.stickY end
end
local a3=1+K.SPEED_STEP*(p.speed or 0)
if av(p,aC.FAST,t)then a3=1.6 end
if av(p,aC.SLOW,t)then a3=0.55 end
local eh=m.action~=nil and not OF.util.has_flag(m.action,ACT_FLAG_AIR)
if not eh then return end
if a3>1 then
OF.util.speed_up(m,math.min(m.intendedMag or 0,K.WALK_TARGET)*a3)
elseif a3<1 and(m.forwardVel or 0)>K.WALK_TARGET*a3 then
m.forwardVel=K.WALK_TARGET*a3
end
end
local function fK(f,t,m,p,refused)
local aT=aj(f,m.pos.x,m.pos.z)
if aT==nil then return end
OF.input.poll(m)
local cF=OF.input.pressed(B_BUTTON)
local cG=m.action~=nil and not OF.util.has_flag(m.action,ACT_FLAG_AIR)
if refused~=nil and p.kick and(m.forwardVel or 0)>8 then
local gN,gO=T(f,aT)
local gP,gQ=T(f,refused)
local dir=nil
if gP>gN then dir=0 elseif gP<gN then dir=1
elseif gQ>gO then dir=2 elseif gQ<gO then dir=3 end
if dir~=nil and b1("kick"..refused,0.4,t,aF.kick,refused,dir)then
OF.gamemodes.round_sound(SOUND_ACTION_HIT)
end
end
if p.remote then
local cV=false
for _,b in pairs(S.bombs)do
if b.owner==U()and b.fuse==nil then cV=true end
end
if cV then
if OF.input.pressed(Z_TRIG)then b1("boom",0.15,t,aF.boom)end
OF.input.take(m,Z_TRIG)
end
end
if cF and cG then
local dir=df(m)
local hA,hB=T(f,aT)
local ez=N(f,hA+a6[dir+1][1],hB+a6[dir+1][2])
if p.glove and aP(ez,t)~=nil then
b1("punch",0.3,t,aF.punch,ez,dir)
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
if(m.forwardVel or 0)>=28 then OF.input.take(m,B_BUTTON)end
return
end
OF.input.take(m,B_BUTTON)
if av(p,aC.INABILITY,t)then
OF.gamemodes.cue("bad",nil,"bgnolay")
return
end
if aP(aT,t)==nil and not solid(f,aT,t)then
if b1("lay",0.15,t,aF.lay,aT)then
if S.pendingLay~=nil then X(S.pendingLay.o)end
S.pendingLay={cell=aT,at=t}
end
end
elseif cF then
OF.input.take(m,B_BUTTON)
end
if av(p,aC.DIARRHEA,t)and cG and aP(aT,t)==nil then
b1("lay",0.4,t,aF.lay,aT)
end
if eJ(f,aT)~=nil then b1("get"..aT,0.5,t,aF.get,aT)end
local mine=a_(U())
if mine.curse==0 or t>=mine.curseUntil then
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
local gg=entry.localIndex
local g=aA(gg)
local other=gMarioStates[gg]
if gg~=0 and g~=nil and other~=nil and other.pos~=nil then
local q=a_(g)
if q.curse~=0 and t<q.curseUntil then
local dx,dz=other.pos.x-m.pos.x,other.pos.z-m.pos.z
if dx*dx+dz*dz<90*90 then
b1("curse",1,t,aF.curse,g)
end
end
end
end
end
end
local function ei(f,m)
local ej=math.floor((m.pos.x-f.x)/K.CELL+(f.w+1)/2+0.5)
local ek=math.floor((m.pos.z-f.z)/K.CELL+(f.h+1)/2+0.5)
ej=math.max(0,math.min(f.w+1,ej))
ek=math.max(0,math.min(f.h+1,ek))
local gR=math.min(ej,f.w+1-ej)
local gS=math.min(ek,f.h+1-ek)
if gR<=gS then ej=(ej<=(f.w+1)/2)and 0 or f.w+1
else ek=(ek<=(f.h+1)/2)and 0 or f.h+1 end
return N(f,ej,ek)
end
function O.on_rim(f,x,y,z)
local top=f.y+K.CELL*K.TALL_HARD
local fo=aj(f,x,z)
return fo~=nil and f.hard[fo]=="border"and y>=top-40
end
function O.rim_fence(m)
if m==nil or m.playerIndex~=0 or not S.wasSeated then
S.rimLast=nil
return false
end
local f=S.field
if f==nil then return false end
if O.on_rim(f,m.pos.x,m.pos.y,m.pos.z)then
S.rimLast=S.rimLast or{}
S.rimLast.x,S.rimLast.y,S.rimLast.z=m.pos.x,m.pos.y,m.pos.z
return false
end
local dj=S.rimLast
if dj==nil then return false end
m.pos.x,m.pos.y,m.pos.z=dj.x,dj.y,dj.z
m.vel.x,m.vel.z=0,0
if(m.vel.y or 0)<0 then m.vel.y=0 end
m.forwardVel=0
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then
set_mario_action(m,ACT_IDLE or 0x0C400201,0)
end
return true
end
OF.gamemodes.hook("blastgrid",HOOK_MARIO_UPDATE,function(m)O.rim_fence(m)end)
local function cQ(f,t,m)
local top=f.y+K.CELL*K.TALL_HARD
local fp=aj(f,m.pos.x,m.pos.z)
local fL=O.on_rim(f,m.pos.x,m.pos.y,m.pos.z)
if not fL then
local gh=ei(f,m)
local x,z=G(f,gh)
OF.net.snap_to(x,top+10,z,nil)
return
end
OF.input.poll(m)
if OF.input.pressed(B_BUTTON)then
OF.input.take(m,B_BUTTON)
local yaw=(m.faceAngle.y or 0)/32768*math.pi
local hC=m.pos.x+math.sin(yaw)*K.CELL*K.LOB_CELLS
local hD=m.pos.z+math.cos(yaw)*K.CELL*K.LOB_CELLS
local target=aj(f,hC,hD)
if target==nil then
local gi,gj=T(f,fp)
local ix=gi==0 and K.LOB_CELLS or(gi==f.w+1 and f.w+1-K.LOB_CELLS or gi)
local iz=gj==0 and K.LOB_CELLS or(gj==f.h+1 and f.h+1-K.LOB_CELLS or gj)
target=N(f,ix,iz)
end
if b1("lob",0.5,t,aF.lob,fp,target)then
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
end
end
end
local function el(f)
if S.placedFor==f.text then return end
local eo=f.startOf[U()]
if eo==nil then return end
if not b0()then return end
S.placedFor=f.text
local x,z=G(f,eo)
local yaw=math.atan(f.x-x,f.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
S.lastFree={x=x,z=z,cell=eo}
ad.x,ad.z=x,z
end
local function dR(f)
local back=gGlobalSyncTable[al.back]
if back==nil or back==S.backSeen then return end
S.backSeen=back
local serial,g,fq=string.match(tostring(back),"^(%d+) (%d+) (%d+)$")
if tonumber(g)~=U()or OF.gamemodes.role(0)~=ag then return end
OF.gamemodes.set_role(0,ab)
OF.gamemodes.set_ghost(false)
local x,z=G(f,tonumber(fq))
OF.net.snap_to(x,f.y+10,z,nil)
S.lastFree={x=x,z=z,cell=tonumber(fq)}
ad.x,ad.z=x,z
OF.gamemodes.cue("good",nil,"bgback")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("BACK IN"),OF.lang.t("Revenge"),{quiet=true})
end
end
local mode={
key="blastgrid",
hearsAll=true,
resultsBy="survival",
name="Blast Grid",
blurb="lay Bob-ombs on a grid of blocks - every blast is a cross",
aims={[ab]="Blast the others - and stay out of every cross, yours too."},
how="B lays a Bob-omb; it bursts in a cross, row and column.\n"
.."A blast breaks soft blocks and sets off other Bob-ombs.\n"
.."Blocks drop power-ups: bombs, fire, speed, kick, glove, more.\n"
.."A blast takes you out, yours too - a Heart saves you once.\n"
.."With the Remote, Z sets off your oldest Bob-omb. A Skull curses.\n"
.."Sudden death drops blocks in the last minute (its own row).\n"
.."Out? Throw Bob-ombs from the wall. Last one up wins.",
minPlayers=2,
maps={"empty"},
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
studio={tint={150,150,140}},
defaultLimit=180,
saysOut=true,
lensRole=ag,
music=SEQ_LEVEL_UNDERGROUND,
options={
{key="field",name="Field size",
help="the field grows with the players - this is how much",
choices={
{key="ordinary",name="normal",
help="32 open cells each: 13 x 11 for four, 27 x 25 for sixteen"},
{key="big",name="bigger",
help="40 cells a player - longer rounds, fewer early blasts"},
{key="small",name="smaller",
help="26 cells a player - a crowded field"},
}},
{key="revenge",name="Revenge from the wall",
help="out players throw Bob-ombs from the wall, four at a time",
choices={
{key="off",name="off",
help="out players only watch"},
{key="on",name="on",
help="one Bob-omb at a time, fire 2 - gone in sudden death"},
{key="super",name="super",
help="a wall blast that takes somebody buys you back in"},
}},
{key="sudden",name="Sudden death",
help="the last minute: blocks fall until the middle is left",
choices={
{key="spiral",name="a spiral from the edge",
help="clockwise from the corner, ring by ring"},
{key="random",name="in random order",
help="the same cells, falling anywhere"},
{key="off",name="off",
help="the buzzer ends it, and all still up share it"},
}},
{key="items",name="Power-ups in the blocks",
help="how many soft blocks hide a power-up",
choices={
{key="classic",name="normal",help="three blocks in ten, the series' share"},
{key="more",name="more",help="nearly half of them"},
{key="fewer",name="fewer",help="about one in seven"},
}},
{key="skulls",name="Skulls",
help="a skull is a ten-second curse, passed on by touch",
choices={
{key="on",name="in the blocks",help="eleven curses, ten seconds each"},
{key="off",name="none",help="only power-ups that help"},
}},
},
presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="royale",name="Battle Royale",help="super revenge, more power-ups",
sets={revenge="super",items="more"}},
{key="pure",name="Pure",help="no skulls, fewer power-ups",
sets={items="fewer",skulls="off"}},
},
out_cause=function()return S.outCause end,
}
local bC=nil
local function bq()
local entry=OF.util.asks(OF.modifiers,"BY_KEY")and OF.modifiers.BY_KEY["view"]or nil
if entry==nil or entry.levels==nil then return nil end
local best,bM=nil,nil
for index,step in ipairs(entry.levels)do
local stand=step.view
if type(stand)=="table"and#stand>=4 then
local away=(stand[1]or 0)+(stand[2]or 0)
local up=(stand[3]or 0)+(stand[4]or 0)
if away>0 and(bM==nil or up/away>bM)then
best,bM=index,up/away
end
end
end
return best
end
mode.steepest_view=bq
local function cl()
if not OF.util.is_host()or not OF.util.asks(OF.modifiers,"set_round_level")then return end
local step=bq()
if step==nil then return end
local was=OF.util.asks(OF.modifiers,"level")and OF.modifiers.level("view")or 0
if OF.modifiers.set_round_level("view",step)==true then bC=was end
end
local function bx()
if bC==nil then return end
local was=bC
bC=nil
if OF.util.is_host()and OF.util.asks(OF.modifiers,"set_round_level")then
OF.modifiers.set_round_level("view",was)
end
end
function mode.setup(players,gq)
cl()
local ax={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ab)
local g=aA(entry.localIndex)
if g~=nil then ax[#ax+1]=g end
end
table.sort(ax)
local seed=math.random(1,999999)
for i=#ax,2,-1 do
local j=math.floor(ao(seed,i,21)*i)+1
ax[i],ax[j]=ax[j],ax[i]
end
local digits={}
for _,g in ipairs(ax)do digits[#digits+1]=string.format("%x",g)end
local eM=aZ("field","ordinary")
local eN=aZ("items","classic")
local ep=aZ("skulls","on")
local w,h=bP(#ax,bi[eM]or bi.ordinary)
OF.util.publish(al.field,string.format("%.0f %.0f %.0f %.0f %s %s",seed,w,h,
bj[eN]or bj.classic,ep=="off"and"0"or"1",
table.concat(digits)))
end
function mode.pin()
local key=bT()
if key==nil then
H.noRoom=true
return
end
H.noRoom=false
local gT=gNetworkPlayers[0]
OF.util.publish(al.at,string.format("%s %.0f %.0f",key,gT.currLevelNum,
gT.currAreaIndex))
end
local function cR()
if not OF.util.is_host()then return end
H.bombs,H.nextId,H.bursts={},1,{}
H.gone,H.got,H.loose,H.pow,H.revealedAt={},{},{},{},{}
H.dirtyBombs,H.dirtyBursts,H.dirtyBoard,H.dirtyPow,H.dirtyLoose=
false,false,false,true,false
H.frame,H.outOrder,H.downSeen,H.seats,H.seatUntil=0,{},{},{},0
H.sdStarted,H.sdApplied,H.hiccupAt,H.backPending=false,0,{},{}
for _,key in ipairs(aR)do OF.util.publish(key,nil)end
for _,key in ipairs(aI)do OF.util.publish(key,nil)end
for _,key in ipairs(cX)do OF.util.publish(key,nil)end
bI()
end
local function aM()
S.boardText,S.gotText,S.looseText,S.powText=nil,nil,nil,nil
S.gone,S.got,S.loose,S.pow={},{},{},{}
S.bombs,S.bombsText,S.bursts,S.burstText={},nil,{},nil
S.sdAt,S.seats,S.seatUntil,S.seatsText=nil,{},0,nil
S.askedAt,S.heartUntil,S.hurryShown={},0,nil
S.backSeen=gGlobalSyncTable[al.back]
S.wasSeated=false
S.boomed={}
am.x,am.y=0,64
local m=gMarioStates[0]
if m~=nil and m.pos~=nil then ad.x,ad.z=m.pos.x,m.pos.z end
end
O.forget_round=aM
O.last_stick=function()return am.x,am.y end
O.steer=ey
function mode.on_start()
cR()
aM()
aE()
S.outCause,S.sdSaid=nil,nil
end
function mode.scenery()
local cp=OF.gamemodes.state()
if cp~=OF.gamemodes.ACTIVE and cp~=OF.gamemodes.COUNTDOWN then
if S.built then aD()end
if OF.gamemodes.sceneryGone then O.let_the_camera_go()end
return
end
local key,place=bT()
local text=gGlobalSyncTable[al.field]
if key==nil or type(text)~="string"or not OF.util.round_screen()then
if S.built then aD()end
O.let_the_camera_go()
return
end
if text~=S.fieldText then
S.fieldText=text
S.field=aY(text,place)
S.order,S.orderAt=nil,nil
aM()
if S.built then aD()end
end
local f=S.field
if f==nil then return end
if S.order==nil then
S.order=bl(f,aZ("sudden","spiral")=="random")
S.orderAt={}
for k,gk in ipairs(S.order)do S.orderAt[gk]=k end
end
local t=cp==OF.gamemodes.ACTIVE and OF.gamemodes.since_start()or 0
fg(t)
if not S.built then cM(f)end
el(f)
if cp~=OF.gamemodes.ACTIVE then return end
dR(f)
de(f,t)
dc(f,t)
cO(f,t)
dd(f,t)
O.hold_the_camera(f)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil then judge(f,t,m)end
end
local aU={UP=2600,BACK=550,EASE=0.25,
POS_H=0.3,POS_V=0.3,FOC_H=0.8,FOC_V=0.3}
aU.ZOOM_EASE=0.06
aU.FIT=1.25
function O.wide_lens(f)
local cells=math.max(f.w or 13,f.h or 11)+2
local half=cells*K.CELL/2
local up=math.max(aU.UP,half*aU.FIT/math.tan(math.rad(22.5)))
return up,aU.BACK*up/aU.UP
end
local R=nil
local function aX(eA,x,y,z)
if eA==nil then return end
eA.x,eA.y,eA.z=x,y,z
end
function O.let_the_camera_go()
if R==nil then return false end
R=nil
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=aU.POS_H,aU.POS_V
s.focHSpeed,s.focVSpeed=aU.FOC_H,aU.FOC_V
end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function O.hold_the_camera(f)
local s=gLakituState
if s==nil or s.pos==nil or f==nil or not bg(0)or OF.util.hands_on()~=nil then
O.let_the_camera_go()
return nil
end
local m=gMarioStates[0]
local fM,fy,fN
local up,back=aU.UP,aU.BACK
if OF.gamemodes.role(0)==ab and m~=nil and m.pos~=nil then
fM,fy,fN=m.pos.x,f.y,m.pos.z
else
fM,fy,fN=f.x or 0,f.y,f.z or 0
up,back=O.wide_lens(f)
end
if R==nil then
R={x=fM,z=fN,up=up,back=back}
OF.util.optional("skip_camera_interpolation",nil)
else
R.x=R.x+(fM-R.x)*aU.EASE
R.z=R.z+(fN-R.z)*aU.EASE
R.up=(R.up or up)+(up-(R.up or up))*aU.ZOOM_EASE
R.back=(R.back or back)+(back-(R.back or back))*aU.ZOOM_EASE
end
local px,py,pz=R.x,fy+R.up,R.z+R.back
aX(s.pos,px,py,pz)
aX(s.curPos,px,py,pz)
aX(s.goalPos,px,py,pz)
aX(s.focus,R.x,fy,R.z)
aX(s.curFocus,R.x,fy,R.z)
aX(s.goalFocus,R.x,fy,R.z)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=0
return py
end
local bD=nil
function O.swallowed(m,fs)
if m==nil or m.playerIndex~=0 then return nil end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return nil
end
if OF.gamemodes.role(0)~=ab then return nil end
if bD==nil then
bD={}
for _,fQ in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,ACT_LONG_JUMP,
ACT_BACKFLIP,ACT_SIDE_FLIP,ACT_STEEP_JUMP,ACT_HOLD_JUMP,
ACT_WALL_KICK_AIR,ACT_SPECIAL_TRIPLE_JUMP,
ACT_FORWARD_ROLLOUT,ACT_BACKWARD_ROLLOUT,
ACT_GROUND_BONK,ACT_SOFT_BONK,ACT_AIR_HIT_WALL})do
if fQ~=nil then bD[fQ]=true end
end
end
if bD[fs]then return 1 end
return nil
end
OF.gamemodes.hook("blastgrid",HOOK_BEFORE_SET_MARIO_ACTION,function(m,ft)
return O.swallowed(m,ft)
end)
function mode.before_mario_update(m)
local f=S.field
if f==nil or not aW()or not S.built then return end
if not bg(0)then return end
local t=OF.gamemodes.since_start()
if R~=nil and m.area~=nil and m.area.camera~=nil then
m.area.camera.yaw=0
end
if OF.gamemodes.role(0)==ag then
local eq=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if aJ()~="off"and S.sdAt==nil and dQ(U())and not eq then
S.wasSeated=true
cQ(f,t,m)
else
if S.wasSeated then
S.wasSeated=false
local x,z=G(f,N(f,0,0))
OF.net.snap_to(x-K.CELL,f.y+10,z-K.CELL,nil)
end
OF.gamemodes.set_ghost(true)
end
return
end
if not b0()then return end
local p=a_(U())
if ck(f,t,m)then return end
local refused=dg(f,t,m)
ey(m,p,t)
fK(f,t,m,p,refused)
end
function mode.update()
if not b0()or not aW()then return end
local m=gMarioStates[0]
if m==nil then return end
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
end
local fu=8
local function cH()
local list={}
local early=OF.gamemodes.since_start()<fu
for _,entry in ipairs(OF.gamemodes.with_role(ab))do
if OF.util.can_play(entry.localIndex)and(early or bg(entry.localIndex))then
list[#list+1]=entry
end
end
return list
end
function mode.host_update()
if H.noRoom then
OF.gamemodes.abandon("Blast Grid needs The Tiles.")
return
end
ce(OF.gamemodes.since_start())
local now=OF.gamemodes.since_start()
for g,at in pairs(H.backPending)do
local gU=OF.util.local_from_global(g)
if(gU~=nil and OF.gamemodes.role(gU)==ab)or now-at>3 then
H.backPending[g]=nil
end
end
for _,entry in ipairs(OF.gamemodes.with_role(ag))do
local g=aA(entry.localIndex)
if g~=nil and not H.downSeen[g]and H.backPending[g]==nil and S.field~=nil then
H.downSeen[g]=true
H.outOrder[#H.outOrder+1]=g
b6(S.field,ah(g),g,OF.gamemodes.since_start())
H.pow[g]=aG()
H.dirtyPow=true
end
end
local up=cH()
if#up==1 then
local gV=up[1].np or gNetworkPlayers[up[1].localIndex]
OF.gamemodes.finish("@ won.",gV.name,gV.name)
elseif#up==0 and#OF.gamemodes.with_role(ag)>0 then
OF.gamemodes.finish("Nobody won - the last blasts took everybody.")
elseif#up==0 then
OF.gamemodes.abandon("Nobody left on the field.")
end
end
function mode.on_timeout()
local up=cH()
if#up==1 then
local gW=up[1].np or gNetworkPlayers[up[1].localIndex]
OF.gamemodes.finish("@ won.",gW.name,gW.name)
return
end
if#up==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(up)do
local gl=entry.np or gNetworkPlayers[entry.localIndex]
if gl~=nil and gl.name~=nil then names[#names+1]=gl.name end
end
OF.gamemodes.finish(#up==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},tostring(#up))
end
function mode.late_join(fO)
return nil
end
mode.seat={
take=function(dl)
local g=OF.gamemodes.global_of(dl)
if g==nil then return nil end
local kept={pow=H.pow[g],down=H.downSeen[g]}
H.pow[g],H.downSeen[g],H.backPending[g],H.hiccupAt[g]=nil,nil,nil,nil
H.dirtyPow=true
return kept
end,
give=function(dm,kept,fv)
local g=OF.gamemodes.global_of(dm)
if g==nil then return end
if fv=="back"and type(kept)=="table"then
H.pow[g],H.downSeen[g]=kept.pow,kept.down
elseif fv=="out"then
H.pow[g],H.downSeen[g]=nil,true
else
H.pow[g],H.downSeen[g]=nil,nil
end
H.dirtyPow=true
end,
}
function mode.cleanup()
bx()
O.let_the_camera_go()
aD()
S.field,S.fieldText,S.order,S.orderAt=nil,nil,nil,nil
aM()
S.placedFor,S.lastFree,S.pendingLay=nil,nil,nil
if OF.util.is_host()then
for _,key in ipairs(aR)do OF.util.publish(key,nil)end
for _,key in ipairs(aI)do OF.util.publish(key,nil)end
for _,key in ipairs(dU)do OF.util.publish(key,nil)end
H.bombs,H.bursts={},{}
end
end
function mode.terms()
local cW=OF.gamemodes.option_showing(mode.key,"revenge")or"off"
local fw=OF.gamemodes.option_showing(mode.key,"sudden")or"spiral"
local first=(cW=="off")and"no revenge"or
(cW=="super"and"Super revenge"or"wall revenge")
local fx=(fw=="off")and"no sudden death"or"sudden death 1:00"
return OF.lang.fill("last one up, @, @",first,fx)
end
function mode.standing(b2)
if OF.gamemodes.role(b2)==ag then return"OUT"end
if not OF.util.can_play(b2)then return"AWAY"end
return nil
end
local aH={x=0,y=0,z=0}
local bN={x=0,y=0,z=0}
local fz={
{x=-K.CELL/2,z=-K.CELL/2},{x=K.CELL/2,z=-K.CELL/2},
{x=K.CELL/2,z=K.CELL/2},{x=-K.CELL/2,z=K.CELL/2},
}
local function cS(f,m)
local function one(gm,kind)
local x,z=G(f,gm)
if(x-m.pos.x)^2+(z-m.pos.z)^2>1100*1100 then return end
aH.x,aH.y,aH.z=x,f.y+190,z
local row=aQ[kind]
if row~=nil and OF.util.world_screen(aH,bN)then
local r,g,b=OF.util.round_tone(kind==ak.SKULL and"bad"or"gold")
OF.util.world_label(bN.x,bN.y,OF.lang.t(row.word),0.6,r,g,b,230)
end
end
for index,kind in pairs(f.item)do
if S.gone[index]and not S.got[index]then one(f.softCell[index],kind)end
end
for _,fB in ipairs(S.loose)do one(fB.cell,fB.kind)end
end
local function dn(f,t)
if S.sdAt==nil or S.order==nil then return end
for k,gn in ipairs(S.order)do
local lands=az(f,S.order,k,S.sdAt)
if lands-K.SHADOW-K.DROP_TIME>t then break end
if lands>t then
local x,z=G(f,gn)
aH.x,aH.y,aH.z=x,f.y+4,z
OF.util.world_outline(aH,fz,4,255,90,60,220)
end
end
end
local function fC(p,t)
local lines={OF.lang.t("B - lay a Bob-omb")}
if p.glove then lines[#lines+1]=OF.lang.t("B facing a Bob-omb - punch it over")end
if p.kick then lines[#lines+1]=OF.lang.t("Run into a Bob-omb - kick it")end
if p.remote then lines[#lines+1]=OF.lang.t("Z - set off your oldest Bob-omb")end
lines[#lines+1]=OF.lang.fill("Speed @ of @",tostring(p.speed),tostring(K.SPEED_STEPS))
OF.util.legend(lines)
end
function mode.hud()
local f=S.field
if f==nil then return end
local t=OF.gamemodes.since_start()
local m=gMarioStates[0]
if S.sdAt~=nil and S.sdSaid~=S.sdAt and t-S.sdAt<3 then
S.sdSaid=S.sdAt
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("SUDDEN DEATH"),OF.lang.t("The blocks are falling"))
end
end
dn(f,t)
local cq=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if OF.gamemodes.role(0)==ag then
OF.gamemodes.out_banner()
if aJ()~="off"and S.sdAt==nil then
if dQ(U())then
cq("wall",OF.lang.t("On the wall"),{prio=50,tone="target"})
OF.util.legend({OF.lang.t("B - throw a Bob-omb in"),
OF.lang.t("One at a time")})
elseif#S.seats>=K.SEATS then
cq("seat",OF.lang.t("Seat in"),{prio=50,tone="mute",
figure=math.max(1,math.floor(S.seatUntil-t+0.5))})
end
end
return
end
if not bg(0)then
OF.gamemodes.away_banner("The field is somewhere else")
return
end
local p=a_(U())
if p.curse~=0 and t<p.curseUntil then
cq("skull",OF.lang.t("Skull"),{prio=70,tone="warn",
figure=math.max(1,math.ceil(p.curseUntil-t))})
end
cq("loadout",nil,{prio=50,icons=mode.loadout_icons(p)})
fC(p,t)
if m~=nil and m.pos~=nil then cS(f,m)end
end
function mode.loadout_icons(p)
local items={{icon="bomb",count=p.bombs,tone="ink"},
{icon="cross",count=p.fire,tone="warn"}}
for _=1,math.max(0,p.hearts or 0)do
items[#items+1]={icon="heart",tone="bad"}
end
return items
end
OF.gamemodes.hook("blastgrid",HOOK_MARIO_UPDATE,function(m)
if m==nil or OF.gamemodes.current()~=mode or not aW()then return end
if OF.gamemodes.role(m.playerIndex)~=ab then return end
local g=aA(m.playerIndex)
if g==nil then return end
local t=OF.gamemodes.since_start()
if not av(a_(g),aC.INVISIBLE,t)then return end
local b9=m.marioBodyState
if b9==nil or type(b9.modelState)~="number"then return end
local dp=0
if m.playerIndex==0 then dp=0x60
elseif(t%1)<K.BLINK then dp=0 else return end
if not OF.util.has_flag(b9.modelState,0x100)then
b9.modelState=b9.modelState-b9.modelState%0x100+0x100+dp
end
end)
O.K=K
O.KEYS=al
O.BOMB_KEYS=aR
O.BURST_KEYS=aI
O.ITEM=ak
O.CURSE=aC
O.PLACES=PLACES
O.field_size=bP
O.LOOK=dS
O.model_of=cs
O.open_cells=bk
O.derive_field=aY
O.start_cells=bE
O.sd_order=bl
O.sd_land_time=az
O.cell_world=G
O.cell_of=aj
O.cell_at=N
O.cell_xz=T
O.pack_bomb=cb
O.unpack_bomb=bF
O.pack_burst=bQ
O.unpack_burst=br
O.pack_pow=cr
O.unpack_pow=bR
O.bits_to_hex=a7
O.hex_to_bits=a8
O.burst_cells=bd
O.slide_cell=bo
O.slide_end=cd
O.landing=b4
O.host_lay=cw
O.host_pow=ah
O.host_burst=aV
O.host_tick=ce
O.host_hiccups=bu
O.apply_item=bV
O.scatter=b6
O.register_asks=aE
O.ASK_DOWN=aF.down
function O.state()return S end
function O.host()return H end
function O.field()return S.field end
function O.use_field(f)
S.field=f
S.fieldText=f~=nil and f.text or nil
if f~=nil then
S.order=bl(f,false)
S.orderAt={}
for k,gp in ipairs(S.order)do S.orderAt[gp]=k end
end
end
O.mode=mode
function mode.pauseControls()
local out=OF.gamemodes.role(0)==ag
local eB={attack=OF.lang.t(out and"Throw a Bob-omb in from the wall"or"Lay a Bob-omb")}
local p=not out and a_(U())or nil
if p~=nil and p.remote then eB.crouch=OF.lang.t("Set off your oldest Bob-omb")end
return OF.pause.walking(eB)
end
mode.contract={
syncKeys={"ofM_BmAt","ofM_BmBack","ofM_BmBoard","ofM_BmBombs","ofM_BmBombs2",
"ofM_BmBombs3","ofM_BmBombs4","ofM_BmBombs5","ofM_BmBombs6","ofM_BmBurst",
"ofM_BmBurst2","ofM_BmBurst3","ofM_BmBurst4","ofM_BmField","ofM_BmGot",
"ofM_BmLoose","ofM_BmPow","ofM_BmSD","ofM_BmSeats"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Lay Bob-ombs, break blocks for power-ups and blast the others. The last one standing wins.",
}
OF.gamemodes.register(mode)
