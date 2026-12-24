OF=OF or{}
local aA="ofM_RingAt"
local ad="ofM_RingLevel"
local aj="ofM_RingArea"
local R="ofM_RingR"
local ag="ofM_RingTarget"
local aB="in"
local ak="out"
local aT="last one"
local aE="ring empty"
local ah="nobody pushable"
local N=1100
local aq=300
local aI=30
local aJ=275
local av=4
local aM=0.125
local aN={
three=3*30,four=4*30,six=6*30,eight=8*30,two=2*30,
}
local function aF()
return aN[OF.gamemodes.option_now("window")or"three"]
or(3*30)
end
local O="sumoback"
local az=30
local P=0
local aK=false
local aa=0
local function bu(bY)
if bY==nil then return""end
return string.format("%.0f %.0f %.0f",bY.x,bY.y,bY.z)
end
local ba,bZ,b_,b0=nil,nil,nil,nil
local function bb(text)
if text~=ba then
local x,y,z=text:match("^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
bZ,b_,b0=tonumber(x),tonumber(y),tonumber(z)
ba=text
end
return bZ,b_,b0
end
local function a2()
local text=gGlobalSyncTable[aA]
if type(text)~="string"or text==""then return nil end
local x,y,z=bb(text)
if x==nil or y==nil or z==nil then return nil end
return{
x=x,y=y,z=z,
level=gGlobalSyncTable[ad],
area=gGlobalSyncTable[aj],
}
end
local ae={}
local function ao()
local text=gGlobalSyncTable[aA]
if type(text)~="string"or text==""then return nil end
local x,y,z=bb(text)
if x==nil or y==nil or z==nil then return nil end
ae.x,ae.y,ae.z=x,y,z
ae.level=gGlobalSyncTable[ad]
ae.area=gGlobalSyncTable[aj]
return ae
end
local function ai()
local value=gGlobalSyncTable[R]
if type(value)~="number"or value<=0 then return N end
return value
end
local function b2(bw)
local at=ao()
if at==nil then return nil end
local bd=OF.gamemodes.distance_to_place(at,bw)
if bd==nil then return nil end
return ai()-bd
end
local function outside(bx)
local at=ao()
if at==nil then return false end
local bf=OF.gamemodes.distance_to_place(at,bx)
if bf==nil then return true end
return bf>ai()
end
local function aX()
return OF.gamemodes.role(0)==ak
end
local function aw()
return OF.gamemodes.with_role(aB,true)
end
local function al()
local list={}
for _,entry in ipairs(aw())do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function T(bz)
local frames=OF.util.row_ticks(bz,O)
if frames==nil then return nil end
return math.ceil(frames/az)
end
local function br()
local who,least=nil,nil
for _,entry in ipairs(aw())do
if entry.localIndex~=0 then
local left=T(entry.localIndex)
if left~=nil and(least==nil or left<least
or(left==least and entry.np.name<who.np.name))then
who,least=entry,left
end
end
end
if who==nil then return nil end
return who,least
end
local function aO()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE
or OF.gamemodes.role(0)~=aB
or not OF.util.can_play(0)then
OF.util.tick_row(O,nil)
return
end
if not outside(0)then
OF.util.tick_row(O,nil)
return
end
if OF.util.row_ticks(0,O)~=nil then
if OF.util.asks(OF.gamemodes,"tick_down")then
OF.gamemodes.tick_down(T(0))
end
return
end
OF.util.report(OF.util.tick_row(O,aF()/az))
OF.gamemodes.cue("hazard",nil,"ringout")
end
local function a8(bA)
local left=OF.util.row_ticks(bA or 0,O)
return left~=nil and left<=0
end
local aU=nil
local function bg(text)
OF.util.tick_row(O,nil)
OF.gamemodes.set_role(0,ak)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
aU=text
local b8=OF.gamemodes.current()
if b8==nil or type(b8.out_cause)~="function"then
OF.notify.show(text,"bad",6)
end
end
local function bJ(aY)
local at=ao()
local bB=-math.huge
if at~=nil then
local bh=OF.gamemodes.distance_to_place(at,aY)
if bh~=nil then bB=ai()-bh end
end
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local mine=OF.teams.of(0)
if mine~=nil and mine~=OF.teams.NONE
and OF.teams.of(aY)==mine then
bB=bB+ai()+1
end
end
return bB
end
local function bK()
local best,aV,bi=nil,nil,nil
for _,entry in ipairs(al())do
if entry.localIndex~=0 then
local bN=bJ(entry.localIndex)
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or bN>aV
or(bN==aV and near<bi)then
best,aV,bi=entry,bN,near
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function bj(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
aK=false
return
end
local b3=bK()
if b3==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
aK=OF.spectate.start(b3)==true
end
local function aP(m)
OF.gamemodes.set_ghost(true)
bj(m)
end
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
key="sumo",
resultsBy="survival",
name="Sumo",
blurb="stay in the ring - it closes",
blurbTeams="stay in the ring - the last side with anybody inside wins",
how="Fists are on and the ring is drawn on the ground.\n"
.."Stay inside it. Knock the others out of it.\n"
.."It closes all round, and steps in at every knockout.\n"
.."Being thrown clear is survivable - get back in.\n"
.."Last one in the ring wins; in sides, the last side.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","the_plate","desert_cage",
"aquarium"},
saysOut=true,
room={sweep={"cannons"},rules={waterheal=1}},
defaultLimit=180,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=true,
fourSides=true,
lensRole=ak,
target={name="ring width",
asks="Ring width",
shownIf=function()return false end,
default=N,
min=400,max=3200,step=200},
outWord="OUT",
options={
{key="size",name="Ring size",
help="how big the ring starts",
choices={
{key="auto",name="for the lobby",
help="normal for four, growing with every player after"},
{key="small",name="small",help="a scrum from the first second"},
{key="normal",name="normal",help="room to circle"},
{key="large",name="large",help="a brawl that takes a while to matter"},
{key="huge",name="huge",help="the widest ring - for a full lobby"},
}},
{key="window",name="How long you have to get back in",
help="how long the chance to get back after a shove lasts",
choices={
{key="three",name="three seconds",
help="long enough to ride the knockback out and turn back"},
{key="two",name="two seconds",
help="long enough to turn and run, and no longer"},
{key="four",name="four seconds",
help="long enough to turn round and run back in"},
{key="six",name="six seconds",
help="a fall is survivable if the way back up is short"},
{key="eight",name="eight seconds",
help="the widest this goes; the ring is closing all the while"},
}},
{key="floor",name="Arena floor",
help="what the ring is made of",
choices={
{key="solid",name="solid ground",help="the arena as it is built"},
{key="bouncy",name="bouncy",help="every landing throws you back up"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
local J=N
local function am(b6)
J=math.floor(tonumber(b6)or N)
OF.util.publish(ag,J)
end
local function aQ(b7,count,bk)
local base=math.floor(tonumber(b7)or N)
local share=math.sqrt(math.max(tonumber(count)or 0,4)/4)
local bC=math.floor(base*math.min(share,2)+0.5)
if type(bk)=="number"and bC>bk then bC=math.max(base,bk)end
return bC
end
local function opening()
local bO=gGlobalSyncTable[ag]
if type(bO)~="number"or bO<=0 then return J end
return bO
end
local aG={small=800,normal=N,large=1600,huge=2200}
mode.SIZE_STOPS=aG
function mode.size_opening(pick,count)
if aG[pick]~=nil then return aG[pick]end
return aQ(N,count,mode.target.max)
end
function mode.size_word(width)
width=tonumber(width)or N
if width<950 then return"small"end
if width<1350 then return"normal"end
if width<1900 then return"large"end
return"huge"
end
function mode.setup(players,a3)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,aB)
end
local named=a3~=nil and(a3.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
am(a3.target)
else
am(mode.size_opening(OF.gamemodes.option_now("size")or"auto",#players))
end
OF.util.report(OF.rules.lend("interactions","sumo",
PLAYER_INTERACTIONS_PVP))
end
local ap,bl,bD=100,100,200
local bE=1000
local function ax(at,most)
if at==nil then return nil end
local aH=nil
for k=0,15 do
local a=k*math.pi/8
local bF=0
local bs=false
for d=ap,most,ap do
local x,z=at.x+math.sin(a)*d,at.z+math.cos(a)*d
local y=OF.util.optional("find_floor_height",nil,x,at.y+300,z)
if type(y)~="number"or y<at.y-bE then
if bs or d>most/2 then break end
else
bs=true
bF=d
end
end
if aH==nil or bF<aH then aH=bF end
end
return aH
end
local ab,aL=300,7200
function OF.ring_venue_centre(at)
if at==nil then return nil end
local function bn(x,z)
local y=OF.util.optional("find_floor_height",nil,x,at.y+300,z)
if type(y)~="number"or math.abs(y-at.y)>bD then return nil end
return y
end
local cells=math.floor(aL/ab)
local bP,a9={},{{0,0}}
bP["0:0"]=true
local n=0
local order={}
local bG=1
while bG<=#a9 do
local c=a9[bG]
bG=bG+1
local x,z=at.x+c[1]*ab,at.z+c[2]*ab
if bn(x,z)~=nil then
n=n+1
order[#order+1]=c
for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
local i,j=c[1]+d[1],c[2]+d[2]
local key=i..":"..j
if not bP[key]and math.abs(i)<=cells and math.abs(j)<=cells then
bP[key]=true
a9[#a9+1]={i,j}
end
end
end
end
if n==0 then return nil end
local bQ,bR,bS,bT=math.huge,-math.huge,math.huge,-math.huge
for _,bH in ipairs(order)do
bQ,bR=math.min(bQ,bH[1]),math.max(bR,bH[1])
bS,bT=math.min(bS,bH[2]),math.max(bT,bH[2])
end
local mx=at.x+(bQ+bR)/2*ab
local mz=at.z+(bS+bT)/2*ab
local here={x=mx,y=bn(mx,mz)or at.y,z=mz}
return here,ax(here,aL)or 0
end
function OF.ring_in_arena(here)
if here==nil then return false end
local key=gGlobalSyncTable.ofArenaPlace
if type(key)~="string"or key==""then return false end
if not OF.util.asks(OF.arena,"find")then return false end
local row=OF.arena.find(key)
if row==nil or row.level==nil then return false end
return row.level==here.level and(row.area or 1)==(here.area or 1)
end
local function bo()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
if(OF.util.asks(OF.venues,"at")and OF.venues.at(here.level,here.area)~=nil)
or OF.ring_in_arena(here)then
local aZ=OF.ring_venue_centre(here)
if aZ~=nil then
here.x,here.y,here.z=aZ.x,aZ.y,aZ.z
end
local fits=ax(here,J+ap)
if fits~=nil and fits<J then
am(math.max(ap*3,fits-bl))
end
end
OF.util.publish(ad,here.level)
OF.util.publish(aj,here.area)
OF.util.publish(aA,bu(here))
OF.util.publish(R,J)
P=0
end
function mode.pin()
bo()
end
mode.leadPin={
keys=function()return{aA,ad,aj,ag}end,
give=function()return{r=J}end,
given=function(c)J=math.floor(tonumber(c.r)or J)end,
facts=function()return{r=J}end,
take=function(f)
J=math.floor(tonumber(f.r)or J)
OF.util.publish(R,J)
P=0
end,
}
local U=0
local function a_()
aa=0
U=0
aK=false
OF.util.tick_row(O,nil)
end
function mode.on_start()
a_()
end
local aR=0x880
local bL={solid=0,bouncy=1}
function mode.arena_floor()
local a4=OF.terrain
if a4==nil or type(a4.mode_preset)~="function"then return end
local f=bL[OF.gamemodes.option_now("floor")or"solid"]or bL.solid
a4.mode_preset("trampoline",f)
end
local bU=400
local function bp(m)
local at=ao()
if at==nil or m==nil or m.pos==nil or at.y==nil then return false end
if not OF.gamemodes.in_place_room(at,0)then return false end
return m.pos.y<at.y-bU and outside(0)
end
mode.fell_off=bp
function mode.update()
mode.arena_floor()
if aX()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<aR then m.health=aR end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
if bp(m)then
bg("Out of the ring")
return
end
if not a8(0)then return end
bg("Out of the ring")
end
function mode.before_mario_update(m)
aO()
if not aX()then return end
aP(m)
end
local function ay()
local mode=OF.gamemodes.current()
if mode~=nil and type(mode.ringFloor)=="number"then
return math.max(aq,mode.ringFloor)
end
return aq
end
local function bV(seconds)
if not OF.util.is_host()then return false end
if#al()<=1 then U=0 return false end
local total=math.max(1,math.floor((seconds or 15)*30))
U=U+1
if U>total then return false end
local bq=ay()
local now=ai()
if now~=nil and now>bq then
local left=total-U+1
OF.util.publish(R,math.max(bq,now-math.ceil((now-bq)/left)))
end
return true
end
local function a5(list)
local at=a2()
if at==nil then return list~=nil and list[1]or nil end
local best,bI=nil,nil
for _,entry in ipairs(list or{})do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then
local d=(m.pos.x-at.x)^2+(m.pos.z-at.z)^2
if bI==nil or d<bI then best,bI=entry,d end
end
end
return best
end
local function aS(a6)
local X=ay()
P=P+1
if P>=aI then
P=0
local now=ai()
if now>X then
local rate=math.floor(J/aJ)
if type(a6)=="number"and a6>0 then
rate=math.ceil((J-X)/a6)
end
if rate<av then rate=av end
OF.util.publish(R,math.max(X,now-rate))
end
end
local a7=#OF.gamemodes.with_role(ak)
if a7>aa then
local now=ai()
local closed=now
for _=aa+1,a7 do
closed=closed-(closed-X)*aM
end
aa=a7
closed=math.max(X,math.floor(closed))
if closed<now then OF.util.publish(R,closed)end
end
end
local function bt()
local inside=al()
if#inside==1 and#OF.gamemodes.still_here()>1 then
return aT,inside[1]
end
if#inside>0 then return nil end
if#aw()>0 then return ah end
return aE
end
mode.FLOOR_SHARE=0.65
function mode.to_floor()
local b4=OF.gamemodes.round_seconds(gGlobalSyncTable.ofGmLimit)
if b4==nil then return nil end
return b4*mode.FLOOR_SHARE
end
function mode.host_update()
aS(mode.to_floor())
if OF.teams.in_play()then
if#al()==0 and#aw()>0 then
OF.gamemodes.abandon("Nobody left in the ring to push.")
return
end
local bW=OF.teams.last_side_standing(function(a0)
return OF.gamemodes.role(a0)==aB and OF.gamemodes.in_contention(a0)
end)
if bW~=nil then
OF.gamemodes.finish(OF.teams.survival_text(bW),
OF.gamemodes.team_winner(bW))
end
return
end
local ending,who=bt()
if ending==aT then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==ah then
OF.gamemodes.abandon("Nobody left in the ring to push.")
elseif ending==aE then
OF.gamemodes.finish("Everybody went over the edge.")
end
end
function mode.on_timeout()
local inside=al()
if OF.teams.in_play()and#inside>0 then
local left={}
for _,b9 in ipairs(OF.teams.LIST)do left[b9.key]=0 end
for _,entry in ipairs(inside)do
local bX=OF.teams.of(entry.localIndex)
if left[bX]~=nil then left[bX]=left[bX]+1 end
end
OF.gamemodes.finish(OF.teams.result_text(left),
OF.gamemodes.team_winner(OF.teams.leader(left)))
return
end
if#inside==1 then
OF.gamemodes.finish("@ won.",inside[1].np.name,
inside[1].np.name)
elseif#inside==0 then
OF.gamemodes.finish("Nobody was left in the ring.")
else
local names={}
for _,entry in ipairs(inside)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#inside==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#inside))
end
end
function mode.terms()
local ca=opening()
return OF.lang.fill("the last one in a @ ring, and it closes",
OF.lang.t(mode.size_word(ca)))
end
local function aC()
if aK and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
aK=false
OF.util.tick_row(O,nil)
end
local function aD()
if OF.util.is_host()then
OF.util.publish(aA,nil)
OF.util.publish(R,nil)
OF.util.publish(ad,nil)
OF.util.publish(aj,nil)
OF.util.publish(ag,nil)
end
P=0
aa=0
end
local function b5()
aC()
aD()
end
function mode.cleanup()
aC()
OF.rules.give_back("interactions","sumo")
if OF.terrain~=nil and type(OF.terrain.mode_preset)=="function"then
OF.terrain.mode_preset("trampoline",0)
end
aD()
end
function mode.standing(a1)
if OF.gamemodes.role(a1)==ak then return"OUT"end
if not OF.util.can_play(a1)then return"AWAY"end
return nil
end
function mode.hud()
local at=a2()
local r=ai()
local aW=at~=nil and OF.gamemodes.distance_to_place(at)or nil
if aX()then
OF.gamemodes.out_banner()
return
end
if aW==nil and T(0)==nil then
OF.gamemodes.away_banner("You are not in the ring's area")
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local b1=OF.hud.state_line
local bM=aW~=nil and r-aW or-1
if bM<0 then
local left=T(0)
if left==nil then left=math.ceil(aF()/az)end
b1("outside",OF.lang.t("Out of the ring"),{prio=85,tone="bad",urgent=true,
figure=math.max(1,left)})
elseif bM<200 then
b1("edge",OF.lang.t("On the edge"),{prio=60,tone="warn"})
end
end
function mode.out_cause()return aU end
mode.roundKeys={"ofM_RingAt","ofM_RingLevel","ofM_RingArea","ofM_RingR",ag}
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.contract={
syncKeys={"ofM_RingArea","ofM_RingAt","ofM_RingLevel","ofM_RingR","ofM_RingTarget"},
death="fake",
respawn="world",
late="watch",
leaves=function(i,why)return i,why end,
endStats={},
controls={
{button="B",text="Punch"},
{button="A",text="Jump"},
},
rules="Stay inside the ring and knock the others out of it. It closes all round; the last one in wins.",
}
OF.gamemodes.register(mode)
OF.ring=OF.ring or{}
do
local G=OF.ring
G.ROLE_IN=aB
G.ROLE_OUT=ak
G.LAST_ONE=aT
G.RING_EMPTY=aE
G.NOBODY_PUSHABLE=ah
G.at=a2
G.radius=ai
G.outside=outside
G.margin=b2
G.START_RADIUS=N
G.FLOOR_RADIUS=aq
G.floor_radius=ay
G.SHRINK_EVERY=aI
G.SHRINK_SCALE=aJ
G.SHRINK_LEAST=av
G.KNOCK_SHARE=aM
G.set_opening=am
G.opening_for=aQ
G.opening=opening
G.pin=bo
G.plate_radius=ax
G.lead_pin=mode.leadPin
G.PLACE_KEYS={aA,ad,aj}
function G.host_half()
OF.util.publish(R,J)
P=0
end
G.close_frame=aS
G.OUT_WINDOWS=aN
G.window_frames=aF
G.window_left=T
G.most_urgent=br
G.CLOCK_NAME=O
G.CLOCK_FPS=az
G.tick_window=aO
G.timed_out=a8
G.go_out=bg
function G.cause()return aU end
G.am_out=aX
G.still_in=aw
G.pushable=al
G.verdict=bt
G.on_start=a_
G.overtime=bV
G.nearest_middle=a5
function G.forget_overtime()
if OF.util.is_host()then U=0 end
end
function G.overtime_ran()
if not OF.util.is_host()then return false end
return U>0
end
G.let_go=b5
G.watch_frame=aP
end
