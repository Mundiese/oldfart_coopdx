OF=OF or{}
OF.darts=OF.darts or{}
local G=OF.darts
local J=OF.machines
local floor,aT,min,aI,bn,ag,ba,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.pi
G.DIM={rDo=40,rDi=38.1,rTo=25.2,rTi=23.3,rBo=3.74,rBi=1.5,rNum=52,cy=150,boardZ=14,panelHalf=74,panelLo=28,panelHi=306,oche=300,wait=392,dispY=74}
local D=G.DIM
G.ORDER={20,1,18,4,13,6,10,15,2,17,3,19,7,16,8,11,14,9,12,5}G.BOARDS=4
G.KEY="ofDt"G.GAMES={"H","3","C","R"}G.GAME_NAME={H="Highscore",["3"]="301",C="Cricket",R="Round the Clock"}G.VISITS=8
G.ROUND_MOST=20
G.SWING=40
G.BAND={0.63,0.72}G.SCATTER=1.6
G.SWAY_BASE=2.4
G.SWAY_HELD=0.33
G.FLY=12
G.GAP_LEAST=24
G.HOST_GAP=6
G.NEXT_FRAMES=45
G.OVER_SECS,G.LEFT_SECS,G.EMPTY_SECS=10,3,6
G.AIM_SPEED,G.AIM_FINE=0.75,0.25
G.PAY={{600,10},{520,8},{450,6},{380,4},{300,3},{220,2},{150,1}}G.WIN_COINS=2
G.CRICKET={20,19,18,17,16,15,25}G.SOUNDS={throw={file="sound/of_cs_throw.ogg",gain=0.7,fallback="SOUND_ACTION_SPIN"},hit={file="sound/of_cs_hit.ogg",gain=0.9,fallback="SOUND_GENERAL_BOX_LANDING"},treble={file="sound/of_cs_treble.ogg",gain=0.9,fallback="SOUND_MENU_CHANGE_SELECT"},bull={file="sound/of_cs_bull.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},miss={file="sound/of_cm_gutter.ogg",gain=0.6,fallback="SOUND_MENU_CAMERA_BUZZ"},bust={file="sound/of_cs_buzzer.ogg",gain=0.8,fallback="SOUND_MENU_CAMERA_BUZZ"},win={file="sound/of_cs_fanfare.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}
function G.score_at(x,y)
local r=aI(x*x+y*y)if r<=D.rBi then return 50,2,25,"B"end
if r<=D.rBo then return 25,1,25,"B"end
if r>D.rDo then return 0,0,0,"M"end
local a=math.atan(x,y)*180/pi
if a<0 then a=a+360 end
local aG=G.ORDER[floor((a+9)/18)%20+1]if r>=D.rDi then return aG*2,2,aG,"D"end
if r>=D.rTi and r<=D.rTo then return aG*3,3,aG,"T"end
return aG,1,aG,"S"end
function G.call(x,y)
local v,cs,bo,aJ=G.score_at(x,y)if aJ=="M"then return"M",0 end
if aJ=="B"then return v==50 and"BULL"or"25",v end
if aJ=="T"then return"T"..bo,v end
if aJ=="D"then return"D"..bo,v end
return tostring(bo),v
end
local bp={}for k,n in ipairs(G.CRICKET)do bp[n]=k end
G.CRI=bp
G.KEYS={"ofDt1","ofDt2","ofDt3","ofDt4","ofDt5","ofDt6","ofDt7","ofDt8","ofDt9","ofDt10","ofDt11","ofDt12","ofDt13","ofDt14","ofDt15","ofDt16"}
local function aU(n)return G.KEYS[n]or(G.KEY..n)end
local function aK(t,s)
local bq=t.scores[s]if t.game=="C"then
bq=bq or{marks={0,0,0,0,0,0,0},pts=0}return table.concat(bq.marks)..":"..bq.pts
end
return tostring(bq or 0)end
function G.pack(t)
local bQ,cb,aL={},{},{}for s=1,4 do
bQ[s]=t.inGame[s]and"1"or"-"cb[s]=aK(t,s)end
for k,d in ipairs(t.darts)do aL[k]=string.format("%.0f,%.0f",d[1],d[2])end
local cc=t.cpuAim~=nil and string.format("%.0f,%.0f",t.cpuAim.x*10,t.cpuAim.y*10)or"-"return string.format("%.0f|%s|%s|%s|%.0f|%.0f|%s|%s|%s|%.0f:%.0f|%s",t.ser%1000,t.ph,t.game,table.concat(bQ),t.thrower or 0,t.round or 0,#aL>0 and table.concat(aL,";")or"-",table.concat(cb,","),t.said or"-",t.cpuLvl or 0,t.cpuSeat or 0,cc)end
function G.parse(s)if type(s)~="string"then return nil end
local f={}for part in string.gmatch(s.."|","([^|]*)|")do f[#f+1]=part end
if#f<9 then return nil end
local t={ser=tonumber(f[1]),ph=f[2],game=f[3],inGame={},thrower=tonumber(f[5])or 0,round=tonumber(f[6])or 0,darts={},scores={},said=f[9]}if t.ser==nil or G.GAME_NAME[t.game]==nil then return nil end
for s=1,4 do t.inGame[s]=string.sub(f[4],s,s)=="1"end
local ct,cu=string.match(f[10]or"","^(%d+):(%d+)$")t.cpuLvl,t.cpuSeat=tonumber(ct)or 0,tonumber(cu)or 0
if t.cpuSeat==0 then t.cpuSeat=nil end
local cd,cv=string.match(f[11]or"","^(%-?%d+),(%-?%d+)$")if cd~=nil then t.cpuAim={x=tonumber(cd)/10,y=tonumber(cv)/10}end
if f[7]~="-"then
for x,y in string.gmatch(f[7],"(%-?%d+),(%-?%d+)")do t.darts[#t.darts+1]={tonumber(x),tonumber(y)}end
end
local k=0
for part in string.gmatch(f[8]..",","([^,]*),")do
k=k+1
if k<=4 then
if t.game=="C"then
local m,p=string.match(part,"^(%d%d%d%d%d%d%d):(%d+)$")
local bb={}for i=1,7 do bb[i]=m~=nil and tonumber(string.sub(m,i,i))or 0 end
t.scores[k]={marks=bb,pts=tonumber(p)or 0}else
t.scores[k]=tonumber(part)or 0
end
end
end
return t
end
local V={}G.V=V
function G.view(k)
local v=V[k]if v==nil then
v={}V[k]=v
end
local raw=gGlobalSyncTable[aU(k)]if raw~=v.raw then
v.raw=raw
local t=G.parse(raw)if t~=nil then
local was=v.t
if was==nil or was.ser~=t.ser then v.changedAt=J.now()end
if was~=nil and#t.darts>#was.darts and t.thrower==was.thrower then
v.flyAt,v.flyDart=J.now(),t.darts[#t.darts]end
v.t=t
end
end
return v
end
local function ah(game)if game=="3"then return 301 end
if game=="R"then return 1 end
if game=="C"then return{marks={0,0,0,0,0,0,0},pts=0}end
return 0
end
function G.apply(t,s,v,a4,aV)
local g=t.game
if g=="H"then
t.scores[s]=(t.scores[s]or 0)+v
return nil
end
if g=="3"then
local left=(t.scores[s]or 301)-v
if left<0 then return"bust"end
t.scores[s]=left
if left==0 then return"win"end
return nil
end
if g=="R"then
local want=t.scores[s]or 1
if want<=20 and aV==want then
want=min(21,want+aT(1,a4))elseif want==21 and aV==25 then
want=22
end
t.scores[s]=want
return want==22 and"win"or nil
end
local i=bp[aV]
local sc=t.scores[s]if i==nil or a4==0 then return nil end
local bd=sc.marks[i]+a4
local bf=aT(0,bd-3)sc.marks[i]=min(3,bd)if bf>0 then
local open=false
for o=1,4 do
if o~=s and t.inGame[o]and t.scores[o]~=nil and t.scores[o].marks[i]<3 then open=true end
end
if open then sc.pts=sc.pts+bf*(aV==25 and 25 or aV)end
end
local all=true
for k=1,7 do if sc.marks[k]<3 then all=false end end
if all then
for o=1,4 do
if o~=s and t.inGame[o]and t.scores[o]~=nil and t.scores[o].pts>sc.pts then return nil end
end
return"win"end
return nil
end
function G.closed(ce)
local n=0
if type(ce)~="table"then return 0 end
for k=1,7 do if ce.marks[k]>=3 then n=n+1 end end
return n
end
function G.leader(t)
local best,cf=nil,-1
for _,s in ipairs(t.order)do
local br=t.scores[s]
local v
if t.game=="3"then v=1000-(br or 301)elseif t.game=="C"then v=G.closed(br)*1000+(br~=nil and br.pts or 0)else v=br or 0 end
if v>cf then best,cf=s,v end
end
return best
end
local Hs={}G.Hs=Hs
G.live={}
local function T(k,game)
local t={k=k,ser=(Hs[k]~=nil and Hs[k].ser or 0)+1,ph="L",game=game or(Hs[k]~=nil and Hs[k].game)or"H",inGame={},order={},cur=0,thrower=0,round=0,darts={},scores={},said="-",visits={},phAt=J.now(),lastDart=-100,cpuLvl=Hs[k]~=nil and Hs[k].cpuLvl or G.CPU_DEFAULT,cpuSeat=nil}Hs[k]=t
return t
end
function G.publish(k)
local t=Hs[k]if t==nil then return false end
t.ser=t.ser+1
t.phAt=J.now()
OF.util.publish(aU(k),G.pack(t))return true
end
local ay,ap={},{}
function G.spot_of(k)if ay[k]==nil then
for _,row in ipairs(J.SPOTS)do
if row.kind=="darts"and row.key=="darts"..k then ay[k]=row.n;ap[row.n]=k end
end
end
return ay[k]end
function G.board_of(n)if ap[n]==nil then for k=1,G.BOARDS do G.spot_of(k)end end
return ap[n]end
function G.seated(k)
local out={}
local cg=G.def
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and cg.act~=nil then
local an,bs=J.station_of(i)if an~=nil and an==G.spot_of(k)and out[bs]==nil then out[bs]=i end
end
end
return out
end
function G.seated_cpu(k)
local out=G.seated(k)
local t=Hs[k]if t~=nil and t.cpuSeat~=nil and t.ph~="L"and out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
local function U(t,bt)for _=1,#t.order do
t.cur=t.cur%#t.order+1
local s=t.order[t.cur]if bt[s]~=nil and(t.game~="H"or(t.visits[s]or 0)<G.VISITS)then return s end
end
return nil
end
local function av(list,name)
local cw=OF.rng
local n=#list
if n<2 then return list end
local k=(cw~=nil and type(cw.int)=="function")and cw.int(name,0,n-1)or(math.random(1,n)-1)
local out={}for i=1,n do out[i]=list[(i-1+k)%n+1]end
return out
end
G.random_rotate=av
function G.host_start(k)
local aj=G.seated(k)
local t=T(k,Hs[k]~=nil and Hs[k].game or"H")for s=1,4 do
if aj[s]~=nil then
t.inGame[s]=true
t.order[#t.order+1]=s
t.scores[s]=ah(t.game)t.visits[s]=0
end
end
if#t.order==0 then return false end
if#t.order==1 and(t.cpuLvl or 0)>0 then
for s=1,4 do
if t.cpuSeat==nil and aj[s]==nil then
t.cpuSeat=s
t.inGame[s]=true
t.order[#t.order+1]=s
t.scores[s]=ah(t.game)t.visits[s]=0
end
end
aj=G.seated_cpu(k)end
t.order=G.random_rotate(t.order,"mcdarts")t.cur=0
t.round=1
t.thrower=U(t,aj)or 0
t.turnStart=t.scores[t.thrower]t.ph,t.said="A","-"G.live[k]=true
G.publish(k)return true
end
local function finish(t,ak,O)t.ph="O"t.winner=O
if t.game=="H"then
for _,s in ipairs(t.order)do
local li,score=ak[s],t.scores[s]or 0
if li~=nil and li>=0 and score>0 then
if OF.util.asks(OF.cabinet,"host_hi")then pcall(OF.cabinet.host_hi,"darts",li,score)end
for _,step in ipairs(G.PAY)do
if score>=step[1]then J.pay(li,step[2])break end
end
end
end
O=#t.order>1 and G.leader(t)or nil
end
if O~=nil then t.said="W"..O end
if O~=nil and#t.order>=2 and t.cpuSeat==nil and ak[O]~=nil and ak[O]>=0 and t.game~="H"then
J.pay(ak[O],G.WIN_COINS)end
end
local function aW(k,t,ad)
local s=t.thrower
t.visits[s]=(t.visits[s]or 0)+1
local bZ=t.cur==#t.order
if t.game=="H"then
local done=true
for _,o in ipairs(t.order)do
if ad[o]~=nil and(t.visits[o]or 0)<G.VISITS then done=false end
end
if done then finish(t,ad,nil)return end
elseif bZ and t.round>=G.ROUND_MOST then
finish(t,ad,G.leader(t))return
end
local bg=U(t,ad)if bg==nil then finish(t,ad,G.leader(t))return end
if t.cur==1 or#t.order==1 then t.round=t.round+1 end
t.thrower=bg
t.turnStart=type(t.scores[bg])=="number"and t.scores[bg]or nil
t.darts={}t.ph="A"end
function G.host_dart(k,ae,xq,yq)
local t=Hs[k]if t==nil or t.ph~="A"or t.thrower~=ae or#t.darts>=3 then return false end
local f=J.now()if f-(t.lastDart or-100)<G.HOST_GAP then return false end
if bn(xq)>900 or bn(yq)>900 then return false end
t.lastDart=f
t.darts[#t.darts+1]={xq,yq}
local x,y=xq/10,yq/10
local call,v=G.call(x,y)
local _,b_,ch=G.score_at(x,y)
local bu=G.apply(t,ae,v,b_,ch)if bu=="bust"then
t.scores[ae]=t.turnStart or t.scores[ae]t.said="X"..ae
t.ph="N"elseif bu=="win"then
local bw=G.seated_cpu(k)t.said=call..ae
finish(t,bw,ae)else
t.said=call..ae
if#t.darts>=3 then t.ph="N"end
end
G.publish(k)return true
end
function G.host_ask(g,c6,n,b0,aM,a,b)
local k=G.board_of(n)if k==nil then return false end
local t=Hs[k]or T(k)if aM=="game"then
if t.ph~="L"and t.ph~="O"then return false end
local g2=G.GAMES[floor(a)]if g2==nil then return false end
if t.ph=="O"then t=T(k,g2)end
t.game=g2
G.publish(k)return true
end
if aM=="start"then
if t.ph~="L"and t.ph~="O"then return false end
return G.host_start(k)end
if aM=="cpu"then
if t.ph~="L"and t.ph~="O"then return false end
if t.ph=="O"then t=T(k,t.game)end
t.cpuLvl=((t.cpuLvl or 0)+1)%(#G.CPU+1)G.publish(k)return true
end
if aM=="dart"then return G.host_dart(k,b0,floor(a)-1000,floor(b)-1000)end
return false
end
local az,aX=0,false
function G.host_frame()
local f=J.now()if not aX then
aX=true
for k=1,G.BOARDS do
if Hs[k]==nil then
T(k)G.publish(k)end
end
end
for k in pairs(G.live)do
local t=Hs[k]if t.ph=="N"and f-t.phAt>=G.NEXT_FRAMES then
aW(k,t,G.seated_cpu(k))G.publish(k)end
G.cpu_frame(k,t,f)end
if f-az<15 and f>=az then return end
az=f
for k=1,G.BOARDS do
if Hs[k]==nil then T(k);G.publish(k)end
if Hs[k].ph=="L"then G.live[k]=nil else G.live[k]=true end
end
for k=1,G.BOARDS do
local t=Hs[k]if G.house_takeover(k,t)then G.publish(k)end
if t.ph~="L"then
local al=G.seated_cpu(k)
local aA=false
for s=1,4 do if al[s]~=nil and al[s]>=0 and t.inGame[s]then aA=true end end
if t.ph=="O"then
if f-t.phAt>G.OVER_SECS*30 or not aA then
T(k,t.game)G.publish(k)end
elseif not aA then
t.emptyAt=t.emptyAt or f
if f-t.emptyAt>G.EMPTY_SECS*30 then
T(k,t.game)G.publish(k)end
else
t.emptyAt=nil
if t.ph=="A"and al[t.thrower]==nil then
t.goneAt=t.goneAt or f
if f-t.goneAt>G.LEFT_SECS*30 then
t.goneAt=nil
t.darts={}
local bR=U(t,al)if bR==nil then T(k,t.game)else t.thrower=bR end
G.publish(k)end
else
t.goneAt=nil
end
end
end
end
end
G.CPU={{name="Easy",sigma=13,think=40},{name="Normal",sigma=6,think=34},{name="Hard",sigma=3.5,think=28},}G.CPU_DEFAULT=2
G.HOUSE_SHOW=28
function G.wedge(bS,r)if bS==25 then return 0,0 end
for i,n in ipairs(G.ORDER)do
if n==bS then
local a=(i-1)*18*pi/180
return r*ag(a),r*ba(a)end
end
return 0,0
end
local ab=(D.rBo+D.rTi)/2
local X=(D.rTi+D.rTo)/2
local a5=(D.rDi+D.rDo)/2
G.HIGH_AIM={}do
local r=12345
local function bT()r=(r*1103515245+12345)%2147483648 return(r+0.5)/2147483648 end
local function g()return aI(-2*math.log(bT()))*ba(2*pi*bT())end
for lvl,L in ipairs(G.CPU)do
local best,bv=nil,-1
for _,c in ipairs({{20,X},{19,X},{25,0},{14,X}})do
local ci,cj=G.wedge(c[1],c[2])
local bh=0
for _=1,300 do bh=bh+G.score_at(ci+g()*L.sigma,cj+g()*L.sigma)end
if bh>bv then best,bv={ci,cj},bh end
end
G.HIGH_AIM[lvl]=best
end
end
local function checkout(left,lvl)if left>60 then return G.HIGH_AIM[lvl][1],G.HIGH_AIM[lvl][2]end
if left==50 then return 0,0 end
if left==25 then return 0,(D.rBi+D.rBo)/2 end
if left<=20 then return G.wedge(left,ab)end
if left<=40 and left%2==0 then return G.wedge(left//2,a5)end
if left%3==0 and left<=60 and lvl>=3 then return G.wedge(left//3,X)end
return G.wedge(J.clamp(left-20,1,20),ab)end
function G.house_aim(t,aN,lvl)
local g=t.game
if g=="H"then return G.HIGH_AIM[lvl][1],G.HIGH_AIM[lvl][2]end
if g=="3"then return checkout(t.scores[aN]or 301,lvl)end
if g=="R"then
local want=t.scores[aN]or 1
if want>=21 then return 0,0 end
return G.wedge(want,ab)end
local ck=t.scores[aN]
local rr=lvl>=2 and X or ab
if ck~=nil then
for i,bU in ipairs(G.CRICKET)do
if ck.marks[i]<3 then return G.wedge(bU,bU==25 and 0 or rr)end
end
for i,bV in ipairs(G.CRICKET)do
for o=1,4 do
if o~=aN and t.inGame[o]and t.scores[o]~=nil and t.scores[o].marks[i]<3 then
return G.wedge(bV,bV==25 and 0 or rr)end
end
end
end
return 0,0
end
function G.cpu_frame(k,t,f)if t==nil or t.ph~="A"or t.cpuSeat==nil or t.thrower~=t.cpuSeat or#t.darts>=3 then
if t~=nil then t.cpuPlan=nil end
return
end
local L=G.CPU[t.cpuLvl or 0]if L==nil then return end
local key=t.round..":"..t.thrower..":"..#t.darts
local bW=t.cpuPlan
if bW==nil or bW.key~=key then
bW={key=key,at=f}t.cpuPlan=bW
end
if bW.aimAt==nil then
if f-bW.at<L.think then return end
local cx,cy=G.house_aim(t,t.cpuSeat,t.cpuLvl)t.cpuAim={x=floor(cx*10+0.5)/10,y=floor(cy*10+0.5)/10}bW.aimAt=f
G.publish(k)return
end
if f-bW.aimAt<G.HOUSE_SHOW then return end
local a=t.cpuAim or{x=0,y=0}
local x=a.x+J.gauss("mcdartshouse")*L.sigma
local y=a.y+J.gauss("mcdartshouse")*L.sigma
t.cpuAim=nil
t.cpuPlan=nil
if not G.host_dart(k,t.cpuSeat,J.clamp(floor(x*10+0.5),-890,890),J.clamp(floor(y*10+0.5),-890,890))then
G.publish(k)end
end
function G.house_takeover(k,t)if t==nil or t.cpuSeat==nil or(t.ph~="A"and t.ph~="N")or t.thrower==t.cpuSeat then return false end
local aY=G.seated(k)
local s=t.cpuSeat
local to=aY[s]~=nil and s or nil
if to==nil then
for s2=1,4 do if to==nil and aY[s2]~=nil and not t.inGame[s2]then to=s2 end end
if to==nil then return false end
t.inGame[to],t.inGame[s]=true,false
t.scores[to],t.scores[s]=t.scores[s],nil
t.visits[to],t.visits[s]=t.visits[s],nil
for i,q in ipairs(t.order)do if q==s then t.order[i]=to end end
end
t.cpuSeat,t.cpuPlan,t.cpuAim=nil,nil,nil
t.said="H"..to
return true
end
local P={key="darts",name="Darts",word="Play darts",body="of_cs_board_geo",col="of_cs_board_col",still_at_rest=true,seats={{-78,D.wait,180},{-26,D.wait,180},{26,D.wait,180},{78,D.wait,180}},labelUp=230,sounds=G.SOUNDS,}G.def=P
local function ai(me)return G.board_of(me.n)end
function P.start(me)me.ax,me.ay,me.power,me.swing,me.sent=0,0,0,0,0
me.charging,me.waitRelease=false,true
me.aimFrames,me.breath,me.breathAt=0,0,-1000
me.pick=1
end
function P.stop(me)J.stream("-",0,true)end
function G.sway(me,f)
local b1=(me.aimFrames or 0)/30
local amp=G.SWAY_BASE+aT(0,min(1,(b1-2)/3))*2.0
local bx=me.breath or 0
if bx>0 then amp=amp*(bx<=45 and G.SWAY_HELD or 1.6)end
local tt=f/30
return amp*0.9*(0.94*ag(tt*1.7)+0.34*ag(tt*4.3+0.7)),amp*(0.94*ag(tt*2.3+1.1)+0.34*ag(tt*5.9+2.3))end
local function aO()
local u=1-math.random()return aI(-2*math.log(u))*ba(2*pi*math.random())end
G.gauss=aO
function G.landing(cz,cA,p)
local dy=-(0.675-p)*24
local x,y=cz,cA+dy
local am=G.SCATTER
if p<G.BAND[1]or p>G.BAND[2]then
local off=(p<G.BAND[1]and G.BAND[1]-p or p-G.BAND[2])*10
am=am+min(1.8,0.4+off)end
x=x+aO()*am
y=y+aO()*am
return x,y
end
function P.frame(m,me,aZ)
local k=ai(me)if k==nil then return end
local v=G.view(k)
local t=v.t
if t==nil then return end
local A,Zt=A_BUTTON or 0x8000,Z_TRIG or 0x2000
local N,bz=aZ.pressed,aZ.down
local aw=OF.util.has_flag(bz,A)if me.waitRelease and not aw then me.waitRelease=false end
local f=J.now()if t.ph=="L"or t.ph=="O"then
me.charging,me.power=false,0
local b2=aZ.stickY
local step=0
if b2>40 and not me.stickHeld then step=-1 elseif b2<-40 and not me.stickHeld then step=1 end
me.stickHeld=bn(b2)>40
if OF.util.has_flag(N,U_CBUTTONS or 0x0008)then step=-1 end
if OF.util.has_flag(N,D_CBUTTONS or 0x0004)then step=1 end
if step~=0 then
local bi=1
for i,g in ipairs(G.GAMES)do if g==t.game then bi=i end end
bi=(bi-1+step)%#G.GAMES+1
J.ask("game",bi,0)end
if OF.util.has_flag(N,A)and not me.waitRelease then
me.waitRelease=true
J.ask("start",0,0)end
if OF.util.has_flag(N,Zt)then J.ask("cpu",1,0)end
return
end
if me.fly~=nil then
me.fly.t=me.fly.t+1
if me.fly.t>=G.FLY then
local d=me.fly
me.fly=nil
local call,c5=G.call(d.x,d.y)me.pending={x=d.x,y=d.y,at=f,ser=t.ser,call=call}J.ask("dart",floor(d.x*10+0.5)+1000,floor(d.y*10+0.5)+1000)
local _,b3=G.score_at(d.x,d.y)
local name=call=="M"and"miss"or((call=="BULL"or call=="25")and"bull"or(b3==3 and"treble"or"hit"))me.heard=name
J.sound(me.sp,name,d.x,D.cy+d.y,D.boardZ)end
end
if me.pending~=nil and(t.ser~=me.pending.ser or f-me.pending.at>60)then me.pending=nil end
local mine=t.ph=="A"and t.thrower==me.seat and#t.darts<3
if not mine then
me.charging,me.power,me.aimFrames=false,0,0
if t.inGame[me.seat]then me.lastPress=f end
if OF.util.asks(OF.input,"freeze")then OF.input.freeze(m)end
return
end
if me.turnSer~=t.ser then me.turnSer,me.turnAt=t.ser,f end
local room=D.rNum
me.ax=J.clamp(me.ax+aZ.stickX/64*G.AIM_SPEED,-room,room)me.ay=J.clamp(me.ay+aZ.stickY/64*G.AIM_SPEED,-room,room)if OF.util.has_flag(N,L_CBUTTONS or 0x0002)then me.ax=me.ax-G.AIM_FINE end
if OF.util.has_flag(N,R_CBUTTONS or 0x0001)then me.ax=me.ax+G.AIM_FINE end
if OF.util.has_flag(N,U_CBUTTONS or 0x0008)then me.ay=me.ay+G.AIM_FINE end
if OF.util.has_flag(N,D_CBUTTONS or 0x0004)then me.ay=me.ay-G.AIM_FINE end
me.aimFrames=(me.aimFrames or 0)+1
if OF.util.has_flag(bz,Zt)then
if OF.util.has_flag(N,Zt)then me.breath=0 end
me.breath=(me.breath or 0)+1
else
me.breath=0
end
local a6=me.fly~=nil or me.pending~=nil or f-(me.lastThrow or-100)<G.GAP_LEAST
if not a6 and J.shot_due(me,math.max(me.turnAt or f,me.lastThrow or-1000))then
local wx,wy=G.sway(me,f)
local p=me.charging and me.power or(0.35+math.random()*0.2)
local x,y=G.landing(me.ax+wx,me.ay+wy,p)me.fly={x=x,y=y,t=0,hx=14}me.lastThrow,me.thrownAt=f,f
me.aimFrames,me.charging,me.power=0,false,0
me.waitRelease=aw
J.sound(me.sp,"throw",10,120,D.oche)return
end
if aw and not me.waitRelease and not a6 then
if not me.charging then me.charging,me.swing=true,0 end
me.swing=me.swing+1
local q=(me.swing%(G.SWING*2))/G.SWING
me.power=q<=1 and q or 2-q
elseif me.charging then
me.charging=false
me.waitRelease=aw
if me.power>=0.05 and not a6 then
local cB,cC=G.sway(me,f)
local x,y=G.landing(me.ax+cB,me.ay+cC,me.power)me.fly={x=x,y=y,t=0,hx=14}me.lastThrow,me.thrownAt=f,f
me.aimFrames=0
J.sound(me.sp,"throw",10,120,D.oche)end
me.power=0
end
if f-(me.sent or 0)>=3 then
me.sent=f
local cD,cE=G.sway(me,f)J.stream(string.format("%.0f,%.0f,%.0f",floor((me.ax+cD)*10),floor((me.ay+cE)*10),floor(me.power*100)),0)end
end
local ao={}
function P.hear(bA,bB,from,d,sn,t)
local key="dt"..bA.n
if d=="-"then ao[bA.n]=nil J.track_drop(key)return end
local x,y,p=string.match(d,"^(%-?%d+),(%-?%d+),(%d+)$")if x==nil then return end
if ao[bA.n]==nil or ao[bA.n].seat~=bB then J.track_drop(key)end
ao[bA.n]={seat=bB,x=tonumber(x)/10,y=tonumber(y)/10,power=tonumber(p)/100,at=J.now()}J.track_put(key,t,tonumber(x)/10,tonumber(y)/10,tonumber(p),0)end
local function aF(v,t,now)
local hv=v.house
local key=t.round..":"..t.thrower..":"..#t.darts
if hv==nil or hv.key~=key then
local aP=t.darts[#t.darts]hv={key=key,x=aP~=nil and aP[1]/10 or 0,y=aP~=nil and aP[2]/10 or-30,f=-1,t0=now}v.house=hv
end
if hv.f~=now then
hv.f=now
local tx,ty
if t.cpuAim~=nil then
tx,ty=t.cpuAim.x,t.cpuAim.y
else
local u=(now-hv.t0)/30
tx,ty=9*ag(u*1.3),6+7*ag(u*0.9+1)end
hv.x=hv.x+(tx-hv.x)*0.16
hv.y=hv.y+(ty-hv.y)*0.16
end
local cl=now/30
return hv.x+0.6*ag(cl*1.7)*0.9,hv.y+0.6*ag(cl*2.3+1.1)end
function P.stand(m,b4,b5)
local k=G.board_of(b4.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.thrower~=b5 or(t.ph~="A"and t.ph~="N")then return nil end
local cF,_,wz=J.to_world(b4,-10,0,D.oche+16)return cF,wz,(b4.yaw+0x8000)%0x10000
end
G.DIGIT_GEO={[0]="of_cs_digit0_geo","of_cs_digit1_geo","of_cs_digit2_geo","of_cs_digit3_geo","of_cs_digit4_geo","of_cs_digit5_geo","of_cs_digit6_geo","of_cs_digit7_geo","of_cs_digit8_geo","of_cs_digit9_geo"}G.DIGIT_X={-13.2,0,13.2}G.DIGIT_Z=10.6
G.FLASH=6
function G.visit_sum(t)
local bC=0
for _,d in ipairs(t.darts)do
local _,v=G.call(d[1]/10,d[2]/10)bC=bC+v
end
return bC
end
function G.readout(t)if t==nil or t.ph=="L"or#t.darts==0 then return nil,false end
local bX=G.visit_sum(t)return bX,bX==180 and string.sub(t.said or"-",1,1)~="X"end
function G.readout_digits(aH,big,bH)if aH==nil or(big and(bH//G.FLASH)%2==1)then return nil,nil,nil end
local h,te,o=aH//100%10,aH//10%10,aH%10
return aH>=100 and h or nil,aH>=10 and te or nil,o
end
function G.show_readout(bI,bJ,v,now)
local aQ=bJ.shown
if bJ.readRaw~=v.raw then
bJ.readRaw=v.raw
bJ.readVal,bJ.readBig=G.readout(v.t)end
local d1,d2,d3=G.readout_digits(bJ.readVal,bJ.readBig,now-(v.changedAt or now))for i=1,3 do
local d=d3
if i==1 then d=d1 elseif i==2 then d=d2 end
local o=bJ.digits[i]if J.gone(o)then
o=J.piece(G.DIGIT_GEO[0],bI.x,bI.y,bI.z)bJ.digits[i]=o
J.place(o,bI,G.DIGIT_X[i],D.dispY,G.DIGIT_Z,0,0,0)aQ[i]=false
end
if aQ[i]~=d and o~=nil then
aQ[i]=d
if d==nil then
J.hide(o)else
local id=J.model(G.DIGIT_GEO[d])if id~=nil and OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)end
J.show(o)end
end
end
end
function P.parts(bk)
local cG={darts={},digits={},shown={}}for i=1,3 do cG.darts[i]=J.piece("of_cs_dart_geo",bk.x,bk.y,bk.z)end
cG.sight=J.piece("of_cs_sight_geo",bk.x,bk.y,bk.z)return cG
end
function P.unparts(cH)for _,o in ipairs(cH.darts)do J.drop(o)end
for _,o in pairs(cH.digits or{})do J.drop(o)end
J.drop(cH.sight)end
local function b6(x,y)return floor(((x*7+y*13)%11-5)*120),floor(((x*5-y*3)%9-4)*140)end
local function a_(cI,o,u,x,y)
local hx,hy,hz=14,128,D.oche-6
local cJ,cm,tz=x,D.cy+y,D.boardZ+1
local px=hx+(cJ-hx)*u
local pz=hz+(tz-hz)*u
local py=hy+(cm-hy)*u+ag(u*pi)*16
local dy=(cm-hy)+ba(u*pi)*16*pi
local dz=hz-tz
local bK=floor(math.atan(dy,dz)/pi*0x8000)J.show(o)J.place(o,cI,px,py,pz,0,-bK,0)end
function P.draw(sp,bL,now)
local k=G.board_of(sp.n)if k==nil then return end
local v=G.view(k)
local t=v.t
if t==nil then return end
for i=1,3 do
if J.gone(bL.darts[i])then bL.darts[i]=J.piece("of_cs_dart_geo",sp.x,sp.y,sp.z)end
end
if J.gone(bL.sight)then bL.sight=J.piece("of_cs_sight_geo",sp.x,sp.y,sp.z)end
G.show_readout(sp,bL,v,now)
local me=J.me()
local aa=me~=nil and me.n==sp.n and t.thrower==me.seat
local list={}if t.ph=="A"or t.ph=="N"or t.ph=="O"then
for i,d in ipairs(t.darts)do list[i]={d[1]/10,d[2]/10}end
end
local a7=nil
if aa and me.pending~=nil and#list<3 then list[#list+1]={me.pending.x,me.pending.y}end
local n=#list
local a8=nil
if not aa and v.flyAt~=nil and now-v.flyAt<G.FLY and n>0 then a8=(now-v.flyAt)/G.FLY end
for i=1,3 do
local o=bL.darts[i]
local d=list[i]if aa and me.fly~=nil and i==n+1 then
a7=o
elseif d~=nil then
if a8~=nil and i==n then
a_(sp,o,a8,d[1],d[2])elseif G.score_at(d[1],d[2])==0 and aI(d[1]*d[1]+d[2]*d[2])>D.rDo then
J.show(o)J.place(o,sp,J.clamp(d[1],-60,60),2,D.boardZ+22+i*5,floor(d[1]*900)%0x10000,0x4000,0)else
local ly,lr=b6(d[1],d[2])J.show(o)J.place(o,sp,d[1],D.cy+d[2],D.boardZ+0.5,lr,ly,0)end
else
J.hide(o)end
end
if a7~=nil then a_(sp,a7,me.fly.t/G.FLY,me.fly.x,me.fly.y)end
local sx,sy=nil,nil
if t.ph=="A"and#t.darts<3 then
if aa and me.fly==nil and me.pending==nil then
local cK,cL=G.sway(me,now)sx,sy=me.ax+cK,me.ay+cL
elseif t.cpuSeat~=nil and t.thrower==t.cpuSeat then
sx,sy=aF(v,t,now)elseif not aa then
local h=ao[sp.n]if h~=nil and h.seat==t.thrower and now-h.at<45 then
local x,y=J.track_at("dt"..sp.n)sx,sy=x or h.x,y or h.y
end
end
end
if sx~=nil then
J.show(bL.sight)J.place(bL.sight,sp,sx,D.cy+sy,D.boardZ+1.2,0,0,0)else
J.hide(bL.sight)end
end
function P.camera(me)
local bl=me.sp
local k=ai(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t~=nil and(t.ph=="A"or t.ph=="N")and t.thrower==me.seat then
local cM,py,cN=J.to_world(bl,6,D.cy+8,D.boardZ+190)
local fx,fy,fz=J.to_world(bl,0,D.cy-2,D.boardZ)return cM,py,cN,fx,fy,fz,0.2
end
if t~=nil and(t.ph=="A"or t.ph=="N")then
local cO,py,cP=J.to_world(bl,0,D.cy+24,D.boardZ+330)
local cQ,cR,cS=J.to_world(bl,0,D.cy-6,D.boardZ)return cO,py,cP,cQ,cR,cS,0.12
end
local cT,py,cU=J.to_world(bl,0,300,D.wait+230)
local cV,cW,cX=J.to_world(bl,0,D.cy-30,D.boardZ)return cT,py,cU,cV,cW,cX,0.12
end
function P.pose(m,c7,cY)
local me=J.me()if me~=nil and m.playerIndex==0 and me.thrownAt~=nil and J.now()-me.thrownAt<14 then
return CHAR_ANIM_THROW_LIGHT_OBJECT
end
return CHAR_ANIM_IDLE_HEAD_CENTER
end
local function R(a0,bD)
local b7=a0[bD]if b7==-1 then
local L=G.CPU[a0.cpuLvl or 0]return OF.lang.fill("House (@)",OF.lang.t(L~=nil and L.name or"Normal"))end
local cn=b7~=nil and gNetworkPlayers[b7]or nil
return cn~=nil and cn.name or OF.lang.fill("Seat @",tostring(bD))end
G.seat_name=R
function G.with_house(a1,t)if t==nil or t.cpuSeat==nil or t.ph=="L"then return a1 end
local out={cpuLvl=t.cpuLvl}for cZ,c_ in pairs(a1)do out[cZ]=c_ end
if out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
function G.figure(t,s)
local bM=t.scores[s]if t.game=="C"then
return OF.lang.fill("@ pts",tostring(bM~=nil and bM.pts or 0))elseif t.game=="R"then
local want=bM or 1
if want>=22 then return OF.lang.t("Done")end
return want==21 and OF.lang.t("Next: bull")or OF.lang.fill("Next: @",tostring(want))end
return tostring(bM or 0)end
local b8={[0]=".","/","X","O"}
function G.draw_board(H,x,y,t,a2)
local rows=0
local w=t.game=="C"and 380 or 260
for s=1,4 do
if t.inGame[s]or(t.ph=="L"and a2[s]~=nil)then
rows=rows+1
local aB=t.thrower==s and(t.ph=="A"or t.ph=="N")H.plate(x,y,w,40,{strip=aB and"gold"or"accent",lit=aB})
local name=R(a2,s)if OF.util.asks(H,"fit")then name=H.fit(name,"body",130)or name end
H.text_mid(name,x+12,y+20,"body",aB and"gold"or"ink",255,"left")if t.game=="C"and t.ph~="L"then
local b9=t.scores[s]or{marks={},pts=0}for i=1,7 do
local mk=b8[b9.marks[i]or 0]or"."H.text_mid(mk,x+152+(i-1)*22,y+20,"body",(b9.marks[i]or 0)>=3 and"gold"or"ink2",255,"center")end
H.text_mid(tostring(b9.pts or 0),x+w-14,y+20,"body","gold",255,"right")elseif t.ph~="L"then
H.text_mid(G.figure(t,s),x+w-14,y+20,"body","gold",255,"right")end
y=y+44
end
end
if t.game=="C"and rows>0 then
local bN={"20","19","18","17","16","15","B"}for i=1,7 do H.text_mid(bN[i],x+152+(i-1)*22,y+10,"caption","ink2",255,"center")end
y=y+22
end
return y
end
local function a3(t,bE)
local aR=t.said or"-"if aR=="-"or#aR<2 then return nil end
local who=R(bE,tonumber(string.sub(aR,-1))or 0)
local c=string.sub(aR,1,-2)if c=="X"then return OF.lang.fill("Bust - @",who),"bad"end
if c=="H"then return OF.lang.fill("@ takes over from the house",who),"gold"end
if c=="W"then return OF.lang.fill("@ wins",who),"gold"end
if c=="M"then return OF.lang.fill("Missed - @",who),"info"end
if c=="BULL"then return OF.lang.fill("Bullseye! - @",who),"gold"end
if string.sub(c,1,1)=="T"then return OF.lang.fill("Treble @ - @",string.sub(c,2),who),"gold"end
if string.sub(c,1,1)=="D"then return OF.lang.fill("Double @ - @",string.sub(c,2),who),"accent"end
return OF.lang.fill("@ - @",c,who),"info"end
function P.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local k=ai(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil then return end
local aC=G.with_house(J.occupancy()[me.sp.n]or{},t)
local mine=t.ph=="A"and t.thrower==me.seat and#t.darts<3
local C=OF.cabinet
local top=OF.util.asks(C,"hi_lists")and(C.hi_lists("darts"))[1]or nil
local aD=OF.lang.t(G.GAME_NAME[t.game]or"Darts")
local ax
if t.ph=="L"then ax=aD
elseif t.game=="H"then ax=OF.lang.fill("Visit @ of @",tostring(min(G.VISITS,aT(1,t.round))),tostring(G.VISITS))else ax=OF.lang.fill("Visit @",tostring(aT(1,t.round)))end
local aS=t.inGame[me.seat]and t.scores[me.seat]or nil
local a9=type(aS)=="table"and aS.pts or(t.game=="R"and min(21,aS or 1)-1 or(aS or 0))
local bottom=J.top(H,{label=OF.lang.t("You"),score=a9},{label=top~=nil and top.name or OF.lang.t("Best"),score=top~=nil and top.score or 0},ax)
local aq,aE=nil,"ink"if t.ph=="L"then
aq,aE=OF.lang.fill("@ - stick up/down picks the game, A starts it for everyone here",aD),"gold"elseif t.ph=="O"then
aq,aE=OF.lang.t("Game over - A plays again, the stick picks another game"),"gold"elseif mine then
aq,aE=OF.lang.fill("Your darts: @ left - aim with the stick, Z holds your breath, hold A",tostring(3-#t.darts)),"gold"elseif t.ph=="N"then
aq=OF.lang.t("Collecting the darts...")else
aq=OF.lang.fill("@ to throw",R(aC,t.thrower))end
local y=J.line(H,sw,bottom+10,aq,aE=="gold"and"gold"or"accent",aE)if J.now()-(v.changedAt or 0)<75 or t.ph=="O"then
local line,bO=a3(t,aC)if line~=nil then y=J.line(H,sw,y+6,line,bO,"ink")end
end
if(t.ph=="A"or t.ph=="N")and#t.darts>0 then
local calls={}for i,d in ipairs(t.darts)do
local c,co=G.call(d[1]/10,d[2]/10)calls[i]=c=="M"and"0"or OF.lang.fill("@ (@)",c,tostring(co))end
J.line(H,sw,y+6,table.concat(calls,"   "),"info","ink2")end
if mine and OF.util.asks(H,"labelled_bar")then
local c0=floor(sw/2-130)H.labelled_bar(c0,floor(sh*0.82),260,me.power,(me.power>=G.BAND[1]and me.power<=G.BAND[2])and"gold"or"accent",
OF.lang.t("Throw"),{h=8,figure=string.format("%.0f%%",floor(me.power*100+0.5)),bands={{G.BAND[1],G.BAND[2],"gold"}}})if(me.breath or 0)>0 then
J.line(H,sw,floor(sh*0.82)-64,(me.breath<=45)and OF.lang.t("Holding your breath")or OF.lang.t("Breathe!"),me.breath<=45 and"info"or"bad","ink")end
end
G.draw_board(H,floor(sw*0.03),floor(sh*0.24),t,aC)if t.ph=="L"then
local lines={}for _,g in ipairs(G.GAMES)do
lines[#lines+1]={(g==t.game and"> "or"   ")..OF.lang.t(G.GAME_NAME[g]),g==t.game and"gold"or"ink"}end
J.card(H,sw,sh,OF.lang.t("Pick a game"),lines)else
J.card(H,sw,sh,OF.lang.t("Coins for Highscore"),{{OF.lang.t("150 points: 1 coin")},{OF.lang.t("300 points: 3 coins")},{OF.lang.t("450 points: 6 coins")},{OF.lang.t("600 points: 10 coins")},{OF.lang.fill("Other games: the winner @ coins",tostring(G.WIN_COINS)),"mute"},{OF.lang.t("Arcade coins: 50 a day at most"),"mute"}})end
G.best_board(H,sw,sh)if mine then
H.hints({{"move",OF.lang.t("Aim")},{"crouch",OF.lang.t("Breath")},{"jump",OF.lang.t("Hold, let go")}})elseif t.ph=="L"or t.ph=="O"then
local L=G.CPU[t.cpuLvl or 0]H.hints({{"move",OF.lang.t("Game")},{"jump",OF.lang.t("Start")},{"crouch",L~=nil and OF.lang.fill("House: @",OF.lang.t(L.name))or OF.lang.t("House: off")},{"use",OF.lang.t("Step off")}})else
H.hints({{"use",OF.lang.t("Step off")}})end
end
function G.best_board(H,c1,cp)
local C=OF.cabinet
if not OF.util.asks(C,"hi_lists")then return end
local all,cq=C.hi_lists("darts")
local list,bF=cq,OF.lang.t("Highscore today")if#list==0 then list,bF=all,OF.lang.t("Highscore best")end
local lines={}for i=1,min(3,#list)do lines[#lines+1]={OF.lang.fill("@  @",list[i].name,tostring(list[i].score))}end
if#lines==0 then lines[1]={OF.lang.t("No games yet"),"mute"}end
J.card(H,c1,cp,bF,lines,cp*0.62)end
function P.watch(c2,bP)
local k=G.board_of(c2.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.ph=="L"then return end
local H,c3,c4=J.hud_begin()if H==nil then return end
J.watch_plate(H,c3,c4,R(G.with_house(bP,t),t.thrower),OF.lang.fill("@ - @",OF.lang.t(G.GAME_NAME[t.game]),G.figure(t,t.thrower)))end
function G.tick()if not(OF.util.asks(OF.palace,"here")and OF.palace.here())then return end
local me=J.me()
local cr=J.occupancy()for n in pairs(cr)do
local k=G.board_of(n)if k~=nil then
local v=G.view(k)
local t=v.t
if t~=nil and v.heardSer~=t.ser then
local first=v.heardSer==nil
v.heardSer=t.ser
local c=string.sub(t.said or"-",1,-2)
local bG=J.spot(n)
local mine=me~=nil and me.n==n
if not first and bG~=nil then
local _,big=G.readout(t)
local bj=big and(t.round..":"..t.thrower)or nil
if big and v.big180~=bj then
v.big180=bj
J.sound(bG,"win",0,D.dispY,D.boardZ+40)elseif c=="X"then J.sound(bG,"bust",0,D.cy,D.boardZ+40)elseif c=="W"or(t.ph=="O"and t.winner~=nil)then J.sound(bG,"win",0,D.cy,D.boardZ+40)elseif not mine and v.flyAt~=nil and J.now()-v.flyAt<2 then
local d=t.darts[#t.darts]if d~=nil then
local _,ca,bY=G.score_at(d[1]/10,d[2]/10)
local name=bY==0 and"miss"or(bY==25 and"bull"or(ca==3 and"treble"or"hit"))J.sound(bG,name,d[1]/10,D.cy+d[2]/10,D.boardZ)end
end
end
end
end
end
end
P.host_ask=G.host_ask
P.host_frame=G.host_frame
P.tick=G.tick
J.register_kind(P)
function G.ready()return true
end
