OF=OF or{}
OF.presence=OF.presence or{}
local P=OF.presence
local U=15
local N=0
local ah=nil
local function asks(from,name)
local fn=ah
if fn==nil then
fn=OF.util.asks
ah=fn
end
return fn(from,name)end
local J=19
local aq=" - "
local aa=60*30
local function T()if not asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.secretRoles==true
end
local function ai(...)
local parts={}for _,part in ipairs({...})do
if part~=nil and part~=""then table.insert(parts,tostring(part))end
end
return table.concat(parts,aq)end
function P.compose(am,role,score)
local full=ai(am,role,score)if#full<=J then return full end
local X=ai(am,role)if#X<=J then return X end
local ab=ai(role)if#ab<=J then return ab end
return string.sub(ab,1,J)end
function P.describe(G)if asks(OF.jail,"is_jailed")and OF.jail.is_jailed(G)then
return"jailed",255,120,120
end
local hidden=asks(OF.gamemodes,"hides_alive")and asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()and OF.gamemodes.hides_alive()if not hidden and asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(G)then
return"watching",170,170,255
end
if asks(OF.mute,"is_muted")and OF.mute.is_muted(G)then
return"muted",255,180,90
end
if asks(OF.camera,"is_photographing")and OF.camera.is_photographing(G)then
return"composing a shot",235,210,140
end
if asks(OF.idle,"is_idle")and OF.idle.is_idle(G)then
local text=nil
local al=asks(OF.idle,"away_for")and OF.idle.away_for(G)if al~=nil and al>=aa then
text=asks(OF.idle,"away_text")and OF.idle.away_text(G)end
if text==nil or text==""then text="away"end
return text,170,170,170
end
if asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(G)then
return"sitting out",150,150,150
end
if asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()then
local ao=asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if ao~=nil and type(ao.listLabel)=="function"and G~=0 then
local av,word,r,g,b=pcall(ao.listLabel,G)if av and type(word)=="string"and word~=""then
return word,r or 255,g or 255,b or 255
end
end
local role=OF.gamemodes.role(G)if hidden and OF.gamemodes.is_out~=nil and OF.gamemodes.is_out(G)then role="playing"end
local ap=asks(OF.teams,"in_play")and OF.teams.in_play()and OF.teams.name_of(G)or""if role~=nil and role~=""then
local score=gPlayerSyncTable[G].ofScore
if type(score)~="number"or score<=0 then score=nil end
if G~=0 and T()then
role="playing"score=nil
end
local text=P.compose(ap,role,score)if ap~=""then
local r,g,b=OF.teams.color_of(G)return text,r,g,b
end
local ak=OF.util.gold()return text,ak.r,ak.g,ak.b
end
return"sitting this one out",150,150,150
end
if OF.perms==nil or OF.perms.tier==nil then return nil end
local tier=OF.perms.tier(G)if tier~=nil and tier~=OF.TIER.NORMAL then
local r,g,b=200,200,200
if asks(OF.perms,"tier_color")then r,g,b=OF.perms.tier_color(tier)end
return OF.perms.tier_name(tier),r,g,b
end
return"",200,200,200
end
function P.lobby_line()if asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()then
local mode=OF.gamemodes.current()
local text=mode~=nil and mode.name or"a round"
local place=asks(OF.arena,"find")and OF.arena.find(gGlobalSyncTable.ofArenaPlace)or nil
if place~=nil then text=text.." in "..place.name end
local left=OF.gamemodes.time_left()if left~=nil then text=text.."  -  "..left.."s left"end
return text
end
if asks(OF.rounds,"is_running")and OF.rounds.is_running()then
local next=gGlobalSyncTable.ofQueueNext
if next~=nil and next~=""then return"Between rounds - next: "..next end
return"Between rounds"end
if asks(OF.speedrun,"state")and OF.speedrun.state()~=OF.speedrun.OFF then
return"A speedrun is on"end
return"Free play"end
function P.location(O)
local aw=OF.groups
if aw~=nil and asks(aw,"of")then
local g=aw.of(O)if g==aw.RUN then return OF.lang.t("Speedrun")end
if g~=aw.MODE then return nil end
local mode=asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode==nil then return OF.lang.t("Game mode")end
local name=OF.lang.t(mode.name)if aw.mine()~=aw.MODE then return name end
if O~=0 and T()then return name end
if not asks(OF.gamemodes,"standing")then return name end
local ad=OF.gamemodes.standing(O)if ad==nil or ad==""then return name end
return name.."  "..OF.lang.t(ad)end
if not(asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running())then
return nil
end
local role=OF.gamemodes.role(O)if role==nil or role==""then return nil end
local mode=OF.gamemodes.current()if mode==nil then return nil end
local name=OF.lang.t(mode.name)if O~=0 and T()then return name end
if not asks(OF.gamemodes,"standing")then return name end
local ae=OF.gamemodes.standing(O)if ae==nil or ae==""then return name end
return name.."  "..OF.lang.t(ae)end
local wrote={}
local aj=""
local function refresh()N=N+1
if N>=U then N=0 end
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
if index%U==N then
local text,r,g,b=P.describe(index)network_player_set_description(entry.np,text or aj,r or 200,g or 200,b or 200,255)
local where=P.location(index)if where~=nil then
wrote[index]=where
network_player_set_override_location(entry.np,where)elseif wrote[index]~=nil then
wrote[index]=nil
network_player_set_override_location(entry.np,aj)end
end
end
end
hook_event(HOOK_UPDATE,refresh)
local R=false
local function ag()if R then return end
local missing=OF.util.missing_bindings()if#missing==0 then return end
R=true
OF.util.chat("Your Coop DX is missing "..#missing.." call(s) this mod uses. Everything else still works.","warn")for _,name in ipairs(missing)do
OF.util.chat(name,nil,{more=true})end
end
hook_event(HOOK_ON_SYNC_VALID,ag)
