OF=OF or{}
OF.tgsolitaire=OF.tgsolitaire or{}
local G=OF.tgsolitaire
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,U,min=math.floor,math.max,math.min
G.MOST_SEATS=6
G.SOLO_CLOCK=36000
G.RACE_CLOCK=18000
G.RECYCLES=3
function G.pos(bn)
local r=TK.card(bn)return(r+1)%13
end
function G.red(bo)
local _,s=TK.card(bo)return s==1 or s==2
end
function G.suit(bp)local _,s=TK.card(bp)return s end
function G.top_card(s,count)if count<=0 then return nil end
local aY=count-1
return TK.card_of(aY==0 and 12 or aY-1,s)end
function G.fits(card,top)if top==nil then return G.pos(card)==12 end
return G.red(card)~=G.red(top)and G.pos(top)==G.pos(card)+1
end
local function aA(aD,mode)
local b={down={},up={},found={0,0,0,0},waste="",moves=0,stale=0,st="p",mode=mode}
local at=1
for col=1,7 do
b.down[col]=string.sub(aD,at,at+col-2)b.up[col]=string.sub(aD,at+col-1,at+col-1)at=at+col
end
b.stock=string.sub(aD,at)b.recycles=mode==3 and G.RECYCLES or nil
return b
end
local function aK(b,col)
local u=b.up[col]return u~=""and string.sub(u,-1)or nil
end
local function a_(b,col)if b.up[col]==""and b.down[col]~=""then
b.up[col]=string.sub(b.down[col],-1)b.down[col]=string.sub(b.down[col],1,-2)return true
end
return false
end
local function N(b)return b.found[1]+b.found[2]+b.found[3]+b.found[4]end
G.total_found=N
local function aq(b,from,count)if from==1 then
if count~=1 or b.waste==""then return nil end
return string.sub(b.waste,-1)elseif from>=2 and from<=5 then
local s=from-2
if count~=1 or b.found[s+1]==0 then return nil end
return G.top_card(s,b.found[s+1])elseif from>=6 and from<=12 then
local u=b.up[from-5]if count<1 or count>#u then return nil end
return string.sub(u,-count)end
return nil
end
function G.move(b,from,count,to)
local aw=aq(b,from,count)if aw==nil or from==to then return false end
local first=string.sub(aw,1,1)if to>=2 and to<=5 then
local s=to-2
if count~=1 or G.suit(first)~=s or G.pos(first)~=b.found[s+1]then return false end
b.found[s+1]=b.found[s+1]+1
elseif to>=6 and to<=12 then
local col=to-5
if not G.fits(first,aK(b,col))then return false end
b.up[col]=b.up[col]..aw
else
return false
end
if from==1 then
b.waste=string.sub(b.waste,1,-2)elseif from<=5 then
b.found[from-1]=b.found[from-1]-1
else
local col=from-5
b.up[col]=string.sub(b.up[col],1,#b.up[col]-count)a_(b,col)end
b.moves,b.stale=b.moves+1,0
return true
end
function G.draw(b)if#b.stock>0 then
local n=min(b.mode==3 and 3 or 1,#b.stock)for k=1,n do b.waste=b.waste..string.sub(b.stock,k,k)end
b.stock=string.sub(b.stock,n+1)elseif#b.waste>0 and(b.recycles==nil or b.recycles>0)then
b.stock=string.reverse(b.waste)b.waste=""if b.recycles~=nil then b.recycles=b.recycles-1 end
else
return false
end
b.moves,b.stale=b.moves+1,b.stale+1
return true
end
function G.to_foundation(b,from)
local aF=aq(b,from,1)if aF==nil then return false end
return G.move(b,from,1,2+G.suit(aF))end
local function ba(bb,i)return bb.board[i]~=nil and bb.board[i].st=="p"end
local function X(gs)
local any=false
for _,i in ipairs(gs.order)do
local b=gs.board[i]if b.st=="p"and N(b)==52 then
b.st="f"gs.fin=gs.fin+1
b.order=gs.fin
gs.ev={"W",i,0}gs.over=true
end
if b.st=="p"then any=true end
end
if not any then gs.over=true end
if gs.over then gs.step,gs.simul,gs.turn,gs.clock="done",false,0,nil end
end
function G.host_new(av,rs,order,bd)av.rng=bd
local mode=rs==2 and 3 or 1
local a0=table.concat(TK.shuffle(TK.deck(1),function(k)return av.rng:int(0,k-1)end))av.board,av.gone,av.fin={},{},0
for _,i in ipairs(order)do av.board[i]=aA(a0,mode)end
av.mode=mode
av.step,av.simul,av.turn="play",true,0
av.clock=#order>1 and G.RACE_CLOCK or G.SOLO_CLOCK
end
function G.host_ask(ag,ah,aB,x,y)if aB=="close"and ah==0 then
if ag.step~="play"then return false,"phase"end
ag.over=true
ag.step,ag.simul,ag.turn,ag.clock="done",false,0,nil
return true
end
local b=ag.board[ah]if ag.step~="play"or b==nil or b.st~="p"then return false,"phase"end
if aB=="d"then
if not G.draw(b)then return false,"stock"end
ag.ev={"d",ah,0}elseif aB=="m"then
local code=floor(tonumber(x)or 0)if not G.move(b,floor(code/100),code%100,floor(tonumber(y)or 0))then return false,"move"end
ag.ev={"m",ah,0}elseif aB=="f"then
if not G.to_foundation(b,floor(tonumber(x)or 0))then return false,"move"end
ag.ev={"m",ah,1}elseif aB=="q"then
b.st="q"ag.ev={"q",ah,0}else
return false,"act"end
X(ag)return true
end
function G.choose(bq,a1)
local b=bq.board[a1]if b==nil or b.st~="p"then return nil end
local function ax(from,count,to)
local copy={down={},up={},found={b.found[1],b.found[2],b.found[3],b.found[4]},waste=b.waste,stock=b.stock,moves=0,stale=0,mode=b.mode}for c=1,7 do copy.down[c],copy.up[c]=b.down[c],b.up[c]end
return G.move(copy,from,count,to)end
local aL=min(b.found[1],b.found[2],b.found[3],b.found[4])for from=1,12 do
if from==1 or from>=6 then
local card=aq(b,from,1)if card~=nil and G.pos(card)==b.found[G.suit(card)+1]and G.pos(card)<=aL+2 then
return"m",from*100+1,2+G.suit(card)end
end
end
for from=6,12 do
local col=from-5
local aM=#b.up[col]if aM>0 then
for to=6,12 do
if to~=from and ax(from,aM,to)then
local first=string.sub(b.up[col],1,1)
local aJ=b.up[to-5]==""and b.down[to-5]==""if b.down[col]~=""and(not aJ or G.pos(first)==12)then return"m",from*100+aM,to end
end
end
end
end
if b.waste~=""then
for to=6,12 do if ax(1,1,to)then return"m",101,to end end
end
for from=6,12 do
local col=from-5
local aN=#b.up[col]if aN>0 and b.down[col]~=""then
for to=6,12 do if to~=from and ax(from,aN,to)then return"m",from*100+aN,to end end
end
end
if#b.stock>0 or(#b.waste>0 and(b.recycles==nil or b.recycles>0))then
if b.stale<=#b.stock+#b.waste+3 then return"d"end
end
return"q"end
function G.host_auto(br,a2)if a2==0 then return br.step=="play"and"close"or nil end
return nil
end
G.host_standin=G.choose
function G.host_leave(aO,aP)aO.gone[aP]=true
local b=aO.board[aP]if b~=nil and b.st=="p"then b.st="q"end
if not aO.over and aO.step=="play"then X(aO)end
end
function G.result(a3)
local rows={}for _,i in ipairs(a3.order)do
local b=a3.board[i]
local score=N(b)*1000+(999-min(b.moves,999))if b.st=="f"then score=score+50000-(b.order or 1)*100 end
if a3.gone[i]then score=score-100000 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(a4,aQ)
local b=a4.board~=nil and a4.board[aQ]or nil
if b==nil or a4.gone[aQ]then return nil end
local aR={}for c=1,7 do aR[c]=tostring(#b.down[c])..":"..b.up[c]end
return table.concat({tostring(b.mode),b.recycles~=nil and tostring(b.recycles)or"-",tostring(#b.stock),b.waste==""and"-"or b.waste,table.concat(b.found,","),table.concat(aR,"/")},"|")end
function G.public(aU)
local ay={}for i=1,G.MOST_SEATS do
local b=aU.board~=nil and aU.board[i]or nil
if b==nil then
ay[i]=""else
local aS={}for s=0,3 do aS[s+1]=G.top_card(s,b.found[s+1])or"-"end
ay[i]=table.concat({b.st,tostring(N(b)),tostring(b.moves),tostring(#b.stock),table.concat(aS)},":")end
end
return table.concat({"L"..tostring(aU.mode or 1),aU.step=="done"and"d"or"p",table.concat(ay,",")},"|")end
function G.read(bf)
local f={}for part in string.gmatch((bf or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<3 or string.sub(f[1],1,1)~="L"then return nil end
local bg={mode=tonumber(string.sub(f[1],2))or 1,step=f[2],seat={}}
local k=0
for entry in string.gmatch(f[3]..",","([^,]*),")do
k=k+1
local st,found,moves,aV,a5=string.match(entry,"^(.):(%d+):(%d+):(%d+):(.-)$")if st~=nil then
bg.seat[k]={st=st,found=tonumber(found)or 0,moves=tonumber(moves)or 0,stock=tonumber(aV)or 0,tops=a5}end
end
return bg
end
function G.parse(s)if s==nil or s==""then return nil end
local f={}for part in string.gmatch(s.."|","([^|]*)|")do f[#f+1]=part end
if#f<6 then return nil end
local b={mode=tonumber(f[1])or 1,recycles=tonumber(f[2]),stock=tonumber(f[3])or 0,waste=f[4]=="-"and""or f[4],found={},down={},up={}}for n in string.gmatch(f[5]..",","(%d+),")do b.found[#b.found+1]=tonumber(n)end
local c=0
for entry in string.gmatch(f[6].."/","([^/]*)/")do
c=c+1
local d,u=string.match(entry,"^(%d+):(.*)$")b.down[c],b.up[c]=tonumber(d)or 0,u or""end
if c<7 or#b.found<4 then return nil end
return b
end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.st=="f"then return OF.lang.t("cleared the deal!")end
if s.st=="q"then return OF.lang.fill("gave up - @ of 52",tostring(s.found))end
return OF.lang.fill("@ of 52",tostring(s.found)).." - "..OF.lang.fill("@ moves",tostring(s.moves))end
function G.status(n,t,i)
local bh=t.vw
if not bh or t.state~="T"then return nil end
local s=bh.seat[i]if s~=nil and s.st=="p"then return OF.lang.t("A lifts and lays, Z to the foundation, Y draws"),"good"end
if s~=nil and s.st=="q"then return OF.lang.t("You gave up - the others play on"),"gold"end
return nil
end
function G.hints(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s~=nil and s.st=="p"then
return{{"Stick",OF.lang.t("Pile")},{"A",OF.lang.t("Lift / lay")},{"Z",OF.lang.t("To foundation")},{"Y",OF.lang.t("Draw")},{"B",OF.lang.t("Put back")}}end
return{}end
local function ai(b,aj,aW)if aj==2 then return 1,1 end
if aj>=3 and aj<=6 then return aj-1,1 end
if aj>=7 then return aj-1,aW or 1 end
return nil
end
function G.input(n,t,i,c,dx,dy,J)
local vw=t.vw
if not vw or t.state~="T"or vw.step~="p"then return end
local s=vw.seat[i]if s==nil or s.st~="p"then return end
local b=G.parse(TT().my_private(n,t))if b==nil then return end
J.pile=U(1,min(13,J.pile or 7))J.depth=U(1,J.depth or 1)
local aG=J.pile>=7
if dx~=0 then
if aG then J.pile=U(7,min(13,J.pile+dx))else J.pile=U(1,min(6,J.pile+dx))end
J.depth=1
end
if dy~=0 then
if aG then
local bi=#b.up[J.pile-6]if dy>0 then
if J.depth<bi then J.depth=J.depth+1 else J.pile,J.depth=min(6,J.pile-6),1 end
else
J.depth=U(1,J.depth-1)end
elseif dy<0 then
J.pile,J.depth=min(13,6+J.pile),1
end
end
if J.pile>=7 then J.depth=U(1,min(U(1,#b.up[J.pile-6]),J.depth))else J.depth=1 end
local now=TT().now()if J.askAt~=nil and now-J.askAt<6 then return end
local function aH(bj,x,y)J.askAt=now
TT().ask(n,bj,x,y)end
if TT().pressed(c,Y_BUTTON or 0x0080)then
J.held=nil
aH("d")elseif TT().pressed(c,B_BUTTON or 0x4000)then
J.held=nil
elseif TT().pressed(c,Z_TRIG or 0x2000)then
local from=ai(b,J.pile,1)if from~=nil and J.pile~=1 and not(J.pile>=3 and J.pile<=6)then aH("f",from)end
J.held=nil
elseif TT().pressed(c,A_BUTTON or 0x8000)then
if J.held==nil then
if J.pile==1 then
aH("d")else
local from,count=ai(b,J.pile,J.depth)if from==1 and b.waste~=""then J.held={from=1,count=1}elseif from~=nil and from>=2 and from<=5 and b.found[from-1]>0 then J.held={from=from,count=1}elseif from~=nil and from>=6 and#b.up[from-5]>0 then J.held={from=from,count=count}end
end
else
local to=ai(b,J.pile,1)
local h=J.held
J.held=nil
if to~=nil and to>=2 and to~=h.from then aH("m",h.from*100+h.count,to)end
end
end
end
function G.props(n,t,D,now)
local bk=t.vw
if not bk then return end
local bu=D.radius(n)for i=1,t.n do
local s=bk.seat[i]if s~=nil and t.seats[i]~=nil then
local sp=TT().seat_spot(n,i)
local bs=TK.chars(s.tops)for k=1,4 do
local a6=string.sub(s.tops,k,k)if a6~="-"and a6~=""then
local x,y,z=D.toward(n,i,bu-70,(k-2.5)*17,0.5)D.card(n,"f"..i.."_"..k,a6,x,y,z,sp.yaw,true,0)end
end
if s.stock>0 then
local x,y,z=D.toward(n,i,bu-70,-62,0.3)D.pile(n,"st"..i,s.stock,x,y,z,sp.yaw,nil)end
end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="d"then D.play(n,"card")elseif e.kind=="m"then D.play(n,"card")elseif e.kind=="q"then D.play(n,"knock")elseif(e.kind=="W"or e.kind=="G")and t.vw then
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil then D.react_seat(t,k,s.st=="f")end
end
if e.kind=="W"then D.play(n,"win")end
end
end
local function ad(H2,D,bt,x,y,w,bl,a7)
local h=floor(w*180/128)if bl then H2.rect(x-3,y-3,w+6,h+6,a7 and"accent"or D.GOLD,255)end
D.hud_card(H2,bt,x,y,w,255,0,false)return h
end
local aC={"S","H","D","C"}
function G.hud(n,t,i,R,sw,sh,D)
local a8=t.vw
if not a8 then return end
local s=a8.seat[i]
local aa=TT().selection(n)or{}
local b=G.parse(TT().my_private(n,t))
local top=floor(sh*0.085)
local line=0
for k=1,t.n do
local o=a8.seat[k]if o~=nil and t.seats[k]~=nil and k~=i then
R.text(TT().name_of(t.seats[k]).."  "..tostring(o.found).."/52"..(o.st=="f"and" !"or(o.st=="q"and" x"or"")),sw-230,top+line*20,"body",o.st=="p"and"ink"or"gold",255,"left")line=line+1
end
end
if s==nil or b==nil then return end
local P=floor(U(34,min(66,(sw*0.8)/7-8)))
local ch=floor(P*180/128)
local aZ=floor(P*0.16)
local x0=floor(sw/2-(7*P+6*aZ)/2)
local function T(k)return x0+(k-1)*(P+aZ)end
local y0=top
local al=function(p)return aa.pile==p end
if b.stock>0 then
ad(R,D,nil,T(1),y0,P,al(1))R.text_mid(tostring(b.stock),T(1)+P/2,y0+ch/2,"body","paper",255,"center")else
R.rect(T(1),y0,P,ch,{40,60,50},130)if al(1)then R.rect(T(1)-3,y0-3,P+6,4,D.GOLD,255)end
if#b.waste>0 and(b.recycles==nil or b.recycles>0)then
R.text_mid(OF.lang.t("again"),T(1)+P/2,y0+ch/2,"body","ink",255,"center")end
end
if b.waste~=""then
local ao=min(#b.waste,b.mode==3 and 3 or 1)for k=1,ao do
local c=string.sub(b.waste,#b.waste-ao+k,#b.waste-ao+k)
local aI=k==ao
ad(R,D,c,T(2)+(k-1)*floor(P*0.3),y0,P,aI and al(2),aI and aa.held~=nil and aa.held.from==1)end
elseif al(2)then
R.rect(T(2)-3,y0-3,P+6,4,D.GOLD,255)end
for f=1,4 do
local aE=2+f
local x=T(3+f)
local card=G.top_card(f-1,b.found[f])if card~=nil then
ad(R,D,card,x,y0,P,al(aE),aa.held~=nil and aa.held.from==aE-1)else
R.rect(x,y0,P,ch,{40,60,50},130)R.text_mid(aC[f],x+P/2,y0+ch/2,"body","ink",255,"center")if al(aE)then R.rect(x-3,y0-3,P+6,4,D.GOLD,255)end
end
end
local y1=y0+ch+16
local ap=sh-R.MARGIN-y1-56
for col=1,7 do
local x=T(col)
local ae,am=b.down[col],b.up[col]
local O=9
local ab=26
local need=ae*O+(#am-1)*ab+ch
if need>ap then
ab=U(11,floor((ap-ch-ae*O)/U(1,#am-1)))if ae*O+(#am-1)*ab+ch>ap then O=U(4,floor((ap-ch-(#am-1)*ab)/U(1,ae)))end
end
local y=y1
for _=1,ae do
ad(R,D,nil,x,y,P,false)y=y+O
end
local aT=6+col
if#am==0 then
R.rect(x,y,P,ch,{40,60,50},110)if al(aT)then R.rect(x-3,y-3,P+6,4,D.GOLD,255)end
end
for k=1,#am do
local ak=#am-k+1
local az=aa.held~=nil and aa.held.from==5+col and ak<=aa.held.count
local a9=al(aT)and((aa.held==nil and ak<=(aa.depth or 1))or(aa.held~=nil and ak==1))
local aX=az and-10 or 0
ad(R,D,string.sub(am,k,k),x,y+aX,P,a9 or az,az)y=y+ab
end
end
local say=OF.lang.fill("@ of 52",tostring(s.found)).."  -  "..OF.lang.fill("@ moves",tostring(s.moves))if b.mode==3 then say=say.."  -  "..OF.lang.t("draw three")end
if s.st=="f"then say=OF.lang.t("You cleared the deal!")elseif s.st=="q"then say=OF.lang.t("You gave up")end
D.line(R,say,floor(sh-R.MARGIN-44),sw,s.st=="f"and"gold"or nil)end
G.DEF={key="solitaire",name="Solitaire",family="card",order=46,seats={1,6},thumb="solitaire",blurb="Klondike - alone, or a race on one deal",venues={palace=true,mode=true},loose=true,simultaneous=true,clock={turn=600},rulesets={{key="classic",name="Draw one",clock=600,sheet={"Klondike patience. One player: solo. Several: a RACE - everybody plays the same deal at once, first to clear wins.","Seven columns (1-7 cards, the top face up), a stock, a waste, four foundations (ace up to king, by suit).","Build columns down in alternating colours; a run moves as one; only a king goes to an empty column.","Stick picks a pile, A lifts and lays, Z sends a card to its foundation, Y draws (the waste recycles), B puts it back.","Race: at 10 minutes the most cards on the foundations win, then the fewest moves. Solo: 20 minutes. Hold B to give up.",}},{key="three",name="Draw three",clock=600,sheet={"The same patience, harder: draw three cards at a time (the top one is playable); the waste recycles 3 times.","Alone or as a race on one deal: first to clear all 52 wins, else the most on the foundations at 10 minutes.","Stick picks a pile, A lifts and lays, Z to the foundation, Y draws, B puts it back.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
