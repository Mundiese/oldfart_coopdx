OF=OF or{}
local ao="ofBountyAt"
local aM="ofBountyTo"
local ax="ofBountySeq"
local ai="ofM_BountyTarget"
local G="fighting"
local ap=160
local az=30*30
local aJ=10
local aj=3
local aF=2500
local O=65
local aN={red=1,blue=2,green=3,yellow=4}
local aG={[1]="red",[2]="blue",[3]="green",[4]="yellow"}
local mine={}
local R={}
local ad=0
local ae=0
local ak={}
local aO=3
local P={}
local T=false
local U=nil
local function aQ(aL)
local row=gPlayerSyncTable[aL]
return(row~=nil and tonumber(row.ofScore))or 0
end
local function J()
local value=gGlobalSyncTable[ai]
if type(value)~="number"or value<=0 then return O end
return value
end
local function aE(list)
local parts={}
for _,t in ipairs(list)do
parts[#parts+1]=string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f",t.n,t.x,
t.y,t.z,t.level or 0,t.area or 1,t.side or 0)
end
return table.concat(parts,";")
end
local function aa(text)
local out={}
if type(text)~="string"or text==""then return out end
for piece in string.gmatch(text,"[^;]+")do
local n,x,y,z,level,area,a0=piece:match(
"^(%-?%d+) (%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+) (%-?%d+) (%-?%d+) (%-?%d+)$")
if n~=nil then
out[#out+1]={n=tonumber(n),x=tonumber(x),y=tonumber(y),
z=tonumber(z),level=tonumber(level),area=tonumber(area),
side=aG[tonumber(a0)]}
end
end
return out
end
local function X()
OF.util.publish_row(0,ao,aE(mine))
end
local function aR(entry)
if OF.gamemodes.role(entry.localIndex)~=G then return false end
if not OF.util.can_play(entry.localIndex)then return false end
local m=gMarioStates[entry.localIndex]
if m==nil or m.pos==nil then return false end
if OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)then return false end
return OF.util.action_group(m.action)~=OF.util.action_group(ACT_GROUP_CUTSCENE)
end
local mode={
key="bounty",
tagRule="shooter",
noLeaderMark=true,
name="Kill Confirmed",
blurb="red against blue - take their tags to score, deny your own",
blurbTeams="red against blue - take their tags to score, deny your own",
how="Pick a class: two guns each.\n"
.."R fires, from the hip too; hold L to aim.\n"
.."The Pair of Jacks has no sights: L fires the left gun, R the right.\n"
.."100 health, back five seconds after the last hit.\n"
.."Y throws a grenade; B a flash bang that blinds.\n"
.."Every death drops a tag in the victim's colour.\n"
.."Take an enemy tag: kill confirmed, your side scores.\n"
.."Take your own side's tag: kill denied, nobody scores.\n"
.."A tag nobody takes is gone after 30 seconds.\n"
.."First side to the target wins; on the clock, the most.",
aims={[G]="Take their tags. Save your own side's."},
minPlayers=2,
sidesFrom=2,
teams="always",
fourSides=true,
sideHomes=true,
minPerSide=3,
spawnFlips=true,
kitFrom="shooter",
maps="surveyed",
surveyKeys={"points"},
spreadOpening=true,
room={sweep={"cannons"},rules={bubble=0,waterheal=1}},
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
noFriendlyFire=true,
shooterKit=true,
defaultLimit=240,
music=SEQ_LEVEL_BOSS_KOOPA,
target={auto=function(n)
return OF.util.clamp(OF.gamemodes.round_to(5*n+5,5),15,65)
end,
name="confirms to win",
min=10,max=100,step=5},
options={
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
local aI="How many confirmed kills win the round"
local aA="How many confirmed kills win - auto"
setmetatable(mode.target,{__index=function(target,field)
if field~="default"and field~="asks"then return nil end
local auto=OF.gamemodes==nil or OF.gamemodes.targetChoice==nil
or OF.gamemodes.targetChoice[mode.key]==nil
if field=="asks"then return auto and aA or aI end
if not(OF.gamemodes~=nil and OF.util.asks(OF.gamemodes,"participants"))then
return O
end
return target.auto(math.max(1,#OF.gamemodes.participants()))
end})
mode.TAG_LIFE,mode.TAG_RANGE,mode.TAG_ARM=az,ap,aJ
mode.pack_tags,mode.unpack_tags=aE,aa
mode.target_confirms=J
function mode.setup(players,ag)
if ag~=nil then ag.target=OF.gamemodes.auto_target(mode,players,ag)end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(ai,math.floor(tonumber(ag~=nil
and ag.target)or O))
OF.util.report(OF.rules.lend("interactions","bounty",
PLAYER_INTERACTIONS_PVP))
end
function mode.late_join(al)
if OF.teams.of(al)==OF.teams.NONE and OF.util.asks(OF.teams,"add_late")then
OF.teams.add_late(al)
end
OF.gamemodes.set_role(al,G)
return G
end
function mode.on_start()
mine,ad,ae,ak,U={},0,0,{},nil
P,T={},(tonumber(OF.gamemodes.elapsed())or 0)<mode.FROM_START
OF.shooter.kit_start()
OF.util.publish_row(0,ao,"")
OF.util.publish_row(0,aM,nil)
OF.util.publish_row(0,ax,0)
OF.util.publish_row(0,"ofScore",0)
end
function mode.team_home(a1)
return OF.shooter.side_point(a1)
end
function mode.death_place(from)
return OF.gamemodes.team_respawn(OF.teams.of(0),from,mode)
end
local function aP(floor)
return floor~=nil and(floor.type==SURFACE_DEATH_PLANE
or floor.type==SURFACE_VERTICAL_WIND)
end
function mode.note_ground(m)
if m==nil or m.pos==nil or m.floor==nil or aP(m.floor)then return end
if type(m.floorHeight)~="number"or m.pos.y>m.floorHeight+4 then return end
local np=gNetworkPlayers[0]
if np==nil then return end
U={x=m.pos.x,y=m.floorHeight,z=m.pos.z,
level=np.currLevelNum,area=np.currAreaIndex}
end
function mode.drop_tag(m)
if m==nil or m.pos==nil then return nil end
local a2=gNetworkPlayers[0]
local aV=aN[OF.teams.of(0)]
if a2==nil or aV==nil then return nil end
local x,z=m.pos.x,m.pos.z
local level,area=a2.currLevelNum,a2.currAreaIndex
local aq=OF.util.optional("find_floor_height",nil,x,m.pos.y+100,z)
local gx,gy,gz=OF.util.planet_ground(m.pos.x,m.pos.y,m.pos.z)
if gx~=nil then
x,aq,z=gx,gy,gz
elseif type(aq)~="number"or aq<m.pos.y-aF or aP(m.floor)then
local g=U
if g==nil or g.level~=level or g.area~=area then return nil end
x,aq,z=g.x,g.y,g.z
end
ad=ad+1
local tag={n=ad,x=x,y=aq,z=z,
level=level,area=area,side=aV,
frames=az,arming=aJ}
mine[#mine+1]=tag
while#mine>aj do table.remove(mine,1)end
X()
return tag
end
OF.gamemodes.hook("bounty",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G then return end
mode.drop_tag(m)
end)
local function ay(word,a3)
if not OF.util.asks(OF.hud,"banner")then return nil end
return OF.hud.banner("medal",OF.lang.t(word),nil,{tone=a3})
end
mode.medal=ay
local function av()
if#mine==0 then return end
if OF.gamemodes.stepped_out(0)then
mine={}
X()
return
end
local changed=false
for at=#mine,1,-1 do
local tag=mine[at]
tag.frames=tag.frames-1
if tag.arming>0 then tag.arming=tag.arming-1 end
local best,aH=nil,nil
if tag.arming<=0 then
for _,entry in ipairs(OF.util.connected_players())do
if aR(entry)then
local am=OF.gamemodes.distance_to_place(tag,entry.localIndex)
if am~=nil and am<=ap
and(aH==nil or am<aH)then
best,aH=entry,am
end
end
end
end
if best~=nil then
table.remove(mine,at)
changed=true
ae=ae+1
P[#P+1]=ae..":"..best.np.globalIndex
while#P>aO do table.remove(P,1)end
OF.util.publish_row(0,ax,mode.pack_gave(OF.packet_round(),P))
if best.localIndex==0 then
ay("DENIED","good")
OF.gamemodes.cue("good")
elseif OF.teams.same(0,best.localIndex)then
ay("DENIED","good")
else
ay("CONFIRMED","bad")
OF.gamemodes.cue("bad")
end
elseif tag.frames<=0 then
table.remove(mine,at)
changed=true
end
end
if changed then X()end
end
function mode.pack_gave(round,a4)
return tostring(round).."|"..table.concat(a4,";")
end
function mode.unpack_gave(value,round)
if type(value)~="string"then return nil end
local r,list=string.match(value,"^(%-?%d+)|(.*)$")
if r==nil or tonumber(r)~=round then return nil end
local out={}
for seq,to in string.gmatch(list,"(%d+):(%d+)")do
out[#out+1]={seq=tonumber(seq),to=tonumber(to)}
end
return out
end
local function ah()
local me=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or nil
local round=OF.packet_round()
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
if index~=0 then
local row=gPlayerSyncTable[index]
local aw=mode.unpack_gave(row[ax],round)
if aw~=nil and#aw>0 then
local aB=aw[#aw].seq
local ab=ak[index]
if ab==nil and not T then ab=aB end
ab=ab or 0
if aB<ab then ab=0 end
for _,ev in ipairs(aw)do
if ev.seq>ab and me~=nil and ev.to==me then
if OF.teams.same(0,index)then
ay("DENIED","good")
OF.gamemodes.cue("good")
else
OF.util.publish_row(0,"ofScore",aQ(0)+1)
ay("CONFIRMED","good")
end
end
end
if aB>ab then ab=aB end
ak[index]=ab
end
end
end
end
mode.hear_my_claims=ah
function mode.work_my_tags()av()return#mine end
mode.FROM_START=5
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
av()
ah()
OF.gamemodes.hear_sides(OF.teams.totals())
end
local players=OF.util.connected_players()
if next(R)~=nil then
local aK={}
for _,entry in ipairs(players)do aK[entry.localIndex]=true end
for i in pairs(R)do
if not aK[i]then
R[i]=nil
for k=1,aj do OF.gamemodes.hide_token("bounty"..i.."_"..k)end
end
end
end
for _,entry in ipairs(players)do
local tags={}
if OF.util.can_play(entry.localIndex)then
tags=aa(gPlayerSyncTable[entry.localIndex][ao])
end
for k=1,aj do
local name="bounty"..entry.localIndex.."_"..k
local tag=tags[k]
if tag==nil then
OF.gamemodes.hide_token(name)
else
local model=E_MODEL_YELLOW_COIN
if tag.side=="blue"then model=E_MODEL_BLUE_COIN
elseif tag.side=="red"then model=E_MODEL_RED_COIN
elseif tag.side=="green"then model=E_MODEL_1UP end
local a5,a6,a7=OF.util.lift_point(tag.x,tag.y,tag.z,40)
local at={x=a5,y=a6,z=a7,level=tag.level,area=tag.area}
if OF.gamemodes.in_place_room(at)then
OF.gamemodes.show_token(name,model,at,nil,nil,true)
R[entry.localIndex]=true
else
OF.gamemodes.hide_token(name)
end
end
end
end
end
function mode.may_attack(aS,aW)
local _=aS
local _v=aW
return false
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
mode.note_ground(m)
OF.shooter.work_the_kit(m)
end
local N={}
local aC={}
function mode.targets(aX)
local _=aX
for i=#N,1,-1 do N[i]=nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local aY=OF.teams.of(0)
for _,entry in ipairs(OF.util.connected_players())do
if OF.util.can_play(entry.localIndex)and entry.np~=nil then
for _,tag in ipairs(aa(gPlayerSyncTable[entry.localIndex][ao]))do
if tag.side~=nil and OF.gamemodes.in_place_room(tag)then
local aT=#N+1
local t=aC[aT]or{}
aC[aT]=t
local aZ=tag.side==aY
t.id="tag:"..entry.np.globalIndex..":"..tag.n
t.pos={x=tag.x,y=tag.y,z=tag.z}
t.tone=tag.side
t.label=aZ and OF.lang.t("Deny")or OF.lang.t("Confirm")
t.priority=aZ and 65 or 70
t.compass="offscreen"
t.ring={radius=ap}
N[aT]=t
end
end
end
end
if#N==0 then return nil end
return N
end
function mode.hud()
if#mine>0 and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("tag",OF.lang.t("Tag down"),{prio=60,tone="warn"})
end
OF.shooter.kit_hud()
end
function mode.cluster()
local out=OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,
J())
if OF.util.asks(OF.shooter,"with_pips")then return OF.shooter.with_pips(out)end
return out
end
function mode.pauseControls()
return OF.shooter.kit_controls(mode)
end
function mode.pauseRows()
if OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
function mode.host_update()
local target=J()
for _,a_ in ipairs(OF.teams.LIST)do
if OF.teams.score(a_.key)>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(a_))
return
end
end
end
function mode.still_winnable()
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
return true
end
local aD=nil
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.gamemodes.in_contention(entry.localIndex)then
local aU=OF.teams.of(entry.localIndex)
if aU==OF.teams.NONE then return true end
if aD==nil then
aD=aU
elseif aD~=aU then
return true
end
end
end
return false
end
function mode.on_timeout()
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
end
function mode.terms()
return OF.lang.fill("@ confirmed kills wins; a tag lasts @ seconds",
tostring(J()),tostring(math.floor(az/30)))
end
function mode.cleanup()
OF.rules.give_back("interactions","bounty")
OF.shooter.kit_stop()
mine,ad,ae,ak,U={},0,0,{},nil
P,T={},false
OF.gamemodes.every_seat(function(i)
for k=1,aj do OF.gamemodes.hide_token("bounty"..i.."_"..k)end
end)
R={}
OF.util.publish_row(0,ao,nil)
OF.util.publish_row(0,aM,nil)
OF.util.publish_row(0,ax,nil)
if OF.util.is_host()then OF.util.publish(ai,nil)end
end
mode.target_now=J
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.contract={
syncKeys={"ofM_BountyTarget"},
death="fake",
respawn="team",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Score","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
{button="B",text="Flash bang"},
},
rules="Every death drops a tag. Take an enemy tag and your side scores; take your own side's and nobody does. First side to the target wins.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
if OF.shooter~=nil and OF.util.asks(OF.shooter,"lend_kit")then OF.shooter.lend_kit(mode)end
