OF=OF or{}
OF.tournament=OF.tournament or{}
local G=OF.tournament
local function ax(bs,kind,seconds,value,bH)if OF.util.asks(OF.gamemodes,"tell_to")then
return OF.gamemodes.tell_to("VOTE",bs,kind,seconds,value,bH)end
return OF.groups.toast("VOTE",bs,kind,seconds,value,bH)end
G.KEY="ofTourney"G.BOARD_KEY="ofTourBoard"G.FORMATS={"points","stays","ladder","stocks","matchpoint","show"}G.FORMAT_NAMES={points="points per place",stays="winner stays",ladder="arena ladder",stocks="stock up",matchpoint="match point",show="elimination show",}G.FORMAT_HELP={points="every place pays; the last round pays double",stays="win a round to take the seat; three in a row takes the title",ladder="pairs down the table; the better placed of each moves up",stocks="the first half earns lives, the second half costs them",matchpoint="reach the target, then win a round to take it",show="the bottom of the field is cut each round; one is left",}G.ROUNDS={5,8,10,3}G.POOLS={"all","lined","kinds"}G.POOL_NAMES={all="every mode",lined="the ones lined up",kinds="kinds in turn"}G.FINALES={"any","decider"}G.FINALE_NAMES={any="any mode",decider="a decider"}G.DECIDERS={"laststanding","sumo","lasttile","deflect"}G.STREAK=3
G.MIN_PLAYERS=2
G.RETRY_SECONDS=5
G.SHOW_IN=99
function G.match_target(bK,rounds)
local cH=OF.util.asks(OF.standings,"points_for")and OF.standings.points_for(1,bK)or 8
return cH*math.ceil((tonumber(rounds)or 5)/2)end
local aj=2
local aI=1295
local bL=12
local bM=6
local ay="\31"
local aJ,aK,aU,a1="points",5,"all","measured"
local aL="any"
local running=false
local O=0
local T=0
local format="points"
local aV="measured"
local a2="all"
local ak=nil
local aW=0
local rows={}
local aa={}
local U=nil
local ag=0
local ad=false
local av=nil
local P=nil
local aM="any"
local J=nil
local ah={}
local aX=false
local R=nil
local aN="^([^"..ay.."]*)"..ay.."?(.*)$"
local aG="^(%S) (%a+) (%d+) (%d+) (%a+) (%a+) (%d+) (%a+)$"
local function fields()
local out={state="-",fmt="points",round=0,of=5,curve="measured",pool="all",stamp=0,extra="",finale="any"}
local text=gGlobalSyncTable[G.KEY]if type(text)~="string"then return out end
local b3,ck=string.match(text,aN)if b3==nil then return out end
local bU,fmt,round,of,cI,pl,stamp,cr=string.match(b3,aG)if bU==nil then return out end
out.state=bU
if G.FORMAT_NAMES[fmt]~=nil then out.fmt=fmt end
out.round=tonumber(round)or 0
out.of=tonumber(of)or 5
out.curve=cI
if G.POOL_NAMES[pl]~=nil then out.pool=pl end
out.stamp=tonumber(stamp)or 0
out.extra=ck or""if G.FINALE_NAMES[cr]~=nil then out.finale=cr end
return out
end
function G.state()return fields()end
local function aO()
local text=gGlobalSyncTable[G.KEY]if type(text)~="string"then return"-"end
local b4=string.match(text,aN)if b4==nil then return"-"end
return string.match(b4,aG)or"-"end
function G.crowning()return ad
end
local function N(bw,cl)if not OF.util.is_host()then return false end
local now=fields()
local stamp=now.stamp
if bw=="c"then stamp=(stamp%9999)+1 end
local live=running or bw=="c"
local cs=string.format("%s %s %.0f %.0f %s %s %.0f %s",bw,live and format or aJ,live and O or 0,live and T or aK,live and aV or a1,live and a2 or aU,stamp,live and aM or aL)
OF.util.publish(G.KEY,cs..ay..(cl or""))end
local function aB(id,name)
local row=rows[id]if row==nil then
row={called=name or id,points=0,places={},wins=0,best=0,stocks=0,last=nil,cut=nil}rows[id]=row
end
if name~=nil and name~=""then row.called=name end
return row
end
local function present()
local list,bN={},{}for _,entry in ipairs(OF.util.connected_players())do
local id=OF.util.player_id(entry.localIndex)if id~=nil and bN[id]==nil then
local cJ=gNetworkPlayers[entry.localIndex]
local b5={id=id,localIndex=entry.localIndex,name=cJ~=nil and OF.util.plain(cJ.name)or id}bN[id]=b5
list[#list+1]=b5
end
end
return list,bN
end
local function bh(a,b)for place=1,16 do
local x,y=a.places[place]or 0,b.places[place]or 0
if x~=y then return x>y end
end
return nil
end
local function bt()
local list={}if format=="ladder"then
for ct,id in ipairs(aa)do
local row=rows[id]if row~=nil then
list[#list+1]={id=id,called=row.called,value=math.floor((ct+1)/2),row=row}end
end
return list
end
for id,row in pairs(rows)do
local value=row.points
if format=="stays"then value=row.best end
if format=="stocks"then value=row.stocks end
if format=="show"then value=row.cut or G.SHOW_IN end
list[#list+1]={id=id,called=row.called,value=value,row=row}end
table.sort(list,function(a,b)if a.value~=b.value then return a.value>b.value end
if format=="show"then
local x,y=a.row.last or 99,b.row.last or 99
if x~=y then return x<y end
end
if format=="points"or format=="matchpoint"then
local cK=bh(a.row,b.row)if cK~=nil then return cK end
elseif format=="stays"then
if a.row.wins~=b.row.wins then return a.row.wins>b.row.wins end
if(a.id==U)~=(b.id==U)then return a.id==U end
elseif format=="stocks"then
local x,y=a.row.last or 99,b.row.last or 99
if x~=y then return x<y end
end
return a.id<b.id
end)return list
end
local function level(a,b)if a.value~=b.value then return false end
if format=="points"or format=="matchpoint"then
return bh(a.row,b.row)==nil
end
if format=="show"then return(a.row.last or 99)==(b.row.last or 99)end
if format=="stays"then
return a.row.wins==b.row.wins and a.id~=U and b.id~=U
end
if format=="stocks"then return(a.row.last or 99)==(b.row.last or 99)end
return false
end
local function ao()
local list=bt()
local cu=OF.util.pack_to_fit(list,function(entry,width)
local value=math.max(0,math.min(aI,math.floor(entry.value)))return OF.util.short_name(string.gsub(entry.called,ay,""),width)..OF.rules.to36(value,aj)end,bL,bM,ay)
OF.util.publish(G.BOARD_KEY,cu)end
local X={text=nil,head=nil,list=nil}G.boardCache=X
function G.board()
local list={}
local text=gGlobalSyncTable[G.BOARD_KEY]if type(text)~="string"or text==""then return list end
local b6=gGlobalSyncTable[G.KEY]if X.list~=nil and X.text==text and X.head==b6 then
return X.list
end
local t=fields()
local fmt=t.fmt
for piece in string.gmatch(text..ay,"([^"..ay.."]*)"..ay)do
if#piece>aj then
local name=string.sub(piece,1,#piece-aj)
local value=OF.rules.from36(string.sub(piece,-aj))or 0
local aY=tostring(value)if fmt=="ladder"then
aY=OF.lang.fill("arena @",tostring(value))elseif fmt=="stays"then
aY=OF.lang.fill("best run @",tostring(value))elseif fmt=="stocks"then
aY=value==0 and OF.lang.t("out")or OF.lang.fill("@ stocks",tostring(value))elseif fmt=="show"then
aY=value>=G.SHOW_IN and OF.lang.t("still in")or OF.lang.fill("cut in round @",tostring(value))elseif fmt=="matchpoint"then
if value>=G.match_target(t.curve,t.of)then
aY=OF.lang.fill("@ - match point",tostring(value))end
end
list[#list+1]={name=name,right=aY,value=value}end
end
X.text,X.head,X.list=text,b6,list
return list
end
local al=nil
local aH=15
function G.showing_board()
local bV=aO()if bV=="r"then
local s=OF.gamemodes.state()return s==OF.gamemodes.RESULTS or s==OF.gamemodes.OFF
end
if bV=="c"and al~=nil then
return clock_elapsed()-al<aH
end
return false
end
local function aw(mode)return mode~=nil and mode.teams~="always"end
G.LONG_SECONDS=300
function G.kind_turn(modes,aZ)if#modes==0 then return modes end
local a4=OF.stats
if not OF.util.asks(a4,"family_of")or a4.FAMILY_ORDER==nil then
return modes
end
local order=a4.FAMILY_ORDER
local bx=aZ~=nil and a4.family_of(aZ)or nil
local at=0
for index,family in ipairs(order)do
if family==bx then at=index end
end
local a5=modes
for step=1,#order do
local family=order[(at+step-1)%#order+1]
local list={}for _,mode in ipairs(modes)do
if a4.family_of(mode.key)==family then list[#list+1]=mode end
end
if#list>0 then a5=list;break end
end
local b7=aZ~=nil and OF.gamemodes.BY_KEY[aZ]or nil
if b7~=nil and(b7.defaultLimit or 0)>=G.LONG_SECONDS then
local short={}for _,mode in ipairs(a5)do
if(mode.defaultLimit or 0)<G.LONG_SECONDS then
short[#short+1]=mode
end
end
if#short>0 then a5=short end
end
return a5
end
local function a6()if not OF.util.is_host()then return false end
return O+1>=T
end
local function bO()
local list={}for _,key in ipairs(G.DECIDERS)do
local mode=OF.gamemodes.BY_KEY[key]if mode~=nil and aw(mode)and OF.gamemodes.can_start_here(mode)then
list[#list+1]=mode
end
end
return list
end
local function bz()if(aM=="decider"or format=="show")and a6()then
local list=bO()if#list>0 then
local mode=list[OF.rng.int("tournament",#list)]av=mode.key
local entry={mode=mode.key}if OF.util.asks(OF.playlist,"with_map")then OF.playlist.with_map(entry)end
return entry
end
end
if a2=="lined"and ak~=nil and#ak>0 then
for offset=1,#ak do
local at=(aW+offset-1)%#ak+1
local entry=ak[at]
local mode=OF.gamemodes.BY_KEY[entry.mode]if mode~=nil and OF.gamemodes.can_start_here(mode)then
aW=at
return{mode=entry.mode,arena=entry.arena,place=entry.place,mods=entry.mods}end
end
return nil
end
local aC,again={},nil
for _,mode in ipairs(OF.gamemodes.LIST)do
if aw(mode)and OF.gamemodes.can_start_here(mode)then
if mode.key~=av then aC[#aC+1]=mode else again=mode end
end
end
if#aC==0 and again~=nil then aC[1]=again end
if#aC==0 then return nil end
if a2=="kinds"then aC=G.kind_turn(aC,av)end
local mode=aC[OF.rng.int("tournament",#aC)]av=mode.key
local entry={mode=mode.key}if OF.util.asks(OF.playlist,"with_map")then OF.playlist.with_map(entry)end
return entry
end
local function aq()if#OF.rounds.queue>0 then return true end
local entry=bz()if entry==nil then return false end
return OF.rounds.queue_entry(entry)==true
end
local function ab(bW)if OF.util.asks(OF.gamemodes,"board_places")then
local ok,got=pcall(OF.gamemodes.board_places,bW)if ok and type(got)=="table"then return got end
end
local list={}for i=1,#bW do list[i]=i end
return list
end
G.places_of=ab
local function aP(bX,cm,places)places=places or ab(bX)for i,entry in ipairs(bX)do
local place=places[i]or i
local id=OF.util.player_id(entry.localIndex)if id~=nil then
local row=aB(id,entry.name)row.points=math.min(aI,row.points+OF.standings.points_for(place,aV)*cm)row.places[place]=(row.places[place]or 0)+1
if place==1 then row.wins=row.wins+1 end
end
end
end
local function bp(bA,places)places=places or ab(bA)
local first=bA[1]
local id=first~=nil and OF.util.player_id(first.localIndex)or nil
if id==nil then return end
if bA[2]~=nil and(places[2]or 2)==1 then return end
local row=aB(id,first.name)row.wins=row.wins+1
if U==id then
ag=ag+1
else
U,ag=id,1
end
if ag>row.best then row.best=ag end
end
local function b8(here,cv)
local kept={}for _,id in ipairs(aa)do
if cv[id]~=nil then kept[#kept+1]=id end
end
local bI={}for _,id in ipairs(kept)do bI[id]=true end
for _,bB in ipairs(here)do
if not bI[bB.id]then
kept[#kept+1]=bB.id
aB(bB.id,bB.name)end
end
aa=kept
end
function G.arena_order(a,up,bP,pu,pd,round)if pd<pu then return bP,up end
if pd==pu and OF.util.asks(OF.rng,"hash")then
local seed=OF.util.asks(OF.rng,"round_seed")and OF.rng.round_seed()or 0
if OF.rng.hash("tournament-ladder:"..tostring(a),seed+(tonumber(round)or 0))%2==1 then
return bP,up
end
end
return up,bP
end
local function bn(bY,places)if not OF.util.is_host()then return end
places=places or ab(bY)
local here,cw=present()b8(here,cw)
local a_={}for i,entry in ipairs(bY)do
local id=OF.util.player_id(entry.localIndex)if id~=nil and a_[id]==nil then a_[id]=places[i]or i end
end
local n=#aa
local full=math.floor(n/2)if full==0 then return end
local bb,a7={},{}for a=1,full do
local up,bC=aa[2*a-1],aa[2*a]
local cL,cM=a_[up]or 99,a_[bC]or 99
up,bC=G.arena_order(a,up,bC,cL,cM,O)bb[a],a7[a]=up,bC
local row=rows[up]if row~=nil and cM~=cL then row.wins=row.wins+1 end
end
local bu=(n%2==1)and aa[n]or nil
local arenas={}for a=1,full do arenas[a]={}end
table.insert(arenas[1],bb[1])for a=2,full do table.insert(arenas[a-1],bb[a])end
for a=1,full-1 do table.insert(arenas[a+1],1,a7[a])end
local aA=nil
if bu~=nil then
table.insert(arenas[full],bu)aA=a7[full]else
table.insert(arenas[full],a7[full])end
local aQ={}for a=1,full do
for _,id in ipairs(arenas[a])do aQ[#aQ+1]=id end
end
if aA~=nil then aQ[#aQ+1]=aA end
aa=aQ
end
local function aR()if not OF.util.is_host()then return false end
return O<=math.ceil(T/2)end
local function aS(bk,places)places=places or ab(bk)
local _,b9=present()if aR()then
for _,bQ in ipairs(present())do
if rows[bQ.id]==nil then aB(bQ.id,bQ.name).stocks=1 end
end
end
local half=math.max(1,math.ceil(#bk/2))if aR()then
for i,entry in ipairs(bk)do
local place=places[i]or i
local id=OF.util.player_id(entry.localIndex)if id~=nil and rows[id]~=nil then
local row=rows[id]
local cx=place==1 and 3 or place==2 and 2
or place<=half and 1 or 0
row.stocks=math.min(aI,row.stocks+cx)row.last=place
end
end
return
end
local bl,bd={},{}for id,row in pairs(rows)do
if row.stocks>0 and b9[id]~=nil then bl[#bl+1]=id end
end
local bR,counted,aT=0,0,nil
for i,entry in ipairs(bk)do
local id=OF.util.player_id(entry.localIndex)if id~=nil and rows[id]~=nil and rows[id].stocks>0 and bd[id]==nil then
counted=counted+1
local place=places[i]or i
if aT==nil or place~=aT then bR=counted end
aT=place
bd[id]=bR
rows[id].last=bR
end
end
local top=math.max(1,math.floor(#bl/2))for _,id in ipairs(bl)do
local p=bd[id]if p==nil or p>top then rows[id].stocks=rows[id].stocks-1 end
end
for id,row in pairs(rows)do
if row.stocks>0 and b9[id]==nil then row.stocks=row.stocks-1 end
end
end
G.score_stocks=aS
local function a3(bD,places)places=places or ab(bD)
local target=G.match_target(aV,T)for i,entry in ipairs(bD)do
if(places[i]or i)~=1 then break end
local id=OF.util.player_id(entry.localIndex)if id~=nil and rows[id]~=nil and rows[id].points>=target then
if J==nil then
J=id
elseif J~=id then
ah[#ah+1]=id
end
end
end
aP(bD,1,places)end
local function bE(bZ,places)if not OF.util.is_host()then return end
places=places or ab(bZ)
local _,cy=present()
local order,bS,a0={},{},{}for i,entry in ipairs(bZ)do
local id=OF.util.player_id(entry.localIndex)if id~=nil and rows[id]~=nil and rows[id].cut==nil
and cy[id]~=nil and not bS[id]then
bS[id]=true
order[#order+1]=id
a0[id]=places[i]or i
end
end
local missing={}for id,row in pairs(rows)do
if row.cut==nil and not bS[id]then missing[#missing+1]=id end
end
local b_=#order+#missing
local left=math.max(1,T-O+1)
local cut=math.max(1,math.ceil((b_-1)/left))if b_<=1 then cut=0 end
for place,id in ipairs(order)do rows[id].last=a0[id]or place end
if cut>0 and#missing>0 and#order>0 then
for _,id in ipairs(missing)do rows[id].cut=O end
cut=math.max(0,cut-#missing)end
for place=#order,2,-1 do
if cut<=0 then break end
rows[order[place]].cut=O
cut=cut-1
end
local bo={}for _,id in ipairs(order)do
if rows[id].cut==nil then bo[a0[id]or 0]=true end
end
for _,id in ipairs(order)do
if rows[id].cut==O and bo[a0[id]or-1]then rows[id].cut=nil end
end
end
local function bJ()
local n=0
for _,row in pairs(rows)do
if row.cut==nil then n=n+1 end
end
return n
end
local function bq()
local _,cz=present()
local n=0
for id,row in pairs(rows)do
if row.stocks>0 and cz[id]~=nil then n=n+1 end
end
return n
end
local function bi()if format=="stays"then return ag>=G.STREAK end
if format=="stocks"and not aR()then return bq()<=1 end
if format=="matchpoint"then return J~=nil end
if format=="show"then return bJ()<=1 end
return false
end
function G.record()if not OF.util.is_host()then return false end
if not running or ad or aX then return false end
if not OF.util.asks(OF.gamemodes,"finishing_order")then return false end
local aD=OF.gamemodes.finishing_order()O=O+1
local places=ab(aD)if format=="points"then
aP(aD,O>=T and 2 or 1,places)elseif format=="stays"then
bp(aD,places)elseif format=="ladder"then
bn(aD,places)elseif format=="matchpoint"then
a3(aD,places)elseif format=="show"then
bE(aD,places)else
aS(aD,places)end
ao()if O>=T or bi()then
ad=true
N("r","")return true
end
N("r",format=="stays"and U~=nil
and rows[U]~=nil and OF.util.plain(rows[U].called)or"")aq()G.checkpoint()return true
end
local function bj()
local _,bf=present()if format=="matchpoint"and J~=nil and bf[J]~=nil then
local out={bf[J]}for _,id in ipairs(ah)do
if bf[id]~=nil then out[#out+1]=bf[id]end
end
return out
end
local list={}for _,entry in ipairs(bt())do
if bf[entry.id]~=nil then list[#list+1]=entry end
end
if#list==0 then return{}end
local out={list[1]}for at=2,#list do
if format~="ladder"and level(list[1],list[at])then
out[#out+1]=list[at]else
break
end
end
for index,entry in ipairs(out)do out[index]=bf[entry.id]end
return out
end
local function crown()ad=false
running=false
G.forget_checkpoint()
local b0=bj()
local bg,names={},{}for _,ca in ipairs(b0)do
local cN=gNetworkPlayers[ca.localIndex]if cN~=nil then bg[#bg+1]=tostring(cN.globalIndex)end
names[#names+1]=ca.name
end
N("c",table.concat(bg," "))if OF.util.asks(OF.rounds,"hand_back")then OF.rounds.hand_back()end
local cn=OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()if not cn and OF.rounds.is_running()then
local b1,why=OF.rounds.stop(true)if not b1 then
OF.chatlog.add_system("the queue stayed on after the tournament: "..tostring(why))end
end
if#names==0 then
ax("The tournament is over - nobody is left to crown","warn",8)else
OF.chatlog.add_system("tournament won by "..table.concat(names," & "))end
if OF.util.asks(OF.music,"fanfare")then OF.music.fanfare("finish")end
return true
end
function G.forget_crown_seen()R,al=nil,nil
end
local function a8()if R~=nil and aO()~="c"then return end
local t=fields()if R==nil then
if type(gGlobalSyncTable[G.KEY])~="string"and not OF.util.is_host()then return end
R=t.stamp
return
end
if t.state~="c"then return end
if R==t.stamp then return end
R=t.stamp
al=clock_elapsed()
local mine=gNetworkPlayers[0]~=nil and tostring(gNetworkPlayers[0].globalIndex)for piece in string.gmatch(t.extra,"%d+")do
local a9=OF.util.local_from_global(tonumber(piece))if a9~=nil and OF.util.asks(OF.celebrate,"star_over")then
OF.celebrate.star_over(a9)end
if piece==mine and OF.util.asks(OF.celebrate,"win")then
OF.celebrate.win()end
end
end
local function ap()
local cb={}for _,entry in ipairs(OF.rounds.queue or{})do
local mode=OF.gamemodes.BY_KEY[entry.mode]if entry.mode~=OF.rounds.SURPRISE and aw(mode)then
cb[#cb+1]={mode=entry.mode,arena=entry.arena,place=entry.place,mods=entry.mods}end
end
return cb
end
function G.start(aE)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local cc=OF.perms.lock_says("x.tournament")if cc~=nil then return false,cc end
if not OF.util.is_host()then return OF.net.host_does("tourstart")end
if running then return false,"A tournament is already running."end
if OF.rounds.is_lent()then return false,"The queue is playing somebody else's plan."end
local here=present()if#here<G.MIN_PLAYERS then
return false,"A tournament needs at least two players."end
ak=nil
if aU=="lined"then
ak=ap()if#ak==0 then
return false,"Line some modes up first, or pick every mode."end
end
if OF.util.asks(OF.stats,"make_room_for_tournament")then
OF.stats.make_room_for_tournament()end
if OF.util.asks(OF.util,"tidy_before_tournament")then
OF.util.tidy_before_tournament()end
running,ad=true,false
aM=aL
J,ah=nil,{}aX=OF.gamemodes.state()~=OF.gamemodes.OFF
O,T=0,aK
format,aV,a2=aJ,a1,aU
aW,av,P=0,nil,nil
rows,aa,U,ag={},{},nil,0
for _,cd in ipairs(here)do
local row=aB(cd.id,cd.name)if format=="stocks"then row.stocks=1 end
end
if format=="ladder"then
local az={}for _,cA in ipairs(here)do az[#az+1]=cA.id end
for i=#az,2,-1 do
local j=OF.rng.int("tournament",i)az[i],az[j]=az[j],az[i]end
aa=az
end
OF.rounds.take_over({})if not aq()then
OF.rounds.hand_back()running=false
return false,"Nothing here can be played right now."end
ao()N("r","")
local ok,why=true,nil
if not OF.rounds.is_running()then ok,why=OF.rounds.start()end
if not ok then
OF.rounds.hand_back()running=false
N("-","")return false,why
end
ax("A tournament begins: @","good",8,
OF.lang.fill("@ rounds, @",tostring(T),
OF.lang.t(G.FORMAT_NAMES[format])))if aE~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aE,OF.lang.t("started a tournament"))end
OF.actionlog.by_hand(OF.util.presser(aE),OF.lang.t("started a tournament"))return true
end
G.CKPT_KEY="ofTourCkpt"G.CKPT_ROWS_KEY="ofTourCkptRows"G.CHECKPOINT_HOURS=2
local function ai(text)return OF.util.storage_text((string.gsub(tostring(text or""),"[|;,%c]","_")))end
local function am(word)return OF.util.storage_text_read(word)end
function G.checkpoint()if not OF.util.is_host()then return false end
if not running then return false end
local now=OF.util.asks(OF.jail,"now")and OF.jail.now()or 0
local cB=string.format("1|%s|%s|%s|%s|%.0f|%.0f|%s|%.0f|%s|%.0f|%s",format,ai(aV),a2,aM,O,T,ai(U or""),ag,ai(J or""),now,table.concat((function()
local out={}for i,id in ipairs(aa)do out[i]=ai(id)end
return out
end)(),","))
local list={}for id,row in pairs(rows)do
list[#list+1]=string.format("%s,%s,%.0f,%.0f,%.0f,%.0f,%s,%s,%.0f",ai(id),ai(row.called),row.points or 0,row.wins or 0,row.best or 0,row.stocks or 0,G.cut_word(row.cut),G.places_word(row.places),math.floor(tonumber(row.last)or 0))end
table.sort(list)
OF.util.store_soon(G.CKPT_KEY,string.sub(cB,1,OF.util.STORE_MAX))
OF.util.store_soon(G.CKPT_ROWS_KEY,
OF.util.pack_rows(list,";",OF.util.STORE_MAX))return true
end
function G.cut_word(cut)
local n=math.floor(tonumber(cut)or 0)return string.format("%.0f",n>0 and n or 0)end
function G.cut_read(word)
local n=math.floor(tonumber(word)or 0)return n>0 and n or nil
end
function G.places_word(places)
local top=0
for place in pairs(places or{})do
if type(place)=="number"and place>top and place<=16 then top=place end
end
local digits,out="0123456789abcdefghijklmnopqrstuvwxyz",{}for place=1,top do
local n=math.min(35,math.max(0,math.floor(places[place]or 0)))+1
out[place]=string.sub(digits,n,n)end
return#out>0 and table.concat(out)or"0"end
function G.places_read(word)
local places={}for place=1,math.min(16,#(word or""))do
local n=tonumber(string.sub(word,place,place),36)or 0
if n>0 then places[place]=n end
end
return places
end
function G.forget_checkpoint()if not OF.util.is_host()then return false end
OF.util.store_soon(G.CKPT_KEY,"")
OF.util.store_soon(G.CKPT_ROWS_KEY,"")return true
end
function G.saved()
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(G.CKPT_KEY)or nil
if type(text)~="string"or text==""then return nil end
local v,fmt,cO,cU,cP,rn,ro,ce,cQ,mw,at,cR=string.match(text,"^(%d+)|(%a+)|([^|]*)|(%a+)|(%a+)|(%d+)|(%d+)|([^|]*)|(%d+)|([^|]*)|(%d+)|([^|]*)$")if v~="1"or G.FORMAT_NAMES[fmt]==nil then return nil end
local now=OF.util.asks(OF.jail,"now")and OF.jail.now()or 0
at=tonumber(at)or 0
if now>0 and at>0 and now-at>G.CHECKPOINT_HOURS*3600 then return nil end
local out={format=fmt,curve=cO,pool=cU,finale=cP,round=tonumber(rn)or 0,of=tonumber(ro)or 0,holder=ce~=""and am(ce)or nil,streak=tonumber(cQ)or 0,matchWinner=mw~=""and am(mw)or nil,at=at,ladder={},rows={}}for id in string.gmatch(cR,"[^,]+")do out.ladder[#out.ladder+1]=am(id)end
local cf=OF.util.stored(G.CKPT_ROWS_KEY)or""for one in string.gmatch(cf,"[^;]+")do
local id,called,cS,cC,best,cg,cut,rest=string.match(one,"^([^,]*),([^,]*),(%d+),(%d+),(%d+),(%d+),(%d+)(.*)$")
local bF,bT=string.match(rest or"","^,(%w+),(%d+)$")if id~=nil and id~=""then
local ch=math.floor(tonumber(bT)or 0)out.rows[am(id)]={called=am(called),points=tonumber(cS)or 0,places=G.places_read(bF),wins=tonumber(cC)or 0,best=tonumber(best)or 0,stocks=tonumber(cg)or 0,last=ch>0 and ch or nil,cut=G.cut_read(cut)}end
end
if out.of<=0 or out.round>=out.of then return nil end
return out
end
function G.lose_memory()if not OF.util.is_host()then return false end
running,ad,O,T=false,false,0,0
rows,aa,U,ag,J,ah={},{},nil,0,nil,{}return true
end
function G.resume(bG)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local ci=OF.perms.lock_says("x.tournament")if ci~=nil then return false,ci end
if not OF.util.is_host()then return false,"Only the host can resume a tournament."end
if running then return false,"A tournament is already running."end
if OF.rounds.is_lent()then return false,"The queue is playing somebody else's plan."end
local saved=G.saved()if saved==nil then return false,"There is no tournament to resume."end
if#present()<G.MIN_PLAYERS then
return false,"A tournament needs at least two players."end
if saved.pool=="lined"and#ap()==0 then
return false,"Line some modes up first, then resume."end
running,ad=true,false
format,aV,a2,aM=saved.format,saved.curve,saved.pool,saved.finale
O,T=saved.round,saved.of
U,ag,J,ah=saved.holder,saved.streak,saved.matchWinner,{}rows,aa=saved.rows,saved.ladder
ak=nil
if a2=="lined"then ak=ap()end
aW,av,P=0,nil,nil
aX=OF.gamemodes.state()~=OF.gamemodes.OFF
OF.rounds.take_over({})if not aq()then
OF.rounds.hand_back()running=false
return false,"Nothing here can be played right now."end
ao()N("r","")
local ok,why=true,nil
if not OF.rounds.is_running()then ok,why=OF.rounds.start()end
if not ok then
OF.rounds.hand_back()running=false
N("-","")return false,why
end
ax("The tournament carries on from round @","good",8,tostring(O+1))
OF.actionlog.by_hand(OF.util.presser(bG),OF.lang.t("resumed a tournament"))return true
end
function G.stop(aF)if not OF.perms.can("end_round")then
return false,"Your rank cannot do that.","end_round"end
if not OF.util.is_host()then return OF.net.host_does("tourend")end
if not running then return false,"No tournament is running."end
G.put(false)ax("The tournament was called off","warn",6)if aF~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aF,OF.lang.t("called the tournament off"))end
OF.actionlog.by_hand(OF.util.presser(aF),
OF.lang.t("called the tournament off"))return true
end
function G.put(on)if not OF.util.is_host()then return false end
if on==true or not running then return false end
running,ad=false,false
G.forget_checkpoint()N("-","")
OF.util.publish(G.BOARD_KEY,"")if OF.rounds.is_lent()then OF.rounds.hand_back()end
local co=OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()if not co and OF.rounds.is_running()then
local b2,why=OF.rounds.stop(true)if not b2 then
OF.chatlog.add_system("the queue stayed on after the tournament: "..tostring(why))end
end
return true
end
function G.set_option(which,value)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local list=which=="format"and G.FORMATS
or which=="rounds"and G.ROUNDS
or which=="pool"and G.POOLS
or which=="finale"and G.FINALES or nil
if which=="curve"then
list={}for _,c in ipairs(OF.standings.CURVES)do list[#list+1]=c.key end
end
if list==nil then return false,"No such setting."end
local at=nil
for index,cD in ipairs(list)do
if cD==value then at=index end
end
if at==nil then return false,"No such setting."end
if not OF.util.is_host()then
local code=which=="format"and 1 or which=="rounds"and 2
or which=="curve"and 3 or which=="pool"and 4
or 5
return OF.net.host_does("tourset",code,at)end
if running then return false,"Not while a tournament is running."end
if which=="format"then aJ=value
elseif which=="rounds"then aK=value
elseif which=="curve"then a1=value
elseif which=="finale"then aL=value
else aU=value end
N("-","")
OF.util.publish(G.BOARD_KEY,"")return true
end
function G.cycle(which)
local t=fields()
local list=which=="format"and G.FORMATS
or which=="rounds"and G.ROUNDS
or which=="pool"and G.POOLS
or which=="finale"and G.FINALES or{}
local now=which=="format"and t.fmt or which=="rounds"and t.of
or which=="pool"and t.pool or which=="finale"and t.finale
or t.curve
if which=="curve"then
for _,c in ipairs(OF.standings.CURVES)do list[#list+1]=c.key end
end
local at=1
for index,cE in ipairs(list)do
if cE==now then at=index end
end
return G.set_option(which,list[at%#list+1])end
function G.rows(panel)
local out={}
local t=G.state()out[#out+1]=panel.with_help(panel.header_row(OF.lang.t("Tournament")),"several rounds, one table across them, and a champion at the end")if t.state=="r"then
out[#out+1]=panel.label_row(OF.lang.fill("Round @ of @",tostring(math.min(t.round+1,t.of)),tostring(t.of)))out[#out+1]=panel.gated_confirm_row("end_round","endtourney",
OF.lang.t("Call the tournament off"),255,140,90,
function()OF.util.report(G.stop(0))end)return out
end
local saved=OF.util.is_host()and G.saved()or nil
if saved~=nil then
out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Resume the tournament"),140,255,160,
function()if OF.util.report(G.resume(0))then panel.close()end
end),"carries on the tournament this game was running when it closed, table and all"),
OF.lang.fill("@ of @",tostring(saved.round+1),tostring(saved.of)))end
out[#out+1]=panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Start the tournament"),140,255,160,
function()if OF.util.report(G.start(0))then panel.close()end
end),"the lobby plays the rounds one after another, the table between them")out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Format"),255,255,255,
function()OF.util.report(G.cycle("format"))end),G.FORMAT_HELP[t.fmt]),
OF.lang.t(G.FORMAT_NAMES[t.fmt]))out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Rounds"),255,255,255,
function()OF.util.report(G.cycle("rounds"))end),"how many the tournament plays, unless it is decided sooner"),tostring(t.of))if t.fmt=="points"or t.fmt=="matchpoint"then
out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Points"),255,255,255,
function()OF.util.report(G.cycle("curve"))end),"what each place is worth, from a win-heavy table to an even one"),
OF.lang.t(OF.standings.curve_name(t.curve)))end
out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Modes played"),255,255,255,
function()OF.util.report(G.cycle("pool"))end),"which modes the rounds are drawn from, and in what order"),
OF.lang.t(G.POOL_NAMES[t.pool]))if t.fmt~="show"then
out[#out+1]=panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Last round"),255,255,255,
function()OF.util.report(G.cycle("finale"))end),"whether the last round is one that names a single winner"),
OF.lang.t(G.FINALE_NAMES[t.finale]))end
return out
end
local function br()if not OF.util.is_host()then return end
if not running then return end
if OF.gamemodes.state()~=OF.gamemodes.OFF then
P=nil
return
end
aX=false
if ad then
crown()return
end
if#OF.rounds.queue==0 then aq()end
if OF.rounds.is_running()then
P=nil
return
end
local now=clock_elapsed()if P==nil then P=now end
if now-P<G.RETRY_SECONDS then return end
P=now
if#OF.gamemodes.participants()<G.MIN_PLAYERS then return end
if#OF.rounds.queue==0 then return end
local ok,why=OF.rounds.start()if not ok then OF.chatlog.add_system("tournament round not started: "..tostring(why))end
end
local ba=false
local function register()if ba then return end
if not OF.util.asks(OF.net,"register_action")then return end
ba=true
OF.net.register_action("tourstart","speedrun",function(cp)return G.start(cp)end)
OF.net.register_action("tourend","end_round",function(cq)return G.stop(cq)end)
OF.net.register_action("tourset","speedrun",function(_,code,at)
local which=code==1 and"format"or code==2 and"rounds"or code==3 and"curve"or code==4 and"pool"or code==5 and"finale"or nil
local list=code==1 and G.FORMATS
or code==2 and G.ROUNDS or code==4 and G.POOLS
or code==5 and G.FINALES
if code==3 then
list={}for _,c in ipairs(OF.standings.CURVES)do list[#list+1]=c.key end
end
local value=list~=nil and list[tonumber(at)or 0]or nil
if value==nil then return false,"No such setting."end
return G.set_option(which,value)end)end
hook_event(HOOK_UPDATE,function()register()a8()br()end)
local cF=0.03
local cG=0.24
function G.final_line()
local t=fields()if t.state~="c"then return""end
local names={}for piece in string.gmatch(t.extra or"","%d+")do
local li=OF.util.local_from_global(tonumber(piece))
local np=li~=nil and gNetworkPlayers[li]or nil
if np~=nil and np.name~=nil and np.name~=""then
names[#names+1]=OF.util.display_name(np.name,20)end
end
if#names==0 then return""end
return OF.lang.fill("@ won.",table.concat(names," & "))end
local ae={stamp=nil,kicker="",title=""}
function G.draw_cut(list)
local E=OF.edgeend
local t=fields()
local stamp=t.state..t.fmt..t.round.."/"..t.of
if ae.stamp~=stamp then
ae.stamp=stamp
ae.kicker=E.UP("Tournament").." - "..E.UP(G.FORMAT_NAMES[t.fmt]or t.fmt)ae.title=t.state=="c"and E.UP("Final table")or(E.UP("Round").." "..t.round.." / "..t.of)end
local cT=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local mine=cT~=nil and cT.name or nil
if OF.gamemodes.state()~=OF.gamemodes.RESULTS then
return E.tournament_table(list,ae.kicker,ae.title,G.final_line(),mine)end
return E.tournament(list,ae.kicker,ae.title,G.final_line(),mine)end
local function cj()if not OF.util.asks(OF.gamemodes,"state")then return end
if not G.showing_board()then return end
if OF.util.menu_has_screen()then return end
local list=G.board()if#list==0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)G.draw_cut(list)return
end
hook_event(HOOK_ON_HUD_RENDER,cj,{group="VOTE"})
function G.ready()return true
end
