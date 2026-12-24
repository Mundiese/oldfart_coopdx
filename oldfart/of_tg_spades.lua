OF=OF or{}
OF.tgspades=OF.tgspades or{}
local G=OF.tgspades
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,ae,min=math.floor,math.max,math.min
G.CLEAR=60
G.MAX_HANDS=12
G.SEATS=4
function G.suit(bA)local _,s=TK.card(bA)return s end
function G.sorted(s)
local aO=TK.chars(s)table.sort(aO,function(a,b)
local ra,sa=TK.card(a)
local rb,sb=TK.card(b)if sa~=sb then return sa<sb end
return ra<rb
end)return table.concat(aO)end
local function aK(hand,s)for k=1,#hand do if G.suit(string.sub(hand,k,k))==s then return true end end
return false
end
function G.legal(hand,bs,aU,broken)if not string.find(hand,bs,1,true)then return false end
local s=G.suit(bs)if aU==nil then
if s==0 and not broken then
for k=1,#hand do if G.suit(string.sub(hand,k,k))~=0 then return false end end
end
return true
end
if aK(hand,aU)then return s==aU end
return true
end
function G.best(aq)
local bt=G.suit(aq[1].ch)
local best=1
for k=2,#aq do
local rk,sk=TK.card(aq[k].ch)
local rb,bB=TK.card(aq[best].ch)if sk==bB then
if rk>rb then best=k end
elseif sk==0 then
best=k
end
end
return best,bt
end
function G.estimate(hand)
local by={{},{},{},{}}for k=1,#hand do
local r,s=TK.card(string.sub(hand,k,k))by[s+1][#by[s+1]+1]=r
end
local total=0
local U=#by[1]for _,r in ipairs(by[1])do
if r==12 then total=total+1
elseif r==11 and U>=2 then total=total+0.9
elseif r==10 and U>=3 then total=total+0.6 end
end
if U>4 then total=total+(U-4)*0.7 end
for s=2,4 do
local n=#by[s]
local top=0
for _,r in ipairs(by[s])do
if r==12 then total=total+1
elseif r==11 and n>=2 then total=total+0.55 end
top=ae(top,r)end
if n==0 and U>=3 then total=total+1 elseif n==1 and U>=4 then total=total+0.5 end
end
return total
end
function G.bid_for(hand)
local a4=G.estimate(hand)
local av,high=0,false
for k=1,#hand do
local r,s=TK.card(string.sub(hand,k,k))if s==0 then av=av+1 if r>=9 then high=true end end
end
if a4<0.9 and av<=3 and not high then return 0 end
return ae(1,min(8,floor(a4+0.5)))end
local function aw(bC,a8)for k,i in ipairs(bC.order)do if i==a8 then return k end end
return 1
end
local function am(a9,ba)return a9.order[aw(a9,ba)%#a9.order+1]end
local function ab(bD,bb)return(aw(bD,bb)-1)%2 end
local function aV(O)
local bd=TK.shuffle(TK.deck(1),function(k)return O.rng:int(0,k-1)end)for _,i in ipairs(O.order)do O.hand[i]=""end
for k,bE in ipairs(bd)do
local i=O.order[(k-1)%4+1]O.hand[i]=O.hand[i]..bE
end
for _,i in ipairs(O.order)do O.hand[i],O.bid[i],O.won[i]=G.sorted(O.hand[i]),nil,0 end
O.handNo=O.handNo+1
O.trick,O.led,O.broken={},nil,false
O.firstAt=(O.firstAt or 0)%4+1
O.first=O.order[O.firstAt]O.step,O.turn,O.simul,O.clock="bid",O.first,false,nil
end
local function ax(N)for T=0,1 do
local J,P,ay=0,0,0
for _,i in ipairs(N.order)do
if ab(N,i)==T then
P=P+N.won[i]if N.bid[i]==0 then ay=ay+(N.won[i]==0 and 100 or-100)else J=J+(N.bid[i]or 0)end
end
end
local ag=ay
if J>0 then
if P>=J then
ag=ag+10*J+(P-J)N.bags[T]=N.bags[T]+(P-J)else
ag=ag-10*J
end
elseif P>0 then
ag=ag+P
N.bags[T]=N.bags[T]+P
end
if N.bags[T]>=10 then
N.bags[T]=N.bags[T]-10
ag=ag-100
end
N.score[T]=N.score[T]+ag
end
N.step,N.turn,N.simul,N.clock="done",0,false,nil
N.ev={"W",0,0}if ae(N.score[0],N.score[1])>=N.target or N.handNo>=G.MAX_HANDS then
N.over=true
else
N.roundOver,N.wait,N.round=true,210,N.handNo
end
end
G.end_hand=ax
function G.host_new(ao,rs,order,bu)ao.rng=bu
ao.target=(rs==2)and 150 or 250
ao.hand,ao.bid,ao.won,ao.gone,ao.goneTeam={},{},{},{},nil
ao.score,ao.bags,ao.handNo={[0]=0,[1]=0},{[0]=0,[1]=0},0
if#order~=4 then
ao.over=true
return
end
aV(ao)end
function G.host_round(bF)aV(bF)end
local function aE(aQ)aQ.step,aQ.turn="play",aQ.first
aQ.ev={"s",aQ.first,0}G.run_gone(aQ)end
local function aF(ad)
local k=G.best(ad.trick)
local ah=ad.trick[k].seat
ad.won[ah]=ad.won[ah]+1
ad.trick,ad.led,ad.step,ad.turn={},nil,"play",ah
ad.ev={"t",ah,0}
local left=0
for _,i in ipairs(ad.order)do left=ae(left,#ad.hand[i])end
if left==0 then return ax(ad)end
G.run_gone(ad)if ad.step=="clear"then ad.resolve=G.CLEAR end
end
function G.host_resolve(bw)if bw.step=="clear"then aF(bw)end
end
function G.lay(ai,az,k)
local hand=ai.hand[az]
local bf=string.sub(hand,k,k)ai.hand[az]=string.sub(hand,1,k-1)..string.sub(hand,k+1)ai.trick[#ai.trick+1]={seat=az,ch=bf}if ai.led==nil then ai.led=G.suit(bf)end
if G.suit(bf)==0 then ai.broken=true end
ai.ev={"l",az,0}if#ai.trick>=4 then
ai.step,ai.turn,ai.resolve="clear",0,G.CLEAR
else
ai.turn=am(ai,az)end
end
function G.run_gone(aj)
local guard=0
while guard<8 and aj.step=="play"and aj.gone[aj.turn]do
guard=guard+1
G.lay(aj,aj.turn,G.play_choice(aj,aj.turn))end
while guard<8 and aj.step=="bid"and aj.gone[aj.turn]do
guard=guard+1
G.take_bid(aj,aj.turn,G.bid_for(aj.hand[aj.turn]))end
end
function G.take_bid(aJ,aL,v)aJ.bid[aL]=v
aJ.ev={"b",aL,v}
local all=true
for _,i in ipairs(aJ.order)do if aJ.bid[i]==nil then all=false end end
if all then return aE(aJ)end
aJ.turn=am(aJ,aL)G.run_gone(aJ)end
function G.host_ask(aB,aA,a5,x)if a5=="bid"then
if aB.step~="bid"or aB.turn~=aA then return false,"turn"end
local v=floor(tonumber(x)or-1)if v<0 or v>13 then return false,"bid"end
G.take_bid(aB,aA,v)return true
end
if a5~="lay"or aB.step~="play"or aB.turn~=aA then return false,"turn"end
local k=floor(tonumber(x)or 0)
local hand=aB.hand[aA]if k<1 or k>#hand then return false,"card"end
if not G.legal(hand,string.sub(hand,k,k),aB.led,aB.broken)then return false,"illegal"end
G.lay(aB,aA,k)G.run_gone(aB)return true
end
function G.play_choice(ap,aM)
local hand=ap.hand[aM]
local R={}for k=1,#hand do
local ch=string.sub(hand,k,k)if G.legal(hand,ch,ap.led,ap.broken)then R[#R+1]={k=k,ch=ch,r=(TK.card(ch)),s=G.suit(ch)}end
end
if#R==0 then return 1 end
table.sort(R,function(a,b)if a.s~=b.s then return a.s>b.s end
return a.r<b.r
end)
local aa=R[1]
local aC=ap.bid[aM]==0
if ap.led==nil then
if aC then return aa.k end
for _,e in ipairs(R)do if e.s~=0 and e.r==12 then return e.k end end
return aa.k
end
local k,bJ=G.best(ap.trick)
local aR,a1=ap.trick[k].seat,ap.trick[k].ch
local wr,ws=TK.card(a1)
local aD=ap.order[(aw(ap,aM)+1)%4+1]
local function aP(e)if e.s==ws then return e.r>wr end
return e.s==0
end
if aC then
local best=nil
for _,e in ipairs(R)do if not aP(e)then best=e end end
return(best or aa).k
end
local bg=#ap.trick==3
if aR==aD and(wr>=10 or ws==0 or bg)and ap.bid[aD]~=0 then return aa.k end
local cheap=nil
for _,e in ipairs(R)do
if aP(e)and(cheap==nil or(e.s==cheap.s and e.r<cheap.r)or(e.s~=0 and cheap.s==0))then cheap=e end
end
if cheap~=nil then return cheap.k end
return aa.k
end
function G.host_auto(aW,aG)if aG==0 then return nil end
if aW.turn~=aG then return nil end
if aW.step=="bid"then return"bid",ae(1,G.bid_for(aW.hand[aG]))end
if aW.step=="play"then return"lay",G.play_choice(aW,aG)end
return nil
end
function G.host_standin(aX,aN)if aX.turn~=aN then return nil end
if aX.step=="bid"then return"bid",G.bid_for(aX.hand[aN])end
if aX.step=="play"then return"lay",G.play_choice(aX,aN)end
return nil
end
function G.host_leave(aS,aY)aS.gone[aY]=true
if aS.over or aS.step=="done"then return end
aS.goneTeam=ab(aS,aY)G.run_gone(aS)end
function G.result(a2)
local rows={}for _,i in ipairs(a2.order)do
local aZ=ab(a2,i)
local score=a2.score[aZ]if a2.goneTeam==aZ then score=-99999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bh,a_)if bh.hand==nil or bh.gone[a_]then return nil end
return bh.hand[a_]end
local bi={bid="b",play="p",clear="c",done="d"}
function G.public(gs)
local aH={}for i=1,6 do
if gs.hand[i]==nil then
aH[i]=""else
aH[i]=table.concat({tostring(#gs.hand[i]),gs.bid[i]~=nil and tostring(gs.bid[i])or"-",tostring(gs.won[i]or 0),tostring(ab(gs,i)),gs.gone[i]and"g"or"-"},":")end
end
local aI={}for _,e in ipairs(gs.trick or{})do aI[#aI+1]=tostring(e.seat)..e.ch end
return table.concat({"S"..tostring(gs.handNo or 0).."."..tostring(gs.target or 250),bi[gs.step]or"-",gs.broken and"1"or"0",table.concat(aI),tostring(gs.score[0])..":"..tostring(gs.bags[0])..","..tostring(gs.score[1])..":"..tostring(gs.bags[1]),table.concat(aH,","),tostring(gs.first or 0)},"|")end
function G.read(bx)
local f={}for part in string.gmatch((bx or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="S"then return nil end
local h,tg=string.match(f[1],"^S(%d+)%.(%d+)$")
local aT={hand=tonumber(h)or 0,target=tonumber(tg)or 250,step=f[2],broken=f[3]=="1",trick={},seat={},score={},bags={},first=tonumber(f[7])or 0}for bj,bG in string.gmatch(f[4],"(%d)(.)")do aT.trick[#aT.trick+1]={seat=tonumber(bj),ch=bG}end
local k=0
for sc,bH in string.gmatch(f[5]..",","(%-?%d+):(%d+),")do
aT.score[k],aT.bags[k]=tonumber(sc)or 0,tonumber(bH)or 0
k=k+1
end
k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local c,bid,won,bk,bl=string.match(entry,"^(%d+):([%-%d]+):(%d+):(%d):(.)$")if c~=nil then
aT.seat[k]={cards=tonumber(c),bid=tonumber(bid),won=tonumber(won)or 0,team=tonumber(bk)or 0,flag=bl}end
end
return aT
end
function G.teams(t,bn)
local s=t.vw and t.vw.seat[bn]or nil
if s==nil then return nil end
return s.team==1 and"b"or"a"end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="g"then return OF.lang.t("left")end
if s.bid==nil then return OF.lang.t("bids...")end
local bid=s.bid==0 and OF.lang.t("Nil")or OF.lang.fill("bid @",tostring(s.bid))return bid.." - "..OF.lang.fill("won @",tostring(s.won))end
function G.status(n,t,i)
local a3=t.vw
if not a3 or t.state~="T"then return nil end
if a3.step=="b"and t.turn==i then return OF.lang.t("Your bid - stick, A confirms (0 is Nil)"),"good"end
if a3.step=="p"and t.turn==i then
if#a3.trick==0 then return OF.lang.t("Your lead"),"good"end
return OF.lang.t("Your turn - follow suit, spades trump"),"good"end
return nil
end
function G.hints(t,i)
local bo=t.vw
if not bo then return{}end
if bo.step=="b"and t.turn==i then return{{"Stick",OF.lang.t("Bid")},{"A",OF.lang.t("Confirm")}}end
if bo.step=="p"and t.turn==i then return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Lay")}}end
return{}end
local function ak(bp,hand,bI)
local bz=#bp.trick>0 and G.suit(bp.trick[1].ch)or nil
return G.legal(hand,bI,bz,bp.broken)end
function G.first_card(n,t,i,hand)
local bq=t.vw
if not bq or bq.step~="p"then return nil end
for k=1,#hand do if ak(bq,hand,string.sub(hand,k,k))then return k end end
return nil
end
function G.input(n,t,i,c,dx,dy,X)
local a0=t.vw
if not a0 or t.state~="T"or t.turn~=i then return end
local hand=TT().my_private(n,t)if a0.step=="b"then
if X.bidFor~=a0.hand then X.bidFor,X.bid=a0.hand,G.bid_for(hand)end
if dx~=0 then X.bid=ae(0,min(13,(X.bid or 3)+dx))end
if dy~=0 then X.bid=ae(0,min(13,(X.bid or 3)-dy))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"bid",X.bid or 3)end
return
end
if a0.step~="p"or#hand==0 then return end
X.cur=ae(1,min(#hand,X.cur or 1))if dx~=0 then X.cur=(X.cur-1+dx)%#hand+1 end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"lay",X.cur)end
end
function G.props(n,t,D,now)
local br=t.vw
if not br then return end
local bK=D.radius(n)for k,e in ipairs(br.trick)do
local sp=TT().seat_spot(n,e.seat)
local from=nil
if sp~=nil then
local c=TT().spot(n)from={x=sp.x,y=c.y+D.TABLE_TOP+30,z=sp.z}end
local x,y,z=D.toward(n,e.seat,bK*0.34,0,0.6+k*TK.CARD_STEP)D.dealt(n,"tr"..e.seat.."_"..t.version%4,e.ch,x,y,z,sp~=nil and sp.yaw or 0,from,0,true)end
for i=1,t.n do
local s=br.seat[i]if s~=nil and t.seats[i]~=nil and s.cards>0 then
D.seat_hand(n,i,s.cards,false,10)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="l"then D.play(n,"card")elseif e.kind=="b"then D.play(n,"knock")elseif e.kind=="t"or e.kind=="s"then D.play(n,"shuffle")elseif e.kind=="G"and t.vw then
local best=ae(t.vw.score[0]or 0,t.vw.score[1]or 0)for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then D.react_seat(t,k,(t.vw.score[s.team]or 0)==best)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)
local mine=vw.seat[i]
local us=mine~=nil and mine.team or 0
local them=1-us
D.line(H2,OF.lang.fill("Hand @",tostring(vw.hand)).."  -  "..OF.lang.fill("us @ - them @",tostring(vw.score[us]or 0),tostring(vw.score[them]or 0)).."  -  "..OF.lang.fill("to @",tostring(vw.target)),top,sw,"gold")
local sub=OF.lang.fill("bags @ - @",tostring(vw.bags[us]or 0),tostring(vw.bags[them]or 0))if vw.broken then sub=sub.."  -  "..OF.lang.t("spades are broken")end
H2.text_mid(sub,sw/2,top+54,"body","ink",255,"center")
local hand=TT().my_private(n,t)
local a6=TT().selection(n)or{}
local base=D.hand_base(H2,sh)if mine~=nil and#hand>0 then
local on=vw.step=="p"and t.turn==i
local a7={}if on then for k=1,#hand do a7[k]=not ak(vw,hand,string.sub(hand,k,k))end end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,on and a6.cur or nil,nil,a7)end
if mine~=nil then
if vw.step=="b"and t.turn==i then
local b=a6.bid or G.bid_for(hand)D.line(H2,OF.lang.fill("Your bid: @",b==0 and OF.lang.t("Nil")or tostring(b)),base-48,sw,"gold")elseif mine.bid~=nil then
D.line(H2,OF.lang.fill("You bid @ - won @",tostring(mine.bid),tostring(mine.won)),base-48,sw,nil)
local al=0
for k,s in pairs(vw.seat)do if k~=i and s.team==mine.team then al=s.won end end
H2.text_mid(OF.lang.fill("partner won @",tostring(al)),sw/2,base-8,"body","ink",255,"center")end
end
end
G.DEF={key="spades",name="Spades",family="card",order=42,seats={4,4},thumb="spades",blurb="bid your tricks - partners sit across, spades are trump",venues={palace=true,mode=true},teams=G.teams,clock={turn=600},rulesets={{key="classic",name="Classic (to 250)",clock=600,sheet={"4 players, two teams: partners sit across. The whole deck dealt, 13 each; spades are trump.","Everybody bids 0-13 tricks in turn (stick, A). 0 is Nil: win no trick at all for +100 (-100 if you fail).","Follow the suit led if you can; spades may not lead until broken. The highest trump, else highest of the suit led, wins.","A team makes its bids together: 10 a trick bid + 1 per extra trick (a bag); missed = -10 a trick bid. Ten bags cost 100.","The game ends after the hand in which a team reaches 250: the higher team wins, equal shares. 20 s a turn.",}},{key="quick",name="Quick (to 150)",clock=600,sheet={"The same game, shorter: it ends after the hand in which a team reaches 150 points.","Bid 0-13 (0 = Nil +/-100), follow suit, spades trump and may not lead until broken.","Made bids: 10 a trick + 1 a bag; missed: -10 a trick. Ten bags cost 100. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
