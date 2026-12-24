OF=OF or{}
OF.chatlog=OF.chatlog or{}
local G=OF.chatlog
G.MAX_ENTRIES=300
G.entries=G.entries or{}
local J=0
local function aa()
local now=OF.util.optional("get_date_and_time",nil)if now~=nil and type(now.hour)=="number"and type(now.minute)=="number"then
return string.format("%02.0f:%02.0f",now.hour%24,now.minute%60)end
local seconds=math.floor(J/30)return string.format("%02.0f:%02.0f",math.floor(seconds/60)%100,seconds%60)end
local function ad(entry)entry.time=aa()table.insert(G.entries,entry)while#G.entries>G.MAX_ENTRIES do
table.remove(G.entries,1)end
end
function G.add_player(ae,ah)
local np=gNetworkPlayers[ae]
local name="?"
local r,g,b=255,255,255
if np~=nil then
name=OF.util.plain(np.name)r,g,b=OF.util.name_colour()end
ad({kind="player",name=name,message=ah,r=r,g=g,b=b,nameRaw=np~=nil and OF.util.name_safe(np.name)or nil})end
G.stamp=aa
function G.add_system(P,who)P=OF.util.plain(P)ad({kind="system",name="*",message=P,r=160,g=160,b=160})if OF.util.asks(OF.actionlog,"record")then
OF.actionlog.record(P,who)end
end
function G.add_notice(U)if U==nil or U==""then return false end
ad({kind="notice",name="-",message=OF.util.plain(tostring(U)),r=130,g=130,b=145})return true
end
G.PRESENCE={joined={line="> @ joined",log="@ joined",role="joined",r=160,g=255,b=160},left={line="> @ left",log="@ left",role="left",r=255,g=96,b=96},dropped={line="> @ has been coopnetted",log="@ has been coopnetted",role="left",r=255,g=96,b=96},}
function G.presence_words(kind,name)
local ai=G.PRESENCE[kind]if ai==nil then return nil end
local aj=OF.util.chat_name(tostring(name or"?"))return(string.gsub(OF.lang.get(ai.line),"@",function()return aj end,1))end
function G.add_presence(kind,name,who)
local X=G.PRESENCE[kind]if X==nil then return false end
local raw=tostring(name or"?")name=OF.util.plain(raw)ad({kind=kind,name="",message=OF.lang.fill(X.line,name),r=X.r,g=X.g,b=X.b,nameRaw=OF.util.name_safe(raw)})if OF.util.asks(OF.actionlog,"record")then
OF.actionlog.record(OF.lang.fill(X.log,name),who)end
return true
end
function G.who_of(entry)if entry==nil then return""end
local name=tostring(entry.name or"")if entry.kind~="player"and(entry.kind~=nil or name=="*"or name=="-")then
return""end
if name==""then return""end
return name..":"end
G.FILTERS=G.FILTERS or{}G.SEALS=G.SEALS or{onlook=true,turncoat=true,giltframe=true,inkrelay=true}G.sealed=nil
G.SEAL_SAY_EVERY=90
local T=nil
local function ab()
local al=OF.gamemodes
if al==nil or type(al.is_running)~="function"or not al.is_running()then return nil end
local mode=type(al.current)=="function"and al.current()or nil
return mode~=nil and mode.key or true
end
function G.seal(key)if not G.SEALS[key or""]then return false end
local r=ab()if r==nil then return false end
G.sealed=r
return true
end
function G.console_frame()if G.sealed==nil then return false end
if ab()~=G.sealed then
G.sealed=nil
return false
end
if OF.util.optional("djui_console_is_open",false)~=true then return false end
OF.util.optional("djui_console_toggle",nil)if OF.util.asks(OF.idle,"mark_back")then OF.idle.mark_back()end
local t=J
if T==nil or t-T>=G.SEAL_SAY_EVERY then
T=t
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Console shut until the round ends - it holds a secret line","warn",3)end
end
return true
end
local function N(m,R)if m~=nil then
local ag,ak=R,false
for key,f in pairs(G.FILTERS)do
local ok,O=pcall(f,m.playerIndex,R)if ok and m.playerIndex~=0 and(O==false or type(O)=="string")then G.seal(key)end
if ok and O==false then ak=true end
if ok and type(O)=="string"then ag=O end
end
if ak then return end
if ag==R then
G.add_player(m.playerIndex,R)else
G.add_system(ag)end
end
end
G.on_chat=N
hook_event(HOOK_ON_CHAT_MESSAGE,N)hook_event(HOOK_UPDATE,function()J=J+1
G.console_frame()if OF.util.asks(OF.actionlog,"watch_room")then OF.actionlog.watch_room()end
end)
function G.clear()G.entries={}G.add_system("chat log cleared")end
