OF=OF or{}
OF.volleyball=OF.volleyball or{}
local vb=OF.volleyball
local N="playing"
vb.RADIUS=75
vb.MATERIAL="volley"
vb.COURTS={
ordinary={halfX=2000,halfZ=1300},
big={halfX=2600,halfZ=1700},
}
vb.NET_HEIGHT=300
vb.NET_PAST=300
vb.SERVE_BACK=300
vb.SERVE_Y=420
vb.SERVE_TOSS=14
vb.NET_GAP=45
vb.NET_MESH_FROM=0.35
vb.ANTENNA_LONG=1.8
vb.FEEL={
ring={reach=280,mid=80,tall=330,forward=0},
receiveReach=60,
receiveNear=250,
landRingPerFrame=6,
landRingMost=300,
yoursRing=70,
passLoftDeg=60,
bump={vyMin=28,vyMax=30,flatMax=16},
set={vyMin=30,vyMax=33,flatMax=14},
overFacingDeg=50,
overClear=60,
overLandNear=900,
overLandFar=1300,
overLandAim=1100,
liftVy=14,
liftFlat=10,
liftClear=40,
overHangMost=2.4,
shortAims={0.6,0.3,0.15},
solveStep=0.5,
solveConfirm=6,
spike={above=125,near=700,facingDeg=60,gain=1.5,speedMin=60,speedMax=70,
anglesDeg={35,30,25,20,15,10,5,0},clear=20,landNear=400,landFar=1400,
strikeDeg=30},
serve={landNear=900,landFar=1300,hangMost=2.0,stallSeconds=6,lobVy=30,lobPast=1000},
bumpRise=28,
bumpAlong=6,
aimFacing=0.75,
landInside=80,
graceLeast=8,
graceMost=15,
claimCopies=2,
earliestWindow=6,
easeKeep=0.8,
snapPast=600,
streamEvery=2,
reliableEvery=15,
}
function vb.bump_lift()
return math.tan(math.rad(vb.FEEL.passLoftDeg))
end
vb.TOUCHES_A_SIDE=3
vb.SERVE_SECONDS=2
vb.TARGET=11
vb.MAX_REWIND=45
local cX=3
local cp=10
local bN=4
local bV=45
local a3=250
local cq=60
local HISTORY=64
local a4=620
local av="ofM_VbBall"
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(av,5,{fields=" "})
end
local O="ofM_VbScore"
local ba="ofM_VbAt"
local aS="ofM_VbTarget"
local aE="ofVbHit"
local G=OF.ball.new(0,0,0,vb.RADIUS)
G.serial,G.toucher,G.touchN=0,-1,0
local seq=0
local ao=nil
local aj=nil
local frame,X,ah=0,0,0
local az={}
local hits=0
local aF={}
local a_={}
local aH=0
local aI,aT=-1,0
local ak=false
local ax=false
local aA=nil
local bb={speed=0,held=nil}
local ap={x=0,y=0,z=0}
local aO=-1
local ag=nil
local aB=nil
local aJ=false
local aG=nil
local U=nil
local aq=0
local aK=nil
local al={}
local cr={}
local aY,aL={},0
local function numbers(text)
if type(text)~="string"then return cr end
local cY=aY[text]
if cY~=nil then return cY end
local out={}
for word in string.gmatch(text,"%S+")do out[#out+1]=word end
if aL>=128 then aY,aL={},0 end
aY[text],aL=out,aL+1
return out
end
vb.ROOM={
key="the_stadium2",
centre={x=0,z=0},
floor=0,
minX=-10000,maxX=10000,minZ=-5000,maxZ=5000,
dress="of_the_stadium2_dress_vb_court_",
}
function vb.pitch()
local text=gGlobalSyncTable[ba]
if text==nil then
if OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN then return nil end
local np=gNetworkPlayers[0]
local place=OF.util.asks(OF.arena,"find")and OF.arena.find(vb.ROOM.key)or nil
if np==nil or place==nil or place.level~=np.currLevelNum
or(place.area or 1)~=np.currAreaIndex then
return nil
end
return vb.ROOM,np.currLevelNum,np.currAreaIndex
end
local parts=numbers(text)
local level,area=tonumber(parts[1]),tonumber(parts[2])
if level==nil then return nil end
return vb.ROOM,level,area
end
function vb.in_room(bW)
local p,level,area=vb.pitch()
if p==nil then return false end
local dK=gNetworkPlayers[bW or 0]
return dK~=nil and dK.currLevelNum==level
and(area==nil or dK.currAreaIndex==area)
end
vb.COURT_BIG_FROM=11
function vb.court()
local pick=OF.gamemodes.option_now("court")or"auto"
if pick=="auto"then
pick=#OF.gamemodes.with_role(N)>=vb.COURT_BIG_FROM and"big"or"ordinary"
end
return vb.COURTS[pick]or vb.COURTS.ordinary
end
function vb.score()
local parts=numbers(gGlobalSyncTable[O])
return tonumber(parts[1])or 0,tonumber(parts[2])or 0,
parts[3]=="blue"and"blue"or"red",(tonumber(parts[4])or 0)/10,
parts[5]=="h",(parts[6]=="red"or parts[6]=="blue")and parts[6]or nil,
tonumber(parts[7])or 0
end
function vb.held()
return numbers(gGlobalSyncTable[O])[5]=="h"
end
local function am()
local value=gGlobalSyncTable[aS]
if type(value)~="number"or value<=0 then return vb.TARGET end
return value
end
function vb.half_of(x,p)
p=p or vb.pitch()
if p==nil then return nil end
return x<p.centre.x and"red"or"blue"
end
local function a0(side)
return side=="blue"and 1 or-1
end
function vb.ball()
return G
end
local aw={nx=1,ny=0,nz=0,d=0,twoSided=true,e=0.25,
grip=0.5,name="net"}
local world={material=vb.MATERIAL,planes={aw}}
function vb.world(p)
p=p or vb.pitch()
if p==nil then return world end
local c=vb.court()
aw.d=-p.centre.x
aw.maxY=p.floor+vb.NET_HEIGHT
aw.minY=p.floor-50
aw.minZ=p.centre.z-c.halfZ-vb.NET_PAST
aw.maxZ=p.centre.z+c.halfZ+vb.NET_PAST
local away=OF.util.is_host()and not vb.in_room(0)
world.noWorld=away or nil
world.floorY=away and p.floor or nil
return world
end
local function cc()
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
seq,G.step or 0,G.x,G.y,G.z,G.vx*10,G.vy*10,G.vz*10,
(G.spin or 0)*100,G.serial or 0,G.toucher or-1,G.touchN or 0,
aI,aT)
end
local function adopt(text,into)
local parts=numbers(text)
if#parts<8 then return nil end
local b=into or G
b.step=tonumber(parts[2])or 0
b.x,b.y,b.z=tonumber(parts[3])or 0,tonumber(parts[4])or 0,tonumber(parts[5])or 0
b.vx=(tonumber(parts[6])or 0)/10
b.vy=(tonumber(parts[7])or 0)/10
b.vz=(tonumber(parts[8])or 0)/10
b.spin=(tonumber(parts[9])or 0)/100
b.radius=vb.RADIUS
b.grounded=false
local bX={
seq=tonumber(parts[1])or 0,step=b.step,
serial=tonumber(parts[10])or 0,toucher=tonumber(parts[11])or-1,
touchN=tonumber(parts[12])or 0,refusedGI=tonumber(parts[13])or-1,
refusedN=tonumber(parts[14])or 0,
}
b.serial,b.toucher,b.touchN=bX.serial,bX.toucher,bX.touchN
if into==nil and vb.predict~=nil then vb.predict(b)end
return bX
end
vb.adopt=adopt
vb.net={refused={},accepted=0,taken=0,refusedMine=0,timeouts=0,sent=0}
local function aX(why)
vb.net.refused[why or"?"]=(vb.net.refused[why or"?"]or 0)+1
end
local function T(stream)
seq=seq+1
local text=cc()
adopt(text)
if stream and OF.util.asks(OF.gamemodes,"stream_send")then
OF.gamemodes.stream_send(av,text)
else
OF.util.publish(av,text)
end
end
vb.serversText="-1.-1"
vb.firstServe="blue"
local function ai(red,blue,serve,cZ,dL,cd,cQ,bk)
if bk==nil then bk=tonumber(numbers(gGlobalSyncTable[O])[8])or-1 end
OF.util.publish(O,string.format("%.0f %.0f %s %.0f %s %s %.0f %.0f %s",red,blue,
serve=="blue"and"blue"or"red",cZ*10,dL and"h"or"-",
cd or"-",cQ or 0,bk,vb.serversText or"-1.-1"))
end
function vb.server_of(side)
local field=numbers(gGlobalSyncTable[O])[9]or""
local r,b=field:match("^(-?%d+)%.(-?%d+)$")
local dM=tonumber(side=="blue"and b or r)
return(dM~=nil and dM>=0)and dM or nil
end
function vb.rotate_server(side)
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
if entry.np~=nil and OF.teams.of(entry.localIndex)==side then list[#list+1]=entry.np.globalIndex end
end
if#list<2 then return false end
table.sort(list)
local current=vb.server_of(side)
local bE=list[1]
for i,eN in ipairs(list)do
if eN==current then bE=list[(i%#list)+1]end
end
local r,b=(vb.serversText or"-1.-1"):match("^(-?%d+)%.(-?%d+)$")
if side=="red"then r=bE else b=bE end
vb.serversText=string.format("%.0f.%.0f",tonumber(r)or-1,tonumber(b)or-1)
return true
end
function vb.deal_servers()
local parts={}
for _,side in ipairs({"red","blue"})do
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
if entry.np~=nil and OF.teams.of(entry.localIndex)==side then list[#list+1]=entry end
end
local server=-1
if#list>=2 then
for ef in pairs(OF.gamemodes.deal_fair(list,1,"volleyball.server"))do
server=gNetworkPlayers[ef]~=nil and gNetworkPlayers[ef].globalIndex or-1
end
end
parts[#parts+1]=string.format("%.0f",server)
end
vb.serversText=table.concat(parts,".")
return vb.serversText
end
function vb.serve_spot(p,side)
local c=vb.court()
return p.centre.x+a0(side)*(c.halfX-vb.SERVE_BACK),p.floor+vb.SERVE_Y,p.centre.z
end
local function aa(p,side)
G.x,G.y,G.z=vb.serve_spot(p,side)
G.vx,G.vy,G.vz,G.spin,G.top=0,0,0,0,0
G.grounded=false
G.toucher,G.touchN=-1,0
aH=G.step or 0
end
local cs=400
local function bl(m)
local yaw=(m~=nil and m.faceAngle~=nil and m.faceAngle.y or 0)*math.pi/32768
return math.sin(yaw),math.cos(yaw)
end
function vb.over_facing(m,b,p)
p=p or vb.pitch()
if p==nil or m==nil or b==nil then return nil end
local fx=bl(m)
return b.x<p.centre.x and fx or-fx
end
function vb.fly(b,bY,vy,ct,p)
local bq=OF.ball.material(vb.MATERIAL)
local r=b.radius or vb.RADIUS
local x,y,z=b.x,b.y,b.z
local from=b.x<p.centre.x and-1 or 1
local near,c_=p.centre.x+from*r,p.centre.x-from*r
local bZ,bF=nil,nil
local frames=0
for _=1,cs do
frames=frames+1
if vy>-bq.fall then vy=math.max(vy-bq.gravity,-bq.fall)end
local speed=math.sqrt(bY*bY+vy*vy+ct*ct)
if speed>bq.cap then
local k=bq.cap/speed
bY,vy,ct=bY*k,vy*k,ct*k
end
local px=x
x,y,z=x+bY,y+vy,z+ct
if bZ==nil and(px-near)*from>=0 and(x-near)*from<0 then
bZ=y-(x-near)/bY*vy
end
if bF==nil and(px-c_)*from>=0 and(x-c_)*from<0 then
bF=math.min(bZ or math.huge,y-(x-c_)/bY*vy)
end
bY,vy,ct=bY*bq.air,vy*bq.air,ct*bq.air
if y-r<=p.floor then break end
end
return bF,x,z,frames
end
local function cu(b,x,p)
return b.x<p.centre.x and x-p.centre.x or p.centre.x-x
end
local function aC(b,eO,eP,eQ,p,clear,near,eg)
local ce,x,z,frames=vb.fly(b,eO,eP,eQ,p)
if ce==nil then return false end
local over=ce-(b.radius or vb.RADIUS)-(p.floor+vb.NET_HEIGHT)
local d=cu(b,x,p)
local c=vb.court()
local inside=math.abs(x-p.centre.x)<=c.halfX and math.abs(z-p.centre.z)<=c.halfZ
return over>=clear and d>=near and d<=eg and inside,over,d,frames
end
vb.lands_over=aC
function vb.touch_number(m)
local _,_,_,_,_,br,cR=vb.score()
local side=OF.teams.of(m~=nil and m.playerIndex or 0)
if br~=nil and br==side then return(cR or 0)+1 end
return 1
end
function vb.is_serve(b)
return b~=nil and(b.toucher==nil or b.toucher<0)and not vb.held()
end
function vb.over_line(b,dN,dO,cH,dI,p,bS,near,eh,cv)
local F=vb.FEEL
local c0=OF.ball.material(vb.MATERIAL)
local g,cI,cap=c0.gravity,c0.air,c0.cap
local r=b.radius or vb.RADIUS
local dj=math.abs(dN)
if dj<0.05 then return nil end
local L=1/(1-cI)
local c1=math.log(cI)
local bx=-g*L
local ground=p.floor+r
local c2=p.floor+vb.NET_HEIGHT
local b_=math.abs(b.x-p.centre.x)
local c=vb.court()
local cw=(cv or F.overHangMost)*30
local dP=bS and math.min(cap,dI+F.liftVy)or cap
local c3=bS and math.min(cap,cH+F.liftFlat)or cap
local function height(eR,n)
return b.y+n*bx+(eR-bx)*(1-cI^n)*L
end
local function cS(eS)
local w1=eS-g
local top=1
if w1>0 then top=1+math.log(-bx/(w1-bx))/c1 end
if height(w1,cw)>ground then return nil end
local ei,hi=math.max(top,0),cw
for _=1,24 do
local c4=(ei+hi)/2
if height(w1,c4)>ground then ei=c4 else hi=c4 end
end
return hi
end
local function bs(dQ,d)
local q=1-d/(dQ*L)
if q<=0 then return nil end
return math.log(q)/c1
end
local function candidates(clear,eT,eU,c5)
local list={}
if c5<eT or c5>eU then return list end
local need=(b_+c5)/dj
local dl=b.z+dO*need
if math.abs(dl-p.centre.z)>c.halfZ then return list end
local b0=6
while b0<=dP do
local n=cS(b0)
if n~=nil then
local a6=need/((1-cI^n)*L)
if a6<=c3 and a6*a6+b0*b0<=cap*cap then
local cJ=bs(a6,(b_-r)/dj)
local c6=bs(a6,(b_+r)/dj)
if cJ~=nil and c6~=nil then
local ej=b0-g
local low=math.min(height(ej,cJ),height(ej,c6))
if low-r-c2>=clear then
list[#list+1]={cost=math.abs(b0-dI)+math.abs(a6-cH),
vy=b0,flat=a6}
end
end
end
end
b0=b0+F.solveStep
end
table.sort(list,function(x,y)return x.cost<y.cost end)
return list
end
local function try(clear,ek,el,eo)
local list=candidates(clear,ek,el,eo)
for i=1,math.min(#list,F.solveConfirm)do
local t=list[i]
local good,_,_,frames=aC(b,dN*t.flat,t.vy,dO*t.flat,p,clear,ek,el)
if good and frames<=cw+1 then return dN*t.flat,t.vy,dO*t.flat end
end
return nil
end
local dm,ep,eq=try(F.overClear,near,eh,F.overLandAim)
if dm==nil then
for _,share in ipairs(F.shortAims)do
dm,ep,eq=try(F.liftClear,r,c.halfX-F.landInside,F.overLandAim*share)
if dm~=nil then break end
end
end
return dm,ep,eq
end
function vb.spike_wanted(m,b,kind)
if kind==nil or m==nil or b==nil or m.pos==nil then return false end
local S=vb.FEEL.spike
local p=vb.pitch()
local over=vb.over_facing(m,b,p)
if over==nil or over<math.cos(math.rad(S.facingDeg))then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return false end
if math.abs(m.pos.x-p.centre.x)>S.near then return false end
return b.y>=p.floor+vb.NET_HEIGHT+(b.radius or vb.RADIUS)+S.above
end
function vb.spike(m,b,speed)
local p=vb.pitch()
if p==nil then return nil end
local S=vb.FEEL.spike
local eV,eW=bl(m)
speed=math.min(S.speedMax,math.max(speed,S.speedMin))
for _,er in ipairs(S.anglesDeg)do
local a=math.rad(er)
local es,et,eu=eV*speed*math.cos(a),-speed*math.sin(a),eW*speed*math.cos(a)
if aC(b,es,et,eu,p,S.clear,S.landNear,S.landFar)then return es,et,eu end
end
return nil
end
function vb.predict(b,p)
p=p or vb.pitch()
if p==nil or b==nil then vb.landing=nil return nil end
if b.grounded or vb.held()then vb.landing=nil return nil end
local _,x,z,frames=vb.fly(b,b.vx or 0,b.vy or 0,b.vz or 0,p)
vb.landing={x=x,z=z,frames=frames,fromStep=b.step or 0}
return vb.landing
end
local function cy(m,b)
local F=vb.FEEL
local at=vb.landing
if at~=nil and b~=nil and(b.vy or 0)<0 and m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
if dx*dx+dz*dz<=F.receiveNear*F.receiveNear then
return{reach=F.ring.reach+F.receiveReach,mid=F.ring.mid,tall=F.ring.tall,
forward=F.ring.forward}
end
end
return F.ring
end
function vb.touch(m,b,bz)
if not OF.util.asks(OF.football,"touch")then return nil end
local used=bz
if type(bz)=="table"then used=bz.spent==true end
if used and m~=nil and OF.football.kind_of(m.action)~=nil then return nil end
local F=vb.FEEL
local bd=m~=nil and OF.football.kind_of(m.action)or nil
local bT=bd~=nil and vb.spike_wanted(m,b,bd)
local cK=nil
if bd~=nil then
cK={[bd]=bT and-math.tan(math.rad(F.spike.strikeDeg))
or vb.bump_lift()}
end
local kind,vx,cf,vz,spin=OF.football.touch(m,b,nil,cy(m,b),bz,cK)
if kind==nil then return nil end
local b1=OF.ball.material(vb.MATERIAL).touch or 1
local speed=math.sqrt(vx*vx+cf*cf+vz*vz)*b1
if bT and kind~="dribble"then
local sx,sy,sz=vb.spike(m,b,speed*F.spike.gain)
if sx~=nil then return kind,sx,sy,sz,spin or 0,"spike"end
end
vx,cf,vz=vx*b1,cf*b1,vz*b1
vx,vz=vb.aim_along(m,vx,vz)
local bn=math.sqrt(vx*vx+vz*vz)
local eX,eY=bl(m)
local ux,uz=eX,eY
if bn>0.001 then ux,uz=vx/bn,vz/bn end
local p=vb.pitch()
local cap=OF.ball.material(vb.MATERIAL).cap
local serve=vb.is_serve(b)
if p~=nil then
local over=vb.over_facing(m,b,p)or-1
local aU=over>=math.cos(math.rad(F.overFacingDeg))
local n=vb.touch_number(m)
local cA=aU and(aC(b,vx,cf,vz,p,0,0,math.huge))
if serve or(aU and(n>=vb.TOUCHES_A_SIDE or cA))then
if serve and not aU then
ux,uz=(b.x<p.centre.x)and 1 or-1,0
end
local S=F.serve
local cT=not serve and n<vb.TOUCHES_A_SIDE
local near,dJ=serve and S.landNear or F.overLandNear,serve and S.landFar or F.overLandFar
local c7=serve and S.hangMost or F.overHangMost
local hx,hy,hz=vb.over_line(b,ux,uz,bn,cf,p,cT,near,dJ,c7)
if hx==nil and serve then
hx,hy,hz=vb.over_line(b,(b.x<p.centre.x)and 1 or-1,0,bn,cf,p,false,near,dJ,c7)
end
if hx~=nil then return kind,hx,hy,hz,spin or 0,serve and"serve"or"over"end
end
end
local band=(p~=nil and vb.touch_number(m)==2)and F.set or F.bump
local dR=math.max(band.vyMin,math.min(band.vyMax,cf),F.bumpRise)
local run=math.max(F.bumpAlong,math.min(band.flatMax,bn))
local out={vx=ux*run,vy=dR,vz=uz*run}
OF.ball.clamp(out,cap)
out.vx,out.vz=vb.keep_in(b,out.vx,out.vy,out.vz)
return kind,out.vx,out.vy,out.vz,spin or 0,band==F.set and"set"or"bump"
end
local bO=400
local bP=14
function vb.aim_along(m,c8,c9)
local bG=math.sqrt(c8*c8+c9*c9)
if bG<0.001 or m==nil or m.faceAngle==nil then return c8,c9 end
local yaw=(m.faceAngle.y or 0)*math.pi/32768
local dS=c8/bG*(1-vb.FEEL.aimFacing)+math.sin(yaw)*vb.FEEL.aimFacing
local dT=c9/bG*(1-vb.FEEL.aimFacing)+math.cos(yaw)*vb.FEEL.aimFacing
local da=math.sqrt(dS*dS+dT*dT)
if da<0.001 then return c8,c9 end
return dS/da*bG,dT/da*bG
end
function vb.flight_length(b,eZ,e_,e0,cg)
local f=OF.ball.new(b.x,b.y,b.z,b.radius or vb.RADIUS)
f.vx,f.vy,f.vz,f.grounded=eZ,e_,e0,false
local r=f.radius
local world={material=vb.MATERIAL,noWorld=true,floorY=cg}
for _=1,bO do
OF.ball.step(f,world)
if f.grounded or f.y-r<=cg+1 then break end
end
local dx,dz=f.x-b.x,f.z-b.z
return math.sqrt(dx*dx+dz*dz)
end
local function b2(x,z,dx,dz,dU,dV,dW,dX)
local near,ch=-math.huge,math.huge
for _,axis in ipairs({{x,dx,dU,dV},{z,dz,dW,dX}})do
local o,d,ew,ex=axis[1],axis[2],axis[3],axis[4]
if math.abs(d)<1e-6 then
if o<ew or o>ex then return nil end
else
local t1,t2=(ew-o)/d,(ex-o)/d
if t1>t2 then t1,t2=t2,t1 end
near,ch=math.max(near,t1),math.min(ch,t2)
end
end
if near>ch or ch<=0 then return nil end
return ch
end
function vb.keep_in(b,b3,ey,b4)
local p=vb.pitch()
local cB=math.sqrt(b3*b3+b4*b4)
if p==nil or b==nil or cB<0.5 then return b3,b4 end
local c=vb.court()
local bA=vb.FEEL.landInside
local room=b2(b.x,b.z,b3/cB,b4/cB,
p.centre.x-c.halfX+bA,p.centre.x+c.halfX-bA,
p.centre.z-c.halfZ+bA,p.centre.z+c.halfZ-bA)
if room==nil then return b3,b4 end
if vb.flight_length(b,b3,ey,b4,p.floor)<=room then return b3,b4 end
local lo,ez=0,1
for _=1,bP do
local cL=(lo+ez)/2
if vb.flight_length(b,b3*cL,ey,b4*cL,p.floor)<=room then
lo=cL
else
ez=cL
end
end
return b3*lo,b4*lo
end
function vb.advance(b,p)
local e1=OF.ball.step(b,vb.world(p))
if OF.util.is_host()and b==G then
a_[(b.step or 0)%HISTORY]={step=b.step,x=b.x,y=b.y,z=b.z}
end
return e1
end
vb.PACKET_HIT="vbhit"
function vb.receive_hit(data)
if type(data)~="table"or data.ofp~=vb.PACKET_HIT or not OF.util.is_host()then return false end
if type(data.t)~="string"then return false end
local _,dY=OF.util.asked_by(data)
if dY==nil then return false end
local was=al[dY]
local n=tonumber(numbers(data.t)[1])or-1
if was==nil or n>(tonumber(numbers(was)[1])or-1)then al[dY]=data.t end
return true
end
OF.gamemodes.hook("volleyball",HOOK_ON_PACKET_RECEIVE,function(data)vb.receive_hit(data)end)
function vb.seat_freed(aM)
if aM==nil then return false end
aF[aM]=nil
al[aM]=nil
return true
end
function vb.counter_floor(n)
local row=gPlayerSyncTable[0]
local own=row~=nil and tonumber(numbers(row[aE])[1])or nil
if own~=nil and own>n then return own end
return n
end
function vb.leaves(bf,why)
local _=why
if not OF.util.is_host()then return false end
local eA=bf~=nil and gNetworkPlayers[bf]or nil
if eA~=nil then vb.seat_freed(eA.globalIndex)end
return true
end
local function bQ()
if aq>0 and aK~=nil and not OF.util.is_host()then
aq=aq-1
OF.util.send_to_host({ofp=vb.PACKET_HIT,t=aK},true)
end
end
function vb.my_touch(m)
bQ()
if OF.util.asks(OF.football,"press_note")then OF.football.press_note(az,m)end
if ah>0 then ah=ah-1 return nil end
if not vb.in_room(0)or vb.held()then return nil end
local me=gNetworkPlayers[0]
local dZ=me~=nil and me.globalIndex or-1
local kind,e2,e3,e4,spin=vb.touch(m,G,az)
if kind==nil then return nil end
if kind~="dribble"then az.spent=true end
ah=kind=="dribble"and bN or cp
hits=vb.counter_floor(hits)+1
local aD=G.serial or 0
G.vx,G.vy,G.vz,G.spin=e2,e3,e4,spin
G.grounded=false
G.toucher,G.touchN,G.touchStep=dZ,hits,G.step or 0
vb.predict(G)
if OF.util.is_host()then
aG={gi=dZ,n=hits,step=G.step or 0,serialBefore=aD,
scoreBefore=gGlobalSyncTable[O],faultBefore=U}
G.serial=aD+1
vb.count_touch(dZ)
T()
return kind
end
local text=string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
hits,G.step or 0,aD,G.x,G.y,G.z,
G.vx*10,G.vy*10,G.vz*10,(G.spin or 0)*100)
local aV=vb.read_claim(text)
G.x,G.y,G.z=aV.x,aV.y,aV.z
G.vx,G.vy,G.vz,G.spin=aV.vx,aV.vy,aV.vz,aV.spin
OF.util.publish_row(0,aE,text)
aK,aq=text,vb.FEEL.claimCopies
OF.util.send_to_host({ofp=vb.PACKET_HIT,t=text})
vb.net.sent=vb.net.sent+1
aj={n=hits,serial=aD,untilFrame=frame+cq}
return kind
end
function vb.read_claim(text)
local parts=numbers(text)
local n=tonumber(parts[1])
if#parts<9 then return nil,n end
local bB={
step=tonumber(parts[2]),serial=tonumber(parts[3])or 0,
x=tonumber(parts[4])or 0,y=tonumber(parts[5])or 0,z=tonumber(parts[6])or 0,
vx=(tonumber(parts[7])or 0)/10,vy=(tonumber(parts[8])or 0)/10,
vz=(tonumber(parts[9])or 0)/10,
spin=math.max(-1,math.min(1,(tonumber(parts[10])or 0)/100)),
}
if bB.step==nil then return nil,n end
bB.step=math.floor(bB.step)
return bB,n
end
function vb.judge(e5,ab,body)
if vb.held()then return false,"held"end
if ab==nil then return false,"unreadable"end
for _,v in ipairs({ab.step,ab.x,ab.y,ab.z,ab.vx,ab.vy,ab.vz})do
if not OF.finite(v)then return false,"unreadable"end
end
local now=G.step or 0
local at=math.min(ab.step,now)
if at<aH then return false,"before the serve"end
if now-at>bV then return false,"too late"end
if G.toucher~=e5 and(ab.serial or 0)<(G.serial or 0)then
local t=aG
if not(t~=nil and(ab.serial or 0)==t.serialBefore and ab.step<t.step
and t.step-ab.step<=vb.FEEL.earliestWindow)then
return false,"after another touch"
end
end
local was=a_[at%HISTORY]
if was~=nil and was.step==at then
local dx,dy,dz=ab.x-was.x,ab.y-was.y,ab.z-was.z
if dx*dx+dy*dy+dz*dz>a3*a3 then
return false,"not where the ball was"
end
end
if body==nil or body.pos==nil then return false,"no body"end
local eB,eC=body.pos.x-ab.x,body.pos.z-ab.z
if eB*eB+eC*eC>a4*a4 then return false,"too far"end
return true
end
local ad=nil
function vb.take(gi,n,ay)
local now=G.step or 0
local dn,dp,dq=G.x,G.y,G.z
local at=math.min(ay.step,now)
local t=aG
if t~=nil and(ay.serial or 0)==t.serialBefore and t.gi~=gi and ay.step<t.step then
OF.util.publish(O,t.scoreBefore)
U=t.faultBefore
G.serial=t.serialBefore
aI,aT=t.gi,t.n
aX("displaced by an earlier touch")
end
aG={gi=gi,n=n,step=at,serialBefore=G.serial or 0,
scoreBefore=gGlobalSyncTable[O],faultBefore=U}
if ag~=nil and at<ag.step then ag=nil end
vb.net.accepted=vb.net.accepted+1
G.x,G.y,G.z=ay.x,ay.y,ay.z
G.vx,G.vy,G.vz,G.spin=ay.vx,ay.vy,ay.vz,ay.spin or 0
G.grounded=false
OF.ball.clamp(G,OF.ball.material(vb.MATERIAL).cap)
G.step=at
G.toucher,G.touchN,G.touchStep=gi,n,at
G.serial=(G.serial or 0)+1
vb.count_touch(gi)
local p=vb.pitch()
if p~=nil then
while(G.step or 0)<now do
local dr=vb.advance(G,p)
if dr.landed or dr.out or dr.rest then ad=dr end
end
end
vb.correct(dn,dp,dq)
T()
end
function vb.should_adopt(bo,cC,cD)
if aj==nil then return true end
local taken=bo.toucher==cC and bo.touchN>=aj.n
local refused=bo.refusedGI==cC and bo.refusedN>=aj.n
local a7=cD>=aj.untilFrame
local bH=taken or(bo.serial>aj.serial and bo.toucher~=cC)
or refused or vb.held()or a7
if bH then
if taken then
vb.net.taken=vb.net.taken+1
elseif refused or a7 then
if refused then vb.net.refusedMine=vb.net.refusedMine+1 end
if a7 and not refused then vb.net.timeouts=vb.net.timeouts+1 end
az.spent=false
az.since=999
ah=0
end
aj=nil
end
return bH
end
function vb.count_touch(e6)
if not OF.util.is_host()then return end
local d0=network_local_index_from_global~=nil and network_local_index_from_global(e6)or nil
local side=type(d0)=="number"and d0>=0 and OF.teams.of(d0)or nil
if side~="red"and side~="blue"then return end
local red,blue,serve,db,d1,aZ,aP=vb.score()
if aZ~=side then
aZ,aP=side,1
else
aP=aP+1
end
if aP>vb.TOUCHES_A_SIDE and not OF.gamemodes.option_is("touches","any")then
U=side
end
ai(red,blue,serve,db,d1,aZ,aP)
end
function vb.rally_over(ev,p)
if U~=nil then
local side=U
U=nil
return side=="red"and"blue"or"red","four touches"
end
local c=vb.court()
local dc=ev.landed or ev.rest or ev.out~=nil
or(G.grounded and G.y-vb.RADIUS<=p.floor+1)
if ev.wall and ev.plane~="net"and not ev.bodies then dc=true end
if not dc then return nil end
local eD=math.abs(G.x-p.centre.x)<=c.halfX+vb.RADIUS*0.5
local eE=math.abs(G.z-p.centre.z)<=c.halfZ+vb.RADIUS*0.5
if eD and eE and ev.out==nil then
local half=vb.half_of(G.x,p)
return half=="red"and"blue"or"red","down"
end
local _,_,serve,_,_,ci=vb.score()
local d2=ci or serve
return d2=="red"and"blue"or"red","out"
end
local function bt(side,why,p)
local red,blue,cU=vb.score()
if side=="red"then red=red+1 else blue=blue+1 end
if side~=cU then vb.rotate_server(side)end
local dd=OF.gamemodes.since_start()+vb.point_hold()+vb.SERVE_SECONDS
ai(red,blue,side,dd,true,nil,0,G.toucher or-1)
aa(p,side)
T()
local _=why
return red,blue
end
vb.point_for=bt
function vb.release()
if not OF.util.is_host()then return false end
local red,blue,serve,cj,d3=vb.score()
if not d3 or OF.gamemodes.since_start()<cj then return false end
ai(red,blue,serve,cj,false,nil,0)
G.vy=vb.SERVE_TOSS
aH=G.step or 0
aB=X
T()
return true
end
function vb.keep_side(m)
if m==nil or m.pos==nil then return false end
local p=vb.pitch()
if p==nil then return false end
local side=OF.teams.of(0)
if side~="red"and side~="blue"then return false end
local dir=a0(side)
local edge=p.centre.x+dir*vb.NET_GAP
if dir<0 and m.pos.x>edge then
m.pos.x=edge
if m.vel~=nil and m.vel.x>0 then m.vel.x=0 end
return true
elseif dir>0 and m.pos.x<edge then
m.pos.x=edge
if m.vel~=nil and m.vel.x<0 then m.vel.x=0 end
return true
end
return false
end
vb.SERVER_BEHIND=90
function vb.formation(p,side,count,bU)
local a1={}
if p==nil or count==nil or count<1 then return a1 end
local c=vb.court()
local dir=a0(side)
local rest=count
if bU then
local e7=vb.serve_spot(p,side)
a1[1]={x=e7+dir*vb.SERVER_BEHIND,z=p.centre.z,
faceX=p.centre.x,faceZ=p.centre.z,server=true}
rest=count-1
end
if rest<1 then return a1 end
local rows=rest<=3 and 1 or(rest<=8 and 2 or 3)
local de=math.ceil(rest/rows)
local bI=0
local depth=bU and 0.8 or 1
for row=1,rows do
local cM=math.min(de,rest-bI)
local x=p.centre.x+dir*c.halfX*depth*(row-0.5)/rows
for j=1,cM do
local z=p.centre.z-c.halfZ*0.8+(2*c.halfZ*0.8)*(j-0.5)/cM
a1[#a1+1]={x=x,z=z,faceX=p.centre.x,faceZ=z}
bI=bI+1
end
end
return a1
end
function vb.serving_side()
local _,_,serve=vb.score()
if serve~="red"and serve~="blue"then return"red"end
return serve
end
local function aW(side)
local order={}
local server=vb.server_of(side)
local bu=false
for _,entry in ipairs(OF.gamemodes.participants())do
if entry.np~=nil and OF.teams.of(entry.localIndex)==side then
if entry.np.globalIndex==server then bu=true
else order[#order+1]=entry.np.globalIndex end
end
end
table.sort(order)
if bu then table.insert(order,1,server)end
return order
end
function vb.slot_for(bg)
local p=vb.pitch()
if p==nil then return nil end
local side=OF.teams.of(bg)
if side~="red"and side~="blue"then return nil end
local eF=gNetworkPlayers[bg]
if eF==nil then return nil end
local place,count=OF.gamemodes.muster_slot(eF.globalIndex,aW(side))
if place==nil then return nil end
return vb.formation(p,side,count,vb.serving_side()==side)[place],p
end
local mode={
key="volleyball",
name="Volleyball",
blurb="two sides, a net, and the ball must never land on your side",
blurbTeams="two sides, a net, and the ball must never land on your side",
aims={[N]="Keep it off your floor - three touches, then over the net."},
how="Two sides, a net across The Sand Court, one big ball.\n"
.."It must not touch the floor on your side - their point.\n"
.."Three touches a side, then over the net (Touches a side).\n"
.."Punch or run into it to bump it; a jump kick volleys it.\n"
.."Ground pound over it to spike it down into their half.\n"
.."Hit it out and the point is theirs. The winner serves.\n"
.."First side to the target wins; then the clock.",
minPlayers=2,
sidesFrom=2,
maps={"the_stadium2"},
room={rules={interactions=PLAYER_INTERACTIONS_SOLID or 1}},
music=SEQ_LEVEL_WATER,
defaultLimit=300,
teams="always",
symmetric=true,
contract={
syncKeys={"ofM_VbAt","ofM_VbBall","ofM_VbScore","ofM_VbTarget"},
late="play",
leaves=function(b5,why)return vb.leaves(b5,why)end,
death="fake",
respawn="own",
emotes="wheel",
victory="stand",
endStats={"Touches"},
teamScore=true,
controls={
{button="B",text="Bump it up"},
{button="A",text="Then B: a high volley"},
{button="Z",text="In the air over it: spike"},
{button="Stick",text="No button: run into it to set"},
{button="L",text="Ball cam on / off"},
},
rules="Two sides, a net across The Sand Court, one big ball: it must never touch the floor on your "
.."side. Three touches a side, then over the net; hit it out and the point is theirs. First side "
.."to the target wins; then the clock.",
},
target={name="points to win",
asks="How many points win the round",
default=vb.TARGET,
min=3,max=30,step=1},
pointBanner="POINT",
options={
{key="court",name="Court size",
help="how big the court is",
choices={
{key="auto",name="for the lobby",
help="normal up to 10 players, big from 11"},
{key="ordinary",name="normal",help="the usual court"},
{key="big",name="big",help="a third wider each way"},
}},
{key="bytwo",name="Win by two",
help="whether the winner must also be two points ahead",
choices={
{key="no",name="no",help="first to the target wins"},
{key="yes",name="yes",help="keep playing until a side is two ahead"},
}},
{key="touches",name="Touches a side",
help="how often a side may touch it before it goes over",
choices={
{key="three",name="three",help="as volleyball is played"},
{key="any",name="as many as you like",
help="only the floor counts"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the deciding point, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
function mode.may_attack(d4,eG)
return false
end
function mode.terms()
return OF.lang.fill("first to @ points, @",
tostring(OF.gamemodes.target_for and OF.gamemodes.target_for(mode.key)or vb.TARGET),
OF.gamemodes.option_showing(mode.key,"touches")=="any"
and"any number of touches"or"three touches a side")
end
function vb.settle_court(count)
local pick=(count or 0)>=vb.COURT_BIG_FROM and"big"or"ordinary"
return OF.gamemodes.settle_option("court",pick)
end
function mode.setup(players,cV)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,N)
end
vb.settle_court(#players)
OF.util.publish(aS,cV.target or vb.TARGET)
vb.firstServe=vb.firstServe=="red"and"blue"or"red"
vb.deal_servers()
ai(0,0,vb.firstServe,0,true,nil,0,-1)
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
local place=OF.util.asks(OF.arena,"find")and OF.arena.find(vb.ROOM.key)or nil
if here==nil or place==nil or place.level~=here.level
or(place.area or 1)~=(here.area or 1)then
ax=true
return
end
ax=false
OF.util.publish(ba,string.format("%.0f %.0f",here.level,here.area or 1))
local p=vb.pitch()
if p~=nil then
ai(0,0,vb.firstServe,OF.gamemodes.since_start()+vb.SERVE_SECONDS,true,nil,0,-1)
aa(p,vb.firstServe)
T()
end
end
function mode.late_join(dt)
return N
end
local function ck()
aF={}
if not OF.util.is_host()then return end
for index=1,MAX_PLAYERS-1 do
local d5=gNetworkPlayers[index]
local row=gPlayerSyncTable[index]
if d5~=nil and d5.connected and row~=nil and OF.groups.same(index)then
local n=tonumber(numbers(row[aE])[1])
if n~=nil then aF[d5.globalIndex]=n end
end
end
end
function mode.on_start()
if OF.util.asks(OF.ball,"cam_round_start")then OF.ball.cam_round_start()end
ao,aj,frame,X,ah=nil,nil,0,0,0
aO,ag,aG,aq,aK,al=-1,nil,nil,0,nil,{}
az={}
a_,aH,aI,aT={},0,-1,0
U,ad,ak=nil,nil,false
aA=nil
bb={speed=0,held=nil}
ap={x=0,y=0,z=0}
G=OF.ball.new(0,0,0,vb.RADIUS)
G.serial,G.toucher,G.touchN=0,-1,0
ck()
local p=vb.pitch()
if p~=nil then aa(p,vb.serving_side())end
aJ=false
end
function mode.cleanup()
OF.ball.cam_release()
vb.hide_all()
aF,ao,aj,a_={},nil,nil,{}
aO=-1
if OF.util.is_host()then
OF.util.publish(av,nil)
OF.util.publish(O,nil)
OF.util.publish(ba,nil)
OF.util.publish(aS,nil)
end
OF.util.publish_row(0,aE,"")
end
function mode.update()
local red,blue,_,cl=vb.score()
if aA~=cl then
if aA~=nil and((red or 0)+(blue or 0))>0 then vb.line_up()end
aA=cl
vb.face_the_net()
end
local m=gMarioStates[0]
if vb.in_room(0)and OF.gamemodes.can_play(0)then
vb.keep_side(m)
vb.my_touch(m)
if not az.spent and(az.since or 999)>=OF.football.FEEL.bodyIgnore
and OF.util.asks(OF.football,"keep_out")then
OF.football.keep_out(m,G)
end
elseif ah>0 then
ah=ah-1
end
end
function vb.serve_order(side,red,blue)
local order=aW(side)
local n=#order
local seed=(OF.gamemodes.round_seed()%9973)*31+(red or 0)*977+(blue or 0)*131
+(side=="blue"and 7 or 3)
local b6=(seed%2147483646)+1
for i=n,2,-1 do
b6=(b6*48271)%2147483647
local j=1+(b6%i)
order[i],order[j]=order[j],order[i]
end
return order
end
function vb.serve_slot(bh)
local p=vb.pitch()
if p==nil then return nil end
local side=OF.teams.of(bh)
if side~="red"and side~="blue"then return nil end
local eH=gNetworkPlayers[bh]
if eH==nil then return nil end
local red,blue=vb.score()
local place,count=OF.gamemodes.muster_slot(eH.globalIndex,vb.serve_order(side,red,blue))
if place==nil then return nil end
return vb.formation(p,side,count,vb.serving_side()==side)[place],p
end
function vb.line_up()
if not vb.in_room(0)or not OF.gamemodes.can_play(0)then return false end
if OF.gamemodes.role(0)~=N then return false end
local cE,p=vb.serve_slot(0)
local m=gMarioStates[0]
if cE==nil or m==nil or m.pos==nil then return false end
if not OF.util.asks(OF.doorways,"put_at")then return false end
OF.doorways.put_at(m,cE.x,p.floor,cE.z)
m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
OF.util.camera_behind_soon()
return true
end
function vb.face_the_net()
local m=gMarioStates[0]
local p=vb.pitch()
if m==nil or m.faceAngle==nil or p==nil or not vb.in_room(0)then return false end
if atan2s~=nil then
local yaw=atan2s(0,p.centre.x-m.pos.x)
m.faceAngle.y=yaw
m.intendedYaw=yaw
end
return true
end
function vb.hear_guests()
local bC={}
for _,entry in ipairs(OF.gamemodes.with_role(N))do
local li=entry.localIndex
local d6=gNetworkPlayers[li]
if li~=0 and d6~=nil and d6.connected then
local row=gPlayerSyncTable[li]
local du=d6.globalIndex
local text=row~=nil and row[aE]or nil
local bJ=al[du]
if bJ~=nil then
local pn=tonumber(numbers(bJ)[1])or-1
if pn>(tonumber(numbers(text)[1])or-1)then text=bJ end
end
local b7,n=vb.read_claim(text)
local cF=aF[du]
if n~=nil and(cF==nil or n>cF or n<cF-1000)then
aF[du]=n
bC[#bC+1]={li=li,gi=du,n=n,claim=b7,
at=b7~=nil and b7.step or-1,draw=OF.secret.private_roll()}
end
end
end
table.sort(bC,function(a,c)
if a.at~=c.at then return a.at<c.at end
if a.draw~=c.draw then return a.draw<c.draw end
return a.gi<c.gi
end)
for _,touch in ipairs(bC)do
local ok,why=false,"not playing"
if OF.gamemodes.can_play(touch.li)and vb.in_room(touch.li)then
ok,why=vb.judge(touch.gi,touch.claim,gMarioStates[touch.li])
end
if ok then
vb.take(touch.gi,touch.n,touch.claim)
else
aX(why)
aI,aT=touch.gi,touch.n
ak=true
end
end
end
function vb.grace_frames()
local bp=0
for _,entry in ipairs(OF.gamemodes.with_role(N))do
local d7=gNetworkPlayers[entry.localIndex]
if entry.localIndex~=0 and d7~=nil and d7.connected then
bp=math.max(bp,tonumber(d7.ping)or 0)
end
end
local frames=math.floor(bp/1000*30/2)+4
return math.max(vb.FEEL.graceLeast,math.min(vb.FEEL.graceMost,frames))
end
function mode.host_update()
if ax then
ax=false
local name,tried=nil,nil
if OF.util.asks(OF.arena,"missing_level")then
name,tried=OF.arena.missing_level(vb.ROOM.key)
end
if name~=nil then
OF.gamemodes.abandon("Volleyball needs @: no @ here.",
name,tried)
else
OF.gamemodes.abandon("Volleyball needs The Sand Court, and this map is not it.")
end
return
end
local p=vb.pitch()
if p==nil then return end
X=X+1
vb.release()
vb.hear_guests()
local red,blue,serve,_,d8=vb.score()
if d8 then
aa(p,serve)
if X%15==0 then T()end
return
end
local S=vb.FEEL.serve
if aB~=nil and(G.toucher or-1)<0 and X-aB>S.stallSeconds*30 then
aB=nil
local dir=serve=="blue"and-1 or 1
local lx,ly=vb.over_line(G,dir,0,0,S.lobVy,p,false,S.lobPast-200,S.lobPast+200,3)
if lx~=nil then
G.vx,G.vy,G.vz,G.grounded=lx,ly,0,false
ak=true
end
end
local dv=vb.advance(G,p)
if ad~=nil then
for k,v in pairs(ad)do if dv[k]==nil then dv[k]=v end end
ad=nil
end
if dv.bodies then ak=true end
local aQ,why=vb.rally_over(dv,p)
if aQ~=nil and why~="four touches"and ag==nil then
ag={winner=aQ,why=why,step=G.step or 0,untilFrame=X+vb.grace_frames()}
aQ=nil
end
if ag~=nil then
if X<ag.untilFrame then
G.vx,G.vy,G.vz=0,0,0
return
end
aQ,why,ag=ag.winner,ag.why,nil
end
if aQ~=nil then
red,blue=bt(aQ,why,p)
if vb.decided(red,blue)then
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
return
end
if ak or X%vb.FEEL.reliableEvery==0 then
ak=false
T()
elseif X%vb.FEEL.streamEvery==0 then
T(true)
end
end
function vb.decided(red,blue)
local target=am()
if red<target and blue<target then return false end
if OF.gamemodes.option_is("bytwo","yes")then
return math.abs(red-blue)>=2
end
return true
end
function mode.overtime()
local red,blue=vb.score()
return red==blue
end
function mode.still_winnable()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
function mode.on_timeout()
local red,blue=vb.score()
if red==blue then
OF.gamemodes.finish("Time - a draw at @ each.",nil,red)
return
end
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
vb.pointTally={}
function mode.standing(bi)
local side=OF.teams.of(bi)
if side~="red"and side~="blue"then return nil end
local red,blue=vb.score()
OF.gamemodes.tally_goals(vb.pointTally,red+blue,tonumber(numbers(gGlobalSyncTable[O])[8]))
return OF.gamemodes.tally_own(vb.pointTally,bi)
end
function mode.replayDecider()
local d9=tonumber(numbers(gGlobalSyncTable[O])[8])
if d9==nil or d9<0 then return nil end
local ea=network_local_index_from_global(d9)
if type(ea)~="number"or ea<0 then return nil end
return ea
end
function mode.side_place(side)
local p,level,area=vb.pitch()
if p==nil then return nil end
local c=vb.court()
return{x=p.centre.x+a0(side)*c.halfX*0.5,y=p.floor,z=p.centre.z,
level=level,area=area}
end
function mode.side_slot(side,place,count)
local p=vb.pitch()
if p==nil or(side~="red"and side~="blue")then return nil end
local eI=gNetworkPlayers[0]
local own,bK=nil,nil
if eI~=nil then own,bK=OF.gamemodes.muster_slot(eI.globalIndex,aW(side))end
if own~=nil then place,count=own,bK end
local bL=vb.formation(p,side,count,vb.serving_side()==side)[place]
if bL==nil then return nil end
return{x=bL.x,y=p.floor,z=bL.z,faceX=bL.faceX,faceZ=bL.faceZ}
end
function mode.death_place()
local cG,p=vb.slot_for(0)
if cG==nil then return nil end
local _,level,area=vb.pitch()
return{x=cG.x,y=p.floor,z=cG.z,level=level,area=area}
end
local a8="of_pitch_line_geo"
pcall(function()OF.ball.resolve_at_load({a8})end)
local J=100
local b8=30
local a5=10
local bM=nil
local function b9()
if bM~=nil then return bM end
if not OF.util.optional("mod_file_exists",false,"actors/"..a8..".bin")then
return nil
end
local id=OF.util.optional("smlua_model_util_get_id",nil,a8)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
bM=id
return id
end
function vb.pieces(p,id)
local list={}
if p==nil or id==nil then return list end
if p.dress~=nil and OF.util.asks(OF.venues,"dressed")and OF.venues.dressed(p.dress.."ordinary")then return list end
local c=vb.court()
local cx,cz,y=p.centre.x,p.centre.z,p.floor+2
local w=b8
local function piece(name,x,py,z,e8,e9,fa,dw,yaw,eb)
list[#list+1]={name=name,model=id,x=x,y=py,z=z,
sx=e8,sy=e9,sz=fa,pitch=dw or 0,yaw=yaw or 0,roll=eb or 0}
end
piece("vbSideN",cx,y,cz-c.halfZ,c.halfX*2/J,1,w/J)
piece("vbSideS",cx,y,cz+c.halfZ,c.halfX*2/J,1,w/J)
piece("vbBackW",cx-c.halfX,y,cz,w/J,1,c.halfZ*2/J)
piece("vbBackE",cx+c.halfX,y,cz,w/J,1,c.halfZ*2/J)
piece("vbMid",cx,y,cz,w/J,1,c.halfZ*2/J)
local a2=c.halfZ+vb.NET_PAST
local h=vb.NET_HEIGHT
piece("vbTape",cx,p.floor+h-20,cz,40/J,1,a2*2/J,0,0,0x4000)
piece("vbCordLow",cx,p.floor+h*0.35,cz,12/J,1,a2*2/J,0,0,0x4000)
piece("vbCordMid",cx,p.floor+h*0.67,cz,12/J,1,a2*2/J,0,0,0x4000)
for _,e in ipairs({-1,1})do
piece("vbPost"..(e<0 and"N"or"S"),cx,p.floor+h/2,cz+e*a2,
w*2/J,1,h/J,0x4000,0x4000,0)
end
for i=1,a5 do
local z=cz-a2+2*a2*i/(a5+1)
piece("vbString"..i,cx,p.floor+h*0.35+h*0.33,z,
10/J,1,h*0.65/J,0x4000,0x4000,0)
end
return list
end
local bj={}
local function bR(bD)
local names=bj[bD]
if names==nil then
names={all={},by={},default=bD.."ordinary"}
for name,cN in pairs(vb.COURTS)do
names.by[cN]=bD..name
names.all[#names.all+1]=names.by[cN]
end
table.sort(names.all)
bj[bD]=names
end
return names
end
function vb.dress_gate(p)
local cO=p~=nil and p.dress or nil
if cO==nil then return 0 end
local names=bR(cO)
if not OF.util.asks(OF.venues,"dressed")or not OF.venues.dressed(names.default)then return 0 end
return OF.venues.dress_gate(names.by[vb.court()],names.all)
end
local drawn={}
function vb.hide_all()
for name in pairs(drawn)do OF.gamemodes.hide_token(name)end
drawn={}
if OF.util.asks(OF.venues,"dress_release")then OF.venues.dress_release()end
OF.ball.hide("vbBall")
end
local function place(piece)
local token=OF.gamemodes.show_token(piece.name,piece.model,
{x=piece.x,y=piece.y,z=piece.z})
if token==nil then return nil end
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=
piece.pitch,piece.yaw,piece.roll
OF.util.optional("obj_scale_xyz",nil,token,piece.sx,piece.sy,piece.sz)
drawn[piece.name]=true
return token
end
function vb.correct(dA,dB,dC)
ap.x=ap.x+dA-G.x
ap.y=ap.y+dB-G.y
ap.z=ap.z+dC-G.z
end
function vb.drawn()
local o=ap
local df,keep=vb.FEEL.snapPast,vb.FEEL.easeKeep
if o.x*o.x+o.y*o.y+o.z*o.z>df*df then o.x,o.y,o.z=0,0,0 end
local at={x=G.x+o.x,y=G.y+o.y,z=G.z+o.z}
o.x,o.y,o.z=o.x*keep,o.y*keep,o.z*keep
if math.abs(o.x)+math.abs(o.y)+math.abs(o.z)<0.5 then o.x,o.y,o.z=0,0,0 end
return at
end
vb.SEQ_RESTART=1000
function vb.wire_is_newer(n,ca)
n,ca=tonumber(n)or 0,tonumber(ca)or-1
if n>ca then return true end
return ca-n>=vb.SEQ_RESTART
end
function vb.follow_the_wire()
local aN=gGlobalSyncTable[av]
local a9=OF.util.asks(OF.gamemodes,"stream_read")and OF.gamemodes.stream_read(av)or nil
if a9~=nil and(aN==nil
or(tonumber(numbers(a9)[1])or 0)>(tonumber(numbers(aN)[1])or 0))then
aN=a9
end
if aN==nil or aN==ao then return false end
local read=adopt(aN,{})
if read==nil then
ao=aN
return false
end
if not vb.wire_is_newer(read.seq,aO)then
ao=aN
return false
end
local me=gNetworkPlayers[0]
if not vb.should_adopt(read,me~=nil and me.globalIndex or-1,frame)then return false end
ao=aN
aO=read.seq
local dD,dE,dF=G.x,G.y,G.z
adopt(aN)
vb.correct(dD,dE,dF)
return true
end
local function aR(token)
local played=nil
local speed=math.sqrt(G.vx*G.vx+G.vy*G.vy+G.vz*G.vz)
if speed>=30 and speed-bb.speed>=15 then
played=OF.gamemodes.round_sound_throttled("vbhit",6,SOUND_ACTION_BOUNCE_OFF_OBJECT,token)
end
bb.speed=speed
local dg=vb.held()
if dg then
local _,_,_,dh=vb.score()
local left=math.max(0,dh-OF.gamemodes.since_start())
if left<=vb.SERVE_SECONDS+0.1 then OF.gamemodes.tick_down(math.ceil(left-0.1))end
elseif bb.held==true then
played=OF.gamemodes.round_sound(OF.sounds.SHOT)or played
end
bb.held=dg
return played
end
vb.hear_the_court=aR
function mode.scenery()
OF.gamemodes.hear_sides(vb.score())
local p=vb.pitch()
if p==nil or not vb.in_room(0)or not OF.util.round_screen()then
vb.hide_all()
OF.ball.cam_release()
return
end
vb.ball_cam()
vb.point_cam()
frame=frame+1
if gGlobalSyncTable[ba]==nil then
aa(p,vb.serving_side())
elseif not OF.util.is_host()then
vb.follow_the_wire()
local _,_,serve,_,ec=vb.score()
if ec then
aa(p,serve)
elseif OF.gamemodes.state()==OF.gamemodes.ACTIVE then
vb.advance(G,p)
end
end
vb.dress_gate(p)
for _,piece in ipairs(vb.pieces(p,b9()))do place(piece)end
local token=OF.ball.draw("vbBall",G,vb.drawn(),"beach")
aR(token)
end
mode.replayBall="vbBall"
function vb.point_hold()
local R=OF.replay
if not OF.util.asks(R,"point_hold")then return 0 end
return R.point_hold()
end
function vb.point_cam()
local R=OF.replay
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
vb.pointsSeen=nil
return false
end
local red,blue=vb.score()
local total=red+blue
local was=vb.pointsSeen
vb.pointsSeen=total
if was==nil or total<=was then return false end
if not OF.util.asks(R,"start_point")then return false end
local _,_,_,cm=vb.score()
return R.start_point(mode.replayDecider(),"vbBall",nil,cm-vb.SERVE_SECONDS,cm)==true
end
function mode.winnerShot()
return mode.replayDecider()
end
function vb.ball_cam()
local m=gMarioStates[0]
local live=OF.gamemodes.state()==OF.gamemodes.ACTIVE
or OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
if not live or OF.gamemodes.role(0)~=N or not OF.util.can_play(0)then
return OF.ball.cam_release()and false
end
return OF.ball.cam_drive(m,G.x,G.y,G.z,vb.cam_shot)
end
vb.CAM={back=1050,up=560,lift=0.3,liftMost=600,toCentre=0.3,
lookBall=0.55,lookAhead=350,lookUp=0.45,lookUpMost=650}
function vb.cam_shot(mx,my,mz,fc,by,fd)
local p=vb.pitch()or vb.ROOM
local side=OF.teams.of(0)
local dir=side=="blue"and-1 or(side=="red"and 1 or(mx<p.centre.x and 1 or-1))
local C=vb.CAM
local floor=p.floor or 0
local high=math.max(0,(by or floor)-floor)
local fe=mx-dir*C.back
local py=math.max(my,floor)+C.up+math.min(C.liftMost,high*C.lift)
local ff=mx+((fc or mx)-mx)*C.lookBall+dir*C.lookAhead
local fy=floor+140+math.min(C.lookUpMost,high*C.lookUp)
local fz=mz+((fd or mz)-mz)*C.lookBall+(p.centre.z-mz)*C.toCentre
local pz=fz
local yaw=dir>0 and 0x4000 or 0xC000
return fe,py,pz,ff,fy,fz,yaw,true
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)==N and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
OF.ball.cam_input(m)
end
end
function vb.controls_lines()
return{
OF.lang.t("B - bump it up"),
OF.lang.t("A then B - a high volley"),
OF.lang.t("Z in the air over it - spike"),
OF.lang.t("No button: run into it to set"),
OF.ball.cam_on()and OF.lang.t("L - ball cam off")or OF.lang.t("L - ball cam on"),
}
end
function vb.draw_controls()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=N then return false end
if not OF.util.can_play(0)or not vb.in_room(0)then return false end
return OF.util.legend(vb.controls_lines())==true
end
local ae={}
function vb.under_line()
local _,_,serve,di,ed,bw,cW=vb.score()
local mine=OF.teams.of(0)
if ed then
ae.id,ae.prio,ae.tone="serve",60,serve
ae.text=serve==mine and OF.lang.t("Your serve")or OF.lang.t("Serve")
ae.figure=math.max(1,math.ceil(math.max(0,di-OF.gamemodes.since_start())-0.1))
return ae
end
if bw~=nil and bw==mine and not OF.gamemodes.option_is("touches","any")then
ae.id,ae.prio,ae.tone="touches",50,mine
ae.text=OF.lang.t("Touches")
ae.figure=tostring(cW).."/"..tostring(vb.TOUCHES_A_SIDE)
return ae
end
return nil
end
vb.SHADOW_LEAST,vb.SHADOW_MOST=70,240
function vb.draw_shadow()
local p=vb.pitch()
if p==nil or not vb.in_room(0)or G==nil or G.x==nil then return nil end
local up=(G.y or p.floor)-p.floor
if up<0 then return nil end
local cn=math.min(vb.SHADOW_MOST,vb.SHADOW_LEAST+up*0.12)
local r,g,b=255,230,120
local ee=G.toucher~=nil and G.toucher>=0
and network_local_index_from_global~=nil
and network_local_index_from_global(G.toucher)or nil
if type(ee)=="number"and ee>=0 then
local side=OF.teams.of(ee)
if side=="red"or side=="blue"then r,g,b=OF.football.side_rgb(side)end
end
OF.util.zone_ring({x=G.x,y=p.floor+4,z=G.z},cn,24,3,r,g,b,210)
return cn
end
function vb.draw_landing()
local p=vb.pitch()
local at=vb.landing
if p==nil or at==nil or not vb.in_room(0)or vb.held()then return nil end
if(G.vy or 0)>=0 and(G.y or 0)-p.floor<vb.RADIUS*2 then return nil end
local side=vb.half_of(at.x,p)
local r,g,b=OF.football.side_rgb(side)
local left=math.max(0,(at.frames or 0)-((G.step or 0)-(at.fromStep or G.step or 0)))
local co=vb.RADIUS+math.min(vb.FEEL.landRingMost,left*vb.FEEL.landRingPerFrame)
OF.util.zone_ring({x=at.x,y=p.floor+6,z=at.z},co,24,3,r,g,b,230)
local best,cP=nil,math.huge
for _,entry in ipairs(OF.gamemodes.with_role(N))do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and OF.teams.of(entry.localIndex)==side and vb.in_room(entry.localIndex)then
local d=(m.pos.x-at.x)^2+(m.pos.z-at.z)^2
if d<cP then best,cP=m,d end
end
end
if best~=nil then
OF.util.zone_ring({x=best.pos.x,y=best.pos.y+4,z=best.pos.z},vb.FEEL.yoursRing,16,3,
r,g,b,255)
end
return co
end
vb.HALF_WIDTH=5
function vb.draw_halves(now)
local p=vb.pitch()
if p==nil or not vb.in_room(0)or not OF.util.round_screen()then return 0 end
local c=vb.court()
local H=OF.hud
local eJ,eK,y=p.centre.x,p.centre.z,(p.floor or 0)+4
local dG=0.75+0.25*math.sin((now or 0)*0.12)
local drawn=0
for _,side in ipairs({"red","blue"})do
local dir=side=="red"and-1 or 1
local r,g,b=255,75,62
if H~=nil and OF.util.asks(H,"colour")then r,g,b=H.colour(side)end
local a=math.floor(220*dG)
local x0,x1=eJ+dir*30,eJ+dir*c.halfX
local z0,z1=eK-c.halfZ,eK+c.halfZ
local L=OF.util.world_line
L({x=x0,y=y,z=z0},{x=x1,y=y,z=z0},vb.HALF_WIDTH,r,g,b,a)
L({x=x0,y=y,z=z1},{x=x1,y=y,z=z1},vb.HALF_WIDTH,r,g,b,a)
L({x=x1,y=y,z=z0},{x=x1,y=y,z=z1},vb.HALF_WIDTH+2,r,g,b,a)
L({x=x0,y=y,z=z0},{x=x0,y=y,z=z1},vb.HALF_WIDTH-1,r,g,b,math.floor(a*0.7))
drawn=drawn+1
end
return drawn
end
function mode.hud()
vb.draw_halves(OF.util.optional("get_global_timer",0))
vb.draw_controls()
vb.draw_shadow()
vb.draw_landing()
local dH=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local red,blue=vb.score()
local line=vb.under_line()
if line~=nil then dH(line.id,line.text,line)end
local target=am()
if OF.gamemodes.option_is("bytwo","yes")and red==blue and red>=target-1 and red>0 then
if not aJ and OF.util.asks(OF.hud,"banner")then
aJ=true
OF.hud.banner("overtime",OF.lang.t("DEUCE"),OF.lang.t("Two ahead wins"))
end
elseif red~=blue then
aJ=false
end
end
function mode.targets(eM)
if vb.pitch()==nil then return nil end
return{{id="ball",pos={x=G.x,y=G.y,z=G.z},label="Ball",
tone="target",priority=80,compass="offscreen"}}
end
function vb.press_memo()return az end
function vb.set_pending_for_suite(p)aj=p end
function vb.set_seen_for_suite(n)aO,ao=n,nil end
function vb.forget_for_suite()
U,ad=nil,nil
end
vb.mode=mode
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)
local red,blue=vb.score()
return key=="red"and red or blue
end,am())
end
mode.target_now=am
function mode.controls_lines()
return vb.controls_lines()
end
function mode.end_stat(key,cb)
if key~="Touches"then return nil end
local row=gPlayerSyncTable[cb]
return row~=nil and tonumber(numbers(row[aE])[1])or 0
end
OF.gamemodes.register(mode)
