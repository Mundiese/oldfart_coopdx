OF=OF or{}
OF.lastspark=OF.lastspark or{}
local G=OF.lastspark
local K={}
G.K=K
K.KEY="lastspark"
K.ROLE="seated"
K.ROLE_OUT="out"
K.SEAT_MOST=16
K.KEYS={"ofM_LsT1","ofM_LsT2","ofM_LsT3","ofM_LsT4"}
K.BOOK="ofM_LsBook"
K.BET="ofLsBet"
K.PACKET_ACT,K.PACKET_SEE="lsact","lssee"
K.TABLE_TOP=52
K.SEAT_ARC=150
K.SEAT_LEAST=245
K.RIM_IN=22
K.NEAR=30
K.ITEM_IN=60
K.ITEM_WING=30
K.ITEM_GAP=15
K.LAMP_UP=330
K.WATCH_OUT=260
K.SHOW=126
K.OPEN_LEAD=36
K.SPIN=48
K.SPIN_TURN=30
K.GRAB=30
K.HANG=50
K.HANG_SELF=75
K.ANSWER=54
K.RACK=22
K.PUT=42
K.PUT_HANDS=24
K.TURN_STOPS={25,15}
K.HIT_LONG=60
K.EJECT_AT,K.EJECT_LONG=10,18
K.EJECT_RELIEF=32
K.TURN=14
K.TURN_RATE=0x700
K.RELIEF=44
K.DROP=12
K.GRAB_CLOSE=11
K.PUT_DOWN=10
K.LOAD_MOST=8
K.HEART_STOPS={three=3,two=2,four=4}
K.ITEMS="prfchstmuw"
K.ITEM_WEIGHT={p=3,r=3,h=3,f=2,s=2,t=2,u=1,m=1,c=1,w=1}
K.ITEM_NAMES={
p="Magnifying Glass",r="Soda Can",f="Hand Saw",c="Handcuffs",
h="1-Up Mushroom",s="Inverter",t="Flip Phone",m="Mushroom Pill",
u="Energy Mushroom",w="Remote",
}
K.ITEM_HELP={
p="see the shell in the chamber",
r="drink up and rack the chamber's shell out for all to see",
f="saw the barrel off: the next live shell costs two hearts",
c="pick a player to cuff: they skip their next turn",
h="one heart back",
s="turn the chamber's shell over, live to blank or back",
t="a voice on the line tells you one later shell",
m="half the time two hearts, half the time one lost",
u="pick a player, take one of their items and use it at once",
w="the turns go round the other way",
}
K.ITEM_PICKS={c=true,u=true}
K.PICK_TARGET=32
K.CARRY_FROM=6
K.USES={
h={long=42,to=34,pick=11,cams={{0,"face"}},
held={{11,0,-2,0,0,0,0,0.8},{17,0,0,1,0,0,0,1.0},{26,0,0,1,0,0,0,1.0},
{29,0,-7,-2,0,0,0,0.0}}},
r={long=64,to=47,pick=11,put=42,eject=55,cams={{0,"face"},{47,"port"}},
held={{11,0,0,1,0,0,0,1},{16,0,0,1,0,-6,0,1},{21,0,0,0,0,-30,0,1},
{25,0,0,-1,0,-62,0,1},{36,0,0,-1,0,-84,0,1},{39,0,0,1,0,-20,0,1},
{42,0,0,1,0,0,0,1}}},
p={long=48,to=42,pick=11,put=37,cams={{0,"face"},{16,"glass"}},
held={{11,0,0,1,0,0,0,1},{15,0,0,1,0,30,0,1},{18,0,0,0,-60,99,0,1},
{31,0,0,0,-60,99,0,1},{34,0,0,1,-20,60,0,1},{37,0,0,1,0,90,0,1}}},
c={long=48,to=34,pick=11,throw=23,land=35,cams={{0,"throw"},{25,"target"}},
held={{11,0,-2,1,0,0,0,1},{15,0,-2,1,0,0,0,1},{18,0,-3,0,30,-20,0,1},
{23,0,-2,2,0,30,0,1}}},
f={long=62,to=56,pick=11,put=51,cut=44,axis={0.781,-0.06,0.621},
cams={{0,"face"},{16,"saw"}},
held={{11,0,0,1,0,0,90,1},{15,0,0,1,-30,0,30,1},{18,0,0,0,-39,6,0,1},
{44,0,0,0,-39,10,0,1},{47,0,0,1,-20,0,40,1},{51,0,0,1,0,0,90,1}}},
t={long=58,to=51,pick=11,put=46,cams={{0,"face"},{20,"ear"}},
lid={{15,180},{18,0},{40,0},{43,180}},
held={{11,0,0,1,0,-90,0,1},{15,0,0,1,180,-30,0,1},{18,0,0,1,180,-10,0,1},
{23,0,1,0,-90,0,0,1},{37,0,1,0,-90,0,0,1},{41,0,0,1,180,-10,0,1},
{46,0,0,1,180,-90,0,1}}},
s={long=46,to=38,pick=11,put=32,zap=20,cams={{0,"face"},{16,"gun"}},
held={{11,0,0,1,0,0,0,1},{15,0,0,1,180,-10,0,1},{18,0,0,0,-118,100,0,1},
{27,0,0,0,-118,100,0,1},{32,0,0,1,0,0,90,1}}},
m={long=44,to=36,pick=11,cams={{0,"face"}},
held={{11,0,1,1,0,0,0,1.3},{18,0,2,1,0,0,0,1.3},{21,0,2,0,0,-20,0,1.2},
{23,0,2,-1,0,-20,0,0}}},
u={long=48,to=42,pick=11,cams={{0,"face"}},
held={{11,0,2,1,0,0,0,1},{18,0,2,1,0,0,0,1},{21,0,2,0,0,-20,0,1},
{25,0,2,-1,0,-20,0,0}}},
w={long=46,to=38,pick=11,put=32,press=21,cams={{0,"face"},{16,"table"}},
held={{11,0,0,1,0,0,90,1},{15,0,0,1,0,30,0,1},{18,0,0,1,0,80,0,1},
{28,0,0,1,0,60,0,1},{32,0,0,1,0,-90,0,1}}},
}
K.REST={p={1.35,90,0},r={6.0,0,0},f={0.9,0,90},c={0.55,90,0},h={7,0,0},
t={0.9,-90,0},s={1.6,-90,0},m={1.6,90,0},u={3.2,0,0},w={0.9,-90,0}}
K.GRIP={p={0,1.5,0},r={0,4.5,0.8},f={0,0,1.5},c={0,-1.5,0},t={0,3,0},
s={0,1.5,0},m={0,3.5,1.5},u={0,3.5,0},w={0,4,0},h={0,8,0}}
K.CUFFS_ON=2.1
K.HOLD_OUT={0,3,6}
K.HELD_UP=1.3
K.ONEUP_SIZE=0.34
K.PHONE_HINGE={0,2.5,0.9}
K.MODEL_K=0.25
K.GUN_SIZE=1.2
K.GUN_K=K.GUN_SIZE*0.25
K.GUN_U=K.GUN_SIZE
K.GUN_PORT=12*K.GUN_U
K.MUZZLE=83
K.MUZZLE_SAWN=62
K.GRIP_BACK=8*K.GUN_U
K.BLADE=0x1541
K.HOLD_SIDE=20.2
K.CARRY={0.4501,-0.24,0.8601}
K.SHELL_K=3.6*0.25
K.ITEM_SCALE=1.5
K.SHAKE=18
K.STOOL_TOP=30
K.SEAT_TOP={30,35,31,47,30}
K.CLIP={
sit="of_ls_sit",aim="of_ls_aim",self="of_ls_aim_self",hit="of_ls_hit",
relief="of_ls_relief",win="of_ls_win",lose="of_ls_lose",reach="of_ls_reach",
rack="of_ls_rack",rack_b="of_ls_rack_b",put="of_ls_put",
item_p="of_ls_item_p",item_r="of_ls_item_r",item_f="of_ls_item_f",item_c="of_ls_item_c",
item_h="of_ls_item_h",item_s="of_ls_item_s",item_t="of_ls_item_t",item_m="of_ls_item_m",
item_u="of_ls_item_u",item_w="of_ls_item_w",
turn_in="of_ls_turn_in",turn_out="of_ls_turn_out",
}
K.SEAT_NEAR=70
K.HEAD_UP=76
K.HIDE_NEAR,K.HIDE_ALONG,K.HIDE_WIDE=75,320,34
K.CHEST_UP=62
K.OVER={190,215,270,25}
K.SELF_TURN=0.75
K.SELF_FAR,K.SELF_NEAR,K.SELF_UP=210,130,38
K.SIDE_BACK=0.8
local digits="0123456789abcdefghijklmnopqrstuvwxyz"
local floor,min,U,O,ab,pi=math.floor,math.min,math.max,math.sin,math.cos,math.pi
local function al(v)return v<0 and 0 or(v>1 and 1 or v)end
local function P(v)v=al(v)return v*v*(3-2*v)end
local function aM(dx,dz)return floor(math.atan(dx,dz)*0x8000/pi)%0x10000 end
local function c1(a,b,k)
local d=((b-a+0x8000)%0x10000)-0x8000
return floor(a+d*k)%0x10000
end
local function b7(xs,a,b)
local out={}
for i=a,b do out[#out+1]=tostring(xs[i]or"")end
return table.concat(out,",")
end
function G.pack_core(t)
local e=t.event
return table.concat({tostring(t.serial),t.phase,tostring(t.turn),tostring(t.aim),tostring(t.from),
tostring(t.dir),tostring(t.flower),string.format("%.0f.%.0f",t.live,t.blank),t.spent,
string.format("%.0f.%s.%.0f.%.0f.%s",e.n,e.kind,e.actor,e.target,e.res),
string.format("%.0f",t.at),string.format("%.0f",t.deadline),tostring(t.loadNo),
tostring(t.cut),tostring(t.paw),tostring(t.turned or 0)},";")
end
function G.pack_seats(t)
local n=#t.seats
local cJ={}
for i=1,n do cJ[i]=tostring(min(9,U(0,t.hearts[i]or 0)))end
return table.concat({tostring(t.serial),b7(t.seats,1,n),table.concat(cJ),t.skips},";")
end
function G.pack_hands(t,a,b)
b=min(b,#t.seats)
return table.concat({tostring(t.serial),b>=a and b7(t.hands,a,b)or""},";")
end
local function fields(text)
local f={}
for part in string.gmatch(text..";","([^;]*);")do f[#f+1]=part end
return f
end
local function ch(s)
local out={}
for x in string.gmatch(s..",","([^,]*),")do out[#out+1]=x end
return out
end
function G.unpack(t1,t2,t3,t4)
if type(t1)~="string"or type(t2)~="string"or type(t3)~="string"or type(t4)~="string"then
return nil
end
local a,b,c,d=fields(t1),fields(t2),fields(t3),fields(t4)
if#a<15 or#b<4 or#c<2 or#d<2 then return nil end
if a[1]~=b[1]or a[1]~=c[1]or a[1]~=d[1]then return nil end
local bE={}
for _,x in ipairs(ch(b[2]))do
if x~=""then bE[#bE+1]=tonumber(x)or 0 end
end
local n=#bE
local cK={}
for i=1,n do cK[i]=tonumber(string.sub(b[3],i,i))or 0 end
local ci={}
local g_,g0=ch(c[2]),ch(d[2])
for i=1,n do
if i<=8 then ci[i]=g_[i]or""else ci[i]=g0[i-8]or""end
end
local live,eH=string.match(a[8],"^(%d+)%.(%d+)$")
local en,kind,actor,target,fX=string.match(a[10],"^(%d+)%.(%a)%.(%d+)%.(%d+)%.(%w*)$")
return{
serial=tonumber(a[1])or 0,phase=a[2],turn=tonumber(a[3])or 1,aim=tonumber(a[4])or 1,
from=tonumber(a[5])or 1,dir=tonumber(a[6])or 1,flower=tonumber(a[7])or 0,
live=tonumber(live)or 0,blank=tonumber(eH)or 0,spent=a[9],
event={n=tonumber(en)or 0,kind=kind or"-",actor=tonumber(actor)or 0,
target=tonumber(target)or 0,res=fX or""},
at=tonumber(a[11])or 0,deadline=tonumber(a[12])or 0,loadNo=tonumber(a[13])or 0,
cut=tonumber(a[14])or 0,paw=tonumber(a[15])or 0,turned=tonumber(a[16])or 0,
seats=bE,hearts=cK,hands=ci,skips=b[4],
}
end
local read={texts={},t=nil}
local function b1(r)return G.unpack(r[1],r[2],r[3],r[4])end
function G.table_state()
return OF.tablekit.read_parts(K.KEYS,read,b1)
end
local S={
centre=nil,
props=nil,
lastEvent=nil,
shakeUntil=0,
secret=nil,
itemSel=1,stealSel=1,itemMode=false,
stickHeld=false,
betSel=1,
camera=nil,
outSaid=false,
worn={},
ghosted={},
light=nil,
watchSnapped=false,
gunAt=nil,
}
G.S=S
local function ai()
return OF.util.optional("get_global_timer",0)or 0
end
function G.frames()
return floor((OF.gamemodes.since_start()or 0)*30)
end
function G.centre()
if S.centre~=nil then return S.centre end
local y=OF.util.optional("find_floor_height",nil,0,20000,0)
if type(y)~="number"or y<-20000 then return nil end
S.centre={x=0,y=y,z=0}
return S.centre
end
function G.seat_radius(n)
return OF.tablekit.ring_radius(n,K.SEAT_ARC,K.SEAT_LEAST)
end
function G.table_radius(n)
return G.seat_radius(n)-K.RIM_IN
end
function G.seat(i,n)
local c=G.centre()
if c==nil then return nil end
return OF.tablekit.ring(S,c,i,n,G.seat_radius(n))
end
function G.find(g)
local t=G.table_state()
if t==nil or t.phase=="-"or g==nil then return nil,t end
for i,s in ipairs(t.seats)do
if s==g then return i,t end
end
return nil,t
end
local function am()
local fY=gNetworkPlayers[0]
return fY~=nil and fY.globalIndex or nil
end
K.STANDIN=100
K.STANDIN_THINK=45
G.fillTo=nil
G.camOverride=nil
local function ad(g)
if g~=nil and g>=K.STANDIN then return OF.lang.fill("Stand-in @",tostring(g-K.STANDIN))end
local fZ=OF.util.local_from_global(g)
local f_=fZ~=nil and gNetworkPlayers[fZ]or nil
return f_~=nil and f_.name or"?"
end
G.name_of=ad
local H={
t=nil,
chamber={},
pending=nil,
seed=1,
serial=0,
evSerial=0,
turnLeft=nil,
}
G.H=H
local function aD(n)
H.seed=(H.seed*48271)%2147483647
return H.seed%U(1,n)
end
local function ak()
local t=H.t
if t==nil then
for _,key in ipairs(K.KEYS)do OF.util.publish(key,nil)end
return
end
H.serial=(H.serial+1)%100000
t.serial=H.serial
OF.util.publish(K.KEYS[2],G.pack_seats(t))
OF.util.publish(K.KEYS[3],G.pack_hands(t,1,8))
OF.util.publish(K.KEYS[4],G.pack_hands(t,9,16))
OF.util.publish(K.KEYS[1],G.pack_core(t))
end
G.publish_table=ak
local function aw(t,kind,actor,target,f0)
H.evSerial=(H.evSerial+1)%100000
t.event={n=H.evSerial,kind=kind,actor=actor or 0,target=target or 0,res=f0 or""}
end
local function ap(t)
local n=0
for _,h in ipairs(t.hearts)do if h>0 then n=n+1 end end
return n
end
G.alive_count=ap
local function az()
return K.HEART_STOPS[OF.gamemodes.option_now("hearts")or"three"]or 3
end
local function aK()
return(OF.gamemodes.option_now("clock")=="short"and K.TURN_STOPS[2]or K.TURN_STOPS[1])*30
end
local function J(t,phase,long)
t.phase=phase
t.at=G.frames()
t.deadline=t.at+long
end
function G.deal_size(dp)
if dp>=9 then return 1,4 end
if dp>=5 then return 2,6 end
return 3,8
end
local function cL(cM)
local total=0
for i=1,#K.ITEMS do
local it=string.sub(K.ITEMS,i,i)
if it~="t"or cM>=3 then total=total+K.ITEM_WEIGHT[it]end
end
local r=aD(total)
for i=1,#K.ITEMS do
local it=string.sub(K.ITEMS,i,i)
if it~="t"or cM>=3 then
r=r-K.ITEM_WEIGHT[it]
if r<0 then return it end
end
end
return"h"
end
function G.host_load()
local t=H.t
local dq=ap(t)
local least=U(2,min(6,2+floor(dq/4)))
local count=least+aD(K.LOAD_MOST-least+1)
local live=floor(count/2)
if count%2==1 and aD(2)==0 then live=live+1 end
live=U(1,min(count-1,live))
local list={}
for i=1,count do list[i]=i<=live end
for i=count,2,-1 do
local j=aD(i)+1
list[i],list[j]=list[j],list[i]
end
H.chamber=list
t.live,t.blank,t.spent=live,count-live,""
t.turned=0
t.loadNo=t.loadNo+1
t.flower=0
t.paw=0
t.skips=string.rep("0",#t.seats)
if OF.gamemodes.option_now("items")~="off"then
local fo,most=G.deal_size(dq)
for i=1,#t.seats do
if t.hearts[i]>0 then
for _=1,fo do
if#t.hands[i]<most then t.hands[i]=t.hands[i]..cL(count)end
end
end
end
end
local d3=t.loadNo==1 and K.OPEN_LEAD or 0
J(t,"L",K.SHOW+d3)
t.at=t.at+d3
aw(t,"X",0,0,tostring(count))
end
function G.host_open(bF)
local most=az()
local t={
serial=0,phase="L",seats=bF,hearts={},hands={},turn=1,aim=1,from=1,
dir=1,skips=string.rep("0",#bF),flower=0,live=0,blank=0,spent="",
event={n=0,kind="-",actor=0,target=0,res=""},at=0,deadline=0,loadNo=0,
cut=0,paw=0,
}
for i=1,#bF do
t.hearts[i]=most
t.hands[i]=""
end
t.turn=aD(#bF)+1
t.from=t.turn
t.aim=t.turn
H.t=t
G.host_load()
ak()
end
local function aS(t,from)
local n=#t.seats
local i=from
for _=1,n*2 do
i=((i-1+t.dir)%n)+1
if t.hearts[i]>0 then
if string.sub(t.skips,i,i)=="1"then
t.skips=string.sub(t.skips,1,i-1).."0"..string.sub(t.skips,i+1)
else
return i
end
end
end
return from
end
G.next_seat=aS
local function aT(t)
if t.cut~=0 then return end
local cut=ap(t)<=2 and#t.seats>2
if#t.seats<=2 then
for _,h in ipairs(t.hearts)do if h==1 then cut=true end end
end
if cut then
t.cut=1
aw(t,"C",0,0,"")
end
end
local function b8(t,bk)
if t.hearts[bk]==nil or t.hearts[bk]<=0 then bk=aS(t,bk)end
t.from=t.turn
t.turn=bk
t.aim=bk
J(t,"T",K.SPIN)
end
local function a4(t)
t.aim=t.turn
J(t,"P",aK())
end
local function ax(t)
if ap(t)<=1 then
local w=0
for i,h in ipairs(t.hearts)do if h>0 then w=i end end
J(t,"D",0)
aw(t,"W",w,0,"")
return true
end
return false
end
local function bH()
local t=H.t
if ax(t)then return end
if t.again==true and t.hearts[t.turn]>0 and#H.chamber>0 then
t.again=nil
a4(t)
return
end
if t.again==true and t.hearts[t.turn]>0 then t.nextTurn=t.turn end
t.again=nil
J(t,"R",K.PUT)
end
local function cN()
local t=H.t
if ax(t)then return end
local bI=t.nextTurn or aS(t,t.turn)
t.nextTurn=nil
if#H.chamber==0 then
t.from=t.turn
t.turn=bI
G.host_load()
return
end
b8(t,bI)
end
local function dr(live)
local t=H.t
if(t.turned or 0)==1 then
if live then t.live,t.blank=t.live+1,U(0,t.blank-1)
else t.live,t.blank=U(0,t.live-1),t.blank+1 end
t.turned=0
end
t.spent=t.spent..(live and"L"or"B")
end
local function dR()
local t,p=H.t,H.pending
H.pending=nil
local live=table.remove(H.chamber,1)
dr(live)
local d4=0
if live then
d4=t.flower==1 and 2 or 1
t.hearts[p.target]=U(0,t.hearts[p.target]-d4)
end
t.flower=0
aw(t,"F",p.actor,p.target,live and("L"..d4)or"B")
t.again=(not live)and p.target==p.actor
t.nextTurn=nil
J(t,"A",K.ANSWER)
aT(t)
G.host_pay_bets(live and p.target or nil)
end
function G.host_pay_bets(dt)
if dt==nil then return end
local t=H.t
local g=t.seats[dt]
local cj=gGlobalSyncTable[K.BOOK]
local changed=false
for _,i in ipairs(OF.groups.audience(OF.groups.MODE))do
local np=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]
if np~=nil and np.connected and row~=nil and type(row[K.BET])=="string"then
if tonumber(row[K.BET])==g and np.globalIndex~=g then
cj=G.ledger_set(cj,np.globalIndex,G.ledger_get(cj,np.globalIndex)+1)
changed=true
end
end
end
if changed then OF.util.publish(K.BOOK,cj)end
end
function G.ledger_get(text,g)
if type(text)~="string"or g==nil then return 0 end
local s=string.sub(text,g*2+1,g*2+2)
if#s~=2 then return 0 end
local g1=string.find(digits,string.sub(s,1,1),1,true)or 1
local g2=string.find(digits,string.sub(s,2,2),1,true)or 1
return(g1-1)*36+(g2-1)
end
function G.ledger_set(text,g,value)
text=type(text)=="string"and text or""
while#text<(g+1)*2 do text=text.."00"end
value=U(0,min(1295,floor(value)))
local hi,lo=floor(value/36),value%36
return string.sub(text,1,g*2)..string.sub(digits,hi+1,hi+1)..string.sub(digits,lo+1,lo+1)
..string.sub(text,g*2+3)
end
local function d5(g,kind,e4,live)
local li=OF.util.local_from_global(g)
if li==nil then return end
if li==0 then
G.hear_secret({k=kind,a=e4,b=live and 1 or 0})
return
end
OF.util.send_to_player(li,OF.packet_stamp({ofp=K.PACKET_SEE,k=kind,a=e4,b=live and 1 or 0}))
end
function G.item_ok(t,c2,it,dS)
if it=="t"then return dS>=3 end
if it=="w"then return ap(t)>=3 end
if it=="h"then return t.cut==0 and t.hearts[c2]<az()end
if it=="f"then return t.flower==0 end
if it=="c"then
local a=t.aim
return a~=c2 and t.hearts[a]~=nil and t.hearts[a]>0 and string.sub(t.skips,a,a)~="1"
end
if it=="u"then
local a=t.aim
if a==c2 or t.hands[a]==nil then return false end
return string.find(t.hands[a],"[^u]")~=nil
end
return true
end
local function a5(aU,it)
local t=H.t
local dT=H.chamber
local g=t.seats[aU]
local cO=""
if it=="p"then
d5(g,"p",1,dT[1])
elseif it=="r"then
local live=table.remove(dT,1)
dr(live)
t.flower=0
cO=live and"L"or"B"
elseif it=="f"then
t.flower=1
elseif it=="c"then
local a=t.aim
t.skips=string.sub(t.skips,1,a-1).."1"..string.sub(t.skips,a+1)
cO=tostring(a)
elseif it=="h"then
if t.cut==0 then t.hearts[aU]=min(az(),t.hearts[aU]+1)end
elseif it=="s"then
dT[1]=not dT[1]
t.turned=1-(t.turned or 0)
elseif it=="t"then
local e5=2+aD(U(1,#dT-1))
d5(g,"t",e5,dT[e5])
elseif it=="m"then
if aD(2)==0 then
if t.cut==0 then t.hearts[aU]=min(az()+1,t.hearts[aU]+2)end
cO="U"
else
t.hearts[aU]=U(0,t.hearts[aU]-1)
cO="N"
aT(t)
G.host_pay_bets(aU)
end
elseif it=="w"then
t.dir=-t.dir
end
return cO
end
local function c3(bl,bn)
local t=H.t
local hand=t.hands[bl]
if bn<1 or bn>#hand then return false end
local it=string.sub(hand,bn,bn)
if not G.item_ok(t,bl,it,#H.chamber)then return false end
t.hands[bl]=string.sub(hand,1,bn-1)..string.sub(hand,bn+1)
H.turnLeft=U(90,t.deadline-G.frames())
if it=="u"then
t.paw=1
aw(t,"I",bl,t.aim,"u")
J(t,"U",K.USES.u.long)
return true
end
local f1=a5(bl,it)
aw(t,"I",bl,t.aim,it..f1)
J(t,"U",K.USES[it].long)
return true
end
local function eI(ck,bo)
local t=H.t
local a=t.aim
local hand=t.hands[a]or""
if t.paw~=1 or bo<1 or bo>#hand then return false end
local it=string.sub(hand,bo,bo)
if it=="u"then return false end
t.hands[a]=string.sub(hand,1,bo-1)..string.sub(hand,bo+1)
t.paw=0
if not G.item_ok(t,ck,it,#H.chamber)then
aw(t,"I",ck,a,"u"..it)
else
local f2=a5(ck,it)
aw(t,"I",ck,a,"u"..it..f2)
end
H.turnLeft=U(90,t.deadline-G.frames())
J(t,"U",K.USES[it].long)
return true
end
function G.host_act(g,cl,arg)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.t==nil then return false end
local t=H.t
local aE=nil
for i,s in ipairs(t.seats)do if s==g then aE=i end end
if aE==nil or t.phase~="P"or t.turn~=aE or t.hearts[aE]<=0 then return false end
if cl=="aim"then
if t.paw==1 then return false end
if type(arg)~="number"or arg<1 or arg>#t.seats or t.hearts[arg]<=0 then return false end
t.aim=arg
elseif cl=="fire"then
if t.paw==1 then return false end
local target=t.aim
if(t.hearts[target]or 0)<=0 then target=G.next_living(t,target,aE)end
H.pending={actor=aE,target=target}
J(t,"S",target==aE and K.HANG_SELF or K.HANG)
aw(t,"S",aE,target,"")
elseif cl=="item"then
if t.paw==1 then return false end
local bJ=arg or 0
if bJ>=K.PICK_TARGET then
local to=floor(bJ/K.PICK_TARGET)
bJ=bJ%K.PICK_TARGET
if to==aE or t.hearts[to]==nil or t.hearts[to]<=0 then return false end
t.aim=to
end
if not c3(aE,bJ)then return false end
elseif cl=="steal"then
if not eI(aE,arg or 0)then return false end
else
return false
end
ak()
OF.gamemodes.turn_kept(OF.util.local_from_global(g))
return true
end
OF.packet_kind(K.PACKET_ACT,{round=true,fields={g="gi",v="str",a="int?"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bK=OF.util.asked_by(data)
if bK==nil or bK~=data.g then return end
G.host_act(bK,data.v,data.a)
end)
function G.hear_secret(data)
S.secret={kind=data.k,pos=data.a,live=data.b==1,at=ai()}
OF.gamemodes.cue("chime",nil,"lssecret")
end
OF.packet_kind(K.PACKET_SEE,{round=true,fields={k="str",a="int",b="int"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
G.hear_secret(data)
end)
local function bx(d6,arg)
local g=am()
if g==nil then return end
if OF.util.is_host()then
G.host_act(g,d6,arg)
return
end
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_ACT,g=g,v=d6,a=arg}))
end
G.ask=bx
local mode={
key="lastspark",
name="Last Spark",
blurb="one table in the dark, one pump gun - aim it at them, or at yourself",
how="Everybody sits at one table; the gun holds live shells and blanks.\n"
.."Each load shows how many of each, never the order.\n"
.."Your turn: stick or D-pad aims (yourself too), A fires. Live costs a heart.\n"
.."A blank at yourself is another turn, even with the last shell.\n"
.."Z opens your items, A uses one. The last one at the table wins. Out: bet.",
aims={[K.ROLE]="Be the last one at the table.",
[K.ROLE_OUT]="Bet on who loses the next heart."},
minPlayers=2,
maps={"the_plate"},
mods="skybright=5,dark=3",
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
resultsBy="survival",
saysOut=true,
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=900,
music=SEQ_LEVEL_SPOOKY,
teams=false,
options={
{key="hearts",name="Hearts",
help="how many hearts each player sits down with",
choices={
{key="three",name="three",help="the usual length"},
{key="two",name="two",help="short and sharp"},
{key="four",name="four",help="a long sit"},
}},
{key="items",name="Items",
help="whether every load deals items",
choices={
{key="on",name="on",help="one to three a load, by how many are left"},
{key="off",name="off",help="only the gun and your nerve"},
}},
{key="clock",name="Turn clock",
help="how long a turn may take before the gun goes off at its holder",
choices={
{key="long",name="25 seconds",help="time to think"},
{key="short",name="15 seconds",help="no time to count"},
}},
},
}
G.mode=mode
mode.outStaysSolid=true
mode.contract={
syncKeys={"ofM_LsBook","ofM_LsT1","ofM_LsT2","ofM_LsT3","ofM_LsT4"},
late="role:"..K.ROLE_OUT,
leaves=function(cm)G.host_leaves(cm)end,
death="none",
world="venue",
victory="sit",
afk=false,
endStats={"Hearts left","Bets won"},
controls={
{button="Stick or D-pad",text="aim at a player or at yourself"},
{button="A",text="fire"},
{button="Z",text="your items: the stick picks one, A uses it"},
{button="B",text="back from the items to the gun"},
{button="Stick",text="when out: pick a player, A bets they lose the next heart"},
},
rules="Everybody sits at one table with the same hearts. Every load the gun takes live and "
.."blank shells: you see how many of each, never the order. On your turn aim at a player "
.."or at yourself and fire. A live shell costs the one it hits a heart. A blank at yourself "
.."is another turn - even when it was the last shell; a blank at anybody else passes the "
.."gun on. Every load deals items: use them before you fire (the Handcuffs and the Energy "
.."Mushroom ask you to pick a player). Out of hearts, you bet on who loses the next one. "
.."The last one at the table wins.",
}
function mode.end_stat(key,cn)
local fp=gNetworkPlayers[cn]
if fp==nil then return nil end
if key=="Hearts left"then
local i,t=G.find(fp.globalIndex)
if i==nil or t==nil then return 0 end
return U(0,t.hearts[i]or 0)
end
if key=="Bets won"then return G.ledger_get(gGlobalSyncTable[K.BOOK],fp.globalIndex)end
return nil
end
function mode.setup(players,fV)
H.seed=(math.random(1,2147483640)%2147483646)+1
H.serial,H.evSerial=0,0
H.t,H.chamber,H.pending,H.turnLeft=nil,{},nil,nil
local T={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
T[#T+1]=entry.np.globalIndex
end
table.sort(T)
local d7=G.fillTo or(#T==1 and 4 or nil)
if d7~=nil then
local n=0
while#T<min(K.SEAT_MOST,d7)do
n=n+1
T[#T+1]=K.STANDIN+n
end
end
while#T>K.SEAT_MOST do table.remove(T)end
for i=#T,2,-1 do
local j=aD(i)+1
T[i],T[j]=T[j],T[i]
end
H.dealt=T
OF.util.publish(K.BOOK,"")
for _,key in ipairs(K.KEYS)do OF.util.publish(key,nil)end
end
function mode.pin()
if H.dealt~=nil and#H.dealt>0 then G.host_open(H.dealt)end
end
local function bL()
S.centre=nil
S.ring=nil
S.lastEvent=nil
S.shakeUntil=0
S.secret=nil
S.itemSel,S.stealSel,S.stickHeld,S.betSel,S.itemMode=1,1,false,1,false
S.pickFor,S.pickItem,S.pickAim=nil,nil,nil
S.outSaid=false
S.watchSnapped=false
S.gunAt,S.loadWait=nil,nil
S.swing,S.yawNow,S.drop,S.gunHeld,S.hidden={},{},nil,nil,{}
read.texts,read.t,read.read={},nil,nil
end
function mode.on_start()
bL()
OF.util.publish_row(0,K.BET,"")
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(co)
OF.gamemodes.set_role(co,K.ROLE_OUT)
return K.ROLE_OUT
end
local function aV(t,now)
if t.phase~="P"or t.seats[t.turn]==nil or t.seats[t.turn]<K.STANDIN then return end
if now<t.at+K.STANDIN_THINK then return end
local aF,aA=t.live,t.blank
for n=1,#t.spent do
if string.sub(t.spent,n,n)=="L"then aF=aF-1 else aA=aA-1 end
end
if(t.turned or 0)==1 then aF,aA=aA,aF end
local hand=t.hands[t.turn]or""
if#hand>0 and aD(3)==0 then
local c4=aD(#hand)+1
local it=string.sub(hand,c4,c4)
if it~="u"and it~="c"and G.item_ok(t,t.turn,it,#H.chamber)then
G.host_act(t.seats[t.turn],"item",c4)
return
end
end
if aA>aF then
t.aim=t.turn
else
local list={}
for i,h in ipairs(t.hearts)do if h>0 and i~=t.turn then list[#list+1]=i end end
t.aim=list[aD(#list)+1]or t.turn
end
G.host_act(t.seats[t.turn],"fire")
end
G.standin_turn=aV
local function bz(t,i)
if t.hearts[i]==nil or t.hearts[i]<=0 or t.phase=="D"then return false end
t.hearts[i]=0
aw(t,"K",i,0,"")
if t.turn==i and(t.phase=="P"or t.phase=="S"or t.phase=="U"
or t.phase=="G"or t.phase=="T")then
H.pending=nil
t.paw=0
J(t,"R",K.PUT)
end
if t.nextTurn==i then t.nextTurn=nil end
if H.pending~=nil and H.pending.target==i and t.turn~=i and t.phase=="S"then
H.pending=nil
J(t,"P",aK())
end
if t.aim==i then t.aim=G.next_living(t,i,t.turn)end
aT(t)
if ax(t)then H.pending=nil end
return true
end
function G.next_living(t,from,skip)
local n=#t.seats
for k=1,n do
local j=((from-1+k)%n)+1
if j~=skip and(t.hearts[j]or 0)>0 then return j end
end
return skip
end
function G.host_leaves(a6)
local t=H.t
local f3=a6~=nil and gNetworkPlayers[a6]or nil
if t==nil or f3==nil then return end
for i,g in ipairs(t.seats)do
if g==f3.globalIndex and bz(t,i)then ak()end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.t==nil then return end
local now=G.frames()
local t=H.t
local changed=false
for i,g in ipairs(t.seats)do
if g<K.STANDIN and OF.util.local_from_global(g)==nil and bz(t,i)then
changed=true
end
end
aV(t,now)
if t.phase~="D"and now>=t.deadline then
if t.phase=="L"then
local from=t.from
b8(t,t.turn)
t.from=from
elseif t.phase=="T"then
J(t,"G",K.GRAB)
elseif t.phase=="G"then
a4(t)
elseif t.phase=="U"then
if ax(t)then
elseif#H.chamber==0 then
t.nextTurn=t.turn
J(t,"R",K.PUT)
elseif t.hearts[t.turn]<=0 then
J(t,"R",K.PUT)
else
J(t,"P",H.turnLeft or aK())
end
H.turnLeft=nil
elseif t.phase=="P"then
t.paw=0
t.aim=t.turn
H.pending={actor=t.turn,target=t.turn}
J(t,"S",K.HANG_SELF)
aw(t,"S",t.turn,t.turn,"T")
local g=t.seats[t.turn]
if g~=nil and g<K.STANDIN then OF.gamemodes.turn_missed(OF.util.local_from_global(g))end
elseif t.phase=="S"then
dR()
elseif t.phase=="A"then
bH()
elseif t.phase=="R"then
cN()
end
changed=true
end
if changed then ak()end
if t.phase=="D"then
for i,h in ipairs(t.hearts)do
if h>0 then
local n=ad(t.seats[i])
OF.gamemodes.finish(OF.lang.fill("@ is the last spark standing.",n),n,n)
return
end
end
OF.gamemodes.finish("Nobody is left at the table.")
end
end
function mode.on_timeout()
local best,names=-1,{}
local t=H.t
for i,h in ipairs(t~=nil and t.hearts or{})do
if h>best then best,names=h,{ad(t.seats[i])}
elseif h==best then names[#names+1]=ad(t.seats[i])end
end
if best<=0 then
OF.gamemodes.finish("Time - nobody is left at the table.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at @ hearts.",tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill("@ won on hearts at the clock.",names[1]),names[1],names[1])
end
end
function mode.still_winnable()
return true
end
function mode.terms()
local h=OF.gamemodes.option_showing(K.KEY,"hearts")
local n=K.HEART_STOPS[h or"three"]or 3
return OF.lang.fill("@ hearts a seat - the last one at the table wins",tostring(n))
end
function mode.standing(cp)
local f4=gNetworkPlayers[cp]
if f4==nil then return""end
local i,t=G.find(f4.globalIndex)
if i==nil or t.hearts[i]<=0 then return"OUT"end
return tostring(t.hearts[i])
end
function mode.controls_lines()
return{OF.lang.t("Stick or D-pad - aim, yourself too   A - fire"),
OF.lang.t("Z - your items: stick picks, A uses, Z back to the gun"),
OF.lang.t("Out of the game: stick picks a player, A bets")}
end
local function ah(e)return string.sub(e.res or"",1,1)=="L"end
function G.use_of(t)
if t==nil or t.phase~="U"or t.event==nil or t.event.kind~="I"then return nil,false end
local d8=t.event.res or""
local it=string.sub(d8,1,1)
if it=="u"and#d8>=2 then return string.sub(d8,2,2),true end
if K.USES[it]==nil then return nil,false end
return it,false
end
G.shot_live=ah
S.swing={}
local function aG(i,bp,dU,live)
local sw=S.swing[i]
if sw==nil then
sw={selfAim=bp,at=-999}
S.swing[i]=sw
elseif sw.selfAim~=bp then
sw.selfAim=bp
sw.at=live and dU or-999
end
return sw
end
function G.pose_of(t,i,now,ae)
local e=t.event
local aQ=now-t.at
local e6=t.phase=="A"and e.kind=="F"and e.target==i and ah(e)and aQ<K.HIT_LONG
if t.hearts[i]==nil or t.hearts[i]<=0 then
if e6 then return"hit",aQ,nil end
return"lose",ae,nil
end
if t.phase=="D"then return"win",ae,nil end
if e6 then return"hit",aQ,nil end
if t.turn~=i and not(t.phase=="A"and e.actor==i)then return"sit",ae,nil end
local d9=t.aim
if(t.phase=="S"or t.phase=="A")and e.target>0 then d9=e.target end
if t.phase=="G"then
aG(i,false,ae,false)
return"reach",aQ,"lift"
elseif t.phase=="P"or t.phase=="S"then
local f5=aG(i,d9==i,ae,true)
local k=ae-f5.at
if k>=0 and k<K.TURN then return f5.selfAim and"turn_in"or"turn_out",k,"hands"end
return d9==i and"self"or"aim",ae,"hands"
elseif t.phase=="U"then
aG(i,false,ae,false)
local it=G.use_of(t)
return"item_"..(it or"h"),aQ,"carry"
elseif t.phase=="A"then
if e.target==i then
aG(i,aQ<K.RELIEF,ae,false)
if aQ<K.RELIEF then return"relief",aQ,"hands"end
return"aim",ae,"hands"
end
aG(i,false,ae,false)
if aQ<K.RACK then return ah(e)and"rack"or"rack_b",aQ,"hands"end
return"aim",ae,"hands"
elseif t.phase=="R"then
local dV=e.kind=="F"and e.actor==e.target and ah(e)
if aQ<K.PUT_HANDS and not dV then return"put",aQ,"put"end
end
return"sit",ae,nil
end
local function dW(s,a)
local dx,dz=a.x-s.x,a.z-s.z
local d=U(1,math.sqrt(dx*dx+dz*dz))
local off=floor(math.asin(min(1,K.HOLD_SIDE/d))*0x8000/pi)
return(aM(dx,dz)-K.BLADE+off)%0x10000
end
S.yawNow={}
local function c5(t,i,s)
if t.turn~=i or t.hearts[i]<=0 then return s.yaw end
if t.phase~="P"and t.phase~="S"and t.phase~="A"then return s.yaw end
local ea=t.aim
if(t.phase=="S"or t.phase=="A")and t.event.target>0 then ea=t.event.target end
if ea==i then return s.yaw end
local a=G.seat(ea,#t.seats)
if a==nil then return s.yaw end
return dW(s,a)
end
function G.body_yaw(t,i)
local s=G.seat(i,#t.seats)
if s==nil then return 0 end
local want=c5(t,i,s)
local nf=ai()
local st=S.yawNow[i]
if st==nil then
st={yaw=want,at=nf}
S.yawNow[i]=st
end
if st.at~=nf then
local steps=min(4,U(1,nf-st.at))
st.at=nf
for _=1,steps do
local eb=((want-st.yaw+0x8000)%0x10000)-0x8000
local step=eb*0.22
if step>K.TURN_RATE then step=K.TURN_RATE elseif step<-K.TURN_RATE then step=-K.TURN_RATE end
if math.abs(eb)<0x40 then step=eb end
st.yaw=floor(st.yaw+step)%0x10000
end
end
return st.yaw
end
local function aO(name,g3)
local A=OF.anim
if A==nil or A.CLIPS==nil then return name,nil end
local bM=A.CHAR_SUFFIX~=nil and A.CHAR_SUFFIX[g3 or 0]or nil
if bM~=nil and A.CLIPS[name..bM]~=nil then name=name..bM end
return name,A.CLIPS[name]
end
G.clip_row=aO
function G.fists_world(x,y,z,yaw,row,g4,frame)
if row==nil or row.fists==nil then return nil end
local list=row.fists[(g4 or 0)+1]
if list==nil or list[1]==nil then
for _,l in ipairs(row.fists)do if l[1]~=nil then list=l break end end
end
if list==nil then return nil end
local f=floor(frame or 0)
if row.flags==1 then f=U(0,min(f,#list-1))else f=f%U(1,#list)end
local h=list[f+1]or list[1]
if h==nil then return nil end
local sy,eJ=O(yaw*pi/0x8000),ab(yaw*pi/0x8000)
return x+h[1]*eJ+h[3]*sy,y+h[2],z-h[1]*sy+h[3]*eJ,
x+h[4]*eJ+h[6]*sy,y+h[5],z-h[4]*sy+h[6]*eJ
end
function G.near_spot(t,i)
local c=G.centre()
local s=G.seat(i,#t.seats)
if c==nil or s==nil then return nil end
local dx,dz=c.x-s.x,c.z-s.z
local e7=U(1,math.sqrt(dx*dx+dz*dz))
return s.x+dx/e7*K.NEAR,c.y+K.TABLE_TOP+2.5,s.z+dz/e7*K.NEAR,aM(dx,dz)
end
local function bN(dx,dy,dz)
return floor(-math.atan(dy,math.sqrt(dx*dx+dz*dz))*0x8000/pi)%0x10000
end
local function between(rx,ry,rz,g5,g6,g7)
local dx,dy,dz=g5-rx,g6-ry,g7-rz
local du=math.sqrt(dx*dx+dy*dy+dz*dz)
if du<0.01 then return nil end
dx,dy,dz=dx/du,dy/du,dz/du
local b=K.GRIP_BACK
return rx+dx*b,ry+dy*b,rz+dz*b,aM(dx,dz),bN(dx,dy,dz),0
end
local function ay(a,b,k)
return floor(a+((((b-a)+0x8000)%0x10000)-0x8000)*k)%0x10000
end
local function dv(a,b,k)
if a==nil or a[1]==nil then return b[1],b[2],b[3],b[4],b[5],b[6]end
return a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k,a[3]+(b[3]-a[3])*k,
ay(a[4],b[4],k),ay(a[5],b[5],k),ay(a[6],b[6],k)
end
G.gun_mix=dv
function G.gun_pose(t,N,now)
local c=G.centre()
if c==nil then return nil end
local top=c.y+K.TABLE_TOP
local n=#t.seats
local b9,ca,cb=c.x,top+4.6,c.z
local a7=0x4000
local function bO(i)
local s=G.seat(i,n)
if s==nil then return 0 end
return aM(c.x-s.x,c.z-s.z)
end
local aH=now-t.at
local e=t.event
if t.phase=="L"or t.phase=="D"or t.phase=="-"then
return b9,ca,cb,bO(t.turn),0,a7
end
if t.phase=="T"then
local yaw=c1(bO(t.from),bO(t.turn),P(aH/K.SPIN_TURN))
local p=al((aH-K.SPIN_TURN)/(K.SPIN-K.SPIN_TURN))
local dw=1-(1-p)*(1-p)*(1-p)
local f6,g8,g9=G.near_spot(t,t.turn)
if f6==nil then return b9,ca,cb,yaw,0,a7 end
local y=ca+(g8-ca)*al(p*3)
return b9+(f6-b9)*dw,y,cb+(g9-cb)*dw,yaw,0,a7
end
local function a8(i)
local ha,hb,hc,yaw=G.near_spot(t,i)
return{ha,hb,hc,yaw,0,a7}
end
local cc=e.kind=="F"and e.actor==e.target and ah(e)
if t.phase=="A"and cc then
local to=a8(e.actor)
if to[1]==nil then return nil end
if S.drop==nil or S.drop.serial~=t.serial then
local h=S.gunHeld
S.drop={serial=t.serial,from=h~=nil and{h[1],h[2],h[3],h[4],h[5],h[6]}or nil}
end
local from=S.drop.from
if from==nil or aH>=K.DROP then return to[1],to[2],to[3],to[4],to[5],to[6]end
local p=al(aH/K.DROP)
local x,y,z,yaw,eK,fq=dv(from,to,p*p)
local ec=p>0.7 and O((p-0.7)/0.3*pi)*1.6 or 0
return x,y+ec,z,yaw,eK,fq
end
if t.phase=="R"and(N==nil or N.how==nil or cc)then
local nx,ny,fs,yaw=G.near_spot(t,t.turn)
if nx==nil then return b9,ca,cb,0,0,a7 end
if aH<K.PUT_HANDS then return nx,ny,fs,yaw,0,a7 end
local p=al((aH-K.PUT_HANDS)/(K.PUT-K.PUT_HANDS))
local dA=1-(1-p)*(1-p)
local y=ny+(ca-ny)*al((p-0.75)*4)
return nx+(b9-nx)*dA,y,fs+(cb-fs)*dA,yaw,0,a7
end
if N==nil or N.how==nil or N.rx==nil then
local l=a8(t.turn)
return l[1],l[2],l[3],l[4],l[5],l[6]
end
local ed=N.how
local a2=G.self_gun(N)or{between(N.rx,N.ry,N.rz,N.lx,N.ly,N.lz)}
if a2[1]==nil then a2=a8(N.i)end
local out=a2
if ed=="lift"then
local l=a8(N.i)
if aH<K.GRAB_CLOSE then
out=l
else
local w=P((aH-K.GRAB_CLOSE)/3)
a2[6]=floor(a7*(1-P((aH-K.GRAB_CLOSE-3)/10)))%0x10000
out={dv(l,a2,w)}
end
elseif ed=="put"then
local l=a8(N.i)
a2[6]=floor(a7*P((aH-2)/8))%0x10000
if aH>=K.PUT_DOWN then out=l
elseif aH>=K.PUT_DOWN-2 then out={dv(a2,l,P((aH-K.PUT_DOWN+2)/2))}end
elseif ed=="carry"then
local use=K.USES[G.use_of(t)or"h"]
if aH>=K.CARRY_FROM and aH<use.to then
local v=use.axis or K.CARRY
local f7,f8=O(N.yaw*pi/0x8000),ab(N.yaw*pi/0x8000)
local dx,dy,dz=v[1]*f8+v[3]*f7,v[2],-v[1]*f7+v[3]*f8
local b=K.GRIP_BACK
out={N.rx+dx*b,N.ry+dy*b,N.rz+dz*b,aM(dx,dz),bN(dx,dy,dz),0}
end
end
local g=S.gunHeld or{}
g[1],g[2],g[3],g[4],g[5],g[6],g.serial=out[1],out[2],out[3],out[4],out[5],out[6],t.serial
S.gunHeld=g
return out[1],out[2],out[3],out[4],out[5],out[6]
end
K.SELF_BACK=14
function G.self_gun(aa)
local key=aa.key
if key~="self"and key~="turn_in"and key~="turn_out"and key~="relief"then return nil end
local dX=K.SELF_GUN~=nil and(K.SELF_GUN[aa.ct or 0]or K.SELF_GUN[0])or nil
if dX==nil or aa.sx==nil then return nil end
local row,F=dX.hold,aa.yaw or 0
if key=="self"or aa.rx==nil then
local yaw=(F+row[4])%0x10000
local ft,fu,fv=row[1],row[2],row[3]
if key=="self"and dX.tr~=nil then
local a=(aa.frame or 0)*2*pi/30
local w1,w2,w3=O(a*2),O(a*3+1),O(a*2+2)
local tr=dX.tr
ft=ft+tr[1]*w1+tr[2]*w2+tr[3]*w3
fu=fu+tr[4]*w1+tr[5]*w2+tr[6]*w3
fv=fv+tr[7]*w1+tr[8]*w2+tr[9]*w3
end
local x,y,z=G.body_at(aa.sx,aa.sy,aa.sz,F,ft,fu,fv)
return{x,y,z,yaw,row[5],row[6]}
end
local w=G.self_back(key,aa.frame or 0)
local SW=K.SELF_SWING
local ky=SW[1]*P(w/SW[2])+(1-SW[1])*P((w-SW[4])/(1-SW[4]))
local kp=P((w-SW[3])/(SW[4]-SW[3]+0.05))
local ks=P(w/SW[2])
local yaw=ay((F+dX.aim[1])%0x10000,(F+row[4])%0x10000,ky)
local dB=ay(dX.aim[2],row[5],kp)
local fw=ay(0,row[6],ky)
local ya,pa=yaw*pi/0x8000,dB*pi/0x8000
local dx,dy,dz=O(ya)*ab(pa),-O(pa),ab(ya)*ab(pa)
local s=dX.sa+(dX.sh-dX.sa)*ks
local hd,he,hf=G.body_at(0,0,0,F,dX.eh[1],dX.eh[2],dX.eh[3])
local x=(aa.rx+aa.lx)/2-dx*s-hd*ks
local y=(aa.ry+aa.ly)/2-dy*s-he*ks-(dX.drop or 0)*O(pi*w)
local z=(aa.rz+aa.lz)/2-dz*s-hf*ks
return{x,y,z,yaw,dB,fw}
end
function G.self_back(key,frame,f9)
if key=="self"then return 1 end
if key=="turn_in"then return P((frame or 0)/K.TURN)end
if key=="turn_out"then return 1-P((frame or 0)/K.TURN)end
if key=="relief"then return 1-P(((f9 or frame or 0)-12)/K.TURN)end
return 0
end
K.SELF_GUN={
[0]={hold={8.20,-28.62,44.74,32768,51337,49152},aim={5440,65299},sa=-2.40,sh=74.54,eh={-5.57,0.04,0.20},tr={0.202,-0.070,0.000,0.008,0.021,-0.309,-0.017,0.010,-0.057},drop=8.0,back=14.0,rise=18.0},
[1]={hold={8.20,-22.76,41.73,32768,51337,49152},aim={377,65126},sa=-2.88,sh=75.36,eh={-5.16,-0.15,-0.72},tr={0.183,-0.039,0.000,0.010,0.024,-0.266,-0.019,0.012,-0.078},drop=8.0,back=14.0,rise=12.0},
[2]={hold={-0.00,-34.96,37.38,32768,52793,0},aim={15234,64981},sa=0.36,sh=92.98,eh={0.02,2.34,6.43},tr={0.108,-0.161,0.000,0.000,0.000,-0.126,-0.000,-0.000,0.218},drop=15.0,back=14.0,rise=24.0},
[3]={hold={-8.20,-5.42,67.03,32768,52429,16384},aim={58225,63752},sa=6.55,sh=68.34,eh={4.37,0.18,0.54},tr={0.318,-0.138,-0.000,-0.015,-0.028,-0.488,0.022,-0.019,-0.129},drop=8.0,back=36.0,rise=4.0},
[4]={hold={8.20,-24.93,62.29,32768,51337,49152},aim={7990,64453},sa=3.66,sh=76.86,eh={-5.15,0.12,0.58},tr={0.288,-0.198,0.000,0.010,0.024,-0.492,-0.019,0.012,0.025},drop=8.0,back=30.0,rise=12.0},
}
K.SELF_SWING={0.40,0.45,0.40,0.75}
function G.muzzle_of(x,y,z,yaw,eM,eN)
local ga,fy=yaw*pi/0x8000,eM*pi/0x8000
local d=(eN or K.MUZZLE)*K.GUN_U
return x+O(ga)*ab(fy)*d,y-O(fy)*d,z+ab(ga)*ab(fy)*d
end
local function cd()
return G.find(am())
end
local function a_(t)
local out={}
for i,h in ipairs(t.hearts)do if h>0 then out[#out+1]=i end end
return out
end
function G.aim_order(t,me,c6)
local n=#t.seats
local list={}
for k=n-1,1,-1 do
local s=((me-1+k)%n)+1
if(t.hearts[s]or 0)>0 then list[#list+1]=s end
end
if c6 then list[#list+1]=me end
return list
end
function G.pick_order(t,me,it)
local out={}
for _,s in ipairs(G.aim_order(t,me,false))do
local c7=true
if it=="c"then c7=string.sub(t.skips,s,s)~="1"end
if it=="u"then c7=string.find(t.hands[s]or"","[^u]")~=nil end
if c7 then out[#out+1]=s end
end
return out
end
local aY={}
function G.screen_order(t)
local list=a_(t)
local s=gLakituState
local p,f=s~=nil and s.pos or nil,s~=nil and s.focus or nil
if p==nil or f==nil then return list end
local eO,eP=f.x-p.x,f.z-p.z
if eO*eO+eP*eP<1 then return list end
local n=#t.seats
for _,i in ipairs(list)do
local c8=G.seat(i,n)
if c8~=nil then
local dx,dz=c8.x-p.x,c8.z-p.z
aY[i]=math.atan(dx*-eP+dz*eO,dx*eO+dz*eP)
else
aY[i]=0
end
end
table.sort(list,function(a,b)return aY[a]<aY[b]end)
return list
end
local function bq(list,e8,dir)
if#list==0 then return e8 end
local at=1
for n,v in ipairs(list)do if v==e8 then at=n end end
at=((at-1+dir)%#list)+1
return list[at]
end
function G.watch_spot(g,n)
local c=G.centre()
if c==nil then return nil end
local a=(((g or 0)%16)+0.5)*2*pi/16
local r=G.seat_radius(n)+K.WATCH_OUT
local gb,gc=O(a)*r,ab(a)*r
return c.x+gb,c.y,c.z+gc,aM(-gb,-gc)
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
G.ACT_SIT=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|(ACT_FLAG_STATIONARY or 0x200))
local function dY(m)
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
return false
end
if G.ACT_SIT~=nil then at_load("hook_mario_action",G.ACT_SIT,{every_frame=dY})end
function G.hold_on_stool(m,i,t)
local ee=G.seat(i,#t.seats)
if ee==nil then return end
OF.tablekit.hold_on_seat(m,ee,G.body_yaw(t,i),G.ACT_SIT)
end
local function X(m,ef)
if S.ghosted[ef]then
S.ghosted[ef]=nil
if OF.util.asks(OF.ghostlook,"wear_body")then OF.ghostlook.wear_body(ef,false)end
end
if not S.worn[ef]then return end
S.worn[ef]=nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
function G.draws_out(gd)
return gd~=nil and S.ghosted[gd]==true and gGlobalSyncTable.ofGmKey==K.KEY
end
function G.mario_update(m)
local i0=m.playerIndex or 0
if gGlobalSyncTable.ofGmKey~=K.KEY and not S.worn[i0]then return end
local A=OF.anim
local cq=OF.gamemodes.state()
local fB=cq==OF.gamemodes.ACTIVE or cq==OF.gamemodes.MOMENT or cq==OF.gamemodes.RESULTS
if not fB or A==nil or not OF.util.asks(A,"wear")then
return X(m,i0)
end
local fC=gNetworkPlayers[i0]
if fC==nil or not fC.connected or G.centre()==nil then return X(m,i0)end
local i,t=G.find(fC.globalIndex)
if i==nil or t==nil or t.phase=="-"then return X(m,i0)end
local aI=G.seat(i,#t.seats)
if aI==nil then return X(m,i0)end
local dx,dz=m.pos.x-aI.x,m.pos.z-aI.z
if dx*dx+dz*dz>K.SEAT_NEAR*K.SEAT_NEAR then return X(m,i0)end
local key,frame=G.pose_of(t,i,G.frames(),ai())
aI=G.seat_held(aI,key,frame,m.character~=nil and tonumber(m.character.type)or 0)
local name=K.CLIP[key]
local drawn=OF.groups.draws_body(i0)
if drawn and not A.wear(m,name,frame)then return X(m,i0)end
S.worn[i0]=true
local hg=m.character~=nil and tonumber(m.character.type)or 0
local _,row=aO(name,hg)
if drawn and row~=nil and OF.util.asks(A,"dress")then
A.dress(m,row,row.flags==1 and min(frame,row.frames-1)or frame%row.frames)
end
local yaw=G.body_yaw(t,i)
if S.hidden[i]then G.show_body(m.marioObj,false)end
if(t.hearts[i]or 0)<=0 and OF.util.asks(OF.ghostlook,"wear_body")then
if m.marioObj~=nil then m.marioObj.hookRender=1 end
if not S.ghosted[i0]and OF.util.asks(OF.ghostlook,"vanish_at")then
OF.ghostlook.vanish_at(aI.x,aI.y,aI.z)
end
S.ghosted[i0]=true
OF.ghostlook.wear_body(i0,true)
elseif S.ghosted[i0]then
S.ghosted[i0]=nil
OF.ghostlook.wear_body(i0,false)
end
local cP=m.marioObj~=nil and m.marioObj.header.gfx or nil
if cP~=nil then
cP.angle.y=yaw
cP.pos.x,cP.pos.y,cP.pos.z=aI.x,aI.y,aI.z
end
end
local function a9(m)
if OF.util.asks(OF.input,"freeze")then return OF.input.freeze(m)end
local c=m.controller
c.stickX,c.stickY,c.stickMag=0,0,0
end
function G.bet_input(c,t,dir)
local list=a_(t)
if dir~=0 then S.betSel=bq(G.screen_order(t),S.betSel,dir)end
if S.betSel>#t.seats or t.hearts[S.betSel]==nil or t.hearts[S.betSel]<=0 then
S.betSel=list[1]or 1
end
if OF.util.has_flag(c.buttonPressed,A_BUTTON)and t.seats[S.betSel]~=nil then
OF.util.publish_row(0,K.BET,tostring(t.seats[S.betSel]))
OF.gamemodes.cue("chime",nil,"lsbet")
end
end
local function cr(c,t,i,dir)
local function ao(b)return OF.util.has_flag(c.buttonPressed,b)end
if t.paw==1 then
local hand=t.hands[t.aim]or""
if#hand==0 then return end
if S.stealSel>#hand then S.stealSel=#hand end
if dir~=0 then
local was=S.stealSel
S.stealSel=G.item_step(hand,S.stealSel,dir)
if was~=S.stealSel then OF.gamemodes.round_sound_throttled("lspick",2,SOUND_MENU_CHANGE_SELECT,nil)end
end
if ao(A_BUTTON)then bx("steal",S.stealSel)end
return
end
local hand=t.hands[i]or""
if S.pickFor~=nil then
if string.sub(hand,S.pickFor,S.pickFor)~=S.pickItem then S.pickFor=nil return end
local list=G.pick_order(t,i,S.pickItem)
if#list==0 then S.pickFor=nil return end
if dir~=0 then
local eg=bq(list,S.pickAim,dir)
if eg~=S.pickAim then
S.pickAim=eg
bx("aim",eg)
OF.gamemodes.round_sound_throttled("lsaim",2,SOUND_MENU_CHANGE_SELECT,nil)
end
end
if ao(A_BUTTON)then
bx("item",S.pickFor+K.PICK_TARGET*S.pickAim)
S.pickFor=nil
elseif ao(Z_TRIG)or ao(B_BUTTON)then
S.pickFor=nil
S.itemMode=true
OF.gamemodes.round_sound_throttled("lsview",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
end
return
end
if S.itemMode then
if#hand==0 then S.itemMode=false return end
if S.itemSel>#hand or S.itemSel<1 then S.itemSel=1 end
if dir~=0 then
local was=S.itemSel
S.itemSel=G.item_step(hand,S.itemSel,dir)
if was~=S.itemSel then OF.gamemodes.round_sound_throttled("lspick",2,SOUND_MENU_CHANGE_SELECT,nil)end
end
if ao(A_BUTTON)then
local it=string.sub(hand,S.itemSel,S.itemSel)
S.itemMode=false
if K.ITEM_PICKS[it]then
local list=G.pick_order(t,i,it)
if#list==0 then
OF.gamemodes.round_sound_throttled("lsview",2,SOUND_MENU_CAMERA_BUZZ,nil)
return
end
S.pickFor,S.pickItem=S.itemSel,it
local cQ=t.aim
local eh=false
for _,v in ipairs(list)do if v==cQ then eh=true end end
if not eh then cQ=list[1]end
S.pickAim=cQ
if cQ~=t.aim then bx("aim",cQ)end
OF.gamemodes.round_sound_throttled("lsview",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
return
end
bx("item",S.itemSel)
elseif ao(Z_TRIG)or ao(B_BUTTON)then
S.itemMode=false
OF.gamemodes.round_sound_throttled("lsview",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
end
return
end
if dir~=0 then
local e9=bq(G.aim_order(t,i,true),t.aim,dir)
if e9~=t.aim then
bx("aim",e9)
OF.gamemodes.round_sound_throttled("lsaim",2,SOUND_MENU_CHANGE_SELECT,nil)
end
end
if#hand>0 and ao(Z_TRIG)then
S.itemMode=true
if S.itemSel>#hand or S.itemSel<1 then S.itemSel=1 end
OF.gamemodes.round_sound_throttled("lsview",2,SOUND_MENU_CLICK_FILE_SELECT,nil)
return
end
if ao(A_BUTTON)then bx("fire")end
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.groups~=nil and not OF.groups.in_mode()then return end
local c=m.controller
if c==nil then return end
local i,t=cd()
if t==nil then return end
local dir=0
if math.abs(c.stickX)>40 then
if not S.stickHeld then dir=c.stickX>0 and 1 or-1 end
S.stickHeld=true
else
S.stickHeld=false
end
if OF.util.has_flag(c.buttonPressed,R_JPAD)then dir=1 end
if OF.util.has_flag(c.buttonPressed,L_JPAD)then dir=-1 end
if i~=nil then
if t.phase=="P"and t.turn==i and t.hearts[i]>0 then
cr(c,t,i,dir)
elseif S.itemMode or S.pickFor~=nil then
S.itemMode=false
S.pickFor=nil
elseif t.hearts[i]<=0 then
G.bet_input(c,t,dir)
end
G.hold_on_stool(m,i,t)
return a9(m)
end
if G.ACT_SIT~=nil and m.action==G.ACT_SIT then set_mario_action(m,ACT_IDLE,0)end
if not S.watchSnapped and OF.util.asks(OF.net,"snap_to")then
local x,y,z,yaw=G.watch_spot(am(),#t.seats)
if x~=nil then
OF.net.snap_to(x,y,z,yaw)
S.watchSnapped=true
end
end
G.bet_input(c,t,dir)
a9(m)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local role=OF.gamemodes.role(0)
local i,t=cd()
local g=am()
if g~=nil then
local won=G.ledger_get(gGlobalSyncTable[K.BOOK],g)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=won then OF.util.publish_row(0,"ofScore",won)end
end
if i==nil then return end
if role==K.ROLE and t.hearts[i]<=0 then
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
local function c9()
if S.props==nil then S.props=OF.tablekit.props()end
return S.props
end
local function ag(name,model,x,y,z,scale,yaw,bhv)
return c9():put(name,model,x,y,z,scale,yaw,bhv)
end
local function aL(o,eQ,fD)
if o==nil then return end
o.oFaceAnglePitch=eQ or 0
o.oFaceAngleRoll=fD or 0
end
local function a0(dZ)
c9():sweep(dZ)
end
local function cR()
if S.light~=nil then
OF.util.optional("le_remove_light",nil,S.light)
S.light=nil
end
end
local function da()
c9():drop()
cR()
end
local ei={}
local function own(geo,fallback)
if ei[geo]==nil then
ei[geo]=OF.util.optional("smlua_model_util_get_id",nil,geo)or false
end
return ei[geo]or fallback
end
G.own=own
local bP={
p="of_ls_item_p_geo",r="of_ls_item_r_geo",f="of_ls_item_f_geo",c="of_ls_item_c_geo",
s="of_ls_item_s_geo",t="of_ls_item_t_geo",m="of_ls_item_m_geo",
u="of_ls_item_u_geo",w="of_ls_item_w_geo",
}
local function aC(it)
if it=="h"or bP[it]==nil then return E_MODEL_1UP end
return own(bP[it],E_MODEL_1UP)
end
local function aq(it,k)
if it=="h"then return K.ONEUP_SIZE*(k or 1)end
return K.MODEL_K*K.ITEM_SCALE*(k or 1)
end
local function bA(it,k)
local rest=K.REST[it]or{0,0,0}
if it=="h"then return rest[1]*(k or 1)end
return rest[1]*K.ITEM_SCALE*(k or 1)
end
local function a1(live)
if live then return own("of_wpn_shotshell_geo",E_MODEL_RED_COIN)end
return own("of_ls_blank_geo",E_MODEL_BLUE_COIN)
end
local aR=GRAPH_RENDER_HAS_ANIMATION or 32
K.STANDIN_BODIES={{"E_MODEL_LUIGI",1},{"E_MODEL_TOAD_PLAYER",2},{"E_MODEL_WARIO",4},
{"E_MODEL_WALUIGI",3},{"E_MODEL_MARIO",0}}
local function aW(g)
local n=((g-K.STANDIN-1)%#K.STANDIN_BODIES)+1
local b=K.STANDIN_BODIES[n]
return _G[b[1]]or E_MODEL_MARIO,b[2]
end
local function b2(o,name,frame)
if o==nil or o.header==nil then return end
local A=OF.anim
local row=A~=nil and A.CLIPS~=nil and A.CLIPS[name]or nil
if row==nil then return end
OF.util.optional("smlua_anim_util_set_animation",nil,o,name)
local ej=o.header.gfx
local ek=ej.node
local flags=tonumber(ek.flags)or 0
if OF.util.has_flag(flags,aR)then ek.flags=flags-aR end
local f=floor(frame or 0)
if row.flags==1 then f=U(0,min(f,row.frames-1))else f=f%row.frames end
ej.animInfo.animAccel=0
ej.animInfo.animFrame=f
end
local aX=GRAPH_RENDER_INVISIBLE or 16
function G.show_body(o,show)
if o==nil or o.header==nil then return end
local bQ=o.header.gfx.node
local on=OF.util.has_flag(bQ.flags,aX)
if show and on then bQ.flags=bQ.flags-aX
elseif not show and not on then bQ.flags=bQ.flags+aX end
end
local bR={}
function G.seat_held(s,key,frame,hh)
local gZ=K.SELF_GUN~=nil and K.SELF_GUN[hh or 0]or nil
local fa=P(G.self_back(key,frame)/0.45)
local b=fa*(gZ~=nil and gZ.back or K.SELF_BACK)
if b<=0 then return s end
local h=bR
local by=s.yaw*pi/0x8000
h.rise=fa*(gZ~=nil and gZ.rise or 0)
h.x,h.y,h.z,h.yaw=s.x-O(by)*b,s.y+h.rise,s.z-ab(by)*b,s.yaw
return h
end
local function cs(t,now,d_)
local R=nil
local n=#t.seats
for i,g in ipairs(t.seats)do
local s=G.seat(i,n)
if s~=nil then
local db=0
local yaw=G.body_yaw(t,i)
local key,frame,fc=G.pose_of(t,i,now,d_)
local br=0
if g>=K.STANDIN then
br=select(2,aW(g))or 0
else
local fd=OF.util.local_from_global(g)
local hm=fd~=nil and gMarioStates[fd]or nil
if hm~=nil and hm.character~=nil then br=tonumber(hm.character.type)or 0 end
end
s=G.seat_held(s,key,frame,br)
if g>=K.STANDIN then
local model
model,db=aW(g)
local a3=ag("body"..i,model,s.x,s.y,s.z,1,yaw)
if a3~=nil then
local ge=gNetworkPlayers[0]
a3.globalPlayerIndex=ge~=nil and ge.globalIndex or 0
a3.oIntangibleTimer=-1
a3.oInteractType=0
a3.header.gfx.angle.y=yaw
b2(a3,(aO(K.CLIP[key],db)),frame)
G.show_body(a3,not S.hidden[i])
end
else
local gf=OF.util.local_from_global(g)
local m=gf~=nil and gMarioStates[gf]or nil
if m~=nil and m.character~=nil then db=tonumber(m.character.type)or 0 end
end
if fc~=nil then
local _,row=aO(K.CLIP[key],db)
local hj,hk,hl,hn,ho,hp=G.fists_world(s.x,s.y,s.z,yaw,row,db,frame)
R=S.holderRow or{}
S.holderRow=R
R.i,R.yaw,R.how,R.key,R.frame=i,yaw,fc,key,frame
R.ct,R.sx,R.sy,R.sz=db,s.x,s.y,s.z
R.rx,R.ry,R.rz,R.lx,R.ly,R.lz=hj,hk,hl,hn,ho,hp
end
local el=s==bR and(s.rise or 0)or 0
local top=(K.SEAT_TOP[db+1]or K.STOOL_TOP)+el
local dC=ag("stool"..i,own("of_ls_stool_geo",nil),s.x,s.y-el,s.z,K.MODEL_K,yaw)
if dC~=nil then
OF.util.optional("obj_scale_xyz",nil,dC,K.MODEL_K,K.MODEL_K*top/K.STOOL_TOP,K.MODEL_K)
end
end
end
return R
end
local function ct(c,top,k)
return c.x+(k-(K.LOAD_MOST+1)/2)*13,top+1.5,c.z-36
end
local function ce(a)
return a.x+O(a.yaw*pi/0x8000)*K.GUN_PORT,a.y+1,a.z+ab(a.yaw*pi/0x8000)*K.GUN_PORT
end
local function cS(t,c,top,now)
local count=t.live+t.blank
local bS=now-t.at
if bS<0 then return end
if(tonumber(OF.gamemodes.goFrames)or 0)>0 then
S.loadWait={n=t.loadNo,age=bS}
return
end
local w=S.loadWait
local dD=(w~=nil and w.n==t.loadNo)and U(0,min(w.age,60))or 0
for k=1,count do
local hx=c.x+(k-(count+1)/2)*15
local hz=c.z+40
local dc=86+(k-1)*4
local x,y,z=hx,top+2.6,hz
if bS-dD<k*3+14 then
z=hz+(1-P((bS-dD-k*3)/14))*80
elseif bS>=dc and S.gunAt~=nil then
local p=P((bS-dc)/10)
local hq,py,hr=ce(S.gunAt)
x,y,z=hx+(hq-hx)*p,y+(py-y)*p+O(p*pi)*14,hz+(hr-hz)*p
end
if bS<dc+10 then
local o=ag("load"..k,a1(k<=t.live),x,y,z,K.SHELL_K,0)
aL(o,(0x10000-0x4000)%0x10000,0)
end
end
end
K.SPENT_REST,K.SPENT_GO=30,8
local function cu(t,c,top,now)
local ba=now-t.at
local dd=(t.phase=="A"and t.event.kind=="F")
or G.use_of(t)=="r"
local k=#t.spent
if not dd or k==0 or S.gunAt==nil then return end
local bs=G.eject_at(t)
local bb=bs+K.EJECT_LONG
local de=min(bb+K.SPENT_REST,U(bb+K.SPENT_GO,(t.deadline or 0)-t.at-2))
if ba<bs or ba>=de then return end
local x,y,z=ct(c,top,k)
if ba<bb then
local p=al((ba-bs)/K.EJECT_LONG)
local gg,py,gh=ce(S.gunAt)
local gi=S.gunAt.yaw*pi/0x8000
local q=al(p*4)
local gj,gk=-ab(gi)*10*q,O(gi)*10*q
x,y,z=gg+gj+(x-gg-gj)*p,py+(y-py)*p+O(p*pi)*34,gh+gk+(z-gh-gk)*p
end
local bT=ba<bb
local size=K.SHELL_K*(ba>de-K.SPENT_GO and P((de-ba)/K.SPENT_GO)or 1)
local o=ag("spent",a1(string.sub(t.spent,k,k)=="L"),x,y,z,size,
floor(k*0x2400+(bT and ba*0x1300 or 0))%0x10000)
aL(o,bT and floor(ba*0x1700)%0x10000 or 0,0x4000)
end
function G.eject_at(t)
local e=t.event
if t.phase=="A"and e.kind=="F"and e.actor==e.target and not ah(e)then return K.EJECT_RELIEF end
if t.phase=="U"then return K.USES.r.eject end
return K.EJECT_AT
end
function G.item_spot(i,n,k)
local c,s=G.centre(),G.seat(i,n)
if c==nil or s==nil then return nil end
local dx,dz=c.x-s.x,c.z-s.z
local r=U(1,math.sqrt(dx*dx+dz*dz))
local gl,gm=dx/r,dz/r
local fE=(k%2==1)and-1 or 1
local cv=fE*(K.ITEM_WING+floor((k-1)/2)*K.ITEM_GAP)
return s.x+gl*K.ITEM_IN-gm*cv,s.z+gm*K.ITEM_IN+gl*cv,cv
end
function G.item_step(hand,gn,dir)
local order={}
for k=1,#hand do order[k]=k end
table.sort(order,function(a,b)
local sa=(a%2==1)and-1 or 1
local sb=(b%2==1)and-1 or 1
local va=sa*(K.ITEM_WING+floor((a-1)/2)*K.ITEM_GAP)
local vb=sb*(K.ITEM_WING+floor((b-1)/2)*K.ITEM_GAP)
return va<vb
end)
local at=1
for p,k in ipairs(order)do if k==gn then at=p end end
at=U(1,min(#order,at+dir))
return order[at]or 1
end
function G.item_view(t)
local eo=G.find(am())
if eo==nil or t==nil or t.phase~="P"or t.turn~=eo or(t.hearts[eo]or 0)<=0 then return nil end
if t.paw==1 then return t.aim,S.stealSel end
if S.itemMode and#(t.hands[eo]or"")>0 then return eo,S.itemSel end
return nil
end
local function cw(t,c,top,d0)
local n=#t.seats
local df,d1=G.item_view(t)
for i,hand in ipairs(t.hands)do
local s=G.seat(i,n)
if s~=nil and t.hearts[i]>0 then
for k=1,#hand do
local x,z=G.item_spot(i,n,k)
local ep=0
if df==i and k==d1 then ep=3+O(d0*0.2)*2 end
G.draw_resting("item"..i.."."..k,string.sub(hand,k,k),x,top+ep,z,s.yaw)
end
end
end
end
function G.deg(d)return floor((d or 0)*0x10000/360)%0x10000 end
local function av(hs,py,ht,yaw,x,y,z)
local gp,gq=O(yaw*pi/0x8000),ab(yaw*pi/0x8000)
return hs+x*gq+z*gp,py+y,ht-x*gp+z*gq
end
G.body_at=av
local function bd(x,y,z,yaw,eR,fF)
local r,p,w=(fF or 0)*pi/0x8000,(eR or 0)*pi/0x8000,(yaw or 0)*pi/0x8000
x,y=x*ab(r)-y*O(r),x*O(r)+y*ab(r)
y,z=y*ab(p)-z*O(p),y*O(p)+z*ab(p)
return x*ab(w)+z*O(w),y,-x*O(w)+z*ab(w)
end
G.turned=bd
local function aZ(yaw,eS)
local gs,fG=(yaw or 0)*pi/0x8000,(eS or 0)*pi/0x8000
return O(gs)*ab(fG),-O(fG),ab(gs)*ab(fG)
end
local function bt(keys,cT)
if cT<keys[1][1]or cT>keys[#keys][1]then return nil end
local a,b=keys[1],keys[1]
for n=1,#keys do
if keys[n][1]<=cT then a=keys[n]end
if keys[n][1]>=cT then b=keys[n]break end
end
local k=(b[1]>a[1])and P((cT-a[1])/(b[1]-a[1]))or 0
local out={}
for n=2,8 do out[n]=a[n]+(b[n]-a[n])*k end
return out
end
G.held_at=bt
K.PICK={13.5,37.5}
K.FROM_SLOT={30,60}
local function cf(s,yaw,top,x,z)
local hu,_,hv=av(s.x,0,s.z,yaw,x,0,z)
return hu,top,hv
end
local function aJ(name,it,x,top,z,yaw,size)
local rest=K.REST[it]or{0,0,0}
local o=ag(name,aC(it),x,top+bA(it,size),z,aq(it,size),yaw)
aL(o,G.deg(rest[2]),G.deg(rest[3]))
if it=="t"then
local hw,hA,hB=bd(K.PHONE_HINGE[1],K.PHONE_HINGE[2],K.PHONE_HINGE[3],yaw,G.deg(rest[2]),0)
local k=aq(it,size)
aL(ag(name.."lid",own("of_ls_item_t_lid_geo",nil),x+hw*k*4,top+bA(it,size)+hA*k*4,
z+hB*k*4,k,yaw),(G.deg(rest[2])+0x8000)%0x10000,0)
end
return o
end
G.draw_resting=aJ
local function dg(x,y,z,yaw,dE,k,eT)
local hC,hD,hE=bd(K.PHONE_HINGE[1],K.PHONE_HINGE[2],K.PHONE_HINGE[3],yaw,dE,0)
aL(ag("uselid",own("of_ls_item_t_lid_geo",nil),x+hC*k*4,y+hD*k*4,z+hE*k*4,k,yaw),
(dE+G.deg(eT))%0x10000,0)
end
function G.wrists(t,i)
local s=G.seat(i,#t.seats)
if s==nil then return nil end
local c=G.centre()
local x,_,z=av(s.x,s.y,s.z,s.yaw,0,0,25)
return x,(c~=nil and c.y or s.y)+K.TABLE_TOP+8,z,s.yaw
end
local function dh(t,h,now,top)
local it,cU=G.use_of(t)
if it==nil or h==nil or h.lx==nil then return end
local use=K.USES[it]
local aj=now-t.at
local s=G.seat(h.i,#t.seats)
if s==nil then return end
local yaw=h.yaw
local gt,_,gu=cf(s,yaw,top,K.PICK[1],K.PICK[2])
local key=bt(use.held,aj)
if aj<use.pick then
local eq,eU
if cU then
local v=G.seat(t.event.target,#t.seats)
local c=G.centre()
if v~=nil and c~=nil then
local dx,dz=c.x-v.x,c.z-v.z
local fe=U(1,math.sqrt(dx*dx+dz*dz))
eq,eU=v.x+dx/fe*K.ITEM_IN,v.z+dz/fe*K.ITEM_IN
end
end
if eq==nil then eq,_,eU=cf(s,yaw,top,K.FROM_SLOT[1],K.FROM_SLOT[2])end
local k=P((aj-1)/(use.pick-3))
aJ("useitem",it,eq+(gt-eq)*k,top,eU+(gu-eU)*k,yaw)
elseif key~=nil then
local size=key[8]
if size>0.01 then
local di,bU,dF=(yaw+G.deg(key[5]))%0x10000,G.deg(key[6]),G.deg(key[7])
local gr=K.GRIP[it]or{0,0,0}
local ox,oy,oz
size=size*(1+(K.HELD_UP-1)*P((aj-use.pick)/4))
local ff,fg,fh=av(h.lx,h.ly,h.lz,yaw,K.HOLD_OUT[1],K.HOLD_OUT[2],K.HOLD_OUT[3])
if it=="h"then
ox,oy,oz=av(ff,fg,fh,yaw,key[2]+gr[1],key[3]+gr[2],key[4]+gr[3])
else
local u=K.ITEM_SCALE*size
local dx,dy,dz=bd(key[2]+gr[1],key[3]+gr[2],key[4]+gr[3],di,bU,dF)
ox,oy,oz=ff+dx*u,fg+dy*u,fh+dz*u
end
local o=ag("useitem",aC(it),ox,oy,oz,aq(it,size),di)
aL(o,bU,dF)
if it=="t"then
local fi=180
if use.lid~=nil then
local lk={{use.lid[1][1],use.lid[1][2],0,0,0,0,0,0}}
for n=2,#use.lid do lk[n]={use.lid[n][1],use.lid[n][2],0,0,0,0,0,0}end
local v=bt(lk,U(use.lid[1][1],min(aj,use.lid[#use.lid][1])))
fi=v~=nil and v[2]or 180
end
dg(ox,oy,oz,di,bU,aq(it,size),fi)
end
if it=="c"then S.cuffFrom={ox,oy,oz,serial=t.serial}end
end
elseif use.put~=nil and aj>=use.put then
local k=1-P((aj-use.put-4)/6)
if k>0.02 then aJ("useitem",it,gt,top,gu,yaw,k)end
end
if it=="h"and aj>=27 and aj<40 then
local hF,hG,hH=av(s.x,s.y,s.z,yaw,0,K.CHEST_UP,26)
local k=(aj-27)/13
for n=1,4 do
local a=n*1.57+aj*0.3
ag("usefx"..n,E_MODEL_SPARKLES,hF+ab(a)*(8+14*k),hG+n*4+k*16,hH+O(a)*(8+14*k),0.9,0)
end
elseif it=="c"and aj>=use.throw and aj<use.land then
local gv,hI,hJ,fH=G.wrists(t,t.event.target)
if gv~=nil then
local f=S.cuffFrom
if f==nil or f.serial~=t.serial then f={h.lx,h.ly,h.lz}end
local k=(aj-use.throw)/(use.land-use.throw)
local x,y,z=f[1]+(gv-f[1])*k,f[2]+(hI-f[2])*k+O(k*pi)*34,f[3]+(hJ-f[3])*k
local o=ag("usecuffs",aC("c"),x,y,z,aq("c",1+(K.CUFFS_ON-1)*k),
floor(fH+(1-k)*0x18000)%0x10000)
aL(o,floor((1-k)*0x14000)%0x10000,0)
end
elseif it=="s"and aj>=use.zap and aj<use.zap+9 and S.gunAt~=nil then
local g=S.gunAt
local hK,hL,hM=aZ(g.yaw,g.pitch)
local d=10*K.GUN_U
for n=1,2 do
local j=(aj+n*3)%5
ag("usefx"..n,E_MODEL_SPARKLES,g.x+hK*d+j-2,g.y+hL*d+3+n*2,g.z+hM*d+2-j,
0.7+0.15*n,0)
end
elseif it=="m"and aj>=28 and aj<40 then
local fI,hy,fJ=av(s.x,s.y,s.z,yaw,0,K.HEAD_UP+10,6)
local good=string.sub(t.event.res or"",-1)=="U"
local k=(aj-28)/12
if good then
for n=1,3 do
local a=n*2.1+aj*0.35
ag("usefx"..n,E_MODEL_SPARKLES,fI+ab(a)*14,hy+k*12,fJ+O(a)*14,0.7,0)
end
else
local size=0.7*P(k*3)*P((1-k)*2.5)
if size>0.03 and G.clear_of_lens(fI,hy+k*10,fJ,K.SMOKE_R*size)then
ag("usefx1",own("of_ls_smoke_geo",E_MODEL_SMOKE),fI,hy+k*10,fJ,K.MODEL_K*size,
floor(aj*0x200)%0x10000)
end
end
elseif it=="u"and not cU and aj>=25 and aj<42 then
local k=(aj-25)/17
for n=1,4 do
local a=n*pi/2+aj*0.4
local hN,by,hO=av(s.x,s.y,s.z,yaw,ab(a)*24,20+n*14+k*20,O(a)*24)
ag("usefx"..n,E_MODEL_SPARKLES,hN,by,hO,0.9,0)
end
end
end
local function cy(t,now)
local use=K.USES.c
local er=G.use_of(t)=="c"and now-t.at<use.land
for i=1,#t.seats do
if string.sub(t.skips,i,i)=="1"and t.hearts[i]>0
and not(er and t.event.target==i)then
local x,y,z,yaw=G.wrists(t,i)
if x~=nil then ag("cuffs"..i,aC("c"),x,y,z,aq("c",K.CUFFS_ON),yaw)end
end
end
end
local bB=72
local function bD(t,now)
local it=G.use_of(t)
if it=="f"and now-t.at<K.USES.f.cut then
return own("of_wpn_shotgun_geo",E_MODEL_BULLET_BILL),false
end
local e=t.event
local fK=t.flower==1 or(t.phase=="A"and e.kind=="F"and e.res=="L2")
if fK then return own("of_ls_sawn_geo",nil),true end
return own("of_wpn_shotgun_geo",E_MODEL_BULLET_BILL),false
end
local function dj(t,now,top,fL,gw,gA,es,cV,eV)
local it=G.use_of(t)
local dG=now-t.at
local use=K.USES.f
local gB,gC,gD=aZ(es,cV)
if it=="f"and fL~=nil then
local dl=K.MUZZLE_SAWN*K.GUN_U
local gE,gF,gG=fL+gB*dl,gw+gC*dl,gA+gD*dl
S.cutAt={gE,gF,gG}
if dG<use.cut then
local et=bB*K.GUN_U
S.barrel={fL+gB*et,gw+gC*et,gA+gD*et,es,cV,eV or 0,
at=t.at+use.cut,serial=t.serial}
if dG>=20 then
for n=1,2 do
local j=(dG+n*4)%9
ag("sawdust"..n,E_MODEL_WHITE_PARTICLE_SMALL,gE+(n-1.5)*1.5,gF-j*0.7,gG,0.6,0)
end
end
end
end
local b=S.barrel
if b==nil or(t.flower~=1 and it~="f")then return end
if it=="f"and dG<use.cut then return end
local f=U(0,now-b.at)
local k=al(f/12)
local eW=top+0.9
local y=b[2]-(b[2]-eW)*k*k
local x,z=b[1]+O(b[4]*pi/0x8000+1.2)*5*k,b[3]+ab(b[4]*pi/0x8000+1.2)*5*k
local dH=ay(b[5],0,P(k))
local yaw=(b[4]+floor(0x1800*P(k)))%0x10000
local dx,dy,dz=aZ(yaw,dH)
local eu=bB*K.GUN_U
local o=ag("barrelpiece",own("of_ls_barrel_geo",nil),x-dx*eu,y-dy*eu,z-dz*eu,K.GUN_K,yaw)
aL(o,dH,b[6])
end
K.SMOKE={{at=2,k=2.9,drift=9,side=0},{at=5,k=2.4,drift=15,side=4},
{at=9,k=2.0,drift=21,side=-4},{at=14,k=1.6,drift=26,side=3}}
K.SMOKE_LIFE,K.SMOKE_SWELL,K.SMOKE_SHRINK,K.SMOKE_RISE=34,7,14,30
K.SMOKE_R=8
K.SMOKE_CLEAR=45
local function aB(x,y,z,r)
local s=gLakituState
local p=s~=nil and s.pos or nil
if p==nil then return true end
local dx,dy,dz=x-p.x,y-p.y,z-p.z
local need=K.SMOKE_CLEAR+r
return dx*dx+dy*dy+dz*dz>need*need
end
G.clear_of_lens=aB
local function cW(t,now,gH,gI,gJ,dm,bV,fM)
local e=t.event
if t.phase~="A"or e.kind~="F"or not ah(e)then return end
local cg=now-t.at
if cg>=52 then return end
local from=(e.actor==e.target and S.drop~=nil and S.drop.serial==t.serial)and S.drop.from or nil
if from~=nil then gH,gI,gJ,dm,bV=from[1],from[2],from[3],from[4],from[5]end
local gK,my,gL=G.muzzle_of(gH,gI,gJ,dm,bV,fM and K.MUZZLE_SAWN or nil)
local m=S.muzzle or{}
if cg<3 or S.flashAt~=t.serial then
m[1],m[2],m[3],m[4],m[5]=gK,my,gL,dm or 0,bV or 0
end
S.muzzle=m
if S.flashAt~=t.serial then
S.flashAt=t.serial
if OF.util.asks(OF.arms,"muzzle_light")then OF.arms.muzzle_light(gK,my,gL)end
end
if cg<4 and aB(m[1],m[2],m[3],14)then
local o=ag("flash",own("of_ls_flash_geo",E_MODEL_EXPLOSION),m[1],m[2],m[3],
K.MODEL_K*(1.5-cg*0.25),m[4])
aL(o,m[5],floor(cg*0x2400)%0x10000)
end
local hP,hQ,hR=aZ(m[4],m[5])
local hS,hT=ab(m[4]*pi/0x8000),-O(m[4]*pi/0x8000)
for n,bW in ipairs(K.SMOKE)do
local a=cg-bW.at
if a>=0 and a<K.SMOKE_LIFE then
local p=a/K.SMOKE_LIFE
local out=bW.drift*(1-(1-p)*(1-p))
local x=m[1]+hP*out+hS*bW.side*p+O(a*0.3+n)*1.5
local y=m[2]+hQ*out*0.5+K.SMOKE_RISE*p*p+2*n
local z=m[3]+hR*out+hT*bW.side*p
local size=bW.k*(0.55+0.6*p)
if a<K.SMOKE_SWELL then size=size*P(a/K.SMOKE_SWELL)end
if a>K.SMOKE_LIFE-K.SMOKE_SHRINK then size=size*P((K.SMOKE_LIFE-a)/K.SMOKE_SHRINK)end
if size>0.03 and aB(x,y,z,K.SMOKE_R*size)then
ag("smoke"..n,own("of_ls_smoke_geo",E_MODEL_SMOKE),x,y,z,K.MODEL_K*size,
floor(a*0x180+n*0x3000)%0x10000)
end
end
end
end
local function bf(t,now,bu)
local c=G.centre()
local top=c.y+K.TABLE_TOP
local n=#t.seats
local mk=K.MODEL_K
local fN=G.table_radius(n)
local tab=ag("table",own("of_ls_table_geo",nil),c.x,c.y,c.z,mk,0)
if tab~=nil then OF.util.optional("obj_scale_xyz",nil,tab,mk*fN/100,mk,mk*fN/100)end
ag("lamp",own("of_ls_lamp_geo",nil),c.x,top+K.LAMP_UP,c.z,mk,0)
if S.light==nil then
S.light=OF.util.optional("le_add_light",nil,c.x,top+K.LAMP_UP-40,c.z,255,222,170,
floor(fN*2.6+300),2.2)
end
local bX=cs(t,now,bu)
S.holder=bX
local gx,gy,gz,bY,bg,dI=G.gun_pose(t,bX,now)
local dir=t.dir
local dJ=0
if G.use_of(t)=="w"then
local fj=now-t.at
if fj<K.USES.w.press then dir=-dir
else dJ=floor(dir*0xC000*P((fj-K.USES.w.press)/16))end
end
local spin=t.phase=="T"and(bY or 0)or floor(bu*40*dir+dJ)%0x10000
ag("turntable",own(dir<0 and"of_ls_turntable_r_geo"or"of_ls_turntable_geo",nil),c.x,top,c.z,mk,spin)
local ev=false
if gx~=nil then
local model
model,ev=bD(t,now)
aL(ag("gun",model,gx,gy,gz,K.GUN_K,bY),bg,dI)
local a=S.gunAt or{}
a.x,a.y,a.z,a.yaw,a.pitch=gx,gy,gz,bY or 0,bg or 0
S.gunAt=a
end
dh(t,bX,now,top)
dj(t,now,top,gx,gy,gz,bY,bg,dI)
cy(t,now)
if gx~=nil then cW(t,now,gx,gy,gz,bY,bg,ev)end
if t.phase=="L"then cS(t,c,top,now)end
cu(t,c,top,now)
cw(t,c,top,bu)
a0()
end
local function cz(t)
local e=t.event
if S.lastEvent==e.n then return end
local first=S.lastEvent==nil
S.lastEvent=e.n
if first then return end
local mine=am()
local cX=OF.hud
local can=OF.util.asks(cX,"callout")
if e.kind=="F"then
if ah(e)then
if OF.util.asks(OF.arms,"play")then OF.arms.play("shotgun",nil,1.0)end
S.shakeUntil=ai()+K.SHAKE
if t.seats[e.target]==mine and OF.util.asks(cX,"flash")then cX.flash(nil,0.25,8)end
if can then
local gM=tonumber(string.sub(e.res,2))or 1
cX.callout(gM>=2 and OF.lang.t("LIVE - TWO HEARTS")or OF.lang.t("LIVE"),"bad",nil,true)
end
else
OF.gamemodes.round_sound_throttled("lsclick",3,SOUND_GENERAL2_SWITCH_TICK_SLOW,nil)
if can then
cX.callout(e.actor==e.target and OF.lang.t("BLANK - GO AGAIN")or OF.lang.t("BLANK"),"info",nil,true)
end
end
elseif e.kind=="I"then
OF.gamemodes.round_sound_throttled("lsitem",4,SOUND_MENU_CLICK_FILE_SELECT,nil)
local it=string.sub(e.res,1,1)
local cY=it=="u"and#e.res>=2
local cA=cY and string.sub(e.res,2,2)or it
if can and K.ITEM_NAMES[cA]~=nil then
local fO=cY and OF.lang.fill("Taken: @",K.ITEM_NAMES[cA])or K.ITEM_NAMES[cA]
cX.callout(string.upper(fO),"info",nil,true)
end
elseif e.kind=="X"then
S.secret=nil
OF.gamemodes.round_sound_throttled("lsload",10,SOUND_GENERAL_OPEN_CHEST,nil)
elseif e.kind=="C"then
if can then cX.callout(OF.lang.t("THE WIRES ARE CUT"),"warn",nil)end
elseif e.kind=="W"then
if can then cX.callout(OF.lang.t("LAST SPARK"),"good",nil)end
end
end
K.USE_SOUNDS={
h={{12,SOUND_GENERAL2_1UP_APPEAR},{28,SOUND_GENERAL_COLLECT_1UP}},
r={{18,SOUND_GENERAL_SWISH_AIR},{27,SOUND_GENERAL_SWISH_WATER},{31,SOUND_GENERAL_SWISH_WATER},
{35,SOUND_GENERAL_SWISH_WATER},{42,SOUND_ACTION_METAL_STEP_TIPTOE},
{54,SOUND_GENERAL2_SWITCH_TICK_FAST}},
p={{18,SOUND_MENU_CAMERA_ZOOM_IN},{36,SOUND_MENU_CAMERA_ZOOM_OUT}},
c={{15,SOUND_GENERAL_CHAIN_CHOMP1},{22,SOUND_GENERAL_SWISH_AIR},{35,SOUND_ACTION_METAL_BONK}},
f={{20,SOUND_ACTION_KEY_SWISH},{26,SOUND_ACTION_KEY_SWISH},{32,SOUND_ACTION_KEY_SWISH},
{38,SOUND_ACTION_KEY_SWISH},{44,SOUND_GENERAL2_SWITCH_TICK_SLOW},{50,SOUND_ACTION_METAL_LANDING}},
t={{17,SOUND_GENERAL2_ROTATING_BLOCK_CLICK},{25,SOUND_MENU_MESSAGE_APPEAR},
{31,SOUND_MENU_MESSAGE_NEXT_PAGE},{42,SOUND_GENERAL2_ROTATING_BLOCK_CLICK}},
s={{20,SOUND_AIR_AMP_BUZZ},{22,SOUND_GENERAL2_PURPLE_SWITCH}},
m={{22,SOUND_MENU_CLICK_CHANGE_VIEW},{25,SOUND_GENERAL_SWISH_WATER}},
u={{23,SOUND_MENU_CLICK_CHANGE_VIEW},{25,SOUND_GENERAL_SHORT_STAR}},
w={{21,SOUND_MENU_CLICK_CHANGE_VIEW},{24,SOUND_GENERAL2_SWITCH_TICK_FAST},
{28,SOUND_GENERAL2_SWITCH_TICK_FAST},{32,SOUND_GENERAL2_SWITCH_TICK_FAST}},
}
local function bZ(t,now)
local bh=now-t.at
if S.soundAt==now then return end
S.soundAt=now
if t.phase=="T"and bh<K.SPIN_TURN and bh%4==0 then
OF.gamemodes.round_sound_throttled("lsspin",2,SOUND_GENERAL2_SWITCH_TICK_FAST,nil)
elseif t.phase=="L"and bh>=86 and(bh-86)%4==0 and(bh-86)/4<t.live+t.blank then
OF.gamemodes.round_sound_throttled("lsin",2,SOUND_ACTION_METAL_STEP,nil)
elseif t.phase=="A"and bh==G.eject_at(t)-2 and t.event.kind=="F"
and not(t.event.actor==t.event.target and ah(t.event))then
OF.gamemodes.round_sound_throttled("lsrack",4,SOUND_GENERAL2_SWITCH_TICK_FAST,nil)
elseif t.phase=="G"and bh==K.GRAB_CLOSE then
OF.gamemodes.round_sound_throttled("lslift",4,SOUND_ACTION_METAL_LANDING,nil)
elseif t.phase=="U"then
local it=G.use_of(t)
for _,ew in ipairs(it~=nil and K.USE_SOUNDS[it]or{})do
if ew[1]==bh and ew[2]~=nil then
OF.gamemodes.round_sound_throttled("lsuse"..it..bh,2,ew[2],nil)
end
end
end
end
function G.ending_shows(dK)
local over=dK==OF.gamemodes.MOMENT or dK==OF.gamemodes.RESULTS
if not over then G.endAt=nil
elseif G.endAt==nil then G.endAt=G.frames()end
return over
end
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.OFF then return end
if G.centre()==nil then return end
local t=G.table_state()
local dL=OF.gamemodes.state()
if t~=nil and t.phase~="-"and dL==OF.gamemodes.ACTIVE then
local now=G.frames()
cz(t)
bZ(t,now)
bf(t,now,ai())
G.hold_camera(t,now)
elseif t~=nil and t.phase~="-"and G.ending_shows(dL)then
bf(t,G.endAt or G.frames(),ai())
G.release_camera()
else
a0()
G.release_camera()
end
end
local function fW(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
local function camera()
if S.camera==nil then S.camera=OF.tablekit.camera(K.KEY)end
return S.camera
end
function G.release_camera()
if S.hidden~=nil then for k in pairs(S.hidden)do S.hidden[k]=nil end end
camera():release()
end
function G.camera_goal(t,now)
S.selfShot=nil
if G.camOverride~=nil then
local o=G.camOverride
return o[1],o[2],o[3],o[4],o[5],o[6]
end
local c=G.centre()
local top=c.y+K.TABLE_TOP
local n=#t.seats
local ic=G.seat_radius(n)
local fk=now-t.at
local function wide()
return c.x,top+150,c.z+min(ic,260)*0.55+150,c.x,top+10,c.z
end
if t.phase=="D"then return wide()end
if t.phase=="L"then
if fk<84 then return c.x,top+120,c.z+170,c.x,top+4,c.z+30 end
return c.x+70,top+95,c.z+110,c.x,top+4,c.z
end
local actor=t.turn
if t.phase=="A"and t.event.kind=="F"then actor=t.event.actor end
local s=G.seat(actor,n)
if s==nil then return wide()end
local fx,fz=O(s.yaw*pi/0x8000),ab(s.yaw*pi/0x8000)
if t.phase=="T"then
return c.x+fx*70,top+85,c.z+fz*70,c.x+(s.x-c.x)*0.55,top+30,c.z+(s.z-c.z)*0.55
end
if t.phase=="G"then
return s.x+fx*150+fz*70,top+48,s.z+fz*150-fx*70,s.x+fx*32,s.y+60,s.z+fz*32
end
if t.phase=="R"then
return s.x+fx*150-fz*60,top+70,s.z+fz*150+fx*60,s.x+fx*45,s.y+50,s.z+fz*45
end
if t.phase=="U"then
return G.use_camera(t,now,s,fx,fz,top,c)
end
local dM=G.item_view(t)
if dM~=nil then
local ix,iz=0,0
local vs=G.seat(dM,n)or s
local vx,vz=c.x-vs.x,c.z-vs.z
local vl=U(1,math.sqrt(vx*vx+vz*vz))
vx,vz=vx/vl,vz/vl
ix,iz=vs.x+vx*K.ITEM_IN,vs.z+vz*K.ITEM_IN
return ix-vx*5,top+215,iz-vz*5,ix+vx*22,top,iz+vz*22
end
local target=(t.phase=="S"or t.phase=="A")and t.event.target or t.aim
if target==actor and(t.phase=="P"or t.phase=="S"or t.phase=="A")then
local p=0
if t.phase=="S"then p=al(fk/K.HANG_SELF)elseif t.phase=="A"then p=1 end
local d=K.SELF_FAR-(K.SELF_FAR-K.SELF_NEAR)*P(p)
local gN,sa=ab(K.SELF_TURN),O(K.SELF_TURN)
local hU,hV=fx*gN+fz*sa,fz*gN-fx*sa
S.selfShot=actor
return s.x+hU*d,top+K.SELF_UP,s.z+hV*d,s.x+fx*12,s.y+64,s.z+fz*12
end
if t.phase=="S"or t.phase=="A"then
local eX=G.seat(target,n)
local tx,tz=eX~=nil and eX.x or c.x,eX~=nil and eX.z or c.z
local mx,mz=(s.x+tx)/2,(s.z+tz)/2
local dx,dz=tx-s.x,tz-s.z
local ex=U(1,math.sqrt(dx*dx+dz*dz))
local eY,nz=-dz/ex,dx/ex
if(c.x-mx)*eY+(c.z-mz)*nz<0 then eY,nz=-eY,-nz end
local back=min(ex*K.SIDE_BACK+60,ic+180)
return mx+eY*back,top+130,mz+nz*back,mx,s.y+62,mz
end
local ts=target~=actor and G.seat(target,n)or nil
if ts~=nil then
local dx,dz=s.x-ts.x,s.z-ts.z
local gO=U(1,math.sqrt(dx*dx+dz*dz))
dx,dz=dx/gO,dz/gO
local hW,hX=dz,-dx
local o=K.OVER
return s.x+dx*o[1]+hW*o[2],s.y+o[3],s.z+dz*o[1]+hX*o[2],
ts.x+(s.x-ts.x)*0.15,ts.y+o[4],ts.z+(s.z-ts.z)*0.15
end
return s.x-fx*85-fz*55,s.y+135,s.z-fz*85+fx*55,s.x+fx*45,s.y+58,s.z+fz*45
end
function G.use_cam(t,now)
local it=G.use_of(t)
local use=it~=nil and K.USES[it]or nil
if use==nil then return 1,"face"end
local gP=now-t.at
local n,kind=1,"face"
for k,fl in ipairs(use.cams)do
if gP>=fl[1]then n,kind=k,fl[2]end
end
return n,kind
end
function G.use_camera(t,now,s,b3,b4,top,c)
local _,kind=G.use_cam(t,now)
local lx,lz=b4,-b3
local g=S.gunAt
if(kind=="port"or kind=="gun"or kind=="glass")and g~=nil then
local px,py,pz=g.x+O(g.yaw*pi/0x8000)*K.GUN_PORT,g.y+1,g.z+ab(g.yaw*pi/0x8000)*K.GUN_PORT
if kind=="glass"then
return px+b3*85-lx*85,py+22,pz+b4*85-lz*85,px+lx*8,py+12,pz+lz*8
end
return s.x-lx*120+b3*75,py+30,s.z-lz*120+b4*75,px+lx*8+b3*6,py+4,pz+lz*8+b4*6
end
if kind=="saw"and S.cutAt~=nil and g~=nil then
local q=S.cutAt
return s.x-lx*105+b3*95,q[2]+26,s.z-lz*105+b4*95,q[1],q[2]+2,q[3]
end
if kind=="ear"then
return s.x+lx*125+b3*95,s.y+100,s.z+lz*125+b4*95,s.x+lx*12,s.y+82,s.z+lz*12
end
if kind=="throw"or kind=="target"then
local wx,wy,wz,ey=G.wrists(t,t.event.target)
if wx~=nil and kind=="target"then
local gQ,gR=O(ey*pi/0x8000),ab(ey*pi/0x8000)
return wx+gQ*120+gR*50,wy+60,wz+gR*120-gQ*50,wx,wy+8,wz
end
if wx~=nil then
return s.x-b3*70-lx*60,s.y+140,s.z-b4*70-lz*60,wx,wy,wz
end
end
if kind=="table"and c~=nil then
local dx,dz=c.x-s.x,c.z-s.z
local d=U(1,math.sqrt(dx*dx+dz*dz))
return c.x+dx/d*70+lx*50,top+55,c.z+dz/d*70+lz*50,s.x+b3*60,s.y+70,s.z+b4*60
end
return s.x+b3*170-lx*45,top+60,s.z+b4*170-lz*45,s.x+b3*20+lx*14,s.y+74,s.z+b4*20+lz*14
end
S.hidden={}
function G.hide_near(t,gS,py,gT,hY,hZ,h_)
local hidden=S.hidden
for k in pairs(hidden)do hidden[k]=nil end
local n=#t.seats
local actor=t.turn
if t.phase=="A"and t.event.kind=="F"then actor=t.event.actor end
local target=(t.phase=="S"or t.phase=="A")and t.event.target or t.aim
local ez,ly,eA=hY-gS,hZ-py,h_-gT
local cZ=math.sqrt(ez*ez+ly*ly+eA*eA)
if cZ<1 then return end
ez,ly,eA=ez/cZ,ly/cZ,eA/cZ
for i=1,n do
if i~=actor and i~=target then
local s=G.seat(i,n)
if s~=nil then
local sx,sz=O(s.yaw*pi/0x8000),ab(s.yaw*pi/0x8000)
local fP,fQ,fR=s.x+sx*6-gS,s.y+K.HEAD_UP-8-py,s.z+sz*6-gT
local bG=fP*ez+fQ*ly+fR*eA
local gU=fP*fP+fQ*fQ+fR*fR
local fS=gU-bG*bG
local g=t.seats[i]
local gV=g~=nil and g<K.STANDIN and OF.util.local_from_global(g)or nil
local eZ=gV~=nil and S.ghosted[gV]==true
if gU<K.HIDE_NEAR*K.HIDE_NEAR
or(not eZ and bG>0 and bG<min(cZ,K.HIDE_ALONG)and fS<K.HIDE_WIDE*K.HIDE_WIDE)then
hidden[i]=true
end
end
end
end
end
function G.hold_camera(t,now)
local s=gLakituState
local dn=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or t==nil or dn or OF.gamemodes.state()~=OF.gamemodes.ACTIVE
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.release_camera()
return
end
local h0,py,h1,h2,h3,h4=G.camera_goal(t,now)
local beat=t.phase..(t.phase=="P"and tostring(t.turn)or"")
if t.phase=="U"then beat=beat..tostring((G.use_cam(t,now)))end
if t.phase=="P"then
if G.item_view(t)~=nil then beat=beat.."i"
elseif t.aim==t.turn then beat=beat.."s"end
end
local dN=camera()
dN.shakeUntil,dN.shakeLong=S.shakeUntil,K.SHAKE
dN:hold(beat,h0,py,h1,h2,h3,h4,(t.phase=="S"or t.phase=="P")and 0.08 or 0.12)
local at=dN.at
if at~=nil then G.hide_near(t,at.px,at.py,at.pz,at.fx,at.fy,at.fz)end
end
local c_,cB,e_={226,58,48},{70,120,230},{214,170,70}
local e0={255,255,255}
local function b5(b6,t,h5,h6,cC)
local count=t.live+t.blank
local aN=t.phase=="L"and count>0
local cD,cE,eB=12,30,6
local label=aN and OF.lang.fill("@ live  @ blank",tostring(t.live),tostring(t.blank))or""
local lw=aN and b6.ink_width(label,"body")or 0
local tags={}
if t.flower==1 then tags[#tags+1]={OF.lang.t("Sawn off: two hearts"),"warn"}end
if t.cut==1 then tags[#tags+1]={OF.lang.t("No more hearts back"),"bad"}end
if t.turned==1 then tags[#tags+1]={OF.lang.t("Chamber shell turned over"),"warn"}end
local cF=0
for _,h7 in ipairs(tags)do cF=cF+b6.ink_width(h7[1],"body")+24 end
local h=cE+20
local w=aN and(count*(cD+eB)-eB+26+lw+32+cF)or(cF+8)
local x=floor((h5-w)/2)
local y=floor(h6-b6.MARGIN-h-40)
if OF.util.asks(OF.util,"hud_claim_low")and(aN or#tags>0 or(cC or 0)>0)then
y=min(y,floor(OF.util.hud_claim_low(h+(cC or 0))+(cC or 0)))
end
if not aN and#tags==0 then return y end
b6.plate(x,y,w,h,{strip="accent"})
local cx=x+16
if aN then
for k=1,count do
local live=k<=t.live
b6.rect(cx,y+10,cD,cE-8,live and c_ or cB,255)
b6.rect(cx,y+cE+2,cD,8,e_,255)
b6.rect(cx+2,y+12,2,cE-14,e0,90)
cx=cx+cD+eB
end
b6.text_mid(label,cx+10,y+h/2,"body","ink",255,"left")
cx=cx+10+lw+24
end
for _,tg in ipairs(tags)do
b6.text_mid(tg[1],cx,y+h/2,"body",tg[2],255,"left")
cx=cx+b6.ink_width(tg[1],"body")+24
end
return y
end
local dO,dP={x=0,y=0,z=0},{x=0,y=0,z=0}
local bi,b_={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_item_square(e1,t)
local eC,gW=G.item_view(t)
if eC==nil or not OF.util.asks(OF.util,"world_screen")then return false end
local x,z=G.item_spot(eC,#t.seats,gW)
local c=G.centre()
if x==nil or c==nil then return false end
local top=c.y+K.TABLE_TOP
dO.x,dO.y,dO.z=x,top+3,z
dP.x,dP.y,dP.z=x+8,top+3,z
if not OF.util.world_screen(dO,bi)or not OF.util.world_screen(dP,b_)then return false end
local dx,dy=b_.x-bi.x,b_.y-bi.y
local fT=math.sqrt(dx*dx+dy*dy)/8
local e2=1+0.06*O(ai()*0.18)
local size=floor(U(24,fT*15)*e2)
local th=U(3,floor(size/14))
local x0,y0=floor(bi.x-size/2),floor(bi.y-size/2)
for pass=1,2 do
local o=pass==1 and 2 or 0
local cG=pass==1 and{20,16,8}or"accent"
local a=pass==1 and 170 or 255
e1.rect(x0-o,y0-o,size+2*o,th+2*o,cG,a)
e1.rect(x0-o,y0+size-th-o,size+2*o,th+2*o,cG,a)
e1.rect(x0-o,y0-o,th+2*o,size+2*o,cG,a)
e1.rect(x0+size-th-o,y0-o,th+2*o,size+2*o,cG,a)
end
return true
end
local function bC(cH,hand,c0,e3,h8,title)
if#hand==0 then return end
if c0>#hand then c0=#hand end
local it=string.sub(hand,c0,c0)
local eD=OF.lang.fill(title,K.ITEM_NAMES[it]or"?")
local count=OF.lang.fill("@ of @",tostring(c0),tostring(#hand))
local help=K.ITEM_HELP[it]or""
local h9=cH.ink_width(eD,"body")
local ia=cH.ink_width(count,"body")
local pw=cH.ink_width(help,"body")
local w=U(h9+ia+32,pw)+32
local h=64
local x=floor((h8-w)/2)
local y=e3-h-(cH.S~=nil and cH.S.s3 or 16)-8
cH.plate(x,y,w,h,{strip="info",lit=true})
cH.text_mid(eD,x+16,y+19,"body","ink",255,"left")
cH.text_mid(count,x+w-16,y+19,"body","mute",255,"right")
cH.text_mid(help,x+16,y+45,"body","ink2",255,"left")
end
local function bj(fU,eE,y,ib,strip)
local w=fU.ink_width(eE,"body")+32
local x=floor((ib-w)/2)
fU.plate(x,y,w,34,{strip=strip})
fU.text_mid(eE,x+16,y+17,"body","ink",255,"left")
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local t=G.table_state()
local H2=OF.hud
if t==nil or H2==nil or t.phase=="-"then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local d2,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
local mi=G.find(am())
local mine=mi~=nil and t.turn==mi and t.phase=="P"and t.hearts[mi]>0
local rows={}
for i,g in ipairs(t.seats)do
local h=t.hearts[i]or 0
local right=h>0 and tostring(h)or OF.lang.t("out")
if h>0 and string.sub(t.skips,i,i)=="1"then right=OF.lang.t("cuffed").." "..right end
rows[#rows+1]={name=ad(g),right=right,out=h<=0,dim=h<=0,
localIndex=g<K.STANDIN and OF.util.local_from_global(g)or nil}
end
OF.util.board(d2*0.03,sh*0.24,OF.lang.t("Hearts"),rows,{width=200,column=150})
if t.phase=="S"then return end
local b0=t.phase~="D"and(mi==nil or t.hearts[mi]<=0)
local over=((mine and(t.paw==1 or S.itemMode))and 92)or(b0 and 48)or 0
local bw=b5(H2,t,d2,sh,over)or(sh-H2.MARGIN-90)
local aP=ad(t.seats[t.turn])
local line
if t.phase=="L"then
line=OF.lang.fill("Load @ - count the shells",tostring(t.loadNo))
elseif t.phase=="D"then
line=OF.lang.t("The table is decided")
elseif mine and t.paw==1 then
line=OF.lang.fill("Energy Mushroom - take one from @",ad(t.seats[t.aim]))
elseif mine and S.pickFor~=nil then
local who=ad(t.seats[S.pickAim or t.aim])
line=S.pickItem=="c"and OF.lang.fill("Handcuffs - cuff @?",who)
or OF.lang.fill("Energy Mushroom - take from @?",who)
elseif mine then
local left=U(0,math.ceil((t.deadline-G.frames())/30))
local at=t.aim==mi and OF.lang.t("yourself")or ad(t.seats[t.aim])
line=OF.lang.fill("Your turn - aiming at @ - @ s",at,tostring(left))
OF.gamemodes.cue("tick",nil,nil,left)
elseif t.phase=="P"and t.aim~=t.turn then
line=OF.lang.fill("@ has the gun - aiming at @",aP,ad(t.seats[t.aim]))
elseif t.phase=="P"then
line=OF.lang.fill("@ has the gun - aiming at themself",aP)
else
line=OF.lang.fill("@ has the gun",aP)
end
if OF.util.asks(H2,"state_line")then
H2.state_line("lsturn",line,{prio=40,tone=mine and"accent"or"ink2"})
end
if mine and t.paw==1 then
G.draw_item_square(H2,t)
bC(H2,t.hands[t.aim]or"",S.stealSel,bw,d2,"Take: @")
H2.hints({{"move",OF.lang.t("Pick")},{"jump",OF.lang.t("Take it")}})
elseif mine and S.pickFor~=nil then
H2.hints({{"move",OF.lang.t("Pick a player")},
{"jump",S.pickItem=="c"and OF.lang.t("Cuff")or OF.lang.t("Take from them")},
{"crouch",OF.lang.t("Back to the items")}})
elseif mine and S.itemMode then
G.draw_item_square(H2,t)
bC(H2,t.hands[mi]or"",S.itemSel,bw,d2,"Item: @")
H2.hints({{"move",OF.lang.t("Pick")},{"jump",OF.lang.t("Use")},{"crouch",OF.lang.t("Back to the gun")}})
elseif mine then
local cI={{"move",OF.lang.t("Aim")},{"jump",OF.lang.t("Fire")}}
if#(t.hands[mi]or"")>0 then
cI[#cI+1]={"crouch",OF.lang.t("Items")}
end
H2.hints(cI)
elseif b0 then
local dQ=t.seats[S.betSel]
local row=gPlayerSyncTable[0]
local fm=row~=nil and tonumber(row[K.BET])or nil
local eF=OF.lang.fill("Who loses the next heart? @",dQ~=nil and ad(dQ)or"?")
if fm~=nil then eF=OF.lang.fill("Next heart: @ - your bet @",dQ~=nil and ad(dQ)or"?",ad(fm))end
bj(H2,eF,bw-44,d2,"gold")
H2.hints({{"move",OF.lang.t("Pick")},{"jump",OF.lang.t("Bet")}})
end
if S.secret~=nil and mi~=nil and ai()-S.secret.at<240 then
local what=S.secret.live and OF.lang.t("LIVE")or OF.lang.t("a blank")
local eG=S.secret.kind=="p"and OF.lang.fill("Through the glass: the chamber holds @",what)
or OF.lang.fill("The voice on the phone: shell @ is @",tostring(S.secret.pos),what)
local w=H2.ink_width(eG,"body")+32
local x,y=floor((d2-w)/2),floor(sh*0.3)
H2.plate(x,y,w,36,{strip=S.secret.live and"bad"or"info",lit=true})
H2.text_mid(eG,x+16,y+18,"body",S.secret.live and"bad"or"info",255,"left")
end
end
function G.stand_up()
local m0=gMarioStates[0]
if G.ACT_SIT~=nil and m0~=nil and m0.action==G.ACT_SIT then set_mario_action(m0,ACT_IDLE,0)end
end
function mode.cleanup()
da()
G.release_camera()
G.stand_up()
for gX in pairs(S.worn)do
local m=gMarioStates[gX]
if m~=nil then X(m,gX)end
end
for gY in pairs(S.ghosted)do
S.ghosted[gY]=nil
if OF.util.asks(OF.ghostlook,"wear_body")then OF.ghostlook.wear_body(gY,false)end
end
if OF.util.is_host()then
for _,key in ipairs(K.KEYS)do OF.util.publish(key,nil)end
OF.util.publish(K.BOOK,nil)
H.t,H.chamber,H.pending,H.dealt=nil,{},nil,nil
end
local row=gPlayerSyncTable[0]
if row~=nil and row[K.BET]~=nil then OF.util.publish_row(0,K.BET,nil)end
bL()
return true
end
mode.forget=bL
mode.draws_out=function(i)return G.draws_out(i)end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
OF.gamemodes.register(mode)
