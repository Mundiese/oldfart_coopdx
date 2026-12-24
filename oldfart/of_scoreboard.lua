OF=OF or{}
OF.scoreboard=OF.scoreboard or{}
local G=OF.scoreboard
local P="scoreboard_on"
local aD=0.03
local av=0.16
local R=0.85
local ag=0.55
local ai=4
local ah="This round"
local T="Players"
local O={place=false,figure="Where"}
G.on=OF.store.load_bool(P,true)
function G.is_on()
return G.on==true
end
function G.set_on(value)
G.on=(value==true)
OF.util.store_bool(P,G.on)
return true
end
function G.key_held()
return OF.util.optional("djui_attempting_to_open_playerlist",false)==true
end
local J=nil
function G.standings()
if not OF.util.asks(OF.gamemodes,"finishing_order")then return nil end
if OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive()then return nil end
local ok,aa,U=pcall(OF.gamemodes.finishing_order)
if not ok then
local key=gGlobalSyncTable.ofGmKey or""
if J~=key then
J=key
OF.util.report(false,aa)
end
return nil
end
J=nil
if type(aa)~="table"or#aa==0 then return nil end
if type(U)~="function"then U=function()return""end end
local aw=OF.gamemodes.current~=nil and OF.gamemodes.current()or nil
if aw~=nil and type(aw.board_column)=="function"then
local az=U
U=function(entry)return aw.board_column(entry,az)end
end
return aa,U
end
function G.where_shown()
local aH=OF.rules
if aH~=nil and type(aH.whereaboutsShown)=="number"then return aH.whereaboutsShown~=0 end
return true
end
function G.engine_list()
if OF.util.asks(OF.charselect,"shut_their_list")and OF.charselect.shut_their_list(G.is_on())then
return
end
if OF.util.asks(OF.charselect,"owns_player_list")and OF.charselect.owns_player_list()then return end
if gServerSettings==nil then return end
local want=0
if not G.is_on()then want=G.where_shown()and 1 or 0 end
if gServerSettings.enablePlayerList~=want and OF.util.asks(OF.rules,"local_player_list")then
OF.rules.local_player_list(want)
end
end
function G.in_round()
if not OF.util.asks(OF.gamemodes,"is_running")or not OF.gamemodes.is_running()then return false end
if OF.util.asks(OF.gamemodes,"hears_round")and not OF.gamemodes.hears_round()then return false end
return true
end
function G.room_rows()
local rows={}
local where=G.where_shown()
local list=OF.util.asks(OF.util,"connected_players")and OF.util.connected_players()or{}
for _,entry in ipairs(list)do
local np=gNetworkPlayers[entry.localIndex]
if np~=nil then
local aj="-"
if where and OF.util.asks(OF.util,"level_name")then
local ok,al=pcall(OF.util.level_name,np.currLevelNum,np.currAreaIndex)
if ok and type(al)=="string"and al~=""then aj=al end
end
local aG=OF.groups
local ad=OF.util.asks(aG,"of")and aG.of(entry.localIndex)or 0
if ad==2 then
aj=OF.lang.t("Speedrun")
elseif ad==1 then
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
aj=type(mode)=="table"and OF.lang.t(mode.name)or OF.lang.t("Game mode")
end
if G.in_round()and OF.util.asks(OF.gamemodes,"role")
and not(OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive())
and(not OF.util.asks(aG,"mine")or(ad==1 and aG.mine()==1))then
local role=OF.gamemodes.role(entry.localIndex)
if type(role)=="string"and role~=""then
role=role:gsub("^an? ",""):gsub("^the ","")
aj=string.upper(string.sub(role,1,1))..string.sub(role,2)
end
end
local am=nil
if OF.util.asks(OF.perms,"tier")and OF.util.asks(OF.perms,"tier_label")and OF.TIER~=nil then
local tier=OF.perms.tier(entry.localIndex)
if np.globalIndex==0 then
am="Host"
elseif tier~=nil and tier~=OF.TIER.NORMAL and tier~=OF.TIER.LOCKED then
local ao=OF.perms.tier_label(tier)
if type(ao)=="string"and ao~=""then am=ao end
end
end
local title=nil
if OF.util.asks(OF.prizes,"title_of")then
local ok,ax=pcall(OF.prizes.title_of,entry.localIndex)
if ok and type(ax)=="string"then title=ax end
end
rows[#rows+1]={
name=tostring(np.name or""),
rank=am,
title=title,
localIndex=entry.localIndex,
fig=aj,
ms=G.ping_of(entry),
host=np.globalIndex==0,
}
end
end
table.sort(rows,function(a,b)
if a.host~=b.host then return a.host end
return(a.localIndex or 99)<(b.localIndex or 99)
end)
return rows
end
function G.mod_names()
local names={}
local list=OF.util.asks(OF.roommods,"list")and OF.roommods.list()or nil
for _,mod in ipairs(list or{})do
if not mod.off and type(mod.name)=="string"and mod.name~=""then names[#names+1]=mod.name end
end
return names
end
function G.showing()
if not G.is_on()then return false end
if not G.key_held()then return false end
if OF.util.menu_has_screen()then return false end
if not G.in_round()then
return not(OF.util.asks(OF.charselect,"owns_player_list")and OF.charselect.owns_player_list())
end
if not OF.util.asks(OF.gamemodes,"is_running")then return false end
if not OF.gamemodes.is_running()then return false end
if OF.util.asks(OF.gamemodes,"hears_round")and not OF.gamemodes.hears_round()then
return false
end
if OF.util.asks(OF.charselect,"owns_player_list")
and OF.charselect.owns_player_list()then
return false
end
return true
end
local function aE(top,rows)
local ay=OF.util.line_height(1.0)
if ay<=0 then return R,rows end
local bottom=djui_hud_get_screen_height()-OF.util.ROW_FIT_MARGIN
local room=bottom-top
local wanted=((room/(rows+2))-ai)/ay
local scale=OF.util.clamp(wanted,ag,R)
local aq=OF.util.line_height(scale)+ai
return scale,OF.util.rows_that_fit(top+aq,aq)
end
function G.ping_of(entry)
local i=type(entry)=="table"and tonumber(entry.localIndex)or nil
if i==nil or gNetworkPlayers==nil then return nil end
local aC=gNetworkPlayers[i]
if aC==nil or not aC.connected then return nil end
local ms=math.floor(tonumber(aC.ping)or 0)
if ms<=0 then return nil end
return ms
end
function G.with_ping(ab,entry)
local aF=G.ping_of(entry)
if aF==nil then return ab end
local tag=OF.lang.fill("@ms",tostring(math.min(aF,999)))
if ab==nil or ab==""then return tag end
return ab.."  "..tag
end
function G.draw_cut(rows)
local E=OF.edgeend
local modes=OF.gamemodes
local aB=modes~=nil and modes.current~=nil and modes.current()or nil
local left=modes~=nil and type(modes.time_left)=="function"and modes.time_left()or nil
local ae=nil
if left~=nil then ae=E.clock_left(left)end
return E.scoreboard(rows,ah,aB~=nil and E.UP(aB.name)or nil,ae)
end
local function ak()
G.engine_list()
if not G.showing()then return end
if not G.in_round()then
djui_hud_set_resolution(RESOLUTION_DJUI)
local rows=G.room_rows()
O.mods=G.mod_names()
return OF.edgeend.scoreboard(rows,T,nil,
OF.lang.fill("@ of @",tostring(#rows),tostring(MAX_PLAYERS)),O)
end
local N,aA=G.standings()
if N==nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
local rows=G.room_rows()
return OF.edgeend.scoreboard(rows,T,nil,
OF.lang.fill("@ of @",tostring(#rows),tostring(MAX_PLAYERS)),
{place=false,figure="Role",mods=G.mod_names()})
end
local top=djui_hud_get_screen_height()*av
local scale,fits=aE(top,#N)
local rows={}
local X=math.min(#N,fits)
local named=X
if#N>X and X>1 then named=X-1 end
local shared=nil
if OF.util.asks(OF.gamemodes,"board_places")then
local ap,got=pcall(OF.gamemodes.board_places,N)
if ap and type(got)=="table"then shared=got end
end
for place,entry in ipairs(N)do
if place>named then break end
local ok,text=pcall(aA,entry)
rows[#rows+1]={
place=shared~=nil and shared[place]or place,
name=tostring(entry.name or""),
right=G.with_ping(ok and tostring(text)or"",entry),
localIndex=entry.localIndex,
fig=ok and tostring(text)or"",
ms=G.ping_of(entry),
}
end
if named<X then
rows[#rows+1]={
name=OF.lang.fill("@ more",tostring(#N-named)),
right="",
}
end
djui_hud_set_resolution(RESOLUTION_DJUI)
G.draw_cut(rows)
return
end
hook_event(HOOK_ON_HUD_RENDER,ak,{group="ROUND"})
hook_event(HOOK_ON_HUD_RENDER,ak,{group="FREE"})
function G.ready()
return true
end
