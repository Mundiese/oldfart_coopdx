OF=OF or{}
OF.hordekinds=OF.hordekinds or{}
local G=OF.hordekinds
local O=OF.hordeai
G.SPEC_KEY="ofHzSpec"G.SPIT_KEY="ofHzSpit"G.KINDS={fusewalker={id=10,name="Fuse Walker",hp=0.7,speed=1.35,damage=35,radius=40,tall=70,scale=1.0,light={74,92,66},shade={10,16,8}},porter={id=11,name="Porter",hp=6.0,speed=0.8,damage=80,radius=48,tall=215,scale=1.4,heavy=true,noOneTouch=true,light={112,64,46},shade={22,8,4}},spitter={id=12,name="Spitter",hp=1.6,speed=0.9,damage=40,radius=34,tall=165,scale=1.05,light={96,128,40},shade={14,26,4}},ember={id=13,name="Ember",hp=0.35,speed=1.0,damage=30,radius=36,tall=80,scale=0.85,light={150,70,24},shade={40,8,0}},shrieker={id=14,name="Shrieker",hp=0.8,speed=1.0,damage=30,radius=30,tall=176,scale=1.0,shape={0.84,1.1,0.84},light={140,138,132},shade={28,26,26},cap={214,212,204},part="throat",gait="lurch",arms="down"},puffcap={id=15,name="Puffcap",hp=1.2,speed=0.75,damage=25,radius=44,tall=168,scale=1.0,shape={1.3,1.0,1.24},light={112,124,78},shade={22,30,10},cap={142,172,92},part="puffcap",gait="limp",arms="down"},splitter={id=18,name="Splitter",hp=1.6,speed=0.9,damage=35,radius=52,tall=170,scale=1.0,light={132,46,40},shade={30,4,4},cap={206,52,40},gait="shamble",arms="reach"},shieldbearer={id=16,name="Shieldbearer",hp=2.5,speed=0.85,damage=45,radius=46,tall=196,scale=1.15,heavy=true,light={104,100,96},shade={20,18,18},cap={118,112,104},gait="shamble",arms="shield",held="door"},leaper={id=17,name="Leaper",hp=1.0,speed=1.1,damage=20,radius=36,tall=96,scale=1.0,shape={0.96,1.08,1.0},light={112,84,120},shade={22,10,26},cap={120,70,132},part="hood"},}G.SPECIAL_MOST=3
G.PORTER_HP_MOST=2.5
function G.special_most(players)
local p=math.max(1,math.floor(tonumber(players)or 1))return G.SPECIAL_MOST+math.floor((p-1)/4)end
function G.porter_hp_scale(players)
local p=math.max(1,math.floor(tonumber(players)or 1))return math.min(G.PORTER_HP_MOST,1+0.1*(p-1))end
local function lobby()return OF.horde~=nil and type(OF.horde.roster)=="function"and#OF.horde.roster()or 1
end
G.KINDS.porter.hp_scale=function()return G.porter_hp_scale(lobby())end
G.CHARGE_FROM,G.CHARGE_EVERY,G.CHARGE_TELL,G.CHARGE_FRAMES,G.CHARGE_SPEED=700,180,20,40,34
G.SPIT_FROM,G.SPIT_TELL,G.SPIT_EVERY=900,30,240
G.POOL_FRAMES,G.POOL_REACH,G.POOL_STING,G.POOLS_MOST=150,110,12,3
G.EMBER_PACE=28
G.SCREAM_FROM,G.SCREAM_TO,G.SCREAM_TELL,G.SCREAM_AT,G.SCREAM_EVERY=900,1500,60,40,360
G.SCREAM_REACH,G.SCREAM_BUFF,G.SCREAM_BUFF_FRAMES,G.SCREAM_RISE=1500,1.25,240,3
G.SEEN_EVERY=15
G.SPORE_REACH,G.SPORE_FRAMES,G.SPORE_STING,G.SPITS_MOST=130,150,10,4
G.BURST_POP=12
G.BURST_REACH=150
G.SPLIT_APART,G.SPLIT_HP,G.SPLIT_HOLD=34,0.35,20
G.SPLIT_SEAM,G.SPLIT_TURN,G.SPLIT_LEAN=27,0x900,0x880
G.LEAP_FROM,G.LEAP_NEAR,G.LEAP_TELL,G.LEAP_AIR,G.LEAP_ARC=1000,220,30,18,90
G.LEAP_LAND,G.LEAP_EVERY,G.LEAP_OFF,G.LEAP_OFF_BACK,G.LEAP_WINDOW=130,150,20,130,120
G.PIN_FRAMES,G.PIN_BREAK,G.PIN_DPS,G.PIN_SIT,G.PIN_HIT=90,40,12,62,20
G.SHIELD_ARC,G.SHIELD_TAKES,G.SHIELD_STAGGER,G.SHIELD_LIES=50,0.15,24,150
local function N()return OF.gamemodes.room_now()end
local K={pools={},spec=nil,drawn={},stungAt=-99,said=nil,plan=nil}G.state=K
local function X(a7)
local li=a7.target~=nil and OF.util.local_from_global(a7.target)or nil
local m=li~=nil and gMarioStates[li]or nil
if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y,m.pos.z
end
local function ai()
local parts={}for _,p in ipairs(K.pools)do
parts[#parts+1]=string.format("%s%.0f,%.0f,%.0f,%.0f",p.kind or"",p.x,p.y,p.z,p.at%100000)end
local text=table.concat(parts,";")if text~=K.said then
K.said=text
OF.util.publish(G.SPIT_KEY,text)end
end
function G.think_porter(R)if R.state~=O.CHASE then
if R.charge~=nil and R.baseSpeed~=nil then R.speed=R.baseSpeed end
R.charge=nil
return
end
local x,_,z=X(R)R.baseSpeed=R.baseSpeed or R.speed
R.chargeAt=R.chargeAt or 0
if R.charge~=nil then
R.charge=R.charge+1
if R.charge<=G.CHARGE_TELL then
R.speed=0
elseif R.charge<=G.CHARGE_TELL+G.CHARGE_FRAMES then
R.speed=G.CHARGE_SPEED
else
R.charge,R.speed=nil,R.baseSpeed
end
return
end
if x==nil then return end
local d=math.sqrt((x-R.x)^2+(z-R.z)^2)if d<G.CHARGE_FROM and d>200 and O.host.frame-R.chargeAt>=G.CHARGE_EVERY then
R.charge,R.chargeAt=0,O.host.frame
end
end
function G.think_spitter(P)P.baseSpeed=P.baseSpeed or P.speed
if P.state~=O.CHASE then
P.spit=nil
return
end
local x,y,z=X(P)if P.spit~=nil then
P.speed=0
P.spit=P.spit+1
if P.spit==G.SPIT_TELL and x~=nil then
local floor=OF.util.optional("find_floor_height",nil,x,y+100,z)G.add_pool(nil,x,type(floor)=="number"and floor>-10000 and floor or y,z,true)elseif P.spit>G.SPIT_TELL+10 then
P.spit,P.speed,P.spitAt=nil,P.baseSpeed,O.host.frame
end
return
end
P.speed=P.baseSpeed
if x==nil then return end
local d=math.sqrt((x-P.x)^2+(z-P.z)^2)if d<G.SPIT_FROM and d>260 and O.host.frame-(P.spitAt or-9999)>=G.SPIT_EVERY
and OF.hordemaps.clear_between(P.x,P.y+120,P.z,x,y+80,z)then
P.spit=0
P.yaw=math.floor(math.atan(x-P.x,z-P.z)*0x8000/math.pi)%0x10000
end
end
function G.add_pool(kind,x,y,z,bI)table.insert(K.pools,{kind=kind,x=x,y=y,z=z,at=N()})
local aw=0
for _,p in ipairs(K.pools)do if p.kind==nil then aw=aw+1 end end
while aw>G.POOLS_MOST do
for i,p in ipairs(K.pools)do
if p.kind==nil then table.remove(K.pools,i)break end
end
aw=aw-1
end
while#K.pools>G.SPITS_MOST do table.remove(K.pools,1)end
ai()return true
end
function G.think_ember(a8)if a8.speed<G.EMBER_PACE then a8.speed=G.EMBER_PACE end
end
local function aA(o,ax,frame)
local ae=ax~=nil and OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(ax)or nil
if ae==nil then return false end
local aD=o.header.gfx.animInfo
local frames=(type(ae.loopEnd)=="number"and ae.loopEnd>1)and ae.loopEnd or 30
aD.curAnim=ae
aD.animID=ax
aD.animAccel=0
aD.animFrame=math.floor(frame)%frames
return true
end
local function scale(o,s)
local bh=o.header.gfx.scale
bh.x,bh.y,bh.z=s,s,s
end
local function moving(p)return p.state==O.CHASE or p.state==O.APPROACH
end
function G.draw_low(o,p,aY)
local kind=O.KIND_BY_ID[p.kind]scale(o,kind.scale or 1)if moving(p)then
p.lowCycle=(p.lowCycle or(p.id*5))+(aY and 2.4 or 1.1)aA(o,MARIO_ANIM_CRAWLING,p.lowCycle)o.header.gfx.angle.x=0
if aY then
local bob=math.abs(math.sin(p.lowCycle*0.26))*10
o.header.gfx.pos.y=o.header.gfx.pos.y+bob
if(p.id+math.floor(p.lowCycle))%9==0 and OF.util.asks(OF.foes,"flame")then
OF.foes.flame(o.oPosX,o.oPosY+10,o.oPosZ,10,0.5,1,false)end
end
elseif p.state==O.SWIPE then
aA(o,MARIO_ANIM_CRAWLING,(p.id*3)+(p.t or 0)*2)end
end
function G.draw_porter(o,p)scale(o,G.KINDS.porter.scale)if moving(p)and(p.pace or 0)>=26 then o.header.gfx.angle.x=0x900 end
end
function G.draw_spitter(o,p)scale(o,G.KINDS.spitter.scale)if p.state==O.CHASE and(p.pace or 0)<2 then
p.tell=(p.tell or 0)+1
o.header.gfx.angle.x=-0x700+math.floor(math.min(1,p.tell/G.SPIT_TELL)*0xC00)else
p.tell=0
end
end
local function pace(bx)if OF.hordedress~=nil and type(OF.hordedress.host_pace)=="function"then OF.hordedress.host_pace(bx)end
end
function G.scream(aS)
local quick=0
for _,other in ipairs(O.host.list)do
if other.kind=="walker"and other.state~=O.DEAD and other~=aS then
local dx,dz=other.x-aS.x,other.z-aS.z
if dx*dx+dz*dz<=G.SCREAM_REACH*G.SCREAM_REACH then
other.buffTo,other.buffBy,other.buffK=O.host.frame+G.SCREAM_BUFF_FRAMES,aS.id,G.SCREAM_BUFF
quick=quick+1
end
end
end
local bi=OF.util.asks(OF.horde,"rise_owed")and OF.horde.rise_owed(G.SCREAM_RISE)or 0
return quick,bi
end
function G.think_shrieker(T)pace(T)
local frame=O.host.frame
if T.state==O.SCREAM then
if T.t==G.SCREAM_AT then G.scream(T)end
if T.t>=G.SCREAM_TELL then
T.state,T.t,T.screamAt=O.CHASE,0,frame
T.stuckX,T.stuckZ,T.stuckAt=T.x,T.z,frame
end
return
end
if T.state~=O.CHASE or frame-(T.screamAt or-9999)<G.SCREAM_EVERY
or(frame+T.id)%G.SEEN_EVERY~=0 then
return
end
local x,_,z=X(T)if x==nil then return end
local d=math.sqrt((x-T.x)^2+(z-T.z)^2)if d<G.SCREAM_FROM or d>G.SCREAM_TO then return end
if not(OF.util.asks(OF.horde,"seen")and OF.horde.seen(T.x,T.y+120,T.z))then return end
T.state,T.t=O.SCREAM,0
T.yaw=math.floor(math.atan(x-T.x,z-T.z)*0x8000/math.pi)%0x10000
end
function G.hit_shrieker(aH,bu,bM,bj,bz,aZ)if aZ or aH.state~=O.SCREAM or bj~="head"or aH.t>=G.SCREAM_AT then return end
aH.state,aH.t=O.CHASE,0
aH.screamAt=O.host.frame-math.floor(G.SCREAM_EVERY/2)end
local function aL(aB)if aB.killMelee and aB.killedBy~=nil then
local bA=OF.util.local_from_global(aB.killedBy)
local m=bA~=nil and gMarioStates[bA]or nil
if m~=nil and m.pos~=nil then return m.pos.x,m.pos.y,m.pos.z end
end
return aB.x,aB.y,aB.z
end
function G.think_puffcap(aa)pace(aa)if aa.state==O.CHASE and not aa.spored and(O.host.frame+aa.id)%4==0 then
local x,_,z=X(aa)if x~=nil and(x-aa.x)^2+(z-aa.z)^2<=G.BURST_REACH*G.BURST_REACH then
aa.state,aa.t=O.SWIPE,0
end
end
if aa.state==O.SWIPE and not aa.spored then
aa.hp,aa.state,aa.t=0,O.DEAD,0
end
if aa.state==O.DEAD and not aa.spored then
aa.spored=true
local x,y,z=aL(aa)G.add_pool("S",x,y,z)end
end
function G.think_splitter(aj,a9)if aj.legless then return end
pace(aj)if aj.state~=O.DEAD or aj.split then return end
aj.split=true
if aj.killZone=="blast"then return end
local round=a9~=nil and a9.round or 1
local hp=math.max(1,math.floor((OF.horde.hp_for(round)or 150)*G.SPLIT_HP))
local yaw=(aj.yaw or 0)*math.pi/0x8000
for _,a_ in ipairs({-1,1})do
local x=aj.x+math.cos(yaw)*a_*G.SPLIT_APART
local z=aj.z-math.sin(yaw)*a_*G.SPLIT_APART
local half=O.spawn({kind="splitter",x=x,y=aj.y,z=z,hp=hp})if half~=nil then
half.state,half.t,half.yaw=O.CHASE,0,aj.yaw
half.hp,half.maxHp=hp,hp
half.legless,half.extra,half.split=true,true,true
half.legRolled=true
half.speed=O.CRAWL_PACE
half.frozenTo=O.host.frame+G.SPLIT_HOLD
half.stuckX,half.stuckZ,half.stuckAt=x,z,O.host.frame
end
end
end
local function shape(o,aT)
local s=aT.shape or{1,1,1}
local bk=o.header.gfx.scale
bk.x,bk.y,bk.z=s[1]*(aT.scale or 1),s[2]*(aT.scale or 1),s[3]*(aT.scale or 1)end
local function ag(o,p,name,frame)
local hs=OF.hordeshow
if hs==nil or type(hs.wear_clip)~="function"then return false end
return hs.wear_clip(o,p,name,frame)end
local function ak(bB,x,y,z,level)if OF.hordeshow~=nil and type(OF.hordeshow.voice_at)=="function"then
OF.hordeshow.voice_at(bB,x,y,z,level or 1,true)end
end
function G.draw_shrieker(o,p)shape(o,G.KINDS.shrieker)if p.state~=O.SCREAM then
p.screamed=nil
return
end
local ba=(p.t or 0)+(N()-(p.at or N()))ag(o,p,"of_hz_scream",math.min(G.SCREAM_TELL-1,math.floor(ba)))o.header.gfx.angle.x=0
if ba>=G.SCREAM_AT and not p.screamed then
p.screamed=true
ak("shriek",p.dx or p.x,(p.dy or p.y)+140,p.dz or p.z,1)G.ring_at(p.dx or p.x,(p.dy or p.y)+120,p.dz or p.z)end
end
function G.draw_puffcap(o,p)shape(o,G.KINDS.puffcap)
local sc=o.header.gfx.scale
if p.state==O.DEAD then
local aI=(p.t or 0)+(N()-(p.at or N()))ag(o,p,"of_hz_burst",math.min(39,math.floor(aI)))o.header.gfx.angle.x=0
if aI<G.BURST_POP then
local k=1+0.4*(aI/G.BURST_POP)^1.6+0.03*math.sin(aI*2.6)sc.x,sc.y,sc.z=sc.x*k,sc.y*(1+0.25*(k-1)),sc.z*k
else
if not p.popped then
p.popped=true
ak("burst",p.dx or p.x,(p.dy or p.y)+100,p.dz or p.z,1)end
local k=math.max(0.82,1-0.03*(aI-G.BURST_POP))sc.x,sc.y,sc.z=sc.x*k,sc.y*(0.7+0.3*k),sc.z*k
end
return
end
local b=1+0.035*math.sin(((p.id or 0)*11+N())*0.11)sc.x,sc.z=sc.x*b,sc.z*b
end
local function az(p)
local o2=p.o2
if o2==nil or o2.activeFlags==nil or o2.activeFlags==0 then
local a0=O.seat_for((p.id or 0)+1)o2=O.body_object(a0,p.dx or p.x,p.dy or p.y,p.dz or p.z)if o2==nil then return nil end
o2.oHealth=(p.id or 0)+1000
o2.oBehParams2ndByte=p.kind or 18
p.o2,p.seat2=o2,a0
OF.util.optional("obj_skip_interpolation",nil,o2)end
return o2
end
function G.draw_splitter(o,p)if p.legless then return end
if p.state==O.DEAD then
local bl=o.header.gfx.scale
bl.x,bl.y,bl.z=0,0,0
if p.o2~=nil and p.o2.activeFlags~=0 then
local s2=p.o2.header.gfx.scale
s2.x,s2.y,s2.z=0,0,0
end
if not p.splitSaid then
p.splitSaid=true
ak("split",p.dx or p.x,(p.dy or p.y)+90,p.dz or p.z,1)end
return
end
local aM=az(p)
local g=o.header.gfx
local yaw=(g.angle.y or 0)*math.pi/0x8000
local rx,rz=math.cos(yaw),-math.sin(yaw)
local seam=G.SPLIT_SEAM
local x,y,z=g.pos.x,g.pos.y,g.pos.z
g.pos.x,g.pos.z=x-rx*seam,z-rz*seam
g.angle.y=(g.angle.y+G.SPLIT_TURN)%0x10000
g.angle.z=-G.SPLIT_LEAN
if aM==nil then return end
local g2=aM.header.gfx
g2.pos.x,g2.pos.y,g2.pos.z=x+rx*seam,y,z+rz*seam
g2.angle.x,g2.angle.y,g2.angle.z=g.angle.x,(g.angle.y-2*G.SPLIT_TURN)%0x10000,G.SPLIT_LEAN
g2.scale.x,g2.scale.y,g2.scale.z=g.scale.x*0.95,g.scale.y*0.9,g.scale.z*0.95
g2.angle.x=(g2.angle.x or 0)+0x300
aM.oPosX,aM.oPosY,aM.oPosZ=g2.pos.x,g2.pos.y,g2.pos.z
local a1,aE=g.animInfo,g2.animInfo
local was=p.seat
p.seat=p.seat2 or p.seat
local aF=p.hzCycle
if OF.hordeshow~=nil and type(OF.hordeshow.wear)=="function"then
p.hzCycle=((p.hzCycle or 0)+9)%40
OF.hordeshow.wear(aM,p)end
p.seat,p.hzCycle=was,aF
if aE.curAnim==nil then aE.curAnim,aE.animID=a1.curAnim,a1.animID end
local flags=tonumber(g2.node.flags)or 0
if OF.util.has_flag(flags,GRAPH_RENDER_INVISIBLE or 16)then g2.node.flags=flags-(GRAPH_RENDER_INVISIBLE or 16)end
p.o2At=N()O.own_angles(aM)end
function G.draw_split_half(o,p)
local bn=o.header.gfx.scale
bn.x,bn.y,bn.z=0.92,0.92,0.92
p.halfAt=p.halfAt or N()
local bb=N()-p.halfAt
if bb<G.SPLIT_HOLD then
ag(o,p,(p.id%2==0)and"of_hz_split"or"of_hz_split_r",math.min(19,math.floor(bb)))o.header.gfx.angle.x=0
return
end
O.draw_crawler(o,p)end
local function al(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
end
local function aC(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y+100,z)if type(f)=="number"and f>-10000 then return f end
return y
end
function G.leap_clear(am,x,y,z)if math.abs(y-am.y)>160 then return false end
if not OF.hordemaps.clear_between(am.x,am.y+60,am.z,x,y+60,z)then return false end
local dx,dz=x-am.x,z-am.z
local d=math.sqrt(dx*dx+dz*dz)
local steps=math.max(1,math.floor(d/120))for i=0,steps do
local k=i/steps
if O.window_near(am.x+dx*k,am.y,am.z+dz*k,G.LEAP_WINDOW)~=nil then return false end
end
return true
end
function G.leaper_off(ab,why)if ab.state==O.DEAD then return end
local back=(why=="time"or why=="down"or why=="gone")and G.LEAP_OFF_BACK*0.5 or G.LEAP_OFF_BACK
local yaw=(ab.yaw or 0)*math.pi/0x8000
local tx,tz=ab.x-math.sin(yaw)*back,ab.z-math.cos(yaw)*back
if not OF.hordemaps.clear_between(ab.x,ab.y+40,ab.z,tx,ab.y+40,tz)then
tx,tz=ab.x-math.sin(yaw)*30,ab.z-math.cos(yaw)*30
end
ab.state,ab.t,ab.mark=O.LEAP,0,3
ab.offFrom,ab.offTo={ab.x,ab.z},{tx,tz}ab.leapAt=O.host.frame
end
function G.think_leaper(J)
local frame=O.host.frame
if J.state==O.DEAD then
J.mark=0
return
end
if J.state==O.PIN and J.pin==nil then
J.state,J.t,J.mark=O.CHASE,0,0
elseif J.state==O.PIN then
local bC=OF.util.local_from_global(J.pin.gi)
local m=bC~=nil and gMarioStates[bC]or nil
if m~=nil and m.pos~=nil then
local a=(J.pinYaw or 0)*math.pi/0x8000
J.x,J.y,J.z=m.pos.x+math.sin(a)*G.PIN_SIT,m.pos.y,m.pos.z+math.cos(a)*G.PIN_SIT
J.yaw=((J.pinYaw or 0)+0x8000)%0x10000
end
J.mark=0
return
end
if J.state==O.LEAP then
if J.mark==1 then
local x,y,z=X(J)if x~=nil and J.t<G.LEAP_TELL-10 then J.yaw=al(x-J.x,z-J.z)end
if J.t>=G.LEAP_TELL then
if x==nil or not G.leap_clear(J,x,y,z)then
J.state,J.t,J.mark,J.leapAt=O.CHASE,0,0,frame
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,frame
return
end
J.leapFrom,J.leapTo={J.x,J.y,J.z},{x,y,z}J.yaw=al(x-J.x,z-J.z)J.mark,J.t=2,0
end
elseif J.mark==2 then
local a,b=J.leapFrom,J.leapTo
local k=math.min(1,J.t/G.LEAP_AIR)
local d=math.sqrt((b[1]-a[1])^2+(b[3]-a[3])^2)J.x,J.z=a[1]+(b[1]-a[1])*k,a[3]+(b[3]-a[3])*k
J.y=a[2]+(b[2]-a[2])*k+(G.LEAP_ARC+d*0.1)*4*k*(1-k)if J.t>=G.LEAP_AIR then
J.y=aC(J.x,b[2],J.z)
local best,aU=nil,nil
for _,t in ipairs(O.targets())do
local dx,dz=t.m.pos.x-J.x,t.m.pos.z-J.z
local dd=math.sqrt(dx*dx+dz*dz)if dd<=G.LEAP_LAND and math.abs(t.m.pos.y-J.y)<150 and O.pin_ok(t.gi)and(best==nil or t.gi==J.target or dd<aU)then
best,aU=t,dd
end
end
if best~=nil then
J.pinYaw=al(a[1]-best.m.pos.x,a[3]-best.m.pos.z)if O.pin(J,best.gi,{style=0,frames=G.PIN_FRAMES,breakAt=G.PIN_BREAK,dps=G.PIN_DPS})then
J.target=best.gi
return
end
end
J.mark,J.t=3,0
J.offFrom,J.offTo={J.x,J.z},{J.x,J.z}J.leapAt=frame
end
elseif J.mark==3 then
local a,b=J.offFrom or{J.x,J.z},J.offTo or{J.x,J.z}
local k=math.min(1,J.t/G.LEAP_OFF)k=1-(1-k)*(1-k)J.x,J.z=a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k
J.y=aC(J.x,J.y,J.z)if J.t>=G.LEAP_OFF then
J.state,J.t,J.mark=O.CHASE,0,0
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,frame
end
else
J.state,J.t,J.mark=O.CHASE,0,0
end
return
end
J.mark=0
if J.state~=O.CHASE or frame-(J.leapAt or-9999)<G.LEAP_EVERY or(frame+J.id)%6~=0 then return end
local x,y,z=X(J)if x==nil or not O.pin_ok(J.target)then return end
local d=math.sqrt((x-J.x)^2+(z-J.z)^2)if d<G.LEAP_NEAR or d>G.LEAP_FROM or not G.leap_clear(J,x,y,z)then return end
J.state,J.t,J.mark=O.LEAP,0,1
J.yaw=al(x-J.x,z-J.z)end
function G.shield_scale(ay,bw,gi,aN,bD)if ay.doorless or aN=="head"or aN=="blast"then return 1 end
if aN=="gale"then
ay.doorless,ay.mark=true,2
ay.staggerTo=O.host.frame+G.SHIELD_STAGGER
return 1
end
local bE=gi~=nil and OF.util.local_from_global(gi)or nil
local m=bE~=nil and gMarioStates[bE]or nil
if m==nil or m.pos==nil then return 1 end
local a=(ay.yaw or 0)*math.pi/0x8000
local dx,dz=m.pos.x-ay.x,m.pos.z-ay.z
local d=math.sqrt(dx*dx+dz*dz)if d<1 then return G.SHIELD_TAKES end
local bo=(dx*math.sin(a)+dz*math.cos(a))/d
if bo>=math.cos(math.rad(G.SHIELD_ARC))then return G.SHIELD_TAKES end
return 1
end
function G.think_shieldbearer(ad)if ad.state==O.DEAD then return end
if ad.staggerTo~=nil then
if O.host.frame<ad.staggerTo then
if ad.state==O.CHASE then ad.speed=0 end
ad.stuckX,ad.stuckZ,ad.stuckAt=ad.x,ad.z,O.host.frame
return
end
ad.staggerTo,ad.mark=nil,1
ad.speed=ad.paceMine or ad.speed
end
pace(ad)end
function G.draw_leaper(o,p)shape(o,G.KINDS.leaper)
local g=o.header.gfx
local now=N()if p.state==O.PIN then
local bF=p.pinGi~=nil and OF.util.local_from_global(p.pinGi)or nil
local m=bF~=nil and gMarioStates[bF]or nil
if m~=nil and m.pos~=nil then
local face=m.faceAngle.y or 0
g.pos.x=m.pos.x+sins(face)*G.PIN_SIT
g.pos.z=m.pos.z+coss(face)*G.PIN_SIT
g.pos.y=m.pos.y
g.angle.y=(face+0x8000)%0x10000
o.oPosX,o.oPosY,o.oPosZ=g.pos.x,g.pos.y,g.pos.z
end
ag(o,p,"of_hz_leap_pin",(now+(p.id or 0)*5)%24)g.angle.x=0
p.leapSaid=nil
return
end
if p.state==O.LEAP then
local a2=now-(p.markAt or now)if p.mark==1 then
ag(o,p,"of_hz_leap_crouch",math.min(G.LEAP_TELL-1,math.floor(a2)))if p.leapSaid~=1 then
p.leapSaid=1
ak("hiss",p.dx or p.x,(p.dy or p.y)+40,p.dz or p.z,1)end
elseif p.mark==2 then
ag(o,p,"of_hz_leap_air",math.min(G.LEAP_AIR-1,math.floor(a2)))if p.leapSaid~=2 then
p.leapSaid=2
ak("lunge",p.dx or p.x,(p.dy or p.y)+60,p.dz or p.z,1)end
else
ag(o,p,"of_hz_leap_off",math.min(G.LEAP_OFF-1,math.floor(a2)))end
g.angle.x=0
return
end
p.leapSaid=nil
G.draw_low(o,p,false)end
G.SHIELD_BASH=22
function G.draw_shieldbearer(o,p)shape(o,G.KINDS.shieldbearer)
local g=o.header.gfx
if p.mark==2 and p.state==O.CHASE then
local bG=N()-(p.markAt or N())ag(o,p,"of_hz_shield_stagger",math.min(23,math.floor(bG)))g.angle.x=0
return
end
if(p.mark or 0)~=0 then return end
local st=p.state
if st==O.SWIPE or st==O.TEAR or st==O.VAULT then
local bd=(p.t or 0)+(N()-(p.at or N()))ag(o,p,"of_hz_shamble_shield",(p.id or 0)%40)if st==O.SWIPE then
local k=math.max(0,math.min(1,bd/O.SWIPE_END))
local a3=G.SHIELD_BASH*math.sin(math.pi*math.min(1,k*1.6))
local yaw=(g.angle.y or 0)g.pos.x,g.pos.z=g.pos.x+sins(yaw)*a3,g.pos.z+coss(yaw)*a3
g.angle.x=math.floor(0x500*math.sin(math.pi*math.min(1,k*1.6)))elseif st==O.TEAR then
g.angle.x=math.floor(0x300*math.abs(math.sin(bd*0.2)))end
end
end
G.RING_GEO="of_hz_fx_ring_geo"G.SPORE_GEO="of_hz_fx_spore_geo"
local FX={rings={},clouds={}}G.fx=FX
local function aO(name)FX.models=FX.models or{}if FX.models[name]==nil then
local ok,id=false,nil
if type(smlua_model_util_get_id)=="function"then ok,id=pcall(smlua_model_util_get_id,name)end
FX.models[name]=(ok and id~=nil)and id or false
end
return FX.models[name]or nil
end
local function aJ(name,x,y,z)
local m=aO(name)if m==nil or OF.slots==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,m,x,y,z,function(o)o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)if o~=nil then OF.util.optional("obj_skip_interpolation",nil,o)end
return o
end
local function ah(o)if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
local function aK(o,x,y,z,yaw,sx,sy,sz,a5)
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
o.oPosX,o.oPosY,o.oPosZ=x,y,z
g.angle.x,g.angle.y,g.angle.z=a5 or 0,yaw or 0,0
g.scale.x,g.scale.y,g.scale.z=sx,sy or sx,sz or sx
end
G.RING_FRAMES=26
function G.ring_at(x,y,z)
local o=aJ(G.RING_GEO,x,y,z)if o~=nil then table.insert(FX.rings,{o=o,x=x,y=y,z=z,at=N()})end
end
for key,U in pairs(G.KINDS)do
if key=="shrieker"then
U.think,U.draw,U.on_hit=G.think_shrieker,G.draw_shrieker,G.hit_shrieker
elseif key=="puffcap"then
U.think,U.draw=G.think_puffcap,G.draw_puffcap
elseif key=="splitter"then
U.think,U.draw,U.draw_legless=G.think_splitter,G.draw_splitter,G.draw_split_half
elseif key=="leaper"then
U.think,U.draw,U.on_unpin=G.think_leaper,G.draw_leaper,G.leaper_off
elseif key=="shieldbearer"then
U.think,U.draw,U.damage_scale=G.think_shieldbearer,G.draw_shieldbearer,G.shield_scale
U.walk_of=function(p)if(p.mark or 0)~=0 then return"of_hz_shamble",40 end return nil end
elseif key=="porter"then
U.think,U.draw=G.think_porter,G.draw_porter
elseif key=="spitter"then
U.think,U.draw=G.think_spitter,G.draw_spitter
elseif key=="ember"then
U.think=G.think_ember
U.draw=function(o,p)G.draw_low(o,p,true)end
else
U.draw=function(o,p)G.draw_low(o,p,false)end
end
O.register_kind(key,U)end
G.SPECIAL_ROUNDS={{name="Ember Night",share=0.55,mix={ember=1.0}},{name="Shriek and Run",share=0.85,mix={shrieker=0.06,fusewalker=0.25}},{name="The Porters' Shift",share=0.9,mix={porter=0.18,fusewalker=0.1}},{name="Spore Season",share=0.8,mix={puffcap=0.25,splitter=0.1}},{name="Embers and Ash",share=0.8,mix={ember=0.5,fusewalker=0.15}},{name="Shield Wall",share=0.85,mix={shieldbearer=0.2,leaper=0.06}},{name="The Bile Choir",share=0.9,mix={spitter=0.12,porter=0.1,fusewalker=0.15}},}G.BOSS_EVERY=3
G.BOSS_ROUND={name="The Lantern Warden",sub="the boss round - break his lantern",share=0.6,mix={},boss="warden"}G.BOSS_AT=#G.SPECIAL_ROUNDS+1
function G.special_at(n)if O.KINDS.warden==nil then
local which=((n-1)%#G.SPECIAL_ROUNDS)+1
return G.SPECIAL_ROUNDS[which],which
end
if n%G.BOSS_EVERY==0 then return G.BOSS_ROUND,G.BOSS_AT end
local a6=n-math.floor(n/G.BOSS_EVERY)
local which=((a6-1)%#G.SPECIAL_ROUNDS)+1
return G.SPECIAL_ROUNDS[which],which
end
G.FEW=3
G.ORDINARY={{kind="fusewalker",from=4,fromFew=3,share=0.08},{kind="shrieker",from=6,fromFew=5,share=0.03,one=true},{kind="puffcap",from=7,fromFew=6,share=0.05},{kind="porter",from=8,fromFew=8,share=0.04},{kind="splitter",from=9,fromFew=8,share=0.05},{kind="shieldbearer",from=10,fromFew=9,share=0.04},{kind="spitter",from=11,fromFew=10,share=0.04,one=true},{kind="leaper",from=12,fromFew=11,share=0.04,one=true,oneBelow=4},}G.DANGEROUS={porter=true,leaper=true,shieldbearer=true,warden=true}G.DANGER_FROM,G.DANGER_MOST=4,2
function G.from_for(row,players)return(players or 1)<=G.FEW and(row.fromFew or row.from)or row.from
end
function G.danger_ok(key,aG,players)if not G.DANGEROUS[key]or(players or 1)>=G.DANGER_FROM then return true end
local n=0
for k,c in pairs(aG)do if G.DANGEROUS[k]then n=n+c end end
if n>=G.DANGER_MOST then return false end
if(players or 1)<=1 and((key=="porter"and(aG.leaper or 0)>0)or(key=="leaper"and(aG.porter or 0)>0))then
return false
end
return true
end
G.SPECIAL_FIRST,G.SPECIAL_GAP=5,{4,6}
function G.plan_specials(bp,aP,plan)plan=plan or{}aP=aP or math.random
if#plan==0 then plan[1]=G.SPECIAL_FIRST end
while plan[#plan]<(bp or 0)do
plan[#plan+1]=plan[#plan]+aP(G.SPECIAL_GAP[1],G.SPECIAL_GAP[2])end
return plan
end
function G.special_for(r)r=r or 0
if r<G.SPECIAL_FIRST then return nil end
K.plan=G.plan_specials(r,nil,K.plan)for n,at in ipairs(K.plan)do
if at==r then return G.special_at(n)end
if at>r then break end
end
return nil
end
function G.special_now()
local text=gGlobalSyncTable[G.SPEC_KEY]if type(text)~="string"then return nil end
local r,at=string.match(text,"^(%d+) (%d+)$")
local _,round=OF.horde.state()if tonumber(r)~=round then return nil end
if tonumber(at)==G.BOSS_AT then return G.BOSS_ROUND end
return G.SPECIAL_ROUNDS[tonumber(at)or 0]end
local function aq()
local out,total={},0
for _,aV in ipairs(O.host.list)do
if aV.kind~="walker"and aV.state~=O.DEAD then
out[aV.kind]=(out[aV.kind]or 0)+1
total=total+1
end
end
return out,total
end
function G.spawn_kind(round,aQ)
local spec=G.special_for(round)
local ao,total=aq()if spec~=nil then
local at=0
local keys={}for key in pairs(spec.mix)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
at=at+spec.mix[key]if aQ<at then
if key=="porter"and(ao.porter or 0)>=math.max(2,math.floor(#OF.horde.roster()/4)+1)then
return nil
end
if key=="spitter"and(ao.spitter or 0)>=2 then return nil end
if O.KINDS[key]==nil or not G.danger_ok(key,ao,lobby())then return nil end
return key
end
end
return nil
end
local players=lobby()if total>=G.special_most(players)then return nil end
local at=0
for _,o in ipairs(G.ORDINARY)do
local from=G.from_for(o,players)if(round or 0)>=from and O.KINDS[o.kind]~=nil then
local share=math.min(o.share*2,o.share+0.005*(round-from))if aQ>=at and aQ<at+share then
if o.one and(o.oneBelow==nil or players<o.oneBelow)and(ao[o.kind]or 0)>=1 then return nil end
if not G.danger_ok(o.kind,ao,players)then return nil end
return o.kind
end
at=at+share
end
end
return nil
end
function G.count_scale(round)
local spec=G.special_for(round)return spec~=nil and spec.share or 1
end
function G.hand_save()return{pools=K.pools,spec=K.spec,plan=K.plan}end
function G.hand_load(t)K.pools,K.spec,K.plan,K.said=t.pools or{},t.spec,t.plan,nil
return true
end
function G.host_frame()if not OF.gamemodes.room_hand()then return end
local _,round=OF.horde.state()
local phase=OF.horde.state()
local spec,at=G.special_for(round)
local want=(spec~=nil and phase==OF.horde.ACTIVE)and(round.." "..at)or nil
if want~=nil and K.spec~=want then
K.spec=want
OF.util.publish(G.SPEC_KEY,want)end
local W=OF.hzwarden
if W~=nil and type(W.host_frame)=="function"then
W.host_frame(round,spec~=nil and spec.boss~=nil and phase==OF.horde.ACTIVE)end
local now=N()
local changed=false
for i=#K.pools,1,-1 do
if now-K.pools[i].at>G.POOL_FRAMES then
table.remove(K.pools,i)changed=true
end
end
if changed then ai()end
end
function G.frame()
local bq=N()for _,p in pairs(O.puppets or{})do
local a4=p.o2
if a4~=nil and a4.activeFlags~=nil and a4.activeFlags~=0 and p.o2At~=bq then
local flags=tonumber(a4.header.gfx.node.flags)or 0
local bf=GRAPH_RENDER_INVISIBLE or 16
if not OF.util.has_flag(flags,bf)then a4.header.gfx.node.flags=flags+bf end
end
end
local text=gGlobalSyncTable[G.SPIT_KEY]
local now=N()
local ap={}if type(text)=="string"then
for kind,x,y,z,at in string.gmatch(text,"([A-Z]?)(%-?%d+),(%-?%d+),(%-?%d+),(%d+)")do
ap[#ap+1]={kind=kind~=""and kind or nil,x=tonumber(x),y=tonumber(y),z=tonumber(z),at=tonumber(at)}end
end
G.clouds_frame(ap,now)for _,p in ipairs(ap)do
local key=p.at..":"..p.x
if p.kind~=nil then
K.drawn[key]=K.drawn[key]or now
elseif not K.drawn[key]then
K.drawn[key]=now
if OF.util.asks(OF.foes,"mark")then OF.foes.mark(p.x,p.y,p.z,G.POOL_REACH,G.POOL_FRAMES,3)end
if OF.util.asks(OF.foes,"flame")then
for i=0,3 do
local a=i*math.pi/2
OF.foes.flame(p.x+math.cos(a)*40,p.y+4,p.z+math.sin(a)*40,30,0.7,0.5,true)end
end
OF.util.optional("play_sound",nil,SOUND_OBJ_FLAME_BLOWN,gGlobalSoundSource)end
end
for key,at in pairs(K.drawn)do
if now-at>G.POOL_FRAMES+60 then K.drawn[key]=nil end
end
local m=gMarioStates[0]if m==nil or m.pos==nil or OF.horde.life(0)~="a"or now-K.stungAt<30 then return end
for _,p in ipairs(ap)do
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
local aW=p.kind=="S"and G.SPORE_REACH or G.POOL_REACH
local br=p.kind=="S"and 220 or 80
if dx*dx+dz*dz<=aW*aW and m.pos.y-p.y<br and p.y-m.pos.y<80 then
K.stungAt=now
OF.horde.swiped(p.kind=="S"and G.SPORE_STING or G.POOL_STING,p.x,p.z)break
end
end
end
function G.clouds_frame(aX,now)
local live={}for _,p in ipairs(aX)do
if p.kind=="S"then
local key=p.at..":"..p.x
live[key]=true
local c=FX.clouds[key]if c==nil then
c={x=p.x,y=p.y,z=p.z,born=now,parts={}}for i=1,3 do c.parts[i]=aJ(G.SPORE_GEO,p.x,p.y,p.z)end
FX.clouds[key]=c
end
local av=now-c.born
local aR=math.min(1,av/14)^0.6
local bs=math.max(0,math.min(1,(G.SPORE_FRAMES-av)/30))for i,o in ipairs(c.parts)do
if ah(o)then
local s=0.25*(0.55+0.2*i)*(0.3+0.7*aR)*(0.5+0.5*bs)
local yaw=(av*(40+i*23)+i*21000)%0x10000
aK(o,c.x+math.sin(i*2.1)*30*aR,c.y+10+i*22+av*0.25,c.z+math.cos(i*2.1)*30*aR,yaw,s*1.1,s*(0.8+0.1*math.sin(av*0.08+i)),s*1.1)end
end
if av%6==0 and OF.util.asks(OF.foes,"mark")and av<20 then
OF.foes.mark(c.x,c.y+4,c.z,G.SPORE_REACH,G.SPORE_FRAMES-av,2)end
end
end
for key,c in pairs(FX.clouds)do
if not live[key]then
for _,o in ipairs(c.parts)do
if ah(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
FX.clouds[key]=nil
end
end
for i=#FX.rings,1,-1 do
local r=FX.rings[i]
local bg=now-r.at
if bg>G.RING_FRAMES or not ah(r.o)then
if ah(r.o)then OF.util.optional("obj_mark_for_deletion",nil,r.o)end
table.remove(FX.rings,i)else
local t=bg/G.RING_FRAMES
aK(r.o,r.x,r.y-60*t,r.z,0,0.25*(0.3+14*t),0.25,0.25*(0.3+14*t))r.o.header.gfx.scale.y=0.25*(1-t)*3
end
end
local m=gMarioStates[0]K.haze=0
if m~=nil and m.pos~=nil then
for _,p in ipairs(aX)do
if p.kind=="S"then
local d=math.sqrt((m.pos.x-p.x)^2+(m.pos.z-p.z)^2)if d<G.SPORE_REACH*1.3 and math.abs(m.pos.y-p.y)<260 then
K.haze=math.max(K.haze,1-math.max(0,d-G.SPORE_REACH)/(G.SPORE_REACH*0.3))end
end
end
end
end
G.HAZE={156,176,92,120}
function G.hud(bJ,sw,sh)
local k=K.haze or 0
if k<=0 then return end
local now=N()
local a=G.HAZE[4]*k*(0.8+0.2*math.sin(now*0.15))
OF.util.rect(0,0,sw,sh,G.HAZE[1],G.HAZE[2],G.HAZE[3],math.floor(a))
local e=math.floor(sh*0.12)
OF.util.rect(0,0,sw,e,G.HAZE[1]-30,G.HAZE[2]-30,G.HAZE[3]-20,math.floor(a*0.8))
OF.util.rect(0,sh-e,sw,e,G.HAZE[1]-30,G.HAZE[2]-30,G.HAZE[3]-20,math.floor(a*0.8))end
function G.stand_down()K.pools,K.drawn,K.spec,K.said,K.stungAt,K.plan={},{},nil,nil,-99,nil
K.haze=0
G.clouds_frame({},N())if OF.util.is_host()then
if gGlobalSyncTable[G.SPEC_KEY]~=nil then OF.util.publish(G.SPEC_KEY,nil)end
if gGlobalSyncTable[G.SPIT_KEY]~=nil then OF.util.publish(G.SPIT_KEY,nil)end
end
end
OF.horde.plug("kinds",{frame=function()G.frame()end,hud=function(bH,bK,bL)G.hud(bH,bK,bL)end,host_frame=function()G.host_frame()end,stand_down=function()G.stand_down()end,spawn_kind=function(round,bt)return G.spawn_kind(round,bt)end,count_scale=function(round)return G.count_scale(round)end,})
function G.ready()return type(G.spawn_kind)=="function"and O.KINDS.porter~=nil
end
