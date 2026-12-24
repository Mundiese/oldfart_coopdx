OF=OF or{}
OF.tgskat=OF.tgskat or{}
local G=OF.tgskat
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,bx,min=math.floor,math.max,math.min
G.MOST_SEATS,G.HANDS=6,3
G.BIDS={18,20,22,23,24,27,30,33,35,36,40,44,45,46,48,50,54,55,59,60,63,66,70,72,77,80,81,84,88,90,96,99,100,108,110,117,120,121,126,130,132,135,140,143,144,150,153,154,156,160,162,165,168,170,171,180,185,187,192,198,204,216,240,264}G.BASE={12,11,10,9,24,23}G.GAME_WORD={"Clubs","Spades","Hearts","Diamonds","Grand","Null"}
local aM={3,0,1,2}
local aA={3,0,1,2}
local ap=9
local bB={[12]=11,[8]=10,[11]=4,[10]=3,[9]=2}
local function ab(bX)
local r,s=TK.card(bX)return r,s
end
function G.points(bY)
local r=ab(bY)return bB[r]or 0
end
local function bN(bZ)local r=ab(bZ)return r==ap end
function G.is_trump(b_,game)if game==6 or game==nil then return false end
local r,s=ab(b_)if r==ap then return true end
return game<=4 and s==aM[game]end
local function group(bO,game)return G.is_trump(bO,game)and 5 or select(2,ab(bO))end
local br={[12]=7,[8]=6,[11]=5,[10]=4,[9]=3,[7]=2,[6]=1,[5]=0}
local bs={[12]=7,[11]=6,[10]=5,[9]=4,[8]=3,[7]=2,[6]=1,[5]=0}
local function O(b0,game)
local r,s=ab(b0)if game==6 then return bs[r]end
if r==ap then
for k,js in ipairs(aA)do if js==s then return 20-k end end
end
return br[r]or 0
end
function G.legal(hand,k,a9,game)if a9==nil then return true end
local g=group(a9,game)
local mine=group(string.sub(hand,k,k),game)if mine==g then return true end
for q=1,#hand do if group(string.sub(hand,q,q),game)==g then return false end end
return true
end
local function ad(a0,game)
local g,best,bP=group(a0[1],game),-1,1
for k,bC in ipairs(a0)do
local sg=group(bC,game)
local a1=-1
if sg==5 then a1=100+O(bC,game)elseif sg==g then a1=O(bC,game)end
if a1>best then best,bP=a1,k end
end
return bP
end
function G.sorted(hand)
local list=TK.chars(hand)table.sort(list,function(a,b)
local ka,kb=string.find(TK.CARDS,a,1,true),string.find(TK.CARDS,b,1,true)
local ra,sa=ab(a)
local rb,sb=ab(b)if sa~=sb then return sa<sb end
return ra>rb
end)return table.concat(list)end
local sorted=G.sorted
function G.mit(a2)
local has={}for k=1,#a2 do
local r,s=ab(string.sub(a2,k,k))if r==ap then has[s]=true end
end
local n=0
local with=has[aA[1]]==true
for _,s in ipairs(aA)do
if(has[s]==true)==with then n=n+1 else break end
end
return n
end
function G.game_value(game,a4,hand,aN,a5)if game==6 then return hand and 35 or 23 end
local bD=G.mit(a4)+1+(hand and 1 or 0)+(aN and 1 or 0)+(a5 and 1 or 0)return G.BASE[game]*bD
end
local function a6(bQ,i)return bQ.hand[i]~=nil and not bQ.gone[i]end
local function after(bt,bE)for k,i in ipairs(bt.seq)do
if i==bE then return bt.seq[k%#bt.seq+1]end
end
return bt.seq[1]end
local function aS(bid)for _,b in ipairs(G.BIDS)do if b>bid then return b end end
return nil
end
local function ba(P,first)
local aw={}
local at=1
for k,i in ipairs(P.order)do if i==first then at=k end end
for k=1,#P.order do aw[k]=P.order[(at+k-2)%#P.order+1]end
P.seq=aw
local aT=TK.shuffle(TK.deck(1,5),function(k)return P.rng:int(0,k-1)end)for q,i in ipairs(aw)do P.hand[i]=sorted(table.concat(aT,"",(q-1)*10+1,q*10))end
P.skat=sorted(aT[31]..aT[32])P.ph,P.stage="bid",1
P.sager,P.hearer,P.bid,P.mode=aw[2],aw[1],0,"say"P.turn=aw[2]P.decl,P.game,P.hgame,P.res=0,0,false,nil
P.trick,P.tw,P.pt,P.nplay,P.leader={},{},{},0,aw[1]for _,i in ipairs(aw)do P.tw[i],P.pt[i]=0,0 end
P.handNo=(P.handNo or 0)+1
P.starter=first
P.dpts=0
end
function G.host_new(aI,rs,order,bR)aI.rng,aI.rs=bR,rs or 1
aI.hand,aI.gone,aI.score={},{},{}aI.order=order
for _,i in ipairs(order)do aI.hand[i],aI.score[i]="",0 end
ba(aI,order[1])end
function G.host_round(bb)
local at=1
for k,i in ipairs(bb.order)do if i==bb.starter then at=k end end
ba(bb,bb.order[at%#bb.order+1])end
local function bd(gs)
local d=gs.decl
local bf=gs.pt[d]+G.points(string.sub(gs.skatFinal or gs.skat,1,1))+G.points(string.sub(gs.skatFinal or gs.skat,2,2))gs.dpts=bf
local ag,aq,won=false,false,false
local aB=0
for _,i in ipairs(gs.seq)do if i~=d then aB=aB+gs.tw[i]end end
if gs.game==6 then
won=gs.tw[d]==0
else
won=bf>=61
ag=bf>=90
aq=aB==0
if aq then ag=true end
end
local base=G.BASE[gs.game]
local value=G.game_value(gs.game,gs.all12,gs.hgame,ag,aq)if gs.game~=6 and not won then
value=G.game_value(gs.game,gs.all12,gs.hgame,false,false)end
if value<gs.bid then
won=false
value=base*math.ceil(gs.bid/base)end
gs.res=(won and"w"or"l")..value
gs.score[d]=gs.score[d]+(won and(50+value)or-(50+2*value))gs.ev={"h",d,won and 1 or 0}end
local function aU(aO)aO.turn=0
if aO.rs==1 and aO.handNo<G.HANDS then
aO.roundOver,aO.wait,aO.round=true,300,aO.handNo
else
aO.over=true
end
end
local function aC(aj,ak)if aj.stage==1 then
aj.stage=2
aj.sager,aj.hearer,aj.mode=aj.seq[3],ak,"say"aj.turn=aj.seq[3]aj.winner1=ak
else
aj.decl=ak
aj.bid=bx(aj.bid,18)aj.ph="decl"aj.turn=ak
end
end
function G.host_ask(J,N,ax,x,y)if not a6(J,N)or J.over or J.turn~=N then return false,"turn"end
local hand=J.hand[N]if J.ph=="bid"then
if ax=="bid"and J.mode=="say"and N==J.sager then
local v=floor(tonumber(x)or 0)
local ok=false
for _,b in ipairs(G.BIDS)do if b==v then ok=true end end
if not ok or v<=J.bid then return false,"bid"end
J.bid,J.mode,J.turn=v,"hear",J.hearer
J.ev={"b",N,v}return true
elseif ax=="hold"and J.mode=="hear"and N==J.hearer then
J.mode,J.turn="say",J.sager
J.ev={"b",N,J.bid}return true
elseif ax=="pass"then
J.ev={"p",N,0}if J.mode=="say"and N==J.sager then aC(J,J.hearer)return true end
if J.mode=="hear"and N==J.hearer then aC(J,J.sager)return true end
end
return false,"act"elseif J.ph=="decl"then
if ax=="skat"then
J.all12=sorted(hand..J.skat)J.hand[N]=J.all12
J.ph="put"J.ev={"g",N,0}return true
elseif ax=="nosk"then
J.all12=hand
J.hgame,J.ph=true,"game"J.ev={"g",N,1}return true
end
return false,"act"elseif J.ph=="put"then
local m=floor(tonumber(x)or 0)if ax~="put"or m<0 or m>=(1<<#hand)then return false,"act"end
local bg,keep,away=0,{},{}for k=1,#hand do
if(m>>(k-1))&1==1 then bg=bg+1 away[#away+1]=string.sub(hand,k,k)else keep[#keep+1]=string.sub(hand,k,k)end
end
if bg~=2 then return false,"two"end
J.hand[N]=table.concat(keep)J.skatFinal=sorted(table.concat(away))J.ph="game"return true
elseif J.ph=="game"then
local g=floor(tonumber(x)or 0)if ax~="decl"or g<1 or g>6 then return false,"act"end
J.game=g
J.ph="play"J.turn=J.leader
J.skatFinal=J.skatFinal or J.skat
J.ev={"g",N,g}return true
elseif J.ph=="play"then
local k=floor(tonumber(x)or 0)if ax~="play"or k<1 or k>#hand then return false,"card"end
local bF=J.trick[1]~=nil and J.trick[1][2]or nil
if not G.legal(hand,k,bF,J.game)then return false,"follow"end
local b1=string.sub(hand,k,k)J.hand[N]=string.sub(hand,1,k-1)..string.sub(hand,k+1)J.trick[#J.trick+1]={N,b1}J.ev={"c",N,0}if#J.trick<3 then
J.turn=after(J,N)return true
end
local ay={}for q,row in ipairs(J.trick)do ay[q]=row[2]end
local w=J.trick[ad(ay,J.game)][1]
local p=0
for _,bS in ipairs(ay)do p=p+G.points(bS)end
J.tw[w],J.pt[w]=J.tw[w]+1,J.pt[w]+p
J.lastWin,J.lastTrick=w,table.concat(ay)J.trick,J.nplay,J.leader={},J.nplay+1,w
J.ev={"t",w,p}if J.nplay==10 or(J.game==6 and w==J.decl)then
bd(J)aU(J)return true
end
J.turn=w
return true
end
return false,"act"end
function G.host_auto(aF,aV)if aF.turn~=aV then return nil end
if aF.ph=="bid"then return"pass"end
if aF.ph=="decl"then return"nosk"end
if aF.ph=="put"then
local hand=aF.hand[aV]return"put",(1<<(#hand-1))|(1<<(#hand-2))end
if aF.ph=="game"then return"decl",5 end
local hand=aF.hand[aV]
local bG=aF.trick[1]~=nil and aF.trick[1][2]or nil
for k=1,#hand do if G.legal(hand,k,bG,aF.game)then return"play",k end end
return"play",1
end
local function aD(hand)
local al,aW=0,0
local aJ={[0]=0,0,0,0}for k=1,#hand do
local r,s=ab(string.sub(hand,k,k))if r==ap then al=al+1 else aJ[s]=aJ[s]+1 end
if r==12 then aW=aW+1 end
end
local best,am,aK=false,0,1
for g=1,4 do
local aP=al+aJ[aM[g]]if aP>=5 and(al>=2 or aP>=6)then
local v=G.BASE[g]*(G.mit(hand)+1)if v>am then best,am,aK=true,v,g end
end
end
if al>=3 and aW>=2 then
local v=G.BASE[5]*(G.mit(hand)+1)if v>am then best,am,aK=true,v,5 end
end
return aK,am,best
end
function G.host_standin(U,aX)if U.turn~=aX then return nil end
local hand=U.hand[aX]if U.ph=="bid"then
local _,v,ok=aD(hand)if not ok then return"pass"end
if U.mode=="say"then
local b=aS(U.bid)if b~=nil and b<=v then return"bid",b end
return"pass"end
if U.bid<=v then return"hold"end
return"pass"elseif U.ph=="decl"then
return"skat"elseif U.ph=="put"then
local ah={}for k=1,#hand do
local bT=string.sub(hand,k,k)
local r,s=ab(bT)
local v=r==ap and 1000 or G.points(bT)*2+(r==12 and 30 or 0)+r/10
ah[#ah+1]={k=k,v=v}end
table.sort(ah,function(a,b)return a.v<b.v end)
local m=(1<<(ah[1].k-1))|(1<<(ah[2].k-1))return"put",m
elseif U.ph=="game"then
local g=aD(hand)return"decl",g
end
local bh=U.trick[1]~=nil and U.trick[1][2]or nil
local T={}for k=1,#hand do if G.legal(hand,k,bh,U.game)then T[#T+1]=k end end
if#T==1 then return"play",T[1]end
local function ai(k)return string.sub(hand,k,k)end
local ao=aX==U.decl
if bh==nil then
local pick=T[1]
local a3=-1
for _,k in ipairs(T)do
local ch=ai(k)
local v=O(ch,U.game)+(G.is_trump(ch,U.game)and(ao and 50 or-50)or 0)if not ao and ab(ch)==12 and not G.is_trump(ch,U.game)then v=v+40 end
if not ao and v<0 then v=20-G.points(ch)-O(ch,U.game)end
if v>a3 then a3,pick=v,k end
end
return"play",pick
end
local az={}for q,row in ipairs(U.trick)do az[q]=row[2]end
local wk=ad(az,U.game)
local a7=U.trick[wk][1]
local aG=not ao and a7~=U.decl
local aQ,cheap=nil,T[1]for _,k in ipairs(T)do
local test={table.unpack(az)}test[#test+1]=ai(k)if ad(test,U.game)==#test and(aQ==nil or O(ai(k),U.game)<O(ai(aQ),U.game))then aQ=k end
if G.points(ai(k))+O(ai(k),U.game)/10<G.points(ai(cheap))+O(ai(cheap),U.game)/10 then cheap=k end
end
if aG and#az==2 then
local aY=T[1]for _,k in ipairs(T)do if G.points(ai(k))>G.points(ai(aY))then aY=k end end
return"play",aY
end
if aQ~=nil and not aG then return"play",aQ end
return"play",cheap
end
function G.host_leave(bH,bI)bH.gone[bI]=true
bH.over,bH.turn=true,0
end
function G.result(bJ)
local rows={}for _,i in ipairs(bJ.order)do
local s=bJ.score[i]or 0
if bJ.gone[i]then s=-99999 end
rows[#rows+1]={seat=i,score=s}end
return rows
end
function G.private(bK,bi)if bK.hand==nil or bK.gone[bi]then return nil end
return bK.hand[bi]end
local function csv(bU,f)
local out={}for i=1,G.MOST_SEATS do out[i]=(bU.hand[i]~=nil and not bU.gone[i])and tostring(f(i))or""end
return table.concat(out,",")end
function G.public(aa)
local aL={}for i=1,G.MOST_SEATS do aL[i]="-"end
for _,row in ipairs(aa.trick)do aL[row[1]]=row[2]end
local seq={}for k,i in ipairs(aa.seq)do seq[k]=tostring(i)end
return table.concat({"K"..aa.ph,tostring(aa.decl),tostring(aa.bid),tostring(aa.game),aa.hgame and"1"or"0",csv(aa,function(i)return#aa.hand[i]end),table.concat(aL),csv(aa,function(i)return aa.tw[i]or 0 end),tostring(aa.handNo),csv(aa,function(i)return aa.score[i]or 0 end),tostring(aa.sager),tostring(aa.hearer),aa.mode,table.concat(seq),(aa.roundOver or aa.over)and tostring(aa.dpts or 0)or"0",((aa.roundOver or aa.over)and aa.res)or"",tostring(aa.leader)},"|")end
local function split(s,bj)
local f={}for part in string.gmatch((s or"")..bj,"([^"..bj.."]*)"..bj)do f[#f+1]=part end
return f
end
function G.read(bV)
local f={}for part in string.gmatch((bV or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<17 or string.sub(f[1],1,1)~="K"then return nil end
local a8={ph=string.sub(f[1],2),decl=tonumber(f[2])or 0,bid=tonumber(f[3])or 0,game=tonumber(f[4])or 0,hgame=f[5]=="1",count={},trick={},tw={},handNo=tonumber(f[9])or 1,score={},sager=tonumber(f[11])or 0,hearer=tonumber(f[12])or 0,mode=f[13],seq={},dpts=tonumber(f[15])or 0,res=f[16]or"",leader=tonumber(f[17])or 0}for k,c in ipairs(split(f[6],","))do a8.count[k]=tonumber(c)end
for k=1,#f[7]do local bW=string.sub(f[7],k,k)a8.trick[k]=bW~="-"and bW or nil end
for k,c in ipairs(split(f[8],","))do a8.tw[k]=tonumber(c)or 0 end
for k,c in ipairs(split(f[10],","))do a8.score[k]=tonumber(c)or 0 end
for k=1,#f[14]do a8.seq[k]=tonumber(string.sub(f[14],k,k))end
local b2=nil
return a8
end
local function aH(n,t)return TT().my_private(n,t)end
local function av(bu)for _,i in ipairs(bu.seq)do if bu.trick[i]~=nil then return bu.trick[bu.leader]end end
return nil
end
G.lead_of=av
function G.seat_word(t,i)
local bk=t.vw
if not bk or bk.count[i]==nil then return nil end
local role=""if bk.decl==i and bk.ph~="bid"then role=OF.lang.t("Declarer").." - "end
return role..OF.lang.fill("@ points",tostring(bk.score[i]or 0))end
function G.status(n,t,i)
local bl=t.vw
if not bl or t.state~="T"or t.turn~=i then return nil end
if bl.ph=="bid"then return OF.lang.t("Your bid"),"good"end
if bl.ph=="decl"then return OF.lang.t("Take the Skat, or play Hand"),"good"end
if bl.ph=="put"then return OF.lang.t("Put two cards away"),"good"end
if bl.ph=="game"then return OF.lang.t("Name your game"),"good"end
return OF.lang.t("Your turn - play a card"),"good"end
local function aE(b3)for _,b in ipairs(G.BIDS)do if b>b3.bid then return b end end
return nil
end
function G.hints(t,i)
local vw=t.vw
if not vw or t.turn~=i then return{}end
local n=TT().my_seat()
local b4=n~=nil and TT().selection(n)or{}if vw.ph=="bid"then
if vw.mode=="say"then return{{"A",OF.lang.fill("Bid @",tostring(aE(vw)or 0))},{"Z",OF.lang.t("Pass")}}end
return{{"A",OF.lang.fill("Hold @",tostring(vw.bid))},{"Z",OF.lang.t("Pass")}}elseif vw.ph=="decl"then return{{"A",OF.lang.t("Take the Skat")},{"Z",OF.lang.t("Play Hand")}}elseif vw.ph=="put"then return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")},{"Z",OF.lang.t("Put away")}}elseif vw.ph=="game"then return{{"Stick",OF.lang.t("Game")},{"A",OF.lang.t("Declare")}}end
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Play it")}}end
function G.first_card(n,t,i,hand)
local bw=t.vw
if not bw or bw.ph~="play"then return nil end
local bL=av(bw)for k=1,#hand do if G.legal(hand,k,bL,bw.game)then return k end end
return nil
end
function G.input(n,t,i,c,dx,dy,R)
local aZ=t.vw
if not aZ or t.state~="T"or t.turn~=i then
R.picks=nil
return
end
local hand=aH(n,t)
local bn,zP=TT().pressed(c,A_BUTTON or 0x8000),TT().pressed(c,Z_TRIG or 0x2000)if aZ.ph=="bid"then
if bn then
if aZ.mode=="say"then
local b=aE(aZ)if b~=nil then TT().move(n,t,"bid",b)end
else TT().move(n,t,"hold")end
elseif zP then TT().move(n,t,"pass")end
return
elseif aZ.ph=="decl"then
if bn then TT().move(n,t,"skat")elseif zP then TT().move(n,t,"nosk")end
return
elseif aZ.ph=="game"then
R.gk=R.gk or 5
if dx~=0 then R.gk=(R.gk-1+dx)%6+1 end
if bn then TT().move(n,t,"decl",R.gk)end
return
end
R.cur=bx(1,min(#hand,R.cur or 1))R.picks=R.picks or{}if dx~=0 and#hand>0 then R.cur=(R.cur-1+dx)%#hand+1 end
if aZ.ph=="put"then
if bn then R.picks[R.cur]=(not R.picks[R.cur])or nil end
if zP then
local a_,bo=0,0
for k in pairs(R.picks)do a_,bo=a_|(1<<(k-1)),bo+1 end
if bo==2 then TT().move(n,t,"put",a_)R.picks={}end
end
return
end
if bn and#hand>0 then TT().move(n,t,"play",R.cur)end
end
function G.props(n,t,D,now)
local bp=t.vw
if not bp then return end
local c=TT().spot(n)if bp.ph=="bid"or bp.ph=="decl"then
for k=1,2 do
local x,y,z=D.toward(n,-1,20,-26+(k-1)*14,0.4+(k-1)*TK.CARD_STEP)D.card(n,"skat"..k,nil,x,y,z,c.yaw,false,0)end
end
local b5=D.radius(n)for i=1,t.n do
local bz=bp.count[i]or 0
if t.seats[i]~=nil and bz>0 then
D.seat_hand(n,i,bz,false,8)end
local tc=bp.trick[i]if tc~=nil and t.seats[i]~=nil then
local sp=TT().seat_spot(n,i)
local tx,ty,tz=D.toward(n,i,b5-140,0,0.8)
local e=t.ev
local from=(e.kind=="c"and e.seat==i)and TT().seat_spot(n,i)or nil
D.dealt(n,"tr"..i..tc,tc,tx,ty,tz,sp.yaw,from)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"then D.play(n,"card")elseif e.kind=="b"or e.kind=="p"or e.kind=="g"then D.play(n,"call")elseif e.kind=="t"then D.play(n,"card")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw then
local best=0
for k=1,t.n do if t.vw.count[k]~=nil and(best==0 or(t.vw.score[k]or 0)>(t.vw.score[best]or 0))then best=k end end
for k=1,t.n do if t.vw.count[k]~=nil then D.react_seat(t,k,k==best)end end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local X=t.vw
if not X then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)
local who=function(s)return(s~=nil and s>0 and t.seats[s]~=nil)and TT().name_of(t.seats[s])or"?"end
local ae=OF.lang.fill("Hand @",tostring(X.handNo))if X.ph=="bid"then
ae=ae.."  -  "..OF.lang.fill("Bidding: @ - @ calls",tostring(X.bid),who(X.mode=="say"and X.sager or X.hearer))elseif X.decl>0 then
ae=ae.."  -  "..OF.lang.fill("@ plays",who(X.decl))if X.game>0 then ae=ae.." "..OF.lang.t(G.GAME_WORD[X.game])..(X.hgame and(" ("..OF.lang.t("Hand")..")")or"")end
ae=ae.."  -  "..OF.lang.fill("bid @",tostring(X.bid))end
D.line(H2,ae,top+66,sw,"gold")
local hand=aH(n,t)
local bq=TT().selection(n)or{}if#hand>0 and X.count[i]~=nil then
local mine=t.state=="T"and t.turn==i
local bA,aR={},{}if mine and X.ph=="play"then
local bM=av(X)for k=1,#hand do bA[k]=not G.legal(hand,k,bM,X.game)end
end
for k in pairs(bq.picks or{})do aR[k]=true end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and bq.cur or nil,aR,bA)end
if t.state=="T"and t.turn==i and X.ph=="game"then
local g=bq.gk or 5
D.line(H2,OF.lang.fill("Game: @",OF.lang.t(G.GAME_WORD[g])),base-48,sw,"accent","accent")elseif t.state=="T"and t.turn==i and X.ph=="put"then
D.line(H2,OF.lang.t("Pick two cards to put away, then Z"),base-48,sw,"gold")elseif X.ph=="play"or t.state=="E"or t.state=="G"then
local line=OF.lang.fill("Tricks: you @ - @ points",tostring(X.tw[i]or 0),tostring(X.score[i]or 0))if t.state=="E"and X.res~=""then
local won=string.sub(X.res,1,1)=="w"line=OF.lang.fill(won and"@ won the game (@ points)"or"@ lost the game (@ points)",who(X.decl),tostring(X.dpts))end
D.line(H2,line,base-48,sw,nil)end
end
G.DEF={key="skat",name="Skat",family="card",order=10,seats={3,3},thumb="skat",blurb="bid, name your game, win 61 points - the German classic for three",venues={palace=true,mode=true},clock={turn=900},rulesets={{key="classic",name="Classic",clock=900,sheet={"3 players, 32 cards (7-A), ten each and two in the Skat. Bidding: 18, 20, 22, 23, 24, 27, 30 ... (A bid, Z pass).","The declarer takes the Skat (A) and puts two cards away, or plays Hand (Z), then names the game:","a suit (jacks and the suit are trumps), Grand (only the jacks) or Null (no tricks to take). Follow suit.","Cards count A 11, 10 10, K 4, Q 3, J 2: 61 wins (90 Schneider). Value = base x (with/without jacks + 1 + ...).","Won: +50 and the value. Lost: -50 and twice the value. Three hands; the best total wins. 30 s a turn.",}},{key="quick",name="Quick",clock=900,sheet={"As Classic, but a single hand. Bidding, Skat, game and scoring as Classic. 30 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
