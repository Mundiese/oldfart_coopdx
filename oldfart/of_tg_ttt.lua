OF=OF or{}
OF.tgttt=OF.tgttt or{}
local G=OF.tgttt
local function TT()return OF.ttcore end
local function BK()return OF.tgboard end
local floor,aG,min=math.floor,math.max,math.min
G.ROUND_WAIT=120
G.DROP=8
G.LINES={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
function G.line(at,v)for _,l in ipairs(G.LINES)do
if at(l[1])==v and at(l[2])==v and at(l[3])==v then return l end
end
return nil
end
local function az(at)for k=1,9 do if at(k)==0 then return false end end
return true
end
function G.split(c)return floor((c-1)/9)+1,(c-1)%9+1 end
function G.small_state(aM,b)
local at=function(k)return aM[(b-1)*9+k]end
if G.line(at,1)then return 1 end
if G.line(at,2)then return 2 end
if az(at)then return 3 end
return 0
end
function G.moves(aA,aq,aB,ae)
local out={}if not aq then
for c=1,9 do if aA[c]==0 then out[#out+1]=c end end
return out
end
local free=ae==0 or aB[ae]~=0
for b=1,9 do
if aB[b]==0 and(free or b==ae)then
for k=1,9 do
local c=(b-1)*9+k
if aA[c]==0 then out[#out+1]=c end
end
end
end
return out
end
function G.col_row(c,av)if not av then return(c-1)%3,floor((c-1)/3)end
local b,k=G.split(c)return((b-1)%3)*3+(k-1)%3,floor((b-1)/3)*3+floor((k-1)/3)end
function G.cell_at(col,row,aw)if not aw then return row*3+col+1 end
local b=floor(row/3)*3+floor(col/3)+1
return(b-1)*9+(row%3)*3+col%3+1
end
local function am(ax)
local b={}for k=1,ax and 81 or 9 do b[k]=0 end
return b
end
local function other(aQ,aR)return aR==aQ.x and aQ.o or aQ.x end
local function ab(a0,aS)return aS==a0.x and 1 or 2 end
local function aC(aE)aE.board=am(aE.ultimate)aE.small={0,0,0,0,0,0,0,0,0}aE.forced,aE.last,aE.line=0,0,nil
end
function G.host_new(U,rs,order,aV)U.rng=aV
U.rs=rs
U.ultimate=rs>=2
U.most=rs==3
U.x,U.o=order[1],order[2]U.wins={[U.x]=0,[U.o]=0}U.game=1
U.turn,U.started=U.x,U.x
aC(U)end
local function J(a1,v)
local c=0
for b=1,9 do if a1.small[b]==v then c=c+1 end end
return c
end
G.small_count=J
local function T(ah)
local a,b=ah.wins[ah.x],ah.wins[ah.o]if a>=2 or b>=2 or ah.game>=3 then
ah.over=true
return
end
ah.roundOver=true
ah.wait=G.ROUND_WAIT
ah.round=ah.game
end
function G.host_ask(N,ad,aW,x)if aW~="m"or N.over or N.line~=nil then return false,"act"end
local c=floor(tonumber(x)or 0)
local ok=false
for _,q in ipairs(G.moves(N.board,N.ultimate,N.small,N.forced))do if q==c then ok=true end end
if not ok then return false,"illegal"end
local v=ab(N,ad)N.board[c]=v
N.last=c
N.evVal=c
N.resolve=G.DROP+2
if not N.ultimate then
local line=G.line(function(k)return N.board[k]end,v)if line~=nil then
N.line=line
N.wins[ad]=N.wins[ad]+1
T(N)return true
end
if az(function(k)return N.board[k]end)then
N.line={}T(N)return true
end
N.turn=other(N,ad)return true
end
local b,k=G.split(c)N.small[b]=G.small_state(N.board,b)
local big=G.line(function(q)return N.small[q]end,v)if big~=nil then
N.line=big
N.winner=ad
N.over=true
return true
end
local open=false
for q=1,9 do if N.small[q]==0 then open=true end end
if not open then
N.line={}
local a,o=J(N,1),J(N,2)if N.most and a~=o then N.winner=a>o and N.x or N.o else N.drawn=true end
N.over=true
return true
end
N.forced=N.small[k]==0 and k or 0
N.turn=other(N,ad)return true
end
function G.host_round(ao)ao.game=ao.game+1
ao.started=other(ao,ao.started)ao.turn=ao.started
aC(ao)end
function G.host_auto(aH,a2)
local list=G.moves(aH.board,aH.ultimate,aH.small,aH.forced)if#list==0 then return nil end
return"m",list[aH.rng:int(1,#list)]end
function G.host_standin(gs,aT)
local list=G.moves(gs.board,gs.ultimate,gs.small,gs.forced)if#list==0 then return nil end
local v=ab(gs,aT)for _,w in ipairs({v,3-v})do
for _,c in ipairs(list)do
gs.board[c]=w
local aI
if gs.ultimate then
local b=G.split(c)aI=G.small_state(gs.board,b)==w
else
aI=G.line(function(k)return gs.board[k]end,w)~=nil
end
gs.board[c]=0
if aI then return"m",c end
end
end
for _,c in ipairs(list)do
local _,k=G.split(c)if(gs.ultimate and k==5 or c==5)and gs.rng:int(1,2)==1 then return"m",c end
end
return"m",list[gs.rng:int(1,#list)]end
function G.host_leave(ak,al)ak.forfeit=al
ak.winner=other(ak,al)
local stay=other(ak,al)if not ak.ultimate then ak.wins[stay]=aG(ak.wins[stay],ak.wins[al]+1)end
ak.over=true
end
function G.result(ai)
local rows={}for _,s in ipairs({ai.x,ai.o})do
local score
if not ai.ultimate then score=ai.wins[s]elseif ai.winner~=nil then score=s==ai.winner and 1 or 0
elseif ai.drawn then score=0
else score=J(ai,ab(ai,s))end
if s==ai.forfeit then score=-1 end
rows[#rows+1]={seat=s,score=score}end
return rows
end
function G.public(X)
local cells={}for k=1,#X.board do cells[k]=tostring(X.board[k])end
return table.concat({"T"..table.concat(cells),tostring(X.x),tostring(X.o),tostring(X.last),X.ultimate and table.concat(X.small)or"",tostring(X.forced),X.line~=nil and table.concat(X.line,".")or"",X.wins[X.x].."-"..X.wins[X.o],tostring(X.game)},"|")end
function G.read(aX)
local f=BK().split(aX)if#f<9 or string.sub(f[1],1,1)~="T"then return nil end
local aa=#f[1]==82
if not aa and#f[1]~=10 then return nil end
local aU={board=BK().digits(f[1],aa and 81 or 9,2),x=tonumber(f[2])or 0,o=tonumber(f[3])or 0,last=tonumber(f[4])or 0,small=BK().digits(f[5],9)or{0,0,0,0,0,0,0,0,0},forced=tonumber(f[6])or 0,line=BK().list(f[7]),game=tonumber(f[9])or 1,ultimate=aa}
local a,b=string.match(f[8],"^(%d+)%-(%d+)$")aU.xWins,aU.oWins=tonumber(a)or 0,tonumber(b)or 0
return aU
end
function G.mark(aY,i)if i==aY.x then return 1 elseif i==aY.o then return 2 end return nil end
G.TONE={{196,72,56},{232,204,150}}
function G.seat_tone(t,i)
local v=t.vw and G.mark(t.vw,i)return v~=nil and G.TONE[v]or nil
end
function G.seat_word(t,i)
local aF=t.vw
local v=aF and G.mark(aF,i)if v==nil then return nil end
if aF.ultimate then return OF.lang.fill(v==1 and"X - @ boards"or"O - @ boards",tostring(J(aF,v)))end
return OF.lang.fill(v==1 and"X - @"or"O - @",tostring(v==1 and aF.xWins or aF.oWins))end
function G.status(n,t,i)
local ay=t.vw
if not ay or t.state~="T"then return nil end
if t.turn==i then
if ay.ultimate and ay.forced~=0 and ay.small[ay.forced]==0 then
return OF.lang.t("Your turn - play in the lit board"),"good"end
return OF.lang.t(ay.ultimate and"Your turn - play in any open board"or"Your turn - place your mark"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill(t.turn==ay.x and"@ to play - X"or"@ to play - O",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Cell")},{"A",OF.lang.t("Place")}}end
function G.yaw(n,aZ)return OF.ttdraw.yaw_between(n,aZ.x,aZ.o)end
function G.legal(aN)return G.moves(aN.board,aN.ultimate,aN.small,aN.forced)end
function G.input(n,t,i,c,dx,dy,P)
local vw=t.vw
if t.state~="T"or t.turn~=i or not vw then return end
local size=vw.ultimate and 9 or 3
local list=G.legal(vw)if P.col==nil or P.size~=size or P.ver~=t.version then
local here=P.col~=nil and P.size==size and G.cell_at(P.col,P.row,vw.ultimate)or nil
local aJ=false
for _,q in ipairs(list)do if q==here then aJ=true end end
if not aJ then
local aD=list[1]or 1
for _,q in ipairs(list)do
local _,k=G.split(q)if(vw.ultimate and k==5)or(not vw.ultimate and q==5)then aD=q break end
end
P.col,P.row=G.col_row(aD,vw.ultimate)end
P.size,P.ver=size,t.version
end
if dx~=0 or dy~=0 then
local a3,a4=BK().axis(n,G.yaw(n,vw),i)
local sx,sz=BK().step(a3,a4,dx,dy)P.col=aG(0,min(size-1,P.col+sx))P.row=aG(0,min(size-1,P.row+sz))end
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)then
local aK=G.cell_at(P.col,P.row,vw.ultimate)for _,q in ipairs(list)do if q==aK then return TT().move(n,t,"m",aK)end end
end
end
local function R(a_,col,row)
local sq=a_.ultimate and 15 or 30
local n=a_.ultimate and 9 or 3
return OF.ttdraw.cell(col,row,n,n,sq)end
function G.props(n,t,D,now)
local O=t.vw
if not O then return end
local yaw=G.yaw(n,O)
local k=OF.tablekit.PIECE_MODEL_K
local top=OF.tablekit.BOARD_TOP
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board",O.ultimate and"of_tt_tttboard9_geo"or"of_tt_tttboard_geo",x,y,z,k,yaw)
local scale=O.ultimate and 1 or 2
local e=t.ev
local aP=TT().event_age(n)for c=1,#O.board do
local v=O.board[c]if v~=0 then
local col,row=G.col_row(c,O.ultimate)
local a5,a6=R(O,col,row)
local ly=top+0.1
if e.kind=="m"and e.val==c and c==O.last and aP<G.DROP then ly=D.fall(top+20,ly,aP,G.DROP)end
local px,py,pz=D.at(n,a5,ly,a6,yaw)D.put(n,"m"..c,v==1 and"of_tt_x_geo"or"of_tt_o_geo",px,py,pz,k*scale*0.92,yaw)end
end
if O.ultimate then
for b=1,9 do
local st=O.small[b]
local bx,bz=OF.ttdraw.cell((b-1)%3,floor((b-1)/3),3,3,45)if st==1 or st==2 then
local a7,py,a8=D.at(n,bx,top+3.4,bz,yaw)D.put(n,"big"..b,st==1 and"of_tt_x_geo"or"of_tt_o_geo",a7,py,a8,k*2.6,yaw)end
end
if t.state=="T"and#O.line==0 then
local free=O.forced==0 or O.small[O.forced]~=0
for b=1,9 do
if O.small[b]==0 and(free or b==O.forced)then
local a9,ba=OF.ttdraw.cell((b-1)%3,floor((b-1)/3),3,3,45)
local bb,py,bd=D.at(n,a9,top,ba,yaw)D.put(n,"lit"..b,"of_tt_lastmove_geo",bb,py,bd,k*44/OF.tablekit.BOARD_SQ,yaw)end
end
end
end
for w,q in ipairs(O.line)do
local lx,lz,size
if O.ultimate then
lx,lz=OF.ttdraw.cell((q-1)%3,floor((q-1)/3),3,3,45)size=46
else
lx,lz=R(O,(q-1)%3,floor((q-1)/3))size=30
end
local bf,py,bg=D.at(n,lx,top+0.2,lz,yaw)D.put(n,"win"..w,"of_tt_lastmove_geo",bf,py,bg,k*size/OF.tablekit.BOARD_SQ,yaw)end
if O.last>0 and#O.line==0 and not O.ultimate then
local col,row=G.col_row(O.last,false)
local bh,bi=R(O,col,row)
local bj,py,bk=D.at(n,bh,top,bi,yaw)D.put(n,"last","of_tt_lastmove_geo",bj,py,bk,k*28/OF.tablekit.BOARD_SQ,yaw)end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local aj=mine~=nil and TT().selection(n)or nil
if aj==nil or t.state~="T"or t.turn~=mine or aj.col==nil then return end
if O.ultimate and O.forced~=0 and O.small[O.forced]==0 then
for w,q in ipairs(G.legal(O))do
local col,row=G.col_row(q,true)
local bl,bn=R(O,col,row)
local bo,py,bp=D.at(n,bl,top,bn,yaw)D.put(n,"dot"..w,"of_tt_dot_geo",bo,py,bp,k*1.4,yaw)end
end
local bq,br=R(O,aj.col,aj.row)
local bs,py,bt=D.at(n,bq,top+(O.board[G.cell_at(aj.col,aj.row,O.ultimate)]~=0 and 3 or 0),br,yaw)D.put(n,"cursor","of_tt_cursor_geo",bs,py,bt,k*scale,yaw)end
function G.camera(n,t,i,D)
local aO=t.vw
if not aO then return nil end
local yaw=G.yaw(n,aO)
local bu,bw=BK().axis(n,yaw,i)return BK().camera(n,yaw,bu,bw,aO.ultimate and 160 or 130,aO.ultimate and 215 or 185,"ttt")end
function G.hud(n,t,i,H2,sw,sh,D)
local ap=t.vw
local v=ap and G.mark(ap,i)if v==nil then return end
local aL=OF.lang.t(v==1 and"You are X"or"You are O")
local ag
if ap.ultimate then
ag=OF.lang.fill("Small boards: X @ - O @",tostring(J(ap,1)),tostring(J(ap,2)))else
aL=OF.lang.fill(v==1 and"You are X - game @"or"You are O - game @",tostring(ap.game))ag=OF.lang.fill("Match @ - @",tostring(ap.xWins),tostring(ap.oWins))end
BK().plate(H2,D,sw,aL,G.TONE[v],ag)end
G.DEF={key="tictactoe",name="Tic-Tac-Toe",family="board",seats={2,2},thumb="tictactoe",blurb="three in a line - best of three, or nine boards in one (Ultimate)",venues={palace=true,mode=true},moveSound="move",clock={turn=300},rulesets={{key="classic",name="Classic - best of three",clock=300,sheet={"2 players, 3 x 3; best of three games.","Three of your mark in a line wins the game; full is a draw.","X starts the first game, then the start alternates.","Two wins take the match; level after three is a drawn match.","X is drawn at random.","10 s a move - when it runs out, a mark goes on for you.",}},{key="ultimate",name="Ultimate",clock=600,sheet={"2 players, nine small boards in one big one.","Your cell's place sends the other to that small board;","  a decided board (won or full) sends him nowhere - free choice.","Three in a line wins a small board;","  three won small boards in a line win the game.","No line when every board is decided: a draw.","20 s a move - when it runs out, a mark goes on for you.",}},{key="most",name="Ultimate - most boards",clock=600,sheet={"2 players, nine small boards in one big one.","Your cell's place sends the other to that small board;","  a decided board (won or full) sends him nowhere - free choice.","Three won small boards in a line win the game.","No line at the end: whoever won more small boards wins.","20 s a move - when it runs out, a mark goes on for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
