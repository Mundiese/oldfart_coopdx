OF=OF or{}
OF.tgreversi=OF.tgreversi or{}
local G=OF.tgreversi
local function TT()return OF.ttcore end
local function BK()return OF.tgboard end
local floor,aE,min=math.floor,math.max,math.min
G.N=8
G.CELLS=64
G.FLIP=16
G.STAGGER=3
local function N(col,row)return(row-1)*G.N+col end
G.idx=N
local aG={{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}
function G.flips(ae,ai,v)
local out={}if ae[ai]~=0 then return out end
local col,row=(ai-1)%G.N+1,floor((ai-1)/G.N)+1
for _,d in ipairs(aG)do
local line={}
local c,r=col+d[1],row+d[2]while c>=1 and c<=G.N and r>=1 and r<=G.N and ae[N(c,r)]==3-v do
line[#line+1]=N(c,r)c,r=c+d[1],r+d[2]end
if#line>0 and c>=1 and c<=G.N and r>=1 and r<=G.N and ae[N(c,r)]==v then
for _,q in ipairs(line)do out[#out+1]=q end
end
end
return out
end
function G.moves(al,v)
local out={}for aj=1,G.CELLS do
if al[aj]==0 and#G.flips(al,aj,v)>0 then out[#out+1]=aj end
end
return out
end
function G.count(aB,v)
local c=0
for aH=1,G.CELLS do if aB[aH]==v then c=c+1 end end
return c
end
function G.new_board()
local b={}for k=1,G.CELLS do b[k]=0 end
b[N(4,4)],b[N(5,5)]=2,2
b[N(5,4)],b[N(4,5)]=1,1
return b
end
local function J(aY,aI)return aI==aY.dark and 1 or 2 end
local function other(aJ,aK)return aK==aJ.dark and aJ.light or aJ.dark end
function G.host_new(gs,rs,order,aQ)gs.rng=aQ
gs.dark,gs.light=order[1],order[2]gs.board=G.new_board()gs.turn=gs.dark
gs.last,gs.turned,gs.passed=0,{},0
end
function G.host_ask(O,ak,aR,x)if aR~="m"or O.over then return false,"act"end
local U=floor(tonumber(x)or 0)if U<1 or U>G.CELLS then return false,"cell"end
local v=J(O,ak)
local R=G.flips(O.board,U,v)if#R==0 then return false,"illegal"end
O.board[U]=v
for _,q in ipairs(R)do O.board[q]=v end
O.last,O.turned,O.passed=U,R,0
O.evVal=U
O.resolve=G.FLIP+G.STAGGER*min(#R,8)+4
local aF=other(O,ak)if#G.moves(O.board,3-v)>0 then
O.turn=aF
elseif#G.moves(O.board,v)>0 then
O.passed=aF
O.turn=ak
else
O.over=true
end
return true
end
function G.host_auto(aL,aM)
local list=G.moves(aL.board,J(aL,aM))if#list==0 then return nil end
return"m",list[aL.rng:int(1,#list)]end
local ao={[1]=true,[8]=true,[57]=true,[64]=true}
local ad={[2]=1,[9]=1,[10]=1,[7]=8,[15]=8,[16]=8,[49]=57,[50]=57,[58]=57,[56]=64,[55]=64,[63]=64}
function G.host_standin(aq,aN)
local v=J(aq,aN)
local list=G.moves(aq.board,v)if#list==0 then return nil end
local best,aa=nil,-math.huge
for _,ag in ipairs(list)do
local score=#G.flips(aq.board,ag,v)+aq.rng:int(0,2)if ao[ag]then score=score+50 end
local c=ad[ag]if c~=nil and aq.board[c]==0 then score=score-20 end
if score>aa then best,aa=ag,score end
end
return"m",best
end
function G.host_leave(aS,aO)aS.forfeit=aO
aS.over=true
end
function G.result(av)
local rows={}for _,s in ipairs({av.dark,av.light})do
local score=G.count(av.board,J(av,s))if s==av.forfeit then score=-1 end
rows[#rows+1]={seat=s,score=score}end
return rows
end
function G.public(ap)
local cells={}for k=1,G.CELLS do cells[k]=tostring(ap.board[k])end
return table.concat({"R"..table.concat(cells),tostring(ap.dark),tostring(ap.light),tostring(ap.last),table.concat(ap.turned,"."),tostring(ap.passed)},"|")end
function G.read(aT)
local f=BK().split(aT)if#f<6 or string.sub(f[1],1,1)~="R"then return nil end
local ab=BK().digits(f[1],G.CELLS,2)if ab==nil then return nil end
local aU={board=ab,dark=tonumber(f[2])or 0,light=tonumber(f[3])or 0,last=tonumber(f[4])or 0,turned=BK().list(f[5]),passed=tonumber(f[6])or 0}aU.counts={G.count(ab,1),G.count(ab,2)}return aU
end
function G.colour(aV,i)if i==aV.dark then return 1 elseif i==aV.light then return 2 end return nil end
G.TONE={{40,40,46},{240,238,226}}
function G.seat_tone(t,i)
local v=t.vw and G.colour(t.vw,i)return v~=nil and G.TONE[v]or nil
end
function G.seat_word(t,i)
local v=t.vw and G.colour(t.vw,i)if v==nil then return nil end
return OF.lang.fill(v==1 and"Dark - @"or"Light - @",tostring(t.vw.counts[v]))end
function G.status(n,t,i)
local aC=t.vw
if not aC or t.state~="T"then return nil end
if t.turn==i then
if aC.passed~=0 then return OF.lang.t("No place for the other - your turn again"),"good"end
return OF.lang.t("Your turn - place a disc"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
if aC.passed==i then return OF.lang.fill("You have no place - you pass; @ again",TT().name_of(g)),"warn"end
return OF.lang.fill(t.turn==aC.dark and"@ to play - Dark"or"@ to play - Light",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Cell")},{"A",OF.lang.t("Place")}}end
function G.yaw(n,aW)return OF.ttdraw.yaw_between(n,aW.dark,aW.light)end
function G.input(n,t,i,c,dx,dy,T)
local aw=t.vw
if t.state~="T"or t.turn~=i or not aw then return end
local v=G.colour(aw,i)if v==nil then return end
if T.col==nil then
local list=G.moves(aw.board,v)
local first=list[1]or N(4,4)T.col,T.row=(first-1)%G.N+1,floor((first-1)/G.N)+1
end
if dx~=0 or dy~=0 then
local aZ,a_=BK().axis(n,G.yaw(n,aw),i)
local sx,sz=BK().step(aZ,a_,dx,dy)T.col=aE(1,min(G.N,T.col+sx))T.row=aE(1,min(G.N,T.row+sz))end
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)then
local ax=N(T.col,T.row)if#G.flips(aw.board,ax,v)>0 then TT().move(n,t,"m",ax)end
end
end
local function P(ay)
local col,row=(ay-1)%G.N+1,floor((ay-1)/G.N)+1
return OF.ttdraw.cell(col-1,row-1,G.N,G.N,OF.tablekit.BOARD_SQ)end
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
local yaw=G.yaw(n,vw)
local k=OF.tablekit.PIECE_MODEL_K
local top=OF.tablekit.BOARD_TOP
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board","of_tt_revboard_geo",x,y,z,k,yaw)
local e=t.ev
local az=TT().event_age(n)
local ah=e.kind=="m"and e.val==vw.last and az<G.FLIP+G.STAGGER*8+4
local order={}if ah then for w,q in ipairs(vw.turned)do order[q]=w end end
local rest=top+0.8+0.1
for X=1,G.CELLS do
local v=vw.board[X]if v~=0 then
local lx,lz=P(X)
local ly=rest
local aA=v==1 and 0 or 0x8000
if ah and X==vw.last then
ly=D.fall(rest+14,rest,az,8)elseif ah and order[X]~=nil then
local a=az-6-(order[X]-1)*G.STAGGER
local kk=OF.tablekit.ease(a/G.FLIP)
local from=v==1 and 0x8000 or 0
aA=floor(from+0x8000*kk)ly=rest+math.sin(kk*math.pi)*6
end
local px,py,pz=D.at(n,lx,ly,lz,yaw)D.put(n,"d"..X,"of_tt_revdisc_geo",px,py,pz,k,yaw,0,aA)end
end
if vw.last>0 then
local a0,a1=P(vw.last)
local a2,py,a3=D.at(n,a0,top,a1,yaw)D.put(n,"last","of_tt_lastmove_geo",a2,py,a3,k,yaw)end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local am=mine~=nil and TT().selection(n)or nil
if am==nil or t.state~="T"or t.turn~=mine or am.col==nil then return end
local v=G.colour(vw,mine)if v==nil then return end
for w,aP in ipairs(G.moves(vw.board,v))do
local a4,a5=P(aP)
local a6,py,a7=D.at(n,a4,top,a5,yaw)D.put(n,"dot"..w,"of_tt_dot_geo",a6,py,a7,k*1.6,yaw)end
local a8,a9=P(N(am.col,am.row))
local ba,py,bb=D.at(n,a8,top,a9,yaw)D.put(n,"cursor","of_tt_cursor_geo",ba,py,bb,k*1.0,yaw)end
function G.camera(n,t,i,D)
local aX=t.vw
if not aX then return nil end
local yaw=G.yaw(n,aX)
local bd,bf=BK().axis(n,yaw,i)return BK().camera(n,yaw,bd,bf,150,205,"rev")end
function G.hud(n,t,i,H2,sw,sh,D)
local aD=t.vw
local v=aD and G.colour(aD,i)if v==nil then return end
BK().plate(H2,D,sw,OF.lang.t(v==1 and"You are Dark"or"You are Light"),G.TONE[v],
OF.lang.fill("Dark @ - Light @",tostring(aD.counts[1]),tostring(aD.counts[2])))end
G.DEF={key="reversi",name="Reversi Race",family="board",seats={2,2},thumb="reversi",blurb="bracket the other's discs to turn them - the most discs at the end wins",venues={palace=true,mode=true},moveSound="move",clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2 players, 8 x 8; four discs start in the middle.","Place a disc so it brackets a line of the other's discs -","  across, along or slanted - and turn them all over.","No legal place: you pass. Neither has one: the game ends.","Most discs wins; equal is a draw.","Dark moves first (drawn at random). Your places are shown.","20 s a move - when it runs out, a disc is placed for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
