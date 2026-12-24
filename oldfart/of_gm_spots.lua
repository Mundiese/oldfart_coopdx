OF=OF or{}
local O={"ofM_SpotsAt","ofM_SpotsAt2","ofM_SpotsAt3","ofM_SpotsAt4"}
local bJ=160
local ax="ofM_SpotsLevel"
local aF="ofM_SpotsArea"
local N="ofM_SpotsGrab"
local ay="ofM_SpotsRound"
local aR="ofSpotsClaim"
local bl="in"
local bB="out"
local az=260
local ad=150
local bb=6000
local bd=2000
local ah=900
local bE=120
local ab=15
local a3=45
local a4=120
local a2=24
local aG=700
local bs={
usual={5*30,11*30},
short={3*30,6*30},
long={10*30,22*30},
}
local a5={one=1,two=2,three=3}
local X=0
local ag=true
local bt=0
local aA=false
local bn=false
local P=bE
local aj,aC=0,0
local aH,ao=nil,0
local function aS()
local row=bs[OF.gamemodes.option_now("walk")or"usual"]or bs.usual
return row[1],row[2]
end
local function aI(left)
local cc=OF.gamemodes.option_now("gap")or"auto"
if cc=="auto"then
left=left or#OF.gamemodes.participants()
if left>=12 then return 3 end
if left>=7 then return 2 end
return 1
end
return a5[cc]or 1
end
local bf,bg=0,0
local J,aa=0,0
local function pack(spots)
local parts={string.format("%.0f",P/30).."|"}
if spots==nil then return parts end
table.insert(parts,
string.format("%.0f %.0f %.0f %.4f",bf,bg,J,aa)
.."|")
for _,bT in ipairs(spots)do
table.insert(parts,
string.format("%.0f %.0f %.0f",bT.x,bT.y,bT.z).."|")
end
return parts
end
local function bq()
return string.format("#%.0f|",J)
end
local function U(spots)
local kept=nil
if spots~=nil then
kept={}
for index,ct in ipairs(spots)do kept[index]=ct end
end
local aT=nil
while true do
aT=OF.util.chunk_parts(pack(kept),bJ-#bq())
if aT~=nil and#aT<=#O then break end
if kept==nil or#kept==0 then
aT={table.concat(pack(kept))}
break
end
table.remove(kept)
end
for index=#O,1,-1 do
local bu=aT[index]
if bu~=nil and index>1 then bu=bq()..bu end
OF.util.publish(O[index],bu or"")
end
return kept~=nil and#kept or 0
end
local function aB()
return OF.util.joined(O)
end
local function aU()
local text=aB()
if type(text)=="string"then
local bU=tonumber(string.match(text,"^(%d+)"))
if bU~=nil and bU>0 then return bU end
end
return P/30
end
local function a6()
local text=aB()
if type(text)~="string"then return nil end
local cx,cz,phase,rate=text:match(
"|(%-?[%d%.]+) (%-?[%d%.]+) (%d+) (%-?[%d%.]+)|")
cx,cz,phase,rate=tonumber(cx),tonumber(cz),tonumber(phase),
tonumber(rate)
if cx==nil or cz==nil or phase==nil or rate==nil then return nil end
return cx,cz,phase,rate
end
local aJ,a7=nil,nil
local function bK()
local _,_,phase,rate=a6()
if phase==nil then return 0 end
if a7~=phase then
a7=phase
aJ=clock_elapsed()
end
if rate==0 then return 0 end
return rate*math.max(0,clock_elapsed()-(aJ or 0))
end
local R,ae=nil,nil
local aV=nil
local function bF(text,phase)
for tag in text:gmatch("#(%d+)")do
if tonumber(tag)~=phase then return false end
end
return true
end
local function br(spots)
local bC=az
for i=1,#spots-1 do
for j=i+1,#spots do
local dx=spots[i].x-spots[j].x
local dz=spots[i].z-spots[j].z
local half=math.sqrt(dx*dx+dz*dz)/2
if half<bC then bC=half end
end
end
return math.max(ad,math.floor(bC))
end
local function a8(bL)
if bL==nil or bL<=0 then return 1 end
local b1=ad/bL
if b1>=1 then return 1 end
return math.max(1,math.min(ab,
math.floor(math.pi/math.asin(b1))))
end
local function G()
local text=aB()
if type(text)~="string"or text==""then return{}end
local level=gGlobalSyncTable[ax]
local area=gGlobalSyncTable[aF]
local cp,cF,phase,rate=a6()
local al=0
if cp~=nil and rate~=0 then al=bK()end
local key=ae
if R~=nil and key~=nil and key.text==text and key.level==level
and key.area==area then
if key.turn==al then return R end
local bQ=string.format("%.4f",al)
if key.turnText==bQ then
key.turn=al
return R
end
end
key={text=text,level=level,area=area,turn=al,
turnText=string.format("%.4f",al)}
local here=gNetworkPlayers[0]
local cd=here~=nil and here.currLevelNum==level
and here.currAreaIndex==area
local spots={}
for part in text:gmatch("[^|]+")do
local x,y,z=part:match("^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
x,y,z=tonumber(x),tonumber(y),tonumber(z)
if x~=nil and y~=nil and z~=nil then
if al~=0 and cp~=nil then
local dx,dz=x-cp,z-cF
local ce,cf=math.cos(al),math.sin(al)
x=cp+dx*ce-dz*cf
z=cF+dx*cf+dz*ce
if cd then
local floor=OF.util.optional("find_floor_height",nil,
x,y+300,z)
if type(floor)=="number"
and math.abs(floor-y)<=aG then
y=floor
end
end
end
table.insert(spots,{x=x,y=y,z=z,level=level,area=area})
end
end
if not bF(text,phase)then
ae,R=key,aV or spots
return R
end
aV=spots
ae,R=key,spots
return spots
end
local aK,ak=az,nil
local function ai()
local spots=G()
if ak~=spots then
ak=spots
aK=br(spots)
end
return aK
end
function OF.gm_spots_radius()
return ai()
end
function OF.gm_spots_places()
return G()
end
function OF.gm_spots_ring()
return a6()
end
local function bH()
local spots=G()
local cg=ai()
local best,bD=nil,nil
for index,cu in ipairs(spots)do
local aL=OF.gamemodes.distance_to_place(cu)
if aL~=nil and aL<=cg then
if bD==nil or aL<bD then
best,bD=index,aL
end
end
end
return best
end
local function bh()
return OF.gamemodes.role(0)==bB
end
local function av()
return OF.gamemodes.with_role(bl)
end
local aw=ab+1
local function bM(ch,cq)
if ch<=0 then return 0 end
return ch+math.floor(cq)*aw
end
local function bN(value)
if type(value)~="number"or value<=0 then return 0,0 end
value=math.floor(value)
return value%aw,math.floor(value/aw)
end
local function bo(a,b)
if a.since~=b.since then return a.since>b.since end
if a.global~=b.global then
local da,db=OF.gamemodes.tie_draw(a.global,a.spot),OF.gamemodes.tie_draw(b.global,b.spot)
if da~=db then return da<db end
return a.global<b.global
end
return a.entry.localIndex<b.entry.localIndex
end
local aW={}
local function aX()
local b8=#G()
local taken,out={},{}
local order={}
for bV,entry in ipairs(av())do
local row=gPlayerSyncTable[entry.localIndex]
local cv,cr=bN((row~=nil and row[aR])or 0)
local T=aW[bV]
if T==nil then T={};aW[bV]=T end
T.entry,T.spot,T.since=entry,cv,cr
T.global=(entry.np~=nil and entry.np.globalIndex)
or entry.localIndex
order[bV]=T
end
table.sort(order,bo)
for _,aM in ipairs(order)do
local bw=aM.spot
if bw<=0 or bw>b8 or taken[bw]~=nil
or not OF.util.can_play(aM.entry.localIndex)then
table.insert(out,aM.entry)
else
taken[bw]=aM.entry
end
end
return taken,out
end
local mode={
key="spots",
caps={tiebreak=false},
resultsBy="survival",
name="Musical Spots",
blurb="the circles turn with the music - be in one when it stops",
how="The music plays and the circles turn with it.\n"
.."When it stops, they stop - get into one in seconds.\n"
.."One circle fewer than players by default, up to 15.\n"
.."A tight floor holds fewer, and the round says so.\n"
.."Two in one circle: only the first one keeps it.\n"
.."How many go, and how long you run, are set below.",
minPlayers=2,
pinsOnPlayers=false,
hackOk=true,
maps={"surveyed","desert_cage","the_plate","bowser1","bowser3"},
surveyOut={{level=LEVEL_PSS,area=1},{level=LEVEL_RR,area=1},
{level=LEVEL_TTC,area=1},{level=LEVEL_TTM,area=1}},
saysOut=true,
room={sweep={"cannons"},rules={interactions=0}},
surveyKeys={"musicalSpot"},
defaultLimit=180,
music=SEQ_EVENT_MERRY_GO_ROUND,
teams=false,
target={name="seconds to find a circle",
asks="Time to find a circle",
help="seconds to reach a circle once the music stops",
default=4,
min=2,max=12,step=1},
options={
{key="gap",name="Circles out a stop",
help="how many go every time the music stops",
choices={
{key="auto",name="auto",
help="one with six or fewer left, two to eleven, then three"},
{key="one",name="one",
help="one player out at every stop; the long round"},
{key="two",name="two",
help="two out at every stop; a big lobby halves fast"},
{key="three",name="three",
help="three out at every stop; a party round, and brutal"},
}},
{key="walk",name="Music length",
help="how long a leg runs before the music stops",
choices={
{key="usual",name="normal",
help="five to eleven seconds - long enough to be elsewhere"},
{key="short",name="short",
help="three to six seconds - short sprints"},
{key="long",name="long",
help="ten to twenty-two seconds - a big level's worth"},
}},
},
}
function mode.stops_for(players,cG)
local left,bx=math.max(tonumber(players)or 0,1),0
while left>1 and bx<64 do
local out=a5[cG or"auto"]
if out==nil then
out=left>=12 and 3 or(left>=7 and 2 or 1)
end
left=left-out
bx=bx+1
end
return bx
end
function mode.clock_for(players,cH,walk,bG)
local row=bs[walk or"usual"]or bs.usual
local cw=row[2]/30+(tonumber(bG)or 4)+2
return math.max(180,math.floor(mode.stops_for(players,cH)*cw+30+0.5))
end
function mode.setup(players,a0)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,bl)
end
P=math.floor((tonumber(a0~=nil and a0.target)or 4)*30)
if a0==nil or tonumber(a0.limit)==nil then
OF.gamemodes.set_round_clock(mode.clock_for(#players,
OF.gamemodes.option_now("gap"),OF.gamemodes.option_now("walk"),
P/30))
end
OF.util.publish(ay,1)
OF.util.publish(N,0)
U(nil)
end
local function a9(ground,cJ,cK,b2)
for step=0,a2-1 do
local b3=step*(2*math.pi/a2)
local x=cJ+math.cos(b3)*b2
local z=cK+math.sin(b3)*b2
local y=OF.util.optional("find_floor_height",nil,
x,ground.y+300,z)
if type(y)~="number"or math.abs(y-ground.y)>aG then
return false
end
end
return true
end
local turning=nil
local function aQ()
J=J+1
if turning==nil then
aa=0
return
end
local degrees=OF.util.random_int(a3,a4)
if OF.util.random_int(0,1)==0 then degrees=-degrees end
aa=degrees*math.pi/180
end
local function bi()
J=J+1
aa=0
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local asked=math.max(1,#OF.gamemodes.participants()
-aI(#OF.gamemodes.participants()))
local wanted=math.min(ab,asked)
local bW,bX,count=0,0,0
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.with_role(bl)))do
local np=gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]
if np~=nil and m~=nil and m.pos~=nil
and np.currLevelNum==here.level
and np.currAreaIndex==here.area then
bW=bW+m.pos.x
bX=bX+m.pos.z
count=count+1
end
end
local ap,aq=here.x,here.z
if count>0 then
ap=bW/count
aq=bX/count
end
local surveyed=OF.gamemodes.surveyed(here,"musicalSpot",true)
if surveyed~=nil then
ap,aq=surveyed.x,surveyed.z
end
local bI={ah,ah*0.55,ah*0.3}
turning=nil
for _,b4 in ipairs(bI)do
if a9(here,ap,aq,b4)then
turning=b4
break
end
end
bf,bg=ap,aq
local holds=a8(turning or ah)
wanted=math.max(1,math.min(wanted,holds))
local b5=2*ad
local function bY(spots,x,z)
for _,ci in ipairs(spots)do
local dx,dz=ci.x-x,ci.z-z
if(dx*dx+dz*dz)<b5*b5 then return false end
end
return true
end
local spots={}
for step=1,wanted do
local b6=(step-1)*(2*math.pi/wanted)
for _,b7 in ipairs(turning~=nil and{turning}or bI)do
local x=ap+math.cos(b6)*b7
local z=aq+math.sin(b6)*b7
local y=OF.util.optional("find_floor_height",here.y,x,here.y+300,z)
if type(y)=="number"and math.abs(y-here.y)<=aG
and bY(spots,x,z)then
table.insert(spots,{x=x,y=y,z=z})
break
end
end
end
if#spots==0 then
table.insert(spots,{x=ap,y=here.y,z=aq})
turning=nil
end
aQ()
OF.util.publish(ax,here.level)
OF.util.publish(aF,here.area)
local a1=U(spots)
local short=asked-a1
mode.plantedShort=short>0 and{a1,short+aI()}or nil
if short>0 then
OF.groups.toast("MODE",a1==1
and"This floor holds @ circle - @ go out at the first stop"
or"This floor holds @ circles - @ go out at the first stop",
"warn",6,tostring(a1),tostring(short+aI()))
end
OF.util.publish(N,0)
X=aS()
ag=true
end
mode.leadPin={
keys={ax,aF,N,
O[1],O[2],O[3],O[4]},
give=function()return{grab=P,phase=J}end,
given=function(cs)
P=tonumber(cs.grab)or P
J=tonumber(cs.phase)or J
mode.plantedShort=nil
end,
facts=function()
local short=mode.plantedShort
return{turning=turning,rx=bf,rz=bg,phase=J,
rate=aa,planted=short~=nil and short[1]or nil,
out=short~=nil and short[2]or nil}
end,
take=function(am)
turning=tonumber(am.turning)
bf=tonumber(am.rx)or bf
bg=tonumber(am.rz)or bg
J=tonumber(am.phase)or J
aa=tonumber(am.rate)or 0
X=aS()
ag=true
if tonumber(am.planted)~=nil then
OF.groups.toast("MODE",tonumber(am.planted)==1
and"This floor holds @ circle - @ go out at the first stop"
or"This floor holds @ circles - @ go out at the first stop",
"warn",6,tostring(am.planted),tostring(am.out))
end
end,
}
function mode.scenery()
local cy=gGlobalSyncTable[N]or 0
local aN=cy>0 and not OF.gamemodes.sceneryGone
if aN~=aA then
aA=aN
if aN then
OF.gamemodes.cue("hazard",nil,"spotsstop")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("MUSIC STOPPED"),nil,{quiet=true})
end
else
OF.gamemodes.round_sound(OF.sounds.TICK)
end
if OF.util.asks(OF.music,"hush")then
OF.music.hush(aN and OF.gamemodes.hears_round())
end
end
local spots=G()
for index,cA in ipairs(spots)do
OF.gamemodes.mark_flag("spot"..index,cA,nil,"neutral")
end
for index=#spots+1,ab do
OF.gamemodes.hide_token("spot"..index)
end
end
local function aD()
if OF.util.is_host()or not OF.util.asks(OF.arms,"my_ping")then return 0 end
local ms=tonumber(OF.arms.my_ping())or 0
return math.max(0,math.min(30,math.floor(ms*30/2000+0.5)))
end
mode.late_frames=aD
function mode.update()
if bh()then return end
local bp=gGlobalSyncTable[N]or 0
if bp<=0 then
aj,aC=0,0
aH,ao=nil,0
bn=false
OF.util.publish_row(0,aR,0)
return
end
if bp~=aH then
aH,ao=bp,0
else
ao=ao+1
end
local stamp=math.max(bp-29,bp-ao)-aD()
local here=bH()or 0
if here~=aj then
aj,aC=here,stamp
end
OF.util.publish_row(0,aR,aC>0 and bM(aj,aC)or 0)
OF.gamemodes.tick_down(math.ceil(bp/30))
local bR=here>0 and aX()[here]or nil
local cj=bR~=nil and bR.localIndex==0
if cj and not bn then OF.gamemodes.cue("good",nil,"spotsafe")end
bn=cj
end
local function aE()
local left=av()
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,left[1].np.name)
return true
elseif#left==0 then
OF.gamemodes.finish("Nobody found a circle.")
return true
end
return false
end
mode.decide_if_over=aE
function mode.host_update()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and aE()then return end
local aY=gGlobalSyncTable[N]or 0
if mode.grabSaid~=aY then mode.hostGrab=aY end
local bO=mode.hostGrab or aY
if bO>0 then
mode.hostGrab=bO-1
mode.grabSaid=math.ceil((bO-1)/30)*30
OF.util.publish(N,mode.grabSaid)
if bO-1>0 then return end
local _,out=aX()
for _,entry in ipairs(out)do
OF.gamemodes.set_role(entry.localIndex,bB)
end
ag=true
local baked=G()
aQ()
U(baked)
local left=av()
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,
left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("Nobody found a circle.")
end
return
end
if not ag then return end
X=X-1
if X>0 then return end
local left=av()
local spots=G()
local take=math.max(1,math.min(aI(#left),#left-1))
local wanted=math.max(0,math.min(#spots,#left-take))
local kept=spots
if wanted<#spots then
kept={}
for index=1,wanted do table.insert(kept,spots[index])end
end
bi()
U(kept)
OF.util.publish(ay,(gGlobalSyncTable[ay]or 1)+1)
OF.util.publish(N,P)
ag=false
local least,most=aS()
X=least+math.random(0,most-least)
if#left<=1 then
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,
left[1].np.name)
else
OF.gamemodes.finish("Nobody found a circle.")
end
end
end
function mode.before_mario_update(m)
if not bh()then return end
OF.gamemodes.set_ghost(true)
end
function mode.on_timeout()
local left=av()
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,
left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("Nobody was left standing.")
else
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#left==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#left))
end
end
function mode.terms()
local cI=OF.gamemodes.option_showing("spots","gap")or"one"
local short=a5[cI]
if short==nil then
local left=#OF.gamemodes.participants()
short=left>=12 and 3 or(left>=7 and 2 or 1)
end
if short>1 then
return OF.lang.fill("@ circles fewer than players, max @s",
tostring(short),
string.format("%.0f - %.0f",ab,aU()))
end
return OF.lang.fill("one circle fewer than players, max @ - @s",
tostring(ab),string.format("%.0f",aU()))
end
function mode.cleanup()
if OF.util.asks(OF.music,"hush")then OF.music.hush(false)end
if OF.util.is_host()then
for _,b9 in ipairs(O)do
OF.gamemodes.publish(b9,nil)
end
OF.util.publish(N,nil)
OF.util.publish(ax,nil)
OF.util.publish(aF,nil)
OF.util.publish(ay,nil)
end
X=0
ag=true
bt=0
aA=false
turning=nil
aa=0
R,ae=nil,nil
aK,ak=az,nil
aV=nil
aJ,a7=nil,nil
aj,aC=0,0
aH,ao=nil,0
end
local cB={r=220,g=220,b=220}
local cC={r=140,g=255,b=160}
local ca={r=255,g=230,b=120}
local aZ=1
local function bj(cD)
return(cD and aZ or 0).."/"..aZ
end
OF.gm_spots_tally=bj
OF.gm_spots_settle=aX
OF.gm_spots_unpack=G
OF.gm_spots_room=aZ
local aO={id="free",label="Free circle",tone="target",
priority=90,compass="offscreen"}
local bZ={aO}
function mode.targets(ck)
local _=ck
local cE=gGlobalSyncTable[N]or 0
if cE<=0 or bh()then return nil end
local taken=aX()
local best,bz=nil,nil
for index,cl in ipairs(G())do
if taken[index]==nil then
local d=OF.gamemodes.distance_to_place(cl)
if d~=nil and(bz==nil or d<bz)then best,bz=cl,d end
end
end
if best==nil or bz<=ai()then return nil end
aO.pos=best
aO.id="free:"..tostring(math.floor(best.x))..":"..tostring(math.floor(best.z))
return bZ
end
local b_={}
function mode.hud()
bt=bt+1
local cm=gGlobalSyncTable[N]or 0
local ba=cm>0
local spots=G()
local cn=ai()
local taken=ba and aX()or{}
local mine=ba and bH()or nil
local cb=OF.util.asks(OF.markers,"place_ring")
for index,co in ipairs(spots)do
local away=OF.gamemodes.distance_to_place(co)
if away~=nil and away<=bb then
local a_,size,bP=cB,3,190
local bk=taken[index]
if bk~=nil and bk.localIndex==0 then
a_,size,bP=cC,5,230
elseif bk~=nil then
a_,size=ca,4
bP=170+math.floor(70*(0.5+0.5*math.sin(bt*0.12)))
end
if cb then
local aP=b_
aP.segments=away>bd and 12 or 32
aP.size,aP.alpha=size,bP
aP.r,aP.g,aP.b=a_.r,a_.g,a_.b
aP.label,aP.distance=bj(bk~=nil),away
OF.markers.place_ring(co,cn,aP)
end
end
end
if bh()then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local bA=OF.hud.state_line
if not ba then
bA("music",OF.lang.t("Music"),{prio=20,tone="mute"})
return
end
local b0=math.max(0,math.ceil(cm/30))
if mine~=nil then
local bS=taken[mine]
if bS~=nil and bS.localIndex==0 then
bA("safe",OF.lang.t("Safe"),{prio=70,tone="good",figure=b0})
else
bA("another",OF.lang.t("Find another"),{prio=85,tone="warn",
urgent=true,figure=b0})
end
return
end
bA("find",OF.lang.t("Find a circle"),{prio=85,tone="bad",urgent=true,
figure=b0})
end
mode.contract={
syncKeys={"ofM_SpotsArea","ofM_SpotsAt","ofM_SpotsAt2","ofM_SpotsAt3","ofM_SpotsAt4",
"ofM_SpotsGrab","ofM_SpotsLevel","ofM_SpotsRound"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="When the music stops, get into a circle - left without one and you are out. The last one in wins.",
}
OF.gamemodes.register(mode)
