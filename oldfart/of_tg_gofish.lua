OF=OF or{}
OF.tggofish=OF.tggofish or{}
local G=OF.tggofish
local function X()return OF.ttcore end
local TK=OF.tablekit
local floor,aE,min=math.floor,math.max,math.min
G.MOST_SEATS=6
function G.rank(a7)local r=TK.card(a7)return r end
local function aa(hand,r)
local c=0
for k=1,#hand do if G.rank(string.sub(hand,k,k))==r then c=c+1 end end
return c
end
function G.sorted(s)
local aF=TK.chars(s)table.sort(aF,function(a,b)
local ra,sa=TK.card(a)
local rb,sb=TK.card(b)if ra~=rb then return ra<rb end
return sa<sb
end)return table.concat(aF)end
function G.ranks_of(hand)
local aI,out={},{}for k=1,#hand do
local r=G.rank(string.sub(hand,k,k))if not aI[r]then aI[r]=true out[#out+1]=r end
end
return out
end
local function O(aZ,i)return aZ.hand[i]~=nil and not aZ.gone[i]end
local function ag(aQ,from,ok)
local at=0
for k,i in ipairs(aQ.order)do if i==from then at=k end end
for step=1,#aQ.order do
local i=aQ.order[(at-1+step)%#aQ.order+1]if ok(i)then return i end
end
return nil
end
local function T(av,i)
local h=av.hand[i]for _,r in ipairs(G.ranks_of(h))do
if aa(h,r)==4 then
local kept={}for k=1,#h do
local a_=string.sub(h,k,k)if G.rank(a_)~=r then kept[#kept+1]=a_ end
end
h=table.concat(kept)av.books[i]=av.books[i]..TK.card_of(r,0)av.booked=av.booked+1
for _,o in ipairs(av.order)do if av.asked[o]~=nil then av.asked[o][r]=nil end end
av.ev={"b",i,r}end
end
av.hand[i]=h
end
local function ai(aT,aJ)
local c=0
for _,i in ipairs(aT.order)do
if i~=aJ and O(aT,i)and#aT.hand[i]>0 then c=c+1 end
end
return c
end
local function ab(aK)aK.step,aK.turn,aK.clock="done",0,nil
aK.over=true
aK.ev={"W",0,0}end
local function P(U,i)
local tries=0
while tries<=#U.order do
tries=tries+1
if U.booked>=U.ranks then return ab(U)end
if O(U,i)then
if#U.hand[i]==0 and#U.stock>0 then
local take=min(5,#U.stock)U.hand[i]=G.sorted(string.sub(U.stock,1,take))U.stock=string.sub(U.stock,take+1)T(U,i)end
if#U.hand[i]>0 and ai(U,i)>0 then
U.step,U.turn,U.clock="play",i,nil
return
end
end
i=ag(U,i,function(j)return O(U,j)end)or i
end
ab(U)end
function G.host_new(gs,rs,order,a0)gs.rng=a0
gs.quick=rs==2
gs.hand,gs.books,gs.gone,gs.asked={},{},{},{}
local ao=TK.shuffle(TK.deck(1,gs.quick and 6 or 0),function(k)return gs.rng:int(0,k-1)end)gs.ranks=#ao/4
local n=#order
local size=n<=3 and 7 or 5
if size*n>#ao-4 then size=floor((#ao-4)/n)end
local at=1
for _,i in ipairs(order)do
gs.hand[i],gs.books[i],gs.asked[i]=string.sub(table.concat(ao),at,at+size-1),"",{}at=at+size
end
gs.stock=string.sub(table.concat(ao),at)gs.booked,gs.last=0,nil
for _,i in ipairs(order)do
gs.hand[i]=G.sorted(gs.hand[i])T(gs,i)end
gs.ev=nil
P(gs,order[1])end
function G.host_ask(N,J,a1,x,y)if a1~="ask"or N.step~="play"or N.turn~=J then return false,"turn"end
local target,r=floor(tonumber(x)or 0),floor(tonumber(y)or-1)if target==J or not O(N,target)or#N.hand[target]==0 then return false,"target"end
if r<0 or r>12 or aa(N.hand[J],r)==0 then return false,"rank"end
N.asked[J][r]=true
local got={}
local az,kept=N.hand[target],{}for k=1,#az do
local ch=string.sub(az,k,k)if G.rank(ch)==r then got[#got+1]=ch else kept[#kept+1]=ch end
end
N.nAsk=(N.nAsk or 0)+1
local am=0
if#got>0 then
N.hand[target]=table.concat(kept)N.hand[J]=G.sorted(N.hand[J]..table.concat(got))N.asked[target][r]=nil
N.last={J,target,r,#got,0,N.nAsk}N.ev={"g",J,#got}T(N,J)if N.booked>=N.ranks then return ab(N)or true end
if#N.hand[J]==0 then
P(N,J)elseif ai(N,J)==0 then
P(N,ag(N,J,function(j)return O(N,j)end)or J)end
return true
end
local ap=nil
if#N.stock>0 then
ap=string.sub(N.stock,1,1)N.stock=string.sub(N.stock,2)N.hand[J]=G.sorted(N.hand[J]..ap)if G.rank(ap)==r then am=1 end
end
N.last={J,target,r,0,am,N.nAsk}N.ev={"f",J,am}T(N,J)if N.booked>=N.ranks then return ab(N)or true end
if am==1 and#N.hand[J]>0 and ai(N,J)>0 then
N.turn=J
else
P(N,ag(N,J,function(j)return O(N,j)end)or J)end
return true
end
function G.choose(aB,aL)
local mine=aB.hand[aL]
local aR=G.ranks_of(mine)
local best,ah,al=nil,nil,-1
for _,r in ipairs(aR)do
for _,o in ipairs(aB.order)do
if o~=aL and O(aB,o)and#aB.hand[o]>0 then
local score=aa(mine,r)*2
if aB.asked[o][r]then score=score+10 end
score=score+aB.rng:int(0,2)*0.1+#aB.hand[o]*0.01
if score>al then best,ah,al=r,o,score end
end
end
end
return ah,best
end
function G.host_auto(aU,aC)if aC==0 or aU.step~="play"or aU.turn~=aC then return nil end
local t,r=G.choose(aU,aC)if t==nil then return nil end
return"ask",t,r
end
G.host_standin=G.host_auto
function G.host_leave(aj,ad)aj.gone[ad]=true
if aj.hand[ad]~=nil and#aj.hand[ad]>0 then
aj.stock=aj.stock..aj.hand[ad]aj.hand[ad]=""end
if aj.over or aj.step=="done"then return end
if aj.turn==ad then P(aj,ag(aj,ad,function(j)return O(aj,j)end)or ad)end
end
function G.result(aV)
local rows={}for _,i in ipairs(aV.order)do
local score=#(aV.books[i]or"")if aV.gone[i]then score=-1 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(aW,aM)if aW.hand==nil or aW.gone[aM]then return nil end
return aW.hand[aM]end
function G.public(aq)
local ax={}for i=1,G.MOST_SEATS do
if aq.hand[i]==nil then
ax[i]=""else
ax[i]=table.concat({tostring(#aq.hand[i]),aq.gone[i]and"g"or"-",aq.books[i]~=""and aq.books[i]or"-"},":")end
end
local aN="-"if aq.last~=nil then aN=table.concat(aq.last,":")end
return table.concat({"F"..tostring(aq.booked or 0).."."..tostring(aq.ranks or 13),aq.step=="done"and"d"or"p",tostring(#(aq.stock or"")),aN,table.concat(ax,",")},"|")end
function G.read(a2)
local f={}for part in string.gmatch((a2 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<5 or string.sub(f[1],1,1)~="F"then return nil end
local b,rk=string.match(f[1],"^F(%d+)%.(%d+)$")
local aX={booked=tonumber(b)or 0,ranks=tonumber(rk)or 13,step=f[2],stock=tonumber(f[3])or 0,seat={}}
local a,tg,r,c,l,nn=string.match(f[4],"^(%d+):(%d+):(%d+):(%d+):(%d):(%d+)$")if a~=nil then
aX.last={by=tonumber(a),target=tonumber(tg),rank=tonumber(r),got=tonumber(c),lucky=l=="1",n=tonumber(nn)}end
local k=0
for entry in string.gmatch(f[5]..",","([^,]*),")do
k=k+1
local aG,aY,aH=string.match(entry,"^(%d+):(.):(.*)$")if aG~=nil then
aX.seat[k]={cards=tonumber(aG),flag=aY,books=aH=="-"and""or aH}end
end
return aX
end
local function ae(r)return TK.RANKS[(r or 0)+1]or"?"end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="g"then return OF.lang.t("left")end
return OF.lang.fill("@ cards",tostring(s.cards)).." - "..OF.lang.fill("@ books",tostring(#s.books))end
function G.status(n,t,i)
local a3=t.vw
if not a3 or t.state~="T"then return nil end
if a3.step=="p"and t.turn==i then return OF.lang.t("Your turn - pick a rank and a player (A asks)"),"good"end
return nil
end
function G.hints(t,i)
local a4=t.vw
if a4 and a4.step=="p"and t.turn==i then
local mine=X().my_seat()
local aS=mine~=nil and X().selection(mine)or nil
if aS~=nil and aS.aim then
return{{"Stick",OF.lang.t("Player")},{"A",OF.lang.t("Ask")},{"B",OF.lang.t("Back")}}end
return{{"Stick",OF.lang.t("Rank")},{"A",OF.lang.t("Pick")}}end
return{}end
local function targets(t,i)
local out={}for k=1,t.n do
local s=t.vw.seat[k]if k~=i and s~=nil and t.seats[k]~=nil and s.flag~="g"and s.cards>0 then out[#out+1]=k end
end
return out
end
function G.input(n,t,i,c,dx,dy,R)
local _=dy
local a5=t.vw
if not a5 or t.state~="T"or a5.step~="p"or t.turn~=i then
R.aim=nil
return
end
local hand=X().my_private(n,t)if#hand==0 then return end
R.cur=aE(1,min(#hand,R.cur or 1))
local D=OF.ttdraw
local list=D.screen_order(n,i,targets(t,i))if#list==0 then return end
local a8=X().pressed
if not R.aim then
if dx~=0 then R.cur=(R.cur-1+dx)%#hand+1 end
if a8(c,A_BUTTON or 0x8000)then
if#list==1 then
X().move(n,t,"ask",list[1],G.rank(string.sub(hand,R.cur,R.cur)))else
R.aim=true
R.target=D.step_in(list,R.target,0)end
end
return
end
R.target=D.step_in(list,R.target,dx)if a8(c,A_BUTTON or 0x8000)and R.target~=nil then
X().move(n,t,"ask",R.target,G.rank(string.sub(hand,R.cur,R.cur)))R.aim=nil
elseif a8(c,B_BUTTON or 0x4000)then
R.aim=nil
end
end
function G.camera(n,t,i,D)
local aO=X().selection(n)
local a6=t.vw
if aO==nil or not aO.aim or not a6 or t.state~="T"or a6.step~="p"or t.turn~=i then return nil end
return D.aim_camera(n,i,aO.target)end
function G.props(n,t,D,now)
local aP=t.vw
if not aP then return end
local ba=D.radius(n)if aP.stock>0 then
local x,y,z=D.toward(n,-1,0,0,0.3)
local c=X().spot(n)D.pile(n,"stock",aP.stock,x,y,z,c.yaw+0x1800,nil)end
for i=1,t.n do
local s=aP.seat[i]if s~=nil and t.seats[i]~=nil then
local a9=X().seat_spot(n,i)D.seat_hand(n,i,s.cards,false,10)
local ay=TK.chars(s.books)for k=1,#ay do
local x,y,z=D.toward(n,i,ba-112,(k-(#ay+1)/2)*11,0.4+k*0.02)D.dealt(n,"bk"..i.."_"..k,ay[k],x,y,z,a9.yaw,nil,0,true)end
end
end
local aA=X().selection(n)
local me=X().seat_of(t,X().my_global())if aA~=nil and me~=nil and t.state=="T"and t.turn==me and aA.aim and aA.target~=nil and aP.step=="p"then
local x,y,z=D.toward(n,aA.target,ba-30,0,22+math.sin((now or 0)*0.15)*2)
local sp=X().seat_spot(n,aA.target)D.put(n,"target","of_tt_cursor_geo",x,y,z,TK.PIECE_MODEL_K*0.9,sp~=nil and sp.yaw or 0)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="g"or e.kind=="f"then D.play(n,"card")elseif e.kind=="b"then D.play(n,"chips")elseif e.kind=="G"and t.vw then
local best=0
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then best=aE(best,#s.books)end
end
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then D.react_seat(t,k,#s.books==best)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)D.line(H2,OF.lang.fill("Books @ of @",tostring(vw.booked),tostring(vw.ranks)).."  -  "..OF.lang.fill("pile @",tostring(vw.stock)),top,sw,"gold")
local L=vw.last
if L~=nil and t.seats[L.by]~=nil and t.seats[L.target]~=nil then
local aD,ak
if L.got>0 then
aD=OF.lang.fill("@ took @",X().name_of(t.seats[L.by]),tostring(L.got)).." "..ae(L.rank).." "..OF.lang.fill("from @",X().name_of(t.seats[L.target]))else
aD=OF.lang.fill("@ asked @",X().name_of(t.seats[L.by]),X().name_of(t.seats[L.target])).." "..ae(L.rank)ak=OF.lang.t(L.lucky and"Go fish - and caught it!"or"Go fish")end
H2.text_mid(aD,sw/2,top+56,"body","ink",255,"center")if ak~=nil then H2.text_mid(ak,sw/2,top+78,"body",L.lucky and"gold"or"ink",255,"center")end
end
local s=vw.seat[i]
local hand=X().my_private(n,t)
local aw=X().selection(n)or{}
local base=D.hand_base(H2,sh)
local mine=vw.step=="p"and t.turn==i
if s~=nil and#hand>0 then D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and aw.cur or nil,nil,nil)end
if s~=nil and mine and#hand>0 and aw.target~=nil and t.seats[aw.target]~=nil then
local r=G.rank(string.sub(hand,aE(1,min(#hand,aw.cur or 1)),aE(1,min(#hand,aw.cur or 1))))D.line(H2,OF.lang.fill("Ask @ for @",X().name_of(t.seats[aw.target]),ae(r)),base-48,sw,"gold")elseif s~=nil then
D.line(H2,OF.lang.fill("@ books",tostring(#s.books)),base-48,sw,nil)end
end
G.DEF={key="gofish",name="Go Fish",family="card",order=43,seats={2,6},thumb="gofish",blurb="ask for a rank - go fish - gather four of a kind",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players; 7 cards each (2-3 players) or 5. Everybody sees how many cards the others hold.","Your turn: pick a card of your hand (stick left/right, A), then a player (stick left/right, B back), A asks for that rank.","They hold it: you get ALL of that rank and ask again. They do not: Go fish - draw the top card;","if it is the rank you asked for you go again, else the turn passes.","Four of a rank is a book, laid down at once. An empty hand draws five. All 13 books made: most books win.","Equal totals share the place. 20 s a turn - then a random ask.",}},{key="quick",name="Quick (8 to Ace)",clock=600,sheet={"The same game with the ranks 8 to Ace only (28 cards, 7 books) - a short evening.","Ask a player for a rank you hold; all of it comes over, or go fish. Four of a rank is a book.","Most books win, equal totals share. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,camera=G.camera,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
