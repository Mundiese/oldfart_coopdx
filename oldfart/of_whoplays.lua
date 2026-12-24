OF=OF or{}
OF.whoplays=OF.whoplays or{}
local G=OF.whoplays
G.PAGE="whoplays"G.TRUST_FRAMES=60
G.ROW_WIDTH=678
local N={}
local function R(T,kind)return tostring(T)..":"..tostring(kind or"mode")end
local function frame()return get_global_timer~=nil and get_global_timer()or 0
end
function G.visible()return OF.util.is_host()or OF.perms.is_cohost(0)end
G.SET_ACTION="whoplays"
function G.takes_part(O,kind)kind=kind or OF.speedrun.KIND_MODE
local ah=gNetworkPlayers[O]if ah==nil or not ah.connected then return false end
if OF.speedrun.muted_out(O)then return false end
local aa=OF.speedrun.chose_out(O,kind)
local key=R(ah.globalIndex,kind)
local U=N[key]if U~=nil then
if U.out==aa or frame()-U.at>G.TRUST_FRAMES then
N[key]=nil
else
return not U.out
end
end
return not aa
end
function G.set(J,ab,kind)kind=kind or OF.speedrun.KIND_MODE
if not OF.util.is_host()and not OF.perms.is_cohost(0)then
return false,"Only the host and a co-host pick who takes part."end
local np=gNetworkPlayers[J]if np==nil or not np.connected then
return false,"They are not in the lobby any more."end
local out=ab~=true
if OF.speedrun.muted_out(J)then
return false,OF.speedrun.MUTED_WHY
end
local runs=kind==OF.speedrun.KIND_RUN
local key=R(np.globalIndex,kind)if not OF.util.is_host()and J~=0 then
local ok,why=OF.net.cohost_does(G.SET_ACTION,np.globalIndex,out and 1 or 0,runs and 1 or 0)if not ok then return false,why end
N[key]={out=out,at=frame()}if OF.util.asks(OF.panel,"mark_dirty")then OF.panel.mark_dirty()end
return true
end
if J==0 then
if runs then return OF.speedrun.set_excluded(0,out,kind)end
return OF.outseat.set_sitting_out(out)end
local ag,why=OF.util.send_to_player(J,{ofp=OF.speedrun.PACKET_SET,out=out and 1 or 0,k=runs and"r"or"m",})if not ag and why==nil then
return false,"They are not in the lobby any more."end
N[key]={out=out,at=frame()}
local ad
if runs then
ad=out and"The host has you sitting the next speedruns out"or"The host put you in the next speedruns"else
ad=out and"The host has you sitting the next rounds out"or"The host put you in the next rounds"end
OF.notify.send_to(np.globalIndex,ad,out and"info"or"good",6)if OF.util.asks(OF.panel,"mark_dirty")then OF.panel.mark_dirty()end
if not ag then return false,why end
return true
end
function G.toggle(P,kind)return G.set(P,not G.takes_part(P,kind),kind)end
function G.reset_screen()
local moved=next(N)~=nil
N={}return moved
end
function G.list_door(panel)if not G.visible()then return nil end
return panel.with_help(panel.row(OF.lang.t("Who is taking part..."),255,255,255,function()panel.go("whoplays")end),"tick who plays the next game modes and speedruns")end
function G.build_page(panel)
local rows={}if not G.visible()then
table.insert(rows,panel.label_row(
OF.lang.t("Only the host and a co-host pick who takes part.")))table.insert(rows,panel.back_row())return rows
end
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local ai=entry.np
local X=OF.speedrun.muted_out(li)
local r
local ae=panel.tick(not X and G.takes_part(li,OF.speedrun.KIND_MODE),"")..panel.tick(not X and G.takes_part(li,OF.speedrun.KIND_RUN),"")if X then
local why="   "..OF.lang.t("(Muted)")
local text=OF.util.fit(ae..OF.util.display_name(ai.name,63),1.0,G.ROW_WIDTH-OF.util.width(why,1.0))..why
r=panel.with_help(panel.label_row(text),"muted players take no part until they are raised")r.locked="muted"else
local text=OF.util.fit(ae..OF.util.display_name(ai.name,63),1.0,G.ROW_WIDTH)r=panel.with_help(panel.row(text,255,255,255,function()
OF.util.report(G.toggle(li,OF.speedrun.KIND_MODE))end),li==0 and"your own line: game modes (A), speedruns (Z)"or"game modes (A), speedruns (Z) - they are told")r.altAction=function()
OF.util.report(G.toggle(li,OF.speedrun.KIND_RUN))end
r.altBox=2
r.actionLabel="game modes"r.altLabel="speedruns"end
r.key="whoplays\31"..tostring(ai.globalIndex)table.insert(rows,r)end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.asks(OF.net,"register_cohost_action")then return end
OF.net.register_cohost_action(G.SET_ACTION,"settings",function(_,who,out,runs)
local aj=OF.util.local_from_global(tonumber(who))if aj==nil then return false,"They are not in the lobby any more."end
return G.set(aj,tonumber(out)~=1,tonumber(runs)==1 and OF.speedrun.KIND_RUN or OF.speedrun.KIND_MODE)end)end)
function G.ready()return true
end
