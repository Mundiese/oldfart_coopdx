OF=OF or{}
OF.infected=OF.infected or{}
local J=OF.infected
local N="survivor"
local G="zombie"
J.ROLE_SURVIVOR,J.ROLE_ZOMBIE=N,G
local K={
RELEASE=15,
COUNTDOWN=5,
INFECT_POINTS=3,
KILL_POINTS=1,
SURVIVE_POINTS=1,
SURVIVE_EVERY=10,
KNIFE_SCALE=5,
JUMP=1.25,
WALK_TOP=32,
RUN_MOST=48,
SPEEDS={normal=1.15,fast=1.3,faster=1.45},
GO_SHARE=0.7,
SKY_DARK={46,46,50},
SWAP_K=0.45,
DOME="sturmgrau",
DOME_SETTLE={224,224,230},
LIGHT={150,152,164},
FOG_GREY={120,122,130},
FOG_MORE=0,
HAZE={112,114,120},
HAZE_TOP=0.22,
HAZE_HORIZON=0.5,
HAZE_FLOOR=0.08,
HAZE_AT=0.46,
HAZE_WIDE=0.2,
HAZE_BANDS=24,
RAIN="storm",
RAIN_FROM=0.1,
THUNDER_FROM=0.8,
EASE_OUT=90,
THERMAL_TINT={14,20,26,165},
THERMAL_LINE=44,
THERMAL_HOT={255,236,210},
THERMAL_FAR=24000,
MARK={255,70,60},
}
J.K=K
local am={points=0,surviveAt=nil,lastAction=nil,lastSeen=false,wasRole=nil}
J.state=am
local function ah()
return OF.util.optional("get_global_timer",0)or 0
end
local function U(aA)
return OF.gamemodes.role(aA)
end
local function P()
return OF.util.asks(OF.groups,"round_here")and OF.groups.round_here(true)==true
end
local function X()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
return tonumber(OF.gamemodes.since_start())or 0
end
function J.released()
local t=X()
return t~=nil and t>=K.RELEASE
end
function J.release_left()
local t=X()
if t==nil then return K.RELEASE end
return math.max(0,K.RELEASE-t)
end
local function opt(key,fallback)
local v=OF.gamemodes.option_now(key)
if v==nil then return fallback end
return v
end
function J.thermal_on()
return opt("heat","on")~="off"
end
function J.speed_k()
return K.SPEEDS[opt("zspeed","fast")]or K.SPEEDS.fast
end
local function O(role)
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(role))do
if OF.gamemodes.in_contention(entry.localIndex)then out[#out+1]=entry end
end
return out
end
J.players_with=O
function J.first_count(n)
local pick=opt("first","one")
local want=1
if pick=="two"then
want=2
elseif pick=="sized"then
want=math.max(1,math.floor((n+3)/6))
end
return math.max(1,math.min(want,math.max(1,n-1)))
end
local function ad(role)
return U(0)==role
end
function J.last_survivor()
local list=O(N)
if#list==1 and J.released()and#O(G)>0 then return list[1]end
return nil
end
local al={
{key="breacher",name="Breacher",help="assault rifle and pistol - good at every range"},
{key="skirmisher",name="Skirmisher",help="SMG and machine pistol - fast, and deadly up close"},
{key="warden",name="Warden",help="HMG and shotgun - holds the door"},
{key="anchor",name="Anchor",help="LMG and pistol - a hundred rounds to hold a lane"},
{key="marksman",name="Marksman",help="sniper rifle and pistol - a headshot is a kill"},
}
local mode={
key="infected",
name="Infected",
blurb="zombies against survivors - one bite and you turn",
how="Everybody starts a survivor with a gun.\n"
.."Fifteen seconds after the start the first zombies are picked.\n"
.."Zombies are fast, jump high and have the knife only (B).\n"
.."Zombies see survivors through walls in thermal.\n"
.."A survivor who dies turns zombie.\n"
.."The last survivor gets full ammo and is marked for every zombie.\n"
.."Survivors win when the clock runs out; zombies win when nobody is left.",
aims={
[N]="Stay alive until the clock runs out.",
[G]="Infect every survivor before the clock runs out.",
},
minPlayers=3,
teams=false,
catchers={[G]=true},
caps={tiebreak=false},
outWord="INFECTED",
lastWord="LAST SURVIVOR",
tagRule="shooter",
noGunDrops=true,
hackOk=true,
maps="surveyed",
openCourses=true,
vanillaOnly=true,
roomsOut={{level=LEVEL_THI,area=1},{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=3}},
surveyKeys={"points"},
spreadOpening=true,
room={sweep={"cannons"},rules={bubble=0}},
armsKit=true,
roundKills=true,
shooterKit=true,
kitThrows=true,
shooterMoves=true,
defaultLimit=180,
music=SEQ_LEVEL_SPOOKY,
resultsBy="score",
target={name="seconds on the clock",asks="Round length",
help="the survivors hold out this long to win",
clock=true,default=180,min=60,max=480,step=30},
options={
{key="first",name="First zombies",
help="how many are picked when the countdown runs out",
choices={
{key="one",name="one",help="one zombie against the room"},
{key="two",name="two",help="two from the start - a faster round"},
{key="sized",name="by the size of the lobby",help="one for every six playing"},
}},
{key="zspeed",name="Zombie speed",
help="how much faster than a survivor a zombie runs",
choices={
{key="fast",name="fast",help="a third faster"},
{key="normal",name="a little faster",help="a step ahead"},
{key="faster",name="very fast",help="nearly half again as fast"},
}},
{key="heat",name="Thermal vision",
help="zombies see survivors through walls, the world dark",
choices={
{key="on",name="on",help="survivors glow through walls for the zombies"},
{key="off",name="off",help="zombies see what everybody sees"},
}},
{key="kit",name="Survivor weapons",
help="the guns every survivor carries",
choices=al},
},
}
J.mode=mode
J.KIT_CHOICES=al
local aa={key="infected",name="Zombie",primary="pistol",move=1}
J.ZOMBIE_CLASS=aa
function mode.arms_class()
if ad(G)then return aa end
local c=OF.arms~=nil and OF.arms.CLASS_BY~=nil and OF.arms.CLASS_BY[opt("kit","breacher")]or nil
return c or(OF.arms~=nil and OF.arms.CLASSES~=nil and OF.arms.CLASSES[1])or aa
end
function mode.kit_allows(kind)
local _=kind
return not ad(G)
end
function mode.arms_ammo_hidden()
return J.gun_down()
end
function J.gun_down()
return OF.gamemodes.current()==mode and ad(G)and P()
end
function mode.arms_scale(aL)
if aL==nil then return 1 end
if not J.released()then return 0 end
local ax=OF.util.local_from_global(aL.k)
if ax==nil then return 1 end
local mine,ay=U(0),U(ax)
if mine==ay then return 0 end
if ay==G and OF.arms~=nil and tonumber(aL.w)==OF.arms.KNIFE_W then return K.KNIFE_SCALE end
if ay==G then return 0 end
return 1
end
local function R()
OF.util.publish_row(0,"ofScore",am.points)
end
local function T(n)
am.points=am.points+n
R()
end
J.add_points=T
function mode.arms_killed(data)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or data==nil then return false end
local me=gNetworkPlayers[0]
if me==nil or data.v==me.globalIndex then return false end
local aF=OF.util.local_from_global(data.v)
if ad(G)then
T(K.INFECT_POINTS)
return true
end
if ad(N)and(aF==nil or U(aF)==G)then
T(K.KILL_POINTS)
return true
end
return false
end
function J.turn_me()
if not ad(N)or not J.released()then return false end
if not OF.gamemodes.set_role(0,G)then return false end
am.surviveAt=nil
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("INFECTED"),OF.lang.t("You are a zombie now - infect the rest"),{quiet=true})
end
if OF.util.asks(OF.arms,"arm")then OF.arms.arm()end
return true
end
OF.gamemodes.hook("infected",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
J.turn_me()
end)
function mode.setup(players,ak,own)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,N)
end
own=own or mode
if(ak==nil or tonumber(ak.limit)==nil)and OF.util.asks(OF.gamemodes,"set_round_clock")then
OF.gamemodes.set_round_clock(OF.util.clamp(
math.floor(tonumber(ak~=nil and ak.target)
or OF.gamemodes.target_for(own.key)or mode.target.default),
mode.target.min,mode.target.max))
end
end
function mode.late_join(aB)
local role=J.released()and G or N
OF.gamemodes.set_role(aB,role)
return role
end
function mode.rejoin_fresh()
am.points=0
R()
if OF.util.asks(OF.arms,"arm")then OF.arms.arm()end
end
mode.seat={
score="rank",
take=function(aC)return OF.util.score(aC)end,
give=function(aD,kept,aP)
if aP=="back"and tonumber(kept)~=nil then OF.gamemodes.seat_send(aD,kept)end
end,
}
function mode.take_back()
if am.back then return false end
local v=tonumber(OF.gamemodes.seat_back(0))
if v==nil then return false end
am.back=true
am.points=math.max(0,math.floor(v))
R()
return true
end
local function ai()
am.points,am.surviveAt,am.lastAction,am.lastSeen,am.wasRole,am.back=0,nil,nil,false,nil,false
am.lastFull=false
end
function mode.on_start()
OF.shooter.kit_start()
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(J.gun_down)end
ai()
R()
end
function mode.pin()
OF.shooter.publish_ffa_points(N)
end
mode.leadPin={keys=function()return{OF.shooter.SPAWN_KEY}end}
function mode.death_place()
return OF.shooter.ffa_respawn_point()
end
function mode.may_attack(aG,aM)
local _=aG
local _v=aM
return false
end
function J.zombie_body(m)
if m==nil or m.playerIndex~=0 then return false end
if not ad(G)or not J.released()or not P()then
am.lastAction=m.action
return false
end
local top=math.min(K.WALK_TOP*J.speed_k(),K.RUN_MOST)
if m.action==ACT_WALKING and(m.intendedMag or 0)>24 and(m.forwardVel or 0)>=K.WALK_TOP-4 then
m.forwardVel=math.min(top+1,(m.forwardVel or 0)+2)
end
local jumps=m.action==ACT_JUMP or m.action==ACT_DOUBLE_JUMP or m.action==ACT_TRIPLE_JUMP
or m.action==ACT_SIDE_FLIP or m.action==ACT_BACKFLIP or m.action==ACT_LONG_JUMP
if jumps and am.lastAction~=m.action and(m.vel.y or 0)>0 then
m.vel.y=m.vel.y*K.JUMP
end
am.lastAction=m.action
return true
end
function mode.before_mario_update(m)
J.zombie_body(m)
end
local function ao()
local aN=J.last_survivor()
local mine=aN~=nil and aN.localIndex==0
if mine and not am.lastFull then
am.lastFull=true
if OF.util.asks(OF.arms,"refill_held")then OF.arms.refill_held()end
if OF.util.asks(OF.arms,"arm")then
local hp=OF.arms.state~=nil and OF.arms.state.hp or nil
OF.arms.arm()
if type(hp)=="number"and hp>0 and OF.util.asks(OF.arms,"set_health")then OF.arms.set_health(hp)end
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("LAST SURVIVOR"),OF.lang.t("Full ammo - every zombie can see you"),{tone="accent",quiet=true})
end
end
return mine
end
J.last_stand=ao
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
mode.take_back()
local role=U(0)
if am.wasRole~=nil and am.wasRole~=role and OF.util.asks(OF.arms,"arm")then OF.arms.arm()end
am.wasRole=role
if role==N and J.released()then
local t=X()or 0
if am.surviveAt==nil then am.surviveAt=t+K.SURVIVE_EVERY end
if t>=am.surviveAt then
am.surviveAt=am.surviveAt+K.SURVIVE_EVERY
T(K.SURVIVE_POINTS)
end
ao()
end
OF.shooter.work_the_kit(m)
end
function J.host_deal()
if not J.released()then return false end
local aK,ab=O(G),O(N)
if#aK>0 or#ab<2 then return false end
local it=OF.gamemodes.deal_it(ab,J.first_count(#ab),false)
local av=0
for _,entry in ipairs(ab)do
if it[entry.localIndex]then
OF.gamemodes.set_role(entry.localIndex,G)
av=av+1
end
end
if av>0 then OF.gamemodes.cue("hazard")end
return av>0
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not J.released()then return end
if J.host_deal()then return end
if#O(N)==0 and#O(G)>0 then
local best,names=OF.gamemodes.best_of(O(G),
function(entry)return OF.util.score(entry.localIndex)end,false)
local _=best
if names~=nil and#names==1 then
OF.gamemodes.finish("The zombies took everybody - @ infected the most.",names[1],names[1])
else
OF.gamemodes.finish("The zombies took everybody.")
end
end
end
function mode.still_winnable()
return#OF.gamemodes.participants()>=2
end
function mode.on_timeout()
local aq=O(N)
if#aq==0 or not J.released()then
OF.gamemodes.finish("Nobody held out.")
return
end
local names={}
for _,entry in ipairs(aq)do names[#names+1]=entry.np.name end
table.sort(names)
if#names==1 then
OF.gamemodes.finish("Time - @ held out against the zombies.",names[1],names[1])
else
OF.gamemodes.finish("Time - @ survivors held out against the zombies.",{names=names},tostring(#names))
end
end
function mode.terms()
return OF.lang.t("survive the clock - every death turns you")
end
function mode.standing(aE)
if not OF.util.can_play(aE)then return"AWAY"end
return nil
end
function mode.sideTitle(role)
if role==G then return"Zombies"end
if role==N then return"Survivors"end
return nil
end
function mode.pauseControls()
return OF.shooter.kit_controls(mode)
end
function mode.cleanup()
OF.shooter.kit_stop()
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(nil)end
if OF.util.is_host()then OF.util.publish("ofM_ShootAt",nil)end
ai()
J.atmo_restore()
return true
end
local A={k=0,applied=false,countFrames=0,outFrom=nil,outAt=nil}
J.atmo=A
local function aj(t)
t=OF.util.clamp(t,0,1)
return t*t*(3-2*t)
end
function J.atmo_target()
if OF.gamemodes.current()~=mode then return nil end
local aw=OF.gamemodes.state()
if aw==OF.gamemodes.COUNTDOWN then
A.countFrames=math.min(A.countFrames+1,K.COUNTDOWN*30)
A.outAt=nil
return K.GO_SHARE*aj(A.countFrames/(K.COUNTDOWN*30))
elseif aw==OF.gamemodes.ACTIVE then
A.outAt=nil
return K.GO_SHARE+(1-K.GO_SHARE)*aj((X()or 0)/K.RELEASE)
elseif aw==OF.gamemodes.MOMENT or aw==OF.gamemodes.RESULTS then
if A.outAt==nil then A.outAt,A.outFrom=ah(),A.k end
return(A.outFrom or 0)*(1-aj((ah()-A.outAt)/K.EASE_OUT))
end
return nil
end
local ae={255,255,255}
function J.sky_mult(k)
k=OF.util.clamp(tonumber(k)or 0,0,1)
local from,to,t
if k<K.SWAP_K then
from,to,t=nil,K.SKY_DARK,aj(k/K.SWAP_K)
else
from,to,t=K.SKY_DARK,K.DOME_SETTLE,aj((k-K.SWAP_K)/(1-K.SWAP_K))
end
for i=1,3 do
local a=from~=nil and from[i]or 255
ae[i]=math.floor(a+(to[i]-a)*t+0.5)
end
return ae[1],ae[2],ae[3]
end
function mode.sky_dome()
if not A.applied or not P()then return nil end
if(A.k or 0)<K.SWAP_K then return nil end
return K.DOME
end
J.WEATHER={skyNow=ae,light=K.LIGHT,fog=K.FOG_GREY,fogMore=K.FOG_MORE,
stormAt=K.THUNDER_FROM}
function J.rain_share(k)
return OF.util.clamp(((tonumber(k)or 0)-K.RAIN_FROM)/(1-K.RAIN_FROM),0,1)
end
function mode.weather_now()
if not A.applied or not P()then return nil end
local share=J.rain_share(A.k)
if share<=0 then return nil end
return K.RAIN,share
end
function J.atmo_write(k)
local M=OF.modifiers
if not OF.util.asks(M,"lend_weather")then return false end
A.k=k
J.sky_mult(k)
A.applied=M.lend_weather("infected",k,J.WEATHER)==true
return A.applied
end
function J.atmo_restore()
local M=OF.modifiers
local was=A.applied
A.applied=false
A.k,A.countFrames,A.outAt,A.outFrom=0,0,nil,nil
if OF.util.asks(M,"give_weather_back")then M.give_weather_back("infected")end
return was
end
function J.atmo_frame()
local k=J.atmo_target()
if k==nil or not P()and OF.gamemodes.state()~=OF.gamemodes.MOMENT
and OF.gamemodes.state()~=OF.gamemodes.RESULTS then
if A.applied then J.atmo_restore()end
if k==nil then A.countFrames=0 end
return false
end
return J.atmo_write(k)
end
OF.gamemodes.hook("infected",HOOK_UPDATE,function()J.atmo_frame()end)
function J.thermal_now()
if OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not P()or not OF.util.can_play(0)then return false end
if not ad(G)or not J.released()or not J.thermal_on()then return false end
if OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(gMarioStates[0])then return false end
return true
end
local AT,ag={x=0,y=0,z=0},{x=0,y=0,z=0}
local function az(x,y,z,d,r,g,b)
AT.x,AT.y,AT.z=x,y+70,z
if not OF.util.world_screen(AT,ag)then return false end
local s=OF.util.clamp(52000/math.max(d,300),6,120)
local a=230
OF.util.rect(ag.x-s*0.32,ag.y-s*0.95,s*0.64,s*1.5,r,g,b,a*0.35)
OF.util.rect(ag.x-s*0.22,ag.y-s*0.7,s*0.44,s*1.05,r,g,b,a)
OF.util.rect(ag.x-s*0.15,ag.y-s*1.05,s*0.3,s*0.3,r,g,b,a)
return true
end
J.hot_body=az
function J.haze_alpha()
if not A.applied or not P()then return 0 end
return math.floor(255*K.HAZE_HORIZON*OF.util.clamp(A.k or 0,0,1)+0.5)
end
function J.haze_at(t)
local edge=t<K.HAZE_AT and K.HAZE_TOP or K.HAZE_FLOOR
local g=math.exp(-((t-K.HAZE_AT)/K.HAZE_WIDE)^2)
return(edge+(K.HAZE_HORIZON-edge)*g)/K.HAZE_HORIZON
end
function J.draw_haze(aS,aQ)
local top=J.haze_alpha()
if top<=0 then return 0 end
local n=K.HAZE_BANDS
local aJ=aQ/n
local H=K.HAZE
for i=0,n-1 do
local a=top*J.haze_at((i+0.5)/n)
local y0,y1=math.floor(i*aJ),(i==n-1)and aQ+2 or math.floor((i+1)*aJ)
OF.util.rect(0,y0,aS+2,y1-y0,H[1],H[2],H[3],a)
end
return top
end
function mode.underlay()
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
J.draw_haze(sw,sh)
if not J.thermal_now()then return false end
local aR=K.THERMAL_TINT
OF.util.rect(0,0,sw+2,sh+2,aR[1],aR[2],aR[3],aR[4])
for yy=0,sh,4 do OF.util.rect(0,yy,sw,1,0,0,0,K.THERMAL_LINE)end
local me=gMarioStates[0]
local drawn=0
for i=1,(MAX_PLAYERS or 16)-1 do
local v,np=gMarioStates[i],gNetworkPlayers[i]
if v~=nil and np~=nil and np.connected and U(i)==N
and OF.gamemodes.in_contention(i)and np.currLevelNum==gNetworkPlayers[0].currLevelNum
and np.currAreaIndex==gNetworkPlayers[0].currAreaIndex then
local dx,dy,dz=v.pos.x-me.pos.x,v.pos.y-me.pos.y,v.pos.z-me.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<=K.THERMAL_FAR and az(v.pos.x,v.pos.y,v.pos.z,d,
K.THERMAL_HOT[1],K.THERMAL_HOT[2],K.THERMAL_HOT[3])then
drawn=drawn+1
end
end
end
J.thermalDrawn=drawn
return true
end
function J.draw_last_mark()
local aH=J.last_survivor()
if aH==nil or aH.localIndex==0 or not ad(G)then return false end
local v=gMarioStates[aH.localIndex]
if v==nil then return false end
AT.x,AT.y,AT.z=v.pos.x,v.pos.y+200,v.pos.z
if not OF.util.world_screen(AT,ag)then return false end
local ap=10+4*math.sin(ah()*0.2)
OF.util.rect(ag.x-ap,ag.y-ap,ap*2,ap*2,K.MARK[1],K.MARK[2],K.MARK[3],220)
OF.util.rect(ag.x-3,ag.y+ap,6,18,K.MARK[1],K.MARK[2],K.MARK[3],220)
return true
end
local aO={}
local function aI(text)
local s=aO[text]
if s==nil then s=OF.lang.t(text)aO[text]=s end
return s
end
function mode.hud()
OF.shooter.kit_hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not P()then return end
if not J.released()then
local left=math.ceil(J.release_left())
if left>0 and OF.util.asks(OF.hud,"countdown_at")then
local cx,cy=OF.hud.countdown_centre()
OF.hud.countdown_at(cx,cy*0.55,left,(X()or 0)%1,48,1)
if OF.util.asks(OF.hud,"text_mid")then
OF.hud.text_mid(aI("The infection is coming - spread out"),cx,cy*0.55+72,"title","ink",255,"center")
end
end
return
end
J.draw_last_mark()
if OF.util.asks(OF.hud,"state_line")then
if ad(G)then
OF.hud.state_line("infected",aI("Zombie - knife on B"),{prio=60,tone="bad"})
elseif J.last_survivor()~=nil and J.last_survivor().localIndex==0 then
OF.hud.state_line("infected",aI("Last survivor - they can see you"),{prio=70,tone="accent",urgent=true})
end
end
end
mode.contract={
death="fake",
respawn="ffa",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Points","Deaths"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="B",text="Knife"},
{button="X",text="Sprint"},
},
rules="Survivors hold out until the clock runs out. Zombies have the knife; a survivor who dies turns zombie.",
}
function mode.end_stat(key,i)
if key=="Points"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
