OF=OF or{}
OF.tgpresident=OF.tgpresident or{}
local G=OF.tgpresident
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,bp,min=math.floor,math.max,math.min
G.STAKE=2
G.HANDS=5
G.SWAP=600
G.CLEAR=40
G.MOST_SEATS=6
G.ROLE_WORDS={P="President",V="Vice",v="Vice-Scum",S="Scum"}G.COUNT_WORDS={"a single","a pair","three","four"}
function G.power(bD)
local r=TK.card(bD)if r==nil then return-1 end
return(r+12)%13
end
function G.sorted(s)
local aT=TK.chars(s)table.sort(aT,function(a,b)
local pa,pb=G.power(a),G.power(b)if pa~=pb then return pa<pb end
local _,sa=TK.card(a)
local _,sb=TK.card(b)return sa<sb
end)return table.concat(aT)end
function G.legal(aG,top)
local n=#aG
if n<1 or n>4 then return false end
local p=G.power(string.sub(aG,1,1))for k=2,n do if G.power(string.sub(aG,k,k))~=p then return false end end
if top==nil or top==""then return true end
return n==#top and p>G.power(string.sub(top,1,1))end
function G.split(hand,bits)
local aN,kept={},{}for k=1,#hand do
local ch=string.sub(hand,k,k)if k<=24 and floor(bits/(2^(k-1)))%2==1 then aN[#aN+1]=ch else kept[#kept+1]=ch end
end
return table.concat(aN),table.concat(kept)end
function G.lowest(hand,top)
local want=(top==nil or top=="")and 1 or#top
local k=1
while k<=#hand do
local p=G.power(string.sub(hand,k,k))
local j=k
while j<#hand and G.power(string.sub(hand,j+1,j+1))==p do j=j+1 end
if j-k+1>=want then
local bq=string.sub(hand,k,k+want-1)if G.legal(bq,top)then
local bits=0
for m=k,k+want-1 do bits=bits+2^(m-1)end
return floor(bits)end
end
k=j+1
end
return nil
end
local function P(bd,i)return bd.hand[i]~=nil and not bd.gone[i]and not bd.out[i]end
local function holds(br,i)return P(br,i)and#br.hand[i]>0 end
local function ae(a5,from,ok)
local at=0
for k,i in ipairs(a5.order)do if i==from then at=k end end
for step=1,#a5.order do
local i=a5.order[(at-1+step)%#a5.order+1]if ok(i)then return i end
end
return nil
end
local function ah(bs)
local c=0
for _,i in ipairs(bs.order)do if holds(bs,i)then c=c+1 end end
return c
end
local function X(a6,i)a6.step,a6.turn,a6.simul,a6.clock="play",i or 0,false,nil
end
local function aw(bt)
local total=bt.left or 0
for _,v in pairs(bt.contrib)do total=total+v end
return total
end
local function aZ(ab,first)
local players={}for _,i in ipairs(ab.order)do
ab.place[i],ab.owes[i]=0,0
if P(ab,i)then ab.hand[i]=""end
end
local at=0
for k,i in ipairs(ab.order)do if i==first then at=k end end
for step=0,#ab.order-1 do
local i=ab.order[(at-1+step)%#ab.order+1]if P(ab,i)then players[#players+1]=i end
end
local bf=TK.shuffle(TK.deck(1),function(k)return ab.rng:int(0,k-1)end)for k,bE in ipairs(bf)do
local i=players[(k-1)%#players+1]ab.hand[i]=ab.hand[i]..bE
end
for _,i in ipairs(players)do ab.hand[i]=G.sorted(ab.hand[i])end
ab.top,ab.under,ab.pile,ab.topSeat,ab.passed="","",0,nil,{}ab.finish,ab.handNo={},ab.handNo+1
end
local function am(J)for _,i in ipairs(J.order)do
if holds(J,i)then J.finish[#J.finish+1]=i end
end
for _,i in ipairs(J.order)do
if J.gone[i]and J.hand[i]~=nil and J.place[i]==0 then J.finish[#J.finish+1]=i end
end
for p,i in ipairs(J.finish)do J.place[i]=p end
local R={}for _,i in ipairs(J.finish)do if not J.gone[i]then R[#R+1]=i end end
for p,i in ipairs(R)do J.pts[i]=(J.pts[i]or 0)+#R-p end
J.role={}if#R>=2 then
J.role[R[1]],J.role[R[#R]]="P","S"if#R>=4 then J.role[R[2]],J.role[R[#R-1]]="V","v"end
end
J.step,J.turn,J.simul,J.clock="done",0,false,nil
J.ev={"W",R[1]or 0,0}if J.handNo>=J.hands_of then
local most,best=-1,{}for _,i in ipairs(J.order)do
if not J.gone[i]and not J.out[i]then
local p=J.pts[i]or 0
if p>most then most,best=p,{i}elseif p==most then best[#best+1]=i end
end
end
local total=aw(J)if total>0 and#best>0 then
local aL,each={},floor(total/#best)for k,i in ipairs(best)do aL[i]=each+(k==1 and(total-each*#best)or 0)end
TT().pay_pot(J,aL,total,"coins")end
J.winner=#best==1 and best[1]or 0
J.over=true
else
J.roundOver,J.wait,J.round=true,150,J.handNo
end
end
local function aE(aO)aO.step,aO.turn,aO.simul,aO.clock="clear",0,false,nil
aO.resolve=G.CLEAR
aO.ev={"c",aO.topSeat or 0,0}end
local function after(aM,from)if ah(aM)<=1 then return am(aM)end
local a_=ae(aM,from,function(i)return holds(aM,i)and not aM.passed[i]end)if a_==nil or a_==aM.topSeat then return aE(aM)end
X(aM,a_)end
function G.host_new(T,rs,order,bu)T.rng=bu
T.hands_of=G.HANDS
T.hand,T.contrib,T.gone,T.out,T.pts,T.place,T.owes,T.role={},{},{},{},{},{},{},{}T.left,T.handNo=0,0
T.top,T.under,T.pile,T.passed,T.finish="","",0,{},{}
local ao=0
for _,i in ipairs(order)do
if TT().take(T,i,G.STAKE,"coins")then
T.contrib[i]=G.STAKE
T.hand[i]=""T.pts[i]=0
ao=ao+1
else
T.out[i]=true
end
end
if ao<3 then
for i,v in pairs(T.contrib)do TT().give(T,i,v,"coins")end
T.contrib={}T.over=true
return
end
local first=P(T,order[1])and order[1]or ae(T,order[1],function(i)return P(T,i)end)aZ(T,first)X(T,first)end
local function ap(a7,i,j,k)
local h=a7.hand[i]
local give=string.sub(h,#h-k+1)a7.hand[i]=string.sub(h,1,#h-k)a7.hand[j]=G.sorted(a7.hand[j]..give)end
function G.host_round(gs)
local aq=nil
for i,r in pairs(gs.role)do if r=="S"and P(gs,i)then aq=i end end
aZ(gs,aq or gs.order[1])gs.swapTo={}for i,r in pairs(gs.role)do
if P(gs,i)then
local aj=nil
local want=r=="P"and"S"or(r=="V"and"v"or nil)for j,rj in pairs(gs.role)do if rj==want and P(gs,j)then aj=j end end
if aj~=nil then
local k=r=="P"and 2 or 1
ap(gs,aj,i,k)gs.owes[i],gs.swapTo[i]=k,aj
end
end
end
gs.leader=aq
local any=false
for _,k in pairs(gs.owes)do if k>0 then any=true end end
if any then
gs.step,gs.turn,gs.simul,gs.clock="swap",0,true,G.SWAP
gs.ev={"x",0,0}else
X(gs,(aq~=nil and holds(gs,aq))and aq or ae(gs,gs.order[1],function(i)return holds(gs,i)end))end
end
local function ax(bF)for _,k in pairs(bF.owes)do if k>0 then return false end end
return true
end
local function ay(aP,aH,bits)
local bg,kept=G.split(aP.hand[aH],bits)
local to=aP.swapTo[aH]aP.hand[aH]=kept
if to~=nil and P(aP,to)then aP.hand[to]=G.sorted(aP.hand[to]..bg)end
aP.owes[aH]=0
end
local function U(aW)
local l=aW.leader
if l==nil or not holds(aW,l)then l=ae(aW,aW.order[1],function(i)return holds(aW,i)end)end
X(aW,l)end
function G.host_ask(N,O,aU,x)if aU=="close"and O==0 then
if N.step~="swap"then return false,"phase"end
for _,i in ipairs(N.order)do
if(N.owes[i]or 0)>0 and N.hand[i]~=nil then ay(N,i,2^N.owes[i]-1)end
end
U(N)return true
end
if aU=="give"then
local k=N.owes[O]or 0
if N.step~="swap"or k==0 then return false,"phase"end
local bh=G.split(N.hand[O],floor(tonumber(x)or 0))if#bh~=k then return false,"cards"end
ay(N,O,floor(tonumber(x)or 0))N.ev={"g",O,k}if ax(N)then U(N)end
return true
end
if N.step~="play"or N.turn~=O or not holds(N,O)then return false,"turn"end
if aU=="pass"then
if N.top==""then return false,"lead"end
N.passed[O]=true
N.ev={"p",O,0}after(N,O)return true
elseif aU=="lay"then
local aI,kept=G.split(N.hand[O],floor(tonumber(x)or 0))if not G.legal(aI,N.top)then return false,"set"end
N.hand[O]=kept
N.under,N.top,N.topSeat=N.top,aI,O
N.pile=N.pile+#aI
N.ev={"l",O,#aI}if#kept==0 then
N.finish[#N.finish+1]=O
N.place[O]=#N.finish
end
after(N,O)return true
end
return false,"act"end
function G.host_resolve(aA)if aA.step~="clear"then return end
local av=aA.topSeat
aA.top,aA.under,aA.pile,aA.passed="","",0,{}if av==nil or not holds(aA,av)then
av=ae(aA,av or aA.order[1],function(i)return holds(aA,i)end)end
if av==nil then return am(aA)end
X(aA,av)end
function G.host_auto(a0,aQ)if aQ==0 then return a0.step=="swap"and"close"or nil end
if a0.step~="play"or a0.turn~=aQ then return nil end
if a0.top==""then return"lay",G.lowest(a0.hand[aQ]or"","")or 1 end
return"pass"end
function G.host_standin(aR,aJ)if aR.step=="swap"and(aR.owes[aJ]or 0)>0 then return"give",floor(2^aR.owes[aJ]-1)end
if aR.step~="play"or aR.turn~=aJ then return nil end
local bits=G.lowest(aR.hand[aJ]or"",aR.top)if bits~=nil then return"lay",bits end
return"pass"end
function G.host_leave(ag,ad)if ag.contrib[ad]~=nil then
ag.left=ag.left+ag.contrib[ad]ag.contrib[ad]=nil
end
local aX=ag.step=="play"and ag.turn==ad
ag.gone[ad]=true
if ag.hand[ad]~=nil then ag.hand[ad]=""end
if(ag.owes[ad]or 0)>0 then ag.owes[ad]=0 end
if ag.over or ag.step=="done"then return end
if ag.step=="swap"then
if ax(ag)then U(ag)end
return
end
if ah(ag)<=1 then return am(ag)end
if aX then after(ag,ad)end
end
function G.result(a8)
local rows={}for _,i in ipairs(a8.order)do
local score=a8.pts[i]or 0
if a8.gone[i]or a8.out[i]then score=-99 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bi,a1)if bi.hand==nil or bi.gone[a1]then return nil end
return bi.hand[a1]end
local bj={play="l",clear="c",swap="x",done="d"}
function G.public(ai)
local aK={}for i=1,G.MOST_SEATS do
if ai.hand[i]==nil then
aK[i]=ai.out[i]and"0:o:0:0:-:0"or""else
local aS="-"if ai.gone[i]then aS="g"elseif ai.passed[i]then aS="p"end
aK[i]=table.concat({tostring(#ai.hand[i]),aS,tostring(ai.place[i]or 0),tostring(ai.pts[i]or 0),ai.role[i]or"-",tostring(ai.owes[i]or 0)},":")end
end
return table.concat({"P"..tostring(ai.handNo or 0).."."..tostring(ai.hands_of or G.HANDS),bj[ai.step]or"-",tostring(ai.topSeat or 0),ai.top or"",ai.under or"",tostring(ai.pile or 0),table.concat(aK,","),tostring(aw(ai)),tostring(ai.winner or 0)},"|")end
function G.read(bw)
local f={}for part in string.gmatch((bw or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<9 or string.sub(f[1],1,1)~="P"then return nil end
local h,hs=string.match(f[1],"^P(%d+)%.(%d+)$")
local bx={hand=tonumber(h)or 0,hands=tonumber(hs)or G.HANDS,step=f[2],topSeat=tonumber(f[3])or 0,top=f[4],under=f[5],pile=tonumber(f[6])or 0,seat={},pot=tonumber(f[8])or 0,winner=tonumber(f[9])or 0}
local k=0
for entry in string.gmatch(f[7]..",","([^,]*),")do
k=k+1
local c,bk,place,bz,role,bl=string.match(entry,"^(%d+):(.):(%d+):(%d+):(.):(%d+)$")if c~=nil then
bx.seat[k]={cards=tonumber(c),flag=bk,place=tonumber(place)or 0,pts=tonumber(bz)or 0,role=role,owes=tonumber(bl)or 0}end
end
return bx
end
local function az(aB)if aB==nil or aB==""then return""end
local r=TK.card(string.sub(aB,1,1))return OF.lang.fill("@ of @",OF.lang.t(G.COUNT_WORDS[#aB]or""),TK.RANKS[(r or 0)+1])end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="o"then return OF.lang.t("no coins today")end
if s.flag=="g"then return OF.lang.t("left")end
local role=G.ROLE_WORDS[s.role]
local aC=s.cards==0 and OF.lang.fill("out - place @",tostring(s.place))or OF.lang.fill("@ cards",tostring(s.cards))if s.flag=="p"then aC=aC.." - "..OF.lang.t("passed")end
if role~=nil then aC=OF.lang.t(role).." - "..aC end
return aC
end
function G.status(n,t,i)
local aY=t.vw
if not aY or t.state~="T"then return nil end
local s=aY.seat[i]if aY.step=="x"then
if s~=nil and s.owes>0 then return OF.lang.fill("Give back @ - pick them (A), Z gives",tostring(s.owes)),"good"end
return OF.lang.t("The cards change hands"),"gold"end
if aY.step=="l"and t.turn==i then
if aY.top==""then return OF.lang.t("Your lead - lay a single, a pair, three or four"),"good"end
return OF.lang.fill("Your turn - beat @ or pass",az(aY.top)),"good"end
return nil
end
function G.hints(t,i)
local a2=t.vw
if not a2 then return{}end
local s=a2.seat[i]if a2.step=="x"and s~=nil and s.owes>0 then
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")},{"Z",OF.lang.t("Give them")}}end
if a2.step=="l"and t.turn==i then
local out={{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")},{"Z",OF.lang.t("Lay them")}}if a2.top~=""then out[#out+1]={"B",OF.lang.t("Pass")}end
return out
end
return{}end
local function al(bA)
local bits,count=0,0
for k,v in pairs(bA.picked or{})do
if v and k<=24 then
bits=bits+2^(k-1)count=count+1
end
end
return floor(bits),count
end
function G.first_card(n,t,i,hand)
local bn=t.vw
if not bn or bn.step~="l"then return nil end
local bits=G.lowest(hand,bn.top)if bits==nil or bits==0 then return nil end
local k=1
while floor(bits/2^(k-1))%2==0 do k=k+1 end
return k
end
function G.input(n,t,i,c,dx,dy,aa)
local a3=t.vw
aa.picked=aa.picked or{}if not a3 or t.state~="T"then return end
local s=a3.seat[i]
local aD=a3.step=="x"and s~=nil and s.owes>0
local mine=a3.step=="l"and t.turn==i
if not aD and not mine then
aa.picked={}return
end
local hand=TT().my_private(n,t)if#hand==0 then return end
aa.cur=bp(1,min(#hand,aa.cur or 1))if dx~=0 then aa.cur=(aa.cur-1+dx)%#hand+1 end
local _,count=al(aa)
local most=aD and s.owes or 4
if TT().pressed(c,A_BUTTON or 0x8000)then
if aa.picked[aa.cur]then aa.picked[aa.cur]=nil elseif count<most then aa.picked[aa.cur]=true end
elseif TT().pressed(c,Z_TRIG or 0x2000)then
local bits,bB=al(aa)if bB>0 then
TT().move(n,t,aD and"give"or"lay",bits)aa.picked={}end
elseif mine and TT().pressed(c,B_BUTTON or 0x4000)then
if count>0 then aa.picked={}elseif a3.top~=""then TT().move(n,t,"pass")end
end
end
local function aF(n,D,name,aV,from,a9,bo,up,yaw,bC)
local c=#aV
for k=1,c do
local x,y,z=D.toward(n,-1,a9,bo+(k-(c+1)/2)*15,up+(k-1)*TK.CARD_STEP)D.dealt(n,name..k,string.sub(aV,k,k),x,y,z,yaw,bC and from or nil,k>1 and TK.FAN_ROLL or 0)end
end
function G.props(n,t,D,now)
local ak=t.vw
if not ak then return end
local c=TT().spot(n)if ak.pile>#ak.top+#ak.under then
local x,y,z=D.toward(n,-1,0,0,0.3)D.pile(n,"pile",ak.pile-#ak.top-#ak.under,x,y,z,c.yaw+0x1800,nil)end
if ak.under~=""then aF(n,D,"under",ak.under,nil,6,-8,1.2,c.yaw+0x0C00,false)end
if ak.top~=""then
local from=ak.topSeat>0 and TT().seat_spot(n,ak.topSeat)or nil
local fy=from~=nil and{x=from.x,y=c.y+D.TABLE_TOP+30,z=from.z}or nil
aF(n,D,"top"..t.ev.n.."_",ak.top,fy,-4,6,2.4,c.yaw,true)end
local bG=D.radius(n)for i=1,t.n do
local s=ak.seat[i]if s~=nil and t.seats[i]~=nil and s.cards>0 then
D.seat_hand(n,i,s.cards,false,10)end
end
if ak.pot>0 then
local x,y,z=D.toward(n,-1,-46,34,0.2)D.stakes(n,"pot",ak.pot,x,y,z,true)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="l"or e.kind=="g"then D.play(n,"card")elseif e.kind=="p"then D.play(n,"knock")elseif e.kind=="c"or e.kind=="x"then D.play(n,"shuffle")elseif e.kind=="G"and t.vw then
for k=1,t.n do
if t.vw.seat[k]~=nil and t.vw.seat[k].flag~="o"then D.react_seat(t,k,t.place[k]==1)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)D.line(H2,OF.lang.fill("Hand @ of @",tostring(vw.hand),tostring(vw.hands)).."  -  "..OF.lang.fill("pot @ coins",tostring(vw.pot)),top,sw,"gold")if vw.top~=""then
D.hud_cards(H2,TK.chars(vw.top),sw/2,top+54,44,8,255)if vw.topSeat>0 and t.seats[vw.topSeat]~=nil then
H2.text_mid(OF.lang.fill("@ laid @",TT().name_of(t.seats[vw.topSeat]),az(vw.top)),sw/2,top+140,"body","ink",255,"center")end
elseif vw.step=="l"and t.turn>0 and t.seats[t.turn]~=nil then
H2.text_mid(OF.lang.fill("@ leads",TT().name_of(t.seats[t.turn])),sw/2,top+64,"body","ink",255,"center")end
local s=vw.seat[i]
local hand=TT().my_private(n,t)
local ba=TT().selection(n)or{}
local base=D.hand_base(H2,sh)if s~=nil and#hand>0 then
local a4=vw.step=="x"and s.owes>0
local mine=(vw.step=="l"and t.turn==i)or a4
local bb={}if vw.step=="l"and t.turn==i and vw.top~=""then
local counts={}for k=1,#hand do
local p=G.power(string.sub(hand,k,k))counts[p]=(counts[p]or 0)+1
end
local tp=G.power(string.sub(vw.top,1,1))for k=1,#hand do
local p=G.power(string.sub(hand,k,k))bb[k]=not(p>tp and counts[p]>=#vw.top)end
end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and ba.cur or nil,mine and ba.picked or nil,bb)end
if s~=nil and vw.step=="x"and s.owes>0 then
D.line(H2,OF.lang.fill("You are @ - give back @ (Z)",OF.lang.t(G.ROLE_WORDS[s.role]or""),tostring(s.owes)),base-48,sw,"accent","accent")elseif s~=nil and s.role~="-"and G.ROLE_WORDS[s.role]~=nil then
D.line(H2,OF.lang.fill("You are @ - @ points",OF.lang.t(G.ROLE_WORDS[s.role]),tostring(s.pts)),base-48,sw,s.role=="P"and"gold"or nil)elseif s~=nil then
D.line(H2,OF.lang.fill("@ points",tostring(s.pts)),base-48,sw,nil)end
end
G.DEF={key="president",name="President",family="card",order=7,seats={3,6},purse="coins",thumb="president",blurb="lay sets that beat the last one - out first is President, last is Scum",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"3-6 players; the whole deck is dealt out. Everybody puts 2 coins in the pot.","Ranks: 3 low ... K, A, 2 high. Lead a single, a pair, three or four (A picks, Z lays).","The next lays the same count higher, or passes (B) for the rest of the trick.","All others passed: the last to lay clears the pile and leads.","Out first is President, then Vice ... the last is Scum. Next hand the Scum gives his two best,","the President gives any two back (Vice and Vice-Scum: one), and the Scum leads.","Five hands; points by place (players - 1 ... 0). Most points win; equal totals share. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
