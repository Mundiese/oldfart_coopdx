OF=OF or{}
OF.tgrungs=OF.tgrungs or{}
local G=OF.tgrungs
local function TT()return OF.ttcore end
local function DK()return OF.tgdecks end
local TK=OF.tablekit
local floor,a4,min=math.floor,math.max,math.min
G.HAND,G.MOST_SEATS=10,6
G.SPARK,G.PAUSE=48,49
G.COLOUR_WORDS={[0]="Ruby","Saffron","Jade","Royal"}G.PH={{{"s",3},{"s",3}},{{"s",3},{"r",4}},{{"s",4},{"r",4}},{{"r",7}},{{"r",8}},{{"r",9}},{{"s",4},{"s",4}},{{"c",7}},{{"s",5},{"s",2}},{{"s",5},{"s",3}},}G.PH_WORD={"two sets of 3","a set of 3 and a run of 4","a set of 4 and a run of 4","a run of 7","a run of 8","a run of 9","two sets of 4","seven cards of one colour","a set of 5 and a set of 2","a set of 5 and a set of 3"}G.KIND_WORD={s="set",r="run",c="colour"}
local aT="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function T(id)return string.sub(aT,id+1,id+1)end
local function O(bz)if bz==nil or bz==""then return nil end
local k=string.find(aT,bz,1,true)return k~=nil and k-1 or nil
end
G.ch_of,G.id_of=T,O
local function al(id)if id==nil then return nil end
if id==G.SPARK then return"w"end
if id==G.PAUSE then return"p"end
return"n",floor(id/12),id%12+1
end
function G.points(id)
local k,_,n=al(id)if k=="w"then return 25 elseif k=="p"then return 15 elseif k=="n"then return n>=10 and 10 or 5 end
return 0
end
function G.deck()
local out={}for id=0,47 do out[#out+1]=id out[#out+1]=id end
for _=1,8 do out[#out+1]=G.SPARK end
for _=1,4 do out[#out+1]=G.PAUSE end
return out
end
local function sorted(list)
local aU={}for _,bO in ipairs(list)do aU[#aU+1]=O(bO)end
table.sort(aU)
local out={}for k,id in ipairs(aU)do out[k]=T(id)end
return table.concat(out)end
local function add(hand,bQ)return sorted(TK.chars((hand or"")..bQ))end
local function without(hand,k)return string.sub(hand,1,k-1)..string.sub(hand,k+1)end
function G.make_meld(aD,kind,size)
local ai,a5={},0
for _,id in ipairs(aD)do
local k,c,n=al(id)if k=="p"or k==nil then return nil end
if k=="w"then a5=a5+1 else ai[#ai+1]={id=id,c=c,n=n}end
end
if#aD<size or#ai<1 or#aD>12+(kind=="r"and 0 or 6)then return nil end
if kind=="s"then
for _,x in ipairs(ai)do if x.n~=ai[1].n then return nil end end
local aF={}for _,id in ipairs(aD)do aF[#aF+1]=T(id)end
return{k="s",v=ai[1].n,cards=table.concat(aF)}elseif kind=="c"then
for _,x in ipairs(ai)do if x.c~=ai[1].c then return nil end end
local aG={}for _,id in ipairs(aD)do aG[#aG+1]=T(id)end
return{k="c",v=ai[1].c,cards=table.concat(aG)}end
local L=#aD
local lo,hi,at=99,0,{}for _,x in ipairs(ai)do
if at[x.n]then return nil end
at[x.n]=x.id
lo,hi=min(lo,x.n),a4(hi,x.n)end
if hi-lo+1>L then return nil end
local s=min(lo,12-L+1)if s<1 or s+L-1<hi then return nil end
local out={}for n=s,s+L-1 do out[#out+1]=T(at[n]or G.SPARK)end
return{k="r",v=s,cards=table.concat(out)}end
function G.hit(m,id)
local k,c,n=al(id)if k==nil or k=="p"then return nil end
local ch=T(id)
local L=#m.cards
if L>=14 then return nil end
if m.k=="s"then
if k=="w"or n==m.v then return{k="s",v=m.v,cards=m.cards..ch}end
elseif m.k=="c"then
if k=="w"or c==m.v then return{k="c",v=m.v,cards=m.cards..ch}end
else
if k=="w"then
if m.v+L<=12 then return{k="r",v=m.v,cards=m.cards..ch}end
if m.v>=2 then return{k="r",v=m.v-1,cards=ch..m.cards}end
elseif n==m.v+L and n<=12 then
return{k="r",v=m.v,cards=m.cards..ch}elseif n==m.v-1 then
return{k="r",v=n,cards=ch..m.cards}end
end
return nil
end
local function a6(v)return T(v)end
local function candidates(hand,used,kind,size)
local aV,aH,out={},{},{}for p=1,#hand do
if not used[p]then
local k,c,n=al(hand[p])if k=="w"then aH[#aH+1]=p elseif k=="n"then aV[#aV+1]={p=p,c=c,n=n}end
end
end
local function a7(bA,need)if need>#aH then return nil end
for w=1,need do bA[#bA+1]=aH[w]end
return bA
end
if kind=="s"or kind=="c"then
for key=(kind=="s"and 1 or 0),(kind=="s"and 12 or 3)do
local mine={}for _,x in ipairs(aV)do if(kind=="s"and x.n or x.c)==key then mine[#mine+1]=x.p end end
for m=min(#mine,size),1,-1 do
local a8={}for q=1,m do a8[q]=mine[q]end
a8=a7(a8,size-m)if a8~=nil then out[#out+1]=a8 end
end
end
else
for s=1,13-size do
local ps,aP,got={},0,0
for n=s,s+size-1 do
local f=nil
for _,x in ipairs(aV)do if x.n==n then f=x.p break end end
if f~=nil then ps[#ps+1]=f got=got+1 else aP=aP+1 end
end
if got>=1 then
ps=a7(ps,aP)if ps~=nil then out[#out+1]=ps end
end
end
end
return out
end
function G.solve(hand,phase)
local spec=G.PH[phase]if spec==nil then return nil end
local function go(g,used,aW)if g>#spec then return aW end
for _,bF in ipairs(candidates(hand,used,spec[g][1],spec[g][2]))do
local u2={}for k in pairs(used)do u2[k]=true end
for _,p in ipairs(bF)do u2[p]=true end
aW[g]=bF
local got=go(g+1,u2,aW)if got~=nil then return got end
end
aW[g]=nil
return nil
end
return go(1,{},{})end
local function am(bR)
local m=0
for _,p in ipairs(bR)do m=m|(1<<(p-1))end
return m
end
local function ab(hand,m)
local out={}for p=1,#hand do if(m>>(p-1))&1==1 then out[#out+1]=hand[p]end end
return out
end
G.mask_of=am
local function aI(hand,phase,m1,m2)
local spec=G.PH[phase]if spec==nil then return nil end
if#spec==1 then
if m2~=0 then return nil end
local g=G.make_meld(ab(hand,m1),spec[1][1],spec[1][2])return g~=nil and{g}or nil
end
if m1&m2~=0 or m1==0 or m2==0 then return nil end
for _,pair in ipairs({{m1,m2},{m2,m1}})do
local a=G.make_meld(ab(hand,pair[1]),spec[1][1],spec[1][2])
local b=G.make_meld(ab(hand,pair[2]),spec[2][1],spec[2][2])if a~=nil and b~=nil then return{a,b}end
end
return nil
end
local function R(bG,i)return bG.hand[i]~=nil and not bG.gone[i]end
local function ae(bH)
local c=0
for _,i in ipairs(bH.order)do if R(bH,i)then c=c+1 end end
return c
end
local function ad(aQ,from)
local at=0
for k,i in ipairs(aQ.order)do if i==from then at=k end end
for step=1,#aQ.order*2 do
local i=aQ.order[(at-1+step)%#aQ.order+1]if R(aQ,i)then
if aQ.skip[i]then aQ.skip[i]=nil else return i end
end
end
return nil
end
local function a9(ax)if#ax.deck==0 then
if#ax.disc<=1 or(ax.reshuf or 0)>=1 then return nil end
ax.reshuf=(ax.reshuf or 0)+1
local top=table.remove(ax.disc)ax.deck=TK.shuffle(ax.disc,function(k)return ax.rng:int(0,k-1)end)ax.disc={top}end
return table.remove(ax.deck)end
local function aL(bS)return bS.rs==2 and 5 or 10 end
local function ba(X,first)
local bI=TK.shuffle(G.deck(),function(k)return X.rng:int(0,k-1)end)X.deck,X.disc,X.melds,X.skip,X.reshuf={},{},{},{},0
for k,id in ipairs(bI)do X.deck[k]=T(id)end
for _,i in ipairs(X.order)do
if R(X,i)then
local got={}for _=1,G.HAND do got[#got+1]=a9(X)end
X.hand[i]=sorted(got)X.laid[i]=false
end
end
for _=1,#X.deck do
local bB=table.remove(X.deck)if O(bB)~=G.PAUSE then X.disc={bB}break end
table.insert(X.deck,1,bB)end
X.handNo=(X.handNo or 0)+1
X.starter=first
X.turn,X.step,X.winner,X.last=first,"d",0,{}end
local function aa(gs,out)gs.last={}
local ay=false
for _,i in ipairs(gs.order)do
if R(gs,i)then
local p=0
if i~=out then for k=1,#gs.hand[i]do p=p+G.points(O(string.sub(gs.hand[i],k,k)))end end
gs.last[i]=p
gs.pts[i]=(gs.pts[i]or 0)+p
if gs.laid[i]then
gs.phase[i]=gs.phase[i]+1
if gs.phase[i]>aL(gs)then ay=true end
end
end
end
gs.winner=out or 0
gs.turn=0
gs.ev={"h",out or 0,0}if ay or ae(gs)<2 then
gs.over=true
return
end
gs.roundOver,gs.wait,gs.round=true,240,gs.handNo
end
function G.host_round(bn)ba(bn,ad(bn,bn.starter)or bn.order[1])end
function G.host_new(aw,rs,order,bJ)aw.rng,aw.rs=bJ,rs or 1
aw.hand,aw.gone,aw.laid,aw.phase,aw.pts,aw.last={},{},{},{},{},{}for _,i in ipairs(order)do
aw.hand[i],aw.phase[i],aw.pts[i]="",1,0
end
ba(aw,order[1])end
local function aB(bb,bd)bb.step="d"bb.turn=ad(bb,bd)or 0
bb.ev=bb.ev or{"c",bd,0}end
function G.host_ask(P,N,az,x,y)if not R(P,N)or P.over or P.turn~=N then return false,"turn"end
local hand=P.hand[N]if az=="draw"or az=="take"then
if P.step~="d"then return false,"step"end
local a0
if az=="take"then
a0=P.disc[#P.disc]if a0==nil or O(a0)==G.PAUSE then return false,"pause"end
table.remove(P.disc)else
a0=a9(P)if a0==nil then
aa(P,nil)return true
end
end
P.hand[N]=add(hand,a0)P.step="a"P.ev={"t",N,az=="take"and 1 or 0}return true
end
if P.step~="a"then return false,"step"end
local list={}for k=1,#hand do list[k]=O(string.sub(hand,k,k))end
if az=="lay"then
if P.laid[N]then return false,"laid"end
local bo,bp=floor(tonumber(x)or 0),floor(tonumber(y)or 0)if bo<0 or bp<0 or bo>=(1<<#hand)or bp>=(1<<#hand)then return false,"mask"end
local groups=aI(list,P.phase[N],bo,bp)if groups==nil then return false,"rung"end
local all,left=bo|bp,{}for k=1,#hand do if(all>>(k-1))&1==0 then left[#left+1]=string.sub(hand,k,k)end end
for _,g in ipairs(groups)do g.o=N P.melds[#P.melds+1]=g end
P.hand[N]=table.concat(left)P.laid[N]=true
P.ev={"l",N,#groups}if#left==0 then aa(P,N)end
return true
elseif az=="hit"then
if not P.laid[N]then return false,"notlaid"end
local k,g=floor(tonumber(x)or 0),floor(tonumber(y)or 0)
local m=P.melds[g]if k<1 or k>#hand or m==nil then return false,"card"end
local aJ=G.hit(m,list[k])if aJ==nil then return false,"fits"end
aJ.o=m.o
P.melds[g]=aJ
P.hand[N]=without(hand,k)P.ev={"a",N,list[k]}if#P.hand[N]==0 then aa(P,N)end
return true
elseif az=="drop"then
local k=floor(tonumber(x)or 0)if k<1 or k>#hand then return false,"card"end
local aj=floor(tonumber(y)or 0)if list[k]==G.PAUSE then
if aj==N or not R(P,aj)then return false,"victim"end
end
P.hand[N]=without(hand,k)P.disc[#P.disc+1]=string.sub(hand,k,k)P.ev={"c",N,list[k]}if list[k]==G.PAUSE then P.skip[aj]=true P.ev={"p",N,aj}end
if#P.hand[N]==0 then
aa(P,N)return true
end
aB(P,N)return true
end
return false,"act"end
function G.host_auto(bq,aR)if bq.turn~=aR then return nil end
if bq.step=="d"then return"draw"end
local hand,best,aX=bq.hand[aR],-1,1
for k=1,#hand do
local p=G.points(O(string.sub(hand,k,k)))if p>best then best,aX=p,k end
end
return"drop",aX,G.next_victim(bq,aR)end
function G.next_victim(bf,bg)
local at=0
for k,i in ipairs(bf.order)do if i==bg then at=k end end
for step=1,#bf.order do
local i=bf.order[(at-1+step)%#bf.order+1]if i~=bg and R(bf,i)then return i end
end
return 0
end
local function U(list,k,phase)
local id=list[k]
local kind,c,n=al(id)if kind=="w"then return 100 end
if kind=="p"then return-5 end
local v=0
local bh=G.PH[phase][1][1]=="c"for q,o in ipairs(list)do
if q~=k then
local ok,oc,on=al(o)if ok=="w"then v=v+1
elseif ok=="n"then
if bh then
if oc==c then v=v+3 end
else
if on==n then v=v+3 elseif math.abs(on-n)==1 then v=v+2 elseif math.abs(on-n)==2 then v=v+1 end
end
end
end
end
return v*3-G.points(id)/5
end
function G.host_standin(aC,ao)if aC.turn~=ao then return nil end
local hand=aC.hand[ao]or""
local list={}for k=1,#hand do list[k]=O(string.sub(hand,k,k))end
local phase=aC.phase[ao]if aC.step=="d"then
local top=O(aC.disc[#aC.disc])if top~=nil and top~=G.PAUSE and not aC.laid[ao]then
local more={table.unpack(list)}more[#more+1]=top
if top==G.SPARK or(G.solve(more,phase)~=nil and G.solve(list,phase)==nil)then return"take"end
local aK=math.huge
for k=1,#list do aK=min(aK,U(more,k,phase))end
if U(more,#more,phase)>aK+3 and U(more,#more,phase)>=6 then return"take"end
end
return"draw"end
if not aC.laid[ao]then
local groups=G.solve(list,phase)if groups~=nil then return"lay",am(groups[1]),groups[2]~=nil and am(groups[2])or 0 end
else
for k=1,#list do
for g,m in ipairs(aC.melds)do
if G.hit(m,list[k])~=nil and(#list>1 or true)then return"hit",k,g end
end
end
end
local aY,wk=math.huge,1
for k=1,#list do
local v=U(list,k,phase)if v<aY then aY,wk=v,k end
end
return"drop",wk,G.next_victim(aC,ao)end
function G.host_leave(ap,aq)
local a1=ap.turn==aq
for k=1,#(ap.hand[aq]or"")do table.insert(ap.deck,1,string.sub(ap.hand[aq],k,k))end
ap.gone[aq]=true
ap.skip[aq]=nil
if ap.over then return end
if ae(ap)==1 then
ap.over=true
ap.turn=0
elseif a1 then
ap.step="d"ap.turn=ad(ap,aq)or 0
end
end
function G.result(br)
local rows={}for _,i in ipairs(br.order)do
local done=(br.phase[i]or 1)-1
local score=done*10000-(br.pts[i]or 0)if br.gone[i]then score=-99999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(bC,bi)if bC.hand==nil or bC.gone[bi]then return nil end
return bC.hand[bi]end
local function csv(bK,f)
local out={}for i=1,G.MOST_SEATS do out[i]=(bK.hand[i]~=nil and not bK.gone[i])and tostring(f(i))or""end
return table.concat(out,",")end
function G.public(ah)
local bL,bj={},{}for i=1,G.MOST_SEATS do
bL[i]=ah.phase[i]~=nil and T(min(ah.phase[i],11))or"-"bj[i]=ah.laid[i]and"1"or"0"end
local aZ={}for k,m in ipairs(ah.melds)do aZ[k]=m.o..m.k..a6(m.v)..":"..m.cards end
return table.concat({"R"..(ah.disc[#ah.disc]or""),tostring(#ah.deck),ah.step,tostring(ah.handNo),table.concat(bL),table.concat(bj),csv(ah,function(i)return#ah.hand[i]end),csv(ah,function(i)return ah.pts[i]or 0 end),csv(ah,function(i)return ah.last[i]or 0 end),table.concat(aZ,","),tostring(ah.winner or 0)},"|")end
local function split(s,bk)
local f={}for part in string.gmatch((s or"")..bk,"([^"..bk.."]*)"..bk)do f[#f+1]=part end
return f
end
function G.read(bM)
local f={}for part in string.gmatch((bM or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<11 or string.sub(f[1],1,1)~="R"then return nil end
local aM={top=string.sub(f[1],2,2),pile=tonumber(f[2])or 0,step=f[3],handNo=tonumber(f[4])or 1,phase={},laid={},count={},pts={},last={},melds={},winner=tonumber(f[11])or 0}for i=1,G.MOST_SEATS do
aM.phase[i]=O(string.sub(f[5],i,i))aM.laid[i]=string.sub(f[6],i,i)=="1"end
for k,c in ipairs(split(f[7],","))do aM.count[k]=tonumber(c)end
for k,c in ipairs(split(f[8],","))do aM.pts[k]=tonumber(c)or 0 end
for k,c in ipairs(split(f[9],","))do aM.last[k]=tonumber(c)end
for _,part in ipairs(split(f[10],","))do
local o,k,v,bs=string.match(part,"^(%d)(%a)(%w):(%w*)$")if o~=nil then aM.melds[#aM.melds+1]={o=tonumber(o),k=k,v=O(v),cards=bs}end
end
return aM
end
local function aE(n,t)return TT().my_private(n,t)end
local function a2(m)
local out={}for k=1,#m.cards do
local id=O(string.sub(m.cards,k,k))out[#out+1]=id==G.SPARK and"*"or tostring(id%12+1)end
return table.concat(out," ")end
local function targets(bT,bU)
local out={}for g,m in ipairs(bT.melds)do
if G.hit(m,O(bU))~=nil then out[#out+1]=g end
end
return out
end
function G.seat_word(t,i)
local bt=t.vw
if not bt or bt.count[i]==nil then return nil end
return OF.lang.fill("Rung @ - @ points",tostring(bt.phase[i]or 1),tostring(bt.pts[i]or 0))end
function G.status(n,t,i)
local bD=t.vw
if not bD or t.state~="T"or t.turn~=i then return nil end
if bD.step=="d"then return OF.lang.t("Your turn - take a card"),"good"end
if not bD.laid[i]then return OF.lang.t("Lay your rung, or discard a card"),"good"end
return OF.lang.t("Hit a group, or discard a card"),"good"end
function G.hints(t,i)
local bE=t.vw
if not bE or t.turn~=i then return{}end
local n=TT().my_seat()
local bw=n~=nil and TT().selection(n)or{}if bE.step=="d"then
return{{"Z",OF.lang.t("Draw pile")},{"Y",OF.lang.t("Take the open card")}}end
if bw.victim~=nil then return{{"Stick",OF.lang.t("Who sits out")},{"A",OF.lang.t("Choose")},{"B",OF.lang.t("Back")}}end
local out={{"Stick",OF.lang.t("Card")}}if bE.laid[i]then
out[#out+1]={"Stick up/down",OF.lang.t("Group")}out[#out+1]={"A",OF.lang.t("Hit")}else
out[#out+1]={"A",OF.lang.t("Pick")}out[#out+1]={"Z",bw.g1~=nil and OF.lang.t("Lay both groups")or OF.lang.t("Lay the rung")}end
out[#out+1]={"Y",OF.lang.t("Discard")}return out
end
local function aS(bV,i)return#G.PH[bV.phase[i]or 1]==2 end
function G.input(n,t,i,c,dx,dy,J)
local aN=t.vw
if not aN or t.state~="T"or t.turn~=i then
J.picks,J.g1,J.victim=nil,nil,nil
return
end
local hand=aE(n,t)
local bu,bP,yP,zP=TT().pressed(c,A_BUTTON or 0x8000),TT().pressed(c,B_BUTTON or 0x4000),TT().pressed(c,Y_BUTTON or 0x0080),TT().pressed(c,Z_TRIG or 0x2000)if aN.step=="d"then
J.picks,J.g1,J.victim=nil,nil,nil
if zP or bu then TT().move(n,t,"draw")elseif yP and aN.top~=""and O(aN.top)~=G.PAUSE then TT().move(n,t,"take")end
return
end
J.cur=a4(1,min(#hand,J.cur or 1))J.picks=J.picks or{}if J.victim~=nil then
local ag={}for k=1,t.n do if k~=i and aN.count[k]~=nil then ag[#ag+1]=k end end
if#ag==0 then J.victim=nil return end
if dx~=0 then J.vk=((J.vk or 1)-1+dx)%#ag+1 end
J.victim=ag[J.vk or 1]if bu then
TT().move(n,t,"drop",J.cur,J.victim)J.victim,J.vk=nil,nil
elseif bP then J.victim,J.vk=nil,nil end
return
end
if dx~=0 and#hand>0 then J.cur=(J.cur-1+dx)%#hand+1 end
local bN=string.sub(hand,J.cur,J.cur)if bP then J.picks,J.g1={},nil return end
if aN.laid[i]then
local tg=targets(aN,bN)if dy~=0 and#tg>0 then J.tk=((J.tk or 1)-1+dy)%#tg+1 end
J.tgt=tg[min(J.tk or 1,a4(1,#tg))]if bu and J.tgt~=nil then TT().move(n,t,"hit",J.cur,J.tgt)end
else
if bu then J.picks[J.cur]=(not J.picks[J.cur])or nil end
if zP then
local av=0
for k in pairs(J.picks)do av=av|(1<<(k-1))end
if av~=0 then
if aS(aN,i)and J.g1==nil then
J.g1=av
J.picks={}else
TT().move(n,t,"lay",J.g1 or av,J.g1~=nil and av or 0)J.g1,J.picks=nil,{}end
end
end
end
if yP and#hand>0 then
if O(bN)==G.PAUSE then J.victim,J.vk=true,1
else TT().move(n,t,"drop",J.cur,0)end
end
end
function G.first_card(n,t,i,hand)return nil end
function G.props(n,t,D,now)
local a3=t.vw
if not a3 then return end
local c=TT().spot(n)
local x,y,z=D.toward(n,-1,20,-26,0.4)DK().pile(n,"stock","rg",min(a3.pile,40),x,y,z,c.yaw,nil)if a3.top~=""then
local tx,ty,tz=D.toward(n,-1,20,14,0.8)
local e=t.ev
local from=(e.kind=="c"or e.kind=="p")and TT().seat_spot(n,e.seat)or nil
DK().dealt(n,"top"..((e.kind=="c"or e.kind=="p")and e.n or 0),"rg",a3.top,tx,ty,tz,(c.yaw+(e.n%7)*900)%0x10000,from)end
local bW=D.radius(n)for i=1,t.n do
local bx=a3.count[i]or 0
if t.seats[i]~=nil and bx>0 then
D.seat_hand(n,i,bx,false,6,0,"rg")end
end
local bl={}for g,m in ipairs(a3.melds)do
local o=m.o
bl[o]=(bl[o]or 0)+1
local sp=t.seats[o]~=nil and TT().seat_spot(n,o)or nil
if sp~=nil then
local a_=min(#m.cards,4)for k=1,a_ do
local hx,hy,hz=D.toward(n,o,bW-112,(bl[o]-1.5)*38+(k-(a_+1)/2)*6,0.5+(k-1)*TK.CARD_STEP)DK().card(n,"m"..g.."c"..k,"rg",string.sub(m.cards,k,k),hx,hy,hz,sp.yaw,true,k>1 and TK.FAN_ROLL or 0)end
end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="c"or e.kind=="t"or e.kind=="a"or e.kind=="l"then D.play(n,"card")elseif e.kind=="p"then D.play(n,"call")elseif e.kind=="h"then D.play(n,"win")elseif e.kind=="G"and t.vw then
local best=0
for k=1,t.n do if t.vw.count[k]~=nil and(best==0 or(t.vw.phase[k]or 0)>(t.vw.phase[best]or 0))then best=k end end
for k=1,t.n do if t.vw.count[k]~=nil then D.react_seat(t,k,k==best)end end
end
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=D.hand_base(H2,sh)
local top=floor(sh*0.11)if vw.top~=""then DK().hud_card(H2,"rg",vw.top,floor(sw/2-20),top,40,255)end
local ph=vw.phase[i]or 1
local aA=OF.lang.fill("Hand @",tostring(vw.handNo))if G.PH_WORD[ph]~=nil and vw.count[i]~=nil then
aA=aA.."  -  "..OF.lang.fill("Rung @: @",tostring(ph),OF.lang.t(G.PH_WORD[ph]))if vw.laid[i]then aA=aA.." ("..OF.lang.t("laid")..")"end
end
D.line(H2,aA,top+66,sw,"gold")
local ak=TT().selection(n)or{}
local y=top+112
for g,m in ipairs(vw.melds)do
if y>base-90 then break end
local who=t.seats[m.o]~=nil and TT().name_of(t.seats[m.o])or"?"
local mark=(ak.tgt==g and t.turn==i and vw.laid[i])and"> "or"   "H2.text(OF.lang.fill("@@",mark,OF.lang.fill("@ - @",who,
OF.lang.fill("@: @",OF.lang.t(G.KIND_WORD[m.k]or""),a2(m)))),24,y,"body",ak.tgt==g and"gold"or"ink",255,"left")y=y+24
end
local hand=aE(n,t)if#hand>0 and vw.count[i]~=nil then
local mine=t.state=="T"and t.turn==i
local aO={}for k in pairs(ak.picks or{})do aO[k]=true end
D.hand_bar(H2,"rg",TK.chars(hand),sw,sh,mine and ak.cur or nil,aO)end
if t.state=="T"and t.turn==i and ak.victim~=nil and ak.vk~=nil then
local who=t.seats[ak.victim]~=nil and TT().name_of(t.seats[ak.victim])or"?"D.line(H2,OF.lang.fill("Pause: @ sits out",who),base-48,sw,"accent","accent")elseif t.state=="T"and t.turn==i and ak.g1~=nil then
D.line(H2,OF.lang.t("First group set - pick the second, then Z"),base-48,sw,"gold")elseif t.state=="E"and vw.winner>0 and t.seats[vw.winner]~=nil then
local line=OF.lang.fill("@ is out",TT().name_of(t.seats[vw.winner]))if vw.last[i]~=nil then line=line.."  -  "..OF.lang.fill("you score @",tostring(vw.last[i]))end
D.line(H2,line,base-48,sw,vw.winner==i and"gold"or nil)end
end
G.DEF={key="tenrungs",name="Ten Rungs",family="card",order=8,seats={2,6},thumb="tenrungs",blurb="lay ten rungs of sets and runs, hand after hand - climb to the top first",venues={palace=true,mode=true},clock={turn=900},slowGame=true,rulesets={{key="classic",name="Classic",clock=900,sheet={"2-6 players, 108 cards in four colours (1-12), Sparks (wild) and Pauses (skip). Ten cards each.","A turn: take the pile (Z) or the open card (Y), lay your rung once all at once (pick with A, Z), hit groups, discard (Y).","Rungs: 1 two sets of 3 - 2 set 3 + run 4 - 3 set 4 + run 4 - 4 run 7 - 5 run 8 - 6 run 9 - 7 two sets of 4 -","8 seven of a colour - 9 set 5 + set 2 - 10 set 5 + set 3. A group needs one real card.","A Pause discarded sends a player of your pick out of a turn. Out first: the others score their cards.","Who laid the rung moves up. Finish rung ten first; then by fewest points. 30 s a turn.",}},{key="quick",name="Quick",clock=900,sheet={"As Classic, but only the first five rungs: set 3 + set 3, set 3 + run 4, set 4 + run 4, run 7, run 8.","Finish rung five first to win; then by fewest points. 30 s a turn.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,first_card=G.first_card,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
