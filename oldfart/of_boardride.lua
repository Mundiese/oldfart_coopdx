OF=OF or{}
OF.boardride=OF.boardride or{}
local board=OF.boardride
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local R=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function av()return OF.anim end
local function gamemodes()return OF.gamemodes end
local function aZ()return OF.skatelines end
local function dW()return OF.slots end
local function cl()return OF.replay end
local function bZ()return OF.forgerides end
local function cK()return OF.rides end
local function bK(x,y,z)
return OF.util.asks(OF.spawner,"floor_under")and OF.spawner.floor_under(x,y,z)or nil
end
local function br()
return not OF.groups.free_here()
end
local function b_(index)
return index==0 or not OF.util.asks(OF.groups,"draws_body")or OF.groups.draws_body(index)
end
local function cm(m,list,dX,lo,hi,free)
local FP=OF.forgeplay
if FP==nil or type(FP.ride_door)~="function"then return nil end
return FP.ride_door(m,list,dX,lo,hi,free)
end
local function ev(o,x,y,z,yaw,key)
if OF.forge~=nil and type(OF.forge.move_thing)=="function"then
OF.forge.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oMoveAngleYaw=x,y,z,yaw,yaw
OF.util.optional("network_send_object",nil,o,true)
end
end
local function bk(o)return tonumber(o.oSyncID)or 0 end
board.MODEL_SCALE=0.25
board.DECK_TOP=10.0
board.WHEELBASE=39.0
board.DECK_LENGTH=86.0
board.DECKS={"red","blue","green","yellow","purple","orange"}
board.GROUND=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
board.AIR=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800))
board.GRIND=at_load("allocate_mario_action",(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400))
board.BAIL=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800))
function board.on_board(m)
if m==nil or board.GROUND==nil then return false end
local a=m.action
return a==board.GROUND or a==board.AIR or a==board.GRIND
end
board.EXTRA=board.EXTRA or{}
function board.riding(m)
if m==nil then return false end
return board.on_board(m)or m.action==board.BAIL or board.EXTRA[m.action]==true
end
local N,ad,U,ak=0x1000,0x2000,0x4000,0x8000
local bO,aT,a_,ao,aE=0x10000,0x20000,0x40000,0x80000,0x100000
local aF,bP,aw,ax=0x200000,0x400000,0x800000,0x1000000
local aJ=0x2000000
board.BITS={fakie=N,manual=ad,noseManual=U,special=ak,
tweak=bO,crouch=aT,push=a_,brake=ao,sketchy=aE,
kickturn=aF,powerslide=bP,double=aw,triple=ax,heavy=aJ}
local function has(v,bit)return math.floor((v or 0)/bit)%2==1 end
local function G(v,bit,on)
v=v or 0
local now=has(v,bit)
if on and not now then return v+bit end
if not on and now then return v-bit end
return v
end
board.has,board.set_bit=has,G
function board.flip_of(arg)return(arg or 0)%16 end
function board.grab_of(arg)return math.floor((arg or 0)/16)%16 end
function board.grind_of(arg)return math.floor((arg or 0)/256)%16 end
local function ay(arg,dY,value)
local c9=2^dY
local old=math.floor((arg or 0)/c9)%16
return(arg or 0)+(value-old)*c9
end
function board.with_flip(arg,v)return ay(arg,0,v)end
function board.with_grab(arg,v)return ay(arg,4,v)end
function board.with_grind(arg,v)return ay(arg,8,v)end
board.FLIPS={
[1]={key="kickflip",name="Kickflip",roll=1,yaw=0,pitch=0,frames=12,base=100},
[2]={key="heelflip",name="Heelflip",roll=-1,yaw=0,pitch=0,frames=12,base=100},
[3]={key="shove",name="Pop Shove-it",roll=0,yaw=0.5,pitch=0,frames=10,base=100},
[4]={key="shove360",name="360 Shove-it",roll=0,yaw=1,pitch=0,frames=14,base=250},
[5]={key="varial",name="Varial Kickflip",roll=1,yaw=0.5,pitch=0,frames=13,base=200},
[6]={key="treflip",name="360 Flip",roll=1,yaw=1,pitch=0,frames=15,base=400},
[7]={key="hardflip",name="Hardflip",roll=1,yaw=0,pitch=0.5,frames=14,base=300},
[8]={key="impossible",name="Impossible",roll=0,yaw=0,pitch=1,frames=14,base=300},
[9]={key="varialheel",name="Varial Heelflip",roll=-1,yaw=-0.5,pitch=0,frames=13,base=200},
[10]={key="inwardheel",name="Inward Heelflip",roll=-1,yaw=0.5,pitch=0,frames=13,base=250},
[11]={key="laser",name="Laser Flip",roll=-1,yaw=-1,pitch=0,frames=16,base=450},
[12]={key="fsshove",name="Frontside Shove-it",roll=0,yaw=-0.5,pitch=0,frames=10,base=120},
}
board.FLIP_BY_DIR={left=1,right=2,down=3,up=8,
downleft=5,downright=9,upleft=6,upright=7}
board.FLIP_FAKIE={[3]=12,[9]=11,[2]=10}
function board.flips(dir)
return dir~=nil and board.FLIP_BY_DIR[dir]~=nil
end
board.FLIP_MORE={[3]=4}
board.GRABS={
[1]={key="indy",name="Indy",clip="of_sk_indy",base=250},
[2]={key="melon",name="Melon",clip="of_sk_melon",base=250},
[3]={key="tail",name="Tail Grab",clip="of_sk_tail",base=200},
[4]={key="nose",name="Nose Grab",clip="of_sk_nose",base=200},
[5]={key="method",name="Method",clip="of_sk_method",base=350},
[6]={key="stalefish",name="Stalefish",clip="of_sk_stalefish",base=300},
}
board.GRAB_BY_DIR={centre=1,left=2,right=1,up=4,down=3,
upleft=5,upright=5,downleft=6,downright=6}
board.SPECIALS={
[1]={key="wahoo",name="Wahoo Air",clip="of_sk_sp_wahoo",base=1500},
[2]={key="superman",name="Plumber Fly",clip="of_sk_sp_superman",base=1800},
[3]={key="onefoot",name="Cap Kick",clip="of_sk_sp_onefoot",base=1500},
[4]={key="starspin",name="Star Spin",clip="of_sk_sp_starspin",base=2000},
}
board.SPECIAL_BY_DIR={centre=1,up=2,down=3,left=1,right=1,
upleft=2,upright=2,downleft=3,downright=3,star=4}
board.GRINDS={
[1]={key="5050",name="50-50",clip="of_sk_5050",drop=6.5,turn=0,pitch=0,base=100},
[2]={key="50",name="5-0",clip="of_sk_50",drop=6.0,turn=0,pitch=9,base=150},
[3]={key="nosegrind",name="Nosegrind",clip="of_sk_nosegrind",drop=6.0,turn=0,pitch=-9,base=150},
[4]={key="boardslide",name="Boardslide",clip="of_sk_boardslide",drop=1.7,turn=90,pitch=0,base=150},
[5]={key="lipslide",name="Lipslide",clip="of_sk_lipslide",drop=1.7,turn=-90,pitch=0,base=200},
[6]={key="crooked",name="Crooked Grind",clip="of_sk_crooked",drop=5.5,turn=18,pitch=-8,base=200},
[7]={key="smith",name="Smith Grind",clip="of_sk_smith",drop=5.5,turn=-14,pitch=8,base=200},
[8]={key="feeble",name="Feeble Grind",clip="of_sk_feeble",drop=5.5,turn=14,pitch=8,base=200},
[9]={key="noseslide",name="Noseslide",clip="of_sk_noseslide",drop=1.7,turn=90,pitch=-6,base=200},
[10]={key="tailslide",name="Tailslide",clip="of_sk_tailslide",drop=1.7,turn=-90,pitch=6,base=200},
}
board.GRIND_BY_DIR={centre=1,down=2,up=3,upleft=6,downleft=7,upright=8,downright=7,
left=1,right=1}
board.SLIDE_BY_DIR={centre=4,left=4,right=5,up=9,down=10,upleft=9,upright=9,
downleft=10,downright=10}
local P={
PUSH_MAX=56.0,
PUSH_GAIN=3.2,
PUSH_CYCLE=22,
PUSH_KICK={2,8},
PUSH_SHOW=4,
PUSH_ANGLE=0x4700,
AGAINST=0x5555,
POWERSLIDE=25.0,
KICKTURN_BELOW=12.0,
FAKIE_TURN_BELOW=20.0,
KICKTURN_FRAMES=10,
AIR_STEER=0x180,
START=32.0,
FRICTION=0.06,
DRAG=0.0016,
BRAKE=1.5,
TURN=0x800,
TURN_FAST=0x500,
SWING=1.5,
SWING_BRAKE=1.2,
TOP=80.0,
SLOPE_G=2.4,
OLLIE=38.0,
OLLIE_PER_SPEED=0.12,
OLLIE_TAP=48.0,
OLLIE_MAX=78.0,
CHARGE_FRAMES=30,
CHARGE_DEAD=4,
CEIL_MARGIN=100,
MARIO_TALL=160,
SPIN_MAX=0xC00,
SPIN_RAMP=0x300,
SPIN_DECAY=0.72,
SETTLE=0x900,
SETTLE_REACH=0x2800,
LAND_WINDOW=6,
FLIP_ARM=40,
FRESH=6,
FLIP_LEAN=0x1400,
FLIP_LEAN_RATE=0x500,
FLIP_COMMIT=4,
FLIP_RATE=0xE00,
FLIP_RAMP=0x380,
FLIP_KEEP=0.55,
FLIP_UNWIND=0x900,
UPRIGHT=0xA00,
UPRIGHT_REACH=0x3800,
CORK=0.7,
STICK=24,
AIR_DRAG=0.15,
VERT_NY=0.42,
VERT_IN=2.5,
CLEAN=0x1600,
SKETCHY=0x2AAA,
BODY_CLEAN=0x1C00,
BODY_SKETCHY=0x3000,
LATE_CATCH=3,
GRAB_LATE=4,
SKETCHY_KEEP=0.7,
PERFECT_WINDOW=3,
BUFFER=5,
REVERT_WINDOW=8,
PROTECT=true,
SNAP_RADIUS=46,
SNAP_ABOVE=72,
SNAP_BELOW=12,
SNAP_ANGLE=0x3000,
MAGNET_RADIUS=120,
MAGNET_ABOVE=160,
MAGNET_BELOW=40,
MAGNET_ANGLE=0x38E3,
MAGNET_PULL=7,
SNAP_LERP=3,
HOP_REACH=80,
HOP_HIGH=90,
HOP_ANGLE=0x1555,
HOP_FRAMES=24,
COPING_MIN=14.0,
SLIDE_ANGLE=0x2400,
GRIND_FRICTION=0.06,
GRIND_MIN=4.0,
GRIND_POP=22.0,
GRIND_STUCK_FRAMES=12,
GRIND_STUCK_SHARE=0.25,
GRIND_MAX_FRAMES=1500,
RAIL_BAN=45,
MANUAL_STUCK=45,
JOIN=40,
BALANCE_DRIFT=0.0035,
BALANCE_HAND=0.045,
BALANCE_RAND=0.010,
MANUAL_LINKS=3,
BAIL_FRAMES=40,
BIG_DROP=600,
ABSORB=18,
PIT=5000,
CRUISE=32.0,
CRUISE_GAIN=1.4,
BAIL_MASH=3,
BAIL_MIN=24,
REMOUNT_SPEED=0.0,
}
board.P=P
local function J(a)
a=a%0x10000
if a>=0x8000 then a=a-0x10000 end
return a
end
board.wrap=J
local function ae(a)return math.sin((a or 0)*math.pi/0x8000)end
local function ag(a)return math.cos((a or 0)*math.pi/0x8000)end
local function ab(z,x)
return math.floor(math.atan(x,z)*0x8000/math.pi+0.5)
end
board.atan2s=ab
function board.stick_dir(sx,sy,aG)
aG=aG or P.STICK
sx,sy=sx or 0,sy or 0
local ew,ex=math.abs(sx),math.abs(sy)
if ew<aG and ex<aG then return"centre"end
local v=(sy>=aG and"up")or(sy<=-aG and"down")or""
local h=(sx>=aG and"right")or(sx<=-aG and"left")or""
if ew>ex*2.2 then v=""end
if ex>ew*2.2 then h=""end
if v==""then return h end
if h==""then return v end
return v..h
end
function board.slope_along(floor,yaw)
if floor==nil or floor.normal==nil then return 0,1,0,0,0 end
local nx,ny,nz=floor.normal.x or 0,floor.normal.y or 1,floor.normal.z or 0
local dx,dz=ae(yaw),ag(yaw)
local climb=-(nx*dx+nz*dz)/math.max(0.05,ny)
local dZ=climb/math.sqrt(1+climb*climb)
local c3=math.sqrt(math.max(0,1-ny*ny))
return nx,ny,nz,dZ,c3
end
local function bf(name,...)
local modes=gamemodes()
if modes==nil or modes.current==nil then return nil end
local mode=modes.current()
if mode==nil or type(mode[name])~="function"then return nil end
return mode[name](...)
end
board.ask=bf
local function O(m,kind,data)
if m==nil or m.playerIndex~=0 then return nil end
return bf("board_event",m,kind,data or{})
end
board.tell=O
local me={}
board.me=me
local function axis(r)
r=r or{}
r.v,r.base,r.spd,r.st,r.dir,r.f,r.target,r.step=0,0,0,0,0,0,0,0
r.free,r.side=true,0
return r
end
board.axis=axis
function board.forget_me()
me.charging,me.charge,me.prewind=false,0,0
me.spin,me.spinV=0,0
me.px,me.pz=axis(me.px),axis(me.pz)
me.travel,me.speedAir=0,0
me.flip,me.flipAt,me.flipQueue,me.flipList=0,nil,nil,{}
me.grab,me.grabAt,me.grabFrames,me.tweakFrames,me.special=0,nil,0,0,0
me.grabList,me.grabUp,me.grabStart={},0,0
me.tricks={}
me.vert,me.vertAxis=false,nil
me.airFrames,me.ttl,me.trickAt=0,nil,-100
me.aPressedAt=-100
me.tick,me.buf,me.bufDir,me.hx,me.hy,me.aHeld,me.xHeld,me.yHeld=0,{},{},{0,0,0},{0,0,0},0,0,0
me.landB,me.landZ,me.manualFlip=nil,false,false
me.lastLand=nil
me.line,me.t,me.dir,me.balance,me.balanceV,me.grindFrames=nil,0,1,0,0,0
me.grindKind,me.lineUsed=0,{}
me.manual,me.manualFrames,me.manualLinks=false,0,0
me.pushPhase,me.lastSpeed=0,0
me.frame=0
me.kick,me.hopFrames,me.hopLine,me.popKind,me.popFakie=nil,0,nil,nil,false
me.safe,me.safeList,me.sinceBail=nil,nil,1000
me.flipTimes,me.snap,me.moonFrames,me.powerslid=1,nil,0,false
me.absorb,me.peakY,me.landAt=0,nil,nil
end
board.forget_me()
local az=nil
local function bQ(name)
if az==nil then
az=av()~=nil and type(av().CLIPS)=="table"
and type(_G["smlua_anim_util_set_animation"])=="function"
end
if not az then return false end
return av().CLIPS[name]~=nil
end
board.clip_ok=bQ
board.CHAR_SUFFIX={}
local function aS(m)
local t=(m.character~=nil and m.character.type)or 0
local key=board.CHAR_SUFFIX[t]
if key==nil then
key=false
if t==(_G.CT_LUIGI or-1)then key="_luigi"
elseif t==(_G.CT_TOAD or-1)then key="_toad"
elseif t==(_G.CT_WALUIGI or-1)then key="_waluigi"
elseif t==(_G.CT_WARIO or-1)then key="_wario"end
board.CHAR_SUFFIX[t]=key
end
return key or""
end
board.char_suffix=aS
function board.wear(m,name,frame)
if m==nil or m.marioObj==nil or not bQ(name)then return false end
local row=av().CLIPS[name]
local cu=name
local bs=aS(m)
if bs~=""and av().CLIPS[name..bs]~=nil then cu=name..bs end
local o=m.marioObj
smlua_anim_util_set_animation(o,cu)
local da=o.header.gfx.animInfo
da.animAccel=0
local f=math.floor(frame or 0)
if row.flags==0 then f=f%row.frames else f=math.max(0,math.min(row.frames-1,f))end
da.animFrame=f-1
local s=board.seat(m)
s.clip,s.worn,s.frame=name,cu,f
return true
end
function board.track_of(m)
local s=board.seat(m)
local clips=av()~=nil and av().CLIPS or{}
local row=s.worn~=nil and clips[s.worn]or nil
if row==nil or row.board==nil then row=s.clip~=nil and clips[s.clip]or nil end
local b=row~=nil and row.board or nil
if b==nil then return 0,0,0,0,0 end
local k=(s.frame or 0)*5
if b[k+5]==nil then k=0 end
return b[k+1],b[k+2],b[k+3],b[k+4],b[k+5]
end
local function pad(m)
local c=m.controller
if c==nil then return 0,0,0,0 end
return c.stickX or 0,c.stickY or 0,c.buttonDown or 0,c.buttonPressed or 0
end
function board.still(m)
if m.angleVel~=nil then m.angleVel.x,m.angleVel.y,m.angleVel.z=0,0,0 end
end
local function aK(m,button)
local _,_,_,p=pad(m)
return(p&button)~=0
end
local function aU(m,button)
local _,_,d=pad(m)
return(d&button)~=0
end
local function c4()
return{A=A_BUTTON,B=B_BUTTON,Z=Z_TRIG,L=L_TRIG or 0x0020,
R=(R_TRIG or 0x0010)|(U_CBUTTONS or 0x0008)}
end
function board.record(m)
local e3,e4,ey,cL=pad(m)
me.tick=me.tick+1
local i=me.tick%3+1
me.hx[i],me.hy[i]=e3,e4
me.aHeld=(ey&A_BUTTON)~=0 and me.aHeld+1 or 0
me.xHeld=math.abs(e3)>=P.STICK and me.xHeld+1 or 0
me.yHeld=math.abs(e4)>=P.STICK and me.yHeld+1 or 0
if cL==0 then return end
local ez,by=0,0
for j=1,3 do
if math.abs(me.hx[j])>math.abs(ez)then ez=me.hx[j]end
if math.abs(me.hy[j])>math.abs(by)then by=me.hy[j]end
end
local dir=board.stick_dir(ez,by)
board.BUTTONS=board.BUTTONS or c4()
for key,eA in pairs(board.BUTTONS)do
if(cL&eA)~=0 then me.buf[key],me.bufDir[key]=me.tick,dir end
end
end
function board.peek(key,db)
local at=me.buf[key]
if at==nil or me.tick-at>(db or P.BUFFER)then return nil end
return me.bufDir[key]or"centre"
end
function board.take(key,dc)
local dir=board.peek(key,dc)
if dir~=nil then me.buf[key]=nil end
return dir
end
function board.ollie_speed(m,share)
local ei=math.min(P.OLLIE_TAP,P.OLLIE+P.OLLIE_PER_SPEED*math.max(0,m.forwardVel or 0))
local want=ei+(P.OLLIE_MAX-ei)*math.max(0,math.min(1,share or 0))
local b0=tonumber(m.ceilHeight)
if b0~=nil and b0>(m.pos.y or 0)and b0<20000 then
local room=b0-m.pos.y-P.MARIO_TALL-P.CEIL_MARGIN
want=math.min(want,math.sqrt(math.max(0,2*4.0*room)))
end
return math.max(0,want)
end
function board.charge_share()
local over=(me.charge or 0)-P.CHARGE_DEAD
return math.max(0,math.min(1,over/(P.CHARGE_FRAMES-P.CHARGE_DEAD)))
end
local function X(m,up,aL)
local yaw=m.faceAngle.y or 0
local v=m.forwardVel or 0
local _,fG,_,bl=board.slope_along(m.floor,yaw)
me.travel=yaw
me.speedAir=v*math.sqrt(math.max(0,1-bl*bl))
local eB=v*bl
me.vert=false
if bl>0 and fG<P.VERT_NY then
me.vert=true
me.vertAxis=ab(m.floor.normal.z or 0,m.floor.normal.x or 0)
me.speedAir=0
end
m.vel.y=math.max(0,eB)+(up or 0)
local arg=m.actionArg or 0
local b1=has(arg,N)
me.spin,me.spinV,me.prewind=0,math.floor((me.prewind or 0)*P.SPIN_MAX),0
local fH,fI=pad(m)
axis(me.px).free,axis(me.pz).free=me.yHeld<=P.FRESH,me.xHeld<=P.FRESH
me.px.side,me.pz.side=fI>0 and 1 or-1,fH>0 and 1 or-1
me.tricks={}
me.flip,me.flipAt,me.grab,me.grabAt,me.special=0,nil,0,nil,0
me.flipQueue,me.flipList,me.grabList,me.grabUp=nil,{},{},0
me.grabFrames,me.tweakFrames=0,0
me.airFrames,me.ttl,me.landB,me.landZ=0,nil,nil,false
me.peakY,me.landAt=m.pos.y or 0,nil
m.faceAngle.y=J(yaw+(b1 and 0x8000 or 0))
m.faceAngle.x,m.faceAngle.z=0,0
local c5=b1 and N or 0
set_mario_action(m,board.AIR,c5)
m.actionState=0
if aL~=nil then table.insert(me.tricks,{kind="pop",key=aL})end
me.popKind=aL
me.popFakie=b1 and aL~=nil
return true
end
board.launch=X
function board.lines()
local L=aZ()
if L==nil or type(L.here)~="function"then return nil end
return L.here()
end
local function ai(s,x,z)
local eC,eD,fJ,fK=s[1],s[3],s[4],s[6]
local dx,dz=fJ-eC,fK-eD
local dd=dx*dx+dz*dz
local t=0
if dd>1e-6 then t=((x-eC)*dx+(z-eD)*dz)/dd end
t=math.max(0,math.min(1,t))
local px,pz=eC+dx*t,eD+dz*t
local py=s[2]+(s[5]-s[2])*t
local ox,oz=x-px,z-pz
return t,px,py,pz,math.sqrt(ox*ox+oz*oz)
end
board.on_segment=ai
local function bR(e5,e6,fL,fM,e7,e8,dx,dz)
local ux,uz,vx,vz=fL-e5,fM-e6,dx-e7,dz-e8
local wx,wz=e5-e7,e6-e8
local a,b,c=ux*ux+uz*uz,ux*vx+uz*vz,vx*vx+vz*vz
local d,e=ux*wx+uz*wz,vx*wx+vz*wz
local de=a*c-b*b
local sN,tN
local sD,tD=de,de
if a<1e-6 then
sN,sD,tN,tD=0,1,e,c
elseif de<1e-6 then
sN,sD,tN,tD=0,1,e,c
else
sN,tN=b*e-c*d,a*e-b*d
if sN<0 then sN,tN,tD=0,e,c
elseif sN>sD then sN,tN,tD=sD,e+b,c end
end
if tN<0 then
tN=0
if-d<0 then sN=0 elseif-d>a then sN=sD else sN,sD=-d,a end
elseif tN>tD then
tN=tD
if(-d+b)<0 then sN=0 elseif(-d+b)>a then sN=sD else sN,sD=-d+b,a end
end
local sc=(math.abs(sN)<1e-9 or sD==0)and 0 or sN/sD
local tc=(math.abs(tN)<1e-9 or tD==0)and 0 or tN/tD
local e9,fa=wx+sc*ux-tc*vx,wz+sc*uz-tc*vz
return sc,tc,math.sqrt(e9*e9+fa*fa)
end
board.seg_seg=bR
function board.find_rail(m,lines,ap)
lines=lines or board.lines()
if lines==nil or board.rail_banned()then return nil end
local fc=m.vel.y or 0
if fc>0 and not ap then return nil end
local d_=ap and P.MAGNET_RADIUS or P.SNAP_RADIUS
local cv=ap and P.MAGNET_ABOVE or P.SNAP_ABOVE
local cw=ap and P.MAGNET_BELOW or P.SNAP_BELOW
local x0,y0,z0=m.pos.x,m.pos.y,m.pos.z
local fd,y1,fe=x0+(m.vel.x or 0),y0+fc,z0+(m.vel.z or 0)
local best,b2,cM=nil,nil,nil
local list=lines.near~=nil and lines.near((x0+fd)*0.5,(z0+fe)*0.5)or lines
for _,i in ipairs(list.idx or{})do
local s=lines[i]
local u,t,d=bR(x0,z0,fd,fe,s[1],s[3],s[4],s[6])
local by=y0+(y1-y0)*u
local ry=s[2]+(s[5]-s[2])*t
local cN=by-ry
local ff=math.sqrt((s[4]-s[1])^2+(s[6]-s[3])^2)
local inside=(t>0.0 and t<1.0)or ff<1
if inside and d<=d_ and cN<=cv and cN>=-cw then
if b2==nil or d<b2 then best,b2,cM=i,d,t end
end
end
if best==nil then return nil end
local s=lines[best]
local cn=ab(s[6]-s[3],s[4]-s[1])
local travel=me.travel or m.faceAngle.y
local sp=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
if sp>4 then travel=ab(m.vel.z,m.vel.x)end
local a0=ap and me.vert and s[7]=="coping"
if a0 then
local want=board.wish(m)or m.faceAngle.y or 0
travel=want
end
local off=J(travel-cn)
local dir=1
if math.abs(off)>0x4000 then dir,off=-1,J(off+0x8000)end
local d0=ap and P.MAGNET_ANGLE or P.SNAP_ANGLE
if not a0 and math.abs(off)>d0 and sp>8 then return nil end
local df=J((m.faceAngle.y or 0)-cn)
local across=math.abs(J(df+0x4000))<P.SLIDE_ANGLE or math.abs(J(df-0x4000))<P.SLIDE_ANGLE
if a0 then across=false end
return best,math.max(0,math.min(1,cM)),dir,across,math.abs(off),a0
end
function board.magnet_pull(m)
local lines=board.lines()
if lines==nil or lines.near==nil then return false end
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local best,aM,fg,fh=nil,nil,nil,nil
for _,i in ipairs(lines.near(x,z).idx or{})do
local s=lines[i]
local t,fN,py,fO,d=ai(s,x,z)
local cO=y-py
if t>0.02 and t<0.98 and d<=P.MAGNET_RADIUS*1.5 and cO>=-P.MAGNET_BELOW*2
and cO<=P.MAGNET_ABOVE*1.5 and(aM==nil or d<aM)then
best,aM,fg,fh=i,d,fN,fO
end
end
if best==nil or aM<1 then return best~=nil end
local k=math.min(P.MAGNET_PULL,aM)/aM
m.pos.x=x+(fg-x)*k
m.pos.z=z+(fh-z)*k
return true
end
local function a8(m)
me.lastSpeed=m.forwardVel or 0
end
local b3,co,cp=10,2500,3
board.SAFE_INSIDE=300
board.SAFE_AFTER_BAIL=60
board.OOB_MARGIN=500
local function cP(m)
return(m.waterLevel or-20000)>(m.pos.y or 0)+10
end
board.wet=cP
board.BOUNDS={
tramyard={-9000,9000,-6500,6500,-700},
}
local b4={}
function board.bounds()
local L=aZ()
local key=L~=nil and type(L.room_key)=="function"and L.room_key()or nil
if key==nil then return nil end
if b4[key]~=nil then return b4[key]or nil end
local box=board.BOUNDS[key]
if box==nil then
local lines=L.index~=nil and L.index(key)or nil
if lines~=nil and#lines>0 then
local eE,x1,z0,z1,eF=1e9,-1e9,1e9,-1e9,1e9
for _,s in ipairs(lines)do
eE,x1=math.min(eE,s[1],s[4]),math.max(x1,s[1],s[4])
z0,z1=math.min(z0,s[3],s[6]),math.max(z1,s[3],s[6])
eF=math.min(eF,s[2],s[5])
end
local g=board.OOB_MARGIN
box={eE-g,x1+g,z0-g,z1+g,eF-1200}
end
end
b4[key]=box or false
return box
end
function board.inside(x,y,z,aN)
local b=board.bounds()
if b==nil then return true end
aN=aN or 0
return x>=b[1]+aN and x<=b[2]-aN and z>=b[3]+aN and z<=b[4]-aN
and y>=b[5]
end
local function bj(m)
local lines=board.lines()
if lines==nil or lines.near==nil then return false end
for _,i in ipairs(lines.near(m.pos.x,m.pos.z).idx or{})do
local s=lines[i]
local _t,ga,py,gb,d=ai(s,m.pos.x,m.pos.z)
if d<70 and math.abs(py-m.pos.y)<40 then return true end
end
return false
end
local function bg(m)
me.safeTick=(me.safeTick or 0)+1
me.sinceBail=(me.sinceBail or 1000)+1
if me.safeTick<b3 then return end
me.safeTick=0
if m.floor==nil or cP(m)or(m.floorHeight or-20000)<-10000 then return end
if me.sinceBail<board.SAFE_AFTER_BAIL then return end
if m.floor.normal~=nil and(m.floor.normal.y or 1)<0.9 then return end
if not board.inside(m.pos.x,m.pos.y,m.pos.z,board.SAFE_INSIDE)then return end
if bj(m)then return end
local dg={x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y or 0}
me.safe=dg
me.safeList=me.safeList or{}
table.insert(me.safeList,1,dg)
while#me.safeList>cp do table.remove(me.safeList)end
end
board.keep_safe=bg
function board.safe_spot(x,z)
local list=me.safeList or{}
for _,s in ipairs(list)do
if x==nil or(s.x-x)^2+(s.z-z)^2>400*400 then return s end
end
return list[1]or me.safe
end
function board.recover(m,why)
local s=board.safe_spot(m.pos.x,m.pos.z)
local keep=me.safeList
O(m,"bail",{why=why or"fell"})
board.forget_me()
me.safe,me.safeList=s,keep
me.sinceBail=0
if s~=nil then
m.pos.x,m.pos.y,m.pos.z=s.x,s.y+5,s.z
local b=board.bounds()
if b~=nil then
m.faceAngle.y=ab((b[3]+b[4])*0.5-s.z,(b[1]+b[2])*0.5-s.x)
else
m.faceAngle.y=s.yaw
end
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.x,m.faceAngle.z=0,0
board.still(m)
m.peakHeight=m.pos.y
set_mario_action(m,board.GROUND,0)
m.actionState=0
return true
end
local function b5(m)
if cP(m)then return board.recover(m,"water")end
if not board.inside(m.pos.x,m.pos.y,m.pos.z,0)then return board.recover(m,"fell")end
local s=me.safe
if s~=nil and(m.pos.y or 0)<s.y-co and board.pit_below(m,s)then
return board.recover(m,"fell")
end
if(m.floorHeight or 0)<-10000 and(m.pos.y or 0)<(s~=nil and s.y or 0)-600 then
return board.recover(m,"fell")
end
return false
end
board.lost=b5
function board.pit_below(m,s)
local fi=m.floorHeight or-20000
if fi<-10000 then return true end
return s~=nil and fi<s.y-P.PIT
end
local function bn(m,fj,v)
local ej=math.abs(fj)
if ej<=8 then return 0 end
local share=math.min(1,(ej-8)/56)
local eG=math.min(1,math.max(0,v/P.TOP))
local rate=P.TURN+(P.TURN_FAST-P.TURN)*eG
local turn=math.floor(rate*share)
return fj<0 and turn or-turn
end
board.steer=bn
local function bt(m)
if b5(m)then return false end
bg(m)
me.frame=me.frame+1
if(me.absorb or 0)>0 then
me.absorb=me.absorb-1
if me.absorb==0 then m.actionArg=G(m.actionArg or 0,aJ,false)end
end
if me.kick~=nil then
if me.kick.f<3 or not(board.peek("A")or board.peek("B"))then return board.kickturn_frame(m)end
board.end_kick(m)
end
local fk,fl,cx=pad(m)
local arg=m.actionArg or 0
local v=m.forwardVel or 0
local yaw=m.faceAngle.y or 0
local a1=has(arg,N)
if me.lastLand~=nil then
me.lastLand.frame=me.lastLand.frame+1
if me.lastLand.frame<=P.REVERT_WINDOW and board.peek("R",P.REVERT_WINDOW)and board.revert(m)then
board.take("R",P.REVERT_WINDOW)
return false
end
end
if board.take("A")then me.charging,me.charge=true,math.max(0,me.aHeld-1)end
local d1=(cx&A_BUTTON)~=0
if me.charging and d1 then
me.charge=math.min(P.CHARGE_FRAMES,(me.charge or 0)+1)
if math.abs(fk)>=P.STICK then
me.prewind=math.max(-1,math.min(1,(me.prewind or 0)+(fk<0 and 0.06 or-0.06)))
end
elseif me.charging then
local share=board.charge_share()
me.charging,me.charge=false,0
if share==0 and board.grind_auto(m)and not me.manual and board.ledge_hop(m)then return true end
X(m,board.ollie_speed(m,share),a1 and"nollie"or"ollie")
O(m,"pop",{charge=share})
return true
end
if not me.charging then me.prewind=0 end
local dir=board.take("B")
if dir~=nil then
if dir=="down"and v<25 and not me.manual and not me.charging then
X(m,board.ollie_speed(m,0.25),"nocomply")
O(m,"pop",{charge=0,nocomply=true})
return true
end
local share=me.charging and board.charge_share()or(me.manual and 0.1 or 0.15)
me.charging,me.charge=false,0
me.manualFlip=me.manual
X(m,board.ollie_speed(m,share),a1 and"nollie"or"ollie")
board.start_flip(m,dir)
O(m,"pop",{charge=share})
return true
end
if board.hop_pressed(m)and not me.manual and board.ledge_hop(m)then return true end
if not me.manual and board.take("Z")then
me.manual=true
me.manualFrames=0
me.manualStill=0
me.balance,me.balanceV=0,0
local cy=fl<=-P.STICK
arg=G(G(arg,ad,not cy),U,cy)
O(m,"manual_start",{nose=cy})
end
if me.manual then
me.manualFrames=me.manualFrames+1
local cQ=P.BALANCE_DRIFT*board.grace(me.manualFrames)*(1+me.manualFrames/40)
local eH=(math.random()-0.5)*P.BALANCE_RAND
me.balanceV=me.balanceV+(me.balance>=0 and cQ or-cQ)+eH
me.balanceV=me.balanceV+(fl/64)*P.BALANCE_HAND*(has(arg,U)and-1 or 1)*-1
me.balanceV=me.balanceV*0.9
me.balance=me.balance+me.balanceV
me.balance=me.balance*(me.manualFrames<12 and 0.8 or 1)
if math.abs(me.balance)>=1 then
me.manual=false
arg=G(G(arg,ad,false),U,false)
m.actionArg=arg
board.bail(m,"manual")
return true
end
me.manualStill=(math.abs(m.forwardVel or 0)<2)and((me.manualStill or 0)+1)or 0
if me.manualStill>=P.MANUAL_STUCK then
me.manualStill=0
me.manual=false
arg=G(G(arg,ad,false),U,false)
O(m,"manual_end",{frames=me.manualFrames,still=true})
elseif(cx&Z_TRIG)==0 and me.manualFrames>6 then
me.manual=false
arg=G(G(arg,ad,false),U,false)
O(m,"manual_end",{frames=me.manualFrames})
end
end
local want,share=board.wish(m)
local eI=me.charging or me.manual
local diff=want~=nil and J(want-yaw)or 0
local aO,aq,aP,bu=false,false,false,false
local aA=false
local dh=(cx&(X_BUTTON or 0x0040))~=0 or board.stick_brakes(m)
if want~=nil and not eI then
local off=math.abs(diff)
if off>P.AGAINST then
if a1 then
aq=true
if v<=6 then
m.faceAngle.y=J(yaw+0x8000)
m.actionArg=G(G(arg,N,false),ao,false)
m.forwardVel=0
me.pushPhase=0
return false
end
elseif v>P.KICKTURN_BELOW then
aP=v>P.POWERSLIDE
aA=true
local rate=math.floor(math.abs(bn(m,64*share,v))*P.SWING)
yaw=J(yaw+(diff>=0 and rate or-rate))
else
return board.start_kickturn(m,yaw,J(yaw+0x8000),diff,0)
end
elseif a1 and off<P.PUSH_ANGLE and v<P.FAKIE_TURN_BELOW then
return board.start_kickturn(m,J(yaw+0x8000),yaw,diff,v)
else
local rate=board.carve_rate(m,share,v)*(me.charging and 1.5 or 1)
yaw=J(yaw+math.max(-rate,math.min(rate,diff)))
local cR=off<P.PUSH_ANGLE and not a1
if cR and v<P.CRUISE and board.push_auto(m)then
bu=true
else
aO=cR and share>=0.3
end
end
elseif want~=nil and me.charging then
local rate=board.carve_rate(m,share,v)*1.5
yaw=J(yaw+math.max(-rate,math.min(rate,diff)))
end
m.faceAngle.y=yaw
if dh then
aq,aO,bu=true,false,false
aP=aP or v>P.POWERSLIDE
me.pushPhase=0
end
if aO and me.pushPhase==0 then
me.pushSkip=share<0.65 and not me.pushSkip
me.pushPhase=1
end
if me.pushPhase>0 then
me.pushPhase=me.pushPhase+1
local d2=not me.pushSkip
if d2 and me.pushPhase>=P.PUSH_KICK[1]and me.pushPhase<=P.PUSH_KICK[2]and v<P.PUSH_MAX then
v=v+P.PUSH_GAIN+(v<10 and(P.START/(P.PUSH_KICK[2]-P.PUSH_KICK[1]+1))*0.5 or 0)
end
if me.pushPhase>=P.PUSH_CYCLE then
me.pushPhase=0
if aO then
me.pushSkip=share<0.65 and not me.pushSkip
me.pushPhase=1
end
end
end
if bu then v=math.min(P.CRUISE,v+P.CRUISE_GAIN)end
if aA then v=math.max(0,v-P.SWING_BRAKE)end
if aq then v=math.max(0,v-P.BRAKE*(aP and 1.4 or 1))end
if aq or aA then
if aP and not me.powerslid then
me.powerslid=true
O(m,"powerslide",{})
end
else
me.powerslid=false
end
local _,fP,_,a2=board.slope_along(m.floor,yaw)
v=v-P.SLOPE_G*a2
v=v-(P.FRICTION+P.DRAG*math.abs(v))*(me.manual and 0.5 or 1)
if v<0 then
if a2>0.15 then
v=-v
yaw=J(yaw+0x8000)
m.faceAngle.y=yaw
arg=G(arg,N,not has(arg,N))
me.pushPhase=0
else
v=0
end
end
v=math.min(P.TOP,v)
m.forwardVel=v
arg=G(arg,a_,me.pushPhase>0 and not has(arg,N))
arg=G(arg,ao,(aq or aA)and v>2)
arg=G(arg,bP,aP and v>2)
arg=G(arg,aF,false)
arg=G(arg,aT,me.charging and me.charge>P.CHARGE_DEAD)
m.actionArg=arg
m.actionState=me.pushPhase
local h=v*math.sqrt(math.max(0,1-a2*a2))
m.vel.x,m.vel.z=h*ae(yaw),h*ag(yaw)
m.vel.y=v*a2
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=perform_ground_step(m)
if step==GROUND_STEP_LEFT_GROUND then
X(m,0,nil)
return true
elseif step==GROUND_STEP_HIT_WALL or step==GROUND_STEP_HIT_WALL_STOP_QSTEPS
or step==GROUND_STEP_HIT_WALL_CONTINUE_QSTEPS then
if v>34 then
board.bail(m,"wall")
return true
end
if v>4 then
m.faceAngle.y=J(yaw+0x8000)
m.actionArg=G(m.actionArg or 0,N,not has(m.actionArg,N))
m.forwardVel=v*0.3
me.pushPhase=0
O(m,"knock",{})
else
m.forwardVel=0
end
end
local _,fm,_,cq=board.slope_along(m.floor,m.faceAngle.y)
if cq>0.2 and fm<P.VERT_NY and v*cq>18 then
X(m,0,nil)
return true
end
local _=fP
a8(m)
return false
end
board.STEER_TURN=0x3000
board.STEER_BRAKE=-40
function board.steers_by_board(m)
return m~=nil and m.playerIndex==0 and bf("board_steer_board",m)==true
end
board.STEER_EXPO=1.7
function board.carve_rate(m,share,v)
if board.steers_by_board(m)and m.controller~=nil then
local fo=math.abs(m.controller.stickX or 0)
if fo<=8 then return 0 end
local eJ=math.min(1,(fo-8)/56)^board.STEER_EXPO
return math.abs(bn(m,8+56*eJ,v))
end
return math.abs(bn(m,64*share,v))
end
function board.stick_brakes(m)
if not board.steers_by_board(m)then return false end
local c=m.controller
if c==nil then return false end
local fQ,fp=c.stickX or 0,c.stickY or 0
return fp<board.STEER_BRAKE and math.abs(fQ)<-fp*0.6
end
function board.wish(m)
local di=m~=nil and m.intendedMag or 0
if di==nil or di<3 then return nil,0 end
local c=m.playerIndex==0 and m.controller or nil
local raw=c~=nil and c.stickMag or 0
local share=raw>0 and(raw-8)/56 or di/32
if c~=nil and board.steers_by_board(m)then
local fq,fR=c.stickX or 0,c.stickY or 0
if board.stick_brakes(m)then return nil,0 end
local yaw=m.faceAngle.y or 0
local turn=math.floor(-math.max(-1,math.min(1,fq/64))*board.STEER_TURN)
return J(yaw+turn),math.max(0,math.min(1,(math.max(math.abs(fq),fR)-8)/56))
end
return m.intendedYaw or 0,math.max(0,math.min(1,share))
end
function board.grind_auto(m)
return bf("board_grind_auto",m)==true
end
function board.push_auto(m)
return bf("board_push_auto",m)==true
end
function board.grace(frames)
if(frames or 0)<12 then return 0 end
return 1
end
function board.start_kickturn(m,from,to,diff,speed)
local eK=(diff or 0)>=0 and 1 or-1
me.kick={f=0,from=from,turn=eK*0x8000,travel=m.faceAngle.y or 0,
speed=speed or 0,to=to}
me.pushPhase=0
local arg=G(m.actionArg or 0,N,false)
arg=G(G(G(arg,a_,false),ao,false),aF,true)
m.actionArg=arg
m.faceAngle.y=from
m.actionState=0
O(m,"kickturn_start",{})
return false
end
function board.kickturn_frame(m)
local k=me.kick
k.f=k.f+1
local share=math.min(1,k.f/(k.frames or P.KICKTURN_FRAMES))
local e=share*share*(3-2*share)
m.faceAngle.y=J(k.from+math.floor(k.turn*e))
k.speed=math.max(0,k.speed*0.94-0.2)
local h=k.speed
m.vel.x,m.vel.z=h*ae(k.travel),h*ag(k.travel)
m.vel.y=0
m.forwardVel=h
m.actionState=k.f
perform_ground_step(m)
if k.f>=(k.frames or P.KICKTURN_FRAMES)then board.end_kick(m)end
return false
end
function board.end_kick(m)
local k=me.kick
me.kick=nil
m.faceAngle.y=k.to
m.forwardVel=J(k.to-k.travel)==0 and k.speed or 0
local arg=G(m.actionArg or 0,aF,false)
m.actionArg=G(arg,N,k.fakieAfter==true)
if k.frames==nil then O(m,"kickturn",{})end
end
function board.hop_pressed(m)
return aK(m,R_TRIG or 0x0010)or aK(m,U_CBUTTONS or 0x0008)
end
function board.magnet_held(m)
return aU(m,R_TRIG or 0x0010)or aU(m,U_CBUTTONS or 0x0008)or(me.hopFrames or 0)>0
end
function board.ledge_hop(m)
local lines=board.lines()
if lines==nil or lines.near==nil then return false end
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local yaw=m.faceAngle.y or 0
local best,b6,cS=nil,nil,nil
for _,i in ipairs(lines.near(x,z).idx or{})do
local s=lines[i]
local t,gc,py,gd,d=ai(s,x,z)
local dj=py-y
if t>0.02 and t<0.98 and d<=P.HOP_REACH and dj>=-10 and dj<=P.HOP_HIGH then
local cr=ab(s[6]-s[3],s[4]-s[1])
local off=math.abs(J(cr-yaw))
off=math.min(off,math.abs(J(cr+0x8000-yaw)))
if off<=P.HOP_ANGLE and(b6==nil or d<b6)then best,b6,cS=i,d,dj end
end
end
if best==nil then return false end
local up=math.sqrt(2*4.0*(math.max(0,cS)+40))
X(m,up,has(m.actionArg,N)and"nollie"or"ollie")
me.hopFrames=P.HOP_FRAMES
me.hopLine=best
O(m,"pop",{charge=0,hop=true})
return true
end
local function a3(m)
if m==nil then return false end
if m.playerIndex==0 then
board.record(m)
if bt(m)then return false end
end
board.look_ground(m)
return false
end
board.act_ground=a3
function board.start_flip(m,dir)
if not board.flips(dir)then return false end
if board.flip_left(m)~=nil then return false end
board.close_flip()
local id=board.FLIP_BY_DIR[dir]
if has(m.actionArg,N)and board.FLIP_FAKIE[id]~=nil then id=board.FLIP_FAKIE[id]end
me.flip,me.flipAt,me.flipTimes=id,m.actionTimer or 0,1
board.trick_took()
local arg=G(G(m.actionArg or 0,aw,false),ax,false)
m.actionArg=board.with_flip(arg,id)
m.actionState=(m.actionState or 0)-(m.actionState or 0)%256+(me.flipAt%256)
return true
end
function board.trick_took()
me.trickAt=me.tick
for _,r in ipairs({me.px,me.pz})do
if r.st==1 then r.st,r.target,r.step=3,r.base,P.FLIP_LEAN_RATE end
end
end
function board.flip_left(m)
if me.flip==0 then return nil end
local left=board.flip_frames(m.actionArg,me.flip)-((m.actionTimer or 0)-(me.flipAt or 0))
return left>0 and left or nil
end
function board.close_flip()
if me.flip==0 then return end
table.insert(me.flipList,{id=me.flip,times=me.flipTimes or 1})
me.flip=0
end
function board.more_flip(m)
if me.flip==0 or(me.flipTimes or 1)>=3 then return false end
local f=board.FLIPS[me.flip]
if f==nil then return false end
local done=(m.actionTimer or 0)-(me.flipAt or 0)
if done>=board.flip_frames(m.actionArg,me.flip)-2 then return false end
local cz=board.FLIP_MORE[me.flip]
if cz~=nil and(me.flipTimes or 1)==1 then
me.flip=cz
m.actionArg=board.with_flip(m.actionArg or 0,cz)
return true
end
me.flipTimes=(me.flipTimes or 1)+1
local arg=G(m.actionArg or 0,aw,me.flipTimes==2)
m.actionArg=G(arg,ax,me.flipTimes==3)
return true
end
function board.flip_times(arg)
if has(arg,ax)then return 3 end
if has(arg,aw)then return 2 end
return 1
end
function board.flip_frames(arg,id)
local f=board.FLIPS[id]
if f==nil then return 12 end
local n=board.flip_times(arg)
return math.floor(f.frames*(1+0.7*(n-1)))
end
function board.start_grab(m,dir,c6)
if me.grab~=0 then
if me.special~=0 or#me.grabList>=1 then return false end
table.insert(me.grabList,{id=me.grab,frames=me.grabFrames,tweak=me.tweakFrames})
end
local id
if c6 then
id=board.SPECIAL_BY_DIR[dir or"centre"]or 1
me.special=id
m.actionArg=G(board.with_grab(m.actionArg or 0,id),ak,true)
else
id=board.GRAB_BY_DIR[dir or"centre"]or 1
m.actionArg=board.with_grab(m.actionArg or 0,id)
end
me.grab,me.grabAt,me.grabFrames,me.tweakFrames=id,m.actionTimer or 0,0,0
me.grabStart,me.grabUp=me.airFrames,0
board.trick_took()
local low=(m.actionState or 0)%256
m.actionState=low+(me.grabAt%256)*256
return true
end
function board.flip_progress(id,frames,arg)
local f=board.FLIPS[id]
if f==nil then return 1 end
return math.max(0,math.min(1,(frames or 0)/board.flip_frames(arg,id)))
end
function board.time_to_land(m)
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local fS,vy,fT=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local fy=m.floorHeight or-11000
for f=1,60 do
x,y,z=x+fS,y+vy,z+fT
vy=math.max(-75,vy-4)
if f%4==0 or y-fy<120 then fy=find_floor_height(x,y+80,z)end
if fy<-10000 then return nil end
if vy<0 and y<=fy then return f,x,fy,z end
end
return nil
end
local function bw(v,want,step)
if v<want then return math.min(want,v+step)end
return math.max(want,v-step)
end
function board.axis_frame(r,s,ek,rate,c7)
local a=math.abs(s)
if a<P.STICK then r.free=true elseif not ek and a>=P.FLIP_ARM then r.free=false end
local cA=r.dir~=0 and a>=P.STICK and(s>0)==(r.dir>0)
if ek and(r.st==0 or r.st==3)and a>=P.FLIP_ARM and(r.free or(s>0 and 1 or-1)~=r.side)then
r.st,r.dir,r.f,r.free,r.base=1,s>0 and 1 or-1,0,false,r.target
cA=true
end
if a>=P.FLIP_ARM then r.side=s>0 and 1 or-1 end
local dl=(r.v-r.base)*r.dir
if r.st==1 then
r.f=r.f+1
if not cA then
r.st,r.target,r.step=3,r.base,P.FLIP_LEAN_RATE
elseif r.f>=P.FLIP_COMMIT then
r.st=2
else
r.spd=r.dir*math.max(0,math.min(P.FLIP_LEAN_RATE,P.FLIP_LEAN-dl))
end
end
if r.st==2 then
if cA then
local share=math.max(0.6,math.min(1,(a-P.FLIP_ARM)/(64-P.FLIP_ARM)))
r.spd=bw(r.spd,r.dir*P.FLIP_RATE*share*(rate or 1),P.FLIP_RAMP)
else
local b7=math.floor(dl/0x10000)
if dl/0x10000-b7>=P.FLIP_KEEP then
r.st,r.target,r.step=4,r.base+r.dir*(b7+1)*0x10000,math.max(math.abs(r.spd),0x600)
else
r.st,r.target,r.step=3,r.base+r.dir*b7*0x10000,P.FLIP_UNWIND
end
end
end
if r.st>=3 then
local d=r.target-r.v
local step=r.step
if c7 and math.abs(d)<=P.UPRIGHT_REACH then step=math.max(step,P.UPRIGHT)end
if math.abs(d)<=step then
r.spd,r.st,r.base,r.dir=d,0,r.target,0
else
r.spd=d>0 and step or-step
end
elseif r.st==0 then
r.spd=0
end
r.spd=math.floor(r.spd+0.5)
r.v=r.v+r.spd
return r.v
end
function board.spin_frame(s,rate,c8)
if math.abs(s)>=P.STICK then
me.spinV=bw(me.spinV,-math.max(-1,math.min(1,s/64))*P.SPIN_MAX*rate,P.SPIN_RAMP)
else
local target=math.floor(me.spin/0x8000+0.5)*0x8000
local off=me.spin-target
if c8 and math.abs(off)<=P.SETTLE_REACH then
me.spinV=-math.max(-P.SETTLE,math.min(P.SETTLE,off))
else
me.spinV=me.spinV*P.SPIN_DECAY
if math.abs(me.spinV)<0x40 then me.spinV=0 end
end
end
me.spinV=math.floor(me.spinV+0.5)
me.spin=me.spin+me.spinV
end
local function cs(m)
if b5(m)then return true end
local d3,eM,cB=pad(m)
me.airFrames=me.airFrames+1
m.actionTimer=(m.actionTimer or 0)+1
local el,lx,ly,lz=board.time_to_land(m)
me.ttl=el
me.landAt=nil
if el~=nil then
local at=me.landPoint or{}
me.landPoint=at
at.x,at.y,at.z=lx,ly,lz
me.landAt=at
end
if(m.pos.y or 0)>(me.peakY or-20000)then me.peakY=m.pos.y end
local a9=me.ttl~=nil and me.ttl<=P.LAND_WINDOW
local aQ=P.PROTECT and me.ttl~=nil
local cT,bo=(cB&B_BUTTON)~=0,(cB&Z_TRIG)~=0
local cU=(cB&(L_TRIG or 0x0020))~=0
local dm=aU(m,R_TRIG or 0x0010)or aU(m,U_CBUTTONS or 0x0008)
local aB=me.grab~=0 and bo and me.special==0
local dn=(math.abs(d3)>=P.STICK and math.abs(eM)>=P.STICK)and P.CORK or 1
local eo=me.tick-me.trickAt>3 and not dm
board.axis_frame(me.px,eM,eo,dn,a9)
board.axis_frame(me.pz,aB and d3 or 0,eo and aB,1,a9)
board.spin_frame((aB or dm)and 0 or d3,dn,a9)
local left=board.flip_left(m)
if me.flip~=0 and left==nil then
board.close_flip()
local q=me.flipQueue
me.flipQueue=nil
if q~=nil and aQ and me.ttl<board.flip_frames(0,board.FLIP_BY_DIR[q]or 1)-P.LATE_CATCH then
me.landB=q
elseif q~=nil then
board.start_flip(m,q)
end
left=board.flip_left(m)
end
local cV=cU and me.special==0 and left==nil and not aB
and bf("board_special_ready",m)==true
local aV=board.peek("B",0)
local b8=board.peek("Z",0)
if cV and aV then
board.take("B")
board.start_grab(m,"star",true)
elseif cV and b8 then
board.take("Z")
board.start_grab(m,b8,true)
elseif aV and not bo then
board.take("B")
local count=#me.flipList+(me.flip~=0 and 1 or 0)
local frames=board.flip_frames(0,board.FLIP_BY_DIR[aV]or 1)
if left==nil then
if count>=3 then
elseif aQ and me.ttl<frames-P.LATE_CATCH then
me.landB=aV
else
board.start_flip(m,aV)
end
elseif left>board.flip_frames(m.actionArg,me.flip)*0.4 then
local f=board.FLIPS[me.flip]
local more=math.floor((f and f.frames or 12)*0.7)
if not(aQ and me.ttl<left+more-P.LATE_CATCH)then board.more_flip(m)end
elseif count<3 then
me.flipQueue=aV
end
elseif aV then
board.take("B")
elseif b8 then
board.take("Z")
if aQ and me.ttl<6 then
me.landZ=true
elseif me.grab==0 or me.grabUp>=4 then
board.start_grab(m,b8,false)
end
end
if me.grab~=0 then
if bo or me.special~=0 then
if not(me.ttl~=nil and me.ttl<=4)then me.grabFrames=me.grabFrames+1 end
if cT and me.special==0 then me.tweakFrames=me.tweakFrames+1 end
me.grabUp=0
else
me.grabUp=me.grabUp+1
end
m.actionArg=G(m.actionArg or 0,bO,cT and bo and me.special==0)
end
if board.peek("A",0)then me.aPressedAt=me.airFrames end
if(me.hopFrames or 0)>0 then me.hopFrames=me.hopFrames-1 end
local a4=board.magnet_held(m)
local want,share=board.wish(m)
if dm and want~=nil and not me.vert then
local d=J(want-me.travel)
local r=math.floor(P.AIR_STEER*share)
me.travel=J(me.travel+math.max(-r,math.min(r,d)))
end
if a4 and not me.vert then board.magnet_pull(m)end
m.faceAngle.y=J(me.travel+(has(m.actionArg,N)and 0x8000 or 0)+me.spin)
m.faceAngle.x=J(me.px.v)
m.faceAngle.z=J(me.pz.v)
if m.angleVel~=nil then
m.angleVel.x,m.angleVel.y,m.angleVel.z=me.px.spd,me.spinV,me.pz.spd
end
local v=me.speedAir
if v>30 then v=v-P.AIR_DRAG end
me.speedAir=v
local d4,d5=v*ae(me.travel),v*ag(me.travel)
if me.vert and me.vertAxis~=nil then
d4=d4+P.VERT_IN*ae(me.vertAxis)
d5=d5+P.VERT_IN*ag(me.vertAxis)
end
m.vel.x,m.vel.z=d4,d5
m.forwardVel=v
m.slideVelX,m.slideVelZ=d4,d5
local i,t,eN,across,off,dp=board.find_rail(m,nil,a4 or board.grind_auto(m))
if i~=nil then
local eO=cU and a4 and me.flip==0 and me.grab==0
and bf("board_special_ready",m)==true
board.start_grind(m,i,t,eN,across,board.stick_dir(d3,eM),
{magnet=a4,off=off,coping=dp,moon=eO})
return true
end
local step=perform_air_step(m,0)
if step==AIR_STEP_LANDED then
board.land(m)
return true
elseif step==AIR_STEP_HIT_WALL then
me.speedAir=me.speedAir*0.3
me.travel=J(me.travel+0x8000)
end
return false
end
local function bS(m)
if m==nil then return false end
if m.playerIndex==0 then
board.record(m)
if cs(m)then return false end
else
m.actionTimer=(m.actionTimer or 0)+1
end
board.look_air(m)
return false
end
board.act_air=bS
local dq={clean=0,sketchy=1,bail=2}
local function a5(id,aR,d6)
local f=board.FLIPS[id]
local name=f and f.name or"Flip"
if aR==2 then name="Double "..name elseif aR==3 then name="Triple "..name end
return{kind="flip",id=id,key=(f and f.key or"flip")..(aR>1 and("x"..aR)or""),
name=name,base=(f and f.base or 100)*(aR==1 and 1 or aR==2 and 2.5 or 4.5),fakie=d6}
end
local function a6(g)
local row=board.GRABS[g.id]
return{kind="grab",id=g.id,key=row and row.key,name=row and row.name,
base=row and row.base or 200,frames=g.frames,tweak=g.tweak}
end
local cW={"","Double ","Triple "}
function board.judge_air(m)
local out={tricks={},air=me.airFrames,vert=me.vert}
local aj,why="clean",nil
local function al(l,w)
if dq[l]>dq[aj]then aj,why=l,w end
end
local bx=J(me.travel+(has(m.actionArg,N)and 0x8000 or 0))
local bT=J((m.faceAngle.y or 0)-bx)
local ep=math.abs(bT)
local back=math.abs(J(bT+0x8000))
local off=math.min(ep,back)
out.backwards=back<ep
out.halves=math.floor(math.abs(me.spin)/0x8000+0.5)
out.flips=math.floor(math.abs(me.px.v)/0x10000+0.5)
out.rolls=math.floor(math.abs(me.pz.v)/0x10000+0.5)
if off>P.SKETCHY then al("bail","landing_spin")elseif off>P.CLEAN then al("sketchy")end
local dr=math.max(math.abs(J(me.px.v)),math.abs(J(me.pz.v)))
if dr>P.BODY_SKETCHY then al("bail","landing_body")elseif dr>P.BODY_CLEAN then al("sketchy")end
for _,f in ipairs(me.flipList)do table.insert(out.tricks,a5(f.id,f.times,me.popFakie))end
if me.flip~=0 then
local left=board.flip_left(m)or 0
if left>P.LATE_CATCH then al("bail","landing_flip")elseif left==P.LATE_CATCH then al("sketchy")end
out.late=left>0
table.insert(out.tricks,a5(me.flip,board.flip_times(m.actionArg),me.popFakie))
end
for _,g in ipairs(me.grabList)do table.insert(out.tricks,a6(g))end
if me.grab~=0 then
local d7=(m.controller~=nil and((m.controller.buttonDown or 0)&Z_TRIG)~=0)
if me.special~=0 then
local s=board.SPECIALS[me.special]
table.insert(out.tricks,{kind="special",id=me.special,key=s and s.key,
name=s and s.name,base=s and s.base or 1500})
else
if me.airFrames-me.grabStart<P.GRAB_LATE then al("bail","late_grab")
elseif d7 then al("sketchy")end
table.insert(out.tricks,a6({id=me.grab,frames=me.grabFrames,tweak=me.tweakFrames}))
end
end
if me.popKind=="nocomply"then
table.insert(out.tricks,{kind="ground",key="nocomply",name="No Comply",base=150})
end
out.fakie=me.popFakie
local cC=out.flips>0 and out.halves>=2
if out.halves>0 and not cC then
table.insert(out.tricks,{kind="spin",halves=out.halves,name=tostring(out.halves*180),
base=100*out.halves})
end
if out.flips>0 then
local n=math.min(3,out.flips)
local name=cW[n]..(me.px.v>0 and"Front Flip"or"Back Flip")
local base=400*out.flips+200*(out.flips-1)
if cC then name,base=name.." "..tostring(out.halves*180),base*1.25+100*out.halves end
table.insert(out.tricks,{kind="bodyflip",flips=out.flips,front=me.px.v>0,name=name,
base=base,cork=cC and out.halves or nil})
end
if out.rolls>0 then
table.insert(out.tricks,{kind="roll",rolls=out.rolls,left=me.pz.v<0,
name=cW[math.min(3,out.rolls)]..(me.pz.v<0 and"Roll Left"or"Roll Right"),
base=350*out.rolls})
end
out.drop=math.max(0,(me.peakY or m.pos.y or 0)-(m.pos.y or 0))
out.big=out.drop>=P.BIG_DROP
if out.big and aj=="bail"and(why=="landing_spin"or why=="landing_body")then
local d8=(me.airFrames-(me.aPressedAt or-100))<=P.PERFECT_WINDOW
if aU(m,A_BUTTON)or d8 then aj,why,out.caught="sketchy",nil,true end
end
out.landing,out.why=aj,why
out.perfect=aj=="clean"and(me.airFrames-(me.aPressedAt or-100))<=P.PERFECT_WINDOW
return out
end
function board.land(m)
local out=board.judge_air(m)
local arg=m.actionArg or 0
local b9=has(arg,N)
if out.backwards then b9=not b9 end
local floor=m.floor
local aC=me.travel
local speed=me.speedAir
if floor~=nil and floor.normal~=nil and(floor.normal.y or 1)<0.9 then
local downhill=ab(floor.normal.z or 0,floor.normal.x or 0)
local eP=math.abs(m.vel.y or 0)
local s=math.sqrt(math.max(0,1-(floor.normal.y or 1)^2))
if me.vert or math.abs(J(downhill-aC))<0x5000 then
aC=downhill
speed=math.max(speed,eP*s*0.95)
end
end
board.still(m)
local ca=me.manualFlip
me.manualFlip=false
if out.landing=="bail"then
O(m,"land",out)
m.faceAngle.x,m.faceAngle.z=0,0
board.bail(m,out.why or"landing")
return
end
if out.landing=="sketchy"and not out.caught then speed=speed*P.SKETCHY_KEEP end
if out.perfect then speed=speed+6 end
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=aC
m.forwardVel=math.min(P.TOP,speed)
local d9=aU(m,Z_TRIG)
local aa=ca and d9 and not out.backwards
local ah=G(0,N,b9)
ah=G(ah,aE,out.landing=="sketchy")
ah=G(ah,ad,aa)
ah=G(ah,aJ,out.big and not aa)
set_mario_action(m,board.GROUND,ah)
m.actionState=0
me.pushPhase=0
me.absorb=(out.big and not aa)and P.ABSORB or 0
me.manual=aa
if aa then me.manualFrames,me.balanceV=7,0 end
me.lastLand={frame=0,vert=me.vert}
me.vert=false
if board.take("A")and aU(m,A_BUTTON)then me.charging,me.charge=true,math.max(0,me.aHeld-1)end
if me.landB~=nil then me.buf.B,me.bufDir.B=me.tick,me.landB end
if me.landZ and not aa then me.buf.Z,me.bufDir.Z=me.tick,"centre"end
O(m,"land",out)
end
function board.revert(m)
if me.kick~=nil or me.lastLand==nil or not me.lastLand.vert or me.lastLand.reverted then return false end
me.lastLand.reverted=true
local yaw=m.faceAngle.y or 0
local cb=has(m.actionArg,N)
local from=J(yaw+(cb and 0x8000 or 0))
board.start_kickturn(m,from,cb and yaw or J(yaw+0x8000),1,m.forwardVel or 0)
me.kick.frames=6
if not cb then
me.kick.to=yaw
me.kick.fakieAfter=true
end
O(m,"revert",{})
return true
end
function board.start_grind(m,i,t,dir,across,bz,am)
local lines=board.lines()
local s=lines and lines[i]
if s==nil then return false end
am=am or{}
local kind=across and(board.SLIDE_BY_DIR[bz]or 4)or(board.GRIND_BY_DIR[bz]or 1)
if am.moon then kind=1 end
me.line,me.t,me.dir=i,t,dir
me.grindKind=kind
me.grindFrames=0
me.gRing=nil
me.balance,me.balanceV=0,0
local fs=math.sqrt((s[4]-s[1])^2+(s[5]-s[2])^2+(s[6]-s[3])^2)
me.lineLen=math.max(1,fs)
local cc=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local speed=cc
if am.coping then
speed=math.max(P.COPING_MIN,0.5*math.sqrt(cc*cc+(m.vel.y or 0)^2))
elseif am.magnet then
speed=cc*math.max(0.6,math.cos((am.off or 0)*math.pi/0x8000))
end
me.grindSpeed=math.max(P.GRIND_MIN+6,speed)
me.lineUsed[i]=(me.lineUsed[i]or 0)+1
me.moonFrames=am.moon and 90 or 0
local rx,fU,rz=s[1]+(s[4]-s[1])*t,s[2]+(s[5]-s[2])*t,s[3]+(s[6]-s[3])*t
me.snap={x=m.pos.x-rx,y=m.pos.y-fU,z=m.pos.z-rz,f=P.SNAP_LERP}
me.hopFrames=0
local judged=board.judge_air(m)
if judged.landing=="bail"then
O(m,"land",judged)
board.bail(m,"rail")
return true
end
local arg=G(0,N,has(m.actionArg,N)~=judged.backwards)
arg=board.with_grind(arg,kind)
arg=G(arg,ak,am.moon==true)
set_mario_action(m,board.GRIND,arg)
m.actionState=128
m.faceAngle.x,m.faceAngle.z=0,0
board.still(m)
local dt=ab(s[6]-s[3],s[4]-s[1])
m.faceAngle.y=J(dt+(dir<0 and 0x8000 or 0))
me.travel=m.faceAngle.y
O(m,"land",judged)
O(m,"grind_start",{kind=kind,line=i,repeats=me.lineUsed[i],moon=am.moon,
material=s[7],coping=am.coping})
return true
end
local function bh()return get_global_timer~=nil and get_global_timer()or 0 end
function board.rail_banned()return bh()<(me.railBan or 0)end
function board.grind_release(m,why)
O(m,"grind_end",{kind=me.grindKind,frames=me.grindFrames,why=why})
local yaw=me.travel or m.faceAngle.y or 0
local back=(why=="stuck")and 40 or 0
m.pos.x=(m.pos.x or 0)-back*ae(yaw)
m.pos.z=(m.pos.z or 0)-back*ag(yaw)
m.faceAngle.y=yaw
m.forwardVel=0
local arg=m.actionArg or 0
set_mario_action(m,board.GROUND,G(0,N,has(arg,N)))
m.forwardVel=0
X(m,12,nil)
me.speedAir=0
me.railBan=bh()+P.RAIL_BAN
me.gRing=nil
end
local function bL(m)
local lines=board.lines()
local s=lines and lines[me.line or 0]
if s==nil then
X(m,10,nil)
return true
end
local fV,ge=pad(m)
me.grindFrames=me.grindFrames+1
m.actionTimer=(m.actionTimer or 0)+1
local gs=me.grindSpeed
if gs~=gs or gs==math.huge or gs==-math.huge or me.grindFrames>P.GRIND_MAX_FRAMES then
me.grindSpeed=(gs==gs and gs~=math.huge and gs~=-math.huge)and gs or 0
board.grind_release(m,"limit")
return true
end
local T=me.gRing
if T==nil then T={n=0,last={}};me.gRing=T end
local at=T.n%P.GRIND_STUCK_FRAMES
local ft=T[at*3+1]
me.grindStep=0
if T.n>0 then
local dx,dy,dz=m.pos.x-T.last[1],m.pos.y-T.last[2],m.pos.z-T.last[3]
me.grindStep=math.min(2*P.TOP,math.sqrt(dx*dx+dy*dy+dz*dz))
end
T.last[1],T.last[2],T.last[3]=m.pos.x,m.pos.y,m.pos.z
if ft~=nil then
local dx,dy,dz=m.pos.x-ft,m.pos.y-T[at*3+2],m.pos.z-T[at*3+3]
local way=math.sqrt(dx*dx+dy*dy+dz*dz)
if way<P.GRIND_STUCK_FRAMES*P.GRIND_MIN*P.GRIND_STUCK_SHARE then
board.grind_release(m,"stuck")
return true
end
end
T[at*3+1],T[at*3+2],T[at*3+3]=m.pos.x,m.pos.y,m.pos.z
T.n=T.n+1
local eQ=(s[5]-s[2])/me.lineLen*me.dir
local v=me.grindSpeed-P.SLOPE_G*eQ-P.GRIND_FRICTION
me.grindSpeed=math.min(P.TOP,v)
local bU=me.lineUsed[me.line]or 1
local cd=P.BALANCE_DRIFT*board.grace(me.grindFrames)*(1+me.grindFrames/45)
*(1+0.5*math.max(0,bU-2))
if(me.moonFrames or 0)>0 then
me.moonFrames=me.moonFrames-1
cd,me.balance,me.balanceV=0,0,0
end
me.balanceV=me.balanceV+(me.balance>=0 and cd or-cd)
+(math.random()-0.5)*P.BALANCE_RAND-(fV/64)*P.BALANCE_HAND
me.balanceV=me.balanceV*0.9
me.balance=me.balance+me.balanceV
m.actionState=128+math.floor(math.max(-1,math.min(1,me.balance))*100)
if math.abs(me.balance)>=1 then
board.bail(m,"balance")
return true
end
local dir=board.peek("B",0)
local away=((me.dir>0)and(1-me.t)or me.t)*me.lineLen/math.max(1,me.grindSpeed)
if dir~=nil and away<=P.BUFFER
and board.joined(lines,me.line,me.dir>0 and s[4]or s[1],me.dir>0 and s[5]or s[2],
me.dir>0 and s[6]or s[3],me.travel)==nil then
dir=nil
end
if dir~=nil then
board.take("B")
local ea=me.grindKind>=4 and me.grindKind~=6 and me.grindKind~=7 and me.grindKind~=8
local kind=ea and(board.SLIDE_BY_DIR[dir]or 4)or(board.GRIND_BY_DIR[dir]or 1)
if kind~=me.grindKind then
O(m,"grind_end",{kind=me.grindKind,frames=me.grindFrames,switch=true})
me.grindKind,me.grindFrames=kind,0
m.actionArg=board.with_grind(m.actionArg or 0,kind)
O(m,"grind_start",{kind=kind,line=me.line,repeats=bU,switch=true})
end
end
if aK(m,A_BUTTON)or me.grindSpeed<P.GRIND_MIN then
O(m,"grind_end",{kind=me.grindKind,frames=me.grindFrames})
m.forwardVel=math.max(0,me.grindSpeed)
local up=aK(m,A_BUTTON)and P.GRIND_POP or 6
m.faceAngle.y=me.travel
local arg=m.actionArg or 0
set_mario_action(m,board.GROUND,G(0,N,has(arg,N)))
X(m,up,nil)
me.speedAir=math.max(0,me.grindSpeed)
return true
end
me.t=me.t+me.dir*me.grindSpeed/me.lineLen
if me.t>1 or me.t<0 then
local du=me.dir>0 and s[4]or s[1]
local dv=me.dir>0 and s[5]or s[2]
local dw=me.dir>0 and s[6]or s[3]
local ce,eb,bV=board.joined(lines,me.line,du,dv,dw,me.travel)
if ce~=nil then
local n=lines[ce]
me.line,me.t,me.dir=ce,eb,bV
me.lineLen=math.max(1,math.sqrt((n[4]-n[1])^2+(n[5]-n[2])^2+(n[6]-n[3])^2))
me.travel=J(ab(n[6]-n[3],n[4]-n[1])+(bV<0 and 0x8000 or 0))
s=n
else
O(m,"grind_end",{kind=me.grindKind,frames=me.grindFrames})
m.pos.x,m.pos.y,m.pos.z=du,dv+1,dw
m.forwardVel=me.grindSpeed
m.faceAngle.y=me.travel
set_mario_action(m,board.GROUND,G(0,N,has(m.actionArg,N)))
X(m,8,nil)
me.speedAir=me.grindSpeed
local bW=board.take("B")
if bW~=nil then board.start_flip(m,bW)end
return true
end
end
local t=math.max(0,math.min(1,me.t))
m.pos.x=s[1]+(s[4]-s[1])*t
m.pos.y=s[2]+(s[5]-s[2])*t
m.pos.z=s[3]+(s[6]-s[3])*t
local aH=me.snap
if aH~=nil and aH.f>0 then
aH.f=aH.f-1
local k=aH.f/P.SNAP_LERP
m.pos.x,m.pos.y,m.pos.z=m.pos.x+aH.x*k,m.pos.y+aH.y*k,m.pos.z+aH.z*k
end
m.faceAngle.y=me.travel
m.vel.x=me.grindSpeed*ae(me.travel)
m.vel.z=me.grindSpeed*ag(me.travel)
m.vel.y=0
m.forwardVel=me.grindSpeed
O(m,"grind_tick",{kind=me.grindKind,frames=me.grindFrames,dist=me.grindStep or 0})
return false
end
function board.joined(lines,from,x,y,z,yaw)
local best,cX,bX,ba=nil,nil,nil,nil
for i=1,#lines do
if i~=from then
local s=lines[i]
for e=0,1 do
local fW,fX,fY=e==0 and s[1]or s[4],e==0 and s[2]or s[5],e==0 and s[3]or s[6]
local d=math.abs(fW-x)+math.abs(fX-y)+math.abs(fY-z)
if d<=P.JOIN then
local dir=e==0 and 1 or-1
local dA=ab(s[6]-s[3],s[4]-s[1])
local cf=J(dA+(dir<0 and 0x8000 or 0)-yaw)
if math.abs(cf)<0x3000 and(ba==nil or math.abs(cf)<ba)then
best,cX,bX,ba=i,e==0 and 0 or 1,dir,math.abs(cf)
end
end
end
end
end
return best,cX,bX
end
local function bi(m)
if m==nil then return false end
if m.playerIndex==0 then
board.record(m)
if bL(m)then return false end
else
m.actionTimer=(m.actionTimer or 0)+1
end
board.look_grind(m)
return false
end
board.act_grind=bi
function board.bail(m,why)
me.manual,me.charging,me.charge=false,false,0
me.flip,me.grab,me.special,me.bailCut=0,0,0,0
m.faceAngle.x,m.faceAngle.z=0,0
board.still(m)
local v=math.max(m.forwardVel or 0,me.speedAir or 0,me.grindSpeed or 0)
me.bailSpeed=v
me.sinceBail=0
set_mario_action(m,board.BAIL,0)
m.actionState=math.min(255,math.floor(v))
m.vel.y=math.max(m.vel.y or 0,14)
O(m,"bail",{why=why})
end
local function bA(m)
if m==nil then return false end
m.actionTimer=(m.actionTimer or 0)+1
if m.playerIndex==0 then
board.record(m)
if b5(m)then return false end
if(board.take("A",0)or board.take("B",0))and(me.bailCut or 0)<P.BAIL_FRAMES-P.BAIL_MIN then
me.bailCut=(me.bailCut or 0)+P.BAIL_MASH
m.actionTimer=m.actionTimer+P.BAIL_MASH
end
local v=math.max(0,(m.forwardVel or 0)-1.2)
m.forwardVel=v
m.vel.x,m.vel.z=v*ae(m.faceAngle.y),v*ag(m.faceAngle.y)
local step=perform_air_step(m,0)
if step==AIR_STEP_LANDED then
m.vel.y=0
end
if m.actionTimer>=P.BAIL_FRAMES and m.pos.y<=(m.floorHeight or m.pos.y)+4 then
m.forwardVel=P.REMOUNT_SPEED
set_mario_action(m,board.GROUND,0)
m.actionState=0
me.buf={}
O(m,"remount",{})
return false
end
end
board.wear(m,"of_sk_bail",m.actionTimer)
return false
end
board.act_bail=bA
function board.mount(m,speed)
if m==nil or board.GROUND==nil then return false end
local keep=me.safeList
board.forget_me()
me.safeList=keep
if me.safeList==nil and m.floor~=nil and not cP(m)then
me.safeList={{x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y or 0}}
me.safe=me.safeList[1]
end
m.forwardVel=speed or 0
set_mario_action(m,board.GROUND,0)
m.actionState=0
return true
end
if board.GROUND~=nil and board.AIR~=nil and board.GRIND~=nil and board.BAIL~=nil then
at_load("hook_mario_action",board.GROUND,{every_frame=a3})
at_load("hook_mario_action",board.AIR,{every_frame=bS})
at_load("hook_mario_action",board.GRIND,{every_frame=bi})
at_load("hook_mario_action",board.BAIL,{every_frame=bA})
end
board.seats=board.seats or{}
local function dB(m)
local i=m.playerIndex or 0
local s=board.seats[i]
if s==nil then
s={clip=nil,frame=0}
board.seats[i]=s
end
return s
end
board.seat=dB
function board.rows(cY,yaw,dC)
local dD,ec=ae(cY),ag(cY)
local dE,dF=ae(yaw),ag(yaw)
local sz,dG=ae(dC),ag(dC)
return{dF*dG+dD*dE*sz,ec*sz,-dE*dG+dD*dF*sz},
{-dF*sz+dD*dE*dG,ec*dG,dE*sz+dD*dF*dG},
{ec*dE,-dD,ec*dF}
end
local rows=board.rows
function board.to_world(r1,r2,r3,x,y,z)
return x*r1[1]+y*r2[1]+z*r3[1],x*r1[2]+y*r2[2]+z*r3[2],x*r1[3]+y*r2[3]+z*r3[3]
end
function board.floor_tilt(floor,yaw)
if floor==nil or floor.normal==nil then return 0,0 end
local fu,fv,fw=floor.normal.x or 0,floor.normal.y or 1,floor.normal.z or 0
local f=fu*ae(yaw)+fw*ag(yaw)
local r=fu*ag(yaw)-fw*ae(yaw)
local ed=math.floor(math.atan(f,fv)*0x8000/math.pi+0.5)
local eR=math.floor(math.atan(-r,fv)*0x8000/math.pi+0.5)
return ed,eR
end
function board.drawn_yaw(m)
local yaw=m.faceAngle.y or 0
if m.action~=board.AIR and has(m.actionArg,N)then yaw=yaw+0x8000 end
return J(yaw)
end
local function aW(m,cD,cZ,dH,yaw)
local bB=m.marioObj~=nil and m.marioObj.header.gfx or nil
if bB==nil then return end
local _,eS=rows(cZ or 0,yaw,dH or 0)
bB.pos.x=m.pos.x+eS[1]*cD
bB.pos.y=m.pos.y+eS[2]*cD
bB.pos.z=m.pos.z+eS[3]*cD
bB.angle.x,bB.angle.y,bB.angle.z=cZ or 0,yaw,dH or 0
end
board.stand_on=aW
local function cg(m)
local s=board.seat(m)
local yaw=m.faceAngle.y or 0
local turn=s.prevYaw~=nil and J(yaw-s.prevYaw)or 0
s.prevYaw=yaw
if math.abs(turn)>0x1800 then turn=0 end
local want=math.max(-1,math.min(1,-turn/0x380))
s.lean=(s.lean or 0)*0.75+want*0.25
if math.abs(s.lean)<0.18 then return nil end
return math.floor(2+s.lean*2+0.5)
end
function board.vehicle_pose(m,bb)
local yaw=board.drawn_yaw(m)
if m.action~=board.AIR then
local ch,cE=0,0
if m.floor~=nil then ch,cE=board.floor_tilt(m.floor,yaw)end
local _,eT=rows(ch,yaw,cE)
return ch,yaw,cE,m.pos.x+eT[1]*bb,m.pos.y+eT[2]*bb,m.pos.z+eT[3]*bb
end
local bp,ci=board.air_angles(m)
yaw=board.air_yaw or yaw
local arg=m.actionArg or 0
local dI=board.flip_of(arg)
if dI~=0 then
local dJ=(m.actionState or 0)%256
local tp,ty,tr=board.flip_turn(dI,((m.actionTimer or 0)-dJ)%256,arg)
bp,yaw,ci=J(bp+tp),J(yaw+ty),J(ci+tr)
end
local _,eU=rows(bp,yaw,ci)
local c_=board.FLIP_MIDDLE
return bp,yaw,ci,m.pos.x+eU[1]*(bb-c_),m.pos.y+c_+eU[2]*(bb-c_),
m.pos.z+eU[3]*(bb-c_)
end
function board.look_vehicle(m,eq)
local bC=m.marioObj~=nil and m.marioObj.header.gfx or nil
if bC==nil then return end
local eV=eq=="cart"and 24 or 0
local ee,yaw,eW,x,y,z=board.vehicle_pose(m,eV)
bC.pos.x,bC.pos.y,bC.pos.z=x,y,z
bC.angle.x,bC.angle.y,bC.angle.z=ee,yaw,eW
local t=m.actionTimer or 0
if m.playerIndex==0 and m.action~=board.AIR then m.actionTimer=t+1 end
local speed=math.abs(m.forwardVel or 0)
if eq=="cart"then
board.wear(m,"of_td_ride",math.floor(t*(0.5+speed/60)))
elseif speed>3 then
board.wear(m,"of_wc_fwd",t%24)
else
board.wear(m,"of_wc_sit",t%60)
end
end
function board.look_ground(m)
local er=board.vehicle_of(m)
if er~=nil then return board.look_vehicle(m,er)end
local arg=m.actionArg or 0
local yaw=board.drawn_yaw(m)
local ef,eX=board.floor_tilt(m.floor,yaw)
aW(m,board.DECK_TOP,ef,eX,yaw)
local t=m.actionTimer or 0
if m.playerIndex==0 then m.actionTimer=t+1 end
local dK=cg(m)
if has(arg,ad)then
board.wear(m,"of_sk_manual",t)
elseif has(arg,U)then
board.wear(m,"of_sk_nosemanual",t)
elseif has(arg,aT)then
board.wear(m,"of_sk_crouch",math.floor(board.charge_share_of(m)*9))
elseif has(arg,aF)then
board.wear(m,"of_sk_land",math.min(4,m.actionState or 0))
elseif has(arg,aJ)and t<P.ABSORB then
local eY=t<4 and t/4 or 1-(t-4)/(P.ABSORB-4)
board.wear(m,"of_sk_crouch",math.floor(9*eY+0.5))
elseif has(arg,a_)and(m.actionState or 0)>0 then
board.wear(m,"of_sk_push",((m.actionState or 1)-1+P.PUSH_SHOW)%P.PUSH_CYCLE)
elseif has(arg,aE)and t<18 then
board.wear(m,"of_sk_sketchy",t)
elseif t<9 and m.prevAction==board.AIR then
board.wear(m,"of_sk_land",t)
elseif has(arg,ao)then
board.wear(m,"of_sk_brake",t)
elseif dK~=nil and board.wear(m,"of_sk_lean",dK)then
elseif not board.wear(m,"of_sk_stance",t)then
set_character_animation(m,CHAR_ANIM_RIDING_SHELL)
end
end
function board.charge_share_of(m)
if m.playerIndex==0 then return board.charge_share()end
return 0.6
end
function board.look_air(m)
local es=board.vehicle_of(m)
if es~=nil then return board.look_vehicle(m,es)end
local arg=m.actionArg or 0
local t=m.actionTimer or 0
local st=m.actionState or 0
local dL=board.flip_of(arg)
local cF=board.grab_of(arg)
local bY=has(arg,ak)
local dM=st%256
local dN=math.floor(st/256)%256
local name,frame="of_sk_ollie",t
if cF~=0 then
local row=bY and board.SPECIALS[cF]or board.GRABS[cF]
name=row~=nil and row.clip or"of_sk_indy"
frame=(t-dN)%256
local eg=m.controller~=nil and((m.controller.buttonDown or 0)&Z_TRIG)~=0
local dO=board.HOLD[name]or 8
if not bY and eg and frame>dO then frame=dO end
elseif dL~=0 then
local f=board.FLIPS[dL]
name=(f~=nil and f.roll==0 and f.pitch==0)and"of_sk_shove"or"of_sk_flip"
frame=(t-dM)%256
end
if not board.wear(m,name,frame)then
set_character_animation(m,CHAR_ANIM_JUMP_RIDING_SHELL)
end
local bD=m.marioObj~=nil and m.marioObj.header.gfx or nil
if bD~=nil then
local c0,dP=board.air_angles(m)
local yaw=board.air_yaw
local _,eZ=rows(c0,yaw,dP)
local c1=board.FLIP_MIDDLE
bD.pos.x=m.pos.x+eZ[1]*(board.DECK_TOP-c1)
bD.pos.y=m.pos.y+c1+eZ[2]*(board.DECK_TOP-c1)
bD.pos.z=m.pos.z+eZ[3]*(board.DECK_TOP-c1)
bD.angle.x,bD.angle.y,bD.angle.z=c0,yaw,dP
end
end
function board.air_angles(m)
local a7,yaw,bE=m.faceAngle.x or 0,m.faceAngle.y or 0,m.faceAngle.z or 0
local eh=m.angleVel
if m.playerIndex~=0 and eh~=nil then
local s=dB(m)
if s.fx==a7 and s.fy==yaw and s.fz==bE then
s.k=math.min(4,(s.k or 0)+1)
else
s.k,s.fx,s.fy,s.fz=0,a7,yaw,bE
end
local k=s.k
a7,yaw,bE=board.ahead(a7,eh.x,k),J(yaw+eh.y*k),board.ahead(bE,eh.z,k)
end
board.air_yaw=yaw
return a7,bE
end
function board.ahead(a,w,k)
local b=a+w*k
if(a<0 and b>0 and w>0)or(a>0 and b<0 and w<0)then return 0 end
return J(b)
end
board.FLIP_MIDDLE=40
board.HOLD={of_sk_indy=7,of_sk_melon=7,of_sk_tail=8,of_sk_nose=8,of_sk_method=9,
of_sk_stalefish=8}
function board.look_grind(m)
local et=board.vehicle_of(m)
if et~=nil then return board.look_vehicle(m,et)end
local arg=m.actionArg or 0
local kind=board.grind_of(arg)
local g=board.GRINDS[kind]or board.GRINDS[1]
local turn=math.floor((g.turn or 0)*0x10000/360)
local yaw=J(board.drawn_yaw(m)+turn)
local fx=((m.actionState or 128)-128)/100
aW(m,g.drop,0,math.floor(fx*0x0C00),yaw)
if not board.wear(m,g.clip,m.actionTimer or 0)then
board.wear(m,"of_sk_5050",m.actionTimer or 0)
end
end
board.tokens=board.tokens or{}
board.deckOf=board.deckOf or{}
local aI={}
board.VEHICLES={wheelchair="of_wc_full_geo",cart="of_td_cartfull_geo"}
board.vehicle=board.vehicle or"board"
function board.vehicle_of(m)
local v=board.vehicle
if v==nil or board.VEHICLES[v]==nil then return nil end
return v
end
local function bF(e_)
local key=e_ or"red"
if aI[key]==nil then
local name=board.VEHICLES[key]or("of_sk_board_"..key.."_geo")
aI[key]=R.optional("smlua_model_util_get_id",nil,name)or false
end
return aI[key]or nil
end
board.model_of=bF
function board.deck_for(index)
local dQ=bf("board_deck",index)
if type(dQ)=="string"then return dQ end
local fz=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
local gi=fz~=nil and fz.globalIndex or index
return board.DECKS[(gi%#board.DECKS)+1]
end
local function aX()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return""end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)..":"..tostring(np.currActNum)
end
board.room_now=aX
local function aD(o)
local dR=R.owns
if dR~=nil then return dR(o)end
return R.alive(o)
end
local function ct(index,cG)
local here=aX()
if board.tokenRoom~=here then
board.tokens,board.deckOf={},{}
board.tokenRoom=here
end
local o=board.tokens[index]
if o~=nil and aD(o)and board.deckOf[index]==cG then return o end
if o~=nil and aD(o)then R.optional("obj_mark_for_deletion",nil,o)end
local model=bF(cG)
if model==nil then return nil end
local m=gMarioStates[index]
o=dW().spawn_non_sync(id_bhvStaticObject,model,
m.pos.x,m.pos.y,m.pos.z,nil)
if o==nil then return nil end
R.optional("obj_scale",nil,o,board.MODEL_SCALE)
board.tokens[index]=o
board.deckOf[index]=cG
return o
end
function board.drop_token(index)
local o=board.tokens[index]
if o~=nil and aD(o)and board.tokenRoom==aX()then
R.optional("obj_mark_for_deletion",nil,o)
end
board.tokens[index]=nil
board.deckOf[index]=nil
end
function board.drop_all()
for index in pairs(board.tokens)do board.drop_token(index)end
end
local function put(o,x,y,z,cj,yaw,cH)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cj,yaw,cH
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=cj,yaw,cH
local bG=o.header~=nil and o.header.gfx or nil
if bG~=nil then
bG.pos.x,bG.pos.y,bG.pos.z=x,y,z
bG.angle.x,bG.angle.y,bG.angle.z=cj,yaw,cH
end
end
board.put=put
function board.flip_turn(id,frames,arg)
local f=board.FLIPS[id]
if f==nil then return 0,0,0 end
local p=board.flip_progress(id,frames,arg)
local n=board.flip_times(arg)
local e=(1-(1-p)*(1-p))*n
return math.floor(f.pitch*0x10000*e),math.floor(f.yaw*0x10000*e),math.floor(f.roll*0x10000*e)
end
local dS=0x10000/360
board.REPLAY_NAME={}
for s0=0,(MAX_PLAYERS or 16)-1 do board.REPLAY_NAME[s0]="deck:"..s0 end
function board.place(m)
local index=m.playerIndex or 0
if not board.riding(m)then
board.drop_token(index)
return false
end
local c2=board.vehicle_of(m)
local o=ct(index,c2 or board.deck_for(index))
if o==nil then return false end
if c2~=nil then
local bH=m.marioObj~=nil and m.marioObj.header.gfx or nil
local bq,yaw,ck,x,y,z
if bH~=nil and m.action==board.AIR then
bq,yaw,ck=bH.angle.x or 0,bH.angle.y or 0,bH.angle.z or 0
local cI=c2=="cart"and 24 or 0
local _,e0=rows(bq,yaw,ck)
x,y,z=bH.pos.x-e0[1]*cI,bH.pos.y-e0[2]*cI,bH.pos.z-e0[3]*cI
else
bq,yaw,ck,x,y,z=board.vehicle_pose(m,0)
end
put(o,x,y,z,bq,yaw,ck)
local wide,k=1,board.MODEL_SCALE
local FR=bZ()
if c2=="wheelchair"and FR~=nil then
if FR.WC~=nil and type(FR.WC.k)=="number"then k=FR.WC.k end
if FR.WC_WIDE~=nil then
local fB=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
wide=FR.WC_WIDE[fB~=nil and math.floor(tonumber(fB.overrideModelIndex)or 0)or 0]or 1
end
end
local g=o.header~=nil and o.header.gfx or nil
if g~=nil then g.scale.x,g.scale.y,g.scale.z=k*wide,k,k end
return true
end
if R.asks(cl(),"ride")then cl().ride(board.REPLAY_NAME[index],o)end
local bI=m.marioObj~=nil and m.marioObj.header.gfx or nil
if bI==nil then return false end
local arg=m.actionArg or 0
local gp,gy,gr=bI.angle.x or 0,bI.angle.y or 0,bI.angle.z or 0
if m.action==board.BAIL then
local t=m.actionTimer or 0
local v0=(m.actionState or 0)
local yaw=m.faceAngle.y or 0
local run=v0*math.min(t,16)*0.6-math.max(0,t-24)*v0*0.35
run=math.max(0,run)
local x=m.pos.x+run*ae(yaw)
local z=m.pos.z+run*ag(yaw)
local e1=R.optional("find_floor_height",nil,x,m.pos.y+200,z)
local y=(type(e1)=="number"and e1>-10000)and e1 or m.pos.y
put(o,x,y+board.DECK_TOP,z,0,J(yaw+t*0x500),t<16 and 0x8000 or 0)
return true
end
local fZ,by,f_,f0,f1=board.track_of(m)
local f2,f3,f4=rows(gp,gy,gr)
local f5,wy,f6=board.to_world(f2,f3,f4,fZ,by,f_)
local p,y,r=gp-math.floor(f0*dS),gy,gr+math.floor(f1*dS)
if m.action==board.AIR then
local dT=board.flip_of(arg)
if dT~=0 then
local dU=(m.actionState or 0)%256
local f7,f8,f9=board.flip_turn(dT,((m.actionTimer or 0)-dU)%256,arg)
p,y,r=p+f7,y+f8,r+f9
end
elseif m.action==board.GRIND then
local g=board.GRINDS[board.grind_of(arg)]or board.GRINDS[1]
p=p-math.floor((g.pitch or 0)*dS)
end
put(o,bI.pos.x+f5,bI.pos.y+wy,bI.pos.z+f6,J(p),J(y),J(r))
return true
end
function board.place_all()
for index=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[index]
local fC=gNetworkPlayers[index]
local drawn=b_(index)
if m~=nil and fC~=nil and fC.connected and drawn then
board.place(m)
elseif board.tokens[index]~=nil then
board.drop_token(index)
end
end
end
board.FREE_REACH=110
board.FREE_ABOVE={-10,170}
board.FREE_EXIT_SPEED=12
board.FREE_REENTER=40
board.FREE_HOP=18
board.FREE_TAG_UNIT=0x4000000
local cJ=63
function board.free_tag_of(dV)return((tonumber(dV)or 0)%cJ)+1 end
function board.tag_of_arg(arg)return math.floor((arg or 0)/board.FREE_TAG_UNIT)%64 end
local function aY(arg,tag)
local base=(arg or 0)%board.FREE_TAG_UNIT
return base+(tag or 0)*board.FREE_TAG_UNIT
end
board.with_tag=aY
local function bM(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oGraphYOffset=board.DECK_TOP
local fD=bK(o.oPosX,o.oPosY,o.oPosZ)
if fD~=nil then o.oPosY=fD end
o.oFlags=R.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
end
local function bN(o)
if o==nil then return end
R.optional("obj_scale",nil,o,board.MODEL_SCALE)
local bd=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if bd==nil then return end
local hidden=GRAPH_RENDER_INVISIBLE or 16
local under=board.free_rider_of(o)~=nil
local bJ=R.has_flag(bd.flags or 0,hidden)
if under and not bJ then bd.flags=(bd.flags or 0)+hidden end
if not under and bJ then bd.flags=bd.flags-hidden end
end
board.FREE_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,bM,bN,"of skateboard")
local free=nil
board.freeLeftAt=nil
function board.free_state()return free end
function board.free_rider_of(o)
if o==nil then return nil end
if free~=nil and free.o==o then return 0 end
local tag=board.free_tag_of(bk(o))
for i=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local fE=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and fE~=nil and fE.connected and(board.on_board(m)or m.action==board.BAIL)
and board.tag_of_arg(m.actionArg)==tag then
return i
end
end
return nil
end
function board.free_any()
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local fF=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if m~=nil and fF~=nil and fF.connected and(board.on_board(m)or m.action==board.BAIL)
and board.tag_of_arg(m.actionArg)~=0 then
return true
end
end
return false
end
function board.free_anchors()
local out={}
if board.FREE_BHV==nil then return out end
local o=R.optional("obj_get_first_with_behavior_id",nil,board.FREE_BHV)
local guard=0
while o~=nil and guard<64 do
guard=guard+1
out[#out+1]=o
o=R.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return out
end
function board.board_door(m)
if free~=nil or m==nil or m.playerIndex~=0 or board.GROUND==nil then return nil end
if br()or board.on_board(m)then return nil end
local now=get_global_timer~=nil and get_global_timer()or 0
if board.freeLeftAt~=nil and now-board.freeLeftAt<board.FREE_REENTER then return nil end
local o=board.free_door_of(m)
if o==nil then return nil end
return{o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ}
end
function board.free_board(m,o)
if o==nil or m==nil then return false end
free={o=o,id=bk(o),tag=board.free_tag_of(bk(o))}
m.pos.x,m.pos.z=o.oPosX,o.oPosZ
m.faceAngle.y=o.oFaceAngleYaw or m.faceAngle.y
board.mount(m,0)
m.actionArg=aY(m.actionArg,free.tag)
return true
end
function board.free_try_enter(m)
return R.asks(cK(),"frame")and cK().frame(m)or false
end
board.FREE_DOOR={reach=200,lo=-80,hi=160}
function board.free_door_of(m)
local list={}
for _,o in ipairs(board.free_anchors())do
list[#list+1]={o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ}
end
local a=cm(m,list,board.FREE_DOOR.reach,board.FREE_DOOR.lo,board.FREE_DOOR.hi,
function(e)return board.free_rider_of(e.o)==nil end)
return a~=nil and a.o or nil
end
function board.use_label(m)
if free~=nil or board.on_board(m)then return nil end
local o=board.free_door_of(m)
if o==nil then return nil end
return{x=o.oPosX,y=o.oPosY,z=o.oPosZ,up=140,word="Ride"}
end
function board.ride_label(m)
if free==nil or m==nil then return nil end
return{word="Get off",glyph="use"}
end
function board.free_exit(m,why)
if free==nil then return false end
local o=free.o
free=nil
if m==nil then return true end
local yaw=m.faceAngle.y or 0
if why~="lost"and o~=nil and R.alive(o)then
local e2=R.optional("find_floor_height",nil,m.pos.x,m.pos.y+80,m.pos.z)
local y=(type(e2)=="number"and e2>-10000)and e2 or m.pos.y
ev(o,m.pos.x,y,m.pos.z,yaw,"skateboard")
end
if board.on_board(m)or m.action==board.BAIL then
board.forget_me()
board.still(m)
if R.asks(av(),"let_go")then av().let_go(m)end
m.faceAngle.x,m.faceAngle.z=0,0
m.actionArg=0
if why=="x"then
m.faceAngle.y=(yaw+0x4000)%0x10000
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)
m.vel.y=36
m.forwardVel=board.FREE_HOP
else
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)
end
end
board.freeLeftAt=get_global_timer~=nil and get_global_timer()or 0
board.drop_token(0)
return true
end
function board.free_frame(m)
if m==nil or m.playerIndex~=0 then return false end
if free==nil then return board.free_try_enter(m)end
if br()then return board.free_exit(m,"round")end
if not R.alive(free.o)or bk(free.o)~=free.id then
return board.free_exit(m,"lost")
end
if not board.on_board(m)and m.action~=board.BAIL then
return board.free_exit(m,"knocked")
end
local eu=m.controller
if eu~=nil and R.has_flag(eu.buttonPressed or 0,Y_BUTTON or 0x0080)
and(m.action==board.GROUND or m.action==board.AIR)then
return board.free_exit(m,"x")
end
return false
end
function board.free_stamp(m)
if free==nil or m==nil or m.playerIndex~=0 then return end
if board.on_board(m)or m.action==board.BAIL then
m.actionArg=aY(m.actionArg,free.tag)
end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)board.free_frame(m)end,OF.LOCAL_MARIO)
function board.place_frame(m)
if m==nil or m.playerIndex~=0 or board.place_all==nil then return end
if board.lentTo~=nil then return end
local DH=OF.gm_downhill
if not(OF.util.asks(DH,"live")and DH.live())then
if OF.util.asks(board,"free_any")and board.free_any()then
board.place_all()
return
end
local tokens=board.tokens
if tokens~=nil and next(tokens)~=nil then board.drop_all()end
return
end
board.place_all()
if OF.util.asks(OF.skatesfx,"frame_all")then OF.skatesfx.frame_all()end
end
hook_event(HOOK_MARIO_UPDATE,function(m)
board.free_stamp(m)
board.place_frame(m)
end,OF.LOCAL_MARIO)
hook_event(HOOK_ON_LEVEL_INIT,function()
if free~=nil then
free=nil
local m=gMarioStates[0]
if m~=nil and(board.on_board(m)or m.action==board.BAIL)then
m.actionArg=0
set_mario_action(m,ACT_IDLE or ACT_FREEFALL,0)
end
end
end)
function board.ready()
return board.GROUND~=nil and board.AIR~=nil and board.GRIND~=nil and board.BAIL~=nil
and type(board.place_all)=="function"
end
