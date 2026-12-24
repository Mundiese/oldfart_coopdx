OF=OF or{}
OF.shellcart=OF.shellcart or{}
local G=OF.shellcart
local K={}G.K=K
K.MODE,K.OPTION,K.CHOICE="shellrace","vehicle","cart"K.BEAT_WINDOW=6
K.BEAT_FRAMES=30
K.START_BOOST={0,12,24,40}K.RUN_UP=18
K.PUSH_AHEAD=62
K.ACCEL_K=2.2/58
K.BRAKE,K.COAST,K.VREV=3.2,0.985,-16
K.TURN=640
K.GRIP,K.GRIP_DRIFT,K.GRIP_ICE=0.2,0.07,0.05
K.FLUTTER_FROM_K=44/58
K.FLUTTER_YAW=180
K.STEADY=0.95
K.DRIFT_FROM=40
K.GRAVITY,K.FALL_MOST=4,-75
K.RIDE_LIFT=24
K.MODEL_K=0.25
K.POSE_PUSH,K.POSE_RIDE,K.POSE_LEAN_L,K.POSE_LEAN_R,K.POSE_BRACE,K.POSE_SPIN=0,1,2,3,4,5
K.CLIP={[0]="of_td_push","of_td_ride","of_td_lean","of_td_lean_r","of_td_brace","of_td_ride"}K.FLUTTER_ARG=8
local function J()return OF.util.optional("get_global_timer",0)or 0 end
local function aR(aZ)return math.floor(aZ*0x8000/math.pi+0.5)%0x10000 end
local function aI(yaw)return(yaw or 0)*math.pi/0x8000 end
local function T(v)v=math.floor(v)%0x10000
if v>=0x8000 then v=v-0x10000 end
return v
end
local function racer()return OF.gm_shellrace or{}end
local function O()return OF.shellride or{}end
function G.on()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return false end
local aS=modes.current()if aS==nil or aS.key~=K.MODE then return false end
return modes.option_now(K.OPTION)==K.CHOICE
end
local function U()return{tick=0,count=nil,changeAt=nil,credited={},hits=0,judged=false}end
local S={v=0,yaw=0,slip=0,drift=nil,flutter=0,wroteYaw=nil,wroteFwd=nil,push=U(),worn={},shown={}}G.S=S
function G.forget()S.v,S.yaw,S.slip,S.drift,S.flutter,S.wroteYaw,S.wroteFwd=0,0,0,nil,0,nil,nil
S.push=U()end
local function aJ(m)
local f=m.floor
if f==nil then return false end
local t=f.type
return t==SURFACE_ICE or t==SURFACE_VERY_SLIPPERY or t==SURFACE_HARD_VERY_SLIPPERY
or t==SURFACE_NOISE_VERY_SLIPPERY or t==SURFACE_SLIPPERY
end
local function am()
local a8=racer()if type(a8.top_speed)=="function"then return a8.top_speed()end
return 64
end
local function ah(m)
local yaw=(m.faceAngle.y or 0)%0x10000
if S.wroteYaw==nil or yaw~=S.wroteYaw then S.yaw,S.slip=yaw,yaw end
local aT=tonumber(m.forwardVel)or 0
if S.wroteFwd==nil or math.abs(aT-S.wroteFwd)>0.01 then S.v=aT end
end
local function wrote(m)m.faceAngle.y=T(S.yaw)m.forwardVel=S.v
S.wroteYaw=(m.faceAngle.y or 0)%0x10000
S.wroteFwd=m.forwardVel
end
local function sound(key,every,id,a_)if id~=nil and OF.util.asks(OF.gamemodes,"round_sound_throttled")then
OF.gamemodes.round_sound_throttled(key,every,id,a_)end
end
local function ad(m)
local a=aI(S.slip)m.vel.x,m.vel.z=math.sin(a)*S.v,math.cos(a)*S.v
end
local function wall(m)
local w=m.wall
local nx,nz,into=0,0,0
if w~=nil and w.normal~=nil then nx,nz=w.normal.x,w.normal.z end
local nl=math.sqrt(nx*nx+nz*nz)
local a0,a1=m.vel.x,m.vel.z
if nl>0.1 then
nx,nz=nx/nl,nz/nl
into=a0*nx+a1*nz
local tx,tz=a0-into*nx,a1-into*nz
local az=math.sqrt(tx*tx+tz*tz)if az>math.abs(S.v)*0.45 then
local aq=S.v<0 and-1 or 1
S.v=az*0.8*aq
S.slip=aR(math.atan(tx*aq,tz*aq))
local d2=((S.slip-S.yaw+0x8000)%0x10000)-0x8000
S.yaw=(S.yaw+math.floor(d2*0.3))%0x10000
else
S.v=0
end
else
S.v=0
end
if math.abs(into)>18 or nl<=0.1 then
sound("cartwall",6,SOUND_ACTION_BONK or SOUND_GENERAL_BOX_LANDING,m.marioObj)end
S.drift=nil
end
G.STEP_MOST=96
function G.ground_step(m)if perform_ground_step==nil then return nil end
local vx,vz=m.vel.x or 0,m.vel.z or 0
if vx*vx+vz*vz<=G.STEP_MOST*G.STEP_MOST then return perform_ground_step(m)end
m.vel.x,m.vel.z=vx/2,vz/2
local step=perform_ground_step(m)if step==GROUND_STEP_NONE or step==nil then step=perform_ground_step(m)end
m.vel.x,m.vel.z=vx,vz
return step
end
function G.drive(m)ah(m)
local c=m.controller
local aW=c~=nil and(c.buttonDown or 0)or 0
local function ai(b)return b~=nil and OF.util.has_flag(aW,b)end
local st=math.max(-1,math.min(1,((c~=nil and c.stickX)or 0)/64))if math.abs(st)<0.08 then st=0 end
local aj=ai(R_TRIG)
local top=am()
local av=top*(aj and K.STEADY or 1)
local aw=K.POSE_RIDE
local aY=OF.shellride
local B=aY~=nil and type(aY.buttons)=="function"and aY.buttons()or{gas=Z_TRIG or 0x2000,brake=X_BUTTON or 0x0040}
local ae=aY~=nil and type(aY.slide_step)=="function"and aY.slide_step(ai(B.brake),st,S.v)or false
if ai(B.gas)and not(ai(B.brake)and not ae)then
if S.v<av then
S.v=S.v+top*K.ACCEL_K*(1-math.max(0,S.v)/av)+0.3
else
S.v=math.max(av,S.v*0.97)end
elseif ai(B.brake)and not ae then
S.v=math.max(K.VREV,S.v-K.BRAKE)else
S.v=S.v*K.COAST
if math.abs(S.v)<0.3 then S.v=0 end
end
local z=ae
if S.drift==nil and z and math.abs(st)>0.3 and S.v>=K.DRIFT_FROM then
S.drift={dir=st>0 and 1 or-1}sound("cartdrift",6,SOUND_ACTION_TERRAIN_STEP or SOUND_MENU_CLICK_FILE_SELECT,m.marioObj)end
if S.drift~=nil then
if not z or S.v<K.DRIFT_FROM*0.6 then
S.drift=nil
else
local into=st*S.drift.dir
st=S.drift.dir*(0.65+0.35*math.max(-1,math.min(1,into)))aw=S.drift.dir>0 and K.POSE_LEAN_R or K.POSE_LEAN_L
end
elseif aj then
aw=K.POSE_BRACE
end
local aK=math.max(0.3,math.min(1,math.abs(S.v)/22))*(1-0.25*math.min(1,math.max(0,S.v-40)/40))
local turn=-st*K.TURN*aK*(S.drift~=nil and 1.2 or 1)if S.v<0 then turn=-turn end
S.yaw=(S.yaw+math.floor(turn))%0x10000
local N=0
local from=top*K.FLUTTER_FROM_K
if not aj and S.v>from then
N=math.min(1,(S.v-from)/20)S.yaw=(S.yaw+math.floor(math.sin(J()*1.9)*K.FLUTTER_YAW*N+(math.random()-0.5)*K.FLUTTER_YAW*N))%0x10000
end
S.flutter=N
wrote(m)m.intendedMag=0
if O().shape~=nil then O().shape(m,false)end
S.v=tonumber(m.forwardVel)or S.v
local ax=S.drift~=nil and K.GRIP_DRIFT or K.GRIP
if aJ(m)then ax=math.min(ax,K.GRIP_ICE)end
local d=((S.yaw-S.slip+0x8000)%0x10000)-0x8000
S.slip=(S.slip+math.floor(d*ax))%0x10000
ad(m)m.vel.y=0
wrote(m)
local step=G.ground_step(m)
local where="ground"if step==GROUND_STEP_HIT_WALL then
wall(m)elseif step==GROUND_STEP_LEFT_GROUND then
where="air"end
wrote(m)m.actionState=aw
m.actionArg=N>0.2 and K.FLUTTER_ARG or 0
return where
end
function G.fly(m,spin)ah(m)if spin then
local a9=O()S.yaw=a9.spin_yaw~=nil and a9.spin_yaw(m,S.yaw,0x0C00)or(S.yaw+0x0C00)%0x10000
end
wrote(m)if O().shape~=nil then O().shape(m,true)end
S.v=tonumber(m.forwardVel)or S.v
ad(m)m.vel.y=math.max(K.FALL_MOST,(m.vel.y or 0)-K.GRAVITY)wrote(m)
local step=perform_air_step~=nil and perform_air_step(m,0)or nil
if step==AIR_STEP_HIT_WALL then
S.v=S.v*0.3
ad(m)end
wrote(m)if not spin then m.actionState,m.actionArg=K.POSE_RIDE,0 end
return step==AIR_STEP_LANDED and"landed"or"air"end
function G.seat_remote(m)
local o=m.marioObj
local X=o~=nil and o.header~=nil and o.header.gfx or nil
if X==nil or X.pos==nil then return false end
X.pos.x,X.pos.y,X.pos.z=m.pos.x,m.pos.y,m.pos.z
if X.angle~=nil then X.angle.x,X.angle.y,X.angle.z=0,m.faceAngle.y or 0,0 end
return true
end
function G.action(m,aU)if m.playerIndex~=0 then
G.seat_remote(m)return false
end
local aV=O()if aU=="ground"then
if G.drive(m)=="air"then set_mario_action(m,aV.RIDE_AIR,0)end
elseif aU=="air"then
if G.fly(m,false)=="landed"then
m.vel.y=0
set_mario_action(m,aV.RIDE_GROUND,1)end
else
local aA=aV.HIT~=nil and(aV.HIT[m.actionArg]or aV.HIT[aV.HIT_SPIN])or{up=12,keep=0.3,frames=30}if(m.actionTimer or 0)==0 then
ah(m)m.vel.y=aA.up
S.v=S.v*aA.keep
S.drift=nil
wrote(m)sound("cartspin",10,SOUND_MARIO_WAAAOOOW or SOUND_MARIO_OOOF,m.marioObj)end
m.actionTimer=(m.actionTimer or 0)+1
local where=G.fly(m,true)if where=="landed"then m.vel.y=0 end
if m.actionTimer>=aA.frames and where=="landed"then
set_mario_action(m,aV.RIDE_GROUND,1)elseif m.actionTimer>=aA.frames*3 then
set_mario_action(m,aV.RIDE_AIR,0)end
end
return false
end
function G.push_frame(m,count,aD)
local al=S.push
al.tick=al.tick+1
if count~=al.count then
if al.count~=nil then al.changeAt=al.tick end
al.count=count
end
if count<=3 then
local aL=math.max(0,3-count)
local a=aI(m.faceAngle.y or 0)m.pos.x=m.pos.x+math.sin(a)*aL*K.RUN_UP
m.pos.z=m.pos.z+math.cos(a)*aL*K.RUN_UP
if m.marioObj~=nil then m.marioObj.oPosX,m.marioObj.oPosZ=m.pos.x,m.pos.z end
end
if not aD then return end
local a7=OF.shellride
local aM=a7~=nil and type(a7.buttons)=="function"and a7.buttons().gas or Z_TRIG or 0x2000
local aE=m.controller~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,aM)if not aE then return end
local on=nil
if al.changeAt~=nil then
if count<=3 and al.tick-al.changeAt<=K.BEAT_WINDOW then on=count end
if on==nil and count>=2 and count<=4
and math.abs(al.changeAt+K.BEAT_FRAMES-al.tick)<=K.BEAT_WINDOW then on=count-1 end
end
if on~=nil then
if not al.credited[on]then
al.credited[on]=true
al.hits=math.min(3,al.hits+1)sound("cartpush",2,SOUND_GENERAL_COIN or SOUND_MENU_CLICK_FILE_SELECT,nil)end
elseif count<=4 then
al.hits=math.max(0,al.hits-1)end
end
function G.judge_push()
local a4=S.push
if a4.judged then return 0 end
a4.judged=true
local frames=K.START_BOOST[math.min(4,a4.hits+1)]or 0
if frames>0 and type(racer().give_boost)=="function"then
racer().give_boost(frames)if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",a4.hits>=3 and OF.lang.t("PERFECT PUSH")or OF.lang.t("PUSH START"),nil)end
end
local m=gMarioStates[0]sound("cartgo",10,SOUND_ACTION_TERRAIN_JUMP or SOUND_MARIO_YAHOO,m~=nil and m.marioObj or nil)return frames
end
K.PLATE_H=96
function G.plate_room()if not G.on()then return nil end
return K.PLATE_H
end
function G.plate(x,y,w,k)if not G.on()then return end
local a=math.floor(255*(k or 1))djui_hud_set_font(FONT_NORMAL)djui_hud_set_color(14,12,20,math.floor(a*0.75))djui_hud_render_rect(x,y,w,K.PLATE_H)
local line=OF.lang.t("PUSH! Z on each beat: 3, 2, 1")djui_hud_set_color(255,226,120,a)djui_hud_print_text(line,x+(w-djui_hud_measure_text(line))/2,y+8,1.0)
local bd=S.push
local count=gGlobalSyncTable.ofGmCount or 99
for i=3,1,-1 do
local bx=x+w/2+(2-i)*80-28
local done=bd.credited[i]
local hot=count==i
djui_hud_set_color(done and 120 or(hot and 255 or 70),done and 230 or(hot and 220 or 70),done and 120 or(hot and 80 or 90),a)djui_hud_render_rect(bx,y+46,56,40)
local aB=tostring(i)djui_hud_set_color(20,20,26,a)djui_hud_print_text(aB,bx+28-djui_hud_measure_text(aB)/2,y+50,1.0)end
end
local function model(name)
local ba=racer()if type(ba.model_of)=="function"then return ba.model_of(name)end
return OF.util.optional("smlua_model_util_get_id",nil,name)end
local function token(name,geo,x,y,z,yaw,aO,aX)
local o=OF.gamemodes.show_token(name,model(geo),{x=x,y=y,z=z})if o==nil then return nil end
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=T(yaw or 0),T(aO or 0),T(aX or 0)
OF.util.optional("obj_scale",nil,o,K.MODEL_K)
local aa=o.header~=nil and o.header.gfx or nil
if aa~=nil and aa.pos~=nil and aa.angle~=nil then
aa.pos.x,aa.pos.y,aa.pos.z=x,y,z
aa.angle.x,aa.angle.y,aa.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
end
return o
end
local function names(index)return"rcCart"..index,"rcCaster"..index.."a","rcCaster"..index.."b"end
function G.hide(index)if OF.gamemodes==nil then return end
local a,b,c=names(index)
OF.gamemodes.hide_token(a)
OF.gamemodes.hide_token(b)
OF.gamemodes.hide_token(c)S.shown[index]=nil
end
local function P(m)
local bb=O()return bb.RIDE_GROUND~=nil and m.action==bb.RIDE_GROUND
end
function G.draw(index,m,ag)if not G.on()then return false end
if m==nil or m.pos==nil then
G.hide(index)return true
end
local now=J()
local yaw=(m.faceAngle.y or 0)%0x10000
local a=aI(yaw)
local fx,fz=math.sin(a),math.cos(a)
local rx,rz=fz,-fx
local cx,cz=m.pos.x,m.pos.z
local y=m.pos.y
if ag then
cx,cz=cx+fx*K.PUSH_AHEAD,cz+fz*K.PUSH_AHEAD
local fy=OF.util.optional("find_floor_height",nil,cx,m.pos.y+100,cz)if type(fy)=="number"and fy>-10000 and math.abs(fy-m.pos.y)<150 then y=fy end
end
local ab=not ag and P(m)and(m.actionArg or 0)>=K.FLUTTER_ARG
local aP=ab and math.sin(now*2.7+index)*120 or 0
local ay,aF,aG=names(index)token(ay,"of_td_cart_geo",cx,y,cz,yaw,0,math.floor(aP))
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local aH=(not ag and speed>2)and aR(math.atan(m.vel.x,m.vel.z))or yaw
local aQ=((aH-yaw+0x8000)%0x10000)-0x8000
for k,aN in ipairs({-1,1})do
local a2=ab and math.floor(math.sin(now*1.9+k*1.3+index)*0x2400)or 0
token(k==1 and aF or aG,"of_td_caster_geo",cx+fx*36+rx*aN*22,y+12,cz+fz*36+rz*aN*22,(yaw+aQ+a2)%0x10000)end
S.shown[index]=true
return true
end
function G.pose_frame(m,ak)
local i0=m.playerIndex or 0
local A=OF.anim
if A==nil or not OF.util.asks(A,"wear")then return end
local a5=O()
local R=K.POSE_PUSH
if not ak then
R=m.actionState or K.POSE_RIDE
if a5.RIDE_HIT~=nil and m.action==a5.RIDE_HIT then R=K.POSE_SPIN end
if a5.RIDE_AIR~=nil and m.action==a5.RIDE_AIR then R=K.POSE_RIDE end
if K.CLIP[R]==nil or R==K.POSE_PUSH then R=K.POSE_RIDE end
end
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local frame=J()if R==K.POSE_RIDE then frame=math.floor(J()*(0.5+speed/60))end
if A.wear(m,K.CLIP[R],frame+i0*7)then S.worn[i0]=true end
local ao=m.marioObj~=nil and m.marioObj.header.gfx or nil
if ao~=nil and not ak then
ao.pos.y=m.pos.y+K.RIDE_LIFT
if ao.angle~=nil then ao.angle.x,ao.angle.z=0,0 end
end
end
function G.let_go(m)
local a3=m.playerIndex or 0
if not S.worn[a3]then return end
S.worn[a3]=nil
if OF.anim~=nil and OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
function G.mario_update(m)if m==nil or m.playerIndex==nil then return end
local index=m.playerIndex
if not G.on()then
if S.worn[index]then G.let_go(m)end
if S.shown[index]then G.hide(index)end
return
end
local modes=OF.gamemodes
local aC=modes.state()
local a6=racer()
local ap=type(a6.riding)=="function"and a6.riding(index)if aC==modes.COUNTDOWN and ap and(gGlobalSyncTable.ofGmCount or 99)<=3 then
G.pose_frame(m,true)G.draw(index,m,true)return
end
local live=aC==modes.ACTIVE or(type(a6.showing)=="function"and a6.showing())if live and ap and OF.util.asks(OF.shellride,"on_the_ride")and OF.shellride.on_the_ride(m)then
G.pose_frame(m,false)return
end
G.let_go(m)if not live and S.shown[index]then G.hide(index)end
end
hook_event(HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
function G.cleanup()for i=0,(MAX_PLAYERS or 16)-1 do
G.hide(i)
local m=gMarioStates[i]if m~=nil then G.let_go(m)end
end
S.shown,S.worn={},{}G.forget()end
function G.ready()return type(G.action)=="function"and type(G.draw)=="function"end
