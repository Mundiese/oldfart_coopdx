OF=OF or{}
OF.crookedhand=OF.crookedhand or{}
local G=OF.crookedhand
local K={}
G.K=K
K.KEY="crookedhand"
K.ROLE="seated"
K.ROLE_OUT="out"
K.SEAT_MOST=16
K.TABLE_MOST=4
K.FINAL=5
K.TABLE_KEYS={"ofM_CkT1","ofM_CkT2","ofM_CkT3","ofM_CkT4","ofM_CkT5"}
K.TOUR="ofM_CkTour"
K.BOOK="ofM_CkBook"
K.BET="ofCkBet"
K.PACKET_ACT,K.PACKET_HAND="ckact","ckhand"
K.KINDS="smf"
K.HAND=5
K.LAY_MOST=3
K.CHAMBERS=6
K.CARD_NAME={s="Star",m="Mushroom",f="Red Coin",b="Blue Coin",x="Bob-omb"}
K.CARD_PLURAL={s="Stars",m="Mushrooms",f="Red Coins",b="Blue Coins",x="Bob-ombs"}
K.COUNT_WORD={"One","Two","Three"}
K.CARD_ORDER={s=1,m=2,f=3,b=4,x=5}
K.CARD_SYM={s="star",m="oneup",f="red",b="blue",x="bomb"}
K.CARD_W,K.CARD_L=12.0,17.0
K.CARD_SYM_AT={{0.1083,0.2412,0.7833},{0.0833,0.0706,0.1500},{0.7667,0.8235,0.1500}}
K.CARD_SYM_NUDGE={s={0.0000,0.0433},m={0.0010,0.0090},f={0.0021,0.0004},b={0.0021,0.0004},x={-0.0028,-0.0002}}
K.CARD_CELL={s=0,m=1,f=2,b=3,x=4}
K.CARD_BACK_CELL=5
K.TABLE_TOP=52
K.SEAT_ARC=150
K.SEAT_LEAST=150
K.RIM_IN=22
K.LAMP_UP=250
K.WATCH_OUT=190
K.TABLES_OUT=760
K.MODEL_K=0.25
K.STOOL_TOP=30
K.SEAT_TOP={30,35,31,47,30}
K.SEAT_NEAR=70
K.CARD_K=0.01*1.5
K.TABLECARD_K=K.CARD_K
K.STAND_K=0.25*1.5
K.HAND_AHEAD=46
K.STAND_LEAN=55
K.GUN_K=0.4
K.GUN_MUZZLE=27
K.GUN_BORE=6.8
K.GRIP_ALONG,K.GRIP_UP=3.6,3.2
K.DEAL=75
K.CLAIM=45
K.CALL=36
K.REVEAL=96
K.LIFT=36
K.HANG=66
K.CLICK=52
K.BANG=84
K.WON=150
K.TURN_STOPS={short=20,usual=30,long=45}
K.PRELIM_CAP=6*60*30
K.STANDIN=100
K.STANDIN_THINK=50
K.HIT_LONG=60
K.SHAKE=16
K.CLIP={
sit="of_ls_sit",lose="of_ls_lose",hit="of_ls_hit",win="of_ls_win",
lay="of_cr_lay",call="of_cr_call",lift="of_cr_lift",temple="of_cr_temple",click="of_cr_click",
}
K.LAY_LONG,K.CALL_LONG,K.CLICK_LONG=34,44,48
local floor,min,aP,ao,aA,pi=math.floor,math.min,math.max,math.sin,math.cos,math.pi
local digits="0123456789abcdefghijklmnopqrstuvwxyz"
local function cO(v)return v<0 and 0 or(v>1 and 1 or v)end
local function aQ(v)v=cO(v)return v*v*(3-2*v)end
local function ag()return OF.util.optional("get_global_timer",0)or 0 end
function G.frames()
return floor((OF.gamemodes.since_start()or 0)*30)
end
local function ab()
local eg=gNetworkPlayers[0]
return eg~=nil and eg.globalIndex or nil
end
local function N(g)
if g~=nil and g>=K.STANDIN then return OF.lang.fill("Stand-in @",tostring(g-K.STANDIN))end
local eh=OF.util.local_from_global(g)
local ei=eh~=nil and gNetworkPlayers[eh]or nil
return ei~=nil and ei.name or"?"
end
G.name_of=N
function G.is_true(dS,e3)
return dS==e3 or dS=="b"or dS=="x"
end
function G.claim_words(count,tc)
local n=K.COUNT_WORD[count]or tostring(count)
local kind=count==1 and K.CARD_NAME[tc]or K.CARD_PLURAL[tc]
return OF.lang.t(n).." "..OF.lang.t(kind or"?")
end
local function aR(list,n)
local out={}
for i=1,n do out[i]=tostring(list[i]or 0)end
return table.concat(out)
end
function G.pack(aH)
local n=#aH.seats
local e=aH.event
local cD={}
for i=1,n do cD[i]=tostring(aH.seats[i])end
return table.concat({tostring(aH.serial),aH.phase,tostring(aH.turn),aH.tc,tostring(aH.round),
string.format("%.0f",aH.at),string.format("%.0f",aH.deadline),tostring(aH.claimSeat),
tostring(aH.claimN),tostring(aH.pile),aH.reveal,
string.format("%.0f.%s.%.0f.%.0f.%s",e.n,e.kind,e.actor,e.target,e.res),
aH.shooters,tostring(aH.shotK),table.concat(cD,","),aR(aH.alive,n),
aR(aH.pulls,n),aR(aH.cards,n),tostring(aH.winner)},";")
end
local function aL(s,n)
local out={}
for i=1,n do out[i]=tonumber(string.sub(s,i,i))or 0 end
return out
end
function G.unpack(text)
if type(text)~="string"then return nil end
local f=OF.tablekit.fields(text)
if#f<19 then return nil end
local bu={}
for _,x in ipairs(OF.tablekit.words(f[15]))do
if x~=""then bu[#bu+1]=tonumber(x)or 0 end
end
local n=#bu
local en,kind,actor,target,ej=string.match(f[12],"^(%d+)%.(%a)%.(%d+)%.(%d+)%.(%w*)$")
return{
serial=tonumber(f[1])or 0,phase=f[2],turn=tonumber(f[3])or 1,tc=f[4],
round=tonumber(f[5])or 0,at=tonumber(f[6])or 0,deadline=tonumber(f[7])or 0,
claimSeat=tonumber(f[8])or 0,claimN=tonumber(f[9])or 0,pile=tonumber(f[10])or 0,
reveal=f[11],
event={n=tonumber(en)or 0,kind=kind or"-",actor=tonumber(actor)or 0,
target=tonumber(target)or 0,res=ej or""},
shooters=f[13],shotK=tonumber(f[14])or 0,seats=bu,
alive=aL(f[16],n),pulls=aL(f[17],n),cards=aL(f[18],n),
winner=tonumber(f[19])or 0,
}
end
function G.pack_tour(c_)
return table.concat({tostring(c_.serial),c_.stage,tostring(c_.tables),table.concat(c_.places,","),
string.format("%.0f",c_.capAt)},";")
end
function G.unpack_tour(text)
if type(text)~="string"then return nil end
local f=OF.tablekit.fields(text)
if#f<5 then return nil end
local places={}
for _,x in ipairs(OF.tablekit.words(f[4]))do if x~=""then places[#places+1]=tonumber(x)or 0 end end
return{serial=tonumber(f[1])or 0,stage=f[2],tables=tonumber(f[3])or 1,places=places,
capAt=tonumber(f[5])or 0}
end
local reads={tables={},texts={},tour=nil,tourText=nil}
function G.table_of(n)
local text=gGlobalSyncTable[K.TABLE_KEYS[n]]
if text~=reads.texts[n]then
reads.texts[n]=text
reads.tables[n]=text~=nil and G.unpack(text)or nil
if reads.tables[n]~=nil then reads.tables[n].n=n end
end
return reads.tables[n]
end
function G.tour()
local text=gGlobalSyncTable[K.TOUR]
if text~=reads.tourText then
reads.tourText=text
reads.tour=text~=nil and G.unpack_tour(text)or nil
end
return reads.tour
end
function G.find(g)
if g==nil then return nil end
local order={K.FINAL,1,2,3,4}
for _,n in ipairs(order)do
local dT=G.table_of(n)
if dT~=nil then
for i,s in ipairs(dT.seats)do
if s==g then return n,i,dT end
end
end
end
return nil
end
local function al(ek)
local c=0
for i=1,#ek.seats do if ek.alive[i]==1 then c=c+1 end end
return c
end
G.alive_count=al
function G.moved_on(n,i,e4)
if n==K.FINAL then return false end
local dJ=G.table_of(K.FINAL)
if dJ==nil then return false end
local g=e4.seats[i]
for _,s in ipairs(dJ.seats)do if s==g then return true end end
return false
end
local S={
middle=nil,spots={},rings={},
props=nil,lights={},camera=nil,
lastEv={},hands={},sel={cur=1,picked={},key=nil},
stickHeld=false,betSel=1,watch=nil,snappedTo=nil,
worn={},outSaid=false,askedAt=-999,shakeUntil=0,flashAt={},
}
G.S=S
function G.middle()
if S.middle~=nil then return S.middle end
local y=OF.util.optional("find_floor_height",nil,0,20000,0)
if type(y)~="number"or y<-20000 then return nil end
S.middle={x=0,y=y,z=0}
return S.middle
end
function G.spot(n)
local s=S.spots[n]
if s~=nil then return s end
local c=G.middle()
if c==nil then return nil end
local el=G.tour()
if el==nil then return nil end
local k=el.tables
if n==K.FINAL or k<=1 then
s={x=c.x,y=c.y,z=c.z}
else
local from=(k==2 and pi/2)or(k==3 and pi)or pi/4
local a=from+(n-1)*2*pi/k
s={x=c.x+ao(a)*K.TABLES_OUT,y=c.y,z=c.z+aA(a)*K.TABLES_OUT}
end
S.spots[n]=s
return s
end
function G.seat_radius(count)
return OF.tablekit.ring_radius(count,K.SEAT_ARC,K.SEAT_LEAST)
end
function G.seat(n,i,count)
local c=G.spot(n)
if c==nil then return nil end
local a7=S.rings[n]
if a7==nil then a7={}S.rings[n]=a7 end
return OF.tablekit.ring(a7,c,i,count,G.seat_radius(count))
end
function G.felt(n,i,count,c0,cE,up)
local s=G.seat(n,i,count)
local c=G.spot(n)
if s==nil then return nil end
local eo,ep=ao(s.yaw*pi/0x8000),aA(s.yaw*pi/0x8000)
local e5,e6=-ep,eo
return s.x+eo*cE+e5*c0,c.y+K.TABLE_TOP+(up or 0),s.z+ep*cE+e6*c0,s.yaw
end
function G.watch_spot(n,g,count)
local c=G.spot(n)
if c==nil then return nil end
local a=(((g or 0)%8)+0.5)*2*pi/8
local r=G.seat_radius(count)+K.WATCH_OUT
local ox,oz=ao(a)*r,aA(a)*r
return c.x+ox,c.y,c.z+oz,OF.tablekit.yaw_to(-ox,-oz)
end
local H={
tb={},
tour=nil,
seed=1,serial=0,evSerial=0,
dealt=nil,
}
G.H=H
local function aE(n)
H.seed=(H.seed*48271)%2147483647
return H.seed%aP(1,n)
end
G.roll=aE
local function variant()
return OF.gamemodes.option_now("variant")=="bomb"
end
local function aY()
return(K.TURN_STOPS[OF.gamemodes.option_now("clock")or"usual"]or 30)*30
end
local function aB(e7,kind,actor,target,eq)
H.evSerial=(H.evSerial+1)%100000
e7.event={n=H.evSerial,kind=kind,actor=actor or 0,target=target or 0,res=eq or""}
end
local function R(du,phase,long)
du.phase=phase
du.at=G.frames()
du.deadline=du.at+(long or 0)
end
local function c1(ch,i,force)
if not OF.util.is_host()then return end
local g=ch.seats[i]
local h=ch.hands[i]or""
local key=ch.round..":"..h
if g==nil or g>=K.STANDIN then return end
if ch.told[i]==key and not force then return end
ch.told[i]=key
local li=OF.util.local_from_global(g)
if li==nil then return end
local data={ofp=K.PACKET_HAND,t=ch.n,q=ch.round,h=h==""and"-"or h}
if li==0 then
G.hear_hand(data)
return
end
OF.util.send_to_player(li,OF.packet_stamp(data))
end
local function ci(er)
for i=1,#er.seats do c1(er,i)end
end
local function aI(n)
local dv=H.tb[n]
if dv==nil then
OF.util.publish(K.TABLE_KEYS[n],nil)
return
end
H.serial=(H.serial+1)%100000
dv.serial=H.serial
ci(dv)
OF.util.publish(K.TABLE_KEYS[n],G.pack(dv))
end
local function T()
local dU=H.tour
if dU==nil then OF.util.publish(K.TOUR,nil)return end
H.serial=(H.serial+1)%100000
dU.serial=H.serial
OF.util.publish(K.TOUR,G.pack_tour(dU))
end
local function b6(h)
local cF=OF.tablekit.chars(h)
table.sort(cF,function(a,b)return(K.CARD_ORDER[a]or 9)<(K.CARD_ORDER[b]or 9)end)
return table.concat(cF)
end
local function a2(e8,i)
local g=e8.seats[i]
for _,p in ipairs(H.tour.places)do if p==g then return end end
H.tour.places[#H.tour.places+1]=g
end
local function ad(dV,from,any)
local n=#dV.seats
for step=1,n do
local i=((from-1+step)%n)+1
if dV.alive[i]==1 and(any or dV.cards[i]>0)then return i end
end
return nil
end
G.next_seat=ad
local function aJ(dW,i)
local c=0
for k=1,#dW.seats do
if k~=i and dW.alive[k]==1 and dW.cards[k]>0 then c=c+1 end
end
return c
end
function G.can_call(dw,i)
return dw.phase=="P"and dw.turn==i and dw.claimSeat>0 and dw.claimSeat~=i
end
function G.must_call(dX,i)
return G.can_call(dX,i)and(dX.cards[i]==0 or aJ(dX,i)==0)
end
local bx,aC
bx=function(c2,b7,es)
c2.winner=b7 or 0
c2.shooters,c2.shotK="",0
aB(c2,es or"w",b7 or 0,0,"")
R(c2,"E",K.WON)
end
local function a8(bs)
local list={}
for i=1,#bs.seats do if bs.alive[i]==1 then list[#list+1]=i end end
table.sort(list,function(a,b)
if bs.pulls[a]~=bs.pulls[b]then return bs.pulls[a]<bs.pulls[b]end
return a<b
end)
for k=#list,2,-1 do
bs.alive[list[k]]=0
a2(bs,list[k])
end
for i=1,#bs.seats do bs.hands[i],bs.cards[i]="",0 end
bx(bs,list[1],"t")
end
aC=function(aj,aw)
if al(aj)<=1 then
local w=ad(aj,1,true)
return bx(aj,w)
end
if H.tour.stage=="P"and aj.n~=K.FINAL and G.frames()>=H.tour.capAt then
return a8(aj)
end
local aS={}
for k=1,#K.KINDS do
local e9=string.sub(K.KINDS,k,k)
for _=1,6 do aS[#aS+1]=e9 end
end
aS[#aS+1]="b"
aS[#aS+1]=variant()and"x"or"b"
OF.tablekit.shuffle(aS,aE)
local at=1
for i=1,#aj.seats do
if aj.alive[i]==1 then
aj.hands[i]=b6(table.concat(aS,"",at,at+K.HAND-1))
at=at+K.HAND
else
aj.hands[i]=""
end
aj.cards[i]=#aj.hands[i]
end
local k=aE(#K.KINDS)+1
aj.tc=string.sub(K.KINDS,k,k)
aj.round=aj.round+1
aj.claimSeat,aj.claimN,aj.pile,aj.laid,aj.reveal=0,0,0,"",""
aj.shooters,aj.shotK="",0
if aw==nil or aj.alive[aw]~=1 then aw=ad(aj,aw or 1,true)end
aj.turn=aw
aB(aj,"d",aw,0,aj.tc)
R(aj,"D",K.DEAL)
end
function G.host_open_table(n,bN)
local cj={
n=n,serial=0,phase="D",turn=1,tc="s",round=0,at=0,deadline=0,
claimSeat=0,claimN=0,pile=0,reveal="",laid="",
event={n=0,kind="-",actor=0,target=0,res=""},
shooters="",shotK=0,seats=bN,alive={},pulls={},cards={},hands={},
bullet={},told={},winner=0,
}
for i=1,#bN do
cj.alive[i],cj.pulls[i],cj.cards[i],cj.hands[i]=1,0,0,""
cj.bullet[i]=G.bulletAt or(aE(K.CHAMBERS)+1)
end
H.tb[n]=cj
aC(cj,aE(#bN)+1)
aI(n)
end
function G.host_open(bJ)
local count=#bJ
local k=count<=K.TABLE_MOST and 1 or math.ceil(count/K.TABLE_MOST)
H.tour={serial=0,stage=k==1 and"S"or"P",tables=k,places={},
capAt=k==1 and 0 or G.frames()+K.PRELIM_CAP}
S.spots={}
T()
local bw={}
for t=1,k do bw[t]={}end
for i,g in ipairs(bJ)do
local t=((i-1)%k)+1
bw[t][#bw[t]+1]=g
end
for t=1,k do G.host_open_table(t,bw[t])end
end
local function bO()
local ax={}
for n=1,H.tour.tables do
local dA=H.tb[n]
local g=dA~=nil and dA.winner>0 and dA.seats[dA.winner]or nil
if g~=nil and(g>=K.STANDIN or OF.util.local_from_global(g)~=nil)then ax[#ax+1]=g end
end
if#ax==0 then
H.tour.stage="E"
T()
H.verdict={"Nobody is left at the tables."}
return
end
if#ax==1 then
H.tour.stage="E"
T()
local w=N(ax[1])
H.verdict={OF.lang.fill("@ wins Crooked Hand.",w),w,w}
return
end
H.tour.stage="F"
T()
G.host_open_table(K.FINAL,ax)
end
local function cP(bz,a9)
local c3,c4=false,false
for k=1,#bz.laid do
local et=string.sub(bz.laid,k,k)
if not G.is_true(et,bz.tc)then c3=true end
if et=="x"then c4=true end
end
local cG=bz.claimSeat
local list={}
local cH
if c4 and not c3 and al(bz)>=3 then
cH="X"
list[1]=a9
local n=#bz.seats
for step=1,n-1 do
local i=((a9-1+step)%n)+1
if i~=cG and i~=a9 and bz.alive[i]==1 and bz.cards[i]>0 then list[#list+1]=i end
end
elseif c3 then
cH="F"
list[1]=cG
else
cH="T"
list[1]=a9
end
local s={}
for _,i in ipairs(list)do s[#s+1]=tostring(i)end
bz.shooters,bz.shotK=table.concat(s),0
bz.caught=list[1]
return cH
end
local function X(fa,k)
return tonumber(string.sub(fa.shooters,k,k))
end
G.shooter_of=X
local function aD(ba)
local guard=0
while guard<=#(ba.shooters or"")+1 do
guard=guard+1
ba.shotK=ba.shotK+1
local i=X(ba,ba.shotK)
if i==nil then
local aK=ba.caught
if aK==nil or ba.alive[aK]~=1 then aK=ad(ba,aK or 1,true)end
return aC(ba,aK)
end
if ba.alive[i]==1 then
aB(ba,"r",i,ba.pulls[i]+1,"")
R(ba,"R",K.LIFT+K.HANG)
G.host_pay_bets(ba.seats[i])
return
end
end
end
local function dY(a3)
local i=X(a3,a3.shotK)
if i==nil or a3.alive[i]~=1 then return aD(a3)end
a3.pulls[i]=min(K.CHAMBERS,a3.pulls[i]+1)
local ck=a3.pulls[i]>=a3.bullet[i]
if ck then
a3.alive[i]=0
a3.hands[i],a3.cards[i]="",0
a2(a3,i)
T()
end
aB(a3,"a",i,a3.pulls[i],ck and"B"or"C")
R(a3,"A",ck and K.BANG or K.CLICK)
end
local function c5(aX,i,bits)
if aX.phase~="P"or aX.turn~=i or aX.alive[i]~=1 or aX.cards[i]==0 then return false end
if G.must_call(aX,i)then return false end
local hand=aX.hands[i]
local aF,kept={},{}
bits=floor(tonumber(bits)or 0)
for k=1,#hand do
local eu=string.sub(hand,k,k)
if floor(bits/(2^(k-1)))%2==1 then aF[#aF+1]=eu else kept[#kept+1]=eu end
end
if#aF<1 or#aF>K.LAY_MOST then return false end
for _,fc in ipairs(aF)do
if fc=="x"and#aF>1 then return false end
end
aX.hands[i]=table.concat(kept)
aX.cards[i]=#aX.hands[i]
aX.laid=table.concat(aF)
aX.claimSeat,aX.claimN=i,#aF
aX.pile=aX.pile+#aF
aB(aX,"l",i,#aF,"")
R(aX,"C",K.CLAIM)
return true
end
local function call(c6,i)
if not G.can_call(c6,i)then return false end
aB(c6,"c",i,c6.claimSeat,"")
c6.caller=i
R(c6,"L",K.CALL)
return true
end
function G.host_act(g,n,cl,a,r)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local cQ=H.tb[n]
if cQ==nil then return false end
local i=nil
for k,s in ipairs(cQ.seats)do if s==g then i=k end end
if i==nil then return false end
if cl=="hand"then
c1(cQ,i,true)
return true
end
if r~=nil and r~=cQ.round then return false end
local ok=false
if cl=="lay"then ok=c5(cQ,i,a)
elseif cl=="liar"then ok=call(cQ,i)end
if ok then aI(n)end
if ok then OF.gamemodes.turn_kept(OF.util.local_from_global(g))end
return ok
end
OF.packet_kind(K.PACKET_ACT,{round=true,fields={g="gi",t="int",v="str",a="int?",q="int?"}},
function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bA=OF.util.asked_by(data)
if bA==nil or bA~=data.g then return end
if data.t<1 or data.t>K.FINAL then return end
G.host_act(bA,data.t,data.v,data.a,data.q)
end)
function G.hear_hand(data)
S.hands[data.t]={r=data.q,h=data.h=="-"and""or data.h,at=ag()}
end
OF.packet_kind(K.PACKET_HAND,{round=true,fields={t="int",q="int",h="str"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
G.hear_hand(data)
end)
function G.my_hand(n,ev)
local h=S.hands[n]
if h==nil or ev==nil or h.r~=ev.round then return""end
return h.h
end
local function cI(n,c7,a,r)
local g=ab()
if g==nil then return end
if OF.util.is_host()then
G.host_act(g,n,c7,a,r)
return
end
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_ACT,g=g,t=n,v=c7,a=a,q=r}))
end
G.ask=cI
local function ap(text,g)
if type(text)~="string"or g==nil then return 0 end
local at=g*2+1
local s=string.sub(text,at,at+1)
if#s<2 then return 0 end
return(tonumber(s,36)or 0)
end
G.ledger_get=ap
local function bb(text,g,v)
text=type(text)=="string"and text or""
while#text<g*2+2 do text=text.."00"end
v=aP(0,min(36*36-1,v))
local s=string.sub(digits,floor(v/36)+1,floor(v/36)+1)..string.sub(digits,v%36+1,v%36+1)
return string.sub(text,1,g*2)..s..string.sub(text,g*2+3)
end
G.ledger_set=bb
function G.host_pay_bets(g)
if g==nil then return end
local bP=gGlobalSyncTable[K.BOOK]
local changed=false
for _,ew in ipairs(OF.groups.audience(OF.groups.MODE))do
local np=gNetworkPlayers[ew]
local row=gPlayerSyncTable[ew]
if np~=nil and np.connected and row~=nil and type(row[K.BET])=="string"then
if tonumber(row[K.BET])==g and np.globalIndex~=g then
bP=bb(bP,np.globalIndex,ap(bP,np.globalIndex)+1)
changed=true
end
end
end
if changed then OF.util.publish(K.BOOK,bP)end
end
local mode={
key="crookedhand",
name="Crooked Hand",
blurb="cards face down, a bold claim - and a revolver for whoever is caught",
how="Up to four at a table. Each round one card kind is the table card.\n"
.."Your turn: lay 1 to 3 cards face down - they are all the table card, you say.\n"
.."Or call the one before you a liar. Blue Coins are always true.\n"
.."Caught lying, or calling wrong: put your revolver to your temple and pull.\n"
.."Six chambers, one cartridge, never reloaded. The last one at the table wins.",
aims={[K.ROLE]="Be the last one at your table.",
[K.ROLE_OUT]="Bet on who goes under the gun next."},
minPlayers=2,
maps={"the_plate"},
mods="skybright=5,dark=3",
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
resultsBy="survival",
saysOut=true,
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=1200,
music=SEQ_LEVEL_SPOOKY,
teams=false,
options={
{key="variant",name="Deck",
help="the plain deck, or one Blue Coin swapped for the Bob-omb",
choices={
{key="plain",name="plain",help="six of each kind and two Blue Coins"},
{key="bomb",name="Bob-omb",help="laid alone; turned over, everybody else pulls"},
}},
{key="clock",name="Turn clock",
help="how long a turn may take before it plays itself",
choices={
{key="usual",name="30 seconds",help="time to think"},
{key="short",name="20 seconds",help="quick hands"},
{key="long",name="45 seconds",help="a slow game"},
}},
},
}
G.mode=mode
mode.contract={
syncKeys={"ofM_CkBook","ofM_CkT1","ofM_CkT2","ofM_CkT3","ofM_CkT4","ofM_CkT5",
"ofM_CkTour"},
late="role:"..K.ROLE_OUT,
leaves=function(bQ)G.host_leaves(bQ)end,
death="none",
world="venue",
victory="sit",
afk=false,
endStats={"Pulls survived","Bets won"},
controls={
{button="Stick or D-pad",text="pick a card in your hand"},
{button="A",text="mark the card (up to three)"},
{button="Z",text="lay the marked cards face down"},
{button="B",text="call the last player a liar"},
{button="Stick",text="when out: pick a player, A bets they go under the gun next"},
{button="D-pad up or down",text="when out: watch another table"},
},
rules="Up to four sit at a table, five cards each. A card in the middle is the table card "
.."(Stars, Mushrooms or Red Coins). On your turn lay one to three cards face down - you "
.."claim they are all the table card - or call the player before you a liar. A call turns "
.."their cards over: a Blue Coin always counts as true, anything else that is not the table "
.."card is a lie. If one card lied, the one who laid them is caught; if all were true, the "
.."caller is. Whoever is caught holds their revolver to their head and pulls: six chambers, "
.."one cartridge, never reloaded - a bang and they are out. Every call starts a new deal. "
.."With the Bob-omb deck the Bob-omb is laid alone and counts as true; turned over, everybody "
.."else at the table pulls. The last one at a table wins it; with more than four players the "
.."table winners meet at the final table.",
}
function mode.end_stat(key,bR)
local dZ=gNetworkPlayers[bR]
if dZ==nil then return nil end
if key=="Pulls survived"then
local n,i,d_=G.find(dZ.globalIndex)
if n==nil or d_==nil then return 0 end
local bS=d_.pulls[i]or 0
if d_.alive[i]~=1 then bS=aP(0,bS-1)end
return bS
end
if key=="Bets won"then return ap(gGlobalSyncTable[K.BOOK],dZ.globalIndex)end
return nil
end
G.fillTo=nil
G.camOverride=nil
G.bulletAt=nil
function mode.setup(players,ef)
H.seed=(math.random(1,2147483640)%2147483646)+1
H.serial,H.evSerial=0,0
H.tb,H.tour,H.verdict={},nil,nil
local aa={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
aa[#aa+1]=entry.np.globalIndex
end
table.sort(aa)
local c8=G.fillTo or(#aa==1 and 4 or nil)
if c8~=nil then
local n=0
while#aa<min(K.SEAT_MOST,c8)do
n=n+1
aa[#aa+1]=K.STANDIN+n
end
end
while#aa>K.SEAT_MOST do table.remove(aa)end
OF.tablekit.shuffle(aa,aE)
H.dealt=aa
OF.util.publish(K.BOOK,"")
OF.util.publish(K.TOUR,nil)
for _,key in ipairs(K.TABLE_KEYS)do OF.util.publish(key,nil)end
end
function mode.pin()
if H.dealt~=nil and#H.dealt>0 then G.host_open(H.dealt)end
end
local function bd()
S.middle,S.spots,S.rings=nil,{},{}
S.lastEv,S.hands={},{}
S.sel={cur=1,picked={},key=nil}
S.stickHeld,S.betSel,S.watch,S.watchPicked,S.snappedTo=false,1,nil,false,nil
S.outSaid,S.askedAt,S.shakeUntil,S.flashAt=false,-999,0,{}
reads.tables,reads.texts,reads.tour,reads.tourText={},{},nil,nil
end
G.forget=bd
function mode.on_start()
bd()
OF.util.publish_row(0,K.BET,"")
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(bT)
OF.gamemodes.set_role(bT,K.ROLE_OUT)
return K.ROLE_OUT
end
function G.auto_move(cR,i,bK)
if G.must_call(cR,i)then return"liar"end
if bK and G.can_call(cR,i)then
local dB=({12,30,52})[cR.claimN]or 20
if aJ(cR,i)==0 or aE(100)<dB then return"liar"end
end
local hand=cR.hands[i]
local aU={}
for k=1,#hand do
local ex=string.sub(hand,k,k)
if G.is_true(ex,cR.tc)and ex~="x"then aU[#aU+1]=k end
end
local bits=0
if not bK then
bits=2^((aU[1]or 1)-1)
elseif#aU>0 and aE(4)>0 then
local take=min(#aU,1+aE(2))
for k=1,take do bits=bits+2^(aU[k]-1)end
else
local take=min(#hand,1+aE(2))
for k=1,take do
if string.sub(hand,k,k)~="x"or take==1 then bits=bits+2^(k-1)end
end
if bits==0 then bits=1 end
end
return"lay",floor(bits)
end
local function bq(c9,i,cS)
local d0,bits=G.auto_move(c9,i,cS)
if d0=="liar"then return call(c9,i)end
if c5(c9,i,bits)then return true end
if c5(c9,i,1)then return true end
return call(c9,i)
end
local function br(aO,i)
aO.alive[i]=0
aO.pulls[i]=K.CHAMBERS
aO.hands[i],aO.cards[i]="",0
a2(aO,i)
T()
aB(aO,"k",i,0,"")
if aO.phase=="E"or aO.phase=="W"then return end
if aO.phase=="R"or aO.phase=="A"then
if X(aO,aO.shotK)==i then aD(aO)end
return
end
local cT=(aO.alive[aO.turn]==1)and aO.turn or ad(aO,i,true)
aC(aO,cT)
end
function G.host_leaves(bf)
local ey=bf~=nil and gNetworkPlayers[bf]or nil
if ey==nil or H.tb==nil then return end
for n=1,K.FINAL do
local dC=H.tb[n]
if dC~=nil then
for i,g in ipairs(dC.seats)do
if g==ey.globalIndex and dC.alive[i]==1 then
br(dC,i)
aI(n)
end
end
end
end
end
local function bH(O,now)
local changed=false
for i,g in ipairs(O.seats)do
if O.alive[i]==1 and g<K.STANDIN and OF.util.local_from_global(g)==nil then
br(O,i)
changed=true
end
end
if O.phase=="P"and O.seats[O.turn]~=nil and O.seats[O.turn]>=K.STANDIN
and now>=O.at+K.STANDIN_THINK then
bq(O,O.turn,true)
return true
end
if now<O.deadline or O.phase=="W"then return changed end
if O.phase=="D"then
local i=O.turn
if O.alive[i]~=1 or O.cards[i]==0 then i=ad(O,i)or i end
O.turn=i
R(O,"P",aY())
elseif O.phase=="P"then
local g=O.seats[O.turn]
bq(O,O.turn,false)
if g~=nil and g<K.STANDIN then OF.gamemodes.turn_missed(OF.util.local_from_global(g))end
elseif O.phase=="C"then
local i=ad(O,O.claimSeat)
if i==nil or i==O.claimSeat then
i=ad(O,O.claimSeat,true)
end
O.turn=i
R(O,"P",aY())
elseif O.phase=="L"then
O.reveal=O.laid
local ez=cP(O,O.caller)
aB(O,"v",O.claimSeat,O.caller,ez)
R(O,"V",K.REVEAL)
elseif O.phase=="V"then
aD(O)
elseif O.phase=="R"then
dY(O)
elseif O.phase=="A"then
aD(O)
elseif O.phase=="E"then
R(O,"W",0)
end
return true
end
local function aZ()
local v=H.verdict
if v==nil then return false end
OF.gamemodes.finish(v[1],v[2],v[3])
return true
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.tour==nil then return end
if aZ()then return end
local now=G.frames()
local b8=H.tour
for n=1,K.FINAL do
local cU=H.tb[n]
if cU~=nil then
if b8.stage=="P"and n~=K.FINAL and now>=b8.capAt
and(cU.phase=="D"or cU.phase=="P"or cU.phase=="C")then
a8(cU)
aI(n)
elseif bH(cU,now)then
aI(n)
end
end
end
if b8.stage=="P"then
local done=true
for n=1,b8.tables do
if H.tb[n]==nil or H.tb[n].phase~="W"then done=false end
end
if done then bO()end
elseif b8.stage=="S"or b8.stage=="F"then
local da=H.tb[b8.stage=="F"and K.FINAL or 1]
if da~=nil and da.phase=="W"then
b8.stage="E"
T()
local g=da.winner>0 and da.seats[da.winner]or nil
if g~=nil then
local w=N(g)
H.verdict={OF.lang.fill("@ wins Crooked Hand.",w),w,w}
else
H.verdict={"Nobody is left at the table."}
end
aZ()
end
end
end
function mode.on_timeout()
local best,names=nil,{}
for n=1,K.FINAL do
local cm=H.tb[n]
if cm~=nil then
for i=1,#cm.seats do
if cm.alive[i]==1 and not(n~=K.FINAL and H.tb[K.FINAL]~=nil and cm.winner==i)then
local p=cm.pulls[i]
if best==nil or p<best then best,names=p,{N(cm.seats[i])}
elseif p==best then names[#names+1]=N(cm.seats[i])end
end
end
end
end
if best==nil then
OF.gamemodes.finish("Time - nobody is left at the tables.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at @ pulls.",tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill("@ won on the fewest pulls at the clock.",names[1]),names[1],names[1])
end
end
function mode.still_winnable()
return true
end
function mode.terms()
local v=OF.gamemodes.option_showing(K.KEY,"variant")
if v=="bomb"then return OF.lang.t("six chambers, one cartridge - the Bob-omb is in the deck")end
return OF.lang.t("six chambers, one cartridge - the last one at the table wins")
end
function mode.standing(bU)
local eA=gNetworkPlayers[bU]
if eA==nil then return""end
local n,i,eB=G.find(eA.globalIndex)
if n==nil or eB.alive[i]~=1 then return"OUT"end
return OF.lang.fill("@/6",tostring(eB.pulls[i]))
end
function mode.controls_lines()
return{OF.lang.t("Stick or D-pad - pick a card   A - mark it   Z - lay the marked"),
OF.lang.t("B - call the last player a liar"),
OF.lang.t("Out of the game: stick picks a player, A bets, D-pad up or down - another table")}
end
function G.pose_of(a4,i,now,aV)
local e=a4.event
local a_=now-a4.at
local shooter=(a4.phase=="R"or a4.phase=="A")and X(a4,a4.shotK)or nil
if a4.alive[i]~=1 then
if a4.phase=="A"and shooter==i and e.res=="B"and a_<K.HIT_LONG then return"hit",a_,nil end
return"lose",aV,nil
end
if(a4.phase=="E"or a4.phase=="W")and a4.winner==i then return"win",aV,nil end
if a4.phase=="C"and a4.claimSeat==i and a_<K.LAY_LONG then return"lay",a_,nil end
if a4.phase=="L"and e.actor==i and a_<K.CALL_LONG then return"call",a_,nil end
if shooter==i then
if a4.phase=="R"then
if a_<K.LIFT then return"lift",a_,"lift"end
return"temple",aV,"temple"
end
if a_<K.CLICK_LONG then return"click",a_,"click"end
end
return"sit",aV,nil
end
local function a5(name,fd)
local LS=OF.lastspark
if LS~=nil and type(LS.clip_row)=="function"then return LS.clip_row(name,fd)end
local A=OF.anim
return name,A~=nil and A.CLIPS~=nil and A.CLIPS[name]or nil
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
G.ACT_SIT=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|(ACT_FLAG_STATIONARY or 0x200))
if G.ACT_SIT~=nil then
local function b9(m)
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
return false
end
at_load("hook_mario_action",G.ACT_SIT,{every_frame=b9})
end
local function bg(m)
if OF.util.asks(OF.input,"freeze")then return OF.input.freeze(m)end
local c=m.controller
c.stickX,c.stickY,c.stickMag=0,0,0
end
local function ah(c,b)return OF.util.has_flag(c.buttonPressed or 0,b)end
function G.watched()
local g=ab()
local n,i,eC=G.find(g)
if n~=nil and eC.alive[i]==1 and not(eC.phase=="W"and n~=K.FINAL and G.table_of(K.FINAL)==nil)then
return n
end
local dK=G.table_of(K.FINAL)
if dK~=nil and S.watch~=K.FINAL and not S.watchPicked then S.watch=K.FINAL end
if S.watch==nil or G.table_of(S.watch)==nil then S.watch=n or(dK~=nil and K.FINAL)or 1 end
return S.watch
end
local function a0()
local list={}
for n=1,K.FINAL do if G.table_of(n)~=nil then list[#list+1]=n end end
return list
end
function G.bet_input(c,dir,db)
if db~=0 then
local list=a0()
local dL=G.watched()
local at=1
for k,v in ipairs(list)do if v==dL then at=k end end
at=((at-1+db)%aP(1,#list))+1
if list[at]~=nil and list[at]~=dL then
S.watch,S.watchPicked=list[at],true
OF.gamemodes.round_sound_throttled("ckview",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
end
end
local dc=G.table_of(G.watched())
if dc==nil then return end
local list={}
for i=1,#dc.seats do if dc.alive[i]==1 then list[#list+1]=i end end
if#list==0 then return end
local at=1
for k,v in ipairs(list)do if v==S.betSel then at=k end end
if dir~=0 then at=((at-1+dir)%#list)+1 end
S.betSel=list[at]
if ah(c,A_BUTTON)and dc.seats[S.betSel]~=nil then
OF.util.publish_row(0,K.BET,tostring(dc.seats[S.betSel]))
OF.gamemodes.cue("chime",nil,"ckbet")
end
end
local function bV(c,n,cV,i,dir)
local hand=G.my_hand(n,cV)
local ai=S.sel
local key=n..":"..cV.round..":"..#hand
if ai.key~=key then
ai.key,ai.picked=key,{}
ai.cur=min(aP(1,ai.cur or 1),aP(1,#hand))
end
if ah(c,B_BUTTON)and G.can_call(cV,i)then
cI(n,"liar",nil,cV.round)
OF.gamemodes.round_sound_throttled("ckcall",4,SOUND_MENU_CLICK_FILE_SELECT,nil)
return
end
if#hand==0 or G.must_call(cV,i)then return end
if dir~=0 then
local was=ai.cur
ai.cur=((ai.cur-1+dir)%#hand)+1
if was~=ai.cur then OF.gamemodes.round_sound_throttled("ckpick",2,SOUND_MENU_CHANGE_SELECT,nil)end
end
if ah(c,A_BUTTON)then
local picks,dd=0,false
for k,v in pairs(ai.picked)do
if v then picks=picks+1 if string.sub(hand,k,k)=="x"then dd=true end end
end
local fe=string.sub(hand,ai.cur,ai.cur)
if ai.picked[ai.cur]then
ai.picked[ai.cur]=nil
elseif picks<K.LAY_MOST and not dd and not(fe=="x"and picks>0)then
ai.picked[ai.cur]=true
else
OF.gamemodes.round_sound_throttled("cknope",4,SOUND_MENU_CAMERA_BUZZ,nil)
return
end
OF.gamemodes.round_sound_throttled("ckmark",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
elseif ah(c,Z_TRIG)then
local bits=0
for k,v in pairs(ai.picked)do if v then bits=bits+2^(k-1)end end
if bits>0 then
cI(n,"lay",floor(bits),cV.round)
ai.picked={}
end
end
end
function G.hold_on_stool(m,n,i,ff)
local cn=G.seat(n,i,#ff.seats)
if cn==nil then return end
OF.tablekit.hold_on_seat(m,cn,cn.yaw,G.ACT_SIT)
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.groups~=nil and not OF.groups.in_mode()then return end
local c=m.controller
if c==nil or G.middle()==nil then return end
local dir,bW=0,0
if math.abs(c.stickX or 0)>40 then
if not S.stickHeld then dir=c.stickX>0 and 1 or-1 end
S.stickHeld=true
else
S.stickHeld=false
end
local n,i,cW=G.find(ab())
local bB=n~=nil and cW.alive[i]==1
if bB then
if ah(c,R_JPAD)then dir=1 end
if ah(c,L_JPAD)then dir=-1 end
end
if ah(c,U_JPAD)then bW=-1 end
if ah(c,D_JPAD)then bW=1 end
if n~=nil then
if bB and cW.phase=="P"and cW.turn==i then
bV(c,n,cW,i,dir)
elseif not bB or cW.phase=="W"then
G.bet_input(c,dir,bW)
end
G.hold_on_stool(m,n,i,cW)
return bg(m)
end
if G.ACT_SIT~=nil and m.action==G.ACT_SIT then set_mario_action(m,ACT_IDLE,0)end
local w=G.watched()
local wt=G.table_of(w)
if wt~=nil and S.snappedTo~=w and OF.util.asks(OF.net,"snap_to")then
local x,y,z,yaw=G.watch_spot(w,ab(),#wt.seats)
if x~=nil then
OF.net.snap_to(x,y,z,yaw)
S.snappedTo=w
end
end
G.bet_input(c,dir,bW)
bg(m)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local g=ab()
if g~=nil then
local won=ap(gGlobalSyncTable[K.BOOK],g)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=won then OF.util.publish_row(0,"ofScore",won)end
end
local n,i,cX=G.find(g)
if n==nil then return end
if cX.alive[i]==1 and cX.phase~="D"then
local h=S.hands[n]
local have=(h~=nil and h.r==cX.round)and#h.h or-1
if have~=cX.cards[i]and ag()-S.askedAt>45 and G.frames()-cX.at>20 then
S.askedAt=ag()
cI(n,"hand")
end
end
if OF.gamemodes.role(0)==K.ROLE and cX.alive[i]~=1 then
OF.gamemodes.set_role(0,K.ROLE_OUT)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
if not S.outSaid then
S.outSaid=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("OUT"),OF.lang.t("Bet on the others with the stick and A"))
end
end
end
end
local function U(m,eD)
if not S.worn[eD]then return end
S.worn[eD]=nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
function G.mario_update(m)
local i0=m.playerIndex or 0
if gGlobalSyncTable.ofGmKey~=K.KEY and not S.worn[i0]then return end
local A=OF.anim
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or A==nil or not OF.util.asks(A,"wear")then
return U(m,i0)
end
local d1=gNetworkPlayers[i0]
if d1==nil or not d1.connected or G.middle()==nil then return U(m,i0)end
local n,i,eE=G.find(d1.globalIndex)
if n==nil then return U(m,i0)end
local a6=G.seat(n,i,#eE.seats)
if a6==nil then return U(m,i0)end
local dx,dz=m.pos.x-a6.x,m.pos.z-a6.z
if dx*dx+dz*dz>K.SEAT_NEAR*K.SEAT_NEAR then return U(m,i0)end
local key,frame=G.pose_of(eE,i,G.frames(),ag())
local name=K.CLIP[key]
local drawn=OF.groups.draws_body(i0)
if drawn and not A.wear(m,name,frame)then return U(m,i0)end
S.worn[i0]=true
local fg=m.character~=nil and tonumber(m.character.type)or 0
local _,row=a5(name,fg)
if drawn and row~=nil and OF.util.asks(A,"dress")then
A.dress(m,row,row.flags==1 and min(frame,row.frames-1)or frame%row.frames)
end
local ca=m.marioObj~=nil and m.marioObj.header.gfx or nil
if ca~=nil then
ca.angle.y=a6.yaw
ca.pos.x,ca.pos.y,ca.pos.z=a6.x,a6.y,a6.z
end
end
local function bX()
if S.props==nil then S.props=OF.tablekit.props()end
return S.props
end
local function am(name,model,x,y,z,scale,yaw)
return bX():put(name,model,x,y,z,scale,yaw)
end
local function bY(o,dD,d2)
if o==nil then return end
o.oFaceAnglePitch=floor(dD or 0)%0x10000
o.oFaceAngleRoll=floor(d2 or 0)%0x10000
end
local de={}
local function own(geo,fallback)
if de[geo]==nil then
de[geo]=OF.util.optional("smlua_model_util_get_id",nil,geo)or false
end
return de[geo]or fallback
end
local co={s="of_cr_card_s_geo",m="of_cr_card_m_geo",f="of_cr_card_f_geo",
b="of_cr_card_b_geo",x="of_cr_card_x_geo"}
local function aq(eF)
local geo=eF~=nil and co[eF]or nil
if geo==nil then return own("of_cr_card_back_geo",nil)end
return own(geo,nil)
end
local function aM(keep)
for n,l in pairs(S.lights)do
if keep==nil or not keep[n]then
OF.util.optional("le_remove_light",nil,l)
S.lights[n]=nil
end
end
end
local function cp()
bX():drop()
aM(nil)
end
local aN=GRAPH_RENDER_HAS_ANIMATION or 32
K.STANDIN_BODIES={{"E_MODEL_LUIGI",1},{"E_MODEL_TOAD_PLAYER",2},{"E_MODEL_WARIO",4},
{"E_MODEL_WALUIGI",3},{"E_MODEL_MARIO",0}}
local function bC(g)
local b=K.STANDIN_BODIES[((g-K.STANDIN-1)%#K.STANDIN_BODIES)+1]
return _G[b[1]]or E_MODEL_MARIO,b[2]
end
local function bI(o,name,frame)
if o==nil or o.header==nil then return end
local A=OF.anim
local row=A~=nil and A.CLIPS~=nil and A.CLIPS[name]or nil
if row==nil then return end
OF.util.optional("smlua_anim_util_set_animation",nil,o,name)
local df=o.header.gfx.node
local flags=tonumber(df.flags)or 0
if OF.util.has_flag(flags,aN)then df.flags=flags-aN end
local f=floor(frame or 0)
if row.flags==1 then f=aP(0,min(f,row.frames-1))else f=f%row.frames end
o.header.gfx.animInfo.animAccel=0
o.header.gfx.animInfo.animFrame=f
end
K.TEMPLE_GUN={
[0]={0,0},[1]={0,0},[2]={63716,60075},[3]={1456,3277},[4]={0,0},
}
local function bZ(s,key,frame,eG)
local d3=OF.lastspark
if d3==nil or type(d3.fists_world)~="function"then return nil end
local _,row=a5(K.CLIP[key],eG)
local fh,ry,fi=d3.fists_world(s.x,s.y,s.z,s.yaw,row,eG,frame)
return fh,ry,fi
end
local function cq(n,i,count,cb,cJ,s,eH,key,frame)
local eI,fj,fk,d4=G.felt(n,i,count,22,26,1.6)
if eI==nil then return nil end
local aW={eI,fj,fk,(d4-0x2800)%0x10000,0,0x4000}
if cb==nil or(cb=="lift"and cJ<10)or(cb=="click"and cJ>=40)then return aW end
local rx,fl,fm=bZ(s,key,frame,eH)
if rx==nil then return aW end
local tg=K.TEMPLE_GUN[eH]or K.TEMPLE_GUN[0]
local yaw=(s.yaw+0x4000+tg[1])%0x10000
local cK=tg[2]%0x10000
local ya,pa=yaw*pi/0x8000,cK*pi/0x8000
local zx,zy,zz=ao(ya)*aA(pa),-ao(pa),aA(ya)*aA(pa)
local ux,uy,uz=ao(ya)*ao(pa),aA(pa),aA(ya)*ao(pa)
local a,u=K.GRIP_ALONG,K.GRIP_UP
local cr={rx+zx*a+ux*u,fl+zy*a+uy*u,fm+zz*a+uz*u,yaw,cK,0}
local k=1
if cb=="lift"then k=aQ((cJ-10)/16)
elseif cb=="click"then k=1-aQ((cJ-26)/14)end
if k>=1 then return cr end
local out={}
for j=1,3 do out[j]=aW[j]+(cr[j]-aW[j])*k end
for j=4,6 do
local d=((cr[j]-aW[j]+0x8000)%0x10000)-0x8000
out[j]=floor(aW[j]+d*k)%0x10000
end
return out
end
local cc={}
local bh=25.0
local function bp(k)
local a=k*2.399
local r=30+(k%3)*4
return ao(a)*r,aA(a)*r,a
end
local function a1(k)
local h=cc[k]
if h~=nil then return h end
h=0
local x,z=bp(k)
for j=1,k-1 do
local xj,zj=bp(j)
local dx,dz=x-xj,z-zj
if dx*dx+dz*dz<bh*bh then h=aP(h,a1(j)+OF.tablekit.CARD_STEP)end
end
cc[k]=h
return h
end
local function cd(c,k)
local x,z,a=bp(k)
return c.x+x,c.y+K.TABLE_TOP+0.3+a1(k),c.z+z,floor(a*0x8000/pi+k*2100)
end
local function aG(n,eJ,k,count)
local c=G.spot(n)
local s=G.seat(n,eJ.claimSeat,#eJ.seats)
if c==nil or s==nil then return nil end
local dx,dz=s.x-c.x,s.z-c.z
local l=aP(1,math.sqrt(dx*dx+dz*dz))
dx,dz=dx/l,dz/l
local dg=(k-(count+1)/2)*22
return c.x+dx*62-dz*dg,c.y+K.TABLE_TOP+0.6,c.z+dz*62+dx*dg,s.yaw
end
G.reveal_spot=aG
local function cs(n,tb,now,bL,cY)
local c=G.spot(n)
local top=c.y+K.TABLE_TOP
local count=#tb.seats
local mk=K.MODEL_K
local d5=G.seat_radius(count)-K.RIM_IN
local tag="t"..n
local tab=am(tag.."table",own("of_ls_table_geo",nil),c.x,c.y,c.z,mk,0)
if tab~=nil then OF.util.optional("obj_scale_xyz",nil,tab,mk*d5/100,mk,mk*d5/100)end
am(tag.."lamp",own("of_ls_lamp_geo",nil),c.x,top+K.LAMP_UP,c.z,mk,0)
local dM=tb.phase~="W"or n==K.FINAL or G.table_of(K.FINAL)==nil
if dM and S.lights[n]==nil then
S.lights[n]=OF.util.optional("le_add_light",nil,c.x,top+K.LAMP_UP-40,c.z,255,222,170,
floor(d5*2.6+260),2.0)
elseif not dM and S.lights[n]~=nil then
OF.util.optional("le_remove_light",nil,S.lights[n])
S.lights[n]=nil
end
if(tb.phase~="W"or tb.n==K.FINAL)and tb.phase~="R"and tb.phase~="A"then
local spin=floor(bL*70)%0x10000
am(tag.."stand",own("of_cr_stand_geo",nil),c.x,top,c.z,K.STAND_K,(spin+0x8000)%0x10000)
local b_=K.STAND_LEAN*pi/180
local hl=8.5*K.TABLECARD_K*100
local fo,fp=ao(spin*pi/0x8000),aA(spin*pi/0x8000)
local o=am(tag.."tc",aq(tb.tc),c.x-fo*(math.sin(b_)*hl-0.2),
top+1.6*K.STAND_K+math.cos(b_)*hl,c.z-fp*(math.sin(b_)*hl-0.2),K.TABLECARD_K,spin)
bY(o,0x4000-floor(b_*0x8000/pi),0)
end
local shooter=(tb.phase=="R"or tb.phase=="A")and X(tb,tb.shotK)or nil
for i,g in ipairs(tb.seats)do
local s=G.seat(n,i,count)
local away=G.moved_on(n,i,tb)
if s~=nil then
local dh=0
local key,frame,dN=G.pose_of(tb,i,now,bL)
if g>=K.STANDIN and not away then
local model
model,dh=bC(g)
local bD=am(tag.."body"..i,model,s.x,s.y,s.z,1,s.yaw)
if bD~=nil then
bD.oIntangibleTimer=-1
bD.oInteractType=0
bD.header.gfx.angle.y=s.yaw
bI(bD,(a5(K.CLIP[key],dh)),frame)
end
elseif g<K.STANDIN then
local eK=OF.util.local_from_global(g)
local m=eK~=nil and gMarioStates[eK]or nil
if m~=nil and m.character~=nil then dh=tonumber(m.character.type)or 0 end
end
local ct=K.SEAT_TOP[dh+1]or K.STOOL_TOP
local cL=am(tag.."stool"..i,own("of_ls_stool_geo",nil),s.x,s.y,s.z,mk,s.yaw)
if cL~=nil then
OF.util.optional("obj_scale_xyz",nil,cL,mk,mk*ct/K.STOOL_TOP,mk)
end
if not away then
local b0=tb.cards[i]or 0
if tb.phase=="D"then b0=min(b0,floor((now-tb.at)/6))end
local TK=OF.tablekit
for k=1,b0 do
local cu=(k-(b0+1)/2)*6.5
local x,y,z,yaw=G.felt(n,i,count,cu,K.HAND_AHEAD-math.abs(cu)*0.15,
0.5+(k-1)*TK.CARD_STEP)
local o=am(tag.."h"..i.."_"..k,aq(nil),x,y,z,K.CARD_K,
(yaw+floor(cu*140))%0x10000)
bY(o,0,-TK.FAN_ROLL)
end
local gp=cq(n,i,count,dN,now-tb.at,s,dh,key,frame)
if gp~=nil then
local o=am(tag.."gun"..i,own("of_wpn_revolver_geo",nil),gp[1],gp[2],gp[3],K.GUN_K,gp[4])
bY(o,gp[5],gp[6])
if shooter==i and dN~=nil then S.gunAt={n=n,x=gp[1],y=gp[2],z=gp[3],yaw=gp[4],pitch=gp[5]}end
end
end
end
end
local cv=tb.pile
local bi=(tb.phase=="V"or tb.phase=="R"or tb.phase=="A")and#tb.reveal or 0
local ce=tb.phase=="C"and tb.claimN or 0
for k=1,cv-bi do
local x,y,z,yaw=cd(c,k)
if k>cv-ce then
local j=k-(cv-ce)
local fx,fy,eM=G.felt(n,tb.claimSeat,count,0,K.HAND_AHEAD,0.5)
local p=aQ((now-tb.at-6-j*4)/14)
if fx~=nil then
x,y,z=fx+(x-fx)*p,fy+(y-fy)*p+ao(p*pi)*18,eM+(z-eM)*p
end
end
am(tag.."p"..k,aq(nil),x,y,z,K.CARD_K,yaw)
end
if bi>0 then
for k=1,bi do
local x,y,z,yaw=aG(n,tb,k,bi)
if x~=nil then
local p=tb.phase=="V"and aQ((now-tb.at-k*5)/14)or 1
local o=am(tag.."r"..k,aq(string.sub(tb.reveal,k,k)),x,y+ao(p*pi)*14,z,
K.CARD_K*1.15,yaw)
bY(o,0,floor((1-p)*0x8000))
end
end
end
local e=tb.event
if tb.phase=="A"and e.res=="B"and shooter~=nil and S.gunAt~=nil and S.gunAt.n==n then
local bM=now-tb.at
local g=S.gunAt
local d6=(g.pitch or 0)*pi/0x8000
local b1=K.GUN_MUZZLE*K.GUN_K*0.6
local fq,fs=ao(g.yaw*pi/0x8000)*aA(d6),aA(g.yaw*pi/0x8000)*aA(d6)
local mx,my,mz=g.x+fq*b1,g.y+K.GUN_BORE*K.GUN_K-ao(d6)*b1,g.z+fs*b1
if S.flashAt[n]~=e.n then
S.flashAt[n]=e.n
if cY and OF.util.asks(OF.arms,"muzzle_light")then OF.arms.muzzle_light(mx,my,mz)end
end
if bM<4 then am(tag.."flash",E_MODEL_EXPLOSION,mx,my,mz,0.4-bM*0.08,0)end
if bM>=2 and bM<30 then
local k=(bM-2)/28
am(tag.."smoke",E_MODEL_SMOKE,mx+ao(bM*0.4)*2,my+k*20,mz,0.3+k*0.6,0)
end
end
end
local function b2(n,eN,ay)
local e=eN.event
if S.lastEv[n]==e.n then return end
local first=S.lastEv[n]==nil
S.lastEv[n]=e.n
if first then return end
local c=G.spot(n)
local ft=OF.tables
local function az(name)
if ft~=nil and ft.SOUNDS~=nil then OF.tablekit.play_at(ft.SOUNDS[name],c.x,c.y+K.TABLE_TOP,c.z)end
end
local cw=OF.hud
local can=ay and OF.util.asks(cw,"callout")
if e.kind=="d"then
az("shuffle")
S.sel.picked={}
elseif e.kind=="l"then
az("card")
elseif e.kind=="c"then
az("knock")
if can then cw.callout(OF.lang.t("LIAR!"),"warn",nil,true)end
elseif e.kind=="v"then
az("card")
if ay then OF.gamemodes.round_sound_throttled("ckturn",4,SOUND_MENU_CLICK_FILE_SELECT,nil)end
elseif e.kind=="r"then
if ay then OF.gamemodes.round_sound_throttled("ckspin",4,SOUND_GENERAL2_SWITCH_TICK_FAST,nil)end
elseif e.kind=="a"then
if e.res=="B"then
if ay and OF.util.asks(OF.arms,"play")then OF.arms.play("revolver",nil,1.0)end
if ay then S.shakeUntil=ag()+K.SHAKE end
if eN.seats[e.actor]==ab()and OF.util.asks(cw,"flash")then cw.flash(nil,0.3,10)end
if can then cw.callout(OF.lang.t("BANG - KNOCKED OUT"),"bad",nil,true)end
else
if ay then OF.gamemodes.round_sound_throttled("ckclick",3,SOUND_GENERAL2_SWITCH_TICK_SLOW,nil)end
if can then cw.callout(OF.lang.t("CLICK"),"info",nil,true)end
end
elseif e.kind=="w"or e.kind=="t"then
az("win")
if can then
local dE=n==K.FINAL or(G.tour()~=nil and G.tour().stage=="S")
cw.callout(dE and OF.lang.t("THE LAST HAND")or OF.lang.t("TABLE WON"),"good",nil)
end
end
end
local function bE(n,d7,now)
local cf=now-d7.at
if S.soundAt==now..":"..n then return end
S.soundAt=now..":"..n
if d7.phase=="R"then
if cf==K.LIFT-4 then
OF.gamemodes.round_sound_throttled("ckcock",4,SOUND_GENERAL2_SWITCH_TICK_FAST,nil)
elseif cf>K.LIFT and cf%16==0 then
OF.gamemodes.round_sound_throttled("cktick",2,SOUND_GENERAL2_SWITCH_TICK_SLOW,nil)
end
elseif d7.phase=="D"and cf%10==0 and cf<50 then
OF.gamemodes.round_sound_throttled("ckdeal",2,SOUND_MENU_CHANGE_SELECT,nil)
end
end
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.OFF then return end
if G.middle()==nil then return end
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and G.tour()~=nil then
local now,cZ=G.frames(),ag()
local w=G.watched()
local keep={}
for n=1,K.FINAL do
local dF=G.table_of(n)
if dF~=nil and G.spot(n)~=nil then
keep[n]=true
b2(n,dF,n==w)
if n==w then bE(n,dF,now)end
cs(n,dF,now,cZ,n==w)
end
end
aM(keep)
bX():sweep()
G.hold_camera(w,now)
else
bX():sweep()
aM(nil)
G.release_camera()
end
end
local function camera()
if S.camera==nil then S.camera=OF.tablekit.camera(K.KEY)end
return S.camera
end
function G.release_camera()
camera():release()
end
local function ae(n,i,count)
local s=G.seat(n,i,count)
if s==nil then return nil end
local eO,eP=ao(s.yaw*pi/0x8000),aA(s.yaw*pi/0x8000)
return s,eO,eP,-eP,eO
end
function G.camera_goal(n,ak,now)
if G.camOverride~=nil then
local o=G.camOverride
return"o",o[1],o[2],o[3],o[4],o[5],o[6]
end
local c=G.spot(n)
local top=c.y+K.TABLE_TOP
local count=#ak.seats
local cM=now-ak.at
local mn,fu=G.find(ab())
local mine=(mn==n)and fu or nil
local base=mine or 1
local fW,eQ,eR=ae(n,base,count)
local function wide()
return c.x-eQ*300,top+290,c.z-eR*300,c.x,top,c.z
end
local beat=ak.phase..ak.round
if ak.phase=="D"or ak.phase=="W"then return beat,wide()end
if ak.phase=="P"then
local s,d8,fz,eS,rz=ae(n,ak.turn,count)
if s==nil then return beat,wide()end
beat=beat.."."..ak.turn
if ak.turn==mine and ak.alive[mine]==1 then
return beat,s.x-d8*95+eS*40,s.y+240,s.z-fz*95+rz*40,c.x+d8*40,top,c.z+fz*40
end
local d=255-40*aQ(cM/300)
return beat,s.x+d8*d-eS*70,top+95,s.z+fz*d-rz*70,s.x,s.y+74,s.z
end
if ak.phase=="C"then
local s,fv,fw,fB,fC=ae(n,ak.claimSeat,count)
if s==nil then return beat,wide()end
local d=245-50*aQ(cM/K.CLAIM)
return beat.."c",s.x+fv*d+fB*70,top+85,s.z+fw*d+fC*70,s.x,s.y+70,s.z
end
if ak.phase=="L"then
local s,eT,eU,fD,fE=ae(n,ak.event.actor,count)
if s==nil then return beat,wide()end
local d=240-40*aQ(cM/12)
return beat.."l",s.x+eT*d-fD*70,top+85,s.z+eU*d-fE*70,s.x+eT*20,s.y+70,s.z+eU*20
end
if ak.phase=="V"then
local x,y,z=aG(n,ak,1,1)
local s,fF,fG=ae(n,ak.claimSeat,count)
if x==nil then return beat,wide()end
return beat.."v",c.x-fF*70,top+150,c.z-fG*70,x,y,z
end
if ak.phase=="R"or ak.phase=="A"then
local i=X(ak,ak.shotK)or 1
local s,fH,fI,eV,eW=ae(n,i,count)
if s==nil then return beat,wide()end
local p=ak.phase=="R"and aQ(cM/(K.LIFT+K.HANG))or 1
local d=270-60*p
return beat.."r"..ak.shotK,s.x+fH*d+eV*70,top+62,s.z+fI*d+eW*70,
s.x+eV*8,s.y+84,s.z+eW*8
end
if ak.phase=="E"then
local s,fJ,fK,fL,fM=ae(n,ak.winner>0 and ak.winner or base,count)
if s==nil then return beat,wide()end
return beat.."e",s.x+fJ*250+fL*50,top+100,s.z+fK*250+fM*50,s.x,s.y+70,s.z
end
return beat,wide()
end
function G.hold_camera(n,now)
local s=gLakituState
local eX=n~=nil and G.table_of(n)or nil
local cx=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or eX==nil or cx
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.release_camera()
return
end
local beat,px,py,pz,fN,fO,fP=G.camera_goal(n,eX,now)
local di=camera()
di.shakeUntil,di.shakeLong=S.shakeUntil,K.SHAKE
di:hold(n..beat,px,py,pz,fN,fO,fP,0.1)
end
local dj,eY={236,196,70},{120,98,44}
function G.draw_card(dl,cy,x,y,w,av,dm,eZ)
local h=floor(w*180/128)
y=y-(dm or 0)
av=av or 255
if eZ then av=floor(av*0.45)end
if(dm or 0)>0 then dl.rect(x-4,y-4,w+8,h+8,dj,av)end
local d9=cy~=nil and K.CARD_CELL[cy]or K.CARD_BACK_CELL
local drawn=OF.tablekit.draw_deck_cell(dl,"crooked",d9,x,y,w,av)
if drawn==nil then
dl.rect(x,y,w,h,{250,248,240},av)
dl.text(K.CARD_NAME[cy]~=nil and string.sub(K.CARD_NAME[cy],1,1)or"?",x+6,y+4,"body","edgeInk",av,"left")
return h
end
local dO=cy~=nil and K.CARD_SYM[cy]or nil
local RL=OF.reels
if dO~=nil and RL~=nil and type(RL.draw_sym)=="function"then
local hx=w*180/128
local nu=K.CARD_SYM_NUDGE[cy]or{0,0}
for _,at in ipairs(K.CARD_SYM_AT)do
local cz=at[3]*w
RL.draw_sym(dl,dO,x+at[1]*w-nu[1]*cz,y+at[2]*hx-nu[2]*cz,cz,0,1,av)
end
end
return h
end
function G.draw_cards(e_,hand,fQ,y,w,dP,cg,cursor)
local n=#hand
if n==0 then return 0,0 end
local step=w+dP
local total=n*step-dP
local x=floor(fQ-total/2)
local h=0
for k=1,n do
local ea=(cg~=nil and cg[k])and 18 or 0
h=G.draw_card(e_,string.sub(hand,k,k),x+(k-1)*step,y,w,255,ea)
if cursor==k then e_.rect(x+(k-1)*step,y+h+8,w,6,"accent",255)end
end
return total,h
end
local function P(dG,cA,y,e0,strip,dn)
local fR=OF.tables
if fR~=nil and type(fR.line_plate)=="function"then return fR.line_plate(dG,cA,y,e0,strip,dn)end
local w=dG.ink_width(cA,"heading")+40
local x=floor((e0-w)/2)
dG.plate(x,y,w,40,{strip=strip,lit=strip~=nil})
dG.text_mid(cA,x+20,y+20,"heading",dn or"ink",255,"left")
return w
end
local function bt(e1,eb,i,fS,y,bF)
local size,dp=22,10
local total=K.CHAMBERS*(size+dp)-dp
local x0=floor(fS-total/2)
for k=1,K.CHAMBERS do
local x=x0+(k-1)*(size+dp)
local dH=k<=(eb.pulls[i]or 0)-(bF and 1 or 0)
local now=bF and k==(eb.pulls[i]or 0)
if not bF then now=k==(eb.pulls[i]or 0)+1 end
e1.rect(x-2,y-2,size+4,size+4,now and dj or eY,255)
e1.rect(x,y,size,size,dH and{40,36,48}or{214,206,186},255)
end
return total
end
local function bj(cB,e2,fT,fU)
local dq=OF.lang.t("Table card")
local kind=OF.lang.t(K.CARD_PLURAL[e2.tc]or"?")
local dr=46
local tw=aP(cB.ink_width(dq,"body"),cB.ink_width(kind,"heading"))
local w,h=dr+tw+52,floor(dr*180/128)+20
local x,y=floor(fT-cB.MARGIN-w),floor(fU*0.24)
cB.plate(x,y,w,h,{strip="gold"})
G.draw_card(cB,e2.tc,x+14,y+10,dr,255)
cB.text_mid(dq,x+dr+30,y+h/2-16,"body","mute",255,"left")
cB.text_mid(kind,x+dr+30,y+h/2+12,"heading","ink",255,"left")
return y+h
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local H2=OF.hud
local n=G.watched()
local J=n~=nil and G.table_of(n)or nil
if J==nil or H2==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
local now=G.frames()
local fV,mi=G.find(ab())
local bk=fV==n and mi~=nil and J.alive[mi]==1
local aT=bk and J.phase=="P"and J.turn==mi
local tr=G.tour()
local rows={}
for i,g in ipairs(J.seats)do
local bl
if G.moved_on(n,i,J)or((J.phase=="W"or J.phase=="E")and J.winner==i and n~=K.FINAL
and tr~=nil and tr.stage~="S")then
bl=OF.lang.t("through")
elseif J.alive[i]~=1 then
bl=OF.lang.t("out")
else
bl=OF.lang.fill("@ cards - @/6",tostring(J.cards[i]),tostring(J.pulls[i]))
if J.cards[i]==1 then bl=OF.lang.fill("1 card - @/6",tostring(J.pulls[i]))end
end
rows[#rows+1]={name=N(g),right=bl,out=J.alive[i]~=1,dim=J.alive[i]~=1,
hot=J.phase=="P"and J.turn==i,
localIndex=g<K.STANDIN and OF.util.local_from_global(g)or nil}
end
local title=n==K.FINAL and OF.lang.t("Final table")
or((tr~=nil and tr.stage=="S")and OF.lang.t("The table")or OF.lang.fill("Table @",tostring(n)))
OF.util.board(sw*0.03,sh*0.24,title,rows,{width=230,column=150})
if J.phase~="W"then bj(H2,J,sw,sh)end
if not bk and tr~=nil and tr.stage=="P"then
local b3={}
for k=1,tr.tables do
local other=G.table_of(k)
if other~=nil then
local left=al(other)
b3[#b3+1]={name=OF.lang.fill("Table @",tostring(k)),
right=other.phase=="W"and OF.lang.t("done")or OF.lang.fill("@ in",tostring(left)),hot=k==n}
end
end
OF.util.board(sw*0.03,sh*0.62,OF.lang.t("Tables"),b3,{width=230,column=150})
end
local line
local cC=N(J.seats[J.turn])
if J.phase=="D"then
line=OF.lang.fill("Round @ - the table card is @",tostring(J.round),OF.lang.t(K.CARD_PLURAL[J.tc]or"?"))
elseif J.phase=="P"then
local left=aP(0,math.ceil((J.deadline-now)/30))
if aT then
line=OF.lang.fill("Your turn - @ s",tostring(left))
OF.gamemodes.cue("tick",nil,nil,left)
else
line=OF.lang.fill("@ is choosing - @ s",cC,tostring(left))
end
elseif J.phase=="W"then
line=(n~=K.FINAL and tr~=nil and tr.stage=="P")and OF.lang.t("Waiting for the other tables")
or OF.lang.t("The table is decided")
end
if line~=nil and OF.util.asks(H2,"state_line")then
H2.state_line("ckturn",line,{prio=40,tone=aT and"accent"or"ink2"})
end
local base=floor(sh-H2.MARGIN-150)
local e=J.event
local hand=bk and G.my_hand(n,J)or""
if#hand>0 and J.phase~="R"and J.phase~="A"and J.phase~="E"and J.phase~="W"then
local w=92
G.draw_cards(H2,hand,sw/2,base-26,w,10,aT and S.sel.picked or nil,aT and S.sel.cur or nil)
end
if J.phase=="C"and J.claimSeat>0 then
local ec=OF.lang.fill("@ lays @",N(J.seats[J.claimSeat]),G.claim_words(J.claimN,J.tc))
P(H2,ec,floor(sh*0.3),sw,"accent","accent")
elseif J.phase=="L"then
local ed=OF.lang.fill("@ calls @ a liar",N(J.seats[e.actor]),N(J.seats[e.target]))
P(H2,ed,floor(sh*0.3),sw,"warn","warn")
elseif J.phase=="V"and#J.reveal>0 then
local w=84
G.draw_cards(H2,J.reveal,sw/2,floor(sh*0.2),w,14)
local dQ=e.kind=="v"and e.res or"T"
local b4,bG
if dQ=="F"then
b4,bG=OF.lang.fill("Caught! @ was lying",N(J.seats[J.claimSeat])),"bad"
elseif dQ=="X"then
b4,bG=OF.lang.t("The Bob-omb! Everybody else pulls"),"warn"
else
b4,bG=OF.lang.fill("True! @ called it wrong",N(J.seats[e.target])),"info"
end
P(H2,b4,floor(sh*0.2)+floor(w*180/128)+26,sw,bG,bG)
elseif J.phase=="R"or J.phase=="A"then
local i=X(J,J.shotK)
if i~=nil then
local who=N(J.seats[i])
local b5
if J.phase=="R"then
b5=OF.lang.fill("@ - chamber @ of 6",who,tostring((J.pulls[i]or 0)+1))
elseif e.res=="B"then
b5=OF.lang.fill("@ is knocked out",who)
else
b5=OF.lang.fill("@ lives on - @ of 6 pulled",who,tostring(J.pulls[i]))
end
local y=floor(sh-H2.MARGIN-130)
P(H2,b5,y,sw,J.phase=="A"and(e.res=="B"and"bad"or"info")or"accent")
bt(H2,J,i,sw/2,y+54,J.phase=="A")
end
elseif J.phase=="E"and J.winner>0 then
local dI=n==K.FINAL or(tr~=nil and tr.stage=="S")
local ee=dI and OF.lang.fill("@ wins Crooked Hand",N(J.seats[J.winner]))
or OF.lang.fill("@ wins the table - on to the final",N(J.seats[J.winner]))
P(H2,ee,floor(sh*0.3),sw,"gold","gold")
end
if aT then
local bn={}
if G.must_call(J,mi)then
P(H2,OF.lang.t("Only you hold cards - you must call"),base-80,sw,"warn")
bn={{"attack",OF.lang.t("Liar!")}}
else
local picks=0
for _,v in pairs(S.sel.picked)do if v then picks=picks+1 end end
bn={{"move",OF.lang.t("Card")},{"jump",OF.lang.t("Mark")},
{"crouch",OF.lang.fill("Lay @",tostring(picks))}}
if G.can_call(J,mi)then bn[#bn+1]={"attack",OF.lang.t("Liar!")}end
if J.claimSeat>0 then
P(H2,OF.lang.fill("Before you: @ laid @",N(J.seats[J.claimSeat]),
G.claim_words(J.claimN,J.tc)),base-80,sw,nil)
else
P(H2,OF.lang.fill("You open - lay 1 to 3 as @",OF.lang.t(K.CARD_PLURAL[J.tc]or"?")),
base-80,sw,nil)
end
end
H2.hints(bn)
elseif not bk then
local cN=J.seats[S.betSel]
local row=gPlayerSyncTable[0]
local dR=row~=nil and tonumber(row[K.BET])or nil
local dt=OF.lang.fill("Who goes under the gun next? @",cN~=nil and N(cN)or"?")
if dR~=nil then dt=OF.lang.fill("Next under the gun: @ - your bet @",cN~=nil and N(cN)or"?",N(dR))end
if J.phase~="R"and J.phase~="A"then P(H2,dt,base+40,sw,"gold")end
local bo={{"move",OF.lang.t("Pick")},{"jump",OF.lang.t("Bet")}}
if#a0()>1 then
bo[#bo+1]={"dpadup",OF.lang.t("Table")}
bo[#bo+1]={"dpaddown",OF.lang.t("Table")}
end
H2.hints(bo)
end
end
function G.stand_up()
local m0=gMarioStates[0]
if G.ACT_SIT~=nil and m0~=nil and m0.action==G.ACT_SIT then set_mario_action(m0,ACT_IDLE,0)end
end
function mode.cleanup()
cp()
G.release_camera()
G.stand_up()
if OF.util.is_host()then
for _,key in ipairs(K.TABLE_KEYS)do OF.util.publish(key,nil)end
OF.util.publish(K.TOUR,nil)
OF.util.publish(K.BOOK,nil)
H.tb,H.tour,H.dealt={},nil,nil
end
local row=gPlayerSyncTable[0]
if row~=nil and row[K.BET]~=nil then OF.util.publish_row(0,K.BET,nil)end
bd()
return true
end
mode.forget=bd
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
OF.gamemodes.register(mode)
