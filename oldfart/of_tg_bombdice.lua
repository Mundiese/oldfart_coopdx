OF=OF or{}
OF.tgbombdice=OF.tgbombdice or{}
local G=OF.tgbombdice
local function TT()return OF.ttcore end
local floor,ap,min,aG,pi,aH=math.floor,math.max,math.min,math.sin,math.pi,math.abs
G.BETS=450
G.ROLL=90
G.SETTLE=120
G.DEFAULT_BET=2
G.MOST_CHIPS=20
G.MOST_SEATS=6
G.KINDS={"U","S","O"}G.NAMES={U="Under 7",S="Seven",O="Over 7"}G.PAYS={U=2,S=5,O=2}
function G.payout(kind,chips,d1,d2)
local ak=d1+d2
local aI=(kind=="U"and ak<7)or(kind=="S"and ak==7)or(kind=="O"and ak>7)return aI and chips*(G.PAYS[kind]or 0)or 0
end
local function X(gs)gs.step,gs.simul,gs.turn,gs.clock="bets",true,0,G.BETS
gs.d1,gs.d2=nil,nil
for _,i in ipairs(gs.order)do
gs.kind[i],gs.chips[i],gs.last[i]=nil,0,0
gs.st[i]=gs.gone[i]and"-"or"w"end
end
local function ad(aJ)
local c=0
for _,i in ipairs(aJ.order)do if aJ.st[i]=="w"then c=c+1 end end
return c
end
local function ae(N)
local any=false
for _,i in ipairs(N.order)do
if N.st[i]=="b"then any=true elseif N.st[i]=="w"then N.st[i]="o"end
end
N.simul,N.clock=false,nil
if not any then
N.over=true
return
end
N.throw=N.throw+1
N.d1,N.d2=N.rng:int(1,6),N.rng:int(1,6)N.step,N.turn="throw",0
N.resolve=G.ROLL
N.ev={"r",0,N.d1*10+N.d2}end
local function al(J)for _,i in ipairs(J.order)do
local kind,chips=J.kind[i],J.chips[i]or 0
if kind~=nil and chips>0 then
local back=G.payout(kind,chips,J.d1,J.d2)if not J.gone[i]then TT().give(J,i,back,"chips")end
J.last[i]=back-chips
J.net[i]=(J.net[i]or 0)+back-chips
J.st[i]=back>chips and"+"or"x"end
end
J.step="settle"J.ev={"W",0,0}if J.throw>=J.throws then
J.over=true
else
J.roundOver,J.wait,J.round=true,G.SETTLE,J.throw
end
end
function G.host_new(ab,rs,order,aK)ab.rng=aK
ab.throws=rs==2 and 10 or 5
ab.throw=0
ab.kind,ab.chips,ab.last,ab.net,ab.st,ab.gone={},{},{},{},{},{}for _,i in ipairs(order)do ab.net[i]=0 end
X(ab)end
function G.host_round(aR)X(aR)end
function G.host_resolve(aL)if aL.step=="throw"then al(aL)end
end
function G.host_ask(R,T,aq,x,y)if T==0 and aq=="close"then
if R.step~="bets"then return false,"phase"end
R.missed={}for _,i in ipairs(R.order)do if R.st[i]=="w"then R.missed[i]=true end end
ae(R)return true
end
if aq~="bet"or R.step~="bets"or R.st[T]~="w"then return false,"phase"end
local kind=G.KINDS[floor(tonumber(x)or 0)]
local chips=floor(tonumber(y)or 0)if kind==nil or chips<1 or chips>G.MOST_CHIPS then return false,"bet"end
if not TT().take(R,T,chips,"chips")then return false,"chips"end
R.kind[T],R.chips[T],R.st[T]=kind,chips,"b"R.ev={"k",T,chips}if ad(R)==0 then ae(R)end
return true
end
function G.host_auto(aS,aw)if aw==0 and aS.step=="bets"then return"close"end
return nil
end
function G.host_standin(ax,ay)if ax.step=="bets"and ax.st[ay]=="w"then return"bet",ax.rng:int(1,3),2 end
return nil
end
function G.host_leave(U,O)if U.step=="bets"and U.st[O]=="b"and(U.chips[O]or 0)>0 then
TT().give(U,O,U.chips[O],"chips")U.kind[O],U.chips[O]=nil,0
end
U.gone[O]=true
U.st[O]="-"if U.step=="bets"and ad(U)==0 then
local any=false
for _,i in ipairs(U.order)do if U.st[i]=="b"then any=true end end
if any then ae(U)end
end
end
function G.result(aM)
local rows={}for _,i in ipairs(aM.order)do rows[#rows+1]={seat=i,score=aM.net[i]or 0}end
return rows
end
local az={bets="b",throw="t",settle="e"}
function G.public(aa)
local ag={}for i=1,G.MOST_SEATS do
if aa.st[i]==nil then
ag[i]=""else
ag[i]=table.concat({aa.st[i],aa.kind[i]or"-",tostring(aa.chips[i]or 0),tostring(aa.last[i]or 0),tostring(aa.net[i]or 0)},":")end
end
return table.concat({"D"..(aa.d1~=nil and(tostring(aa.d1)..tostring(aa.d2))or"-"),az[aa.step]or"-",tostring(aa.throw).."."..tostring(aa.throws),table.concat(ag,",")},"|")end
function G.read(aN)
local f={}for part in string.gmatch((aN or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<4 or string.sub(f[1],1,1)~="D"then return nil end
local ai={step=f[2],seat={}}
local a,b=string.match(f[1],"^D(%d)(%d)$")ai.d1,ai.d2=tonumber(a),tonumber(b)
local t1,t2=string.match(f[3],"^(%d+)%.(%d+)$")ai.throw,ai.throws=tonumber(t1)or 0,tonumber(t2)or 5
local k=0
for entry in string.gmatch(f[4]..",","([^,]*),")do
k=k+1
local st,kind,chips,aA,aO=string.match(entry,"^(.):(.):(%d+):(%-?%d+):(%-?%d+)$")if st~=nil then
ai.seat[k]={st=st,kind=kind~="-"and kind or nil,chips=tonumber(chips),last=tonumber(aA),net=tonumber(aO)}end
end
return ai
end
function G.seat_word(t,i)
local aB=t.vw
local s=aB and aB.seat[i]or nil
if s==nil then return nil end
if aB.step=="e"and s.kind~=nil then
return s.last>0 and OF.lang.fill("won @",tostring(s.last))or OF.lang.fill("lost @",tostring(-s.last))end
if s.st=="o"then return OF.lang.t("sits this throw out")end
if s.kind~=nil then return OF.lang.fill("@ on @",tostring(s.chips),OF.lang.t(G.NAMES[s.kind]))end
return OF.lang.t("betting")end
function G.status(n,t,i)
local aC=t.vw
if not aC or t.state~="T"or aC.step~="b"then return nil end
local s=aC.seat[i]if s~=nil and s.st=="w"then return OF.lang.t("Place your bet"),"good"end
return OF.lang.t("The bets are open"),"gold"end
function G.hints(t,i)
local ao=t.vw
local s=ao and ao.seat[i]or nil
if not ao or ao.step~="b"or s==nil or s.st~="w"then return{}end
return{{"Stick",OF.lang.t("Bet and chips")},{"A",OF.lang.t("Lay it")}}end
function G.input(n,t,i,c,dx,dy,P)
local aD=t.vw
if not aD or t.state~="T"or aD.step~="b"then return end
local s=aD.seat[i]if s==nil or s.st~="w"then return end
P.kind=P.kind or 1
P.chips=P.chips or G.DEFAULT_BET
if dx~=0 then P.kind=(P.kind-1+dx)%3+1 end
if dy~=0 then P.chips=ap(1,min(G.MOST_CHIPS,P.chips+dy))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"bet",P.kind,P.chips)end
end
G.thrownAt={}
function G.throw_age(n,t,aT)
local key=tostring(t.gid)..":"..tostring(aT.throw)
local row=G.thrownAt[n]
local now=OF.util.optional("get_global_timer",0)or 0
if row==nil or row.key~=key then
local aP=t.ev.kind=="r"and TT().event_age(n)or 0
row={key=key,at=now-min(aP,G.ROLL)}G.thrownAt[n]=row
end
return now-row.at
end
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
local c=TT().spot(n)
local tx,ty,tz=D.at(n,0,0.3,0)D.put(n,"tray","of_tt_tray_geo",tx,ty,tz,OF.tablekit.PIECE_MODEL_K,c.yaw)if vw.d1~=nil and(vw.step=="t"or vw.step=="e")then
local am=vw.step=="t"and G.throw_age(n,t,vw)or G.ROLL
local d=TT().dealer_spot(n)or c
for k=1,2 do
local face=k==1 and vw.d1 or vw.d2
local q=min(1,am/(G.ROLL*0.6))
local e=1-(1-q)*(1-q)
local sx,sz=d.x+(c.x-d.x)*0.35,d.z+(c.z-d.z)*0.35
local ex,ey,ez=D.at(n,k==1 and-12 or 12,1.3,k==1 and 5 or-5)
local x,z=sx+(ex-sx)*e,sz+(ez-sz)*e
local aQ=aH(aG(q*pi*3))*20*(1-q)
local aj=am-(G.ROLL*0.6-D.ROLL)D.die(n,"die"..k,face,x,ey+aQ,z,(k*9000+floor(am*300))%0x10000,ap(0,aj),true)end
end
local aU=D.radius(n)for i=1,t.n do
local s=vw.seat[i]if s~=nil and t.seats[i]~=nil and s.kind~=nil and(s.chips or 0)>0 then
local aE=s.kind=="U"and-16 or(s.kind=="O"and 16 or 0)
local x,y,z=D.toward(n,i,aU-70,aE,0.2)D.stakes(n,"bet"..i,s.chips,x,y,z,false)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="r"then D.play(n,"dice")elseif e.kind=="k"then D.play(n,"chips")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.last or 0)>0 then D.react_seat(t,i,true)any=true
elseif(s.last or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local aF=t.vw
if not aF or(aF.step~="t"and aF.step~="e")then return nil end
local c,s=TT().spot(n),TT().seat_spot(n,i)return"tray",c.x+(s.x-c.x)*0.55,c.y+D.TABLE_TOP+120,c.z+(s.z-c.z)*0.55,c.x,c.y+D.TABLE_TOP,c.z
end
function G.hud(n,t,i,H2,sw,sh,D)
local ah=t.vw
if not ah then return end
local base=floor(sh-H2.MARGIN-110)D.line(H2,OF.lang.t("Under 7 and Over 7: 15 in 36, pay 1 to 1 - Seven: 6 in 36, pays 4 to 1"),floor(sh*0.11),sw,nil)
local s=ah.seat[i]if s==nil then return end
if ah.step=="b"and s.st=="w"then
local av=TT().selection(n)or{}
local kind=G.KINDS[av.kind or 1]D.line(H2,OF.lang.fill("@ - @ chips",OF.lang.t(G.NAMES[kind]),tostring(av.chips or G.DEFAULT_BET)),base-44,sw,"gold")elseif ah.step=="e"and ah.d1~=nil then
D.line(H2,OF.lang.fill("@ and @",tostring(ah.d1),tostring(ah.d2)).." = "..tostring(ah.d1+ah.d2),base-44,sw,nil)if s.kind~=nil then
local back=s.last+s.chips
D.line(H2,back>0 and OF.lang.fill("@ chips back",tostring(back))or OF.lang.t("Not this time"),base,sw,back>0 and"gold"or nil)end
end
end
G.DEF={key="bombdice",name="Bob-omb Dice",family="dice",order=2,seats={1,6},purse="chips",venues={palace=true,mode=false},reach="r",clock={turn=450},rulesets={{key="classic",name="Five throws",clock=450,sheet={"1-6 players against the house; Luigi throws two dice.","The bets open for everybody at once (15 s): one bet, 1-20 play chips (stick, A).","Under 7 (2-6) and Over 7 (8-12): 15 in 36, pay 1 to 1. Seven: 6 in 36, pays 4 to 1.","The dice land on exactly what the host rolled.","Five throws; the places go by the chips won.",}},{key="long",name="Ten throws",clock=450,sheet={"The same tray, ten throws long: one bet a throw, 1-20 play chips.","Under and Over pay 1 to 1, Seven pays 4 to 1.","The places go by the chips won over the ten throws.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
