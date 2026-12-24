OF=OF or{}
OF.turbosoccer=OF.turbosoccer or{}
local G=OF.turbosoccer
local P=OF.sscar
local ah="playing"
local b8="ofM_SsAt"
local bi="ofM_SsState"
local aD="ofM_SsBall"
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(aD,6,{fields=" "})
end
local bj="ofM_SsEvent"
local bZ="ofM_SsPads"
local aE="ofSsStat"
local a5="ofSsDemo"
G.KEYS={b8,bi,aD,bj,bZ}
G.ROWS={aE,a5}
G.PACKET_HIT,G.PACKET_PAD="sshit","sspad"
local a6,PLAY,b5="kick","play","goal"
G.KICK_FRAMES=90
G.GOAL_FRAMES=60
G.REPLAY_TAKE=140
G.REPLAY_FAST=100
G.REPLAY_SLOW=0.5
G.REPLAY_FRAMES=G.REPLAY_FAST+math.floor((G.REPLAY_TAKE-G.REPLAY_FAST)/G.REPLAY_SLOW)
G.REPLAY_AFTER=15
G.REPLAY_CHASE={back=760,up=260,lift=0.35,toBall=0.75}
G.REPLAY_BARS=0.085
G.PUBLISH_EVERY=2
G.ACK_FRAMES=15
G.MAX_REWIND=72
G.CLAIM_AHEAD=48
G.CLAIM_REACH=400
G.TOUCH_GAP=3
G.SAVE_LOOK=2.5
G.ASSIST_WINDOW=5
local T=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function cS()return OF.camfeel end
local function input()return OF.input end
local function hud()return OF.hud end
local function cY()return OF.anim end
local function co()return OF.shellride end
local function gamemodes()return OF.gamemodes end
local function engine()return OF.engine end
local function cZ()return OF.rides end
local function spawner()return OF.spawner end
local function du(word)return OF.lang.t(word)end
local function a0(i)return OF.groups.same(i)end
local function dv(m,list,ff,lo,iw,free)
local FP=OF.forgeplay
if FP==nil or type(FP.ride_door)~="function"then return nil end
return FP.ride_door(m,list,ff,lo,iw,free)
end
local function f6(o,x,y,z,yaw,key)
if OF.forge~=nil and type(OF.forge.move_thing)=="function"then
OF.forge.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oMoveAngleYaw=x,y,z,yaw,yaw
OF.util.optional("network_send_object",nil,o,true)
end
end
local function fg(o)return tonumber(o.oSyncID)or 0 end
G.SEAT={f=2,u=26,scale=0.42}
G.CAM={back=700,up=175,ballUp=185,lookAhead=420,ease=0.32,focusEase=0.4}
G.BALLCAM_UP,G.BALLCAM_UP_NEAR,G.BALLCAM_NEAR=12,40,1000
G.FOV=75
local eu,cT,cF,dw,cU=1,2,4,8,16
local bk=32
G.GEOS={
carRed="of_ts_car_red_geo",carBlue="of_ts_car_blue_geo",
padSmall="of_ts_pad_small_geo",padBig="of_ts_pad_big_geo",
flame="of_ts_flame_geo",
trail="of_ts_trail_geo",wheel="of_ts_wheel_geo",
padSmallOff="of_ts_pad_small_off_geo",padBigOff="of_ts_pad_big_off_geo",
beamRed="of_ts_beam_red_geo",beamBlue="of_ts_beam_blue_geo",
}
G.CAR_PAINTS={"red","blue","green","yellow","orange","purple","pink","cyan","white","black"}
G.CAR_GEO={}
for _,cA in ipairs(G.CAR_PAINTS)do
G.CAR_GEO[cA]="of_ts_car_"..cA.."_geo"
G.GEOS["car_"..cA]=G.CAR_GEO[cA]
end
if OF.ball~=nil and type(OF.ball.resolve_at_load)=="function"then
local list={}
for _,geo in pairs(G.GEOS)do list[#list+1]=geo end
table.sort(list)
OF.ball.resolve_at_load(list)
end
G.ARENA_DRESS="of_turbodome_bake_x_ss_arena"
G.GATE_DOORS="of_turbodome_bake_x_ss_gatedoors"
function G.gate_doors(closed)
local V=G.variant and G.variant()or nil
local c_=V~=nil and V.gateDoors or G.GATE_DOORS
if not OF.util.asks(OF.venues,"dress_gate")or not OF.venues.dressed(c_.."_xlu")then return 0 end
return OF.venues.dress_gate(closed and c_ or nil,{c_})
end
local function a7(key)
if OF.gamemodes==nil or OF.gamemodes.option_now==nil then return nil end
return OF.gamemodes.option_now(key)
end
G.option=a7
function G.demos_rule()
return a7("demos")or"on"
end
function G.boost_rule()
return a7("boost")or"normal"
end
function G.gravity()
local g=a7("gravity")
if g=="low"then return P.GRAVITY_LOW end
if g=="high"then return P.GRAVITY_HIGH end
return P.GRAVITY_ROUND
end
P.GRAVITY_NORMAL=P.GRAVITY_NORMAL or P.GRAVITY
P.GRAVITY_ROUND=780
P.GRAVITY_LOW=390
P.GRAVITY_HIGH=1365
local A=nil
local aa=nil
local car=nil
local ball=nil
local av={x=0,y=0,z=0}
local frame=0
local bl,am=nil,0
local ci=-1
local aG=nil
local bN=0
local aB=-100
local ao={}
local ak={}
local a2={}
local b9,aH,bA=0,{},0
local b6={}
local bO=0
local ca,bw=0,{}
local cV={}
local N=nil
local aI=true
local cb={0,0,0,0,0}
local cB=0
local ai=nil
local aF=0
local ap,ad=nil,nil
local aJ={}
local br={}
local aQ=false
local eH=0
G.ADOPT_FRAMES=30
local function a8()
A,aa,car,ball=nil,nil,nil,nil
av={x=0,y=0,z=0}
frame,bl,am,ci=0,nil,0,-1
aG,bN,aB=nil,0,-100
ao,ak={},{}
a2,b9,aH,bA,b6={},0,{},0,{}
bO,ca,bw=0,0,{}
cV,N={},nil
cb={0,0,0,0,0}
cB,ai,aF=0,nil,0
ap,ad=nil,nil
aJ,br={},{}
for k in pairs(G.streakPos or{})do G.streakPos[k]=nil end
aQ=false
eH=0
G.padList=nil
G.kickNet={released=nil,early=false}
G.remoteNet={}
end
local bP,bn={},0
local function words(text)
text=tostring(text or"")
local eI=bP[text]
if eI~=nil then return eI end
local out={}
for w in text:gmatch("%S+")do out[#out+1]=w end
if bn>=128 then bP,bn={},0 end
bP[text],bn=out,bn+1
return out
end
G.words=words
local function O(v,d)
local n=tonumber(v)
if n==nil then return d end
return n
end
local function aA(v)
v=math.floor(v+0.5)
return((v+32768)%65536)-32768
end
local function bB()
local hf=gNetworkPlayers[0]
return hf~=nil and hf.globalIndex or 0
end
local function a9(f7)
return f7=="red"and-1 or 1
end
function G.side_of(c0)
local dN=OF.util.asks(OF.teams,"of")and OF.teams.of(c0)or""
if dN~="red"and dN~="blue"then return nil end
return a9(dN)
end
local function ag()
return OF.util.asks(OF.util,"is_host")and OF.util.is_host()
end
local bQ,bR=nil,nil
local bS,bC,bT=nil,nil,nil
function G.local_field()
local iu=OF.gamemodes
local hg=iu.state()
if hg~=iu.COUNTDOWN and not(hg==iu.ACTIVE and not ag()
and(iu.since_start()or 0)<G.EARLY_GO)then return nil end
local f8=gNetworkPlayers[0]
if f8==nil then return nil end
local level,area=f8.currLevelNum,f8.currAreaIndex
if level==bC and area==bT then return bS end
local place=OF.gamemodes.round_place()
if place~=nil and(place.level~=level or(place.area or 1)~=area)then
place=nil
elseif place==nil then
place={level=level,area=area}
end
local c1=place~=nil and OF.gamemodes.surveyed(place,"ssField")or nil
local f=nil
if c1~=nil then
f={level=level,area=area,x=c1.x,y=c1.y,z=c1.z,
wide=OF.gamemodes.surveyed(place,"ssWide")~=nil,countdown=true,
kind=G.kind_of_place(place)}
end
bS,bC,bT=f,level,area
return f
end
function G.field()
local text=gGlobalSyncTable[b8]
if text==nil then
bQ,bR=nil,nil
return G.local_field()
end
bS,bC,bT=nil,nil,nil
if text==bQ then return bR end
local w=words(text)
local f=nil
if#w>=6 then
f={level=O(w[1]),area=O(w[2]),x=O(w[3],0),y=O(w[4],0),
z=O(w[5],0),wide=w[6]=="1",kind=w[7]or"soccer"}
end
bQ,bR=text,f
return f
end
function G.in_room(c2)
local f=G.field()
local f9=gNetworkPlayers[c2 or 0]
if f==nil or f9==nil then return false end
return f9.currLevelNum==f.level and f9.currAreaIndex==f.area
end
G.KIND_SURVEY={ssBreakthrough="breakthrough",ssRimRush="rimrush",ssPuck="puck"}
function G.kind_of_place(place)
if place==nil then return"soccer"end
for name,kind in pairs(G.KIND_SURVEY)do
if OF.gamemodes.surveyed(place,name)~=nil then return kind end
end
return"soccer"
end
local function ae()
local f=G.field()
if f==nil then return nil end
local scale=f.wide and 1.25 or 1
local kind=f.kind or"soccer"
if A==nil or A.scale~=scale or A.kind~=kind or aa==nil or aa.x~=f.x
or aa.y~=f.y or aa.z~=f.z then
P.use_ball(kind)
A=P.arena(scale,kind~="soccer"and kind or nil)
aa={x=f.x,y=f.y,z=f.z}
local V=G.VARIANTS[kind]
if V~=nil and V.field~=nil then V.field(A,ag())end
end
return A
end
G.ensure_field=ae
function G.arena()return A end
G.VARIANTS=G.VARIANTS or{}
function G.variant()
local k=A~=nil and A.kind or nil
if k==nil or k=="soccer"then return nil end
return G.VARIANTS[k]
end
local function aR(name,...)
local V=G.variant()
if V~=nil and V[name]~=nil then return V[name](...)end
return nil
end
G.vcall=aR
local cp={x=0,y=0,z=0}
local function J(x,y,z)
local o=aa or cp
return x+o.x,y+o.y,z+o.z
end
local function aO(x,y,z)
local o=aa or cp
return x-o.x,y-o.y,z-o.z
end
G.to_world,G.to_field=J,aO
local cq,cW,bU=false,nil,nil
function G.state()
local raw=gGlobalSyncTable[bi]
if cq and raw==cW then return bU end
cq,cW,bU=true,raw,G.state_read(raw)
return bU
end
function G.state_read(raw)
local w=words(raw)
if#w<8 then return nil end
local go=w[9]~=nil and tonumber(w[9])or nil
return{seq=O(w[1],0),phase=w[2],red=O(w[3],0),blue=O(w[4],0),
scorer=O(w[5],-1),side=O(w[6],0),seed=O(w[7],0),ot=w[8]=="1",
go=go~=nil and go/100 or nil}
end
function G.score()
local s=G.state()
if s==nil then return 0,0 end
return s.red,s.blue
end
local function aY(seq,phase,red,blue,eJ,side,seed,ix,go)
local text=string.format("%.0f %s %.0f %.0f %.0f %.0f %.0f %s",
seq,phase,red,blue,eJ or-1,side or 0,seed or 0,ix and"1"or"0")
if go~=nil then text=text..string.format(" %.0f",math.max(0,go)*100)end
OF.util.publish(bi,text)
end
function G.round_clock()
local iy=OF.gamemodes
if type(iy.hazard_time)=="function"then return iy.hazard_time()or 0 end
return iy.since_start()or 0
end
function G.kick_released(s,dO)
if s==nil or s.phase~=a6 then return false end
if s.go~=nil then return G.round_clock()>=s.go-1e-6 end
local dA=0
if not ag()and type(OF.gamemodes.hazard_one_way)=="function"then
dA=OF.gamemodes.hazard_one_way()*30
end
return(dO or 0)>=G.KICK_FRAMES-dA
end
function G.kick_left(s,dP)
if s~=nil and s.go~=nil then return math.max(0,(s.go-G.round_clock())*30)end
return G.KICK_FRAMES-(dP or 0)
end
G.EARLY_GO=3
G.kickNet={released=nil,early=false}
function G.early_go()
if ag()or G.state()~=nil then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if car==nil or car.unplaced or not car.fromCountdown then return false end
return(OF.gamemodes.since_start()or 0)<G.EARLY_GO
end
function G.phase()
local s=G.state()
if s==nil then
if G.early_go()then
if not G.kickNet.early then G.kickNet.early,am=true,frame end
return PLAY,frame-am,nil
end
return nil,0
end
if bl~=s.seq then
local K=G.kickNet
local ev=(K.released~=nil and s.phase==PLAY and s.seq==K.released+1)
or(K.early and s.seq==1)
bl=s.seq
if not ev then am=frame end
G.on_phase(s)
end
if s.phase==a6 then
if G.kickNet.released==s.seq then return PLAY,frame-am,s end
if G.kick_released(s,frame-am)then
G.kickNet.released,am=s.seq,frame
br.go=nil
return PLAY,0,s
end
end
return s.phase,frame-am,s
end
local function cr()
local key=gGlobalSyncTable[aD]
local stream=OF.gamemodes.stream_read and OF.gamemodes.stream_read(aD)or nil
local best,cj=nil,-1
for _,text in ipairs({key,stream})do
if type(text)=="string"then
local w=words(text)
local seq=O(w[1],-1)
if#w>=13 and seq>cj then best,cj=w,seq end
end
end
if best==nil then return nil end
local b={
seq=cj,step=O(best[2],0),
x=O(best[3],0),y=O(best[4],0),z=O(best[5],0),
vx=O(best[6],0)/10,vy=O(best[7],0)/10,vz=O(best[8],0)/10,
wx=O(best[9],0)/1000,wy=O(best[10],0)/1000,wz=O(best[11],0)/1000,
toucher=O(best[12],-1),touchN=O(best[13],0),
heatWire=O(best[14],0),
}
return b
end
G.wire_ball=cr
local ck=0
local function dB(b)
ck=ck+1
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
ck,b.step or 0,b.x,b.y,b.z,b.vx*10,b.vy*10,b.vz*10,
b.wx*1000,b.wy*1000,b.wz*1000,b.toucher or-1,b.touchN or 0,G.heat_wire_sign(b))
end
local function aq(dQ)
if ball==nil then return end
local text=dB(ball)
if dQ then OF.util.publish(aD,text)end
if OF.gamemodes.stream_send~=nil then OF.gamemodes.stream_send(aD,text)end
end
G.publish_ball=aq
local function aw(kind,iz,hh)
ca=ca+1
bw[#bw+1]=string.format("%.0f,%s,%.0f,%.0f",ca,kind,iz or-1,hh or-1)
while#bw>4 do table.remove(bw,1)end
OF.util.publish(bj,table.concat(bw,";"))
end
G.push_event=aw
local function aK(ga)
if ga==nil or ga<0 then return"?"end
local hi=OF.util.local_from_global and OF.util.local_from_global(ga)or nil
local gb=hi~=nil and gNetworkPlayers[hi]or nil
if gb==nil then return"?"end
if OF.util.name_safe~=nil then return OF.util.name_safe(gb.name)end
return gb.name
end
local function a1(iA)
local hj=OF.util.local_from_global and OF.util.local_from_global(iA)or nil
if hj==nil then return nil end
return OF.teams.of(hj)
end
local function aV(i)
cb[i]=(cb[i]or 0)+1
OF.util.publish_row(0,aE,table.concat(cb," "))
end
function G.read_events()
local text=gGlobalSyncTable[bj]
if type(text)~="string"then return 0 end
local me=bB()
local c3=0
local adopt=frame<=(G.adoptUntil or-1)
for part in text:gmatch("[^;]+")do
local n,kind,gc,eK=part:match("^(%d+),(%a+),(%-?%d+),(%-?%d+)$")
n,gc,eK=tonumber(n),tonumber(gc),tonumber(eK)
if n~=nil and n>bO then
bO=n
if not adopt then
c3=c3+1
G.hear_event(kind,gc,eK,me)
end
end
end
return c3
end
function G.hear_event(kind,gi,eM,me)
local H=OF.hud
local eN=a1(gi)
local colour=eN=="red"and"red"or(eN=="blue"and"blue"or"gold")
if kind=="goal"then
if gi==me then aV(1)end
if H~=nil and H.feed_push~=nil then
H.feed_push({left=aK(gi),leftColour=colour,icon="score",mine=gi==me})
end
elseif kind=="assist"then
if gi==me then
aV(2)
if H~=nil then H.banner("medal",OF.lang.t("ASSIST"),nil,{tone="good"})end
end
elseif kind=="save"then
if gi==me then
aV(3)
if H~=nil then H.banner("medal",OF.lang.t("SAVE!"),nil,{tone="good"})end
end
elseif kind=="shot"then
if gi==me then aV(4)end
elseif kind=="demo"then
if gi==me then aV(5)end
if H~=nil and H.feed_push~=nil then
local t2=a1(eM)
H.feed_push({left=aK(gi),leftColour=colour,icon="kill",
right=aK(eM),rightColour=t2=="red"and"red"or"blue",
mine=gi==me or eM==me})
end
end
end
function G.kickoff_place(aL,seed)
aL=aL or 0
local side=G.side_of(aL)
if side==nil or A==nil then return nil end
local gd=side<0 and"red"or"blue"
local list={}
for _,entry in ipairs(OF.teams.members(gd))do
local hk=gNetworkPlayers[entry.localIndex]
if hk~=nil then list[#list+1]=hk.globalIndex end
end
table.sort(list)
local mine=gNetworkPlayers[aL]and gNetworkPlayers[aL].globalIndex or-1
local at=1
for i,iB in ipairs(list)do
if iB==mine then at=i end
end
if G.heat_on()then return G.heat_spot(side,at,math.max(1,#list)),side end
local spots=P.kickoff_spots(A,side,math.max(1,#list),seed)
return spots[math.min(at,#spots)]or spots[1],side
end
local function aM(c4)
if car==nil or c4==nil then return end
local fh=G.boost_rule()=="unlimited"and P.BOOST_MAX or P.BOOST_START
P.place_car(car,c4.x,c4.z,c4.yaw,fh)
car.demolished=false
car.unplaced=nil
ap,ad=nil,nil
end
G.HEAT={base=1700,step=260,top=4600,gap=36,aimY=300,
yawBlend=1.45,pitchBlend=0.78,gain=1.7,pitchMax=0.671,speedBlend=0.06,
board=300}
function G.heat_on()
return a7("play")=="heatseeker"and(A==nil or A.kind==nil or A.kind=="soccer")
end
local function bx(iC)
local dR=a1(iC)
if dR~="red"and dR~="blue"then return nil end
return-a9(dR)
end
local function bz(s)
if s~=nil and(s.side or 0)~=0 then return s.side>0 and 1 or-1 end
return(OF.packet_round()or 0)%2==0 and 1 or-1
end
local function ew(a)
while a>math.pi do a=a-2*math.pi end
while a<-math.pi do a=a+2*math.pi end
return a
end
function G.heat_backboard(b,A_)
local H=G.HEAT
local cG=b.heat or 0
if cG==0 or b.bounced==nil then return false end
local L=A_.L or 5120
if b.z*cG<L-P.BALL_RADIUS-H.board then return false end
local d,hl,hm,nz
if A_.ballSdf~=nil then d,hl,hm,nz=A_.ballSdf(A_,b.x,b.y,b.z)else d,hl,hm,nz=P.sdf(A_,b.x,b.y,b.z)end
if d==nil or d>P.BALL_RADIUS+30 or nz*cG>-0.5 then return false end
b.bounced=nil
b.heat=-cG
b.heatLit=true
b.heatBy=-2
b.heatN=(b.heatN or 0)+1
b.heatSpeed=math.min(H.top,(b.heatSpeed or H.base)+H.step)
local s=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
local gx,gz=-b.x,-cG*L-b.z
local gl=math.sqrt(gx*gx+gz*gz)
if gl>1 then
local kx,ky,kz=0.7*gx/gl,0.3,0.7*gz/gl
local kl=math.sqrt(kx*kx+ky*ky+kz*kz)
local j=s/3/kl
b.vx,b.vy,b.vz=b.vx+kx*j,b.vy+ky*j,b.vz+kz*j
end
return true
end
function G.heat_wire_sign(b)
if b==nil or b.heat==nil or not G.heat_on()then return 0 end
return(b.heat>0 and 1 or-1)*(b.heatLit and 2 or 1)
end
function G.heat_team(b)
if b==nil or b.heat==nil then return nil end
if not b.heatLit and not(b.toucher~=nil and b.toucher>=0)then return nil end
return b.heat>0 and"red"or"blue"
end
function P.heat_steer(b,hn,ge)
local H=G.HEAT
G.heat_backboard(b,hn)
local iD=(b.heat or 1)*(hn.L or 5120)
local dx,dy,dz=-b.x,H.aimY-b.y,iD-b.z
local cH=math.sqrt(dx*dx+dy*dy+dz*dz)
if cH<1 then return end
local target=b.heatSpeed or H.base
local s=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if s<1 then
b.vx,b.vy,b.vz=dx/cH*target,dy/cH*target,dz/cH*target
b.vy=b.vy+P.GRAVITY*ge
return
end
local yaw=math.atan(b.vx,b.vz)
local bD=math.asin(math.max(-1,math.min(1,b.vy/s)))
local gf=math.atan(dx,dz)
local eO=math.asin(math.max(-1,math.min(1,dy/cH)))
local c5=ew(gf-yaw)
if c5>math.pi-1e-3 or c5<-math.pi+1e-3 then c5=math.pi end
local k=math.min(1,(s/H.top)*ge*H.gain)
yaw=yaw+c5*math.min(1,k*H.yawBlend)
bD=bD+(eO-bD)*math.min(1,k*H.pitchBlend)
bD=math.max(-H.pitchMax,math.min(H.pitchMax,bD))
s=s+(target-s)*H.speedBlend
local ho=math.cos(bD)
b.vx,b.vy,b.vz=math.sin(yaw)*ho*s,math.sin(bD)*s,math.cos(yaw)*ho*s
b.vy=b.vy+P.GRAVITY*ge
end
function G.heat_arm(b)
if b==nil then return end
if not G.heat_on()then b.heat,b.heatSpeed=nil,nil return end
local dS=b.heatWire or 0
b.heatWire=nil
if dS~=0 then
b.heat=dS>0 and 1 or-1
b.heatLit=math.abs(dS)>1 or nil
else
local target=(b.toucher~=nil and b.toucher>=0)and bx(b.toucher)or nil
b.heat=target or bz(G.state())
b.heatLit=nil
end
local iE=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
b.heatSpeed=G.heat_rung(iE)
end
function G.heat_rung(iF)
local H=G.HEAT
local n=math.ceil(((iF or 0)-H.base-30)/H.step)
return math.max(H.base,math.min(H.top,H.base+H.step*math.max(0,n)))
end
function G.heat_touch(b,gg)
if b==nil or not G.heat_on()then return false end
local H=G.HEAT
if b.heatBy~=gg or(b.step or 0)-(b.heatStep or-1000)>=H.gap then
b.heatN=(b.heatN or 0)+1
b.heatBy=gg
end
b.heatStep=b.step or 0
b.heatSpeed=math.min(H.top,H.base+H.step*(b.heatN or 0))
b.heat=bx(gg)or b.heat or bz(G.state())
b.heatLit=nil
local hp=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
if hp>1 then
local k=b.heatSpeed/hp
b.vx,b.vy,b.vz=b.vx*k,b.vy*k,b.vz*k
end
return true
end
function G.heat_spot(side,at,count,arena)
local iG=arena or A
local row,col=math.floor((at-1)/4),(at-1)%4
local fi=math.min(4,count-row*4)
local x=(col-(fi-1)/2)*560
local z=side*(iG.L-1000-480*row)
return{x=x,z=z,yaw=side<0 and 0 or 180}
end
local function aS()
ball=P.new_ball(0,P.BALL_REST_Y,0)
ball.toucher,ball.touchN=-1,0
G.heat_arm(ball)
ball.heatN=0
av={x=0,y=0,z=0}
end
function G.on_phase(s)
if s.phase==a6 then
ae()
local early=G.kickNet.early and s.seq==1
G.kickNet.early=false
if early then
G.kickNet.released=s.seq
elseif A~=nil then
if car==nil then car=P.new_car(0,P.REST,0,0)end
local gh=G.kickoff_place(0,s.seed)
aM(gh)
aS()
aG=nil
ai=nil
aB=-100
end
N=nil
br.kick=nil
aR("on_kick",s)
elseif s.phase==b5 then
G.explode(s)
elseif s.phase==PLAY then
br.go=nil
end
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function ba(c,button)
if button==nil or button==0 or c==nil then return false end
return T.has_flag(c.buttonDown or 0,button)
end
local function ex(c,button)
if button==nil or button==0 or c==nil then return false end
return T.has_flag(c.buttonPressed or 0,button)
end
G.BUTTONS={
jump=A_BUTTON,boost=B_BUTTON,brake=X_BUTTON,cam=Y_BUTTON,
gas=Z_TRIG,rollLeft=L_TRIG,rollRight=R_TRIG,
rollLeftC=L_CBUTTONS,rollRightC=R_CBUTTONS,
}
G.SLIDE_STEER,G.SLIDE_SPEED=0.35,450
function G.triggers_off_camera(m)
local c=m~=nil and m.controller or nil
if c==nil then return false end
local eP=false
for _,bit in ipairs({L_TRIG or 0x0020,R_TRIG or 0x0010})do
if T.has_flag(c.buttonPressed or 0,bit)or T.has_flag(c.buttonDown or 0,bit)then
eP=true
input().take(m,bit,true)
end
end
return eP
end
function G.read_input(m,iH,fj)
local c=m~=nil and m.controller or nil
local bb={throttle=0,steer=0,pitch=0,yaw=0,roll=0,
jump=false,boost=false,handbrake=false}
if c==nil then return bb end
local sx=P.clamp((c.stickX or 0)/64,-1,1)
local sy=P.clamp((c.stickY or 0)/64,-1,1)
if math.abs(sx)<0.08 then sx=0 end
if math.abs(sy)<0.08 then sy=0 end
local B=G.BUTTONS
local fY,d5=ba(c,B.gas),ba(c,B.brake)
local cC=iH or car
local cI=cC~=nil and not cC.onGround
local hq=cC~=nil and P.forward_speed(cC)or 0
bb.steer=sx
bb.pitch=-sy*(T.asks(cS(),"sign_y")and cS().sign_y()or 1)
bb.yaw=sx
if d5 and(cI or(math.abs(sx)>=G.SLIDE_STEER and math.abs(hq)>=G.SLIDE_SPEED))then
bb.handbrake=true
bb.throttle=fY and 1 or 0
if cI then bb.roll,bb.yaw=sx,0 end
elseif d5 then
bb.throttle=-1
elseif fY then
bb.throttle=1
end
if ba(c,B.rollLeft)or ba(c,B.rollLeftC)then bb.roll=-1 end
if ba(c,B.rollRight)or ba(c,B.rollRightC)then bb.roll=1 end
bb.jump=ba(c,B.jump)
bb.boost=ba(c,B.boost)
if ex(c,B.cam)and not fj then
aI=not aI
if hud()~=nil then
hud().banner("medal",aI and du("BALL CAM")or du("CAR CAM"),nil,
{tone="info",quiet=true})
end
end
return bb
end
function G.ball_cam()return aI end
function G.set_ball_cam(on)aI=on and true or false end
G.ACT_DRIVE=at_load("allocate_mario_action",
(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INVULNERABLE or 0)
|(ACT_FLAG_INTANGIBLE or 0))
local function bE(c)
local f=0
if c.boosting then f=f+eu end
if c.maxspeed then f=f+cT end
if c.onGround then f=f+cF end
if c.demolished then f=f+dw end
if(c.handbrake or 0)>0.5 then f=f+cU end
return math.floor(c.boost+0.5)*bk+f
end
G.pack_flags=bE
local bs=4096
function G.unpack_flags(arg)
return G.unpack_flags_into(arg,{})
end
function G.unpack_flags_into(arg,out)
arg=math.floor(arg or 0)
local f=arg%bk
out.boost=math.floor(arg/bk)%(bs/bk)
out.anchor=math.floor(arg/bs)
out.boosting=(f%2)==1
out.maxspeed=(math.floor(f/cT)%2)==1
out.onGround=(math.floor(f/cF)%2)==1
out.demolished=(math.floor(f/dw)%2)==1
out.slide=(math.floor(f/cU)%2)==1
return out
end
function G.car_to_mario(m)
if car==nil or m==nil or aa==nil then return end
local iI,iJ,iK=J(car.x,car.y,car.z)
m.pos.x,m.pos.y,m.pos.z=iI,iJ,iK
m.vel.x,m.vel.y,m.vel.z=car.vx/30,car.vy/30,car.vz/30
local fk,yaw,gj=P.euler(car.f,car.u)
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=aA(fk),aA(yaw),aA(gj)
m.forwardVel=P.forward_speed(car)/30
m.actionArg=bE(car)
m.health=0x880
end
function G.car_of(c6)
local m=gMarioStates[c6]
if m==nil then return nil end
local f,u=P.frame_of(m.faceAngle.x,m.faceAngle.y,m.faceAngle.z)
local x,y,z=aO(m.pos.x,m.pos.y,m.pos.z)
local flags=G.unpack_flags(m.actionArg)
return{x=x,y=y,z=z,vx=m.vel.x*30,vy=m.vel.y*30,vz=m.vel.z*30,
wx=0,wy=0,wz=0,f=f,u=u,onGround=flags.onGround,
maxspeed=flags.maxspeed,boosting=flags.boosting,
demolished=flags.demolished,boost=flags.boost,wheels=flags.onGround and 4 or 0}
end
local cJ,dC={},{}
function G.car_view(bF)
local m=gMarioStates[bF]
if m==nil then return nil end
local c=cJ[bF]
if c==nil then
c={f={},u={}}
cJ[bF]=c
end
local gk=m.faceAngle
local gm,gn,gp=gk.x,gk.y,gk.z
if c.ax~=gm or c.ay~=gn or c.az~=gp then
P.frame_into(gm,gn,gp,c.f,c.u)
c.ax,c.ay,c.az=gm,gn,gp
end
c.x,c.y,c.z=aO(m.pos.x,m.pos.y,m.pos.z)
c.vx,c.vy,c.vz=m.vel.x*30,m.vel.y*30,m.vel.z*30
c.wx,c.wy,c.wz=0,0,0
local flags=G.unpack_flags_into(m.actionArg,dC)
c.onGround,c.maxspeed,c.boosting=flags.onGround,flags.maxspeed,flags.boosting
c.demolished,c.boost,c.wheels=flags.demolished,flags.boost,flags.onGround and 4 or 0
return c
end
G.REMOTE_LEAD={most=0.15,horizon=0.5,ease=0.7,snap=600}
G.remoteNet={}
function G.remote_lead_frames(c7)
local hr=gNetworkPlayers[c7]
local c8=hr~=nil and tonumber(hr.ping)or 0
if c8==nil or c8<0 then c8=0 end
local gq=math.min(c8/2000,G.REMOTE_LEAD.most)*30
return gq
end
function G.carry_remote(m)
local i=m.playerIndex
local RS=cZ()
if RS~=nil and RS.smoothSeats~=nil and RS.smoothSeats[i]~=nil then
G.remoteNet[i]=nil
return 0
end
local L=G.REMOTE_LEAD
local R=G.remoteNet[i]
local p,v=m.pos,m.vel
local d6=R==nil or p.x~=R.wx or p.y~=R.wy or p.z~=R.wz
or v.x~=R.vx or v.y~=R.vy or v.z~=R.vz
if d6 then
if R==nil then
R={flags={},f={},u={},ex=0,ey=0,ez=0}
G.remoteNet[i]=R
R.sx=nil
end
R.bx,R.by,R.bz=p.x,p.y,p.z
R.vx,R.vy,R.vz=v.x,v.y,v.z
R.at=frame
local fm=G.unpack_flags_into(m.actionArg,R.flags)
R.demo=fm.demolished
R.ax,R.ay,R.az=0,0,0
if not fm.onGround then R.ay=-G.gravity()/900 end
local speed=math.sqrt(v.x*v.x+v.y*v.y+v.z*v.z)*30
if fm.boosting and speed<P.CAR_MAX_SPEED then
P.frame_into(m.faceAngle.x,m.faceAngle.y,m.faceAngle.z,R.f,R.u)
local b=(fm.onGround and P.BOOST_ACCEL_GROUND or P.BOOST_ACCEL_AIR)/900
R.ax,R.ay,R.az=R.ax+R.f.x*b,R.ay+R.f.y*b,R.az+R.f.z*b
end
R.floor=aa~=nil and aa.y+math.min(P.REST,R.by-aa.y)or-math.huge
end
local t=0
if not R.demo then
t=math.min(frame-R.at+G.remote_lead_frames(i),L.horizon*30)
end
local x=R.bx+R.vx*t+R.ax*t*t/2
local y=R.by+R.vy*t+R.ay*t*t/2
local z=R.bz+R.vz*t+R.az*t*t/2
if y<R.floor then y=R.floor end
if d6 then
if R.sx~=nil and not R.demo then
R.ex,R.ey,R.ez=R.sx-x,R.sy-y,R.sz-z
if R.ex*R.ex+R.ey*R.ey+R.ez*R.ez>L.snap*L.snap then R.ex,R.ey,R.ez=0,0,0 end
else
R.ex,R.ey,R.ez=0,0,0
end
elseif frame>(R.eAt or frame)then
local k=L.ease^math.min(30,frame-R.eAt)
R.ex,R.ey,R.ez=R.ex*k,R.ey*k,R.ez*k
end
R.eAt=frame
p.x,p.y,p.z=x+R.ex,y+R.ey,z+R.ez
R.sx,R.sy,R.sz=p.x,p.y,p.z
R.wx,R.wy,R.wz=p.x,p.y,p.z
return t
end
G.DRIVE_CLIP="of_ts_drive"
local function cs(m)
if m==nil then return 0 end
if m.playerIndex~=0 then G.carry_remote(m)end
if T.asks(cY(),"wear")and cY().wear(m,G.DRIVE_CLIP,frame+(m.playerIndex or 0)*7)then
return 0
end
if T.asks(_G,"set_character_animation")and CHAR_ANIM_RIDING_SHELL~=nil then
set_character_animation(m,CHAR_ANIM_RIDING_SHELL)
end
return 0
end
G.act_drive=cs
if G.ACT_DRIVE~=nil then
at_load("hook_mario_action",G.ACT_DRIVE,{every_frame=cs})
end
function G.geometry_allowed(m)
if m==nil or G.ACT_DRIVE==nil then return nil end
if m.action==G.ACT_DRIVE then return false end
return nil
end
local dT={}
function G.seated(m)
if m==nil then return false end
if G.ACT_DRIVE~=nil and m.action==G.ACT_DRIVE then return true end
local R=co()
return R~=nil and type(R.in_car)=="function"and R.in_car(m)==true
end
function G.render_driver(o)
if o==nil or G.ACT_DRIVE==nil then return false end
local d7=(o.oBehParams or 0)-1
if d7<0 or d7>=MAX_PLAYERS or id_bhvMario==nil then return false end
local m=gMarioStates[d7]
if m==nil then return false end
local d8=m.action==G.ACT_DRIVE
if not d8 and not G.seated(m)then return false end
if T.optional("obj_has_behavior_id",0,o,id_bhvMario)==0 then return false end
local flags=d8 and G.unpack_flags(m.actionArg)or dT
local bL=o.header.gfx
if flags.demolished then
bL.scale.x,bL.scale.y,bL.scale.z=0.001,0.001,0.001
return true
end
local hs,py,ht=m.pos.x,m.pos.y,m.pos.z
local gr,gs,gt=m.faceAngle.x,m.faceAngle.y,m.faceAngle.z
local tokens=gamemodes().tokens
local token=tokens~=nil and tokens["ssCar"..d7]or nil
if token~=nil and(token.activeFlags or 0)~=0 and token.header~=nil and token.header.gfx~=nil then
local tg=token.header.gfx
hs,py,ht=tg.pos.x,tg.pos.y,tg.pos.z
gr,gs,gt=tg.angle.x,tg.angle.y,tg.angle.z
end
local f,u=P.frame_of(gr,gs,gt)
local S=G.SEAT
bL.pos.x=hs+f.x*S.f+u.x*S.u
bL.pos.y=py+f.y*S.f+u.y*S.u
bL.pos.z=ht+f.z*S.f+u.z*S.u
bL.angle.x,bL.angle.y,bL.angle.z=gr,gs,gt
bL.scale.x,bL.scale.y,bL.scale.z=S.scale,S.scale,S.scale
return true
end
function G.pack_claim(n,b)
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
n,b.step or 0,b.x,b.y,b.z,b.vx*10,b.vy*10,b.vz*10,
b.wx*1000,b.wy*1000,b.wz*1000)
end
function G.read_claim(text)
local w=words(text)
if#w<11 then return nil end
local c={n=O(w[1],-1),step=O(w[2],0),x=O(w[3],0),y=O(w[4],0),
z=O(w[5],0),vx=O(w[6],0)/10,vy=O(w[7],0)/10,
vz=O(w[8],0)/10,wx=O(w[9],0)/1000,wy=O(w[10],0)/1000,
wz=O(w[11],0)/1000}
for _,v in ipairs({c.n,c.step,c.x,c.y,c.z,c.vx,c.vy,c.vz,c.wx,c.wy,c.wz})do
if not OF.finite(v)then return nil end
end
if c.step~=math.floor(c.step)then return nil end
return c
end
function G.receive(data)
if type(data)~="table"or not ag()then return false end
if data.ofp~=G.PACKET_HIT and data.ofp~=G.PACKET_PAD then return false end
local _,ey=OF.util.asked_by(data)
if ey==nil then return false end
if data.ofp==G.PACKET_HIT and type(data.t)=="string"then
local c9=G.read_claim(data.t)
if c9~=nil and(ao[ey]==nil or c9.n>ao[ey].n)then
ao[ey]=c9
end
return true
end
if data.ofp==G.PACKET_PAD then
local i=tonumber(data.i)
if G.pad_claim_ok(i,ey)then G.take_pad(i,ey)end
return true
end
return false
end
G.ENGINE_KEYS={"turbosoccer","breakthrough","rimrush","shellpuck"}
local function ax(data)G.receive(data)end
OF.gamemodes.hook("turbosoccer",HOOK_ON_PACKET_RECEIVE,ax)
OF.gamemodes.hook("breakthrough",HOOK_ON_PACKET_RECEIVE,ax)
OF.gamemodes.hook("rimrush",HOOK_ON_PACKET_RECEIVE,ax)
OF.gamemodes.hook("shellpuck",HOOK_ON_PACKET_RECEIVE,ax)
local function da(iL,side)
table.insert(aJ,1,{gi=iL,side=side,t=OF.gamemodes.since_start()})
while#aJ>6 do table.remove(aJ)end
end
function G.predict(b,seconds)
local copy={x=b.x,y=b.y,z=b.z,vx=b.vx,vy=b.vy,vz=b.vz,
wx=b.wx,wy=b.wy,wz=b.wz,step=b.step,
heat=b.heat,heatSpeed=b.heatSpeed}
local fo=math.floor(seconds/P.TICK)
for _=1,fo,2 do
P.ball_tick(copy,A,P.TICK*2)
local s=P.scored(A,copy.x,copy.y,copy.z)
if s~=nil then return s end
end
return nil
end
function G.seat_freed(aT)
if aT==nil then return false end
ao[aT],ak[aT]=nil,nil
if ball~=nil and ball.toucher==aT then ball.toucher,ball.touchN=-1,0 end
return true
end
function G.claim_seen(cO)return ak[cO]end
function G.leaves(cc,why)
local _=why
local hu=cc~=nil and gNetworkPlayers[cc]or nil
if hu~=nil then G.seat_freed(hu.globalIndex)end
end
function G.take_claim(db,U)
if ball==nil or A==nil then return false,"no ball"end
local eQ=ak[db]
if eQ~=nil and U.n<=eQ then return false,"old"end
local eR=(ball.step or 0)-(U.step or 0)
if eR>G.MAX_REWIND then
ak[db]=U.n
return false,"stale"
end
if eR<-G.CLAIM_AHEAD then
ak[db]=U.n
return false,"early"
end
local li=OF.util.local_from_global and OF.util.local_from_global(db)or nil
local their=li~=nil and G.car_of(li)or nil
if their~=nil then
local dx,dy,dz=U.x-their.x,U.y-their.y,U.z-their.z
local d9=G.CLAIM_REACH+math.abs(eR)*P.TICK*2300
if dx*dx+dy*dy+dz*dz>d9*d9 then
ak[db]=U.n
return false,"far"
end
end
local before=G.predict(ball,G.SAVE_LOOK)
ak[db]=U.n
local fZ,f_,f0=U.vx-ball.vx,U.vy-ball.vy,U.vz-ball.vz
ball.x,ball.y,ball.z=U.x,U.y,U.z
ball.vx,ball.vy,ball.vz=U.vx,U.vy,U.vz
ball.wx,ball.wy,ball.wz=U.wx,U.wy,U.wz
local now=ball.step or 0
ball.step=U.step
while(ball.step or 0)<now do P.ball_tick(ball,A)end
ball.toucher,ball.touchN=db,U.n
G.heat_touch(ball,db)
G.judge_touch(db,li,before,math.sqrt(fZ*fZ+f_*f_+f0*f0))
aq(true)
return true
end
function G.take_claims()
local list={}
for iM,fp in pairs(ao)do list[#list+1]={gi=iM,claim=fp}end
table.sort(list,function(a,b)
local sa,sb=a.claim.step or 0,b.claim.step or 0
if sa~=sb then return sa<sb end
local hv,hw=OF.gamemodes.tie_draw(a.gi,sa),OF.gamemodes.tie_draw(b.gi,sb)
if hv~=hw then return hv<hw end
return a.gi<b.gi
end)
for _,e in ipairs(list)do
ao[e.gi]=nil
G.take_claim(e.gi,e.claim)
end
return#list
end
function G.queue_claim_for_suite(iN,fq)ao[iN]=fq end
function G.judge_touch(fs,hx,before,iO)
local side=hx~=nil and G.side_of(hx)or nil
if side==nil then return end
da(fs,side)
aR("on_touch",fs,side,iO or 0)
local after=G.predict(ball,G.SAVE_LOOK)
if before==side and after~=side then
aw("save",fs)
elseif after~=nil and after==-side and before~=-side then
aw("shot",fs)
end
end
local function dc(hy)
local hz=bB()
bN=bN+1
ball.toucher,ball.touchN=hz,bN
G.heat_touch(ball,hz)
return hy
end
function G.pads()
if A==nil then return{}end
if G.padList==nil or G.padScale~=A.scale or G.padKind~=(A.kind or"soccer")then
G.padList=P.pads(A)
G.padScale=A.scale
G.padKind=A.kind or"soccer"
end
return G.padList
end
function G.pad_up(i)
local back=a2[i]
return back==nil or frame>=back
end
local function bd(i)
local pad=G.pads()[i]
if pad==nil then return 0 end
return math.floor((pad.big and P.PAD_BIG.cooldown or P.PAD_SMALL.cooldown)*30+0.5)
end
G.PAD_CLAIM_REACH=1400
function G.pad_claim_ok(i,hA)
local pad=i~=nil and G.pads()[i]or nil
if pad==nil or hA==nil then return false end
local gu=OF.util.local_from_global and OF.util.local_from_global(hA)or nil
if gu==nil or OF.gamemodes.role(gu)~=ah then return false end
local their=G.car_of(gu)
if their==nil then return false end
local spec=pad.big and P.PAD_BIG or P.PAD_SMALL
local dx,dz=their.x-pad.x,their.z-pad.z
local ea=spec.radius+G.PAD_CLAIM_REACH
return dx*dx+dz*dz<=ea*ea
end
function G.take_pad(i,jF)
if i==nil or G.pads()[i]==nil then return false end
if not G.pad_up(i)then return false end
a2[i]=frame+bd(i)
bA=bA+1
aH[#aH+1]=string.format("%.0f:%.0f",i,bA)
while#aH>16 do table.remove(aH,1)end
b9=b9+1
OF.util.publish(bZ,string.format("%.0f %s",b9,table.concat(aH," ")))
return true
end
function G.read_pads()
local text=gGlobalSyncTable[bZ]
if type(text)~="string"then return end
local adopt=frame<=(G.adoptUntil or-1)
for pair in text:gmatch("(%d+:%d+)")do
if not b6[pair]then
b6[pair]=true
local i=tonumber(pair:match("^(%d+)"))
if i~=nil and not ag()and not adopt then
if G.pad_up(i)then a2[i]=frame+bd(i)end
end
end
end
end
local function ez()
if car==nil or car.demolished then return end
for i,pad in ipairs(G.pads())do
if G.pad_up(i)and P.on_pad(car,pad)then
local eS=pad.big and P.PAD_BIG.amount or P.PAD_SMALL.amount
if car.boost<P.BOOST_MAX then
car.boost=math.min(P.BOOST_MAX,car.boost+eS)
if ag()then
G.take_pad(i,bB())
else
a2[i]=frame+bd(i)
OF.util.send_to_host({ofp=G.PACKET_PAD,i=i})
end
OF.gamemodes.round_sound(pad.big and(SOUND_GENERAL_COIN_SPURT or SOUND_GENERAL_COIN)
or SOUND_GENERAL_COIN)
end
end
end
end
function G.lead_ticks()
local eT=80
if network_local_index_from_global~=nil then
local bV=network_local_index_from_global(0)
local hB=type(bV)=="number"and bV>0 and gNetworkPlayers[bV]or nil
local p=hB~=nil and tonumber(hB.ping)or nil
if p~=nil and p>=0 then eT=p end
end
return math.max(0,math.min(30,math.floor(eT/2/(P.TICK*1000)+0.5)))
end
local function b2(phase)
local w=cr()
if w==nil or w.seq<=ci then return false end
if aG~=nil then
local dU=(w.toucher==bB()and w.touchN>=aG.n)or frame>=aG.untilFrame
if not dU then return false end
aG=nil
end
ci=w.seq
local ft,fu,fv=ball~=nil and ball.x or w.x,ball~=nil and ball.y or w.y,
ball~=nil and ball.z or w.z
ball=ball or P.new_ball()
ball.x,ball.y,ball.z,ball.vx,ball.vy,ball.vz=w.x,w.y,w.z,w.vx,w.vy,w.vz
ball.wx,ball.wy,ball.wz,ball.step=w.wx,w.wy,w.wz,w.step
ball.toucher,ball.touchN=w.toucher,w.touchN
ball.heatWire=w.heatWire
G.heat_arm(ball)
local gv=(phase==nil or phase==PLAY)and G.lead_ticks()or 0
for _=1,gv do P.ball_tick(ball,A)end
if car~=nil then
local hC,iP,iQ=P.push_out(car,ball.x,ball.y,ball.z)
if hC~=nil then ball.x,ball.y,ball.z=hC,iP,iQ end
end
av.x=av.x+ft-ball.x
av.y=av.y+fu-ball.y
av.z=av.z+fv-ball.z
return true
end
G.follow_wire=b2
function G.drawn_ball()
if ball==nil then return nil end
local o=av
if o.x*o.x+o.y*o.y+o.z*o.z>600*600 then o.x,o.y,o.z=0,0,0 end
local at={x=ball.x+o.x,y=ball.y+o.y,z=ball.z+o.z}
o.x,o.y,o.z=o.x*0.7,o.y*0.7,o.z*0.7
G.keep_drawn_out(at)
return at
end
function G.keep_drawn_out(at)
if at==nil then return at end
if car~=nil then
local x,y,z=P.push_out(car,at.x,at.y,at.z)
if x~=nil then at.x,at.y,at.z=x,y,z end
end
for i=1,MAX_PLAYERS-1 do
local m=gMarioStates[i]
if m~=nil and G.ACT_DRIVE~=nil and m.action==G.ACT_DRIVE and G.in_room(i)and OF.groups.same(i)then
local c=G.car_view(i)
local x,y,z=P.push_out(c,at.x,at.y,at.z)
if x~=nil then at.x,at.y,at.z=x,y,z end
end
end
return at
end
local function cP()
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
local i=entry.localIndex
if i~=0 and G.in_room(i)then
local c=G.car_of(i)
if c~=nil and not c.demolished then
c.localIndex=i
c.team=OF.teams.of(i)
list[#list+1]=c
end
end
end
return list
end
function G.demolished_by(iR)
if car==nil then return end
car.demolished=true
cB=cB+1
ai=frame+math.floor(P.DEMO_RESPAWN*30)
OF.util.publish_row(0,a5,string.format("%.0f %.0f",cB,iR or-1))
G.burst(car.x,car.y,car.z,"demo")
OF.gamemodes.cue("bad",nil,"ssdemo")
end
function G.place_unplaced()
if car==nil or not car.unplaced or A==nil then return false end
local side=G.side_of(0)
if side==nil then return false end
aF=aF+1
aM(P.respawn_spot(A,side,bB()+aF))
return car.unplaced==nil
end
local function cl()
if car==nil or not car.demolished or ai==nil then return end
if frame<ai then return end
local side=G.side_of(0)or-1
aF=aF+1
local gw=P.respawn_spot(A,side,bB()+aF)
aM(gw)
ai=nil
end
local bM=-1
function G.tick_idle_ball(phase)
if ball==nil or A==nil or phase~=PLAY or bM==frame then return false end
if OF.gamemodes.my_role()==ah and G.in_room(0)then return false end
bM=frame
for _=1,P.SUBSTEPS do P.ball_tick(ball,A)end
return true
end
function G.simulate(m,hD,phase)
if A==nil or car==nil then return end
local eU=phase==a6
local g=G.gravity()
P.GRAVITY=g
local eV=cP()
local dV=OF.teams.of(0)
local fw=G.demos_rule()
local b_=phase==PLAY
for _=1,P.SUBSTEPS do
if not eU and not car.demolished then
P.car_tick(car,hD,A,P.TICK,b_ and ball or nil)
if G.boost_rule()=="unlimited"then car.boost=P.BOOST_MAX end
if b_ then aR("car_tick",car,P.TICK)end
if(car.bumpCool or 0)>0 then car.bumpCool=car.bumpCool-P.TICK end
for _,other in ipairs(eV)do
other.x,other.y,other.z=other.x+other.vx*P.TICK,other.y+other.vy*P.TICK,
other.z+other.vz*P.TICK
local result=P.car_car(car,other,other.maxspeed,other.team==dV,
fw=="off"and"off"or"on")
if result=="demo"then
local hE=gNetworkPlayers[other.localIndex]
G.demolished_by(hE~=nil and hE.globalIndex or-1)
break
elseif result=="bump"then
OF.gamemodes.cue("hazard",nil,"ssbump")
end
end
end
if b_ and ball~=nil then
if not car.demolished then
local eW=P.car_ball(car,ball,ball.step)
if eW~=nil and eW>0 then G.my_touch(eW)end
end
P.ball_tick(ball,A)
end
end
if not car.demolished then
if car.dodgedNow or car.doubleJumpedNow or car.jumpedNow then
OF.gamemodes.round_sound(car.dodgedNow and(SOUND_ACTION_SPIN or SOUND_ACTION_TWIRL)
or SOUND_ACTION_TERRAIN_JUMP)
end
car.dodgedNow,car.doubleJumpedNow,car.jumpedNow=nil,nil,nil
if car.flipResetGot and not br.reset then
br.reset=true
OF.hud.banner("medal",OF.lang.t("FLIP RESET"),nil,{tone="info",quiet=true})
OF.gamemodes.cue("chime",nil,"ssreset")
elseif not car.flipResetGot then
br.reset=nil
end
if b_ then ez()end
end
end
function G.my_touch(eb)
if not ag()and(ball.step or 0)-aB<G.TOUCH_GAP then return end
aB=ball.step or 0
if eb>300 then OF.gamemodes.round_sound_throttled("sshit",4,
eb>1800 and(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)or SOUND_ACTION_HIT)end
if ag()then
local before=G.predict(ball,G.SAVE_LOOK)
dc(eb)
G.judge_touch(bB(),0,before,eb)
return
end
bN=bN+1
aG={n=bN,untilFrame=frame+G.ACK_FRAMES}
OF.util.send_to_host({ofp=G.PACKET_HIT,t=G.pack_claim(bN,ball)})
end
function G.explode(s)
if A==nil then return end
local side=s.side or 1
local fB,by,fC=0,300,side*(A.L+200)
local b=ball
if b~=nil then fB,by,fC=b.x,b.y,b.z end
G.burst(fB,by,fC,"goal")
if car~=nil and not car.demolished then
local dx,dy,dz=car.x-fB,car.y-by,car.z-fC
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<1800 and d>1 then
local k=(1-d/1800)*1600
car.vx,car.vy,car.vz=car.vx+dx/d*k,car.vy+dy/d*k+k*0.4,car.vz+dz/d*k
end
end
local mine=G.side_of(0)
if OF.hud~=nil then
local us=mine~=nil and mine==-side
local line=(s.scorer or-1)>=0 and OF.lang.fill("@ scores",aK(s.scorer))
or OF.lang.t("Own goal")
OF.hud.banner("point",OF.lang.t("GOAL!"),line,
{side=us and"us"or"them"})
end
OF.gamemodes.round_sound(SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6)
G.goalFx={at=frame,x=fB,y=by,z=fC,team=side>0 and"red"or"blue"}
if OF.util.asks(OF.celebrate,"hit")then OF.celebrate.hit(SHAKE_MEDIUM_DAMAGE or 2)end
N=nil
G.goalIndex=OF.util.asks(OF.replay,"written")and OF.replay.written()or nil
end
function G.burst(x,y,z,kind)
if aa==nil or OF.slots==nil or OF.slots.spawn_non_sync==nil then return end
local hF,wy,hG=J(x,y,z)
local n=kind=="goal"and 6 or 2
for i=1,n do
local a=i*2.39
local r=kind=="goal"and 260 or 60
OF.slots.spawn_non_sync(id_bhvExplosion or id_bhvBobombBullyDeathSmoke,E_MODEL_EXPLOSION,
hF+math.cos(a)*r,wy+(i%3)*90,hG+math.sin(a)*r,nil)
end
if kind=="goal"and id_bhvSparkleSpawn~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES,hF,wy+200,hG,nil)
end
end
function G.replay_index(t,count)
count=count or G.REPLAY_TAKE
local dW=math.min(G.REPLAY_FAST,count)
if t<dW then return t+1,false end
return math.min(count,dW+1+(t-dW)*G.REPLAY_SLOW),true
end
function G.replay_frame()
if N==nil or N.skipped then return nil end
local R=OF.replay
if R==nil or type(R.playing)~="function"or R.playing()~="point"then return nil end
local at=R.shown()
if at==nil then return nil end
local out={cars={},slow=type(R.in_slow)=="function"and R.in_slow()==true}
local x,y,z=R.prop_at("ssBall",at)
if x~=nil then out.ball={x=x,y=y,z=z}end
local gy=N.scorerLi
if gy~=nil and type(G.car_token_name)=="function"then
local hH,iS,iT=R.prop_at(G.car_token_name(gy),at)
if hH~=nil then out.cars[gy]={x=hH,y=iS,z=iT}end
end
return out,math.floor(at)
end
local function cK()
if a7("replay")=="off"then return end
if not OF.util.asks(OF.replay,"start_point")then return end
local st=G.state()or{}
local aP=nil
if(st.scorer or-1)>=0 and network_local_index_from_global~=nil then
aP=network_local_index_from_global(st.scorer)
end
local ec=(G.goalIndex or OF.replay.written())+G.REPLAY_AFTER
if aP==nil then aP=G.nearest_car_li(ec-G.REPLAY_AFTER)end
local ok=OF.replay.start_point(aP,"ssBall",G.REPLAY_FRAMES,nil,nil,
{endAt=ec,tail=G.REPLAY_TAKE-G.REPLAY_FAST,ownLens=G.replay_lens})
if not ok then return end
N={from=frame,side=st.side or 1,scorer=st.scorer,scorerLi=aP}
G.replayShot={side=st.side or 1,li=aP,slowCut=false}
ap,ad=nil,nil
end
G.REPLAY_CHASE_NEAR=2600
function G.nearest_car_li(at)
local R=OF.replay
if R==nil or type(R.prop_at)~="function"then return nil end
local gA,_,hI=R.prop_at("ssBall",at)
if gA==nil then return nil end
local best,gB=nil,nil
for i=0,MAX_PLAYERS-1 do
local gC,_,hJ=R.prop_at(G.car_token_name(i),at)
if gC~=nil and OF.groups.same(i)then
local d=(gC-gA)*(gC-gA)+(hJ-hI)*(hJ-hI)
if gB==nil or d<gB then best,gB=i,d end
end
end
return best
end
function G.replay_lens(at)
local R,bW=OF.replay,G.replayShot
if R==nil or bW==nil or aa==nil or A==nil then return nil end
local wx,iU,wz=R.prop_at("ssBall",at)
if wx==nil then return nil end
local iV,by,iW=aO(wx,iU,wz)
local b0=nil
if bW.li~=nil then
local eA,iX,gD=R.prop_at(G.car_token_name(bW.li),at)
if eA~=nil and(eA-wx)*(eA-wx)+(gD-wz)*(gD-wz)>G.REPLAY_CHASE_NEAR*G.REPLAY_CHASE_NEAR then
eA=nil
end
if eA~=nil then
local hK,hL,hM=aO(eA,iX,gD)
b0=bW.chase or{}
bW.chase=b0
b0.x,b0.y,b0.z=hK,hL,hM
end
end
local eX=R.in_slow()
local gE,py,gF,gG,gH,gI=G.replay_camera(iV,by,iW,eX,bW.side,b0)
local cut=false
if eX and not bW.slowCut then bW.slowCut,cut=true,true end
gE,py,gF=J(gE,py,gF)
gG,gH,gI=J(gG,gH,gI)
return gE,py,gF,gG,gH,gI,cut
end
function G.draw_replay()
if N==nil or N.skipped then return false end
local m=gMarioStates[0]
local c=m~=nil and m.controller or nil
if c~=nil and frame-N.from>10 and(c.buttonPressed&A_BUTTON)~=0 then
N.skipped=true
ap,ad=nil,nil
if OF.util.asks(OF.replay,"stop")then OF.replay.stop()end
return false
end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()==nil and frame-N.from>2 then
N.skipped=true
ap,ad=nil,nil
return false
end
local H=OF.hud
local sw,gJ=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local k=math.min(1,(frame-N.from)/12)
local dD=math.floor(gJ*G.REPLAY_BARS*k)
djui_hud_set_color(0,0,0,255)
djui_hud_render_rect(0,0,sw,dD)
djui_hud_render_rect(0,gJ-dD,sw,dD)
local who=(N.scorer or-1)>=0 and OF.lang.fill("Replay - @",aK(N.scorer))or OF.lang.t("Replay")
if H~=nil and H.state_line~=nil then H.state_line("ssreplay",who,{prio=70,tone="info"})end
if OF.util.asks(OF.util,"text")then
local skip=OF.util.say_buttons(OF.lang.t("B - skip"))
local ok,tw=pcall(OF.util.text_size,skip,0.8)
OF.util.text(skip,sw-((ok and type(tw)=="number")and tw or 80)-24,gJ-dD+(dD-16)/2,0.8,
230,230,230,math.floor(220*k))
end
return true
end
local function az(v,x,y,z)
if v~=nil then v.x,v.y,v.z=x,y,z end
end
local function ed(bX,x,y,z,k)
if bX==nil then return{x=x,y=y,z=z}end
bX.x=bX.x+(x-bX.x)*k
bX.y=bX.y+(y-bX.y)*k
bX.z=bX.z+(z-bX.z)*k
return bX
end
local function inside(x,y,z)
if A==nil then return x,y,z end
local d,iY,iZ,i_=P.sdf(A,x,y,z)
if d<60 then
local k=60-d
return x+iY*k,y+iZ*k,z+i_*k
end
return x,y,z
end
function G.camera_goal()
if car==nil then return nil end
local C=G.CAM
local hN,i0,hO=0,1,0
if car.onGround and car.u.y>0.2 then hN,i0,hO=car.u.x,car.u.y,car.u.z end
local b=G.drawn_ball()
local hP,i1,hQ
if aI and b~=nil then
local dx,dy,dz=b.x-car.x,b.y-car.y,b.z-car.z
hP,i1,hQ=P.norm(dx,dy*0.35,dz)
local px,py,pz=car.x-hP*C.back,car.y+C.ballUp,car.z-hQ*C.back
px,py,pz=inside(px,py,pz)
return px,py,pz,G.ball_look(px,py,pz,b.x,b.y,b.z)
end
local vx,vz=car.f.x,car.f.z
local l=math.sqrt(vx*vx+vz*vz)
if l<0.2 then vx,vz,l=car.vx,car.vz,math.sqrt(car.vx*car.vx+car.vz*car.vz)end
if l<1e-3 then vx,vz,l=0,1,1 end
vx,vz=vx/l,vz/l
local gK=car.x-vx*C.back+hN*C.up*0.2
local py=car.y+C.up
local gL=car.z-vz*C.back+hO*C.up*0.2
gK,py,gL=inside(gK,py,gL)
return gK,py,gL,car.x+vx*C.lookAhead,car.y+60,car.z+vz*C.lookAhead
end
function G.ball_look(hR,py,hS,i2,by,i3)
local lx,ly,lz=i2-hR,by-py,i3-hS
local hd=math.sqrt(lx*lx+lz*lz)
local near=math.max(0,math.min(1,1-(hd-G.CAM.back)/G.BALLCAM_NEAR))
local most=math.rad(G.BALLCAM_UP+(G.BALLCAM_UP_NEAR-G.BALLCAM_UP)*near)
if hd>1 and ly>math.tan(most)*hd then ly=math.tan(most)*hd end
return hR+lx,py+ly,hS+lz
end
G.freeCamHeld=false
G.FREE_CAM_HOLDER="turbosoccer"
function G.let_go_on_return()
if G.lensOn or G.freeCamHeld then
G.lens(false)
G.free_cam(false)
end
end
function G.listen_for_return()
if G.listening or not OF.util.asks(OF.groups,"on")then return end
G.listening=OF.groups.on("returned",function()G.let_go_on_return()end)==true
end
function G.free_cam(on)
on=on==true
if on==G.freeCamHeld then return on end
if on then
if not OF.util.asks(OF.util,"lend_free_cam_on")then return false end
G.freeCamHeld=OF.util.lend_free_cam_on(G.FREE_CAM_HOLDER)==true
else
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(G.FREE_CAM_HOLDER)end
G.freeCamHeld=false
end
return G.freeCamHeld
end
function G.replay_camera(dd,by,dX,dY,side,ay)
side=side or 1
if not dY and ay~=nil then
local C=G.REPLAY_CHASE
local dx,dz=dd-ay.x,dX-ay.z
local l=math.sqrt(dx*dx+dz*dz)
if l<1 then dx,dz,l=0,side,1 end
local i4,i5=dx/l,dz/l
local i6,py,i7=inside(ay.x-i4*C.back,math.max(ay.y,0)+C.up+math.max(0,by-ay.y)*C.lift,
ay.z-i5*C.back)
local k=C.toBall
return i6,py,i7,ay.x+(dd-ay.x)*k,ay.y+(by-ay.y)*k,ay.z+(dX-ay.z)*k
end
if dY and G.variant()~=nil and G.variant().replay_spot~=nil then
local gM,py,gN=G.variant().replay_spot(A,dd,by,dX,side)
gM,py,gN=inside(gM,py,gN)
return gM,py,gN,dd,by,dX
end
if dY then
local i8=(dd>=0 and-1 or 1)*(A.GW-260)
local i9,py,ja=inside(i8,A.GH-180,side*(A.L+A.GD-220))
return i9,py,ja,dd,by,dX
end
local jb=dd>=0 and 1 or-1
local S=G.REPLAY_SIDE
local jc,py,jd=inside(dd+jb*S.side,math.max(S.up,by+450),dX-side*S.back)
return jc,py,jd,dd,by,dX
end
G.REPLAY_SIDE={side=1500,up=650,back=1100}
G.lensOn=false
function G.lens(on)
if not on then G.fovExtra=0 end
if on==G.lensOn and on==false then return false end
G.lensOn=on==true
if not OF.util.asks(OF.modifiers,"lens_fov")then return false end
return OF.modifiers.lens_fov(on,G.FOV+(G.fovExtra or 0))
end
G.BOOST_FOV={wide=3,up=0.18,down=0.07}
G.fovExtra=0
function G.boost_lens(dZ)
local B=G.BOOST_FOV
local want=dZ and B.wide or 0
local e=G.fovExtra or 0
e=e+(want-e)*(want>e and B.up or B.down)
if math.abs(want-e)<0.02 then e=want end
G.fovExtra=e
return e
end
function G.camera_frame(m)
if OF.gamemodes.my_role()~=ah then
G.lens(false)
G.free_cam(false)
return false
end
if car==nil or aa==nil then return false end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()=="point"then
ap,ad=nil,nil
return false
end
local hT,py,je,jf,jg,jh=G.camera_goal()
if hT==nil then return false end
G.boost_lens(car~=nil and car.boosting==true)
G.listen_for_return()
G.lens(true)
G.free_cam(true)
ap=ed(ap,hT,py,je,G.CAM.ease)
ad=ed(ad,jf,jg,jh,G.CAM.focusEase)
local eB,fD,eC=J(ap.x,ap.y,ap.z)
local ox,oy,oz=J(ad.x,ad.y,ad.z)
local s=gLakituState
if s~=nil then
az(s.pos,eB,fD,eC)
az(s.curPos,eB,fD,eC)
az(s.goalPos,eB,fD,eC)
az(s.focus,ox,oy,oz)
az(s.curFocus,ox,oy,oz)
az(s.goalFocus,ox,oy,oz)
s.yaw=aA(math.atan(ox-eB,oz-eC)*32768/math.pi)
s.roll=0
end
local c=m~=nil and m.area~=nil and m.area.camera or nil
if c~=nil then
az(c.pos,eB,fD,eC)
az(c.focus,ox,oy,oz)
c.yaw=aA(math.atan(ox-eB,oz-eC)*32768/math.pi)
end
return true
end
local mode={
key="turbosoccer",
name="Turbo Soccer",
holdsHealth=true,
blurb="cars, a giant ball, two goals - boost, flip and fly",
blurbTeams="two sides of cars and one giant ball - boost, flip and fly it in",
aims={[ah]="Drive the ball into the other side's goal."},
how="Everybody drives a car: two sides, one giant ball.\n"
.."Z gas, X brake, B boost, A jump - again to flip.\n"
.."X while steering slides; L and R roll the car in the air.\n"
.."Drive up walls; pads refill boost; top speed demolishes.\n"
.."Y switches the ball cam. Most goals at the buzzer wins.\n"
.."Play: heatseeker - the ball homes on the goal after a touch.",
minPlayers=2,
sidesFrom=2,
maps={},
room={rules={interactions=PLAYER_INTERACTIONS_NONE or 0}},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=300,
teams="always",
symmetric=true,
pointBanner="GOAL",
replayFirst=function()return G.replay_first()end,
contract={
syncKeys={"ofM_SsAt","ofM_SsBall","ofM_SsEvent","ofM_SsPads","ofM_SsState"},
late="play",
leaves=function(de,why)return G.leaves(de,why)end,
death="none",
emotes="off",
victory="stand",
endStats={"Goals","Assists","Saves"},
teamScore=true,
controls={
{button="Z",text="Gas"},
{button="X",text="Brake / reverse - while steering fast: powerslide"},
{button="Stick",text="Steer"},
{button="A",text="Jump - again in the air: flip"},
{button="B",text="Boost"},
{button="L",text="Air roll left"},
{button="R",text="Air roll right (X in the air: free roll)"},
{button="Y",text="Ball cam on / off"},
},
rules="Two sides of cars and one giant ball: drive it into the other side's goal. "
.."Pads refill your boost, a car at top speed wrecks another. Most goals at the buzzer wins.",
},
options={
{key="play",name="Play",
help="the usual match, or the ball that hunts the goal",
choices={
{key="soccer",name="soccer",help="the ball goes where the cars send it"},
{key="heatseeker",name="heatseeker",
help="after every touch the ball homes on the other goal, faster each time"},
}},
{key="demos",name="Demolitions",
help="what a car at max speed does to a car it hits",
choices={
{key="on",name="the other side",help="a hit at max speed wrecks an opponent"},
{key="off",name="bumps only",help="nobody is wrecked, everybody is pushed"},
}},
{key="boost",name="Boost",
help="how boost is had",
choices={
{key="normal",name="normal",help="a third to start, the pads refill it"},
{key="unlimited",name="unlimited",help="never runs out"},
}},
{key="gravity",name="Gravity",
help="how fast cars and the ball fall",
choices={
{key="normal",name="normal",help="as the game plays"},
{key="low",name="low",help="half - long aerials"},
{key="high",name="high",help="heavy and fast"},
}},
{key="replay",name="Goal replay",
help="the three seconds before a goal, again",
choices={
{key="on",name="on",help="after every goal"},
{key="off",name="off",help="straight back to the kickoff"},
}},
},
}
function mode.may_attack(gO,hU)
return false
end
function mode.terms()
local ee=OF.gamemodes.option_showing(mode.key,"demos")
if G.heat_on()or OF.gamemodes.option_showing(mode.key,"play")=="heatseeker"then
return OF.lang.fill("most goals wins - the ball homes on the goal, @",
ee=="off"and"no demolitions"or"max-speed hits wreck")
end
return OF.lang.fill("most goals wins, @",
ee=="off"and"no demolitions"or"max-speed hits wreck")
end
function mode.setup(players,he)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ah)
end
G.hostCount=#players
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
local df=here~=nil and OF.gamemodes.surveyed(here,"ssField")or nil
if here==nil or df==nil then
aQ=true
return
end
aQ=false
local wide=OF.gamemodes.surveyed(here,"ssWide")~=nil
OF.util.publish(b8,string.format("%.0f %.0f %.0f %.0f %.0f %s %s",here.level,here.area or 1,
df.x,df.y,df.z,wide and"1"or"0",G.kind_of_place(here)))
G.begin_kickoff(0,0,-1,0,false,true)
end
function G.begin_kickoff(red,blue,eY,side,ji,first)
local s=G.state()
local seq=(s~=nil and s.seq or 0)+1
ao={}
local seed=(red+blue)*7+(OF.gamemodes.since_start()and math.floor(OF.gamemodes.since_start())or 0)
if first then seed=0 end
G.hostPhaseAt=OF.gamemodes.since_start()or 0
if first then G.hostPhaseAt=G.hostPhaseAt-G.KICK_FRAMES/30 end
local go=first and 0 or G.hostPhaseAt+G.KICK_FRAMES/30
aY(seq,a6,red,blue,eY,side,seed%4,ji,go)
ae()
aS()
aq(true)
end
function mode.late_join(fE)
return ah
end
function mode.on_start()
local kept=car
a8()
G.adoptUntil=G.ADOPT_FRAMES
aI=true
ae()
car=kept or P.new_car(0,P.REST,0,0)
if kept==nil then car.unplaced=true end
aS()
OF.util.publish_row(0,aE,"0 0 0 0 0")
OF.util.publish_row(0,a5,"0 -1")
P.GRAVITY=G.gravity()
aR("on_start")
local s=G.state()
if s~=nil then
bl=nil
G.phase()
end
end
function mode.cleanup()
G.boost_lights_off()
G.goalFx=nil
G.lens(false)
if OF.util.asks(OF.venues,"dress_release")then OF.venues.dress_release()end
if OF.engine~=nil then OF.engine.stop_all("turbosoccer")end
G.free_cam(false)
G.pausedFrames=0
G.return_render_hooks()
for _,name in ipairs(G.tokens_drawn())do OF.gamemodes.hide_token(name)end
G.drawnTokens={}
if OF.ball~=nil then OF.ball.hide("ssBall")end
if ag()then
OF.util.publish(b8,nil)
OF.util.publish(bi,nil)
OF.util.publish(aD,nil)
OF.util.publish(bj,nil)
OF.util.publish(bZ,nil)
end
OF.util.publish_row(0,aE,nil)
OF.util.publish_row(0,a5,nil)
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and G.ACT_DRIVE~=nil and m.action==G.ACT_DRIVE then
local ef=m.marioObj~=nil and m.marioObj.header.gfx or nil
if ef~=nil then ef.scale.x,ef.scale.y,ef.scale.z=1,1,1 end
if aa~=nil and car~=nil then
local x,y,z=J(car.x,0,car.z)
m.pos.x,m.pos.y,m.pos.z=x,y+10,z
end
m.faceAngle.x,m.faceAngle.z=0,0
m.vel.x,m.vel.y,m.vel.z=0,0,0
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
set_mario_action(m,ACT_IDLE,0)
if OF.util.camera_behind_soon~=nil then OF.util.camera_behind_soon()end
end
P.GRAVITY=P.GRAVITY_NORMAL
for _,V in pairs(G.VARIANTS)do
if V.cleanup~=nil then V.cleanup(ag())end
end
P.use_ball("soccer")
a8()
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.my_role()~=ah or not G.in_room(0)then return end
if ae()==nil or G.ACT_DRIVE==nil then return end
if G.countdown_car(m)then return end
local phase=G.phase()
if phase==nil then return end
if car==nil then
car=P.new_car(0,P.REST,0,0)
car.unplaced=true
end
if m.action~=G.ACT_DRIVE then set_mario_action(m,G.ACT_DRIVE,0)end
local f1=G.read_input(m)
G.triggers_off_camera(m)
if N~=nil then f1={throttle=0,steer=0,pitch=0,yaw=0,roll=0}end
G.place_unplaced()
G.simulate(m,f1,phase)
cl()
G.car_to_mario(m)
end
function G.countdown_car(m)
if OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN or G.state()~=nil then return false end
if car==nil then
local eZ=G.kickoff_place(0,0)
if eZ==nil then return true end
car=P.new_car(0,P.REST,0,0)
aM(eZ)
car.fromCountdown=true
end
if ball==nil then aS()end
if m.action~=G.ACT_DRIVE then set_mario_action(m,G.ACT_DRIVE,0)end
G.simulate(m,{throttle=0,steer=0,pitch=0,yaw=0,roll=0},a6)
G.car_to_mario(m)
return true
end
function mode.update()
if not G.in_room(0)or car==nil then return end
G.camera_frame(gMarioStates[0])
end
function mode.host_update()
if aQ then
OF.gamemodes.abandon("Turbo Soccer needs its own field - this map has none.")
return
end
if ae()==nil then return end
local s=G.state()
if s==nil then return end
local eg=((OF.gamemodes.since_start()or 0)-(G.hostPhaseAt or 0))*30
G.hold_the_clock(s)
if s.phase==a6 then
if G.kick_released(s,eg)then
aY(s.seq+1,PLAY,s.red,s.blue,s.scorer,s.side,s.seed,s.ot)
G.hostPhaseAt=OF.gamemodes.since_start()or 0
OF.gamemodes.cue("chime",nil,"ssgo")
end
return
end
if s.phase==b5 then
local wait=G.GOAL_FRAMES+(a7("replay")=="off"and 0 or G.REPLAY_FRAMES)
if eg>=wait then
G.begin_kickoff(s.red,s.blue,s.scorer,s.side,false)
end
return
end
if ball==nil then return end
if not G.in_room(0)then G.tick_idle_ball(s.phase)end
G.take_claims()
local dE=P.scored(A,ball.x,ball.y,ball.z)
if dE~=nil then
G.goal(s,dE)
return
end
aR("host_update",s)
if frame%G.PUBLISH_EVERY==0 then aq(false)end
G.hear_demos()
end
G.pausedFrames=0
function G.hold_the_clock(s)
if s==nil or s.phase==PLAY then return false end
local eh=tonumber(gGlobalSyncTable.ofGmLimit)or 0
if eh<=0 then return false end
if OF.gamemodes.phase~=nil and OF.gamemodes.phase()==OF.gamemodes.OVERTIME then
return false
end
G.pausedFrames=G.pausedFrames+1
if G.pausedFrames<30 then return false end
G.pausedFrames=G.pausedFrames-30
OF.gamemodes.set_round_clock(eh+1)
return true
end
function G.goal(s,side)
ao={}
local red,blue=s.red,s.blue
local bt=side>0 and"red"or"blue"
if bt=="red"then red=red+1 else blue=blue+1 end
local aW=-1
local cd=nil
local now=OF.gamemodes.since_start()
for _,t in ipairs(aJ)do
if t.side==a9(bt)then
if aW<0 then
aW=t.gi
elseif cd==nil and t.gi~=aW and now-t.t<=G.ASSIST_WINDOW then
cd=t.gi
break
end
end
end
if aW<0 and ball.toucher~=nil and ball.toucher>=0
and a1(ball.toucher)==bt then
aW=ball.toucher
end
if aW>=0 then aw("goal",aW)end
if cd~=nil then aw("assist",cd)end
aR("on_goal",side)
local ot=OF.gamemodes.phase~=nil and OF.gamemodes.phase()==OF.gamemodes.OVERTIME
aY(s.seq+1,b5,red,blue,aW,side,s.seed,ot)
aq(true)
G.hostPhaseAt=OF.gamemodes.since_start()or 0
aJ={}
if ot then
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
end
local aX={}
function G.hear_demos()
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]
if np==nil or not np.connected then aX[i]=nil end
if np~=nil and np.connected and row~=nil and OF.groups.of(i)==OF.gamemodes.group_of(mode)then
local w=words(row[a5])
local n,by=O(w[1],0),O(w[2],-1)
local was=aX[i]
if was==nil or n<was then
aX[i]=n
elseif n>was then
aX[i]=n
if by>=0 then aw("demo",by,np.globalIndex)end
end
end
end
end
function mode.overtime()
local red,blue=G.score()
return red==blue
end
function mode.still_winnable()
return OF.teams.in_play()
end
function mode.on_timeout()
local red,blue=G.score()
if red==blue then
OF.gamemodes.finish("Time - a draw at @ each.",nil,red)
return
end
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
function mode.standing(ce)
local w=words(gPlayerSyncTable[ce]and gPlayerSyncTable[ce][aE])
return tostring(O(w[1],0))
end
G.END_STAT_AT={Goals=1,Assists=2,Saves=3}
function mode.end_stat(key,cf)
local at=G.END_STAT_AT[key]
if at==nil then return nil end
local w=words(gPlayerSyncTable[cf]and gPlayerSyncTable[cf][aE])
return O(w[at],0)
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)
local red,blue=G.score()
return key=="red"and red or blue
end,nil)
end
function mode.targets(hV)
if aa==nil or ball==nil then return nil end
local b=G.drawn_ball()
local x,y,z=J(b.x,b.y,b.z)
return{{id="ball",pos={x=x,y=y,z=z},label="Ball",
tone="target",priority=80,compass="offscreen"}}
end
G.drawnTokens={}
function G.tokens_drawn()
local list={}
for name in pairs(G.drawnTokens)do list[#list+1]=name end
table.sort(list)
return list
end
local bG={}
local function model(geo)
if bG[geo]~=nil then return bG[geo]end
if not T.optional("mod_file_exists",false,"actors/"..geo..".bin")then return nil end
local id=T.optional("smlua_model_util_get_id",nil,geo)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
bG[geo]=id
return id
end
G.model=model
local function show(name,geo,x,y,z,fF,yaw,gP,fG,jj,sz)
local id=model(geo)
if id==nil then return nil end
local token=gamemodes().show_token(name,id,{x=x,y=y,z=z})
if token==nil then return nil end
G.drawnTokens[name]=true
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=fF or 0,yaw or 0,gP or 0
if fG~=nil then T.optional("obj_scale_xyz",nil,token,fG,jj or fG,sz or fG)end
if token.oDrawingDistance~=nil then token.oDrawingDistance=30000 end
return token
end
G.show=show
local function hide(name)
if G.drawnTokens[name]then
gamemodes().hide_token(name)
G.drawnTokens[name]=nil
end
end
local function aj(token,x,y,z,fH,yaw,gQ)
if token==nil or token.header==nil then return end
local ct=token.header.gfx
if ct==nil or ct.pos==nil then return end
ct.pos.x,ct.pos.y,ct.pos.z=x,y,z
ct.angle.x,ct.angle.y,ct.angle.z=fH,yaw,gQ
end
G.set_drawn=aj
G.WHEEL_MODEL_R=15
G.WHEEL_STEER=0.42
G.wheelSpin={}
G.wheelYaw={}
G.wheelLast={}
G.wheelRows={}
function G.wheel_frames(name,c,e_,dg)
local cu=((G.wheelSpin[name]or 0)+(e_ or 0))%(2*math.pi*75)
G.wheelSpin[name]=cu
local rx,ry,rz=P.right_of(c)
local out=G.wheelRows[name]
if out==nil then
out={}
G.wheelRows[name]=out
end
for k,w in ipairs(P.WHEELS)do
local spin=cu/w[4]
local gR,gS,gT=c.f.x,c.f.y,c.f.z
local gU,gV,gW=c.u.x,c.u.y,c.u.z
local fI,fJ,fK=rx,ry,rz
if k<=2 and dg~=nil and dg~=0 then
local a=dg*G.WHEEL_STEER
gR,gS,gT=P.rotate(gR,gS,gT,-gU,-gV,-gW,a)
fI,fJ,fK=P.rotate(fI,fJ,fK,-gU,-gV,-gW,a)
end
local hW,hX,hY=P.rotate(gR,gS,gT,fI,fJ,fK,-spin)
local hZ,h_,h0=P.rotate(gU,gV,gW,fI,fJ,fK,-spin)
local fL,yaw,gX=P.euler6(hW,hX,hY,hZ,h_,h0)
local side=w[2]>0 and 1 or-1
local travel=G.wheelTravel[name]
local jk,py,jl=P.point(c,w[1],side*(P.CAR_SIZE.wid/2-2),
w[3]-P.WHEELS_DROP+w[4]+(travel~=nil and travel[k]or 0))
local row=out[k]
if row==nil then
row={}
out[k]=row
end
row.x,row.y,row.z,row.pitch,row.yaw,row.roll=jk,py,jl,fL,yaw,gX
row.size=w[4]/G.WHEEL_MODEL_R
end
return out
end
P.WHEELS_DROP=37.755
local function cv(name,c)
local cL=G.wheelLast[name]
local now=cL or{}
local dx,dy,dz=0,0,0
if cL~=nil then dx,dy,dz=c.x-cL.x,c.y-cL.y,c.z-cL.z end
now.x,now.y,now.z=c.x,c.y,c.z
G.wheelLast[name]=now
local d=dx*c.f.x+dy*c.f.y+dz*c.f.z
if math.abs(d)>400 then d=0 end
return d
end
G.rolled_of=cv
local cg={}
local function bu(name)
local n=cg[name]
if n==nil then
n={name.."W1",name.."W2",name.."W3",name.."W4"}
cg[name]=n
end
return n
end
local function b3(name,c,fM)
local list=G.wheel_frames(name,c,cv(name,c),fM)
local names=bu(name)
for k,w in ipairs(list)do
local x,y,z=J(w.x,w.y,w.z)
local t=show(names[k]or(name.."W"..k),G.GEOS.wheel,x,y,z,w.pitch,w.yaw,w.roll,w.size)
aj(t,x,y,z,w.pitch,w.yaw,w.roll)
end
return list
end
G.draw_wheels=b3
local function cQ(name)
local names=bu(name)
for k=1,4 do hide(names[k])end
end
local function b4(name,c,ei)
if ei~=nil then return ei end
local _,yaw=P.euler(c.f,c.u)
local e0=G.wheelYaw[name]
G.wheelYaw[name]=yaw
if e0==nil then return 0 end
local d=((yaw-e0+0x8000)%0x10000)-0x8000
return P.clamp(-d/900,-1,1)
end
G.shown_steer=b4
function G.feed_engine(i,c,flags,x,y,z)
if engine()==nil or c==nil or c.vx==nil then return false end
local speed=math.abs(P.forward_speed(c))
local share=math.min(1,speed/P.CAR_MAX_SPEED)
local bf
if i==0 then
local m=gMarioStates[0]
local dF=m~=nil and m.controller or nil
local B=G.BUTTONS
if dF~=nil and(ba(dF,B.gas)or ba(dF,B.boost))then bf=1
elseif dF~=nil and ba(dF,B.brake)then bf=0.5
else bf=0 end
else
bf=(flags~=nil and flags.boosting)and 1 or math.min(1,share*1.4)
end
return engine().feed("car",i,share,bf,x,y,z)
end
G.STREAK={back=4,most=460,least=24,jump=700}
local bo={}
G.streakPos=bo
function G.draw_streaks(i,names,wheels,on)
local cM=bo[i]
if cM==nil then
cM={}
bo[i]=cM
end
local S=G.STREAK
for k=1,4 do
local w=wheels~=nil and wheels[k]or nil
local aZ=cM[k]
if aZ==nil then
aZ={}
cM[k]=aZ
end
local drawn=false
if w~=nil then
local dh=aZ[1]
if dh~=nil then
local jx,jy,jz=w.x-dh.x,w.y-dh.y,w.z-dh.z
if jx*jx+jy*jy+jz*jz>S.jump*S.jump then
for n=#aZ,1,-1 do aZ[n]=nil end
end
end
local di=#aZ>S.back and table.remove(aZ)or{}
di.x,di.y,di.z=w.x,w.y,w.z
table.insert(aZ,1,di)
local d0=aZ[#aZ]
if on and#aZ>1 then
local dx,dy,dz=w.x-d0.x,w.y-d0.y,w.z-d0.z
local e1=math.sqrt(dx*dx+dy*dy+dz*dz)
if e1>S.least then
local ej=math.floor(math.asin(P.clamp(-dy/e1,-1,1))*32768/math.pi)
local yaw=math.floor(math.atan(dx,dz)*32768/math.pi)
local x,y,z=J(w.x,w.y,w.z)
local t=show(names.trail[k],G.GEOS.trail,x,y,z,ej,yaw,0,1,1,
math.min(e1,S.most)/100)
aj(t,x,y,z,ej,yaw,0)
drawn=true
end
end
end
if not drawn then hide(names.trail[k])end
end
end
local cN={}
local bH
function G.car_token_name(i)return bH(i).car end
bH=function(i)
local n=cN[i]
if n==nil then
local name="ssCar"..i
n={car=name,flame=name.."Flame",trail={}}
for k=1,4 do n.trail[k]=name.."Trail"..k end
cN[i]=n
end
return n
end
local ab={}
function G.replay_first()
for k=#ab,1,-1 do ab[k]=nil end
local seats=0
for i=0,(MAX_PLAYERS or 16)-1 do
if a0(i)then
seats=seats+1
ab[seats]=bH(i).car
end
end
local n=seats
for k=1,seats do
n=n+1
ab[n]=ab[k].."Flame"
end
for k=1,seats do
for _,w in ipairs(bu(ab[k]))do
n=n+1
ab[n]=w
end
end
return ab
end
G.VIEW_BLEND={place=0.5,turn=1/3,snap=300}
local aU={}
G.smoothViews=aU
local function bp(d,c)
d.x,d.y,d.z=c.x,c.y,c.z
d.f.x,d.f.y,d.f.z=c.f.x,c.f.y,c.f.z
d.u.x,d.u.y,d.u.z=c.u.x,c.u.y,c.u.z
end
function G.smooth_view(i,c)
if c==nil then
aU[i]=nil
return nil
end
local d=aU[i]
local B=G.VIEW_BLEND
if d==nil then
d={f={},u={}}
aU[i]=d
bp(d,c)
else
local jm,vy,jn=c.vx or 0,c.vy or 0,c.vz or 0
local h1,py,h2=d.x+jm/30,d.y+vy/30,d.z+jn/30
local gY,gZ,g_=c.x-h1,c.y-py,c.z-h2
if gY*gY+gZ*gZ+g_*g_>B.snap*B.snap or c.demolished then
bp(d,c)
else
d.x,d.y,d.z=h1+gY*B.place,py+gZ*B.place,h2+g_*B.place
local k=B.turn
local fx,fy,fz=d.f.x+(c.f.x-d.f.x)*k,d.f.y+(c.f.y-d.f.y)*k,d.f.z+(c.f.z-d.f.z)*k
local ux,uy,uz=d.u.x+(c.u.x-d.u.x)*k,d.u.y+(c.u.y-d.u.y)*k,d.u.z+(c.u.z-d.u.z)*k
local fN=math.sqrt(fx*fx+fy*fy+fz*fz)
if fN<1e-6 then
bp(d,c)
else
fx,fy,fz=fx/fN,fy/fN,fz/fN
local g0=ux*fx+uy*fy+uz*fz
ux,uy,uz=ux-fx*g0,uy-fy*g0,uz-fz*g0
local ul=math.sqrt(ux*ux+uy*uy+uz*uz)
if ul<1e-6 then
bp(d,c)
else
d.f.x,d.f.y,d.f.z=fx,fy,fz
d.u.x,d.u.y,d.u.z=ux/ul,uy/ul,uz/ul
end
end
end
end
d.vx,d.vy,d.vz=c.vx,c.vy,c.vz
d.wx,d.wy,d.wz=0,0,0
d.onGround,d.maxspeed,d.boosting=c.onGround,c.maxspeed,c.boosting
d.demolished,d.boost,d.wheels=c.demolished,c.boost,c.wheels
return d
end
G.SUSPENSION={droop=7,travel=10,ease=0.5,kick=1600,push=6,sagMost=9,
k=0.35,d=0.45,from=200}
G.wheelTravel={}
G.bodySag={}
function G.suspension(name,c)
local S=G.SUSPENSION
local t=G.wheelTravel[name]
if t==nil then
t={0,0,0,0}
G.wheelTravel[name]=t
end
for k,w in ipairs(P.WHEELS)do
local want=-S.droop
if A~=nil then
local side=w[2]>0 and 1 or-1
local jo,by,jp=P.point(c,w[1],side*(P.CAR_SIZE.wid/2-2),w[3]-P.WHEELS_DROP)
local g1=P.sdf(A,jo,by,jp)
want=P.clamp(-g1,-S.droop,S.travel)
end
t[k]=t[k]+(want-t[k])*S.ease
end
local b=G.bodySag[name]
if b==nil then
b={sag=0,speed=0,ground=c.onGround}
G.bodySag[name]=b
end
if c.onGround and not b.ground and b.vn~=nil and-b.vn>S.from then
b.speed=b.speed-math.min(-b.vn,S.kick)/S.kick*S.push
b.landed=-b.vn
end
b.ground=c.onGround
if c.vx~=nil then b.vn=c.vx*c.u.x+c.vy*c.u.y+c.vz*c.u.z end
b.speed=b.speed-S.k*b.sag-S.d*b.speed
b.sag=P.clamp(b.sag+b.speed,-S.sagMost,3)
if math.abs(b.sag)<0.05 and math.abs(b.speed)<0.05 then b.sag,b.speed=0,0 end
return b.sag
end
G.SLIDE={every=3,back=-40,side=26,drop=-8,scale=0.55,life=14,rise=1.4,grow=2.2,
minSpeed=250,land=600}
G.slideTick=0
function G.ride_fx(i,c,flags,e2)
local S=G.SLIDE
local m=gMarioStates[i]
local ek=m~=nil and m.marioObj or nil
local ground=flags.onGround==true or c.onGround==true
local fO=flags.slide==true or(c.handbrake or 0)>0.5
local speed=c.vx~=nil and math.abs(P.forward_speed(c))or S.minSpeed
local dG=false
if fO and ground and speed>=S.minSpeed then
G.slideTick=G.slideTick+1
if(G.slideTick+i)%S.every==0 then
local side=((G.slideTick//S.every+i)%2==0)and S.side or-S.side
local x,y,z=J(P.point(c,S.back,side,S.drop))
dG=T.puff(E_MODEL_SMOKE,x,y,z,S.scale,S.life,S.rise,S.grow)~=nil
end
if ek~=nil and SOUND_MOVING_TERRAIN_SLIDE~=nil then
gamemodes().round_sound_from(ek,SOUND_MOVING_TERRAIN_SLIDE+(SOUND_TERRAIN_STONE or 3)*65536)
end
end
local ch=e2~=nil and e2.landed or nil
if ch~=nil then
e2.landed=nil
if ek~=nil then
gamemodes().round_sound_throttled("ssland"..i,6,ch>=S.land
and(SOUND_ACTION_METAL_HEAVY_LANDING or SOUND_ACTION_METAL_LANDING)
or(SOUND_ACTION_METAL_LANDING or SOUND_ACTION_TERRAIN_LANDING),ek)
end
if i==0 and m~=nil and ch>=S.land then
T.optional("queue_rumble_data_mario",nil,m,4,50)
end
end
return dG,ch
end
local function al(i,c,g2,flags,fP)
local names=bH(i)
local name=names.car
if c==nil or flags.demolished then
hide(name)
hide(names.flame)
cQ(name)
for k=1,4 do hide(names.trail[k])end
bo[i]=nil
G.wheelTravel[name],G.bodySag[name]=nil,nil
return
end
local e3=G.suspension(name,c)
local x,y,z=J(c.x+c.u.x*e3,c.y+c.u.y*e3,c.z+c.u.z*e3)
local cD,yaw,dj=P.euler(c.f,c.u)
G.feed_engine(i,c,flags,x,y,z)
local token=show(name,G.CAR_GEO[g2]or G.GEOS.carBlue,x,y,z,cD,yaw,dj)
aj(token,x,y,z,cD,yaw,dj)
local wheels=b3(name,c,b4(name,c,fP))
G.draw_streaks(i,names,wheels,flags.maxspeed)
G.ride_fx(i,c,flags,G.bodySag[name])
if flags.boosting then
local jq,by,jr=P.point(c,-48,0,16)
local g3,g4,g5=J(jq,by,jr)
local cE=0.85+0.3*((frame*7+i*3)%5)/4
aj(show(names.flame,G.GEOS.flame,g3,g4,g5,cD,yaw,dj,cE,cE,cE),
g3,g4,g5,cD,yaw,dj)
G.boost_light(i,g3,g4,g5,cE)
else
hide(names.flame)
G.boost_light(i,nil)
end
end
G.BOOST_LIGHT={r=255,g=150,b=60,radius=640,intensity=2.0}
local bY={}
for i=0,(MAX_PLAYERS or 16)-1 do bY[i]="ss.boost"..i end
function G.boost_light(i,x,y,z,fQ)
local key=bY[i]
if key==nil then return false end
if x==nil then return T.le_let_go(key)and false end
local L=G.BOOST_LIGHT
return T.le_hold(key,x,y,z,L.r,L.g,L.b,L.radius,L.intensity*(fQ or 1))
end
function G.boost_lights_off()
for i=0,(MAX_PLAYERS or 16)-1 do T.le_let_go(bY[i])end
end
local aN={}
function G.borrow_render_hooks()
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local o=m~=nil and m.marioObj or nil
if o~=nil and G.seated(m)and a0(i)then
if aN[i]==nil then aN[i]=o.hookRender or 0 end
o.hookRender=1
end
end
end
function G.return_render_hooks()
for i,was in pairs(aN)do
local m=gMarioStates[i]
if m~=nil and m.marioObj~=nil then m.marioObj.hookRender=was end
end
aN={}
end
local cw={}
local cX={demolished=true}
function G.draw_ride_car(i,m,fR)
local R=co()
if m==nil or R==nil then return nil end
local c
if i==0 then
c=R.carState~=nil and R.carState.car or nil
else
c=G.car_view(i)
if c~=nil then
c.onGround=m.action==R.RIDE_GROUND
c.boosting,c.maxspeed,c.demolished=false,false,false
c.wheels=c.onGround and 4 or 0
end
c=G.smooth_view(i,c)
end
if c==nil then
al(i,nil,nil,cX)
return nil
end
local fl=cw[i]
if fl==nil then
fl={}
cw[i]=fl
end
local pad=m.controller
local fS=type(R.buttons)=="function"and R.buttons().brake or X_BUTTON or 0x0040
local el=pad~=nil and T.has_flag(pad.buttonDown or 0,fS)
if i==0 and type(R.slide)=="table"then el=R.slide.on==true end
fl.onGround=m.action==R.RIDE_GROUND
fl.slide=el and fl.onGround
fl.boosting,fl.maxspeed,fl.demolished=false,false,false
al(i,c,fR,fl,nil)
G.borrow_render_hooks()
return c
end
function G.hide_ride_car(i)
al(i,nil,nil,cX)
G.smooth_view(i,nil)
end
G.HEAT_TRAIL={links=16,least=8,every=2,jump=1500,thick=11,thin=1.4,core=5,coreW=0.42}
local bI={at={},n=0}
local aC,a_={},{}
for k=1,G.HEAT_TRAIL.links do aC[k]="ssHeatTail"..k end
for k=1,G.HEAT_TRAIL.core do a_[k]="ssHeatCore"..k end
function G.draw_heat_tail(b,g6,by,g7,on)
local d1=G.HEAT_TRAIL
local bg=bI.at
local eo,ep=0,0
if on and b~=nil then
local dl=bg[1]
if dl~=nil then
local h3,h4,h5=g6-dl.x,by-dl.y,g7-dl.z
if h3*h3+h4*h4+h5*h5>d1.jump*d1.jump then
for k=#bg,1,-1 do bg[k]=nil end
end
end
bI.n=bI.n+1
if bg[1]==nil or bI.n%d1.every==0 then
local dm=#bg>=d1.links and table.remove(bg)or{}
dm.x,dm.y,dm.z=g6,by,g7
table.insert(bg,1,dm)
end
local H=G.HEAT
local js=math.sqrt(b.vx*b.vx+b.vy*b.vy+b.vz*b.vz)
local share=P.clamp((js-H.base)/(H.top-H.base),0,1)
local links=math.min(#bg,math.floor(d1.least+(d1.links-d1.least)*share+0.5))
local e4=G.heat_team(b)
local geo=e4=="red"and G.GEOS.beamRed or e4=="blue"and G.GEOS.beamBlue or nil
local e5,e6,e7=g6,by,g7
for k=1,links do
local p=bg[k]
local dx,dy,dz=e5-p.x,e6-p.y,e7-p.z
local dH=math.sqrt(dx*dx+dy*dy+dz*dz)
if dH>8 then
local f=(k-1)/math.max(1,links-1)
local w=d1.thick+(d1.thin-d1.thick)*f
local b1=math.floor(math.asin(P.clamp(-dy/dH,-1,1))*32768/math.pi)
local yaw=math.floor(math.atan(dx,dz)*32768/math.pi)
local x,y,z
local t
if geo~=nil then
x,y,z=J((e5+p.x)/2,(e6+p.y)/2,(e7+p.z)/2)
t=show(aC[k],geo,x,y,z,b1,yaw,0,w,w,dH/100)
aj(t,x,y,z,b1,yaw,0)
if k<=d1.core then
local h6,h7,h8=J(e5,e6,e7)
local c=show(a_[k],G.GEOS.trail,h6,h7,h8,b1,yaw,0,
w*d1.coreW,w*d1.coreW,dH/100)
aj(c,h6,h7,h8,b1,yaw,0)
ep=k
end
else
x,y,z=J(e5,e6,e7)
t=show(aC[k],G.GEOS.trail,x,y,z,b1,yaw,0,w*0.8,w*0.8,dH/100)
aj(t,x,y,z,b1,yaw,0)
end
eo=k
end
e5,e6,e7=p.x,p.y,p.z
end
else
for k=#bg,1,-1 do bg[k]=nil end
end
for k=eo+1,d1.links do hide(aC[k])end
for k=ep+1,d1.core do hide(a_[k])end
end
local function cx(c)
if car==nil then return end
if car.maxspeed and not br.super then
br.super=true
OF.gamemodes.cue("good",nil,"sssuper")
elseif not car.maxspeed then
br.super=nil
end
end
function mode.scenery()
frame=frame+1
if ae()==nil or not G.in_room(0)then return end
G.gate_doors(true)
local phase=G.phase()
if not ag()then b2(phase)end
G.tick_idle_ball(phase)
G.read_events()
G.read_pads()
if phase==b5 and N==nil and frame-am==G.GOAL_FRAMES then cK()end
if phase~=b5 and N~=nil then
N=nil
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()=="point"then OF.replay.stop()end
end
local rf=nil
local dI=nil
if OF.ball~=nil then
local at=nil
if rf~=nil then
at=rf.ball
elseif ball~=nil and phase~=b5 then
local b=G.drawn_ball()
dI=b
local x,y,z=J(b.x,b.y,b.z)
at={x=x,y=y,z=z}
end
if at~=nil then
ball.radius=P.BALL_RADIUS
ball.turn=((ball.turn or 0)+math.sqrt(ball.vx*ball.vx+ball.vz*ball.vz)/30/P.BALL_RADIUS)%(2*math.pi)
if aR("draw_ball",ball,at)==nil then OF.ball.draw("ssBall",ball,at)end
else
OF.ball.hide("ssBall")
end
local eD=dI~=nil and phase==PLAY and ball.heat~=nil and G.heat_on()
G.draw_heat_tail(ball,dI~=nil and dI.x or 0,dI~=nil and dI.y or 0,dI~=nil and dI.z or 0,eD)
end
G.borrow_render_hooks()
for i=0,MAX_PLAYERS-1 do
local h9=gNetworkPlayers[i]
local eE=h9~=nil and h9.connected and OF.gamemodes.role(i)==ah and G.in_room(i)
and OF.groups.same(i)
if not eE then
al(i,nil,nil,{demolished=true})
elseif rf~=nil and rf.cars[i]~=nil then
local r=rf.cars[i]
local f,u=P.frame_of(r.p,r.yw,r.r)
local x,y,z=aO(r.x,r.y,r.z)
al(i,{x=x,y=y,z=z,f=f,u=u},OF.teams.of(i),G.unpack_flags(r.flags))
elseif i==0 then
if car~=nil then
al(0,car,OF.teams.of(0),{demolished=car.demolished,boosting=car.boosting,
maxspeed=car.maxspeed,onGround=car.onGround,slide=(car.handbrake or 0)>0.5})
cx(car)
end
else
local m=gMarioStates[i]
if m~=nil and m.action==G.ACT_DRIVE then
local c=G.smooth_view(i,G.car_view(i))
local flags=G.unpack_flags(m.actionArg)
al(i,c,OF.teams.of(i),flags)
else
G.smooth_view(i,nil)
al(i,nil,nil,{demolished=true})
end
end
end
for i,pad in ipairs(G.pads())do
G.draw_pad(i,pad)
end
G.draw_team_goals()
G.draw_goal_fx()
aR("scenery",phase,frame)
if car~=nil and OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then
G.camera_frame(gMarioStates[0])
end
if phase==a6 and not G.first_kickoff()then
local left=math.ceil(G.kick_left(G.state(),frame-am)/30)
OF.gamemodes.tick_down(left)
end
end
function G.first_kickoff()
local s=G.state()
return s~=nil and s.seq==1 and s.phase==a6
end
G.PAD_BREATH={period=54,depth=0.06}
function G.draw_pad(i,pad)
local x,y,z=J(pad.x,2,pad.z)
if G.pad_up(i)then
local B=G.PAD_BREATH
local k=1+B.depth*math.sin((frame+i*9)*2*math.pi/B.period)
return show("ssPad"..i,pad.big and G.GEOS.padBig or G.GEOS.padSmall,x,y,z,0,0,0,k,1,k),true
end
return show("ssPad"..i,pad.big and G.GEOS.padBigOff or G.GEOS.padSmallOff,x,y,z,0,0,0),false
end
G.FRAME_BEAM=100
G.FRAME_PULSE={period=52,depth=0.3,thick=1.8}
local dn={"postL","postR","bar"}
function G.draw_team_goals()
if A==nil or A.GW==nil or A.GW<=0 then
for _,side in ipairs({"n","p"})do
for _,b in ipairs(dn)do hide("ssFrame"..side..b)end
end
return 0
end
local B=G.FRAME_PULSE
local k=B.thick*(1+B.depth*math.sin(frame*2*math.pi/B.period))
local drawn=0
for _,side in ipairs({1,-1})do
local geo=side>0 and G.GEOS.beamBlue or G.GEOS.beamRed
local tag="ssFrame"..(side>0 and"p"or"n")
local z=side*(A.L-6)
local h=A.GH+30
local e8=h/G.FRAME_BEAM
local x0,y0,z0=J(-A.GW-15,h/2,z)
local x1=J(A.GW+15,h/2,z)
local jt,ju,jv=J(0,A.GH+15,z)
local one=show(tag.."postL",geo,x0,y0,z0,0x4000,0,0,k,k,e8)
show(tag.."postR",geo,x1,y0,z0,0x4000,0,0,k,k,e8)
show(tag.."bar",geo,jt,ju,jv,0,0x4000,0,k,k,(2*A.GW+60)/G.FRAME_BEAM)
if one~=nil then drawn=drawn+1 end
end
return drawn
end
G.GOAL_FX_FRAMES,G.GOAL_FX_RAYS,G.GOAL_FX_REACH=36,16,1700
G.GOAL_FX_THICK=5
function G.draw_goal_fx()
local g=G.goalFx
local t=g~=nil and frame-g.at or-1
if g==nil or t<0 or t>G.GOAL_FX_FRAMES then
G.goalFx=nil
for k=1,G.GOAL_FX_RAYS do hide("ssRay"..k)end
return 0
end
local u=t/G.GOAL_FX_FRAMES
local geo=g.team=="blue"and G.GEOS.beamBlue or G.GEOS.beamRed
local near,f2=G.GOAL_FX_REACH*u*0.4,G.GOAL_FX_REACH*(0.25+0.75*u)
local eq=G.GOAL_FX_THICK*(1-u)+0.4
local drawn=0
for k=1,G.GOAL_FX_RAYS do
local f3=k*2*math.pi/G.GOAL_FX_RAYS
local dx,dy,dz=P.norm(math.cos(f3),math.sin(k*1.7)*0.5,math.sin(f3))
local e9=(near+f2)/2
local x,y,z=J(g.x+dx*e9,g.y+dy*e9,g.z+dz*e9)
local yaw=math.floor(math.atan(dx,dz)*32768/math.pi)&0xFFFF
local fT=math.floor(-math.asin(dy)*32768/math.pi)&0xFFFF
if show("ssRay"..k,geo,x,y,z,fT,yaw,0,eq,eq,(f2-near)/G.FRAME_BEAM)~=nil then
drawn=drawn+1
end
end
return drawn
end
G.GAUGE={radius=58,width=7,margin=34}
function G.draw_gauge()
local H=OF.hud
if H==nil or car==nil then return false end
local jw,jA=H.screen()
local eG=G.GAUGE
local fa=jw-eG.margin-eG.radius-8
local fc=jA-eG.margin-eG.radius-8
local share=math.max(0,math.min(1,car.boost/P.BOOST_MAX))
H.plate(fa-eG.radius-12,fc-eG.radius-12,(eG.radius+12)*2,(eG.radius+12)*2,
{alpha=0.85,strip=OF.teams.of(0)=="red"and"red"or"blue"})
H.arc(fa,fc,eG.radius,1,eG.width,"plateHi",200,48)
local g8=car.maxspeed and"info"or(share<0.15 and"warn"or"accent")
H.arc(fa,fc,eG.radius,share,eG.width,g8,255,48)
H.text_centred(tostring(math.floor(car.boost+0.5)),fa,fc-4,"title","ink",255)
H.text_centred(car.maxspeed and OF.lang.t("MAX SPEED")or OF.lang.t("BOOST"),fa,fc+26,
"caption",car.maxspeed and"info"or"ink2",235)
return true
end
function G.draw_countdown(phase,dp)
local H=OF.hud
if H==nil then return nil end
local jB,jC=H.screen()
local text=nil
local s=G.state()
if s~=nil and s.seq<=2 then return nil end
if phase==a6 then
local left=math.ceil(G.kick_left(s,dp)/30)
if left>=1 and left<=3 then text=tostring(left)end
elseif phase==PLAY and dp<20 then
text=OF.lang.t("GO!")
end
if text==nil then return nil end
local fU=1+0.25*math.max(0,1-((dp%30)/10))
H.text_centred(text,jB/2,jC*0.36,"display",text=="GO!"and"good"or"accent",255,fU)
return text
end
function G.draw_boards()
local cm=OF.util
if cm==nil or cm.board==nil then return 0 end
local drawn=0
local g9=djui_hud_get_screen_width()
local sh=djui_hud_get_screen_height()
for k,dq in ipairs({"red","blue"})do
local rows={}
for _,e in ipairs(OF.teams.members(dq))do
local w=words(gPlayerSyncTable[e.localIndex]and gPlayerSyncTable[e.localIndex][aE])
local g,a,s,ia,d=O(w[1],0),O(w[2],0),O(w[3],0),O(w[4],0),O(w[5],0)
local score=g*100+a*50+s*50+ia*20+d*10
rows[#rows+1]={name=e.np~=nil and e.np.name or"?",localIndex=e.localIndex,
right=OF.lang.fill("@  @",tostring(score),
string.format("%.0fG %.0fA %.0fS",g,a,s)),sort=score}
end
table.sort(rows,function(x,y)return x.sort>y.sort end)
if#rows>0 then
local x=k==1 and g9*0.03 or g9*0.62
local fd={scale=0.8,columns=1,titleColour=dq=="red"and{255,90,80}or{90,140,255}}
if k==2 and cm.asks(cm,"board_measure")then
local _,_,line,per,_,_,_,_,dJ=
cm.board_measure(sh*0.24,OF.teams.side_name(dq),rows,fd)
local bottom=sh*0.24+((per or#rows)+1)*(line or 0)+10
local iv=G.GAUGE
local dK=g9-iv.margin-2*iv.radius-8-12
local d2=sh-iv.margin-2*iv.radius-8-12
if type(dJ)=="number"and bottom>d2 then
x=math.min(x,dK-dJ-24)
end
end
cm.board(x,sh*0.24,OF.teams.side_name(dq),rows,fd)
drawn=drawn+1
end
end
return drawn
end
function mode.hud()
local H=OF.hud
if H==nil or not G.in_room(0)then return end
if OF.gamemodes.my_role()~=ah then return end
local phase,fV=G.phase()
OF.util.legend(G.controls_lines())
G.draw_gauge()
aR("hud",phase)
G.draw_countdown(phase,fV)
if phase==PLAY and ball~=nil and G.heat_on()then
local sp=math.sqrt(ball.vx*ball.vx+ball.vy*ball.vy+ball.vz*ball.vz)
H.state_line("ssheat",OF.lang.fill("Heatseeker - ball @ km/h",string.format("%.0f",sp*0.036+0.5)),
{prio=40,tone=G.HEAT.top-sp<200 and"bad"or nil,
meter=OF.util.clamp((sp-G.HEAT.base)/(G.HEAT.top-G.HEAT.base),0,1)})
end
if phase==a6 then
H.state_line("sskick",OF.lang.t("Kickoff"),{prio=60})
G.draw_boards()
elseif phase==b5 then
if N~=nil and not N.skipped then G.draw_replay()end
G.draw_boards()
end
if car~=nil and car.demolished and ai~=nil then
local left=math.max(0,(ai-frame)/30)
H.prompt("respawn",OF.lang.t("Demolished - back in"),1-left/P.DEMO_RESPAWN,{tone="bad"})
end
end
function G.controls_lines()
return{
OF.lang.t("Z - gas, X - brake / reverse, stick - steer"),
OF.lang.t("X while steering fast - powerslide"),
OF.lang.t("A - jump, again in the air - flip"),
OF.lang.t("B - boost"),
OF.lang.t("L - air roll left"),
OF.lang.t("R - air roll right (X in the air - free roll)"),
OF.lang.t("On your roof or side: A or the stick - back on the wheels"),
OF.lang.t("Y - ball cam on / off"),
}
end
mode.controls_lines=G.controls_lines
function G.forget_for_suite()
a8()
bG={}
aX={}
G.padList=nil
end
function G.ball_now()return ball end
function G.debug()
return{car=car,ball=ball,A=A,origin=aa,frame=frame,pending=aG,
claims=ao,padDown=a2,replay=N,history=cV,
stats=cb,ballCam=aI,demoUntil=ai}
end
function G.set_car(c)car=c end
function G.set_arena_for_suite(a)A=a end
function G.set_ball(b)ball=b end
local function bJ(index)
return not OF.groups.affects(index)
end
G.FREE_REACH=130
G.FREE_ABOVE={10,190}
G.FREE_CAM={back=680,up=170,ahead=400,ease=0.3}
G.FREE_EXIT_SPEED=150
G.FREE_REENTER=45
G.FREE_HOP=22
local function cy(o)
if o==nil then return end
local dr=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if dr~=nil and not T.has_flag(dr.flags or 0,hidden)then
dr.flags=(dr.flags or 0)+hidden
end
o.oInteractType=0
o.oIntangibleTimer=-1
T.watch_dirty(G.freeWatch)
end
G.FREE_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,cy,nil,"of car")
G.freeWatch=nil
local free=nil
local a3=nil
G.freeKept={}
local a4=nil
function G.level_arena()
if a4~=nil then return a4 end
a4={scale=1,free=true}
a4.sdfFn=function(x,y,z)
local h,d3=nil,nil
if find_floor~=nil then h,d3=find_floor(x,y+60,z)end
h=tonumber(h)or-11000
local best,nx,ny,ha=100000,0,1,0
if h>-10000 then
local n=d3~=nil and d3.normal or nil
local ib,hb,ic=0,1,0
if n~=nil and(n.y or 0)>0.2 then ib,hb,ic=n.x,n.y,n.z end
best,nx,ny,ha=(y-h)*hb,ib,hb,ic
end
local c=tonumber(T.optional("find_ceil_height",nil,x,y-60,z))
if c~=nil and c<20000 and c>h and c-y<best then best,nx,ny,ha=c-y,0,-1,0 end
return best,nx,ny,ha
end
a4.groundMinY=0.3
return a4
end
local bK={}
function G.free_anchors()
if G.FREE_BHV==nil then return bK end
if G.freeWatch==nil then G.freeWatch=T.watch_behaviour(G.FREE_BHV,64)end
local d4=T.watched(G.freeWatch)
if#d4==0 then return bK end
local out=nil
for i=1,#d4 do
local o=d4[i]
local f4=fg(o)
local kept=G.freeKept[f4]
out=out or{}
out[#out+1]={o=o,id=f4,x=kept and kept.x or o.oPosX,y=kept and kept.y or o.oPosY,
z=kept and kept.z or o.oPosZ,yaw=kept and kept.yaw or(o.oFaceAngleYaw or 0)}
end
return out or bK
end
function G.free_driver_of(id)
if id==nil or id==0 then return nil end
if free~=nil and free.anchor==id then return 0 end
for i=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local ie=gNetworkPlayers[i]
if m~=nil and ie~=nil and ie.connected and m.action==G.ACT_DRIVE and a0(i)
and G.unpack_flags(m.actionArg).anchor==id then
return i
end
end
return nil
end
function G.board_door(m)
if free~=nil or m==nil or m.playerIndex~=0 or G.ACT_DRIVE==nil then return nil end
if bJ(0)or m.action==G.ACT_DRIVE then return nil end
local now=get_global_timer~=nil and get_global_timer()or 0
if G.freeLeftAt~=nil and now-G.freeLeftAt<G.FREE_REENTER then return nil end
return G.free_door_of(m)
end
function G.free_try_enter(m)
return T.asks(cZ(),"frame")and cZ().frame(m)or false
end
G.FREE_DOOR={reach=300,lo=-80,hi=260}
local function cz(a)
return G.free_driver_of(a.id)==nil
and not(T.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))
end
function G.free_door_of(m)
return dv(m,G.free_anchors(),G.FREE_DOOR.reach,G.FREE_DOOR.lo,G.FREE_DOOR.hi,cz)
end
function G.use_label(m)
if free~=nil or G.ACT_DRIVE==nil then return nil end
local a=G.free_door_of(m)
if a==nil then return nil end
return{x=a.x,y=a.y,z=a.z,up=200,word="Get in"}
end
function G.ride_label(m)
if free==nil or m==nil or m.action~=G.ACT_DRIVE then return nil end
return{word="Get out",glyph="use"}
end
function G.free_enter(m,a)
local c=P.new_car(a.x,a.y+P.REST,a.z,a.yaw*360/65536,P.BOOST_MAX)
free={car=c,anchor=a.id,o=a.o}
a3=nil
set_mario_action(m,G.ACT_DRIVE,0)
gamemodes().round_sound(SOUND_ACTION_TERRAIN_JUMP)
return true
end
function G.free_exit(m,why)
if free==nil then return false end
local c=free.car
local yaw=math.floor(math.atan(c.f.x,c.f.z)*32768/math.pi+0.5)%65536
local b7={x=c.x,y=c.y-P.REST,z=c.z,yaw=yaw}
if why=="lost"then b7=nil end
if b7~=nil then G.freeKept[free.anchor]=b7 end
if b7~=nil and free.o~=nil then
local o=free.o
f6(o,b7.x,b7.y,b7.z,yaw,"car")
end
free=nil
a3=nil
if m~=nil then
local er=m.marioObj~=nil and m.marioObj.header.gfx or nil
if er~=nil then er.scale.x,er.scale.y,er.scale.z=1,1,1 end
if T.asks(cY(),"let_go")then cY().let_go(m)end
m.faceAngle.x,m.faceAngle.z=0,0
m.pos.y=m.pos.y+120
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.y=(yaw+0x4000)%0x10000
m.forwardVel=G.FREE_HOP
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)
m.vel.y=42
m.forwardVel=G.FREE_HOP
G.freeLeftAt=get_global_timer~=nil and get_global_timer()or 0
if T.camera_behind_soon~=nil then T.camera_behind_soon()end
end
return true
end
local X={x=0,y=0,z=0}
local function dt(c)
if resolve_and_return_wall_collisions==nil then return false end
X.x,X.y,X.z=c.x,c.y+40,c.z
local wall=resolve_and_return_wall_collisions(X,0,90)
if wall==nil or wall.normal==nil then return false end
local n=wall.normal
c.x,c.z=X.x,X.z
local vn=c.vx*n.x+c.vz*n.z
if vn<0 then c.vx,c.vz=c.vx-n.x*vn*1.3,c.vz-n.z*vn*1.3 end
return true
end
function G.free_hold(c,ig,ih)
dt(c)
X.x,X.y,X.z=c.x,c.y+140,c.z
if resolve_and_return_wall_collisions~=nil then
local wall=resolve_and_return_wall_collisions(X,0,90)
if wall~=nil and wall.normal~=nil then
local n=wall.normal
c.x,c.z=X.x,X.z
local vn=c.vx*n.x+c.vz*n.z
if vn<0 then c.vx,c.vz=c.vx-n.x*vn*1.3,c.vz-n.z*vn*1.3 end
end
end
if find_floor_height==nil then return end
if find_floor_height(c.x,c.y+160,c.z)>-10000 then return end
local dx,dz=c.x-ig,c.z-ih
c.x,c.z=ig,ih
local d=math.sqrt(dx*dx+dz*dz)
if d>0.001 then
local ii,ij=dx/d,dz/d
local vn=c.vx*ii+c.vz*ij
if vn>0 then c.vx,c.vz=c.vx-ii*vn*1.2,c.vz-ij*vn*1.2 end
end
end
function G.free_frame(m)
if m==nil or m.playerIndex~=0 then return false end
if free==nil then return G.free_try_enter(m)end
if bJ(0)or m.action~=G.ACT_DRIVE then
if m.action==G.ACT_DRIVE then return G.free_exit(m,"round")end
free=nil
return false
end
local f5=m.controller
local c=free.car
if f5~=nil and T.has_flag(f5.buttonPressed or 0,Y_BUTTON or 0x0080)then
return G.free_exit(m,"x")
end
local ik=G.read_input(m,c,true)
G.triggers_off_camera(m)
local LA=G.level_arena()
local cR=P.GRAVITY
P.GRAVITY=P.GRAVITY_ROUND
for _=1,P.SUBSTEPS do
local jD,jE=c.x,c.z
P.car_tick(c,ik,LA,P.TICK,nil)
G.free_hold(c,jD,jE)
end
c.boost=P.BOOST_MAX
P.GRAVITY=cR
if c.y<-10400 then return G.free_exit(m,"lost")end
m.pos.x,m.pos.y,m.pos.z=c.x,c.y,c.z
m.vel.x,m.vel.y,m.vel.z=c.vx/30,c.vy/30,c.vz/30
local fW,yaw,hc=P.euler(c.f,c.u)
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=aA(fW),aA(yaw),aA(hc)
m.forwardVel=P.forward_speed(c)/30
m.actionArg=bE(c)+free.anchor*bs
if T.asks(spawner(),"run_over_frame")then spawner().run_over_frame(m,m.forwardVel,150)end
return true
end
function G.free_camera(m)
if free==nil or m==nil then
if G.free_car_lens~=nil then G.free_car_lens(nil)end
return false
end
local c=free.car
if G.free_car_lens~=nil then G.free_car_lens(c)end
local C=G.FREE_CAM
local dL,dM=c.f.x,c.f.z
local l=math.sqrt(dL*dL+dM*dM)
if l<0.2 then dL,dM,l=c.vx,c.vz,math.sqrt(c.vx*c.vx+c.vz*c.vz)end
if l<1e-3 then dL,dM,l=0,1,1 end
dL,dM=dL/l,dM/l
local il,py,im=c.x-dL*C.back,c.y+C.up,c.z-dM*C.back
local io,ip,iq=c.x+dL*C.ahead,c.y+60,c.z+dM*C.ahead
a3=a3 or{p={x=il,y=py,z=im},f={x=io,y=ip,z=iq}}
local k=C.ease
local P0,F0=a3.p,a3.f
P0.x,P0.y,P0.z=P0.x+(il-P0.x)*k,P0.y+(py-P0.y)*k,P0.z+(im-P0.z)*k
F0.x,F0.y,F0.z=F0.x+(io-F0.x)*k,F0.y+(ip-F0.y)*k,F0.z+(iq-F0.z)*k
local s=gLakituState
if s~=nil then
az(s.pos,P0.x,P0.y,P0.z)
az(s.curPos,P0.x,P0.y,P0.z)
az(s.goalPos,P0.x,P0.y,P0.z)
az(s.focus,F0.x,F0.y,F0.z)
az(s.curFocus,F0.x,F0.y,F0.z)
az(s.goalFocus,F0.x,F0.y,F0.z)
s.yaw=aA(math.atan(F0.x-P0.x,F0.z-P0.z)*32768/math.pi)
s.roll=0
end
local es=m.area~=nil and m.area.camera or nil
if es~=nil then
az(es.pos,P0.x,P0.y,P0.z)
az(es.focus,F0.x,F0.y,F0.z)
es.yaw=aA(math.atan(F0.x-P0.x,F0.z-P0.z)*32768/math.pi)
end
return true
end
local bh={}
local bq=0
local function cn(stamp)
for id,at in pairs(bh)do
if at~=stamp then
local name="ssFree"..id
hide(name)
for k=1,4 do hide(name.."W"..k)end
bh[id]=nil
end
end
end
function G.free_scenery()
if gamemodes().state()~=gamemodes().OFF and bJ(0)then return 0 end
local drawn=0
bq=bq+1
for _,a in ipairs(G.free_anchors())do
local name="ssFree"..a.id
bh[a.id]=bq
local fX=T.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id)
if G.free_driver_of(a.id)==nil and not fX then
local c={x=a.x,y=a.y+P.REST,z=a.z}
c.f,c.u=P.upright(a.yaw*360/65536)
local et,yaw,fe=P.euler(c.f,c.u)
aj(show(name,G.GEOS.carRed,c.x,c.y,c.z,et,yaw,fe),c.x,c.y,c.z,et,yaw,fe)
G.draw_wheels(name,c,0)
drawn=drawn+1
else
hide(name)
for k=1,4 do hide(name.."W"..k)end
end
end
cn(bq)
local any=false
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local ir=gNetworkPlayers[i]
local eF=m~=nil and ir~=nil and ir.connected and m.action==G.ACT_DRIVE and a0(i)
and(i==0 and free~=nil or(i~=0 and G.unpack_flags(m.actionArg).anchor>0))
if eF then
any=true
local c=i==0 and free.car or G.car_view(i)
al(i,c,"red",G.unpack_flags(m.actionArg))
drawn=drawn+1
elseif not bJ(0)and gamemodes().state()==gamemodes().OFF then
hide("ssCar"..i)
end
end
if any then G.borrow_render_hooks()end
return drawn
end
function G.free_state()return free end
G.FREE_CAR_HOLDER="ssfreecar"
G.freeCarCam=false
function G.free_car_lens(c)
local u=OF.util
if c==nil then
if not G.freeCarCam then return false end
G.freeCarCam=false
if u.asks(u,"return_free_cam")then u.return_free_cam(G.FREE_CAR_HOLDER)end
if u.asks(OF.modifiers,"lens_fov")then OF.modifiers.lens_fov(false,nil,G.FREE_CAR_HOLDER)end
G.fovExtra=0
return false
end
if not G.freeCarCam then
G.freeCarCam=true
if u.asks(u,"lend_free_cam_on")then u.lend_free_cam_on(G.FREE_CAR_HOLDER)end
end
if u.asks(OF.modifiers,"lens_fov")then
OF.modifiers.lens_fov(true,G.FOV+G.boost_lens(c.boosting==true),G.FREE_CAR_HOLDER)
end
return true
end
hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)return G.geometry_allowed(m)end,{group="any"})
hook_event(HOOK_ON_OBJECT_RENDER,function(o)G.render_driver(o)end,{group="any",route="mario"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.free_frame(m)end,{group="any",seat=OF.LOCAL_MARIO})
hook_event(HOOK_UPDATE,function()
G.free_scenery()
G.free_camera(gMarioStates[0])
end,{group="any"})
G.mode=mode
OF.gamemodes.register(mode)
