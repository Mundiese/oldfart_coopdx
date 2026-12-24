OF=OF or{}
local G="chasing"
local ag=10
local bU=2
local bO=3
local dr=15
local ck=6
local a9=3
local cl=900
local bq=1500
local cc=320
local ba=1.1
local bb=0.25
local c8={calm=22,quick=28,wild=32}
local aX="quick"
local cF=1.15
local dt=7
local dm=12
local bP=380
local ak,cm=1.0,2.6
local bI=24
local ad=320
local cY=400
local bQ=1.5
local cn=175
local d6=60
local co=110
local du=160
local dv=2800
local dS={0,25,-25,50,-50,80,-80,115,-115,150,-150,180}
local dw={1.0,0.6,0.35}
local d7={rabbit={50,75},penguin={40,40}}
local bV=37
local cp,cd=160,100
local aG=520
local aY="rcclaim"
local ce=0.6
local cq="mips_seg6_anims_06015634"
local aU="penguin_seg5_anims_05008B74"
local bW,cZ=0,1
local cG,aM=0,3
local aN="ofRcMobs"
local a5="ofM_RcPts"
local bX="ofM_RcAt"
local bF="ofM_RcGot"
local a6="ofM_RcPen"
local br="ofM_RcTo"
local cr={"ofM_RcPts","ofM_RcAt","ofM_RcGot","ofM_RcPen","ofM_RcTo"}
local cs=168
local bT=21
local aI=23000
local bR=3
local bG=30
local bd,bs,bH,bY=0,1,2,3
local P={}
local aZ=0
local al=false
local aO=0
local aJ=nil
local O=false
local T={}
local ap={}
local aP=nil
local drawn={}
local asked={}
local av={}
local aD=0
local a7=-1
local aQ=false
local J=nil
OF.gamemodes.hook("rabbitchase",HOOK_ON_LEVEL_INIT,function()
drawn={}
J=nil
end)
local a_="0123456789abcdefghijklmnopqrstuvwxyz"
local function aw(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(a_,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function X(text)
return tonumber(text,36)or 0
end
local bZ={}
for i=1,#a_ do bZ[string.byte(a_,i)]=i-1 end
local function bJ(text)
local pad=(4-#text%4)%4
local cH=text..string.rep("0",pad)
local out={string.char(pad)}
for i=1,#cH,4 do
local n=0
for j=i,i+3 do
local d=bZ[string.byte(cH,j)]
if d==nil then error("not a base-36 digit")end
n=(n<<6)|d
end
out[#out+1]=string.char((n>>16)&255,(n>>8)&255,n&255)
end
return table.concat(out)
end
local function bf(bytes,at,ct)
ct=ct or#bytes
local pad=string.byte(bytes,at)
if pad==nil or pad>3 or(ct-at)%3~=0 then error("herd body")end
local out={}
for i=at+1,ct,3 do
local ev,ew,ex=string.byte(bytes,i,i+2)
local n=(ev<<16)|(ew<<8)|ex
for dT=18,0,-6 do
local d=(n>>dT)&63
if d>=#a_ then error("herd digit")end
out[#out+1]=string.sub(a_,d+1,d+1)
end
end
local text=table.concat(out)
return string.sub(text,1,#text-pad)
end
OF.gamemodes.stream_codec("ofRcMobs",8,{pack=bJ,unpack=bf})
local a0=1000003.0
local function ah(a,b,d8)
local n=(a*7919.0+b*104729.0+(d8 or 0)*15485863.0)%a0
if n<0 then n=n+a0 end
n=(n*n+7777.0)%a0
n=(n*1103.0+b*31.0+a)%a0
return n/a0
end
local function N()
return OF.gamemodes.option_now("what")=="penguins"
end
local function kind()
return N()and"penguin"or"rabbit"
end
local function pace()
return c8[OF.gamemodes.option_now("pace")or aX]or c8[aX]
end
local function b_(d9)
local ek=pace()*(d9 and cF or 1)
return math.floor(ek/2+0.5)*2
end
local function bK(players,c_)
local n=math.max(players or 0,1)
if c_ then
return math.min(bO+math.ceil(n*3/4),dr)
end
return math.min(bU+math.ceil(n/2),dr)
end
local function aV()
local value=gGlobalSyncTable[br]
if type(value)~="number"or value<=0 then return ag end
return value
end
local function bL(cu)
local row=gPlayerSyncTable[cu]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function ai()
return OF.gamemodes.with_role(G)
end
local bl,ax=nil,nil
local function c0()
local text=gGlobalSyncTable[a5]
if type(text)~="string"or text==""then return nil end
if text~=bl then
bl=text
ax=OF.gamemodes.unpack_points(text)
end
if ax==nil or ax[1]==nil then return nil end
return ax
end
local function b0()
local list=c0()
return list~=nil and list[1]or nil
end
local function ch()
local text=gGlobalSyncTable[a6]
if type(text)~="string"or text==""then return nil end
return OF.gamemodes.unpack_points(text)[1]
end
local function a8(cv)
local at=gGlobalSyncTable[bX]
local ea=gNetworkPlayers[cv or 0]
if type(at)~="string"or ea==nil then return false end
return at==tostring(ea.currLevelNum).."."..tostring(ea.currAreaIndex)
end
local function cw(x,z,c9)
local y=OF.util.optional("find_floor_height",nil,x,c9+co+10,z)
if type(y)~="number"or y<c9-du-40 then return nil end
return y
end
local function ao(ay,t)
if ay.state~=bs then return ay.x,ay.y,ay.z,false end
local dU=math.max(math.min(t-ay.t0,ay.dur),0)
local cI=dU*30*ay.spd
local x=ay.x+math.sin(ay.yaw)*cI
local z=ay.z+math.cos(ay.yaw)*cI
local y=cw(x,z,ay.y)or ay.y
return x,y,z,t<ay.t0+ay.dur
end
local function b1(aW,at)
local who=aW.holder~=nil and(aW.holder+1)or 0
return aw(aW.id%1296,2)
..aw(aW.state*2+(aW.gold and 1 or 0),1)
..aw(aW.x-at.x+aI,3)..aw(aW.z-at.z+aI,3)
..aw(aW.y-at.y+aI,3)
..aw(math.floor((aW.yaw%(2*math.pi))/(2*math.pi)*1296+0.5)%1296,2)
..aw(aW.t0*10+0.5,3)..aw(aW.dur*10+0.5,2)
..aw(aW.spd/2+0.5,1)..aw(who,1)
end
local function bt(e,at)
if#e~=bT then return nil end
local sg=X(string.sub(e,3,3))
local who=X(string.sub(e,21,21))
return{id=X(string.sub(e,1,2)),
state=math.floor(sg/2),gold=sg%2==1,
x=X(string.sub(e,4,6))-aI+at.x,
z=X(string.sub(e,7,9))-aI+at.z,
y=X(string.sub(e,10,12))-aI+at.y,
yaw=X(string.sub(e,13,14))/1296*2*math.pi,
t0=X(string.sub(e,15,17))/10,
dur=X(string.sub(e,18,19))/10,
spd=X(string.sub(e,20,20))*2,
holder=who>0 and(who-1)or nil}
end
local function bu(el)
local da={}
for id in pairs(el)do da[#da+1]=id end
table.sort(da)
return da
end
local function am(b2)
if not OF.util.is_host()then return false end
aO=OF.util.optional("get_global_timer",0)
return OF.gamemodes.stream_send(aN,(b2~=nil and#b2>0)and b2 or"")==true
end
local function bw(cJ)
local db={mn=#cJ}
for index,dV in ipairs(cJ)do db["m"..index]=dV end
return db
end
local function bx(f)
local n=tonumber(f~=nil and f.mn or nil)
if n==nil or n<0 or n>8 then return nil end
local cK={}
for index=1,n do
local dc=f["m"..index]
if type(dc)~="string"then return nil end
cK[index]=dc
end
return cK
end
local function bg()
local at=b0()
if at==nil then return end
local parts={}
for _,id in ipairs(bu(P))do
parts[#parts+1]=b1(P[id],at)
end
local b3=OF.util.chunk_parts(parts,cs)or{}
if OF.util.is_host()then
am(b3)
return
end
if not OF.gamemodes.lead_tell("mobs",bw(b3))then
aJ=b3
end
end
local function b4()
if not OF.util.is_host()or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local text=OF.gamemodes.stream_read(aN)
if text==nil then return false end
if OF.util.optional("get_global_timer",0)-aO<bG then return false end
local b5={}
for i=1,#text,cs do b5[#b5+1]=string.sub(text,i,i+cs-1)end
return am(b5)
end
local function U()
local out={}
for g=0,15 do out[#out+1]=aw(math.min(T[g]or 0,1295),2)end
OF.util.publish(bF,table.concat(out))
end
local function az(bh)
local text=gGlobalSyncTable[bF]
if type(text)~="string"or bh==nil then return 0 end
local at=bh*2+1
if#text<at+1 then return 0 end
return X(string.sub(text,at,at+1))
end
local function dA()
local at=b0()
if at==nil then return end
local text=OF.gamemodes.stream_read(aN)or""
if text==aP then return end
aP=text
local dB={}
for i=1,#text-bT+1,bT do
local dd=bt(string.sub(text,i,i+bT-1),at)
if dd~=nil then
ap[dd.id]=dd
dB[dd.id]=true
end
end
for id in pairs(ap)do
if not dB[id]then ap[id]=nil end
end
end
local function ab(x,z)
local best,bz=nil,nil
for _,entry in ipairs(ai())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and OF.util.can_play(entry.localIndex)then
local dx,dz=m.pos.x-x,m.pos.z-z
local d=dx*dx+dz*dz
if bz==nil or d<bz then best,bz=m,d end
end
end
return best,bz~=nil and math.sqrt(bz)or nil
end
local function bn(x,z)
local px,pz,any=0,0,false
for _,entry in ipairs(ai())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and OF.util.can_play(entry.localIndex)then
local dx,dz=x-m.pos.x,z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<bq and d>1 then
local w=1/d
px,pz,any=px+dx/d*w,pz+dz/d*w,true
end
end
end
if not any then return nil end
return math.atan(px,pz)
end
local aq={}
local function cL(cM)
if next(aq)==nil then
for _,name in ipairs({"SURFACE_BURNING","SURFACE_DEATH_PLANE",
"SURFACE_INSTANT_QUICKSAND","SURFACE_DEEP_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_MOVING_QUICKSAND",
"SURFACE_QUICKSAND","SURFACE_MOVING_QUICKSAND"})do
local value=_G[name]
if type(value)=="number"then aq[value]=true end
end
aq.filled=true
end
return cM~=nil and aq[cM]==true
end
local function cN(x,z)
local list=c0()
if list==nil then return false end
for _,p in ipairs(list)do
local dx,dz=x-p.x,z-p.z
if dx*dx+dz*dz<=dv*dv then return true end
end
return false
end
local function cO(x0,y0,z0,yaw,ci)
local sx,sz=math.sin(yaw),math.cos(yaw)
local wall=OF.util.optional("collision_find_surface_on_ray",nil,
x0,y0+40,z0,sx*(ci+60),0,sz*(ci+60))
if wall~=nil and wall.surface~=nil then return nil end
local dC=y0
local steps=math.max(1,math.ceil(ci/d6))
for s=1,steps do
local d=ci*s/steps
local x,z=x0+sx*d,z0+sz*d
local y=OF.util.optional("find_floor_height",nil,x,y0+co+10,z)
if type(y)~="number"or y<y0-du or y>y0+co then return nil end
local floor=OF.util.optional("collision_find_floor",nil,x,y0+co+10,z)
if floor~=nil and cL(floor.type)then return nil end
local de=OF.util.optional("find_water_level",nil,x,z)
if type(de)=="number"and de>y+30 then return nil end
dC=y
end
if not cN(x0+sx*ci,z0+sz*ci)then return nil end
return dC
end
local function aR(bi,t,want,dZ,seconds)
local x,y,z=ao(bi,t)
local dD=(ah(bi.id,math.floor(t*10),3)-0.5)*0.5
for _,share in ipairs(dw)do
local eo=dZ*30*seconds*share
for _,turn in ipairs(dS)do
local yaw=want+dD+math.rad(turn)
if cO(x,y,z,yaw,eo)~=nil then
bi.x,bi.y,bi.z=x,y,z
local q=math.floor((yaw%(2*math.pi))/(2*math.pi)*1296+0.5)%1296
bi.yaw=q/1296*2*math.pi
bi.t0=math.ceil(t*10-1e-6)/10
bi.spd=math.floor(dZ/2+0.5)*2
bi.dur=math.floor(seconds*share*10+0.5)/10
bi.state=bs
al=true
return true
end
end
end
return false
end
local function df(b6,t)
local x,y,z=ao(b6,t)
b6.x,b6.y,b6.z,b6.state=x,y,z,bd
b6.t0,b6.dur=t,0
al=true
end
local function b7(a1,t)
local x,_,z,moving=ao(a1,t)
local _,near=ab(x,z)
local d_=b_(a1.gold)
if a1.state==bd then
if near~=nil and near<cl then
local want=bn(x,z)
if want~=nil and not aR(a1,t,want,d_,ba)then df(a1,t)end
end
return
end
local cP=false
if moving and near~=nil and near<cc then
local m=ab(x,z)
if m~=nil then
local dx,dz=m.pos.x-x,m.pos.z-z
local d=math.max(math.sqrt(dx*dx+dz*dz),1)
cP=(math.sin(a1.yaw)*dx+math.cos(a1.yaw)*dz)/d>0.3
end
end
if moving and not cP then return end
if near==nil or near>bq then
df(a1,t)
return
end
local want=bn(x,z)or a1.yaw
if not aR(a1,t,want,d_,ba)then df(a1,t)end
end
local function bS(bj,t)
local x,_,z,moving=ao(bj,t)
if moving then return end
local _,near=ab(x,z)
if near~=nil and near<bP then
local want=bn(x,z)
if want~=nil and aR(bj,t,want,dm,0.8)then return end
end
if bj.state==bs then
df(bj,t)
bj.wake=t+ak+(cm-ak)*ah(bj.id,math.floor(t),5)
return
end
if t>=(bj.wake or 0)then
local want=ah(bj.id,math.floor(t*10),6)*2*math.pi
if not aR(bj,t,want,dt,2.0)then
bj.wake=t+ak
end
end
end
local function aA(id,t)
local list=c0()
if list==nil then return nil end
local best,a2=nil,nil
local c1=N()and ch()or nil
for k=1,6 do
local p=list[math.floor(ah(id,math.floor(t*10)+k,7)*#list)+1]
if p~=nil then
local _,near=ab(p.x,p.z)
local score=(near or 9999)+ah(id,k,8)*400
if c1~=nil then
local dx,dz=p.x-c1.x,p.z-c1.z
if dx*dx+dz*dz<1200*1200 then score=score-3000 end
end
if a2==nil or score>a2 then best,a2=p,score end
end
end
return best
end
local function c2()
for _,d0 in pairs(P)do
if d0.gold and d0.state~=bY then return true end
end
return false
end
local function place(aK,p,t)
local a=ah(aK.id,math.floor(t*10),9)*2*math.pi
local x,z=p.x+math.sin(a)*120,p.z+math.cos(a)*120
local y=OF.util.optional("find_floor_height",nil,x,p.y+300,z)
if type(y)~="number"or y<p.y-600 then x,z,y=p.x,p.z,p.y end
aK.x,aK.y,aK.z=x,y,z
aK.yaw=a
aK.state,aK.t0,aK.dur,aK.spd=bd,t,0,0
aK.holder=nil
aK.gold=not c2()
aK.wake=t+1
aK.thinkAt=t+bb
al=true
end
local function dg(aH,points)
if aH==nil then return end
T[aH]=(T[aH]or 0)+points
U()
end
local function dE(dF,t)
dF.state,dF.holder=bY,nil
dF.back=t+ck
al=true
end
local function bo(bk)
local eb=bk~=nil and OF.util.local_from_global(bk)or nil
if eb==nil then return nil,nil end
return gMarioStates[eb],eb
end
local function holding(cf)
for _,dG in pairs(P)do
if dG.state==bH and dG.holder==cf then return dG end
end
return nil
end
local function b8(aB,t)
local m=bo(aB.holder)
local x,y,z=aB.x,aB.y,aB.z
if m~=nil and m.pos~=nil then
x,z=m.pos.x,m.pos.z
y=OF.util.optional("find_floor_height",nil,x,m.pos.y+100,z)
if type(y)~="number"or y<m.pos.y-2000 then y=m.pos.y end
end
aB.dropBy,aB.dropAt=aB.holder,t
aB.holder=nil
aB.x,aB.y,aB.z=x,y,z
aB.state,aB.t0,aB.dur=bd,t,0
aB.wake=t+ak
al=true
end
local cQ=b8
local function bM(t)
if not OF.gamemodes.asks_the_room()then return end
aZ=aZ+1
for _,ae in pairs(P)do
if ae.state==bY then
if t>=(ae.back or 0)then
local p=aA(ae.id,t)
if p~=nil then place(ae,p,t)end
end
elseif ae.state==bH then
local m,li=bo(ae.holder)
if m==nil or li==nil or not gNetworkPlayers[li].connected
or OF.gamemodes.role(li)~=G or not OF.util.can_play(li)then
b8(ae,t)
elseif not a8(li)then
local p,ec=aA(ae.id,t),ae.gold
if p~=nil then
ae.dropBy,ae.dropAt=ae.holder,t
place(ae,p,t)
ae.gold=ec
else
b8(ae,t)
end
end
elseif t>=(ae.thinkAt or 0)then
ae.thinkAt=t+bb
if N()then bS(ae,t)else b7(ae,t)end
end
end
if al and aZ%bR==0 then
al=false
bg()
end
end
local function aS(bN,cR,what)
if OF.util.is_host()and OF.gamemodes.room_by_lead()then
local ep=gNetworkPlayers[tonumber(bN)or-1]
if ep==nil then return false,"Not chasing."end
OF.gamemodes.hand_to_room("claim",{g=ep.globalIndex,
id=tostring(cR),w=tostring(what)})
return true
end
if not OF.gamemodes.asks_the_room()then return false,"Only the host."end
local current=OF.gamemodes.current()
if current==nil or current.key~="rabbitchase"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local ed=tonumber(bN)or-1
local np=gNetworkPlayers[ed]
local m=gMarioStates[ed]
if np==nil or m==nil or m.pos==nil or OF.gamemodes.role(ed)~=G then
return false,"Not chasing."
end
local t=OF.gamemodes.since_start()
local aa=P[tonumber(cR)or-1]
if aa==nil then return false,"No such animal."end
what=tostring(what)
if what=="d"then
local c3=ch()
if c3==nil or aa.state~=bH or aa.holder~=np.globalIndex then
return false,"Not carrying it."
end
local dx,dz=m.pos.x-c3.x,m.pos.z-c3.z
if dx*dx+dz*dz>(ad+aG)^2 then return false,"Not home."end
dg(np.globalIndex,aa.gold and a9 or 1)
dE(aa,t)
return true
end
if aa.state~=bd and aa.state~=bs then return false,"Already taken."end
local x,_,z=ao(aa,t)
if(m.pos.x-x)^2+(m.pos.z-z)^2>aG*aG then
return false,"Not near it."
end
local gi=np.globalIndex
if what=="p"then
if not N()or holding(gi)~=nil then return false,"Hands full."end
if aa.dropBy==gi and t-(aa.dropAt or-99)<bQ then
return false,"Just dropped it."
end
return OF.gamemodes.contest("rc"..tostring(aa.id),gi,OF.net.claim_stamp(),function(cS)
if aa.state~=bd and aa.state~=bs then return end
if holding(cS)~=nil then return end
local wx,_,wz=ao(aa,OF.gamemodes.since_start())
aa.state,aa.holder=bH,cS
aa.x,aa.z=wx,wz
al=true
end)
end
if N()then return false,"Carry it home."end
return OF.gamemodes.contest("rc"..tostring(aa.id),gi,OF.net.claim_stamp(),function(dH)
if aa.state~=bd and aa.state~=bs then return end
dg(dH,aa.gold and a9 or 1)
dE(aa,OF.gamemodes.since_start())
end)
end
local bA=false
local function aL()
if bA then return end
if not OF.util.asks(OF.net,"register_action")then return end
bA=true
OF.net.register_action(aY,"round_move",aS)
end
local function cx(c4,cT)
if c4==nil or cT==nil then return end
local current=OF.gamemodes.current()
if current==nil or current.key~="rabbitchase"then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.is_host()then return end
local ee=gNetworkPlayers[cT.playerIndex]
if ee==nil then return end
if OF.gamemodes.room_by_lead()then
OF.gamemodes.hand_to_room("tag",{v=ee.globalIndex})
return
end
local d1=holding(ee.globalIndex)
if d1~=nil then b8(d1,OF.gamemodes.since_start())end
end
local function aj(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function a3(o)
if not aj(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function a4()
for id,o in pairs(drawn)do a3(o)drawn[id]=nil end
if J~=nil then a3(J)J=nil end
end
local function dh(o,dW,index)
local cU=gObjectAnimations~=nil and gObjectAnimations[dW]or nil
if cU==nil then return end
o.oAnimations=cU
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,index,1.0)
end
local function ef(x,y,z,dI)
OF.util.optional("spawn_non_sync_object",nil,id_bhvStarKeyCollectionPuffSpawner,
E_MODEL_NONE,x,y+30,z,nil)
OF.gamemodes.round_sound_throttled("rcpoof",4,
dI and SOUND_OBJ_MIPS_RABBIT or SOUND_OBJ2_BABY_PENGUIN_YELL,nil)
end
local function dn(x,y,z)
local bhv=id_bhvSparkleSpawn or id_bhvSparkle
if type(bhv)~="number"or type(E_MODEL_SPARKLES)~="number"then return end
OF.slots.spawn_non_sync(bhv,E_MODEL_SPARKLES,x,y,z,nil)
end
local function dp(eq)
local m=bo(eq.holder)
if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y+cn,m.pos.z,(m.faceAngle~=nil and m.faceAngle.y or 0)
end
local function eg(t)
local aC=not N()
local model=aC and E_MODEL_MIPS or E_MODEL_PENGUIN
local dX=aC and cq or aU
local bB=t-aD>0.25
if bB then aD=t end
for id,bC in pairs(ap)do
local was=av[id]
av[id]=bC.state
if bC.state==bY then
local o=drawn[id]
if not aj(o)and was~=nil and was~=bY then
ef(o.oPosX,o.oPosY,o.oPosZ,aC)
end
a3(o)
drawn[id]=nil
else
local x,y,z,c5
local moving=false
if bC.state==bH then
local hx,hy,hz,eh=dp(bC)
if hx~=nil then x,y,z,c5=hx,hy,hz,eh end
end
if x==nil then
x,y,z,moving=ao(bC,t)
c5=math.floor(bC.yaw*32768/math.pi)%65536
end
local o=drawn[id]
if aj(o)then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
drawn[id]=o
if o~=nil then dh(o,dX,aC and bW or aM)end
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw=c5
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
if o.oAnimations~=nil then
local index=aC and(moving and cZ or bW)
or(moving and cG or aM)
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,
o,index,moving and 1.0+bC.spd/40 or 1.0)
end
OF.util.optional("obj_scale",nil,o,bC.gold and 1.3 or 1.0)
if bC.gold and bB then dn(x,y+60,z)end
if moving and aC then
OF.gamemodes.round_sound_throttled("rchop"..id,24,SOUND_OBJ_MIPS_RABBIT,o)
end
end
end
end
for id,o in pairs(drawn)do
if ap[id]==nil then a3(o)drawn[id]=nil av[id]=nil end
end
local bp=(not aC)and ch()or nil
if bp~=nil then
if aj(J)then
J=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_PENGUIN,
bp.x,bp.y,bp.z,nil)
if J~=nil then dh(J,aU,aM)end
end
if J~=nil then
J.oPosX,J.oPosY,J.oPosZ=bp.x,bp.y,bp.z
J.oFaceAnglePitch,J.oFaceAngleRoll=0,0
OF.util.optional("obj_scale",nil,J,4.0)
end
elseif J~=nil then
a3(J)
J=nil
end
end
local function cV(m)
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then return cd end
return cp
end
local function c6(m)
if m==nil or m.pos==nil then return nil end
local ei=cV(m)
local dJ=d7[kind()]
for _,id in ipairs(bu(ap))do
local dK=ap[id]
local o=drawn[id]
if(dK.state==bd or dK.state==bs)and not aj(o)then
local scale=dK.gold and 1.3 or 1.0
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local di=dJ[1]*scale+bV
if dx*dx+dz*dz<di*di
and m.pos.y<o.oPosY+dJ[2]*scale and m.pos.y+ei>o.oPosY then
return id
end
end
end
return nil
end
local function aT()
local er=gNetworkPlayers[0]
if er==nil then return nil end
for id,d2 in pairs(ap)do
if d2.state==bH and d2.holder==er.globalIndex then return id end
end
return nil
end
local function d3(id,what,t)
if asked[id]~=nil and t-asked[id]<ce then return false end
asked[id]=t
aL()
if OF.util.asks(OF.net,"host_claims")then
OF.net.host_claims(aY,id,what)
return true
end
return false
end
local function cg(t)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local b9=aT()
if b9~=nil then
local cy=ch()
if cy~=nil then
local dx,dz=m.pos.x-cy.x,m.pos.z-cy.z
if dx*dx+dz*dz<ad*ad
and math.abs(m.pos.y-cy.y)<cY then
d3(b9,"d",t)
end
end
return
end
local id=c6(m)
if id~=nil then d3(id,N()and"p"or"c",t)end
end
local mode={
key="rabbitchase",
contract={
syncKeys={"ofM_RcAt","ofM_RcGot","ofM_RcPen","ofM_RcPts","ofM_RcTo"},
late="play",
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Catch the rabbits that hop about the course - the golden one is worth three. First to the target, or the most at the clock, wins.",
},
spreadOpening=true,
name="Rabbit Chase",
blurb="rabbits hop away from you - touch one to catch it",
how="Rabbits sit about the course and hop off when you near.\n"
.."Touch one and it is caught - a point to you.\n"
.."A caught rabbit comes back somewhere else soon after.\n"
.."The golden one is worth three, and it is quicker.\n"
.."With penguins: pick one up and carry it into the ring.\n"
.."A punch on a carrier makes them drop it.\n"
.."First to the target wins, or the most at the clock.",
aims={[G]="Catch the rabbits - corner them, cut them off."},
minPlayers=2,
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
openCourses=true,
roomsOut={
{level=LEVEL_RR,area=1},{level=LEVEL_BITDW,area=1},
{level=LEVEL_BITFS,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_COTMC,area=1},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},
},
room={rules={interactions=PLAYER_INTERACTIONS_PVP}},
target={name="points to win",
asks="Points to win",
default=ag,min=5,max=30,step=5},
options={
{key="what",name="What you chase",
help="rabbits caught on touch, or baby penguins carried home",
choices={
{key="rabbits",name="rabbits",
help="they sit until you come near, then hop away"},
{key="penguins",name="baby penguins",
help="pick one up, carry it into the big penguin's ring"},
}},
{key="pace",name="Rabbit speed",
help="how fast a rabbit hops away from you",
shownIf={what="rabbits"},
choices={
{key="quick",name="quick",
help="a run catches one that is cut off"},
{key="calm",name="calm",
help="easy to run down - for a small lobby"},
{key="wild",name="wild",
help="nearly as fast as you - cornering is the only way"},
}},
},
defaultLimit=180,
music=SEQ_LEVEL_GRASS,
teams=false,
boardTitle="Points",
}
mode.count_for=bK
mode.herd_pack,mode.herd_unpack=bJ,bf
mode.hop_pace=b_
mode.mob_at=ao
function mode.host_mob(id)return P[id]end
mode.pack_mob=b1
mode.unpack_mob=bt
mode.hop_ok=cO
mode.got_of=az
mode.host_claim=aS
mode.drop=cQ
function mode.setup(players,dq)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(br,dq.target or ag)
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
O=false
P,T,al={},{},false
for g=0,15 do
local n=az(g)
if n>0 then T[g]=n end
end
local here=OF.gamemodes.here_place(0)
local points=here~=nil and OF.gamemodes.surveyed_list(here,"points",16)or nil
if points==nil or points[1]==nil then
O=true
OF.util.publish(a5,nil)
return
end
OF.util.publish(a5,OF.gamemodes.pack_points(points))
OF.util.publish(bX,tostring(here.level).."."..tostring(here.area))
U()
local cz=N()
if cz then
local dL,dM=0,0
for _,p in ipairs(points)do dL,dM=dL+p.x,dM+p.z end
dL,dM=dL/#points,dM/#points
local best,cA=points[1],nil
for _,p in ipairs(points)do
local d=(p.x-dL)^2+(p.z-dM)^2
if cA==nil or d<cA then best,cA=p,d end
end
OF.util.publish(a6,OF.gamemodes.pack_points({best}))
else
OF.util.publish(a6,nil)
end
local n=bK(#ai(),cz)
for id=1,n do
local d4={id=id}
P[id]=d4
local p=points[((id-1)%#points)+1]
if cz then p=aA(id,id)or p end
place(d4,p,0)
end
bg()
end
function mode.on_start()
ap,aP,asked,av={},nil,{},{}
aD,a7=0,-1
a4()
aL()
aQ=false
end
function mode.late_join(bD)
OF.gamemodes.set_role(bD,G)
local dY=gNetworkPlayers[bD]
if OF.util.is_host()and dY~=nil and OF.gamemodes.room_by_lead()then
OF.gamemodes.hand_to_room("late",{g=dY.globalIndex})
elseif OF.util.is_host()and dY~=nil then
T[dY.globalIndex]=0
U()
end
return G
end
function mode.bank(cB)
local es=gNetworkPlayers[cB]
if es==nil then return nil end
return az(es.globalIndex)
end
function mode.rejoin(cC,kept)
if not OF.util.is_host()then return false end
local ej=gNetworkPlayers[cC]
if ej==nil then return false end
local n=math.max(0,math.floor(tonumber(kept)or 0))
if OF.gamemodes.room_by_lead()then
OF.gamemodes.hand_to_room("late",{g=ej.globalIndex,n=n})
else
T[ej.globalIndex]=n
U()
end
return true
end
mode.seat={
score="none",
take=function(cD)
local g=OF.gamemodes.global_of(cD)
if g~=nil then T[g]=nil end
if g~=nil and OF.util.is_host()and not OF.gamemodes.room_by_lead()then U()end
return nil
end,
}
function mode.scenery()
b4()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and not OF.util.is_host()
and OF.gamemodes.room_by_global()~=nil and OF.gamemodes.asks_the_room()then
OF.gamemodes.room_publish(bM,OF.gamemodes.since_start())
end
if OF.gamemodes.state()==OF.gamemodes.OFF or b0()==nil
or not a8(0)or not OF.util.round_screen()then
a4()
return
end
local t=OF.gamemodes.since_start()
dA()
eg(t)
cg(t)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local et=gNetworkPlayers[0]
local m=gMarioStates[0]
if et==nil or m==nil then return end
if OF.gamemodes.role(0)~=G then return end
local got=az(et.globalIndex)
if got~=bL(0)then
if got>bL(0)and a7>=0 then
OF.gamemodes.cue("good")
end
OF.util.publish_row(0,"ofScore",got)
end
a7=got
local ca=aT()
if ca~=nil and m.forwardVel~=nil and m.forwardVel>bI
and m.action~=nil and(m.action&ACT_FLAG_AIR)==0 then
m.forwardVel=bI
end
if ca~=nil and m.pos~=nil then
for _,entry in ipairs(ai())do
local other=gMarioStates[entry.localIndex]
if entry.localIndex~=0 and other~=nil and other.pos~=nil then
local dx,dz=other.pos.x-m.pos.x,other.pos.z-m.pos.z
if dx*dx+dz*dz<300*300 then
OF.gamemodes.cue("hazard",nil,"rcnear")
break
end
end
end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if O then
OF.gamemodes.abandon("No spread of points was found on this course.")
return
end
bM(OF.gamemodes.since_start())
local target=aV()
local c7=OF.gamemodes.first_home(ai(),function(entry)
return entry.np~=nil and az(entry.np.globalIndex)>=target
end,false)
if c7~=nil then
OF.gamemodes.finish_home(c7,"@ reached @ points and won.",
"@ players reached @ points at once and share the win.",
tostring(az(c7[1].np.globalIndex)))
end
end
function mode.still_winnable()
return#ai()>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or most at the clock",tostring(aV()))
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(ai(),
function(entry)return entry.np~=nil and az(entry.np.globalIndex)or 0 end)
if best==nil or best<=0 then
OF.gamemodes.finish(N()and"Nobody brought a penguin home."or"Nobody caught a rabbit.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points.",names[1],names[1])
end
end
function mode.hud()
if not a8(0)then
OF.gamemodes.away_banner(N()and"The penguins are somewhere else"
or"The rabbits are somewhere else")
return
end
local cE=N()
local dN=cE and ch()or nil
local cj=OF.gamemodes.role(0)==G
local aE=false
for _,dO in pairs(ap)do
if dO.gold and(dO.state==bd or dO.state==bs)then aE=true end
end
if aE and not aQ then
aQ=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("GOLDEN"),
OF.lang.t(cE and"A golden penguin - worth three"or"A golden rabbit - worth three"))
end
elseif not aE then
aQ=false
end
if cj and OF.util.asks(OF.hud,"state_line")then
if aT()~=nil then
OF.hud.state_line("carry",OF.lang.t("Carrying"),{prio=70,tone="target"})
elseif aE then
OF.hud.state_line("golden",OF.lang.t("Golden"),{prio=50,tone="target"})
end
end
if dN~=nil and not OF.util.asks(OF.markers,"ring")then
local r,g,b=OF.util.round_tone("good")
OF.util.zone_ring(dN,ad,40,4,r,g,b,230)
end
if cE and cj then
OF.util.legend({OF.lang.t("Touch a penguin - pick it up"),
OF.lang.t("B - punch a carrier: they drop it"),
OF.lang.t("Into the ring - it counts")})
end
end
function mode.cleanup()
a4()
if OF.util.is_host()then
OF.gamemodes.stream_send(aN,nil)
for _,key in ipairs(cr)do OF.util.publish(key,nil)end
OF.util.publish("ofM_ShootAt",nil)
end
P,T,al,O={},{},false,false
aO,aJ=0,nil
ap,aP,asked,av={},nil,{},{}
bl,ax=nil,nil
aD,a7=0,-1
return true
end
mode.leadPin={
keys={a5,bX,bF,a6},
handover="repin",
facts=function()
local dP={nopoints=O and 1 or nil}
O=false
if aJ~=nil then
for k,v in pairs(bw(aJ))do dP[k]=v end
aJ=nil
end
return dP
end,
take=function(dj)
O=dj.nopoints~=nil
local cW=bx(dj)
if cW~=nil then am(cW)end
end,
heard=function(tag,f)
if tag~="mobs"then return end
local cX=bx(f)
if cX~=nil then am(cX)end
end,
handed=function(tag,f)
local t=OF.gamemodes.since_start()
if tag=="claim"then
local eu=OF.util.local_from_global(tonumber(f.g)or-1)
if eu~=nil then OF.gamemodes.room_publish(aS,eu,f.id,f.w)end
elseif tag=="tag"then
local d5=holding(tonumber(f.v))
if d5~=nil then b8(d5,t)end
elseif tag=="late"and tonumber(f.g)~=nil then
T[tonumber(f.g)]=math.max(0,math.floor(tonumber(f.n)or 0))
OF.gamemodes.room_publish(U)
end
end,
}
mode.on_tag=function(a,v)
return cx(gMarioStates[a],gMarioStates[v])
end
local bE={id="golden",label="golden one",tone="target",
priority=80,compass="offscreen"}
local aF={id="pen",label="the pen",tone="good",
ring={radius=ad}}
local R={}
function mode.targets(dQ)
local _=dQ
for i=#R,1,-1 do R[i]=nil end
if not a8(0)then return nil end
for _,dl in pairs(ap)do
if dl.gold and(dl.state==bd or dl.state==bs)then
local o=drawn[dl.id]
if not aj(o)then
bE.pos={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
R[#R+1]=bE
break
end
end
end
local dR=N()and ch()or nil
if dR~=nil then
local cb=OF.gamemodes.role(0)==G and aT()~=nil
aF.pos=dR
aF.priority=cb and 95 or 40
aF.compass=cb and"offscreen"or"never"
R[#R+1]=aF
end
return R
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
