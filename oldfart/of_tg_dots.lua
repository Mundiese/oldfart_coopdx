OF=OF or{}
OF.tgdots=OF.tgdots or{}
local G=OF.tgdots
local function TT()return OF.ttcore end
local function BK()return OF.tgboard end
local floor,av,min=math.floor,math.max,math.min
G.GAP=18
G.DRAW=8
function G.sizes(aH)return aH*(aH-1)*2,(aH-1)*(aH-1)end
function G.h(a5,i,j)return j*(a5-1)+i+1 end
function G.v(aJ,i,j)return aJ*(aJ-1)+j*aJ+i+1 end
function G.sides(ax,b)
local i,j=(b-1)%(ax-1),floor((b-1)/(ax-1))return{G.h(ax,i,j),G.h(ax,i,j+1),G.v(ax,i,j),G.v(ax,i+1,j)}end
function G.boxes_of(ai,l)
local out={}
local across=ai*(ai-1)if l<=across then
local i,j=(l-1)%(ai-1),floor((l-1)/(ai-1))if j>0 then out[#out+1]=(j-1)*(ai-1)+i+1 end
if j<ai-1 then out[#out+1]=j*(ai-1)+i+1 end
else
local k=l-across-1
local i,j=k%ai,floor(k/ai)if i>0 then out[#out+1]=j*(ai-1)+i end
if i<ai-1 then out[#out+1]=j*(ai-1)+i+1 end
end
return out
end
function G.drawn(a6,lines,b)
local c=0
for _,l in ipairs(G.sides(a6,b))do if lines[l]~=0 then c=c+1 end end
return c
end
function G.lattice(ay,l)
local across=ay*(ay-1)if l<=across then
local i,j=(l-1)%(ay-1),floor((l-1)/(ay-1))return 2*i+1,2*j
end
local k=l-across-1
return 2*(k%ay),2*floor(k/ay)+1
end
function G.line_at(a4,lx,lz)if lx%2==1 and lz%2==0 then return G.h(a4,(lx-1)/2,lz/2)end
if lx%2==0 and lz%2==1 then return G.v(a4,lx/2,(lz-1)/2)end
return nil
end
function G.free(lines)
local out={}for l=1,#lines do if lines[l]==0 then out[#out+1]=l end end
return out
end
function G.host_new(R,rs,order,az)R.rng=az
R.N=rs==2 and 6 or 5
local nl,aK=G.sizes(R.N)R.lines,R.boxes={},{}for l=1,nl do R.lines[l]=0 end
for b=1,aK do R.boxes[b]=0 end
R.players={}R.number={}for p,s in ipairs(order)do R.players[p]=s R.number[s]=p end
R.turn=order[1]R.last=0
end
local function T(ao,aj)
local p=ao.number[aj]or 0
local count=#ao.players
for k=1,count do
local q=(p-1+k)%count+1
if ao.players[q]~=0 then return ao.players[q]end
end
return aj
end
function G.host_ask(O,ak,aA,x)if aA~="m"or O.over then return false,"act"end
local l=floor(tonumber(x)or 0)if l<1 or l>#O.lines or O.lines[l]~=0 then return false,"line"end
local p=O.number[ak]O.lines[l]=p
O.last=l
O.evVal=l
O.resolve=G.DRAW
local closed=0
for _,b in ipairs(G.boxes_of(O.N,l))do
if O.boxes[b]==0 and G.drawn(O.N,O.lines,b)==4 then
O.boxes[b]=p
closed=closed+1
end
end
local open=false
for b=1,#O.boxes do if O.boxes[b]==0 then open=true end end
if not open then
O.over=true
return true
end
if closed==0 then O.turn=T(O,ak)end
return true
end
function G.host_auto(aB,aL)
local list=G.free(aB.lines)if#list==0 then return nil end
return"m",list[aB.rng:int(1,#list)]end
function G.host_standin(al,aM)
local list=G.free(al.lines)if#list==0 then return nil end
local aa={}for _,l in ipairs(list)do
local ag=false
for _,b in ipairs(G.boxes_of(al.N,l))do
local d=G.drawn(al.N,al.lines,b)if d==3 then return"m",l end
if d==2 then ag=true end
end
if not ag then aa[#aa+1]=l end
end
local from=#aa>0 and aa or list
return"m",from[al.rng:int(1,#from)]end
function G.host_leave(X,ab)
local p=X.number[ab]if p==nil then return end
X.gone=X.gone or{}X.gone[ab]=true
if X.turn==ab then X.turn=T(X,ab)end
X.players[p]=0
local left=0
for _,s in ipairs(X.players)do if s~=0 then left=left+1 end end
if left<2 then X.over=true end
end
function G.score(aC,p)
local c=0
for b=1,#aC.boxes do if aC.boxes[b]==p then c=c+1 end end
return c
end
function G.result(ap)
local rows={}for s,p in pairs(ap.number)do
rows[#rows+1]={seat=s,score=(ap.gone and ap.gone[s])and-1 or G.score(ap,p)}end
table.sort(rows,function(a,b)return a.seat<b.seat end)return rows
end
function G.public(gs)
local ls,bs={},{}for l=1,#gs.lines do ls[l]=tostring(gs.lines[l])end
for b=1,#gs.boxes do bs[b]=tostring(gs.boxes[b])end
local ps={}for p,s in ipairs(gs.players)do ps[p]=tostring(s)end
return table.concat({"D"..gs.N..table.concat(ls),table.concat(bs),table.concat(ps,","),tostring(gs.last)},"|")end
function G.read(aD)
local f=BK().split(aD)if#f<4 or string.sub(f[1],1,1)~="D"then return nil end
local aI=tonumber(string.sub(f[1],2,2))if aI~=5 and aI~=6 then return nil end
local aN,nb=G.sizes(aI)
local lines,ad=BK().digits(f[1],aN,3),BK().digits(f[2],nb)if lines==nil or ad==nil then return nil end
local ah={N=aI,lines=lines,boxes=ad,players=BK().list(f[3]),last=tonumber(f[4])or 0,number={},scores={}}for p,s in ipairs(ah.players)do
if s~=0 then ah.number[s]=p end
ah.scores[p]=0
end
for b=1,nb do
local o=ad[b]if o>0 then ah.scores[o]=(ah.scores[o]or 0)+1 end
end
return ah
end
G.TONE={{230,64,52},{52,120,230},{60,176,80},{240,180,40}}G.NAME={"Red","Blue","Green","Gold"}
function G.seat_tone(t,i)
local p=t.vw and t.vw.number[i]return p~=nil and G.TONE[p]or nil
end
function G.seat_word(t,i)
local p=t.vw and t.vw.number[i]if p==nil then return nil end
return OF.lang.fill("@ - @",OF.lang.t(G.NAME[p]),tostring(t.vw.scores[p]or 0))end
function G.status(n,t,i)
local vw=t.vw
if not vw or t.state~="T"then return nil end
local again=false
if vw.last>0 and vw.lines[vw.last]==vw.number[t.turn]then
for _,b in ipairs(G.boxes_of(vw.N,vw.last))do if vw.boxes[b]==vw.number[t.turn]then again=true end end
end
if t.turn==i then
return OF.lang.t(again and"A box! Draw another line"or"Your turn - draw a line"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill(again and"@ closed a box and draws again"or"@ to draw a line",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Line")},{"A",OF.lang.t("Draw")}}end
function G.yaw(n,aE)return OF.ttdraw.yaw_between(n,aE.players[1]~=0 and aE.players[1]or 1,nil)end
function G.input(n,t,i,c,dx,dy,J)
local ae=t.vw
if t.state~="T"or t.turn~=i or not ae then return end
local top=2*ae.N-2
if J.lx==nil or J.N~=ae.N then
J.lx,J.lz,J.N=ae.N-2,ae.N-1,ae.N
end
if dx~=0 or dy~=0 then
local aO,aP=BK().axis(n,G.yaw(n,ae),i)
local sx,sz=BK().step(aO,aP,dx,dy)
local nx,nz=av(0,min(top,J.lx+sx)),av(0,min(top,J.lz+sz))if nx%2==0 and nz%2==0 then
local fx,fz=nx+sx,nz+sz
if fx>=0 and fx<=top and fz>=0 and fz<=top then nx,nz=fx,fz else nx,nz=J.lx,J.lz end
end
J.lx,J.lz=nx,nz
end
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)then
local l=G.line_at(ae.N,J.lx,J.lz)if l~=nil and ae.lines[l]==0 then TT().move(n,t,"m",l)end
end
end
local function N(a7,aQ,aR)
local am=(a7-1)*G.GAP
return-am/2+aQ*G.GAP/2,-am/2+aR*G.GAP/2
end
function G.props(n,t,D,now)
local P=t.vw
if not P then return end
local yaw=G.yaw(n,P)
local k=OF.tablekit.PIECE_MODEL_K
local top=OF.tablekit.BOARD_TOP
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board",P.N==6 and"of_tt_dotsboard6_geo"or"of_tt_dotsboard5_geo",x,y,z,k,yaw)
local e=t.ev
local aw=TT().event_age(n)for l=1,#P.lines do
local p=P.lines[l]if p~=0 then
local aF,aS=G.lattice(P.N,l)
local aT,aU=N(P.N,aF,aS)
local ly=top
if e.kind=="m"and e.val==l and aw<G.DRAW then ly=D.fall(top+14,top,aw,G.DRAW)end
local px,py,pz=D.at(n,aT,ly,aU,yaw)D.put(n,"l"..l,"of_tt_dotline_"..p.."_geo",px,py,pz,k,(yaw+(aF%2==0 and 0x4000 or 0))%0x10000)end
end
for b=1,#P.boxes do
local p=P.boxes[b]if p~=0 then
local i,j=(b-1)%(P.N-1),floor((b-1)/(P.N-1))
local aV,aW=N(P.N,2*i+1,2*j+1)
local aX,py,aY=D.at(n,aV,top,aW,yaw)D.put(n,"b"..b,"of_tt_boxfill_"..p.."_geo",aX,py,aY,k,yaw)end
end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local U=mine~=nil and TT().selection(n)or nil
if U==nil or t.state~="T"or t.turn~=mine or U.lx==nil then return end
local wx,wz=N(P.N,U.lx,U.lz)
local l=G.line_at(P.N,U.lx,U.lz)if l~=nil and P.lines[l]==0 then
local aZ,py,a_=D.at(n,wx,top+0.4+math.sin(now*0.25)*0.4,wz,yaw)D.put(n,"hover","of_tt_dotline_geo",aZ,py,a_,k,(yaw+(U.lx%2==0 and 0x4000 or 0))%0x10000)end
local a0,py,a1=D.at(n,wx,top+1.2,wz,yaw)D.put(n,"cursor","of_tt_cursor_geo",a0,py,a1,k*0.8,yaw)end
function G.camera(n,t,i,D)
local aG=t.vw
if not aG then return nil end
local yaw=G.yaw(n,aG)
local a2,a3=BK().axis(n,yaw,i)return BK().camera(n,yaw,a2,a3,130,190,"dots")end
function G.hud(n,t,i,H2,sw,sh,D)
local aq=t.vw
local p=aq and aq.number[i]if p==nil then return end
local parts={}for q=1,#aq.players do parts[#parts+1]=OF.lang.t(G.NAME[q]).." "..tostring(aq.scores[q]or 0)end
BK().plate(H2,D,sw,OF.lang.fill("You are @",OF.lang.t(G.NAME[p])),G.TONE[p],
OF.lang.fill("Boxes: @",table.concat(parts," - ")))end
G.DEF={key="dots",name="Dots & Boxes",family="board",seats={2,4},thumb="dots",blurb="draw a line between two dots - close a box to score it and draw again",venues={palace=true,mode=true},moveSound="move",clock={turn=450},rulesets={{key="classic",name="Classic - 5 x 5 dots",clock=450,sheet={"2 to 4 players, 5 x 5 dots: 16 boxes.","Draw one line between two neighbouring dots.","Close a box: it is yours, and you must draw again.","Every box closed: the most boxes win; equal counts share.","Who starts is drawn; then clockwise.","15 s a move - when it runs out, a line is drawn for you.",}},{key="big",name="Big - 6 x 6 dots",clock=450,sheet={"2 to 4 players, 6 x 6 dots: 25 boxes.","Draw one line between two neighbouring dots.","Close a box: it is yours, and you must draw again.","Every box closed: the most boxes win; equal counts share.","Who starts is drawn; then clockwise.","15 s a move - when it runs out, a line is drawn for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
