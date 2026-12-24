OF=OF or{}
OF.tgswim=OF.tgswim or{}
local G=OF.tgswim
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,aE,min=math.floor,math.max,math.min
G.MOST_SEATS=6
local aW={[12]=11,[11]=10,[10]=10,[9]=10,[8]=10,[7]=9,[6]=8,[5]=7}
function G.value2(hand)
local ai,ap={[0]=0,0,0,0},{}for k=1,#hand do
local r,s=TK.card(string.sub(hand,k,k))ai[s]=ai[s]+(aW[r]or 0)ap[r]=(ap[r]or 0)+1
end
for _,c in pairs(ap)do if c==3 then return 61 end end
return aE(ai[0],ai[1],ai[2],ai[3])*2
end
local N=G.value2
local function sorted(hand)
local list=TK.chars(hand)table.sort(list,function(a,b)return(string.find(TK.CARDS,a,1,true)or 0)<(string.find(TK.CARDS,b,1,true)or 0)end)return table.concat(list)end
local function T(aP,i)return aP.hand[i]~=nil and not aP.gone[i]and not aP.out[i]end
local function P(aX)
local c=0
for _,i in ipairs(aX.order)do if T(aX,i)then c=c+1 end end
return c
end
local function aa(aF,from)
local at=0
for k,i in ipairs(aF.order)do if i==from then at=k end end
for step=1,#aF.order do
local i=aF.order[(at-1+step)%#aF.order+1]if T(aF,i)then return i end
end
return nil
end
local function aQ(av,i)if av.lives[i]>0 then
av.lives[i]=av.lives[i]-1
else
av.out[i]=true
av.outN=(av.outN or 0)+1
av.outAt[i]=av.outN
end
end
local function show(aR)
local parts={}for i=1,G.MOST_SEATS do parts[i]=(T(aR,i)or aR.shownHand[i]~=nil)and(aR.shownHand[i]or"")or""end
return table.concat(parts,",")end
local function U(gs,X)gs.shownHand={}
local low=9999
for _,i in ipairs(gs.order)do
if T(gs,i)then
gs.shownHand[i]=gs.hand[i]if i~=X then low=min(low,N(gs.hand[i]))end
end
end
local ad={}for _,i in ipairs(gs.order)do
if T(gs,i)then
if X~=nil then
if i~=X then ad[#ad+1]=i end
elseif N(gs.hand[i])==low then ad[#ad+1]=i end
end
end
for _,i in ipairs(ad)do aQ(gs,i)end
gs.lostSeats=ad
gs.res=table.concat(ad,"")gs.turn=0
gs.ev={"h",ad[1]or 0,X~=nil and 1 or 0}if P(gs)<=1 then
gs.over=true
else
gs.roundOver,gs.wait,gs.round=true,240,gs.roundNo
end
end
local function ab(a3)return table.remove(a3.deck)end
local function aG(R,first)
local aH={}for k,a4 in ipairs(TK.deck(1,5))do aH[k]=a4 end
R.deck=TK.shuffle(aH,function(k)return R.rng:int(0,k-1)end)for _,i in ipairs(R.order)do
if T(R,i)then R.hand[i]=sorted(ab(R)..ab(R)..ab(R))end
end
R.tbl=sorted(ab(R)..ab(R)..ab(R))R.knocker,R.pushes,R.res,R.shownHand,R.lostSeats=0,0,"",{},{}R.roundNo=(R.roundNo or 0)+1
R.starter=first
R.turn=first
R.left=nil
for _,i in ipairs(R.order)do
if T(R,i)and N(R.hand[i])==62 then U(R,i)return end
end
end
function G.host_new(ag,rs,order,aY)ag.rng,ag.rs,ag.order=aY,rs or 1,order
ag.hand,ag.gone,ag.out,ag.outAt,ag.lives,ag.shownHand={},{},{},{},{},{}
local L=ag.rs==2 and 1 or 3
for _,i in ipairs(order)do ag.hand[i],ag.lives[i]="",L end
ag.outN=0
aG(ag,order[1])end
function G.host_round(aL)aG(aL,aa(aL,aL.starter)or aL.order[1])end
local function aw(aI,aS)
local aN=aa(aI,aS)if aI.knocker~=0 then
if aN==aI.knocker then U(aI,nil)return end
end
aI.turn=aN or 0
end
function G.host_ask(J,O,aB,x,y)if not T(J,O)or J.over or J.turn~=O then return false,"turn"end
local hand=J.hand[O]if aB=="swap"then
local h,tc=floor(tonumber(x)or 0),floor(tonumber(y)or 0)if h<1 or h>3 or tc<1 or tc>3 then return false,"card"end
local hc,aZ=string.sub(hand,h,h),string.sub(J.tbl,tc,tc)J.hand[O]=sorted(string.sub(hand,1,h-1)..aZ..string.sub(hand,h+1))J.tbl=sorted(string.sub(J.tbl,1,tc-1)..hc..string.sub(J.tbl,tc+1))J.pushes=0
J.ev={"s",O,1}elseif aB=="swapall"then
J.hand[O],J.tbl=J.tbl,hand
J.pushes=0
J.ev={"s",O,3}elseif aB=="push"then
J.pushes=J.pushes+1
J.ev={"p",O,0}if J.pushes>=P(J)and J.knocker==0 then
if#J.deck<3 then U(J,nil)return true end
J.tbl=sorted(ab(J)..ab(J)..ab(J))J.pushes=0
J.ev={"r",O,0}end
elseif aB=="knock"then
if J.knocker~=0 then return false,"knocked"end
J.knocker=O
J.ev={"k",O,0}else
return false,"act"end
if N(J.hand[O])==62 then U(J,O)return true end
aw(J,O)return true
end
function G.host_auto(a5,aT)if a5.turn~=aT then return nil end
return"push"end
function G.host_standin(al,ay)if al.turn~=ay or ay==0 then return nil end
local hand=al.hand[ay]
local aJ=N(hand)
local aj,best=aJ,nil
for h=1,3 do
for aU=1,3 do
local h2=string.sub(hand,1,h-1)..string.sub(al.tbl,aU,aU)..string.sub(hand,h+1)
local v=N(h2)if v>aj then aj,best=v,{"swap",h,aU}end
end
end
if N(al.tbl)>aj then aj,best=N(al.tbl),{"swapall"}end
if best~=nil then return table.unpack(best)end
if al.knocker==0 and aJ>=50 and al.rng:int(0,2)>0 then return"knock"end
if al.knocker==0 and aJ>=40 and al.pushes>=P(al)-1 then return"knock"end
return"push"end
function G.host_leave(am,aq)
local aC=am.turn==aq
am.gone[aq]=true
if am.over then return end
if P(am)<=1 then
am.over,am.turn=true,0
elseif aC then
if am.knocker==aq then am.knocker=0 end
am.turn=aa(am,aq)or 0
end
end
function G.result(aK)
local rows={}for _,i in ipairs(aK.order)do
local s
if aK.out[i]then s=aK.outAt[i]or 0 else s=1000+(aK.lives[i]or 0)*10 end
if aK.gone[i]then s=-1 end
rows[#rows+1]={seat=i,score=s}end
return rows
end
function G.private(aM,az)if aM.hand==nil or aM.gone[az]or aM.out[az]then return nil end
return aM.hand[az]end
function G.public(ah)
local ak={}for i=1,G.MOST_SEATS do
if ah.hand[i]==nil or ah.gone[i]then ak[i]="-"elseif ah.out[i]then ak[i]="x"else ak[i]=tostring(ah.lives[i])end
end
local a6=(ah.roundOver or ah.over)and show(ah)or""return table.concat({"W"..ah.roundNo,ah.tbl,table.concat(ak,","),tostring(ah.knocker),tostring(ah.pushes),a6,(ah.roundOver or ah.over)and ah.res or""},"|")end
function G.read(a_)
local f={}for part in string.gmatch((a_ or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="W"then return nil end
local aV={round=tonumber(string.sub(f[1],2))or 1,tbl=f[2],lives={},knocker=tonumber(f[4])or 0,pushes=tonumber(f[5])or 0,show={},res=f[7]}
local k=0
for c in string.gmatch(f[3]..",","([^,]*),")do k=k+1 aV.lives[k]=c end
k=0
for c in string.gmatch(f[6]..",","([^,]*),")do k=k+1 aV.show[k]=c~=""and c or nil end
return aV
end
local function ao(n,t)return TT().my_private(n,t)end
function G.seat_word(t,i)
local a0=t.vw
local l=a0 and a0.lives[i]if l==nil or l=="-"then return nil end
if l=="x"then return OF.lang.t("out")end
local n=tonumber(l)or 0
if n==0 then return OF.lang.t("swimming")end
return OF.lang.fill("@ lives",tostring(n))end
function G.status(n,t,i)
local a1=t.vw
if not a1 or t.state~="T"or t.turn~=i then return nil end
if a1.knocker~=0 then return OF.lang.t("Last turn - the knock is down"),"accent"end
return OF.lang.t("Your turn"),"good"end
function G.hints(t,i)
local a7=t.vw
if not a7 or t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Cards")},{"A",OF.lang.t("Swap one")},{"Z",OF.lang.t("Swap all")},{"B",OF.lang.t("Push")},{"Y",OF.lang.t("Knock")}}end
function G.first_card(n,t,i,hand)return nil end
function G.input(n,t,i,c,dx,dy,ae)
local a2=t.vw
if not a2 or t.state~="T"or t.turn~=i then return end
local hand=ao(n,t)ae.cur=aE(1,min(#hand,ae.cur or 1))ae.tc=aE(1,min(3,ae.tc or 1))if dx~=0 and#hand>0 then ae.cur=(ae.cur-1+dx)%#hand+1 end
if dy~=0 then ae.tc=(ae.tc-1+dy)%3+1 end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"swap",ae.cur,ae.tc)elseif TT().pressed(c,Z_TRIG or 0x2000)then TT().move(n,t,"swapall")elseif TT().pressed(c,B_BUTTON or 0x4000)then TT().move(n,t,"push")elseif TT().pressed(c,Y_BUTTON or 0x0080)and a2.knocker==0 then TT().move(n,t,"knock")end
end
function G.props(n,t,D,now)
local aD=t.vw
if not aD then return end
local c=TT().spot(n)for k=1,#aD.tbl do
local x,y,z=D.toward(n,-1,20,-20+(k-1)*20,0.4)D.card(n,"tb"..k..string.sub(aD.tbl,k,k),string.sub(aD.tbl,k,k),x,y,z,c.yaw,true,0)end
local a8=D.radius(n)for i=1,t.n do
local l=aD.lives[i]if t.seats[i]~=nil and l~=nil and l~="-"and l~="x"then
local sp=TT().seat_spot(n,i)
local ax=aD.show[i]for k=1,3 do
local hx,hy,hz=D.toward(n,i,a8-60,(k-2)*14,0.5)
local ch=ax~=nil and string.sub(ax,k,k)or nil
D.card(n,"h"..i.."c"..k..(ch or""),ch,hx,hy,hz,sp.yaw,ch~=nil,0)end
end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="s"or e.kind=="r"then D.play(n,"card")elseif e.kind=="k"or e.kind=="p"then D.play(n,"call")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw then
local best=0
for k=1,t.n do
local l=t.vw.lives[k]if l~=nil and l~="x"and l~="-"then best=k end
end
for k=1,t.n do
local l=t.vw.lives[k]if l~=nil and l~="-"then D.react_seat(t,k,k==best)end
end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)
local aO=TT().selection(n)or{}
local on=t.state=="T"and t.turn==i
D.hud_cards(H2,TK.chars(vw.tbl),floor(sw/2),top,44,8,255,nil,on and aO.tc or nil)
local hand=ao(n,t)
local aA=OF.lang.fill("Round @",tostring(vw.round))if#hand>0 then
local v=N(hand)aA=aA.."  -  "..OF.lang.fill("your hand: @",v==61 and"30.5"or tostring(v/2))end
D.line(H2,aA,top+66,sw,"gold")if#hand>0 then D.hand_bar(H2,nil,TK.chars(hand),sw,sh,on and aO.cur or nil)end
if vw.knocker~=0 and t.seats[vw.knocker]~=nil then
D.line(H2,OF.lang.fill("@ knocked - one last turn each",TT().name_of(t.seats[vw.knocker])),base-48,sw,"accent","accent")elseif t.state=="E"and vw.res~=""then
local names={}for k=1,#vw.res do
local s=tonumber(string.sub(vw.res,k,k))if t.seats[s]~=nil then names[#names+1]=TT().name_of(t.seats[s])end
end
D.line(H2,OF.lang.fill("Loses a life: @",table.concat(names,", ")),base-48,sw,nil)end
end
G.DEF={key="schwimmen",name="Schwimmen",family="card",order=12,seats={2,6},thumb="schwimmen",blurb="collect 31 in one suit - the lowest hand loses a life, the last one in wins",venues={palace=true,mode=true},clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players, 32 cards (7-A). Three cards each, three face up on the table. A hand is worth its best suit","(A 11, K Q J 10 10, 7-9 face); three of a kind is 30.5. A turn: swap one (A), swap all three (Z), push (B) or knock (Y).","31 ends the round: all the others lose a life. A knock gives everybody one last turn, then the lowest hand loses a life.","All pushed? Three new cards. At no lives you swim: one more loss and you are out. The last one in wins. 3 lives. 20 s a turn.",}},{key="quick",name="Quick",clock=600,sheet={"As Classic, but one life: a short evening. 20 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
