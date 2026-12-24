OF=OF or{}
OF.chaos=OF.chaos or{}
local G=OF.chaos
G.KEY="ofChaos"G.NEXT_KEY="ofChaosNext"G.ACTION="chaos"G.WILD_ACTION="chaoswild"G.STEPS={0,15,30,60,120,300}
local bZ=2
G.STRENGTHS={{key="gentle",deal=1,anomalies=0,stunt=8,enemies=false,surprises=4,mean=false,tunes=0,victims=3,rules=0,castle=0,meta=0,trades=0,pace=1},{key="standard",deal=2,anomalies=1,stunt=4,enemies=false,surprises=3,mean=false,tunes=4,victims=2,rules=3,castle=0,meta=4,trades=0,pace=0.85},{key="rowdy",deal=3,anomalies=1,stunt=3,enemies=true,surprises=2,mean=false,tunes=3,life=90,slots=5,victims=3,rules=2,castle=5,meta=3,trades=4,pace=0.7},{key="edition",deal=4,anomalies=2,stunt=2,enemies=true,surprises=2,mean=false,tunes=2,life=120,slots=7,victims=3,rules=2,castle=4,meta=3,trades=3,pace=0.55},{key="meltdown",deal=5,anomalies=3,stunt=2,enemies=true,surprises=1,mean=true,tunes=1,life=150,slots=10,victims=1,rules=1,castle=2,meta=2,trades=2,pace=0.4},}G.WILD_KEY="ofChaosWild"
local az="standard"G.BY_STRENGTH={}for _,entry in ipairs(G.STRENGTHS)do
G.BY_STRENGTH[entry.key]=entry
end
function G.strength()
local value=gGlobalSyncTable[G.WILD_KEY]if type(value)=="string"then
local entry=G.BY_STRENGTH[value]if entry~=nil then return entry end
end
return G.BY_STRENGTH[az]end
function G.strength_at()
local current=G.strength().key
for index,entry in ipairs(G.STRENGTHS)do
if entry.key==current then return index end
end
return 1
end
function G.strength_name()return tostring(G.strength_at())end
function G.strength_label()return G.strength_at().."/"..#G.STRENGTHS
end
function G.strength_note()return OF.lang.t("further up is more at once, more often, and less kind")end
function G.deal_count()return G.strength().deal or bZ
end
function G.set_strength(key)if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
local entry=G.BY_STRENGTH[tostring(key or"")]if entry==nil then return false,"There is no such setting."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.WILD_ACTION,entry.key)end
return false,"No host to ask yet - try again in a second."end
if entry.key==az then
OF.util.publish(G.WILD_KEY,nil)else
OF.util.publish(G.WILD_KEY,entry.key)end
return true
end
function G.cycle_strength()
local at=1
local current=G.strength().key
for i,entry in ipairs(G.STRENGTHS)do
if entry.key==current then at=i end
end
at=at+1
if at>#G.STRENGTHS then at=1 end
return G.set_strength(G.STRENGTHS[at].key)end
local bz={lowgrav=true,giant=true,tiny=true,softland=true,learn=true,cloud=true,controls=true,buttons=true,budget=true,view=true,horizon=true,water=true,swim=true,anim=true,lava=true,mirror=true,}
function G.is_anomaly(key)return bz[key]==true
end
function G.anomaly_cap()
local cl=G.strength().anomalies
if type(cl)~="number"then return 1 end
return cl
end
local N={}
local function aA()
local out={}for key,cw in pairs(N)do out[key]=cw.level end
return out
end
local function ao(cm,levels)for key,level in pairs(levels)do
if cm[key]==level then cm[key]=nil end
end
end
local a0=5
local aX=2
local bo=2
local function bV(key,level)
local base=G.strength().life
if type(base)~="number"or base<=0 then return nil end
local entry=OF.modifiers.BY_KEY[key]
local own=entry~=nil and entry.life or nil
if type(own)=="number"and own>0 then
return math.floor(own*30)end
local steps=OF.modifiers.step_count(entry)if type(steps)~="number"or steps<1 then steps=1 end
if type(level)~="number"or level<1 then level=1 end
if level>steps then level=steps end
local seconds=base*(steps+1-level)/steps
if G.is_anomaly(key)then seconds=seconds/aX end
if seconds<a0 then seconds=a0 end
local bp=math.floor(seconds*30*G.meta_life())
local a1=G.interval()if a1>0 then
local most=bo*a1*30
if bp>most then bp=most end
end
return bp
end
function G.slot_cap()
local b_=G.strength().slots
if type(b_)~="number"or b_<1 then return nil end
return b_
end
function G.stop_life()
local base=G.strength().life
if type(base)~="number"or base<=0 then return nil end
return base
end
function G.dealt_left(key)if not OF.util.is_host()then return nil end
local b0=N[key]return b0~=nil and b0.left or nil
end
local frames=0
local aB=nil
local chosen={}
local before=nil
function G.rebase(cn)if aB==nil or type(cn)~="table"then return end
for key in pairs(cn)do chosen[key]=true end
end
local a2=5
local T=0
local aT=0
local ab=0
local function bi(ch)return(1103515245*ch+12345)%2147483648
end
local function aI()if ab==0 then
ab=(OF.util.optional("get_time",0)or 0)+math.floor(((OF.util.optional("get_global_timer",0)or 0))%100000)end
ab=bi(ab)T=0
aT=2+(ab%(a2-1))end
function G.series_length()return a2
end
function G.series_position()if not OF.util.is_host()then return 0 end
return T
end
function G.clean_round_at()if not OF.util.is_host()then return 0 end
return aT
end
function G.quiet()if not OF.util.is_host()then return false end
G.end_stunt()G.give_back_enemies()G.give_back_powerups()G.give_back_new_hands()
local co=OF.modifiers.parse(OF.modifiers.text())ao(co,aA())N={}
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(co))end)return true
end
function G.interval()
local value=gGlobalSyncTable[G.KEY]if type(value)~="number"or value<=0 then return 0 end
return value
end
function G.on()return G.interval()>0
end
function G.next_in()if not G.on()then return nil end
local value=gGlobalSyncTable[G.NEXT_KEY]if type(value)~="number"or value<0 then return nil end
return value
end
local function ae()return not OF.groups.free_here()end
local function ag()if OF.util.asks(OF.fresh,"held_by_host")then
return OF.fresh.held_by_host()==true
end
return ae()end
G.paused_by_round=ag
local function a3(entry)
local list=type(entry)=="table"and entry.spares or nil
if type(list)~="table"or#list==0 then return false end
local np=gNetworkPlayers[0]if np==nil then return false end
local here=OF.util.course_of_level(np.currLevelNum)if type(here)~="number"or here<=0 then return false end
for _,cz in ipairs(list)do
if tonumber(cz)==here then return true end
end
return false
end
G.spared=a3
G.BLOCK_KEY="ofChaosNot"G.BLOCK_ACTION="chaosnot"
local aM="chaosnot"
local function O()
local value=gGlobalSyncTable[G.BLOCK_KEY]if type(value)~="string"or value==""then return{}end
return OF.modifiers.parse(value,true)end
function G.is_blocked(key)if type(key)~="string"or key==""then return false end
return O()[key]~=nil
end
function G.blocked_keys()
local out={}for key in pairs(O())do table.insert(out,key)end
table.sort(out)return out
end
function G.blocked_count()return#G.blocked_keys()end
local function ai(cA)
local bA=OF.modifiers.pack(cA)
local ok=OF.util.publish(G.BLOCK_KEY,bA)
OF.util.store(aM,bA)return ok
end
function G.block(key,on)if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
local entry=OF.modifiers.BY_KEY[tostring(key or"")]if entry==nil then return false,"There is no such modifier."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
if on==nil then on=O()[entry.key]==nil end
return OF.net.host_does(G.BLOCK_ACTION,entry.key,on and 1 or 0)end
return false,"No host to ask yet - try again in a second."end
local a4=O()if on==nil then on=a4[entry.key]==nil end
if on then
if a4[entry.key]~=nil then return true end
a4[entry.key]=1
if#OF.modifiers.pack(a4)>OF.util.publish_limit()then
return false,"The list is as long as it can be sent."end
else
if a4[entry.key]==nil then return true end
a4[entry.key]=nil
end
if not ai(a4)then
return false,"That did not reach the lobby - try again."end
return true
end
function G.clear_blocks()if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.BLOCK_ACTION,"")end
return false,"No host to ask yet - try again in a second."end
ai({})return true
end
function G.stunt_blocked(entry,b1)if type(entry)~="table"or type(entry.wear)~="table"then return false end
if type(b1)~="table"then b1=O()end
for key in pairs(entry.wear)do
if b1[key]~=nil then return true end
end
return false
end
local function b2()
local out={}
local b3=O()for _,entry in ipairs(OF.modifiers.LIST)do
local b4=a3(entry)or b3[entry.key]~=nil
or not G.kind_on(G.kind_of_modifier(entry.key)or"")
local steps=b4 and 0 or OF.modifiers.step_count(entry)
local b5=OF.util.draw_weight(entry,0)for level=1,steps do
local bI=(entry.levels or{})[level]
local live=entry.levels==nil
or(bI~=nil and bI.name~=nil and bI.retired==nil)if live then
for _=1,b5 do
table.insert(out,{key=entry.key,level=level,id=entry.id})end
end
end
end
return out
end
G.pool=b2
G.STUNTS={{key="blackout",id="bl",name="Blackout",seconds=20,wear={dark=3,fog=3}},{key="moonshot",id="mo",name="Moonshot",seconds=30,wear={lowgrav=3,softland=1}},{key="rushhour",id="ru",name="Rush hour",seconds=20,wear={quick=3,delay=1}},{key="bigday",id="bd",name="Big day out",seconds=25,wear={giant=3,view=2}},{key="dollhouse",id="dh",name="The doll's house",seconds=25,wear={tiny=3,view=2}},{key="graveyard",id="gy",name="The graveyard shift",seconds=30,wear={night=1,dark=2,voice=5}},{key="reallava",id="rl",name="The floor really is lava",seconds=20,wear={lava=4,quick=1}},{key="thechase",id="tc",name="The chase",seconds=30,wear={demon=3,lowgrav=1}},{key="fever",id="fv",name="A fever dream",seconds=25,wear={shading=4,horizon=3}},{key="butter",id="bu",name="Butterfingers",seconds=20,wear={controls=1,buttons=3}},{key="icerink",id="ir",name="The ice rink",seconds=25,wear={floor=2,breathe=1}},{key="whiteout",id="wo",name="Whiteout",seconds=30,wear={snow=2,fog=2,night=10}},{key="fastfwd",id="ff",name="Fast forward",seconds=20,wear={quick=2,anim=2}},{key="upended",id="up",name="Upside down",seconds=20,wear={horizon=4,view=5}},{key="deepend",id="de",name="The deep end",seconds=25,wear={water=3,night=3}},{key="hardhats",id="hh",name="Hard hats on",seconds=25,wear={cluster=3,quake=2}},{key="cavein",id="cv",name="The cave-in",seconds=20,wear={quake=3,blinders=1}},{key="featherfall",id="fe",name="Feather fall",seconds=30,wear={lowgrav=2,cloud=1}},{key="gaslight",id="gl",name="The gaslight",seconds=25,wear={flat=1,sun=4}},{key="longlens",id="ll",name="The long lens",seconds=20,wear={fog=3,blinders=1}},{key="monkeybars",id="mb",name="Monkey bars",seconds=25,wear={lowgrav=3,mirror=1}},{key="silence",id="si",name="The silent hour",seconds=25,wear={quiet=3,night=8}},{key="slipway",id="sw",name="The slipway",seconds=20,wear={floor=3,lowgrav=1}},{key="swimming",id="sm",name="Swimming lessons",seconds=30,wear={swim=1,water=2}},}G.STUNT_KEY="ofChaosStunt"
function G.stunt_odds()
local bJ=G.strength().stunt
if type(bJ)~="number"or bJ<1 then return 5 end
return bJ
end
function G.stunt_pool()
local out={}
local b6=O()for _,entry in ipairs(G.STUNTS)do
if not a3(entry)and not G.stunt_blocked(entry,b6)and G.kind_on("stunts")then
table.insert(out,entry)end
end
return out
end
local aj=nil
local P=0
function G.stunt()
local value=gGlobalSyncTable[G.STUNT_KEY]if type(value)~="string"then return nil end
for _,entry in ipairs(G.STUNTS)do
if entry.key==value then return entry end
end
return nil
end
function G.stunt_name()
local entry=G.stunt()return entry~=nil and entry.name or nil
end
function G.worn_keys()if not OF.util.is_host()then return{}end
local out={}for key,level in pairs(aj~=nil and aj.wear or{})do out[key]=level end
return out
end
function G.dealt_keys()if not OF.util.is_host()then return{}end
return aA()end
function G.owned_keys()if not OF.util.is_host()then return{}end
local out=G.dealt_keys()for key,level in pairs(aj~=nil and aj.wear or{})do out[key]=level end
return out
end
function G.stunt_frames()if not OF.util.is_host()then return 0 end
return P
end
function G.hand_size()
local most=bZ
for _,entry in ipairs(G.STRENGTHS)do
if type(entry.deal)=="number"and entry.deal>most then
most=entry.deal
end
if type(entry.slots)=="number"and entry.slots>most then
most=entry.slots
end
end
for _,entry in ipairs(G.STUNTS)do
local n=0
for _ in pairs(entry.wear)do n=n+1 end
if n>most then most=n end
end
return most
end
function G.end_stunt()if not OF.util.is_host()then return false end
if aj==nil then
if gGlobalSyncTable[G.STUNT_KEY]~=nil then
OF.util.publish(G.STUNT_KEY,nil)end
return false
end
local cp=OF.modifiers.parse(OF.modifiers.text())ao(cp,aj.wear)
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(cp))end)aj=nil
P=0
OF.util.publish(G.STUNT_KEY,nil)return true
end
function G.wear_stunt(entry)if not OF.util.is_host()then return nil end
if entry==nil then return nil end
G.end_stunt()
local bB=OF.modifiers.parse(OF.modifiers.text())
local mine={}for key,level in pairs(entry.wear)do
local a_=OF.modifiers.BY_KEY[key]
local bC=false
for _,other in ipairs(a_~=nil and a_.excludes or{})do
if bB[other]~=nil and N[other]==nil and mine[other]==nil then bC=true end
end
if a_~=nil and bB[key]==nil and not bC then
bB[key]=level
mine[key]=level
for _,other in ipairs(a_.excludes or{})do
bB[other]=nil
mine[other]=nil
N[other]=nil
end
end
end
local any=false
for _ in pairs(mine)do any=true end
if not any then return nil end
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(bB))end)aj={key=entry.key,wear=mine}P=entry.seconds*30
OF.util.publish(G.STUNT_KEY,entry.key)return entry
end
function G.release(key)if key==nil then return end
if G.on()then chosen[key]=true end
N[key]=nil
if aj~=nil then aj.wear[key]=nil end
end
function G.release_all()N={}if aj~=nil then
aj=nil
P=0
if OF.util.is_host()and gGlobalSyncTable[G.STUNT_KEY]~=nil then
OF.util.publish(G.STUNT_KEY,nil)end
end
end
local U={}
local R=false
local ax=false
local aE=false
function G.release_enemy(key)if R then return end
if key==nil then return end
U[key]=nil
if G.on()then ax=true end
end
function G.enemy_keys()if not OF.util.is_host()then return{}end
local out={}for key,step in pairs(U)do out[key]=step end
return out
end
function G.enemy_pool()
local out={}if not OF.util.asks(OF.enemies,"set_step")then return out end
for _,row in ipairs(OF.enemies.ROWS or{})do
for step=1,row.shown or#(row.steps or{})do
if step~=row.plain then
table.insert(out,{key=row.key,id=row.id,step=step,name=row.name,stop=row.steps[step].name})end
end
end
return out
end
function G.deal_enemy(pick)if not OF.util.is_host()then return nil end
if pick==nil then return nil end
if not OF.util.asks(OF.enemies,"set_step")then return nil end
R=true
local ok=OF.enemies.set_step(pick.key,pick.step,true)R=false
if not ok then return nil end
U[pick.key]=pick.step
return pick
end
function G.give_back_enemies()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.enemies,"set_step")then
U={}return false
end
local any=false
R=true
for key,step in pairs(U)do
local row=OF.enemies.BY_KEY[key]if row~=nil and OF.enemies.wanted_step(key)==step then
OF.enemies.set_step(key,row.plain,true)any=true
end
end
R=false
U={}return any
end
G.SURPRISES={{id="wg",name="Wings for everybody",give="wing",kind="good",solo="@ gets wings"},{id="mt",name="Everybody turns to metal",give="metal",kind="good",solo="@ turns to metal"},{id="vn",name="Everybody goes see-through",give="vanish",kind="good",solo="@ goes see-through"},{id="ac",name="Every cap, for everybody",give="allcaps",kind="good",solo="@ gets every cap at once"},{id="sf",name="A surfboard each",give="surf",kind="good",solo="@ gets a surfboard"},{id="ff",name="Fire for everybody",give="fire",kind="good",solo="@ gets Fire"},{id="fr",name="Ice for everybody",give="ice",kind="good",solo="@ gets Ice"},{id="tj",name="A winged triple jump each",give="triple",kind="good",solo="@ gets a winged triple jump"},{id="hp",name="Everybody back to full health",give="healfull",kind="good",solo="@ is back to full health"},{id="lf",name="An extra life each",give="life",kind="good",solo="@ gets an extra life"},{id="cn",name="Coins for everybody",give="coins",kind="good",solo="@ gets a pocketful of coins"},{id="fa",name="A fanfare for everybody",give="fanfare",kind="good",solo="A fanfare for @"},{id="co",name="Everybody's cap comes off",give="capoff",kind="warn",solo="@'s cap comes off"},{id="ko",name="Everybody is knocked over",give="knockup",kind="warn",solo="@ is knocked over"},{id="tw",name="Everybody spins like a top",give="spintop",kind="warn",solo="@ spins like a top"},{id="th",name="Everybody is thrown across the room",give="toss",kind="warn",solo="@ is sent flying"},{id="bo",name="Everybody bounces like a ball",give="ballbounce",kind="warn",solo="@ bounces like a ball"},{id="rl",name="Rubber legs for everybody",give="spring",kind="warn",solo="@ has rubber legs"},{id="pl",name="Everybody is planted in the ground",give="planted",kind="warn",solo="@ is planted in the ground"},{id="dr",name="Everybody drops what they are carrying",give="dropit",kind="warn",solo="@ drops what they are carrying"},{id="sl",name="Everybody falls asleep",give="sleep",kind="warn",solo="@ falls asleep"},{id="qk",name="Everybody's screen shakes",give="shakescreen",kind="warn"},{id="fl",name="Everybody is flattened",give="flatten",kind="warn",solo="@ is flattened"},{id="mn",name="Everybody is sent to the moon",give="moon",kind="bad",solo="@ is sent to the moon"},{id="pk",name="Everybody's pockets are emptied",give="takecoins",kind="bad",solo="@'s pockets are emptied"},{id="fz",name="Everybody is frozen",give="freeze",kind="bad",solo="@ is frozen"},{id="zp",name="Everybody is zapped",give="shock",kind="bad",solo="@ is zapped"},{id="gl",name="Wings any time, for everybody",give="glide",kind="good",solo="@ can fly any time"},{id="so",name="Everybody floats",give="soar",kind="good",solo="@ floats"},{id="gb",name="Bubble for everybody",give="gale",kind="good",solo="@ gets Bubble"},{id="tn",name="Thunder for everybody",give="spark",kind="good",solo="@ gets Thunder"},{id="dm",name="Dream for everybody",give="dream",kind="good",solo="@ gets Dream"},{id="sh",name="Spring heels for everybody",give="springheel",kind="good",solo="@ has spring heels"},{id="wr",name="Everybody sticks to walls",give="wallgrip",kind="good",solo="@ sticks to walls"},{id="ft",name="Everybody falls like a feather",give="feather",kind="good",solo="@ falls like a feather"},{id="dc",name="Everybody's coins count twice",give="double",kind="good",solo="@'s coins count twice"},{id="ba",name="Teleport balls for everybody",give="pearl",kind="good",solo="@ has the teleport ball"},{id="cf",name="Everybody is fired from a cannon",give="cannon",kind="warn",solo="@ is fired from a cannon"},{id="ud",name="An updraught catches everybody",give="updraught",kind="warn",solo="An updraught catches @"},{id="gu",name="A gust takes everybody's hat",give="gust",kind="warn",solo="A gust takes @'s hat"},{id="pp",name="Everybody pops out of a pipe",give="pipe",kind="warn",solo="@ pops out of a pipe"},{id="na",name="Everybody drops in like a new arrival",give="spawnspin",kind="warn",solo="@ drops in like a new arrival"},{id="dv",name="Everybody trips into a dive",give="dive",kind="warn",solo="@ trips into a dive"},{id="bk",name="Everybody backflips",give="backflip",kind="warn",solo="@ backflips"},{id="sx",name="Everybody side-flips",give="sideflip",kind="warn",solo="@ side-flips"},{id="lj",name="Everybody long-jumps",give="longjumped",kind="warn",solo="@ long-jumps"},{id="sk",name="Everybody slide-kicks",give="slidekick",kind="warn",solo="@ slide-kicks"},{id="gp",name="Everybody ground-pounds",give="pound",kind="warn",solo="@ ground-pounds"},{id="tr",name="Everybody is sent up on a triple jump",give="tripled",kind="warn",solo="@ is sent up on a triple jump"},{id="cy",name="Everybody is thrown like Chuckya does it",give="thrown",kind="warn",solo="@ is thrown"},{id="wk",name="Everybody wall-kicks off nothing",give="wallkick",kind="warn",solo="@ wall-kicks off nothing"},{id="jk",name="Everybody jump-kicks",give="jumpkick",kind="warn",solo="@ jump-kicks"},{id="ov",name="Everybody goes over backwards",give="thrownback",kind="warn",solo="@ goes over backwards"},{id="bn",name="Everybody bonks off nothing",give="bonk",kind="warn",solo="@ bonks off nothing"},{id="hf",name="Everybody lands head first",give="headfirst",kind="warn",solo="@ lands head first"},{id="bt",name="Everybody lands on their bottom",give="bottomfirst",kind="warn",solo="@ lands on their bottom"},{id="sb",name="Everybody bounces on the spot",give="shockbounce",kind="warn",solo="@ bounces on the spot"},{id="sg",name="Everybody goes sliding",give="slide",kind="warn",solo="@ goes sliding"},{id="fb",name="Everybody ends up flat on their back",give="flatback",kind="warn",solo="@ is flat on their back"},{id="bw",name="Everybody's cap blows away",give="blowcap",kind="warn",solo="@'s cap blows away"},{id="sc",name="Everybody's coins spill",give="spillcoins",kind="bad",solo="@'s coins spill"},{id="bu",name="Everybody is set alight",give="burn",kind="bad",solo="@ is set alight"},{id="lt",name="Everybody is launched off lava",give="lavatoss",kind="bad",solo="@ is launched off lava"},{id="bm",name="Everybody blows up",give="boom",kind="bad",solo="@ blows up"},{id="fw",name="Everybody goes up as a firework",give="firework",kind="bad",solo="@ goes up as a firework"},{id="wd",name="Everybody's health drains",give="wound",kind="bad",solo="@'s health drains"},{id="rp",name="Coins run from everybody",give="repel",kind="bad",solo="Coins run from @"},}G.BY_SURPRISE={}for _,entry in ipairs(G.SURPRISES)do
G.BY_SURPRISE[entry.id]=entry
end
function G.surprise_pool()
local cx=G.strength().mean==true
local out={}if not G.kind_on("players")then return out end
for _,entry in ipairs(G.SURPRISES)do
if(cx or entry.kind~="bad")and not G.give_locked(entry)then
table.insert(out,entry)end
end
return out
end
function G.give_locked(entry)return type(entry)=="table"and entry.give~=nil
and OF.perms.locked("p."..tostring(entry.give))end
local ap={}
function G.lent_keys()
local list={}if not OF.util.is_host()then return list end
for key in pairs(ap)do table.insert(list,key)end
table.sort(list)return list
end
function G.give_back_powerups()if not OF.util.is_host()then return 0 end
if not OF.util.asks(OF.powerups,"take_back_many")then
ap={}return 0
end
local targets={}for _,player in ipairs(OF.util.connected_players())do
local aN=network_global_index_from_local(player.localIndex)if aN~=nil then table.insert(targets,aN)end
end
local bq=0
for _,key in ipairs(G.lent_keys())do
bq=bq+OF.powerups.take_back_many(targets,key)end
ap={}return bq
end
function G.deal_surprise(entry)if not OF.util.is_host()then return nil end
if entry==nil then return nil end
if not OF.util.asks(OF.powerups,"give_many")then return nil end
local targets={}for _,player in ipairs(OF.util.connected_players())do
local aO=network_global_index_from_local(player.localIndex)if aO~=nil and not G.seat_in_a_round(player.localIndex)then
table.insert(targets,aO)end
end
if#targets==0 then return nil end
local bQ=OF.powerups.give_many(targets,entry.give)if bQ==0 then return nil end
if OF.util.asks(OF.powerups,"carried_row")then
if OF.powerups.carried_row(entry.give)then
ap[entry.give]=true
end
end
return entry,bQ
end
local aq=0
local function av(count)if type(count)~="number"or count<1 then return nil end
if aq==0 then
aq=(OF.util.optional("get_time",0)or 0)+math.floor(((OF.util.optional("get_global_timer",0)or 0))%100000)+7
end
aq=bi(aq)return(aq%count)+1
end
local a5={}
local function ak(entry)if type(entry)~="table"or entry.id==nil then return nil end
local name=tostring(entry.id)if entry.step~=nil then name=name.."/"..tostring(entry.step)end
if entry.level~=nil then name=name.."/"..tostring(entry.level)end
return name
end
local aJ=8
local function br(entry)
local aG=type(entry)=="table"and tonumber(entry.weight)or nil
if aG==nil then return 1 end
aG=math.floor(aG)if aG<1 then return 1 end
if aG>aJ then return aJ end
return aG
end
local function aP(entry,bs)if entry==nil or bs==nil then return false end
local name=ak(entry)if name~=nil and name==ak(bs)then return true end
for _,other in ipairs(entry.avoid or{})do
if other==bs.id or other==bs.key then return true end
end
return false
end
local function aY(bW)
local names={}for _,entry in ipairs(bW)do
table.insert(names,ak(entry)or"?")end
return table.concat(names,",")end
local function a6(bX)
local left={}for _,entry in ipairs(bX)do
local name=ak(entry)if name~=nil then
for _=1,br(entry)do table.insert(left,name)end
end
end
return left
end
function G.draw_from_bag(kind,al,bK)if not OF.util.is_host()then return nil end
if type(al)~="table"or#al==0 then return nil end
bK=bK or av
local ah=a5[kind]
local aV=aY(al)if ah==nil or ah.signature~=aV or#ah.left==0 then
ah={signature=aV,left=a6(al),last=ah~=nil and ah.last or nil}a5[kind]=ah
end
if#ah.left==0 then return nil end
local at=bK(#ah.left)if type(at)~="number"then return nil end
at=math.floor(at)if at<1 or at>#ah.left then return nil end
local rows={}for _,entry in ipairs(al)do
local name=ak(entry)if name~=nil then rows[name]=entry end
end
local function walk()for step=0,#ah.left-1 do
local try=((at-1+step)%#ah.left)+1
if not aP(rows[ah.left[try]],ah.last)then return try end
end
return nil
end
local found=walk()if found==nil then
local bR=false
for _,entry in ipairs(al)do
if not aP(entry,ah.last)then
bR=true
break
end
end
if bR then
for _,name in ipairs(a6(al))do
table.insert(ah.left,name)end
found=walk()end
end
local entry=rows[table.remove(ah.left,found or at)]if entry~=nil then ah.last=entry end
return entry
end
function G.bag_left(kind)if not OF.util.is_host()then return{}end
local cq=a5[kind]
local out={}for _,name in ipairs(cq~=nil and cq.left or{})do
table.insert(out,name)end
return out
end
function G.bag_last(kind)if not OF.util.is_host()then return nil end
local cr=a5[kind]if cr==nil then return nil end
return ak(cr.last)end
function G.forget_bags()a5={}end
local ad=0
function G.hands_dealt()if not OF.util.is_host()then return 0 end
return ad
end
function G.surprise_due()if not OF.util.is_host()then return false end
local every=G.strength().surprises
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
function G.surprise_now()if not OF.util.is_host()then return nil end
local bY=G.surprise_pool()
local pick=G.draw_from_bag("surprise",bY)if pick==nil then return nil end
local entry,ci=G.deal_surprise(pick)if entry==nil then return nil end
return entry,ci
end
function G.hand_out_a_surprise()if not OF.util.is_host()then return nil end
if not G.surprise_due()then return nil end
return G.surprise_now()end
local aC=nil
function G.forget_victims()aC=nil
return true
end
function G.last_solo()if not OF.util.is_host()then return nil end
return aC
end
function G.victim_seats()
local out={}if not OF.util.is_host()then return out end
local headless=gServerSettings~=nil
and(tonumber(gServerSettings.headlessServer)or 0)~=0
for _,player in ipairs(OF.util.connected_players())do
local aF=network_global_index_from_local(player.localIndex)if aF~=nil and not(headless and player.localIndex==0)and not G.seat_in_a_round(player.localIndex)then
table.insert(out,{id=tostring(aF),globalIndex=aF,localIndex=player.localIndex,})end
end
return out
end
function G.solo_pool()
local cy=G.strength().mean==true
local out={}if not G.kind_on("players")then return out end
for _,entry in ipairs(G.SURPRISES)do
if type(entry.solo)=="string"and(cy or entry.kind~="bad")and not G.give_locked(entry)then
table.insert(out,entry)end
end
return out
end
function G.solo_odds(bf)
local cs=0
if OF.util.asks(OF.powerups,"lag_of")then
cs=OF.powerups.lag_of(bf)or 0
end
local b7={}for _,entry in ipairs(G.solo_pool())do
local bL=entry.lift
if bL==nil then
local bD=1
if OF.util.asks(OF.powerups,"kindness")then
bD=OF.powerups.kindness(entry.kind)or 1
end
bL=(tonumber(entry.weight)or 1)*bD
end
table.insert(b7,{row=entry,weight=OF.util.draw_weight({weight=entry.weight,lift=bL},cs),})end
return b7
end
function G.victim_due()if not OF.util.is_host()then return false end
local every=G.strength().victims
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
local function a7(bg,key)if not OF.util.asks(OF.powerups,"carrying")then return false end
return OF.powerups.carrying(bg,key)==true
end
function G.victim_now()if not OF.util.is_host()then return nil end
if not OF.util.asks(OF.powerups,"give")then return nil end
local bS=G.victim_seats()if#bS==0 then return nil end
local aU=G.draw_from_bag("victim",bS)if aU==nil then return nil end
local b8=G.solo_odds(aU.globalIndex)
local aH={}for _,bM in ipairs(b8)do
if(aC==nil or bM.row.id~=aC)and not a7(aU.globalIndex,bM.row.give)then
table.insert(aH,bM)end
end
if#aH==0 then aH=b8 end
if#aH==0 then return nil end
local bE=OF.util.pick_weighted(aH,0,av)if bE==nil then return nil end
local entry=bE.row
local ok=OF.powerups.give(aU.globalIndex,entry.give)if not ok then return nil end
aC=entry.id
if OF.util.asks(OF.powerups,"carried_row")then
if OF.powerups.carried_row(entry.give)then
ap[entry.give]=true
end
end
local cB=gNetworkPlayers[aU.localIndex]
local name=OF.util.plain(cB~=nil and cB.name or"Somebody")return entry,aU,name
end
function G.hand_out_a_victim()if not OF.util.is_host()then return nil end
if not G.victim_due()then return nil end
return G.victim_now()end
function G.tunes()
local out={}if not OF.util.asks(OF.music,"apply_lobby")then return out end
for _,entry in ipairs(OF.music.TRACKS or{})do
table.insert(out,{id=tostring(entry.seq),seq=entry.seq,name=entry.name})end
return out
end
function G.tune_pool()
local out=G.tunes()return out
end
local aD=nil
local ay=nil
function G.tune_dealt()if not OF.util.is_host()then return nil end
return aD
end
function G.deal_tune(pick)if not OF.util.is_host()then return nil end
if pick==nil or pick.seq==nil then return nil end
if not OF.util.asks(OF.music,"apply_lobby")then return nil end
local before=OF.music.lobby_track()if not OF.music.apply_lobby(pick.seq,nil,true)then return nil end
if ay==nil then
ay=OF.util.asks(OF.music,"wire_for")and OF.music.wire_for(before)or before
end
aD=OF.music.lobby_track()return pick
end
function G.give_back_tune()if not OF.util.is_host()then return false end
local was,mine=ay,aD
ay,aD=nil,nil
if was==nil then return false end
if not OF.util.asks(OF.music,"apply_lobby")then return false end
if mine~=nil and OF.music.lobby_track()~=mine then return false end
return OF.music.apply_lobby(was,nil,true)==true
end
function G.tune_due()if not OF.util.is_host()then return false end
if not G.kind_on("sound")then return false end
local every=G.strength().tunes
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
function G.tune_now()if not OF.util.is_host()then return nil end
local pick=G.draw_from_bag("tune",G.tune_pool())if pick==nil then return nil end
return G.deal_tune(pick)end
function G.put_on_a_tune()if not OF.util.is_host()then return nil end
if not G.tune_due()then return nil end
return G.tune_now()end
G.DECK_KEY="ofChaosDeck"G.DECK_ACTION="chaosdeck"G.DECK_DEFAULT="rcmt"G.DECK={{letter="r",name="Lobby settings in the deal",help="heal, knockback, hits and hazards - back at the next hand"},{letter="c",name="The castle can move",help="the paintings lead somewhere else until the next hand"},{letter="m",name="Cards that change the chaos",help="a faster clock, longer effects, a double deal, a quiet minute"},{letter="t",name="Players trade places",help="two players swap where they stand - never one in a round"},}
function G.deck()
local value=gGlobalSyncTable[G.DECK_KEY]if type(value)~="string"then return G.DECK_DEFAULT end
return value
end
function G.deck_has(letter)
local kind=G.KIND_OF_DECK[letter]if kind~=nil then return G.kind_on(kind)end
return string.find(G.deck(),letter,1,true)~=nil
end
G.KINDS={{letter="M",key="movement",name="Movement",help="gravity, speed, grip and the way everybody's body moves"},{letter="B",key="controls",name="Controls",help="which buttons and moves work, and how the stick behaves"},{letter="C",key="camera",name="Camera",help="the camera's angle, reach, lag and which way up the picture is"},{letter="W",key="weather",name="Weather and light",help="the sky, the sun, darkness, fog, what falls and the level's colours"},{letter="X",key="textures",name="Texture shuffle",help="any texture in the game swapped for another, at random"},{letter="L",key="level",name="The level",help="lava, water and the ground underfoot, and the level's creatures"},{letter="P",key="players",name="Players",help="size and looks, things handed to people, and players trading places"},{letter="S",key="sound",name="Sound",help="the music, the voices and the noise underfoot"},{letter="R",key="rules",name="The lobby's settings",help="healing, knockback, hits and hazards"},{letter="K",key="castle",name="The castle",help="the paintings lead somewhere else until the next hand"},{letter="Q",key="stunts",name="Stunts",help="a few effects at once, for a short while"},{letter="Z",key="clock",name="The clock itself",help="a faster clock, longer effects, a double deal, a quiet minute"},}G.KIND_BY_KEY={}for _,kind in ipairs(G.KINDS)do G.KIND_BY_KEY[kind.key]=kind end
G.KIND_OF_HOME={body="movement",controls="controls",camera="camera",visuals="weather",harsh="level",shapes="players",music="sound",rules="rules",ground="level",}G.KIND_OF_KEY={texshuffle="textures",wallboost="level",rubberwalls="level",lowgrav="movement",giant="players",tiny="players",overlay="weather",overlaystrength="weather",b3313="players",demon="level",clones="level",headhop="players",squish="players",bubbleup="players",bubblecost="players",kinstone="players",spray="players",dry="level",swim="level",coinhit="level",cloud="movement",softland="movement",gravityswap="movement",autograv="movement",charbox="players",tech="movement",}G.KIND_OF_DECK={r="rules",c="castle",m="clock",t="players"}
function G.kind_of_modifier(key)if G.KIND_OF_KEY[key]~=nil then return G.KIND_OF_KEY[key]end
for _,group in ipairs(OF.modifiers.GROUPS or{})do
for _,one in ipairs(group.keys or{})do
if one==key then return G.KIND_OF_HOME[group.home]end
end
end
return nil
end
function G.kind_on(key)
local kind=G.KIND_BY_KEY[key]if kind==nil then return true end
return string.find(G.deck(),kind.letter,1,true)==nil
end
G.RESET_ACTION="chaosreset"
function G.reset_settings()if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.RESET_ACTION,1)end
return false,"No host to ask yet - try again in a second."end
OF.util.publish(G.WILD_KEY,nil)
OF.util.publish(G.DECK_KEY,G.DECK_DEFAULT)
OF.util.store(G.DECK_KEY,"d:"..G.DECK_DEFAULT)return true
end
function G.reset_options()if not OF.util.is_host()then return false end
local b9,ca=gGlobalSyncTable[G.WILD_KEY],gGlobalSyncTable[G.DECK_KEY]
local blocks=gGlobalSyncTable[G.BLOCK_KEY]if(b9==nil or b9=="")and(ca==nil or ca==G.DECK_DEFAULT)and(blocks==nil or blocks=="")then
return false
end
local ok,why=G.reset_settings()if not ok then return false,why end
ai({})return true
end
function G.toggle_kind(key)
local kind=G.KIND_BY_KEY[key]if kind==nil then return false,"There is no such kind of card."end
return G.toggle_deck(kind.letter)end
function G.toggle_deck(letter,want)if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
local bt=false
for _,card in ipairs(G.DECK)do
if card.letter==letter then bt=true end
end
for _,kind in ipairs(G.KINDS)do
if kind.letter==letter then bt=true end
end
if not bt then return false,"There is no such card."end
local now=G.deck()
local has=string.find(now,letter,1,true)~=nil
if want==nil then want=not has end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.DECK_ACTION,letter,want and 1 or 0)end
return false,"No host to ask yet - try again in a second."end
if want==has then return true end
local out=""for _,card in ipairs(G.DECK)do
local on=string.find(now,card.letter,1,true)~=nil
if card.letter==letter then on=not on end
if on then out=out..card.letter end
end
for _,kind in ipairs(G.KINDS)do
local off=string.find(now,kind.letter,1,true)~=nil
if kind.letter==letter then off=not off end
if off then out=out..kind.letter end
end
OF.util.publish(G.DECK_KEY,out)
OF.util.store(G.DECK_KEY,"d:"..out)return true
end
function G.seat_in_a_round(bu)return not OF.groups.affects(bu)end
G.RULE_CARDS={"knockback","sting","mercy","gas","fightback","starheal","waterheal","coinlife","captimer","caplength","conveyor","bounce","poles","steep","climb","hud",}
local aw={}
function G.rule_pool()
local out={}if not OF.util.asks(OF.rules,"find")then return out end
for _,key in ipairs(G.RULE_CARDS)do
local entry=OF.rules.find(key)if entry~=nil and OF.rules.step_count(entry)>=2
and not OF.rules.hosts_own(entry)then
for step=1,OF.rules.step_count(entry)do
table.insert(out,{id="rule:"..key,key=key,step=step,name=entry.name})end
end
end
return out
end
function G.deal_rule(pick)if not OF.util.is_host()or pick==nil then return nil end
if not OF.util.asks(OF.rules,"set")then return nil end
local entry=OF.rules.find(pick.key)if entry==nil then return nil end
local value=OF.rules.value_at(entry,pick.step)
local was=OF.rules.value(pick.key)if value==nil or value==was then return nil end
if not OF.rules.set(pick.key,value,true,0)then return nil end
if aw[pick.key]==nil then
aw[pick.key]={was=was,now=value}else
aw[pick.key].now=value
end
return pick
end
function G.give_back_rules()if not OF.util.is_host()then return 0 end
local bw=0
if OF.util.asks(OF.rules,"set")then
for key,cb in pairs(aw)do
if OF.rules.value(key)==cb.now then
if OF.rules.set(key,cb.was,true,0)then bw=bw+1 end
end
end
end
aw={}return bw
end
function G.rule_due()if not OF.util.is_host()then return false end
local every=G.strength().rules
if not G.deck_has("r")then return false end
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
local X=nil
function G.move_the_castle(seed)if not OF.util.is_host()then return false end
if not OF.util.asks(OF.shuffle,"borrow_seed")then return false end
if OF.shuffle.drifting()then return false end
local was=OF.shuffle.seed()seed=math.floor(tonumber(seed)or 0)if seed<1000 then seed=av(9000)+999 end
if seed==was then seed=((seed-1000+1)%9000)+1000 end
if not OF.shuffle.borrow_seed(seed)then return false end
aE=true
if X==nil then X={was=was,now=seed}end
X.now=seed
return true
end
function G.give_back_castle()if X==nil then return false end
local cc=X
X=nil
if not OF.util.is_host()then return false end
if not OF.util.asks(OF.shuffle,"borrow_seed")then return false end
if OF.shuffle.seed()~=cc.now then return false end
return OF.shuffle.borrow_seed(cc.was)end
function G.castle_due()if not OF.util.is_host()then return false end
local every=G.strength().castle
if not G.deck_has("c")then return false end
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
function G.trade_candidates()
local out={}for _,player in ipairs(OF.util.connected_players())do
local aQ=network_global_index_from_local(player.localIndex)if aQ~=nil and not G.seat_in_a_round(player.localIndex)and OF.util.asks(OF.swap,"cannot")and OF.swap.cannot(player.localIndex)==nil then
table.insert(out,aQ)end
end
table.sort(out)return out
end
function G.trade_places()if not OF.util.is_host()then return nil end
if not OF.util.asks(OF.swap,"begin")then return nil end
local who=G.trade_candidates()if#who<2 then return nil end
local first=av(#who)
local a=table.remove(who,first)
local b=who[av(#who)]
local ok=OF.swap.begin(a,b,"chaos")if not ok then return nil end
return{a,b}end
function G.trade_due()if not OF.util.is_host()then return false end
local every=G.strength().trades
if not G.deck_has("t")then return false end
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
G.META={{id="quick",name="The clock runs double time",lasts=3,speed=0.5},{id="slow",name="The clock runs slow",lasts=3,speed=2},{id="long",name="Everything lasts longer",lasts=3,life=1.5},{id="double",name="A double deal",lasts=1,deal=2},{id="quiet",name="A quiet minute",lasts=1,rest=60},}G.BY_META={}for _,entry in ipairs(G.META)do G.BY_META[entry.id]=entry end
local J=nil
function G.meta_speed()return J~=nil and J.entry.speed or 1
end
function G.meta_life()return J~=nil and J.entry.life or 1
end
function G.meta_deal()return J~=nil and J.entry.deal or 1
end
function G.play_meta(entry)if not OF.util.is_host()or entry==nil then return nil end
J={entry=entry,left=entry.lasts}if entry.rest~=nil then G.quiet()end
if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("the chaos dealt a card: @",
OF.lang.t(entry.name)))end
return entry
end
function G.spend_meta()if not OF.util.is_host()or J==nil then return end
J.left=J.left-1
if J.left<=0 then J=nil end
end
function G.forget_meta()J=nil end
function G.meta_due()if not OF.util.is_host()then return false end
local every=G.strength().meta
if not G.deck_has("m")then return false end
if J~=nil then return false end
if type(every)~="number"or every<1 then return false end
return ad%every==0
end
function G.next_frames()
local card=J~=nil and J.entry or nil
if card~=nil and card.rest~=nil then return card.rest*30 end
local pace=tonumber(G.strength().pace)or 1
return math.max(30*5,math.floor(G.interval()*30*G.meta_speed()*pace))end
function G.deal_the_new_hands(names)if not OF.util.is_host()then return end
if G.rule_due()then
local pick=G.deal_rule(G.draw_from_bag("rule",G.rule_pool()))if pick~=nil and names~=nil then
table.insert(names,OF.lang.t(pick.name))end
end
if G.castle_due()then G.move_the_castle()end
if G.trade_due()then G.trade_places()end
if G.meta_due()then
G.play_meta(G.draw_from_bag("meta",G.META))end
end
function G.give_back_new_hands()G.give_back_rules()G.give_back_castle()end
local function aL(names)if not G.strength().enemies then return end
if not G.kind_on("level")then return end
local pick=G.deal_enemy(G.draw_from_bag("enemy",G.enemy_pool()))if pick==nil then return end
table.insert(names,OF.lang.fill("@ - @",OF.lang.t(pick.name),
OF.lang.t(pick.stop)))end
local function aR()
local aS={anomalies=0,held=0}for key in pairs(N)do
aS.held=aS.held+1
if G.is_anomaly(key)then aS.anomalies=aS.anomalies+1 end
end
return aS
end
local function bF(bT,pick,am)
local entry=OF.modifiers.BY_KEY[pick.key]if entry==nil then return nil end
if OF.perms.locked("o."..tostring(pick.key))then return nil end
local bj=G.is_anomaly(pick.key)if bj and am.anomalies>=G.anomaly_cap()then return nil end
local ct=G.slot_cap()if ct~=nil and am.held>=ct then return nil end
if bT[pick.key]~=nil then return nil end
for _,other in ipairs((OF.modifiers.BY_KEY[pick.key]or{}).excludes or{})do
if bT[other]~=nil and N[other]==nil then return nil end
end
if bj then am.anomalies=am.anomalies+1 end
bT[pick.key]=pick.level
N[pick.key]={level=pick.level,left=bV(pick.key,pick.level)}am.held=am.held+1
for _,other in ipairs(entry.excludes or{})do
if N[other]~=nil then
am.held=am.held-1
if G.is_anomaly(other)then
am.anomalies=am.anomalies-1
end
end
bT[other]=nil
N[other]=nil
end
return OF.modifiers.step_name(pick.key,pick.key.."="..pick.level)end
function G.deal_modifier(key,level)if not OF.util.is_host()then return nil end
local entry=OF.modifiers.BY_KEY[tostring(key or"")]if entry==nil then return nil end
level=math.floor(tonumber(level)or 0)if level<1 or level>OF.modifiers.step_count(entry)then return nil end
local cu=OF.modifiers.parse(OF.modifiers.text())
local name=bF(cu,{key=entry.key,level=level},aR())if name==nil then return nil end
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(cu))end)return name
end
local function aZ(entry)if entry==nil or type(entry.name)~="string"then return end
if not OF.util.asks(OF.actionlog,"auto")then return end
OF.actionlog.auto(OF.lang.fill("the chaos dealt a stunt: @",
OF.lang.t(entry.name)))end
function G.roll()if not OF.util.is_host()then return nil end
G.end_stunt()G.give_back_enemies()G.give_back_new_hands()G.spend_meta()G.give_back_powerups()G.give_back_tune()ad=ad+1
local bG=OF.modifiers.parse(OF.modifiers.text())
local bU,bk={},{}for key,bN in pairs(N)do
if bN.left==nil then
bU[key]=bN.level
else
bk[key]=bN
end
end
ao(bG,bU)N=bk
OF.util.seed_random()if math.random(G.stunt_odds())==1 then
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(bG))end)
local entry=G.draw_from_bag("stunt",G.stunt_pool(),math.random)
local put=entry~=nil and G.wear_stunt(entry)or nil
if put~=nil then
aZ(entry)G.hand_out_a_surprise()G.hand_out_a_victim()G.put_on_a_tune()G.deal_the_new_hands(nil)return OF.modifiers.parse(OF.modifiers.text())end
end
local aK=b2()
local names={}
local cj=aR()for _=1,G.deal_count()*G.meta_deal()do
if#aK==0 then break end
local at=math.random(#aK)
local pick=aK[at]table.remove(aK,at)
local name=bF(bG,pick,cj)if name~=nil then table.insert(names,name)end
end
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(bG))end)aL(names)G.hand_out_a_surprise()G.hand_out_a_victim()G.put_on_a_tune()G.deal_the_new_hands(names)return bG
end
function G.age(count)if not OF.util.is_host()then return{}end
count=math.floor(tonumber(count)or 1)if count<1 then count=1 end
local a8={}
local a9={}for key,ba in pairs(N)do
if ba.left~=nil then
ba.left=ba.left-count
if ba.left<=0 then
a8[key]=ba.level
table.insert(a9,key)end
end
end
if#a9==0 then return a9 end
local cv=OF.modifiers.parse(OF.modifiers.text())ao(cv,a8)for key in pairs(a8)do N[key]=nil end
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(cv))end)table.sort(a9)return a9
end
function G.capture_before()
local out={}if OF.util.asks(OF.enemies,"text")then out.enemies=OF.enemies.text()end
if OF.util.asks(OF.shuffle,"capture")then out.castle=OF.shuffle.capture()end
return out
end
function G.put_back_before()if not OF.util.is_host()or before==nil then return 0 end
local back=0
if before.enemies~=nil and not ax
and OF.util.asks(OF.enemies,"put_text")then
if OF.enemies.put_text(before.enemies)then back=back+1 end
end
if before.castle~=nil and aE and OF.util.asks(OF.shuffle,"put_back")then
local now=OF.shuffle.capture()if now.seed~=before.castle.seed or now.shape~=before.castle.shape then
if OF.shuffle.put_back(before.castle)then back=back+1 end
end
end
ax=false
aE=false
return back
end
function G.set(seconds,aa)if not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
seconds=tonumber(seconds)or 0
if not OF.finite(seconds)then seconds=0 end
seconds=math.floor(seconds)if seconds<0 then seconds=0 end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.ACTION,seconds)end
return false,"No host to ask yet - try again in a second."end
if seconds<=0 then
if not G.on()then return false,"The chaos is already off."end
G.end_stunt()G.give_back_enemies()G.give_back_powerups()G.give_back_tune()G.give_back_new_hands()G.forget_meta()
OF.util.publish(G.KEY,nil)
OF.util.publish(G.NEXT_KEY,nil)
local now=OF.modifiers.parse(OF.modifiers.text())
local bH={}if aB~=nil then
for key,level in pairs(aB)do bH[key]=level end
else
bH=now
ao(bH,aA())end
for key in pairs(chosen)do
if now[key]~=nil then bH[key]=now[key]end
end
OF.modifiers.borrow(function()
OF.modifiers.set_text(OF.modifiers.pack(bH))end)G.put_back_before()N={}aB=nil
chosen={}before=nil
frames=0
ad=0
G.forget_bags()G.forget_victims()
OF.notify.send_all("The chaos is over","info",4,nil,nil,true)if aa~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aa,OF.lang.t("stopped the chaos"))end
OF.actionlog.by_hand(OF.util.presser(aa),
OF.lang.t("stopped the chaos"))return true
end
local first=not G.on()if first then
aB=OF.modifiers.parse(OF.modifiers.text())chosen={}before=G.capture_before()end
OF.util.publish(G.KEY,seconds)
local wait=G.next_frames()frames=wait
OF.util.publish(G.NEXT_KEY,math.floor(wait/30))if first then
OF.notify.send_all("Chaos every @ seconds - hold on","warn",6,seconds,nil,true)if aa~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aa,
OF.lang.fill("chaos every @ seconds",tostring(seconds)))end
OF.actionlog.by_hand(OF.util.presser(aa),
OF.lang.fill("started the chaos: every @ seconds",tostring(seconds)))aI()T=1
ad=0
G.roll()wait=G.next_frames()frames=wait
OF.util.publish(G.NEXT_KEY,math.floor(wait/30))end
return true
end
function G.cycle(bx)
local current=G.interval()
local at=1
for i,seconds in ipairs(G.STEPS)do
if seconds==current then at=i end
end
at=at+1
if at>#G.STEPS then at=1 end
return G.set(G.STEPS[at],bx)end
function G.can_ask_host()if OF.util.is_host()then return true end
if not OF.util.asks(OF.net,"host_does")then return false end
local cd=OF.util.local_from_global(0)return cd~=nil and cd>0
end
function G.label()
local seconds=G.interval()if seconds<=0 then return nil end
return OF.lang.fill("every @s",seconds)end
local function bh()if not OF.util.is_host()then return end
if not G.on()then return end
if ag()then return end
if aj~=nil then
P=P-1
if P<=0 then
G.end_stunt()end
end
G.age(1)frames=frames-1
if frames>0 then
if frames%30==0 then
OF.util.publish(G.NEXT_KEY,math.floor(frames/30))end
return
end
T=T+1
if T>a2 then
aI()T=1
end
if T==aT then
G.quiet()else
G.roll()end
frames=G.next_frames()
OF.util.publish(G.NEXT_KEY,math.floor(frames/30))end
hook_event(HOOK_UPDATE,bh,{group="FREE"})
function G.countdown_colour(left,frame)if type(left)=="number"and left<=5 and math.floor((tonumber(frame)or 0)/15)%2==0 then
return 255,255,255
end
return 255,200,90
end
local function ce()if not G.on()then return end
if OF.util.menu_has_screen()then return end
local left=G.next_in()if left==nil then return end
local text
if G.seat_in_a_round(0)or ag()then return end
text=OF.lang.fill("Chaos in @s",left)djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local r,g,b=G.countdown_colour(left,OF.util.optional("get_global_timer",0)or 0)
OF.util.banner(text,0.7,r,g,b,255)end
hook_event(HOOK_ON_HUD_RENDER,ce,{group="FREE"})
local function bb()if not OF.util.asks(OF.modifiers,"keep_learning")then return end
local source=OF.modifiers.keep_learning()
local m=gMarioStates[0]
local stars=m~=nil and tonumber(m.numStars)or nil
local aW=OF.modifiers.room_level("learn")if OF.util.is_host()and aW>0 and stars~=nil
and not ae()then
OF.modifiers.set_learned(OF.modifiers.learn_count_for(stars,aW))end
if source=="mine"and stars~=nil and not ae()then
OF.modifiers.set_learned_mine(
OF.modifiers.learn_count_for(stars,OF.modifiers.level("learn")))end
end
hook_event(HOOK_UPDATE,bb,{group="FREE"})
function G.build_page(panel)
local rows={}table.insert(rows,panel.with_help(panel.label_row(OF.lang.t("The lobby deals itself something new on a clock, and never says what.")),
OF.lang.t("nobody is told what landed - finding out is the game")))if not G.can_ask_host()then
table.insert(rows,panel.label_row(
OF.lang.t("Waiting for the host - these are the host's to run.")))end
local on=G.on()
local r,g,b=255,255,255
if on then r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b end
local bd=panel.with_help(panel.gated_row("chaos",panel.tick(on,OF.lang.t("Chaos")),r,g,b,
function()OF.util.report(G.cycle(0))end),
OF.lang.t("press for the next interval, again to turn it off"))bd=panel.level_right(bd,on,G.label())table.insert(rows,bd)table.insert(rows,panel.with_help(panel.gated_confirm_row("chaos","chaosreset",
OF.lang.t("Reset this page"),200,200,200,
function()OF.util.report(G.reset_settings())end),
OF.lang.t("how wild, and every kind and card, to their defaults")))
local cf=panel.with_help(panel.gated_row("chaos",
OF.lang.t("How wild"),255,255,255,
function()OF.util.report(G.cycle_strength())end),G.strength_note())cf.right=G.strength_label()table.insert(rows,cf)if on then
if G.paused_by_round()then
table.insert(rows,panel.label_row(
OF.lang.t("Paused - the round has the lobby.")))else
local left=G.next_in()if left~=nil then
table.insert(rows,panel.label_row(
OF.lang.fill("Next in @s",left)))end
end
end
table.insert(rows,panel.header_row(OF.lang.t("What chaos may deal")))for _,kind in ipairs(G.KINDS)do
local key=kind.key
table.insert(rows,panel.with_help(panel.gated_row("chaos",panel.tick(G.kind_on(key),OF.lang.t(kind.name)),255,255,255,
function()OF.util.report(G.toggle_kind(key))end),
OF.lang.t(kind.help)))end
local cg=panel.with_help(panel.gated_row("chaos",
OF.lang.t("Never deal..."),255,255,255,
function()panel.go("chaosnot")end),
OF.lang.t("tick what the dice may never deal, and let the clock run"))
local bl=G.blocked_count()cg.right=bl>0 and tostring(bl)or""table.insert(rows,cg)for _,card in ipairs(G.DECK)do
local has=G.deck_has(card.letter)
local letter=card.letter
if G.KIND_OF_DECK[letter]==nil then
table.insert(rows,panel.with_help(panel.gated_row("chaos",panel.tick(has,OF.lang.t(card.name)),255,255,255,
function()OF.util.report(G.toggle_deck(letter))end),
OF.lang.t(card.help)))end
end
table.insert(rows,panel.back_row("fun"))return rows
end
function G.build_block_page(panel)
local rows={}table.insert(rows,panel.with_walk(panel.with_help(panel.label_row(OF.lang.t("Tick what the dice may never deal in this lobby.")),
OF.lang.t("a ticked row is out of the bag - the clock goes on dealing everything else"))))if not G.can_ask_host()then
table.insert(rows,panel.label_row(
OF.lang.t("Waiting for the host - these are the host's to run.")))end
local bn=G.blocked_count()if bn>0 then
local clear=panel.with_help(panel.gated_row("chaos",
OF.lang.t("Let the dice have everything back"),255,220,120,
function()OF.util.report(G.clear_blocks())end),
OF.lang.t("unticks every row at once, and the bag is whole again"))clear.right=tostring(bn)table.insert(rows,clear)end
for _,group in ipairs(OF.modifiers.grouped(nil))do
local bO=panel.header_row(OF.lang.t(group.name))if type(group.help)=="string"and group.help~=""then
bO=panel.with_help(bO,OF.lang.t(group.help))end
table.insert(rows,bO)for _,entry in ipairs(group.entries)do
local key=entry.key
table.insert(rows,panel.with_help(panel.gated_row("chaos",panel.tick(G.is_blocked(key),OF.lang.t(entry.name)),255,255,255,
function()OF.util.report(G.block(key))end),
OF.lang.t(entry.blurb or"one of the things a hand can deal")))end
end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.chaos~=nil then return end
panel.PAGES.chaos={title="Chaos",tab="room",up="chance",fold=false,build=function()return G.build_page(panel)end,}if panel.PAGES.chaosnot==nil then
panel.PAGES.chaosnot={title="Never deal",tab="room",up="chaos",build=function()return G.build_block_page(panel)end,}end
end,{group="FREE"})hook_event(HOOK_ON_MODS_LOADED,function()if OF.net==nil or OF.net.register_action==nil then return end
OF.net.register_action(G.ACTION,"chaos",function(ck,seconds)if not OF.util.is_host()then return false,"Only the host."end
return G.set(tonumber(seconds)or 0,ck)end)
OF.net.register_action(G.RESET_ACTION,"chaos",function()if not OF.util.is_host()then return false,"Only the host."end
return G.reset_settings()end)
OF.net.register_action(G.WILD_ACTION,"chaos",function(_,key)if not OF.util.is_host()then return false,"Only the host."end
return G.set_strength(tostring(key or""))end)
OF.net.register_action(G.DECK_ACTION,"chaos",function(_,letter,want)if not OF.util.is_host()then return false,"Only the host."end
local wanted=nil
if tonumber(want)==1 then wanted=true elseif tonumber(want)==0 then wanted=false end
return G.toggle_deck(tostring(letter or""),wanted)end)
OF.net.register_action(G.BLOCK_ACTION,"chaos",function(_,key,want)if not OF.util.is_host()then return false,"Only the host."end
local name=tostring(key or"")if OF.modifiers.BY_KEY[name]==nil then return G.clear_blocks()end
local wanted=nil
if tonumber(want)==1 then wanted=true elseif tonumber(want)==0 then wanted=false end
return G.block(name,wanted)end)end,{group="FREE"})hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.is_host()then return end
local saved=OF.util.stored(aM,"")if type(saved)=="string"and saved~=""then
OF.util.publish(G.BLOCK_KEY,saved)end
local bP=OF.util.stored(G.DECK_KEY,"")if type(bP)=="string"and string.sub(bP,1,2)=="d:"then
OF.util.publish(G.DECK_KEY,string.sub(bP,3))end
end,{group="FREE"})
function G.ready()return true
end
