OF=OF or{}
OF.frosttag=OF.frosttag or{}
local O=OF.frosttag
local N,G="reds","blues"
local ai,aC="red","blue"
local P="ofFtIce"
local X="ofM_FtTally"
O.ICE_MAX=20
O.SAFE=21
O.THAW_REACH=260
O.THAW_SECONDS={quick=2,normal=3.5,slow=5.5}
O.CAMP_REACH=520
O.CAMP_FRAMES=240
O.SAFE_FRAMES=90
O.TAG_FAR=1000
O.OPENING_SECONDS=2
O.RESCUE_BOOST=0.5
O.RESCUE_TOP=2
O.RESCUE_DECAY=1.5
O.CHASER_SHARE=0.25
local S={
tick=0,prog={},camp={},safeUntil={},tally={},said=nil,
seen={},blocks={},lastScore=nil,wasFrozen=false,hostNoSide=false,
}
O.state=S
local function aU(i,key)
local row=gPlayerSyncTable[i]
local v=row~=nil and tonumber(row[key])or 0
if v~=v then return 0 end
return v
end
local function ad(i)return aU(i,P)end
local function J(i)
local v=ad(i)
return v>=1 and v<=O.ICE_MAX
end
local function ay(i)return ad(i)==O.SAFE end
O.is_frozen,O.is_safe=J,ay
local function aj(i)
return OF.util.clamp((ad(i)-1)/(O.ICE_MAX-1),0,1)
end
local function T()
return OF.gamemodes.option_now("play")=="chase"
end
local function aP()
local bt=O.THAW_SECONDS[OF.gamemodes.option_now("thaw")]or O.THAW_SECONDS.normal
return math.floor(bt*30+0.5)
end
local function aq(a,v)
local ra,rv=OF.gamemodes.role(a),OF.gamemodes.role(v)
if ra==nil or rv==nil or ra==rv then return false end
if ra~=N and ra~=G then return false end
if rv~=N and rv~=G then return false end
if T()then return ra==N end
return true
end
local function az(role)
return role==N and ai or aC
end
local function ae(role)
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(role))do
if OF.util.can_play(entry.localIndex)then out[#out+1]=entry end
end
return out
end
local mode={
key="frosttag",
name="Frost Tag",
blurb="a touch freezes you in ice - a team-mate beside you thaws you out",
how="A touch from the other side freezes you in a block of ice.\n"
.."Stand next to a frozen team-mate to thaw them - friends help.\n"
.."A thawed player is safe for three seconds.\n"
.."Lurk by the ice and it melts on its own after eight seconds.\n"
.."A side wins when everybody on the other is frozen at once.\n"
.."On the clock, the side with more of the other frozen wins.\n"
.."The Sides row picks two teams or a few chasers.\n"
.."Two players: chaser and runner - a touch wins, or the runner at the clock.",
aims={},
minPlayers=2,
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
openCourses=true,
roomsOut={
{level=LEVEL_RR,area=1},{level=LEVEL_BITDW,area=1},
{level=LEVEL_BITFS,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_COTMC,area=1},{level=LEVEL_TTM,area=1},
{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=1},
},
room={rules={interactions=PLAYER_INTERACTIONS_PVP}},
defaultLimit=240,
music=SEQ_LEVEL_KOOPA_ROAD,
teams=false,
cheatsGiven=OF.gamemodes.water_rule("chase"),
caps={tiebreak=false},
catchers={[N]=true,[G]=true},
options={
{key="play",name="Sides",
help="two even teams, or a few chasers against the runners (two: one chases)",
choices={
{key="teams",name="two teams",
help="an even split - every touch freezes, every team-mate thaws"},
{key="chase",name="chasers and runners",
help="a quarter chase and only they freeze - the runners thaw each other"},
}},
{key="thaw",name="Thaw time",
help="how long a team-mate has to stand beside the ice",
choices={
{key="normal",name="three and a half seconds",help="the usual rescue"},
{key="quick",name="two seconds",help="thaws are cheap - a faster round"},
{key="slow",name="five and a half seconds",
help="a thaw is a decision - freezing counts for more"},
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
O.mode=mode
mode.seat={
take=function(ak)
S.prog[ak],S.camp[ak],S.safeUntil[ak]=nil,nil,nil
return nil
end,
}
setmetatable(mode.aims,{__index=function(_,role)
if role~=N and role~=G then return nil end
if T()then
local a9=#OF.gamemodes.with_role(G)<=1
if role==N then
return a9 and"Freeze the runner before the clock. They cannot freeze you."
or"Freeze every runner. They cannot freeze you."
end
return a9 and"Stay free until the clock runs out."or"Stay free, and thaw the runners who are frozen."
end
return"Freeze the other side, and thaw your own."
end})
local aQ={red="Chasers",blue="Runners"}
local function bs(n)
n=math.floor(OF.util.clamp(tonumber(n)or 0,0,1295))
local digits="0123456789abcdefghijklmnopqrstuvwxyz"
local hi,lo=math.floor(n/36),n%36
return digits:sub(hi+1,hi+1)..digits:sub(lo+1,lo+1)
end
local function aV()
local parts={}
for bu=1,MAX_PLAYERS do
local a5=S.tally[bu-1]
parts[#parts+1]=bs(a5~=nil and a5.f or 0)..bs(a5~=nil and a5.t or 0)
end
return table.concat(parts)
end
function O.tally_of(ab)
local text=gGlobalSyncTable[X]
if type(text)~="string"or ab==nil or ab<0 then return 0,0 end
local at=ab*4+1
local f=tonumber(text:sub(at,at+1),36)
local t=tonumber(text:sub(at+2,at+3),36)
return f or 0,t or 0
end
local function aD(aW,field)
local bw=gNetworkPlayers[aW]
if bw==nil then return end
local ba=S.tally[bw.globalIndex]or{f=0,t=0}
S.tally[bw.globalIndex]=ba
ba[field]=ba[field]+1
S.said=nil
end
local function aI()
local text=aV()
if text==S.said then return end
S.said=text
OF.util.publish(X,text)
end
local function ag()
if OF.util.asks(OF.gamemodes,"settle_option")then OF.gamemodes.settle_option("play","chase")end
end
O.play_the_chase=ag
function mode.setup(players,aR)
local total=#players
local count=math.floor(total/2)
if total==2 then
ag()
end
if total==2 or T()or(aR~=nil and aR.play=="chase")then
count=math.max(1,math.floor(total*O.CHASER_SHARE+0.5))
end
count=math.max(1,math.min(total-1,count))
local bb=OF.gamemodes.deal_it(players,count,false)
OF.teams.set_sides_on(true)
for _,entry in ipairs(players)do
local red=bb[entry.localIndex]==true
OF.gamemodes.set_role(entry.localIndex,red and N or G)
OF.util.publish_row(entry.localIndex,P,nil)
OF.util.publish_row(entry.localIndex,"ofTeam",red and ai or aC)
end
S.tally={}
S.said=nil
OF.util.publish(X,"")
end
function mode.caught_role(av)
OF.util.publish_row(av,P,nil)
if OF.util.is_host()then
OF.util.publish_row(av,"ofTeam",az(G))
end
return G
end
function mode.late_join(al)
local bx,bp=#OF.gamemodes.with_role(N),#OF.gamemodes.with_role(G)
local role=(not T()and bx<bp)and N or G
OF.gamemodes.set_role(al,role)
OF.util.publish_row(al,P,nil)
if OF.util.is_host()then
OF.util.publish_row(al,"ofTeam",az(role))
end
return role
end
function mode.on_start()
mode.sideNames=T()and aQ or nil
S.tick,S.prog,S.camp,S.safeUntil=0,{},{},{}
S.seen,S.lastScore,S.wasFrozen,S.hostNoSide={},nil,false,false
OF.util.publish_row(0,"ofScore",0)
end
function mode.side_place(bz)
local place=OF.gamemodes.round_place()
if place==nil then
local np=gNetworkPlayers[0]
if np==nil or not np.currAreaSyncValid then return nil end
place={level=np.currLevelNum,area=np.currAreaIndex}
end
local points=OF.gamemodes.surveyed_list(place,"points",3)
if points==nil or points[1]==nil then return nil end
local at=bz==ai and points[1]or(points[2]or points[1])
return{x=at.x,y=at.y,z=at.z,level=place.level,area=place.area}
end
function mode.on_tag(U,R)
if not OF.util.is_host()then return false end
if OF.gamemodes.current()~=mode then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if U==nil or R==nil or U==R then return false end
if not aq(U,R)then return false end
if ad(R)~=0 or J(U)then return false end
if not OF.util.can_play(U)or not OF.util.can_play(R)then return false end
if(tonumber(OF.gamemodes.since_start())or 0)<O.OPENING_SECONDS then return false end
local a6=OF.gamemodes.distance(U,R)
if a6~=nil and a6>O.TAG_FAR then return false end
OF.util.publish_row(R,P,1)
S.prog[R],S.camp[R],S.safeUntil[R]=0,0,nil
aD(U,"f")
if OF.util.asks(OF.lobbytalk,"feed")then OF.lobbytalk.feed(U,R)end
return true
end
function mode.on_claim(bd,what)
if what~="fell"or not OF.util.is_host()then return false end
if not J(bd)then return false end
OF.util.publish_row(bd,P,O.SAFE)
S.prog[bd],S.camp[bd],S.safeUntil[bd]=0,0,S.tick+O.SAFE_FRAMES
return true
end
OF.gamemodes.hook("frosttag",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if J(0)then OF.gamemodes.claim("fell")end
end)
local function bf(bg,by,bh)
OF.util.publish_row(bg,P,O.SAFE)
S.prog[bg],S.camp[bg],S.safeUntil[bg]=0,0,S.tick+O.SAFE_FRAMES
if by~=nil and not bh then
aD(by,"t")
if OF.util.asks(OF.lobbytalk,"feed")then OF.lobbytalk.feed(by,bg,2)end
end
end
local function a1(entry,need)
local li=entry.localIndex
local ah,aS,am=0,nil,nil
local aA=0
for _,other in ipairs(OF.gamemodes.participants())do
local lj=other.localIndex
if lj~=li and OF.util.can_play(lj)and not J(lj)then
local d=OF.gamemodes.distance(li,lj)
if d~=nil then
if OF.gamemodes.role(lj)==OF.gamemodes.role(li)then
if d<=O.THAW_REACH then
ah=ah+1
if am==nil or d<am then aS,am=lj,d end
end
elseif aq(lj,li)and d<=O.CAMP_REACH then
aA=aA+1
end
end
end
end
local ap=S.prog[li]or 0
if ah>0 then
ap=ap+math.min(O.RESCUE_TOP,1+O.RESCUE_BOOST*(ah-1))
else
ap=math.max(0,ap-O.RESCUE_DECAY)
end
S.prog[li]=ap
if ah==0 and aA>0 then
S.camp[li]=(S.camp[li]or 0)+1
else
S.camp[li]=math.max(0,(S.camp[li]or 0)-2)
end
if ap>=need then
bf(li,aS,false)
elseif(S.camp[li]or 0)>=O.CAMP_FRAMES then
bf(li,nil,true)
else
local step=1+math.floor(OF.util.clamp(ap/need,0,0.999)*(O.ICE_MAX-1))
if step~=ad(li)then OF.util.publish_row(li,P,step)end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
S.tick=S.tick+1
local aX,aJ=ae(N),ae(G)
if#aX==0 then
if not OF.oneall.role_gone(N)then return end
OF.gamemodes.abandon(T()and"The last chaser left."or"The red side left.")
return
end
if#aJ==0 then
if not OF.oneall.role_gone(G)then return end
OF.gamemodes.abandon(T()and"Every runner left."or"The blue side left.")
return
end
local need=aP()
for _,bA in ipairs({aX,aJ})do
for _,entry in ipairs(bA)do
local a2=entry.localIndex
if J(a2)then
a1(entry,need)
elseif ay(a2)then
if S.safeUntil[a2]==nil then S.safeUntil[a2]=S.tick+O.SAFE_FRAMES end
if S.tick>=S.safeUntil[a2]then
OF.util.publish_row(a2,P,nil)
S.safeUntil[a2]=nil
end
end
end
end
aI()
local function aw(list)
for _,entry in ipairs(list)do
if not J(entry.localIndex)then return false end
end
return true
end
local function names(list)
local out={}
for _,entry in ipairs(list)do
if entry.np~=nil then out[#out+1]=entry.np.name end
end
return out
end
local aK=aw(aJ)
local aT=not T()and aw(aX)
if aK and aT then
OF.gamemodes.finish("Every player is frozen - the round is level.")
elseif aK then
OF.gamemodes.finish(T()and"Every runner is frozen - the chasers win."
or"Every blue is frozen - red wins.",{names=names(aX)})
elseif aT then
OF.gamemodes.finish("Every red is frozen - blue wins.",{names=names(aJ)})
end
end
function mode.still_winnable()
return#ae(N)>0 and#ae(G)>0
end
local function aa(list)
local n=0
for _,entry in ipairs(list)do
if J(entry.localIndex)then n=n+1 end
end
return n
end
function mode.on_timeout()
local aY,ax=ae(N),ae(G)
local function names(list)
local out={}
for _,entry in ipairs(list)do
if entry.np~=nil then out[#out+1]=entry.np.name end
end
return out
end
if T()then
OF.gamemodes.finish("Time - the runners stayed free and win.",{names=names(ax)})
return
end
local aL=#ax>0 and aa(ax)/#ax or 0
local aE=#aY>0 and aa(aY)/#aY or 0
if aL>aE then
OF.gamemodes.finish("Time - red has more of blue on ice and wins.",{names=names(aY)})
elseif aE>aL then
OF.gamemodes.finish("Time - blue has more of red on ice and wins.",{names=names(ax)})
else
OF.gamemodes.finish("Time - the sides are level.")
end
end
function mode.terms()
return T()and"every runner frozen at once - a team-mate thaws"
or"every player of the other side frozen at once - a team-mate thaws"
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not J(0)then return end
m.forwardVel=0
m.vel.x,m.vel.z=0,0
local a3=type(m.floorHeight)=="number"and m.pos.y<=m.floorHeight+30
if a3 then
m.vel.y=0
m.freeze=math.max(tonumber(m.freeze)or 0,3)
end
end
local function aM()
local me=gNetworkPlayers[0]
if me==nil then return end
local f,t=O.tally_of(me.globalIndex)
local total=f+t
if S.lastScore~=total then
S.lastScore=total
OF.util.publish_row(0,"ofScore",total)
end
end
local function a_(kind,word,sub)
if OF.util.asks(OF.hud,"banner")then OF.hud.banner(kind,OF.lang.t(word),sub and OF.lang.t(sub)or nil)end
end
local function aN()
for i=0,MAX_PLAYERS-1 do
local role=OF.gamemodes.role(i)
local now=(role==N or role==G)and OF.groups.same(i)and ad(i)or 0
local was=S.seen[i]or 0
local bi,aF=now>=1 and now<=O.ICE_MAX,was>=1 and was<=O.ICE_MAX
if bi and not aF then
if i==0 then
OF.gamemodes.cue("bad")
a_("out","FROZEN","A team-mate can thaw you")
else
local m=gMarioStates[i]
OF.gamemodes.cue("out",m~=nil and m.marioObj or nil,"ftice"..i)
end
elseif aF and now==O.SAFE then
if i==0 then
OF.gamemodes.cue("good")
a_("objective","THAWED","Safe for three seconds")
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
end
end
S.seen[i]=now
end
end
local function a4()
local shared=OF.util.asks(OF.powerups,"ice_block")and OF.util.asks(OF.powerups,"ice_break")
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local bD=gNetworkPlayers[i]
local on=m~=nil and bD~=nil and bD.connected and OF.groups.same_world(i)and J(i)
local aG=S.blocks[i]
if not on then
if aG~=nil then
S.blocks[i]=nil
if shared then
local bq=OF.util.asks(OF.gamemodes,"hears_round")and not OF.gamemodes.hears_round()
OF.powerups.ice_break(aG,true,bq)
end
if m~=nil and OF.util.asks(OF.powerups,"ice_light")then OF.powerups.ice_light(m,false)end
end
else
if aG==nil then
local bj=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
aG={frame=bj~=nil and bj.animFrame or nil,age=0}
S.blocks[i]=aG
end
if OF.util.asks(OF.powerups,"ice_light")then OF.powerups.ice_light(m,true)end
local bk=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if bk~=nil and aG.frame~=nil then bk.animFrame=aG.frame end
if shared then
local size=OF.powerups.ice_size_for(i)
OF.powerups.ice_block(aG,m.pos.x,m.pos.y,m.pos.z,size[1],size[2])
end
end
end
end
local function aH()
for i,bE in pairs(S.blocks)do
S.blocks[i]=nil
if OF.util.asks(OF.powerups,"ice_break")then OF.powerups.ice_break(bE,false,true)end
local m=gMarioStates[i]
if m~=nil and OF.util.asks(OF.powerups,"ice_light")then OF.powerups.ice_light(m,false)end
end
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not OF.util.round_screen()then
aH()
return
end
aN()
a4()
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local role=OF.gamemodes.role(0)
if role~=N and role~=G then return end
aM()
if not J(0)and S.wasFrozen then
local m=gMarioStates[0]
if m~=nil then m.freeze=0 end
end
S.wasFrozen=J(0)
end
local function ao()
local best,aO=nil,nil
local mine=OF.gamemodes.role(0)
if J(0)then return nil end
for _,entry in ipairs(OF.gamemodes.with_role(mine))do
local br=entry.localIndex
if br~=0 and J(br)then
local d=OF.gamemodes.distance(0,br)
if d~=nil and d<=O.THAW_REACH and(aO==nil or d<aO)then best,aO=br,d end
end
end
return best
end
O.nearest_ice=ao
function mode.targets(bl)
local _=bl
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local mine=OF.gamemodes.role(0)
if(mine~=N and mine~=G)or J(0)then return nil end
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(mine))do
local bB=entry.localIndex
local m=gMarioStates[bB]
if bB~=0 and J(bB)and m~=nil and m.pos~=nil and entry.np~=nil then
list[#list+1]={id="ice:"..entry.np.globalIndex,
pos={x=m.pos.x,y=m.pos.y,z=m.pos.z},
tone=az(mine),label=OF.lang.t("Thaw"),priority=70,
compass="offscreen",ring={radius=O.THAW_REACH}}
end
end
if#list==0 then return nil end
return list
end
local function aB()
local a7=OF.hud
if a7==nil or not OF.util.asks(a7,"arc")or not OF.util.asks(OF.util,"project_seen")then return end
local mine=OF.gamemodes.role(0)
for _,entry in ipairs(OF.gamemodes.with_role(mine))do
local bn=entry.localIndex
local m=gMarioStates[bn]
if bn~=0 and J(bn)and m~=nil and m.pos~=nil and OF.groups.same_world(bn)then
local sx,sy=OF.util.project_seen(nil,m.pos.x,m.pos.y+230,m.pos.z)
if sx~=nil then
local share=aj(bn)
a7.arc(sx,sy,26,1,5,"shade",140,28)
a7.arc(sx,sy,26,math.max(share,0.04),5,"accent",235,28)
end
end
end
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local role=OF.gamemodes.role(0)
if role~=N and role~=G then return end
local a0=OF.hud
if a0==nil then return end
aB()
if not OF.util.asks(a0,"state_line")then return end
if J(0)then
a0.state_line("ice",OF.lang.t("Frozen - a team-mate thaws you"),
{prio=90,tone="accent",urgent=true,meter=aj(0)})
elseif ay(0)then
a0.state_line("ice",OF.lang.t("Thawed - safe for a moment"),{prio=80,tone="good"})
else
local who=ao()
if who~=nil then
local bF=gNetworkPlayers[who]
a0.state_line("ice",OF.lang.fill("Thawing @",bF~=nil and bF.name or"?"),
{prio=75,tone="good",meter=aj(who)})
end
end
end
function mode.cluster()
local bo,a8=OF.gamemodes.with_role(N),OF.gamemodes.with_role(G)
local most=math.max(#bo,#a8,1)
return OF.gamemodes.side_cluster(function(key)
return key==ai and aa(a8)or aa(bo)
end,most)
end
function mode.cleanup()
aH()
mode.sideNames=nil
S.tick,S.prog,S.camp,S.safeUntil,S.tally=0,{},{},{},{}
S.seen,S.lastScore,S.wasFrozen,S.said={},nil,false,nil
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil then m.freeze=0 end
OF.gamemodes.every_seat(function(i)OF.util.publish_row(i,P,nil)end)
if OF.util.is_host()then OF.util.publish(X,nil)end
return true
end
function O.forget_tally(i)
local bC=gNetworkPlayers[i]
if bC~=nil and S.tally[bC.globalIndex]~=nil then
S.tally[bC.globalIndex]=nil
S.said=nil
end
end
function mode.afk_waits(aZ)
return J(aZ)
end
mode.contract={
syncKeys={"ofM_FtTally"},
death="engine",
respawn="world",
late="play",
afk=false,
teamScore=true,
leaves=function(i,why)
OF.util.publish_row(i,P,nil)
S.prog[i],S.camp[i],S.safeUntil[i]=nil,nil,nil
O.forget_tally(i)
return i,why
end,
endStats={"Freezes","Thaws"},
controls={},
rules="A touch from the other side freezes you in ice, a free team-mate beside you thaws you. A side wins when everybody on the other side is frozen at once. Two players: one chaser, one runner - a touch wins, or the runner at the clock.",
}
function mode.end_stat(key,i)
local bG=gNetworkPlayers[i]
if bG==nil then return nil end
local f,t=O.tally_of(bG.globalIndex)
if key=="Freezes"then return f end
if key=="Thaws"then return t end
return nil
end
OF.gamemodes.register(mode)
