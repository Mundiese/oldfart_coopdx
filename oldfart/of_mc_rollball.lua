OF=OF or{}
OF.rollball=OF.rollball or{}
local G=OF.rollball
local J=OF.machines
local floor,aP,min,ay,aq,ai,av,ag=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.rad
G.DIM={halfW=60,front=350,back=-350,laneY=40,humpZ0=-110,humpZ1=-150,humpY=50,boardZ=-158,boardY=50,boardA=38,boardL=130,boardHalf=54,ringS=58,r10=44,r20=32,r30=21,r40=10,s50=106,r50=8,x100=42,s100=112,r100=7,ballR=7}
local D=G.DIM
G.BALLS=9
G.V0,G.V1=200,450
G.DECEL=40
G.HOP=50
G.G=980
G.SWING=42
G.AIM_SPEED=2.2
G.START_Z=D.front-40
G.PAY={{700,10},{600,9},{540,8},{480,7},{420,6},{360,5},{300,4},{240,3},{180,2},{100,1}}G.SECS_LEAST=12
G.SOUNDS={roll={file="sound/of_cm_roll.ogg",gain=0.8,fallback="SOUND_ACTION_METAL_STEP"},hop={file="sound/of_cm_hop.ogg",gain=0.9,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},cup={file="sound/of_cm_cup.ogg",gain=0.9,fallback="SOUND_GENERAL_BOX_LANDING"},big={file="sound/of_cm_bigcup.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},gutter={file="sound/of_cm_gutter.ogg",gain=0.7,fallback="SOUND_MENU_CAMERA_BUZZ"},over={file="sound/of_cm_over.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"roll","hop","cup","big","gutter","over"}
local aj,ak=ai(ag(D.boardA)),av(ag(D.boardA))
function G.score_at(x,s)if s>D.boardL then s=D.boardL-10 end
if(aq(x)-D.x100)^2+(s-D.s100)^2<D.r100*D.r100 then return 100 end
if x*x+(s-D.s50)^2<D.r50*D.r50 then return 50 end
local r=ay(x*x+(s-D.ringS)^2)if r<D.r40 then return 40 end
if r<D.r30 then return 30 end
if r<D.r20 then return 20 end
if r<D.r10 then return 10 end
if s>D.ringS and aq(x)<D.r10 then return 10 end
return 0
end
local function R()return{balls=0,score=0,last=nil,lastAt=-100,phase="aim",x=0,y=D.laneY+D.ballR,z=G.START_Z,vx=0,vy=0,vz=0,power=0,swing=0,rest=0,heard={},frames=0,over=false}end
G.new_game=R
local function U(aS,name)aS.heard[name]=true end
function G.step(P)
local dt=1/120
for _=1,4 do
if P.phase=="roll"then
local v=-P.vz
v=v-G.DECEL*dt
if v<=0 then
P.phase,P.vz="score",0
P.result,P.rest=0,20
U(P,"gutter")return
end
P.vz=-v
P.z=P.z+P.vz*dt
P.y=D.laneY+D.ballR
if P.z<=D.humpZ0 then
local t=min(1,(D.humpZ0-P.z)/(D.humpZ0-D.humpZ1))P.y=D.laneY+D.ballR+(D.humpY-D.laneY)*ai(t*math.pi/2)if P.z<=D.humpZ1 then
P.phase="fly"P.vy=v*ai(ag(G.HOP))P.vz=-v*av(ag(G.HOP))U(P,"hop")end
end
elseif P.phase=="fly"then
P.vy=P.vy-G.G*dt
P.z,P.y=P.z+P.vz*dt,P.y+P.vy*dt
local rz,ry=P.z-D.boardZ,P.y-D.boardY
local s=-rz*ak+ry*aj
local h=rz*aj+ry*ak-D.ballR
if(h<=0 and s>=-D.ballR)or s>D.boardL+6 or P.y<D.laneY-20 then
local sc=s<0 and 0 or G.score_at(P.x,s)if P.y<D.laneY-20 then sc=0 end
P.phase,P.result,P.rest="score",sc,24
P.landS=s
U(P,sc>=40 and"big"or(sc>0 and"cup"or"gutter"))return
end
end
end
end
function G.frame(N,aw)N.frames=N.frames+1
if N.over then return end
local am=OF.util.has_flag(aw.down,A_BUTTON or 0x8000)if N.phase=="aim"or N.phase=="charge"then
local room=D.halfW-D.ballR-4
N.x=J.clamp(N.x+aw.stickX/64*G.AIM_SPEED,-room,room)N.z,N.y=G.START_Z,D.laneY+D.ballR
if am then
if N.phase=="aim"then N.phase,N.swing="charge",0 end
N.swing=N.swing+1
local k=(N.swing%(G.SWING*2))/G.SWING
N.power=k<=1 and k or 2-k
elseif N.phase=="charge"then
N.phase="roll"N.vz=-(G.V0+G.V1*N.power)N.balls=N.balls+1
N.thrownAt=N.frames
U(N,"roll")end
elseif N.phase=="roll"or N.phase=="fly"then
G.step(N)elseif N.phase=="score"then
N.rest=N.rest-1
if N.rest<=0 then
N.score=N.score+(N.result or 0)N.last,N.lastAt=N.result or 0,N.frames
if N.balls>=G.BALLS then
N.over=true
N.phase="over"U(N,"over")else
N.phase,N.power="aim",0
N.z,N.y=G.START_Z,D.laneY+D.ballR
end
end
end
end
local O={key="rollball",name="Roll Ball",word="Play",body="of_cm_roll_geo",col="of_cm_roll_col",still_at_rest=true,lights={"of_cm_roll_bulbs_a_geo","of_cm_roll_bulbs_b_geo"},seats={{0,D.front+50,180}},labelUp=150,sounds=G.SOUNDS,}G.def=O
local function ab(aT)
local v=OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,aT.heard)or 0
return v
end
function O.start(me)me.G=R()me.sent=0
me.reported=false
J.ask("start",0,0)end
local function report(me)if me.reported or me.G==nil or me.G.balls==0 then return end
me.reported=true
J.ask("end",me.G.score,me.G.balls)end
function O.stop(me)if me.G~=nil and me.G.over then report(me)end
J.stream("-",0,true)end
function O.frame(m,me,ax)
local T=me.G
if T.over and(OF.util.has_flag(ax.pressed,A_BUTTON or 0x8000))then
report(me)me.G,me.reported=R(),false
T=me.G
J.ask("start",0,0)return
end
T.heard={}G.frame(T,ax)for name in pairs(T.heard)do J.sound(me.sp,name,T.x,T.y,T.z)end
if T.over then report(me)end
local moving=T.phase=="roll"or T.phase=="fly"or T.phase=="score"or((T.phase=="aim"or T.phase=="charge")and T.x~=me.sentX)
local f=J.now()if next(T.heard)~=nil or(moving and f%3==0)or f-(me.sent or 0)>15 then
me.sent,me.sentX=f,T.x
local y=T.y
if T.phase=="score"then y=y-(24-(T.rest or 24))*0.8 end
local d=string.format("%s,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f",string.sub(T.phase,1,1),floor(T.x),floor(y),floor(T.z),T.score,T.balls,floor(T.power*100))J.stream(d,ab(T))end
end
local X={}
function O.hear(ah,aJ,from,d,sn,t)if d=="-"then X[ah.n]=nil return end
local ph,x,y,z,score,balls,pw=string.match(d,"^(%a),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+),(%d+)$")if ph==nil then return end
local v=X[ah.n]or{}X[ah.n]=v
if v.ph==nil or ph=="o"or(v.ph=="s"and ph~="s")or(v.ph=="o"and ph~="o")then J.track_drop("rb"..ah.n)end
J.track_put("rb"..ah.n,t,tonumber(x),tonumber(y),tonumber(z),0)v.ph,v.tx,v.ty,v.tz=ph,tonumber(x),tonumber(y),tonumber(z)v.score,v.balls,v.power,v.at=tonumber(score),tonumber(balls),tonumber(pw)/100,J.now()if(sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
OF.cabinet.each_sound(G.SOUND_NAMES,sn,function(name)J.sound(ah,name,v.tx,v.ty,v.tz)end)end
end
function O.parts(az)
local aQ={ball=J.piece("of_cm_roll_ball_geo",az.x,az.y,az.z)}J.hide(aQ.ball)return aQ
end
function O.unparts(aU)J.drop(aU.ball)end
function O.draw(sp,aE,now)if J.gone(aE.ball)then aE.ball=J.piece("of_cm_roll_ball_geo",sp.x,sp.y,sp.z)end
local me=J.me()
local x,y,z,show=nil,nil,nil,false
if me~=nil and me.n==sp.n and me.G~=nil then
local aC=me.G
x,y,z=aC.x,aC.y,aC.z
show=aC.phase~="over"if aC.phase=="score"then
local aA=(24-aC.rest)*0.8
y=y-aA
end
else
local v=X[sp.n]if v~=nil and J.view(sp.n,1)~=nil then
local tx,ty,tz=J.track_at("rb"..sp.n)if tx~=nil then
v.x,v.y,v.z=tx,ty,tz
else
v.x=v.x==nil and v.tx or v.x+(v.tx-v.x)*0.5
v.y=v.y==nil and v.ty or v.y+(v.ty-v.y)*0.5
v.z=v.z==nil and v.tz or v.z+(v.tz-v.z)*0.5
end
x,y,z,show=v.x,v.y,v.z,v.ph~="o"end
end
if show and x~=nil then
J.show(aE.ball)J.place(aE.ball,sp,x,y,z,0,floor((z or 0)*300)%0x10000,0)else
J.hide(aE.ball)end
end
function O.camera(me)
local aF=me.sp
local aG=me.G
local fz=-150
if aG~=nil and(aG.phase=="fly"or aG.phase=="score")then fz=-210 end
local px,py,pz=J.to_world(aF,0,320,D.front+250)
local fx,fy,aH=J.to_world(aF,(aG~=nil and aG.x or 0)*0.3,70,fz)return px,py,pz,fx,fy,aH,0.12
end
function O.pose(m,aV,aK)
local me=J.me()
local aD=(me~=nil and m.playerIndex==0)and me.G or nil
if aD~=nil and aD.thrownAt~=nil and aD.frames-aD.thrownAt<18 then
return CHAR_ANIM_THROW_LIGHT_OBJECT
end
if aD~=nil and aD.phase=="charge"then return CHAR_ANIM_CROUCHING end
return CHAR_ANIM_IDLE_HEAD_CENTER
end
function O.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local ad=me.G
local all,aR=J.best("rollball")
local top=all[1]
local bottom=J.top(H,{label=OF.lang.t("Score"),score=ad.score},{label=top~=nil and top.name or OF.lang.t("Best"),score=top~=nil and top.score or 0},
OF.lang.fill("Ball @ of @",tostring(min(G.BALLS,ad.balls+((ad.phase=="aim"or ad.phase=="charge")and 1 or 0))),tostring(G.BALLS)))
local aa,ae=nil,"ink"if ad.over then
aa,ae=OF.lang.fill("Game over - @ points. A plays again",tostring(ad.score)),"gold"elseif ad.phase=="score"then
local r=ad.result or 0
aa=r>0 and OF.lang.fill("+@",tostring(r))or OF.lang.t("No score")ae=r>=50 and"gold"or(r>0 and"ink"or"mute")elseif ad.last~=nil and ad.frames-ad.lastAt<50 then
aa=ad.last>0 and OF.lang.fill("+@",tostring(ad.last))or OF.lang.t("No score")elseif ad.phase=="aim"then
aa=OF.lang.t("Stick: across the lane - hold A for power")end
J.line(H,sw,bottom+10,aa,ae=="gold"and"gold"or"accent",ae)if(ad.phase=="charge"or ad.phase=="aim")and OF.util.asks(H,"labelled_bar")then
H.labelled_bar(floor(sw/2-110),floor(sh*0.80),220,ad.power,ad.power>0.85 and"warn"or"accent",
OF.lang.t("Power"),{h=8,figure=string.format("%.0f%%",floor(ad.power*100+0.5))})end
J.best_board(H,sw,sh,"rollball",OF.lang.t("Roll Ball best"))J.card(H,sw,sh,OF.lang.t("Coins for a game"),{{OF.lang.t("100 points: 1 coin")},{OF.lang.t("300 points: 4 coins")},{OF.lang.t("540 points: 8 coins")},{OF.lang.t("700 points: 10 coins")},{OF.lang.t("Arcade coins: 50 a day at most"),"mute"}})H.hints({{"move",OF.lang.t("Aim")},{"jump",OF.lang.t("Hold, let go")},{"use",OF.lang.t("Step off")}})end
function O.watch(aL,ao)
local li=ao[1]
local v=X[aL.n]if li==nil or v==nil then return end
local H,aM,aN=J.hud_begin()if H==nil then return end
local np=gNetworkPlayers[li]J.watch_plate(H,aM,aN,np~=nil and np.name or"?",
OF.lang.fill("@ points, ball @",tostring(v.score or 0),tostring(v.balls or 0)))end
local Hs={started={}}G.Hs=Hs
function O.host_ask(g,aI,n,aO,al,a,b)if al=="start"then
Hs.started[g]=J.now()return true
end
if al~="end"then return false end
local at=Hs.started[g]Hs.started[g]=nil
local score,balls=floor(a),floor(b)if at==nil or balls~=G.BALLS then return false end
if score<0 or score%10~=0 or score>balls*100 then return false end
if J.now()-at<G.SECS_LEAST*30 then return false end
local coins=0
for _,step in ipairs(G.PAY)do
if score>=step[1]then coins=step[2]break end
end
local ap=J.pay(aI,coins)if score>0 then J.best_submit("rollball",aI,score)end
J.tell(g,n,"paid",ap,score)return true
end
function O.tell(n,aB,a,b)
local me=J.me()if aB=="paid"and me~=nil and me.n==n and a>0 then
me.paid={coins=a,at=J.now()}end
end
J.register_kind(O)
function G.ready()return true
end
