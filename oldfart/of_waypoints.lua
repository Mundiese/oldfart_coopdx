OF=OF or{}
OF.waypoints=OF.waypoints or{}
local G=OF.waypoints
local O="wp_"
local J="|"G.MAX=32
local function aa(level)
local rh=OF.romhack
if rh==nil or type(rh.place_word)~="function"then return nil end
return rh.place_word(level)end
local function pack(point)
local word=point.hack
if word==nil and point.hack_checked==nil then word=aa(point.level)end
return table.concat({tostring(math.floor(point.level))..(word~=nil and("h"..word)or""),tostring(math.floor(point.area)),tostring(math.floor(point.act)),string.format("%.1f",point.x),string.format("%.1f",point.y),string.format("%.1f",point.z),tostring(math.floor(point.angle)),point.name,},J)end
local function R(ak)if ak==nil then return nil end
local fields={}
local rest=ak
for _=1,7 do
local ap=string.find(rest,J,1,true)if ap==nil then return nil end
table.insert(fields,string.sub(rest,1,ap-1))rest=string.sub(rest,ap+1)end
local ab,hack=string.match(fields[1]or"","^(%d+)h(%w+)$")if ab~=nil then fields[1]=ab end
local point={hack=hack,hack_checked=true,level=tonumber(fields[1]),area=tonumber(fields[2]),act=tonumber(fields[3]),x=tonumber(fields[4]),y=tonumber(fields[5]),z=tonumber(fields[6]),angle=tonumber(fields[7]),name=rest,}if point.level==nil or point.x==nil then return nil end
return point
end
function G.place_of(point)if point==nil then return""end
return OF.util.level_name(point.level,point.area)end
function G.is_here(point)
local aA=gNetworkPlayers[0]if aA==nil or point==nil then return false end
return aA.currLevelNum==point.level and aA.currAreaIndex==point.area
end
function G.distance_to(point)if not G.is_here(point)then return nil end
local m=gMarioStates[0]if m==nil or m.pos==nil then return nil end
local dx=m.pos.x-(tonumber(point.x)or 0)
local dy=m.pos.y-(tonumber(point.y)or 0)
local dz=m.pos.z-(tonumber(point.z)or 0)return math.sqrt(dx*dx+dy*dy+dz*dz)end
function G.describe(point)if point==nil then return""end
local text=G.place_of(point)
local az=math.floor(tonumber(point.act)or 1)if az>1 then text=text..", "..OF.lang.fill("act @",az)end
local away=G.distance_to(point)if away~=nil then
text=text..", "..OF.lang.fill("@ away",string.format("%.0f",away))end
return text
end
local N={}for name,value in pairs(_G)do
if type(name)=="string"and type(value)=="number"and string.sub(name,1,6)=="LEVEL_"then
if N[value]==nil then N[value]=name end
end
end
function G.numbers(point)if point==nil then return""end
local level=math.floor(tonumber(point.level)or 0)return string.format("%s %.0f %.0f  %.0f %.0f %.0f  %.0f",N[level]or string.format("%.0f",level),math.floor(tonumber(point.area)or 1),math.floor(tonumber(point.act)or 1),tonumber(point.x)or 0,tonumber(point.y)or 0,tonumber(point.z)or 0,math.floor(tonumber(point.angle)or 0))end
function G.list()
local list={}for aq=1,G.MAX do
local ae=OF.store.load(O..aq,"")if ae~=nil and ae~=""then
local point=R(ae)if point~=nil and point.hack==aa(point.level)then
point.slot=aq
table.insert(list,point)end
end
end
return list
end
local function ad()for av=1,G.MAX do
local al=OF.store.load(O..av,"")if al==nil or al==""then return av end
end
return nil
end
function G.save_here(name)
local m=gMarioStates[0]
local np=gNetworkPlayers[0]if m==nil or np==nil then return nil end
name=OF.util.plain(tostring(name or""))name=string.gsub(name,"%"..J,"/")
local U=nil
if name~=""then
local lower=string.lower(name)for _,ag in ipairs(G.list())do
if string.lower(ag.name or"")==lower then U=ag.slot break end
end
end
if U==nil then U=ad()end
if U==nil then
local full=OF.lang.fill("All @ waypoint slots are full.",G.MAX)if OF.util.asked_in_chat()then
OF.util.chat(full,"warn")else
OF.notify.show(full,"bad")end
return nil
end
if name==""then
name=OF.util.level_name(np.currLevelNum).." "..U
end
local point={level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum,x=m.pos.x,y=m.pos.y,z=m.pos.z,angle=m.faceAngle.y,name=name,}
OF.util.store(O..U,pack(point))point.slot=U
return point
end
function G.delete(aB)return OF.util.clear(O..aB)end
function G.find_by_name(name)
local X=string.lower(name or"")if X==""then return nil end
for _,point in ipairs(G.list())do
if string.lower(point.name)==X then return point end
end
for _,point in ipairs(G.list())do
if string.sub(string.lower(point.name),1,#X)==X then return point end
end
return nil
end
G.PACKET="wshr"
function G.share_all(P)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if not OF.util.is_host()then
if not OF.perms.is_cohost(0)then
return false,"Only the host can share waypoints with the lobby."end
local mine=G.list()if#mine==0 then return false,"There are no waypoints to share."end
for _,point in ipairs(mine)do
local ok,why=OF.net.cohost_does(G.SHARE_ACTION,nil,nil,pack(point))if not ok then return false,why end
end
return true,"asked"end
local list=G.list()if#list==0 then return false,"There are no waypoints to share."end
for _,point in ipairs(list)do
OF.util.tell_all({ofp=G.PACKET,from=network_global_index_from_local(0),name=point.name,lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,})end
local who=OF.util.presser(P)if who~=nil then
OF.notify.send_all("@ shared @ waypoint(s)","good",5,who,#list)else
OF.notify.send_all("The host shared @ waypoint(s)","good",5,#list)end
if P~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(P,
OF.lang.fill("shared @ waypoint(s)",tostring(#list)))end
OF.actionlog.by_hand(who,
OF.lang.fill("shared @ waypoint(s) with the lobby",tostring(#list)))return true
end
G.SHARE_ACTION="wpsend"
function G.share_one(aj,aw)if not OF.util.is_host()then return false,"Only the host sends waypoints on."end
local point=R(aw)if point==nil or point.level==nil or point.x==nil then
return false,"That waypoint did not arrive whole."end
point.name=OF.util.plain(tostring(point.name or""))if point.name==""then return false,"That waypoint has no name."end
OF.util.tell_all({ofp=G.PACKET,from=network_global_index_from_local(0),name=point.name,lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,})
local who=OF.util.presser(aj)
OF.actionlog.by_hand(who,
OF.lang.fill("shared @ waypoint(s) with the lobby","1"))return true
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(G.SHARE_ACTION,"teleport_other",
function(ay,_,_,z)return G.share_one(ay,z)end)end
end)
local function ao(point)point.name=OF.util.plain(tostring(point.name or""))if point.name==""then return false end
local am=string.lower(point.name)for _,ah in ipairs(G.list())do
if string.lower(ah.name or"")==am then
G.delete(ah.slot)break
end
end
local ax=ad()if ax==nil then return false end
OF.util.store(O..ax,pack(point))return true
end
local function T(data)if data==nil or data.ofp~=G.PACKET then return end
if not OF.util.from_host(data)then return end
ao({level=data.lvl,area=data.area,act=data.act,x=data.x,y=data.y,z=data.z,angle=data.angle,name=data.name,})end
hook_event(HOOK_ON_PACKET_RECEIVE,T)
function G.chat_load(ai)if not OF.groups.free_here()then
OF.util.chat(OF.lang.t("a round or a run owns where everybody is standing"),"warn")return true
end
if not OF.perms.can("waypoint_use")then
OF.util.chat(OF.lang.t("Your rank cannot use waypoints."),"warn")return true
end
local list=G.list()if ai==nil or ai==""then
if#list==0 then
OF.util.chat(OF.lang.t("No waypoints saved. Use /wps [name]."))return true
end
OF.util.chat(OF.lang.t("Waypoints:"))for _,point in ipairs(list)do
OF.util.chat(point.name.." - "..G.describe(point),nil,{more=true})end
return true
end
local wanted=string.match(ai,"^show%s+(.+)$")if wanted~=nil or ai=="show"then
if wanted==nil then
if#list==0 then
OF.util.chat(OF.lang.t("No waypoints saved. Use /wps [name]."))return true
end
for _,point in ipairs(list)do
OF.util.chat(point.name.."  "..G.numbers(point),nil,{more=true})end
return true
end
local found=G.find_by_name(wanted)if found==nil then
OF.util.chat(OF.lang.fill("No waypoint called '@'.",tostring(wanted)),"warn")return true
end
OF.util.chat(found.name.."  "..G.describe(found))
OF.util.chat(G.numbers(found),nil,{more=true})return true
end
local point=G.find_by_name(ai)if point==nil then
OF.util.chat(OF.lang.fill("No waypoint called '@'.",tostring(ai)),"warn")return true
end
OF.net.teleport_to_position(point)return true
end
hook_chat_command("wpl","- go to a saved waypoint, none to list them, or 'show <name>' for its numbers",
function(aC)return G.chat_load(aC)end)
function G.chat_save(aD)if not OF.perms.can("waypoint_save")then
OF.util.chat(OF.lang.t("Your rank cannot save waypoints."),"warn")return true
end
local point=G.save_here(aD)if point==nil then return true end
OF.util.chat(OF.lang.t("Saved waypoint").." "..point.name)return true
end
hook_chat_command("wps","- save your position as a waypoint",
function(aE)return G.chat_save(aE)end)
