OF=OF or{}
OF.tgfourrow=OF.tgfourrow or{}
local G=OF.tgfourrow
local function TT()return OF.ttcore end
local floor,aG,min=math.floor,math.max,math.min
G.COLS,G.ROWS=7,6
G.CELL,G.FOOT=10,4
G.SCALE=1.6
G.FACE=2.3
G.FALL=16
G.ROUND_WAIT=150
local function N(c,r)return(r-1)*G.COLS+c end
G.idx=N
local function J(aQ,c)for r=1,G.ROWS do
if aQ[N(c,r)]==0 then return r end
end
return nil
end
G.drop_row=J
local aH={{1,0},{0,1},{1,1},{1,-1}}
local function O(aR,c,r,v)for _,d in ipairs(aH)do
local cells={N(c,r)}for aW=-1,1,2 do
local k=1
while true do
local cc,rr=c+d[1]*k*aW,r+d[2]*k*aW
if cc<1 or cc>G.COLS or rr<1 or rr>G.ROWS or aR[N(cc,rr)]~=v then break end
cells[#cells+1]=N(cc,rr)k=k+1
end
end
if#cells>=4 then
table.sort(cells)return{cells[1],cells[2],cells[3],cells[4]}end
end
return nil
end
G.line_at=O
local function full(aS)for c=1,G.COLS do if aS[N(c,G.ROWS)]==0 then return false end end
return true
end
local function ah()
local b={}for k=1,G.COLS*G.ROWS do b[k]=0 end
return b
end
local function other(a3,a4)return a4==a3.red and a3.yellow or a3.red end
function G.host_new(X,rs,order,aX)X.rng=aX
X.quick=rs==2
local ae,ax=order[1],order[2]if aX:int(1,2)==1 then X.red,X.yellow=ae,ax else X.red,X.yellow=ax,ae end
X.wins={[X.red]=0,[X.yellow]=0}X.game=1
X.board=ah()X.turn=ae
X.last,X.line=0,nil
end
function G.host_ask(P,ai,a6,x)if a6~="m"then return false,"act"end
local c=floor(tonumber(x)or 0)if c<1 or c>G.COLS or P.line~=nil then return false,"column"end
local r=J(P.board,c)if r==nil then return false,"full"end
local v=ai==P.red and 1 or 2
P.board[N(c,r)]=v
P.last=N(c,r)P.evVal=c*10+r
P.resolve=floor(G.FALL*(G.ROWS-r+1)/G.ROWS)+6
local line=O(P.board,c,r,v)if line~=nil then
P.line=line
P.wins[ai]=P.wins[ai]+1
P.loser=other(P,ai)G.game_over(P)elseif full(P.board)then
P.loser=nil
G.game_over(P)else
P.turn=other(P,ai)end
return true
end
function G.game_over(aj)
local a,b=aj.wins[aj.red],aj.wins[aj.yellow]if not aj.quick or a>=2 or b>=2 or aj.game>=3 then
aj.over=true
return
end
aj.roundOver=true
aj.wait=G.ROUND_WAIT
aj.round=aj.game
end
function G.host_round(gs)
local am=gs.loser or other(gs,gs.started or gs.turn)gs.game=gs.game+1
gs.board=ah()gs.last,gs.line,gs.loser=0,nil,nil
gs.turn,gs.started=am,am
end
function G.host_auto(a7,bd)
local open={}for c=1,G.COLS do if J(a7.board,c)~=nil then open[#open+1]=c end end
if#open==0 then return nil end
return"m",open[a7.rng:int(1,#open)]end
local function ak(a,b,c,d,v)
local mine,R,aY=0,0,0
for _,x in ipairs({a,b,c,d})do
if x==v then mine=mine+1 elseif x==0 then aY=aY+1 else R=R+1 end
end
if R==0 then return mine==3 and 5 or(mine==2 and 2 or 0)end
if mine==0 then return R==3 and-4 or(R==2 and-1 or 0)end
return 0
end
function G.judge(aa,v)
local sc=0
for r=1,G.ROWS do if aa[N(4,r)]==v then sc=sc+3 end end
for r=1,G.ROWS do
for c=1,G.COLS do
for _,d in ipairs(aH)do
local c3,r3=c+d[1]*3,r+d[2]*3
if c3>=1 and c3<=G.COLS and r3>=1 and r3<=G.ROWS then
sc=sc+ak(aa[N(c,r)],aa[N(c+d[1],r+d[2])],aa[N(c+d[1]*2,r+d[2]*2)],aa[N(c3,r3)],v)end
end
end
end
return sc
end
local ORDER={4,3,5,2,6,1,7}
local function ao(T,v,aq,ab,aI)if aq==0 then return G.judge(T,v)end
local any=false
for _,c in ipairs(ORDER)do
local r=J(T,c)if r~=nil then
any=true
T[N(c,r)]=v
local aC
if O(T,c,r,v)~=nil then
aC=1000+aq
else
aC=-ao(T,3-v,aq-1,-aI,-ab)end
T[N(c,r)]=0
if aC>ab then ab=aC end
if ab>=aI then break end
end
end
if not any then return 0 end
return ab
end
function G.best_column(ad,v,aT)
local best,bv=nil,-math.huge
for _,c in ipairs(ORDER)do
local r=J(ad,c)if r~=nil then
ad[N(c,r)]=v
local aZ=O(ad,c,r,v)~=nil and 2000 or-ao(ad,3-v,aT-1,-math.huge,-bv)ad[N(c,r)]=0
if aZ>bv then best,bv=c,aZ end
end
end
return best
end
function G.host_standin(av,aJ,lvl)
local mine=aJ==av.red and 1 or 2
if(lvl or 2)>=3 then
local c=G.best_column(av.board,mine,4)if c~=nil then return"m",c end
end
for _,v in ipairs({mine,3-mine})do
for c=1,G.COLS do
local r=J(av.board,c)if r~=nil then
av.board[N(c,r)]=v
local a8=O(av.board,c,r,v)av.board[N(c,r)]=0
if a8~=nil then return"m",c end
end
end
end
for _,c in ipairs({4,3,5,2,6,1,7})do
if J(av.board,c)~=nil and av.rng:int(1,3)>1 then return"m",c end
end
return G.host_auto(av,aJ)end
function G.host_leave(aD,aK)aD.forfeit=aK
local stay=other(aD,aK)aD.wins[stay]=aG(aD.wins[stay],aD.quick and 2 or 1)aD.over=true
end
function G.result(aE)
local rows={}for _,s in ipairs({aE.red,aE.yellow})do
if s~=aE.forfeit then rows[#rows+1]={seat=s,score=aE.wins[s]}end
end
if aE.forfeit~=nil then rows[#rows+1]={seat=aE.forfeit,score=-1}end
return rows
end
function G.public(al)
local cells={}for k=1,G.COLS*G.ROWS do cells[k]=tostring(al.board[k])end
local line=al.line~=nil and table.concat(al.line,".")or""return table.concat({"B"..table.concat(cells),tostring(al.red),tostring(al.yellow),tostring(al.last or 0),line,tostring(al.wins[al.red]).."-"..tostring(al.wins[al.yellow]),tostring(al.game)},"|")end
function G.read(a9)
local f={}for part in string.gmatch((a9 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="B"or#f[1]~=1+G.COLS*G.ROWS then return nil end
local aF={board={},red=tonumber(f[2])or 0,yellow=tonumber(f[3])or 0,last=tonumber(f[4])or 0,line={},game=tonumber(f[7])or 1}for k=1,G.COLS*G.ROWS do aF.board[k]=tonumber(string.sub(f[1],k+1,k+1))or 0 end
for x in string.gmatch(f[5],"%d+")do aF.line[#aF.line+1]=tonumber(x)end
local a,b=string.match(f[6],"^(%d+)%-(%d+)$")aF.redWins,aF.yellowWins=tonumber(a)or 0,tonumber(b)or 0
return aF
end
G.TONE={{214,48,48},{246,200,40}}
function G.seat_tone(t,i)
local a5=t.vw
if not a5 then return nil end
if i==a5.red then return G.TONE[1]end
if i==a5.yellow then return G.TONE[2]end
return nil
end
function G.seat_word(t,i)
local aL=t.vw
if not aL then return nil end
local quick=t.rs==2
if i==aL.red then return quick and OF.lang.fill("Red - @",tostring(aL.redWins))or OF.lang.t("Red")end
if i==aL.yellow then return quick and OF.lang.fill("Yellow - @",tostring(aL.yellowWins))or OF.lang.t("Yellow")end
return nil
end
function G.status(n,t,i)
local ba=t.vw
if not ba or t.state~="T"then return nil end
if t.turn==i then return OF.lang.t("Your turn - drop a disc"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill(t.turn==ba.red and"@ to play - Red"or"@ to play - Yellow",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Column")},{"A",OF.lang.t("Drop")}}end
function G.input(n,t,i,c,dx,dy,ap)if t.state~="T"or t.turn~=i or not t.vw then return end
ap.col=ap.col or 4
if dx~=0 then
local bf,bg=OF.tgboard.axis(n,G.frame_yaw(n,t.vw),i)
local sx=OF.tgboard.step(bf,bg,dx,0)ap.col=aG(1,min(G.COLS,ap.col+sx))end
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)and J(t.vw.board,ap.col)~=nil then
TT().move(n,t,"m",ap.col)end
end
local function ag(c,r)return(c-4)*G.CELL*G.SCALE,(G.FOOT+(r-0.5)*G.CELL)*G.SCALE
end
local function aw()return OF.tablekit.PIECE_MODEL_K*G.SCALE end
local function aU()return OF.tablekit.BOARD_SQ end
function G.frame_yaw(n,bb)return OF.ttdraw.yaw_between(n,bb.red,bb.yellow)end
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
local yaw=G.frame_yaw(n,vw)
local k=aw()
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"c4frame","of_tt_c4frame_geo",x,y,z,k,yaw)
local e=t.ev
local U=nil
if e.kind=="m"and e.val>0 then
local a_=TT().event_age(n)
local r=e.val%10
if a_<G.FALL then U={cell=N(floor(e.val/10),r),age=a_,r=r}end
end
local top=(G.FOOT+G.ROWS*G.CELL+7)*G.SCALE
for aV=1,G.COLS do
for r=1,G.ROWS do
local v=vw.board[N(aV,r)]if v~=0 then
local lx,ly=ag(aV,r)if U~=nil and U.cell==N(aV,r)then
ly=D.fall(top,ly,U.age,aG(4,floor(G.FALL*(G.ROWS-r+1)/G.ROWS)))end
local px,py,pz=D.at(n,lx,ly,0,yaw)D.put(n,"d"..N(aV,r),v==1 and"of_tt_c4disc_r_geo"or"of_tt_c4disc_y_geo",px,py,pz,k,yaw)end
end
end
local aM=k*G.CELL/aU()for w,aN in ipairs(vw.line)do
local bh,r=(aN-1)%G.COLS+1,floor((aN-1)/G.COLS)+1
local bi,bj=ag(bh,r)for ay=-1,1,2 do
local bk,py,bl=D.at(n,bi,bj,ay*(G.FACE+0.4)*G.SCALE,yaw)D.put(n,"win"..w..ay,"of_tt_lastmove_geo",bk,py,bl,aM,yaw,ay*0x4000)end
end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local a0=mine~=nil and TT().selection(n)or nil
if a0~=nil and t.state=="T"and t.turn==mine then
local col=a0.col or 4
local bn=(col-4)*G.CELL*G.SCALE
local bo,py,bp=D.at(n,bn,top+2*G.SCALE,0,yaw)D.put(n,"ghost",mine==vw.red and"of_tt_c4disc_r_geo"or"of_tt_c4disc_y_geo",bo,py,bp,k,yaw)
local r=J(vw.board,col)if r~=nil then
local aO=mine==vw.red and 1 or-1
local cx,cy=ag(col,r)
local qx,qy,qz=D.at(n,cx,cy,aO*(G.FACE+0.6)*G.SCALE,yaw)D.put(n,"aim","of_tt_cursor_geo",qx,qy,qz,k*1.05,yaw,aO*0x4000)end
end
end
function G.camera(n,t,i,D)
local aP=t.vw
if not aP then return nil end
local yaw=G.frame_yaw(n,aP)
local az=i==aP.yellow and-1 or 1
if i~=aP.red and i~=aP.yellow then
local c,s=TT().spot(n),TT().seat_spot(n,i)
local bq,br=s.x-c.x,s.z-c.z
local a=yaw*math.pi/0x8000
az=(bq*math.sin(a)+br*math.cos(a))>=0 and 1 or-1
end
local a1=(G.FOOT+G.ROWS*G.CELL/2)*G.SCALE
local bs,py,bt=D.at(n,0,a1+105,az*270,yaw)
local fx,fy,fz=D.at(n,0,a1-4,0,yaw)return"c4"..az,bs,py,bt,fx,fy,fz
end
function G.hud(n,t,i,H2,sw,sh,D)
local aA=t.vw
if not aA or(i~=aA.red and i~=aA.yellow)then return end
local red=i==aA.red
local aB=red and OF.lang.t("You are Red")or OF.lang.t("You are Yellow")if t.rs==2 then
aB=OF.lang.fill(red and"You are Red - game @"or"You are Yellow - game @",tostring(aA.game))end
local w=H2.ink_width(aB,"body")+70
local x,y=floor((sw-w)/2),floor(H2.MARGIN+60)H2.plate(x,y,w,38,{})D.disc(H2,x+24,y+19,11,red and G.TONE[1]or G.TONE[2],255)H2.text_mid(aB,x+46,y+19,"body","ink",255,"left")if t.rs==2 then
local score=OF.lang.fill("Match @ - @",tostring(aA.redWins),tostring(aA.yellowWins))
local a2=H2.ink_width(score,"body")+40
H2.plate(floor((sw-a2)/2),y+44,a2,34,{})H2.text_mid(score,sw/2,y+61,"body","ink2",255,"center")end
end
G.DEF={key="fourrow",name="Four in a Row",family="board",seats={2,2},venues={palace=true,mode=true},moveSound="move",clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2 players, 7 columns, 6 rows.","Drop a disc: it falls to the lowest free hole.","Four of your colour in a line wins - across, up or diagonal.","A full frame with no line is a draw.","Who starts and the colours are drawn at random.","20 s a move - when it runs out, a disc drops for you.",}},{key="quick",name="Quick - best of three",clock=450,sheet={"2 players, 7 columns, 6 rows; best of three games.","Four of your colour in a line wins the game.","The loser of a game starts the next one.","1 - 1 with a drawn third game is a drawn match.","15 s a move - when it runs out, a disc drops for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
