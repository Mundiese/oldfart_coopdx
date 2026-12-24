OF=OF or{}
OF.tgromme=OF.tgromme or{}
local G=OF.tgromme
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,a9,min=math.floor,math.max,math.min
G.HAND,G.MOST_SEATS,G.OPEN,G.HANDS=13,5,40,3
G.JOKER="0"
local aW="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function ba(k)return string.sub(aW,k+1,k+1)end
local function bb(bW)local k=string.find(aW,bW,1,true)return k~=nil and k-1 or nil end
local function R(bJ)if bJ==G.JOKER then return"j"end
local r,s=TK.card(bJ)if r==nil then return nil end
return"n",s,r+2
end
local function bd(n)return n==14 and 11 or(n>=10 and 10 or n)end
function G.points(bX)
local k,_,n=R(bX)if k=="j"then return 20 elseif k=="n"then return bd(n)end
return 0
end
local function a4(bF,n)return TK.card_of(n-2,bF)end
local function aP(p)return(p==1 or p==14)and 11 or(p>=10 and 10 or p)end
function G.deck()
local out=TK.deck(2)for _=1,6 do out[#out+1]=G.JOKER end
return out
end
local function sorted(list)table.sort(list,function(a,b)
local ka,kb=R(a)=="j"and 99 or(string.find(TK.CARDS,a,1,true)or 98),R(b)=="j"and 99 or(string.find(TK.CARDS,b,1,true)or 98)return ka<kb
end)return table.concat(list)end
local function add(hand,bY)return sorted(TK.chars((hand or"")..bY))end
local function without(hand,k)return string.sub(hand,1,k-1)..string.sub(hand,k+1)end
function G.make_meld(aG,kind)
local L=#aG
local ab,aK={},0
for _,bK in ipairs(aG)do
local k,s,n=R(bK)if k==nil then return nil end
if k=="j"then aK=aK+1 else ab[#ab+1]={ch=bK,s=s,n=n}end
end
if#ab<2 then return nil end
if kind=="s"then
if L<3 or L>4 then return nil end
local bf={}for _,x in ipairs(ab)do
if x.n~=ab[1].n or bf[x.s]then return nil end
bf[x.s]=true
end
return{k="s",suit=0,v=ab[1].n,cards=table.concat(aG)}end
if L<3 or L>14 then return nil end
for _,x in ipairs(ab)do if x.s~=ab[1].s then return nil end end
local aQ=0
for _,x in ipairs(ab)do if x.n==14 then aQ=aQ+1 end end
for low=0,aQ do
local at,lo,hi,ok={},99,0,true
local ak=low
for _,x in ipairs(ab)do
local p=x.n
if x.n==14 and ak>0 then p,ak=1,ak-1 end
if at[p]then ok=false end
at[p]=x.ch
lo,hi=min(lo,p),a9(hi,p)end
if ok and hi-lo+1<=L then
local s=min(lo,14-L+1)if s>=1 and s+L-1>=hi then
local out={}for p=s,s+L-1 do out[#out+1]=at[p]or G.JOKER end
return{k="r",suit=ab[1].s,v=s,cards=table.concat(out)}end
end
end
return nil
end
function G.meld_value(m)
local v=0
for k=1,#m.cards do
local bL=string.sub(m.cards,k,k)if bL~=G.JOKER then v=v+G.points(bL)elseif m.k=="s"then v=v+bd(m.v)else v=v+aP(m.v+k-1)end
end
return v
end
function G.hit(m,ch)
local k,s,n=R(ch)if k==nil then return nil end
local L=#m.cards
if m.k=="s"then
if L>=4 then return nil end
if k=="n"then
if n~=m.v then return nil end
for q=1,L do
local _,bZ=R(string.sub(m.cards,q,q))if bZ==s then return nil end
end
end
return{k="s",suit=0,v=m.v,cards=m.cards..ch}end
if L>=14 then return nil end
local top=m.v+L
if k=="j"then
if top<=14 then return{k="r",suit=m.suit,v=m.v,cards=m.cards..ch}end
return{k="r",suit=m.suit,v=m.v-1,cards=ch..m.cards}end
if s~=m.suit then return nil end
if n==top then return{k="r",suit=m.suit,v=m.v,cards=m.cards..ch}end
if n==m.v-1 or(n==14 and m.v==2)then return{k="r",suit=m.suit,v=m.v-1,cards=ch..m.cards}end
return nil
end
local function candidates(counts,aL)
local out={}for n=2,14 do
local suits={}for s=0,3 do if counts[s][n]>0 then suits[#suits+1]=s end end
local function aM(size)
local bg={}
local function bD(from,av)if#av==size then bg[#bg+1]={table.unpack(av)}return end
for q=from,#suits do av[#av+1]=suits[q]bD(q+1,av)av[#av]=nil end
end
bD(1,{})return bg
end
for _,c in ipairs(aM(3))do
local bh={}for _,s in ipairs(c)do bh[#bh+1]={s,n}end
out[#out+1]={k="s",nat=bh,jk=0}end
if#suits>=4 then
local bi={}for _,s in ipairs(suits)do bi[#bi+1]={s,n}end
out[#out+1]={k="s",nat=bi,jk=0}end
if aL>=1 then
for _,c in ipairs(aM(2))do out[#out+1]={k="s",nat={{c[1],n},{c[2],n}},jk=1}end
end
end
for s=0,3 do
for s0=1,12 do
for L=3,min(9,14-s0+1)do
local aX,aw={},0
for p=s0,s0+L-1 do
local n=p==1 and 14 or p
if counts[s][n]>0 then aX[#aX+1]={s,n,p}else aw=aw+1 end
end
if#aX>=2 and aw<=aL and(aw==0 or L<=6)then out[#out+1]={k="r",nat=aX,jk=aw}end
end
end
end
return out
end
function G.best_melds(hand)
local counts,ai={},0
for s=0,3 do counts[s]={}for n=2,14 do counts[s][n]=0 end end
for k=1,#hand do
local kind,s,n=R(string.sub(hand,k,k))if kind=="j"then ai=ai+1 elseif kind=="n"then counts[s][n]=counts[s][n]+1 end
end
local ao=candidates(counts,ai)for _,c in ipairs(ao)do
local ag={}for _,x in ipairs(c.nat)do ag[#ag+1]=a4(x[1],x[2])end
for _=1,c.jk do ag[#ag+1]=G.JOKER end
c.chars=ag
c.meld=G.make_meld(ag,c.k)c.val=c.meld~=nil and G.meld_value(c.meld)or-1
end
table.sort(ao,function(a,b)return a.val>b.val end)
local best,ap,nodes
local function bw(c)
local need={}for _,x in ipairs(c.nat)do
local key=x[1]*20+x[2]need[key]=(need[key]or 0)+1
if counts[x[1]][x[2]]<need[key]then return false end
end
return true
end
nodes,best,ap=0,{},0
local function bj(from,left,aD,total)nodes=nodes+1
if total>ap then ap,best=total,{table.unpack(aD)}end
if nodes>4000 then return end
for q=from,#ao do
local c=ao[q]if c.val>0 and c.jk<=left and bw(c)then
for _,x in ipairs(c.nat)do counts[x[1]][x[2]]=counts[x[1]][x[2]]-1 end
aD[#aD+1]=c
bj(q+1,left-c.jk,aD,total+c.val)aD[#aD]=nil
for _,x in ipairs(c.nat)do counts[x[1]][x[2]]=counts[x[1]][x[2]]+1 end
end
end
end
bj(1,ai,{},0)
local out={}for k,c in ipairs(best)do out[k]=c.chars end
return out,ap
end
local function aR(hand,groups)
local used,out={},{}for g,bx in ipairs(groups)do
local m=0
for _,b_ in ipairs(bx)do
for p=1,#hand do
if not used[p]and string.sub(hand,p,p)==b_ then used[p]=true m=m|(1<<(p-1))break end
end
end
out[g]=m
end
return out
end
local function aa(hand,m)
local out={}for p=1,#hand do if(m>>(p-1))&1==1 then out[#out+1]=string.sub(hand,p,p)end end
return out
end
local function U(bM,i)return bM.hand[i]~=nil and not bM.gone[i]end
local function ad(bN)
local c=0
for _,i in ipairs(bN.order)do if U(bN,i)then c=c+1 end end
return c
end
local function T(bk,from)
local at=0
for k,i in ipairs(bk.order)do if i==from then at=k end end
for step=1,#bk.order do
local i=bk.order[(at-1+step)%#bk.order+1]if U(bk,i)then return i end
end
return nil
end
local function aS(ax)if#ax.deck==0 then
if#ax.disc<=1 or(ax.reshuf or 0)>=1 then return nil end
ax.reshuf=(ax.reshuf or 0)+1
local top=table.remove(ax.disc)ax.deck=TK.shuffle(ax.disc,function(k)return ax.rng:int(0,k-1)end)ax.disc={top}end
return table.remove(ax.deck)end
local function bl(X,first)X.deck,X.disc,X.melds,X.reshuf=TK.shuffle(G.deck(),function(k)return X.rng:int(0,k-1)end),{},{},0
for _,i in ipairs(X.order)do
if U(X,i)then
local got={}for _=1,G.HAND do got[#got+1]=aS(X)end
X.hand[i]=sorted(got)X.opened[i]=X.rs==2
end
end
X.disc={aS(X)}X.handNo=(X.handNo or 0)+1
X.starter=first
X.turn,X.step,X.winner,X.last=first,"d",0,{}end
local function P(gs,out)gs.last={}for _,i in ipairs(gs.order)do
if U(gs,i)then
local p=0
if i~=out then for k=1,#gs.hand[i]do p=p+G.points(string.sub(gs.hand[i],k,k))end end
gs.last[i]=p
gs.pts[i]=(gs.pts[i]or 0)+p
end
end
gs.winner=out or 0
gs.turn=0
gs.ev={"h",out or 0,0}if gs.rs==3 and gs.handNo<G.HANDS and ad(gs)>=2 then
gs.roundOver,gs.wait,gs.round=true,240,gs.handNo
return
end
gs.over=true
end
function G.host_round(bz)bl(bz,T(bz,bz.starter)or bz.order[1])end
function G.host_new(aB,rs,order,bO)aB.rng,aB.rs=bO,rs or 1
aB.hand,aB.gone,aB.opened,aB.pts,aB.last={},{},{},{},{}for _,i in ipairs(order)do aB.hand[i],aB.pts[i]="",0 end
bl(aB,order[1])end
local function aC(bP)
local out={}for bQ in string.gmatch(string.sub(bP,2),"([^.]+)")do
local v=tonumber(bQ,16)if v==nil or v<=0 then return nil end
out[#out+1]=floor(v)end
return#out>=1 and#out<=5 and out or nil
end
function G.host_ask(O,N,al,x,y)if not U(O,N)or O.over or O.turn~=N then return false,"turn"end
local hand=O.hand[N]if al=="draw"or al=="take"then
if O.step~="d"then return false,"step"end
local bn
if al=="take"then
bn=table.remove(O.disc)if bn==nil then return false,"empty"end
else
bn=aS(O)if bn==nil then P(O,nil)return true end
end
O.hand[N]=add(hand,bn)O.step="a"O.ev={"t",N,al=="take"and 1 or 0}return true
end
if O.step~="a"then return false,"step"end
if string.sub(al,1,1)=="m"then
local aY=aC(al)if aY==nil then return false,"mask"end
local all,aq,total=0,{},0
for _,m in ipairs(aY)do
if m&all~=0 or m>=(1<<#hand)then return false,"mask"end
all=all|m
local aZ=aa(hand,m)
local aH=G.make_meld(aZ,"s")or G.make_meld(aZ,"r")if aH==nil then return false,"meld"end
aH.o=N
aq[#aq+1]=aH
total=total+G.meld_value(aH)end
if not O.opened[N]and total<G.OPEN then return false,"open"end
local left={}for k=1,#hand do if(all>>(k-1))&1==0 then left[#left+1]=string.sub(hand,k,k)end end
for _,m in ipairs(aq)do O.melds[#O.melds+1]=m end
O.hand[N]=table.concat(left)O.opened[N]=true
O.ev={"l",N,#aq}if#left==0 then P(O,N)end
return true
elseif al=="hit"then
if not O.opened[N]then return false,"open"end
local k,g=floor(tonumber(x)or 0),floor(tonumber(y)or 0)
local m=O.melds[g]if k<1 or k>#hand or m==nil then return false,"card"end
local aI=G.hit(m,string.sub(hand,k,k))if aI==nil then return false,"fits"end
aI.o=m.o
O.melds[g]=aI
O.hand[N]=without(hand,k)O.ev={"a",N,0}if#O.hand[N]==0 then P(O,N)end
return true
elseif al=="drop"then
local k=floor(tonumber(x)or 0)if k<1 or k>#hand then return false,"card"end
O.disc[#O.disc+1]=string.sub(hand,k,k)O.hand[N]=without(hand,k)O.ev={"c",N,0}if#O.hand[N]==0 then P(O,N)return true end
O.step,O.turn="d",T(O,N)or 0
return true
end
return false,"act"end
function G.host_auto(bG,bo)if bG.turn~=bo then return nil end
if bG.step=="d"then return"draw"end
local hand,best,bR=bG.hand[bo],-1,1
for k=1,#hand do
local p=G.points(string.sub(hand,k,k))if p>best then best,bR=p,k end
end
return"drop",bR
end
local function a5(hand,k)
local kind,s,n=R(string.sub(hand,k,k))if kind=="j"then return 100 end
local v=0
for q=1,#hand do
if q~=k then
local k2,s2,n2=R(string.sub(hand,q,q))if k2=="j"then v=v+2
elseif k2=="n"then
if n2==n and s2~=s then v=v+3
elseif s2==s and math.abs(n2-n)==1 then v=v+3
elseif s2==s and math.abs(n2-n)==2 then v=v+1 end
end
end
end
return v
end
function G.host_standin(aN,aJ)if aN.turn~=aJ then return nil end
local hand=aN.hand[aJ]or""if aN.step=="d"then
local top=aN.disc[#aN.disc]if top~=nil then
local _,now=G.best_melds(hand)
local _,with=G.best_melds(add(hand,top))if with>now then return"take"end
end
return"draw"end
local groups,total=G.best_melds(hand)if#groups>0 and(aN.opened[aJ]or total>=G.OPEN)then
local bA,parts=aR(hand,groups),{}for k,m in ipairs(bA)do parts[k]=string.format("%x",m)end
if#parts<=5 then return"m"..table.concat(parts,".")end
end
if aN.opened[aJ]then
for k=1,#hand do
for g,m in ipairs(aN.melds)do
if G.hit(m,string.sub(hand,k,k))~=nil then return"hit",k,g end
end
end
end
local a_,wk=math.huge,1
for k=1,#hand do
local v=a5(hand,k)*3-G.points(string.sub(hand,k,k))/4
if v<a_ then a_,wk=v,k end
end
return"drop",wk
end
function G.host_leave(am,ay)
local a6=am.turn==ay
for k=1,#(am.hand[ay]or"")do table.insert(am.deck,1,string.sub(am.hand[ay],k,k))end
am.gone[ay]=true
if am.over then return end
if ad(am)==1 then
am.over,am.turn=true,0
elseif a6 then
am.step,am.turn="d",T(am,ay)or 0
end
end
function G.result(aT)
local rows={}for _,i in ipairs(aT.order)do
local score
if aT.rs==3 then score=-(aT.pts[i]or 0)else
local p=0
for k=1,#(aT.hand[i]or"")do p=p+G.points(string.sub(aT.hand[i],k,k))end
score=-p
if i==aT.winner then score=1 end
end
if aT.gone[i]then score=-99999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bH,bp)if bH.hand==nil or bH.gone[bp]then return nil end
return bH.hand[bp]end
local function csv(bS,f)
local out={}for i=1,G.MOST_SEATS do out[i]=(bS.hand[i]~=nil and not bS.gone[i])and tostring(f(i))or""end
return table.concat(out,",")end
function G.public(ah)
local op,a0={},{}for i=1,G.MOST_SEATS do op[i]=ah.opened[i]and"1"or"0"end
for k,m in ipairs(ah.melds)do
local key=m.k=="s"and(56+m.v-2)or(m.suit*14+m.v-1)a0[k]=m.o..ba(key)..":"..m.cards
end
return table.concat({"M"..(ah.disc[#ah.disc]or""),tostring(#ah.deck),ah.step,tostring(ah.handNo),table.concat(op),csv(ah,function(i)return#ah.hand[i]end),csv(ah,function(i)return ah.pts[i]or 0 end),ah.roundOver and csv(ah,function(i)return ah.last[i]or 0 end)or"",table.concat(a0,","),tostring(ah.winner or 0)},"|")end
local function split(s,bq)
local f={}for part in string.gmatch((s or"")..bq,"([^"..bq.."]*)"..bq)do f[#f+1]=part end
return f
end
function G.read(bT)
local f={}for part in string.gmatch((bT or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<10 or string.sub(f[1],1,1)~="M"then return nil end
local aU={top=string.sub(f[1],2,2),pile=tonumber(f[2])or 0,step=f[3],handNo=tonumber(f[4])or 1,opened={},count={},pts={},last={},melds={},winner=tonumber(f[10])or 0}for i=1,G.MOST_SEATS do aU.opened[i]=string.sub(f[5],i,i)=="1"end
for k,c in ipairs(split(f[6],","))do aU.count[k]=tonumber(c)end
for k,c in ipairs(split(f[7],","))do aU.pts[k]=tonumber(c)or 0 end
for k,c in ipairs(split(f[8],","))do aU.last[k]=tonumber(c)end
for _,part in ipairs(split(f[9],","))do
local o,key,bB=string.match(part,"^(%d)(%w):(%w*)$")key=key~=nil and bb(key)or nil
if o~=nil and key~=nil then
local m={o=tonumber(o),cards=bB}if key>=56 then m.k,m.suit,m.v="s",0,key-56+2
else m.k,m.suit,m.v="r",floor(key/14),key%14+1 end
aU.melds[#aU.melds+1]=m
end
end
return aU
end
local function aE(n,t)return TT().my_private(n,t)end
local aO={"S","H","D","C"}
local function label(b0)
local k,s,n=R(b0)if k=="j"then return"*"end
if k==nil then return"?"end
return TK.RANKS[n-1]..aO[s+1]end
local function a7(m)
local out={}for k=1,#m.cards do out[#out+1]=label(string.sub(m.cards,k,k))end
return table.concat(out," ")end
local function targets(b1,b2)
local out={}for g,m in ipairs(b1.melds)do if G.hit(m,b2)~=nil then out[#out+1]=g end end
return out
end
function G.seat_word(t,i)
local bC=t.vw
if not bC or bC.count[i]==nil then return nil end
return OF.lang.fill("@ cards - @ points",tostring(bC.count[i]),tostring(bC.pts[i]or 0))end
function G.status(n,t,i)
local bU=t.vw
if not bU or t.state~="T"or t.turn~=i then return nil end
if bU.step=="d"then return OF.lang.t("Your turn - take a card"),"good"end
return OF.lang.t("Lay melds, or discard a card"),"good"end
function G.hints(t,i)
local bI=t.vw
if not bI or t.turn~=i then return{}end
local n=TT().my_seat()
local br=n~=nil and TT().selection(n)or{}if bI.step=="d"then return{{"Z",OF.lang.t("Draw pile")},{"Y",OF.lang.t("Take the open card")}}end
local out={{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Pick")}}
local bs=br.groups~=nil and#br.groups>0
local aF=false
for _ in pairs(br.picks or{})do aF=true end
if aF then out[#out+1]={"Z",OF.lang.t("Make a group")}elseif bs then out[#out+1]={"Z",OF.lang.t("Lay the groups")}elseif bI.opened[i]then out[#out+1]={"Z",OF.lang.t("Hit a meld")}end
out[#out+1]={"Y",OF.lang.t("Discard")}return out
end
function G.first_card(n,t,i,hand)return nil end
local function ae(hand,groups)
local v,ok=0,true
for _,m in ipairs(groups)do
local a1=aa(hand,m)
local bt=G.make_meld(a1,"s")or G.make_meld(a1,"r")if bt==nil then ok=false else v=v+G.meld_value(bt)end
end
return v,ok
end
function G.input(n,t,i,c,dx,dy,J)
local bu=t.vw
if not bu or t.state~="T"or t.turn~=i then
J.picks,J.groups=nil,nil
return
end
local hand=aE(n,t)
local bV,b3,yP,zP=TT().pressed(c,A_BUTTON or 0x8000),TT().pressed(c,B_BUTTON or 0x4000),TT().pressed(c,Y_BUTTON or 0x0080),TT().pressed(c,Z_TRIG or 0x2000)if bu.step=="d"then
J.picks,J.groups=nil,nil
if zP or bV then TT().move(n,t,"draw")elseif yP and bu.top~=""then TT().move(n,t,"take")end
return
end
J.cur=a9(1,min(#hand,J.cur or 1))J.picks,J.groups=J.picks or{},J.groups or{}if dx~=0 and#hand>0 then J.cur=(J.cur-1+dx)%#hand+1 end
local b4=string.sub(hand,J.cur,J.cur)if b3 then J.picks,J.groups={},{}return end
local tg=bu.opened[i]and targets(bu,b4)or{}if dy~=0 and#tg>0 then J.tk=((J.tk or 1)-1+dy)%#tg+1 end
J.tgt=tg[min(J.tk or 1,a9(1,#tg))]if bV and#hand>0 then J.picks[J.cur]=(not J.picks[J.cur])or nil end
if zP then
local az=0
for k in pairs(J.picks)do az=az|(1<<(k-1))end
if az~=0 then
local _,ok=ae(hand,{az})if ok then
J.groups[#J.groups+1]=az
J.picks={}end
elseif#J.groups>0 then
local parts={}for k,m in ipairs(J.groups)do parts[k]=string.format("%x",m)end
TT().move(n,t,"m"..table.concat(parts,"."))J.groups={}elseif J.tgt~=nil then
TT().move(n,t,"hit",J.cur,J.tgt)end
end
if yP and#hand>0 then TT().move(n,t,"drop",J.cur)end
end
function G.props(n,t,D,now)
local a8=t.vw
if not a8 then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-26,0.4)D.pile(n,"stock",min(a8.pile,40),x,y,z,c.yaw,nil)if a8.top~=""then
local tx,ty,tz=D.toward(n,-1,20,14,0.8)
local e=t.ev
local from=e.kind=="c"and TT().seat_spot(n,e.seat)or nil
D.dealt(n,"top"..(e.kind=="c"and e.n or 0),a8.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local b5=D.radius(n)for i=1,t.n do
local bE=a8.count[i]or 0
if t.seats[i]~=nil and bE>0 then
D.seat_hand(n,i,bE,false,6)end
end
local a2={}for g,m in ipairs(a8.melds)do
local o=m.o
a2[o]=(a2[o]or 0)+1
local sp=t.seats[o]~=nil and TT().seat_spot(n,o)or nil
if sp~=nil and a2[o]<=4 then
local a3=min(#m.cards,3)for k=1,a3 do
local hx,hy,hz=D.toward(n,o,b5-112,(a2[o]-2.5)*30+(k-(a3+1)/2)*6,0.5+(k-1)*TK.CARD_STEP)D.card(n,"m"..g.."c"..k,string.sub(m.cards,k,k),hx,hy,hz,sp.yaw,true,k>1 and TK.FAN_ROLL or 0)end
end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"or e.kind=="a"or e.kind=="l"then D.play(n,"card")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw and t.vw.winner>0 then
for k=1,t.n do if t.vw.count[k]~=nil then D.react_seat(t,k,k==t.vw.winner)end end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if vw.top~=""then D.hud_card(H2,vw.top,floor(sw/2-20),top,40,255)end
local hand=aE(n,t)
local aj=TT().selection(n)or{}
local aV=OF.lang.fill("Hand @",tostring(vw.handNo))if vw.count[i]~=nil then
aV=aV.."  -  "..(vw.opened[i]and OF.lang.t("opened")or OF.lang.fill("open with @ points",tostring(t.rs==2 and 0 or G.OPEN)))end
D.line(H2,aV,top+66,sw,"gold")
local y=top+112
for g,m in ipairs(vw.melds)do
if y>base-100 then break end
local who=t.seats[m.o]~=nil and TT().name_of(t.seats[m.o])or"?"
local mark=(aj.tgt==g and t.turn==i and vw.opened[i])and"> "or"   "H2.text(OF.lang.fill("@@",mark,OF.lang.fill("@: @",who,a7(m))),24,y,"body",aj.tgt==g and"gold"or"ink",255,"left")y=y+24
end
if#hand>0 and vw.count[i]~=nil then
local mine=t.state=="T"and t.turn==i
local aA={}for k in pairs(aj.picks or{})do aA[k]=true end
for _,m in ipairs(aj.groups or{})do
for k=1,#hand do if(m>>(k-1))&1==1 then aA[k]=true end end
end
D.hand_bar(H2,nil,TK.chars(hand),sw,sh,mine and aj.cur or nil,aA)end
if t.state=="T"and t.turn==i and aj.groups~=nil and#aj.groups>0 then
local v=ae(hand,aj.groups)D.line(H2,OF.lang.fill("@ groups ready: @ points",tostring(#aj.groups),tostring(v)),base-48,sw,"gold")elseif t.state=="E"and vw.winner>0 and t.seats[vw.winner]~=nil then
local line=OF.lang.fill("@ is out",TT().name_of(t.seats[vw.winner]))if vw.last[i]~=nil then line=line.."  -  "..OF.lang.fill("you score @",tostring(vw.last[i]))end
D.line(H2,line,base-48,sw,vw.winner==i and"gold"or nil)end
end
G.DEF={key="romme",name="Rommé",family="card",order=9,seats={2,5},thumb="romme",blurb="lay sets and runs, hit the table's melds, be the first out of cards",venues={palace=true,mode=true},clock={turn=1200},rulesets={{key="classic",name="Classic",clock=1200,sheet={"2-5 players, two decks and six jokers, 13 cards each. A set: 3-4 of a rank in different suits. A run: 3+ of a suit in a row.","A turn: take the pile (Z) or the open card (Y), lay melds, discard (Y). A joker stands in; a meld needs two real cards.","Pick cards with A, Z makes a group, Z again lays the groups. The opening must total 40 points (ace 11, faces 10).","Once open, Z with nothing picked hits the cursor card onto a meld (stick up/down chooses).","First out wins; the rest count their cards (joker 20, ace 11, faces 10). 40 s a turn.",}},{key="open",name="Open play",clock=1200,sheet={"As Classic, but no points are needed to open: any set or run may be laid at once.","First out wins; the rest count their cards. 40 s a turn.",}},{key="match",name="Match",clock=1200,sheet={"As Classic (40 points to open), three hands. When one plays out the others score their cards.","The fewest points after three hands win. 40 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
