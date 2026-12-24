OF=OF or{}
local ab={fortyfive=45,sixty=60,ninety=90}
local R=45
local am=75
local T=4*60
local J=(OF.hunt~=nil and OF.hunt.ROLE_SEEKER)or"a seeker"
local G=(OF.hunt~=nil and OF.hunt.ROLE_HIDER)or"a hider"
local ak=false
local U=nil
local function al()
return get_global_timer~=nil and get_global_timer()or 0
end
local N=nil
local function ag()
local aC=OF.gamemodes.option_now("scatter")
return math.max(R,ab[aC]or R)
end
local function ap()
local aD=OF.gamemodes.option_showing("sardines","scatter")
return math.max(R,ab[aD]or R)
end
local function ah()
return OF.gamemodes.option_now("freeze")~="off"
end
local function O()
local aq=OF.gamemodes.since_start()
if type(aq)~="number"then return 0 end
local left=ag()-aq
if left<=0 then return 0 end
return math.ceil(left)
end
local aa={}
for _,row in ipairs(OF.gm_hideseek_WHERE or{})do
if row.key~="castle"then table.insert(aa,row)end
end
if#aa==0 then
aa[1]={key="whole",name="The whole game",
help="every course and the castle, starting on the grounds"}
end
local ad={}
for _,row in ipairs(aa)do ad[row.key]=row end
local function where()
local aE=OF.util.asks(OF.gamemodes,"option_showing")
and OF.gamemodes.option_showing("sardines","where")or nil
return ad[aE or""]or aa[1]
end
local function P()
return OF.gamemodes.with_role(G)
end
local mode={
enemiesIgnore=true,
lobbyRules=function(now)
local wants={}
if now.noWhereabouts==true then wants.whereabouts=0 end
if now.allActs==true then wants.allstars=1 end
if now.openGates==true then wants.gates=1 end
return wants
end,
key="sardines",
contract={
nameTag="off",
late="play",
afk=false,
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="One of you hides, the rest look. Touch a sardine and you are in the tin, frozen beside it - the last seeker still looking loses.",
},
bonking=true,
name="Sardines",
blurb="one hides, the rest look - touch them and you hide too, frozen in the tin",
how="A course or the whole game, picked below. Doors open.\n"
.."One of you hides. Everybody else seeks after the count (45 s or more).\n"
.."Then the hider freezes on the spot - the camera still turns.\n"
.."Touch a sardine to join the tin - a few seconds to settle, then frozen too.\n"
.."The tin grows every time somebody finds it.\n"
.."The last seeker left alone, with everybody in, loses.",
aims={
[G]="You are in the tin - frozen, quiet. Look around and wait.",
[J]="Find the tin. Being found is the reward - "
.."whoever is still looking alone loses.",
},
minPlayers=2,
maps="own",
startPlace=setmetatable({},{__index=function(_,field)
local row=where()
if row.level~=nil then
if field=="level"then return row.level end
if field=="area"then return 1 end
if field=="act"then return 1 end
return nil
end
if field=="level"then return LEVEL_CASTLE_GROUNDS end
if field=="area"then return 1 end
if field=="act"then return 0 end
return nil
end}),
placeOption="where",
votePlaces=function()
local out={}
for _,row in ipairs(aa)do
if row.level~=nil then
table.insert(out,{what="level",option="where",choice=row.key,
value={level=row.level,area=1,act=1,name=row.name}})
end
end
return out
end,
realActs=true,
noCopy=true,
wingCap=true,
cheatsGiven=OF.gamemodes.water_rule("hide",{speedo=1}),
seekerMetal=true,
noWhereabouts=true,
allActs=true,
openGates=true,
clockStopped=true,
noNametags=true,
marking={players=false},
room={rules={interactions=0}},
noDozing=true,
teams=false,
defaultLimit=T,
target={name="seconds on the clock",
asks="How long the round runs before the buzzer",
clock=true,
default=T,
min=60,max=480,step=30},
caps={tiebreak=false,noTags=true},
lastWord="LAST SEEKER",
roleBanner=false,
options={
{key="where",name="Where",
help="everywhere, or one course",
choices=aa},
{key="scatter",name="How long the hider gets",
help="how long seekers are held before they are let go",
choices={
{key="fortyfive",name="forty-five seconds",
help="time to find a corner a tin can grow in"},
{key="sixty",name="a minute",
help="far enough to reach the far side of the castle"},
{key="ninety",name="a minute and a half",
help="anywhere on the course"},
}},
{key="freeze",name="Sardine freezes",
help="after the count the tin stands still; the camera still turns",
choices={
{key="on",name="on",
help="the hider freezes when the count ends, a joiner after a few seconds"},
{key="off",name="off",
help="sardines may still walk about"},
}},
},
}
mode.target.auto=function()
return where().key=="whole"and 360 or 180
end
function mode.setup(players,aj)
if OF.util.asks(OF.rules,"lend_many")then
local wants={}
if mode.noWhereabouts==true then
table.insert(wants,{key="whereabouts",value=0})
end
if mode.allActs==true then
table.insert(wants,{key="allstars",value=1})
end
if mode.openGates==true then
table.insert(wants,{key="gates",value=1})
end
if#wants>0 then
OF.util.report(OF.rules.lend_many(wants,"sardines"))
end
end
if aj==nil or tonumber(aj.limit)==nil then
OF.gamemodes.set_round_clock(OF.util.clamp(
OF.gamemodes.auto_target(mode,players,aj
or{target=OF.gamemodes.target_for(mode.key)or T}),
mode.target.min,mode.target.max))
end
local it=OF.gamemodes.deal_it(players,1,false)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,
it[entry.localIndex]and G or J)
end
end
function mode.late_join(az)
return J
end
function mode.on_start()
N=nil
U=nil
ak=(OF.gamemodes.role(0)==G)
end
function mode.before_mario_update(m)
if m==nil or(m.playerIndex or 0)~=0 then return end
local role=OF.gamemodes.role(0)
if role==J then
if O()>0 then OF.input.hold(m)end
return
end
if role~=G then U=nil return end
if mode.frozen_now(m)then OF.input.lock_movement(m)end
end
function mode.frozen_now(m)
if m==nil or O()>0 or not ah()then return false end
if U~=nil and al()-U<am then return false end
local aF=ACT_FLAG_AIR or 0x00000800
if((m.action or 0)&aF)~=0 then return false end
return true
end
local X,ae=37,160
local function av(li)
local me,other=gNetworkPlayers[0],gNetworkPlayers[li]
if me==nil or other==nil or me.currActNum~=other.currActNum then return false end
if OF.gamemodes.distance(li,0)==nil then return false end
local a,b=gMarioStates[0],gMarioStates[li]
if a==nil or b==nil or a.pos==nil or b.pos==nil then return false end
local aA,bo=a.marioObj,b.marioObj
local ra=aA~=nil and tonumber(aA.hitboxRadius)or X
local rb=bo~=nil and tonumber(bo.hitboxRadius)or X
if ra<=0 then ra=X end
if rb<=0 then rb=X end
local h=aA~=nil and tonumber(aA.hitboxHeight)or ae
if h<=0 then h=ae end
local dy=a.pos.y-b.pos.y
if dy>=h or-dy>=h then return false end
local dx,dz,r=a.pos.x-b.pos.x,a.pos.z-b.pos.z,ra+rb
return dx*dx+dz*dz<r*r
end
mode.touches=av
function mode.update()
OF.gamemodes.count_the_hold(O())
if OF.gamemodes.role(0)~=J then return end
if O()>0 then return end
for _,entry in ipairs(P())do
do
if av(entry.localIndex)then
OF.gamemodes.set_role(0,G)
U=al()
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("FOUND IT"),OF.lang.t("You are in the tin"))
end
OF.gamemodes.cue("good")
if OF.util.asks(OF.lobbytalk,"feed")then OF.lobbytalk.feed(0,entry.localIndex)end
return
end
end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.util.asks(OF.hunt,"refill_update")then OF.hunt.refill_update()end
if OF.oneall.role_gone(G)then
OF.gamemodes.abandon("Nobody was left to hide from.")
return
end
if N==nil then
local ay=OF.gamemodes.with_role(G)
local ax=OF.gamemodes.contending(J)
N={on=#ay==1 and#ax==1,
hider=ay[1]~=nil and ay[1].np.globalIndex or nil}
end
local left=OF.gamemodes.contending(J)
if not N.on and#left==1 and#OF.gamemodes.with_role(G)==1 then
N.on=true
end
if#left==0 then
local names={}
local ai=nil
for _,entry in ipairs(P())do
table.insert(names,entry.np.name)
if entry.np.globalIndex~=N.hider then ai=entry end
end
if N.on and ai~=nil then
OF.gamemodes.finish("@ found the tin and won.",ai.np.name,ai.np.name)
return
end
OF.gamemodes.finish("Everybody in the tin won.",
{names=names})
return
end
if#left==1 and#P()>1 then
local aB=left[1]
local names={}
for _,entry in ipairs(P())do
table.insert(names,entry.np.name)
end
OF.gamemodes.finish("Everybody in the tin won - @ was left looking.",
{names=names},aB.np.name)
return
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(G)>=1
and#OF.gamemodes.contending(J)>=1
end
function mode.on_timeout()
local names={}
for _,entry in ipairs(P())do
table.insert(names,entry.np.name)
end
if N~=nil and N.on and#names==1 then
OF.gamemodes.finish("Time - @ won, never found.",{names=names},names[1])
return
end
OF.gamemodes.finish(#names==1 and"Time - @ player in the tin won."
or"Time - @ players in the tin won.",{names=names},tostring(#names))
end
function mode.terms()
return OF.lang.fill(
"one hides - touch the tin to join it, frozen - the last seeker loses")
end
function mode.hud()
local role=OF.gamemodes.role(0)
local left=O()
if OF.util.asks(OF.hunt,"curtain")and OF.hunt.curtain(left)
and OF.util.asks(OF.hunt,"blind_number")then
OF.hunt.blind_number(left)
return
end
local ao=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if role==G and left>0 then
ao("hide",OF.lang.t("Hide"),{prio=70,figure=left,tone="runner"})
elseif role==G and mode.frozen_now(gMarioStates[0])then
ao("tin",OF.lang.t("In the tin - frozen"),{prio=50,tone="good"})
elseif role==G then
ao("tin",OF.lang.t("In the tin"),{prio=50,tone="good"})
elseif role==J and left<=0 then
ao("seeking",OF.lang.t("Seeking"),{prio=20,tone="hunter"})
end
if OF.util.asks(OF.hunt,"hiding_board")then
local aw=nil
if OF.util.asks(OF.gamemodes,"side_board")then
OF.gamemodes.side_board()
if OF.util.asks(OF.gamemodes,"side_bottom")then
aw=OF.gamemodes.side_bottom()
end
end
OF.hunt.hiding_board(aw)
end
end
function mode.cluster()
if not OF.util.asks(OF.hunt,"role_cluster")or OF.gamemodes.is_waiting()then return nil end
return OF.hunt.role_cluster("Seek",#OF.gamemodes.contending(J),"hunter",
"Tin",#P(),"runner")
end
function mode.cleanup()
ak=false
U=nil
if OF.util.is_host()and OF.util.asks(OF.net,"undo_warp")
and OF.net.can_undo()then
OF.util.report(OF.net.undo_warp(true))
end
return true
end
function mode.blind()
return OF.util.asks(OF.hunt,"blind")and OF.hunt.blind(O())==true
end
setmetatable(mode,{__index=function(_,field)
if field=="wholeGame"then return where().key=="whole"end
return nil
end})
mode.headStart={role=G,from=J,
left=function()return O()end,
said="@ left before the search began - @ hides instead.",
taken=function(aG)
local np=gNetworkPlayers[aG]
if N~=nil and np~=nil then N.hider=np.globalIndex end
end}
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
