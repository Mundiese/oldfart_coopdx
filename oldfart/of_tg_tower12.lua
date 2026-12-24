OF=OF or{}
OF.tgtower=OF.tgtower or{}
local G=OF.tgtower
local function P()return OF.ttcore end
local function DK()return OF.tgdecks end
local TK=OF.tablekit
local floor,av,min=math.floor,math.max,math.min
G.HAND=5
G.MASON=12
G.MOST_SEATS=6
G.STOCK={classic={30,20},quick={15,10}}G.SRC_STOCK,G.SRC_YARD=10,11
local aG="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function ag(id)return string.sub(aG,id+1,id+1)end
local function aH(ch)if ch==nil or ch==""or ch=="-"then return nil end
local k=string.find(aG,ch,1,true)return k~=nil and k-1 or nil
end
G.ch_of,G.id_of=ag,aH
function G.value(bH)
local id=aH(bH)if id==nil then return nil end
return id==G.MASON and 0 or id+1
end
function G.fits_build(bI,count)
local v=G.value(bI)if v==nil or count>=12 then return false end
return v==0 or v==count+1
end
function G.fits_yard_neat(bJ,top)
local v,t=G.value(bJ),G.value(top)if v==nil then return false end
if t==nil or v==0 or t==0 then return true end
return v==t or v==t-1
end
function G.deck()
local out={}for v=0,11 do for _=1,12 do out[#out+1]=ag(v)end end
for _=1,18 do out[#out+1]=ag(G.MASON)end
return out
end
local function a7(aF)if#aF.deck==0 and#aF.stash>0 then
aF.deck=TK.shuffle(aF.stash,function(k)return aF.rng:int(0,k-1)end)aF.stash={}end
return table.remove(aF.deck)end
local function aa(bs,i)return bs.hand[i]~=nil and not bs.gone[i]end
local function R(bt)
local c=0
for _,i in ipairs(bt.order)do if aa(bt,i)then c=c+1 end end
return c
end
local function ad(aM,from)
local at=0
for k,i in ipairs(aM.order)do if i==from then at=k end end
for step=1,#aM.order do
local i=aM.order[(at-1+step)%#aM.order+1]if aa(aM,i)then return i end
end
return nil
end
local function aC(aV,i)while#aV.hand[i]<G.HAND do
local bu=a7(aV)if bu==nil then break end
aV.hand[i]=aV.hand[i]..bu
end
end
local function T(a8,i)a8.turn=i or 0
a8.built=false
if i~=nil and i~=0 then aC(a8,i)end
end
local function a4(aW,aD)aW.winner=aD
aW.turn=0
aW.ev={"W",aD or 0,0}aW.over=true
end
function G.host_new(U,rs,order,a5)U.rng,U.rs=a5,rs or 1
U.hand,U.gone,U.stock,U.yard={},{},{},{}U.stash,U.build={},{{},{},{},{}}U.deck=TK.shuffle(G.deck(),function(k)return a5:int(0,k-1)end)
local sizes=U.rs==2 and G.STOCK.quick or G.STOCK.classic
local size=#order<=4 and sizes[1]or sizes[2]for _,i in ipairs(order)do
U.hand[i],U.stock[i],U.yard[i]="",{},{{},{},{},{}}end
for _=1,size do
for _,i in ipairs(order)do U.stock[i][#U.stock[i]+1]=table.remove(U.deck)end
end
T(U,order[1])end
local function source(aX,aw,x)x=floor(tonumber(x)or 0)
local hand=aX.hand[aw]if x>=1 and x<=9 then
if x>#hand then return nil end
return string.sub(hand,x,x),function()aX.hand[aw]=string.sub(hand,1,x-1)..string.sub(hand,x+1)end
elseif x==G.SRC_STOCK then
local st=aX.stock[aw]if#st==0 then return nil end
return st[#st],function()table.remove(st)end
elseif x>=G.SRC_YARD and x<=G.SRC_YARD+3 then
local aY=aX.yard[aw][x-G.SRC_YARD+1]if#aY==0 then return nil end
return aY[#aY],function()table.remove(aY)end
end
return nil
end
local function build(am,ah,x,y)
local b=am.build[floor(tonumber(y)or 0)]if b==nil then return false,"build"end
local a9,take=source(am,ah,x)if a9==nil then return false,"source"end
if not G.fits_build(a9,#b)then return false,"fits"end
take()b[#b+1]=a9
am.built,am.idle=true,0
am.ev={"b",ah,#b}if#b>=12 then
for _,c in ipairs(b)do table.insert(am.stash,c)end
am.build[floor(tonumber(y))]={}end
if#am.stock[ah]==0 then
a4(am,ah)return true
end
if#am.hand[ah]==0 then aC(am,ah)end
return true
end
local function ai(ba,aN,bK,bw)if ba.rs~=3 then return true end
if G.fits_yard_neat(bK,bw[#bw])then return true end
local hand=ba.hand[aN]for k=1,#hand do
for _,y2 in ipairs(ba.yard[aN])do
if G.fits_yard_neat(string.sub(hand,k,k),y2[#y2])then return false end
end
end
return true
end
local function aE(ap)if ap.built or#ap.deck>0 or#ap.stash>0 then
ap.idle=0
return false
end
ap.idle=(ap.idle or 0)+1
if ap.idle<2*R(ap)then return false end
ap.turn=0
ap.over=true
return true
end
local function ae(bb,bd)if aE(bb)then return end
T(bb,ad(bb,bd))end
local function aO(aK,aj,x,y)
local k=floor(tonumber(x)or 0)
local hand=aK.hand[aj]
local aZ=aK.yard[aj][floor(tonumber(y)or 0)]if aZ==nil then return false,"yard"end
if k<1 or k>#hand then return false,"card"end
local bf=string.sub(hand,k,k)if not ai(aK,aj,bf,aZ)then return false,"neat"end
aK.hand[aj]=string.sub(hand,1,k-1)..string.sub(hand,k+1)aZ[#aZ+1]=bf
aK.ev={"d",aj,G.value(bf)}ae(aK,aj)return true
end
local function X(a_,ax,k)
local bg=string.sub(a_.hand[ax],k,k)
local ay=a_.yard[ax]for y,a0 in ipairs(ay)do if#a0>0 and a0[#a0]==bg and ai(a_,ax,bg,a0)then return y end end
for y,bL in ipairs(ay)do if#bL==0 then return y end end
for y,bM in ipairs(ay)do if ai(a_,ax,bg,bM)then return y end end
return nil
end
local function al(bz,aP)
local hand=bz.hand[aP]
local best,aI=nil,-1
for k=1,#hand do
local v=G.value(string.sub(hand,k,k))if v==0 then v=-0.5 end
if v>aI and X(bz,aP,k)~=nil then best,aI=k,v end
end
return best
end
function G.host_ask(gs,N,aJ,x,y)if gs.turn~=N or not aa(gs,N)then return false,"turn"end
if aJ=="build"then return build(gs,N,x,y)elseif aJ=="yard"then return aO(gs,N,x,y)elseif aJ=="pass"then
if#gs.hand[N]>0 then return false,"pass"end
gs.ev={"d",N,0}ae(gs,N)return true
elseif aJ=="auto"then
local bh=gs.stock[N]if#bh>0 then
for b=1,4 do
if G.fits_build(bh[#bh],#gs.build[b])then
build(gs,N,G.SRC_STOCK,b)if gs.over then return true end
break
end
end
end
local k=al(gs,N)if k==nil then
gs.ev={"d",N,0}ae(gs,N)return true
end
return aO(gs,N,k,X(gs,N,k))end
return false,"act"end
function G.host_auto(bN,aQ)if bN.turn~=aQ or aQ==0 then return nil end
return"auto"end
function G.host_standin(aq,ak)if aq.turn~=ak then return nil end
local bA=aq.stock[ak]
local top=bA[#bA]for b=1,4 do
if top~=nil and G.fits_build(top,#aq.build[b])then return"build",G.SRC_STOCK,b end
end
for y,yd in ipairs(aq.yard[ak])do
for b=1,4 do
if#yd>0 and G.value(yd[#yd])~=0 and G.fits_build(yd[#yd],#aq.build[b])then return"build",G.SRC_YARD+y-1,b end
end
end
local hand=aq.hand[ak]for k=1,#hand do
local bB=string.sub(hand,k,k)for b=1,4 do
if G.value(bB)~=0 and G.fits_build(bB,#aq.build[b])then return"build",k,b end
end
end
local tv=G.value(top)for k=1,#hand do
if G.value(string.sub(hand,k,k))==0 and tv~=nil and tv>0 then
for b=1,4 do if#aq.build[b]+2==tv then return"build",k,b end end
end
end
local k=al(aq,ak)if k==nil then return"pass"end
return"yard",k,X(aq,ak,k)end
function G.host_leave(ab,O)
local aL=ab.turn==O
local back={}for k=1,#(ab.hand[O]or"")do back[#back+1]=string.sub(ab.hand[O],k,k)end
for _,c in ipairs(ab.stock[O]or{})do back[#back+1]=c end
for _,bO in ipairs(ab.yard[O]or{})do for _,c in ipairs(bO)do back[#back+1]=c end end
for _,c in ipairs(back)do table.insert(ab.deck,1,c)end
ab.gone[O]=true
ab.stock[O],ab.yard[O]={},{{},{},{},{}}if ab.over then return end
if R(ab)==1 then
for _,i in ipairs(ab.order)do if aa(ab,i)then return a4(ab,i)end end
elseif aL then
T(ab,ad(ab,O))end
end
function G.result(a1)
local rows={}for _,i in ipairs(a1.order)do
local score=-#(a1.stock[i]or{})if a1.gone[i]then score=-9999 end
if i==a1.winner then score=1 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bi,aR)if bi.hand==nil or bi.gone[aR]then return nil end
return bi.hand[aR]end
function G.public(az)
local b={}for k=1,4 do b[k]=tostring(#az.build[k])end
local aA={}for i=1,G.MOST_SEATS do
if az.hand[i]~=nil and not az.gone[i]then
local bj=az.stock[i]
local aS,counts={},{}for y=1,4 do
local bk=az.yard[i][y]aS[y]=bk[#bk]or"-"counts[y]=tostring(#bk)end
aA[i]=table.concat({tostring(#bj),bj[#bj]or"-",table.concat(aS),table.concat(counts,"."),tostring(#az.hand[i])},":")else
aA[i]=""end
end
return table.concat({"T"..table.concat(b,","),tostring(#az.deck+#az.stash),table.concat(aA,","),tostring(az.winner or 0)},"|")end
function G.read(bC)
local f={}for part in string.gmatch((bC or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<4 or string.sub(f[1],1,1)~="T"then return nil end
local bl={build={},pile=tonumber(f[2])or 0,seat={},winner=tonumber(f[4])or 0}
local k=0
for c in string.gmatch(string.sub(f[1],2)..",","([^,]*),")do
k=k+1
bl.build[k]=tonumber(c)or 0
end
k=0
for row in string.gmatch(f[3]..",","([^,]*),")do
k=k+1
local sc,top,bn,counts,hc=string.match(row,"^(%d+):(.):(....):([%d%.]+):(%d+)$")if sc~=nil then
local s={stock=tonumber(sc),top=top~="-"and top or nil,yards={},ycount={},hand=tonumber(hc)}for y=1,4 do
local bD=string.sub(bn,y,y)s.yards[y]=bD~="-"and bD or nil
end
local y=0
for c in string.gmatch(counts..".","(%d+)%.")do
y=y+1
s.ycount[y]=tonumber(c)end
bl.seat[k]=s
end
end
return bl
end
local function aB(count)return count>0 and ag(count-1)or nil end
function G.seat_word(t,i)
local bo=t.vw
if not bo then return nil end
local s=bo.seat[i]if s==nil then return nil end
if bo.winner==i then return OF.lang.t("tower built!")end
return OF.lang.fill("@ in stock",tostring(s.stock))end
function G.status(n,t,i)
local bP=t.vw
if not bP or t.state~="T"or t.turn~=i then return nil end
return OF.lang.t("Your turn - build up, then lay a card on a yard"),"good"end
local function sources(bQ,i,hand)
local out={}for k=1,#hand do out[#out+1]={x=k,ch=string.sub(hand,k,k),hand=true}end
local s=bQ.seat[i]if s~=nil then
if s.top~=nil then out[#out+1]={x=G.SRC_STOCK,ch=s.top,stock=true}end
for y=1,4 do
if s.yards[y]~=nil then out[#out+1]={x=G.SRC_YARD+y-1,ch=s.yards[y],yard=y}end
end
end
return out
end
function G.hints(t,i)
local bR=t.vw
if not bR or t.turn~=i then return{}end
local n=P().my_seat()
local bE=n~=nil and P().selection(n)or{}if bE.src~=nil then
return{{"Stick",OF.lang.t("Build or yard")},{"A",OF.lang.t("Put it there")},{"B",OF.lang.t("Back")}}end
return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Take it")},{"Z",OF.lang.t("Turn's end for me")}}end
local function targets(src)
local out={1,2,3,4}if src~=nil and src.hand then for y=1,4 do out[#out+1]=4+y end end
return out
end
function G.input(n,t,i,c,dx,dy,J)
local bp=t.vw
if not bp or t.state~="T"or t.turn~=i then
J.src=nil
return
end
local hand=P().my_private(n,t)
local list=sources(bp,i,hand)if#list==0 then
if P().pressed(c,A_BUTTON or 0x8000)or P().pressed(c,Z_TRIG or 0x2000)then P().move(n,t,"pass")end
return
end
J.cur=av(1,min(#list,J.cur or 1))if J.src~=nil then
local tg=targets(J.src)J.tgt=av(1,min(#tg,J.tgt or 1))if dx~=0 then J.tgt=(J.tgt-1+dx)%#tg+1 end
if P().pressed(c,A_BUTTON or 0x8000)then
local to=tg[J.tgt]if to<=4 then P().move(n,t,"build",J.src.x,to)else P().move(n,t,"yard",J.src.x,to-4)end
J.src=nil
elseif P().pressed(c,B_BUTTON or 0x4000)then
J.src=nil
end
return
end
if dx~=0 then J.cur=(J.cur-1+dx)%#list+1 end
if P().pressed(c,A_BUTTON or 0x8000)then
J.src=list[J.cur]J.tgt=1
for b=1,4 do
if G.fits_build(J.src.ch,bp.build[b]or 0)then J.tgt=b break end
end
elseif P().pressed(c,Z_TRIG or 0x2000)then
P().move(n,t,"auto")end
end
function G.props(n,t,D,now)
local a2=t.vw
if not a2 then return end
local c=P().spot(n)
local x,y,z=D.toward(n,-1,0,-40,0.4)DK().pile(n,"draw","tw",min(a2.pile,40),x,y,z,c.yaw,nil)for b=1,4 do
local aT=a2.build[b]or 0
if aT>0 then
local bS,by,bT=D.toward(n,-1,0,-16+(b-1)*18,0.4)
local face={}for k=av(1,aT-2),aT do face[#face+1]=ag(k-1)end
DK().faceup(n,"b"..b.."_","tw",face,bS,by,bT,c.yaw,3)end
end
local bU=D.radius(n)for i=1,t.n do
local s=a2.seat[i]if t.seats[i]~=nil and s~=nil then
local sp=P().seat_spot(n,i)
local sx,sy,sz=D.toward(n,i,bU-70,-34,0.4)DK().pile(n,"st"..i,"tw",av(0,s.stock-1),sx,sy,sz,sp.yaw,nil)if s.top~=nil then
local h=TK.pile_height(av(1,s.stock),av(1,s.stock))DK().card(n,"stt"..i,"tw",s.top,sx,sy+h,sz,sp.yaw,true,0)end
for a3=1,4 do
if s.yards[a3]~=nil then
local yx,yy,yz=D.toward(n,i,bU-70,-14+(a3-1)*14,0.4)DK().card(n,"y"..i.."_"..a3,"tw",s.yards[a3],yx,yy,yz,sp.yaw,true,0)end
end
D.seat_hand(n,i,s.hand or 0,false,5,-15,"tw")end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="b"or e.kind=="d"then D.play(n,"card")elseif e.kind=="G"and t.vw and t.vw.winner>0 then
for k=1,t.n do
if t.vw.seat[k]~=nil then D.react_seat(t,k,k==t.vw.winner)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local ao=P().selection(n)or{}
local mine=t.state=="T"and t.turn==i
local top=floor(sh*0.11)
local w=44
local x0=floor(sw/2-(4*(w+10)-10)/2)
local bq=(mine and ao.src~=nil)and targets(ao.src)[ao.tgt or 1]or nil
for b=1,4 do
local bx=x0+(b-1)*(w+10)
local face=aB(vw.build[b]or 0)
local h=floor(w*180/128)if face~=nil then
DK().hud_card(H2,"tw",face,bx,top,w,255)else
H2.rect(bx,top,w,h,D.CARD_INK,150)H2.text("1",bx+w/2-4,top+h/2-10,"body","paper",200,"left")end
if bq==b then H2.rect(bx,top+h+6,w,6,D.GOLD,255)end
end
D.line(H2,OF.lang.fill("Builds - draw pile @",tostring(vw.pile)),top+76,sw,"gold")
local s=vw.seat[i]if s==nil then return end
local hand=P().my_private(n,t)
local list=sources(vw,i,hand)
local base=floor(sh-H2.MARGIN-150)
local cw=42
local count=#hand+1+4
local step=cw+8
local x=floor(sw/2-(count*step)/2)
local a6=(mine and ao.src==nil)and list[ao.cur or 1]or ao.src
local function at(k,bF,xx,label,aU)
local br=(a6~=nil and a6.x==k)and 14 or 0
local h=floor(cw*180/128)if bF~=nil then
DK().hud_card(H2,"tw",bF,xx,base,cw,255,br)else
H2.rect(xx,base,cw,h,D.CARD_INK,110)end
if label~=nil then H2.text(label,xx,base+h+4,"body","paper",220,"left")end
if aU then H2.rect(xx,base+h+24,cw,6,D.GOLD,255)end
end
for k=1,#hand do at(k,string.sub(hand,k,k),x+(k-1)*step)end
local bG=x+#hand*step+12
at(G.SRC_STOCK,s.top,bG,OF.lang.fill("stock @",tostring(s.stock)))for y=1,4 do
at(G.SRC_YARD+y-1,s.yards[y],bG+y*step+12,OF.lang.fill("yard @",tostring(s.ycount[y]or 0)),bq~=nil and bq==4+y)end
if vw.winner>0 and t.seats[vw.winner]~=nil then
D.line(H2,OF.lang.fill("@ emptied the tower stock",P().name_of(t.seats[vw.winner])),base-48,sw,vw.winner==i and"gold"or nil)elseif mine and ao.src~=nil then
D.line(H2,OF.lang.t("Onto a build (the next number) - or a yard to end the turn"),base-48,sw,"accent","accent")end
end
G.DEF={key="tower12",name="Twelve Tower",family="card",order=8,seats={2,6},thumb="tower12",blurb="build the middle piles from 1 to 12 - first to empty their tower stock wins",venues={palace=true,mode=true},clock={turn=900},rulesets={{key="classic",name="Classic",clock=900,sheet={"2-6 players. Your tower stock: 30 cards (20 with 5-6 players), its top card open. Four yards each.","Your turn: the hand fills up to five. Then put cards on the four builds in the middle (stick, A, A).","A build starts at 1 and climbs one number at a time to 12. A Mason is any number.","Take from your hand, the stock's open top or a yard's top. Empty hand: five new cards.","End the turn: one hand card onto one of your yards. A full build goes back under the pile.","The first empty stock wins; the rest by cards left in stock. 30 s a turn (Z: let it end for you).",}},{key="quick",name="Quick",clock=900,sheet={"As Classic with a short stock: 15 cards (10 with 5-6 players).","Builds climb 1 to 12, a Mason is any number; end your turn with a card on a yard.","The first empty stock wins. 30 s a turn.",}},{key="variant",name="Neat yards",clock=900,sheet={"As Classic, but a yard only takes the same number as its top or one lower.","An empty yard takes anything; a Mason goes anywhere. If no hand card fits a yard, any yard will do.","The first empty stock wins. 30 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
