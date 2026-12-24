OF=OF or{}
OF.dodgeball=OF.dodgeball or{}
local DB=OF.dodgeball
DB.KEY="dodgeball"
DB.ROLE_FIELD="field"
DB.ROLE_BACK="back"
DB.COURT={line=20,fieldX=1600,endW=40,backX=2240,fieldZ=1300,side=40,
runX=2640,runZ=1700}
DB.BODY=40
DB.MOST=6
DB.KEYS={"ofM_DbA","ofM_DbB"}
DB.PER_KEY=3
DB.RADIUS=34
DB.SEND_EVERY=3
DB.ST={FREE=0,HELD=1,LIVE=2,DEAD=3}
DB.MATERIAL={gravity=1.6,bounce=0.62,roll=0.975,air=0.997,wall=0.6,
touch=1.0,cap=95,buoyancy=0}
DB.THROW={speed=76,lift=9,cone=0.82,reach=4200,chest=90}
DB.REACH=170
DB.GRAB_SURE=150
DB.HIT_R,DB.HIT_H=62,175
DB.HOLD_MOST=10*30
DB.AUTO_SECS=5
function DB.auto_secs()
local LF=OF.levelfix
local n=LF~=nil and tonumber(LF.AUTO_SECS)or nil
if n~=nil and n>0 then DB.AUTO_SECS=n end
return DB.AUTO_SECS
end
DB.HIT_SOUND=SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT
DB.CATCH={from=2,to=14,cool=20}
DB.STRAY=45
DB.HIT_GRACE=12
DB.NO_GRAB_AFTER_HIT=24
DB.PACKET_GRAB,DB.PACKET_THROW="dbgrab","dbthrow"
DB.PACKET_HIT,DB.PACKET_CATCH="dbhit","dbcatch"
DB.CATCH_SLACK=300
local S={balls={},sent=-999,texts={},met={},placed=false,role=nil,
catchAt=-999,catchReady=0,origin=nil,serial=0,bWas=false,hitMe={},
heldAt=nil,autoAt=-999,roles={},smackAt={}}
DB.state=S
local function G()
return OF.util.optional("get_global_timer",0)or 0
end
local function R()
local np=gNetworkPlayers[0]
return np~=nil and np.globalIndex or 0
end
local O={red=1,blue=2}
local az={[1]="red",[2]="blue"}
DB.TEAM_CODE,DB.CODE_TEAM=O,az
function DB.half_sign(side)
return side=="blue"and 1 or-1
end
local X={x=0,y=0,z=0}
function DB.origin()
if S.origin~=nil then return S.origin end
local now=G()
if S.nowhereAt==now then return X end
S.nowhereAt=now
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
if here==nil then return X end
local c=modes.surveyed(here,"dbCentre")
if c==nil then return X end
S.origin={x=c.x or 0,y=c.y or 0,z=c.z or 0,level=here.level,area=here.area or 1}
return S.origin
end
function DB.zone(side,role)
local C,g=DB.COURT,DB.half_sign(side)
local a,b
if role==DB.ROLE_BACK then
a,b=-g*(C.fieldX+C.endW+DB.BODY),-g*(C.runX-DB.BODY)
else
a,b=g*(C.line+DB.BODY),g*(C.fieldX-DB.BODY)
end
if a>b then a,b=b,a end
return a,b,-(C.fieldZ-DB.BODY),C.fieldZ-DB.BODY
end
function DB.inside(side,role,x,z,aa)
local x0,x1,z0,z1=DB.zone(side,role)
aa=aa or 0
return x>=x0-aa and x<=x1+aa and z>=z0-aa and z<=z1+aa
end
function DB.within(side,role,x,z,ak)
local bR,bS,z0,bT=DB.zone(side,role)
local dx=x-OF.util.clamp(x,bR,bS)
local dz=z-OF.util.clamp(z,z0,bT)
ak=ak or 0
return dx*dx+dz*dz<=ak*ak
end
function DB.may_take(side,role,x,z)
if not DB.inside(side,role,x,z,DB.REACH)then return false end
if role==DB.ROLE_FIELD and DB.half_sign(side)*x<-DB.COURT.line then return false end
return true
end
function DB.balls_for(n)
local pick=OF.gamemodes.option_now("balls")
if pick=="two"then return 2 elseif pick=="four"then return 4 elseif pick=="six"then return 6 end
n=tonumber(n)or 2
return math.floor(OF.util.clamp(math.floor((n-1)/3)+1,2,DB.MOST))
end
local function aB(i)
local aP=OF.ball.new(0,DB.RADIUS,0,DB.RADIUS)
aP.look="dodge"
return{st=DB.ST.FREE,h=-1,th=-1,tm=0,s=0,b=aP,at={x=0,y=0,z=0},
heldFor=0,strayFor=0,mine=nil,i=i}
end
function DB.ball(i)
local one=S.balls[i]
if one==nil then
one=aB(i)
S.balls[i]=one
end
return one
end
function DB.authority()
if OF.gamemodes==nil or type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(DB.mode)==true
end
local PACK="%d %d %d %d %d %.0f %.0f %.0f %.0f %.0f %.0f"
DB.EDGE=99999
local function edge(v)return OF.util.clamp(v,-DB.EDGE,DB.EDGE)end
function DB.pack_one(one)
local b=one.b
return string.format(PACK,one.st,one.h,one.th,one.tm,one.s,edge(b.x),edge(b.y),edge(b.z),
b.vx*10,b.vy*10,b.vz*10)
end
DB.MET_FOR=90
function DB.next_serial()
S.serial=(S.serial or 0)%999+1
return S.serial
end
function DB.pack(first,bd)
local parts={}
for i=first,bd do
if S.balls[i]~=nil and i<=(S.count or 0)then parts[#parts+1]=DB.pack_one(S.balls[i])end
end
return table.concat(parts,";")
end
function DB.unpack_one(text,one)
local v={}
for word in string.gmatch(text,"%S+")do v[#v+1]=tonumber(word)end
if#v<11 then return false end
for k=1,11 do
local x=v[k]
if x==nil or x~=x or x>1000000 or x<-1000000 then return false end
end
one.st,one.h,one.th,one.tm,one.s=math.floor(v[1]),math.floor(v[2]),math.floor(v[3]),
math.floor(v[4]),math.floor(v[5])
local b=one.b
b.x,b.y,b.z=v[6],v[7],v[8]
b.vx,b.vy,b.vz=v[9]/10,v[10]/10,v[11]/10
b.grounded=false
return true
end
function DB.hear()
if DB.authority()then return end
local now=G()
local count=0
for k,key in ipairs(DB.KEYS)do
local text=gGlobalSyncTable[key]
if type(text)=="string"and text~=""then
local i=(k-1)*DB.PER_KEY
for piece in string.gmatch(text,"[^;]+")do
i=i+1
count=math.max(count,i)
if text~=S.texts[key]then
local one=DB.ball(i)
local bf=one.s
if one.mine~=nil and now<one.mine.til then
local aI={b=OF.ball.new(0,0,0,DB.RADIUS)}
if DB.unpack_one(piece,aI)and aI.s>bf then
one.mine=nil
DB.unpack_one(piece,one)
end
else
one.mine=nil
DB.unpack_one(piece,one)
end
end
end
end
S.texts[key]=text
end
if count>0 then S.count=count end
end
function DB.publish(now)
if not DB.authority()then return end
if not S.dirty and now-S.sent<DB.SEND_EVERY then return end
S.sent,S.dirty=now,false
local a=DB.pack(1,DB.PER_KEY)
local b=(S.count or 0)>DB.PER_KEY and DB.pack(DB.PER_KEY+1,DB.MOST)or""
OF.gamemodes.room_publish(function()
OF.util.publish(DB.KEYS[1],a)
OF.util.publish(DB.KEYS[2],b)
end)
end
local a9={material=DB.MATERIAL}
local function N(bg)
if type(bg)~="number"or bg<0 then return nil end
return OF.util.local_from_global(bg)
end
DB.seat_of=N
DB.HAND_IN=14
DB.HOLD_OF={[2]={ahead=22,up=12}}
function DB.carry_point(m)
local aQ=m.marioBodyState
local t=aQ~=nil and aQ.torsoPos or nil
local yaw=m.faceAngle.y or 0
local fx,fz=sins(yaw),coss(yaw)
local k=(m.marioObj~=nil and m.marioObj.header.gfx.scale~=nil and m.marioObj.header.gfx.scale.y)or 1
local bp=tonumber(OF.util.optional("get_hand_foot_pos_x",nil,m,0))
local bq=tonumber(OF.util.optional("get_hand_foot_pos_y",nil,m,0))
local br=tonumber(OF.util.optional("get_hand_foot_pos_z",nil,m,0))
local bx=tonumber(OF.util.optional("get_hand_foot_pos_x",nil,m,1))
local by=tonumber(OF.util.optional("get_hand_foot_pos_y",nil,m,1))
local bz=tonumber(OF.util.optional("get_hand_foot_pos_z",nil,m,1))
if bp~=nil and bq~=nil and br~=nil and bx~=nil and by~=nil and bz~=nil then
local hx,hy,hz=(bp+bx)/2,(bq+by)/2,(br+bz)/2
local dx,dy,dz=hx-m.pos.x,hy-m.pos.y,hz-m.pos.z
if(dx~=0 or dz~=0)and dx*dx+dy*dy+dz*dz<250*250*k*k then
local ct=m.character~=nil and tonumber(m.character.type)or 0
local own=DB.HOLD_OF[ct or 0]
local aJ=DB.HAND_IN+(own~=nil and own.ahead or 0)
local up=own~=nil and own.up or 0
return hx+fx*aJ*k,hy+up*k,hz+fz*aJ*k
end
end
if t==nil or(t.x==0 and t.y==0 and t.z==0)then
return m.pos.x+fx*50*k,m.pos.y+80*k,m.pos.z+fz*50*k
end
return t.x+fx*48*k,t.y-4*k,t.z+fz*48*k
end
function DB.step_ball(one,host)
local b=one.b
if one.st==DB.ST.HELD then
local aR=N(one.h)
local m=aR~=nil and gMarioStates[aR]or nil
if m~=nil and m.pos~=nil then
b.x,b.y,b.z=DB.carry_point(m)
b.vx,b.vy,b.vz=0,0,0
end
return nil
end
local ev=OF.ball.step(b,a9)
if host then
if one.st==DB.ST.LIVE and(ev.landed or ev.wall or ev.plane)then
one.st=DB.ST.DEAD
one.diedAt=G()
S.dirty=true
end
if one.st==DB.ST.DEAD and(ev.rest or(b.grounded and math.abs(b.vx)+math.abs(b.vz)<3))then
one.st,one.th,one.tm=DB.ST.FREE,-1,0
S.dirty=true
end
end
return ev
end
function DB.lay_balls(n)
local o=DB.origin()
if o==X then
S.toLay=n
return false
end
S.toLay=nil
local here={level=o.level,area=o.area}
local spots=OF.gamemodes.surveyed_list(here,"dbBall",DB.MOST)or{}
S.count=math.min(n,DB.MOST)
for i=1,S.count do
local one=DB.ball(i)
local sp=spots[i]
local z=sp~=nil and sp.z or(o.z-1000+(i-1)*400)
one.st,one.h,one.th,one.tm=DB.ST.FREE,-1,-1,0
one.s=0
local b=one.b
b.x,b.y,b.z=sp~=nil and sp.x or o.x,(sp~=nil and sp.y or o.y)+DB.RADIUS,z
b.vx,b.vy,b.vz,b.grounded=0,0,0,false
one.heldFor,one.strayFor=0,0
end
S.dirty=true
return true
end
local function J(am)
if am==nil or not OF.util.can_play(am)then return nil end
local role=OF.gamemodes.role(am)
if role~=DB.ROLE_FIELD and role~=DB.ROLE_BACK then return nil end
local side=OF.teams.of(am)
if O[side]==nil then return nil end
return side,role
end
DB.side_role=J
local function aS(x,z)
local o=DB.origin()
return x-o.x,z-o.z
end
local P={at=-1}
function DB.manned(side,role)
local now=G()
if P.at~=now then
P.at=now
P["red"..DB.ROLE_FIELD],P["blue"..DB.ROLE_FIELD]=false,false
P["red"..DB.ROLE_BACK],P["blue"..DB.ROLE_BACK]=false,false
for _,entry in ipairs(OF.util.connected_players())do
local sd,rl=J(entry.localIndex)
if sd~=nil then P[sd..rl]=true end
end
end
return P[tostring(side)..tostring(role)]==true
end
function DB.forget_manned()P.at=-1 end
function DB.host_grab(bh,i)
local one=S.balls[i]
if one==nil or i>(S.count or 0)then return false end
if one.st~=DB.ST.FREE and one.st~=DB.ST.DEAD then return false end
local aT=N(bh)
local side,role=J(aT)
if side==nil then return false end
for _,other in ipairs(S.balls)do
if other.st==DB.ST.HELD and other.h==bh then return false end
end
local m=gMarioStates[aT]
local b=one.b
local dx,dy,dz=b.x-m.pos.x,b.y-m.pos.y,b.z-m.pos.z
if dx*dx+dz*dz>(DB.REACH+140)^2 or dy<-120 or dy>320 then return false end
local bU,bV=aS(b.x,b.z)
if not DB.may_take(side,role,bU,bV)then return false end
one.st,one.h,one.th,one.tm=DB.ST.HELD,bh,-1,O[side]
one.heldFor=0
S.dirty=true
return true
end
function DB.host_throw(bi,i,x,y,z,vx,vy,vz)
local one=S.balls[i]
if one==nil or one.st~=DB.ST.HELD or one.h~=bi then return false end
local aU=N(bi)
local side=J(aU)
if side==nil then return false end
local m=gMarioStates[aU]
if(x-m.pos.x)^2+(z-m.pos.z)^2>400*400 then x,y,z=DB.carry_point(m)end
local speed=math.sqrt(vx*vx+vy*vy+vz*vz)
local most=DB.THROW.speed*1.6
if speed>most then
local k=most/speed
vx,vy,vz=vx*k,vy*k,vz*k
end
one.st,one.h,one.th,one.tm,one.s=DB.ST.LIVE,-1,bi,O[side],DB.next_serial()
one.diedAt=nil
local b=one.b
b.x,b.y,b.z,b.vx,b.vy,b.vz,b.grounded=x,y,z,vx,vy,vz,false
S.dirty=true
return true
end
function DB.leaves(ad,why)
local _=why
if not DB.authority()then return false end
local bs=ad~=nil and gNetworkPlayers[ad]or nil
if bs==nil then return false end
return DB.drop_held(bs.globalIndex)>0
end
function DB.drop_held(bt)
local aV=N(bt)
local m=aV~=nil and gMarioStates[aV]or nil
local ai=0
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and one.st==DB.ST.HELD and one.h==bt then
local b=one.b
if m~=nil and m.pos~=nil then
local yaw=m.faceAngle.y or 0
b.x,b.y,b.z=m.pos.x+sins(yaw)*30,m.pos.y+60,m.pos.z+coss(yaw)*30
end
b.vx,b.vy,b.vz,b.grounded=0,8,0,false
one.st,one.h,one.th,one.tm,one.heldFor=DB.ST.FREE,-1,-1,0,0
ai=ai+1
S.dirty=true
end
end
return ai
end
local function put(aC,role)
if OF.util.is_host()then return OF.gamemodes.set_role(aC,role)end
local bu=aC~=nil and gNetworkPlayers[aC]or nil
if bu==nil then return false end
return OF.gamemodes.lead_tell("role",{g=bu.globalIndex,r=role})
end
function DB.host_met(gi,i,serial,caught)
local one=S.balls[i]
if one==nil or one.s~=serial then return nil end
local late=false
if one.st~=DB.ST.LIVE then
if caught or one.hitSerial==serial or G()-(one.diedAt or-9999)>DB.HIT_GRACE then return nil end
if one.st==DB.ST.HELD and one.h~=gi then return nil end
late=true
end
local ao=N(gi)
local side,role=J(ao)
if side==nil or one.th==gi then return nil end
local aW=O[side]==one.tm
local U=N(one.th)
local aK,aL=J(U)
local b=one.b
if caught then
local m=ao~=nil and gMarioStates[ao]or nil
if m==nil or m.pos==nil then return nil end
local dx,dy,dz=b.x-m.pos.x,b.y-m.pos.y,b.z-m.pos.z
if dx*dx+dz*dz>(DB.REACH+DB.CATCH_SLACK)^2 or dy<-200 or dy>400 then return nil end
one.st,one.h,one.th,one.s=DB.ST.HELD,gi,-1,one.s
one.tm,one.heldFor=O[side],0
S.dirty=true
if aW then return"pass"end
if role~=DB.ROLE_FIELD then return"caught"end
if aK~=nil and aL==DB.ROLE_FIELD then put(U,DB.ROLE_BACK)end
return"caught"
end
if aW or role~=DB.ROLE_FIELD then return nil end
if late and one.st==DB.ST.HELD then
one.h,one.heldFor=-1,0
b.vx,b.vz=0,0
end
one.st=DB.ST.DEAD
if not late then one.diedAt=G()end
one.hitSerial=serial
b.vx,b.vz,b.vy=-b.vx*0.3,-b.vz*0.3,math.abs(b.vy)*0.3+8
S.dirty=true
DB.drop_held(gi)
put(ao,DB.ROLE_BACK)
if aK~=nil and aL==DB.ROLE_BACK then
put(U,DB.ROLE_FIELD)
return"back in"
end
return"out"
end
function DB.host_frame(now)
if S.toLay~=nil then DB.lay_balls(S.toLay)end
for i=1,(S.count or 0)do
local one=DB.ball(i)
if one.st==DB.ST.HELD then
local bj=N(one.h)
one.heldFor=one.heldFor+1
if J(bj)==nil or one.heldFor>DB.HOLD_MOST then
one.st,one.h,one.th,one.tm=DB.ST.FREE,-1,-1,0
one.b.vy=6
S.dirty=true
end
end
DB.step_ball(one,true)
local b=one.b
local bk=((b.vx or 0)^2+(b.vy or 0)^2+(b.vz or 0)^2)<1.5
if one.st==DB.ST.FREE and(b.grounded or bk)then
local bw,bA=aS(one.b.x,one.b.z)
local aM=false
for _,side in ipairs({"red","blue"})do
for _,role in ipairs({DB.ROLE_FIELD,DB.ROLE_BACK})do
if DB.manned(side,role)and DB.within(side,role,bw,bA,DB.GRAB_SURE)then aM=true end
end
end
one.strayFor=aM and 0 or one.strayFor+1
if one.strayFor>DB.STRAY then
one.strayFor=0
local k=0.02
one.b.vx,one.b.vz,one.b.vy=-bw*k,-bA*k,10
one.b.grounded=false
S.dirty=true
end
end
end
DB.publish(now)
end
local function ab(data)
if not OF.util.is_host()then return nil end
if OF.gamemodes.current()~=DB.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local _,al=OF.util.asked_by(data)
if al==nil or al~=data.g then return nil end
if not DB.authority()then
local f={}
for _,k in ipairs({"g","b","s","x","y","z","vx","vy","vz"})do f[k]=data[k]end
OF.gamemodes.hand_to_room(data.ofp,f)
return nil
end
return al
end
OF.packet_kind(DB.PACKET_GRAB,{round=true,fields={g="gi",b="int"}},function(data)
local bB=ab(data)
if bB~=nil then DB.host_grab(bB,data.b)end
end)
OF.packet_kind(DB.PACKET_THROW,{round=true,fields={g="gi",b="int",x="finite",y="finite",
z="finite",vx="finite",vy="finite",vz="finite"}},function(data)
local bC=ab(data)
if bC~=nil then DB.host_throw(bC,data.b,data.x,data.y,data.z,data.vx,data.vy,data.vz)end
end)
OF.packet_kind(DB.PACKET_HIT,{round=true,fields={g="gi",b="int",s="int"}},function(data)
local bD=ab(data)
if bD~=nil then DB.host_met(bD,data.b,data.s,false)end
end)
OF.packet_kind(DB.PACKET_CATCH,{round=true,fields={g="gi",b="int",s="int"}},function(data)
local bE=ab(data)
if bE~=nil then DB.host_met(bE,data.b,data.s,true)end
end)
local function aA(kind,data)
data.ofp,data.g=kind,R()
if DB.authority()then
if kind==DB.PACKET_GRAB then return DB.host_grab(data.g,data.b)end
if kind==DB.PACKET_THROW then
return DB.host_throw(data.g,data.b,data.x,data.y,data.z,data.vx,data.vy,data.vz)
end
return DB.host_met(data.g,data.b,data.s,kind==DB.PACKET_CATCH)
end
return OF.util.send_to_host(OF.packet_stamp(data))
end
DB.ask=aA
function DB.mine()
local me=R()
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and one.st==DB.ST.HELD and one.h==me then return one end
end
return nil
end
function DB.near_ball(m)
local side,role=J(0)
if side==nil then return nil end
local best,aN=nil,DB.REACH*DB.REACH
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and(one.st==DB.ST.FREE or one.st==DB.ST.DEAD)
and G()-(S.hitMe[i]or-9999)>=DB.NO_GRAB_AFTER_HIT then
local b=one.b
local dx,dz=b.x-m.pos.x,b.z-m.pos.z
local d=dx*dx+dz*dz
local bW,bX=aS(b.x,b.z)
if d<aN and b.y-m.pos.y<260 and DB.may_take(side,role,bW,bX)then
best,aN=one,d
end
end
end
return best
end
function DB.aim(m,x,y,z)
local bF=DB.THROW
local yaw=m.faceAngle.y or 0
local bG,bH=sins(yaw),coss(yaw)
local best,ap=nil,bF.reach
for _,entry in ipairs(OF.util.connected_players())do
local aq=entry.localIndex
if aq~=0 then
local side,role=J(aq)
local o=gMarioStates[aq]
if side~=nil and role==DB.ROLE_FIELD and not OF.teams.same(0,aq)and o~=nil then
local dx,dz=o.pos.x-x,o.pos.z-z
local d=math.sqrt(dx*dx+dz*dz)
if d>1 and d<ap and(dx*bG+dz*bH)/d>bF.cone then best,ap=o,d end
end
end
end
local h=bF.speed
if best==nil then
return bG*h,bF.lift,bH*h
end
local t=ap/h
local tx=best.pos.x+(best.vel.x or 0)*t*0.5
local tz=best.pos.z+(best.vel.z or 0)*t*0.5
local dx,dz=tx-x,tz-z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
t=d/h
local dy=best.pos.y+bF.chest-y
local bY=(dy+0.5*DB.MATERIAL.gravity*t*t)/t
return dx/d*h,OF.util.clamp(bY,-10,40),dz/d*h
end
function DB.let_go(at)
local one=DB.mine()
local m=gMarioStates[0]
if one==nil or m==nil then return false end
local x,y,z
if at~=nil then x,y,z=at.x,at.y,at.z else x,y,z=DB.carry_point(m)end
local bI,bJ,bK=DB.aim(m,x,y,z)
local now=G()
if not DB.authority()then
local b=one.b
one.st,one.h,one.th=DB.ST.LIVE,-1,R()
b.x,b.y,b.z,b.vx,b.vy,b.vz,b.grounded=x,y,z,bI,bJ,bK,false
one.mine={til=now+20}
end
OF.gamemodes.round_sound(SOUND_OBJ_KING_BOBOMB_POST or SOUND_ACTION_THROW)
return aA(DB.PACKET_THROW,{b=one.i,x=math.floor(x),y=math.floor(y),z=math.floor(z),
vx=math.floor(bI*10)/10,vy=math.floor(bJ*10)/10,vz=math.floor(bK*10)/10})~=false
end
function DB.catching(now)
local f=(now or G())-S.catchAt
return f>=DB.CATCH.from and f<=DB.CATCH.to
end
function DB.press(m)
local now=G()
if DB.mine()~=nil then
if OF.util.asks(OF.throws,"start")then
OF.throws.start(m,"dodge","dodgeball",DB.let_go)
return"throw"
end
DB.let_go(nil)
return"throw"
end
local near=DB.near_ball(m)
if near~=nil then
aA(DB.PACKET_GRAB,{b=near.i})
OF.gamemodes.round_sound(SOUND_GENERAL_BOING1 or SOUND_ACTION_TERRAIN_JUMP)
return"grab"
end
if now<S.catchReady then return nil end
S.catchAt=now
S.catchReady=now+DB.CATCH.to+DB.CATCH.cool
if OF.util.asks(OF.throws,"start")then OF.throws.start(m,"dodge_catch",nil,nil)end
return"catch"
end
function DB.feel(m,now)
local side,role=J(0)
if side==nil then return nil end
local aD=nil
local yaw=m.faceAngle.y or 0
local bZ,b_=sins(yaw),coss(yaw)
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and one.st==DB.ST.LIVE and one.th~=R()
and now-(S.met[one.s]or-9999)>=DB.MET_FOR then
local b=one.b
local dx,dz=b.x-m.pos.x,b.z-m.pos.z
local dy=b.y-m.pos.y
local r=DB.HIT_R+DB.RADIUS
if dx*dx+dz*dz<=r*r and dy>-DB.RADIUS and dy<DB.HIT_H+DB.RADIUS then
local bl=O[side]==one.tm
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local ba=(dx*bZ+dz*b_)/d>0.2
if DB.catching(now)and ba then
S.met[one.s]=now
aA(DB.PACKET_CATCH,{b=i,s=one.s})
aD="catch"
elseif not bl and role==DB.ROLE_FIELD then
S.met[one.s]=now
S.hitMe[i]=now
aA(DB.PACKET_HIT,{b=i,s=one.s})
DB.smack(0,now)
aD="hit"
end
end
end
end
return aD
end
function DB.spot_for(side,role)
local o=DB.origin()
local mine=1
local b0=R()
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 and OF.teams.of(entry.localIndex)==side and entry.np~=nil
and entry.np.globalIndex<b0 then
mine=mine+1
end
end
local g=DB.half_sign(side)
if role==DB.ROLE_BACK then
local C=DB.COURT
local x=o.x-g*((C.fieldX+C.endW+C.backX)/2)
local z=o.z+((mine-1)%6-2.5)*380
return{x=x,y=o.y,z=z,yaw=g>0 and 0x4000 or 0xC000}
end
local list=OF.gamemodes.surveyed_list({level=o.level,area=o.area},side=="blue"and"dbBlue"
or"dbRed",8)
if g~=(side=="blue"and 1 or-1)then
list=OF.gamemodes.surveyed_list({level=o.level,area=o.area},side=="blue"and"dbRed"
or"dbBlue",8)
end
local aX=list~=nil and list[(mine-1)%math.max(1,#list)+1]or nil
if aX~=nil then
return{x=aX.x,y=aX.y,z=aX.z,yaw=math.floor((aX.yaw or 0)*65536/360)%65536}
end
return{x=o.x+g*900,y=o.y,z=o.z,yaw=g>0 and 0xC000 or 0x4000}
end
local function stand(m,aY)
m.pos.x,m.pos.y,m.pos.z=aY.x,aY.y+10,aY.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=aY.yaw
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=aY.yaw end
set_mario_action(m,ACT_IDLE,0)
end
function DB.keep_in(m)
local side,role=J(0)
local o=DB.origin()
if side==nil or o.level==nil then return false end
local b1,b2,z0,b3=DB.zone(side,role)
local rx,rz=m.pos.x-o.x,m.pos.z-o.z
local nx,nz=OF.util.clamp(rx,b1,b2),OF.util.clamp(rz,z0,b3)
if nx==rx and nz==rz then return false end
m.pos.x,m.pos.z=o.x+nx,o.z+nz
if nx~=rx then m.vel.x=0 end
if nz~=rz then m.vel.z=0 end
return true
end
local mode={
key="dodgeball",
name="Dodgeball",
blurb="two halves, real balls - catch it and the thrower is out",
blurbTeams="two halves, real balls - catch it and the thrower is out",
how="Two sides, two halves; nobody crosses the centre line.\n"
.."B near a ball picks it up; B with a ball throws it.\n"
.."A ball that hits you puts you out, behind their half.\n"
.."From back there you keep throwing - a hit brings you back.\n"
.."B with empty hands is a catch: catch it and the thrower is out.\n"
.."The side with nobody left on its half loses.",
aims={[DB.ROLE_FIELD]="Hit them, catch theirs, stay on your half.",
[DB.ROLE_BACK]="Hit one of them from behind to come back in."},
minPlayers=2,
sidesFrom=2,
teams="always",
contract={
syncKeys={"ofM_DbA","ofM_DbB"},
late="watch",
leaves=function(av,why)return DB.leaves(av,why)end,
death="fake",
respawn="base",
emotes="wheel",
victory="stand",
endStats={},
teamScore=true,
controls={
{button="B",text="Pick up, throw - empty-handed: catch"},
{button="A",text="Jump - to dodge"},
},
rules="Two sides, two halves, nobody crosses the centre line. A ball that hits you puts you out, "
.."behind their half - from there a hit brings you back. Catch a throw and the thrower is out. "
.."The side with nobody left on its half loses.",
},
maps={},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
tagRule="team",
defaultLimit=300,
caps={tiebreak=false},
music=SEQ_EVENT_MERRY_GO_ROUND,
options={
{key="balls",name="Balls",
help="how many balls are on the court",
choices={
{key="auto",name="for the lobby",help="two at four players, six at sixteen"},
{key="two",name="two",help="a slow, careful game"},
{key="four",name="four",help="a busy court"},
{key="six",name="six",help="the most - balls everywhere"},
}},
},
}
DB.mode=mode
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,DB.ROLE_FIELD)
end
S.origin=nil
DB.lay_balls(DB.balls_for(#players))
if OF.util.is_host()and(S.count or 0)>0 then
OF.util.publish(DB.KEYS[1],DB.pack(1,DB.PER_KEY))
OF.util.publish(DB.KEYS[2],(S.count or 0)>DB.PER_KEY and DB.pack(DB.PER_KEY+1,DB.MOST)or"")
end
return true
end
function mode.on_start()
S.met,S.placed,S.role,S.origin,S.hitMe={},false,nil,nil,{}
S.catchAt,S.catchReady,S.bWas=-999,0,false
S.texts={}
S.heldAt,S.autoAt,S.roles,S.smackAt=nil,-999,{},{}
if not OF.util.is_host()and not DB.authority()then
for i=1,DB.MOST do S.balls[i]=nil end
S.count=0
end
end
function mode.late_join(aw)
local _=aw
return nil
end
function mode.team_home(side)
local o=DB.origin()
return{x=o.x+DB.half_sign(side)*900,y=o.y,z=o.z,level=o.level,area=o.area}
end
function mode.may_attack(aE,aZ)
local _=aE
local _v=aZ
return false
end
DB.SUB={}
do
local function sub(name,into)
local a,b=_G[name],_G[into]
if type(a)=="number"and type(b)=="number"then DB.SUB[a]=b end
end
sub("ACT_PUNCHING","ACT_IDLE")
sub("ACT_MOVE_PUNCHING","ACT_WALKING")
sub("ACT_JUMP_KICK","ACT_FREEFALL")
sub("ACT_DIVE","ACT_FREEFALL")
sub("ACT_SLIDE_KICK","ACT_WALKING")
sub("ACT_SLIDE_KICK_SLIDE","ACT_WALKING")
end
local function aj(m)
if m==nil or m.playerIndex~=0 then return false end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
return J(0)~=nil
end
OF.gamemodes.hook(mode,HOOK_BEFORE_SET_MARIO_ACTION,function(m,a_)
if not aj(m)then return nil end
return DB.SUB[a_]
end)
function DB.auto_left(now)
if DB.mine()==nil then
S.heldAt=nil
return nil,false
end
now=now or G()
if S.heldAt==nil then S.heldAt=now end
local a0=now-S.heldAt
local a1=DB.auto_secs()
local bL=a0>=a1*30 and now-S.autoAt>30
return math.max(1,math.ceil(a1-a0/30)),bL
end
function DB.auto_due(m,now)
local _,bM=DB.auto_left(now)
if not bM then return false end
S.autoAt=now
DB.press(m)
if OF.util.asks(OF.notify,"show")then OF.notify.show("Thrown - nobody keeps the ball","warn",3)end
return true
end
function mode.before_mario_update(m)
if not aj(m)or m.controller==nil then return end
local now=G()
if DB.auto_due(m,now)then return end
if OF.util.menu_has_screen()then return end
local B=B_BUTTON or 0x4000
local a2=OF.util.has_flag(m.controller.buttonDown or 0,B)
local edge=a2 and not S.bWas
S.bWas=a2
if edge then DB.press(m)end
if OF.util.asks(OF.input,"take")then OF.input.take(m,B)end
end
function DB.smack(aF,now)
now=now or G()
if now-(S.smackAt[aF]or-999)<45 then return false end
S.smackAt[aF]=now
local m=gMarioStates[aF]
if m~=nil and m.marioObj~=nil then
OF.gamemodes.round_sound_from(m.marioObj,DB.HIT_SOUND)
else
OF.gamemodes.round_sound(DB.HIT_SOUND)
end
return true
end
function DB.hit_heard(now)
local n=0
for _,entry in ipairs(OF.util.connected_players())do
local ax=entry.localIndex
local role=OF.gamemodes.role(ax)
local was=S.roles[ax]
S.roles[ax]=role
if was==DB.ROLE_FIELD and role==DB.ROLE_BACK and DB.smack(ax,now)then n=n+1 end
end
return n
end
function mode.scenery()
local now=G()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE and OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN then return end
DB.hear()
if OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then DB.place_once()end
if DB.authority()then
if(S.count or 0)==0 and S.toLay==nil then
S.toLay=DB.balls_for(#OF.gamemodes.participants())
end
DB.host_frame(now)
else
for i=1,(S.count or 0)do DB.step_ball(DB.ball(i),false)end
end
DB.draw(now)
end
function DB.throwing(m)
local bQ=OF.throws
if bQ==nil or not bQ.mine(m.action)then return false end
return bQ.unpack(m.actionArg)==bQ.BY_KEY["dodge"]
end
function DB.draw(now)
local _=now
for i=1,DB.MOST do
local one=S.balls[i]
local name="dodge"..i
if one==nil or i>(S.count or 0)then
OF.ball.hide(name)
else
local hidden=false
if one.st==DB.ST.HELD then
local a3=N(one.h)
local m=a3~=nil and gMarioStates[a3]or nil
hidden=m==nil or DB.throwing(m)
end
if hidden then
OF.ball.hide(name)
else
local at,b=one.at,one.b
local k=one.st==DB.ST.HELD and 1 or 0.6
at.x,at.y,at.z=at.x+(b.x-at.x)*k,at.y+(b.y-at.y)*k,at.z+(b.z-at.z)*k
OF.ball.draw(name,b,at,"dodge")
end
end
end
end
DB.CARRY={}
do
local function T(a4,bn)
local a,b=_G[a4],_G[bn]
if type(a)=="number"and type(b)=="number"then DB.CARRY[a]=b end
end
T("ACT_IDLE","MARIO_ANIM_IDLE_WITH_LIGHT_OBJ")
T("ACT_WALKING","MARIO_ANIM_WALK_WITH_LIGHT_OBJ")
T("ACT_DECELERATING","MARIO_ANIM_WALK_WITH_LIGHT_OBJ")
T("ACT_JUMP","MARIO_ANIM_JUMP_WITH_LIGHT_OBJ")
T("ACT_FREEFALL","MARIO_ANIM_FALL_WITH_LIGHT_OBJ")
T("ACT_JUMP_LAND","MARIO_ANIM_JUMP_LAND_WITH_LIGHT_OBJ")
T("ACT_JUMP_LAND_STOP","MARIO_ANIM_JUMP_LAND_WITH_LIGHT_OBJ")
T("ACT_FREEFALL_LAND","MARIO_ANIM_FALL_LAND_WITH_LIGHT_OBJ")
T("ACT_FREEFALL_LAND_STOP","MARIO_ANIM_FALL_LAND_WITH_LIGHT_OBJ")
end
function DB.holder_gi(bo)
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and one.st==DB.ST.HELD and N(one.h)==bo then return one end
end
return nil
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
if m==nil or OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local a5=m.playerIndex or 0
if a5==0 then
DB.keep_in(m)
DB.feel(m,G())
end
if DB.holder_gi(a5)==nil then return end
local a6,bb=OF.ball.carry_clip(m,DB.CARRY)
if a6==nil then return end
OF.ball.wear_carry(m,a6,bb)
end)
function DB.place_once()
if S.placed then return false end
local side,role=J(0)
local m=gMarioStates[0]
if side==nil or m==nil or DB.origin().level==nil then return false end
if OF.util.asks(OF.gamemodes,"in_place_room")and not OF.gamemodes.in_place_room(DB.origin())then
return false
end
S.placed,S.role=true,role
stand(m,DB.spot_for(side,role))
return true
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
DB.hit_heard(G())
local side,role=J(0)
if side==nil or DB.origin().level==nil then return end
local m=gMarioStates[0]
if m==nil then return end
if not S.placed or S.role~=role then
local was=S.role
S.placed,S.role=true,role
stand(m,DB.spot_for(side,role))
if was==DB.ROLE_FIELD and role==DB.ROLE_BACK then
OF.gamemodes.cue("bad")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("OUT"),OF.lang.t("hit one of them to come back in"),{quiet=true})
end
elseif was==DB.ROLE_BACK and role==DB.ROLE_FIELD then
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("BACK IN"),nil,{quiet=true})
end
end
end
end
local counts={at=-1,red=0,blue=0}
function DB.field_count(side)
local now=G()
if counts.at~=now then
counts.at,counts.red,counts.blue=now,0,0
for _,entry in ipairs(OF.util.connected_players())do
local aG=entry.localIndex
if OF.gamemodes.role(aG)==DB.ROLE_FIELD and OF.gamemodes.in_contention(aG)then
local s=OF.teams.of(aG)
if s=="red"or s=="blue"then counts[s]=counts[s]+1 end
end
end
end
return counts[side]or 0
end
function DB.forget_counts()counts.at=-1 end
local function ae(sides)
local names={}
for _,entry in ipairs(OF.gamemodes.played())do
local side=OF.teams.of(entry.localIndex)
for _,s in ipairs(sides)do
if side==s and entry.np~=nil then names[#names+1]=entry.np.name end
end
end
table.sort(names)
return names
end
local function aO(key)
for _,a7 in ipairs(OF.teams.LIST)do
if a7.key==key then return a7 end
end
return nil
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
DB.forget_counts()
local red,blue=DB.field_count("red"),DB.field_count("blue")
if red>0 and blue>0 then return end
if red==0 and blue==0 then
OF.gamemodes.room_finish("Both sides went out together - they share it.",{names=ae({"red","blue"})})
return
end
DB.finish_side(red>0 and"red"or"blue",math.max(red,blue))
end
function DB.finish_side(key,left)
local aH=aO(key)
local name=aH~=nil and aH.name or key
OF.gamemodes.room_finish(left==1 and"@ won with 1 player still in."or"@ won with @ players still in.",
OF.gamemodes.team_winner(aH),name,tostring(left))
end
function mode.still_winnable()
return DB.field_count("red")>0 or DB.field_count("blue")>0
end
function mode.on_timeout()
DB.forget_counts()
local red,blue=DB.field_count("red"),DB.field_count("blue")
if red==blue then
OF.gamemodes.finish("Time - level at @ a side, both sides share the win.",{names=ae({"red","blue"})},
tostring(red))
return
end
DB.finish_side(red>blue and"red"or"blue",math.max(red,blue))
end
function mode.terms()
return OF.lang.fill("@ balls; the side with nobody left on its half loses",
tostring(DB.balls_for(#OF.gamemodes.participants())))
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)return DB.field_count(key)end,nil)
end
function mode.standing(ag)
if OF.gamemodes.role(ag)==DB.ROLE_BACK then return"BACK"end
if not OF.util.can_play(ag)then return"AWAY"end
return nil
end
function mode.pauseControls()
return{{"jump","Jump - to dodge"},{"attack","Pick up, throw, catch"}}
end
DB.targetList={}
function mode.targets(a8)
local _=a8
local list=DB.targetList
for k=#list,1,-1 do list[k]=nil end
for i=1,(S.count or 0)do
local one=S.balls[i]
if one~=nil and one.st==DB.ST.HELD then
local ay=N(one.h)
if ay~=nil and ay~=0 then
list[#list+1]=OF.ball.carrier_target("dbcarrier"..i,ay,OF.teams.of(ay))
end
end
end
return list
end
function mode.hud()
local side,role=J(0)
if side==nil or not OF.util.asks(OF.hud,"state_line")then return end
if DB.mine()~=nil then
OF.hud.state_line("ball",OF.lang.t("B - throw"),{prio=60,tone="accent"})
local left=DB.auto_left()
if left~=nil and OF.util.asks(OF.levelfix,"countdown_low")and not OF.util.menu_has_screen()then
OF.levelfix.countdown_low("Throwing in @s",left)
end
elseif role==DB.ROLE_BACK then
OF.hud.state_line("back",OF.lang.t("Out - hit one to come back"),{prio=55,tone="warn"})
elseif DB.catching()then
OF.hud.state_line("catch",OF.lang.t("Catch!"),{prio=65,tone="good",urgent=true})
end
end
function mode.cleanup()
for i=1,DB.MOST do
OF.ball.hide("dodge"..i)
S.balls[i]=nil
end
S.count,S.met,S.placed,S.role,S.origin,S.texts,S.toLay,S.hitMe=0,{},false,nil,nil,{},nil,{}
S.serial,S.dirty=0,false
S.heldAt,S.autoAt,S.roles,S.smackAt=nil,-999,{},{}
if OF.util.is_host()then
for _,key in ipairs(DB.KEYS)do OF.util.publish(key,nil)end
end
return true
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
local function handed(tag,f)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local g,b=tonumber(f.g),tonumber(f.b)
if g==nil or b==nil then return end
if tag==DB.PACKET_GRAB then
DB.host_grab(g,b)
elseif tag==DB.PACKET_THROW then
local x,y,z=tonumber(f.x),tonumber(f.y),tonumber(f.z)
local bN,bO,bP=tonumber(f.vx),tonumber(f.vy),tonumber(f.vz)
if x and y and z and bN and bO and bP then DB.host_throw(g,b,x,y,z,bN,bO,bP)end
elseif tag==DB.PACKET_HIT or tag==DB.PACKET_CATCH then
local serial=tonumber(f.s)
if serial~=nil then DB.host_met(g,b,serial,tag==DB.PACKET_CATCH)end
end
end
DB.handed=handed
mode.leadPin={
hand=true,
backup=300,
keys=function()return{DB.KEYS[1],DB.KEYS[2]}end,
save=function()return{p=DB.pack(1,DB.MOST),n=S.count or 0,ser=S.serial or 0}end,
load=function(st)
local n=math.min(tonumber(st.n)or 0,DB.MOST)
local i=0
for piece in string.gmatch(type(st.p)=="string"and st.p or"","[^;]+")do
i=i+1
if i>n then break end
local one=DB.ball(i)
one.mine=nil
DB.unpack_one(piece,one)
end
S.count,S.serial,S.toLay,S.dirty=i,tonumber(st.ser)or S.serial or 0,nil,true
end,
adopt=function()S.dirty=true end,
handed=handed,
heard=function(tag,ah)
if tag~="role"or type(ah)~="table"then return end
if ah.r~=DB.ROLE_FIELD and ah.r~=DB.ROLE_BACK then return end
local li=OF.util.local_from_global(tonumber(ah.g)or-1)
if li~=nil then OF.gamemodes.set_role(li,ah.r)end
end,
}
OF.gamemodes.register(mode)
