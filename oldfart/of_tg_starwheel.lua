OF=OF or{}
OF.tgstarwheel=OF.tgstarwheel or{}
local G=OF.tgstarwheel
local function TT()return OF.ttcore end
local floor,aO,min,aP,a2,pi=math.floor,math.max,math.min,math.sin,math.cos,math.pi
G.BETS=600
G.ROLL=180
G.SETTLE=150
G.MOST_BETS=3
G.MOST_CHIPS=20
G.DEFAULT_BET=2
G.MOST_SEATS=6
G.WHEEL={0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26}G.RED={}for _,v in ipairs({1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36})do G.RED[v]=true end
G.POCKET_AT={}for k,v in ipairs(G.WHEEL)do G.POCKET_AT[v]=k-1 end
G.OUTSIDE={37,38,39,40,41,42,43,44,45}G.BET_NAMES={[37]="Red",[38]="Black",[39]="Odd",[40]="Even",[41]="1 to 18",[42]="19 to 36",[43]="1st dozen",[44]="2nd dozen",[45]="3rd dozen"}
function G.bet_name(code)if G.BET_NAMES[code]~=nil then return OF.lang.t(G.BET_NAMES[code])end
return OF.lang.fill("Number @",tostring(code))end
function G.payout(code,chips,N)if code<=36 then return code==N and chips*36 or 0 end
if N==0 then return 0 end
local ab=false
if code==37 then ab=G.RED[N]==true
elseif code==38 then ab=G.RED[N]~=true
elseif code==39 then ab=N%2==1
elseif code==40 then ab=N%2==0
elseif code==41 then ab=N<=18
elseif code==42 then ab=N>=19
else
local dz=code-42
ab=N>(dz-1)*12 and N<=dz*12
return ab and chips*3 or 0
end
return ab and chips*2 or 0
end
function G.parse(open)
local out={}for code,chips in string.gmatch(open or"","(%d+)%*(%d+)")do
out[#out+1]={code=tonumber(code),chips=tonumber(chips)}end
return out
end
local function format(aS)
local parts={}for k,b in ipairs(aS)do parts[k]=string.format("%.0f*%.0f",b.code,b.chips)end
return table.concat(parts,"+")end
local function ae(ah)ah.step,ah.simul,ah.turn,ah.clock="bets",true,0,G.BETS
ah.pocket=nil
for _,i in ipairs(ah.order)do
ah.bets[i],ah.staked[i],ah.last[i]={},0,0
ah.st[i]=ah.gone[i]and"-"or"w"end
end
local function ag(aT)
local c=0
for _,i in ipairs(aT.order)do if aT.st[i]=="w"or aT.st[i]=="b"then c=c+1 end end
return c
end
local function spin(R)
local any=false
for _,i in ipairs(R.order)do
if(R.staked[i]or 0)>0 and not R.gone[i]then
R.st[i]="d"any=true
elseif R.st[i]=="w"or R.st[i]=="b"then
R.st[i]="o"end
end
R.simul,R.clock=false,nil
if not any then
R.over=true
return
end
R.spin=R.spin+1
R.pocket=R.rng:int(0,36)R.step,R.turn="spin",0
R.resolve=G.ROLL
R.ev={"r",0,R.pocket}end
local function aE(U)for _,i in ipairs(U.order)do
local az=U.bets[i]if az~=nil and#az>0 then
local back,P=0,0
for _,b in ipairs(az)do
back=back+G.payout(b.code,b.chips,U.pocket)P=P+b.chips
end
if not U.gone[i]then TT().give(U,i,back,"chips")end
U.last[i]=back-P
U.net[i]=(U.net[i]or 0)+back-P
U.st[i]=back>P and"+"or(back==P and"="or"x")end
end
U.step="settle"U.ev={"W",0,0}if U.spin>=U.spins then
U.over=true
else
U.roundOver,U.wait,U.round=true,G.SETTLE,U.spin
end
end
function G.host_new(ai,rs,order,a3)ai.rng=a3
ai.spins=rs==2 and 10 or 5
ai.spin=0
ai.bets,ai.staked,ai.last,ai.net,ai.st,ai.gone={},{},{},{},{},{}for _,i in ipairs(order)do ai.net[i]=0 end
ae(ai)end
function G.host_round(ba)ae(ba)end
function G.host_resolve(a4)if a4.step=="spin"then aE(a4)end
end
function G.host_ask(O,J,aC,x,y)if J==0 and aC=="close"then
if O.step~="bets"then return false,"phase"end
O.missed={}for _,i in ipairs(O.order)do if O.st[i]=="w"then O.missed[i]=true end end
spin(O)return true
end
if O.step~="bets"then return false,"phase"end
local ad=O.bets[J]if ad==nil or O.st[J]=="d"or O.gone[J]then return false,"seat"end
if aC=="bet"then
local code,chips=floor(tonumber(x)or-1),floor(tonumber(y)or 0)if code<0 or code>45 or chips<1 then return false,"bet"end
local aw=O.staked[J]or 0
if aw+chips>G.MOST_CHIPS then return false,"cap"end
local same=nil
for _,bb in ipairs(ad)do if bb.code==code then same=bb end end
if same==nil and#ad>=G.MOST_BETS then return false,"bets"end
if not TT().take(O,J,chips,"chips")then return false,"chips"end
if same~=nil then same.chips=same.chips+chips else ad[#ad+1]={code=code,chips=chips}end
O.staked[J]=aw+chips
O.st[J]="b"O.ev={"k",J,chips}return true
elseif aC=="clear"then
for _,bd in ipairs(ad)do TT().give(O,J,bd.chips,"chips")end
O.bets[J],O.staked[J],O.st[J]={},0,"w"O.ev={"k",J,0}return true
elseif aC=="done"then
if(O.staked[J]or 0)<=0 then return false,"nothing"end
O.st[J]="d"if ag(O)==0 then spin(O)end
return true
end
return false,"act"end
function G.host_auto(bf,aU)if aU==0 and bf.step=="bets"then return"close"end
return nil
end
function G.host_standin(aL,aF)if aL.step~="bets"then return nil end
if(aL.staked[aF]or 0)==0 then return"bet",G.OUTSIDE[aL.rng:int(1,#G.OUTSIDE)],2 end
if aL.st[aF]~="d"then return"done"end
return nil
end
function G.host_leave(gs,aa)if gs.step=="bets"and gs.bets[aa]~=nil then
for _,bg in ipairs(gs.bets[aa])do TT().give(gs,aa,bg.chips,"chips")end
gs.bets[aa],gs.staked[aa]={},0
end
gs.gone[aa]=true
gs.st[aa]="-"if gs.step=="bets"and ag(gs)==0 then
local any=false
for _,i in ipairs(gs.order)do if(gs.staked[i]or 0)>0 and not gs.gone[i]then any=true end end
if any then spin(gs)end
end
end
function G.result(a5)
local rows={}for _,i in ipairs(a5.order)do rows[#rows+1]={seat=i,score=a5.net[i]or 0}end
return rows
end
local aV={bets="b",spin="s",settle="e"}
function G.public(aj)
local ao={}for i=1,G.MOST_SEATS do
if aj.st[i]==nil then
ao[i]=""else
ao[i]=table.concat({aj.st[i],format(aj.bets[i]or{}),tostring(aj.staked[i]or 0),tostring(aj.last[i]or 0),tostring(aj.net[i]or 0)},":")end
end
return table.concat({"W"..(aj.pocket~=nil and tostring(aj.pocket)or"-"),aV[aj.step]or"-",tostring(aj.spin).."."..tostring(aj.spins),table.concat(ao,",")},"|")end
function G.read(a6)
local f={}for part in string.gmatch((a6 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<4 or string.sub(f[1],1,1)~="W"then return nil end
local aM={pocket=tonumber(string.sub(f[1],2)),step=f[2],seat={}}
local a,b=string.match(f[3],"^(%d+)%.(%d+)$")aM.spin,aM.spins=tonumber(a)or 0,tonumber(b)or 5
local k=0
for entry in string.gmatch(f[4]..",","([^,]*),")do
k=k+1
local st,aW,aG,aX,a7=string.match(entry,"^(.):([%d%*%+]*):(%d+):(%-?%d+):(%-?%d+)$")if st~=nil then
aM.seat[k]={st=st,bets=G.parse(aW),staked=tonumber(aG),last=tonumber(aX),net=tonumber(a7)}end
end
return aM
end
G.SPOTS={}for _,v in ipairs(G.OUTSIDE)do G.SPOTS[#G.SPOTS+1]=v end
for v=0,36 do G.SPOTS[#G.SPOTS+1]=v end
function G.seat_word(t,i)
local aY=t.vw
local s=aY and aY.seat[i]or nil
if s==nil then return nil end
if aY.step=="e"and(s.staked or 0)>0 then
if s.last>0 then return OF.lang.fill("won @",tostring(s.last))end
return s.last<0 and OF.lang.fill("lost @",tostring(-s.last))or OF.lang.t("even")end
if s.st=="o"then return OF.lang.t("sits this spin out")end
if(s.staked or 0)>0 then
local aA=OF.lang.fill("@ on @ bets",tostring(s.staked),tostring(#s.bets))if s.st=="d"then aA=aA.." - "..OF.lang.t("done")end
return aA
end
return OF.lang.t("betting")end
function G.status(n,t,i)
local aZ=t.vw
if not aZ or t.state~="T"or aZ.step~="b"then return nil end
local s=aZ.seat[i]if s~=nil and s.st~="d"and s.st~="-"then return OF.lang.t("Place your bets"),"good"end
return OF.lang.t("The bets are open"),"gold"end
function G.hints(t,i)
local aN=t.vw
local s=aN and aN.seat[i]or nil
if not aN or aN.step~="b"or s==nil or s.st=="d"then return{}end
return{{"Stick",OF.lang.t("Bet and chips")},{"A",OF.lang.t("Lay it")},{"Z",OF.lang.t("Take mine back")},{"Y",OF.lang.t("Done - spin")}}end
function G.input(n,t,i,c,dx,dy,X)
local a_=t.vw
if not a_ or t.state~="T"or a_.step~="b"then return end
local s=a_.seat[i]if s==nil or s.st=="d"then return end
X.spot=X.spot or 1
X.chips=X.chips or G.DEFAULT_BET
if dx~=0 then X.spot=(X.spot-1+dx)%#G.SPOTS+1 end
if dy~=0 then X.chips=aO(1,min(G.MOST_CHIPS,X.chips+dy))end
if TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"bet",G.SPOTS[X.spot],X.chips)elseif TT().pressed(c,Z_TRIG or 0x2000)then TT().move(n,t,"clear")elseif TT().pressed(c,Y_BUTTON or 0x0080)then TT().move(n,t,"done")end
end
G.DROP=0.8
function G.motion(a8,aH)
local aI=G.ROLL/30
local k=min(1,aO(0,a8/G.ROLL))
local W0=2*pi*1.6*aI
local B0=2*pi*2.4*aI*G.DROP
local function ak(x)return W0*(x-x*x/2)end
local aJ=(G.POCKET_AT[aH]or 0)*2*pi/37
local ap=ak(k)if k>=G.DROP then return ap,ap+aJ,0.68 end
local q=k/G.DROP
local a0=ak(G.DROP)+aJ
return ap,a0+B0/2-B0*(q-q*q/2),1.0-0.25*q*q
end
G.WHEEL_R=46
G.heard={}G.spunAt={}
function G.spin_age(n,t,bh)
local key=tostring(t.gid)..":"..tostring(bh.spin)
local row=G.spunAt[n]
local now=OF.util.optional("get_global_timer",0)or 0
if row==nil or row.key~=key then
local a9=t.ev.kind=="r"and TT().event_age(n)or 0
row={key=key,at=now-min(a9,G.ROLL)}G.spunAt[n]=row
end
return now-row.at
end
function G.props(n,t,D,now)
local aB=t.vw
if not aB then return end
local c=TT().spot(n)
local top=c.y+D.TABLE_TOP
D.put(n,"bowl","of_ct_bowl_geo",c.x,c.y,c.z,D.MODEL_K,c.yaw)
local T=aB.step=="s"
local ax=T and G.spin_age(n,t,aB)or G.ROLL
local ay,aq,r=(now%3600)/3600*2*pi*2,0,1
local aD=aB.pocket~=nil and(T or aB.step=="e")if aD then ay,aq,r=G.motion(ax,aB.pocket)end
if T and ax>=G.ROLL*G.DROP and G.heard[n]~=t.ev.n then
G.heard[n]=t.ev.n
D.play(n,"ball")end
D.put(n,"wheel","of_ct_wheel_geo",c.x,top+2,c.z,D.MODEL_K,floor(-ay*0x8000/pi)%0x10000)if aD then
local br=G.WHEEL_R*r
local bx,bz=c.x+aP(-aq)*br,c.z+a2(-aq)*br
local aQ=0
local al=G.ROLL*G.DROP
if T and ax>al and ax<al+12 then aQ=aP((ax-al)/12*pi)*4 end
D.put(n,"ball","of_ct_ball_geo",bx,top+9-(1-r)*10+aQ,bz,D.MODEL_K,0)end
local bi=D.radius(n)for i=1,t.n do
local s=aB.seat[i]if s~=nil and t.seats[i]~=nil and(s.staked or 0)>0 then
local x,y,z=D.toward(n,i,bi-70,0,0.2)D.stakes(n,"bet"..i,s.staked,x,y,z,false)end
end
end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="r"then D.play(n,"wheel")elseif e.kind=="k"then D.play(n,"chips")elseif(e.kind=="W"or e.kind=="G")and t.vw then
local any=false
for i,s in pairs(t.vw.seat)do
if(s.last or 0)>0 then D.react_seat(t,i,true)any=true
elseif(s.last or 0)<0 then D.react_seat(t,i,false)end
end
if any and e.kind=="W"then D.play(n,"win")end
end
end
function G.camera(n,t,i,D)
local aK=t.vw
if not aK or(aK.step~="s"and aK.step~="e")then return nil end
local c,s=TT().spot(n),TT().seat_spot(n,i)
local top=c.y+D.TABLE_TOP
local av=aK.step=="e"or G.spin_age(n,t,aK)>G.ROLL*0.75
local d=av and 0.45 or 0.65
return av and"wheelclose"or"wheel",c.x+(s.x-c.x)*d,top+(av and 95 or 150),c.z+(s.z-c.z)*d,c.x,top+6,c.z
end
local function am(v)if v==0 then return{40,160,80}end
return G.RED[v]and{214,40,48}or{30,30,38}end
function G.hud(n,t,i,H2,sw,sh,D)
local vw=t.vw
if not vw then return end
local base=floor(sh-H2.MARGIN-110)D.line(H2,OF.lang.fill("37 pockets - the green zero is the house's edge - spin @ of @",tostring(min(vw.spins,vw.spin+(vw.step=="b"and 1 or 0))),tostring(vw.spins)),floor(sh*0.11),sw,nil)
local s=vw.seat[i]if s==nil then return end
if vw.step=="b"and s.st~="d"then
local aR=TT().selection(n)or{}
local code=G.SPOTS[aR.spot or 1]
local a1=code<=36 and"35 to 1"or(code>=43 and"2 to 1"or"1 to 1")D.line(H2,OF.lang.fill("@ - @ chips",G.bet_name(code),tostring(aR.chips or G.DEFAULT_BET)).." - "..OF.lang.fill("pays @",a1),base-44,sw,"gold")end
if#s.bets>0 then
local parts={}for k,b in ipairs(s.bets)do parts[k]=OF.lang.fill("@ on @",tostring(b.chips),G.bet_name(b.code))end
D.line(H2,table.concat(parts,"   "),base,sw,nil)end
if vw.step=="e"and vw.pocket~=nil then
local w=D.line(H2,OF.lang.fill("The ball is in @",tostring(vw.pocket)),base-88,sw,nil)H2.rect(floor((sw-w)/2)-40,base-88,30,40,am(vw.pocket),255)if(s.staked or 0)>0 then
local back=s.last+s.staked
D.line(H2,back>0 and OF.lang.fill("@ chips back",tostring(back))or OF.lang.t("Not this time"),base-44,sw,s.last>0 and"gold"or nil)end
end
end
G.DEF={key="starwheel",name="Star Wheel",family="dice",order=1,seats={1,6},purse="chips",house="roulette",venues={palace=true,mode=false},reach="r",clock={turn=600},rulesets={{key="classic",name="Five spins",clock=600,sheet={"1-6 players against the house; 37 pockets, 0 to 36 - the green zero is the house's edge.","The bets open for everybody at once (20 s): up to three bets, 20 play chips in all.","Stick: the bet and the chips; A lays it, Z takes yours back, Y: done.","A number pays 35 to 1; red/black, odd/even, 1-18/19-36 pay 1 to 1; a dozen 2 to 1.","The zero beats every outside bet. The wheel shows exactly the pocket the host rolled.","Five spins; the places go by the chips won.",}},{key="long",name="Ten spins",clock=600,sheet={"The same wheel, ten spins long: up to three bets, 20 play chips in all a spin.","A number pays 35 to 1, the even-money bets 1 to 1, a dozen 2 to 1; the zero is the house's.","The places go by the chips won over the ten spins.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
