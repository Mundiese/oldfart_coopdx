OF=OF or{}
OF.gungame=OF.gungame or{}
local J=OF.gungame
local G="playing"
J.LADDER={
"pistol","mpistol","revolver","jacks","smg",
"drumsmg","dbarrel","shotgun","burst","ar",
"quarrel","pike","dmr","autoshot","lmg",
"sniper","hmg","up_ar","up_lmg","up_hmg",
}
J.RUNGS=#J.LADDER
J.DONE=J.RUNGS+1
J.FROM_START=5
local O={rung=1,dealt=false,demote=false,seen={},flashAt=-9999,flashDir=0}
J.state=O
local function R()
return OF.util.optional("get_global_timer",0)or 0
end
local function T(aj)
local row=gPlayerSyncTable[aj]
local v=row~=nil and tonumber(row.ofScore)or nil
if v==nil or v~=v then return 1 end
return math.floor(OF.util.clamp(v,1,J.DONE))
end
J.rung_of=T
function J.gun_at(aE)
return J.LADDER[math.floor(OF.util.clamp(aE or 1,1,J.RUNGS))]
end
function J.gun_name(aF)
local key=J.gun_at(aF)
local w=OF.arms~=nil and OF.arms.WEAPONS~=nil and OF.arms.WEAPONS[key]or nil
return w~=nil and w.name or key
end
local function ag()
return not OF.gamemodes.option_is("knife","plain")
end
local mode={
key="gungame",
name="Gun Game",
noGunDrops=true,
blurb="twenty guns, one kill each - the first kill with the last one wins",
how="Everybody starts with the pistol. No classes, no grenades.\n"
.."Every gun kill puts the next gun in your hands.\n"
.."Twenty guns, from the pistol to the heaviest gun.\n"
.."A kill with the twentieth gun wins the round.\n"
.."B is the knife - a stab drops your victim one gun, it never moves you up.\n"
.."R fires, hold L to aim; sprint with X on the run.\n"
.."The Pair of Jacks has no sights: L fires the left gun, R the right.\n"
.."On the clock the furthest player wins; level players share it.",
aims={[G]="Climb the ladder. A kill with the last gun wins."},
minPlayers=2,
teams=false,
caps={tiebreak=false},
tagRule="shooter",
noLeaderMark=true,
hackOk=true,
maps="surveyed",
openCourses=true,
roomsOut={{level=LEVEL_THI,area=1},{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=3}},
surveyKeys={"points"},
spreadOpening=true,
room={sweep={"cannons"},rules={bubble=0}},
armsKit=true,
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
shooterKit=true,
kitThrows=false,
shooterMoves=true,
defaultLimit=300,
music=SEQ_LEVEL_BOSS_KOOPA,
resultsBy="score",
options={
{key="knife",name="Knife kills",
help="what a stab does to the player it lands on",
choices={
{key="demote",name="one gun back",
help="the knifed player drops a rung - the usual round"},
{key="plain",name="no effect",
help="a stab moves nobody - only a gun kill climbs"},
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
{key="killcam",name="Kill cam",
help="the seconds before you went down, from their side",
choices={
{key="on",name="shown while you fall",
help="no extra wait - it plays through the death"},
{key="off",name="no kill cam",
help="you watch yourself fall, as before"},
}},
},
}
J.mode=mode
local classes={}
function mode.arms_class()
local r=math.floor(OF.util.clamp(O.rung,1,J.RUNGS))
local c=classes[r]
if c==nil then
c={key="gungame",name="Gun Game",primary=J.LADDER[r],move=1}
classes[r]=c
end
return c
end
function mode.kit_allows(kind)
local _=kind
return false
end
local function ab()
if not OF.util.asks(OF.arms,"arm")then return end
local hp=OF.arms.state~=nil and OF.arms.state.hp or nil
OF.arms.arm()
if type(hp)=="number"and hp>0 and OF.util.asks(OF.arms,"set_health")then OF.arms.set_health(hp)end
end
J.rearm=ab
local function N()
OF.util.publish_row(0,"ofScore",O.won and J.DONE or O.rung)
end
local function ak(word,sub,aG)
if not OF.util.asks(OF.hud,"banner")then return nil end
return OF.hud.banner("medal",word,sub,{tone=aG,quiet=true})
end
function J.climb()
if O.won then return O.rung end
if O.rung>=J.RUNGS then
O.won=true
N()
OF.gamemodes.cue("good")
return O.rung
end
O.rung=O.rung+1
O.flashAt,O.flashDir=R(),1
N()
ab()
OF.gamemodes.cue("good")
if O.rung==J.RUNGS then
ak(OF.lang.t("FINAL GUN"),OF.lang.t(J.gun_name(O.rung)),"accent")
else
ak(OF.lang.t("NEXT GUN"),OF.lang.t(J.gun_name(O.rung)),"good")
end
return O.rung
end
function J.fall_back()
if O.rung<=1 then return 1 end
O.rung=O.rung-1
O.flashAt,O.flashDir=R(),-1
N()
ak(OF.lang.t("KNIFED"),OF.lang.t(J.gun_name(O.rung)),"bad")
return O.rung
end
function mode.arms_killed(data)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if OF.gamemodes.role(0)~=G then return false end
local me=gNetworkPlayers[0]
if me==nil or data==nil or data.v==me.globalIndex then return false end
if data.c=="knife"then return true end
J.climb()
return true
end
function mode.arms_heard(data,av)
if data==nil or type(av)~="number"or av>0 then return end
if not ag()then return end
O.demote=OF.arms~=nil and tonumber(data.w)==OF.arms.KNIFE_W and R()or false
end
J.DEMOTE_FRAMES=300
OF.gamemodes.hook("gungame",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not O.demote then return end
local aC=type(O.demote)~="number"or R()-O.demote<=J.DEMOTE_FRAMES
O.demote=false
if aC then J.fall_back()end
end)
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
end
function mode.late_join(al)
OF.gamemodes.set_role(al,G)
return G
end
function mode.rejoin_fresh()
O.rung,O.won,O.demote=1,false,false
N()
ab()
end
function mode.on_start()
OF.shooter.kit_start()
if OF.util.asks(OF.terrain,"mode_fire")then OF.terrain.mode_fire()end
O.rung,O.won,O.demote,O.dealt,O.seen=1,false,false,false,{}
O.back=false
O.flashAt,O.flashDir=-9999,0
end
function mode.deal_latecomer()
if O.dealt then return false end
if OF.gamemodes.role(0)~=G then return false end
local ad=nil
if(tonumber(OF.gamemodes.elapsed())or 0)>=J.FROM_START then
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if entry.localIndex~=0 and OF.gamemodes.in_contention(entry.localIndex)then
local r=math.min(T(entry.localIndex),J.RUNGS)
if ad==nil or r<ad then ad=r end
end
end
end
O.rung=ad or 1
O.dealt=true
N()
ab()
return true
end
mode.seat={
score="rank",
take=function(am)
return math.min(T(am),J.RUNGS)
end,
give=function(ao,kept,aH)
if aH=="back"and tonumber(kept)~=nil then OF.gamemodes.seat_send(ao,kept)end
end,
}
function mode.take_back()
if O.back then return false end
local v=tonumber(OF.gamemodes.seat_back(0))
if v==nil then return false end
O.back=true
O.rung=math.floor(OF.util.clamp(v,1,J.RUNGS))
O.dealt=true
N()
ab()
return true
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
end
mode.leadPin={keys=function()return{OF.shooter.SPAWN_KEY}end}
function mode.death_place()
return OF.shooter.ffa_respawn_point()
end
function mode.may_attack(aw,az)
local _=aw
local _v=az
return false
end
local function U()
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local ap=entry.localIndex
local r=T(ap)
local was=O.seen[ap]
if was~=nil and was<J.RUNGS and r==J.RUNGS and ap~=0 and entry.np~=nil then
OF.notify.show(OF.lang.fill("@ is on the final gun",entry.np.name),"info")
end
O.seen[ap]=r
end
end
J.hear_final_guns=U
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
U()
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
mode.take_back()
mode.deal_latecomer()
OF.shooter.work_the_kit(m)
end
local function X()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if OF.gamemodes.in_contention(entry.localIndex)then list[#list+1]=entry end
end
return list
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local names={}
for _,entry in ipairs(X())do
if T(entry.localIndex)>=J.DONE then names[#names+1]=entry.np.name end
end
if#names==1 then
OF.gamemodes.finish("@ won with the last gun.",names[1],names[1])
elseif#names>1 then
table.sort(names)
OF.gamemodes.finish("@ players finished the ladder together and share the win.",{names=names},tostring(#names))
end
end
function mode.still_winnable()
return#X()>=1
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(X(),
function(entry)return math.min(T(entry.localIndex),J.RUNGS)end,false)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish("Time - @ players share the win on gun @.",{names=names},
tostring(#names),tostring(best))
else
OF.gamemodes.finish("Time - @ won on gun @.",names[1],names[1],tostring(best))
end
end
function mode.terms()
return OF.lang.fill("@ guns, one kill each - a kill with the last one wins",tostring(J.RUNGS))
end
function mode.target_now()
return J.RUNGS
end
function mode.standing(aq)
if not OF.util.can_play(aq)then return"AWAY"end
return nil
end
function mode.pauseControls()
return OF.shooter.kit_controls(mode)
end
function mode.cleanup()
OF.shooter.kit_stop()
if OF.util.is_host()then OF.util.publish("ofM_ShootAt",nil)end
O.rung,O.won,O.demote,O.dealt,O.seen=1,false,false,false,{}
O.back=false
O.flashAt,O.flashDir=-9999,0
return true
end
J.CARD={w=300,tick=11,gap=3,flash=24}
local P={rung=nil,figure="",of="",name="",nxt="",final=false}
local function ae(r)
if P.rung==r then return P end
P.rung=r
P.figure=string.format("%.0f",r)
P.of=OF.lang.fill("/ @",tostring(J.RUNGS))
P.name=OF.lang.t(J.gun_name(r))
P.final=r>=J.RUNGS
P.nxt=P.final and OF.lang.t("final gun - one kill wins")
or OF.lang.fill("next: @",OF.lang.t(J.gun_name(r+1)))
return P
end
J.card_words=ae
local aa={0,0,0}
local aA,ax={90,220,120},{235,70,70}
local function ay(x,y,r,now)
local C=OF.edge
local u=C.unit()
local K=J.CARD
local w,h=430*u,150*u
local aB=14*u
local aI=now-O.flashAt
local ah=C.ACC
if aI<K.flash then
local t=O.flashDir>0 and aA or ax
aa[1],aa[2],aa[3]=t[1],t[2],t[3]
ah=aa
end
C.begin(1,u)
C.para(x,y,w,h,aB,C.INK,0.92)
C.para_slice(x,y,w,h,aB,0,8*u,ah,1)
local Wd=ae(r)
C.numtag(Wd.figure,x+18*u,y+20*u,96*u,70*u,0.9*u,C.CHIP,Wd.final and C.ACC or C.PAPER,1,
10*u)
C.text(Wd.of,x+122*u,y+44*u,0.42*u,C.PAPER,0.7)
C.text(C.fit(Wd.name,0.5*u,w-200*u),x+186*u,y+30*u,0.5*u,C.PAPER,1)
C.text(C.fit(Wd.nxt,0.36*u,w-200*u),x+186*u,y+66*u,0.36*u,
Wd.final and C.ACC or C.PAPER,Wd.final and 1 or 0.7)
local ty,th=y+108*u,22*u
local aD=4*u
local tw=(w-40*u-aD*(J.RUNGS-1))/J.RUNGS
for i=1,J.RUNGS do
local tx=x+20*u+(i-1)*(tw+aD)
if i<r then
C.para(tx,ty+4*u,tw,th-4*u,4*u,C.PAPER,0.85)
elseif i==r then
C.para(tx,ty-4*u,tw,th+4*u,4*u,ah,1)
else
C.para(tx,ty+4*u,tw,th-4*u,4*u,i==J.RUNGS and C.ACC or C.PAPER,i==J.RUNGS and 0.5 or 0.18)
end
end
C.finish()
return h
end
function J.draw_card()
local ai=OF.hud
if ai==nil or not OF.util.asks(ai,"screen")then return false end
if OF.util.asks(ai,"blocked")and ai.blocked()then return false end
if OF.util.asks(OF.arms,"picking")and OF.arms.picking()then return false end
local sw,sh=ai.screen()
local _=sw
local now=R()
local r=math.min(O.rung,J.RUNGS)
local x,y=ai.MARGIN,math.floor(sh*0.30)
local h=ay(x,y,r,now)
if OF.util.asks(OF.util,"claim_card")then OF.util.claim_card(x,y,h+8)end
J.lastCard=r
return true
end
function mode.hud()
OF.shooter.kit_hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return end
J.draw_card()
if O.rung>=J.RUNGS and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("final",OF.lang.t("Final gun"),{prio=70,tone="accent",urgent=true})
end
end
mode.contract={
death="fake",
respawn="ffa",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Gun","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="B",text="Knife"},
{button="X",text="Sprint"},
},
rules="Every gun kill moves you to the next gun. A kill with the last gun wins the round.",
}
function mode.end_stat(key,i)
if key=="Gun"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
