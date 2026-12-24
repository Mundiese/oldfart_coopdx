OF=OF or{}
local G="sorting"
local ab=20
local PLACES={
empty={x=0,y=0,z=0},
}
local bR={"empty"}
local bX=1250
local ak=330
local aN=200
local N=2000
local b2=2
local aO={outer="blkbrickdarkgrey"}
local cq="breakable_box_seg8_collision_08012D70"
local aw=850
local bf=650
local cr,cL=0.3,0.15
local b3=0.5
local cs=120
local cM,cY=4,2
local ct=36
local bg,b4,cu=14,9,150
local b5=2.5
local dj=5
local bh,cv=2,4
local b6,cw=480,10
local b7=0.75
local b8=200
local bF,bY=55,75
local bi=170
local aP=150+37
local b9=300
local ca=0.3
local a6=500
local aQ="bsclaim"
local bS=0.4
local cx=1.5
local bG="bobomb_seg8_anims_0802396C"
local bw=0
local cb,cy,cc=0.4,1.0,3.0
local cd={"ofM_BsBombs","ofM_BsBombs2","ofM_BsBombs3","ofM_BsBombs4","ofM_BsBombs5",
"ofM_BsBombs6"}
local bH="ofM_BsAt"
local bZ="ofM_BsGot"
local bj="ofM_BsTo"
local ce={"ofM_BsAt","ofM_BsGot","ofM_BsTo"}
local de=168
local aY=24
local az=23000
local bC=3
local ad,aE,bI,cf=0,1,2,3
local cz,cg=0,1
local J={}
local aF=1
local ax=0
local aR=0
local al=false
local T={}
local am=false
local bombs={}
local aG=nil
local drawn={}
local aA={}
local aH={}
local asked={}
local ai={}
local aZ=-1
local P=nil
local ap=0
local aa=false
local aB=nil
local aq=0
local posts={}
local a_={}
local ao,U=false,0
OF.gamemodes.hook("bombsort",HOOK_ON_LEVEL_INIT,function()
drawn,aH,posts,a_={},{},{},{}
ao,U=false,0
end)
local c1="0123456789abcdefghijklmnopqrstuvwxyz"
local function aj(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(c1,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function O(text)
return tonumber(text,36)or 0
end
local aS=1000003.0
local function aI(a,b,dl)
local n=(a*7919.0+b*104729.0+(dl or 0)*15485863.0)%aS
if n<0 then n=n+aS end
n=(n*n+7777.0)%aS
n=(n*1103.0+b*31.0+a)%aS
return n/aS
end
local function bx(players,t)
local rate=cr+cL*math.max(players or 0,1)
rate=rate*(1+b3*math.min(math.max(t or 0,0)/cs,1))
return 1/rate
end
local function bJ(players)
return math.min(cM+cY*math.max(players or 0,1),ct)
end
local function b_(t)
local share=math.min(math.max(t or 0,0)/cu,1)
return bg+(b4-bg)*share
end
local function aL()
local value=gGlobalSyncTable[bj]
if type(value)~="number"or value<=0 then return ab end
return value
end
local function cA(ch)
local row=gPlayerSyncTable[ch]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function a0()
return OF.gamemodes.with_role(G)
end
local function field()
local at=gGlobalSyncTable[bH]
if type(at)~="string"then return nil end
local key=string.match(at,"^(%S+)")
return key~=nil and PLACES[key]or nil
end
local function b0(ci)
local at=gGlobalSyncTable[bH]
local dm=gNetworkPlayers[ci or 0]
if type(at)~="string"or dm==nil then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)$")
return level~=nil and dm.currLevelNum==tonumber(level)
and dm.currAreaIndex==tonumber(area)
end
local function aT(f,dn)
return{x=f.x+(dn and bX or-bX),y=f.y,z=f.z}
end
local function aU(f,x,z,dp)
local p=aT(f,dp)
local dx,dz=x-p.x,z-p.z
return dx*dx+dz*dz<=ak*ak
end
local function X(b,t,f)
local cB=f~=nil and f.y or b.y
if b.state==bI then
local s=math.min(math.max((t-b.t0)/math.max(b.time,0.05),0),1)
local d=b.dist*s
local y=b.y+(cB-b.y)*s+4*b8*s*(1-s)
return b.x+math.sin(b.yaw)*d,y,b.z+math.cos(b.yaw)*d
end
if b.state==ad then
local cC=math.max(t-b.t0,0)*30*dj
return b.x+math.sin(b.yaw)*cC,cB,b.z+math.cos(b.yaw)*cC
end
return b.x,b.y,b.z
end
local function aJ(a7)
local dC=a7~=nil and OF.util.local_from_global(a7)or nil
local m=dC~=nil and gMarioStates[dC]or nil
if m==nil or m.pos==nil then return nil end
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)/32768*math.pi
return m.pos.x+math.sin(yaw)*bF,m.pos.y+bY,
m.pos.z+math.cos(yaw)*bF,m
end
local bk=20
local function bz(b,f)
local who=b.holder~=nil and(b.holder+1)or 0
return aj(b.id%1296,2)
..aj(b.state*2+(b.pink and 1 or 0),1)
..aj(b.x-f.x+az,3)..aj(b.z-f.z+az,3)
..aj(b.y-f.y+az,3)
..aj(math.floor((b.yaw%(2*math.pi))/(2*math.pi)*1296+0.5)%1296,2)
..aj(b.t0*10,3)..aj(b.boom*10,3)..aj(who,1)
..aj(b.dist or 0,2)..aj((b.time or 0)*bk+0.5,1)
end
local c2=string.rep("~",aY)
local function a8(e,f)
if#e~=aY or e==c2 then return nil end
local sp=O(string.sub(e,3,3))
local who=O(string.sub(e,21,21))
return{id=O(string.sub(e,1,2)),
state=math.floor(sp/2),pink=sp%2==1,
x=O(string.sub(e,4,6))-az+f.x,
z=O(string.sub(e,7,9))-az+f.z,
y=O(string.sub(e,10,12))-az+f.y,
yaw=O(string.sub(e,13,14))/1296*2*math.pi,
t0=O(string.sub(e,15,17))/10,
boom=O(string.sub(e,18,20))/10,
holder=who>0 and(who-1)or nil,
dist=O(string.sub(e,22,23)),
time=O(string.sub(e,24,24))/bk}
end
local a1=math.floor(de/aY)
local cU=a1*#cd
local function cN()
local used={}
for _,b in pairs(J)do
if b.seat~=nil then used[b.seat]=true end
end
for c3=0,cU-1 do
if not used[c3]then return c3 end
end
return nil
end
local function bT()
local f=field()
if f==nil then return end
local cD,bK={},-1
for _,b in pairs(J)do
if b.seat~=nil then
cD[b.seat]=b
if b.seat>bK then bK=b.seat end
end
end
local cZ=bK>=0 and math.floor(bK/a1)+1 or 0
for index,key in ipairs(cd)do
local text=nil
if index<=cZ then
local parts={}
for c4=(index-1)*a1,index*a1-1 do
local b=cD[c4]
if b~=nil then parts[#parts+1]=bz(b,f)
elseif c4<bK then parts[#parts+1]=c2 end
end
text=table.concat(parts)
end
OF.gamemodes.publish(key,text)
end
end
local bL=648
local function ah()
local out={}
for g=0,15 do
local c5=(T[g]or 0)+bL
out[#out+1]=aj(math.max(0,math.min(c5,1295)),2)
end
OF.util.publish(bZ,table.concat(out))
end
local function aV(a9)
local text=gGlobalSyncTable[bZ]
if type(text)~="string"or a9==nil then return 0 end
local at=a9*2+1
if#text<at+1 then return 0 end
return O(string.sub(text,at,at+1))-bL
end
local function c6()
local f=field()
if f==nil then return end
local text=OF.util.joined(cd)
if text==aG then return end
aG=text
local c7={}
for i=1,#text-aY+1,aY do
local b=a8(string.sub(text,i,i+aY-1),f)
if b~=nil then
bombs[b.id]=b
c7[b.id]=true
end
end
for id in pairs(bombs)do
if not c7[id]then bombs[id]=nil end
end
end
local function a2(ay,delta)
if ay==nil then return end
T[ay]=(T[ay]or 0)+delta
ah()
end
local function aK(b,t,f,dq)
local x,_,z=X(b,t,f)
local a=aI(b.id,math.floor(t*10)+(dq or 0),3)*2*math.pi
local r=math.sqrt(aI(b.id,math.floor(t*10),4))*aw*0.6
local tx,tz=f.x+math.sin(a)*r,f.z+math.cos(a)*r
b.x,b.y,b.z=x,f.y,z
b.yaw=math.atan(tx-x,tz-z)%(2*math.pi)
b.t0,b.state,b.holder,b.dist,b.time=t,ad,nil,0,0
b.turnAt=t+bh+(cv-bh)*aI(b.id,math.floor(t),5)
al=true
end
local function bA(t,f)
local c8=cN()
if c8==nil then return nil end
local id=aF
aF=aF%1295+1
local b={id=id,pink=aI(id,math.floor(t*10),1)<0.5,
x=f.x,y=f.y,z=f.z,yaw=0,t0=t,boom=t+b_(t)}
b.seat=c8
J[id]=b
aK(b,t,f,7)
return b
end
local function bM(b,t,why,x,z)
b.x,b.z=x or b.x,z or b.z
b.y=field()~=nil and field().y or b.y
b.state,b.holder,b.dist,b.time=cf,nil,why,0
b.t0=t
al=true
end
local function bN(ba)
local dr=ba~=nil and OF.util.local_from_global(ba)or nil
if dr==nil then return nil,nil end
return gMarioStates[dr],dr
end
local function holding(bU)
for _,b in pairs(J)do
if b.state==aE and b.holder==bU then return b end
end
return nil
end
local function bO(b,t,f)
local m=bN(b.holder)
if m~=nil and m.pos~=nil then
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)/32768*math.pi
b.x,b.z=m.pos.x+math.sin(yaw)*80,m.pos.z+math.cos(yaw)*80
end
b.thrower=nil
aK(b,t,f,11)
end
local function cE(t)
if not OF.util.is_host()then return end
local f=field()
if f==nil then return end
aR=aR+1
local out=0
for id,b in pairs(J)do
if b.state==cf then
if t-b.t0>cx then
J[id]=nil
al=true
end
else
out=out+1
if t>=b.boom then
local x,_,z=X(b,t,f)
if b.state==aE then
local hx,_,hz=aJ(b.holder)
if hx~=nil then x,z=hx,hz end
a2(b.holder,-1)
end
bM(b,t,cg,x,z)
elseif b.state==aE then
local m,li=bN(b.holder)
if m==nil or li==nil or not gNetworkPlayers[li].connected
or OF.gamemodes.role(li)~=G or not OF.util.can_play(li)then
bO(b,t,f)
end
elseif b.state==bI then
if t>=b.t0+b.time then
local x,_,z=X(b,b.t0+b.time,f)
if aU(f,x,z,b.pink)then
a2(b.thrower,1)
bM(b,t,cz,x,z)
elseif aU(f,x,z,not b.pink)then
a2(b.thrower,-1)
bM(b,t,cg,x,z)
else
b.x,b.z=x,z
b.thrower=nil
aK(b,t,f,13)
end
end
elseif b.state==ad then
local x,_,z=X(b,t,f)
local dx,dz=x-f.x,z-f.z
local c_=math.sin(b.yaw)*dx+math.cos(b.yaw)*dz>0
if t>=(b.turnAt or 0)
or(c_ and dx*dx+dz*dz>aw*aw)then
aK(b,t,f,17)
end
end
end
end
local players=#a0()
if out<bJ(players)and t>=ax then
if bA(t,f)~=nil then ax=t+bx(players,t)end
end
if al and aR%bC==0 then
al=false
bT()
end
end
local function bl(cF,c9,df)
if not OF.util.is_host()then return false,"Only the host."end
local current=OF.gamemodes.current()
if current==nil or current.key~="bombsort"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local f=field()
local dt=tonumber(cF)or-1
local np=gNetworkPlayers[dt]
local m=gMarioStates[dt]
if f==nil or np==nil or m==nil or m.pos==nil
or OF.gamemodes.role(dt)~=G then
return false,"Not sorting."
end
local t=OF.gamemodes.since_start()
local ae=tonumber(c9)or-1
local what="p"
local aW=tonumber(df)
if ae>=100000 then
what=ae>=200000 and"z"or"t"
ae=ae%100000
end
local b=J[ae]
if b==nil then return false,"No such Bob-omb."end
if what=="t"or what=="z"then
if b.state~=aE or b.holder~=np.globalIndex then return false,"Not holding it."end
if what=="z"then
local cG=b.holder
bO(b,t,f)
if aU(f,b.x,b.z,b.pink)then
a2(cG,1)
bM(b,t,cz,b.x,b.z)
elseif aU(f,b.x,b.z,not b.pink)then
a2(cG,-1)
bM(b,t,cg,b.x,b.z)
end
return true
end
if aW~=nil and not(aW>=0 and aW<1296*64)then
return false,"Bad throw."
end
local cO=math.floor((aW or 0)/64)
local speed=math.min(math.max((aW or 0)%64,0),48)
local yaw=(cO%1296)/1296*2*math.pi
local dN,hy,dO=aJ(np.globalIndex)
b.x,b.y,b.z=dN or m.pos.x,hy or(m.pos.y+bY),dO or m.pos.z
b.yaw,b.t0,b.state,b.holder=yaw,t,bI,nil
b.dist=math.floor(b6+cw*speed)
b.time=b7
b.thrower=np.globalIndex
al=true
return true
end
if b.state~=ad then return false,"Already taken."end
if holding(np.globalIndex)~=nil then return false,"Hands full."end
local x,_,z=X(b,t,f)
if(m.pos.x-x)^2+(m.pos.z-z)^2>a6*a6 then
return false,"Not near it."
end
return OF.gamemodes.contest("bs"..tostring(ae),np.globalIndex,OF.net.claim_stamp(),function(cH)
if b.state~=ad or holding(cH)~=nil then return end
local now=OF.gamemodes.since_start()
local wx,_,wz=X(b,now,field()or f)
b.x,b.z,b.state,b.holder=wx,wz,aE,cH
b.t0=now
al=true
end)
end
local bn=false
local function aC()
if bn then return end
if not OF.util.asks(OF.net,"register_action")then return end
bn=true
OF.net.register_action(aQ,"round_move",bl)
end
local function cj(cP,cI)
if cP==nil or cI==nil then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="bombsort"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.is_host()then return end
local dD=gNetworkPlayers[cI.playerIndex]
local f=field()
if dD==nil or f==nil then return end
local b=holding(dD.globalIndex)
if b~=nil then bO(b,OF.gamemodes.since_start(),f)end
end
local function ag(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function aD(o)
if not ag(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function av()
for id,o in pairs(drawn)do aD(o)drawn[id]=nil end
for i,du in ipairs(aH)do aD(du.o)aH[i]=nil end
for k,da in pairs(a_)do
OF.util.optional("remove_static_object_collision",nil,da)
a_[k]=nil
end
for i,o in pairs(posts)do aD(o)posts[i]=nil end
ao,U=false,0
end
local function dv(o)
local cV=gObjectAnimations~=nil and gObjectAnimations[bG]or nil
if cV==nil then return end
o.oAnimations=cV
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,bw,1.0)
end
local function dw(x,y,z,t)
local o=OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticObject,
E_MODEL_EXPLOSION,x,y+100,z,nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=0
aH[#aH+1]={o=o,frame=0}
end
aA[#aA+1]={x=x,y=y,z=z,t=t}
OF.gamemodes.round_sound_throttled("bsboom",3,SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<1500*1500 then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)
end
end
local function bV(x,y,z)
OF.util.optional("spawn_non_sync_object",nil,id_bhvStarKeyCollectionPuffSpawner,
E_MODEL_NONE,x,y+40,z,nil)
end
local function cJ(o)
if o==nil then return end
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[cq]or nil
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=0,0,0
if o.collisionData~=nil then
local cK=OF.util.optional("load_static_object_collision",nil)
if cK~=nil then a_[math.floor(tonumber(o.oBehParams)or 0)]=cK end
end
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local bb=at_load("hook_behavior",nil,OBJ_LIST_SURFACE,false,
cJ,nil,"of sort wall")
local function bo(which)
local entry=OF.util.asks(OF.spawner,"block_entry")and OF.spawner.block_entry(aO[which])or nil
local id=entry~=nil and entry.model or nil
if id==nil then
local geo=OF.util.asks(OF.spawner,"block_geo")and OF.spawner.block_geo(aO[which])or nil
id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
local function bp(f)
local n=math.floor(2*N/aN+0.5)
local out={}
for dg=0,b2-1 do
local y=f.y+dg*aN
for i=0,n-1 do
local bD=-N+i*aN
out[#out+1]={x=f.x+bD,y=y,z=f.z-N}
out[#out+1]={x=f.x+N,y=y,z=f.z+bD}
out[#out+1]={x=f.x-bD,y=y,z=f.z+N}
out[#out+1]={x=f.x-N,y=y,z=f.z-bD}
end
end
return out
end
local ck=30
local function bq(f)
if ao and posts[1]~=nil and not ag(posts[1])then return end
if U>0 then
U=U-1
return
end
if bb==nil then return end
local di=1
if OF.util.asks(OF.spawner,"build_fit")then di=OF.spawner.build_fit(0)or 1 end
local model=bo("outer")
if model==nil then return end
local whole=true
for k,cQ in ipairs(bp(f))do
local index=k
if posts[index]==nil or ag(posts[index])then
posts[index]=OF.slots.spawn_non_sync(bb,model,cQ.x,cQ.y,cQ.z,
function(o)
o.oBehParams=index
OF.util.optional("obj_scale",nil,o,di)
end)
if posts[index]==nil then whole=false end
end
end
ao=whole
U=whole and 0 or ck
end
local function dA(t,f)
bq(f)
for id,b in pairs(bombs)do
local was=ai[id]
ai[id]=b.state
if b.state==cf then
local o=drawn[id]
if was~=nil and was~=cf then
if b.dist==cg then
dw(b.x,b.y,b.z,t)
else
bV(b.x,b.y,b.z)
OF.gamemodes.round_sound_throttled("bssort",4,SOUND_GENERAL_COIN_SPURT,nil)
end
end
aD(o)
drawn[id]=nil
else
local x,y,z
if b.state==aE then x,y,z=aJ(b.holder)end
if x==nil then x,y,z=X(b,t,f)end
local o=drawn[id]
if ag(o)then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,
b.pink and E_MODEL_BOBOMB_BUDDY or E_MODEL_BLACK_BOBOMB,x,y,z,nil)
drawn[id]=o
if o~=nil then dv(o)end
end
if o~=nil then
local bd=t>=b.boom-b5
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
if b.state==aE then
local hm=select(4,aJ(b.holder))
if hm~=nil and hm.faceAngle~=nil then o.oFaceAngleYaw=hm.faceAngle.y end
else
o.oFaceAngleYaw=math.floor(b.yaw*32768/math.pi)%65536
end
if o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,bw,
bd and cc or(b.state==ad and cy or cb))
end
local scale=1.0
if bd and math.floor(t*12)%2==0 then scale=1.3 end
OF.util.optional("obj_scale",nil,o,scale)
if bd then
OF.gamemodes.round_sound_from(o,SOUND_AIR_BOBOMB_LIT_FUSE)
end
end
end
end
for id,o in pairs(drawn)do
if bombs[id]==nil then aD(o)drawn[id]=nil ai[id]=nil end
end
local live={}
for _,aX in ipairs(aH)do
aX.frame=aX.frame+1
if aX.frame>=9 or ag(aX.o)then
aD(aX.o)
else
aX.o.oAnimState=aX.frame
live[#live+1]=aX
end
end
aH=live
end
local function bt()
local dE=gNetworkPlayers[0]
if dE==nil then return nil end
for id,b in pairs(bombs)do
if b.state==aE and b.holder==dE.globalIndex then return id end
end
return nil
end
local function cW(id,dh,t)
local key=tostring(id)
if asked[key]~=nil and t-asked[key]<bS then return false end
asked[key]=t
aC()
if OF.util.asks(OF.net,"host_does")then
OF.net.host_claims(aQ,id,dh)
return true
end
return false
end
local a3={}
local a4={}
local function holds()
if next(a3)~=nil then return end
local db={
{"ACT_IDLE","ACT_HOLD_IDLE"},{"ACT_WALKING","ACT_HOLD_WALKING"},
{"ACT_DECELERATING","ACT_HOLD_DECELERATING"},{"ACT_FREEFALL","ACT_HOLD_FREEFALL"},
{"ACT_JUMP","ACT_HOLD_JUMP"},{"ACT_JUMP_LAND","ACT_HOLD_JUMP_LAND"},
{"ACT_FREEFALL_LAND","ACT_HOLD_FREEFALL_LAND"},
{"ACT_JUMP_LAND_STOP","ACT_HOLD_JUMP_LAND_STOP"},
{"ACT_FREEFALL_LAND_STOP","ACT_HOLD_FREEFALL_LAND_STOP"},
{"ACT_BUTT_SLIDE","ACT_HOLD_BUTT_SLIDE"},
}
for _,pair in ipairs(db)do
local cX,cR=_G[pair[1]],_G[pair[2]]
if type(cX)=="number"and type(cR)=="number"then
a3[cX]=cR
a4[cR]=true
end
end
for _,name in ipairs({"ACT_HOLD_BEGIN_SLIDING","ACT_HOLD_BUTT_SLIDE_AIR",
"ACT_HOLD_BUTT_SLIDE_STOP","ACT_HOLD_QUICKSAND_JUMP_LAND",
"ACT_HOLD_PANTING_UNUSED","ACT_THROWING","ACT_AIR_THROW","ACT_PLACING_DOWN"})do
if type(_G[name])=="number"then a4[_G[name]]=true end
end
end
local function aM(m)
local best,bE=nil,nil
for id,b in pairs(bombs)do
local o=drawn[id]
if b.state==ad and not ag(o)then
local dx,dz=o.oPosX-m.pos.x,o.oPosZ-m.pos.z
local d=dx*dx+dz*dz
if d<bi*bi and math.abs(o.oPosY-m.pos.y)<150
and(bE==nil or d<bE or(d==bE and id<best))then
best,bE=id,d
end
end
end
return best
end
local function bW(t,f)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
holds()
local mine=bt()
if mine~=nil and P==mine and t-ap>1.0 then P=nil end
if mine==nil and aa and a4[m.action]and m.action~=ACT_THROWING
and m.action~=ACT_AIR_THROW and m.action~=ACT_PLACING_DOWN then
set_mario_action(m,(m.action&ACT_FLAG_AIR)~=0 and ACT_FREEFALL or ACT_IDLE,0)
end
aa=mine~=nil
if mine~=nil and aB~=mine then
aB=mine
local dF=m.action~=nil and(m.action&ACT_FLAG_AIR)~=0
local dc=dF and ACT_HOLD_FREEFALL or ACT_HOLD_IDLE
if dc~=nil and not a4[m.action]then set_mario_action(m,dc,0)end
elseif mine==nil then
aB=nil
end
if mine~=nil and P~=mine then
local b1=m.action
if b1==ACT_THROWING or b1==ACT_AIR_THROW then
P,ap=mine,t
local cS=math.floor(((m.faceAngle.y or 0)%65536)/65536*1296+0.5)%1296
local speed=math.floor(math.min(math.max(aq,0),48))
cW(100000+mine,cS*64+speed,t)
elseif b1==ACT_PLACING_DOWN then
P,ap=mine,t
cW(200000+mine,0,t)
elseif a3[b1]~=nil then
set_mario_action(m,a3[b1],0)
elseif not a4[b1]then
P,ap=mine,t
cW(200000+mine,0,t)
end
elseif mine==nil then
P=nil
if m.controller~=nil and(m.controller.buttonPressed&B_BUTTON)~=0 then
local best=aM(m)
if best~=nil then cW(best,0,t)end
end
end
aq=m.forwardVel or 0
end
local function bP(t)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local live={}
for _,blast in ipairs(aA)do
if t-blast.t<=ca then
live[#live+1]=blast
if not blast.judged and OF.gamemodes.role(0)==G
and OF.util.can_play(0)and not OF.gamemodes.in_grace()then
local dx,dz=m.pos.x-blast.x,m.pos.z-blast.z
if dx*dx+dz*dz<aP*aP
and m.pos.y<blast.y+b9 and m.pos.y+160>blast.y then
blast.judged=true
if atan2s~=nil then m.faceAngle.y=atan2s(-dz,-dx)end
m.forwardVel=-28
m.vel.y=32
if ACT_BACKWARD_AIR_KB~=nil then set_mario_action(m,ACT_BACKWARD_AIR_KB,0)end
OF.gamemodes.cue("bad")
end
end
end
end
aA=live
end
local mode={
key="bombsort",
name="Bomb Sort",
blurb="carry each Bob-omb to its own pen before it blows",
how="Black and pink Bob-ombs walk out of the middle.\n"
.."B picks one up, B again throws it, Z sets it down.\n"
.."Black into the black pen, pink into the pink pen.\n"
.."Right pen: a point. Wrong pen: it blows up, a point off.\n"
.."A fuse that runs out blows it up - in your hands too.\n"
.."First to the target wins, or the most at the clock.",
aims={[G]="Black to the black pen, pink to the pink pen."},
minPlayers=2,
maps={"empty"},
room={rules={interactions=PLAYER_INTERACTIONS_PVP}},
target={name="points to win",
asks="How many points win the round",
default=ab,min=5,max=40,step=5},
defaultLimit=150,
music=SEQ_EVENT_MERRY_GO_ROUND,
teams=false,
studio={tint={150,150,140}},
}
mode.every_for=bx
mode.most_for=bJ
mode.fuse_at=b_
mode.bomb_at=X
mode.pack_bomb=bz
mode.unpack_bomb=a8
mode.got_of=aV
mode.host_claim=bl
mode.spawn_one=bA
function mode.host_bombs()return J end
mode.SEATS=cU
mode.award=a2
mode.in_pen=aU
mode.wall_spots=bp
mode.draw_posts=bq
mode.clear_all=av
function mode.posts_now()return posts end
mode.OUTER_HALF=N
mode.wall_model=bo
mode.WALL_BHV=bb
mode.WALL_LOOK=aO
mode.pen_of=aT
mode.PLACES=PLACES
function mode.setup(players,c0)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(bj,c0.target or ab)
end
local function cl()
if not OF.util.asks(OF.arena,"find")then return nil end
local dB=gNetworkPlayers[0]
if dB==nil then return nil end
for _,bQ in ipairs(bR)do
local place=OF.arena.find(bQ)
if place~=nil and place.level~=nil and place.level==dB.currLevelNum
and(place.area or 1)==(dB.currAreaIndex or 1)then
return bQ
end
end
return nil
end
function mode.pin()
J,aF,ax,al,T={},1,0,false,{}
local key=cl()
if key==nil then
am=true
return
end
am=false
local dG=gNetworkPlayers[0]
OF.util.publish(bH,string.format("%s %.0f %.0f",key,dG.currLevelNum,
dG.currAreaIndex))
ah()
end
local br=false
local function cT(f)
if br then return end
local dH=gNetworkPlayers[0]
if dH==nil or OF.gamemodes.role(0)~=G then return end
br=true
local a=(dH.globalIndex or 0)/16*2*math.pi+math.pi/2
local x,z=f.x+math.sin(a)*bf,f.z+math.cos(a)*bf
local yaw=math.atan(f.x-x,f.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
end
function mode.on_start()
bombs,aG,aA,asked,ai={},nil,{},{},{}
aZ,P,aq,br,aa=-1,nil,0,false,false
aB=nil
av()
aC()
end
function mode.late_join(bs)
OF.gamemodes.set_role(bs,G)
local dI=gNetworkPlayers[bs]
if OF.util.is_host()and dI~=nil then
T[dI.globalIndex]=0
ah()
end
return G
end
function mode.bank(cm)
local dJ=gNetworkPlayers[cm]
if dJ==nil then return nil end
return aV(dJ.globalIndex)
end
function mode.rejoin(cn,kept)
if not OF.util.is_host()then return false end
local dK=gNetworkPlayers[cn]
if dK==nil then return false end
T[dK.globalIndex]=math.floor(tonumber(kept)or 0)
ah()
return true
end
mode.seat={
score="none",
take=function(co)
local g=OF.gamemodes.global_of(co)
if g~=nil then T[g]=nil end
if g~=nil then
for _,b in pairs(J)do
if b.thrower==g then b.thrower=nil end
end
end
return nil
end,
}
function mode.scenery()
local f=field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil
or not b0(0)or not OF.util.round_screen()then
av()
return
end
local t=OF.gamemodes.since_start()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then cT(f)end
c6()
dA(t,f)
bP(t)
bW(t,f)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local dL=gNetworkPlayers[0]
if dL==nil or OF.gamemodes.role(0)~=G then return end
local got=aV(dL.globalIndex)
local had=cA(0)
if got~=had then
if aZ>=0 then
if got>had then
OF.gamemodes.cue("good")
else
OF.gamemodes.cue("bad")
end
end
OF.util.publish_row(0,"ofScore",got)
end
aZ=got
local mine=bt()
if mine~=nil and bombs[mine]~=nil then
local left=bombs[mine].boom-OF.gamemodes.since_start()
if left<b5 then OF.gamemodes.cue("hazard",nil,"bshot")end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if am then
OF.gamemodes.abandon("Bomb Sort is played in The Tiles.")
return
end
cE(OF.gamemodes.since_start())
local target=aL()
for _,entry in ipairs(a0())do
local got=entry.np~=nil and aV(entry.np.globalIndex)or 0
if got>=target then
OF.gamemodes.finish("@ sorted @ and won.",entry.np.name,entry.np.name,tostring(got))
return
end
end
end
function mode.still_winnable()
return#a0()>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or most at the clock",tostring(aL()))
end
mode.boardTitle="Sorted"
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(a0(),
function(entry)return entry.np~=nil and aV(entry.np.globalIndex)or 0 end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody sorted a Bob-omb.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points.",names[1],names[1])
end
end
local a5={x=0,y=0,z=0}
local R={x=0,y=0,z=0}
local function bB(f,dd)
local p=aT(f,dd)
a5.x,a5.y,a5.z=p.x,p.y+380,p.z
if OF.util.world_screen(a5,R)then
if dd then
OF.util.world_label(R.x,R.y,OF.lang.t("PINK"),1.0,
255,150,210,255)
else
OF.util.world_label(R.x,R.y,OF.lang.t("BLACK"),1.0,
235,235,235,255)
end
end
end
function mode.hud()
local f=field()
if f==nil then return end
if not b0(0)then
OF.gamemodes.away_banner("The Bob-ombs are somewhere else")
return
end
local bu=OF.gamemodes.role(0)==G
local mine=bt()
if bu and mine~=nil and bombs[mine]~=nil and OF.util.asks(OF.hud,"state_line")then
local b=bombs[mine]
local left=math.max(0,math.ceil(b.boom-OF.gamemodes.since_start()))
OF.hud.state_line("carry",b.pink and OF.lang.t("Pink")or OF.lang.t("Black"),
{prio=70,tone=b.pink and"warn"or"ink",colour=b.pink,
figure=left,urgent=left<=b5})
elseif bu and mine==nil and OF.util.asks(OF.hud,"prompt")then
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and aM(m)~=nil then
OF.hud.prompt("attack",OF.lang.t("Pick up"),nil,{id="bspick"})
end
end
OF.util.zone_ring(aT(f,false),ak,40,4,235,235,235,230)
OF.util.zone_ring(aT(f,true),ak,40,4,255,150,210,230)
bB(f,false)
bB(f,true)
if bu then
OF.util.legend({OF.lang.t("B - pick up a Bob-omb"),OF.lang.t("B - throw it"),
OF.lang.t("Z - set it down"),OF.lang.t("Black to black, pink to pink")})
end
end
function mode.cleanup()
av()
if OF.util.is_host()then
for _,key in ipairs(cd)do OF.util.publish(key,nil)end
for _,key in ipairs(ce)do OF.util.publish(key,nil)end
end
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
holds()
if m~=nil and aa and a4[m.action]then
set_mario_action(m,(m.action&ACT_FLAG_AIR)~=0 and ACT_FREEFALL or ACT_IDLE,0)
end
J,T,al,am={},{},false,false
bombs,aG,aA,asked,ai={},nil,{},{},{}
aZ,P,aq,br,aa=-1,nil,0,false,false
aB=nil
return true
end
mode.on_tag=function(a,v)
return cj(gMarioStates[a],gMarioStates[v])
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Pick up a Bob-omb - again to throw it"),
crouch=OF.lang.t("Set the Bob-omb down")})
end
mode.contract={
syncKeys={"ofM_BsAt","ofM_BsBombs","ofM_BsBombs2","ofM_BsBombs3","ofM_BsBombs4",
"ofM_BsBombs5","ofM_BsBombs6","ofM_BsGot","ofM_BsTo"},
leaves=function(_,_)end,
death="none",
endStats={},
controls={
{button="Stick",text="run"},
{button="B",text="pick up a Bob-omb, again to throw it"},
{button="Z",text="set it down"},
},
rules="Carry each Bob-omb to the pen of its colour: right pen a point, wrong pen it blows up and "
.."costs one. First to the target wins, or the most points on the clock.",
}
function mode.glows(cp)
local dM=gNetworkPlayers[cp]
if dM==nil then return nil end
for _,b in pairs(bombs)do
if b.state==aE and b.holder==dM.globalIndex then return"warn"end
end
return nil
end
OF.gamemodes.register(mode)
