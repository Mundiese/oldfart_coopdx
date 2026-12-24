local al=OF.bind("get_global_timer",0)
local am=OF.bind("is_player_active",true)
OF=OF or{}
OF.icehockey=OF.icehockey or{}
local HK=OF.icehockey
HK.KEY="icehockey"
HK.ROLE="playing"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
HK.RINK={halfX=3000,halfZ=1400,corner=700,board=110,glass=470,wall=1100}
HK.LINES={blue=900,goal=2600,dotX=1950,dotZ=650,circleR=380,creaseR=230,nDotX=650}
HK.GOAL={x=2600,half=150,h=140,depth=110,post=7}
HK.PUCK={r=26,h=16}
HK.STICK={len=118,blade=40,lie=50}
HK.FEEL={
accel=1.25,top=46,carry=0.92,glide=0.988,stop=0.86,
turnLow=0x0A00,turnHigh=0x0340,grip=0.11,gripLow=0.35,
boardKeep=0.35,
stride=260,
ahead=92,aside=34,sway=14,swayBeat=0.22,
reach=70,catchSpeed=52,slack=150,lockout=12,
wrist=74,wristLift=7,slapLow=84,slapHigh=112,slapLift=11,slapFull=30,
pass=50,passCone=0.6,passMost=3200,aimReach=2600,aimHelp=0.35,
tap=7,
pokeReach=150,pokeFrames=9,pokeKick=22,
checkFull=15,lunge=20,lungeFrames=10,checkReach=115,checkWait=36,
hitPush=34,hitUp=26,hitFrames=22,
faceoff=2.0,
freeWindow=30,judgeFrames=6,
}
HK.PHYS={
gravity=2.2,slide=0.08,drag=0.9965,rest=0.25,
boardRest=0.6,boardGrip=0.9,postRest=0.8,iceBounce=0.3,
cap=125,substep=24,
}
HK.GOALIE={
hard=260,top=26,standW=46,flyW=92,diveW=124,height=128,
flyHeight=46,catch=46,diveFrames=20,dive=30,
}
HK.ST={FREE=0,HELD=1,DEAD=2,KEPT=3}
HK.KIND={NONE=0,SHOT=1,PASS=2}
HK.MOVE={SKATE=0,STOP=1,WRIST=2,WIND=3,SLAP=4,POKE=5,CHARGE=6,LUNGE=7,PASS=8,
CHEER=9,BUTTERFLY=10,DIVE=11}
HK.MOVE_FRAMES={[2]=12,[4]=14,[5]=12,[7]=12,[8]=10,[9]=60,[11]=20}
HK.KEY_PUCK,HK.KEY_SCORE="ofM_HkPuck","ofM_HkScore"
HK.PACKET_GRAB,HK.PACKET_SHOT,HK.PACKET_POKE,HK.PACKET_CHECK="hkgrab","hkshot","hkpoke","hkcheck"
HK.SEND_EVERY=3
HK.HELD_EVERY=8
HK.GEO={
puck="of_hk_puck_geo",lamp="of_hk_lamp_geo",
stickRed="of_hk_stick_red_geo",stickBlue="of_hk_stick_blue_geo",
skate="of_hk_skate_geo",
}
HK.CLIP={
stride="of_hk_stride",glide="of_hk_glide",stop="of_hk_stop",wrist="of_hk_wrist",
wind="of_hk_wind",slap="of_hk_slap",poke="of_hk_poke",lunge="of_hk_check",
pass="of_hk_pass",cheer="of_hk_cheer",crossL="of_hk_cross",crossR="of_hk_cross_r",
}
local S={p=nil,st=0,c=-1,tm=0,kind=0,sh=-1,serial=0,xWas=false,xAt=nil,
at={x=0,y=0,z=0},seq=0,text=nil,mine=nil,origin=nil,
score=nil,scoreText=nil,placed=nil,bAt=nil,bWas=false,aWas=false,
askAt=-999,pokeAt=-999,checkAt=-999,lock=0,heardGoal=nil,heardHit=nil,
placedFor=nil,brake=false,phase={},lastYaw={},turnRate={},lampTil=nil,lampSign=0,meterShow=nil}
HK.state=S
local H={sent=-999,dirty=false,seq=0,lastText=nil,score=nil,idle=0,rotate={}}
function HK.authority()
if OF.gamemodes==nil or type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(HK.mode)==true
end
HK.host=H
local function G()
return al()or 0
end
local function U()
local dF=gNetworkPlayers[0]
return dF~=nil and dF.globalIndex or 0
end
local O={red=1,blue=2}
local ba={[1]="red",[2]="blue"}
HK.TEAM_CODE,HK.CODE_TEAM=O,ba
local function N(c2)
if type(c2)~="number"or c2<0 then return nil end
return OF.util.local_from_global(c2)
end
HK.seat_of=N
local function J(aQ)
if aQ==nil or not OF.util.can_play(aQ)then return nil end
if OF.gamemodes.role(aQ)~=HK.ROLE then return nil end
local side=OF.teams.of(aQ)
if O[side]==nil then
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return nil end
return"red"
end
return side
end
HK.side_of=J
local function other(side)return side=="red"and"blue"or"red"end
HK.other=other
function HK.attack_sign(side)
return side=="blue"and-1 or 1
end
local R={x=0,y=0,z=0}
HK.NOWHERE=R
function HK.origin()
if S.origin~=nil then return S.origin end
local now=G()
if S.nowhereAt==now then return R end
S.nowhereAt=now
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
if here==nil then return R end
local c=modes.surveyed(here,"hkCentre")
if c==nil then return R end
S.origin={x=c.x or 0,y=c.y or 0,z=c.z or 0,level=here.level,area=here.area or 1}
return S.origin
end
function HK.board_gap(x,z)
local b0=HK.RINK
local cx=OF.util.clamp(x,-(b0.halfX-b0.corner),b0.halfX-b0.corner)
local cz=OF.util.clamp(z,-(b0.halfZ-b0.corner),b0.halfZ-b0.corner)
local dx,dz=x-cx,z-cz
local d=math.sqrt(dx*dx+dz*dz)
if d<0.001 then
local dG,dH=b0.halfX-math.abs(x),b0.halfZ-math.abs(z)
if dG<dH then return dG,(x>0 and-1 or 1),0 end
return dH,0,(z>0 and-1 or 1)
end
return b0.corner-d,-dx/d,-dz/d
end
function HK.on_ice(x,z,cF)
local o=HK.origin()
local dI=HK.board_gap(x-o.x,z-o.z)
return dI>=(cF or 0)
end
function HK.goal(c3)
local o=HK.origin()
return o.x+c3*HK.GOAL.x,o.y,o.z
end
local function ao()
return{x=0,y=0,z=0,vx=0,vy=0,vz=0,spin=0}
end
function HK.puck()
if S.p==nil then S.p=ao()end
return S.p
end
HK.EDGE=99999
local PACK="%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f"
local function edge(v)return OF.util.clamp(v,-HK.EDGE,HK.EDGE)end
function HK.pack()
local p=HK.puck()
return string.format(PACK,H.seq%100000,S.st,S.c,S.tm,S.kind,S.sh,S.serial%1000,
edge(p.x),edge(p.y),edge(p.z),math.floor(p.vx*10+0.5),math.floor(p.vy*10+0.5),
math.floor(p.vz*10+0.5))
end
function HK.unpack(text,into)
if type(text)~="string"then return false end
local v={}
for word in string.gmatch(text,"%S+")do v[#v+1]=tonumber(word)end
if#v<13 then return false end
for k=1,13 do
local x=v[k]
if x==nil or x~=x or x>1000000 or x<-1000000 then return false end
end
into.seq,into.st,into.c,into.tm=math.floor(v[1]),math.floor(v[2]),math.floor(v[3]),math.floor(v[4])
into.kind,into.sh,into.serial=math.floor(v[5]),math.floor(v[6]),math.floor(v[7])
local p=into.p
p.x,p.y,p.z=v[8],v[9],v[10]
p.vx,p.vy,p.vz=v[11]/10,v[12]/10,v[13]/10
return true
end
local X={"red","blue","goals","lastGi","lastTeam","assistGi","resumeAt",
"hit","victim","hitX","hitZ","hitPow","call","gkRed","gkBlue"}
HK.SCORE_FIELDS=X
function HK.new_score()
return{red=0,blue=0,goals=0,lastGi=-1,lastTeam=0,assistGi=-1,resumeAt=0,
hit=0,victim=-1,hitX=0,hitZ=0,hitPow=0,call=0,gkRed=-1,gkBlue=-1}
end
function HK.pack_score(er)
local parts={}
for i,k in ipairs(X)do parts[i]=string.format("%.0f",er[k]or 0)end
return table.concat(parts," ")
end
function HK.unpack_score(text)
if type(text)~="string"then return nil end
local dJ,i={},0
for word in string.gmatch(text,"%S+")do
i=i+1
local n=tonumber(word)
if n==nil or n~=n or i>#X then return nil end
dJ[X[i]]=math.floor(n)
end
if i~=#X then return nil end
return dJ
end
function HK.score()
if HK.authority()and H.score~=nil then return H.score end
local text=gGlobalSyncTable[HK.KEY_SCORE]
if text~=S.scoreText then
S.scoreText=text
S.score=HK.unpack_score(text)
end
return S.score or HK.new_score()
end
function HK.points()
local dK=HK.score()
return dK.red or 0,dK.blue or 0
end
function HK.publish(now)
if not HK.authority()then return end
local aR,score=nil,nil
local every=S.st==HK.ST.HELD and HK.HELD_EVERY or HK.SEND_EVERY
if H.dirty or now-H.sent>=every then
H.sent,H.dirty=now,false
H.seq=H.seq+1
aR=HK.pack()
end
if H.score~=nil then
local text=HK.pack_score(H.score)
if text~=H.lastText then
H.lastText=text
score=text
end
end
if aR==nil and score==nil then return end
OF.gamemodes.room_publish(function()
if aR~=nil then OF.util.publish("ofM_HkPuck",aR)end
if score~=nil then OF.util.publish("ofM_HkScore",score)end
end)
end
function HK.hear()
if HK.authority()then return end
local text=gGlobalSyncTable[HK.KEY_PUCK]
if text==S.text then return end
S.text=text
local P={p=ao()}
if not HK.unpack(text,P)then return end
if S.mine~=nil and G()<S.mine.til and P.serial~=S.mine.serial then return end
S.mine=nil
local p=HK.puck()
S.seq,S.st,S.c,S.tm,S.kind,S.sh,S.serial=P.seq,P.st,P.c,P.tm,P.kind,
P.sh,P.serial
p.x,p.y,p.z,p.vx,p.vy,p.vz=P.p.x,P.p.y,P.p.z,P.p.vx,P.p.vy,P.p.vz
end
function HK.goalie_gi(side)
local dL=HK.score()
local es=side=="red"and dL.gkRed or(side=="blue"and dL.gkBlue or-1)
return es or-1
end
function HK.is_goalie(bq)
local side=J(bq)
local dM=bq~=nil and gNetworkPlayers[bq]or nil
if side==nil or dM==nil then return false end
local dN=HK.goalie_gi(side)
return dN>=0 and dN==dM.globalIndex
end
function HK.home_sign(side)
return-HK.attack_sign(side)
end
function HK.crease_gap(m)
local side=J(m.playerIndex)
if side==nil then return nil end
local dO,_,dP=HK.goal(HK.home_sign(side))
return math.sqrt((m.pos.x-dO)^2+(m.pos.z-dP)^2),dO,dP
end
function HK.in_crease(m)
local d=HK.crease_gap(m)
return d~=nil and d<HK.GOALIE.hard+40
end
function HK.keeping(br)
if br==nil or not HK.is_goalie(br)then return false end
local m=gMarioStates[br]
return m~=nil and HK.in_crease(m)
end
function HK.goalie_box(c4)
local side=c4<0 and"red"or"blue"
local bs=N(HK.goalie_gi(side))
local m=bs~=nil and gMarioStates[bs]or nil
if m==nil or J(bs)~=side or not HK.in_crease(m)then return nil end
local dE=HK.GOALIE
local dQ=OF.act.of(m)==HK.ACT_SKATE and(m.actionState or 0)or-1
if dQ==HK.MOVE.BUTTERFLY then return m.pos.x,m.pos.z,dE.flyW,dE.flyHeight,m end
if dQ==HK.MOVE.DIVE then
local d=(m.actionArg or 0)==1 and 1 or-1
local yaw=(m.faceAngle.y or 0)+d*0x4000
return m.pos.x+sins(yaw)*40,m.pos.z+coss(yaw)*40,dE.diveW,dE.flyHeight+20,m
end
return m.pos.x,m.pos.z,dE.standW,dE.height,m
end
local function bb(p,o,aj)
local e8,bp,cX=HK.RINK,HK.GOAL,HK.PHYS
local r=HK.PUCK.r
local rx,rz=p.x-o.x,p.z-o.z
local cY,nx,nz=HK.board_gap(rx,rz)
if cY<r then
local b1=r-cY
p.x,p.z=p.x+nx*b1,p.z+nz*b1
local aM=-(p.vx*nx+p.vz*nz)
if aM>0 then
local tx,tz=p.vx+aM*nx,p.vz+aM*nz
p.vx=tx*cX.boardGrip+nx*aM*cX.boardRest
p.vz=tz*cX.boardGrip+nz*aM*cX.boardRest
aj.board=math.max(aj.board or 0,aM)
end
rx,rz=p.x-o.x,p.z-o.z
end
for _,s in ipairs({-1,1})do
local gx=s*bp.x
for _,et in ipairs({-bp.half,bp.half})do
local dx,dz=rx-gx,rz-et
local d=math.sqrt(dx*dx+dz*dz)
local least=r+bp.post
if d<least and d>0.001 and p.y<bp.h+4 then
local ux,uz=dx/d,dz/d
p.x,p.z=p.x+ux*(least-d),p.z+uz*(least-d)
local bJ=-(p.vx*ux+p.vz*uz)
if bJ>0 then
p.vx=p.vx+ux*bJ*(1+cX.postRest)
p.vz=p.vz+uz*bJ*(1+cX.postRest)
aj.post=math.max(aj.post or 0,bJ)
end
rx,rz=p.x-o.x,p.z-o.z
end
end
local b2=s*(rx-gx)
local outside=b2>-r and b2<bp.depth+r and math.abs(rz)<bp.half+bp.post+r and p.y<bp.h+6
if outside and not S.inNet then
local c5=s*((p.x-p.vx)-o.x-gx)
local bd=c5<=0 and math.abs(rz)<bp.half
if not bd then
local back=bp.depth+r-b2
local bV=bp.half+bp.post+r-math.abs(rz)
if back<bV then
p.x=o.x+gx+s*(bp.depth+r)
if s*p.vx<0 then p.vx=-p.vx*cX.boardRest end
else
local sz=rz>=0 and 1 or-1
p.z=o.z+sz*(bp.half+bp.post+r)
if sz*p.vz<0 then p.vz=-p.vz*cX.boardRest end
end
aj.frame=true
rx,rz=p.x-o.x,p.z-o.z
end
end
end
end
function HK.puck_step(p)
local o,cG,cZ=HK.origin(),HK.PHYS,HK.GOAL
local bt={}
if o==R then return bt end
local floor=o.y
if p.y>floor+0.5 or p.vy>0 then
p.vy=p.vy-cG.gravity
end
local speed=math.sqrt(p.vx*p.vx+p.vz*p.vz+p.vy*p.vy)
if speed>cG.cap then
local k=cG.cap/speed
p.vx,p.vy,p.vz=p.vx*k,p.vy*k,p.vz*k
speed=cG.cap
end
local n=math.max(1,math.ceil(speed/cG.substep))
for _=1,n do
local c6=p.x-o.x
p.x,p.y,p.z=p.x+p.vx/n,p.y+p.vy/n,p.z+p.vz/n
if p.y<floor then
p.y=floor
if p.vy<-4 then
p.vy=-p.vy*cG.iceBounce
bt.landed=true
else
p.vy=0
end
end
bb(p,o,bt)
local eu,ew=p.x-o.x,p.z-o.z
for _,s in ipairs({-1,1})do
local line=s*cZ.x
if not S.inNet and s*(c6-line)<0 and s*(eu-line)>=0
and math.abs(ew)<cZ.half-HK.PUCK.r*0.4 and p.y<o.y+cZ.h-4 then
bt.goal=s
end
end
if bt.goal==nil and S.st==HK.ST.FREE then
for _,s in ipairs({-1,1})do
local kx,kz,half,height=HK.goalie_box(s)
if kx~=nil and math.abs(p.x-kx)<HK.PUCK.r+22 and math.abs(p.z-kz)<half+HK.PUCK.r*0.5
and p.y<o.y+height and s*p.vx>-2 then
bt.save=s
end
end
end
end
if S.inNet then
local s=S.inNet
local cH=o.x+s*cZ.x
local lo,hi=math.min(cH,cH+s*(cZ.depth-HK.PUCK.r)),math.max(cH,cH+s*(cZ.depth-HK.PUCK.r))
p.x=OF.util.clamp(p.x,lo,hi)
p.z=OF.util.clamp(p.z,o.z-cZ.half+HK.PUCK.r,o.z+cZ.half-HK.PUCK.r)
p.vx,p.vz=p.vx*0.5,p.vz*0.5
end
if p.y<=floor+0.5 then
local flat=math.sqrt(p.vx*p.vx+p.vz*p.vz)
if flat>0 then
local keep=math.max(0,flat*cG.drag-cG.slide)/flat
if flat*keep<cG.rest then keep=0 end
p.vx,p.vz=p.vx*keep,p.vz*keep
end
else
p.vx,p.vz=p.vx*0.998,p.vz*0.998
end
p.spin=((p.spin or 0)+math.sqrt(p.vx*p.vx+p.vz*p.vz)*120)%65536
return bt
end
function HK.carry_point(m,now)
local F=HK.FEEL
local yaw=m.faceAngle.y or 0
local dR,dS=sins(yaw),coss(yaw)
local ex,ey=-dS,dR
local b3=math.sin((now or G())*F.swayBeat+(m.playerIndex or 0))*F.sway
local o=HK.origin()
local y=math.max(o.y,m.pos.y)
return m.pos.x+dR*F.ahead-ex*(F.aside+b3),y,m.pos.z+dS*F.ahead-ey*(F.aside+b3)
end
function HK.blade_point(m)
local F=HK.FEEL
local yaw=m.faceAngle.y or 0
local dT,dU=sins(yaw),coss(yaw)
return m.pos.x+dT*F.ahead+dU*F.aside,m.pos.z+dU*F.ahead-dT*F.aside
end
function HK.members(side)
local out={}
for _,entry in ipairs(OF.util.connected_players())do
if J(entry.localIndex)==side then out[#out+1]=entry.localIndex end
end
return out
end
function HK.host_hand(b4)
local dV=gNetworkPlayers[b4]
local side=J(b4)
if dV==nil or side==nil then return false end
S.st,S.c,S.tm,S.kind=HK.ST.HELD,dV.globalIndex,O[side],HK.KIND.NONE
S.inNet=nil
H.faceoffOpen,H.judgeAt=false,nil
local p=HK.puck()
p.vx,p.vy,p.vz=0,0,0
H.dirty=true
return true
end
function HK.host_free(x,y,z,ez,eA)
local o=HK.origin()
local p=HK.puck()
S.st,S.c,S.kind=HK.ST.FREE,-1,HK.KIND.NONE
S.inNet=nil
p.x,p.y,p.z=x or o.x,y or o.y,z or o.z
p.vx,p.vy,p.vz=ez or 0,0,eA or 0
H.dirty=true
end
function HK.host_faceoff()
local o=HK.origin()
if o==R then
H.faceoffWaiting=true
return false
end
H.faceoffWaiting=false
S.inNet=nil
HK.host_free(o.x,o.y+60,o.z,0,0)
S.tm,S.sh=0,-1
H.freeUntil,H.faceoffOpen,H.judgeAt,H.cands=G()+HK.FEEL.freeWindow,true,nil,{}
HK.host_goalies()
return true
end
function HK.host_goalies()
local c7=H.score
if c7==nil then return end
local want=OF.gamemodes.option_now("goalies")~="none"
for _,side in ipairs({"red","blue"})do
local key=side=="red"and"gkRed"or"gkBlue"
local list={}
for _,c8 in ipairs(HK.members(side))do
local dW=gNetworkPlayers[c8]
if dW~=nil then list[#list+1]=dW.globalIndex end
end
table.sort(list)
local now,pick=c7[key]or-1,-1
if want and#list>=2 then
local at=nil
for i,eB in ipairs(list)do if eB==now then at=i end end
if at==nil then
pick=list[1]
elseif H.rotate[side]then
pick=list[at%#list+1]
else
pick=now
end
end
H.rotate[side]=nil
if pick~=now then
c7[key]=pick
H.dirty=true
end
end
end
local function av(kind)
local c9=H.score
if c9==nil then return end
local count=math.floor((c9.call or 0)/100)+1
c9.call=(count%1000)*100+kind
end
HK.whistle=av
function HK.host_goal(b5)
local aS=H.score
if aS==nil then return nil end
local side=HK.attack_sign("red")==b5 and"red"or"blue"
local code=O[side]
aS[side]=math.min(999,(aS[side]or 0)+1)
aS.goals=(aS.goals+1)%100000
local bf=(S.tm==code and S.sh>=0)and S.sh or-1
aS.assistGi=(H.lastPasser~=nil and H.lastPasser.team==code and H.lastPasser.gi~=bf)
and H.lastPasser.gi or-1
aS.lastGi,aS.lastTeam=bf,code
local da=HK.goal_hold()
aS.resumeAt=math.min(999999,math.floor((OF.gamemodes.since_start()+da+HK.FEEL.faceoff)*10))
S.st,S.c=HK.ST.DEAD,-1
S.inNet=b5
H.lastPasser=nil
H.rotate[other(side)]=true
H.dirty=true
return side
end
function HK.host_grab(db)
local bu=N(db)
local side=J(bu)
if side==nil or S.st~=HK.ST.FREE then return false end
local m=gMarioStates[bu]
local p=HK.puck()
local F=HK.FEEL
local eC,eD=HK.blade_point(m)
local dx,dz=p.x-eC,p.z-eD
local bK=F.reach+F.slack+HK.PUCK.r
if dx*dx+dz*dz>bK*bK or p.y>m.pos.y+120 then return false end
if H.lockGi==db and G()<(H.lockTil or 0)then return false end
if H.faceoffOpen then
if G()<(H.freeUntil or 0)then return false end
H.cands=H.cands or{}
H.cands[db]=dx*dx+dz*dz
if H.judgeAt==nil then H.judgeAt=G()+HK.FEEL.judgeFrames end
return false
end
if S.kind==HK.KIND.PASS and S.tm~=O[side]then S.kind=HK.KIND.NONE end
return HK.host_hand(bu)
end
function HK.host_judge_faceoff()
local best,cI=nil,nil
for dX,d2 in pairs(H.cands or{})do
if cI==nil or d2<cI or(d2==cI and dX<best)then best,cI=dX,d2 end
end
H.faceoffOpen,H.judgeAt,H.cands=false,nil,{}
local b6=best~=nil and N(best)or nil
if b6~=nil and S.st==HK.ST.FREE then HK.host_hand(b6)end
end
function HK.host_shot(gi,kind,x,y,z,b7,vy,b8)
if S.st~=HK.ST.HELD or S.c~=gi then return false end
local b9=N(gi)
local side=J(b9)
if side==nil then return false end
local m=gMarioStates[b9]
if(x-m.pos.x)^2+(z-m.pos.z)^2>400*400 then
x,y,z=HK.carry_point(m,G())
end
local speed=math.sqrt(b7*b7+vy*vy+b8*b8)
if speed>HK.PHYS.cap then
local k=HK.PHYS.cap/speed
b7,vy,b8=b7*k,vy*k,b8*k
end
S.st,S.c,S.sh,S.kind=HK.ST.FREE,-1,gi,kind
S.tm=O[side]
S.serial=(S.serial%999)+1
if kind==HK.KIND.PASS then H.lastPasser={gi=gi,team=S.tm}end
H.lockGi,H.lockTil=gi,G()+HK.FEEL.lockout
local p=HK.puck()
p.x,p.y,p.z,p.vx,p.vy,p.vz=x,math.max(HK.origin().y,y),z,b7,vy,b8
H.dirty=true
return true
end
function HK.host_poke(eE)
if S.st~=HK.ST.HELD then return false end
local ca,holder=N(eE),N(S.c)
local side,bL=J(ca),J(holder)
if side==nil or bL==nil or side==bL then return false end
local m,h=gMarioStates[ca],gMarioStates[holder]
local dY,py,dZ=HK.carry_point(h,G())
local dx,dz=dY-m.pos.x,dZ-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>HK.FEEL.pokeReach+HK.FEEL.slack then return false end
local k=d>1 and 1/d or 0
H.lockGi,H.lockTil=S.c,G()+HK.FEEL.lockout
HK.host_free(dY,py,dZ,dx*k*HK.FEEL.pokeKick+(h.vel.x or 0)*0.5,
dz*k*HK.FEEL.pokeKick+(h.vel.z or 0)*0.5)
S.tm=O[side]
return true
end
function HK.host_check(dc,ai,power)
local bw=H.score
if bw==nil then return false end
local bx,aT=N(dc),N(ai)
local side,bM=J(bx),J(aT)
if side==nil or bM==nil or side==bM then return false end
H.checkAt=H.checkAt or{}
local now=G()
if now-(H.checkAt[dc]or-999)<HK.FEEL.checkWait-6 then return false end
local m,v=gMarioStates[bx],gMarioStates[aT]
local dx,dz=v.pos.x-m.pos.x,v.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>HK.FEEL.checkReach+250 then return false end
if HK.keeping(bx)or HK.keeping(aT)then return false end
H.checkAt[dc]=now
local k=d>1 and 1/d or 0
local dd,de=dx*k,dz*k
if d<=1 then dd,de=sins(m.faceAngle.y),coss(m.faceAngle.y)end
power=OF.util.clamp(math.floor(tonumber(power)or 1),1,3)
local o=HK.origin()
if HK.board_gap(v.pos.x-o.x,v.pos.z-o.z)<220 then power=math.min(3,power+1)end
bw.hit=(bw.hit+1)%100000
bw.victim,bw.hitX,bw.hitZ,bw.hitPow=ai,math.floor(dd*100),math.floor(de*100),power
if S.st==HK.ST.HELD and S.c==ai then
local eF,py,eG=HK.carry_point(v,now)
H.lockGi,H.lockTil=ai,now+HK.FEEL.lockout*2
HK.host_free(eF,py,eG,dd*10*power+(v.vel.x or 0)*0.4,de*10*power+(v.vel.z or 0)*0.4)
S.tm=O[side]
end
H.dirty=true
return true
end
function HK.host_save(aU)
local p=HK.puck()
local e4=HK.GOALIE
local speed=math.sqrt(p.vx*p.vx+p.vz*p.vz)
local side=aU<0 and"red"or"blue"
local d0,e5,_,_,m=HK.goalie_box(aU)
if d0==nil then return end
av(1)
local cb=m~=nil and m.playerIndex or nil
if speed<e4.catch and cb~=nil and HK.host_hand(cb)then
S.lock=0
else
local a=(math.random()-0.5)*2.0
local back=speed*(0.35+math.random()*0.2)
p.vx=-aU*back*math.cos(a)
p.vz=back*math.sin(a)
p.vy=6+math.random()*8
p.x=d0-aU*(HK.PUCK.r+24)
S.kind,S.tm=HK.KIND.NONE,O[side]
end
H.dirty=true
end
function HK.goalie_gone(gk)
if type(gk)~="number"or gk<0 then return false end
local cc=N(gk)
return cc==nil or OF.gamemodes.role(cc)~=HK.ROLE
end
function HK.host_frame(now)
if H.score==nil then H.score=HK.new_score()end
if H.faceoffWaiting then HK.host_faceoff()end
if H.judgeAt~=nil and now>=H.judgeAt then HK.host_judge_faceoff()end
local o=HK.origin()
if o==R then return end
local cd=H.score
if now%30==0 and((cd.gkRed or-1)<0 or(cd.gkBlue or-1)<0
or HK.goalie_gone(cd.gkRed)or HK.goalie_gone(cd.gkBlue))then HK.host_goalies()end
local p=HK.puck()
if S.st==HK.ST.HELD then
local bz=N(S.c)
local m=bz~=nil and gMarioStates[bz]or nil
if m==nil or J(bz)==nil then
HK.host_free(p.x,p.y,p.z,0,0)
else
p.x,p.y,p.z=HK.carry_point(m,now)
p.vx,p.vz=m.vel.x or 0,m.vel.z or 0
end
elseif S.st==HK.ST.DEAD then
HK.puck_step(p)
if OF.gamemodes.since_start()*10>=(cd.resumeAt or 0)-HK.FEEL.faceoff*10 then
HK.host_faceoff()
end
elseif S.st==HK.ST.KEPT then
HK.host_free(p.x,p.y,p.z,0,0)
else
local ev=HK.puck_step(p)
if ev.goal~=nil then
HK.host_goal(ev.goal)
elseif ev.save~=nil then
HK.host_save(ev.save)
end
if ev.post~=nil and ev.post>12 then
av(2)
H.dirty=true
end
if ev.board or ev.post or ev.frame then H.dirty=true end
if p.y<o.y-200 or p.y>o.y+HK.RINK.wall or not HK.on_ice(p.x,p.z,-80)then
HK.host_faceoff()
end
local flat=math.sqrt(p.vx*p.vx+p.vz*p.vz)
H.idle=flat<0.5 and(H.idle+1)or 0
if H.idle>30*12 then
H.idle=0
HK.host_faceoff()
end
end
HK.publish(now)
end
function HK.goal_hold()
local e1=OF.replay
if not OF.util.asks(e1,"point_hold")then return 0 end
return e1.point_hold()
end
local function ak(data)
if not OF.util.is_host()then return nil end
if OF.gamemodes.current()~=HK.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local _,aI=OF.util.asked_by(data)
if aI==nil or aI~=data.g then return nil end
if not HK.authority()then
local f={}
for _,k in ipairs({"g","k","v","x","y","z","vx","vy","vz"})do f[k]=data[k]end
OF.gamemodes.hand_to_room(data.ofp,f)
return nil
end
return aI
end
OF.packet_kind(HK.PACKET_GRAB,{round=true,fields={g="gi"}},function(data)
local d1=ak(data)
if d1~=nil then HK.host_grab(d1)end
end)
OF.packet_kind(HK.PACKET_SHOT,{round=true,fields={g="gi",k="int",x="finite",y="finite",
z="finite",vx="finite",vy="finite",vz="finite"}},function(data)
local d3=ak(data)
if d3~=nil then HK.host_shot(d3,data.k,data.x,data.y,data.z,data.vx,data.vy,data.vz)end
end)
OF.packet_kind(HK.PACKET_POKE,{round=true,fields={g="gi"}},function(data)
local d4=ak(data)
if d4~=nil then HK.host_poke(d4)end
end)
OF.packet_kind(HK.PACKET_CHECK,{round=true,fields={g="gi",v="gi",k="int"}},function(data)
local d5=ak(data)
if d5~=nil then HK.host_check(d5,data.v,data.k)end
end)
local function bg(kind,data)
data.ofp,data.g=kind,U()
if HK.authority()then
if kind==HK.PACKET_GRAB then return HK.host_grab(data.g)end
if kind==HK.PACKET_SHOT then
return HK.host_shot(data.g,data.k,data.x,data.y,data.z,data.vx,data.vy,data.vz)
end
if kind==HK.PACKET_POKE then return HK.host_poke(data.g)end
return HK.host_check(data.g,data.v,data.k)
end
return OF.util.send_to_host(OF.packet_stamp(data))
end
HK.ask=bg
function HK.mine()
return S.st==HK.ST.HELD and S.c==U()
end
function HK.pass_target(m)
local side=J(0)
if side==nil then return nil end
local F=HK.FEEL
local yaw=m.intendedMag~=nil and m.intendedMag>8 and m.intendedYaw or m.faceAngle.y or 0
local eH,eI=sins(yaw),coss(yaw)
local best,bN=nil,-2
for _,ce in ipairs(HK.members(side))do
if ce~=0 then
local o=gMarioStates[ce]
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>1 and d<F.passMost then
local k=(dx*eH+dz*eI)/d
if k>F.passCone and k-d/20000>bN then best,bN=o,k-d/20000 end
end
end
end
return best,yaw
end
function HK.let_go(kind,x,y,z,d6,d7,d8)
local now=G()
S.lock=now+HK.FEEL.lockout
if not HK.authority()then
local p=HK.puck()
S.st,S.c,S.kind,S.sh=HK.ST.FREE,-1,kind,U()
S.serial=(S.serial%999)+1
p.x,p.y,p.z,p.vx,p.vy,p.vz=x,y,z,d6,d7,d8
S.mine={til=now+20,serial=S.serial}
end
return bg(HK.PACKET_SHOT,{k=kind,x=math.floor(x),y=math.floor(y),z=math.floor(z),
vx=math.floor(d6*10)/10,vy=math.floor(d7*10)/10,vz=math.floor(d8*10)/10})~=false
end
HK.AIM_STICK=12
function HK.aim(m,speed)
local side=J(0)
if(m.intendedMag or 0)>=HK.AIM_STICK then
local yaw=m.intendedYaw or m.faceAngle.y or 0
m.faceAngle.y=yaw
return sins(yaw),coss(yaw)
end
local yaw=m.faceAngle.y or 0
local cf,cg=sins(yaw),coss(yaw)
if side==nil then return cf,cg end
local F,e6=HK.FEEL,HK.GOAL
local ch=HK.attack_sign(side)
local d9,_,gz=HK.goal(ch)
local dx,dz=d9-m.pos.x,gz-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d>F.aimReach or d<1 then return cf,cg end
local ci=(dx*cf+dz*cg)/d
if ci<0.55 then return cf,cg end
local eJ,eK=HK.goalie_box(ch)
local cj=eJ~=nil and(eK-gz)or 0
local corner=cj>0 and-1 or 1
local tz=gz+corner*(e6.half-HK.PUCK.r-14)
local df,dg=d9-m.pos.x,tz-m.pos.z
local ad=math.sqrt(df*df+dg*dg)
local k=F.aimHelp
local dh,di=cf*(1-k)+df/ad*k,cg*(1-k)+dg/ad*k
local u=math.sqrt(dh*dh+di*di)
local _=speed
return dh/u,di/u
end
function HK.shoot(m,ap)
local F=HK.FEEL
local speed,lift
if ap==nil then
speed,lift=F.wrist,F.wristLift+math.random()*3
else
speed=F.slapLow+(F.slapHigh-F.slapLow)*ap
lift=F.slapLift*(0.4+0.6*ap)+math.random()*4
end
local eM,eN=HK.aim(m,speed)
local x,y,z=HK.carry_point(m,G())
local eO,eP=eM*speed,eN*speed
OF.gamemodes.round_sound(ap~=nil and(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)or(SOUND_ACTION_HIT or 0))
return HK.let_go(HK.KIND.SHOT,x,y+2,z,eO,lift,eP)
end
function HK.pass(m)
local F=HK.FEEL
local x,y,z=HK.carry_point(m,G())
local aV,yaw=HK.pass_target(m)
local dj,dl
if aV~=nil then
local tx,tz=HK.blade_point(aV)
local d=math.sqrt((tx-x)^2+(tz-z)^2)
local t=d/F.pass
tx,tz=tx+(aV.vel.x or 0)*t*0.8,tz+(aV.vel.z or 0)*t*0.8
local dx,dz=tx-x,tz-z
local dm=math.max(1,math.sqrt(dx*dx+dz*dz))
local speed=OF.util.clamp(dm/22,26,F.pass)
dj,dl=dx/dm*speed,dz/dm*speed
else
dj,dl=sins(yaw)*F.pass*0.8,coss(yaw)*F.pass*0.8
end
OF.gamemodes.round_sound(SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT or 0)
return HK.let_go(HK.KIND.PASS,x,y,z,dj,0,dl)
end
function HK.poke(m)
local side=J(0)
if side==nil or S.st~=HK.ST.HELD then return false end
local holder=N(S.c)
if holder==nil or holder==0 or J(holder)==side then return false end
local h=gMarioStates[holder]
local eQ,_,eR=HK.carry_point(h,G())
local d=math.sqrt((eQ-m.pos.x)^2+(eR-m.pos.z)^2)
if d>HK.FEEL.pokeReach then return false end
return bg(HK.PACKET_POKE,{})~=false
end
function HK.check_victim(m)
local side=J(0)
if side==nil then return nil end
local eS,eT=sins(m.faceAngle.y or 0),coss(m.faceAngle.y or 0)
local best,bO=nil,HK.FEEL.checkReach
for _,ck in ipairs(HK.members(other(side)))do
local v=gMarioStates[ck]
local dx,dz=v.pos.x-m.pos.x,v.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<bO and math.abs(v.pos.y-m.pos.y)<160 and(d<50 or(dx*eS+dz*eT)/d>0.2)then
best,bO=ck,d
end
end
return best
end
HK.ACT_SKATE=at_load("allocate_mario_action",
(ACT_GROUP_MOVING or 0x40)|(ACT_FLAG_MOVING or 0x400)|(ACT_FLAG_ALLOW_FIRST_PERSON or 0))
HK.ACT_HIT=at_load("allocate_shared_action",(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800))
function HK.clip_for(m)
local aW,C=HK.MOVE,HK.CLIP
local aX,t=m.actionState or 0,m.actionTimer or 0
if aX==aW.STOP then return C.stop,math.min(t,11)end
if aX==aW.WRIST then return C.wrist,t end
if aX==aW.WIND then return C.wind,math.min(t,13)end
if aX==aW.SLAP then return C.slap,t end
if aX==aW.POKE then return C.poke,t end
if aX==aW.CHARGE then return C.lunge,math.min(t,5)end
if aX==aW.LUNGE then return C.lunge,6+t end
if aX==aW.PASS then return C.pass,t end
if aX==aW.CHEER then return C.cheer,t end
local i=m.playerIndex or 0
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local ph=S.phase[i]or 0
if speed<6 then return C.glide,math.floor(G()/2)%30 end
ph=(ph+speed/HK.FEEL.stride*24)%24
S.phase[i]=ph
if speed>HK.FEEL.top*0.8 and(m.intendedMag or 0)<6 then return C.glide,math.floor(G()/2)%30 end
local yaw=m.faceAngle.y or 0
local was=S.lastYaw[i]or yaw
S.lastYaw[i]=yaw
local turn=((yaw-was+0x8000)%0x10000)-0x8000
S.turnRate[i]=(S.turnRate[i]or 0)*0.8+turn*0.2
if speed>14 and math.abs(S.turnRate[i])>0x0180 then
return S.turnRate[i]>0 and C.crossL or C.crossR,math.floor(ph)
end
return C.stride,math.floor(ph)
end
local function aE(m)
local bW=m.actionState or 0
local id=CHAR_ANIM_WALKING
if bW==HK.MOVE.STOP then id=CHAR_ANIM_SKID_ON_GROUND
elseif bW==HK.MOVE.WRIST or bW==HK.MOVE.SLAP or bW==HK.MOVE.PASS then id=CHAR_ANIM_GROUND_THROW
elseif bW==HK.MOVE.LUNGE or bW==HK.MOVE.CHARGE then id=CHAR_ANIM_DIVE
elseif math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)<4 then id=CHAR_ANIM_IDLE_HEAD_CENTER end
if id~=nil then OF.util.optional("set_character_animation",nil,m,id)end
end
function HK.wear(m)
local ea=m.actionState or 0
if ea==HK.MOVE.BUTTERFLY then
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_CROUCHING)
return nil,nil
end
if ea==HK.MOVE.DIVE then
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_DIVE)
local d=(m.actionArg or 0)==1 and 0x4000 or-0x4000
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=((m.faceAngle.y or 0)+d)%0x10000 end
return nil,nil
end
local name,frame=HK.clip_for(m)
if OF.util.asks(OF.anim,"wear")and OF.anim.wear(m,name,frame)then return name,frame end
aE(m)
return nil,nil
end
function HK.lift(m)
local c_=m.marioObj~=nil and m.marioObj.header.gfx or nil
if c_~=nil and(m.actionState or 0)~=HK.MOVE.DIVE then c_.pos.y=m.pos.y+HK.SKATE.lift end
end
local function aA(m)
if m==nil then return false end
local F,ah=HK.FEEL,HK.MOVE
local st=m.actionState or 0
m.actionTimer=(m.actionTimer or 0)+1
local len=HK.MOVE_FRAMES[st]
if len~=nil and m.actionTimer>=len then
m.actionState,m.actionTimer=ah.SKATE,0
st=ah.SKATE
end
if m.playerIndex==0 and S.hop then
S.hop=false
set_mario_action(m,ACT_JUMP,0)
return true
end
local vx,vz=m.vel.x or 0,m.vel.z or 0
local speed=math.sqrt(vx*vx+vz*vz)
local bA=S.st==HK.ST.HELD and S.c==(gNetworkPlayers[m.playerIndex]or{}).globalIndex
local top=F.top*(bA and F.carry or 1)
local bh=math.min(1,(m.intendedMag or 0)/32)
local yaw=m.faceAngle.y or 0
local cl=HK.keeping(m.playerIndex)
local e7=HK.GOALIE
if cl then
top=math.min(top,e7.top)
if bh<=0.1 and S.p~=nil and st~=ah.DIVE then
local want=math.floor(math.atan(S.at.x-m.pos.x,S.at.z-m.pos.z)*32768/math.pi)
yaw=approach_s16_symmetric(yaw,want,0x0600)
m.faceAngle.y=yaw
end
end
if st==ah.BUTTERFLY or st==ah.DIVE then
local keep=st==ah.DIVE and 0.93 or 0.82
m.vel.x,m.vel.z,m.vel.y=vx*keep,vz*keep,0
m.forwardVel=math.sqrt(m.vel.x^2+m.vel.z^2)
local bX=perform_ground_step(m)
HK.lift(m)
if bX==GROUND_STEP_LEFT_GROUND then set_mario_action(m,ACT_FREEFALL,0)return true end
HK.wear(m)
return false
end
local bY=st==ah.STOP or(m.playerIndex==0 and S.brake)
if bY and st~=ah.STOP and m.playerIndex==0 then
m.actionState,m.actionTimer=ah.STOP,0
st=ah.STOP
end
if st==ah.STOP and not(m.playerIndex==0 and S.brake)and m.playerIndex==0 then
m.actionState,m.actionTimer=ah.SKATE,0
st=ah.SKATE
end
local aJ=st==ah.WIND or st==ah.CHARGE
if bh>0.1 then
local k=math.min(1,speed/F.top)
local rate=math.floor(F.turnLow+(F.turnHigh-F.turnLow)*k)
yaw=approach_s16_symmetric(yaw,m.intendedYaw or yaw,rate)
m.faceAngle.y=yaw
end
local cJ,cK=sins(yaw),coss(yaw)
if st==ah.STOP then
vx,vz=vx*F.stop,vz*F.stop
if speed>12 then
OF.util.optional("set_mario_particle_flags",nil,m,PARTICLE_DUST or 1,false)
end
elseif st==ah.LUNGE and m.actionTimer<F.lungeFrames then
vx,vz=vx+cJ*F.lunge/F.lungeFrames*2,vz+cK*F.lunge/F.lungeFrames*2
elseif bh>0.1 and not aJ then
vx,vz=vx+cJ*F.accel*bh,vz+cK*F.accel*bh
else
vx,vz=vx*F.glide,vz*F.glide
end
if aJ then vx,vz=vx*0.96,vz*0.96 end
speed=math.sqrt(vx*vx+vz*vz)
local grip=F.grip+(F.gripLow-F.grip)*math.max(0,1-speed/20)
if st==ah.STOP then grip=0.02 end
local along=vx*cJ+vz*cK
if along>0 or st~=ah.STOP then
local s2=speed
vx=vx+(cJ*s2-vx)*grip
vz=vz+(cK*s2-vz)*grip
end
speed=math.sqrt(vx*vx+vz*vz)
local cap=st==ah.LUNGE and top+F.lunge or top
if speed>cap then
vx,vz=vx*cap/speed,vz*cap/speed
speed=cap
end
m.vel.x,m.vel.z,m.vel.y=vx,vz,0
m.forwardVel=speed
m.slideVelX,m.slideVelZ=vx,vz
local step=perform_ground_step(m)
HK.lift(m)
if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)
return true
elseif step==GROUND_STEP_HIT_WALL and m.wall~=nil then
local n=m.wall.normal
local d=vx*n.x+vz*n.z
if d<0 then
m.vel.x=(vx-(1+F.boardKeep)*d*n.x)*0.9
m.vel.z=(vz-(1+F.boardKeep)*d*n.z)*0.9
if-d>30 and m.playerIndex==0 then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BONK)
end
end
end
if speed>14 and(G()%4)==(m.playerIndex or 0)%4 and SOUND_MOVING_TERRAIN_SLIDE~=nil then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_MOVING_TERRAIN_SLIDE+((SOUND_TERRAIN_ICE or 6)<<16))
end
HK.wear(m)
return false
end
HK.act_skate=aA
local function aN(m)
if m==nil then return false end
m.actionTimer=(m.actionTimer or 0)+1
local step=perform_air_step(m,0)
local yaw=(m.faceAngle.y or 0)+0x0900
if yaw>0x7FFF then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_BACKWARD_AIR_KB)
if step==AIR_STEP_LANDED then
m.vel.y=0
if m.actionTimer>=HK.FEEL.hitFrames then
set_mario_action(m,HK.ACT_SKATE or ACT_IDLE,0)
else
m.vel.y=8
end
elseif step==AIR_STEP_HIT_WALL then
m.vel.x,m.vel.z=-(m.vel.x or 0)*0.4,-(m.vel.z or 0)*0.4
end
if m.actionTimer>90 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
HK.act_hit=aN
if HK.ACT_SKATE~=nil and HK.ACT_HIT~=nil then
at_load("hook_mario_action",HK.ACT_SKATE,{every_frame=aA})
at_load("hook_mario_action",HK.ACT_HIT,{every_frame=aN})
end
local mode={
key="icehockey",
name="Ice Hockey",
blurb="ice hockey on skates - carry it, pass it, shoot it past the other side's goalie",
blurbTeams="ice hockey on skates - carry it, pass it, shoot it past the other side's goalie",
how="Two sides on skates, one puck, a player of each side in goal.\n"
.."With the puck: B shoots - hold it for a slap shot; A passes to the ring.\n"
.."Without it: B pokes the puck away, hold X to throw a body check.\n"
.."In goal: hold B for the butterfly, A with the stick to a side dives.\n"
.."Skate onto a loose puck to take it. Z stops, A hops.\n"
.."Score in the far net - first side to the target wins.",
aims={[HK.ROLE]="Score in the far net - guard your own."},
minPlayers=2,
sidesFrom=2,
teams="always",
symmetric=true,
contract={
syncKeys={"ofM_HkPuck","ofM_HkScore"},
late="play",
leaves=function(aY,why)return HK.leaves(aY,why)end,
death="fake",
respawn="base",
emotes="wheel",
victory="stand",
endStats={"Goals"},
teamScore=true,
controls={
{button="Stick",text="Skate - let go to glide"},
{button="B",text="With the puck: shoot, hold for a slap shot - without it: poke check"},
{button="A",text="With the puck: pass to the ring - without it: hop"},
{button="X",text="Hold: charge a body check, let go to throw it"},
{button="Z",text="Hockey stop"},
{button="Hold B",text="In goal: butterfly - A with the stick to a side: dive"},
},
rules="Two sides on The Frostbowl, one puck: carry it, pass it and shoot it into the other side's net. "
.."With goalies on, a player of each side starts in goal and the next takes over after every goal against. "
.."First side to the target wins; on the clock, most goals.",
},
maps={},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_SOLID or 1}},
tagRule="team",
defaultLimit=300,
music=SEQ_LEVEL_SNOW,
target={name="goals to win",asks="How many goals win the round",
default=5,min=1,max=20,step=1},
pointBanner="GOAL",
replayBall="hkPuck",
options={
{key="goalies",name="Goalies",
help="who stands in the nets",
choices={
{key="players",name="players",help="one player a side starts in goal and may skate out; a goal against swaps"},
{key="none",name="empty nets",help="nobody in goal - goals come quickly"},
}},
{key="checks",name="Body checks",
help="whether X throws a check",
choices={
{key="on",name="on",help="hold X to charge a check, let go to throw it"},
{key="off",name="off",help="only the poke check takes the puck"},
}},
},
}
HK.mode=mode
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,HK.ROLE)
end
S.origin=nil
H.score=HK.new_score()
H.seq,H.lastText,H.lastPasser,H.checkAt,H.idle,H.rotate=0,nil,nil,{},0,{}
HK.host_faceoff()
if OF.util.is_host()then
OF.util.publish("ofM_HkPuck",HK.pack())
OF.util.publish("ofM_HkScore",HK.pack_score(H.score))
end
return true
end
function mode.on_start()
S.origin,S.mine,S.text,S.scoreText,S.score=nil,nil,nil,nil,nil
S.placed,S.bAt,S.bWas,S.aWas,S.brake,S.hop=nil,nil,false,false,false,false
S.wasGoalie,S.placedLive=nil,nil
S.askAt,S.pokeAt,S.checkAt,S.lock=-999,-999,-999,0
S.heardGoal,S.heardHit,S.heardCall,S.placedFor,S.lampTil,S.meterShow=nil,nil,nil,nil,nil,nil
S.inNet,S.phase=nil,{}
if not OF.util.is_host()and not HK.authority()then
S.p=nil
S.st,S.c=HK.ST.FREE,-1
end
end
function mode.late_join(aZ)
local _=aZ
return HK.ROLE
end
function mode.team_home(side)
local o=HK.origin()
return{x=o.x-HK.attack_sign(side)*1400,y=o.y,z=o.z,level=o.level,area=o.area}
end
function mode.may_attack(bB,cm)
local _=bB
local _v=cm
return false
end
local function aB(m)
if m==nil or m.playerIndex~=0 then return false end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
return J(0)~=nil
end
HK.live_here=aB
HK.SUB={}
do
local function sub(name)
local a=_G[name]
if type(a)=="number"then HK.SUB[a]=true end
end
for _,name in ipairs({"ACT_IDLE","ACT_WALKING","ACT_DECELERATING","ACT_BRAKING","ACT_TURNING_AROUND",
"ACT_FINISH_TURNING_AROUND","ACT_BRAKING_STOP","ACT_JUMP_LAND","ACT_FREEFALL_LAND",
"ACT_DOUBLE_JUMP_LAND","ACT_JUMP_LAND_STOP","ACT_FREEFALL_LAND_STOP","ACT_DOUBLE_JUMP_LAND_STOP",
"ACT_SIDE_FLIP_LAND","ACT_SIDE_FLIP_LAND_STOP","ACT_START_CROUCHING","ACT_CROUCHING",
"ACT_STOP_CROUCHING","ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_CROUCH_SLIDE","ACT_SLIDE_KICK",
"ACT_STANDING_AGAINST_WALL","ACT_PANTING","ACT_HOLD_IDLE","ACT_LONG_JUMP_LAND",
"ACT_LONG_JUMP_LAND_STOP","ACT_BACKFLIP_LAND","ACT_BACKFLIP_LAND_STOP","ACT_TRIPLE_JUMP_LAND",
"ACT_TRIPLE_JUMP_LAND_STOP","ACT_SHOCKWAVE_BOUNCE","ACT_GROUND_POUND_LAND","ACT_BUTT_SLIDE",
"ACT_STOMACH_SLIDE","ACT_DIVE_SLIDE","ACT_HARD_BACKWARD_GROUND_KB","ACT_SOFT_BACKWARD_GROUND_KB",
"ACT_SLEEPING","ACT_START_SLEEPING","ACT_WAKING_UP"})do
sub(name)
end
end
local function aw(m)
if m==nil or HK.ACT_SKATE==nil then return false end
if OF.gamemodes.current()~=mode then return false end
local bP=OF.gamemodes.state()
if bP~=OF.gamemodes.ACTIVE and bP~=OF.gamemodes.COUNTDOWN then return false end
if J(m.playerIndex)==nil then return false end
local o=HK.origin()
if o==R then return false end
return HK.on_ice(m.pos.x,m.pos.z,-60)and math.abs(m.pos.y-o.y)<400
end
HK.skating=aw
OF.gamemodes.hook(mode,HOOK_BEFORE_SET_MARIO_ACTION,function(m,ab)
if m==nil or m.playerIndex~=0 then return nil end
if not aw(m)then return nil end
if HK.SUB[ab]then return HK.ACT_SKATE end
if ab==ACT_LONG_JUMP or ab==ACT_TRIPLE_JUMP or ab==ACT_DIVE or ab==ACT_JUMP_KICK
or ab==ACT_BACKFLIP or ab==ACT_SIDE_FLIP or ab==ACT_GROUND_POUND then
return ACT_JUMP
end
return nil
end)
function HK.press(m,a_,a0,cL,aq)
local F,MV=HK.FEEL,HK.MOVE
local now=G()
S.brake=cL
local bZ=m.actionState or 0
if OF.act.of(m)~=HK.ACT_SKATE then
S.bAt,S.xAt=nil,nil
return nil
end
local aa=HK.mine()
local cn=HK.keeping(0)
if cn and not aa then
S.bAt,S.xAt=nil,nil
if bZ==MV.DIVE then return"dive"end
local sx=m.controller~=nil and(m.controller.stickX or 0)or 0
if a_ and math.abs(sx)>24 then
m.actionState,m.actionTimer,m.actionArg=MV.DIVE,0,sx<0 and 1 or 2
local yaw=(m.faceAngle.y or 0)+(sx<0 and 0x4000 or-0x4000)
m.vel.x,m.vel.z=sins(yaw)*HK.GOALIE.dive,coss(yaw)*HK.GOALIE.dive
OF.gamemodes.round_sound(SOUND_ACTION_TERRAIN_BODY_HIT_GROUND or SOUND_ACTION_HIT or 0)
return"dive"
end
if a0 then
if bZ~=MV.BUTTERFLY then m.actionState,m.actionTimer=MV.BUTTERFLY,0 end
return"butterfly"
elseif bZ==MV.BUTTERFLY then
m.actionState,m.actionTimer=MV.SKATE,0
end
if aq and not S.xWas then
S.xWas=true
m.actionState,m.actionTimer=MV.POKE,0
if now-S.pokeAt>F.pokeFrames then
S.pokeAt=now
HK.poke(m)
end
return"poke"
end
S.xWas=aq
if a_ then S.hop=true return"hop"end
return nil
end
S.xWas=aq and true or false
if bZ==MV.BUTTERFLY or bZ==MV.DIVE then m.actionState,m.actionTimer=MV.SKATE,0 end
if a0 and S.bAt==nil then
S.bAt=now
if aa then m.actionState,m.actionTimer=MV.WIND,0 end
return"down"
end
if not a0 and S.bAt~=nil then
local co=now-S.bAt
S.bAt=nil
if aa then
if co<=F.tap then
m.actionState,m.actionTimer=MV.WRIST,0
HK.shoot(m,nil)
S.meterShow=nil
return"wrist"
end
local bi=OF.util.clamp((co-F.tap)/F.slapFull,0,1)
m.actionState,m.actionTimer=MV.SLAP,0
HK.shoot(m,bi)
S.meterShow={v=bi,at=now,word="SLAP SHOT"}
return"slap"
end
m.actionState,m.actionTimer=MV.POKE,0
if now-S.pokeAt>F.pokeFrames then
S.pokeAt=now
HK.poke(m)
end
return"poke"
end
local checks=OF.gamemodes.option_now("checks")~="off"
if checks and aq and S.xAt==nil and not aa and S.bAt==nil then
S.xAt=now
m.actionState,m.actionTimer=MV.CHARGE,0
return"charge"
end
if S.xAt~=nil and not aq then
local cp=now-S.xAt
S.xAt=nil
if now-S.checkAt>F.checkWait then
S.checkAt=now
S.lunge={at=now,power=cp>=F.checkFull and 2 or 1,done=false}
m.actionState,m.actionTimer=MV.LUNGE,0
S.meterShow={v=OF.util.clamp(cp/F.checkFull,0,1),at=now,word="CHECK"}
return"check"
end
m.actionState,m.actionTimer=MV.SKATE,0
return nil
end
if S.xAt~=nil and aa then
S.xAt=nil
m.actionState,m.actionTimer=MV.SKATE,0
end
if bZ==MV.WIND and not aa then
m.actionState,m.actionTimer=MV.SKATE,0
S.bAt=nil
end
if a_ then
if aa then
m.actionState,m.actionTimer=MV.PASS,0
HK.pass(m)
return"pass"
end
S.hop=true
return"hop"
end
return nil
end
function HK.drive_lunge(m)
local L=S.lunge
if L==nil or L.done then return nil end
if G()-L.at>HK.FEEL.lungeFrames+2 then
S.lunge=nil
return nil
end
local bC=HK.check_victim(m)
if bC==nil then return nil end
local eb=gNetworkPlayers[bC]
if eb==nil then return nil end
L.done=true
bg(HK.PACKET_CHECK,{v=eb.globalIndex,k=L.power})
OF.gamemodes.round_sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT or 0)
return bC
end
function mode.before_mario_update(m)
if not aB(m)or m.controller==nil then return end
if OF.util.menu_has_screen()then return end
if OF.util.asks(OF.replay,"hold_mario")and OF.replay.hold_mario(m)then
S.bAt,S.brake=nil,false
return
end
local A,B,Z,e2=A_BUTTON or 0x8000,B_BUTTON or 0x4000,Z_TRIG or 0x2000,X_BUTTON or 0x0040
local a1=m.controller.buttonDown or 0
local bQ,cM,cN=OF.util.has_flag(a1,A),OF.util.has_flag(a1,B),OF.util.has_flag(a1,Z)
local cO=OF.util.has_flag(a1,e2)
local cP=bQ and not S.aWas
S.aWas=bQ
if aw(m)then
HK.press(m,cP,cM,cN,cO)
if OF.util.asks(OF.input,"take")then
OF.input.take(m,B)
OF.input.take(m,Z)
OF.input.take(m,A)
OF.input.take(m,e2)
end
end
end
HK.FORMATION={
goalie={x=2510,z=0},
skaters={
{x=70,z=0},
{x=220,z=560},
{x=900,z=-420},
{x=220,z=-560},
{x=900,z=420},
},
rowX={1350,1750,2100},rowZ={-780,-260,260,780},
}
function HK.side_order(side)
local ec=HK.goalie_gi(side)
local out,a2={},false
for _,dn in ipairs(HK.members(side))do
local dp=gNetworkPlayers[dn]
if dp~=nil then
if dp.globalIndex==ec then a2=true else out[#out+1]=dp.globalIndex end
end
end
table.sort(out)
if a2 then table.insert(out,1,ec)end
return out,a2
end
function HK.formation_spot(side,place,aC)
local F=HK.FORMATION
local g=HK.home_sign(side)
local cQ,cR,bj
if aC and place==1 then
cQ,cR,bj=F.goalie.x,F.goalie.z,true
else
local k=place-(aC and 1 or 0)
local sk=F.skaters[k]
if sk~=nil then
cQ,cR=sk.x,sk.z
else
local r=k-#F.skaters-1
local row=math.min(#F.rowX,r//#F.rowZ+1)
cQ,cR=F.rowX[row],F.rowZ[r%#F.rowZ+1]
end
end
return{x=g*cQ,z=g*cR,yaw=g>0 and 0xC000 or 0x4000,goalie=bj==true}
end
function HK.spot_for(side)
local o=HK.origin()
local order,cS=HK.side_order(side)
local eU,place=U(),nil
for i,g in ipairs(order)do if g==eU then place=i end end
place=place or(#order+1)
local cT=HK.formation_spot(side,place,cS)
return{x=o.x+cT.x,y=o.y,z=o.z+cT.z,yaw=cT.yaw,goalie=cT.goalie}
end
local function stand(m,sp)
m.pos.x,m.pos.y,m.pos.z=sp.x,sp.y+10,sp.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=sp.yaw
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=sp.yaw end
set_mario_action(m,HK.ACT_SKATE or ACT_IDLE,0)
end
function HK.place(force)
if S.placed and not force then return false end
local side=J(0)
local m=gMarioStates[0]
if side==nil or m==nil or HK.origin().level==nil then return false end
if OF.util.asks(OF.gamemodes,"in_place_room")and not OF.gamemodes.in_place_room(HK.origin())then
return false
end
S.placed=true
S.bAt,S.lunge=nil,nil
stand(m,HK.spot_for(side))
return true
end
function mode.scenery()
local aF=OF.gamemodes.state()
if aF~=OF.gamemodes.ACTIVE and aF~=OF.gamemodes.COUNTDOWN then return end
local now=G()
HK.hear()
if aF==OF.gamemodes.COUNTDOWN then
HK.place()
end
if aF==OF.gamemodes.ACTIVE then
if HK.authority()then
if H.score==nil then H.score=HK.unpack_score(gGlobalSyncTable[HK.KEY_SCORE])or HK.new_score()end
HK.host_frame(now)
elseif S.st==HK.ST.FREE or S.st==HK.ST.DEAD then
if S.st==HK.ST.DEAD and S.inNet==nil then
local p=HK.puck()
S.inNet=(p.x>HK.origin().x)and 1 or-1
elseif S.st~=HK.ST.DEAD then
S.inNet=nil
end
HK.puck_step(HK.puck())
end
end
HK.draw(now)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local side=J(0)
if side==nil or HK.origin().level==nil then return end
local m=gMarioStates[0]
if m==nil then return end
local now=G()
if not S.placed then HK.place()end
if not S.placedLive and HK.place(true)then S.placedLive=true end
local bR=HK.is_goalie(0)
if S.wasGoalie~=nil and bR~=S.wasGoalie then HK.place(true)end
S.wasGoalie=bR
if S.st==HK.ST.FREE and not HK.mine()and now>=S.lock and now-S.askAt>5 then
local p=HK.puck()
local eV,eW=HK.blade_point(m)
local dx,dz=p.x-eV,p.z-eW
local bS=HK.FEEL.reach+HK.PUCK.r
local ed=math.sqrt((p.vx-(m.vel.x or 0))^2+(p.vz-(m.vel.z or 0))^2)
local bD=S.sh==U()and S.kind~=HK.KIND.NONE and now<S.lock+10
if dx*dx+dz*dz<=bS*bS and p.y<m.pos.y+100 and ed<HK.FEEL.catchSpeed
and not bD then
S.askAt=now
bg(HK.PACKET_GRAB,{})
end
end
if S.lunge~=nil then HK.drive_lunge(m)end
HK.hear_goal()
HK.hear_hit(m)
end
function HK.hear_goal()
local sc=HK.score()
if S.heardGoal==nil then
S.heardGoal,S.heardCall=sc.goals,sc.call
return nil
end
if sc.call~=S.heardCall then
S.heardCall=sc.call
local kind=sc.call%100
if kind==1 then OF.gamemodes.round_sound(SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT or 0)end
if kind==2 then OF.gamemodes.round_sound(SOUND_GENERAL_METAL_POUND or SOUND_ACTION_METAL_BONK or 0)end
end
if S.placedFor~=sc.goals and sc.goals>0 then
local at=(sc.resumeAt or 0)/10-HK.FEEL.faceoff
if OF.gamemodes.since_start()>=at then
S.placedFor=sc.goals
HK.place(true)
end
end
if sc.goals==S.heardGoal then return nil end
S.heardGoal=sc.goals
local me=U()
if sc.lastGi==me and sc.lastGi>=0 then
local row=gPlayerSyncTable[0]
local had=OF.util.asks(OF.util,"row_score")and OF.util.row_score(row)or 0
OF.util.publish_row(0,"ofScore",had+1)
local m=gMarioStates[0]
if m~=nil and OF.act.of(m)==HK.ACT_SKATE then m.actionState,m.actionTimer=HK.MOVE.CHEER,0 end
end
S.lampSign=sc.lastTeam==1 and 1 or-1
S.lampTil=G()+30*4
OF.gamemodes.round_sound(SOUND_GENERAL_RACE_GUN_SHOT or SOUND_MENU_STAR_SOUND or 0)
local cq=N(sc.lastGi)
local dq=cq~=nil and gNetworkPlayers[cq]or nil
if dq~=nil and OF.util.asks(OF.hud,"banner")then
local side=J(0)
local dr=side~=nil and O[side]==sc.lastTeam
local bk=N(sc.assistGi)
local c0=bk~=nil and gNetworkPlayers[bk]or nil
local sub=c0~=nil and OF.lang.fill("@ - from @",dq.name,c0.name)or dq.name
OF.hud.banner("call",OF.lang.t("GOAL"),sub,{quiet=not dr})
end
HK.goal_cam(sc)
return true
end
function HK.goal_cam(eX)
local e3=OF.replay
if not OF.util.asks(e3,"start_point")then return false end
local bl=(eX.resumeAt or 0)/10
return e3.start_point(mode.replayDecider(),"hkPuck",nil,bl-HK.FEEL.faceoff,bl)==true
end
function mode.replayDecider()
local eY=HK.score()
local cr=N(eY.lastGi)
if cr~=nil then return cr end
return nil
end
function mode.winnerShot()
return mode.replayDecider()
end
function HK.hear_hit(m)
local bn=HK.score()
if S.heardHit==nil then
S.heardHit=bn.hit
return nil
end
if bn.hit==S.heardHit then return nil end
S.heardHit=bn.hit
if bn.victim~=U()or HK.ACT_HIT==nil then return nil end
local F=HK.FEEL
local k=0.6+0.4*(bn.hitPow or 1)
set_mario_action(m,HK.ACT_HIT,0)
m.vel.x=(bn.hitX or 0)/100*F.hitPush*k
m.vel.z=(bn.hitZ or 0)/100*F.hitPush*k
m.vel.y=F.hitUp*(0.7+0.3*(bn.hitPow or 1)/2)
m.forwardVel=0
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_SMALL_DAMAGE or 0)
OF.gamemodes.round_sound(SOUND_MARIO_ATTACKED or SOUND_ACTION_HIT or 0)
return true
end
local aK={}
function HK.model(name)
local ax=aK[name]
if ax==nil then
ax=false
local geo=HK.GEO[name]
if geo~=nil and OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then ax=id end
end
aK[name]=ax
end
return ax~=false and ax or nil
end
function HK.heel_solve(cs,bE,ct,f,floor,len,lie,ee)
local hx,hz=f[1],f[3]
local dt=math.sqrt(hx*hx+hz*hz)
if dt<0.05 then return cs,bE,ct,f end
hx,hz=hx/dt,hz/dt
local a3=bE-floor
if ee then
local th=math.rad(lie)
local s=a3/math.sin(th)
local g={hx*math.cos(th),-math.sin(th),hz*math.cos(th)}
if a3<=1 then
g={hx,0,hz}
s=0
end
local ox,oy,oz=cs+g[1]*(s-len),bE+g[2]*(s-len),ct+g[3]*(s-len)
if s>len then
local k=OF.util.clamp(a3/len,-1,1)
local c=math.sqrt(math.max(0,1-k*k))
return cs,bE,ct,{hx*c,-k,hz*c}
end
return ox,oy,oz,g
end
local du=bE+f[2]*len
if du>=floor then return cs,bE,ct,f end
local k=OF.util.clamp(a3/len,-1,1)
local c=math.sqrt(math.max(0,1-k*k))
return cs,bE,ct,{hx*c,-k,hz*c}
end
HK.LIE_OF={[2]=0.4}
function HK.place_stick(m,token,ae)
ae=ae or{}
local dv=OF.throws
local A=OF.anim
local name=A~=nil and A.wornBy~=nil and A.wornBy[m.playerIndex or 0]or nil
local row=name~=nil and A.CLIPS~=nil and A.CLIPS[name]or nil
local lx,ly,lz,dw,ry,dA
if row~=nil and row.fists~=nil and dv~=nil and OF.util.asks(dv,"hand_world")then
local eZ=m.character~=nil and tonumber(m.character.type)or 0
local list=row.fists[(eZ or 0)+1]
if list==nil or list[1]==nil then
for _,l in ipairs(row.fists)do
if l[1]~=nil then list=l break end
end
end
local cu=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
local f=cu~=nil and((tonumber(cu.animFrame)or 0)+1)or 0
if f<0 then f=0 end
local h=list~=nil and(list[f+1]or list[1])or nil
if h~=nil then
dw,ry,dA=dv.hand_world(m,{h[1],h[2],h[3]})
lx,ly,lz=dv.hand_world(m,{h[4],h[5],h[6]})
end
end
local yaw=m.faceAngle.y or 0
local fx,fz=sins(yaw),coss(yaw)
if lx==nil then
lx,ly,lz=m.pos.x+fz*14+fx*20,m.pos.y+62,m.pos.z-fx*14+fz*20
dw,ry,dA=m.pos.x-fz*16+fx*46,m.pos.y+38,m.pos.z+fx*16+fz*46
end
local dx,dy,dz=dw-lx,ry-ly,dA-lz
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<1 then dx,dy,dz,d=fx,-1,fz,math.sqrt(2)end
local f={dx/d,dy/d,dz/d}
local floor=ae.floor
if floor==nil then
local o=HK.origin()
floor=o~=R and o.y or(m.floorHeight or m.pos.y)
end
local lie=ae.lie or HK.STICK.lie
if ae.pin==true then
local e_=m.character~=nil and tonumber(m.character.type)or 0
lie=lie*(HK.LIE_OF[e_ or 0]or 1)
end
lx,ly,lz,f=HK.heel_solve(lx,ly,lz,f,floor+(ae.lift or 0.5),ae.len or HK.STICK.len,
lie,ae.pin==true)
local bF,bG=f[1],f[3]
local hl=math.sqrt(bF*bF+bG*bG)
if hl<0.2 then bF,bG,hl=fx,fz,1 end
bF,bG=bF/hl,bG/hl
local cv=bF*f[1]+bG*f[3]
local u={bF-cv*f[1],-cv*f[2],bG-cv*f[3]}
local ul=math.sqrt(u[1]*u[1]+u[2]*u[2]+u[3]*u[3])
if ul<0.01 then u={0,1,0}else u={u[1]/ul,u[2]/ul,u[3]/ul}end
local a4,bH,bI=0,yaw,0
if dv~=nil and OF.util.asks(dv,"turn_of")then a4,bH,bI=dv.turn_of(f,u)end
token.oPosX,token.oPosY,token.oPosZ=lx,ly,lz
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=a4,bH,bI
local aL=token.header~=nil and token.header.gfx or nil
if aL~=nil then
aL.angle.x,aL.angle.y,aL.angle.z=a4,bH,bI
aL.pos.x,aL.pos.y,aL.pos.z=lx,ly,lz
end
HK.lastHeel={x=lx+f[1]*(ae.len or HK.STICK.len),y=ly+f[2]*(ae.len or HK.STICK.len),
z=lz+f[3]*(ae.len or HK.STICK.len),floor=floor}
return true
end
function HK.draw_sticks()
local cw={}
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local m=gMarioStates[i]
local side=J(i)
local name="hkStick"..tostring(entry.np~=nil and entry.np.globalIndex or i)
local ef=entry.np or gNetworkPlayers[i]
local here=OF.gamemodes.in_place_room(HK.origin(),i)
and(i==0 or(ef~=nil and ef.currAreaSyncValid))
if m~=nil and side~=nil and here and m.marioObj~=nil and HK.on_ice(m.pos.x,m.pos.z,-200)
and(am(m)~=0)then
local model=HK.model(side=="blue"and"stickBlue"or"stickRed")
local t=model~=nil and OF.gamemodes.show_token(name,model,{x=m.pos.x,y=m.pos.y,z=m.pos.z})
or nil
if t~=nil then
local mv=OF.act.of(m)==HK.ACT_SKATE and(m.actionState or 0)or-1
local eg=mv==HK.MOVE.SKATE or mv==HK.MOVE.STOP or mv==HK.MOVE.CHARGE
or mv==HK.MOVE.GOALIE
HK.place_stick(m,t,{pin=eg})
cw[name]=true
end
end
end
for k=0,15 do
local name="hkStick"..tostring(k)
if not cw[name]then OF.gamemodes.hide_token(name)end
end
end
HK.SKATE={lift=9,drop=21}
HK.footSeen={}
local aG,aH={x=0,y=0,z=0},{x=0,y=0,z=0}
function HK.feet_of(m)
local bT=m.marioObj~=nil and m.marioObj.header.gfx or nil
local LF,RF=MARIO_ANIM_PART_LEFT_FOOT,MARIO_ANIM_PART_RIGHT_FOOT
if bT==nil or type(get_mario_anim_part_pos)~="function"or LF==nil or RF==nil then return nil end
local i=m.playerIndex or 0
local px,py,pz=bT.pos.x,bT.pos.y,bT.pos.z
local ag=HK.footSeen[i]
local ok=ag~=nil and get_mario_anim_part_pos(m,LF,aG)and get_mario_anim_part_pos(m,RF,aH)
local out=nil
if ok then
local dx,dy,dz=px-ag[1],py-ag[2],pz-ag[3]
out={aG.x+dx,aG.y+dy,aG.z+dz,aH.x+dx,aH.y+dy,aH.z+dz}
local c1=200*200
if(out[1]-px)^2+(out[2]-py)^2+(out[3]-pz)^2>c1
or(out[4]-px)^2+(out[5]-py)^2+(out[6]-pz)^2>c1 then
out=nil
end
end
ag=ag or{}
ag[1],ag[2],ag[3]=px,py,pz
HK.footSeen[i]=ag
return out
end
function HK.draw_skates()
local cy={}
local model=HK.model("skate")
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local m=gMarioStates[i]
local e0=entry.np~=nil and entry.np.globalIndex or i
local eh=entry.np or gNetworkPlayers[i]
local here=OF.gamemodes.in_place_room(HK.origin(),i)and(i==0 or(eh~=nil and eh.currAreaSyncValid))
if model~=nil and m~=nil and here and J(i)~=nil and m.marioObj~=nil
and HK.on_ice(m.pos.x,m.pos.z,-200)and(OF.util.optional("is_player_active",true,m)~=0)then
local f=HK.feet_of(m)
if f~=nil then
local yaw=m.marioObj.header.gfx.angle.y or m.faceAngle.y or 0
HK.paint_shoes(entry.np,true)
for k,tag in ipairs({"hkSkateL","hkSkateR"})do
local name=tag..tostring(e0)
local o=(k-1)*3
local t=OF.gamemodes.show_token(name,model,{x=f[o+1],y=f[o+2],z=f[o+3]})
if t~=nil then
t.oPosX,t.oPosY,t.oPosZ=f[o+1],f[o+2],f[o+3]
t.oFaceAngleYaw,t.oFaceAnglePitch,t.oFaceAngleRoll=yaw,0,0
local aO=t.header.gfx
aO.pos.x,aO.pos.y,aO.pos.z=f[o+1],f[o+2],f[o+3]
aO.angle.x,aO.angle.y,aO.angle.z=0,yaw,0
cy[name]=true
end
end
end
end
end
for k=0,15 do
for _,tag in ipairs({"hkSkateL","hkSkateR"})do
if not cy[tag..tostring(k)]then OF.gamemodes.hide_token(tag..tostring(k))end
end
end
end
HK.shoesWas={}
function HK.paint_shoes(np,on)
if np==nil or SHOES==nil or type(network_player_set_override_palette_color)~="function"then return end
local cA=np.globalIndex
if on and HK.shoesWas[cA]==nil then
local function dB(k)return OF.util.optional("network_player_get_override_palette_color_channel",nil,np,SHOES,k)end
local r,g,b=dB(0),dB(1),dB(2)
HK.shoesWas[cA]=(r~=nil and g~=nil and b~=nil)and{r=r,g=g,b=b}or false
network_player_set_override_palette_color(np,SHOES,{r=24,g=24,b=28})
elseif not on and HK.shoesWas[cA]~=nil then
local was=HK.shoesWas[cA]
if was then network_player_set_override_palette_color(np,SHOES,was)end
HK.shoesWas[cA]=nil
end
end
function HK.skates_off()
HK.footSeen={}
for ei,_ in pairs(HK.shoesWas)do
local ej=gNetworkPlayers[OF.util.local_from_global(ei)or-1]
if ej~=nil then HK.paint_shoes(ej,false)else HK.shoesWas[ei]=nil end
end
end
function HK.draw(now)
if S.p==nil then
OF.gamemodes.hide_token("hkPuck")
return
end
local p,at=S.p,S.at
local k=0.65
if S.st==HK.ST.HELD then
local cB=N(S.c)
local m=cB~=nil and gMarioStates[cB]or nil
if m~=nil then
p.x,p.y,p.z=HK.carry_point(m,now)
k=1
end
end
at.x,at.y,at.z=at.x+(p.x-at.x)*k,at.y+(p.y-at.y)*k,at.z+(p.z-at.z)*k
local model=HK.model("puck")
if model~=nil then
local t=OF.gamemodes.show_token("hkPuck",model,{x=at.x,y=at.y,z=at.z})
if t~=nil then
t.oFaceAngleYaw=math.floor(p.spin or 0)%65536
t.oFaceAnglePitch,t.oFaceAngleRoll=0,0
end
end
HK.draw_sticks()
HK.draw_skates()
local cC=HK.model("lamp")
if cC~=nil and S.lampTil~=nil and now<S.lampTil and math.floor(now/6)%2==0 then
local o=HK.origin()
OF.gamemodes.show_token("hkLamp",cC,{x=o.x+S.lampSign*(HK.RINK.halfX+40),y=o.y+HK.RINK.glass+50,
z=o.z})
else
OF.gamemodes.hide_token("hkLamp")
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local red,blue=HK.points()
local target=OF.gamemodes.target_for(mode.key)or 5
if red>=target or blue>=target then
OF.gamemodes.room_finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
end
function mode.overtime()
local red,blue=HK.points()
return red==blue
end
function mode.still_winnable()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
function mode.on_timeout()
local red,blue=HK.points()
if red==blue then
OF.gamemodes.finish("Time - a draw at @ each.",nil,red)
return
end
OF.gamemodes.finish(OF.teams.result_text(red,blue),
OF.gamemodes.team_winner(OF.teams.find(red>blue and"red"or"blue")))
end
function mode.terms()
local target=OF.gamemodes.target_for and OF.gamemodes.target_for(mode.key)or 5
local b_=OF.gamemodes.option_showing(mode.key,"goalies")
return OF.lang.fill("first to @ goals, @",tostring(target),
b_=="none"and"empty nets"or"players in goal")
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)
local red,blue=HK.points()
return key=="red"and red or blue
end,OF.gamemodes.target_for(mode.key))
end
mode.target_now=function()return OF.gamemodes.target_for(mode.key)end
function mode.standing(a5)
if not OF.util.can_play(a5)then return"AWAY"end
return nil
end
function HK.leaves(cU,why)
local _=why
if not HK.authority()then return false end
HK.host_goalies()
return true
end
function mode.end_stat(key,a6)
if key~="Goals"then return nil end
return OF.util.row_score(gPlayerSyncTable[a6])
end
function mode.pauseControls()
if HK.keeping(0)then
return{
{"move","Skate - you may leave the crease"},
{"attack","Hold: butterfly - with the puck: shoot"},
{"jump","With the stick to a side: dive - with the puck: pass"},
{"sprint","Poke check"},
{"camera","Camera"},
}
end
return{
{"move","Skate - let go to glide"},
{"jump","With the puck: pass to the ring - without it: hop"},
{"attack","With the puck: shoot, hold for a slap shot - without it: poke check"},
{"sprint","Hold: charge a body check, let go to throw it"},
{"crouch","Hockey stop"},
{"camera","Camera"},
}
end
function mode.targets(cD)
local _=cD
if S.p==nil then return nil end
if S.st==HK.ST.HELD then
local a7=N(S.c)
if a7==0 then return nil end
if a7~=nil and OF.util.asks(OF.ball,"carrier_target")then
return{OF.ball.carrier_target("hkcarrier",a7,J(a7))}
end
end
return{{id="puck",pos={x=S.at.x,y=S.at.y,z=S.at.z},label="Puck",
tone="target",priority=80,compass="offscreen"}}
end
HK.METER={w=160,h=8,y=0.86}
function HK.draw_meter()
local bU=OF.hud
if bU==nil or not OF.util.asks(bU,"labelled_bar")then return end
local now=G()
local v,after,word=nil,nil,nil
local m=gMarioStates[0]
if S.bAt~=nil and m~=nil and m.actionState==HK.MOVE.WIND then
v,word=OF.util.clamp((now-S.bAt-HK.FEEL.tap)/HK.FEEL.slapFull,0,1),"SLAP SHOT"
elseif S.xAt~=nil and m~=nil and m.actionState==HK.MOVE.CHARGE then
v,word=OF.util.clamp((now-S.xAt)/HK.FEEL.checkFull,0,1),"CHECK"
elseif S.meterShow~=nil and now-S.meterShow.at<20 then
v,after,word=S.meterShow.v,now-S.meterShow.at,S.meterShow.word or"SLAP SHOT"
end
if v==nil then return end
local sw,sh=bU.screen()
local M=HK.METER
local x,y=math.floor(sw*0.5-M.w*0.5),math.floor(sh*M.y)
local cV=after~=nil and math.floor(255*(1-after/20))or 255
bU.labelled_bar(x,y,M.w,v,v>=1 and"accent"or"target",OF.lang.t(word),{h=M.h,alpha=cV,
figure=string.format("%.0f%%",math.floor(v*100+0.5))})
end
function HK.draw_prompts()
local aP=OF.hud
local m=gMarioStates[0]
if aP==nil or m==nil or not OF.util.asks(aP,"prompt")or J(0)==nil then return end
if OF.act.of(m)~=HK.ACT_SKATE then return end
local ay=HK.mine()
if HK.keeping(0)and not ay then
aP.prompt("attack",OF.lang.t("Hold: butterfly - A + stick: dive"))
elseif ay then
aP.prompt("attack",OF.lang.t("Shoot - hold for a slap shot"))
else
local az=S.st==HK.ST.HELD and N(S.c)or nil
local dC=az~=nil and gMarioStates[az]or nil
local near=dC~=nil and J(az)~=J(0)
and(dC.pos.x-m.pos.x)^2+(dC.pos.z-m.pos.z)^2<(HK.FEEL.pokeReach+120)^2
if near then
aP.prompt("attack",OF.lang.t("Poke check"))
elseif OF.gamemodes.option_now("checks")~="off"and S.st==HK.ST.HELD then
aP.prompt("sprint",OF.lang.t("Hold: body check"))
end
end
local eq=OF.util
if not eq.asks(eq,"zone_ring")then return end
if ay and OF.util.asks(HK,"pass_target")then
local t=HK.pass_target(m)
if t~=nil then eq.zone_ring({x=t.pos.x,y=t.pos.y+2,z=t.pos.z},46,24,3,255,222,90,220)end
end
for _,side in ipairs({"red","blue"})do
local a8=N(HK.goalie_gi(side))
local g=a8~=nil and gMarioStates[a8]or nil
if g~=nil and J(a8)==side and OF.gamemodes.in_place_room(HK.origin(),a8)then
local c=side=="red"and{255,75,62}or{60,120,255}
eq.zone_ring({x=g.pos.x,y=g.pos.y+2,z=g.pos.z},62,28,3,c[1],c[2],c[3],170)
end
end
end
HK.FRAME_WIDTH=5
function HK.draw_goal_frames(now)
local o=HK.origin()
if o==R or not OF.util.round_screen()then return 0 end
local H_,ek=OF.hud,HK.GOAL
local cW=0.78+0.22*math.sin((now or 0)*0.12)
local L=OF.util.world_line
local m=gMarioStates[0]
local drawn=0
for _,side in ipairs({"red","blue"})do
local cE=HK.home_sign(side)
local r,g,b=255,75,62
if H_~=nil and OF.util.asks(H_,"colour")then r,g,b=H_.colour(side)end
local x=o.x+cE*ek.x
local back=x+cE*ek.depth
local y0,y1=o.y+4,o.y+ek.h
local z0,z1=o.z-ek.half,o.z+ek.half
local near=m~=nil and math.abs(m.pos.x-x)<3500 and 1 or 0.7
local a=math.floor(235*cW*near)
local w=HK.FRAME_WIDTH
L({x=x,y=y0,z=z0},{x=x,y=y1,z=z0},w,r,g,b,a)
L({x=x,y=y0,z=z1},{x=x,y=y1,z=z1},w,r,g,b,a)
L({x=x,y=y1,z=z0},{x=x,y=y1,z=z1},w,r,g,b,a)
L({x=x,y=y0,z=z0},{x=x,y=y0,z=z1},w,r,g,b,a)
L({x=x,y=y1,z=z0},{x=back,y=y0,z=z0},w-2,r,g,b,math.floor(a*0.6))
L({x=x,y=y1,z=z1},{x=back,y=y0,z=z1},w-2,r,g,b,math.floor(a*0.6))
L({x=back,y=y0,z=z0},{x=back,y=y0,z=z1},w-2,r,g,b,math.floor(a*0.6))
drawn=drawn+1
end
return drawn
end
function mode.hud()
HK.draw_goal_frames(OF.util.optional("get_global_timer",0))
local side=J(0)
HK.draw_meter()
HK.draw_prompts()
if side==nil or not OF.util.asks(OF.hud,"state_line")then return end
if HK.keeping(0)then
OF.hud.state_line("puck",OF.lang.t("You are in goal - stop the puck"),{prio=60,tone="accent"})
end
end
function mode.cleanup()
for _,name in ipairs({"hkPuck","hkLamp"})do OF.gamemodes.hide_token(name)end
for k=0,15 do
OF.gamemodes.hide_token("hkStick"..tostring(k))
OF.gamemodes.hide_token("hkSkateL"..tostring(k))
OF.gamemodes.hide_token("hkSkateR"..tostring(k))
end
HK.skates_off()
S.p,S.origin,S.text,S.scoreText,S.score,S.mine=nil,nil,nil,nil,nil,nil
S.placed,S.bAt,S.lunge,S.meterShow,S.inNet,S.lampTil=nil,nil,nil,nil,nil,nil
S.st,S.c,S.tm,S.kind,S.sh=HK.ST.FREE,-1,0,0,-1
S.xAt,S.xWas=nil,false
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and(OF.act.of(m)==HK.ACT_SKATE or OF.act.of(m)==HK.ACT_HIT)then set_mario_action(m,ACT_IDLE,0)end
if OF.util.is_host()then
OF.util.publish("ofM_HkPuck",nil)
OF.util.publish("ofM_HkScore",nil)
end
H.score=nil
H.faceoffWaiting,H.lastPasser,H.idle,H.rotate=nil,nil,0,{}
return true
end
function mode.death_place(from)
return OF.gamemodes.side_death_place(from,mode)
end
mode.seat={
score="none",
take=function(a9)
local g=OF.gamemodes.global_of(a9)
if g~=nil and H.checkAt~=nil then H.checkAt[g]=nil end
return nil
end,
}
local function aD()
local h={}
for k,v in pairs(H)do
if k~="sent"and k~="lastText"then h[k]=v end
end
return{h=h,puck=HK.pack()}
end
local function bo(dD)
OF.gamemodes.hand_refill(H,type(dD.h)=="table"and dD.h or{},{sent=true,lastText=true})
if type(H.checkAt)~="table"then H.checkAt={}end
if type(H.rotate)~="table"then H.rotate={}end
local T={p=ao()}
if HK.unpack(dD.puck,T)then
local p=HK.puck()
S.seq,S.st,S.c,S.tm,S.kind,S.sh,S.serial=T.seq,T.st,T.c,T.tm,T.kind,
T.sh,T.serial
p.x,p.y,p.z,p.vx,p.vy,p.vz=T.p.x,T.p.y,T.p.z,T.p.vx,T.p.vy,T.p.vz
end
S.mine,H.dirty,H.lastText=nil,true,nil
end
mode.leadPin={
hand=true,
backup=300,
keys=function()return{HK.KEY_PUCK,HK.KEY_SCORE}end,
save=aD,
load=bo,
start=aD,
adopt=function()
H.score=HK.unpack_score(gGlobalSyncTable[HK.KEY_SCORE])or HK.new_score()
H.checkAt,H.rotate=H.checkAt or{},H.rotate or{}
H.dirty,H.lastText=true,nil
end,
handed=function(tag,f)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local g=tonumber(f.g)
if g==nil then return end
if tag==HK.PACKET_GRAB then HK.host_grab(g)
elseif tag==HK.PACKET_POKE then HK.host_poke(g)
elseif tag==HK.PACKET_CHECK then HK.host_check(g,tonumber(f.v),tonumber(f.k))
elseif tag==HK.PACKET_SHOT then
local k,x,y,z=tonumber(f.k),tonumber(f.x),tonumber(f.y),tonumber(f.z)
local el,eo,ep=tonumber(f.vx),tonumber(f.vy),tonumber(f.vz)
if k and x and y and z and el and eo and ep then HK.host_shot(g,k,x,y,z,el,eo,ep)end
end
end,
}
OF.gamemodes.register(mode)
