OF=OF or{}
local N="the runner"
local G="hunting"
local ag="ofM_MhRunner"
local aM="ofM_MhHead"
local aN="ofMhDied"
local ax="ofMhCard"
local a3="ofM_HillX"
local a4="ofM_HillY"
local a5="ofM_HillZ"
local ay="ofM_HillLevel"
local aD="ofM_HillArea"
local ak={level=LEVEL_BITS,area=1,x=351,y=6652,z=-6030}
local ah={fifteen=15,eight=8,thirty=30,fifty=50,seventy=70}
local aE={one=1,two=2,three=3}
local aB=9
local aR=40*60
local a1,bH,bE=15,2,6
local ab,av=12,2
local ad=3*30
local aS=150
local bM=MODEL_STATE_METAL or 0x200
local here={head=a1,tagSafeUntil=-1,counted={},keys=0,
card=nil,tookGrand=false,pulseSeen=-1}
local function aa()
return OF.util.optional("get_global_timer",0)or 0
end
local function aC()
local value=gGlobalSyncTable[ag]
if type(value)~="number"then return-1 end
return value
end
local function J()
local target=aC()
if target<0 then return nil end
return OF.util.local_from_global(target)
end
local function P()
local ck=gNetworkPlayers[0]
return ck~=nil and ck.globalIndex==aC()
and OF.gamemodes.role(0)==N
end
local function T()
return OF.gamemodes.option_now("hunt")=="bowser"
end
local function aq()
return ah[OF.gamemodes.option_now("goal")or"fifteen"]or ah.fifteen
end
local ai=nil
local function U()
local pick=OF.gamemodes.option_now("tags")or"two"
if pick=="auto"then
if ai~=nil then return ai end
return#OF.gamemodes.with_role(G)>=aB and 2 or 1
end
return aE[pick]or aE.two
end
local function aT(aU,key)
local row=aU~=nil and gPlayerSyncTable[aU]or nil
local value=row~=nil and tonumber(row[key])or nil
if value==nil or value<0 then return 0 end
return math.floor(value)
end
local function ae(bj)return aT(bj,"ofScore")end
local function am(bk)return aT(bk,aN)end
local function bg(aV)
local row=aV~=nil and gPlayerSyncTable[aV]or nil
local text=row~=nil and row[ax]or nil
local keys,coins=string.match(type(text)=="string"and text or"","^(%d+) (%d+)$")
return tonumber(keys)or 0,tonumber(coins)or 0
end
local function aO(variant,cb)
if variant=="bowser"then return aR end
return 360+60*(cb or ah.fifteen)
end
local function a6(bT)
return a1+bH*math.max(0,(bT or 0)-bE)
end
local function O()
if not OF.gamemodes.is_running()then return 0 end
return math.max(0,here.head-OF.gamemodes.elapsed())
end
local function aP(bl)
bl=bl or OF.gamemodes.since_start()
local after=bl-here.head
if after<0 then return false end
return(after%ab)<av
end
local function bI(bn)
bn=bn or OF.gamemodes.since_start()
local after=bn-here.head
if after<0 then return math.ceil(-after)end
return math.ceil(ab-(after%ab))
end
local function bV()
local x=gGlobalSyncTable[a3]
if type(x)~="number"then return nil end
return{x=x,y=gGlobalSyncTable[a4]or 0,z=gGlobalSyncTable[a5]or 0,
level=gGlobalSyncTable[ay],area=gGlobalSyncTable[aD]}
end
local function bo(at)
local m=gMarioStates[0]
if at==nil or m==nil or m.pos==nil then return 0 end
local up=(tonumber(at.y)or 0)-(tonumber(m.pos.y)or 0)
if up>=aS then return 1 end
if up<=-aS then return-1 end
return 0
end
local function bp(at)
local m=gMarioStates[0]
if at==nil or m==nil or m.pos==nil then return nil end
if gLakituState==nil or gLakituState.pos==nil then return nil end
local a7=OF.util.optional("atan2s",nil,
(tonumber(at.z)or 0)-m.pos.z,(tonumber(at.x)or 0)-m.pos.x)
local a8=OF.util.optional("atan2s",nil,
m.pos.z-gLakituState.pos.z,m.pos.x-gLakituState.pos.x)
if a7==nil or a8==nil then return nil end
return a7-a8
end
local function aK(cx,cy,al,b3,r,g,b,b4,climb)
if djui_hud_render_line==nil or djui_hud_set_color==nil then return false end
local bN=b3*math.pi/0x8000
local bq,br=cx+math.sin(bN)*al,cy-math.cos(bN)*al
djui_hud_set_color(OF.util.byte(r),OF.util.byte(g),OF.util.byte(b),OF.util.byte(b4))
djui_hud_render_line(cx,cy,bq,br,4)
local ux,uy=(bq-cx)/al,(br-cy)/al
for _,turn in ipairs({0.6,-0.6})do
local bW,bX=math.cos(turn),math.sin(turn)
local cq,by=-ux*bW+uy*bX,-uy*bW-ux*bX
djui_hud_render_line(bq,br,bq+cq*al*0.35,br+by*al*0.35,4)
end
if climb~=nil and climb~=0 then
local bO,bs=cx+al*1.15,al*0.30
local ca=cy-bs*climb
for _,cc in ipairs({-1,1})do
djui_hud_render_line(bO,ca,bO+bs*0.7*cc,ca+bs*climb,4)
end
end
if djui_hud_set_rotation~=nil then djui_hud_set_rotation(0,0,0)end
return true
end
local mode={
key="manhunt",
quickExit=true,
contract={
syncKeys={"ofM_MhHead","ofM_MhRunner"},
late="play",
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="The Runner plays the game for the stars or the Grand Star, as set. The Hunters tag the Runner before that happens.",
},
noLeaderMark=true,
name="Manhunt",
clockRuns=true,
collectsStars=true,
shellRides=true,
blurb="one Runner plays the game, everybody else hunts them",
aims={
[N]="Reach your goal before the Hunters tag you.",
[G]="Tag the Runner before they reach their goal.",
},
how="One Runner plays the game; everybody else hunts.\n"
.."Star Hunt: the Runner wins on the stars set below.\n"
.."Bowser Hunt: the Runner wins on the Grand Star.\n"
.."The Hunters start blind while the Runner runs.\n"
.."Tag: a hit, or a touch on a pole or in water.\n"
.."A Runner who dies respawns; only a tag counts.\n"
.."Only the Runner takes stars, coins and keys.\n"
.."The compass shows the Runner every 12 seconds.",
minPlayers=2,
maps="own",
wholeGame=true,
cheatsGiven=OF.gamemodes.water_rule("chase",{nodialog=1,nodance=1}),
startPlace={level=LEVEL_CASTLE_GROUNDS,area=1,act=0},
wingCap=true,
realActs=true,
allActs=false,
fightsBosses=true,
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
music=SEQ_LEVEL_BOSS_KOOPA_FINAL,
defaultLimit=aO("stars",ah.fifteen),
teams=false,
caps={tiebreak=false},
noMatchPoint=true,
roleNoun={[N]="Runner",[G]="Hunter"},
options={
{key="hunt",name="What the Runner plays for",
help="a number of stars, or the whole game to the Grand Star",
choices={
{key="stars",name="Star Hunt",
help="any stars count; star doors as the game has them"},
{key="bowser",name="Bowser Hunt",
help="the Grand Star; star doors and stairs open"},
}},
{key="goal",name="Stars the Runner needs",
help="Star Hunt's goal; Hunters win when the time runs out",
shownIf={hunt="stars"},
choices={
{key="fifteen",name="15 stars",help="Hunters win after 21 minutes"},
{key="eight",name="8 stars",help="a short hunt - Hunters win after 14 minutes"},
{key="thirty",name="30 stars",help="a long hunt - Hunters win after 36 minutes"},
{key="fifty",name="50 stars",help="Hunters win after 56 minutes"},
{key="seventy",name="70 stars",help="Hunters win after 76 minutes"},
}},
{key="tags",name="Tags to catch the Runner",
help="how many tags the Hunters need",
choices={
{key="two",name="two tags",help="one escape forgiven"},
{key="one",name="one tag",help="one touch and it is over"},
{key="auto",name="auto",help="one tag up to 8 Hunters, two from 9"},
{key="three",name="three tags",help="a long chase"},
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
mode.presets={
{key="classic",name="Classic",help="15 stars, two tags",sets={}},
{key="quick",name="Quick hunt",help="8 stars, two tags",sets={goal="eight"}},
{key="long",name="Long chase",help="30 stars, two tags",
sets={goal="thirty",tags="two"}},
{key="bowser",name="Bowser race",help="the Grand Star, two tags",
sets={hunt="bowser",tags="two"}},
}
mode.backstop,mode.head_for=aO,a6
mode.pulse_on,mode.pulse_in=aP,bI
mode.draw_needle=aK
mode.PULSE_EVERY,mode.PULSE_SHOWN,mode.TAG_GRACE_FRAMES=ab,av,ad
mode.ROLE_RUNNER,mode.ROLE_HUNTER=N,G
function mode.head_seconds()
return here.head
end
local function bd()
if not T()or not P()then return nil end
local at=bV()
if at==nil or not OF.gamemodes.in_place_room(at)then return nil end
at.label="the way to Bowser"
local bJ=OF.util.gold()
at.r,at.g,at.b=bJ.r,bJ.g,bJ.b
return at
end
local aW={id="bowser",label="Bowser",tone="target",
priority=90,compass="offscreen"}
local aF={id="runner",label="Runner",tone="runner",
priority=95,compass="offscreen",occlude=false}
local R={}
function mode.runner_target()
if OF.gamemodes.role(0)~=G or O()>0 then return nil end
local runner=J()
if runner==nil or runner==0 then return nil end
local _,kind=mode.needle_target()
if kind~="runner"or not mode.needle_shown()then return nil end
aF.player=runner
return aF
end
function mode.targets(bY)
local _=bY
for i=#R,1,-1 do R[i]=nil end
local at=bd()
if at~=nil then
aW.pos=at
R[#R+1]=aW
end
local runner=mode.runner_target()
if runner~=nil then R[#R+1]=runner end
if#R==0 then return nil end
return R
end
function OF.gm_manhunt_goal()
return OF.gamemodes.tokens["mhgoal"]
end
function mode.terms()
local tags=aE[OF.gamemodes.option_showing(mode.key,"tags")or"two"]or 2
local cd=OF.gamemodes.option_showing(mode.key,"hunt")or"stars"
local bF=tags==1 and OF.lang.t("one tag catches")
or OF.lang.fill("@ tags catch",tostring(tags))
if cd=="bowser"then
return OF.lang.fill("the Grand Star for the Runner, @",bF)
end
local stars=ah[OF.gamemodes.option_showing(mode.key,"goal")or"fifteen"]or 15
return OF.lang.fill("@ stars for the Runner, @",tostring(stars),bF)
end
function mode.standing(az)
if OF.gamemodes.role(az)==N then
if T()then return tostring(ae(az))end
return tostring(ae(az)).."/"..tostring(aq())
end
return"HUNT"
end
function mode.sideTitle(role)
if role==N then return"Runner"end
if role==G then return"Hunters"end
return nil
end
function mode.setup(players,bh)
local it=OF.gamemodes.deal_it(players,1,false)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,
it[entry.localIndex]and N or G)
if it[entry.localIndex]and entry.np~=nil then
OF.util.publish(ag,entry.np.globalIndex)
end
end
local variant=OF.gamemodes.option_now("hunt")or"stars"
if bh==nil or tonumber(bh.limit)==nil then
OF.gamemodes.set_round_clock(aO(variant,aq()))
end
if variant=="bowser"then
OF.util.publish(ay,ak.level)
OF.util.publish(aD,ak.area)
OF.util.publish(a3,ak.x)
OF.util.publish(a4,ak.y)
OF.util.publish(a5,ak.z)
OF.util.report(OF.rules.lend("stardoors","manhunt",1))
OF.util.report(OF.rules.lend("stairs","manhunt",0))
end
end
function mode.late_join(b5)
return G
end
mode.tags_wanted=function()return U()end
local function aA()
local text=gGlobalSyncTable[aM]
if type(text)~="string"or text==here.headText then return false end
local bZ,tags=string.match(text,"^(%d+),(%d+)$")
if bZ==nil then return false end
here.headText=text
here.head=tonumber(bZ)
ai=tonumber(tags)
return true
end
mode.adopt_head=aA
function mode.on_start()
here.head=a6(#OF.gamemodes.with_role(G))
ai=#OF.gamemodes.with_role(G)>=aB and 2 or 1
here.headText=nil
if OF.util.is_host()then
OF.util.publish(aM,string.format("%.0f,%.0f",here.head,ai))
end
aA()
here.tagSafeUntil,here.counted,here.keys=-1,{},0
here.card,here.tookGrand,here.pulseSeen=nil,false,-1
here.seen={}
here.tagsSeen=nil
if P()then
OF.util.publish_row(0,aN,0)
OF.util.publish_row(0,"ofScore",0)
end
end
function mode.cleanup()
if OF.util.asks(OF.rules,"give_back")then
OF.rules.give_back("stardoors","manhunt")
OF.rules.give_back("stairs","manhunt")
end
OF.util.hud_hide(HUD_DISPLAY_FLAG_STAR_COUNT or 0x0004,"manhunt",false)
ai=nil
here.tagSafeUntil,here.counted,here.keys=-1,{},0
here.card,here.tookGrand,here.pulseSeen=nil,false,-1
here.tagsSeen=nil
local row=gPlayerSyncTable[0]
if row~=nil and row[ax]~=nil then OF.util.publish_row(0,ax,nil)end
here.headText=nil
if OF.util.is_host()then
OF.util.publish(ag,-1)
OF.util.publish(aM,nil)
OF.util.publish(ay,nil)
OF.util.publish(aD,nil)
OF.util.publish(a3,nil)
OF.util.publish(a4,nil)
OF.util.publish(a5,nil)
if OF.util.asks(OF.net,"undo_warp")and OF.net.can_undo()then
OF.util.report(OF.net.undo_warp(true))
end
end
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)~=G then return end
if O()<=0 then return end
OF.input.hold(m)
end
function mode.blind()
return OF.gamemodes.role(0)==G and OF.util.can_play(0)
and OF.gamemodes.state()==OF.gamemodes.ACTIVE and O()>0
end
function mode.wear_metal(m)
if m==nil or OF.gamemodes.current()~=mode or not OF.gamemodes.is_running()then
return false
end
if OF.gamemodes.role(m.playerIndex)~=G then return false end
local a9=m.marioBodyState
if a9==nil or type(a9.modelState)~="number"then return false end
if not OF.util.has_flag(a9.modelState,bM)then
a9.modelState=a9.modelState+bM
end
return true
end
OF.gamemodes.hook("manhunt",HOOK_MARIO_UPDATE,mode.wear_metal)
function mode.tagged_by()
if not P()or not OF.util.can_play(0)then return nil end
if O()>0 or aa()<here.tagSafeUntil then return nil end
local b6=(OF.hunt~=nil and OF.hunt.CATCH_RANGE)or 170
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local li=entry.localIndex
if li~=0 and OF.util.can_play(li)and OF.gamemodes.tag_lands(li,0,b6)then
return entry
end
end
return nil
end
local function bt()
if OF.gamemodes.role(0)~=G or O()>0 then return end
if not OF.gamemodes.tag_move(0)then return end
local runner=J()
if runner==nil or runner==0 then return end
local d=OF.gamemodes.distance(runner,0)
local b7=(OF.hunt~=nil and OF.hunt.CATCH_RANGE)or 170
if d~=nil and d<b7 then OF.gamemodes.send_hit_claim(runner)end
end
local function aG(m)
local coins=m~=nil and math.floor(tonumber(m.numCoins)or 0)or 0
local text=tostring(here.keys).." "..tostring(coins)
if text~=here.card then
here.card=text
OF.util.publish_row(0,ax,text)
end
end
local aX=60
local aY={level=nil,since=0}
local function bf()
local cl=gNetworkPlayers[0]
local level=cl~=nil and cl.currLevelNum or nil
if level~=aY.level then
aY.level,aY.since=level,aa()
end
end
function mode.exitLock()
local role=OF.gamemodes.role(0)
if role~=N then return nil end
if(aa()-aY.since)/30<aX then return"runner"end
return nil
end
function mode.exitWait()
return math.max(0,math.ceil(aX-(aa()-aY.since)/30))
end
function mode.hunter_back_to_start()
local runner=J()
if runner==nil or OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return false end
local tags=am(runner)
local before=here.tagsSeen
here.tagsSeen=tags
if before==nil or tags<=before or tags>=U()then return false end
local ce,rp=gNetworkPlayers[0],gNetworkPlayers[runner]
if ce==nil or rp==nil or ce.currLevelNum~=rp.currLevelNum or ce.currAreaIndex~=rp.currAreaIndex then
return false
end
local m=gMarioStates[0]
local start=m~=nil and m.spawnInfo~=nil and m.spawnInfo.startPos or nil
if start==nil or not OF.util.asks(OF.net,"snap_to")then return false end
OF.net.snap_to(start.x,start.y,start.z,nil)
return true
end
function mode.update()
bf()
aA()
OF.gamemodes.count_the_hold(O())
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
bt()
mode.hunter_back_to_start()
if OF.gamemodes.role(0)==G and O()<=0 then
local beat=math.floor((OF.gamemodes.since_start()-here.head)/ab)
if aP()and beat~=here.pulseSeen then
here.pulseSeen=beat
OF.gamemodes.cue("chime")
end
end
if not P()or not OF.util.can_play(0)then return end
local m=gMarioStates[0]
aG(m)
if here.tookGrand and(gPlayerSyncTable[0].ofGmTime or 0)<=0 then
here.tookGrand=false
OF.util.publish_row(0,"ofGmTime",math.max(0.001,OF.gamemodes.since_start()))
end
local aQ=here.tagSafeUntil-aa()
if aQ>0 then
OF.gamemodes.forget_hit_claims()
if m~=nil and(tonumber(m.invincTimer)or 0)<aQ then m.invincTimer=aQ end
end
local bG=mode.tagged_by()
if bG~=nil then
local tags=am(0)+1
here.tagSafeUntil=aa()+ad
OF.util.publish_row(0,aN,tags)
if m~=nil then m.invincTimer=ad end
OF.gamemodes.forget_hit_claims()
if OF.util.asks(OF.lobbytalk,"feed")then
OF.lobbytalk.feed(bG.localIndex,0)
end
OF.gamemodes.cue("bad")
end
end
function mode.only_act(level)
if OF.gamemodes.role(0)~=G then return nil end
local runner=J()
local b_=runner~=nil and gNetworkPlayers[runner]or nil
if b_==nil or not b_.connected then return nil end
local groups=OF.groups
if groups.vanilla_of(b_.currLevelNum)~=groups.vanilla_of(level)then return nil end
local b0=groups.content_act(b_.currActNum,b_.currLevelNum)
if b0==nil or b0<1 then return nil end
return b0
end
function mode.refuses_pickup(m,aH)
if m==nil or m.playerIndex~=0 then return false end
if aH~=INTERACT_STAR_OR_KEY and aH~=INTERACT_COIN then return false end
if not OF.gamemodes.is_running()or OF.gamemodes.current()~=mode then return false end
return OF.gamemodes.role(0)~=N
end
local function bi(o,name)
local id=_G[name]
return id~=nil and OF.util.optional("obj_has_behavior_id",0,o,id)~=0
end
function mode.took(o)
if o==nil then return nil end
if bi(o,"id_bhvGrandStar")then
here.tookGrand=true
return"grand"
end
if bi(o,"id_bhvBowserKey")then
here.keys=math.min(2,here.keys+1)
aG(gMarioStates[0])
return"key"
end
local cm=gNetworkPlayers[0]
local index=math.floor((tonumber(o.oBehParams)or 0)/0x1000000)%0x20
local key=tostring(cm~=nil and cm.currLevelNum or 0)..":"..tostring(index)
if here.counted[key]then return nil end
here.counted[key]=true
OF.util.publish_row(0,"ofScore",ae(0)+1)
return"star"
end
OF.gamemodes.hook("manhunt",HOOK_ON_INTERACT,function(m,cn,ba,bu)
if m==nil or m.playerIndex~=0 or bu~=true then return end
if ba~=INTERACT_STAR_OR_KEY then return end
if not OF.gamemodes.is_running()or OF.gamemodes.current()~=mode then return end
if not P()then return end
mode.took(cn)
end)
local function aw(reason)
local names={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if entry.np~=nil and entry.np.name~=nil then table.insert(names,entry.np.name)end
end
if#names==0 then
OF.gamemodes.finish(reason)
return
end
OF.gamemodes.finish(reason,{names=names})
end
function mode.host_update()
local runner=J()
if runner~=nil and OF.gamemodes.role(runner)~=N and OF.gamemodes.booked_out(runner)then
aw("The Hunters won - the Runner stepped out.")
return
end
if runner==nil or not OF.util.can_play(runner)
or OF.gamemodes.role(runner)~=N then
if not OF.oneall.role_gone(N)then return end
OF.gamemodes.abandon("The Runner is gone.")
return
end
if am(runner)>=U()then
aw("The Hunters tagged the Runner.")
return
end
local np=gNetworkPlayers[runner]
if T()then
local cf=gPlayerSyncTable[runner].ofGmTime or 0
if cf>0 and np~=nil and np.currLevelNum==LEVEL_BOWSER_3 then
OF.gamemodes.finish("@ won - took the Grand Star.",np.name,np.name)
end
return
end
if ae(runner)>=aq()and np~=nil then
OF.gamemodes.finish("@ won - @ stars.",np.name,np.name,tostring(ae(runner)))
end
end
function mode.paint(bw)
local role=OF.gamemodes.role(bw)
local key=role==N and"blue"or role==G and"red"or nil
if key==nil or not OF.util.asks(OF.teams,"find")then return nil end
local bx=OF.teams.find(key)
if bx==nil then return nil end
return{key="manhunt "..key,r=bx.r,g=bx.g,b=bx.b}
end
function mode.on_timeout()
aw("The Hunters won - the Runner ran out of time.")
end
function mode.catcher()
local runner=J()
if runner==nil then return nil end
if am(runner)<U()then return runner end
local r=gMarioStates[runner]
local best,bP=nil,math.huge
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local h=gMarioStates[entry.localIndex]
if h~=nil and r~=nil then
local d=(h.pos.x-r.pos.x)^2+(h.pos.y-r.pos.y)^2+(h.pos.z-r.pos.z)^2
if d<bP then best,bP=entry.localIndex,d end
end
end
return best or runner
end
function mode.replayDecider()
return mode.catcher()
end
function mode.winnerShot()
local D=OF.director
local who=mode.catcher()
if D==nil or who==nil or D.body(who)==nil then return nil end
local cg=gNetworkPlayers[who]
local caught=who~=J()
return{frames=D.WINNER_FRAMES,seat=who,pose=D.orbit(who,560,200),
caption=cg~=nil and(caught and OF.lang.fill("@ caught the Runner",OF.util.name_safe(cg.name))
or OF.lang.fill("@ got away",OF.util.name_safe(cg.name)))or nil}
end
function mode.chip_figure()
local runner=J()
local stars=runner~=nil and ae(runner)or 0
if T()then return tostring(stars)end
return tostring(stars).." / "..tostring(aq())
end
mode.CHIP_ROW={leadGap=10,keyGap=4,tagGap=3}
local ap={}
function mode.tracker_icons()
for i=#ap,1,-1 do ap[i]=nil end
local cr=mode.CHIP_ROW
local runner=J()
local keys,coins=bg(runner)
local function add(ch)ap[#ap+1]=ch end
add({icon="star",text=mode.chip_figure(),gap=cr.leadGap})
add({icon="coin",count=coins})
add({divider=true})
for k=1,2 do
add({icon="key",tone="target",empty=keys<k,gap=cr.keyGap})
end
if T()then
local b8=runner~=nil and(gPlayerSyncTable[runner].ofGmTime or 0)>0
add({icon="grand",tone="target",empty=not b8})
end
add({divider=true})
local tags=runner~=nil and am(runner)or 0
for t=1,U()do
add({icon="tag",tone="hunter",empty=tags<t,gap=cr.tagGap})
end
return ap
end
mode.ROW_OPTS={digits="heading"}
function mode.runner_board_wanted()
if OF.gamemodes.role(0)~=G or O()>0 then return false end
local runner=J()
local ci,me=runner~=nil and gNetworkPlayers[runner]or nil,gNetworkPlayers[0]
if ci==nil or me==nil or ci.currLevelNum==nil then return false end
return ci.currLevelNum~=me.currLevelNum
end
local aL={{localIndex=0}}
function mode.draw_runner_board()
if not mode.runner_board_wanted()then return false end
if not OF.util.asks(OF.hunt,"hiding_board")
or type(OF.gm_hideseek_places_of)~="function"then return false end
aL[1].localIndex=J()
local bQ=nil
if OF.util.asks(OF.gamemodes,"side_board")then
OF.gamemodes.side_board()
if OF.util.asks(OF.gamemodes,"side_bottom")then bQ=OF.gamemodes.side_bottom()end
end
return OF.hunt.hiding_board(bQ,OF.gm_hideseek_places_of(aL),"The Runner is in")
end
local function aJ()
local runner=J()
local b1=runner~=nil and gNetworkPlayers[runner]or nil
if b1==nil then return nil,nil end
local name=OF.util.asks(OF.util,"concealed_level_name")
and OF.util.concealed_level_name(b1.currLevelNum,b1.currAreaIndex)
or OF.lang.t("somewhere")
return name,tostring(b1.currLevelNum)..":"..tostring(b1.currAreaIndex)
end
function mode.watch(now)
local X=here.seen or{}
here.seen=X
local runner=J()
if runner==nil then return end
local stars,tags=ae(runner),am(runner)
local keys=bg(runner)
local aZ=P()and"us"or"them"
local bz=P()and"them"or"us"
local a_=OF.util.asks(OF.hud,"banner")and OF.hud.banner or function()end
if X.stars~=nil and stars>X.stars then
a_("objective",OF.lang.t("STAR"),mode.chip_figure(),{side=aZ})
end
if X.keys~=nil and keys>X.keys then
a_("objective",OF.lang.t("KEY"),OF.lang.fill("@/2",tostring(keys)),{side=aZ})
end
if X.tags~=nil and tags>X.tags then
local left=math.max(0,U()-tags)
a_("point",OF.lang.t("TAGGED"),
left>0 and OF.lang.plural(left,"1 more to catch","@ more to catch")or nil,
{side=bz})
end
local b2=O()
if X.held~=nil and X.held>0 and b2<=0 then
a_("objective",OF.lang.t("HUNTERS OUT"),nil)
X.levelAt=now
end
local _,room=aJ()
if X.room~=nil and room~=X.room then X.levelAt=now end
X.stars,X.tags,X.keys,X.held,X.room=stars,tags,keys,b2,room
end
function mode.hud()
OF.util.hud_hide(HUD_DISPLAY_FLAG_STAR_COUNT or 0x0004,"manhunt",true)
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or aa()
local bA=O()
if mode.blind()then
if OF.util.asks(OF.hunt,"draw_curtain")then OF.hunt.draw_curtain()end
if OF.util.asks(OF.hunt,"blind_number")then OF.hunt.blind_number(bA,"Eyes shut - the Runner gets a head start")end
end
mode.watch(now)
local a2=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or nil
if a2==nil then return end
a2("tracker",nil,{prio=50,icons=mode.tracker_icons(),iconOpts=mode.ROW_OPTS})
if bA>0 and P()then
a2("run",OF.lang.t("Run!"),{prio=70,figure=bA,urgent=true,tone="runner"})
elseif bA<=0 and OF.gamemodes.role(0)==G then
mode.draw_runner_board()
local at,kind,bb=mode.needle_target()
if at~=nil then
local bR=bp(at)
if bR~=nil and kind~="runner"and mode.needle_shown()then
aK(djui_hud_get_screen_width()*0.5,djui_hud_get_screen_height()*0.80,
djui_hud_get_screen_height()*0.07,bR,255,90,90,235,
bo(at))
end
elseif bb~=nil then
a2("runnerarea",OF.lang.fill("Runner: in @",bb),{prio=45,tone="runner"})
end
end
end
local aj={key=nil,at=nil,frame=-100}
local function a0(level,area)
local me=gNetworkPlayers[0]
local m=gMarioStates[0]
if me==nil or m==nil or m.pos==nil then return nil end
local now=OF.util.optional("get_global_timer",0)or 0
local key=tostring(level)..":"..tostring(me.currAreaIndex)..">"..tostring(area)
if aj.key==key and now-aj.frame<30 then return aj.at end
local bS=OF.util.binding("area_get_warp_node")
local best,bB=nil,nil
if bS~=nil then
for id=0,0xFF do
local w=bS(id)
local bK=w~=nil and w.node or nil
local o=w~=nil and w.object or nil
if bK~=nil and o~=nil and(bK.destLevel or 0)%0x80==level
and bK.destArea==area and o.oPosX~=nil then
local dx,dz=o.oPosX-m.pos.x,o.oPosZ-m.pos.z
local d=dx*dx+dz*dz
if bB==nil or d<bB then
best,bB={x=o.oPosX,y=o.oPosY,z=o.oPosZ},d
end
end
end
end
aj.key,aj.at,aj.frame=key,best,now
return best
end
mode.way_toward=a0
local ao={key=nil,at=nil}
function mode.needle_shown(aI)
aI=aI or OF.gamemodes.since_start()
local runner=J()
local cj,me=runner~=nil and gNetworkPlayers[runner]or nil,gNetworkPlayers[0]
local key=nil
if cj~=nil and me~=nil and cj.currLevelNum==me.currLevelNum then
key=tostring(me.currLevelNum)..":"..tostring(me.currAreaIndex)..">"
..tostring(cj.currAreaIndex)
end
if key~=ao.key then
ao.key=key
ao.at=key~=nil and aI or nil
end
if ao.at~=nil and aI-ao.at>=0 and aI-ao.at<av then
return true
end
return aP(aI)
end
function mode.needle_target()
local runner=J()
local bL,me=runner~=nil and gNetworkPlayers[runner]or nil,gNetworkPlayers[0]
local rm=runner~=nil and gMarioStates[runner]or nil
if bL==nil or me==nil or rm==nil or rm.pos==nil then return nil end
if bL.currLevelNum~=me.currLevelNum then return nil end
if bL.currAreaIndex==me.currAreaIndex then
if OF.gamemodes.distance(0,runner)~=nil then return rm.pos,"runner"end
return nil
end
local way=a0(bL.currLevelNum,bL.currAreaIndex)
if way~=nil then return way,"way"end
local name=OF.util.asks(OF.util,"concealed_level_name")
and OF.util.concealed_level_name(bL.currLevelNum,bL.currAreaIndex)or nil
return nil,nil,name
end
function mode.scenery()
if T()and P()then
OF.gamemodes.mark_place("mhgoal",E_MODEL_STAR,bV(),0x0400)
else
OF.gamemodes.hide_token("mhgoal")
end
end
mode.roundKeys={"ofM_MhRunner"}
function mode.pauseControls()
local bU=OF.gamemodes.role(0)==G
return OF.pause.walking(bU and{attack=OF.lang.t("Punch the Runner to tag them")}or nil)
end
function mode.glows(bC)
if OF.gamemodes.role(bC)==N then return"runner"end
return nil
end
mode.fairAfk={role=N,back=G,
swapped=function(_,b9)
local co=gNetworkPlayers[b9]
if co~=nil and OF.util.is_host()then OF.util.publish(ag,co.globalIndex)end
end}
function mode.redealt(bD)
local cp=gNetworkPlayers[bD]
if cp~=nil and OF.util.is_host()then OF.util.publish(ag,cp.globalIndex)end
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
