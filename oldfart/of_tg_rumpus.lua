OF=OF or{}
OF.tgrumpus=OF.tgrumpus or{}
local G=OF.tgrumpus
local function TT()return OF.ttcore end
local function DK()return OF.tgdecks end
local TK=OF.tablekit
local floor,bt,min=math.floor,math.max,math.min
G.HAND=7
G.MOST_SEATS=6
G.SHADOW=36
G.ACT=45
G.ENCORE,G.SNOOZE,G.PRESENT,G.TRADE,G.STIR=0,1,2,3,4
G.STAR,G.STAR4,G.EVEN,G.BOUNCE,G.NOTSO,G.RASP=65,66,67,68,69,70
G.BACK=71
G.DECK_SIZE=125
G.WINDOW=90
G.SHOW=75
G.SHOW_OPEN=150
G.HAND_CAP=60
G.RASP_NEED=10
G.OPEN_SHOWN=10
G.LIMITS={{150,120},{0,0},{75,60}}G.ASK_NONE=31
G.K_SNOOZE,G.K_PRESENT,G.K_TRADE,G.K_EVEN,G.K_FOUR=1,2,3,4,5
G.COLOUR_WORDS={[0]="Flame","Sun","Leaf","Wave"}G.TONE={[0]={214,64,40},{236,178,30},{62,150,58},{36,120,196}}G.ACT_WORDS={[0]="Encore","Snooze","Present","Trade","Stir"}G.WILD_WORDS={[65]="Starburst",[66]="Starburst Four",[67]="Even Out",[68]="Bounce Back",[69]="Not So Fast",[70]="Raspberry"}G.EV={"share","level","lights","pass","snow","calm","show","rummage","bazaar","pairs","wrap","fresh","belt","swap","open","triple","whirl","look","purge","handdown"}G.EV_WORDS={"Share Out","Level Up","Lights Out","Pass Along","Snowball","Calm Breeze","Showdown","Rummage","Bazaar","Pairs Fly","Gift Wrap","Fresh Start","Belt Tightening","Swap Shop","Open Hands","Triple Helping","Whirlwind","Lookout","Colour Purge","Hand-me-down"}G.EV_HELP={"The biggest hands give each other player one random card.","Everyone takes cards until every hand is as big as the biggest.","The hand ends at once - everyone scores 50.","Every hand moves on to the next player.","From the next player round: take 1, 2, 3 ...","Nothing happens. Enjoy the quiet.","Everyone shows a random card - the lowest takes them all.","The three cards under the open card go to the next three players.","One card a player turns up - in turn each takes the cheapest.","Everyone throws away every number they hold twice or more.","Everyone passes a random card to the next player.","Everyone throws the hand away and takes three.","From the next player round: throw away your 1, 2, 3 ... dearest cards.","The biggest and the smallest hand swap.","Every hand lies face up for a moment.","Everyone takes three.","Every hand is gathered, shuffled and dealt round again.","The pile's top card lies face up for the rest of the hand.","Everyone throws away every card of the open colour.","Everyone passes the dearest card to the next player.",}G.EV_LIGHTS,G.EV_OPEN,G.EV_LOOK=3,15,18
local bj="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$&()*+/:<=>?@[]^_{}~"G.ALPHA=bj
local function ao(id)return string.sub(bj,id+1,id+1)end
local function R(cx)if cx==nil or cx==""or cx=="-"then return nil end
local k=string.find(bj,cx,1,true)return k~=nil and k-1 or nil
end
G.ch_of,G.id_of=ao,R
local function aF(id)return id~=nil and id<36 end
local function ag(id)return id~=nil and id>=36 and id<=44 end
local function ax(id)if id~=nil and id>=45 and id<=64 then return floor((id-45)/4)end return nil end
local function aw(id)return id~=nil and id>=65 and id<=69 end
local function X(id)if id==nil then return nil end
if id<36 then return floor(id/9)end
if id>=45 and id<=64 then return(id-45)%4 end
return nil
end
local function ae(id)if id==nil then return nil end
if id<36 then return id%9+1 end
if id<=44 then return id-35 end
return nil
end
G.is_num,G.is_shadow,G.act_of,G.is_wild,G.colour_of,G.num_of=aF,ag,ax,aw,X,ae
function G.action(a,c)return G.ACT+a*4+c end
function G.number(c,n)return c*9+n-1 end
function G.points(id)if id==nil then return 0 end
if id==G.RASP then return 50 end
local n=ae(id)if n~=nil then return n end
return 10
end
function G.deck()
local out={}for c=0,3 do
for n=1,9 do
out[#out+1]=G.number(c,n)out[#out+1]=G.number(c,n)end
end
for n=1,9 do out[#out+1]=G.SHADOW+n-1 end
for a=0,4 do for c=0,3 do out[#out+1]=G.action(a,c)end end
for _=1,7 do out[#out+1]=G.STAR end
for _,id in ipairs({G.STAR4,G.EVEN,G.BOUNCE,G.NOTSO})do
for _=1,4 do out[#out+1]=id end
end
out[#out+1]=G.RASP
return out
end
function G.fits(id,st)if id==nil or id==G.RASP then return false end
if aw(id)then return true end
local top=st.top
if aF(id)then
return X(id)==st.colour or(st.number~=nil and ae(id)==st.number)end
if ag(id)then
return st.number~=nil and ae(id)==st.number and not ag(top)end
local a=ax(id)if a~=nil then
return X(id)==st.colour or(top~=nil and ax(top)==a)end
return false
end
function G.rasp_ok(hand)return#(hand or"")==G.RASP_NEED end
function G.kind_of(id)
local a=ax(id)if a==G.SNOOZE then return G.K_SNOOZE elseif a==G.PRESENT then return G.K_PRESENT
elseif a==G.TRADE then return G.K_TRADE end
if id==G.EVEN then return G.K_EVEN elseif id==G.STAR4 then return G.K_FOUR end
return nil
end
function G.names_number(id)return id==G.STAR or id==G.STAR4 end
local function aG(list)
local bM={}for _,dB in ipairs(list)do bM[#bM+1]=R(dB)end
table.sort(bM)
local out={}for k,id in ipairs(bM)do out[k]=ao(id)end
return table.concat(out)end
local function add(hand,more)return aG(TK.chars((hand or"")..(more or"")))end
local function cut(hand,k)return string.sub(hand,1,k-1)..string.sub(hand,k+1)end
local function ay(hand,id)
local c,dC=0,ao(id)for k=1,#(hand or"")do if string.sub(hand,k,k)==dC then c=c+1 end end
return c
end
local function ah(hand,id)return string.find(hand or"",ao(id),1,true)end
G.count_in=ay
function G.hand_points(hand)
local p=0
for k=1,#(hand or"")do p=p+G.points(R(string.sub(hand,k,k)))end
return p
end
function G.dearest(hand,keep)
local best,bN=-1,nil
for k=1,#(hand or"")do
local id=R(string.sub(hand,k,k))if not(keep and id==G.RASP)then
local p=G.points(id)*100+id
if p>best then best,bN=p,k end
end
end
return bN
end
function G.best_colour(hand)
local bO={[0]=0,0,0,0}for k=1,#(hand or"")do
local c=X(R(string.sub(hand,k,k)))if c~=nil then bO[c]=bO[c]+1 end
end
local best=0
for c=1,3 do if bO[c]>bO[best]then best=c end end
return best
end
local function T(c5,i)return c5.hand[i]~=nil and not c5.gone[i]end
G.in_game=T
local function aH(c6)
local c=0
for _,i in ipairs(c6.order)do if T(c6,i)then c=c+1 end end
return c
end
local function ap(cy,from)
local at=0
local count=#cy.order
for k,i in ipairs(cy.order)do if i==from then at=k end end
for step=1,count do
local i=cy.order[(at-1+step)%count+1]if T(cy,i)then return i end
end
return nil
end
G.next_player=ap
local function J(cz,from)
local out={}
local at=0
local count=#cz.order
for k,i in ipairs(cz.order)do if i==from then at=k end end
for step=1,count do
local i=cz.order[(at-1+step)%count+1]if T(cz,i)then out[#out+1]=i end
end
return out
end
local function bk(dD)return function(k)return dD.rng:int(0,k-1)end end
local function a6(c7)
local c8=table.remove(c7.deck)if c8==nil then c7.dry=true end
return c8
end
local function take(cA,i,count)
local got={}for _=1,count do
if#cA.hand[i]+#got>=G.HAND_CAP then break end
local c9=a6(cA)if c9==nil then break end
got[#got+1]=c9
end
if#got>0 then cA.hand[i]=add(cA.hand[i],table.concat(got))end
return#got
end
local function under(cB,da)if#cB.pile==0 then cB.pile[1]=da else table.insert(cB.pile,#cB.pile,da)end
end
local function aq(cR,i)
local h=cR.hand[i]if#h==0 then return nil end
local k=cR.rng:int(1,#h)cR.hand[i]=cut(h,k)return string.sub(h,k,k)end
local function aN(aV,db,wish)
local id=R(db)aV.pile[#aV.pile+1]=db
if aF(id)then
aV.colour,aV.number=X(id),ae(id)elseif ag(id)then
aV.colour,aV.number=nil,ae(id)elseif ax(id)~=nil then
aV.colour,aV.number=X(id),nil
else
local w=floor(tonumber(wish)or G.ASK_NONE)if G.names_number(id)and w>=11 and w<=19 then
aV.colour,aV.number=nil,w-10
elseif w>=0 and w<=3 then
aV.colour,aV.number=w,nil
else
aV.colour,aV.number=nil,nil
end
end
end
local function a4(bT,i)bT.step,bT.turn,bT.cur="p",i or 0,i or 0
bT.drew,bT.pd,bT.clock=false,nil,nil
end
local function a7(cS)
local out={}for _,i in ipairs(cS.order)do if T(cS,i)and#cS.hand[i]==0 then out[#out+1]=i end end
return out
end
local function az(ak,a8)
local first=nil
ak.last={}for _,i in ipairs(ak.order)do
if T(ak,i)then
local p=a8 and 50 or G.hand_points(ak.hand[i])if not a8 and#ak.hand[i]==0 and first==nil then first=i end
ak.last[i]=p
ak.tot[i]=(ak.tot[i]or 0)+p
end
end
ak.winner=first or 0
ak.turn,ak.step,ak.pd,ak.clock,ak.empties=0,"p",nil,nil,nil
ak.reveal=false
ak.ev={"h",first or 0,a8 and 1 or 0}
local bu=false
for _,i in ipairs(ak.order)do
if T(ak,i)and ak.limit>0 and ak.tot[i]>ak.limit then bu=true end
end
if ak.limit<=0 or bu or aH(ak)<2 then
ak.over=true
return
end
ak.roundOver,ak.wait,ak.round=true,270,ak.handNo
end
G.hand_over=az
local function P(aQ,from)if aQ.over or aQ.roundOver then return end
if aQ.dry then return az(aQ,false)end
local b3=a7(aQ)if#b3>0 then
aQ.empties=b3
aQ.step,aQ.turn,aQ.pd,aQ.clock="n",0,nil,G.WINDOW
return
end
local nx=ap(aQ,from)for _=1,#aQ.order do
if nx==nil or not aQ.snooze[nx]then break end
aQ.snooze[nx]=nil
nx=ap(aQ,nx)end
a4(aQ,nx)end
local function aI(dc,list)
local most,least=-1,math.huge
for _,i in ipairs(list)do
most=bt(most,#dc.hand[i])least=min(least,#dc.hand[i])end
return most,least
end
local U={}U.share=function(bU,b4)
local list=J(bU,b4)
local most,least=aI(bU,list)if most==least then return end
local a_,a9={},{}for _,i in ipairs(list)do
if#bU.hand[i]==most then a_[#a_+1],a9[i]=i,true end
end
for _,j in ipairs(list)do
if not a9[j]then
for _,h in ipairs(a_)do
local dd=aq(bU,h)if dd~=nil then bU.hand[j]=add(bU.hand[j],dd)end
end
end
end
end
U.level=function(cC,b5)
local list=J(cC,b5)
local most=aI(cC,list)for _,i in ipairs(list)do take(cC,i,most-#cC.hand[i])end
end
U.pass=function(cT,b6)
local list=J(cT,b6)
local was={}for _,i in ipairs(list)do was[i]=cT.hand[i]end
for k,i in ipairs(list)do cT.hand[list[k%#list+1]]=was[i]end
end
U.snow=function(de,b7)for k,i in ipairs(J(de,b7))do take(de,i,k)end
end
U.calm=function()end
U.show=function(cD,b8)
local bl,low,aO={},math.huge,nil
for _,i in ipairs(J(cD,b8))do
local cU=aq(cD,i)if cU~=nil then
bl[#bl+1]=cU
local p=G.points(R(cU))if p<low then low,aO=p,i end
end
end
if aO~=nil then cD.hand[aO]=add(cD.hand[aO],table.concat(bl))end
end
U.rummage=function(bV,b9)
local list=J(bV,b9)for k=1,min(3,#list)do
if#bV.pile<2 then break end
local dE=table.remove(bV.pile,#bV.pile-1)bV.hand[list[k]]=add(bV.hand[list[k]],dE)end
end
U.bazaar=function(cE,ca)
local list=J(cE,ca)
local up={}for _=1,#list do
local df=a6(cE)if df==nil then break end
up[#up+1]=df
end
for _,i in ipairs(list)do
if#up==0 then break end
local best,bP=math.huge,1
for k,dg in ipairs(up)do
local p=G.points(R(dg))*100+R(dg)if p<best then best,bP=p,k end
end
cE.hand[i]=add(cE.hand[i],table.remove(up,bP))end
end
U.pairs=function(cF,cb)for _,i in ipairs(J(cF,cb))do
local cc={}
local h=cF.hand[i]for k=1,#h do
local n=ae(R(string.sub(h,k,k)))if n~=nil then cc[n]=(cc[n]or 0)+1 end
end
local keep={}for k=1,#h do
local cV=string.sub(h,k,k)
local n=ae(R(cV))if n~=nil and cc[n]>=2 then under(cF,cV)else keep[#keep+1]=cV end
end
cF.hand[i]=table.concat(keep)end
end
U.wrap=function(cG,cd)
local list=J(cG,cd)
local moving={}for k,i in ipairs(list)do moving[k]=aq(cG,i)end
for k,_ in ipairs(list)do
local to=list[k%#list+1]if moving[k]~=nil then cG.hand[to]=add(cG.hand[to],moving[k])end
end
end
U.fresh=function(bW,ce)
local list=J(bW,ce)for _,i in ipairs(list)do
for k=1,#bW.hand[i]do under(bW,string.sub(bW.hand[i],k,k))end
bW.hand[i]=""end
for _,i in ipairs(list)do take(bW,i,3)end
end
U.belt=function(bX,cf)for k,i in ipairs(J(bX,cf))do
for _=1,k do
local d=G.dearest(bX.hand[i])if d==nil then break end
under(bX,string.sub(bX.hand[i],d,d))bX.hand[i]=cut(bX.hand[i],d)end
end
end
U.swap=function(bw,cg)
local list=J(bw,cg)
local most,least=aI(bw,list)if most==least then return end
local a,b=nil,nil
for _,i in ipairs(list)do
if a==nil and#bw.hand[i]==most then a=i end
if b==nil and#bw.hand[i]==least then b=i end
end
bw.hand[a],bw.hand[b]=bw.hand[b],bw.hand[a]end
U.open=function(dF)dF.reveal=true end
U.triple=function(dh,ch)for _,i in ipairs(J(dh,ch))do take(dh,i,3)end
end
U.whirl=function(bY,ci)
local list=J(bY,ci)
local all={}for _,i in ipairs(list)do
for k=1,#bY.hand[i]do all[#all+1]=string.sub(bY.hand[i],k,k)end
bY.hand[i]=""end
all=TK.shuffle(all,bk(bY))
local got={}for k,dG in ipairs(all)do
local i=list[(k-1)%#list+1]got[i]=(got[i]or"")..dG
end
for _,i in ipairs(list)do bY.hand[i]=add("",got[i]or"")end
end
U.look=function(dH)dH.look=true end
U.purge=function(bZ,cj)if bZ.colour==nil then return end
for _,i in ipairs(J(bZ,cj))do
local keep={}
local h=bZ.hand[i]for k=1,#h do
local cW=string.sub(h,k,k)if X(R(cW))==bZ.colour then under(bZ,cW)else keep[#keep+1]=cW end
end
bZ.hand[i]=table.concat(keep)end
end
U.handdown=function(bF,ck)
local list=J(bF,ck)
local moving={}for k,i in ipairs(list)do
local d=G.dearest(bF.hand[i])if d~=nil then
moving[k]=string.sub(bF.hand[i],d,d)bF.hand[i]=cut(bF.hand[i],d)end
end
for k,_ in ipairs(list)do
local to=list[k%#list+1]if moving[k]~=nil then bF.hand[to]=add(bF.hand[to],moving[k])end
end
end
G.EVENT=U
local function bx(aR,ba)if#aR.events==0 then
aR.events=TK.shuffle(aR.evUsed,bk(aR))aR.evUsed={}end
local e=table.remove(aR.events)if e==nil then return false end
aR.evUsed[#aR.evUsed+1]=e
aR.lastEv=e
aR.evCount=(aR.evCount or 0)+1
aR.resolve=e+1==G.EV_OPEN and G.SHOW_OPEN or G.SHOW
if e+1==G.EV_LIGHTS then
az(aR,true)aR.ev={"v",ba,e}return true
end
U[G.EV[e+1]](aR,ba)aR.ev={"v",ba,e}return false
end
G.rumpus=bx
local function cl(aj,first)
local di=TK.shuffle(G.deck(),bk(aj))aj.deck={}for k,id in ipairs(di)do aj.deck[k]=ao(id)end
aj.pile={}for _,i in ipairs(aj.order)do if T(aj,i)then aj.hand[i]=""end end
for _,i in ipairs(aj.order)do
if T(aj,i)then
local got={}for _=1,G.HAND do got[#got+1]=table.remove(aj.deck)end
aj.hand[i]=aG(got)end
end
for _=1,#aj.deck do
local cX=table.remove(aj.deck)if aF(R(cX))then
aN(aj,cX)break
end
table.insert(aj.deck,1,cX)end
local cm={}for e=0,#G.EV-1 do cm[#cm+1]=e end
aj.events,aj.evUsed,aj.lastEv=TK.shuffle(cm,bk(aj)),{},nil
aj.snooze,aj.look,aj.reveal,aj.dry,aj.empties={},false,false,false,nil
aj.handNo=(aj.handNo or 0)+1
aj.starter,aj.winner=first,0
a4(aj,first)end
function G.host_new(a0,rs,order,dj)a0.rng,a0.rs,a0.order=dj,rs or 1,order
a0.hand,a0.gone,a0.tot,a0.last={},{},{},{}a0.simul=true
for _,i in ipairs(order)do a0.hand[i],a0.tot[i]="",0 end
local row=G.LIMITS[a0.rs]or G.LIMITS[1]a0.limit=#order<=4 and row[1]or row[2]cl(a0,order[1])end
function G.host_round(cH)cl(cH,ap(cH,cH.starter)or cH.order[1])end
function G.valid_target(cY,kind,actor,cn,count)if cn==nil or cn==actor or not T(cY,cn)then return false end
if kind==G.K_SNOOZE then return not cY.snooze[cn]end
if kind==G.K_EVEN then return#cY.hand[cn]<count end
return true
end
local function aW(dl,kind,actor,count)for _,i in ipairs(dl.order)do
if G.valid_target(dl,kind,actor,i,count)then return true end
end
return false
end
local function aT(cI,actor,kind,target)cI.pd={actor=actor,kind=kind,target=target,left=0}cI.step,cI.turn,cI.clock="r",0,G.WINDOW
end
local function aX(bf,bn)
local hand=bf.hand[bn.actor]or""
local b_=#hand-ay(hand,G.RASP)bn.left=min(2,b_)bf.pd=bn
if bn.left<=0 then
if bn.taken~=nil then bf.hand[bn.actor]=add(bf.hand[bn.actor],bn.taken)end
bf.pd=nil
return P(bf,bf.cur)end
bf.step,bf.turn,bf.clock="g",bn.actor,nil
end
local function aJ(av)
local pd=av.pd
av.pd,av.clock=nil,nil
if pd==nil then return P(av,av.cur)end
local a,tg=pd.actor,pd.target
if tg==0 or not T(av,tg)or not T(av,a)then return P(av,av.cur)end
if pd.kind==G.K_SNOOZE then
av.snooze[tg]=true
av.ev={"z",a,tg}elseif pd.kind==G.K_FOUR then
av.ev={"t",tg,take(av,tg,4)}elseif pd.kind==G.K_EVEN then
av.ev={"t",tg,take(av,tg,#av.hand[a]-#av.hand[tg])}elseif pd.kind==G.K_PRESENT then
av.ev={"g",a,tg}return aX(av,pd)elseif pd.kind==G.K_TRADE then
local got={}for _=1,2 do
local dm=aq(av,tg)if dm~=nil then got[#got+1]=dm end
end
pd.taken=table.concat(got)av.ev={"g",a,tg}return aX(av,pd)end
P(av,av.cur)end
G.carry_out=aJ
local function decode(code)
local v=floor(tonumber(code)or G.ASK_NONE)if v<0 then return 0,G.ASK_NONE end
return floor(v/32),v%32
end
G.decode=decode
function G.code(target,wish)return(target or 0)*32+(wish or G.ASK_NONE)end
local function bo(id,wish,hand)if wish>=0 and wish<=3 then return wish end
if G.names_number(id)and wish>=11 and wish<=19 then return wish end
return G.best_colour(hand)end
local function play(al,ad,k,code)
local hand=al.hand[ad]
local cZ=string.sub(hand,k,k)
local id=R(cZ)if id==nil then return false,"card"end
local target,wish=decode(code)if id==G.RASP then
if al.step~="p"or not G.rasp_ok(hand)then return false,"rasp"end
al.hand[ad]=cut(hand,k)under(al,cZ)al.ev={"x",ad,0}P(al,ad)return true
end
local dI={top=R(al.pile[#al.pile]),colour=al.colour,number=al.number}if not G.fits(id,dI)then return false,"fits"end
local kind=G.kind_of(id)
local left=#hand-1
if kind~=nil then
if target~=0 and not G.valid_target(al,kind,ad,target,left)then return false,"target"end
if target==0 and aW(al,kind,ad,left)then return false,"target"end
else
target=0
end
al.hand[ad]=cut(hand,k)if aw(id)then wish=bo(id,wish,al.hand[ad])end
aN(al,cZ,wish)al.drew=false
al.ev={"c",ad,id}
local a=ax(id)if a==G.ENCORE then
al.step,al.turn="e",ad
if#al.hand[ad]==0 then
take(al,ad,1)P(al,ad)end
return true
end
if a==G.STIR or ag(id)then
if bx(al,ad)then return true end
al.ev={"v",ad,al.lastEv}P(al,ad)return true
end
if kind~=nil and target~=0 then
aT(al,ad,kind,target)return true
end
P(al,ad)return true
end
function G.host_ask(N,O,aK,x,y)if N.over or N.roundOver then return false,"over"end
if aK=="resolve"then
if O~=0 then return false,"seat"end
if N.step=="r"then aJ(N)return true end
if N.step=="n"then az(N,false)return true end
return false,"phase"end
if not T(N,O)then return false,"seat"end
if aK=="bounce"or aK=="let"then
local co=N.pd
if N.step~="r"or co==nil then return false,"phase"end
if co.target~=O then return false,"turn"end
if aK=="let"then aJ(N)return true end
local k=ah(N.hand[O],G.BOUNCE)if k==nil then return false,"nobounce"end
local nt=floor(tonumber(x)or 0)
local left=#N.hand[O]-1
if nt~=0 and not G.valid_target(N,co.kind,O,nt,left)then return false,"target"end
if nt==0 and aW(N,co.kind,O,left)then return false,"target"end
local w=floor(tonumber(y)or G.ASK_NONE)N.hand[O]=cut(N.hand[O],k)aN(N,ao(G.BOUNCE),(w>=0 and w<=3)and w or G.best_colour(N.hand[O]))N.ev={"b",O,nt}if nt==0 then
N.pd=nil
P(N,N.cur)return true
end
aT(N,O,co.kind,nt)return true
end
if aK=="notso"then
if N.step~="n"or N.empties==nil then return false,"phase"end
for _,e in ipairs(N.empties)do if e==O then return false,"emptied"end end
local k=ah(N.hand[O],G.NOTSO)if k==nil then return false,"nonotso"end
local w=floor(tonumber(y)or G.ASK_NONE)N.hand[O]=cut(N.hand[O],k)aN(N,ao(G.NOTSO),(w>=0 and w<=3)and w or G.best_colour(N.hand[O]))for _,e in ipairs(N.empties)do if T(N,e)then take(N,e,3)end end
N.empties=nil
N.ev={"n",O,0}P(N,N.cur)return true
end
if N.turn~=O then return false,"turn"end
if aK=="give"then
local bg=N.pd
if N.step~="g"or bg==nil then return false,"phase"end
local k=floor(tonumber(x)or 0)
local hand=N.hand[O]if k<1 or k>#hand then return false,"card"end
local c_=string.sub(hand,k,k)if R(c_)==G.RASP then return false,"rasp"end
N.hand[O]=cut(hand,k)if T(N,bg.target)then N.hand[bg.target]=add(N.hand[bg.target],c_)else under(N,c_)end
bg.left=bg.left-1
N.ev={"g",O,bg.target}
local rest=N.hand[O]if bg.left<=0 or#rest-ay(rest,G.RASP)==0 then
if bg.taken~=nil then N.hand[O]=add(N.hand[O],bg.taken)end
N.pd=nil
P(N,N.cur)end
return true
end
if N.step~="p"and N.step~="e"then return false,"phase"end
if aK=="play"then
local k=floor(tonumber(x)or 0)if k<1 or k>#N.hand[O]then return false,"card"end
return play(N,O,k,y)elseif aK=="draw"or aK=="drawpass"then
if N.step=="e"then
N.ev={"t",O,take(N,O,1)}P(N,O)return true
end
if N.drew then return false,"drew"end
local got=take(N,O,1)N.ev={"t",O,got}if got==0 or aK=="drawpass"then
P(N,O)else
N.drew=true
end
return true
elseif aK=="pass"then
if N.step~="p"or not N.drew then return false,"pass"end
P(N,O)return true
end
return false,"act"end
function G.host_resolve(dJ)dJ.reveal=false
end
function G.host_auto(bG,bH)if bH==0 then
if bG.step=="r"or bG.step=="n"then return"resolve"end
return nil
end
if bG.turn~=bH then return nil end
if bG.step=="g"then return"give",G.dearest(bG.hand[bH],true)end
if bG.step=="e"then return"draw"end
if bG.drew then return"pass"end
return"drawpass"end
function G.victim(cJ,kind,actor,count)
local best,bQ=nil,math.huge
for _,i in ipairs(J(cJ,actor))do
if G.valid_target(cJ,kind,actor,i,count)and#cJ.hand[i]<bQ then best,bQ=i,#cJ.hand[i]end
end
return best
end
function G.host_standin(aS,a1)
local hand=aS.hand[a1]or""if aS.step=="r"then
local c0=aS.pd
if c0==nil or c0.target~=a1 then return nil end
local k=ah(hand,G.BOUNCE)if k~=nil then
local rest=cut(hand,k)return"bounce",G.victim(aS,c0.kind,a1,#rest)or 0,G.best_colour(rest)end
return"let"elseif aS.step=="n"then
for _,e in ipairs(aS.empties or{})do if e==a1 then return nil end end
local k=ah(hand,G.NOTSO)if k~=nil then return"notso",0,G.best_colour(cut(hand,k))end
return nil
end
if aS.turn~=a1 then return nil end
if aS.step=="g"then return"give",G.dearest(hand,true)end
if aS.step=="p"then
local r=ah(hand,G.RASP)if r~=nil and G.rasp_ok(hand)then return"play",r,G.ASK_NONE end
end
local dK={top=R(aS.pile[#aS.pile]),colour=aS.colour,number=aS.number}
local best,aP=-math.huge,nil
for k=1,#hand do
local id=R(string.sub(hand,k,k))if G.fits(id,dK)then
local v=G.points(id)*100+id
if aw(id)then v=v-5000 end
if v>best then best,aP=v,k end
end
end
if aP~=nil then
local id=R(string.sub(hand,aP,aP))
local rest=cut(hand,aP)
local kind=G.kind_of(id)
local dL=kind~=nil and(G.victim(aS,kind,a1,#rest)or 0)or 0
return"play",aP,G.code(dL,G.best_colour(rest))end
if aS.step=="e"then return"draw"end
if aS.drew then return"pass"end
return"draw"end
function G.host_leave(ai,am)if ai.hand[am]==nil then return end
for k=1,#ai.hand[am]do under(ai,string.sub(ai.hand[am],k,k))end
ai.hand[am]=""ai.gone[am]=true
ai.snooze[am]=nil
if ai.over then return end
if aH(ai)<2 then
ai.over=true
ai.turn,ai.pd=0,nil
return
end
if ai.roundOver then return end
local bb=ai.pd
if bb~=nil and(bb.actor==am or bb.target==am)then
if bb.taken~=nil and bb.taken~=""then
if T(ai,bb.target)then ai.hand[bb.target]=add(ai.hand[bb.target],bb.taken)else for k=1,#bb.taken do under(ai,string.sub(bb.taken,k,k))end end
end
ai.pd=nil
if ai.cur==am then return P(ai,am)end
return P(ai,ai.cur)end
if ai.empties~=nil then
local keep={}for _,e in ipairs(ai.empties)do if e~=am then keep[#keep+1]=e end end
ai.empties=keep
if#keep==0 then return P(ai,ai.cur)end
end
if ai.turn==am then P(ai,am)end
end
function G.result(c1)
local rows={}for _,i in ipairs(c1.order)do
local score=-(c1.tot[i]or 0)if c1.gone[i]then score=-99999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(cK,bI)if cK.hand==nil or cK.gone[bI]or cK.hand[bI]==nil then return nil end
return cK.hand[bI]end
function G.card_count(bJ)
local c=#bJ.deck+#bJ.pile
for _,i in ipairs(bJ.order)do c=c+#(bJ.hand[i]or"")end
if bJ.pd~=nil and bJ.pd.taken~=nil then c=c+#bJ.pd.taken end
return c
end
local b0={p="p",e="e",g="g",r="r",n="n"}
function G.public(gs)
local counts,cp,cq,bR={},{},{},{}for i=1,G.MOST_SEATS do
local on=gs.hand[i]~=nil and not gs.gone[i]counts[i]=on and tostring(#gs.hand[i])or""cp[i]=gs.tot[i]~=nil and tostring(gs.tot[i])or""cq[i]=gs.last[i]~=nil and tostring(gs.last[i])or""bR[i]=(gs.reveal and on)and string.sub(gs.hand[i],1,G.OPEN_SHOWN)or""end
local cr=gs.pd
local cs=cr~=nil and table.concat({cr.actor,cr.kind,cr.target,cr.left or 0},".")or""
local a2={}for _,i in ipairs(gs.order)do if gs.snooze[i]then a2[#a2+1]=tostring(i)end end
local bK={}for _,i in ipairs(gs.empties or{})do bK[#bK+1]=tostring(i)end
return table.concat({"U"..(gs.pile[#gs.pile]or""),gs.colour~=nil and tostring(gs.colour)or"",gs.number~=nil and tostring(gs.number)or"",b0[gs.step]or"p",gs.drew and"1"or"0",table.concat(counts,","),tostring(#gs.deck),cs,table.concat(a2),gs.lastEv~=nil and tostring(gs.lastEv)or"",table.concat(cp,","),table.concat(cq,","),tostring(gs.handNo or 1).."."..tostring(gs.limit or 0),tostring(gs.winner or 0),(gs.look and gs.deck[#gs.deck])or"",gs.reveal and table.concat(bR,".")or"",table.concat(bK),tostring(#gs.events)},"|")end
local function aA(s)
local out,k={},0
for c in string.gmatch((s or"")..",","([^,]*),")do
k=k+1
out[k]=tonumber(c)end
return out
end
function G.read(dn)
local f={}for part in string.gmatch((dn or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<18 or string.sub(f[1],1,1)~="U"then return nil end
local top=string.sub(f[1],2,2)
local bz={top=top,topId=R(top),colour=tonumber(f[2]),number=tonumber(f[3]),step=f[4],drew=f[5]=="1",count=aA(f[6]),pile=tonumber(f[7])or 0,snoozed={},lastEv=tonumber(f[10]),tot=aA(f[11]),last=aA(f[12]),winner=tonumber(f[14])or 0,look=f[15]~=""and f[15]or nil,shown={},empties={},events=tonumber(f[18])or 0}
local a,kd,dM,l=string.match(f[8],"^(%d+)%.(%d+)%.(%d+)%.(%d+)$")if a~=nil then bz.pd={actor=tonumber(a),kind=tonumber(kd),target=tonumber(dM),left=tonumber(l)}end
for s in string.gmatch(f[9],"%d")do bz.snoozed[tonumber(s)]=true end
local h,dp=string.match(f[13],"^(%d+)%.(%d+)$")bz.handNo,bz.limit=tonumber(h)or 1,tonumber(dp)or 0
if f[16]~=""then
local k=0
for s in string.gmatch(f[16]..".","([^%.]*)%.")do
k=k+1
bz.shown[k]=s
end
bz.reveal=true
end
for s in string.gmatch(f[17],"%d")do bz.empties[tonumber(s)]=true end
return bz
end
local function a3(n,t)return TT().my_private(n,t)end
local function a5(cL,hand,k)
local id=R(string.sub(hand,k,k))if id==nil then return false end
if id==G.RASP then return cL.step=="p"and G.rasp_ok(hand)end
return G.fits(id,{top=cL.topId,colour=cL.colour,number=cL.number})end
G.legal=a5
local function ct(t,dq,i,kind,count)
local out={}for k=1,t.n do
local c=dq.count[k]if k~=i and t.seats[k]~=nil and c~=nil then
local ok=true
if kind==G.K_SNOOZE then ok=not dq.snoozed[k]end
if kind==G.K_EVEN then ok=c<count end
if ok then out[#out+1]=k end
end
end
return out
end
G.aims=ct
local function cu(id)
local out={0,1,2,3}if G.names_number(id)then for n=1,9 do out[#out+1]=10+n end end
return out
end
local function bA(w)if w~=nil and w>=11 and w<=19 then return OF.lang.fill("Number @",tostring(w-10))end
return OF.lang.t(G.COLOUR_WORDS[w or 0]or"")end
function G.card_word(id)if id==nil then return""end
if aF(id)then return OF.lang.fill("@ @",OF.lang.t(G.COLOUR_WORDS[X(id)]),tostring(ae(id)))end
if ag(id)then return OF.lang.fill("Shadow @",tostring(ae(id)))end
local a=ax(id)if a~=nil then return OF.lang.fill("@ @",OF.lang.t(G.COLOUR_WORDS[X(id)]),OF.lang.t(G.ACT_WORDS[a]))end
return OF.lang.t(G.WILD_WORDS[id]or"?")end
local aY={"Snooze","Present","Trade","Even Out","Starburst Four"}
function G.seat_word(t,i)
local b1=t.vw
if not b1 then return nil end
local c=b1.count[i]if c==nil then return nil end
if t.state=="E"or t.state=="G"then
local l=b1.last[i]if l~=nil then return OF.lang.fill("+@ - @ in all",tostring(l),tostring(b1.tot[i]or 0))end
end
if b1.empties[i]then return OF.lang.t("hand empty!")end
if b1.snoozed[i]then return OF.lang.fill("@ cards - snoozing",tostring(c))end
return OF.lang.fill("@ cards",tostring(c))end
function G.status(n,t,i)
local bd=t.vw
if not bd or t.state~="T"then return nil end
if bd.step=="r"and bd.pd~=nil then
if bd.pd.target==i then return OF.lang.fill("@ is aimed at you - bounce it back or let it",OF.lang.t(aY[bd.pd.kind]or"")),"accent"end
return nil
end
if bd.step=="n"then
if not bd.empties[i]then return OF.lang.t("A hand is empty - stop it with Not So Fast!"),"accent"end
return OF.lang.t("You are out of cards - unless someone stops you"),"good"end
if t.turn~=i then return nil end
if bd.step=="g"then return OF.lang.fill("Give a card - @ to go",tostring(bd.pd~=nil and bd.pd.left or 1)),"good"end
if bd.step=="e"then return OF.lang.t("Encore! Lay a second card, or take one"),"good"end
return OF.lang.t("Your turn - lay a card"),"good"end
function G.camera(n,t,i,D)
local bB=TT().selection(n)if bB==nil or bB.mode~="aim"or bB.list==nil or t.state~="T"then return nil end
return D.aim_camera(n,i,bB.list[bB.who or 1])end
function G.hints(t,i)
local bp=t.vw
if not bp then return{}end
local n=TT().my_seat()
local cO=n~=nil and TT().selection(n)or{}if cO.mode=="aim"then return{{"Stick",OF.lang.t("Player")},{"A",OF.lang.t("Pick")},{"B",OF.lang.t("Back")}}end
if cO.mode=="wish"then return{{"Stick",OF.lang.t("Colour or number")},{"A",OF.lang.t("Name it")},{"B",OF.lang.t("Back")}}end
local hand=n~=nil and a3(n,t)or""if bp.step=="r"then
if bp.pd~=nil and bp.pd.target==i then
local out={}if ay(hand,G.BOUNCE)>0 then out[#out+1]={"Y",OF.lang.t("Bounce Back")}end
out[#out+1]={"Z",OF.lang.t("Let it happen")}return out
end
return{}end
if bp.step=="n"then
if not bp.empties[i]and ay(hand,G.NOTSO)>0 then return{{"Y",OF.lang.t("Not So Fast!")}}end
return{}end
if t.turn~=i then return{}end
if bp.step=="g"then return{{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Give it")}}end
local out={{"Stick",OF.lang.t("Card")},{"A",OF.lang.t("Lay it")}}if bp.step=="e"then out[#out+1]={"Z",OF.lang.t("Take one, end the turn")}else out[#out+1]={"Z",bp.drew and OF.lang.t("Pass")or OF.lang.t("Take one")}end
return out
end
function G.first_card(n,t,i,hand)
local dr=t.vw
if not dr then return nil end
for k=1,#hand do if a5(dr,hand,k)then return k end end
return nil
end
local function aB(n,t,aD)
local w=aD.wishList~=nil and aD.wishList[aD.wi or 1]or G.ASK_NONE
if aD.send=="bounce"then TT().move(n,t,"bounce",aD.target or 0,w)elseif aD.send=="notso"then TT().move(n,t,"notso",0,w)else TT().move(n,t,"play",aD.card,G.code(aD.target or 0,w))end
aD.mode,aD.send,aD.target,aD.wishList=nil,nil,nil,nil
end
local function aC(bC,id,rest)bC.wishList=cu(id)
local best=G.best_colour(rest)bC.wi=1
for k,w in ipairs(bC.wishList)do if w==best then bC.wi=k end end
bC.mode="wish"end
local function begin(n,t,i,c2,aZ,cv,id,k,rest)aZ.send,aZ.card,aZ.target,aZ.cardId=cv,k,nil,id
local kind=cv=="bounce"and(c2.pd~=nil and c2.pd.kind or nil)or G.kind_of(id)if kind~=nil then
local list=OF.ttdraw.screen_order(n,i,ct(t,c2,i,kind,#rest))if#list>0 then
aZ.list,aZ.who,aZ.mode=list,1,"aim"return
end
end
if aw(id)then return aC(aZ,id,rest)end
aB(n,t,aZ)end
local function bq(n,t,i,c,dx,ab,hand)
local dA=TT().pressed
if ab.mode=="aim"then
local list=ab.list or{}if#list==0 then ab.mode=nil return end
ab.who=bt(1,min(#list,ab.who or 1))if dx~=0 then ab.who=(ab.who-1+dx)%#list+1 end
if dA(c,A_BUTTON or 0x8000)then
ab.target=list[ab.who]
local rest=hand
local k=ah(hand,ab.cardId)if k~=nil then rest=cut(hand,k)end
if aw(ab.cardId)then aC(ab,ab.cardId,rest)else aB(n,t,ab)end
elseif dA(c,B_BUTTON or 0x4000)then
ab.mode,ab.send=nil,nil
end
elseif ab.mode=="wish"then
local list=ab.wishList or{0,1,2,3}ab.wi=bt(1,min(#list,ab.wi or 1))if dx~=0 then ab.wi=(ab.wi-1+dx)%#list+1 end
if dA(c,A_BUTTON or 0x8000)then
aB(n,t,ab)elseif dA(c,B_BUTTON or 0x4000)then
ab.mode,ab.send=nil,nil
end
end
end
function G.input(n,t,i,c,dx,dy,aa)
local aE=t.vw
if not aE or t.state~="T"then
aa.mode,aa.send=nil,nil
return
end
local hand=a3(n,t)
local c4=TT().pressed
if aa.mode~=nil then
local cM=(aa.send=="bounce"and aE.step=="r"and aE.pd~=nil and aE.pd.target==i)or(aa.send=="notso"and aE.step=="n")or(aa.send=="play"and t.turn==i and(aE.step=="p"or aE.step=="e"))if not cM then aa.mode,aa.send=nil,nil end
end
if aa.mode~=nil then return bq(n,t,i,c,dx,aa,hand)end
if aE.step=="r"then
if aE.pd==nil or aE.pd.target~=i then return end
local k=ah(hand,G.BOUNCE)if c4(c,Y_BUTTON or 0x0080)and k~=nil then
begin(n,t,i,aE,aa,"bounce",G.BOUNCE,0,cut(hand,k))elseif c4(c,Z_TRIG or 0x2000)then
TT().move(n,t,"let")end
return
end
if aE.step=="n"then
local k=ah(hand,G.NOTSO)if not aE.empties[i]and k~=nil and c4(c,Y_BUTTON or 0x0080)then
aa.send,aa.cardId="notso",G.NOTSO
aC(aa,G.NOTSO,cut(hand,k))end
return
end
if t.turn~=i then return end
aa.cur=bt(1,min(#hand,aa.cur or 1))if dx~=0 and#hand>0 then aa.cur=(aa.cur-1+dx)%#hand+1 end
if aE.step=="g"then
if c4(c,A_BUTTON or 0x8000)and#hand>0 and R(string.sub(hand,aa.cur,aa.cur))~=G.RASP then
TT().move(n,t,"give",aa.cur)end
return
end
if c4(c,A_BUTTON or 0x8000)and#hand>0 then
if a5(aE,hand,aa.cur)then
local id=R(string.sub(hand,aa.cur,aa.cur))begin(n,t,i,aE,aa,"play",id,aa.cur,cut(hand,aa.cur))end
elseif c4(c,Z_TRIG or 0x2000)then
TT().move(n,t,(aE.drew and aE.step=="p")and"pass"or"draw")end
end
function G.props(n,t,D,now)
local bh=t.vw
if not bh then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-28,0.4)
local br=min(bh.pile,40)DK().pile(n,"stock","ru",br,x,y,z,c.yaw,nil)if bh.look~=nil and br>0 then
DK().card(n,"lookout","ru",bh.look,x,y+0.4+min(br,6)*TK.CARD_STEP,z,c.yaw,true,0)end
local e=t.ev
if bh.top~=""then
local tx,ty,tz=D.toward(n,-1,20,0,0.8)
local bD=e.kind=="c"or e.kind=="b"or e.kind=="n"
local from=bD and TT().seat_spot(n,e.seat)or nil
DK().dealt(n,"top"..(bD and e.n or 0),"ru",bh.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local ex,ey,ez=D.toward(n,-1,20,28,0.4)DK().pile(n,"rumpus","rv",min(bh.events,20),ex,ey,ez,c.yaw,nil)if bh.lastEv~=nil then
local fx,fy,fz=D.toward(n,-1,4,28,1.0)
local bS=e.kind=="v"DK().dealt(n,"ev"..(bS and e.n or 0),"rv",ao(bh.lastEv),fx,fy,fz,c.yaw,bS and{x=ex,y=ey+2,z=ez}or nil)end
local dS=D.radius(n)for i=1,t.n do
local cP=bh.count[i]or 0
if t.seats[i]~=nil and cP>0 then
D.seat_hand(n,i,cP,false,8,0,"ru")end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"or e.kind=="g"or e.kind=="x"then D.play(n,"card")elseif e.kind=="v"then D.play(n,"shuffle")elseif e.kind=="b"or e.kind=="n"or e.kind=="z"then D.play(n,"call")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw then
for k=1,t.n do
if t.vw.count[k]~=nil then D.react_seat(t,k,t.place[k]==1)end
end
end
end
local function bs(bL,dN,dt,c3,D,big)
local id=dN.lastEv
if id==nil then return end
if big then
local w=floor(c3*0.30)
local h=floor(w*180/128)
local x,y=floor(dt*0.70),floor(c3*0.16)bL.rect(x-5,y-5,w+10,h+10,D.GOLD,255)DK().hud_card(bL,"rv",ao(id),x,y,w,255)bL.text_mid(OF.lang.t(G.EV_WORDS[id+1]),x+w/2,y+h+26,"heading","gold",255,"center")bL.text_mid(OF.lang.t(G.EV_HELP[id+1]),x+w/2,y+h+58,"body","ink",255,"center")else
local w=46
local x,y=floor(dt-bL.MARGIN-w-8),floor(c3*0.30)DK().hud_card(bL,"rv",ao(id),x,y,w,230)bL.text_mid(OF.lang.t(G.EV_WORDS[id+1]),x+w/2,y+floor(w*180/128)+16,"body","gold",255,"center")end
end
local function bE(du,t,dO,dv,dP)
local y=floor(dP*0.18)for k=1,t.n do
local s=dO.shown[k]if t.seats[k]~=nil and s~=nil and s~=""then
du.text_mid(TT().name_of(t.seats[k]),floor(dv*0.06),y+20,"body","gold",255,"left")DK().hud_cards(du,"ru",TK.chars(s),floor(dv*0.40),y,30,4,255)y=y+56
end
end
end
local function bi(cw,t,b2,dQ,dR,D)
local rows={}for k=1,t.n do
if t.seats[k]~=nil and b2.last[k]~=nil then
rows[#rows+1]=OF.lang.fill("@ - @",TT().name_of(t.seats[k]),
OF.lang.fill("+@ this hand, @ in all",tostring(b2.last[k]),tostring(b2.tot[k]or 0)))end
end
if#rows==0 then return end
local title=b2.limit>0 and OF.lang.fill("Hand @ - the match ends past @",tostring(b2.handNo),tostring(b2.limit))or OF.lang.t("The hand is over")
local w=cw.ink_width(title,"heading")for _,r in ipairs(rows)do w=bt(w,cw.ink_width(r,"body"))end
w=w+48
local h=56+#rows*30+12
local x,y=floor((dQ-w)/2),floor(dR*0.24)cw.plate(x,y,w,h,{strip="gold"})cw.text_mid(title,x+24,y+26,"heading","gold",255,"left")for k,r in ipairs(rows)do cw.text_mid(r,x+24,y+56+(k-1)*30+12,"body","ink",255,"left")end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if vw.top~=""then DK().hud_card(H2,"ru",vw.top,floor(sw/2-20),top,40,255)end
local aL
if vw.colour~=nil then
H2.rect(floor(sw/2+30),top+6,22,22,G.TONE[vw.colour]or D.GOLD,255)aL=OF.lang.fill("Colour: @",OF.lang.t(G.COLOUR_WORDS[vw.colour]or""))if vw.number~=nil then aL=OF.lang.fill("@ or @",aL,OF.lang.fill("number @",tostring(vw.number)))end
elseif vw.number~=nil then
aL=OF.lang.fill("Number: @",tostring(vw.number))else
aL=OF.lang.t("Anything goes")end
if vw.limit>0 then aL=OF.lang.fill("@  -  @",aL,OF.lang.fill("hand @, match to @",tostring(vw.handNo),tostring(vw.limit)))end
D.line(H2,aL,top+66,sw,"gold")
local cN=t.ev.kind=="v"and t.state=="R"if vw.reveal and t.state=="R"then bE(H2,t,vw,sw,sh)end
bs(H2,vw,sw,sh,D,cN)if(t.state=="E"or t.state=="G")then bi(H2,t,vw,sw,sh,D)end
local hand=a3(n,t)
local aM=TT().selection(n)or{}if#hand>0 and vw.count[i]~=nil then
local cQ={}
local mine=t.state=="T"and t.turn==i and(vw.step=="p"or vw.step=="e")for k=1,#hand do cQ[k]=mine and not a5(vw,hand,k)end
local dw=(t.state=="T"and t.turn==i)and aM.cur or nil
D.hand_bar(H2,"ru",TK.chars(hand),sw,sh,dw,nil,cQ)end
local line,aU=nil,nil
if t.state=="T"and aM.mode=="aim"and aM.list~=nil and aM.list[aM.who or 1]~=nil then
local k=aM.list[aM.who or 1]line,aU=OF.lang.fill("Aim at: @ (@ cards)",TT().name_of(t.seats[k]),tostring(vw.count[k]or 0)),"accent"elseif t.state=="T"and aM.mode=="wish"and aM.wishList~=nil then
line,aU=OF.lang.fill("Name: @",bA(aM.wishList[aM.wi or 1])),"accent"elseif t.state=="T"and vw.step=="r"and vw.pd~=nil and t.seats[vw.pd.actor]~=nil and t.seats[vw.pd.target]~=nil then
line=OF.lang.fill("@ - @",OF.lang.t(aY[vw.pd.kind]or""),
OF.lang.fill("@ aims at @",TT().name_of(t.seats[vw.pd.actor]),TT().name_of(t.seats[vw.pd.target])))aU=vw.pd.target==i and"accent"or nil
elseif t.state=="T"and vw.step=="n"then
line,aU=OF.lang.t("A hand is empty - Not So Fast?"),"accent"elseif t.state=="T"and vw.step=="g"and vw.pd~=nil and t.seats[vw.pd.target]~=nil then
line=OF.lang.fill("Giving to @ - @ left",TT().name_of(t.seats[vw.pd.target]),tostring(vw.pd.left))elseif vw.winner>0 and t.seats[vw.winner]~=nil and(t.state=="E"or t.state=="G")then
line,aU=OF.lang.fill("@ played out",TT().name_of(t.seats[vw.winner])),vw.winner==i and"gold"or nil
end
if line~=nil then D.line(H2,line,base-48,sw,aU or"gold",aU)end
end
G.DEF={key="rumpus",name="Rumpus",family="card",order=10,seats={2,6},thumb="rumpus",blurb="shed your hand while Rumpus cards turn the table over - lowest total wins",venues={palace=true,mode=true},clock={turn=600},slowGame=true,rulesets={{key="classic",name="Classic",clock=600,sheet={"2-6 players, 125 cards, seven each. Lay the open colour or number, or a wild.","Nothing fits? Take one, then lay any card that fits or pass.","Shadow (no colour, only on its number) and Stir turn a Rumpus card: it hits the whole table.","Encore: lay a second card. Snooze: a player sits out. Present: give two. Trade: swap two.","Starburst: name a colour or number. Four: a player takes four. Even Out: fill a smaller hand.","Bounce Back: throw a card aimed at you back. Not So Fast: a hand that just emptied takes 3.","Raspberry: only with exactly ten cards. A hand ends on an empty hand or an empty pile.","Cards left count (numbers face, others 10, Raspberry 50). Past 150 (5-6: 120) - lowest total wins.",}},{key="quick",name="Quick",clock=600,sheet={"As Classic, but one hand: the fewest points left wins.","Lay the open colour or number, or a wild; nothing fits: take one.","Shadow and Stir turn a Rumpus card. Bounce Back and Not So Fast answer out of turn.","Raspberry only with exactly ten cards. 20 s a turn.",}},{key="short",name="Short match",clock=600,sheet={"As Classic, but the match ends past 75 points (5-6 players: 60).","Lay the open colour or number, or a wild; nothing fits: take one.","Shadow and Stir turn a Rumpus card. Bounce Back and Not So Fast answer out of turn.","The lowest total wins.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,camera=G.camera,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
