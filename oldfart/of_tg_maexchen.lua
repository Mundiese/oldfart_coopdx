OF=OF or{}
OF.tgmaexchen=OF.tgmaexchen or{}
local G=OF.tgmaexchen
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,ap,min=math.floor,math.max,math.min
G.MOST_SEATS=6
G.SHOW=150
G.LADDER={31,32,41,42,43,51,52,53,54,61,62,63,64,65,11,22,33,44,55,66,21}G.RANK={}for k,v in ipairs(G.LADDER)do G.RANK[v]=k end
G.TOP=#G.LADDER
function G.value(a,b)
local hi,lo=ap(a,b),min(a,b)if hi==2 and lo==1 then return 21 end
return hi*10+lo
end
function G.chance(aI,aq)
local good=0
for a=1,6 do
for b=1,6 do
local r=G.RANK[G.value(a,b)]if(aq and r>aI)or(not aq and r>=aI)then good=good+1 end
end
end
return good/36
end
local function ab(a_,i)return a_.lives[i]~=nil and a_.lives[i]>0 and not a_.gone[i]end
local function ad(a5)
local c=0
for _,i in ipairs(a5.order)do if ab(a5,i)then c=c+1 end end
return c
end
local function R(aJ,from)
local at=1
for k,i in ipairs(aJ.order)do if i==from then at=k end end
for step=1,#aJ.order do
local i=aJ.order[(at-1+step)%#aJ.order+1]if ab(aJ,i)then return i end
end
return nil
end
local function aC(aG)aG.dice={aG.rng:int(1,6),aG.rng:int(1,6)}aG.real=G.value(aG.dice[1],aG.dice[2])end
local function ag(ak,al)ak.roller,ak.said,ak.rev,ak.loser,ak.lost=al,nil,nil,0,0
aC(ak)ak.step,ak.turn,ak.clock="say",al,nil
ak.round=(ak.round or 0)+1
ak.ev={"r",al,0}end
local function aj(aT)aT.step,aT.turn,aT.clock="done",0,nil
aT.over=true
end
function G.host_new(av,rs,order,a6)av.rng=a6
av.lives,av.gone,av.outNo,av.outs={},{},{},0
for _,i in ipairs(order)do av.lives[i]=rs==2 and 2 or 3 end
av.round=0
ag(av,order[1])end
function G.legal(aK)
local from=aK~=nil and(G.RANK[aK]or 0)+1 or 1
local out={}for k=from,G.TOP do out[#out+1]=G.LADDER[k]end
return out
end
function G.host_ask(J,X,aL,x)if J.turn~=X then return false,"turn"end
if J.step=="say"and aL=="say"then
local v=floor(tonumber(x)or 0)
local aM=G.RANK[v]if aM==nil or(J.said~=nil and aM<=G.RANK[J.said])then return false,"value"end
J.said=v
J.step,J.turn="answer",R(J,X)or X
J.ev={"s",X,v}return true
end
if J.step~="answer"then return false,"phase"end
if aL=="roll"then
if J.said==G.LADDER[G.TOP]then return false,"maexchen"end
J.roller=X
aC(J)J.step,J.turn="say",X
J.ev={"r",X,0}return true
end
if aL=="doubt"then
local aN=J.roller
local aw=G.RANK[J.real]>=G.RANK[J.said]J.loser=aw and X or aN
J.lost=J.real==21 and 2 or 1
J.rev={J.dice[1],J.dice[2]}J.step,J.turn,J.resolve="lift",0,G.SHOW
J.ev={"d",J.loser,J.lost}return true
end
return false,"act"end
function G.host_resolve(U)if U.step~="lift"then return end
local T=U.loser
U.lives[T]=ap(0,U.lives[T]-U.lost)if U.lives[T]==0 then
U.outs=U.outs+1
U.outNo[T]=U.outs
end
if ad(U)<=1 then
for _,i in ipairs(U.order)do
if ab(U,i)then U.winner=i end
end
return aj(U)end
ag(U,ab(U,T)and T or R(U,T))end
local function ae(bd)
local aO=G.RANK[bd.said]if aO==G.TOP then return true end
return G.chance(aO,false)<0.34
end
function G.pick_say(ay,aD)
local aU=G.legal(ay.said)if#aU==0 then return nil end
local real=G.RANK[ay.real]
local N=ay.said~=nil and G.RANK[ay.said]or 0
if real>N then
if aD and real<G.TOP-2 and ay.rng:int(1,5)==1 then return G.LADDER[min(G.TOP-1,real+1)]end
return ay.real
end
local up=min(G.TOP-1,N+1+(aD and ay.rng:int(0,2)or 0))if up<=N then up=N+1 end
return G.LADDER[up]end
function G.host_auto(aP,aQ)if aQ==0 or aP.turn~=aQ then return nil end
if aP.step=="say"then return"say",G.pick_say(aP,false)end
if aP.step=="answer"then
if ae(aP)then return"doubt"end
return"roll"end
return nil
end
function G.host_standin(aH,a0)if aH.turn~=a0 then return nil end
if aH.step=="say"then return"say",G.pick_say(aH,true)end
if aH.step=="answer"then
if ae(aH)or aH.rng:int(1,12)==1 then return"doubt"end
return"roll"end
return nil
end
function G.host_leave(P,aa)P.gone[aa]=true
if P.lives[aa]~=nil and P.lives[aa]>0 then
P.outs=P.outs+1
P.outNo[aa]=P.outs
P.lives[aa]=0
end
if P.over or P.step=="done"then return end
if ad(P)<=1 then
for _,i in ipairs(P.order)do if ab(P,i)then P.winner=i end end
return aj(P)end
if P.step=="lift"then return end
if P.turn==aa or P.roller==aa then ag(P,R(P,aa))end
end
function G.result(aR)
local rows={}for _,i in ipairs(aR.order)do
local score=1000+(aR.lives[i]or 0)if not ab(aR,i)then score=aR.outNo[i]or 0 end
if aR.gone[i]then score=-1 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(az,aS)if az.dice==nil or az.gone[aS]or az.roller~=aS then return nil end
if az.step~="say"and az.step~="answer"then return nil end
return tostring(az.dice[1])..tostring(az.dice[2])end
local a1={say="s",answer="a",lift="w",done="d"}
function G.public(gs)
local ao={}for i=1,G.MOST_SEATS do
if gs.lives[i]==nil then
ao[i]=""else
local aA="-"if gs.gone[i]then aA="g"elseif gs.lives[i]<=0 then aA="o"end
ao[i]=table.concat({tostring(gs.lives[i]),aA,tostring(gs.outNo[i]or 0)},":")end
end
local aZ="-"if gs.step=="lift"and gs.rev~=nil then aZ=tostring(gs.rev[1])..tostring(gs.rev[2])end
return table.concat({"X"..tostring(gs.round or 0),a1[gs.step]or"-",tostring(gs.roller or 0),tostring(gs.said or 0),aZ,tostring(gs.loser or 0).."."..tostring(gs.lost or 0),table.concat(ao,",")},"|")end
function G.read(a7)
local f={}for part in string.gmatch((a7 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="X"then return nil end
local aV,a2=string.match(f[6],"^(%d+)%.(%d+)$")
local a3={round=tonumber(string.sub(f[1],2))or 0,step=f[2],roller=tonumber(f[3])or 0,said=tonumber(f[4])or 0,rev=nil,loser=tonumber(aV)or 0,lost=tonumber(a2)or 0,seat={}}if string.match(f[5],"^%d%d$")then a3.rev={tonumber(string.sub(f[5],1,1)),tonumber(string.sub(f[5],2,2))}end
local k=0
for entry in string.gmatch(f[7]..",","([^,]*),")do
k=k+1
local aE,a4,aW=string.match(entry,"^(%d+):(.):(%d+)$")if aE~=nil then a3.seat[k]={lives=tonumber(aE),flag=a4,out=tonumber(aW)or 0}end
end
return a3
end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="g"then return OF.lang.t("left")end
if s.flag=="o"then return OF.lang.t("out")end
return OF.lang.fill("@ lives",tostring(s.lives))end
function G.status(n,t,i)
local aX=t.vw
if not aX or t.state~="T"or t.turn~=i then return nil end
if aX.step=="s"then return OF.lang.t("Look under the cup and say a value"),"good"end
if aX.step=="a"then
if aX.said==21 then return OF.lang.t("Maexchen said - only doubting is left (Z)"),"good"end
return OF.lang.t("Doubt it (Z) or take the cup (A)"),"good"end
return nil
end
function G.hints(t,i)
local aY=t.vw
if not aY or t.turn~=i then return{}end
if aY.step=="s"then return{{"Stick",OF.lang.t("Value")},{"A",OF.lang.t("Say it")}}end
if aY.step=="a"then
local out={{"Z",OF.lang.t("Doubt")}}if aY.said~=21 then out[#out+1]={"A",OF.lang.t("Take the cup")}end
return out
end
return{}end
function G.input(n,t,i,c,dx,dy,ah)
local ax=t.vw
if not ax or t.state~="T"or t.turn~=i then return end
if ax.step=="s"then
local ai=G.legal(ax.said~=0 and ax.said or nil)if#ai==0 then return end
local mine=TT().my_private(n,t)if ah.sayFor~=ax.round then
ah.sayFor,ah.say=ax.round,1
if#mine==2 then
local real=G.value(tonumber(string.sub(mine,1,1))or 1,tonumber(string.sub(mine,2,2))or 1)for k,v in ipairs(ai)do if v==real then ah.say=k end end
end
end
ah.say=ap(1,min(#ai,ah.say or 1))
local step=dx~=0 and dx or(dy~=0 and-dy or 0)if step~=0 then ah.say=ap(1,min(#ai,ah.say+step))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"say",ai[ah.say])end
elseif ax.step=="a"then
if TT().pressed(c,Z_TRIG or 0x2000)then TT().move(n,t,"doubt")elseif TT().pressed(c,A_BUTTON or 0x8000)and ax.said~=21 then TT().move(n,t,"roll")end
end
end
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
local bf=D.radius(n)if vw.roller>0 and t.seats[vw.roller]~=nil and vw.step~="d"then
local sp=TT().seat_spot(n,vw.roller)
local x,y,z=D.toward(n,vw.roller,bf*0.42,0,0.3)D.put(n,"cup","of_tt_cup_geo",x,y,z,0.07,sp~=nil and sp.yaw or 0,0,0)end
if vw.rev~=nil then
local a8=TT().event_age(n)for k=1,2 do
local x,y,z=D.toward(n,-1,0,(k-1.5)*24,0)D.die(n,"die"..k,vw.rev[k],x,y,z,((k*0x2000)+0x1000)%0x10000,a8,false)end
end
for i=1,t.n do
local s=vw.seat[i]if s~=nil and t.seats[i]~=nil and s.flag~="o"and s.flag~="g"then
for k=1,s.lives do
local x,y,z=D.toward(n,i,bf-70,(k-(s.lives+1)/2)*11,0)D.put(n,"life"..i.."_"..k,"of_tt_die_red_geo",x,y+D.DIE_HALF*0.5,z,D.DIE_K*0.5,0,0,0)end
end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="r"then D.play(n,"shuffle")elseif e.kind=="s"then D.play(n,"knock")elseif e.kind=="d"then
D.play(n,"card")elseif e.kind=="G"and t.vw then
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then D.react_seat(t,k,t.place[k]==1)end
end
end
end
local function am(a9,DK,cx,y,a,b,size)if DK~=nil then
DK.hud_die(a9,cx-size-6,y,size,a,false,false)DK.hud_die(a9,cx+6,y,size,b,false,false)end
end
function G.hud(n,t,i,H2,sw,sh,D)
local O=t.vw
if not O then return end
local ba=OF.tgdice
local top=floor(sh*0.11)
local base=D.hand_base(H2,sh)
local aB=OF.lang.fill("Round @",tostring(O.round))if O.said>0 then aB=aB.."  -  "..OF.lang.fill("said @",tostring(O.said))end
D.line(H2,aB,top,sw,"gold")if O.roller>0 and t.seats[O.roller]~=nil and O.step~="w"then
H2.text_mid(OF.lang.fill("@ holds the cup",TT().name_of(t.seats[O.roller])),sw/2,top+56,"body","ink",255,"center")end
if O.step=="w"and O.rev~=nil then
am(H2,ba,sw/2,top+50,O.rev[1],O.rev[2],54)if t.seats[O.loser]~=nil then
H2.text_mid(OF.lang.fill("@ loses a life",TT().name_of(t.seats[O.loser]))..(O.lost>1 and" x2"or""),sw/2,top+118,"heading","bad",255,"center")end
end
local mine=TT().my_private(n,t)
local bb=TT().selection(n)or{}if O.roller==i and#mine==2 and(O.step=="s"or O.step=="a")then
am(H2,ba,sw/2,base-120,tonumber(string.sub(mine,1,1))or 1,tonumber(string.sub(mine,2,2))or 1,54)
local real=G.value(tonumber(string.sub(mine,1,1))or 1,tonumber(string.sub(mine,2,2))or 1)H2.text_mid(OF.lang.fill("under your cup: @",tostring(real)),sw/2,base-52,"body","gold",255,"center")end
if O.step=="s"and t.turn==i then
local aF=G.legal(O.said~=0 and O.said or nil)
local v=aF[ap(1,min(#aF,bb.say or 1))]if v~=nil then D.line(H2,OF.lang.fill("Say @",tostring(v))..(v==21 and(" - "..OF.lang.t("Maexchen!"))or""),base-4,sw,"gold")end
end
end
G.DEF={key="maexchen",name="Maexchen",family="dice",order=45,seats={2,6},thumb="maexchen",blurb="two dice under a cup - say more than the one before, or be doubted",venues={palace=true,mode=true},clock={turn=450},rulesets={{key="classic",name="Three lives",clock=450,sheet={"2-6 players, 3 lives each. The roller shakes two dice under the cup and looks - only he sees them.","He says a value that beats the last one said (he may lie). Ladder: 31 32 41 ... 65, then the pairs 11 ... 66, then 21.","The higher die is said first (3 and 5 is 53). 21 is the Maexchen, the top of the ladder.","The next seat doubts (Z) - the cup is lifted - or takes the cup (A), shakes and must say more.","True or lower than the dice: the doubter loses a life, else the roller. A real 21 costs two. After a 21: doubt.","The loser rolls next; the last with a life wins. 15 s a turn.",}},{key="quick",name="Two lives",clock=450,sheet={"The same game with 2 lives each - a quick round of bluffing.","Say more than the last value (ladder 31 ... 65, 11 ... 66, 21) or doubt it; a lifted cup costs a life.","A real 21 costs two. The last player with a life wins.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
