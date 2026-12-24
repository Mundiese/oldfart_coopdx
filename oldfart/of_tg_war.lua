OF=OF or{}
OF.tgwar=OF.tgwar or{}
local G=OF.tgwar
local function TT()return OF.ttcore end
local TK=OF.tablekit
local floor,aB,min=math.floor,math.max,math.min
G.STAKE=2
G.FLIP=90
G.SHOW=45
G.TAKE=40
G.CAP=5*60*30
G.MOST_SEATS=6
local function J()return OF.util.optional("get_global_timer",0)or 0 end
local function live(aP,i)return aP.pile[i]~=nil and not aP.gone[i]and not aP.out[i]end
local function O(aZ)
local out={}for _,i in ipairs(aZ.order)do if live(aZ,i)then out[#out+1]=i end end
return out
end
local function holding(a_,i)
local b=a_.battle[i]return#(a_.pile[i]or"")+(b~=nil and(#b.up+#b.down)or 0)end
local function ah(am,need)am.need,am.flipped={},{}for _,i in ipairs(need)do am.need[i]=true end
am.step,am.turn,am.simul="flip",0,true
am.flipEnd=J()+G.FLIP
am.clock=G.FLIP
end
local function T(aD)aD.battle,aD.level,aD.taker={},0,nil
local need=O(aD)for _,i in ipairs(need)do aD.battle[i]={up="",down=""}end
ah(aD,need)end
local function ai(a0)
local total=a0.left or 0
for _,v in pairs(a0.contrib)do total=total+v end
return total
end
local function finish(gs)
local most,best=-1,{}for _,i in ipairs(gs.order)do
if live(gs,i)then
local c=holding(gs,i)if c>most then most,best=c,{i}elseif c==most then best[#best+1]=i end
end
end
local total=ai(gs)if total>0 and#best>0 then
local ao,each={},floor(total/#best)for k,i in ipairs(best)do ao[i]=each+(k==1 and(total-each*#best)or 0)end
TT().pay_pot(gs,ao,total,"coins")end
gs.winner=#best==1 and best[1]or 0
gs.shared=best
gs.step,gs.turn,gs.simul,gs.clock="end",0,false,nil
gs.ev={"W",gs.winner,aB(0,total-(gs.contrib[gs.winner]or 0))}gs.over=true
end
function G.host_new(P,rs,order,aM)P.rng=aM
P.pile,P.contrib,P.gone,P.out={},{},{},{}P.left,P.outAt,P.outs=0,{},0
local R={}for _,i in ipairs(order)do
if TT().take(P,i,G.STAKE,"coins")then
P.contrib[i]=G.STAKE
P.pile[i]=""R[#R+1]=i
else
P.out[i]=true
end
end
P.battle={}if#R<2 then
for i,v in pairs(P.contrib)do TT().give(P,i,v,"coins")end
P.contrib={}P.over=true
return
end
local aQ=TK.shuffle(TK.deck(1),function(k)return aM:int(0,k-1)end)for k,ch in ipairs(aQ)do
local i=R[(k-1)%#R+1]P.pile[i]=P.pile[i]..ch
end
P.t0=J()T(P)end
local function aG(aH,i)
local b=aH.battle[i]
local p=aH.pile[i]or""if aH.level>0 and#p>=2 then
b.down=b.down..string.sub(p,1,1)p=string.sub(p,2)end
b.up=b.up..string.sub(p,1,1)aH.pile[i]=string.sub(p,2)aH.flipped[i]=true
end
local function ad(a1)for i in pairs(a1.need)do if not a1.flipped[i]then return false end end
return true
end
local function U(ax)ax.step,ax.turn,ax.simul,ax.clock="show",0,false,nil
ax.resolve=G.SHOW
ax.ev={"f",0,ax.level}end
function G.host_ask(aa,ae,aN)if aN=="close"and ae==0 then
if aa.step~="flip"then return false,"phase"end
for _,i in ipairs(aa.order)do
if aa.need[i]and not aa.flipped[i]then aG(aa,i)end
end
U(aa)return true
end
if aN~="flip"then return false,"act"end
if aa.step~="flip"or not aa.need[ae]or aa.flipped[ae]or not live(aa,ae)then return false,"flip"end
aG(aa,ae)if ad(aa)then
U(aa)else
aa.clock=aB(1,(aa.flipEnd or J())-J())aa.ev={"t",ae,0}end
return true
end
local function aE(aF)
local best,top=-1,{}for _,i in ipairs(aF.order)do
local b=aF.battle[i]if aF.need[i]and b~=nil and#b.up>aF.level then
local r=TK.card(string.sub(b.up,aF.level+1,aF.level+1))or-1
if r>best then best,top=r,{i}elseif r==best then top[#top+1]=i end
end
end
return top
end
local function ap(aq)
local any=false
for _,i in ipairs(aq.order)do
if live(aq,i)and holding(aq,i)==0 then
aq.out[i]=true
aq.outs=aq.outs+1
aq.outAt[i]=aq.outs
any=true
end
end
return any
end
function G.host_resolve(N)if N.step=="show"then
local top=aE(N)if#top==1 then
N.taker=top[1]else
local can={}for _,i in ipairs(top)do if#(N.pile[i]or"")>0 then can[#can+1]=i end end
if#can==1 then
N.taker=can[1]elseif#can==0 then
N.taker=top[N.rng:int(1,#top)]else
N.level=N.level+1
N.ev={"v",0,N.level}ah(N,can)return
end
end
N.step="take"N.resolve=G.TAKE
N.ev={"k",N.taker,0}elseif N.step=="take"then
local won={}for _,i in ipairs(N.order)do
local b=N.battle[i]if b~=nil then
for k=1,#b.up do won[#won+1]=string.sub(b.up,k,k)end
for k=1,#b.down do won[#won+1]=string.sub(b.down,k,k)end
end
end
TK.shuffle(won,function(k)return N.rng:int(0,k-1)end)
local t=N.taker
N.battle={}if live(N,t)then
N.pile[t]=N.pile[t]..table.concat(won)else
local l=O(N)if l[1]~=nil then N.pile[l[1]]=N.pile[l[1]]..table.concat(won)end
end
N.lastTaker=t
ap(N)if#O(N)<=1 or J()-(N.t0 or 0)>=G.CAP then return finish(N)end
T(N)end
end
function G.host_auto(aK,ay)if ay==0 then return aK.step=="flip"and"close"or nil end
if aK.step=="flip"and aK.need[ay]and not aK.flipped[ay]then return"flip"end
return nil
end
function G.host_standin(aR,aI)if aR.step=="flip"and aR.need[aI]and not aR.flipped[aI]then return"flip"end
return nil
end
function G.host_leave(X,ag)if X.contrib[ag]~=nil then
X.left=X.left+X.contrib[ag]X.contrib[ag]=nil
end
X.gone[ag]=true
X.pile[ag]=""if X.need~=nil then X.need[ag]=nil end
if X.over then return end
if#O(X)<=1 then return finish(X)end
if X.step=="flip"and ad(X)then
local any=false
for _ in pairs(X.need)do any=true end
if any then U(X)else T(X)end
end
end
function G.result(az)
local rows={}for _,i in ipairs(az.order)do
local score
if az.gone[i]then score=-999
elseif az.out[i]and az.outAt[i]==nil then score=-998
elseif az.out[i]then score=-900+az.outAt[i]else score=holding(az,i)end
rows[#rows+1]={seat=i,score=score}end
return rows
end
function G.private(a7,a5)return nil
end
local aS={flip="f",show="s",take="t",["end"]="e"}
function G.public(ab)
local al={}for i=1,G.MOST_SEATS do
if ab.pile[i]==nil and not ab.out[i]then
al[i]=""else
local b=(ab.battle or{})[i]
local aA="-"if ab.out[i]or ab.gone[i]then aA="o"elseif ab.need~=nil and ab.need[i]and ab.step=="flip"then aA=ab.flipped[i]and"f"or"n"end
al[i]=table.concat({tostring(#(ab.pile[i]or"")),b~=nil and b.up or"",tostring(b~=nil and#b.down or 0),aA},":")end
end
local left=aB(0,G.CAP-(J()-(ab.t0 or J())))return table.concat({"W"..(aS[ab.step]or"-"),tostring(ab.level or 0),table.concat(al,","),tostring(ab.taker or 0),tostring(ai(ab)),tostring(ab.winner or 0),tostring(floor(left/30))},"|")end
function G.read(a2)
local f={}for part in string.gmatch((a2 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="W"then return nil end
local a3={step=string.sub(f[1],2,2),level=tonumber(f[2])or 0,seat={},taker=tonumber(f[4])or 0,pot=tonumber(f[5])or 0,winner=tonumber(f[6])or 0,left=tonumber(f[7])or 0}
local k=0
for entry in string.gmatch(f[3]..",","([^,]*),")do
k=k+1
local aJ,up,aT,aU=string.match(entry,"^(%d+):(%a*):(%d+):(.)$")if aJ~=nil then
a3.seat[k]={pile=tonumber(aJ),up=up,down=tonumber(aT)or 0,flag=aU}end
end
return a3
end
function G.seat_word(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s==nil then return nil end
if s.flag=="o"then return OF.lang.t("out of cards")end
if s.flag=="n"then return OF.lang.fill("@ cards - turning",tostring(s.pile))end
return OF.lang.fill("@ cards",tostring(s.pile))end
function G.status(n,t,i)
local aj=t.vw
if not aj or(t.state~="T"and t.state~="R")then return nil end
local s=aj.seat[i]if aj.step=="f"and s~=nil and s.flag=="n"then
if aj.level>0 then return OF.lang.t("War! Lay one down and one up (A)"),"bad"end
return OF.lang.t("Turn your card (A)"),"good"end
if aj.step=="f"and aj.level>0 then return OF.lang.t("War!"),"bad"end
if aj.step=="t"and aj.taker>0 and t.seats[aj.taker]~=nil then
if aj.taker==i then return OF.lang.t("You take the battle"),"good"end
return OF.lang.fill("@ takes the battle",TT().name_of(t.seats[aj.taker])),"gold"end
return nil
end
function G.hints(t,i)
local s=t.vw and t.vw.seat[i]or nil
if s~=nil and s.flag=="n"then return{{"A",OF.lang.t("Turn")}}end
return{}end
function G.input(n,t,i,c,dx,dy,a6)
local s=t.vw and t.vw.seat[i]or nil
if t.state=="T"and s~=nil and s.flag=="n"and TT().pressed(c,A_BUTTON or 0x8000)then
TT().move(n,t,"flip")end
end
local function av(s)return#s.up+s.down end
function G.props(n,t,D,now)
local aw=t.vw
if not aw then return end
local a4=D.radius(n)
local ak=aw.step=="t"and aw.taker>0
local to=ak and TT().seat_spot(n,aw.taker)or nil
for i=1,t.n do
local s=aw.seat[i]if s~=nil and t.seats[i]~=nil then
local sp=TT().seat_spot(n,i)if s.pile>0 then
local x,y,z=D.toward(n,i,a4-64,18,0.4)D.pile(n,"p"..i,s.pile,x,y,z,sp.yaw,nil)end
local from={x=sp.x,y=sp.y+60,z=sp.z}if ak then
local tx,ty,tz=D.toward(n,aw.taker,a4-64,18,3)
local fx,fy,fz=D.toward(n,i,a4-118,0,1)for k=1,av(s)do
D.dealt(n,"w"..t.ev.n.."_"..i.."_"..k,nil,tx,ty+k*TK.CARD_STEP,tz,to.yaw,{x=fx,y=fy,z=fz},0,false)end
else
for k=1,#s.up do
local aC=a4-118-(k-1)*22
if k>1 and k-1<=s.down then
local x,y,z=D.toward(n,i,aC+6,-7,0.4)D.dealt(n,"d"..i.."_"..k,nil,x,y,z,sp.yaw+0x0600,from,0,false)end
local x,y,z=D.toward(n,i,aC,0,0.6+TK.CARD_STEP)D.dealt(n,"u"..i.."_"..k,string.sub(s.up,k,k),x,y,z,sp.yaw,from)end
end
end
end
if aw.pot>0 then
local x,y,z=D.toward(n,-1,-10,0,0.2)D.stakes(n,"pot",aw.pot,x,y,z,true)end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="t"or e.kind=="f"then D.play(n,"card")elseif e.kind=="v"then D.play(n,"call")elseif e.kind=="k"then D.play(n,"shuffle")elseif e.kind=="G"and t.vw then
for k=1,t.n do
local s=t.vw.seat[k]if s~=nil and s.flag~="o"then D.react_seat(t,k,k==t.vw.winner or t.place[k]==1)end
end
end
end
function G.camera(n,t,i,D)
local aL=t.vw
if not aL or aL.level==0 or(aL.step~="f"and aL.step~="s")then return nil end
local c,s=TT().spot(n),TT().seat_spot(n,i)if c==nil or s==nil then return nil end
return"war",c.x+(s.x-c.x)*0.45,c.y+200,c.z+(s.z-c.z)*0.45,c.x,c.y+D.TABLE_TOP,c.z
end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local top=floor(sh*0.11)
local left=aB(0,floor(vw.left-(J()-(t.got or J()))/30))
local aV,aW=floor(left/60),left%60
local aX=OF.lang.fill("Pot @ coins",tostring(vw.pot)).."  -  "..OF.lang.fill("time left @",string.format("%.0f:%02.0f",aV,aW))D.line(H2,aX,top,sw,"gold")
local list={}for k=1,t.n do
local s=vw.seat[k]if s~=nil and#s.up>vw.level and t.seats[k]~=nil then list[#list+1]={k=k,s=s}end
end
if#list>0 and vw.step~="t"then
local w,aO=44,30
local each=w+aO
local x0=floor(sw/2-(#list*each-aO)/2)
local y=top+58
for j,row in ipairs(list)do
local x=x0+(j-1)*each
local aY=string.sub(row.s.up,-1)
local h=D.hud_card(H2,aY,x,y,w,255)H2.text_mid(TT().name_of(t.seats[row.k]),x+w/2,y+h+14,"body",row.k==i and"accent"or"ink",255,"center")end
end
local base=floor(sh-H2.MARGIN-120)
local s=vw.seat[i]if vw.level>0 and(vw.step=="f"or vw.step=="s")then
D.line(H2,vw.level>1 and OF.lang.fill("War! (@ deep)",tostring(vw.level))or OF.lang.t("War!"),floor(sh*0.36),sw,"bad","bad")end
if s~=nil and s.flag~="o"then
D.line(H2,OF.lang.fill("Your pile: @ cards",tostring(s.pile)),base,sw,s.flag=="n"and"accent"or nil)elseif s~=nil then
D.line(H2,OF.lang.t("You are out of cards - watch the rest"),base,sw,nil)end
end
G.DEF={key="war",name="War",family="card",order=6,seats={2,6},purse="coins",thumb="war",blurb="everybody turns a card - the highest takes them all; a tie is a war",venues={palace=true,mode=true},clock={turn=G.FLIP},rulesets={{key="classic",name="Classic",clock=G.FLIP,sheet={"2-6 players; the whole deck is dealt face down, a pile each. Everybody puts 2 coins in the pot.","Everybody turns his top card at once (A; after 3 s it turns by itself).","The highest card (ace high) takes every card of the battle under its pile.","A tie for the highest is a war: the tied lay one down and one up, until one is highest.","Out of cards = out. One player holds them all, or 5 minutes are up: the most cards win.","Equal counts share the place and the pot.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
