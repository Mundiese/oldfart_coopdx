OF=OF or{}
OF.rules=OF.rules or{}
local rules=OF.rules
rules.whereaboutsShown=1
rules.INTRO_KEY="ofRuleIntro"rules.wantRedRadar=rules.wantRedRadar or false
rules.wantSecretRadar=rules.wantSecretRadar or false
rules.doorsOpen=rules.doorsOpen or false
rules.hiddenFaces=rules.hiddenFaces or false
rules.doorsMode=rules.doorsMode or 0
rules.cannonsOpen=rules.cannonsOpen or false
rules.cannonsRound=rules.cannonsRound or false
rules.cannonFires=rules.cannonFires or false
rules.healOnTouch=rules.healOnTouch or false
rules.waterMends=(rules.waterMends~=false)rules.movesGone=rules.movesGone or 0
rules.tagsWhen=rules.tagsWhen or 1
local ey={INTERACT_DAMAGE,INTERACT_SHOCK,INTERACT_FLAME,INTERACT_SNUFIT_BULLET,INTERACT_MR_BLIZZARD,INTERACT_CLAM_OR_BUBBA,INTERACT_WHIRLPOOL,INTERACT_STRONG_WIND,INTERACT_TORNADO,}
local N={[INTERACT_BOUNCE_TOP]="not_from_below",[INTERACT_BOUNCE_TOP2]="not_from_below",[INTERACT_KOOPA]="not_from_below",[INTERACT_BULLY]="not_from_below",[INTERACT_HIT_FROM_BELOW]="any",[INTERACT_SPINY_WALKING]="punch",}
local ct={not_from_below={INT_GROUND_POUND,INT_TWIRL,INT_PUNCH,INT_KICK,INT_TRIP,INT_SLIDE_KICK,INT_FAST_ATTACK_OR_SHELL,INT_HIT_FROM_ABOVE,},any={INT_GROUND_POUND,INT_TWIRL,INT_PUNCH,INT_KICK,INT_TRIP,INT_SLIDE_KICK,INT_FAST_ATTACK_OR_SHELL,INT_HIT_FROM_ABOVE,INT_HIT_FROM_BELOW,},punch={INT_PUNCH},}
local aQ={[INTERACT_BOUNCE_TOP]=true,[INTERACT_BOUNCE_TOP2]=true,[INTERACT_KOOPA]=true,[INTERACT_BULLY]=true,[INTERACT_HIT_FROM_BELOW]=true,}
local function b6(m,eC,aR)
local kind=N[aR]if kind==nil then return false end
if aQ[aR]and OF.util.has_flag(m.flags,MARIO_METAL_CAP)then
return true
end
if determine_interaction==nil or eC==nil then return false end
local ok,ba=pcall(determine_interaction,m,eC)if not ok or type(ba)~="number"then return false end
for _,bit in ipairs(ct[kind])do
if OF.util.has_flag(ba,bit)then return true end
end
return false
end
local bl=1800
local bQ=600
local cK=600
local eD=1200
local eE=600
local eF=600
local function aF(base,dT)return math.floor(base*dT/100)end
local eG=4.0
local eH=6.0
local ew=8.0
local eU=20.0
local eI=10.0
local eV=20.0
local d1=25.0
local d2=10.0
local eJ=10.0
local eK=3.0
local eW=0x100
local dU=200.0
local cX=350.0
local function scaled(base,dV)return base*dV/100
end
local function ez(now,base)if type(now)~="number"or now<=0 or base<=0 then return 100 end
return math.floor(now*100/base+0.5)end
local bt=20000
local aP=1030.0
local b0={CourtyardBoosRequirement=12,GrateStarRequirement=120,MipsStar1Requirement=15,MipsStar2Requirement=50,ToadStar1Requirement=12,ToadStar2Requirement=25,ToadStar3Requirement=35,}
function rules.scale_the_gates(dW)for name,base in pairs(b0)do
rules.own_field("gBehaviorValues",name,math.floor(base*dW/100))end
end
rules.lent=rules.lent or{gLevelValues={},gBehaviorValues={}}
function rules.lend_field(who,cY,field,value)
local cL=rules.lent[cY]
local b7=cL~=nil and rawget(_G,cY)or nil
if b7==nil or b7[field]==nil then return false end
local aS=cL[field]if value~=nil then
if aS==nil then
aS={base=b7[field]}cL[field]=aS
end
aS.who=who
if b7[field]~=value then b7[field]=value end
return true
end
if aS==nil or(who~=nil and aS.who~=who)then return false end
cL[field]=nil
if b7[field]~=aS.base then b7[field]=aS.base end
return true
end
function rules.field_base(cZ,field)
local d3=rules.lent[cZ]if d3==nil then return nil end
local d4=d3[field]if d4~=nil then return d4.base end
local eM=rawget(_G,cZ)return eM~=nil and eM[field]or nil
end
function rules.own_field(c_,field,value)
local d5=rules.lent[c_]
local d6=d5~=nil and d5[field]or nil
if d6~=nil then
d6.base=value
return
end
local eN=rawget(_G,c_)if eN~=nil then eN[field]=value end
end
local ab={ask={},shadowsOff=false,fields={floorLowerLimit=true,floorLowerLimitMisc=true,floorLowerLimitShadow=true,cellHeightLimit=true,},}
local function aT()if ab.ceilingFirst==nil then
local v=nil
if gLevelValues~=nil then v=gLevelValues.cellHeightLimit end
ab.ceilingFirst=type(v)=="number"and v or bt
end
return ab.ceilingFirst
end
local function bb()
local asked=ab.ask.cellHeightLimit
if type(asked)=="number"then return asked end
return aT()end
function rules.set_land_limit(field,value)if gLevelValues==nil then return false end
if ab.fields[field]~=true then return false end
if type(value)~="number"then return false end
ab.ask[field]=value
if field=="floorLowerLimitShadow"and ab.shadowsOff then return false end
gLevelValues[field]=value
return true
end
function rules.land_limit_base(field)if field=="cellHeightLimit"then return aT()end
if field=="floorLowerLimitShadow"then return ab.shadowBase end
return nil
end
function rules.reset_the_lid()gLevelValues.cellHeightLimit=bb()end
function rules.set_star_home(field,x,y,z)if gLevelValues==nil then return false end
if type(field)~="string"then return false end
if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
local all=gLevelValues.starPositions
if all==nil then return false end
local bn=all[field]if bn==nil then return false end
if type(bn.x)~="number"or type(bn.y)~="number"or type(bn.z)~="number"then return false end
bn.x,bn.y,bn.z=x,y,z
return true
end
function rules.set_bully_death(value)if gBehaviorValues==nil then return false end
if type(value)~="number"then return false end
if type(gBehaviorValues.ChillBullyDeathPosY)~="number"then return false end
gBehaviorValues.ChillBullyDeathPosY=value
return true
end
function rules.bully_death_base()return aP
end
do
local O=nil
function rules.wear_lods(on)if gBehaviorValues==nil then return false end
local now=gBehaviorValues.ProcessLODs
if now==nil then return false end
if on then
if O==nil then O=now end
gBehaviorValues.ProcessLODs=1
return true
end
if O~=nil then
gBehaviorValues.ProcessLODs=O
O=nil
end
return true
end
end
local function b8(m)if m==nil or m.playerIndex~=0 then return end
local dJ=rules.step_setting("lid","above",nil)if dJ==nil then return end
local bottom=nil
if gLevelValues~=nil and type(gLevelValues.floorLowerLimit)=="number"then
bottom=gLevelValues.floorLowerLimit
end
local floor=m.floorHeight
if type(floor)~="number"then return rules.reset_the_lid()end
if bottom~=nil and floor<=bottom then return rules.reset_the_lid()end
local c0=floor+dJ
if c0>=bb()or c0>32767 or c0<-32768 then
return rules.reset_the_lid()end
local y=m.pos~=nil and m.pos.y or nil
if type(y)~="number"or y>=c0 then return rules.reset_the_lid()end
gLevelValues.cellHeightLimit=c0
end
local ag=0.01
local ad=-0.01
local a7=200
local aM=100
local dr=3
local aU=nil
local function ap()if aU==nil then
local got=OF.util.optional("get_exclamation_box_contents",nil)if type(got)~="table"then return nil end
local cM={}for _,row in pairs(got)do
if type(row)=="table"and type(row.id)=="number"then
table.insert(cM,row)end
end
if#cM==0 then return nil end
table.sort(cM,function(a,c)return a.id<c.id end)aU=cM
end
return aU
end
rules.box_defaults=ap
local function b1()
local rows=ap()if rows==nil then return nil end
for _,row in ipairs(rows)do
if row.id==8 then return row.behavior end
end
return nil
end
function rules.fill_the_boxes(pick)
local rows=ap()if rows==nil then return 0 end
local wanted=nil
if pick~=nil then
for _,row in ipairs(rows)do
if row.id==pick then wanted=row end
end
if wanted==nil then return 0 end
end
local star=b1()
local built,changed={},0
for _,row in ipairs(rows)do
local model,b9=row.model,row.behavior
if wanted~=nil and(star==nil or row.behavior~=star)then
model,b9=wanted.model,wanted.behavior
changed=changed+1
end
table.insert(built,{id=row.id,unused=row.unused or 0,firstByte=row.firstByte or 0,model=model,behavior=b9,})end
OF.util.optional("set_exclamation_box_contents",nil,built)return changed
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,b8,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_rules.lua"})
function rules.rounds_keep_handouts()return false
end
rules.LIST={{key="interactions",id="pi",name="Players touching",blurb="whether one player can stand on, push or hit another",section="Between players",options={{value=0,name="pass through each other"},{value=1,name="solid"},{value=2,name="fighting"},{value=3,name="solid, and touching heals"},},plain=1,perMode="In modes.ROUND_RULE_KEYS and unanimous there: fourteen modes".." write this themselves in setup, which runs after the lock and".." wins, and the fourteen that do not are the fourteen with no".." business inheriting a brawl.",note=function()return rules.interactions_note()end,get=function()if rules.healOnTouch
and gServerSettings.playerInteractions==PLAYER_INTERACTIONS_SOLID then
return 3
end
return gServerSettings.playerInteractions
end,set=function(value)rules.healOnTouch=(value==3)if value==3 then
gServerSettings.playerInteractions=PLAYER_INTERACTIONS_SOLID
else
gServerSettings.playerInteractions=value
end
end,},{key="knockback",id="kb",name="Knockback",blurb="how far a hit throws whoever takes it",section="Between players",options={{value=0,name="none"},{value=5,name="a tap"},{value=10,name="light"},{value=25,name="normal"},{value=40,name="firm"},{value=60,name="heavy"},{value=100,name="brutal"},{value=160,name="silly"},{value=255,name="off the map"},},plain=25,perMode="In modes.ROUND_RULE_KEYS and unanimous there: this plain".." exists because silly knockback is a different game from the".." one every fighting mode was balanced for, so handing it back".." to them undoes the decision rather than refining it.",get=function()return gServerSettings.playerKnockbackStrength end,set=function(value)gServerSettings.playerKnockbackStrength=value end,},{key="bubble",id="bd",name="Bubble on death",blurb="dying puts you in a bubble instead of costing a life",section="Between players",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and it should not be: a mode".." that wants a death to end in a bubble writes it in its own".." setup, which runs after the lock and therefore wins, exactly".." as the fourteen that want fighting do. A per-mode column would".." be twenty-eight decisions about a rule twenty-eight modes have".." no opinion on - and the two that would want it back are the".." two that can say so in one line.",get=function()return gServerSettings.bubbleDeath end,set=function(value)gServerSettings.bubbleDeath=value end,},{key="bounce",id="bl",name="Bouncy level bounds",home="collision",blurb="the level's edges throw you back instead of falling off",section="Getting around",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="A column in modes.ROUND_RULE_KEYS that no round keeps any more.".." Since R1 and R3 every round flattens it - Hide and Seek, Manhunt".." and Murder included, whose originals leave a fall to the game's".." own death planes - and the column stays as the machinery a mode".." would use if one ever earned the lobby's bounds back.",get=function()return gServerSettings.bouncyLevelBounds end,set=function(value)gServerSettings.bouncyLevelBounds=value end,},{key="nametags",id="nt",name="Name tags",blurb="a name floating over everybody's head",section="Between players",look=true,plain=1,perMode="Not in modes.ROUND_RULE_KEYS, but three modes already lend it by".." hand: Last One Standing and Murder turn it on so a chase has a name".." to give chase to, and Zombies turns it off. Every mode with no".." opinion plays the game's own tags rather than whatever the lobby had".." chosen.",note=function()return rules.nametag_note()end,options={{value=0,name="none"},{value=1,name="over every head"},{value=2,name="only while they stand still"},{value=3,name="only close by"},{value=4,name="what they are carrying"},},get=function()return rules.tag_shape()end,set=function(value)rules.tagsField=(value==0)and 0 or 1
gServerSettings.nametags=rules.engineTagsHeld and 0 or rules.tagsField
rules.tagsWhen=value
end,},{key="ranktag",id="rk",name="Rank colour on name tags",blurb="a name over a head is drawn in the colour of its rank",section="Between players",look=true,plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Rank colour on name tags\" at the game's own value, and a".." mode that wants its own answer can rules.lend(\"ranktag\", ...) it".." from its own setup.",},{key="health",id="hp",name="Health on name tags",blurb="the name over a head carries their health with it",section="Between players",look=true,options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS. Last One Standing lends it on beside".." nametags, so a chase can see who is close to going out; every other".." mode plays the meter's own resting state, off, rather than a lobby's".." leftover choice.",get=function()if OF.util.asks(OF.charselect,"owns_nametag_health")and OF.charselect.owns_nametag_health()then
return 0
end
return OF.util.flag(gNametagsSettings.showHealth)end,set=function(value)gNametagsSettings.showHealth=(value==1)end,forced=function()if OF.util.asks(OF.charselect,"owns_nametag_health")and OF.charselect.owns_nametag_health()then
return 0,"Character Select turns this off on every nametag."end
end,},{key="whereabouts",id="wa",name="Everybody's whereabouts",blurb="where everybody in the castle is, on show to the lobby",section="Helpers",vanilla=1,options={{value=0,name="hidden"},{value=1,name="shown"},},plain=1,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Everybody's whereabouts\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"whereabouts\", ...) it from".." its own setup.",get=function()if OF.util.asks(OF.charselect,"owns_player_list")and OF.charselect.owns_player_list()then
return 1
end
return rules.whereaboutsShown
end,set=function(value)rules.whereaboutsShown=value
gServerSettings.enablePlayersInLevelDisplay=value
end,forced=function()if OF.util.asks(OF.charselect,"owns_player_list")and OF.charselect.owns_player_list()then
return 1,"Character Select draws its own list, and it cannot be hidden."end
end,},{key="pause",id="pa",name="Pause anywhere",blurb="the pause menu opens outside the castle too",section="The lobby",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Pause anywhere\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"pause\", ...) it from its own".." setup.",get=function()return gServerSettings.pauseAnywhere end,set=function(value)gServerSettings.pauseAnywhere=value end,},{key="moveban",id="mb",name="Moves",home="press",blurb="the move this lobby does without",section="The lobby",note=function()return rules.moveban_note()end,options={{value=0,name="all of them"},{value=1,name="no long jump"},{value=2,name="no ground pound"},{value=3,name="no dive"},{value=4,name="no long jump or dive"},{value=5,name="no backflip or side flip"},{value=6,name="no double or triple jump"},{value=7,name="no flips and no dive"},{value=8,name="no ground pound or dive"},{value=9,name="one jump and nothing else"},{value=10,name="no long jump or flips"},{value=11,name="a different one each level"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS. A round now plays every move".." the game has; a mode that wants one gone - the way `Fancy".." moves` once let a lobby ask - takes it away in its own setup".." rather than inheriting whatever the lobby had banned for a".." different evening.",get=function()return rules.movesGone or 0 end,set=function(value)rules.movesGone=value end,},{key="redradar",id="rr",name="Red coin radar",blurb="the red coins in this area, and how many are taken",section="Helpers",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Red coin radar\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"redradar\", ...) it from its own".." setup.",get=function()return rules.wantRedRadar and 1 or 0 end,set=function(value)rules.wantRedRadar=(value==1)end,},{key="secretradar",id="sr",name="Secret radar",blurb="the secrets in this area, and how many are found",section="Helpers",plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Secret radar\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"secretradar\", ...) it from its own".." setup.",note=function()return rules.secrets_note()end,options={{value=0,name="off"},{value=1,name="on"},},get=function()return rules.wantSecretRadar and 1 or 0 end,set=function(value)rules.wantSecretRadar=(value==1)end,},{key="showsecrets",id="vs",name="Secrets you can see",blurb="secrets a course counts but hides, drawn in place",section="Helpers",plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Secrets you can see\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"showsecrets\", ...) it from".." its own setup.",note=function()return rules.secrets_note()end,options={{value=0,name="off"},{value=1,name="on"},},get=function()return OF.util.flag(gLevelValues.visibleSecrets)end,set=function(value)gLevelValues.visibleSecrets=(value==1)end,},{key="bluecoins",id="bc",name="Blue coins before the switch",blurb="a blue coin is there before anybody presses its switch",section="Helpers",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Blue coins before the switch\" at the game's own value, and a".." mode that wants its own answer can rules.lend(\"bluecoins\", ...) it".." from its own setup.",get=function()return OF.util.flag(gLevelValues.previewBlueCoins)end,set=function(value)gLevelValues.previewBlueCoins=(value==1)end,},{key="captimer",id="ct",name="Cap timer",blurb="the clock on a cap, drawn while you are wearing one",section="Helpers",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Cap timer\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"captimer\", ...) it from its own".." setup.",get=function()return OF.util.flag(gLevelValues.hudCapTimer)end,set=function(value)gLevelValues.hudCapTimer=(value==1)end,},{key="allstars",id="as",name="Every act at once",blurb="every act of a course is open without picking one first",section="Stars",note="Takes effect the next time a level loads.",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS. Every mode but Manhunt lends it on".." (modes.all_acts); Manhunt plays the course's own act".." picker rather than whatever the lobby had left open.",get=function()return OF.util.flag(gLevelValues.disableActs)end,set=function(value)gLevelValues.disableActs=(value==1)end,},{key="starnumbers",id="sn",name="Numbers over stars",blurb="a star carries the number of the act it belongs to",section="Helpers",options={{value=0,name="off"},{value=1,name="on"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Numbers over stars\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"starnumbers\", ...) it from its".." own setup.",get=function()return OF.util.flag(gLevelValues.showStarNumber)end,set=function(value)gLevelValues.showStarNumber=(value==1)end,},{key="stardialog",id="sx",name="The star text box",blurb="what the game says when a star is taken",section="Stars",options={{value=0,name="the game's own"},{value=1,name="no save prompt"},{value=2,name="nothing at all"},},plain=2,perMode="No column: this was asked for by name for every round, and".." re-opening a settled instruction twenty-eight times is twenty-".." eight chances to lose it.",get=function()
local c1=OF.util.flag(gBehaviorValues.ShowStarDialog)
local bu=OF.util.flag(gBehaviorValues.ShowStarMilestones)if c1==0 and bu==0 then return 2 end
if c1==0 or bu==0 then return 1 end
return 0
end,set=function(value)gBehaviorValues.ShowStarDialog=(value==0)gBehaviorValues.ShowStarMilestones=(value<=1)end,},{key="starheal",id="sh",name="Stars and 1-Ups heal too",blurb="a star, a 1-Up or both refill your health",section="Stars",options={{value=0,name="nothing"},{value=1,name="star"},{value=2,name="1-Up"},{value=3,name="both"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Stars and 1-Ups heal too\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"starheal\", ...) it from its own".." setup.",get=function()return OF.util.flag(gLevelValues.starHeal)+2*OF.util.flag(gLevelValues.mushroom1UpHeal)end,set=function(value)gLevelValues.starHeal=(value==1 or value==3)gLevelValues.mushroom1UpHeal=(value==2 or value==3)end,},{key="coinstar",id="cs",name="The coin star",blurb="how many coins a course needs for its coin star",section="Coins",vanilla=100,options={{value=10,name="at 10 coins"},{value=20,name="at 20 coins"},{value=30,name="at 30 coins"},{value=50,name="at 50 coins"},{value=70,name="at 70 coins"},{value=100,name="at 100 coins"},},plain=100,perMode="Not in modes.ROUND_RULE_KEYS. Bank and Coin Rush both lend it to the".." wire's own ceiling so a coin total never fires the vanilla star".." mid-round; every other mode plays the game's own hundred coins.",get=function()return gLevelValues.coinsRequiredForCoinStar or 100 end,set=function(value)gLevelValues.coinsRequiredForCoinStar=value end,},{key="stardoors",id="sd",name="Star doors",hidden=true,blurb="whether a star door asks for its stars before it opens",section="Stars",options={{value=0,name="need their stars"},{value=1,name="always open"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Star doors\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"stardoors\", ...) it from its own".." setup.",get=function()return rules.doorsOpen and 1 or 0 end,set=function(value)rules.doorsOpen=(value==1)end,},{key="splitstars",id="pc",name="Star count",blurb="one shared star total, or everybody counts their own",section="Stars",hostOnly=true,options={{value=0,name="shared by the lobby"},{value=1,name="everybody counts their own"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Star count\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"splitstars\", ...) it from its own".." setup.",note=function()return rules.split_note()end,get=function()if not OF.util.asks(OF.split,"on")then return 0 end
return OF.split.on()and 1 or 0
end,set=function(value)if not OF.util.asks(OF.split,"set_on")then return end
OF.split.set_on(value==1)end,},{key="opendoors",id="od",name="Doors",blurb="what the castle's ordinary doors do as you walk up",section="The lobby",note=function()
local mode=rules.value("opendoors")or 0
if mode==0 then return nil end
if mode==3 then
return OF.lang.t("Every other door in the castle behaves as it always did.")end
return OF.lang.t("Warp doors between levels always stay shut.")end,options={{value=0,name="open normally"},{value=1,name="stand open"},{value=2,name="open as you approach"},{value=3,name="only the star doors stand open"},},plain=2,perMode="No column, and for the same reason as the star box: the host".." asked for open doors in every round by name. The stop it lands".." on was picked so a castle still sounds like a castle.",get=function()return rules.doorsMode or 0 end,set=function(value)rules.doorsMode=value end,},{key="cannons",id="cn",name="Cannons",blurb="every cannon in the level standing open",section="The lobby",note=function()if(rules.value("cannons")or 0)==0 then return nil end
return OF.lang.t("A cannon opened this way is open until the level reloads.")end,options={{value=0,name="as the save left them"},{value=1,name="all open"},{value=2,name="and they turn all the way round"},},plain=1,perMode="No column, and the other half of the doors sentence: a round".." is played on the level the level is, not on the subset of it".." somebody's save file has paid for.",get=function()if rules.cannonsRound then return 2 end
return rules.cannonsOpen and 1 or 0
end,set=function(value)rules.cannonsOpen=(value>=1)rules.cannonsRound=(value==2)end,},{key="cannonfire",id="cf",name="Cannons fire by themselves",blurb="an open cannon throws out whoever is sitting in it",section="The lobby",plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Cannons fire by themselves\" at the game's own value, and a".." mode that wants its own answer can rules.lend(\"cannonfire\", ...) it".." from its own setup.",note=function()if(rules.value("cannonfire")or 0)==0 then return nil end
return OF.lang.t("Five seconds in the barrel, counted down on screen, and then it fires.")end,options={{value=0,name="in rounds and runs"},{value=1,name="in the lobby too"},},get=function()return rules.cannonFires and 1 or 0 end,set=function(value)rules.cannonFires=(value==1)end,},{key="airstar",id="ai",name="A star caught in the air",blurb="what Mario does when a star is caught in mid-air",section="Stars",options={{value=0,name="you fall, as the game does it"},{value=1,name="you dance where you are"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"A star caught in the air\" at the game's own value, and a".." mode that wants its own answer can rules.lend(\"airstar\", ...) it".." from its own setup.",get=function()return OF.util.flag(gLevelValues.floatingStarDance)end,set=function(value)gLevelValues.floatingStarDance=(value==1)end,},{key="collision",id="cb",name="Invisible walls",home="collision",blurb="which of the game's own wall and floor bugs are left in",section="The lobby",options={{value=0,name="vanilla"},{value=1,name="fixed"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Invisible walls\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"collision\", ...) it from its own".." setup.",note=function()return rules.collision_note()end,get=function()if OF.util.flag(gLevelValues.fixCollisionBugs)==0 then return 0 end
return 1
end,set=function(value)
local names={"fixCollisionBugs","fixCollisionBugsRoundedCorners","fixCollisionBugsFalseLedgeGrab","fixCollisionBugsGroundPoundBonks","fixCollisionBugsPickBestWall"}if rules.collisionFirst==nil then
rules.collisionFirst={}for _,n in ipairs(names)do rules.collisionFirst[n]=OF.util.flag(gLevelValues[n])~=0 end
end
local first=rules.collisionFirst
for _,n in ipairs(names)do
if value>=1 and first.fixCollisionBugs then
gLevelValues[n]=first[n]else
gLevelValues[n]=(value>=1)end
end
end,},{key="roomsize",id="mp",name="Lobby size",blurb="how many players the lobby lets in",section="The lobby",hostOnly=true,vanilla=16,note=function()return rules.room_size_note()end,options={{value=1,name="just you"},{value=2,name="two"},{value=4,name="four"},{value=6,name="six"},{value=8,name="eight"},{value=10,name="ten"},{value=12,name="twelve"},{value=16,name="sixteen"},},get=function()
local wanted=gServerSettings.maxPlayers
if type(wanted)~="number"or wanted<=0 then return 16 end
return wanted
end,set=function(value)gServerSettings.maxPlayers=value end,},{key="stairs",id="is",name="Endless stairs",home="save",blurb="what the endless staircase asks for before it lets you up",section="Getting around",options={{value=70,name="seventy stars, as the game wants"},{value=0,name="open to everybody"},{value=999,name="never end"},},plain=70,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Endless stairs\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"stairs\", ...) it from its own".." setup.",get=function()
local wanted=rules.stairs_wish()if type(wanted)~="number"then return 70 end
return wanted
end,set=function(value)rules.set_stairs(value)end,note=function()if rules.step("climb")>0 then
return OF.lang.t("Every climb is that staircase is on, everywhere.")end
return OF.lang.t("This staircase only - the other row does them all.")end,},{key="star",id="sa",name="After a star",blurb="what happens to whoever takes a star, on their machine",section="Stars",options={{value=0,name="leave the level"},{value=1,name="stay in it"},{value=2,name="never stop"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"After a star\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"star\", ...) it from its own setup.",get=function()return gServerSettings.stayInLevelAfterStar end,set=function(value)gServerSettings.stayInLevelAfterStar=value end,},{key="gates",id="gt",name="The castle's star gates",hidden=true,section="Stars",zero="as the game asks",blurb="how many stars the castle asks for",levels={{name="nothing is locked",percent=0},{name="half",percent=50},{name="double",percent=200},{name="a quarter",percent=25},{name="a third",percent=33},{name="four times",percent=400},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS. Hide and Seek lends it open so nobody".." is locked out of a hiding spot by the castle's own star count; every".." other mode plays the castle exactly as the lobby found it.",note=function()return OF.util.asks(OF.modifiers,"gates_note")and OF.modifiers.gates_note()or nil end,world=function()rules.scale_the_gates(rules.step_setting("gates","percent",100))end,restore=function()rules.scale_the_gates(100)end,},{key="caplength",id="cl",name="Cap length",home="caps",blurb="how long a cap keeps working after you put it on",section="Caps",vanilla=100,plain=100,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Cap length\" at the game's own value, and a mode that wants".." its own answer can rules.lend(\"caplength\", ...) it from its own".." setup.",note=function()return rules.cap_length_note()end,options={{value=25,name="a quarter as long"},{value=50,name="half as long"},{value=100,name="as the game does it"},{value=200,name="twice as long"},{value=400,name="four times as long"},{value=800,name="eight times as long"},},get=function()
local frames=gLevelValues.wingCapDuration
if type(frames)~="number"or frames<=0 then return 100 end
return math.floor(frames*100/bl+0.5)end,set=function(value)gLevelValues.wingCapDuration=aF(bl,value)gLevelValues.metalCapDuration=aF(bQ,value)gLevelValues.vanishCapDuration=aF(cK,value)end,},{key="exitcourse",id="xc",name="Leaving a course",blurb="when Exit Course may be used, and where it puts you",section="The lobby",vanilla=1,plain=1,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Leaving a course\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"exitcourse\", ...) it from its".." own setup.",note=function()return rules.exit_course_note()end,options={{value=0,name="only while standing still"},{value=1,name="from anywhere"},},get=function()return OF.util.flag(gLevelValues.pauseExitAnywhere)end,set=function(value)gLevelValues.pauseExitAnywhere=(value>=1)end,},{key="switchback",id="sw",name="Blue coin switches",blurb="whether a blue coin switch can be hit more than once",section="Coins",plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Blue coin switches\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"switchback\", ...) it from its".." own setup.",note=function()return rules.blue_switch_note()end,options={{value=0,name="one press each"},{value=1,name="come back"},},get=function()return OF.util.flag(gLevelValues.respawnBlueCoinsSwitch)end,set=function(value)gLevelValues.respawnBlueCoinsSwitch=(value==1)end,},{key="selftag",id="st",name="Show your own name tag",blurb="your own name floating over your own head",section="Between players",look=true,plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Show your own name tag\" at the game's own value, and a mode that".." wants its own answer can rules.lend(\"selftag\", ...) it from its own".." setup.",note=function()return rules.self_tag_note()end,options={{value=0,name="off"},{value=1,name="on"},},get=function()return OF.util.flag(gNametagsSettings.showSelfTag)end,set=function(value)gNametagsSettings.showSelfTag=(value==1)end,},{key="coinlife",id="cv",name="A 1-Up out of coins",blurb="how often collecting coins hands out a spare life",section="Coins",vanilla=50,plain=50,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"A 1-Up out of coins\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"coinlife\", ...) it from".." its own setup.",note=function()return rules.coin_life_note()end,options={{value=0,name="never"},{value=10,name="every 10 coins"},{value=25,name="every 25 coins"},{value=50,name="at 50, 100 and 150, as the game"},{value=75,name="every 75 coins"},{value=100,name="every 100 coins"},},get=function()
local wanted=gLevelValues.numCoinsToLife
if type(wanted)~="number"then return 50 end
return wanted
end,set=function(value)gLevelValues.numCoinsToLife=value end,},{key="waterheal",id="wh",name="The water mends you",hidden=true,blurb="floating at the surface fills your health back up",section="The lobby",options={{value=0,name="as the game does it"},{value=1,name="not at all"},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"The water mends you\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"waterheal\", ...) it from".." its own setup.",get=function()return rules.waterMends and 0 or 1 end,set=function(value)rules.waterMends=(value~=1)end,},{key="lid",id="ld",name="The lid",home="collision",section="What the course does to you",zero="no ceiling",plain=0,perMode="No column. An invisible ceiling is the arena's business and".." every mode that wants one builds its own; a leftover lobby lid".." over a round is a roof nobody in that round agreed to.",blurb="an invisible ceiling, this far above the ground",levels={{name="high",above=4000},{name="low",above=2000},{name="no flying at all",above=900},{name="very high",above=8000},{name="you can feel it",above=400},},order={5,3,2,1,4},restore=function()rules.reset_the_lid()end,},{key="climb",id="cm",name="Every climb is that staircase",home="collision",section="What the course does to you",zero="never",plain=0,perMode="No column. A staircase that never ends is a joke for one session".." and a wall in a round, and no mode is measured on a climb it".." cannot finish.",blurb="climb enough on foot and you're back where you started",levels={{name="long climbs only",climb=600},{name="any climb at all",climb=200},{name="only a whole mountain",climb=2400},{name="a single jump is too far",climb=90},},order={4,2,1,3},note=function()return OF.util.asks(OF.modifiers,"climb_note")and OF.modifiers.climb_note()or nil end,restore=function()OF.modifiers.forget_climb()end,},{key="mercy",id="hz",name="The level's hazards",home="harsh",section="What the course does to you",zero="as the game has them",plain=0,perMode="No column. What a course may do to you is what every round is".." balanced against, and a mode that wants the hazards off turns".." them off in its own setup.",blurb="what the course is allowed to do to you",levels={{name="the lava does not burn",lava=true},{name="the quicksand lets go",sand=true},{name="neither lava nor quicksand",lava=true,sand=true},},note=function()return OF.util.asks(OF.modifiers,"mercy_note")and OF.modifiers.mercy_note()or nil end,},{key="sting",id="hi",name="What a hit takes off",home="harsh",section="What the course does to you",zero="as the game has it",plain=0,perMode="No column. How much a hit takes off is the number every".." elimination round counts lives in, so a leftover lobby scale".." would be deciding how long the round lasts.",blurb="every knock from the level's cast; worth more or less",levels={{name="double",factor=2},{name="triple",factor=3},{name="half",factor=0.5},{name="a quarter",factor=0.25},{name="one wedge, whatever it was",wedges=1},{name="every hit is a killing blow",wedges=8},{name="a lottery, one wedge to all eight",lottery=true},},world=function()end,restore=function()OF.modifiers.forget_stings()end,},{key="gas",id="ga",name="The air down there",home="harsh",section="What the course does to you",zero="clean",plain=0,perMode="No column. A round that wants the air down there to be poison".." says so itself; one that does not would inherit a slow death".." nobody in it chose.",blurb="poison gas fills the level from the bottom - climb out of it",levels={{name="the pits",share=0.12},{name="the lower third",share=0.33},{name="most of it",share=0.70},{name="all but the rooftops",share=0.92},{name="nowhere is safe",everywhere=true},},note=function()return OF.util.asks(OF.modifiers,"gas_note")and OF.modifiers.gas_note()or nil end,world=function()end,restore=function()OF.modifiers.clear_gas()end,},{key="fightback",id="fb",name="Moving object speed",section="What the course does to you",home="harsh",zero="no harder than it did",plain=0,perMode="No column. A level that fights back is spice for one session".." and a second opponent in a round, and no mode was balanced".." against one.",blurb="every moving part of the course, lifts too, runs faster",levels={{name="meaner"},{name="nasty"},{name="unfair"},{name="brutal"},{name="the course wants you gone"},},note=function()return OF.util.asks(OF.modifiers,"fight_note")and OF.modifiers.fight_note()or nil end,},{key="conveyor",id="mf",name="Wind",home="harsh",section="What the course does to you",zero="not at all",plain=0,perMode="No column. A floor that pushes is the one thing no round".." scored on standing somewhere can survive, and the rounds that".." are not scored that way gain nothing from it.",blurb="the ground pushes - standing still is not an option",levels={{name="outward",which=1},{name="inward",which=2},{name="round and round",which=3},},note=function()return rules.conveyor_note()end,world=function()if OF.util.asks(OF.ground,"blow")then
OF.ground.blow(rules.step_setting("conveyor","which",1))end
end,restore=function()if OF.util.asks(OF.ground,"unblow")then OF.ground.unblow()end
end,},{key="hud",id="hu",name="Hide the HUD",section="Helpers",plain=0,perMode="No column. Every mode draws its own bar and its own numbers".." over the top, and a round that also took the coins and the".." health away would be hiding what it is asking players to do.",blurb="takes the game's HUD off your screen",world=function()OF.modifiers.wear_hud(true)end,restore=function()OF.modifiers.wear_hud(false)end,},{key="steep",id="sy",name="How steep the ground can be",home="collision",section="Getting around",plain=0,perMode="No column. Which slopes are walkable is the shape of the".." ground a round is walked on, and every mode's arena was".." measured with the course's own angles under it.",zero="as the course was built",blurb="past this angle a slope is a wall, and you have to jump it",levels={{name="nothing past sixty degrees",minY=0.5},{name="nothing past forty-five",minY=0.71},{name="nothing past thirty",minY=0.87},{name="only flat ground is ground",minY=0.95},},note=function()return rules.surface_note("steep")end,world=function()if gLevelValues==nil then return end
gLevelValues.floorNormalMinY=rules.step_setting("steep","minY",ag)end,restore=function()if gLevelValues==nil then return end
gLevelValues.floorNormalMinY=ag
end,},{key="overhang",id="oh",name="What counts as a ceiling",home="collision",section="Getting around",plain=0,perMode="No column, for the same reason as steep: a round is measured".." on the course as it was built, and a ceiling turned into a".." wall is a different set of ledges.",zero="as the course was built",blurb="a ceiling overhang becomes a wall you can kick off",levels={{name="a leaning overhang is a wall",maxY=-0.3},{name="and so is anything past sixty degrees",maxY=-0.5},{name="and past forty-five",maxY=-0.71},{name="only a flat ceiling is a ceiling",maxY=-0.95},},note=function()return rules.surface_note("overhang")end,world=function()if gLevelValues==nil then return end
gLevelValues.ceilNormalMaxY=rules.step_setting("overhang","maxY",ad)end,restore=function()if gLevelValues==nil then return end
gLevelValues.ceilNormalMaxY=ad
end,},{key="shoulders",id="sq",name="How wide you stand",home="collision",section="Getting around",options={{value=0,name="walls barely reach you"},{value=1,name="you can thread a doorway"},{value=2,name="your shoulders stop catching"},{value=3,name="as wide as the game says"},},plain=3,vanilla=3,perMode="No column. How close a wall gets before it pushes back is a".." movement setting, and any round measured on ground covered or".." a point held is measured against the game's own width.",blurb="how close to a wall you get before it pushes back",get=function()
local bw=nil
if gLevelValues~=nil then bw=gLevelValues.wallMaxRadius end
if bw==6 then return 0 end
if bw==12 then return 1 end
if bw==24 then return 2 end
return 3
end,set=function(value)if gLevelValues==nil then return end
local eA={[0]=6,[1]=12,[2]=24}gLevelValues.wallMaxRadius=eA[value]or a7
end,},{key="stopwatch",id="tw",name="The course clock",section="Helpers",plain=0,perMode="Every mode draws a clock of its own, so no round has a ".."reason to keep the lobby's - two clocks on one screen is one ".."too many. Flattened for all of them rather than columned.",blurb="the game's own course clock, running in every course",world=function()rules.course_clock(true)end,restore=function()rules.course_clock(false)end,},{key="poles",id="pl",name="Poles and trees",home="body",section="Getting around",plain=0,perMode="No column. Taking every climb away changes which routes a".." course has, and a round measured on reaching somewhere is".." measured on the routes the course was built with.",blurb="nobody climbs - every way up is a jump",},{key="lives",id="nl",name="Lives",home="harsh",section="The lobby",plain=0,perMode="No column. Last One Standing and Zombies count lives".." themselves, and a leftover cap under a mode that hands out".." three is two rules arguing about one number.",zero="as many as anybody can carry",blurb="the most lives anybody may hold, or none",levels={{name="no lives, counting deaths",cap=100,counter=true},{name="ten",cap=10},{name="five",cap=5},{name="three",cap=3},},world=function()if gLevelValues==nil then return end
gLevelValues.maxLives=rules.step_setting("lives","cap",aM)end,restore=function()if gLevelValues==nil then return end
gLevelValues.maxLives=aM
end,},{key="hiddenfaces",id="hf",name="Hidden entrance paintings",home="vision",section="Sound and screen",blurb="the two hidden entrances show their level's picture",options={{value=0,name="off"},{value=1,name="on"},},vanilla=0,plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"Hidden entrance paintings\" at the game's own walls, and a".." mode that wants its own answer can rules.lend(\"hiddenfaces\", ...)".." it from its own setup.",get=function()return rules.hiddenFaces==true and 1 or 0 end,set=function(value)rules.hiddenFaces=(value==1)end,},{key="boxes",id="xk",name="What the boxes hold",home="caps",section="Out in the courses",zero="whatever the course put in them",blurb="every exclamation box in the game, holding one thing",levels={{name="a wing cap",pick=0},{name="a metal cap",pick=1},{name="a vanish cap",pick=2},{name="a koopa shell",pick=3},{name="ten coins",pick=6},{name="a green mushroom",pick=7},},plain=0,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"What the boxes hold\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"boxes\", ...) it from its".." own setup.",note=function()return rules.boxes_note()end,world=function()rules.fill_the_boxes(rules.step_setting("boxes","pick",nil))end,restore=function()rules.fill_the_boxes(nil)end,},{key="skipintro",id="si",name="The opening cutscene",vanilla=1,section="The lobby",blurb="a first-time player watches Bowser's intro, or skips it",plain=1,perMode="Not in modes.ROUND_RULE_KEYS, and nothing lends it today: a round".." leaves \"The opening cutscene\" at the game's own value, and a mode".." that wants its own answer can rules.lend(\"skipintro\", ...) it from".." its own setup.",note=function()return rules.intro_note()end,options={{value=0,name="off"},{value=1,name="on"},},get=function()return OF.util.flag(gServerSettings.skipIntro)==1 and 0 or 1
end,set=function(value)gServerSettings.skipIntro=(value==0)end,},}
function rules.find(key)
local index=rules.BY_KEY
if index~=nil then return index[key]end
for _,entry in ipairs(rules.LIST)do
if entry.key==key then return entry end
end
return nil
end
local function bK(levels,eX)
local built={{value=0,name=eX or"off"}}if levels==nil or#levels==0 then
table.insert(built,{value=1,name="on"})return built
end
for index,step in ipairs(levels)do
table.insert(built,{value=index,name=step.name})end
return built
end
local c2={}for _,entry in ipairs(rules.LIST)do
if entry.options==nil then
entry.options=bK(entry.levels,entry.zero)
local key=entry.key
local made=entry.get==nil and entry.set==nil
entry.get=entry.get or function()return c2[key]or 0 end
entry.set=entry.set or function(value)c2[key]=value end
entry.ladderOnly=made
end
end
function rules.step(key)
local value=rules.value(key)return type(value)=="number"and value or 0
end
function rules.step_setting(key,field,fallback)
local entry=rules.find(key)if entry==nil or entry.levels==nil then return fallback end
local step=entry.levels[rules.step(key)]if step==nil or step[field]==nil then return fallback end
return step[field]end
local aE={}
local function aG()for _,entry in ipairs(rules.LIST)do
if entry.levels~=nil or entry.world~=nil then
local wanted=rules.step(entry.key)
local have=aE[entry.key]or 0
if have~=0 and have~=wanted then
if entry.restore~=nil then entry.restore()end
aE[entry.key]=nil
have=0
end
if wanted~=0 and have==0 then
if entry.world~=nil then entry.world(wanted)end
aE[entry.key]=wanted
end
end
end
end
rules.sync_world=aG
hook_event(HOOK_ON_LEVEL_INIT,function()for key in pairs(aE)do aE[key]=nil end
aG()end,{group="FREE",lend="of_rules.lua"})rules.SECTIONS={"Between players","The lobby","Coins","Stars","Helpers"}rules.COLLISION_ORDER={"steep","overhang","shoulders","lid","bounce","collision","climb"}rules.SECTION_HELP={["Between players"]="what happens when two players meet - whether they are solid, whether ".."they can fight, and how hard a hit throws somebody",["The lobby"]="settings for the lobby as a whole: who may pause, how many may join, ".."and what the level lets anybody do",["Helpers"]="read-outs the game does not normally give you - radars, timers and the ".."course clock",}
function rules.in_section_order(which)
local out,taken={},{}
local function wanted(entry)if entry.hidden==true and which~=nil then return false end
if which=="look"then return entry.look==true end
if which=="readouts"then return entry.section=="Helpers"end
if which=="page"then
return entry.look~=true and entry.section~="Helpers"and entry.home==nil
end
if which==nil then return true end
return entry.home==which
end
for _,cw in ipairs(rules.SECTIONS)do
local first=true
for _,entry in ipairs(rules.LIST)do
if entry.section==cw then
taken[entry.key]=true
if wanted(entry)then
table.insert(out,{entry=entry,header=first and cw or nil})first=false
end
end
end
end
for _,entry in ipairs(rules.LIST)do
if not taken[entry.key]and wanted(entry)then
table.insert(out,{entry=entry})end
end
if which=="collision"then
local at={}for index,key in ipairs(rules.COLLISION_ORDER)do at[key]=index end
table.sort(out,function(a,b)return(at[a.entry.key]or 99)<(at[b.entry.key]or 99)end)for index,d7 in ipairs(out)do out[index]={entry=d7.entry}end
end
return out
end
function rules.reset_home(which)
local refused=nil
for _,d8 in ipairs(rules.in_section_order(which))do
local entry=d8.entry
if entry.plain~=nil then
local ok,why=rules.ask_set(entry.key,rules.step_of(entry,entry.plain))if ok==false and refused==nil then refused=why end
end
end
if refused~=nil then return false,refused end
return true,"Every setting on this page is back to the game's own."end
function rules.reset_page(which)
local moved,refused=false,nil
for _,d9 in ipairs(rules.in_section_order(which))do
local entry=d9.entry
if entry.plain~=nil and rules.lobby_value(entry.key)~=entry.plain then moved=true end
if rules.can_be_mine(entry.key)and rules.mine_state(entry.key)~=nil then
local ok,why=rules.set_mine(entry.key,nil)if ok==false and refused==nil then refused=why end
end
end
if moved then
local ok,why=rules.reset_home(which)if ok==false or refused==nil then return ok,why end
end
if refused~=nil then return false,refused end
return true
end
function rules.reset_rules_page()
local ok,why=rules.reset_page("page")
local lobby=ok~=false
if OF.util.asks(OF.cheats,"reset_keys")and OF.util.asks(OF.cheats,"drawn_keys")then
lobby=OF.cheats.reset_keys(OF.cheats.drawn_keys("rules"))and lobby
end
if lobby then return true,"This page is back to its defaults, your own boxes off."end
return true,why or"Your own boxes on this page are off - the lobby's ask a higher rank."end
function rules.room_size_note()
local dK=rules.value("roomsize")if type(dK)~="number"then return nil end
local here=#OF.util.connected_players()if here<=dK then return nil end
return OF.lang.fill("@ are here already - this only refuses new arrivals.",here)end
local b2="BoB, WDW, SSL and THI"
function rules.interactions_note()if(rules.value("interactions")or 0)~=3 then return nil end
return OF.lang.t("Touching somebody mends you both, at the water's own pace.")end
function rules.moveban_note()
local step=rules.value("moveban")or 0
if step==0 then return nil end
if step==rules.ROLLED_MOVE_STEP then
local name=rules.option_name(rules.find("moveban"),rules.rolled_ban())if type(name)=="string"then
return OF.lang.fill("In this level: @.",name)end
end
return OF.lang.t("A move you do not have still does something, so nothing is closed off.")end
rules.engineTagsHeld=rules.engineTagsHeld or false
function rules.hold_engine_tags(on)on=on==true
if on==rules.engineTagsHeld then
if on and gServerSettings.nametags~=0 then gServerSettings.nametags=0 end
return false
end
if on and rules.tagsField==nil then
rules.tagsField=OF.util.flag(gServerSettings.nametags)==0 and 0 or 1
end
rules.engineTagsHeld=on
if on then
gServerSettings.nametags=0
else
gServerSettings.nametags=rules.tagsField or 1
end
return true
end
function rules.tag_shape()
local field=gServerSettings.nametags
if rules.engineTagsHeld then field=rules.tagsField or 1 end
if OF.util.flag(field)==0 then return 0 end
local when=rules.tagsWhen
if type(when)~="number"or when<2 or when>4 then return 1 end
return when
end
function rules.nametag_note()
local shape=rules.value("nametags")or 0
if shape<2 then return nil end
if OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()then
return OF.lang.t("A round draws every name tag, as it always did.")end
if(rules.value("health")or 0)==1 then
return OF.lang.t("A hidden name still carries its health meter.")end
return nil
end
function rules.collision_note()
local value=rules.value("collision")or 0
if value==0 then return nil end
return OF.lang.t("Invisible walls are exposed ceilings. This removes them.")end
function rules.secrets_note()
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
local ca=area~=nil and area.numSecrets or nil
if ca==nil or ca<=0 then
return OF.lang.fill("No secrets here - try @",b2)end
local left=ca
if count_objects_with_behavior~=nil and get_behavior_from_id~=nil then
local ok,found=pcall(count_objects_with_behavior,get_behavior_from_id(id_bhvHiddenStarTrigger))if ok and type(found)=="number"then left=found end
end
if left<=0 then
return OF.lang.t("Every secret in this level has been found.")end
return OF.lang.fill("@ still hidden in this level.",left)end
local function bd(base,dX)return tostring(math.floor(base*dX/100/30)).."s"end
function rules.cap_length_note()
local bL=rules.value("caplength")if type(bL)~="number"then return nil end
return OF.lang.fill("@ of wing cap, @ of metal and vanish.",bd(bl,bL),bd(bQ,bL))end
function rules.exit_course_note()
local value=rules.value("exitcourse")or 0
if value==1 then return nil end
return OF.lang.t("No way out of the pause menu until you are standing still.")end
function rules.self_tag_note()if(rules.value("nametags")or 0)==0 then
return OF.lang.t("Nothing while Name tags is off.")end
if(rules.value("selftag")or 0)==0
and#OF.util.connected_players()<=1 then
return OF.lang.t("Alone in the lobby, no tags are drawn until this is on.")end
return nil
end
function rules.split_note()if not OF.util.asks(OF.split,"on")or not OF.split.on()then return nil end
if not OF.util.asks(OF.split,"seed")then
return OF.lang.t("Nothing is written to the save file while this is on.")end
return OF.lang.fill("Everybody started from the lobby's @. Nothing is ".."written to the save file while this is on.",tostring(OF.split.seed()))end
function rules.coin_life_note()if(rules.value("star")or 0)==0 then
return OF.lang.t("Nothing while After a star is leave the level.")end
local every=rules.value("coinlife")or 50
if every==0 then return nil end
if every==50 then
return OF.lang.t("The game's own three: fifty, a hundred, a hundred and fifty.")end
return OF.lang.fill("A 1-Up every @ coins, as often as it comes round.",tostring(every))end
function rules.blue_switch_note()if(rules.value("switchback")or 0)==0 then return nil end
if count_objects_with_behavior==nil or get_behavior_from_id==nil then
return nil
end
local ok,here=pcall(count_objects_with_behavior,get_behavior_from_id(id_bhvBlueCoinSwitch))if not ok or type(here)~="number"then return nil end
if here<=0 then
return OF.lang.t("No blue coin switch in this level.")end
return OF.lang.t("It comes back until its last coin is collected.")end
function rules.forced_of(entry)if entry==nil or type(entry.forced)~="function"then return nil end
local ok,value,reason=pcall(entry.forced)if not ok or value==nil then return nil end
return value,(type(reason)=="string"and reason~="")and reason or nil
end
function rules.hosts_own(entry)return entry~=nil and entry.hostOnly==true
end
function rules.shown_value(key)
local entry=rules.find(key)if entry==nil then return nil end
local c3=rules.forced_of(entry)if c3~=nil then return c3 end
return rules.lobby_value(key)end
function rules.note_of(entry)if entry==nil then return nil end
local _,reason=rules.forced_of(entry)if reason~=nil then return OF.lang.t(reason)end
local note=entry.note
if type(note)~="function"then
return note~=nil and OF.lang.t(note)or nil
end
local ok,text=pcall(note)if not ok or type(text)~="string"or text==""then return nil end
return text
end
function rules.is_switch(entry)
local a1=entry~=nil and entry.options or nil
if a1==nil or#a1~=2 then return false end
return a1[1].name=="off"and a1[2].name=="on"end
function rules.baseline(entry)if entry==nil then return nil end
if entry.vanilla~=nil then return entry.vanilla end
local first=(entry.options or{})[1]return first~=nil and first.value or nil
end
function rules.option_name(entry,value)for _,c4 in ipairs(entry.options or{})do
if c4.value==value then return c4.name end
end
return tostring(value)end
function rules.next_value(entry,value)
local a2=entry.options or{}for index,ea in ipairs(a2)do
if ea.value==value then
local cN=a2[index+1]or a2[1]return cN.value
end
end
return(a2[1]or{value=value}).value
end
function rules.step_of(entry,value)
local dY=entry.options or{}
local best,bM=1,nil
for index,c5 in ipairs(dY)do
if c5.value==value then return index end
local eO=math.abs((tonumber(c5.value)or 0)-(tonumber(value)or 0))if bM==nil or eO<bM then
best,bM=index,eO
end
end
return best
end
function rules.step_count(entry)return#(entry.options or{})end
function rules.value_at(entry,step)
local cx=entry.options or{}
local c6=cx[OF.util.clamp(math.floor(step or 1),1,#cx)]if c6==nil then return nil end
return c6.value
end
local am=160
local R={"ofRules","ofRules2","ofRules3","ofRules4"}rules.WIRE_CHUNK=am
rules.WIRE_KEYS=R
local cO={}rules.BY_KEY={}for _,entry in ipairs(rules.LIST)do
if entry.id~=nil then cO[entry.id]=entry end
rules.BY_KEY[entry.key]=entry
end
local function bR(token)return cO[token]or rules.find(token)end
rules.DIGITS="0123456789abcdefghijklmnopqrstuvwxyz"
local aH=2
local cb=36*36-1
rules.WIRE_WIDTH=aH
rules.WIRE_MAX=cb
function rules.to36(value,width)value=math.floor(tonumber(value)or 0)
local digits=""while value>0 do
local dL=value%36
digits=string.sub(rules.DIGITS,dL+1,dL+1)..digits
value=math.floor(value/36)end
while#digits<(width or 1)do digits="0"..digits end
return digits
end
function rules.from36(text)if type(text)~="string"or text==""then return nil end
local value=0
for index=1,#text do
local at=string.find(rules.DIGITS,string.sub(text,index,index),1,true)if at==nil then return nil end
value=value*36+(at-1)end
return value
end
local function cP(entry,value)value=math.floor(tonumber(value)or 0)if value>=0 and value<=cb then return value end
return rules.value_at(entry,rules.step_of(entry,value))or 0
end
function rules.pack_one(entry,value)if entry==nil or entry.id==nil then return""end
return entry.id..rules.to36(cP(entry,value),aH)end
local eb={mh="starheal",mushroomheal="starheal"}
local function bf(token,value)
local into=eb[token]
local entry=into~=nil and rules.BY_KEY[into]or nil
if entry==nil or value==nil then return nil end
return{id=entry.id,entry=entry,value=(value~=0)and 2 or 0}end
local function bg(found)
local at={}for index=#found,1,-1 do
local pair=found[index]
local first=at[pair.id]if first~=nil and pair.entry.key=="starheal"then
first.value=first.value+pair.value
table.remove(found,index)else
at[pair.id]=pair
end
end
return found
end
function rules.pairs_of(text)
local found={}if type(text)~="string"or text==""then return found end
if string.find(text,"=",1,true)~=nil then
for piece in string.gmatch(text,"[^,]+")do
local token,value=string.match(piece,"^([^=]+)=(-?%d+)$")
local entry=token~=nil and bR(token)or nil
if entry~=nil then
table.insert(found,{id=entry.id,entry=entry,value=tonumber(value)})elseif token~=nil then
local pair=bf(token,tonumber(value))if pair~=nil then table.insert(found,pair)end
end
end
return bg(found)end
for id,digits in string.gmatch(text,"(%a%a)(%w%w)")do
local entry=cO[id]
local value=rules.from36(digits)if entry~=nil and value~=nil then
table.insert(found,{id=id,entry=entry,value=value})elseif entry==nil and value~=nil then
local pair=bf(id,value)if pair~=nil then table.insert(found,pair)end
end
end
return bg(found)end
function rules.parse_text(ec)
local eP={}for _,pair in ipairs(rules.pairs_of(ec))do
eP[pair.entry.key]=pair.value
end
return eP
end
function rules.wire_text(eY,to)return OF.util.joined(R,eY,to)end
local ay,dM,cc=0,nil,nil
local function parse()if cc==nil or dM~=ay then
dM=ay
cc=rules.parse_text(rules.wire_text())end
return cc
end
rules.published=parse
local aV=-10000
local bh=30000
ab.shadowBase=aV
function rules.set_shadows(on)if gLevelValues==nil then return false end
if ab.shadowFirst==nil then
local v=gLevelValues.floorLowerLimitShadow
ab.shadowFirst=(type(v)=="number"and v~=bh)and v or aV
end
ab.shadowsOff=not on
if not on then
gLevelValues.floorLowerLimitShadow=bh
return true
end
local asked=ab.ask.floorLowerLimitShadow
if type(asked)~="number"then asked=ab.shadowFirst end
gLevelValues.floorLowerLimitShadow=asked
return true
end
local a3={}
local bo={}
function rules.lobby_value(key)
local entry=rules.find(key)if entry==nil then return nil end
local bS=parse()[key]if bS~=nil then return bS end
local dt=a3[key]if dt~=nil and entry.get()==dt.wrote then return dt.lobby end
local du=bo[key]if du~=nil and entry.get()==du.wrote then return du.lobby end
return entry.get()end
rules.ROUND_KEY="ofRoundRules"rules.RUN_KEY="ofRunRules"rules.dressFor=nil
function rules.dress_key()
local g=rules.dressFor
if g==nil then
local fg=OF.groups
if fg~=nil and type(fg.mine)=="function"and fg.mine()==fg.RUN then g="RUN"end
end
return g=="RUN"and rules.RUN_KEY or rules.ROUND_KEY
end
function rules.write_key()return rules.dressFor=="RUN"and rules.RUN_KEY or rules.ROUND_KEY
end
function rules.with_run_dress(fn,...)
local was=rules.dressFor
rules.dressFor="RUN"
local ok,a,b=pcall(fn,...)rules.dressFor=was
if not ok then error(a,0)end
return a,b
end
local G=nil
function rules.hold_dress()if G~=nil then return false end
G={}return true
end
function rules.dress_held(key,c7)if G==nil then return false end
local was=G[key]if was==nil then was=gGlobalSyncTable[key]or""end
G[key]=c7
if was~=c7 then rules.apply()end
return true
end
function rules.send_dress()
local ed=G
G=nil
if ed==nil then return false end
for _,key in ipairs({rules.ROUND_KEY,rules.RUN_KEY})do
local cd=ed[key]if cd~=nil and(gGlobalSyncTable[key]or"")~=cd then OF.util.publish(key,cd)end
end
return true
end
do
local cy,bp=nil,nil
function rules.dress_text(key)
local text=G~=nil and G[key]or nil
if text==nil then text=gGlobalSyncTable[key]end
if type(text)~="string"then return""end
return text
end
function rules.round_dress()return rules.dress_text(rules.dress_key())end
function rules.written_dress()return rules.dress_text(rules.write_key())end
local bT,aI=nil,nil
function rules.written_value(key)
local text=rules.written_dress()if aI==nil or bT~=text then
bT,aI=text,rules.parse_text(text)end
return aI[key]end
function rules.round_set()
local text=rules.round_dress()if bp==nil or cy~=text then
cy=text
bp=rules.parse_text(text)end
return bp
end
end
function rules.round_value(key)return rules.round_set()[key]end
function rules.round_holds()if type(OF.groups.free_rules)=="function"then return not OF.groups.free_rules()end
return not OF.groups.free_here()end
function rules.in_force(key)
local entry=rules.find(key)if entry==nil then return nil end
if key=="whereabouts"and OF.groups.keeps_whereabouts()then
return 0
end
if entry.plain==nil and rules.round_set()[key]==nil then
local mine=rules.mine_state(key)if mine~=nil then return mine end
return rules.lobby_value(key)end
if rules.round_holds()then
local named=rules.round_set()[key]if named~=nil then return named end
if entry.plain~=nil then return entry.plain end
end
local mine=rules.mine_state(key)if mine~=nil then return mine end
return rules.lobby_value(key)end
function rules.value(key)return rules.in_force(key)end
rules.MINE={redradar=true,secretradar=true,showsecrets=true,captimer=true,starnumbers=true,hud=true,stopwatch=true,ranktag=true,health=true,selftag=true,}rules.MINE_NEED="costume_self"rules.MINE_STORE="ofRulesMine"rules.PACKET_MINE="rmine"rules.mineWish=rules.mineWish or{}
local aJ=false
local function az()if aJ then return end
aJ=true
if type(OF.store.load)~="function"then return end
local text=OF.store.load(rules.MINE_STORE)if type(text)~="string"then return end
for id,value in string.gmatch(text,"(%w+)=(%-?%d+)")do
for key in pairs(rules.MINE)do
local entry=rules.find(key)if entry~=nil and entry.id==id then rules.mineWish[key]=tonumber(value)end
end
end
end
local function bU()
local parts={}
local keys={}for key in pairs(rules.mineWish)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
local entry=rules.find(key)if entry~=nil then parts[#parts+1]=entry.id.."="..tostring(rules.mineWish[key])end
end
if OF.util.asks(OF.util,"store")then OF.util.store(rules.MINE_STORE,table.concat(parts,","))end
end
function rules.can_be_mine(key)if rules.MINE[key]~=true then return false end
return rules.forced_of(rules.find(key))==nil
end
function rules.mine_state(key)if not rules.can_be_mine(key)then return nil end
az()
local value=rules.mineWish[key]if type(value)~="number"then return nil end
if value==rules.lobby_value(key)then return nil end
return value
end
function rules.mine_any()az()for key in pairs(rules.mineWish)do
if rules.mine_state(key)~=nil then return true end
end
return false
end
function rules.set_mine(key,value)if not rules.can_be_mine(key)then return false,"This rule is the lobby's."end
az()if value~=nil then
value=math.floor(tonumber(value)or 0)
local entry=rules.find(key)
local dN=false
for _,ee in ipairs(entry.options or{})do
if ee.value==value then dN=true end
end
if not dN then return false,"No such setting."end
if value==rules.lobby_value(key)then value=nil end
end
rules.mineWish[key]=value
bU()rules.apply()return true
end
function rules.clear_mine()az()
local had=next(rules.mineWish)~=nil
rules.mineWish={}if had then bU()end
rules.apply()return had
end
function rules.forget_mine()aJ=false
rules.mineWish={}end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)~="table"or data.ofp~=rules.PACKET_MINE then return end
if not OF.util.from_host(data)then return end
if data.what=="clearmine"then
local had=rules.mine_any()rules.clear_mine()if had and OF.util.asks(OF.notify,"show")then
OF.notify.show("The host cleared your own rules","info",4)end
end
end,{group="FREE",lend="of_rules.lua"})
function rules.clear_everyones_mine()if not OF.util.is_host()then return false end
local ef=rules.mine_any()
OF.util.tell_all({ofp=rules.PACKET_MINE,what="clearmine"})rules.clear_mine()return ef
end
function rules.mine_row(panel,entry)
local key=entry.key
local steps=rules.step_count(entry)
local dv=math.max(1,steps-1)
local aA,eZ=rules.panel_value(key)aA=aA or 0
local bx=math.max(0,rules.step_of(entry,aA)-1)
local room=bx>0
local mine=rules.mine_state(key)
local aq=nil
if mine~=nil then aq=math.max(0,rules.step_of(entry,mine)-1)end
local ce=nil
if aq~=nil then ce=aq>0 end
local function c8()
local want=panel.next_mine_level(ce,aq or 1,dv,bx)if want==nil then return nil end
return rules.value_at(entry,want+1)end
local built=panel.two_box({lobbyOn=room,mineBox=panel.mine_shown(ce,room),name=OF.lang.t(entry.name),lobbyNeed="rules",mineNeed=rules.MINE_NEED,r=255,g=255,b=255,onLobby=function()OF.util.report(rules.set_from_panel(key))end,onMine=function()OF.util.report(rules.set_mine(key,c8()))end,})
local function aW(at)if at==nil then return nil end
local name=rules.option_name(entry,rules.value_at(entry,math.max(0,at)+1))if name==nil then name=(at<=0)and"off"or"on"end
return OF.lang.t(name)end
local cf,cz
if dv>1 then
cf,cz=panel.two_box_column(room and aW(bx)or nil,aW(aq),mine~=nil)built=panel.two_slider(built,{steps=dv,room=bx,mine=aq,mayRoom=panel.may("rules"),mayMine=panel.may(rules.MINE_NEED),setRoom=function(wanted)OF.util.report(rules.set_step(key,wanted+1))end,setMine=function(wanted)
OF.util.report(rules.set_mine(key,rules.value_at(entry,wanted+1)))end,clearMine=function()OF.util.report(rules.set_mine(key,nil))end,})elseif mine~=nil then
cf=panel.two_box_level(aW(aq),true)end
built=panel.with_right(built,cf or"")built.rightMine=cz
if rules.suspended(key)then
built=panel.with_help(built,
OF.lang.t("put away until the round ends - your setting is kept"))elseif entry.blurb~=nil then
built=panel.with_help(built,OF.lang.t(entry.blurb))end
if eZ and OF.util.asks(panel,"pending_row")then
built=panel.pending_row(built,aA)end
return built
end
function rules.suspended(key)if not rules.round_holds()then return false end
if rules.forced_of(rules.find(key))~=nil then return false end
return rules.in_force(key)~=rules.lobby_value(key)end
function rules.apply()for _,entry in ipairs(rules.LIST)do
local value
if entry.ladderOnly then
value=rules.lobby_value(entry.key)else
value=rules.in_force(entry.key)end
local lobby=nil
if rules.MINE[entry.key]and not entry.ladderOnly then
if parse()[entry.key]==nil then
lobby=rules.lobby_value(entry.key)else
a3[entry.key]=nil
end
end
local before=nil
if value~=nil and not entry.ladderOnly and rules.round_holds()and parse()[entry.key]==nil
and entry.get()~=value then
before=rules.lobby_value(entry.key)end
if value~=nil and entry.get()~=value then entry.set(value)end
if before~=nil then
bo[entry.key]={lobby=before,wrote=entry.get()}elseif not rules.round_holds()or parse()[entry.key]~=nil then
bo[entry.key]=nil
end
if lobby~=nil then
if value~=nil and value~=lobby and value==rules.mineWish[entry.key]then
a3[entry.key]={lobby=lobby,wrote=entry.get()}else
a3[entry.key]=nil
end
end
end
gLevelValues.hudRedCoinsRadar=false
gLevelValues.hudSecretsRadar=false
if rules.apply_star_doors~=nil then rules.apply_star_doors()end
aG()end
local T={depth=0}
function rules.defer_apply()return T.depth>0
end
local function aN(parts)
local cg=OF.util.chunk_parts(parts,am)if cg==nil or#cg>#R then
local eg=math.floor(am/(2+aH))
OF.util.chat("Too many lobby rules to send ("..tostring(#parts).." of them, "..tostring(#R*eg).." is the limit).","warn")return false
end
local ok=true
T.depth=T.depth+1
for index,dZ in ipairs(R)do
if not OF.util.publish(dZ,cg[index]or"")then ok=false end
end
T.depth=T.depth-1
if T.depth<=0 then rules.apply()end
return ok
end
local function cA(e8)
local parts={}for _,entry in ipairs(rules.LIST)do
local value=e8[entry.key]if value~=nil then
table.insert(parts,rules.pack_one(entry,value))end
end
return aN(parts)end
function rules.publish_text(text)if not OF.util.is_host()then return false end
local parts={}for _,pair in ipairs(rules.pairs_of(text))do
table.insert(parts,rules.pack_one(pair.entry,pair.value))end
return aN(parts)end
function rules.publish_round(text)if not OF.util.is_host()then return false end
local parts={}for _,pair in ipairs(rules.pairs_of(text or""))do
table.insert(parts,rules.pack_one(pair.entry,pair.value))end
local bz=table.concat(parts,"")if#bz>am then
OF.util.chat("The round's rule set is too long to send.","warn")return false
end
local key=rules.write_key()if rules.dress_held(key,bz)then return true end
if key==rules.RUN_KEY then return OF.util.publish(rules.RUN_KEY,bz)end
return OF.util.publish(rules.ROUND_KEY,bz)end
function rules.set_round(key,value)if not OF.util.is_host()then return false end
local entry=rules.find(key)if entry==nil then return false end
local eh=rules.parse_text(rules.written_dress())eh[key]=value
local parts={}for _,other in ipairs(rules.LIST)do
if eh[other.key]~=nil then
table.insert(parts,rules.pack_one(other,eh[other.key]))end
end
return rules.publish_round(table.concat(parts,""))end
function rules.round_text()
local wanted={}for _,entry in ipairs(rules.LIST)do
if entry.plain~=nil then wanted[entry.id]=entry.plain end
end
local parts,ei={},{}for _,pair in ipairs(rules.pairs_of(rules.wire_text()))do
ei[pair.id]=true
local value=wanted[pair.id]if value==nil then value=pair.value end
table.insert(parts,rules.pack_one(pair.entry,value))end
for _,entry in ipairs(rules.LIST)do
if entry.plain~=nil and not ei[entry.id]and rules.lobby_value(entry.key)~=entry.plain then
table.insert(parts,rules.pack_one(entry,entry.plain))end
end
return table.concat(parts,"")end
function rules.snapshot()
local c9={}for _,entry in ipairs(rules.LIST)do
c9[entry.id]=rules.value(entry.key)end
return{text=rules.wire_text(),values=c9}end
function rules.restore_text(dw)if type(dw)~="table"then return nil end
local ej,parts={},{}for _,pair in ipairs(rules.pairs_of(dw.text or""))do
ej[pair.id]=true
table.insert(parts,rules.pack_one(pair.entry,pair.value))end
for _,pair in ipairs(rules.pairs_of(rules.wire_text()))do
local was=(dw.values or{})[pair.id]if not ej[pair.id]and was~=nil then
table.insert(parts,rules.pack_one(pair.entry,was))end
end
return table.concat(parts,"")end
function rules.would_change_for_round()
local eQ=parse()for _,entry in ipairs(rules.LIST)do
if entry.plain~=nil and eQ[entry.key]~=nil
and eQ[entry.key]~=entry.plain then
return true
end
end
return false
end
function rules.changed_line(before,after)
local was,now=rules.parse_text(before),rules.parse_text(after)
local moved,only=0,nil
for _,entry in ipairs(rules.LIST)do
if was[entry.key]~=now[entry.key]then
moved=moved+1
only=entry
end
end
if moved==0 then return nil end
if moved==1 then
return OF.lang.fill("@ - @",only.name,rules.option_name(only,now[only.key]))end
return OF.lang.fill("@ rules changed",tostring(moved))end
local function ch(entry,value,aK)
local ek=OF.util.asks(OF.notify,"credit")and OF.notify.credit(aK,OF.lang.fill("@ - @",entry.name,rules.option_name(entry,value)))if not ek then
OF.notify.send_all("@ - @","info",4,entry.name,rules.option_name(entry,value))end
local note=rules.note_of(entry)if note~=nil and aK~=nil
and OF.util.asks(OF.notify,"send_to")then
OF.notify.send_to(network_global_index_from_local(aK),"@","quiet",4,note)end
end
function rules.set_many(wanted,dO,cQ)if not OF.util.is_host()then return false,"Only the host sets the rules."end
if type(wanted)~="table"then return false,"No such rule."end
local chosen={}for _,want in ipairs(wanted)do
local entry=rules.find(want.key)if entry==nil then return false,"No such rule."end
table.insert(chosen,{entry=entry,value=want.value})end
if#chosen==0 then return true end
local dP=rules.parse_text(rules.wire_text())for _,other in ipairs(rules.LIST)do
if dP[other.key]==nil then dP[other.key]=rules.lobby_value(other.key)end
end
for _,pick in ipairs(chosen)do dP[pick.entry.key]=pick.value end
if not cA(dP)then
return false,"That is too much to send to the lobby at once."end
if dO~=true then
for _,pick in ipairs(chosen)do
if pick.entry.key=="skipintro"then
OF.util.store(rules.INTRO_KEY,tostring(pick.value))end
end
end
if not dO then
for _,pick in ipairs(chosen)do
ch(pick.entry,pick.value,cQ)end
end
return true
end
function rules.set(key,value,eB,cR)return rules.set_many({{key=key,value=value}},eB,cR)end
function rules.pin_the_room()if not OF.util.is_host()then return false end
local e9=rules.parse_text(rules.wire_text())
local missing={}for _,entry in ipairs(rules.LIST)do
if e9[entry.key]==nil then
table.insert(missing,{key=entry.key,value=rules.lobby_value(entry.key)})end
end
if#missing==0 then return true end
return rules.set_many(missing,true)end
local U={}
local function b3()if rules.round_holds()then return true end
return OF.groups.busy()end
local function bV(key)
local cB=(rules.dressFor=="RUN"and"RUN:"or"")..key
local bN=U[cB]if bN==nil then
bN={round=b3(),holders={},count=0,wants={},order={}}if not bN.round then bN.was=rules.lobby_value(key)end
U[cB]=bN
end
return bN
end
local function bW(bO,bA,value)if not bO.holders[bA]then
bO.holders[bA]=true
bO.count=bO.count+1
table.insert(bO.order,bA)end
bO.wants[bA]=value
end
function rules.local_pause_anywhere(value)if gServerSettings==nil then return nil end
local was=gServerSettings.pauseAnywhere
if was~=value then gServerSettings.pauseAnywhere=value end
return was
end
function rules.local_player_list(want)if gServerSettings==nil then return nil end
local was=gServerSettings.enablePlayerList
if was~=want then gServerSettings.enablePlayerList=want end
return was
end
function rules.lend(key,da,value)if not OF.util.is_host()then return false end
if da==nil or value==nil then return false end
if rules.find(key)==nil then return false end
local el=bV(key)bW(el,da,value)if el.round then
if rules.written_value(key)~=value then
return rules.set_round(key,value)end
return true
end
if rules.lobby_value(key)~=value then
return rules.set(key,value,true)end
return true
end
function rules.lend_many(wanted,db)if not OF.util.is_host()then return false end
if type(wanted)~="table"or db==nil then return false end
local bq,a4={},nil
for _,want in ipairs(wanted)do
if want.value~=nil and rules.find(want.key)~=nil then
local eo=bV(want.key)bW(eo,db,want.value)if eo.round then
if rules.written_value(want.key)~=want.value then
if a4==nil then
a4=rules.parse_text(rules.written_dress())end
a4[want.key]=want.value
end
elseif rules.lobby_value(want.key)~=want.value then
table.insert(bq,{key=want.key,value=want.value})end
end
end
local ok=true
if a4~=nil then
local parts={}for _,entry in ipairs(rules.LIST)do
if a4[entry.key]~=nil then
table.insert(parts,rules.pack_one(entry,a4[entry.key]))end
end
ok=rules.publish_round(table.concat(parts,""))end
if#bq==0 then return ok end
local e_,why=rules.set_many(bq,true)if not e_ then return false,why end
return ok
end
function rules.give_back(key,aX)if not OF.util.is_host()then return false end
local cC=(rules.dressFor=="RUN"and"RUN:"or"")..key
local P=U[cC]if P==nil or aX==nil then return false end
if not P.holders[aX]then return false end
P.holders[aX]=nil
P.count=P.count-1
P.wants[aX]=nil
for at=#P.order,1,-1 do
if P.order[at]==aX then table.remove(P.order,at)end
end
local e0=P.count<=0
local wanted=P.was
if not e0 then
wanted=P.wants[P.order[#P.order]]else
U[cC]=nil
end
if P.round then
if rules.written_value(key)~=wanted then
return rules.set_round(key,wanted)end
return true
end
if wanted~=nil and rules.lobby_value(key)~=wanted then
return rules.set(key,wanted,true)end
return true
end
function rules.round_release()if not OF.util.is_host()then return false end
local run=rules.dressFor=="RUN"for key,e1 in pairs(U)do
if e1.round and(string.sub(key,1,4)=="RUN:")==run then U[key]=nil end
end
return rules.publish_round("")end
function rules.ask_set(key,step)if not OF.perms.can("rules")then return false,"Your rank cannot do that."end
local entry=rules.find(key)if entry==nil then return false,"No such rule."end
if rules.hosts_own(entry)and not OF.util.is_host()then
return false,"Only the host changes that one."end
local value=rules.value_at(entry,step)if value==nil then return false,"No such setting for that rule."end
if OF.util.is_host()then return rules.set(key,value,false,0)end
if entry.id==nil then return false,"That rule cannot travel."end
if OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does("rule",entry.id,step)if ok and OF.util.asks(OF.panel,"want")then OF.panel.want("rule",key,value)end
return ok,why
end
return false,"No host to ask yet - try again in a second."end
function rules.set_here(bB,id,step)if not OF.util.is_host()then return false,"Only the host sets the rules."end
if bB==nil then return false,"Who asked?"end
if OF.perms.tier(bB)<OF.perms.required("rules",bB)then
return false,"Your rank cannot do that."end
local entry=bR(tostring(id))if entry==nil then return false,"No such rule."end
if rules.hosts_own(entry)and not OF.util.is_host_player(bB)then
return false,"Only the host changes that one."end
local value=rules.value_at(entry,math.floor(tonumber(step)or 0))if value==nil then return false,"No such setting for that rule."end
return rules.set(entry.key,value,false,bB)end
function rules.panel_value(key)
local dc=rules.lobby_value(key)if OF.util.asks(OF.panel,"wanted")then
local ep=OF.panel.wanted("rule",key,dc)if ep~=nil then return ep,true end
end
return dc,false
end
function rules.set_from_panel(key)
local entry=rules.find(key)if entry==nil then return false,"No such rule."end
if entry.order~=nil then
local fa=rules.drawn_pos(entry,rules.step_of(entry,rules.panel_value(key)))
local d_=fa%rules.step_count(entry)+1
return rules.ask_set(key,rules.step_at_pos(entry,d_))end
local wanted=rules.step_of(entry,rules.next_value(entry,rules.panel_value(key)))return rules.ask_set(key,wanted)end
function rules.set_step(key,step)return rules.ask_set(key,step)end
function rules.drawn_pos(entry,step)if entry==nil or entry.order==nil or step==nil or step<=1 then return step end
for fc,level in ipairs(entry.order)do
if level+1==step then return fc+1 end
end
return step
end
function rules.step_at_pos(entry,dd)if entry==nil or entry.order==nil or dd==nil or dd<=1 then return dd end
local level=entry.order[dd-1]return level~=nil and(level+1)or dd
end
local function aY(fn)for _,bi in ipairs({id_bhvStarDoor,id_bhvDoor})do
if bi~=nil then
local object=obj_get_first_with_behavior_id(bi)while object~=nil do
fn(object)object=obj_get_next_with_same_behavior_id(object)end
end
end
end
local ah={}
local function ci(object)return tostring(math.floor(object.oPosX or 0))..":"..tostring(math.floor(object.oPosY or 0))..":"..tostring(math.floor(object.oPosZ or 0))end
local function bX()if not OF.util.asks(OF.split,"on")then return nil end
if not OF.split.on()then return nil end
return OF.split.got(0)end
local J=false
local X=nil
function rules.stairs_wish()if J then return X end
return gLevelValues.infiniteStairsRequirement
end
function rules.set_stairs(value)if not J then
gLevelValues.infiniteStairsRequirement=value
return
end
X=value
local wants=value-(bX()or 0)if wants<0 then wants=0 end
gLevelValues.infiniteStairsRequirement=wants
end
local ak=255
local function ai()
local got=bX()if rules.doorsOpen then
aY(function(object)object.oBehParams=object.oBehParams%16777216
end)ah={}elseif got~=nil then
aY(function(object)
local key=ci(object)
local rest=object.oBehParams%16777216
local was=ah[key]if was==nil then
was=math.floor(object.oBehParams/16777216)ah[key]=was
end
local wants=was-(got or 0)if wants<0 then wants=0 end
if wants>ak then wants=ak end
object.oBehParams=rest+wants*16777216
end)elseif next(ah)~=nil then
aY(function(object)
local key=ci(object)
local was=ah[key]if was==nil then return end
object.oBehParams=object.oBehParams%16777216+was*16777216
end)ah={}end
if got~=nil then
if not J then
local wanted=gLevelValues.infiniteStairsRequirement
if type(wanted)~="number"then wanted=70 end
X=wanted
J=true
end
local wants=X-got
if wants<0 then wants=0 end
gLevelValues.infiniteStairsRequirement=wants
elseif J then
gLevelValues.infiniteStairsRequirement=X
J=false
X=nil
end
end
rules.aim_star_gates=ai
rules.apply_star_doors=ai
hook_event(HOOK_ON_LEVEL_INIT,function()ah={}ai()end,{group="FREE",lend="of_rules.lua"})
local br=1
local function cS(fd)return math.floor(fd*9/16)end
local bY=350
local cj=bY*bY
local function bj(object)
local me=gNetworkPlayers[0]if me==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local fi=entry.np
local m=gMarioStates[entry.localIndex]if fi~=nil and m~=nil and m.pos~=nil
and OF.groups.seen_here(entry.localIndex)then
local dx=m.pos.x-object.oPosX
local dy=m.pos.y-object.oPosY
local dz=m.pos.z-object.oPosZ
if dx*dx+dy*dy+dz*dz<cj then return true end
end
end
return false
end
local function bC(object)
local fh=OF.groups
if not(fh~=nil and OF.util.asks(fh,"mine")and fh.mine()==fh.RUN)then
return false
end
local need=math.floor((object.oBehParams or 0)/0x1000000)%0x100
if need<=0 then return false end
local m=gMarioStates[0]return m==nil or(m.numStars or 0)<need
end
rules.BBH_BACK_DOOR_ROOM=28
function rules.door_never_held(object)if object==nil or COURSE_BBH==nil then return false end
local np=gNetworkPlayers[0]if np==nil or np.currCourseNum~=COURSE_BBH then return false end
if object.oDoorUnkF8~=rules.BBH_BACK_DOOR_ROOM then return false end
local m=gMarioStates[0]
local eR=m~=nil and m.area~=nil and m.area.camera or nil
return not(eR~=nil and CAMERA_MODE_NEWCAM~=nil and eR.mode==CAMERA_MODE_NEWCAM)end
local function aB()
local mode=rules.doorsMode or 0
if mode==0 or mode==3 then return end
if obj_get_first_with_behavior_id==nil or id_bhvDoor==nil then return end
local object=obj_get_first_with_behavior_id(id_bhvDoor)while object~=nil do
if not OF.util.has_flag(object.oInteractType,INTERACT_WARP_DOOR)and not bC(object)and not rules.door_never_held(object)and(mode==1 or bj(object))then
local eS=object.header~=nil and object.header.gfx or nil
local dA=eS~=nil and eS.animInfo or nil
local dB=dA~=nil and dA.curAnim or nil
if dB~=nil and(dB.loopEnd or 0)>2 then
object.oAction=br
dA.animFrame=cS(dB.loopEnd-2)end
end
object=obj_get_next_with_same_behavior_id(object)end
end
local a8=1
local a9=2
local function b4(bD,index)
local dC,best,bs=bD[index],nil,nil
for other=1,#bD do
if other~=index then
local dx=bD[other].oPosX-dC.oPosX
local dy=bD[other].oPosY-dC.oPosY
local dz=bD[other].oPosZ-dC.oPosZ
local eq=dx*dx+dy*dy+dz*dz
if bs==nil or eq<bs then
best,bs=other,eq
end
end
end
return best
end
local function ae()
local mode=rules.doorsMode or 0
if mode==0 then return end
if obj_get_first_with_behavior_id==nil or id_bhvStarDoor==nil then return end
local always=(mode~=2)
local ao,ck={},{}
local object=obj_get_first_with_behavior_id(id_bhvStarDoor)while object~=nil do
ao[#ao+1]=object
ck[#ao]=not bC(object)and(always or bj(object))object=obj_get_next_with_same_behavior_id(object)end
if not always then
local cD={}for index=1,#ao do cD[index]=b4(ao,index)end
for _=1,#ao do
local de=false
for index=1,#ao do
local other=cD[index]if not ck[index]and other~=nil and ck[other]then
ck[index]=true
de=true
end
end
if not de then break end
end
end
for index=1,#ao do
if ck[index]then
local dD=ao[index]
local df=dD.oAction or 0
if df==0 then
dD.oAction=a8
elseif df==a9 then
dD.oTimer=0
end
end
end
end
rules.hold_star_doors_open=ae
rules.hold_doors_open=aB
local a5=false
local aa=nil
local aO=17999
local function cu()return OF.util.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)end
local function aL(on)if OF.util~=nil and type(OF.util.hud_set_base)=="function"then
OF.util.hud_set_base(HUD_DISPLAY_FLAG_TIMER,on)return
end
local flags=cu()if type(flags)~="number"then return end
local dQ=OF.util.has_flag(flags,HUD_DISPLAY_FLAG_TIMER)if on and not dQ then
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_FLAGS,flags+HUD_DISPLAY_FLAG_TIMER)elseif not on and dQ then
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_FLAGS,flags-HUD_DISPLAY_FLAG_TIMER)end
end
function rules.course_clock(on)a5=on and true or false
if a5 then
aa=OF.util.optional("get_network_area_timer",nil)aL(true)
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_TIMER,0)return
end
aa=nil
aL(false)
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_TIMER,0)end
function rules.course_clock_on()return a5
end
local function al()if not a5 then return end
if OF.util.optional("level_control_timer_running",0)~=0 then return end
local now=OF.util.optional("get_network_area_timer",nil)if type(now)~="number"then return end
if type(aa)~="number"or now<aa then aa=now end
aL(true)
local bP=now-aa
if bP>aO then bP=aO end
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_TIMER,bP)end
rules.wind_course_clock=al
hook_event(HOOK_UPDATE,al,{group="FREE",lend="of_rules.lua"})hook_event(HOOK_UPDATE,aB,{group="FREE",lend="of_rules.lua"})hook_event(HOOK_UPDATE,ae,{group="FREE",lend="of_rules.lua"})
local dE=CANNON_TRAP_DOOR_ACT_OPEN or 3
local function aZ()if not rules.cannonsOpen then return end
if obj_get_first_with_behavior_id==nil or id_bhvCannonClosed==nil then return end
if OF.util.asks(OF.levelfix,"cannons_sealed")and OF.levelfix.cannons_sealed()then
return
end
local object=obj_get_first_with_behavior_id(id_bhvCannonClosed)while object~=nil do
local cT=obj_get_next_with_same_behavior_id(object)if object.activeFlags~=ACTIVE_FLAG_DEACTIVATED then
object.oAction=dE
object.activeFlags=ACTIVE_FLAG_DEACTIVATED
end
object=cT
end
end
rules.open_cannons=aZ
hook_event(HOOK_UPDATE,aZ,{group="FREE",lend="of_rules.lua"})
local bE=0x1A
local aC=nil
local function av(m)if m==nil or m.playerIndex~=0 then return false end
local cl=tonumber(m.health)if cl==nil then
aC=nil
return false
end
local before=aC
aC=cl
if rules.waterMends then return false end
if before==nil then return false end
if cl-before~=bE then return false end
if not OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)then return false end
if OF.util.has_flag(m.action,ACT_FLAG_INTANGIBLE)then return false end
m.health=before
aC=before
return true
end
rules.refuse_the_water=av
hook_event(HOOK_MARIO_UPDATE,av,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_rules.lua"})do
local b5=bE
local bZ=0x880
local function bF(a,b)if a==nil or b==nil then return false end
local cm,cn=a.marioObj,b.marioObj
if cm==nil or cn==nil then return false end
if cm.oIntangibleTimer~=0 or cn.oIntangibleTimer~=0 then
return false
end
local cU,cV=a.marioBodyState,b.marioBodyState
if cU==nil or cV==nil then return false end
if cU.mirrorMario or cV.mirrorMario then return false end
local bG,bH=cU.torsoPos,cV.torsoPos
if bG==nil or bH==nil then return false end
local cE=bG.y-cm.hitboxDownOffset
local cF=bH.y-cn.hitboxDownOffset
local dx=bG.x-bH.x
local dz=bG.z-bH.z
local dg=(cm.hitboxRadius+cn.hitboxRadius)*1.75
if dg*dg<=(dx*dx+dz*dz)then return false end
local e2=cm.hitboxHeight+cE
local e3=cn.hitboxHeight+cF
if cE>e3 or e2<cF then return false end
return true
end
function rules.heal_on_touch(m)if m==nil or m.playerIndex~=0 then return false end
if rules.step("interactions")~=3 then return false end
local co=tonumber(m.health)if co==nil or co>=bZ then return false end
local me=gNetworkPlayers[0]if me==nil then return false end
local cp=false
for _,row in ipairs(OF.util.connected_players())do
local dF=row.localIndex
if dF~=0 and row.np~=nil
and OF.groups.seen_here(dF)and bF(m,gMarioStates[dF])then
cp=true
break
end
end
if not cp then return false end
m.health=math.min(co+b5,bZ)return true
end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,rules.heal_on_touch,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_rules.lua"})hook_event(HOOK_ALLOW_INTERACT,function(m,fe,aw)if m==nil or m.playerIndex~=0 then return end
local dh=OF.util.asks(OF.cheats,"round_unseen")and OF.cheats.round_unseen(0)if not dh then return end
for _,kind in ipairs(ey)do
if aw==kind then return false end
end
if N[aw]~=nil
and not b6(m,fe,aw)then
return false
end
end,{group="FREE",lend="of_rules.lua"})
local di=30
rules.graceSeconds=2
function rules.in_spawn_grace()
local frames=rules.spawn_grace_frames()if frames<=0 then return false end
local dR=OF.util.optional("get_network_area_timer",nil)if type(dR)~="number"then return false end
return dR<frames
end
function rules.spawn_grace_frames()
local seconds=rules.graceSeconds
if type(seconds)~="number"or seconds<=0 then return 0 end
return math.floor(seconds*di)end
function rules.may_attack(ax,a_)if ax==nil or a_==nil then return true end
local e7=OF.groups
local b_=e7==nil or type(e7.of)~="function"or e7.of(ax.playerIndex)~=e7.FREE or e7.of(a_.playerIndex)~=e7.FREE
if b_ and OF.util.asks(OF.gamemodes,"state")and OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then
return false
end
if rules.in_spawn_grace()then return false end
if OF.util.asks(OF.jail,"is_jailed")then
if OF.jail.is_jailed(a_.playerIndex)then return false end
if OF.jail.is_jailed(ax.playerIndex)then return false end
end
if OF.util.asks(OF.catapult,"refuses_pvp")and OF.catapult.refuses_pvp(ax,a_)then return false end
if b_ and OF.util.asks(OF.gamemodes,"may_attack")and OF.gamemodes.may_attack(ax,a_)==false then
return false
end
return true
end
hook_event(HOOK_ALLOW_PVP_ATTACK,function(dG,er,ex)if rules.may_attack(dG,er)then return end
return false
end,{group="FREE",lend="of_rules.lua"})
local cq=-1
local dj={[1]={[ACT_LONG_JUMP]=ACT_JUMP},[2]={[ACT_GROUND_POUND]=ACT_FREEFALL},[3]={[ACT_DIVE]=ACT_JUMP},[4]={[ACT_LONG_JUMP]=ACT_JUMP,[ACT_DIVE]=ACT_JUMP},[5]={[ACT_BACKFLIP]=ACT_JUMP,[ACT_SIDE_FLIP]=ACT_JUMP},[6]={[ACT_DOUBLE_JUMP]=ACT_JUMP,[ACT_TRIPLE_JUMP]=ACT_JUMP},[7]={[ACT_BACKFLIP]=ACT_JUMP,[ACT_SIDE_FLIP]=ACT_JUMP,[ACT_DIVE]=ACT_JUMP},[8]={[ACT_GROUND_POUND]=ACT_FREEFALL,[ACT_DIVE]=ACT_JUMP},[9]={[ACT_LONG_JUMP]=ACT_JUMP,[ACT_BACKFLIP]=ACT_JUMP,[ACT_SIDE_FLIP]=ACT_JUMP,[ACT_DOUBLE_JUMP]=ACT_JUMP,[ACT_TRIPLE_JUMP]=ACT_JUMP,[ACT_DIVE]=ACT_JUMP,[ACT_GROUND_POUND]=ACT_FREEFALL},[10]={[ACT_LONG_JUMP]=ACT_JUMP,[ACT_BACKFLIP]=ACT_JUMP,[ACT_SIDE_FLIP]=ACT_JUMP},}
local aj={1,2,3}rules.ROLLED_MOVE_STEP=11
function rules.rolled_ban()
local ff=gNetworkPlayers[0]if ff==nil then return aj[1]end
local level=ff.currLevelNum
if type(level)~="number"then return aj[1]end
return aj[(level%#aj)+1]end
function rules.moves_ban_step()
local step=rules.movesGone or 0
if step==rules.ROLLED_MOVE_STEP then return rules.rolled_ban()end
return step
end
function rules.forbidden_move(m,es)if m==nil or m.playerIndex~=0 then return nil end
local taken=dj[rules.moves_ban_step()]if taken==nil then return nil end
return taken[es]end
function rules.denied_move(m,dl)
local cG=rules.forbidden_move(m,dl)if cG~=nil then return cG end
if OF.util.asks(OF.modifiers,"substitute_move")then
return OF.modifiers.substitute_move(m,dl)end
return nil
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,et)return rules.forbidden_move(m,et)end,{group="FREE",lend="of_rules.lua"})
local function cr(m)if m==nil or m.playerIndex~=0 then return cq end
local cH=rules.denied_move(m,m.action)if cH==nil then return cq end
set_mario_action(m,cH,0)return 1
end
local bI={ACT_LONG_JUMP,ACT_BACKFLIP,ACT_SIDE_FLIP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,ACT_DIVE,ACT_GROUND_POUND,}for _,eu in ipairs(bI)do
hook_mario_action(eu,{every_frame=cr})end
function rules.held_moves()
local list={}for index,ev in ipairs(bI)do list[index]=ev end
return list
end
for _,a6 in ipairs(R)do
hook_on_sync_table_change(gGlobalSyncTable,a6,a6,function(tag,dm)ay=ay+1
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(a6)then
return
end
if not rules.defer_apply()then rules.apply()end
local dH=OF.util.asks(OF.notify,"credits_on")and OF.notify.credits_on()
local d0=OF.util.asks(OF.guard,"putting_back")and OF.guard.putting_back()if OF.util.asks(OF.notify,"show")and not dH and not d0 then
local line=rules.changed_line(rules.wire_text(a6,dm),rules.wire_text())if line~=nil then OF.notify.show("@","quiet",3,line)end
end
end)end
hook_on_sync_table_change(gGlobalSyncTable,rules.ROUND_KEY,rules.ROUND_KEY,
function()if OF.util.asks(OF.guard,"repair")and OF.guard.repair(rules.ROUND_KEY)then
return
end
rules.apply()end)hook_on_sync_table_change(gGlobalSyncTable,rules.RUN_KEY,rules.RUN_KEY,
function()if OF.util.asks(OF.guard,"repair")and OF.guard.repair(rules.RUN_KEY)then
return
end
rules.apply()end)rules.roundWas=nil
function rules.watch_the_round()
local now=rules.round_holds()==true
if now==rules.roundWas then return false end
rules.roundWas=now
rules.apply()return true
end
hook_event(HOOK_UPDATE,function()rules.watch_the_round()end,{group="FREE",lend="of_rules.lua"})hook_event(HOOK_ON_SYNC_VALID,function()rules.apply()end,{group="FREE",lend="of_rules.lua"})hook_event(HOOK_ON_MODS_LOADED,function()rules.note_rest()if not OF.util.is_host()then return end
if rules.wire_text()~=""then return end
local kept=OF.store.load(rules.INTRO_KEY,"")if kept=="0"or kept=="1"then
gServerSettings.skipIntro=(kept=="0")end
local eT={}for _,entry in ipairs(rules.LIST)do eT[entry.key]=rules.lobby_value(entry.key)end
cA(eT)end,{group="FREE",lend="of_rules.lua"})
function rules.intro_note()if OF.util.flag(gServerSettings.skipIntro)==1 then return nil end
return OF.lang.t("Only somebody on a brand new save file ever sees it.")end
hook_event(HOOK_ALLOW_INTERACT,function(m,_,cs)if rules.step("poles")<=0 then return end
if m==nil or m.playerIndex~=0 then return end
if cs==INTERACT_POLE then return false end
end,{group="FREE",lend="of_rules.lua"})
function rules.surface_note(key)if(rules.value(key)or 0)==0 then return nil end
return OF.lang.t("Moving platforms change now; the ground itself changes ".."when the next course loads.")end
function rules.conveyor_note()if(rules.value("conveyor")or 0)==0 then return nil end
if not OF.util.asks(OF.ground,"blow_spared")then return nil end
local dn=OF.ground.blow_spared()if type(dn)~="number"or dn<=0 then return nil end
return OF.lang.t("The lava, the pits and the warps keep their own job and do not push.")end
function rules.boxes_note()if rules.step("boxes")<=0 then return nil end
return OF.lang.t("A box a course put a star in still holds the star.")end
function rules.rows_for(panel,which,e4)
local rows={}for _,bJ in ipairs(rules.in_section_order(which))do
local entry=bJ.entry
local key=entry.key
local steps=rules.step_count(entry)
local cI=rules.can_be_mine(key)and rules.mine_row(panel,entry)or nil
local aD,dI=rules.panel_value(key)
local step=rules.step_of(entry,aD)if bJ.header~=nil and not e4 then
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t(bJ.header)),rules.SECTION_HELP[bJ.header]))end
if cI~=nil then
table.insert(rows,cI)else
local a0=rules.option_name(entry,dI and aD or rules.shown_value(key))
local text,dp,level,dq
if rules.is_switch(entry)then
dp=(a0=="on")text=panel.tick(dp,entry.name)elseif steps==2 then
dq=((dI and aD or rules.shown_value(key))~=rules.baseline(entry))text=entry.name
level=a0
else
text=entry.name..": "..a0
end
local e5=rules.hosts_own(entry)and panel.host_row
or panel.gated_row
local built=e5("rules",text,255,255,255,function()OF.util.report(rules.set_from_panel(key))end)if level~=nil and steps<=2 then
built=panel.picker_row(built,OF.lang.t(level),dq)end
if steps>2 then
built=panel.with_slider(built,rules.drawn_pos(entry,step)-1,steps-1,function(wanted)
OF.util.report(rules.set_step(key,rules.step_at_pos(entry,wanted+1)))end)end
if rules.suspended(key)then
built=panel.with_help(built,
OF.lang.t("put away until the round ends - your setting is kept"))elseif entry.blurb~=nil then
built=panel.with_help(built,OF.lang.t(entry.blurb))end
if dI and OF.util.asks(panel,"pending_row")then
built=panel.pending_row(built,aD)end
table.insert(rows,built)end
local note=rules.note_of(entry)if note~=nil then
table.insert(rows,panel.label_row("   "..note))end
end
return rows
end
function rules.look_rows(panel)return rules.rows_for(panel,"look",true)end
function rules.dress_the_mirror(cW,cv)if cW==nil then return false end
if OF.groups.hides_reflection(cv)then
local flags=cW.node~=nil and cW.node.flags or nil
if type(flags)=="number"and OF.util.has_flag(flags,GRAPH_RENDER_ACTIVE)then
cW.node.flags=flags-GRAPH_RENDER_ACTIVE
end
return true
end
return false
end
hook_event(HOOK_MIRROR_MARIO_RENDER,rules.dress_the_mirror,{group="FREE",lend="of_rules.lua"})
function rules.build_page(panel)
local rows={}table.insert(rows,panel.label_row("These reach everybody at once."))if panel.page_reset_row~=nil then
table.insert(rows,panel.page_reset_row("rules",rules.reset_rules_page))end
if OF.util.asks(OF.cheats,"box_door_row")then
table.insert(rows,OF.cheats.box_door_row(panel))end
for _,built in ipairs(rules.rows_for(panel,"page"))do
table.insert(rows,built)end
if OF.util.asks(OF.cheats,"home_rows")then
for _,r in ipairs(OF.cheats.home_rows(panel,"rules"))do table.insert(rows,r)end
end
for _,r in ipairs(OF.util.asks(OF.modifiers,"build_rows")and OF.modifiers.build_rows(panel,"rules")or{})do
table.insert(rows,r)end
table.insert(rows,panel.back_row("control"))return rows
end
rules.deaths=0
rules.deathsOn=false
rules.lastLives=nil
rules.wasBubbled=false
rules.lastDeathAt=-1000
function rules.counting_deaths()return rules.step_setting("lives","counter",nil)==true
end
function rules.watch_deaths(m)if m==nil or m.playerIndex~=0 then return end
if not OF.groups.free_here()then
rules.lastLives=nil
rules.wasBubbled=m.action==ACT_BUBBLED
return
end
if not rules.counting_deaths()then
rules.deathsOn=false
rules.lastLives=nil
return
end
if not rules.deathsOn then
rules.deathsOn=true
rules.deaths=0
rules.lastLives=nil
rules.wasBubbled=false
end
local now=OF.util.optional("get_global_timer",0)or 0
local dS=tonumber(m.numLives)or 0
local cJ=m.action==ACT_BUBBLED
local e6=(rules.lastLives~=nil and dS<rules.lastLives)or(cJ and not rules.wasBubbled)if e6 and now-rules.lastDeathAt>30 then
rules.deaths=rules.deaths+1
rules.lastDeathAt=now
end
rules.wasBubbled=cJ
if dS<99 then m.numLives=99 end
rules.lastLives=tonumber(m.numLives)or 99
end
hook_event(HOOK_MARIO_UPDATE,rules.watch_deaths,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_rules.lua"})rules.SKULL={"..########..",".##########.","############","############","##...##...##","#....##....#","##..####..##","#####..#####",".####..####.","..########..","..#.#..#.#..","..########..","...#.##.#...",}rules.LIVES_X,rules.LIVES_ROW=22,15
local function bk(x,y,r,g,b,a)djui_hud_set_color(r,g,b,a)for row,line in ipairs(rules.SKULL)do
local run=nil
for col=1,#line+1 do
local on=string.sub(line,col,col)=="#"if on and run==nil then run=col end
if not on and run~=nil then
djui_hud_render_rect(x+run-1,y+row-1,col-run,1)run=nil
end
end
end
end
function rules.deaths_shown()if not rules.deathsOn or not rules.counting_deaths()then return false end
if not OF.groups.free_here()then return false end
return true
end
function rules.hold_lives_glyphs()if OF.util.asks(OF.util,"hud_hide")then
OF.util.hud_hide(HUD_DISPLAY_FLAG_LIVES or 0x0001,"deaths",rules.deaths_shown())end
end
hook_event(HOOK_UPDATE,rules.hold_lives_glyphs,{group="FREE",lend="of_rules.lua"})
function rules.draw_deaths()if not rules.deaths_shown()then return end
if OF.util.menu_has_screen()then return end
if OF.util.optional("hud_is_hidden",false)==true then return end
djui_hud_set_resolution(RESOLUTION_N64)djui_hud_set_font(FONT_HUD)
local x,y=rules.LIVES_X,rules.LIVES_ROW
local sx,sy=x+2,y+1
bk(sx+1,sy+1,0,0,0,160)bk(sx,sy,255,255,255,255)djui_hud_set_color(255,255,255,255)
local text=tostring(math.min(math.max(0,math.floor(rules.deaths or 0)),999))djui_hud_print_text("@",x+16,y,1)djui_hud_print_text(text,x+32,y,1)djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)end
hook_event(HOOK_ON_HUD_RENDER,rules.draw_deaths,{group="FREE",lend="of_rules.lua"})rules.REST={}rules.restNoted=false
function rules.note_rest()for _,entry in ipairs(rules.LIST)do
local ok,value=pcall(entry.get)if not ok or value==nil then value=rules.baseline(entry)end
rules.REST[entry.key]=value
end
rules.restNoted=true
end
function rules.rest_of(entry)if entry==nil then return nil end
if not rules.restNoted then rules.note_rest()end
local value=rules.REST[entry.key]if value==nil then return rules.baseline(entry)end
return value
end
