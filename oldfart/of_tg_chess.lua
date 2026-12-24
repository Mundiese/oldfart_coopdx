OF=OF or{}
OF.tgchess=OF.tgchess or{}
local G=OF.tgchess
local function TT()return OF.ttcore end
local floor,aL,min,bq=math.floor,math.max,math.min,math.abs
G.SCALE=1.4
G.MOVE_FRAMES=14
G.LIFT=3
G.OFFERS=3
G.SETUP=45
local P_,N_,B_,R_,Q_,K_=1,2,3,4,5,6
G.PIECE_CHARS={"P","N","B","R","Q","K"}
local ah={}
local ao={["."]=0}for k,ch in ipairs(G.PIECE_CHARS)do
ah[k],ah[-k]=ch,string.lower(ch)ao[ch],ao[string.lower(ch)]=k,-k
end
ah[0]="."G.VALUE={1,3,3,5,9,0}
local function aa(s)return(s-1)%8 end
local function ad(s)return floor((s-1)/8)end
local function X(f,r)return r*8+f+1 end
G.file_of,G.rank_of,G.sq_at=aa,ad,X
local ak,aM,a1={},{},{}do
local NJ={{1,2},{2,1},{2,-1},{1,-2},{-1,-2},{-2,-1},{-2,1},{-1,2}}
local KJ={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}for s=1,64 do
local f,r=aa(s),ad(s)ak[s],aM[s],a1[s]={},{},{}for _,d in ipairs(NJ)do
local cb,rr=f+d[1],r+d[2]if cb>=0 and cb<8 and rr>=0 and rr<8 then ak[s][#ak[s]+1]=X(cb,rr)end
end
for k,d in ipairs(KJ)do
local ff,rr=f+d[1],r+d[2]if ff>=0 and ff<8 and rr>=0 and rr<8 then aM[s][#aM[s]+1]=X(ff,rr)end
local bC={}ff,rr=f+d[1],r+d[2]while ff>=0 and ff<8 and rr>=0 and rr<8 do
bC[#bC+1]=X(ff,rr)ff,rr=ff+d[1],rr+d[2]end
a1[s][k]=bC
end
end
end
local function ax(from,to,bV,cc)return(from-1)+(to-1)*64+(bV or 0)*4096+(cc or 0)*32768 end
local function aq(m)
local from=m%64+1
local to=floor(m/64)%64+1
return from,to,floor(m/4096)%8,floor(m/32768)end
G.enc,G.dec=ax,aq
local function R(b,s,by)
local f=aa(s)if by==1 then
if f<7 and s-7>=1 and b[s-7]==P_ then return true end
if f>0 and s-9>=1 and b[s-9]==P_ then return true end
else
if f>0 and s+7<=64 and b[s+7]==-P_ then return true end
if f<7 and s+9<=64 and b[s+9]==-P_ then return true end
end
local kn,bW=N_*by,K_*by
for _,t in ipairs(ak[s])do if b[t]==kn then return true end end
for _,t in ipairs(aM[s])do if b[t]==bW then return true end end
local cd,bD,bX=R_*by,B_*by,Q_*by
local ce=a1[s]for d=1,8 do
local a,c=d<=4 and cd or bD,bX
for _,t in ipairs(ce[d])do
local p=b[t]if p~=0 then
if p==a or p==c then return true end
break
end
end
end
return false
end
G.attacked=R
function G.in_check(br,a2)a2=a2 or br.side
return R(br.b,a2==1 and br.kw or br.kb,-a2)end
G.START="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
function G.from_fen(cA)
local parts={}for w in string.gmatch(cA,"%S+")do parts[#parts+1]=w end
local b={}for s=1,64 do b[s]=0 end
local r,f=7,0
for k=1,#parts[1]do
local bY=string.sub(parts[1],k,k)if bY=="/"then
r,f=r-1,0
elseif tonumber(bY)then
f=f+tonumber(bY)else
b[X(f,r)]=ao[bY]or 0
f=f+1
end
end
local aC={b=b,side=parts[2]=="b"and-1 or 1,ep=0,half=tonumber(parts[5]or"0")or 0,full=tonumber(parts[6]or"1")or 1}
local c=parts[3]or"-"aC.wk,aC.wq=string.find(c,"K",1,true)~=nil,string.find(c,"Q",1,true)~=nil
aC.bk,aC.bq=string.find(c,"k",1,true)~=nil,string.find(c,"q",1,true)~=nil
local e=parts[4]or"-"if e~="-"then aC.ep=X(string.byte(e,1)-97,tonumber(string.sub(e,2,2))-1)end
for s=1,64 do
if b[s]==K_ then aC.kw=s elseif b[s]==-K_ then aC.kb=s end
end
return aC
end
function G.copy(al)
local b={}for s=1,64 do b[s]=al.b[s]end
return{b=b,side=al.side,wk=al.wk,wq=al.wq,bk=al.bk,bq=al.bq,ep=al.ep,half=al.half,full=al.full,kw=al.kw,kb=al.kb}end
local function aN(list,from,to,bE,cf)if cf then
for bZ=Q_,N_,-1 do list[#list+1]=ax(from,to,bZ,bE)end
else
list[#list+1]=ax(from,to,0,bE)end
end
function G.pseudo(aD,list)list=list or{}
local b,P=aD.b,aD.side
for s=1,64 do
local p=b[s]*P
if p>0 then
if p==P_ then
local f,r=aa(s),ad(s)
local aO=s+8*P
local aP=(P==1 and r==6)or(P==-1 and r==1)if aO>=1 and aO<=64 and b[aO]==0 then
aN(list,s,aO,0,aP)
local cg=(P==1 and r==1)or(P==-1 and r==6)if cg and b[aO+8*P]==0 then list[#list+1]=ax(s,aO+8*P,0,1)end
end
for df=-1,1,2 do
if f+df>=0 and f+df<=7 then
local t=aO+df
if t>=1 and t<=64 then
if b[t]*P<0 then
aN(list,s,t,0,aP)elseif t==aD.ep and aD.ep~=0 then
list[#list+1]=ax(s,t,0,2)end
end
end
end
elseif p==N_ or p==K_ then
for _,t in ipairs(p==N_ and ak[s]or aM[s])do
if b[t]*P<=0 then list[#list+1]=ax(s,t,0,0)end
end
if p==K_ then
local ci=P==1 and 5 or 61
if s==ci and not R(b,s,-P)then
local b_,b0=P==1 and aD.wk or aD.bk,P==1 and aD.wq or aD.bq
if b_ and b[s+1]==0 and b[s+2]==0 and b[s+3]==R_*P
and not R(b,s+1,-P)and not R(b,s+2,-P)then
list[#list+1]=ax(s,s+2,0,3)end
if b0 and b[s-1]==0 and b[s-2]==0 and b[s-3]==0 and b[s-4]==R_*P
and not R(b,s-1,-P)and not R(b,s-2,-P)then
list[#list+1]=ax(s,s-2,0,3)end
end
end
else
local cj=a1[s]
local d0,d1=p==B_ and 5 or 1,p==R_ and 4 or 8
for d=d0,d1 do
for _,t in ipairs(cj[d])do
local q=b[t]*P
if q>0 then break end
list[#list+1]=ax(s,t,0,0)if q<0 then break end
end
end
end
end
end
return list
end
local function bb(aE,s)if s==5 then aE.wk,aE.wq=false,false
elseif s==61 then aE.bk,aE.bq=false,false
elseif s==1 then aE.wq=false
elseif s==8 then aE.wk=false
elseif s==57 then aE.bq=false
elseif s==64 then aE.bk=false end
end
function G.make(T,m)
local b,az=T.b,T.side
local from,to,bs,bk=aq(m)
local bF={b[to],T.wk,T.wq,T.bk,T.bq,T.ep,T.half,T.kw,T.kb}
local p=b[from]
local b8=b[to]b[from]=0
b[to]=bs>0 and bs*az or p
if bk==2 then
local bd=to-8*az
bF[10]=b[bd]b[bd]=0
b8=-P_*az
elseif bk==3 then
if to>from then b[from+1],b[from+3]=b[from+3],0 else b[from-1],b[from-4]=b[from-4],0 end
end
if p==K_ then T.kw=to elseif p==-K_ then T.kb=to end
bb(T,from)bb(T,to)T.ep=bk==1 and(from+8*az)or 0
T.half=(bq(p)==P_ or b8~=0)and 0 or T.half+1
if az==-1 then T.full=T.full+1 end
T.side=-az
return bF
end
function G.unmake(ae,m,ag)
local b=ae.b
local from,to,b1,bG=aq(m)ae.side=-ae.side
local bl=ae.side
local p=b[to]if b1>0 then p=P_*bl end
b[from]=p
b[to]=ag[1]if bG==2 then
b[to-8*bl]=ag[10]elseif bG==3 then
if to>from then b[from+3],b[from+1]=b[from+1],0 else b[from-4],b[from-1]=b[from-1],0 end
end
ae.wk,ae.wq,ae.bk,ae.bq,ae.ep,ae.half,ae.kw,ae.kb=ag[2],ag[3],ag[4],ag[5],ag[6],ag[7],ag[8],ag[9]if bl==-1 then ae.full=ae.full-1 end
end
function G.legal(aQ)
local out={}
local bH=aQ.side
for _,m in ipairs(G.pseudo(aQ))do
local u=G.make(aQ,m)if not R(aQ.b,bH==1 and aQ.kw or aQ.kb,-bH)then out[#out+1]=m end
G.unmake(aQ,m,u)end
return out
end
function G.perft(aF,a3)if a3==0 then return 1 end
local bI=aF.side
local n=0
for _,m in ipairs(G.pseudo(aF))do
local u=G.make(aF,m)if not R(aF.b,bI==1 and aF.kw or aF.kb,-bI)then
n=n+(a3==1 and 1 or G.perft(aF,a3-1))end
G.unmake(aF,m,u)end
return n
end
function G.key(aX)
local cells={}for s=1,64 do cells[s]=ah[aX.b[s]]end
local ep=0
if aX.ep~=0 then
for _,m in ipairs(G.legal(aX))do
local _,_,_,ck=aq(m)if ck==2 then ep=aX.ep break end
end
end
return table.concat(cells)..(aX.side==1 and"w"or"b")..G.castle_text(aX)..ep
end
function G.castle_text(bt)
local c=(bt.wk and"K"or"")..(bt.wq and"Q"or"")..(bt.bk and"k"or"")..(bt.bq and"q"or"")return c==""and"-"or c
end
function G.insufficient(cB)
local am,aA,light,dark=0,0,0,0
for s=1,64 do
local p=bq(cB.b[s])if p==P_ or p==R_ or p==Q_ then return false end
if p==N_ then am,aA=am+1,aA+1 end
if p==B_ then
am=am+1
if(aa(s)+ad(s))%2==0 then dark=dark+1 else light=light+1 end
end
end
if am<=1 then return true end
return aA==0 and(light==0 or dark==0)end
function G.has_mating_material(cC,cl)for s=1,64 do
local p=cC.b[s]*cl
if p>0 and p~=K_ then return true end
end
return false
end
function G.material(cD,cm)
local bJ=0
for s=1,64 do
local p=cD.b[s]*cm
if p>0 then bJ=bJ+G.VALUE[p]end
end
return bJ
end
function G.board_text(cE)
local cells={}for s=1,64 do cells[s]=ah[cE.b[s]]end
return table.concat(cells)end
G.CLOCKS={{base=10*60*30,inc=5*30},{base=5*60*30,inc=3*30},false}G.UNTIMED_MOVE=60*30
local function now()return TT()~=nil and TT().now()or 0 end
local function other(cn,co)return co==cn.white and cn.black or cn.white end
local function bB(cO,cp)return cp==cO.white and 1 or-1 end
local function bu(bK,bL)if not bK.timed then return end
local used=aL(0,now()-(bK.turnAt or now()))bK.tleft[bL]=bK.tleft[bL]-used
bK.turnAt=now()end
function G.host_new(gs,rs,order,cF)gs.rng=cF
gs.white,gs.black=order[1],order[2]gs.turn=gs.white
gs.pos=G.from_fen(G.START)gs.rep={[G.key(gs.pos)]=1}gs.last,gs.check,gs.reason,gs.offer=nil,false,nil,0
gs.offers={[gs.white]=0,[gs.black]=0}
local c=G.CLOCKS[rs or 1]gs.timed=c~=false and c~=nil
if gs.timed then
gs.inc=c.inc
gs.tleft={[gs.white]=c.base,[gs.black]=c.base}gs.clock=c.base
else
gs.tleft={[gs.white]=0,[gs.black]=0}end
gs.turnAt=now()+G.SETUP
end
local function a4(ap,mover)
local bf=ap.pos
local key=G.key(bf)ap.rep[key]=(ap.rep[key]or 0)+1
local b2=G.legal(bf)ap.check=G.in_check(bf)if#b2==0 then
ap.over=true
if ap.check then ap.reason,ap.winner="mate",mover else ap.reason="stalemate"end
elseif G.insufficient(bf)then
ap.over,ap.reason=true,"material"elseif bf.half>=100 then
ap.over,ap.reason=true,"fifty"elseif ap.rep[key]>=3 then
ap.over,ap.reason=true,"repetition"end
end
function G.host_ask(N,O,bw,x,y)if N.over then return false,"over"end
if O~=N.white and O~=N.black then return false,"seat"end
if bw=="m"then
local code=floor(tonumber(x)or-1)if code<0 or code>4095 then return false,"move"end
local from,to=code%64+1,floor(code/64)+1
local b3=floor(tonumber(y)or 0)
local pick=nil
for _,m in ipairs(G.legal(N.pos))do
local f,t,p=aq(m)if f==from and t==to and(p==0 or p==b3)then pick=m break end
end
if pick==nil then return false,"move"end
bu(N,O)if N.timed and N.tleft[O]<=0 then
return G.flag_fall(N,O)end
G.make(N.pos,pick)
local _,_,_,cq=aq(pick)N.last={from=from,to=to,flag=cq}if N.offer~=O then N.offer=0 end
if N.timed then N.tleft[O]=N.tleft[O]+N.inc end
N.evVal=(from-1)+(to-1)*64
a4(N,O)if not N.over then
N.turn=other(N,O)N.clock=N.timed and N.tleft[N.turn]or nil
end
N.turnAt=now()return true
elseif bw=="d"then
bu(N,O)if N.offer==other(N,O)then
N.over,N.reason=true,"agreed"return true
end
if N.offer==O or N.offers[O]>=G.OFFERS then return false,"offer"end
N.offer=O
N.offers[O]=N.offers[O]+1
N.ev={"o",O,0}N.clock=N.timed and aL(1,N.tleft[O])or nil
return true
elseif bw=="r"then
N.over,N.reason,N.winner=true,"resign",other(N,O)return true
elseif bw=="F"then
if N.autoFlag~=O then return false,"flag"end
N.autoFlag=nil
return G.flag_fall(N,O)end
return false,"act"end
function G.flag_fall(bg,bM)bg.tleft[bM]=0
bg.over=true
local bh=other(bg,bM)if G.has_mating_material(bg.pos,bB(bg,bh))then
bg.reason,bg.winner="flag",bh
else
bg.reason="flagdraw"end
return true
end
function G.host_auto(a5,a6)if a5.over or(a6~=a5.white and a6~=a5.black)then return nil end
if a5.timed and a5.tleft[a6]-(now()-(a5.turnAt or now()))<=1 then
a5.autoFlag=a6
return"F"end
local a7=G.legal(a5.pos)if#a7==0 then return nil end
local m=a7[a5.rng:int(1,#a7)]
local from,to,b4=aq(m)return"m",(from-1)+(to-1)*64,b4>0 and Q_ or 0
end
function G.host_standin(cr,cP)if cr.over then return nil end
local aY=cr.pos
local bx=G.legal(aY)if#bx==0 then return nil end
local best,aG=nil,-1
for _,m in ipairs(bx)do
local from,to,a8=aq(m)
local score=cr.rng:int(0,9)/10
local bi=bq(aY.b[to])if bi>0 then score=score+G.VALUE[bi]*10 end
if a8==Q_ then score=score+80 end
if a8~=0 and a8~=Q_ then score=score-50 end
local u=G.make(aY,m)if#G.legal(aY)==0 and G.in_check(aY)then score=score+1000 end
G.unmake(aY,m,u)if score>aG then best,aG=m,score end
end
local from,to,b5=aq(best)return"m",(from-1)+(to-1)*64,b5
end
function G.host_leave(bN,bO)bN.forfeit=bO
bN.over,bN.reason,bN.winner=true,"forfeit",other(bN,bO)end
function G.result(aB)
local aR=aB.winner
if aB.reason==nil and aB.pos~=nil then
local w,b=G.material(aB.pos,1),G.material(aB.pos,-1)if w~=b then aR=w>b and aB.white or aB.black end
aB.reason=aR~=nil and"material_count"or"cap"end
local rows={}for _,s in ipairs({aB.white,aB.black})do
if s~=aB.forfeit then rows[#rows+1]={seat=s,score=s==aR and 1 or 0}end
end
if aB.forfeit~=nil then rows[#rows+1]={seat=aB.forfeit,score=-1}end
return rows
end
G.REASONS={mate="M",stalemate="S",material="I",fifty="F",repetition="R",agreed="A",resign="Q",flag="T",flagdraw="D",forfeit="L",material_count="C",cap="X"}
local aH={}for word,code in pairs(G.REASONS)do aH[code]=word end
local function bj(frames)return tostring(aL(0,floor((frames or 0)/3)))end
function G.public(av)
local aZ=av.pos
local cs=av.last~=nil and(av.last.from.."."..av.last.to.."."..av.last.flag)or"0"return table.concat({"C"..G.board_text(aZ),tostring(av.white),tostring(av.black),aZ.side==1 and"w"or"b",G.castle_text(aZ),tostring(aZ.ep),tostring(aZ.half),tostring(aZ.full),cs,av.check and"1"or"0",av.reason~=nil and G.REASONS[av.reason]or"-",bj(av.tleft[av.white]),bj(av.tleft[av.black]),tostring(av.offer or 0)},"|")end
function G.read(cG)
local f={}for part in string.gmatch((cG or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<14 or string.sub(f[1],1,1)~="C"or#f[1]~=65 then return nil end
local b={}for s=1,64 do b[s]=ao[string.sub(f[1],s+1,s+1)]or 0 end
local ay={b=b,side=f[4]=="b"and-1 or 1,ep=tonumber(f[6])or 0,half=tonumber(f[7])or 0,full=tonumber(f[8])or 1}
local c=f[5]ay.wk,ay.wq=string.find(c,"K",1,true)~=nil,string.find(c,"Q",1,true)~=nil
ay.bk,ay.bq=string.find(c,"k",1,true)~=nil,string.find(c,"q",1,true)~=nil
for s=1,64 do
if b[s]==K_ then ay.kw=s elseif b[s]==-K_ then ay.kb=s end
end
if ay.kw==nil or ay.kb==nil then return nil end
local cH={pos=ay,white=tonumber(f[2])or 0,black=tonumber(f[3])or 0,check=f[10]=="1",reason=aH[f[11]],tw=(tonumber(f[12])or 0)*3,tb=(tonumber(f[13])or 0)*3,offer=tonumber(f[14])or 0,lastText=f[9]}
local a,cQ,ct=string.match(f[9],"^(%d+)%.(%d+)%.(%d+)$")if a~=nil then cH.last={from=tonumber(a),to=tonumber(cQ),flag=tonumber(ct)}end
return cH
end
function G.view_legal(b6)if b6.legal==nil then b6.legal=G.legal(b6.pos)end
return b6.legal
end
local function ai(cI,i)if i==cI.white then return 1 end
if i==cI.black then return-1 end
return nil
end
G.TONE={{244,232,206},{52,44,40}}
function G.seat_tone(t,i)
local cu=t.vw
if not cu then return nil end
if i==cu.white then return G.TONE[1]end
if i==cu.black then return{150,150,160}end
return nil
end
function G.clock_left(t,bP)
local bQ=t.vw
if not bQ then return 0 end
if t.state=="T"and bQ.pos.side==bP and bQ.reason==nil and t.rs~=3 then return TT().left(t)end
return bP==1 and bQ.tw or bQ.tb
end
function G.clock_text(frames)
local s=aL(0,floor(frames/30+0.99))if frames<20*30 and frames>0 then
local bz=aL(0,floor(frames/3))return string.format("%.0f.%.0f",floor(bz/10),bz%10)end
return string.format("%.0f:%02.0f",floor(s/60),s%60)end
function G.seat_word(t,i)
local cJ=t.vw
if not cJ then return nil end
local bn=ai(cJ,i)if bn==nil then return nil end
local name=bn==1 and OF.lang.t("White")or OF.lang.t("Black")if t.rs==3 then return name end
return OF.lang.fill("@ - @",name,G.clock_text(G.clock_left(t,bn)))end
function G.status(n,t,i)
local b7=t.vw
if not b7 or t.state~="T"then return nil end
local b9=TT().selection(n)if t.turn==i then
if b9~=nil and b9.promo~=nil then return OF.lang.t("Promote - pick a piece"),"good"end
if b7.check then return OF.lang.t("Check! Your move"),"bad"end
return OF.lang.t("Your move"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
if b7.check then return OF.lang.fill("@ is in check",TT().name_of(g)),"warn"end
return OF.lang.fill(b7.pos.side==1 and"@ to move - White"or"@ to move - Black",TT().name_of(g)),"ink"end
function G.hints(t,i)
local n=TT().my_seat()
local aI=n~=nil and TT().selection(n)or nil
if t.turn~=i or t.state~="T"then return{{"Stick",OF.lang.t("Look")}}end
if aI~=nil and aI.promo~=nil then
return{{"Stick",OF.lang.t("Piece")},{"A",OF.lang.t("Promote")},{"B",OF.lang.t("Back")}}end
if aI~=nil and aI.ymenu then
return{{"A",OF.lang.t("Offer a draw")},{"Y",OF.lang.t("Resign")},{"B",OF.lang.t("Back")}}end
local cv=t.vw
local rows={{"Stick",OF.lang.t("Square")}}rows[#rows+1]={"A",aI~=nil and aI.pick~=nil and OF.lang.t("Move")or OF.lang.t("Pick")}if aI~=nil and aI.pick~=nil then rows[#rows+1]={"B",OF.lang.t("Back")}end
if cv and cv.offer~=0 and cv.offer~=i then
rows[#rows+1]={"Y",OF.lang.t("Accept the draw")}else
rows[#rows+1]={"Y",OF.lang.t("Draw or resign")}end
return rows
end
G.PROMOS={Q_,R_,B_,N_}G.PROMO_NAMES={"Queen","Rook","Bishop","Knight"}
function G.moves_from(cR,s)
local out,any={},false
for _,m in ipairs(G.view_legal(cR))do
local from,to,bA=aq(m)if from==s then
out[to]=out[to]or{}if bA>0 then out[to][#out[to]+1]=bA end
any=true
end
end
return any and out or nil
end
local function U(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
function G.input(n,t,i,c,dx,dy,J)
local bo=t.vw
if not bo or t.state~="T"then return end
local aS=ai(bo,i)if aS==nil then return end
if J.ver~=t.version then
if t.turn~=i or J.board~=t.pub then J.pick,J.promo,J.ymenu=nil,nil,nil end
J.ver,J.board=t.version,t.pub
end
J.cur=J.cur or(aS==1 and X(4,1)or X(4,6))if J.promo~=nil then
if dx~=0 or dy~=0 then J.promo.k=(J.promo.k-1+(dx~=0 and dx or-dy))%4+1 end
if U(c,A_BUTTON or 0x8000)then
local p=J.promo
J.promo,J.pick=nil,nil
TT().move(n,t,"m",(p.from-1)+(p.to-1)*64,G.PROMOS[p.k])elseif U(c,B_BUTTON or 0x4000)then
J.promo=nil
end
return
end
if dx~=0 or dy~=0 then
local f,r=aa(J.cur)+dx*aS,ad(J.cur)+dy*aS
J.cur=X(aL(0,min(7,f)),aL(0,min(7,r)))end
if t.turn~=i then return end
if J.ymenu then
if U(c,A_BUTTON or 0x8000)then
J.ymenu=nil
TT().move(n,t,"d")elseif U(c,Y_BUTTON or 0x0080)then
J.ymenu=nil
TT().move(n,t,"r")elseif U(c,B_BUTTON or 0x4000)then
J.ymenu=nil
end
return
end
if U(c,Y_BUTTON or 0x0080)then
if bo.offer~=0 and bo.offer~=i then TT().move(n,t,"d")else J.ymenu=true end
return
end
if U(c,B_BUTTON or 0x4000)then J.pick=nil end
if not U(c,A_BUTTON or 0x8000)then return end
local here=bo.pos.b[J.cur]if J.pick~=nil then
local moves=G.moves_from(bo,J.pick)
local to=moves~=nil and moves[J.cur]or nil
if to~=nil then
if#to>0 then
J.promo={from=J.pick,to=J.cur,k=1}else
local from=J.pick
J.pick=nil
TT().move(n,t,"m",(from-1)+(J.cur-1)*64,0)end
return
end
if J.cur==J.pick then J.pick=nil return end
end
if here*aS>0 and G.moves_from(bo,J.cur)~=nil then J.pick=J.cur end
end
local function aj(s)
local sq=OF.tablekit.BOARD_SQ*G.SCALE
return(aa(s)-3.5)*sq,(3.5-ad(s))*sq
end
G.sq_xz=aj
function G.board_yaw(n,cK)return OF.ttdraw.yaw_between(n,cK.white,cK.black)end
G.seen={}
local function aJ()return OF.util.optional("get_global_timer",0)or 0 end
local GEO={}for k,cL in ipairs({"p","n","b","r","q","k"})do
GEO[k]="of_tt_chess_"..cL.."_w_geo"GEO[-k]="of_tt_chess_"..cL.."_b_geo"end
function G.props(n,t,D,cS)
local vw=t.vw
if not vw then return end
local TK=OF.tablekit
local yaw=G.board_yaw(n,vw)
local k=TK.PIECE_MODEL_K*G.SCALE
local top=TK.BOARD_TOP*G.SCALE
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board","of_tt_board8_geo",x,y,z,k,yaw)
local b=vw.pos.b
local ab=vw.last
local aT=G.seen[n]if aT==nil or aT.text~=vw.lastText then
G.seen[n]={text=vw.lastText,at=aT==nil and-9999 or aJ()}aT=G.seen[n]end
local ca=aJ()-aT.at
local a9=ab~=nil and ca<G.MOVE_FRAMES
local aw,aU=nil,nil
if a9 and ab.flag==3 then
if ab.to>ab.from then aw,aU=ab.from+3,ab.from+1 else aw,aU=ab.from-4,ab.from-1 end
end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local bR=mine~=nil and ai(vw,mine)or nil
local a_=bR~=nil and TT().selection(n)or nil
local aV=a_~=nil and t.state=="T"and t.turn==mine
for s=1,64 do
local p=b[s]if p~=0 then
local lx,lz=aj(s)
local ly=top
local from=(a9 and s==ab.to)and ab.from or((a9 and s==aU)and aw or nil)if from~=nil then
local fx,fz=aj(from)
local cw=bq(p)==N_ and 10 or 4
lx,ly,lz=D.move(fx,top,fz,lx,top,lz,ca,G.MOVE_FRAMES,cw*G.SCALE)end
if aV and a_.pick==s then ly=ly+G.LIFT*G.SCALE end
local px,py,pz=D.at(n,lx,ly,lz,yaw)D.put(n,"p"..s,GEO[p],px,py,pz,k,p>0 and(yaw+0x8000)%0x10000 or yaw)end
end
if ab~=nil then
for w,s in ipairs({ab.from,ab.to})do
local cT,cU=aj(s)
local cV,py,cW=D.at(n,cT,top,cU,yaw)D.put(n,"last"..w,"of_tt_lastmove_geo",cV,py,cW,k,yaw)end
end
if vw.check then
local ks=vw.pos.side==1 and vw.pos.kw or vw.pos.kb
local cX,cY=aj(ks)
local cZ,py,c_=D.at(n,cX,top,cY,yaw)D.put(n,"check","of_tt_check_geo",cZ,py,c_,k,yaw)end
if a_==nil or t.state~="T"or not vw.pos or vw.reason~=nil then return end
local cM=a_.cur or(bR==1 and X(4,1)or X(4,6))
local c0,c1=aj(cM)
local qx,qy,qz=D.at(n,c0,top+0.2*G.SCALE,c1,yaw)D.put(n,"cursor","of_tt_cursor_geo",qx,qy,qz,k*(aV and 1 or 0.85),yaw)if aV and a_.pick~=nil then
local moves=G.moves_from(vw,a_.pick)for to in pairs(moves or{})do
local c2,c3=aj(to)
local f=b[to]~=0 and 3.2 or 1.7
local dx,dy,dz=D.at(n,c2,top-0.3*G.SCALE*(f-1)+0.1*G.SCALE,c3,yaw)D.put(n,"dot"..to,"of_tt_dot_geo",dx,dy,dz,k*f,yaw)end
end
end
function G.camera(n,t,i,D)
local cx=t.vw
if not cx then return nil end
local yaw=G.board_yaw(n,cx)
local aW=ai(cx,i)if aW==nil then
local c,s=TT().spot(n),TT().seat_spot(n,i)if c==nil or s==nil then return nil end
local a=yaw*math.pi/0x8000
aW=((s.x-c.x)*math.sin(a)+(s.z-c.z)*math.cos(a))>=0 and 1 or-1
end
local c4,py,c5=D.at(n,0,236,aW*168,yaw)
local c6,fy,c7=D.at(n,0,0,aW*14,yaw)return"chess"..aW,c4,py,c5,c6,fy,c7
end
local aK={mate="Checkmate",stalemate="Stalemate - a draw",material="Draw - neither side can mate",fifty="Draw - fifty moves without a capture or a pawn move",repetition="Draw - the same position three times",agreed="Draw agreed",resign="Resigned",flag="Time - the flag fell",flagdraw="Time - a draw (a lone king cannot mate)",forfeit="The other player left",material_count="Time is up - more material wins",cap="Time is up - a draw",}G.END_WORDS=aK
function G.hud(n,t,i,H2,sw,sh,D)
local bp=t.vw
if not bp then return end
local ba=ai(bp,i)
local y=floor(H2.MARGIN+60)if t.state=="G"or bp.reason~=nil then
local bS=OF.lang.t(aK[bp.reason or"cap"]or"Game over")
local w=H2.ink_width(bS,"body")+48
H2.plate(floor((sw-w)/2),y,w,38,{strip="gold"})H2.text_mid(bS,sw/2,y+19,"body","gold",255,"center")return
end
if ba==nil then return end
local cy=150
local x0=floor(sw/2-cy-6)for c8,s in ipairs({ba,-ba})do
local x=x0+(c8-1)*(cy+12)
local live=t.state=="T"and bp.pos.side==s
local left=G.clock_left(t,s)H2.plate(x,y,cy,40,{strip=live and"good"or nil,lit=live})D.disc(H2,x+20,y+20,10,s==1 and G.TONE[1]or G.TONE[2],255)
local word=t.rs==3 and(s==ba and OF.lang.t("You")or OF.lang.t("Them"))or G.clock_text(left)
local cz=(t.rs~=3 and left<30*30)and"bad"or(live and"ink"or"ink2")H2.text_mid(word,x+40,y+20,"body",cz,255,"left")end
local a0=TT().selection(n)
local yy=y+50
if a0~=nil and a0.promo~=nil then
local w=4*110+24
local x=floor((sw-w)/2)H2.plate(x,yy,w,48,{strip="good"})for k2,name in ipairs(G.PROMO_NAMES)do
local cN=x+12+(k2-1)*110
if k2==a0.promo.k then H2.rect(cN,yy+6,104,36,"good",90)end
H2.text_mid(OF.lang.t(name),cN+52,yy+24,"body",k2==a0.promo.k and"ink"or"ink2",255,"center")end
elseif a0~=nil and a0.ymenu then
local bT=OF.lang.t("A: offer a draw - Y: resign - B: back")
local w=H2.ink_width(bT,"body")+48
H2.plate(floor((sw-w)/2),yy,w,38,{strip="warn"})H2.text_mid(bT,sw/2,yy+19,"body","warn",255,"center")elseif bp.offer~=0 then
local bU=bp.offer==i and OF.lang.t("You offered a draw")or OF.lang.t("A draw is offered - Y accepts, a move declines")
local w=H2.ink_width(bU,"body")+48
H2.plate(floor((sw-w)/2),yy,w,38,{strip="info"})H2.text_mid(bU,sw/2,yy+19,"body","info",255,"center")end
end
function G.hear(n,t,e)if e.kind=="o"then OF.ttdraw.play(n,"call")end
end
G.DEF={key="chess",name="Chess",family="board",seats={2,2},order=10,thumb="chess",blurb="checkmate the king - castling, en passant and promotion, on a chess clock",venues={palace=true,mode=true},moveSound="knock",setup=G.SETUP,clock={turn=G.UNTIMED_MOVE},rulesets={{key="classic",name="Classic 10 + 5",clock=G.CLOCKS[1].base,sheet={"2 players. White is drawn at random and moves first.","Checkmate wins. Castling, en passant, promotion (your pick).","Draws: stalemate, a third repetition, 50 moves, no mating material.","Y: offer a draw (the other's Y accepts) - Y twice: resign.","10 minutes each, +5 s a move. The flag falls: you lose.",}},{key="quick",name="Quick 5 + 3",clock=G.CLOCKS[2].base,sheet={"2 players. White is drawn at random and moves first.","Checkmate wins. Castling, en passant, promotion (your pick).","Draws: stalemate, a third repetition, 50 moves, no mating material.","Y: offer a draw (the other's Y accepts) - Y twice: resign.","5 minutes each, +3 s a move. The flag falls: you lose.",}},{key="untimed",name="Untimed",clock=G.UNTIMED_MOVE,sheet={"2 players. White is drawn at random and moves first.","Checkmate wins. Castling, en passant, promotion (your pick).","Draws: stalemate, a third repetition, 50 moves, no mating material.","Y: offer a draw (the other's Y accepts) - Y twice: resign.","No game clock: 60 s a move, then a move is made for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
