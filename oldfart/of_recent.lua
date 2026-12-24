OF=OF or{}
OF.recent=OF.recent or{}
local G=OF.recent
G.PACKET="report"G.MAX=8
G.list=G.list or{}G.SPOKE=6
G.spoke=G.spoke or{}
local frames=0
local function av()
local seconds=math.floor(frames/30)return string.format("%02.0f:%02.0f",math.floor(seconds/60)%100,seconds%60)end
function G.note(R,what,kind)
local np=gNetworkPlayers[R]if np==nil then return false end
table.insert(G.list,1,{id=OF.util.player_id(R),name=np.name,what=what,kind=kind,time=av(),})while#G.list>G.MAX do table.remove(G.list)end
return true
end
function G.last()return G.list[1]end
function G.said(T)
local ay=gNetworkPlayers[T]if ay==nil then return false end
table.insert(G.spoke,1,{id=OF.util.player_id(T),name=ay.name,time=av(),})while#G.spoke>G.SPOKE do table.remove(G.spoke)end
return true
end
function G.target()
local entry=G.last()if entry~=nil then return entry,true end
local ah=G.spoke[1]if ah==nil then return nil,false end
return{id=ah.id,name=ah.name,time=ah.time,what="last to speak"},false
end
function G.reports()
local out={}for _,entry in ipairs(G.list)do
if entry.kind=="report"then table.insert(out,entry)end
end
return out
end
function G.report_count()return#G.reports()end
function G.forget()G.list={}G.spoke={}end
function G.index_of(entry)if entry==nil or entry.id==nil then return nil end
for _,player in ipairs(OF.util.connected_players())do
if OF.util.player_id(player.localIndex)==entry.id then
return player.localIndex
end
end
return nil
end
hook_event(HOOK_UPDATE,function()frames=frames+1 end)
function G.mute_last()
local entry=G.target()if entry==nil then return false,"Nothing has happened yet."end
local U=G.index_of(entry)if U==nil then return false,entry.name.." has left."end
if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
return OF.mute.set(U,true)end
function G.jail_last(ak)
local entry=G.target()if entry==nil then return false,"Nothing has happened yet."end
local X=G.index_of(entry)if X==nil then return false,entry.name.." has left."end
if not OF.perms.can("jail")then return false,"Your rank cannot do that.","jail"end
return OF.jail.punish(X,ak or"cooldown",nil)end
function G.ban_last()
local entry=G.last()if entry==nil then
if G.spoke[1]~=nil then
return false,"Nothing has been flagged. Open them in the player list to ban."end
return false,"Nothing has happened yet."end
if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
local aa=G.index_of(entry)if aa==nil then return OF.jail.ban_absent(entry.id,entry.name)end
return OF.jail.ban(aa)end
function G.clear_last()
local entry=G.target()if entry==nil then return false,"Nothing has happened yet."end
local ab=G.index_of(entry)if ab~=nil then return OF.jail.clear_player(ab)end
if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
if not OF.jail.is_banned(entry.id)then
return false,entry.name.." has left, and nothing is on them."end
return OF.jail.unban(entry.id)end
local ad=30*30
local N={}
function G.may_report(am)
local at=N[am]return at==nil or(frames-at)>=ad
end
function G.mark_reported(ao)N[ao]=frames
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.util,"on_forget_seat")then
OF.util.on_forget_seat("recent reports",function(li)N[li]=nil end)end
end)
function G.land_report(aq,target)
local who=gNetworkPlayers[aq]
local them=gNetworkPlayers[target]
local name=OF.util.name_safe(who~=nil and who.name or"somebody")
local about=OF.util.name_safe(them~=nil and them.name or"somebody")G.note(target,OF.lang.fill("reported by @",name),"report")
OF.notify.show("@ says @ is bothering them","warn",8,name,about)
OF.chatlog.add_system(OF.lang.fill("@ reported @",name,about))return true
end
function G.ask_report(J)
local az=gNetworkPlayers[J]if az==nil or not az.connected then return false,"That player has left."end
if J==0 then return false,"That one is you."end
if OF.util.is_host()then
G.land_report(0,J)
OF.util.chat(OF.lang.t("On your own list."))return true
end
if not G.may_report(0)then
return false,"You have already told the host. Give them a moment."end
if not OF.util.send_to_host({ofp=G.PACKET,who=network_global_index_from_local(J),})then
return false,"There is nobody to tell yet."end
G.mark_reported(0)
OF.util.chat(OF.lang.t("The host has been told. Nothing was done to them."))return true
end
local function P(data)if data==nil or data.ofp~=G.PACKET then return end
if not OF.util.is_host()then return end
local ae,al=OF.util.asked_by(data)if ae==nil then return end
local target=OF.util.local_from_global(data.who)if target==nil then return end
if target==ae then return end
if not G.may_report(ae)then
OF.notify.send_to(al,"You have already told the host. Give them a moment.","info",5)return
end
G.mark_reported(ae)G.land_report(ae,target)end
hook_event(HOOK_ON_PACKET_RECEIVE,P)
function G.standing_lines()
local lines={}
local ap={}for _,player in ipairs(OF.util.connected_players())do
local O=player.localIndex
local name=OF.util.name_closed(player.np.name)if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(O)then
table.insert(ap,name)end
local sentence=OF.util.asks(OF.jail,"sentence_of")and OF.jail.sentence_of(O)or nil
if sentence~=nil then
local left=OF.util.asks(OF.jail,"time_left")and OF.jail.time_left(O)or nil
local line=OF.lang.fill("@ is @",name,sentence.short)if left~=nil then
line=line.." ("..OF.jail.left_text(left).." left)"end
table.insert(lines,line)end
end
if#ap>0 then
table.insert(lines,OF.lang.fill("Muted: @",table.concat(ap,", ")))end
return lines
end
local function ai(panel,rows)
local aj=G.standing_lines()if#aj==0 then return false end
table.insert(rows,panel.header_row("Still on the lobby"))for _,line in ipairs(aj)do
table.insert(rows,panel.label_row("   "..line))end
return true
end
local function aw(panel,text,help,r,g,b)
local built=panel.label_row(text,r,g,b)built.walk=true
return panel.with_help(built,help)end
function G.build_reports_page(panel)
local rows={}
local list=G.reports()if#list==0 then
table.insert(rows,aw(panel,"Nobody has asked you to look at anybody.","a report lands here the moment somebody sends one"))table.insert(rows,aw(panel,"   Anybody can type /report <name>, muted or not.","a muted player still has a way to reach you"))end
for _,entry in ipairs(list)do
local ag=G.index_of(entry)
local name=OF.util.name_safe(entry.name or"?")if ag==nil then
table.insert(rows,panel.with_help(panel.with_right(panel.label_row("   "..name.." - "..tostring(entry.what)),entry.time),"they have left - a ban still lands if they come back"))table.insert(rows,panel.gated_confirm_row("ban","reportban"..tostring(entry.id),
OF.lang.fill("Ban @",name),255,110,110,function()
OF.util.report(OF.jail.ban_absent(entry.id,entry.name))end))else
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("mute",name.." - "..tostring(entry.what),255,200,120,function()panel.selected=network_global_index_from_local(ag)panel.go("player")end),entry.time),"opens them - mute, jail, ban and their record are all on that page"))end
end
ai(panel,rows)table.insert(rows,panel.back_row())return rows
end
hook_chat_command("report","- tell the host somebody is bothering you - works while you are muted",
function(ax)if ax==nil or ax==""then
OF.util.chat(OF.lang.t("Say who: /report [their name]."))return true
end
local target=OF.util.named_player(ax)if target==nil then return true end
OF.util.report(G.ask_report(target))return true
end)
