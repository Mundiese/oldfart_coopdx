OF=OF or{}
OF.rides=OF.rides or{}
local G=OF.rides
local function R(index)
local a4=OF.groups
if a4==nil or type(a4.affects)~="function"then return false end
return not a4.affects(index or 0)
end
G.in_round=R
function G.y_now(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
if not OF.util.has_flag(m.controller.buttonPressed or 0,Y_BUTTON or 0x0080)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
if OF.forge~=nil and OF.forge.open==true then return false end
if OF.util.asks(OF.machines,"playing")and OF.machines.playing()then return false end
if OF.util.menu_has_screen~=nil and OF.util.menu_has_screen()then return false end
return not R(0)
end
function G.y_take(m)
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
end
local function ae()
local F=OF.forgeplay
return F~=nil and type(F.y_now)=="function"and F.y_now or G.y_now
end
local function ag(m)
local F=OF.forgeplay
return not(F~=nil and type(F.label_ok)=="function"and not F.label_ok(m))
end
local function ad()return OF.util.optional("get_global_timer",0)end
G.ROWS=G.ROWS or{}
G.queue=G.queue or{}
local function asks(t,name)return t~=nil and type(t[name])=="function"end
function G.register(row)
if type(row)~="table"or type(row.key)~="string"then return nil end
for _,r in ipairs(G.ROWS)do
if r.key==row.key then
for k,v in pairs(row)do r[k]=v end
return r
end
end
local r={}
for k,v in pairs(row)do r[k]=v end
G.ROWS[#G.ROWS+1]=r
return r
end
function G.row(key)
for _,r in ipairs(G.ROWS)do
if r.key==key then return r end
end
return nil
end
function G.drain()
local q=G.queue
while#q>0 do G.register(table.remove(q,1))end
end
function G.door_in(m,list,ai,a5,hi,free)
if m==nil or m.pos==nil or list==nil then return nil end
local best,bd=nil,ai*ai
for _,a in ipairs(list)do
local x,y,z=a.x,a.y,a.z
if x~=nil then
local up=m.pos.y-y
local d=(m.pos.x-x)^2+(m.pos.z-z)^2
if d<=bd and up>=a5 and up<=hi and(free==nil or free(a))then best,bd=a,d end
end
end
return best
end
G.TAG_UNIT=0x4000000
G.TAG_SPAN=63
function G.tag_of(al)return((math.floor(tonumber(al)or 0))%G.TAG_SPAN)+1 end
function G.tag_of_arg(arg)return math.floor((tonumber(arg)or 0)/G.TAG_UNIT)%64 end
function G.with_tag(arg,tag)
local base=math.floor(tonumber(arg)or 0)%G.TAG_UNIT
return base+(tag or 0)*G.TAG_UNIT
end
function G.of(m)
m=m or gMarioStates[0]
if m==nil or m.playerIndex~=0 then return nil end
for _,r in ipairs(G.ROWS)do
if type(r.riding)=="function"then
local ok,on=pcall(r.riding,m)
if ok and on then return r end
end
end
return nil
end
function G.leave(m,why)
local r=G.of(m)
if r==nil or type(r.exit)~="function"then return false end
r.exit(m,why or"x")
return true
end
function G.nearest(m)
if m==nil or m.pos==nil then return nil,nil end
G.drain()
local best,am,aJ=nil,nil,math.huge
for _,r in ipairs(G.ROWS)do
if type(r.door)=="function"and type(r.enter)=="function"then
local ok,a=pcall(r.door,m)
if ok and type(a)=="table"and a.x~=nil and a.z~=nil then
local d=(m.pos.x-a.x)^2+(m.pos.z-a.z)^2
if d<aJ then best,am,aJ=r,a,d end
end
end
end
return best,am
end
G.lastBoard=nil
function G.frame(m)
if m==nil or m.playerIndex~=0 then return false end
if not ae()(m)then return false end
if G.of(m)~=nil then return false end
local r,aG=G.nearest(m)
if r==nil then return false end
G.y_take(m)
local on=r.enter(m,aG)~=false
G.lastBoard={key=r.key,on=on,at=ad()}
return on
end
function G.use_label(m)
if not ag(m)then return nil end
local r,a=G.nearest(m)
if r==nil or r.label==false then return nil end
local word=a.word or r.word or"Get in"
if type(word)=="function"then word=word(a)end
return{x=a.x,y=a.y,z=a.z,up=a.up or r.up or 200,word=word,glyph="use",key=r.key}
end
function G.ride_label(m)
if m==nil or R(0)then return nil end
local r=G.of(m)
if r==nil then
for _,row in ipairs(G.ROWS)do
if type(row.ride_label)=="function"and type(row.riding)~="function"then
local ok,l=pcall(row.ride_label,m)
if ok and l~=nil then return l end
end
end
return nil
end
if type(r.ride_label)=="function"then
local ok,l=pcall(r.ride_label,m)
if ok then return l end
return nil
end
return{word="Get off",glyph="use"}
end
G.SMOOTH={
fly={delayMin=2,delayMax=4,reach=12,ease=0.8,snap=300,stream=true},
ground={delayMin=2,delayMax=4,reach=10,ease=0.75,snap=300},
}
G.SMOOTH_ACTS=G.SMOOTH_ACTS or{}
G.SMOOTH_SENTINEL=-1000000
G.smoothSeats=G.smoothSeats or{}
local smooth={}
local U=32768/math.pi
function smooth.wrap(a)return(a+math.pi)%(2*math.pi)-math.pi end
function smooth.q_mul(a,b)
return{a[4]*b[1]+a[1]*b[4]+a[2]*b[3]-a[3]*b[2],
a[4]*b[2]-a[1]*b[3]+a[2]*b[4]+a[3]*b[1],
a[4]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[4],
a[4]*b[4]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3]}
end
function smooth.q_of(px,py,pz)
local p,y,r=px/U*0.5,py/U*0.5,pz/U*0.5
local qy,qx,qz={0,math.sin(y),0,math.cos(y)},{math.sin(p),0,0,math.cos(p)},
{0,0,math.sin(r),math.cos(r)}
return smooth.q_mul(smooth.q_mul(qy,qx),qz)
end
function smooth.euler_of(q,rp,ry,rr)
local x,y,z,w=q[1],q[2],q[3],q[4]
local s=math.max(-1,math.min(1,-2*(y*z-w*x)))
local p=math.asin(s)
local yaw=math.atan(2*(x*z+w*y),1-2*(x*x+y*y))
local ah=math.atan(2*(x*y+w*z),1-2*(x*x+z*z))
local p2,y2,r2=smooth.wrap(math.pi-p),smooth.wrap(yaw+math.pi),smooth.wrap(ah+math.pi)
local function aA(a,b,c)
return math.abs(smooth.wrap(a-rp))+math.abs(smooth.wrap(b-ry))+math.abs(smooth.wrap(c-rr))
end
if aA(p2,y2,r2)<aA(p,yaw,ah)then return p2,y2,r2 end
return p,yaw,ah
end
function smooth.slerp(a,b,t)
local d=a[1]*b[1]+a[2]*b[2]+a[3]*b[3]+a[4]*b[4]
local sb=1
if d<0 then d,sb=-d,-1 end
local ka,kb
if d>0.9995 then
ka,kb=1-t,t
else
local th=math.acos(d)
local sn=math.sin(th)
ka,kb=math.sin((1-t)*th)/sn,math.sin(t*th)/sn
end
local q={a[1]*ka+b[1]*kb*sb,a[2]*ka+b[2]*kb*sb,a[3]*ka+b[3]*kb*sb,
a[4]*ka+b[4]*kb*sb}
local n=math.sqrt(q[1]*q[1]+q[2]*q[2]+q[3]*q[3]+q[4]*q[4])
return{q[1]/n,q[2]/n,q[3]/n,q[4]/n}
end
local function aH(q)return{-q[1],-q[2],-q[3],q[4]}end
local function X(list,aI)
local t={}
for i,v in ipairs(list)do t[i]=v end
table.sort(t)
if#t==0 then return 0 end
return t[math.max(1,math.min(#t,math.floor(#t*aI+0.5)))]or 0
end
local function ao(list,v,n)
list[#list+1]=v
if#list>n then table.remove(list,1)end
end
function G.smooth_take(S,now,t,x,y,z,aK,aL,aM,ak)
local O=S.snaps
local J=O[#O]
if J~=nil and(t<J.t-300 or t>J.t+300)then
for k in pairs(O)do O[k]=nil end
S.offs,S.gaps,S.rt,J={},{},nil,nil
S.ex,S.ey,S.ez,S.eq=0,0,0,nil
end
if J~=nil and t<=J.t then
for _,s in ipairs(O)do if s.t==t then return false end end
if t<O[1].t then return false end
end
local aN=G.SMOOTH[S.cls]or G.SMOOTH.ground
if J~=nil and t>J.t then
local d=math.sqrt((x-J.x)^2+(y-J.y)^2+(z-J.z)^2)
if d>aN.snap*(t-J.t)then
for k in pairs(O)do O[k]=nil end
S.rt,J=nil,nil
S.ex,S.ey,S.ez,S.eq=0,0,0,nil
end
end
local s={t=t,x=x,y=y,z=z,ax=aK,ay=aL,az=aM,q=smooth.q_of(aK,aL,aM)}
local at=#O+1
while at>1 and O[at-1].t>t do at=at-1 end
table.insert(O,at,s)
while#O>16 do table.remove(O,1)end
if ak~=false then
ao(S.offs,now-t,40)
if J~=nil and t>J.t and t-J.t<=12 then ao(S.gaps,t-J.t,12)end
end
return true
end
function G.smooth_sample(S,rt)
local P,aO=S.snaps,G.SMOOTH[S.cls]or G.SMOOTH.ground
local n=#P
if n==0 then return nil end
local N=P[n]
if n==1 or rt<=P[1].t then
local s=rt<=P[1].t and P[1]or N
return s.x,s.y,s.z,s.q,s
end
if rt>=N.t then
local aa=P[n-1]
local dt=N.t-aa.t
local h=math.min(rt-N.t,aO.reach)
if dt<=0 or dt>20 or h<=0 then return N.x,N.y,N.z,N.q,N end
local vx,vy,vz=(N.x-aa.x)/dt,(N.y-aa.y)/dt,(N.z-aa.z)/dt
local w=smooth.wrap((N.ay-aa.ay)/U)/dt
if w>0.2 then w=0.2 elseif w<-0.2 then w=-0.2 end
local fx,fz
if math.abs(w)<1e-4 then
fx,fz=vx*h,vz*h
else
local aP,cs=math.sin(w*h)/w,(1-math.cos(w*h))/w
fx,fz=vx*aP+vz*cs,-vx*cs+vz*aP
end
local q=smooth.q_mul({0,math.sin(w*h*0.5),0,math.cos(w*h*0.5)},N.q)
return N.x+fx,N.y+vy*h,N.z+fz,q,N
end
local i=n-1
while i>1 and P[i].t>rt do i=i-1 end
local a,b=P[i],P[i+1]
local h=b.t-a.t
local u=(rt-a.t)/h
local a0,b1=P[i-1]or a,P[i+2]or b
local function aB(p0,p1,t0,t1)return t1>t0 and(p1-p0)/(t1-t0)or 0 end
local u2,u3=u*u,u*u*u
local aQ,aR,aS,aT=2*u3-3*u2+1,u3-2*u2+u,-2*u3+3*u2,u3-u2
local function ab(pa,pb,a6,a7)
local ma=aB(a6,pb,a0.t,b.t)
local mb=aB(pa,a7,a.t,b1.t)
return aQ*pa+aR*h*ma+aS*pb+aT*h*mb
end
return ab(a.x,b.x,a0.x,b1.x),ab(a.y,b.y,a0.y,b1.y),ab(a.z,b.z,a0.z,b1.z),
smooth.slerp(a.q,b.q,u),u<0.5 and a or b
end
function G.smooth_clock(S,now)
local aC=G.SMOOTH[S.cls]or G.SMOOTH.ground
if#S.offs==0 then return nil end
local lo=math.huge
for _,v in ipairs(S.offs)do if v<lo then lo=v end end
local aU=X(S.offs,0.9)-lo
local aV=#S.gaps>0 and X(S.gaps,0.9)or 4
local aj=math.max(aC.delayMin,math.min(aC.delayMax,aU+aV-1))
S.delayS=S.delayS==nil and aj or S.delayS+(aj-S.delayS)*0.05
local want=now-lo-S.delayS
if S.rt==nil or math.abs(want-S.rt)>8 then
S.rt=want
else
local d=want-S.rt
if math.abs(d)<0.3 then d=0 end
S.rt=S.rt+1+math.max(-0.04,math.min(0.04,d*0.05))
end
S.delay=S.delayS
return S.rt
end
function G.smooth_seat(i,m,now)
local ap=m~=nil and G.SMOOTH_ACTS[m.action]or nil
local seats=G.smoothSeats
if ap==nil or m.marioObj==nil then
seats[i]=nil
return nil
end
local S=seats[i]
local o=m.marioObj
local t=math.floor(tonumber(o.oTimer)or 0)
o.oTimer=G.SMOOTH_SENTINEL
local p,a=m.pos,m.faceAngle
if S==nil or S.cls~=ap then
S={cls=ap,snaps={},offs={},gaps={},ex=0,ey=0,ez=0}
seats[i]=S
G.smooth_take(S,now,t,p.x,p.y,p.z,a.x,a.y,a.z,false)
S.offs[1]=now-t
return nil
end
local az=G.smooth_clock(S,now)
if t>=0 then
local bx,by,bz,bq=G.smooth_sample(S,az)
if G.smooth_take(S,now,t,p.x,p.y,p.z,a.x,a.y,a.z,true)then
if S.rt==nil then
az=G.smooth_clock(S,now)
elseif bx~=nil then
local x,y,z,q=G.smooth_sample(S,az)
S.ex,S.ey,S.ez=S.ex+bx-x,S.ey+by-y,S.ez+bz-z
S.eq=smooth.q_mul(S.eq or{0,0,0,1},smooth.q_mul(bq,aH(q)))
end
end
end
return G.smooth_out(S,az)
end
function G.smooth_out(S,aW)
local aX=G.SMOOTH[S.cls]or G.SMOOTH.ground
if aW==nil then return nil end
local x,y,z,q,near=G.smooth_sample(S,aW)
if x==nil then return nil end
local k=aX.ease
S.ex,S.ey,S.ez=S.ex*k,S.ey*k,S.ez*k
if S.ex*S.ex+S.ey*S.ey+S.ez*S.ez>2000*2000 then S.ex,S.ey,S.ez=0,0,0 end
if S.eq~=nil then
S.eq=smooth.slerp({0,0,0,1},S.eq,k)
q=smooth.q_mul(S.eq,q)
end
local p,yw,r=smooth.euler_of(q,near.ax/U,near.ay/U,near.az/U)
local function aq(v)return(math.floor(v*U+0.5)+32768)%65536-32768 end
return x+S.ex,y+S.ey,z+S.ez,aq(p),aq(yw),aq(r)
end
function G.smooth_frame(now,live)
local n=0
for i=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and(live==nil or live(i))then
local x,y,z,p,a8,r=G.smooth_seat(i,m,now)
if x~=nil then
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=p,a8,r
n=n+1
end
elseif G.smoothSeats[i]~=nil then
G.smoothSeats[i]=nil
end
end
return n
end
local aD="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local function put(v,n)
local s=""
for _=1,n do
local d=v%64
s=string.sub(aD,d+1,d+1)..s
v=math.floor((v-d)/64)
end
return s
end
local function get(aY,at,n)
local v=0
for k=at,at+n-1 do
local d=string.find(aD,string.sub(aY,k,k),1,true)
if d==nil then return nil end
v=v*64+d-1
end
return v
end
function G.smooth_pack(t,x,y,z,a9,ba,bb)
local function av(v)return math.max(0,math.min(16777215,math.floor(v+0.5)+8388608))end
local function aw(v)return(math.floor(v/16+0.5))%4096 end
return put(math.floor(t)%4096,2)..put(av(x),4)..put(av(y),4)..put(av(z),4)
..put(aw(a9),2)..put(aw(ba),2)..put(aw(bb),2)
end
function G.smooth_unpack(T)
if type(T)~="string"or#T~=20 then return nil end
local t,x,y,z=get(T,1,2),get(T,3,4),get(T,7,4),get(T,11,4)
local aZ,a_,a1=get(T,15,2),get(T,17,2),get(T,19,2)
if t==nil or x==nil or y==nil or z==nil or aZ==nil or a_==nil or a1==nil then return nil end
local function ax(v)return((v*16+32768)%65536)-32768 end
return t,x-8388608,y-8388608,z-8388608,ax(aZ),ax(a_),ax(a1)
end
function G.smooth_hear(i,a2,now)
local S=G.smoothSeats[i]
if S==nil then return false end
local t,x,y,z,bf,bg,bh=G.smooth_unpack(a2)
if t==nil or#S.snaps==0 then return false end
local aE=S.snaps[#S.snaps].t
t=aE+((t-aE+2048)%4096)-2048
return G.smooth_take(S,now,t,x,y,z,bf,bg,bh,true)
end
G.smoothMine=G.smoothMine or{ticks=0,since=0}
function G.smooth_engine_sends(m)
local M,c=G.smoothMine,m.controller
local a3,bp,br=c~=nil and c.buttonDown or 0,c~=nil and c.buttonPressed or 0,c~=nil and c.buttonReleased or 0
local sx,sy=c~=nil and c.stickX or 0,c~=nil and c.stickY or 0
local go=M.ticks>2 or M.action~=m.action or M.bd~=a3 or M.bp~=bp or M.br~=br
or M.pf~=m.particleFlags or math.sqrt((sx-(M.sx or 0))^2+(sy-(M.sy or 0))^2)>5
if not go then
M.ticks=M.ticks+1
return false
end
M.ticks,M.action,M.bd,M.bp,M.br,M.pf,M.sx,M.sy=0,m.action,a3,bp,br,m.particleFlags,sx,sy
return true
end
function G.smooth_mine(m)
local M=G.smoothMine
if m==nil or m.marioObj==nil then return nil end
local engine=G.smooth_engine_sends(m)
local aF=G.SMOOTH[G.SMOOTH_ACTS[m.action]or""]
M.since=engine and 0 or M.since+1
if aF==nil or aF.stream~=true or M.since<2 then return nil end
M.since=0
local a=m.faceAngle
return G.smooth_pack(tonumber(m.marioObj.oTimer)or 0,m.pos.x,m.pos.y,m.pos.z,a.x,a.y,a.z)
end
G.smoothMath=smooth
G.register({key="ball",word="Ride",up=240,
riding=function(m)return asks(OF.ball,"riding")and OF.ball.riding(m)or false end,
exit=function(m)return asks(OF.ball,"get_off")and OF.ball.get_off(m,true)or false end,
door=function(m)return asks(OF.ball,"y_door")and OF.ball.y_door(m)or nil end,
enter=function(m,a)return OF.ball.y_mount(m,a)end,
ride_label=function(m)return asks(OF.ball,"ride_label")and OF.ball.ride_label(m)or nil end})
G.register({key="car",word="Get in",up=200,
riding=function(m)
local ss=OF.turbosoccer
return ss~=nil and type(ss.free_state)=="function"and ss.free_state()~=nil
and ss.ACT_DRIVE~=nil and m.action==ss.ACT_DRIVE
end,
exit=function(m,why)return OF.turbosoccer.free_exit(m,why or"x")end,
door=function(m)return asks(OF.turbosoccer,"board_door")and OF.turbosoccer.board_door(m)or nil end,
enter=function(m,a)return OF.turbosoccer.free_enter(m,a)end,
ride_label=function(m)return asks(OF.turbosoccer,"ride_label")and OF.turbosoccer.ride_label(m)or nil end})
G.register({key="gunship",up=520,
word=function(a)return a.word or"Get in"end,
riding=function(m)
local gs=OF.gunship
return gs~=nil and type(gs.mine)=="function"and gs.mine()~=nil and gs.ACT~=nil and m.action==gs.ACT
end,
exit=function(m,why)return OF.gunship.exit(m,why or"x")end,
door=function(m)return asks(OF.gunship,"board_door")and OF.gunship.board_door(m)or nil end,
enter=function(m,a)return OF.gunship.board(m,a)end,
ride_label=function(m)return asks(OF.gunship,"ride_label")and OF.gunship.ride_label(m)or nil end})
G.register({key="plane",word="Get in",up=220,
riding=function(m)
local sky=OF.sky
return sky~=nil and type(sky.free_state)=="function"and sky.free_state()~=nil
end,
exit=function(m,why)return OF.sky.free_exit(m,why or"x")end,
door=function(m)return asks(OF.sky,"board_door")and OF.sky.board_door(m)or nil end,
enter=function(m,a)return OF.sky.free_enter(m,a)end,
ride_label=function(m)return asks(OF.sky,"ride_label")and OF.sky.ride_label(m)or nil end})
G.register({key="skateboard",word="Ride",up=140,
riding=function(m)
local B=OF.boardride
return B~=nil and type(B.free_state)=="function"and B.free_state()~=nil
end,
exit=function(m,why)return OF.boardride.free_exit(m,why or"x")end,
door=function(m)return asks(OF.boardride,"board_door")and OF.boardride.board_door(m)or nil end,
enter=function(m,a)return OF.boardride.free_board(m,a.o)end,
ride_label=function(m)return asks(OF.boardride,"ride_label")and OF.boardride.ride_label(m)or nil end})
G.register({key="mountgun",label=false,
riding=function(m)
local ay=OF.forgeplay
return ay~=nil and type(ay.gunner)=="function"and ay.gunner()~=nil
end,
exit=function(m,why)return OF.forgeplay.gun_dismount(m,why or"x")end,
door=function(m)return asks(OF.forgeplay,"gun_door")and OF.forgeplay.gun_door(m)or nil end,
enter=function(m,a)return OF.forgeplay.gun_mount(m,a.g)end})
G.register({key="catapult",up=260,
word=function(a)return a.word or"Sit"end,
riding=function(m)
local C=OF.catapult
return C~=nil and type(C.seated)=="function"and C.seated(m)
end,
exit=function(m,why)return OF.catapult.leave(m,why or"x")end,
door=function(m)return asks(OF.catapult,"board_door")and OF.catapult.board_door(m)or nil end,
enter=function(m,a)return OF.catapult.board(m,a)end,
ride_label=function(m)return asks(OF.catapult,"ride_label")and OF.catapult.ride_label(m)or nil end})
G.register({key="tank",word="Get in",up=300,
door=function(m)return asks(OF.tank,"board_door")and OF.tank.board_door(m)or nil end,
enter=function(m,a)return OF.tank.enter(m,a)end,
ride_label=function(m)return asks(OF.tank,"ride_label")and OF.tank.ride_label(m)or nil end})
G.register({key="shell",word="Ride",up=120,
riding=function(m)return asks(OF.shellride,"free_riding")and OF.shellride.free_riding(m)or false end,
exit=function(m,why)return OF.shellride.free_exit(m,why or"x")end,
door=function(m)return asks(OF.shellride,"free_door")and OF.shellride.free_door(m)or nil end,
enter=function(m,a)return OF.shellride.free_enter(m,a)end,
ride_label=function(m)return asks(OF.shellride,"free_ride_label")and OF.shellride.free_ride_label(m)or nil end})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.frame(m)end,
{group="FREE",seat=OF.LOCAL_MARIO})
function G.ready()
return type(G.frame)=="function"and#G.ROWS>=9
end
