OF=OF or{}
OF.tgbaccarat=OF.tgbaccarat or{}
local G=OF.tgbaccarat
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,aO,min=math.floor,math.max,math.min
G.DECKS=8
G.BETS=450
G.DEAL=150
G.THIRD=90
G.SETTLE=150
G.DEFAULT_BET=5
G.MOST_BET=20
G.POINTS_BET=10
G.MOST_SEATS=6
G.SIDES={[0]="Player",[1]="Banker",[2]="Tie"}
function G.card_value(ch)
local r=TK.card(ch)if r==nil then return 0 end
if r==12 then return 1 end
if r<=7 then return r+2 end
return 0
end
function G.total(aA)
local t=0
for k=1,#aA do t=t+G.card_value(string.sub(aA,k,k))end
return t%10
end
function G.player_draws(total)return total<=5 end
function G.banker_draws(total,v)if v==nil then return total<=5 end
if total<=2 then return true end
if total==3 then return v~=8 end
if total==4 then return v>=2 and v<=7 end
if total==5 then return v>=4 and v<=7 end
if total==6 then return v>=6 and v<=7 end
return false
end
function G.payout(aq,ao,ap)if ap==2 then
if aq==2 then return ao*9 end
return ao
end
if aq~=ap then return 0 end
if aq==0 then return ao*2 end
return ao+floor(ao*19/20)end
local function aj(a2)
local c=0
for _,i in ipairs(a2.order)do if a2.st[i]=="w"then c=c+1 end end
return c
end
local function av(aC,i)if aC.st[i]=="b"and(aC.bet[i]or 0)>0 and not aC.points then TT().give(aC,i,aC.bet[i],"chips")end
end
local function ah(O)O.step="bets"O.simul,O.turn,O.clock=true,0,G.BETS
O.pc,O.bc,O.sp,O.sb,O.winner,O.phase="","",0,0,nil,nil
O.hand=O.hand+1
for _,i in ipairs(O.order)do
O.bet[i],O.side[i],O.last[i]=0,nil,0
O.st[i]=O.gone[i]and"-"or"w"end
end
local function ab(aK)
local bd=aK.shoe[#aK.shoe]aK.shoe[#aK.shoe]=nil
return bd
end
local function aw(N)
local any=false
for _,i in ipairs(N.order)do
if N.st[i]=="b"then any=true elseif N.st[i]=="w"then N.st[i]="o"end
end
N.simul,N.clock=false,nil
if not any then
N.over=true
return
end
local aR=TK.deck(G.DECKS)N.shoe=TK.shuffle(aR,function(k)return N.rng:int(0,k-1)end)N.pc=ab(N)N.bc=ab(N)N.pc=N.pc..ab(N)N.bc=N.bc..ab(N)N.sp,N.sb=2,2
N.step,N.turn,N.phase="deal",0,"a"N.resolve=G.DEAL
N.ev={"d",0,0}end
local function ae(R)
local p,b=G.total(R.pc),G.total(R.bc)
local ai=p>b and 0 or(b>p and 1 or 2)R.winner=ai
for _,i in ipairs(R.order)do
if R.st[i]=="b"then
local aD,aS=R.bet[i],R.side[i]
local back=G.payout(aS,aD,ai)if R.points then
R.last[i]=back-aD
else
if back>0 then TT().give(R,i,back,"chips")end
R.last[i]=back-aD
end
R.net[i]=(R.net[i]or 0)+R.last[i]end
end
R.step="settle"R.resolve=G.SETTLE
R.ev={"W",ai,0}end
function G.host_resolve(J)if J.step=="settle"then
if J.hand>=J.hands_of then
J.over=true
else
ah(J)end
return
end
if J.step~="deal"then return end
if J.phase=="a"then
local p,b=G.total(J.pc),G.total(J.bc)if p>=8 or b>=8 then return ae(J)end
if G.player_draws(p)then
J.pc=J.pc..ab(J)J.sp=3
J.phase="b"J.resolve=G.THIRD
J.ev={"c",0,1}return
end
if G.banker_draws(b,nil)then
J.bc=J.bc..ab(J)J.sb=3
J.ev={"c",0,2}J.phase="z"J.resolve=G.THIRD
return
end
return ae(J)elseif J.phase=="b"then
local b=G.total(string.sub(J.bc,1,2))
local v=G.card_value(string.sub(J.pc,3,3))if G.banker_draws(b,v)then
J.bc=J.bc..ab(J)J.sb=3
J.ev={"c",0,2}J.phase="z"J.resolve=G.THIRD
return
end
return ae(J)end
return ae(J)end
function G.host_new(gs,rs,order,a3)gs.rng=a3
gs.points=rs==3
gs.hands_of=rs==2 and 10 or 5
gs.hand=0
gs.bet,gs.side,gs.last,gs.net,gs.st,gs.gone={},{},{},{},{},{}gs.pc,gs.bc,gs.sp,gs.sb="","",0,0
for _,i in ipairs(order)do gs.net[i]=0 end
ah(gs)end
function G.host_ask(P,T,aP,x,y)if aP=="close"and T==0 then
if P.step~="bets"then return false,"phase"end
P.missed={}for _,i in ipairs(P.order)do if P.st[i]=="w"then P.missed[i]=true end end
aw(P)return true
end
if aP~="bet"then return false,"act"end
if P.step~="bets"or P.st[T]~="w"then return false,"phase"end
local ax=floor(tonumber(y)or-1)if ax<0 or ax>2 then return false,"side"end
local U=P.points and G.POINTS_BET or floor(tonumber(x)or 0)if not P.points then
if U<1 or U>min(G.MOST_BET,TT().room(P,T,"chips"))then return false,"amount"end
if not TT().take(P,T,U,"chips")then return false,"chips"end
end
P.bet[T],P.side[T],P.st[T]=U,ax,"b"P.ev={"k",T,U}if aj(P)==0 then aw(P)end
return true
end
function G.host_auto(aT,aE)if aE==0 then return aT.step=="bets"and"close"or nil end
if aT.step=="bets"and aT.st[aE]=="w"then return"bet",G.DEFAULT_BET,1 end
return nil
end
function G.host_standin(aL,aU)if aL.step~="bets"or aL.st[aU]~="w"then return nil end
local aF=aL.rng:int(1,100)
local aV=aF<=55 and 1 or(aF<=95 and 0 or 2)return"bet",aL.rng:int(1,4)*5,aV
end
function G.host_leave(ag,ad)if ag.step=="bets"and(ag.st[ad]=="b")then av(ag,ad)ag.bet[ad],ag.st[ad]=0,"-"end
ag.gone[ad]=true
if ag.st[ad]=="w"then ag.st[ad]="-"end
if ag.step=="bets"and not ag.over then
local any=false
for _,i in ipairs(ag.order)do if ag.st[i]=="b"then any=true end end
if any and aj(ag)==0 then aw(ag)end
end
end
function G.result(aW)
local rows={}for _,i in ipairs(aW.order)do
local score=aW.net[i]or 0
if aW.gone[i]then score=-99999 end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private()return nil end
local aX={bets="b",deal="d",settle="s"}
function G.public(X)
local ak={}for i=1,G.MOST_SEATS do
if X.st[i]==nil then
ak[i]=""else
ak[i]=table.concat({X.st[i],X.side[i]~=nil and tostring(X.side[i])or"-",tostring(X.bet[i]or 0),tostring(X.last[i]or 0),tostring(X.net[i]or 0)},":")end
end
local pc=string.sub(X.pc or"",1,X.sp or 0)
local bc=string.sub(X.bc or"",1,X.sb or 0)
local a4=X.step=="settle"and({[0]="P",[1]="B",[2]="T"})[X.winner]or"-"return table.concat({"B"..tostring(X.hand or 0).."."..tostring(X.hands_of or 5),aX[X.step]or"-",pc,bc,a4,table.concat(ak,","),X.points and"p"or""},"|")end
function G.read(a5)
local f={}for part in string.gmatch((a5 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<6 or string.sub(f[1],1,1)~="B"then return nil end
local h,hs=string.match(f[1],"^B(%d+)%.(%d+)$")
local a6={hand=tonumber(h)or 0,hands=tonumber(hs)or 5,step=f[2],pc=f[3],bc=f[4],win=f[5],seat={},points=f[7]=="p"}
local k=0
for entry in string.gmatch(f[6]..",","([^,]*),")do
k=k+1
local st,aY,a7,aZ,a8=string.match(entry,"^(.):([%-%d]):(%d+):(%-?%d+):(%-?%d+)$")if st~=nil then
a6.seat[k]={st=st,side=tonumber(aY),bet=tonumber(a7),last=tonumber(aZ),net=tonumber(a8)}end
end
return a6
end
function G.seat_word(t,i)
local a_=t.vw
local s=a_ and a_.seat[i]or nil
if s==nil then return nil end
if s.st=="w"then return OF.lang.t("betting")end
if s.st=="o"then return OF.lang.t("sits this hand out")end
if a_.step=="s"then
if s.last>0 then return OF.lang.fill("won @",tostring(s.last))end
if s.last<0 then return OF.lang.fill("lost @",tostring(-s.last))end
return(s.bet or 0)>0 and OF.lang.t("push")or""end
if(s.bet or 0)>0 and s.side~=nil then
return OF.lang.fill("@ on @",tostring(s.bet),OF.lang.t(G.SIDES[s.side]))end
return""end
function G.status(n,t,i)
local a0=t.vw
if not a0 or t.state~="T"then return nil end
if a0.step=="b"then
local s=a0.seat[i]if s~=nil and s.st=="w"then return OF.lang.t("Place your bet - Player, Banker or Tie"),"good"end
return OF.lang.t("The bets are open"),"gold"end
return nil
end
function G.hints(t,i)
local aM=t.vw
local s=aM and aM.seat[i]or nil
if aM and aM.step=="b"and s~=nil and s.st=="w"then
return{{"Left/Right",OF.lang.t("Side")},{"Up/Down",OF.lang.t("Chips")},{"A",OF.lang.t("Place it")}}end
return{}end
function G.input(n,t,i,c,dx,dy,aa)
local aG=t.vw
if not aG or t.state~="T"then return end
aa.bet=aa.bet or G.DEFAULT_BET
aa.side=aa.side or 1
local s=aG.seat[i]if aG.step~="b"or s==nil or s.st~="w"then return end
if dx~=0 then aa.side=(aa.side+dx)%3 end
if not aG.points and dy~=0 then aa.bet=aO(1,min(G.MOST_BET,aa.bet+dy*(aa.bet>=5 and 5 or 1)))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"bet",aG.points and G.POINTS_BET or aa.bet,aa.side)end
end
function G.props(n,t,D,now)
local aH=t.vw
if not aH then return end
local c=TT().spot(n)
local d=TT().dealer_spot(n)or c
local ay={x=d.x+(c.x-d.x)*0.2,y=c.y+D.TABLE_TOP+4,z=d.z+(c.z-d.z)*0.2}
local bg=D.radius(n)for al=0,1 do
local aB=al==0 and aH.pc or aH.bc
for k=1,#aB do
local x,y,z=D.toward(n,-1,bg-96-(k==3 and 10 or 0),(al==0 and-34 or 34)+(k-1)*17*(al==0 and-1 or 1),0.6)
local a9=k==3 and 0x4000 or 0
D.dealt(n,"c"..al.."_"..k,string.sub(aB,k,k),x,y,z,(d.yaw+a9)%0x10000,ay,0,true)end
end
for i=1,t.n do
local s=aH.seat[i]if s~=nil and t.seats[i]~=nil and(s.bet or 0)>0 then
local x,y,z=D.toward(n,i,bg-54,(s.side or 1)*14-14,0.2)D.stakes(n,"bet"..i,aH.points and 5 or s.bet,x,y,z,false)end
end
D.put(n,"shoe","of_ct_shoe_geo",ay.x+22,c.y+D.TABLE_TOP,ay.z,D.MODEL_K,d.yaw)end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="d"then D.play(n,"shuffle")elseif e.kind=="c"then D.play(n,"card")elseif e.kind=="k"then D.play(n,"chips")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.last or 0)>0 then D.react_seat(t,i,true)any=true
elseif(s.last or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local a1=t.vw
if not a1 or(a1.step~="d"and a1.step~="s")then return nil end
local d,s=TT().dealer_spot(n),TT().seat_spot(n,i)if d==nil then return nil end
local x,y,z=D.toward(n,-1,D.radius(n)-100,0,0)return"dealer",s.x+(d.x-s.x)*0.2,s.y+210,s.z+(d.z-s.z)*0.2,x,y,z
end
local function am(ba,x,y,w,h,word,on,mark)ba.plate(x,y,w,h,{strip=on and"gold"or nil,lit=on})ba.text_mid(word,x+w/2,y+h/2,"heading",on and"gold"or"ink",255,"center")end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)
local base=floor(sh-H2.MARGIN-170)
local az=OF.lang.fill("hand @ of @",tostring(aO(1,vw.hand)),tostring(vw.hands))
local s=vw.seat[i]if vw.points and s~=nil then az=az.."  -  "..OF.lang.fill("your points @",tostring(s.net or 0))end
D.line(H2,az,top,sw,"info")
local w,aI=38,6
local function row(aN,cx,y)
local list=TK.chars(aN)
local total=#list*(w+aI)-aI
local x0=floor(cx-total/2)for k=1,#list do D.hud_card(H2,list[k],x0+(k-1)*(w+aI),y,w,255)end
end
if vw.pc~=""then
row(vw.pc,sw/2-150,top+54)row(vw.bc,sw/2+150,top+54)
local py=top+54+floor(w*180/128)+14
H2.text_mid(OF.lang.fill("Player @",tostring(G.total(vw.pc))),sw/2-150,py,"heading",vw.win=="P"and"gold"or"ink",255,"center")H2.text_mid(OF.lang.fill("Banker @",tostring(G.total(vw.bc))),sw/2+150,py,"heading",vw.win=="B"and"gold"or"ink",255,"center")if vw.win=="T"then H2.text_mid(OF.lang.t("A tie"),sw/2,py+34,"heading","gold",255,"center")end
end
if s==nil then return end
if vw.step=="b"and s.st=="w"then
local aQ=TT().selection(n)or{}
local bb=aQ.side or 1
local pw,ph=150,44
local bf=floor(sw/2-(3*pw+2*12)/2)for k=0,2 do am(H2,bf+k*(pw+12),base-100,pw,ph,OF.lang.t(G.SIDES[k]),bb==k)end
local aJ=vw.points and G.POINTS_BET or(aQ.bet or G.DEFAULT_BET)D.line(H2,OF.lang.fill("Your bet: @ chips - Banker pays less 5%",tostring(aJ)),base-48,sw,"gold")elseif vw.step=="s"then
local line=s.last>0 and OF.lang.fill("You win - +@",tostring(s.last))or(s.last<0 and OF.lang.fill("You lose - @",tostring(s.last)))or((s.bet or 0)>0 and OF.lang.t("A push - your bet comes back")or nil)if line~=nil then D.line(H2,line,base-48,sw,s.last>0 and"gold"or nil)end
end
end
G.DEF={key="baccarat",name="Baccarat",family="card",order=44,seats={1,6},purse="chips",house="baccarat",thumb="baccarat",blurb="Player, Banker or Tie - the hand nearest nine wins",venues={palace=true,mode=true},reach="dcf",clock={turn=600},rulesets={{key="classic",name="Five hands",clock=600,sheet={"1-6 players; Luigi deals, eight decks, shuffled every hand. Bet 1-20 play chips (A) on Player, Banker or Tie.","Values: ace 1, 2-9 face, ten and courts 0; a hand is the sum mod 10. 8 or 9 on two cards is a natural.","Player draws on 0-5, stands on 6-7. The Banker draws by Luigi's table (he follows the Player's third card).","Higher total wins. Player pays 1:1, Banker 1:1 less 5%, Tie 8:1 (Player and Banker bets come back on a Tie).","Five hands; the places go by the chips won. No bet: you sit the hand out.",}},{key="long",name="Ten hands",clock=600,sheet={"The same table, ten hands long. Bet 1-20 chips on Player, Banker or Tie each hand.","Player 1:1, Banker 1:1 less 5%, Tie 8:1; a Tie returns the Player and Banker bets.","The places go by the chips won over the ten hands.",}},{key="points",name="Points",clock=600,sheet={"1-6 players, no chips: every hand is played for 10 points on Player, Banker or Tie.","Same rules: the hand nearest nine wins, naturals end it, the third-card table decides the draws.","Player +10, Banker +9, Tie +80 (Player and Banker bets push on a Tie), a loss -10.","Five hands; the most points win, equal totals share the place.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,result=G.result,private=G.private,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
