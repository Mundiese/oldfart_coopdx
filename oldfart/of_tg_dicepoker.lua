OF=OF or{}
OF.tgdicepoker=OF.tgdicepoker or{}
local G=OF.tgdicepoker
local function TT()return OF.ttcore end
local function J()return OF.tgdice end
local floor,aY,min=math.floor,math.max,math.min
G.MOST_SEATS=6
G.SHOW=150
G.NAMES={[0]="Nothing","A pair","Two pairs","Three of a kind","A straight","A full house","Four of a kind","Five of a kind"}
function G.rank(aK)
local c={0,0,0,0,0,0}
local total=0
for _,v in ipairs(aK)do
c[v]=(c[v]or 0)+1
total=total+v
end
local aj,ak,three,pairs=nil,nil,nil,{}for v=6,1,-1 do
if c[v]==5 then aj=v
elseif c[v]==4 then ak=v
elseif c[v]==3 then three=v
elseif c[v]==2 then pairs[#pairs+1]=v end
end
local cat,d1,d2=0,0,0
if aj then cat,d1=7,aj
elseif ak then cat,d1=6,ak
elseif three and#pairs==1 then cat,d1,d2=5,three,pairs[1]elseif three then cat,d1=3,three
elseif#pairs==2 then cat,d1,d2=2,pairs[1],pairs[2]elseif#pairs==1 then cat,d1=1,pairs[1]else
local ab=true
for v=2,5 do if c[v]~=1 then ab=false end end
if ab then cat=4 end
end
local rest=total
if cat==7 then rest=0
elseif cat==6 then rest=total-4*d1
elseif cat==5 then rest=0
elseif cat==4 then rest=0
elseif cat==3 then rest=total-3*d1
elseif cat==2 then rest=total-2*d1-2*d2
elseif cat==1 then rest=total-2*d1 end
return cat,cat*100000+d1*10000+d2*1000+rest
end
function G.name_of(al)if al==nil or(al[1]or 0)<1 then return nil end
local cat=G.rank(al)return G.NAMES[cat]end
local function N(aL)aL.dice,aL.mask,aL.rolls={0,0,0,0,0},0,0
end
local function R(ah)
local count=#ah.order
for k=1,count do
local s=ah.order[(ah.first+ah.at+k-2)%count+1]if s~=nil and not ah.gone[s]and not ah.done[s]then
ah.at=ah.at+k
return s
end
end
return nil
end
local function T(gs)gs.done,gs.faces,gs.worth,gs.won={},{},{},{}gs.at=0
gs.first=(gs.round-1)%#gs.order+1
N(gs)gs.turn=R(gs)or gs.order[1]end
local function aa(O)
local best=nil
for _,s in ipairs(O.order)do
if O.worth[s]~=nil and not O.gone[s]and(best==nil or O.worth[s]>best)then best=O.worth[s]end
end
local first=0
for _,s in ipairs(O.order)do
if best~=nil and O.worth[s]==best and not O.gone[s]then
O.pts[s]=(O.pts[s]or 0)+1
O.won[s]=true
if first==0 then first=s end
end
end
O.turn=0
O.ev={"W",first,best~=nil and floor(best/100000)or 0}if O.round>=O.rounds then
O.over=true
else
O.roundOver,O.wait=true,G.SHOW
end
end
local function stand(X,ad)X.done[ad]=true
X.faces[ad]={X.dice[1],X.dice[2],X.dice[3],X.dice[4],X.dice[5]}
local _,worth=G.rank(X.faces[ad])X.worth[ad]=worth
local aF=R(X)N(X)if aF==nil then return aa(X)end
X.turn=aF
end
function G.host_new(am,rs,order,aR)am.rng=aR
am.rounds=rs==2 and 3 or 5
am.round=1
am.pts,am.gone={},{}for _,s in ipairs(order)do am.pts[s]=0 end
T(am)end
function G.host_round(aM)aM.round=aM.round+1
T(aM)end
function G.host_resolve(aD)if aD.rolls>=J().ROLLS and aD.turn~=0 then stand(aD,aD.turn)end
end
function G.host_ask(P,ae,aG,x)if P.over or ae~=P.turn then return false,"turn"end
if aG=="r"then
if P.rolls>=J().ROLLS then return false,"throws"end
local ao=P.rolls==0 and 0 or J().clean(x)if ao==31 then return false,"held"end
J().roll(P.rng,P.dice,ao)P.mask=ao
P.rolls=P.rolls+1
P.serial=(P.serial or 0)+1
P.ev={"r",ae,P.rolls}P.resolve=J().ROLL
return true
end
if aG=="s"then
if P.rolls<1 then return false,"throw"end
stand(P,ae)P.ev=P.ev or{"k",ae,0}return true
end
return false,"act"end
function G.host_auto(aS,aN)if aN~=aS.turn then return nil end
if aS.rolls==0 then return"r",0 end
return"s"end
function G.host_standin(ax,aO)if aO~=ax.turn then return nil end
if ax.rolls==0 then return"r",0 end
local cat=G.rank(ax.dice)if cat>=4 or ax.rolls>=J().ROLLS then return"s"end
local c=J().counts(ax.dice)
local keep,most=6,0
for v=6,1,-1 do if c[v]>most then keep,most=v,c[v]end end
local ap=0
if most>=2 then
for k=1,J().COUNT do if ax.dice[k]==keep then ap=J().with(ap,k,true)end end
end
return"r",ap
end
function G.host_leave(aq,az)aq.gone[az]=true
if aq.turn==az and not aq.over then
local aH=R(aq)N(aq)if aH==nil then aa(aq)else aq.turn=aH end
end
end
function G.result(aT)
local rows={}for _,s in ipairs(aT.order)do rows[#rows+1]={seat=s,score=aT.pts[s]or 0}end
return rows
end
function G.public(U)
local ag={}
local ai={}for _,s in ipairs(U.order)do ai[s]=true end
for i=1,G.MOST_SEATS do
if not ai[i]then
ag[i]=""else
local aX=U.gone[i]and"x"or(U.turn==i and"p"or(U.done[i]and"d"or"w"))ag[i]=table.concat({aX,U.faces[i]~=nil and J().str(U.faces[i])or"-",tostring(U.pts[i]or 0),U.won[i]and"1"or"0"},":")end
end
return table.concat({"P"..U.round.."."..U.rounds,tostring(U.turn or 0),tostring(U.rolls),J().str(U.dice),tostring(U.mask),table.concat(ag,","),tostring(U.serial or 0)},"|")end
function G.read(aU)
local f={}for part in string.gmatch((aU or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="P"then return nil end
local r1,r2=string.match(f[1],"^P(%d+)%.(%d+)$")
local aA=J().parse(f[4])if r1==nil or aA==nil then return nil end
local aE={round=tonumber(r1),rounds=tonumber(r2),roller=tonumber(f[2])or 0,rolls=tonumber(f[3])or 0,dice=aA,mask=J().clean(f[5]),seat={},serial=tonumber(f[7])or 0}
local k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local st,av,aV,won=string.match(entry,"^(.):([%d%-]+):(%d+):([01])$")if st~=nil then
aE.seat[k]={st=st,dice=av~="-"and J().parse(av)or nil,pts=tonumber(aV),won=won=="1"}end
end
aE.key=aE.serial
return aE
end
function G.seat_word(t,i)
local aW=t.vw
local s=aW and aW.seat[i]or nil
if s==nil then return nil end
if s.st=="x"then return OF.lang.t("left")end
local aI=OF.lang.fill(s.pts==1 and"@ point"or"@ points",tostring(s.pts))if s.dice~=nil then
return OF.lang.fill("@ - @",OF.lang.t(G.name_of(s.dice)),aI)end
return aI
end
function G.status(n,t,i)
local aB=t.vw
if not aB or t.state~="T"then return nil end
if aB.roller==i then
if aB.rolls==0 then return OF.lang.t("Your hand - throw the dice"),"good"end
return OF.lang.fill("Throw @ of 3 - hold, throw again or stand",tostring(aB.rolls+1)),"good"end
local g=t.seats[aB.roller]if g==nil then return nil end
return OF.lang.fill("@ throws for the round",TT().name_of(g)),"ink"end
function G.hints(t,i)
local aP=t.vw
if not aP or aP.roller~=i or t.state~="T"then return{}end
if aP.rolls==0 then return{{"A",OF.lang.t("Throw")}}end
return{{"Stick",OF.lang.t("Die")},{"A",OF.lang.t("Hold")},{"Z",OF.lang.t("Throw the rest")},{"Y",OF.lang.t("Stand")}}end
function G.input(n,t,i,c,dx,dy,aJ)
local ay=t.vw
if not ay or t.state~="T"or ay.roller~=i then return end
J().sel_for(aJ,ay.key,ay.mask)if J().input(n,t,c,dx,aJ,ay)then return end
if ay.rolls>0 and TT().pressed(c,Y_BUTTON or 0x0080)then TT().move(n,t,"s")end
end
function G.props(n,t,D,now)
local aQ=t.vw
if not aQ then return end
J().props(n,t,D,aQ,now)for i=1,G.MOST_SEATS do
local s=aQ.seat[i]if s~=nil and s.dice~=nil and t.seats[i]~=nil then J().seat_dice(n,D,i,"hand"..i,s.dice)end
end
end
function G.camera(n,t,i,D)if not t.vw then return nil end
return J().camera(n,t,i,D,"dicepoker")end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="r"then D.play(n,"dice")elseif e.kind=="W"and t.vw then
for i,s in pairs(t.vw.seat)do if s.won then D.react_seat(t,i,true)end end
D.play(n,"win")end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=floor(sh-H2.MARGIN-150)D.line(H2,OF.lang.fill("Round @ of @",tostring(vw.round),tostring(vw.rounds)),floor(sh*0.11),sw,nil)if vw.roller>0 and vw.rolls>0 then
local aC,cursor=vw.mask,nil
if vw.roller==i and t.state=="T"then
local aw=TT().selection(n)if aw~=nil and aw.diceKey==vw.key then aC,cursor=aw.mask or 0,aw.k end
end
local w=5*44+4*15+40
H2.plate(floor((sw-w)/2),base-8,w,62,{})J().hud_row(H2,sw/2,base+2,44,vw.dice,aC,cursor,255)
local name=G.name_of(vw.dice)if name~=nil then D.line(H2,OF.lang.t(name),base-46,sw,"gold")end
end
if t.state=="E"then
local best=nil
for _,s in pairs(vw.seat)do if s.won then best=s end end
if best~=nil and best.dice~=nil then
D.line(H2,OF.lang.fill("Round won with @",OF.lang.t(G.name_of(best.dice))),base-46,sw,"gold")end
end
end
G.DEF={key="dicepoker",name="Dice Poker",family="dice",seats={2,6},thumb="dicepoker",blurb="five dice, three throws - hold the best and beat the table's hand",venues={palace=true,mode=true},order=10,clock={turn=450},rulesets={{key="classic",name="Classic - five rounds",clock=450,sheet={"2 to 6 players, five dice, up to three throws a hand.","Throw all five (A), then hold any (A) and throw the rest (Z); Y stands.","Five of a kind > four > full house > straight > three > two pairs > a pair.","1-5 and 2-6 are equal straights. Equal hands: the deciding faces, then the rest.","A round is one hand each; the best hand scores a point (a shared best: each).","Five rounds; the most points win. 15 s a decision.",}},{key="quick",name="Quick - three rounds",clock=450,sheet={"2 to 6 players, five dice, up to three throws a hand.","Throw all five (A), then hold any (A) and throw the rest (Z); Y stands.","Five of a kind > four > full house > straight > three > two pairs > a pair.","The best hand of a round scores a point; three rounds, the most points win.","15 s a decision.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
