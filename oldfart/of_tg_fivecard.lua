OF=OF or{}
OF.tgfivecard=OF.tgfivecard or{}
local G=OF.tgfivecard
local function U()return OF.ttcore end
local TK=OF.tablekit
local function HE()return OF.tgholdem end
local floor,a4,min=math.floor,math.max,math.min
G.DEAL=60
G.SHOW=210
G.HANDS,G.QUICK_HANDS=6,5
G.RAISES=3
G.POINTS=100
G.QUICK_STAKE=2
G.MOST_SEATS=6
G.NAMES={[0]="High card","Pair","Two pair","Three of a kind","Straight","Flush","Full house","Four of a kind","Straight flush","Royal flush"}
function G.score(bi)
local sc,cat=HE().best(bi)if cat==8 and floor(sc/(13^4))%13==12 then return sc,9 end
return sc,cat
end
local function aF(a0)if#a0.deck==0 then
a0.deck=TK.shuffle(a0.muck,function(k)return a0.rng:int(0,k-1)end)a0.muck={}end
return table.remove(a0.deck)or""end
local function az(bF,i)return bF.st[i]=="p"or bF.st[i]=="a"end
local function av(bG,bH)
local c=0
for _,i in ipairs(bG.order)do if bH[bG.st[i]or"-"]then c=c+1 end end
return c
end
local function ah(a5,from,bI)
local at=0
for k,i in ipairs(a5.order)do if i==from then at=k end end
for step=1,#a5.order do
local i=a5.order[(at-1+step)%#a5.order+1]if bI[a5.st[i]or"-"]then return i end
end
return nil
end
local aG={p=true}
local aP={p=true,a=true}
local bJ={p=true,a=true,f=true,o=true}
local function a1(bs,i)if bs.points then return bs.bank[i]or 0 end
return U().room(bs,i,"coins")end
local function aH(aI,i,X)X=min(X,aI.stack[i]or 0)if X<=0 then return 0 end
if not aI.points and not U().take(aI,i,X,"coins")then return 0 end
aI.stack[i]=aI.stack[i]-X
aI.bet[i]=(aI.bet[i]or 0)+X
aI.contrib[i]=(aI.contrib[i]or 0)+X
if aI.stack[i]<=0 then aI.st[i]="a"end
return X
end
local function ax(J)
local al={}for _,i in ipairs(J.order)do
J.bet[i],J.shown[i],J.hands[i],J.won[i],J.drew[i]=0,"","",0,nil
if J.gone[i]then
J.st[i],J.stack[i]="-",0
elseif J.quick then
if J.paid[i]then
al[#al+1]=i
J.st[i],J.stack[i]="p",0
else
J.st[i],J.stack[i]="o",0
end
else
local room=a1(J,i)if room>=J.ante then
al[#al+1]=i
J.st[i],J.stack[i]="p",room
else
J.st[i],J.stack[i]="o",0
end
end
end
if#al<2 then return false end
J.contrib={}J.deck=TK.shuffle(TK.deck(1),function(k)return J.rng:int(0,k-1)end)J.muck={}if J.button==nil then
J.button=J.st[J.order[1]]=="p"and J.order[1]or ah(J,J.order[1],aG)else
J.button=ah(J,J.button,aG)end
if not J.quick then
for _,i in ipairs(al)do aH(J,i,J.ante)end
for _,i in ipairs(al)do J.bet[i]=0 end
end
for _=1,5 do
for _,i in ipairs(al)do J.hands[i]=J.hands[i]..aF(J)end
end
J.cur,J.raises,J.acted,J.round=0,0,{},1
J.hand=(J.hand or 0)+1
J.step,J.turn="deal",0
J.ev={"d",0,0}return true
end
local function aa(bK,bL)return ah(bK,bK.button,bL)end
local function ab(bt)bt.step="draw"bt.turn=aa(bt,aP)or 0
end
local function am(aC)for _,i in ipairs(aC.order)do aC.bet[i]=0 end
aC.cur,aC.raises,aC.acted=0,0,{}if av(aC,aG)<2 then
if aC.round==1 then return ab(aC)end
return G.showdown(aC)end
aC.step="bet"aC.turn=aa(aC,aG)or 0
end
local function aQ(a6)for _,i in ipairs(a6.order)do
if a6.st[i]=="p"and(not a6.acted[i]or(a6.bet[i]or 0)<a6.cur)then return false end
end
return true
end
local function bM(bu,i,aT)if aT<=0 then return end
if bu.points then
bu.stack[i]=(bu.stack[i]or 0)+aT
end
end
function G.showdown(N)
local live={}for _,i in ipairs(N.order)do if az(N,i)then live[i]=true end end
local aU,a7,ad={},{},0
for i in pairs(live)do
ad=ad+1
aU[i],a7[i]=G.score(N.hands[i])end
if N.quick then
for i in pairs(live)do
N.won[i]=a7[i]or 0
N.net[i]=(N.net[i]or 0)+N.won[i]N.shown[i]=N.hands[i]end
else
local ai,won,total={},{},0
for _,i in ipairs(N.order)do
ai[i]=N.contrib[i]or 0
total=total+ai[i]end
for _,a8 in ipairs(HE().pots(ai,live))do
local best,R=-2,{}for _,i in ipairs(a8.seats)do
local bw=ad>1 and aU[i]or 0
if bw>best then best,R=bw,{i}elseif bw==best then R[#R+1]=i end
end
if#R==0 then for i in pairs(live)do R[#R+1]=i end end
if#R>0 then
local each=floor(a8.amount/#R)
local rest=a8.amount-each*#R
local aj,ak,at={},{},0
for _,w in ipairs(R)do ak[w]=true end
for k,i in ipairs(N.order)do if i==N.button then at=k end end
for step=1,#N.order do
local i=N.order[(at-1+step)%#N.order+1]if ak[i]then
aj[#aj+1]=i
ak[i]=nil
end
end
for _,w in ipairs(R)do if ak[w]then aj[#aj+1]=w end end
for k,i in ipairs(aj)do won[i]=(won[i]or 0)+each+(k==1 and rest or 0)end
end
end
if N.points then
for i,v in pairs(won)do bM(N,i,v)end
elseif not U().pay_pot(N,won,total,"coins")then
won={}for i,v in pairs(ai)do if v>0 and not N.gone[i]then U().give(N,i,v,"coins")won[i]=v end end
end
for _,i in ipairs(N.order)do
local back,put=won[i]or 0,ai[i]or 0
N.won[i]=back-put
N.net[i]=(N.net[i]or 0)+back-put
if live[i]and ad>1 then N.shown[i]=N.hands[i]end
if N.points and(N.st[i]=="p"or N.st[i]=="a"or N.st[i]=="f")and not N.gone[i]then
N.bank[i]=N.stack[i]end
end
end
N.fold=(not N.quick)and ad<=1
N.step,N.turn="show",0
N.ev={"W",0,0}if N.hand>=N.hands_of then
G.end_game(N)else
N.roundOver,N.wait,N.round=true,G.SHOW,N.hand
end
end
function G.end_game(aM)if aM.quick then
local total=aM.left or 0
for _,v in pairs(aM.paid)do total=total+v end
if total>0 and not aM.points then
local most,best=-1,{}for _,i in ipairs(aM.order)do
if aM.paid[i]and not aM.gone[i]then
local p=aM.net[i]or 0
if p>most then most,best=p,{i}elseif p==most then best[#best+1]=i end
end
end
if#best>0 then
local aV,each={},floor(total/#best)for k,i in ipairs(best)do aV[i]=each+(k==1 and(total-each*#best)or 0)end
U().pay_pot(aM,aV,total,"coins")end
end
end
aM.over=true
end
local function aB(aJ,from)if av(aJ,aP)<=1 then return G.showdown(aJ)end
if aQ(aJ)then
if aJ.round==1 then return ab(aJ)end
return G.showdown(aJ)end
local bp=ah(aJ,from,aG)if bp==nil then
if aJ.round==1 then return ab(aJ)end
return G.showdown(aJ)end
aJ.turn=bp
end
local function ay(aW,from)
local a9=ah(aW,from,aP)if a9~=nil and aW.drew[a9]==nil then
aW.turn=a9
return
end
if aW.quick then return G.showdown(aW)end
aW.round=2
am(aW)end
function G.host_new(P,rs,order,bN)P.rng=bN
local v=U().venue_of(P.n)P.points=v~=nil and v.managed==true
P.quick=rs==2
P.hands_of=P.quick and G.QUICK_HANDS or G.HANDS
P.ante=P.points and 5 or 1
P.unit={P.points and 5 or 1,P.points and 10 or 2}P.st,P.stack,P.bet,P.contrib,P.shown,P.hands={},{},{},{},{},{}P.won,P.net,P.gone,P.acted,P.drew,P.bank,P.paid={},{},{},{},{},{},{}P.left=0
for _,i in ipairs(order)do
P.net[i]=0
P.bank[i]=G.POINTS
if P.quick then
if P.points then
P.paid[i]=0
elseif U().take(P,i,G.QUICK_STAKE,"coins")then
P.paid[i]=G.QUICK_STAKE
end
end
end
P.hand=0
if not ax(P)then
for i,bq in pairs(P.paid)do if bq>0 then U().give(P,i,bq,"coins")end end
P.paid={}P.over=true
return
end
if P.quick then ab(P)else am(P)end
P.ev=nil
end
function G.host_round(bx)if not ax(bx)then return G.end_game(bx)end
bx.resolve=G.DEAL
end
function G.host_resolve(bj)if bj.step=="deal"then
if bj.quick then ab(bj)else am(bj)end
end
end
local function split(hand,bits)
local out,kept={},{}for k=1,#hand do
local bO=string.sub(hand,k,k)if floor(bits/(2^(k-1)))%2==1 then out[#out+1]=bO else kept[#kept+1]=bO end
end
return out,kept
end
function G.may_draw(n,kept)if n<=3 then return true end
return n==4 and#kept==1 and TK.card(kept[1])==12
end
function G.host_ask(T,O,a_,x)if T.step=="draw"then
if a_~="draw"or T.turn~=O or not az(T,O)then return false,"turn"end
local out,kept=split(T.hands[O],floor(tonumber(x)or 0))if not G.may_draw(#out,kept)then return false,"draw"end
for _,bV in ipairs(out)do T.muck[#T.muck+1]=bV end
local hand=table.concat(kept)for _=1,#out do hand=hand..aF(T)end
T.hands[O]=hand
T.drew[O]=#out
if#out==4 then T.shown[O]=kept[1]end
T.ev={"r",O,#out}ay(T,O)return true
end
if T.step~="bet"or T.turn~=O or T.st[O]~="p"then return false,"turn"end
local ao=T.cur-(T.bet[O]or 0)
local bz=T.unit[T.round]or T.unit[1]if a_=="fold"then
T.st[O]="f"T.ev={"x",O,0}elseif a_=="call"then
if ao>0 then
aH(T,O,ao)T.ev={"k",O,ao}else
T.ev={"t",O,0}end
elseif a_=="raise"then
if T.raises>G.RAISES then return false,"cap"end
if(T.stack[O]or 0)<=ao then return false,"stack"end
aH(T,O,ao+bz)T.cur=a4(T.cur,T.bet[O])T.raises=T.raises+1
T.acted={}T.ev={"k",O,T.cur}else
return false,"act"end
T.acted[O]=true
aB(T,O)return true
end
function G.host_auto(ba,bb)if ba.turn~=bb then return nil end
if ba.step=="draw"then return"draw",0 end
if ba.step~="bet"then return nil end
if(ba.bet[bb]or 0)>=ba.cur then return"call"end
return"fold"end
function G.host_standin(aR,aX)if aR.turn~=aX then return nil end
local hand=aR.hands[aX]or""
local _,cat=G.score(hand)if aR.step=="draw"then
if cat>=4 then return"draw",0 end
local counts={}for k=1,#hand do
local r=TK.card(string.sub(hand,k,k))counts[r]=(counts[r]or 0)+1
end
local bits,n=0,0
for k=1,#hand do
local r=TK.card(string.sub(hand,k,k))if counts[r]==1 and n<3 then
bits=bits+2^(k-1)n=n+1
end
end
return"draw",floor(bits)end
if aR.step~="bet"then return nil end
local bd=aR.cur-(aR.bet[aX]or 0)if cat>=2 and aR.raises<=G.RAISES and aR.rng:int(0,1)==0 then return"raise"end
if bd==0 or cat>=1 or aR.rng:int(0,2)==0 then return"call"end
return"fold"end
function G.host_leave(aq,ag)aq.gone[ag]=true
local bk=az(aq,ag)if aq.st[ag]~=nil and aq.st[ag]~="o"then aq.st[ag]="f"end
if not bk or aq.step=="show"or aq.step=="deal"then return end
if av(aq,aP)<=1 then return G.showdown(aq)end
if aq.turn==ag then
if aq.step=="bet"then
aq.acted[ag]=true
return aB(aq,ag)elseif aq.step=="draw"then
aq.drew[ag]=0
return ay(aq,ag)end
end
end
function G.result(bl)
local rows={}for _,i in ipairs(bl.order)do
local score=bl.net[i]or 0
if bl.quick and not bl.paid[i]then score=-99 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bA,bf)if bA.hands==nil or bA.gone[bf]then return nil end
return bA.hands[bf]end
local bB={deal="d",bet="b",draw="r",show="w"}
function G.public(gs)
local aS,aN={},0
for _,v in pairs(gs.contrib or{})do aN=aN+v end
if gs.quick then
aN=gs.left or 0
for _,v in pairs(gs.paid or{})do aN=aN+v end
end
for i=1,G.MOST_SEATS do
local st=gs.st[i]if st==nil then
aS[i]=""else
aS[i]=table.concat({st,tostring(gs.stack[i]or 0),tostring(gs.bet[i]or 0),gs.shown[i]or"",tostring(gs.won[i]or 0),tostring(gs.net[i]or 0),gs.drew[i]~=nil and tostring(gs.drew[i])or"-"},":")end
end
return table.concat({"F"..(bB[gs.step]or"-"),tostring(gs.button or 0),tostring(gs.round or 1),tostring(gs.cur or 0).."."..tostring(gs.raises or 0),tostring(gs.hand or 0).."."..tostring(gs.hands_of or 6),table.concat(aS,","),tostring(aN),(gs.fold and"f"or"")..(gs.quick and"q"or"")..(gs.points and"p"or"")},"|")end
function G.read(bP)
local f={}for part in string.gmatch((bP or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<8 or string.sub(f[1],1,1)~="F"then return nil end
local aD={step=string.sub(f[1],2,2),button=tonumber(f[2])or 0,round=tonumber(f[3])or 1,seat={},pot=tonumber(f[7])or 0}aD.fold=string.find(f[8],"f",1,true)~=nil
aD.quick=string.find(f[8],"q",1,true)~=nil
aD.points=string.find(f[8],"p",1,true)~=nil
local bQ,bg=string.match(f[4],"^(%d+)%.(%d+)$")aD.cur,aD.raises=tonumber(bQ)or 0,tonumber(bg)or 0
local h,hs=string.match(f[5],"^(%d+)%.(%d+)$")aD.hand,aD.hands=tonumber(h)or 0,tonumber(hs)or 6
local k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local bR,bn,bS,bo,won,bT,bC=string.match(entry,"^(.):(%-?%d+):(%-?%d+):(%a*):(%-?%d+):(%-?%d+):([%d%-])$")if bR~=nil then
aD.seat[k]={st=bR,stack=tonumber(bn),bet=tonumber(bS),shown=bo,won=tonumber(won),net=tonumber(bT),drew=tonumber(bC)}end
end
local aY=0
for _,s in pairs(aD.seat)do aY=aY+(s.bet or 0)end
aD.potIn=a4(0,aD.pot-aY)return aD
end
local function aA(bW,i)return bW.seat[i]or{st="-",stack=0,bet=0,shown="",won=0,net=0}end
function G.seat_word(t,i)
local a2=t.vw
local s=a2 and a2.seat[i]or nil
if s==nil then return nil end
if s.st=="o"then return a2.points and OF.lang.t("out of points")or OF.lang.t("no coins today")end
if s.st=="f"then return OF.lang.t("folded")end
if a2.step=="w"then
if a2.quick then return OF.lang.fill("+@ - @ points",tostring(s.won or 0),tostring(s.net or 0))end
local w=s.won or 0
if w>0 then return OF.lang.fill("won @",tostring(w))end
return w<0 and OF.lang.fill("lost @",tostring(-w))or""end
local aK=""if s.drew~=nil then aK=s.drew==0 and OF.lang.t("stands pat")or OF.lang.fill("drew @",tostring(s.drew))end
if a2.quick then return aK~=""and aK or OF.lang.fill("@ points",tostring(s.net or 0))end
local aE=s.st=="a"and OF.lang.t("all in")or OF.lang.fill("@ left",tostring(s.stack))if(s.bet or 0)>0 then aE=OF.lang.fill("bet @ - ",tostring(s.bet))..aE end
return aK~=""and(aK.." - "..aE)or aE
end
function G.status(n,t,i)
local a3=t.vw
if not a3 then return nil end
if t.state=="E"or t.state=="G"then
if a3.step=="w"then return a3.fold and OF.lang.t("Everybody else folded")or OF.lang.t("Showdown"),"gold"end
return nil
end
if t.state~="T"or t.turn~=i then return nil end
if a3.step=="r"then return OF.lang.t("Your draw - mark the cards to throw away"),"good"end
local need=a3.cur-(aA(a3,i).bet or 0)if need>0 then return OF.lang.fill("Your turn - @ to call",tostring(need)),"good"end
return OF.lang.t("Your turn - check or bet"),"good"end
function G.hints(t,i)
local aZ=t.vw
if not aZ or t.turn~=i then return{}end
if aZ.step=="r"then
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Throw away")},{"Z",OF.lang.t("Draw")}}end
if aZ.step~="b"then return{}end
local s=aA(aZ,i)
local need=aZ.cur-(s.bet or 0)
local out={{"A",need>0 and OF.lang.fill("Call @",tostring(min(need,s.stack or 0)))or OF.lang.t("Check")}}if aZ.raises<=G.RAISES and(s.stack or 0)>need then
out[#out+1]={"Z",aZ.cur>0 and OF.lang.t("Raise")or OF.lang.t("Bet")}end
out[#out+1]={"B",OF.lang.t("Fold")}return out
end
function G.input(n,t,i,c,dx,dy,ae)
local bD=t.vw
if not bD or t.state~="T"or t.turn~=i then
ae.picked={}return
end
ae.picked=ae.picked or{}if bD.step=="r"then
local hand=U().my_private(n,t)if#hand==0 then return end
ae.cur=a4(1,min(#hand,ae.cur or 1))if dx~=0 then ae.cur=(ae.cur-1+dx)%#hand+1 end
if U().pressed(c,A_BUTTON or 0x8000)then
local count=0
for _,v in pairs(ae.picked)do if v then count=count+1 end end
if ae.picked[ae.cur]then ae.picked[ae.cur]=nil elseif count<4 then ae.picked[ae.cur]=true end
elseif U().pressed(c,Z_TRIG or 0x2000)then
local bits=0
for k,v in pairs(ae.picked)do if v then bits=bits+2^(k-1)end end
U().move(n,t,"draw",floor(bits))ae.picked={}end
return
end
if bD.step~="b"then return end
if U().pressed(c,A_BUTTON or 0x8000)then U().move(n,t,"call")elseif U().pressed(c,B_BUTTON or 0x4000)then U().move(n,t,"fold")elseif U().pressed(c,Z_TRIG or 0x2000)then U().move(n,t,"raise")end
end
function G.props(n,t,D,now)
local aL=t.vw
if not aL then return end
local c=U().spot(n)
local d=U().dealer_spot(n)or c
local bE={x=d.x,y=c.y+D.TABLE_TOP+30,z=d.z}
local sx,sy,sz=D.toward(n,-1,30,-46,0.4)D.pile(n,"stock",20,sx,sy,sz,c.yaw,nil)
local mine=U().seat_of(t,U().my_global())
local bX=D.radius(n)for i=1,t.n do
local s=aL.seat[i]if s~=nil and t.seats[i]~=nil and(s.st=="p"or s.st=="a"or(#(s.shown or"")==5))then
local sp=U().seat_spot(n,i)
local ap=s.shown or""if#ap<5 and i==mine then ap=U().my_private(n,t)end
local tag=(aL.round>=2 or aL.step=="w")and"b"or"a"for k=1,5 do
local x,y,z=D.toward(n,i,bX-62,(k-3)*11,0.6+(k-1)*TK.CARD_STEP)
local ch=#ap>=k and string.sub(ap,k,k)or nil
if#ap==1 then ch=k==1 and ap or nil end
D.dealt(n,"h"..i..tag..k,ch,x,y,z,sp.yaw,bE,k>1 and TK.FAN_ROLL or 0,ch~=nil)end
end
if s~=nil and(s.bet or 0)>0 then
local x,y,z=D.toward(n,i,bX-96,0,0.2)D.stakes(n,"bet"..i,s.bet,x,y,z,not aL.points)end
if i==aL.button and t.seats[i]~=nil and not aL.quick then
local x,y,z=D.toward(n,i,bX-70,36,0.3)D.put(n,"button","of_ct_button_geo",x,y,z,D.MODEL_K,0)end
end
local br=aL.quick and aL.pot or(aL.potIn or 0)if br>0 then
local x,y,z=D.toward(n,-1,-30,0,0.2)D.stakes(n,"pot",br,x,y,z,not aL.points)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="d"then D.play(n,"shuffle")elseif e.kind=="r"or e.kind=="x"then D.play(n,"card")elseif e.kind=="k"then D.play(n,"chips")elseif e.kind=="t"then D.play(n,"knock")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.won or 0)>0 and not t.vw.quick then D.react_seat(t,i,true)any=true
elseif(s.won or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local bU=t.vw
if not bU or bU.step~="w"then return nil end
local c,s=U().spot(n),U().seat_spot(n,i)return"show",c.x+(s.x-c.x)*0.5,c.y+260,c.z+(s.z-c.z)*0.5,c.x,c.y+D.TABLE_TOP,c.z
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)
local aw
if vw.quick then
aw=OF.lang.fill("Quick - hand @ of @",tostring(vw.hand),tostring(vw.hands))if vw.pot>0 then aw=aw.."  -  "..OF.lang.fill("pot @ coins",tostring(vw.pot))end
else
aw=OF.lang.fill(vw.points and"Pot @ points"or"Pot @ coins",tostring(vw.pot)).."  -  "..OF.lang.fill("hand @ of @",tostring(vw.hand),tostring(vw.hands))if vw.step=="b"then aw=aw.."  -  "..(vw.round==1 and OF.lang.t("before the draw")or OF.lang.t("after the draw"))end
end
D.line(H2,aw,top,sw,"gold")if vw.step=="w"then
local list={}for k=1,t.n do
local s=vw.seat[k]if s~=nil and#(s.shown or"")==5 and t.seats[k]~=nil then list[#list+1]={k=k,s=s}end
end
local y=top+56
for _,row in ipairs(list)do
local _,cat=G.score(row.s.shown)D.hud_cards(H2,TK.chars(row.s.shown),sw/2,y,26,3,255)H2.text_mid(U().name_of(t.seats[row.k]).." - "..OF.lang.t(G.NAMES[cat]or""),sw/2+110,y+18,"body",(row.s.won or 0)>0 and"accent"or"ink",255,"left")y=y+46
end
end
local s=aA(vw,i)
local hand=U().my_private(n,t)
local base=D.hand_base(H2,sh)
local bh=U().selection(n)or{}if(s.st=="p"or s.st=="a"or#(s.shown or"")==5)and#hand==5 then
local aO=vw.step=="r"and t.turn==i and t.state=="T"D.hand_bar(H2,nil,TK.chars(hand),sw,sh,aO and bh.cur or nil,aO and bh.picked or nil)
local _,cat=G.score(hand)H2.text_mid(OF.lang.t(G.NAMES[cat]or""),sw/2,base+154,"body","ink",255,"center")end
if t.state=="T"and t.turn==i and vw.step=="r"then
local count=0
for _,v in pairs(bh.picked or{})do if v then count=count+1 end end
D.line(H2,count==0 and OF.lang.t("Z: stand pat")or OF.lang.fill("Z: throw @ away and draw",tostring(count)),base-48,sw,"accent","accent")elseif vw.step=="w"and not vw.quick then
local w=s.won or 0
local word=vw.fold and OF.lang.t("Everybody else folded")or OF.lang.t("Showdown")if w>0 then word=word.." - "..OF.lang.fill(vw.points and"@ points to you"or"@ coins to you",tostring(w+(s.bet or 0)))end
D.line(H2,word,base-48,sw,w>0 and"gold"or nil)elseif vw.quick and vw.step=="w"then
D.line(H2,OF.lang.fill("+@ this hand - @ points",tostring(s.won or 0),tostring(s.net or 0)),base-48,sw,"gold")elseif s.st=="o"then
D.line(H2,vw.points and OF.lang.t("Out of points - watch the rest")or OF.lang.t("No coins left to stake today - watch a hand"),base-48,sw,nil)end
end
G.DEF={key="fivecard",name="Five Card Showdown",family="card",order=5,seats={2,6},purse="coins",thumb="showdown",blurb="five cards, one draw - the best hand of five takes the pot",venues={palace=true,mode=true},reach="dc",clock={turn=600},rulesets={{key="classic",name="Draw",clock=600,sheet={"2-6 players, a standard deck. An ante, then five cards each - yours alone.","Bet (A check/call, Z bet/raise, B fold): fixed steps, a bet and three raises at most.","The draw: mark 0-3 cards (A) and draw new ones (Z); 4 if you keep an ace and show it.","A second round of betting, then the showdown. Royal flush > straight flush > four >","full house > flush > straight > three > two pair > pair > high card. Equal hands split.","Palace: coins from your purse, capped for the day. Table Top: 100 points each.","Six hands; the most won places first. 20 s a turn - then a check or a fold.",}},{key="quick",name="Quick",clock=600,sheet={"2-6 players. No betting: five cards each, one draw (0-3, or 4 keeping an ace).","Every hand scores its rank: royal flush 9, straight flush 8, four 7, full house 6,","flush 5, straight 4, three 3, two pair 2, a pair 1, high card 0.","Five hands; the most points win, equal totals share. At the palace: 2 coins in, top takes them.","20 s a turn - then you keep every card.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
