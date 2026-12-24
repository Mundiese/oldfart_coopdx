OF=OF or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local ad="in"
local ae="out"
local am=7
local bE=am*30
local aZ={seven=7,five=5,ten=10}
local function ao()
return aZ[OF.gamemodes.option_now("choose")or"seven"]or am
end
local aS=2*30
local aC=3
local a4=aC*30
local aX=20
local aK=583
local P=0.5
local a_=100
local aT=math.ceil(aK*P+a_)
local bf=aT*16
local bF=350
local bg=1100
local bl=200
local aU=60
local a5=400
local a6=160
local aP=5*60
local aH="ofM_GmBlastRow"
local aL=71
local R="blastswitch"
local aq="blastbase"
local function bh(mesh)
return function(o)
if o==nil then return end
local data=_G["gGlobalObjectCollisionData"]
o.collisionData=data~=nil and data[mesh]or nil
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
end
end
local function bi(o)
if o~=nil and o.collisionData~=nil then
OF.util.optional("load_object_collision_model",nil)
end
end
local function bn(mesh,name)
if type(hook_behavior)~="function"then return nil end
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE,false,bh(mesh),bi,name)
return ok and id or nil
end
local aV=bn("capswitch_collision_050033D0","of roulette switch")
local a0=bn("capswitch_collision_05003448","of roulette switch base")
local function aD(m,count,used)
local under=m~=nil and m.marioObj~=nil and m.marioObj.platform or nil
if under==nil then return nil end
for i=1,count do
if not used[i]and OF.gamemodes.tokens[R..i]==under then return i end
end
return nil
end
local bj=20
local aQ="ofM_GmBlastUsed"
local J="ofM_GmBlastBoom"
local S={
players=nil,
turn=1,
count=0,
used={},
timer=0,
secs=-1,
seen={},
phase="choose",
wait=0,
victim=nil,
victimGi=nil,
}
local function aM()
S.players=nil
S.turn=1
S.count=0
S.used={}
S.timer=0
S.secs=-1
S.seen={}
S.phase="choose"
S.wait=0
S.victim=nil
S.victimGi=nil
end
local ba,bu=nil,nil
local function aE()
local text=gGlobalSyncTable[aH]
if type(text)~="string"or text==""then return nil end
if text~=ba then
ba=text
local x,y,z=text:match("^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")
bu=x and{x=tonumber(x),y=tonumber(y),z=tonumber(z)}or nil
end
return bu
end
local function T()
return math.floor(tonumber(gGlobalSyncTable.ofM_GmBlastCount)or 0)
end
local function aF()
local text=gGlobalSyncTable[aQ]
local out={}
if type(text)~="string"then return out end
for i=1,#text do out[i]=string.sub(text,i,i)=="1"end
return out
end
local function bB(count)
if count<=1 then return 0 end
return math.min(aT,bf/(count-1))
end
local function N(i,count,row)
row=row or aE()
if row==nil then return nil end
local bS=bB(count)
return{x=row.x+(i-(count+1)/2)*bS,y=row.y,z=row.z}
end
local function a7(row)
return{x=row.x,y=row.y,z=row.z+bF}
end
local function aN(bL,n,row)
return{x=row.x+(bL-(n+1)/2)*bl,y=row.y,
z=row.z+bg}
end
local function ag()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(ad))do
if OF.util.can_play(entry.localIndex)then list[#list+1]=entry end
end
return list
end
OF.gm_blast_pressers=ag
OF.gm_blast_host_state=S
local function bb()
local bT=gNetworkPlayers[0]
if bT==nil then return false end
return gGlobalSyncTable.ofM_GmBlastTurn==bT.globalIndex
end
local function aA()
local bG=ag()
local order={}
for _,entry in ipairs(bG)do table.insert(order,entry.np.globalIndex)end
table.sort(order)
local me=gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex
for i,g in ipairs(order)do
if g==me then return i,#order end
end
return 1,math.max(1,#order)
end
local function ap(x,z,count,used,row)
local best,bk=nil,nil
for i=1,count do
if not used[i]then
local at=N(i,count,row)
if at~=nil then
local dx,dz=at.x-x,at.z-z
local d=dx*dx+dz*dz
if bk==nil or d<bk then best,bk=i,d end
end
end
end
return best
end
local function a8(list,bw)
if list==nil or#list~=#bw then return false end
local have={}
for _,entry in ipairs(list)do have[entry.localIndex]=true end
for _,entry in ipairs(bw)do
if not have[entry.localIndex]then return false end
end
return true
end
local function ah()
local parts={}
local left=0
for i=1,S.count do
parts[i]=S.used[i]and"1"or"0"
if not S.used[i]then left=left+1 end
end
OF.util.publish(aQ,table.concat(parts))
OF.util.publish("ofM_GmBlastLeft",left)
return left
end
local function aG()
local a1=S.players[S.turn]
OF.util.publish("ofM_GmBlastTurn",a1.np.globalIndex)
local row=gPlayerSyncTable[a1.localIndex]
S.seen[a1.localIndex]=(row~=nil and row.ofGmBlastPress)or 0
local bq=ao()
S.timer=bq*30
S.secs=bq
OF.util.publish("ofM_GmBlastTimer",bq)
end
local function a9(bH)
S.players={}
for _,entry in ipairs(bH)do table.insert(S.players,entry)end
table.sort(S.players,function(a,b)
return a.np.globalIndex<b.np.globalIndex
end)
S.count=#S.players+1
S.used={}
S.turn=1
for bU in pairs(OF.gamemodes.deal_fair(S.players,1,"roulette"))do
for k,entry in ipairs(S.players)do
if entry.localIndex==bU then S.turn=k end
end
end
S.phase="choose"
S.victim=nil
S.seen={}
for _,entry in ipairs(S.players)do
local row=gPlayerSyncTable[entry.localIndex]
S.seen[entry.localIndex]=(row~=nil and row.ofGmBlastPress)or 0
end
OF.util.publish(J,0)
OF.util.publish("ofM_GmBlastCycle",(gGlobalSyncTable.ofM_GmBlastCycle or 0)+1)
OF.util.publish("ofM_GmBlastCount",S.count)
ah()
aG()
end
local function bd(av)
if#av==1 then
OF.gamemodes.finish("@ won.",
av[1].np.name,av[1].np.name)
return
end
if#av==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(av)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#av==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#av))
end
local function bC()
S.used={}
ah()
OF.groups.toast("MODE","Nobody found it - a new row","info",3)
end
function OF.gm_blast_lives_for(left)
return(left or 0)>=9 and 2 or 1
end
local function aB(a2,index)
local unused=0
for i=1,S.count do
if not S.used[i]then unused=unused+1 end
end
S.used[index]=true
ah()
local bx=OF.gm_blast_lives_for(#ag())
local live=unused<=bx or math.random(1,unused)<=bx
if live then
S.phase="boom"
S.wait=a4
S.victim=a2
S.victimGi=a2.np~=nil and a2.np.globalIndex or nil
OF.util.publish(J,aC)
return
end
S.phase="between"
S.wait=aX
if unused-1<=1 then bC()end
end
local aw=32
local function aY()
S.turn=S.turn%#S.players+1
S.phase="choose"
aG()
end
local ax=false
local ai,aj=nil,0
local O=false
local G=false
local aI=false
local ay=0
local aJ=false
local az=false
local al=nil
local aW=nil
function OF.gm_blast_switch_at(i)
return N(i,T())
end
function OF.gm_blast_row(i,count)
return aK*P,N(i,count,{x=0,y=0,z=0})
end
local mode={
key="blast",
caps={tiebreak=false},
name="Switch Roulette",
blurb="a row of switches, one or two of them live - step up and pick one",
aims={
[ad]="Wait for your turn, then step on a switch - "
.."hope it is not the live one.",
[ae]="You found it. Watch the row shrink round whoever is "
.."still standing at it.",
},
how="One player at a time steps up to a row of switches.\n"
.."Everybody else waits in the queue behind it.\n"
.."A few seconds to choose, or you drop onto the nearest.\n"
.."A dead switch sends you back to the queue.\n"
.."Nine or more still in: two switches are live.\n"
.."The live one: a three-second countdown, then the blast.\n"
.."One switch left and nobody found it: a new row.\n"
.."Last one who never found the live switch wins.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=aP,
resultsBy="survival",
options={
{key="choose",name="Time to choose",
help="how long a turn at the row lasts before you drop",
choices={
{key="seven",name="seven seconds",help="the usual turn"},
{key="five",name="five seconds",help="a quick turn - less time to think"},
{key="ten",name="ten seconds",help="a slow turn - time to read the row"},
}},
},
}
function mode.setup(players,bR)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ad)
end
aM()
end
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local y=here.y
local floor=OF.util.optional("find_floor_height",nil,
here.x,here.y+100,here.z)
if type(floor)=="number"and floor>-10000 then y=floor end
OF.util.publish(aH,string.format("%.0f %.0f %.0f",here.x,y,here.z))
end
mode.leadPin={keys={aH}}
function mode.on_start()
ax=false
O=false
G=false
aI=false
ay=0
aJ=false
az=false
al,aW=nil,nil
ai,aj=nil,0
end
local function bo(aO)
local m=gMarioStates[aO]
if m==nil or m.pos==nil then return end
for k=0,5 do
local a=k*math.pi/3
local o=OF.util.optional("spawn_non_sync_object",nil,
id_bhvExplosion,E_MODEL_EXPLOSION,
m.pos.x+math.sin(a)*150,m.pos.y+80,m.pos.z+math.cos(a)*150,
nil)
if o~=nil then OF.util.optional("obj_scale",nil,o,3)end
end
OF.gamemodes.round_sound_from(m.marioObj,SOUND_GENERAL2_BOBOMB_EXPLOSION)
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_LARGE,
m.pos.x,m.pos.y,m.pos.z)
if aO==0 then
m.vel.y=70
m.forwardVel=-45
OF.util.optional("set_mario_action",nil,m,ACT_HARD_BACKWARD_AIR_KB,0)
end
end
function mode.hold_in_queue(m,row)
if m==nil or m.pos==nil or row==nil then return false end
local bM,n=aA()
local at=aN(bM,n,row)
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
if dx*dx+dz*dz<=aU*aU then return false end
m.pos.x,m.pos.z=at.x,at.z
if m.pos.y<at.y then m.pos.y=at.y end
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
m.forwardVel=0
return true
end
function mode.ducking()
local bN=tonumber(gGlobalSyncTable[J])or 0
local turn=gGlobalSyncTable.ofM_GmBlastTurn
if bN>0 then
ai,aj=turn,bj
return true
end
if ai~=nil then
if turn==ai then return true end
ai=nil
end
if aj>0 then
aj=aj-1
return true
end
return false
end
function mode.duck(m)
local pad=m~=nil and m.controller or nil
if pad==nil then return end
pad.buttonDown=OF.util.add_flag(pad.buttonDown or 0,Z_TRIG)
if m.action~=ACT_CROUCHING and m.action~=ACT_START_CROUCHING then
pad.buttonPressed=OF.util.add_flag(pad.buttonPressed or 0,Z_TRIG)
end
pad.stickX,pad.stickY,pad.stickMag=0,0,0
end
function mode.update()
if OF.gamemodes.role(0)==ae and not ax then
ax=true
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.role(0)==ae then
OF.gamemodes.set_ghost(true)
return
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=ad or not OF.util.can_play(0)then return end
local row=aE()
if row==nil then return end
local mine=bb()
local bz=gGlobalSyncTable.ofM_GmBlastCycle
local bD=mine and O and al~=nil and bz~=al
al=bz
if mine and(not O or bD)then
G,aI=false,false
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("YOUR TURN"),nil)
end
local at=a7(row)
if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(at.x,at.y+20,at.z,0x8000)
OF.util.camera_behind_soon()
end
elseif O and not mine then
if G
and(tonumber(gGlobalSyncTable[J])or 0)==0 then
OF.gamemodes.cue("good")
end
local bO,n=aA()
local at=aN(bO,n,row)
if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(at.x,at.y+20,at.z,0x8000)
OF.util.camera_behind_soon()
end
elseif not mine then
mode.hold_in_queue(m,row)
end
if not mine and mode.ducking()then mode.duck(m)end
O=mine
if not mine or G then return end
if(tonumber(gGlobalSyncTable[J])or 0)>0 then return end
local count=T()
local used=aF()
local br=not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local i=br and aD(m,count,used)or nil
if i~=nil then
G=true
local serial=math.floor((tonumber(
gPlayerSyncTable[0].ofGmBlastPress)or 0)/aw)+1
OF.util.publish_row(0,"ofGmBlastPress",serial*aw+i)
OF.gamemodes.round_sound(SOUND_GENERAL_ACTIVATE_CAP_SWITCH or SOUND_GENERAL_BUTTON_PRESS_2)
return
end
if not aI and(tonumber(gGlobalSyncTable.ofM_GmBlastTimer)or 1)<=0 then
aI=true
local i=ap(m.pos.x,m.pos.z,count,used,row)
if i~=nil then
local at=N(i,count,row)
if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(at.x,at.y+a5,at.z,nil)
OF.util.camera_behind_soon()
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("TOO SLOW"),nil,{quiet=true})
end
end
end
end
function mode.host_update()
local bA=ag()
if S.phase=="boom"then
S.wait=S.wait-1
local bs=math.max(0,math.ceil(S.wait/30))
if bs~=S.secs then
S.secs=bs
OF.util.publish(J,bs)
end
if S.wait>0 then return end
local li=S.victim~=nil and S.victim.localIndex or nil
local np=li~=nil and gNetworkPlayers[li]or nil
local bI=np~=nil and np.connected and np.globalIndex==S.victimGi
and OF.gamemodes.role(li)==ad
if bI then
OF.gamemodes.set_role(li,ae)
end
S.victimGi=nil
S.players=nil
S.phase="choose"
OF.util.publish(J,0)
return
end
if#bA<=1 then
bd(bA)
return
end
local bp=OF.gamemodes.with_role(ad)
if not a8(S.players,bp)then
a9(bp)
return
end
if S.phase=="between"then
S.wait=S.wait-1
if S.wait<=0 then aY()end
return
end
local U=S.players[S.turn]
if U==nil then
S.players=nil
return
end
if not OF.util.can_play(U.localIndex)then
aY()
return
end
S.timer=S.timer-1
local bt=math.max(0,math.ceil(S.timer/30))
if bt~=S.secs then
S.secs=bt
OF.util.publish("ofM_GmBlastTimer",bt)
end
local row=gPlayerSyncTable[U.localIndex]
local asked=(row~=nil and row.ofGmBlastPress)or 0
local bP=S.seen[U.localIndex]or 0
if asked~=bP then
S.seen[U.localIndex]=asked
local index=asked%aw
if index>=1 and index<=S.count and not S.used[index]then
aB(U,index)
return
end
end
if S.timer<=-aS then
local m=gMarioStates[U.localIndex]
local at=aE()
local i=nil
if m~=nil and m.pos~=nil and at~=nil then
i=ap(m.pos.x,m.pos.z,S.count,S.used,at)
end
if i==nil then
for k=1,S.count do
if not S.used[k]then i=k break end
end
end
if i~=nil then aB(U,i)end
end
end
function mode.on_timeout()
bd(ag())
end
local X=0
local function aa(from)
for i=from,X do
OF.gamemodes.hide_token(R..i)
OF.gamemodes.hide_token(aq..i)
end
if from<=X then X=from-1 end
end
function mode.scenery()
local row=aE()
if row==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE
or not OF.util.round_screen()then
aa(1)
return
end
local count=T()
local used=aF()
for i=1,count do
if used[i]then
OF.gamemodes.hide_token(R..i)
OF.gamemodes.hide_token(aq..i)
else
local at=N(i,count,row)
local base=OF.gamemodes.show_token(aq..i,
E_MODEL_CAP_SWITCH_BASE,at,nil,a0)
local top=OF.gamemodes.show_token(R..i,
E_MODEL_CAP_SWITCH,{x=at.x,y=at.y+aL,z=at.z},nil,aV)
if base~=nil then OF.util.optional("obj_scale",nil,base,P)end
if top~=nil then
top.oAnimState=0
OF.util.optional("obj_scale",nil,top,P)
end
end
end
if count>X then X=count end
aa(count+1)
local a3=tonumber(gGlobalSyncTable[J])or 0
if a3>0 then
if ay==0 then
OF.gamemodes.cue("hazard")
aW=gGlobalSyncTable.ofM_GmBlastTurn
end
OF.gamemodes.tick_down(a3)
end
if ay>0 and a3==0 and not aJ then
aJ=true
local g=aW or gGlobalSyncTable.ofM_GmBlastTurn
aW=nil
local who=OF.util.local_from_global(g)
if who~=nil then bo(who)end
elseif a3>0 then
aJ=false
end
ay=a3
end
function mode.cleanup()
aM()
ax=false
O=false
aa(1)
OF.util.publish_row(0,"ofGmBlastPress",nil)
if OF.util.is_host()then
OF.util.publish(aH,nil)
OF.util.publish(aQ,nil)
OF.util.publish(J,nil)
end
end
function mode.terms()
return OF.lang.t("one live switch, two from nine players - last one wins")
end
local ab={x=0,y=0,z=0}
local aR={x=0,y=0,z=0}
function mode.hud()
if not OF.gamemodes.is_running()then return end
local now=OF.gamemodes.current()
if now==nil or now.key~=mode.key then return end
local row=aE()
local count=T()
local used=aF()
if row~=nil then
for i=1,count do
if not used[i]then
local at=N(i,count,row)
ab.x,ab.y,ab.z=at.x,at.y+a6,at.z
if OF.util.world_screen(ab,aR)then
OF.util.world_label(aR.x,aR.y,tostring(i),
1.2,255,230,120,255)
end
end
end
end
local bQ=tonumber(gGlobalSyncTable[J])or 0
local left=gGlobalSyncTable.ofM_GmBlastLeft or 0
local bJ=gGlobalSyncTable.ofM_GmBlastTimer or 0
local bK=gGlobalSyncTable.ofM_GmBlastTurn
local ak=nil
for _,entry in ipairs(OF.util.connected_players())do
if entry.np.globalIndex==bK then ak=entry.np.name end
end
if bQ>0 then
if not az then
az=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("LIVE SWITCH"),
ak~=nil and OF.util.plain(ak)or nil)
end
end
return
end
az=false
if OF.gamemodes.role(0)==ae then return end
if not OF.util.asks(OF.hud,"state_line")then return end
if bb()then
OF.hud.state_line("turn",OF.lang.t("Your turn"),{prio=85,tone="warn",
urgent=true,figure=tonumber(bJ)or 0})
return
end
if ak==nil then return end
OF.hud.state_line("whose",OF.lang.fill("@'s turn",mode.short_name(ak)),
{prio=20,tone="mute"})
end
function mode.short_name(name)
return OF.util.display_name(name or"")
end
mode.choose_seconds=ao
mode.SWITCH_BHV,mode.BASE_BHV,mode.SWITCH_LIFT=aV,a0,aL
mode.switch_under=aD
mode.roundKeys={"ofM_GmBlastCount","ofM_GmBlastLeft","ofM_GmBlastTimer","ofM_GmBlastTurn","ofM_GmBlastCycle"}
mode.contract={
syncKeys={"ofM_GmBlastBoom","ofM_GmBlastCount","ofM_GmBlastCycle","ofM_GmBlastLeft",
"ofM_GmBlastRow","ofM_GmBlastTimer","ofM_GmBlastTurn","ofM_GmBlastUsed"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="choose a switch"},
{button="A",text="press it"},
},
rules="Step up and press a switch - the live one blasts you out. The last one who never found it wins.",
}
OF.gamemodes.register(mode)
