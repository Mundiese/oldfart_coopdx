OF=OF or{}
OF.filter=OF.filter or{}
local G=OF.filter
G.RULE_NAME="Hold back filtered words"G.RULE_HELP="a word on the list is held back from the lobby's chat"
local aw="chatfilter"
local ax=40
local T=60
local aS=5
local aq=10
local N=0
local U="~"
local function aB()
local ay=gGlobalSyncTable.ofFilter
if ay==nil or ay==""then return{}end
local list={}for part in string.gmatch(ay,"[^,]+")do table.insert(list,part)end
return list
end
function G.words()
local list={}for _,part in ipairs(aB())do
if string.sub(part,1,1)~=U then table.insert(list,part)end
end
return list
end
function G.count()return#G.words()end
local ae="off"
function G.mode()
local on=OF.trouble~=nil and OF.trouble.ON or"on"
local off=OF.trouble~=nil and OF.trouble.OFF or ae
for _,part in ipairs(aB())do
if string.sub(part,1,1)==U and string.sub(part,2)==off then
return off
end
end
return on
end
local function aj(list,mode)
local parts={}if mode~=nil and mode==(OF.trouble~=nil and OF.trouble.OFF or ae)then
table.insert(parts,U..mode)end
for _,word in ipairs(list)do table.insert(parts,word)end
return table.concat(parts,",")end
local function aH()
local off=OF.trouble~=nil and OF.trouble.OFF or ae
return#U+#off+1
end
local function ai(list,mode)
local aI=aj(list,mode)
OF.util.publish("ofFilter",aI)
OF.util.store(aw,aI)if OF.util.asks(OF.edgeend,"forget_words")then OF.edgeend.forget_words()end
end
local function normalise(word)return string.gsub(string.lower(word or""),"[^%w\128-\255]","")end
function G.has(word)
local wanted=normalise(word)for _,entry in ipairs(G.words())do
if entry==wanted then return true end
end
return false
end
local function ah(aL,here,word)if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(aL,word)end
return here(word)end
function G.add(word)return ah("filteradd",G.add_here,word)end
function G.remove(word)return ah("filterdel",G.remove_here,word)end
function G.clear()return ah("filterclear",G.clear_here,nil)end
function G.add_here(word)if not OF.util.is_host()then return false,"Only the host keeps the list."end
local aE=OF.util.plain(tostring(word or""))aE=string.gsub(string.gsub(aE,"^%s+",""),"%s+$","")if string.find(aE,"[^%w\128-\255]")~=nil then
return false,"One word, with no spaces or punctuation - a chat line is split there."end
local clean=normalise(word)if clean==""then return false,"Give it a word."end
if G.has(clean)then return false,"That one is already on the list."end
local list=G.words()if#list>=ax then
return false,"The list is full at "..ax.." words."end
table.insert(list,clean)if#aj(list,nil)+aH()>OF.util.publish_limit()then
return false,"The list is as long as it can be sent."end
local mode=G.mode()if OF.trouble~=nil and mode==OF.trouble.OFF then mode=OF.trouble.ON end
ai(list,mode)return true
end
function G.remove_here(word)if not OF.util.is_host()then return false,"Only the host keeps the list."end
local clean=normalise(word)
local list=G.words()for index,entry in ipairs(list)do
if entry==clean then
table.remove(list,index)ai(list,G.mode())return true
end
end
return false,"That word is not on the list."end
function G.clear_here()if not OF.util.is_host()then return false,"Only the host keeps the list."end
ai({},G.mode())return true
end
function G.set_mode(mode)if OF.trouble==nil or(mode~=OF.trouble.ON and mode~=OF.trouble.OFF)then
return false,"The filter is On or Off."end
if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
if not OF.util.is_host()then
return false,"Only the host can change what the filter does."end
ai(G.words(),mode)return true
end
function G.blocks(aa)if aa==nil or aa==""then return nil end
local list=G.words()if#list==0 then return nil end
if OF.util~=nil and type(OF.util.plain)=="function"then aa=OF.util.plain(aa)end
for word in string.gmatch(string.lower(aa),"[%w\128-\255]+")do
for _,entry in ipairs(list)do
if word==entry then return entry end
end
end
return nil
end
local X={}
local am={}
local function P()return(get_global_timer~=nil)and get_global_timer()or 0
end
function G.is_new(aF)
local aM=X[aF]if aM==nil then return true end
return(P()-aM)<T*30
end
function G.too_fast(ag)if not G.is_new(ag)then return false end
local aN=am[ag]or{}
local aO=P()-aq*30
local kept={}for _,stamp in ipairs(aN)do
if stamp>aO then table.insert(kept,stamp)end
end
table.insert(kept,P())am[ag]=kept
return#kept>aS
end
local ab=120
local ao=3
local ad={}
local al={}
local function az(R)
local now=P()
local aP=al[R]if aP==nil or(now-aP)>ab*30 then
ad[R]=0
end
al[R]=now
ad[R]=(ad[R]or 0)+1
return ad[R]end
local function av(aG,count)if not OF.util.is_host()then return false end
if count<ao or(count%ao)~=0 then return false end
local np=gNetworkPlayers[aG]
OF.notify.show("@ has hit the filter @ times","warn",8,
OF.util.name_safe(np~=nil and np.name or"somebody"),count)return true
end
G.CONSOLE_LINES=500
G.CONSOLE_CHUNK=25
G.CONSOLE_NOTE="(the console was emptied: it held a chat line the lobby filter hid)"
local O=0
local ak=-9999
function G.console_held()O=G.CONSOLE_LINES
end
function G.console_pending()return O
end
function G.console_frame()if O<=0 then return false end
if type(log_to_console)~="function"then
O=0
return false
end
if OF.util.optional("djui_console_is_open",false)==true then
OF.util.optional("djui_console_toggle",nil)
local t=P()if t-ak>=90 then
ak=t
OF.notify.show("Console shut for a moment - it held a filtered line","warn",3)end
end
for _=1,math.min(G.CONSOLE_CHUNK,O)do
O=O-1
log_to_console(O==0 and OF.lang.t(G.CONSOLE_NOTE)or" ",CONSOLE_MESSAGE_INFO or 0)end
return true
end
hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)if m==nil then return end
X[m.playerIndex]=P()am[m.playerIndex]=nil
end)hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
X[m.playerIndex]=nil
am[m.playerIndex]=nil
ad[m.playerIndex]=nil
al[m.playerIndex]=nil
end)hook_event(HOOK_ON_MODS_LOADED,function()for _,entry in ipairs(OF.util.connected_players())do
X[entry.localIndex]=-T*30
end
if OF.util.asks(OF.trouble,"automatic")then
OF.trouble.automatic({key="filter",name=G.RULE_NAME,help=G.RULE_HELP,default=OF.trouble.ON,modes={OF.trouble.OFF,OF.trouble.ON},get=G.mode,set=G.set_mode,})end
end)
local function ap(m,aC)if m==nil then return end
local J=m.playerIndex
if J~=0 and OF.util.asks(OF.recent,"said")then
OF.recent.said(J)end
local word=G.blocks(aC)if word~=nil then
local aD=gNetworkPlayers[J]
local by=aD~=nil and OF.util.plain(aD.name)or"somebody"
local aQ=true
if OF.util.asks(OF.trouble,"would")then
aQ=OF.trouble.would("filter","would have hidden a line from @ ('@')",by,OF.util.plain(word))end
if aQ then
local named=OF.util.plain(word)if J==0 and N<=0 then
OF.notify.show("Nobody saw that - '@' is on the lobby filter","warn",5,named)
OF.util.chat(OF.lang.fill("Held back - nobody saw that line: '@' is on the lobby filter.",named),"warn")N=90
end
if OF.util.is_host()and J~=0 then
OF.util.chat(OF.lang.fill("Filtered from @ ('@')",
OF.util.name_safe(gNetworkPlayers[J].name),named)..": "..OF.util.plain(aC),"warn")end
if J~=0 then
OF.recent.note(J,"said a filtered word ('"..named.."')")av(J,az(J))G.console_held()end
return false
end
end
if G.too_fast(J)then
if J==0 and N<=0 then
OF.notify.show("Slow down - you have only just arrived","warn",4)N=90
end
if J~=0 then
OF.recent.note(J,"flooded the chat just after arriving")end
return false
end
end
hook_event(HOOK_ON_CHAT_MESSAGE,ap)
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.filter=function(_,aK)if G.blocks(aK)==nil then return nil end
if OF.util.asks(OF.trouble,"mode")and OF.trouble.mode("filter")~=OF.trouble.ON then return nil end
return false
end
hook_event(HOOK_UPDATE,function()if N>0 then N=N-1 end
G.console_frame()end)hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.is_host()then return end
local aA=OF.store.load(aw,"")if aA~=nil and aA~=""then OF.util.publish("ofFilter",aA)end
end)
local function aJ(panel,text,help,r,g,b)
local built=panel.label_row(text,r,g,b)built.walk=true
return panel.with_help(built,help)end
function G.build_page(panel)
local rows={}
local list=G.words()table.insert(rows,aJ(panel,#list==0 and"No words on the list."or(#list.." word(s). Click one to take it off."),"the lobby's chat is checked against every one of them"))table.insert(rows,aJ(panel,"Add one with /filter add [word].","a word on the list is held back from the lobby's chat"))
local mode=G.mode()if OF.util.asks(OF.trouble,"mode_name")then
local aR=panel.host_row("settings",G.RULE_NAME,200,220,255,function()
OF.util.report(OF.trouble.set_mode("filter",
OF.trouble.next_mode(G.mode(),"filter")))end,OF.trouble.ask_cycle("filter"))panel.with_right(aR,OF.trouble.mode_name(OF.trouble.shown_mode("filter")))panel.with_help(aR,G.RULE_HELP)table.insert(rows,aR)end
if OF.trouble~=nil and mode==OF.trouble.OFF and#list>0 then
table.insert(rows,aJ(panel,"Off - nothing on this list is held back.","adding a word turns it on again, or press the row above",255,160,120))end
for _,word in ipairs(list)do
local entry=word
table.insert(rows,panel.gated_row("settings","   "..word,255,180,180,
function()OF.util.report(G.remove(entry))end))end
if#list>0 then
table.insert(rows,panel.confirm_row("filterclear","Take them all off",255,140,90,function()OF.util.report(G.clear())end))end
table.insert(rows,panel.back_row("control"))return rows
end
hook_chat_command("filter","add <word> - hold a word back from the lobby's chat",
function(aU)
local aT=OF.util.plain(aU or"")
local word=string.match(aT,"^[Aa][Dd][Dd]%s+(.+)$")if word==nil then
return true,OF.lang.t("Say 'add' and a word. Control, Chat filter takes them off again.")end
local was=G.mode()if OF.util.report(OF.filter.add(word))then
local off=OF.trouble~=nil and OF.trouble.OFF or ae
if was==off then
OF.util.chat(OF.lang.fill("'@' is held back from the lobby's chat now - Hold back filtered words was Off and is On again.",string.lower(word)))else
OF.util.chat(OF.lang.fill("'@' is held back from the lobby's chat now.",string.lower(word)))end
end
return true
end)
