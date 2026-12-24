local J=OF.bind("get_global_timer",0)
OF=OF or{}
OF.playchips=OF.playchips or{}
local G=OF.playchips
G.ROW="ofChips"G.START=100
G.EVERY=15
G.places=G.places or{}G.visiting=G.visiting or{}
function G.add_place(key,fn)if type(key)~="string"or type(fn)~="function"then return false end
G.places[key]=fn
return true
end
function G.chips(i)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[i or 0]or nil
local v=row~=nil and row[G.ROW]or nil
if type(v)~="number"then return 0 end
return math.max(0,math.floor(v))end
local function write(i,n)if not OF.util.is_host()then return false end
return OF.util.publish_row(i,G.ROW,math.max(0,math.floor(n)))~=false
end
function G.take(i,n)n=math.floor(tonumber(n)or 0)if not OF.util.is_host()or n<=0 then return false end
local O=gNetworkPlayers[i]if O==nil or not O.connected or not G.visiting[O.globalIndex]then return false end
local have=G.chips(i)if have<n then return false end
return write(i,have-n)end
function G.give(i,n)n=math.floor(tonumber(n)or 0)if not OF.util.is_host()or n<=0 then return false end
local P=gNetworkPlayers[i]if P==nil or not P.connected or not G.visiting[P.globalIndex]then return false end
return write(i,G.chips(i)+n)end
function G.inside(i)for _,fn in pairs(G.places)do
local ok,yes=pcall(fn,i)if ok and yes==true then return true end
end
return false
end
function G.tick()if not OF.util.is_host()then return false end
local now=J()or 0
if now%G.EVERY~=0 then return false end
local here={}for i=0,(MAX_PLAYERS or 16)-1 do
local R=gNetworkPlayers[i]if R~=nil and R.connected then
local N=R.globalIndex
here[N]=true
local inside=G.inside(i)if inside and not G.visiting[N]then
G.visiting[N]=true
write(i,G.START)if i==0 and OF.util.asks(OF.notify,"show")then
OF.notify.show("@ play chips for this visit","info",4,tostring(G.START))elseif i~=0 and OF.util.asks(OF.util,"send_to_player")then
OF.util.send_to_player(i,{ofp=G.PACKET_HELLO,n=G.START})end
elseif not inside and G.visiting[N]then
G.visiting[N]=nil
write(i,0)end
end
end
for T in pairs(G.visiting)do
if not here[T]then G.visiting[T]=nil end
end
return true
end
G.PACKET_HELLO="pcHi"
function G.hear_hello(data)if not OF.util.from_host_effect(data)then return false end
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ play chips for this visit","info",4,tostring(math.floor(data.n or G.START)))end
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_HELLO,{fields={n="int"}},G.hear_hello)end
hook_event(HOOK_UPDATE,function()G.tick()end)
function G.ready()return true
end
