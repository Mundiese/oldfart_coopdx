OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local ch=400
local ao=1300
local aO=2000
local cp=3.0
local cF=1300
local az={
{3,45,1.0,2.4},
{45,60,2.4,3.0},
{60,1e6,3.0,3.0},
}
local bO=0.6
local b3=2.4
local aJ=1.6
local b4=1.15
local bq=60
local bP=0.35
local J=0.3
local aP=aJ+bP+J+0.05
local b5=1500
local bj=300
local bQ=400
local aK=0.40
local ae=64
local aE=260
local ap=0.4
local cM=4
local aQ=12
local N=10
local ag=3.0
local aB=300
local br=420
local bb=15
local a3=0.96
local a0=1.0
local G=230
local O=340
local aR=0.12
local aF=22
local bd=48
local aS=26
local bs=44
local bR=0.6
local bt=1.0
local bS=3.0
local bk=4
local a4=1.6
local bu=0.45
local bT=400
local b6=1.5
local b7=1.5
local a5=55
local bw=1.0
local bF=1.3
local bx="bobomb_seg8_anims_0802396C"
local bl=0
local b8=1.6
local bU=3.0
local bV=0.85
local bn=1500
local bG=3
local bo=0.4
local aq=1000003.0
local function ai(a,b,c,cQ)
local n=(a*7919.0+b*104729.0+c*1299709.0+(cQ or 0)*15485863.0)%aq
if n<0 then n=n+aq end
n=(n*n+7777.0)%aq
n=(n*1103.0+b*31.0+a)%aq
n=(n*n+12345.0)%aq
return n/aq
end
local function cA(t)
if t<cp then return 0 end
for _,s in ipairs(az)do
if t<s[2]then return s[3]+(s[4]-s[3])*(t-s[1])/(s[2]-s[1])end
end
return az[#az][4]
end
local function b9(count,area)
local need=count/area
local cq=0
for _,s in ipairs(az)do
local bW=s[2]-s[1]
local a,b=s[3],(s[4]-s[3])/bW
local whole=a*bW+b*bW*bW/2
if need<=cq+whole then
local left=need-cq
if b==0 then return s[1]+left/a end
return s[1]+(-a+math.sqrt(a*a+2*b*left))/b
end
cq=cq+whole
end
return 1e6
end
local function bz(t)
local u=math.max(0,math.min(1,t/bq))
return aJ+(b4-aJ)*u*u*(3-2*u)
end
local ca,cb={},{}
for j=1,ae do
local d=math.sqrt((j-0.5)/ae)
ca[j]=math.sin(j*2.39996323)*d
cb[j]=math.cos(j*2.39996323)*d
end
local PATTERNS={"line","ring","cross","edge","spokes","star","sweep","rows"}
local S=nil
local a2=0
local function aZ()
local seed=0
if OF.util.asks(OF.gamemodes,"round_seed")then seed=OF.gamemodes.round_seed()end
local r0=OF.util.asks(OF.ring,"opening")and OF.ring.opening()or nil
if type(r0)~="number"or r0<=0 then r0=OF.ring.radius and OF.ring.radius()or ao end
local cr=tonumber(gGlobalSyncTable.ofGmLimit)or 0
local bA=OF.util.asks(OF.ring,"floor_radius")and OF.ring.floor_radius()or 300
if S~=nil and S.seed0==seed and S.r0==r0 and S.limit==cr and S.floor0==bA then
return S
end
local area=(r0/cF)^2
a2=a2+1
S={seed0=seed,seed=seed%aq,r0=r0,limit=cr,floor0=bA,
floorR=math.min(bA,r0),area=math.max(bO,math.min(b3,area)),
bombs={},nextN=1,nextWin=1,windows={},order={},gen=a2}
return S
end
local function ab(t)
if S.limit>0 and t>S.limit then
local k=math.min(1,(t-S.limit)/bb)
return S.r0+(S.floorR-S.r0)*k
end
return S.r0
end
local function aT(k)
if k<1 then return false end
return S.limit<=0 or k*N+ag<=S.limit
end
local function a6(k)
local bX=math.floor((k-1)/#PATTERNS)
local list=S.order[bX]
if list==nil then
list={}
for i=1,#PATTERNS do list[i]=i end
for i=#list,2,-1 do
local j=math.floor(ai(S.seed,bX,i,7)*i)+1
list[i],list[j]=list[j],list[i]
end
S.order[bX]=list
end
return PATTERNS[list[(k-1)%#PATTERNS+1]]
end
local function bB(spawn,x,z,cB,cC)
local ci=bz(spawn)
return{spawn=spawn,fall=ci,land=spawn+ci,burst=spawn+ci+bP,
x=x,z=z,yaw=math.floor(cB*65536)%65536,pattern=cC}
end
local a_={}
local function bf(count,rr)
local cG,cN=0,G*G
for j=1,ae do
local px,pz=ca[j]*rr,cb[j]*rr
for i=1,count do
local d=a_[i]
local dx,dz=px-d.x,pz-d.z
if dx*dx+dz*dz<=cN then cG=cG+1 break end
end
end
return cG/ae
end
local function bJ(p,q)
return p.spawn<=q.burst+J and q.spawn<=p.burst+J
end
local function av(k)
local had=S.windows[k]
if had~=nil then return had end
local list={}
S.windows[k]=list
if not aT(k)then return list end
local kind=a6(k)
local at=k*N
local rr=ab(at+ag)*a3
local turn=ai(S.seed,k,0,8)*2*math.pi
local function put(dt,d,cs,id)
list[#list+1]=bB(at+dt,math.sin(cs)*d,math.cos(cs)*d,
ai(S.seed,k,id,9),kind)
end
if kind=="line"or kind=="cross"then
local n=math.max(5,math.min(kind=="cross"and 6 or 9,math.floor(1.7*rr/br)+1))
for j=0,n-1 do
local s=-0.85*rr+1.7*rr*j/(n-1)
put(0.2*j,math.abs(s),s>=0 and turn or turn+math.pi,j)
end
if kind=="cross"then
for j=0,n-1 do
local s=-0.85*rr+1.7*rr*j/(n-1)
if math.abs(s)>1 then
put(0.2*j+0.1,math.abs(s),(s>=0 and turn or turn+math.pi)+math.pi/2,n+j)
end
end
end
elseif kind=="ring"then
local d=math.min(aB+G+60,rr*0.8)
for j=0,5 do put(0.08*j,d,turn+j*math.pi/3,j)end
elseif kind=="spokes"then
for i=0,2 do
for a=0,3 do
put(0.3*i+0.06*a,rr*(0.3+0.28*i),turn+a*math.pi/2+i*0.45,4*i+a)
end
end
elseif kind=="star"then
local cO=math.max(aB+G,rr*0.45)
for j=0,5 do put(0.05*j,math.min(cO,rr*0.8),turn+j*math.pi/3,j)end
for j=0,5 do put(0.55+0.05*j,rr*0.85,turn+j*math.pi/3,6+j)end
elseif kind=="sweep"then
for j=0,6 do
local a=turn+j*2*math.pi/7
put(0.4*j,rr*0.4,a,2*j)
put(0.4*j+0.05,rr*0.82,a,2*j+1)
end
elseif kind=="rows"then
local n=math.max(3,math.min(5,math.floor(1.5*rr/br)+1))
for cj=0,1 do
local off=(cj==0 and-1 or 1)*rr*0.45
for j=0,n-1 do
local bY=-0.75*rr+1.5*rr*j/(n-1)
local d=math.sqrt(off*off+bY*bY)
local a=turn+math.atan(bY,off)
if d<=rr then put(0.25*j+0.12*cj,d,a,cj*n+j)end
end
end
else
for j=0,7 do put(0.1*j,rr*0.84,turn+j*math.pi/4,j)end
end
table.sort(list,function(p,q)return p.spawn<q.spawn end)
local kept={}
for _,b in ipairs(list)do
local ok,live=true,0
for _,o in ipairs(kept)do
if bJ(o,b)then
live=live+1
a_[live]=o
end
if math.abs(o.burst-b.burst)<=ap
and(o.x-b.x)^2+(o.z-b.z)^2<aE*aE then ok=false break end
end
if ok and live+1<=aQ then
a_[live+1]=b
ok=live==0 or bf(live+1,ab(b.burst))<=aK
if ok then kept[#kept+1]=b end
end
end
S.windows[k]=kept
return kept
end
local function fits(c)
local count=0
local function bK(o)
if not bJ(o,c)then return true end
if math.abs(o.burst-c.burst)<=ap then
local dx,dz=o.x-c.x,o.z-c.z
if dx*dx+dz*dz<aE*aE then return false end
end
count=count+1
a_[count]=o
return true
end
local list=S.bombs
for i=#list,1,-1 do
local o=list[i]
if o.spawn<c.spawn-aP then break end
if not bK(o)then return false end
end
for k=S.nextWin,S.nextWin+1 do
if k*N<=c.burst+J then
for _,o in ipairs(av(k))do
if not bK(o)then return false end
end
end
end
if count+1>aQ then return false end
if count==0 then return true end
a_[count+1]=c
return bf(count+1,ab(c.burst))<=aK
end
local function bL(n,try,rr)
local ct=ai(S.seed,n,2*try+1,1)*2*math.pi
local out=math.sqrt(ai(S.seed,n,2*try+2,2))*rr*a3
return math.sin(ct)*out,math.cos(ct)*out
end
local function bC(t)
local list=S.bombs
local bZ=t+0.5
if S.builtTo~=nil and bZ<=S.builtTo then return end
while true do
local spawn=b9(S.nextN-0.5,S.area)
while S.nextWin*N<=math.min(spawn,bZ)do
for _,b in ipairs(av(S.nextWin))do
list[#list+1]=b
b.id=#list
end
S.nextWin=S.nextWin+1
end
if spawn>bZ then break end
local n=S.nextN
S.nextN=n+1
local k=math.floor(spawn/N)
if not(aT(k)and spawn<k*N+ag)then
local c=bB(spawn,0,0,ai(S.seed,n,0,3),nil)
local rr=ab(c.burst)
for try=0,cM-1 do
c.x,c.z=bL(n,try,rr)
if fits(c)then
list[#list+1]=c
c.id=#list
break
end
end
end
end
S.builtTo=bZ
end
local function U(t)
aZ()
bC(t)
return S
end
local function ah(t)
local list=S.bombs
local lo,hi=1,#list+1
local from=t-aP
while lo<hi do
local cH=math.floor((lo+hi)/2)
if list[cH].spawn<from then lo=cH+1 else hi=cH end
end
return lo
end
local R,P,aw,aL={},{},{},{}
local bD=0
local a7,bp,aM={},{},{}
local aU=-100
local ax=nil
local function bg()
R,P={},{}
if ax~=nil then ax()end
end
OF.gamemodes.hook("bombsaway",HOOK_ON_LEVEL_INIT,function()bg()end)
local aj,aG,ad={},{},{}
local a1=9
local cc=40
ax=function()
aj,aG,ad={},{},{}
end
local function bM(o)
return o~=nil and o.activeFlags~=0
end
local function aV(model,x,y,z)
local sl=OF.slots
local spawn=(sl~=nil and type(sl.spawn_non_sync)=="function")and sl.spawn_non_sync or spawn_non_sync_object
if spawn==nil or model==nil then return nil end
return spawn(id_bhvStaticObject,model,x,y,z,nil)
end
local function bE(x,y,z,scale)
if#aj>=cc then return end
local o=aV(E_MODEL_EXPLOSION,x,y,z)
if o==nil then return end
OF.util.optional("obj_set_billboard",nil,o)
OF.util.optional("obj_scale",nil,o,scale)
o.oAnimState=0
o.oOpacity=255
local i=#aj+1
aj[i],aG[i],ad[i]=o,0,scale
end
local function aC(all)
local n=0
for i=1,#aj do
local o,cd=aj[i],aG[i]+1
if all or cd>=a1 then
if bM(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
elseif bM(o)then
o.oAnimState=cd
o.oOpacity=math.max(0,255-14*cd)
OF.util.optional("obj_scale",nil,o,(cd/a1+1)*ad[i])
n=n+1
aj[n],aG[n],ad[n]=o,cd,ad[i]
end
end
for i=#aj,n+1,-1 do
aj[i],aG[i],ad[i]=nil,nil,nil
end
end
local function cI(o)
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function aA(id)
cI(R[id])
cI(P[id])
R[id],P[id]=nil,nil
end
local function ay()
for id in pairs(R)do aA(id)end
for id in pairs(P)do aA(id)end
R,P={},{}
end
local function aN(b,at)
local g=aw[b.id]
if g~=nil then return g,aL[b.id]end
local x,z=at.x+b.x,at.z+b.z
g=OF.util.optional("find_floor_height",nil,x,at.y+200,z)
if type(g)~="number"or g<at.y-600 then g=at.y end
local h=b5
local ck=OF.util.optional("find_ceil_height",nil,x,g+20,z)
if type(ck)=="number"and ck-g-bj<h then h=math.max(bQ,ck-g-bj)end
aw[b.id],aL[b.id]=g,h
return g,h
end
local function cR(o)
local cu=gObjectAnimations~=nil and gObjectAnimations[bx]or nil
if cu==nil then return end
o.oAnimations=cu
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,bl,1.0)
end
local function aW(b,t,g,h)
local scale=b7
if t>=b.land then
if math.floor(t*12)%2==0 then scale=scale*bF end
return b.x,g,b.z,0,scale,true
end
local u=math.max(0,(t-b.spawn)/b.fall)
local cS=g+h*(1-u*u)+a5*scale
local turn=(b.land-t)*bw
local th=turn*2*math.pi
local yaw=b.yaw*math.pi/32768
local up=a5*scale
local ox=up*math.sin(th)*math.sin(yaw)
local oz=up*math.sin(th)*math.cos(yaw)
return b.x-ox,cS-up*math.cos(th),b.z-oz,
math.floor(turn*65536)%65536,scale,false
end
local function b_(b,t)
local u=math.max(0,math.min(1,(t-b.spawn)/b.fall))
return bo+(1-bo)*u*u
end
local function al(x,z,cv)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
local dx,dz=m.pos.x-x,m.pos.z-z
return dx*dx+dz*dz<=cv*cv
end
local function cl(b,t,at,o)
if bp[b.id]then return end
bp[b.id]=true
if t-b.spawn>0.25 then return end
OF.gamemodes.round_sound_throttled("bombs",15,
SOUND_OBJ_POUNDING_CANNON,o)
if not OF.ring.am_out()and al(at.x+b.x,at.z+b.z,O)then
OF.gamemodes.cue("hazard",nil,"bashell")
end
end
local function cD(b,t,at,g)
if a7[b.id]then return end
a7[b.id]=true
if t-b.burst>J then return end
local x,z=at.x+b.x,at.z+b.z
bE(x,g+60,z,bS)
local out=G*bu
for k=0,bk-1 do
local a=(k+0.5)*2*math.pi/bk+b.yaw
bE(x+math.sin(a)*out,g+40,z+math.cos(a)*out,a4)
end
OF.gamemodes.round_sound_throttled("boom",4,
SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
if not OF.ring.am_out()and t-aU>=b6 and al(x,z,bT)then
aU=t
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_SMALL,x,g,z)
end
end
local function b0(x,y,z)
local model=OF.foes~=nil and OF.foes.FX_MODEL~=nil and OF.foes.FX_MODEL.fill or nil
if model==nil then return nil end
local o=aV(model,x,y,z)
if o~=nil then
o.oAnimState=bG
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=0,0,0
end
return o
end
local aH,cw=nil,0
local function bh(o,x,z)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local d=(m.pos.x-x)^2+(m.pos.z-z)^2
if d<=bn*bn and(aH==nil or d<cw)then aH,cw=o,d end
end
local function ce(b,t,at)
local g,h=aN(b,at)
local x,y,z,cP,scale,cm=aW(b,t,g,h)
local o=R[b.id]
if o==nil or o.activeFlags==0 then
o=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_BLACK_BOBOMB,at.x+x,y,at.z+z,nil)
R[b.id]=o
if o~=nil then cR(o)end
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=at.x+x,y,at.z+z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=b.yaw,cP,0
OF.util.optional("obj_scale",nil,o,scale)
if o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,
o,bl,cm and bU or b8)
end
if b.burst-t<=bV then bh(o,at.x+b.x,at.z+b.z)end
cl(b,t,at,o)
end
local d=P[b.id]
if d==nil or d.activeFlags==0 then
d=b0(at.x+b.x,g+3,at.z+b.z)
P[b.id]=d
end
if d~=nil then
local k=b_(b,t)*G/100
OF.util.optional("obj_scale_xyz",nil,d,k,1,k)
end
end
local a8={}
local aI=0
local function bH(at,r)
if at==nil then return end
aC(false)
local t=OF.gamemodes.since_start()
U(t)
if bD~=S.gen then
ay()
a7,bp,aM,aw,aL={},{},{},{},{}
bD=S.gen
end
aI=aI+1
aH=nil
local list=S.bombs
for i=ah(t),#list do
local b=list[i]
if b.spawn>t then break end
if t<b.burst then
ce(b,t,at)
a8[b.id]=aI
elseif t<=b.burst+J then
cD(b,t,at,(aN(b,at)))
end
end
if aH~=nil then
OF.gamemodes.round_sound_from(aH,SOUND_AIR_BOBOMB_LIT_FUSE)
end
for id in pairs(R)do
if a8[id]~=aI then aA(id)end
end
for id in pairs(P)do
if a8[id]~=aI then aA(id)end
end
end
local function a9(m,at,t)
if m==nil or m.pos==nil or at==nil then return false end
if t<a0 then return false end
local list=U(t).bombs
for i=ah(t),#list do
local b=list[i]
if b.spawn>t then break end
if t>=b.burst and t<=b.burst+J then
local x,z=at.x+b.x,at.z+b.z
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz<=G*G then return true,x,z end
end
end
return false
end
local function ak(cx)
if cx<0 or cx>J then return nil end
if cx>=aR then return O end
return G+(O-G)*(cx/aR)
end
local T=0
local am=0
local function aD()
T=0
am=0
aM={}
end
local function b1(m,cT,cU,away)
if m==nil or m.pos==nil then return end
local share=1-(away-G)/(O-G)
share=OF.util.clamp(share,0,1)
local cJ=math.atan(cT-m.pos.x,cU-m.pos.z)
m.faceAngle.y=math.floor(cJ*0x8000/math.pi)
OF.util.optional("set_mario_action",nil,m,ACT_THROWN_BACKWARD,1)
m.forwardVel=-(aF+(bd-aF)*share)
m.vel.y=aS+(bs-aS)*share
end
local function bI(m,at,t)
if m==nil or m.pos==nil or at==nil then return false end
if t<a0 then return t<T end
local cn=OF.util.has_flag(m.action,ACT_FLAG_AIR)
local list=U(t).bombs
for i=ah(t),#list do
local b=list[i]
if b.spawn>t then break end
if not aM[b.id]then
local cy=ak(t-b.burst)
if cy~=nil then
local lx,lz=at.x+b.x,at.z+b.z
local dx,dz=m.pos.x-lx,m.pos.z-lz
local away=math.sqrt(dx*dx+dz*dz)
if away<=cy then
aM[b.id]=true
if away>G and not cn and t>=am then
T=t+bR
am=T+bt
b1(m,lx,lz,away)
OF.gamemodes.cue("bad",nil,"bawave")
end
end
end
end
end
return t<T
end
local function cE(m,at)
if at==nil or m==nil or m.pos==nil then return false end
return m.pos.y<at.y-ch
end
local co="out"
local mode={
key="bombsaway",
resultsBy="survival",
name="Shell Shower",
blurb="Bob-ombs rain on the island - read the ground, dodge, ride out the clock",
how="A ship lobs Bob-ombs onto the island, never at you.\n"
.."A red disc on the ground grows where each one will land.\n"
.."It lands, flashes, and bursts: inside the red ring is out.\n"
.."The amber ring is a shove: jump it and nothing happens.\n"
.."Every 10 seconds a formation drops: lines, rings, crosses, stars.\n"
.."Step past the edge and you have seconds to get back.\n"
.."Slide off below it and that is out too, on the spot.\n"
.."Last one on the island wins.\n"
.."On the clock, everybody still standing on it.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=90,
saysOut=true,
lensRole=co,
music=SEQ_LEVEL_WATER,
target={name="island width",
asks="Island width",
shownIf=function()return false end,
default=ao,
min=500,max=aO,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Island size",
help="how big the island starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual island, grown for a big lobby"},
{key="snug",name="snug",help="a smaller island - less room to dodge"},
{key="roomy",name="roomy",help="a bigger island - more room to run"},
}},
},
}
mode.OUT_PUSH=90
mode.OUT_LIFT=38
local aX=false
function mode.ragdollOnKnock()return aX end
function mode.launch_out(m,cV,cW)
if m==nil or m.pos==nil or m.vel==nil then return false end
local dx,dz=m.pos.x-(cV or m.pos.x),m.pos.z-(cW or m.pos.z)
local bN=math.sqrt(dx*dx+dz*dz)
if bN<1 then
local yaw=(m.faceAngle and m.faceAngle.y or 0)*math.pi/0x8000
dx,dz,bN=-math.sin(yaw),-math.cos(yaw),1
end
m.vel.x=dx/bN*mode.OUT_PUSH
m.vel.z=dz/bN*mode.OUT_PUSH
m.vel.y=mode.OUT_LIFT
m.forwardVel=0
aX=true
local cK=OF.ragdoll
local cL=cK~=nil and type(cK.start)=="function"and(cK.start(m,true))==true
aX=false
if not cL then
OF.util.optional("set_mario_action",nil,m,ACT_THROWN_BACKWARD or ACT_BACKWARD_AIR_KB,0)
m.vel.x,m.vel.z,m.vel.y=dx/bN*mode.OUT_PUSH,dz/bN*mode.OUT_PUSH,mode.OUT_LIFT
end
return cL
end
function mode.setup(players,bi)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
local named=bi~=nil and(bi.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(bi.target)
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(ao*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,aO)
end
function mode.pin()
OF.ring.pin()
end
local function aY()
ay()
aC(true)
a7,bp,a8={},{},{}
aw,aL={},{}
aU=-100
aD()
S=nil
end
function mode.on_start()
OF.ring.on_start()
aY()
end
function mode.before_mario_update(m)
if not OF.util.round_screen()then
ay()
aC(true)
return
end
bH(OF.ring.at(),OF.ring.radius())
OF.ring.tick_window()
if OF.ring.am_out()then
aD()
OF.ring.watch_frame(m)
return
end
if not OF.util.can_play(0)or OF.gamemodes.role(0)~=OF.ring.ROLE_IN then
aD()
return
end
if bI(m,OF.ring.at(),OF.gamemodes.since_start())then
OF.input.freeze(m)
end
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil then return end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local t=OF.gamemodes.since_start()
local caught,cX,cY=a9(m,at,t)
if caught then
mode.launch_out(m,cX,cY)
OF.ring.go_out("Caught in the blast")
return
end
if cE(m,at)then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the island")
end
end
function mode.host_update()
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the island to shell.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("Everybody went in the sea.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(15)
end
function mode.on_timeout()
local aa=OF.ring.pushable()
if#aa==1 then
OF.gamemodes.finish("@ won.",aa[1].np.name,
aa[1].np.name)
return
end
if#aa==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(aa)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#aa==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#aa))
end
function mode.cleanup()
aY()
OF.ring.let_go()
end
function mode.terms()
return OF.lang.fill("last one on a @ island under the shells",
OF.lang.t(OF.gamemodes.option_showing("bombsaway","size")or"normal"))
end
mode.rate_at=cA
mode.due_at=b9
mode.fall_for=bz
mode.shock_front_at=ak
mode.HIT_RADIUS=G
mode.SHOCK_RADIUS=O
mode.FLASH=bP
mode.BLAST_HOLD=J
mode.COVER_MOST=aK
mode.LIVE_MOST=aQ
mode.SPACING=aE
mode.SPACING_TIME=ap
mode.PATTERN_EVERY=N
mode.PATTERN_SPAN=ag
mode.PATTERNS=PATTERNS
mode.SAFE_MIDDLE=aB
mode.QUIET=cp
function mode.schedule(t)
return U(t or OF.gamemodes.since_start())
end
function mode.bomb(i)
aZ()
local t=math.max(0,OF.gamemodes.since_start())
while#S.bombs<i and t<900 do
bC(t)
t=t+5
end
return S.bombs[i]
end
function mode.bomb_after(t)
U(t+aP)
for _,b in ipairs(S.bombs)do
if b.spawn>=t then return b end
end
return nil
end
function mode.cover_at(t,rr)
U(t)
local count=0
local list=S.bombs
for i=ah(t),#list do
local b=list[i]
if b.spawn>t then break end
if t<=b.burst+J then
count=count+1
a_[count]=b
end
end
return bf(count,rr or ab(t)),count
end
mode.pattern_of=function(k)aZ()return a6(k)end
mode.window_bombs=function(k)aZ()return av(k)end
mode.island_at=function(t)aZ()return ab(t)end
function mode.landing_point(n,at,r)
aZ()
local x,z=bL(n,0,r)
return at.x+x,at.z+z
end
function mode.shell_position(i)
local at=OF.ring.at()
if at==nil then return nil end
local b=mode.bomb(i)
if b==nil then return nil end
local t=OF.gamemodes.since_start()
if t<b.spawn or t>b.burst+J then return nil end
local g,h=aN(b,at)
if t>=b.burst then return at.x+b.x,g,at.z+b.z,true,g end
local x,y,z=aW(b,t,g,h)
return at.x+x,y,at.z+z,false,g
end
function mode.shock_front(i)
local b=mode.bomb(i)
if b==nil then return nil end
return ak(OF.gamemodes.since_start()-b.burst)
end
mode.bomb_pose=aW
function mode.boom_count()return#aj end
function mode.stun_left()
local t=OF.gamemodes.since_start()
return math.max(0,T-t),math.max(0,am-t)
end
function mode.standing(ba)
if OF.gamemodes.role(ba)==OF.ring.ROLE_OUT then return"SEA"end
if not OF.util.can_play(ba)then return"AWAY"end
return nil
end
local cf=0.55
local cg=1000
local X={x=0,y=0,z=0}
local function b2(at)
if S==nil then return end
local t=OF.gamemodes.since_start()
local list=S.bombs
for i=ah(t),#list do
local b=list[i]
if b.spawn>t then break end
X.x,X.z=at.x+b.x,at.z+b.z
X.y=aw[b.id]or at.y
if t<b.burst then
local left=b.burst-t
local near=al(X.x,X.z,cg)
if left<=0.4 then
OF.util.zone_ring(X,G,24,4,255,70,50,255)
if near then OF.util.zone_ring(X,O,32,2,255,190,70,140)end
elseif left<=cf or near then
local k=1-(left-0.4)/math.max(0.1,b.burst-0.4-b.spawn)
OF.util.zone_ring(X,G,24,2,255,70,50,math.floor(90+110*k))
end
elseif t<=b.burst+J then
OF.util.zone_ring(X,G,24,3,255,120,60,200)
local cz=ak(t-b.burst)
if cz~=nil then
OF.util.zone_ring(X,cz,32,2,255,220,120,200)
end
end
end
end
function mode.hud()
local at=OF.ring.at()
if at~=nil and OF.util.round_screen()then b2(at)end
if OF.ring.am_out()then
OF.gamemodes.out_banner("In the sea")
return
end
local over=OF.ring.margin(0)
if over==nil then
OF.gamemodes.away_banner("You are not in the island's area")
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local left=OF.ring.window_left(0)
if left~=nil then
OF.hud.state_line("back",OF.lang.t("Back in"),{prio=85,tone="warn",
urgent=true,figure=math.max(1,math.ceil(left))})
elseif OF.gamemodes.since_start()<T then
OF.hud.state_line("held",OF.lang.t("Held"),{prio=70,tone="cold"})
end
end
function mode.may_bank()
return false
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Stay on the island while Bob-ombs rain on it - a red disc shows where each lands, inside its red ring is out. The last one on the island wins.",
}
OF.gamemodes.register(mode)
