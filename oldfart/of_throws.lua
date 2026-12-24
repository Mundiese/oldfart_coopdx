OF=OF or{}
OF.throws=OF.throws or{}
local G=OF.throws
G.KINDS={[1]={key="hammer",clip="of_pu_hammer_throw",air="of_pu_throw_air"},[2]={key="nade_far",clip="of_kit_nade_far",air="of_pu_throw_air",cold=10},[3]={key="nade_lob",clip="of_kit_nade_lob",air="of_pu_throw_air",cold=3},[4]={key="nade_pin",clip="of_kit_nade_far",hold=true},[5]={key="boom",clip="of_zl_boom_throw",air="of_pu_throw_air"},[6]={key="rock",clip="of_kit_rock_push"},[9]={key="swing",clip="of_pu_hammer_swing",still=8},[10]={key="dodge",clip="of_db_throw",air="of_pu_throw_air"},[11]={key="dodge_catch",clip="of_db_catch"},[12]={key="hoop_shot",clip="of_fb_shot",air="of_pu_throw_air"},[13]={key="hoop_pass",clip="of_fb_pass",air="of_pu_throw_air"},}G.BY_KEY={}for id,kind in pairs(G.KINDS)do G.BY_KEY[kind.key]=id end
G.IN_HAND={[1]={key="hammer",along=40,lean=15},[2]={key="frag",model="E_MODEL_BLACK_BOBOMB",scale=0.3,drop=2},[3]={key="shove",model="E_MODEL_BOBOMB_BUDDY",scale=0.3,drop=2},[4]={key="boom",geo="of_boomerang_held_geo",model="E_MODEL_KOOPA_SHELL",scale=1.0,standInScale=0.4,drop=0},[5]={key="buddy",geo="of_wpn_buddy_geo",scale=0.25,drop=4},[6]={key="dodgeball",geo="of_ball_dodge_geo",scale=0.34,drop=-6},[7]={key="bighammer",along=58,lean=10,grow=1.5,keep=9,twist=90},[8]={key="sticky",geo="of_wh_sticky_geo",scale=0.3,drop=0},[9]={key="charge",geo="of_wh_charge_geo",scale=0.3,drop=4},[10]={key="fan",geo="of_wh_fan_geo",scale=0.32,drop=6},[11]={key="smoke",geo="of_wh_canister_geo",scale=0.35,drop=0},[12]={key="whirl",geo="of_wh_orb_geo",scale=0.35,drop=0},[13]={key="hoopball",geo="of_ball_rim_geo",scale=0.24,drop=-4},[14]={key="flash",geo="of_wpn_flashbang_geo",scale=0.25,drop=2},[15]={key="molotov",geo="of_molotov_geo",scale=1.0,drop=0},}G.IN_HAND_KEY={}for id,p in pairs(G.IN_HAND)do G.IN_HAND_KEY[p.key]=id end
G.WALK_OUT=4
G.NEXT_AFTER=3
G.LOB_BELOW=0.4
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local aw=ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or(1<<24)
local J=at_load("allocate_shared_action",(ACT_GROUP_MOVING or 0x040)|(ACT_FLAG_MOVING or 0x400))
local ag=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)|aw)G.ACT_GROUND,G.ACT_AIR=J,ag
local function named(list)
local aV={}for _,name in ipairs(list)do
local v=_G[name]if type(v)=="number"then aV[v]=true end
end
return aV
end
G.GROUND_FROM=named({"ACT_IDLE","ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_WALKING","ACT_DECELERATING","ACT_BRAKING","ACT_BRAKING_STOP","ACT_TURNING_AROUND","ACT_FINISH_TURNING_AROUND","ACT_JUMP_LAND","ACT_FREEFALL_LAND","ACT_DOUBLE_JUMP_LAND","ACT_SIDE_FLIP_LAND","ACT_JUMP_LAND_STOP","ACT_FREEFALL_LAND_STOP","ACT_DOUBLE_JUMP_LAND_STOP","ACT_SIDE_FLIP_LAND_STOP","ACT_BACKFLIP_LAND_STOP","ACT_TRIPLE_JUMP_LAND_STOP","ACT_LONG_JUMP_LAND_STOP","ACT_PANTING","ACT_STANDING_AGAINST_WALL"})G.AIR_FROM=named({"ACT_JUMP_KICK","ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_FREEFALL","ACT_SIDE_FLIP","ACT_BACKFLIP","ACT_WALL_KICK_AIR"})G.KIND_MOST=15
G.PROP_MOST=255
function G.pack(kind,ao,from)ao=ao or 0
return(kind or 0)%16+(ao%16)*16+((from or 0)%256)*256+(math.floor(ao/16)%16)*65536
end
function G.unpack(arg)arg=tonumber(arg)or 0
return arg%16,math.floor(arg/16)%16+(math.floor(arg/65536)%16)*16,math.floor(arg/256)%256
end
function G.row(name)
local A=OF.anim
if A==nil or A.CLIPS==nil or name==nil then return nil end
return A.CLIPS[name]end
function G.cut(m,name)
local A=OF.anim
if name==nil or A==nil or type(A.cut_for)~="function"then return name end
return A.cut_for(m,name)end
function G.mine(ab)return ab~=nil and ab~=0 and(ab==J or ab==ag)end
local ah=type(_G["smlua_anim_util_set_animation"])=="function"
function G.wear(m,name,f)
local o=m~=nil and m.marioObj or nil
if o==nil or not ah then return false end
local aA=o.header.gfx.animInfo
aA.animID=-1
smlua_anim_util_set_animation(o,name)aA.animAccel=0
aA.animFrame=f-1
return true
end
G.held={}
local function ax(aW)
local p=G.IN_HAND[aW]if p==nil then return nil end
if p.key=="hammer"or p.key=="bighammer"then
local a6=OF.powerups
if a6==nil or type(a6.ball_look)~="function"or a6.BALLS==nil then return nil end
local model,size=a6.ball_look(a6.BALLS[6])return model,(size or 1)*(p.grow or 1)end
local model=p.model~=nil and _G[p.model]or nil
if p.geo~=nil then
local got=OF.util.optional("smlua_model_util_get_id",nil,p.geo)if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then return got,p.scale end
if p.model==nil or type(model)~="number"then return nil end
return model,p.standInScale or p.scale
end
if type(model)~="number"then return nil end
return model,p.scale
end
function G.drop_prop(index)
local h=G.held[index]if h==nil then return end
G.held[index]=nil
if OF.util.owns(h.o)then
OF.util.optional("obj_mark_for_deletion",nil,h.o)end
end
function G.fist_rows(m,row)if row==nil or row.hand==nil then return nil end
local c=m~=nil and m.character~=nil and tonumber(m.character.type)or 0
return row.hand[(c or 0)+1]or row.hand[1]end
local function ak(aD,yaw,aI)
local r=math.pi/0x8000
local sx,cx=math.sin(aD*r),math.cos(aD*r)
local sy,cy=math.sin(yaw*r),math.cos(yaw*r)
local sz,cz=math.sin(aI*r),math.cos(aI*r)return{cy*cz+sx*sy*sz,cx*sz,-sy*cz+sx*cy*sz},{-cy*sz+sx*sy*cz,cx*cz,sy*sz+sx*cy*cz},{cx*sy,-sx,cx*cy}end
G.axes_of=ak
function G.body_axes(m)
local U=m.marioObj~=nil and m.marioObj.header.gfx or nil
local aE,yaw,aJ=0,m.faceAngle.y or 0,0
local k=1
if U~=nil and U.angle~=nil then
aE,yaw,aJ=U.angle.x or 0,U.angle.y or yaw,U.angle.z or 0
k=(U.scale~=nil and U.scale.y)or 1
end
local ba,bb,bd=ak(aE,yaw,aJ)
local px,py,pz=m.pos.x,m.pos.y,m.pos.z
if U~=nil and U.pos~=nil then px,py,pz=U.pos.x,U.pos.y,U.pos.z end
return ba,bb,bd,k,px,py,pz,yaw
end
function G.hand_world(m,h)
local ex,aX,aY,k,bf,py,bg,yaw=G.body_axes(m)
local x,y,z=h[1]*k,h[2]*k,h[3]*k
return bf+ex[1]*x+aX[1]*y+aY[1]*z,py+ex[2]*x+aX[2]*y+aY[2]*z,bg+ex[3]*x+aX[3]*y+aY[3]*z,yaw
end
function G.turn_of(f,u)
local aF=math.sqrt(f[1]*f[1]+f[3]*f[3])
local function aK(a7)return math.floor(a7*0x8000/math.pi+0.5)%0x10000 end
local yaw=math.atan(f[1],f[3])
local aU=math.atan(-f[2],aF)
local a8,a9=math.sin(yaw),math.cos(yaw)
local sp,cp=-f[2],aF
local aL={sp*a8,cp,sp*a9}
local ay={a9,0,-a8}
local aZ=math.atan(-(u[1]*ay[1]+u[3]*ay[3]),u[1]*aL[1]+u[2]*aL[2]+u[3]*aL[3])return aK(aU),aK(yaw),aK(aZ)end
G.HOLD_OF={[2]={dodgeball={out=22,up=4},hoopball={out=16,up=4},boom={size=0.62}},}
function G.own_size(m,key)
local bh=m~=nil and m.character~=nil and tonumber(m.character.type)or 0
local own=G.HOLD_OF[bh or 0]
local d=own~=nil and key~=nil and own[key]or nil
return d~=nil and d.size or 1
end
function G.own_hold(m,aM,at)
local bi=m~=nil and m.character~=nil and tonumber(m.character.type)or 0
local own=G.HOLD_OF[bi or 0]
local d=own~=nil and aM~=nil and own[aM.key]or nil
if d==nil then return at end
local out=(at[1]or 0)<0 and-(d.out or 0)or(d.out or 0)return{at[1]+out,at[2]+(d.up or 0),at[3]+(d.ahead or 0),at[4]}end
function G.prop_at(m,a_,row,f)
local O=G.IN_HAND[a_]if row==nil or row.hand==nil or row.release==nil then return nil end
local rows=G.fist_rows(m,row)
local h=rows~=nil and rows[math.min(f,row.release)+1]or nil
if h==nil or O==nil then return nil end
local ap=0
local t=0
local at=h
if O.along~=nil then
t=math.rad((h[4]or 0)+(O.lean or 0))
local k=O.along
at={h[1],h[2]+math.cos(t)*k,h[3]+math.sin(t)*k}ap=math.floor(math.deg(t)*0x8000/180)%0x10000
elseif O.drop~=nil then
at={h[1],h[2]-O.drop,h[3]}end
at=G.own_hold(m,O,at)
local x,y,z,yaw=G.hand_world(m,at)
local bo,ey,ez,k=G.body_axes(m)
local ct,st=math.cos(t),math.sin(t)
local f={ez[1]*ct-ey[1]*st,ez[2]*ct-ey[2]*st,ez[3]*ct-ey[3]*st}
local u={ey[1]*ct+ez[1]*st,ey[2]*ct+ez[2]*st,ey[3]*ct+ez[3]*st}if O.twist~=nil and O.twist~=0 then
local a=math.rad(O.twist)
local ca,sa=math.cos(a),math.sin(a)
local bj=u[2]*f[3]-u[3]*f[2]
local bk=u[3]*f[1]-u[1]*f[3]
local bl=u[1]*f[2]-u[2]*f[1]f={f[1]*ca+bj*sa,f[2]*ca+bk*sa,f[3]*ca+bl*sa}end
local aN
ap,yaw,aN=G.turn_of(f,u)return x,y,z,ap,yaw,aN,k*G.own_size(m,O.key)end
function G.hold_prop(m,ad,row,f)
local index=m.playerIndex or 0
local fp=index==0 and OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()fp=fp or G.own_first_person(m)
local ae=G.IN_HAND[ad]
local a0=(row~=nil and row.release or-1)+(ae~=nil and ae.keep or 0)if ad==0 or row==nil or row.hand==nil or f>a0 or fp then
if ae~=nil and ae.keep~=nil and G.held[index]~=nil and not fp then
local h=G.held[index]if OF.util.owns(h.o)and OF.util.asks(OF.celebrate,"puff")then
OF.celebrate.puff(h.o.oPosX or 0,h.o.oPosY or 0,h.o.oPosZ or 0)end
end
G.drop_prop(index)return false
end
if ae==nil then
G.drop_prop(index)return false
end
local x,y,z,aG,yaw,aO,k=G.prop_at(m,ad,row,f)if x==nil then return false end
local R=G.held[index]if R~=nil and(R.prop~=ad or not OF.util.owns(R.o))then
G.drop_prop(index)R=nil
end
local model,scale=nil,nil
if R==nil then
model,scale=ax(ad)if model==nil or not OF.util.asks(OF.slots,"spawn_non_sync")or type(id_bhvStaticObject)~="number"then return false end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)
OF.util.optional("obj_scale",nil,o,scale)end)if o==nil then return false end
if ae.billboard then OF.util.optional("obj_set_billboard",nil,o)end
R={o=o,prop=ad,scale=scale or 1}G.held[index]=R
end
local o=R.o
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,aG,aO
OF.util.optional("obj_scale",nil,o,(R.scale or 1)*k)
local al=o.header.gfx
al.pos.x,al.pos.y,al.pos.z=x,y,z
al.angle.x,al.angle.y,al.angle.z=aG,yaw,aO
return true
end
function G.own_first_person(m)return m~=nil and m.playerIndex==0
and OF.util.optional("get_first_person_enabled",false)==true
end
function G.face_view(m)if not G.own_first_person(m)then return false end
local a1=gFirstPersonCamera
if a1==nil or type(a1.yaw)~="number"then return false end
local yaw=(math.floor(a1.yaw)+0x8000)&0xFFFF
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.angle~=nil then
o.header.gfx.angle.y=yaw
end
return true
end
G.pending=nil
G.queued=nil
function G.release_point(m,row)if row==nil or row.hand==nil or row.release==nil then return nil end
local rows=G.fist_rows(m,row)
local h=rows~=nil and rows[row.release+1]or nil
if h==nil then return nil end
local x,y,z=G.hand_world(m,h)return{x=x,y=y,z=z}end
G.later=nil
local function ai(m,at)
local p=G.pending
G.pending=nil
if p==nil or type(p.fn)~="function"then return false end
local GP=OF.gravplanet
if OF.util.on_planet()and OF.util.asks(GP,"in_window")and GP.in_window(m)then
if at~=nil then at.x,at.y,at.z=GP.window_to_world(m,at.x,at.y,at.z)end
G.later={fn=p.fn,at=at}return true
end
local bn,C=OF.gravplayer,OF.gravcollide
if C~=nil and type(C.active_for)=="function"and C.active_for(m)and bn~=nil then
local aP=bn.st[m.playerIndex or 0].rep
if at~=nil and aP~=nil and aP~=0 then
at.x,at.y,at.z=OF.gravaxes.to_world(aP,at.x,at.y,at.z)end
G.later={fn=p.fn,at=at}return true
end
return OF.util.report(p.fn(at))~=false
end
G.let_go=ai
function G.where(m)if m==nil or J==nil or ag==nil or not ah then return nil end
if m.heldObj~=nil then return nil end
local a=OF.act.of(m)or 0
if a==J or G.GROUND_FROM[a]then return"ground"end
if a==ag or G.AIR_FROM[a]then return"air"end
return nil
end
function G.start(m,key,am,fn,holding)if m==nil or m.playerIndex~=0 then return false end
G.face_view(m)
local kind=G.BY_KEY[key]
local spec=kind~=nil and G.KINDS[kind]or nil
local where=G.where(m)
local base=spec~=nil and(where=="air"and spec.air or spec.clip)or nil
local name=G.cut(m,base)
local row=G.row(name)if where==nil or row==nil then
if type(fn)=="function"then return fn(nil)end
return false
end
local from=where=="ground"and(spec.cold or 0)or 0
if where=="ground"and OF.act.of(m)==J then
local P=G.KINDS[(G.unpack(m.actionArg))]if P~=nil and P.hold then
local aj=G.row(G.cut(m,P.clip))
local aQ=G.frame(m,P,aj)if P.clip==base then
from=aQ
elseif aj~=nil and aQ<(aj.hold or 0)then
G.queued={key=key,prop=am,fn=fn}return true
else
from=0
end
end
end
local a2=G.IN_HAND_KEY[am or""]or 0
G.queued=nil
G.pending=(type(fn)=="function"or type(holding)=="function")and{fn=fn,holding=holding}or nil
local aR=where=="air"and ag or J
set_mario_action(m,aR,G.pack(kind,a2,from))m.actionTimer,m.actionState=0,0
G.wear(m,name,from)return true
end
function G.frame(m,spec,row)
local _,_,from=G.unpack(m.actionArg)
local f=from+(m.actionTimer or 0)if spec~=nil and spec.hold and row~=nil and row.hold~=nil then
f=math.min(f,row.hold)end
return f
end
local function X(m,name,row,a3,f)
local aq=math.min(f,row.frames-1)G.wear(m,name,aq)G.hold_prop(m,a3,row,aq)if f==row.release and m.playerIndex==0 then
ai(m,G.release_point(m,row))end
return aq
end
local function cut(m,row,f,now)if m.playerIndex~=0 then return end
if row~=nil and row.release~=nil and f<row.release and now then
ai(m,G.release_point(m,row))end
end
function G.act_ground(m)if m==nil then return false end
G.face_view(m)
local kind,a4,from=G.unpack(m.actionArg)
local spec=G.KINDS[kind]
local name=G.cut(m,spec~=nil and spec.clip or nil)
local row=G.row(name)if row==nil then return set_mario_action(m,ACT_IDLE,0)end
local f=G.frame(m,spec,row)
local release=row.release or 0
if OF.util.optional("should_begin_sliding",0,m)~=0 then
cut(m,row,f,false)return set_mario_action(m,ACT_BEGIN_SLIDING,0)end
local aS=spec.hold and row.hold~=nil and f>=row.hold
if aS then
if m.playerIndex==0 then
local q=G.queued
if q~=nil then
G.queued=nil
return G.start(m,q.key,q.prop,q.fn)end
local p=G.pending
if p==nil or type(p.holding)~="function"or not p.holding()then
G.pending=nil
G.drop_prop(m.playerIndex or 0)return set_mario_action(m,ACT_IDLE,0)end
end
local input=m.input or 0
if OF.util.has_flag(input,INPUT_A_PRESSED or 0x0002)then
return OF.util.optional("set_jumping_action",0,m,ACT_JUMP,0)end
if OF.util.has_flag(input,INPUT_NONZERO_ANALOG or 0x0001)then
return set_mario_action(m,ACT_WALKING,0)end
end
if f>release then
local input=m.input or 0
if OF.util.has_flag(input,INPUT_A_PRESSED or 0x0002)then
return OF.util.optional("set_jumping_action",0,m,ACT_JUMP,0)end
local aH=spec.still or 0
if f>=release+G.NEXT_AFTER+aH and OF.util.has_flag(input,INPUT_B_PRESSED or 0x2000)then
return set_mario_action(m,ACT_PUNCHING,0)end
if f>=release+G.WALK_OUT+aH and OF.util.has_flag(input,INPUT_NONZERO_ANALOG or 0x0001)then
return set_mario_action(m,ACT_WALKING,0)end
end
if f>=row.frames then
return set_mario_action(m,ACT_IDLE,0)end
if(m.forwardVel or 0)>=0 then
OF.util.optional("apply_slope_decel",nil,m,0.5)else
m.forwardVel=math.min(0,m.forwardVel+8)
OF.util.optional("apply_slope_accel",nil,m)end
local step=OF.util.optional("perform_ground_step",nil,m)if step==GROUND_STEP_LEFT_GROUND then
cut(m,row,f,true)G.drop_prop(m.playerIndex or 0)return set_mario_action(m,ACT_FREEFALL,0)end
X(m,name,row,a4,f)if not aS then m.actionTimer=(m.actionTimer or 0)+1 end
return false
end
function G.act_air(m)if m==nil then return false end
G.face_view(m)
local kind,a5,from=G.unpack(m.actionArg)
local spec=G.KINDS[kind]
local name=G.cut(m,spec~=nil and spec.air or nil)
local row=G.row(name)if row==nil then return set_mario_action(m,ACT_FREEFALL,0)end
local f=from+(m.actionTimer or 0)
OF.util.optional("update_air_without_turn",nil,m)
local step=OF.util.optional("perform_air_step",nil,m,0)if step==AIR_STEP_LANDED then
cut(m,row,f,true)G.drop_prop(m.playerIndex or 0)if OF.util.optional("check_fall_damage_or_get_stuck",0,m,ACT_HARD_BACKWARD_GROUND_KB)==0 then
set_mario_action(m,ACT_FREEFALL_LAND,0)end
return true
elseif step==AIR_STEP_HIT_WALL then
OF.util.optional("mario_set_forward_vel",nil,m,0)end
X(m,name,row,a5,f)m.actionTimer=(m.actionTimer or 0)+1
return false
end
if J~=nil and ag~=nil then
at_load("hook_mario_action",J,{every_frame=G.act_ground})at_load("hook_mario_action",ag,{every_frame=G.act_air})end
G.KINDS[7]={key="pearl_aim",clip="of_kit_nade_far",hold=true,cold=10,held=true}G.KINDS[8]={key="pearl",clip="of_kit_nade_far",cold=10,held=true}G.BY_KEY.pearl_aim,G.BY_KEY.pearl=7,8
local T=at_load("allocate_mario_action",(ACT_GROUP_OBJECT or 0x180)|(ACT_FLAG_MOVING or 0x400)|(ACT_FLAG_THROWING or(1<<31)))G.ACT_HELD=T
G.HELD_FROM=named({"ACT_HOLD_IDLE","ACT_HOLD_WALKING","ACT_HOLD_DECELERATING","ACT_HOLD_JUMP_LAND","ACT_HOLD_FREEFALL_LAND","ACT_HOLD_JUMP_LAND_STOP","ACT_HOLD_FREEFALL_LAND_STOP","ACT_HOLD_PANTING_UNUSED"})
local av=G.mine
function G.mine(az)if T~=nil and az==T then return true end
return av(az)end
function G.start_held(m,key,fn,holding)if m==nil or m.playerIndex~=0 or T==nil or not ah then return false end
if m.heldObj==nil then return false end
local kind=G.BY_KEY[key or""]
local spec=kind~=nil and G.KINDS[kind]or nil
if spec==nil or not spec.held then return false end
local a=OF.act.of(m)or 0
if a~=T and not G.HELD_FROM[a]then return false end
local name=G.cut(m,spec.clip)
local row=G.row(name)if row==nil then return false end
local from=spec.cold or 0
if a==T then
local aa=G.KINDS[(G.unpack(m.actionArg))]if aa~=nil and aa.clip==spec.clip then
from=math.max(from,G.frame(m,aa,G.row(G.cut(m,aa.clip))))end
end
G.queued=nil
G.pending={fn=fn,holding=holding}set_mario_action(m,T,G.pack(kind,0,from))m.actionTimer,m.actionState=0,0
G.wear(m,name,from)return true
end
local function N(m,moving)if m.heldObj~=nil then
return set_mario_action(m,moving and ACT_HOLD_WALKING or ACT_HOLD_IDLE,0)end
return set_mario_action(m,moving and ACT_WALKING or ACT_IDLE,0)end
function G.act_held(m)if m==nil then return false end
local kind=G.unpack(m.actionArg)
local spec=G.KINDS[kind]
local name=G.cut(m,spec~=nil and spec.clip or nil)
local row=G.row(name)if row==nil then return N(m,false)end
if m.heldObj~=nil and m.marioBodyState~=nil then
m.marioBodyState.grabPos=GRAB_POS_LIGHT_OBJ or 1
end
local f=G.frame(m,spec,row)
local release=row.release or 0
local input=m.input or 0
if f<=release and m.heldObj==nil and m.playerIndex==0 then
G.pending=nil
return set_mario_action(m,ACT_IDLE,0)end
local aT=spec.hold and row.hold~=nil and f>=row.hold
if aT then
if m.playerIndex==0 then
local p=G.pending
if p==nil or type(p.holding)~="function"or not p.holding()then
G.pending=nil
return N(m,false)end
end
if OF.util.has_flag(input,INPUT_A_PRESSED or 0x0002)and m.heldObj~=nil then
return OF.util.optional("set_jumping_action",0,m,ACT_HOLD_JUMP,0)end
if OF.util.has_flag(input,INPUT_NONZERO_ANALOG or 0x0001)then
return N(m,true)end
end
if f>release then
if OF.util.has_flag(input,INPUT_A_PRESSED or 0x0002)then
return OF.util.optional("set_jumping_action",0,m,ACT_JUMP,0)end
if f>=release+G.WALK_OUT and OF.util.has_flag(input,INPUT_NONZERO_ANALOG or 0x0001)then
return N(m,true)end
end
if f>=row.frames then return N(m,false)end
if(m.forwardVel or 0)>=0 then
OF.util.optional("apply_slope_decel",nil,m,0.5)else
m.forwardVel=math.min(0,m.forwardVel+8)
OF.util.optional("apply_slope_accel",nil,m)end
local step=OF.util.optional("perform_ground_step",nil,m)if step==GROUND_STEP_LEFT_GROUND then
if m.playerIndex==0 then G.pending=nil end
return set_mario_action(m,m.heldObj~=nil and ACT_HOLD_FREEFALL or ACT_FREEFALL,0)end
if not spec.hold and f==release and m.marioObj~=nil then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_WAH2)
OF.util.optional("play_sound",nil,SOUND_ACTION_THROW,m.marioObj.header.gfx.cameraToObject)end
X(m,name,row,0,f)if not aT then m.actionTimer=(m.actionTimer or 0)+1 end
return false
end
if T~=nil then
at_load("hook_mario_action",T,{every_frame=G.act_held})end
function G.watch(m)if m==nil then return false end
local index=m.playerIndex or 0
if index==0 and G.later~=nil then
local l=G.later
G.later=nil
OF.util.report(l.fn(l.at))end
if G.mine(OF.act.of(m))then return false end
local did=false
if G.held[index]~=nil then G.drop_prop(index)did=true end
if index==0 and G.pending~=nil then G.pending=nil did=true end
if index==0 and G.queued~=nil then G.queued=nil did=true end
return did
end
hook_event(HOOK_MARIO_UPDATE,G.watch)hook_event(HOOK_ON_LEVEL_INIT,function()G.held={}G.pending=nil
G.queued=nil
end)G.SAME_AREA_WARP=WARP_TYPE_SAME_AREA or 3
function G.warped(aB)if aB==G.SAME_AREA_WARP then return false end
G.held={}return true
end
hook_event(HOOK_ON_WARP,function(aC)G.warped(aC)end)
function G.ready()return J~=nil and ag~=nil and type(G.start)=="function"end
