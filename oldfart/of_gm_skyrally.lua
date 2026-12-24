OF=OF or{}
local G={}
OF.gm_skyrally=G
local K={
ROLE="flying",ROLE_HOME="home",
HOVER=300,
BODY_PAD=40,
BODY_UP=45,
LATE_HOLD=30,
MOVE_BONUS=10,
COMBO_STEP=5,COMBO_MOST=40,
BOX_PAD=5000,
WORLD=16500,
HOME_TURN=0x180,
RING_MODEL_R=150,
RING_SPIN=0x60,
FLASH=12,
CARPET_CLIP="of_fg_carpet_sit",
}
G.K=K
G.TIERS={{800,10},{600,20},{450,30},{320,50},{0,80}}
G.SCALES={normal=1.0,big=1.4,small=0.75}
G.TIMES={["180"]=180,["120"]=120,["240"]=240,["300"]=300,["480"]=480,["600"]=600}
G.COURSES={}
G.COURSES.sunspire={}
G.COURSES.sunspire.START={x=0,y=6000,z=-15500,heading=0,gap=380}
G.COURSES.sunspire.GOAL={x=12000,y=5200,z=8500,yaw=188,r=1000}
G.COURSES.sunspire.RINGS={
{n=1,x=0,y=6500,z=-12000,yaw=28,r=900,move="none",amp=0,per=0,ph=0},
{n=2,x=3500,y=7000,z=-9000,yaw=58,r=900,move="none",amp=0,per=0,ph=0},
{n=3,x=8000,y=7600,z=-7000,yaw=58,r=850,move="none",amp=0,per=0,ph=0},
{n=4,x=11500,y=8300,z=-4000,yaw=23,r=800,move="ud",amp=450,per=6.0,ph=0.0},
{n=5,x=11000,y=9000,z=0,yaw=330,r=760,move="none",amp=0,per=0,ph=0},
{n=6,x=7500,y=9600,z=3000,yaw=297,r=720,move="lr",amp=500,per=5.0,ph=0.25},
{n=7,x=3000,y=10200,z=4000,yaw=270,r=680,move="none",amp=0,per=0,ph=0},
{n=8,x=-2000,y=10800,z=3000,yaw=259,r=640,move="ud",amp=500,per=5.5,ph=0.5},
{n=9,x=-7000,y=11200,z=2000,yaw=279,r=600,move="none",amp=0,per=0,ph=0},
{n=10,x=-11000,y=10800,z=4500,yaw=322,r=560,move="lr",amp=550,per=4.5,ph=0.0},
{n=11,x=-12000,y=10000,z=8500,yaw=16,r=520,move="none",amp=0,per=0,ph=0},
{n=12,x=-9000,y=9000,z=11500,yaw=62,r=480,move="ud",amp=450,per=4.0,ph=0.75},
{n=13,x=-4500,y=8000,z=12500,yaw=93,r=450,move="none",amp=0,per=0,ph=0},
{n=14,x=0,y=7200,z=11000,yaw=93,r=420,move="lr",amp=500,per=4.0,ph=0.5},
{n=15,x=4000,y=6600,z=12000,yaw=72,r=390,move="none",amp=0,per=0,ph=0},
{n=16,x=7500,y=6000,z=13500,yaw=69,r=360,move="ud",amp=400,per=3.5,ph=0.25},
{n=17,x=10500,y=5600,z=14500,yaw=107,r=330,move="none",amp=0,per=0,ph=0},
{n=18,x=12500,y=5400,z=12000,yaw=166,r=300,move="lr",amp=450,per=3.5,ph=0.0},
}
G.COURSES.starwake={}
G.COURSES.starwake.START={x=0,y=4700,z=-16300,heading=0,gap=380}
G.COURSES.starwake.GOAL={x=0,y=5000,z=14400,yaw=0,r=1000}
G.COURSES.starwake.RINGS={
{n=1,x=0,y=5000,z=-13500,yaw=0,r=900,move="none",amp=0,per=0,ph=0},
{n=2,x=-3031,y=6750,z=-11950,yaw=316,r=900,move="none",amp=0,per=0,ph=0},
{n=3,x=-3031,y=10250,z=-10400,yaw=0,r=850,move="lr",amp=450,per=5.0,ph=0.0},
{n=4,x=0,y=12000,z=-8850,yaw=76,r=800,move="none",amp=0,per=0,ph=0},
{n=5,x=3031,y=10250,z=-7300,yaw=76,r=760,move="ud",amp=500,per=6.0,ph=0.5},
{n=6,x=3031,y=6750,z=-5750,yaw=0,r=720,move="none",amp=0,per=0,ph=0},
{n=7,x=0,y=5000,z=-4200,yaw=284,r=680,move="lr",amp=500,per=5.0,ph=0.25},
{n=8,x=-3031,y=6750,z=-2650,yaw=316,r=640,move="none",amp=0,per=0,ph=0},
{n=9,x=-3031,y=10250,z=-1100,yaw=0,r=600,move="ud",amp=450,per=4.5,ph=0.0},
{n=10,x=0,y=12000,z=450,yaw=76,r=560,move="none",amp=0,per=0,ph=0},
{n=11,x=3031,y=10250,z=2000,yaw=76,r=520,move="lr",amp=550,per=4.5,ph=0.75},
{n=12,x=3031,y=6750,z=3550,yaw=0,r=480,move="none",amp=0,per=0,ph=0},
{n=13,x=0,y=5000,z=5100,yaw=284,r=450,move="ud",amp=500,per=4.0,ph=0.5},
{n=14,x=-3031,y=6750,z=6650,yaw=316,r=420,move="none",amp=0,per=0,ph=0},
{n=15,x=-3031,y=10250,z=8200,yaw=0,r=390,move="ud",amp=600,per=4.0,ph=0.0},
{n=16,x=0,y=12000,z=9750,yaw=76,r=360,move="none",amp=0,per=0,ph=0},
{n=17,x=3031,y=10250,z=11300,yaw=76,r=330,move="lr",amp=500,per=3.5,ph=0.5},
{n=18,x=3031,y=6750,z=12850,yaw=0,r=300,move="none",amp=0,per=0,ph=0},
}
local function ak(v,a,b)if v<a then return a elseif v>b then return b end return v end
local function al(v)return((math.floor(v)+0x8000)&0xFFFF)-0x8000 end
local function U()return OF.util.optional("get_global_timer",0)or 0 end
local function sky()return OF.sky end
local function aF(a)return a*math.pi/0x8000 end
local function a1(bg,yaw)
local p,y=aF(bg),aF(yaw)
return math.sin(y)*math.cos(p),math.sin(p),math.cos(y)*math.cos(p)
end
local function ad(bw)return al(math.floor((bw or 0)/360*65536+0.5))end
function G.axes(a3)
local a=math.rad(a3 or 0)
local fx,fz=math.sin(a),math.cos(a)
return fx,fz,fz,-fx
end
function G.ring_at(ring,t)
local x,y,z=ring.x,ring.y,ring.z
if ring.move~="none"and(ring.per or 0)>0 then
local off=(ring.amp or 0)*math.sin(2*math.pi*((t or 0)/ring.per+(ring.ph or 0)))
if ring.move=="ud"then
y=y+off
elseif ring.move=="lr"then
local _,_,rx,rz=G.axes(ring.yaw)
x,z=x+rx*off,z+rz*off
end
end
return x,y,z
end
function G.radius(ring,scale)return(ring.r or 0)*(scale or 1)end
function G.through(ring,t,scale,bi,bx,bj,bz,by,bA)
local cx,cy,cz=G.ring_at(ring,t)
local bB,bC=G.axes(ring.yaw)
local da=(bi-cx)*bB+(bj-cz)*bC
local db=(bz-cx)*bB+(bA-cz)*bC
if da==db or(da<0)==(db<0)and da~=0 then return false end
local k=da/(da-db)
local bD,py,bE=bi+(bz-bi)*k-cx,bx+(by-bx)*k-cy,bj+(bA-bj)*k-cz
local bO=G.radius(ring,scale)-K.BODY_PAD
return bO>0 and bD*bD+py*py+bE*bE<=bO*bO
end
function G.ring_points(ring)
local a_=0
for _,tier in ipairs(G.TIERS)do
if(ring.r or 0)>=tier[1]then
a_=tier[2]
break
end
end
if ring.move~=nil and ring.move~="none"then a_=a_+K.MOVE_BONUS end
return a_
end
function G.combo_bonus(chain)
if(chain or 0)<2 then return 0 end
return math.min(K.COMBO_STEP*(chain-1),K.COMBO_MOST)
end
function G.fresh_book()
return{got={},rings=0,chain=0,best=0,last=0,points=0}
end
function G.take(O,ring)
local n=ring.n
if O.got[n]then return 0 end
O.got[n]=true
O.rings=O.rings+1
if O.last>0 and n==O.last+1 then O.chain=O.chain+1 else O.chain=1 end
O.last=n
if O.chain>O.best then O.best=O.chain end
local a4=G.ring_points(ring)+G.combo_bonus(O.chain)
O.points=O.points+a4
return a4
end
function G.score(bk,bl)
if not bl then return 0 end
return bk.points
end
function G.course_of(key)
return G.COURSES[key or""]
end
function G.start_spot(start,gi)
local k=(gi or 0)%16
local row,col=math.floor(k/4),k%4
local bP,bQ,bR,bS=G.axes(start.heading)
local a=(1.5-row)*start.gap
local s=(col-1.5)*start.gap
return{x=start.x+bP*a+bR*s,y=start.y,z=start.z+bQ*a+bS*s,yaw=start.heading}
end
function G.box_of(course)
if course.box~=nil then return course.box end
local x0,x1,y0,y1,z0,z1=course.START.x,course.START.x,course.START.y,course.START.y,
course.START.z,course.START.z
local function a5(x,y,z)
x0,x1,y0,y1,z0,z1=math.min(x0,x),math.max(x1,x),math.min(y0,y),math.max(y1,y),
math.min(z0,z),math.max(z1,z)
end
for _,r in ipairs(course.RINGS)do a5(r.x,r.y,r.z)end
a5(course.GOAL.x,course.GOAL.y,course.GOAL.z)
local bu,W=K.BOX_PAD,K.WORLD
course.box={x0=math.max(-W,x0-bu),x1=math.min(W,x1+bu),y0=y0-bu,y1=y1+bu,
z0=math.max(-W,z0-bu),z1=math.min(W,z1+bu)}
return course.box
end
function G.place()
local aR=OF.gamemodes.roundLevel
if aR~=nil then return{level=aR.level,area=aR.area or 1}end
local np=gNetworkPlayers[0]
if np==nil then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex}
end
local ah,N=nil,nil
function G.course()
local place=G.place()
if place==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if ah==key then return N or nil end
ah,N=key,false
local V=OF.venues
local venue=(V~=nil and type(V.at)=="function")and V.at(place.level,place.area or 1)or nil
if venue==nil or G.COURSES[venue]==nil then return nil end
N=G.COURSES[venue]
N.key,N.level,N.area=venue,place.level,place.area or 1
return N
end
function G.forget_course()ah,N=nil,nil end
function G.scale()
return G.SCALES[OF.gamemodes.option_now("rsize")or""]or 1
end
function G.flier()
return OF.gamemodes.option_now("flier")=="carpet"and"carpet"or"plane"
end
function G.clock()return OF.util.asks(OF.gamemodes,"hazard_time")and OF.gamemodes.hazard_time()or 0 end
local function a6(i)return gPlayerSyncTable[i]end
function G.splits_of(i)
local row=a6(i)
local text=row~=nil and row.ofSplits or nil
local a,b,c,d,e=string.match(type(text)=="string"and text or"","^(%d+)|(%d+)|(%d+)|(%d+)|([01])$")
return tonumber(a)or 0,tonumber(b)or 0,tonumber(c)or 0,tonumber(d)or 0,e=="1"
end
function G.time_text(seconds)
local ay=math.floor(math.max(0,tonumber(seconds)or 0)*10+0.5)
return string.format("%.0f:%02.0f.%.0f",ay//600,(ay//10)%60,ay%10)
end
function G.compare(a,b)
if a.home~=b.home then return a.home end
if a.score~=b.score then return a.score>b.score end
if a.home and a.tenths~=b.tenths then return a.tenths<b.tenths end
if a.rings~=b.rings then return a.rings>b.rings end
return a.draw<b.draw
end
local ax={}
function G.board()
local out={}
for _,entry in ipairs(OF.gamemodes.played())do
local i=entry.localIndex
local r=ax[i]or{}
ax[i]=r
local rings,best,points,aM,aS=G.splits_of(i)
r.localIndex,r.name=i,entry.np.name
r.rings,r.best,r.points,r.tenths,r.home=rings,best,points,aM,aS
r.score=aS and points or 0
r.draw=OF.gamemodes.tie_draw(entry.np.globalIndex or i,17)
if aS then
r.right=OF.lang.fill("@ pts  @",tostring(points),G.time_text(aM/10))
else
r.right=OF.lang.fill("@ rings",tostring(rings))
end
out[#out+1]=r
end
table.sort(out,G.compare)
for k,r in ipairs(out)do
local av=out[k-1]
if av~=nil and av.home==r.home and av.score==r.score and av.rings==r.rings
and(not r.home or av.tenths==r.tenths)then
r.place=av.place
else
r.place=k
end
end
return out
end
local S={}
G.S=S
local function X()
S.state,S.book,S.at,S.fin,S.was,S.fl,S.cam,S.timer="wait",G.fresh_book(),nil,nil,nil,nil,nil,0
S.flash,S.spot,S.hid={},nil,{}
end
X()
local function aN(seconds)return math.floor(math.max(0,seconds or 0)*10+0.5)end
local function P()
local b=S.book
local a7=S.state=="home"
OF.util.publish_row(0,"ofScore",G.score(b,a7))
OF.util.publish_row(0,"ofSplits",string.format("%.0f|%.0f|%.0f|%.0f|%.0f",b.rings,b.best,b.points,
aN(S.fin),a7 and 1 or 0))
end
G.publish_me=P
local function at_load(name,...)
local f=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(f)~="function"then return nil end
return f(...)
end
G.ACT=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_INVULNERABLE or 0x20000)
|(ACT_FLAG_INTANGIBLE or 0x10000000))
local function aa(m)return m~=nil and G.ACT~=nil and m.action==G.ACT end
G.flying=aa
local function bits()
local B=sky()~=nil and sky().BITS or nil
return B~=nil and B.boost or 4,B~=nil and B.roll or 8,B~=nil and B.rollLeft or 64
end
local function az(v)
v=tonumber(v)or 0
local a8=sky()~=nil and sky().DEADZONE or 8
if v>-a8 and v<a8 then return 0 end
return ak(v/64,-1,1)
end
local function a9()
local F=OF.camfeel
return(F~=nil and type(F.sign_y)=="function")and F.sign_y()or 1
end
function G.hold_at(m,aw)
if m==nil or aw==nil or G.ACT==nil then return false end
m.pos.x,m.pos.y,m.pos.z=aw.x,aw.y+K.HOVER,aw.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=0,ad(aw.yaw),0
m.health=0x880
m.peakHeight=m.pos.y
if m.action~=G.ACT then OF.util.optional("set_mario_action",nil,m,G.ACT,0)end
local o=m.marioObj
if o~=nil then OF.util.skip_interpolation(o)end
local C=sky()
S.fl={pitch=0,yawVel=0,speed=0,boost=C~=nil and C.BOOST_FULL or 150,rollAt=nil,
rollDir=1,rollReady=0,turnBank=0}
S.spot=aw
return true
end
function G.launch(m)
local C=sky()
if S.fl==nil then return false end
S.fl.speed=C~=nil and C.CRUISE or 40
S.at=OF.gamemodes.since_start()
S.state,S.timer="fly",0
S.was=nil
P()
local _=m
return true
end
function G.fly(m,course)
local J,C=S.fl,sky()
if J==nil or C==nil then return false end
local aO,aT,aU=bits()
local c=m.controller
local sx=C.ramp(J.stickX,c~=nil and az(c.stickX)or 0)
local sy=C.ramp(J.stickY,c~=nil and az(c.stickY)*a9()or 0)
J.stickX,J.stickY=sx,sy
local bn=c~=nil and(c.buttonDown or 0)or 0
local a2=c~=nil and(c.buttonPressed or 0)or 0
m.health,m.hurtCounter=math.max(m.health or 0x880,0x100),0
m.peakHeight=m.pos.y
local aV=J.pitch
if sy~=0 then J.pitch=J.pitch-sy*C.PITCH_RATE
elseif J.pitch>0 then J.pitch=math.max(0,J.pitch-C.LEVEL)
else J.pitch=math.min(0,J.pitch+C.LEVEL)end
J.pitch=ak(J.pitch,-C.PITCH_MAX,C.PITCH_MAX)
local want=-sx*C.YAW_RATE
local yaw=m.faceAngle.y or 0
local box=course~=nil and G.box_of(course)or nil
if box~=nil and(m.pos.x<box.x0 or m.pos.x>box.x1 or m.pos.z<box.z0 or m.pos.z>box.z1
or m.pos.y<box.y0 or m.pos.y>box.y1)then
local mx,mz=(box.x0+box.x1)/2,(box.z0+box.z1)/2
local ba=al(math.atan(mx-m.pos.x,mz-m.pos.z)*0x8000/math.pi)
want=ak(al(ba-yaw)*0.08,-K.HOME_TURN,K.HOME_TURN)
local my=(box.y0+box.y1)/2
if m.pos.y>box.y1 then J.pitch=math.min(J.pitch,-0x800)elseif m.pos.y<box.y0 then
J.pitch=math.max(J.pitch,0x800)end
local _=my
end
if J.yawVel<want then J.yawVel=math.min(want,J.yawVel+C.YAW_EASE)
elseif J.yawVel>want then J.yawVel=math.max(want,J.yawVel-C.YAW_EASE)end
yaw=al(yaw+J.yawVel)
local aj=OF.util.has_flag(bn,A_BUTTON or 0x8000)and J.boost>0
if aj then J.boost=J.boost-1 else J.boost=math.min(C.BOOST_FULL,J.boost+C.BOOST_REFILL)end
local top=aj and C.BOOST or C.CRUISE
if J.speed<top then J.speed=math.min(top,J.speed+C.ACCEL)
else J.speed=math.max(top,J.speed-C.DECEL)end
J.speed=math.max(C.MIN,J.speed)
if J.rollReady>0 then J.rollReady=J.rollReady-1 end
local now=U()
if OF.util.has_flag(a2,Z_TRIG or 0x2000)and J.rollAt==nil and J.rollReady<=0 then
J.rollAt=now
J.rollDir=sx<0 and-1 or 1
J.rollReady=C.ROLL_REST
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_SPIN)
end
local ag=nil
if J.rollAt~=nil then
ag=(now-J.rollAt)/C.ROLL_FRAMES
if ag>=1 then J.rollAt,ag=nil,nil end
end
local nx,ny,nz=a1(J.pitch,yaw)
m.vel.x,m.vel.y,m.vel.z=nx*J.speed,ny*J.speed,nz*J.speed
local bank=ak(-J.yawVel*C.BANK_K,-C.BANK_MAX,C.BANK_MAX)
J.turnBank=bank
if ag~=nil then
local a=aF(yaw)
local bb=math.sin(ag*math.pi)*C.ROLL_JINK*J.rollDir
m.vel.x,m.vel.z=m.vel.x+math.cos(a)*bb,m.vel.z-math.sin(a)*bb
bank=bank+J.rollDir*C.roll_curve(ag)*0x10000
end
m.forwardVel=J.speed
m.faceAngle.x=J.pitch>0 and math.floor(J.pitch)or-math.floor(-J.pitch)
m.faceAngle.y=yaw
m.faceAngle.z=al(bank)
m.angleVel.y=math.floor(J.yawVel)
m.angleVel.x=math.floor(J.pitch-aV)
local arg=0
if aj then arg=arg|aO end
if ag~=nil then
arg=arg|aT
if J.rollDir<0 then arg=arg|aU end
end
m.actionArg=arg
local bT,bU,z0=m.pos.x,m.pos.y,m.pos.z
local result=OF.util.optional("perform_air_step",AIR_STEP_NONE or 0,m,0)
if result==(AIR_STEP_NONE or 0)and C.stalled(m,bT,bU,z0,J.speed)then
J.pitch=math.min(J.pitch,-C.FREE.bounce)
m.pos.y=m.pos.y-40
m.faceAngle.y=al(yaw+0x8000)
J.yawVel=0
elseif result==(AIR_STEP_LANDED or 1)then
m.pos.y=math.max(m.pos.y,(m.floorHeight or m.pos.y)+4)
J.pitch=math.max(J.pitch,C.FREE.bounce)
J.speed=math.max(C.MIN,J.speed*0.9)
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BOUNCE_OFF_OBJECT or SOUND_ACTION_TERRAIN_LANDING)
elseif result==(AIR_STEP_HIT_WALL or 2)or result==(AIR_STEP_HIT_LAVA_WALL or-99)then
m.faceAngle.y=al(yaw+0x8000)
J.yawVel=0
J.speed=math.max(C.MIN,J.speed*0.8)
if m.wall~=nil then OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BONK)end
end
return true
end
local function aG(m)
local aA=S.spot
if aA==nil then return end
m.pos.x,m.pos.y,m.pos.z=aA.x,aA.y+K.HOVER,aA.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=0,ad(aA.yaw),0
m.angleVel.x,m.angleVel.y=0,0
m.actionArg=0
m.peakHeight=m.pos.y
m.health,m.hurtCounter=math.max(m.health or 0x880,0x100),0
end
function G.act_fly(m)
if m==nil or m.playerIndex~=0 then return false end
if S.state=="fly"or S.state=="home"then
G.fly(m,G.course())
else
aG(m)
end
return false
end
if G.ACT~=nil then
at_load("hook_mario_action",G.ACT,{every_frame=G.act_fly,gravity=function()return true end})
end
function G.geometry_allowed(m)
if m==nil or m.playerIndex==0 or G.ACT==nil then return nil end
if m.action==G.ACT then return false end
return nil
end
function G.judge(m,course)
local up=K.BODY_UP
local x,y,z=m.pos.x,m.pos.y+up,m.pos.z
local was=S.was
S.was={x,y,z}
if was==nil or S.state~="fly"then return nil end
local t,scale=G.clock(),G.scale()
local aW=nil
for _,ring in ipairs(course.RINGS)do
if not S.book.got[ring.n]and G.through(ring,t,scale,was[1],was[2],was[3],x,y,z)then
local bo=G.take(S.book,ring)
S.flash[ring.n]=K.FLASH
aW=ring
OF.gamemodes.round_sound(SOUND_GENERAL_COIN_MULTI or SOUND_GENERAL_COIN)
if S.book.chain>=2 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.fill("CHAIN x@",tostring(S.book.chain)),
OF.lang.fill("+@",tostring(bo)),{quiet=true,tag="srchain"})
end
end
end
if aW~=nil then P()end
if G.through(course.GOAL,t,1,was[1],was[2],was[3],x,y,z)then
G.home(m)
return"home"
end
return aW~=nil and"ring"or nil
end
function G.home(m)
if S.state~="fly"then return false end
S.fin=OF.gamemodes.since_start()-(S.at or 0)
S.state="home"
P()
OF.util.publish_row(0,"ofGmTime",S.fin)
OF.gamemodes.set_role(0,K.ROLE_HOME)
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("GOAL!"),OF.lang.fill("@ points  @",tostring(S.book.points),
G.time_text(S.fin)),{quiet=true})
end
local _=m
return true
end
local function ae(course)
local bF=gNetworkPlayers[0]
return course~=nil and bF~=nil and bF.currLevelNum==course.level
end
function G.my_frame(m)
local course=G.course()
if not ae(course)then return end
local bG=OF.gamemodes.state()
if S.state=="wait"then
local bH=gNetworkPlayers[0]
G.hold_at(m,G.start_spot(course.START,bH~=nil and bH.globalIndex or 0))
S.state,S.timer="hold",0
P()
end
S.timer=S.timer+1
if S.state=="hold"then
if m.action~=G.ACT and G.ACT~=nil then OF.util.optional("set_mario_action",nil,m,G.ACT,0)end
if bG==OF.gamemodes.ACTIVE and(S.timer>=K.LATE_HOLD or S.arrivedLive~=true)then G.launch(m)end
return
end
if not aa(m)and G.ACT~=nil then OF.util.optional("set_mario_action",nil,m,G.ACT,0)end
if bG==OF.gamemodes.ACTIVE then G.judge(m,course)end
end
local function aC(m)
if m==nil or m.playerIndex~=0 then return end
local bI=OF.gamemodes.state()
if bI~=OF.gamemodes.ACTIVE and bI~=OF.gamemodes.COUNTDOWN then return end
if not OF.util.can_play(0)then return end
G.my_frame(m)
end
local function am(bp)
local ft=OF.forgetravel
if ft==nil or type(ft.model)~="function"then return nil end
return ft.model(bp and"ringup"or"ring")
end
local function aP(token,s)
local g=token.header~=nil and token.header.gfx or nil
local sc=g~=nil and g.scale or nil
if sc~=nil and math.abs((sc.x or 0)-s)<0.001 then return end
OF.util.optional("obj_scale",nil,token,s)
end
local function ai(name,id,x,y,z,a0,yaw,bd,scale)
local token=OF.gamemodes.show_token(name,id,{x=x,y=y,z=z})
if token==nil then return nil end
OF.gamemodes.pose_free(name)
if scale~=nil then aP(token,scale)end
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=a0,yaw,bd
if token.oDrawingDistance~=nil then token.oDrawingDistance=30000 end
local g=token.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=a0,yaw,bd
return token
end
local R={}
function G.draw_rings(course)
local t,scale=G.clock(),G.scale()
local aX,aY=am(false),am(true)
local spin=(U()*K.RING_SPIN)%0x10000
local aH={}
for _,ring in ipairs(course.RINGS)do
local name="srRing"..ring.n
local ao=S.flash[ring.n]or 0
if ao>0 then S.flash[ring.n]=ao-1 end
if(not S.book.got[ring.n]or ao>0)and aX~=nil then
local x,y,z=G.ring_at(ring,t)
local s=G.radius(ring,scale)/K.RING_MODEL_R
if ao>0 then s=s*(1+(K.FLASH-ao)*0.04)end
local id=ring.r<450 and aY or aX
if ai(name,id or aX,x,y,z,0,ad(ring.yaw),al(spin+ring.n*0x1400),s)then
aH[name]=true
end
end
end
local bJ=course.GOAL
if aY~=nil and ai("srGoal",aY,bJ.x,bJ.y,bJ.z,0,ad(bJ.yaw),al(spin),bJ.r/K.RING_MODEL_R)then
aH.srGoal=true
end
for name in pairs(R)do
if not aH[name]then OF.gamemodes.hide_token(name)end
end
R=aH
end
local T,ab={},{}
function G.draw_flier(m,i)
local C=sky()
if C==nil then return end
local kind=G.flier()
local up=kind=="plane"and C.PLANE.gear or 0
local aD=C.pose_frame(i,m,up,"rally")
if kind=="plane"then
local speed=i==0 and S.fl~=nil and S.fl.speed or(m.forwardVel or C.CRUISE)
local share=ak((speed-C.MIN)/(C.BOOST-C.MIN),0,1)
if C.draw_plane("srPlane"..i,C.paint_of(i),aD.x,aD.y,aD.z,aD.p,aD.yw,aD.r,share)~=nil then
C.body_shown(m,false)
S.hid[i]=true
end
if OF.engine~=nil then
local aQ=bits()
OF.engine.feed("plane",i,share,OF.util.has_flag(m.actionArg or 0,aQ)and 1 or 0.55,aD.x,aD.y,aD.z)
end
else
local fr=OF.forgerides
local id=fr~=nil and type(fr.model)=="function"and fr.model("carpet"..(i%2))or nil
if id~=nil then ai("srCarpet"..i,id,aD.x,aD.y,aD.z,aD.p,aD.yw,aD.r,nil)end
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local g=o.header.gfx
if OF.util.asks(OF.anim,"mode_wear")then OF.anim.mode_wear(m,K.CARPET_CLIP,(U()+i*9)%60)end
g.pos.x,g.pos.y,g.pos.z=aD.x,aD.y,aD.z
g.angle.x,g.angle.y,g.angle.z=aD.p,aD.yw,aD.r
end
end
T[i],ab[i]=U(),kind
end
local function ap(i)
local C=sky()
if ab[i]=="plane"and C~=nil then C.hide_plane("srPlane"..i)end
if ab[i]=="carpet"then OF.gamemodes.hide_token("srCarpet"..i)end
T[i],ab[i]=nil,nil
if S.hid[i]then
local m=gMarioStates[i]
if C~=nil and m~=nil then C.body_shown(m,true)end
S.hid[i]=nil
end
end
function G.drop_stale()
local now=U()
for i,at in pairs(T)do
local m=gMarioStates[i]
if now-at>1 or not aa(m)then ap(i)end
end
end
function G.hand_back(why)
for name in pairs(R)do OF.gamemodes.hide_token(name)end
R={}
for i in pairs(T)do ap(i)end
for i in pairs(S.hid)do
local m=gMarioStates[i]
if sky()~=nil and m~=nil then sky().body_shown(m,true)end
end
S.hid={}
T,ab={},{}
if OF.engine~=nil and next(T)==nil then OF.engine.stop_all("skyrally")end
G.free_cam_back()
local m=gMarioStates[0]
if aa(m)then OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL or 0x0100088C,0)end
G.lastHandBack=why
return true
end
function G.hold_cam()
if G.camLent then return true end
if not OF.util.asks(OF.util,"lend_free_cam")then return false end
OF.util.lend_free_cam("skyrally")
G.camLent=true
return true
end
function G.free_cam_back()
S.cam=nil
if not G.camLent then return false end
G.camLent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam("skyrally")end
return true
end
local function aZ()
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
if OF.util.optional("is_transition_playing",false)==true then return false end
return gLakituState~=nil and gLakituState.pos~=nil
end
function G.camera_frame()
local m=gMarioStates[0]
local C=sky()
if C==nil or m==nil or not aa(m)or not aZ()then return false end
if not ae(G.course())then return false end
G.hold_cam()
S.cam=S.cam or{}
local by=m.pos.y+K.BODY_UP
local speed=S.fl~=nil and S.fl.speed or C.CRUISE
local px,py,pz,bV,fy,bW=C.chase(S.cam,m.pos.x,by,m.pos.z,m.faceAngle.x or 0,m.faceAngle.y or 0,
math.max(speed,C.CRUISE))
px,py,pz=C.clear_eye(S.cam,m.pos.x,by,m.pos.z,px,py,pz)
return C.put_camera(m,px,py,pz,bV,fy,bW,S.fl~=nil and S.fl.turnBank or 0)
end
local mode={
key="skyrally",
name="Sky Rally",
blurb="everybody flies - through the rings, big to small, and home through the goal",
how="Everybody flies from one launch deck: the plane or the flying carpet.\n"
.."Stick steers and climbs, A boosts, Z rolls. Nothing crashes: you bounce off.\n"
.."Fly through rings: the smaller the ring, the more it pays; some rings move.\n"
.."Rings one after the other build a chain, and a chain pays a growing bonus.\n"
.."Reach the goal ring to score - no goal, no score. Most points wins.",
aims={[K.ROLE]="Fly through the rings, then reach the goal ring - no goal, no score.",
[K.ROLE_HOME]="Home - fly on while the rest finish."},
minPlayers=1,
teams=false,
symmetric=true,
maps={},
mapCourse={need={"srStart"}},
defaultLimit=180,
music=SEQ_LEVEL_SLIDE,
boardTitle="Sky Rally",
boardOwn=true,
resultsBy="splits",
fixedCamera=true,
room={sweep={"cannons","enemies","hazards"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
options={
{key="flier",name="Flier",
help="what everybody flies - both fly the same speed",
choices={
{key="plane",name="Plane",help="the Forge's plane, in your own paint"},
{key="carpet",name="Flying carpet",help="the Forge's flying carpet, seated"},
}},
{key="time",name="Time limit",
help="how long the rally runs",
choices={
{key="180",name="3 minutes",help="three minutes from the launch"},
{key="120",name="2 minutes",help="two minutes from the launch"},
{key="240",name="4 minutes",help="four minutes from the launch"},
{key="300",name="5 minutes",help="five minutes from the launch"},
{key="480",name="8 minutes",help="eight minutes from the launch: the whole course, slowly"},
{key="600",name="10 minutes",help="ten minutes from the launch"},
}},
{key="rsize",name="Ring size",
help="every ring bigger or smaller - what a ring pays stays",
choices={
{key="normal",name="normal",help="the rings as the course was built"},
{key="big",name="big",help="every ring 40 % wider: easier"},
{key="small",name="small",help="every ring a quarter narrower: harder"},
}},
},
}
G.mode=mode
mode.board=G.board
function mode.terms()
return OF.lang.t("rings then the goal - no goal, no score")
end
function mode.setup(players,aE)
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
if aE==nil or tonumber(aE.limit)==nil then
local pick=OF.gamemodes.option_pick("skyrally","time")
OF.gamemodes.set_round_clock(G.TIMES[pick or""]or mode.defaultLimit)
end
end
function mode.late_join(aI)
OF.gamemodes.set_role(aI,K.ROLE)
return K.ROLE
end
function mode.on_start()
if S.state~="hold"then X()end
S.arrivedLive=S.state~="hold"
G.forget_course()
end
function mode.player_done(aq)
if aq==0 and S.state=="home"then return true end
local _,_,_,_,bq=G.splits_of(aq)
return bq
end
function mode.before_mario_update(m)aC(m)end
function mode.cleanup()
G.hand_back("cleanup")
X()
G.forget_course()
return true
end
function mode.scenery()
if OF.gamemodes.sceneryGone or OF.gamemodes.state()==OF.gamemodes.OFF then
G.hand_back("gone")
if OF.gamemodes.sceneryGone then X()end
return
end
local course=G.course()
if not ae(course)then
G.hand_back("away")
return
end
G.draw_rings(course)
G.drop_stale()
end
function G.end_now()
local aJ=G.board()
local top=aJ[1]
if top==nil or not top.home then
OF.gamemodes.finish("Nobody reached the goal.")
elseif aJ[2]~=nil and aJ[2].place==top.place then
OF.gamemodes.finish(OF.lang.fill((top.score==1 and"A draw at 1 point."or"A draw at @ points."),tostring(top.score)))
else
OF.gamemodes.finish("@ wins the rally with @ points.",top.name,top.name,tostring(top.score))
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.course()==nil then
G.noCourse=(G.noCourse or 0)+1
if G.noCourse>150 then OF.gamemodes.abandon("Sky Rally is flown on its own courses.")end
return
end
G.noCourse=0
if#OF.gamemodes.with_role(K.ROLE)==0 and#OF.gamemodes.with_role(K.ROLE_HOME)>0 then G.end_now()end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)+#OF.gamemodes.with_role(K.ROLE_HOME)>=1
end
function mode.on_timeout()
G.end_now()
end
function mode.standing(aK)
local rings,_,points,_,br=G.splits_of(aK)
if br then return OF.lang.fill("@ pts",tostring(points))end
return OF.lang.fill("@ rings",tostring(rings))
end
function G.next_ring(course)
local after=course.RINGS[S.book.last+1]
if after~=nil and not S.book.got[after.n]then return after end
for _,ring in ipairs(course.RINGS)do
if not S.book.got[ring.n]and ring.n>S.book.last then return ring end
end
return nil
end
function mode.hud()
local course=G.course()
if course==nil then return end
local bK=gNetworkPlayers[0]
if bK~=nil and bK.currLevelNum~=course.level then
OF.gamemodes.away_banner("The rally is somewhere else")
return
end
local role=OF.gamemodes.role(0)
if OF.util.asks(OF.hud,"state_line")and(role==K.ROLE or role==K.ROLE_HOME)then
local b=S.book
local bh=S.state=="home"and G.time_text(S.fin)
or(S.at~=nil and G.time_text(OF.gamemodes.since_start()-S.at)or G.time_text(0))
local what=OF.lang.fill("Rings @/@",tostring(b.rings),tostring(#course.RINGS))
local chain=b.chain>=2 and("   "..OF.lang.fill("chain x@",tostring(b.chain)))or""
local bs=S.state=="home"and OF.lang.t("home")or OF.lang.t("no goal yet")
OF.hud.state_line("srrun",what..chain.."   "..OF.lang.fill("@ pts",tostring(b.points)).."   "
..bh.."   "..bs,{prio=20,tone="cold"})
end
if S.state=="fly"and sky()~=nil and OF.hud~=nil then
local ring=G.next_ring(course)
local x,y,z
if ring~=nil then x,y,z=G.ring_at(ring,G.clock())else x,y,z=course.GOAL.x,course.GOAL.y,course.GOAL.z end
sky().draw_cursor_at(x,y,z,ring==nil,nil,22)
end
local aL=G.board()
if OF.util.asks(OF.gamemodes,"board_cap")then
aL=OF.gamemodes.board_cap(aL,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Sky Rally"),aL,{width=220,column=130})
end
mode.contract={
late="play",
death="fake",
respawn="own",
leaves=function(i,why)return i,why end,
endStats={"Rings","Combo","Time"},
controls={
{button="Stick",text="Steer and climb"},
{button="A",text="Boost (the meter refills)"},
{button="Z",text="Barrel roll"},
},
rules="Everybody flies from one launch deck through a course of rings to a goal ring. Smaller rings pay "
.."more, moving rings a little more, and rings taken one straight after the other build a chain that "
.."pays a growing bonus. Only a run that reaches the goal ring scores: no goal, no score. Most points "
.."wins, the quicker of two the same.",
}
function mode.death_place(from)
local _=from
local course=G.course()
if course==nil then return nil end
local bL=gNetworkPlayers[0]
local aB=G.start_spot(course.START,bL~=nil and bL.globalIndex or 0)
if S.state=="fly"then S.spot=aB end
return{x=aB.x,y=aB.y,z=aB.z,yaw=aB.yaw,level=course.level,area=course.area}
end
function mode.end_stat(key,i)
local rings,best,points,bf,bt=G.splits_of(i)
if key=="Rings"then return rings end
if key=="Combo"then return best end
if key=="Time"then return bt and G.time_text(bf/10)or OF.lang.t("no goal")end
local _=points
return nil
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
local st=OF.gamemodes.state()
if st~=OF.gamemodes.ACTIVE and st~=OF.gamemodes.COUNTDOWN and st~=OF.gamemodes.MOMENT
and st~=OF.gamemodes.RESULTS then return end
if not aa(m)or not ae(G.course())then return end
G.draw_flier(m,m.playerIndex)
end)
OF.gamemodes.hook(mode,HOOK_UPDATE,function()
local bM=OF.gamemodes.state()
if bM~=OF.gamemodes.ACTIVE and bM~=OF.gamemodes.COUNTDOWN then return end
if not OF.util.can_play(0)then return end
G.camera_frame()
end)
OF.gamemodes.hook(mode,HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)
OF.gamemodes.isolate("skyrally",{
give=function(_,why)
if next(T)~=nil or next(R)~=nil or next(S.hid)~=nil or G.camLent
or aa(gMarioStates[0])then
G.hand_back(why)
end
X()
end,
settle=function()
local m=gMarioStates[0]
local bN=OF.gamemodes.current()
if aa(m)and(bN~=mode or OF.gamemodes.state()==OF.gamemodes.OFF)then
G.hand_back("settle")
return true
end
return false
end,
})
OF.gamemodes.register(mode)
