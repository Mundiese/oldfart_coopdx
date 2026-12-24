OF=OF or{}
OF.tgholdem=OF.tgholdem or{}
local G=OF.tgholdem
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,aW,min=math.floor,math.max,math.min
G.SB,G.BB=1,2
G.DEAL=60
G.STREET=54
G.SHOW=210
G.RUNOUT=90
G.LEAST=G.BB
G.MOST_SEATS=6
G.NAMES={[0]="High card","Pair","Two pair","Three of a kind","Straight","Flush","Full house","Four of a kind","Straight flush"}
function G.score5(rs,ss)
local counts={}for k=1,5 do counts[rs[k]]=(counts[rs[k]]or 0)+1 end
local groups={}for r,c in pairs(counts)do groups[#groups+1]={r=r,c=c}end
table.sort(groups,function(a,b)if a.c~=b.c then return a.c>b.c end
return a.r>b.r
end)
local aX=ss[1]==ss[2]and ss[1]==ss[3]and ss[1]==ss[4]and ss[1]==ss[5]
local ab,high=false,nil
if#groups==5 then
local top,low=groups[1].r,groups[5].r
if top-low==4 then ab,high=true,top end
if top==12 and groups[2].r==3 and low==0 then ab,high=true,3 end
end
local cat
if ab and aX then cat=8
elseif groups[1].c==4 then cat=7
elseif groups[1].c==3 and groups[2].c==2 then cat=6
elseif aX then cat=5
elseif ab then cat=4
elseif groups[1].c==3 then cat=3
elseif groups[1].c==2 and groups[2].c==2 then cat=2
elseif groups[1].c==2 then cat=1
else cat=0 end
local score=cat
if ab then
score=score*13+high
for _=2,5 do score=score*13 end
else
local k=0
for _,g in ipairs(groups)do
score=score*13+g.r
k=k+1
end
for _=k+1,5 do score=score*13 end
end
return score,cat
end
function G.best(aY)
local list={}for k=1,#aY do
local r,s=TK.card(string.sub(aY,k,k))if r~=nil then list[#list+1]={r=r,s=s}end
end
local count=#list
if count<5 then return-1,-1 end
local best,aI=-1,-1
local aB={1,2,3,4,5}
local bt,bu={},{}while true do
for k=1,5 do
bt[k]=list[aB[k]].r
bu[k]=list[aB[k]].s
end
local bw,cat=G.score5(bt,bu)if bw>best then best,aI=bw,cat end
local k=5
while k>=1 and aB[k]==count-5+k do k=k-1 end
if k<1 then break end
aB[k]=aB[k]+1
for j=k+1,5 do aB[j]=aB[j-1]+1 end
end
return best,aI
end
function G.pots(aJ,live)
local levels,a1={},{}for _,v in pairs(aJ)do
if v>0 and not a1[v]then
a1[v]=true
levels[#levels+1]=v
end
end
table.sort(levels)
local out,a2={},0
for _,lv in ipairs(levels)do
local aj,aq=0,{}for i,v in pairs(aJ)do
aj=aj+aW(0,min(v,lv)-a2)if live[i]and v>=lv then aq[#aq+1]=i end
end
table.sort(aq)if aj>0 then
if#aq==0 and#out>0 then
out[#out].amount=out[#out].amount+aj
else
out[#out+1]={amount=aj,seats=aq}end
end
a2=lv
end
return out
end
local function a_(bN)return function(k)return bN.rng:int(0,k-1)end end
local function ay(bO)return table.remove(bO.deck)end
local function aK(bx,i)return bx.st[i]=="p"or bx.st[i]=="a"end
local function al(bz,bA)
local c=0
for _,i in ipairs(bz.order)do if bA[bz.st[i]or"-"]then c=c+1 end end
return c
end
local function P(a3,from,bB)
local at=0
for k,i in ipairs(a3.order)do if i==from then at=k end end
for step=1,#a3.order do
local i=a3.order[(at-1+step)%#a3.order+1]if bB[a3.st[i]or"-"]then return i end
end
return nil
end
local ah={p=true}
local a4={p=true,a=true}
local function av(aF,i,X)X=min(X,aF.stack[i]or 0)if X<=0 then return 0 end
if not TT().take(aF,i,X,"coins")then return 0 end
aF.stack[i]=aF.stack[i]-X
aF.bet[i]=(aF.bet[i]or 0)+X
aF.contrib[i]=(aF.contrib[i]or 0)+X
if aF.stack[i]<=0 then aF.st[i]="a"end
return X
end
local function aw(J)
local aC={}for _,i in ipairs(J.order)do
J.bet[i],J.shown[i],J.hands[i],J.won[i]=0,"","",0
if J.gone[i]then
J.st[i],J.stack[i]="-",0
else
local room=TT().room(J,i,"coins")if room>=G.LEAST then
aC[#aC+1]=i
J.st[i],J.stack[i]="p",room
else
J.st[i],J.stack[i]="o",0
end
end
end
if#aC<2 then return false end
J.contrib={}J.deck=TK.shuffle(TK.deck(1),a_(J))J.board=""if J.button==nil then
J.button=J.st[J.order[1]]=="p"and J.order[1]or P(J,J.order[1],ah)else
J.button=P(J,J.button,ah)end
local sb=#aC==2 and J.button or P(J,J.button,ah)
local bC=P(J,sb,ah)av(J,sb,G.SB)av(J,bC,G.BB)J.cur,J.minRaise=G.BB,G.BB
for _=1,2 do
for _,i in ipairs(aC)do J.hands[i]=J.hands[i]..ay(J)end
end
J.acted,J.street={},0
J.first=P(J,bC,ah)J.hand=(J.hand or 0)+1
J.step="deal"J.turn=0
J.ev={"d",0,0}return true
end
local function ax(a5)for _,i in ipairs(a5.order)do
if a5.st[i]=="p"and(not a5.acted[i]or(a5.bet[i]or 0)<a5.cur)then return false end
end
return true
end
local function ai(U)
local live,ae={},{}for _,i in ipairs(U.order)do
ae[i]=U.contrib[i]or 0
if aK(U,i)then live[i]=true end
end
local aO,aa={},0
for i in pairs(live)do
aa=aa+1
aO[i]=G.best(U.hands[i]..U.board)end
local won,total={},0
for _,v in pairs(ae)do total=total+v end
for _,a6 in ipairs(G.pots(ae,live))do
local best,O=-2,{}for _,i in ipairs(a6.seats)do
local sc=aa>1 and aO[i]or 0
if sc>best then best,O=sc,{i}elseif sc==best then O[#O+1]=i end
end
if#O==0 then
for i in pairs(live)do O[#O+1]=i end
end
if#O>0 then
local each=floor(a6.amount/#O)
local rest=a6.amount-each*#O
local ag,from={},U.button
for _=1,#U.order do
from=P(U,from,{p=true,a=true,f=true,o=true,["-"]=true})for _,w in ipairs(O)do if w==from then ag[#ag+1]=from end end
end
if#ag==0 then ag=O end
for k,i in ipairs(ag)do won[i]=(won[i]or 0)+each+(k==1 and rest or 0)end
end
end
local aR=0
for _,v in pairs(won)do aR=aR+v end
if not TT().pay_pot(U,won,total,"coins")then
won={}for i,v in pairs(ae)do if v>0 and not U.gone[i]then TT().give(U,i,v,"coins")won[i]=v end end
end
local _=aR
for _,i in ipairs(U.order)do
local back,put=won[i]or 0,ae[i]or 0
U.won[i]=back-put
U.net[i]=(U.net[i]or 0)+back-put
if live[i]and aa>1 then U.shown[i]=U.hands[i]end
U.stack[i]=live[i]and back or 0
end
U.fold=aa<=1
U.step="show"U.turn=0
U.ev={"W",0,0}if U.hand>=U.hands_of then
U.over=true
else
U.roundOver,U.wait,U.round=true,G.SHOW,U.hand
end
end
local function N(R)for _,i in ipairs(R.order)do R.bet[i]=0 end
R.cur,R.minRaise,R.acted=0,G.BB,{}R.street=R.street+1
if R.street==1 then
R.board=ay(R)..ay(R)..ay(R)elseif R.street<=3 then
R.board=R.board..ay(R)else
return ai(R)end
if al(R,ah)<=1 then
while#R.board<5 do R.board=R.board..ay(R)end
R.street=4
R.resolve=G.RUNOUT
R.ev={"c",0,4}return ai(R)end
R.step="street"R.turn=0
R.resolve=G.STREET
R.ev={"c",0,R.street}end
local function after(aP,from)if al(aP,a4)<=1 then return ai(aP)end
if ax(aP)then return N(aP)end
local bk=P(aP,from,ah)if bk==nil then return N(aP)end
aP.step,aP.turn="bet",bk
end
function G.host_new(ad,bP,order,bD)ad.rng=bD
ad.hands_of=bP==2 and 12 or 6
ad.st,ad.stack,ad.bet,ad.contrib,ad.shown,ad.hands={},{},{},{},{},{}ad.won,ad.net,ad.gone,ad.acted={},{},{},{}for _,i in ipairs(order)do ad.net[i]=0 end
ad.hand=0
if not aw(ad)then
ad.over=true
return
end
ad.step="bet"ad.turn=ad.first
if ad.turn==nil then N(ad)end
ad.ev=nil
end
function G.host_round(bp)if not aw(bp)then
bp.over=true
return
end
bp.resolve=G.DEAL
end
function G.host_resolve(az)if az.step=="deal"then
az.step,az.turn="bet",az.first
if az.turn==nil then N(az)end
elseif az.step=="street"then
local bl=P(az,az.button,ah)if bl==nil then return N(az)end
az.step,az.turn="bet",bl
end
end
function G.host_ask(gs,T,aQ,x)if gs.step~="bet"or gs.turn~=T or gs.st[T]~="p"then return false,"turn"end
local aD=gs.cur-(gs.bet[T]or 0)if aQ=="fold"then
gs.st[T]="f"gs.ev={"x",T,0}elseif aQ=="call"then
if aD>0 then
av(gs,T,aD)gs.ev={"k",T,aD}else
gs.ev={"t",T,0}end
elseif aQ=="raise"or aQ=="allin"then
local to=floor(tonumber(x)or 0)
local most=(gs.bet[T]or 0)+(gs.stack[T]or 0)if aQ=="allin"then to=most end
if to>most then to=most end
if to<=gs.cur then return false,"raise"end
if to<gs.cur+gs.minRaise and to<most then return false,"raise"end
local aL=to-gs.cur
av(gs,T,to-(gs.bet[T]or 0))if aL>=gs.minRaise then gs.minRaise=aL end
gs.cur=to
gs.acted={}gs.ev={"k",T,to}else
return false,"act"end
gs.acted[T]=true
after(gs,T)return true
end
function G.host_auto(bf,a7)if bf.step~="bet"or bf.turn~=a7 then return nil end
if(bf.bet[a7]or 0)>=bf.cur then return"call"end
return"fold"end
function G.host_standin(aG,aS)if aG.step~="bet"or aG.turn~=aS then return nil end
local _,cat=G.best((aG.hands[aS]or"")..(aG.board or""))
local a8=aG.cur-(aG.bet[aS]or 0)if(cat or-1)>=2 and aG.rng:int(0,2)==0 then return"raise",aG.cur+aG.minRaise end
if a8<=2 or(cat or-1)>=1 then return"call"end
return aG.rng:int(0,2)==0 and"call"or"fold"end
function G.host_leave(am,ao)am.gone[ao]=true
local bg=aK(am,ao)if am.st[ao]~=nil and am.st[ao]~="o"then am.st[ao]="f"end
if not bg or am.step=="show"then return end
if al(am,a4)<=1 then return ai(am)end
if am.step=="bet"and am.turn==ao then
if ax(am)then return N(am)end
local bn=P(am,ao,ah)if bn==nil then return N(am)end
am.turn=bn
end
end
function G.result(bE)
local rows={}for _,i in ipairs(bE.order)do rows[#rows+1]={seat=i,score=bE.net[i]or 0}end
return rows
end
function G.private(bF,bq)if bF.hands==nil then return nil end
return bF.hands[bq]end
local br={deal="d",bet="b",street="s",show="w"}
function G.public(ap)
local aM,a9={},0
for _,v in pairs(ap.contrib or{})do a9=a9+v end
for i=1,G.MOST_SEATS do
local st=ap.st[i]if st==nil then
aM[i]=""else
aM[i]=table.concat({st,tostring(ap.stack[i]or 0),tostring(ap.bet[i]or 0),ap.shown[i]or"",tostring(ap.won[i]or 0),tostring(ap.net[i]or 0)},":")end
end
return table.concat({"H"..(ap.board or""),tostring(ap.button or 0),br[ap.step]or"-",tostring(ap.cur or 0).."."..tostring(ap.minRaise or G.BB),tostring(ap.hand or 0).."."..tostring(ap.hands_of or 6),table.concat(aM,","),ap.fold and"f"or"",tostring(a9)},"|")end
function G.read(bG)
local f={}for part in string.gmatch((bG or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<6 or string.sub(f[1],1,1)~="H"then return nil end
local aH={board=string.sub(f[1],2),button=tonumber(f[2])or 0,step=f[3],seat={},fold=f[7]=="f"}
local bH,mr=string.match(f[4],"^(%d+)%.(%d+)$")aH.cur,aH.minRaise=tonumber(bH)or 0,tonumber(mr)or G.BB
local h,hs=string.match(f[5],"^(%d+)%.(%d+)$")aH.hand,aH.hands=tonumber(h)or 0,tonumber(hs)or 6
local k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local bI,bh,bJ,bi,won,bK=string.match(entry,"^(.):(%-?%d+):(%-?%d+):(%a*):(%-?%d+):(%-?%d+)$")if bI~=nil then
aH.seat[k]={st=bI,stack=tonumber(bh),bet=tonumber(bJ),shown=bi,won=tonumber(won),net=tonumber(bK)}end
end
aH.pot=tonumber(f[8])or 0
local aT=0
for _,s in pairs(aH.seat)do aT=aT+(s.bet or 0)end
aH.potIn=aW(0,aH.pot-aT)return aH
end
local function ak(bQ,i)return bQ.seat[i]or{st="-",stack=0,bet=0,shown="",won=0,net=0}end
function G.seat_word(t,i)
local bs=t.vw
if not bs then return nil end
local s=bs.seat[i]if s==nil then return nil end
if s.st=="o"then return OF.lang.t("no coins today")end
if s.st=="f"then return OF.lang.t("folded")end
if bs.step=="w"then
local w=s.won or 0
if w>0 then return OF.lang.fill("won @",tostring(w))end
return w<0 and OF.lang.fill("lost @",tostring(-w))or""end
local aU=s.st=="a"and OF.lang.t("all in")or OF.lang.fill("@ left",tostring(s.stack))if(s.bet or 0)>0 then aU=OF.lang.fill("bet @ - ",tostring(s.bet))..aU end
return aU
end
function G.status(n,t,i)
local ba=t.vw
if not ba or t.state~="T"then
if ba and(t.state=="E"or t.state=="G")then
return ba.fold and OF.lang.t("Everybody else folded")or OF.lang.t("Showdown"),"gold"end
return nil
end
if t.turn==i then
local need=ba.cur-(ak(ba,i).bet or 0)if need>0 then return OF.lang.fill("Your turn - @ to call",tostring(need)),"good"end
return OF.lang.t("Your turn - check or bet"),"good"end
return nil
end
function G.hints(t,i)
local bj=t.vw
if not bj or t.turn~=i or bj.step~="b"then return{}end
local s=ak(bj,i)
local need=bj.cur-(s.bet or 0)return{{"A",need>0 and OF.lang.fill("Call @",tostring(min(need,s.stack or 0)))or OF.lang.t("Check")},{"Z",OF.lang.t("Raise")},{"Stick",OF.lang.t("Amount")},{"B",OF.lang.t("Fold")}}end
function G.input(n,t,i,c,dx,dy,aE)
local bb=t.vw
if not bb or t.state~="T"or t.turn~=i or bb.step~="b"then
aE.raise=nil
return
end
local s=ak(bb,i)
local most=(s.bet or 0)+(s.stack or 0)
local least=min(most,bb.cur+bb.minRaise)aE.raise=aW(least,min(most,aE.raise or least))if dy~=0 or dx~=0 then aE.raise=aW(least,min(most,aE.raise+(dy~=0 and dy or dx)))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"call")elseif TT().pressed(c,B_BUTTON or 0x4000)then TT().move(n,t,"fold")elseif TT().pressed(c,Z_TRIG or 0x2000)then
if aE.raise>=most then TT().move(n,t,"allin")else TT().move(n,t,"raise",aE.raise)end
end
end
function G.props(n,t,D,now)
local a0=t.vw
if not a0 then return end
local c=TT().spot(n)
local d=TT().dealer_spot(n)or c
local bd={x=d.x,y=c.y+D.TABLE_TOP+30,z=d.z}
local yaw=d.yaw or c.yaw
for k=1,#a0.board do
local x,y,z=D.toward(n,-1,8,(k-3)*21,0.6)D.dealt(n,"b"..k,string.sub(a0.board,k,k),x,y,z,yaw,bd)end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local bR=D.radius(n)for i=1,t.n do
local s=a0.seat[i]if s~=nil and t.seats[i]~=nil and(s.st=="p"or s.st=="a"or(s.shown or"")~="")then
local sp=TT().seat_spot(n,i)
local aA=s.shown or""if i==mine and aA==""then aA=TT().my_private(n,t)end
for k=1,2 do
local x,y,z=D.toward(n,i,bR-62,(k-1.5)*13,0.6+(k-1)*TK.CARD_STEP)
local ch=#aA>=k and string.sub(aA,k,k)or nil
D.dealt(n,"h"..i.."c"..k,ch,x,y,z,sp.yaw,bd,k>1 and TK.FAN_ROLL or 0,ch~=nil)end
end
if s~=nil and(s.bet or 0)>0 then
local x,y,z=D.toward(n,i,bR-92,0,0.2)D.stakes(n,"bet"..i,s.bet,x,y,z,true)end
if i==a0.button and t.seats[i]~=nil then
local x,y,z=D.toward(n,i,bR-70,26,0.3)D.put(n,"button","of_ct_button_geo",x,y,z,D.MODEL_K,0)end
end
local bo=a0.potIn or 0
if bo>0 then
local x,y,z=D.toward(n,-1,-30,0,0.2)D.stakes(n,"pot",bo,x,y,z,true)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="d"then D.play(n,"shuffle")elseif e.kind=="c"or e.kind=="x"then D.play(n,"card")elseif e.kind=="k"then D.play(n,"chips")elseif e.kind=="t"then D.play(n,"knock")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.won or 0)>0 then D.react_seat(t,i,true)any=true
elseif(s.won or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local bL=t.vw
if not bL or bL.step~="w"then return nil end
local c,s=TT().spot(n),TT().seat_spot(n,i)return"show",c.x+(s.x-c.x)*0.5,c.y+260,c.z+(s.z-c.z)*0.5,c.x,c.y+D.TABLE_TOP,c.z
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local aN=TK.chars(vw.board)
local top=floor(sh*0.11)if#aN>0 then D.hud_cards(H2,aN,sw/2,top,38,8,255)end
local aV=OF.lang.fill("Pot @ coins",tostring(vw.pot))aV=aV.."  -  "..OF.lang.fill("hand @ of @",tostring(vw.hand),tostring(vw.hands))D.line(H2,aV,top+(#aN>0 and 66 or 0),sw,"gold")
local s=ak(vw,i)
local hand=s.shown~=""and s.shown or TT().my_private(n,t)if(s.st=="p"or s.st=="a"or s.shown~="")and#hand==2 then
D.hand_bar(H2,nil,TK.chars(hand),sw,sh)if#vw.board>=3 then
local _,cat=G.best(hand..vw.board)if cat>=0 then H2.text_mid(OF.lang.t(G.NAMES[cat]),sw/2,base+154,"body","ink",255,"center")end
end
end
if t.state=="T"and t.turn==i and vw.step=="b"then
local bM=TT().selection(n)or{}
local most=(s.bet or 0)+(s.stack or 0)
local aZ=bM.raise or min(most,vw.cur+vw.minRaise)
local word=aZ>=most and OF.lang.fill("Z: all in @",tostring(most))or OF.lang.fill("Z: raise to @",tostring(aZ))D.line(H2,word,base-48,sw,"accent","accent")elseif vw.step=="w"then
local w=s.won or 0
local word=vw.fold and OF.lang.t("Everybody else folded")or OF.lang.t("Showdown")if w>0 then word=word.." - "..OF.lang.fill("@ coins to you",tostring(w+(s.bet or 0)))end
D.line(H2,word,base-48,sw,w>0 and"gold"or nil)elseif s.st=="o"then
D.line(H2,OF.lang.t("No coins left to stake today - watch a hand"),base-48,sw,nil)end
end
G.DEF={key="holdem",name="Star Hold'em",family="card",order=1,seats={2,6},purse="coins",thumb="holdem",venues={palace=true,mode=false},reach="dc",clock={turn=600},rulesets={{key="classic",name="Six hands",clock=600,sheet={"2-6 players, a standard deck. Blinds 1 and 2; the button moves a seat each hand.","Two cards each, yours alone. Then the flop (3), the turn and the river, a betting round each.","A turn: check or call (A), raise (Z, stick for the amount), fold (B).","A hand's stake is capped by your purse's room for today; all-ins split side pots.","The best five of your two and the five on the felt win; equal hands split the pot.","Six hands; the places go by the coins won. 20 s a turn - then a check or a fold.",}},{key="long",name="Twelve hands",clock=600,sheet={"The same table, twelve hands long.","Two cards each, yours alone; the flop, the turn and the river, four betting rounds.","A hand's stake is capped by your purse's room for today; all-ins split side pots.","The places go by the coins won over the twelve hands. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
