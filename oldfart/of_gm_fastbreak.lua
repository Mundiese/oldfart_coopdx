local ap=OF.bind("get_global_timer",0)
OF=OF or{}
OF.fastbreak=OF.fastbreak or{}
local FB=OF.fastbreak
FB.KEY="fastbreak"
FB.ROLE="playing"
FB.SCALE=1.75
FB.COURT={halfX=2625,halfZ=1490,line=14,three=1400,corner=1295,keyHalf=440,ftX=1610,ftR=315,centreR=315,restrictR=220}
FB.HOOP={x=2345,y=700,r=46,tube=4,board=2415,boardHalf=92,boardLo=682,boardHi=792,boardThick=5}
FB.RUN={x=3300,z=2100}
FB.BASE={x=2795,halfX=110,halfZ=170,h=150}
FB.BALL_R=24
FB.LOOK="rim"
FB.MATERIAL={gravity=1.6,bounce=0.74,roll=0.985,air=1.0,wall=0.55,touch=1.0,cap=95,
buoyancy=0}
FB.ST={FREE=0,HELD=1,FLIGHT=2,DEAD=3}
FB.KIND={NONE=0,SHOT=1,PASS=2,DUNK=3}
FB.KEY_BALL,FB.KEY_SCORE="ofM_BkBall","ofM_BkScore"
FB.PACKET_GRAB,FB.PACKET_THROW,FB.PACKET_STEAL="fbgrab","fbthrow","fbsteal"
FB.PACKET_BLOCK,FB.PACKET_KNOCK="fbblock","fbknock"
FB.SEND_EVERY=3
FB.HELD_EVERY=8
FB.FEEL={
reach=96,reachDive=160,reachLow=-30,reachHigh=210,
slack=140,
hand=74,beat=math.pi/10,ahead=38,aside=22,palm=4,
rise=26,sweet=0.12,sweetHot=0.22,
missBase=34,missPer=0.085,contest=200,contestMiss=18,
flightBase=17,flightPer=40,flightMin=18,flightMax=44,
passSpeed=44,passCone=0.45,passMost=3800,passLob=800,
dunkReach=430,dunkLeast=40,dunkFrames=11,dunkFront=58,dunkVy=44,hang=14,
dunkHands=150,dunkBelow=30,
stealLock=24,stealReach=120,stealFrames=7,cover=40,stealWait=20,
stealHand=70,stealBall=95,
stealLunge=40,stealSide=30,stealHigh=110,stealLag=4,stealDive=6,
knock=260,
block=110,goaltend=330,
dead=36,
outFrames=6,
hotAfter=3,hotLasts=4,
}
local S={b=nil,st=0,h=-1,tm=0,kind=0,pts=0,sh=-1,rb=0,serial=0,
at={x=0,y=0,z=0},seq=0,text=nil,mine=nil,origin=nil,
score=nil,scoreText=nil,charge=nil,dunk=nil,placed=nil,bWas=false,zWas=false,
askAt=-999,stealAt=-999,knockAt=-999,blockAt=-999,swipe=-1,heardBasket=nil,
meterShow=nil,outFor=0}
FB.state=S
local H={sent=-999,dirty=false,deadFor=0,cover={team=0,til=0},outFor=0,
seq=0,lastText=nil}
FB.host=H
function FB.authority()
if OF.gamemodes==nil or type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(FB.mode)==true
end
local function G()
return ap()or 0
end
local function P()
local cF=gNetworkPlayers[0]
return cF~=nil and cF.globalIndex or 0
end
local N={red=1,blue=2}
local ak={[1]="red",[2]="blue"}
FB.TEAM_CODE,FB.CODE_TEAM=N,ak
local function O(gi)
if type(gi)~="number"or gi<0 then return nil end
return OF.util.local_from_global(gi)
end
FB.seat_of=O
local function J(aN)
if aN==nil or not OF.util.can_play(aN)then return nil end
if OF.gamemodes.role(aN)~=FB.ROLE then return nil end
local side=OF.teams.of(aN)
if N[side]==nil then
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return nil end
return"red"
end
return side
end
FB.side_of=J
function FB.attack_sign(side)
return side=="blue"and-1 or 1
end
function FB.hoop(cb)
local o=FB.origin()
return o.x+cb*FB.HOOP.x,o.y+FB.HOOP.y,o.z
end
function FB.shot_clock()
local pick=OF.gamemodes.option_now("shotclock")
if pick=="off"then return nil elseif pick=="long"then return 24 end
return 14
end
local ab={x=0,y=0,z=0}
FB.NOWHERE=ab
function FB.origin()
if S.origin~=nil then return S.origin end
local now=G()
if S.nowhereAt==now then return ab end
S.nowhereAt=now
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
if here==nil then return ab end
local c=modes.surveyed(here,"fbCentre")
if c==nil then return ab end
S.origin={x=c.x or 0,y=c.y or 0,z=c.z or 0,level=here.level,area=here.area or 1}
return S.origin
end
function FB.in_bounds(x,z,aB)
local o,C=FB.origin(),FB.COURT
aB=aB or 0
return math.abs(x-o.x)<=C.halfX+aB and math.abs(z-o.z)<=C.halfZ+aB
end
function FB.is_three(x,z,cc)
local o,C,cG=FB.origin(),FB.COURT,FB.HOOP
local cH,cd=cc*(x-o.x),z-o.z
local bW=math.sqrt(C.three*C.three-C.corner*C.corner)
if math.abs(cd)>=C.corner and cH>=cG.x-bW then return true end
local dx=cG.x-cH
return math.sqrt(dx*dx+cd*cd)>C.three
end
local function aq()
local b=OF.ball.new(0,FB.BALL_R,0,FB.BALL_R)
b.look=FB.LOOK
return b
end
function FB.ball()
if S.b==nil then S.b=aq()end
return S.b
end
FB.EDGE=99999
local PACK="%.0f %d %d %d %d %d %d %d %d %.0f %.0f %.0f %.0f %.0f %.0f"
local function edge(v)return OF.util.clamp(v,-FB.EDGE,FB.EDGE)end
function FB.pack()
local b=FB.ball()
return string.format(PACK,H.seq%100000,S.st,S.h,S.tm,S.kind,S.pts,S.sh,S.rb,S.serial%1000,
edge(b.x),edge(b.y),edge(b.z),math.floor(b.vx*10+0.5),math.floor(b.vy*10+0.5),
math.floor(b.vz*10+0.5))
end
function FB.unpack(text,into)
if type(text)~="string"then return false end
local v={}
for word in string.gmatch(text,"%S+")do v[#v+1]=tonumber(word)end
if#v<15 then return false end
for k=1,15 do
local x=v[k]
if x==nil or x~=x or x>1000000 or x<-1000000 then return false end
end
into.seq,into.st,into.h,into.tm=math.floor(v[1]),math.floor(v[2]),math.floor(v[3]),math.floor(v[4])
into.kind,into.pts,into.sh,into.rb=math.floor(v[5]),math.floor(v[6]),math.floor(v[7]),math.floor(v[8])
into.serial=math.floor(v[9])
local b=into.b
b.x,b.y,b.z=v[10],v[11],v[12]
b.vx,b.vy,b.vz=v[13]/10,v[14]/10,v[15]/10
b.grounded=false
return true
end
local U={"red","blue","clockAt","pos","hot","streakGi","streakN",
"basket","lastGi","lastPts","lastKind","lastTeam","call"}
FB.SCORE_FIELDS=U
function FB.new_score()
return{red=0,blue=0,clockAt=0,pos=0,hot=-1,streakGi=-1,
streakN=0,basket=0,lastGi=-1,lastPts=0,lastKind=0,lastTeam=0,
call=0}
end
function FB.pack_score(dq)
local parts={}
for i,k in ipairs(U)do parts[i]=string.format("%.0f",dq[k]or 0)end
return table.concat(parts," ")
end
function FB.unpack_score(text)
if type(text)~="string"then return nil end
local cI,i={},0
for word in string.gmatch(text,"%S+")do
i=i+1
local n=tonumber(word)
if n==nil or n~=n or i>#U then return nil end
cI[U[i]]=math.floor(n)
end
if i~=#U then return nil end
return cI
end
function FB.score()
if FB.authority()and H.score~=nil then return H.score end
local text=gGlobalSyncTable[FB.KEY_SCORE]
if text~=S.scoreText then
S.scoreText=text
S.score=FB.unpack_score(text)
end
return S.score or FB.new_score()
end
function FB.points()
local cJ=FB.score()
return cJ.red or 0,cJ.blue or 0
end
function FB.publish(now)
if not FB.authority()then return end
local aO,score=nil,nil
local every=S.st==FB.ST.HELD and FB.HELD_EVERY or FB.SEND_EVERY
if H.dirty or now-H.sent>=every then
H.sent,H.dirty=now,false
H.seq=H.seq+1
aO=FB.pack()
end
if H.score~=nil then
local text=FB.pack_score(H.score)
if text~=H.lastText then
H.lastText=text
score=text
end
end
if aO==nil and score==nil then return end
OF.gamemodes.room_publish(function()
if aO~=nil then OF.util.publish("ofM_BkBall",aO)end
if score~=nil then OF.util.publish("ofM_BkScore",score)end
end)
end
function FB.hear()
if FB.authority()then return end
local text=gGlobalSyncTable[FB.KEY_BALL]
if text==S.text then return end
S.text=text
local R={b=aq()}
if not FB.unpack(text,R)then return end
if S.mine~=nil and G()<S.mine.til and R.serial~=S.mine.serial then return end
S.mine=nil
local b=FB.ball()
S.seq,S.st,S.h,S.tm,S.kind,S.pts=R.seq,R.st,R.h,R.tm,R.kind,R.pts
S.sh,S.rb,S.serial=R.sh,R.rb,R.serial
b.x,b.y,b.z,b.vx,b.vy,b.vz=R.b.x,R.b.y,R.b.z,R.b.vx,R.b.vy,R.b.vz
b.grounded=false
end
local bb={material=FB.MATERIAL}
FB.WORLD=bb
function FB.rim_contact(b,cK,dr,cL)
local ce=FB.HOOP
local dx,dz=b.x-cK,b.z-cL
local d=math.sqrt(dx*dx+dz*dz)
local ux,uz=1,0
if d>0.001 then ux,uz=dx/d,dz/d end
local px,py,pz=cK+ux*ce.r,dr,cL+uz*ce.r
local cf,cg,ch=b.x-px,b.y-py,b.z-pz
local ax=math.sqrt(cf*cf+cg*cg+ch*ch)
local least=FB.BALL_R+ce.tube
if ax>=least or ax<0.001 then return nil end
local nx,ny,nz=cf/ax,cg/ax,ch/ax
local a3=least-ax
b.x,b.y,b.z=b.x+nx*a3,b.y+ny*a3,b.z+nz*a3
local into=OF.ball.rebound(b,nx,ny,nz,0.55,0.15,false)
if into~=nil and into>0 then return into end
return nil
end
function FB.glass_contact(b,aP,dt,du)
local Hh=FB.HOOP
local face=dt+aP*(Hh.board-Hh.boardThick)
local b8=aP*(face-b.x)
if b8>=FB.BALL_R or b8<-(Hh.boardThick+FB.BALL_R)then return nil end
if math.abs(b.z-du)>Hh.boardHalf+FB.BALL_R*0.5 then return nil end
local o=FB.origin()
if b.y<o.y+Hh.boardLo-FB.BALL_R*0.5 or b.y>o.y+Hh.boardHi+FB.BALL_R*0.5 then return nil end
b.x=face-aP*FB.BALL_R
local b9=aP*b.vx
if b9<=0 then return nil end
b.vx=-b.vx*0.62
b.vy,b.vz=b.vy*0.92,b.vz*0.92
return b9
end
function FB.near_hoop(b)
local o,ci=FB.origin(),FB.HOOP
for _,s in ipairs({-1,1})do
local dv=o.x+s*ci.x
if math.abs(b.x-dv)<200 and math.abs(b.z-o.z)<200 and b.y>o.y+ci.y-150
and b.y<o.y+ci.y+260 then
return s
end
end
return nil
end
FB.SUBSTEPS=4
function FB.step(b)
local s=FB.near_hoop(b)
if s==nil then return OF.ball.step(b,bb)end
local o,bX=FB.origin(),FB.HOOP
local cM,hy,cN=o.x+s*bX.x,o.y+bX.y,o.z
local bq={}
b.grounded=false
b.vy=b.vy-FB.MATERIAL.gravity
OF.ball.clamp(b,FB.MATERIAL.cap)
local n=FB.SUBSTEPS
for _=1,n do
local cj=b.y
b.x,b.y,b.z=b.x+b.vx/n,b.y+b.vy/n,b.z+b.vz/n
local r=FB.rim_contact(b,cM,hy,cN)
if r~=nil then bq.rim=math.max(bq.rim or 0,r)end
local g=FB.glass_contact(b,s,o.x,o.z)
if g~=nil then bq.glass=math.max(bq.glass or 0,g)end
local dx,dz=b.x-cM,b.z-cN
local bu=math.sqrt(dx*dx+dz*dz)
if cj>=hy and b.y<hy and bu<=bX.r-FB.BALL_R*0.45 then bq.through=s end
if b.y<hy and b.y>hy-90 and bu<bX.r then
b.vx,b.vz=b.vx*0.9,b.vz*0.9
if b.vy<-7 then b.vy=-7 end
end
end
b.turn=((b.turn or 0)+math.sqrt(b.vx*b.vx+b.vz*b.vz)/FB.BALL_R)%(2*math.pi)
return bq
end
function FB.solve(x,y,z,dw,dA,dB,n)
local g=FB.MATERIAL.gravity
n=math.max(1,n)
return(dw-x)/n,(dA-y+g*n*(n+1)/2)/n,(dB-z)/n
end
function FB.flight_frames(d)
local F=FB.FEEL
return math.floor(OF.util.clamp(F.flightBase+d/F.flightPer,F.flightMin,F.flightMax))
end
FB.phase={}
function FB.dribble_step(m)
local i=m.playerIndex or 0
local D=FB.DRIBBLE
local rate=1
local v=m.forwardVel or 0
if v>D.runAt then rate=OF.util.clamp(v/D.pace,1,D.most)end
FB.phase[i]=((FB.phase[i]or 0)+rate)%2000
end
function FB.dribble_frames(m,now)
local i=m.playerIndex or 0
if FB.phase[i]~=nil then return math.floor(FB.phase[i])end
local cO=gNetworkPlayers[i]
local dC=cO~=nil and cO.globalIndex or 0
return(now or G())+dC*3
end
FB.walked={}
function FB.hand_offset(m)
local i=m.playerIndex or 0
local w=FB.walked[i]
if w==nil or w.prev==nil or not OF.util.asks(OF.shooter,"hand_of")then return nil end
local cP,dD,dE=OF.shooter.hand_of(m)
if cP==nil then return nil end
return cP-w.prev.x,dD-w.prev.y,dE-w.prev.z
end
function FB.hands_offset(m)
local i=m.playerIndex or 0
local w=FB.walked[i]
if w==nil or w.prev==nil then return nil end
local opt=OF.util.optional
local ck=tonumber(opt("get_hand_foot_pos_x",nil,m,0))
local cl=tonumber(opt("get_hand_foot_pos_y",nil,m,0))
local cm=tonumber(opt("get_hand_foot_pos_z",nil,m,0))
local cn=tonumber(opt("get_hand_foot_pos_x",nil,m,1))
local by=tonumber(opt("get_hand_foot_pos_y",nil,m,1))
local co=tonumber(opt("get_hand_foot_pos_z",nil,m,1))
if ck==nil or cl==nil or cm==nil or cn==nil or by==nil or co==nil then return nil end
local ox,oy,oz=(ck+cn)*0.5-w.prev.x,(cl+by)*0.5-w.prev.y,(cm+co)*0.5-w.prev.z
if ox*ox+oy*oy+oz*oz>400*400 then return nil end
local cQ=math.sqrt((ck-cn)^2+(cl-by)^2+(cm-co)^2)
return ox,oy,oz,cQ
end
FB.HOLD={over={up=8,ahead=6},air={up=2,ahead=8}}
FB.HOLD_OF={[2]={over={up=2,ahead=30},air={up=0,ahead=28}}}
FB.HOLD_FALLBACK={over={up=150,ahead=26},air={up=90,ahead=34}}
function FB.held_point(m,ay)
if ay=="charge"or ay=="dunk"then ay="over"end
if ay~="air"then ay="over"end
local yaw=m.faceAngle.y or 0
local cR,cS=sins(yaw),coss(yaw)
local cT,dF,dG=FB.hands_offset(m)
if cT==nil then
local f=FB.HOLD_FALLBACK[ay]
return m.pos.x+cR*f.ahead,m.pos.y+f.up,m.pos.z+cS*f.ahead
end
local dH=m.character~=nil and tonumber(m.character.type)or 0
local own=FB.HOLD_OF[dH or 0]
local h=(own~=nil and own[ay])or FB.HOLD[ay]
local bw=m.marioObj~=nil and m.marioObj.header.gfx or nil
local k=(bw~=nil and bw.scale~=nil and bw.scale.y)or 1
return m.pos.x+cT+cR*h.ahead*k,m.pos.y+dF+h.up*k,m.pos.z+dG+cS*h.ahead*k
end
function FB.note_walked(m)
local i=m.playerIndex or 0
local w=FB.walked[i]or{}
w.prev=w.cur
w.cur={x=m.pos.x,y=m.pos.y,z=m.pos.z}
FB.walked[i]=w
end
function FB.carry_point(m,now,a4)
local F=FB.FEEL
local yaw=m.faceAngle.y or 0
local cU,cV=sins(yaw),coss(yaw)
local rx,rz=-cV,cU
if a4 then return FB.held_point(m,"over")end
local a5=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)
if a5 then return FB.held_point(m,"air")end
local frame=FB.dribble_frames(m,now)
local cW,dI,dJ=FB.hand_offset(m)
if cW~=nil then
local av=m.pos.y+FB.BALL_R
local aQ=m.pos.y+dI-FB.BALL_R-F.palm
local p=frame%10
local y
if p<3 then
local u=p/3
y=av+(aQ-av)*(1-(1-u)*(1-u))
elseif p<=8 then
y=aQ
else
local u=(p-8)/2
y=aQ+(av-aQ)*u*u
end
return m.pos.x+cW,math.max(av,y),m.pos.z+dJ
end
local beat=math.abs(math.sin(frame*F.beat))
local y=m.pos.y+FB.BALL_R+(F.hand-FB.BALL_R)*beat
return m.pos.x+cU*F.ahead+rx*F.aside,y,m.pos.z+cV*F.ahead+rz*F.aside
end
local function eh(x,z)
local o=FB.origin()
return x-o.x,z-o.z
end
function FB.members(side)
local out={}
for _,entry in ipairs(OF.util.connected_players())do
if J(entry.localIndex)==side then out[#out+1]=entry.localIndex end
end
return out
end
function FB.nearest(side,x,z)
local best,bd=nil,math.huge
for _,bx in ipairs(FB.members(side))do
local m=gMarioStates[bx]
if m~=nil then
local d=(m.pos.x-x)^2+(m.pos.z-z)^2
if d<bd then best,bd=bx,d end
end
end
return best
end
local function other(side)return side=="red"and"blue"or"red"end
FB.other=other
function FB.host_clock(code)
local cp=H.score
if cp==nil then return end
cp.pos=code or 0
cp.clockAt=math.min(999999,math.floor(OF.gamemodes.since_start()*10))
end
function FB.host_hand(bz,br)
local cX=gNetworkPlayers[bz]
local side=J(bz)
if cX==nil or side==nil then return false end
local code=N[side]
if H.score~=nil and H.score.pos~=code then FB.host_clock(code)end
S.st,S.h,S.tm,S.kind,S.pts,S.sh,S.rb=FB.ST.HELD,cX.globalIndex,code,FB.KIND.NONE,0,-1,0
local b=FB.ball()
b.vx,b.vy,b.vz=0,0,0
H.cover=br and{team=code,til=G()+FB.FEEL.cover}or{team=0,til=0}
H.dirty=true
return true
end
function FB.host_give(side,x,z)
local bA=FB.nearest(side,x,z)
if bA==nil then
FB.host_free(x,nil,z)
return false
end
return FB.host_hand(bA,true)
end
function FB.host_free(x,y,z,cq)
local o=FB.origin()
local b=FB.ball()
S.st,S.h,S.kind,S.pts,S.sh,S.rb=FB.ST.FREE,-1,FB.KIND.NONE,0,-1,0
b.x,b.y,b.z=x or o.x,y or(o.y+FB.BALL_R+4),z or o.z
b.vx,b.vy,b.vz,b.grounded=0,cq and 21 or 0,0,false
H.dirty=true
end
function FB.host_tipoff()
local o=FB.origin()
if o==ab then
H.tipWaiting=true
return false
end
H.tipWaiting=false
FB.host_free(o.x,o.y+190,o.z,true)
S.tm=0
FB.host_clock(0)
return true
end
local function ad(kind)
local cr=H.score
if cr==nil then return end
local count=math.floor((cr.call or 0)/100)+1
cr.call=(count%1000)*100+kind
end
FB.whistle=ad
function FB.host_basket(cs,ca)
local sc=H.score
if sc==nil then return nil end
local side=FB.attack_sign("red")==cs and"red"or"blue"
local code=N[side]
local aZ=2
if S.kind==FB.KIND.SHOT and S.tm==code and S.pts>0 then aZ=S.pts end
if ca=="goaltend"then aZ=math.max(2,S.pts)end
local aa=(S.tm==code and S.sh>=0)and S.sh or-1
sc[side]=math.min(999,(sc[side]or 0)+aZ)
if aa>=0 and aa==sc.streakGi then
sc.streakN=math.min(99,sc.streakN+1)
else
sc.streakGi,sc.streakN=aa,aa>=0 and 1 or 0
end
if sc.hot>=0 then
local aL=O(sc.hot)
local bs=aL~=nil and OF.teams.of(aL)or nil
if bs~=side then
sc.hot=-1
elseif aa==sc.hot then
H.hotLeft=(H.hotLeft or FB.FEEL.hotLasts)-1
if H.hotLeft<=0 then sc.hot=-1 end
end
elseif aa>=0 and sc.streakN>=FB.FEEL.hotAfter then
sc.hot=aa
H.hotLeft=FB.FEEL.hotLasts
end
sc.basket=(sc.basket+1)%100000
sc.lastGi,sc.lastPts,sc.lastTeam=aa,aZ,code
sc.lastKind=ca=="goaltend"and 4 or(S.kind==FB.KIND.DUNK and 3 or 1)
S.st,S.h,S.rb=FB.ST.DEAD,-1,0
H.deadFor=0
H.inbound=other(side)
H.dirty=true
return side,aZ
end
function FB.host_grab(dK)
local a6=O(dK)
local side=J(a6)
if side==nil then return false end
local free=S.st==FB.ST.FREE or(S.st==FB.ST.FLIGHT and(S.kind==FB.KIND.PASS or S.rb==1))
if not free then return false end
if H.lost~=nil and H.lost.team==N[side]and G()<H.lost.til then return false end
local m=gMarioStates[a6]
local b=FB.ball()
local F=FB.FEEL
local dx,dy,dz=b.x-m.pos.x,b.y-m.pos.y,b.z-m.pos.z
local bf=F.reachDive+F.slack
if dx*dx+dz*dz>bf*bf or dy<F.reachLow-F.slack or dy>F.reachHigh+F.slack then
return false
end
return FB.host_hand(a6,S.kind==FB.KIND.PASS and N[side]==S.tm)
end
function FB.host_throw(ct,kind,x,y,z,vx,vy,vz)
if S.st~=FB.ST.HELD or S.h~=ct then return false end
local bB=O(ct)
local side=J(bB)
if side==nil then return false end
local m=gMarioStates[bB]
local F=FB.FEEL
local aH=kind==FB.KIND.DUNK and(F.dunkReach+400)or 400
if(x-m.pos.x)^2+(z-m.pos.z)^2>aH*aH then
x,y,z=FB.carry_point(m,G(),false)
end
local speed=math.sqrt(vx*vx+vy*vy+vz*vz)
if speed>FB.MATERIAL.cap then
local k=FB.MATERIAL.cap/speed
vx,vy,vz=vx*k,vy*k,vz*k
end
local cu=FB.attack_sign(side)
S.st,S.h,S.sh,S.kind,S.rb=FB.ST.FLIGHT,-1,ct,kind,0
S.tm=N[side]
S.serial=(S.serial%999)+1
if kind==FB.KIND.SHOT then
S.pts=FB.is_three(m.pos.x,m.pos.z,cu)and 3 or 2
elseif kind==FB.KIND.DUNK then
S.pts=2
else
S.pts=0
end
local b=FB.ball()
b.x,b.y,b.z,b.vx,b.vy,b.vz,b.grounded=x,y,z,vx,vy,vz,false
H.dirty=true
return true
end
function FB.host_steal(dL)
if S.st~=FB.ST.HELD then return false end
local bC,a_=O(dL),O(S.h)
local side,aC=J(bC),J(a_)
if side==nil or aC==nil or side==aC then return false end
if H.cover.team==N[aC]and G()<H.cover.til then return false end
local m,h=gMarioStates[bC],gMarioStates[a_]
local dx,dz=m.pos.x-h.pos.x,m.pos.z-h.pos.z
local d=math.sqrt(dx*dx+dz*dz)
local F=FB.FEEL
if d>F.stealReach+80+F.slack+F.ahead+F.stealHand then return false end
local x,y,z=FB.carry_point(h,G(),false)
FB.host_free(x,y,z)
local b=FB.ball()
local k=d>1 and 1/d or 0
b.vx,b.vz,b.vy=dx*k*7,dz*k*7,12
S.tm=N[side]
H.lost={team=N[aC],til=G()+FB.FEEL.stealLock}
ad(3)
return true
end
function FB.host_knock(dM)
if S.st~=FB.ST.HELD then return false end
local bD,a0=O(dM),O(S.h)
local side,aR=J(bD),J(a0)
if side==nil or aR==nil or side==aR then return false end
local m,h=gMarioStates[bD],gMarioStates[a0]
local dx,dz=h.pos.x-m.pos.x,h.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>FB.FEEL.knock+FB.FEEL.slack then return false end
local x,y,z=FB.carry_point(h,G(),false)
FB.host_free(x,y+20,z)
local b=FB.ball()
local k=d>1 and 1/d or 0
b.vx,b.vz,b.vy=dx*k*9,dz*k*9,16
S.tm=N[side]
H.lost={team=N[aR],til=G()+FB.FEEL.stealLock}
ad(3)
return true
end
function FB.host_block(dN)
if S.st~=FB.ST.FLIGHT or S.kind~=FB.KIND.SHOT or S.rb==1 then return nil end
local bE=O(dN)
local side=J(bE)
if side==nil or N[side]==S.tm then return nil end
local m=gMarioStates[bE]
local b=FB.ball()
local dx,dy,dz=b.x-m.pos.x,b.y-(m.pos.y+150),b.z-m.pos.z
local bg=FB.FEEL.block+FB.FEEL.slack
if dx*dx+dy*dy+dz*dz>bg*bg*1.5 then return nil end
local aK=ak[S.tm]
local bF=FB.attack_sign(aK)
local dO,dP,dQ=FB.hoop(bF)
local near=math.sqrt((b.x-dO)^2+(b.z-dQ)^2)<FB.FEEL.goaltend
if b.vy<0 and near and b.y>dP-40 then
FB.host_basket(bF,"goaltend")
return"goaltend"
end
S.st,S.kind,S.pts,S.rb=FB.ST.FREE,FB.KIND.NONE,0,0
S.tm=N[side]
b.vx,b.vz,b.vy=-b.vx*0.35+(b.x-m.pos.x)*0.02,-b.vz*0.35+(b.z-m.pos.z)*0.02,-6
H.dirty=true
return"block"
end
function FB.shot_clock_over(side,b)
ad(1)
if FB.host_give(other(side),b.x,b.z)then
FB.host_clock(N[other(side)])
else
FB.host_clock(0)
end
end
function FB.host_frame(now)
if H.score==nil then H.score=FB.new_score()end
if H.tipWaiting then FB.host_tipoff()end
local o=FB.origin()
if o==ab then return end
local cv,F=H.score,FB.FEEL
local b=FB.ball()
if S.st==FB.ST.HELD then
local a7=O(S.h)
local m=a7~=nil and gMarioStates[a7]or nil
local side=J(a7)
if m==nil or side==nil then
FB.host_free(b.x,b.y,b.z)
else
b.x,b.y,b.z=FB.carry_point(m,now,false)
if not FB.in_bounds(m.pos.x,m.pos.z,0)and m.pos.y<o.y+40 then
H.outFor=H.outFor+1
if H.outFor>F.outFrames then
H.outFor=0
ad(2)
FB.host_give(other(side),m.pos.x,m.pos.z)
end
else
H.outFor=0
end
end
elseif S.st==FB.ST.DEAD then
FB.step(b)
H.deadFor=H.deadFor+1
if H.deadFor>=F.dead then
local side=H.inbound or"red"
local dR,_,dS=FB.hoop(-FB.attack_sign(side))
FB.host_give(side,dR,dS)
end
else
local ev=FB.step(b)
if ev.rim or ev.glass then
if S.kind==FB.KIND.SHOT and S.rb==0 then
S.rb=1
FB.host_clock(0)
end
H.dirty=true
end
if ev.through~=nil then
FB.host_basket(ev.through,"basket")
elseif ev.landed or ev.wall then
if S.st==FB.ST.FLIGHT then
S.st,S.kind,S.pts,S.rb=FB.ST.FREE,FB.KIND.NONE,0,0
H.dirty=true
end
if S.st==FB.ST.FREE and ev.landed and not FB.in_bounds(b.x,b.z,FB.BALL_R)then
ad(2)
FB.host_give(S.tm==1 and"blue"or"red",b.x,b.z)
end
end
if ev.out~=nil then FB.host_free(o.x,nil,o.z)end
end
local bh=FB.shot_clock()
if bh~=nil and cv.pos~=0 and S.st~=FB.ST.DEAD then
local left=bh-(OF.gamemodes.since_start()-(cv.clockAt or 0)/10)
if left<=0 and not(S.st==FB.ST.FLIGHT and S.kind==FB.KIND.SHOT)then
FB.shot_clock_over(ak[cv.pos],b)
end
end
FB.publish(now)
end
local function ae(data)
if not OF.util.is_host()then return nil end
if OF.gamemodes.current()~=FB.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local _,aI=OF.util.asked_by(data)
if aI==nil or aI~=data.g then return nil end
if not FB.authority()then
local f={}
for _,k in ipairs({"g","k","x","y","z","vx","vy","vz"})do f[k]=data[k]end
OF.gamemodes.hand_to_room(data.ofp,f)
return nil
end
return aI
end
OF.packet_kind(FB.PACKET_GRAB,{round=true,fields={g="gi"}},function(data)
local cY=ae(data)
if cY~=nil then FB.host_grab(cY)end
end)
OF.packet_kind(FB.PACKET_THROW,{round=true,fields={g="gi",k="int",x="finite",y="finite",
z="finite",vx="finite",vy="finite",vz="finite"}},function(data)
local cZ=ae(data)
if cZ~=nil then FB.host_throw(cZ,data.k,data.x,data.y,data.z,data.vx,data.vy,data.vz)end
end)
OF.packet_kind(FB.PACKET_STEAL,{round=true,fields={g="gi"}},function(data)
local c_=ae(data)
if c_~=nil then FB.host_steal(c_)end
end)
OF.packet_kind(FB.PACKET_BLOCK,{round=true,fields={g="gi"}},function(data)
local c0=ae(data)
if c0~=nil then FB.host_block(c0)end
end)
OF.packet_kind(FB.PACKET_KNOCK,{round=true,fields={g="gi"}},function(data)
local c1=ae(data)
if c1~=nil then FB.host_knock(c1)end
end)
local function aM(kind,data)
data.ofp,data.g=kind,P()
if FB.authority()then
if kind==FB.PACKET_GRAB then return FB.host_grab(data.g)end
if kind==FB.PACKET_THROW then
return FB.host_throw(data.g,data.k,data.x,data.y,data.z,data.vx,data.vy,data.vz)
end
if kind==FB.PACKET_STEAL then return FB.host_steal(data.g)end
if kind==FB.PACKET_KNOCK then return FB.host_knock(data.g)end
return FB.host_block(data.g)
end
return OF.util.send_to_host(OF.packet_stamp(data))
end
FB.ask=aM
function FB.mine()
return S.st==FB.ST.HELD and S.h==P()
end
function FB.pass_target(m)
local side=J(0)
if side==nil then return nil end
local F=FB.FEEL
local yaw=m.faceAngle.y or 0
local dT,dU=sins(yaw),coss(yaw)
local best,bi,near,bj=nil,-2,nil,math.huge
for _,bG in ipairs(FB.members(side))do
if bG~=0 then
local o=gMarioStates[bG]
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>1 and d<F.passMost and FB.in_bounds(o.pos.x,o.pos.z,0)then
local k=(dx*dT+dz*dU)/d
if k>F.passCone and k>bi then best,bi=o,k end
if d<bj then near,bj=o,d end
end
end
end
return best or near
end
function FB.meter_at(bk)
local dp=FB.FEEL.rise
if bk<=dp then return bk/dp,false end
if bk<=2*dp then return 2-bk/dp,false end
return 0,true
end
function FB.sweet_for(dV)
local c2=FB.score()
if c2.hot>=0 and c2.hot==dV then return FB.FEEL.sweetHot end
return FB.FEEL.sweet
end
function FB.quality(v,bl)
if v>=1-bl then return 1 end
return OF.util.clamp(v/(1-bl),0,1)*0.9
end
function FB.miss(m,quality,d)
local F=FB.FEEL
local a8=(1-quality)*(F.missBase+d*F.missPer)
local side=J(0)
if side~=nil then
local aD=math.huge
for _,cw in ipairs(FB.members(other(side)))do
local o=gMarioStates[cw]
local dd=math.sqrt((o.pos.x-m.pos.x)^2+(o.pos.z-m.pos.z)^2)
if dd<aD then aD=dd end
end
if aD<F.contest then
a8=a8+F.contestMiss*(1-aD/F.contest)*(quality>=1 and 0.5 or 1)
end
end
return a8
end
function FB.let_go(kind,x,y,z,c3,c4,c5)
local now=G()
if not FB.authority()then
local b=FB.ball()
S.st,S.h,S.kind,S.sh,S.rb=FB.ST.FLIGHT,-1,kind,P(),0
S.serial=(S.serial%999)+1
b.x,b.y,b.z,b.vx,b.vy,b.vz,b.grounded=x,y,z,c3,c4,c5,false
S.mine={til=now+20,serial=S.serial}
end
return aM(FB.PACKET_THROW,{k=kind,x=math.floor(x),y=math.floor(y),z=math.floor(z),
vx=math.floor(c3*10)/10,vy=math.floor(c4*10)/10,vz=math.floor(c5*10)/10})~=false
end
function FB.shoot(m,v)
local side=J(0)
if side==nil then return false end
local bH=FB.attack_sign(side)
local c6,dW,c7=FB.hoop(bH)
local x,y,z=FB.carry_point(m,G(),true)
local d=math.sqrt((c6-x)^2+(c7-z)^2)
local q=FB.quality(v,FB.sweet_for(P()))
local bI=FB.miss(m,q,d)
local a=math.random()*2*math.pi
local dX,dY=c6+math.cos(a)*bI,c7+math.sin(a)*bI
local dZ,d_,d0=FB.solve(x,y,z,dX,dW+2,dY,FB.flight_frames(d))
S.lastShot={q=q,at=G(),three=FB.is_three(m.pos.x,m.pos.z,bH)}
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
return FB.let_go(FB.KIND.SHOT,x,y,z,dZ,d_,d0)
end
function FB.on_clip(m,fn,kind)
if S.throwing~=nil and G()-S.throwing<30 then return false end
S.throwing=G()
local function release(at)
S.throwing=nil
if not FB.mine()then return false end
return fn(at)
end
if OF.util.asks(OF.throws,"start")then
return OF.throws.start(m,kind or"hoop_shot","hoopball",release)
end
return release(nil)
end
function FB.throwing(m)
local cx=OF.throws
if cx==nil or type(cx.mine)~="function"or not cx.mine(m.action)then return false end
local k=cx.unpack(m.actionArg)
return k==cx.BY_KEY["hoop_shot"]or k==cx.BY_KEY["hoop_pass"]or k==cx.BY_KEY["dodge"]
end
function FB.pass(m)
local F=FB.FEEL
local x,y,z=FB.carry_point(m,G(),false)
y=math.max(y,m.pos.y+90)
local al=FB.pass_target(m)
local tx,ty,tz
if al~=nil then
local d=math.sqrt((al.pos.x-x)^2+(al.pos.z-z)^2)
local t=d/F.passSpeed
tx,tz=al.pos.x+(al.vel.x or 0)*t*0.6,al.pos.z+(al.vel.z or 0)*t*0.6
ty=al.pos.y+100
else
local yaw=m.faceAngle.y or 0
tx,ty,tz=x+sins(yaw)*F.passLob,m.pos.y+60,z+coss(yaw)*F.passLob
end
local d=math.sqrt((tx-x)^2+(tz-z)^2)
local n=math.max(6,math.floor(d/F.passSpeed+0.5))
local d1,d2,d3=FB.solve(x,y,z,tx,ty,tz,n)
OF.gamemodes.round_sound(SOUND_ACTION_THROW)
return FB.let_go(FB.KIND.PASS,x,y,z,d1,d2,d3)
end
function FB.dunk_sign(m)
local side=J(0)
if side==nil then return nil end
local bJ=FB.attack_sign(side)
local d4,c8,d5=FB.hoop(bJ)
local d=math.sqrt((d4-m.pos.x)^2+(d5-m.pos.z)^2)
if d>FB.FEEL.dunkReach or d<FB.FEEL.dunkLeast then return nil end
if m.pos.y>c8+60 then return nil end
if m.pos.y+FB.FEEL.dunkHands<c8-FB.FEEL.dunkBelow then return nil end
return bJ
end
function FB.start_dunk(m,bK)
local F=FB.FEEL
local c9,ei,da=FB.hoop(bK)
local dx,dz=m.pos.x-c9,m.pos.z-da
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local d6,d7=c9+dx/d*F.dunkFront,da+dz/d*F.dunkFront
local a9=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)
local frames=F.dunkFrames
if not a9 then
set_mario_action(m,ACT_JUMP,0)
m.vel.y=F.dunkVy
else
frames=math.max(4,math.floor(F.dunkFrames*0.6))
if m.vel.y<20 then m.vel.y=24 end
end
S.dunk={at=G(),sign=bK,tx=d6,tz=d7,frames=frames,slam=nil,y0=m.pos.y,
vy=m.vel.y}
OF.gamemodes.round_sound(SOUND_MARIO_HOOHOO or SOUND_ACTION_TERRAIN_JUMP)
return true
end
function FB.drive_dunk(m)
local D=S.dunk
if D==nil then return nil end
local F=FB.FEEL
local now=G()
local hx,cy,hz=FB.hoop(D.sign)
if D.slam==nil then
if not FB.mine()then
S.dunk=nil
return nil
end
local bL=now-D.at
local left=math.max(1,D.frames-bL)
local dx,dz=D.tx-m.pos.x,D.tz-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
local yaw=math.floor(math.atan(hx-m.pos.x,hz-m.pos.z)*32768/math.pi)%65536
m.faceAngle.y=yaw
if d>2 then
m.vel.x,m.vel.z=dx/left,dz/left
m.forwardVel=d/left
end
local t=bL+1
m.pos.y,m.vel.y=math.max(m.pos.y,D.y0+D.vy*t-2*t*t),D.vy-4*t
local bY=m.pos.y+150
if bL>=D.frames or(d<40 and bY>=cy-10)then
D.slam,D.hangAt=now,now
local d8,by,d9=hx,cy+FB.BALL_R+12,hz
FB.let_go(FB.KIND.DUNK,d8,by,d9,(hx-m.pos.x)*0.01,-14,(hz-m.pos.z)*0.01)
OF.gamemodes.round_sound(SOUND_GENERAL_METAL_POUND or SOUND_ACTION_METAL_BONK)
return"slam"
end
return"air"
end
if now-D.hangAt<F.hang then
m.pos.x,m.pos.z=D.tx,D.tz
m.pos.y=math.max(cy-150,m.pos.y-30)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
return"hang"
end
S.dunk=nil
return"done"
end
function FB.near_ball(m)
local free=S.st==FB.ST.FREE or(S.st==FB.ST.FLIGHT and(S.kind==FB.KIND.PASS or S.rb==1))
if not free or J(0)==nil then return false end
if S.st==FB.ST.FLIGHT and S.sh==P()and S.kind==FB.KIND.PASS then return false end
local F=FB.FEEL
local b=FB.ball()
local aE=(m.action==ACT_DIVE or m.action==ACT_DIVE_SLIDE)and F.reachDive or F.reach
aE=aE+FB.BALL_R
local dx,dy,dz=b.x-m.pos.x,b.y-m.pos.y,b.z-m.pos.z
return dx*dx+dz*dz<=aE*aE and dy>=F.reachLow and dy<=F.reachHigh
end
local am={}
do
for _,name in ipairs({"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_DIVE"})do
local a=_G[name]
if type(a)=="number"then am[a]=true end
end
end
FB.PUNCHES=am
function FB.defend(m,now)
local side=J(0)
if side==nil then return nil end
local F=FB.FEEL
if S.st==FB.ST.HELD and S.h~=P()then
local aJ=O(S.h)
local h=aJ~=nil and gMarioStates[aJ]or nil
if h~=nil and J(aJ)~=side then
local dx,dz=h.pos.x-m.pos.x,h.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
local bM=F.stealFrames+(m.action==ACT_DIVE and F.stealDive or 0)
if am[m.action]and(m.actionTimer or 0)<=bM and now-S.stealAt>F.stealWait
and S.swipe==-1 then
local bZ=F.stealReach+(m.action==ACT_DIVE and 60 or 0)+40
if d<bZ or FB.swipe_meets(m,h,now)then
S.stealAt=now
S.swipe=1
aM(FB.PACKET_STEAL,{})
return"steal"
end
end
if m.action==ACT_GROUND_POUND_LAND and now-S.knockAt>30 and d<F.knock then
S.knockAt=now
aM(FB.PACKET_KNOCK,{})
return"knock"
end
end
end
if S.st==FB.ST.FLIGHT and S.kind==FB.KIND.SHOT and S.rb==0 and S.tm~=N[side]
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)and now-S.blockAt>20 then
local b=FB.ball()
local dx,dy,dz=b.x-m.pos.x,b.y-(m.pos.y+150),b.z-m.pos.z
if dx*dx+dy*dy+dz*dz<F.block*F.block then
S.blockAt=now
aM(FB.PACKET_BLOCK,{})
return"block"
end
end
if not am[m.action]then S.swipe=-1 end
return nil
end
function FB.swipe_meets(m,h,now)
local F=FB.FEEL
local yaw=m.faceAngle.y or 0
local fx,fz=sins(yaw),coss(yaw)
local ea,eb=-fz,fx
local dive=m.action==ACT_DIVE
local out=F.stealHand+F.stealLunge+(dive and 60 or 0)
local r=F.stealBall+FB.BALL_R+(dive and 50 or 0)
local ec=m.pos.y+70
local balls=FB.swipe_balls(h,now)
for _,side in ipairs({0,F.stealSide,-F.stealSide})do
local db,de=m.pos.x+ea*side,m.pos.z+eb*side
for k=1,#balls,3 do
local df,by,dg=balls[k],balls[k+1],balls[k+2]
if math.abs(by-ec)<=F.stealHigh+(dive and 40 or 0)then
local t=OF.util.clamp((df-db)*fx+(dg-de)*fz,0,out)
local ed,ee=db+fx*t,de+fz*t
if(df-ed)^2+(dg-ee)^2<r*r then return true end
end
end
end
return false
end
local X={}
function FB.swipe_balls(h,now)
local F=FB.FEEL
local n=0
local function add(x,y,z)
if type(x)~="number"then return end
X[n+1],X[n+2],X[n+3]=x,y,z
n=n+3
end
local dh,by,di=FB.carry_point(h,now,false)
add(dh,by,di)
local d=FB.ball_drawn()
if d~=nil then add(d.x,d.y,d.z)end
local v=h.vel
if v~=nil then
add(dh-(v.x or 0)*F.stealLag,by,di-(v.z or 0)*F.stealLag)
end
for k=#X,n+1,-1 do X[k]=nil end
return X
end
function FB.ball_drawn()
if S.b==nil or S.at==nil or type(S.at.x)~="number"then return nil end
return S.at
end
local mode={
key="fastbreak",
name="Basketball",
blurb="basketball on foot - dribble, pass, shoot, dunk",
blurbTeams="basketball on foot - dribble, pass, shoot, dunk",
how="Two sides, one ball, a hoop at each end of The Hardwood.\n"
.."Hold B to fill the meter, let go to shoot - top window is clean.\n"
.."B at the rim in a triple jump dunks; Z passes to the mate you face.\n"
.."No ball: B steals, jump to block, ground pound knocks it loose.\n"
.."2 inside the arc, 3 outside. The ring round the feet has the ball.",
aims={[FB.ROLE]="Score at the far hoop - stop them at yours."},
minPlayers=2,
sidesFrom=2,
teams="always",
symmetric=true,
contract={
syncKeys={"ofM_BkBall","ofM_BkScore"},
late="play",
leaves=function(aS,why)return FB.leaves(aS,why)end,
death="fake",
respawn="base",
emotes="wheel",
victory="stand",
endStats={"Points"},
teamScore=true,
controls={
{button="Stick",text="Move - dribble with the ball"},
{button="Hold B",text="Fill the meter, let go to shoot; at the rim: dunk. No ball: steal"},
{button="A",text="Jump - block a shot, rebound; a shot let go up there is a jump shot"},
{button="Z",text="Pass; in the air: pound the ball loose"},
},
rules="Two sides, one ball, a hoop at each end of The Hardwood. Hold B to fill the meter and let go "
.."to shoot - the top window is clean; at the rim in a triple jump you dunk. Without the ball: "
.."B steals, jump to block. 2 inside the arc, 3 outside. First to the target wins.",
},
maps={},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_SOLID or 1}},
tagRule="team",
defaultLimit=300,
music=SEQ_EVENT_MERRY_GO_ROUND,
target={name="points to win",asks="How many points win the round",
default=21,min=5,max=99,step=1},
pointBanner="BASKET",
options={
{key="shotclock",name="Shot clock",
help="how long a side may keep the ball before it must shoot",
choices={
{key="short",name="14 seconds",help="fast and busy"},
{key="long",name="24 seconds",help="time to set it up"},
{key="off",name="off",help="keep it as long as you like"},
}},
},
}
FB.mode=mode
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,FB.ROLE)
end
S.origin=nil
H.score=FB.new_score()
H.seq,H.lastText,H.inbound,H.hotLeft=0,nil,nil,nil
H.cover,H.lost={team=0,til=0},nil
FB.host_tipoff()
if OF.util.is_host()then
OF.util.publish("ofM_BkBall",FB.pack())
OF.util.publish("ofM_BkScore",FB.pack_score(H.score))
end
return true
end
function mode.on_start()
S.origin,S.mine,S.text,S.scoreText,S.score=nil,nil,nil,nil,nil
S.charge,S.dunk,S.placed,S.bWas,S.zWas=nil,nil,nil,false,false
S.askAt,S.stealAt,S.knockAt,S.blockAt,S.swipe=-999,-999,-999,-999,-1
S.heardBasket,S.heardCall,S.lastShot,S.outFor=nil,nil,nil,0
if not OF.util.is_host()and not FB.authority()then
S.b=nil
S.st,S.h=FB.ST.FREE,-1
end
end
function mode.late_join(aT)
local _=aT
return FB.ROLE
end
function FB.leaves(ah,why)
local _=why
if not FB.authority()then return false end
local np=ah~=nil and gNetworkPlayers[ah]or nil
local bt=H.score
if np~=nil and bt~=nil then
if bt.hot==np.globalIndex then bt.hot=-1 end
if bt.streakGi==np.globalIndex then bt.streakGi,bt.streakN=-1,0 end
end
if np==nil or S.st~=FB.ST.HELD or S.h~=np.globalIndex then return false end
local m=gMarioStates[ah]
if m~=nil and m.pos~=nil then
FB.host_free(m.pos.x,m.pos.y+FB.BALL_R+40,m.pos.z)
end
return true
end
function mode.end_stat(key,aU)
if key~="Points"then return nil end
return OF.util.row_score(gPlayerSyncTable[aU])
end
function mode.team_home(side)
local o=FB.origin()
return{x=o.x-FB.attack_sign(side)*900*FB.SCALE,y=o.y,z=o.z,level=o.level,area=o.area}
end
function mode.may_attack(ba,bN)
local _=ba
local _v=bN
return false
end
FB.SUB={}
do
local function sub(name,into)
local a,b=_G[name],_G[into]
if type(a)=="number"and type(b)=="number"then FB.SUB[a]=b end
end
sub("ACT_PUNCHING","ACT_IDLE")
sub("ACT_MOVE_PUNCHING","ACT_WALKING")
sub("ACT_JUMP_KICK","ACT_FREEFALL")
sub("ACT_DIVE","ACT_FREEFALL")
sub("ACT_SLIDE_KICK","ACT_WALKING")
sub("ACT_GROUND_POUND","ACT_FREEFALL")
sub("ACT_CROUCH_SLIDE","ACT_WALKING")
sub("ACT_START_CROUCHING","ACT_IDLE")
sub("ACT_CROUCHING","ACT_IDLE")
sub("ACT_LONG_JUMP","ACT_JUMP")
end
local function az(m)
if m==nil or m.playerIndex~=0 then return false end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
return J(0)~=nil
end
FB.NO_GRAB={}
for _,name in ipairs({"ACT_LEDGE_GRAB","ACT_START_HANGING","ACT_HANGING","ACT_HANG_MOVING"})do
if type(_G[name])=="number"then FB.NO_GRAB[_G[name]]=true end
end
function FB.instead_of(m,a1)
if not az(m)then return nil end
if FB.NO_GRAB[a1]then
m.forwardVel=-12
return ACT_SOFT_BONK
end
if not FB.mine()then return nil end
return FB.SUB[a1]
end
OF.gamemodes.hook(mode,HOOK_BEFORE_SET_MARIO_ACTION,function(m,bO)
return FB.instead_of(m,bO)
end)
function FB.press(m,b_,b0,b1)
local now=G()
if not FB.mine()then
S.charge=nil
return nil
end
if S.dunk~=nil then return"dunk"end
if S.throwing~=nil and now-S.throwing<30 then return"throwing"end
if S.charge~=nil then
local v,b2=FB.meter_at(now-S.charge.at)
if not b_ or b2 then
S.charge=nil
S.meterShow={v=v,at=now,sweet=FB.sweet_for(P())}
FB.on_clip(m,function()return FB.shoot(gMarioStates[0],v)end)
return"shot"
end
return"charge"
end
if b0 then
local bP=FB.dunk_sign(m)
if bP~=nil then
FB.start_dunk(m,bP)
return"dunk"
end
S.charge={at=now}
return"charge"
end
if b1 then
FB.on_clip(m,function()return FB.pass(gMarioStates[0])end,"hoop_pass")
return"pass"
end
return nil
end
function mode.before_mario_update(m)
if not az(m)or m.controller==nil then return end
if OF.util.menu_has_screen()then return end
local B,Z=B_BUTTON or 0x4000,Z_TRIG or 0x2000
local aV=OF.util.has_flag(m.controller.buttonDown or 0,B)
local bn=OF.util.has_flag(m.controller.buttonDown or 0,Z)
local b3,b4=aV and not S.bWas,bn and not S.zWas
S.bWas,S.zWas=aV,bn
if FB.mine()or S.dunk~=nil then
FB.press(m,aV,b3,b4)
if OF.util.asks(OF.input,"take")then
OF.input.take(m,B)
OF.input.take(m,Z)
end
if S.charge~=nil and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)then
m.forwardVel=math.min(m.forwardVel or 0,6)
end
else
S.charge=nil
end
end
function FB.spot_for(side)
local o=FB.origin()
local mine=1
local ef=P()
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 and OF.teams.of(entry.localIndex)==side and entry.np~=nil
and entry.np.globalIndex<ef then
mine=mine+1
end
end
local key=FB.attack_sign(side)>0 and"fbRed"or"fbBlue"
local list=OF.gamemodes.surveyed_list({level=o.level,area=o.area},key,8)
local sp=list~=nil and list[(mine-1)%math.max(1,#list)+1]or nil
if sp~=nil then
return{x=sp.x,y=sp.y,z=sp.z,yaw=math.floor((sp.yaw or 0)*65536/360)%65536}
end
local g=-FB.attack_sign(side)
return{x=o.x+g*800*FB.SCALE,y=o.y,z=o.z+((mine-1)%4-1.5)*350*FB.SCALE,yaw=g>0 and 0xC000 or 0x4000}
end
local function stand(m,bQ)
m.pos.x,m.pos.y,m.pos.z=bQ.x,bQ.y+10,bQ.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=bQ.yaw
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=bQ.yaw end
set_mario_action(m,ACT_IDLE,0)
end
function FB.place()
if S.placed then return false end
local side=J(0)
local m=gMarioStates[0]
if side==nil or m==nil or FB.origin().level==nil then return false end
if OF.util.asks(OF.gamemodes,"in_place_room")and not OF.gamemodes.in_place_room(FB.origin())then
return false
end
S.placed=true
S.charge,S.dunk=nil,nil
stand(m,FB.spot_for(side))
return true
end
function mode.scenery()
local aF=OF.gamemodes.state()
if aF~=OF.gamemodes.ACTIVE and aF~=OF.gamemodes.COUNTDOWN then return end
local now=G()
FB.hear()
if aF==OF.gamemodes.COUNTDOWN then
FB.place()
end
if aF==OF.gamemodes.ACTIVE then
if FB.authority()then
if H.score==nil then H.score=FB.unpack_score(gGlobalSyncTable[FB.KEY_SCORE])or FB.new_score()end
FB.host_frame(now)
elseif S.st~=FB.ST.HELD then
FB.step(FB.ball())
end
end
FB.draw(now)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local side=J(0)
if side==nil or FB.origin().level==nil then return end
local m=gMarioStates[0]
if m==nil then return end
local now=G()
if not S.placed then FB.place()end
if not FB.mine()and FB.near_ball(m)and now-S.askAt>6 then
S.askAt=now
aM(FB.PACKET_GRAB,{})
end
FB.defend(m,now)
FB.hear_basket()
end
function FB.hear_basket()
local ai=FB.score()
if S.heardBasket==nil then
S.heardBasket,S.heardCall=ai.basket,ai.call
return nil
end
local bR=nil
if ai.call~=S.heardCall then
S.heardCall=ai.call
local kind=ai.call%100
local text=({"SHOT CLOCK","OUT OF BOUNDS"})[kind]
if text~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t(text),nil,{quiet=false})
end
if kind==3 then OF.gamemodes.round_sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)end
bR=text
end
if ai.basket==S.heardBasket then return bR end
S.heardBasket=ai.basket
local me=P()
if ai.lastGi==me and ai.lastGi>=0 then
local row=gPlayerSyncTable[0]
local had=OF.util.asks(OF.util,"row_score")and OF.util.row_score(row)or 0
OF.util.publish_row(0,"ofScore",had+ai.lastPts)
end
local side=J(0)
local cz=side~=nil and N[side]==ai.lastTeam
local word=ai.lastKind==3 and"SLAM DUNK"or(ai.lastKind==4 and"GOALTENDING"
or(ai.lastPts>=3 and"THREE"or"BASKET"))
if OF.util.asks(OF.hud,"banner")then
if word~="BASKET"then
OF.hud.banner("call",OF.lang.t(word),OF.lang.fill("+@",tostring(ai.lastPts)),
{quiet=not cz})
end
if ai.hot>=0 and ai.hot==ai.lastGi and ai.streakN==FB.FEEL.hotAfter then
OF.hud.banner("medal",OF.lang.t("HOT HAND"),OF.lang.t("the window is wider"),{})
end
end
OF.gamemodes.round_sound(SOUND_GENERAL_SWISH_AIR or SOUND_ACTION_KEY_SWISH)
return word
end
function FB.draw(now)
if S.b==nil then
OF.ball.hide("fbball")
return
end
local b,at=S.b,S.at
local k=0.6
if S.st==FB.ST.HELD then
local aW=O(S.h)
local m=aW~=nil and gMarioStates[aW]or nil
if m~=nil and FB.throwing(m)then
OF.ball.hide("fbball")
return
end
if m~=nil then
local x,y,z=FB.carry_point(m,now,aW==0 and S.charge~=nil)
if aW==0 and S.dunk~=nil then x,y,z=FB.held_point(m,"dunk")end
b.x,b.y,b.z=x,y,z
k=1
end
end
at.x,at.y,at.z=at.x+(b.x-at.x)*k,at.y+(b.y-at.y)*k,at.z+(b.z-at.z)*k
OF.ball.draw("fbball",b,at,FB.LOOK)
local cA=FB.score()
local hot=cA.hot>=0 and((S.st==FB.ST.HELD and S.h==cA.hot)or(S.st==FB.ST.FLIGHT and S.sh==cA.hot))
if hot and E_MODEL_RED_FLAME~=nil then
local f=OF.gamemodes.show_token("fbflame",E_MODEL_RED_FLAME,{x=at.x,y=at.y+10,z=at.z})
if f~=nil then OF.util.optional("obj_scale",nil,f,0.7)end
else
OF.gamemodes.hide_token("fbflame")
end
end
FB.CARRY={}
do
local function aw(bS,cB)
local a,b=_G[bS],_G[cB]
if type(a)=="number"and type(b)=="number"then FB.CARRY[a]=b end
end
aw("ACT_IDLE","MARIO_ANIM_IDLE_WITH_LIGHT_OBJ")
aw("ACT_WALKING","MARIO_ANIM_WALK_WITH_LIGHT_OBJ")
aw("ACT_DECELERATING","MARIO_ANIM_WALK_WITH_LIGHT_OBJ")
aw("ACT_JUMP","MARIO_ANIM_JUMP_WITH_LIGHT_OBJ")
aw("ACT_FREEFALL","MARIO_ANIM_FALL_WITH_LIGHT_OBJ")
end
FB.DRIBBLE={run="of_fb_dribble_run",stand="of_fb_dribble_stand",aim="of_fb_aim",runAt=6,
pace=20,most=1.8}
FB.dribbling={}
function FB.dribble_wear(m)
local i=m.playerIndex or 0
local holds=S.st==FB.ST.HELD and O(S.h)==i and not FB.throwing(m)
and not(i==0 and S.dunk~=nil)
and not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)
and((i==0 and S.charge~=nil)or m.action==ACT_IDLE or m.action==ACT_WALKING or m.action==ACT_DECELERATING
or m.action==ACT_BRAKING or m.action==ACT_TURNING_AROUND or m.action==ACT_FINISH_TURNING_AROUND
or m.action==ACT_JUMP_LAND_STOP or m.action==ACT_FREEFALL_LAND_STOP)
local A=OF.anim
if not holds or A==nil or type(A.mode_wear)~="function"then
if FB.dribbling[i]then
FB.dribbling[i]=nil
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
end
return nil
end
local D=FB.DRIBBLE
local name=(m.forwardVel or 0)>D.runAt and D.run or D.stand
if i==0 and S.charge~=nil then name=D.aim end
if A.mode_wear(m,name,FB.dribble_frames(m,G())%20)then FB.dribbling[i]=name end
return name
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
if m==nil or OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
FB.dribble_step(m)
FB.note_walked(m)
if FB.dribble_wear(m)~=nil and m.marioBodyState~=nil then
local t=m.marioBodyState.torsoAngle
t.x,t.z=0,0
end
if m.playerIndex~=0 then return end
if S.dunk==nil and FB.dunkWorn then
FB.dunkWorn=nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
if S.dunk~=nil then
local what=FB.drive_dunk(m)
local A=OF.anim
if what=="air"and A~=nil and type(A.mode_wear)=="function"then
if A.mode_wear(m,FB.DRIBBLE.aim,0)then FB.dunkWorn=true end
elseif FB.dunkWorn then
FB.dunkWorn=nil
if A~=nil and type(A.let_go)=="function"then A.let_go(m)end
end
if what=="hang"and _G["MARIO_ANIM_HANG_ON_CEILING"]~=nil then
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_HANG_ON_CEILING)
end
return
end
local up=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)
if(S.charge~=nil or up)and FB.mine()and FB.dribbling[0]==nil and not FB.throwing(m)then
local bT,b5=OF.ball.carry_clip(m,FB.CARRY)
if bT~=nil then OF.ball.wear_carry(m,bT,b5)end
end
end)
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local red,blue=FB.points()
local target=OF.gamemodes.target_for(mode.key)or 21
if red>=target or blue>=target then
OF.gamemodes.room_finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
end
function mode.overtime()
local red,blue=FB.points()
return red==blue
end
function mode.still_winnable()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
function mode.on_timeout()
local red,blue=FB.points()
if red==blue then
OF.gamemodes.finish("Time - a draw at @ each.",nil,red)
return
end
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
function mode.terms()
local target=OF.gamemodes.target_for and OF.gamemodes.target_for(mode.key)or 21
local bo=OF.gamemodes.option_showing(mode.key,"shotclock")
local cC=bo=="off"and"no shot clock"or(bo=="long"and"24-second shot clock"
or"14-second shot clock")
return OF.lang.fill("first to @ points, @",tostring(target),cC)
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)
local red,blue=FB.points()
return key=="red"and red or blue
end,OF.gamemodes.target_for(mode.key))
end
mode.target_now=function()return OF.gamemodes.target_for(mode.key)end
function mode.standing(aX)
if not OF.util.can_play(aX)then return"AWAY"end
return nil
end
function mode.pauseControls()
return{
{"move","Move - dribble with the ball"},
{"jump","Jump - block a shot, rebound; a shot let go up there is a jump shot"},
{"attack","Hold to fill the meter, let go to shoot; at the rim: dunk. No ball: steal"},
{"crouch","Pass; in the air: pound the ball loose"},
{"camera","Camera"},
}
end
function mode.targets(bU)
local _=bU
if S.b==nil then return nil end
if S.st==FB.ST.HELD then
local aY=O(S.h)
if aY==0 then return nil end
if aY~=nil then
return{OF.ball.carrier_target("fbcarrier",aY,J(aY))}
end
end
return{{id="ball",pos={x=S.at.x,y=S.at.y,z=S.at.z},label="Ball",
tone="target",priority=80,compass="offscreen"}}
end
function FB.shot_left()
local bp=FB.shot_clock()
local dj=FB.score()
if bp==nil or dj.pos==0 then return nil end
return math.max(0,bp-(OF.gamemodes.since_start()-(dj.clockAt or 0)/10))
end
FB.CLOCK_WORD="SHOT"
function FB.draw_clock_plate()
local ag=OF.hud
if ag==nil or not OF.util.asks(ag,"plate")then return end
local sw=ag.screen()
local top=(ag.MARGIN or 16)+(ag.ROUND_TOP_H or 64)+10
if FB.shot_clock()==nil then return end
local left=FB.shot_left()
local b6=FB.score()
local word=left~=nil and string.format("%.0f",math.ceil(left))or"--"
local label=OF.lang.t(FB.CLOCK_WORD)
local b7=OF.util.asks(ag,"ink_width")and ag.ink_width(label,"body")or 120
local cD=OF.util.asks(ag,"digits_width")and ag.digits_width("88","title")or 40
local w,h=math.floor(12+b7+22+cD+14),40
local x=math.floor(sw/2-w/2)
ag.plate(x,top,w,h,{alpha=0.92})
ag.text_mid(label,x+12,top+h/2,"body","ink2",255,"left")
local cE=(left~=nil and left<=5)and"warn"or"accent"
ag.digits_mid(word,x+w-14,top+h/2,"title",cE,255,"right")
if b6.pos~=0 then
ag.rect(x+2,top+h-4,w-4,3,b6.pos==1 and"red"or"blue",230)
end
if left~=nil and b6.pos~=0 then
local side=J(0)
if side~=nil and N[side]==b6.pos and OF.gamemodes.cue~=nil then
OF.gamemodes.cue("tick",nil,nil,math.ceil(left))
end
end
end
function FB.draw_meter()
local ao=OF.hud
if ao==nil or not OF.util.asks(ao,"plate")then return end
local now=G()
local v,aG,after=nil,FB.sweet_for(P()),nil
if S.charge~=nil then
v=FB.meter_at(now-S.charge.at)
elseif S.meterShow~=nil and now-S.meterShow.at<24 then
v,aG,after=S.meterShow.v,S.meterShow.sweet,now-S.meterShow.at
end
if v==nil then return end
local eg,sh=ao.screen()
local w,h=40,200
local x=math.floor(eg/2+120)
local y=math.floor(sh/2-h/2)
local aj=after~=nil and(1-after/24)or 1
ao.plate(x-6,y-6,w+12,h+12,{alpha=0.9*aj})
ao.rect(x,y,w,h,"shade",220*aj)
local bV=math.floor(h*v)
local clean=v>=1-aG
ao.rect(x,y+h-bV,w,bV,clean and"accent"or"ink2",240*aj)
ao.rect(x-4,y,w+8,math.max(2,math.floor(h*aG)),"accent",120*aj)
ao.rect(x-4,y+math.floor(h*aG),w+8,2,"accent",255*aj)
ao.text_mid(OF.lang.t("SHOT"),x+w/2,y-22,"body","ink2",255*aj,"center")
if after~=nil then
local word=clean and"CLEAN"or(v>0.7 and"GOOD"or"OFF")
ao.text_mid(OF.lang.t(word),x+w+14,y+h/2,"body",clean and"accent"or"ink",255*aj,"left")
end
end
function mode.hud()
local side=J(0)
FB.draw_clock_plate()
FB.draw_meter()
if side==nil or not OF.util.asks(OF.hud,"state_line")then return end
if FB.mine()then
local text=FB.dunk_sign(gMarioStates[0])~=nil and"B - dunk it"or"Hold B - shoot - Z - pass"
OF.hud.state_line("ball",OF.lang.t(text),{prio=60,tone="accent"})
end
end
function mode.cleanup()
FB.phase,FB.walked={},{}
OF.ball.hide("fbball")
OF.gamemodes.hide_token("fbflame")
S.b,S.origin,S.text,S.scoreText,S.score,S.mine=nil,nil,nil,nil,nil,nil
S.charge,S.dunk,S.placed,S.meterShow=nil,nil,nil,nil
S.st,S.h,S.tm,S.kind,S.pts,S.sh,S.rb=FB.ST.FREE,-1,0,0,0,-1,0
if OF.util.is_host()then
OF.util.publish("ofM_BkBall",nil)
OF.util.publish("ofM_BkScore",nil)
end
H.score=nil
H.tipWaiting,H.inbound,H.deadFor,H.outFor=nil,nil,0,0
return true
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
local function aA()
local h={}
for k,v in pairs(H)do
if k~="sent"and k~="lastText"then h[k]=v end
end
return{h=h,ball=FB.pack()}
end
local function a2(st)
OF.gamemodes.hand_refill(H,type(st.h)=="table"and st.h or{},{sent=true,lastText=true})
local T={b=aq()}
if FB.unpack(st.ball,T)then
local b=FB.ball()
S.seq,S.st,S.h,S.tm,S.kind,S.pts=T.seq,T.st,T.h,T.tm,T.kind,T.pts
S.sh,S.rb,S.serial=T.sh,T.rb,T.serial
b.x,b.y,b.z,b.vx,b.vy,b.vz=T.b.x,T.b.y,T.b.z,T.b.vx,T.b.vy,T.b.vz
b.grounded=false
end
S.mine,H.dirty,H.lastText=nil,true,nil
end
mode.leadPin={
hand=true,
backup=300,
keys=function()return{FB.KEY_BALL,FB.KEY_SCORE}end,
save=aA,
load=a2,
start=aA,
adopt=function()
H.score=FB.unpack_score(gGlobalSyncTable[FB.KEY_SCORE])or FB.new_score()
H.dirty,H.lastText=true,nil
end,
handed=function(tag,f)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local g=tonumber(f.g)
if g==nil then return end
if tag==FB.PACKET_GRAB then FB.host_grab(g)
elseif tag==FB.PACKET_STEAL then FB.host_steal(g)
elseif tag==FB.PACKET_BLOCK then FB.host_block(g)
elseif tag==FB.PACKET_KNOCK then FB.host_knock(g)
elseif tag==FB.PACKET_THROW then
local k,x,y,z=tonumber(f.k),tonumber(f.x),tonumber(f.y),tonumber(f.z)
local dl,dm,dn=tonumber(f.vx),tonumber(f.vy),tonumber(f.vz)
if k and x and y and z and dl and dm and dn then FB.host_throw(g,k,x,y,z,dl,dm,dn)end
end
end,
}
OF.gamemodes.register(mode)
