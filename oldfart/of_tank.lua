OF=OF or{}
OF.tank=OF.tank or{}
local tank=OF.tank
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local G=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function a2()return OF.notify end
local function spawner()return OF.spawner end
local function bh()return OF.rides end
local function aS()return OF.slots end
local function av()return OF.replay end
local function az()return OF.arms end
local function hits()return OF.hits end
local function bq()return OF.camfeel end
local function input()return OF.input end
local function engine()return OF.engine end
local function sky()return OF.sky end
local function gamemodes()return OF.gamemodes end
local function br()return OF.forgeix end
local function ao(index)
return not OF.groups.affects(index)
end
local function a3(m,list,bF,lo,hi,free)
local FP=OF.forgeplay
if FP==nil or type(FP.ride_door)~="function"then return nil end
return FP.ride_door(m,list,bF,lo,hi,free)
end
local function bV(o,x,y,z,yaw,key)
if OF.forge~=nil and type(OF.forge.move_thing)=="function"then
OF.forge.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oMoveAngleYaw=x,y,z,yaw,yaw
OF.util.optional("network_send_object",nil,o,true)
end
end
local function aG(data)OF.util.send_all(data)end
local function bs(word)return OF.lang.t(word)end
local function bi(o)return tonumber(o.oSyncID)or 0 end
local function ap(...)
local mod=rawget(_G,"OF")
local A=mod~=nil and mod.arms or nil
if A~=nil and type(A.ray_wall)=="function"then return A.ray_wall(...)end
return G.optional("collision_find_surface_on_ray",nil,...)
end
tank.K=4
tank.TURRET_UP=92
tank.MUZZLE={0,30,318}
tank.SEAT_UP=106
tank.MAX_FWD,tank.MAX_BACK=26,12
tank.ACCEL,tank.TURN=1.3,0.044
tank.BRAKE,tank.COAST,tank.COAST_DROP=2.4,0.965,0.2
tank.TURN_EASE=0.45
tank.TURN_LOSS=0.3
function tank.turn_rate(speed)
local share=math.min(1,math.abs(speed or 0)/tank.MAX_FWD)
return tank.TURN*(1-tank.TURN_LOSS*share)
end
tank.WALL_RADIUS=170
tank.REACH,tank.ABOVE=190,{20,260}
tank.EXIT_SPEED=6
tank.REENTER=45
tank.RELOAD=75
tank.SHELL_SPEED,tank.SHELL_DROP,tank.SHELL_LIFE=140,0.9,90
tank.THROW={reach=650,up=62,out=48}
tank.AIM_TURN,tank.AIM_LIFT=0.05,0.02
tank.PITCH_MIN,tank.PITCH_MAX=-0.24,0.70
tank.CAM={back=1180,up=210,aim=2600}
local function aC(o)
if o==nil then return end
local aT=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if aT~=nil and not G.has_flag(aT.flags or 0,hidden)then
aT.flags=(aT.flags or 0)+hidden
end
o.oInteractType=0
o.oIntangibleTimer=-1
G.watch_dirty(tank.watch)
end
tank.BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,aC,nil,"of tank")
tank.watch=nil
tank.ACT=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INVULNERABLE or 0)
|(ACT_FLAG_INTANGIBLE or 0))
local me=nil
local J={}
tank.shells=J
tank.kept={}
local function now()return get_global_timer~=nil and get_global_timer()or 0 end
local function bt(a)return math.floor(a)%65536 end
local function R(b2)return bt(b2*32768/math.pi)end
function tank.pack(a4,bG,ba)
local y=math.floor(((a4%(2*math.pi))/(2*math.pi))*1024+0.5)%1024
local p=math.floor((bG-tank.PITCH_MIN)/(tank.PITCH_MAX-tank.PITCH_MIN)*63+0.5)
local a=math.floor(tonumber(ba)or 0)%65536
return y+math.max(0,math.min(63,p))*1024+a*65536
end
function tank.anchor_of_arg(arg)
arg=math.floor(tonumber(arg)or 0)
return(arg//65536)%65536
end
function tank.remote_driver(i)
local m,bW=gMarioStates[i],gNetworkPlayers[i]
if m==nil or bW==nil or not bW.connected or tank.ACT==nil or m.action~=tank.ACT then return false end
if bW.currPositionValid==false then return false end
return G.optional("is_player_active",1,m)~=0
end
function tank.unpack(arg)
arg=math.floor(tonumber(arg)or 0)
local y=arg%1024
local p=(arg//1024)%64
return y/1024*2*math.pi,tank.PITCH_MIN+p/63*(tank.PITCH_MAX-tank.PITCH_MIN)
end
function tank.kept_holds(kept,o)
if kept==nil or o==nil then return false end
local function at(x,y,z)
return x~=nil and math.abs((o.oPosX or 0)-x)<=1 and math.abs((o.oPosY or 0)-y)<=1
and math.abs((o.oPosZ or 0)-z)<=1
end
return at(kept.x,kept.y,kept.z)or at(kept.wasX,kept.wasY,kept.wasZ)
end
local aU={}
function tank.anchors()
if tank.BHV==nil then return aU end
if tank.watch==nil then tank.watch=G.watch_behaviour(tank.BHV,32)end
local bb=G.watched(tank.watch)
if#bb==0 then return aU end
local out=nil
for i=1,#bb do
local o=bb[i]
local bu=bi(o)
local kept=tank.kept[bu]
if kept~=nil and not tank.kept_holds(kept,o)then
tank.kept[bu]=nil
kept=nil
end
out=out or{}
out[#out+1]={o=o,id=bu,x=kept and kept.x or o.oPosX,y=kept and kept.y or o.oPosY,
z=kept and kept.z or o.oPosZ,yaw=kept and kept.yaw or(o.oFaceAngleYaw or 0)}
end
return out or aU
end
function tank.driver_of(id)
if id==nil or id==0 then return nil end
if me~=nil and me.anchor==id then return 0 end
local want=math.floor(tonumber(id)or 0)%65536
for i=1,(MAX_PLAYERS or 16)-1 do
if tank.remote_driver(i)and tank.anchor_of_arg(gMarioStates[i].actionArg)==want then return i end
end
return nil
end
function tank.mine()return me end
tank.lentTo=nil
tank.fire_door=nil
tank.round_drive=nil
tank.round_camera=nil
tank.round_wreck=nil
function tank.mode_enter(m,x,y,z,bH)
if m==nil or tank.ACT==nil or tank.lentTo==nil then return false end
me={x=x,y=y,z=z,yaw=(bH or 0)/32768*math.pi,speed=0,
turret=0,pitch=0.05,anchor=nil,o=nil,reloadAt=0,cam=nil}
set_mario_action(m,tank.ACT,0)
return true
end
function tank.mode_exit(m)
if me==nil then return false end
me=nil
if m~=nil and m.action==tank.ACT then
m.vel.x,m.vel.y,m.vel.z=0,0,0
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)
end
return true
end
function tank.enter(m,a)
me={x=a.x,y=a.y,z=a.z,yaw=(a.yaw or 0)/32768*math.pi,speed=0,
turret=0,pitch=0.05,anchor=a.id,o=a.o,reloadAt=0,cam=nil}
set_mario_action(m,tank.ACT,0)
G.optional("play_sound",nil,SOUND_GENERAL_METAL_POUND or SOUND_ACTION_TERRAIN_JUMP or 0,m.marioObj.header.gfx.cameraToObject)
if G.asks(a2(),"show")then
a2().show(bs("Tank: Z gas, X brake (hold to back up), stick steers, R fires, Y climbs out"),
"info",5)
end
return true
end
tank.DOOR={reach=360,lo=-80,hi=300}
local function a5(a)
return tank.driver_of(a.id)==nil
and not(G.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))
end
function tank.door_of(m)
return a3(m,tank.anchors(),tank.DOOR.reach,tank.DOOR.lo,tank.DOOR.hi,a5)
end
function tank.board_door(m)
if me~=nil or tank.lentTo~=nil or m==nil or m.playerIndex~=0 or tank.ACT==nil then return nil end
if ao(0)or m.action==tank.ACT then return nil end
if tank.leftAt~=nil and now()-tank.leftAt<tank.REENTER then return nil end
return tank.door_of(m)
end
function tank.try_enter(m)
return G.asks(bh(),"frame")and bh().frame(m)or false
end
function tank.use_label(m)
if me~=nil or tank.ACT==nil then return nil end
local a=tank.door_of(m)
if a==nil then return nil end
return{x=a.x,y=a.y,z=a.z,up=300,word="Get in"}
end
function tank.ride_label(m)
if me==nil or tank.lentTo~=nil or m==nil or m.action~=tank.ACT then return nil end
return{word="Get out",glyph="use"}
end
function tank.still_anchor(o,anchor)
if o==nil or(tonumber(o.activeFlags)or 0)==0 then return false end
return bi(o)==anchor
end
function tank.exit(m,why)
if me==nil then return false end
local aV=R(me.yaw)
if why~="lost"and me.anchor~=nil then
local o=me.o
if not tank.still_anchor(o,me.anchor)then o=nil end
tank.kept[me.anchor]={x=me.x,y=me.y,z=me.z,yaw=aV,
wasX=o~=nil and o.oPosX or nil,wasY=o~=nil and o.oPosY or nil,wasZ=o~=nil and o.oPosZ or nil}
if o~=nil then
bV(o,me.x,me.y,me.z,aV,"tank")
end
end
me=nil
if m~=nil then
m.pos.y=m.pos.y+60
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=(aV+0x4000)%0x10000
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)
m.vel.y,m.forwardVel=46,24
tank.leftAt=now()
if G.camera_behind_soon~=nil then G.camera_behind_soon()end
end
return true
end
local function X(x,y,z)
local h=G.optional("find_floor_height",nil,x,y+220,z)
if type(h)~="number"or h<-10000 then return nil end
return h
end
local N={x=0,y=0,z=0}
function tank.drive(t,sx,bw,aW)
sx=math.max(-1,math.min(1,(sx or 0)/64))
if math.abs(sx)<0.12 then sx=0 end
local v=t.speed
if bw and not aW then
v=v<0 and math.min(0,v+tank.BRAKE)or math.min(tank.MAX_FWD,v+tank.ACCEL)
elseif aW and not bw then
if v>0.5 then v=math.max(0,v-tank.BRAKE)
else v=math.max(-tank.MAX_BACK,math.min(0,v)-tank.ACCEL*0.6)end
else
v=v*tank.COAST
v=v>0 and math.max(0,v-tank.COAST_DROP)or math.min(0,v+tank.COAST_DROP)
end
t.speed=v
local bd=sx*tank.turn_rate(v)*(v<-0.5 and-1 or 1)
t.turnV=(t.turnV or 0)+(bd-(t.turnV or 0))*tank.TURN_EASE
if sx==0 and math.abs(t.turnV)<0.002 then t.turnV=0 end
t.yaw=t.yaw-t.turnV
t.throttle=(bw or aW)and 1 or 0
return tank.move(t)
end
function tank.move(t)
local nx,nz=t.x+math.sin(t.yaw)*t.speed,t.z+math.cos(t.yaw)*t.speed
if resolve_and_return_wall_collisions~=nil then
N.x,N.y,N.z=nx,t.y+60,nz
local wall=resolve_and_return_wall_collisions(N,0,tank.WALL_RADIUS)
if wall~=nil then
nx,nz=N.x,N.z
t.speed=t.speed*0.6
end
end
local h=X(nx,t.y,nz)
if h~=nil and h<=t.y+90 then
t.x,t.z=nx,nz
if h>=t.y-8 then
t.y,t.vy=h,0
else
t.vy=(t.vy or 0)-4
t.y=math.max(h,t.y+t.vy)
end
else
t.speed=0
end
local f=X(t.x+math.sin(t.yaw)*150,t.y,t.z+math.cos(t.yaw)*150)
local b=X(t.x-math.sin(t.yaw)*150,t.y,t.z-math.cos(t.yaw)*150)
t.tilt=(f~=nil and b~=nil)and math.atan(f-b,300)or 0
return t
end
tank.TOP_SPEED,tank.TOP_TURN,tank.TOP_ALIGN,tank.TOP_EASE=15,0.14,0.5,0.35
local function ab(a,b)
local d=(a-b)%(2*math.pi)
if d>math.pi then d=d-2*math.pi end
return d
end
tank.angle_diff=ab
function tank.drive_toward(t,aA,bj)
bj=math.max(0,math.min(1,bj or 0))
local want=0
if bj>0.15 and aA~=nil then
local bk=ab(aA,t.yaw)
local back=ab(aA+math.pi,t.yaw)
local dir,d=1,bk
if math.abs(back)<math.abs(bk)then dir,d=-1,back end
local step=math.max(-tank.TOP_TURN,math.min(tank.TOP_TURN,d))
t.yaw=t.yaw+step
t.turnV=-step
if math.abs(d-step)<tank.TOP_ALIGN then
want=dir*tank.TOP_SPEED*bj*(1-math.abs(d-step)/tank.TOP_ALIGN*0.5)
end
else
t.turnV=0
end
t.speed=(t.speed or 0)+(want-(t.speed or 0))*tank.TOP_EASE
if want==0 and math.abs(t.speed)<0.3 then t.speed=0 end
t.throttle=want~=0 and 1 or 0
return tank.move(t)
end
function tank.muzzle(t)
local yaw=t.yaw+t.turret
local cp,sp=math.cos(t.pitch),math.sin(t.pitch)
local dx,dy,dz=math.sin(yaw)*cp,sp,math.cos(yaw)*cp
local aX,up=tank.MUZZLE[3],tank.TURRET_UP+tank.MUZZLE[2]
return t.x+dx*aX,t.y+up+dy*aX,t.z+dz*aX,dx,dy,dz
end
tank.puffs={}
tank.PUFFS_MAX=96
function tank.puff(model,x,y,z,scale,frames)
if model==nil or not G.asks(aS(),"spawn_non_sync")or id_bhvStaticObject==nil then return nil end
local aD=tank.puffs
if#aD>=tank.PUFFS_MAX then
local old=table.remove(aD,1)
if old.o~=nil then G.optional("obj_mark_for_deletion",nil,old.o)end
end
local o=aS().spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
if o==nil then return nil end
if obj_scale~=nil then obj_scale(o,scale or 1)end
if G.asks(av(),"track")then av().track(o,model)end
local entry={o=o,left=frames or 10}
aD[#aD+1]=entry
return o,entry
end
function tank.puffs_frame()
local aE=tank.puffs
for i=#aE,1,-1 do
local p=aE[i]
p.left=p.left-1
if p.left<=0 then
if p.o~=nil then G.optional("obj_mark_for_deletion",nil,p.o)end
if p.smoke~=nil and type(id_bhvBobombBullyDeathSmoke)=="number"then
aS().spawn_non_sync(id_bhvBobombBullyDeathSmoke,E_MODEL_SMOKE or 0,
p.smoke[1],p.smoke[2],p.smoke[3],nil)
end
table.remove(aE,i)
elseif p.grow~=nil and p.o~=nil then
p.age=(p.age or 0)+1
p.o.oAnimState=math.min(8,p.age)
if obj_scale~=nil then obj_scale(p.o,p.grow[1]+p.grow[2]*p.age)end
end
end
return#aE
end
tank.BANG={main=2.4,side=1.2,spread=150,frames=9}
local aY={{1,0.4,0},{-1,0.6,0.3},{0.3,0.2,1},{-0.4,0.8,-1}}
local function aq(x,y,z,base,bI)
local o,entry=tank.puff(E_MODEL_EXPLOSION,x,y,z,base,tank.BANG.frames)
if o==nil then return nil end
G.optional("obj_set_billboard",nil,o)
o.oAnimState=0
entry.grow,entry.age={base,base/6},0
if bI then entry.smoke={x,y,z}end
return o
end
function tank.bang(x,y,z,size)
size=size or 1
local B=tank.BANG
local made=aq(x,y+40*size,z,B.main*size,true)~=nil and 1 or 0
if size>=0.75 then
for _,d in ipairs(aY)do
if aq(x+d[1]*B.spread*size,y+d[2]*B.spread*size,z+d[3]*B.spread*size,
B.side*size,false)~=nil then made=made+1 end
end
end
local m=gMarioStates[0]
if m~=nil and m.marioObj~=nil then
G.optional("play_sound",nil,SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6 or 0,
m.marioObj.header.gfx.cameraToObject)
end
return made
end
function tank.fire(t)
if t==nil or now()<(t.reloadAt or 0)then return false end
t.reloadAt=now()+tank.RELOAD
tank.recoil(0,t.turret)
local x,y,z,dx,dy,dz=tank.muzzle(t)
if tank.lentTo~=nil and tank.fire_door~=nil then return tank.fire_door(t,x,y,z,dx,dy,dz)end
local s={x=x,y=y,z=z,vx=dx*tank.SHELL_SPEED,vy=dy*tank.SHELL_SPEED,
vz=dz*tank.SHELL_SPEED,age=0}
J[#J+1]=s
G.optional("play_sound",nil,SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6 or 0,
gMarioStates[0].marioObj.header.gfx.cameraToObject)
G.optional("set_camera_shake_from_point",nil,SHAKE_POS_SMALL or 1,x,y,z)
tank.muzzle_flash(x,y,z)
aG({ofp=tank.PACKET_SHOT,x=math.floor(x+0.5),y=math.floor(y+0.5),
z=math.floor(z+0.5),u=math.floor(dx*1000+0.5),v=math.floor(dy*1000+0.5),
w=math.floor(dz*1000+0.5)})
return true
end
tank.PACKET_SHOT="tankshot"
tank.SHELL_MODEL,tank.SHELL_SCALE="of_wpn_tracer_geo",3.6
tank.flights={}
tank.FLIGHTS_MAX=24
function tank.muzzle_flash(x,y,z)
aq(x,y,z,0.8,false)
tank.puff(E_MODEL_RED_FLAME or E_MODEL_EXPLOSION,x,y,z,3.2,5)
if G.asks(az(),"muzzle_light")then az().muzzle_light(x,y,z)end
end
function tank.hear_shot(data)
if type(data)~="table"then return false end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)
local u,v,w=tonumber(data.u),tonumber(data.v),tonumber(data.w)
if x==nil or y==nil or z==nil or u==nil or v==nil or w==nil then return false end
local l=math.sqrt(u*u+v*v+w*w)
if l<1 or math.abs(x)>40000 or math.abs(y)>40000 or math.abs(z)>40000 then return false end
local here,near=gNetworkPlayers[0],false
for i=1,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and np~=nil and np.connected and m.action==tank.ACT and m.pos~=nil and here~=nil
and np.currLevelNum==here.currLevelNum and np.currAreaIndex==here.currAreaIndex
and(m.pos.x-x)^2+(m.pos.z-z)^2<900*900 then
near=true
break
end
end
if not near then return false end
tank.recoil(tank.shooter_near(x,z),nil,u,w)
local aj=tank.flights
if#aj>=tank.FLIGHTS_MAX then table.remove(aj,1)end
local k=tank.SHELL_SPEED/l
aj[#aj+1]={x=x,y=y,z=z,vx=u*k,vy=v*k,vz=w*k,age=0}
tank.muzzle_flash(x,y,z)
G.optional("play_sound",nil,SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6 or 0,
gMarioStates[0].marioObj.header.gfx.cameraToObject)
return true
end
tank.AIM_RAY,tank.AIM_EVERY,tank.AIM_EASE=5,3,0.35
function tank.aim_point(t)
if t==nil then return nil end
local x,y,z,dx,dy,dz=tank.muzzle(t)
local b9,b3,ca=dx*tank.SHELL_SPEED,dy*tank.SHELL_SPEED,dz*tank.SHELL_SPEED
local k=tank.AIM_RAY
for _=1,math.ceil(tank.SHELL_LIFE/k)do
local bJ,sy,sz=0,0,0
local wy=b3
for _=1,k do
wy=wy-tank.SHELL_DROP
bJ,sy,sz=bJ+b9,sy+wy,sz+ca
end
local aN=ap(x,y,z,bJ,sy,sz)
if aN~=nil and aN.surface~=nil and aN.hitPos~=nil then
local hx,hy,hz=aN.hitPos.x,aN.hitPos.y,aN.hitPos.z
local H=hits()
return hx,hy,hz,H~=nil and type(H.near)=="function"and H.near(hx,hy,hz,tank.BLAST*0.5)
end
x,y,z,b3=x+bJ,y+sy,z+sz,wy
if y<-10000 then break end
end
return x,y,z,false
end
function tank.aim_hud()
local m=gMarioStates[0]
if me==nil or tank.lentTo~=nil or m==nil or m.action~=tank.ACT then return false end
if G.menu_has_screen()then return false end
local SK=sky()
if SK==nil or type(SK.draw_cursor_at)~="function"then return false end
local t=now()
if me.aimAt==nil or t-(me.aimSeen or-99)>=tank.AIM_EVERY or t<(me.aimSeen or 0)then
me.aimSeen=t
local x,y,z,hot=tank.aim_point(me)
me.aimAt=x~=nil and{x=x,y=y,z=z,hot=hot}or nil
end
if me.aimAt==nil then return false end
local mx,my,mz,dx,_,dz=tank.muzzle(me)
local fl=math.max(0.001,math.sqrt(dx*dx+dz*dz))
local fx,fz=dx/fl,dz/fl
local A=me.aimAt
if A.along==nil then
local ox,oy,oz=A.x-mx,A.y-my,A.z-mz
A.along,A.across,A.up=ox*fx+oz*fz,ox*fz-oz*fx,oy
end
local K=me.aimShown
if K==nil or K.anchor~=me.anchor then
K={along=A.along,across=A.across,up=A.up,anchor=me.anchor}
me.aimShown=K
else
local e=tank.AIM_EASE
K.along=K.along+(A.along-K.along)*e
K.across=K.across+(A.across-K.across)*e
K.up=K.up+(A.up-K.up)*e
end
local a={x=mx+fx*K.along+fz*K.across,y=my+K.up,z=mz+fz*K.along-fx*K.across,
hot=A.hot}
tank.aimShownAt=a
djui_hud_set_resolution(RESOLUTION_DJUI)
local share=nil
if t<(me.reloadAt or 0)then share=1-(me.reloadAt-t)/tank.RELOAD end
tank.aimDrawn=t
return SK.draw_cursor_at(a.x,a.y,a.z,a.hot,share,16)
end
function tank.flights_frame()
local aa=tank.flights
for i=#aa,1,-1 do
local f=aa[i]
f.age=f.age+1
f.vy=f.vy-tank.SHELL_DROP
local aO=ap(f.x,f.y,f.z,f.vx,f.vy,f.vz)
if aO~=nil and aO.surface~=nil and aO.hitPos~=nil then
table.remove(aa,i)
tank.bang(aO.hitPos.x,aO.hitPos.y,aO.hitPos.z,1)
elseif f.age>tank.SHELL_LIFE or f.y<-10000 then
table.remove(aa,i)
else
f.x,f.y,f.z=f.x+f.vx,f.y+f.vy,f.z+f.vz
if f.age%2==0 then tank.puff(E_MODEL_SMOKE or E_MODEL_SPARKLES,f.x,f.y,f.z,0.5,8)end
end
end
return#aa
end
tank.BLAST=320
tank.BLOCK_REACH=160
tank.SHELL_HURT=16
tank.SHELL_DIRECT=200
tank.SHELL_BODY=70
function tank.shell_meets(x,y,z,vx,vy,vz)
local H=hits()
if H==nil or type(H.ray)~="function"then return nil end
local l=math.sqrt(vx*vx+vy*vy+vz*vz)
if l<1 then return nil end
local aP=H.ray(x,y,z,vx/l,vy/l,vz/l,l,{pad=30,body=tank.SHELL_BODY})
if aP==nil then return nil end
tank.lastMet=aP
return aP.x,aP.y,aP.z,aP.kind
end
function tank.blast_enemies(x,y,z)
local H=hits()
if H==nil or type(H.blast)~="function"then return 0 end
local n,bK=H.blast(x,y,z,tank.BLAST,1)
return n,bK
end
function tank.explode(x,y,z)
tank.bang(x,y,z,1)
G.optional("set_camera_shake_from_point",nil,SHAKE_POS_LARGE or 3,x,y,z)
tank.blast_enemies(x,y,z)
local I=br()
if I~=nil and type(I.hit_blocks)=="function"then I.hit_blocks(x,y,z,tank.BLOCK_REACH,"blast")end
tank.throw_mine(x,y,z,true)
aG({ofp=tank.PACKET_BOOM,x=math.floor(x+0.5),y=math.floor(y+0.5),
z=math.floor(z+0.5)})
return false
end
function tank.throw_mine(x,y,z,own)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if G.asks(az(),"lobby_harm_ok")and not az().lobby_harm_ok()then return false end
local H=hits()
if H~=nil and type(H.ride_kind_of)=="function"and H.ride_kind_of(0)~=nil then
if own then return false end
local r=tank.THROW.reach+(H.RIDE_REACH[H.ride_kind_of(0)]or 150)*0.5
if d>=r then return false end
local k=1-d/r
local bX=d<=tank.SHELL_DIRECT+100 and tank.SHELL_HURT*2 or math.max(4,math.floor(tank.SHELL_HURT*2*k+0.5))
return H.take(m,bX,x,y,z,false)~=false
end
if m.action==tank.ACT then return false end
if d>=tank.THROW.reach then return false end
local k=1-d/tank.THROW.reach
local l=math.max(1,math.sqrt(dx*dx+dz*dz))
m.faceAngle.y=R(math.atan(-dx,-dz))
set_mario_action(m,ACT_THROWN_BACKWARD or ACT_FREEFALL,0)
m.vel.y=tank.THROW.up*k
m.forwardVel=-tank.THROW.out*k
m.vel.x,m.vel.z=dx/l*tank.THROW.out*k,dz/l*tank.THROW.out*k
if not(G.asks(az(),"off_round")and not az().off_round())
and(tonumber(m.invincTimer)or 0)<=0 then
local bY=d<=tank.SHELL_DIRECT and tank.SHELL_HURT or math.max(2,math.floor(tank.SHELL_HURT*k+0.5))
m.hurtCounter=math.min((m.hurtCounter or 0)+bY,0x7F)
m.invincTimer=20
end
return true
end
tank.PACKET_BOOM="tankboom"
tank.BOOM_GAP=10
local aw=-9999
function tank.hear_boom(data)
if type(data)~="table"then return false end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)
if x==nil or y==nil or z==nil then return false end
local now=tonumber(G.optional("get_global_timer",0))or 0
if now-aw<tank.BOOM_GAP then return false end
local bT=tank.SHELL_SPEED*tank.SHELL_LIFE
local here=gNetworkPlayers[0]
local a6=false
for i=1,(MAX_PLAYERS or 16)-1 do
local m,bL=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and bL~=nil and bL.connected and m.action==tank.ACT and m.pos~=nil
and here~=nil and bL.currLevelNum==here.currLevelNum and bL.currAreaIndex==here.currAreaIndex then
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if dx*dx+dy*dy+dz*dz<=bT*bT then a6=true;break end
end
end
if not a6 then return false end
aw=now
G.optional("set_camera_shake_from_point",nil,SHAKE_POS_LARGE or 3,x,y,z)
return tank.throw_mine(x,y,z)
end
function tank.shells_frame()
for i=#J,1,-1 do
local s=J[i]
s.age=s.age+1
s.vy=s.vy-tank.SHELL_DROP
local ae=ap(s.x,s.y,s.z,s.vx,s.vy,s.vz)
local bx,by,b4=tank.shell_meets(s.x,s.y,s.z,s.vx,s.vy,s.vz)
if bx~=nil and ae~=nil and ae.hitPos~=nil then
local db=(bx-s.x)^2+(by-s.y)^2+(b4-s.z)^2
local dw=(ae.hitPos.x-s.x)^2+(ae.hitPos.y-s.y)^2+(ae.hitPos.z-s.z)^2
if dw<db then bx=nil end
end
if bx~=nil then
table.remove(J,i)
tank.explode(bx,by,b4)
elseif ae~=nil and ae.surface~=nil and ae.hitPos~=nil then
local cb,cc,cd=ae.hitPos.x,ae.hitPos.y,ae.hitPos.z
table.remove(J,i)
tank.explode(cb,cc,cd)
elseif s.age>tank.SHELL_LIFE or s.y<-10000 then
table.remove(J,i)
else
s.x,s.y,s.z=s.x+s.vx,s.y+s.vy,s.z+s.vz
if s.age%2==0 then tank.puff(E_MODEL_SMOKE or E_MODEL_SPARKLES,s.x,s.y,s.z,0.5,8)end
end
end
end
function tank.frame(m)
if m==nil or m.playerIndex~=0 then return false end
if me==nil then
if tank.lentTo~=nil then return false end
return tank.try_enter(m)
end
if(ao(0)and tank.lentTo==nil)or m.action~=tank.ACT then
if m.action==tank.ACT then return tank.exit(m,"round")end
me=nil
return false
end
local c=m.controller
if c==nil then return false end
local aQ,bz=c.buttonPressed or 0,c.buttonDown or 0
if tank.lentTo==nil and G.has_flag(aQ,Y_BUTTON or 0x0080)and math.abs(me.speed)<tank.EXIT_SPEED then
return tank.exit(m,"a")
end
local aH=me.vy or 0
local al=tank.lentTo~=nil and type(tank.round_drive)=="function"
if al then
tank.round_drive(m,me,c)
else
local turn,bZ,ce,cf=bq().look_input(c)
me.turret=me.turret-turn*tank.AIM_TURN-ce*0.004
me.pitch=me.pitch+bZ*tank.AIM_LIFT+cf*0.003
me.pitch=math.max(tank.PITCH_MIN,math.min(tank.PITCH_MAX,me.pitch))
if me.hold then tank.drive(me,0,false,false)
else
tank.drive(me,c.stickX,G.has_flag(bz,Z_TRIG or 0x2000),G.has_flag(bz,X_BUTTON or 0x40))
end
end
local aI=(aH<tank.FEEL.fall and(me.vy or 0)==0)and aH or nil
me.feelA,me.feelH=tank.feel_step(0,me.speed,aI)
if aI~=nil and aI<-30 then
me.camKick=-tank.FEEL.camKick*0.7
G.optional("queue_rumble_data_mario",nil,m,4,50)
end
if G.asks(engine(),"feed")then
engine().feed("tank",0,math.abs(me.speed)/tank.MAX_FWD,me.throttle or 0,me.x,me.y+80,me.z)
end
local bM=math.floor(tonumber(G.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
if not al and(G.has_flag(aQ,R_TRIG or 0x10)or G.has_flag(bM,L_MOUSE_BUTTON or 1))then
tank.fire(me)
end
if me.y<-10400 and tank.lentTo==nil then return tank.exit(m,"lost")end
m.pos.x,m.pos.y,m.pos.z=me.x,me.y+tank.SEAT_UP,me.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.y=R(me.yaw+me.turret)
m.actionArg=tank.pack(me.turret,me.pitch,me.anchor)
if G.asks(input(),"claim_camera")then input().claim_camera(m)end
if G.asks(input(),"take")then
for _,b in ipairs({R_TRIG,X_BUTTON,A_BUTTON,B_BUTTON,Z_TRIG,Y_BUTTON})do input().take(m,b)end
end
if G.asks(input(),"lock_movement")then input().lock_movement(m)end
if tank.lentTo==nil and me.anchor~=nil and G.asks(spawner(),"run_over_frame")then
spawner().run_over_frame(m,me.speed,190)
if G.asks(spawner(),"wreck_near")then spawner().wreck_near(m,me.speed,me.anchor%65536)end
end
return true
end
local function T(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function tank.camera_spot(t)
local C=tank.CAM
local cg,ch,ci,dx,dy,dz=tank.muzzle(t)
local bA=math.max(0.2,math.sqrt(dx*dx+dz*dz))
local cj,ck=dx/bA,dz/bA
local cx,cz=t.x-cj*C.back,t.z-ck*C.back
local cy=t.y+tank.TURRET_UP+C.up-dy*C.back*0.45
local ground=G.optional("find_floor_height",nil,cx,cy+200,cz)
if type(ground)=="number"and ground>-10000 and cy<ground+70 then cy=ground+70 end
return cx,cy,cz,cg+dx*C.aim,ch+dy*C.aim,ci+dz*C.aim
end
function tank.camera_between()
if tank.lentTo==nil or type(tank.round_wreck)~="function"or type(tank.round_camera)~="function"then
return false
end
if G.asks(av(),"playing")and av().playing()~=nil then return false end
local at=tank.round_wreck()
if at==nil then return false end
local px,py,pz,bN,b_,bO=tank.round_camera(at)
if px==nil then return false end
local s=gLakituState
if s==nil then return false end
T(s.pos,px,py,pz);T(s.curPos,px,py,pz);T(s.goalPos,px,py,pz)
T(s.focus,bN,b_,bO);T(s.curFocus,bN,b_,bO);T(s.goalFocus,bN,b_,bO)
s.yaw=R(math.atan(bN-px,bO-pz))
return true
end
function tank.camera()
if me==nil then return tank.camera_between()end
local bB,py,bP,bQ,fy,bR
if tank.lentTo~=nil and type(tank.round_camera)=="function"then
bB,py,bP,bQ,fy,bR=tank.round_camera(me)
end
if bB==nil then bB,py,bP,bQ,fy,bR=tank.camera_spot(me)end
me.cam=me.cam or{p={x=bB,y=py,z=bP},f={x=bQ,y=fy,z=bR}}
local P0,F0=me.cam.p,me.cam.f
local ag=me.camKick or 0
if ag~=0 then
ag=ag*tank.FEEL.camDecay
if math.abs(ag)<0.5 then ag=0 end
me.camKick=ag
end
P0.x,P0.y,P0.z=bB,py-ag*0.3,bP
F0.x,F0.y,F0.z=bQ,fy+ag,bR
local s=gLakituState
if s~=nil then
T(s.pos,P0.x,P0.y,P0.z);T(s.curPos,P0.x,P0.y,P0.z);T(s.goalPos,P0.x,P0.y,P0.z)
T(s.focus,F0.x,F0.y,F0.z);T(s.curFocus,F0.x,F0.y,F0.z);T(s.goalFocus,F0.x,F0.y,F0.z)
s.yaw=R(math.atan(F0.x-P0.x,F0.z-P0.z))
end
return true
end
tank.FEEL={k=0.16,damp=0.30,accel=0.008,recoil=0.03,most=0.10,
sink=0.35,sinkMost=18,ease=0.3,tiltEase=0.25,fall=-8,
camKick=26,camDecay=0.62,rumble={5,70}}
tank.feel={}
local function ak(key)
local f=tank.feel[key]
if f==nil then
f={a=0,v=0,h=0,hv=0,speed=nil,est=0,vy=0,fall=0,tilt=0,load=0}
tank.feel[key]=f
end
return f
end
tank.feel_of=ak
function tank.feel_step(key,speed,aJ)
local F,f=tank.FEEL,ak(key)
local d=speed-(f.speed or speed)
f.speed=speed
if math.abs(d)<8 then f.v=f.v+F.accel*d end
if aJ~=nil and aJ<F.fall then f.hv=f.hv+F.sink*aJ end
f.v=f.v-F.k*f.a-F.damp*f.v
f.a=math.max(-F.most,math.min(F.most,f.a+f.v))
f.hv=f.hv-F.k*f.h-F.damp*f.hv
f.h=math.max(-F.sinkMost,math.min(F.sinkMost,f.h+f.hv))
if math.abs(f.a)<1e-4 and math.abs(f.v)<1e-4 then f.a,f.v=0,0 end
if math.abs(f.h)<0.01 and math.abs(f.hv)<0.01 then f.h,f.hv=0,0 end
return f.a,f.h
end
function tank.recoil(aZ,ah)
if aZ==nil then return false end
if ah==nil then
local m=gMarioStates[aZ]
if m==nil then return false end
ah=tank.unpack(m.actionArg)
end
local F,f=tank.FEEL,ak(aZ)
f.v=f.v+F.recoil*math.cos(ah or 0)
if aZ==0 and me~=nil then
me.camKick=F.camKick
local m=gMarioStates[0]
if m~=nil then G.optional("queue_rumble_data_mario",nil,m,F.rumble[1],F.rumble[2])end
end
return true
end
function tank.shooter_near(x,z)
local best,bl=nil,(tank.MUZZLE[3]+260)^2
for i=1,(MAX_PLAYERS or 16)-1 do
if tank.remote_driver(i)then
local p=gMarioStates[i].pos
local d=(p.x-x)^2+(p.z-z)^2
if d<bl then best,bl=i,d end
end
end
return best
end
function tank.remote_feel(i,x,y,z,yaw)
local F,f=tank.FEEL,ak(i)
if f.x~=nil and(x-f.x)^2+(z-f.z)^2<400*400 then
local raw=(x-f.x)*math.sin(yaw)+(z-f.z)*math.cos(yaw)
local before=f.est
f.est=f.est+(raw-f.est)*F.ease
f.load=f.load+(math.min(1,math.abs(f.est-before)/tank.ACCEL)-f.load)*F.ease
f.vy=f.vy+((y-f.y)-f.vy)*0.5
end
f.x,f.y,f.z=x,y,z
local a7=nil
if f.vy<F.fall then
f.fall=math.min(f.fall,f.vy)
elseif f.fall<F.fall and f.vy>-1 then
a7,f.fall=f.fall*2,0
end
local want=f.want
if want==nil or f.wx~=x or f.wy~=y or f.wz~=z or f.wyaw~=yaw then
local b5=X(x+math.sin(yaw)*150,y,z+math.cos(yaw)*150)
local by=X(x-math.sin(yaw)*150,y,z-math.cos(yaw)*150)
want=(b5~=nil and by~=nil)and math.atan(b5-by,300)or 0
f.want,f.wx,f.wy,f.wz,f.wyaw=want,x,y,z,yaw
end
f.tilt=f.tilt+(want-f.tilt)*F.tiltEase
local a,h=tank.feel_step(i,f.est,a7)
return f.tilt+a,h
end
tank.TRACK_X=118
tank.TRACK_PHASES=6
tank.TRACK_PITCH=(2*(188+184)+2*math.pi*28)/46
local models=nil
function tank.models()
if models~=nil then return models end
local bC=G.optional("smlua_model_util_get_id",nil,"of_tank_hull_geo")
local a8=G.optional("smlua_model_util_get_id",nil,"of_tank_turret_geo")
if type(bC)~="number"or type(a8)~="number"then return nil end
local tracks={}
for n=0,tank.TRACK_PHASES-1 do
local id=G.optional("smlua_model_util_get_id",nil,"of_tank_track"..n.."_geo")
tracks[n]=(type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL))and id or nil
end
local whole=G.optional("smlua_model_util_get_id",nil,"of_tank_whole_geo")
if type(whole)~="number"or(E_MODEL_ERROR_MODEL~=nil and whole==E_MODEL_ERROR_MODEL)then whole=nil end
models={hull=bC,turret=a8,tracks=tracks,whole=whole}
return models
end
function tank.model_of(part)
local M=tank.models()
if M==nil then return nil end
if part=="track"then return M.tracks[0]end
return M[part]
end
tank.TRACK_SHOWN=0.45
tank.tracksOf={}
function tank.track_step(key,x,z,yaw)
local st=tank.tracksOf[key]
if st==nil then
st={x=x,z=z,yaw=yaw,left=0,right=0}
tank.tracksOf[key]=st
end
local dx,dz=x-st.x,z-st.z
local a_=dx*math.sin(yaw)+dz*math.cos(yaw)
local turn=(yaw-st.yaw+math.pi)%(2*math.pi)-math.pi
if dx*dx+dz*dz>400*400 then a_,turn=0,0 end
local cap=tank.TRACK_PITCH*tank.TRACK_SHOWN
local function bn(d)return math.max(-cap,math.min(cap,d))end
st.left=(st.left+bn(a_-turn*tank.TRACK_X))%(tank.TRACK_PITCH*1000)
st.right=(st.right+bn(a_+turn*tank.TRACK_X))%(tank.TRACK_PITCH*1000)
st.x,st.z,st.yaw=x,z,yaw
local n=tank.TRACK_PHASES
return math.floor(st.left/tank.TRACK_PITCH*n)%n,math.floor(st.right/tank.TRACK_PITCH*n)%n
end
tank.drawn={}
local ax={x=0,y=0,z=0}
local function show(name,id,x,y,z,bo,yaw,scale,aK)
local cl=gamemodes()
if cl==nil or type(cl.show_token)~="function"then return nil end
ax.x,ax.y,ax.z=x,y,z
local token=cl.show_token(name,id,ax)
if token==nil then return nil end
tank.drawn[name]=tank.sceneryRun
token.oPosX,token.oPosY,token.oPosZ=x,y,z
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=bo or 0,yaw or 0,0
if aK~=nil and aK<1 then
local k=scale or 1/tank.K
G.optional("obj_scale_xyz",nil,token,k,k,k*aK)
else
G.optional("obj_scale",nil,token,scale or 1/tank.K)
end
if token.oDrawingDistance~=nil then token.oDrawingDistance=30000 end
local aB=token.header~=nil and token.header.gfx or nil
if aB~=nil and aB.pos~=nil then
aB.pos.x,aB.pos.y,aB.pos.z=x,y,z
aB.angle.x,aB.angle.y,aB.angle.z=bo or 0,yaw or 0,0
end
return token
end
local function hide(name)
if tank.drawn[name]and gamemodes()~=nil and type(gamemodes().hide_token)=="function"then
gamemodes().hide_token(name)
end
tank.drawn[name]=nil
end
local function ad(names,x,y,z,O,a9,b0)
local M=tank.models()
if M==nil then return false end
local aF=R(-(b0 or 0))
show(names[1],M.hull,x,y,z,aF,R(O))
show(names[2],M.turret,x,y+tank.TURRET_UP,z,aF,R(O+a9))
local left,bp=tank.track_step(names[1],x,z,O)
local cm,cn=math.cos(O),math.sin(O)
local b6,b7=cm*tank.TRACK_X,-cn*tank.TRACK_X
if M.tracks[left]~=nil then show(names[3],M.tracks[left],x+b6,y,z+b7,aF,R(O))end
if M.tracks[bp]~=nil then show(names[4],M.tracks[bp],x-b6,y,z-b7,aF,R(O))end
return true
end
tank.draw_one=ad
local ay={}
tank.ROUND_SHELLS_MAX=80
tank.roundShells={}
for i=1,tank.FLIGHTS_MAX+8+tank.ROUND_SHELLS_MAX do ay[i]="tankShell"..i end
local U=nil
tank.TRACER_TAIL=78*4
function tank.trail_share(f)
local speed=math.sqrt((f.vx or 0)^2+(f.vy or 0)^2+(f.vz or 0)^2)
local went=(tonumber(f.age)or 1e9)*speed
local whole=tank.TRACER_TAIL*tank.SHELL_SCALE
if whole<=0 then return 1 end
return math.max(0.04,math.min(1,went/whole))
end
function tank.draw_shells()
if U==nil then
local id=G.optional("smlua_model_util_get_id",nil,tank.SHELL_MODEL)
U=(type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL))and id or false
end
if U==false then return 0 end
local n=0
for _,list in ipairs({J,tank.flights,tank.roundShells})do
for _,f in ipairs(list)do
n=n+1
local name=ay[n]
if name==nil then return n-1 end
local bS=math.sqrt(f.vx*f.vx+f.vz*f.vz)
show(name,U,f.x,f.y,f.z,R(-math.atan(f.vy,bS)),R(math.atan(f.vx,f.vz)),
tank.SHELL_SCALE,tank.trail_share(f))
end
end
return n
end
tank.sceneryRun=0
local ai={}
local am={}
for i=0,(MAX_PLAYERS or 16)-1 do
am[i]={"tankP"..i.."H","tankP"..i.."T","tankP"..i.."L","tankP"..i.."R"}
end
local P={}
local function aL(id)
local names=P[id]
if names==nil then
names={"tank"..id.."H","tank"..id.."T","tank"..id.."L","tank"..id.."R"}
P[id]=names
end
return names
end
function tank.scenery()
local n=0
local run=tank.sceneryRun%1000000+1
tank.sceneryRun=run
local bD=tank.ACT
local list=tank.anchors()
if list~=aU then
for id in pairs(ai)do ai[id]=nil end
if me~=nil and me.anchor~=nil then ai[me.anchor%65536]=true end
if bD~=nil then
for i=1,(MAX_PLAYERS or 16)-1 do
if tank.remote_driver(i)then
local bE=tank.anchor_of_arg(gMarioStates[i].actionArg)
if bE~=0 then ai[bE]=true end
end
end
end
if not ao(0)then
for _,a in ipairs(list)do
if(a.id==0 or not ai[a.id%65536])
and not(G.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))then
local names=aL(a.id)
if ad(names,a.x,a.y,a.z,(a.yaw or 0)/32768*math.pi,0,0)then
n=n+1
end
end
end
end
end
if bD~=nil then
for i=0,(MAX_PLAYERS or 16)-1 do
local m,b8=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and b8~=nil and b8.connected and m.action==bD
and(i==0 or tank.remote_driver(i))then
local names=am[i]
if i==0 and me~=nil then
ad(names,me.x,me.y+(me.feelH or 0),me.z,me.yaw,me.turret,
(me.tilt or 0)+(me.feelA or 0))
else
local bU=tank.unpack(m.actionArg)
local yaw=(m.faceAngle.y or 0)/32768*math.pi-bU
local x,y,z=m.pos.x,m.pos.y-tank.SEAT_UP,m.pos.z
local b1,h=tank.remote_feel(i,x,y,z,yaw)
ad(names,x,y+h,z,yaw,bU,b1)
local f=tank.feel[i]
if f~=nil and G.asks(engine(),"feed")then
engine().feed("tank",i,math.abs(f.est)/tank.MAX_FWD,f.load,x,y+80,z)
end
end
n=n+1
end
end
end
tank.draw_shells()
for name,at in pairs(tank.drawn)do
if at~=run then hide(name)end
end
return n
end
local function aM(m)
if m==nil then return 0 end
G.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_LEFT or 0)
if m.marioObj~=nil and m.marioObj.header~=nil then
local a0=m.marioObj.header.gfx~=nil and m.marioObj.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if a0~=nil and not G.has_flag(a0.flags or 0,hidden)then a0.flags=(a0.flags or 0)+hidden end
local aR=m.marioObj.header.gfx
if aR~=nil and aR.pos~=nil then
aR.pos.x,aR.pos.y,aR.pos.z=m.pos.x,m.pos.y,m.pos.z
aR.angle.y=m.faceAngle.y
end
end
return 0
end
tank.act_tank=aM
if tank.ACT~=nil then at_load("hook_mario_action",tank.ACT,{every_frame=aM})end
tank.SAME_AREA_WARP=WARP_TYPE_SAME_AREA or 3
function tank.forget()
for i=#tank.puffs,1,-1 do tank.puffs[i]=nil end
for i=#J,1,-1 do J[i]=nil end
for id in pairs(tank.kept)do tank.kept[id]=nil end
for id in pairs(P)do P[id]=nil end
for key in pairs(tank.tracksOf)do tank.tracksOf[key]=nil end
for key in pairs(tank.feel)do tank.feel[key]=nil end
for i=#tank.flights,1,-1 do tank.flights[i]=nil end
G.watch_dirty(tank.watch)
return true
end
function tank.warped(bf)
if bf==tank.SAME_AREA_WARP then return false end
return tank.forget()
end
if OF.spawner~=nil and type(OF.spawner.LIST)=="table"and tank.BHV~=nil then
local a1=at_load("smlua_model_util_get_id","of_tank_hull_geo")
if type(a1)~="number"or(E_MODEL_ERROR_MODEL~=nil and a1==E_MODEL_ERROR_MODEL)then
a1=E_MODEL_NONE
end
table.insert(OF.spawner.LIST,{key="tank",name="Tank",bhv=tank.BHV,model=a1,ground=true})
if type(OF.spawner.SIZELESS)=="table"then OF.spawner.SIZELESS.tank=true end
if type(OF.spawner.ride_row)=="function"then
OF.spawner.ride_row("tank",function(m)
local t=tank.mine()
return t~=nil and t.anchor~=nil and tank.ACT~=nil and m.action==tank.ACT
end,function(m,why)return tank.exit(m,why or"x")end)
end
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(tank.PACKET_SHOT,{fields={x="int",y="int",z="int",u="int",v="int",w="int"}},
tank.hear_shot)
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(tank.PACKET_BOOM,{fields={x="int",y="int",z="int"}},tank.hear_boom)
end
hook_event(HOOK_ON_LEVEL_INIT,function()tank.forget()end)
hook_event(HOOK_ON_WARP,function(bg)tank.warped(bg)end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)tank.frame(m)end,OF.LOCAL_MARIO)
if HOOK_ON_HUD_RENDER_BEHIND~=nil then hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()
if OF.util.menu_has_screen()then return end
tank.aim_hud()
end,{group="FREE"})end
hook_event(HOOK_UPDATE,function()
tank.shells_frame()
tank.flights_frame()
tank.puffs_frame()
tank.scenery()
tank.camera()
end)
function tank.ready()
return true
end
