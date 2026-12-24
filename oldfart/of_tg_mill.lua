OF=OF or{}
OF.tgmill=OF.tgmill or{}
local G=OF.tgmill
local function TT()return OF.ttcore end
local function BK()return OF.tgboard end
local floor,bw,min,bx=math.floor,math.max,math.min,math.abs
G.POINTS=24
G.STONES=9
G.HALF={54,36,18}G.QUIET=50
G.REPEAT=3
G.SLIDE=14
G.RING={{-1,-1},{0,-1},{1,-1},{1,0},{1,1},{0,1},{-1,1},{-1,0}}G.AT={}for r=0,2 do
for k=0,7 do
local o=G.RING[k+1]G.AT[r*8+k+1]={x=o[1]*G.HALF[r+1],z=o[2]*G.HALF[r+1],ring=r,k=k}end
end
G.NEXT={}G.MILLS={}for r=0,2 do
for k=0,7 do
local p=r*8+k+1
local nb={r*8+(k+1)%8+1,r*8+(k+7)%8+1}if k%2==1 then
if r>0 then nb[#nb+1]=p-8 end
if r<2 then nb[#nb+1]=p+8 end
end
G.NEXT[p]=nb
end
for k=0,6,2 do
G.MILLS[#G.MILLS+1]={r*8+k+1,r*8+k+2,r*8+(k+2)%8+1}end
end
for k=1,7,2 do G.MILLS[#G.MILLS+1]={k+1,k+9,k+17}end
G.MILLS_OF={}for p=1,G.POINTS do G.MILLS_OF[p]={}end
for _,m in ipairs(G.MILLS)do for _,p in ipairs(m)do table.insert(G.MILLS_OF[p],m)end end
function G.mill_at(aq,p,v)for _,m in ipairs(G.MILLS_OF[p])do
if aq[m[1]]==v and aq[m[2]]==v and aq[m[3]]==v then return m end
end
return nil
end
local function count(aM,v)
local c=0
for p=1,G.POINTS do if aM[p]==v then c=c+1 end end
return c
end
G.count=count
function G.takeable(aD,v)
local aQ=3-v
local free,all={},{}for p=1,G.POINTS do
if aD[p]==aQ then
all[#all+1]=p
if G.mill_at(aD,p,aQ)==nil then free[#free+1]=p end
end
end
return#free>0 and free or all
end
function G.flies(aN,v,hand,quick)return not quick and hand==0 and count(aN,v)==3
end
function G.moves(ae,v,hand,quick)
local out={}if hand>0 then
for p=1,G.POINTS do if ae[p]==0 then out[#out+1]={0,p}end end
return out
end
local aZ=G.flies(ae,v,hand,quick)for p=1,G.POINTS do
if ae[p]==v then
if aZ then
for q=1,G.POINTS do if ae[q]==0 then out[#out+1]={p,q}end end
else
for _,q in ipairs(G.NEXT[p])do if ae[q]==0 then out[#out+1]={p,q}end end
end
end
end
return out
end
function G.legal(av,v,hand,quick,from,to)if to<1 or to>G.POINTS or av[to]~=0 then return false end
if hand>0 then return from==0 end
if from<1 or from>G.POINTS or av[from]~=v then return false end
if G.flies(av,v,hand,quick)then return true end
for _,q in ipairs(G.NEXT[from])do if q==to then return true end end
return false
end
local function ai()
local b={}for p=1,G.POINTS do b[p]=0 end
return b
end
G.new_board=ai
local function T(a9,aS)return aS==a9.white and 1 or 2 end
local function O(a_,v)return v==1 and a_.white or a_.black end
local function other(aT,aU)return aU==aT.white and aT.black or aT.white end
function G.host_new(gs,rs,order,a0)gs.rng=a0
gs.quick=rs==2
gs.white,gs.black=order[1],order[2]gs.board=ai()gs.hand={G.STONES,G.STONES}gs.turn=gs.white
gs.take=0
gs.last,gs.taken,gs.quiet="0",0,0
gs.mill=nil
gs.seen={}gs.ending=""end
local function al(ba,v)
local cells={}for p=1,G.POINTS do cells[p]=ba.board[p]end
return table.concat(cells)..v
end
local function aj(N,v)
local am=3-v
local ao=O(N,am)if count(N.board,am)+N.hand[am]<3 then
N.winner,N.ending=O(N,v),v==1 and"w"or"b"N.over=true
return
end
if#G.moves(N.board,am,N.hand[am],N.quick)==0 then
N.winner,N.ending=O(N,v),v==1 and"w"or"b"N.stuck=ao
N.over=true
return
end
if N.hand[1]==0 and N.hand[2]==0 then
if N.quiet>=G.QUIET then
N.drawn,N.ending=true,"q"N.over=true
return
end
local key=al(N,am)N.seen[key]=(N.seen[key]or 0)+1
if N.seen[key]>=G.REPEAT then
N.drawn,N.ending=true,"r"N.over=true
return
end
end
N.turn=ao
end
function G.host_ask(J,aw,aG,x,y)if J.over then return false,"over"end
local v=T(J,aw)
local p=floor(tonumber(x)or 0)if J.take~=0 then
if aG~="r"or J.take~=aw then return false,"take"end
local ok=false
for _,q in ipairs(G.takeable(J.board,v))do if q==p then ok=true end end
if not ok then return false,"point"end
J.board[p]=0
J.taken,J.take=p,0
J.evVal=-p
J.seen={}aj(J,v)return true
end
local from,to
if aG=="p"then
from,to=0,p
elseif aG=="m"then
from,to=p,floor(tonumber(y)or 0)else
return false,"act"end
if not G.legal(J.board,v,J.hand[v],J.quick,from,to)then return false,"illegal"end
if from==0 then
J.hand[v]=J.hand[v]-1
else
J.board[from]=0
J.quiet=J.quiet+1
end
J.board[to]=v
J.last,J.taken=from.."."..to,0
J.evVal=from*100+to
J.resolve=from~=0 and G.SLIDE+2 or 0
local ax=G.mill_at(J.board,to,v)if ax~=nil and#G.takeable(J.board,v)>0 then
J.mill=ax
J.quiet=0
J.take=aw
J.turn=aw
return true
end
if ax~=nil then J.mill,J.quiet=ax,0 end
aj(J,v)return true
end
local function pick(bb,list)return list[bb.rng:int(1,#list)]end
function G.host_auto(aA,aH)
local v=T(aA,aH)if aA.take==aH then
local list=G.takeable(aA.board,v)if#list==0 then return nil end
return"r",pick(aA,list)end
local list=G.moves(aA.board,v,aA.hand[v],aA.quick)if#list==0 then return nil end
local mv=pick(aA,list)if mv[1]==0 then return"p",mv[2]end
return"m",mv[1],mv[2]end
local function ag(aa,v,from,to)
local keep=from>0 and aa[from]or nil
if from>0 then aa[from]=0 end
aa[to]=v
local a1=G.mill_at(aa,to,v)~=nil
aa[to]=0
if from>0 then aa[from]=keep end
return a1
end
function G.host_standin(ad,aC)
local v=T(ad,aC)if ad.take==aC then
local list=G.takeable(ad.board,v)for _,p in ipairs(list)do
for _,m in ipairs(G.MILLS_OF[p])do
local mine,free=0,0
for _,q in ipairs(m)do
if ad.board[q]==3-v then mine=mine+1 elseif ad.board[q]==0 then free=free+1 end
end
if mine==2 and free==1 then return"r",p end
end
end
return G.host_auto(ad,aC)end
local list=G.moves(ad.board,v,ad.hand[v],ad.quick)if#list==0 then return nil end
local function say(aO)if aO[1]==0 then return"p",aO[2]end return"m",aO[1],aO[2]end
for _,aV in ipairs(list)do if ag(ad.board,v,aV[1],aV[2])then return say(aV)end end
for _,aW in ipairs(list)do
if aW[1]==0 or ad.hand[3-v]==0 then
if ag(ad.board,3-v,0,aW[2])then return say(aW)end
end
end
if ad.rng:int(1,3)>1 then
for _,a2 in ipairs(list)do if G.AT[a2[2]].k%2==1 and ad.rng:int(1,3)==1 then return say(a2)end end
end
return say(pick(ad,list))end
function G.host_leave(aP,aI)aP.forfeit=aI
aP.winner=other(aP,aI)aP.over=true
end
function G.result(ay)
local rows={}for _,s in ipairs({ay.white,ay.black})do
local score
if ay.winner~=nil then score=s==ay.winner and 1 or 0
elseif ay.drawn then score=0
else local v=T(ay,s)score=count(ay.board,v)+ay.hand[v]end
if s==ay.forfeit then score=-1 end
rows[#rows+1]={seat=s,score=score}end
return rows
end
function G.public(ak)
local cells={}for p=1,G.POINTS do cells[p]=tostring(ak.board[p])end
return table.concat({"M"..table.concat(cells),tostring(ak.white),tostring(ak.black),tostring(ak.hand[1]),tostring(ak.hand[2]),tostring(ak.take),ak.last,tostring(ak.taken),tostring(ak.quiet),ak.mill~=nil and table.concat(ak.mill,".")or"",ak.ending or""},"|")end
function G.read(a3)
local f=BK().split(a3)if#f<11 or string.sub(f[1],1,1)~="M"then return nil end
local aE=BK().digits(f[1],G.POINTS,2)if aE==nil then return nil end
local lf,lt=string.match(f[7],"^(%d+)%.(%d+)$")return{board=aE,white=tonumber(f[2])or 0,black=tonumber(f[3])or 0,hand={tonumber(f[4])or 0,tonumber(f[5])or 0},take=tonumber(f[6])or 0,from=tonumber(lf)or 0,to=tonumber(lt)or 0,taken=tonumber(f[8])or 0,quiet=tonumber(f[9])or 0,mill=BK().list(f[10]),ending=f[11]}end
function G.colour(a4,i)if i==a4.white then return 1 elseif i==a4.black then return 2 end return nil end
G.TONE={{240,236,224},{46,44,52}}
function G.seat_tone(t,i)
local v=t.vw and G.colour(t.vw,i)return v~=nil and G.TONE[v]or nil
end
function G.seat_word(t,i)
local v=t.vw and G.colour(t.vw,i)if v==nil then return nil end
return OF.lang.fill(v==1 and"White - @"or"Black - @",tostring(G.count(t.vw.board,v)+t.vw.hand[v]))end
function G.doing(aJ,v,quick)if aJ.take~=0 and G.colour(aJ,aJ.take)==v then return"take"end
if aJ.hand[v]>0 then return"place"end
if G.flies(aJ.board,v,0,quick)then return"fly"end
return"move"end
local aR={take="Mill! Take a stone of @",place="Your turn - place a stone",fly="Your turn - fly a stone anywhere",move="Your turn - move a stone",}
function G.status(n,t,i)
local aK=t.vw
if not aK or t.state~="T"then return nil end
local quick=t.rs==2
if t.turn==i then
local v=G.colour(aK,i)
local what=G.doing(aK,v,quick)if what=="take"then return OF.lang.fill(aR.take,OF.lang.t(v==1 and"Black"or"White")),"warn"end
return OF.lang.t(aR[what]),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
local v=G.colour(aK,t.turn)if aK.take==t.turn then return OF.lang.fill("@ made a mill and takes a stone",TT().name_of(g)),"warn"end
return OF.lang.fill(v==1 and"@ to play - White"or"@ to play - Black",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i or not t.vw then return{}end
local what=G.doing(t.vw,G.colour(t.vw,i),t.rs==2)if what=="take"then return{{"Stick",OF.lang.t("Point")},{"A",OF.lang.t("Take")}}end
if what=="place"then return{{"Stick",OF.lang.t("Point")},{"A",OF.lang.t("Place")}}end
return{{"Stick",OF.lang.t("Point")},{"A",OF.lang.t("Pick / put")},{"B",OF.lang.t("Drop the pick")}}end
function G.yaw(n,a5)return OF.ttdraw.yaw_between(n,a5.white,a5.black)end
function G.input(n,t,i,c,dx,dy,R)
local vw=t.vw
if t.state~="T"or t.turn~=i or not vw then return end
local v=G.colour(vw,i)if v==nil then return end
R.at=R.at or 1
if dx~=0 or dy~=0 then
local bd,bf=BK().axis(n,G.yaw(n,vw),i)
local sx,sz=BK().step(bd,bf,dx,dy)R.at=BK().toward(G.AT,R.at,sx,sz)or R.at
end
local now=table.concat(vw.board)if R.board~=now then R.from,R.board=nil,now end
local aF=function(bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
if aF(B_BUTTON or 0x4000)then R.from=nil end
if not aF(A_BUTTON or 0x8000)then return end
local quick=t.rs==2
local what=G.doing(vw,v,quick)
local p=R.at
if what=="take"then
for _,q in ipairs(G.takeable(vw.board,v))do if q==p then return TT().move(n,t,"r",p)end end
elseif what=="place"then
if vw.board[p]==0 then TT().move(n,t,"p",p)end
else
if vw.board[p]==v then
R.from=p
elseif R.from~=nil and G.legal(vw.board,v,0,quick,R.from,p)then
TT().move(n,t,"m",R.from,p)R.from=nil
end
end
end
local function U(v)return v==1 and"of_tt_mill_w_geo"or"of_tt_mill_b_geo"end
function G.props(n,t,D,now)
local X=t.vw
if not X then return end
local yaw=G.yaw(n,X)
local k=OF.tablekit.PIECE_MODEL_K
local top=OF.tablekit.BOARD_TOP
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board","of_tt_millboard_geo",x,y,z,k,yaw)
local e=t.ev
local ap=TT().event_age(n)
local moving=nil
if e.kind=="m"and e.val>0 and ap<G.SLIDE then
moving={from=floor(e.val/100),to=e.val%100}end
for p=1,G.POINTS do
local v=X.board[p]if v~=0 then
local a=G.AT[p]
local lx,ly,lz=a.x,top,a.z
if moving~=nil and moving.to==p then
if moving.from==0 then
ly=D.fall(top+30,top,ap,10)else
local f=G.AT[moving.from]
local near=false
for _,q in ipairs(G.NEXT[moving.from])do if q==p then near=true end end
lx,ly,lz=D.move(f.x,top,f.z,a.x,top,a.z,ap,G.SLIDE,near and 0.6 or 16)end
end
local px,py,pz=D.at(n,lx,ly,lz,yaw)D.put(n,"s"..p,U(v),px,py,pz,k,yaw)end
end
if e.kind=="m"and e.val<0 and ap<18 then
local p=-e.val
local a=G.AT[p]if a~=nil then
local a6=G.colour(X,e.seat)==1 and 2 or 1
local bg,py,bh=D.at(n,a.x,top+ap*2.2,a.z,yaw)D.put(n,"gone",U(a6),bg,py,bh,k*(1-ap/30),yaw)end
end
local aB=k*13/OF.tablekit.BOARD_SQ
for w,p in ipairs(X.mill)do
local a=G.AT[p]if a~=nil then
local bi,py,bj=D.at(n,a.x,top+0.1,a.z,yaw)D.put(n,"mill"..w,"of_tt_lastmove_geo",bi,py,bj,aB,yaw)end
end
if X.to>0 and#X.mill==0 then
local a=G.AT[X.to]
local bk,py,bl=D.at(n,a.x,top+0.1,a.z,yaw)D.put(n,"last","of_tt_lastmove_geo",bk,py,bl,aB*0.9,yaw)end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local ab=mine~=nil and TT().selection(n)or nil
if ab==nil or t.state~="T"or t.turn~=mine then return end
local v=G.colour(X,mine)if v==nil then return end
local quick=t.rs==2
local what=G.doing(X,v,quick)
local P={}if what=="take"then
for _,q in ipairs(G.takeable(X.board,v))do P[#P+1]={q,top+2.6}end
elseif what=="place"then
for q=1,G.POINTS do if X.board[q]==0 then P[#P+1]={q,top}end end
elseif ab.from~=nil and X.board[ab.from]==v then
for _,a7 in ipairs(G.moves(X.board,v,0,quick))do
if a7[1]==ab.from then P[#P+1]={a7[2],top}end
end
else
local aL={}for _,aX in ipairs(G.moves(X.board,v,0,quick))do
if not aL[aX[1]]then aL[aX[1]]=true P[#P+1]={aX[1],top+2.6}end
end
end
for w,m in ipairs(P)do
local a=G.AT[m[1]]
local bn,py,bo=D.at(n,a.x,m[2],a.z,yaw)D.put(n,"dot"..w,"of_tt_dot_geo",bn,py,bo,k*1.4,yaw)end
if ab.from~=nil and X.board[ab.from]==v then
local a=G.AT[ab.from]
local bp,py,bq=D.at(n,a.x,top+1.5,a.z,yaw)D.put(n,"s"..ab.from,U(v),bp,py+1.5+math.sin(now*0.2)*0.6,bq,k,yaw)end
local a=G.AT[ab.at or 1]if a~=nil then
local up=X.board[ab.at or 1]~=0 and 2.6 or 0
local br,py,bs=D.at(n,a.x,top+up,a.z,yaw)D.put(n,"cursor","of_tt_cursor_geo",br,py,bs,k*1.05,yaw)end
end
function G.camera(n,t,i,D)
local a8=t.vw
if not a8 then return nil end
local yaw=G.yaw(n,a8)
local bt,bu=BK().axis(n,yaw,i)return BK().camera(n,yaw,bt,bu,150,205,"mill")end
function G.hud(n,t,i,H2,sw,sh,D)
local az=t.vw
local v=az and G.colour(az,i)if v==nil then return end
local aY=OF.lang.t(v==1 and"You are White"or"You are Black")
local ah
if az.hand[1]+az.hand[2]>0 then
ah=OF.lang.fill("In hand: White @ - Black @",tostring(az.hand[1]),tostring(az.hand[2]))elseif az.quiet>=30 then
ah=OF.lang.fill("@ of 50 moves without a mill",tostring(az.quiet))elseif G.flies(az.board,v,0,t.rs==2)then
ah=OF.lang.t("Three stones left - you fly")end
BK().plate(H2,D,sw,aY,G.TONE[v],ah)end
G.DEF={key="mills",name="Nine Mills",family="board",seats={2,2},thumb="mills",blurb="place nine stones, then move them - three in a line takes one of the other's",venues={palace=true,mode=true},moveSound="move",clock={turn=900},rulesets={{key="classic",name="Classic",clock=900,sheet={"2 players, 9 stones each; White moves first (drawn at random).","Place your stones one a turn, then move them along the lines.","Three in a line is a mill: take a stone of the other's -","  never one in a mill while he has one that is not.","Down to 3 stones you fly to any free point.","Down to 2 stones, or no move on your turn: you have lost.","Draw: the same position a third time, or 50 moves without a mill.","30 s a move - when it runs out, a stone moves for you.",}},{key="quick",name="Quick - no flying",clock=900,sheet={"2 players, 9 stones each; White moves first (drawn at random).","Place, then move along the lines - nobody flies.","Three in a line is a mill: take a stone of the other's.","Down to 2 stones, or no move on your turn: you have lost.","Draw: the same position a third time, or 50 moves without a mill.","30 s a move - when it runs out, a stone moves for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
