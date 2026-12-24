OF=OF or{}
OF.noodle=OF.noodle or{}
local G=OF.noodle
G.COPIES=16
G.PART={root=1,butt=2,torso=3,head=4,lsh=5,larm=6,lfore=7,lhand=8,rsh=9,rarm=10,rfore=11,rhand=12,lhip=13,lthigh=14,lleg=15,lfoot=16,rhip=17,rthigh=18,rleg=19,rfoot=20}
local ah={0,1,2,3,3,5,6,7,3,9,10,11,2,13,14,15,2,17,18,19}G.PARENT=ah
local aW={}
local function J(j,w,z,f,u,o,aP)aW[j]={w=w,z=z,f=f,u=u,o=o,air=aP or 1}end
J(2,0.30,0.30,0.5,0.2,1)J(3,0.26,0.26,0.9,0.4,1)J(4,0.20,0.22,1.5,1.0,1)J(5,0.34,0.30,0.3,0.6,1)J(6,0.13,0.16,2.2,1.6,-1,0.7)J(7,0.11,0.15,2.6,1.8,-1,0.7)J(8,0.20,0.22,0.9,0.5,-1)J(9,0.34,0.30,0.3,0.6,1)J(10,0.13,0.16,2.2,1.6,-1,0.7)J(11,0.11,0.15,2.6,1.8,-1,0.7)J(12,0.20,0.22,0.9,0.5,-1)J(13,0.40,0.34,0.2,0.2,-1)J(14,0.28,0.30,0.6,0.7,-1,0.45)J(15,0.24,0.28,0.8,0.9,-1,0.45)J(16,0.30,0.30,0.4,0.4,-1)J(17,0.40,0.34,0.2,0.2,-1)J(18,0.28,0.30,0.6,0.7,-1,0.45)J(19,0.24,0.28,0.8,0.9,-1,0.45)J(20,0.30,0.30,0.4,0.4,-1)G.JOINT=aW
G.PULL=260
G.MOST=0x2400
G.WHIP=900
G.Z_SIGN=1
G.HIT_KICK=70
G.HIT_LOOSE=18
G.SWAY=420
G.SWAY_PACE=0.09
G.SERVO_SIGN=-1
G.SERVO_K=0.9
G.SERVO=0.4
G.SERVO_MOST=0x7800
G.AIM_EASE=0.35
local floor,ak,aQ,ap,aX,U=math.floor,math.sin,math.cos,math.atan,math.sqrt,math.abs
local aH,ae={},{}
function G.geo(n)return"of_nb_stick_"..tostring(n).."_geo"end
function G.copy_of_seat(g)if g==nil or g<0 then return 1 end
return g%G.COPIES+1
end
function G.model(n)
local id=aH[n]if id==nil then
local ok,got=pcall(smlua_model_util_get_id,G.geo(n))if ok and type(got)=="number"and got~=E_MODEL_ERROR_MODEL then
id=got
aH[n]=id
ae[id]=n
end
end
return id
end
function G.model_of_seat(g)return G.model(G.copy_of_seat(g))end
function G.worn(m)if m==nil or m.marioObj==nil then return nil end
local id=OF.util.optional("obj_get_model_id_extended",nil,m.marioObj)if id==nil then return nil end
if ae[id]==nil then
for n=1,G.COPIES do G.model(n)end
end
return ae[id]end
local ao=GRAPH_NODE_TYPE_TRANSLATION_ROTATION or 0x015
local nodes={}
local function aI(o)if o==nil then return nil end
local ok,p=pcall(function()return o._pointer end)return ok and p or nil
end
local function ab(n,al)
local got=nodes[n]if got~=nil then return got end
if al==nil or al.header==nil or al.header.gfx==nil then return nil end
local root=al.header.gfx.sharedChild
if root==nil then return nil end
local out,ag={},0
local function walk(aj)ag=ag+1
if ag>200 then return end
if aj.type==ao then
local g=OF.util.optional("cast_graph_node",nil,aj)if g~=nil then out[#out+1]=g.rotation end
end
local c=aj.children
if c~=nil then
local first,k=aI(c),c
repeat
walk(k)k=k.next
until k==nil or aI(k)==first or ag>200
end
end
walk(root)if#out~=20 then return nil end
nodes[n]=out
return out
end
G.joints_of=ab
function G.forget_nodes()nodes={}end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_nodes()end)
local N={}G.bodies=N
local function R(aM)
local b=N[aM]if b==nil then
b={az={},ay={},vz={},vy={},wz={},lx=nil,ly=nil,vx=0,vyy=0,face=1,loose=0,t=aM*7,aim=nil,aimDrawn=nil,servo=0,copy=nil}for j=1,20 do b.az[j],b.ay[j],b.vz[j],b.vy[j],b.wz[j]=0,0,0,0,0 end
N[aM]=b
end
return b
end
G.body_of=R
local function X(aq)if aq==nil then return end
for j=1,20 do
local r=aq[j]if r~=nil then r.x,r.y,r.z=0,0,0 end
end
end
function G.hit(aY,dx,dy,power)
local b=R(aY)
local f=(dx or 0)*b.face
local k=G.HIT_KICK*(power or 1)for j=2,20 do
local p=aW[j]b.vz[j]=b.vz[j]-p.o*(f*p.f+(dy or 0)*p.u*0.5)*k*G.Z_SIGN
b.vy[j]=b.vy[j]+(math.random()-0.5)*k*0.6
end
b.loose=G.HIT_LOOSE
end
function G.aim(aZ,am)
local b=R(aZ)b.aim=am
if am==nil then b.aimDrawn=nil end
end
function G.aim_drawn(a_)
local b=N[a_]return b~=nil and b.aimDrawn or nil
end
local T=nil
local function P(m,part)T=T or{x=0,y=0,z=0}if get_mario_anim_part_pos==nil then return nil end
local ok,got=pcall(get_mario_anim_part_pos,m,part,T)if not ok or not got then return nil end
return T.x,T.y,T.z
end
G.part_pos=P
local function ai(m,x,y)return x~=nil and U(x-m.pos.x)<300 and U(y-m.pos.y)<400
end
local function av(a)while a>math.pi do a=a-2*math.pi end
while a<-math.pi do a=a+2*math.pi end
return a
end
local function ad(aR,m,aw,aE)
local b=R(aR)if aE then
if b.straight~=true then X(aw)b.straight=true end
b.lx=nil
return
end
b.straight=false
local x,y=m.pos.x,m.pos.y
local vx,vy=0,0
if b.lx~=nil then vx,vy=x-b.lx,y-b.ly end
if U(vx)>150 or U(vy)>150 then vx,vy=0,0 end
if aR~=0 then vx,vy=b.vx+(vx-b.vx)*0.5,b.vyy+(vy-b.vyy)*0.5 end
local ax,ay=vx-b.vx,vy-b.vyy
if ax>8 then ax=8 elseif ax<-8 then ax=-8 end
if ay>12 then ay=12 elseif ay<-12 then ay=-12 end
b.lx,b.ly,b.vx,b.vyy=x,y,vx,vy
local face=ak((m.faceAngle.y or 0)/32768*math.pi)<0 and-1 or 1
local az=face~=b.face
b.face=face
local aJ=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local aN=not aJ and U(vx)<1
b.t=b.t+1
if b.loose>0 then b.loose=b.loose-1 end
local aA=b.loose>0 and 0.45 or 1
local aS=ax*face
local Z=G.Z_SIGN
for j=2,20 do
local p=aW[j]
local w=p.w*aA*(aJ and p.air or 1)
local ext=-p.o*(aS*p.f+ay*p.u*0.6)*G.PULL*Z
if aN and(j==3 or j==4 or j==6 or j==7 or j==10 or j==11)then
ext=ext+G.SWAY*ak(b.t*G.SWAY_PACE+j*0.7)*(j>=6 and 1 or 0.4)end
if az then b.vz[j]=b.vz[j]+p.o*G.WHIP*Z*(p.f>1 and 1 or 0.4)end
local pw=b.wz[ah[j]]or 0
local aT=pw+ext
local vz=b.vz[j]+w*w*4*(aT-b.wz[j])-2*p.z*b.vz[j]
local wz=b.wz[j]+vz
local aK=wz-pw
if aK>G.MOST then wz=pw+G.MOST vz=0 elseif aK<-G.MOST then wz=pw-G.MOST vz=0 end
b.wz[j],b.vz[j]=wz,vz
b.az[j]=wz-pw
local aL=b.vy[j]+w*w*4*(0-b.ay[j])-2*p.z*b.vy[j]b.vy[j]=aL
b.ay[j]=math.max(-G.MOST,math.min(G.MOST,b.ay[j]+aL))end
if b.aim~=nil then
if b.aimDrawn==nil then b.aimDrawn=b.aim
else b.aimDrawn=b.aimDrawn+av(b.aim-b.aimDrawn)*G.AIM_EASE end
local sx,sy=P(m,G.PART.rarm)
local aU,a0=P(m,G.PART.rhand)if sx~=nil and aU~=nil and U(sx-x)<300 and U(sy-y)<400 then
local aB=G.SERVO_SIGN*face*G.SERVO_K
local rest=ap(a0-sy,aU-sx)-aB*(b.servoDrawn or 0)*math.pi/32768
local want=av(b.aimDrawn-rest)/aB*32768/math.pi
b.servo=b.servo+(want-b.servo)*G.SERVO
if b.servo>G.SERVO_MOST then b.servo=G.SERVO_MOST end
if b.servo<-G.SERVO_MOST then b.servo=-G.SERVO_MOST end
end
else
b.aimDrawn=nil
b.servo=b.servo*0.7
end
b.servoDrawn=0
for j=2,20 do
local r=aw[j]if r~=nil then
local z=b.az[j]if j==10 and(b.aim~=nil or U(b.servo)>30)then
z=b.servo+z*0.15
b.servoDrawn=z
end
if j==11 and b.aim~=nil then z=z*0.15 end
r.z=floor(z)r.y=floor(b.ay[j])end
end
end
G.step_one=ad
function G.step(aC)for aF=0,MAX_PLAYERS-1 do
local m=gMarioStates[aF]
local np=gNetworkPlayers[aF]if m~=nil and np~=nil and np.connected and m.marioObj~=nil then
local n=G.worn(m)if n~=nil then
local aD=ab(n,m.marioObj)if aD~=nil then
ad(aF,m,aD,aC~=nil and aC(aF)==true)end
end
end
end
end
function G.rest()for _,aO in pairs(nodes)do X(aO)end
for a1 in pairs(N)do N[a1]=nil end
end
G.GUN_SCALE=0.25*1.5
local aa={}
local function O(aV)
local g=aa[aV]if g~=nil and OF.util.owns(g.o)then OF.util.optional("obj_mark_for_deletion",nil,g.o)end
aa[aV]=nil
end
G.gun_drop=O
function G.muzzle(a2)
local g=aa[a2]if g==nil or g.o==nil or g.o.activeFlags==0 then return nil end
return g.mx,g.my
end
function G.gun(li,key,aG)if key==nil then O(li)return end
local m=gMarioStates[li]if m==nil or m.marioObj==nil then O(li)return end
local g=aa[li]
local model=OF.util.asks(OF.neonkit,"model")and OF.neonkit.model("of_wpn_"..key.."_geo")or nil
if model==nil then O(li)return end
if g==nil or g.o==nil or g.o.activeFlags==0 then
local o=OF.slots.spawn_non_sync(OF.mgkit and OF.mgkit.PROP_BHV or id_bhvStaticObject,model,m.pos.x,m.pos.y+80,m.pos.z,function(n)OF.util.optional("obj_scale",nil,n,G.GUN_SCALE)end)if o==nil then return end
g={o=o,key=key}aa[li]=g
elseif g.key~=key then
OF.slots.set_model(g.o,model)g.key=key
end
local b=N[li]
local a=b~=nil and b.aimDrawn or nil
if a==nil then a=(ak((m.faceAngle.y or 0)/32768*math.pi)<0)and math.pi or 0 end
local dx,dy=aQ(a),ak(a)
local hx,hy,hz=nil,nil,nil
hx,hy,hz=P(m,G.PART.rhand)if not ai(m,hx,hy)then hx,hy,hz=m.pos.x+dx*50,m.pos.y+95+dy*50,m.pos.z end
local o=g.o
o.oPosX,o.oPosY,o.oPosZ=hx,hy,m.pos.z+18
local yaw=dx>=0 and 0x4000 or 0xC000
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
o.oFaceAnglePitch=floor(ap(-dy,U(dx))*32768/math.pi)%65536
o.oFaceAngleRoll=0
local r=aG or 60
g.mx,g.my=hx+dx*r,hy+dy*r
end
function G.guns_clear()for a3 in pairs(aa)do O(a3)end
end
function G.ready()return type(G.step)=="function"and type(G.gun)=="function"end
