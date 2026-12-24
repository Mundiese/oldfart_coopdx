OF=OF or{}
OF.tabletop=OF.tabletop or{}
local TP=OF.tabletop
local floor,aK,min,ba,br,pi,cb=math.floor,math.max,math.min,math.sin,math.cos,math.pi,math.abs
local K={}
TP.K=K
K.KEY="tabletop"
K.ROLE="player"
K.TOUR="ofM_TtTour"
K.BOARD="ofM_TtBoard"
K.FIRST=9
K.TABLES=8
K.STANDIN=100
K.MOST=16
K.RING_LEAST=760
K.RING_GAP=330
K.SETTLE=60
K.SHOW=240
K.LAST_SHOW=150
K.BYE_WIN=0
K.PRACTICE_IN=K.STANDIN+60
K.ROUNDS={three=3,one=1,five=5}
K.RULES={classic=1,quick=2,variant=3}
K.TONE={board={168,206,232},card={236,186,196},dice={246,222,160},mode={120,104,150}}
local J={
{key="fourrow",name="Four in a Row",
help="drop discs into the frame - four in a line, across, up or slanted, wins",
card={art="of_tt_thumb_fourrow",tone=K.TONE.board,tags="2 players - board"}},
{key="holdem",name="Star Hold'em",
help="two hole cards, five on the felt - the best hand of five takes the pot",
card={art="of_tt_thumb_holdem",tone=K.TONE.card,tags="2-6 players - cards"}},
{key="maumau",name="Mau-Mau",
help="match the suit or the rank - the first with no cards left wins",
card={art="of_tt_thumb_maumau",tone=K.TONE.card,tags="2-6 players - cards"}},
{key="bluff",name="Bluff Call",
help="lay cards face down and say what they are - or call the one before you",
card={art="of_tt_thumb_bluff",tone=K.TONE.card,tags="2-6 players - cards"}},
{key="crookedhand",name="Crooked Hand",mode="crookedhand",
help="opens the Crooked Hand mode as it is - its own dark table and settings",
card={art="of_tt_thumb_crookedhand",tone=K.TONE.mode,tags="2-16 players - its own mode"}},
}
TP.GAME_CHOICES=J
function TP.take_games(bg)
if type(bg)~="table"or type(bg.games_for)~="function"then return 0 end
local have,added={},0
for _,c in ipairs(J)do have[c.key]=true end
for _,T in ipairs(bg.games_for("mode"))do
if not have[T.key]and T.venues~=nil and T.venues.mode==true then
local bh,bs=T.seats[1]or 2,T.seats[2]or T.seats[1]or 2
local who=bh==bs and(bh.." players")or(bh.."-"..bs.." players")
table.insert(J,#J,{key=T.key,name=T.name,
help=T.blurb or"a table game",card={art="of_tt_thumb_"..(T.thumb or T.key),
tone=K.TONE[T.family or"board"]or K.TONE.board,tags=who.." - "..(T.family or"board")}})
have[T.key]=true
added=added+1
end
end
return added
end
function TP.split(n,lo,hi,most)
lo,hi,most=aK(1,lo or 2),aK(lo or 2,hi or 2),most or K.TABLES
if n<lo then return{},n end
local count=min(most,floor((n+hi-1)/hi))
while count>0 and floor(n/count)<lo do count=count-1 end
if count==0 then return{},n end
local ap=min(n,count*hi)
local sizes={}
local base,a4=floor(ap/count),ap%count
for k=1,count do sizes[k]=base+(k<=a4 and 1 or 0)end
return sizes,n-ap
end
function TP.ko_rounds(n,bU,bV)
local r=0
while r<8 do
r=r+1
local sizes,out=TP.split(n,bU,bV,K.TABLES)
if#sizes<=1 and out==0 then break end
local aO=#sizes+out
if aO>=n or aO<1 then break end
n=aO
end
return r
end
function TP.pick_byes(roster,aP,count,bt)
if count<=0 then return{}end
local list={}
for k,g in ipairs(roster)do list[k]={g=g,r=bt:int(1,1000000)}end
table.sort(list,function(a,b)
local ea,eb=aP[a.g]or{},aP[b.g]or{}
if(ea.byes or 0)~=(eb.byes or 0)then return(ea.byes or 0)<(eb.byes or 0)end
if(ea.p or 0)~=(eb.p or 0)then return(ea.p or 0)<(eb.p or 0)end
return a.r<b.r
end)
local out={}
for k=1,min(count,#list)do out[k]=list[k].g end
return out
end
function TP.swiss(players,aI,bu)
local list={}
for k,g in ipairs(players)do list[k]={g=g,r=bu:int(1,1000000)}end
table.sort(list,function(a,b)
local pa,pb=(aI[a.g]or{}).p or 0,(aI[b.g]or{}).p or 0
if pa~=pb then return pa>pb end
return a.r<b.r
end)
local order={}
for k,e in ipairs(list)do order[k]=e.g end
local function bw(a,b)
local e=aI[a]
return e~=nil and e.opp~=nil and(e.opp[b]or 0)>0
end
local used,X,steps={},{},0
local function search(allow)
local first=nil
for k=1,#order do if not used[k]then first=k break end end
if first==nil then return true end
steps=steps+1
if steps>20000 then return false end
used[first]=true
for k=first+1,#order do
if not used[k]and(allow or not bw(order[first],order[k]))then
used[k]=true
X[#X+1]={order[first],order[k]}
if search(allow)then return true end
X[#X]=nil
used[k]=false
end
end
used[first]=false
return false
end
if not search(false)then
used,X,steps={},{},0
search(true)
end
return X
end
function TP.plan(roster,aQ,bx,bz,round,aE)
local sizes,out=TP.split(#roster,bx,bz,K.TABLES)
local aR=TP.pick_byes(roster,aQ,out,aE)
local P,aL={},{}
for _,g in ipairs(aR)do aL[g]=true end
for _,g in ipairs(roster)do if not aL[g]then P[#P+1]=g end end
local R={}
if bz==2 and bx==2 then
if round<=1 then
aE:shuffle(P)
for k=1,#P,2 do R[#R+1]={P[k],P[k+1]}end
else
for _,pr in ipairs(TP.swiss(P,aQ,aE))do R[#R+1]={pr[1],pr[2]}end
end
else
aE:shuffle(P)
local at=1
for k,size in ipairs(sizes)do
R[k]={}
for _=1,size do
R[k][#R[k]+1]=P[at]
at=at+1
end
end
end
for _,row in ipairs(R)do aE:shuffle(row)end
return R,aR
end
function TP.standings(aS)
local rows={}
for g,e in pairs(aS)do
local b=0
for o,a5 in pairs(e.opp or{})do b=b+((aS[o]or{}).p or 0)*a5 end
rows[#rows+1]={g=g,p=e.p or 0,b=b,w=e.w or 0,byes=e.byes or 0,gone=e.gone==true}
end
table.sort(rows,function(a,c)
if a.gone~=c.gone then return not a.gone end
if a.p~=c.p then return a.p>c.p end
if a.b~=c.b then return a.b>c.b end
return a.g<c.g
end)
for k,r in ipairs(rows)do
local aq=rows[k-1]
r.place=(aq~=nil and aq.p==r.p and aq.b==r.b and aq.gone==r.gone)and aq.place or k
end
return rows
end
local reads={tourText=nil,tour=nil,boardText=nil,board=nil}
local function ay(text,bA)
local out={}
if type(text)~="string"or text==""then return out end
for w in string.gmatch(text,"[^"..(bA or",").."]+")do out[#out+1]=w end
return out
end
function TP.tour()
local text=gGlobalSyncTable[K.TOUR]
if text==reads.tourText then return reads.tour end
reads.tourText=text
reads.tour=nil
if type(text)~="string"then return nil end
local f={}
for w in string.gmatch(text..";","([^;]*);")do f[#f+1]=w end
if#f<9 then return nil end
local t={serial=tonumber(f[1])or 0,stage=f[2],round=tonumber(f[3])or 0,rounds=tonumber(f[4])or 1,
game=f[5],rs=tonumber(f[6])or 1,sizes={},byes={},isBye={},layout=tonumber(f[9])or 0,
ko=f[10]=="1"}
for k,w in ipairs(ay(f[7]))do t.sizes[k]=tonumber(w)or 2 end
for k,w in ipairs(ay(f[8]))do
t.byes[k]=tonumber(w)
if t.byes[k]~=nil then t.isBye[t.byes[k]]=true end
end
reads.tour=t
return t
end
function TP.board()
local text=gGlobalSyncTable[K.BOARD]
if text==reads.boardText and reads.board~=nil then return reads.board end
reads.boardText=text
local rows,by={},{}
for _,w in ipairs(ay(text))do
local g,p,place,wi,y,eo=string.match(w,"^(%d+)%.(%-?%d+)%.(%d+)%.(%d+)%.(%d+)%.?(%d*)$")
if g~=nil then
local r={g=tonumber(g),p=tonumber(p),place=tonumber(place),w=tonumber(wi),byes=tonumber(y),out=eo=="1"}
r.gone=r.place==0
rows[#rows+1]=r
by[r.g]=r
end
end
reads.board={rows=rows,by=by}
return reads.board
end
local function TT()return OF.ttcore end
local function aT(x,z)return floor(math.atan(x,z)*0x8000/pi)%0x10000 end
local function middle()
local bW=TT()
local y=(bW~=nil and bW.level_floor~=nil)and bW.level_floor(0,20000,0)
or OF.util.optional("find_floor_height",nil,0,20000,0)
if type(y)~="number"or y<-20000 then y=0 end
return 0,y,0
end
function TP.table_spot(k)
local t=TP.tour()
if t==nil or t.sizes[k]==nil then return nil end
local count=#t.sizes
local cx,cy,cz=middle()
if count<=1 then return{x=cx,y=cy,z=cz,yaw=0,seats=t.sizes[k]}end
local r=aK(K.RING_LEAST,K.RING_GAP/ba(pi/count))
local a=pi/4+(k-1)*2*pi/count
local x,z=cx+ba(a)*r,cz+br(a)*r
local yaw=floor(((a+pi)%(2*pi))*0x8000/pi)%0x10000
return{x=x,y=cy,z=z,yaw=yaw,seats=t.sizes[k]}
end
function TP.place_key()
local bB=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local t=TP.tour()
return tostring(bB~=nil and bB.currLevelNum or 0)..":"..tostring(t~=nil and t.layout or 0)
end
function TP.inside(bX)
local bC=OF.gamemodes
if bC==nil or type(bC.current)~="function"or bC.current()~=TP.mode then return false end
if bC.state()==bC.OFF then return false end
local bD=gNetworkPlayers[bX or 0]
return bD~=nil and bD.connected==true
end
function TP.venue_row()
local rows={}
for k=1,K.TABLES do rows[k]={x=0,y=0,z=0,seats=2}end
return{group="MODE",first=K.FIRST,tables=rows,hold=0,awayStand=0,managed=true,
level=TP.place_key,table=TP.table_spot,here=TP.inside,
on_result=function(bY,aU,bi)TP.host_result(bY,aU,bi)end,
hud=function(n,t,i,bZ,b_,b0)TP.seat_hud(n,t,i,bZ,b_,b0)end}
end
local H={stage=nil,book={},standins={},serial=0,layout=0,round=0,rounds=3,
game=nil,rs=1,dealt={},done={},byes={},at=0,verdict=nil,
ko=true,alive=nil,nextAlive={},champs=nil,out={}}
TP.H=H
TP.fillTo=nil
TP.roundsOverride=nil
local function ab()return OF.util.optional("get_global_timer",0)or 0 end
local function ad(g)
if g==nil then return"?"end
if g>=K.STANDIN then return OF.lang.fill("Stand-in @",tostring(g-K.STANDIN))end
local li=OF.util.local_from_global(g)
local bE=li~=nil and gNetworkPlayers[li]or nil
return bE~=nil and bE.name or"?"
end
TP.name_of=ad
local function entry(g)
local e=H.book[g]
if e==nil then
e={p=0,w=0,byes=0,games=0,opp={}}
H.book[g]=e
end
return e
end
local function O()
H.serial=(H.serial%9999)+1
local sizes,aV={},{}
for k,row in ipairs(H.dealt)do sizes[k]=tostring(#row)end
for _,row in ipairs(H.practice or{})do sizes[#sizes+1]=tostring(#row)end
for k,g in ipairs(H.byes)do aV[k]=tostring(g)end
OF.util.publish(K.TOUR,table.concat({tostring(H.serial),H.stage or"W",tostring(H.round),tostring(H.rounds),
H.game or"-",tostring(H.rs),table.concat(sizes,","),table.concat(aV,","),tostring(H.layout),
H.ko and"1"or"0"},";"))
end
local function N()
local out={}
for _,r in ipairs(TP.standings(H.book))do
if#out>=K.MOST then break end
out[#out+1]=string.format("%.0f.%.0f.%.0f.%.0f.%.0f.%.0f",r.g,r.p,r.gone and 0 or r.place,r.w,r.byes,
H.out[r.g]and 1 or 0)
end
OF.util.publish(K.BOARD,table.concat(out,","))
end
function TP.game_def()
local b1=TT()
if b1==nil then return nil end
local bb=b1.GAMES[H.game or""]
if bb~=nil then return bb end
local list=b1.games_for("mode")
return list[1]
end
local function pick(aF)
local bT=OF.gamemodes
local v=OF.util.asks(bT,"option_now")and bT.option_now(aF)or nil
if v==nil and OF.util.asks(bT,"option_showing")then v=bT.option_showing(K.KEY,aF)end
return v
end
local function roster()
local out={}
for _,e in ipairs(OF.gamemodes.with_role(K.ROLE))do
local g=e.np~=nil and e.np.globalIndex or nil
if g~=nil and g>=0 and not(H.book[g]~=nil and H.book[g].gone)then out[#out+1]=g end
end
table.sort(out)
while#out>K.MOST do table.remove(out)end
for _,g in ipairs(H.standins)do
if#out<K.MOST then out[#out+1]=g end
end
return out
end
local function aW(bF)
local real=#OF.gamemodes.with_role(K.ROLE)
local want=aK(bF.seats[1]or 2,TP.fillTo or 0)
local n=#H.standins
while real+#H.standins<min(K.MOST,want)do
n=n+1
H.standins[#H.standins+1]=K.STANDIN+n
end
end
function TP.host_deal(r)
local bd=TT()
local al=TP.game_def()
if bd==nil or al==nil then
H.verdict={"No table game is ready for Table Top."}
return false
end
H.game=al.key
if not(H.ko and r>1)then aW(al)end
local list=roster()
if H.ko and r>1 and H.alive~=nil then
local keep={}
for _,g in ipairs(list)do if H.alive[g]then keep[#keep+1]=g end end
list=keep
end
for _,g in ipairs(list)do entry(g)end
local bj,bG=al.seats[1]or 2,al.seats[2]or al.seats[1]or 2
local ag,aJ=TP.plan(list,H.book,bj,bG,r,H.rng)
H.listN,H.nextAlive=#list,{}
if H.ko then H.rounds=r-1+TP.ko_rounds(#list,bj,bG)end
for k=1,K.TABLES do bd.close(K.FIRST+k-1)end
H.round,H.stage,H.byes,H.done=r,"P",aJ,{}
H.layout=(H.layout%9999)+1
H.dealt=ag
H.practice={}
for _,g in ipairs(aJ)do
if g<K.STANDIN and#ag+#H.practice<K.TABLES then
local row={g}
while#row<bj do row[#row+1]=K.PRACTICE_IN+#H.practice*4+#row end
H.practice[#H.practice+1]=row
end
end
O()
for k,row in ipairs(ag)do
local n=K.FIRST+k-1
bd.spotCache[n]=nil
if not bd.deal(n,al.key,H.rs,row)then
OF.util.optional("log_to_console",nil,"Table Top: table "..k.." could not be dealt")
H.done[n]=true
end
for _,a in ipairs(row)do
local e=entry(a)
e.games=e.games+1
for _,b in ipairs(row)do if a~=b then e.opp[b]=(e.opp[b]or 0)+1 end end
end
end
for j,row in ipairs(H.practice)do
local n=K.FIRST+#ag+j-1
bd.spotCache[n]=nil
if bd.deal(n,al.key,H.rs,row)and bd.H.tables[n]~=nil then bd.H.tables[n].byeTable=true end
end
for _,g in ipairs(aJ)do
local e=entry(g)
e.byes=e.byes+1
e.p=e.p+K.BYE_WIN
H.nextAlive[g]=true
end
N()
return true
end
function TP.host_result(tb,aX,bk)
if tb==nil or H.stage~="P"or H.dealt[tb.n-K.FIRST+1]==nil then return end
for _,r in ipairs(aX or{})do
local s=tb.seat[r.seat]
if s~=nil then
local e=entry(s.g)
e.p=e.p+(s.points or 0)
if r.place==1 and not bk then e.w=e.w+1 end
if H.ko then
if r.place==1 then H.nextAlive[s.g]=true else TP.knock_out(s.g)end
end
end
end
H.done[tb.n]=true
N()
end
function TP.knock_out(g)
H.out[g]=true
local bH=g<K.STANDIN and OF.util.local_from_global(g)or nil
if bH~=nil and OF.util.asks(OF.gamemodes,"set_role")then OF.gamemodes.set_role(bH,"out")end
end
function TP.host_leaves(ah)
local bI=ah~=nil and gNetworkPlayers[ah]or nil
if bI==nil or H.stage==nil then return end
local g=bI.globalIndex
local b2=TT()
if b2~=nil then
for k=1,#H.dealt do
local a6=b2.H.tables[K.FIRST+k-1]
if a6~=nil then
for i=1,a6.seats do
local s=a6.seat[i]
if s~=nil and s.g==g then b2.leave(a6,i,"gone")end
end
end
end
end
if H.book[g]~=nil then
H.book[g].gone=true
N()
end
end
local function ax()
local rows=TP.standings(H.book)
if H.ko and H.champs~=nil then
local keep={}
for _,r in ipairs(rows)do if H.champs[r.g]and not r.gone then keep[#keep+1]=r end end
if#keep==1 then
local who=ad(keep[1].g)
local won=keep[1].g<K.STANDIN and who or OF.gamemodes.ROOM_LOST
return{"@ wins Table Top with @ points.",won,who,tostring(keep[1].p)}
elseif#keep>1 then
return{"A draw at @ points - Table Top is shared.",nil,tostring(keep[1].p)}
end
end
local best=rows[1]
if best==nil or best.gone then return{"Table Top: nobody is left at the tables."}end
local av=rows[2]
if av~=nil and not av.gone and av.place==best.place then
return{"A draw at @ points - Table Top is shared.",nil,tostring(best.p)}
end
local who=ad(best.g)
local won=best.g<K.STANDIN and who or OF.gamemodes.ROOM_LOST
return{"@ wins Table Top with @ points.",won,who,tostring(best.p)}
end
local function U()
local v=H.verdict
if v==nil then return false end
OF.gamemodes.finish(v[1],v[2],v[3],v[4])
return true
end
function TP.host_step()
local cc=TT()
if cc==nil or H.stage==nil then return end
if U()then return end
local now=ab()
if H.stage=="W"then
if now-H.at>=K.SETTLE then TP.host_deal(1)end
return
end
if H.stage=="P"then
local all=true
for k=1,#H.dealt do
local n=K.FIRST+k-1
if not H.done[n]then
local b3=cc.H.tables[n]
if b3==nil then H.done[n]=true else all=false end
end
end
if all then
H.stage="R"
H.at=now
if H.ko then
local ai,count={},0
for g in pairs(H.nextAlive)do
if not(H.book[g]~=nil and H.book[g].gone)then ai[g]=true;count=count+1 end
end
H.alive=ai
local aY=TP.game_def()
local b4,b5=aY.seats[1]or 2,aY.seats[2]or aY.seats[1]or 2
if#H.dealt<=1 and#H.byes==0 or count<=1 or count>=H.listN then
H.rounds=H.round
H.champs=ai
else
H.rounds=H.round+TP.ko_rounds(count,b4,b5)
end
for g in pairs(H.book)do H.out[g]=not ai[g]or nil end
for _,row in ipairs(H.dealt)do for _,g in ipairs(row)do if not ai[g]then H.out[g]=true end end end
N()
end
O()
end
return
end
if H.stage=="R"then
local aZ=H.round>=H.rounds
if now-H.at>=(aZ and K.LAST_SHOW or K.SHOW)then
if aZ then
H.stage="E"
O()
H.verdict=ax()
U()
else
TP.host_deal(H.round+1)
end
end
end
end
local mode={
key="tabletop",
name="Table Top",
blurb="one table game at every table - knockout: winners play on, one champion",
how="Pick a table game in the map picker. All are dealt to its tables on The Plate.\n"
.."Play your game: the table shows whose turn it is, X shows how it is played.\n"
.."Knockout (default): each table's winner plays on, the loser leaves or watches\n"
.."from a seat. The last table's winner wins; an odd count gives a bye.\n"
.."Points: a win is 3, a draw 1; each round pairs by points; most points win.",
aims={[K.ROLE]="Win your table - the most points after the last round take it."},
minPlayers=1,
maps={"the_plate"},
mods="night=8",
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=1800,
music=SEQ_LEVEL_WATER,
musicStudio={speed=0.5},
musicBank=0x14,
teams=false,
placeOption="game",
options={
{key="game",name="Game",
help="the table game every table plays (Crooked Hand opens its own mode)",
choices=J},
{key="rules",name="Ruleset",
help="Quick and Variant mean what each game says (X at the table shows it)",
choices={
{key="classic",name="Classic",help="the game as it was first written"},
{key="quick",name="Quick",help="the game's short ruleset, where it has one"},
{key="variant",name="Variant",help="the game's variant, where it has one"},
}},
{key="format",name="Format",
help="Knockout: winners play on, one champion. Points: every round for everybody",
choices={
{key="knockout",name="Knockout",help="one round, the winners of every table play on, the last table's winner wins"},
{key="points",name="Points",help="everybody plays every round, Swiss pairs, most points win (see Rounds)"},
}},
{key="rounds",name="Rounds",shownIf={format="points"},
help="how many rounds are dealt - after the first, by points",
choices={
{key="three",name="3 rounds",help="three rounds, Swiss pairs from the second"},
{key="one",name="1 round",help="one round, drawn at random"},
{key="five",name="5 rounds",help="five rounds - a proper tournament"},
}},
},
}
TP.mode=mode
mode.seat={
take=function(az)
local g=OF.gamemodes.global_of(az)
if g==nil then return nil end
local kept={book=H.book[g],alive=H.alive~=nil and H.alive[g]or nil,
nextAlive=H.nextAlive~=nil and H.nextAlive[g]or nil,
out=H.out~=nil and H.out[g]or nil}
if H.book~=nil then H.book[g]=nil end
if H.alive~=nil then H.alive[g]=nil end
if H.nextAlive~=nil then H.nextAlive[g]=nil end
if H.out~=nil then H.out[g]=nil end
return kept
end,
give=function(aA,kept,bl)
if bl~="back"or type(kept)~="table"then return end
local g=OF.gamemodes.global_of(aA)
if g==nil then return end
if type(kept.book)=="table"then kept.book.gone=nil end
if H.book~=nil then H.book[g]=kept.book end
if H.alive~=nil then H.alive[g]=kept.alive end
if H.nextAlive~=nil then H.nextAlive[g]=kept.nextAlive end
if H.out~=nil then H.out[g]=kept.out end
end,
}
function mode.starts_as()
local cd=OF.gamemodes
local v=OF.util.asks(cd,"option_pick")and cd.option_pick(K.KEY,"game")or nil
for _,c in ipairs(J)do
if c.key==v and c.mode~=nil then return c.mode end
end
return nil
end
mode.contract={
syncKeys={"ofM_TtBoard","ofM_TtTour"},
late="play",
leaves=function(aB)TP.host_leaves(aB)end,
death="none",
world="venue",
victory="sit",
afk=false,
endStats={"Points","Games won"},
controls={
{button="Stick",text="pick: a column, a card, a choice - the game says which"},
{button="A",text="play it"},
{button="B",text="the game's own second action (pass, call, back)"},
{button="Z",text="lay the picked cards (card games)"},
{button="X",text="the rule sheet of the game at your table"},
{button="Y",text="the game's extra (sort the hand)"},
},
rules="Every table plays the game the host picked, at its ruleset. Up to eight tables play at "
.."once on The Plate, everybody dealt to one; a two-seat game with an odd count gives one "
.."player a bye for the round (in turn: nobody has a second before everybody has had one), "
.."and a bye scores nothing. Round one is drawn at random; from round two players meet by "
.."points, never the same opponent twice where it can be helped. A game for more seats "
.."re-seats everybody at random each round. Points: a win 3, a draw 1, a loss 0 - at a "
.."table of more seats, one point for every place below yours. Most points after the last "
.."round wins, then the points of the opponents you met. Who plays first at a table is drawn. "
.."In the Knockout format (the default) the winner of every table plays on and the loser is out - "
.."free to leave the level or to watch the other tables - until one table's winner is the champion. "
.."A two-seat game with an odd count at the start of a Knockout leaves one player out of it (he "
.."stays where he is and is told); in the Points format everybody is dealt in and the bye rotates.",
}
function mode.end_stat(key,aC)
local bJ=gNetworkPlayers[aC]
if bJ==nil then return nil end
local r=TP.board().by[bJ.globalIndex]
if r==nil then return 0 end
if key=="Points"then return r.p end
if key=="Games won"then return r.w end
return nil
end
function mode.setup(players,bq)
local ce=OF.rng
H.rng=ce.new("tabletop",(ce.entropy()or 1)+7717)
H.book,H.standins,H.dealt,H.done,H.byes,H.verdict={},{},{},{},{},nil
H.practice={}
H.round,H.layout=0,H.layout or 0
H.ko,H.alive,H.nextAlive,H.champs,H.out,H.listN=pick("format")~="points",nil,{},nil,{},0
for _,e in ipairs(players)do OF.gamemodes.set_role(e.localIndex,K.ROLE)end
H.game=pick("game")
H.rs=K.RULES[pick("rules")or"classic"]or 1
H.rounds=TP.roundsOverride or K.ROUNDS[pick("rounds")or"three"]or 3
if H.ko then H.rounds=1 end
H.stage,H.at="W",ab()
for k=1,K.TABLES do if TT()~=nil then TT().close(K.FIRST+k-1)end end
O()
N()
end
function mode.pin()
if OF.util.is_host()and H.stage=="W"then H.at=ab()end
end
function mode.late_join(aa)
OF.gamemodes.set_role(aa,K.ROLE)
local np=gNetworkPlayers[aa]
if OF.util.is_host()and np~=nil and H.book[np.globalIndex]~=nil and H.book[np.globalIndex].gone then
H.book[np.globalIndex]=nil
N()
end
if OF.util.is_host()and H.ko and H.stage~=nil and H.stage~="W"then
OF.gamemodes.set_role(aa,"out")
return"out"
end
return K.ROLE
end
function mode.rejoin_out()
local t=TP.tour()
return t~=nil and t.ko==true and t.stage~=nil and t.stage~=""and t.stage~="W"
end
function mode.odd_out(players)
local cf=TT()
local aG=cf~=nil and cf.GAMES[pick("game")or""]or nil
if aG==nil then aG=TP.game_def()end
if pick("format")=="points"then return nil end
if aG==nil or#players<3 or#players%2==0 then return nil end
if(aG.seats[1]or 2)~=2 or(aG.seats[2]or 2)~=2 then return nil end
local cg=OF.rng
return cg.new("tabletop-odd",(cg.entropy()or 1)+31):int(1,#players)
end
local S={score=nil}
TP.S=S
function mode.on_start()
S.score=nil
OF.util.publish_row(0,"ofScore",0)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
TP.host_step()
end
function mode.on_timeout()
local ch=TT()
if ch~=nil then
for k=1,#H.dealt do ch.end_now(K.FIRST+k-1)end
end
H.stage="E"
O()
local v=ax()
if v[1]=="@ wins Table Top with @ points."then v[1]="Time - @ wins Table Top with @ points."end
if v[1]=="A draw at @ points - Table Top is shared."then v[1]="Time - a draw at @ points."end
H.verdict=v
U()
end
function mode.own_top()
local ci=TT()
if ci==nil or ci.my_seat()==nil or OF.hud==nil then return nil end
return OF.hud.MARGIN+100
end
function mode.still_winnable()return true end
function mode.terms()
local aM=TP.game_def()
local t=TP.tour()
local rounds=t~=nil and t.rounds or(K.ROUNDS[OF.gamemodes.option_showing(K.KEY,"rounds")or"three"]or 3)
if(OF.gamemodes.option_showing(K.KEY,"format")or"knockout")~="points"then
return OF.lang.fill("@ - knockout, winners play on",aM~=nil and OF.lang.t(aM.name)or"?")
end
return OF.lang.fill("@ - @ rounds, paired by points",aM~=nil and OF.lang.t(aM.name)or"?",tostring(rounds))
end
function mode.standing(aD)
local bK=gNetworkPlayers[aD]
if bK==nil then return""end
local r=TP.board().by[bK.globalIndex]
return r~=nil and tostring(r.p)or"0"
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local bL=gNetworkPlayers[0]
local r=bL~=nil and TP.board().by[bL.globalIndex]or nil
local a_=r~=nil and r.p or 0
if S.score~=a_ then
S.score=a_
OF.util.publish_row(0,"ofScore",a_)
end
end
local function aj(a7,bM,t,mine,bN)
local ak=TT()~=nil and TT().GAMES[t.game]or nil
local name=ak~=nil and OF.lang.t(ak.name)or"?"
local aH=ak~=nil and ak.rulesets[min(#ak.rulesets,t.rs)]~=nil and OF.lang.t(ak.rulesets[min(#ak.rulesets,t.rs)].name)or""
local ae=OF.lang.fill("Round @ of @",tostring(t.round),tostring(t.rounds)).." - "..name
if t.ko and t.round>=t.rounds then ae=OF.lang.t("Final").." - "..name end
if aH~=""and ak~=nil and#ak.rulesets>1 then ae=ae.." ("..aH..")"end
ae=ae.." - "..OF.lang.fill("@ points",tostring(mine~=nil and mine.p or 0))
local w=a7.ink_width(ae,"body")+40
local x,y=floor((bM-w)/2),floor(a7.MARGIN+50)
if bN~=nil then x,y=floor(bM*0.03),floor(bN*0.24)-44 end
a7.plate(x,y,w,32,{strip="info"})
a7.text_mid(ae,x+20,y+16,"body","ink",255,"left")
end
local function G(bn,b6,b7,a0,bo)
local w=bn.ink_width(a0,"heading")+48
local x,y=floor((b6-w)/2),floor(b7*0.16)
bn.plate(x,y,w,44,{strip=bo or"gold",lit=true})
bn.text_mid(a0,x+24,y+22,"heading","ink",255,"left")
end
local function am(cl,b8,b9,t,title)
local b=TP.board()
if#b.rows==0 then return end
local rows={}
local me=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or nil
for _,r in ipairs(b.rows)do
local ao=OF.lang.fill("@ pts",tostring(r.p))
if t~=nil and t.isBye[r.g]then ao=ao.." - "..OF.lang.t("bye")end
if r.out then ao=OF.lang.t("out")end
rows[#rows+1]={name=ad(r.g),right=ao,
dim=r.gone,hot=r.g==me,
localIndex=r.g<K.STANDIN and OF.util.local_from_global(r.g)or nil}
end
OF.util.board(floor(b8*0.97-300),floor(b9*0.24),title,rows,{width=300,column=120})
end
function TP.seat_hud(n,t,i,bO,bP,bQ)
local a8=TP.tour()
if a8==nil then return end
local a9=gNetworkPlayers[0]
aj(bO,bP,a8,a9~=nil and TP.board().by[a9.globalIndex]or nil,bQ)
if a9~=nil and a8.isBye[a9.globalIndex]and a8.stage=="P"then
G(bO,bP,bQ,OF.lang.t("Bye - a practice game, it scores nothing"),"good")
end
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local tr=TP.tour()
local H2=OF.hud
if tr==nil or H2==nil then return end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if OF.util.asks(OF.ttdraw,"hud")then
local ok,bR=pcall(OF.ttdraw.hud)
if not ok then OF.util.optional("log_to_console",nil,"Table Top HUD: "..tostring(bR))end
end
local bS=gNetworkPlayers[0]
local g=bS~=nil and bS.globalIndex or nil
local a1=TT()~=nil and TT().my_seat()~=nil
if tr.stage=="W"then
G(H2,sw,sh,OF.lang.t("The tables are being laid out..."),"info")
return
end
if tr.stage=="R"or tr.stage=="E"then
local a2=tr.round>=tr.rounds
am(H2,sw,sh,tr,a2 and OF.lang.t("Final standings")
or OF.lang.fill("After round @ of @",tostring(tr.round),tostring(tr.rounds)))
if not a2 then
local me=g~=nil and TP.board().by[g]or nil
if tr.ko and me~=nil and me.out then
G(H2,sw,sh,OF.lang.t("You are out - watch from a seat (Y) or leave the level"),"info")
else
G(H2,sw,sh,OF.lang.fill("Round @ is dealt in a moment",tostring(tr.round+1)),"gold")
end
end
return
end
if not a1 then
aj(H2,sw,tr,g~=nil and TP.board().by[g]or nil)
if g~=nil and tr.isBye[g]then
G(H2,sw,sh,OF.lang.t("Bye - you go on to the next round. Watch a table (Y)."),"good")
elseif tr.ko and g~=nil and TP.board().by[g]~=nil and TP.board().by[g].out then
G(H2,sw,sh,OF.lang.t("You are out - watch from a seat (Y) or leave the level"),"info")
elseif tr.ko and g~=nil and OF.gamemodes.role(0)~=K.ROLE then
G(H2,sw,sh,OF.lang.t("A knockout is under way - watch from a seat (Y)"),"info")
elseif g~=nil and OF.gamemodes.role(0)==K.ROLE then
G(H2,sw,sh,OF.lang.t("You are dealt in at the next round - watch a table."),"info")
end
am(H2,sw,sh,tr,OF.lang.fill("Round @ of @",tostring(tr.round),tostring(tr.rounds)))
end
end
function mode.cleanup()
local cj=TT()
if OF.util.is_host()then
if cj~=nil then for k=1,K.TABLES do cj.close(K.FIRST+k-1)end end
OF.util.publish(K.TOUR,nil)
OF.util.publish(K.BOARD,nil)
H.stage,H.verdict,H.dealt,H.done,H.byes=nil,nil,{},{},{}
H.practice={}
end
S.score=nil
reads.tourText,reads.tour,reads.boardText,reads.board=nil,nil,nil,nil
return true
end
function mode.forget()
S.score=nil
end
local function aw(name)
return function(x,y,w,h,aN,card)
local a3=OF.hud
if a3==nil or type(a3.art)~="function"or type(djui_hud_render_texture_tile)~="function"then return false end
local tex=a3.art(name)
if tex==nil then return false end
local pw,ph=256,144
local bp=card~=nil and card.tone or{200,200,220}
a3.rect(x,y,w,h,a3.darken(bp,0.6),aN)
local tw,th=w,w*ph/pw
if th>h then th,tw=h,h*pw/ph end
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(255,255,255,floor(aN or 255))
djui_hud_render_texture_tile(tex,x+(w-tw)/2,y+(h-th)/2,tw*ph/(pw*pw),th/ph,0,0,pw,ph)
if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
end
OF.hud=OF.hud or{}
OF.hud.CARD_ART=OF.hud.CARD_ART or{}
function TP.paint_cards()
for _,c in ipairs(J)do
if c.card~=nil and c.card.art~=nil and OF.hud.CARD_ART[c.card.art]==nil then
OF.hud.CARD_ART[c.card.art]=aw(c.card.art)
end
end
end
TP.paint_cards()
TP.OUT_CLEAR=330
function TP.push_out(m)
local ca=OF.gamemodes
if ca.current()~=TP.mode or not TP.inside(0)then return end
local place=type(ca.round_place)=="function"and ca.round_place()or nil
local bf=gNetworkPlayers[0]
if place~=nil and bf~=nil and bf.currLevelNum~=place.level then return end
local ck=TT()
if ck==nil or ck.my_seat()~=nil then return end
local t=TP.tour()
if t==nil then return end
local near,nd=nil,math.huge
for k=1,#t.sizes do
local c=TP.table_spot(k)
if c~=nil then
local d=math.sqrt((m.pos.x-c.x)^2+(m.pos.z-c.z)^2)
if d<TP.OUT_CLEAR and d<nd then near,nd=c,d end
end
end
if near==nil then return end
local dx,dz=m.pos.x-near.x,m.pos.z-near.z
local d=math.sqrt(dx*dx+dz*dz)
if d<1 then dx,dz,d=0,1,1 end
local r=TP.OUT_CLEAR+80
local nx,nz=near.x+dx/d*r,near.z+dz/d*r
local ny=OF.util.optional("find_floor_height",nil,nx,m.pos.y+200,nz)
if type(ny)~="number"or ny<-10000 then ny=near.y end
m.pos.x,m.pos.y,m.pos.z=nx,ny,nz
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=aT(near.x-nx,near.z-nz)
if m.area~=nil and m.area.camera~=nil then OF.util.optional(type(reset_camera)=="function"and"reset_camera"or"soft_reset_camera",nil,m.area.camera)end
OF.util.optional("skip_camera_interpolation",nil)
end
OF.gamemodes.hook(K.KEY,HOOK_BEFORE_MARIO_UPDATE,function(m)TP.push_out(m)end,OF.LOCAL_MARIO)
OF.gamemodes.register(mode)
function TP.ready()
return true
end
