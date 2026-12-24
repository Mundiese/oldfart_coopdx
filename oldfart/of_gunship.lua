OF=OF or{}
OF.gunship=OF.gunship or{}
local gunship=OF.gunship
local G=gunship
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local J=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function N()return OF.sky end
local function hits()return OF.hits end
local function aj()return OF.arms end
local function input()return OF.input end
local function aa()return OF.camfeel end
local function T()return OF.notify end
local function spawner()return OF.spawner end
local function tank()return OF.tank end
local function a3()return OF.rides end
local function aT()return OF.cheats end
local function aZ()return OF.powerups end
local function looks()return OF.looks end
local function ax()return OF.quickslots end
local function engine()return OF.engine end
local function gamemodes()return OF.gamemodes end
local function hud()return OF.hud end
local function bb()return OF.forgeix end
local function aq(i)
return not OF.groups.affects(i or 0)
end
local function aU(m,list,bD,cm,cn,free)
local FP=OF.forgeplay
if FP==nil or type(FP.ride_door)~="function"then return nil end
return FP.ride_door(m,list,bD,cm,cn,free)
end
local function b_(o,x,y,z,yaw)
if OF.forge~=nil and type(OF.forge.move_thing)=="function"then
OF.forge.move_thing(o,x,y,z,yaw)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oMoveAngleYaw=x,y,z,yaw,yaw
end
if OF.forge~=nil and type(OF.forge.publish_at)=="function"then OF.forge.publish_at(o,"gunship")end
end
local function a4(o)return tonumber(o.oSyncID)or 0 end
local function av(data)OF.util.send_all(data)end
local function ai(data)OF.util.send_all_unreliable(data)end
local function ag(name,spec,fn)return OF.packet_kind(name,spec,fn)end
local function P(word)return OF.lang.t(word)end
local function aE(...)
local mod=rawget(_G,"OF")
local A=mod~=nil and mod.arms or nil
if A~=nil and type(A.ray_wall)=="function"then return A.ray_wall(...)end
return J.optional("collision_find_surface_on_ray",nil,...)
end
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function now()return get_global_timer~=nil and get_global_timer()or 0 end
local function R(v,lo,hi)if v<lo then return lo elseif v>hi then return hi end return v end
local function U(a)return math.floor(a*32768/math.pi+0.5)%65536 end
local function aF(a)
while a>math.pi do a=a-2*math.pi end
while a<-math.pi do a=a+2*math.pi end
return a
end
G.NAME="AC-130"
G.K=4
G.SHAPE={gearDown=44*4,props={{72*4,14*4,74*4},{140*4,14*4,74*4}},
guns={{116,12,248},{112,12,64},{140,-8,-176}}}
G.MODELS={body="of_ac130_geo",parked="of_ac130_parked_geo",prop="of_ac130_prop_geo"}
G.FLY={min=30,cruise=40,top=54,accel=0.35,drag=0.25,turn=0.018,climb=0.012,
pitchMax=0.38,bankK=22,bankMax=0.55,ground=260,ceiling=9000,edge=7600}
local ay=0.8
G.ORBIT={r=2600,up=2400,steer=0.9,hold=0.012,clear=1500}
G.ARMOUR=64
G.DOOR={reach=700,lo=-300,hi=500}
G.WEAPONS={
{key="25",name="25 mm",gap=3,spread=70,units=4,power=1,blast=0,zoom=0.62},
{key="40",name="40 mm",gap=24,speed=230,units=10,power=2,blast=300,zoom=0.48},
{key="105",name="105 mm",gap=150,speed=170,units=28,power=4,blast=1000,zoom=0.36},
}
G.REACH=16000
G.AIM_VIEW={2400,1700,1150}
G.AIM={speed=70,mouse=3.2,most=9000}
local function aD(o)
if o==nil then return end
local aN=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if aN~=nil and not J.has_flag(aN.flags or 0,hidden)then
aN.flags=(aN.flags or 0)+hidden
end
o.oInteractType=0
o.oIntangibleTimer=-1
end
G.BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,aD,nil,"of gunship")
G.ACT=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INVULNERABLE or 0)
|(ACT_FLAG_INTANGIBLE or 0))
function G.pack(anchor,b0,bE,ground,bf,bg)
return(anchor or 0)*64+(b0 or 0)*32+(bE and 16 or 0)+(ground and 8 or 0)
+((bf or 1)-1)*2+(bg and 1 or 0)
end
function G.unpack(arg)
arg=math.floor(tonumber(arg)or 0)
local anchor=math.floor(arg/64)
local r=arg%64
return{anchor=anchor,seat=math.floor(r/32),orbit=math.floor(r/16)%2==1,
ground=math.floor(r/8)%2==1,weapon=math.floor(r/2)%4+1,firing=r%2==1}
end
local bh={}
G.kept={}
function G.anchors()
if G.BHV==nil then return bh end
local a_=now()
if G.objs==nil or a_-(G.scannedAt or-99)>=10 or a_<(G.scannedAt or 0)then
G.scannedAt=a_
local a0={}
local o=J.optional("obj_get_first_with_behavior_id",nil,G.BHV)
local guard=0
while o~=nil and guard<32 do
guard=guard+1
a0[#a0+1]=o
o=J.optional("obj_get_next_with_same_behavior_id",nil,o)
end
G.objs=a0
end
if#G.objs==0 then return bh end
local out={}
for _,o in ipairs(G.objs)do
if(o.activeFlags or 0)~=0 then
local b6=a4(o)
out[#out+1]={o=o,id=b6,x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw or 0,
kind="gunship"}
end
end
return out
end
local me=nil
local O=nil
G.shells,G.flights,G.puffs={},{},{}
local ao={G.shells,G.flights}
function G.mine()return me end
function G.flight()return O end
function G.anchor_of_mine()return me~=nil and me.anchor or nil end
function G.aboard(anchor)
local out={}
if G.ACT==nil then return out end
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and np~=nil and np.connected and m.action==G.ACT then
local st=G.unpack(m.actionArg)
if i==0 and me~=nil then st.anchor,st.seat=me.anchor,me.seat end
if anchor==nil or st.anchor==anchor then out[#out+1]={i=i,seat=st.seat,st=st}end
end
end
return out
end
function G.in_seat(id,b1)
for _,e in ipairs(G.aboard(id))do
if e.seat==b1 then return e.i end
end
return nil
end
function G.crew_seats(id)
local out={}
for _,e in ipairs(G.aboard(id))do out[e.i]=true end
return out
end
function G.parked()
local out={}
for _,a in ipairs(G.anchors())do
if#G.aboard(a.id)==0 and not(asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))then
out[#out+1]=a
end
end
return out
end
local function aV(a)
if asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id)then return false end
local on=G.aboard(a.id)
if#on>=2 then return false end
for _,e in ipairs(on)do
if not e.st.ground then return false end
end
return true
end
function G.door_of(m)
return aU(m,G.anchors(),G.DOOR.reach,G.DOOR.lo,G.DOOR.hi,aV)
end
function G.use_label(m)
if me~=nil or G.ACT==nil then return nil end
local a=G.door_of(m)
if a==nil then return nil end
local word=G.in_seat(a.id,0)==nil and"Get in (pilot)"or"Get in (gunner)"
return{x=a.x,y=a.y,z=a.z,up=520,word=word}
end
function G.ride_label(m)
if me==nil or m==nil or m.action~=G.ACT then return nil end
local alone=true
for _,e in ipairs(G.aboard(me.anchor))do
if e.i~=0 then alone=false end
end
if not alone then return{word="Get out",glyph="use"}end
return{word="Get out",glyph="use",
also={word=me.seat==0 and"Gunner's seat"or"Pilot's seat",glyph="sprint"}}
end
function G.board_door(m)
if me~=nil or m==nil or m.playerIndex~=0 or G.ACT==nil or aq(0)then return nil end
local a=G.door_of(m)
if a==nil then return nil end
return{x=a.x,y=a.y,z=a.z,a=a,up=520,
word=G.in_seat(a.id,0)==nil and"Get in (pilot)"or"Get in (gunner)"}
end
function G.board(m,d)
local a=d~=nil and d.a or nil
G.lastTry=a~=nil and"door"or"no door"
if a==nil then return false end
return G.enter(m,a,G.in_seat(a.id,0)==nil and 0 or 1)
end
function G.try_enter(m)
return J.asks(a3(),"frame")and a3().frame(m)or false
end
function G.enter(m,a,a1)
local ak=G.kept[a.id]or{x=a.x,y=a.y,z=a.z,yaw=a.yaw or 0}
me={anchor=a.id,o=a.o,seat=a1,home=ak,weapon=1,fireAt=0,armour=G.ARMOUR,
aim=nil,cam=nil,enteredAt=now()}
local yaw=(ak.yaw or 0)/32768*math.pi
local bF=G.flier_of(a.id)
if bF==nil then
O={x=ak.x,y=ak.y+G.SHAPE.gearDown,z=ak.z,yaw=yaw,pitch=0,bank=0,speed=0,
orbit=nil,ground=true}
else
O=nil
end
m.pos.x,m.pos.y,m.pos.z=ak.x,ak.y+G.SHAPE.gearDown,ak.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.y=U(yaw)
set_mario_action(m,G.ACT,G.pack(a.id,a1,false,true,1,false))
J.optional("play_sound",nil,SOUND_GENERAL_METAL_POUND or 0,m.marioObj.header.gfx.cameraToObject)
if asks(T(),"show")then
if a1==0 then
T().show(P("AC-130 pilot: A throttle (and take off), stick flies, Z orbits, X swaps seats, Y gets out"),
"info",6)
else
T().show(P("AC-130 gunner: stick or mouse aims, R fires, Z changes guns, X swaps seats, Y gets out"),
"info",6)
end
end
G.entered=(G.entered or 0)+1
return true
end
function G.exit(m,why)
if me==nil then return false end
local was=me
local co,py,cp,b2=G.pose(was.anchor)
me,O=nil,nil
G.lastExit=why
G.leftAt=now()
if asks(N(),"grab_mouse")then N().grab_mouse(false)end
if m~=nil and m.action==G.ACT then
local ground=J.optional("find_floor_height",nil,m.pos.x,m.pos.y+100,m.pos.z)
local high=type(ground)~="number"or m.pos.y-ground>400
local yaw=(m.faceAngle.y or 0)/32768*math.pi
local bi=high and 560 or 420
m.pos.x=m.pos.x+math.cos(yaw)*bi
m.pos.z=m.pos.z-math.sin(yaw)*bi
m.pos.y=m.pos.y-(high and 260 or 0)
m.vel.x,m.vel.y,m.vel.z=0,0,0
set_mario_action(m,high and(ACT_FREEFALL or ACT_JUMP)or(ACT_IDLE or ACT_FREEFALL),0)
m.peakHeight=m.pos.y
G.soft=high
if J.camera_behind_soon~=nil then J.camera_behind_soon()end
end
if why~="wreck"and was.anchor~=nil and#G.aboard(was.anchor)==0 then
G.kept[was.anchor]=nil
G.park(was,co,py,cp,b2)
end
return true
end
function G.park(was,x,y,z,yaw)
local o=was.o
if x==nil or o==nil or(tonumber(o.activeFlags)or 0)==0
or a4(o)~=was.anchor then return false end
local floor=J.optional("find_floor_height",nil,x,y+100,z)
if type(floor)~="number"or floor<-10000 then return false end
local a5=U(yaw or 0)
G.parkedAt={x=x,y=floor,z=z,yaw=a5}
b_(o,x,floor,z,a5)
return true
end
function G.flier_of(id)
local p=G.in_seat(id,0)
if p~=nil then return p end
return G.in_seat(id,1)
end
local function aO(yaw,a6)
local c=math.cos(a6)
return math.sin(yaw)*c,math.sin(a6),math.cos(yaw)*c
end
local function az(yaw)return math.cos(yaw),-math.sin(yaw)end
function G.orbit_start(f)
local cq,cr=az(f.yaw)
local bG,cz=f.x,f.z
for k=0,6 do
local r=G.ORBIT.r*(1-k/7)
local tx,tz=f.x+cq*r,f.z+cr*r
local h=J.optional("find_floor_height",nil,tx,f.y+200,tz)
local w=J.optional("find_water_level",nil,tx,tz)
if type(h)=="number"and h>-10000 and math.abs(tx)<G.FLY.edge and math.abs(tz)<G.FLY.edge
and not(type(w)=="number"and w>h)then
bG,cz=tx,tz
break
end
end
local r=math.max(1200,math.sqrt((f.x-bG)^2+(f.z-cz)^2))
local top=-10000
for k=0,15 do
local a=k*math.pi/8
for _,rr in ipairs({r,r*0.5,0})do
local h=J.optional("find_floor_height",nil,bG+math.cos(a)*rr,9000,cz+math.sin(a)*rr)
if type(h)=="number"and h>top then top=h end
end
end
local b7=math.max(f.y,top+G.ORBIT.clear)
f.orbit={x=bG,z=cz,r=r,y=b7}
G.orbits=(G.orbits or 0)+1
return f.orbit
end
function G.plane_rates()
local S=N()or{}
local k=math.pi/0x8000
return{pitch=(S.PITCH_RATE or 0x1C0)*k,level=(S.LEVEL or 0xA0)*k,
pitchMax=math.min(ay,(S.PITCH_MAX or 0x31C7)*k),yaw=(S.YAW_RATE or 0x260)*k,
ease=(S.YAW_EASE or 0x38)*k,bankK=S.BANK_K or 12,bankMax=(S.BANK_MAX or 0x2700)*k}
end
function G.fly(f,al)
local F=G.FLY
local turn,climb,aw=0,0,false
if al~=nil then turn,climb,aw=al.turn or 0,al.climb or 0,al.throttle==true end
if f.ground then
if aw then f.speed=f.speed+F.accel*1.2 else f.speed=math.max(0,f.speed-F.drag*2)end
f.yaw=f.yaw+turn*F.turn*0.4*math.min(1,f.speed/F.min)
local dx,_,dz=aO(f.yaw,0)
f.x,f.z=f.x+dx*f.speed,f.z+dz*f.speed
local g=J.optional("find_floor_height",nil,f.x,f.y+200,f.z)
if type(g)=="number"and g>-10000 then f.y=g+G.SHAPE.gearDown end
f.pitch,f.bank=0,0
if f.speed>=F.min then
f.ground=false
f.pitch=0.22
G.tookOff=(G.tookOff or 0)+1
end
return f
end
if f.orbit~=nil and al~=nil and(math.abs(turn)>0.25 or math.abs(climb)>0.25)and not al.orbitHeld then
turn,climb=0,0
end
local aL=nil
if f.orbit~=nil then
local b8=f.orbit
local rx,rz=f.x-b8.x,f.z-b8.z
local d=math.max(1,math.sqrt(rx*rx+rz*rz))
rx,rz=rx/d,rz/d
local bd=math.atan(rz,-rx)
aL=bd+R((d-b8.r)/b8.r*G.ORBIT.steer,-0.6,0.6)
local b9=aF(aL-f.yaw)
turn=R(b9/(F.turn*6),-1,1)
climb=R((b8.y-f.y)/600,-1,1)
f.speed=f.speed+(F.cruise-f.speed)*0.05
else
local top=aw and F.top or F.cruise
if f.speed<top then f.speed=math.min(top,f.speed+F.accel)else f.speed=math.max(top,f.speed-F.drag)end
end
f.speed=math.max(F.min,f.speed)
if f.orbit==nil and al~=nil and al.sx~=nil then
local bj=G.plane_rates()
if al.sy~=0 then f.pitch=f.pitch-al.sy*bj.pitch
elseif f.pitch>0 then f.pitch=math.max(0,f.pitch-bj.level)
else f.pitch=math.min(0,f.pitch+bj.level)end
f.pitch=R(f.pitch,-bj.pitchMax,bj.pitchMax)
local want=-al.sx*bj.yaw
f.yawVel=f.yawVel or 0
if f.yawVel<want then f.yawVel=math.min(want,f.yawVel+bj.ease)
elseif f.yawVel>want then f.yawVel=math.max(want,f.yawVel-bj.ease)end
f.yaw=aF(f.yaw+f.yawVel)
f.bank=R(-f.yawVel*bj.bankK,-bj.bankMax,bj.bankMax)
else
f.yawVel=0
f.yaw=aF(f.yaw+turn*F.turn)
f.pitch=R(f.pitch+(climb*F.pitchMax-f.pitch)*0.06,-F.pitchMax,F.pitchMax)
f.bank=f.bank+(R(-turn*F.turn*F.bankK,-F.bankMax,F.bankMax)-f.bank)*0.08
end
local dx,dy,dz=aO(f.yaw,f.pitch)
local nx,ny,nz=f.x+dx*f.speed,f.y+dy*f.speed,f.z+dz*f.speed
local g=J.optional("find_floor_height",nil,nx,ny+400,nz)
if type(g)=="number"and g>-10000 and ny<g+F.ground then
ny=g+F.ground
f.pitch=math.max(f.pitch,0.2)
end
local wall=J.optional("collision_find_surface_on_ray",nil,f.x,f.y,f.z,dx*900,dy*900,dz*900)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
f.pitch=math.max(f.pitch,0.3)
f.yaw=aF(f.yaw+F.turn*2)
nx,nz=f.x,f.z
end
local under=J.optional("find_floor_height",nil,nx,9000,nz)
if math.abs(nx)>F.edge or math.abs(nz)>F.edge or not(type(under)=="number"and under>-10000)then
f.yaw=aF(f.yaw+F.turn*2)
nx,nz=R(nx,-F.edge,F.edge),R(nz,-F.edge,F.edge)
end
f.x,f.y,f.z=nx,math.min(ny,F.ceiling),nz
return f
end
function G.muzzle(w,x,y,z,yaw,bH,bank)
local g=G.SHAPE.guns[w]or G.SHAPE.guns[1]
local sky=N()
if sky~=nil and type(sky.plane_point)=="function"then
local ox,oy,oz=sky.plane_point(g[1],g[2],g[3],U(-bH),U(yaw),U(bank))
return x+ox,y+oy,z+oz
end
local cs,ct=az(yaw)
return x+cs*g[1]+math.sin(yaw)*g[3],y+g[2],z+ct*g[1]+math.cos(yaw)*g[3]
end
function G.pose(anchor)
if O~=nil and me~=nil and me.anchor==anchor then return O.x,O.y,O.z,O.yaw,O.pitch,O.bank end
local i=G.flier_of(anchor)
local m=i~=nil and gMarioStates[i]or nil
if m==nil then return nil end
local yaw=(m.faceAngle.y or 0)/32768*math.pi
local bI=-(((m.faceAngle.x or 0)+32768)%65536-32768)/32768*math.pi
local bank=(((m.faceAngle.z or 0)+32768)%65536-32768)/32768*math.pi
return m.pos.x,m.pos.y,m.pos.z,yaw,bI,bank
end
G.PACKET_SHOT="gsshot"
G.PACKET_BOOM="gsboom"
G.PACKET_WRECK="gswreck"
function G.fire(m,w)
local W=G.WEAPONS[w]
if W==nil or me==nil or me.aim==nil then return false end
local t=now()
if t<(me.fireAt or 0)then return false end
me.fireAt=t+W.gap
local x,y,z,yaw,bJ,bank=G.pose(me.anchor)
if x==nil then return false end
local mx,my,mz=G.muzzle(w,x,y,z,yaw,bJ,bank)
local bK,ty,bL=me.aim.x,me.aim.y,me.aim.z
me.shots=(me.shots or 0)+1
if W.spread~=nil and W.spread>0 then
local k=me.shots
bK=bK+math.sin(k*2.399)*W.spread
bL=bL+math.cos(k*1.711)*W.spread
end
local dx,dy,dz=bK-mx,ty-my,bL-mz
local l=math.max(1,math.sqrt(dx*dx+dy*dy+dz*dz))
dx,dy,dz=dx/l,dy/l,dz/l
G.fired=(G.fired or 0)+1
G.flash(mx,my,mz,w)
G.sound(w,mx,my,mz,true)
if W.speed==nil then
local ae=math.min(G.REACH,l+400)
local wall=aE(mx,my,mz,dx*ae,dy*ae,dz*ae)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local hx,hy,hz=wall.hitPos.x-mx,wall.hitPos.y-my,wall.hitPos.z-mz
ae=math.sqrt(hx*hx+hy*hy+hz*hz)
end
local H=hits()
local aG=H~=nil and type(H.ray)=="function"
and H.ray(mx,my,mz,dx,dy,dz,ae,{pad=40,skipSeats=G.crew_seats(me.anchor)})or nil
local ex,ey,ez=mx+dx*ae,my+dy*ae,mz+dz*ae
if aG~=nil then
ex,ey,ez=aG.x,aG.y,aG.z
H.land(aG,W.power,W.units,mx,my,mz,H.SHOOTER.gunship,false)
me.markAt,me.markKind=t,aG.kind
end
if asks(aT(),"show_a_shot")then aT().show_a_shot(mx,my,mz,ex,ey,ez,nil)end
G.impact(ex,ey,ez)
if aG==nil and wall~=nil and wall.surface~=nil then G.strike_blocks(ex,ey,ez,G.BLOCK_REACH)end
if me.shots%4==0 then
ai({ofp=G.PACKET_SHOT,x=math.floor(mx),y=math.floor(my),z=math.floor(mz),
u=math.floor(ex),v=math.floor(ey),w=math.floor(ez),k=w})
end
return true
end
local s={x=mx,y=my,z=mz,vx=dx*W.speed,vy=dy*W.speed,vz=dz*W.speed,w=w,age=0,
life=math.ceil(l/W.speed)+40,mine=true,anchor=me.anchor}
G.shells[#G.shells+1]=s
av({ofp=G.PACKET_SHOT,x=math.floor(mx),y=math.floor(my),z=math.floor(mz),
u=math.floor(bK),v=math.floor(ty),w=math.floor(bL),k=w})
return true
end
function G.hear_shot(data)
if type(data)~="table"then return false end
local W=G.WEAPONS[data.k]
if W==nil then return false end
G.flash(data.x,data.y,data.z,data.k)
G.sound(data.k,data.x,data.y,data.z,false)
if W.speed==nil then
G.impact(data.u,data.v,data.w)
return true
end
local dx,dy,dz=data.u-data.x,data.v-data.y,data.w-data.z
local l=math.max(1,math.sqrt(dx*dx+dy*dy+dz*dz))
if#G.flights>=24 then table.remove(G.flights,1)end
G.flights[#G.flights+1]={x=data.x,y=data.y,z=data.z,vx=dx/l*W.speed,vy=dy/l*W.speed,
vz=dz/l*W.speed,w=data.k,age=0,life=math.ceil(l/W.speed)+40}
return true
end
ag(G.PACKET_SHOT,{fields={x="int",y="int",z="int",u="int",v="int",w="int",
k="int"}},G.hear_shot)
function G.shells_frame()
for _,list in ipairs(ao)do
for i=#list,1,-1 do
local s=list[i]
s.age=s.age+1
local aM=aE(s.x,s.y,s.z,s.vx,s.vy,s.vz)
local bx,by,bM=nil,nil,nil
if s.mine and hits()~=nil and type(hits().ray)=="function"then
local l=math.sqrt(s.vx*s.vx+s.vy*s.vy+s.vz*s.vz)
local a7=hits().ray(s.x,s.y,s.z,s.vx/l,s.vy/l,s.vz/l,l,
{pad=40,skipSeats=G.crew_seats(s.anchor)})
if a7~=nil then bx,by,bM=a7.x,a7.y,a7.z end
end
if bx==nil and aM~=nil and aM.surface~=nil and aM.hitPos~=nil then
bx,by,bM=aM.hitPos.x,aM.hitPos.y,aM.hitPos.z
end
if bx~=nil then
table.remove(list,i)
if s.mine then G.explode(bx,by,bM,s.w)else G.boom_picture(bx,by,bM,s.w)end
elseif s.age>s.life or s.y<-11000 then
table.remove(list,i)
else
s.x,s.y,s.z=s.x+s.vx,s.y+s.vy,s.z+s.vz
if s.age%2==0 then
G.puff(E_MODEL_SMOKE or E_MODEL_SPARKLES,s.x,s.y,s.z,s.w==3 and 1.2 or 0.6,10)
end
end
end
end
end
G.BLOCK_REACH=60
function G.strike_blocks(x,y,z,r)
local I=bb()
if I==nil or type(I.hit_blocks)~="function"then return 0 end
return I.hit_blocks(x,y,z,r,"blast")
end
function G.explode(x,y,z,w)
local W=G.WEAPONS[w]
if W==nil then return false end
G.boom_picture(x,y,z,w)
local H=hits()
if H~=nil and type(H.blast)=="function"then H.blast(x,y,z,W.blast,W.power)end
G.strike_blocks(x,y,z,math.max(G.BLOCK_REACH,W.blast))
G.booms=(G.booms or 0)+1
G.lastBoom={x=x,y=y,z=z,w=w}
if me~=nil then me.markAt,me.markKind=now(),"boom"end
av({ofp=G.PACKET_BOOM,x=math.floor(x),y=math.floor(y),z=math.floor(z),k=w})
return true
end
function G.puff(model,x,y,z,scale,frames,aW)
local tk=tank()
if tk==nil or type(tk.puff)~="function"then return nil end
local o=tk.puff(model,x,y,z,scale,frames)
if o==nil then return nil end
if o.oDrawingDistance~=nil then o.oDrawingDistance=30000 end
if aW then J.optional("obj_set_billboard",nil,o)end
return o
end
function G.burst(x,y,z,size,frames)
return G.puff(E_MODEL_EXPLOSION,x,y+40*size,z,2.4*size,frames or 12,true)
end
G.HEAT={}
G.HEAT_LIFE={8,18,40}
G.HEAT_SIZE={40,140,380}
function G.heat_mark(x,y,z,w)
if#G.HEAT>=32 then table.remove(G.HEAT,1)end
G.HEAT[#G.HEAT+1]={x=x,y=y,z=z,w=w,at=now()}
return true
end
function G.impact(x,y,z)
if type(x)~="number"then return false end
if asks(aj(),"fx_impact")then aj().fx_impact(x,y,z)end
G.puff(E_MODEL_SPARKLES or E_MODEL_EXPLOSION,x,y+20,z,2.6,4,true)
G.heat_mark(x,y,z,1)
return true
end
function G.heat_disc(cu,cv,r,cw,cA,cB,a)
if r<2 or a<=0 then return end
local rows=math.max(4,math.min(24,math.floor(r/4)))
local h=2*r/rows
for i=0,rows-1 do
local y=-r+(i+0.5)*h
local w=math.sqrt(math.max(0,r*r-y*y))
J.rect(cu-w,cv+y-h/2,2*w,h+0.5,cw,cA,cB,a)
end
end
function G.draw_heat(cN)
local t=now()
local at,out,aP={x=0,y=0,z=0},{x=0,y=0,z=0},{x=0,y=0,z=0}
for i=#G.HEAT,1,-1 do
local h=G.HEAT[i]
local bk=G.HEAT_LIFE[h.w]or 10
local bl=t-h.at
if bl>bk or bl<0 then
table.remove(G.HEAT,i)
else
local k=bl/bk
local width=(G.HEAT_SIZE[h.w]or 40)*(0.55+0.75*math.min(1,k*2.5))
at.x,at.y,at.z=h.x,h.y+width*0.3,h.z
if J.world_screen(at,out)then
local L=gLakituState
local b3=width
if L~=nil and L.pos~=nil then
local dx,dz=L.pos.x-h.x,L.pos.z-h.z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
aP.x,aP.y,aP.z=at.x+dz/d*width,at.y,at.z-dx/d*width
local o2={x=0,y=0,z=0}
if J.world_screen(aP,o2)then
b3=math.max(6,math.sqrt((o2.x-out.x)^2+(o2.y-out.y)^2))
end
end
local a=math.floor(150*(1-k*k))
local c=cN.hot
G.heat_disc(out.x,out.y,b3/2,c[1],c[2],c[3],math.floor(a*0.45))
G.heat_disc(out.x,out.y,b3*0.22,255,255,255,a)
end
end
end
end
G.BOOMS={}
function G.boom_picture(x,y,z,w)
local ca=tank()
G.heat_mark(x,y,z,w)
if ca==nil or type(ca.bang)~="function"then return false end
if w==3 then
for k=0,2 do G.burst(x,y+k*260,z,3.6-k*0.8,26+k*6)end
for k=0,5 do
local a=k*math.pi/3
G.burst(x+math.cos(a)*420,y+80,z+math.sin(a)*420,1.3,16)
end
G.BOOMS[#G.BOOMS+1]={x=x,y=y,z=z,at=now(),ring=2}
for k=0,3 do
G.puff(E_MODEL_SMOKE or E_MODEL_SPARKLES,x,y+250+k*320,z,7+k*2,80+k*8)
end
elseif w==2 then
G.burst(x,y,z,1.2,12)
for k=0,2 do
local a=k*2.1
G.burst(x+math.cos(a)*110,y+30,z+math.sin(a)*110,0.6,9)
end
J.optional("set_camera_shake_from_point",nil,SHAKE_POS_MEDIUM or 2,x,y,z)
J.optional("play_sound",nil,SOUND_GENERAL2_BOBOMB_EXPLOSION or 0,
gMarioStates[0].marioObj.header.gfx.cameraToObject)
end
return true
end
function G.booms_frame()
local cC=tank()
for i=#G.BOOMS,1,-1 do
local b=G.BOOMS[i]
if now()-b.at>=6 and b.ring==2 then
b.ring=3
if cC~=nil then
for k=0,7 do
local a=k*math.pi/4+0.26
G.burst(b.x+math.cos(a)*800,b.y+40,b.z+math.sin(a)*800,1.0,14)
end
end
elseif now()-b.at>=14 then
table.remove(G.BOOMS,i)
end
end
end
G.boomHeardAt=-99
function G.hear_boom(data)
if type(data)~="table"then return false end
local W=G.WEAPONS[data.k]
if W==nil then return false end
local real=false
for _,e in ipairs(G.aboard(nil))do
if e.i~=0 and asks(spawner(),"same_room_as_me")and spawner().same_room_as_me(e.i)then real=true end
end
if not real then return false end
G.boom_picture(data.x,data.y,data.z,data.k)
if now()-G.boomHeardAt<4 then return true end
G.boomHeardAt=now()
local H=hits()
if H~=nil and type(H.blast_me)=="function"and me==nil then
H.blast_me(data.x,data.y,data.z,W.blast,W.units)
end
return true
end
ag(G.PACKET_BOOM,{fields={x="int",y="int",z="int",k="int"}},G.hear_boom)
function G.take_hit(m,bN,x,y,z)
if me==nil then return false end
me.armour=(me.armour or G.ARMOUR)-(tonumber(bN)or 4)
G.hitsTaken=(G.hitsTaken or 0)+1
if J.asks(looks(),"flash_player")then looks().flash_player(0)end
J.optional("play_sound",nil,SOUND_GENERAL_METAL_POUND or 0,m.marioObj.header.gfx.cameraToObject)
if me.armour>0 then return"ride"end
local anchor=me.anchor
local cb,py,cc=m.pos.x,m.pos.y,m.pos.z
G.wreck_here(anchor,cb,py,cc)
av({ofp=G.PACKET_WRECK,i=anchor,x=math.floor(cb),y=math.floor(py),z=math.floor(cc)})
return"wreck"
end
function G.wreck_here(anchor,x,y,z)
G.boom_picture(x,y,z,3)
if asks(spawner(),"wreck_mark")then spawner().wreck_mark(anchor,x,y,z)end
G.wrecks=(G.wrecks or 0)+1
if me~=nil and me.anchor==anchor then
local m=gMarioStates[0]
G.exit(m,"wreck")
if m~=nil then
m.hurtCounter=math.min((m.hurtCounter or 0)+8,0x7F)
end
end
return true
end
function G.hear_wreck(data)
if type(data)~="table"then return false end
return G.wreck_here(data.i,data.x,data.y,data.z)
end
ag(G.PACKET_WRECK,{fields={i="int",x="int",y="int",z="int"}},G.hear_wreck)
function G.flash(x,y,z,w)
local cd=tank()
if cd==nil or type(cd.puff)~="function"then return false end
local k=w==3 and 3.4 or(w==2 and 1.8 or 0.7)
G.puff(E_MODEL_RED_FLAME or E_MODEL_EXPLOSION,x,y,z,k,w==1 and 2 or 5)
if asks(aj(),"muzzle_light")then aj().muzzle_light(x,y,z)end
return true
end
G.REPORT={"hmg","lmg","shotgun"}
function G.sound(w,x,y,z,mine)
if mine and asks(aj(),"play")then
aj().play(G.REPORT[w]or"hmg",nil,w==3 and 1 or 0.8)
end
if w>=2 then
local m=gMarioStates[0]
J.optional("play_sound",nil,w==3 and(SOUND_GENERAL_BOWSER_BOMB_EXPLOSION or 0)
or(SOUND_OBJ_CANNON1 or 0),m.marioObj.header.gfx.cameraToObject)
end
return true
end
local function ad(c,b)
if b~=nil and J.asks(ax(),"claims")and ax().claims(b)then return false end
return b~=nil and J.has_flag(c.buttonPressed or 0,b)
end
local function aQ(c,b)return b~=nil and J.has_flag(c.buttonDown or 0,b)end
function G.swap(m)
if me==nil then return false end
local aH=0
for _,e in ipairs(G.aboard(me.anchor))do
if e.i~=0 then aH=aH+1 end
end
if aH>0 then
if asks(T(),"show")then T().show(P("The other seat is taken"),"warn",2)end
return false
end
me.seat=1-me.seat
if me.seat==1 and O~=nil and not O.ground and O.orbit==nil then G.orbit_start(O)end
if me.seat==1 then me.aim=nil end
J.optional("play_sound",nil,SOUND_MENU_CLICK_CHANGE_VIEW or SOUND_MENU_CHANGE_SELECT or 0,
m.marioObj.header.gfx.cameraToObject)
G.swaps=(G.swaps or 0)+1
return true
end
function G.frame(m)
if m==nil or m.playerIndex~=0 or G.ACT==nil then return false end
if G.soft then
if J.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)and m.action~=G.ACT then
m.peakHeight=m.pos.y
else
G.soft=false
end
end
if me==nil then
if m.action==G.ACT then set_mario_action(m,ACT_FREEFALL or ACT_IDLE,0)end
return G.try_enter(m)
end
if aq(0)then return G.exit(m,"round")end
if m.action~=G.ACT then
G.lastLost=m.action
me,O=nil,nil
return false
end
if asks(spawner(),"is_wrecked")and spawner().is_wrecked(me.anchor)then return G.exit(m,"wreck")end
local c=m.controller
if c==nil then return false end
if ad(c,Y_BUTTON or 0x0080)then
if asks(input(),"take")then input().take(m,Y_BUTTON or 0x0080)end
return G.exit(m,"y")
end
if ad(c,X_BUTTON or 0x0040)then G.swap(m)end
local mine=gNetworkPlayers[0]
for _,e in ipairs(G.aboard(me.anchor))do
if e.i~=0 and e.seat==me.seat then
local ce=gNetworkPlayers[e.i]
if ce~=nil and mine~=nil and ce.globalIndex<mine.globalIndex then
if G.in_seat(me.anchor,1-me.seat)==nil then me.seat=1-me.seat else return G.exit(m,"taken")end
end
end
end
local ah=G.in_seat(me.anchor,0)
local bn=me.seat==0 or ah==nil or ah==0
if bn and O==nil then
local x,y,z,yaw,bO,bank=m.pos.x,m.pos.y,m.pos.z,(m.faceAngle.y or 0)/32768*math.pi,0,0
local h=J.optional("find_floor_height",nil,x,y+100,z)
local ground=G.unpack(m.actionArg).ground and type(h)=="number"and h>-10000
and y-h<G.SHAPE.gearDown+80
O={x=x,y=y,z=z,yaw=yaw,pitch=bO,bank=bank,speed=ground and 0 or G.FLY.cruise,
orbit=nil,ground=ground}
if not O.ground then G.orbit_start(O)end
elseif not bn then
O=nil
end
local bY=nil
if me.seat==0 then
local sx,sy=(c.stickX or 0)/64,(c.stickY or 0)/64
if math.abs(sx)<0.12 then sx=0 end
if math.abs(sy)<0.12 then sy=0 end
if asks(aa(),"sign_y")then sy=sy*aa().sign_y()end
sx,sy=R(sx,-1,1),R(sy,-1,1)
if asks(N(),"ramp")then
sx,sy=N().ramp(me.stickX,sx),N().ramp(me.stickY,sy)
end
me.stickX,me.stickY=sx,sy
local cf=aQ(c,A_BUTTON or 0x8000)or(O~=nil and O.ground and aQ(c,Z_TRIG or 0x2000))
bY={turn=-sx,climb=-sy,sx=sx,sy=sy,throttle=cf}
if ad(c,Z_TRIG or 0x2000)and O~=nil and not O.ground then
if O.orbit==nil then
G.orbit_start(O)
if asks(T(),"show")then T().show(P("Orbiting - Z flies free"),"info",2)end
else
O.orbit=nil
if asks(T(),"show")then T().show(P("Flying free - Z orbits"),"info",2)end
end
end
else
G.gunner_frame(m,c)
end
if O~=nil then
G.fly(O,bY)
m.pos.x,m.pos.y,m.pos.z=O.x,O.y,O.z
m.faceAngle.y=U(O.yaw)
m.faceAngle.x=U(-O.pitch)
m.faceAngle.z=U(O.bank)
m.forwardVel=O.speed
else
local p=ah~=nil and gMarioStates[ah]or nil
if p~=nil then
m.pos.x,m.pos.y,m.pos.z=p.pos.x,p.pos.y,p.pos.z
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=p.faceAngle.x,p.faceAngle.y,p.faceAngle.z
m.forwardVel=p.forwardVel or 0
end
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.peakHeight=m.pos.y
m.health=math.max(m.health or 0x880,0x100)
local cD=G.unpack(m.actionArg)
local ground=O~=nil and O.ground or(O==nil and ah~=nil and gMarioStates[ah]~=nil
and G.unpack(gMarioStates[ah].actionArg).ground)or false
m.actionArg=G.pack(me.anchor,me.seat,O~=nil and O.orbit~=nil or cD.orbit,ground,me.weapon,
me.seat==1 and me.firing==true)
if asks(input(),"claim_camera")then input().claim_camera(m)end
if asks(input(),"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,R_TRIG,Z_TRIG,X_BUTTON})do
if b~=nil then input().take(m,b)end
end
end
if asks(input(),"lock_movement")then input().lock_movement(m)end
return true
end
function G.gunner_frame(m,c)
local x,y,z,yaw=G.pose(me.anchor)
if x==nil then x,y,z,yaw=m.pos.x,m.pos.y,m.pos.z,(m.faceAngle.y or 0)/32768*math.pi end
if me.aim==nil then
local bP,bQ=x,z
if O~=nil and O.orbit~=nil then
bP,bQ=O.orbit.x,O.orbit.z
else
local lx,lz=az(yaw)
for k=0,6 do
local r=G.ORBIT.r*(1-k/7)
local h=J.optional("find_floor_height",nil,x+lx*r,y,z+lz*r)
if type(h)=="number"and h>-10000 then bP,bQ=x+lx*r,z+lz*r break end
end
end
local g=J.optional("find_floor_height",nil,bP,y,bQ)
me.aim={x=bP,y=(type(g)=="number"and g>-10000)and g or y-G.ORBIT.up,z=bQ}
end
local aI=math.atan(me.aim.x-x,me.aim.z-z)
local L=gLakituState
if L~=nil and L.pos~=nil and L.focus~=nil and(math.abs(L.focus.x-L.pos.x)+math.abs(L.focus.z-L.pos.z))>1 then
aI=math.atan(L.focus.x-L.pos.x,L.focus.z-L.pos.z)
end
local turn,bo,cg,ch=0,0,0,0
if asks(aa(),"look_input")then turn,bo,cg,ch=aa().look_input(c)end
local bp,bq=(c.stickX or 0)/64,(c.stickY or 0)/64
if math.abs(bp)<0.12 then bp=0 end
if math.abs(bq)<0.12 then bq=0 end
if asks(aa(),"sign_x")then bp,bq=bp*aa().sign_x(),bq*aa().sign_y()end
local W=G.WEAPONS[me.weapon]
local k=G.AIM.speed*((G.AIM_VIEW[me.weapon]or 1600)/2400)
local a8,away=(turn+bp)*k+cg*G.AIM.mouse,(bo+bq)*k-ch*G.AIM.mouse
if asks(N(),"grab_mouse")then N().grab_mouse(not J.menu_has_screen())end
local ci,cj=math.sin(aI),math.cos(aI)
local cE,cF=-cj,ci
local bR,bS=me.aim.x+cE*a8*-1+ci*away,me.aim.z+cF*a8*-1+cj*away
local dx,dz=bR-x,bS-z
local d=math.sqrt(dx*dx+dz*dz)
if d>G.AIM.most then bR,bS=x+dx/d*G.AIM.most,z+dz/d*G.AIM.most end
local g=J.optional("find_floor_height",nil,bR,math.max(y,me.aim.y+2000),bS)
me.aim.x,me.aim.z=bR,bS
if type(g)=="number"and g>-10000 then me.aim.y=g end
if ad(c,Z_TRIG or 0x2000)or ad(c,R_JPAD or 0x0100)then
me.weapon=me.weapon%#G.WEAPONS+1
J.optional("play_sound",nil,SOUND_MENU_CHANGE_SELECT or 0,m.marioObj.header.gfx.cameraToObject)
elseif ad(c,L_JPAD or 0x0200)then
me.weapon=(me.weapon-2)%#G.WEAPONS+1
J.optional("play_sound",nil,SOUND_MENU_CHANGE_SELECT or 0,m.marioObj.header.gfx.cameraToObject)
end
local am=aQ(c,R_TRIG or 0x0010)or aQ(c,B_BUTTON or 0x4000)
if not am and asks(aj(),"fire_held")then am=aj().fire_held()end
me.firing=am
if am then G.fire(m,me.weapon)end
return true
end
local function aA(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
G.CAM={back=2600,up=700,ahead=1600}
function G.camera()
if me==nil then return false end
local x,y,z,yaw,bT=G.pose(me.anchor)
if x==nil then return false end
local px,py,pz,fx,fy,fz
if me.seat==1 and me.aim~=nil then
local W=G.WEAPONS[me.weapon]
local up=G.AIM_VIEW[me.weapon]or 1600
local dx,dz=x-me.aim.x,z-me.aim.z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local br=up*0.35
px,py,pz=me.aim.x+dx/d*br,me.aim.y+up,me.aim.z+dz/d*br
fx,fy,fz=me.aim.x,me.aim.y,me.aim.z
local _=W
else
local dx,_,dz=aO(yaw,0)
px,py,pz=x-dx*G.CAM.back,y+G.CAM.up,z-dz*G.CAM.back
local cG,cH,cI=aO(yaw,bT or 0)
fx,fy,fz=x+cG*G.CAM.ahead,y+cH*G.CAM.ahead,z+cI*G.CAM.ahead
end
local s=gLakituState
if s==nil then return false end
aA(s.pos,px,py,pz);aA(s.curPos,px,py,pz);aA(s.goalPos,px,py,pz)
aA(s.focus,fx,fy,fz);aA(s.curFocus,fx,fy,fz);aA(s.goalFocus,fx,fy,fz)
s.yaw=U(math.atan(px-fx,pz-fz))
return true
end
local a9={}
local function aJ(key)
if a9[key]~=nil and a9[key]~=false then return a9[key]end
local id=J.optional("smlua_model_util_get_id",nil,G.MODELS[key])
if type(id)~="number"or(E_MODEL_ERROR_MODEL~=nil and id==E_MODEL_ERROR_MODEL)then return nil end
a9[key]=id
return id
end
G.drawn={}
G.run=0
local function show(name,id,x,y,z,ba,yaw,bs,scale)
local ck=gamemodes()
if ck==nil or type(ck.show_token)~="function"then return nil end
local token=ck.show_token(name,id,{x=x,y=y,z=z})
if token==nil then return nil end
if type(ck.pose_free)=="function"then ck.pose_free(name)end
G.drawn[name]=G.run
token.oPosX,token.oPosY,token.oPosZ=x,y,z
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=ba,yaw,bs
J.optional("obj_scale",nil,token,scale or G.K)
if token.oDrawingDistance~=nil then token.oDrawingDistance=30000 end
local aC=token.header~=nil and token.header.gfx or nil
if aC~=nil and aC.pos~=nil then
aC.pos.x,aC.pos.y,aC.pos.z=x,y,z
aC.angle.x,aC.angle.y,aC.angle.z=ba,yaw,bs
end
return token
end
local spin={}
function G.draw_one(key,x,y,z,yaw,bU,bank,aX,a2)
local bt=aJ(aX and"parked"or"body")
if bt==nil then return false end
local bu,bw,bz=U(-bU),U(yaw),U(bank)
show("gs"..key,bt,x,y,z,bu,bw,bz)
local bA=aJ("prop")
local sky=N()
if bA~=nil and sky~=nil and type(sky.plane_point)=="function"then
spin[key]=((spin[key]or 0)+(a2 or 0))%65536
local b4=aX and G.SHAPE.gearDown or 0
local n=0
for _,b5 in ipairs({1,-1})do
for _,e in ipairs(G.SHAPE.props)do
n=n+1
local cJ,cK,cL=sky.plane_point(e[1]*b5,e[2]+b4,e[3],bu,bw,bz)
show("gs"..key.."p"..n,bA,x+cJ,y+cK,z+cL,bu,bw,
(bz+spin[key]+n*9000)%65536)
end
end
end
return true
end
function G.scenery()
G.run=G.run%1000000+1
local n=0
if not aq(0)then
for _,a in ipairs(G.anchors())do
local aB=asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id)
local x,y,z,yaw,bV,bank=G.pose(a.id)
local X=G.flier_of(a.id)
local aY=me~=nil and me.seat==1 and me.anchor==a.id
if aY and x~=nil and X~=nil and not aB then
if asks(engine(),"feed")then engine().feed("gunship",X,0.6,0.8,x,y,z)end
elseif x~=nil and X~=nil and not aB then
local cM=X==0 and me~=nil and{ground=O~=nil and O.ground}
or G.unpack(gMarioStates[X].actionArg)
local ground=cM.ground==true
local share=0.4
if X==0 and O~=nil then share=R(O.speed/G.FLY.top,0,1)
elseif gMarioStates[X]~=nil then share=R((gMarioStates[X].forwardVel or 0)/G.FLY.top,0,1)end
if ground then
G.draw_one(a.id,x,y-G.SHAPE.gearDown,z,yaw,0,0,true,1800+share*4000)
else
G.draw_one(a.id,x,y,z,yaw,bV or 0,bank or 0,false,5200)
end
if asks(engine(),"feed")then engine().feed("gunship",X,ground and share*0.6 or 0.55+share*0.45,
ground and 0.4 or 0.8,x,y,z)end
n=n+1
elseif not aB then
G.draw_one(a.id,a.x,a.y,a.z,(a.yaw or 0)/32768*math.pi,0,0,true,0)
n=n+1
end
end
end
G.draw_shells()
for name,at in pairs(G.drawn)do
if at~=G.run then
if gamemodes()~=nil and type(gamemodes().hide_token)=="function"then gamemodes().hide_token(name)end
G.drawn[name]=nil
end
end
return n
end
local ab=nil
function G.draw_shells()
if ab==nil then
local id=J.optional("smlua_model_util_get_id",nil,"of_wpn_tracer_geo")
ab=(type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL))and id or false
end
if ab==false then return 0 end
local n=0
for _,list in ipairs(ao)do
for _,s in ipairs(list)do
n=n+1
if n>32 then return n end
local bW=math.sqrt(s.vx*s.vx+s.vz*s.vz)
show("gsShell"..n,ab,s.x,s.y,s.z,U(-math.atan(s.vy,bW)),U(math.atan(s.vx,s.vz)),0,
s.w==3 and 7 or 4)
end
end
return n
end
local function ap(m)
if m==nil then return 0 end
if m.marioObj~=nil and m.marioObj.header~=nil then
local aR=m.marioObj.header.gfx~=nil and m.marioObj.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if aR~=nil and not J.has_flag(aR.flags or 0,hidden)then aR.flags=(aR.flags or 0)+hidden end
end
return 0
end
G.act_gunship=ap
if G.ACT~=nil then at_load("hook_mario_action",G.ACT,{every_frame=ap})end
G.THERMAL={tint={18,24,22,170},line={0,0,0,46},hot={246,252,248},edge=150}
function G.hud()
local m=gMarioStates[0]
if me==nil or m==nil or m.action~=G.ACT then return false end
if J.menu_has_screen()then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local H=hud()
if H==nil then return false end
local t=now()
if me.seat==1 then
local bC=G.THERMAL
J.rect(0,0,sw,sh,bC.tint[1],bC.tint[2],bC.tint[3],bC.tint[4])
for yy=0,sh,4 do J.rect(0,yy,sw,1,0,0,0,bC.line[4])end
for k=0,5 do
local e=bC.edge*(1-k/6)
local wv=sw*0.03*(k+1)
J.rect(0,0,wv,sh,0,0,0,e/6)
J.rect(sw-wv,0,wv,sh,0,0,0,e/6)
end
local at,out={x=0,y=0,z=0},{x=0,y=0,z=0}
local function hot(x,y,z,size)
at.x,at.y,at.z=x,y,z
if J.world_screen(at,out)then
J.rect(out.x-size/2,out.y-size,size,size*1.6,bC.hot[1],bC.hot[2],bC.hot[3],220)
end
end
for i=0,(MAX_PLAYERS or 16)-1 do
local v,cl=gMarioStates[i],gNetworkPlayers[i]
if v~=nil and cl~=nil and cl.connected and v.action~=G.ACT and asks(spawner(),"same_room_as_me")
and(i==0 or spawner().same_room_as_me(i))then
hot(v.pos.x,v.pos.y+80,v.pos.z,18)
end
end
local PU=aZ()
if asks(PU,"each_enemy")and(t%2==0 or G.hotList==nil)then
local list={}
PU.each_enemy(function(o)if#list<48 then list[#list+1]={o.oPosX,o.oPosY+60,o.oPosZ}end end)
G.hotList=list
end
for _,e in ipairs(G.hotList or{})do hot(e[1],e[2],e[3],16)end
G.draw_heat(bC)
local W=G.WEAPONS[me.weapon]
local share=t<(me.fireAt or 0)and 1-(me.fireAt-t)/W.gap or nil
if me.aim~=nil then
at.x,at.y,at.z=me.aim.x,me.aim.y,me.aim.z
local cx,cy=sw/2,sh/2
if J.world_screen(at,out)then cx,cy=out.x,out.y end
local bB=hits()~=nil and type(hits().near)=="function"and t%3==0
and hits().near(me.aim.x,me.aim.y+80,me.aim.z,math.max(120,W.blast*0.4))
if t%3==0 then me.hot=bB end
if asks(N(),"draw_cursor")then N().draw_cursor(cx,cy,me.hot==true,share,16)end
local b=({70,52,38})[me.weapon]
for _,q in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}})do
H.line(cx+q[1]*b,cy+q[2]*b,cx+q[1]*(b-16),cy+q[2]*b,2,"ink",220)
H.line(cx+q[1]*b,cy+q[2]*b,cx+q[1]*b,cy+q[2]*(b-16),2,"ink",220)
end
if me.markAt~=nil and asks(N(),"draw_hit_cue")then N().draw_hit_cue(cx,cy,t-me.markAt,me.markKind)end
end
local x0,y0=32,sh*0.34
for k,w in ipairs(G.WEAPONS)do
local on=k==me.weapon
local h=34
local y=y0+(k-1)*(h+8)
H.plate(x0,y,170,h,{alpha=on and 1 or 0.6})
if type(H.text_mid)=="function"then
H.text_mid(P(w.name),x0+12,y+h/2,"body",on and"accent"or"ink",on and 255 or 170,"left")
end
if on and share~=nil then H.rect(x0+6,y+h-5,(170-12)*share,3,"accent",230)end
end
if type(H.text_mid)=="function"then
H.text_mid(P("Z changes guns - X swaps seats"),x0,y0+3*42+14,"body","ink",190,"left")
end
else
local f=O
local bZ=0
local g=J.optional("find_floor_height",nil,m.pos.x,m.pos.y,m.pos.z)
if type(g)=="number"and g>-10000 then bZ=m.pos.y-g end
local bX=string.format("%s  %.0f",P("Height"),math.floor(bZ/10)*10)
local aS=f~=nil and f.orbit~=nil
local state=f~=nil and f.ground and P("On the ground - hold A to take off")
or(aS and P("Orbiting - Z flies free")or P("Free flight - Z orbits"))
H.plate(sw/2-210,24,420,58,{alpha=1})
if type(H.text_mid)=="function"then
H.text_mid(bX,sw/2,24+18,"body","ink",255,"center")
H.text_mid(state,sw/2,24+42,"body",aS and"accent"or"ink",230,"center")
end
if aS and f~=nil and asks(N(),"draw_cursor_at")then
local gy=J.optional("find_floor_height",nil,f.orbit.x,f.y,f.orbit.z)
N().draw_cursor_at(f.orbit.x,(type(gy)=="number"and gy>-10000)and gy or f.y-2000,f.orbit.z,false,nil,22)
end
end
G.hudDrawn=t
return true
end
function G.forget()
for i=#G.shells,1,-1 do G.shells[i]=nil end
for i=#G.flights,1,-1 do G.flights[i]=nil end
for i=#G.BOOMS,1,-1 do G.BOOMS[i]=nil end
for k in pairs(G.kept)do G.kept[k]=nil end
for k in pairs(G.drawn)do G.drawn[k]=nil end
G.objs=nil
if me~=nil then me,O=nil,nil end
return true
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.frame(m)end,OF.LOCAL_MARIO)
hook_event(HOOK_UPDATE,function()
G.shells_frame()
G.booms_frame()
G.scenery()
G.camera()
end)
if HOOK_ON_PLAY_MODE_UPDATE~=nil then
hook_event(HOOK_ON_PLAY_MODE_UPDATE,function(aK)
if aK~=nil and aK~=(PLAY_MODE_NORMAL or 0)then return end
G.camera()
end)
end
if HOOK_ON_HUD_RENDER_BEHIND~=nil then hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()
if OF.util.menu_has_screen()then return end
G.hud()
end,{group="FREE"})end
function gunship.ready()
return true
end
