OF=OF or{}
OF.tgbluffcall=OF.tgbluffcall or{}
local G=OF.tgbluffcall
local function U()return OF.ttcore end
local TK=OF.tablekit
local floor,aN,min=math.floor,math.max,math.min
G.STAKE=2
G.CALL=120
G.TURNED=120
G.MOST=4
G.ORDER={12,0,1,2,3,4,5,6,7,8,9,10,11}G.RANK_WORDS={[0]="twos","threes","fours","fives","sixes","sevens","eights","nines","tens","jacks","queens","kings","aces"}G.MOST_SEATS=6
local function sorted(s)
local aJ=TK.chars(s)table.sort(aJ,function(a,b)
local ra,sa=TK.card(a)
local rb,sb=TK.card(b)if ra~=rb then return ra<rb end
return sa<sb
end)return table.concat(aJ)end
local function J(a2,i)return a2.hand[i]~=nil and not a2.gone[i]and not a2.out[i]end
local function am(bb)
local c=0
for _,i in ipairs(bb.order)do if J(bb,i)then c=c+1 end end
return c
end
local function N(aO,from)
local at=0
for k,i in ipairs(aO.order)do if i==from then at=k end end
for step=1,#aO.order do
local i=aO.order[(at-1+step)%#aO.order+1]if J(aO,i)then return i end
end
return nil
end
local function ai(bf)return G.ORDER[(bf.rankAt or 0)%13+1]end
local function ad(aF,i)aF.step,aF.turn,aF.simul,aF.clock="lay",i or 0,false,nil
aF.claim,aF.turned,aF.verdict=nil,"",nil
end
local function aP(ay,ag)
local total=ay.left
for _,v in pairs(ay.contrib)do total=total+v end
if ag~=nil and total>0 then U().pay_pot(ay,{[ag]=total},total,"coins")end
ay.winner=ag
ay.turn,ay.simul=0,false
ay.ev={"W",ag or 0,aN(0,total-(ay.contrib[ag or 0]or 0))}ay.over=true
end
function G.host_new(gs,rs,order,a_)gs.rng=a_
gs.nextOnly=rs==2
gs.hand,gs.contrib,gs.gone,gs.out={},{},{},{}gs.left,gs.pile,gs.rankAt=0,{},0
local aa={}for _,i in ipairs(order)do
if U().take(gs,i,G.STAKE,"coins")then
gs.contrib[i]=G.STAKE
gs.hand[i]=""aa[#aa+1]=i
else
gs.out[i]=true
end
end
if#aa<2 then
for i,v in pairs(gs.contrib)do U().give(gs,i,v,"coins")end
gs.contrib={}gs.over=true
return
end
local a3=TK.shuffle(TK.deck(1),function(k)return a_:int(0,k-1)end)for k,bg in ipairs(a3)do
local i=aa[(k-1)%#aa+1]gs.hand[i]=gs.hand[i]..bg
end
for _,i in ipairs(aa)do gs.hand[i]=sorted(gs.hand[i])end
ad(gs,J(gs,order[1])and order[1]or N(gs,order[1]))end
local function aB(aL,al)if aL.hand[al]~=nil and not aL.gone[al]then
aL.hand[al]=sorted(aL.hand[al]..table.concat(aL.pile))end
aL.pile={}end
local function av(aQ,aX)aQ.step,aQ.turn,aQ.simul,aQ.clock="answer",N(aQ,aX)or 0,false,nil
end
local function ab(aC)
local i=aC.claim.seat
aC.rankAt=aC.rankAt+1
if J(aC,i)and#aC.hand[i]==0 then return aP(aC,i)end
ad(aC,N(aC,i))end
local function called(aw,ao)
local cl=aw.claim
local az=false
for k=1,#cl.cards do
if TK.card(string.sub(cl.cards,k,k))~=cl.rank then az=true end
end
aB(aw,az and cl.seat or ao)aw.turned=cl.cards
aw.verdict={caller=ao,liar=az}aw.step,aw.turn,aw.simul,aw.clock="turned",0,false,nil
aw.resolve=G.TURNED
aw.ev={"v",ao,az and 1 or 0}end
function G.host_resolve(ax)if ax.step~="turned"then return end
local aY,v=ax.claim,ax.verdict
ax.rankAt=ax.rankAt+1
if v~=nil and not v.liar and J(ax,aY.seat)and#ax.hand[aY.seat]==0 then return aP(ax,aY.seat)end
ad(ax,N(ax,aY.seat))end
function G.host_ask(P,O,aD,x)if aD=="let"and O==0 then
if P.step~="call"then return false,"phase"end
ab(P)return true
end
if aD=="lay"then
if P.step~="lay"or P.turn~=O or not J(P,O)then return false,"turn"end
local bits=floor(tonumber(x)or 0)
local hand=P.hand[O]
local aj,kept={},{}for k=1,#hand do
local ch=string.sub(hand,k,k)if k<=24 and floor(bits/(2^(k-1)))%2==1 then aj[#aj+1]=ch else kept[#kept+1]=ch end
end
if#aj<1 or#aj>G.MOST then return false,"cards"end
P.hand[O]=table.concat(kept)for _,bh in ipairs(aj)do P.pile[#P.pile+1]=bh end
P.claim={seat=O,cards=table.concat(aj),rank=ai(P)}P.ev={"l",O,#aj}if P.nextOnly then
av(P,O)return true
end
P.step,P.turn,P.simul,P.clock="call",0,true,G.CALL
return true
end
if P.step=="answer"then
if P.turn~=O or P.claim==nil or not J(P,O)then return false,"turn"end
if aD=="bluff"then
called(P,O)return true
elseif aD=="let"then
P.ev={"s",O,0}ab(P)return true
end
return false,"act"end
if aD=="bluff"then
if P.step~="call"or P.claim==nil or P.claim.seat==O or not J(P,O)then
return false,"call"end
called(P,O)return true
end
return false,"act"end
function G.host_auto(aR,aG)if aG==0 then return aR.step=="call"and"let"or nil end
if aR.step=="lay"and aR.turn==aG then return"lay",1 end
if aR.step=="answer"and aR.turn==aG then return"let"end
return nil
end
function G.host_standin(ap,aA)if ap.step=="lay"and ap.turn==aA then
local a4=ai(ap)
local hand=ap.hand[aA]or""
local bits,aK=0,0
for k=1,min(#hand,24)do
if TK.card(string.sub(hand,k,k))==a4 and aK<G.MOST then
bits=bits+2^(k-1)aK=aK+1
end
end
if aK==0 then bits=1 end
return"lay",floor(bits)end
if ap.step=="call"and ap.claim~=nil and ap.claim.seat~=aA and ap.rng:int(0,4)==0 then return"bluff"end
if ap.step=="answer"and ap.turn==aA then return ap.rng:int(0,3)==0 and"bluff"or"let"end
return nil
end
function G.host_leave(R,ae)if R.contrib[ae]~=nil then
R.left=R.left+R.contrib[ae]R.contrib[ae]=nil
end
for k=1,#(R.hand[ae]or"")do R.pile[#R.pile+1]=string.sub(R.hand[ae],k,k)end
R.gone[ae]=true
if R.over then return end
if am(R)==1 then
for _,i in ipairs(R.order)do if J(R,i)then return aP(R,i)end end
return
end
if(R.step=="lay"and R.turn==ae)or(R.claim~=nil and R.claim.seat==ae and(R.step=="call"or R.step=="answer"))then
R.rankAt=R.rankAt+1
ad(R,N(R,ae))elseif R.step=="answer"and R.turn==ae then
ab(R)end
end
function G.result(aS)
local rows={}for _,i in ipairs(aS.order)do
local score=-#(aS.hand[i]or"")if aS.gone[i]or aS.out[i]then score=-99 end
if i==aS.winner then score=1 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(a5,aT)if a5.hand==nil or a5.gone[aT]then return nil end
return a5.hand[aT]end
local a6={lay="l",call="c",turned="t",answer="a"}
function G.public(ak)
local counts={}for i=1,G.MOST_SEATS do
if ak.hand[i]~=nil and not ak.gone[i]then counts[i]=tostring(#ak.hand[i])elseif ak.out[i]then counts[i]="o"else counts[i]=""end
end
local aU=ak.left or 0
for _,v in pairs(ak.contrib or{})do aU=aU+v end
local a7=ak.claim
local v=ak.verdict
return table.concat({"B"..tostring(#ak.pile),tostring(ai(ak)),a6[ak.step]or"-",a7~=nil and(tostring(a7.seat).."."..tostring(#a7.cards))or"",ak.turned or"",tostring(aU),table.concat(counts,","),tostring(ak.winner or 0),v~=nil and(tostring(v.caller).."."..(v.liar and"1"or"0"))or""},"|")end
function G.read(bd)
local f={}for part in string.gmatch((bd or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<9 or string.sub(f[1],1,1)~="B"then return nil end
local aH={pile=tonumber(string.sub(f[1],2))or 0,rank=tonumber(f[2])or 12,step=f[3],turned=f[5],pot=tonumber(f[6])or 0,count={},out={},winner=tonumber(f[8])or 0}
local cs,cc=string.match(f[4],"^(%d+)%.(%d+)$")aH.claimSeat,aH.claimCount=tonumber(cs),tonumber(cc)or 0
local aV,a8=string.match(f[9],"^(%d+)%.(%d)$")aH.caller,aH.liar=tonumber(aV),a8=="1"
local k=0
for c in string.gmatch(f[7]..",","([^,]*),")do
k=k+1
if c=="o"then aH.out[k]=true else aH.count[k]=tonumber(c)end
end
return aH
end
function G.seat_word(t,i)
local aZ=t.vw
if not aZ then return nil end
if aZ.out[i]then return OF.lang.t("no coins today")end
local c=aZ.count[i]if c==nil then return nil end
if aZ.winner==i then return OF.lang.t("out of cards")end
return OF.lang.fill("@ cards",tostring(c))end
local function ah(t,a9)return OF.lang.fill("@ says: @",U().name_of(t.seats[a9.claimSeat]),
OF.lang.fill("@ "..G.RANK_WORDS[a9.rank],tostring(a9.claimCount)))end
function G.status(n,t,i)
local aq=t.vw
if not aq or t.state=="G"then return nil end
if aq.step=="a"and t.state=="T"and t.turn==i then
return OF.lang.t("Your call: Bluff! (A) or let it stand (B)"),"good"end
if(aq.step=="c"or aq.step=="a")and aq.claimSeat~=nil and t.seats[aq.claimSeat]~=nil then
return ah(t,aq),"accent"end
if t.state=="T"and aq.step=="l"and t.turn==i then
return OF.lang.fill("Your turn - lay 1 to 4 as @",OF.lang.t(G.RANK_WORDS[aq.rank])),"good"end
if t.state=="T"and aq.step=="l"and t.turn>0 and t.seats[t.turn]~=nil then
return OF.lang.fill("@ is laying @",U().name_of(t.seats[t.turn]),OF.lang.t(G.RANK_WORDS[aq.rank])),"ink"end
return nil
end
function G.hints(t,i)
local aM=t.vw
if not aM then return{}end
if aM.step=="c"and aM.claimSeat~=i and aM.count[i]~=nil then return{{"A",OF.lang.t("Bluff!")}}end
if aM.step=="a"and t.turn==i then return{{"A",OF.lang.t("Bluff!")},{"B",OF.lang.t("Let it stand")}}end
if aM.step=="l"and t.turn==i then
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")},{"Z",OF.lang.t("Lay them")}}end
return{}end
function G.input(n,t,i,c,dx,dy,T)
local aI=t.vw
T.picked=T.picked or{}if not aI or t.state~="T"then return end
if aI.step=="a"then
T.picked={}if t.turn==i then
if U().pressed(c,A_BUTTON or 0x8000)then U().move(n,t,"bluff")elseif U().pressed(c,B_BUTTON or 0x4000)then U().move(n,t,"let")end
end
return
end
if aI.step=="c"then
T.picked={}if aI.claimSeat~=nil and aI.claimSeat~=i and aI.count[i]~=nil and U().pressed(c,A_BUTTON or 0x8000)then
U().move(n,t,"bluff")end
return
end
if aI.step~="l"or t.turn~=i then
T.picked={}return
end
local hand=U().my_private(n,t)if#hand==0 then return end
T.cur=aN(1,min(#hand,T.cur or 1))if dx~=0 then T.cur=(T.cur-1+dx)%#hand+1 end
if U().pressed(c,A_BUTTON or 0x8000)then
local picks=0
for _,v in pairs(T.picked)do if v then picks=picks+1 end end
if T.picked[T.cur]then T.picked[T.cur]=nil elseif picks<G.MOST then T.picked[T.cur]=true end
elseif U().pressed(c,Z_TRIG or 0x2000)then
local bits=0
for k,v in pairs(T.picked)do if v and k<=24 then bits=bits+2^(k-1)end end
if bits>0 then
U().move(n,t,"lay",floor(bits))T.picked={}end
end
end
function G.pile_jitter(k)return(k%3)*1.5-1.5,0,(k*2900)%0x10000
end
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
local c=U().spot(n)if vw.pile>0 then
local x,y,z=D.toward(n,-1,0,0,0.4)D.pile(n,"pile",vw.pile,x,y,z,c.yaw,G.pile_jitter)end
if(vw.step=="c"or vw.step=="a")and vw.claimSeat~=nil then
local from=U().seat_spot(n,vw.claimSeat)
local fy={x=from.x,y=c.y+D.TABLE_TOP+20,z=from.z}for k=1,vw.claimCount do
local x,y,z=D.toward(n,-1,0,(k-(vw.claimCount+1)/2)*8,6+(k-1)*TK.CARD_STEP)D.dealt(n,"laid"..t.ev.n.."_"..k,nil,x,y,z,from.yaw,fy,k>1 and TK.FAN_ROLL or 0,false)end
elseif vw.step=="t"and vw.turned~=""then
for k=1,#vw.turned do
local x,y,z=D.toward(n,-1,0,(k-(#vw.turned+1)/2)*21,7)D.card(n,"turned"..k,string.sub(vw.turned,k,k),x,y,z,c.yaw)end
end
local bi=D.radius(n)for i=1,t.n do
local a0=vw.count[i]or 0
if t.seats[i]~=nil and a0>0 then
D.seat_hand(n,i,a0,false,8)end
end
if vw.pot>0 then
local x,y,z=D.toward(n,-1,-40,30,0.2)D.stakes(n,"pot",vw.pot,x,y,z,true)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="l"then D.play(n,"card")elseif e.kind=="v"then D.play(n,"call")elseif e.kind=="G"and t.vw and t.vw.winner>0 then
for k=1,t.n do
if t.vw.count[k]~=nil then D.react_seat(t,k,k==t.vw.winner)end
end
end
end
function G.camera(n,t,i,D)
local aE=t.vw
if not aE or aE.claimSeat==nil or(aE.step~="c"and aE.step~="a"and aE.step~="t")then return nil end
local s=U().seat_spot(n,aE.claimSeat)
local c=U().spot(n)if s==nil then return nil end
if aE.step=="t"then
return"turned",c.x+(s.x-c.x)*0.3,c.y+190,c.z+(s.z-c.z)*0.3,c.x,c.y+D.TABLE_TOP,c.z
end
local fx,fz=c.x-s.x,c.z-s.z
local a1=aN(1,math.sqrt(fx*fx+fz*fz))fx,fz=fx/a1,fz/a1
local p=min(1,U().event_age(n)/G.CALL)
local d=190-80*p
return"face"..aE.claimSeat,s.x+fx*d-fz*20,s.y+88,s.z+fz*d+fx*20,s.x,s.y+76,s.z
end
function G.hud(n,t,i,H2,sw,sh,D)
local X=t.vw
if not X then return end
local base=D.hand_base(H2,sh)D.line(H2,OF.lang.fill("Pile @ - pot @ coins",tostring(X.pile),tostring(X.pot)),floor(sh*0.11),sw,"gold")
local hand=U().my_private(n,t)
local aW=U().selection(n)or{}if X.count[i]~=nil and#hand>0 then
local mine=t.state=="T"and X.step=="l"and t.turn==i
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and aW.cur or nil,mine and aW.picked or nil)end
if(X.step=="c"or X.step=="a")and X.claimSeat~=nil and t.seats[X.claimSeat]~=nil then
D.line(H2,ah(t,X),floor(sh*0.32),sw,"accent","accent")elseif X.step=="t"and X.claimSeat~=nil and X.caller~=nil then
local who=X.liar and X.claimSeat or X.caller
local ba=X.liar and OF.lang.fill("Caught! @ takes the pile",U().name_of(t.seats[who]))or OF.lang.fill("True! @ takes the pile",U().name_of(t.seats[who]))D.line(H2,ba,floor(sh*0.32),sw,X.liar and"bad"or"info",X.liar and"bad"or"info")elseif X.step=="l"and t.turn==i then
local picks=0
for _,v in pairs(aW.picked or{})do if v then picks=picks+1 end end
D.line(H2,OF.lang.fill("@ picked - Z lays them as @",tostring(picks),OF.lang.t(G.RANK_WORDS[X.rank])),base-48,sw,"accent","accent")elseif X.winner>0 and t.seats[X.winner]~=nil then
D.line(H2,OF.lang.fill("@ is out of cards and takes the pot",U().name_of(t.seats[X.winner])),base-48,sw,X.winner==i and"gold"or nil)end
end
G.DEF={key="bluff",name="Bluff Call",family="card",order=4,seats={2,6},purse="coins",thumb="bluff",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players; the whole deck is dealt out. Everybody puts 2 coins in the pot.","In turn, lay 1 to 4 cards face down (stick, A picks, Z lays) and say they are the rank asked:","aces, then twos, threes ... kings, and round again.","While a claim hangs (4 s) anybody else may call Bluff! (A): the cards are turned over.","One off the rank: the layer takes the pile. All true: the caller takes it.","Out of cards with a lay that stands: you win the pot. Who starts is drawn. 20 s a turn.",}},{key="nextonly",name="Next only",clock=600,sheet={"2-6 players; the whole deck is dealt out. Everybody puts 2 coins in the pot.","In turn, lay 1 to 4 cards face down (stick, A picks, Z lays) as the rank asked:","aces, then twos, threes ... kings, and round again.","Only the next player may call it, in his own turn: Bluff! (A) or let it stand (B), then he lays.","One off the rank: the layer takes the pile. All true: the caller takes it.","Out of cards with a lay that stands: you win the pot. Who starts is drawn. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
