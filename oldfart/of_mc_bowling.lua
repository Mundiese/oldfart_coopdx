OF=OF or{}
OF.bowling=OF.bowling or{}
local G=OF.bowling
local J=OF.machines
local BS=OF.ballsim
local floor,bh,min,bi,aB,bJ,cH,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.pi
G.DIM={halfW=52,gutter=12,ballR=10,pinR=5.5,pinH=38,pinGap=30.5,rowGap=26.4,headZ=-900,deckZ=-1010,pitZ=-1040,hookZ=-420,top=3,approach=170,back=-1090}
local D=G.DIM
G.LANES=4
G.KEY="ofBw"G.FULL=1023
G.SWING=48
G.V0,G.V1=330,520
G.AIM_LEAST=20
G.HOST_LEAST=8
G.X_MOST=40
G.SLOPE_MOST=0.06
G.OVER_SECS=9
G.LEFT_SECS=2
G.EMPTY_SECS=6
G.PAY={{250,10},{210,8},{180,6},{150,4},{120,2},{90,1}}G.SOUNDS={roll={file="sound/of_cg_bowlroll.ogg",gain=0.9,fallback="SOUND_ACTION_METAL_STEP"},pins={file="sound/of_cg_pins.ogg",gain=1.0,fallback="SOUND_GENERAL_BOX_LANDING"},gutter={file="sound/of_cm_gutter.ogg",gain=0.7,fallback="SOUND_MENU_CAMERA_BUZZ"},strike={file="sound/of_cg_strike.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},spare={file="sound/of_cg_spare.ogg",gain=0.8,fallback="SOUND_GENERAL_COLLECT_1UP"},}G.SOUND_NAMES={"roll","pins","gutter","strike","spare"}
function G.frames(ag)
local out,i={},1
for f=1,10 do
if ag[i]==nil then break end
local fr={}if f<10 then
fr[1]=ag[i];i=i+1
if fr[1]<10 and ag[i]~=nil then fr[2]=ag[i];i=i+1 end
else
for j=1,3 do
if ag[i]==nil then break end
fr[j]=ag[i];i=i+1
end
end
out[f]=fr
end
return out
end
function G.complete(f,fr)if fr==nil or fr[1]==nil then return false end
if f<10 then return fr[1]==10 or fr[2]~=nil end
if fr[3]~=nil then return true end
return fr[2]~=nil and fr[1]+fr[2]<10
end
function G.score(U)
local out,ab,i={},0,1
for f=1,10 do
local r1=U[i]if r1==nil then break end
if f<10 then
if r1==10 then
local a,b=U[i+1],U[i+2]if a==nil or b==nil then break end
ab=ab+10+a+b
i=i+1
else
local bO=U[i+1]if bO==nil then break end
if r1+bO==10 then
local a=U[i+2]if a==nil then break end
ab=ab+10+a
else
ab=ab+r1+bO
end
i=i+2
end
else
local bB,b5=U[i+1],U[i+2]if bB==nil then break end
if r1==10 or r1+bB==10 then
if b5==nil then break end
ab=ab+r1+bB+b5
else
ab=ab+r1+bB
end
end
out[f]=ab
end
return out,ab
end
function G.marks(f,fr)
local out={}if fr==nil then return out end
local function aC(v)return v==0 and"-"or tostring(v)end
if f<10 then
if fr[1]==10 then out[1]="X"return out end
out[1]=aC(fr[1])if fr[2]~=nil then out[2]=(fr[1]+fr[2]==10)and"/"or aC(fr[2])end
return out
end
local bj,r2,r3=fr[1],fr[2],fr[3]out[1]=bj==10 and"X"or aC(bj)if r2~=nil then
if bj==10 then out[2]=r2==10 and"X"or aC(r2)else out[2]=(bj+r2==10)and"/"or aC(r2)end
end
if r3~=nil then
if bj==10 and r2~=10 then out[3]=(r2+r3==10)and"/"or aC(r3)else out[3]=r3==10 and"X"or aC(r3)end
end
return out
end
local bk="0123456789X"
function G.rolls_text(bC)
local parts={}for k,v in ipairs(bC)do parts[k]=string.sub(bk,v+1,v+1)end
return table.concat(parts)end
function G.rolls_of(text)
local out={}for k=1,#(text or"")do
local p=string.find(bk,string.sub(text,k,k),1,true)if p==nil then return out end
out[#out+1]=p-1
end
return out
end
function G.next_ball(bD)
local frames=G.frames(bD)
local f=#frames
local fr=frames[f]if fr==nil then return true,false,1 end
if not G.complete(f,fr)then
if f<10 then return false,true,f end
local n=#fr
if n==1 then return fr[1]==10,true,f end
if fr[1]==10 then return fr[2]==10,true,f end
return fr[1]+fr[2]==10,true,f
end
return true,false,f
end
G.KEYS={"ofBw1","ofBw2","ofBw3","ofBw4"}
local function aR(n)return G.KEYS[n]or(G.KEY..n)end
function G.pack(t)
local bK,a3={},{}for s=1,4 do
bK[s]=t.inGame[s]and"1"or"-"a3[s]=G.rolls_text(t.rolls[s]or{})end
local bl="-"if t.ph=="R"and t.shot~=nil then
bl=string.format("%.0f,%.0f,%.0f,%.0f",t.shot.x,t.shot.slope,t.shot.v,t.shot.curve)end
local bL="-"if t.ph=="A"and t.cpuAim~=nil then
local a=t.cpuAim
bL=string.format("%.0f,%.0f,%.0f,%.0f",a.x*10,a.slope*1000,a.power*100,a.curve*100)end
return string.format("%.0f|%s|%s|%.0f|%s|%s|%s|%s|%.0f:%.0f|%s",t.ser%1000,t.ph,table.concat(bK),t.bowler or 0,BS.enc2(t.mask),table.concat(a3,","),bl,t.said or"-",t.cpuLvl or 0,t.cpuSeat or 0,bL)end
function G.parse(s)if type(s)~="string"then return nil end
local f={}for part in string.gmatch(s.."|","([^|]*)|")do f[#f+1]=part end
if#f<8 then return nil end
local t={ser=tonumber(f[1]),ph=f[2],inGame={},bowler=tonumber(f[4])or 0,mask=BS.dec2(f[5],1),rolls={},said=f[8]}for s=1,4 do t.inGame[s]=string.sub(f[3],s,s)=="1"end
local k=0
for part in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
if k<=4 then t.rolls[k]=G.rolls_of(part)end
end
for s=k+1,4 do t.rolls[s]={}end
local x,sl,v,c=string.match(f[7],"^(%-?%d+),(%-?%d+),(%d+),(%-?%d+)$")if x~=nil then t.shot={x=tonumber(x),slope=tonumber(sl),v=tonumber(v),curve=tonumber(c)}end
local cl,cs=string.match(f[9]or"","^(%d+):(%d+)$")t.cpuLvl,t.cpuSeat=tonumber(cl)or 0,tonumber(cs)or 0
if t.cpuSeat==0 then t.cpuSeat=nil end
local b6,b7,ce,ac=string.match(f[10]or"","^(%-?%d+),(%-?%d+),(%d+),(%-?%d+)$")if b6~=nil then
t.cpuAim={x=tonumber(b6)/10,slope=tonumber(b7)/1000,power=tonumber(ce)/100,curve=tonumber(ac)/100}end
if t.ser==nil or t.mask==nil then return nil end
return t
end
local V={}G.V=V
function G.view(n)
local v=V[n]if v==nil then
v={raw=nil,t=nil,anim=nil,animSer=nil}V[n]=v
end
local raw=gGlobalSyncTable[aR(n)]if raw~=v.raw then
v.raw=raw
local t=G.parse(raw)if t~=nil then
if v.t==nil or v.t.ser~=t.ser then v.changedAt=J.now()end
v.t=t
end
end
return v
end
local Hs={}G.Hs=Hs
local function X(n)
local t={n=n,ser=(Hs[n]~=nil and Hs[n].ser or 0)+1,ph="L",inGame={},order={},cur=0,bowler=0,mask=G.FULL,rolls={{},{},{},{}},said="-",phAt=J.now(),cpuLvl=Hs[n]~=nil and Hs[n].cpuLvl or G.CPU_DEFAULT,cpuSeat=nil}Hs[n]=t
return t
end
function G.publish(n)
local t=Hs[n]if t==nil then return false end
t.ser=t.ser+1
t.phAt=J.now()
OF.util.publish(aR(n),G.pack(t))return true
end
local aD,aE={},{}
function G.spot_of(k)if aD[k]==nil then
for _,row in ipairs(J.SPOTS)do
if row.kind=="bowling"and row.key=="bowling"..k then aD[k]=row.n;aE[row.n]=k end
end
end
return aD[k]end
function G.lane_of(n)if aE[n]==nil then for k=1,G.LANES do G.spot_of(k)end end
return aE[n]end
function G.seated(k)
local out={}
local b8=G.def
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and b8.act~=nil then
local an,bn=J.station_of(i)if an~=nil and an==G.spot_of(k)and out[bn]==nil then out[bn]=i end
end
end
return out
end
function G.seated_cpu(k)
local out=G.seated(k)
local t=Hs[k]if t~=nil and t.cpuSeat~=nil and t.ph~="L"and out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
local function a0(t)for _,s in ipairs(t.order)do
local frames=G.frames(t.rolls[s])if#frames<10 or not G.complete(10,frames[10])then return false end
end
return true
end
local function T(t,bo)for _=1,#t.order do
t.cur=t.cur%#t.order+1
local s=t.order[t.cur]
local frames=G.frames(t.rolls[s])
local a1=#frames==10 and G.complete(10,frames[10])if bo[s]~=nil and not a1 then return s end
end
return nil
end
local function az(list,name)
local cf=OF.rng
local n=#list
if n<2 then return list end
local k=(cf~=nil and type(cf.int)=="function")and cf.int(name,0,n-1)or(math.random(1,n)-1)
local out={}for i=1,n do out[i]=list[(i-1+k)%n+1]end
return out
end
G.random_rotate=az
function G.host_start(k)
local aj=G.seated(k)
local t=X(k)for s=1,4 do
if aj[s]~=nil then
t.inGame[s]=true
t.order[#t.order+1]=s
end
end
if#t.order==0 then return false end
if#t.order==1 and(t.cpuLvl or 0)>0 then
for s=1,4 do
if t.cpuSeat==nil and aj[s]==nil then
t.cpuSeat=s
t.inGame[s]=true
t.order[#t.order+1]=s
end
end
aj=G.seated_cpu(k)end
t.order=G.random_rotate(t.order,"mcbowling")t.cur=0
t.bowler=T(t,aj)or 0
t.mask=G.FULL
t.ph,t.said="A","-"G.publish(k)return true
end
local function finish(t,bp)t.ph="O"for _,s in ipairs(t.order)do
local li=bp[s]
local _,total=G.score(t.rolls[s])if li~=nil and li>=0 and total>0 then
if OF.util.asks(OF.cabinet,"host_hi")then pcall(OF.cabinet.host_hi,"bowling",li,total)end
for _,step in ipairs(G.PAY)do
if total>=step[1]then J.pay(li,step[2])break end
end
end
end
end
function G.host_resolve(k,W)
local t=Hs[k]if t==nil or t.ph~="R"then return false end
local aS=G.seated_cpu(k)
local bq,aM=BS.lane_result(W)
local s=t.bowler
local aN=t.rolls[s]
local before=t.mask
aN[#aN+1]=aM
local aO,a8=G.next_ball(aN)
local aF
if aM==10 and before==G.FULL then aF="X"elseif bq==0 then aF="/"elseif W.gutter and aM==0 then aF="G"else aF=tostring(aM)end
t.said=aF..s
t.shot=nil
if a8 then
t.mask=aO and G.FULL or bq
else
t.mask=G.FULL
if a0(t)then
finish(t,aS)G.publish(k)return true
end
t.bowler=T(t,aS)or 0
end
t.ph="A"G.publish(k)return true
end
function G.host_ask(g,cI,n,bP,a2,a,b)
local k=G.lane_of(n)if k==nil then return false end
local t=Hs[k]or X(k)if a2=="start"then
if t.ph~="L"and t.ph~="O"then return false end
return G.host_start(k)end
if a2=="cpu"then
if t.ph~="L"and t.ph~="O"then return false end
if t.ph=="O"then t=X(k)end
t.cpuLvl=((t.cpuLvl or 0)+1)%(#G.CPU+1)G.publish(k)return true
end
if a2~="bowl"or t.ph~="A"or t.bowler~=bP then return false end
if J.now()-(t.phAt or 0)<G.HOST_LEAST then return false end
local qx,a4=floor(a/1000)-500,floor(a%1000)-500
local power,a5=floor(b/1000),floor(b%1000)-100
if aB(qx)>G.X_MOST*10 or aB(a4)>G.SLOPE_MOST*1000 or power<1 or power>100 or aB(a5)>100 then
return false
end
t.shot={x=qx,slope=a4,v=floor(G.V0+G.V1*power/100+0.5),curve=a5}t.ph="R"G.publish(k)return true
end
local aG=0
function G.host_frame()
local f=J.now()for k=1,G.LANES do
if Hs[k]==nil then
X(k)G.publish(k)end
end
local first=f%G.LANES
for i=0,G.LANES-1 do
local k=(first+i)%G.LANES+1
if G.cpu_frame(k,Hs[k],f)then break end
end
if f-aG<15 and f>=aG then return end
aG=f
for k=1,G.LANES do
local t=Hs[k]if G.house_takeover(k,t)then G.publish(k)end
local ak=G.seated_cpu(k)
local aH=false
for s=1,4 do if ak[s]~=nil and ak[s]>=0 and t.inGame[s]then aH=true end end
if t.ph=="O"then
if f-t.phAt>G.OVER_SECS*30 or not aH then
X(k)G.publish(k)end
elseif t.ph~="L"then
if not aH then
t.emptyAt=t.emptyAt or f
if f-t.emptyAt>G.EMPTY_SECS*30 then
X(k)G.publish(k)end
else
t.emptyAt=nil
if t.ph=="A"and(t.bowler==0 or ak[t.bowler]==nil)then
t.goneAt=t.goneAt or f
if f-t.goneAt>G.LEFT_SECS*30 then
t.goneAt=nil
t.mask=G.FULL
t.bowler=T(t,ak)or 0
if t.bowler==0 then X(k)end
G.publish(k)end
else
t.goneAt=nil
end
end
end
end
end
G.CPU={{name="Easy",sx=9,ss=0.012,sp=0.10,think=40,tries=0},{name="Normal",sx=5,ss=0.007,sp=0.06,think=34,tries=6},{name="Hard",sx=2.5,ss=0.003,sp=0.03,think=28,tries=10},}G.CPU_DEFAULT=2
G.HOUSE_SHOW=36
G.STRIKE={x=15,slope=-0.03,power=1.0,curve=0.5}
local function aa(bQ,off)
local spots=BS.pin_spots(D)
local ah,sx,n=nil,0,0
for i=1,10 do
if floor(bQ/(2^(i-1)))%2==1 then
sx,n=sx+spots[i][1],n+1
if ah==nil or spots[i][2]>spots[ah][2]then ah=i end
end
end
if ah==nil then return G.STRIKE end
local b9=(spots[ah][1]+sx/n)/2+(off or 0)
local x=J.clamp(b9*0.5,-G.X_MOST,G.X_MOST)
local bE=J.clamp((b9-x)/(aB(spots[ah][2])+3),-G.SLOPE_MOST,G.SLOPE_MOST)return{x=x,slope=bE,power=0.85,curve=0}end
G.spare_line=aa
function G.try_line(bR,c)
local W=BS.lane_world(D,bR)BS.lane_roll(W,c.x,c.slope,G.V0+G.V1*c.power,c.curve)
local n=0
while W.moving and n<900 do BS.lane_frame(W)n=n+1 end
local _,bS=BS.lane_result(W)return bS
end
local a9={0,-4,4,-8,8,-12,12,-2,2,6}
function G.cpu_frame(k,t,f)if t==nil or t.ph~="A"or t.cpuSeat==nil or t.bowler~=t.cpuSeat then
if t~=nil then t.cpuPlan=nil end
return false
end
local L=G.CPU[t.cpuLvl or 0]if L==nil then return false end
local key=#(t.rolls[t.cpuSeat]or{})..":"..(t.mask or 0)
local aT=t.cpuPlan
if aT==nil or aT.key~=key then
aT={key=key,at=f,i=0,bestDown=-1}t.cpuPlan=aT
end
if aT.aimAt==nil then
if t.mask==G.FULL then
aT.best=G.STRIKE
elseif aT.i<L.tries then
aT.i=aT.i+1
local c=aa(t.mask,a9[aT.i]or 0)
local br=G.try_line(t.mask,c)if br>aT.bestDown then aT.best,aT.bestDown=c,br end
return true
end
if f-aT.at<L.think then return false end
local b=aT.best or aa(t.mask,0)t.cpuAim={x=J.clamp(floor((b.x+J.gauss("mcbowlhouse")*L.sx)*10+0.5)/10,-G.X_MOST,G.X_MOST),slope=J.clamp(floor((b.slope+J.gauss("mcbowlhouse")*L.ss)*1000+0.5)/1000,-G.SLOPE_MOST,G.SLOPE_MOST),power=J.clamp(floor((b.power+J.gauss("mcbowlhouse")*L.sp)*100+0.5)/100,0.05,1),curve=b.curve,}aT.aimAt=f
G.publish(k)return false
end
if f-aT.aimAt<G.HOUSE_SHOW then return false end
local a=t.cpuAim
t.cpuAim,t.cpuPlan=nil,nil
if a==nil then return false end
t.shot={x=floor(a.x*10+0.5),slope=floor(a.slope*1000+0.5),v=floor(G.V0+G.V1*a.power+0.5),curve=floor(a.curve*100+0.5)}t.ph="R"G.publish(k)return false
end
function G.house_takeover(k,t)if t==nil or t.cpuSeat==nil or t.ph~="A"or t.bowler==t.cpuSeat then return false end
if#(t.rolls[t.cpuSeat]or{})>0 then return false end
local aU=G.seated(k)
local s=t.cpuSeat
local to=aU[s]~=nil and s or nil
if to==nil then
for s2=1,4 do if to==nil and aU[s2]~=nil and not t.inGame[s2]then to=s2 end end
if to==nil then return false end
t.inGame[to],t.inGame[s]=true,false
for i,q in ipairs(t.order)do if q==s then t.order[i]=to end end
end
t.cpuSeat,t.cpuPlan,t.cpuAim=nil,nil,nil
t.said="H"..to
return true
end
local function ay(k)
local n=G.spot_of(k)return n~=nil and J.spot(n)or nil
end
function G.tick()
local host=OF.util.is_host()
local here=OF.util.asks(OF.palace,"here")and OF.palace.here()if not host and not here then return end
local cg,cJ,cz=J.cam_pos()for k=1,G.LANES do
local v=G.view(k)
local t=v.t
if t~=nil and t.ph=="R"and t.shot~=nil and v.animSer~=t.ser then
v.animSer=t.ser
v.anim=BS.lane_world(D,t.mask)BS.lane_roll(v.anim,t.shot.x/10,t.shot.slope/1000,t.shot.v,t.shot.curve/100)v.resolved,v.heardRoll,v.heardPins=false,false,false
v.prevSer=t.ser
end
if v.anim~=nil and v.anim.moving then
BS.lane_frame(v.anim)
local bF=here and ay(k)or nil
if bF~=nil and(bF.x-cg)^2+(bF.z-cz)^2<(J.NEAR+600)^2 then G.sounds(bF,v)end
v.anim.ev={}end
if host and v.anim~=nil and not v.anim.moving and not v.resolved then
v.resolved=true
if Hs[k]~=nil and Hs[k].ph=="R"then G.host_resolve(k,v.anim)end
end
if t~=nil and t.ph~="R"and v.calledSer~=t.ser and v.prevSer~=nil then
v.calledSer=t.ser
local c=string.sub(t.said or"",1,1)
local ca=here and ay(k)or nil
if ca~=nil and(c=="X"or c=="/")then
J.sound(ca,c=="X"and"strike"or"spare",0,40,D.headZ)end
end
end
end
function G.sounds(bT,v)
local W=v.anim
if not v.heardRoll then
v.heardRoll=true
J.sound(bT,"roll",W.ball.x,D.top,0)end
for _,e in ipairs(W.ev)do
if e[1]=="pin"and not v.heardPins then
v.heardPins=true
J.sound(bT,"pins",0,20,D.headZ-30)elseif e[1]=="gutter"then
J.sound(bT,"gutter",W.ball.x,D.top,W.ball.z)end
end
end
local N={key="bowling",name="Bowling",word="Bowl",body="of_cg_lane_geo",col="of_cg_lane_col",still_at_rest=true,seats={{-54,D.approach+50,180},{-18,D.approach+50,180},{18,D.approach+50,180},{54,D.approach+50,180}},labelUp=120,sounds=G.SOUNDS,}G.def=N
local function ap(me)return G.lane_of(me.n)end
function N.start(me)me.x,me.slope,me.curve,me.power,me.swing=0,0,0,0,0
me.charging,me.waitRelease,me.sent=false,true,0
end
function N.stop(me)J.stream("-",0,true)end
function N.frame(m,me,bs)
local k=ap(me)if k==nil then return end
local v=G.view(k)
local t=v.t
if t==nil then return end
local A=A_BUTTON or 0x8000
local R,bU=bs.pressed,bs.down
local aP=OF.util.has_flag(bU,A)if me.waitRelease and not aP then me.waitRelease=false end
if t.ph=="L"or t.ph=="O"then
me.charging=false
if OF.util.has_flag(R,A)and not me.waitRelease then
me.waitRelease=true
J.ask("start",0,0)end
if OF.util.has_flag(R,Z_TRIG or 0x2000)then J.ask("cpu",1,0)end
return
end
local mine=t.ph=="A"and t.bowler==me.seat and not(v.anim~=nil and v.anim.moving)if not mine then
me.charging,me.power=false,0
if OF.util.asks(OF.input,"freeze")then OF.input.freeze(m)end
return
end
if me.turnSer~=t.ser then me.turnSer,me.turnAt=t.ser,J.now()end
if me.rolledFor~=me.turnAt and J.shot_due(me,me.turnAt)then
me.rolledFor=me.turnAt
local ch=floor((me.x or 0)*10+0.5)
local sl=floor((me.slope or 0)*1000+0.5)
local bV=me.charging and J.clamp(floor(me.power*100+0.5),1,100)or 60
local bW=floor((me.curve or 0)*100+0.5)J.ask("bowl",(ch+500)*1000+sl+500,bV*1000+bW+100)me.thrownAt=J.now()me.charging,me.power=false,0
me.waitRelease=aP
return
end
me.x=J.clamp(me.x+bs.stickX/64*1.4,-G.X_MOST,G.X_MOST)if OF.util.has_flag(R,L_CBUTTONS or 0x0002)then me.slope=bh(-G.SLOPE_MOST,me.slope-0.006)end
if OF.util.has_flag(R,R_CBUTTONS or 0x0001)then me.slope=min(G.SLOPE_MOST,me.slope+0.006)end
if OF.util.has_flag(R,U_CBUTTONS or 0x0008)then me.curve=min(1,me.curve+0.25)end
if OF.util.has_flag(R,D_CBUTTONS or 0x0004)then me.curve=bh(-1,me.curve-0.25)end
if aP and not me.waitRelease then
if not me.charging then me.charging,me.swing=true,0 end
me.swing=me.swing+1
local q=(me.swing%(G.SWING*2))/G.SWING
me.power=q<=1 and q or 2-q
elseif me.charging then
me.charging=false
if me.power>=0.03 and J.now()-(me.turnAt or 0)>=G.AIM_LEAST then
local ci=floor(me.x*10+0.5)
local sl=floor(me.slope*1000+0.5)
local bX=J.clamp(floor(me.power*100+0.5),1,100)
local bY=floor(me.curve*100+0.5)J.ask("bowl",(ci+500)*1000+sl+500,bX*1000+bY+100)me.thrownAt=J.now()end
me.power=0
end
local f=J.now()if f-(me.sent or 0)>=3 then
me.sent=f
J.stream(string.format("%.0f,%.0f,%.0f,%.0f",floor(me.x*10),floor(me.slope*1000),floor(me.curve*100),floor(me.power*100)),0)end
end
local al={}
function N.hear(bt,bu,from,d,sn,t)
local key="bw"..bt.n
if d=="-"then al[bt.n]=nil J.track_drop(key)return end
local x,sl,c,p=string.match(d,"^(%-?%d+),(%-?%d+),(%-?%d+),(%d+)$")if x==nil then return end
if al[bt.n]==nil or al[bt.n].seat~=bu then J.track_drop(key)end
al[bt.n]={seat=bu,x=tonumber(x)/10,slope=tonumber(sl)/1000,curve=tonumber(c)/100,power=tonumber(p)/100,at=J.now()}J.track_put(key,t,tonumber(x)/10,tonumber(p),tonumber(sl),0)end
local function aV(v,t)
local P=v.house
local key=t.cpuSeat..":"..#(t.rolls[t.cpuSeat]or{})..":"..(t.mask or 0)
local now=J.now()if P==nil or P.key~=key then
P={key=key,x=0,slope=0,curve=0,power=0,f=-1,t0=now}v.house=P
end
if P.f~=now then
P.f=now
local a=t.cpuAim
local wx,ws,wc,wp
if a~=nil then
wx,ws,wc,wp=a.x,a.slope,a.curve,a.power
else
local u=(now-P.t0)/30
wx,ws,wc,wp=12*bJ(u*0.9),0.012*bJ(u*1.4+1),0,0
end
P.x=P.x+(wx-P.x)*0.15
P.slope=P.slope+(ws-P.slope)*0.15
P.curve=P.curve+(wc-P.curve)*0.15
local ba=a~=nil and aB(wx-P.x)<1 and aB(ws-P.slope)<0.002
P.power=P.power+((ba and wp or 0)-P.power)*0.15
end
return{x=P.x,slope=P.slope,curve=P.curve,power=P.power,guide=true}end
local function aq(bZ,v)
local t=v.t
if t==nil or t.ph~="A"then return nil end
local me=J.me()if me~=nil and me.n==bZ.n and t.bowler==me.seat then
return{x=me.x,slope=me.slope,curve=me.curve,power=me.power,mine=true}end
if t.cpuSeat~=nil and t.bowler==t.cpuSeat then return aV(v,t)end
local h=al[bZ.n]if h~=nil and h.seat==t.bowler and J.now()-h.at<45 then
local x,p,sl=J.track_at("bw"..bZ.n)if x==nil then return h end
return{seat=h.seat,x=x,slope=sl/1000,curve=h.curve,power=bh(0,p/100),at=h.at}end
return{x=0,slope=0,curve=0,power=0}end
function N.stand(m,bG,b_)
local k=G.lane_of(bG.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.bowler~=b_ or(t.ph~="A"and t.ph~="R")then return nil end
local x=0
if t.ph=="R"and t.shot~=nil then
x=t.shot.x/10
else
local bM=aq(bG,v)x=bM~=nil and bM.x or 0
end
local cj,_,wz=J.to_world(bG,x+12,0,36)return cj,wz,(bG.yaw+0x8000)%0x10000
end
function N.parts(bb)
local ck={pins={},dots={}}ck.ball=J.piece("of_cg_bball_geo",bb.x,bb.y,bb.z)for k=1,10 do ck.pins[k]=J.piece("of_cg_pin_geo",bb.x,bb.y,bb.z)end
return ck
end
function N.unparts(cd)J.drop(cd.ball)for _,o in ipairs(cd.pins)do J.drop(o)end
for _,o in ipairs(cd.dots)do J.drop(o)end
J.drop(cd.arrow)end
local aA=nil
local function ad(ux,uz)return floor(math.atan(ux,uz)/pi*0x8000)%0x10000 end
function N.draw(sp,bg,now)
local k=G.lane_of(sp.n)if k==nil then return end
local v=G.view(k)
local t=v.t
if t==nil then return end
aA=aA or BS.pin_spots(D)
local W=v.anim
local av=W~=nil and W.moving
for i=1,10 do
local o=bg.pins[i]if J.gone(o)then
o=J.piece("of_cg_pin_geo",sp.x,sp.y,sp.z)bg.pins[i]=o
end
if av then
local p=W.pins[i]if p.gone or(not p.stood)then
J.hide(o)else
J.show(o)if p.up then
J.place(o,sp,p.x,D.top,p.z,0,0,0)else
local tx,tz=p.tx,p.tz
if tx==0 and tz==0 then tx,tz=0,-1 end
local bw=p.tip*0x4000
J.place(o,sp,p.x,D.top+D.pinR*p.tip,p.z,ad(tx,tz),floor(bw),0)end
end
else
local up=floor((t.mask or 0)/(2^(i-1)))%2==1
if up then
J.show(o)J.place(o,sp,aA[i][1],D.top,aA[i][2],0,0,0)else
J.hide(o)end
end
end
if J.gone(bg.ball)then bg.ball=J.piece("of_cg_bball_geo",sp.x,sp.y,sp.z)end
local aL=(not av)and aq(sp,v)or nil
if av and W.ball.on then
local b=W.ball
local y=D.top+D.ballR-(W.gutter and 7 or 0)J.show(bg.ball)J.place(bg.ball,sp,b.x,y,b.z,ad(b.vx,b.vz),floor(b.roll/D.ballR*0x8000/pi)%0x10000,0)elseif aL~=nil and t.ph=="A"then
J.show(bg.ball)J.place(bg.ball,sp,aL.x,D.top+D.ballR,-4,0,0,0)else
J.hide(bg.ball)end
if aL~=nil and(aL.mine or aL.guide)then
G.draw_guide(sp,bg,aL)else
for _,o in ipairs(bg.dots)do J.hide(o)end
J.hide(bg.arrow)end
end
G.DOTS=22
G.DOT_K,G.ARROW_K=3,3
G.GUIDE_END=60
function G.guide_path(aW)
local x,z=aW.x,-4
local L=bi(aW.slope*aW.slope+1)
local speed=G.V0+G.V1*0.6
local vx,vz=aW.slope/L*speed,-1/L*speed
local dt=1/30
local bx={{x,z,0}}
local a6=0
for _=1,600 do
if z<D.hookZ then vx=vx+aW.curve*BS.LANE.HOOK*dt end
local nx,nz=x+vx*dt,z+vz*dt
if nz<D.headZ+G.GUIDE_END or aB(nx)>=D.halfW then break end
a6=a6+bi((nx-x)^2+(nz-z)^2)x,z=nx,nz
bx[#bx+1]={x,z,a6}end
return bx,a6,vx,vz
end
function G.draw_guide(aX,b0,cb)
local aI,bz,cm,cn=G.guide_path(cb)
local j=1
for i=1,G.DOTS do
local o=b0.dots[i]if J.gone(o)then
o=J.piece("of_cg_aimdot_geo",aX.x,aX.y,aX.z)b0.dots[i]=o
end
local want=bz*i/(G.DOTS+1)while j<#aI and aI[j+1][3]<want do j=j+1 end
local a,b=aI[j],aI[min(j+1,#aI)]if bz>40 and b~=nil then
local bN=b[3]-a[3]
local f=bN>0 and(want-a[3])/bN or 0
J.show(o,G.DOT_K)J.place(o,aX,a[1]+(b[1]-a[1])*f,D.top+0.5,a[2]+(b[2]-a[2])*f,0,0,0)else
J.hide(o)end
end
if J.gone(b0.arrow)then b0.arrow=J.piece("of_cg_aimarrow_geo",aX.x,aX.y,aX.z)end
local e=aI[#aI]if bz>40 then
J.show(b0.arrow,G.ARROW_K)J.place(b0.arrow,aX,e[1],D.top+0.6,e[2],ad(cm,cn),0,0)else
J.hide(b0.arrow)end
end
function N.camera(me)
local bd=me.sp
local k=ap(me)
local v=k~=nil and G.view(k)or nil
local W=v~=nil and v.anim or nil
if W~=nil and W.moving then
local b=W.ball
local b1=b.on and b.z or D.headZ
if b1<D.headZ+260 then
local px,py,pz=J.to_world(bd,0,95,D.headZ+250)
local fx,fy,fz=J.to_world(bd,0,12,D.headZ-40)return px,py,pz,fx,fy,fz,0.1
end
local co,py,cp=J.to_world(bd,b.x*0.5,80,b1+170)
local cq,cr,ct=J.to_world(bd,b.x,10,b1-220)return co,py,cp,cq,cr,ct,0.25
end
local t=v~=nil and v.t or nil
local x=(t~=nil and t.bowler==me.seat)and me.x or 0
local cu,py,cv=J.to_world(bd,x*0.6+38,225,125)
local cw,cy,cA=J.to_world(bd,x*0.3,0,-640)return cu,py,cv,cw,cy,cA,0.15
end
function N.pose(m,cK,cB)
local me=J.me()if me~=nil and m.playerIndex==0 and me.thrownAt~=nil and J.now()-me.thrownAt<18 then
return CHAR_ANIM_THROW_LIGHT_OBJECT
end
if me~=nil and m.playerIndex==0 and me.charging then return CHAR_ANIM_CROUCHING end
return CHAR_ANIM_IDLE_HEAD_CENTER
end
local function O(aY,bA)
local b2=aY[bA]if b2==-1 then
local L=G.CPU[aY.cpuLvl or 0]return OF.lang.fill("House (@)",OF.lang.t(L~=nil and L.name or"Normal"))end
local cc=b2~=nil and gNetworkPlayers[b2]or nil
return cc~=nil and cc.name or OF.lang.fill("Seat @",tostring(bA))end
function G.with_house(aZ,t)if t==nil or t.cpuSeat==nil or t.ph=="L"then return aZ end
local out={cpuLvl=t.cpuLvl}for cC,cD in pairs(aZ)do out[cC]=cD end
if out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
G.CELL=30
function G.draw_sheet(H,x,y,name,a7,aJ)
local aw=G.CELL
local am=120
local w=am+10*aw+56
local h=44
H.plate(x,y,w,h,{strip=aJ and"gold"or"accent",lit=aJ})
local ao=name
if H.ink_width(ao,"body")>am-16 and OF.util.asks(H,"fit")then
ao=H.fit(ao,"body",am-16)or ao
end
H.text_mid(ao,x+12,y+h/2,"body",aJ and"gold"or"ink",255,"left")
local frames=G.frames(a7)
local a_,total=G.score(a7)for f=1,10 do
local cx=x+am+(f-1)*aw
H.plate(cx+1,y+3,aw-2,h-6,{})
local bH=G.marks(f,frames[f])
local mark=table.concat(bH," ")if mark~=""then H.text_mid(mark,cx+aw/2,y+13,"caption","ink",255,"center")end
if a_[f]~=nil then H.text_mid(tostring(a_[f]),cx+aw/2,y+h-12,"caption","ink2",255,"center")end
end
H.text_mid(tostring(total),x+am+10*aw+28,y+h/2,"body","gold",255,"center")return y+h+4
end
function N.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local k=ap(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil then return end
local ae=G.with_house(J.occupancy()[me.sp.n]or{},t)
local ai=v.anim~=nil and v.anim.moving
local mine=t.ph=="A"and t.bowler==me.seat and not ai
local _,bf=G.score(t.rolls[me.seat]or{})
local C=OF.cabinet
local top=OF.util.asks(C,"hi_lists")and(C.hi_lists("bowling"))[1]or nil
local frames=G.frames(t.rolls[t.bowler]or{})
local aK=#frames
if aK==0 or(G.complete(aK,frames[aK])and aK<10)then aK=aK+1 end
local bottom=J.top(H,{label=OF.lang.t("Your score"),score=bf},{label=top~=nil and top.name or OF.lang.t("Best"),score=top~=nil and top.score or 0},t.ph=="L"and OF.lang.t("Bowling")or OF.lang.fill("Frame @",tostring(min(10,aK))))
local ax,aQ=nil,"ink"if t.ph=="L"then
ax=OF.lang.t("A starts a game for everyone on the bench")elseif t.ph=="O"then
ax,aQ=OF.lang.t("Game over - A plays again"),"gold"elseif ai then
ax=OF.lang.t("Rolling...")elseif mine then
ax,aQ=OF.lang.t("Your ball: stick across, C left/right the line, C up/down the hook, hold A"),"gold"else
ax=OF.lang.fill("@ to bowl",O(ae,t.bowler))end
local y=J.line(H,sw,bottom+10,ax,aQ=="gold"and"gold"or"accent",aQ)if J.now()-(v.changedAt or 0)<90 and not ai and t.said~=nil and#t.said>=2 then
local c=string.sub(t.said,1,1)
local who=O(ae,tonumber(string.sub(t.said,2))or 0)
local line=nil
if c=="X"then line=OF.lang.fill("Strike! - @",who)elseif c=="/"then line=OF.lang.fill("Spare - @",who)elseif c=="G"then line=OF.lang.fill("Gutter ball - @",who)elseif c=="H"then line=OF.lang.fill("@ takes over from the house",who)elseif tonumber(c)~=nil then line=OF.lang.fill("@ pins - @",c,who)end
if line~=nil then J.line(H,sw,y+6,line,(c=="X"or c=="/")and"gold"or"info","ink")end
end
if not mine and t.ph=="A"and t.cpuSeat~=nil and t.bowler==t.cpuSeat and not ai
and OF.util.asks(H,"labelled_bar")then
local a=aq(me.sp,v)if a~=nil then
H.labelled_bar(floor(sw/2-120),floor(sh*0.78),240,a.power,a.power>0.85 and"warn"or"accent",
OF.lang.fill("Power - @",O(ae,t.bowler)),{h=8,figure=string.format("%.0f%%",floor(a.power*100+0.5))})end
end
if mine and OF.util.asks(H,"labelled_bar")then
local b3=floor(sw/2-120)H.labelled_bar(b3,floor(sh*0.78),240,me.power,me.power>0.85 and"warn"or"accent",OF.lang.t("Power"),{h=8,figure=string.format("%.0f%%",floor(me.power*100+0.5))})
local b4=me.curve==0 and OF.lang.t("straight")or(me.curve>0 and OF.lang.fill("right @",tostring(floor(me.curve*4)))or OF.lang.fill("left @",tostring(floor(-me.curve*4))))H.labelled_bar(b3,floor(sh*0.78)+38,240,(me.curve+1)/2,"info",OF.lang.t("Hook"),{h=6,figure=b4})
local line=me.slope==0 and OF.lang.t("straight")or OF.lang.fill("@",string.format("%+.0f",floor(me.slope*1000/6)))H.labelled_bar(b3,floor(sh*0.78)+72,240,(me.slope/G.SLOPE_MOST+1)/2,"info",OF.lang.t("Line"),{h=6,figure=line})end
local sy=floor(sh*0.24)for s=1,4 do
if t.inGame[s]or(t.ph=="L"and ae[s]~=nil)then
sy=G.draw_sheet(H,floor(sw*0.03),sy,O(ae,s),t.rolls[s]or{},t.bowler==s and t.ph=="A")end
end
J.card(H,sw,sh,OF.lang.t("Coins for a game"),{{OF.lang.t("90 pins: 1 coin")},{OF.lang.t("150 pins: 4 coins")},{OF.lang.t("210 pins: 8 coins")},{OF.lang.t("250 pins: 10 coins")},{OF.lang.t("Arcade coins: 50 a day at most"),"mute"}},sh*0.5)if mine then
H.hints({{"move",OF.lang.t("Across")},{"camera",OF.lang.t("Line, hook")},{"jump",OF.lang.t("Hold, let go")}})elseif t.ph=="L"or t.ph=="O"then
local L=G.CPU[t.cpuLvl or 0]H.hints({{"jump",OF.lang.t("Start")},{"crouch",L~=nil and OF.lang.fill("House: @",OF.lang.t(L.name))or OF.lang.t("House: off")},{"use",OF.lang.t("Step off")}})else
H.hints({{"use",OF.lang.t("Step off")}})end
end
function N.watch(cE,bI)
local k=G.lane_of(cE.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.ph=="L"then return end
local H,cF,cG=J.hud_begin()if H==nil then return end
local _,total=G.score(t.rolls[t.bowler]or{})J.watch_plate(H,cF,cG,O(G.with_house(bI,t),t.bowler),OF.lang.fill("@ pins",tostring(total)))end
N.host_ask=G.host_ask
N.host_frame=G.host_frame
N.tick=G.tick
J.register_kind(N)
function G.ready()return true
end
