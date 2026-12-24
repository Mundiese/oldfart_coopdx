OF=OF or{}
local G="hunting"
local U=5
local ab=45
local aH=60
local aB=20
local aN=10
local O="ofM_WantedIs"
local P="ofM_WantedLeft"
local aD="ofM_WantedBy"
local ae="ofM_WantedSeq"
local aj="ofM_WantedTo"
local aO={O,P,aD,ae,aj}
local J=nil
local aa=nil
local N=nil
local ag=0
local ad=nil
local mode={
key="wanted",
spreadOpening=true,
bonking=true,
name="Most Wanted",
blurb="one player is wanted - the first to punch them scores",
how="One player's name goes up on the poster.\n"
.."The first to punch, kick or pound them scores a point.\n"
.."Last out the poster's clock and the point is yours.\n"
.."Then a new name goes up - everybody gets a turn.\n"
.."First to the target wins, or the most points at the clock.",
aims={[G]="Punch whoever is wanted first. Wanted? Get away."},
aimInLine=true,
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
{level=LEVEL_COTMC,area=1},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},
},
room={rules={interactions=PLAYER_INTERACTIONS_PVP}},
target={name="points to win",
asks="Points to win",
default=U,min=3,max=10,step=1},
boardTitle="Points",
defaultLimit=240,
music=SEQ_EVENT_POWERUP,
teams=false,
}
local function R()
return OF.util.optional("get_global_timer",0)or 0
end
local function al()
local value=gGlobalSyncTable[aj]
if type(value)~="number"or value<=0 then return U end
return value
end
local function am(aI)
local row=gPlayerSyncTable[aI]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function aw()
return OF.gamemodes.with_role(G)
end
function mode.clock_for(players)
players=players or 0
return math.max(aN,math.min(aB,aB-math.max(0,players-4)))
end
local function T()
local g=gGlobalSyncTable[O]
if type(g)~="number"then return nil end
return OF.util.local_from_global(g)
end
local ao={id="wanted",label="wanted",tone="hunter",
priority=90,compass="offscreen"}
local aJ={ao}
function mode.targets(aT)
local _=aT
local who=T()
if who==nil or who==0 then return nil end
ao.player=who
return aJ
end
local ah={}
local ap=nil
local aA=0
local function aq(entry)
local a1=entry~=nil and entry.np or nil
local g=a1~=nil and("g"..tostring(a1.globalIndex))or nil
local key=OF.util.asks(OF.gamemodes,"deal_key")and OF.gamemodes.deal_key(entry)or g
return key,g
end
local function aE(had,entry)
local key,g=aq(entry)
return(key~=nil and had[key]==true)or(g~=nil and had[g]==true)
end
local function av(seed,turn,aG)
local x=((seed or 0)*31+(turn or 0)*7919+(aG or 0)*104729+1)
%2147483647
if x<=0 then x=x+2147483646 end
x=(x*48271)%2147483647
x=(x*48271)%2147483647
return x
end
mode.bag_order=av
function mode.next_wanted(list,had,aU,seed,turn)
local ak={}
for _,entry in ipairs(list or{})do
if not aE(had,entry)then ak[#ak+1]=entry end
end
if#ak==0 then
for k in pairs(had)do had[k]=nil end
for _,entry in ipairs(list or{})do
local key,g=aq(entry)
if#list<2 or(key~=aU and g~=aU)then ak[#ak+1]=entry end
end
end
table.sort(ak,function(a,b)
local ga,gb=a.np.globalIndex,b.np.globalIndex
local oa,ob=av(seed,turn,ga),av(seed,turn,gb)
if oa~=ob then return oa<ob end
return ga<gb
end)
return ak[1]
end
function mode.forget_turns()
ah,ap,aA={},nil,0
end
local function aC()
local list={}
for _,entry in ipairs(aw())do
if OF.util.can_play(entry.localIndex)and entry.np~=nil then table.insert(list,entry)end
end
if#list<2 then
OF.util.publish(O,nil)
aa=R()+aH
return false
end
local seed=OF.util.asks(OF.gamemodes,"round_seed")and OF.gamemodes.round_seed()or 0
local entry=mode.next_wanted(list,ah,ap,seed,aA)
if entry==nil then return false end
aA=aA+1
local key,g=aq(entry)
if key~=nil then ah[key]=true end
if g~=nil then ah[g]=true end
ap=key or g
local now=R()
J,aa=now,nil
N=now+ab+mode.clock_for(#list)*30
OF.util.publish(O,entry.np.globalIndex)
OF.util.publish(P,mode.clock_for(#list))
return true
end
mode.name_next=aC
function OF.gm_wanted_read_seq(value)
if type(value)=="number"then return value,nil end
if type(value)~="string"then return 0,nil end
local seq,by=string.match(value,"^(%d+):(%-?%d+)$")
if seq==nil then return 0,nil end
return tonumber(seq),tonumber(by)
end
local function aR(ay)
local seq=OF.gm_wanted_read_seq(gGlobalSyncTable[ae])
OF.util.publish(ae,(seq+1)..":"..tostring(ay))
OF.util.publish(aD,ay)
OF.util.publish(O,nil)
OF.util.publish(P,nil)
J,N=nil,nil
aa=R()+aH
end
mode.target.auto=function(n)
if n>=13 then return 3 end
if n>=9 then return 4 end
return 5
end
function mode.setup(players,ax)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(aj,OF.gamemodes.auto_target(mode,players,
{target=(ax~=nil and ax.target)or U,
targetNamed=ax~=nil and ax.targetNamed}))
end
local function aF()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then mode.forget_turns()end
J,N=nil,nil
aa=R()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then OF.util.publish(ae,0)end
OF.util.publish(aD,nil)
OF.util.publish(O,nil)
OF.util.publish(P,nil)
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
aF()
end
mode.leadPin={
keys=function()return{OF.shooter.SPAWN_KEY}end,
run=function()OF.shooter.publish_ffa_points(G)end,
take=function()aF()end,
}
function mode.on_start()
ag,ad=(OF.gm_wanted_read_seq(gGlobalSyncTable[ae])),nil
end
function mode.late_join(aK)
OF.gamemodes.set_role(aK,G)
return G
end
mode.seat={
take=function(aL)
local g=OF.gamemodes.global_of(aL)
if g~=nil then ah["g"..tostring(g)]=nil end
return nil
end,
}
mode.had_turn_of=function(entry)return aE(ah,entry)end
local function aM(az,aP,aY)
if az==nil or aP==nil then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.is_host()then return end
local wanted=T()
if wanted==nil or aP.playerIndex~=wanted then return end
if OF.gamemodes.role(az.playerIndex)~=G then return end
if J==nil or R()-J<ab then return end
local a_=gNetworkPlayers[az.playerIndex]
if a_==nil or not a_.connected then return end
local aQ=tostring(gGlobalSyncTable[O])..":"..tostring(J or 0)
OF.gamemodes.contest("wanted"..aQ,a_.globalIndex,OF.gamemodes.tag_stamp(),function(aV)
if tostring(gGlobalSyncTable[O])..":"..tostring(J or 0)~=aQ then return end
aR(aV)
end)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local now=R()
local wanted=T()
if gGlobalSyncTable[O]~=nil and(wanted==nil
or not gNetworkPlayers[wanted].connected
or OF.gamemodes.role(wanted)~=G
or not OF.util.can_play(wanted))then
OF.util.publish(O,nil)
J,N,aa=nil,nil,now
wanted=nil
end
if wanted==nil and aa~=nil and now>=aa then
aC()
elseif wanted~=nil and N~=nil then
local ai=N-now
if J~=nil then ai=math.min(ai,N-(J+ab))end
local left=math.max(0,math.ceil(ai/30))
if left~=gGlobalSyncTable[P]then OF.util.publish(P,left)end
local aW="wanted"..tostring(gGlobalSyncTable[O])..":"..tostring(J or 0)
if now>=N and OF.gamemodes.contests[aW]==nil then
aR(gNetworkPlayers[wanted].globalIndex)
end
end
local target=al()
for _,entry in ipairs(aw())do
local points=am(entry.localIndex)
if points>=target and entry.np~=nil then
OF.gamemodes.finish((points==1 and"@ scored 1 point and won."or"@ scored @ points and won."),
entry.np.name,entry.np.name,tostring(points))
return
end
end
end
local function X(a4)
local seq,by=OF.gm_wanted_read_seq(gGlobalSyncTable[ae])
if seq<ag then ag=seq end
if seq>ag then
ag=seq
if by==a4.globalIndex and OF.gamemodes.role(0)==G then
OF.util.publish_row(0,"ofScore",am(0)+1)
OF.gamemodes.cue("good")
end
end
end
mode.take_my_points=X
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local a2=gNetworkPlayers[0]
if a2~=nil then X(a2)end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local np=gNetworkPlayers[0]
if np==nil then return end
local wanted=gGlobalSyncTable[O]
if wanted~=ad then
ad=wanted
if wanted~=nil and OF.util.asks(OF.hud,"banner")then
local li=OF.util.local_from_global(wanted)
local who=li~=nil and gNetworkPlayers[li]~=nil and gNetworkPlayers[li].name or nil
OF.hud.banner("objective",OF.lang.t(wanted==np.globalIndex and"YOU ARE WANTED"or"NEW TARGET"),
wanted~=np.globalIndex and who~=nil and OF.util.name_safe(who)or nil,{quiet=true})
end
if wanted==np.globalIndex then
OF.gamemodes.cue("hazard")
local m=gMarioStates[0]
if m~=nil then m.invincTimer=math.max(m.invincTimer or 0,ab)end
elseif wanted~=nil then
OF.gamemodes.cue("chime")
end
end
X(np)
end
function mode.still_winnable()
return#aw()>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or most at the clock",tostring(al()))
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(aw(),
function(entry)return am(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody scored.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points.",names[1],names[1])
end
end
local aZ=5
function mode.line_for(wanted,left,name)
left=tonumber(left)
if wanted==0 then
return OF.lang.t("You are wanted"),"bad",left~=nil and math.floor(left)or nil
elseif wanted~=nil then
return OF.lang.fill("Wanted @",OF.util.display_name(name or"?",12)),"target",
(left~=nil and left<=aZ)and math.floor(left)or nil
end
return nil
end
function mode.hud()
local wanted=T()
local a3=wanted~=nil and gNetworkPlayers[wanted]or nil
local text,a0,aX=mode.line_for(wanted,gGlobalSyncTable[P],a3~=nil and a3.name or nil)
if text~=nil and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("poster",text,{prio=wanted==0 and 85 or 50,tone=a0,
urgent=wanted==0,figure=aX})
end
end
function mode.cleanup()
if OF.util.is_host()then
for _,aS in ipairs(aO)do
OF.gamemodes.publish(aS,nil)
end
OF.util.publish("ofM_ShootAt",nil)
end
J,aa,N=nil,nil,nil
ag,ad=0,nil
mode.forget_turns()
return true
end
mode.on_tag=function(a,v)
return aM(gMarioStates[a],gMarioStates[v])
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch the wanted player")})
end
mode.contract={
syncKeys={"ofM_WantedBy","ofM_WantedIs","ofM_WantedLeft","ofM_WantedSeq","ofM_WantedTo"},
death="fake",
respawn="ffa",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Points"},
controls={
{button="B",text="Punch"},
{button="A",text="Jump"},
},
rules="One player is wanted at a time. The first to punch, kick or pound them scores; outlast the poster's clock and the point is theirs.",
}
function mode.end_stat(key,i)
if key=="Points"then return OF.util.score(i)end
return nil
end
OF.gamemodes.register(mode)
