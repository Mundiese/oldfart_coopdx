OF=OF or{}
OF.hoops=OF.hoops or{}
local G=OF.hoops
local J=OF.machines
local floor,aB,min,ax,aN,aC,al,aO,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.rad,math.pi
G.DIM={halfW=56,back=-150,front=112,top=236,ringY=152,ringZ=-92,ringR=15,tube=1.4,ballR=7,boardZ=-110,boardHalf=34,boardLo=132,boardHi=190,rampBackY=96,rampFrontY=70,trayZ=98,handY=118,handZ=132,seatZ=172}
local D=G.DIM
G.BALLS=5
G.G=980
G.ANGLE=52
G.V0,G.V1=380,200
G.YAW_MOST=12
G.SWING=36
G.TAP=6
G.STAGE_SECS=20
G.EXTRA_SECS,G.EXTRA_AT=5,100
G.GATE={16,40}G.POINTS={2,2,3}G.BAND=0.035
G.PAY={{260,10},{220,8},{180,6},{150,4},{120,3},{90,2},{60,1}}G.SOUNDS={throw={file="sound/of_cs_throw.ogg",gain=0.6,fallback="SOUND_ACTION_SPIN"},rim={file="sound/of_cs_rim.ogg",gain=0.9,fallback="SOUND_GENERAL_METAL_BOX_PUSH"},glass={file="sound/of_cs_glass.ogg",gain=0.8,fallback="SOUND_GENERAL_BOX_LANDING"},swish={file="sound/of_cs_swish.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},basket={file="sound/of_cs_net.ogg",gain=0.8,fallback="SOUND_GENERAL_COIN"},buzzer={file="sound/of_cs_buzzer.ogg",gain=0.9,fallback="SOUND_MENU_CAMERA_BUZZ"},fever={file="sound/of_cs_fanfare.ogg",gain=1.0,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"throw","rim","glass","swish","basket","buzzer","fever"}
function G.hoop_at(stage,ae)if stage==2 then
local w=2*pi/4
local a=D.halfW*0.36
return a*aC(w*ae),D.ringY,a*w*al(w*ae),0
elseif stage==3 then
local w=2*pi/2.6
local a,b=D.halfW*0.42,9
return a*aC(w*ae),D.ringY+b*aC(2*w*ae),a*w*al(w*ae),b*2*w*al(2*w*ae)end
return 0,D.ringY,0,0
end
local function P(z)
local u=J.clamp((z-D.back)/(D.trayZ-D.back),0,1)return D.rampBackY+(D.rampFrontY-D.rampBackY)*u
end
G.ramp_y=P
local function T(i)return(i-(G.BALLS+1)/2)*(D.ballR*2+1.5),D.trayZ+4
end
function G.clean_speed(bx,bz,hz)
local dx,dz=bx,hz-D.handZ
local d=ax(dx*dx+dz*dz)
local bf=aO(G.ANGLE)
local h=bz+4-D.handY
local aW=2*al(bf)^2*(d*math.tan(bf)-h)if aW<=0 then return nil end
return ax(G.G*d*d/aW)end
local function am()
local bV={balls={},score=0,baskets=0,swishes=0,stage=1,frames=0,stageAt=0,phase="play",extra=false,endAt=G.STAGE_SECS*30,heard={},lastPower=0.55,aim=0,power=0,swing=0,charging=false,chargeFrames=0,last=nil,lastAt=-100,said=nil,saidAt=-100}for i=1,G.BALLS do
local x,z=T(i)bV.balls[i]={st="tray",x=x,y=P(D.trayZ)+D.ballR,z=z,vx=0,vy=0,vz=0,i=i}end
return bV
end
G.new_game=am
local function ao(b_,name)b_.heard[name]=true end
local function U(bW)return(bW.frames-bW.stageAt)/30 end
local function av(b,bg,bA,aX,aY)
local dx,dz=b.x-bg,b.z-D.ringZ
local d=ax(dx*dx+dz*dz)
local ux,uz=1,0
if d>0.001 then ux,uz=dx/d,dz/d end
local px,py,pz=bg+ux*D.ringR,bA,D.ringZ+uz*D.ringR
local vx,vy,vz=b.x-px,b.y-py,b.z-pz
local X=ax(vx*vx+vy*vy+vz*vz)
local least=D.ballR+D.tube
if X>=least or X<0.001 then return false end
local nx,ny,nz=vx/X,vy/X,vz/X
b.x,b.y,b.z=b.x+nx*(least-X),b.y+ny*(least-X),b.z+nz*(least-X)
local rx,ry,rz=b.vx-aX,b.vy-aY,b.vz
local into=rx*nx+ry*ny+rz*nz
if into<0 then
rx,ry,rz=rx-1.55*into*nx,ry-1.55*into*ny,rz-1.55*into*nz
b.vx,b.vy,b.vz=rx*0.9+aX,ry*0.9+aY,rz*0.9
end
return true
end
function G.ball_step(bX,b,hx,hy,aZ,bh)
local dt=1/120
local aK=nil
for _=1,4 do
if b.st=="fly"then
b.vy=b.vy-G.G*dt
local py=b.y
b.x,b.y,b.z=b.x+b.vx*dt,b.y+b.vy*dt,b.z+b.vz*dt
if py>=hy and b.y<hy and b.vy<0 and not b.scored then
local dx,dz=b.x-hx,b.z-D.ringZ
if dx*dx+dz*dz<(D.ringR-D.ballR*0.35)^2 then
b.scored=true
b.st="net"b.netAt=0
aK=b.touched and"basket"or"swish"end
end
if av(b,hx,hy,aZ,bh)then
if not b.touched or(b.rimAt or-10)<bX.frames-3 then aK=aK or"rim"end
b.touched,b.rimAt=true,bX.frames
end
if b.vz<0 and b.z-D.ballR<D.boardZ and b.z>D.boardZ-6 and aN(b.x-hx)<D.boardHalf
and b.y>D.boardLo+(hy-D.ringY)and b.y<D.boardHi+(hy-D.ringY)then
b.z=D.boardZ+D.ballR
b.vz=-b.vz*0.6
b.vx,b.vy=b.vx*0.9+aZ*0.2,b.vy*0.9
b.touched=true
aK=aK or"glass"end
elseif b.st=="net"then
b.netAt=b.netAt+1
b.vx,b.vz=b.vx*0.9+(hx-b.x)*0.4,b.vz*0.9+(D.ringZ-b.z)*0.4
b.vy=aB(-90,b.vy-G.G*dt*0.4)b.x,b.y,b.z=b.x+b.vx*dt,b.y+b.vy*dt,b.z+b.vz*dt
if b.y<hy-30 then b.st="fly"end
end
if b.st=="fly"then
if b.x-D.ballR<-D.halfW and b.vx<0 then b.x,b.vx=-D.halfW+D.ballR,-b.vx*0.5 end
if b.x+D.ballR>D.halfW and b.vx>0 then b.x,b.vx=D.halfW-D.ballR,-b.vx*0.5 end
if b.z-D.ballR<D.back and b.vz<0 then b.z,b.vz=D.back+D.ballR,-b.vz*0.4 end
if b.y+D.ballR>D.top and b.vy>0 then b.y,b.vy=D.top-D.ballR,-b.vy*0.3 end
if b.z>D.trayZ and b.vz>0 and b.y<D.top then b.z,b.vz=D.trayZ,-b.vz*0.3 end
local fy=P(b.z)+D.ballR
if b.y<fy and b.vy<=0 then
b.y=fy
if aN(b.vy)>140 then
b.vy=-b.vy*0.35
else
b.st="roll"b.vy=0
b.vz=aB(b.vz*0.4,20)end
end
elseif b.st=="roll"then
b.vz=min(220,b.vz+260*dt)b.vx=b.vx*0.98-b.x*2*dt
b.x,b.z=b.x+b.vx*dt,b.z+b.vz*dt
b.y=P(b.z)+D.ballR
if b.z>=D.trayZ then
b.st="tray"b.z=D.trayZ
end
end
end
return aK
end
local function ah(b0)
local k=0
for _,b in ipairs(b0.balls)do
if b.st=="tray"then
k=k+1
local x,z=T(k)b.x=b.x+(x-b.x)*0.25
b.z,b.y=z,P(D.trayZ)+D.ballR
b.slot=k
end
end
return k
end
local function ai(b1)
local best=nil
for _,b in ipairs(b1.balls)do
if b.st=="tray"and(best==nil or(b.slot or 9)<(best.slot or 9))then best=b end
end
return best
end
function G.throw(ba,p)
local b=ai(ba)if b==nil then return false end
local v=G.V0+G.V1*p
local th,yaw=aO(G.ANGLE),aO(ba.aim*G.YAW_MOST)b.st,b.scored,b.touched,b.rimAt="fly",false,false,nil
b.x,b.y,b.z=0,D.handY,D.handZ
b.vx,b.vy,b.vz=v*al(th)*aC(yaw),v*aC(th),-v*al(th)*al(yaw)ba.lastPower=p
ba.thrownAt=ba.frames
ao(ba,"throw")return true
end
function G.band_mid(bY)
local a1=U(bY)
local bB,bC=G.hoop_at(bY.stage,a1+0.7)
local v=G.clean_speed(bB,bC,D.ringZ)if v==nil then return nil end
return J.clamp((v-G.V0)/G.V1,0,1)end
function G.frame(N,aP,aG)N.frames=N.frames+1
local a2=U(N)if N.phase=="over"then
local bD,bE=G.hoop_at(N.stage,0)for _,b in ipairs(N.balls)do
if b.st~="tray"then b.scored=true;G.ball_step(N,b,bD,bE,0,0)end
end
ah(N)return
end
local bi,bj,bk,bl=G.hoop_at(N.stage,a2)N.hx,N.hy=bi,bj
for _,b in ipairs(N.balls)do
if b.st~="tray"then
local ev=G.ball_step(N,b,bi,bj,bk,bl)if ev=="basket"or ev=="swish"then
local aQ=G.POINTS[N.stage]+(ev=="swish"and 1 or 0)N.score=N.score+aQ
N.baskets=N.baskets+1
if ev=="swish"then N.swishes=N.swishes+1 end
N.last,N.lastAt=aQ,N.frames
ao(N,ev)if aG~=nil then aG("basket",aQ,N.stage)end
if N.stage==3 and not N.extra and N.score>=G.EXTRA_AT then
N.extra=true
N.endAt=N.endAt+G.EXTRA_SECS*30
N.said,N.saidAt="extra",N.frames
end
elseif ev~=nil then
ao(N,ev)end
end
end
ah(N)if aP~=nil then
N.aim=J.clamp(N.aim+aP.stickX/64*0.05,-1,1)
local aH=OF.util.has_flag(aP.down,A_BUTTON or 0x8000)if aH and not N.waitRelease then
if not N.charging then N.charging,N.swing,N.chargeFrames=true,0,0 end
N.chargeFrames=N.chargeFrames+1
N.swing=N.swing+1
local q=(N.swing%(G.SWING*2))/G.SWING
N.power=q<=1 and q or 2-q
elseif N.charging then
N.charging=false
local p=N.chargeFrames<G.TAP and N.lastPower or N.power
if G.throw(N,J.clamp(p,0.02,1))then N.power=0 end
N.power=0
end
if not aH then N.waitRelease=false end
end
if N.frames-N.stageAt>=(N.stage==3 and N.endAt or G.STAGE_SECS*30)then
local gate=G.GATE[N.stage]if N.stage<3 and N.score>=gate then
N.stage=N.stage+1
N.stageAt=N.frames
N.endAt=G.STAGE_SECS*30
N.said,N.saidAt=N.stage==3 and"fever"or"stage",N.frames
ao(N,N.stage==3 and"fever"or"buzzer")if aG~=nil then aG("stage",N.stage,N.score)end
else
N.phase="over"N.said,N.saidAt="over",N.frames
ao(N,"buzzer")end
end
end
local R={key="hoops",name="Hoop Rally",word="Play",body="of_cs_hoop_geo",col="of_cs_hoop_col",still_at_rest=true,lights={"of_cs_hoop_bulbs_a_geo","of_cs_hoop_bulbs_b_geo"},seats={{0,D.seatZ,180}},labelUp=170,sounds=G.SOUNDS,}G.def=R
local function ay(b2)return OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,b2.heard)or 0
end
local function begin(me)me.G=am()me.G.waitRelease=true
me.reported,me.paid=false,nil
J.ask("start",0,0)end
function R.start(me)me.sent=0
me.G=nil
end
local function report(me)if me.reported or me.G==nil or me.G.frames<30 then return end
me.reported=true
J.ask("end",me.G.score,me.G.baskets)end
function R.stop(me)if me.G~=nil and me.G.phase=="over"then report(me)end
J.stream("-",0,true)end
function R.frame(m,me,a_)
local aw=me.G
local A=A_BUTTON or 0x8000
if aw==nil or aw.phase=="over"then
if aw~=nil then report(me)end
if OF.util.has_flag(a_.pressed,A)and(aw==nil or aw.frames-(aw.saidAt or 0)>20)then begin(me)end
if me.G==nil then return end
if me.G.phase=="over"then
G.frame(me.G,nil,nil)return
end
aw=me.G
end
aw.heard={}G.frame(aw,a_,J.ask)for name in pairs(aw.heard)do J.sound(me.sp,name,aw.hx or 0,D.ringY,D.ringZ+30)end
if aw.phase=="over"then report(me)end
local f=J.now()
local aD=false
for _,b in ipairs(aw.balls)do if b.st~="tray"then aD=true end end
if next(aw.heard)~=nil or(aD and f%2==0)or f-(me.sent or 0)>15 then
me.sent=f
local parts={string.format("%.0f,%.0f,%.0f,%.0f,%.0f",aw.stage,floor(U(aw)*10),aw.score,floor(aw.aim*100),floor(aw.power*100))}for i,b in ipairs(aw.balls)do
if b.st~="tray"then parts[#parts+1]=string.format("%.0f,%.0f,%.0f,%d",floor(b.x),floor(b.y),floor(b.z),i)end
end
J.stream(table.concat(parts,";"),ay(aw))end
end
local ap={}
function R.hear(aR,bF,from,d,sn,t)if d=="-"then ap[aR.n]=nil return end
local a3,rest=string.match(d,"^([^;]*);?(.*)$")
local bn,a4,score,bo,pw=string.match(a3 or"","^(%d),(%d+),(%d+),(%-?%d+),(%d+)$")if bn==nil then return end
local v=ap[aR.n]or{balls={}}ap[aR.n]=v
v.stage,v.secs,v.score,v.aim,v.power,v.at=tonumber(bn),tonumber(a4)/10,tonumber(score),tonumber(bo)/100,tonumber(pw)/100,J.now()
local balls={}for x,y,z,i in string.gmatch(rest or"","(%-?%d+),(%-?%d+),(%-?%d+),(%d+)")do
i=tonumber(i)if i~=nil and i>=1 and i<=G.BALLS then balls[i]={tonumber(x),tonumber(y),tonumber(z)}end
end
local was=v.balls or{}for i=1,G.BALLS do
local key="hb"..aR.n..":"..i
if balls[i]==nil or was[i]==nil then J.track_drop(key)end
if balls[i]~=nil then J.track_put(key,t,balls[i][1],balls[i][2],balls[i][3],0)end
end
v.balls=balls
if(sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
OF.cabinet.each_sound(G.SOUND_NAMES,sn,function(name)J.sound(aR,name,0,D.ringY,D.ringZ+30)end)end
end
function R.parts(aL)
local bG={balls={}}bG.hoop=J.piece("of_cs_rim_geo",aL.x,aL.y,aL.z)for i=1,G.BALLS do bG.balls[i]=J.piece("of_cs_ball_geo",aL.x,aL.y,aL.z)end
return bG
end
function R.unparts(bZ)J.drop(bZ.hoop)for _,o in ipairs(bZ.balls)do J.drop(o)end
end
function R.draw(sp,bb,now)if J.gone(bb.hoop)then bb.hoop=J.piece("of_cs_rim_geo",sp.x,sp.y,sp.z)end
for i=1,G.BALLS do
if J.gone(bb.balls[i])then bb.balls[i]=J.piece("of_cs_ball_geo",sp.x,sp.y,sp.z)end
end
local me=J.me()
local a5,a6=0,D.ringY
local list=nil
if me~=nil and me.n==sp.n and me.G~=nil then
local bH=me.G
a5,a6=bH.hx or 0,bH.hy or D.ringY
list={}for i,b in ipairs(bH.balls)do list[i]={b.x,b.y,b.z,spin=b.z*300}end
else
local v=ap[sp.n]if v~=nil and J.view(sp.n,1)~=nil then
local a7=v.secs+(now-v.at)/30
a5,a6=G.hoop_at(v.stage,a7)list={}
local aq=0
for i=1,G.BALLS do
local b=v.balls[i]if b~=nil then
local x,y,z=J.track_at("hb"..sp.n..":"..i)if x~=nil then b={x,y,z}end
list[i]={b[1],b[2],b[3],spin=b[3]*300}else
aq=aq+1
local x,z=T(aq)list[i]={x,P(D.trayZ)+D.ballR,z,spin=0}end
end
end
end
J.place(bb.hoop,sp,a5,a6,D.ringZ,0,0,0)for i=1,G.BALLS do
local o=bb.balls[i]
local b=list~=nil and list[i]or nil
if b==nil then
local x,z=T(i)b={x,P(D.trayZ)+D.ballR,z,spin=0}end
J.show(o)J.place(o,sp,b[1],b[2],b[3],0,floor(b.spin or 0)%0x10000,0)end
end
function R.camera(me)
local bp=me.sp
local bu=me.G
local bI=bu~=nil and(bu.hx or 0)or 0
local bq=bu~=nil and bu.aim or 0
local bJ,py,bK=J.to_world(bp,bq*14,186,D.seatZ+70)
local fx,bL,fz=J.to_world(bp,bI*0.4,D.ringY-6,D.ringZ)return bJ,py,bK,fx,bL,fz,0.14
end
function R.pose(m,b3,bM)
local me=J.me()
local bd=(me~=nil and m.playerIndex==0)and me.G or nil
if bd~=nil and bd.thrownAt~=nil and bd.frames-bd.thrownAt<16 then return CHAR_ANIM_THROW_LIGHT_OBJECT end
if bd~=nil and bd.charging then return CHAR_ANIM_CROUCHING end
return CHAR_ANIM_IDLE_HEAD_CENTER
end
local ad={"Stage 1","Stage 2","Fever"}
function G.ball_counts(b4)
local az,ag,away=0,0,0
for _,b in ipairs(b4.balls)do
if b.st=="tray"then az=az+1
elseif b.st=="roll"then ag=ag+1
else away=away+1 end
end
return az,ag,away
end
function G.balls_plate(H,bN,y,bw)
local aj,aM=G.ball_counts(bw)
local text=OF.lang.fill("Balls ready: @",tostring(aj))
local pip,a0=12,5
local aI=#bw.balls*pip+(#bw.balls-1)*a0
local w=H.ink_width(text,"body")+aI+48
local x=floor((bN-w)/2)H.plate(x,y,w,34,{strip="info"})H.text_mid(text,x+16,y+17,"body",aj>0 and"ink"or"mute",255,"left")
local bO=x+w-16-aI
for i=1,#bw.balls do
local cx=bO+(i-1)*(pip+a0)if i<=aj then
H.rect(cx,y+11,pip,pip,"gold",255)elseif i<=aj+aM then
H.rect(cx,y+11,pip,pip,"gold",90)else
H.rect(cx,y+11+pip-3,pip,3,"mute",200)end
end
end
function R.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local O=me.G
local C=OF.cabinet
local top=OF.util.asks(C,"hi_lists")and(C.hi_lists("hoops"))[1]or nil
local ak
if O==nil then
ak=OF.lang.t("Hoop Rally")elseif O.phase=="over"then
ak=OF.lang.t("Final")else
local left=aB(0,((O.stage==3 and O.endAt or G.STAGE_SECS*30)-(O.frames-O.stageAt))/30)ak=OF.lang.fill("@ - @",OF.lang.t(ad[O.stage]),string.format("%.0f",math.ceil(left)))end
local bottom=J.top(H,{label=OF.lang.t("Score"),score=O~=nil and O.score or 0},{label=top~=nil and top.name or OF.lang.t("Best"),score=top~=nil and top.score or 0},ak,(O~=nil and O.stage==3 and O.phase~="over")and"warn"or"gold")
local aa,ab=nil,"ink"if O==nil then
aa,ab=OF.lang.t("A starts a game: three stages of twenty seconds"),"gold"elseif O.phase=="over"then
aa,ab=OF.lang.fill("Game over - @ points, @ baskets. A plays again",tostring(O.score),tostring(O.baskets)),"gold"elseif O.frames-(O.saidAt or-100)<60 and O.said~=nil then
if O.said=="fever"then aa,ab=OF.lang.t("FEVER - every basket scores 3!"),"gold"elseif O.said=="stage"then aa,ab=OF.lang.t("Stage 2 - the hoop is moving"),"gold"elseif O.said=="extra"then aa,ab=OF.lang.fill("+@ seconds!",tostring(G.EXTRA_SECS)),"gold"end
elseif O.frames-O.lastAt<40 and O.last~=nil then
aa=O.last>G.POINTS[O.stage]and OF.lang.fill("Swish! +@",tostring(O.last))or OF.lang.fill("+@",tostring(O.last))ab="gold"elseif O.frames<90 then
aa=OF.lang.t("Stick: turn the throw - hold A, let go in the gold band - tap A: the same power again")end
local y=J.line(H,sw,bottom+10,aa,ab=="gold"and"gold"or"accent",ab)if O~=nil and O.phase=="over"and me.paid~=nil and(me.paid.coins or 0)>0 then
y=J.line(H,sw,y+6,OF.lang.fill("+@ Mario coins",tostring(me.paid.coins)),"gold","gold")end
if O~=nil and O.phase~="over"and O.stage<3 and OF.util.asks(H,"labelled_bar")then
local gate=G.GATE[O.stage]
local share=J.clamp(O.score/gate,0,1)
local need=aB(0,gate-O.score)H.labelled_bar(floor(sw/2-130),y+40,260,share,need==0 and"good"or"info",need==0 and OF.lang.t("Next stage reached")or OF.lang.fill("@ to go on",tostring(need)),{h=6,figure=OF.lang.fill("@ / @",tostring(O.score),tostring(gate))})end
if O~=nil and O.phase~="over"and OF.util.asks(H,"labelled_bar")then
local aE=G.band_mid(O)
local aJ=nil
if aE~=nil then aJ={{aB(0,aE-G.BAND),min(1,aE+G.BAND),"gold"}}end
local good=aE~=nil and aN(O.power-aE)<=G.BAND
H.labelled_bar(floor(sw/2-130),floor(sh*0.82),260,O.power,good and"gold"or"accent",OF.lang.t("Power"),{h=8,figure=string.format("%.0f%%",floor(O.power*100+0.5)),bands=aJ})G.balls_plate(H,sw,floor(sh*0.82)+18,O)end
G.best_board(H,sw,sh)J.card(H,sw,sh,OF.lang.t("Coins for a game"),{{OF.lang.t("60 points: 1 coin")},{OF.lang.t("120 points: 3 coins")},{OF.lang.t("180 points: 6 coins")},{OF.lang.t("260 points: 10 coins")},{OF.lang.t("Arcade coins: 50 a day at most"),"mute"}})if O==nil or O.phase=="over"then
H.hints({{"jump",OF.lang.t("Start")},{"use",OF.lang.t("Step off")}})else
H.hints({{"move",OF.lang.t("Aim")},{"jump",OF.lang.t("Hold, let go")},{"use",OF.lang.t("Step off")}})end
end
function G.best_board(H,bP,bQ)
local C=OF.cabinet
if not OF.util.asks(C,"hi_lists")or not OF.util.asks(OF.util,"board")then return end
local all,br=C.hi_lists("hoops")
local list,aS=br,OF.lang.t("Hoop Rally - today")if#list==0 then list,aS=all,OF.lang.t("Hoop Rally - all time")end
if#list==0 then return end
local rows={}
local np=gNetworkPlayers[0]
local aF=np~=nil and np.name or nil
for i=1,min(5,#list)do
local e=list[i]rows[#rows+1]={name=e.name,right=tostring(e.score),dim=false,localIndex=(aF~=nil and e.name==aF)and 0 or nil}end
pcall(OF.util.board,bP*0.03,bQ*0.24,aS,rows,{width=200,column=150})end
function R.watch(bR,aU)
local li=aU[1]
local v=ap[bR.n]if li==nil or v==nil then return end
local H,bS,bT=J.hud_begin()if H==nil then return end
local bs=gNetworkPlayers[li]J.watch_plate(H,bS,bT,bs~=nil and bs.name or"?",
OF.lang.fill("@ points - @",tostring(v.score or 0),OF.lang.t(ad[v.stage or 1]or"Stage 1")))end
local Hs={games={}}G.Hs=Hs
G.HOST_RATE=2.5
local function a8()
local t=OF.util.optional("get_time",nil)return type(t)=="number"and t or J.now()/30
end
function G.host_ask(g,bt,n,bU,aA,a,b)
local now=a8()if aA=="start"then
Hs.games[g]={at=now,score=0,baskets=0,stage=1,n=n}return true
end
local game=Hs.games[g]if game==nil or game.n~=n then return false end
local played=now-game.at
if aA=="stage"then
local st=floor(a)if st~=game.stage+1 or st>3 or game.score<G.GATE[game.stage]then return false end
if played<(st-1)*G.STAGE_SECS*0.9-2 then return false end
game.stage=st
return true
end
if aA=="basket"then
local aT,stage=floor(a),floor(b)if stage~=game.stage then return false end
if aT~=G.POINTS[stage]and aT~=G.POINTS[stage]+1 then return false end
if game.baskets+1>(played+1)*G.HOST_RATE+2 then return false end
if played>G.STAGE_SECS*3+G.EXTRA_SECS+20 then return false end
game.score=game.score+aT
game.baskets=game.baskets+1
return true
end
if aA~="end"then return false end
Hs.games[g]=nil
local score=min(game.score,floor(a))if score<=0 then
J.tell(g,n,"paid",0,0)return true
end
local coins=0
for _,step in ipairs(G.PAY)do
if score>=step[1]then coins=step[2]break end
end
local aV=J.pay(bt,coins)if OF.util.asks(OF.cabinet,"host_hi")then pcall(OF.cabinet.host_hi,"hoops",bt,score)end
J.tell(g,n,"paid",aV,score)return true
end
function R.tell(n,a9,a,b)
local me=J.me()if a9=="paid"and me~=nil and me.n==n then
me.paid={coins=a,score=b,at=J.now()}end
end
R.host_ask=G.host_ask
J.register_kind(R)
function G.ready()return true
end
