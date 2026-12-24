OF=OF or{}
OF.playlist=OF.playlist or{}
local G=OF.playlist
local aD=3
local aO=30
local ah={}
local O=nil
local N=nil
local ae=nil
local av=nil
local X={}G.ALWAYS_KEY="ofAlwaysOn"G.PICKS={"vote","turn","random","kinds"}G.PICK_NAMES={vote="the lobby votes",turn="in turn",random="at random",kinds="kinds in turn",}G.POOLS={"all","lined"}G.POOL_NAMES={all="every mode",lined="the ones lined up",}G.FLOORS={2,3,4,6,8}G.RETRY_SECONDS=5
local P=nil
local R=0
local function J()
local out={on=false,pick="vote",pool="all",floor=2,waiting=false}
local text=gGlobalSyncTable[G.ALWAYS_KEY]if type(text)=="string"then
local on,pick,a7,floor,a3=string.match(text,"^(%d) (%a+) (%a+) (%d+) (%d)$")if on~=nil then
out.on=on=="1"if G.PICK_NAMES[pick]~=nil then out.pick=pick end
if G.POOL_NAMES[a7]~=nil then out.pool=a7 end
out.waiting=a3=="1"
local n=tonumber(floor)for _,a8 in ipairs(G.FLOORS)do
if a8==n then out.floor=a8 end
end
end
end
return out
end
local function T(t)
OF.util.publish(G.ALWAYS_KEY,string.format("%s %s %s %.0f %s",t.on and"1"or"0",t.pick,t.pool,t.floor,t.waiting and"1"or"0"))end
function G.always()return J()end
function G.always_on()return J().on
end
function G.feeding()return G.is_on()or J().on
end
local function ai()
local t=J()if t.on then return t.pick end
return"vote"end
function G.is_on()return gGlobalSyncTable.ofPlaylist==true
end
function G.offered()return N
end
function G.nominated()return O
end
function G.decided()return ae
end
function G.holding()return N~=nil
end
function G.question()if N==nil then return"What should the lobby play next?"end
local text=OF.util.asks(OF.vote,"pack_poll")and OF.vote.pack_poll("What plays next?",N.names)or nil
return text or"What plays next?"end
function G.make_offer(pair,a4)
local made={keys={},names={},armedIn=a4}for at=1,math.min(#pair,aD)do
made.keys[at],made.names[at]=pair[at].key,pair[at].name
end
made.yes,made.yesName=made.keys[1],made.names[1]made.no,made.noName=made.keys[2],made.names[2]return made
end
local function aa(key)for place,played in ipairs(ah)do
if played==key then return place end
end
return#ah+1
end
G.staleness=aa
local function bk(aE)
local total=0
for _,mode in ipairs(aE)do total=total+aa(mode.key)end
if total<=0 then return table.remove(aE,1)end
local point=OF.rng.int("playlist",total)for index,mode in ipairs(aE)do
point=point-aa(mode.key)if point<=0 then return table.remove(aE,index)end
end
return table.remove(aE)end
local function ad()if OF.gamemodes.is_running()then
local key=gGlobalSyncTable.ofGmKey
if key~=nil and key~=""then return key end
end
return ah[1]end
function G.in_pool(key)
local t=J()if not t.on or t.pool~="lined"then return true end
if P==nil then return true end
for _,entry in ipairs(P)do
if entry.mode==key then return true end
end
return false
end
function G.playable()
local aP={}
local aQ=ad()
local again=nil
for _,mode in ipairs(OF.gamemodes.LIST)do
if G.in_pool(mode.key)and OF.gamemodes.can_start_here(mode)then
if mode.key~=aQ then
table.insert(aP,mode)else
again=mode
end
end
end
if#aP==0 and again~=nil and J().on then
table.insert(aP,again)end
return aP
end
function G.candidates()
local aR=G.playable()
local am={}
local aS=nil
if O~=nil then
for index,mode in ipairs(aR)do
if mode.key==O then
aS=table.remove(aR,index)break
end
end
end
if aS~=nil then table.insert(am,aS)end
while#am<aD and#aR>0 do
table.insert(am,bk(aR))end
if aS==nil then
table.sort(am,function(a,b)return aa(a.key)>aa(b.key)end)end
return am
end
local function aT(key)if key~=nil and O==key then
O=nil
return true
end
return false
end
local function aF(key)if key==nil or key==""then return false end
if ah[1]==key then return false end
table.insert(ah,1,key)while#ah>aO do table.remove(ah)end
return true
end
local function az(mode)
local entry={mode=mode.key}
local t=J()if not t.on then return entry end
if t.pool=="lined"and P~=nil then
for _,aC in ipairs(P)do
if aC.mode==mode.key then
entry.arena,entry.place,entry.mods=aC.arena,aC.place,aC.mods
break
end
end
end
return G.with_map(entry)end
function G.with_map(entry)if entry.arena~=nil or entry.place~=nil then return entry end
if OF.util.asks(OF.mapvote,"wanted")and OF.mapvote.wanted(entry.mode)then
return entry
end
if OF.util.asks(OF.gamemodes,"next_place")then
entry.arena=OF.gamemodes.next_place(entry.mode)end
if entry.arena==nil and OF.util.asks(OF.gamemodes,"next_level")then
local level=OF.gamemodes.next_level(entry.mode)if level~=nil then
entry.place={level=level.level,area=level.area or 1,act=level.act or 1,name=level.name or"somewhere"}end
end
return entry
end
G.entry_for=az
local function take(mode,ao)if mode==nil then return false end
local entry=az(mode)if type(ao)=="table"and(ao.arena~=nil or ao.place~=nil)then
entry.arena,entry.place,entry.mods=ao.arena,ao.place,ao.mods
end
local aG
if entry.arena==nil and entry.place==nil and entry.mods==nil then
aG=OF.rounds.queue_one(mode.key)else
aG=OF.rounds.queue_entry(entry)end
if not aG then return false end
aF(mode.key)aT(mode.key)
OF.groups.toast("VOTE","Next up: @","good",5,mode.name)return true
end
local function a0()
local current=OF.vote.current()return current~=nil and current.kind=="playlist"end
local function ax(reason)if N==nil and ae==nil then return false end
N=nil
ae=nil
X={}if a0()then
local ok,why=OF.vote.cancel()if not ok then
OF.chatlog.add_system("playlist vote left open: "..tostring(why))end
end
if reason~=nil and reason~=""then
OF.groups.toast("VOTE","@","warn",5,reason)end
return true
end
local function U()if OF.rounds.count()>0 then return true end
if OF.rounds.repeating or OF.rounds.is_lent()then return true end
return false
end
function G.round_ended(aU)if not OF.util.is_host()then return false end
aF(aU)
local won=ae
ae=nil
if not G.feeding()then return false end
if U()then return false end
if won~=nil then
local mode=OF.gamemodes.BY_KEY[won]if mode~=nil and OF.gamemodes.can_start_here(mode)then
return take(mode)end
OF.chatlog.add_system("the lobby's pick cannot start here: "..tostring(won))end
return G.supply()end
local function aH()
local list={}
local t=J()if t.pool=="lined"and P~=nil then
for _,entry in ipairs(P)do
local mode=OF.gamemodes.BY_KEY[entry.mode]if mode~=nil then list[#list+1]={mode=mode,entry=entry}end
end
else
for _,mode in ipairs(OF.gamemodes.LIST)do
list[#list+1]={mode=mode}end
end
local n=#list
if n==0 then return nil end
local aV=ad()
local again=nil
for offset=1,n do
local at=(R+offset-1)%n+1
local aW=list[at]if OF.gamemodes.can_start_here(aW.mode)then
if aW.mode.key~=aV then
R=at
return aW.mode,aW.entry
end
if again==nil then again=at end
end
end
if again==nil then return nil end
R=again
return list[again].mode,list[again].entry
end
function G.supply()if not OF.util.is_host()then return false end
if not G.feeding()then return false end
if U()then return false end
if N~=nil then return false end
local pick=ai()if pick=="turn"then
local mode,bf=aH()if mode==nil then return false end
return take(mode,bf)end
local pair=G.candidates()if#pair==0 then return false end
if pick=="random"then
local a1=G.playable()if#a1==0 then return false end
return take(a1[OF.rng.int("playlist",#a1)])end
if pick=="kinds"then
local aI=G.playable()if OF.util.asks(OF.tournament,"kind_turn")then
aI=OF.tournament.kind_turn(aI,ad())end
if#aI==0 then return false end
return take(aI[OF.rng.int("playlist",#aI)])end
if#pair==0 then return false end
if#pair<2 then return take(pair[1])end
N=G.make_offer(pair)X={}
local ok,why=OF.vote.start("playlist")if not ok then
local first=pair[1]N=nil
OF.chatlog.add_system("no playlist vote: "..tostring(why))return take(first)end
aT(N.yes)return true
end
function G.choose(counts)if not OF.util.is_host()then return false end
if N==nil then return false end
if type(counts)~="table"then counts=X end
local best,ay=0,{}for at=1,#N.keys do
local n=tonumber(counts[at])or 0
if n>best then best,ay=n,{at}elseif n==best and n>0 then ay[#ay+1]=at end
end
local key=N.keys[1]if best>0 then
local aw=ay[1]for _,at in ipairs(ay)do
if aa(N.keys[at])>aa(N.keys[aw])then aw=at end
end
key=N.keys[aw]if#ay>1 then
OF.groups.toast("VOTE","A tie - @ plays, it has waited longest","info",5,
OF.lang.t(N.names[aw]))end
else
OF.groups.toast("VOTE","Nobody answered - @ plays, it has waited longest","info",5,
OF.lang.t(N.names[1]))end
if OF.vote~=nil then OF.vote.closing=nil end
N=nil
X={}if OF.gamemodes.state()~=OF.gamemodes.OFF then
ae=key
return true
end
return take(OF.gamemodes.BY_KEY[key])end
function G.nominate(key,aA)if not OF.util.is_host()then return false,"Only the host can do that."end
if not G.feeding()or ai()~="vote"then
return false,"The lobby is not picking what plays next."end
local mode=OF.gamemodes.BY_KEY[key]if mode==nil then return false,"No such game mode."end
local bl,why=OF.gamemodes.can_start_here(mode)if not bl then return false,why end
if not G.in_pool(key)then return false,"That mode is not in the lobby's line-up."end
if O==key then
return false,"That one is already on the next ballot."end
O=key
local np=aA~=nil and gNetworkPlayers[aA]or nil
OF.groups.toast("VOTE","@ put @ on the next ballot","info",5,np~=nil and OF.util.plain(np.name)or"Somebody",mode.name)return true
end
function G.set(on,aj)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
return OF.net.host_does("playlist",on and 1 or 0)end
if OF.util.asks(OF.rounds,"adopt_ends")then
if on then
OF.rounds.adopt_ends("vote")if J().on then G.put_always(false,true)end
elseif OF.rounds.ends=="vote"then
OF.rounds.adopt_ends("stop")end
end
OF.util.publish("ofPlaylist",on==true)if not on then
if not J().on then ax(nil)end
O=nil
end
OF.groups.toast("VOTE","The lobby picks what plays next: @","info",4,on and"yes"or"no")if aj~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aj,on
and OF.lang.t("let the lobby pick what plays next")or OF.lang.t("stopped the lobby picking what plays next"))end
OF.actionlog.by_hand(OF.util.presser(aj),on
and OF.lang.t("let the lobby pick what plays next")or OF.lang.t("stopped the lobby picking what plays next"))return true
end
function G.put(on)if not OF.util.is_host()then return false end
on=on==true
if not on then O=nil end
local aB=false
if not on and J().on then
G.put_always(false)aB=true
end
if G.is_on()==on then return aB end
if OF.util.asks(OF.rounds,"adopt_ends")then
if on then OF.rounds.adopt_ends("vote")elseif OF.rounds.ends=="vote"then OF.rounds.adopt_ends("stop")end
end
OF.util.publish("ofPlaylist",on)if not on then ax(nil)end
return true
end
function G.put_picks(on)if not OF.util.is_host()then return false end
on=on==true
if G.is_on()==on then return false end
OF.util.publish("ofPlaylist",on)if not on then
O=nil
if not J().on then ax(nil)end
end
return true
end
function G.restore_options(pick,a9,floor)if not OF.util.is_host()then return false end
local t=J()if G.PICK_NAMES[pick]~=nil then t.pick=pick end
if G.POOL_NAMES[a9]~=nil then t.pool=a9 end
for _,ba in ipairs(G.FLOORS)do
if ba==floor then t.floor=ba end
end
T(t)return true
end
function G.put_always(on,aX)if not OF.util.is_host()then return false end
local t=J()if t.on==(on==true)then return false end
if on==true then return G.set_always(true)end
t.on,t.waiting=false,false
T(t)P=nil
if OF.util.asks(OF.rounds,"save")then OF.rounds.save()end
if not G.is_on()then ax(nil)end
if aX then return true end
if OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()then
local a5,why=OF.rounds.stop(true)if not a5 then
OF.chatlog.add_system("the queue stayed on after the clock: "..tostring(why))end
end
return true
end
local function ak()
local bb={}
local list=OF.rounds.queue or{}if#list==0 and OF.util.asks(OF.rounds,"started_with")then
list=OF.rounds.started_with()end
for _,entry in ipairs(list)do
if entry.mode~=OF.rounds.SURPRISE
and OF.gamemodes.BY_KEY[entry.mode]~=nil then
bb[#bb+1]={mode=entry.mode,arena=entry.arena,place=entry.place,mods=entry.mods}end
end
return bb
end
function G.set_always(on,ab)on=on==true
local gate=on and"speedrun"or"end_round"if not OF.perms.can(gate)then
return false,"Your rank cannot do that.",gate
end
if not OF.util.is_host()then
return OF.net.host_does(on and"alwayson"or"alwaysoff")end
local t=J()if t.on==on then
return false,on and"The lobby is already running around the clock."or"The lobby is not running around the clock."end
if not on then
G.put_always(false)
OF.groups.toast("VOTE","The lobby stops running around the clock","warn",5)if ab~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(ab,
OF.lang.t("stopped the lobby running around the clock"))end
OF.actionlog.by_hand(OF.util.presser(ab),
OF.lang.t("stopped the lobby running around the clock"))return true
end
if t.pool=="lined"then
local bi=ak()if#bi==0 then
return false,"Line some modes up first, or pick every mode."end
P=bi
else
P=nil
end
R=0
t.on,t.waiting=true,false
T(t)if OF.util.asks(OF.rounds,"adopt_ends")then OF.rounds.adopt_ends("clock")end
G.put_picks(false)if OF.util.asks(OF.rounds,"run_always")then OF.rounds.run_always()end
if OF.util.asks(OF.rounds,"save")then OF.rounds.save()end
OF.groups.toast("VOTE","The lobby runs around the clock now: @","good",6,
OF.lang.t(G.PICK_NAMES[t.pick]))if ab~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(ab,
OF.lang.t("set the lobby running around the clock"))end
OF.actionlog.by_hand(OF.util.presser(ab),
OF.lang.t("set the lobby running around the clock"))return true
end
function G.set_always_option(which,value)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local list=which=="pick"and G.PICKS
or which=="pool"and G.POOLS
or which=="floor"and G.FLOORS or nil
if list==nil then return false,"No such setting."end
local at=nil
for index,bn in ipairs(list)do
if bn==value then at=index end
end
if at==nil then return false,"No such setting."end
if not OF.util.is_host()then
local code=which=="pick"and 1 or which=="pool"and 2 or 3
return OF.net.host_does("alwaysset",code,at)end
local t=J()if which=="pool"and value=="lined"and t.on then
local bj=ak()if#bj==0 then
return false,"Line some modes up first, or pick every mode."end
P=bj
R=0
elseif which=="pool"then
P=nil
R=0
end
t[which]=value
T(t)if OF.util.asks(OF.rounds,"save")then OF.rounds.save()end
return true
end
function G.cycle_always(which)
local t=J()
local list=which=="pick"and G.PICKS
or which=="pool"and G.POOLS or G.FLOORS
local at=1
for index,bo in ipairs(list)do
if bo==t[which]then at=index end
end
return G.set_always_option(which,list[at%#list+1])end
function G.set_always_waiting(aM)if not OF.util.is_host()then return false end
local t=J()if not t.on or t.waiting==(aM==true)then return false end
t.waiting=aM==true
T(t)return true
end
local al=false
local function bd()if not OF.util.asks(OF.vote,"current")then return end
local aY=a0()if aY and not al and OF.util.asks(OF.music,"fanfare")then
OF.music.fanfare("asked")end
al=aY
end
local function ap()return math.max(5,(OF.vote.SECONDS or 25)-10)end
local function aZ()if N~=nil or ae~=nil then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local key=gGlobalSyncTable.ofGmKey
if key==nil or key==""then return end
if av==key then return end
if not G.feeding()or ai()~="vote"then return end
if gGlobalSyncTable.ofQueueOn~=true then return end
if U()then return end
local left=OF.gamemodes.time_left()if left==nil or left>ap()then return end
av=key
local pair=G.candidates()if#pair<2 then return end
N=G.make_offer(pair,key)X={}
local ok,why=OF.vote.start("playlist")if not ok then
N=nil
OF.chatlog.add_system("no early playlist vote: "..tostring(why))return
end
aT(N.yes)end
local function aK()if not OF.util.is_host()then return end
if OF.gamemodes.state()==OF.gamemodes.OFF then av=nil end
if N==nil then
if ae~=nil and(gGlobalSyncTable.ofQueueOn~=true
or not G.feeding())then
ax("The playlist stood down - somebody took the lobby back.")return
end
aZ()return
end
local a6=OF.gamemodes.state()~=OF.gamemodes.OFF
and gGlobalSyncTable.ofGmKey~=N.armedIn
if a6
or gGlobalSyncTable.ofQueueOn~=true
or not G.feeding()then
ax("The playlist stood down - somebody took the lobby back.")return
end
if not a0()then
X={}G.choose({})return
end
if OF.vote.is_poll()then X=OF.vote.poll_tally()end
end
local ag=false
local function aq()if ag then return end
if not OF.util.asks(OF.net,"register_action")then return end
ag=true
OF.net.register_action("alwayson","speedrun",function(bg)return G.set_always(true,bg)end)
OF.net.register_action("alwaysoff","end_round",function(bh)return G.set_always(false,bh)end)
OF.net.register_action("alwaysset","speedrun",function(_,code,at)
local which=code==1 and"pick"or code==2 and"pool"or"floor"
local list=code==1 and G.PICKS
or code==2 and G.POOLS or G.FLOORS
local value=list[tonumber(at)or 0]if value==nil then return false,"No such setting."end
return G.set_always_option(which,value)end)
OF.net.register_action("nominate","vote",function(a_,_,_,key)if not OF.util.is_host()then return false,"Only the host."end
return G.nominate(key,a_)end)end
hook_event(HOOK_UPDATE,function()aq()bd()aK()end)
local function aL(text)text=OF.util.plain(tostring(text or""))text=string.gsub(text,"^%s+","")text=string.gsub(text,"%s+$","")if text==""then return nil end
if type(OF.gamemodes.LIST)~="table"then return nil end
local aN=string.lower(text)for _,mode in ipairs(OF.gamemodes.LIST)do
if string.lower(mode.key or"")==aN then return mode end
end
for _,mode in ipairs(OF.gamemodes.LIST)do
if string.lower(mode.name or"")==aN then return mode end
end
if OF.util.asks(OF.rounds,"mode_named")then
return OF.rounds.mode_named(text)end
return nil
end
hook_chat_command("nominate","<mode> - put a mode on the lobby's next ballot",
function(a2)a2=a2 or""if a2==""then
if not G.feeding()or ai()~="vote"then
OF.util.chat(OF.lang.t("The lobby is not picking what plays next."))return true
end
if not OF.util.is_host()then
OF.util.chat(OF.lang.t("Name a mode to put it on the next ballot. Try /nominate Sumo."))return true
end
local aJ=O~=nil and OF.gamemodes.BY_KEY[O]or nil
if aJ~=nil then
OF.util.chat(OF.lang.fill("@ is on the next ballot.",
OF.lang.t(aJ.name)))else
OF.util.chat(OF.lang.t("Nothing is nominated. Try /nominate Sumo."))end
return true
end
local mode=aL(a2)if mode==nil then
OF.util.chat(OF.lang.t("No game mode by that name. Try its name off the mode list."))return true
end
OF.util.report(OF.net.host_does("nominate",nil,nil,mode.key))return true
end)
function G.ready()return true
end
