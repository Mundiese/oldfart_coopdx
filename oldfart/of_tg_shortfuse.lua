OF=OF or{}
OF.tgfuse=OF.tgfuse or{}
local G=OF.tgfuse
local function TT()return OF.ttcore end
local function DK()return OF.tgdecks end
local TK=OF.tablekit
local floor,aB,min=math.floor,math.max,math.min
G.BOMB,G.SNIP,G.PEEK,G.DODGE,G.PASS2,G.SCRAMBLE,G.SWIPE,G.HALT,G.DUD=0,1,2,3,4,5,6,7,8
G.COUNT={[2]=5,[3]=5,[4]=4,[5]=4,[6]=5,[7]=5,[8]=10}G.SNIPS=6
G.DEAL,G.DEAL_QUICK=5,4
G.PEEK_SEE=3
G.WINDOW=90
G.SNIP_CLOCK=300
G.MOST_SEATS=5
G.WORDS={[0]="Bob-omb","Snip","Peek","Dodge","Pass 2","Scramble","Swipe","Halt","Dud"}
local aQ="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function ab(id)return string.sub(aQ,id+1,id+1)end
local function ai(ch)if ch==nil or ch==""or ch=="-"then return nil end
local k=string.find(aQ,ch,1,true)return k~=nil and k-1 or nil
end
G.ch_of,G.id_of=ab,ai
function G.playable(id)return id==G.PEEK or id==G.DODGE or id==G.PASS2 or id==G.SCRAMBLE or id==G.SWIPE
end
local function J(hand,id)
local c,bD=0,ab(id)for k=1,#(hand or"")do if string.sub(hand,k,k)==bD then c=c+1 end end
return c
end
G.count_in=J
local function ak(hand,id)
local k=string.find(hand,ab(id),1,true)if k==nil then return hand,false end
return string.sub(hand,1,k-1)..string.sub(hand,k+1),true
end
local function sorted(hand)
local list=TK.chars(hand)table.sort(list,function(a,b)return ai(a)<ai(b)end)return table.concat(list)end
local function T(bl,i)return bl.hand[i]~=nil and not bl.gone[i]and not bl.out[i]end
G.in_game=T
local function ap(bu)
local c=0
for _,i in ipairs(bu.order)do if T(bu,i)then c=c+1 end end
return c
end
local function O(a_,from)
local at=0
for k,i in ipairs(a_.order)do if i==from then at=k end end
for step=1,#a_.order do
local i=a_.order[(at-1+step)%#a_.order+1]if T(a_,i)then return i end
end
return nil
end
local function R(a0,i,ba)a0.step,a0.turn,a0.clock="play",i or 0,nil
a0.turns=ba or 1
a0.pending=nil
end
local function aR(aV,aH)aV.winner=aH
aV.turn,aV.step=0,"play"aV.pending=nil
aV.ev={"W",aH or 0,0}aV.over=true
end
local function aw(a1)for i,k in pairs(a1.peek)do a1.peek[i]=aB(0,k-1)end
for i,d in pairs(a1.plant)do
if d<=0 then a1.plant[i]=nil else a1.plant[i]=d-1 end
end
end
local function ag(a2,aA,aW)for i,k in pairs(a2.peek)do if aA<k then a2.peek[i]=aA end end
for i,d in pairs(a2.plant)do if d>=aA then a2.plant[i]=d+1 end end
a2.plant[aW]=aA
end
local function am(bw)bw.peek,bw.plant={},{}end
function G.host_new(av,rs,order,bi)av.rng,av.rs=bi,rs or 1
av.hand,av.gone,av.out,av.outOrder={},{},{},{}av.peek,av.plant,av.discard={},{},{}av.simul=true
local a3=function(k)return bi:int(0,k-1)end
local aa={}for id,bx in pairs(G.COUNT)do for _=1,bx do aa[#aa+1]=ab(id)end end
table.sort(aa)TK.shuffle(aa,a3)
local bn=av.rs==2 and G.DEAL_QUICK or G.DEAL
for _,i in ipairs(order)do
local h=ab(G.SNIP)for _=1,bn do h=h..table.remove(aa)end
av.hand[i]=sorted(h)end
if av.rs==2 then
local keep=floor(#aa/2)while#aa>keep do table.remove(aa)end
end
local n=#order
local aD=G.SNIPS-n
if n<=3 then aD=min(2,aD)end
for _=1,aB(0,aD)do aa[#aa+1]=ab(G.SNIP)end
local bombs=av.rs==3 and n or n-1
for _=1,bombs do aa[#aa+1]=ab(G.BOMB)end
av.deck=TK.shuffle(aa,a3)R(av,order[1],1)end
local function aj(aI,aE)if not T(aI,aE)then return R(aI,O(aI,aE),1)end
if(aI.turns or 1)>1 then return R(aI,aE,aI.turns-1)end
R(aI,O(aI,aE),1)end
local function aK(gs,X)
local bb=table.remove(gs.deck)if bb==nil then
return aj(gs,X)end
aw(gs)if ai(bb)==G.BOMB then
if J(gs.hand[X],G.SNIP)>0 then
gs.step,gs.turn,gs.clock="snip",X,G.SNIP_CLOCK
gs.ev={"B",X,1}return
end
gs.out[X]=true
gs.outOrder[#gs.outOrder+1]=X
for k=1,#gs.hand[X]do gs.discard[#gs.discard+1]=string.sub(gs.hand[X],k,k)end
gs.discard[#gs.discard+1]=bb
gs.hand[X]=""gs.peek[X],gs.plant[X]=nil,nil
gs.ev={"X",X,0}if ap(gs)<=1 then
for _,i in ipairs(gs.order)do if T(gs,i)then return aR(gs,i)end end
return aR(gs,nil)end
return R(gs,O(gs,X),1)end
gs.hand[X]=sorted(gs.hand[X]..bb)gs.ev={"t",X,0}aj(gs,X)end
local function aX(ad)
local pd=ad.pending
ad.pending=nil
ad.step,ad.clock="play",nil
if pd==nil then return end
local ae=pd.seat
ad.turn=ae
if not T(ad,ae)then return R(ad,O(ad,ae),1)end
if pd.halts%2==1 then
ad.ev={"h",ae,pd.card}return
end
local c=pd.card
if c==G.PEEK then
ad.peek[ae]=G.PEEK_SEE
ad.ev={"p",ae,0}elseif c==G.DODGE then
ad.ev={"o",ae,0}aj(ad,ae)elseif c==G.PASS2 then
local nx=O(ad,ae)
local a4=((ad.turns or 1)>1 and ad.turns or 0)+2
ad.ev={"a",ae,a4}R(ad,nx,a4)elseif c==G.SCRAMBLE then
TK.shuffle(ad.deck,function(k)return ad.rng:int(0,k-1)end)am(ad)ad.ev={"s",ae,0}elseif c==G.SWIPE or c==G.DUD then
local tg=pd.target
local th=T(ad,tg)and ad.hand[tg]or""if#th>0 then
local k=ad.rng:int(1,#th)
local got=string.sub(th,k,k)ad.hand[tg]=string.sub(th,1,k-1)..string.sub(th,k+1)ad.hand[ae]=sorted(ad.hand[ae]..got)end
ad.ev={"w",ae,tg or 0}end
end
function G.host_ask(P,U,ax,x,y)if P.over then return false,"over"end
if ax=="resolve"then
if U~=0 or P.step~="halt"then return false,"phase"end
aX(P)return true
end
if not T(P,U)then return false,"seat"end
if ax=="halt"then
if P.step~="halt"or P.pending==nil then return false,"phase"end
local h,had=ak(P.hand[U],G.HALT)if not had then return false,"nohalt"end
P.hand[U]=h
P.discard[#P.discard+1]=ab(G.HALT)P.pending.halts=P.pending.halts+1
P.clock=G.WINDOW
P.ev={"H",U,P.pending.halts}return true
end
if P.turn~=U then return false,"turn"end
if P.step=="snip"then
if ax~="snip"then return false,"phase"end
local h,had=ak(P.hand[U],G.SNIP)if not had then return false,"nosnip"end
P.hand[U]=h
P.discard[#P.discard+1]=ab(G.SNIP)
local n=#P.deck
local d=floor(tonumber(x)or-1)if d<0 or d>n then d=d<0 and P.rng:int(0,n)or n end
table.insert(P.deck,n-d+1,ab(G.BOMB))ag(P,d,U)P.ev={"n",U,0}aj(P,U)return true
end
if P.step~="play"then return false,"phase"end
if ax=="draw"then
aK(P,U)return true
elseif ax=="play"or ax=="duds"then
local card,target=floor(tonumber(x)or-1),floor(tonumber(y)or 0)if ax=="duds"then card,target=G.DUD,floor(tonumber(x)or 0)end
if ax=="play"and not G.playable(card)then return false,"card"end
local need=ax=="duds"and 2 or 1
if J(P.hand[U],card)<need then return false,"card"end
if card==G.SWIPE or card==G.DUD then
if target==U or not T(P,target)or#P.hand[target]==0 then return false,"target"end
else
target=0
end
for _=1,need do
P.hand[U]=ak(P.hand[U],card)P.discard[#P.discard+1]=ab(card)end
P.pending={seat=U,card=card,target=target,halts=0}P.step,P.turn,P.clock="halt",0,G.WINDOW
P.ev={"c",U,card}return true
end
return false,"act"end
function G.host_auto(bd,a5)if a5==0 then return bd.step=="halt"and"resolve"or nil end
if bd.turn~=a5 then return nil end
if bd.step=="snip"then return"snip",-1 end
if bd.step=="play"then return"draw"end
return nil
end
function G.host_standin(ao,aq)if ao.step=="halt"then
local bo=ao.pending
if bo~=nil and bo.seat~=aq and bo.halts%2==0 and J(ao.hand[aq],G.HALT)>0
and ao.rng:int(0,4)==0 then
return"halt"end
return nil
end
if ao.turn~=aq then return nil end
if ao.step=="snip"then return"snip",ao.rng:int(aB(0,#ao.deck-3),#ao.deck)end
local hand=ao.hand[aq]
local aL=(ao.peek[aq]or 0)>0 and ai(ao.deck[#ao.deck])==G.BOMB
if aL then
for _,c in ipairs({G.DODGE,G.PASS2,G.SCRAMBLE})do
if J(hand,c)>0 then return"play",c end
end
end
if(ao.peek[aq]or 0)==0 and J(hand,G.PEEK)>0 and ao.rng:int(0,2)==0 then return"play",G.PEEK end
if J(hand,G.SWIPE)>0 and ao.rng:int(0,3)==0 then
local bf=O(ao,aq)if bf~=nil and bf~=aq and#ao.hand[bf]>0 then return"play",G.SWIPE,bf end
end
return"draw"end
function G.host_leave(ah,al)
local aC=ah.turn==al
for k=1,#(ah.hand[al]or"")do ah.discard[#ah.discard+1]=string.sub(ah.hand[al],k,k)end
if ah.step=="snip"and aC then
local n=#ah.deck
local d=ah.rng:int(0,n)table.insert(ah.deck,n-d+1,ab(G.BOMB))ag(ah,d,al)end
ah.hand[al]=""ah.gone[al]=true
ah.peek[al],ah.plant[al]=nil,nil
if ah.over then return end
if ap(ah)<=1 then
for _,i in ipairs(ah.order)do if T(ah,i)then return aR(ah,i)end end
return aR(ah,nil)end
if aC then R(ah,O(ah,al),1)end
end
function G.result(bp)
local rows={}
local at={}for k,i in ipairs(bp.outOrder or{})do at[i]=k end
for _,i in ipairs(bp.order)do
local score=1
if at[i]~=nil then score=at[i]-100 end
if bp.gone[i]then score=-9999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(aJ,aF)if aJ.hand==nil or aJ.gone[aF]then return nil end
local aM={}
local k=min(aJ.peek[aF]or 0,#aJ.deck)for d=0,k-1 do aM[#aM+1]=aJ.deck[#aJ.deck-d]end
local aS=aJ.plant[aF]return aJ.hand[aF].."|"..table.concat(aM).."|"..(aS~=nil and tostring(aS)or"")end
local bq={play="p",halt="h",snip="s"}
function G.public(az)
local counts={}for i=1,G.MOST_SEATS do
if az.out[i]then counts[i]="x"elseif az.hand[i]~=nil and not az.gone[i]then counts[i]=tostring(#az.hand[i])else counts[i]=""end
end
local a6=az.pending
local a7=a6~=nil and table.concat({a6.seat,a6.card,a6.target or 0,a6.halts},".")or""return table.concat({"F"..(bq[az.step]or"p"),tostring(#az.deck),tostring(az.turns or 1),table.concat(counts,","),az.discard[#az.discard]or"",a7,tostring(az.winner or 0),table.concat(az.outOrder,".")},"|")end
function G.read(bz)
local f={}for part in string.gmatch((bz or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<8 or string.sub(f[1],1,1)~="F"then return nil end
local st=string.sub(f[1],2,2)
local aY={step=st=="h"and"halt"or(st=="s"and"snip"or"play"),pile=tonumber(f[2])or 0,turns=tonumber(f[3])or 1,count={},out={},top=f[5]~=""and f[5]or nil,winner=tonumber(f[7])or 0,outOrder={}}
local k=0
for c in string.gmatch(f[4]..",","([^,]*),")do
k=k+1
if c=="x"then aY.out[k]=true else aY.count[k]=tonumber(c)end
end
local a,c,bE,h=string.match(f[6],"^(%d+)%.(%d+)%.(%d+)%.(%d+)$")if a~=nil then aY.pending={seat=tonumber(a),card=tonumber(c),target=tonumber(bE),halts=tonumber(h)}end
for s in string.gmatch(f[8],"(%d+)")do aY.outOrder[#aY.outOrder+1]=tonumber(s)end
return aY
end
function G.mine(n,t)
local p=TT().my_private(n,t)
local hand,br,bg=string.match(p,"^([^|]*)|([^|]*)|(%d*)$")if hand==nil then return p,"",nil end
return hand,br,tonumber(bg)end
function G.seat_word(t,i)
local bh=t.vw
if not bh then return nil end
if bh.out[i]then return OF.lang.t("blown up")end
local c=bh.count[i]if c==nil then return nil end
if bh.winner==i then return OF.lang.t("last one standing")end
return OF.lang.fill("@ cards",tostring(c))end
function G.status(n,t,i)
local aN=t.vw
if not aN or t.state~="T"then return nil end
if aN.step=="halt"and aN.pending~=nil and aN.pending.seat~=i then
return OF.lang.t("A play hangs - Y: Halt it"),"accent"end
if t.turn~=i then return nil end
if aN.step=="snip"then return OF.lang.t("Snip! Pick how deep the Bob-omb goes back"),"accent"end
if aN.turns>1 then return OF.lang.fill("Your turn - @ turns to play",tostring(aN.turns)),"good"end
return OF.lang.t("Your turn - play cards, then take one"),"good"end
function G.hints(t,i)
local bs=t.vw
if not bs then return{}end
if bs.step=="halt"then return{{"Y",OF.lang.t("Halt!")}}end
if t.turn~=i then return{}end
local n=TT().my_seat()
local bA=n~=nil and TT().selection(n)or{}if bs.step=="snip"then return{{"Stick",OF.lang.t("Depth")},{"A",OF.lang.t("Put it there")},{"Z",OF.lang.t("Anywhere")}}end
if bA.aim~=nil then return{{"Stick",OF.lang.t("Whom")},{"A",OF.lang.t("Swipe")},{"B",OF.lang.t("Back")}}end
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Play it")},{"Y",OF.lang.t("Two Duds")},{"Z",OF.lang.t("Take the top card")}}end
local function ay(t,bB,i,n)
local out={}for k=1,t.n do
if k~=i and t.seats[k]~=nil and not bB.out[k]and(bB.count[k]or 0)>0 then out[#out+1]=k end
end
if n~=nil and OF.util.asks(OF.ttdraw,"screen_order")then return OF.ttdraw.screen_order(n,i,out)end
return out
end
function G.camera(n,t,i,D)
local a8=TT().selection(n)
local bt=t.vw
if a8==nil or a8.aim==nil or not bt or t.state~="T"or t.turn~=i or bt.step=="snip"then return nil end
local list=ay(t,bt,i,n)
local who=list[a8.who or 1]if who==nil then return nil end
return D.aim_camera(n,i,who)end
function G.first_card(n,t,i,hand)
local bC=t.vw
if not bC or bC.step~="play"then return nil end
for k=1,#hand do
local id=ai(string.sub(hand,k,k))if id~=nil and(G.playable(id)or id==G.SWIPE)then return k end
end
return nil
end
function G.input(n,t,i,c,dx,dy,N)
local aO=t.vw
if not aO or t.state~="T"then
N.aim=nil
return
end
local hand=G.mine(n,t)if aO.step=="halt"then
N.aim=nil
if TT().pressed(c,Y_BUTTON or 0x0080)and J(hand,G.HALT)>0 then TT().move(n,t,"halt")end
return
end
if t.turn~=i then
N.aim=nil
return
end
if aO.step=="snip"then
N.depth=aB(0,min(aO.pile,N.depth or aO.pile))if dx~=0 then N.depth=aB(0,min(aO.pile,N.depth+dx))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"snip",N.depth)elseif TT().pressed(c,Z_TRIG or 0x2000)then TT().move(n,t,"snip",-1)end
return
end
N.depth=nil
if N.aim~=nil then
local list=ay(t,aO,i,n)if#list==0 then N.aim=nil return end
N.who=aB(1,min(#list,N.who or 1))if dx~=0 then N.who=(N.who-1+dx)%#list+1 end
if TT().pressed(c,A_BUTTON or 0x8000)then
if N.aim==G.DUD then TT().move(n,t,"duds",list[N.who])else TT().move(n,t,"play",G.SWIPE,list[N.who])end
N.aim=nil
elseif TT().pressed(c,B_BUTTON or 0x4000)then
N.aim=nil
end
return
end
N.cur=aB(1,min(#hand,N.cur or 1))if dx~=0 and#hand>0 then N.cur=(N.cur-1+dx)%#hand+1 end
if TT().pressed(c,A_BUTTON or 0x8000)and#hand>0 then
local id=ai(string.sub(hand,N.cur,N.cur))if id==G.SWIPE then
N.aim,N.who=G.SWIPE,1
elseif id~=nil and G.playable(id)then
TT().move(n,t,"play",id)end
elseif TT().pressed(c,Y_BUTTON or 0x0080)and J(hand,G.DUD)>=2 then
N.aim,N.who=G.DUD,1
elseif TT().pressed(c,Z_TRIG or 0x2000)then
TT().move(n,t,"draw")end
end
function G.props(n,t,D,now)
local a9=t.vw
if not a9 then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-26,0.4)DK().pile(n,"pile","sf",min(a9.pile,40),x,y,z,c.yaw,nil)if a9.top~=nil then
local tx,ty,tz=D.toward(n,-1,20,14,0.8)
local e=t.ev
local from=(e.kind=="c"or e.kind=="H"or e.kind=="n"or e.kind=="X")and TT().seat_spot(n,e.seat)or nil
DK().dealt(n,"top"..((from~=nil)and e.n or 0),"sf",a9.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local bF=D.radius(n)for i=1,t.n do
local bj=a9.count[i]or 0
if t.seats[i]~=nil and bj>0 then
D.seat_hand(n,i,bj,false,8,0,"sf")end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"or e.kind=="n"or e.kind=="w"then D.play(n,"card")elseif e.kind=="H"or e.kind=="B"then D.play(n,"call")elseif e.kind=="X"then
D.play(n,"call")D.react_seat(t,e.seat,false)elseif e.kind=="G"and t.vw and t.vw.winner>0 then
D.react_seat(t,t.vw.winner,true)end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if vw.top~=nil then DK().hud_card(H2,"sf",vw.top,floor(sw/2-20),top,40,255)end
local aP=OF.lang.fill("Pile @",tostring(vw.pile))if vw.turns>1 and t.turn~=0 and t.seats[t.turn]~=nil then
aP=aP.."  -  "..OF.lang.fill("@ owes @ turns",TT().name_of(t.seats[t.turn]),tostring(vw.turns))end
D.line(H2,aP,top+66,sw,"gold")
local hand,aG,aT=G.mine(n,t)
local aU=TT().selection(n)or{}
local mine=t.state=="T"and t.turn==i
if#hand>0 and not vw.out[i]then
local bk={}for k=1,#hand do
local id=ai(string.sub(hand,k,k))bk[k]=mine and vw.step=="play"and not(G.playable(id)or(id==G.DUD and J(hand,G.DUD)>=2))end
D.hand_bar(H2,"sf",TK.chars(hand),sw,sh,mine and vw.step=="play"and aU.cur or nil,nil,bk)end
if#aG>0 then
local x=floor(sw-H2.MARGIN-#aG*46)H2.text(OF.lang.t("Next in the pile:"),x,top-24,"body","paper",255,"left")for k=1,#aG do DK().hud_card(H2,"sf",string.sub(aG,k,k),x+(k-1)*46,top,40,255)end
end
local aZ=vw.pending
if vw.step=="halt"and aZ~=nil and t.seats[aZ.seat]~=nil then
local what=OF.lang.fill("@ plays @",TT().name_of(t.seats[aZ.seat]),OF.lang.t(G.WORDS[aZ.card]or""))if aZ.halts>0 then what=what.."  -  "..OF.lang.fill("halted x@",tostring(aZ.halts))end
if J(hand,G.HALT)>0 then what=what.."  -  "..OF.lang.t("Y: Halt!")end
D.line(H2,what,base-48,sw,"accent","accent")elseif mine and vw.step=="snip"then
local d=aU.depth or vw.pile
local where=d==0 and OF.lang.t("on top")or(d>=vw.pile and OF.lang.t("at the bottom")or OF.lang.fill("@ cards down",tostring(d)))D.line(H2,OF.lang.fill("Snip! The Bob-omb goes back @ (Z: anywhere)",where),base-48,sw,"accent","accent")elseif mine and aU.aim~=nil then
local list=ay(t,vw,i,n)
local who=list[aU.who or 1]if who~=nil and t.seats[who]~=nil then
D.line(H2,OF.lang.fill("Swipe a card from @",TT().name_of(t.seats[who])),base-48,sw,"accent","accent")end
elseif aT~=nil then
D.line(H2,OF.lang.fill("Your Bob-omb lies @ cards down",tostring(aT)),base-48,sw,nil)elseif vw.winner>0 and t.seats[vw.winner]~=nil then
D.line(H2,OF.lang.fill("@ is the last one standing",TT().name_of(t.seats[vw.winner])),base-48,sw,vw.winner==i and"gold"or nil)elseif vw.out[i]then
D.line(H2,OF.lang.t("Blown up - watch the rest"),base-48,sw,nil)end
end
G.DEF={key="shortfuse",name="Short Fuse",family="card",order=9,seats={2,5},thumb="shortfuse",blurb="take a card each turn and pray it is no Bob-omb - snip, dodge or pass it on",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-5 players. Everyone starts with a Snip and five cards; one Bob-omb fewer than players hides in the pile.","Your turn: play any cards you like (stick, A), then take the top card (Z) - that ends it.","Peek: you see the next three. Dodge: end the turn, take nothing. Pass 2: the next plays two turns.","Scramble: shuffle the pile. Swipe (or Y: two Duds): a random card from a player you pick.","Halt (Y) cancels any of those within 3 s - and a Halt can be halted.","Took a Bob-omb? A Snip saves you: hide it back in the pile, as deep as you like. No Snip: you are out.","The last one standing wins. 20 s a turn - then you take the top card.",}},{key="quick",name="Quick",clock=600,sheet={"As Classic with four cards each and only half the pile: the Bob-ombs come sooner.","Play cards, then take the top one. A Snip saves you from a Bob-omb, else you are out.","The last one standing wins. 20 s a turn.",}},{key="variant",name="Hot box",clock=600,sheet={"As Classic, but as many Bob-ombs as players: one is still in the pile at the end.","Play cards, then take the top one. A Snip saves you from a Bob-omb, else you are out.","The last one standing wins. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,camera=G.camera,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
