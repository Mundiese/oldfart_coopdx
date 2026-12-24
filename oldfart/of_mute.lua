OF=OF or{}
OF.mute=OF.mute or{}
local G=OF.mute
G.PACKET_ASK="muteask"
local J="mute_"
local O=0
function G.quiet_steps()return{
OF.TIER.NORMAL,
OF.TIER.CREW,
OF.TIER.MOD,}end
function G.quiet_tier()return OF.perms.required("chat")end
function G.quiet_on()return G.quiet_tier()>OF.TIER.NORMAL
end
function G.may_talk(ax)if ax==nil then return true end
return OF.perms.tier(ax)>=OF.perms.required("chat")end
function G.quiet_name(tier)if tier==nil then tier=G.quiet_tier()end
if tier<=OF.TIER.NORMAL then return"off"end
return OF.perms.tier_name(tier)end
function G.quiet_step(tier)tier=tier or G.quiet_tier()
local steps=G.quiet_steps()for i,value in ipairs(steps)do
if value==tier then return steps[(i%#steps)+1]end
end
return OF.TIER.NORMAL
end
function G.quiet_too_high(tier,ay)if type(tier)~="number"or tier<=OF.TIER.CREW then return false end
if ay==nil then return false end
local bo=OF.perms.tier(ay)or OF.TIER.NORMAL
return bo<OF.TIER.COHOST
end
G.QUIET_CAP_WHY="A moderator can quiet the lobby down to Crew - above it is the host's."
local function av(tier,R)if G.quiet_too_high(tier,R)then return false,G.QUIET_CAP_WHY end
local was=G.quiet_tier()
local ok,why=OF.perms.set_required("chat",tier)if not ok then return false,why or"The lobby's ladder would not take it."end
if tier==was then return true end
local asked=OF.util.asked_in_chat()if tier<=OF.TIER.NORMAL then
if asked then
OF.util.chat(OF.lang.t("Chat is open to everybody again."))end
OF.notify.send_all("Chat is open again","good",5)if R~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(R,OF.lang.t("quiet mode off"))end
OF.chatlog.add_system("quiet mode off",OF.util.presser(R))else
if asked then
OF.util.chat(OF.lang.fill("Quiet mode: only @ and above can talk.",
OF.perms.tier_name(tier)),"warn")end
OF.notify.send_all("Quiet mode - only @ and above can talk","warn",6,
OF.perms.tier_name(tier))if R~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(R,
OF.lang.fill("quiet mode: @",OF.perms.tier_name(tier)))end
OF.chatlog.add_system("quiet mode on ("..OF.perms.tier_name(tier)..")",
OF.util.presser(R))end
return true
end
function G.set_quiet(tier,aV)tier=tonumber(tier)if tier==nil then return false,"That is not a rank."end
local bf=false
for _,value in ipairs(G.quiet_steps())do
if value==tier then bf=true end
end
if not bf then
return false,"Quiet mode goes off, crew or mod."end
if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
if not OF.util.is_host()then
if G.quiet_too_high(tier,0)then return false,G.QUIET_CAP_WHY end
return OF.net.host_does("quiet",tier)end
return av(tier,aV)end
local az=false
function G.ready()if az then return end
if not OF.util.asks(OF.net,"register_action")then return end
az=true
OF.net.register_action("quiet","mute",function(a2,tier)if not OF.util.is_host()then return false,"Only the host."end
local wanted=tonumber(tier)for _,value in ipairs(G.quiet_steps())do
if value==wanted then return av(wanted,a2)end
end
return false,"Quiet mode goes off, crew or mod."end)end
function G.is_muted(aW)
local s=gPlayerSyncTable[aW]if s==nil then return false end
return s.ofMuted==true
end
function G.stored_mute(aL)if aL==nil then return false end
return OF.store.exists(OF.util.storage_key(J,aL))end
local P={}
local ab={}
function G.round_holds(aM)if aM==nil then return false end
return P[aM]==true
end
function G.round_silence(ad)if not OF.util.is_host()then return false end
local bs=gNetworkPlayers[ad]if bs==nil or not bs.connected then return false end
if OF.util.is_host_player(ad)then return false end
local id=OF.util.player_id(ad)if id==nil then return false end
if P[id]then return false end
if G.stored_mute(id)then return false end
P[id]=true
gPlayerSyncTable[ad].ofMuted=true
return true
end
function G.round_release()if not OF.util.is_host()then
P={}return 0
end
local aX=0
for id in pairs(P)do
local bt=G.here(id)P[id]=nil
aX=aX+1
if bt~=nil and not G.stored_mute(id)then
gPlayerSyncTable[bt].ofMuted=false
end
end
P={}return aX
end
local a3="2|"G.SOURCES={{key="hand",text="a moderator"},{key="warnings",text="the warning ladder"},{key="sentence",text="part of a sentence"},}
function G.source_text(key)for _,entry in ipairs(G.SOURCES)do
if entry.key==key then return entry.text end
end
return G.SOURCES[1].text
end
function G.source_key(key)for _,entry in ipairs(G.SOURCES)do
if entry.key==key then return key end
end
return"hand"end
function G.reason_text(key)if OF.util.asks(OF.jail,"reason_text")then return OF.jail.reason_text(key)end
return"No reason given"end
function G.reason_key(key)if OF.util.asks(OF.jail,"reason_key")then return OF.jail.reason_key(key)end
return"none"end
local function U()if OF.util.asks(OF.jail,"now")then return OF.jail.now()end
return 0
end
local function a4(kind,name,detail)if not OF.util.asks(OF.trouble,"open_case")then return nil end
return OF.trouble.open_case(kind,name,detail)end
local function aQ(code)if not OF.util.asks(OF.trouble,"case_suffix")then return""end
return OF.trouble.case_suffix(code)end
local function ak(value)value=tostring(value or"")
local at,ends,why,a5,name=string.match(value,"^2|(%-?%d+)|(%-?%d+)|([%w_]*)|([%w_]*)|(.*)$")if at~=nil then
return{at=tonumber(at)or 0,ends=tonumber(ends)or 0,reason=why~=""and why or"none",source=a5~=""and a5 or"hand",name=OF.util.storage_text_read(name),}end
at,why,a5,name=string.match(value,"^1|(%-?%d+)|([%w_]*)|([%w_]*)|(.*)$")if at~=nil then
return{at=tonumber(at)or 0,ends=0,reason=why~=""and why or"none",source=a5~=""and a5 or"hand",name=OF.util.storage_text_read(name),}end
return{at=0,ends=0,reason="none",source="hand",name=OF.util.storage_text_read(value)}end
function G.tidy_entries()
local list={}if not OF.util.is_host()then return list end
for key,value in pairs(OF.store.load_all()or{})do
if string.sub(key,1,#J)==J then
local id=OF.util.storage_unescape(string.sub(key,#J+1))list[#list+1]={keys={key},at=ak(value).at or 0,who={id}}end
end
return list
end
local function aA(entry)return a3..string.format("%.0f",entry.at or 0).."|"..string.format("%.0f",entry.ends or 0).."|"..G.reason_key(entry.reason).."|"..G.source_key(entry.source).."|"..OF.util.storage_text(entry.name or"?")end
function G.record(aw)if aw==nil or not OF.util.is_host()then return nil end
local key=OF.util.storage_key(J,aw)if not OF.store.exists(key)then return nil end
local entry=ak(OF.store.load(key,""))entry.id=aw
return entry
end
function G.since_text(at)at=tonumber(at)or 0
if at<=0 then return nil end
local now=U()if now<=0 then return nil end
local ai=now-at
if ai<0 then return nil end
if ai<3600 then
if OF.util.asks(OF.jail,"left_text")then return OF.jail.left_text(ai)end
return string.format("%.0fs",ai)end
if ai<86400 then return string.format("%.0fh",math.floor(ai/3600))end
return string.format("%.0fd",math.floor(ai/86400))end
local aB="mutelen"G.LENGTH_MAX=60
G.LENGTH_STEP=5
G.LENGTH_DEFAULT=0
local N=OF.store.load_integer(aB,G.LENGTH_DEFAULT)
function G.length_minutes()return N
end
function G.set_length_minutes(X)if not OF.util.is_host()then return false,"Only the host."end
X=math.floor(tonumber(X)or 0)if X<0 then X=0 end
if X>G.LENGTH_MAX then X=G.LENGTH_MAX end
N=X
OF.util.store_integer(aB,X)return true
end
function G.reset_options()if not OF.util.is_host()or N==G.LENGTH_DEFAULT then return false end
return G.set_length_minutes(G.LENGTH_DEFAULT)==true
end
function G.length_text()if N<=0 then return OF.lang.t("until it is lifted")end
return OF.lang.fill("@ minute(s)",N)end
function G.length_note()if N<=0 then
return OF.lang.fill("new mutes last until somebody lifts them - each stop on the dial is @ minutes",G.LENGTH_STEP)end
return OF.lang.fill("new mutes lift themselves after @ minutes - each stop on the dial is @ minutes",N,G.LENGTH_STEP)end
function G.length_row(panel)
local steps=G.LENGTH_MAX/G.LENGTH_STEP
local built=panel.host_row("mute",
OF.lang.t("How long a new mute lasts"),255,220,120,
function()
local aY=G.length_minutes()+G.LENGTH_STEP
if aY>G.LENGTH_MAX then aY=0 end
OF.util.report(G.set_length_minutes(aY))end)built=panel.with_right(built,G.length_text())built=panel.with_slider(built,N/G.LENGTH_STEP,steps,
function(wanted)
OF.util.report(G.set_length_minutes(wanted*G.LENGTH_STEP))end)return panel.with_help(built,G.length_note())end
local function aS(am)am=tonumber(am)or 0
if am<=0 then return 0 end
local now=U()if now<=0 then return 0 end
return now+math.floor(am*60)end
function G.time_left(entry)if not OF.util.is_host()then return nil end
if entry==nil then return nil end
local ends=tonumber(entry.ends)or 0
if ends<=0 then return nil end
local now=U()if now<=0 then return nil end
return math.max(0,ends-now)end
function G.left_text(entry)
local left=G.time_left(entry)if left~=nil and OF.util.asks(OF.jail,"left_text")then
return OF.lang.fill("@ left",OF.jail.left_text(left))end
local here=entry~=nil and entry.here or nil
if here~=nil and OF.util.asks(OF.jail,"time_left")then
local sentence=OF.jail.sentence_of(here)
local aT=OF.jail.time_left(here)if sentence~=nil and sentence.muted and aT~=nil then
return OF.lang.fill("@ left",OF.jail.left_text(aT))end
end
return OF.lang.t("until it is lifted")end
function G.here(aN)if aN==nil then return nil end
for _,entry in ipairs(OF.util.connected_players())do
if OF.util.player_id(entry.localIndex)==aN then
return entry.localIndex
end
end
return nil
end
function G.list()
local list={}if not OF.util.is_host()then
for _,entry in ipairs(OF.util.connected_players())do
if G.is_muted(entry.localIndex)then
table.insert(list,{id=OF.util.player_id(entry.localIndex)or"?",name=entry.np.name,here=entry.localIndex,})end
end
table.sort(list,function(a,b)return a.name<b.name end)return list
end
local all=OF.store.load_prefix(J)if all==nil then return list end
local aC=nil
for key,value in pairs(all)do
if string.sub(key,1,#J)==J then
local entry=ak(value)entry.id=OF.util.storage_unescape(string.sub(key,#J+1))if aC==nil then
aC={}for _,bh in ipairs(OF.util.connected_players())do
local id=OF.util.player_id(bh.localIndex)if id~=nil and aC[id]==nil then aC[id]=bh.localIndex end
end
end
entry.here=aC[entry.id]table.insert(list,entry)end
end
table.sort(list,function(a,b)if(a.at or 0)~=(b.at or 0)then return(a.at or 0)>(b.at or 0)end
return a.name<b.name
end)return list
end
local a6={}
function G.count()if not OF.util.is_host()then return#G.list()end
return OF.util.stored_count(a6,G.list)end
function G.lift(aj,aZ)if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
local bi=aZ
if bi==nil then bi=G.here(aj)end
if bi~=nil then
local bu=gNetworkPlayers[bi]if bu~=nil and bu.connected then return G.set(bi,false)end
end
if aj==nil then return false,"Nobody to unmute."end
if not OF.util.is_host()then
return false,"That one is the host's to lift - they are not in the lobby."end
local entry=G.record(aj)if entry==nil then return false,"That mute has already gone."end
OF.store.remove(OF.util.storage_key(J,aj))
OF.notify.show("Unmuted @","info",4,OF.util.name_safe(entry.name))
OF.chatlog.add_system("unmuted "..entry.name.." (not in the lobby)")return true
end
function G.lift_all()if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
local list=G.list()if#list==0 then return false,"Nobody is muted."end
local aD=0
for _,entry in ipairs(list)do
if G.lift(entry.id,entry.here)then aD=aD+1 end
end
if aD==0 then return false,"Nothing could be lifted from here."end
OF.chatlog.add_system("unmuted everybody ("..string.format("%.0f",aD)..")")return true
end
local function a_(entry)if entry==nil or entry.id==nil then return false end
OF.store.remove(OF.util.storage_key(J,entry.id))
local li=entry.here
if li~=nil then
local bw=gNetworkPlayers[li]if bw~=nil and bw.connected then
gPlayerSyncTable[li].ofMuted=false
end
end
local name=OF.util.name_safe(entry.name or"?")
OF.notify.show("@ can talk again - the mute ran out on its own.","quiet",5,name)if li~=nil and li~=0 then
local who=gNetworkPlayers[li]if who~=nil and who.connected then
OF.notify.send_to(who.globalIndex,"Your mute ran out - you can talk again","good",5)end
end
OF.chatlog.add_system(OF.lang.fill("the mute on @ ran out",name),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)return true
end
function G.serve_time()if not OF.util.is_host()then return 0 end
local now=U()if now<=0 then return 0 end
local aO=0
for _,entry in ipairs(G.list())do
local bp=entry.here~=nil and OF.util.asks(OF.jail,"holds_mute")and OF.jail.holds_mute(entry.here)if(entry.ends or 0)>0 and now>=entry.ends and not bp then
if a_(entry)then aO=aO+1 end
end
end
return aO
end
function G.set(T,value,bl,why,bx,ao,case)if not OF.perms.can("mute")then return false end
local np=gNetworkPlayers[T]if np==nil or not np.connected then return false end
if OF.util.is_host_player(T)then return false end
if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK,who=network_global_index_from_local(T),on=value and 1 or 0,mins=tonumber(ao)~=nil and math.floor(tonumber(ao))or nil,})return true
end
local actor=OF.notify.deed_take()
local bd=G.is_muted(T)
local id=OF.util.player_id(T)if id~=nil then
if value then
local was=G.record(id)
local ends
if ao~=nil then
ends=aS(ao)elseif was~=nil and(was.ends or 0)>0 then
ends=was.ends
else
ends=aS(N)end
if not OF.util.store(OF.util.storage_key(J,id),
OF.util.storage_value(aA({at=(was~=nil and was.at>0)and was.at or U(),ends=ends,reason=why or(was~=nil and was.reason)or"none",source=bx or(was~=nil and was.source)or"hand",name=np~=nil and np.name or"?",})))then
return false,"The mute could not be saved, so nobody was muted."end
if case==nil and was==nil then
case=a4("muted",np.name,G.reason_text(why))end
else
OF.store.remove(OF.util.storage_key(J,id))end
end
gPlayerSyncTable[T].ofMuted=value
local mark=aQ(case)
local asked=OF.util.asked_in_chat()if bl==true then
OF.chatlog.add_system((value and"muted "or"unmuted ")..np.name..(value and mark or""))
OF.notify.deedBy=actor
return true
end
if value then
if asked then
OF.util.chat("Muted "..OF.util.chat_name(np.name)..mark,"warn")else
OF.notify.show("Muted @@","crit",nil,OF.util.name_safe(np.name),mark)end
OF.chatlog.add_system("muted "..np.name..mark)else
if asked then
OF.util.chat("Unmuted "..OF.util.chat_name(np.name))else
OF.notify.show("Unmuted @","good",nil,OF.util.name_safe(np.name))end
OF.chatlog.add_system("unmuted "..np.name)end
if bd~=(value==true)then
OF.notify.deed_said(actor,value and"mute"or"unmute",T)else
OF.notify.deedBy=actor
end
return true
end
function G.toggle(aE)return G.set(aE,not G.is_muted(aE))end
function G.forget_all_stored()
local aJ=0
for _,entry in ipairs(G.list())do
if entry.id~=nil then
OF.store.remove(OF.util.storage_key(J,entry.id))aJ=aJ+1
end
end
return aJ
end
function G.check_on_join(aa)if not OF.util.is_host()then return end
if OF.util.is_host_player(aa)then return end
local bn=G.held_any(aa)ab[aa]=OF.util.player_id(aa)gPlayerSyncTable[aa].ofMuted=bn
end
function G.held_any(aF)
local bz=OF.util.asks(OF.util,"sanction_ids")and OF.util.sanction_ids(aF)or{OF.util.player_id(aF)}for _,id in ipairs(bz)do
if G.stored_mute(id)or G.round_holds(id)then return true end
end
return false
end
function G.follow_renames()if not OF.util.is_host()then return 0 end
local aK=0
for i=1,MAX_PLAYERS-1 do
local bq=gNetworkPlayers[i]if bq==nil or not bq.connected then
ab[i]=nil
else
local id=OF.util.player_id(i)
local was=ab[i]if was==nil then
ab[i]=id
elseif id~=nil and id~=was then
ab[i]=id
local moved=false
if G.stored_mute(was)and not G.stored_mute(id)then
local entry=G.record(was)if entry~=nil then
entry.name=bq.name or entry.name
OF.util.store(OF.util.storage_key(J,id),aA(entry))moved=true
end
end
if P[was]and not P[id]then
P[id]=true
moved=true
end
if moved then
aK=aK+1
gPlayerSyncTable[i].ofMuted=true
end
end
end
end
return aK
end
function G.log_held(mark,a0,bg)if not(OF.util.asks(OF.perms,"can")and OF.perms.can("mute"))then return false end
local bA=gNetworkPlayers[a0]
OF.chatlog.add_system(mark..(bA~=nil and bA.name or"?")..": "..tostring(bg))return true
end
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.mute=function(aG)if not G.may_talk(aG)or G.is_muted(aG)then return false end
return nil
end
local function aH(m,aU)if m==nil then return end
if not G.may_talk(m.playerIndex)then
if m.playerIndex==0 and O<=0 then
O=90
OF.notify.show("The lobby is quiet - @ and above can talk","warn",5,
OF.perms.tier_name(OF.perms.required("chat")))end
G.log_held("[quiet] ",m.playerIndex,aU)return false
end
if not G.is_muted(m.playerIndex)then return end
if m.playerIndex==0 and O<=0 then
O=90
OF.notify.show("You are muted in this lobby","bad",4)end
G.log_held("[muted] ",m.playerIndex,aU)return false
end
local function aR(aI)
local id=OF.util.player_id(aI)if id==nil then return nil end
return G.held_any(aI)end
for i=1,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],"ofMuted",i,
function(tag,bj,a7)if a7==bj then return end
if not OF.util.is_host()then return end
local a1=aR(i)if a1==nil then return end
if a7==a1 then return end
gPlayerSyncTable[i].ofMuted=a1
end)end
hook_on_sync_table_change(gPlayerSyncTable[0],"ofMuted",0,
function(tag,a8,a9)if a9==a8 then return end
if OF.util.asks(OF.guard,"repair_my_row")and OF.guard.repair_my_row("ofMuted")then
return
end
if a9==true then
OF.notify.show("You have been muted by a moderator","crit",6)elseif a8==true then
OF.notify.show("You can talk again","good",5)end
end)
local function aq(data)if data==nil or data.ofp~=G.PACKET_ASK then return end
if not OF.util.is_host()then return end
local ae,ag=OF.util.asked_by(data)if ae==nil then return end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(ae)then return end
if OF.perms.tier(ae)<OF.perms.required("mute",ae)then
if not OF.util.asks(OF.net,"do_toast_due")or OF.net.do_toast_due(ae)then
OF.notify.send_to(ag,"Your rank cannot do that.","bad",5)end
return
end
local target=OF.util.local_from_global(data.who)
local may,bk=OF.util.may_act_on(ae,target)if not may then
OF.util.tell_asker(ag,bk)return
end
local al=tonumber(data.mins)if al~=nil then
al=math.floor(al)if al<0 then al=0 end
if al>G.LENGTH_MAX then al=G.LENGTH_MAX end
end
local ok,why=OF.notify.acting(ae,G.set,target,data.on==1,nil,nil,nil,al)if not ok then
OF.notify.send_to(ag,"@","bad",5,tostring(why or"Refused."))return
end
local bB=gNetworkPlayers[ae]
OF.chatlog.add_system(OF.lang.fill("muted/unmuted @",gNetworkPlayers[target]~=nil and gNetworkPlayers[target].name or"?"),bB~=nil and bB.name or nil)end
hook_event(HOOK_ON_PACKET_RECEIVE,aq)hook_event(HOOK_ON_CHAT_MESSAGE,aH)hook_event(HOOK_UPDATE,function()if O>0 then O=O-1 end
end)
local aP=150
local ah=0
hook_event(HOOK_UPDATE,function()ah=ah+1
if ah%aP~=0 then return end
G.serve_time()end)hook_event(HOOK_UPDATE,function()G.ready()end)hook_event(HOOK_UPDATE,function()G.follow_renames()end,{every=30})
function G.chat_mute(ba)if not OF.util.allowed("mute")then return true end
ba=ba or""
local name,br=string.match(ba,"^(.-)%s+(%d+)$")
local ap=nil
if name~=nil and name~=""then
ap=tonumber(br)ba=name
end
local target=OF.util.named_player(ba,true)if target==nil then return true end
if ap~=nil and G.is_muted(target)then
OF.util.chat(OF.lang.t("They are already muted. Type it without a number to lift it."),"warn")return true
end
if ap~=nil then
local was=OF.notify.deedBy
OF.notify.deedBy=0
OF.util.report(G.set(target,true,nil,nil,nil,ap))
OF.notify.deedBy=was
return true
end
local was=OF.notify.deedBy
OF.notify.deedBy=0
G.toggle(target)
OF.notify.deedBy=was
return true
end
hook_chat_command("mute","- toggle chat mute for a player, optionally for N minutes",
function(bC)return G.chat_mute(bC)end)hook_chat_command("unmute","- let a muted player talk again",function(bD)if not OF.util.allowed("mute")then return true end
local target=OF.util.named_player(bD,true)if target==nil then return true end
if not G.is_muted(target)then
OF.util.chat(OF.lang.t("They are not muted."),"warn")return true
end
local was=OF.notify.deedBy
OF.notify.deedBy=0
OF.util.report(G.set(target,false))
OF.notify.deedBy=was
return true
end)hook_chat_command("quiet","- only vouched-for players may talk",function(bb)if not OF.util.allowed("mute")then return true end
bb=string.lower(bb or"")if bb==""then
local wanted=OF.TIER.CREW
if G.quiet_on()then wanted=OF.TIER.NORMAL end
OF.util.report(G.set_quiet(wanted,0))return true
end
if bb=="off"then
OF.util.report(G.set_quiet(OF.TIER.NORMAL,0))return true
end
for _,tier in ipairs(G.quiet_steps())do
if OF.perms.tier_info(tier).key==bb then
OF.util.report(G.set_quiet(tier,0))return true
end
end
OF.util.chat("Usage: /quiet [off|crew|mod]")
OF.util.chat(OF.lang.fill("Right now: @",G.quiet_name()))return true
end)
