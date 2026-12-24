OF=OF or{}
OF.tghearts=OF.tghearts or{}
local G=OF.tghearts
local function TT()return OF.ttcore end
local X=OF.tablekit
local floor,aS,min=math.floor,math.max,math.min
G.MOST_SEATS=6
G.CLEAR=60
G.PASS_CLOCK=900
G.MAX_HANDS=10
G.DIR_WORDS={[0]="no passing this hand","pass to the left","pass to the right","pass across"}
function G.points(bU,bf)
local r,s=X.card(bU)if r==nil then return 0 end
if s==1 then return 1 end
if s==0 and r==10 then return 13 end
if bf and s==2 and r==9 then return-10 end
return 0
end
function G.suit(bV)local _,s=X.card(bV)return s end
function G.sorted(s)
local aT=X.chars(s)table.sort(aT,function(a,b)
local ra,sa=X.card(a)
local rb,sb=X.card(b)if sa~=sb then return sa<sb end
return ra<rb
end)return table.concat(aT)end
local function aL(hand,s)for k=1,#hand do if G.suit(string.sub(hand,k,k))==s then return true end end
return false
end
local function aq(bW)
local r,s=X.card(bW)return s==1 or(s==0 and r==10)end
function G.legal(hand,ch,aW,first,broken,start)if not string.find(hand,ch,1,true)then return false end
local r,s=X.card(ch)if aW==nil then
if first then return ch==start end
if s==1 and not broken then
for k=1,#hand do if G.suit(string.sub(hand,k,k))~=1 then return false end end
end
return true
end
if aL(hand,aW)then return s==aW end
if first and aq(ch)then
for k=1,#hand do if not aq(string.sub(hand,k,k))then return false end end
end
return true
end
function G.legal_list(hand,bB,first,broken,start)
local out={}for k=1,#hand do
local bC=string.sub(hand,k,k)if G.legal(hand,bC,bB,first,broken,start)then out[#out+1]=bC end
end
return out
end
function G.winner(ak)
local bD=G.suit(ak[1].ch)
local best=1
for k=2,#ak do
local rk,sk=X.card(ak[k].ch)
local rb=X.card(ak[best].ch)if sk==bD and rk>rb then best=k end
end
return ak[best].seat
end
function G.split(hand,bits)
local aM,kept={},{}for k=1,#hand do
local bE=string.sub(hand,k,k)if k<=24 and floor(bits/(2^(k-1)))%2==1 then aM[#aM+1]=bE else kept[#kept+1]=bE end
end
return table.concat(aM),table.concat(kept)end
function G.deck_for(n)
local out={}for _,bF in ipairs(X.deck(1))do
local r,s=X.card(bF)
local bg=r==0 and(((n==3 or n==5)and s==2)or(n==5 and s==3))if not bg then out[#out+1]=bF end
end
return out
end
function G.direction(h,n)
local aU=n==4 and{1,2,3,0}or{1,2,0}return aU[(h-1)%#aU+1]end
local function ae(bG,i)return bG.hand[i]~=nil and not bG.gone[i]end
local function aX(bX,bh)for k,i in ipairs(bX.order)do if i==bh then return k end end
return 1
end
local function ba(bi,bj,step)
local k=(aX(bi,bj)-1+step)%#bi.order+1
return bi.order[k]end
local function aJ(bY,bk)return ba(bY,bk,1)end
local function aY(bl)
local best,who,card=99,bl.order[1],nil
for _,i in ipairs(bl.order)do
local h=bl.hand[i]or""for k=1,#h do
local bH=string.sub(h,k,k)
local r,s=X.card(bH)if s==3 and r<best then best,who,card=r,i,bH end
end
end
return who,card
end
local function aZ(P)
local n=#P.order
local bn=X.shuffle(G.deck_for(n),function(k)return P.rng:int(0,k-1)end)for _,i in ipairs(P.order)do P.hand[i]=""end
for k,bZ in ipairs(bn)do
local i=P.order[(k-1)%n+1]P.hand[i]=P.hand[i]..bZ
end
for _,i in ipairs(P.order)do P.hand[i]=G.sorted(P.hand[i])end
P.handNo=P.handNo+1
P.trick,P.led,P.broken,P.tricks={},nil,false,0
P.taken,P.handPts,P.sent,P.moon={},{},{},0
for _,i in ipairs(P.order)do P.taken[i],P.handPts[i]="",0 end
P.dir=G.direction(P.handNo,n)end
local function ao(aA)
local who,card=aY(aA)aA.step,aA.simul,aA.clock="play",false,nil
aA.start=card
aA.turn=who
aA.ev={"s",who,0}G.run_gone(aA)if aA.step=="clear"then aA.resolve=G.CLEAR end
end
local function ap(aE)if aE.dir==0 then return ao(aE)end
aE.step,aE.simul,aE.turn,aE.clock="pass",true,0,G.PASS_CLOCK
aE.sent={}aE.ev={"x",0,aE.dir}end
local function ah(av)
local got={}for _,i in ipairs(av.order)do
local to=ba(av,i,av.dir==1 and 1 or(av.dir==2 and-1 or 2))got[to]=(got[to]or"")..(av.sent[i]or"")end
for _,i in ipairs(av.order)do
local _,kept=G.split(av.hand[i],av.bits[i]or 0)av.hand[i]=G.sorted(kept..(got[i]or""))end
av.bits={}ao(av)end
local function aa(bo)
local c=0
for _,i in ipairs(bo.order)do
if ae(bo,i)and bo.sent[i]==nil then c=c+1 end
end
return c
end
local function aw(R)
local shooter=nil
for _,i in ipairs(R.order)do
local a_=0
for k=1,#R.taken[i]do
local p=G.points(string.sub(R.taken[i],k,k),false)if p>0 then a_=a_+p end
end
if a_==26 then shooter=i end
end
for _,i in ipairs(R.order)do
local aK=0
for k=1,#R.taken[i]do aK=aK+G.points(string.sub(R.taken[i],k,k),R.jack)end
if shooter~=nil then aK=(i==shooter)and 0 or 26 end
R.handPts[i]=aK
R.pts[i]=(R.pts[i]or 0)+aK
end
R.moon=shooter or 0
R.step,R.turn,R.simul,R.clock="done",0,false,nil
R.ev={"W",shooter or 0,0}
local top=0
for _,i in ipairs(R.order)do top=aS(top,R.pts[i]or 0)end
if top>=R.limit or R.handNo>=G.MAX_HANDS then
R.over=true
else
R.roundOver,R.wait,R.round=true,210,R.handNo
end
end
G.end_hand=aw
function G.host_new(ax,rs,order,bI)ax.rng=bI
ax.limit=(rs==2)and 50 or 100
ax.jack=rs==3
ax.hand,ax.gone,ax.pts,ax.bits,ax.handNo={},{},{},{},0
for _,i in ipairs(order)do ax.pts[i]=0 end
aZ(ax)ap(ax)end
function G.host_round(bJ)aZ(bJ)ap(bJ)end
local function aF(gs)
local ab=G.winner(gs.trick)for _,e in ipairs(gs.trick)do gs.taken[ab]=gs.taken[ab]..e.ch end
gs.lastWinner,gs.tricks=ab,gs.tricks+1
gs.trick,gs.led,gs.step={},nil,"play"
local rest=0
for _,i in ipairs(gs.order)do rest=aS(rest,#(gs.hand[i]or""))end
if rest==0 then return aw(gs)end
gs.turn=ab
gs.ev={"t",ab,0}G.run_gone(gs)if gs.step=="clear"then gs.resolve=G.CLEAR end
end
function G.host_resolve(bK)if bK.step~="clear"then return end
aF(bK)end
function G.host_ask(N,T,a0,x)if a0=="close"and T==0 then
if N.step~="pass"then return false,"phase"end
N.missed={}for _,i in ipairs(N.order)do
if ae(N,i)and N.sent[i]==nil then
N.missed[i]=true
local bits=G.pick_pass(N.hand[i])N.bits[i]=bits
N.sent[i]=(G.split(N.hand[i],bits))end
end
ah(N)return true
end
if a0=="pass"then
if N.step~="pass"or N.sent[T]~=nil or not ae(N,T)then return false,"phase"end
local bits=floor(tonumber(x)or 0)
local a1=G.split(N.hand[T],bits)if#a1~=3 then return false,"cards"end
N.bits[T],N.sent[T]=bits,a1
N.ev={"g",T,3}if aa(N)==0 then ah(N)end
return true
end
if a0~="lay"or N.step~="play"or N.turn~=T then return false,"turn"end
local k=floor(tonumber(x)or 0)if k<1 or k>#N.hand[T]then return false,"card"end
if not G.legal(N.hand[T],string.sub(N.hand[T],k,k),N.led,N.tricks==0,N.broken,N.start)then
return false,"illegal"end
G.lay(N,T,k)G.run_gone(N)return true
end
function G.lay(ai,ay,k)
local hand=ai.hand[ay]
local bp=string.sub(hand,k,k)ai.hand[ay]=string.sub(hand,1,k-1)..string.sub(hand,k+1)ai.trick[#ai.trick+1]={seat=ay,ch=bp}if ai.led==nil then ai.led=G.suit(bp)end
if G.suit(bp)==1 then ai.broken=true end
ai.ev={"l",ay,0}if#ai.trick>=#ai.order then
ai.step,ai.turn="clear",0
ai.resolve=G.CLEAR
else
ai.turn=aJ(ai,ay)end
end
function G.run_gone(aN)
local guard=0
while aN.step=="play"and aN.gone[aN.turn]and guard<8 do
guard=guard+1
G.lay(aN,aN.turn,G.play_choice(aN,aN.turn))end
end
function G.pick_pass(hand)
local score={}for k=1,#hand do
local b_=string.sub(hand,k,k)
local r,s=X.card(b_)
local v=r
if s==0 and r==10 then v=40
elseif s==0 and r>=11 then v=30+r
elseif s==1 then v=14+r end
score[k]={k=k,v=v}end
table.sort(score,function(a,b)if a.v~=b.v then return a.v>b.v end return a.k<b.k end)
local bits=0
for m=1,min(3,#score)do bits=bits+2^(score[m].k-1)end
return floor(bits)end
function G.play_choice(aB,bq)
local hand=aB.hand[bq]
local J={}for k=1,#hand do
local bL=string.sub(hand,k,k)if G.legal(hand,bL,aB.led,aB.tricks==0,aB.broken,aB.start)then J[#J+1]={k=k,ch=bL}end
end
if#J==0 then return 1 end
local function U(e)return(X.card(e.ch))end
local a2=aB.led
if a2==nil then
table.sort(J,function(a,b)
local sa,bM=G.suit(a.ch)==1 and 1 or 0,G.suit(b.ch)==1 and 1 or 0
if sa~=bM then return sa<bM end
return U(a)<U(b)end)return J[1].k
end
local follows=G.suit(J[1].ch)==a2
if follows then
local best=0
local aG=0
for _,e in ipairs(aB.trick)do
if G.suit(e.ch)==a2 then best=aS(best,(X.card(e.ch)))end
aG=aG+G.points(e.ch,aB.jack)end
table.sort(J,function(a,b)return U(a)<U(b)end)
local under=nil
for _,e in ipairs(J)do if U(e)<best then under=e end end
if under~=nil then return under.k end
if#aB.trick==#aB.order-1 and aG<=0 then return J[#J].k end
return J[1].k
end
table.sort(J,function(a,b)
local pa,pb=G.points(a.ch,false),G.points(b.ch,false)
local va=(a.ch==nil)and 0 or(G.suit(a.ch)==0 and U(a)==10 and 100 or(G.suit(a.ch)==1 and 20+U(a)or U(a)))
local vb=(b.ch==nil)and 0 or(G.suit(b.ch)==0 and U(b)==10 and 100 or(G.suit(b.ch)==1 and 20+U(b)or U(b)))return va>vb
end)return J[1].k
end
function G.host_auto(a5,aO)if aO==0 then return a5.step=="pass"and"close"or nil end
if a5.step~="play"or a5.turn~=aO then return nil end
return"lay",G.play_choice(a5,aO)end
function G.host_standin(aP,az)if aP.step=="pass"and aP.sent[az]==nil and ae(aP,az)then return"pass",G.pick_pass(aP.hand[az])end
if aP.step~="play"or aP.turn~=az then return nil end
return"lay",G.play_choice(aP,az)end
function G.host_leave(al,aj)al.gone[aj]=true
if al.over or al.step=="done"then return end
if al.step=="pass"and al.sent[aj]==nil and al.hand[aj]~=nil then
local bits=G.pick_pass(al.hand[aj])al.bits[aj]=bits
al.sent[aj]=(G.split(al.hand[aj],bits))if aa(al)==0 then ah(al)end
elseif al.step=="play"then
G.run_gone(al)end
end
function G.result(br)
local rows={}for _,i in ipairs(br.order)do
local score=br.pts[i]or 0
if br.gone[i]then score=9999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bs,a3)if bs.hand==nil or bs.gone[a3]then return nil end
return bs.hand[a3]end
local bt={play="p",clear="p",pass="x",done="d"}
function G.public(ad)
local aH={}for i=1,G.MOST_SEATS do
if ad.hand[i]==nil then
aH[i]=""else
local aQ="-"if ad.gone[i]then aQ="g"elseif ad.step=="pass"and ad.sent[i]~=nil then aQ="p"end
aH[i]=table.concat({tostring(#ad.hand[i]),aQ,tostring(ad.pts[i]or 0),tostring(ad.handPts[i]or 0)},":")end
end
local aI={}for _,e in ipairs(ad.trick or{})do aI[#aI+1]=tostring(e.seat)..e.ch end
return table.concat({"R"..tostring(ad.handNo or 0).."."..tostring(ad.limit or 100),bt[ad.step]or"-",tostring(ad.dir or 0),ad.led~=nil and tostring(ad.led)or"-",table.concat(aI),tostring((ad.broken and 1 or 0)+((ad.tricks or 0)==0 and 2 or 0)),table.concat(aH,","),tostring(ad.moon or 0)},"|")end
function G.read(bN)
local f={}for part in string.gmatch((bN or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<8 or string.sub(f[1],1,1)~="R"then return nil end
local h,bO=string.match(f[1],"^R(%d+)%.(%d+)$")
local a6={hand=tonumber(h)or 0,limit=tonumber(bO)or 100,step=f[2],dir=tonumber(f[3])or 0,led=tonumber(f[4]),trick={},broken=(tonumber(f[6])or 0)%2==1,first=(tonumber(f[6])or 0)>=2,seat={},moon=tonumber(f[8])or 0}for bu,b0 in string.gmatch(f[5],"(%d)(.)")do a6.trick[#a6.trick+1]={seat=tonumber(bu),ch=b0}end
local k=0
for entry in string.gmatch(f[7]..",","([^,]*),")do
k=k+1
local c,bw,bP,hp=string.match(entry,"^(%d+):(.):(%-?%d+):(%-?%d+)$")if c~=nil then a6.seat[k]={cards=tonumber(c),flag=bw,pts=tonumber(bP)or 0,hand=tonumber(hp)or 0}end
end
return a6
end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="g"then return OF.lang.t("left")end
local aR=OF.lang.fill("@ points",tostring(s.pts))if t.vw.step=="x"and s.flag=="p"then aR=aR.." - "..OF.lang.t("passed")end
return aR
end
function G.status(n,t,i)
local a4=t.vw
if not a4 or t.state~="T"then return nil end
local s=a4.seat[i]if a4.step=="x"then
if s~=nil and s.flag~="p"then return OF.lang.t("Pick three cards to pass (A), Z gives them"),"good"end
return OF.lang.t("Waiting for the others to pass"),"gold"end
if a4.step=="p"and t.turn==i then
if#a4.trick==0 then return OF.lang.t("Your lead"),"good"end
return OF.lang.t("Your turn - follow suit if you can"),"good"end
return nil
end
function G.hints(t,i)
local a7=t.vw
if not a7 then return{}end
local s=a7.seat[i]if a7.step=="x"and s~=nil and s.flag~="p"then
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")},{"Z",OF.lang.t("Pass them")}}end
if a7.step=="p"and t.turn==i then return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Lay")}}end
return{}end
local function ag(bQ)
local bits,count=0,0
for k,v in pairs(bQ.picked or{})do
if v and k<=24 then
bits=bits+2^(k-1)count=count+1
end
end
return floor(bits),count
end
local function aC(hand)
local best,card=99,nil
for k=1,#hand do
local bR=string.sub(hand,k,k)
local r,s=X.card(bR)if s==3 and r<best then best,card=r,bR end
end
return card
end
local function am(a8,hand,b1)
local bS=#a8.trick>0 and G.suit(a8.trick[1].ch)or nil
return G.legal(hand,b1,bS,a8.first==true,a8.broken,aC(hand))end
function G.first_card(n,t,i,hand)
local bx=t.vw
if not bx or bx.step~="p"then return nil end
for k=1,#hand do
if am(bx,hand,string.sub(hand,k,k))then return k end
end
return nil
end
function G.input(n,t,i,c,dx,dy,O)
local a9=t.vw
O.picked=O.picked or{}if not a9 or t.state~="T"then return end
local s=a9.seat[i]
local aD=a9.step=="x"and s~=nil and s.flag~="p"
local mine=a9.step=="p"and t.turn==i
if not aD and not mine then
O.picked={}return
end
local hand=TT().my_private(n,t)if#hand==0 then return end
O.cur=aS(1,min(#hand,O.cur or 1))if dx~=0 then O.cur=(O.cur-1+dx)%#hand+1 end
local _,count=ag(O)if aD then
if TT().pressed(c,A_BUTTON or 0x8000)then
if O.picked[O.cur]then O.picked[O.cur]=nil elseif count<3 then O.picked[O.cur]=true end
elseif TT().pressed(c,Z_TRIG or 0x2000)then
local bits,bT=ag(O)if bT==3 then
TT().move(n,t,"pass",bits)O.picked={}end
elseif TT().pressed(c,B_BUTTON or 0x4000)then
O.picked={}end
elseif TT().pressed(c,A_BUTTON or 0x8000)then
TT().move(n,t,"lay",O.cur)end
end
function G.props(n,t,D,now)
local bz=t.vw
if not bz then return end
local b2=D.radius(n)for k,e in ipairs(bz.trick)do
local sp=TT().seat_spot(n,e.seat)
local from=nil
if sp~=nil then
local c=TT().spot(n)from={x=sp.x,y=c.y+D.TABLE_TOP+30,z=sp.z}end
local x,y,z=D.toward(n,e.seat,b2*0.34,0,0.6+k*X.CARD_STEP)D.dealt(n,"tr"..e.seat.."_"..t.version%4,e.ch,x,y,z,sp~=nil and sp.yaw or 0,from,0,true)end
for i=1,t.n do
local s=bz.seat[i]if s~=nil and t.seats[i]~=nil and s.cards>0 then
D.seat_hand(n,i,s.cards,false,10)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="l"or e.kind=="g"then D.play(n,"card")elseif e.kind=="x"or e.kind=="t"then D.play(n,"shuffle")elseif e.kind=="G"and t.vw then
local best=nil
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil and(best==nil or s.pts<best)then best=s.pts end
end
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then D.react_seat(t,k,s.pts==best)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)
local bA=OF.lang.fill("Hand @",tostring(vw.hand)).."  -  "..OF.lang.t(G.DIR_WORDS[vw.dir]or"")D.line(H2,bA.."  -  "..OF.lang.fill("to @",tostring(vw.limit)),top,sw,"gold")if vw.broken then H2.text_mid(OF.lang.t("Hearts are broken"),sw/2,top+54,"body","bad",255,"center")end
if vw.moon>0 and t.seats[vw.moon]~=nil then
H2.text_mid(OF.lang.fill("@ shot the moon!",TT().name_of(t.seats[vw.moon])),sw/2,top+76,"body","gold",255,"center")end
local s=vw.seat[i]
local hand=TT().my_private(n,t)
local bb=TT().selection(n)or{}
local base=D.hand_base(H2,sh)if s~=nil and#hand>0 then
local aV=vw.step=="x"and s.flag~="p"
local mine=(vw.step=="p"and t.turn==i)or aV
local bd={}if vw.step=="p"and t.turn==i then
for k=1,#hand do bd[k]=not am(vw,hand,string.sub(hand,k,k))end
end
D.hand_bar(H2,nil,X.chars(hand),sw,sh,mine and bb.cur or nil,mine and bb.picked or nil,bd)end
if s~=nil then
local taken=s.hand
D.line(H2,OF.lang.fill("@ points - this hand @",tostring(s.pts),tostring(taken)),base-48,sw,nil)end
end
G.DEF={key="hearts",name="Hearts",family="card",order=41,seats={3,5},thumb="hearts",blurb="dodge the hearts and the Queen of Spades - lowest total wins",venues={palace=true,mode=true},lowWins=true,clock={turn=600},rulesets={{key="classic",name="Classic (to 100)",clock=600,sheet={"3-5 players; the whole deck dealt. Pass three cards (left, right, across, hold) - pick them with A, Z gives.","The lowest club opens. Follow the suit led or lay anything; the highest card of the suit takes the trick.","No heart or Queen of Spades on the first trick unless you must; hearts may not lead until one was played.","Each heart is 1 point, the Queen of Spades 13. All 26 in one hand: the Moon - the others score 26, you 0.","The game ends after the hand in which somebody reaches 100: the LOWEST total wins, equal totals share.","20 s a turn - then the lowest safe card goes down.",}},{key="quick",name="Quick (to 50)",clock=600,sheet={"The same game, shorter: it ends after the hand in which somebody reaches 50 points.","Pass three, follow suit, dodge the hearts (1 each) and the Queen of Spades (13).","Shooting the Moon gives everybody else 26. The lowest total wins; equal totals share.",}},{key="jack",name="Jack bonus (to 100)",clock=600,sheet={"Classic Hearts with one gift: the Jack of Diamonds takes 10 points OFF whoever wins it.","Hearts 1, Queen of Spades 13, the Moon still gives the others 26 (the Jack does not count for it).","The game ends after the hand in which somebody reaches 100: the lowest total wins.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
