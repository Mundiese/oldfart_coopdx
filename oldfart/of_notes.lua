OF=OF or{}
OF.notes=OF.notes or{}
local notes=OF.notes
local O="note_"
local G="noten_"
local function R(value,fallback)value=tostring(value or"")
local made,name=string.match(value,"^2|(%d+)|(.*)$")if made~=nil then
if name==""then name=fallback end
return OF.util.storage_text_read(name),tonumber(made)or 0
end
if value==""then return fallback,0 end
return OF.util.storage_text_read(value),0
end
local function ag()if OF.util.asks(OF.jail,"now")then return math.max(0,OF.jail.now())end
return 0
end
function notes.written_at(T)if T==nil then return 0 end
local _,made=R(OF.store.load(
OF.util.storage_key(G,T),""),T)return made
end
function notes.tidy_entries()
local list={}
local all=OF.store.load_all()or{}for key in pairs(all)do
local ah=string.match(key,"^"..O.."(.+)$")if ah~=nil then
local U=OF.util.storage_unescape(ah)
local aa=OF.util.storage_key(G,U)
local keys={key}if all[aa]~=nil then keys[2]=aa end
local _,made=R(all[aa],U)list[#list+1]={keys=keys,at=made,who={U}}end
end
return list
end
function notes.get(ab)if ab==nil then return""end
return OF.util.storage_text_read(OF.store.load(OF.util.storage_key(O,ab),""))end
function notes.of_player(aj)return notes.get(OF.util.player_id(aj))end
function notes.has(ak)return notes.of_player(ak)~=""end
function notes.set(X,text)if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
if not OF.util.is_host()then return false,"Notes are kept in the host's own file."end
local N=OF.util.player_id(X)if N==nil then return false,"That player has no stable id."end
local np=gNetworkPlayers[X]if text==nil or text==""then
OF.store.remove(OF.util.storage_key(O,N))
OF.store.remove(OF.util.storage_key(G,N))
OF.notify.show("Cleared the note on @.","info",4,
OF.util.name_safe(np and np.name or N))return true
end
OF.util.store(OF.util.storage_key(O,N),
OF.util.storage_text(text))
OF.util.store(OF.util.storage_key(G,N),"2|"..string.format("%.0f",ag()).."|"..OF.util.storage_text(np~=nil and np.name or""))
OF.notify.show("Noted about @: @","info",5,
OF.util.name_safe(np and np.name or N),OF.util.plain(text))return true
end
function notes.all()
local list={}
local ai=OF.store.load_prefix("note")if ai==nil then return list end
local here={}for _,entry in ipairs(OF.util.connected_players())do
local id=OF.util.player_id(entry.localIndex)if id~=nil then here[id]=entry end
end
for key,value in pairs(ai)do
local J=string.match(key,"^"..O.."(.+)$")if J~=nil then J=OF.util.storage_unescape(J)end
if J~=nil then
local al=here[J]table.insert(list,{id=J,text=OF.util.storage_text_read(tostring(value)),name=(R(OF.store.load(
OF.util.storage_key(G,J),""),J)),here=al~=nil and al.localIndex or nil,now=al~=nil and OF.util.plain(al.np.name)or nil,})end
end
table.sort(list,function(a,b)return a.name<b.name end)return list
end
local am={}
function notes.count()return OF.util.stored_count(am,notes.all)end
function notes.who(entry)if entry==nil then return""end
local name=OF.util.plain(entry.name or entry.id or"")if entry.now==nil or entry.now==name then return name end
return OF.lang.fill("@ - here now as @",name,entry.now)end
function notes.clear(ad)if not OF.perms.can("ban")then return false end
if not OF.util.is_host()then return false,"Notes are kept in the host's own file."end
OF.store.remove(OF.util.storage_key(O,ad))
OF.store.remove(OF.util.storage_key(G,ad))return true
end
hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)if m==nil or m.playerIndex==0 then return end
if not OF.util.is_host()then return end
local text=notes.of_player(m.playerIndex)if text==""then return end
local ap=gNetworkPlayers[m.playerIndex]
OF.notify.show("Note on @: @","warn",8,
OF.util.name_safe(ap.name),OF.util.plain(text))
OF.chatlog.add_system("note on "..ap.name..": "..text)end)
local function ao(panel,text,help)
local built=panel.label_row(text)built.walk=true
return panel.with_help(built,help)end
function notes.build_page(panel)
local rows={ao(panel,"Private to you. Players never see these.","kept on this machine, and not sent anywhere")}
local list=notes.all()if#list==0 then
table.insert(rows,ao(panel,"Nothing written down yet.","a note is written against one name at a time"))table.insert(rows,ao(panel,"Open a player and use 'Write a note'.","the Players list is the way to one"))else
for _,entry in ipairs(list)do
local id=entry.id
table.insert(rows,panel.label_row(notes.who(entry)..": "..entry.text))table.insert(rows,panel.confirm_row("delnote"..id,"   Clear that note",255,140,90,function()
OF.util.report(notes.clear(id))end))end
end
table.insert(rows,panel.back_row("control"))return rows
end
function notes.note_row(panel,P)
local text=OF.settings.screenMessage or""
local ae=notes.of_player(P)if ae~=""then
return panel.host_row("ban","Note: "..ae.."   (press to clear)",255,200,120,function()
OF.util.report(notes.set(P,""))end)end
if text==""then
return panel.label_row("To note something, type it in the Message box first (pause > Mod Menu).")end
return panel.host_row("ban","Write a note: \""..text.."\"",255,200,120,function()
OF.util.report(notes.set(P,text))end)end
