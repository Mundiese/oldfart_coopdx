OF=OF or{}
OF.harsh=OF.harsh or{}
local G=OF.harsh
local bu=0.5
local cj=24.0
local bI=30
local aX=8
local U=8
local bZ=8
local a5=255
local b_=0xFF
local b0=0x40
local O=0x100
local di=0x1A
local J=30
local b1=3
local a2=10*J
local bJ=3
local aY=10*60*J
local b2=60*J
local bK=0.5
local aT=150
local ck=4
local b3=0x880
G.LIST={{key="coins",name="Coins bite",blurb="a coin is no longer something you want to touch",levels={{name="it hurts",hurt=bZ},{name="it costs you a life",life=1},{name="it kills you",kill=true},},},{key="dawdle",name="Keep moving",blurb="go slower than this and your health drains",levels={{name="standing still",speed=bu},{name="slower than a run",speed=cj},},},{key="flawless",name="Damageless",blurb="get hurt and the level starts again for you",levels={{name="any damage at all",grace=0},},},{key="bonk",name="On a bonk",blurb="hit a wall in the air and this is what it costs",levels={{name="it hurts",hurt=U},{name="the wall bonks back harder each time",hurt=U,rises=U,within=a2},{name="it kills you",kill=true},{name="the third bonk in ten seconds ends the level",restart=true,streak=b1,within=a2},{name="start the level again",restart=true},{name="wipe the lobby's save - every star gone",wipes=true,press="A bonk wipes the lobby's save - every star gone"},},},{key="frail",name="Fragile",blurb="the meter has a ceiling, and it is not eight wedges",levels={{name="six wedges",cap=6*O},{name="four wedges",cap=4*O},{name="two wedges",cap=2*O},{name="a wedge less every minute",cap=O,falls=O,every=b2},{name="one wedge, and the next hit is the last",cap=O},},},{key="nomend",name="Nothing mends you",blurb="what you have lost, you have lost",levels={{name="coins and gifts do nothing",counter=true},{name="nothing at all, not even the water",counter=true,ceiling=true},},},{key="deadline",name="The level has a deadline",blurb="run out of time and the level starts again for you",levels={{name="five minutes",frames=300*J},{name="three minutes",frames=180*J},{name="ninety seconds",frames=90*J},{name="half a minute",frames=30*J},{name="fifteen seconds",frames=15*J},},},{key="hits",name="Everything hits harder",blurb="whatever it was that hurt you, it takes more off",levels={{name="half again",more=0.5},{name="twice as much",more=1.0},{name="three times as much",more=2.0},{name="four times as much",more=3.0},},},{key="eject",name="Eject",blurb="leaving a level throws you out with the eject launch",levels={{name="a nudge",boost=1.0},{name="a shove",boost=2.0},{name="a proper yeet",boost=4.0},{name="clear off the map",boost=8.0},},},{key="death",name="On dying",blurb="what a death costs beyond the life it already costs",levels={{name="you come back hurt",hurt=U},{name="you come back hurt, worse every death",hurt=U,rises=U,within=aY},{name="the third death in ten minutes ends the level",restart=true,streak=bJ,within=aY},{name="the level starts again",restart=true},{name="a fresh start on the castle grounds",castle=true},{name="out until you leave - you watch from then on",permadeath=true},{name="wipe the lobby's save too - every star gone",wipes=true,press="A death wipes the lobby's save - every star gone"},},},{key="linked",name="One death is everybody's",blurb="when one player dies, the others pay for it too",levels={{name="everybody here loses a wedge",link="here",hurt=ck},{name="everybody here dies too",link="here",kill=true},{name="everybody in the lobby dies too",link="all",kill=true},},},}G.BY_KEY={}for _,entry in ipairs(G.LIST)do G.BY_KEY[entry.key]=entry end
G.STEP_FIELDS={name=true,press=true,hurt=true,life=true,kill=true,restart=true,castle=true,permadeath=true,wipes=true,speed=true,grace=true,cap=true,counter=true,ceiling=true,frames=true,more=true,each=true,coins=true,link=true,streak=true,within=true,falls=true,every=true,later=true,rises=true,airborne=true,boost=true,}
local bL={"streak","falls","later"}
local cu={{field="speed",tier=1,size=function(s)return s.speed end},{field="each",tier=1,size=function(s)return s.each end},{field="coins",tier=1,size=function(s)return s.coins end},{field="more",tier=1,size=function(s)return s.more end},{field="frames",tier=1,size=function(s)return-s.frames end},{field="grace",tier=1,size=function(s)return-s.grace end},{field="counter",tier=1,size=function(s)return s.ceiling and 1 or 0 end},{field="cap",tier=1,size=function(s)return-s.cap end},{field="boost",tier=1,size=function(s)return s.boost end},{field="hurt",tier=2,size=function(s)return s.hurt+(s.rises or 0)+(s.airborne and bK or 0)end},{field="life",tier=3,size=function(s)return s.life end},{field="kill",tier=4,size=function(s)return s.link=="all"and 1 or 0 end},{field="restart",tier=5,size=function()return 0 end},{field="castle",tier=6,size=function()return 0 end},{field="permadeath",tier=7,size=function()return 0 end},{field="wipes",tier=8,size=function()return 0 end},}
function G.harshness(step)if type(step)~="table"then return nil end
for field in pairs(step)do
if G.STEP_FIELDS[field]~=true then return nil end
end
local whole=true
for i=1,#bL do
if step[bL[i]]~=nil then whole=false end
end
for i=1,#cu do
local bE=cu[i]if step[bE.field]~=nil then
local size=tonumber(bE.size(step))if size==nil then return nil end
return bE.tier,size,whole,bE.field
end
end
return nil
end
function G.standing_drain(step)if step==nil or(tonumber(step.speed)or 0)<=0 then return 0 end
return 1/aX
end
function G.headroom(step)if step==nil or step.cap==nil then return nil end
return math.floor((step.cap-O)/b0)end
local function aJ(ca,bs)if ca==nil or bs==nil then return false end
local room=G.headroom(ca)if room==nil or room>0 then return false end
return G.standing_drain(bs)>0
end
function G.in_the_way(key,step)
local entry=G.BY_KEY[key]if entry==nil then return nil end
local wanted=(entry.levels or{})[math.floor(tonumber(step)or 0)]if wanted==nil then return nil end
for _,other in ipairs(G.LIST)do
if other.key~=key then
local at=G.lobby_at(other.key)
local on=at>0 and(other.levels or{})[at]or nil
if on~=nil and(aJ(wanted,on)or aJ(on,wanted))then
return other,on
end
end
end
return nil
end
function G.collision_refusal(entry,other)if entry==nil or other==nil then return""end
return OF.lang.fill("@ and @ make a death loop - the lobby may have one of them.",
OF.lang.t(entry.name),OF.lang.t(other.name))end
local bb=200
local al={"ofHarsh"}G.WIRE_CHUNK=bb
G.WIRE_KEYS=al
G.WIRE_KEY=al[1]
local bd="="
local bM=","
local am,cM,bN=0,nil,nil
local aj={}
local function parse(text)
local cv={}for piece in string.gmatch(tostring(text or""),"[^"..bM.."]+")do
local key,step=string.match(piece,"^(.-)"..bd.."(%d+)$")
local entry=key~=nil and G.BY_KEY[key]or nil
if entry~=nil then
step=math.floor(tonumber(step)or 0)
local top=G.dial_steps(entry)if step>top then step=top end
if step>0 then cv[key]=step end
end
end
for _,entry in ipairs(G.LIST)do
local at=cv[entry.key]
local step=at~=nil and(entry.levels or{})[at]or nil
if step~=nil and G.standing_drain(step)>0 then
for _,other in ipairs(G.LIST)do
local cb=other.key~=entry.key and cv[other.key]or nil
local cw=cb~=nil
and(other.levels or{})[cb]or nil
if aJ(cw,step)then cv[entry.key]=nil end
end
end
end
return cv
end
G.parse=parse
local function bf(dv)
local parts={}for _,entry in ipairs(G.LIST)do
local step=dv[entry.key]or 0
if step>0 then
table.insert(parts,entry.key..bd..tostring(step)..bM)end
end
return parts
end
local function pack(dw)return table.concat(bf(dw))end
G.pack=pack
function G.text()return pack(G.room())end
function G.put_text(text)if not OF.util.is_host()then return false end
text=tostring(text or"")if G.text()==text then return false end
local ok=G.publish_set(parse(text))return ok==true
end
function G.room()if bN==nil or cM~=am then
cM=am
bN=parse(OF.util.joined(al))end
return bN
end
function G.lobby_at(key)
local cY=aj[key]or 0
if cY>0 then return cY end
return G.room()[key]or 0
end
G.LOBBY_ONLY={linked="your death still reaches everybody else - this one is the lobby's",}
function G.can_be_mine(key)if G.BY_KEY[key]==nil then return false end
return G.LOBBY_ONLY[key]==nil
end
function G.lobby_only_why(key)return G.LOBBY_ONLY[key]end
G.mine=G.mine or{}G.mineLevel=G.mineLevel or{}
function G.mine_level(key)
local entry=G.BY_KEY[key]if entry==nil then return 1 end
local top=G.dial_steps(entry)if top<1 then return 1 end
return OF.util.clamp(math.floor(G.mineLevel[key]or 1),1,top)end
function G.mine_state(key)if not G.can_be_mine(key)then return nil end
local cZ=G.mine[key]if cZ==nil then return nil end
local aZ=G.room()[key]or 0
if cZ==false then
if aZ<=0 then return nil end
return false
end
local entry=G.BY_KEY[key]
local steps=entry~=nil and G.dial_steps(entry)or 1
if steps<=1 and aZ>0 and aZ==G.mine_level(key)then return nil end
return true
end
function G.mine_any()for key in pairs(G.mine)do
if G.mine_state(key)~=nil then return true end
end
return false
end
function G.round_holds()return not OF.groups.free_here()end
local function a6(key,b4)if G.mine_state(key)==nil and G.lobby_at(key)==0 then
return 0,false
end
if not b4 and G.round_holds()then return 0,false end
local cN=G.mine_state(key)if cN==true then return G.mine_level(key),true end
if cN==false then return 0,true end
return G.lobby_at(key),false
end
local function cl(cx,b5)for _,other in ipairs(G.LIST)do
if other.key~=cx then
local at=(a6(other.key,b5))
local step=at>0 and(other.levels or{})[at]or nil
if step~=nil and G.headroom(step)==0 then return other end
end
end
return nil
end
function G.in_force(key,a3)
local level,mine=a6(key,a3)if level<=0 then return level,mine end
local entry=G.BY_KEY[key]
local step=entry~=nil and(entry.levels or{})[level]or nil
if step~=nil and G.standing_drain(step)>0
and cl(key,a3)~=nil then
return 0,mine
end
return level,mine
end
function G.level_is_yours(key)
local _,mine=G.in_force(key)return mine
end
function G.suspended(key)if not G.round_holds()then return false end
return(G.in_force(key,true))>0 and(G.in_force(key))==0
end
function G.mine_in_the_way(key,step)
local entry=G.BY_KEY[key]if entry==nil then return nil end
local wanted=(entry.levels or{})[math.floor(tonumber(step)or 0)]if wanted==nil then return nil end
for _,other in ipairs(G.LIST)do
if other.key~=key then
local at=(a6(other.key,true))
local on=at>0 and(other.levels or{})[at]or nil
if on~=nil and(aJ(wanted,on)or aJ(on,wanted))then
return other,on
end
end
end
return nil
end
function G.settle_mine(key)if G.mine_state(key)==nil then
G.mine[key]=nil
G.mineLevel[key]=nil
end
end
function G.set_mine(key,bF)if G.BY_KEY[key]==nil then return false,"That rule is not in this build."end
if not G.can_be_mine(key)then
return false,OF.lang.t(G.LOBBY_ONLY[key])end
if bF==nil then
G.mine[key]=nil
G.mineLevel[key]=nil
return true
end
if bF==true then
local cc=G.mine_in_the_way(key,G.mine_level(key))if cc~=nil then
return false,G.collision_refusal(G.BY_KEY[key],cc)end
end
G.mine[key]=bF==true
if bF==true and G.mineLevel[key]==nil then
G.mineLevel[key]=1
end
G.settle_mine(key)return true
end
function G.set_mine_level(key,level)
local entry=G.BY_KEY[key]if entry==nil then return false,"That rule is not in this build."end
if not G.can_be_mine(key)then
return false,OF.lang.t(G.LOBBY_ONLY[key])end
if type(level)~="number"then return false,"That is not a setting."end
level=math.floor(level)if level<=0 then return G.set_mine(key,false)end
if level>G.dial_steps(entry)then
return false,"That rule does not go that far."end
local cd=G.mine_in_the_way(key,level)if cd~=nil then
return false,G.collision_refusal(entry,cd)end
G.mine[key]=true
G.mineLevel[key]=level
G.settle_mine(key)return true
end
function G.clear_mine()G.mine={}G.mineLevel={}return true
end
function G.level(key)return(G.in_force(key))end
for _,bo in ipairs(al)do
hook_on_sync_table_change(gGlobalSyncTable,bo,bo,function()am=am+1
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(bo)then
return
end
end)end
function G.step_count(entry)if entry==nil or entry.levels==nil then return 1 end
return#entry.levels
end
function G.dial_steps(entry)if entry==nil or entry.levels==nil then return 0 end
local n=0
for _,step in ipairs(entry.levels)do
if step.wipes then return n end
n=n+1
end
return n
end
function G.step(key)
local entry=G.BY_KEY[key]
local at=G.lobby_at(key)if entry==nil or at<=0 then return nil end
return(entry.levels or{})[at]end
function G.step_name(key)
local step=G.step(key)return step~=nil and step.name or nil
end
function G.stop_name_at(key,level)
local entry=G.BY_KEY[key]if entry==nil then return nil end
if type(level)~="number"or level<=0 then return nil end
local step=(entry.levels or{})[level]return step~=nil and step.name or nil
end
function G.any_on()for _,entry in ipairs(G.LIST)do
if G.lobby_at(entry.key)>0 then return true end
end
return false
end
function G.label()
local names={}for _,entry in ipairs(G.LIST)do
if G.lobby_at(entry.key)>0 then
table.insert(names,OF.lang.t(entry.name))end
end
if#names==0 then return OF.lang.t("nothing")end
return table.concat(names,", ")end
function G.may_wipe()if not OF.util.asks(OF.save,"can_edit")or not OF.util.asks(OF.save,"set_all_stars")then
return false,"This build cannot edit the save file."end
local bp,why
if OF.util.asks(OF.save,"menu_can_edit")then
bp,why=OF.save.menu_can_edit()else
bp,why=OF.save.can_edit()end
if not bp then return false,why end
if not OF.util.asks(OF.perms,"can")or not OF.perms.can("save_edit")then
return false,OF.util.RANK_REFUSAL
end
if not OF.groups.free_here()then
return false,"Not while a round, a race or a hold has the lobby."end
return true
end
G.PACKET_INTRO="hint"G.PACKET_MINE="hmine"
local aL=nil
local ah=0
local bw=60*30
local function a4()if OF.util.flag(gServerSettings.skipIntro)==1 then return false end
if set_mario_action==nil then return false end
local m=gMarioStates[0]if m==nil then return false end
if gNetworkPlayers[0]==nil
or gNetworkPlayers[0].currLevelNum~=LEVEL_CASTLE_GROUNDS then
return false
end
aL=OF.util.hud_room_flags()ah=0
set_mario_action(m,ACT_INTRO_CUTSCENE,0)return true
end
local function b6()if aL==nil then return end
local m=gMarioStates[0]ah=ah+1
local over=m==nil or m.action~=ACT_INTRO_CUTSCENE
if not over and ah<bw then return end
OF.util.optional("hud_set_value",nil,HUD_DISPLAY_FLAGS,aL)aL=nil
ah=0
end
local function aa()
local cS,why=G.may_wipe()if not cS then return false,why end
local ok,refused=OF.save.set_all_stars(false)if not ok then return false,refused end
OF.save.erase_current()
local moved=false
if OF.util.asks(OF.net,"warp_everyone")then
moved=OF.net.warp_everyone(LEVEL_CASTLE_GROUNDS,1,0)==true
end
if not moved and OF.util.asks(OF.net,"warp_local")then
OF.net.warp_local(LEVEL_CASTLE_GROUNDS,1,0)end
if OF.util.flag(gServerSettings.skipIntro)==0 then
if OF.util.is_host()then
OF.util.tell_all({ofp=G.PACKET_INTRO})end
a4()end
return true
end
G.wipe_and_start_over=aa
function G.publish_set(dA)if not OF.util.is_host()then return false,"Only the host sets these."end
local bO=OF.util.chunk_parts(bf(dA),bb)if bO==nil or#bO>#al then
return false,"That is too much to send to the lobby at once."end
local c_=true
for index,cT in ipairs(al)do
if not OF.util.publish(cT,bO[index]or"")then c_=false end
end
if not c_ then
return false,"That is too much to send to the lobby at once."end
am=am+1
return true
end
function G.apply(key,step,aU)if not OF.util.is_host()then return false,"Only the host sets these."end
local entry=G.BY_KEY[key]if entry==nil then return false,"That rule is not in this build."end
step=math.floor(tonumber(step)or 0)if step<0 then step=0 end
local top=G.dial_steps(entry)if step>top then step=top end
local dp=G.room()if(dp[key]or 0)==step then return true end
local ce=G.in_the_way(key,step)if ce~=nil then
return false,G.collision_refusal(entry,ce)end
local wanted={}for other,at in pairs(dp)do wanted[other]=at end
if step<=0 then wanted[key]=nil else wanted[key]=step end
local cU=G.step_name(key)
local ok,why=G.publish_set(wanted)if not ok then return false,why end
local bq=G.step_name(key)or"off"if aU~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(aU,OF.lang.fill("@: @",OF.lang.t(entry.name),
OF.lang.t(bq)))end
OF.actionlog.by_hand(OF.util.presser(aU),
OF.lang.fill("set harsh rules: @",
OF.lang.t(entry.name)..": "..OF.lang.t(bq)),cU,bq)return true
end
function G.set_here(bG,key,step)if not OF.util.is_host()then return false,"Only the host sets these."end
if bG==nil then return false,"Who asked?"end
if OF.perms.tier(bG)<OF.perms.required("rules",bG)then
return false,OF.util.RANK_REFUSAL
end
return G.apply(key,step,bG)end
function G.set(key,step)
local entry=G.BY_KEY[key]if entry==nil then return false,"That rule is not in this build."end
step=math.floor(tonumber(step)or 0)if step<0 then step=0 end
local top=G.step_count(entry)if step>top then step=top end
local wanted=(entry.levels or{})[step]if wanted~=nil and wanted.wipes then
local cV,why=G.may_wipe()if not cV then return false,why end
aj[key]=step
return true
end
aj[key]=nil
if not OF.perms.can("rules")then return false,OF.util.RANK_REFUSAL end
local cf=G.in_the_way(key,step)if cf~=nil then
return false,G.collision_refusal(entry,cf)end
if OF.util.is_host()then return G.apply(key,step,0)end
if OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_does("harsh",key,step)if ok and OF.util.asks(OF.panel,"want")then OF.panel.want("harsh",key,step)end
return ok,why
end
return false,"No host to ask yet - try again in a second."end
function G.press_steps(entry)if entry==nil or entry.levels==nil then return 0 end
local cm=G.dial_steps(entry)if cm>=#entry.levels then return cm end
if not G.may_wipe()then return cm end
for n,step in ipairs(entry.levels)do
if step.wipes then return n end
end
return cm
end
function G.panel_at(key)
local cy=G.lobby_at(key)if OF.util.asks(OF.panel,"wanted")then
local c0=OF.panel.wanted("harsh",key,cy)if c0~=nil then return c0,true end
end
return cy,false
end
function G.cycle(key)
local entry=G.BY_KEY[key]if entry==nil then return false,"That rule is not in this build."end
local top=G.press_steps(entry)
local at=G.panel_at(key)if at>top then return G.set(key,0)end
return G.set(key,at>=top and 0 or at+1)end
function G.clear()for _,entry in ipairs(G.LIST)do aj[entry.key]=nil end
if not next(G.room())then return true end
if not OF.perms.can("rules")then return false,OF.util.RANK_REFUSAL end
if OF.util.is_host()then return G.clear_now(0)end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("harshclear")end
return false,"No host to ask yet - try again in a second."end
function G.clear_here(bH)if not OF.util.is_host()then return false,"Only the host clears these."end
if bH==nil then return false,"Who asked?"end
if OF.perms.tier(bH)<OF.perms.required("rules",bH)then
return false,OF.util.RANK_REFUSAL
end
return G.clear_now(bH)end
function G.clear_now(aV)
local cH=G.label()
local ok,why=G.publish_set({})if not ok then return false,why end
if aV~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(aV,OF.lang.t("Every harsh setting is off"))end
OF.actionlog.by_hand(OF.util.presser(aV),
OF.lang.t("set harsh rules: every one of them off"),cH,nil)return true
end
function G.disarm()
local cI=0
for _,entry in ipairs(G.LIST)do
if aj[entry.key]~=nil then
aj[entry.key]=nil
cI=cI+1
end
end
return cI
end
function G.stand_down()
local cn=0
for _,entry in ipairs(G.LIST)do
local at=aj[entry.key]
local step=at~=nil and(entry.levels or{})[at]or nil
if step~=nil and step.wipes then
aj[entry.key]=nil
cn=cn+1
end
end
if cn>0 then
OF.notify.show("The lobby was borrowed - the save wipe is switched off again","warn",8)end
return cn
end
function G.allowed(m)if not OF.groups.free_here()then return false end
if not OF.util.can_play(0)then return false end
if m==nil then return false end
if m.action==ACT_BUBBLED then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_INTANGIBLE)then return false end
return true
end
local function bP(m,co)if m==nil or co==nil or co<=0 then return false end
m.hurtCounter=math.min(a5,(m.hurtCounter or 0)+co)return true
end
local aN={}if type(ACT_TOP_OF_POLE)=="number"then
aN[ACT_TOP_OF_POLE]=true
end
if type(ACT_TOP_OF_POLE_TRANSITION)=="number"then
aN[ACT_TOP_OF_POLE_TRANSITION]=true
end
function G.parked_on_a_pole(m)if m==nil then return false end
return aN[m.action]==true
end
local function dr(m)if m==nil then return false end
m.health=b_
if m.playerIndex==0 and G.parked_on_a_pole(m)and type(set_mario_action)=="function"then
m.forwardVel=-2.0
set_mario_action(m,ACT_SOFT_BONK,0)end
return true
end
local function cp(m,dj)if m==nil then return false end
local was=tonumber(m.numLives)or 0
local now=was-(tonumber(dj)or 0)if now<0 then now=0 end
if now==was then return false end
m.numLives=now
return true
end
function G.loops_on_respawn()if G.level("nomend")>0 then return true end
local at=G.level("frail")if at>0 then
local step=(G.BY_KEY.frail.levels or{})[at]if step~=nil and(step.cap or 0)<=O then return true end
end
return G.level("dawdle")>0
end
local function bQ(moved)if moved~=true then return moved end
if not G.loops_on_respawn()then return moved end
if OF.util.asks(OF.gamemodes,"give_full_health")then
OF.gamemodes.give_full_health()end
return moved
end
local function aG()if not OF.util.asks(OF.save,"reload_level")then return false end
return bQ(OF.save.reload_level())end
local function bx()if not OF.util.asks(OF.net,"warp_local")then return false end
return bQ(OF.net.warp_local(LEVEL_CASTLE_GROUNDS,1,0))end
G.REPORT_ACTION="harshhit"
function G.wipes_next(key,at)
local entry=G.BY_KEY[key]
local bR=entry~=nil and(entry.levels or{})[(at or 0)+1]or nil
return bR~=nil and bR.wipes==true
end
function G.host_heard(key)if not OF.util.is_host()then return false end
key=tostring(key or"")
local entry=G.BY_KEY[key]if entry==nil then return false end
local at=aj[key]
local step=at~=nil and(entry.levels or{})[at]or nil
if step==nil or not step.wipes then return false end
local cW,why=G.may_wipe()aj[key]=nil
if not cW then return false,why end
return aa()end
local function aS(m,key,step)if step==nil then return false end
if not OF.util.is_host()and G.wipes_next(key,G.level(key))and OF.perms.can("harsh_report")and OF.util.asks(OF.net,"host_does")then
OF.net.host_does(G.REPORT_ACTION,key)end
if step.hurt~=nil then return bP(m,step.hurt)end
if step.life~=nil then return cp(m,step.life)end
if step.kill then return dr(m)end
if step.restart then return aG()end
if step.castle then return bx()end
if step.permadeath then return G.fall_for_good()end
if step.wipes then
local cX,why=G.may_wipe()if not cX then
aj[key]=nil
return OF.util.report(false,why)end
aj[key]=nil
return OF.util.report(aa())end
return false
end
function G.on_coin(m,dD,bS)if m==nil or m.playerIndex~=0 then return end
if bS~=INTERACT_COIN then return end
local at=G.level("coins")if at<=0 then return end
if not G.allowed(m)then return end
local step=(G.BY_KEY.coins.levels or{})[at]if step==nil then return end
aS(m,"coins",step)end
hook_event(HOOK_ON_INTERACT,function(m,dB,bT)G.on_coin(m,dB,bT)end,{group="FREE"})
local av=0
local ai=0
local function ab()av=0
ai=0
end
local function c1(m)
local at=G.level("dawdle")if at<=0 then return ab()end
local step=(G.BY_KEY.dawdle.levels or{})[at]if step==nil or step.speed==nil then return ab()end
local speed=math.abs(tonumber(m.forwardVel)or 0)if speed>=step.speed then return ab()end
av=av+1
if av<=bI then return false end
ai=ai+1
if ai<aX then return false end
ai=0
return bP(m,1)end
local P=nil
local function cJ(m)
local at=G.level("flawless")if at<=0 then P=nil return false end
local step=(G.BY_KEY.flawless.levels or{})[at]
local bU=tonumber(m.health)if step==nil or bU==nil then P=nil return false end
local was=P
P=bU
if was==nil then return false end
if was-bU<=(step.grace or 0)then return false end
P=nil
return aG()end
local aB=0
local function aO()aB=0
end
function G.frail_ceiling()
local at=G.level("frail")if at<=0 then return nil end
local step=(G.BY_KEY.frail.levels or{})[at]if step==nil or step.cap==nil then return nil end
if step.falls==nil or step.every==nil then return step.cap end
local br=b3-step.falls*math.floor(aB/step.every)if br<step.cap then br=step.cap end
return br
end
local function dl(m)
local at=G.level("frail")if at<=0 then aO()return false end
local step=(G.BY_KEY.frail.levels or{})[at]if step==nil or step.cap==nil then aO()return false end
if step.falls~=nil then aB=aB+1 end
local cg=G.frail_ceiling()or step.cap
local c2=tonumber(m.health)or 0
if c2<=cg then return false end
m.health=cg
P=nil
return true
end
local ao=nil
local function ad()ao=nil
end
local function c3(m)
local at=G.level("nomend")if at<=0 then return ad()end
local step=(G.BY_KEY.nomend.levels or{})[at]if step==nil then return ad()end
if step.counter then m.healCounter=0 end
if not step.ceiling then return ad()end
local bg=tonumber(m.health)or 0
if bg<O then return ad()end
if ao==nil or bg<ao then ao=bg end
if bg>ao then
m.health=ao
P=nil
return true
end
return false
end
local N=0
local function cK(m)
local at=G.level("deadline")if at<=0 then
N=0
return false
end
local step=(G.BY_KEY.deadline.levels or{})[at]if step==nil or step.frames==nil then
N=0
return false
end
N=N+1
if N<step.frames then return false end
N=0
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Out of time - the level starts again","bad",5)end
return aG()end
function G.deadline_left()
local at=G.level("deadline")if at<=0 then return nil end
local step=(G.BY_KEY.deadline.levels or{})[at]if step==nil or step.frames==nil then return nil end
local left=step.frames-N
if left<0 then left=0 end
return left
end
local bz=30*J
local bA=10*J
local function bB(left)
local seconds=math.ceil(left/J)return string.format("%.0f:%02.0f",(seconds-seconds%60)/60,seconds%60)end
local function bh()
local left=G.deadline_left()if left==nil then return end
if OF.util.menu_has_screen()then return end
if not OF.util.asks(OF.util,"banner")then return end
local r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
if left<=bA then
r,g,b=255,96,96
elseif left<=bz then
r,g,b=255,176,96
end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
OF.util.banner(bB(left),1.1,r,g,b,255,{under={text=OF.lang.t("out of time and the level starts again"),scale=0.7},})end
hook_event(HOOK_ON_HUD_RENDER,bh,{group="FREE"})
local ap=nil
local function c4(m)
local now=tonumber(m.hurtCounter)or 0
local at=G.level("hits")if at<=0 then
ap=now
return false
end
local step=(G.BY_KEY.hits.levels or{})[at]if step==nil or step.more==nil then
ap=now
return false
end
local mark=ap
if mark==nil then
ap=now
return false
end
local cz=mark>0 and(mark-1)or 0
local c5=now-cz
if c5<=0 then return false end
return bP(m,math.floor(c5*step.more))end
local aH=nil
local aD={}
local aw={}
local ax={};(function()
local c6={ACT_AIR_HIT_WALL,ACT_GROUND_BONK}
local gated={ACT_BACKWARD_AIR_KB}
local cO={ACT_SOFT_BONK,ACT_BACKWARD_GROUND_KB,ACT_SOFT_BACKWARD_GROUND_KB,ACT_HARD_BACKWARD_GROUND_KB,ACT_FORWARD_GROUND_KB,ACT_SOFT_FORWARD_GROUND_KB,ACT_HARD_FORWARD_GROUND_KB,ACT_FORWARD_AIR_KB,ACT_HARD_FORWARD_AIR_KB,ACT_HARD_BACKWARD_AIR_KB}for i=1,2 do
if c6[i]~=nil then aD[c6[i]]=true end
end
if gated[1]~=nil then aw[gated[1]]=true end
for i=1,10 do
if cO[i]~=nil then ax[cO[i]]=true end
end
for c7 in pairs(aD)do ax[c7]=true end
for c8 in pairs(aw)do ax[c8]=true end
end)()
function G.bonk_actions()
local cL={}for c9 in pairs(aD)do cL[c9]="always"end
for da in pairs(aw)do cL[da]="unhurt"end
return cL
end
local aE=0
local ae=0
local aF=0
local function aP()aE=0
ae=0
aF=0
end
local function dt(m)
local bi=m.action
local was=aH
aH=bi
local at=G.level("bonk")if at<=0 then aP()return false end
aF=aF+1
if bi==was then return false end
if ax[was]==true then return false end
if aD[bi]~=true then
if aw[bi]~=true then return false end
if(tonumber(m.hurtCounter)or 0)~=0 then return false end
if(tonumber(m.knockbackTimer)or 0)~=0 then return false end
end
local step=(G.BY_KEY.bonk.levels or{})[at]if step==nil then return false end
if step.within~=nil and aF>step.within then
aE=0
ae=0
end
aF=0
if step.rises~=nil then
local db=(step.hurt or 0)+step.rises*aE
aE=aE+1
return bP(m,db)end
if step.streak~=nil then
ae=ae+1
if ae<step.streak then return false end
ae=0
return aS(m,"bonk",step)end
return aS(m,"bonk",step)end
local aC=0
local ag=0
local aM=0
local ak=nil
local aQ=nil
function G.tallied()return{deaths=aC,bonks=ag,hits=aM,total=aC+ag+aM}end
function G.tally_line()
local count=G.tallied()
local cq={}cq[1]=OF.lang.fill("@ deaths",tostring(count.deaths))cq[2]=OF.lang.fill("@ walls",tostring(count.bonks))cq[3]=OF.lang.fill("@ wounds",tostring(count.hits))return table.concat(cq,", ")end
local function b7(m)
local now=tonumber(m.hurtCounter)or 0
local bj=m.action
local bt=aQ
aQ=bj
local mark=ak
ak=now
if mark==nil then return false end
local counted=false
local cA=mark>0 and(mark-1)or 0
if now-cA>0 then
aM=aM+1
counted=true
end
if bj~=bt and ax[bt]~=true then
if aD[bj]==true then
ag=ag+1
counted=true
elseif aw[bj]==true
and(tonumber(m.hurtCounter)or 0)==0
and(tonumber(m.knockbackTimer)or 0)==0 then
ag=ag+1
counted=true
end
end
return counted
end
local function b8()aC=aC+1
return true
end
G.PACKET_DIED="hdied"G.PACKET_LINK="hlink"
local R=0
local aK={}
local function cB()if R>0 then R=R-1 end
for cP,left in pairs(aK)do
if left<=1 then aK[cP]=nil else aK[cP]=left-1 end
end
end
local function a_(level,area,who,dq)
local at=G.level("linked")if at<=0 then return false end
local step=(G.BY_KEY.linked.levels or{})[at]if step==nil then return false end
if step.link~="all"then
local dm=gNetworkPlayers[0]if dm==nil then return false end
if dm.currLevelNum~=math.floor(tonumber(level)or-1)then return false end
if dm.currAreaIndex~=math.floor(tonumber(area)or-1)then return false end
if dq~=nil and dm.currActNum~=math.floor(tonumber(dq)or-1)then return false end
end
local m=gMarioStates[0]if not G.allowed(m)then return false end
if R>0 then return false end
R=aT
local a0=math.floor(tonumber(who)or-1)
local a7=(a0>=0 and a0<MAX_PLAYERS)and OF.util.local_from_global(a0)or nil
local name=a7~=nil and gNetworkPlayers[a7]~=nil
and gNetworkPlayers[a7].name or nil
if OF.util.asks(OF.notify,"show")then
if name~=nil then
OF.notify.show("@ died, and you were linked to it","bad",4,name)else
OF.notify.show("Somebody died, and you were linked to it","bad",4)end
end
return aS(m,"linked",step)end
local function a1(aI)if not OF.util.is_host()then return false end
local at=(G.in_force("linked",true))if at<=0 then return false end
local step=(G.BY_KEY.linked.levels or{})[at]if step==nil then return false end
local np=gNetworkPlayers[aI]if np==nil or not np.connected then return false end
if OF.groups~=nil then
if not OF.groups.affects(aI)then return false end
elseif(not OF.groups.free_here())then
return false
end
if not OF.util.can_play(aI)then return false end
local level=math.floor(tonumber(np.currLevelNum)or 0)
local area=math.floor(tonumber(np.currAreaIndex)or 0)
local dc=math.floor(tonumber(np.currActNum)or 0)
local cQ=(step.link=="all")and"*"or(level..":"..area..":"..dc)if(aK[cQ]or 0)>0 then return false end
aK[cQ]=aT
local who=network_global_index_from_local(aI)
OF.util.tell_all({ofp=G.PACKET_LINK,lvl=level,ar=area,act=dc,w=who})a_(level,area,who,dc)return true
end
local function bC()if G.level("linked")<=0 then return false end
if R>0 then return false end
R=aT
if OF.util.is_host()then return a1(0)end
return OF.util.send_to_host({ofp=G.PACKET_DIED})==true
end
G.link_here=a_
G.link_from=a1
local function b9()R=0
end
local aq=0
local ay=0
local X=0
local az=0
local function bV()aq=0
ay=0
X=0
az=0
end
function G.death_step(m,step)if step==nil then return false end
if step.within~=nil and az>step.within then
ay=0
X=0
end
az=0
if step.rises~=nil then
local dd=(step.hurt or 0)+step.rises*ay
ay=ay+1
aq=math.min(a5,dd)return true
end
if step.hurt~=nil then
aq=math.min(a5,step.hurt)return true
end
if step.streak~=nil then
X=X+1
if X<step.streak then return false end
X=0
return aS(m,"death",step)end
return aS(m,"death",step)end
function G.owe_a_wound(m)az=az+1
if aq<=0 then return end
if(tonumber(m.health)or 0)<0x100 then return end
if(tonumber(m.hurtCounter)or 0)~=0 then return end
local du=aq
aq=0
bP(m,du)end
hook_event(HOOK_ON_DEATH,function(m)if m==nil or m.playerIndex~=0 then return end
b8()if not OF.groups.free_here()then return end
if not OF.util.can_play(0)then return end
bC()
local at=G.level("death")if at<=0 then return end
G.death_step(m,(G.BY_KEY.death.levels or{})[at])end)G.PERMA_KEY="ofPermadead"
function G.perma_stop()for n,step in ipairs((G.BY_KEY.death or{}).levels or{})do
if step.permadeath then return n end
end
return nil
end
function G.is_permadead(cr)
local row=gPlayerSyncTable[cr or 0]return row~=nil and row.ofPermadead==true
end
function G.fall_for_good()if G.is_permadead(0)then return true end
OF.util.publish_row(0,"ofPermadead",true)
OF.notify.show("Out until you leave - you watch from here","crit",6)return true
end
local function bD()
OF.util.publish_row(0,"ofPermadead",false)if OF.util.asks(OF.spectate,"stop")and OF.spectate.is_active()then
OF.spectate.stop()end
OF.notify.show("Permadeath is off - you are back in","info",4)end
local function cs()if not OF.util.asks(OF.spectate,"is_active")then return false end
if OF.spectate.is_active()then return true end
local list=OF.spectate.watchable()if list==nil or#list==0 then return false end
local ok=OF.spectate.start(list[1])if ok and OF.util.asks(OF.spectate,"set_auto")then OF.spectate.set_auto(true)end
return ok==true
end
function G.perma_update()
local de=G.perma_stop()if de==nil then return end
if G.is_permadead(0)and OF.groups.plays(0)then
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()end
return
end
if not OF.groups.free_here()then return end
if not G.is_permadead(0)then return end
if G.level("death")~=de then
bD()return
end
cs()end
function G.perma_hold_pad(m)if m==nil or m.playerIndex~=0 then return end
if not G.is_permadead(0)then return end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return end
if not OF.groups.free_here()then return end
if OF.util.asks(OF.mapvote,"reads_pad")and OF.mapvote.reads_pad()then return end
local pad=m.controller
if pad==nil then return end
local keep=OF.util.asks(OF.input,"only_start")pad.buttonDown=keep and OF.input.only_start(pad.buttonDown)or 0
pad.buttonPressed=keep and OF.input.only_start(pad.buttonPressed)or 0
pad.stickX,pad.stickY,pad.stickMag=0,0,0
pad.rawStickX,pad.rawStickY=0,0
end
hook_event(HOOK_UPDATE,function()G.perma_update()end)hook_event(HOOK_BEFORE_MARIO_UPDATE,G.perma_hold_pad,OF.LOCAL_MARIO)
local function cC(m)if m==nil or m.playerIndex~=0 then return end
cB()b7(m)if not OF.groups.free_here()then
G.stand_down()bV()end
if not G.allowed(m)then
ab()P=nil
aH=m.action
ad()N=0
ap=m.hurtCounter
aP()aO()return true
end
c4(m)c1(m)dl(m)c3(m)cJ(m)dt(m)G.owe_a_wound(m)cK(m)ap=tonumber(m.hurtCounter)or 0
ak=ap
end
hook_event(HOOK_MARIO_UPDATE,cC,{group="FREE",seat=OF.LOCAL_MARIO})hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil then return end
if data.ofp==G.PACKET_INTRO then
if not OF.util.from_host(data)then return end
a4()return
end
if data.ofp==G.PACKET_LINK then
if not OF.util.from_host(data)then return end
a_(data.lvl,data.ar,data.w,data.act)return
end
if data.ofp==G.PACKET_MINE then
if not OF.util.from_host(data)then return end
if data.what=="clearmine"then
local had=G.mine_any()G.clear_mine()if had and OF.util.asks(OF.notify,"show")then
OF.notify.show("The host cleared your own harsh settings","info",4)end
end
return
end
if data.ofp==G.PACKET_DIED then
local bk=OF.util.asked_by(data)if bk==nil then return end
G.claim_death(bk)return
end
end,{group="FREE"})G.DIED_WAIT=45
G.diedClaims={}
function G.claim_death(bl)if type(bl)~="number"then return false end
G.diedClaims[bl]=0
return G.serve_death_claims()end
local function ct(m)if m==nil then return false end
if type(m.health)=="number"and m.health<0x100 then return true end
if ACT_BUBBLED~=nil and m.action==ACT_BUBBLED then return true end
return OF.util.asks(OF.replay,"dying")and OF.replay.dying(m)==true
end
function G.serve_death_claims()
local cD=false
for li,cE in pairs(G.diedClaims)do
local dC=gNetworkPlayers[li]if dC==nil or not dC.connected or cE>G.DIED_WAIT then
G.diedClaims[li]=nil
elseif ct(gMarioStates[li])then
G.diedClaims[li]=nil
a1(li)cD=true
else
G.diedClaims[li]=cE+1
end
end
return cD
end
hook_event(HOOK_UPDATE,function()if next(G.diedClaims)~=nil then G.serve_death_claims()end
end,{group="FREE"})hook_event(HOOK_UPDATE,function()b6()end,{group="FREE"})hook_event(HOOK_ON_LEVEL_INIT,function()ab()P=nil
aH=nil
ad()N=0
ap=nil
ak=nil
aQ=nil
aP()b9()end,{group="FREE"})
function G.two_box_row(panel,entry)
local key=entry.key
local aR=G.dial_steps(entry)
local T,df=G.panel_at(key)
local room=T>0
local level,dn=G.in_force(key)
local dg=level>0
local r,g,b=255,255,255
if dg then r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b end
local title=OF.lang.t(entry.name)
local cR=G.press_steps(entry)
local cF=(T>=cR)and 0 or(T+1)
local bW=G.in_the_way(key,cF)
local a8=OF.lang.t(entry.blurb)if bW~=nil then
a8=OF.lang.fill("@ is on - the next stop would be a death loop",
OF.lang.t(bW.name))end
if G.suspended(key)then
a8=OF.lang.t("put away until the round ends - your setting is kept")end
local a9=dg and G.stop_name_at(key,level)or nil
if a9~=nil then a9=OF.lang.t(a9)end
if a9==nil and dg then a9=OF.lang.t("on")end
if not G.can_be_mine(key)then
local one=panel.with_help(panel.gated_row("rules",panel.tick(room,title),r,g,b,
function()OF.util.report(G.cycle(key))end),
OF.lang.t(G.LOBBY_ONLY[key]))one=panel.with_right(one,a9 or"")if aR>1 then
one=panel.with_slider(one,math.min(T,aR),aR,
function(wanted)OF.util.report(G.set(key,wanted))end)end
if df then one=panel.pending_row(one,T)end
return one
end
local mine=G.mine_state(key)
local built=panel.with_help(panel.two_box({lobbyOn=room,mineBox=panel.mine_shown(mine,room),name=title,lobbyNeed="rules",mineNeed="harsh_self",r=r,g=g,b=b,onLobby=function()OF.util.report(G.cycle(key))end,onMine=function()
local want=panel.next_mine_level(mine,G.mine_level(key),aR,T)if want==nil then
OF.util.report(G.set_mine(key,nil))return
end
OF.util.report(G.set_mine_level(key,want))end,}),a8)
local ba=(entry.levels or{})[T+1]if T<cR and ba~=nil and ba.wipes==true then
built.r,built.g,built.b=200,120,120
built.help=OF.lang.t(ba.press)built=panel.with_confirm(built,"harsh"..key)end
local bX=panel.two_box_level(a9,dn)if mine==false then
bX=panel.two_box_level(OF.lang.t("off"),true)end
local ch=nil
if aR>1 then
local aW=room and G.stop_name_at(key,T)or nil
if aW~=nil then aW=OF.lang.t(aW)end
local aA=nil
if mine==false then aA=OF.lang.t("off")elseif mine==true then
aA=G.stop_name_at(key,G.mine_level(key))if aA~=nil then aA=OF.lang.t(aA)end
end
bX,ch=panel.two_box_column(aW,aA,mine~=nil)end
built=panel.with_right(built,bX or"")built.rightMine=ch
if aR>1 then
local bY=nil
if mine==false then bY=0
elseif mine==true then bY=math.min(G.mine_level(key),aR)end
local function ci(bn)if bn==nil then return OF.lang.t("follow lobby")end
if bn<=0 then return OF.lang.t("off")end
local dh=G.stop_name_at(key,bn)return dh~=nil and OF.lang.t(dh)or tostring(bn)end
built=panel.two_slider(built,{steps=aR,room=math.min(T,aR),mine=bY,mayRoom=panel.may("rules"),mayMine=panel.may("harsh_self"),setRoom=function(wanted)OF.util.report(G.set(key,wanted))end,setMine=function(wanted)OF.util.report(G.set_mine_level(key,wanted))end,clearMine=function()OF.util.report(G.set_mine(key,nil))end,roomNext=ci(cF),mineNext=ci(panel.next_mine_level(mine,G.mine_level(key),aR,T)),})end
if df then built=panel.pending_row(built,T)end
return built
end
function G.build_page(panel)
local rows={}table.insert(rows,panel.with_help(panel.label_row(OF.lang.fill("On: @",G.label())),
OF.lang.t("every harsh setting the lobby is playing under right now")))table.insert(rows,panel.with_help(panel.label_row(
OF.lang.t("A ticks the lobby's box, Z ticks yours.")),
OF.lang.t("what you set for yourself beats what the lobby set")))table.insert(rows,panel.label_row(
OF.lang.fill("This session: @",G.tally_line())))if not OF.groups.free_here()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has the lobby - these are waiting for it to end.")))end
table.insert(rows,panel.with_help(panel.gated_row("rules",
OF.lang.t("Reset this page"),255,140,90,function()if OF.util.asks(OF.cheats,"reset_keys")then OF.cheats.reset_keys(OF.cheats.drawn_keys("harsh"))end
OF.util.report(G.clear())end),
OF.lang.t("the lobby's half of the page back to nothing, in one press")))if OF.util.asks(OF.cheats,"home_rows")then
local cG=OF.cheats.home_rows(panel,"harsh")if#cG>0 then
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Easier")),
OF.lang.t("what no longer ends your run or gets to you - A for the lobby, Z for you")))for _,r in ipairs(cG)do table.insert(rows,r)end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Harder")),
OF.lang.t("what a mistake costs, and the level fighting back")))end
end
for _,entry in ipairs(G.LIST)do
if entry.key=="death"then
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("When somebody dies")),
OF.lang.t("what a death costs you, who else it takes, and what it leaves behind")))end
table.insert(rows,G.two_box_row(panel,entry))if entry.key=="coins"and OF.util.asks(OF.modifiers,"two_box_row")and OF.modifiers.BY_KEY~=nil and OF.modifiers.BY_KEY.coinhit~=nil then
table.insert(rows,OF.modifiers.two_box_row(panel,OF.modifiers.BY_KEY.coinhit))end
end
for _,r in ipairs(OF.util.asks(OF.corpse,"build_rows")and OF.corpse.build_rows(panel)or{})do
table.insert(rows,r)end
for _,r in ipairs(OF.util.asks(OF.modifiers,"build_rows")and OF.modifiers.build_rows(panel,"harsh")or{})do
table.insert(rows,r)end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.harsh~=nil then return end
panel.PAGES.harsh={title="Difficulty",tab="room",up="room",build=function()return G.build_page(panel)end,}end,{group="FREE"})
function G.report()
local on={}for _,entry in ipairs(G.LIST)do
local at=G.lobby_at(entry.key)if at>0 then
table.insert(on,entry.key..":"..at)end
end
return table.concat(on," ")end
