OF=OF or{}
OF.tgtoad21=OF.tgtoad21 or{}
local G=OF.tgtoad21
local function T()return OF.ttcore end
local TK=OF.tablekit
local floor,aZ,min=math.floor,math.max,math.min
G.DECKS=6
G.BETS=450
G.DEAL=75
G.STEP=36
G.SETTLE=120
G.DEFAULT_BET=5
G.MOST_BET=20
G.MOST_SEATS=6
G.POINTS_BET=10
function G.value(aJ)
local total,aj=0,0
for k=1,#aJ do
local r=TK.card(string.sub(aJ,k,k))if r~=nil then
if r==12 then
aj=aj+1
total=total+11
elseif r>=8 then
total=total+10
else
total=total+r+2
end
end
end
while total>21 and aj>0 do
total=total-10
aj=aj-1
end
return total,aj>0
end
function G.blackjack(aK,split)return not split and#aK==2 and G.value(aK)==21 end
function G.payout(aL,aB,aC,split)
local v=G.value(aL)
local dv=G.value(aC)
local a_=G.blackjack(aC,false)if v>21 then return 0 end
if G.blackjack(aL,split)then
if a_ then return aB end
return aB+floor(aB*3/2)end
if a_ then return 0 end
if dv>21 or v>dv then return aB*2 end
if v==dv then return aB end
return 0
end
local function ae(aO)if aO.shoe==nil or#aO.shoe==0 then
aO.shoe=TK.shuffle(TK.deck(G.DECKS),function(k)return aO.rng:int(0,k-1)end)end
return table.remove(aO.shoe)end
local function al(X)X.step="bets"X.simul,X.turn,X.clock=true,0,G.BETS
X.dealer,X.hole,X.down="",nil,false
X.shoe=nil
for _,i in ipairs(X.order)do
X.bet[i],X.hands[i],X.last[i]=0,nil,0
X.st[i]=X.gone[i]and"-"or"w"end
if X.points then
for _,i in ipairs(X.order)do
if X.st[i]=="w"then X.bet[i],X.st[i]=G.POINTS_BET,"b"end
end
X.simul,X.clock=false,nil
return true
end
end
local function aq(ba)
local c=0
for _,i in ipairs(ba.order)do if ba.st[i]=="w"then c=c+1 end end
return c
end
local function ao(O)
local any=false
for _,i in ipairs(O.order)do
if O.st[i]=="b"then
O.hands[i]={{cards="",bet=O.bet[i],done=false}}O.st[i]="p"any=true
elseif O.st[i]=="w"then
O.st[i]="o"end
end
O.simul,O.clock=false,nil
if not any then
O.over=true
return
end
O.hand=O.hand+1
for _=1,2 do
for _,i in ipairs(O.order)do
if O.hands[i]~=nil then O.hands[i][1].cards=O.hands[i][1].cards..ae(O)end
end
end
O.dealer=ae(O)O.hole=ae(O)O.down=true
for _,i in ipairs(O.order)do
local a0=O.hands[i]if a0~=nil and G.value(a0[1].cards)==21 then a0[1].done=true end
end
O.step,O.turn="deal",0
O.resolve=G.DEAL
O.ev={"d",0,0}end
local function ag(ai,from)
local av=from==nil
for _,i in ipairs(ai.order)do
if av then
local bb=ai.hands[i]if bb~=nil and not ai.gone[i]then
for k,h in ipairs(bb)do
if not h.done then
ai.step,ai.turn,ai.at="play",i,k
return true
end
end
end
end
if i==from then av=true end
end
ai.step,ai.turn,ai.at="toad",0,0
ai.down=false
ai.dealer=ai.dealer..(ai.hole or"")ai.hole=nil
ai.resolve=G.STEP
ai.ev={"f",0,0}return false
end
local function aD(aa)for _,i in ipairs(aa.order)do
local a1=aa.hands[i]if a1~=nil then
local back,ab=0,0
for _,h in ipairs(a1)do
back=back+G.payout(h.cards,h.bet,aa.dealer,#a1>1)ab=ab+h.bet
end
if not aa.gone[i]and not aa.points then T().give(aa,i,back,"chips")end
aa.last[i]=back-ab
aa.net[i]=(aa.net[i]or 0)+back-ab
aa.st[i]=back>ab and"+"or(back==ab and"="or"x")end
end
aa.step,aa.turn="settle",0
aa.ev={"W",0,0}if aa.hand>=aa.hands_of then
aa.over=true
else
aa.roundOver,aa.wait,aa.round=true,G.SETTLE,aa.hand
end
end
function G.host_new(ad,rs,order,bd)ad.rng=bd
ad.points=rs==3
ad.hands_of=rs==2 and 10 or 5
ad.st,ad.bet,ad.hands,ad.last,ad.net,ad.gone={},{},{},{},{},{}for _,i in ipairs(order)do ad.net[i]=0 end
ad.hand=0
if al(ad)then
ao(ad)while(ad.resolve or 0)>0 and not ad.over and not ad.roundOver do
ad.resolve=0
G.host_resolve(ad)end
ad.resolve=0
end
end
function G.host_round(bf)if al(bf)then ao(bf)end
end
function G.host_resolve(U)if U.step=="deal"then
local up=TK.card(string.sub(U.dealer,1,1))if(up==12 or(up~=nil and up>=8))and G.blackjack(U.dealer..(U.hole or""),false)then
U.dealer,U.hole,U.down=U.dealer..U.hole,nil,false
U.ev={"f",0,1}return aD(U)end
ag(U,nil)elseif U.step=="toad"then
local live=false
for _,i in ipairs(U.order)do
for _,h in ipairs(U.hands[i]or{})do if G.value(h.cards)<=21 then live=true end end
end
if live and G.value(U.dealer)<17 then
U.dealer=U.dealer..ae(U)U.resolve=G.STEP
U.ev={"c",0,0}else
aD(U)end
end
end
local function aE(aT,i)for k,h in ipairs(aT.hands[i]or{})do
if not h.done then
aT.at=k
return
end
end
aT.st[i]="s"ag(aT,i)end
function G.host_ask(N,J,aw,x)if aw=="close"and J==0 then
if N.step~="bets"then return false,"phase"end
N.missed={}for _,i in ipairs(N.order)do if N.st[i]=="w"then N.missed[i]=true end end
ao(N)return true
end
if aw=="bet"then
if N.step~="bets"or N.st[J]~="w"then return false,"phase"end
local ah=floor(tonumber(x)or 0)if ah<1 or ah>min(G.MOST_BET,T().room(N,J,"chips"))then return false,"amount"end
if not T().take(N,J,ah,"chips")then return false,"chips"end
N.bet[J],N.st[J]=ah,"b"N.ev={"k",J,ah}if aq(N)==0 then ao(N)end
return true
end
if N.step~="play"or N.turn~=J then return false,"turn"end
local hs=N.hands[J]
local k=N.at or 1
local h=hs~=nil and hs[k]or nil
if h==nil then return false,"hand"end
if aw=="hit"then
h.cards=h.cards..ae(N)N.ev={"c",J,k}if G.value(h.cards)>=21 then h.done=true end
elseif aw=="stay"then
h.done=true
N.ev={"t",J,k}elseif aw=="double"then
if#h.cards~=2 or not(N.points or T().take(N,J,h.bet,"chips"))then return false,"double"end
N.bet[J]=N.bet[J]+h.bet
h.bet=h.bet*2
h.cards=h.cards..ae(N)h.done=true
N.ev={"c",J,k}elseif aw=="split"then
if#hs~=1 or#h.cards~=2 then return false,"split"end
local r1,r2=TK.card(string.sub(h.cards,1,1)),TK.card(string.sub(h.cards,2,2))if r1~=r2 or not(N.points or T().take(N,J,h.bet,"chips"))then return false,"split"end
N.bet[J]=N.bet[J]+h.bet
local aF={cards=string.sub(h.cards,2,2)..ae(N),bet=h.bet,done=false}h.cards=string.sub(h.cards,1,1)..ae(N)hs[2]=aF
N.ev={"c",J,2}if r1==12 then h.done,aF.done=true,true end
else
return false,"act"end
if h.done then aE(N,J)end
return true
end
function G.host_auto(a2,aP)if aP==0 then return a2.step=="bets"and"close"or nil end
if a2.step=="play"and a2.turn==aP then return"stay"end
return nil
end
function G.host_standin(aH,ax)if aH.step=="bets"and aH.st[ax]=="w"then return"bet",G.DEFAULT_BET end
if aH.step=="play"and aH.turn==ax then
local h=aH.hands[ax]and aH.hands[ax][aH.at or 1]or nil
if h~=nil and G.value(h.cards)<17 then return"hit"end
return"stay"end
return nil
end
function G.host_leave(gs,P)if gs.step=="bets"and gs.st[P]=="b"and(gs.bet[P]or 0)>0 and not gs.points then
T().give(gs,P,gs.bet[P],"chips")gs.bet[P]=0
end
gs.gone[P]=true
local was=gs.st[P]gs.st[P]="-"if gs.hands[P]~=nil then
for _,h in ipairs(gs.hands[P])do h.done=true end
end
if gs.step=="bets"and(was=="w"or was=="b")then
local any=false
for _,i in ipairs(gs.order)do if gs.st[i]=="b"then any=true end end
if gs.step=="bets"and any and aq(gs)==0 then ao(gs)end
elseif gs.step=="play"and gs.turn==P then
ag(gs,P)end
end
function G.result(bg)
local rows={}for _,i in ipairs(bg.order)do rows[#rows+1]={seat=i,score=bg.net[i]or 0}end
return rows
end
local a3={bets="b",deal="d",play="p",toad="t",settle="s"}
function G.public(ak)
local ay={}for i=1,G.MOST_SEATS do
if ak.st[i]==nil then
ay[i]=""else
local parts={}for k,h in ipairs(ak.hands[i]or{})do parts[k]=h.cards end
ay[i]=table.concat({ak.st[i],tostring(ak.bet[i]or 0),table.concat(parts,"/"),tostring(ak.last[i]or 0),tostring(ak.net[i]or 0)},":")end
end
return table.concat({"J"..(ak.dealer or""),ak.down and"1"or"0",a3[ak.step]or"-",tostring(ak.hand or 0).."."..tostring(ak.hands_of or 5),tostring(ak.at or 0),table.concat(ay,","),ak.points and"p"or""},"|")end
function G.read(bh)
local f={}for part in string.gmatch((bh or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<6 or string.sub(f[1],1,1)~="J"then return nil end
local aU={dealer=string.sub(f[1],2),down=f[2]=="1",step=f[3],at=tonumber(f[5])or 0,seat={},points=f[7]=="p"}
local h,bn=string.match(f[4],"^(%d+)%.(%d+)$")aU.hand,aU.hands=tonumber(h)or 0,tonumber(bn)or 5
local k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local st,bi,aV,a4,bj=string.match(entry,"^(.):(%d+):([%a/]*):(%-?%d+):(%-?%d+)$")if st~=nil then
local list={}for part in string.gmatch(aV.."/","([^/]*)/")do if part~=""then list[#list+1]=part end end
aU.seat[k]={st=st,bet=tonumber(bi),hands=list,last=tonumber(a4),net=tonumber(bj)}end
end
return aU
end
function G.seat_word(t,i)
local a5=t.vw
local s=a5 and a5.seat[i]or nil
if s==nil then return nil end
if s.st=="w"then return OF.lang.t("betting")end
if s.st=="o"then return OF.lang.t("sits this hand out")end
if a5.step=="s"then
if s.last>0 then return OF.lang.fill("won @",tostring(s.last))end
if s.last<0 then return OF.lang.fill("lost @",tostring(-s.last))end
return(s.bet or 0)>0 and OF.lang.t("push")or""end
if(s.bet or 0)>0 then
local aI={}for k,h in ipairs(s.hands)do aI[k]=tostring((G.value(h)))end
if#aI==0 then return OF.lang.fill("bet @",tostring(s.bet))end
return OF.lang.fill("@ on @",tostring(s.bet),table.concat(aI,"/"))end
return""end
function G.status(n,t,i)
local aW=t.vw
if not aW or t.state~="T"then return nil end
if aW.step=="b"then
local s=aW.seat[i]if s~=nil and s.st=="w"then return OF.lang.t("Place your bet"),"good"end
return OF.lang.t("The bets are open"),"gold"end
if aW.step=="p"and t.turn==i then return OF.lang.t("Your turn - hit or stand"),"good"end
return nil
end
function G.hints(t,i)
local aX=t.vw
if not aX then return{}end
local s=aX.seat[i]if aX.step=="b"and s~=nil and s.st=="w"then
return{{"Stick",OF.lang.t("Bet")},{"A",OF.lang.t("Place it")}}end
if aX.step=="p"and t.turn==i then
return{{"A",OF.lang.t("Hit")},{"B",OF.lang.t("Stand")},{"Z",OF.lang.t("Double")},{"Y",OF.lang.t("Split")}}end
return{}end
function G.input(n,t,i,c,dx,dy,am)
local aY=t.vw
if not aY or t.state~="T"then return end
am.bet=am.bet or G.DEFAULT_BET
local s=aY.seat[i]if aY.step=="b"and s~=nil and s.st=="w"then
if dy~=0 then am.bet=aZ(1,min(G.MOST_BET,am.bet+dy*(am.bet>=5 and 5 or 1)))end
if dx~=0 then am.bet=aZ(1,min(G.MOST_BET,am.bet+dx))end
if T().pressed(c,A_BUTTON or 0x8000)then T().move(n,t,"bet",am.bet)end
return
end
if aY.step~="p"or t.turn~=i then return end
if T().pressed(c,A_BUTTON or 0x8000)then T().move(n,t,"hit")elseif T().pressed(c,B_BUTTON or 0x4000)then T().move(n,t,"stay")elseif T().pressed(c,Z_TRIG or 0x2000)then T().move(n,t,"double")elseif T().pressed(c,Y_BUTTON or 0x0080)then T().move(n,t,"split")end
end
function G.props(n,t,D,now)
local aQ=t.vw
if not aQ then return end
local c=T().spot(n)
local d=T().dealer_spot(n)or c
local az={x=d.x+(c.x-d.x)*0.2,y=c.y+D.TABLE_TOP+4,z=d.z+(c.z-d.z)*0.2}
local aA=aQ.dealer
local aM=#aA+(aQ.down and 1 or 0)for k=1,aM do
local ch=k<=#aA and string.sub(aA,k,k)or nil
if aQ.down and k==2 then ch=nil end
local x,y,z=D.toward(n,-1,D.radius(n)-96,(k-(aM+1)/2)*20,0.6)D.dealt(n,"d"..k,ch,x,y,z,d.yaw,az,0,ch~=nil)end
local bo=D.radius(n)for i=1,t.n do
local s=aQ.seat[i]if s~=nil and t.seats[i]~=nil then
local sp=T().seat_spot(n,i)for hk,h in ipairs(s.hands)do
local a6=(#s.hands>1)and(hk==1 and-16 or 16)or 0
for k=1,#h do
local x,y,z=D.toward(n,i,bo-70-k*4,a6+(k-1)*6,0.6+(k-1)*TK.CARD_STEP)D.dealt(n,"s"..i.."h"..hk.."c"..k,string.sub(h,k,k),x,y,z,sp.yaw,az,k>1 and TK.FAN_ROLL or 0)end
end
if(s.bet or 0)>0 then
local x,y,z=D.toward(n,i,bo-44,0,0.2)D.stakes(n,"bet"..i,s.bet,x,y,z,false)end
end
end
D.put(n,"shoe","of_ct_shoe_geo",az.x+22,c.y+D.TABLE_TOP,az.z,D.MODEL_K,d.yaw)end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="d"then D.play(n,"shuffle")elseif e.kind=="c"or e.kind=="f"then D.play(n,"card")elseif e.kind=="k"then D.play(n,"chips")elseif e.kind=="t"then D.play(n,"knock")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.last or 0)>0 then D.react_seat(t,i,true)any=true
elseif(s.last or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local a7=t.vw
if not a7 or(a7.step~="t"and a7.step~="s")then return nil end
local d,s=T().dealer_spot(n),T().seat_spot(n,i)if d==nil then return nil end
local x,y,z=D.toward(n,-1,D.radius(n)-100,0,0)return"dealer",s.x+(d.x-s.x)*0.2,s.y+210,s.z+(d.z-s.z)*0.2,x,y,z
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=floor(sh-H2.MARGIN-170)
local top=floor(sh*0.11)
local R=#vw.dealer+(vw.down and 1 or 0)if R>0 then
local bk=G.value(vw.dealer)
local ap=vw.down and OF.lang.fill("Luigi @ + ?",tostring(bk))or OF.lang.fill("Luigi @",tostring(bk))ap=ap.."  -  "..OF.lang.fill("hand @ of @",tostring(vw.hand),tostring(vw.hands))if vw.points and vw.seat[i]~=nil then ap=ap.."  -  "..OF.lang.fill("your points @",tostring(vw.seat[i].net or 0))end
D.line(H2,ap,top,sw,"info")
local list=TK.chars(vw.dealer)if vw.down then list[2]="?"end
local aN={}for k=1,R do aN[k]=(list[k]~="?"and list[k])or nil end
local w,aR=34,6
local total=R*(w+aR)-aR
local x0=floor(sw/2-total/2)for k=1,R do D.hud_card(H2,aN[k],x0+(k-1)*(w+aR),top+46,w,255)end
else
D.line(H2,OF.lang.fill("hand @ of @",tostring(vw.hand+1),tostring(vw.hands)),top,sw,"info")end
local s=vw.seat[i]if s==nil then return end
for k,h in ipairs(s.hands)do
local cx=#s.hands>1 and(sw/2+(k-1.5)*260)or sw/2
local v,a8=G.value(h)
local word=tostring(v)if v>21 then word=OF.lang.t("bust")elseif G.blackjack(h,#s.hands>1)then word=OF.lang.t("blackjack")elseif a8 then word=OF.lang.fill("soft @",tostring(v))end
local aG=vw.step=="p"and t.turn==i and vw.at==k
D.hud_cards(H2,TK.chars(h),cx,base,46,8,aG and 255 or 200)H2.text_mid(word,cx,base+84,"body",aG and"accent"or"ink",255,"center")end
if vw.step=="b"and s.st=="w"then
local bl=T().selection(n)or{}D.line(H2,OF.lang.fill("Your bet: @ chips - blackjack pays 3 to 2",tostring(bl.bet or G.DEFAULT_BET)),base-48,sw,"gold")elseif vw.step=="s"and vw.points then
local a9=s.last>0 and OF.lang.fill("You win - +@ points",tostring(s.last))or(s.last<0 and OF.lang.fill("Luigi wins this hand - @ points",tostring(s.last)))or OF.lang.t("A tie - no points move")D.line(H2,a9,base-48,sw,s.last>0 and"gold"or nil)elseif vw.step=="s"then
local aS=s.last>0 and OF.lang.fill("You win - @ chips back",tostring(s.last+(s.bet or 0)))or(s.last==0 and(s.bet or 0)>0 and OF.lang.t("A tie - your bet comes back"))or((s.bet or 0)>0 and OF.lang.t("Luigi wins this hand"))or nil
if aS~=nil then D.line(H2,aS,base-48,sw,s.last>0 and"gold"or nil)end
end
end
G.DEF={key="toad21",name="Luigi's 21",family="card",order=2,seats={1,6},purse="chips",house="blackjack",thumb="blackjack",venues={palace=true,mode=true},reach="dcf",blurb="against Luigi - hit or stand, 21 without going over",clock={turn=600},rulesets={{key="classic",name="Five hands",clock=600,sheet={"1-6 players against Luigi; six decks, shuffled before every hand.","The bets open for everybody at once: 1-20 play chips (stick, A). No bet: you sit the hand out.","Two cards each, Luigi one up and one down. Hit (A), stand (B), double (Z) or split a pair (Y).","Luigi peeks under a ten or an ace; he draws to 16 and stands on every 17.","A win pays 1 to 1, a blackjack 3 to 2, a tie gives the bet back.","Five hands; the places go by the chips won. 20 s a turn - then you stand.",}},{key="long",name="Ten hands",clock=600,sheet={"The same table, ten hands long: 1-20 play chips a hand.","Hit, stand, double or split; Luigi draws to 16 and stands on every 17.","A win pays 1 to 1, a blackjack 3 to 2, a tie gives the bet back.","The places go by the chips won over the ten hands. 20 s a turn.",}},{key="points",name="Points",clock=600,sheet={"1-6 players against Luigi, six decks; no chips - every hand is played for 10 points.","Two cards each, Luigi one up and one down. Hit (A), stand (B), double (Z) or split a pair (Y):","a double or a split plays for 10 more. Luigi draws to 16 and stands on every 17.","A win +10, a blackjack +15, a tie 0, a loss -10.","Five hands; the most points win, equal totals share the place. 20 s a turn - then you stand.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
