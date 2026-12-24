OF=OF or{}
OF.tgmancala=OF.tgmancala or{}
local G=OF.tgmancala
local function TT()return OF.ttcore end
local function BK()return OF.tgboard end
local floor,a1,min,aO,aL,aM,pi=math.floor,math.max,math.min,math.sqrt,math.sin,math.cos,math.pi
G.PITS=14
G.X={-43.3,-26.0,-8.7,8.7,26.0,43.3}G.Z,G.STORE_X=12.0,66.0
G.TOP=8.0
G.SOW=5
G.CUP_MOST=12
function G.store_of(aP)return aP==1 and 7 or 14 end
function G.pit_of(aQ,j)return aQ==1 and j or 7+j end
function G.side_of_pit(p)if p>=1 and p<=6 then return 1 end
if p>=8 and p<=13 then return 2 end
return nil
end
function G.new_board(aG)
local b={}for p=1,G.PITS do b[p]=(p==7 or p==14)and 0 or aG end
return b
end
function G.side_empty(aH,aR)for j=1,6 do if aH[G.pit_of(aR,j)]>0 then return false end end
return true
end
function G.path(aI,p,aS)
local out={}
local skip=G.store_of(3-aS)
local ao=p
for _=1,aI[p]do
repeat ao=ao%G.PITS+1 until ao~=skip
out[#out+1]=ao
end
return out
end
function G.sow(J,p,ak)
local path=G.path(J,p,ak)J[p]=0
for _,q in ipairs(path)do J[q]=J[q]+1 end
local P=path[#path]
local store=G.store_of(ak)
local what=""if P==store then
what="e"elseif G.side_of_pit(P)==ak and J[P]==1 and J[G.PITS-P]>0 then
J[store]=J[store]+J[P]+J[G.PITS-P]J[P],J[G.PITS-P]=0,0
what="c"end
if G.side_empty(J,1)or G.side_empty(J,2)then
for s=1,2 do
for j=1,6 do
local q=G.pit_of(s,j)J[G.store_of(s)]=J[G.store_of(s)]+J[q]J[q]=0
end
end
return what,true
end
return what,false
end
function G.moves(aJ,aT)
local out={}for j=1,6 do if aJ[G.pit_of(aT,j)]>0 then out[#out+1]=j end end
return out
end
local function R(bf,aU)return aU==bf.a and 1 or 2 end
local function other(aV,aW)return aW==aV.a and aV.b or aV.a end
function G.host_new(gs,rs,order,a2)gs.rng=a2
gs.seeds=rs==2 and 3 or 4
gs.a,gs.b=order[1],order[2]gs.board=G.new_board(gs.seeds)gs.prev=G.new_board(gs.seeds)gs.turn=gs.a
gs.last,gs.sown,gs.what=0,0,""end
function G.host_ask(U,ax,a3,x)if a3~="m"or U.over then return false,"act"end
local j=floor(tonumber(x)or 0)if j<1 or j>6 then return false,"pit"end
local ay=R(U,ax)
local p=G.pit_of(ay,j)
local ad=U.board[p]if ad==0 then return false,"empty"end
for q=1,G.PITS do U.prev[q]=U.board[q]end
local what,ap=G.sow(U.board,p,ay)U.last,U.sown,U.what=p,ad,what..(ap and"s"or"")U.evVal=p*100+ad
U.resolve=G.SOW*ad+16
if ap then
U.over=true
elseif what~="e"then
U.turn=other(U,ax)end
return true
end
function G.host_auto(aX,aY)
local list=G.moves(aX.board,R(aX,aY))if#list==0 then return nil end
return"m",list[aX.rng:int(1,#list)]end
function G.host_standin(aK,aZ)
local ag=R(aK,aZ)
local list=G.moves(aK.board,ag)if#list==0 then return nil end
local best,ab=nil,-1
for _,j in ipairs(list)do
local p=G.pit_of(ag,j)
local b={}for q=1,G.PITS do b[q]=aK.board[q]end
local before=b[G.store_of(ag)]
local what=G.sow(b,p,ag)
local score=(b[G.store_of(ag)]-before)*2+(what=="e"and 10 or 0)+aK.rng:int(0,2)if score>ab then best,ab=j,score end
end
return"m",best
end
function G.host_leave(a4,a_)a4.forfeit=a_
a4.over=true
end
function G.result(aw)
local rows={}for _,s in ipairs({aw.a,aw.b})do
local az=R(aw,s)
local score=aw.board[G.store_of(az)]for j=1,6 do score=score+aw.board[G.pit_of(az,j)]end
if s==aw.forfeit then score=-1 end
rows[#rows+1]={seat=s,score=score}end
return rows
end
local function counts(b)
local out={}for q=1,G.PITS do out[q]=string.format("%02.0f",b[q])end
return table.concat(out)end
function G.public(al)return table.concat({"K"..counts(al.board),tostring(al.a),tostring(al.b),tostring(al.last),tostring(al.sown),al.what,counts(al.prev)},"|")end
local function T(s,from)if type(s)~="string"or#s<from+27 then return nil end
local out={}for q=1,G.PITS do out[q]=tonumber(string.sub(s,from+2*(q-1),from+2*q-1))or 0 end
return out
end
function G.read(a5)
local f=BK().split(a5)if#f<7 or string.sub(f[1],1,1)~="K"then return nil end
local aq,aA=T(f[1],2),T(f[7],1)if aq==nil or aA==nil then return nil end
return{board=aq,prev=aA,a=tonumber(f[2])or 0,b=tonumber(f[3])or 0,last=tonumber(f[4])or 0,sown=tonumber(f[5])or 0,what=f[6]}end
function G.side(a6,i)if i==a6.a then return 1 elseif i==a6.b then return 2 end return nil end
G.TONE={{236,150,60},{70,170,190}}
function G.seat_tone(t,i)
local s=t.vw and G.side(t.vw,i)return s~=nil and G.TONE[s]or nil
end
function G.seat_word(t,i)
local s=t.vw and G.side(t.vw,i)if s==nil then return nil end
return OF.lang.fill("Store @",tostring(t.vw.board[G.store_of(s)]))end
function G.status(n,t,i)
local a7=t.vw
if not a7 or t.state~="T"then return nil end
local again=string.find(a7.what,"e",1,true)~=nil
if t.turn==i then
return OF.lang.t(again and"Into your store - sow again"or"Your turn - pick a pit to sow"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill(again and"@ ended in the store and sows again"or"@ to sow",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Pit")},{"A",OF.lang.t("Sow")}}end
function G.yaw(n,a8)return OF.ttdraw.yaw_between(n,a8.a,a8.b)end
function G.input(n,t,i,c,dx,dy,X)
local aB=t.vw
if t.state~="T"or t.turn~=i or not aB then return end
local aj=G.side(aB,i)if aj==nil then return end
if X.pit==nil or(X.ver~=t.version and aB.board[G.pit_of(aj,X.pit)]==0)then
local list=G.moves(aB.board,aj)X.pit=list[#list]or 6
end
X.ver=t.version
if dx~=0 then X.pit=a1(1,min(6,X.pit+dx))end
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)and aB.board[G.pit_of(aj,X.pit)]>0 then
TT().move(n,t,"m",X.pit)end
end
function G.pit_xz(p)if p==7 then return G.STORE_X,0 end
if p==14 then return-G.STORE_X,0 end
if p<=6 then return G.X[p],G.Z end
return G.X[14-p],-G.Z
end
local ah={}ah[1]={0,3.45,0}for k=0,5 do ah[#ah+1]={2.7*aM(k*pi/3),3.7,2.7*aL(k*pi/3)}end
for k=0,4 do ah[#ah+1]={1.5*aM(k*2*pi/5+0.3),5.0,1.5*aL(k*2*pi/5+0.3)}end
local aa={}for ae=0,1 do
for row=0,8 do
for col=0,2 do
local x,z=(col-1)*3.2+ae*1.6,(row-4)*3.5+ae*1.75
if ae==0 or(col<2 and row<8)then
local rn=aO((x*21/9)^2+z*z)aa[#aa+1]={x,3.0+0.0038*rn*rn+ae*1.6,z}end
end
end
end
G.CUP,G.STORE_SPOTS=ah,aa
local aC={"of_tt_seed_a_geo","of_tt_seed_b_geo","of_tt_seed_c_geo","of_tt_seed_d_geo"}
function G.shown(vw,aN)
local b=vw.board
if vw.last==0 or vw.sown==0 then return b,nil end
local steps=floor(aN/G.SOW)if steps>=vw.sown+2 then return b,nil end
local a0=G.side_of_pit(vw.last)
local path=G.path(vw.prev,vw.last,a0)
local out={}for q=1,G.PITS do out[q]=vw.prev[q]end
out[vw.last]=0
local N=min(steps,#path)for k=1,N do out[path[k]]=out[path[k]]+1 end
if N>=#path then
if steps>=vw.sown+1 then return b,nil end
return out,nil
end
local from=N==0 and vw.last or path[N]return out,{from=from,to=path[N+1],k=(aN-N*G.SOW)/G.SOW}end
function G.props(n,t,D,now)
local am=t.vw
if not am then return end
local yaw=G.yaw(n,am)
local k=OF.tablekit.PIECE_MODEL_K
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board","of_tt_mancala_geo",x,y,z,k,yaw)
local e=t.ev
local a9=TT().event_age(n)
local av,O=am.board,nil
if e.kind=="m"and e.val==am.last*100+am.sown then av,O=G.shown(am,a9)end
for p=1,G.PITS do
local ba,bb=G.pit_xz(p)
local spots=(p==7 or p==14)and aa or ah
local count=min(av[p],(p==7 or p==14)and#aa or G.CUP_MOST)for s=1,count do
local o=spots[s]
local wx,wy,wz=D.at(n,ba+o[1],o[2],bb+o[3],yaw)D.put(n,"p"..p.."s"..s,aC[(p+s)%4+1],wx,wy,wz,k,(yaw+s*9000)%0x10000)end
end
if O~=nil then
local fx,fz=G.pit_xz(O.from)
local tx,tz=G.pit_xz(O.to)
local lx,ly,lz=D.move(fx,G.TOP+1,fz,tx,G.TOP+1,tz,O.k*G.SOW,G.SOW,7)
local bg,bh,bi=D.at(n,lx,ly,lz,yaw)D.put(n,"fly",aC[(O.to%4)+1],bg,bh,bi,k,yaw)end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local aD=mine~=nil and TT().selection(n)or nil
if aD==nil or t.state~="T"or t.turn~=mine or aD.pit==nil then return end
local aE=G.side(am,mine)if aE==nil then return end
local cx,cz=G.pit_xz(G.pit_of(aE,aD.pit))
local bj,bk,bl=D.at(n,cx,G.TOP,cz,yaw)D.put(n,"cursor","of_tt_cursor_geo",bj,bk,bl,k*1.15,yaw)end
function G.camera(n,t,i,D)
local bd=t.vw
if not bd then return nil end
local yaw=G.yaw(n,bd)
local bn,bo=BK().axis(n,yaw,i)return BK().camera(n,yaw,bn,bo,120,175,"manc")end
function G.hud(n,t,i,H2,sw,sh,D)
local ai=t.vw
if not ai then return end
local yaw=G.yaw(n,ai)
local e=t.ev
local aF=e.kind=="m"and e.val==ai.last*100+ai.sown and G.shown(ai,TT().event_age(n))~=ai.board
local me=G.side(ai,i)for p=1,G.PITS do
local px,pz=G.pit_xz(p)
local store=p==7 or p==14
local sx,sy=nil,nil
if not aF then sx,sy=BK().project(n,px,G.TOP+(store and 4 or 9),pz,yaw)end
if sx~=nil then
local mine=me~=nil and(G.side_of_pit(p)==me or p==G.store_of(me))BK().tag(H2,tostring(ai.board[p]),sx,sy,mine and"gold"or"ink")end
end
local s=G.side(ai,i)if s==nil then return end
BK().plate(H2,D,sw,OF.lang.fill("Your store @ - theirs @",tostring(ai.board[G.store_of(s)]),tostring(ai.board[G.store_of(3-s)])),G.TONE[s],nil)end
G.DEF={key="mancala",name="Mancala",family="board",seats={2,2},thumb="mancala",blurb="sow the seeds round the board - the last in your store sows again",venues={palace=true,mode=true},moveSound="move",clock={turn=600},rulesets={{key="classic",name="Classic - 4 seeds",clock=600,sheet={"2 players: six pits each and a store on your right; 4 seeds a pit.","Take every seed of one of your pits and sow one a pit","  anticlockwise - never into the other's store.","The last seed in your store: sow again.","The last in an empty pit of yours, seeds opposite: both to your store.","One side empty: the rest go to their owner's store.","Most seeds wins; equal is a draw. 20 s a move.",}},{key="quick",name="Quick - 3 seeds",clock=600,sheet={"2 players: six pits each and a store on your right; 3 seeds a pit.","Take every seed of one of your pits and sow one a pit","  anticlockwise - never into the other's store.","The last seed in your store: sow again.","The last in an empty pit of yours, seeds opposite: both to your store.","One side empty: the rest go to their owner's store.","Most seeds wins; equal is a draw. 20 s a move.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
