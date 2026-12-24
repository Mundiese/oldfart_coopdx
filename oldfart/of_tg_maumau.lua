OF=OF or{}
OF.tgmaumau=OF.tgmaumau or{}
local G=OF.tgmaumau
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,aJ,min=math.floor,math.max,math.min
G.STAKE=2
G.HAND=5
G.SEVEN,G.EIGHT,G.JACK=5,6,9
G.MOST_SEATS=6
G.SUIT_WORDS={[0]="Spades","Hearts","Diamonds","Clubs"}G.SWITCH_HAND,G.SWITCH_HANDS=6,5
G.PENALTY={[5]=7,[6]=8,[7]=9,[8]=10,[9]=20,[10]=10,[11]=10,[12]=11}
function G.penalty(hand)
local p=0
for k=1,#(hand or"")do p=p+(G.PENALTY[TK.card(string.sub(hand,k,k))]or 0)end
return p
end
function G.fits(a8,top,wish,aK)
local r,s=TK.card(a8)
local tr,ts=TK.card(top)if r==nil or tr==nil then return false end
if(aK or 0)>0 then return r==G.SEVEN end
if r==G.JACK then return tr~=G.JACK end
if wish~=nil then return s==wish end
return s==ts or r==tr
end
local function av(az)if#az.deck==0 then
if#az.pile<=1 then return nil end
local top=table.remove(az.pile)az.deck=TK.shuffle(az.pile,function(k)return az.rng:int(0,k-1)end)az.pile={top}end
return table.remove(az.deck)end
local function N(aX,i)return aX.hand[i]~=nil and not aX.gone[i]and not aX.out[i]end
local function ab(a1)
local c=0
for _,i in ipairs(a1.order)do if N(a1,i)then c=c+1 end end
return c
end
local function J(aL,from,skip)
local at=0
for k,i in ipairs(aL.order)do if i==from then at=k end end
local found=0
for step=1,#aL.order*2 do
local i=aL.order[(at-1+step)%#aL.order+1]if N(aL,i)then
found=found+1
if found>(skip or 0)then return i end
end
end
return nil
end
local function P(a2,i)a2.turn=i
a2.drew=false
end
local aA
local function al(U,am)U.last={}for _,i in ipairs(U.order)do
if N(U,i)and i~=am then
U.last[i]=G.penalty(U.hand[i])U.pen[i]=(U.pen[i]or 0)+U.last[i]elseif N(U,i)then
U.last[i]=0
end
end
U.handWinner=am or 0
U.turn=0
U.ev={"h",am or 0,0}if U.handNo<G.SWITCH_HANDS and ab(U)>=2 then
U.roundOver,U.wait,U.round=true,180,U.handNo
return
end
local least,best=math.huge,{}for _,i in ipairs(U.order)do
if N(U,i)then
local p=U.pen[i]or 0
if p<least then least,best=p,{i}elseif p==least then best[#best+1]=i end
end
end
U.switch=false
aA(U,#best==1 and best[1]or nil,#best>1 and best or nil)U.switch=true
if#best>1 then U.winner=best[1]U.shared=best end
end
aA=function(ao,ae,split)if ao.switch then return al(ao,ae)end
local total=ao.left
for _,v in pairs(ao.contrib)do total=total+v end
if total>0 and(ae~=nil or split~=nil)then
local ap={}if split~=nil then
local each=floor(total/#split)for k,i in ipairs(split)do ap[i]=each+(k==1 and(total-each*#split)or 0)end
else
ap[ae]=total
end
TT().pay_pot(ao,ap,total,"coins")end
ao.winner=ae
ao.won=total
ao.turn=0
ao.ev={"W",ae or 0,aJ(0,total-(ao.contrib[ae or 0]or 0))}ao.over=true
end
local function aE(aj,a9)if#aj.deck>0 or#aj.pile>1 then
aj.stuck=0
return false
end
aj.stuck=(aj.stuck or 0)+1
if aj.stuck<2*ab(aj)then return false end
if aj.switch then
al(aj,nil)return true
end
local least,best=math.huge,{}for _,i in ipairs(aj.order)do
if N(aj,i)then
local c=#aj.hand[i]if c<least then least,best=c,{i}elseif c==least then best[#best+1]=i end
end
end
aA(aj,#best==1 and best[1]or nil,#best>1 and best or nil)if#best>1 then aj.winner=best[1]aj.shared=best end
return true
end
local function aM(gs,first)gs.deck=TK.shuffle(TK.deck(1,5),function(k)return gs.rng:int(0,k-1)end)gs.pile={}
local size=gs.switch and G.SWITCH_HAND or G.HAND
local n=0
for _,i in ipairs(gs.order)do if N(gs,i)then n=n+1 end end
size=min(size,floor(31/aJ(1,n)))for _,i in ipairs(gs.order)do if N(gs,i)then gs.hand[i]=""end end
for _=1,size do
for _,i in ipairs(gs.order)do if N(gs,i)then gs.hand[i]=gs.hand[i]..av(gs)end end
end
gs.pile={av(gs)}gs.wish,gs.sevens,gs.stuck=nil,0,0
gs.handNo=(gs.handNo or 0)+1
gs.starter=first
P(gs,first)end
function G.host_round(aF)aF.handWinner,aF.last=0,{}aM(aF,J(aF,aF.starter)or aF.order[1])end
function G.host_new(X,rs,order,a3)X.rng=a3
X.switch=rs==2
X.pen,X.last,X.handNo,X.handWinner={},{},0,0
X.hand,X.contrib,X.gone,X.out={},{},{},{}X.left=0
local ai={}for _,i in ipairs(order)do
if TT().take(X,i,G.STAKE,"coins")then
X.contrib[i]=G.STAKE
X.hand[i]=""ai[#ai+1]=i
else
X.out[i]=true
end
end
X.deck,X.pile={},{}if#ai<2 then
for i,v in pairs(X.contrib)do TT().give(X,i,v,"coins")end
X.contrib={}X.over=true
return
end
for _,i in ipairs(ai)do X.pen[i]=0 end
aM(X,N(X,order[1])and order[1]or J(X,order[1]))end
local function aw(aG,i,r)if#aG.hand[i]==0 then return aA(aG,i)end
if#aG.hand[i]==1 then aG.ev={"y",i,0}end
local skip=(r==G.EIGHT)and 1 or 0
P(aG,J(aG,i,skip))end
function G.host_ask(O,R,aB,x,y)if O.turn~=R or not N(O,R)then return false,"turn"end
local hand=O.hand[R]
local top=O.pile[#O.pile]if aB=="play"then
local k=floor(tonumber(x)or 0)if k<1 or k>#hand then return false,"card"end
local ch=string.sub(hand,k,k)if not G.fits(ch,top,O.wish,O.sevens)then return false,"fits"end
local r,s=TK.card(ch)O.hand[R]=string.sub(hand,1,k-1)..string.sub(hand,k+1)O.pile[#O.pile+1]=ch
O.wish=nil
if r==G.JACK then
local wish=floor(tonumber(y)or-1)O.wish=(wish>=0 and wish<=3)and wish or s
end
if r==G.SEVEN then O.sevens=(O.sevens or 0)+2 end
O.stuck=0
O.ev={"c",R,r}aw(O,R,r)return true
elseif aB=="draw"or aB=="drawpass"then
if O.drew then return false,"drew"end
if(O.sevens or 0)>0 then
for _=1,O.sevens do O.hand[R]=O.hand[R]..(av(O)or"")end
O.ev={"t",R,O.sevens}O.sevens=0
P(O,J(O,R))return true
end
local got=av(O)O.ev={"t",R,got~=nil and 1 or 0}if got==nil then
if aE(O,R)then return true end
P(O,J(O,R))return true
end
O.hand[R]=O.hand[R]..got
if aB=="drawpass"then
P(O,J(O,R))else
O.drew=true
end
return true
elseif aB=="pass"then
if not O.drew then return false,"pass"end
P(O,J(O,R))return true
end
return false,"act"end
function G.host_auto(a4,aY)if a4.turn~=aY then return nil end
if a4.drew then return"pass"end
return"drawpass"end
function G.host_standin(aC,aN)if aC.turn~=aN then return nil end
local hand,top=aC.hand[aN]or"",aC.pile[#aC.pile]for k=1,#hand do
if G.fits(string.sub(hand,k,k),top,aC.wish,aC.sevens)then return"play",k,aC.rng:int(0,3)end
end
if aC.drew then return"pass"end
return"draw"end
function G.host_leave(ag,ah)if ag.contrib[ah]~=nil then
ag.left=ag.left+ag.contrib[ah]ag.contrib[ah]=nil
end
local aH=ag.turn==ah
for k=1,#(ag.hand[ah]or"")do table.insert(ag.deck,1,string.sub(ag.hand[ah],k,k))end
ag.gone[ah]=true
if ag.over then return end
if ab(ag)==1 then
for _,i in ipairs(ag.order)do if N(ag,i)then return aA(ag,i)end end
elseif aH then
P(ag,J(ag,ah))end
end
function G.result(aq)
local rows={}for _,i in ipairs(aq.order)do
local score=-#(aq.hand[i]or"")if aq.switch then score=-(aq.pen[i]or 0)end
if aq.gone[i]or aq.out[i]then score=-9999 end
if i==aq.winner and not aq.switch then score=1 end
for _,j in ipairs(aq.shared or{})do if i==j and not aq.switch then score=1 end end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(aZ,aO)if aZ.hand==nil or aZ.gone[aO]then return nil end
return aZ.hand[aO]end
function G.public(ad)
local counts={}for i=1,G.MOST_SEATS do
if ad.hand[i]~=nil and not ad.gone[i]then counts[i]=tostring(#ad.hand[i])elseif ad.out[i]then counts[i]="o"else counts[i]=""end
end
local aP=ad.left or 0
for _,v in pairs(ad.contrib or{})do aP=aP+v end
local aQ,aR={},{}if ad.switch then
for i=1,G.MOST_SEATS do
aQ[i]=ad.pen[i]~=nil and tostring(ad.pen[i])or""aR[i]=(ad.last or{})[i]~=nil and tostring(ad.last[i])or""end
end
return table.concat({"M"..(ad.pile[#ad.pile]or""),ad.wish~=nil and tostring(ad.wish)or"-",tostring(ad.sevens or 0),ad.drew and"1"or"0",tostring(aP),table.concat(counts,","),tostring(ad.winner or 0),ad.switch and(tostring(ad.handNo or 0).."."..G.SWITCH_HANDS.."."..tostring(ad.handWinner or 0))or"",table.concat(aQ,","),table.concat(aR,",")},"|")end
function G.read(a5)
local f={}for part in string.gmatch((a5 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="M"then return nil end
local vw={top=string.sub(f[1],2,2),wish=tonumber(f[2]),sevens=tonumber(f[3])or 0,drew=f[4]=="1",pot=tonumber(f[5])or 0,count={},out={},winner=tonumber(f[7])or 0}
local k=0
for c in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
if c=="o"then vw.out[k]=true else vw.count[k]=tonumber(c)end
end
local h,hs,ba=string.match(f[8]or"","^(%d+)%.(%d+)%.(%d+)$")vw.switch=h~=nil
vw.hand,vw.hands,vw.handWinner=tonumber(h)or 0,tonumber(hs)or 0,tonumber(ba)or 0
vw.pen,vw.last={},{}k=0
for c in string.gmatch((f[9]or"")..",","([^,]*),")do
k=k+1
vw.pen[k]=tonumber(c)end
k=0
for c in string.gmatch((f[10]or"")..",","([^,]*),")do
k=k+1
vw.last[k]=tonumber(c)end
return vw
end
function G.seat_word(t,i)
local aD=t.vw
if not aD then return nil end
if aD.out[i]then return OF.lang.t("no coins today")end
local c=aD.count[i]if c==nil then return nil end
if aD.winner==i and not aD.switch then return OF.lang.t("played out")end
local ax=c==1 and OF.lang.t("Mau! one card")or OF.lang.fill("@ cards",tostring(c))if aD.switch then
if aD.handWinner==i then ax=OF.lang.t("played out")end
ax=ax.." - "..OF.lang.fill("@ penalty",tostring(aD.pen[i]or 0))end
return ax
end
function G.status(n,t,i)
local a_=t.vw
if not a_ or t.state~="T"or t.turn~=i then return nil end
if a_.sevens>0 then return OF.lang.fill("Your turn - a 7, or draw @",tostring(a_.sevens)),"good"end
return OF.lang.t("Your turn - lay a card"),"good"end
function G.hints(t,i)
local a6=t.vw
if not a6 or t.turn~=i then return{}end
local n=TT().my_seat()
local a7=n~=nil and TT().selection(n)or{}if a7.wishing~=nil then return{{"Stick",OF.lang.t("Suit")},{"A",OF.lang.t("Wish it")},{"B",OF.lang.t("Back")}}end
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Lay it")},{"Z",a6.drew and OF.lang.t("Pass")or OF.lang.t("Draw")}}end
function G.first_card(n,t,i,hand)
local aU=t.vw
if not aU then return nil end
for k=1,#hand do
if G.fits(string.sub(hand,k,k),aU.top,aU.wish,aU.sevens)then return k end
end
return nil
end
function G.input(n,t,i,c,dx,dy,aa)
local aS=t.vw
if not aS or t.state~="T"or t.turn~=i then
aa.wishing=nil
return
end
local hand=TT().my_private(n,t)aa.cur=aJ(1,min(#hand,aa.cur or 1))if aa.wishing~=nil then
if dx~=0 then aa.wishing=(aa.wishing+dx)%4 end
if TT().pressed(c,A_BUTTON or 0x8000)then
TT().move(n,t,"play",aa.cur,aa.wishing)aa.wishing=nil
elseif TT().pressed(c,B_BUTTON or 0x4000)then
aa.wishing=nil
end
return
end
if dx~=0 and#hand>0 then aa.cur=(aa.cur-1+dx)%#hand+1 end
if TT().pressed(c,A_BUTTON or 0x8000)and#hand>0 then
local a0=string.sub(hand,aa.cur,aa.cur)if TK.card(a0)==G.JACK and G.fits(a0,aS.top,aS.wish,aS.sevens)then
local _,s=TK.card(a0)aa.wishing=s
else
TT().move(n,t,"play",aa.cur)end
elseif TT().pressed(c,Z_TRIG or 0x2000)then
TT().move(n,t,aS.drew and"pass"or"draw")end
end
function G.props(n,t,D,now)
local aI=t.vw
if not aI then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-26,0.4)D.pile(n,"stock",3,x,y,z,c.yaw,nil)if aI.top~=""then
local tx,ty,tz=D.toward(n,-1,20,14,0.8)
local e=t.ev
local from=e.kind=="c"and TT().seat_spot(n,e.seat)or nil
D.dealt(n,"top"..(e.kind=="c"and e.n or 0),aI.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local bb=D.radius(n)for i=1,t.n do
local aV=aI.count[i]or 0
if t.seats[i]~=nil and aV>0 then
D.seat_hand(n,i,aV,false,8)end
end
if aI.pot>0 then
local px,py,pz=D.toward(n,-1,-20,0,0.2)D.stakes(n,"pot",aI.pot,px,py,pz,true)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"then D.play(n,"card")elseif e.kind=="y"then D.play(n,"call")elseif e.kind=="h"then
D.play(n,"win")if e.seat>0 then D.react_seat(t,e.seat,true)end
elseif e.kind=="G"and t.vw and t.vw.winner>0 then
for k=1,t.n do
if t.vw.count[k]~=nil then D.react_seat(t,k,k==t.vw.winner)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local T=t.vw
if not T then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if T.top~=""then D.hud_card(H2,T.top,floor(sw/2-20),top,40,255)end
local ak=OF.lang.fill("Pot @ coins",tostring(T.pot))if T.switch then
ak=OF.lang.fill("Hand @ of @",tostring(T.hand),tostring(T.hands)).."  -  "..ak.."  -  "..OF.lang.fill("your penalty @",tostring(T.pen[i]or 0))end
if T.wish~=nil then ak=ak.."  -  "..OF.lang.fill("wished: @",OF.lang.t(G.SUIT_WORDS[T.wish]))end
if T.sevens>0 then ak=ak.."  -  "..OF.lang.fill("a 7 or draw @",tostring(T.sevens))end
D.line(H2,ak,top+66,sw,"gold")
local hand=TT().my_private(n,t)
local aT=TT().selection(n)or{}if#hand>0 and T.count[i]~=nil then
local aW={}
local mine=t.state=="T"and t.turn==i
for k=1,#hand do aW[k]=mine and not G.fits(string.sub(hand,k,k),T.top,T.wish,T.sevens)end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and aT.cur or nil,nil,aW)end
if t.state=="T"and t.turn==i and aT.wishing~=nil then
D.line(H2,OF.lang.fill("Wish a suit: @",OF.lang.t(G.SUIT_WORDS[aT.wishing])),base-48,sw,"accent","accent")elseif T.switch and t.state=="E"then
local hw=T.handWinner>0 and t.seats[T.handWinner]~=nil and TT().name_of(t.seats[T.handWinner])or nil
local mine=T.last[i]
local ay=hw~=nil and OF.lang.fill("@ played out",hw)or OF.lang.t("Nobody can lay - the hand is over")if mine~=nil then ay=ay .."  -  "..OF.lang.fill("you score @",tostring(mine))end
D.line(H2,ay,base-48,sw,(mine==0)and"gold"or nil)
local y=base-100
for k=1,t.n do
if T.last[k]~=nil and t.seats[k]~=nil and k~=i then
H2.text_mid(OF.lang.fill("@: +@",TT().name_of(t.seats[k]),tostring(T.last[k])),sw/2,y,"body","ink",255,"center")y=y-26
end
end
elseif T.winner>0 and t.seats[T.winner]~=nil then
D.line(H2,OF.lang.fill(T.switch and"@ has the fewest points and takes the pot"or"@ played out and takes the pot",TT().name_of(t.seats[T.winner])),base-48,sw,T.winner==i and"gold"or nil)elseif T.out[i]then
D.line(H2,OF.lang.t("No coins left to stake today - watch this one"),base-48,sw,nil)end
end
G.DEF={key="maumau",name="Mau-Mau",family="card",order=3,seats={2,6},purse="coins",thumb="maumau",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players, 32 cards (7 to ace), five each. Everybody puts 2 coins in the pot.","Lay a card of the top card's suit or rank (stick, A). Can't? Draw one (Z) - lay it if it fits, else pass (Z).","7: the next draws two - or lays a 7 and passes four on. 8: the next is skipped.","A jack goes on anything but a jack and wishes a suit.","The first one out takes the pot; the rest are placed by the cards they hold.","Who starts is drawn. 20 s a turn - then a draw and a pass.",}},{key="suitswitch",name="Suit Switch",clock=600,sheet={"2-6 players, 32 cards, six each (five at six players). Everybody puts 2 coins in the pot.","The same play: match the suit or rank; 7 = the next draws two, 8 = skip, a jack wishes a suit.","A match of five hands. When one plays out, the others score the cards they hold:","7-10 their face, a jack 20, a queen or a king 10, an ace 11.","The fewest penalty points after five hands win the pot; equal totals share it.","The next hand starts one seat on. 20 s a turn - then a draw and a pass.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
