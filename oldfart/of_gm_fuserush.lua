OF=OF or{}
OF.fuserush=OF.fuserush or{}
local fr=OF.fuserush
if OF.arms~=nil and type(OF.arms.MODES)=="table"then OF.arms.MODES.fuserush=true end
local G="playing"
local T="ofM_FuseTo"
local ab="ofFrStack"
local U="ofFrBoom"
fr.FUSE_SECONDS={normal=25,short=15,long=35}
fr.MAX_STACK=5
fr.PER_STACK={speed=0.05,reload=0.09,rate=0.04,sprint=0.2}
fr.BLAST_REACH=420
fr.WARN_SECONDS=10
fr.BOOM_GRACE_FRAMES=60
fr.DEFAULT_TARGET=25
fr.TARGET_PER_PLAYER=5
local F={fuse=nil,total=0,stack=0,seenSeq=0,seenBoom={},boomCount=0,
warnAt=nil,flashAt=-9999,boomAt=-9999,owed=nil}
fr.state=F
local function N()
return OF.util.optional("get_global_timer",0)or 0
end
local function ad(aj)
return OF.util.row_score(gPlayerSyncTable[aj])
end
local function J()
local want=gGlobalSyncTable[T]
if type(want)~="number"or want<=0 then return fr.DEFAULT_TARGET end
return math.floor(OF.util.clamp(want,5,100))
end
local function ah()
return(fr.FUSE_SECONDS[OF.gamemodes.option_now("fuse")]or fr.FUSE_SECONDS.normal)*30
end
local function aw(ak)
local row=gPlayerSyncTable[ak]
local v=row~=nil and tonumber(row[ab])or 0
if v~=v then return 0 end
return math.floor(OF.util.clamp(v,0,fr.MAX_STACK))
end
fr.stack_of=aw
local function ap(per)
return math.max(0.5,1-per*F.stack)
end
local mode={
key="fuserush",
name="Fuse Rush",
tagRule="shooter",
noLeaderMark=true,
blurb="every kill lights a fuse - keep killing, or you blow up",
blurbTeams="every kill lights a fuse - keep killing, or you blow up",
how="Pick a class: two guns each.\n"
.."R fires, hold L to aim; Y throws a grenade, X sprints.\n"
.."Your first kill lights a fuse on you.\n"
.."Every kill puts the fuse back to full and cranks you up:\n"
.."faster on your feet, quicker reloads, a quicker trigger.\n"
.."Five notches at most. A fuse that burns out blows you up -\n"
.."and everybody close to you with you.\n"
.."First to the count wins; on the clock, the most kills.",
aims={[G]="Keep killing. Your fuse is burning."},
minPlayers=2,
hackOk=true,
maps="surveyed",openCourses=true,
mapsFrom="shooter",
surveyKeys={"points"},
spreadOpening=true,
room={sweep={"cannons"},rules={bubble=0}},
cheatsGiven={sniper=function()return 2 end},
roundKills=true,
noFriendlyFire=true,
shooterKit=true,
kitFrom="shooter",
defaultLimit=300,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=true,
fourSides=true,
sideHomes=true,
minPerSide=3,
spawnFlips=true,
target={name="kills to win",
asks="How many kills win the round",
default=fr.DEFAULT_TARGET,
min=5,max=100,step=5},
options={
OF.gamemodes.SIDES_ROW,
{key="fuse",name="Fuse",
help="how long a fuse burns after your latest kill",
choices={
{key="normal",name="25 seconds",help="the usual rush"},
{key="short",name="15 seconds",help="no time to look for a fight - a nervous round"},
{key="long",name="35 seconds",help="space to breathe between kills"},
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
fr.mode=mode
mode.target.auto=function(n,teams)
if teams then
return math.floor(OF.util.clamp(OF.gamemodes.round_to(fr.TARGET_PER_PLAYER*n,5),20,100))
end
return math.floor(OF.util.clamp(OF.gamemodes.round_to(12+n,5),15,30))
end
function mode.arms_reload_scale()return ap(fr.PER_STACK.reload)end
function mode.arms_rate_scale()return ap(fr.PER_STACK.rate)end
function mode.arms_sprint_scale()return 1+fr.PER_STACK.sprint*F.stack end
function mode.arms_run_scale()return 1+fr.PER_STACK.speed*F.stack end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or F.stack<=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if m.action~=ACT_WALKING or(tonumber(m.intendedMag)or 0)<20 then return end
local share=OF.util.asks(OF.arms,"run_share")and OF.arms.run_share()or 1
local want=32*share
if m.forwardVel<want then m.forwardVel=math.min(want,m.forwardVel+2.5)end
end
local function aa()
OF.util.publish_row(0,ab,F.fuse~=nil and F.stack or 0)
end
local function al(word,sub,aF)
if not OF.util.asks(OF.hud,"banner")then return nil end
return OF.hud.banner("medal",word,sub,{tone=aF,quiet=true})
end
function fr.crank()
local total=ah()
if F.fuse==nil then
F.stack=1
al(OF.lang.t("FUSE LIT"),OF.lang.fill("@ seconds",tostring(math.floor(total/30+0.5))),"bad")
else
F.stack=math.min(fr.MAX_STACK,F.stack+1)
if F.stack>=fr.MAX_STACK and F.stack~=(F.cappedAt or 0)then
al(OF.lang.t("FULLY CRANKED"),nil,"accent")
else
al(OF.lang.t("CRANKED"),OF.lang.fill("level @",tostring(F.stack)),"good")
end
F.cappedAt=F.stack
end
F.fuse,F.total,F.warnAt,F.flashAt=total,total,nil,N()
aa()
OF.gamemodes.cue("good")
return F.stack
end
local function R()
F.owed=nil
if F.fuse==nil and F.stack==0 then return end
F.fuse,F.stack,F.warnAt,F.cappedAt=nil,0,nil,nil
aa()
end
fr.put_out=R
function fr.explode(m)
if m==nil or m.pos==nil then return false end
local me=network_global_index_from_local(0)
F.boomCount=F.boomCount+1
OF.util.publish_row(0,U,F.boomCount)
if OF.util.asks(OF.arms,"boom_picture")then OF.arms.boom_picture(m.pos.x,m.pos.y+60,m.pos.z)end
F.boomAt=N()
OF.shooter.set_off(m.pos.x,m.pos.y+40,m.pos.z,me,{reach=fr.BLAST_REACH})
if OF.shooter.put_down(me,false,"grenade")==true then
R()
else
F.fuse,F.owed=0,true
end
return true
end
local function O()
for i=1,MAX_PLAYERS-1 do
local row=gPlayerSyncTable[i]
local count=row~=nil and tonumber(row[U])or 0
if count~=count then count=0 end
local ae=F.seenBoom[i]
if ae~=nil and count<ae then ae=0 end
F.seenBoom[i]=count
local m=gMarioStates[i]
if ae~=nil and count>ae and m~=nil and m.pos~=nil and OF.groups.same_world(i)
and OF.util.asks(OF.arms,"boom_picture")then
OF.arms.boom_picture(m.pos.x,m.pos.y+60,m.pos.z)
end
end
end
fr.hear_the_blasts=O
OF.gamemodes.hook("fuserush",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
R()
end)
function mode.setup(players,az)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
local target=math.floor(tonumber(OF.gamemodes.auto_target(mode,players,
az or{target=fr.DEFAULT_TARGET}))or fr.DEFAULT_TARGET)
OF.util.publish(T,target)
return true
end
function mode.late_join(X)
if OF.teams.in_play()and OF.teams.of(X)==OF.teams.NONE
and OF.util.asks(OF.teams,"add_late")then
OF.teams.add_late(X)
end
OF.gamemodes.set_role(X,G)
return G
end
function mode.on_start()
OF.shooter.kit_start()
if OF.util.asks(OF.terrain,"mode_fire")then OF.terrain.mode_fire()end
F.fuse,F.total,F.stack,F.warnAt,F.cappedAt=nil,0,0,nil,nil
F.seenSeq,F.seenBoom,F.boomCount,F.flashAt=OF.shooter.kill_seq(),{},0,-9999
F.boomAt,F.owed=-9999,nil
OF.util.publish_row(0,"ofScore",0)
OF.util.publish_row(0,ab,0)
OF.util.publish_row(0,U,0)
end
function mode.team_home(aG)
if not OF.teams.in_play()then return nil end
return OF.shooter.side_point(aG)
end
function mode.death_place(from)
if OF.teams.in_play()then
return OF.gamemodes.team_respawn(OF.teams.of(0),from,mode)
end
return OF.shooter.ffa_respawn_point()
end
function mode.pin()
if OF.teams.in_play()then
OF.util.publish("ofM_ShootAt",nil)
return
end
OF.shooter.publish_ffa_points(G)
end
mode.leadPin={keys=function()return{OF.shooter.SPAWN_KEY}end}
function mode.may_attack(ax,aB)
local _=ax
local _v=aB
return false
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
O()
if OF.gamemodes.role(0)~=G then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
OF.shooter.work_the_kit(m)
local seq=OF.shooter.kill_seq()
if seq>F.seenSeq then
local n=seq-F.seenSeq
F.seenSeq=seq
OF.util.publish_row(0,"ofScore",ad(0)+n)
if not(OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(0))
and N()-(F.boomAt or-9999)>fr.BOOM_GRACE_FRAMES then
for _=1,n do fr.crank()end
end
end
if F.owed then
if OF.shooter.put_down(network_global_index_from_local(0),false,"grenade")==true
or(OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(0))then
R()
end
return
end
if F.fuse~=nil then
F.fuse=F.fuse-1
OF.gamemodes.cue("tick",nil,nil,math.ceil(F.fuse/30))
if F.fuse<=0 then fr.explode(m)end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local target=J()
if OF.teams.in_play()then
local top=0
for _,aH in ipairs(OF.teams.LIST)do
top=math.max(top,OF.teams.score(aH.key)or 0)
end
if top>=target then
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(OF.teams.leader()))
end
return
end
local aC=OF.gamemodes.first_home(OF.gamemodes.with_role(G),
function(entry)return ad(entry.localIndex)>=target end)
if aC~=nil then
OF.gamemodes.finish_home(aC,"@ won with @ kills.",
"@ players reached @ kills at once and share the win.",tostring(target))
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(G)>=2
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(OF.teams.leader()))
return
end
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(G),
function(entry)return ad(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody landed a shot.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"Time - a draw at 1 kill."or"Time - a draw at @ kills."),nil,tostring(best))
else
OF.gamemodes.finish((best==1 and"@ won with 1 kill."or"@ won with @ kills."),names[1],names[1],tostring(best))
end
end
function mode.terms()
return OF.lang.fill("first to @ kills - every kill lights or resets your fuse",tostring(J()))
end
mode.target_now=J
function mode.standing(am)
if not OF.util.can_play(am)then return"AWAY"end
return nil
end
function mode.cleanup()
OF.shooter.kit_stop()
R()
F.seenBoom,F.boomCount,F.seenSeq,F.flashAt={},0,0,-9999
OF.util.publish_row(0,U,nil)
if OF.util.is_host()then
OF.util.publish("ofM_ShootAt",nil)
OF.util.publish(T,nil)
end
return true
end
function mode.pauseControls()
return OF.shooter.kit_controls(mode)
end
function mode.pauseRows()
if OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
fr.CARD={w=300,h=96,flash=24,top=0.36}
local aq,ay={255,150,40},{255,240,170}
function fr.card_top(sh)
local aD=OF.hud
local ai=aD.MARGIN
if OF.util.asks(OF.util,"counters_bottom")then ai=math.max(aD.MARGIN,OF.util.counters_bottom(sh)+8)end
local ao=ai+(aD.FEED_LINES or 4)*30
return math.floor(math.max(sh*fr.CARD.top,ao+10))
end
local function av()
local P=OF.hud
if P==nil or not OF.util.asks(P,"screen")or F.fuse==nil then return false end
if OF.util.asks(P,"blocked")and P.blocked()then return false end
if OF.util.asks(OF.arms,"picking")and OF.arms.picking()then return false end
local _,aJ=P.screen()
local K=fr.CARD
local x,y=P.MARGIN,fr.card_top(aJ)
local now=N()
local left=math.max(0,F.fuse)/30
local share=F.total>0 and OF.util.clamp(F.fuse/F.total,0,1)or 0
local ag=left<=fr.WARN_SECONDS
local aE=ag and"red"or"accent"
local aI=now-F.flashAt<K.flash
P.plate(x,y,K.w,K.h,{lit=aI,strip=aE})
P.text(OF.lang.t("FUSE"),x+16,y+10,"caption","mute",230)
P.text(string.format("%.1f",left),x+16,y+24,"heading",ag and"red"or"ink",255)
local rx,ry,rw,rh=x+16,y+62,K.w-32,6
P.rect(rx,ry,rw,rh,"shade",180)
P.rect(rx,ry,rw*share,rh,aE,235)
local sx=rx+rw*share
local aA=(now%6<3)and 1 or 0.7
local size=(ag and 14 or 10)*aA
P.diamond(sx,ry+rh/2,size+4,aq,220)
P.diamond(sx,ry+rh/2,size,ay,255)
for n=1,fr.MAX_STACK do
local px=x+16+(n-1)*20
P.rect(px,y+76,14,8,n<=F.stack and"good"or"shade",n<=F.stack and 240 or 150)
end
if OF.util.asks(OF.util,"claim_card")then OF.util.claim_card(x,y,K.h+8)end
return true
end
function mode.hud()
OF.shooter.kit_hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return end
av()
if F.fuse~=nil and F.fuse<=fr.WARN_SECONDS*30 and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("fuse",OF.lang.t("Kill now - the fuse is almost out"),
{prio=70,tone="bad",urgent=true,meter=F.total>0 and F.fuse/F.total or 0})
end
end
function mode.cluster()
return OF.shooter.with_pips(OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,
J()))
end
mode.contract={
syncKeys={"ofM_FuseTo"},
death="fake",
respawn="team",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Kills","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
{button="X",text="Sprint"},
},
rules="Your first kill lights a fuse. Every kill resets it and cranks you up; if it burns out you blow up and take the players next to you along. First to the count wins; on the clock, the most kills.",
}
function mode.end_stat(key,i)
if key=="Kills"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
if OF.shooter~=nil and OF.util.asks(OF.shooter,"lend_kit")then OF.shooter.lend_kit(mode)end
