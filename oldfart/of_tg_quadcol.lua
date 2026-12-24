OF=OF or{}
OF.tgquad=OF.tgquad or{}
local G=OF.tgquad
local function TT()return OF.ttcore end
local function DK()return OF.tgdecks end
local TK=OF.tablekit
local floor,bf,min=math.floor,math.max,math.min
G.HAND,G.HAND_QUICK=7,5
G.PENALTY=2
G.MOST_SEATS=6
G.HOP,G.TURN,G.TWO=10,11,12
G.CROWN,G.CROWN4=52,53
G.COLOUR_WORDS={[0]="Ruby","Saffron","Jade","Royal"}G.TONE={[0]={178,30,58},{230,156,24},{18,128,104},{52,70,168}}
local aG="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function aw(id)return string.sub(aG,id+1,id+1)end
local function P(ch)if ch==nil or ch==""then return nil end
local k=string.find(aG,ch,1,true)return k~=nil and k-1 or nil
end
G.ch_of,G.id_of=aw,P
local function U(id)return(id~=nil and id<52)and floor(id/13)or nil end
local function aa(id)if id==nil then return nil end
if id>=52 then return id end
return id%13
end
G.colour_of,G.kind_of=U,aa
function G.points(id)
local k=aa(id)if k==nil then return 0 end
if k>=52 then return 50 end
if k>=10 then return 20 end
return k
end
function G.deck()
local out={}for c=0,3 do
out[#out+1]=c*13
for k=1,12 do
out[#out+1]=c*13+k
out[#out+1]=c*13+k
end
end
for _=1,4 do
out[#out+1]=G.CROWN
out[#out+1]=G.CROWN4
end
return out
end
function G.fits(id,top,aO,a0,ay)if id==nil then return false end
if(a0 or 0)>0 then
if ay==G.CROWN4 then return id==G.CROWN4 end
return id<52 and aa(id)==G.TWO
end
if id>=52 then return true end
if U(id)==aO then return true end
local tk=aa(top)return tk~=nil and tk<52 and aa(id)==tk
end
function G.crown4_ok(hand,aP)for k=1,#(hand or"")do
if U(P(string.sub(hand,k,k)))==aP then return false end
end
return true
end
local function sorted(list)
local aH={}for _,br in ipairs(list)do aH[#aH+1]=P(br)end
table.sort(aH)
local out={}for k,id in ipairs(aH)do out[k]=aw(id)end
return table.concat(out)end
local function add(hand,bs)return sorted(TK.chars((hand or"")..bs))end
local function aE(az)if#az.deck==0 then
if#az.pile<=1 then return nil end
local top=table.remove(az.pile)az.deck=TK.shuffle(az.pile,function(k)return az.rng:int(0,k-1)end)az.pile={top}end
return table.remove(az.deck)end
local function ae(bg,i)return bg.hand[i]~=nil and not bg.gone[i]end
local function ad(bh)
local c=0
for _,i in ipairs(bh.order)do if ae(bh,i)then c=c+1 end end
return c
end
local function J(aQ,from,skip)
local at=0
local count=#aQ.order
for k,i in ipairs(aQ.order)do if i==from then at=k end end
local found=0
for step=1,count*2 do
local i=aQ.order[((at-1+step*aQ.dir)%count+count)%count+1]if ae(aQ,i)then
found=found+1
if found>(skip or 0)then return i end
end
end
return nil
end
G.next_player=J
local function N(bi,i)bi.turn=i or 0
bi.drewCh=nil
end
local function a3(aR,aA)aR.winner=aA
aR.turn=0
aR.solo=0
aR.ev={"W",aA or 0,0}aR.over=true
end
local function give(a8,i,count)for _=1,count do
local bj=aE(a8)if bj==nil then break end
a8.hand[i]=add(a8.hand[i],bj)end
end
local function aK(av)if#av.deck>0 or#av.pile>1 then
av.stuck=0
return false
end
av.stuck=(av.stuck or 0)+1
if av.stuck<2*ad(av)then return false end
av.turn=0
av.solo=0
av.over=true
return true
end
function G.host_new(gs,rs,order,a4)gs.rng,gs.rs=a4,rs or 1
gs.hand,gs.gone={},{}gs.dir,gs.stack,gs.solo=1,0,0
gs.simul=true
local bk=TK.shuffle(G.deck(),function(k)return a4:int(0,k-1)end)gs.deck={}for k,id in ipairs(bk)do gs.deck[k]=aw(id)end
gs.pile={}for _,i in ipairs(order)do gs.hand[i]=""end
local a9=gs.rs==2 and G.HAND_QUICK or G.HAND
for _,i in ipairs(order)do
local got={}for _=1,a9 do got[#got+1]=aE(gs)end
gs.hand[i]=sorted(got)end
for _=1,#gs.deck do
local ba=table.remove(gs.deck)if aa(P(ba))<=9 then
gs.pile={ba}break
end
table.insert(gs.deck,1,ba)end
gs.colour=U(P(gs.pile[1]))N(gs,order[1])end
function G.best_colour(hand)
local aI={[0]=0,0,0,0}for k=1,#(hand or"")do
local c=U(P(string.sub(hand,k,k)))if c~=nil then aI[c]=aI[c]+1 end
end
local best=0
for c=1,3 do if aI[c]>aI[best]then best=c end end
return best
end
local function play(O,T,k,y)
local hand=O.hand[T]
local bb=string.sub(hand,k,k)
local id=P(bb)
local top=P(O.pile[#O.pile])if id==nil then return false,"card"end
if O.drewCh~=nil and bb~=O.drewCh then return false,"drawn"end
if not G.fits(id,top,O.colour,O.stack,O.stackKind)then return false,"fits"end
if id==G.CROWN4 and(O.stack or 0)==0 and not G.crown4_ok(hand,O.colour)then return false,"crown4"end
O.hand[T]=string.sub(hand,1,k-1)..string.sub(hand,k+1)O.pile[#O.pile+1]=bb
O.drewCh=nil
O.stuck=0
local named=floor(tonumber(y)or-1)
local calls=named>=4
named=named>=0 and named%4 or-1
if id>=52 then
O.colour=named>=0 and named or G.best_colour(O.hand[T])else
O.colour=U(id)end
O.ev={"c",T,id}if#O.hand[T]==0 then return true,a3(O,T)end
if#O.hand[T]==1 then
if calls then
O.ev={"y",T,id}else
O.solo=T
end
end
local kind=aa(id)
local aS=O.rs==3
if kind==G.HOP then
N(O,J(O,T,1))elseif kind==G.TURN then
O.dir=-O.dir
N(O,J(O,T,ad(O)==2 and 1 or 0))elseif kind==G.TWO or kind==G.CROWN4 then
local take=kind==G.TWO and 2 or 4
if aS then
O.stack=(O.stack or 0)+take
O.stackKind=kind
N(O,J(O,T))else
local aB=J(O,T)if aB~=nil then give(O,aB,take)end
N(O,J(O,T,1))end
else
N(O,J(O,T))end
return true
end
function G.host_ask(ag,ah,aT,x,y)if not ae(ag,ah)or ag.over then return false,"seat"end
if aT=="solo"then
if ag.solo~=ah then return false,"solo"end
ag.solo=0
ag.ev={"y",ah,0}return true
elseif aT=="caught"then
if ag.solo==0 or ag.solo==ah or not ae(ag,ag.solo)then return false,"catch"end
local late=ag.solo
ag.solo=0
give(ag,late,G.PENALTY)ag.ev={"k",ah,late}return true
end
if ag.turn~=ah then return false,"turn"end
local ap=ag.solo
local ok,why=G.turn_act(ag,ah,aT,x,y)if ok and ap~=0 and ap~=ah and ag.solo==ap then ag.solo=0 end
return ok,why
end
function G.turn_act(X,ab,aC,x,y)if aC=="play"then
local k=floor(tonumber(x)or 0)if k<1 or k>#X.hand[ab]then return false,"card"end
return play(X,ab,k,y)elseif aC=="draw"or aC=="drawpass"then
if X.drewCh~=nil then return false,"drew"end
if(X.stack or 0)>0 then
give(X,ab,X.stack)X.ev={"t",ab,X.stack}X.stack,X.stackKind=0,nil
N(X,J(X,ab))return true
end
local got=aE(X)X.ev={"t",ab,got~=nil and 1 or 0}if got==nil then
if aK(X)then return true end
N(X,J(X,ab))return true
end
X.hand[ab]=add(X.hand[ab],got)
local id=P(got)
local fits=G.fits(id,P(X.pile[#X.pile]),X.colour,0,nil)and(id~=G.CROWN4 or G.crown4_ok(X.hand[ab],X.colour))if aC=="drawpass"or not fits then
N(X,J(X,ab))else
X.drewCh=got
end
return true
elseif aC=="pass"then
if X.drewCh==nil then return false,"pass"end
N(X,J(X,ab))return true
end
return false,"act"end
function G.host_auto(bl,aU)if bl.turn~=aU or aU==0 then return nil end
if bl.drewCh~=nil then return"pass"end
return"drawpass"end
function G.host_standin(ao,aV)if ao.turn~=aV then return nil end
local hand=ao.hand[aV]or""
local top=P(ao.pile[#ao.pile])
local best,aj=nil,nil
for k=1,#hand do
local bn=string.sub(hand,k,k)
local id=P(bn)if(ao.drewCh==nil or bn==ao.drewCh)and G.fits(id,top,ao.colour,ao.stack,ao.stackKind)and(id~=G.CROWN4 or(ao.stack or 0)>0 or G.crown4_ok(hand,ao.colour))then
if best==nil or(best>=52 and id<52)then best,aj=id,k end
end
end
if aj~=nil then
local left=string.sub(hand,1,aj-1)..string.sub(hand,aj+1)return"play",aj,G.best_colour(left)+4
end
if ao.drewCh~=nil then return"pass"end
return"draw"end
function G.host_leave(ai,ak)
local aL=ai.turn==ak
for k=1,#(ai.hand[ak]or"")do table.insert(ai.deck,1,string.sub(ai.hand[ak],k,k))end
ai.gone[ak]=true
if ai.solo==ak then ai.solo=0 end
if ai.over then return end
if ad(ai)==1 then
for _,i in ipairs(ai.order)do if ae(ai,i)then return a3(ai,i)end end
elseif aL then
ai.stack,ai.stackKind=0,nil
N(ai,J(ai,ak))end
end
function G.result(a1)
local rows={}for _,i in ipairs(a1.order)do
local aW=0
local hand=a1.hand[i]or""for k=1,#hand do aW=aW+G.points(P(string.sub(hand,k,k)))end
local score=-aW
if a1.gone[i]then score=-9999 end
if i==a1.winner then score=1 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bd,aX)if bd.hand==nil or bd.gone[aX]then return nil end
return bd.hand[aX]end
function G.public(al)
local counts={}for i=1,G.MOST_SEATS do
counts[i]=(al.hand[i]~=nil and not al.gone[i])and tostring(#al.hand[i])or""end
return table.concat({"Q"..(al.pile[#al.pile]or""),tostring(al.colour or 0),al.dir==1 and"1"or"0",tostring(al.stack or 0),al.drewCh~=nil and"1"or"0",tostring(al.solo or 0),table.concat(counts,","),tostring(al.winner or 0),tostring(#al.deck),tostring(al.stackKind or 0)},"|")end
function G.read(bo)
local f={}for part in string.gmatch((bo or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<10 or string.sub(f[1],1,1)~="Q"then return nil end
local bp={top=string.sub(f[1],2,2),colour=tonumber(f[2])or 0,dir=f[3]=="1"and 1 or-1,stack=tonumber(f[4])or 0,drew=f[5]=="1",solo=tonumber(f[6])or 0,count={},winner=tonumber(f[8])or 0,pile=tonumber(f[9])or 0,stackKind=tonumber(f[10])}
local k=0
for c in string.gmatch(f[7]..",","([^,]*),")do
k=k+1
bp.count[k]=tonumber(c)end
return bp
end
local function am(n,t)return TT().my_private(n,t)end
local function ax(aM,hand,k)
local bt=string.sub(hand,k,k)
local id=P(bt)if not G.fits(id,P(aM.top),aM.colour,aM.stack,aM.stackKind)then
return false
end
if aM.stack>0 then return true end
return id~=G.CROWN4 or G.crown4_ok(hand,aM.colour)end
function G.seat_word(t,i)
local a2=t.vw
if not a2 then return nil end
local c=a2.count[i]if c==nil then return nil end
if a2.winner==i then return OF.lang.t("played out")end
if a2.solo==i then return OF.lang.t("one card - no call yet!")end
return c==1 and OF.lang.t("Solo! one card")or OF.lang.fill("@ cards",tostring(c))end
function G.status(n,t,i)
local aN=t.vw
if not aN or t.state~="T"then return nil end
if aN.solo~=0 and aN.solo~=i then return OF.lang.t("One card and no call - Y: Caught!"),"accent"end
if aN.solo==i then return OF.lang.t("Your last card - Y: Solo!"),"accent"end
if t.turn~=i then return nil end
if aN.stack>0 then return OF.lang.fill("Your turn - answer it, or take @",tostring(aN.stack)),"good"end
return OF.lang.t("Your turn - lay a card"),"good"end
function G.hints(t,i)
local aF=t.vw
if not aF then return{}end
local n=TT().my_seat()
local a5=n~=nil and TT().selection(n)or{}
local out={}if aF.solo~=0 then out[#out+1]={"Y",aF.solo==i and OF.lang.t("Solo!")or OF.lang.t("Caught!")}end
if t.turn~=i then return out end
if a5.naming~=nil then return{{"Stick",OF.lang.t("Colour")},{"A",OF.lang.t("Name it")},{"B",OF.lang.t("Back")}}end
out[#out+1]={"Stick",OF.lang.t("Card")}out[#out+1]={"A",OF.lang.t("Lay it")}out[#out+1]={"Z",aF.drew and OF.lang.t("Pass")or(aF.stack>0 and OF.lang.fill("Take @",tostring(aF.stack))or OF.lang.t("Take one"))}if aF.solo==0 and n~=nil and#am(n,t)==2 then out[#out+1]={"Y",a5.solo and OF.lang.t("Solo! is set")or OF.lang.t("Solo! with it")}end
return out
end
function G.first_card(n,t,i,hand)
local bq=t.vw
if not bq then return nil end
for k=1,#hand do if ax(bq,hand,k)then return k end end
return nil
end
function G.input(n,t,i,c,dx,dy,R)
local aY=t.vw
if not aY or t.state~="T"then
R.naming,R.solo=nil,nil
return
end
local hand=am(n,t)
local aD=TT().pressed(c,Y_BUTTON or 0x0080)if aD and aY.solo~=0 then
TT().move(n,t,aY.solo==i and"solo"or"caught")return
end
if t.turn~=i then
R.naming,R.solo=nil,nil
return
end
R.cur=bf(1,min(#hand,R.cur or 1))if aD and#hand==2 then R.solo=not R.solo end
if#hand~=2 then R.solo=nil end
local aZ=R.solo and 4 or 0
if R.naming~=nil then
if dx~=0 then R.naming=(R.naming+dx)%4 end
if TT().pressed(c,A_BUTTON or 0x8000)then
TT().move(n,t,"play",R.cur,R.naming+aZ)R.naming=nil
elseif TT().pressed(c,B_BUTTON or 0x4000)then
R.naming=nil
end
return
end
if dx~=0 and#hand>0 then R.cur=(R.cur-1+dx)%#hand+1 end
if TT().pressed(c,A_BUTTON or 0x8000)and#hand>0 then
local id=P(string.sub(hand,R.cur,R.cur))if id~=nil and id>=52 and ax(aY,hand,R.cur)then
local left=string.sub(hand,1,R.cur-1)..string.sub(hand,R.cur+1)R.naming=G.best_colour(left)else
TT().move(n,t,"play",R.cur,aZ)end
elseif TT().pressed(c,Z_TRIG or 0x2000)then
TT().move(n,t,aY.drew and"pass"or"draw")end
end
function G.props(n,t,D,now)
local a_=t.vw
if not a_ then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-26,0.4)DK().pile(n,"stock","qc",min(a_.pile,40),x,y,z,c.yaw,nil)if a_.top~=""then
local tx,ty,tz=D.toward(n,-1,20,14,0.8)
local e=t.ev
local from=(e.kind=="c"or e.kind=="y")and TT().seat_spot(n,e.seat)or nil
DK().dealt(n,"top"..((e.kind=="c"or e.kind=="y")and e.n or 0),"qc",a_.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local bu=D.radius(n)for i=1,t.n do
local a6=a_.count[i]or 0
if t.seats[i]~=nil and a6>0 then
D.seat_hand(n,i,a6,false,8,0,"qc")end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"then D.play(n,"card")elseif e.kind=="y"or e.kind=="k"then D.play(n,"call")elseif e.kind=="G"and t.vw and t.vw.winner>0 then
for k=1,t.n do
if t.vw.count[k]~=nil then D.react_seat(t,k,k==t.vw.winner)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if vw.top~=""then DK().hud_card(H2,"qc",vw.top,floor(sw/2-20),top,40,255)end
H2.rect(floor(sw/2+30),top+6,22,22,G.TONE[vw.colour]or D.GOLD,255)
local aq=OF.lang.fill("Colour: @",OF.lang.t(G.COLOUR_WORDS[vw.colour]or""))aq=aq.."  -  "..(vw.dir==1 and OF.lang.t("play runs left")or OF.lang.t("play runs right"))if vw.stack>0 then aq=aq.."  -  "..OF.lang.fill("pile-on: take @",tostring(vw.stack))end
D.line(H2,aq,top+66,sw,"gold")
local hand=am(n,t)
local aJ=TT().selection(n)or{}if#hand>0 and vw.count[i]~=nil then
local a7={}
local mine=t.state=="T"and t.turn==i
for k=1,#hand do
a7[k]=mine and not ax(vw,hand,k)end
D.hand_bar(H2,"qc",TK.chars(hand),sw,sh,mine and aJ.cur or nil,nil,a7)end
if t.state=="T"and t.turn==i and aJ.naming~=nil then
D.line(H2,OF.lang.fill("Name a colour: @",OF.lang.t(G.COLOUR_WORDS[aJ.naming])),base-48,sw,"accent","accent")elseif vw.solo~=0 and t.seats[vw.solo]~=nil then
local who=vw.solo==i and OF.lang.t("You hold one card - Y: Solo!")or OF.lang.fill("@ holds one card and has not called - Y: Caught!",TT().name_of(t.seats[vw.solo]))D.line(H2,who,base-48,sw,"accent","accent")elseif aJ.solo and t.turn==i then
D.line(H2,OF.lang.t("Solo! goes with your next card"),base-48,sw,"gold")elseif vw.winner>0 and t.seats[vw.winner]~=nil then
D.line(H2,OF.lang.fill("@ played out",TT().name_of(t.seats[vw.winner])),base-48,sw,vw.winner==i and"gold"or nil)end
end
G.DEF={key="quadcol",name="Quad Colours",family="card",order=7,seats={2,6},thumb="quadcol",blurb="match the colour or the symbol, call Solo! on your last card - first out wins",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players, 108 cards in four colours, seven each. The open card is always a number.","Lay a card of the open colour, or the same number or symbol, or a Crown (stick, A).","Nothing fits? Take one (Z): lay it if it fits, else your turn ends.","Hop: the next sits out. Turn: play changes direction. +2: the next takes two, sits out.","Crown: name a colour. Crown +4: name one, the next takes four - only with none of the open colour.","Down to one card? Y: Solo! Forget it and anyone may press Y: Caught! - you take two.","First one out wins; the rest by points left (numbers face, symbols 20, Crowns 50). 20 s a turn.",}},{key="quick",name="Quick",clock=600,sheet={"As Classic, but five cards each: a shorter hand.","Match colour, number or symbol; Crowns name a colour; Hop, Turn and +2 as Classic.","Y on your last card: Solo! - missed, and others may catch you for two cards.","First one out wins; the rest by points left. 20 s a turn.",}},{key="variant",name="Pile-on",clock=600,sheet={"As Classic, but a +2 may answer a +2 and a Crown +4 a Crown +4.","The sum moves on until someone cannot answer: they take it all (Z) and sit out.","Y on your last card: Solo! - or be caught for two.","First one out wins; the rest by points left. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
