OF=OF or{}
OF.tgdoppel=OF.tgdoppel or{}
local G=OF.tgdoppel
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,a5,min=math.floor,math.max,math.min
G.MOST_SEATS,G.HANDS=6,4
local R9,ap,RJ,RQ,RK,RA=7,8,9,10,11,12
local ba={[RA]=11,[ap]=10,[RK]=4,[RQ]=3,[RJ]=2,[R9]=0}
local ORDER={3,0,1,2}
local function X(bI)return TK.card(bI)end
function G.points(bJ)return ba[(X(bJ))]or 0 end
function G.is_trump(bK)
local r,s=X(bK)return(r==ap and s==1)or r==RQ or r==RJ or s==2
end
local function group(bu)if G.is_trump(bu)then return 5 end
return select(2,X(bu))end
local function aG(bL)local r,s=X(bL)return r==ap and s==1 end
local a_={[RA]=3,[ap]=2,[RK]=1,[R9]=0}
local bb={[RA]=70,[ap]=69,[RK]=68,[R9]=67}
function G.strength(bM)
local r,s=X(bM)if r==ap and s==1 then return 100 end
if r==RQ or r==RJ then
for k,js in ipairs(ORDER)do if js==s then return(r==RQ and 90 or 80)-k end end
end
if s==2 then return bb[r]end
return a_[r]or 0
end
local J=G.strength
function G.legal(hand,k,aQ)if aQ==nil then return true end
local g=group(aQ)if group(string.sub(hand,k,k))==g then return true end
for q=1,#hand do if group(string.sub(hand,q,q))==g then return false end end
return true
end
local function T(aL,bd)
local g,best,bw=group(aL[1]),-1,1
for k,a0 in ipairs(aL)do
local sg=group(a0)
local aA=-1
if sg==5 then aA=100+J(a0)elseif sg==g then aA=J(a0)end
if aA>best or(aA==best and aG(a0)and not bd)then best,bw=aA,k end
end
return bw
end
function G.sorted(hand)
local list=TK.chars(hand)table.sort(list,function(a,b)
local ta,tb=G.is_trump(a),G.is_trump(b)if ta~=tb then return ta end
if ta then return J(a)>J(b)end
local _,sa=X(a)
local _,sb=X(b)if sa~=sb then return sa<sb end
return J(a)>J(b)end)return table.concat(list)end
local sorted=G.sorted
local function aO(bx,i)return bx.hand[i]~=nil and not bx.gone[i]end
local function after(a1,bf)for k,i in ipairs(a1.seq)do if i==bf then return a1.seq[k%#a1.seq+1]end end
return a1.seq[1]end
local function aR(O,first)
local at=1
for k,i in ipairs(O.order)do if i==first then at=k end end
local aq={}for k=1,#O.order do aq[k]=O.order[(at+k-2)%#O.order+1]end
O.seq=aq
local bg=TK.shuffle(TK.deck(2,7),function(k)return O.rng:int(0,k-1)end)O.team,O.shown,O.ann,O.tw,O.pt,O.played={},{},{},{},{},{}
local ao={}for q,i in ipairs(aq)do
O.hand[i]=sorted(table.concat(bg,"",(q-1)*12+1,q*12))O.tw[i],O.pt[i],O.played[i]=0,0,0
local c=0
for k=1,12 do if string.sub(O.hand[i],k,k)==TK.card_of(RQ,3)then c=c+1 end end
ao[i]=c
end
O.solo=0
for _,i in ipairs(aq)do
O.team[i]=ao[i]>0 and"R"or"K"if ao[i]==2 then O.solo=i end
end
O.trick,O.nplay,O.leader,O.turn={},0,aq[1],aq[1]O.extra,O.res,O.lastWin,O.lastTrick={R=0,K=0},nil,0,""O.handNo=(O.handNo or 0)+1
O.starter=first
end
function G.host_new(ax,rs,order,bz)ax.rng,ax.rs,ax.order=bz,rs or 1,order
ax.hand,ax.gone,ax.score={},{},{}for _,i in ipairs(order)do ax.hand[i],ax.score[i]="",0 end
aR(ax,order[1])end
function G.host_round(aS)
local at=1
for k,i in ipairs(aS.order)do if i==aS.starter then at=k end end
aR(aS,aS.order[at%#aS.order+1])end
local function aT(gs)
local re,aU=0,0
for _,i in ipairs(gs.seq)do
if gs.team[i]=="R"then re=re+gs.pt[i]else aU=aU+gs.pt[i]end
end
local ad=re>=121
local ak=ad and"R"or"K"
local ag=ad and aU or re
local v=1+(ad and 0 or 1)if ag<90 then v=v+1 end
if ag<60 then v=v+1 end
if ag<30 then v=v+1 end
local aa=0
for _,i in ipairs(gs.seq)do if gs.team[i]~=ak then aa=aa+gs.tw[i]end end
if aa==0 then v=v+1 end
for _,i in ipairs(gs.seq)do
if gs.ann[i]~=nil then v=v+2 end
end
v=v+gs.extra[ak]-gs.extra[ad and"K"or"R"]v=a5(1,v)for _,i in ipairs(gs.seq)do
local mine=gs.team[i]
local bh=(mine==ak)and 1 or-1
local k=(gs.solo~=0 and(i==gs.solo or false))and 3 or 1
if gs.solo~=0 and i~=gs.solo then k=1 end
gs.score[i]=gs.score[i]+bh*v*k
end
gs.res=ak..v.."."..re
gs.ev={"h",0,ad and 1 or 0}end
local function aH(aB)aB.turn=0
if aB.rs==1 and aB.handNo<G.HANDS then
aB.roundOver,aB.wait,aB.round=true,300,aB.handNo
else
aB.over=true
end
end
function G.host_ask(N,P,a6,x,y)if not aO(N,P)or N.over then return false,"turn"end
local hand=N.hand[P]if a6=="ann"then
if N.ann[P]~=nil or N.played[P]>1 then return false,"ann"end
N.ann[P]=N.team[P]N.ev={"n",P,0}return true
end
if N.turn~=P then return false,"turn"end
local k=floor(tonumber(x)or 0)if a6~="play"or k<1 or k>#hand then return false,"card"end
local bi=N.trick[1]~=nil and N.trick[1][2]or nil
if not G.legal(hand,k,bi)then return false,"follow"end
local bA=string.sub(hand,k,k)N.hand[P]=string.sub(hand,1,k-1)..string.sub(hand,k+1)N.played[P]=N.played[P]+1
N.trick[#N.trick+1]={P,bA}if bA==TK.card_of(RQ,3)then N.shown[P]="R"end
N.ev={"c",P,0}if#N.trick<#N.seq then
N.turn=after(N,P)return true
end
local al={}for q,row in ipairs(N.trick)do al[q]=row[2]end
local aV=N.nplay==11
local wk=T(al,aV)
local w=N.trick[wk][1]
local p=0
for _,c2 in ipairs(al)do p=p+G.points(c2)end
N.tw[w],N.pt[w]=N.tw[w]+1,N.pt[w]+p
local wt=N.team[w]for q,row in ipairs(N.trick)do
if row[2]==TK.card_of(RA,2)and N.team[row[1]]~=wt then N.extra[wt]=N.extra[wt]+1 end
end
if p>=40 then N.extra[wt]=N.extra[wt]+1 end
if aV and al[wk]==TK.card_of(RJ,3)then N.extra[wt]=N.extra[wt]+1 end
N.lastWin,N.lastTrick=w,table.concat(al)N.trick,N.nplay,N.leader={},N.nplay+1,w
N.ev={"t",w,p}if N.nplay==12 then
aT(N)aH(N)return true
end
N.turn=w
return true
end
function G.host_auto(a2,aW)if a2.turn~=aW then return nil end
local hand=a2.hand[aW]
local bj=a2.trick[1]~=nil and a2.trick[1][2]or nil
for k=1,#hand do if G.legal(hand,k,bj)then return"play",k end end
return"play",1
end
function G.host_standin(ah,ai)
local hand=ah.hand[ai]if hand==nil then return nil end
if ah.ann[ai]==nil and ah.played[ai]==0 and ah.turn==ai then
local aC,high=0,0
for k=1,#hand do
local bk=string.sub(hand,k,k)if G.is_trump(bk)then aC=aC+1 end
if J(bk)>=80 and G.is_trump(bk)then high=high+1 end
end
if high>=5 then return"ann"end
end
if ah.turn~=ai then return nil end
local aX=ah.trick[1]~=nil and ah.trick[1][2]or nil
local R={}for k=1,#hand do if G.legal(hand,k,aX)then R[#R+1]=k end end
if#R==1 then return"play",R[1]end
local function U(k)return string.sub(hand,k,k)end
local mine=ah.team[ai]
local function aD(s)if s==ai then return true end
if ah.solo~=0 then return false end
if mine=="R"then return ah.shown[s]=="R"end
return false
end
if aX==nil then
local pick,aM=R[1],-1000
for _,k in ipairs(R)do
local ch=U(k)
local v
if G.is_trump(ch)then v=-50+(mine=="R"and J(ch)/4 or-J(ch)/4)else v=(select(1,X(ch))==RA and 40 or 0)-G.points(ch)end
if v>aM then aM,pick=v,k end
end
return"play",pick
end
local ae={}for q,row in ipairs(ah.trick)do ae[q]=row[2]end
local bN=T(ae,ah.nplay==11)
local av=ah.trick[bN][1]
local am=#ae==#ah.seq-1
local aj=0
for _,bO in ipairs(ae)do aj=aj+G.points(bO)end
local aE,cheap,aI=nil,R[1],R[1]for _,k in ipairs(R)do
local test={table.unpack(ae)}test[#test+1]=U(k)if T(test,ah.nplay==11)==#test and(aE==nil or J(U(k))<J(U(aE)))then aE=k end
local ck=G.points(U(k))*2+(G.is_trump(U(k))and 25+J(U(k))/10 or 0)
local cc=G.points(U(cheap))*2+(G.is_trump(U(cheap))and 25+J(U(cheap))/10 or 0)if ck<cc then cheap=k end
if G.points(U(k))>G.points(U(aI))and not(X(U(k))==RA and select(2,X(U(k)))==2)then aI=k end
end
if aD(av)and am then return"play",aI end
if aE~=nil and(not aD(av))and(aj>=10 or am or#ae>=2)then return"play",aE end
return"play",cheap
end
function G.host_leave(bl,bn)bl.gone[bn]=true
bl.over,bl.turn=true,0
end
function G.result(bo)
local rows={}for _,i in ipairs(bo.order)do
local s=bo.score[i]or 0
if bo.gone[i]then s=-99999 end
rows[#rows+1]={seat=i,score=s}end
return rows
end
function G.private(a3,aJ)if a3.hand==nil or a3.gone[aJ]then return nil end
return(a3.team[aJ]or"K")..a3.hand[aJ]end
local function csv(bB,f)
local out={}for i=1,G.MOST_SEATS do out[i]=(bB.hand[i]~=nil and not bB.gone[i])and tostring(f(i))or""end
return table.concat(out,",")end
function G.public(ab)
local ay,a7,aN,seq={},{},{},{}for i=1,G.MOST_SEATS do ay[i],a7[i],aN[i]="-",ab.ann[i]or"-",ab.shown[i]or"-"end
for _,row in ipairs(ab.trick)do ay[row[1]]=row[2]end
for k,i in ipairs(ab.seq)do seq[k]=tostring(i)end
return table.concat({"D"..ab.handNo,csv(ab,function(i)return#ab.hand[i]end),table.concat(ay),tostring(ab.leader),csv(ab,function(i)return ab.tw[i]or 0 end),table.concat(a7),table.concat(aN),csv(ab,function(i)return ab.score[i]or 0 end),tostring(ab.lastWin),ab.lastTrick,((ab.roundOver or ab.over)and ab.res)or"",table.concat(seq),csv(ab,function(i)return ab.played[i]or 0 end)},"|")end
local function split(s,aY)
local f={}for part in string.gmatch((s or"")..aY,"([^"..aY.."]*)"..aY)do f[#f+1]=part end
return f
end
function G.read(bC)
local f={}for part in string.gmatch((bC or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<13 or string.sub(f[1],1,1)~="D"then return nil end
local vw={handNo=tonumber(string.sub(f[1],2))or 1,count={},trick={},leader=tonumber(f[4])or 0,tw={},ann={},shown={},score={},lastWin=tonumber(f[9])or 0,lastTrick=f[10],res=f[11],seq={},played={}}for k,c in ipairs(split(f[2],","))do vw.count[k]=tonumber(c)end
for k=1,#f[3]do local bD=string.sub(f[3],k,k)vw.trick[k]=bD~="-"and bD or nil end
for k,c in ipairs(split(f[5],","))do vw.tw[k]=tonumber(c)or 0 end
for k=1,#f[6]do local bE=string.sub(f[6],k,k)vw.ann[k]=bE~="-"and bE or nil end
for k=1,#f[7]do local bF=string.sub(f[7],k,k)vw.shown[k]=bF~="-"and bF or nil end
for k,c in ipairs(split(f[8],","))do vw.score[k]=tonumber(c)or 0 end
for k=1,#f[12]do vw.seq[k]=tonumber(string.sub(f[12],k,k))end
for k,c in ipairs(split(f[13],","))do vw.played[k]=tonumber(c)or 0 end
return vw
end
local function mine(n,t)
local p=TT().my_private(n,t)or""return string.sub(p,2),string.sub(p,1,1)end
local function aw(a4)for _,i in ipairs(a4.seq)do if a4.trick[i]~=nil then return a4.trick[a4.leader]end end
return nil
end
function G.seat_word(t,i)
local aP=t.vw
if not aP or aP.count[i]==nil then return nil end
local w=OF.lang.fill("@ points",tostring(aP.score[i]or 0))if aP.ann[i]~=nil then w=OF.lang.t(aP.ann[i]=="R"and"Re!"or"Kontra!").." - "..w
elseif aP.shown[i]~=nil then w=OF.lang.t("Re").." - "..w end
return w
end
function G.status(n,t,i)
local bP=t.vw
if not bP or t.state~="T"or t.turn~=i then return nil end
return OF.lang.t("Your turn - play a card"),"good"end
function G.hints(t,i)
local bp=t.vw
if not bp then return{}end
local out={}if t.turn==i then out[1]={"Stick",OF.lang.t("Card")}out[2]={"A",OF.lang.t("Play it")}end
if bp.ann[i]==nil and(bp.played[i]or 0)<=1 then out[#out+1]={"Z",OF.lang.t("Say Re / Kontra")}end
return out
end
function G.first_card(n,t,i,p)
local bG=t.vw
if not bG then return nil end
local hand=string.sub(p,2)
local bq=aw(bG)for k=1,#hand do if G.legal(hand,k,bq)then return k end end
return nil
end
function G.input(n,t,i,c,dx,dy,aF)
local br=t.vw
if not br or t.state~="T"then return end
local hand=mine(n,t)
local bQ,zP=TT().pressed(c,A_BUTTON or 0x8000),TT().pressed(c,Z_TRIG or 0x2000)if zP and br.ann[i]==nil and(br.played[i]or 0)<=1 and#hand>0 then TT().move(n,t,"ann")return end
if t.turn~=i then return end
aF.cur=a5(1,min(#hand,aF.cur or 1))if dx~=0 and#hand>0 then aF.cur=(aF.cur-1+dx)%#hand+1 end
if bQ and#hand>0 then TT().move(n,t,"play",aF.cur)end
end
function G.props(n,t,D,now)
local bs=t.vw
if not bs then return end
local bR=D.radius(n)for i=1,t.n do
local a8=bs.count[i]or 0
if t.seats[i]~=nil and a8>0 then
D.seat_hand(n,i,a8,false,8)end
local tc=bs.trick[i]if tc~=nil and t.seats[i]~=nil then
local sp=TT().seat_spot(n,i)
local tx,ty,tz=D.toward(n,i,bR-140,0,0.8)
local e=t.ev
local from=(e.kind=="c"and e.seat==i)and TT().seat_spot(n,i)or nil
D.dealt(n,"tr"..i..tc,tc,tx,ty,tz,sp.yaw,from)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"then D.play(n,"card")elseif e.kind=="n"then D.play(n,"call")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw then
local best=0
for k=1,t.n do if t.vw.count[k]~=nil and(best==0 or(t.vw.score[k]or 0)>(t.vw.score[best]or 0))then best=k end end
for k=1,t.n do if t.vw.count[k]~=nil then D.react_seat(t,k,k==best)end end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local az=t.vw
if not az then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)
local hand,aZ=mine(n,t)
local aK=OF.lang.fill("Hand @",tostring(az.handNo))if aZ~=""and az.count[i]~=nil then
aK=aK.."  -  "..OF.lang.t(aZ=="R"and"You are Re"or"You are Kontra")end
D.line(H2,aK,top+66,sw,"gold")
local bH=TT().selection(n)or{}if#hand>0 and az.count[i]~=nil then
local on=t.state=="T"and t.turn==i
local a9={}if on then
local bt=aw(az)for k=1,#hand do a9[k]=not G.legal(hand,k,bt)end
end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,on and bH.cur or nil,nil,a9)end
local line=OF.lang.fill("Tricks: you @ - @ points",tostring(az.tw[i]or 0),tostring(az.score[i]or 0))if t.state=="E"or t.state=="G"then
if az.res~=""then
local won,value,re=string.match(az.res,"^(%a)(%d+)%.(%d+)")if won~=nil then line=OF.lang.fill(won=="R"and"Re wins with @ - @ points"or"Kontra wins - Re had @ - @ points",re,value)end
end
end
D.line(H2,line,base-48,sw,nil)end
G.DEF={key="doppelkopf",name="Doppelkopf",family="card",order=11,seats={4,4},thumb="doppelkopf",blurb="hidden partners: the queens of clubs are Re - find your side, take tricks",venues={palace=true,mode=true},clock={turn=900},rulesets={{key="classic",name="Classic",clock=900,sheet={"4 players, 48 cards (9 10 J Q K A twice), twelve each. Whoever holds a queen of clubs is Re, the others Kontra.","Trumps: the 10 of hearts, queens, jacks, diamonds. Follow the led suit. Two equal cards: the first wins (the 10 of hearts: the second).","Cards count A 11, 10 10, K 4, Q 3, J 2; Re needs 121 of 240. Z before your second card: Re / Kontra counts 2 more.","Both queens of clubs: you play alone (x3). Extras: a caught diamond ace, a trick of 40, the last trick with a jack of clubs.","Four hands; the best total wins. 30 s a turn.",}},{key="quick",name="Quick",clock=900,sheet={"As Classic, but a single hand. 30 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
