OF=OF or{}
OF.shellride=OF.shellride or{}
local G=OF.shellride
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.RIDE_GROUND=at_load("allocate_mario_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING|ACT_FLAG_RIDING_SHELL|ACT_FLAG_ATTACKING)G.RIDE_AIR=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_RIDING_SHELL|ACT_FLAG_ATTACKING)G.RIDE_HIT=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_RIDING_SHELL)G.JUMP_VEL=42.0
G.JUMP_FROM_SPEED=0.25
G.WALL_KEEP=0.34
G.TOP_SPEED=64.0
G.HIT_SPIN,G.HIT_TUMBLE,G.HIT_LAUNCH=1,2,3
G.HIT={[G.HIT_SPIN]={up=12,keep=0.3,frames=45},[G.HIT_TUMBLE]={up=30,keep=0.2,frames=45},[G.HIT_LAUNCH]={up=55,keep=0.0,frames=60},}G.AIR_LIFT=42.0
G.GROUND_LIFT=45.0
G.TILT_ROLL=0x1800
G.TILT_LEAN=0x1000
G.TILT_STEP=0x200
local function N(m)
local o=m.marioObj
if o==nil or o.header==nil or o.header.gfx==nil or o.header.gfx.pos==nil then return end
local bl=o.header.gfx.pos
bl.x,bl.y,bl.z=m.pos.x,m.pos.y+G.AIR_LIFT,m.pos.z
end
G.lift_the_rider=N
local function bA(v)if v>=0 then return math.floor(v)end
return-math.floor(-v)end
local function T(v)return((bA(v)+0x8000)%0x10000)-0x8000
end
local function aA(bn,target,b9,ca)if bn<target then return math.min(bn+b9,target)end
return math.max(bn-ca,target)end
G.lent=G.lent or{}
function G.tilt_ground(m,aZ)if m==nil or m.pos==nil then return false end
local o=m.marioObj
local aB=o~=nil and o.header~=nil and o.header.gfx or nil
if aB==nil or aB.pos==nil or aB.angle==nil then return false end
local bK=tonumber(m.forwardVel)or 0
local b0=T(((m.faceAngle~=nil and m.faceAngle.y)or 0)-(aZ or 0))
local aL=T(-T(b0*bK/12))
local a_=T(bK*170)aL=math.max(-G.TILT_ROLL,math.min(G.TILT_ROLL,aL))a_=math.max(0,math.min(G.TILT_LEAN,a_))
local ab=m.marioBodyState
local aq=aL
if ab~=nil and ab.torsoAngle~=nil then
local aj=ab.torsoAngle
aj.z=aA(tonumber(aj.z)or 0,aL,G.TILT_STEP,G.TILT_STEP)aj.x=aA(tonumber(aj.x)or 0,a_,G.TILT_STEP,G.TILT_STEP)aj.y=0
if ab.headAngle~=nil then ab.headAngle.x,ab.headAngle.y,ab.headAngle.z=0,0,0 end
ab.allowPartRotation=true
if m.playerIndex~=nil then G.lent[m.playerIndex]=true end
aq=aj.z
end
aB.angle.z=aq
aB.pos.x,aB.pos.y,aB.pos.z=m.pos.x,m.pos.y+G.GROUND_LIFT,m.pos.z
return true
end
G.carWorn=G.carWorn or{}
function G.hand_back(m)if m~=nil and m.playerIndex~=nil and G.carWorn[m.playerIndex]and not G.in_car(m)then
G.carWorn[m.playerIndex]=nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
if m~=nil and m.playerIndex==0 and G.carState~=nil and not G.on_the_ride(m)then
G.car_forget()if m.faceAngle~=nil then m.faceAngle.x,m.faceAngle.z=0,0 end
end
if m==nil or m.playerIndex==nil or not G.lent[m.playerIndex]then return false end
if G.RIDE_GROUND~=nil and m.action==G.RIDE_GROUND then return false end
G.lent[m.playerIndex]=nil
local X=m.marioBodyState
if X==nil then return true end
X.allowPartRotation=false
if X.torsoAngle~=nil then X.torsoAngle.x,X.torsoAngle.y,X.torsoAngle.z=0,0,0 end
if X.headAngle~=nil then X.headAngle.x,X.headAngle.y,X.headAngle.z=0,0,0 end
return true
end
function G.shell_place(m)if m==nil or m.pos==nil then return nil end
local o=m.marioObj
local ad=o~=nil and o.header~=nil and o.header.gfx or nil
local yaw=(o~=nil and o.oMoveAngleYaw)or(m.faceAngle~=nil and m.faceAngle.y)or 0
local a0=G.RIDE_AIR~=nil and(m.action==G.RIDE_AIR or m.action==G.RIDE_HIT)
local drawn=a0 and ad~=nil and ad.pos~=nil and ad.angle~=nil
and math.abs((ad.pos.x or 0)-m.pos.x)<1 and math.abs((ad.pos.z or 0)-m.pos.z)<1
and math.abs((ad.pos.y or 0)-m.pos.y)<400
local ax=drawn and(ad.angle.x or 0)or 0
local aM=drawn and(ad.angle.z or 0)or 0
if ax==0 and aM==0 then return m.pos.x,m.pos.y,m.pos.z,0,yaw,0 end
local px,py,pz=ad.pos.x,ad.pos.y,ad.pos.z
local a1=G.AIR_LIFT
local k=math.pi/0x8000
local cb,cx=math.sin(ax*k),math.cos(ax*k)
local sy,cy=math.sin(yaw*k),math.cos(yaw*k)
local sr,cr=math.sin(aM*k),math.cos(aM*k)
local ux=-sr*cy+cr*cb*sy
local uy=cr*cx
local uz=sr*sy+cr*cb*cy
px,py,pz=px-a1*ux,py-a1*uy,pz-a1*uz
return px,py,pz,ax,yaw,aM
end
function G.place_shell(token,m)if token==nil then return false end
local x,y,z,a5,yaw,bo=G.shell_place(m)if x==nil then return false end
token.oPosX,token.oPosY,token.oPosZ=x,y,z
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=a5,yaw,bo
local al=token.header~=nil and token.header.gfx or nil
if al~=nil and al.pos~=nil and al.angle~=nil then
al.pos.x,al.pos.y,al.pos.z=x,y,z
al.angle.x,al.angle.y,al.angle.z=a5,yaw,bo
end
return true
end
function G.on_the_ride(m)if m==nil or G.RIDE_GROUND==nil then return false end
return m.action==G.RIDE_GROUND or m.action==G.RIDE_AIR
or m.action==G.RIDE_HIT
end
G.REST_BRAKE=0.85
G.REST_STILL=1.0
G.restAt=nil
G.restSeen=-10
function G.rest_speed(v)v=(tonumber(v)or 0)*G.REST_BRAKE
if math.abs(v)<G.REST_STILL then return 0 end
return v
end
function G.end_rest(m)if m==nil or m.playerIndex~=0 or not G.on_the_ride(m)then
G.restAt=nil
return false
end
local now=OF.util.optional("get_global_timer",0)or 0
if now-G.restSeen>2 then G.restAt=nil end
G.restSeen=now
if OF.input~=nil and type(OF.input.freeze)=="function"then OF.input.freeze(m)end
local v=G.rest_speed(m.forwardVel)m.forwardVel=v
if m.action~=G.RIDE_GROUND or v~=0 then
G.restAt=nil
return true
end
local at=G.restAt
if at==nil then
at={x=m.pos.x,y=m.pos.y,z=m.pos.z}G.restAt=at
end
m.pos.x,m.pos.y,m.pos.z=at.x,at.y,at.z
m.vel.x,m.vel.z=0,0
local aQ=G.carState
if aQ~=nil and aQ.car~=nil and G.car_mode()then
aQ.car.x,aQ.car.z,aQ.car.vx,aQ.car.vz=at.x,at.z,0,0
aQ.x,aQ.z=at.x,at.z
end
return true
end
local function a6(v)v=math.floor(v+0.5)%0x10000
if v>=0x8000 then v=v-0x10000 end
return v
end
G.s16=a6
function G.spin_plan(yaw,want,bB,frames,rate)
local left=frames-bB
if left<=0 then return want%0x10000 end
local d=(want-yaw)%0x10000
local k=math.floor((rate*(left+1)-d)/0x10000+0.5)if k<0 then k=0 end
return math.floor(yaw+(d+k*0x10000)/(left+1)+0.5)%0x10000
end
G.spinFrom=nil
function G.spin_yaw(m,yaw,rate)yaw=(yaw or 0)%0x10000
if m==nil or m.playerIndex~=0 then return(yaw+rate)%0x10000 end
if(m.actionTimer or 0)<=1 or G.spinFrom==nil then G.spinFrom=yaw end
local want=G.ask~=nil and G.ask(m,"spin_heading")or nil
if type(want)~="number"then return(yaw+rate)%0x10000 end
local cc=G.HIT[m.actionArg]or G.HIT[G.HIT_SPIN]return G.spin_plan(yaw,want,m.actionTimer or 1,cc.frames,rate)end
G.SLIDE_HEAD_ON=0.3
function G.wall_slide(v,yaw,bf,bg)
local nl=math.sqrt(bf*bf+bg*bg)if nl<0.1 or v==0 then return v,yaw end
bf,bg=bf/nl,bg/nl
local a=(yaw or 0)*math.pi/0x8000
local vx,vz=math.sin(a)*v,math.cos(a)*v
local into=vx*bf+vz*bg
if into>=0 then return v,yaw end
local tx,tz=vx-into*bf,vz-into*bg
local a7=math.sqrt(tx*tx+tz*tz)if a7<math.abs(v)*G.SLIDE_HEAD_ON then return 0,yaw end
local a2=v<0 and-1 or 1
return a7*a2,a6(math.atan(tx*a2,tz*a2)*0x8000/math.pi)end
function G.slides()
local modes=OF.gamemodes
local bL=modes~=nil and type(modes.current)=="function"and modes.current()or nil
return bL~=nil and bL.wallSlide==true
end
function G.slide_off_wall(m)if m==nil or m.playerIndex~=0 or not G.slides()then return false end
local w=m.wall
if w==nil or w.normal==nil then return false end
local v,yaw=G.wall_slide(m.forwardVel or 0,m.faceAngle.y or 0,w.normal.x,w.normal.z)m.faceAngle.y=yaw
if m.marioObj~=nil then m.marioObj.oMoveAngleYaw=yaw end
mario_set_forward_vel(m,v)return true
end
local P={x=0,y=0,z=0}G.CAR_WALL_UPS={40,140}
function G.car_slide_walls(c)if resolve_and_return_wall_collisions==nil then return false end
local bM=false
for _,up in ipairs(G.CAR_WALL_UPS)do
P.x,P.y,P.z=c.x,c.y+up,c.z
local wall=resolve_and_return_wall_collisions(P,0,90)if wall~=nil and wall.normal~=nil then
local n=wall.normal
c.x,c.z=P.x,P.z
local vn=c.vx*n.x+c.vz*n.z
if vn<0 then c.vx,c.vz=c.vx-n.x*vn,c.vz-n.z*vn end
bM=true
end
end
return bM
end
G.RAM_REACH=110
G.RAM_HIGH=150
G.RAM_LEAST=6
G.RAM_MOST=60
G.RAM_KICK=0.85
G.RAM_EASE=0.75
function G.ram_kick(mx,mz,bN,bO,ox,oz,cd,ce)
local nx,nz=mx-ox,mz-oz
local d=math.sqrt(nx*nx+nz*nz)if d>G.RAM_REACH then return nil end
if d<1 then
nx,nz=-bN,-bO
d=math.sqrt(nx*nx+nz*nz)if d<0.001 then return nil end
end
nx,nz=nx/d,nz/d
local aI=(cd-bN)*nx+(ce-bO)*nz
if aI<G.RAM_LEAST then return nil end
local k=math.min(aI,G.RAM_MOST)*G.RAM_KICK
return nx*k,nz*k
end
function G.ram_split(cf,yaw,bP,bQ)
local a=(yaw or 0)*math.pi/0x8000
local fx,fz=math.sin(a),math.cos(a)
local aN=bP*fx+bQ*fz
return math.max(0,(cf or 0)+aN),bP-fx*aN,bQ-fz*aN
end
G.shove={x=0,z=0}
local J={x=0,y=0,z=0}
function G.shove_step(m)
local sv=G.shove
if math.abs(sv.x)+math.abs(sv.z)<0.5 then
sv.x,sv.z=0,0
return false
end
J.x,J.y,J.z=m.pos.x+sv.x,m.pos.y,m.pos.z+sv.z
if resolve_and_return_wall_collisions~=nil then resolve_and_return_wall_collisions(J,60,50)end
local floor=find_floor_height~=nil and find_floor_height(J.x,m.pos.y+100,J.z)or 0
if floor>-10000 then
m.pos.x,m.pos.z=J.x,J.z
sv.x,sv.z=sv.x*G.RAM_EASE,sv.z*G.RAM_EASE
else
sv.x,sv.z=0,0
end
return true
end
function G.turn_around(m)
local yaw=m.faceAngle.y or 0
if yaw>=0 then yaw=yaw-0x8000 else yaw=yaw+0x8000 end
m.faceAngle.y=yaw
if m.marioObj~=nil then m.marioObj.oMoveAngleYaw=yaw end
end
local function shape(m,cg)
local modes=OF.gamemodes
if modes==nil or modes.current==nil then return end
local mode=modes.current()if mode==nil or type(mode.shape_ride)~="function"then return end
mode.shape_ride(m,cg)end
G.shape=shape
local function bp(m,name)
local modes=OF.gamemodes
if modes==nil or modes.current==nil then return nil end
local mode=modes.current()if mode==nil or type(mode[name])~="function"then return nil end
return mode[name](m)end
G.ask=bp
G.KART_TURN=0x600
G.KART_DEAD=12
G.KART_AIR=0.5
G.KART_BRAKE=2.5
function G.kart_turn(sx)sx=tonumber(sx)or 0
local bR=math.abs(sx)if bR<=G.KART_DEAD then return 0 end
local share=math.min(1,(bR-G.KART_DEAD)/(64-G.KART_DEAD))share=share*share*(3-2*share)*0.5+share*0.5
return sx<0 and-share or share
end
function G.kart_input(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode==nil or mode.kartSteer~=true then return false end
local cz=tonumber(m.controller.stickX)or 0
local cA=tonumber(m.controller.stickY)or 0
local face=(m.faceAngle~=nil and m.faceAngle.y)or 0
local turn=G.kart_turn(cz)
local yaw=math.floor(face-turn*G.KART_TURN)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.intendedYaw=yaw
if mode.gasButtons==true then
local bq=m.controller.buttonDown or 0
local B=G.buttons()
local ch=OF.util.has_flag(bq,B.gas)
local a8=OF.util.has_flag(bq,B.brake)m.intendedMag=(ch and not a8)and 32 or 0
if a8 and(m.forwardVel or 0)>0 then
m.forwardVel=math.max(0,(m.forwardVel or 0)-G.KART_BRAKE)end
return true
end
m.intendedMag=math.max(0,math.min(32,cA/64*32))return true
end
G.CAR={top=64,push=900,ceiling=(OF.gm_shellrace~=nil and OF.gm_shellrace.SPEED_CEILING)or 140,stepAt=24,turn=1.8,gravity=1700,hitSpin=0x1000,kartTurn=420,pinned=0.5,slideGrip=0.3,}G.carState=nil
local function ak()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return nil end
return modes.current()end
function G.cart_mode()return OF.shellcart~=nil and type(OF.shellcart.on)=="function"and OF.shellcart.on()end
function G.car_mode()
local mode=ak()return mode~=nil and mode.carRide==true and OF.sscar~=nil and OF.turbosoccer~=nil
and type(OF.turbosoccer.level_arena)=="function"and not G.cart_mode()end
function G.in_car(m)return G.on_the_ride(m)and G.car_mode()end
function G.buttons()
local ci=OF.turbosoccer
local B=ci~=nil and ci.BUTTONS or{}return{gas=B.gas or Z_TRIG or 0x2000,brake=B.brake or X_BUTTON or 0x0040,hop=B.jump or A_BUTTON or 0x8000,item=B.boost or B_BUTTON or 0x4000,}end
G.slide={on=false}
function G.slide_step(bC,cB,bS)
local bD=OF.turbosoccer
local bE=bD~=nil and bD.SLIDE_STEER or 0.35
local speed=(bD~=nil and bD.SLIDE_SPEED or 450)/30
local s=G.slide
if not bC then
s.on=false
elseif s.on then
if math.abs(bS)<speed*0.6 then s.on=false end
elseif math.abs(cB)>=bE and math.abs(bS)>=speed then
s.on=true
end
return s.on
end
G.KART_FEEL={dead=0.12,curve=2,ease=0.35,yaw={{420,140},{1000,145},{1920,130},{2600,118},{4200,105}},slide={{420,190},{1000,205},{1920,200},{2600,185},{4200,165}},}G.kartSteerPos=0
function G.kart_feel_shape(cC)
local F=G.KART_FEEL
local x=math.max(-1,math.min(1,(tonumber(cC)or 0)/64))
local bT=math.abs(x)if bT<=F.dead then return 0 end
local share=math.min(1,(bT-F.dead)/(1-F.dead))^F.curve
return x<0 and-share or share
end
function G.kart_feel_steer(cj,bh)
local aC=G.kartSteerPos or 0
if bh then
local x=math.max(-1,math.min(1,(tonumber(cj)or 0)/64))if math.abs(x)<0.08 then x=0 end
G.kartSteerPos=x
return x
end
local want=G.kart_feel_shape(cj)aC=aC+(want-aC)*G.KART_FEEL.ease
if math.abs(want-aC)<0.01 then aC=want end
G.kartSteerPos=aC
return aC
end
function G.kart_feel_tables()if G.feelCurve~=nil then return G.feelCurve,G.feelSlide end
local cN,F=OF.sscar,G.KART_FEEL
local function a3(points,x)if x<=points[1][1]then return points[1][2]end
for i=2,#points do
local a,b=points[i-1],points[i]if x<=b[1]then return a[2]+(b[2]-a[2])*(x-a[1])/(b[1]-a[1])end
end
return points[#points][2]end
local least=F.yaw[1][1]
local am,ao={},{}for v=0,4400,100 do
local at=math.max(v,least)
local k=a3(F.yaw,at)*math.pi/180/at
local br=a3(F.slide,at)*math.pi/180/at
am[#am+1]={v,k}ao[#ao+1]={v,a3(cN.STEER_ANGLE,v)*br/k}end
G.feelCurve,G.feelSlide=am,ao
return am,ao
end
function G.car_input(m)
local O={throttle=0,steer=0,pitch=0,yaw=0,roll=0,jump=false,boost=false,handbrake=false}
local pad=m.controller
if pad==nil then return O end
local ss=OF.turbosoccer
local c=G.carState~=nil and G.carState.car or nil
if ss~=nil and type(ss.read_input)=="function"and c~=nil then
O=ss.read_input(m,c,true)else
local b1=(tonumber(pad.stickX)or 0)/64
if math.abs(b1)<0.08 then b1=0 end
O.steer=math.max(-1,math.min(1,b1))end
O.jump,O.boost,O.roll,O.pitch,O.yaw=false,false,0,0,0
if ss~=nil and type(ss.triggers_off_camera)=="function"then ss.triggers_off_camera(m)end
local B=G.buttons()
local bs=pad.buttonDown or 0
local bU=OF.util.has_flag(bs,B.gas)
local a9=OF.util.has_flag(bs,B.brake)
local ck=c~=nil and OF.sscar.forward_speed(c)/30 or(tonumber(m.forwardVel)or 0)
local aJ=G.slide_step(a9,O.steer,ck)
local mode=ak()if mode~=nil and mode.kartFeel==true then
O.steer=G.kart_feel_steer(tonumber(pad.stickX)or 0,aJ)end
if aJ then
O.handbrake,O.throttle=true,bU and 1 or 0
elseif a9 then
O.handbrake,O.throttle=false,-1
elseif bU then
O.handbrake,O.throttle=false,1
else
O.handbrake,O.throttle=false,0
end
return O
end
local function bi(yaw)return(yaw or 0)*360/65536 end
function G.car_seat(m)
local cL=OF.sscar
local y=m.pos.y
local fy=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+80,m.pos.z)if type(fy)=="number"and fy>-10000 and m.pos.y-fy<40 then y=fy+cL.REST end
local c=cL.new_car(m.pos.x,y,m.pos.z,bi(m.faceAngle.y),0)
local bV=(tonumber(m.forwardVel)or 0)*30
c.vx,c.vz=c.f.x*bV,c.f.z*bV
c.vy=(tonumber(m.vel.y)or 0)*30
local cl={car=c}G.carState=cl
return cl
end
function G.car_bridge(m)
local st=G.carState
if st==nil or st.x==nil then return G.car_seat(m)end
local dx,dy,dz=m.pos.x-st.x,m.pos.y-st.y,m.pos.z-st.z
if dx*dx+dy*dy+dz*dz>4 then return G.car_seat(m)end
local cw,c=OF.sscar,st.car
local yaw=m.faceAngle.y or 0
local bt=((yaw-st.yaw+0x8000)%0x10000)-0x8000
if bt~=0 then
local bF,_,b2=cw.euler(c.f,c.u)cw.frame_into(bF,yaw,b2,c.f,c.u)
local sp=math.sqrt(c.vx*c.vx+c.vz*c.vz)
local cm=cw.forward_speed(c)if sp>1 then
local s=cm>=0 and 1 or-1
c.vx,c.vz=c.f.x*sp*s,c.f.z*sp*s
end
end
if math.abs((tonumber(m.vel.y)or 0)-st.vy)>0.01 then c.vy=(tonumber(m.vel.y)or 0)*30 end
local want=tonumber(m.forwardVel)or 0
if math.abs(want-st.fwd)>0.001 then
local have=cw.forward_speed(c)
local add=want*30-have
c.vx,c.vy,c.vz=c.vx+c.f.x*add,c.vy+c.f.y*add,c.vz+c.f.z*add
end
return st
end
local function aD(m,a4)
local cM,c=OF.sscar,a4.car
m.pos.x,m.pos.y,m.pos.z=c.x,c.y,c.z
m.vel.x,m.vel.y,m.vel.z=c.vx/30,c.vy/30,c.vz/30
local bG,yaw,b3=cM.euler(c.f,c.u)m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=T(bG),T(yaw),T(b3)m.forwardVel=cM.forward_speed(c)/30
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
if m.marioObj~=nil then m.marioObj.oMoveAngleYaw=m.faceAngle.y end
a4.x,a4.y,a4.z=m.pos.x,m.pos.y,m.pos.z
a4.vy,a4.fwd,a4.yaw=m.vel.y,m.forwardVel,m.faceAngle.y
end
local R=nil
function G.car_field()if R~=nil then return R end
local LA=OF.turbosoccer.level_arena()R={scale=1,free=true,groundMinY=LA.groundMinY,kartTurn=G.CAR.kartTurn}R.sdfFn=function(x,y,z)
local d,cD,ny,cE=LA.sdfFn(x,y,z)
local w=tonumber(OF.util.optional("find_water_level",nil,x,z))if w~=nil and w>-10000 and y-w<d and y>w-400 then return y-w,0,1,0 end
return d,cD,ny,cE
end
return R
end
function G.bump_skip(_)return false end
function G.bump_scale(_)return nil end
local b4={}
local function aO(i)
local cF=OF.turbosoccer
local c=cF.car_view(i)if c==nil then return nil end
local o=gMarioStates[i]c.onGround=o.action==G.RIDE_GROUND
c.boosting,c.maxspeed,c.demolished=false,false,false
c.wheels=c.onGround and 4 or 0
return c
end
function G.car_step(m,ba)
local ay,cG=OF.sscar,OF.turbosoccer
local cn=G.car_bridge(m)
local c=cn.car
local aR=c.onGround==true
ba=ba or{throttle=0,steer=0,pitch=0,yaw=0,roll=0}
local C=G.CAR
local bH,bj,aS,aT=ay.GRAVITY,ay.CAR_MAX_SPEED,ay.CURVATURE,ay.SLIDE_GRIP
if G.curve==nil then
G.curve={}for i,pt in ipairs(ay.CURVATURE)do G.curve[i]={pt[1],pt[2]*C.turn}end
end
local ap=ay.SLIDE_ANGLE
local mode=ak()
local ae,av=nil,nil
if mode~=nil and mode.kartFeel==true then ae,av=G.kart_feel_tables()end
ay.GRAVITY,ay.CAR_MAX_SPEED,ay.CURVATURE,ay.SLIDE_GRIP=C.gravity,C.ceiling*30,G.curve,C.slideGrip
if ae~=nil then ay.CURVATURE,ay.SLIDE_ANGLE=ae,av end
local field=G.car_field()
local x0,z0=c.x,c.z
local az=ay.SUBSTEPS
local bb=math.sqrt(c.vx*c.vx+c.vy*c.vy+c.vz*c.vz)/30
if bb>C.stepAt*az then az=math.min(8,math.ceil(bb/C.stepAt))end
local dt=ay.TICK*ay.SUBSTEPS/az
local bI=G.slides()for _=1,az do
local cH,cI=c.x,c.z
ay.car_tick(c,ba,field,dt,nil)if c.onGround and(ba.throttle or 0)>0 then
local bu=ay.forward_speed(c)if bu>=1300 and bu<C.top*30 then
local add=math.min(C.push*dt,C.top*30-bu)c.vx,c.vy,c.vz=c.vx+c.f.x*add,c.vy+c.f.y*add,c.vz+c.f.z*add
end
end
if bI then G.car_slide_walls(c)end
cG.free_hold(c,cH,cI)end
ay.GRAVITY,ay.CAR_MAX_SPEED,ay.CURVATURE,ay.SLIDE_GRIP=bH,bj,aS,aT
ay.SLIDE_ANGLE=ap
local hx,hz=c.x-x0,c.z-z0
local moved=math.sqrt(hx*hx+hz*hz)*30
local bw=math.sqrt(c.vx*c.vx+c.vz*c.vz)if bw>300 and moved<bw*C.pinned then
c.vx,c.vz=hx*30,hz*30
end
for i=1,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[i]
local co=gNetworkPlayers[i]if o~=nil and co~=nil and co.connected and G.on_the_ride(o)then
local dx,dz=o.pos.x-c.x,o.pos.z-c.z
if dx*dx+dz*dz<300*300 and not(G.bump_skip~=nil and G.bump_skip(i))then
local bx=aO(i)if bx~=nil then
local bW,bX=c.vx,c.vz
local bY=ay.car_car(c,bx,false,false,"off")
local k=(bY=="bump"and G.bump_scale~=nil)and G.bump_scale(i)or nil
if k~=nil then
c.vx,c.vz=bW+(c.vx-bW)*k,bX+(c.vz-bX)*k
end
if bY=="bump"then
OF.util.optional("queue_rumble_data_mario",nil,m,4,40)if OF.util.asks(OF.gamemodes,"round_sound")and SOUND_ACTION_METAL_BONK~=nil then
OF.gamemodes.round_sound(SOUND_ACTION_METAL_BONK)end
end
end
end
end
end
local cp=ay.forward_speed(c)if cp>C.ceiling*30 then
local cut=cp-C.ceiling*30
c.vx,c.vy,c.vz=c.vx-c.f.x*cut,c.vy-c.f.y*cut,c.vz-c.f.z*cut
end
aD(m,cn)if c.onGround then return aR and"ground"or"landed"end
return"air"end
function G.car_pose(m)
local cJ=OF.turbosoccer
local t=OF.util.optional("get_global_timer",0)or 0
if OF.util.asks(OF.anim,"wear")and OF.anim.wear(m,cJ.DRIVE_CLIP,t+(m.playerIndex or 0)*7)then
G.carWorn[m.playerIndex or 0]=true
return
end
set_character_animation(m,CHAR_ANIM_RIDING_SHELL)end
function G.car_action(m,aU)G.car_pose(m)if m.playerIndex~=0 then return false end
local aV=nil
if aU~="hit"then
if aU=="ground"then
aV=G.car_input(m)m.intendedMag=(aV.throttle or 0)>0 and 32 or 0
local c=G.carState~=nil and G.carState.car or nil
if c~=nil then m.forwardVel=OF.sscar.forward_speed(c)/30 end
G.car_bridge(m)shape(m,false)else
aV=G.car_input(m)aV.steer=0
G.car_bridge(m)shape(m,true)end
else
local bZ=G.HIT[m.actionArg]or G.HIT[G.HIT_SPIN]if(m.actionTimer or 0)==0 then
m.vel.y=bZ.up
m.forwardVel=(m.forwardVel or 0)*bZ.keep
end
m.actionTimer=(m.actionTimer or 0)+1
m.faceAngle.y=a6(G.spin_yaw(m,m.faceAngle.y or 0,G.CAR.hitSpin))end
local was=m.action
local where=G.car_step(m,aV)if m.action~=was then return false end
if aU=="ground"and where=="air"then
set_mario_action(m,G.RIDE_AIR,0)elseif aU=="air"and where~="air"then
set_mario_action(m,G.RIDE_GROUND,1)elseif aU=="hit"then
local b_=G.HIT[m.actionArg]or G.HIT[G.HIT_SPIN]if m.actionTimer>=b_.frames and where~="air"then set_mario_action(m,G.RIDE_GROUND,1)end
if m.actionTimer>=b_.frames*3 then set_mario_action(m,G.RIDE_AIR,0)end
end
return false
end
function G.paint_of(index)
local b5=OF.turbosoccer
local list=b5~=nil and b5.CAR_PAINTS or nil
if list==nil then return"red"end
if OF.teams~=nil and OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local bz=OF.teams.of(index)if b5.CAR_GEO[bz]~=nil then return bz end
end
local cq=gNetworkPlayers[index]
local gi=cq~=nil and cq.globalIndex or index
return list[(gi%#list)+1]end
function G.draw_car(index,m)if not G.car_mode()then return false end
local cs=OF.turbosoccer
if m==nil or m.pos==nil or not G.on_the_ride(m)then
cs.hide_ride_car(index)return true
end
cs.draw_ride_car(index,m,G.paint_of(index))return true
end
function G.hide_car(index)if OF.turbosoccer~=nil and type(OF.turbosoccer.hide_ride_car)=="function"then
OF.turbosoccer.hide_ride_car(index)end
end
function G.car_forget()G.carState=nil
G.kartSteerPos=0
R=nil
end
function G.car_cleanup()G.car_forget()
local b6=OF.turbosoccer
if b6==nil then return end
for i=0,(MAX_PLAYERS or 16)-1 do G.hide_car(i)end
if type(b6.return_render_hooks)=="function"then b6.return_render_hooks()end
local m=gMarioStates[0]if m~=nil and m.faceAngle~=nil then m.faceAngle.x,m.faceAngle.z=0,0 end
end
local function U(m)if m==nil then return false end
if G.cart_mode()then return OF.shellcart.action(m,"ground")end
if G.car_mode()then return G.car_action(m,"ground")end
local aa=nil
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode~=nil and type(mode.ride_jump)=="function"then aa=mode.ride_jump(m)end
local ct=aa~=nil and aa~=false or(aa==nil and(m.input&INPUT_A_PRESSED)~=0)if ct then
if set_mario_y_vel_based_on_fspeed~=nil then
set_mario_y_vel_based_on_fspeed(m,G.JUMP_VEL,G.JUMP_FROM_SPEED)end
if type(aa)=="number"and aa>0 then m.vel.y=(m.vel.y or 0)+aa end
set_mario_action(m,G.RIDE_AIR,0)N(m)
local aW=m.marioObj~=nil and m.marioObj.header.gfx or nil
if aW~=nil and aW.angle~=nil then
aW.angle.x,aW.angle.y,aW.angle.z=0,m.faceAngle.y or 0,0
end
return false
end
local aE=m.faceAngle.y or 0
G.kart_input(m)update_shell_speed(m)shape(m,false)set_character_animation(m,CHAR_ANIM_RIDING_SHELL)
local step=perform_ground_step(m)if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,G.RIDE_AIR,0)N(m)return false
elseif step==GROUND_STEP_HIT_WALL then
set_mario_particle_flags(m,PARTICLE_VERTICAL_STAR,false)if not G.slide_off_wall(m)then
G.turn_around(m)mario_set_forward_vel(m,(m.forwardVel or 0)*G.WALL_KEEP)end
aE=m.faceAngle.y or 0
end
G.tilt_ground(m,aE)G.roll_sound(m)return false
end
G.act_ground=U
function G.roll_sound(m)if m==nil or m.marioObj==nil then return nil end
local id
if m.floor~=nil and m.floor.type==(SURFACE_BURNING or 0x0001)and SOUND_MOVING_RIDING_SHELL_LAVA~=nil then
id=SOUND_MOVING_RIDING_SHELL_LAVA
elseif SOUND_MOVING_TERRAIN_RIDING_SHELL~=nil then
id=SOUND_MOVING_TERRAIN_RIDING_SHELL+(tonumber(m.terrainSoundAddend)or 0)end
if id==nil then return nil end
OF.util.optional("play_sound",nil,id,m.marioObj.header.gfx.cameraToObject)return id
end
local function ag(m)if m==nil then return false end
if G.cart_mode()then return OF.shellcart.action(m,"air")end
if G.car_mode()then return G.car_action(m,"air")end
set_character_animation(m,CHAR_ANIM_JUMP_RIDING_SHELL)
local b7=G.kart_input(m)if b7 and m.faceAngle~=nil then
local turn=G.kart_turn(m.controller.stickX)
local yaw=math.floor((m.faceAngle.y or 0)-turn*G.KART_TURN*G.KART_AIR)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
m.intendedYaw=yaw
end
if bp(m,"ride_air")~=true then update_air_without_turn(m)end
shape(m,true)
local step=perform_air_step(m,0)N(m)if step==AIR_STEP_LANDED then
local aP=bp(m,"ride_land")if type(aP)=="number"and G.HIT[aP]~=nil then
set_mario_action(m,G.RIDE_HIT,aP)return false
end
set_mario_action(m,G.RIDE_GROUND,1)elseif step==AIR_STEP_HIT_WALL then
if not G.slide_off_wall(m)then mario_set_forward_vel(m,0.0)end
end
return false
end
G.act_air=ag
local function ah(m)if m==nil then return false end
if G.cart_mode()then return OF.shellcart.action(m,"hit")end
if G.car_mode()then return G.car_action(m,"hit")end
local bd=G.HIT[m.actionArg]or G.HIT[G.HIT_SPIN]if(m.actionTimer or 0)==0 then
m.vel.y=bd.up
mario_set_forward_vel(m,(m.forwardVel or 0)*bd.keep)end
m.actionTimer=(m.actionTimer or 0)+1
set_character_animation(m,CHAR_ANIM_JUMP_RIDING_SHELL)m.faceAngle.y=a6(G.spin_yaw(m,m.faceAngle.y or 0,0x1000))
local step=perform_air_step(m,0)N(m)if step==AIR_STEP_LANDED then
m.vel.y=0
if m.actionTimer>=bd.frames then
set_mario_action(m,G.RIDE_GROUND,1)end
elseif step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0.0)end
if m.actionTimer>=bd.frames*3 then set_mario_action(m,G.RIDE_AIR,0)end
return false
end
G.act_hit=ah
if G.RIDE_GROUND~=nil and G.RIDE_AIR~=nil and G.RIDE_HIT~=nil then
hook_event(HOOK_MARIO_UPDATE,function(m)G.hand_back(m)end)at_load("hook_mario_action",G.RIDE_GROUND,{every_frame=U})at_load("hook_mario_action",G.RIDE_AIR,{every_frame=ag})at_load("hook_mario_action",G.RIDE_HIT,{every_frame=ah})end
G.shut=G.shut or{}G.shutIn=nil
local function aF()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)..":"..tostring(np.currActNum)end
local function aG(o)if o==nil or o.activeFlags==0 then return end
o.oIntangibleTimer=-1
G.shut[o]=true
end
function G.shut_the_ways(bJ)
local here=aF()if here~=G.shutIn then G.shut,G.shutIn={},here end
local first=_G.obj_get_first_with_behavior_id
local aX=_G.obj_get_next_with_same_behavior_id
if first~=nil and aX~=nil and _G.id_bhvCannon~=nil then
local o=first(id_bhvCannon)while o~=nil do
aG(o)o=aX(o)end
end
if not bJ then return end
local aK,aY=_G.obj_get_first,_G.obj_get_next
if aK==nil or aY==nil or _G.OBJ_LIST_POLELIKE==nil then return end
local o=aK(OBJ_LIST_POLELIKE)while o~=nil do
if OF.util.has_flag(tonumber(o.oInteractType)or 0,INTERACT_POLE or 0x40)then
aG(o)end
o=aY(o)end
end
function G.open_the_ways()if G.shutIn~=nil and G.shutIn==aF()then
for o in pairs(G.shut)do
if o.activeFlags~=0 and o.oIntangibleTimer==-1 then o.oIntangibleTimer=0 end
end
end
G.shut,G.shutIn={},nil
end
G.FREE_REACH=170
G.FREE_UP=120
G.FREE_HOP=30
G.free=nil
local function ai()return OF.groups~=nil and type(OF.groups.free_here)=="function"and OF.groups.free_here()end
local function aw(id)
local cK=OF.rides
if cK~=nil and type(cK.tag_of)=="function"then return cK.tag_of(id)end
return((math.floor(tonumber(id)or 0))%63)+1
end
local function bk(arg)return math.floor((tonumber(arg)or 0)/0x4000000)%64
end
local function aH(arg,tag)return math.floor(tonumber(arg)or 0)%0x4000000+(tag or 0)*0x4000000
end
function G.free_shell(o)if o==nil or id_bhvKoopaShell==nil then return false end
if OF.util.asks(OF.spawner,"placed_by_a_mod")and not OF.spawner.placed_by_a_mod(o)then return false end
if(tonumber(o.oAction)or 0)~=0 then return false end
local mark=OF.forgemaker~=nil and OF.forgemaker.GAME_MARK or nil
if mark~=nil and o.oBehParams==mark then return false end
return(tonumber(o.oSyncID)or 0)~=0
end
function G.free_shells()
local out={}if id_bhvKoopaShell==nil then return out end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvKoopaShell)
local guard=0
while o~=nil and guard<64 do
guard=guard+1
if G.free_shell(o)then out[#out+1]=o end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
return out
end
function G.free_rider_of(o)if o==nil then return nil end
if G.free~=nil and G.free.o==o then return 0 end
local tag=aw(o.oSyncID)for i=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local cu=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and cu~=nil and cu.connected and G.on_the_ride(m)and bk(m.actionArg)==tag
and(not OF.util.asks(OF.groups,"same")or OF.groups.same(i))then
return i
end
end
return nil
end
function G.free_riding(m)return G.free~=nil and m~=nil and m.playerIndex==0 and G.on_the_ride(m)end
function G.free_door(m)if m==nil or m.playerIndex~=0 or m.pos==nil or G.RIDE_GROUND==nil then return nil end
if G.free~=nil or G.on_the_ride(m)or not ai()then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or m.heldObj~=nil then return nil end
local best,cv=nil,G.FREE_REACH*G.FREE_REACH
for _,o in ipairs(G.free_shells())do
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
if d<=cv and math.abs(m.pos.y-o.oPosY)<=G.FREE_UP and G.free_rider_of(o)==nil then
best,cv=o,d
end
end
if best==nil then return nil end
return{o=best,x=best.oPosX,y=best.oPosY,z=best.oPosZ}end
function G.free_enter(m,a)
local o=a~=nil and a.o or nil
if o==nil or m==nil or G.RIDE_GROUND==nil then return false end
G.free={o=o,id=o.oSyncID,tag=aw(o.oSyncID)}m.pos.x,m.pos.y,m.pos.z=o.oPosX,o.oPosY,o.oPosZ
m.faceAngle.y=o.oFaceAngleYaw or m.faceAngle.y
m.forwardVel=0
set_mario_action(m,G.RIDE_GROUND,0)m.actionArg=aH(m.actionArg,G.free.tag)if SOUND_ACTION_TERRAIN_JUMP~=nil and m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_TERRAIN_JUMP,m.marioObj.header.gfx.cameraToObject)end
return true
end
function G.free_exit(m,why)
local f=G.free
if f==nil then return false end
G.free=nil
if m==nil then return true end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local o=f.o
if why~="lost"and o~=nil and OF.util.alive(o)and(tonumber(o.oSyncID)or 0)==f.id then
local b8=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+80,m.pos.z)
local y=(type(b8)=="number"and b8>-10000)and b8 or m.pos.y
o.oVelX,o.oVelY,o.oVelZ,o.oForwardVel=0,0,0,0
if OF.util.asks(OF.forge,"move_thing")then
OF.forge.move_thing(o,m.pos.x,y,m.pos.z,yaw,"shell")else
o.oPosX,o.oPosY,o.oPosZ=m.pos.x,y,m.pos.z
end
end
if G.on_the_ride(m)then
m.actionArg=0
if why=="y"or why=="x"then
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)m.vel.y=G.FREE_HOP
m.forwardVel=math.min(math.abs(m.forwardVel or 0),16)else
set_mario_action(m,ACT_FREEFALL or ACT_IDLE,0)end
end
G.freeLeftAt=OF.util.optional("get_global_timer",0)return true
end
function G.free_ride_label(m)if not G.free_riding(m)then return nil end
return{word="Get off",glyph="use"}end
function G.free_frame(m)if m==nil or m.playerIndex~=0 or G.free==nil then return false end
if not ai()then return G.free_exit(m,"round")end
local o=G.free.o
if not OF.util.alive(o)or(tonumber(o.oSyncID)or 0)~=G.free.id then return G.free_exit(m,"lost")end
if not G.on_the_ride(m)then
return G.free_exit(m,"knocked")end
local c=m.controller
if c~=nil and OF.util.has_flag(c.buttonPressed or 0,Y_BUTTON or 0x0080)and not(OF.util.menu_has_screen~=nil and OF.util.menu_has_screen())then
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
return G.free_exit(m,"y")end
return false
end
function G.free_stamp(m)if G.free==nil or m==nil or m.playerIndex~=0 then return end
if G.on_the_ride(m)then m.actionArg=aH(m.actionArg,G.free.tag)end
end
function G.free_shell_loop(o)if o==nil or o.activeFlags==0 or not ai()or not G.free_shell(o)then return false end
o.oInteractType=0
local i=G.free_rider_of(o)if i==nil then return false end
local m=gMarioStates[i]if m==nil then return false end
G.place_shell(o,m)o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.free_frame(m)end,{group="FREE",seat=OF.LOCAL_MARIO})hook_event(HOOK_MARIO_UPDATE,function(m)G.free_stamp(m)end,{group="FREE",seat=OF.LOCAL_MARIO})hook_event(HOOK_ON_LEVEL_INIT,function()if G.free~=nil then
G.free=nil
local m=gMarioStates[0]if m~=nil and G.on_the_ride(m)then
m.actionArg=0
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)end
end
end,{group="FREE"})
function G.ready()return G.RIDE_GROUND~=nil and G.RIDE_AIR~=nil and G.RIDE_HIT~=nil
end
